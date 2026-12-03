defmodule Mix.Tasks.Legal.MergeDuplicates do
  @shortdoc "Merge laws held under two register names (dry run by default)"
  @moduledoc """
  Merges each law held twice into the name legislation.gov.uk gives it
  (`SertantaiLegal.Legal.DuplicateLaw`): today the Welsh SIs the Enhesa
  import held as `UK_uksi_…` beside their `UK_wsi_…` records.

      mix legal.merge_duplicates                          # dry run: every pair, writes nothing
      mix legal.merge_duplicates --pairs FROM:TO,FROM:TO  # only these pairs
      mix legal.merge_duplicates --apply                  # merge (restore point first; Jason's go)

  The dry run prints, per pair, the rows each table drops as doubled, the
  references renamed, and both register records (family, live, making). A
  restore point of the tables it writes is taken first, on the NAS
  (`nas-backup.sh --tables … --tag`).
  """
  use Mix.Task

  alias SertantaiLegal.Legal.DuplicateLaw

  @impl Mix.Task
  def run(args) do
    {opts, _, _} = OptionParser.parse(args, strict: [pairs: :string, apply: :boolean])
    Mix.Task.run("app.start")
    Logger.configure(level: :warning)

    pairs = pairs(opts[:pairs])

    Mix.shell().info(
      "#{length(pairs)} pairs#{if opts[:apply], do: ": merging", else: " (dry run)"}\n"
    )

    plan = if opts[:apply], do: DuplicateLaw.merge!(pairs), else: DuplicateLaw.plan(pairs)
    Enum.each(plan.pairs, &report/1)

    renamed = for %{column: c, rows: n} <- plan.renames, n > 0, do: "  #{c}: #{n}"

    Mix.shell().info(
      Enum.join(["rows naming a from law, renamed unless dropped above:" | renamed], "\n")
    )
  end

  defp pairs(nil), do: DuplicateLaw.welsh_pairs()

  defp pairs(given) do
    for pair <- String.split(given, ",", trim: true) do
      [from, to] = String.split(pair, ":")
      {from, to}
    end
  end

  defp report(plan) do
    shell = Mix.shell()
    shell.info("#{plan.from} → #{plan.to}")
    shell.info("  register: #{register(plan.register.from)} | #{register(plan.register.to)}")

    for %{table: t, from: f, to: n, drop: d} <- plan.drops,
        f > 0,
        do: shell.info("  #{t}: #{f} held, #{n} under #{plan.to}, #{d} dropped as doubled")

    shell.info("")
  end

  defp register(nil), do: "not held"

  defp register(r),
    do: "#{r["family"]}, #{r["live"]}, making #{inspect(r["is_making"])}"
end
