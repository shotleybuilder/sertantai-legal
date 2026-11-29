defmodule SertantaiLegal.Scraper.ChangeVocabulary.Conflicts do
  @moduledoc """
  Where the law's text and legislation.gov.uk disagree (source authority,
  Jason 2026-10-21: "primary wins, conflicts reported"). Derived from the
  merged changes, never stored (CV-04), so the rules can change without a
  rebuild. Three kinds (`report/1`):

  - `:value` — inside one change, a primary value and a derived claim on
    the same attribute that differ (`values/1`). Like for like only: the
    markup shows a substitution as an insertion (`@agree`), the law
    commencing a change is not the law making it (`commenced_by` apart),
    words the law's text changes in a provision are a whole provision
    where the change sits below it (`:placed`), the feed's level speaks
    only for the provision it names, its "in part" is words omitted, and
    its first stage is not the completing date (`like?/5`).
  - `:unjoined` — a change only the law's text states beside a change only
    legislation.gov.uk states, by the same law, on the same provision or
    one above or below it: likely one event the merge left as two (both
    fold into the label).
  - `:uncovered` — a text change only legislation.gov.uk states although
    the amending provision it names was read (`missing: :primary`: the
    reader found no rule there), or only the law's text states with no
    record from legislation.gov.uk (`missing: :derived`). Commencements
    are not counted: a law's own commencement of each provision is the
    law's alone.
  - `:unread` — a text change only legislation.gov.uk states whose
    amending provision was not read (the read pass reads what our notes
    point to): coverage, not disagreement.

  Value conflicts compare the law's text with legislation.gov.uk's markup
  and feed only — not with our own inference of an affecting law's
  territory (`:law`).

  Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Evidence}
  alias SertantaiLegal.Scraper.Commencement.ClmlRef
  alias SertantaiLegal.Scraper.LatRef

  @type value_conflict :: {atom(), {atom(), term()}, {atom(), term()}}

  # a primary value and the markup's that say the same thing: its Addition
  # marks a substitution's new words (CV-S08). The feed's "inserted" against
  # the law's "substituted" is a disagreement: a quote's new number (asp
  # 2002/3 s.29C; Waste, Water and Climate: Evidence, Decision 1)
  @agree [{:markup, :operation, :substituted, :inserted}]

  @text ~w(inserted substituted repealed repealed_in_part renumbered)a

  # the derived sources that are legislation.gov.uk's
  @legislation_gov_uk [:markup, :feed]

  @doc "The change's primary values each derived claim on the same attribute contradicts."
  @spec values(Change.t()) :: [value_conflict()]
  def values(%Change{resolved: nil}), do: []

  def values(%Change{resolved: r} = c) do
    # from the list, not the tiers map: a map's atom keys iterate in
    # atom-table order, which moves between VMs (Maritime Safety: Store and
    # build, 2026-11-06)
    derived = for s <- @legislation_gov_uk, Evidence.tier(s) == :derived, do: s

    own =
      for {attribute, source} <- Enum.sort(r.sources),
          Evidence.tier(source) == :primary,
          value = Map.get(r, attribute),
          s <- derived,
          other <- Change.values(c, s, attribute),
          disagree?(c, s, attribute, value, other),
          do: {attribute, {source, value}, {s, other}}

    own ++ overridden(c, r)
  end

  # legislation.gov.uk's value taken over the law's (`Evidence` overrides,
  # Waste, Water and Climate: Evidence): the law's differing claim is still
  # reported, primary first
  defp overridden(c, r) do
    for {attribute, source} <- Enum.sort(r.sources),
        source in @legislation_gov_uk,
        value = Map.get(r, attribute),
        primary <- [:law_text, :commencement],
        own <- Change.values(c, primary, attribute),
        disagree?(c, source, attribute, own, value),
        uniq: true,
        do: {attribute, {primary, own}, {source, value}}
  end

  defp disagree?(c, s, attribute, value, other),
    do:
      other != value and {s, attribute, value, other} not in @agree and
        not placed_above?(c, attribute, value, other) and
        like_for_like?(c, s, attribute, value, other)

  # like for like (CV-S08 round 1): the feed's level speaks only for the
  # provision it placed the event on (its "words" on s.11(4)(b) is no claim
  # on the new s.11(4)(i)); its "in part" is the law's words omitted; its
  # first stage ("for specified purposes") is not the date the law brings
  # the change fully into force — the feed's own completing date is
  @doc """
  True when legislation.gov.uk's `other` (from source `s`) is a claim on
  the same thing as the law's `value` (like for like, CV-S08 round 1):
  what `Evidence` overrides on, and what is reported as a conflict.
  """
  @spec like_for_like?(Change.t(), atom(), atom(), term(), term()) :: boolean()
  def like_for_like?(c, s, attribute, value, other), do: like?(c, s, attribute, value, other)

  defp like?(c, :feed, :level, :words, :provision),
    do: Evidence.placed_here?(c) and Change.value(c, :feed, :operation) != :repealed_in_part

  defp like?(c, :feed, :level, _value, _other), do: Evidence.placed_here?(c)

  # legacy markup (d29p…, M_F_…) wraps text under a note whatever the
  # change (round 4: an Addition round a provision repealed but still
  # shown, HSWA s.84(5)): its operation fills a gap, never contradicts
  defp like?(c, :markup, :operation, _value, other),
    do:
      Enum.any?(
        c.claims,
        &(&1.source == :markup and &1.attribute == :operation and &1.value == other and
            not legacy?(&1.ref))
      )

  # the law's "words repealed", or its repeal confined to a territory, is
  # the feed's "repealed in part" (WRA 1991 s.17(4); Coronavirus Act 2020
  # s.78 by its s.89(1), E+W+S: Waste, Water and Climate: Evidence, golden)
  defp like?(c, _s, :operation, :repealed, :repealed_in_part),
    do:
      Change.value(c, :law_text, :level) != :words and
        Change.value(c, :law_text, :territory) == nil

  # (an earlier stage the feed marks partial — its completion a record of
  # its own, HSWA s.47(7) — is no claim on the full date either)
  defp like?(c, :feed, :date, value, other),
    do:
      value not in Change.values(c, :feed, :date_full) and
        not (Change.value(c, :feed, :partial) == true and is_struct(value, Date) and
               is_struct(other, Date) and Date.compare(other, value) == :lt)

  # nor is its commencing law: the earlier stage's, not the full date's (WIA
  # 1991 s.33A by 2014 c.21; Waste, Water and Climate: Evidence, Decision 5)
  defp like?(c, :feed, :commenced_by, _value, _other), do: not earlier_stage?(c)

  defp like?(_c, _s, _attribute, _value, _other), do: true

  defp earlier_stage?(%Change{resolved: %{date: %Date{} = date}} = c) do
    feed = Change.value(c, :feed, :date)

    Change.value(c, :feed, :partial) == true and is_struct(feed, Date) and
      Date.compare(feed, date) == :lt
  end

  defp earlier_stage?(_c), do: false

  defp legacy?(ref) when is_binary(ref), do: ref =~ ~r/^(?:d\d+p\d+|M_F_|V_NI_)/
  defp legacy?(_ref), do: false

  # the law's text named a provision above where the change sits: its
  # words there are a whole provision here
  defp placed_above?(c, :level, :words, :provision) do
    case Change.value(c, :law_text, :placed) do
      nil -> false
      placed -> placed in tl(LatRef.ancestors(c.target))
    end
  end

  defp placed_above?(_c, _attribute, _value, _other), do: false

  @doc """
  Every conflict in a law's changes, as maps with `kind`, `target`, `key`,
  `by` and the kind's detail.
  """
  @spec report([Change.t()], %{String.t() => [String.t()]} | nil) :: [map()]
  def report(changes, pointers \\ nil) do
    primary = Enum.filter(changes, &(tiers(&1) == [:primary] and text?(&1)))
    derived = Enum.filter(changes, &(tiers(&1) == [:derived] and text?(&1)))

    # the amending provisions whose text was read: the read pass's own
    # record (`pointers`: law → refs read, `Amendment.Index`), else each
    # rule's key, "law:element id" ("UK_ukpga_2015_7:section-29" → s.29)
    read =
      if pointers,
        do: Map.new(pointers, fn {l, rs} -> {l, MapSet.new(rs)} end),
        else: rule_refs(changes)

    twins = Map.new(primary, fn p -> {p.key <> "|" <> p.target, twins(p, derived)} end)
    twinned = twins |> Map.values() |> List.flatten() |> MapSet.new(&(&1.key <> "|" <> &1.target))

    value =
      for c <- changes,
          {attribute, {ps, pv}, {ds, dv}} <- c.resolved.conflicts,
          do: %{
            kind: :value,
            target: c.target,
            key: c.key,
            by: c.resolved.by,
            attribute: attribute,
            primary: {ps, pv},
            derived: {ds, dv}
          }

    unjoined =
      for p <- primary,
          ds = twins[p.key <> "|" <> p.target],
          ds != [],
          do: %{
            kind: :unjoined,
            target: p.target,
            key: p.key,
            by: p.resolved.by,
            operation: p.resolved.operation,
            twins: Enum.map(ds, &{&1.key, &1.target, &1.resolved.operation})
          }

    alone = Enum.reject(derived, &MapSet.member?(twinned, &1.key <> "|" <> &1.target))
    {was_read, unread} = Enum.split_with(alone, &read?(&1, read))

    uncovered =
      for(
        p <- primary,
        twins[p.key <> "|" <> p.target] == [],
        do: uncovered(p, :derived)
      ) ++ Enum.map(was_read, &uncovered(&1, :primary))

    unread =
      for d <- unread,
          Map.has_key?(read, d.resolved.by),
          do: %{
            kind: :unread,
            target: d.target,
            key: d.key,
            by: d.resolved.by,
            operation: d.resolved.operation,
            affecting: Change.value(d, :feed, :affecting) || Change.value(d, :markup, :affecting)
          }

    value ++ unjoined ++ uncovered ++ unread
  end

  defp rule_refs(changes) do
    for c <- changes,
        Change.values(c, :law_text, :by) != [],
        [law, id] <- [
          String.split(
            SertantaiLegal.Scraper.ChangeVocabulary.Readers.AmendingLaw.provision_key(c.key),
            ":",
            parts: 2
          )
        ],
        ref = ClmlRef.ref(id),
        ref != nil,
        reduce: %{} do
      acc -> Map.update(acc, law, MapSet.new([ref]), &MapSet.put(&1, ref))
    end
  end

  # one of the amending provisions the feed names was read (it, or a
  # provision containing it)
  defp read?(d, read) do
    refs = Map.get(read, d.resolved.by, MapSet.new())

    # the provisions the feed names, else those its note names (a pointer)
    named = Change.value(d, :feed, :affecting) || Change.value(d, :markup, :affecting) || []

    Enum.any?(named, fn a ->
      Enum.any?(containing(a), &MapSet.member?(refs, &1))
    end)
  end

  # "s.29(4)(a)" → ["s.29(4)(a)", "s.29(4)", "s.29"]; "sch.2.para.3" →
  # ["sch.2.para.3", "sch.2"]
  defp containing(ref) do
    bare = String.replace(ref, ~r/\(.*$/, "")

    brackets =
      Regex.scan(~r/\([^)]+\)/, ref)
      |> List.flatten()
      |> Enum.scan("", &(&2 <> &1))
      |> Enum.map(&(bare <> &1))

    parts = String.split(bare, ".")

    dotted =
      for n <- 2..length(parts)//2,
          n <= length(parts),
          do: parts |> Enum.take(n) |> Enum.join(".")

    Enum.uniq(Enum.reverse(brackets) ++ Enum.reverse(dotted))
  end

  defp uncovered(c, missing),
    do: %{
      kind: :uncovered,
      target: c.target,
      key: c.key,
      by: c.resolved.by,
      operation: c.resolved.operation,
      missing: missing
    }

  # derived-only changes by the same law on the provision, or one above or below it
  defp twins(p, derived) do
    for d <- derived,
        d.resolved.by == p.resolved.by,
        near?(d.target, p.target),
        do: d
  end

  defp near?(a, b), do: a == b or a in LatRef.ancestors(b) or b in LatRef.ancestors(a)

  defp text?(c), do: c.resolved.operation in @text

  # who states the change: the sources claiming the change itself (its
  # operation) — not those filling a gap in it (the amending law's extent
  # or date, added to a record legislation.gov.uk alone states)
  defp tiers(c) do
    c.claims
    |> Enum.filter(&(&1.attribute == :operation))
    |> Enum.map(&Evidence.tier(&1.source))
    |> Enum.uniq()
  end

  @doc """
  A report's conflicts counted by kind: a value conflict by its attribute
  (with `detail: true`, also by the primary and derived sources), an
  uncovered change by what it misses. Most first; with `detail: true`,
  sorted by key.
  """
  @spec counts([map()], keyword()) :: [{term(), pos_integer()}]
  def counts(report, opts \\ []) do
    detail? = Keyword.get(opts, :detail, false)

    counted =
      Enum.frequencies_by(report, fn
        %{kind: :value, attribute: a, primary: {ps, _}, derived: {ds, _}} when detail? ->
          {:value, a, ps, ds}

        %{kind: :value, attribute: a} ->
          {:value, a}

        %{kind: :uncovered, missing: m} ->
          {:uncovered, m}

        %{kind: k} ->
          k
      end)

    if detail?, do: Enum.sort(counted), else: Enum.sort_by(counted, &(-elem(&1, 1)))
  end
end
