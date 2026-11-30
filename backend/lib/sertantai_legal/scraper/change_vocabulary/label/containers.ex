defmodule SertantaiLegal.Scraper.ChangeVocabulary.Label.Containers do
  @moduledoc """
  A Part, Chapter or Title row's label from the rows it holds.

  Prospective while every row it holds is (Waste, Water and Climate: Label
  fold, Decision 4: asc 2025/4 Pt 2, in force from the Act's start while
  its sections waited for orders): `open/2`.

  Gone once every row it holds is gone (Jason
  2026-10-30, CV-S09 round 6: NISR 1997/248 Pt IV, its regulations 13–17
  revoked 2006, had stayed in force): repealed on the day its last child
  was — repealed_saved if any child was saved, where they were saved — and
  credited to the laws that repealed them. An exception to C9 for
  containers only: a provision's own children never reach it. Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.Label
  alias SertantaiLegal.Scraper.Territory

  @gone [:repealed, :repealed_saved]
  @live [:in_force, :in_force_partial]

  @doc """
  `labels` (row id → periods) with each container row closed by its
  children's repeals; `containers` gives each row the containers holding
  it (`Label.containers/2`), nearest first.
  """
  @spec close(%{String.t() => [Label.period()]}, %{String.t() => [String.t()]}) ::
          %{String.t() => [Label.period()]}
  def close(labels, containers) do
    children = children(containers)

    Map.new(labels, fn {id, periods} ->
      case Map.get(children, id) do
        nil -> {id, periods}
        kids -> {id, closed(periods, Enum.map(kids, &List.last(Map.get(labels, &1, []))))}
      end
    end)
  end

  @doc """
  `labels` with each container row prospective, its in force and partly in
  force periods, until the first day a row it holds is not prospective;
  `containers` as for `close/2`.
  """
  @spec open(%{String.t() => [Label.period()]}, %{String.t() => [String.t()]}) ::
          %{String.t() => [Label.period()]}
  def open(labels, containers) do
    children = children(containers)

    Map.new(labels, fn {id, periods} ->
      # a Chapter it holds is judged here too: only the rows under it count
      kids = children |> Map.get(id, []) |> Enum.reject(&Map.has_key?(children, &1))

      if kids != [] and held_from_start?(periods, kids, labels),
        do: {id, opened(periods, first_live(kids, labels))},
        else: {id, periods}
    end)
  end

  # every row it holds is there by its first in force day: a row begun
  # later is not prospective before then (NISR 2017/90 Pt 4, its
  # regulations begun by a 2020 substitution)
  defp held_from_start?(periods, kids, labels) do
    case Enum.find(periods, &(&1.status in @live)) do
      nil -> false
      first -> Enum.all?(kids, &there_by?(Map.get(labels, &1, []), first.valid_from))
    end
  end

  defp there_by?([p | _], day), do: Date.compare(p.valid_from, day) != :gt
  defp there_by?([], _day), do: false

  defp children(containers) do
    for {id, held_by} <- containers, c <- held_by, reduce: %{} do
      acc -> Map.update(acc, c, [id], &[id | &1])
    end
  end

  # the first day a held row is not prospective; :never when none is
  defp first_live(kids, labels) do
    kids
    |> Enum.flat_map(&Map.get(labels, &1, []))
    |> Enum.reject(&(&1.status == :prospective))
    |> Enum.map(& &1.valid_from)
    |> Enum.min(Date, fn -> :never end)
  end

  defp opened(periods, live) do
    periods
    |> Enum.flat_map(&split(&1, live))
    |> Enum.chunk_while(nil, &join/2, &{:cont, &1, nil})
    |> Enum.reject(&is_nil/1)
  end

  defp split(%{status: s} = p, live) when s in @live do
    cond do
      before?(p.valid_from, live) and (p.valid_to == nil or after?(p.valid_to, live)) and
          live != :never ->
        [%{prospective(p) | valid_to: live}, %{p | valid_from: live}]

      before?(p.valid_from, live) ->
        [prospective(p)]

      true ->
        [p]
    end
  end

  defp split(p, _live), do: [p]

  defp before?(_date, :never), do: true
  defp before?(date, live), do: Date.compare(date, live) == :lt

  defp after?(date, live), do: Date.compare(date, live) == :gt

  defp prospective(p) do
    tiers =
      Map.merge(
        Map.get(p, :tiers, %{}),
        Map.new(~w(in_force_from changed_by commenced_by)a, &{&1, nil})
      )

    %{p | status: :prospective, in_force_from: nil, changed_by: [], commenced_by: []}
    |> Map.put(:tiers, tiers)
  end

  # two prospective periods side by side with the same territory are one
  defp join(p, nil), do: {:cont, p}

  defp join(p, %{status: :prospective, territory: t} = acc)
       when p.status == :prospective and p.territory == t,
       do: {:cont, %{acc | valid_to: p.valid_to}}

  defp join(p, acc), do: {:cont, acc, p}

  defp closed([], _lasts), do: []

  defp closed(periods, lasts) do
    current = List.last(periods)

    cond do
      current.status in @gone -> periods
      Enum.any?(lasts, &(is_nil(&1) or &1.status not in @gone)) -> periods
      true -> close_on(periods, current, lasts)
    end
  end

  defp close_on(periods, current, lasts) do
    date = lasts |> Enum.map(& &1.valid_from) |> Enum.max(Date)
    saved = Enum.filter(lasts, &(&1.status == :repealed_saved))

    territory =
      if saved == [],
        do: "nowhere",
        else: saved |> Enum.map(& &1.territory) |> Enum.reject(&is_nil/1) |> union()

    if Date.compare(date, current.valid_from) == :gt do
      gone = %{
        current
        | valid_from: date,
          valid_to: nil,
          status: if(saved == [], do: :repealed, else: :repealed_saved),
          territory: territory,
          in_force_from: nil,
          changed_by: lasts |> Enum.flat_map(& &1.changed_by) |> Enum.uniq() |> Enum.sort(),
          commenced_by: [],
          tiers: tiers(current, lasts, territory)
      }

      List.replace_at(periods, -1, %{current | valid_to: date}) ++ [gone]
    else
      periods
    end
  end

  defp union([]), do: nil
  defp union(ts), do: Territory.union(ts)

  # derived when any child's repeal rests on legislation.gov.uk; a field
  # whose value stays keeps its tier (CV-S09 round 7: NISR 2009/238 Pt 2,
  # its territory NI unchanged, had taken "primary")
  defp tiers(current, lasts, territory) do
    fields =
      if territory == current.territory,
        do: ~w(status changed_by)a,
        else: ~w(status territory changed_by)a

    current.tiers
    |> Map.merge(Map.new(~w(in_force_from commenced_by)a, &{&1, nil}))
    |> Map.merge(child_tiers(lasts, fields))
  end

  defp child_tiers(lasts, fields) do
    Map.new(fields, fn f ->
      ts = Enum.map(lasts, &get_in(&1, [:tiers, f]))

      {f,
       cond do
         :derived in ts -> :derived
         :primary in ts -> :primary
         true -> nil
       end}
    end)
  end
end
