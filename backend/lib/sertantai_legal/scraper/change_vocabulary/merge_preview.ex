defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergePreview do
  @moduledoc """
  A merge fix previewed (Waste, Water and Climate: Merge, 2026-11-29): a
  law's stored changes against its changes built in memory by the new
  code, on full keys (key and target): the changes gone, the changes new,
  and those whose joined records (aliases) moved. Pure;
  `mix lat.merge_check --preview --laws A,B` builds and prints it.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.Change

  @type id :: {String.t(), String.t()}
  @type t :: %{
          gone: [id()],
          added: [id()],
          rejoined: [{id(), [String.t()], [String.t()]}]
        }

  @doc "The stored changes `old` against the built `new`."
  @spec diff([Change.t()], [Change.t()]) :: t()
  def diff(old, new) do
    {o, n} = {index(old), index(new)}

    %{
      gone: o |> Map.keys() |> Enum.reject(&Map.has_key?(n, &1)) |> Enum.sort(),
      added: n |> Map.keys() |> Enum.reject(&Map.has_key?(o, &1)) |> Enum.sort(),
      rejoined:
        for(
          {id, a} <- o,
          b = Map.get(n, id),
          b != nil and a != b,
          do: {id, a -- b, b -- a}
        )
        |> Enum.sort()
    }
  end

  @doc "One line per difference."
  @spec lines(t()) :: [String.t()]
  def lines(%{gone: gone, added: added, rejoined: rejoined}) do
    Enum.map(gone, fn {k, t} -> "  gone  #{k} @ #{t}" end) ++
      Enum.map(added, fn {k, t} -> "  new   #{k} @ #{t}" end) ++
      Enum.map(rejoined, fn {{k, t}, lost, took} ->
        "  moved #{k} @ #{t}: lost #{Enum.join(lost, ", ")}; took #{Enum.join(took, ", ")}"
      end)
  end

  defp index(changes),
    do: Map.new(changes, &{{&1.key, &1.target}, &1.aliases |> List.delete(&1.key) |> Enum.sort()})
end
