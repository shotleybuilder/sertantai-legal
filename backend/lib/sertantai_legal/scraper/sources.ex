defmodule SertantaiLegal.Scraper.Sources do
  @moduledoc """
  What a scope's labels need from legislation.gov.uk, and the report against
  what is held (change vocabulary CV-S01, agreed with Jason 2026-10-22).
  Pure: the loader (`mix lat.sources`) reads the feeds, stored changes,
  caches and store and passes the facts in.

  Needed, sliced by the gap the feed leaves (Jason: "Are we slicing based
  on the defined gap after using the change feed" — "Yes"). A document is
  needed because a gap in the feed points to it, never only because it is
  one hop away:

  1. `:own` — each law's own text (its LAT scope's documents)
  2. `:feed` — its changes feed (every page)
  3. `:amending` — every amending law's body (its extent and application
     clauses: the feed is weak on territory for every change); its
     Schedules where a change by it is made by a Schedule (the affecting
     provision named, `schedule_made`); an amending Act's own feed (its
     dates). By evidence, not blanket (Jason 2026-12-02, #217: Schedules
     were needed only on the backlog, so 14,003 Schedule-made changes went
     unread; every amending law's Schedules and introduction would fetch
     1,515 documents for one round's family, 249 of 270 Schedules with no
     change made by one). The chain ends at the amending law: its own
     amending laws are never needed. For an SI stating no extent, its
     `:introduction` (enabling powers) and those powers'
     `:enabling_parent` Acts (body)
  4. `:dates` — gap A, a change the feed records with no date: an amending
     Act's own feed and the orders it names commencing the provisions that
     made those changes (an SI commences itself in its body, held under 3);
     where its feed names none and the Act's own clause leaves provisions to
     orders (its stored commencement rules), every order on its order list,
     or the list itself (`:orders`) where it was never searched; an Act
     dating every provision itself needs none
     (amending-act-orders-not-held: the Water Industry (Scotland) Act 2002)
  5. `:backlog` — gap B, a change the feed doesn't record: the amending
     law's schedules too (the instruction itself), and for an Act, as in 4
  6. `:royal_assent` — an Act (the law, or an amending Act) whose Royal
     Assent neither the register nor its stored text's metadata gives: its
     introduction, which states it (`DateOfEnactment`), so a commencement
     counting from Royal Assent can be dated (Planning (Wales) Act 2015
     s.58(2), Fire and OH&S: Store and build)

  7. `:sample` — per family of the scope's laws, a seeded sample of up to
     5 feed-trusted amending laws (held ones first): body, Schedules where
     one makes a change, an SI's introduction; kept for the readers'
     work (`sample/3`, `sample_needs/2`)

  **Feed-trusted from 2002** (Jason 2026-12-04, Decision 3, Round 4:
  Sources): an amending law made from 2002 with no change by it in a feed
  gap (A or B) needs no body, Schedules, introduction or enabling parent:
  legislation.gov.uk records its effects, and territory falls to the
  feed's own extent (derived). An amending Act's own feed stays (its
  dates); a law with a gap change keeps its text (`feed_trusted?/2`).

  A document needed twice is counted once, under the first.

  The report passes when every need is held and fresh, or legislation.gov.uk
  has none (a stored 404: `:absent`), or answers the path with another
  instrument (`:other_instrument`: the Welsh SI 2005/423 for uksi/2005/423;
  a fetch brings the same); `:not_fetched`, `:incomplete` (a feed
  missing pages) and `:stale` (older than legislation.gov.uk's latest) fail
  ("Enforce stale now"). Each law's feed, counted as the register counts it
  (`register_counts/2`), is compared with the register's change statistics;
  a difference fails until explained.
  """

  alias SertantaiLegal.Scraper.AmendingLaw.Pointer
  alias SertantaiLegal.Scraper.ChangeVocabulary.Change
  alias SertantaiLegal.Scraper.ChangeVocabulary.Gate.Step
  alias SertantaiLegal.Scraper.Commencement.ClmlRef
  alias SertantaiLegal.Scraper.Commencement.Order.HeldAs
  alias SertantaiLegal.Scraper.LegislationGovUk.ClmlStore
  alias SertantaiLegal.Scraper.{EffectKind, LatRef, LatScope}

  @act_types ~w(ukpga asp anaw asc nia apni)
  @order ~w(own feed amending introduction enabling_parent dates backlog royal_assent sample)a
  @feed_from 2002
  @sample_size 5
  @failing [:not_fetched, :incomplete, :stale]

  @type need :: %{category: atom(), law: String.t(), part: atom() | String.t(), for: String.t()}
  @type status :: :held | :absent | :other_instrument | :not_fetched | :incomplete | :stale
  @type gap :: %{by: String.t(), gap: :a | :b, provisions: [String.t()]}

  @doc """
  A law's own text: the documents the build (`Build.body/1`) and the readers
  read. A scoped law needs its body, never its fragments: its rows are cut
  to the scope from the body (`LatScope.cut/2`). An excluded or empty scope
  needs nothing (scoped-law-body-not-needed, Fire and OH&S: Sources).
  """
  @spec own_paths(String.t(), map() | nil) :: [String.t()]
  def own_paths(slash_path, scope), do: LatScope.fetch_paths(slash_path, scope, true)

  @doc """
  The documents one law needs. `law`: `%{law, scope, amenders, gaps}`
  (`scope` its document paths; `amenders` its amending laws; `gaps` the
  changes the feed leaves undated (`:a`) or doesn't record (`:b`), each with
  its amending law and the amending provisions named). `amending`: per
  amending law, `%{clause, enabling, commencing, orders, by_order}` —
  whether it states its extent, an SI's enabling-power parents, an Act's
  commencing orders from its own feed (`%{order, provisions}`), its order
  list (nil: never searched), and whether its own clause leaves provisions
  to orders (nil: not read).
  """
  @spec needs(map(), %{String.t() => map()}) :: [need()]
  def needs(%{law: law} = l, amending) do
    amenders = l.amenders |> Enum.reject(&(&1 == law)) |> Enum.uniq()
    gaps = Enum.reject(l.gaps, &(&1.by == law))
    trusted = trusted(l)
    read = amenders -- trusted
    unclaused = read |> Enum.reject(&act?/1) |> Enum.reject(&get_in(amending, [&1, :clause]))

    [
      own: Enum.map(l.scope, &{law, &1}),
      feed: [{law, :feed}],
      amending:
        Enum.flat_map(read, &amending_docs(&1, Map.get(l, :schedule_made, []))) ++
          for(a <- trusted, act?(a), do: {a, :feed}),
      introduction: Enum.map(unclaused, &{&1, :introduction}),
      enabling_parent:
        for(
          s <- unclaused,
          p <- get_in(amending, [s, :enabling]) || [],
          uniq: true,
          do: {p, :body}
        ),
      dates: commencing(Enum.filter(gaps, &(&1.gap == :a)), amending),
      backlog:
        for(%{gap: :b, by: b} <- gaps, uniq: true, do: {b, :schedules}) ++
          commencing(Enum.filter(gaps, &(&1.gap == :b)), amending),
      royal_assent: royal_assent(l, amenders, amending)
    ]
    |> Enum.flat_map(fn {category, docs} ->
      Enum.map(docs, fn {x, part} -> %{category: category, law: x, part: part, for: law} end)
    end)
    |> Enum.uniq_by(&{&1.law, &1.part})
  end

  @doc """
  Whether an amending law is feed-trusted (Decision 3): made from 2002, and
  no change by it falls in a feed gap (`gaps`, the law's undated or
  unrecorded changes).
  """
  @spec feed_trusted?(String.t(), [gap()]) :: boolean()
  def feed_trusted?(law, gaps),
    do: from_2002?(law) and not Enum.any?(gaps, &(&1.by == law))

  @doc "A law's feed-trusted amending laws (`feed_trusted?/2`), itself never one."
  @spec trusted(map()) :: [String.t()]
  def trusted(%{law: law} = l) do
    gaps = Enum.reject(l.gaps, &(&1.by == law))

    l.amenders
    |> Enum.reject(&(&1 == law))
    |> Enum.uniq()
    |> Enum.filter(&feed_trusted?(&1, gaps))
  end

  defp from_2002?(law) do
    case law |> String.split("_") |> Enum.at(2, "") |> Integer.parse() do
      {year, ""} -> year >= @feed_from
      _ -> false
    end
  end

  @doc """
  A seeded sample per family of feed-trusted amending laws (`candidates`:
  family → laws), at most #{@sample_size} each: the `held` ones first, the
  rest in an order fixed by `seed:` (a hash, so repeatable).
  """
  @spec sample(%{String.t() => [String.t()]}, MapSet.t(), keyword()) :: %{
          String.t() => [String.t()]
        }
  def sample(candidates, held, opts) do
    seed = Keyword.fetch!(opts, :seed)

    Map.new(candidates, fn {family, laws} ->
      picked =
        laws
        |> Enum.uniq()
        |> Enum.sort_by(&{not MapSet.member?(held, &1), :erlang.phash2({seed, &1})})
        |> Enum.take(@sample_size)

      {family, picked}
    end)
  end

  @doc """
  The sample's needs: per sampled law its body, its Schedules where one
  makes a change (`schedule_made`), an SI's introduction; `for` the family.
  """
  @spec sample_needs(%{String.t() => [String.t()]}, [String.t()]) :: [need()]
  def sample_needs(sampled, schedule_made) do
    for {family, laws} <- sampled, law <- laws, part <- sample_parts(law, schedule_made) do
      %{category: :sample, law: law, part: part, for: family}
    end
  end

  defp sample_parts(law, schedule_made) do
    [:body] ++
      if(law in schedule_made, do: [:schedules], else: []) ++
      if(act?(law), do: [], else: [:introduction])
  end

  # an amending Act's own feed, and the orders it names commencing the
  # provisions that made the changes (every order, where none is named);
  # where its feed names none and its own clause leaves provisions to
  # orders, every order on its order list (Decision 1 b, Waste, Water and
  # Climate: Sources); an Act whose clause is unread needs its list only
  defp commencing(gaps, amending) do
    gaps
    |> Enum.filter(&act?(&1.by))
    |> Enum.group_by(& &1.by, & &1.provisions)
    |> Enum.flat_map(fn {act, provisions} ->
      [{act, :feed} | act_orders(act, List.flatten(provisions), amending[act] || %{})]
    end)
    |> Enum.uniq()
  end

  defp act_orders(act, provisions, facts) do
    named =
      for %{order: o, provisions: ps} <- Map.get(facts, :commencing, []),
          provisions == [] or ps == [] or related?(ps, provisions),
          uniq: true,
          do: o

    case {named, Map.get(facts, :by_order), Map.get(facts, :orders)} do
      {[_ | _], _, _} -> order_docs(named)
      {[], false, _} -> []
      {[], _, nil} -> [{act, :orders}]
      {[], true, listed} -> order_docs(listed)
      {[], nil, _listed} -> []
    end
  end

  defp order_docs(orders), do: for(o <- orders, p <- [:body, :schedules], do: {o, p})

  @doc """
  An Act's order list's status (`Commencement.Orders.cached/1`) and its
  body's (`ClmlStore.get/1`): held once searched, an empty list too; never
  searched, not fetched (`--fetch` searches it: `Orders.for_act/4`), unless
  legislation.gov.uk has no such Act (its body a stored 404): absent (Round
  4: Sources, a note citing the Road Safety Act 2006 as "2006 c.91").
  """
  @spec order_list_status([String.t()] | nil, term()) :: status()
  def order_list_status(orders, _body) when is_list(orders), do: :held
  def order_list_status(nil, {:missing, _}), do: :absent
  def order_list_status(nil, _body), do: :not_fetched

  # an Act whose Royal Assent is held nowhere: its introduction states it
  defp royal_assent(l, amenders, amending) do
    own = if Map.get(l, :dated) == false, do: [l.law], else: []
    undated = Enum.filter(amenders, &(get_in(amending, [&1, :dated]) == false))

    for law <- own ++ undated, act?(law), uniq: true, do: {law, introduction_path(law)}
  end

  # an amending law's own documents, by evidence (#217)
  defp amending_docs(law, schedule_made) do
    schedules = if law in schedule_made, do: [{law, :schedules}], else: []
    feed = if act?(law), do: [{law, :feed}], else: []
    [{law, :body}] ++ schedules ++ feed
  end

  @doc "A law's introduction's store path."
  @spec introduction_path(String.t()) :: String.t()
  def introduction_path(law) do
    [_, type, year, number] = String.split(law, "_", parts: 4)
    "/#{type}/#{year}/#{number}/introduction/data.xml"
  end

  defp related?(as, bs),
    do:
      Enum.any?(as, fn a ->
        Enum.any?(bs, &(a in LatRef.ancestors(&1) or &1 in LatRef.ancestors(a)))
      end)

  defp act?(law), do: (String.split(law, "_") |> Enum.at(1)) in @act_types

  @doc """
  Whether a held copy is stale: has the register moved past it? No clock
  (#201; Jason 2026-11-19, 2026-12-02): a register law's copy is stale only
  when the register's `md_dct_valid_date` is after both the copy's own
  `dct:valid` and the register date stamped on it at fetch
  (`ClmlStore.fresh?/2`). A document the register doesn't hold
  (`register_valid` nil: most amending laws, orders) is fresh while held;
  the monthly cycle refreshes it. The 30-day rule flipped the gate by the
  calendar (12 Clean Air Act 1956 SIs, between two runs of one step close),
  and the register's update time moved for unrelated writes.
  """
  @spec stale?(map(), Date.t() | nil) :: boolean()
  def stale?(meta, register_valid), do: not ClmlStore.fresh?(meta, register_valid)

  @doc """
  Whether a copy fetched before stamps can be stamped with the register's
  date (`mix lat.sources --stamp`, #201): it holds none, and was fetched on
  or after the register's validity date, so whatever that date names was
  already published.
  """
  @spec stamp?(map(), Date.t() | nil) :: boolean()
  def stamp?(_meta, nil), do: false

  def stamp?(meta, %Date{} = register_valid),
    do:
      Map.get(meta, :register_valid) == nil and
        Date.compare(DateTime.to_date(meta.fetched_at), register_valid) != :lt

  @doc """
  A law's feed counted as the register counts it (`Amending`: the
  `🔻_stats_affected_by_count` and `…_laws_count` columns): effects by other
  laws that are not revocations (`LiveStatus.revocation?/1`), and their
  distinct laws.
  """
  @spec register_counts(String.t(), [%{affecting: String.t(), type: String.t() | nil}]) ::
          %{effects: non_neg_integer(), laws: non_neg_integer()}
  def register_counts(law, effects) do
    counted =
      Enum.reject(effects, fn e ->
        e.affecting == law or SertantaiLegal.Scraper.LiveStatus.revocation?(e.type || "")
      end)

    %{
      effects: length(counted),
      laws: counted |> Enum.map(& &1.affecting) |> Enum.uniq() |> length()
    }
  end

  @doc """
  The report: per category, the count of each status; the failures; the
  feeds that differ from the register's statistics (`comparisons`: `%{law,
  effects, laws, register: %{effects, laws}}`) unless `opts[:explained]`
  (law → reason) explains them; and whether it all passes.
  """
  @spec report([{need(), status()}], [map()], keyword()) :: map()
  def report(statuses, comparisons, opts \\ []) do
    explained = Keyword.get(opts, :explained, %{})

    counts =
      statuses
      |> Enum.group_by(fn {n, _} -> n.category end, fn {_, s} -> s end)
      |> Map.new(fn {c, ss} -> {c, Enum.frequencies(ss)} end)

    failures = for {n, s} <- statuses, s in @failing, do: Map.put(n, :status, s)

    differences =
      for c <- comparisons,
          c.register != nil,
          {c.effects, c.laws} != {c.register.effects, c.register.laws},
          not Map.has_key?(explained, c.law),
          do: c

    %{
      counts: counts,
      order: @order,
      failures: failures,
      register_differences: differences,
      pass: failures == [] and differences == []
    }
  end

  @doc """
  The Sources gate's result for a step close. A failure made only of
  documents not fetched, incomplete or stale is a fetch (`kind: :fetch`):
  the closing step's own, named with the command that clears it, never
  "inherited" (RULES `sources-fetch-failures-swept-each-step`, #217). A
  feed differing from the register's statistics needs a reading, so it
  stays with Sources.
  """
  @spec gate_step(map(), String.t() | nil) :: Step.t()
  def gate_step(%{pass: true}, _family), do: Step.new("Sources", true)

  def gate_step(%{failures: f, register_differences: []}, family),
    do: Step.new("Sources", false, length(f), kind: :fetch, owner: fetch_command(family))

  def gate_step(%{failures: f, register_differences: d}, _family),
    do: Step.new("Sources", false, length(f) + length(d))

  defp fetch_command(nil), do: "fetch before this close: mix lat.sources --fetch"

  defp fetch_command(family),
    do: ~s(fetch before this close: mix lat.sources --family "#{family}" --fetch)

  @doc "A needed document's store path: a law's body, its schedules, or a path as given."
  @spec doc_path(String.t(), atom() | String.t()) :: String.t()
  def doc_path(law, part) do
    [_, type, year, number] = String.split(law, "_", parts: 4)

    case part do
      :body -> "/#{type}/#{year}/#{number}/body/data.xml"
      :schedules -> "/#{type}/#{year}/#{number}/schedules/data.xml"
      path when is_binary(path) -> path
    end
  end

  @doc """
  A law's text changes (stored changes, `mix lat.vocabulary --build`) read
  for what its sources need: its amending laws, and the gaps the feed
  leaves — `:a` the feed records the change with no date, `:b` the feed
  doesn't record it — each with its amending law and the amending
  provisions named (the feed's, the note's, or the law's own rule key).
  """
  @spec change_facts([Change.t()]) :: %{
          amenders: [String.t()],
          gaps: [gap()],
          schedule_made: [String.t()]
        }
  def change_facts(changes) do
    amenders =
      changes
      |> Enum.flat_map(&[&1.resolved.by, Change.value(&1, :markup, :cited)])
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    gaps =
      for c <- changes,
          by = c.resolved.by || Change.value(c, :markup, :cited),
          by != nil,
          gap = gap(c),
          gap != nil,
          do: %{by: by, gap: gap, provisions: provisions(c)}

    schedule_made =
      for c <- changes,
          by = c.resolved.by || Change.value(c, :markup, :cited),
          by != nil,
          Enum.any?(List.wrap(provisions(c)), &schedule?/1),
          uniq: true,
          do: by

    %{amenders: amenders, gaps: gaps, schedule_made: schedule_made}
  end

  # an affecting provision in a Schedule ("Sch. 15 para. 35(e)", "sch.15.para.35(e)")
  defp schedule?(p) when is_binary(p),
    do: p |> String.trim() |> String.downcase() |> String.starts_with?("sch")

  defp schedule?(_), do: false

  defp gap(c) do
    cond do
      Change.values(c, :feed, :operation) == [] -> :b
      Change.values(c, :feed, :date) == [] and Change.values(c, :feed, :date_first) == [] -> :a
      true -> nil
    end
  end

  defp provisions(c) do
    named = Change.value(c, :feed, :affecting) || Change.value(c, :markup, :affecting)

    cond do
      named != nil ->
        named

      true ->
        for a <- c.aliases,
            [_, id] <- [String.split(a, ":", parts: 2)],
            ref = ClmlRef.ref(id),
            ref != nil,
            do: ref
    end
  end

  @doc """
  A stored document's status from the store's answer (`ClmlStore.get/1`):
  held and fresh, stale against the register's `{valid date, updated}`,
  absent (a stored 404), or not fetched.
  """
  @spec document_status(term(), Date.t() | nil) ::
          status()
  def document_status({:ok, _, meta}, register_valid),
    do: if(stale?(meta, register_valid), do: :stale, else: :held)

  def document_status({:missing, _}, _register_valid), do: :absent
  def document_status(:none, _register_valid), do: :not_fetched

  @doc """
  `document_status/2` for `law`'s document: a copy whose own type is
  another instrument's (`Order.HeldAs`) is `:other_instrument`, never held
  (Round 4: Sources, parked bug 2).
  """
  @spec document_status(term(), Date.t() | nil, String.t()) :: status()
  def document_status({:ok, xml, _meta} = got, register_valid, law) do
    if HeldAs.itself?(law, xml),
      do: document_status(got, register_valid),
      else: :other_instrument
  end

  def document_status(got, register_valid, _law), do: document_status(got, register_valid)

  @doc """
  An SI's introduction's status from its enabling cache
  (`EnablingCache.cached/1`) and the introduction stored
  (`EnablingCache.from_store/1`, or `:absent` where every path is a stored
  404): held when the cache names powers, or when it is empty and the
  introduction is stored (it names none); absent where legislation.gov.uk
  has none; an empty cache with no introduction stored is a failed or
  pre-store fetch, not fetched (`enabling-cache-empty-counts-held`).
  """
  @spec introduction_status({:ok, [map()]} | :none, {:ok, [map()]} | :absent | :not_held) ::
          status()
  def introduction_status({:ok, [_ | _]}, _stored), do: :held
  def introduction_status({:ok, []}, {:ok, _}), do: :held
  def introduction_status(_cached, :absent), do: :absent
  def introduction_status(_cached, _stored), do: :not_fetched

  @doc """
  A feed's status from its fetch from the store (`ChangesFeed.fetch/4`,
  `store: :only`) and the store's answer for its first page: a feed carries
  no valid date: a feed read whole is held whatever its age, the register's
  change counts judging it (`report/3`, #201); one not read whole is absent
  (a stored 404), not fetched, or missing pages.
  """
  @spec feed_status({:ok, list()} | term(), term()) :: status()
  def feed_status({:ok, _}, _page), do: :held
  def feed_status(_feed, :none), do: :not_fetched
  def feed_status(_feed, {:missing, _}), do: :absent
  def feed_status(_feed, _page), do: :incomplete

  @doc """
  An Act's commencing orders from its own feed's effects, each with the
  provisions it commences: a commencement by another named law.
  """
  @spec commencing_orders([map()], String.t()) :: [%{order: String.t(), provisions: [String.t()]}]
  def commencing_orders(effects, law) do
    for e <- effects,
        EffectKind.kind(e.type, nil) == "commenced",
        is_binary(e.affecting),
        e.affecting != law,
        do: %{
          order: e.affecting,
          provisions:
            e.affected_provisions |> Pointer.refs_in() |> Enum.flat_map(&Pointer.to_refs/1)
        }
  end

  @doc """
  Whether an amending law states its extent for every provision: its stored
  rules hold a default. A list names some provisions only; the rest are
  bounded by its enabling powers, so its introduction is needed.
  """
  @spec clause?(%{String.t() => map()}, String.t()) :: boolean()
  def clause?(clauses, law) do
    case Map.get(clauses, law) do
      %{default: d} -> d != nil
      _ -> false
    end
  end

  @doc "The register's change statistics from its row (effects, laws), nil when it holds none."
  @spec register_stats([[integer() | nil]]) :: %{effects: integer(), laws: integer()} | nil
  def register_stats([[e, l]]) when is_integer(e), do: %{effects: e, laws: l}
  def register_stats(_rows), do: nil
end
