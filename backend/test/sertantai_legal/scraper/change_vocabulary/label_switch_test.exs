defmodule SertantaiLegal.Scraper.ChangeVocabulary.LabelSwitchTest do
  @moduledoc "CV-06: the switched families' timeline, the named known limits keeping their old label."
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{KnownLimits, LabelSwitch, LabelSwitchReport}
  alias SertantaiLegal.Scraper.LabelProjection.Period

  defp row(sid, from, by),
    do: %{
      law_name: "UK_ukpga_1974_37",
      section_id: sid,
      valid_from: from,
      valid_to: nil,
      status: "in_force",
      in_force_from: from,
      changed_by: by,
      changed_by_all: List.wrap(by),
      commenced_by: [],
      territory: "E+W+S",
      change_ids: []
    }

  test "a known limit keeps its old periods; every other row its new ones" do
    new = [row("A:s.1", ~D[1974-07-31], nil), row("A:s.2", ~D[1990-01-01], "UK_x")]

    old = [
      %Period{law_name: "A", section_id: "A:s.1", valid_from: ~D[1975-01-01], status: "in_force"},
      %Period{law_name: "A", section_id: "A:s.2", valid_from: ~D[1975-01-01], status: "in_force"}
    ]

    assert [%{section_id: "A:s.2", valid_from: ~D[1990-01-01]}, kept] =
             LabelSwitch.merge_kept(new, old, MapSet.new(["A:s.1"]))

    assert %{
             section_id: "A:s.1",
             valid_from: ~D[1975-01-01],
             changed_by_all: [],
             commenced_by: []
           } =
             kept
  end

  # Round 4 readiness, runs in hours (#219): the switch's runs read a
  # law's fold through the disk cache (`FoldCache.rows/2`), given here
  test "timeline/3: the fold's rows from the function given, as timeline rows" do
    law = "UK_uksi_2099_7"

    fold = fn ^law ->
      [
        %{
          sid: "#{law}:reg.1",
          reaching: [],
          periods: [
            %{
              valid_from: ~D[2099-01-01],
              valid_to: nil,
              status: :in_force,
              in_force_from: ~D[2099-01-01],
              changed_by: [],
              commenced_by: [],
              territory: "E+W",
              tiers: %{}
            }
          ]
        }
      ]
    end

    assert {:ok, [%{section_id: "UK_uksi_2099_7:reg.1", status: "in_force", territory: "E+W"}]} =
             LabelSwitch.timeline(law, [], rows: fold)

    assert {:error, :no_clml} =
             LabelSwitch.timeline(law, [], rows: fn _ -> {:error, :no_clml} end)

    assert {:ok, []} = LabelSwitch.timeline(law, [], rows: fn _ -> [] end)
  end

  # Round 4 readiness, runs in hours (#219): the apply builds a law only
  # where its stored changes are not current; else it folds them again
  test "apply_action/3: built and current folds again; never built or stale builds first" do
    built = MapSet.new(["UK_a", "UK_b"])
    stale = MapSet.new(["UK_b"])

    assert LabelSwitch.apply_action("UK_a", built, stale) == :refold
    assert LabelSwitch.apply_action("UK_b", built, stale) == :refresh
    assert LabelSwitch.apply_action("UK_c", built, stale) == :refresh
  end

  test "the known-limit tables' rows: their first cell" do
    text = """
    | Row | Amending law | Why |
    |---|---|---|
    | UK_ukpga_1974_37:s.34(6) | UK_ukpga_1986_44 | commencement not held |
    """

    assert KnownLimits.parse(text) == ["UK_ukpga_1974_37:s.34(6)"]
  end

  # Waste, Water and Climate: Switch-over — an EU row's id holds a space
  test "the known-limit tables' rows: an EU row whose id holds a space" do
    text = """
    | Row | Amending law | Why |
    |---|---|---|
    | UK_eur_2019_1842:art.Article 5(4) | UK_uksi_2025_100 | text gone |
    | UK_ukpga_1945_42:s.1 | – | text gone |
    """

    assert KnownLimits.parse(text) == [
             "UK_eur_2019_1842:art.Article 5(4)",
             "UK_ukpga_1945_42:s.1"
           ]
  end

  test "no family switched: none is" do
    assert LabelSwitch.families() == []
  end

  test "a family is switched by its exact name, the display marker dropped" do
    fams = ["OH&S: Occupational / Personal Safety", "TRANSPORT: Maritime Safety"]

    assert LabelSwitch.family_in?("💙 OH&S: Occupational / Personal Safety", fams)
    assert LabelSwitch.family_in?("💙 TRANSPORT: Maritime Safety", fams)
    assert LabelSwitch.family_in?("TRANSPORT: Maritime Safety", fams)
    refute LabelSwitch.family_in?("💙 OH&S: Occupational", fams)
    refute LabelSwitch.family_in?("💙 OH&S: Offshore Safety", fams)

    refute LabelSwitch.family_in?("💙 OH&S: Occupational / Personal Safety", ["OH&S: Occupational"])

    refute LabelSwitch.family_in?(nil, fams)
  end

  test "the dry run's comparison: rows differing and today's status each way" do
    old = [
      %Period{law_name: "A", section_id: "A:s.1", valid_from: ~D[1975-01-01], status: "in_force"},
      %Period{law_name: "A", section_id: "A:s.2", valid_from: ~D[1975-01-01], status: "in_force"}
    ]

    new = [
      row("A:s.1", ~D[1975-01-01], nil) |> Map.merge(%{in_force_from: nil, territory: nil}),
      %{row("A:s.2", ~D[1990-01-01], "UK_x") | status: "repealed"}
    ]

    r = LabelSwitchReport.law("A", old, new, ~D[2026-11-02])
    assert %{rows: 2, periods_old: 2, periods_new: 2, differ: 1} = r
    assert r.today_old == %{"in_force" => 2}
    assert r.today_new == %{"in_force" => 1, "repealed" => 1}
    assert %{laws: 1, differ: 1} = LabelSwitchReport.total([r])
  end

  test "after the apply, against the stored timeline: every field the switch writes, changed_by_all and commenced_by too (lat.label_switch --stored)" do
    stored = [row("A:s.1", ~D[1975-01-01], "UK_x"), row("A:s.2", ~D[1990-01-01], nil)]

    new = [
      row("A:s.1", ~D[1975-01-01], "UK_x"),
      %{row("A:s.2", ~D[1990-01-01], nil) | commenced_by: ["UK_y"]}
    ]

    assert %{rows: 2, differ: 0} =
             LabelSwitchReport.law("A", stored, stored, ~D[2026-11-12], :written)

    assert %{differ: 1} = LabelSwitchReport.law("A", stored, new, ~D[2026-11-12], :written)
    # the dry run against the old register compares the old path's fields only
    assert %{differ: 0} = LabelSwitchReport.law("A", stored, new, ~D[2026-11-12])
  end

  test "the moved rows, one a provision: today's status each way, the fields differing, both periods (lat.label_switch --rows)" do
    stored = [row("A:s.1", ~D[1975-01-01], "UK_x"), row("A:s.2", ~D[1990-01-01], nil)]

    new = [
      row("A:s.1", ~D[1975-01-01], "UK_x"),
      # a partial period before: the fields compared as runs of values, so
      # an unchanged in_force_from or territory isn't named
      %{
        row("A:s.2", ~D[1985-01-01], nil)
        | status: "in_force_partial",
          valid_to: ~D[1990-01-01],
          in_force_from: ~D[1990-01-01]
      },
      %{row("A:s.2", ~D[1990-01-01], nil) | commenced_by: ["UK_y"]}
    ]

    assert [moved] = LabelSwitchReport.rows("A", stored, new, ~D[2026-11-12], :written)

    assert %{
             law: "A",
             section_id: "A:s.2",
             today_old: "in_force",
             today_new: "in_force",
             fields: [:periods, :status, :commenced_by]
           } = moved

    assert length(moved.old) == 1 and length(moved.new) == 2
    assert LabelSwitchReport.rows("A", stored, stored, ~D[2026-11-12], :written) == []

    [line] = LabelSwitchReport.tsv([moved]) |> String.split("\n", trim: true)

    assert ["A", "A:s.2", "in_force", "in_force", "periods+status+commenced_by", "1", "2" | _] =
             String.split(line, "\t")
  end
end
