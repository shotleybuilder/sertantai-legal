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

  `hash: :reach, entries: [files]` (stamp reach by function, 2026-12-04)
  narrows the digest, never `files/0`: only the functions the entry files'
  public functions reach within the stamp's files, read from the compiled
  code (`SourceVersion.Reach`), with the data files and lock entries as
  before. An edit to a function the stage never runs then stales nothing
  (`Store.counts/0`, used by the label switch alone, staled 1,250 builds).
  Worked out at run time (it needs the compiled modules) and cached per
  compiled stamp; `legacy/0` keeps the `:code` digest of the same files
  for `mix lat.restamp`.

  `deps: ~w(sweet_xml)` adds only those dependencies' `mix.lock` entries,
  not the whole lock: another dependency's bump leaves the version as it is
  (run time 2026-10-26: `ChangeVocabulary.Version` hashed all of `mix.lock`).
  """

  alias SertantaiLegal.Scraper.SourceVersion.Reach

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

  @doc """
  A `hash: :reach` stamp's version: its entry files' reach by function
  (`reach/1`), the data files by bytes and the named deps' lock entries.
  Cached per compiled stamp (its module's md5 moves with any edit to its
  files' code).
  """
  @spec reach_version(module()) :: String.t()
  def reach_version(stamp) do
    key = {__MODULE__, stamp, stamp.module_info(:md5)}

    case :persistent_term.get(key, nil) do
      nil ->
        {index, result} = reach(stamp)
        {files, _entries, deps} = stamp.__reach__()
        v = Reach.digest(index, result, extra(files, deps))
        :persistent_term.put(key, v)
        v

      v ->
        v
    end
  end

  @doc "A `hash: :reach` stamp's index and reach (`mix lat.stamps --reach`)."
  @spec reach(module()) :: {Reach.t(), Reach.result()}
  def reach(stamp) do
    {files, entries, _deps} = stamp.__reach__()
    by_file = modules_by_file()
    scope = Enum.flat_map(files, &Map.get(by_file, &1, []))
    index = Reach.index(for m <- scope, do: {m, object_code(m)})
    {index, Reach.reach(index, Enum.flat_map(entries, &Map.get(by_file, &1, [])), scope)}
  end

  defp object_code(mod) do
    {^mod, bin, _} = :code.get_object_code(mod)
    bin
  end

  defp modules_by_file do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)
    Enum.group_by(mods, &source_file/1)
  end

  @doc "A compiled module's source file, relative to the backend root."
  @spec source_file(module()) :: String.t()
  def source_file(mod),
    do: mod.module_info(:compile)[:source] |> to_string() |> Path.relative_to(@root)

  # the data files by bytes, the named deps' lock entries
  defp extra(files, deps) do
    data = for f <- files, Path.extname(f) not in [".ex", ".exs"], do: {f, File.read!(path(f))}

    case deps do
      [] -> data
      deps -> data ++ lock_entries(File.read!(path("mix.lock")), deps)
    end
  end

  @doc "The absolute path of a backend-relative file."
  @spec path(String.t()) :: String.t()
  def path(file), do: Path.join(@root, file)

  defmacro __using__(opts) do
    quote bind_quoted: [
            patterns: Keyword.fetch!(opts, :patterns),
            except: Keyword.get(opts, :except, []),
            deps: Keyword.get(opts, :deps, []),
            hash: Keyword.get(opts, :hash, :text),
            entries: Keyword.get(opts, :entries, [])
          ] do
      @source_patterns patterns
      @source_except except
      @source_files SertantaiLegal.Scraper.SourceVersion.files(patterns, except)
      for f <- @source_files,
          do: @external_resource(SertantaiLegal.Scraper.SourceVersion.path(f))

      if deps != [],
        do: @external_resource(SertantaiLegal.Scraper.SourceVersion.path("mix.lock"))

      @source_deps deps
      @source_entries entries

      if hash == :reach do
        @source_legacy SertantaiLegal.Scraper.SourceVersion.of_files(@source_files, deps, :code)

        @doc "The version of the code this stage runs: its entry files' reach, by function."
        @spec current() :: String.t()
        def current, do: SertantaiLegal.Scraper.SourceVersion.reach_version(__MODULE__)

        @doc "The `:code` digest of the same files: what stamps stored before reach (`mix lat.restamp`)."
        @spec legacy() :: String.t()
        def legacy, do: @source_legacy

        @doc "The entry files, relative to the backend root."
        @spec entries() :: [String.t()]
        def entries, do: @source_entries

        @doc false
        def __reach__, do: {@source_files, @source_entries, @source_deps}
      else
        @source_version SertantaiLegal.Scraper.SourceVersion.of_files(@source_files, deps, hash)

        @doc "The version this build was compiled from."
        @spec current() :: String.t()
        def current, do: @source_version
      end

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
