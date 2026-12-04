defmodule Mix.Tasks.Lat.Stamps do
  @moduledoc """
  The pipeline stamps' reach by function (stamp reach by function,
  2026-12-04): for each `hash: :reach` stamp, its entry files, how many of
  its files' functions its stage reaches, the calls that fell back to every
  function (none expected), and the files in its list none of whose
  functions are reached (named in the session with a reason). Read-only.

      mix lat.stamps --reach
      mix lat.stamps --reach --stamp SertantaiLegal.Scraper.ChangeVocabulary.Version
      mix lat.stamps --reach --list     # also every reached function
  """
  use Mix.Task

  alias SertantaiLegal.Scraper.SourceVersion

  @shortdoc "The pipeline stamps' reach by function (read-only)"

  @impl Mix.Task
  def run(args) do
    {opts, _, _} =
      OptionParser.parse(args, strict: [reach: :boolean, stamp: :string, list: :boolean])

    opts[:reach] || Mix.raise("usage: mix lat.stamps --reach [--stamp M] [--list]")
    Mix.Task.run("compile")

    for stamp <- stamps(opts[:stamp]), do: report(stamp, opts[:list])
  end

  @doc "Every compiled stamp with `hash: :reach`, or the one named."
  @spec stamps(String.t() | nil) :: [module()]
  def stamps(nil) do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)
    mods |> Enum.filter(&reach?/1) |> Enum.sort()
  end

  def stamps(name), do: [Module.concat([name])]

  defp reach?(m), do: Code.ensure_loaded?(m) and function_exported?(m, :__reach__, 0)

  defp report(stamp, list?) do
    {index, r} = SourceVersion.reach(stamp)
    {files, entries, _deps} = stamp.__reach__()
    reached = MapSet.new(r.reached, &SourceVersion.source_file(elem(&1, 0)))
    total = map_size(index.functions)
    shell = Mix.shell()

    shell.info("\n#{inspect(stamp)}  #{stamp.current()}  (legacy #{stamp.legacy()})")
    shell.info("  entries: #{Enum.join(entries, ", ")}")
    shell.info("  functions reached: #{length(r.reached)} of #{total}; fallback: #{r.fallback}")
    for {mfa, d} <- r.dynamic, do: shell.info("  dynamic call in #{inspect(mfa)}: #{inspect(d)}")

    for f <- files,
        Path.extname(f) == ".ex",
        not MapSet.member?(reached, f),
        do: shell.info("  no function reached: #{f}")

    if list?, do: for(mfa <- r.reached, do: shell.info("    #{inspect(mfa)}"))
  end
end
