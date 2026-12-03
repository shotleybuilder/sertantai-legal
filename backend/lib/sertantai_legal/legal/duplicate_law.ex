defmodule SertantaiLegal.Legal.DuplicateLaw do
  @moduledoc """
  One law held under two register names, merged into the name
  legislation.gov.uk gives it (Round 4: Making laws, Decision 1, Jason
  2026-12-03: 31 Welsh SIs the Enhesa import held as `UK_uksi_…` beside
  their `UK_wsi_…` records).

  `plan/1` counts what `merge!/1` would do for a list of pairs, writing
  nothing; `merge!/1` does it in one transaction. The pairs differ only in
  their type code (`UK_uksi_2012_801` → `UK_wsi_2012_801`), so each column
  is rewritten once for them all:

  1. **Drop the doubled copy.** When `to` holds LAT rows, every table of
     `from`'s parse-derived data (`@whole_law`) is dropped: two parses are
     never mixed. Otherwise each such table keeps `to`'s rows where it has
     any and drops `from`'s. A curated or record
     table (`@by_key`) drops only the `from` rows whose unique key `to`
     already holds. A definition dropped has its links moved first to `to`'s
     definition of the same term and provision.
  2. **Rename every reference.** Each column holding a law name
     (`@references`, the scan of 2026-12-03) has `from` replaced by `to`,
     inside section ids, arrays and json too; an array keeps its first
     occurrence of each value. `law_id` follows the name.
  3. **Retire `from`'s register record.**

  `sync_row_mappings` is sertantai-compliance's Baserow sync and is never
  written here: compliance follows up.
  """

  alias SertantaiLegal.Repo

  @typedoc "One table's count in a plan."
  @type count :: %{
          table: String.t(),
          from: non_neg_integer(),
          to: non_neg_integer(),
          drop: non_neg_integer()
        }

  @type pair :: {String.t(), String.t()}

  @type pair_plan :: %{
          from: String.t(),
          to: String.t(),
          drops: [count()],
          register: %{from: map() | nil, to: map() | nil}
        }

  @type plan :: %{
          pairs: [pair_plan()],
          renames: [%{column: String.t(), rows: non_neg_integer()}]
        }

  # the law's own parse-derived data: whole law or nothing (column: the law)
  @whole_law [
    {"legal_articles", "law_name"},
    {"amendment_annotations", "law_name"},
    {"lat_events", "law_name"},
    {"lat_label_timeline", "law_name"},
    {"lat_change_log", "law_name"},
    {"lat_changes", "law_name"},
    {"lat_section_id_renames", "law_name"},
    {"provision_changes", "law_name"},
    {"legislative_definitions", "law_name"},
    {"amendment_rules", "source_law"},
    {"commencement_rules", "source_law"},
    {"extent_rules", "source_law"}
  ]

  # curated and record tables: row by row on their unique key
  @by_key [
    {"controls", "law_name", ["control_id"]},
    {"control_mappings", "law_name", ["control_id", "section_id"]},
    {"evidence_patterns", "law_name", ["control_id"]},
    {"org_applicabilities", "law_name", ["organization_id"]},
    {"scrape_session_records", "law_name", ["session_id"]}
  ]

  # every column holding a law name, but `legal_register.name` and
  # compliance's `sync_row_mappings` (scan of every text, array and json
  # column in public, 2026-12-03)
  @references [
    {"amendment_annotations", "affected_sections", :array},
    {"amendment_annotations", "changed_by", :text},
    {"amendment_annotations", "citation_law", :text},
    {"amendment_annotations", "id", :text},
    {"amendment_annotations", "law_name", :text},
    {"amendment_rules", "amends", :text},
    {"amendment_rules", "source_law", :text},
    {"commencement_rules", "commences", :text},
    {"commencement_rules", "source_law", :text},
    {"control_mappings", "law_name", :text},
    {"control_mappings", "section_id", :text},
    {"controls", "law_name", :text},
    {"controls", "linked_provisions", :array},
    {"evidence_patterns", "law_name", :text},
    {"extent_rules", "source_law", :text},
    {"lat_change_log", "affecting_law", :text},
    {"lat_change_log", "dated_by_law", :text},
    {"lat_change_log", "evidence", :text},
    {"lat_change_log", "law_name", :text},
    {"lat_change_log", "section_id", :text},
    {"lat_change_log", "section_id_to", :text},
    {"lat_changes", "law_name", :text},
    {"lat_changes", "old_section_id", :text},
    {"lat_changes", "section_id", :text},
    {"lat_events", "archive_ref", :text},
    {"lat_events", "law_name", :text},
    {"lat_events", "provenance", :jsonb},
    {"lat_label_timeline", "change_ids", :array},
    {"lat_label_timeline", "changed_by", :text},
    {"lat_label_timeline", "changed_by_all", :array},
    {"lat_label_timeline", "law_name", :text},
    {"lat_label_timeline", "section_id", :text},
    {"lat_section_id_renames", "law_name", :text},
    {"lat_section_id_renames", "new_section_id", :text},
    {"lat_section_id_renames", "old_section_id", :text},
    {"legal_articles", "holder_inferred_from", :text},
    {"legal_articles", "law_name", :text},
    {"legal_articles", "section_id", :text},
    {"legal_register", "application_clause", :jsonb},
    {"legal_register", "enacting", :array},
    {"legislative_definitions", "law_name", :text},
    {"org_applicabilities", "law_name", :text},
    {"provision_change_claims", "ref", :text},
    {"provision_change_claims", "value", :jsonb},
    {"provision_changes", "aliases", :array},
    {"provision_changes", "by", :text},
    {"provision_changes", "commenced_by", :text},
    {"provision_changes", "key", :text},
    {"provision_changes", "law_name", :text},
    {"scrape_session_records", "law_name", :text},
    {"scrape_session_records", "parsed_data", :jsonb}
  ]

  # tables whose rows also carry the register record's id
  @law_id ["legal_articles", "amendment_annotations", "lat_events"]

  @doc "The pairs held twice: a `UK_uksi_` name and its `UK_wsi_` name with the same title."
  @spec welsh_pairs() :: [{String.t(), String.t()}]
  def welsh_pairs do
    %{rows: rows} =
      Repo.query!("""
      SELECT u.name, w.name FROM uk_lrt u
      JOIN uk_lrt w ON w.name = replace(u.name, 'UK_uksi_', 'UK_wsi_') AND w.title_en = u.title_en
      WHERE u.name LIKE 'UK_uksi_%' ORDER BY u.name
      """)

    Enum.map(rows, &List.to_tuple/1)
  end

  @doc "What `merge!/1` would do for `pairs`; writes nothing."
  @spec plan([pair()]) :: plan()
  def plan([]), do: %{pairs: [], renames: []}

  def plan(pairs) do
    swap = swap!(pairs)

    %{
      pairs: Enum.map(pairs, &pair_plan/1),
      renames: Enum.map(@references, &rename_count(&1, swap))
    }
  end

  @doc "Merge each pair's `from` into its `to`, in one transaction; returns the plan carried out."
  @spec merge!([pair()]) :: plan()
  def merge!([]), do: %{pairs: [], renames: []}

  def merge!(pairs) do
    swap = swap!(pairs)

    {:ok, plan} =
      Repo.transaction(
        fn ->
          planned = Enum.map(pairs, &pair_plan/1)
          Enum.each(planned, &held!/1)
          Enum.each(planned, &drop!/1)
          # each column's count is its UPDATE's, not a second scan (code review)
          renames = Enum.map(@references, &rename!(&1, swap))
          Enum.each(planned, &retire!/1)
          %{pairs: planned, renames: renames}
        end,
        timeout: :infinity
      )

    plan
  end

  # both register records held, checked before any write
  defp held!(%{register: register} = plan) do
    for side <- [:from, :to],
        register[side] == nil,
        do: raise(ArgumentError, "#{plan[side]} is not in the register")
  end

  defp pair_plan({from, to}) do
    %{
      from: from,
      to: to,
      drops:
        Enum.map(@whole_law, &whole_count(&1, from, to, parsed?(to))) ++
          Enum.map(@by_key, &key_count(&1, from, to)),
      register: %{from: register(from), to: register(to)}
    }
  end

  # every pair the same swap of type code: `UK_<from>_<rest>` → `UK_<to>_<rest>`;
  # the pattern matches each `from` name, never a longer number starting with it
  defp swap!(pairs) do
    parts = Enum.map(pairs, fn {from, to} -> {split!(from), split!(to)} end)

    case Enum.uniq_by(parts, fn {{f, _}, {t, _}} -> {f, t} end) do
      [{{f, _}, {t, _}}] ->
        rests = for {{_, rest}, {_, same}} <- parts, rest == same, do: rest
        length(rests) == length(pairs) || raise ArgumentError, "a pair differs past its type code"
        {"UK_#{f}_(#{Enum.join(rests, "|")})([^0-9]|$)", "UK_#{t}_\\1\\2"}

      _ ->
        raise ArgumentError, "the pairs are not one swap of type code"
    end
  end

  defp split!(name) do
    [_, type, rest] = Regex.run(~r/^UK_([a-z]+)_(\d{4}_\d+)$/, name) || raise(ArgumentError, name)
    {type, rest}
  end

  # ── counts ──────────────────────────────────────────────────────────────

  defp whole_count({table, col}, from, to, parsed_to?) do
    [f, t] = Enum.map([from, to], &count(table, col, &1))
    %{table: table, from: f, to: t, drop: if(parsed_to? or t > 0, do: f, else: 0)}
  end

  defp parsed?(law), do: count("legal_articles", "law_name", law) > 0

  defp key_count({table, col, key}, from, to) do
    {held, params} = held_by_to(table, col, key, from, to)

    %{rows: [[f, d]]} =
      Repo.query!(
        "SELECT count(*), count(*) FILTER (WHERE #{held}) FROM #{table} a WHERE a.#{col} = $1",
        params
      )

    %{table: table, from: f, to: count(table, col, to), drop: d}
  end

  defp rename_count({table, col, _type}, {pattern, _}) do
    %{rows: [[n]]} =
      Repo.query!("SELECT count(*) FROM #{table} WHERE #{col}::text ~ $1", [pattern],
        timeout: :infinity
      )

    %{column: "#{table}.#{col}", rows: n}
  end

  defp count(table, col, law) do
    %{rows: [[n]]} = Repo.query!("SELECT count(*) FROM #{table} WHERE #{col} = $1", [law])
    n
  end

  # `to` holds the row's key: a section id compared with `from`'s renamed,
  # as it names the law (code review)
  defp held_by_to(table, col, key, from, to) do
    same = Enum.map_join(key, " AND ", &same_key/1)
    held = "EXISTS (SELECT 1 FROM #{table} b WHERE b.#{col} = $2 AND #{same})"
    {held, [from, to] ++ if("section_id" in key, do: [pattern(from), replacement(to)], else: [])}
  end

  defp same_key("section_id"),
    do: "b.section_id IS NOT DISTINCT FROM regexp_replace(a.section_id, $3, $4)"

  defp same_key(col), do: "b.#{col} IS NOT DISTINCT FROM a.#{col}"

  defp register(name) do
    %{rows: rows, columns: cols} =
      Repo.query!("SELECT id, family, live, is_making FROM uk_lrt WHERE name = $1", [name])

    case rows do
      [row] -> cols |> Enum.zip(row) |> Map.new()
      [] -> nil
    end
  end

  # ── writes ──────────────────────────────────────────────────────────────

  defp drop!(%{from: from, to: to, drops: drops}) do
    for %{table: table, drop: n} <- drops, n > 0, do: drop_table!(table, from, to)
  end

  defp drop_table!("legislative_definitions" = table, from, to) do
    move_links!(from, to)
    Repo.query!("DELETE FROM #{table} WHERE law_name = $1", [from])
  end

  defp drop_table!(table, from, to) do
    case List.keyfind(@by_key, table, 0) do
      {^table, col, key} ->
        {held, params} = held_by_to(table, col, key, from, to)
        Repo.query!("DELETE FROM #{table} a WHERE a.#{col} = $1 AND #{held}", params)

      nil ->
        {^table, col} = List.keyfind(@whole_law, table, 0)
        Repo.query!("DELETE FROM #{table} WHERE #{col} = $1", [from], timeout: :infinity)
    end
  end

  # a link to a definition about to go moves to `to`'s definition of the
  # same term and provision; one with no such definition goes with it
  defp move_links!(from, to) do
    for {side, other} <- [{"child", "root"}, {"root", "child"}] do
      Repo.query!(
        """
        INSERT INTO definition_links (#{side}_definition_id, #{other}_definition_id, inserted_at)
        SELECT t.id, l.#{other}_definition_id, l.inserted_at
        FROM definition_links l
        JOIN legislative_definitions f ON f.id = l.#{side}_definition_id AND f.law_name = $1
        JOIN legislative_definitions t ON t.law_name = $2 AND t.term = f.term
          AND t.section_id IS NOT DISTINCT FROM regexp_replace(f.section_id, $3, $4, 'g')
        ON CONFLICT DO NOTHING
        """,
        [from, to, pattern(from), replacement(to)]
      )
    end
  end

  defp rename!({table, col, type}, {pattern, replacement}) do
    %{num_rows: n} =
      Repo.query!(
        "UPDATE #{table} SET #{col} = #{renamed(col, type)} WHERE #{col}::text ~ $1",
        [pattern, replacement],
        timeout: :infinity
      )

    %{column: "#{table}.#{col}", rows: n}
  end

  defp renamed(col, :text), do: "regexp_replace(#{col}, $1, $2, 'g')"
  defp renamed(col, :jsonb), do: "regexp_replace(#{col}::text, $1, $2, 'g')::jsonb"

  defp renamed(col, :array) do
    "ARRAY(SELECT v FROM unnest(#{col}) WITH ORDINALITY u(x, i), " <>
      "LATERAL (SELECT regexp_replace(x, $1, $2, 'g') v) r GROUP BY v ORDER BY min(i))"
  end

  # `law_id` follows the name, then `from`'s register record goes
  defp retire!(%{from: from, register: %{from: %{"id" => from_id}, to: %{"id" => to_id}}}) do
    for table <- @law_id,
        do: Repo.query!("UPDATE #{table} SET law_id = $1 WHERE law_id = $2", [to_id, from_id])

    Repo.query!("DELETE FROM uk_lrt WHERE name = $1", [from])
  end

  # the name, never a longer number that starts with it (UK_uksi_2004_14 in UK_uksi_2004_1490)
  defp pattern(name), do: "#{name}([^0-9]|$)"
  defp replacement(name), do: "#{name}\\1"
end
