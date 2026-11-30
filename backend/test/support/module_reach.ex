defmodule SertantaiLegal.ModuleReach do
  @moduledoc """
  The app's source files a set of files reaches, followed through module
  references in the compiled code (the version-coverage and census
  independence tests). Files in `stop` are boundaries: reached, never
  followed.
  """

  @doc "Every `lib/` file `files` reach, the files themselves included; `stop` files are not followed."
  @spec reach([String.t()], [String.t()]) :: MapSet.t(String.t())
  def reach(files, stop \\ []) do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)
    # each module's source worked out once: a lookup per reference queued on
    # the file server and timed out under the full suite's load
    cwd = File.cwd!()
    # plain maps inside the walk: a MapSet carried through the recursion
    # trips Dialyzer's opaque-type check (call_without_opaque)
    sources = Map.new(mods, &{&1, source(&1, cwd)})
    by_file = Enum.group_by(mods, &sources[&1])
    files |> walk(%{}, by_file, {sources, stop}) |> Map.keys() |> MapSet.new()
  end

  @doc "A module's source file, relative to `cwd` (the working directory by default)."
  @spec source(module(), String.t()) :: String.t()
  def source(mod, cwd \\ File.cwd!()),
    do: mod.module_info(:compile)[:source] |> to_string() |> Path.relative_to(cwd)

  defp walk([], seen, _by_file, _ctx), do: seen

  defp walk([f | rest], seen, by_file, {sources, stop} = ctx) do
    # a file is followed through every module it defines (#212)
    case {Map.has_key?(seen, f) or f in stop, by_file[f]} do
      {false, file_mods} when file_mods != nil ->
        refs = Enum.flat_map(file_mods, &refs(&1, sources))
        walk(refs ++ rest, Map.put(seen, f, true), by_file, ctx)

      _ ->
        walk(rest, seen, by_file, ctx)
    end
  end

  # the app modules' files a module's compiled code names
  defp refs(mod, sources) do
    {:ok, {_, [atoms: atoms]}} = :beam_lib.chunks(:code.which(mod), [:atoms])

    for {_, a} <- atoms,
        f = sources[a],
        f != nil,
        String.starts_with?(f, "lib/"),
        do: f
  end
end
