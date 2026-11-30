defmodule SertantaiLegal.Scraper.ChangeVocabulary.Gate.LabelTest do
  @moduledoc """
  The label fold's family gate (Maritime Safety: Label fold, Decision 1):
  each breach of the table's rules and of the label rules, grouped by its
  rule and the row's law, with its reviewed status; and the gaps by shape.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Evidence}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Gate.Label, as: Gate

  @law "UK_ukpga_1995_21"
  @amender "UK_ukpga_1997_28"

  defp p(from, opts \\ []),
    do: %{
      valid_from: from,
      valid_to: Keyword.get(opts, :to),
      status: Keyword.get(opts, :status, :in_force),
      in_force_from: from,
      changed_by: Keyword.get(opts, :by, []),
      commenced_by: [],
      territory: "E+W+S+NI"
    }

  defp row(sid, periods),
    do: %{id: sid, sid: "#{@law}:#{sid}", periods: periods, reaching: []}

  defp ctx(_row),
    do: %{
      made: nil,
      law_start: nil,
      eu: false,
      windsor: false,
      made_of: %{@amender => ~D[1997-03-19]},
      existed: fn _ -> false end
    }

  defp causes(rows, known \\ MapSet.new()),
    do: @law |> Gate.entries(rows, &ctx/1, known) |> Enum.map(&{&1.cause, &1.by, &1.target})

  test "a label rule's breach is an entry under its rule and the row's law" do
    early = row("s.20", [p(~D[1996-01-01], by: [@amender])])
    fine = row("s.21", [p(~D[1998-01-01], by: [@amender])])

    assert causes([early, fine]) == [{"before_amender", @law, "#{@law}:s.20"}]
  end

  test "a break of the table's rules is an entry under `table: <why>`" do
    overlap = row("s.20", [p(~D[1996-01-01], to: ~D[1999-01-01]), p(~D[1998-01-01])])

    assert causes([overlap]) == [{"table: overlap", @law, "#{@law}:s.20"}]
  end

  test "an empty field carrying a tier is an entry under `tier: empty field` (tier-per-field; the agent pass)" do
    leak = Map.put(p(~D[1995-07-19], status: :prospective), :in_force_from, nil)
    leak = Map.put(leak, :tiers, %{in_force_from: :primary, changed_by: nil})
    clean = Map.put(leak, :tiers, %{in_force_from: nil, changed_by: nil})

    assert causes([row("s.20", [leak])]) == [{"tier: empty field", @law, "#{@law}:s.20"}]
    assert causes([row("s.21", [clean])]) == []
  end

  test "a row started by a Part's insertion after its own: `start: a container's insertion after its own` (MSA 1995 s.130B(4))" do
    own = %Change{
      key: "k",
      target: "s.130B",
      resolved: %Evidence.Resolved{
        operation: :inserted,
        level: :provision,
        territory: nil,
        date: ~D[1997-03-19],
        by: @amender,
        retained: false,
        partial: false,
        saved: false,
        sources: %{}
      }
    }

    part = %{own | target: "pt.VI", resolved: %{own.resolved | date: ~D[1997-07-17]}}
    # the Part's insertion reaches the row as its container (the law's changes)
    late =
      Map.merge(%{row("s.130B(4)", [p(~D[1997-07-17])]) | reaching: [own]}, %{
        changes: [own, part],
        containers: ["pt.VI"]
      })

    on_time =
      Map.merge(%{row("s.130B(5)", [p(~D[1997-03-19])]) | reaching: [own]}, %{
        changes: [own, part],
        containers: ["pt.VI"]
      })

    new_part =
      Map.merge(row("s.130F", [p(~D[1997-07-17])]), %{changes: [part], containers: ["pt.VI"]})

    assert causes([late, on_time, new_part]) == [
             {"start: a container's insertion after its own", @law, "#{@law}:s.130B(4)"}
           ]
  end

  test "only a Part or Chapter holding the row counts as its container (Waste, Water and Climate: Label fold, Decision 2: WIA 1991 s.66E, in Pt III Ch 2A, against Pt IV Ch 2A's insertion)" do
    own = ch("k", "s.66E", :inserted, ~D[2005-10-01])
    other_part = ch("p", "pt.IV.ch.2A", :inserted, ~D[2015-09-01])
    own_part = ch("q", "pt.3.ch.2A", :inserted, ~D[2015-09-01])

    row = fn sid, changes ->
      row(sid, [p(~D[2015-09-01])])
      |> Map.merge(%{reaching: [own], changes: changes, containers: ["pt.III.ch.2A", "pt.III"]})
    end

    assert causes([row.("s.66E(1)", [own, other_part])]) == []

    assert causes([row.("s.66E(2)", [own, own_part])]) == [
             {"start: a container's insertion after its own", @law, "#{@law}:s.66E(2)"}
           ]
  end

  test "an ancestor insertion for territories the row is not in is not lost (Waste, Water and Climate: Label fold, Decision 2: NISR 2017/90 reg.42(1A), SI 2019/696's E+W+S Part 4)" do
    ancestor = ch("a", "reg.42", :inserted, ~D[2020-12-31], "E+W+S")
    own = ch("b", "reg.42(1A)", :inserted, ~D[2023-08-10])
    ni = Map.put(p(~D[2023-08-10]), :territory, "NI")

    assert causes([%{row("reg.42(1A)(a)", [ni]) | reaching: [ancestor, own]}]) == []
  end

  defp ch(key, target, op, date, territory \\ nil),
    do: %Change{
      key: key,
      target: target,
      resolved: %Evidence.Resolved{
        operation: op,
        level: :provision,
        territory: territory,
        date: date,
        by: nil,
        retained: false,
        partial: false,
        saved: false,
        sources: %{}
      }
    }

  test "an own commencement before the law's start, the row prospective then: `start: an own commencement before the law's start dropped` (the agent pass, EP: WSI 2026/103 reg.75)" do
    early = ch("#{@law}:commencement:reg.75@1995-08-01", "reg.75", :commenced, ~D[1995-08-01])

    prospective =
      Map.put(p(~D[1995-07-01], status: :prospective, to: ~D[1996-01-01]), :in_force_from, nil)

    dropped =
      row("reg.75", [prospective, p(~D[1996-01-01])])
      |> Map.merge(%{reaching: [early], start: ~D[1996-01-01], made: ~D[1995-07-01]})

    kept =
      row("reg.76", [
        Map.put(p(~D[1995-07-01], status: :prospective, to: ~D[1995-08-01]), :in_force_from, nil),
        p(~D[1995-08-01])
      ])
      |> Map.merge(%{reaching: [early], start: ~D[1996-01-01], made: ~D[1995-07-01]})

    assert causes([dropped, kept]) == [
             {"start: an own commencement before the law's start dropped", @law, "#{@law}:reg.75"}
           ]
  end

  test "an ancestor's insertion narrower than the row's first territory, its own insertion with none: `territory: an ancestor insertion's territory lost` (the agent pass, EP: SI 1999/2228 reg.3B(10)(b))" do
    ancestor = ch("a", "reg.3B", :inserted, ~D[2017-05-16], "E")
    own = ch("b", "reg.3B(10)", :inserted, ~D[2017-05-16])
    wide = Map.put(p(~D[2017-05-16]), :territory, "E+W")
    narrow = Map.put(p(~D[2017-05-16]), :territory, "E")

    assert causes([
             %{row("reg.3B(10)(b)", [wide]) | reaching: [ancestor, own]},
             %{row("reg.3B(10)(a)", [narrow]) | reaching: [ancestor, own]}
           ]) == [
             {"territory: an ancestor insertion's territory lost", @law, "#{@law}:reg.3B(10)(b)"}
           ]

    # a later insertion of the row itself is no ancestor's (EPA s.153(1)(aa))
    again = ch("c", "reg.3B(10)", :inserted, ~D[2020-01-01], "E")
    assert causes([%{row("reg.3B(10)(b)", [wide]) | reaching: [own, again]}]) == []
  end

  test "a row listed as a known limit is left out" do
    early = row("s.20", [p(~D[1996-01-01], by: [@amender])])
    assert causes([early], MapSet.new(["#{@law}:s.20"])) == []
  end

  test "items take the reviewed status by law, else by rule; the gate passes when all are known" do
    entries = Gate.entries(@law, [row("s.20", [p(~D[1996-01-01], by: [@amender])])], &ctx/1)

    assert [%{status: nil, reach: 1}] = Gate.items(entries, %{})
    assert [%{status: "known: x"}] = Gate.items(entries, %{"before_amender" => "known: x"})

    by_law = %{"before_amender @ #{@law}" => "known: y", "before_amender" => "fix: z"}
    assert [%{status: "known: y"}] = Gate.items(entries, by_law)
    assert %{pass?: true} = entries |> Gate.items(by_law) |> Gate.gate()
    assert %{pass?: false} = entries |> Gate.items(%{}) |> Gate.gate()
  end

  test "gaps: the rows of each gap shape" do
    assert Gate.gaps([[:undated_start, :text_change], [:undated_change], [:partial]]) == %{
             undated_start: 1,
             undated_change: 1
           }
  end
end
