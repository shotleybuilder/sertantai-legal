defmodule SertantaiLegal.Scraper.ChangeVocabulary.LabelFoldTest do
  @moduledoc """
  The label fold's rules found by CV-S09 round 1 (`Label`, `Label.Start`,
  `Label.Day`): a provision labelled from when it exists, a commencement for
  one territory (C13), a partial commencement on the start day, a whole
  substitution ending a partial status, a removal in part with its words
  gone, a version's split on its own day (C3), and `commenced_by` its own
  label (Jason 2026-10-30).
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Claim, Evidence, Label}

  @law "UK_ukpga_1984_3"

  defp change(target, op, date, opts \\ []) do
    %Change{
      key: Keyword.get(opts, :key, "k-#{target}-#{op}-#{date}"),
      target: target,
      claims:
        for(
          {s, a, v} <- Keyword.get(opts, :claims, []),
          do: %Claim{source: s, attribute: a, value: v, ref: "k"}
        ),
      resolved: %Evidence.Resolved{
        operation: op,
        level: Keyword.get(opts, :level, :provision),
        territory: Keyword.get(opts, :territory),
        date: date,
        by: Keyword.get(opts, :by),
        commenced_by: Keyword.get(opts, :commenced_by),
        retained: Keyword.get(opts, :retained, false),
        partial: Keyword.get(opts, :partial, false),
        saved: false,
        sources: Keyword.get(opts, :sources, %{operation: :law_text})
      }
    }
  end

  defp fold(id, changes, provision \\ %{}),
    do:
      id
      |> Label.fold(
        Map.merge(%{law: @law, extent: "E+W", start: ~D[1984-05-13]}, provision),
        changes
      )
      |> Enum.map(&Map.delete(&1, :tiers))

  defp p(from, to, status, iff, by, territory, commenced_by \\ []),
    do: %{
      valid_from: from,
      valid_to: to,
      status: status,
      in_force_from: iff,
      changed_by: by,
      commenced_by: commenced_by,
      territory: territory
    }

  describe "a provision is labelled from when it exists (KI-insert)" do
    test "inserted later: from its insertion, never its law's start; the law's own commencement doesn't reach it" do
      changes = [
        change("s.1A", :commenced, ~D[1984-05-13], by: @law, commenced_by: @law),
        change("s.1A", :inserted, ~D[2004-09-19], by: "UK_ukpga_2000_37")
      ]

      assert fold("s.1A(b)", changes) == [
               p(~D[2004-09-19], nil, :in_force, ~D[2004-09-19], ["UK_ukpga_2000_37"], "E+W")
             ]
    end

    test "its insertion's territory (C14)" do
      changes = [
        change("reg.2A", :inserted, ~D[2020-12-31], by: "UK_uksi_2019_696", territory: "E+W+S")
      ]

      assert [%{valid_from: ~D[2020-12-31], territory: "E+W+S"}] =
               fold("reg.2A(11)", changes, %{extent: "E+W+S+NI"})
    end

    test "a legacy markup Addition alone never moves it (OSRPA ss.4–16)" do
      changes = [
        change("s.9", :inserted, ~D[1996-01-01],
          key: "d30p542",
          by: "UK_uksi_1992_3004",
          sources: %{operation: :markup}
        )
      ]

      assert [%{valid_from: ~D[1984-05-13]} | _] = fold("s.9(3)", changes)
    end
  end

  describe "a commencement for one territory (C13)" do
    defp for_territory(t), do: [{:feed, :in_force_for, t}, {:feed, :qualification, "territory"}]

    test "in force there, each commencement a version; commenced_by the orders" do
      changes = [
        change("s.1A", :inserted, ~D[2004-09-19],
          by: "UK_ukpga_2000_37",
          commenced_by: "UK_uksi_2004_2173",
          partial: true,
          claims: for_territory("E")
        ),
        change("s.1A", :commenced, ~D[2005-05-28],
          key: "k@2005",
          by: "UK_ukpga_2000_37",
          commenced_by: "UK_wsi_2005_423",
          partial: true,
          claims: for_territory("W")
        )
      ]

      assert fold("s.1A(b)", changes) == [
               p(
                 ~D[2004-09-19],
                 ~D[2005-05-28],
                 :in_force,
                 ~D[2004-09-19],
                 ["UK_ukpga_2000_37"],
                 "E",
                 ["UK_uksi_2004_2173"]
               ),
               p(
                 ~D[2005-05-28],
                 nil,
                 :in_force,
                 ~D[2005-05-28],
                 ["UK_ukpga_2000_37"],
                 "E+W",
                 ["UK_wsi_2005_423"]
               )
             ]
    end

    test "prospective, then in force for E+W+S, then NI (2007/19 s.2(1)(d))" do
      changes = [
        change("s.2(1)(d)", :commenced, ~D[2011-09-01],
          commenced_by: "UK_uksi_2011_1867",
          partial: true,
          claims: for_territory("E+W+S")
        ),
        change("s.2(1)(d)", :commenced, ~D[2012-09-03],
          commenced_by: "UK_nisr_2012_286",
          partial: true,
          claims: for_territory("NI")
        )
      ]

      assert [
               %{status: :prospective, territory: "E+W+S+NI"},
               %{status: :in_force, territory: "E+W+S", commenced_by: ["UK_uksi_2011_1867"]},
               %{status: :in_force, territory: "E+W+S+NI", commenced_by: ["UK_nisr_2012_286"]}
             ] =
               fold("s.2(1)(d)", changes, %{
                 law: "UK_ukpga_2007_19",
                 extent: "E+W+S+NI",
                 start: ~D[2007-07-26]
               })
    end
  end

  describe "a row partly in force, fully commenced one territory at a time (Decision 2, Maritime Safety: Label fold)" do
    defp complete_for(t),
      do: [{:feed, :in_force_for, t}, {:feed, :qualification, "complete + territory"}]

    @msa %{law: "UK_ukpga_1995_21", extent: "E+W+S+NI", start: ~D[1996-01-01]}

    # MSA 1995 s.85(8): inserted by 2006 c.28, partly in force; wholly for W
    # (WSI 2007/204), then for E, S, NI (SI 2007/1375)
    test "stays partly in force until every territory is fully in force (MSA 1995 s.85(8))" do
      changes = [
        change("s.85(8)", :inserted, ~D[2006-07-19], by: "UK_ukpga_2006_28", partial: true),
        change("s.85(8)", :commenced, ~D[2007-04-02],
          key: "k@2007-04",
          by: "UK_ukpga_2006_28",
          commenced_by: "UK_wsi_2007_204",
          claims: complete_for("W")
        ),
        change("s.85(8)", :commenced, ~D[2007-07-01],
          key: "k@2007-07",
          by: "UK_ukpga_2006_28",
          commenced_by: "UK_uksi_2007_1375",
          claims: complete_for("E+S+NI")
        )
      ]

      assert [
               %{
                 valid_from: ~D[2006-07-19],
                 valid_to: ~D[2007-07-01],
                 status: :in_force_partial,
                 territory: "E+W+S+NI"
               },
               %{
                 valid_from: ~D[2007-07-01],
                 status: :in_force,
                 in_force_from: ~D[2007-07-01],
                 territory: "E+W+S+NI",
                 commenced_by: ["UK_uksi_2007_1375"]
               }
             ] = fold("s.85(8)(c)", changes, @msa)
    end

    test "on a prospective row, wholly for one territory is in force there (C13)" do
      changes = [
        change("s.85(8)", :commenced, ~D[2007-04-02],
          commenced_by: "UK_wsi_2007_204",
          claims: complete_for("W")
        )
      ]

      assert [%{status: :prospective}, %{status: :in_force, territory: "W"}] =
               fold(
                 "s.85(8)",
                 changes,
                 %{@msa | start: ~D[2007-01-01]} |> Map.put(:start_dated, true)
               )
               |> Enum.filter(&(&1.valid_from >= ~D[2007-01-01]))
    end
  end

  test "a partial commencement on the start day: partly in force, not prospective (SI 1992/3004 reg.20(2))" do
    changes = [
      change("reg.20(2)", :commenced, ~D[1993-01-01], partial: true),
      change("reg.20(2)", :commenced, ~D[1996-01-01])
    ]

    assert [
             %{status: :in_force_partial, valid_to: ~D[1996-01-01]},
             %{status: :in_force, in_force_from: ~D[1996-01-01]}
           ] = fold("reg.20(2)", changes, %{start: ~D[1993-01-01], law: "UK_uksi_1992_3004"})
  end

  test "a part commenced before its section's own full commencement: the section partly in force from then (Waste, Water and Climate: Label fold, Decision 4: NERC 2006 s.61)" do
    order = "UK_uksi_2007_816"

    changes = [
      change("s.61", :commenced, ~D[2007-05-10], commenced_by: order),
      change("s.61(1)", :commenced, ~D[2006-10-01],
        partial: true,
        commenced_by: "UK_uksi_2006_2541"
      ),
      change("s.61(1)", :commenced, ~D[2007-05-10], commenced_by: order),
      change("s.61(2)", :commenced, ~D[2007-05-10], commenced_by: order)
    ]

    provision = %{start: ~D[2006-03-30], law: "UK_ukpga_2006_16"}

    assert [
             %{status: :prospective, valid_to: ~D[2006-10-01]},
             %{status: :in_force_partial, valid_from: ~D[2006-10-01], valid_to: ~D[2007-05-10]},
             %{status: :in_force, in_force_from: ~D[2007-05-10]}
           ] = fold("s.61", changes, provision)

    # the part's sibling keeps its own commencement
    assert [%{status: :prospective}, %{status: :in_force, valid_from: ~D[2007-05-10]}] =
             fold("s.61(2)", changes, provision)

    # its own commencement for one territory: no partial period from its
    # parts (ukpga 2003/33 s.10(2), commenced for S by SSI 2005/52)
    territorial = [
      change("s.61", :commenced, ~D[2007-05-10], commenced_by: order, territory: "S")
      | tl(changes)
    ]

    refute Enum.any?(fold("s.61", territorial, provision), &(&1.valid_from == ~D[2006-10-01]))

    # every part wholly in force that day: the sources disagree on the
    # day, the provision is not partly in force (SI 2025/1218 reg.4, its
    # paragraphs 2027-05-18 by its clause, reg.4 2027-05-19 by the feed)
    all_parts = [
      change("s.61", :commenced, ~D[2007-05-10], commenced_by: order),
      change("s.61(1)", :commenced, ~D[2006-10-01], commenced_by: order),
      change("s.61(2)", :commenced, ~D[2006-10-01], commenced_by: order)
    ]

    refute Enum.any?(fold("s.61", all_parts, provision), &(&1.status == :in_force_partial))
  end

  test "a whole substitution fully in force ends a partial status (HSWA s.10, SI 2008/960)" do
    changes = [
      change("s.10", :commenced, ~D[1974-10-01], partial: true),
      change("s.10", :substituted, ~D[2008-04-01], by: "UK_uksi_2008_960")
    ]

    assert [
             %{status: :prospective},
             %{status: :in_force_partial},
             %{status: :in_force, in_force_from: ~D[2008-04-01], changed_by: ["UK_uksi_2008_960"]}
           ] =
             fold("s.10(1)", changes, %{
               start: ~D[1974-07-31],
               law: "UK_ukpga_1974_37",
               # the text held predates the substitution: s.10(1) was there
               valid: ~D[2005-01-01]
             })
  end

  describe "a removal in part (C7)" do
    test "its words gone: a words repeal, a version (Factories Act 1961 s.125(2)(j))" do
      changes = [
        change("s.125(2)(j)", :repealed_in_part, ~D[1996-01-01], by: "UK_uksi_1995_2923")
      ]

      assert [
               _,
               %{
                 status: :in_force,
                 in_force_from: ~D[1996-01-01],
                 changed_by: ["UK_uksi_1995_2923"]
               }
             ] =
               fold("s.125(2)(j)", changes)
    end

    test "its text retained: partly in force" do
      changes = [change("reg.1A", :repealed_in_part, ~D[2021-01-01], retained: true)]
      assert [_, %{status: :in_force_partial}] = fold("reg.1A", changes)
    end
  end

  test "a version splits on the day the versions split; the other's repeal never reaches it (C3)" do
    changes = [
      change("reg.19", :repealed, ~D[2027-01-20], by: "UK_uksi_2026_867", territory: "NI")
    ]

    changes = [%{hd(changes) | resolved: %{hd(changes).resolved | saved: true}}]

    assert fold("reg.19(1)(b)(ii)[NI]", changes, %{
             law: "UK_uksi_2008_1597",
             extent: "E+W+S+NI",
             start: ~D[2009-12-29],
             version: "NI",
             version_start: ~D[2020-12-31]
           }) == [
             p(~D[2009-12-29], ~D[2020-12-31], :in_force, ~D[2009-12-29], [], "E+W+S+NI"),
             p(~D[2020-12-31], ~D[2027-01-20], :in_force, ~D[2009-12-29], [], "NI"),
             p(~D[2027-01-20], nil, :repealed_saved, nil, ["UK_uksi_2026_867"], "NI")
           ]
  end

  test "the most specific commencement governs: an ancestor's never reaches a provision commenced in its own right (2007/19 s.2(1)(d))" do
    changes = [
      change("s.2(1)", :commenced, ~D[2008-04-06], commenced_by: "UK_uksi_2008_401"),
      change("s.2(1)(d)", :commenced, ~D[2011-09-01], commenced_by: "UK_uksi_2011_1867")
    ]

    assert [%{status: :prospective, valid_to: ~D[2011-09-01]}, %{status: :in_force}] =
             fold("s.2(1)(d)", changes, %{law: "UK_ukpga_2007_19", start: ~D[2007-07-26]})
  end

  test "commenced_by: a commencing order, apart from the laws that made the text (HSWA s.78)" do
    changes = [change("s.78", :commenced, ~D[1975-04-01], commenced_by: "UK_uksi_1974_1439")]

    assert [
             %{status: :prospective},
             %{changed_by: [], commenced_by: ["UK_uksi_1974_1439"], in_force_from: ~D[1975-04-01]}
           ] = fold("s.78", changes, %{law: "UK_ukpga_1974_37", start: ~D[1974-07-31]})
  end

  test "the markup's Prospective holds only as at the text's valid day (NISR 1997/248, a made version)" do
    changes = [change("reg.11", :commenced, ~D[1997-07-01])]

    assert [%{status: :in_force}] =
             fold("reg.11(9)", changes, %{
               law: "UK_nisr_1997_248",
               extent: "NI",
               start: ~D[1997-07-01],
               prospective: true,
               valid: ~D[1997-05-20]
             })
  end

  describe "undated changes and the start's tiers" do
    test "an undated whole insertion on an ancestor: the inserting law, no date when the start is only the law's (HSWA s.25A(1))" do
      changes = [change("s.25A", :inserted, nil, by: "UK_ukpga_1987_43")]

      assert [
               %{
                 status: :in_force,
                 in_force_from: nil,
                 changed_by: ["UK_ukpga_1987_43"]
               }
             ] =
               fold("s.25A(1)", changes, %{
                 law: "UK_ukpga_1974_37",
                 start: ~D[1974-07-31],
                 start_from_law: true
               })
    end

    test "a repealed provision comes back with its ancestor's later whole substitution, where it shows text (SI 2022/1378 reg.9(9))" do
      changes = [
        change("reg.9(9)", :repealed, ~D[2023-04-01], by: "UK_uksi_2023_247"),
        change("reg.9", :substituted, ~D[2024-04-01], by: "UK_uksi_2024_322")
      ]

      provision = %{law: "UK_uksi_2022_1378", start: ~D[2022-12-21], extent: "E+W+S"}

      assert [_, %{status: :repealed}, %{status: :in_force, changed_by: ["UK_uksi_2024_322"]}] =
               fold("reg.9(9)", changes, Map.put(provision, :shows_text, true))

      assert [_, %{status: :repealed}] = fold("reg.9(9)", changes, provision)
    end

    test "an undated substitution after an undated insertion made its text (CLP Art 25(7))" do
      changes = [
        change("art.Article 25(7)", :inserted, nil, by: "UK_eur_2017_542"),
        change("art.Article 25(7)", :substituted, nil, by: "UK_eur_2020_11")
      ]

      assert [%{changed_by: ["UK_eur_2020_11"]}] =
               fold("art.Article 25(7)", changes, %{law: "UK_eur_2008_1272"})
    end

    test "an unknown extent leaves no remainder to a territorial repeal (SI 1987/605)" do
      changes = [
        change("*", :repealed, ~D[1988-05-17], by: "UK_uksi_1988_712", territory: "E+W+S")
      ]

      assert [_, %{status: :repealed, territory: "nowhere"}] =
               fold("reg.5", changes, %{
                 law: "UK_uksi_1987_605",
                 extent: nil,
                 start: ~D[1987-05-01]
               })
    end

    test "a change the markup marks in the text with no operation of its own is a version (Factories Act 1961 s.125(6))" do
      c =
        change("s.125(6)", nil, ~D[1989-01-01],
          level: :words,
          by: "UK_uksi_1988_1655",
          claims: [{:markup, :level, :words}]
        )

      assert [_, %{in_force_from: ~D[1989-01-01], changed_by: ["UK_uksi_1988_1655"]}] =
               fold("s.125(6)", [c])
    end

    test "an earlier amendment to the amending law made the text too (C5; REACH Art 127E)" do
      changes = [
        change("art.Article 127E", :inserted, ~D[2020-12-31], by: "UK_uksi_2019_758"),
        change("art.Article 127E", nil, ~D[2020-12-31],
          key: "earlier",
          by: "UK_uksi_2019_858",
          claims: [{:feed, :earlier_amendment, true}]
        )
      ]

      assert [%{changed_by: ["UK_uksi_2019_758", "UK_uksi_2019_858"]}] =
               fold("art.Article 127E(8)(c)(i)", changes, %{
                 law: "UK_eur_2006_1907",
                 start: ~D[2006-12-18]
               })
    end

    test "a change whose level no source states never reaches what lies under it" do
      c = change("s.1", :inserted, ~D[2004-09-19], sources: %{operation: :feed, level: nil})
      assert [%{valid_from: ~D[1984-05-13]}] = fold("s.1(1)(a)", [c])
    end

    test "the start's tiers come from the changes behind it" do
      c =
        change("reg.2A", :inserted, ~D[2020-12-31], by: "UK_uksi_2019_696")
        |> then(&%{&1 | resolved: %{&1.resolved | tiers: %{date: :derived, by: :primary}}})

      [first] =
        Label.fold(
          "reg.2A(1)",
          %{law: "UK_uksi_2008_1597", extent: "E+W+S", start: ~D[2009-12-29]},
          [c]
        )

      assert first.tiers.in_force_from == :derived
      assert first.tiers.changed_by == :primary
    end
  end

  describe "when it exists, undated repeals and words changes, a field's tier" do
    test "it exists once everything holding it exists: the latest insertion starts it (HSWA s.51A(2E)(b))" do
      changes = [
        change("s.51A", :inserted, ~D[1998-07-01], by: "UK_ukpga_1997_42"),
        change("s.51A(2E)", :inserted, ~D[2005-04-07], by: "UK_ukpga_2005_15")
      ]

      assert [%{valid_from: ~D[2005-04-07], changed_by: ["UK_ukpga_2005_15"]}] =
               fold("s.51A(2E)(b)", changes, %{law: "UK_ukpga_1974_37", start: ~D[1974-07-31]})
    end

    test "an undated insertion by another law: its law's own commencements never reach it (HSWA s.34(6), Gas Act 1986)" do
      changes = [
        change("s.34(6)", :inserted, nil, by: "UK_ukpga_1986_44", territory: "E+W+S"),
        change("s.34(6)", :commenced, ~D[1975-01-01],
          key: "UK_ukpga_1974_37:commencement:s.34(6)@1975-01-01",
          commenced_by: "UK_uksi_1974_1439"
        )
      ]

      assert [
               %{
                 status: :in_force,
                 in_force_from: nil,
                 changed_by: ["UK_ukpga_1986_44"],
                 commenced_by: [],
                 territory: "E+W+S"
               }
             ] =
               fold("s.34(6)", changes, %{
                 law: "UK_ukpga_1974_37",
                 start: ~D[1974-07-31],
                 extent: "E+W+S+NI",
                 start_from_law: true
               })
    end

    test "an undated whole repeal with its text gone: repealed (CLP Art 25(5))" do
      changes = [change("art.Article 25(5)", :repealed, nil, by: "UK_eur_2011_286")]

      assert [%{status: :repealed, territory: "nowhere", changed_by: ["UK_eur_2011_286"]}] =
               fold("art.Article 25(5)", changes, %{
                 law: "UK_eur_2008_1272",
                 start: ~D[1900-01-01],
                 start_dated: false,
                 shows_text: false
               })
    end

    test "it comes back only where the text was revised after the change (NISR 1993/37 reg.3(1)(d))" do
      changes = [
        change("reg.3(1)(d)", :repealed, ~D[2015-06-01], by: "UK_nisr_2015_223"),
        change("reg.3", :substituted, ~D[2017-02-01], by: "UK_nisr_2016_427")
      ]

      p = %{law: "UK_nisr_1993_37", start: ~D[1993-03-08], extent: "NI", shows_text: true}

      assert [_, %{status: :repealed}] =
               fold("reg.3(1)(d)", changes, Map.put(p, :valid, ~D[1993-02-01]))

      assert [_, _, %{status: :in_force}] =
               fold("reg.3(1)(d)", changes, Map.put(p, :valid, ~D[2026-01-01]))
    end

    test "an undated words change on an undated start made its text (REACH Art 118(2)(c))" do
      c =
        change("art.Article 118(2)(c)", :substituted, nil, level: :words, by: "UK_eur_2008_1272")

      assert [%{changed_by: ["UK_eur_2008_1272"], in_force_from: nil}] =
               fold("art.Article 118(2)(c)", [c], %{
                 law: "UK_eur_2006_1907",
                 start: ~D[1900-01-01],
                 start_dated: false
               })
    end

    test "a field's tier changes only with its value; an emptied field has none" do
      commenced =
        change("reg.2", :commenced, ~D[1997-07-01])
        |> then(&%{&1 | resolved: %{&1.resolved | tiers: %{date: :primary}}})

      repeal =
        change("reg.2", :repealed, ~D[2006-08-01], by: "UK_nisr_2006_173")
        |> then(
          &%{
            &1
            | resolved: %{
                &1.resolved
                | tiers: %{date: :derived, by: :derived, operation: :derived}
              }
          }
        )

      [_, gone] =
        Label.fold(
          "reg.2(4)(b)(iv)",
          %{law: "UK_nisr_1997_248", extent: "NI", start: ~D[1997-07-01]},
          [
            commenced,
            repeal
          ]
        )

      assert gone.status == :repealed
      assert gone.tiers.commenced_by == nil
      assert gone.tiers.in_force_from == nil
      assert gone.tiers.changed_by == :derived
    end
  end

  describe "tiers, markup-only insertions, same-day changes" do
    test "a field's tier never comes from a change beyond the row's territory (an NI repeal the same day)" do
      sub =
        change("reg.12B", :substituted, ~D[2027-01-20], by: "UK_uksi_2026_867")
        |> then(&%{&1 | resolved: %{&1.resolved | tiers: %{date: :primary, by: :primary}}})

      ni =
        change("*", :repealed, ~D[2027-01-20], key: "ni", by: "UK_uksi_2026_867", territory: "NI")
        |> then(&%{&1 | resolved: %{&1.resolved | tiers: %{date: :derived, by: :derived}}})

      [_, last] =
        Label.fold(
          "reg.12B(2)(c)",
          %{
            law: "UK_uksi_2008_1597",
            extent: "E+W+S",
            start: ~D[2020-12-31],
            valid: ~D[2026-01-01]
          },
          [
            sub,
            ni
          ]
        )

      assert last.tiers.changed_by == :primary
      assert last.tiers.in_force_from == :primary
    end

    test "an insertion only the markup claims credits its law, but its own law's commencement stands (a legacy Addition marks substitutions too)" do
      c =
        change("s.15(1)", :inserted, nil,
          by: "UK_ukpga_1975_71",
          key: "d29p1270",
          sources: %{operation: :markup}
        )

      assert [%{status: :prospective}, %{status: :in_force, changed_by: ["UK_ukpga_1975_71"]}] =
               fold("s.15(1)", [c, change("s.15(1)", :commenced, ~D[1974-10-01])], %{
                 law: "UK_ukpga_1974_37",
                 start: ~D[1974-07-31],
                 start_from_law: true
               })
    end

    test "on the split a version takes its own territory, whatever narrowed the shared history (HSWA s.28(9)[NI])" do
      c = change("s.28(9)", :inserted, ~D[1976-01-01], by: "UK_ukpga_1975_71", territory: "E+W+S")

      assert [_, %{valid_from: ~D[2018-04-21], territory: "NI"}] =
               fold("s.28(9)[NI]", [c], %{
                 law: "UK_ukpga_1974_37",
                 start: ~D[1974-07-31],
                 extent: "E+W+S+NI",
                 version: "NI",
                 version_start: ~D[2018-04-21]
               })
    end

    test "a same-day whole repeal and substitution, the revised text showing it: the substitution governs (CLP Art 45(4))" do
      changes = [
        change("art.Article 45(4)", :repealed, ~D[2020-12-31],
          key: "rep",
          by: "UK_uksi_2019_720"
        ),
        change("art.Article 45(4)", :substituted, ~D[2020-12-31],
          key: "sub",
          by: "UK_uksi_2020_1567"
        )
      ]

      assert [_, %{status: :in_force, changed_by: ["UK_uksi_2019_720", "UK_uksi_2020_1567"]}] =
               fold("art.Article 45(4)", changes, %{
                 law: "UK_eur_2008_1272",
                 start: ~D[2008-12-16],
                 shows_text: true,
                 valid: ~D[2026-05-21]
               })
    end

    test "its own repeal whose level no source states, the text still showing: words repealed" do
      c =
        change("reg.23(1)(a)(ii)", :repealed, ~D[2020-12-31],
          by: "UK_uksi_2019_1347",
          sources: %{operation: :feed, level: nil}
        )

      assert [_, %{status: :in_force, in_force_from: ~D[2020-12-31]}] =
               fold("reg.23(1)(a)(ii)", [c], %{law: "UK_uksi_2018_816", shows_text: true})
    end

    test "an undated ancestor substitution on an undated start made its text (REACH Art 40(1)(a))" do
      c = change("art.Article 40(1)", :substituted, nil, by: "UK_eur_2008_1272")

      assert [%{changed_by: ["UK_eur_2008_1272"], in_force_from: nil}] =
               fold("art.Article 40(1)(a)", [c], %{
                 law: "UK_eur_2006_1907",
                 start: ~D[1900-01-01],
                 start_dated: false
               })
    end
  end

  describe "start tiers from the insertion opening it, makers' tiers kept, containers" do
    defp tiered(c, tiers), do: %{c | resolved: %{c.resolved | tiers: tiers}}

    test "an undated words repeal on an undated start made its text (CLP Art 54, EU 2019/1243)" do
      c = change("art.Article 54", :repealed, nil, level: :words, by: "UK_eur_2019_1243")

      assert [%{status: :in_force, changed_by: ["UK_eur_2019_1243"], in_force_from: nil}] =
               fold("art.Article 54", [c], %{
                 law: "UK_eur_2008_1272",
                 start: ~D[1900-01-01],
                 start_dated: false
               })
    end

    test "the start's status and territory tiers come from the insertion opening it, an own substitution beside it (CLP Art 25(7))" do
      changes = [
        change("art.Article 25(7)", :inserted, nil,
          by: "UK_eur_2017_542",
          sources: %{operation: :feed}
        )
        |> tiered(%{operation: :derived, by: :derived, territory: :derived}),
        change("art.Article 25(7)", :substituted, nil,
          by: "UK_eur_2020_11",
          sources: %{operation: :feed}
        )
        |> tiered(%{operation: :derived, by: :derived})
      ]

      [first] =
        Label.fold(
          "art.Article 25(7)",
          %{
            law: "UK_eur_2008_1272",
            extent: "E+W+S+NI",
            start: ~D[1900-01-01],
            start_dated: false
          },
          changes
        )

      assert first.changed_by == ["UK_eur_2020_11"]
      assert first.tiers.status == :derived
      assert first.tiers.territory == :derived
    end

    test "the current text's makers keep their tier when a later commencement credits them (HSWA s.43(6))" do
      changes = [
        change("s.43(6)", :inserted, nil, by: "UK_ukpga_1975_71", sources: %{operation: :markup})
        |> tiered(%{operation: :derived, by: :derived}),
        change("s.43(6)", :commenced, ~D[1975-01-01], commenced_by: "UK_uksi_1974_1439")
        |> tiered(%{date: :primary, commenced_by: :primary})
      ]

      periods =
        Label.fold(
          "s.43(6)",
          %{law: "UK_ukpga_1974_37", extent: "E+W+S", start: ~D[1974-07-31], prospective: true},
          changes
        )

      last = List.last(periods)
      assert last.changed_by == ["UK_ukpga_1975_71"]
      assert last.tiers.changed_by == :derived
    end

    test "a whole insertion of the Part holding it reaches it (REACH Art 139B, Title XVA)" do
      c = change("pt.15A", :inserted, ~D[2020-12-31], by: "UK_uksi_2019_758", territory: "E+W+S")

      assert [%{valid_from: ~D[2020-12-31], changed_by: ["UK_uksi_2019_758"], territory: "E+W+S"}] =
               fold("art.Article 139B(1)", [c], %{
                 law: "UK_eur_2006_1907",
                 extent: "E+W+S+NI",
                 containers: Label.containers("15A", nil)
               })

      # not held by it: never reached
      assert [%{changed_by: []}] = fold("art.Article 139B(1)", [c], %{containers: ["pt.15"]})
    end

    test "containers come nearest first, a Part written either way" do
      assert Label.containers("I", "1") == ["pt.I.ch.1", "pt.I"]
      assert Label.containers(nil, "1") == []

      c = change("pt.1", :repealed, ~D[2000-01-01], by: "UK_ukpga_1999_1")

      assert [_, %{status: :repealed}] =
               fold("s.3(1)", [c], %{containers: Label.containers("I", nil)})
    end
  end

  describe "a body held only as made, a provision coming back" do
    defp tiered6(c, tiers), do: %{c | resolved: %{c.resolved | tiers: tiers}}

    test "a body held only as made shows no later change: a repealed provision stays repealed (NISR 1993/37 reg.3(1)(d))" do
      changes = [
        change("reg.3(1)(d)", :repealed, ~D[2015-06-01], by: "UK_nisr_2015_223"),
        change("reg.3", :substituted, ~D[2017-02-01], by: "UK_nisr_2016_427")
      ]

      provision = %{law: "UK_nisr_1993_37", start: ~D[1993-03-08], extent: "NI", shows_text: true}

      assert [_, %{status: :repealed, changed_by: ["UK_nisr_2015_223"]}] =
               fold("reg.3(1)(d)", changes, Map.put(provision, :valid, nil))
    end

    test "a provision coming back takes its tiers from the change bringing it back" do
      changes = [
        change("reg.9(9)", :repealed, ~D[2023-04-01], by: "UK_uksi_2023_247"),
        change("reg.9", :substituted, ~D[2024-04-01], by: "UK_uksi_2024_322", territory: "E+W+S")
        |> tiered6(%{operation: :primary, by: :primary, date: :primary, territory: :primary})
      ]

      [_, _, back] =
        Label.fold(
          "reg.9(9)",
          %{law: "UK_uksi_2022_1378", start: ~D[2022-12-21], extent: "E+W+S", shows_text: true},
          changes
        )

      assert back.status == :in_force
      assert back.tiers.status == :primary
      assert back.tiers.changed_by == :primary
    end
  end

  describe "shared history before a split, whole repeals read as words, undated substituted text" do
    defp tiered7(c, tiers), do: %{c | resolved: %{c.resolved | tiers: tiers}}

    test "the history a version shares before its split takes a change narrower than the version (SI 2008/1597 reg.21(2)(a)[NI])" do
      # (the NI version's own text carries it: its markup there, round 8)
      c =
        change("reg.21(2)(a)", :substituted, ~D[2015-10-16],
          level: :words,
          by: "UK_uksi_2015_1682",
          territory: "E+W+S"
        )
        |> then(
          &%{
            &1
            | claims: [
                %Claim{source: :markup, attribute: :in_versions, value: ["NI"], ref: "k"}
                | &1.claims
              ]
          }
        )

      periods =
        fold("reg.21(2)(a)", [c], %{
          law: "UK_uksi_2008_1597",
          start: ~D[2009-12-29],
          extent: "E+W+S+NI",
          version: "NI",
          version_start: ~D[2020-12-31]
        })

      assert %{valid_from: ~D[2015-10-16], changed_by: ["UK_uksi_2015_1682"]} =
               Enum.find(periods, &(&1.valid_from == ~D[2015-10-16]))

      assert %{territory: "NI", changed_by: ["UK_uksi_2015_1682"]} = List.last(periods)
    end

    test "a whole repeal read as words tiers its in_force_from (SI 2018/816 reg.23(1)(a)(ii))" do
      c =
        change("reg.23(1)(a)(ii)", :repealed, ~D[2020-12-31],
          by: "UK_uksi_2019_1347",
          sources: %{level: nil}
        )
        |> tiered7(%{date: :derived, by: :derived})

      [_, v] =
        Label.fold(
          "reg.23(1)(a)(ii)",
          %{law: "UK_uksi_2018_816", extent: "E+W+S", start: ~D[2018-09-01], shows_text: true},
          [c]
        )

      assert v.in_force_from == ~D[2020-12-31]
      assert v.tiers.in_force_from == :derived
    end

    test "text another law substituted, undated, leaves its in_force_from unknown on the commencement (HSWA s.22(4), CPA 1987)" do
      changes = [
        change("s.22(4)", :substituted, nil, by: "UK_ukpga_1987_43"),
        change("s.22(4)", :commenced, ~D[1975-01-01], commenced_by: "UK_uksi_1974_1439")
      ]

      assert %{status: :in_force, in_force_from: nil, changed_by: ["UK_ukpga_1987_43"]} =
               List.last(
                 fold("s.22(4)", changes, %{
                   law: "UK_ukpga_1974_37",
                   start: ~D[1974-07-31],
                   prospective: true
                 })
               )
    end
  end

  describe "a version's text on the split" do
    defp with_claims(c, claims),
      do: %{
        c
        | claims:
            c.claims ++
              for(
                {src, a, v} <- claims,
                do: %Claim{source: src, attribute: a, value: v, ref: "k"}
              )
      }

    test "on the split a version's text is what its own territory or own text carries (HSWA s.23(4)[NI]; SI 2008/1597 reg.21(2)(a)[NI])" do
      ew =
        change("s.23(4)", :substituted, ~D[2006-10-01],
          level: :words,
          by: "UK_uksi_2005_1541",
          territory: "E+W"
        )
        |> with_claims([{:markup, :in_versions, ["E+W", "S"]}])

      provision = %{
        law: "UK_ukpga_1974_37",
        start: ~D[1975-01-01],
        extent: "E+W+S+NI",
        version: "NI",
        version_start: ~D[2018-07-30]
      }

      assert %{territory: "NI", in_force_from: ~D[1975-01-01], changed_by: []} =
               List.last(fold("s.23(4)", [ew], provision))

      carried = ew |> with_claims([{:markup, :in_versions, ["NI"]}])

      assert %{territory: "NI", in_force_from: ~D[2006-10-01], changed_by: ["UK_uksi_2005_1541"]} =
               List.last(fold("s.23(4)", [carried], provision))
    end

    test "a words amendment to an earlier amending provision on a Title reaches no row under it (REACH Art 127P(4B), SI 2020/1313)" do
      words =
        change("pt.14A", nil, ~D[2020-12-31], level: :words, by: "UK_uksi_2020_1313")
        |> with_claims([{:feed, :earlier_amendment, true}])

      refute Label.reaches?(%{words | target: "*"}, "art.Article 127P(4B)(a)")

      whole = %{words | resolved: %{words.resolved | level: :provision}, target: "*"}
      assert Label.reaches?(whole, "art.Article 127P(4B)(a)")
    end

    test "a disambiguated row's own number is not a provision holding it (HSWA s.50(4)n1)" do
      c = change("s.50(4)", :inserted, ~D[2014-04-01], by: "UK_ukpga_2013_32")
      refute Label.reaches?(c, "s.50(4)n1")
      assert Label.reaches?(%{c | target: "s.50"}, "s.50(4)n1")
    end
  end

  describe "split histories and texts gone" do
    test "on the split a change whose markup sits in other versions only is not the version's text, its territory unstated (HSWA s.51A(2)(c)[S])" do
      words =
        change("s.51A(2)(c)", :substituted, ~D[2012-01-16],
          level: :words,
          by: "UK_ukpga_2011_13",
          commenced_by: "UK_uksi_2011_3019"
        )
        |> with_claims([{:markup, :in_versions, ["E+W"]}])

      periods =
        fold("s.51A(2)(c)", [words], %{
          law: "UK_ukpga_1974_37",
          start: ~D[1998-07-01],
          extent: "E+W+S",
          version: "S",
          version_start: ~D[2013-10-07]
        })

      # the shared history keeps it (the union's text, round 7)
      assert %{changed_by: ["UK_ukpga_2011_13"]} =
               Enum.find(periods, &(&1.valid_from == ~D[2012-01-16]))

      assert %{territory: "S", in_force_from: ~D[1998-07-01], changed_by: []} =
               List.last(periods)
    end

    test "inserted the same day by laws for different territories: the history before the split is their union (HSWA s.23(4)(a)[S])" do
      changes = [
        change("s.23(4)(a)", :inserted, ~D[2006-10-01],
          by: "UK_uksi_2005_1541",
          territory: "E+W"
        ),
        change("s.23(4)(a)", :inserted, ~D[2006-10-01], by: "UK_ssi_2006_475", territory: "S")
      ]

      periods =
        fold("s.23(4)(a)", changes, %{
          law: "UK_ukpga_1974_37",
          start: ~D[1975-01-01],
          extent: "E+W+S",
          version: "S",
          version_start: ~D[2018-07-30]
        })

      assert [first | _] = periods

      assert %{
               valid_from: ~D[2006-10-01],
               territory: "E+W+S",
               changed_by: ["UK_ssi_2006_475", "UK_uksi_2005_1541"]
             } = first

      assert %{territory: "S"} = List.last(periods)
    end

    test "words changed the same day for the version's territory and for others: the history keeps the union (HSWA s.51A(3)(b)[S], round 10)" do
      changes = [
        change("s.51A(3)(b)", :substituted, ~D[2013-04-01],
          level: :words,
          by: "UK_asp_2012_8",
          territory: "S"
        ),
        change("s.51A(3)(b)", :substituted, ~D[2013-04-01],
          level: :words,
          by: "UK_uksi_2013_602",
          territory: "E+W+NI"
        )
      ]

      periods =
        fold("s.51A(3)(b)", changes, %{
          law: "UK_ukpga_1974_37",
          start: ~D[1998-07-01],
          extent: "E+W+S",
          version: "S",
          version_start: ~D[2013-10-07]
        })

      assert %{territory: "E+W+S"} = Enum.find(periods, &(&1.valid_from == ~D[2013-04-01]))
      assert %{territory: "S"} = List.last(periods)
    end

    test "a whole substitution whose new text no longer holds it, its text gone: repealed by the substituting law (CLP Art 37A, round 10)" do
      sub =
        change("art.Article 37A", :substituted, ~D[2026-05-21],
          by: "UK_uksi_2026_484",
          territory: "E+W+S"
        )
        |> with_claims([{:markup, :placed, true}, {:markup, :omitted, true}])

      provision = %{
        law: "UK_eur_2008_1272",
        start: ~D[2020-12-31],
        extent: "E+W+S",
        valid: ~D[2026-05-21]
      }

      assert %{status: :repealed, territory: "nowhere", changed_by: ["UK_uksi_2026_484"]} =
               List.last(fold("art.Article 37A", [sub], provision))

      # its text still showing: the new text holds it, a version
      assert %{status: :in_force, changed_by: ["UK_uksi_2026_484"]} =
               List.last(fold("art.Article 37A", [sub], Map.put(provision, :shows_text, true)))
    end

    test "a version split the day its territory is repealed: repealed, not its own territory in force (HSWA s.14(7)[NI])" do
      saved = fn c -> %{c | resolved: %{c.resolved | saved: true}} end

      changes = [
        change("s.14(7)", :repealed, ~D[2017-06-15], by: "UK_uksi_2016_1142", territory: "E+W+NI")
        |> then(saved),
        change("s.14(7)", :repealed, ~D[2017-06-15], by: "UK_asp_2016_2", territory: "S")
      ]

      assert %{status: :repealed_saved, territory: "NI", changed_by: ["UK_uksi_2016_1142"]} =
               List.last(
                 fold("s.14(7)", changes, %{
                   law: "UK_ukpga_1974_37",
                   start: ~D[1975-01-01],
                   extent: "E+W+S+NI",
                   version: "NI",
                   version_start: ~D[2017-06-15]
                 })
               )
    end

    test "revoked except for some purposes, its text gone: repealed (saved), not partly in force (SI 2009/716 reg.15)" do
      revoked =
        change("reg.15", :repealed_in_part, ~D[2015-06-01],
          by: "UK_uksi_2013_1506",
          partial: true
        )
        |> then(&%{&1 | resolved: %{&1.resolved | saved: true}})

      provision = %{law: "UK_uksi_2009_716", start: ~D[2009-04-06], extent: "E+W+S"}

      assert %{status: :repealed_saved, changed_by: ["UK_uksi_2013_1506"]} =
               List.last(fold("reg.15", [revoked], provision))

      # removed wholly later by the same law: partly in force until then
      # (round 10: HSWA s.47(5), ERRA 2013)
      whole =
        change("reg.15", :repealed, ~D[2016-01-01], by: "UK_uksi_2013_1506")
        |> then(&%{&1 | resolved: %{&1.resolved | saved: true}})

      assert [_, %{status: :in_force_partial}, %{status: :repealed_saved}] =
               fold("reg.15", [revoked, whole], provision)

      # its text still showing: partly in force for those purposes (C7)
      assert %{status: :in_force_partial} =
               List.last(fold("reg.15", [revoked], Map.put(provision, :shows_text, true)))
    end

    test "inserted into a provision not yet in force: prospective until its law commences it (2007/19 s.7(3)(aa), Jason 2026-10-30)" do
      changes = [
        change("s.7(3)(aa)", :inserted, ~D[2008-04-01], by: "UK_uksi_2008_912"),
        change("s.7(3)(aa)", :commenced, ~D[2008-04-06],
          key: "UK_ukpga_2007_19:commencement:s.7(3)(aa)@2008-04-06",
          commenced_by: "UK_uksi_2008_401"
        )
      ]

      assert [
               %{valid_from: ~D[2008-04-01], status: :prospective, changed_by: []},
               %{
                 valid_from: ~D[2008-04-06],
                 status: :in_force,
                 in_force_from: ~D[2008-04-06],
                 changed_by: ["UK_uksi_2008_912"],
                 commenced_by: ["UK_uksi_2008_401"]
               }
             ] =
               fold("s.7(3)(aa)", changes, %{
                 law: "UK_ukpga_2007_19",
                 start: ~D[2007-07-26],
                 extent: "E+W+S+NI"
               })
    end
  end

  describe "a Part row keeps its own heading changes" do
    test "words substituted in a Part's heading open a period on it; a change on the Part holding a row still reaches the row" do
      heading =
        change("pt.3", :substituted, ~D[2020-12-31], level: :words, by: "UK_uksi_2019_1347")

      assert [
               _,
               %{
                 valid_from: ~D[2020-12-31],
                 in_force_from: ~D[2020-12-31],
                 changed_by: ["UK_uksi_2019_1347"]
               }
             ] =
               fold("pt.3", [heading], %{containers: ["pt.3"]})

      whole = change("pt.3", :repealed, ~D[2021-01-01], by: "UK_uksi_2020_9")

      assert [_, %{valid_from: ~D[2021-01-01], status: :repealed}] =
               fold("reg.10", [whole], %{containers: ["pt.3"]})
    end
  end

  describe "versions part when their texts do" do
    alias SertantaiLegal.Scraper.ChangeVocabulary.Label.Version

    test "the first day a change under the versioned provision is marked up in some versions' text only" do
      gb =
        change("s.16(1A)", :inserted, ~D[2006-04-01],
          territory: "E+W+S",
          claims: [{:markup, :in_versions, ["E+W+S"]}]
        )

      both =
        change("s.16(2)", :substituted, ~D[2001-01-01],
          claims: [{:markup, :in_versions, ["E+W+S", "NI"]}]
        )

      assert Version.diverged("s.16", ["E+W+S", "NI"], [both, gb]) == ~D[2006-04-01]

      # a row under it parts when the versioned section does (s.16(1)(b))
      facts = %{"s.16" => %{versions: ["E+W+S", "NI"]}}
      assert Version.top("s.16(1)(b)", facts) == "s.16"
      assert Version.diverged("s.16(1)(b)", ["E+W+S", "NI"], [both, gb], facts) == ~D[2006-04-01]
      assert Version.diverged("s.16(1)(b)", ["E+W+S", "NI"], [both, gb]) == nil
    end

    test "a territory without the markup, a change in every version, or elsewhere: no split (SI 2015/1682 in SI 2008/1597's NI text)" do
      gb_only = change("reg.21(2)(a)", :substituted, ~D[2015-10-16], territory: "E+W+S")

      every =
        change("reg.21(2)", :substituted, ~D[2014-04-01],
          claims: [{:markup, :in_versions, ["E+W+S", "NI"]}]
        )

      elsewhere =
        change("reg.22", :substituted, ~D[2012-01-01], claims: [{:markup, :in_versions, ["NI"]}])

      assert Version.diverged("reg.21", ["E+W+S", "NI"], [gb_only, every, elsewhere]) == nil
    end
  end

  describe "evidence it existed (Jason 2026-10-31)" do
    test "no evidence: it begins at the substitution above it that makes it (CLP Art 37(9))" do
      changes = [
        change("art.Article 37", :substituted, ~D[2020-12-31], by: "UK_uksi_2019_720"),
        change("art.Article 37", :substituted, ~D[2026-05-21], by: "UK_uksi_2026_484")
      ]

      assert [%{valid_from: ~D[2026-05-21], status: :in_force, changed_by: ["UK_uksi_2026_484"]}] =
               fold("art.Article 37(9)(a)", changes, %{
                 start: ~D[1900-01-01],
                 law: "UK_eur_2008_1272"
               })
    end

    test "a change to it before the substitution: it was there, its history kept (HSWA s.11(1))" do
      changes = [
        change("s.11", :commenced, ~D[1974-10-01]),
        change("s.11(1)", :substituted, ~D[2006-04-01], level: :words, by: "UK_ukpga_2005_14"),
        change("s.11", :substituted, ~D[2008-04-01], by: "UK_uksi_2008_960")
      ]

      periods = fold("s.11(1)", changes, %{start: ~D[1974-07-31], law: "UK_ukpga_1974_37"})
      assert %{valid_from: ~D[1974-07-31]} = hd(periods)
      assert %{valid_from: ~D[2008-04-01], changed_by: ["UK_uksi_2008_960"]} = List.last(periods)
    end

    test "an order naming the row commences it before the substitution: it was there (HSWA s.10(2), SI 1974/1439)" do
      changes = [
        change("s.10(2)", :commenced, ~D[1974-10-01],
          commenced_by: "UK_uksi_1974_1439",
          claims: [{:commencement, :named, true}]
        ),
        change("s.10", :substituted, ~D[2008-04-01], by: "UK_uksi_2008_960")
      ]

      periods = fold("s.10(2)", changes, %{start: ~D[1974-07-31], law: "UK_ukpga_1974_37"})
      assert %{valid_from: ~D[1974-07-31]} = hd(periods)
      assert %{valid_from: ~D[2008-04-01]} = List.last(periods)

      # read down from s.10, not named: no evidence, it begins in 2008
      unnamed = [change("s.10(2)", :commenced, ~D[1974-10-01]) | tl(changes)]

      assert [%{valid_from: ~D[2008-04-01]}] =
               fold("s.10(2)", unnamed, %{start: ~D[1974-07-31], law: "UK_ukpga_1974_37"})
    end

    test "a quote's insertion of a row in the made text held: its text substituted, history kept (NISR 1999/305 reg.11(2)(a))" do
      changes = [
        change("reg.11", :commenced, ~D[1999-09-20]),
        change("reg.11(2)(a)", :inserted, ~D[2003-11-03], by: "UK_nisr_2003_423")
      ]

      periods =
        fold("reg.11(2)(a)", changes, %{
          start: ~D[1999-09-20],
          law: "UK_nisr_1999_305",
          valid: nil
        })

      assert %{valid_from: ~D[1999-09-20], status: :in_force} = hd(periods)
      assert %{valid_from: ~D[2003-11-03], changed_by: ["UK_nisr_2003_423"]} = List.last(periods)
    end
  end

  describe "a prospective change never applied" do
    test "makes nothing: the dated insertion's law alone, its date kept (HSWA s.51A(2B))" do
      changes = [
        change("s.51A(2B)", :inserted, nil,
          by: "UK_ukpga_2002_30",
          sources: %{operation: :feed},
          claims: [
            {:feed, :prospective, true},
            {:feed, :applied, false},
            {:feed, :operation, :inserted}
          ]
        ),
        change("s.51A(2B)", :inserted, ~D[2005-04-07], by: "UK_ukpga_2005_15")
      ]

      assert [
               %{
                 valid_from: ~D[2005-04-07],
                 in_force_from: ~D[2005-04-07],
                 changed_by: ["UK_ukpga_2005_15"]
               }
             ] =
               fold("s.51A(2B)", changes, %{start: ~D[1974-07-31], law: "UK_ukpga_1974_37"})
    end

    test "an undated whole repeal never applied, its text gone: makes nothing (Ports Act 1991 s.29)" do
      changes = [
        change("s.29", :commenced, ~D[1991-07-25], commenced_by: "UK_ukpga_1991_52"),
        change("s.29", :repealed, nil,
          by: "UK_ukpga_2003_26",
          sources: %{operation: :feed},
          claims: [
            {:feed, :prospective, true},
            {:feed, :applied, false},
            {:feed, :operation, :repealed}
          ]
        )
      ]

      assert [%{valid_from: ~D[1991-07-25], valid_to: nil, status: :in_force}] =
               fold("s.29", changes, %{
                 law: "UK_ukpga_1991_52",
                 start: ~D[1991-07-25],
                 extent: "E+W+S",
                 shows_text: false
               })
    end
  end

  describe "its own repeal the day its parent is substituted" do
    test "repealed, not remade (SI 1999/3242 reg.22(2) by SI 2003/2457)" do
      changes = [
        change("reg.22", :commenced, ~D[1999-12-29]),
        change("reg.22", :substituted, ~D[2003-10-27], by: "UK_uksi_2003_2457"),
        change("reg.22(2)", :repealed, ~D[2003-10-27], by: "UK_uksi_2003_2457")
      ]

      periods = fold("reg.22(2)", changes, %{start: ~D[1999-12-29], law: "UK_uksi_1999_3242"})
      assert %{valid_from: ~D[1999-12-29], status: :in_force} = hd(periods)
      assert %{valid_from: ~D[2003-10-27], status: :repealed} = List.last(periods)
    end
  end

  describe "what begins it, and its siblings" do
    test "begun by a substitution above it: that change's territory (CLP Art 52(1), Windsor GB)" do
      sub =
        change("art.Article 52", :substituted, ~D[2020-12-31],
          by: "UK_uksi_2019_720",
          territory: "E+W+S"
        )

      assert [%{valid_from: ~D[2020-12-31], territory: "E+W+S", changed_by: ["UK_uksi_2019_720"]}] =
               fold("art.Article 52(1)", [sub], %{
                 start: ~D[1900-01-01],
                 extent: "E+W+S+NI",
                 law: "UK_eur_2008_1272"
               })
    end

    test "a later item of its list changed before: it was there (SI 2009/1348 reg.32(1)(a))" do
      changes = [
        change("reg.32(1)(b)", :substituted, ~D[2011-10-24],
          level: :words,
          by: "UK_uksi_2011_1885"
        ),
        change("reg.32(1)", :substituted, ~D[2014-04-01], by: "UK_uksi_2014_469")
      ]

      assert %{valid_from: ~D[2009-07-01]} =
               hd(
                 fold("reg.32(1)(a)", changes, %{start: ~D[2009-07-01], law: "UK_uksi_2009_1348"})
               )
    end
  end

  describe "Environmental Protection: Label fold (2026-11-11)" do
    @ea "UK_ukpga_1995_25"

    test "an undated insertion by a later law begins at that law's first dated record of it, its date unknown (Decision 1: EPA Part IIA by EA 1995 s.57)" do
      changes = [
        change("pt.IIA", :commenced, ~D[1990-11-01], by: @law, commenced_by: @law),
        change("s.78A", :inserted, nil, by: @ea),
        change("pt.IIA", nil, ~D[1996-02-01], by: @ea, commenced_by: "UK_uksi_1996_186")
      ]

      assert [%{valid_from: ~D[1996-02-01], in_force_from: nil, changed_by: [@ea]} | _] =
               fold("s.78A(1)", changes, %{
                 start: ~D[1990-11-01],
                 start_from_law: true,
                 containers: ["pt.IIA"]
               })
    end

    test "with no dated record of the inserting law, it begins on that law's made day" do
      changes = [change("s.10(3A)", :inserted, nil, by: @ea)]

      assert [%{valid_from: ~D[1995-07-19], in_force_from: nil, changed_by: [@ea]}] =
               fold("s.10(3A)", changes, %{
                 start: ~D[1990-11-01],
                 start_from_law: true,
                 made_of: %{@ea => ~D[1995-07-19]}
               })
    end

    test "an undated substitution by a law made after the start dates nothing: the start keeps its own maker (EPA s.126 by 1999 c.28)" do
      changes = [change("s.126", :substituted, nil, by: "UK_ukpga_1999_28")]

      assert [%{valid_from: ~D[1990-11-01], changed_by: []}] =
               fold("s.126", changes, %{
                 start: ~D[1990-11-01],
                 made_of: %{"UK_ukpga_1999_28" => ~D[1999-11-11]}
               })
    end

    test "a version with no insertion of its own begins no earlier than its sibling's, its date unknown (Decision 4: EPA s.106(4A)[E+W])" do
      changes = [
        change("s.106(4A)", :inserted, ~D[2002-12-05], by: "UK_ssi_2002_541", territory: "S")
      ]

      assert [%{valid_from: ~D[2002-12-05], in_force_from: nil}] =
               fold("s.106(4A)[E+W]", changes, %{
                 start: ~D[1990-11-01],
                 extent: "E+W+S",
                 version: "E+W",
                 version_start: ~D[1990-11-01]
               })
    end

    test "… or its sibling's insertion of a provision holding it (EPA s.106(4B)(a)[E+W], inserted as s.106(4B))" do
      changes = [
        change("s.106(4B)", :inserted, ~D[2002-12-05], by: "UK_ssi_2002_541", territory: "S")
      ]

      assert [%{valid_from: ~D[2002-12-05], in_force_from: nil}] =
               fold("s.106(4B)(a)[E+W]", changes, %{
                 start: ~D[1990-11-01],
                 extent: "E+W+S",
                 version: "E+W",
                 version_start: ~D[1990-11-01]
               })
    end

    test "the start's status as before the split of Start.period: a full start-day commencement with a later one, no insertion, stays prospective" do
      changes = [
        change("s.1", :commenced, ~D[1984-05-13], commenced_by: @law),
        change("s.1", :commenced, ~D[1990-01-01], commenced_by: "UK_uksi_1990_1")
      ]

      assert [%{status: :prospective} | _] = fold("s.1", changes)

      partial = change("s.1", :commenced, ~D[1984-05-13], commenced_by: @law, partial: true)

      assert [%{status: :in_force_partial} | _] =
               fold("s.1", [partial, List.last(changes)])
    end

    test "an undated whole repeal by a law made after the start repeals it from that law's first dated record, else its making (Decision 7: EPA s.143 by EA 1995)" do
      changes = [
        change("s.143", :commenced, ~D[1992-02-14], commenced_by: "UK_uksi_1992_266"),
        change("s.143", :repealed, nil, by: @ea)
      ]

      assert [%{status: :prospective}, %{valid_from: ~D[1992-02-14], status: :in_force}, repealed] =
               fold("s.143", changes, %{
                 start: ~D[1990-11-01],
                 shows_text: false,
                 made_of: %{@ea => ~D[1995-07-19]}
               })

      assert {repealed.valid_from, repealed.status} == {~D[1995-07-19], :repealed}

      # its text still showing, the undated repeal repealed nothing
      assert Enum.all?(
               fold("s.143", changes, %{
                 start: ~D[1990-11-01],
                 shows_text: true,
                 made_of: %{@ea => ~D[1995-07-19]}
               }),
               &(&1.status != :repealed)
             )
    end

    test "its own law's clause commencing it before the law's general start begins it then, prospective from the making (the agent pass: WSI 2026/103 Part 7, SSI 2025/165 reg.1(3))" do
      own = "UK_wsi_2026_103"

      changes = [
        change("pt.7", :commenced, ~D[2026-03-26],
          key: "#{own}:commencement:pt.7@2026-03-26",
          commenced_by: own
        )
      ]

      assert [
               %{valid_from: ~D[2026-03-19], status: :prospective},
               %{valid_from: ~D[2026-03-26], status: :in_force, in_force_from: ~D[2026-03-26]}
             ] =
               fold("reg.75", changes, %{
                 law: own,
                 start: ~D[2027-10-01],
                 start_dated: true,
                 start_from_law: true,
                 made: ~D[2026-03-19],
                 containers: ["pt.7"]
               })
    end

    test "a row's own later start is never moved back to its law's earlier commencement (golden: Forestry Act 1967 s.1(4)(a), inserted 1999)" do
      changes = [
        change("s.1(4)(a)", :commenced, ~D[1967-03-22],
          key: "UK_ukpga_1967_10:commencement:s.1(4)(a)@1967-03-22",
          commenced_by: "UK_ukpga_1967_10"
        )
      ]

      assert [%{valid_from: ~D[1999-07-01]} | _] =
               fold("s.1(4)(a)", changes, %{law: "UK_ukpga_1967_10", start: ~D[1999-07-01]})
    end

    test "an ancestor's insertion territory narrows a row whose own insertion names none (C14; the agent pass: SI 1999/2228 reg.3B(10)(b))" do
      changes = [
        change("reg.3B(10)", :inserted, ~D[2017-05-16], by: "UK_uksi_2017_592"),
        change("reg.3B", :inserted, ~D[2017-05-16], by: "UK_uksi_2017_592", territory: "E")
      ]

      assert [%{territory: "E"} | _] =
               fold("reg.3B(10)(b)", changes, %{start: ~D[1999-09-14], extent: "E+W"})
    end

    test "a row its own law leaves to an order we don't hold: in force from the start, its in-force date unknown (Decision 8, the parked J6)" do
      assert [%{status: :in_force, valid_from: ~D[1984-05-13], in_force_from: nil}] =
               fold("s.5", [], %{by_order: true})

      assert [%{in_force_from: ~D[1984-05-13]}] = fold("s.5", [])

      # dated otherwise, by its insertion or a start-day commencement: its date stands
      inserted = [change("s.5", :inserted, ~D[1990-01-01], by: "UK_uksi_1990_1")]

      assert [%{in_force_from: ~D[1990-01-01]}] =
               fold("s.5", inserted, %{by_order: true})

      commenced = [change("s.5", :commenced, ~D[1984-05-13], commenced_by: "UK_uksi_1984_9")]

      assert [%{in_force_from: ~D[1984-05-13]}] =
               fold("s.5", commenced, %{by_order: true})
    end

    test "a container's later insertion never moves a row its own records date earlier (Decision 5: EA 1995 s.11 in Ch 1A by WSI 2013/755)" do
      changes = [
        change("s.11", :commenced, ~D[1996-04-01], commenced_by: "UK_uksi_1996_186"),
        change("pt.I.ch.1A", :inserted, ~D[2013-04-01], by: "UK_wsi_2013_755")
      ]

      assert [%{valid_from: ~D[1995-07-19]} | _] =
               fold("s.11(1)", changes, %{
                 start: ~D[1995-07-19],
                 law: @ea,
                 containers: ["pt.I.ch.1A", "pt.I"]
               })
    end
  end
end
