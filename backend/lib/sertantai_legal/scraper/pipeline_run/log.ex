defmodule SertantaiLegal.Scraper.PipelineRun.Log do
  @moduledoc """
  The pipeline runs' log, `data/reports/pipeline-runs.jsonl`: one JSON line
  a long run of the LAT Change Pipeline (the switch's dry run, `--stored`
  and apply, the labels stage, the checked rows), with its scope, laws,
  workers, wall time and peak memory (Round 4 readiness, runs in hours,
  #219: a round's run times read from a log, not remembered). As
  `CatalogueRun.Log` is for the catalogues, whose memory sampling and
  commit it uses. IO: the log file and git.
  """

  alias SertantaiLegal.Scraper.CatalogueRun.Log, as: CatalogueLog

  @path "data/reports/pipeline-runs.jsonl"

  @type run :: %{
          run: String.t(),
          scope: String.t(),
          laws: non_neg_integer(),
          workers: pos_integer(),
          started_at: DateTime.t(),
          commit: String.t() | nil,
          wall_s: float(),
          peak_mb: non_neg_integer()
        }

  @doc """
  Runs `fun`, appends its record to the log and returns `{value, run}`.
  `fields`: `:run` (what ran), `:scope` (a family, or "all"), `:laws`,
  `:workers` (the count the run used: `LawRunner.workers_for/2`); `:log`,
  the log's path (for tests).
  """
  @spec record(keyword(), (-> value)) :: {value, run()} when value: term()
  def record(fields, fun) do
    started = DateTime.utc_now() |> DateTime.truncate(:second)
    {{us, value}, peak} = CatalogueLog.sample_peak(fn -> :timer.tc(fun) end)

    run = %{
      run: Keyword.fetch!(fields, :run),
      scope: Keyword.fetch!(fields, :scope),
      laws: Keyword.fetch!(fields, :laws),
      workers: Keyword.fetch!(fields, :workers),
      started_at: started,
      commit: CatalogueLog.commit(),
      wall_s: Float.round(us / 1_000_000, 1),
      peak_mb: peak
    }

    path = Keyword.get(fields, :log, @path)
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, Jason.encode!(run) <> "\n", [:append])
    {value, run}
  end
end
