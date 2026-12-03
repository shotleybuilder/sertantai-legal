defmodule SertantaiLegal.Scraper.PipelineRun.LogTest do
  @moduledoc """
  The pipeline runs' log (Round 4 readiness, runs in hours, #219): one JSON
  line a long run — what ran, its scope, laws, workers, wall time and peak
  memory — so a round's run times are read, not remembered.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.PipelineRun.Log

  @tag :tmp_dir
  test "record runs the work, appends one line a run and returns the value", %{tmp_dir: dir} do
    path = Path.join(dir, "pipeline-runs.jsonl")

    {value, run} =
      Log.record(
        [run: "label_switch dry run", scope: "Waste", laws: 3, workers: 2, log: path],
        fn ->
          :done
        end
      )

    assert value == :done
    assert %{run: "label_switch dry run", scope: "Waste", laws: 3, workers: 2} = run
    assert is_float(run.wall_s) and is_integer(run.peak_mb)

    {_, _} =
      Log.record([run: "labels stage", scope: "all", laws: 0, workers: 1, log: path], fn ->
        :ok
      end)

    [first, second] =
      path |> File.read!() |> String.split("\n", trim: true) |> Enum.map(&Jason.decode!/1)

    assert %{"run" => "label_switch dry run", "scope" => "Waste", "laws" => 3, "workers" => 2} =
             first

    assert Map.has_key?(first, "started_at") and Map.has_key?(first, "commit")
    assert %{"run" => "labels stage"} = second
  end
end
