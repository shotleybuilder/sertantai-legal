defmodule SertantaiLegal.Scraper.SourceVersion do
  @moduledoc """
  A compile-time version of a set of source files (lat-refactor LR-25): a
  12-hex hash of each file's path and content. Used by `ParserVersion` (what
  a parse's output depends on) and `LabelVersion` (what a law's register and
  timeline depend on), so stored output made by older code shows as stale.

      use SertantaiLegal.Scraper.SourceVersion,
        patterns: ~w(lib/sertantai_legal/scraper/lat_parser.ex mix.lock)

  defines `current/0`, `files/0` and `fresh?/0`. Patterns are globs
  relative to the backend root; each matched file is an
  `@external_resource`, so an edit recompiles the module. Any edit,
  whitespace included, changes the version. A file added or removed under a
  pattern recompiles it too (`__mix_recompile__?/0`): the list is fixed at
  compile time, so a new file was missed until something else recompiled
  the module (#193: `Extent.ReadVersion` missed four files).

  `hash: :code` (#218, Jason 2026-12-02: the LAT Change Pipeline's
  stamps) hashes each `.ex` file by the code it compiles (`code/1`): its
  quoted form without `@doc`, `@moduledoc`, `@typedoc`, `@spec`, `@type`,
  `@typep`, `@opaque`, `@callback`, comments, layout or line numbers. A
  doc, type or comment edit then stales nothing (a type-only edit in
  `law_start.ex` staled every build; a doc edit to the shared
  `amending_law/doc.ex` every commencement and extent read). The default,
  `:text`, keeps every byte (`ParserVersion`, `LabelVersion`). Other files
  (data, `mix.lock`) are hashed by their bytes either way.

  `deps: ~w(sweet_xml)` adds only those dependencies' `mix.lock` entries,
  not the whole lock: another dependency's bump leaves the version as it is
  (run time 2026-10-26: `ChangeVocabulary.Version` hashed all of `mix.lock`).
  """

  @root Path.expand("../../..", __DIR__)

  @doc "A 12-hex digest of `{path, content}` pairs, independent of their order."
  @spec digest([{String.t(), String.t()}]) :: String.t()
  def digest(pairs) do
    pairs
    |> Enum.sort()
    |> Enum.map(fn {path, content} -> [path, 0, content, 0] end)
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
    |> binary_part(0, 12)
  end

  @doc "The files matched by `patterns`, less those in `except`, relative to the backend root, sorted."
  @spec files([String.t()], [String.t()]) :: [String.t()]
  def files(patterns, except \\ []) do
    patterns
    |> Enum.flat_map(&Path.wildcard(Path.join(@root, &1)))
    |> Enum.map(&Path.relative_to(&1, @root))
    |> Enum.reject(&(&1 in except))
    |> Enum.sort()
  end

  @doc "The digest of `files` as they are on disk."
  @spec of_files([String.t()]) :: String.t()
  def of_files(files), do: of_files(files, [], :text)

  @doc """
  The code an Elixir source compiles, as a binary: its quoted form with
  docs, specs, types and line metadata stripped (comments and layout never
  reach it). What `hash: :code` hashes.
  """
  @spec code(String.t()) :: binary()
  def code(source) do
    source
    |> Code.string_to_quoted!()
    |> Macro.postwalk(&strip/1)
    |> :erlang.term_to_binary([:deterministic])
  end

  @stripped ~w(doc moduledoc typedoc spec type typep opaque callback macrocallback)a

  # children first: a stripped attribute is dropped from its block; every
  # node loses its metadata
  defp strip({:@, _, [{name, _, _}]}) when name in @stripped, do: :__stripped__

  defp strip({:__block__, _, items}) do
    case Enum.reject(items, &(&1 == :__stripped__)) do
      [one] -> one
      kept -> {:__block__, [], kept}
    end
  end

  defp strip({form, meta, args}) when is_list(meta), do: {form, [], args}
  defp strip(other), do: other

  @doc """
  The named dependencies' entries in a `mix.lock` text, as
  `{"mix.lock#dep", entry}` pairs (sorted by dep) for `digest/1`.
  """
  @spec lock_entries(String.t(), [String.t()]) :: [{String.t(), String.t()}]
  def lock_entries(lock, deps) do
    for line <- String.split(lock, "\n"),
        [_, dep] <- [Regex.run(~r/^\s*"([a-z0-9_]+)":/, line)],
        dep in deps,
        do: {"mix.lock#" <> dep, String.trim(line)}
  end

  @doc "The digest of `files` as on disk, with the named deps' lock entries."
  @spec of_files([String.t()], [String.t()]) :: String.t()
  def of_files(files, deps), do: of_files(files, deps, :text)

  @doc """
  The digest of `files` as on disk, hashed by `:text` (every byte) or
  `:code` (an `.ex` file's code, `code/1`), with the named deps' lock
  entries.
  """
  @spec of_files([String.t()], [String.t()], :text | :code) :: String.t()
  def of_files(files, deps, hash) do
    pairs = Enum.map(files, &{&1, content(&1, hash)})

    case deps do
      [] -> digest(pairs)
      deps -> digest(pairs ++ lock_entries(File.read!(Path.join(@root, "mix.lock")), deps))
    end
  end

  defp content(file, :code) do
    text = File.read!(Path.join(@root, file))
    if Path.extname(file) in [".ex", ".exs"], do: code(text), else: text
  end

  defp content(file, :text), do: File.read!(Path.join(@root, file))

  @doc "The absolute path of a backend-relative file."
  @spec path(String.t()) :: String.t()
  def path(file), do: Path.join(@root, file)

  defmacro __using__(opts) do
    quote bind_quoted: [
            patterns: Keyword.fetch!(opts, :patterns),
            except: Keyword.get(opts, :except, []),
            deps: Keyword.get(opts, :deps, []),
            hash: Keyword.get(opts, :hash, :text)
          ] do
      @source_patterns patterns
      @source_except except
      @source_files SertantaiLegal.Scraper.SourceVersion.files(patterns, except)
      for f <- @source_files,
          do: @external_resource(SertantaiLegal.Scraper.SourceVersion.path(f))

      if deps != [],
        do: @external_resource(SertantaiLegal.Scraper.SourceVersion.path("mix.lock"))

      @source_version SertantaiLegal.Scraper.SourceVersion.of_files(@source_files, deps, hash)

      @doc "The version this build was compiled from."
      @spec current() :: String.t()
      def current, do: @source_version

      @doc "The files the version covers, relative to the backend root."
      @spec files() :: [String.t()]
      def files, do: @source_files

      @doc "True when the patterns match the files compiled in: none added or removed since."
      @spec fresh?() :: boolean()
      def fresh?,
        do:
          SertantaiLegal.Scraper.SourceVersion.files(@source_patterns, @source_except) ==
            @source_files

      @doc false
      def __mix_recompile__?, do: not fresh?()
    end
  end
end
