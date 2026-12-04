defmodule SertantaiLegal.Scraper.Restamp.Stores do
  @moduledoc """
  Where each stamp's value is stored, and the rewrite of one value to
  another there (`mix lat.restamp`, stamp reach by function, 2026-12-04).
  DB and file I/O only; the plan is `Restamp`'s.

  - build `ChangeVocabulary.Version`: `provision_changes.code_version`,
    `changes_built` events' `provenance.code_version`
  - `FoldVersion`: `labels_refreshed` events' `provenance.fold_version`,
    `lat_label_timeline.code_version`
  - Commencement `ReadVersion.Clause` / `.Orders` / `.Effects`:
    `commencement_rules.reader_version`
  - `Extent.ReadVersion`: `extent_rules.reader_version`
  - `Amendment.ReaderVersion`: `data/cache/amendment-index/*.json` `"reader"`
  - `LabelVersion` (the old label path): `labels_refreshed` events'
    `provenance.labels_version`, `lat_label_timeline.code_version`
  - `ParserVersion`: `parsed` events' `parser_version`

  Caches keyed on a stamp are not here: they go cold once.
  """

  alias SertantaiLegal.Repo

  @type store ::
          {:column, String.t(), String.t(), String.t() | nil}
          | {:provenance, String.t(), String.t()}
          | {:json_dir, String.t(), String.t()}

  @doc "The stores holding `stamp`'s value."
  @spec of(module()) :: [store()]
  def of(stamp), do: Map.fetch!(stores(), stamp)

  @doc "The stamps with stores, in order."
  @spec stamps() :: [module()]
  def stamps, do: stores() |> Map.keys() |> Enum.sort()

  defp stores do
    s = SertantaiLegal.Scraper

    %{
      Module.concat(s, ChangeVocabulary.Version) => [
        {:column, "provision_changes", "code_version", nil},
        {:provenance, "changes_built", "code_version"}
      ],
      Module.concat(s, ChangeVocabulary.FoldVersion) => [
        {:provenance, "labels_refreshed", "fold_version"},
        {:column, "lat_label_timeline", "code_version", nil}
      ],
      Module.concat(s, Commencement.ReadVersion.Clause) => [
        {:column, "commencement_rules", "reader_version", nil}
      ],
      Module.concat(s, Commencement.ReadVersion.Orders) => [
        {:column, "commencement_rules", "reader_version", nil}
      ],
      Module.concat(s, Commencement.ReadVersion.Effects) => [
        {:column, "commencement_rules", "reader_version", nil}
      ],
      Module.concat(s, AmendingLaw.Extent.ReadVersion) => [
        {:column, "extent_rules", "reader_version", nil}
      ],
      Module.concat(s, Amendment.ReaderVersion) => [
        {:json_dir, "data/cache/amendment-index", "reader"}
      ],
      # the old label path, on :text: its list holds stamps' own modules
      Module.concat(s, LabelVersion) => [
        {:provenance, "labels_refreshed", "labels_version"},
        {:column, "lat_label_timeline", "code_version", nil}
      ],
      Module.concat(s, ParserVersion) => [
        {:column, "lat_events", "parser_version", "event = 'parsed'"}
      ]
    }
  end

  @doc "How many rows or files hold `value` in `store`."
  @spec count(store(), String.t()) :: non_neg_integer()
  def count({:column, table, col, where}, value) do
    [[n]] =
      Repo.query!("SELECT count(*) FROM #{table} WHERE #{col} = $1#{and_(where)}", [value]).rows

    n
  end

  def count({:provenance, event, key}, value) do
    [[n]] =
      Repo.query!(
        "SELECT count(*) FROM lat_events WHERE event = $1 AND provenance->>$2 = $3",
        [event, key, value]
      ).rows

    n
  end

  def count({:json_dir, dir, key}, value), do: dir |> holding(key, value) |> length()

  @doc "The distinct values held in `store`, with their counts."
  @spec values(store()) :: %{String.t() => non_neg_integer()}
  def values({:column, table, col, where}) do
    where = if where, do: " WHERE #{where}", else: ""

    Repo.query!("SELECT #{col}, count(*) FROM #{table}#{where} GROUP BY 1", []).rows
    |> Map.new(fn [v, n] -> {v, n} end)
  end

  def values({:provenance, event, key}) do
    Repo.query!(
      "SELECT provenance->>$2, count(*) FROM lat_events WHERE event = $1 GROUP BY 1",
      [event, key]
    ).rows
    |> Map.new(fn [v, n] -> {v, n} end)
  end

  def values({:json_dir, dir, key}) do
    dir |> json_files() |> Enum.frequencies_by(&read_json(&1)[key])
  end

  @doc "Rewrite `from` to `to` in `store`; the count rewritten."
  @spec rewrite(store(), String.t(), String.t()) :: non_neg_integer()
  def rewrite({:column, table, col, where}, from, to) do
    Repo.query!("UPDATE #{table} SET #{col} = $2 WHERE #{col} = $1#{and_(where)}", [from, to]).num_rows
  end

  def rewrite({:provenance, event, key}, from, to) do
    Repo.query!(
      """
      UPDATE lat_events SET provenance = jsonb_set(provenance, ARRAY[$2], to_jsonb($4::text))
       WHERE event = $1 AND provenance->>$2 = $3
      """,
      [event, key, from, to]
    ).num_rows
  end

  def rewrite({:json_dir, dir, key}, from, to) do
    files = holding(dir, key, from)

    for f <- files do
      json = read_json(f)
      File.write!(f, Jason.encode!(Map.put(json, key, to)))
    end

    length(files)
  end

  defp and_(nil), do: ""
  defp and_(where), do: " AND #{where}"

  defp holding(dir, key, value),
    do: dir |> json_files() |> Enum.filter(&(read_json(&1)[key] == value))

  defp json_files(dir), do: Path.wildcard(Path.join(dir, "*.json"))
  defp read_json(f), do: f |> File.read!() |> Jason.decode!()
end
