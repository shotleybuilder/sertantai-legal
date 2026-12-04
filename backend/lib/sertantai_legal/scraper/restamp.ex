defmodule SertantaiLegal.Scraper.Restamp do
  @moduledoc """
  The one translation of stored stamps when a stamp's method changes
  (stamp reach by function, 2026-12-04): a stored value is rewritten only
  where it provably names the same code as the stamp's value now. Pure:
  file contents come from reader functions (`Restamp.Git` reads them at a
  revision).

  - A reach stamp (and `LabelVersion`, on `:text`, whose list holds the
    stamps' own modules): the stores hold the `:code` digest of its files at the
    base revision (the commit before the reach work). That value becomes
    the stamp's value now only when none of its files' code changed since,
    other than the stamps' own modules (`pipeline_plan/4`). Any other
    stored value was already stale and stays.
  - `ParserVersion`: its old value hashed every byte of `mix.lock`; its new
    one only the parser's deps' entries. Each revision of its history gives
    an old and a new value; a stored old value becomes the new value now
    when every revision giving it gives today's new value
    (`parser_plan/2`).
  """

  alias SertantaiLegal.Scraper.SourceVersion

  @typedoc "A file's content at some revision, or nil when it did not exist there."
  @type reader :: (String.t() -> String.t() | nil)

  @typedoc "Stored value → the value it becomes."
  @type plan :: %{String.t() => String.t()}

  @doc """
  The `:code` digest of `files` with `deps`' lock entries as `read` gives
  them (what `SourceVersion.of_files(files, deps, :code)` gave then); nil
  when a file is missing.
  """
  @spec code_digest([String.t()], [String.t()], reader()) :: String.t() | nil
  def code_digest(files, deps, read), do: digest(files, deps, read, :code)

  @doc "The `:text` digest of `files` (every byte) with `deps`' lock entries; nil when a file is missing."
  @spec text_digest([String.t()], [String.t()], reader()) :: String.t() | nil
  def text_digest(files, deps, read), do: digest(files, deps, read, :text)

  defp digest(files, deps, read, hash) do
    contents = Enum.map(files, &{&1, read.(&1)})

    if Enum.any?(contents, &is_nil(elem(&1, 1))) do
      nil
    else
      pairs = for {f, c} <- contents, do: {f, content(f, c, hash)}
      SourceVersion.digest(pairs ++ lock(deps, read))
    end
  end

  defp content(f, c, :code), do: if(code?(f), do: SourceVersion.code(c), else: c)
  defp content(_f, c, :text), do: c

  defp code?(f), do: Path.extname(f) in [".ex", ".exs"]

  defp lock([], _read), do: []
  defp lock(deps, read), do: SourceVersion.lock_entries(read.("mix.lock") || "", deps)

  @doc """
  A stamp's translation from the base. `files` and `deps` are its list;
  `own` the stamps' own module files (their `use` options moved, nothing
  else); `base` and `now` read the files at the base revision and today;
  `hash` the stamp's method then (`:code`, or `:text` for a stamp left on
  it that lists the stamps' own files, `LabelVersion`). Gives
  `{:ok, %{old => current}}`, or `{:changed, files}` naming the files that
  moved since the base (then nothing is translated).
  """
  @spec pipeline_plan(
          {[String.t()], [String.t()]},
          [String.t()],
          {reader(), reader()},
          String.t(),
          :code | :text
        ) :: {:ok, plan()} | {:changed, [String.t()]}
  def pipeline_plan({files, deps}, own, {base, now}, current, hash \\ :code) do
    case changed(files -- own, deps, {base, now}, hash) do
      [] -> {:ok, %{digest(files, deps, base, hash) => current}}
      changed -> {:changed, changed}
    end
  end

  defp changed(files, deps, {base, now}, hash) do
    moved = for f <- files, content(f, base.(f), hash) != content(f, now.(f), hash), do: f
    if lock(deps, base) == lock(deps, now), do: moved, else: moved ++ ["mix.lock"]
  end

  @doc """
  The parser stamp's translation from its history: `{old, new}` per
  revision (old method, new method). An old value is translated to `now`
  when every revision giving it gives `now` as its new value.
  """
  @spec parser_plan([{String.t() | nil, String.t() | nil}], String.t()) :: plan()
  def parser_plan(history, now) do
    history
    |> Enum.reject(fn {old, new} -> is_nil(old) or is_nil(new) end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.filter(fn {_old, news} -> Enum.uniq(news) == [now] end)
    |> Map.new(fn {old, _} -> {old, now} end)
  end

  @doc "The `patterns: ~w(...)` (or `@patterns ~w(...)`) a stamp module's source names (empty when none)."
  @spec patterns(String.t()) :: [String.t()]
  def patterns(source) do
    case Regex.run(~r/(?:patterns:|@patterns)\s*~w\(([^)]*)\)/, source) do
      [_, words] -> String.split(words)
      nil -> []
    end
  end

  @doc "A glob (`*` within one path segment) as a matcher of backend-relative paths."
  @spec glob(String.t()) :: (String.t() -> boolean())
  def glob(pattern) do
    re =
      pattern
      |> String.split("*")
      |> Enum.map_join("[^/]*", &Regex.escape/1)
      |> then(&Regex.compile!("\\A" <> &1 <> "\\z"))

    &Regex.match?(re, &1)
  end
end
