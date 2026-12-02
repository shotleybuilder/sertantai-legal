defmodule SertantaiLegal.Scraper.ChangeVocabulary.KnownLimits do
  @moduledoc """
  The rows the switch-over names as known limits whose label the new method
  doesn't yet give (CV-06): the 39 rows whose repeal no table read holds
  (CV-06a, `cv-06a-known-limits.md`) and the rows whose change no source
  dates (`cv-06-date-gaps.md`, Jason 2026-11-01: "Named gap"); and Maritime
  Safety's rule breaches below the triage size (`switch-over/maritime-safety-known-limits.md`,
  2026-11-07), and Environmental Protection's
  (`switch-over/environmental-protection-known-limits.md`, 2026-11-12), and
  Fire and OH&S's (`switch-over/fire-and-ohs-known-limits.md`, 2026-11-17:
  its breaches, and the rows whose text is gone but whose repeal no source
  holds, Decision 1 b), and Waste, Water and Climate's
  (`switch-over/waste-water-and-climate-known-limits.md`, 2026-12-01: NI
  Orders with no commencement order held, Decision 3 a; text gone with no
  repeal held, Decision 5 a). The rules
  check lists them apart; the writer keeps their old label (Jason
  2026-11-02). Each file is a markdown table, a row's section_id first (an
  EU row's id holds a space: "art.Article 5(4)").

  Reads the files; writes nothing.
  """

  @cv06 ~w(
    data/reports/change-vocabulary/cv-06a-known-limits.md
    data/reports/change-vocabulary/cv-06-date-gaps.md
  )

  # each switched family's list, found at run time: registering one is a
  # data change, never a code edit, so it moves no stamp and refolds only
  # its own laws (their sids are each law's fold input, `FoldInputs`; #218)
  @families "data/reports/switch-over/*-known-limits.md"

  @doc "The files listing them: the two CV-06 lists, then every family's, sorted."
  @spec files() :: [String.t()]
  def files, do: @cv06 ++ Enum.sort(Path.wildcard(@families))

  @doc "Their section_ids."
  @spec sids() :: MapSet.t(String.t())
  def sids do
    for file <- files(),
        {:ok, text} <- [File.read(file)],
        sid <- parse(text),
        into: MapSet.new(),
        do: sid
  end

  @doc "The section_ids a known-limits table lists (its rows' first cell)."
  @spec parse(String.t()) :: [String.t()]
  def parse(text),
    do: for([_, sid] <- Regex.scan(~r/^\| (UK_[^|]+?) \|/m, text), do: sid)
end
