defmodule SertantaiLegal.Architecture.StampReachTest do
  @moduledoc """
  The pipeline stamps' reach by function (stamp reach by function,
  2026-12-04): every `hash: :reach` stamp starts from entry files in its
  own list, reaches no call that falls back to every function, and the
  named cases hold: a function its stage never runs is outside its digest,
  one it runs is inside. `files/0` is held to module-level reach by
  `StageSplitTest`, `VersionCoverageTest` and the read-stamp tests,
  unchanged.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.SourceVersion
  alias SertantaiLegal.Scraper.ChangeVocabulary, as: CV

  defp stamps do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)
    for m <- mods, Code.ensure_loaded?(m), function_exported?(m, :__reach__, 0), do: m
  end

  defp reached(stamp), do: stamp |> SourceVersion.reach() |> elem(1) |> Map.fetch!(:reached)

  test "every reach stamp's entry files are in its own list, and nothing falls back" do
    for stamp <- stamps() do
      {files, entries, _} = stamp.__reach__()
      assert {stamp, entries -- files} == {stamp, []}
      assert entries != []
      {_, r} = SourceVersion.reach(stamp)
      assert {stamp, r.fallback, r.dynamic} == {stamp, false, []}
      assert stamp.current() =~ ~r/\A[0-9a-f]{12}\z/
    end
  end

  test "the build's stamp leaves out Store.counts/0, used by the label switch alone (#219)" do
    r = reached(CV.Version)
    refute {CV.Store, :counts, 0} in r
    assert {CV.Store, :write, 4} in r
  end

  test "the fold's stamp holds what the timeline path runs (#219's fold edits)" do
    r = reached(CV.FoldVersion)
    assert {CV.Fold, :map_rows, 3} in r
    assert {CV.Label, :reaches?, 2} in r
  end

  test "the order read path never expands listed places (the caption regex, Making laws)" do
    refute {SertantaiLegal.Scraper.AmendingLaw.ListedPlaces, :expand, 3} in reached(
             SertantaiLegal.Scraper.Commencement.ReadVersion.Orders
           )
  end

  test "the amending reader's stamp holds the caption regex's function" do
    assert {SertantaiLegal.Scraper.AmendingLaw.ListedPlaces, :expand, 3} in reached(
             SertantaiLegal.Scraper.Amendment.ReaderVersion
           )
  end
end
