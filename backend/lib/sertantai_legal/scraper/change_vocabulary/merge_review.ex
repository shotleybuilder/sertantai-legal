defmodule SertantaiLegal.Scraper.ChangeVocabulary.MergeReview do
  @moduledoc """
  The merge gate review's shape checks (Waste, Water and Climate: Merge,
  2026-11-29): for one gate entry (`MergeGate.entries/2`), what its own
  claims and the changes beside it say about one event, so every change of
  an unnamed group is checked by shape in code before its group is read.

  - `named`: the law text's amending provision is one legislation.gov.uk
    names (the feed's, a compound as its pieces, or a note's); `related`
    when only within or above one; nil with no law-text record or nothing
    named;
  - `one_family`: every source's operation is one family (text, removal);
  - `cites_law`: a markup note cites the change's amending law (nil: no
    markup);
  - `dates_agree`: the feed's date is one of the law's commencement dates
    (nil: one side undated);
  - `placed_related`: the feed's placement is the change's provision, or
    above or below it (nil: no placement);
  - `partners`: other changes by the same amending law, of the same
    operation family, on the provision or one above or below it, stated by
    another source: a split's tell-tale where the cause is a split risk.

  Pure; `mix lat.merge_check --gate --dump FILE` writes the groups.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Merge, MergeGate, MergeStrata}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Merge.{Compound, Partner}
  alias SertantaiLegal.Scraper.LatRef

  @type checks :: %{
          named: boolean() | :related | nil,
          one_family: boolean(),
          cites_law: boolean() | nil,
          dates_agree: boolean() | nil,
          placed_related: boolean() | nil,
          partners: non_neg_integer()
        }

  @doc "One gate entry's shape checks, against the amended law's changes."
  @spec checks(MergeGate.entry(), [Change.t()]) :: checks()
  def checks(%{change: nil}, _changes),
    do: %{
      named: nil,
      one_family: true,
      cites_law: nil,
      dates_agree: nil,
      placed_related: nil,
      partners: 0
    }

  def checks(%{change: c, by: by}, changes) do
    %{
      named: named(c),
      one_family: one_family?(c),
      cites_law: cites_law(c, by),
      dates_agree: dates_agree(c),
      placed_related: placed_related(c),
      partners: Enum.count(changes, &partner?(c, &1, by))
    }
  end

  @doc "A group's checks counted: \"named 3/4, related 1, one operation family 4/4, …\"."
  @spec summary([checks()]) :: String.t()
  def summary(checks) do
    n = length(checks)
    count = fn key, value -> Enum.count(checks, &(Map.get(&1, key) == value)) end

    [
      "named #{count.(:named, true)}/#{n}",
      "related #{count.(:named, :related)}",
      "one operation family #{count.(:one_family, true)}/#{n}",
      "note cites the law #{count.(:cites_law, true)}, not #{count.(:cites_law, false)}",
      "dates agree #{count.(:dates_agree, true)}, differ #{count.(:dates_agree, false)}",
      "placed related #{count.(:placed_related, true)}, not #{count.(:placed_related, false)}",
      "with partners #{Enum.count(checks, &(&1.partners > 0))}"
    ]
    |> Enum.join(", ")
  end

  @doc "One change as the review reads it: keys, sources, each source's values, its checks."
  @spec brief(Change.t()) :: map()
  def brief(c) do
    %{
      target: c.target,
      key: c.key,
      aliases: c.aliases,
      sources: MergeStrata.sources(c),
      law_text_refs: law_text_refs(c),
      feed: values(c, :feed),
      markup: values(c, :markup),
      law_text: values(c, :law_text),
      commencement_dates: Change.values(c, :commencement, :date)
    }
  end

  @doc "A group's entries for the review file: each change briefed, its checks and the changes beside it."
  @spec group([MergeGate.entry()], %{String.t() => [Change.t()]}) :: [map()]
  def group(entries, by_law) do
    for e <- entries, do: entry(e, Map.get(by_law, e.law, []))
  end

  defp entry(e, changes) do
    base = %{law: e.law, words: e.words, checks: checks(e, changes)}

    case e.change do
      nil -> base
      c -> Map.merge(base, %{change: brief(c), beside: beside(c, changes, e.by)})
    end
  end

  defp beside(c, changes, by),
    do: changes |> Enum.filter(&beside?(c, &1, by)) |> Enum.take(8) |> Enum.map(&brief/1)

  @doc """
  The invisible-split scan (the Fire and OH&S: Merge lesson): each change
  only the law's text states beside a feed effect by its law, on its
  provision or one above or below it, whose affecting provisions name the
  law text's own amending provision; with its stratum (`MergeStrata`), nil
  where no stratum holds it — one event the gate cannot see; `kind`
  `:dropped_under_parent` for a row its parent's substitution no longer
  makes (apart by design), else `:to_read`.
  """
  @spec invisible_splits([Change.t()]) :: [
          %{
            target: String.t(),
            key: String.t(),
            twins: [String.t()],
            stratum: atom() | nil,
            kind: :dropped_under_parent | :to_read
          }
        ]
  def invisible_splits(changes) do
    strata = changes |> MergeStrata.classify() |> Map.new(fn {c, s} -> {{c.key, c.target}, s} end)

    for c <- changes,
        MergeStrata.sources(c) == [:law_text],
        refs = law_text_refs(c),
        refs != [],
        twins = for(d <- changes, twin?(c, d, refs), do: d.target),
        twins != [],
        do: %{
          target: c.target,
          key: c.key,
          twins: Enum.uniq(twins),
          stratum: Map.get(strata, {c.key, c.target}),
          kind: kind(c, twins)
        }
  end

  # a row a whole substitution's quote no longer makes (`AmendingLaw.Dropped`)
  # beside its parent's substitution: another change on another provision
  defp kind(c, twins) do
    if String.ends_with?(c.key, "#dropped") and c.target not in twins,
      do: :dropped_under_parent,
      else: :to_read
  end

  defp twin?(c, d, refs) do
    d.key != c.key and :feed in MergeStrata.sources(d) and by_of(d) == by_of(c) and
      related?(d.target, c.target) and
      Enum.any?(Compound.expand(List.flatten(Change.values(d, :feed, :affecting))), &(&1 in refs))
  end

  defp values(c, source) do
    for attr <- [:operation, :level, :date, :affecting, :placed, :cited, :note, :by],
        (v = Change.values(c, source, attr)) != [],
        into: %{},
        do: {attr, Enum.map(v, &plain/1)}
  end

  defp plain(v) when is_tuple(v), do: inspect(v)
  defp plain(v) when is_list(v), do: Enum.map(v, &plain/1)
  defp plain(v), do: v

  defp law_text_refs(c),
    do: c.aliases |> Enum.filter(&law_text_key?/1) |> Enum.flat_map(&Partner.key_refs/1)

  defp named(c) do
    refs = law_text_refs(c)

    names =
      Compound.expand(List.flatten(Change.values(c, :feed, :affecting))) ++
        List.flatten(Change.values(c, :markup, :affecting))

    cond do
      refs == [] or names == [] -> nil
      Enum.any?(refs, &(&1 in names)) -> true
      Enum.any?(refs, fn r -> Enum.any?(names, &within?(r, &1)) end) -> :related
      true -> false
    end
  end

  # one amending provision within the other ("para.8(a)" in "para.8")
  defp within?(a, b), do: prefix?(a, b) or prefix?(b, a)

  defp prefix?(a, b),
    do: String.starts_with?(a, b <> "(") or String.starts_with?(a, b <> ".")

  defp one_family?(c) do
    ops =
      Change.values(c, :feed, :operation) ++
        Change.values(c, :markup, :operation) ++ Change.values(c, :law_text, :operation)

    ops |> Enum.map(&Merge.family/1) |> Enum.uniq() |> length() <= 1
  end

  defp cites_law(c, by) do
    case Change.values(c, :markup, :cited) do
      [] -> nil
      cited -> by in cited
    end
  end

  defp dates_agree(c) do
    case {Change.values(c, :feed, :date), Change.values(c, :commencement, :date)} do
      {[], _} -> nil
      {_, []} -> nil
      {feed, own} -> Enum.any?(feed, &(&1 in own))
    end
  end

  defp placed_related(c) do
    case for(p <- Change.values(c, :feed, :placed), is_binary(p), p != "*", do: p) do
      [] -> nil
      placed -> Enum.any?(placed, &related?(&1, c.target))
    end
  end

  defp partner?(c, d, by) do
    beside?(c, d, by) and family(d) == family(c) and
      MergeStrata.sources(d) -- MergeStrata.sources(c) != []
  end

  defp beside?(c, d, by),
    do: d.key != c.key and by_of(d) in [by, "-"] and related?(d.target, c.target)

  defp family(c),
    do:
      Merge.family(
        Change.value(c, :feed, :operation) || Change.value(c, :law_text, :operation) ||
          Change.value(c, :markup, :operation)
      )

  defp by_of(c),
    do:
      Change.value(c, :feed, :by) || Change.value(c, :law_text, :by) ||
        Change.value(c, :markup, :cited) || "-"

  defp related?(a, b), do: a == b or a in LatRef.ancestors(b) or b in LatRef.ancestors(a)

  defp law_text_key?(id), do: String.starts_with?(id, "UK_") and String.contains?(id, ":")
end
