defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergePreviewTest do
  @moduledoc "A merge fix previewed: the stored changes against the changes built in memory, on full keys."
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, MergePreview}

  defp c(key, target, aliases \\ []),
    do: %Change{key: key, target: target, aliases: [key | aliases]}

  test "changes gone, new and re-joined, by key and target" do
    old = [c("key-a", "s.33", ["UK_x:s-18#dropped"]), c("UK_x:s-18", "s.33"), c("k", "s.1")]

    new = [
      c("key-a", "s.33", ["UK_x:s-18"]),
      c("UK_x:s-18#dropped", "s.33(2A)(c)"),
      c("k", "s.1")
    ]

    assert %{
             gone: [{"UK_x:s-18", "s.33"}],
             added: [{"UK_x:s-18#dropped", "s.33(2A)(c)"}],
             rejoined: [{{"key-a", "s.33"}, ["UK_x:s-18#dropped"], ["UK_x:s-18"]}]
           } = MergePreview.diff(old, new)
  end

  test "the same changes diff to nothing" do
    same = [c("k", "s.1", ["a"])]
    assert MergePreview.diff(same, same) == %{gone: [], added: [], rejoined: []}
  end

  test "a line per difference" do
    lines = MergePreview.lines(MergePreview.diff([c("k", "s.1")], [c("k", "s.2")]))
    assert "  gone  k @ s.1" in lines and "  new   k @ s.2" in lines
  end
end
