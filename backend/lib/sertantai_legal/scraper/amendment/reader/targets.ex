defmodule SertantaiLegal.Scraper.Amendment.Reader.Targets do
  @moduledoc """
  An amending clause's targets (AR-03, AR-07; decomposed from
  `Amendment.Reader`, run time 2026-10-25): the provision numbers and
  brackets it names, the provisions its quote inserts or substitutes, and
  the rule they make. Pure; calls `Reader.Brackets` and `Reader.Clauses`
  only.
  """

  alias SertantaiLegal.Scraper.AmendingLaw.{ListedPlaces, Text}
  alias SertantaiLegal.Scraper.Amendment.Rule
  alias SertantaiLegal.Scraper.Amendment.Reader.{Brackets, Clauses}

  @typedoc "A clause as the reader scopes it (`Reader.LawNamed.scoped/4`): its text, brackets, numbers, and more."
  @type clause :: %{
          required(:text) => Text.t(),
          optional(:named) => [String.t()],
          optional(:numbers) => [String.t()],
          optional(atom()) => term()
        }

  @kind_words %{
    section: "sections?",
    regulation: "regulations?",
    article: "articles?",
    order: "articles?",
    rule: "rules?"
  }
  @at_bracket ~r/\b(?:after|before|for)\s+(?:sub-?sections?|(?:sub-?)?paragraphs?)\s+\(/iu

  @doc """
  The targets of a clause's quoted provisions (`text.inserted`) under its
  brackets (`named`) and provision numbers.
  """
  @spec quoted_targets(clause(), String.t()) :: [String.t()]
  def quoted_targets(%{text: text, named: named, numbers: numbers}, p) do
    cond do
      no_place?(text, numbers) ->
        []

      # a quote restating the provision's own number ("For regulation 3(1)
      # substitute— 3 (1) …": reg.3(1), never reg.3(3)(1) — NISR 2007/165
      # reg.3(3), NISR 2015/231 reg.2(4); Waste, Water and Climate
      # 2026-11-26)
      restated?(text, numbers) ->
        for [_ | rest] <- text.inserted,
            rest != [],
            uniq: true,
            do: Brackets.ref(p, [hd(numbers) | rest])

      # "For regulation 10 there shall be substituted— (1) … (2)(a) …": the
      # quote is the one provision named, from its paragraphs (SI 2000/1335
      # reg.16, read as regs.1–8: Maritime Safety 2026-11-06)
      body?(text, numbers) ->
        for path <- text.inserted, uniq: true, do: Brackets.ref(p, [hd(numbers) | path])

      # "For section 99 substitute— 99 …", "After section 47B insert— 47C":
      # the quote's numbers are sections, never nested in one (AR-07)
      sections_quoted?(text) ->
        for path <- text.inserted, provision_path?(path), uniq: true, do: Brackets.ref(p, path)

      true ->
        quoted_targets(text, named, numbers, p)
    end
  end

  # a quoted Schedule's paragraphs are its own, never the law's provisions
  # ("After the signature block, insert— SCHEDULE … 1 … 2": never arts.1, 2
  # — SI 2011/2937 art.23; Waste, Water and Climate 2026-11-26); a quote
  # placed at a bracket of a provision nothing names ("After sub-paragraph
  # (3), insert— (4)" under "Amendment of paragraph 30 of Part I of
  # Schedule 2"): its numbers are that place's, never provisions (NISR
  # 2006/280 reg.22(3))
  defp no_place?(text, numbers),
    do:
      text.quoted =~ ~r/^\s*SCHEDULE\b/u or
        (numbers == [] and Clauses.captionless(text).instruction =~ @at_bracket)

  defp quoted_targets(text, named, numbers, p) do
    anchor = subsection_anchor(text, numbers, p)

    for path <- text.inserted,
        t <- anchored_paths(path, anchor, named, numbers, p),
        uniq: true,
        do: t
  end

  # a quote placed at a subsection of the provision named, its numbers that
  # subsection's or grown from it, is that provision's subsections, though
  # they look grown from the provision's own number too ("In section 5B
  # (boundaries of power under section 5A) after subsection (5) insert— 5A
  # … 5B": s.5B(5A), s.5B(5B), never ss.5A, 5B — 2017 c.3 Sch.2 para 113;
  # Fire and OH&S 2026-11-15)
  # An EU Article's paragraph is named bare ("Article 3 is amended … After
  # paragraph 3 insert— 3A …": Article 3(3A), never Article 3A — SI
  # 2019/583 reg.4(2), SI 2019/758 Sch.1 para.2(4); Settle, 2026-11-28)
  @at_subsection ~r/\b(?:after|before|for)\s+(?:sub-?sections?|paragraphs?)\s+\((\d+[A-Z]*)\)/iu
  @at_eu_paragraph ~r/\b(?:after|before|for)\s+paragraphs?\s+(\d+[A-Za-z]*)\b(?!\s*\()/iu
  defp subsection_anchor(_text, [], _p), do: nil

  defp subsection_anchor(text, _numbers, p) do
    words = Clauses.captionless(text).instruction

    case Regex.run(@at_subsection, words, capture: :all_but_first) ||
           (p == "art" && Regex.run(@at_eu_paragraph, words, capture: :all_but_first)) do
      [n] -> n
      _ -> nil
    end
  end

  defp anchored_paths([top | _] = path, anchor, named, numbers, p) do
    if anchor != nil and (top == anchor or own_number?(top, [anchor])),
      do: nested_paths(path, named, numbers, p),
      else: quoted_paths(path, named, numbers, p)
  end

  # (and the quote goes on with the bracket named: "regulation 3(1)" →
  # "3 (1) …"; "For regulation 4(4) substitute— (4) (a) …" quotes
  # paragraph (4), never reg.4 restated — NISR 2000/87 reg.5)
  defp restated?(%Text{inserted: [_ | _] = paths} = text, [n]) do
    re = ~r/\b(?:sections?|regulations?|articles?|rules?)\s+#{Regex.escape(n)}\s*\(([^)]+)\)/iu

    with true <- Enum.all?(paths, &(hd(&1) == n)),
         [_, b] <- Regex.run(re, Clauses.captionless(text).instruction) do
      Enum.any?(paths, &match?([^n, ^b | _], &1))
    else
      _ -> false
    end
  end

  defp restated?(_text, _numbers), do: false

  # a substitution of one whole provision whose quote numbers none of its
  # tops as it, nor grown from it
  # — only for the number named exactly ("For Article 15a substitute— 1.
  # 2." is never art.15's), and a quote starting at (1) or (a) ("for
  # regulation 45 and its chapeau, substitute— 80 …" is never reg.45(80));
  # Amending-law reader: parked bugs, 2026-11-10
  @body_for ~r/\bfor\s+(?:the\s+)?(?:section|regulation|article|rule)\s+(\d+[A-Za-z]*)\b(?!\s*\()/iu
  defp body?(%Text{inserted: [[first | _] | _] = paths} = text, [n]) do
    not String.contains?(n, "..") and first in ["1", "a"] and
      Regex.run(@body_for, Clauses.captionless(text).instruction, capture: :all_but_first) == [n] and
      Enum.all?(paths, fn [top | _] -> top != n and not own_number?(top, [n]) end)
  end

  defp body?(_text, _numbers), do: false

  @doc """
  A quoted path's targets: - a provision of its own when no provision is
  named to hold it, or its   number grows from one named ("After that
  section insert— 52A": s.52A;   "In section 142, after subsection (1)
  insert— (1A)": never s.1A) - else under the brackets named at levels
  above its own ("In section   7(1) for paragraph (b) substitute— (b)
  (c)": s.7(1)(c); "for   subsection (5) substitute— (4A) (5)": s.52(4A),
  never s.52(5)(4A)) - a quoted "(i)" may be a sub-paragraph under the
  last bracket's parent   ("In section 7(5)(b) for sub-paragraph (i)
  substitute— (i)":   s.7(5)(b)(i)) — a letter or a numeral
  """
  @spec quoted_paths([String.t()], [String.t()], [String.t()], String.t()) :: [String.t()]
  def quoted_paths(path, named, numbers, p) do
    own? = provision_path?(path) and (numbers == [] or own_number?(hd(path), numbers))
    if own?, do: [Brackets.ref(p, path)], else: nested_paths(path, named, numbers, p)
  end

  # a lone "i", "v" or "x" is a letter or a numeral: as a numeral, under
  # the last bracket named ("in paragraph (c), for “…” substitute— (i)
  # … (ii) …": s.51A(2)(c)(i), not only s.51A(2)(i) — CV-S06 seed 33)
  defp nested_paths(path, named, numbers, p) do
    for(
      n <- numbers,
      pre <- prefixes(Brackets.above(named, [hd(path)])),
      do: Brackets.ref(p, [n | pre ++ path])
    ) ++
      for(
        n <- numbers,
        length(named) > 1,
        hd(path) =~ ~r/^[ivx]+[a-z]?$/,
        do: Brackets.ref(p, [n | Enum.drop(named, -1) ++ path])
      ) ++
      for(
        n <- numbers,
        named != [],
        hd(path) in ~w(i v x),
        # (under a letter: "(c)", never a numeral already — "(i)(i)")
        List.last(named) =~ ~r/^[a-z]{1,2}$/ and not (List.last(named) =~ ~r/^[ivx]+$/),
        do: Brackets.ref(p, [n | named ++ path])
      )
  end

  # the brackets above a quoted path, one of each level per path ("in
  # subsections (2) and (5)— after paragraph (z) insert— (za)": (2)(za) and
  # (5)(za), never (2)(5)(za); run time 2026-10-26)
  defp prefixes(brackets) do
    brackets
    |> Enum.uniq()
    |> Enum.group_by(&Brackets.bracket_level/1)
    |> Enum.sort()
    |> Enum.reduce([[]], fn {_, level}, acc -> for a <- acc, b <- level, do: a ++ [b] end)
  end

  @doc """
  The clause whose quote follows ("… and after that subsection insert—"),
  else the first quoting one; "at the end there shall be added—" quotes
  too (RTA 1991 s.18(1), AR-10), and "after subsection (6) add the
  following subsections:" (SI 1988/1655 reg.23(c), CV-06 S7)
  """
  @spec quoting_clause([clause()]) :: clause() | nil
  def quoting_clause(clauses) do
    quoting = Enum.filter(clauses, &(&1.text.instruction =~ ~r/insert|substitut|\badd(?:ed)?\b/i))

    Enum.find(quoting, List.first(quoting), fn c ->
      Clauses.captionless(c.text).instruction =~ ~r/[—–:]\s*[;.,]?\s*$/u
    end)
  end

  @doc """
  The targets a clause names: its brackets' paths under provision `n` (an
  insertion only what it names as inserted).
  """
  @spec named_refs(Text.t(), {String.t(), String.t()}, String.t(), String.t(), [String.t()]) :: [
          String.t()
        ]
  def named_refs(text, {"inserted", "inserted"}, p, n, _named) do
    case {text.inserted, inserted_named(text)} do
      {[], [_ | _] = ins} -> for c <- Brackets.combos(ins), do: Brackets.ref(p, [n | c])
      _ -> []
    end
  end

  def named_refs(_text, _op, p, n, []), do: [Brackets.ref(p, [n])]

  def named_refs(_text, _op, p, n, named),
    do: for(c <- Brackets.combos(named), do: Brackets.ref(p, [n | c]))

  @doc """
  A clause's named targets under each provision number it names, the
  quote's own tops aside; a written list of places each carrying its own
  brackets (`listed_places/1`) is read item by item.
  """
  @spec clause_targets(map(), {String.t(), String.t()}, String.t(), [String.t()]) :: [String.t()]
  # (nor a Part holding the place named: "in Part 3 … omit Chapter 2",
  # "In Part 18 …, in regulation 59 …, omit paragraph (1A)" — 2026 c.18
  # s.22, SI 2019/177 reg.55)
  @inside_part ~r/\bPart\s+(?:\d+[A-Z]*|[IVXLC]+)\b.*?\b(?:Chapters?|sections?|regulations?|articles?|rules?|paragraphs?|sub-?paragraphs?|subsections?|Schedules?)\s+[\d(IVX]/su

  # (a Part beside a provision insertion is its place, never inserted:
  # "After Part 3 … insert—", "In Part 1, after Chapter 4, insert—" — the
  # quote gives what is inserted; asp 2015/10, asp 2025/5; Waste, Water
  # and Climate 2026-11-26)
  def clause_targets(%{part: {:part, _}, numbers: []}, {"inserted", "inserted"}, _p, _tops),
    do: []

  def clause_targets(%{part: {:part, n}, numbers: [], text: %{instruction: i}}, _op, _p, _tops),
    do:
      if(i |> Clauses.no_captions() |> Clauses.unquote_words() =~ @inside_part,
        do: [],
        else: ["pt.#{n}"]
      )

  def clause_targets(c, op, p, tops) do
    case op != {"inserted", "inserted"} && list_source(c, p) do
      {source, [_ | _] = items} ->
        listed_targets(items, c, p, tops, source)

      _ ->
        for n <- c.numbers,
            n not in tops,
            t <- named_refs(c.text, op, p, n, named_for(c, n)),
            uniq: true,
            do: t
    end
  end

  # each item its own place: its number (else the clause's), its brackets
  # and the clause's brackets outside the list ("In regulations 6(6), 8(9),
  # 12(2) and 15(1), in paragraph (a)": reg.8(9)(a), never reg.6(9) — SI
  # 2005/1434 reg.2(3); "In subsections (1)(e), (5) and (9)(a)": never
  # s.128(1)(a) — 2006 c.8 s.2(3); Maritime Safety 2026-11-06)
  #
  # the clause's other brackets are those no place owns: a bracket written
  # on another numbered place is that place's ("… 28(4) of, and Schedule 1
  # paragraph 8(2)(b) to, …": never reg.28(2)(b) — SI 2008/1482 reg.6(1);
  # Waste, Water and Climate 2026-11-26)
  defp listed_targets(items, c, p, tops, source) do
    rest = c.named -- (Enum.flat_map(items, &elem(&1, 1)) ++ other_places(source, p, c.numbers))

    for {n, brackets} <- items,
        n <- if(n, do: [n], else: c.numbers),
        n not in tops,
        path <- [[] | Brackets.combos(brackets ++ rest)],
        path != [] or brackets == [],
        uniq: true,
        do: Brackets.ref(p, [n | path])
  end

  # the written list a clause's places come from: its instruction's, else
  # under a lead "In each of the following provisions …—" the list set out
  # below it (held as the clause's parent: asp 2005/3 Sch.5 para.7(1))
  defp list_source(c, p) do
    case listed_places(c.text.instruction, p, c.numbers) do
      [] ->
        if c.text.instruction =~ ~r/\bfollowing provisions\b/i or
             Enum.any?(c.text.parents, &ListedPlaces.listed?/1),
           do:
             c.text.parents
             |> Enum.map(&{&1, listed_places(&1, p, c.numbers)})
             |> Enum.find(&match?({_, [_ | _]}, &1)),
           else: nil

      items ->
        {c.text.instruction, items}
    end
  end

  # an item's number: an EU Article's letter is lower case ("Omit Article
  # 58a", "Articles 18a, 20": SI 2019/590 reg.98, SI 2018/1407 reg.2(16) had
  # read Articles 58 and 18 repealed; Settle, 2026-11-28)
  @number "\\d+[A-Z]*(?:[a-z](?![a-z]))?"
  @item "(?:" <>
          @number <>
          "(?:\\s+to\\s+" <> @number <> ")?(?:\\([0-9A-Za-z]+\\))*|(?:\\([0-9A-Za-z]+\\))+)"
  # a provision's word written again before a later item is the same list
  # ("regulation 46(2)(a) … and regulation 60(b)(i)": SI 2017/879 reg.5;
  # "section 78A(7)(b)(i), section 78C(10)(b), …": SSI 2005/658 reg.2(2);
  # each had crossed every number with every bracket — Fire and OH&S
  # 2026-11-15)
  @again "(?:(?i:sections?|regulations?|articles?|rules?)\\s+(?=\\d))?"
  # a year closing a law's title is never a list's first item ("… Regulations
  # 2001, regulation 6(3)": SI 2009/1890 art.4(1)(a) had made reg.2001);
  # sections do run past 999, as `numbers/2` reads them
  @no_year "(?!(?<!(?i:ection) )(?<!(?i:ections) )\\d{4}\\b)"
  @place_list Regex.compile!(
                "\\b((?i:(?:sub-?)?(?:sections?|regulations?|paragraphs?|articles?|rules?)))\\s+" <>
                  @no_year <>
                  "(" <>
                  @item <>
                  "(?:(?:\\s*(?:,|;|\\band\\b|\\bor\\b|\\bto\\b))+\\s*" <>
                  @again <> @item <> ")*)",
                "u"
              )

  # the law's own provisions, by its prefix: a numbered list of any other
  # ("in paragraphs 49(3)(b) and 73(2)(c)": the Insolvency Act 1986's
  # Schedule B1, never ss.49, 73 — SI 2008/948 Sch.1 para 100(a)) is not
  # its provisions
  @own_word %{
    "s" => ~r/^sections?$/i,
    "reg" => ~r/^regulations?$/i,
    "art" => ~r/^articles?$/i,
    "rule" => ~r/^rules?$/i
  }

  @doc """
  A written list of places whose items carry brackets of their own
  ("regulations 6(6), 8(9), 12(2) and 15(1)", "subsections (1)(e), (5) and
  (9)(a)", "regulation 46(2)(a) and regulation 60(b)(i)"), quoted words
  and captions aside: each item's number (nil for a
  bracket alone, which takes the one before's, else the clause's) and
  brackets; [] for any other place (a plain "(5) and (6)" or "7, 8"
  reads the same as before), and where numbered items are not the law's
  own provisions (`p`, its prefix).
  """
  @spec listed_places(String.t(), String.t(), [String.t()]) :: [{String.t() | nil, [String.t()]}]
  def listed_places(instruction, p, numbers \\ []) do
    lists = instruction |> plain() |> lists(p, numbers) |> Enum.filter(& &1.own?)
    items = Enum.flat_map(lists, & &1.items)

    if lists != [] and length(items) > 1 and own_brackets?(items),
      do: items,
      else: []
  end

  defp plain(instruction), do: instruction |> Clauses.unquote_words() |> Clauses.no_captions()

  # every list the clause writes ("section 84(1)(b), (2)(a) …; section
  # 85(1) and (4) …": SI 1999/1820 Sch.2 para 116(4)), as the numbers it
  # names are read; never a place alone ("In section 21(1), paragraph
  # (a)(i), (iii)"; "Section 7 of the Gas Act 1986 and section 68(1) and
  # (2) of the principal Act": another law's)
  #
  # a list of another kind is its own place, left out ("in schedule 1,
  # paragraphs 6(4), 7 and 8" beside the sections: asp 2005/3 Sch.5
  # para.7(1)); an Order's articles are its own where the clause reads their
  # numbers as the law's (SI 2011/493 art.7(9))
  defp lists(plain, p, numbers),
    do: plain |> place_lists(p, numbers) |> Enum.filter(&(length(&1.items) > 1))

  defp place_lists(plain, p, numbers) do
    for [_, word, list] <- Regex.scan(@place_list, plain),
        items = list_items(list),
        do: %{own?: own_list?(word, items, p, numbers), items: items}
  end

  defp own_list?(word, items, p, numbers) do
    numbered = for {n, _} <- items, n, do: n

    word =~ @own_word[p] or numbered == [] or
      (p == "reg" and word =~ ~r/^articles?$/i and Enum.all?(numbered, &(&1 in numbers)))
  end

  # the brackets written on places of another kind ("Schedule 1 paragraph
  # 8(2)(b)", "paragraphs 6(4), 7 and 8"): theirs, never the list items'
  defp other_places(source, p, numbers) do
    for %{own?: false, items: items} <- source |> plain() |> place_lists(p, numbers),
        {_, brackets} <- items,
        b <- brackets,
        do: b
  end

  # a range of bare numbers stays one ("Sections 28 to 34, 41 …": asp
  # 2004/6 Sch.7 para 4); a bracket alone is the item before's place at the
  # levels above its own ("paragraph (a)(i), (iii) and (iv)": (a)(iii);
  # "(1)(e), (5)": (5))
  defp list_items(list) do
    list = Regex.replace(~r/\b(#{@number})\s+to\s+(#{@number})\b(?!\s*\()/u, list, "\\1..\\2")
    # a bracket range is each bracket in it ("12(3) to (5)": (3), (4), (5))
    list = expand_ranges(list)

    ~r/(#{@number}(?:\.\.#{@number})?)?((?:\([0-9A-Za-z]+\))*)/u
    |> Regex.scan(list, capture: :all_but_first)
    |> Enum.reject(&(&1 in [["", ""], [""]]))
    |> Enum.map_reduce({nil, []}, fn
      [n, b], _prev when n != "" -> item(n, Brackets.plain_brackets(b))
      [_, b], {n, before} -> item(n, inherit(before, Brackets.plain_brackets(b)))
      [n], _prev -> item(n, [])
    end)
    |> elem(0)
  end

  defp item(n, brackets), do: {{n, brackets}, {n, brackets}}

  defp inherit(before, own) do
    top = own |> hd() |> Brackets.bracket_level()

    before
    |> Enum.zip(levels(before))
    |> Enum.take_while(fn {_, level} -> level < top end)
    |> Enum.map(&elem(&1, 0))
    |> Kernel.++(own)
  end

  # a path's levels by position: a numeral after a letter is a
  # sub-paragraph ("(a)(i)": (i) at level 2, never a letter)
  defp levels(path) do
    path
    |> Enum.map_reduce(nil, fn b, prev ->
      level =
        if prev == 1 and b =~ ~r/^[ivx]+$/, do: 2, else: Brackets.bracket_level(b)

      {level, level}
    end)
    |> elem(0)
  end

  # an item placed deeper than one bracket, or numbered items one at least
  # with brackets (else the clause reads as before)
  defp own_brackets?(items) do
    Enum.any?(items, fn {_, b} -> length(b) > 1 end) or
      (Enum.all?(items, &elem(&1, 0)) and Enum.any?(items, fn {_, b} -> b != [] end) and
         items |> Enum.map(&elem(&1, 0)) |> Enum.uniq() |> length() > 1)
  end

  @listed ~r/\b(?i:sections?|regulations?|articles?|rules?)\s+(\d+[A-Z]*(?:\([0-9A-Za-z]+\))*(?:\s*(?:,|and|or)\s*\d+[A-Z]*(?:\([0-9A-Za-z]+\))*)+)/u

  @doc """
  The brackets for provision `n` of a clause naming several: a bare number
  listed beside numbers carrying brackets of their own is whole ("sections
  7, 8(2) … are hereby repealed": s.7, never s.7(2); SI 1974/1941
  reg.5(1)); else the clause's brackets (`named`), whose readings the rows
  held decide.
  """
  @spec named_for(map(), String.t()) :: [String.t()]
  def named_for(%{text: text, named: named}, n) do
    if n in bare_listed(text.instruction), do: [], else: named
  end

  # a written list mixing bare numbers and numbers with brackets ("sections
  # 7, 8(2)"): its bare numbers, outside quoted words and captions
  defp bare_listed(instruction) do
    for [list] <-
          Regex.scan(@listed, instruction |> Clauses.unquote_words() |> Clauses.no_captions(),
            capture: :all_but_first
          ),
        items = Regex.scan(~r/(\d+[A-Z]*)((?:\([0-9A-Za-z]+\))*)/u, list, capture: :all_but_first),
        Enum.any?(items, &match?([_, ""], &1)) and Enum.any?(items, &(not match?([_, ""], &1))),
        [m, ""] <- items,
        do: m
  end

  @romans_up %{
    "I" => "1",
    "II" => "2",
    "III" => "3",
    "IV" => "4",
    "V" => "5",
    "VI" => "6",
    "VII" => "7",
    "VIII" => "8",
    "IX" => "9",
    "X" => "10"
  }
  @part ~r/\bPart\s+(\d+[A-Z]*|[IVX]+)\b(?:\s*\([^)]*\))?(\s+of\s+(?:the\s+)?(?:[Ss]chedule|Chapter|Part)\b)?/u

  @doc """
  The Part a clause names as its own place where it names no provision
  number: `{:part, n}` ("Omit Part 5 (offences)", "For Part III
  substitute—"), `:schedule` for a Schedule's Part ("Part 1 (the
  Commissioner) of schedule 1 … is repealed": a Schedule's, not placed
  here), nil when it names none.
  """
  @spec own_part(String.t()) :: {:part, String.t()} | :schedule | nil
  def own_part(text) do
    # (a block "set out in Part I of Schedule 4" is the amending law's own,
    # its provisions the places: AR-05)
    plain = Clauses.no_captions(text)

    found =
      if plain =~ ~r/\bset\s+out\s+in\b/i,
        do: nil,
        else: part_named(plain)

    case found do
      [n] -> {:part, Map.get(@romans_up, n, n)}
      [_, _of] -> :schedule
      nil -> nil
    end
  end

  # (a Schedule's Part with either case, "Part 1 of Schedule 6", and never a
  # Part named for its application: "in the application of Part 1 of the
  # Act … omit" is the definition's words — 2003 c.44 s.288, 2021 c.30
  # s.64(3)(b); Waste, Water and Climate 2026-11-26)
  # (nor a Chapter's Part: "Omit Chapter 1 of Part 1" is the Chapter —
  # 2016 c.25 Sch.10 para.45)
  @for_application ~r/\b(?:(?:application|purposes?|meaning|operation)\s+of\s+(?:the\s+)?|Chapters?\s+(?:\d+[A-Z]*|[IVXLC]+)\s+of\s+)$/iu
  defp part_named(plain) do
    with [{at, _} | _] <- Regex.run(@part, plain, return: :index),
         false <- binary_part(plain, 0, at) =~ @for_application do
      Regex.run(@part, plain, capture: :all_but_first)
    else
      _ -> nil
    end
  end

  @doc """
  A rule for `law` (nil when the clause reaches no target).
  """
  @spec rule(map(), [String.t()], {String.t(), String.t()}, map()) :: Rule.t() | nil
  def rule(_law, [], _op, _source), do: nil

  def rule(law, targets, {operation, type}, source),
    do:
      Rule.new(
        amends: law.law_name,
        targets: targets,
        operation: Rule.operation(operation),
        level: if(String.starts_with?(type, "words"), do: :words, else: :provision),
        source: source,
        treatment: :instruction
      )

  @doc """
  The provision numbers named; "22 to 25" a range ("22..25")
  """
  @spec numbers([String.t()], atom()) :: {:ok, [String.t()]} | :none
  def numbers(texts, kind) do
    # "The Electricity Safety Regulations 2014": a title's year, never
    # regulation 2014 (sections do run past 999: Companies Act 2006 s.1300)
    year = if kind == :section, do: "", else: "(?!\\d{4}\\b)"
    re = ~r/\b(?i:#{@kind_words[kind]}) #{year}(#{@number})(?:(?:,| and| or| to) (#{@number}))*/u

    Enum.find_value(texts, :none, fn t ->
      case Regex.scan(re, t, capture: :first) do
        [] ->
          nil

        found ->
          {:ok,
           found
           |> List.flatten()
           |> Enum.flat_map(fn m ->
             m
             |> String.replace(~r/(#{@number}) to (#{@number})/, "\\1..\\2")
             |> then(&Regex.scan(~r/#{@number}(?:\.\.#{@number})?/, &1))
           end)
           |> List.flatten()}
      end
    end)
  end

  @doc """
  The brackets an insertion names as inserted, its location ("In
  subsection (2)") left out.
  """
  @spec inserted_named(Text.t()) :: [String.t()]
  def inserted_named(%Text{instruction: i} = text),
    do:
      brackets(%{
        text
        | instruction:
            String.replace(
              i,
              ~r/\bIn (?:sub)?(?:section|paragraph|regulation|article) \([^)]*\)/i,
              ""
            )
      })

  @doc """
  The whole section is the thing substituted or inserted ("For section 7",
  "after section 47B", "substituted for section 18"; not "for section
  7(2)", not "for subsection (2)")
  """
  @spec sections_quoted?(Text.t()) :: boolean()
  def sections_quoted?(%Text{} = text),
    do:
      Clauses.captionless(text).instruction =~
        ~r/\b(?:for|after|before)\s+(?:the\s+)?(?:sections?|regulations?|articles?|rules?)\s+\d+[A-Z]*\b(?!\s*\((?:\d+[A-Z]*|[a-z]{1,3})\))/i

  @doc """
  Whether a quoted path is a provision's own (it starts with a number, a
  leading letter allowed: Article A1, SI 2019/620 reg.14(2); Settle,
  2026-11-28).
  """
  @spec provision_path?([String.t()]) :: boolean()
  def provision_path?([top | _]), do: top =~ ~r/^[A-Z]*\d/

  @doc """
  A number grown from a provision named ("52A" from section 52, "2C" from
  regulation 2B)
  """
  @spec own_number?(String.t(), [String.t()]) :: boolean()
  def own_number?(top, numbers) do
    case Regex.run(~r/^(\d+)[A-Z]+$/, top) do
      [_, stem] -> Enum.any?(numbers, &(&1 =~ ~r/^#{stem}(?:[A-Z]+)?$/))
      nil -> false
    end
  end

  # "(1)(b)(i) to (iii)": every bracket between, of one kind — numbers,
  # letters or roman numerals (SI 2019/696 Sch.12 para 8(a) had read (i)
  # and (iii) only; Amending-law reader: parked bugs, 2026-11-10)
  @bracket_range ~r/\(([0-9]+|[a-z]{1,4})\)\s+to\s+\(([0-9]+|[a-z]{1,4})\)/u
  @romans ~w(i ii iii iv v vi vii viii ix x xi xii xiii xiv xv xvi xvii xviii xix xx)

  @doc """
  The brackets a clause names: quoted words left out; "after paragraph
  (2)(b)" gives its parent; "(which becomes …)" left out.
  """
  @spec brackets(Text.t()) :: [String.t()]
  def brackets(%Text{instruction: i}), do: bracket_names(i)

  defp bracket_names(i) do
    i
    |> String.replace(~r/[“"][^”"]*[”"]/u, "")
    # "after paragraph (2)(b)": the anchor is a sibling, its parent the place
    |> String.replace(
      ~r/\b(?:after|before) (?:sub-?)?(?:section|paragraph) ((?:\([^)]*\))+)/i,
      fn m ->
        m
        |> then(&Regex.scan(~r/\([^)]*\)/, &1))
        |> List.flatten()
        |> Enum.drop(-1)
        |> Enum.join()
      end
    )
    |> String.replace(~r/\(which becomes [^()]*\([^)]*\)\)/i, "")
    |> String.replace(@bracket_range, &expand_range/1)
    |> then(&for([b] <- Regex.scan(~r/\(([0-9A-Za-z]+)\)/, &1, capture: :all_but_first), do: b))
    |> Enum.filter(&Brackets.bracket?/1)
  end

  defp expand_range(m) do
    [_, from, to] = Regex.run(@bracket_range, m)

    case run(from, to) do
      nil -> m
      run -> Enum.map_join(run, " ", &"(#{&1})")
    end
  end

  defp expand_ranges(s), do: String.replace(s, @bracket_range, &expand_range/1)

  defp run(from, to) do
    cond do
      from =~ ~r/^\d+$/ and to =~ ~r/^\d+$/ ->
        between(String.to_integer(from)..String.to_integer(to)//1, &Integer.to_string/1)

      roman_range?(from, to) ->
        sub(@romans, from, to)

      from =~ ~r/^[a-z]$/ and to =~ ~r/^[a-z]$/ ->
        between(:binary.first(from)..:binary.first(to)//1, &<<&1>>)

      true ->
        nil
    end
  end

  # (i) to (iii) is roman; (a) to (i), (i) to (k) letters
  defp roman_range?(from, to),
    do: from in @romans and to in @romans and (from == "i" or to not in ~w(i v x))

  defp between(range, f) when range.first <= range.last and range.last - range.first < 26,
    do: Enum.map(range, f)

  defp between(_range, _f), do: nil

  defp sub(list, from, to) do
    {a, b} = {Enum.find_index(list, &(&1 == from)), Enum.find_index(list, &(&1 == to))}
    if a < b, do: Enum.slice(list, a..b), else: nil
  end
end
