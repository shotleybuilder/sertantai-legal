defmodule Mix.Tasks.Lat.Restamp do
  @moduledoc """
  Translate the stored stamps once, after the stamps moved to reach by
  function and `ParserVersion` to its deps (stamp reach by function,
  2026-12-04). A stored value is rewritten only where it provably names the
  same code (`Restamp`); every other value stays, stale as it was.

      mix lat.restamp --dry-run                 # per stamp: values held, translated, left
      mix lat.restamp --base 930f9bae           # the write (Jason's go, restore point first)
      mix lat.restamp --dry-run --stamp SertantaiLegal.Scraper.ParserVersion

  `--base` is the commit before the reach work: the stores hold the `:code`
  digests of then. Caches keyed on a stamp are not translated: they go
  cold once.
  """
  use Mix.Task

  alias SertantaiLegal.Scraper.{LabelVersion, ParserVersion, Restamp, SourceVersion}
  alias SertantaiLegal.Scraper.Restamp.{Git, Stores}

  @shortdoc "Translate stored stamps to reach by function (dry run first)"

  # the parser stamp began on 2026-10-15 (LR-25; 49bb934d)
  @since "2026-10-14"
  @parser_deps ~w(sweet_xml jason)

  @impl Mix.Task
  def run(args) do
    {opts, _, _} =
      OptionParser.parse(args, strict: [dry_run: :boolean, base: :string, stamp: :string])

    base = opts[:base] || Mix.raise("--base <commit before the reach work> is required")
    Mix.Task.run("app.start")

    stamps = if s = opts[:stamp], do: [Module.concat([s])], else: Stores.stamps()

    for stamp <- stamps, do: stamp |> plan(base) |> apply_plan(stamp, opts[:dry_run])
  end

  @doc "The translation for `stamp` from `base`."
  @spec plan(module(), String.t()) :: {:ok, Restamp.plan()} | {:changed, [String.t()]}
  def plan(ParserVersion, _base) do
    # mix.lock too: the old method hashed all of it (7fe84048, the Ash bump)
    inputs =
      ParserVersion.patterns() ++ ~w(mix.lock lib/sertantai_legal/scraper/parser_version.ex)

    history = for rev <- Git.revisions(inputs, @since), do: parser_values(rev)
    {:ok, Restamp.parser_plan(history, ParserVersion.current())}
  end

  def plan(LabelVersion, base) do
    readers = {Git.reader(base), Git.disk()}

    Restamp.pipeline_plan(
      {LabelVersion.files(), []},
      own(),
      readers,
      LabelVersion.current(),
      :text
    )
  end

  def plan(stamp, base) do
    {files, _entries, deps} = stamp.__reach__()
    Restamp.pipeline_plan({files, deps}, own(), {Git.reader(base), Git.disk()}, stamp.current())
  end

  defp own, do: Enum.map(reach_stamps(), &SourceVersion.source_file/1)

  # the old method (every byte, all of mix.lock) and the new (the deps'
  # entries) at `rev`, over the patterns the stamp named there
  defp parser_values(rev) do
    read = Git.reader(rev)
    patterns = Restamp.patterns(read.("lib/sertantai_legal/scraper/parser_version.ex") || "")
    parser_values(rev, read, patterns)
  end

  # before the stamp existed: no value
  defp parser_values(_rev, _read, []), do: {nil, nil}

  defp parser_values(rev, read, patterns) do
    files = Enum.filter(Git.files(rev), fn f -> Enum.any?(patterns, &Restamp.glob(&1).(f)) end)

    {Restamp.text_digest(files, [], read),
     Restamp.text_digest(files -- ["mix.lock"], @parser_deps, read)}
  end

  defp reach_stamps, do: Mix.Tasks.Lat.Stamps.stamps(nil)

  defp apply_plan({:changed, files}, stamp, _dry?) do
    Mix.shell().error(
      "#{inspect(stamp)}: code changed since the base, nothing translated: #{Enum.join(files, ", ")}"
    )
  end

  defp apply_plan({:ok, plan}, stamp, dry?) do
    Mix.shell().info("\n#{inspect(stamp)}  now #{stamp.current()}")
    for store <- Stores.of(stamp), do: apply_store(store, plan, dry?)
  end

  defp apply_store(store, plan, dry?) do
    held = Stores.values(store)
    moved = Map.take(held, Map.keys(plan))
    done = if dry?, do: Enum.sum(Map.values(moved)), else: rewrite(store, moved, plan)

    Mix.shell().info(
      "  #{inspect(store)}: #{map_size(held)} values held; #{map_size(moved)} translated (#{done} rows); " <>
        "#{map_size(held) - map_size(moved)} left#{if dry?, do: " (dry run)", else: ""}"
    )
  end

  defp rewrite(store, moved, plan),
    do: Enum.sum(for {from, _} <- moved, do: Stores.rewrite(store, from, plan[from]))
end
