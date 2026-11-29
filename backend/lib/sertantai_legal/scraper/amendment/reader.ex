defmodule SertantaiLegal.Scraper.Amendment.Reader do
  @moduledoc """
  An amending provision read once into amendment rules (amendment-rules
  AR-03), for the laws its notes point to (`laws`: one hop from our rows) —
  the row-driven matchers (LR-08 `Target` / `RepealTable`, deleted at AR-04)
  turned round: the targets they would accept, expanded at read time.

  - **The law:** the nearest text naming any law decides — the instruction,
    its context nearest first, the container's title, then the text before
    (its Part's earlier provisions, the Part's headings, earlier Parts)
    (LR-41); it must name the law (title and year, chapter, or a defined term
    meaning it).
  - **Quoted provisions:** an insertion or substitution reaches the paths its
    quote numbers — a provision's ([11A], [11A, 1]), the named brackets then
    the path ((2) + [ca]), or paths numbered from the substituted subsection
    ("for subsection (3) substitute— (3)(a)": LR-43). The operation is the
    quoting clause's (`Operation.of_quoted/1`).
  - **Named provisions:** a provision named with no brackets is the whole
    provision; with brackets, every combination of the brackets named
    ("subsection (5), paragraphs (b) and (c)"). An insertion reaches only
    what it quotes or names as inserted ("In subsection (1) … insert" is
    where, not what). A quote's own provision is never reached as a named one.
  - **Repeals tables:** a line naming a section, a range, its brackets, or
    words in it ("In section 40, the words …").
  - **Level:** words-level when the instruction quotes or names words,
    definitions or entries; else whole provisions.

  The note is a pointer (which provisions to read); the date is the
  commencement ruleset's. Pure.
  """

  alias SertantaiLegal.Scraper.Amendment.Rule

  alias SertantaiLegal.Scraper.Amendment.Reader.{
    AmendmentTable,
    Brackets,
    Clauses,
    Commencing,
    EuSpelling,
    LawNamed,
    ModifyingSchedule,
    NewNumbers,
    RepealTable,
    Scope,
    Targets,
    WholeLaw
  }

  alias SertantaiLegal.Scraper.AmendingLaw.{Doc, Operation, ScheduleRefs, Text}

  @type law_ref :: %{
          law_name: String.t(),
          title: String.t() | nil,
          year: String.t(),
          number: String.t(),
          kind: :section | :regulation | :article | :order | :rule
        }

  # "shall have effect as if … were omitted", "be read as if": a
  # modification, not an amendment (SI 1974/2013 Sch. 2 para. 15)
  # — "has effect as if", "shall apply … as if", "applies … as if",
  # "shall continue to apply … as if" too, in the instruction's own words
  # (Jason 2026-11-06, option A: SI 1995/3128 reg.10(3) on MSA 1995 s.97(1))
  # (also "shall have effect, in relation to mergers after …, as if", and
  # the as-if form's own verb "there were substituted", before any lead-in
  # dash — never inside an inserted text that reads so (SI 1994/73 reg.2,
  # WSI 2019/414 reg.6(2)(b)(ii), not SI 2019/414 reg.8(4)(b); Waste,
  # Water and Climate 2026-11-26); "shall have effect subject to the
  # modifications specified in that Schedule" (SI 1974/1885 reg.2(b);
  # Settle, 2026-11-28; its Schedule: `ModifyingSchedule`)
  @modification ~r/\b(?:(?:have|has|having) effect|be read|be construed|appl(?:y|ies|ying)\b[^.;]{0,200}?)\s*,?\s+as if\b|\b(?:have|has|having) effect\b[^.;]{0,200}?,\s*as if\b|^[^—–]*?\bthere\s+were\s+(?:substituted|inserted|omitted)\b|\b(?:have|has|having)\s+effect\s+subject\s+to\s+the\s+(?:following\s+)?modifications?\b/i
  # … but older drafting inserts a provision so ("The Factories Act 1961
  # shall have effect as if the following section were inserted after
  # section 10 thereof:— 10A": EMASA 1972 s.3, CV-06 S7); its target is held
  @as_if_inserted ~r/\bhave effect as if the following (?:sections?|subsections?|regulations?|paragraphs?) (?:were|was) inserted\b/i

  # "The provisions set out in Part I of Schedule 4 shall be substituted for
  # Part VIII of …" (EReA 1999 s.7), "The section set out in Part I of
  # Schedule 1 to this Act shall be inserted after section 35 of …" (1982
  # c.53): the quote is the amending law's own Schedule (AR-05); "is amended
  # as set out in Schedule 1" points to the Schedule's instructions instead
  @set_out ~r/\bset out in (?:Part ([IVXLC\d]+[A-Z]?) of )?Schedule ([\dA-Z]+)\b(?: to th(?:is|ese) \w+)?,? (?:shall be|is|are) (?:substituted for|inserted (?:after|before)) (?:the )?(?:Part|Chapter|sections?|regulations?|articles?|rules?)\b/i

  # a bracket is a number, a letter or two, or a roman numeral — never a
  # word ("(interpretation)": a one-word caption, AR-07)

  # an Order's articles carry LAT's reg. prefix (`:order`: only an EU law's
  # are art.), so "In article 11, for paragraphs (2) to (4)" is reg.11's
  # (WSI 2013/755 on the Natural Resources Body for Wales Order 2012)
  @prefix %{section: "s", regulation: "reg", article: "art", order: "reg", rule: "rule"}

  @doc "The LAT prefix of a law kind's provisions (`:order` → \"reg\")."
  @spec prefix(atom()) :: String.t()
  def prefix(kind), do: Map.fetch!(@prefix, kind)

  @doc """
  The law ref of a law name and its title (`kind` from its LAT prefix: "s",
  "reg", …); `articles: true` for a `reg.` law whose provisions are articles
  (an Order: kind `:order`).
  """
  @spec law_ref(String.t(), String.t() | nil, String.t(), keyword()) :: law_ref()
  def law_ref(law_name, title, prefix, opts \\ []) do
    [_, _type, year, number] = String.split(law_name, "_", parts: 4)
    kind = %{"s" => :section, "reg" => :regulation, "art" => :article, "rule" => :rule}[prefix]

    kind =
      if kind == :regulation and (opts[:articles] == true or order?(title)),
        do: :order,
        else: kind

    %{law_name: law_name, title: title, year: year, number: number, kind: kind || :section}
  end

  # an Order's provisions are articles, though legislation.gov.uk ids its
  # rows "regulation-" (SI 2024/1130: "After article 25(3) insert— (4)"
  # read as art.4 — SI 2025/678 art.3(3); Waste, Water and Climate
  # 2026-11-26)
  defp order?(title), do: is_binary(title) and title =~ ~r/\bOrder$/

  @doc """
  The rules an amending provision (`id` in `doc`, its defined `terms`)
  states for `laws`: a repeals table's lines, else a single provision's
  instruction — never a whole Schedule or Part read as one.
  """
  @spec read(Doc.t(), String.t(), map(), [law_ref()]) :: [Rule.t()]
  def read(doc, id, terms, laws) do
    if ModifyingSchedule.within?(doc, id),
      do: [],
      else: doc |> read_provision(id, terms, laws) |> EuSpelling.rows_spelling(laws)
  end

  defp read_provision(doc, id, terms, laws) do
    cond do
      repeal_table?(doc, id) ->
        repeal_table(doc, id, laws)

      provision?(id) ->
        with([] <- instruction(doc, id, terms, laws), do: items(doc, id, terms, laws))

      # a Schedule's amendments table (amending Schedules, 2026-11-27)
      true ->
        AmendmentTable.rules(doc, id, terms, laws)
    end
  end

  # a pointer to a provision whose own words change nothing ("Section 125
  # of the Factories Act 1961 shall be modified as follows—"): its items do
  # (SI 1988/1655 reg.23(a)–(c), CV-06 S7)
  defp items(doc, id, terms, laws),
    do: Enum.flat_map(Doc.children(doc, id), &read_provision(doc, &1, terms, laws))

  defp provision?(id), do: Text.top?(id, true)

  @doc "Each Schedule's introducing section (`AmendingLaw.ScheduleRefs.references/1`)."
  @spec references(Doc.t()) :: %{String.t() => String.t()}
  defdelegate references(doc), to: ScheduleRefs

  @doc "Each Schedule paragraph's Part, by the paragraph's id (`AmendingLaw.ScheduleRefs.parts/1`)."
  @spec parts(Doc.t()) :: %{String.t() => String.t()}
  defdelegate parts(doc), to: ScheduleRefs

  @doc "The provision giving effect to a Schedule (`AmendingLaw.ScheduleRefs.reference/2`)."
  @spec reference(Doc.t(), String.t()) :: String.t() | nil
  defdelegate reference(doc, id), to: ScheduleRefs

  @doc "The rules an instruction (`id` in `doc`) states for `laws`."
  @spec instruction(Doc.t(), String.t(), map(), [law_ref()]) :: [Rule.t()]
  def instruction(doc, id, terms, laws) do
    case Text.of(doc, id) do
      %Text{} = text ->
        source = %{law: doc.law_name, ref: id, text: text.instruction}

        WholeLaw.rules(text, terms, laws, source) ++
          (text
           |> Clauses.with_parent_verb()
           |> set_out(doc)
           |> of_text(Doc.title(doc, id), terms, Scope.laws(doc, id, text, terms, laws), source))

      _ ->
        []
    end
  end

  # an instruction quoting nothing, whose block is set out in its own
  # Schedule: the provisions that Schedule (or its Part) quotes, gathered
  # from the elements under it (each quote sits in a wrapper with its own id)
  defp set_out(%Text{inserted: [], instruction: i} = text, doc) do
    case Regex.run(@set_out, i) do
      [_, part, schedule] ->
        block =
          if part == "", do: "schedule-#{schedule}", else: "schedule-#{schedule}-part-#{part}"

        paths =
          for id <- doc.ids,
              id == block or String.starts_with?(id, block <> "-"),
              %Text{inserted: ins} <- [Text.of(doc, id)],
              path <- ins,
              uniq: true,
              do: path

        %{text | inserted: paths}

      nil ->
        set_out_beside(text, doc)
    end
  end

  defp set_out(text, _doc), do: text

  # "after subsection (2) insert the subsection set out in sub-paragraph
  # (2)": the block is in that sub-paragraph of the same provision (2005
  # c.14 Sch.3 para 3(1)(b); "(2)" had read as the subsection inserted —
  # CV-S06 B4)
  defp set_out_beside(%Text{id: id, instruction: i} = text, doc) do
    with [phrase, n] <-
           Regex.run(~r/\bset\s+out\s+in\s+(?:sub-?paragraph|subsection)\s+\((\w+)\)/iu, i),
         true <- Text.top?(id, true),
         top = Text.top(id),
         %Text{inserted: [_ | _] = paths} <- Text.of(doc, "#{top}-#{n}") do
      %{text | inserted: paths, instruction: String.replace(i, phrase, "set out")}
    else
      _ -> text
    end
  end

  @doc "The rules an instruction's `text` (its containers' titles, nearest first, or one title) states for `laws`, with `source` on each."
  @spec of_text(Text.t(), String.t() | [String.t()] | nil, map(), [law_ref()], map()) :: [
          Rule.t()
        ]
  def of_text(%Text{} = text, title, terms, laws, source) do
    case if(no_change?(text), do: nil, else: Clauses.operation(text)) do
      {_, _} ->
        texts =
          Enum.map(
            [text.instruction | Enum.reverse(text.context)],
            &(&1 |> Clauses.unquote_words() |> Clauses.no_effect_asides())
          ) ++ heading_place(title)

        # (captions aside there too: "In Schedule 6 (fees payable in
        # connection with the Ionising Radiations Regulations 2017 etc.)"
        # names no law amended, SI 2023/247; yield, 2026-11-28)
        before =
          Stream.map(
            text.before,
            &(&1
              |> Clauses.unquote_words()
              |> Clauses.uncaptioned()
              |> Clauses.no_entry_names()
              |> Clauses.uncapped())
          )

        # the laws named, found once for every law offered (run time,
        # 2026-10-25: found per law, 24× over for ukpga 1995/25); a caption
        # describes a provision, never names the law amended ("In section 1
        # (application of Part I of Health and Safety at Work etc. Act 1974
        # …)" under "The Offshore Safety Act 1992 shall be amended":
        # Petroleum Act 1998 Sch. 4 para 33)
        uncaptioned = Enum.map(texts, &(&1 |> Clauses.uncaptioned() |> Clauses.no_entry_names()))
        # a heading in capitals names its law too ("SCHEDULE 2 MODIFICATIONS—THE
        # FACTORIES ACT 1961": SI 1974/1941, CV-06 S7)
        titles = Enum.map(List.wrap(title), &Clauses.uncapped/1)
        named = LawNamed.named(Stream.concat(uncaptioned ++ titles, before), terms)

        for law <- laws,
            Enum.any?(named, &LawNamed.law_named?(&1, law)),
            rule <- rules(text, texts, law, source, terms),
            do: rule

      nil ->
        []
    end
  end

  # the provision a heading names as amended, the place where nothing nearer
  # names one ("Amendment of Regulation 18: Registration …" over "For
  # paragraph (5) substitute— (5) (5A)": reg.18(5), never reg.5 — NISR
  # 2006/280 reg.12(4); Waste, Water and Climate 2026-11-26)
  @heading_place ~r/^Amendments?\s+(?:of|to)\s+((?i:sections?|regulations?|articles?|rules?)\s+\d+[A-Z]*)\b(?!\s+of\b)/u
  defp heading_place(title) do
    case title |> List.wrap() |> List.first() do
      t when is_binary(t) ->
        case Regex.run(@heading_place, t, capture: :all_but_first) do
          [place] -> [place]
          nil -> []
        end

      _ ->
        []
    end
  end

  # one rule per operation (AR-08): each clause of a mixed instruction
  # ("omit “either”; and at the end insert—") its own level, brackets and
  # numbers; the quote is the clause's that introduces it
  defp rules(text, texts, law, source, terms) do
    text = eu_paragraphs(text, law.kind)
    asideless = Clauses.no_effect_asides(text.instruction)
    entryless = Clauses.no_entry_names(asideless)

    # a table's entry placed by nothing else in the instruction or its
    # parents ("omit the
    # entry for section 22;", "In the entry for sections 6A to 6E of the
    # Road Traffic Act 1988, in the third column …"): its table's provision
    # is not told, never a sibling's or the context's (Environmental
    # Protection F5, 2026-11-10)
    own =
      Enum.map(
        [entryless | Enum.map(text.parents, &Clauses.no_entry_names/1)],
        &(&1 |> Clauses.unquote_words() |> Clauses.no_captions())
      )

    if entryless != asideless and Targets.numbers(own, law.kind) == :none,
      do: [],
      else:
        entry_rules(
          %{text | instruction: Clauses.no_schedule_entries(entryless)},
          texts,
          law,
          source,
          terms,
          text
        )
  end

  # an EU Article's bare paragraphs bracketed once, before the clauses
  # split, as its rows name them: a sub-item under "Article 3 is amended
  # as follows" ("In paragraphs 11, 13 and 14, for …") and the second
  # clause of "in paragraph 2, …, for … substitute … and for … substitute"
  # keep their paragraph (SI 2019/590 reg.91(4), SI 2021/543 reg.3(3)(b),
  # SI 2019/696, SI 2019/720 Sch.2 para.17: had read as the Article; step
  # close, 2026-11-28)
  defp eu_paragraphs(%Text{} = text, :article),
    do: %{
      text
      | instruction: Brackets.eu_paragraphs(text.instruction, :article),
        parents: Enum.map(text.parents, &Brackets.eu_paragraphs(&1, :article))
    }

  defp eu_paragraphs(text, _kind), do: text

  # (`written`: the instruction as written, before its asides go — "in the
  # text of section 22 … as it has effect as substituted by that regulation"
  # is a made-text aside but tells an applied section: SI 2015/1936)
  defp entry_rules(text, texts, law, source, terms, written) do
    clauses = text |> Clauses.clauses() |> LawNamed.scoped(texts, law, terms)

    if applied_sections?(written, law.kind),
      do: applied_rules(text, written, clauses, law, source),
      else: own_rules(text, clauses, law, source)
  end

  # an instrument whose regulations apply an Act's sections as modified
  # ("Section 414 applies to LLPs, modified so that it reads …"), amended
  # in the sections' own words ("In section 414 …, for subsection (3)
  # substitute—", "Omit section 410"): words in the regulation the lead
  # names, never its provisions, and no quote placed (SI 2016/575 on SI
  # 2008/1911: 113 rules on reg.9(2)(c)(i), a made-up reg.397 …; Waste,
  # Water and Climate 2026-11-26)
  @applied_section ~r/^\s*(?:\([a-z0-9]+\)\s*)?(?:In|For|Omit|After|Before)\s+(?:the\s+(?:inserted\s+|substituted\s+)?)?sections?\s+\d+[A-Z]*\b/u
  @own_place ~r/\b(?:regulations?|articles?|rules?)\s+\d|\bparagraphs?\s+\(/iu
  # (and under "in the modified section 479A—" or "in the substituted
  # section 78A(5)": the brackets after it are the section's, the place
  # the regulation at the brackets named before — SI 2019/177 reg.50, WSI
  # 2018/725 reg.3(4))
  # (or "in the modified version of section 446", "in section 382(3) … as
  # applied to LLPs by that regulation", "in the text of section 22 of the
  # 2002 Act as it has effect as substituted by that regulation": SI 2021/153,
  # SI 2024/1303, SI 2015/1936)
  @applied_phrase ~r/\b(?:in|for)\s+the\s+(?:modified|substituted|inserted)\s+(?:text\s+of\s+|version\s+of\s+)?sections?\s+\d|\bin\s+sections?\s+\d[^,;—–]*?\bas\s+applied\s+to\b|\bin\s+the\s+text\s+of\s+sections?\s+\d/iu

  defp applied_sections?(%Text{instruction: i, parents: parents}, kind)
       when kind in [:regulation, :article] do
    plain = Enum.map([i | parents], &plain/1)
    near = Enum.take(plain, 2)

    Enum.any?(plain, &(&1 =~ @applied_phrase)) or
      (Enum.any?(near, &(&1 =~ @applied_section)) and not Enum.any?(near, &(&1 =~ @own_place)))
  end

  defp applied_sections?(_text, _kind), do: false

  defp plain(s), do: s |> Clauses.unquote_words() |> Clauses.no_captions()

  # (only where the lead names the regulation: else the reading as it was)
  defp applied_rules(text, written, clauses, law, source) do
    p = @prefix[law.kind]
    before = applied_brackets(written)

    case {Enum.filter(clauses, &(&1.numbers != [])), lead_number(written)} do
      {[], nil} ->
        own_rules(text, clauses, law, source)

      {[], n} ->
        lead_rules(written, Brackets.ref(p, [n | before]), law, source)

      {held, _} ->
        for c <- held,
            op = Clauses.operation(c.text),
            op != nil,
            do: %{
              Targets.rule(law, Enum.map(c.numbers, &Brackets.ref(p, [&1 | before])), op, source)
              | level: :words
            }
    end
  end

  # the regulation and the section in one clause ("In regulation 4 (…), in
  # the text of section 22 of the 2002 Act …, after subsection (2)
  # insert—": SI 2015/1936): words in that regulation
  defp lead_rules(text, ref, law, source) do
    case Clauses.operation(text) do
      nil -> []
      op -> [%{Targets.rule(law, [ref], op, source) | level: :words}]
    end
  end

  # the provision of the amended law named before the applied section's
  # phrase ("In regulation 4 (…), in the text of section 22 …": "4"), or nil
  @lead_number ~r/\b(?:regulations?|articles?|rules?)\s+(\d+[A-Z]*)\b/iu
  defp lead_number(%Text{instruction: i, parents: parents}) do
    chain = Enum.map_join(Enum.reverse(parents) ++ [i], " ", &plain/1)

    with [before, _] <- Regex.split(@applied_phrase, chain, parts: 2),
         [_, n] <- Regex.run(@lead_number, before) do
      n
    else
      _ -> nil
    end
  end

  # the brackets named, outermost first, before the applied section's
  # phrase ([] when the clause opens with the section)
  defp applied_brackets(%Text{instruction: i, parents: parents}) do
    chain = Enum.map_join(Enum.reverse(parents) ++ [i], " ", &plain/1)

    case Regex.split(@applied_phrase, chain, parts: 2) do
      [before, _] -> Targets.brackets(%Text{id: nil, instruction: before})
      [_] -> []
    end
  end

  defp own_rules(text, clauses, law, source) do
    p = @prefix[law.kind]
    tops = text.inserted |> Enum.map(&hd/1) |> Enum.uniq()
    quoting = Targets.quoting_clause(clauses)

    quoted =
      case quoting do
        nil ->
          nil

        # the provisions a quote makes are one tree, its top the change
        # (`:quoted`); a named provision's brackets are readings of one
        # place (CV-S06 B5)
        c ->
          case Targets.rule(
                 law,
                 Targets.quoted_targets(c, p),
                 Operation.of_quoted(Clauses.captionless(c.text)),
                 source
               ) do
            nil ->
              nil

            # a quote numbering provisions makes them whole ("for “.”
            # substitute— (m) …; (n) …": CV-S06 B7) — not a definition's
            # own lettered paragraphs, which are words in the provision
            # defining ("after the definition of “x” insert— “y” means (a) …")
            r ->
              whole? =
                c.text.inserted != [] and
                  not (Clauses.no_word_caption(c.text.instruction) =~ ~r/\bdefinitions?\b/i)

              %{r | treatment: :quoted, level: if(whole?, do: :provision, else: r.level)}
          end
      end

    named =
      for c <- clauses,
          op = Clauses.operation(c.text),
          op != nil,
          # an insertion reaches only what it quotes or names as inserted
          targets = Targets.clause_targets(c, op, p, tops),
          do: Targets.rule(law, targets, op, source)

    named = Enum.map(named, &in_definition(&1, text))
    Enum.reject(NewNumbers.split(quoted, named) ++ named, &is_nil/1)
  end

  # under a parent naming a definition ("in the definition of “x”— for
  # paragraph (a), substitute— (a) …") the place named is a limb of the
  # definition (`:in_definition`: words in the provision defining where the
  # law holds no row for it; CV-S06 round 4, COSHH reg.2(1) by SI 2015/21)
  defp in_definition(nil, _text), do: nil

  defp in_definition(rule, text) do
    if Enum.any?(text.parents, &(Clauses.uncaptioned(&1) =~ ~r/\bdefinitions?\b/i)),
      do: %{rule | treatment: :in_definition},
      else: rule
  end

  # ── repeals tables (Reader.RepealTable) ─────────────────────────────

  @doc "The rules a repeals table (`id` in `doc`: a Schedule of repeals) states for `laws`; [] when not a table."
  defdelegate repeal_table(doc, id, laws), to: RepealTable

  @doc "True when the element is a repeals table."
  defdelegate repeal_table?(doc, id), to: RepealTable

  defp modification?(s), do: s =~ @modification and not (s =~ @as_if_inserted)

  # a commencement naming what an amendment inserts changes nothing ("the
  # following regulations come into force on 1 June 2025— regulation 6,
  # insofar as new regulation 3(1)(a) … to be inserted into the 2018
  # Regulations": SSI 2025/165 reg.1(4), Environmental Protection F3,
  # 2026-11-10): a parent's commencing lead-in (`Reader.Commencing`)
  # (in the instruction's own words: "omit “and as if references …”" is
  # an amendment)
  defp no_change?(%Text{instruction: i, parents: parents}) do
    modification?(Clauses.unquote_words(i)) or
      Enum.any?(
        parents,
        &(&1 |> Clauses.unquote_words() |> Commencing.lead_in?())
      )
  end
end
