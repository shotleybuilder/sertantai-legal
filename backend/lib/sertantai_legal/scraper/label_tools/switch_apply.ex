defmodule SertantaiLegal.Scraper.LabelTools.SwitchApply do
  @moduledoc """
  The switch's apply (`mix lat.label_switch --apply`): each of a family's
  laws written through `LabelRefresh`, several at once, the heaviest first.
  A built law whose changes are current is folded again from them, through
  the disk cache its dry run wrote (`LabelRefresh.refold/2`); a stale or
  never-built law is built first (`LabelRefresh.run/2`), as
  `LabelSwitch.apply_action/3` decides (Round 4 readiness, runs in hours,
  #219). Thin orchestrator: the runners and the staleness come in as
  options, so the plan is tested with no database (code review of
  fff25b98, finding 3).
  """

  alias SertantaiLegal.Scraper.{LabelRefresh, LawRunner}
  alias SertantaiLegal.Scraper.ChangeVocabulary.{LabelSwitch, StaleStages}
  alias SertantaiLegal.Scraper.LabelTools.FoldCache

  @doc """
  Writes each of `laws` and returns those that failed, in the laws' order.
  `opts`: `:changes` (`StaleStages.changes/0`'s map: each built law →
  `{reasons, inputs}`; read once, the built laws its keys); `:refold` and
  `:refresh` (law → `:ok | {:error, why}`); `:workers` and `:weight`, as
  `LawRunner.run/4`. A law that raises is a failed law, not the run's end.
  """
  @spec run([String.t()], keyword()) :: [String.t()]
  def run(laws, opts \\ []) do
    changes = Keyword.get_lazy(opts, :changes, &StaleStages.changes/0)
    built = MapSet.new(Map.keys(changes))
    stale = MapSet.new(for {law, {[_ | _], _}} <- changes, do: law)
    refold = Keyword.get(opts, :refold, &refold/1)
    refresh = Keyword.get(opts, :refresh, &refresh/1)

    one = fn law ->
      case LabelSwitch.apply_action(law, built, stale) do
        :refold -> refold.(law)
        :refresh -> refresh.(law)
      end
    end

    by_law = LawRunner.run(laws, one, fn _, _ -> :ok end, Keyword.take(opts, [:workers, :weight]))
    for law <- laws, by_law[law] != :ok, do: law
  end

  defp refold(law), do: LabelRefresh.refold(law, rows: &FoldCache.rows/1)
  defp refresh(law), do: LabelRefresh.run(law, rows: &FoldCache.rows/1)
end
