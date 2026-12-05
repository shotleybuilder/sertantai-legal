---
session: 'Round 4: Sources'
status: closed
resumed: '2026-12-04'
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
  - pattern: "Regulations (EC) 273/2004 and 111/2005 read revoked after Round 4's register re-scrape, from SI 2026/607's revocation for N.I. only (the law's own regions unknown, so a one-territory revocation reads as whole)"
    category: one-territory-revocation-read-as-whole
    module: LiveStatus
    affected: 2 laws (Round 4)
    fix: "read a revocation's regions against the law's extent before calling it whole; then restore the two from the register restore point sources-round-4-register or re-scrape"
    step: Register
    status: open
  - pattern: "The readers' sample of feed-trusted amending laws (up to 5 per family, seed 2002; 203 documents held) is not yet used to improve the reading of the full text (Decision 3)"
    category: feed-trusted-sample-not-read
    module: Amendment.ReadLaw
    affected: 203 documents
    fix: "after the round: read the sample with the Amending-law reader and compare with the feed, class by class"
    step: Amending-law reader
    status: open
opened: '2026-12-04'
closed: '2026-12-05'
outcome: success
summary: >
  Round 4's Sources gate passes on QQ's 199 laws: 4,902 needs held or absent with a reason, 0 failures and 0 register
  differences, two runs identical. The feed is trusted for amending laws from 2002 (Decision 3), which cut the needs
  from 7,220 to about 4,900, and the register now reads every page of a law's changes (Decision 4). The step close
  passes Sources and fails only on inherited gates (checked rows 48, stale laws 199), as at Making laws.
decisions:
  - what: "The round keeps to QQ's register via Rounds.register/1 and family_filter (Decision 1)"
    why: "Round 4 as a family read 447 laws, 248 outside QQ's register; lat.step_close has no --laws"
    result: "199 laws in every task (f14d4aa4)"
  - what: "Switched families' code-made staleness handed to Switch-over (Decision 2)"
    why: "Jason: clearing now would be undone by the next reader fix; stamp reach by function first"
    result: "pass item 6 reworded; stamp reach by function landed mid-step"
  - what: "Trust the feed for amending laws from 2002: no territory texts unless a change by them is in a feed gap; a seeded sample per family instead (Decision 3)"
    why: "After one fetch round the needs grew from 3,904 to 7,220, 1,749 of the 2,160 failures documents from 2002"
    result: "failures 2,160 -> 1,138; needs 4,902 at the close (f3892c72; RULES feed-trusted-from-2002)"
  - what: "The register reads every page of a law's changes table (Decision 4)"
    why: "One page of 1,000 rows undercounted 15 laws and read the Data Protection Act 2018 as in force"
    result: "18 register differences -> 0 (b025d3ba); DPA 2018 part revoked from all 2,214 changes"
  - what: "2006 c.91 (a note's miscitation of the Road Safety Act 2006) and five parked items are known limits"
    why: "legislation.gov.uk's own data, or outside QQ's needs; nothing to fetch"
    result: "RULES a-law-legislation-gov-uk-does-not-have-is-absent, sources-known-limits-round-4"
  - what: "Jason applied all 76 register re-scrapes over the 73 recommended"
    why: "his call"
    result: "two drug-precursor regulations read revoked from an N.I.-only revocation (parked with the Register)"
metrics:
  gate: { needs: 4902, failures: 0, register_differences: 0, repeatable: true }
  needs_growth: { baseline: 3904, after_build_1: 7220, after_2002_rule: 4713, close: 4902 }
  fetch: { rounds: 5, fetched: 2873, machine_time_min: 215 }
  builds: { count: 6, laws: 199, failed: 0, minutes_each: "4.5-6" }
  register: { rescraped: 94, live_moves: 6 }
  tests: { mix_test_passed: 12846, failures: 0, golden_extended: "43/50 unchanged" }
lessons:
  - title: "Needs grow after the first build; measure them by the document's year before fetching again"
    detail: "The first build of laws never built for the round named many more amending laws (3,904 -> 7,220). Splitting the failures by year showed 1,749 were from 2002, where the feed is trusted; the 2002 rule halved the fetch."
    tag: data
  - title: "A gate count and a register count can differ by counting, not by cap"
    detail: "The Wildlife and Countryside Act 1981's feed counts 942 by the gate's rule but its changes table holds 1,085 rows, so it looked under the 1,000 cap when it was capped. Check the table's own total before calling a difference unexplained."
    tag: data
  - title: "A one-page read can flip a live status"
    detail: "The register's 1,000-row read missed the Data Protection Act 2018's revocations and re-scraped it as in force; reading every page fixed it. Check live moves on capped laws before an apply."
    tag: data
  - title: "Watch the disk on long fetches"
    detail: "/var fell to 669 MB during fetch round 2 (another session's Docker builds); pruning the build cache freed 6 GB. Check df before a build: Postgres stops on a full disk."
    tag: infrastructure
artifacts:
  - backend/lib/sertantai_legal/scraper/sources.ex
  - backend/lib/sertantai_legal/scraper/sources/held.ex
  - backend/lib/mix/tasks/lat.sources.ex
  - backend/lib/sertantai_legal/scraper/amending.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/rounds.ex
  - backend/lib/sertantai_legal/scraper/amendment/pattern_source.ex
  - docs/lat-change-pipeline/RULES.md
  - docs/lat-change-pipeline/WORKFLOW.md
  - backend/data/reports/sources/round-4-runs.md
  - .claude/plans/2026-12-04-round-4-sources.md
depends_on:
  - 2026-12-03-round-4-making-laws.md
  - 2026-12-01-round-four-sources-and-staleness.md
  - 2026-12-04-stamp-reach-by-function.md
enables:
  - "Round 4: the Feed reader and the reader steps, with every needed source held"
plan: .claude/plans/2026-12-04-round-4-sources.md   # plan 2 (Decision 3), approved 2026-12-04; plan 1's file was overwritten by the stamp-reach plan, so this doc's todos and pass rule are its record
family: Round 4
step: Sources
---

# Session: Round 4: Sources (CLOSED)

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
- ✅ Settle, Check and close: the 111 stale builds; known limits for rows 4, 5, 7, 8 and 9 (Jason); two identical gates; `mix test`, Credo, format, codegen; extended golden; step close (Jason's go); meta row; session close; push on Jason's go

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

## Decision 4: the register's 1,000-row cap, fixed here (Jason 2026-12-05)

- **Question:** the register read one page of a law's changes table, 1,000 rows. 11 Round 4 laws were undercounted, and the Data Protection Act 2018's re-scrape read "in force" because its revocations lie past row 1,000. Fix it here, or explain and fix later?
- **Aim:** the time machine. A live status must not be read from part of the record.
- **Decided:** fix it here, then re-scrape (Jason). This crosses into the Register's code on his say-so.
- **Built** (b025d3ba): `Amending.fetch_all_rows/3` reads `&page=N` while a page is full, up to 50 pages.
- **Checked live:** the Data Protection Act 2018 has 1,000 + 1,000 + 271 = 2,271 rows, the page's own total. The Wildlife and Countryside Act 1981 has 1,085 rows, so it is capped too. The gate counts its feed as 942, which is why it looked to be under the cap.
- **Parked bug closed:** `register-stats-capped-at-1000` (Environmental Protection: Sources, 2026-11-08).

## Runs

Every fetch round, build, gate, register run and check, with its machine time: `backend/data/reports/sources/round-4-runs.md`.

## Step close

`mix lat.step_close --family "Round 4" --step "Sources"` (10 min 35 s; `round-4-step-close.txt`):
- PASS Sources.
- FAIL Checked rows: 48 changed of 744. This is the same split as at the Making laws close and the Waste, Water and Climate switch-over (REACH, OSRPA 1963, NISR 1997/1774), parked with the Extent reader and Switch-over.
- FAIL Stale laws: 199. These are reader readings of the newly fetched documents (commencement 188, amending 157, extent 119) and `labels_version`, owned by the round's reader steps and Switch-over. No build is stale on its feed.

## Outcome

**PASSED** on its own pass rule. The close fails only on the two inherited gates, as Making laws did.

- **Docs changed:**
  - RULES: `feed-trusted-from-2002`, `a-law-legislation-gov-uk-does-not-have-is-absent`, `sources-known-limits-round-4`, and a pointer in `sources-fetch-failures-swept-each-step`.
  - WORKFLOW: the Sources note on the 2002 rule.
- **Compliance follow-up:** compliance reads `legal_register`, and 94 laws' change statistics and 6 live statuses moved. They reach production by the next delta sync. The two drug-precursor regulations' "revoked" is wrong (parked with the Register), so hold them back from a sync until fixed.
- **Knowledge:** none.
- **Changelog:** none. Legal has no `CHANGELOG.md` or roadmap (`roadmap=none`).

## Step report

**1. Verdict and pass rule: PASSED** (the close fails on inherited gates only).

| Pass rule | | Figure |
|---|---|---|
| Scope: the round reads QQ's laws | ✅ | 199 laws in every task |
| Held: every needed document held or absent with a reason | ✅ | 4,902 needs, 0 failures |
| Register: feeds match the register | ✅ | 0 differences (after Decision 4) |
| Repeatable | ✅ | two gate runs identical |
| Parked bugs closed | ✅ | 9 of 9: 4 fixed or fetched, 5 known limits |
| Stale builds handed on | ✅ | switched families' counts recorded, handed to Switch-over |
| Checks | ✅ | `mix test` 12,846 passed, 0 failures; format and codegen clean; extended golden 43/50, unchanged |
| Step close | ⚠️ | Sources PASS; checked rows 48 and stale laws 199 inherited |

**2. The phases as run**

| Phase | What happened |
|---|---|
| Measure | Baseline gate: 3,904 needs, 1,560 failing. The stale code was found, and the step paused for stamp reach by function. |
| Find | The 9 parked bugs were sized against QQ's needs. Only one Northern Ireland item touches QQ. |
| Fix | The round keeps to QQ's register. A held copy that is another instrument is no longer counted. After fetch round 1: the 2002 rule, the register reading every page, and the "2006 c.91" known limit. |
| Rebuild then fetch | 5 fetch rounds, 2,873 documents, about 3½ h. 6 builds of 199 laws, none failed. 94 laws re-scraped into the register, after restore points. |
| Settle | Five known limits decided. The 9 parked items were closed. |
| Check and close | The gate ran twice, identical, PASS. Full tests and golden were green. The step close fails on inherited gates only. |

**3. Decisions**

| Question | Chosen | What it means |
|---|---|---|
| How does the round keep to QQ's laws? | The round carries QQ's register | Every task reads 199 laws, not 447 |
| Clear the switched families' code-made staleness now? | No, at Switch-over | `lat.stale` stays non-zero until then |
| Fetch every text for laws from 2002? | No: trust the feed, keep the date and missing-change texts, and keep a sample per family | Needs about 4,900 instead of 7,220+. Territory for those changes is derived from the feed. |
| The register's 1,000-row cap | Fixed here | Change counts and live status are read from every page. The Data Protection Act 2018 is part revoked again. |
| Which register re-scrapes to apply? | All 76 | Two drug-precursor regulations read revoked though only revoked in N.I. (parked). |
| The five parked items and "2006 c.91" | Known limits | Written in RULES; nothing to fetch |

**4. Bugs by owner**

| | Bugs |
|---|---|
| This step fixed | the 30-day clock; copies held under another path; Schedules only on the backlog; amending parts not held (fetched); the register's 1,000-row cap (Register's code, on Jason's say) |
| Closed as known limits | consolidation repeal not held; PDF-only repealing schedules; the Corporation Tax Act 2010's Schedules; SI 2019/473's Schedules; Northern Ireland orders' commencing orders; "2006 c.91" |
| This step left open | none |
| Passed to other steps | Register: a one-territory revocation read as whole (the two drug-precursor regulations). Amending-law reader: use the readers' sample. Switch-over: the switched families' code-made staleness (1,250 builds). |
| Inherited | checked rows 48 (Extent reader, Switch-over); stale laws 199 (the round's reader steps, Switch-over) |

## Parking list

- ⬜ → bug `feed-trusted-sample-not-read` (Amending-law reader), after the round: improve the reading of the full text from the readers' sample (`:sample`, up to 5 feed-trusted amending laws per family, seed 2002; Decision 3).

- ✅ Done 2026-12-04 (`2026-12-04-stamp-reach-by-function.md`): stamp-reach-by-function: pipeline stamps hash whole files, so a logic edit stales every law the stamp covers even where the output can't move (e.g. the caption regex staled 1,228 laws' order readings).

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| — | none | — | no agent in this step | — | — |
