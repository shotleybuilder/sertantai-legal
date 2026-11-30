defmodule SertantaiLegal.Scraper.ChangeVocabulary.LabelContainersTest do
  @moduledoc """
  CV-S09 batch 6 (Jason 2026-10-30): a Part, Chapter or Title goes with its
  last child (NISR 1997/248 Pt IV).
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.Label.Containers

  defp p(from, status, opts \\ []),
    do: %{
      valid_from: from,
      valid_to: nil,
      status: status,
      in_force_from: Keyword.get(opts, :iff),
      changed_by: Keyword.get(opts, :by, []),
      commenced_by: [],
      territory: Keyword.get(opts, :territory, "NI"),
      tiers: Keyword.get(opts, :tiers, %{})
    }

  @start ~D[1997-07-01]

  test "every child repealed: the Part is repealed (saved) on the last child's day, credited to their laws" do
    labels = %{
      "pt.IV" => [p(@start, :in_force, iff: @start)],
      "reg.13" => [
        p(@start, :in_force),
        p(~D[2006-08-01], :repealed_saved, by: ["UK_nisr_2006_173"], tiers: %{status: :derived})
      ],
      "reg.14" => [
        p(@start, :in_force),
        p(~D[2005-01-01], :repealed, by: ["UK_nisr_2004_1"], territory: "nowhere")
      ]
    }

    closed = Containers.close(labels, %{"reg.13" => ["pt.IV"], "reg.14" => ["pt.IV"]})

    assert [%{valid_to: ~D[2006-08-01]}, gone] = closed["pt.IV"]

    assert %{
             valid_from: ~D[2006-08-01],
             status: :repealed_saved,
             territory: "NI",
             in_force_from: nil,
             changed_by: ["UK_nisr_2004_1", "UK_nisr_2006_173"]
           } = gone

    assert gone.tiers.status == :derived
  end

  test "a child still in force keeps the Part in force; a row holding nothing is untouched" do
    labels = %{
      "pt.IV" => [p(@start, :in_force)],
      "reg.13" => [p(@start, :in_force), p(~D[2006-08-01], :repealed, territory: "nowhere")],
      "reg.14" => [p(@start, :in_force)]
    }

    closed = Containers.close(labels, %{"reg.13" => ["pt.IV"], "reg.14" => ["pt.IV"]})
    assert closed["pt.IV"] == labels["pt.IV"]
    assert closed["reg.14"] == labels["reg.14"]
  end

  test "a field whose value stays keeps its tier (NISR 2009/238 Pt 2: NI saved, NI before)" do
    labels = %{
      "pt.2" => [p(@start, :in_force, iff: @start, tiers: %{territory: nil})],
      "reg.12" => [
        p(@start, :in_force),
        p(~D[2018-06-01], :repealed_saved,
          by: ["UK_nisr_2013_206"],
          tiers: %{status: :derived, territory: :primary}
        )
      ]
    }

    [_, gone] = Containers.close(labels, %{"reg.12" => ["pt.2"]})["pt.2"]
    assert gone.territory == "NI"
    assert gone.tiers.territory == nil
    assert gone.tiers.status == :derived
  end

  describe "a Part or Chapter is prospective while every row it holds is (Waste, Water and Climate: Label fold, Decision 4: asc 2025/4 Pt 2)" do
    @made ~D[2025-09-11]
    @law_start ~D[2025-09-12]

    test "in force from the law's start, its rows prospective until an order: prospective until the first row is in force" do
      labels = %{
        "pt.2" => [
          %{p(@made, :prospective) | valid_to: @law_start},
          p(@law_start, :in_force, iff: @law_start)
        ],
        "s.10" => [
          p(@made, :prospective),
          %{p(~D[2026-04-01], :in_force) | in_force_from: ~D[2026-04-01]}
        ],
        "s.11" => [p(@made, :prospective)]
      }

      opened = Containers.open(labels, %{"s.10" => ["pt.2"], "s.11" => ["pt.2"]})

      assert [
               %{
                 valid_from: @made,
                 valid_to: ~D[2026-04-01],
                 status: :prospective,
                 in_force_from: nil
               },
               %{valid_from: ~D[2026-04-01], status: :in_force, in_force_from: @law_start}
             ] = opened["pt.2"]
    end

    test "every row prospective still: prospective throughout; a row in force from the start leaves it alone" do
      labels = %{
        "pt.2" => [p(@law_start, :in_force, iff: @law_start)],
        "s.11" => [p(@made, :prospective)]
      }

      assert [%{valid_from: @law_start, status: :prospective, in_force_from: nil, valid_to: nil}] =
               Containers.open(labels, %{"s.11" => ["pt.2"]})["pt.2"]

      # rows that begin only later are not prospective before then (NISR
      # 2017/90 Pt 4, its regulations begun by a 2020 substitution)
      later = %{labels | "s.11" => [p(~D[2026-06-01], :in_force)]}
      assert Containers.open(later, %{"s.11" => ["pt.2"]})["pt.2"] == labels["pt.2"]

      live = Map.put(labels, "s.12", [p(@law_start, :in_force)])

      assert Containers.open(live, %{"s.11" => ["pt.2"], "s.12" => ["pt.2"]})["pt.2"] ==
               labels["pt.2"]
    end

    test "a Part holding Chapters: judged by the rows under them, never by the Chapters' own label (asc 2025/4 Pt 2)" do
      labels = %{
        "pt.2" => [p(@law_start, :in_force, iff: @law_start)],
        "pt.2.ch.1" => [p(@law_start, :in_force, iff: @law_start)],
        "s.11" => [p(@made, :prospective)]
      }

      opened =
        Containers.open(labels, %{"s.11" => ["pt.2.ch.1", "pt.2"], "pt.2.ch.1" => ["pt.2"]})

      assert [%{status: :prospective, valid_to: nil}] = opened["pt.2"]
      assert [%{status: :prospective, valid_to: nil}] = opened["pt.2.ch.1"]
    end
  end
end
