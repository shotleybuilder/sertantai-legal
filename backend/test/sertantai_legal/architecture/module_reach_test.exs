defmodule SertantaiLegal.ModuleReachTest do
  @moduledoc """
  `ModuleReach` follows every module a file defines (#212: it followed only
  the last, so a stamp missed what the file's other modules reach).
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.ModuleReach

  test "every module in a file is followed, not only the last" do
    {:ok, mods} = :application.get_key(:sertantai_legal, :modules)
    known = MapSet.new(mods)
    cwd = File.cwd!()

    by_file =
      mods
      |> Enum.group_by(&ModuleReach.source(&1, cwd))
      |> Enum.filter(fn {f, ms} -> String.starts_with?(f, "lib/") and length(ms) > 1 end)

    assert by_file != []

    missed =
      for {file, ms} <- by_file,
          reach = ModuleReach.reach([file]),
          m <- ms,
          f <- direct_files(m, known, cwd),
          not MapSet.member?(reach, f),
          do: {file, inspect(m), f}

    assert missed == []
  end

  defp direct_files(mod, known, cwd) do
    {:ok, {_, [atoms: atoms]}} = :beam_lib.chunks(:code.which(mod), [:atoms])

    for {_, a} <- atoms,
        MapSet.member?(known, a),
        f = ModuleReach.source(a, cwd),
        String.starts_with?(f, "lib/"),
        uniq: true,
        do: f
  end
end
