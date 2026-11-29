defmodule SertantaiLegal.Scraper.ChangeVocabulary.EvidencePreview do
  @moduledoc """
  A candidate evidence rule previewed in memory (Waste, Water and Climate:
  Evidence): stored changes resolved by the rules as they are and by a
  candidate, and the winners that move, counted by attribute, from source
  and to source. `feed_first/2` makes the candidate the three decided rules
  ask for: legislation.gov.uk first where it speaks and the law's text
  differs (RULES `amending-legislation-gov-uk-first-where-it-speaks`,
  `extent-feed-first-where-it-speaks`, `feed-differences-are-patterns-by-feed-coverage`).
  Pure; `mix lat.evidence_check --preview` loads and prints it.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Evidence}

  @derived [:feed, :markup]

  # the decisions' options, by name: the attributes legislation.gov.uk
  # overrides the law's text for (`:bound`: the feed's effect extent first
  # in bounding the change)
  @candidates %{
    "operation" => [:operation],
    "level" => [:level],
    "date" => [:date],
    "date-partial-commenced-by" => [:date, :partial, :commenced_by],
    "extent" => [:bound],
    "extent-application" => [:bound, :territory]
  }

  @type move :: {atom(), atom() | nil, atom() | nil}

  @doc "The named candidates (`--preview NAME`): name → the attributes."
  @spec candidates() :: %{String.t() => [atom()]}
  def candidates, do: @candidates

  @doc """
  `rules` with legislation.gov.uk overriding the law's text for each of
  `attributes` where it gives another value (`Evidence` `overrides`: its
  entries in the table's own order, with their conditions), and with
  `:bound` the feed's effect extent first in bounding the change.
  Everything else resolves as it is.
  """
  @spec feed_first(Evidence.rules(), [atom()]) :: Evidence.rules()
  def feed_first(rules, attributes) do
    overrides =
      for {attribute, order} <- rules.table, attribute in attributes, into: rules.overrides do
        {attribute, order |> Enum.filter(&(elem(&1, 0) in @derived)) |> Enum.map(&placed/1)}
      end

    bound =
      if :bound in attributes, do: [{:feed, :effect_extent} | rules.bound], else: rules.bound

    %{rules | overrides: overrides, bound: bound}
  end

  # the feed's operation speaks only for the provision it places the effect
  # on (as its level does: `:placed_here`), never for a row Merge lent the
  # event to (WIA s.42(1A)(a): the feed substitutes s.42(1A), the quote
  # inserts (a))
  defp placed({:feed, :operation}), do: {:feed, :operation, :placed_here}
  defp placed(entry), do: entry

  @doc """
  The moves from `base` to `candidate` (the same changes, in order): per
  `{attribute, from source, to source}`, the changes whose winner or value
  moved and how many of them took another value.
  """
  @spec diff([Change.t()], [Change.t()]) :: %{
          move() => %{changes: pos_integer(), values_changed: non_neg_integer()}
        }
  def diff(base, candidate) do
    base
    |> changed(candidate)
    |> Enum.group_by(&{&1.attribute, &1.from, &1.to}, &(&1.was != &1.now))
    |> Map.new(fn {move, changed} ->
      {move, %{changes: length(changed), values_changed: Enum.count(changed, & &1)}}
    end)
  end

  @doc """
  Each attribute whose winner or value moved, one item a change and
  attribute: its key, target, the sources from and to, and the values it
  `was` and is `now`.
  """
  @spec changed([Change.t()], [Change.t()]) :: [map()]
  def changed(base, candidate) do
    for {b, c} <- Enum.zip(base, candidate),
        {attribute, from} <- b.resolved.sources,
        to = Map.get(c.resolved.sources, attribute),
        from != to or Map.get(b.resolved, attribute) != Map.get(c.resolved, attribute),
        do: %{
          key: b.key,
          target: b.target,
          attribute: attribute,
          from: from,
          to: to,
          was: Map.get(b.resolved, attribute),
          now: Map.get(c.resolved, attribute)
        }
  end
end
