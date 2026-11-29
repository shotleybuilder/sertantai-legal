defmodule SertantaiLegal.Scraper.ChangeVocabulary.LegislationGovUkErrorsTest do
  @moduledoc """
  legislation.gov.uk's proven errors (Waste, Water and Climate: Evidence,
  Decision 1): where the law's own words prove its operation, level, date
  or extent wrong, the law's value stands. One register, keyed
  "LAW target attribute", each entry its proof.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.LegislationGovUkErrors, as: Errors

  @register %{
    "UK_asp_2002_3 s.29C operation" => "proof: the words",
    "UK_asp_2002_3 s.29D date" => "proof: the order",
    "UK_asp_2002_30 s.1 operation" => "another law, the same prefix"
  }

  test "a law's entries, as {target, attribute}" do
    assert Errors.of(@register, "UK_asp_2002_3") ==
             MapSet.new([{"s.29C", :operation}, {"s.29D", :date}])
  end

  test "a target holding a space keeps it (an EU article)" do
    register = %{"UK_eur_2009_1005 art.Article 23(4) level" => "proof"}
    assert Errors.of(register, "UK_eur_2009_1005") == MapSet.new([{"art.Article 23(4)", :level}])
  end

  test "the digest moves only with the law's own entries" do
    other = Map.put(@register, "UK_uksi_2000_1 reg.2 date", "proof")
    assert Errors.digest(@register, "UK_asp_2002_3") == Errors.digest(other, "UK_asp_2002_3")
    refute Errors.digest(@register, "UK_asp_2002_3") == Errors.digest(%{}, "UK_asp_2002_3")
  end

  test "the stored register reads" do
    assert %MapSet{} = Errors.for_law("UK_asp_2002_3")
  end
end
