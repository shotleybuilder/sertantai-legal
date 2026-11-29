defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergeReviewTest do
  @moduledoc """
  The merge gate review's shape checks (Waste, Water and Climate: Merge):
  per gate entry, from the change's own claims and the changes beside it.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Claim, Evidence, Merge, MergeGate, MergeReview}

  # NISR 2017/88 reg.20(1)(b) on NISI 1973/69 reg.2(2B): the feed's effect
  # placed on reg.2(2), joined with the law's text on reg.2(2B)
  @by "UK_nisr_2017_88"
  @law "UK_nisi_1973_69"
  @key "#{@by}:regulation-20-1-b"

  defp set(key, target, claims),
    do:
      {key, target,
       for({s, a, v} <- claims, do: %Claim{source: s, attribute: a, value: v, ref: key})}

  defp text(key, target, op, date),
    do:
      set(key, target, [
        {:law_text, :operation, op},
        {:law_text, :level, :words},
        {:law_text, :by, @by},
        {:commencement, :date, date}
      ])

  defp feed(key, target, op, affecting, placed, date),
    do:
      set(key, target, [
        {:feed, :operation, op},
        {:feed, :level, :words},
        {:feed, :by, @by},
        {:feed, :date, date},
        {:feed, :placed, placed},
        {:feed, :affecting, affecting}
      ])

  defp markup(key, target, op, cited),
    do: set(key, target, [{:markup, :operation, op}, {:markup, :cited, cited}])

  defp merged(sets), do: sets |> Merge.merge() |> Enum.map(&Evidence.resolve(&1, nil))

  defp review(sets) do
    changes = merged(sets)
    for e <- MergeGate.entries(@law, changes), do: {e.cause, MergeReview.checks(e, changes)}
  end

  test "a lent event: the law's text names the feed's own amending provision, one operation family, dates agree" do
    [{cause, checks}] =
      review([
        text(@key, "reg.2(2B)", :substituted, ~D[2017-05-16]),
        feed("key-a", "reg.2(2B)", :substituted, ["reg.20(1)(b)"], "reg.2(2)", ~D[2017-05-16])
      ])

    assert cause == "a joined event lent to a provision its effect doesn't name"
    assert checks.named == true
    assert checks.one_family == true
    assert checks.dates_agree == true
    assert checks.placed_related == false
    assert checks.partners == 0
  end

  test "the feed naming another amending provision, and a date apart" do
    [{_cause, checks}] =
      review([
        text(@key, "reg.2(2)", :substituted, ~D[2017-05-16]),
        feed("key-a", "reg.2(2)", :substituted, [], "reg.2(2)", ~D[2018-01-01])
      ])

    assert checks.named == nil
    assert checks.dates_agree == false
  end

  test "a legacy note citing the law, joined" do
    [{_cause, checks}] =
      review([
        markup("d29p1", "reg.2(2)", :repealed, @by),
        text(@key, "reg.2(2)", :repealed, ~D[2017-05-16])
      ])

    assert checks.cites_law == true
  end

  test "unjoined: the law's text kept apart by its date, the feed's effect its partner" do
    [{cause, checks}] =
      review([
        feed("key-a", "reg.2(2)", :repealed, ["reg.30"], "reg.2(2)", ~D[2018-01-01]),
        text(@key, "reg.2(2)", :repealed, ~D[2017-05-16])
      ])

    assert cause == "unjoined"
    assert checks.partners == 1
    assert checks.naming == 0
  end

  describe "the invisible-split scan (Fire and OH&S: Merge lesson)" do
    test "a law-text-only change beside a feed effect naming its own amending provision is a hit, with its stratum" do
      # two feed effects on reg.2(2) name reg.20(1)(b) (Water Act 2003 s.49(3)
      # on WIA s.20(1)(c)): the law's text has two partners and stays apart
      changes =
        merged([
          feed("key-a", "reg.2(2)", :substituted, ["reg.20(1)(b)"], "reg.2(2)", ~D[2017-05-16]),
          feed("key-b", "reg.2(2)", :substituted, ["reg.20(1)(b)"], "reg.2(2)", ~D[2017-05-16]),
          text(@key, "reg.2(2)", :substituted, ~D[2017-05-16]),
          text("#{@by}:regulation-21", "reg.5", :substituted, ~D[2017-05-16])
        ])

      assert [%{target: "reg.2(2)", key: @key, twins: ["reg.2(2)"], stratum: _, kind: :to_read}] =
               MergeReview.invisible_splits(changes)
    end

    test "a row its parent's substitution no longer makes is apart by design" do
      # WSI 2013/755 Sch.4 para.406 on SI 2011/988 reg.29: the feed substitutes
      # reg.29; the law's text ends reg.29(5A), which the new quote does not make
      changes =
        merged([
          feed("key-a", "reg.29", :substituted, ["reg.20(1)(b)"], "reg.29", ~D[2017-05-16]),
          set("#{@key}#dropped", "reg.29(5A)", [
            {:law_text, :operation, :repealed},
            {:law_text, :level, :provision},
            {:law_text, :by, @by},
            {:commencement, :date, ~D[2017-05-16]}
          ])
        ])

      assert [%{target: "reg.29(5A)", kind: :dropped_under_parent}] =
               MergeReview.invisible_splits(changes)
    end

    test "a law-text-only change with no feed claim naming its provision is no hit" do
      changes = merged([text(@key, "reg.2(2)", :substituted, ~D[2017-05-16])])
      assert MergeReview.invisible_splits(changes) == []
    end
  end

  test "a summary per group counts each check" do
    changes =
      merged([
        text(@key, "reg.2(2B)", :substituted, ~D[2017-05-16]),
        feed("key-a", "reg.2(2B)", :substituted, ["reg.20(1)(b)"], "reg.2(2)", ~D[2017-05-16])
      ])

    [entry] = MergeGate.entries(@law, changes)
    summary = MergeReview.summary([MergeReview.checks(entry, changes)])
    assert summary =~ "named 1/1"
    assert summary =~ "one operation family 1/1"
  end

  describe "a group's proposed name, by shape (dry run)" do
    @named %{
      named: true,
      one_family: true,
      cites_law: nil,
      dates_agree: true,
      placed_related: false,
      partners: 0,
      naming: 0,
      dropped: false
    }

    test "a lent group whose every change names the feed's own amending provision, one family, dates not apart" do
      assert {:known, name} =
               MergeReview.propose(
                 "a joined event lent to a provision its effect doesn't name",
                 "UK_x",
                 [@named, @named]
               )

      assert name =~ "by design"
    end

    test "a lent group with the feed naming nothing or a date apart is named for the shapes it holds" do
      assert {:known, name} =
               MergeReview.propose(
                 "a joined event lent to a provision its effect doesn't name",
                 "UK_x",
                 [
                   @named,
                   %{@named | named: nil},
                   %{@named | dates_agree: false}
                 ]
               )

      assert name =~ "naming no amending provision" and name =~ "Commencement reader's"
      refute name =~ "dropped row"
    end

    test "one change failing its class's shape leaves the group to read" do
      assert MergeReview.propose(
               "a joined event lent to a provision its effect doesn't name",
               "UK_x",
               [
                 @named,
                 %{@named | named: false}
               ]
             ) == nil
    end

    test "a group of a cause with no rule is left to read" do
      assert MergeReview.propose("candidate", "UK_x", [@named]) == nil
    end

    test "unjoined or markup alone with nothing beside it to join stands alone; with a partner it is read" do
      alone = %{@named | named: nil, partners: 0}
      assert {:known, _} = MergeReview.propose("unjoined", "UK_x", [alone])
      assert {:known, _} = MergeReview.propose("markup alone", "UK_x", [alone])

      assert MergeReview.propose("unjoined", "UK_x", [alone, %{alone | partners: 1, naming: 1}]) ==
               nil
    end

    test "unjoined beside feed effects: none naming its amending provision, other events; two or more, kept apart by design; one, read" do
      beside = %{@named | named: nil, partners: 1}
      assert {:known, other} = MergeReview.propose("unjoined", "UK_x", [%{beside | naming: 0}])
      assert other =~ "other amending provisions"
      assert {:known, several} = MergeReview.propose("unjoined", "UK_x", [%{beside | naming: 2}])
      assert several =~ "several"
      assert MergeReview.propose("unjoined", "UK_x", [%{beside | naming: 1}]) == nil
    end

    test "markup alone by the Water Act 2003 is its read-as modification's editorial text" do
      assert {:known, name} =
               MergeReview.propose("markup alone", "UK_ukpga_2003_37", [
                 %{@named | cites_law: true}
               ])

      assert name =~ "s.36(2)"
    end
  end
end
