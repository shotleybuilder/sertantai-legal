defmodule SertantaiLegal.Scraper.AmendingLaw.Text do
  @moduledoc """
  An amending provision's own words (lat-refactor LR-08): its `instruction`
  ("After subsection (5) of that section there is inserted—"), its `quoted`
  words (InlineAmendment / BlockAmendment: what is inserted or substituted,
  never an instruction), and its `context` — the instructions before it in
  the same top provision, in document order ("The 1989 Act is amended as
  follows.", "In section 40 …—"), for law names and "that section"; and
  `before` (LR-41, lazy): the text before the provision, nearest first —
  the earlier provisions of its Schedule then the body's words naming that
  Schedule ("The Pipe-lines Act 1962 is amended as set out in Schedule 1"),
  or the body's earlier provisions ("… of that Act") — for law names only;
  its `parents` — the words of the provisions holding it, nearest first
  ("in subsection (5)—" over "in paragraph (a) …"), never a sibling's —
  and its `items`, its own list items' words ("—shall be omitted; (i) the
  words …"), for where it is and what it changes (run time 2026-10-26).
  Notes (Commentary, CommentaryRef), numbers and sub-provisions with their
  own id are left out. Pure.
  """

  alias SertantaiLegal.Scraper.AmendingLaw.{Doc, ListedPlaces}

  @enforce_keys [:id, :instruction]
  defstruct [
    :id,
    :instruction,
    quoted: "",
    inserted: [],
    context: [],
    parents: [],
    items: [],
    before: []
  ]

  @type t :: %__MODULE__{
          id: String.t() | nil,
          instruction: String.t(),
          quoted: String.t(),
          inserted: [[String.t()]],
          context: [String.t()],
          parents: [String.t()],
          items: [String.t()],
          before: Enumerable.t()
        }

  @notes ~w(Commentary CommentaryRef)a
  # (links too: "In <ExternalLink id=…>section 25</ExternalLink> of the …"
  # had lost the section, so the quote's subsections read as sections 2
  # and 3 — 2025 c.5 s.16(c); Waste, Water and Climate 2026-11-26)
  @inline ~w(Citation CitationSubRef Term Abbreviation Acronym ExternalLink InternalLink)a
  @numbers ~w(Pnumber Number Title)a
  @quoted ~w(InlineAmendment BlockAmendment)a

  @doc "The element's text; nil when the element isn't held."
  @spec of(Doc.t(), String.t()) :: t() | nil
  def of(doc, id) do
    case Doc.element(doc, id) do
      nil ->
        nil

      el ->
        {words, quoted} = words(el)
        words = ListedPlaces.expand(doc, id, words)
        top = top(id)

        held =
          for other <- Doc.between(doc, top, id),
              other == top or String.starts_with?(other, top <> "-"),
              {w, _} = words(Doc.element(doc, other)),
              w != "",
              do: {other, ListedPlaces.expand(doc, other, w)}

        context = Enum.map(held, &elem(&1, 1))

        parents =
          for {other, w} <- Enum.reverse(held),
              String.starts_with?(id, other <> "-"),
              do: w

        items =
          for child <- Doc.children(doc, id),
              {w, _} = words(Doc.element(doc, child)),
              w != "",
              do: w

        %__MODULE__{
          id: id,
          instruction: words,
          quoted: quoted,
          inserted: inserted(el),
          context: context,
          parents: parents,
          items: items,
          before: before(doc, top)
        }
    end
  end

  @doc """
  A raw element's text read as the instruction `id` under `context` (its
  lead, the outermost first; each also a parent lending its brackets): a
  table cell, which has no id of its own (an amendments table's row:
  `Reader.AmendmentTable`).
  """
  @spec of_element(tuple(), String.t(), [String.t()]) :: t()
  def of_element(el, id, context) do
    {words, quoted} = words(el)

    %__MODULE__{
      id: id,
      instruction: words,
      quoted: quoted,
      inserted: inserted(el),
      context: context,
      parents: Enum.reverse(context)
    }
  end

  @doc "The element's own words only (no quoted words, no context); \"\" when not held."
  @spec words_of(Doc.t(), String.t()) :: String.t()
  def words_of(doc, id) do
    case Doc.element(doc, id) do
      nil -> ""
      el -> el |> words() |> elem(0)
    end
  end

  # the paths of the provisions the quote inserts, from their Pnumbers
  # ([["11A"], ["11A", "1"], ["11A", "1", "b"]]) — never guessed from words
  defp inserted({:xmlElement, _, _, _, _, _, _, _, children, _, _, _}),
    do: children |> Enum.flat_map(&in_quote(&1, false, [])) |> Enum.uniq()

  defp in_quote({:xmlElement, :BlockAmendment, _, _, _, _, _, _, children, _, _, _} = b, _, path) do
    case Enum.flat_map(children, &in_quote(&1, true, path)) do
      [] -> plain_number(b, path)
      numbered -> titled(numbered, children, path)
    end
  end

  defp in_quote({:xmlElement, _, _, _, _, _, _, _, children, _, _, _}, true, path) do
    case number(children) do
      nil ->
        Enum.flat_map(children, &in_quote(&1, true, path))

      n ->
        own = path ++ [n]
        [own | Enum.flat_map(children, &in_quote(&1, true, own))]
    end
  end

  defp in_quote({:xmlElement, _, _, _, _, _, _, attrs, children, _, _, _}, false, path) do
    if Enum.any?(attrs, &(elem(&1, 1) == :id)),
      do: [],
      else: Enum.flat_map(children, &in_quote(&1, false, path))
  end

  defp in_quote(_node, _quoted, _path), do: []

  # a quote whose number is in its group's title, its own Pnumber empty
  # or absent ("After article 4 insert— <P1group><Title>4A Policy making
  # …</Title><P1><Pnumber/> … (1) … (2)": asc 2026/4 s.4(2); "After section
  # 45B insert— <P2group><Title>45C Separate collection …</Title><P2>1 …":
  # SSI 2012/148 reg.2(5)): every path the quote makes is that number's
  # (7 amending laws; Environmental Protection, 2026-11-10)
  # ("Article 37A Procedure …": SI 2019/720 Sch.2 para.34 on CLP; Settle,
  # 2026-11-28 — its heading capitalised, never a title naming another
  # Article: "Article 4 offences: clean-up costs" over 5C, NISI 2007/611
  # art.7(1))
  @title_number ~r/^\s*(?:(\d+[A-Z]*)\s+\S|Article\s+([A-Z]*\d+[A-Z]*[a-z]?)\s+[A-Z])/u
  defp titled(numbered, children, path) do
    with [{:xmlElement, group, _, _, _, _, _, _, kids, _, _, _} | _] <- elements(children),
         true <- group in [:P1group, :P2group],
         {:xmlElement, :Title, _, _, _, _, _, _, _, _, _, _} = title <-
           Enum.find(kids, &match?({:xmlElement, :Title, _, _, _, _, _, _, _, _, _, _}, &1)),
         n when n != nil <- title_number(Doc.text(title)),
         false <- Enum.any?(numbered, &(Enum.at(&1, length(path)) == n)) do
      [path ++ [n] | Enum.map(numbered, &(path ++ [n] ++ Enum.drop(&1, length(path))))]
    else
      _ -> numbered
    end
  end

  defp title_number(title) do
    case Regex.run(@title_number, title) do
      [_, n] -> n
      [_, "", n] -> n
      _ -> nil
    end
  end

  defp elements(nodes),
    do: Enum.filter(nodes, &match?({:xmlElement, _, _, _, _, _, _, _, _, _, _, _}, &1))

  # a quote numbering its provision in its text, not as a Pnumber ("After
  # regulation 5(3)(b) insert the following— ; or (c) information …": SI
  # 2009/606 reg.2(3), CV-S06 round 4): the number it opens with, after
  # any joining words
  @plain_number ~r/^\s*(?:[;,]\s*)?(?:(?:or|and)\s+)?\(([0-9]+[A-Z]*|[a-z]{1,4})\)\s+\S/u

  defp plain_number(block, path) do
    case Regex.run(@plain_number, Doc.text(block)) do
      [_, n] -> [path ++ [n]]
      nil -> []
    end
  end

  @article_number ~r/^\s*Article\s+([A-Z]*\d+[A-Z]*[a-z]?)\s*$/u

  # a provision's own number: its Pnumber child
  defp number(children) do
    Enum.find_value(children, fn
      {:xmlElement, :Pnumber, _, _, _, _, _, _, _, _, _, _} = p ->
        case p |> Doc.text() |> String.trim() do
          "" -> nil
          n -> n
        end

      # a quoted EU Article: "<Part><Number>Article 53A</Number>" (SI
      # 2019/720 Sch.2 para.53 on CLP; its paragraphs had read as Articles
      # 1, 2: Amending-law reader: EU article naming, 2026-11-27)
      # Its letter may be lower case or lead ("Article 3a", "Article A1"),
      # or its Pblock's title may carry it ("<Pblock><Title>Article
      # 2a</Title>"): SIs 2019/620, 2020/1418, 2020/1557, 2023/850 and
      # 2025/100 had read their paragraphs as Articles 1, 2 (Settle,
      # 2026-11-28)
      {:xmlElement, kind, _, _, _, _, _, _, _, _, _, _} = p when kind in [:Number, :Title] ->
        case Regex.run(@article_number, Doc.text(p)) do
          [_, n] -> n
          nil -> nil
        end

      _ ->
        nil
    end)
  end

  # the words before the top provision `top`, nearest first (lazy): its
  # Schedule's earlier provisions, its containers' headings beyond its own
  # group's, then the body's words naming the Schedule; or the body's
  # earlier provisions in its Part, the Part's (and Chapter's) headings,
  # then the earlier Parts. Structure decides what is nearer: a Part
  # heading naming the enabling Act ("Amendments pursuant to the European
  # Communities Act 1972": SI 2019/453) is farther than "The Transport Act
  # 1968 is amended …" earlier in the Part; with nothing earlier in its Part
  # naming a law, "For regulation 24 substitute—" is read by its Part's
  # heading ("Amendment to the 2009 Regulations": SI 2019/598)
  defp before(doc, top) do
    at = Map.get(doc.pos, top, 0)
    earlier = doc.ids |> Enum.take(at) |> Enum.reverse()
    outer = doc |> Doc.headings(top) |> Enum.drop(1)

    case Regex.run(~r/^schedule-([^-]+)-/, top) do
      [prefix, n] ->
        naming = ~r/\bSchedules? (?:[\dA-Z]+(?:,| and| to) )*#{Regex.escape(n)}\b/

        naming_ids =
          doc.ids
          |> Stream.reject(&String.starts_with?(&1, "schedule-"))
          |> Stream.filter(&Regex.match?(naming, words_of(doc, &1)))

        body = Stream.map(naming_ids, &words_of(doc, &1))

        earlier
        |> Stream.filter(&String.starts_with?(&1, prefix))
        |> words_stream(doc)
        |> Stream.concat(outer)
        |> Stream.concat(body)
        |> Stream.concat(Stream.flat_map(naming_ids, &pointing(doc, &1)))

      nil ->
        part_start = doc.parts |> Enum.filter(fn {i, _} -> i < at end) |> List.last()
        start = if part_start, do: elem(part_start, 0), else: -1
        {in_part, rest} = Enum.split_with(earlier, &(doc.pos[&1] > start))

        in_part
        |> Stream.reject(&String.starts_with?(&1, "schedule-"))
        |> words_stream(doc)
        |> Stream.concat(outer)
        |> Stream.concat(
          rest
          |> Stream.reject(&String.starts_with?(&1, "schedule-"))
          |> words_stream(doc)
        )
    end
  end

  # the body's words pointing to the provision giving the Schedule effect:
  # "The REACH Regulation is amended in accordance with regulations 3 to 5"
  # over "Titles 1 to 15 are amended in accordance with Schedule 1" (SI
  # 2019/758 regs 2–3: CV-06 round 2) — one hop
  defp pointing(doc, id) do
    case Regex.run(~r/^(regulation|section|article)-(\d+)$/, id) do
      [_, kind, n] ->
        n = String.to_integer(n)
        cites = ~r/\b#{kind}s?\s+((?:\d+[A-Z]*(?:\s*,\s*|\s+and\s+|\s+to\s+))*\d+[A-Z]*)/i

        for other <- doc.ids,
            other != id,
            Regex.match?(~r/^#{kind}-\d+$/, other),
            w = words_of(doc, other),
            Enum.any?(Regex.scan(cites, w, capture: :all_but_first), &covers?(hd(&1), n)),
            do: w

      _ ->
        []
    end
  end

  defp covers?(list, n) do
    list
    |> String.split(~r/\s*,\s*|\s+and\s+/)
    |> Enum.any?(fn item ->
      case Regex.run(~r/^(\d+)[A-Z]*(?:\s+to\s+(\d+))?/, item) do
        [_, a] -> String.to_integer(a) == n
        [_, a, b] -> String.to_integer(a) <= n and n <= String.to_integer(b)
        _ -> false
      end
    end)
  end

  defp words_stream(ids, doc),
    do: ids |> Stream.map(&words_of(doc, &1)) |> Stream.reject(&(&1 == ""))

  # a top provision's id: section-60, schedule-6-paragraph-33, an
  # unnumbered Schedule's schedule-paragraph-58, a Part-numbered Schedule's
  # schedule-26-part-2-paragraph-10 (the last two had been their own tops,
  # read with no context: SI 2019/734, SI 2016/1154; amending Schedules,
  # 2026-11-27)
  @top ~r/^(schedule(?:-(?!paragraph-|part-)[^-]+)?(?:-part-[^-]+)?-paragraph-[^-]+|(?:section|regulation|article|rule)-[^-]+)/

  @doc """
  The top provision holding `id` (section-60 for section-60-5,
  schedule-6-paragraph-33 for schedule-6-paragraph-33-c); `id` itself when
  none does (a table, a Part).
  """
  @spec top(String.t()) :: String.t()
  def top(id) do
    case Regex.run(@top, id) do
      [_, top] -> top
      nil -> id
    end
  end

  @doc "Whether `id` is a top provision (or, with `under?`, lies in one)."
  @spec top?(String.t(), boolean()) :: boolean()
  def top?(id, under? \\ false) do
    case Regex.run(@top, id) do
      [_, ^id] -> true
      [_, _top] -> under?
      nil -> false
    end
  end

  # {own words, quoted words}: sub-elements with an id are their own provisions
  defp words(el) do
    {own, quoted} = collect(content(el), {[], []}, false)
    {squash(own), squash(quoted)}
  end

  defp collect(nodes, acc, in_quote), do: Enum.reduce(nodes, acc, &node(&1, &2, in_quote))

  defp node({:xmlText, _, _, _, value, _}, {own, quoted}, false),
    do: {[to_string(value) | own], quoted}

  defp node({:xmlText, _, _, _, value, _}, {own, quoted}, true),
    do: {own, [to_string(value) | quoted]}

  # a space (or padding) legislation.gov.uk marks up ("1st<Character
  # Name="NonBreakingSpace"/>October 2010": SI 2010/2169 art.4)
  defp node({:xmlElement, :Character, _, _, _, _, _, _, _, _, _, _}, acc, in_quote),
    do: node({:xmlText, [], 0, [], ~c" ", :text}, acc, in_quote)

  # a block of text ends a word: list items' blocks were glued ("regulation
  # 18; and" + "regulation 22" read "andregulation 22": SI 1998/1856
  # reg.8(1); Waste, Water and Climate 2026-11-26)
  defp node({:xmlElement, :Text, _, _, _, _, _, _, children, _, _, _}, acc, in_quote),
    do: collect(children ++ [{:xmlText, [], 0, [], ~c" ", :text}], acc, in_quote)

  defp node({:xmlElement, name, _, _, _, _, _, attrs, children, _, _, _}, acc, in_quote) do
    cond do
      name in @notes ->
        acc

      # a number outside a quote is the provision's own; inside, the inserted
      # provision's ("5A")
      name in @numbers and not in_quote ->
        acc

      name in @quoted ->
        collect(children, acc, true)

      # an inserted provision's number, kept apart from its words ("5A The …")
      name in @numbers ->
        collect(children ++ [{:xmlText, [], 0, [], ~c" ", :text}], acc, in_quote)

      # (an inline element with an id is words, not a provision: "Act
      # <Citation id=…>2005 (asp 13)</Citation>" had lost its year, so a law
      # named earlier read as the law amended — 2026 c.18 s.148 on MSA 1995;
      # Maritime Safety 2026-11-06)
      not in_quote and provision?(name, attrs) ->
        acc

      true ->
        collect(children, acc, in_quote)
    end
  end

  defp node(_other, acc, _in_quote), do: acc

  defp provision?(name, attrs),
    do: name not in @inline and Enum.any?(attrs, &(elem(&1, 1) == :id))

  defp content({:xmlElement, _, _, _, _, _, _, _, children, _, _, _}), do: children

  defp squash(parts),
    do: parts |> Enum.reverse() |> Enum.join() |> String.replace(~r/\s+/u, " ") |> String.trim()
end
