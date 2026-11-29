defmodule SertantaiLegal.Scraper.ChangeVocabulary.EvidenceTest do
  @moduledoc """
  The evidence table's authority (Jason 2026-10-21): "The actual legal text
  is primary. These other sources are derived and secondary."
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Claim, Evidence}

  defp change(claims),
    do: %Change{
      key: "key-x",
      target: "s.1",
      claims: Enum.flat_map(claims, fn {s, a, v} -> Claim.new(s, a, v, "ref") end)
    }

  test "the law's application wins; the feed's differing operation wins (Waste, Water and Climate: Evidence, Decision 1); both disagreements reported" do
    c =
      change([
        {:law_text, :operation, :substituted},
        {:markup, :operation, :repealed},
        {:feed, :operation, :repealed},
        {:law_text, :territory, "W"},
        {:feed, :territory, "E+W"}
      ])
      |> Evidence.resolve("E+W")

    assert c.resolved.operation == :repealed
    assert c.resolved.tiers.operation == :derived
    assert c.resolved.territory == "W"
    assert c.resolved.tiers.territory == :primary
    assert {:operation, {:law_text, :substituted}, {:feed, :repealed}} in c.resolved.conflicts
    assert {:territory, {:law_text, "W"}, {:feed, "E+W"}} in c.resolved.conflicts
  end

  test "derived sources fill what the legal text doesn't say, marked derived" do
    c =
      change([{:feed, :operation, :repealed}, {:feed, :date, ~D[2020-01-01]}])
      |> Evidence.resolve(nil)

    assert c.resolved.operation == :repealed
    assert c.resolved.tiers.operation == :derived
    assert c.resolved.tiers.date == :derived
    assert c.resolved.conflicts == []
  end

  test "a commencement read from the law dates the change the feed gives no date for (the feed's differing date first: Decision 3)" do
    c =
      change([{:commencement, :date, ~D[2020-02-01]}])
      |> Evidence.resolve(nil)

    assert c.resolved.date == ~D[2020-02-01]
    assert c.resolved.tiers.date == :primary
  end

  test "the feed's operation outranks the markup's (an Addition marks a substitution's new words)" do
    c =
      change([{:markup, :operation, :inserted}, {:feed, :operation, :substituted}])
      |> Evidence.resolve(nil)

    assert c.resolved.operation == :substituted
    assert c.resolved.sources.operation == :feed
  end

  test "the feed's level speaks only for the provision it placed the event on" do
    c =
      change([{:feed, :level, :words}, {:feed, :placed, "s.1(4)(b)"}])
      |> Map.put(:target, "s.1(4)(b)(i)")
      |> Evidence.resolve(nil)

    assert c.resolved.sources.level == nil

    here = change([{:feed, :level, :words}, {:feed, :placed, "s.1"}]) |> Evidence.resolve(nil)
    assert here.resolved.level == :words
  end

  test "partial is the date's: the law's commencement date is not the feed's earlier stage" do
    c =
      change([
        {:commencement, :date, ~D[2013-10-01]},
        {:feed, :date, ~D[2013-04-25]},
        {:feed, :partial, true}
      ])
      |> Evidence.resolve(nil)

    assert c.resolved.date == ~D[2013-10-01]
    refute c.resolved.partial
  end

  test "the feed's earlier partial stage's commencing law is no conflict with the law's (Waste, Water and Climate: Evidence, Decision 5)" do
    # WIA 1991 s.33A by 2014 c.21: the feed 6 Apr 2015 partly by SI 2015/773;
    # the law 18 Dec 2015 by SI 2015/1938
    c =
      change([
        {:commencement, :date, ~D[2015-12-18]},
        {:commencement, :commenced_by, "UK_uksi_2015_1938"},
        {:feed, :date, ~D[2015-04-06]},
        {:feed, :partial, true},
        {:feed, :commenced_by, "UK_uksi_2015_773"}
      ])
      |> Evidence.resolve(nil)

    assert c.resolved.commenced_by == "UK_uksi_2015_1938"
    assert c.resolved.conflicts == []

    whole =
      change([
        {:commencement, :date, ~D[2015-12-18]},
        {:commencement, :commenced_by, "UK_uksi_2015_1938"},
        {:feed, :date, ~D[2015-12-18]},
        {:feed, :commenced_by, "UK_uksi_2015_773"}
      ])
      |> Evidence.resolve(nil)

    assert [{:commenced_by, _, _}] = whole.resolved.conflicts
  end

  test "the feed's earlier partial stage is no conflict with the law's full date" do
    c =
      change([
        {:commencement, :date, ~D[2013-10-01]},
        {:feed, :date, ~D[2013-04-25]},
        {:feed, :partial, true}
      ])
      |> Evidence.resolve(nil)

    assert c.resolved.conflicts == []

    whole =
      change([{:commencement, :date, ~D[2013-10-01]}, {:feed, :date, ~D[2013-04-25]}])
      |> Evidence.resolve(nil)

    assert [{:date, _, _}] = whole.resolved.conflicts
  end

  test "a legacy markup operation fills a gap but never contradicts the law (HSWA s.84(5))" do
    c =
      %Change{
        key: "d29p6848",
        target: "s.84(5)",
        claims:
          Claim.new(:law_text, :operation, :repealed, "UK_ukpga_1992_15:schedule-2") ++
            Claim.new(:markup, :operation, :inserted, "d29p6848")
      }
      |> Evidence.resolve(nil)

    assert c.resolved.operation == :repealed
    assert c.resolved.conflicts == []
  end

  describe "a territory-by-territory commencement's first stage dates only what nothing else does (Environmental Protection: Switch-over, Decision 3, B)" do
    @staged [
      {:law_text, :operation, :inserted},
      {:commencement, :date_staged, ~D[2000-04-01]},
      {:commencement, :partial_staged, true}
    ]

    test "alone: the first stage, partly in force (EA 1995 s.57 → EPA 1990 Part IIA)" do
      r = Evidence.resolve(change(@staged), nil).resolved
      assert {r.date, r.partial} == {~D[2000-04-01], true}
    end

    test "beside the feed's date: the feed's date, not partial (HSWA by the Railways Act 2005, 2006-04-01)" do
      r =
        change(
          @staged ++ [{:feed, :date, ~D[2006-04-01]}, {:feed, :commenced_by, "UK_uksi_2006_266"}]
        )
        |> Evidence.resolve(nil)
        |> Map.fetch!(:resolved)

      assert {r.date, r.partial} == {~D[2006-04-01], false}
    end
  end

  describe "the stages are the date's own source's (Fire and OH&S: Evidence, Decision 2 a)" do
    @law_stages [
      %{
        date: ~D[2023-10-01],
        partial: true,
        commenced_by: "UK_uksi_2023_362",
        qualification: nil,
        in_force_for: "E"
      }
    ]
    @feed_stages [%{date: ~D[2023-04-06], partial: true, commenced_by: "UK_uksi_2023_100"}]

    test "the law's commencement dates the change (the feed's date the same): its stages, never the feed's" do
      r =
        change([
          {:commencement, :date, ~D[2023-10-01]},
          {:commencement, :stages, @law_stages},
          {:feed, :date, ~D[2023-10-01]},
          {:feed, :stages, @feed_stages}
        ])
        |> Evidence.resolve(nil)
        |> Map.fetch!(:resolved)

      assert r.sources.date == :commencement
      assert r.stages == @law_stages
    end

    test "the feed dates the change: the feed's stages" do
      r =
        change([
          {:feed, :date, ~D[2023-04-06]},
          {:feed, :stages, @feed_stages},
          {:commencement, :stages, @law_stages}
        ])
        |> Evidence.resolve(nil)
        |> Map.fetch!(:resolved)

      assert r.sources.date == :feed
      assert r.stages == @feed_stages
    end

    test "the date's source claims no stages: none, never the other source's" do
      law =
        change([{:commencement, :date, ~D[2023-10-01]}, {:feed, :stages, @feed_stages}])
        |> Evidence.resolve(nil)

      assert law.resolved.stages == nil

      text =
        change([{:law_text, :date, ~D[2023-10-01]}, {:feed, :stages, @feed_stages}])
        |> Evidence.resolve(nil)

      assert text.resolved.stages == nil

      undated = change([{:feed, :stages, @feed_stages}]) |> Evidence.resolve(nil)
      assert undated.resolved.stages == nil
    end

    test "a stored change read back through derive/1: the same, from its sources" do
      claims = [{:commencement, :stages, @law_stages}, {:feed, :stages, @feed_stages}]

      stored = fn date_source ->
        %Evidence.Resolved{
          operation: :substituted,
          level: :words,
          territory: nil,
          date: ~D[2023-10-01],
          by: nil,
          retained: false,
          partial: false,
          saved: false,
          sources: %{date: date_source}
        }
      end

      read = fn date_source ->
        Evidence.derive(%Change{change(claims) | resolved: stored.(date_source)}).resolved.stages
      end

      assert read.(:commencement) == @law_stages
      assert read.(:feed) == @feed_stages
      assert read.(:law_text) == nil
      assert read.(nil) == nil
    end
  end

  describe "legislation.gov.uk first where it differs (Waste, Water and Climate: Evidence, Decisions 1-3)" do
    # asp 2002/3 s.29C by asp 2005/3 s.21(1): "for section 29 there is
    # substituted" ss.29-29E; the feed's "inserted" (a new number) is right
    defp new_number(extra \\ []),
      do:
        change(
          [
            {:law_text, :operation, :substituted},
            {:law_text, :level, :provision},
            {:feed, :operation, :inserted},
            {:feed, :level, :provision},
            {:feed, :placed, "s.1"},
            {:markup, :operation, :substituted}
          ] ++ extra
        )

    test "the feed's operation, placed on the row, over the law's text where they differ" do
      r = Evidence.resolve(new_number(), "S").resolved
      assert {r.operation, r.sources.operation, r.tiers.operation} == {:inserted, :feed, :derived}
    end

    test "where they agree, the law's text stays the winner and its tier" do
      c = change([{:law_text, :operation, :repealed}, {:feed, :operation, :repealed}])
      r = Evidence.resolve(c, nil).resolved
      assert {r.sources.operation, r.tiers.operation} == {:law_text, :primary}
    end

    test "the feed's operation speaks only for the provision it places the effect on" do
      # WIA s.42(1A)(a): the feed substitutes s.42(1A), the quote inserts (a)
      c =
        change([
          {:law_text, :operation, :inserted},
          {:feed, :operation, :substituted},
          {:feed, :placed, "s.42(1A)"}
        ])

      assert Evidence.resolve(%{c | target: "s.42(1A)(a)"}, nil).resolved.operation == :inserted
    end

    test "the markup never overrides the law's text" do
      # 1996 c.37 s.9(4)n1: the quote's dropped ending; the markup's Addition
      # is the new s.9(4B)'s
      c = change([{:law_text, :operation, :repealed}, {:markup, :operation, :inserted}])
      assert Evidence.resolve(c, nil).resolved.operation == :repealed
    end

    test "'words repealed' and the feed's 'repealed in part' are one reading: operation and level stay the law's" do
      # WRA 1991 s.17(4) by 1994 c.39 Sch.14
      c =
        change([
          {:law_text, :operation, :repealed},
          {:law_text, :level, :words},
          {:feed, :operation, :repealed_in_part},
          {:feed, :level, :provision}
        ])

      r = Evidence.resolve(c, nil).resolved
      assert {r.operation, r.level} == {:repealed, :words}
    end

    test "a repeal the law confines to a territory and the feed's 'repealed in part' are one reading: the law's operation stays (Coronavirus Act 2020 s.78, golden)" do
      # s.89(1): the sunset repeals s.78 for E+W+S; NI kept it
      c =
        change([
          {:law_text, :operation, :repealed},
          {:law_text, :territory, "E+W+S"},
          {:feed, :operation, :repealed_in_part},
          {:feed, :placed, "s.1"}
        ])

      r = Evidence.resolve(c, "E+W+NI").resolved
      assert {r.operation, r.sources.operation} == {:repealed, :law_text}
      assert r.conflicts == []
    end

    test "the feed's level, placed on the row, over the law's where they differ" do
      c = change([{:law_text, :level, :provision}, {:feed, :level, :words}])
      assert Evidence.resolve(c, nil).resolved.level == :words
    end

    test "a proven legislation.gov.uk error keeps the law's value" do
      rules = Evidence.rules(MapSet.new([{"s.1", :operation}]))
      assert Evidence.resolve(new_number(), "S", %{}, rules).resolved.operation == :substituted
    end

    test "the feed's date over the commencement's where they differ, with its partial flag and commencing law" do
      c =
        change([
          {:commencement, :date, ~D[2013-04-01]},
          {:commencement, :partial, true},
          {:commencement, :commenced_by, "UK_uksi_2013_1"},
          {:feed, :date, ~D[2014-01-01]},
          {:feed, :partial, false},
          {:feed, :commenced_by, "UK_uksi_2014_2"}
        ])

      r = Evidence.resolve(c, nil).resolved
      assert {r.date, r.partial, r.commenced_by} == {~D[2014-01-01], false, "UK_uksi_2014_2"}
      assert {r.sources.date, r.sources.commenced_by} == {:feed, :feed}
    end

    test "where the dates agree, the commencement keeps its commencing law" do
      c =
        change([
          {:commencement, :date, ~D[2013-04-01]},
          {:commencement, :commenced_by, "UK_uksi_2013_1"},
          {:feed, :date, ~D[2013-04-01]},
          {:feed, :commenced_by, "UK_uksi_2014_2"}
        ])

      r = Evidence.resolve(c, nil).resolved
      assert {r.sources.date, r.commenced_by} == {:commencement, "UK_uksi_2013_1"}
    end

    test "a proven feed error on the date keeps the commencement's" do
      c = change([{:commencement, :date, ~D[2013-04-01]}, {:feed, :date, ~D[2014-01-01]}])
      rules = Evidence.rules(MapSet.new([{"s.1", :date}]))
      assert Evidence.resolve(c, nil, %{}, rules).resolved.date == ~D[2013-04-01]
    end

    test "legislation.gov.uk winning, the disagreement is still reported like for like" do
      r = Evidence.resolve(new_number(), "S").resolved
      assert {:operation, {:law_text, :substituted}, {:feed, :inserted}} in r.conflicts

      c = change([{:commencement, :date, ~D[2013-04-01]}, {:feed, :date, ~D[2014-01-01]}])

      assert [{:date, {:commencement, ~D[2013-04-01]}, {:feed, ~D[2014-01-01]}}] =
               Evidence.resolve(c, nil).resolved.conflicts
    end

    test "the feed's earlier partial stage is no differing date: the law's full date stands (HSWA s.47(4))" do
      c =
        change([
          {:commencement, :date, ~D[2013-10-01]},
          {:feed, :date, ~D[2013-04-25]},
          {:feed, :partial, true}
        ])

      assert Evidence.resolve(c, nil).resolved.date == ~D[2013-10-01]
    end

    test "the amending law's extent is a ceiling on the feed's effect extent (Decision 6)" do
      # SI 2008/1597 reg.27(2)(h): the Mines Regulations 2014 (GB only)
      # revoke it; the feed's effect extent says E+W+S+NI
      wider = change([{:law_text, :extent, "E+W+S"}, {:feed, :effect_extent, "E+W+S+NI"}])
      r = Evidence.resolve(wider, "E+W+S+NI").resolved
      assert {r.territory, r.sources.territory} == {"E+W+S", :law_text}

      # the feed narrower: the feed's, as before
      narrower = change([{:law_text, :extent, "E+W+S"}, {:feed, :effect_extent, "E+W"}])
      r = Evidence.resolve(narrower, "E+W+S+NI").resolved
      assert {r.territory, r.sources.territory} == {"E+W", :feed}

      # overlapping: what both reach
      overlap = change([{:law_text, :extent, "E+W"}, {:feed, :effect_extent, "W+S"}])
      assert Evidence.resolve(overlap, "E+W+S+NI").resolved.territory == "W"
    end

    test "the feed's effect extent bounds the change first; the law's extent where the feed gives none" do
      both = change([{:law_text, :extent, "E+W"}, {:feed, :effect_extent, "E"}])
      assert Evidence.resolve(both, "E+W").resolved.territory == "E"

      law_only = change([{:law_text, :extent, "E"}])
      assert Evidence.resolve(law_only, "E+W").resolved.territory == "E"
    end
  end
end
