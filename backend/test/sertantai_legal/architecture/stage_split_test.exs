defmodule SertantaiLegal.Architecture.StageSplitTest do
  @moduledoc """
  The two stages' versions (#194) hold exactly the code each stage runs:
  the changes stage's (`ChangeVocabulary.Version`) is what a build reaches,
  the labels stage's (`FoldVersion`) what a switched law's timeline path
  reaches, to its stores. So a fold-only edit stales no built change, a
  check's or a measure's stales nothing, and an edit to a file both reach
  stales both. Reach is followed through module references in the compiled
  code (`ModuleReach`), I/O modules aside as in `VersionCoverageTest`.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.ModuleReach
  alias SertantaiLegal.Scraper.ChangeVocabulary.{FoldVersion, Version}

  @io ~w(
    lib/sertantai_legal/repo.ex
    lib/sertantai_legal/scraper/legislation_gov_uk/client.ex
    lib/sertantai_legal/scraper/legislation_gov_uk/clml_store.ex
    lib/sertantai_legal/scraper/lat_staged_parser.ex
    lib/sertantai_legal/scraper/enacted_by/enabling_cache.ex
    lib/sertantai_legal/scraper/source_version.ex
  )

  @build ["lib/sertantai_legal/scraper/change_vocabulary/build.ex"]
  @fold ~w(
    lib/sertantai_legal/scraper/change_vocabulary/label_switch.ex
    lib/sertantai_legal/scraper/change_vocabulary/fold.ex
  )

  # every other stamp (a module `use SourceVersion`): a stage reaches one only
  # to compare with it, so its file list shapes nothing the stage computes
  # (the Commencement reader order split, 2026-11-24: adding the split's
  # files to `ReadVersion.Orders` moved both stages' versions)
  defp stamps(except) do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)

    for m <- mods, m != except, function_exported?(m, :fresh?, 0) do
      m.module_info(:compile)[:source] |> to_string() |> Path.relative_to_cwd()
    end
  end

  defp files(version), do: version.files() |> Enum.map(&Path.relative_to_cwd/1) |> MapSet.new()

  defp reach(entry, stop),
    do: entry |> ModuleReach.reach(stop) |> MapSet.difference(MapSet.new(stop))

  defp diff(a, b), do: a |> MapSet.difference(b) |> Enum.sort()

  # each assertion's left side lists the files at fault
  test "another stamp's file list feeds neither stage's version" do
    for version <- [Version, FoldVersion] do
      assert version |> files() |> MapSet.intersection(MapSet.new(stamps(version))) |> Enum.sort() ==
               []
    end
  end

  test "the changes stage's version is exactly what a build reaches" do
    build = reach(@build, @io ++ stamps(Version))
    assert diff(build, files(Version)) == []
    # in the version, never reached: add to its except: (a data file counts
    # as reached when reached code reads it by its path: the proven feed
    # errors, Waste, Water and Climate: Merge, Decision 1)
    assert diff(files(Version), MapSet.union(build, read_by(files(Version), build))) == []
  end

  defp read_by(files, code) do
    sources = Enum.map(code, &File.read!/1)

    for f <- files,
        Path.extname(f) != ".ex",
        Enum.any?(sources, &String.contains?(&1, f)),
        into: MapSet.new(),
        do: f
  end

  test "the labels stage's version is exactly what the timeline path reaches" do
    fold = reach(@fold, @io ++ FoldVersion.boundaries() ++ stamps(FoldVersion))
    assert diff(fold, files(FoldVersion)) == []
    assert diff(files(FoldVersion), fold) == []
  end

  test "a fold-only edit stales no built change: the build reaches no fold-only file" do
    fold_only = MapSet.difference(files(FoldVersion), files(Version))
    assert "lib/sertantai_legal/scraper/change_vocabulary/label.ex" in fold_only
    assert "lib/sertantai_legal/scraper/change_vocabulary/fold.ex" in fold_only
    assert MapSet.intersection(fold_only, reach(@build, @io)) |> Enum.sort() == []
  end
end
