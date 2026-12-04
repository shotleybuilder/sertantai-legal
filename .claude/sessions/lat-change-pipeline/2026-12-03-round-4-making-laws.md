---
session: 'Round 4: Making laws'
status: closed
opened: '2026-12-03'
closed: '2026-12-04'
outcome: success
plan: .claude/plans/round-4-making-laws.md   # approved 2026-12-03
summary: >
  Round 4's Making laws, scoped to QQ's register in the 31 families (Decision 4): 244 laws decided from their text
  (184 making, 41 not making, 19 no verdict, 7.8%), 225 verdicts recorded, 9 making laws parsed (3,232 rows), QQ's
  191 parser-stale laws re-stamped. 31 Welsh SIs held as uksi and wsi merged into the wsi name; #189 fixed (restore
  copies only in the restore schema). Code review: 7 of 8 findings fixed with tests, 1 contested. The step close
  fails only on two inherited gates (checked rows 48, unchanged since the last round; the round's stale laws outside
  QQ's scope or for later steps).
decisions:
  - what: 'Decision 1: merge the 31 Welsh SIs held twice into their wsi name'
    why: legislation.gov.uk files them as wsi; the uksi copies doubled rows, labels and rules
    result: 'one transaction, 697 s, restore point first; 3,533 doubled rows dropped, 1,824 moved'
  - what: 'Decision 2: fix the Amending-law reader''s caption regex here'
    why: it crashed Making laws on a match limit; one behaviour-identical edit
    result: e1d0a63e, 2,783 tests green
  - what: 'Decision 3: no fetch of the round''s ~5,600 laws yet'
    why: Decision 4 narrowed the scope first
    result: 44 QQ laws fetched instead, 43 held
  - what: 'Decision 4: round 4 is QQ''s register within the 31 families'
    why: Jason, "qq-first is the scope of round 4"
    result: 244 laws, built size far under 2,000, no split
  - what: 'Decision 5: not-making laws with rows keep them; no-verdict laws keep today''s value; differing verdicts applied by tier'
    why: Jason, "agree with the 3"
    result: 9 values moved, 7 kept under a higher tier
  - what: 'Decision 6: the extended golden entry renamed to UK_wsi_2017_544'
    why: the merge retired the uksi name; the expectation is about the law
    result: extended golden 43/50, the baseline's failures only
  - what: 'Decision 7: EU 2016/1387 reviewed not making, its 4 rows dropped'
    why: its only requirement is its entry-into-force article
    result: rows copied to restore, then deleted
metrics:
  verdicts: { laws: 244, making: 184, not_making: 41, no_verdict: 19, recorded: 225, moved: 9, kept_by_tier: 7 }
  rows: { parsed_laws: 9, parsed_rows: 3232, restamped_laws: 191, restamped_rows_changed: 9, qq_parser_stale_after: 0 }
  welsh_merge: { pairs: 31, rows_dropped: 3533, rows_moved: 1824, seconds: 697 }
  checks: { mix_test: 12800, failures: 0, checked_laws: '379/379', golden_extended: '43/50 (baseline)', checked_rows_changed: 48 }
  machine_seconds: { total: 4824, welsh_merge: 697, fetch: 407, round_runs: 684, qq_run: 220, apply: 331, parse: 38, stale: 45, text_diff: 318, restamp: 1259, golden: 503, step_close: 55, dry_run: 206, restore_point: 61 }
lessons:
  - title: A register duplicate reaches 21 tables, so a merge plans per table before any write
    detail: the Welsh uksi copies were referenced by rows, labels, changes, definitions, controls and QQ's applicabilities; a dry run per pair and one transaction kept it reversible
    tag: data
  - title: A step's scope can narrow by the customer's register
    detail: QQ's register cut 6,620 laws to 244, removing the split decision; the pass rule's figures were amended to that scope rather than left to fail
    tag: data
  - title: The step close counts the whole round; read its FAILs against the decided scope and the last close
    detail: checked rows 48 were identical to the previous round's close; the stale laws were outside QQ or later steps'
    tag: tooling
issue: 189
family: Round 4
step: Making laws
bugs:
  - pattern: 'A Welsh SI held under a UK SI name (UK_uksi_2009_995 for wsi/2009/995): the feed''s record of its own commencement names the wsi law, so no made period is shown, and changed_by can credit the law twice (SI 2020/206, 2009/995, 2005/1806, 2006/2988)'
    category: welsh-si-held-under-uk-name
    module: 'legal_register names (the Register)'
    affected: '440 rows in 3 Environmental Protection laws (no made period); changed_by duplicated on SI 2005/1806 rows'
    fix: 'Merged into the wsi name (mix legal.merge_duplicates --apply, 31 pairs, 2026-12-03)'
    step: Register
    status: fixed
  - pattern: 'One Welsh SI held twice in the register, under uksi and wsi names (UK_uksi_2009_995 and UK_wsi_2009_995 both in Environmental Protection, each with 254 LAT rows; SI 2020/206, SI 2005/1806, SI 2017/544 likewise, the wsi record in another family)'
    category: welsh-si-two-register-records
    module: 'Register (uk_lrt identity)'
    affected: '4 laws, 2 pairs with LAT rows under both names'
    fix: 'Merged into the wsi name (mix legal.merge_duplicates --apply, 31 pairs, 2026-12-03)'
    step: Register
    status: fixed
  - pattern: 'The register holds two rows for one Welsh SI, UK_uksi_2009_995 and UK_wsi_2009_995 (Environmental Damage (Prevention and Remediation) (Wales) Regulations), so a Welsh title yields amending rules on both (WSI 2015/1394 reg.2(6))'
    category: law-identity-two-types
    module: 'register (uk_lrt rows for one law under two type codes)'
    affected: '1 law pair (Environmental Protection)'
    fix: 'Merged into the wsi name (mix legal.merge_duplicates --apply, 31 pairs, 2026-12-03)'
    step: Register
    status: fixed
  - pattern: 'A Welsh SI held twice, as uksi and as wsi, each with its own LAT rows (UK_uksi_2017_544 and UK_wsi_2017_544, 465 rows each), so an amending law''s rules fall on both (WSI 2024/924)'
    category: welsh-si-held-as-uksi-and-wsi
    module: 'legal_register / making laws'
    affected: '11 law pairs (uksi/wsi 2003/1848, 2004/1490, 2004/1656, 2005/1806, 2008/663, 2009/995, 2010/1433, 2016/359, 2017/544, 2017/567, 2018/647)'
    fix: 'Merged into the wsi name (mix legal.merge_duplicates --apply, 31 pairs, 2026-12-03)'
    step: Making laws
    status: fixed
  - pattern: 'mix lat.reparse creates lat_reparse_<tag> snapshot tables in public even for laws with no rows (4 empty tables left from this step: lat_reparse_making_pilot[_cm], lat_reparse_making_maritime[_cm])'
    category: restore-points
    module: 'Scraper.LatReparse.snapshot!/2'
    affected: '4'
    fix: '#189 (b850130f, 6508539b): copies only into the restore schema through Restore.copy!, none for a batch with no rows, a reused tag refused; 0 lat_reparse tables in any schema after the round''s parses'
    step: LAT parser
    status: fixed
  - pattern: 'mix lat.reparse again left lat_reparse_<tag> snapshot tables in public (lat_reparse_making_environmental_protection[_2][_cm], 4 tables) for laws with no rows'
    category: restore-points
    module: 'Scraper.LatReparse.snapshot!/2'
    affected: '4'
    fix: '#189 (b850130f, 6508539b): copies only into the restore schema through Restore.copy!, none for a batch with no rows, a reused tag refused; 0 lat_reparse tables in any schema after the round''s parses'
    step: LAT parser
    status: fixed
  - pattern: 'mix lat.reparse left lat_reparse_<tag> snapshot tables in public again (lat_reparse_making_fire_and_ohs[_cm], lat_reparse_restamp_fire_and_ohs[_cm])'
    category: restore-points
    module: 'Scraper.LatReparse.snapshot!/2'
    affected: '4'
    fix: '#189 (b850130f, 6508539b): copies only into the restore schema through Restore.copy!, none for a batch with no rows, a reused tag refused; 0 lat_reparse tables in any schema after the round''s parses'
    step: LAT parser
    status: fixed
  - pattern: 'EU wording ''shall enter into force'' is not commencement words for SentencePatterns (@cif reads come/came/coming/brought into force or operation only), so a retained EU Regulation''s own entry-into-force article reads as a requirement (e.g. UK_eur_2019_1010 art. 11, its only one: decided making)'
    category: eu-enter-into-force
    module: 'commencement/sentence_patterns.ex (@cif) and the making verdicts'
    affected: '68 LAT laws (106 rows) hold the wording; 2 making verdicts would move'
    fix: 'Making laws'' half done in every round: verdicts decided by reading (Round 4: QQ''s 34 EU laws, 26 read the article as a requirement, 1 verdict moved: EU 2016/1387, reviewed not making, Decision 7). The reading (@cif) stays open once, under the Commencement reader (Waste, Water and Climate Making laws entry); this text''s copies closed with it'
    step: Making laws
    status: fixed
  - pattern: "Not-making laws that hold LAT rows: 4 in Round 4's QQ scope (SSI 2007/179, SSI 2015/250, SI 2007/2079, WSI 2006/2988; 9 read not making by text, less SI 2005/1904, 2006/1379, 2008/198, 2018/24 and 2021/426, whose review or enrichment keeps them making). Kept by Decision 5, cleanup later"
    category: not-making-laws-hold-rows
    module: lat_parser/ (lean-LAT discard)
    affected: 4 laws
    fix: "discard the not-making laws' LAT with an archive, as for the earlier rounds' parked sets"
    step: LAT parser
    status: open
---

# Session: Round 4: Making laws (CLOSED)

## Problem

This is step 0 of round 4, the final round: the 31 families in `ChangeVocabulary.Rounds` "Round 4", with 6,620 live UK laws. Of those, 436 hold LAT rows. Today's estimates mark 2,104 as making, and 1,702 of those have no rows. Each law is decided making or not from its own text, and the making laws get rows. The built size decides whether the round splits (Decision 3, about 2,000).

Jason (2026-12-03) asked to leave the step clean: no open action and no open bug of its own, with a code review of the diff at the end. He also put two things in the session: the round 4 meta's housekeeping, and #189 (`lat.reparse` tables in `public`).

## Todo

- ✅ Measure: the session doc; the meta's housekeeping (devkit lines ticked, set active, the step row opened); the extended golden baseline; a read-only run on held text; a projected built size
- ✅ Find: size the parked bugs: the EU entry-into-force reach in the round; every Welsh pair in the register and what refers to each uksi copy; #189's three callers
- ✅ Fix, test first, in one batch: #189 (`Restore.copy!`, and the skip when no law has rows); the new standard forms from the held text; the Welsh retirement task as a dry run
- ✅ Rebuild then fetch (QQ's scope, Decision 4): the fetch of the bodies and Schedules not held (about 5,600; Jason's go; timed); two full runs, byte-identical; the decisions to Jason in the session doc (the no-verdict list, checked-law disagreements, EU entry-into-force laws, Welsh pairs, misfiled laws, not-making laws holding rows, and the split if the built size is over 2,000)
- ✅ Settle: restore points; the apply of the verdicts and of the decided Welsh retirement (Jason's go); tell fractalaw
- ✅ Rebuild then fetch: the parse of the making laws without rows (`lat.reparse --store only`; Jason's go; timed); the re-stamp of the parser-stale laws after a text diff; confirm 0 tables in `public`
- ✅ Check: the code review of the step's diff (`sertantai:code-reviewer`), its findings fixed in one batch; the extended golden, `mix test`, Credo and the hooks; the step close (Jason's go)
- ✅ Close: RULES section 0 and WORKFLOW; the meta's row; the index entries; the session close (#189's GitHub close and the push wait for Jason's go)

## Dependencies

- ✅ Round 4 meta "Before the round": all done (devkit sessions closed; runs in hours; "Round 4" in `ChangeVocabulary.Rounds`)
- ✅ Waste, Water and Climate: Making laws (`2026-11-17-waste-water-and-climate-making-laws.md`): the last use of the step

## Pass rule (fixed)

1. **Rule.** The rule is unit-tested by kind, including any new forms the round shows.
2. **Checked laws.** The classifier agrees with every checked law in the round. Each disagreement is decided by Jason, and the laws are added to the checked test.
3. **Accounted.** (Decision 4: QQ's 251) All 6,620 live UK laws are accounted for, and the no-verdict list is at most 10% or decided by Jason. Scanned prints are counted in it.
4. **Repeatable.** Two runs give a byte-identical CSV.
5. **Built size.** It is measured from the verdicts before any parse. Over about 2,000, Jason decides the split first.
6. **Rows.** Every making law has rows after the parse, or is named with a reason. Every parser-stale law is re-stamped after a text diff. Every not-making law that holds rows is decided by Jason.
7. **Parked bugs closed.**
   - Welsh pairs: retired, or a known limit Jason decides; all three entries closed.
   - EU entry-into-force: reach measured, the round's laws decided, the Making laws entry moved to the Commencement reader.
8. **#189.** A batch with no rows makes no table. A batch with rows makes a copy only in `restore`, never in `public`. Both are tested, and after the parse `public` holds 0 `lat_reparse_*` tables.
9. **Meta.** The devkit lines are ticked, the meta is active, and the step's row is filled with machine minutes apart from session time.
10. **Checks.** The extended golden has no failure outside todo 1's baseline. The architecture tests pass before any write. `mix test` has 0 failures. Format, compile, `credo-diff.sh` and `ash.codegen --check` are clean, and the hooks pass.
11. **Code review.** `sertantai:code-reviewer` reads the step's diff. Every finding is fixed with a test, or contested with evidence.
12. **Close.** `mix lat.step_close --family "Round 4" --step "Making laws"` passes. The parking list is empty apart from bugs owned by later round 4 steps, each sized in the index.

**The stop (back to Jason before any write):**
- the no-verdict list is over 10%;
- a new form reaches more than 50 laws;
- the built size is over 2,000;
- a fix needs another step's code beyond #189;
- the Welsh retirement reaches more than the pairs found;
- the session is still red after 1 day.

**Golden and fixtures.** The golden 27 and the extended 23 are frozen, and so are the earlier rounds' checked laws.

**Out of scope.**
- Every other step's code, above all `commencement/` (`@cif`, the Commencement reader's).
- The Australian laws.
- The 50 QQ laws with no family.
- Fetching feeds (the Sources step's).

The Sources sweep does not apply: Making laws comes before Sources.

## Parked bugs read in (step Making laws)

1. `eu-enter-into-force` (68 laws, 106 rows, 2 verdicts). Its fix belongs to the Commencement reader (Waste, Water and Climate Decision 2b). Here: its reach in the round is measured, each law is decided by reading, and the Making laws entry is moved.
2. `welsh-si-held-as-uksi-and-wsi` (11 pairs), with the Register's `welsh-si-held-under-uk-name` and `welsh-si-two-register-records`.
3. #189 (LAT parser, by Jason's say): `lat.reparse` writes tables into `public`. The open entries from Maritime, EP and Fire and OH&S are closed with it.

## Measure (todo 1)

- **Extended golden baseline:** 43 of 50 pass, in 292 s (`backend/data/reports/making-laws/round-4-golden-extended-baseline.txt`). The 7 failing are the frozen baseline; each one is already parked with its step.
- **The held-text run crashed** after 204 s, with a `SystemLimitError`. The cause is `AmendingLaw.ListedPlaces`'s caption regex, which the classifier calls through `AmendingLaw.Text.of/2`. A long unclosed bracket makes it backtrack past PCRE's match limit, so Making laws can't read the round (Decision 2).

- **The held-text run, with Decision 2's fix in the working tree:** 1,295 s (21.6 min), read-only. It covers 6,637 live UK laws; 103 non-UK laws are out of scope.
  - **Held text (1,118 laws):** 548 making, 498 not making, and 72 with no verdict (39 changes and powers, 23 no operative provision, 7 powers only, 3 no provisions upstream).
  - **No text held:** 5,519 laws.
- **Projected built size.**
  - Held laws whose stored estimate is making read making 82% of the time; laws estimated not making read making 18% of the time.
  - Applied to the 5,519 laws not held (1,567 estimated making, 3,952 not), that gives about 2,000 more making laws, so about 2,500 in all.
  - That is over the split line. The verdicts after the fetch decide it (pass rule 5).
- **EU law:** 99 EU laws; 13 held, all read making; 86 not held. The entry-into-force reach is measured after the fetch.
- **Run time (step's own code):** 1.16 s a law on held text, so about 2 h for a full run of the round, and 4 h for the two repeatability runs. That is against a round in hours, so it is profiled in the fix batch (`:tprof` on the slowest laws).

## Decision 3: the fetch

**The question.** 5,519 laws need their body and Schedules: about 11,000 requests. The classifier reads Schedule paragraphs, so the Schedules are needed. The client waits 2 s between requests, and the last fetch ran at about 6 s a document. Sequential, that is about 10–15 h. How is it run?

**Aim:** a round in hours. This is the corpus's one-time acquisition (later rounds only refresh), so it is recorded as machine time apart.

**Options:**
- **(a) One process, overnight** (recommended). It runs under the memory cap and is resumable: `--fetch` skips laws already held and stores each document as it lands. The step's other work (the Welsh task, the profile, commits) goes on meanwhile. One process is the precedent for live fetches (`lat.reparse`: "the client's rate limit is per process").
- **(b) Three processes in parallel,** about 4–5 h. That is three times the request rate to legislation.gov.uk, a risk of being throttled or blocked.

**Recommendation: (a).**

**Decided (Jason, 2026-12-03): not yet. The fetch is held until the other work is done.**

## Decision 4: the round's scope is QQ's register

**The question.** Of the 5,515 laws with no text, only 44 are in QQ's register. Large families are barely QQ's: Agriculture, Animals, Health: Coronavirus, Plant Health and Energy are about 2,100 of the fetch, with 1 QQ law among them. Fetch them all (10–15 h, built size about 2,500), or QQ's first?

**Decided (Jason, 2026-12-03): "qq-first is the scope of round 4".** The round's laws are QQ's register within the 31 families: **251 live UK laws** (239 applicable, 12 not applicable). 194 already hold rows, and 44 have no text (fetched now, minutes). The other laws of the families keep today's register values and rows, untouched by this round, and are not a known limit of this step.

**Pass rule, as amended by this decision** (the plan's items 3, 5 and 6 read over QQ's laws):
- 3. **Accounted:** all 251 of QQ's live UK laws in the round, with the no-verdict list at most 10% or decided by Jason.
- 5. **Built size:** QQ's making laws (far under 2,000; no split).
- 6. **Rows:** every QQ making law has rows after the parse, or is named with a reason; every not-making QQ law holding rows is decided by Jason.
- The verdicts applied (`--apply`) are QQ's laws only.

## Decision 1: the Welsh SIs held twice

**The question.** 31 Welsh SIs are held under both a uksi and a wsi name. The cause is the QQ import from Enhesa (June 2026), which inferred uksi for them. `mix legal.fix_misidentified` was written for that import, but it only renames import records and applicabilities; it predates LAT rows, changes and labels. What does this step do with the 31?

**Aim:** `binds-on-date`. One law should get one set of labels, under the name legislation.gov.uk gives it. Today the round would read, build and label 14 of these laws twice, and QQ's 13 applicabilities point at the copy the pipeline treats as second.

**Options:**
- **(a) Merge into the wsi record, in this step** (recommended).
  - A dry-run task, which grows `legal.fix_misidentified`, covers every one of the 21 tables. A reference held only under the uksi name moves to the wsi name: the rows of 8 laws, controls, definitions, QQ's 13 applicabilities and the import records. A reference held under both names keeps the wsi one, and the uksi one is dropped: the 11 laws' rows, stored changes, labels and events, which later steps rebuild anyway.
  - Then the uksi register records go.
  - Before it: a restore point of every table it writes, a dry run for you, and your go. After it: a note to compliance, since it reads the applicabilities, and to fractalaw.
  - Cost: about half a day of session time, a few minutes of machine time.
- **(b) Take the uksi copies out of the pipeline only.** Mark them duplicates, so no round step reads them, and leave the merge to a Register session with compliance. The duplicates stay in the data, and so do QQ's references to the wrong copy.
- **(c) A known limit.** Both copies go through the round twice.

**Recommendation: (a).** It fixes the mistake at its source, under the law's own name, and the round then runs each law once.

**Decided (Jason, 2026-12-03): (a), merge now.**

## Decision 2: the caption regex in the Amending-law reader

**The question.** The crash is in the Amending-law reader's code (`amending_law/listed_places.ex`), so fixing it here is another step's code: a stop in the plan. Without a fix, Making laws can't read the round. Fix it here?

**Aim:** a round in hours. One long bracket stops the whole run.

**What is ready (test first, not committed).**
- The pattern is made unambiguous: the first run of words takes no top-level space, and both runs are possessive. The matches are the same, and a long unclosed bracket now fails in linear time.
- `listed_places_caption_test` keeps the old pattern verbatim. It proves the same output over a grid of 13³ × 3 strings, and that the old form raised on a long unclosed bracket while the new one completes.
- The amending-law, amendment and making-laws tests: 2,783 pass.
- `amending_law/` is in LabelVersion, so the edit stales every built law's stamp with no output change. That is the runs-in-hours precedent (2026-12-03): prove the output equal, and leave the rebuild to the next step that rebuilds (round 4 builds at its readers anyway).

**Options:**
- **(a) Fix it here,** as above (recommended). One behaviour-identical edit, committed alone.
- **(b) Catch the error in Making laws,** so a law that raises gets no verdict. That patches around the fault, and the Amending-law reader would still crash on the same text later in the round.

**Recommendation: (a).**

**Decided (Jason, 2026-12-03): (a), fix here.**

## Check (todo 7)

- **Re-stamp** (Jason's go; `lat.reparse --store only --tag round-4-restamp`, 1,259 s): QQ's 191 parser-stale laws. 9 rows changed in 2 laws (WSI 2006/2989, 2017/530); 3 rows of WSI 2006/2989 lost their enrichment (text changed): fractalaw to re-enrich. Restore copy only in `restore.reparse_round_4_restamp__*`. QQ parser-stale after: 0 (129 of QQ's laws stale on labels and the change register: later steps').
- **Code review** (`sertantai:code-reviewer`, `backend/data/code-reviews/2026-12-03-round-4-making-laws.md`, 2beb4a41): 8 findings.
  - Taken (6508539b, test first): 1 Blocker (the caption form swallowed a modal before a later bracket; reach over the round: no verdict moves, 10 laws gain back 1–4 requirements, QQ's ERA 1996 among them); 2 control mapping under both names; 3 no pairs; 4 from not in the register; 5 tests (welsh_pairs positive, definition links, json); 6 one scan, not two; 7 a reused tag raises a named error.
  - Contested: 8 `in_register/2` stays in the task, beside `laws/1`, the family's law list it filters.
- **Checks:** `mix test` 12,800 passed, 0 failures; format, compile, `credo-diff.sh`, `ash.codegen --check` clean; checked laws 379/379; the two QQ runs byte-identical.
- **Extended golden:** 42/50 against the baseline's 43/50. The one new failure is UK_uksi_2017_544 reg.1(1): the frozen entry names the uksi copy the Welsh merge retired (Decision 1); its rows are now UK_wsi_2017_544's, so the read finds no row and the territory falls back to E+W. Decision 6.
- **EU entry-into-force reach** (QQ's 34 EU laws): 26 read their entry-into-force article as a requirement; one verdict moves: Commission Delegated Regulation 2016/1387 (FLEGT annexes, Indonesia), whose only own requirement is art. 3, its entry into force. Recorded making and parsed (4 rows) in this step. Decision 7.

## Decision 6: the golden entry for the merged Welsh SI

**The question.** The frozen extended golden names `UK_uksi_2017_544` reg.1(1), a name the Welsh merge retired. Its expectation (territory W, renumbered 2024) is about the law, not the name.
**Aim:** `binds-on-date`; golden from inputs.
**Options:** (a) rename the entry to `UK_wsi_2017_544`, expectation unchanged, then re-run the golden (recommended); (b) leave it failing as a known limit.

**Decided (Jason, 2026-12-03): (a).** Renamed (900687e4); the extended golden is 43/50, the same failures as the baseline.

## Decision 7: EU 2016/1387

**The question.** Its only "requirement" is its entry-into-force article (the parked `eu-enter-into-force` class), so it is not making by its text.
**Aim:** `binds-on-date`.
**Options:** (a) record a review "not making" (`mix making.review`), and delete the 4 rows this step's parse gave it (recommended: rows only for making laws, and no one has used them); (b) record not making and keep the rows, as Decision 5 did for laws holding rows before the step.
The class itself stays the Commencement reader's (`@cif`), closed there; the Making laws entry is marked moved.

**Decided (Jason, 2026-12-03): (a).** Its rows copied to `restore.round_4_eu_2016_1387__*` (legal_articles 4, lat_events 7, lat_label_timeline 8, lat_change_log 2), then deleted; `mix making.review … --verdict not_making`: is_making false (review).

## Rebuild then fetch, and Settle (todos 4–6, QQ's scope)

- **Fetch** (`mix clml.fetch --whole`, 407 s plus retries): QQ's 44 laws with no text. 43 held. SSI 2005/66 (Possession of Pesticides (Scotland) Order) is not: legislation.gov.uk answers 500 for its body on every try (a known limit, its own wording upstream).
- **Two runs** over the round (342 s each): byte-identical. QQ's run (`--org`, fe6784d9; `data/reports/making-laws/round-4.csv`, 220 s): **244 laws**: 184 making, 41 not making, 19 no verdict (7.8%).
- **Checked laws:** `making_laws_checked_test` 379/379.
- **Decision 5 (Jason 2026-12-03, "agree with the 3"):**
  - 9 not-making laws holding rows (all amendments only, e.g. SSI 2007/179's 26 provisions amend EPA 1990 Part 2A): recorded not making, rows kept; dropping them is a later cleanup, not this step's.
  - 19 with no verdict keep today's register value, named in the report: 3 EU Directives with no provisions published, SSI 2005/66, 15 "changes and powers" or "powers only".
  - 16 verdicts differing from the register: applied by tier.
- **Apply** (on Jason's go; NAS restore point `2026-12-03-round-4-making-verdicts`, `legal_register`): 225 verdicts recorded, 0 errors (331 s). 9 values moved (8 to making: 3 EU regulations, SI 1994/2716, 1999/1892, 2005/2686, 2007/1518; 2 to not making: SSI 2007/179, WSI 2006/2988). 7 keep their stored value under a higher tier (review or fractalaw's enrichment), as designed: the Obscene Publications Act 1964 and the Hedgerows Regulations 1997 (enrichment says not making; text says making), and 5 not making by text that a review or enrichment holds making.
- **Parse** (`lat.reparse --store only --tag round-4-making`, 38 s): QQ's 9 making laws without rows, 0 → 3,232 rows. No restore copy (no rows before), 0 `lat_reparse` tables in any schema.
- **Parser-stale** (`lat.stale --family "Round 4"`, 45 s): 439 laws in the round, 191 of them QQ's. Text diff (`lat.text_diff --store only`, 318 s): 12 rows in 2 laws, both rows moved by the Welsh merge (WSI 2006/2989, 2017/530): 9 lose a stray "[W: …]" prefix, 3 a wrong "E excluded" extent. Territory checks: 4 rows in 2 laws from the existing parse (WIA 1991 s.80(1)(a)-(b) child live where parent excluded; SI 2010/2214 reg.37[W] markup against effect application): the Extent reader's.

## Fix (todo 3)

- **#189 (b850130f).** `LatReparse` copies to `restore.reparse_<tag>__legal_articles` and `__control_mappings` through `Restore.copy!/4`, and makes no copy when no law in the batch has rows. Tests 11/11. DATA-ARCHITECTURE (f) now says no code copies into `public`.
- **The caption regex (e1d0a63e, Decision 2).** The pattern is behaviour-identical: the grid test passes, and the amending-law, amendment and making tests are 2,783 green.
- **Welsh merge task (11653374, Decision 1).** `DuplicateLaw` and `mix legal.merge_duplicates`, tests 6/6.
  - **The dry run** (`backend/data/reports/making-laws/round-4-welsh-merge-dry-run.txt`, 206 s) covers 31 pairs.
  - **Moved to the wsi name:** 8 laws' rows (1,824: SI 2006/2988, 2006/2989, 2012/801, 2013/755, 2015/1522, 2017/530, 2020/206, 2020/594) with their labels (3,076), changes (2,322) and events. Also every control (29), control mapping (33) and evidence pattern (22), 11 of QQ's 13 applicabilities, and 161 import records.
  - **Dropped as doubled copies:** 3,533 rows of the laws parsed under both names, with their labels (6,226), changes (5,080), 522 definitions (their links moved first) and QQ's 2 doubled applicabilities (the same organisation and answer, Enhesa against the BMS import).
  - **Register records:** the wsi record's values stand, mostly a narrower family (Air Quality, Waste, Nuclear & Radiological, GMOs, Noise) where the uksi copy said Environmental Protection.
  - **Applied 2026-12-03 on Jason's go** (697 s, one transaction): the NAS restore point first (`restore-points/2026-12-03-round-4-welsh-merge`, 20 tables, 61 s); the apply report (`round-4-welsh-merge-apply.txt`) matches the dry run pair for pair. After it, no uksi name with a wsi twin holds a register record, rows or applicabilities, except the 3 different laws (SI 2021/50, 2026/105, 2026/20). The four Welsh bug entries are marked fixed.
  - **Follow-ups:** compliance (QQ's 11 applicabilities renamed and 2 dropped; `sync_row_mappings` still names the uksi copies, theirs to update); fractalaw (31 law names retired for their wsi names).
  - The first dry run mixed two parses: the uksi parse's own `lat_changes` and renames were renamed into a wsi law that holds its own rows. Fixed before the commit: when the wsi holds rows, every derived table of the uksi copy goes.
- **Run time (Making laws' own code).** The profile (120 held laws) puts 80% in classifying, with a heavy tail (SI 2016/765: 25.7 s, 20 M regex runs in `AmendingLaw.Text`). Two fixes:
  - each provision's text is read once, not twice (`provision_texts/1`);
  - the laws are classified several at once, in order (`LawRunner.ordered/3`).
- **A checked law that disagrees.** `making_laws_checked_test` was 378/379 before this session's code: SI 2012/811 (checked not making, enrichment) now reads "changes and powers". Its Schedules were first fetched 2026-12-02 (Sources), and Sch. 1 para. 4(2) reads "section 45(3) of the Act (cases in respect of which a charge for collection may be made)". That is the cited section's caption, not a power. New standard form: a cited provision's caption is the other provision's words (test by kind, with guards that a duty or power beside a captioned citation still counts).
- **The caption form and the speed-up (d9ff5169).**
  - **Reach in round 4** (held text, before against after): 4 verdicts move, each read.
    - Off making: SI 2022/159 reg.18 (the caption of the regulation it amends) and SI 2024/829 reg.3(b) (a commencement list).
    - No verdict to not making: SSI 2018/391 and SI 2010/558 (captions).
    - 21 laws change only their requirement counts.
  - **Reach in the switched scopes** (the old and new classifier both run now, so no text change since): Occupational 0, Maritime 1, EP 2, Fire and OH&S 3, Waste, Water and Climate 9. All 15 go from no verdict to not making, and every one is an amended or cited provision's caption ("In regulation 4 (persons who may apply for a grant)—"). None holds rows except SI 2012/811, which the checked test now passes.
  - **Run time:** 1,295 s to 414 s on the round's held text.

## Find (todo 2)

**Welsh SIs held twice** (read-only SQL, 2026-12-03). The register holds 34 numbers as both `UK_uksi_Y_N` and `UK_wsi_Y_N`.
- **31 are one law held twice:** the titles are identical, and legislation.gov.uk files them as wsi. The parked entry named 11 of them, the ones whose rows are held under both names.
- **3 are different laws** that share a number: 2021/50, 2026/105 and 2026/20. They stay as they are.
- **Rows:** 8 laws hold rows only under the uksi name (for example SI 2012/801, 725 rows), and 1 only under the wsi name (2026/105, a different law).
- **By round:** 14 pairs are wholly round 4's, 13 belong to switched families, and 4 are split across the two.
- **What refers to the 31 uksi names:** 21 tables in `public`. These include:
  - `legal_articles` 5,357;
  - `lat_label_timeline` 9,302;
  - `provision_changes` 7,402;
  - `amendment_annotations` 1,157;
  - `legislative_definitions` 522;
  - `controls` 29;
  - `org_applicabilities` 13 (QQ's screenings, which compliance reads).

This is past the stop ("the Welsh retirement reaches more than the pairs found"), so it goes to Jason (Decision 1).

**#189's callers:**
- `mix lat.reparse` (`--tag`, giving `lat_reparse_<tag>`);
- `mix live.application` (`snapshot: "lat_reparse_" <> tag`);
- `lat_admin_controller`.

No code reads the tables back, so the copy is only a manual rollback source.

## Step close (todo 7)

`mix lat.step_close --family "Round 4" --step "Making laws"` (55 s, `backend/data/reports/making-laws/round-4-step-close.txt`): FAIL on two inherited gates only.
- **Checked rows:** 744: match 648, known 47, changed 48, upstream 1. Identical to the Waste, Water and Climate switch-over close; the 48 are REACH, OSRPA 1963 and NISR 1997/1774 (OH&S, not round 4, untouched here), parked with the Extent reader and Switch-over (`round-4-checked-rows-list.txt`).
- **Stale laws:** 335 in the round: 248 on LAT or labels (the round's parser-stale laws outside QQ's register, Decision 4, and label staleness, Switch-over's), 169 on the change register (the readers' and the build's, later in round 4). QQ parser-stale: 0.
- Bugs by owner: this step fixed 8, left open 0, passed on 0, inherited 2.

## Step report

**1. Verdict: PASSED on QQ's scope (the close check FAILs on two inherited gates only).**

| Pass rule | | Figure |
|---|---|---|
| Rule tested by kind | ✅ | the caption form and its guard added, tests by kind |
| Checked laws | ✅ | 379/379 |
| Accounted | ✅ | QQ's 244 laws; no verdict 19 (7.8%) |
| Repeatable | ✅ | two runs byte-identical |
| Built size | ✅ | 184 making, under 2,000: no split |
| Rows | ✅ | 9 making laws parsed (3,232 rows); QQ parser-stale 0; 9 not-making laws with rows decided (keep) |
| Parked bugs closed | ✅ | Welsh pairs merged (4 entries); EU entry-into-force decided by reading, open once under the Commencement reader |
| #189 | ✅ | copies only in `restore`; none for no rows; 0 tables in `public` |
| Meta | ✅ | row filled, machine time apart |
| Checks | ✅ | `mix test` 12,800 / 0 failures; extended golden 43/50 (baseline); format, compile, Credo, codegen clean |
| Code review | ✅ | 8 findings: 7 fixed with tests, 1 contested |
| Close | ⚠️ | FAIL on inherited gates only: checked rows 48 (unchanged since last round), stale laws 335 (outside QQ or later steps') |

**2. The phases as run.**

| Phase | What happened |
|---|---|
| Measure | 6,620 live laws, 436 with rows; extended golden baseline 43/50 |
| Find | 31 Welsh SIs held twice (21 tables refer to them); EU entry-into-force reach; #189's 3 callers |
| Fix | #189; caption regex; the Welsh merge task; a cited caption is standard wording; run time 3× faster |
| Rebuild then fetch | QQ's 44 laws fetched (43 held); runs byte-identical; 9 laws parsed; 191 re-stamped after a text diff |
| Settle | restore points; the Welsh merge applied; 225 verdicts recorded |
| Check and close | code review fixed; checks green; step close FAIL on inherited gates only |

**3. Decisions.**

| Question | Chosen | What it means |
|---|---|---|
| Welsh SIs held twice | merged into the wsi name | one law, one name; compliance's `sync_row_mappings` still names 22 uksi rows (theirs) |
| Caption regex crash | fixed here | Amending-law reader no longer crashes on long text |
| Fetch the round | not yet | fetched only QQ's laws |
| Round 4's scope | QQ's register | 244 laws, not 6,620; other laws in the families wait |
| Laws with rows not making, no verdicts, differing verdicts | keep rows; keep value; apply by tier | 9 values moved, 7 held by review or enrichment |
| Golden entry under the retired name | renamed | golden back to its baseline |
| EU 2016/1387 | not making, rows dropped | one fewer law parsed |

**4. Bugs by owner.**

| Owner | Bugs |
|---|---|
| This step, fixed | 8: four Welsh duplicate entries, three #189 restore-table entries, EU entry-into-force (Making laws' half) |
| This step, left open | 0 |
| Passed to other steps | 0 new (EU entry-into-force reading stays with the Commencement reader, as before) |
| Inherited | checked rows 48 (Extent reader, Switch-over); stale laws 335 (later round 4 steps; non-QQ laws outside the scope) |

## Outcome

Success on QQ's scope. Docs changed: RULES (`lat-rows-for-making-laws-only`, the round 4 example) and WORKFLOW (step 0's `--org`; round 4's scope); DATA-ARCHITECTURE (f) earlier (b850130f). Changelog: none, legal has no changelog or roadmap (`roadmap=none`); the changes reach compliance as reference data. Knowledge: none. Follow-ups, sent 2026-12-04 as GitHub issues since neither was running: compliance shotleybuilder/sertantai-compliance#52 (QQ's 11 applicabilities renamed, 2 dropped; 22 `sync_row_mappings` rows name the uksi copies); fractalaw fractalatai/fractalatai#79 (31 law names retired, 8 laws newly parsed (9, less EU 2016/1387), 3 rows of WSI 2006/2989 to re-enrich). The 4 not-making laws holding rows parked (LAT parser); round 4's scope, and the families' non-QQ laws waiting till after it, recorded in the round 4 meta. Waiting on Jason: #189 closed on GitHub; the push.

## Parking list

Empty.

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| 2026-12-03 | sertantai:code-reviewer | Fable | review of the step's diff (Jason's ask) | not recorded | 8 findings, 7 fixed, 1 contested |
