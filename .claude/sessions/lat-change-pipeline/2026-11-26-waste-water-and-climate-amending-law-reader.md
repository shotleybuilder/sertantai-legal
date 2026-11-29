---
session: 'Waste, Water and Climate: Amending-law reader'
status: closed
opened: '2026-11-26'
closed: '2026-11-29'
outcome: partial
family: 'Waste, Water and Climate (round)'
summary: >
  The round's amending-law reader step: four writes (first, Settle twice, close), seven misread classes fixed test first in
  the Settle and the close beside the three named sessions' work; every gate of the round and the four switched families
  PASS (round 808 groups named), golden 27/27, catalogue accepted. The step close FAILs only on other steps' checks
  (Sources 19, Extent reader 9, checked rows, stale labels), raised one issue per step (#206-#209).
bugs:
  - pattern: "Amending laws first read in this step lack Schedules, feeds or introductions in the store (19: SI 2019/583 Schedules for EU 2007/1497, asp 2012/5 feed, SI 1999/416 introduction …)"
    category: amending-sources-not-held
    module: sources
    affected: 19
    fix: "mix lat.sources --family F --fetch on Jason's go"
    step: "Sources"
    status: open
    issue: 206
  - pattern: "No-bound extent groups not named for amending laws first read in this step (9 groups: SI 2019/583 law_no_powers 18 changes, introduction not held; 2013 c.22 unread statement …)"
    category: extent-no-bound-new-amenders
    module: amending_law/extent
    affected: 9
    fix: "After the Sources fetch, re-run the extent check and name or fix what is left"
    step: "Extent reader"
    status: open
    issue: 207
  - pattern: "CLP Art.37(7)-(9) ended in GB by SI 2019/720's 1-5 substitution (2020-12-31) are not revived by SI 2026/484's later E+W+S substitution of Article 37 (7 checked rows)"
    category: revival-after-territorial-ending
    module: change_vocabulary/label
    affected: 7
    fix: "Revive a row ended in one territory when an ancestor's later whole substitution there shows its text"
    step: "Label fold"
    status: open
    issue: 208
  - pattern: "An amending change dated from the amending law, not the order commencing it (NISI 1997/1774 reg.7(3) by 2005 c.15 Sch.17: 2005-04-07, not 1.4.2006 by SI 2006/378; NISR 1993/37 reg.6(3)(b) by SR 2003/152: 2003-04-25, not 30.5.2003)"
    category: amending-change-dated-by-amender
    module: commencement/amending.ex
    affected: 2
    fix: "Date by the order or clause stage commencing the amending provision; review both checked rows' expectations"
    step: "Commencement reader"
    status: open
    issue: 209
  - pattern: "The amendment catalogue's fixture is behind the notes table: the same 1,436 amending laws and 161 patterns, but 34 more provisions read (15,008 → 15,042) and 14 patterns' counts changed"
    category: fixture-behind-store
    module: test/fixtures/amendment_patterns
    fix: "Fixed: --accept over every family's 1,092 laws after the last reader fix (2,322 amending laws, 214 patterns, 0 unclassified); five held moves on Jason's decision (3b74c86d, Waste, Water and Climate 2026-11-27)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "AmendingLaw.Pointer.parse word parsing drops the item before '(with', unnumbered 'Sch. para. N', adds '(with …)'/other laws' provisions, splits deep refs"
    category: pointer-word-parsing
    module: amending_law/pointer.ex
    fix: "Fixed: the item before \"(with …)\" kept and the aside never read; the other forms already read right (Waste, Water and Climate 2026-11-26)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Pointer.refs_in reads the same affecting text as the feed in ReadPass, PatternSource and Primary; how it reads a range is unchecked"
    category: pointer-refs-range
    module: amending_law/pointer.ex
    fix: "Fixed: a range names each provision in it (ss. 3-5, (1)-(3), (a)-(c)), else its two ends; Markup reader and Sources gates read at the Settle rebuild"
    step: "Amending-law reader"
    status: fixed
  - pattern: "'Part IV (drainage works) of the 1999 Regulations is revoked' stored as a repeal of the whole law (SSI 2017/114 reg.50(1) on SSI 1999/1)"
    category: part-revoked-read-whole-law
    module: amendment/reader/whole_law.ex
    fix: "Fixed: a roman Part is a provision"
    step: "Amending-law reader"
    status: fixed
  - pattern: "An Act's title is cut at the first year inside it, as Orders.act_title/2 did (SI 2015/1637 matched as the Deregulation Act 2015)"
    category: act-title-cut-at-inner-year
    module: amendment/read_law.ex
    fix: "Fixed: ReadLaw.own_title/2 drops only the law's own year and a register note after it (40 UK LAT titles)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A quote restating its regulation's number ('For regulation 3(1) there shall be substituted— 3 (1) …') read as reg.3(3)(1) (NISR 2007/165; EP-K6 NISR 2015/231)"
    category: quote-restates-its-regulation-number
    module: amendment/reader/targets.ex
    fix: "Fixed: \"For regulation 3(1) substitute— 3 (1) …\" is reg.3(1)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Items with no verb of their own under 'The following provisions are repealed—' give no rule (2011 c.20 s.47(a), s.109(1)(a); asp 2015/13 s.1(2)(a)); the wide form over-reaches on 'the remaining provisions of Part 5 of that Act'"
    category: verbless-items-under-repeal-lead
    module: amendment/reader/clauses.ex
    fix: "Fixed: every item starting with its own numbered provisions takes the lead's verb"
    step: "Amending-law reader"
    status: fixed
  - pattern: "An amended law's title printed with no space before its year ('Regulations (Northern Ireland)1995') is not resolved, so the instruction's changes are placed on the previous paragraph's law (NISR 2007/247 Sch.10 para.3, amending NISR 1995/345, placed on NISR 1995/340 reg.2(1) and reg.17)"
    category: amended-title-glued-to-year
    module: amendment/reader/law_named.ex
    fix: "Fixed: the title pattern allows no space after \"(Northern Ireland)\""
    step: "Amending-law reader"
    status: fixed
  - pattern: "An amending provision's list items read twice, under the paragraph's id and again under the numbered list's (SI 2013/3113 reg.94(2): regulation-94-2-a…d and regulation-94-a…d); the second copy is left apart by the merge"
    category: list-items-read-twice
    module: amendment/reader
    fix: "No fault: two provisions, reg.94(1)(a)–(d) for the Environment Agency and reg.94(2)(a)–(d) for SEPA, amend the same paragraphs"
    step: "Amending-law reader"
    status: fixed
  - pattern: "\"except in so far as it extends to Northern Ireland\" on a repeal: its territory not read (repeal labelled everywhere)"
    category: as-it-applies-territory
    module: amending_law/extent
    fix: "Moved: an amendment rule carries no territory; an amending provision's territory is the Extent reader's"
    step: "Amending-law reader"
    status: fixed
  - pattern: "'X is omitted (as it applies in relation to England and as it applies in relation to Wales)' read as England only (SI 2019/458 reg.3(3)(a)(i) on EA 1995 s.41(1)(c))"
    category: as-it-applies-territory-read-short
    module: amending_law/extent
    fix: "Moved: an amendment rule carries no territory; an amending provision's territory is the Extent reader's"
    step: "Amending-law reader"
    status: fixed
  - pattern: "The note-date gap filler takes an amending law's extent as default, then powers, then competence, never the extent stated on the whole Act (`Extent.stated`, Decision 3), so an Act stating no clause gives no territory to the dates it fills"
    category: note-date-ignores-stated-extent
    module: amending_law/extent
    fix: "Moved (plan): territory, Extent.stated"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A territorial staged commencement of an amending provision is carried as one partial date, not as stages: the later territories' days are not held (EPA 1990 Part IIA: Scotland 2000-07-14, Wales 2001)"
    category: territorial-stages-as-stages
    module: commencement/
    fix: "Moved (plan): dates of stages are the Commencement reader's"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Shared amending-law document readers (amending_law/text.ex, doc.ex) sit in 5–8 reader versions, so an amendment-only reading change stales commencement and extent rules too: EP's two zero-diff re-reads of 798 laws cost about 25 min each, and one text.ex edit a corpus read, four commencement passes, four title searches and 27 fetches (change D, EP retrospective)"
    category: shared-reader-version-cascade
    module: commencement/
    fix: "Moved (plan): since the stamps session it reaches only the order reader and the catalogues"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Amending reader '#dropped' repeal attributes sub-provisions inserted later (by another law) to the earlier substituting law: SI 2011/1885 reg.7(1) substitutes reg.19 of SI 2009/1348 with (1)-(2); (3)-(4) inserted later by SI 2020/1111 reg.8(4) are stored as repealed by 2011/1885 (siblings 19(1A), 19(3), 19(4) alike)"
    category: dropped-repeal-credits-later-insertions
    module: amendment/reader
    fix: "Known limit (RULES): a made number cannot be told from a later one without the made text; labels right (each row starts at its 2020 insertion). One law"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A whole-law rule ('*', NISR 2012/179 reg.33(1) revoking NISR 2007/31) makes no change: the law text's claims never reach the 40 provisions the feed's revocation is placed on"
    category: whole-law-rule-makes-no-change
    module: amendment/
    fix: "Known limit (RULES): labels right, the feed carries the revocation (10 rules)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Extended golden: a repeal by a later consolidation is not held, so the row stays in force (e.g. Factories Act 1937 c.67 s.108(1)(a), repealed by the Factories Act 1961 on 1962-04-01; got in force to now)"
    category: golden-consolidation-repeal-missing
    module: sources
    fix: "Known limit; next place Sources: the Factories Act 1961 Seventh Schedule is itself repealed, the revised text holds dots only; needs the made text held"
    step: "Amending-law reader"
    status: fixed
  - pattern: "Repealing schedules held only as PDF (6 laws) or in forms not read (27 rows): their rows hold no repeal"
    category: repeal-schedules-pdf-only
    module: sources
    fix: "Known limit until Sources holds text for them (39 rows); SI 1995/2586 confirmed PDF only at the fetch"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A row whose text is gone in the law ('[Repealed]' or dots only) has no held repeal for every territory it covers, so the new label reads in force (Mines and Quarries Act 1954 s.63, repealed by SI 1974/2013 Sch.1 Pt.I; Explosives Act 1875 s.119, only its NI repeal held)"
    category: text-gone-no-repeal-held
    module: amendment/
    fix: "Known limit by Decision 1 b (167 rows)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A law named only in an aside caption (\"(which amends the Land Drainage Act 1991)\", \"(which implies … section 101 of the Local Government Act 1972 etc)\") took the rules (2021 c.30 s.95, 1999 c.29 s.40(3))"
    category: caption-names-law
    module: amendment/reader/law_named.ex
    affected: 2
    fix: "Fixed: an aside caption names no law"
    step: "Amending-law reader"
    status: fixed
  - pattern: "An inserted definition holding an as-if list is read as 12 rules; the right reading is one, words inserted in reg.5(1) (SI 2019/414 reg.8(4)(b))"
    category: inserted-definition-as-if-list
    module: amendment/reader
    affected: 1
    fix: "Known limit (RULES): one law, below the triage size"
    step: "Amending-law reader"
    status: fixed
  - pattern: "A defined short title (\"CEMA 1979 is amended as follows\") is not resolved, so the rules go to another law the provision names (2023 c.30 s.339–340: Finance Act 2009; stored Finance Act 2021)"
    category: defined-short-title-unresolved
    module: amendment/reader/law_named.ex
    affected: 1
    fix: "Known limit (RULES): one law, below the triage size; a defined-terms fix if a second law shows it"
    step: "Amending-law reader"
    status: fixed
  - pattern: "\"except in so far as it extends to Northern Ireland\" on a repeal: its territory not read (repeal labelled everywhere) [re-homed from the Amending-law reader, 2026-11-26]"
    category: as-it-applies-territory
    module: amending_law/extent
    fix: "Moved: an amendment rule carries no territory; an amending provision's territory is the Extent reader's"
    step: "Extent reader"
    status: open
  - pattern: "'X is omitted (as it applies in relation to England and as it applies in relation to Wales)' read as England only (SI 2019/458 reg.3(3)(a)(i) on EA 1995 s.41(1)(c)) [re-homed from the Amending-law reader, 2026-11-26]"
    category: as-it-applies-territory-read-short
    module: amending_law/extent
    fix: "Moved: an amendment rule carries no territory; an amending provision's territory is the Extent reader's"
    step: "Extent reader"
    status: open
  - pattern: "The note-date gap filler takes an amending law's extent as default, then powers, then competence, never the extent stated on the whole Act (`Extent.stated`, Decision 3), so an Act stating no clause gives no territory to the dates it fills [re-homed from the Amending-law reader, 2026-11-26]"
    category: note-date-ignores-stated-extent
    module: amending_law/extent
    fix: "Moved (plan): territory, Extent.stated"
    step: "Extent reader"
    status: open
  - pattern: "A territorial staged commencement of an amending provision is carried as one partial date, not as stages: the later territories' days are not held (EPA 1990 Part IIA: Scotland 2000-07-14, Wales 2001) [re-homed from the Amending-law reader, 2026-11-26]"
    category: territorial-stages-as-stages
    module: commencement/
    fix: "Moved (plan): dates of stages are the Commencement reader's"
    step: "Commencement reader"
    status: open
  - pattern: "Shared amending-law document readers (amending_law/text.ex, doc.ex) sit in 5–8 reader versions, so an amendment-only reading change stales commencement and extent rules too: EP's two zero-diff re-reads of 798 laws cost about 25 min each, and one text.ex edit a corpus read, four commencement passes, four title searches and 27 fetches (change D, EP retrospective) [re-homed from the Amending-law reader, 2026-11-26]"
    category: shared-reader-version-cascade
    module: commencement/
    fix: "Moved (plan): since the stamps session it reaches only the order reader and the catalogues"
    step: "Commencement reader"
    status: open
  - pattern: "Extended golden: a repeal by a later consolidation is not held, so the row stays in force (e.g. Factories Act 1937 c.67 s.108(1)(a), repealed by the Factories Act 1961 on 1962-04-01; got in force to now) [re-homed from the Amending-law reader, 2026-11-26]"
    category: golden-consolidation-repeal-missing
    module: sources
    fix: "Known limit; next place Sources: the Factories Act 1961 Seventh Schedule is itself repealed, the revised text holds dots only; needs the made text held"
    step: "Sources"
    status: open
  - pattern: "Repealing schedules held only as PDF (6 laws) or in forms not read (27 rows): their rows hold no repeal [re-homed from the Amending-law reader, 2026-11-26]"
    category: repeal-schedules-pdf-only
    module: sources
    fix: "Known limit until Sources holds text for them (39 rows); SI 1995/2586 confirmed PDF only at the fetch"
    step: "Sources"
    status: open
  - pattern: "Settle classes: a lettered Article lost its letter (Omit Article 58a read as 58); an inserted EU Article's title number unread (Article 37A); a table of places crossed numbered columns (SI 2014/1771 Sch.2); a Schedule of modifications read as 42 text changes (SI 1974/1885); an EU 'after paragraph 3 insert' read as Article 3A"
    category: settle-misread-classes
    module: amendment/reader, amending_law/text.ex, amending_law/listed_places.ex
    affected: 119
    fix: "Fixed 35a7b513 (tests in settle_forms_test)"
    step: "Amending-law reader"
    status: fixed
  - pattern: "An EU Article's bare paragraph lost under a lead or in a second clause ('In paragraph 2a' read as Article 50; SI 2021/543 reg.3(3)(b)'s second change on Article 3), and a one-word (definitions) caption deciding the level (SI 2021/904 reg.3 read as words)"
    category: eu-bare-paragraph-under-lead
    module: amendment/reader.ex, reader/brackets.ex, reader/clauses.ex
    affected: 30
    fix: "Fixed 321604f3: eu_paragraphs before the clause split; lettered numbers; no_word_caption only where the place is a number"
    step: "Amending-law reader"
    status: fixed
  - pattern: "REACH Article 3's definition rows hold no CLML id (136 of 1,322 rows), so the vocabulary's held set lacks them and a words change read right on 3(11), (13), (14) is lifted to Article 3 (SI 2019/758 Sch.1 para.4(6), (9); checked row Art.3)"
    category: eu-rows-without-xml-id
    module: lat_parser
    affected: 3
    fix: "Named known limit (RULES); the parse to give EU definition rows their ids"
    step: "LAT parser"
    status: open
decisions:
  - what: "Fix the Settle's five new misread classes before closing (a)"
    why: "Each over the triage size in this reader's code; the first Settle gates showed them"
    result: "119 rules in 35 laws corrected; second Settle write 0 failed, gates PASS after 89 names"
  - what: "Write the 89 gate names and accept the catalogue with asp 2019/15 s.1's move (a)"
    why: "Every group read in its words; the move is a right reading (s.A1 inserted)"
    result: "All five gates PASS; AmendmentPatternsTest 480/480"
  - what: "Restamp after the commit's auto-format"
    why: "ReaderVersion hashes raw text; a whitespace re-wrap staled every index"
    result: "2,075 laws re-read, 0 changed"
  - what: "At the failed step close: fix this reader's two new classes, raise the rest one issue per step (Jason)"
    why: "Two checked rows moved by this reader's misreads; the rest are other steps' (Sources, Extent, Label fold, Commencement)"
    result: "Close write 16 laws as previewed; #206-#209 raised"
metrics:
  writes: { first: 873, settle_1: 2076, settle_2: 2076, close: 2075 }
  round_gate: { groups: 808, named: 808 }
  switched_gates: { fire_and_ohs: 191, environmental_protection: 292, maritime_safety: 114, occupational: 158 }
  operation_agreement: { round: 93.4, fire_and_ohs: 93.0, environmental_protection: 91.8, maritime_safety: 95.8, occupational: 91.6 }
  golden: { pass: 27, of: 27 }
  checked_rows: { baseline_changed: 46, close_changed: 56 }
  step_close: { sources: 19, extent_reader: 9, checked_rows: 56, stale_laws: 565 }
lessons:
  - title: "Format before the write, never at the commit"
    detail: "The pre-commit hook re-wrapped targets.ex after the Settle write; ReaderVersion hashes raw file text, so every amending law's index went stale with no reading changed (25-minute restamp)."
    tag: tooling
  - title: "The step close's checked rows find misreads the gates do not"
    detail: "REACH 3(45)(a) and Article 3 moved only in the checked rows; a right reading (CLP Art.37's GB ending) can also move them, a later step's fault. Trace each new changed row by its stored changes."
    tag: data
  - title: "A one-word caption can be the only sign of words"
    detail: "Dropping '(definitions)' fixed EU numbered insertions but turned 'at the appropriate places insert' and 'omit the second subparagraph' into provisions; the full preview caught both before the write."
    tag: data
  - title: "Hand fixtures that pass without the fix test nothing"
    detail: "Twice here (the table of places, REACH Art.3): the real law's context was missing; a reader fixture's law title also needs no year or the reader returns []."
    tag: tooling
artifacts:
  - backend/lib/sertantai_legal/scraper/amendment/reader/modifying_schedule.ex
  - backend/test/sertantai_legal/scraper/amendment/reader/settle_forms_test.exs
  - backend/data/reports/amending-reader/wwc/review-settle.md
  - backend/data/reports/amending-reader/wwc/step-close-2.txt
depends_on:
  - 2026-11-26-waste-water-and-climate-extent-reader.md
  - 2026-11-27-amending-law-reader-yield.md
enables:
  - "Waste, Water and Climate: Merge"
  - "Sources fetch #206, then Extent reader #207"
---

# Session: Waste, Water and Climate: Amending-law reader (CLOSED)

## Problem

Step 6 of the round. Each amending provision's own words must give the right amended law, targets, operation and level for the round's 565 built laws.
- 873 amending laws are stale: 598 never read and 275 read by older code. They are behind 327 builds.
- The gate shows 256 groups (737 changes) not named, before any write.
- The step's parked bugs, 26 distinct, are fixed in this step or accounted for.

## Todo

- ✅ 1. Measure: session and baselines (read-only): pre-flight, `lat.stale --reasons`, the round's strata, yardstick and gate, and the four switched families' strata and gates
- ✅ 2. Measure: write 1 (restore point and the index tar; `lat.reread --family "Waste, Water and Climate" --run`, 873 laws; Jason's go). Then FAILED lines, strata, yardstick, gate and golden
- ✅ 3. Find: the fetch list (amending laws not held; repeals Schedules held only as enacted), fetched once on Jason's go
- ✅ 4. Find: the 15 parked bugs' reach (round and corpus); review every L group not named, widest first; Decisions; `--write` names
- ✅ 5. Fix: the gate's `fix:` classes and the 15 parked bugs, test first; field diff per fix; `--preview --all` after the last (twice). Then suspend for the three named sessions (suspended 2026-11-27: EU article naming first)
- ✅ 6. Fix: catalogue cold dry run to a scratch copy, held moves to Jason, `--accept` (two cold runs; five moves decided (a); `3b74c86d`)
- ✅ 7. Settle: the last write after the last reader commit (restore point); round and switched families rebuilt; golden 27/27; gates PASS; final yardstick; `mix test`, Credo diff, Dialyzer
- ✅ 8. Check and close: `mix lat.step_close`; RULES, WORKFLOW §6, the skill's history, gotchas; meta row; bugs updated; commits by path; step report; no push unless asked

## Pass rule (fixed)

The approved plan is `~/.claude/plans/gleaming-doodling-matsumoto.md` (2026-11-26).

1. `mix lat.stale --family "Waste, Water and Climate" --reasons` shows no `:amending_reader`.
2. The round's gate prints PASS: every L group named, D groups known by coverage unless reviewed. Reasons are in `backend/data/reports/amending-reader/wwc/`.
3. `AmendmentPatternsTest` passes, and each form fixed has a unit test (`reader/waste_water_climate_forms_test.exs`). The catalogue is a cold dry run first, and held moves go only on Jason's decision.
4. Every shared reader change is read in the field diff. After the last fix, `--preview --all` is matched against the write's changed laws.
5. The switched families (Fire and OH&S, Environmental Protection, Maritime Safety, Occupational) are rebuilt and gated PASS, no worse than their baselines.
6. Golden 27/27 at every Settle.
7. `mix test` has 0 failures; the Credo diff, Dialyzer and the hooks are clean.
8. The yardstick is recorded after write 1 and after the last write.
9. Every parked Amending-law reader bug is fixed, moved to its named session or owning step, or kept with its size, reason and next place.
10. The step close is recorded: every reader gate through this step PASS, and the other failures parked with their owners.

**Triage size:** 10 changes, or two or more laws.

**Frozen:**
- `golden.exs`;
- the checked-row fixtures;
- `amendment_patterns/expected.json`'s held expectations.

## Parked for this step

There are 33 entries; 26 are distinct (7 were logged twice).
- **Fixed in this session: 15.** These are 6 one-law wordings, 6 wider forms, the 2 switched-family gate groups and the catalogue fixture.
- **Three named sessions inside this step, run between Fix and Settle: 4 bugs.**
  - "Amending-law reader: EU article naming";
  - "Amending-law reader: amending Schedules" (with the Part-less naming);
  - "Amending-law reader: yield" (no rule from a provision read; coverage).
- **Re-homed or kept with a reason: 7.**
  - note-date extent → Extent reader;
  - territorial stages → Commencement reader;
  - the version cascade → Commencement reader;
  - repealing schedules held as PDF: kept;
  - text gone, no repeal held: kept (Decision 1 b);
  - the golden consolidation repeal: read in todo 4.

**The previous close** (Extent reader) failed on Checked rows 46 (Commencement reader) and Stale laws 565 (labels, Store and build). Both are out of scope.

## Dependencies

- ✅ Waste, Water and Climate: Extent reader (closed 2026-11-26)
- ✅ Amending-law reader readiness review, stamps, step procedures (closed 2026-11-26, pushed `088d260b`)

## Parking list

## Baseline (todo 1, before any write)

The reports are in `backend/data/reports/amending-reader/wwc/baseline-*.txt`.

**Pre-flight:**
- compile, architecture tests and golden (27/27) PASS;
- checked rows FAIL 46, already parked with the Commencement reader (`order-commencement-read-partial`, `earlier-amending-provision-dated-by-amender`).

**Stale** (`lat.stale --reasons`):
- **the round:** 565 of 565 builds are stale on the change register's code version. That version moved with the step procedures session's `text_amenders.ex` and `text_effect.ex`, so every built law is stale (1,261 of 1,261). 327 builds are stale on `:amending_reader`, behind 598 laws never read and 275 on old code. Extent readings: 0 stale.
- **store-wide:** 734 builds on `:amending_reader` (602 laws never read, 1,222 on old code).

| Family | A | D | L | Gate groups | Not named |
|---|---|---|---|---|---|
| Waste, Water and Climate (the round) | 10,702 | 1,026 | 1,584 | 699 | 256 |
| Fire and OH&S | 2,553 | 236 | 363 | 182 | 2 |
| Environmental Protection | 3,229 | 375 | 382 | 268 | 2 |
| Maritime Safety | 1,381 | 70 | 160 | 91 | 1 |
| Occupational | 1,394 | 108 | 406 | 137 | 1 |

**The round's yardstick** (26,548 text changes):
- operation: agree 10,752, differ 849, the law's text only 1,711, legislation.gov.uk only 13,236 (agreement where both state it 92.7%);
- level: agree 11,566, differ 232.

**The switched families' unnamed groups.** They are on builds made before this step; they are reviewed after the Settle rebuild.
- Fire and OH&S: law text only, repealed provision ×37 and repealed words ×2, both by SI 1974/2013.
- Environmental Protection:
  - law text only, repealed provision ×3, by SSI 2009/221;
  - no operation, substituted words ×3, by 1999 c.28 (the parked EP group was a different one).
- Maritime Safety: no operation, substituted provision ×1, by SI 1999/1704.
- Occupational: no operation, substituted words ×1, by 1997 c.42 (parked).

**Tooling note:** EP's register family is "ENVIRONMENTAL PROTECTION". The name lookup is case-sensitive, so `--family "Environmental Protection"` raises.

## Write 1 (todo 2)

- **Restore point:** `restore-points/2026-11-26-wwc-amending-w1`, with the six tables and `amendment-index-wwc-amending-w1.tar.gz`.
- **The chain** (`lat.reread --run`): 873 amenders read (154 s), the round's 565 built (175 s, 0 FAILED), then the stale check (31 s). 6 min in all; the log is `wwc/write-1.log`.
- **Stale:** the change register is at 0 for the round, with no `:amending_reader` laws. Labels 565 are out of date on `labels_version` (Store and build's).
- **Strata:** A 10,707, D 1,031, L 1,692 (from 1,584). The gate has 717 groups, 203 not named (from 256).
- **Yardstick:** agree 10,753, differ 855, the law's text only 1,822, legislation.gov.uk only 13,229. Agreement 92.6%; level agree 11,572, differ 234.
- **Golden:** 27/27.

## Fetch list (todo 3)

From `lat.sources --family --all` (`wwc/w1-sources.txt`) and the round's text amenders with no text held:
- **Sources' one failure:** `UK_ukpga_2023_30` orders, not fetched (backlog, for SI 2001/838).
- **13 amending laws not held** (17 changes on the round's laws):
  - NISR 2003/543;
  - SSI 1999/58 and SSI 2003/531;
  - 2012 c.14;
  - SI 1974/762, 1986/564, 1995/2586 (folders, no files), 1998/1701, 1999/416, 1999/3441, 2009/225 and 2019/1109.
- **Repeals Schedules held only as enacted:** found in the review (todo 4). Any found are added before the one fetch.
- **None were found in the review.** The Factories Act 1961's repeal Schedule is the opposite case: it is held only as revised, with its text repealed, so the made text would be needed. That is Sources' work (see the parked bugs table).
- **Fetch, Jason's go (2026-11-26):** `clml.fetch --laws <the 12> --whole`, then `lat.sources --laws UK_uksi_2001_838 --fetch`. The logs are `wwc/fetch-amenders.txt` and `wwc/fetch-orders.txt`. The newly held amenders are read by the Settle write.
- **Result:**
  - 11 of the 12 amending laws are held. Five returned 404 on Schedules: they have none (NISR 2003/543; SI 1986/564, 1998/1701, 1999/3441, 2009/225).
  - SI 1995/2586 has no XML body; legislation.gov.uk holds it only as PDF. It is a known limit, with no text to read.
  - The 2023 c.30 orders: fetched, 1 of 1, so Sources' failure is cleared.

## Review 1 (todo 4)

The report is `backend/data/reports/amending-reader/wwc/review-1.md`.
- **What was read:** all 203 groups not named after write 1 (605 changes, all L). Every group was read in its amending provision's words.
- **44 groups hold a misread:** 11 classes, 118 changes, 25 amending laws.
- **The other 159 read right.** legislation.gov.uk holds no record, or no operation; 16 of them are heading changes, by design.

**Fetch list:** no repeals Schedules held only as enacted were found in the review. The list stays as todo 3 gives it.

### Decision 1: the 11 misread classes

- **Question:** fix all 11 classes in this session, or name the small ones known limits?
- **Aim:** `binds-on-date`. Each misread puts a false change on a provision: a false repeal, insertion or substitution, so the label is wrong on the date picked. 65 changes are lists read crossed; every class is the reader's own code.
- **Options:**
  - (a) fix all 11, test first, the widest first: lists crossed, a quote's numbers at the top, Schedule lead-in lost, a Part on the regulation before it, "the inserted section", earlier amending provisions, asides, "delete and substitute", "as if", words lost, a heading's omission;
  - (b) fix the 4 classes over the triage size (lists crossed, quote numbers, a Part on the regulation before it, "the inserted section") and name the 7 small ones known.
- **Recommendation: (a).** Since 2026-11-19 a step's own small classes are fixed, not named (your rule). Several classes are forms the reader will meet again in every family, such as "delete … and substitute" and "the inserted section". The session makes the fixes. A Fable fixer would be used only if one will not land, and then only on your approval.

### Decision 2: names for the 203 groups

- **Question:** write the names now?
- **Options:**
  - (a) the 44 groups as `fix: <class> (review 1)`, then the 159 by standard (`--name-standard --review … --write`). The names are re-read after the Settle write; a fixed group's changes move or vanish.
  - (b) wait until after the fixes.
- **Recommendation: (a).** The gate then shows only what the fixes leave, and a new group after the Settle write stands out.

**Decisions 1 and 2: (a) on both** (Jason, 2026-11-26: "Go on both").
- The names were written: 44 `fix:`, 159 by standard. The gate shows only the 44 `fix:` groups.
- `--name-standard` had overwritten the 44 `fix:` names. Fixed test first in `StandardStatus.proposals/2`: a reviewed status wins.

## Fix (todo 5)

Tests are in `test/sertantai_legal/scraper/amendment/reader/waste_water_climate_forms_test.exs`.

| Class | Cause, at its source | Module |
|---|---|---|
| A list of places read crossed | bracket ranges in an item ("12(3) to (5)") | `Reader.Targets` |
| | ";" between items | `Reader.Targets` |
| | the list under "In each of the following provisions …—" | `Reader.Targets` |
| | an Order's articles | `Reader.Targets` |
| | another place's brackets ("Schedule 1 paragraph 8(2)(b)") | `Reader.Targets` |
| | list items' blocks glued ("andregulation 22") | `AmendingLaw.Text` |
| A quote's numbers at the top | `<ExternalLink id>` dropped as a provision | `AmendingLaw.Text` |
| | an Order by its title (rows id'd "regulation-") | `Reader.law_ref` |
| | the heading's "Amendment of Regulation 18" as the place | `Reader` |
| | no number and a bracket place | `Reader.Targets` |
| | a quoted Schedule | `Reader.Targets` |
| A Part on the regulation before it | a Part is its own place (`pt.N`) | `Reader.LawNamed`, `Reader.Targets.own_part/1` |
| | a Schedule's Part is left to the amending Schedules session | |

**Field diff, list fix:** `wwc/fix-a-preview.txt`, `wwc/fix-a-diff.json`.
- 1,104 amending laws read, 24 changed, 30 rules; every one a targets change, none gained or lost.
- All 30 were read: crossed readings gone, missing items read (reg.16(1), s.76B, reg.32(1)).
- SI 2008/1482 reg.8 was wrong before and is wrong after: its asides "as amended by regulations 5(2) to 5(4)" and "inserted by regulation 6(2)" name the amending law's own regulations. It is in the aside class.

**The other classes, test first** (each red, then green):

| Class | Fix | Module |
|---|---|---|
| A Schedule's lead-in lost, "the inserted section N", an earlier amending provision (most of it) | text an amendment made is no place of the law it names: "the inserted/substituted section …", "in the text of … as inserted by", "the words inserted into …" | `Reader.Clauses.no_made_text/1`, `Reader.Scope` |
| "Delete X and substitute Y" | one substitution: never cut, and the operation is substituted | `Reader.Clauses`, `AmendingLaw.Operation` |
| A heading's omission, "the amendments made to … cease" | words, the heading or the amendments | `AmendingLaw.Operation` (`@words_subject`) |
| "As if" | "shall have effect, in relation to …, as if"; "there were substituted" as the instruction's own verb, before any lead-in dash | `Reader` (`@modification`) |
| An aside as a place | "as substituted by subsection (4)", "inserted by regulation 6(2)", "Subject to paragraph (2)," (in parents too) | `Reader.Clauses`, `Reader.LawNamed` |
| Words lost, read whole | an inline quote with "substitute", its words in the parent or lost; never "for paragraph 1, substitute" | `Reader.Clauses.inline_words?` |

**Held catalogue moves, for Jason at todo 6.** All eight are right readings, where the held expectation was no rule or a coarser one.
- NISR 2022/302 reg.4(2) and reg.4(3), under "Amendment of regulation 3 (…)": the heading place.
- NISR 2019/111 reg.4: "For the heading to Part 5, substitute …" gives Part 5's words.
- asc 2025/4 s.75(2): "In the heading of Part 2 …" gives Part 2's words.
- 2021 c.30 s.95(2)(b)(ii): anaw 2016/3 s.83(2)(b) words substituted, where before it gave s.83(5B) inserted and s.83(5C).
- SI 2004/1822 Sch. para.3(2)(a)(i): "omit the comma and substitute “and”" is one substitution (the class's operation).
- SI 2019/649 reg.6(3)(b): "omit “a Member State” … and substitute" gives words, not the provision.
- SI 2019/649 reg.6(9): "for the title, substitute" gives Article 10's words (the heading), not the provision.
- NISR 2007/247 Sch.10 para.3 (5 examples: para.3(a)(i), (ii), (iv), (x) and (b)): each held as "law unnamed, no rule"; now NISR 1995/345's rules, by the glued-year fix.

**The 15 parked bugs** (tests in the same file, "parked bugs fixed in this step"):

| Bug | Outcome | Why |
|---|---|---|
| Quote restating its regulation's number (NISR 2007/165, NISR 2015/231) | fixed | "For regulation 3(1) substitute— 3 (1) …" is reg.3(1) (`Reader.Targets`) |
| Title glued to its year, "(Northern Ireland)1995" | fixed | the title pattern allows no space (`Reader.LawNamed`) |
| Title cut at an inner year (SI 2015/1637) | fixed | `ReadLaw.own_title/2` drops only the law's own year, and a register note ("(repealed …)") or full stop after it. It reaches 40 UK LAT laws' titles, all now their own |
| "Part IV … is revoked" read as the whole law (SSI 2017/114) | fixed | a roman Part is a provision (`Reader.WholeLaw`) |
| Verbless items under "The following provisions are repealed—" | fixed | every item starting with its own numbered provisions takes the lead's verb, caption or none (`Reader.Clauses`) |
| Pointer word parsing | fixed | the item before "(with …)" kept, the aside's provisions never read; the other forms already read right (`AmendingLaw.Pointer`) |
| Pointer ranges | fixed | a range names each provision in it ("ss. 3-5", "(1)-(3)", "(a)-(c)"), else its two ends. `Pointer` is shared: the Markup reader and Sources read through it, so their gates are read at the Settle rebuild |
| "(as it applies in relation to England and … Wales)" read as England only | moved: Extent reader | a rule carries no territory; an amending provision's territory is `amending_law/extent*` |
| "except in so far as it extends to Northern Ireland" on a repeal | moved: Extent reader | the same |
| List items read twice (SI 2013/3113 reg.94) | no fault | two provisions: reg.94(1)(a)–(d) (its (1) has no id) for the Environment Agency, reg.94(2)(a)–(d) for SEPA, amending the same paragraphs |
| `#dropped` repeal crediting later insertions (SI 2011/1885 on SI 2009/1348 reg.19) | known limit | the reader can't tell a made number from a later one without the made text; the labels are right (each row starts at its 2020 insertion). One law |
| Whole-law rule makes no change (10 rules) | known limit, as written | the labels are right (the feed carries the revocation) |
| Golden consolidation repeal (Factories Act 1937 s.108(1)(a)) | known limit; next place Sources | the 1961 Act's Seventh Schedule is itself repealed: the revised text holds dots only. Needs the made text held |
| Amending gate groups not named ×2 (EP, Occupational) | todo 7 | named or fixed at the Settle gates |
| Catalogue fixture behind the store | todo 6 | fixed: `--accept`, `3b74c86d` |

**Field diff, all fixes (`wwc/fix-b-*`).** The round: 1,104 amending laws, 527 pairs. The regression list: 418 laws, 507 pairs, 204 of them not in the round. Every pair was read, one line each (scratch `pairs.txt`, 876 lines, by amending law).
- **Right:** the fixes landing as meant.
  - Lists and ranges read item by item; quotes under their provision; Parts as `pt.N`.
  - Made text dropped (2014 c.21, 2015 c.20, 2025 c.18 and c.34 moved to the law really amended).
  - The glued title (NISR 2007/247 → NISR 1995/345); verbless repeal items (asp 2014/3 Sch.3 para.16(2): 19 sections; asp 2015/13; 2020 c.1).
  - "Delete … and substitute"; as-if forms dropped; heading Parts.
  - Doubled stored rules read once (SI 2017/304, SI 2015/1360, SI 2023/911, 2017 c.4: "lost" rules were the stored duplicates).
- **Regressions and new misreads found, each fixed test first:**
  1. An aside stripped inside quoted words: 1994 c.19 Sch.15 para.40(b), `omit “as amended by subsection (1) above”`, read as a provision repeal. Asides are now read outside quotes only.
  2. An aside eating past ")" to the verb: 2002 c.40 s.267(2) and 2010 c.29 Sch.4 para.23(3) lost right rules. An aside's refs now hold balanced brackets and stop at a lone ")".
  3. "Part 1 of Schedule 6" read as the law's Part 1, because `of Schedule` was case-sensitive (2003 c.44, 2010 c.15, 2015 c.26, 1988 c.54, 1994 c.28). And "in the application of Part 1 of the Act" (2021 c.30 s.64(3)(b)).
  4. A title holding another law's title was split: "Water Services etc. (Scotland) Act 2005 (…) Order 2005" lost SI 2005/3172's rules (2013 c.24 Sch.6, 2024 c.13 Sch.30). A title now runs to its own year.
  5. A law named only in an aside caption took rules (the parked Land Drainage Act item, and 1999 c.29 s.40(3) on the Local Government Act 1972): two laws, at the triage size. A "(which …)", "(as …)" or "(inserted by …)" caption now names no law.
- **Left as they are, with reasons:**
  - SI 2003/956 Sch.10 on SI 2002/2686: wrong before (reg.3) and none now. The Rules' rows are named `reg.`, so "rule 17" names no number: a yield gap, for the yield session.
  - SI 2019/720 Sch.2 on both REACH and CLP: the EU article naming session's.
  - "For the title to Part 1 substitute" read as the provision, not words (2013 c.24 Sch.5 para.65): one provision, below the triage size.
- **Held move 14:** 1994 c.28 s.5(2)(a). The held "s.4A substituted" came from "Part II of Schedule 4" read as a Part; it is gone now.

**Field diff after the five fixes (`wwc/fix-c-*`, then `fix-d` on the 18 laws touched).** 247 pairs new and 67 gone since `fix-b`. Every one was read:
- **Right:**
  - the five fixes as meant: SI 2005/3172 named again; captions name no law; Schedule Parts dropped; the quote kept in 1994 c.19;
  - the newly fetched amenders read for the first time (2012 c.14, asp 2004/6, SI 1999/416, SSI 2003/531);
  - 2014 c.21 Sch.7 para.132/146 moved from the Water Industry Act 1991 to the Acts really amended (2003 c.37, 2010 c.29);
  - 1995 c.25 Sch.22 para.37 moved from 1990 c.43 to 1989 c.14;
  - SI 2019/453's wrong extra words rule on s.96(11B) gone.
- **A sixth regression, fixed:** an aside inside a caption, "(as amended by section 19 of the Armed Forces Act 2021)", was no longer stripped once asides stopped at ")". The caption's law was then named, so 2022 c.32 s.195 (9 rules), 1994 c.39 Sch.13 para.80 (3) and SI 2019/453 lost their law. An aside now ends at a lone ")" too; all came back, and 1994 c.39 para.80(9) also gives s.115(3) repealed, as its words say.
- **New misread, below the triage size:** 2023 c.30 s.339–340 "CEMA 1979 is amended": the defined term is not resolved, so its rules go to the Finance Act 2009 (stored: Finance Act 2021). Both readings are wrong; it is one law, so it stays a known limit for now (bug entry below).

**Preview of every amending law (`wwc/fix-all-*`, Jason's go).** 3,298 amending laws, 1,619 changed pairs. 692 pairs from 111 laws lay outside the round and the regression list; every one was read.
- **Right:**
  - Laws named for the first time under their own titles (the title fix): SI 2011/983, SI 2012/973, SI 2000/1335, the VAT Act 1994 changes in 1997 c.16, SI 1992/36, SI 2019/270, SI 2022/1260 and others.
  - Part headings at `pt.N`; Part substitutions with the quote's new numbers inserted (the decided rule).
  - List items placed one by one; "there were inserted/substituted" modifications dropped (2020 c.7).
  - Schedule paragraphs no longer read as sections (1997 c.16 Sch.5).
- **Four new classes, each fixed test first** (`09736d11`, `e6a89d70`):
  1. An SI whose regulations apply Act sections as modified, amended in the sections' words ("In section 414 …, for subsection (3) substitute—" under "Regulation 12 is amended"; "in regulation 34A, in the modified section 479A—"). It is now words in the regulation, at the brackets named before the phrase. SI 2016/575 and SI 2019/177 on SI 2008/1911 (131 rules), WSI 2018/725 and SI 2016/562. Exposed by the title fix, with "(Application of Companies Act 2006) Regulations 2008" now named whole.
  2. A Part beside a provision insertion read as the Part inserted ("After Part 3 … insert—", "In Part 1, after Chapter 4, insert—"): 50 rules in about 40 laws. Also "Chapter N of Part M" and "In Part 18, in regulation 59, omit …" read as the whole Part. Now no Part rule.
  3. The restated-number fix over-reached: "For regulation 4(4) substitute— (4) (a) …" (NISR 2000/87) and "For regulation 3 (application) substitute— 3 (1) …" (SI 2020/362, SI 2023/787, SI 2021/1316, SI 1995/738) lost their place. A quote restates its number now only when it goes on with the bracket named.
  4. The title pattern stopped at a year inside the law's own bracket.
- **Left:**
  - SI 2009/2093 reads VAT Sch.8's Group 17 as s.1. A Schedule's Group: for the amending Schedules session.
  - 2023 c.30 "CEMA 1979": the known limit above.
- **Previews after these fixes:** `fix-e` to `fix-h`, over the laws each fix reaches (stored rules by SQL, every law with a Part rule) and the regression list. Every pair read; all right.
- **Second preview of every amending law (`wwc/fix-all2-*`, 2026-11-27, Jason's go).** 1,561 pairs: 183 new and 219 gone since the first. 76 new pairs lay outside the targeted previews, and 15 gone pairs came from laws they didn't cover. Every one was read:
  - The gone pairs are the restated-number over-reach going back to the stored whole-regulation readings (SI 2014/469 ×3, SI 2014/1771, SI 2016/912, SI 2018/396 …): right.
  - The new pairs are SI 2021/153 and SI 2024/1303 moving from the Companies Act 2006 to the LLP regulations, which their leads name: right. Two more applied-section wordings ("in the modified version of section 446", "in section 382(3) … as applied to LLPs") still gave the section's brackets; fixed test first (`02153cb3`) and previewed (`fix-i`): words in each regulation.
- **Catalogue dry run 1** (`wwc/catalogue-dry-2026-11-27-1.txt`; 1,092 laws, the four switched families and the round; cold, 627 s). 2,322 amending laws and 32,785 provisions, 0 unclassified. 214 patterns: 55 new, 2 no longer seen. 5 examples read differently from expected; the other held moves rotated out as examples. Every new pattern's examples were read:
  - **Right:** verbless list items under a repeal lead; "in the inserted paragraph …, for … substitute" read as words; 2003 c.37 Sch.7 para.13, where the Environment Act 1995 is only the substituting law, now on 1991 c.57 s.222(11) alone.
  - **Two applied-section wordings misread** (3 laws, 28 rules), fixed test first (`69a2d8ab`):
    - SI 2015/1936's "in the text of section 22 … as it has effect as substituted by that regulation" was cut as a made-text aside before the check saw it.
    - SI 2012/2301 reg.20's "section 479 of the 2006 Act as applied to LLPs" named the Companies Act. Its 21 rules there go; regs 4–19, which amend the Act, stand.
    - Previewed in `fix-j`, `fix-k` and `fix-l` and the regression list. WSI 2018/725 reg.5 is now words in reg.8(3).
  - **For the named sessions:** Schedule wordings ("Delete paragraph 6 and replace", "in Part C of section 2.2, omit—") and "after that revoked paragraph, insert—" give no rule (yield). SI 2012/2301 is not offered SI 2008/1911, so reg.20's right rules are not read (yield: a pointer not held).
  - **Below the triage size:** WSI 2013/755 Sch.2 para.468(2)(b), "the section 10(3A) to be inserted into that Act", read as s.10(3A) inserted: one provision, a named known limit.
  - **1994 c.28 s.5(2)(a), one of the five changed examples:** "as respectively inserted and substituted by Part II of Schedule 4 to the 1988 Act" had read "inserted" from the aside. Fixed test first (`f49d651b`, `fix-m`); the other ten laws with such asides are unchanged. Two parts remain, each a known limit of one provision: Schedule 1's "paragraph 4(a) and (d)" lends s.4A(1) its brackets (a Schedule paragraph, the amending Schedules session's), and the Merchant Shipping (Oil Pollution) Act 1971 is read beside the 1974 Act that "of the 1974 Act" names.
  - The dry run was stopped and runs again (`catalogue-dry-2026-11-27-2.txt`) after the three fixes.

**Decision: the catalogue's held moves (todo 6, 2026-11-27).**
- **Question:** the second cold dry run (`wwc/catalogue-dry-2026-11-27-2.txt`; 1,092 laws, 2,322 amending laws, 32,785 provisions, 0 unclassified) has 5 examples reading differently from their held expectation, plus 55 new patterns and 2 no longer seen. Should `--accept` write them as the new expectations?
- **Aim:** `binds-on-date`. Each amending provision's own words give the right law, place, operation and level.
- **The five, each checked in the text:**
  - NISR 2007/247 Sch.10 para.3(a)(x): no rule → words inserted in NISR 1995/345 (the glued-year fix names the law).
  - 1994 c.28 s.5(2)(a): inserted+repealed+substituted → words repealed (the "as respectively inserted and substituted" aside).
  - 2021 c.30 s.95(2)(b)(ii): subsections inserted → words substituted ("in each of the inserted subsections … for … substitute").
  - SI 2019/649 reg.6(3)(b): provision+words → words ("omit … and substitute").
  - SI 2019/649 reg.6(9): provision substituted → title words, plus paragraphs 1 and 2 substituted.
- The other nine held moves listed above have rotated out as examples. Their laws read as decided there, and the catalogue no longer holds them.
- **Options:**
  - (a) Accept all five and the 55 new patterns (`--accept`), closing the fixture bug.
  - (b) Accept the new patterns only, and keep the five held.
- **Recommendation:** (a). Each is the right reading by the text, and option (b) would leave `AmendmentPatternsTest` failing on right readings.
- **Decided (Jason, 2026-11-27): (a).** `--accept` (warm, 17 s) wrote the 55 patterns; it keeps held expectations, so the five moves were written into `expected.json` by value. `AmendmentPatternsTest` 435/435; the reader suite 744/744 (`3b74c86d`).

**Parking list**
- Amending-law reader: SI 2019/414 reg.8(4)(b). An inserted definition holding an as-if list is read as 12 rules; the right reading is one, words inserted in reg.5(1). One law, below the triage size; a known limit unless a field diff shows it wider.
- Amending-law reader: the Land Drainage Act 1991 is named only in a caption, "(which amends the Land Drainage Act 1991)" (2021 c.30 s.95), and still takes rules. Its reach is to be read in the field diff.

## Named session closed: EU article naming (2026-11-27)

`2026-11-27-amending-law-reader-eu-article-naming.md`, code `764fd74e`. Six EU classes fixed (row spelling, quoted Articles, EU titles naming other laws, a paragraph's point, words to a held Article in the vocabulary); fresh EU rules with no held target 61 of 3,860 (from 581 plus 345 two-law provisions); nothing outside EU law changed. For the Settle: the vocabulary change (`Readers.AmendingLaw`) reaches EU laws in the switched families, so rebuild them in the same write and read their gates; the catalogue cold run will see the EU rules' new targets. Next: amending Schedules, on Jason's go.

## Named session closed: amending Schedules (2026-11-27)

`2026-11-27-amending-law-reader-amending-schedules.md`, code `15f092d2`. The 396 amending laws' Schedules fetched into the store; six classes fixed (Part-numbered and unnumbered Schedules read with their leads, a lead's brackets, a capital "Etc." title, amendments tables, conditions naming no law). Schedule-made text changes met by a rule: 45.2% → 74.9% (18,907 → 31,324), on fresh reads of every amending law; no rule lost.
- **For the Settle:** every amending law re-reads (the reader stamp changed; the 396 fetched laws' index fingerprints changed too). Eight catalogue examples now read rules where they read none, for the cold dry run: 1975 c.71 Sch.15 para.2 and para.12; asp 2019/15 Sch. para.2 and para.5; asp 2007/6 Sch. para.8(a); SI 1996/973 Sch. para.19(2); NISR 2010/160 Sch.5; SI 2008/960 Sch.3.
- **For the yield session:** "In each of the provisions listed in sub-paragraph (3)—" (SI 2026/386, about 330 changes); short names and abbreviations under a naming heading (2009 c.10 "ICTA"); the read-with-no-rule (3,688) and not-read (3,435) Schedule groups are not Schedule-specific.
- **With Sources (open):** an amending law's Schedules are needed only on the feed's backlog (`amending-schedules-not-needed`).

**Yield session closed (2026-11-28, `2026-11-27-amending-law-reader-yield.md`).** Round and switched families: 20,968 of 24,726 feed text changes met (84.8%, from 81.1%); every family 74.6%. Ten fix batches, test first; the stamps of this reader and the Commencement, Order, Feed and Markup catalogues are stale (`listed_places.ex`, `eu_dated_title.ex` added). **Catalogue drifts for the cold dry run: 24**, each read right (the 8 from amending Schedules, 10 from yield batches 1–4, 6 asp 2014/3 Sch.3 para.29 on the Environment Act 1995). Parked for this step: NISR 2016/146's "Title | Reference | Extent of amendment" table (44 round changes), about 200 round changes in ten unprobed groups. Next: the cold dry run, then Settle.

**Jason 2026-11-28:** the yield's 84.8% is the publishable figure; the 22 groups left go to a later version (January deadline), recorded in RULES' yield block, AMENDING-LAW-READER §6, WORKFLOW §6 check 7 and the measures register.

**Decision: the catalogue's held moves after the named sessions (2026-11-28).**
- **Question:** the cold dry run (`yield/catalogue-dry-2026-11-28.txt`; 1,092 laws, 2,322 amending laws, 34,552 provisions, 0 unclassified, 627 s) reads 11 examples differently from expected (24 in `AmendmentPatternsTest`, which reads the pruned examples), plus 31 new patterns and 9 no longer seen (compound operations now listed in another order). Should `--accept` write them?
- **Aim:** `binds-on-date`.
- **What moved:** every one of the 24 goes from no rule to rules, or from unnamed to named: Schedule leads with their law (asp 2014/3 Sch.3 para.29, 7; SSI 2015/347's amenders, 3), Part-less and unnumbered Schedules (1975 c.71 Sch.15, asp 2019/15, asp 2007/6), tables (NISR 2010/160 Sch.5, SI 2008/960 Sch.3, NIA 2011/23 Sch.4, SI 2010/680), per-law lists (SI 2018/1221), listed places (asc 2026/5), "omit … and insert" (SI 2017/1149). Each was read in the text: right. One carries a named limit: 2025 c.18 s.70(8)(b) is now placed right (SSI 2004/520 reg.11(7)) but "for “were omitted” substitute" still reads as a repeal (RULES known limit).
- **Options:** (a) accept all, the limit named; (b) hold s.70(8)(b) as `pending` and accept the rest.
- **Recommendation: (a).** The class's operation was already "repealed" before the move; the move only adds the right place.
- **Decided (a), Jason 2026-11-28:** `--accept` (`yield/catalogue-accept-2026-11-28.txt`) wrote the 31 new patterns and dropped the 9; the 11 held moves were written into `expected.json` as the dry run read them (NIA 2011/5 s.5(2)(b) drifted only after the regenerated examples; right: words substituted and inserted). `AmendmentPatternsTest` 481/481; full suite 13,031/13,032 (one flaky, passed on rerun). Code `bce30c8a`. Next: the Settle write (todo 7), on Jason's go.

## Settle write (todo 7)

- **Jason's go (2026-11-28):** "continue with the parent step's Settle write".
- **Before:** every amending law is stale on this reader's stamp (2,353 on old code, 15 never read). The yield's new files also staled the Commencement and Extent readers' stamps, so each family's chain re-reads those too (zero-diff expected). Round chain: amendments 1,115, own commencement 675, amending 981, orders 111, extents 1,602, then the build and the stale check.
- **Restore point:** `restore-points/2026-11-28-wwc-amending-settle`, the six tables (amendment_rules, commencement_rules, extent_rules, lat_events, provision_change_claims, provision_changes) and `amendment-index-wwc-amending-settle.tar.gz`. (`nas-backup.sh --tag` adds the date itself: pass the bare name.)
- **The chains** (`lat.reread --family F --run --tag wwc-settle-<family>`; the first try lacked `--tag` and wrote nothing), in order: the round, Fire and OH&S, Environmental Protection, Maritime Safety, Occupational. Logs `wwc/settle-<family>.log`.
- **Result:** all five chains exit 0, 0 FAILED, 66 min (the round 43 min: amendments 1,186 s, extents 771 s, build 222 s). Built: the round 565, Fire and OH&S 139, Environmental Protection 122, Maritime Safety 117, Occupational 149. Each family's change register 0 stale, no `:amending_reader` (pass item 1). LAT or labels still stale on `fold_version`/`labels_version` (Label fold's, Store and build's). Logs `reread/wwc-settle-<family>-<substep>.txt`.
- **Golden:** 27/27 (`wwc/settle-golden.txt`).
- **Yardstick and strata** (`wwc/settle-strata-<family>.txt`): the round 16,613 changes the law's text states (from 13,430 at write 1), operation agreement where both state it 93.4% (92.6%), level 97.8%; A 13,505, D 1,244, L 1,864. Fire and OH&S 93.0%; EP 91.8%; Maritime 95.8%; Occupational 92.9%.
- **Gates** (`wwc/settle-gate-<family>.txt`): FAIL on new groups not named, as expected after the reader sessions: the round 76 (59 unreviewed and 17 `fix:` groups from review 1 still holding changes), Fire and OH&S 10, EP 13, Maritime 8, Occupational 12. Under review.
- **Review of the unnamed groups** (dumps `wwc/settle-dump-<family>.json`). Most are right readings legislation.gov.uk does not record (EU law amended at Brexit; SI 2011/971 on WSI 2005/1806; "omit the words 'This Regulation shall be binding …'" after the last Article). New misread classes at or over the triage size:
  1. **An inserted EU Article's quote read as Articles 1, 2, 3**: SI 2025/100 art.12 "After Article 2 insert— Article 2a …" read as Articles 1–3 (the quote's heading number lost). SIs 2019/620, 2020/1557, 2022/1173, 2023/850, 2025/100, 2020/1418, 2019/720: about 57 changes, 7 laws.
  2. **A lettered Article loses its letter**: "Omit Article 58a" (SI 2019/590), "Omit Articles 18a, 20, 21 and 22" (SI 2018/1407), "Omit Articles 5a to 5c" (SI 2025/100), "Omit Article 53a/b/c" (SI 2022/1037) read as repeals of Articles 58, 18, 5, 53. 6 changes, 4 laws; each repeals the wrong Article.
  3. **A list of provisions reads paragraphs it never names**: SI 2014/1771 reg.3(3) "regulation 11(7); regulation 11(8); …" adds reg.11(1), 11(2) and the like (27 changes); NISR 2020/330 reg.12(2) likewise (7).
  4. **A modifications Schedule read as text amendments**: SI 1974/1885 reg.2(b) "shall have effect subject to the modifications specified in that Schedule" on the Explosives Act 1875: 42 changes read as substitutions and insertions (Fire and OH&S).
  5. **An EU "paragraph" read as an Article**: SI 2019/583 reg.4(2) "After paragraph 3 insert—" → Article 3A–3E; SI 2019/758 Sch.1 para.2(4) → Article 2A, 2B. 5 changes, 2 laws.
- **Below the triage size** (named known limits): 2026 c.23 Sch.25 para.4(2) "Before Schedule A1 insert—" read as s.1(1)… (5); SI 2023/1267 Sch. para.59–60 "Articles 39(5)(a) and 40(3)(a)" second place given the first's number (2); "Regulation (EC) No 1497/2007" read as an Article's "(EC)" (2); 2007 c.15 Sch.10 para.26 "(b) and (c)" placed under both s.96(6) and (7) (3); SI 1994/1386 reg.3 deletions also on reg.7(1) (5).
- **The 17 `fix:` groups from review 1** still holding changes: their changes are now right (the junk crossed targets name no row); renamed by their standard cause.

### Decision: the Settle's new misreads (2026-11-28)

- **Question:** the Settle gate finds five new misread classes, about 140 changes. Fix them now, at the cost of a second Settle write, or carry them to a later version with the 22 groups?
- **Aim:** `binds-on-date`. Classes 2 and 4 make labels wrong: an Article shown repealed that is in force (Articles 5, 18, 53, 58), and Explosives Act sections shown amended that are only modified.
- **Options:**
  - **(a) Fix the five, test first, then a second Settle write and gate review.** About half a day: the fixes, the write (about 70 min, every amending law again), the gates.
  - **(b) Name all five as known limits carried to a later version.** The gates pass today; the wrong repeals and modifications stay in the labels until then.
  - **(c) Fix only 2 and 4** (the wrong-label classes, small and contained); carry 1, 3 and 5. Still one more Settle write.
- **Recommendation: (a).** The second write costs the same for one class as for five, and classes 1, 3 and 5 are each a contained form.
- **Decided (a), Jason 2026-11-28:** fix all five, test first, then a second Settle write and gate review.

### Settle fixes (2026-11-28, test first: `reader/settle_forms_test.exs`, 12 tests, each red without its fix)

- **Lettered Article** (class 2): `Targets` item and `numbers/2` take an EU number's lower-case letter ("58a"; `@number`). 
- **Inserted Article's own number** (class 1): `AmendingLaw.Text` reads "Article 3a", "Article A1" in a quote's `<Number>` or a Pblock's `<Title>`, and a group title "Article 37A Procedure …"; `Targets.provision_path?/1` and `EuSpelling.target/1` take a leading letter (A1).
- **EU paragraph after a paragraph** (class 5): `Targets.subsection_anchor/3` reads an EU "after paragraph 3" bare.
- **Two tables read as one** (class 3): `ListedPlaces.table_items/1` reads each table under its own header (SI 2014/1771 Sch.2 Pts 1 and 2: "regulation (1)(2)" from Part 2's column numbers had crossed (1), (2) onto every regulation); a "Schedule | Paragraph" table reads "Schedule N paragraph M". NISR 2020/330 reg.12(2) is a different path, 7 changes on 1 law: a named known limit.
- **A Schedule of modifications** (class 4): `Reader.ModifyingSchedule` (new; in this reader's and the catalogue's stamps) — a Schedule whose Reference's provision says "shall have effect subject to the modifications" changes no text; the lead's own words join `@modification`.
- **Catalogue drift:** asp 2019/15 s.1 now reads s.A1 inserted ("Before section 1 … insert— A1"), right; a held move for Jason with the next cold dry run.
- Reader, amending_law and architecture tests green apart from that drift; Credo diff adds no issues; 8 laws added to `regression.txt`.
- **Reach** (`wwc/settle-fix-preview-diff.json`, `--preview --all`): within the 2,076 amending laws the Settle read, 119 rules in 35 laws change, each read: the five classes, plus the same forms elsewhere (Articles 13a, 30a, 32a, 59a, 12a kept; s.A1, s.A2, reg.A12, reg.A48 inserted where nothing was; SI 2019/308 and SI 2023/1394 EU paragraphs 3(3A), 2(2A); SIs 1974/1941, 1943, 1986, 2013 Sch.2 likewise Schedules of modifications). One regression found and fixed before the write: NISI 2007/611 art.7(1)'s group title "Article 4 offences: clean-up costs" read as Article 4 (the Article title form now needs a capitalised heading; test added). Re-preview: 34 laws changed as read; `--preview --regression` reaches the same laws inside the Settle (37 outside are other families' amenders stale since yield, for their steps).
- **Second Settle write:** restore point `restore-points/2026-11-28-wwc-amending-settle-2` (six tables and the index tar); chains tagged `wwc-settle2-<family>`, logs `wwc/settle2-<family>.log`.
- **Second write result:** all five chains exit 0, 0 FAILED, 25 min (the round 13 min: amendments 460 s, build 218 s; the commencement and extent re-reads had nothing stale). Built 565, 139, 122, 117, 149; each family's change register 0 stale (pass item 1). Logs `reread/wwc-settle2-<family>-<substep>.txt`.
- **After the second write:** golden 27/27 (`wwc/settle2-golden.txt`). Operation agreement where both state it: round 93.4%, Fire and OH&S 93.0%, EP 91.8%, Maritime 95.8%, Occupational 91.6%. Gates FAIL only on groups not named: round 59 (46 unreviewed, 13 review-1 `fix:` groups whose changes now read right), Fire and OH&S 7, EP 13, Maritime 8, Occupational 10. Each read (`wwc/review-settle.md`): 81 right readings legislation.gov.uk records nothing of (or records with no operation), 8 one-law wordings (named known limits, under the triage size), among them SI 2025/100 art.14's two-letter "Article 3za" (7).
- **Catalogue cold dry run** (`wwc/settle-catalogue-dry.txt`, 1,092 laws, 766 s): 0 new patterns, 0 unclassified; 1 pattern no longer seen (SI 1974/1885's modifications, now no change); one held example moves: asp 2019/15 s.1 none → inserted provision (s.A1), right.

### Decision: the Settle's names and the catalogue's held move (2026-11-28)

- **Question:** write the 89 proposed group names (`wwc/review-settle.md`) into `disagreements.json`, and accept the catalogue with asp 2019/15 s.1's move?
- **Aim:** `binds-on-date`; the gates pass only with every group named.
- **Options:** (a) write both as proposed; (b) review the names first; (c) hold the catalogue move.
- **Recommendation: (a).** Every group was read in its words; the move is a right reading.
- **Decided (a), Jason 2026-11-28:** the 89 names written into `disagreements.json` (sorted keys; 76 new, 13 review-1 `fix:` groups renamed); the catalogue accepted (`wwc/settle-catalogue-accept.txt`; asp 2019/15 s.1 → s.A1 inserted; SI 1974/1885's pattern gone); `AmendmentPatternsTest` 480/480.
- **Gates after naming** (`wwc/settle2-gate-named-<family>.txt`): PASS on all five, every group known: round 809, Fire and OH&S 191, EP 292, Maritime 114, Occupational 158.
- **Checks:** full `mix test` 13,044 passed, 0 failed (`wwc/settle2-mix-test.txt`); Credo diff no new issue; Dialyzer passed. Code committed with hooks: `35a7b513`.
- **The commit's format staled the index.** The pre-commit hook asked for `mix format`; it re-wrapped `targets.ex` (whitespace only, after the write), and `ReaderVersion` hashes raw file text, so every amending law's index stamp (`49e7c6fb4772`) no longer matches the code (`daf8afeaf04d`). The stored rules are the code's readings; a re-read should change none. Needs a restamp run before the step close (`lat.reread` per family, about 25 min, expected zero rule changes) — asked of Jason.
- **Restamp (Jason's go):** five chains `wwc-restamp-<family>`, about 25 min: every amending law re-read, 0 changed (round 1,117 laws 39,328 rules; Fire and OH&S 287/7,746; EP 305/6,015; Maritime 168/2,621; Occupational 198/2,073); builds 0 FAILED; each family's change register 0 stale. The `amending_reader` counts the stale report prints are corpus-wide (other families' built laws: 288 amenders on old code, for their steps).

## Step close (todo 8)

`mix lat.step_close --family "Waste, Water and Climate" --step "Amending-law reader"` (`wwc/step-close.txt`): **FAIL**. Feed, Markup, Commencement and Amending-law reader gates PASS; Sources FAIL 18, Extent reader FAIL 9, Checked rows FAIL 57, Stale laws 565 (labels, as at the previous close).

- **Sources 18:** amending laws newly read in this step whose Schedules, feeds, orders or introductions are not held (SI 2018/1407, 2019/583, 2019/550, 2019/846, 2020/1418, 2021/898 Schedules for EU law; asp 2000/5, asp 2012/5, 2017 c.4 feeds; SI 1999/416, 1997/2971 introductions; 4 stale). A fetch, the Sources step's.
- **Extent reader 9:** no-bound groups not named, from the same newly read laws (6 `law_no_powers`, 5 of them "introduction not held"; 3 `same_or_not_named`; 1 `unread_statement`, 2013 c.22). The Extent reader's gate; most clear with the Sources fetch.
- **Checked rows 57 (46 at the baseline, all parked with the Commencement reader):** 11 new, moved by this step's writes (`wwc/settle-checked-list.txt`), each traced:
  - **CLP Art.37(5)(c)(iv), (7), (8), (9)(a), (9)(d)(i), (ii), (iv) (7 rows):** SI 2019/720 Sch.2 para.33's substitution of Article 37 now reads its quote's own number (the Settle's Article title fix), so its paragraphs 1–5 end the old 6–9 in GB on 2020-12-31 (batch 7 rule) — right. SI 2026/484's later substitution of Article 37 (E+W+S, 2026-05-21) does not bring them back: the Label fold's revival. → Label fold.
  - **REACH Art.3 (1 row):** SI 2019/758 Sch.1 para.4(6), (9) "In paragraphs 11, 13 and 14, for …" placed on Article 3 itself, the bare EU paragraph numbers lost. This step's class: 9 rules, 5 laws (SI 2019/590 "paragraph 2a/4a/4b", SI 2019/696, SI 2021/543, SI 2019/720 Sch.2 para.17) — over the triage size.
  - **REACH Art.3(45)(a) (1 row):** SI 2021/904 reg.3 "In Article 3 (definitions), after paragraph 43 insert— 44 … 45 …" read as words (paragraphs 44–45 are numbered provisions), so 3(45)(a) gets nothing. This step's; 1 law, 2 rules (under the size).
  - **NISI 1997/1774 reg.7(3) (1 row):** 2005 c.15 Sch.17 Pt.2's words repeal now read (right; legislation.gov.uk shows it), dated 2005-04-07 from the Act, not 1.4.2006 by SI 2006/378. → Commencement reader (date).
  - **NISR 1993/37 reg.6(3)(b) (1 row):** SR 2003/152's repeal dated 2003-04-25, the row's note and expectation 30.5.2003. → Commencement reader (date).

### Decision: the step close's new failures (2026-11-28)

- **Question:** fix this step's two new classes now (a lost bare EU paragraph, 9 rules in 5 laws; a numbered definition paragraph read as words, 1 law), or park them and close?
- **Aim:** `binds-on-date`: REACH Article 3's paragraphs carry the wrong change today.
- **Options:** (a) fix both test first, re-read the 6 laws, rebuild the five families, gates and golden again; park the rest with their owners (CLP revival → Label fold; the two dates → Commencement reader; Sources 18 and Extent 9 → their steps, a fetch on Jason's go); the step closes partial. (b) Park all and close now, the two classes as open bugs of this step.
- **Recommendation: (a).** Both are this reader's, small and in hand (about an hour with the targeted write); (b) leaves a known misread on a checked row.
- **Decided, Jason 2026-11-28:** fix both of this step's classes; raise the rest as one GitHub issue per owning step, with its step label (Sources, Extent reader, Label fold, Commencement reader).

### Close fixes (2026-11-28)

- **Raised** (Jason: one issue per step, step labels): #206 Sources (18 not held), #207 Extent reader (9 no-bound groups), #208 Label fold (CLP Art.37 revival, 7 checked rows), #209 Commencement reader (amending changes dated by the amender, 2 checked rows). In the frontmatter.
- **A lost bare EU paragraph** (9 rules, 5 laws): `Brackets.eu_paragraphs` ran only where a clause names its law, so a sub-item under "Article 50 is amended as follows" and the second clause of "in paragraph 2, …, for … and for … substitute" lost the paragraph; and "2a"/"2A" were not numbers (`Brackets.bracket?`). Fix: `Reader.rules/5` brackets an EU Article's bare paragraphs once before the clauses split; both patterns take a lettered number. Tests: SI 2019/590 reg.91(4), SI 2021/543 reg.3(3)(b), red first.
- **A one-word caption decided the level:** "In Article 3 (definitions), after paragraph 43 insert— 44 …" read as words (SI 2021/904 reg.3), since `captionless` keeps a caption with no space. Fix: `Clauses.no_word_caption/1` for the operation and the quote's whole check (a first try with `uncaptioned` moved NISR 2012/177 Sch.1's table class; narrowed). Test red first.
- **REACH Art.3 itself** (SI 2019/758 Sch.1 para.4(6), (9)): read right (3(11), (13), (14); 3(20)(b), (c)), but REACH's definition rows have no CLML id (136 of 1,322), so the vocabulary's held set lacks them and `or_article` lifts the words to Article 3. A named known limit (1 law, 3 changes): the rows' ids are the LAT parse's. A fixture of it passed with no fix and was dropped.
- Suites 2,803 green; `--preview --all` running (`wwc/close-fix-preview*.txt`).
- **Reach** (`wwc/close-fix-preview*.txt`, `--preview --all`): within the round's amending laws 18 laws, 37 rules, each read. Two regressions found and fixed before the write: the one-word caption had told words where the place is not a number ("In section 62(1) (definitions), at the appropriate places insert—", 2013 c.29 Sch.37 para.4; "In Article 2 (definitions), omit the second subparagraph", SI 2019/270 reg.4(3)): `no_word_caption` now drops it only where the instruction places by number; tests red first. Re-preview: 16 laws, 30 rules, all right (lettered EU paragraphs, inserted reg.2A, s.33(1A), Article 3(22), 3(44)–(45); "For Article 3 (definitions) substitute" whole). Suites 2,805 green.
- **Close write:** restore point `restore-points/2026-11-28-wwc-amending-close` (six tables, index tar); chains `wwc-close-<family>` (the stamp moved, so every amending law re-reads).
- **Close write result:** 0 FAILED; exactly the 16 previewed laws changed (round 9, EP 2, Fire and OH&S 2, Occupational 2, Maritime 1); change register 0 stale. Golden 27/27; gates PASS on all five (round 808 groups). Checked rows 56 changed (REACH 3(45)(a) now matches; the 10 left of the 11: CLP 7 #208, the two NI dates #209, REACH Art.3 the named limit). Full `mix test` 13,048/13,049: one 60 s timeout (Making laws checked, 1991 c.56) under the gates' load; the module alone passes 379/379. Credo diff clean. Committed with hooks `321604f3`; the stamp held (index = code, formatted before the write).

## Step report

**1. Verdict and pass rule:** step close FAIL; this step's own gate PASS, the failures other steps', raised.

| Pass item | | Figure |
|---|---|---|
| Change register current (no stale amending law) | ✅ | 0 stale in all five families |
| Gate PASS, every group named | ✅ | round 808; Fire and OH&S 191; EP 292; Maritime 114; Occupational 158 |
| Catalogue test, fixed forms unit-tested | ✅ | 480/480; settle_forms_test 18 |
| Golden | ✅ | 27/27 |
| No regression in families through | ✅ | operation agreement 93.0–95.8% |
| `mix test`, Credo diff, Dialyzer | ✅ | 13,048/13,049 (one timeout under load; passes alone); Credo clean; Dialyzer passed |
| Step close: earlier steps' gates | ⚠️ | Sources 19 (#206), Extent reader 9 (#207), checked rows 56 (#208, #209, baseline 46), stale labels 565 |

**2. Phases as run:** Measure: baselines and the first write (873 laws). Find: the fetch, the gate review, three named sessions. Fix: the gate's classes and 15 parked bugs; the catalogue accepted. Settle: two writes (five new classes fixed between them), 89 groups named, a restamp after the commit's re-wrap. Check and close: the close found two more classes in the checked rows; fixed with a close write (16 laws); the rest raised per step.

**3. Decisions:** fix the Settle's five classes (yes); write the 89 names and accept asp 2019/15 s.1 (yes); restamp (yes); at the failed close, fix this reader's two classes and raise the rest one issue per step (Jason).

**4. Bugs by owner:** this step fixed 24 classes, none left open; passed to other steps: Sources (#206, plus two older), Extent reader (#207, plus three older), Label fold (#208), Commencement reader (#209, plus two older), LAT parser (REACH rows without ids, a named limit); inherited: the baseline's 46 checked rows (Commencement reader) and the 565 stale labels.
