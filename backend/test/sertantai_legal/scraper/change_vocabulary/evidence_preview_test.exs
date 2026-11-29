defmodule SertantaiLegal.Scraper.ChangeVocabulary.EvidencePreviewTest do
  @moduledoc """
  A candidate evidence rule previewed in memory (Waste, Water and Climate:
  Evidence): the stored claims resolved by the rules as they are and by the
  candidate (legislation.gov.uk over the law's text where they differ), and
  the winners that move, by attribute and source.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Claim, Evidence, EvidencePreview}

  defp change(key, claims),
    do: %Change{
      key: key,
      target: "s.1",
      claims: Enum.flat_map(claims, fn {s, a, v} -> Claim.new(s, a, v, "ref") end)
    }

  # the law's text reads "inserted", legislation.gov.uk "substituted" (the
  # shape of #203); the law bounds it to E, the feed's effect extent is E+W
  defp differ,
    do:
      change("key-a", [
        {:law_text, :operation, :inserted},
        {:feed, :operation, :substituted},
        {:markup, :operation, :substituted},
        {:law_text, :extent, "E"},
        {:feed, :effect_extent, "E+W"},
        {:commencement, :date, ~D[2013-04-01]},
        {:feed, :date, ~D[2014-01-01]}
      ])

  # the rules before the decisions: the law's text first throughout
  defp law_first, do: %{Evidence.rules() | overrides: %{}, bound: [{:law_text, :extent}]}

  defp agree,
    do: change("key-b", [{:law_text, :operation, :repealed}, {:feed, :operation, :repealed}])

  test "legislation.gov.uk's value overrides the law's text where they differ" do
    rules = EvidencePreview.feed_first(law_first(), [:operation])
    assert Evidence.resolve(differ(), "E+W", %{}, law_first()).resolved.operation == :inserted

    r = Evidence.resolve(differ(), "E+W", %{}, rules).resolved

    assert {r.operation, r.sources.operation, r.tiers.operation} ==
             {:substituted, :feed, :derived}
  end

  test "where they agree, the law's text stays the winner, and its tier" do
    rules = EvidencePreview.feed_first(law_first(), [:operation])
    r = Evidence.resolve(agree(), "E+W", %{}, rules).resolved

    assert {r.operation, r.sources.operation, r.tiers.operation} ==
             {:repealed, :law_text, :primary}
  end

  test "the override is legislation.gov.uk's entries in the table's own order, with their conditions; the table is unchanged" do
    rules = EvidencePreview.feed_first(law_first(), [:date, :level])
    assert rules.table == Evidence.table()

    assert rules.overrides.date == [
             {:feed, :date_first, :not_made_day},
             {:feed, :date, :not_made_day}
           ]

    assert rules.overrides.level == [
             {:markup, :level},
             {:feed, :level, :placed_here},
             {:markup, :level_covering}
           ]
  end

  test "the feed's operation speaks only for the provision it places the effect on" do
    rules = EvidencePreview.feed_first(law_first(), [:operation])
    assert rules.overrides.operation == [{:feed, :operation, :placed_here}, {:markup, :operation}]

    # WIA s.42(1A)(a): the feed substitutes s.42(1A); the quote inserts (a)
    lent = %{
      differ()
      | target: "s.1(a)",
        claims:
          Enum.reject(differ().claims, &(&1.source == :markup)) ++
            Claim.new(:feed, :placed, "s.1", "ref")
    }

    assert Evidence.resolve(lent, "E+W", %{}, rules).resolved.operation == :inserted
  end

  test "the feed's effect extent first bounds the territory where it speaks" do
    # the feed narrower than the law (the law's extent a ceiling, Decision 6)
    narrower = change("key-c", [{:law_text, :extent, "E+W"}, {:feed, :effect_extent, "E"}])
    rules = EvidencePreview.feed_first(law_first(), [:bound])
    assert Evidence.resolve(narrower, "E+W", %{}, rules).resolved.territory == "E"
  end

  test "the diff counts each attribute's winner moved, from source to source, and the values changed" do
    base = Enum.map([differ(), agree()], &Evidence.resolve(&1, "E+W", %{}, law_first()))
    rules = EvidencePreview.feed_first(law_first(), [:operation, :date])
    candidate = Enum.map([differ(), agree()], &Evidence.resolve(&1, "E+W", %{}, rules))

    moves = EvidencePreview.diff(base, candidate)

    assert moves == %{
             {:operation, :law_text, :feed} => %{changes: 1, values_changed: 1},
             {:date, :commencement, :feed} => %{changes: 1, values_changed: 1}
           }
  end
end
