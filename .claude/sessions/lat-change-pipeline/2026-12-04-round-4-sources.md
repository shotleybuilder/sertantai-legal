---
session: 'Round 4: Sources'
status: active
resumed: '2026-12-04'   # after stamp reach by function closed (4df51616)
bugs:
  - pattern: "Switched families' builds, readings and labels stale on code changes proven output-identical (#219 store/fold; the Making laws caption regex), plus 111 builds the pre-round fetch staled: 1,250 builds, 1,080 fold stamps, commencement readings on 1,228 laws, amending readings on 853"
    category: switched-families-stale-on-code
    module: "none (a re-read and rebuild: lat.commencement/lat.amending --stale, lat.vocabulary --build --stale)"
    affected: 1250 builds
    fix: "clear once after round 4's last code change, in the Merge-to-Switch-over session (Decision 2, Jason 2026-12-04)"
    step: Switch-over
    status: open
  - pattern: "A held copy with no newer validity date counted fresh only 30 days from its fetch, so the gate flipped by the calendar"
    category: sources-thirty-day-clock
    module: Sources.stale?/2
    affected: 12 documents (Waste, Water and Climate)
    fix: "no clock since #201; held by sources_test 'no clock' (confirmed Round 4: Sources)"
    step: Sources
    status: fixed
  - pattern: "The store holds a document legislation.gov.uk served for another path under the path asked (Welsh SI 2005/423 under uksi/)"
    category: held-under-another-path
    module: Sources.document_status/3
    affected: 88 laws store-wide, 0 in Round 4's needs
    fix: "the gate reads the document's own type (Order.HeldAs): :other_instrument, never held, not a failure (7b480481)"
    step: Sources
    status: fixed
  - pattern: "An amending law's Schedules were needed only on the feed's backlog, so Schedule-made changes were never read from its text"
    category: schedules-only-on-backlog
    module: Sources.needs/2
    affected: 396 amending laws (Waste, Water and Climate)
    fix: "Schedules needed wherever a change is made by one; held by sources_test (confirmed Round 4: Sources)"
    step: Sources
    status: fixed
  - pattern: "The register's change statistics read one page of 1,000 rows, so a law with more was undercounted and its live status could miss revocations past the first page (Data Protection Act 2018: 969 of 2,271)"
    category: register-stats-capped-at-1000
    module: Amending.fetch_all_rows/3
    affected: 15 Round 4 laws
    fix: "read every page until a short page or a 404 (Decision 4, Jason 2026-12-05)"
    step: Register
    status: fixed
  - pattern: "A held copy with no newer validity date counts as fresh only for 30 days from its fetch, so the Sources gate flips by the calendar with nothing changed upstream (Waste, Water and Climate: 12 Clean Air Act 1956 smoke-control SIs fetched 2026-10-19/20 went stale on 2026-11-19, between two runs of the same step close)"
    category: sources-stale-by-calendar
    module: "Sources.stale?/2"
    affected: "12 documents in the round; any copy held 30 days"
    fix: "fixed in this step: no clock since #201; confirmed by sources_test 'no clock' (Round 4: Sources, row 1)"
    step: Sources
    status: fixed
  - pattern: "The store holds a document legislation.gov.uk served for another path under the path asked (the Welsh SI 2005/423, 2006/1279, 2002/2024 under uksi/)"
    category: store-redirected-document
    module: "Sources.document_status/3"
    affected: "3 orders found; the reader now refuses them (Order.HeldAs)"
    fix: "fixed in this step: the gate reads the copy's own type, :other_instrument (7b480481, row 2)"
    step: Sources
    status: fixed
  - pattern: "Amending laws first read in this step lack Schedules, feeds or introductions in the store (19: SI 2019/583 Schedules for EU 2007/1497, asp 2012/5 feed, SI 1999/416 introduction \u2026)"
    category: amending-sources-not-held
    module: "mix lat.sources --fetch"
    affected: 19
    fix: "closed by Round 4's fetch rounds: every amending need held or absent, gate 0 failures (row 3)"
    step: Sources
    status: fixed
  - pattern: "Extended golden: a repeal by a later consolidation is not held, so the row stays in force (e.g. Factories Act 1937 c.67 s.108(1)(a), repealed by the Factories Act 1961 on 1962-04-01; got in force to now) [re-homed from the Amending-law reader, 2026-11-26]"
    category: golden-consolidation-repeal-missing
    module: "none"
    affected: "unknown"
    fix: "closed as a known limit: RULES sources-known-limits-round-4 (Jason 2026-12-05, row 4)"
    step: Sources
    status: fixed
  - pattern: "Repealing schedules held only as PDF (6 laws) or in forms not read (27 rows): their rows hold no repeal [re-homed from the Amending-law reader, 2026-11-26]"
    category: repeal-schedules-pdf-only
    module: "none"
    affected: "unknown"
    fix: "closed as a known limit: RULES sources-known-limits-round-4 (Jason 2026-12-05, row 5)"
    step: Sources
    status: fixed
  - pattern: "An amending law's Schedules are needed only on the feed's backlog (Sources.needs/2, :backlog), so 14,003 Schedule-made text changes on held laws' bodies in 396 amending laws were never read from the law's text, though its body always is (e.g. 2018 c.22, asc 2026/7, SI 2014/892)"
    category: amending-schedules-not-needed
    module: "Sources.needs/2"
    affected: "396 amending laws, 14,003 changes (fetched for this round, 2026-11-27)"
    fix: "fixed: Schedules needed wherever a change is made by one; confirmed by sources_test (row 6)"
    step: Sources
    status: fixed
  - pattern: "2010 c.4's Schedules are not in the CLML store (only its body), so its Sch.1 gives no rule (186 changes)"
    category: amending-schedules-not-held
    module: "none"
    affected: "186 changes"
    fix: "closed as a known limit: RULES sources-known-limits-round-4; fetched when a round needs them (Jason 2026-12-05, row 7)"
    step: Sources
    status: fixed
  - pattern: "Regulation (EC) 1013/2006's amending SI 2019/473 Schedules not fetched (backlog), newly needed after the merge's joins"
    category: backlog-not-fetched
    module: "none"
    affected: "1 law"
    fix: "closed as a known limit: RULES sources-known-limits-round-4; fetched when a round needs them (Jason 2026-12-05, row 8)"
    step: Sources
    status: fixed
  - pattern: "NI Orders commenced by orders none of which is held: no law start, each row begins at its first dated change with no made period (NISI 1999/662, 1997/2778, 1994/1896, 1978/1049, 1981/158, 1997/2777, 2006/3336)"
    category: ni-order-commencement-orders-not-held
    module: "none"
    affected: "7 laws, 239 rows (named known: a gap)"
    fix: "closed as a known limit (a gap): RULES sources-known-limits-round-4 (Jason 2026-12-05, row 9)"
    step: Sources
    status: fixed
opened: '2026-12-04'
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md   # plan 1 approved 2026-12-04 (overwritten); plan 2 (Decision 3) approved 2026-12-04 is the file now; this doc's todos and pass rule are the record
family: Round 4
step: Sources
---

# Session: Round 4: Sources (ACTIVE)

## Problem

Sources (step 1) for round 4. The aim: every document the later steps need for QQ's 199 laws with rows in the 31 families is held locally, or known to be absent upstream (AIMS `coverage-from-lgu`). Two gaps:
- "Round 4" as a `--family` reads 447 laws with rows, and 248 of them are outside QQ's register (Making laws Decision 4).
- 9 parked Sources bugs and 111 builds staled by the pre-round fetch wait for this step.

## Todo

- ✅ Measure: session doc; meta row opened; baseline gate on QQ's 199 laws via `--laws` before any fix (`round-4-0.txt`); extended golden baseline; `mix lat.stale` for the 111 inherited builds
- ✅ Find: each parked bug sized against the baseline (store-path mismatches, 2010 c.4 and SI 2019/473 reach, the NI orders upstream, the consolidation repeal)
- ✅ Fix, test first, one batch: Decision 1 (the round's register in `Rounds` and `family_filter`); the held-under-another-path check (parked bug 2); rows 1 and 6 confirmed fixed
- ✅ Rebuild then fetch, round 1 (Jason's go): fetch the gate's failures; restore point `sources-round-4-build`; build QQ's 199 laws once (`lat.vocabulary --build --family "Round 4"`, under systemd-run MemoryMax); full-needs gate
- ✅ Fix, test first (plan 2): the 2002 rule and `:sample` in `Sources` (f3892c72); RULES `feed-trusted-from-2002` and WORKFLOW
- ✅ Measure (plan 2): the gate with no fetch under the rule, by category and year
- ✅ Rebuild then fetch, round 2 and later (Jason's go each fetch): fetch; restore point `sources-round-4-build-2`; build the 199; gate; until 0 failures or the stop; then the register differences dry run → Jason → restore point → re-scrape
- ⬜ Settle, Check and close: the 111 stale builds; known limits for rows 4, 5, 7, 8 and 9 (Jason); two identical gates; `mix test`, Credo, format, codegen; extended golden; step close (Jason's go); meta row; session close; push on Jason's go

## Dependencies

- ✅ `2026-12-03-round-4-making-laws.md` closed (Decision 4: QQ's register is the round's scope)
- ✅ `2026-12-01-round-four-sources-and-staleness.md` closed (#217 sweep, #201 no clock; 111 stale builds left to this step)

## Pass rule (fixed)

1. **Scope:** `mix lat.sources --family "Round 4"` reads 199 laws, and `rounds_test` holds the round's register.
2. **Held** (plan 2, Decision 3): every needed document under the 2002 rule is held, or absent with a reason (no XML upstream, 404, or a named known limit). The gate prints 0 failures. The sample is held for every family.
3. **Register:** each law's feed matches the register's statistics, or the difference is in `explained.json` with its cause.
4. **Repeatable:** two gate runs, identical (`cmp`).
5. **Parked bugs:** all 9 closed, each fixed or a known limit Jason decides.
6. **Stale builds:** the 111 inherited are rebuilt, and `lat.stale` shows no Sources-made stale build in the switched families.
7. **Checks:**
   - targeted tests;
   - `mix test` 0 failures;
   - format, compile, `credo-diff.sh`, `ash.codegen --check`;
   - extended golden with no new failure against the Making laws baseline.
8. **Close:** `lat.step_close --family "Round 4" --step "Sources"` PASS. A later step's failure is parked with its owner and sized.

**The stop:**
- over 3,000 documents in one fetch round;
- over 5 fetch rounds;
- a register difference that changes a law's live status;
- a fix needs another step's code;
- red after 1 day.

**Frozen:** golden 27, extended 23, checked rows.

## Decision 1: how the round's tasks keep to QQ's register

- **Question:** "Round 4" as a `--family` reads 447 laws with rows; 248 are outside QQ's register. How do the round's tasks keep to the 199?
- **Aim:** `coverage-from-lgu`, at a round in hours.
- **Options:**
  - (a) the round carries its register in `Rounds`, and `PatternSource.family_filter/3` adds it, so every task and `lat.step_close` read 199;
  - (b) a `--laws` list on each task (`lat.step_close` has none).
- **Chosen (a):** in the plan Jason approved, 2026-12-04.

## Measure (todo 1)

- **Baseline gate on QQ's 199 laws** (`--laws`, 5 min 6 s; `data/reports/sources/round-4-0.txt`):
  - 3,904 needs and 1,560 failing: amending 551, introduction 453, dates 338, backlog 183, own 11 stale, feed 11, royal assent 13;
  - 88 register differences.
  - The round is not built yet, so the build adds needs.
- **`lat.stale --strict --switched`** (34 s; `round-4-stale-0.txt`) is wider than the 111 the plan carried:
  - all 1,250 builds are stale on `code_version`;
  - commencement readings are stale on 1,228 laws, and amending readings on 853 (2,360 amending laws);
  - fold stamps are stale on all 1,080 switched laws;
  - extent rules are stale on 103 laws: the 111 the fetch made;
  - parser stamps are stale on 1,442 laws (parked for after round 4), and old-path labels on 362 (Switch-over).
- **Cause, from git:**
  - fff25b98 (runs in hours, #219) edited `store.ex`, `fold.ex` and `label.ex`. Its session proved the outputs identical and left the stamps "to round 4's rebuilds (Jason)", about 11 min plus the labels stage.
  - e1d0a63e (Making laws Decision 2, the caption regex, proven behaviour-identical) edited `amending_law/listed_places.ex`. That file is in the Amending-law `ReaderVersion` and the Commencement order `ReadVersion`, so every amending and order reading is stale.

## Decision 2: the stale builds beyond the 111

- **Question:** the switched families' builds and labels are stale on code changes proven behaviour-identical (#219, Making laws' caption regex), not only on the 111 the fetch made. Does this step clear them all?
- **Aim:** `binds-on-date`. The labels are right today, but `lat.stale --strict` is not 0 and every step close counts it.
- **Options:**
  - (a) Clear them all in Settle, in one batch under one restore point:
    - re-read the stale order and amending readings (`--stale` modes);
    - `lat.vocabulary --build --stale` with its labels stage;
    - digests before and after, expecting 0 rows moved.
    - Machine time is about 30–60 min (estimated). This widens pass item 6, so it needs a new plan.
  - (b) As planned: the round build and the 111 only. The code-made staleness waits for round 4's Commencement and Amending-law readers and Merge to Switch-over, which re-read and rebuild anyway. `lat.stale` stays non-zero until then.
- **Recommendation: (a).** #219 named the next rebuilding step, which is this one. It is one heavy batch, not a run per step, and every later step's close then starts from 0 code-stale.
- **Jason (2026-12-04), after asking whether #218 had landed properly:**
  - #218 works as built: doc, type and comment edits no longer stale.
  - But reach is by file, so a real logic edit stales everything its stamp covers, even when the output comes out identical.
  - The step close counts only the family's laws (QQ's 199 after Decision 1), and the switched families only at Switch-over. So clearing now would be undone by the next reader fix.
  - **Chosen:** hand the switched families' staleness, the 111 included, to Switch-over, cleared once after the round's last code change (bug above).
  - Pass item 6 now reads: "the switched families' stale counts are recorded with their causes and handed to Switch-over".
- **Then (Jason):** suspend this step. Breaking the round 4 rule on groundwork, a new session first makes stamp reach **by function, not by file**, so that a one-form fix no longer stales every law ("we've hardly started round 4 and need the foundations right"). Sources resumes after it, from todo 2 (Find); the baseline gate holds. Decision 1 is not yet built.

## Resumed (2026-12-04)

- **Stamp reach by function landed** (`2026-12-04-stamp-reach-by-function.md`): stamps now move only on the functions their stage runs. Stale counts since (`backend/data/reports/stamps/stamp-reach-1.txt`):
  - builds, folds and readings are unchanged (Decision 2: Switch-over's);
  - parses stale fell from 1,442 to 361.
- **The baseline gate holds** (`round-4-0.txt`). The step goes on from todo 2 (Find), and Decision 1 is still to build (todo 3).

## Find (todo 2): the 9 parked bugs against QQ's round

- **Method:** QQ's 3,904 needs, from the gate's own `Sources.needs`. Each bug's laws are checked against them, and against the baseline's failures.
- **The store-wide scan for bug 2** (read-only, 7,954 instrument files): 88 laws are held under another instrument's path, mostly Welsh SIs held as `uksi` and some Northern Ireland orders.

| # | Bug | In QQ's round | Plan |
|---|---|---|---|
| 1 | 30-day freshness clock | none: no clock since #201 (`sources.ex:192`) | confirm fixed (todo 3) |
| 2 | held under another path | 88 laws store-wide; **0** of QQ's needs | fix: the gate refuses a held copy of the wrong type (todo 3) |
| 3 | 19 amending laws missing parts (Waste, Water and Climate) | none of the named laws in QQ's needs; any QQ gap shows as a gate failure | closed by the fetch rounds |
| 4 | a repeal by a later consolidation not held | not in QQ's needs | known limit (Settle) |
| 5 | repealing schedules held only as PDF | among the gate's absent needs (backlog 94, dates 199, amending 1), each needing a reason | known limit (Settle) |
| 6 | Schedules needed only on the backlog | none: the gate now needs amending `:schedules` | confirm fixed (todo 3) |
| 7 | 2010 c.4's Schedules not held | not in QQ's needs | known limit (Settle) |
| 8 | SI 2019/473's Schedules | not in QQ's needs | known limit (Settle) |
| 9 | Northern Ireland orders whose commencing orders aren't held | 2 of the 7 (NISI 1999/662, 2006/3336) needed as amending laws; 1999/662's introduction not fetched | the fetch takes the introduction; the gap stays a known limit (Settle) |

## Fix (todo 3)

- **Decision 1 built** (f14d4aa4): `Rounds.register/1` names QQ's organisation for Round 4, and `PatternSource.family_filter/3` adds its laws as `$2`. `family_laws("Round 4")` is now 199 (pass item 1), and `rounds_test` holds it.
- **Bug 2 fixed** (7b480481): a held copy whose own type is another instrument's is `:other_instrument`, counted beside absent, never held and never a failure.
- **Rows 1 and 6 confirmed fixed** by their tests (`sources_test` "no clock"; Schedules where a change is made by one).
- No stamp moved (`lat.stamps --reach` compared).

## Rebuild then fetch, round 1 (todo 4)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-1.txt`) | 1 h 59 min | 3,904 needs; 1,560 failures; fetched 1,523, failed 37 (32 legislation.gov.uk 500s, 4 502s, one `:no_title` order for 2006 c.91) |
| Restore point `2026-12-04-sources-round-4-build` | 17 s | provision_changes 394,950; provision_change_claims 3,269,914; lat_events 119,599 |
| Build, QQ's 199 laws (`round-4-build-1.txt`) | 4 min 45 s (4 workers, MemoryMax 14G) | 199 built, 0 failed |
| Full-needs gate (`round-4-1.txt`) | 9 min 36 s | FAIL: needs 7,220 (was 3,904), failures 2,160 |

The needs grew because the build read the newly held feeds and amending laws, which name more amending laws, introductions, dates and backlog. Failures by category: amending 815 (767 not fetched, 48 stale), introduction 603, dates 340, backlog 333, royal assent 54, enabling parent 15. Own laws and feeds are all held. The next fetch round is todo 5 (Jason's go).

## Decision 3: trust the feed for laws made from 2002

**The question.** After fetch round 1 the needs grew from 3,904 to 7,220 and 2,160 still fail. Jason (2026-12-04): we trust the feed for laws from 2002, so we need not fetch every text for them. Fetch a representative sample of their texts per family to improve the readers, and fetch every text needed for laws before 2002.

**The aim it bears on:** the time machine (AIMS). A label must say when a provision bound and where. Fewer documents mean a round in hours.

**The gate's 2,160 failures by the document's year** (`round-4-1.txt`; every one is needed for one of QQ's 199 laws, so the growth is not a cascade):

| Category | What the text adds over the feed | From 2002 | Before 2002 |
|---|---|---|---|
| Amending laws' bodies | territory: their extent and application clauses | 728 | 87 |
| Introductions | territory: an SI's enabling powers | 534 | 69 |
| Enabling parents | territory: the parent Act's extent | 3 | 12 |
| Dates | a date the feed leaves out (gap A) | 305 | 35 |
| Backlog | a change the feed leaves out (gap B) | 179 | 154 |
| Royal assent | an Act's start date | 54, not split by year | |

**The options.**
- **A. Cut only the territory documents from 2002 to a sample (recommended).** Of the 2,160, 1,265 go: the bodies, introductions and enabling parents for amending laws from 2002. Instead, a seeded sample per family is fetched for the readers. About 895 remain: every pre-2002 document, plus the dates, backlog and Royal Assent needs of every year. Territory for a change by a post-2002 law then comes from the feed and the markup, with a derived tier. The dates and backlog needs stay because they fill gaps that the feed itself leaves.
- **B. Trust the feed wholly from 2002.** This also cuts 305 dates and 179 backlog needs, leaving about 410. The cost: those changes go undated or unknown in their labels, which breaks the time-machine aim for those provisions.
- **C. No change.** Fetch rounds until 0 failures, at about 2¾ h a round, with the count still growing.

**What changes under A or B:**
- RULES `source-authority`;
- `Sources.needs/2`, cut by the amending law's year;
- the pass rule's held-needs item, which needs a new plan to be approved;
- the reader sample, which goes to the parking list for after the round (Round 4 rule: groundwork waits).

**Recommendation: A.**

**Decided: A** (Jason 2026-12-04). Plan 2 replaces todos 5–8 and pass item 2. Built as f3892c72; the rule is in RULES (`feed-trusted-from-2002`). The reader work on the sample is on the parking list.

## Measure under the 2002 rule (plan 2)

The gate run (`round-4-2.txt`) took 7 min 58 s and still FAILs: needs 4,713 (was 7,220), failures 1,138 (was 2,160).

| Category | From 2002 | Before 2002 |
|---|---|---|
| amending (bodies, Schedules, Acts' feeds) | 150 | 87 |
| introduction | 68 | 69 |
| enabling parent | 0 | 9 |
| dates | 305 | 35 |
| backlog | 179 | 154 |
| Royal Assent | 53 | 1 |
| sample | 28 | — |

From 2002, 150 amending and 68 introductions remain, from laws with a change in a feed gap. The sample is 201 documents across the families, 173 of them already held.

## Rebuild then fetch, round 2 (Jason's go)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-2.txt`) | 1 h 10 min | 1,138 failures; fetched 1,134, failed 4 (2 legislation.gov.uk 500s, 1 502, the 2006 c.91 order list `:no_title`) |
| Restore point `2026-12-04-sources-round-4-build-2` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 119,798 |
| Build, the 199 (`round-4-build-2.txt`) | 4 min 29 s | 199 built, 0 failed |
| Gate (`round-4-3.txt`) | 9 min 41 s | FAIL: needs 4,904, failures 214 |

The failures are 207 commencing orders newly named by the rebuilt changes (dates 123, backlog 84; 103 for laws before 2002), 5 enabling parents and 2 stale backlog Schedules. Every amending text, introduction, Royal Assent and sample need is held.

Disk: on 2026-12-04 `/var` fell to 669 MB free during the fetch. Jason chose to prune Docker's build cache and dangling images, which freed 6 GB (now 7.7 GB free). No volume was touched.

## Rebuild then fetch, round 3 (Jason's go)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-3.txt`) | 22 min | 214 failures; fetched 210, failed 4 |
| Restore point `2026-12-04-sources-round-4-build-3` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 119,997 |
| Build, the 199 (`round-4-build-3.txt`) | 4 min 47 s | 199 built, 0 failed |
| Gate (`round-4-4.txt`) | 9 min 37 s | FAIL: needs 4,904; failures 4; register differences 80 |

**The 4 failures:**
- **Three are legislation.gov.uk gateway errors** (502 and 504), not a fault of ours: SI 2016/896's Schedules, and SI 2017/189's body and Schedules (for the Equality Act 2010). A retry should fetch them.
- **One is legislation.gov.uk's own error:** the order list for "ukpga 2006/91" (for the Road Traffic Act 1988 s.91).
  - One note in the Road Traffic Act 1988 (commentary c19274941, "Words in s. 91 substituted (27.2.2007)") cites the Road Safety Act 2006 as c.91.
  - Its 113 other citations give c.49, the right chapter.
  - There is no 2006 c.91: our stored copy is a 404.
  - So one change on s.91 is credited to a law that doesn't exist. I had earlier called this "the Companies Act 2006 order list"; that was wrong.
  - Recommendation: a known limit, per the rabbit-hole triage: one law, and legislation.gov.uk's own data.

**Register differences:** 80 laws' feeds differ from the register's statistics (pass item 3). Next comes the dry run (`scripts/sources/register_dry_run.exs`). It re-reads them from legislation.gov.uk with no DB write, so it needs Jason's go.

## Retry, known limit and register dry run (Jason's go)

**The retry** (`round-4-fetch-4.txt`) fetched SI 2016/896's Schedules. SI 2017/189's body and Schedules failed again, with a 502 and a timeout.

**The known limit** for "2006 c.91" (ba5e30e2, c1267b1c):
- An Act that legislation.gov.uk doesn't have (its body a stored 404) has no order list. That need is absent, never a failure (`Sources.order_list_status/2`).
- RULES `a-law-legislation-gov-uk-does-not-have-is-absent`.

**The register dry run** (`round-4-register-dry-run.txt`) took 10 min 10 s over 80 laws and wrote nothing to the DB.
- 76 re-read; 4 hit legislation.gov.uk 502s (asc 2023/3, asp 2003/2, SI 2006/3368, SI 2014/1643).
- **56 of the 76 now match the feed.** The re-scrape clears them.
- **20 still differ:**
  - 11 are capped at one page of 1,000 effects (`register-stats-capped-at-1000`, as in `explained.json`): the Road Traffic Act 1988, the Town and Country Planning Act 1990, the Food Safety Act 1990, the New Roads and Street Works Act 1991, the Road Traffic Act 1991, the Employment Rights Act 1996, the Town and Country Planning (Scotland) Act 1997, the Equality Act 2010, the Data Protection Act 2018, SI 1986/1078 and SI 2010/2214.
  - 6 read more than our stored feed held, so legislation.gov.uk has moved. The dry run rewrote those feeds, and the next gate recounts them.
  - 3 read fewer, below the cap (the Wildlife and Countryside Act 1981, the Energy Act 2004, the Building Safety Act 2022), and their cause is to be found.
- **Live status moves (5):**

| Law | Before → after | Read |
|---|---|---|
| Public Health Act 1961 | in force → part revoked | stored 0/0 before; plausible |
| SI 2024/110 | in force → part revoked | fresh 56/6, more than the stored feed; plausible |
| Regulation (EC) 273/2004 (drug precursors) | in force → **revoked** by SI 2026/607 | that revocation is for N.I. only, and the law's own regions are unknown. This is the parked Register bug (a one-territory revocation read as whole). **Wrong; don't apply** |
| Regulation (EC) 111/2005 (drug precursors trade) | in force → **revoked** by SI 2026/607 | the same |
| Data Protection Act 2018 | part revoked → **in force** | capped: it read 969 of 2,214 effects, so it missed the revocations. **Wrong; don't apply** |

**Recommendation:**
- Re-scrape the 73 others, after a restore point of `legal_register`.
- Leave out those 3, and the 4 laws that hit errors, until a retry.
- Then `lat.stale` names the laws whose feed moved, for a rebuild and the gate. The capped laws go into `explained.json` after Jason reviews them.

## Register re-scrape (Jason's go: all 76)

- **Restore point** `2026-12-04-sources-round-4-register`: legal_register_uk, 19,782 rows.
- **The re-scrape** (`round-4-register-apply.txt`, the dry run's `--apply` over 76 laws) applied all 76. The 4 laws whose dry run hit gateway errors were left for a retry.
- **Jason chose all 76** over the 73 recommended. So the three moves read as wrong are applied: Regulations (EC) 273/2004 and 111/2005 are now revoked (SI 2026/607 revokes them for N.I. only), and the Data Protection Act 2018 is now in force (the 1,000-effect cap). The restore point holds their earlier values. The N.I.-only case is the parked Register bug, a one-territory revocation read as whole.
- **The other live moves:** the Public Health Act 1961 and SI 2024/110, both in force → part revoked.

**`lat.stale` after it** (`round-4-stale-after-register.txt`). All 199 Round 4 laws are stale:
- **feed, 73 laws:** this step's, rebuilt next.
- **commencement reader 188, amending reader 157, extent reader 118:** the newly fetched documents aren't read yet (413 amending laws, 623 extent readings). Those re-reads are the round's reader steps', not Sources'.
- **labels_version, 199 laws:** the known Switch-over staleness.

## Rebuild after the re-scrape (Jason's go), 2026-12-05

| Run | Machine time | Result |
|---|---|---|
| Restore point `2026-12-05-sources-round-4-build-4` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 120,196 |
| SI 2017/189 retry | seconds | body fetched; Schedules failed again (no longer needed after the build) |
| Dry run of the 4 (`round-4-register-dry-run-2.txt`) | ~1 min | all read. asp 2003/2, SI 2006/3368 and SI 2014/1643 now match the feed; asc 2023/3 reads 532/10 against a feed of 599–601; no live moves |
| Build of the 199 (`round-4-build-4.txt`) | 5 min 26 s | 199 built, 0 failed |
| Gate (`round-4-5.txt`) | 9 min 27 s | FAIL: needs 4,902; failures 4; register differences 18 |

**The 4 failures** are new needs named by this build:
- nia 2026/10, a new Northern Ireland Act amending the Climate Change Act 2009. It needs its feed and its introduction (for its Royal Assent).
- The sample for a new family, Historic Environment: wsi 2026/143's body and introduction.

**The 18 register differences:**

| Group | Laws | Proposed |
|---|---|---|
| Now matching | asp 2003/2, SI 2006/3368, SI 2014/1643 | re-scrape (their dry run is clean) |
| Capped at one page of 1,000 effects | the Road Traffic Act 1988, the Town and Country Planning Act 1990, the Food Safety Act 1990, the New Roads and Street Works Act 1991, the Road Traffic Act 1991, the Employment Rights Act 1996, the Town and Country Planning (Scotland) Act 1997, the Equality Act 2010, the Data Protection Act 2018, SI 1986/1078, SI 2010/2214 (11) | `explained.json`, `register-stats-capped-at-1000` |
| Below the cap, cause not found | the Wildlife and Countryside Act 1981 (feed 942 vs register 866), the Energy Act 2004 (994 vs 978), the Building Safety Act 2022 (642 vs 636), asc 2023/3 (601 vs 532) | Register's code (the stage reads fewer effects than the stored feed holds): park with the Register; `explained.json` as a known limit only on Jason's decision |

## Decision 4: the register's 1,000-row cap, fixed here (Jason 2026-12-05)

- **Question:** the register read one page of a law's changes table, 1,000 rows. 11 Round 4 laws were undercounted, and the Data Protection Act 2018's re-scrape read "in force" because its revocations lie past row 1,000. Fix it here, or explain and fix later?
- **Aim:** the time machine. A live status must not be read from part of the record.
- **Decided:** fix it here, then re-scrape (Jason). This crosses into the Register's code on his say-so.
- **Built** (b025d3ba): `Amending.fetch_all_rows/3` reads `&page=N` while a page is full, up to 50 pages.
- **Checked live:** the Data Protection Act 2018 has 1,000 + 1,000 + 271 = 2,271 rows, the page's own total. The Wildlife and Countryside Act 1981 has 1,085 rows, so it is capped too. The gate counts its feed as 942, which is why it looked to be under the cap.
- **Parked bug closed:** `register-stats-capped-at-1000` (Environmental Protection: Sources, 2026-11-08).

## Re-scrape with every page (Decision 4), 2026-12-05

- **Dry run** (`round-4-register-dry-run-3.txt`, 3 min 5 s): all 18 differing laws now read exactly their feed. That includes the 4 that looked to be below the cap: the Wildlife and Countryside Act 1981, the Energy Act 2004, the Building Safety Act 2022 and asc 2023/3. The only live move is the Data Protection Act 2018, in force → part revoked, which is right.
- **Restore point** `2026-12-05-sources-round-4-register-2` (legal_register_uk, 19,782 rows). Then the re-scrape (`round-4-register-apply-2.txt`, 3 min 3 s) applied all 18. The Data Protection Act 2018 now reads 2,214 changes and is part revoked.
- **`lat.stale`:** no Round 4 build is stale on its feed. Every law left stale is on reader readings (commencement 188, amending 157, extent 119) or on `labels_version`. Those are the reader steps' and Switch-over's.
- **Still wrong, from Jason's choice of all 76:** Regulations (EC) 273/2004 and 111/2005 read revoked, from an N.I.-only revocation (the parked Register bug, a one-territory revocation read as whole). The restore point `sources-round-4-register` holds their earlier status.

## The gate passes (2026-12-05)

- **Fetch round 5** (`round-4-fetch-5.txt`): nia 2026/10's feed and introduction, and wsi 2026/143's body and introduction. 4 fetched, 0 failed.
- **The gate** (`round-4-6.txt`, 9 min 22 s) **PASSES:** needs 4,902, failures 0, register differences 0. Pass items 2 and 3 are met.
- **Machine time for the fetch rounds,** recorded for the meta row:
  - fetching about 3 h 35 min (1 h 59 min, 1 h 10 min, 22 min, and two short retries);
  - builds about 25 min (5 builds);
  - gates about 66 min;
  - the register: about 16 min of dry runs and re-scrapes.

## Settle and Check (2026-12-05)

**Settle:**
- **Known limits:** all five decided (Jason), written as RULES `sources-known-limits-round-4`.
- **The 9 parked Sources items** are closed in the index: 4 fixed or fetched, 5 known limits (a188388d).
- **Pass item 6:** the switched families' stale counts are recorded with their causes (`round-4-stale-after-register.txt`) and handed to Switch-over. Round 4's own reader staleness belongs to the reader steps.

**Check:**

| Check | Machine time | Result |
|---|---|---|
| Restore point `2026-12-05-sources-round-4-check` | ~20 s | taken |
| Build of the 199 (`round-4-build-5.txt`) | 5 min 56 s | 199 built, 0 failed |
| Gate twice (`round-4-7a.txt`, `round-4-7b.txt`) | 9 min 23 s + 9 min 21 s | identical (`cmp`); PASS, 0 failures, 0 register differences |
| `mix test` | 3 min 8 s | 12,846 passed, 0 failures (2 skipped, 691 excluded) |
| format, `ash.codegen --check` | — | clean; Credo by the hooks on every code commit |
| Extended golden (`round-4-golden-extended.txt`) | 1 min 59 s | 43/50, the same verdicts as the baseline |

## Parking list

- ⬜ Amending-law reader, after the round: improve the reading of the full text from the readers' sample (`:sample`, up to 5 feed-trusted amending laws per family, seed 2002; Decision 3).

- ✅ Done 2026-12-04 (`2026-12-04-stamp-reach-by-function.md`): stamp-reach-by-function: pipeline stamps hash whole files, so a logic edit stales every law the stamp covers even where the output can't move (e.g. the caption regex staled 1,228 laws' order readings).

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
