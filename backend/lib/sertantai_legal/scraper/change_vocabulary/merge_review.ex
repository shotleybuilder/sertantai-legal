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
    another source: a split's tell-tale where the cause is a split risk;
  - `naming`: of the feed's effects beside it by the same law, those whose
    affecting provisions name the law text's own amending provision (two
    or more: the partner rule keeps it apart by design, no snowball);
  - `dropped`: it holds a row's ending its substitution's quote no longer
    makes (`#dropped`), which carries the substitution's event on its row.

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
          partners: non_neg_integer(),
          naming: non_neg_integer(),
          dropped: boolean()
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
      partners: 0,
      naming: 0,
      dropped: false
    }

  def checks(%{change: c, by: by}, changes) do
    %{
      named: named(c),
      one_family: one_family?(c),
      cites_law: cites_law(c, by),
      dates_agree: dates_agree(c),
      placed_related: placed_related(c),
      partners: Enum.count(changes, &partner?(c, &1, by)),
      naming: naming(c, changes, by),
      dropped: Enum.any?(c.aliases, &String.ends_with?(&1, "#dropped"))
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

  @review "backend/data/reports/merge/wwc-gate-review-1.md"

  @doc """
  A group's proposed name (a dry run for `merges.json`, never written by
  itself): `{:known, name}` when every change of the group passes its
  cause's shape rule (Waste, Water and Climate: Merge, review 1), else nil
  — the group is read by hand.
  """
  @spec propose(String.t(), String.t(), [checks()]) :: {:known, String.t()} | nil
  def propose(cause, by, checks) do
    with nil <- strict(rule(cause, by), checks), do: qualified(cause, checks)
  end

  defp strict(nil, _checks), do: nil

  defp strict({test, name}, checks),
    do: if(checks != [] and Enum.all?(checks, test), do: {:known, "known: #{name} (#{@review})"})

  # a joined event every change of which is one event by shape, its name
  # saying which of the review's shapes the group holds: the feed naming
  # nothing (the Feed reader's bare "Sch.", parked), dates apart (the
  # Commencement reader's), a dropped row's ending carrying its substitution
  defp qualified(cause, checks)
       when cause in [
              "a joined event lent to a provision its effect doesn't name",
              "operation differs"
            ] do
    if checks != [] and Enum.all?(checks, &one_event?(&1, cause)) do
      shapes =
        [
          {Enum.any?(checks, &(&1.named == nil)),
           "the feed's effect naming no amending provision, joined by its law and place (where a bare 'Sch.' is dropped, the Feed reader's parked feed-affecting-bare-schedule-dropped)"},
          {Enum.any?(checks, &(&1.named == :related)),
           "the law's text naming one within the feed's amending provision"},
          {Enum.any?(checks, &(&1.dates_agree == false)),
           "dates apart: the date is the Commencement reader's"},
          {Enum.any?(checks, & &1.dropped),
           "a dropped row's ending carrying its substitution's event on its own row (Decision 3)"}
        ]
        |> Enum.filter(&elem(&1, 0))
        |> Enum.map_join("; ", &elem(&1, 1))

      {:known,
       "known: one event each by shape, the rest naming the feed's own amending provision; #{shapes} (#{@review})"}
    end
  end

  defp qualified(_cause, _checks), do: nil

  defp one_event?(c, "operation differs"), do: c.named != false and c.placed_related != false
  defp one_event?(c, _lent), do: c.named != false and (c.one_family or c.dropped)

  @modification "Water Act 2003 s.36(2) is a read-as modification ('each reference to the Director General … is to have effect as a reference to the Water Services Regulation Authority'), recorded by the feed as modified on the Act; legislation.gov.uk then edited the words throughout (M_F_ markup): one event each, nothing to join; whether the editorial text opens a version is the Markup reader's and the Label fold's (rule 9, raised)"

  defp rule("markup alone", "UK_ukpga_2003_37"), do: {&(&1.cites_law != false), @modification}

  defp rule("markup alone beside its joined twin", "UK_ukpga_2003_37"),
    do: {&(&1.cites_law != false), @modification}

  defp rule("a joined event lent to a provision its effect doesn't name", _),
    do:
      {&(&1.named == true and &1.one_family and &1.dates_agree != false),
       "one instruction making several provisions, the law's text naming the feed effect's own amending provision, one operation family, the dates not apart: its other places take the event (by design, Merge joined_instruction; checked by shape)"}

  defp rule("operation differs", _),
    do:
      {&(&1.named in [true, :related] and &1.placed_related != false),
       "one event, the law's text naming the feed's amending provision (or one within it) and placed where the feed places it; the operation is the Amending-law reader's and Evidence's (checked by shape)"}

  defp rule("legacy markup id", _),
    do:
      {&(&1.cites_law != false),
       "a legacy or EU consolidation markup id joined to legislation.gov.uk's feed effect by the same law on its own provision, its note citing the law: one event (checked by shape)"}

  defp rule("operations differ in legislation.gov.uk: " <> _, _),
    do:
      {&(&1.named != false),
       "legislation.gov.uk's feed and markup name one effect id with unlike operations (its own record): one event; the value is Evidence's (checked by shape)"}

  defp rule("several markup records", _),
    do:
      {&(&1.cites_law == true and &1.one_family),
       "several markup elements of one event (notes citing the same law and amending provision) in one change: one event (checked by shape)"}

  defp rule("related amending provision", _),
    do:
      {&(&1.named == :related and &1.one_family),
       "one event; the feed names a part of the amending provision the law's text names (a Schedule's Part, a paragraph's sub-paragraph), or the whole of it: related, one operation family (checked by shape)"}

  defp rule("related amending provision, dates differ", _),
    do:
      {&(&1.named == :related and &1.one_family),
       "one event (the feed naming a part of the law text's amending provision, one operation family); the date is the Commencement reader's (checked by shape)"}

  defp rule("legislation.gov.uk names no amending provision", _),
    do:
      {&(&1.named == nil and &1.one_family and &1.placed_related != false),
       "the feed's effect names no amending provision; the law's text by the same law on the same provision, one operation family: one event (checked by shape)"}

  defp rule("two law-text records", _),
    do:
      {&(&1.named == true and &1.one_family),
       "the law's text states one change twice (its operative provision and its repeals Schedule), the feed's effect naming both: one event (checked by shape)"}

  defp rule("spread: joined across provisions", _),
    do:
      {fn _ -> true end,
       "one amending provision (a repeals table or Schedule, an insertion of several provisions) under one key across the provisions it names: by design"}

  defp rule("unjoined", _),
    do:
      {&(&1.partners == 0 or &1.naming != 1),
       "nothing to join: nothing beside it by its law of its operation family stated by another source; or the feed's effects beside it name other amending provisions (other events); or several name its own, kept apart by design (the partner rule: no snowball) (checked by shape)"}

  defp rule("markup alone", _),
    do:
      {&(&1.partners == 0),
       "markup only: legislation.gov.uk's feed holds no effect for it and nothing beside it, by its law on a related provision of its operation family, is stated by another source: nothing to join (checked by shape)"}

  defp rule(_cause, _by), do: nil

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

  defp naming(c, changes, by) do
    case law_text_refs(c) do
      [] ->
        0

      refs ->
        Enum.count(changes, fn d ->
          beside?(c, d, by) and :feed in MergeStrata.sources(d) and
            Enum.any?(
              Compound.expand(List.flatten(Change.values(d, :feed, :affecting))),
              &(&1 in refs)
            )
        end)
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
