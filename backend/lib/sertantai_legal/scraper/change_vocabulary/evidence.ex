defmodule SertantaiLegal.Scraper.ChangeVocabulary.Evidence do
  @moduledoc """
  The evidence table (change vocabulary, CV-01 design): for each attribute
  of a change, which source's claim wins. One table replaces the pairwise
  reconciling rules (`EffectTerritory.claim`'s step order, rule 3's gate, J2).

  `table/0` is the table as data: per attribute, the sources in order, each
  `{source, claim attribute}` or `{source, claim attribute, condition}`. A
  condition is a named test (`condition?/3`) on the claim's value, the
  provision and the change's own claims — stated in the table, never hidden
  in code. The first source in order with a claim that passes wins.
  `resolve/2` writes a `Resolved` struct, with the winning source of each
  attribute and its tier.

  **Authority (Jason 2026-10-21):** "The actual legal text is primary.
  These other sources are derived and secondary." Every attribute's order
  starts with the primary sources (`:law_text` — the amending law's
  instruction, extent and application; `:commencement` — its commencement
  provisions and orders), then legislation.gov.uk's markup, then its
  changes feed. Derived sources fill only what the primary text doesn't
  say. A primary claim and a derived claim that disagree are both kept as a
  conflict (`Resolved.conflicts`) — reported, never reconciled. Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.{Change, Conflicts}
  alias SertantaiLegal.Scraper.Territory

  defmodule Resolved do
    @moduledoc "A change's chosen attributes, and the source each came from."
    @enforce_keys [
      :operation,
      :level,
      :territory,
      :date,
      :by,
      :retained,
      :partial,
      :saved,
      :sources
    ]
    defstruct [
      :operation,
      :level,
      :territory,
      :date,
      :by,
      :retained,
      :partial,
      :saved,
      :sources,
      commenced_by: nil,
      stages: nil,
      tiers: %{},
      conflicts: []
    ]

    @type t :: %__MODULE__{
            operation: atom() | nil,
            level: :provision | :words,
            territory: String.t() | nil,
            date: Date.t() | nil,
            by: String.t() | nil,
            commenced_by: String.t() | nil,
            stages: [map()] | nil,
            retained: boolean(),
            partial: boolean(),
            saved: boolean(),
            sources: %{atom() => atom() | nil},
            tiers: %{atom() => :primary | :derived | nil},
            conflicts: [{atom(), term(), term()}]
          }
  end

  # the tier of each source
  @tiers %{
    law_text: :primary,
    commencement: :primary,
    markup: :derived,
    feed: :derived,
    law: :derived,
    # a parent commenced through its parts (`ChangeVocabulary`)
    parts: :derived
  }

  @table [
    # the primary text first; then the feed above the markup (Jason
    # 2026-10-29, CV-S08 round 1: the markup's Addition is how
    # legislation.gov.uk marks a substitution's new words — the feed's
    # "substituted" was right 12 of 12; its "in part" outranks a
    # whole-provision Repeal, Jason 2026-10-11)
    operation: [
      {:law_text, :operation},
      {:commencement, :operation},
      {:feed, :operation},
      {:markup, :operation}
    ],
    # the feed's level speaks only for the provision it names; the
    # markup's covering all of a provision's words, its number outside, is
    # below the feed (CV-S08 round 3: whole both ways)
    level: [
      {:law_text, :level},
      {:commencement, :level},
      {:markup, :level},
      {:feed, :level, :placed_here},
      {:markup, :level_covering}
    ],
    retained: [{:markup, :retained}],
    # where the change applies: the feed's application, the markup's Extent,
    # an effect extent narrower than the provision, then the affecting law's
    # territory — only for a removal whose text is retained (V1-04: an
    # insertion by a devolved law can apply across the border)
    territory: [
      {:law_text, :territory},
      {:feed, :territory},
      {:markup, :territory},
      {:feed, :effect_extent, :narrower_than_provision},
      {:law, :territory, :retained_removal_narrower},
      # an insertion by a devolved legislature's Act: its competence
      {:law, :competence, :insertion}
    ],
    # the feed's date, never on its law's own made day where the stage is
    # "in accordance with" that law's clause: a placeholder (Decision 4,
    # Environmental Protection: Evidence; `Readers.AffectingMade`)
    date: [
      {:commencement, :date},
      {:law_text, :date},
      {:feed, :date_first, :not_made_day},
      {:feed, :date, :not_made_day},
      # an amending provision commenced territory by territory, never in
      # full: its first stage, only where nothing else dates the change
      # (Environmental Protection: Switch-over, Decision 3, B)
      {:commencement, :date_staged}
    ],
    # a commencement stage that doesn't complete the provision — the
    # date's own source's (`with_date/2`)
    partial: [{:commencement, :partial}, {:feed, :partial}, {:commencement, :partial_staged}],
    # a removal with savings (D3: repealed_saved)
    saved: [{:law_text, :savings, :non_empty}, {:feed, :savings, :non_empty}],
    # the law making the change; the law bringing it into force is apart
    # (a commencing order is not the law that made the change)
    by: [{:law_text, :by}, {:feed, :by}, {:markup, :cited}],
    # the order the law's text or a read order names, else the one the
    # feed's stage names (CommencingURI: SI 2006/378 for HSWA s.51A(2)(b),
    # CV-S09 round 2) — derived
    commenced_by: [{:commencement, :commenced_by}, {:feed, :commenced_by}]
  ]

  # legislation.gov.uk first where it differs from the law's text (Waste,
  # Water and Climate: Evidence, Decisions 1 and 3, Jason 2026-11-29; RULES
  # `amending-legislation-gov-uk-first-where-it-speaks`,
  # `feed-differences-are-patterns-by-feed-coverage`): the feed's value,
  # never the markup's (its one Substitution wraps a substitution's new
  # numbers); its operation and level only where it places the effect on the
  # change's own provision, never on a row Merge lent the event to
  @overrides %{
    operation: [{:feed, :operation, :placed_here}],
    level: [{:feed, :level, :placed_here}],
    date: [{:feed, :date_first, :not_made_day}, {:feed, :date, :not_made_day}]
  }

  # what bounds where a change applies: the feed's effect extent, else the
  # amending provision's extent (its Act's extent clause; Decision 2, RULES
  # `extent-feed-first-where-it-speaks`; `bound/3`)
  @bound [{:feed, :effect_extent}, {:law_text, :extent}]

  @doc "The tier of a claim source: `:primary` (the legal text) or `:derived`."
  @spec tier(atom()) :: :primary | :derived | nil
  def tier(source), do: Map.get(@tiers, source)

  @doc "Each source's tier."
  @spec tiers() :: %{atom() => :primary | :derived}
  def tiers, do: @tiers

  @doc "The evidence table: attribute → sources in order (with named conditions)."
  @spec table() :: keyword()
  def table, do: @table

  @typedoc """
  What `resolve/4` decides by: the table, the bound's sources in order, and
  `overrides`: per attribute, legislation.gov.uk's entries that override
  the law's text where they give another value (RULES
  `amending-legislation-gov-uk-first-where-it-speaks`); where they agree
  the law's text stays the winner, and its tier.
  """
  @type rules :: %{
          table: keyword(),
          bound: [{atom(), atom()}],
          overrides: %{atom() => [tuple()]},
          errors: MapSet.t()
        }

  @doc """
  The rules the build resolves by: the table, the bound's sources, the
  overrides, and the law's proven legislation.gov.uk `errors` (`{target,
  attribute}`: there the law's value stands; `LegislationGovUkErrors`).
  """
  @spec rules(MapSet.t()) :: rules()
  def rules(errors \\ MapSet.new()),
    do: %{table: @table, bound: @bound, overrides: @overrides, errors: errors}

  @doc """
  The change with each attribute chosen; `extent` is the provision's
  extent, `facts` the provision's markup facts (`shows_text`), `rules` the
  table and the bound (`rules/0`; a candidate in `EvidencePreview`).
  """
  @spec resolve(Change.t(), String.t() | nil, map(), rules()) :: Change.t()
  def resolve(%Change{} = c, extent, facts \\ %{}, rules \\ rules()) do
    chosen =
      rules.table
      |> Map.new(fn {attribute, order} -> {attribute, first(c, order, extent, facts)} end)
      |> override(c, rules, extent, facts)
      |> bound(first(c, bound_entries(c, rules), extent, facts), extent)
      |> partial_with_date()

    value = &elem(chosen[&1], 0)

    resolved =
      %Resolved{
        operation: value.(:operation),
        # no table source: the feed's own level before a default (CV-S09
        # round 1: a feed "word deleted" placed on the paragraph above had
        # read as the whole of SI 1992/3004 reg.5(3)(a) repealed)
        level: value.(:level) || Change.value(c, :feed, :level) || :provision,
        territory: value.(:territory),
        date: value.(:date),
        by: value.(:by),
        commenced_by: value.(:commenced_by),
        retained: value.(:retained) == true,
        partial: value.(:partial) == true,
        saved: value.(:saved) not in [nil, []],
        sources: Map.new(chosen, fn {attribute, {_v, source}} -> {attribute, source} end)
      }

    derive(%Change{c | resolved: resolved})
  end

  @doc """
  A resolved change's tiers, stages and conflicts, from its sources and
  claims — never stored (CV-04): a change read back from
  `provision_changes` gets them here.
  """
  @spec derive(Change.t()) :: Change.t()
  def derive(%Change{resolved: %Resolved{} = r} = c) do
    tiers = Map.new(r.sources, fn {attribute, source} -> {attribute, tier(source)} end)
    c = %Change{c | resolved: %Resolved{r | tiers: tiers, stages: stages(c, r.sources)}}
    %Change{c | resolved: %Resolved{c.resolved | conflicts: Conflicts.values(c)}}
  end

  # the stages are the date's: the law's commencement dating the change,
  # its own stages, never legislation.gov.uk's beside it; the feed dating
  # it, the feed's (`text-change-carries-its-stages`); a date from any other
  # source, or none, has no stages (Fire and OH&S: Evidence, Decision 2 a)
  defp stages(c, %{date: source}) when source in [:commencement, :feed],
    do: Change.value(c, source, :stages)

  defp stages(_c, _sources), do: nil

  # The amending provision's extent (primary: its Act's extent clause) bounds
  # where the change applies: extent is not application (an E+W provision
  # may apply in W only), so a stated territory is cut to it; with none
  # stated, the extent is the territory when narrower than the provision
  defp bound(chosen, {ext, by}, provision_extent) do
    case {ext, chosen.territory} do
      {nil, _} ->
        chosen

      {ext, {nil, _}} ->
        if Territory.covers?(ext, provision_extent),
          do: chosen,
          else: %{chosen | territory: {ext, by}}

      {ext, {t, source}} ->
        case Territory.subtract(t, Territory.subtract(t, ext) || "") do
          # disjoint: kept as stated; the conflict is reported
          nil -> chosen
          ^t -> %{chosen | territory: {t, source}}
          cut -> %{chosen | territory: {cut, by}}
        end
    end
  end

  # legislation.gov.uk's value over the law's text where it gives another;
  # where they agree, or it gives none, the table's winner stays
  # only where it says another thing like for like (`Conflicts.like_for_like?/5`:
  # the law's "words repealed" is the feed's "repealed in part", WRA 1991
  # s.17(4) by 1994 c.39 Sch.14; the feed's earlier partial stage is no other
  # date, HSWA s.47(4)); never on a proven legislation.gov.uk error
  defp override(chosen, c, rules, extent, facts) do
    rules.overrides
    |> Enum.reject(fn {attribute, _} -> MapSet.member?(rules.errors, {c.target, attribute}) end)
    |> Enum.reduce(chosen, fn {attribute, entries}, acc ->
      with {v, source} <- acc[attribute],
           :primary <- tier(source),
           {other, by} when other not in [nil, v] <- first(c, entries, extent, facts),
           true <- Conflicts.like_for_like?(c, by, attribute, v, other) do
        %{acc | attribute => {other, by}}
      else
        _ -> acc
      end
    end)
    |> with_date(chosen, c)
  end

  # the feed's date taken over the law's: its partial flag and commencing law
  # with it, as its stages (Decision 3)
  defp with_date(%{date: {_, :feed}} = now, %{date: {_, was}}, c) when was != :feed,
    do: %{now | partial: from_feed(c, :partial), commenced_by: from_feed(c, :commenced_by)}

  defp with_date(now, _was, _c), do: now

  defp from_feed(c, attribute) do
    case Change.value(c, :feed, attribute) do
      nil -> {nil, nil}
      v -> {v, :feed}
    end
  end

  # a proven feed error on the extent: the law's bound
  defp bound_entries(c, %{bound: bound, errors: errors}) do
    if MapSet.member?(errors, {c.target, :extent}),
      do: Enum.reject(bound, &(elem(&1, 0) == :feed)),
      else: bound
  end

  # partial is the date's: a date from the law (its commencement, its own
  # text) with no partial claim of its own is the date the change is in
  # force, never the feed's earlier stage ("for specified purposes",
  # CV-S08 round 1: HSWA s.47(4), 2013-10-01 with the feed's partial)
  defp partial_with_date(%{date: {_, date_source}, partial: {_, partial_source}} = chosen)
       when date_source != nil and partial_source != nil and date_source != partial_source,
       do: %{chosen | partial: {nil, nil}}

  defp partial_with_date(chosen), do: chosen

  defp first(change, order, extent, facts) do
    Enum.find_value(order, {nil, nil}, fn entry ->
      {source, attribute, condition} =
        case entry do
          {s, a} -> {s, a, nil}
          {s, a, cond} -> {s, a, cond}
        end

      case Change.value(change, source, attribute) do
        nil ->
          nil

        v ->
          if condition == nil or
               condition?(condition, v, Map.merge(facts, %{change: change, extent: extent})),
             do: {v, source}
      end
    end)
  end

  @doc """
  The table's named conditions:
  - `:placed_here` — the feed placed the event on the change's own
    provision (`placed_here?/1`)
  - `:non_empty` — the list claim has an item
  - `:insertion` — the change inserts text
  - `:narrower_than_provision` — the territory doesn't cover the provision's extent
  - `:not_made_day` — not the affecting law's made day claimed for a
    stage "in accordance with" its clause (`{:law, :made, date}`)
  - `:retained_removal_narrower` — the change removes text that is
    retained (the markup's RetainText; with no Repeal markup, the provision
    still showing its words: `shows_text`), and the territory is narrower
    than the provision's extent
  """
  @spec condition?(atom(), term(), %{change: Change.t(), extent: String.t() | nil}) :: boolean()
  def condition?(:non_empty, list, _context), do: list != []
  def condition?(:placed_here, _level, %{change: c}), do: placed_here?(c)

  def condition?(:insertion, _territory, %{change: c}),
    do:
      (Change.value(c, :law_text, :operation) || Change.value(c, :markup, :operation) ||
         Change.value(c, :feed, :operation)) == :inserted

  def condition?(:not_made_day, date, %{change: c}), do: date != Change.value(c, :law, :made)

  def condition?(:narrower_than_provision, territory, %{extent: extent}),
    do: not Territory.covers?(territory, extent)

  def condition?(:retained_removal_narrower, territory, %{change: c, extent: extent} = context) do
    operation = Change.value(c, :markup, :operation) || Change.value(c, :feed, :operation)

    retained =
      case Change.value(c, :markup, :retained) do
        # no Repeal markup: the provision still showing its words (V1-04)
        nil -> Map.get(context, :shows_text, false)
        r -> r
      end

    operation == :repealed and retained == true and not Territory.covers?(territory, extent)
  end

  @doc """
  True when the feed placed the change's event on its own provision: a
  feed record joined to a change on another provision (the law's text
  below it, the markup's beside it) carries where the feed placed it
  (`{:feed, :placed, target}`), and its level speaks for that provision.
  """
  @spec placed_here?(Change.t()) :: boolean()
  def placed_here?(%Change{} = c) do
    case Change.values(c, :feed, :placed) do
      [] -> true
      placed -> c.target in placed
    end
  end
end
