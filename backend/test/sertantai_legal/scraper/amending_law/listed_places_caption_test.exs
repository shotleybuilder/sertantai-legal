defmodule SertantaiLegal.Scraper.AmendingLaw.ListedPlacesCaptionTest do
  @moduledoc """
  The caption pattern removes the same brackets as before it was made
  unambiguous (Round 4: Making laws, 2026-12-03: the old form backtracked
  past PCRE's match limit on a long unclosed bracket, SystemLimitError).
  The old pattern is kept verbatim and both are run over a grid of words.
  """
  use ExUnit.Case, async: true

  alias SertantaiLegal.Scraper.AmendingLaw.ListedPlaces

  # `@caption` before 2026-12-03, verbatim
  @before ~r/\((?:[^()]|\([^()]*\))*\s(?:[^()]|\([^()]*\))*\)/u

  @pieces [
    "(",
    ")",
    " ",
    "a",
    "(a)",
    "(a b)",
    "((x y))",
    " ",
    "\n",
    "para",
    "(3)",
    "provisions listed in paragraph (a)",
    "“q”"
  ]

  test "the same words as before over every three-piece string" do
    for a <- @pieces, b <- @pieces, c <- @pieces, d <- ["", ")", " (z w) "] do
      words = a <> b <> c <> d
      assert ListedPlaces.uncaptioned(words) == String.replace(words, @before, ""), inspect(words)
    end
  end

  test "the same words as before on a caption and its neighbours" do
    words =
      "In section 47(b) (which provide for the provisions mentioned in paragraph (a) to be piloted (in part)) omit (c)"

    assert ListedPlaces.uncaptioned(words) == String.replace(words, @before, "")
    assert ListedPlaces.uncaptioned(words) == "In section 47(b)  omit (c)"
  end

  test "a long unclosed bracket completes (the old form hit the match limit)" do
    words = "(" <> String.duplicate("a (b) c ", 4_000)
    assert_raise SystemLimitError, fn -> String.replace(words, @before, "") end
    assert ListedPlaces.uncaptioned(words) == words
  end
end
