defmodule SertantaiLegal.Scraper.ChangeVocabulary.Label do
  @moduledoc """
  A provision's label periods folded from its resolved changes (change
  vocabulary). The changes that reach a provision: those on it, and
  provision-level changes on its ancestors — never a change on a child
  (C9). Thin orchestrator:

  - `Label.Start` — when the provision begins (its law's start, or a later
    insertion of it) and what it is then;
  - `Label.Day` — each later day's changes in date order (commencement,
    repeal, removal in part, text change, application), and a territorial
    version's split (C3);
  - `Label.Facts` — territory, the laws a field credits, tiers.

  Each period: `status`, `territory` ("nowhere": C2), `in_force_from` (when
  the current text took effect, D1), `changed_by` (the laws that made it,
  C5), `commenced_by` (the law that brought it into force apart from them —
  a commencing order; Jason 2026-10-30), and each field's tier (`:primary`
  the legal text, `:derived` legislation.gov.uk; Jason 2026-10-21). A day
  that changes no field opens no period.

  Pure.
  """

  alias SertantaiLegal.Scraper.ChangeVocabulary.Change

  alias SertantaiLegal.Scraper.ChangeVocabulary.Label.{
    Day,
    EarlyPart,
    Existence,
    Facts,
    Made,
    Stages,
    Start,
    Undated,
    Version,
    WholeLaw
  }

  alias SertantaiLegal.Scraper.LatRef

  @type period :: %{
          valid_from: Date.t(),
          valid_to: Date.t() | nil,
          status: atom(),
          in_force_from: Date.t() | nil,
          changed_by: [String.t()],
          commenced_by: [String.t()],
          territory: String.t() | nil,
          tiers: %{atom() => :primary | :derived | nil}
        }

  @type provision :: %{
          required(:extent) => String.t() | nil,
          required(:start) => Date.t(),
          optional(:law) => String.t(),
          optional(:prospective) => boolean(),
          optional(:valid) => Date.t() | nil,
          optional(:start_dated) => boolean(),
          optional(:start_tier) => :primary | :derived,
          optional(:version) => String.t(),
          optional(:version_start) => Date.t() | nil,
          optional(:shows_text) => boolean(),
          optional(:start_from_law) => boolean(),
          optional(:containers) => [String.t()],
          optional(:own_only) => boolean(),
          optional(:windsor) => boolean(),
          optional(:made) => Date.t() | nil
        }

  @private [:_text_by, :_text_from, :_full_in]

  @doc "The periods of provision `id` from resolved changes."
  @spec fold(String.t(), provision(), [Change.t()]) :: [period()]
  def fold(id, provision, changes) do
    # a Part or Chapter row is never its own container: its heading's own
    # changes stay on it (CV-06 round 1, R5: CLP Title V, REACH Title XIII)
    containers = own_containers(id, Map.get(provision, :containers, []))

    # a change brought in by stages: at its first, each later stage a
    # commencement (`Label.Stages`)
    # partly in force from a part's earlier commencement (`Label.EarlyPart`)
    changes =
      changes
      |> Stages.unfold()
      |> EarlyPart.add(base_id(id))
      |> within(containers)
      |> Undated.date_late_repeals(provision)

    # a law commenced by an order, no start held: from its making (S4)
    base = base_id(id)
    provision = Made.by_order(provision, Enum.filter(changes, reacher(base)))
    version = Map.get(provision, :version)
    version_start = Map.get(provision, :version_start)

    # a territorial version takes only the changes that can apply to it:
    # its own territory's from the split, the union's in the history it
    # shares before it (C3; Jason 2026-10-30, CV-S09 round 7: SI 2015/1682's
    # E+W+S words in SI 2008/1597 reg.21(2)(a), 2015, are in the NI text)
    reaching =
      changes
      |> Enum.filter(reacher(id))
      |> Enum.filter(&(&1.resolved.date != nil))
      |> Enum.filter(&(version == nil or for_version?(&1, provision, version)))

    # its own law's clause may commence it before the law's general start
    provision = Start.early_own(provision, reaching)
    start = provision.start

    # on the split the version's own text: its fields as the changes its own
    # territory or its own text carries made them, never the shared
    # history's other texts (CV-S09 round 8: HSWA s.23(4)[NI], its NI text
    # HSWA's own, had kept the E+W and S words changes of 2006)
    own_text = own_text_at_split(id, provision, changes, version, version_start)

    # it begins when it exists: its law's start, or a later insertion
    # a quote's insertion of a provision a source shows was there is a
    # substitution of its text; a whole substitution above it begins it
    # unless a source shows it was there before (Jason 2026-10-31, R1)
    valid = Map.get(provision, :valid, :unknown)
    reaching = Existence.reread(id, reaching, changes, valid)
    {born, reaching} = Existence.begin(id, Start.start(start, reaching), reaching, changes, valid)

    # a commencement before it existed never reaches it (its law's own
    # record for a provision inserted later: CROW s.1A(a), CV-S09 round 2);
    # of the rest, the most specific governs
    # made by another law's undated insertion, it was never in its own
    # law's text: that law's commencements never reach it
    self = Map.get(provision, :law)
    {born, provision, own_law?} = born_of(id, born, start, reaching, changes, provision)

    reaching =
      reaching
      |> Enum.reject(&unreached_commencement?(&1, born, own_law?, self))
      |> nearest_commencements()

    provision =
      if born == start,
        do: provision,
        else: %{provision | start: born} |> Map.put(:start_dated, true)

    later? = &(Date.compare(&1, born) == :gt)

    ctx = %{
      id: base_id(id),
      self: Map.get(provision, :law),
      extent: provision.extent,
      shows_text: Map.get(provision, :shows_text, false),
      windsor: Map.get(provision, :windsor, false),
      # nil: the body held is the made text (no dct:valid); :unknown: not given
      valid: Map.get(provision, :valid, :unknown),
      # the days a whole removal reaches it
      removal_dates:
        for(
          c <- reaching,
          c.resolved.operation in [:repealed, :repealed_in_part] and
            c.resolved.level == :provision,
          do: c.resolved.date
        )
    }

    # the day the versions split is a day of its own (C3)
    split_day = if version_start && later?.(version_start), do: [{version_start, []}], else: []

    days =
      (Enum.reject(reaching, &(&1.resolved.operation == :applied)) ++
         Start.applied_later(id, born, changes))
      |> Enum.filter(&later?.(&1.resolved.date))
      |> Enum.group_by(& &1.resolved.date)
      |> Map.to_list()
      |> Kernel.++(split_day)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
      |> Enum.map(fn {date, days} -> {date, List.flatten(days)} end)
      |> Enum.sort_by(&elem(&1, 0), Date)

    first = Start.period(id, provision, changes, reaching)

    days
    |> Enum.reduce([first], fn {date, day}, [current | rest] ->
      next =
        current
        |> Version.enter(date, version, version_start)
        |> Day.apply(date, day, ctx)
        |> Version.split(date, day, version, version_start)
        |> own_text_on(date, version_start, own_text)

      # a day that changes no label field opens no period
      if visible(next) == visible(current),
        do: [Map.merge(current, Map.take(next, @private)) | rest],
        else: [%{next | valid_from: date}, %{current | valid_to: date} | rest]
    end)
    |> Enum.reverse()
    |> Enum.map(&Map.drop(&1, @private))
    # made, not yet in force (LR-39): only from the law's own start
    |> Made.from(%{provision | start: start}, born, reaching, changes)
  end

  defp unreached_commencement?(c, born, own_law?, self),
    do:
      c.resolved.operation == :commenced and
        (Date.compare(c.resolved.date, born) == :lt or
           (own_law? and String.starts_with?(c.key, self <> ":commencement:")))

  # never before the law that made it existed: an undated insertion by a
  # later law begins at that law's first dated record of it, else its
  # making (Environmental Protection: Label fold, Decision 1); a version,
  # at its sibling's insertion (Decision 4). `own_law?`: made by another
  # law's undated insertion, so its own law's commencements never reach it
  defp born_of(id, born, start, reaching, changes, provision) do
    self = Map.get(provision, :law)
    inserted = if is_binary(self), do: Start.undated_insertion(id, changes, self)
    own_law? = born == start and inserted != nil

    born =
      if own_law?, do: Start.inserter_born(born, inserted, id, changes, provision), else: born

    {born, provision} = Start.sibling_born(id, born, reaching, changes, provision)
    {born, provision, own_law?}
  end

  @doc """
  A row's containers, nearest first, from its `legal_articles` Part and
  Chapter: "15A", nil → ["pt.15A"]; "I", "1" → ["pt.I.ch.1", "pt.I"].
  """
  @spec containers(String.t() | nil, String.t() | nil) :: [String.t()]
  def containers(nil, _chapter), do: []
  def containers(part, nil), do: ["pt.#{part}"]
  def containers(part, chapter), do: ["pt.#{part}.ch.#{chapter}", "pt.#{part}"]

  @doc """
  The changes reaching row `id` as the fold reads them: on the row or a
  provision holding it (`reaches?/2`), or whole on a Part or Chapter
  holding it (`containers`, nearest first, as `containers/2` gives), each
  as stored. The shadow's evidence (Switch-over, 2026-11-17:
  `shadow-cause-misses-container`, SSI 1999/1 reg.47(8)(a) repealed with
  Part II).
  """
  @spec reaching([Change.t()], String.t(), [String.t()]) :: [Change.t()]
  def reaching(changes, id, containers) do
    base = base_id(id)
    reaches = reacher(base)

    changes
    |> Enum.zip(within(changes, own_containers(id, containers)))
    |> Enum.filter(fn {_c, read} -> reaches.(read) end)
    |> Enum.map(&elem(&1, 0))
  end

  # a Part or Chapter row is never its own container
  defp own_containers(id, containers),
    do: Enum.reject(containers, &(part_arabic(&1) == part_arabic(base_id(id))))

  # a whole change on a Part or Chapter holding the row reaches it as one
  # on the whole law would — as stated, never as nearer than its own
  # (CV-S09 round 5: REACH Art 139B, in Title XVA inserted by SI 2019/758;
  # `LatRef.ancestors` holds bracket levels only)
  defp within(changes, []), do: changes

  defp within(changes, containers) do
    held = Enum.map(containers, &part_arabic/1)
    Enum.map(changes, &if(part_arabic(&1.target) in held, do: %{&1 | target: "*"}, else: &1))
  end

  @doc """
  True when `target` is one of `containers` (`containers/2`), a Part
  written either way ("pt.III.ch.2A" holds what "pt.3.ch.2A" names, never
  "pt.IV.ch.2A").
  """
  @spec holds?([String.t()], String.t()) :: boolean()
  def holds?(containers, target),
    do: part_arabic(target) in Enum.map(containers, &part_arabic/1)

  # a Part written either way: "pt.I" is "pt.1" (both in the changes)
  @numerals ~w(I II III IV V VI VII VIII IX X XI XII XIII XIV XV XVI XVII XVIII XIX XX)

  # only a ref beginning "pt." can be a Part numeral: the rest as written,
  # with no regex (the fold asks it of every change on every row)
  defp part_arabic("pt." <> _ = ref) do
    Regex.replace(~r/^pt\.([IVX]+)(?=$|[.A-Z])/, ref, fn whole, numeral ->
      case Enum.find_index(@numerals, &(&1 == numeral)) do
        nil -> whole
        i -> "pt.#{i + 1}"
      end
    end)
  end

  defp part_arabic(ref), do: ref

  # a change counts for a version where its territory overlaps the
  # version's own — the union's before the split (Jason, round 7) — or the
  # version's own text carries it (its markup there: SI 2008/1597
  # reg.21(2)(a)[NI], SI 2015/1682's E+W+S words in the NI text)
  defp for_version?(c, provision, version) do
    in_versions = List.flatten(Change.values(c, :markup, :in_versions))

    cond do
      version in in_versions ->
        true

      # the version's own text: a change no territory places, its markup
      # in other versions only, is not in it (CV-S09 round 9: HSWA
      # s.51A(2)(c)[S], 2011 c.13's words only in the E+W text)
      Map.get(provision, :own_only) ->
        in_versions == [] and Facts.overlaps?(c.resolved.territory, version)

      true ->
        Facts.overlaps?(c.resolved.territory, then_territory(c, provision, version))
    end
  end

  defp own_text_at_split(id, provision, changes, version, %Date{} = split)
       when is_binary(version) do
    if Map.get(provision, :own_only),
      do: nil,
      else:
        id
        |> fold(Map.put(provision, :own_only, true), changes)
        |> Enum.find(fn p ->
          Date.compare(p.valid_from, split) != :gt and
            (p.valid_to == nil or Date.compare(p.valid_to, split) == :gt)
        end)
  end

  defp own_text_at_split(_id, _provision, _changes, _version, _split), do: nil

  @text_fields [:in_force_from, :changed_by, :commenced_by]

  defp own_text_on(period, date, %Date{} = split, %{status: :in_force} = own) do
    if Date.compare(date, split) == :eq and period.status == :in_force do
      %{
        Map.merge(period, Map.take(own, @text_fields))
        | tiers: Map.merge(period.tiers, Map.take(own.tiers, @text_fields)),
          _text_by: own.changed_by
      }
    else
      period
    end
  end

  defp own_text_on(period, _date, _split, _own), do: period

  # the territory the row had on the change's day: the versions' union
  # before they split, the version's own from then
  defp then_territory(%Change{resolved: %{date: date}}, provision, version) do
    case Map.get(provision, :version_start) do
      %Date{} = split ->
        if Date.compare(date, split) == :lt, do: provision.extent || version, else: version

      _ ->
        version
    end
  end

  defp visible(period), do: Map.drop(period, [:tiers | @private])

  defp base_id(id), do: String.replace(id, ~r/\[[^\]]+\]$/, "")

  # the most specific commencement governs: a provision commenced in its
  # own right takes no ancestor's (an order commencing s.2(1) "except
  # paragraph (d)" never commences (d): 2007/19 s.2(1)(d), CV-S09 batch 1);
  # otherwise the nearest ancestor's, then the whole law's
  defp nearest_commencements(reaching) do
    {commenced, rest} = Enum.split_with(reaching, &(&1.resolved.operation == :commenced))

    case Enum.group_by(commenced, &depth(&1.target)) do
      groups when map_size(groups) == 0 -> rest
      groups -> rest ++ groups[groups |> Map.keys() |> Enum.max()]
    end
  end

  defp depth("*"), do: 0
  defp depth(target), do: length(LatRef.ancestors(target))

  @doc """
  True when the change reaches provision `id`: its own changes, and
  provision-level changes on an ancestor or on the whole law (`"*"`) —
  never a child's (C9). A repeal of unstated level reaches what lies
  under it only as one of a law revoked whole (`Label.WholeLaw`). An amendment to an earlier amending provision
  reaches what lies under it unless it is in words (CV-S09 round 8).

  A provision holding `id` begins as `id` does, so a target that doesn't
  is turned away before the ancestors' regexes run: the fold tests every
  change on every row, and those regexes were most of its time (#191,
  2026-11-07: the Merchant Shipping Act 1995, 516 s a fold).
  """
  @spec reaches?(Change.t(), String.t()) :: boolean()
  def reaches?(c, id), do: reaches?(c, id, MapSet.new(above(id)))

  @doc """
  `reaches?/2` for one row as a predicate, its ancestors worked out once:
  a filter over a law's changes asks the same row of each (Round 4
  readiness, runs in hours, #219: the Water Industry Act 1991's 8,308 rows
  by 12,363 changes, 22 min a fold).
  """
  @spec reacher(String.t()) :: (Change.t() -> boolean())
  def reacher(id) do
    above = MapSet.new(above(id))
    &reaches?(&1, id, above)
  end

  defp reaches?(%Change{target: target, resolved: r} = c, id, above) do
    target == id or
      ((target == "*" or (holds_prefix?(target, id) and MapSet.member?(above, target))) and
         ((r.level == :provision and (level_stated?(r) or WholeLaw.whole?(r))) or
            (Facts.earlier_amendment?(c) and r.level != :words)))
  end

  # every ancestor `LatRef.ancestors/1` gives is a prefix of the row's id,
  # then perhaps a territorial tag: its part before any "[" begins the id
  defp holds_prefix?(target, id) when is_binary(target) do
    [head | _] = :binary.split(target, "[")
    String.starts_with?(id, head)
  end

  defp holds_prefix?(_target, _id), do: false

  # the provisions holding it: a disambiguated row's own number is another
  # provision of that number, never one holding it (CV-S09 round 8: HSWA
  # s.50(4)n1, the old s.50(4)-(5), had taken the 2014 insertion of the new
  # s.50(4) as its ancestor's and started in 2014)
  defp above(id) do
    case Regex.run(~r/^(.*[)0-9A-Za-z])n\d+$/, id) do
      [_, same] -> id |> LatRef.ancestors() |> tl() |> List.delete(same)
      nil -> tl(LatRef.ancestors(id))
    end
  end

  # a whole-provision change reaches what lies under it only when a source
  # says it is whole: a level no source states is the table's default, no
  # evidence (CV-S09 round 2: the markup placed CROW s.13(2)'s Addition,
  # wrapping s.1(6A)-(6C), on s.1 itself — unstated, it had reached all of s.1)
  defp level_stated?(%{sources: sources}) when is_map(sources),
    do: Map.fetch(sources, :level) != {:ok, nil}

  defp level_stated?(_r), do: true
end
