---
name: Extent Reader Check
description: The LAT Change Pipeline's extent and application reader acceptance check for one family of laws — the extent catalogue, the extent check (our faults 0), and golden, all in code (no agent check). Use for each fix round and each new family; only misreads and silent drops are NEW.
---

> **LAT Change Pipeline — step: Extent reader.** Where it sits, its inputs, outputs and pass rule: `docs/lat-change-pipeline/WORKFLOW.md`. The reader's spec (aim, scope, boundary, substeps, why they loop): `docs/lat-change-pipeline/EXTENT-READER.md`. Read its gotchas first: `backend/lib/sertantai_legal/scraper/amending_law/extent/CLAUDE.md`. Terms and former codes (CV-…): `docs/lat-change-pipeline/GLOSSARY.md`.
>
> **Process (retrospective, 2026-11-03):**
> - Plan the step in plan mode first, with its pass rule fixed and golden frozen (`/sertantai:session-start`, the profile's Step session).
> - The check is code first: table rules, checked-row fixtures, pattern catalogues, golden from inputs.
> - **No agent QA or testing in a step** (Jason 2026-11-13). The pass is code alone: gates, catalogues, checked rows, golden from inputs. Whether an agent helps a family's final QA is decided at its retrospective. Any agent prompt below is history only; never run it in a step.
> - Bugs in another step's code are raised with `bug-raise` and parked, never fixed here.

# Extent Reader Check (CV-S05, per family)

## Purpose

Prove the extent reader (`AmendingLaw.Extent` and `Extent.*`) reads where an amending law's changes apply, from its own text:
- its extent clause (a default, and lists per provision: only, also, named, not, same);
- its application clause;
- else its enabling powers (an SI), else its legislature's competence.

A statement the reader can't turn fully into rules is recorded unread (`Extent.Unread`): its provisions get no bound, never the default. So a counted unread statement is a known gap. Only a misread (a wrong bound placed) or a silent drop (neither read nor counted) is a defect.

**When to use:** after each fix round of CV-S05 (the round's runs), and for each family after OH&S.

## Steps

Ask Jason before the runs that write; say how long each takes. Take a restore point before any write (`./scripts/nas/nas-backup.sh --tables extent_rules,provision_changes,provision_change_claims --tag …`). The steps follow the phases (WORKFLOW "How a step is run"); the tasks are the Extent reader step procedures session's (2026-11-25).

**Measure: write first.** The gate is real only after the first write (gotchas).
1. **The write of every stale reading** (writes `extent_rules`; ~1 min warm a hundred laws, ~5 cold): `mix lat.reread --family "F"` prints the chain (the stale commencement substeps, then `extents`: every law the family's builds read on other reader code, or not read with its text held; then the build and `lat.stale`); `--run --tag T` runs it. The write alone: `mix lat.amending --extents --stale --family "F" --cached` (`StepProcedures.ExtentStale`). `lat.stale --family F --reasons` names the counts. A list by hand goes in `--amending @FILE`, one law a line.
2. **Rebuild and golden**: `mix lat.vocabulary --build --family "F"`, then `mix lat.vocabulary --golden --workers 1` (all-pass).
3. **The check, the gate and the yardstick** (read-only; minutes on a cold cache): `mix lat.extent_check --family "F"`. It must end PASS:
   - our faults 0 (stored rows match the reading);
   - no sweep miss in a `read:` form;
   - every no-bound cause named.

   The gate section ("text changes with no bound, by cause") lists each cause and amending law, widest reach first (`Extent.Withheld`), split by feed coverage: **a cause's changes the feed gives an effect extent are `known: feed-speaks`** (RULES `extent-feed-first-where-it-speaks`), so only the changes this reader alone bounds are listed for review. Each comes with its words: the law's unread statements, or why it has no powers (`Powers.why_none/1`). Review each in `backend/test/fixtures/extent_patterns/withheld.json`:
   - `fix: <why>` for a form to read;
   - `known: <why>` for a by-design cause, a one-law wording, or a legislation.gov.uk error (listed in RULES.md's known limits);
   - `check: <why>` where it is not yet decided.

   Keys are `"<cause> @ <law>"`, else the cause alone. A reviewed status wins over `feed-speaks`. The run also prints and records the **feed yardstick** (`data/reports/extent-reader/yardstick/<family>.json`; `mix lat.measures --family F` publishes it): every text change by how the feed's effect extent compares with the law's bound. Only `law_narrower` and `disjoint` are misread candidates; `law_wider` is an upper bound the Label fold narrows.
4. **Recall sweep** (read-only; ~7 min cold, seconds warm): `mix lat.extent_sweep [--family "F"]` (CV-S05a). It finds every sentence of the laws' own words that may say where provisions extend or apply but that the catalogue doesn't class, labelled by form (`AmendingLaw.SweepForm`: `read:*` to read, `count:*`, `noise:*`).
   - The catalogue only sees wordings in its own vocabulary, so the sweep is how new wordings are found: by count, not by agent sampling.
   - A new family: review the uncaught clusters (`data/extent_sweep/clusters.json`) by count, and add their forms to `SweepForm` (and the reader).
5. **The census** (read-only; writes only DIR): `mix lat.extent_census --family "F" --out data/reports/extent-census/<tag>`. Each catalogue and sweep sentence of the family's amending laws checked against the stored reading by an independent finder: `sentences.tsv` (worst verdict), `unnamed.tsv` (stored refs no statement names), the recall bench, and **the noise-bin audit** (`noise.tsv`: each sweep `noise:*` sentence the finder reads as a statement; counts by label printed). A silent `missing` / `broader` / `place` sentence, or a noise sentence that is a statement, is a candidate misread.

**Find: the fetch list.** The introductions and enabling Acts not held (the check's `none:not_held`, `law_no_powers` "no introduction held") go on one fetch list now, fetched once (ask), never mid-step.

**Fix: preview, batch.** Fix by cause, test first, widest reach first. A fix's reach before any write: `mix lat.amending --extents --preview --amending A,B --cached [--diff FILE]` (the laws it concerns), and `--preview --stale --family F` (every stale law): rows gone and added per law, by field (`StepProcedures.ExtentDiff`), nothing written.

6. **Catalogue** (read-only; about 30 min cold, seconds warm, `Extent.ReadCache`; times in `backend/data/reports/catalogue-runs.jsonl`): `mix lat.extent_patterns --accept`. Then review:
   - `git diff --stat backend/test/fixtures/extent_patterns`;
   - each example reading differently, checked in the law's text, then updated by hand in `expected.json`;
   - the pattern counts by outcome (unread → read is a gain; read → unread needs a reason).

   `--out DIR` writes elsewhere and compares against `DIR/expected.json`. For a dry run, copy the fixtures into DIR first (`cp test/fixtures/extent_patterns/*.json DIR/`), so the comparison is real and the held expectations are untouched. Held moves go to Jason, then `--accept` (it keeps held classes) and the moves are written with `Mix.Tasks.Lat.FeedPatterns.encode`. Don't edit the reading's or the catalogue's code between the dry run and `--accept`: it moves the read cache's key (`ReadVersion.Document`, `.Catalogue`), and the accept runs cold. A tool's edit (`Check`, `Withheld`, the store) leaves it warm.
7. **The powers parser** (only when `EnablingProvisions` or `IntroductionXml` changes): parse every held introduction before and after (`EnablingCache.from_store/1`) and diff. Gains are allowed; check each other change in its text. The cache re-parses every entry on its next read (its parser stamp, `EnablingCache.ParserVersion`, moved), offline; `EnablingCache.reparse/1` does one now.

**Settle: one write after the last reader commit.** Then `lat.reread --family F --run` (or `--extents --stale` and the build), golden (`--golden --workers 1`) at **every** Settle, and the check again. No reader commit after the last write: any edit to the reading moves `Extent.ReadVersion` and stales every reading again.

**Pass** (Decision 1, Jason 2026-11-05, Maritime Safety): the gate's PASS; the catalogue test (`ExtentPatternsTest`); every form fixed with its unit test; golden all-pass. **No agent check** (Jason 2026-11-13).

The statistical rule (2026-10-28, OH&S) is superseded. It pooled seeds and held 95% upper bounds under 2% of changes and 5% of laws.

Record each run in the family's step session. Decisions go to Jason, explained with the law's own words and the stored rows.

If the round changed the **amendment reader** too, its one full read pass (`mix lat.amending --read`, ~6 min) comes before step 3, its report traced law by law (see `backend/lib/sertantai_legal/scraper/CLAUDE.md`).

## Agent prompt (history only: no agent QA in a step, 2026-11-13)

Fill in FILE and the family. Add any known classes found since.

```
You are checking the extent reader of a legal-data service (CV-S05 acceptance check, family F).
READ-ONLY: do not edit any file, do not fetch from the internet, do not write to the database, do not run mix tasks.
You may read files, run read-only psql SELECTs, and decompress local stored XML. Use /usr/bin/python3 for parsing.

Input: FILE
- "laws": 50 amending laws, each as the reader reads it now: basis (clause | lists | application | powers | competence | none),
  default (the law's own extent code), lists ([kind, place, items]: kinds only/also/named/not/same/unread), application,
  powers (an SI's extent from its enabling provisions), competence, clause (its words), unread (sentence classes left unread).
- "changes": 50 text changes to the family's laws, with outcome (bound:law = the amending law's extent at the amending
  provision; territory:law/feed/markup; none:<why>) and claims.

Stored data (repo root /var/home/jason/Desktop/sertantai-legal, backend/ for data):
- Law text: backend/data/cache/clml/{type}/{year}/{number}/body/data.xml.gz and .../schedules/data.xml.gz
  (UK_uksi_2008_1597 → uksi/2008/1597).
- Extent rows: PGPASSWORD=postgres psql -h localhost -p 5436 -U postgres -d sertantai_legal_dev -Atc
  "select kind, place, items, source_ref from extent_rules where source_law='LAW'"
- Changes: provision_changes (law_name, key, target, operation, by) and provision_change_claims (change_id, source,
  attribute, value); a change's amending provisions are its feed/markup 'affecting' claims.
- Enabling powers: the SI's introduction (made under section X of the Y Act); the parent Act's own extent clause.

Reader rules (intended):
- An Act's or SI's own extent clause gives a default; lists refine it per provision: only (sets), named (sets with no
  default, widens a default), also (widens), not (narrows), same (the amended enactment's own extent), unread (a
  statement the reader can't turn fully into rules: those provisions get NO bound, never the default — by design).
  A list naming a provision explicitly (only/named) outranks same/unread for it.
- A Schedule not named takes its introducing section's extent. An SI stating no extent extends as far as its
  enabling powers (each enabling provision placed by its parent Act's extent); else a devolved instrument by its
  legislature's competence (nisr NI, ssi S, wsi E+W).
- A Westminster Act "extends to Northern Ireland" (no "only") = UK. Chapters of Parts are read as their sections.
- Lettered wordings are read: "extend to— (a) England and Wales, (b) …"; "These Regulations— … (c) extend to …";
  "In Schedule N— (a) paragraph X extends …"; "not extend there" after a place; "extends only to— (a) …".
- Same extent, also: "The extent of any amendment … is the same as that of the enactment …"; "a provision that
  amends … has the same extent and application as …"; "… also extends there".
- An exception to an extent subsection ("Subsection (1) does not apply to section 59(3), 90 …") withholds the
  bound of the provisions excepted (unread) unless a list names them explicitly.
- A provision's own application to a place ("Regulation 44 applies to Scotland only", "This paragraph applies in
  relation to England only", "The following regulations do not apply in relation to Wales— …") gives the
  territory (`territory:law` claim) of the changes that provision makes; the law's application clause otherwise.
  Only whole statements: a condition ("applies if …", "applies … where …") is left unread.
- A list sentence is credited as read only when each provision its subject names is in a list of its kind and place
  (`Extent.Credit`, round 8); otherwise the catalogue counts it `unread:list_partial`. "This article", "This Regulation"
  and "this section and the following provisions" name the provision itself. Another Act's provisions ("Paragraphs 9A
  … , as amended by … this section") are never the law's own. A qualified item ("370 (so far as relating to …)",
  "in Schedule 9, the amendments relating to— (i) …") and its sub-list are left out, never read whole; an item led by its
  qualifier ("(b) in so far as relating to …, section 52") is withheld (unread).
- "Section 7 extends to Northern Ireland, but the other provisions of this Act do not extend there" = default the
  rest of the UK, section 7 also there.
- Feed-cited articles of a domestic Order are `reg.N` (the feed's "art. 18"), as our provisions are named.
- A Part with its exceptions after it ("Part 3 extends to …, except as follows— (a) paragraphs … of Schedule 6 extend only
  to …"; "Part 2 extends only to …, except that the following provisions of Part 2 extend also to …— (a) …"; "This Part
  extends to … except that— (a) …"): the Part's provisions read (only/named), less those an exception sets; only where
  every exception reads plainly (a qualified one leaves the sentence unread). "of that Schedule" = the law's own Schedule
  named just before. A list setting a Schedule paragraph's extent (only/named) outranks its introducing section's lists.
- "with the exception of— … (b) any provision amending or repealing an enactment which does not so extend" and "Any
  amendment … by this Act of an enactment which extends to S or NI has the same extent as that enactment but, save as
  aforesaid, …" = every amendment the same extent as its enactment (same "*"), the default kept.
- The clause (default) is the first section stating one, not an earlier list ("31 The following … do not extend to
  Scotland— …"; "32 It is hereby declared that this Act extends to Northern Ireland").
- An SI's Schedule is introduced by the provision its Reference names ("Regulation 30"). A change only the law's own
  text gives is looked up at its own provision (key "schedule-7-paragraph-3" = sch.7.para.3).
- A commencement's "This Act, except— (a) …, shall come into force …" is never an extent exception: an "except— …, does
  not extend to …" form reads within one subsection. "This Act extends to the United Kingdom so far as it makes the
  following provision— (a) the provision contained in Part 5; …" = named UK for those provisions (widens the default).
- "Part 2 (…), excluding section 35 but including Schedules 1 to 9, extends to …" = the Part less s.35, with Schs 1–9.
  "In section 31— (a) subsections (1) and (2) extend …" = s.31(1), s.31(2). A lettered item's bare "paragraph 182(3)"
  (no Schedule named) is the Schedule the sentence named before it.
- Round 11 (list items, from the CV-S05c census):
  - "In Part N— (a) X extends to P, (b) Y extends to Q, and (c) …": every item that states its own extent is read
    (items may run in after a comma or as "andb"); a shared verb ("(a) sections 1 to 3, … and (b) Schedules 1 and 2 …,
    shall extend to NI only") is one list.
  - An item's own exception — "(except …)", "(with the exception of …)", "(excluding …)", ", apart from …",
    ", other than …", " except for …", " but excluding …" — is taken out: the item is read less what it excepts; a
    provision only part of which is excepted is withheld (unread); the excepted keep the default (or are unread with no
    default) and are never also in the item's list.
  - Plain provisions with a qualified companion are read ("Parts 1 and 2 of Schedule 7 and section 73 so far as relating
    to those Parts": the Parts read, s.73 withheld; "section 6, so far as relating to paragraphs …, and those paragraphs":
    the paragraphs read, s.6 withheld). A wholly qualified item is withheld, never dropped to the default; in an
    unlettered comma list only its qualified pieces are withheld.
  - Heading forms: "This section, and the following provisions only of this Act, extend to …, that is to say,—" (named);
    "… the whole of the United Kingdom, namely—"; a "za" item; "section 61 to 65". "in Chapter 1 of Part 6, sections
    165, 166 and 186" names those sections only.
  - "This paragraph does not extend to Scotland" in a Schedule paragraph = that paragraph's own extent (whole sentence
    only). "In Schedule 8— (a) Part 1 extends to Scotland only; …" = sch.8.pt.1.
- Round 12:
  - In a sentence ending in its default "but save as aforesaid, this Act extends to …" ("In this Act— (a) …; (b) …"), a
    lettered item qualified by "so far as …" is withheld (its qualified pieces), its plain pieces read.
  - A named statement whose subject has a qualified piece reads the plain pieces and withholds the qualified
    ("Part III of this Act, and Schedule 24 … so far as relating to Part III, extends to …"); "X and, so far as relating
    to those provisions, Y also extend …" qualifies Y. Never an exception list's items ("This Act, except— (a) … so far as
    …, does not extend to …": a qualified exception item keeps the default, by design since round 6).
  - A withheld subject keeps only its words before the qualifier (never the qualifier's object). A provision named
    after an "and" inside a qualifier's object ("… so far as applying to Part 5 and section 37(6)") is withheld.
  - "In Part 5— (a) an amendment or repeal has the same extent as …" = the amendments made by Part 5 (same).
  - A same-extent subject with its own exception ("an amendment or repeal made by Part 1, other than the amendment made
    by section 17(7), …") is read less it; an exception naming another Act's provisions leaves it unread.
  - "section 113 (together with such of the other provisions of Part 7 as relate to …)": s.113 read, the rest of Part 7
    withheld. "which inserts Part 4A into the Energy Act 2008" is a description, not another law's provision.
  - "This Act, except for— (a) …, (b) …, (c) so much of …, does not extend to …": comma-separated items read.

- Round 13 (from the CV-S05d whole-reader census):
  - Sub-letter runs continue at their level: "2(1)(a) and (b)" = 2(1)(a), 2(1)(b); "36(1), (2)(a), (b) and (d)";
    "(w)(i) and (ii)"; "34 (f)" = reg.34(f); "Subsection (2)(aa)" = (2)(aa), never all of (2).
  - Subdivisions named before their provision are only those: "subsections (1) to (6) of section 11", "Paragraphs (28)
    … of regulation 5", "in regulation 16, paragraphs (4) and (5)", "in Schedule 2, Part II and paragraph 11".
    A bare "subsections (4) and (5) above" / "… of this section" in a list is the clause's own; "this Chapter" is the
    Chapter holding the clause.
  - Every exception-list wording: "This Act, except— …", "Except for the following provisions …— …, this Act does not
    extend to NI", "Except for section 8, this Act …", "does not extend to Scotland, with the exception of— …", two
    exception clauses in one sentence. Its items extend there too (a qualified item keeps the default, KX, unless its
    qualifier points back: "… and section 17(1) so far as relating to those paragraphs" reads the paragraphs).
  - "or"-lists ("Part 2, 3, or 4"; "paragraph 12 or 46 of Schedule 2"); "Part 1, 8 … or 19 of Schedule 18" is never
    the Act's own Parts. A bracketed qualified companion ("(and section 55 so far as …)") is withheld.
  - Two statements in one sentence, and an item's own compound, are each read; a list whose verb comes after it ("the
    following provisions of this Act— (a) …, extend to P") is read.
  - Defaults: "extends to Scotland (subject to …) and Northern Ireland" = S+NI; "not extend to Scotland or, . . . to
    NI" = E+W; "extends only to E+W, except that— (a) …" = E+W, items read as their own statements.
  - Application (class KA, Jason 2026-10-27): things in a place bound the law's application when positive and plain
    ("apply in relation to live fish in Wales" = W; "They apply in relation to— (a) England …, (b) Wales" = E+W). Cases
    are not territorial: a disapplication of things, a carve-out ("… other than an excepted energy building"), a
    comparison ("as they apply to"), a relative clause ("an agent who …"), what something is made or done by or under,
    "as if". Another law's section never applies. "cease to apply in relation to England" = does not apply there.
  - Schedule names (Jason 2026-10-27): an unnumbered Schedule is `sch` ("Part I of the Schedule" = sch.pt.I,
    "paragraphs 1 and 14 of the Schedule" = sch.para.1, sch.para.14); a paragraph whose id sits in a Part is the triple
    sch.N.pt.R.para.M, and a citation without its Part ("paragraph 3 of Schedule 4") names the same paragraph. The
    amendment reader's Pointer/Locator still name it Part-less (known limit, v0.2 with #169).

Known counted classes (label a finding with one if it fits; otherwise NEW):
- KU unread statement, counted: a qualified or conditional statement ("so far as …", "in so far as it relates to …",
  "except that— (a) … so far as …") left unread, its provisions' bound withheld (none:unread_statement). It is NEW only if
  the statement is MISREAD (a wrong bound placed) or DROPPED SILENTLY (neither read nor in the law's unread classes).
- KP powers not read: the SI's enabling provisions not parsed, or a parent's statement unread (none:law_no_powers).
- KE EU laws' extent not read (none:law_type_not_read).
- KC competence only (devolved instrument, powers not read).
- KN a provision named in no list where the law has lists and no default (none:not_named / same_or_not_named).
- KD data: a law stored in a repealed version (words dotted out); numbers in words ("section seventy-seven").
- KS Schedules/Annexes of amended laws aren't rows (placement elsewhere).
- KL a list sentence read in part, counted `unread:list_partial` in the law's unread classes (e.g. "Part 1 of the
  Schedule" of an unnumbered Schedule: no ref exists for it). NEW only if the part read is misread, or the sentence is
  missing from the unread classes.
- KU1 an unnumbered Schedule ("The repeals in the Schedule have the same extent …") is read as same "*" (every
  amendment the law makes): right where the Schedule holds them; over-broad where its sections amend too (LRRA 2006
  s.34(3)). No ref names an unnumbered Schedule yet (open bug).

- KX an exception list's qualified item keeps the law's default (round 6 design, HSWA s.84(1)(a)): the census's
  default-sentence check lists them (run-03: 1972/62, 1974/37, 1976/55, 1993/11, 1994/21, 1995/45).
  Also a qualified companion that points back ("paragraph 7 of Schedule 1 and section 1(5) so far as relating to that
  paragraph": s.1(5) keeps the default; Jason 2026-10-27, CV-S05 strategy step 2: 1986/44, 1989/29, 1990/16, 1995/45,
  1976/55).
- KW withheld or counted, no wrong bound, judged doubtful (Jason 2026-10-27, step 2): 1975/71 s.129(6); 2015/2
  s.96(6)(h) "Parts 1 to 4 of Schedule 10"; SI 2004/1822 unnumbered-Schedule paragraphs; SI 2013/1387 reg.1A; 1989/15
  s.194(8)(b) Part V; PJA 2006 s.1(3); 1999/30 s.70; 1998/37 s.120(2); 1972/11 Sch.7 paragraphs after a qualifier.
- KT text faults and refs to nothing (Jason 2026-10-27, step 2): a missing comma in the text ("188(3) to (8) 189",
  1975/21 s.463(1)(a): s.188(4)–(8) and s.189 take the law's default S, though the text puts them in E+W too; historic,
  largely repealed); another law's sections read as this law's where none exists (2010/490 s.123, s.237; 2017/1012 s.123;
  1991/28 s.128(4)); a list running on into the next statement whose refs are also unread (1988/33 s.172, 2021/30
  s.146(…) s.71): withheld, no rows bound.
- KQ an ambiguous provision after an "and" in a qualifier's object, or a second qualified companion, withheld or left to
  the default (1972/71 s.64(2)).
- KA application to cases, not places (Jason 2026-10-27): a statement of which things, persons or activities a law
  covers within a place ("these Regulations do not apply in relation to any building in Wales other than an excepted
  energy building"; "do not apply to explosives seized by an inspector") is fitness scope (personal/material/
  conditional), fractalaw's, not the extent reader's. Not read into rows; never NEW. (Plain things in a place bound the
  law's application, round 13: "apply to lessors of social homes in England" = E.)
  It IS NEW where the place is the whole of what is said ("apply in relation to live fish in Wales", "They apply in
  relation to— (a) England …, (b) Wales": territorial, the reader reads it). Such sentences go to fractalaw as a
  located extract (session "Application scope hand-off to fractalaw").

Pass bar (Jason 2026-10-27): a round fails only on a NEW defect that places a WRONG BOUND on a provision or change (a
misread), or a silent drop. A new wording the reader withholds (unread, counted in the law's unread classes) is known,
not NEW. For each NEW, say whether it places a wrong bound (the provisions affected, the bound placed vs the text's).

For each LAW: is the basis right, are the default and lists right against the law's own words (every extent/application
sentence: read, or counted unread)? For each CHANGE: is the territory/bound right given the amending provision and the
law's text (check the amending provision via the change's affecting claims)?

Output: a compact table per section, one row per item: #, law (and change key_tail), OK/WRONG/doubtful, note (only when
not OK: one line, with a known class or NEW). Then counts per section, then the NEW defects with concrete evidence
(quoted words, provision ids, stored rows, why the reading is wrong). Be rigorous and skeptical: WRONG needs evidence;
say doubtful rather than guess. Under 1000 words.

Then, after the report (not counted in the word limit), a line VERDICTS and on the lines after it one JSON
object, the round's verdict file (CV-S10; `mix lat.verdicts` pools them):
{"step": "extent", "family": "FAMILY", "stratum": "STRATUM", "seed": SEED, "round": ROUND, "items": [
 {"id": ID, "group": GROUP, "verdict": "ok|wrong|doubtful|gap", "fault": FAULT, "pattern": "<class or null>"}]}
One entry per item, in the sample's order. Two objects, one per section: stratum "laws" (id and group the law) and stratum "changes" (id "<law>|<target>|<key_tail>", group the amending law). Fault for a wrong item: "known" with a known class, "own" for NEW; null otherwise. Pool each apart: changes at the default limits, laws with `--limit 0.05`.
```

## History

OH&S (first family, 2026-10-24 →). The session is `.claude/sessions/change-vocabulary/2026-10-22-cv-s05-extent-reader.md`.

| Round | Seed | Result |
|---|---|---|
| 1 | 5 | FAIL, 16 NEW |
| 2 | 6 | FAIL, 11 NEW |
| 3 | 8 | FAIL, 5 NEW |
| 4 | 9 | FAIL, 5 NEW |
| 5 | 10 | FAIL, 8 NEW |
| 6 | 11 | FAIL, 3 NEW (all silent drops: "Subsection (N) does not apply to …" ×2, "The extent of … is the same as that of …"); changes 50/50 |
| 7 | 12 | FAIL, 6 NEW — all misreads or partial reads of statements read (none a silent drop of an uncaught form); NEW-6 systemic: feed "art." vs domestic `reg.` |
| 8 | 13 | FAIL, 6 NEW — round 7's six fixed; NEW-1 systemic (a change's own key passed raw, "schedule-7", to the lookup: 80 claims); 4 misreads, 2 silent drops (a clause in a second section; "with the exception of— (b) any provision amending …") |
| 9 | 14 | FAIL, 1 NEW — round 8's six fixed; changes 50/50 right; NEW-1 predates round 9: a commencement "This Act, except— …" read as the extent form across the section (ukpga 2002/30 s.108 default E+W+NI, text E+W), bounds still right (withheld) |
| 10 | 15 | FAIL, 3 NEW — round 9's fixed; changes 50/50; an "In Schedule N— … apply in relation to England only" dropped; ukpga 2009/23 s.323 list items (unbracketed "other than", "in Chapter 1 of Part 6, sections …"); ukpga 2017/3 "(v) this Chapter" |
| 11 | 16 | FAIL, 1 NEW (wrong bound) — census-led round (CV-S05c classes A–F; run-02 drops 33 → 10 laws, 3 residual); changes 50/50; ukpga 1977/45 s.65(10) "In this Act— (a) … (d) …, but save as aforesaid, this Act extends to E+W only": items dropped, HSWA s.15(6)(d) E+W (text E+W+S) |
| 12 | 17 | FAIL, 3 NEW (2 wrong bounds, no sampled change) — census run-03 + default-sentence check; changes 49/50 (1 doubtful label); Applies locator "in regulation 16, paragraphs (4) and (5)" (uksi 2020/818); "34 (f)" (uksi 2013/1506); application "They apply in relation to— (a) England … (b) Wales" unread (uksi 2016/1154) |

- Rounds 1–5's prompts lived only in conversation. Their known classes (K1–K10, then P1–P7) were not recorded; the classes above restate them from the session's findings (2026-10-26).
- Round 6's design change: unread statements withhold their bound (`Extent.Unread`), so counted unread classes are known gaps.
- Round 13, seed 18 (2026-10-27): laws 48 OK / 2 WRONG, changes 50/50: FAIL, 2 NEW from one root. Unnumbered Schedule parts ("Part I of the Schedule", "paragraphs 1 and 14 of the Schedule") are dropped yet credited, because `Order.ref` names `schedule-part-I` as `sch.part` (CV-S02a K10).
- Round 13, seed 19 (2026-10-27): after the root fix, laws 41 OK / 2 WRONG / 7 doubtful, changes 48/1/1: FAIL. NEW-1: "Part N of Schedule M" didn't reach the Part's paragraphs with Part-less ids; a nested bracket broke a qualified aside. NEW-2: a commencement list read as extent. All fixed (`9a721593`).
- Run-05 fix batch, seed 20 (2026-10-28): laws 49 OK / 0 WRONG / 1 doubtful (1975/21, KT); changes 49 / 0 / 1 (CPA 1987 Sch.3 change labelled `none:unread_statement` where the lookup is `:same`: a label only). **PASS: no NEW.** Withheld observations, not NEW: 1989/38 s.29(5)–(6) cross-subsection exception list unread whole (plain items withheld with it); CPA 1987 s.5(8) "Subsections (5) to (7) above shall not extend to Scotland" stored unread.
- Seed 21 (2026-10-28): laws 49 OK / 1 WRONG, changes 49 / 0 / 1: FAIL. NEW: 2008/20 s.3(4)'s bracketed "(except that an amendment or repeal made by this Act has the same extent as the provision to which it relates)" was dropped, so its amendments were bound to the UK. Fixed (`Same`).
- Seed 22 (2026-10-28): laws 47 / 2 WRONG / 1 doubtful, changes 49 / 0 / 1: FAIL, 2 NEW. 1996/23 s.108(3), a statement qualified after its places, was dropped to the default; 1989/38 s.30(6)(d)'s "(which extends only to Northern Ireland)" was read as also. Both fixed (`157abd4d`). **CV-S05 closed on the statistical rule:** seeds 20–22 pooled, changes 0/150 (upper 2.0%), laws 3/150 (upper 5.1%).

Maritime Safety (second family, 2026-11-05): the code gate replaces the agent rounds (Decision 1). The session is `.claude/sessions/lat-change-pipeline/2026-11-05-maritime-safety-extent-reader.md`.
- **Powers parser.** 8 forms fixed. The diff covered the 365 held introductions: 23 gains and 34 corrections, each checked.
- **The 1972 Act.** It states no extent, so its SIs are placed by its stated extent (Decision 2).
- **Result.** No-powers SIs fell from 77 to 13.

Environmental Protection (third family, 2026-11-09/10). The session is `.claude/sessions/lat-change-pipeline/2026-11-09-environmental-protection-extent-reader.md`.
- **Write 1 first.** 249 of the 553 amending laws were never written, so the real gate (96 causes, from 231) is known only after the write and rebuild.
- **Readers, in two rounds by cause:**
  - 15 wordings, with one check error and one wrong bound (a roman list running into the parent's next letter);
  - the powers parser (a defined short name, a footnote naming the amending Act) and the register title lookup;
  - Decision 2 (a parent naming the enabling section nowhere takes its stated extent);
  - Decision 3 (a partly excepted provision in a widening list).
- **Catalogue:** two cold dry runs to a scratch copy, with Decisions 5 and 6. 3 misreads are held `pending:` as known limits.
- **Result.** PASS: causes 231 → 0 not named (139 known), bound by the law's text 45% → 74%, no powers 662 → 115 changes. Golden 27/27, `mix test` 10,569. No agent pass.

Fire and OH&S (round of five families, 2026-11-14/15). The session is `.claude/sessions/lat-change-pipeline/2026-11-14-fire-and-ohs-extent-reader.md`.
- **Write 1 first,** over the round's 408 amending laws: our faults 144 → 0, causes 139 → 47.
- **Three lean fixer calls:**
  - same-extent exceptions (Decision 1: an exception naming the provisions amended, by the change's Part);
  - lists;
  - the powers parser (diff over 808 introductions: 4 gains, 0 losses).
- **One cold catalogue dry run:** 2 held moves, both gains (Decision 4).
- **Switched families rebuilt** and their causes named (Decision 5). `withheld.json` names are shared across families.
- **Result.** PASS: bound by the law's text 63% → 76%. Golden 27/27, `mix test` 11,150. No agent pass.

Waste, Water and Climate (round of six families, 2026-11-26). The session is `.claude/sessions/lat-change-pipeline/2026-11-26-waste-water-and-climate-extent-reader.md`.
- **Write 1 first,** over the round's 1,591 stale laws: our faults 669 → 0, causes 135 → 51. Five introductions fetched.
- **Fixes in the session, test first** (no fixer): same-extent wordings, the apart-from default, conditional extensions, citation numbers; the powers parser's named Act over a wrong link (Decision 1); five one-law forms (Decision 2); three older catalogue misreads (Decision 3); the savings statement found by check 2.
- **Three cold catalogue dry runs:** 27 new patterns accepted; 5 held examples moved (2 gains read, 1 relabelled, 2 relabelled by the default the sentence states).
- **Result.** PASS: causes 135 → 0 not named (302 known), bound by the law's text 40.9% → 68.4%. The switched families PASS. Golden 27/27, `mix test` 12,749. No agent pass.

