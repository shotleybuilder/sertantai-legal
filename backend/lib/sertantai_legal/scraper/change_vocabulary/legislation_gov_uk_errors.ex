defmodule SertantaiLegal.Scraper.ChangeVocabulary.LegislationGovUkErrors do
  @moduledoc """
  legislation.gov.uk's proven errors (Waste, Water and Climate: Evidence,
  Decision 1, Jason 2026-11-29): where the law's own words prove its
  operation, level, date or extent wrong, the law's value stands over
  legislation.gov.uk's (`Evidence.rules/1`). One register,
  `test/fixtures/evidence/legislation_gov_uk_errors.json`, keyed
  "LAW target attribute", each entry its proof in the law's words. A law's
  entries are a per-law build input (`Store.Inputs`), never the build-wide
  version: an entry stales only its own law (the Merge retrospective, #210).
  An own commencement's proven feed error stays in
  `commencement_check/feed_errors.json`.
  """

  @path "test/fixtures/evidence/legislation_gov_uk_errors.json"
  @attributes ~w(operation level date extent)

  @doc "The register's path."
  @spec path() :: String.t()
  def path, do: @path

  @doc "`law`'s entries in the stored register, as `{target, attribute}`."
  @spec for_law(String.t()) :: MapSet.t()
  def for_law(law), do: of(read(), law)

  @doc "`law`'s entries in `register` (key → proof), as `{target, attribute}`."
  @spec of(%{String.t() => String.t()}, String.t()) :: MapSet.t()
  def of(register, law) do
    prefix = law <> " "

    for key <- Map.keys(register),
        String.starts_with?(key, prefix),
        {target, attribute} = split(String.replace_prefix(key, prefix, "")),
        attribute in @attributes,
        into: MapSet.new(),
        do: {target, String.to_existing_atom(attribute)}
  end

  @doc "A digest of `law`'s own entries and proofs (its build input)."
  @spec digest(%{String.t() => String.t()}, String.t()) :: String.t()
  def digest(register \\ read(), law) do
    prefix = law <> " "

    register
    |> Enum.filter(fn {k, _} -> String.starts_with?(k, prefix) end)
    |> Enum.sort()
    |> :erlang.term_to_binary()
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
  end

  # the attribute is the key's last word; the target the rest (it may hold
  # a space: "art.Article 23(4)")
  defp split(rest) do
    [attribute | target] = rest |> String.split(" ") |> Enum.reverse()
    {target |> Enum.reverse() |> Enum.join(" "), attribute}
  end

  defp read, do: @path |> File.read!() |> Jason.decode!()
end
