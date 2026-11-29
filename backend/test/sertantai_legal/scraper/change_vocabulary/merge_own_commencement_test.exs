defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergeOwnCommencementTest do
  @moduledoc "The law's own commencement read twice joins as one change (CV-S09 round 3, M1)."
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Claim}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Merge.OwnCommencement

  @law "UK_nisr_1999_305"

  defp change(key, target, claims),
    do: %Change{
      key: key,
      target: target,
      claims: for({s, a, v} <- claims, do: %Claim{source: s, attribute: a, value: v, ref: key})
    }

  test "the feed's coming into force by the law itself joins the reader's record of the same day" do
    own =
      change("#{@law}:commencement:reg.20@1999-09-20", "reg.20", [
        {:commencement, :operation, :commenced},
        {:commencement, :date, ~D[1999-09-20]}
      ])

    feed =
      change("k-feed", "reg.20", [
        {:feed, :operation, :commenced},
        {:feed, :by, @law},
        {:feed, :date, ~D[1999-09-20]}
      ])

    assert [joined] = OwnCommencement.join([own, feed], @law)
    assert joined.key == own.key
    assert "k-feed" in joined.aliases
    assert Change.value(joined, :feed, :by) == @law
  end

  test "another law's commencement, or another day, stays apart" do
    own =
      change("#{@law}:commencement:reg.20@1999-09-20", "reg.20", [
        {:commencement, :date, ~D[1999-09-20]}
      ])

    order =
      change("k-order", "reg.20", [
        {:feed, :operation, :commenced},
        {:feed, :by, "UK_nisr_1999_999"},
        {:feed, :date, ~D[1999-09-20]}
      ])

    later =
      change("k-later", "reg.20", [
        {:feed, :operation, :commenced},
        {:feed, :by, @law},
        {:feed, :date, ~D[2000-01-01]}
      ])

    assert length(OwnCommencement.join([own, order, later], @law)) == 3
  end

  test "the feed's coming into force by the order the reader read joins it (ukpga 2007/19 s.2(4), SI 2008/401)" do
    law = "UK_ukpga_2007_19"

    own =
      change("#{law}:commencement:s.2(4)@2008-04-06", "s.2(4)", [
        {:commencement, :date, ~D[2008-04-06]},
        {:commencement, :commenced_by, "UK_uksi_2008_401"}
      ])

    feed =
      change("k-feed", "s.2(4)", [
        {:feed, :operation, :commenced},
        {:feed, :by, "UK_uksi_2008_401"},
        {:feed, :date, ~D[2008-04-06]}
      ])

    assert [joined] = OwnCommencement.join([own, feed], law)
    assert "k-feed" in joined.aliases
  end

  describe "the feed first (Waste, Water and Climate: Merge, Decision 1)" do
    # NISR 2011/127 reg.28: the Reader reads 2011-04-08 (the paragraph
    # delaying it is omitted from the current text); the feed has 2014-01-01
    @nisr "UK_nisr_2011_127"
    @own "UK_nisr_2011_127:commencement:reg.28@2011-04-08"

    defp reader(key, target, date),
      do:
        change(key, target, [
          {:commencement, :operation, :commenced},
          {:commencement, :date, date}
        ])

    defp fed(key, target, by, date),
      do:
        change(key, target, [
          {:feed, :operation, :commenced},
          {:feed, :by, by},
          {:feed, :date, date}
        ])

    test "on a row the feed dates, the Reader's other date gives way to the feed's" do
      changes = [
        reader(@own, "reg.28", ~D[2011-04-08]),
        fed("k-2014", "reg.28", @nisr, ~D[2014-01-01])
      ]

      assert [%{key: "k-2014", aliases: aliases}] =
               OwnCommencement.feed_first(changes, @nisr, MapSet.new())

      assert @own in aliases
    end

    test "a proven feed error: nothing gives way, the feed's record kept as the error's evidence" do
      # (the commencement check proves each register entry against the
      # stored feed record: dropping it staled 416 entries, 2026-11-29)
      changes = [
        reader(@own, "reg.28", ~D[2011-04-08]),
        fed("k-2014", "reg.28", @nisr, ~D[2014-01-01])
      ]

      assert OwnCommencement.feed_first(changes, @nisr, MapSet.new(["reg.28"])) == changes
    end

    test "a row the feed does not date keeps the Reader's; a joined day stays" do
      joined =
        OwnCommencement.join(
          [reader(@own, "reg.28", ~D[2014-01-01]), fed("k", "reg.28", @nisr, ~D[2014-01-01])],
          @nisr
        )

      alone = reader("#{@nisr}:commencement:reg.29@2011-04-08", "reg.29", ~D[2011-04-08])

      assert OwnCommencement.feed_first(joined ++ [alone], @nisr, MapSet.new()) ==
               joined ++ [alone]
    end

    test "the Reader's stage on a day the feed holds joins it; its other stage gives way" do
      joined =
        OwnCommencement.join(
          [
            reader(@own, "reg.28", ~D[2011-04-08]),
            reader("#{@nisr}:commencement:reg.28@2014-01-01", "reg.28", ~D[2014-01-01]),
            fed("k-2014", "reg.28", @nisr, ~D[2014-01-01])
          ],
          @nisr
        )

      assert [%{key: "UK_nisr_2011_127:commencement:reg.28@2014-01-01", aliases: aliases}] =
               OwnCommencement.feed_first(joined, @nisr, MapSet.new())

      assert @own in aliases and "k-2014" in aliases
    end

    test "a feed record with no date (prospective) dates nothing: the Reader's stays" do
      undated = change("k-pros", "reg.28", [{:feed, :operation, :commenced}, {:feed, :by, @nisr}])
      changes = [reader(@own, "reg.28", ~D[2011-04-08]), undated]
      assert OwnCommencement.feed_first(changes, @nisr, MapSet.new()) == changes
    end
  end
end
