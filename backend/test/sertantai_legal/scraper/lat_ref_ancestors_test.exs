defmodule SertantaiLegal.Scraper.LatRefAncestorsTest do
  @moduledoc """
  `LatRef.ancestors/1` answers as it did before its regexes were guarded
  (Round 4 readiness, runs in hours, #219: the fold asks it of every
  change on every row). The old code is kept verbatim and both are run
  over a grid of ids: tags, disambiguators, brackets, odd forms.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.LatRef

  # `LatRef.ancestors/1` before 2026-12-03, verbatim
  defp before(section_id) do
    case Regex.run(~r/\A(.+?)(\[[^\]]*\])\z/, section_id) do
      [_, untagged, tag] ->
        levels = levels(undisambiguated(untagged))
        Enum.uniq([section_id | Enum.map(levels, &(&1 <> tag))] ++ levels)

      nil ->
        Enum.uniq([section_id | levels(undisambiguated(section_id))])
    end
  end

  defp levels(id) do
    case Regex.run(~r/\A(.+)\([^()]*\)\z/, id) do
      [_, parent] -> [id | levels(parent)]
      nil -> [id]
    end
  end

  defp undisambiguated(id), do: String.replace(id, ~r/(?<=[)0-9A-Za-z])n\d+\z/, "")

  @bases [
    "s.12",
    "reg.4",
    "art.Article 127P",
    "sch.2.para.3",
    "pt.II.ch.1",
    "s.1A",
    "x",
    "",
    "(a)",
    "s.",
    "s.(1)",
    "UK_x:s.12",
    "*",
    "pt.2",
    "s.12n",
    "s.12an3",
    "s.5)(",
    "s.n1"
  ]
  @brackets [
    "",
    "(1)",
    "(1)(a)",
    "(2A)(b)(iii)",
    "()",
    "(a)(b))",
    "(1",
    ")",
    "((e))",
    "(1)(",
    "(4B)(a)",
    "(i)(ii)"
  ]
  @disambiguators ["", "n1", "n12", "#2", "n", "na1"]
  @tags ["", "[E+W]", "[S]", "[E][S]", "[]", "[NI", "]", "[E+W](1)"]

  test "the same ancestors as before over the grid" do
    for b <- @bases, k <- @brackets, d <- @disambiguators, t <- @tags do
      id = b <> k <> d <> t
      assert LatRef.ancestors(id) == before(id), inspect(id)
    end
  end

  test "a row's levels, tagged then untagged" do
    assert LatRef.ancestors("s.33(2)(a)n1[E+W]") ==
             [
               "s.33(2)(a)n1[E+W]",
               "s.33(2)(a)[E+W]",
               "s.33(2)[E+W]",
               "s.33[E+W]",
               "s.33(2)(a)",
               "s.33(2)",
               "s.33"
             ]
  end
end
