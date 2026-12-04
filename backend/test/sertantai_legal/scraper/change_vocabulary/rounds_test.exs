defmodule SertantaiLegal.Scraper.ChangeVocabulary.RoundsTest do
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.Amendment.PatternSource
  alias SertantaiLegal.Scraper.ChangeVocabulary.Rounds

  @register [
    "💙 FIRE",
    "💙 FIRE: Dangerous and Explosive Substances",
    "💙 OH&S: Gas & Electrical Safety",
    "💙 OH&S: Mines & Quarries",
    "💙 OH&S: Offshore Safety",
    "💙 OH&S: Occupational / Personal Safety",
    "💚 ENVIRONMENTAL PROTECTION"
  ]

  test "the Fire and OH&S round is its five families, by exact name" do
    assert "Fire and OH&S" in Rounds.names()
    assert Rounds.round?("Fire and OH&S")

    fams = Rounds.families("Fire and OH&S")
    assert length(fams) == 5
    assert "FIRE" in fams and "OH&S: Offshore Safety" in fams
    refute "OH&S: Occupational / Personal Safety" in fams
    refute Enum.any?(fams, &String.contains?(&1, "Occupational"))
  end

  test "the Waste, Water and Climate round is its six families, not EP" do
    fams = Rounds.families("Waste, Water and Climate")
    assert length(fams) == 6
    assert "WASTE" in fams and "NOISE" in fams and "WATER & WASTEWATER" in fams
    refute "ENVIRONMENTAL PROTECTION" in fams
    refute Rounds.switched?("Waste, Water and Climate", ["WASTE"])
  end

  # Round 4, the final round (Jason 2026-12-02): the second QQ round's 37
  # families less Waste, Water and Climate's six
  test "Round 4 is its 31 families, each a register family, none in an earlier round" do
    alias SertantaiLegal.Scraper.Models

    fams = Rounds.families("Round 4")
    assert length(fams) == 31
    assert length(Enum.uniq(fams)) == 31

    register =
      (Models.ehs_family() ++ Models.hr_family())
      |> Enum.map(&String.replace(&1, ~r/^[^[:alnum:]]+/u, ""))

    assert fams -- register == []

    earlier = Enum.flat_map(Rounds.names() -- ["Round 4"], &Rounds.families/1)
    assert Enum.filter(fams, &(&1 in earlier)) == []

    assert "TOWN & COUNTRY PLANNING" in fams and "HR: Working Time" in fams
    refute "WATER & WASTEWATER" in fams
    refute "ENVIRONMENTAL PROTECTION" in fams
  end

  test "a plain family is no round" do
    assert Rounds.families("ENVIRONMENTAL PROTECTION") == nil
    refute Rounds.round?("OH&S")
  end

  describe "Rounds.resolve/2 (a --family name to the families it means)" do
    test "a round is exactly its families" do
      assert Rounds.resolve("Fire and OH&S", @register) ==
               {:ok, Rounds.families("Fire and OH&S")}
    end

    test "an exact name, the marker dropped, is that family alone" do
      assert Rounds.resolve("FIRE", @register) == {:ok, ["FIRE"]}
      assert Rounds.resolve("💙 FIRE", @register) == {:ok, ["FIRE"]}
    end

    test "a name inside exactly one family is that family" do
      assert Rounds.resolve("OH&S: Occupational", @register) ==
               {:ok, ["OH&S: Occupational / Personal Safety"]}
    end

    test "a name inside more than one family is refused, naming them" do
      assert {:error, msg} = Rounds.resolve("OH&S", @register)
      assert msg =~ "4 families"
      assert msg =~ "OH&S: Mines & Quarries"
    end

    test "a name inside no family is refused" do
      assert {:error, msg} = Rounds.resolve("NO SUCH", @register)
      assert msg =~ "no family"
    end
  end

  describe "PatternSource.family_filter/3" do
    test "a round matches its families exactly, the marker dropped" do
      {sql, [names]} = PatternSource.family_filter("r.family", "Fire and OH&S", @register)
      assert sql == "regexp_replace(r.family, '^[^[:alnum:]]+', '') = ANY($1)"
      assert names == Rounds.families("Fire and OH&S")
    end

    test "a plain family matches exactly, never as a substring" do
      assert PatternSource.family_filter("family", "FIRE", @register) ==
               {"regexp_replace(family, '^[^[:alnum:]]+', '') = ANY($1)", [["FIRE"]]}
    end

    # Round 4: Sources, Decision 1 (Jason 2026-12-04): the round is QQ's register
    test "a round with a register keeps to that register's laws, by the alias's name column" do
      {sql, [names, org]} = PatternSource.family_filter("r.family", "Round 4", @register)

      assert sql ==
               "regexp_replace(r.family, '^[^[:alnum:]]+', '') = ANY($1) AND r.name IN " <>
                 "(SELECT law_name FROM org_applicabilities WHERE organization_id = $2)"

      assert names == Rounds.families("Round 4")
      assert org == Ecto.UUID.dump!(Rounds.register("Round 4"))

      {bare, _} = PatternSource.family_filter("family", "Round 4", @register)
      assert bare =~ " AND name IN (SELECT law_name"
    end

    test "a round without a register, or a plain family, adds no register" do
      assert Rounds.register("Fire and OH&S") == nil
      assert Rounds.register("FIRE") == nil

      assert {_, [_]} =
               PatternSource.family_filter("family", "Waste, Water and Climate", @register)
    end

    test "an ambiguous name raises" do
      assert_raise ArgumentError, ~r/4 families/, fn ->
        PatternSource.family_filter("family", "OH&S", @register)
      end
    end
  end

  # Fire and OH&S: Switch-over (2026-11-17): a round is applied in one run
  test "a --family name is switched when it is a switched family, or a round all of whose families are" do
    round = Rounds.families("Fire and OH&S")
    fams = ["ENVIRONMENTAL PROTECTION" | round]

    assert Rounds.switched?("Fire and OH&S", fams)
    assert Rounds.switched?("💙 OH&S: Offshore Safety", fams)
    assert Rounds.switched?("ENVIRONMENTAL PROTECTION", fams)
    refute Rounds.switched?("Fire and OH&S", ["ENVIRONMENTAL PROTECTION" | tl(round)])
    refute Rounds.switched?("Fire and OH&S", ["ENVIRONMENTAL PROTECTION"])
    refute Rounds.switched?("TRANSPORT: Maritime Safety", fams)
    refute Rounds.switched?("OH&S: Offshore", fams)
  end
end
