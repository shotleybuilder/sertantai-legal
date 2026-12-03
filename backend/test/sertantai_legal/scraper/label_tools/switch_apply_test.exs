defmodule SertantaiLegal.Scraper.LabelTools.SwitchApplyTest do
  @moduledoc """
  The switch's apply (`lat.label_switch --apply`; code review of fff25b98,
  finding 3): a built law whose changes are current is folded again with no
  build; a stale or never-built law is built first; a law whose refresh
  fails is listed as failed, and the rest still run.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.LabelTools.SwitchApply

  # StaleStages.changes/0's shape: each built law → {reasons, inputs}
  @changes %{"UK_current" => {[], %{}}, "UK_stale" => {[:code_version], %{}}}

  defp runners(me, fail \\ []) do
    [
      changes: @changes,
      workers: 2,
      refold: fn law ->
        send(me, {:refold, law})
        if law in fail, do: {:error, :violations}, else: :ok
      end,
      refresh: fn law ->
        send(me, {:refresh, law})
        if law in fail, do: {:error, :no_clml}, else: :ok
      end
    ]
  end

  test "current laws refold, stale and never-built laws are built first" do
    assert SwitchApply.run(~w(UK_current UK_stale UK_new), runners(self())) == []

    assert_received {:refold, "UK_current"}
    assert_received {:refresh, "UK_stale"}
    assert_received {:refresh, "UK_new"}
    refute_received {:refresh, "UK_current"}
    refute_received {:refold, "UK_stale"}
  end

  test "a law that fails is listed, in the laws' order; the others still run" do
    assert SwitchApply.run(~w(UK_new UK_current UK_stale), runners(self(), ~w(UK_new UK_stale))) ==
             ~w(UK_new UK_stale)

    assert_received {:refold, "UK_current"}
  end

  test "a law whose refresh raises is a failed law, not the run's end" do
    opts = Keyword.put(runners(self()), :refresh, fn _ -> raise "boom" end)
    assert SwitchApply.run(~w(UK_current UK_new), opts) == ["UK_new"]
  end
end
