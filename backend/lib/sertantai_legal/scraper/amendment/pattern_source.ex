defmodule SertantaiLegal.Scraper.Amendment.PatternSource do
  @moduledoc """
  What the amendment catalogue reads (CV-S06): for the laws of a family
  (or listed), each amending law and, per law it amends, the provisions
  the read pass reads — the amendment notes' pointers and the changes
  feed's text effects' affecting provisions, deduplicated
  (`Amendment.ReadPass`'s pointers, here per amended law). Reads the
  database and the stored feed pages only.
  """

  alias SertantaiLegal.Repo
  alias SertantaiLegal.Scraper.AmendingLaw.Pointer
  alias SertantaiLegal.Scraper.Amendment.{ReadLaw, TextEffect}
  alias SertantaiLegal.Scraper.ChangeVocabulary.Rounds
  alias SertantaiLegal.Scraper.LatStagedParser

  @doc """
  The LAT laws of a family or a round, scoped by `family_filter/2`.
  """
  @spec family_laws(String.t()) :: [String.t()]
  def family_laws(family) do
    {where, params} = family_filter("family", family)

    Repo.query!(
      """
      SELECT name FROM uk_lrt WHERE #{where}
        AND name IN (SELECT DISTINCT law_name FROM legal_articles) ORDER BY name
      """,
      params
    ).rows
    |> List.flatten()
  end

  @doc """
  The one family scope (Tooling: round scope): an SQL condition on
  `column`, with its parameters as `$1`, matching exactly the register
  families `family` means (`Rounds.resolve/2`: a round's, the one named, or
  the one whose name contains it), the display marker dropped. Raises when
  the name is in several families or none. A round kept to an
  organisation's register (`Rounds.register/1`) adds its laws as `$2`.
  Reads the register's family names; `family_filter/3` is the pure form.
  """
  @spec family_filter(String.t(), String.t()) :: {String.t(), [term()]}
  def family_filter(column, family), do: family_filter(column, family, register_families())

  @doc "`family_filter/2` over the given register family names. Pure."
  @spec family_filter(String.t(), String.t(), [String.t()]) :: {String.t(), [term()]}
  def family_filter(column, family, register_families) do
    case Rounds.resolve(family, register_families) do
      {:ok, names} ->
        {"regexp_replace(#{column}, '^[^[:alnum:]]+', '') = ANY($1)", [names]}
        |> with_register(column, Rounds.register(family))

      {:error, message} ->
        raise ArgumentError, message
    end
  end

  # a round kept to an organisation's register (Round 4: Sources, Decision
  # 1): the law name column beside `column` ("r.family" → "r.name")
  defp with_register(filter, _column, nil), do: filter

  defp with_register({sql, params}, column, org) do
    name = String.replace_suffix(column, "family", "name")

    {sql <>
       " AND #{name} IN (SELECT law_name FROM org_applicabilities WHERE organization_id = $2)",
     params ++ [Ecto.UUID.dump!(org)]}
  end

  defp register_families do
    Repo.query!("SELECT DISTINCT family FROM uk_lrt WHERE family IS NOT NULL").rows
    |> List.flatten()
  end

  @doc "Amending law → amended law → the pointers read, for `laws`."
  @spec pointers([String.t()]) :: %{String.t() => %{String.t() => [Pointer.ref()]}}
  def pointers(laws) do
    laws
    |> Enum.flat_map(&law_pointers/1)
    |> Enum.group_by(&elem(&1, 0), &Tuple.delete_at(&1, 0))
    |> Map.new(fn {amending, rows} ->
      {amending,
       rows
       |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
       |> Map.new(fn {law, refs} -> {law, refs |> List.flatten() |> Enum.uniq()} end)}
    end)
  end

  defp law_pointers(law) do
    notes =
      Repo.query!(
        """
        SELECT DISTINCT coalesce(citation_law, changed_by) FROM amendment_annotations
        WHERE code_type = 'amendment' AND law_name = $1
          AND coalesce(citation_law, changed_by) ~ '^UK_'
        """,
        [law]
      ).rows
      |> List.flatten()
      |> Enum.map(fn a -> {a, law, ReadLaw.note_refs(a, ReadLaw.notes(a, law))} end)

    feed =
      for e <- LatStagedParser.law_effects(law, store: :only) || [],
          is_binary(e.affecting) and e.affecting =~ ~r/^UK_/,
          TextEffect.text_effect?(e),
          do: {e.affecting, law, Pointer.refs_in(e.affecting_provisions)}

    notes ++ feed
  end
end
