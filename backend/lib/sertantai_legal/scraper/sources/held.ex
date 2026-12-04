defmodule SertantaiLegal.Scraper.Sources.Held do
  @moduledoc """
  The facts `Sources` judges, read from what is held: the local store
  (feeds, documents, enabling caches), the stored changes and extent rules,
  and the register. Never fetches. `mix lat.sources` passes them to the
  pure rules (`Sources.needs/2`, `Sources.report/3`).
  """

  alias SertantaiLegal.Repo
  alias SertantaiLegal.Scraper.{EffectKind, LatScope, Sources}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Store
  alias SertantaiLegal.Scraper.Commencement.Orders
  alias SertantaiLegal.Scraper.EnactedBy.EnablingCache
  alias SertantaiLegal.Scraper.LawStart.Input
  alias SertantaiLegal.Scraper.LegislationGovUk.{ChangesFeed, ClmlStore}

  @text_ops ~w(inserted substituted repealed repealed_in_part renumbered)a

  @doc """
  One law in scope: its documents, its feed's effects (store only), its
  amending laws and the gaps the feed leaves (from the stored changes:
  `mix lat.vocabulary --build`), and the register's change statistics.
  """
  @spec law(String.t()) :: map()
  def law(law) do
    slash = slash(law)

    %{amenders: amenders, gaps: gaps, schedule_made: schedule_made} =
      law |> text_changes() |> Sources.change_facts()

    %{
      law: law,
      scope: Sources.own_paths(slash, LatScope.get(law)),
      effects: effects(law),
      amenders: amenders,
      gaps: gaps,
      schedule_made: schedule_made,
      register: register(law),
      family: family(law),
      dated: Input.stated_made(law) != nil
    }
  end

  @doc """
  One amending law: whether it states its extent (`clauses`, its extent
  rules), an SI's enabling-power parents (the cache, never fetched), an
  Act's commencing orders with the provisions each commences (its own feed,
  store only), its order list (`Orders.cached/1`, never searched here),
  whether its own clause leaves provisions to orders (`by_order/1`), and
  whether its made or Royal Assent date is held (the
  register or its stored metadata: `LawStart.Input.stated_made/1`).
  """
  @spec amending(String.t(), %{String.t() => map()}) :: map()
  def amending(law, clauses) do
    %{
      clause: Sources.clause?(clauses, law),
      enabling: enabling(law),
      commencing: law |> feed() |> ok_or([]) |> Sources.commencing_orders(law),
      orders: Orders.cached(law),
      by_order: by_order(law),
      dated: Input.stated_made(law) != nil
    }
  end

  @doc """
  Whether `act`'s own clause leaves provisions to orders, from the
  Commencement reader's stored rules (`commencement_rules`, the Act as
  source): true with a `by_order` or `provision_by_order` rule, false when
  its clause is read and dates them all itself, nil when no own-clause rule
  is stored (Decision 1 b, Waste, Water and Climate: Sources).
  """
  @spec by_order(String.t()) :: boolean() | nil
  def by_order(act) do
    Repo.query!(
      """
      SELECT bool_or(treatment IN ('by_order', 'provision_by_order'))
      FROM commencement_rules WHERE source_law = $1 AND treatment <> 'feed_commencement'
      """,
      [act]
    ).rows
    |> List.flatten()
    |> List.first()
  end

  @doc "Each law's register validity date (absent: not in the register)."
  @spec valid_dates([String.t()]) :: %{String.t() => Date.t() | nil}
  def valid_dates(laws) do
    Repo.query!("SELECT name, md_dct_valid_date FROM uk_lrt WHERE name = ANY($1)", [
      Enum.uniq(laws)
    ]).rows
    |> Map.new(fn [n, d] -> {n, d} end)
  end

  @doc "A law's family in the register (nil: none)."
  @spec family(String.t()) :: String.t() | nil
  def family(law) do
    case Repo.query!("SELECT family FROM uk_lrt WHERE name = $1", [law]).rows do
      [[f] | _] -> f
      [] -> nil
    end
  end

  @doc "The register's change statistics for `law` (`Sources.register_stats/1`)."
  @spec register(String.t()) :: %{effects: integer(), laws: integer()} | nil
  def register(law) do
    Repo.query!(
      ~s(SELECT "🔻_stats_affected_by_count", "🔻_stats_affected_by_laws_count" FROM uk_lrt WHERE name = $1),
      [law]
    ).rows
    |> Sources.register_stats()
  end

  @doc "A needed document's status, against the register's `valid_dates/1`."
  @spec status(Sources.need(), map()) :: Sources.status()
  def status(%{part: :introduction, law: law}, _valid),
    do: Sources.introduction_status(EnablingCache.cached(law), stored_introduction(law))

  def status(%{part: :orders, law: law}, _valid),
    do:
      law
      |> Orders.cached()
      |> Sources.order_list_status(ClmlStore.get(Sources.doc_path(law, :body)))

  def status(%{part: :feed, law: law}, _valid) do
    [_, type, year, number] = String.split(law, "_", parts: 4)
    page = ClmlStore.get(ChangesFeed.page_path(type, year, number, 1))
    Sources.feed_status(feed(law), page)
  end

  def status(%{part: part, law: law}, valid) do
    law
    |> Sources.doc_path(part)
    |> ClmlStore.get()
    |> Sources.document_status(Map.get(valid, law), law)
  end

  defp effects(law) do
    law
    |> feed()
    |> ok_or([])
    |> Enum.map(&%{affecting: &1.affecting, kind: EffectKind.kind(&1.type, nil), type: &1.type})
    |> Enum.reject(&is_nil(&1.affecting))
  end

  defp text_changes(law),
    do: law |> Store.for_law() |> Enum.filter(&(&1.resolved.operation in @text_ops))

  defp enabling(law) do
    case EnablingCache.cached(law) do
      {:ok, ps} -> ps |> Enum.map(& &1["law"]) |> Enum.uniq()
      :none -> []
    end
  end

  defp feed(law) do
    [_, type, year, number] = String.split(law, "_", parts: 4)
    ChangesFeed.fetch(type, year, number, store: :only)
  end

  defp ok_or({:ok, v}, _default), do: v
  defp ok_or(_other, default), do: default

  defp stored_introduction(law) do
    case EnablingCache.from_store(law) do
      {:ok, _} = held -> held
      :not_held -> if EnablingCache.absent_upstream?(law), do: :absent, else: :not_held
    end
  end

  defp slash(law) do
    [_, type, year, number] = String.split(law, "_", parts: 4)
    "#{type}/#{year}/#{number}"
  end
end
