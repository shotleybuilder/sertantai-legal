defmodule SertantaiLegal.Scraper.ChangeVocabulary.Label.EarlyPart do
  @moduledoc """
  A provision partly in force from a part's earlier commencement, before
  its own full one (Waste, Water and Climate: Label fold, Decision 4: NERC
  2006 s.61, s.61(1) partly from 2006-10-01, the section from 2007-05-10).
  `ChangeVocabulary.Parts` covers a provision with no full commencement of
  its own; this covers one whose own comes later. Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Evidence}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Label.Facts
  alias SertantaiLegal.Scraper.LatRef

  @doc """
  `changes` with a partial commencement of `id` on the earliest dated
  commencement of a provision directly under it, where that is before
  `id`'s own first full commencement, nothing commences `id` by then, some
  part is not yet wholly in force then, and none of its own commencements
  is for one territory.
  """
  @spec add([Change.t()], String.t()) :: [Change.t()]
  def add(changes, id) do
    own = Enum.filter(changes, &(&1.target == id and commenced?(&1)))

    with false <- Enum.any?(own, &territorial?/1),
         %Date{} = full <- first_full(own),
         %Date{} = early <- first_part(changes, id),
         :lt <- Date.compare(early, full),
         false <- all_parts_in_force?(changes, id, early),
         false <- Enum.any?(own, &(Date.compare(&1.resolved.date, early) != :gt)) do
      changes ++ [partial(id, early)]
    else
      _ -> changes
    end
  end

  # its own commencement for one territory: where the rest stands is the
  # territories' to say (ukpga 2003/33 s.10(2), for S by SSI 2005/52)
  defp territorial?(c), do: c.resolved.territory != nil or Facts.territory_only(c) != nil

  defp commenced?(c), do: c.resolved.operation == :commenced and c.resolved.date != nil

  defp first_full(own) do
    own
    |> Enum.reject(& &1.resolved.partial)
    |> Enum.map(& &1.resolved.date)
    |> Enum.min(Date, fn -> nil end)
  end

  defp first_part(changes, id) do
    changes
    |> Enum.filter(&(commenced?(&1) and parent(&1.target) == id))
    |> Enum.map(& &1.resolved.date)
    |> Enum.min(Date, fn -> nil end)
  end

  # every part wholly in force by then: not partly in force, the sources
  # disagree on the day (SI 2025/1218 reg.4)
  defp all_parts_in_force?(changes, id, day) do
    changes
    |> Enum.filter(&(commenced?(&1) and parent(&1.target) == id))
    |> Enum.group_by(& &1.target)
    |> Enum.all?(fn {_part, cs} -> Enum.any?(cs, &full_by?(&1, day)) end)
  end

  defp full_by?(c, day), do: not c.resolved.partial and Date.compare(c.resolved.date, day) != :gt

  defp parent(ref), do: ref |> LatRef.ancestors() |> Enum.at(1)

  # as `ChangeVocabulary.Parts` records it: a commencement through its
  # parts names no law, its tier the commencement's
  defp partial(id, date) do
    %Change{
      key: "parts:#{id}@#{date}",
      target: id,
      resolved: %Evidence.Resolved{
        operation: :commenced,
        level: :words,
        territory: nil,
        date: date,
        by: nil,
        retained: false,
        partial: true,
        saved: false,
        sources: %{date: :commencement, partial: :commencement, commenced_by: :commencement},
        tiers: Map.new(~w(date partial commenced_by)a, &{&1, :primary})
      }
    }
  end
end
