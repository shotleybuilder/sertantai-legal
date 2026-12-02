---
session: 'Round 4 readiness: Sources sweep and staleness'
type: feature
status: active
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md
issues: [217, 201, 218, 206]
opened: '2026-12-01'
---

# Session: Round 4 readiness: Sources sweep and staleness (ACTIVE)

## Problem

The Waste, Water and Climate retrospective (Decisions 1 and 2, Jason 2026-12-01) decided changes to land before round 4. In that round, six step closes passed Sources failures (19–27) on as "inherited", though RULES `sources-fetch-failures-swept-each-step` says sweep them. Version stamps for the later steps still stale whole rounds, and Sources' 30-day freshness rule moves the gate by the calendar.

## Todo

Plan: `~/.claude/plans/gleaming-doodling-matsumoto.md`, approved 2026-12-02 (Jason's decisions: the code hash for all pipeline stamps, not ParserVersion or LabelVersion; no clock in freshness, a held non-register document is fresh).

- ✅ Build: resume the session doc (active, with this plan, todos re-homed)
- ✅ Build, test first: the step close owns fetch-only Sources failures (`Step` gains a kind; `lat.sources` sets it; `Step.line`, `StepBugs` and the tests that held the old wording) (#217)
- ✅ Build, test first: `needs/2` widened (`:amending`: body, Schedules, introduction; the Act's feed); dry-run counts on Waste, Water and Climate (#217) — by evidence, Decision 3
- ✅ Build, test first: freshness without a clock: `register_valid` stamped at fetch, `stale?` and `feed_status` without age, the `--stamp` backfill (Jason's go: writes meta files) (#201)
- ✅ Build, test first: the `SourceVersion` code hash for the pipeline stamps, `KnownLimits` by glob; reach tests green (#218)
- ✅ Verify: digests before; re-read, rebuild and refold under the new stamps (Jason's go, restore point of the tables they write); digests, refold count and `lat.stale` compared (#218)
- ✅ Build: the Waste, Water and Climate fetch (Jason's go), then the Sources gate and the Extent reader's gate re-run, the 9 recorded (#206)
- ⬜ Close: RULES and WORKFLOW lines, parked bugs marked fixed, the round-4 meta's line ticked, issues closed, push (Jason's go)

## Pass rule (fixed)

1. A Sources failure only of not-fetched, incomplete or stale documents prints as the closing step's own ("fetch before this close: `mix lat.sources --family F --fetch`") and `StepBugs` lists it under this step's open items, not inherited; a Sources code fault still names Sources. Tests show both.
2. `needs/2` needs every amending law's body, Schedules and introduction, and every amending Act's feed (`:amending`) [amended by Decision 3: Schedules by evidence, introductions only where read]; a unit test shows each; a Waste, Water and Climate dry run records the needs before and after.
3. `stale?` uses no clock; unit tests: a register law stamped and then revised (stale), one unrevised a year (fresh), a non-register document held a year (fresh), a feed held a year (fresh). `--stamp` backfills `register_valid` only where the register's date is on or before the copy's `fetched_at`.
4. The code hash: same digest across a doc, spec, type, comment or whitespace edit, different for a body edit (tests); adding a known-limits file moves no stamp; every architecture reach test still passes.
5. After the re-read, rebuild and refold under the new stamps: `lat.changes_digest --built` byte-identical before and after; the refold changes 0 label rows; `mix lat.stale --strict` 0 stale.
6. After the fetch, `mix lat.sources --family "Waste, Water and Climate"` PASS; the Extent reader's gate re-run on the family, the 9 groups recorded.
7. `mix test` passes; compile `--warnings-as-errors`, format, `credo-diff.sh`, `ash.codegen --check` clean (no migration); hooks pass, nothing staged, no `--no-verify`.

**The stop:** the digests or refold differ; the widened needs add more than about 1,500 documents to fetch for the family (count to Jason first); a migration is needed; still red after about 1 day.

## Scope

In: `scraper/sources.ex`, `sources/held.ex`, `mix lat.sources`; `clml_store.ex` (`register_valid` meta); `gate/step.ex`, `gate/step_bugs.ex`, `mix lat.step_close`; `source_version.ex` (`hash: :code`) and the pipeline stamps (build `Version`, `FoldVersion`, Commencement and Extent read versions, Amending-law `ReaderVersion` and `CatalogueVersion`, feed and markup catalogue versions, `FeedVersion`); `known_limits.ex`; tests; RULES, WORKFLOW. Out: readers', Merge's, Evidence's and the fold's logic; `ParserVersion`, `LabelVersion`; function-level reach; #214, #215, #216, #219/#191; the other parked Sources bugs (round 4's Sources step). Cross-repo: none.

## Dependencies

- ✅ Waste, Water and Climate: Retrospective (Decisions 1 and 2)

## Parking list

- LAT parser: `parser-version-whole-mix-lock` — `ParserVersion` hashes the whole `mix.lock`, so the backend upgrade (7fe84048, 2026-12-01) staled 1,644 laws' parses with no parser change (last parse stamp 4cf7d6e7fbc2, 2026-11-18; now 7bfd55165131). Fix: `deps:` naming only the parser's dependencies (sweet_xml …); a re-parse or restamp decided with it. Not this session's (ParserVersion out of scope).
- LAT parser / Switch-over: the fold stamps of the 1,092 switched laws stay behind (`fold_version`) because `lat.vocabulary --build --stale` sends a parse-stale law to `mix lat.reparse`, never to a refold. Labels are proven equal (dry run 0 of 204,000 rows differ), so only the stamps lag. They move with the parser stamp fix above (a restamp, or the re-parse it decides).
- Switch-over: old-path labels `labels_version` 552 stale — `LabelVersion` lists five stamp files this session edited (`hash: :code`). Re-made when their families switch in round 4, as last round left the old-path labels to Switch-over.

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|

## Results

- **Step close (4baa0be6, #217):** `Gate.Step` gains `kind: :fetch`; `Sources.gate_step/2` marks a gate failing only on documents (not fetched, incomplete, stale) as a fetch, printed "fetch before this close: mix lat.sources --family "F" --fetch"; `StepBugs` lists it under this step's open items, never inherited; a register difference still names Sources. Tests: step, step_bugs, sources.
- **Needs (ebfafa82, #217):** `:territory` becomes `:amending`: every amending law's body; its Schedules where a change by it is made by a Schedule (`change_facts` `schedule_made`) or on the backlog; an amending Act's feed. Waste, Water and Climate dry runs (4m20s each):

  | Rule | Needed | Failures (to fetch) |
  |---|---|---|
  | before | 4,549 | 27 |
  | blanket (body, Schedules, introduction, feed) | 6,668 | 1,515 (1,145 introductions, 270 Schedules, 52 feeds, 43 stale) |
  | by evidence (Decision 3) | 4,895 | 122 (52 Act feeds, 21+8 Schedules, 37 stale, 4 others) |

- **Chains (for Decision 3):** Sources goes at most two hops and never follows an amending law's own amenders. In this family, 191 of 565 laws have no amending law; the median has 1; the Water Industry Act 1991 has 110, the Water Resources Act 1991 73, EPA 1990 51. Of 1,163 distinct amending laws, 790 touch one family law; 704 of 2,237 law–amender pairs make one change. 413 amending laws made a change by a Schedule.

## Decision 3: needs by evidence (Jason 2026-12-02)

**Question:** "every amending law's body, Schedules, introduction and feed" (the retrospective's wording) gave 1,515 documents to fetch for one family, about 11× that for round 4. **Aim:** `coverage-from-lgu` at a round in hours. **Chosen:** by evidence: every body; Schedules where a change is made by a Schedule or is on the backlog; an amending Act's feed; introductions only where read (an SI stating no extent, an Act with no Royal Assent held). RULES `sources-fetch-failures-swept-each-step` wording to match (close).
- **Freshness (999f9737, #201):** `ClmlStore.fresh?/2` and `Sources.stale?/2` have no clock: a register law's copy is stale only when `md_dct_valid_date` is after both its `dct:valid` and `register_valid` (stamped at fetch by `Client.fetch_xml` from `law_valid`, and by `lat.sources --fetch`); a document the register doesn't hold is fresh while held; a feed read whole is held (the register's counts judge it). The register update-time test is gone. `mix lat.sources --stamp` backfills copies fetched on or after the register's date (meta files only; run on Jason's go).
- **Stamps (b01f421c, #218):** `SourceVersion` `hash: :code` (`code/1`: quoted form without docs, specs, types, comments, layout, line metadata) on 16 pipeline stamps; ParserVersion, LabelVersion and the enabling cache's keep every byte. `KnownLimits.files/0` finds `switch-over/*-known-limits.md` at run time. Default suite 12,765 passed (118.7 s), architecture reach tests green.
- **Stale after the stamp move** (`mix lat.stale`, 91 s): change register code 002db4d0582e, 1,261 of 1,261 built laws stale (code_version 1,261; commencement reader 1,239; extent reader 930, 4,099 amending laws; amending reader 861, 2,367 amending laws); switched labels 1,092 of 1,092 (fold_version). Digest before: 1,261 laws (scratchpad `digest-before.tsv`, 33 s).
- **No output moves (todo 6, 2026-12-02):** restore point `2026-12-02-stamps-code-hash` (7 tables, 33 s). The re-read of every build's stale readings (`scratchpad reread_all.exs`, the chain over all builds without build/stale; reports `data/reports/reread/stamps-code-hash-*.txt`): amending readings 2,367 laws, 0 changed (1,709 s); own clauses 1,325, 0 written (85 s); amending clauses 2,127, 0 written (376 s); orders 183 (122 s); feed rules 159, 0 written (158 s); extents 4,099 (1,296 s). Rebuild of 1,261 laws in 636 s, 0 failed; `lat.stale` change register 0 of 1,261 stale. Digests: 1,258 of 1,261 byte-equal; the 3 others (1883 c.3, 1988 c.52, 1995 c.21; 73, 6,480, 5,554 changes, counts equal) differ only in the order of two same-day commencement stages in one claim each (the parked `stage-order-follows-store-order` class), not in any value. Switched-label dry run (`lat.label_switch --stored`, all 14 families): 0 of 204,000 rows differ, current statuses equal. Refold: 0 folded, all 1,092 routed to re-parse (parser stamp, parked above). `lat.stale --strict --switched`: change register 0; labels 1,644 parser, 1,092 fold, 552 old-path labels, 2 labels behind changes (1920 c.65, 1963 c.41: their `extent_rules` moved in the re-read, value-equal).
- **Stamp backfill (2026-12-02):** `lat.sources --stamp` stamped 1,598 Waste, Water and Climate copies; stale 37 → 0.
- **The fetch (#206, 2026-12-02):** 85 documents (8 m 38 s), then 5 the new feeds named (one hop: SSI 2014/127, 1998 c.45, SI 2017/1179), then 20 introductions after the rule fix below; 110 fetched, 0 failed. Sources gate: **PASS**, 0 failures (needed 4,980: own 565, feed 543, amending 1,722, introduction 798, enabling parent 97, dates 488, backlog 763, royal assent 2).
- **Rule fix (ed98d9bd):** `Sources.clause?/2` counted a list as stating an SI's extent, so SI 2019/583 (regs 2, 35, 35A named) never needed its introduction and its 17 Schedule changes stayed unbounded. Now only a default counts; Waste, Water and Climate needs 20 introductions more.
- **Extent reader gate after the fetch:** 38 extent readings re-read (15 + 3 stale, SI 1999/416, SI 2019/583, then the 20): our faults 18 → 0; sweep misses 0. The 9 unnamed no-bound groups (35 changes), none now "not held": SI 2019/583 not named 17 (stored changes built before its powers reading); SI 2007/2903 no powers clause 6; 2013 c.22 unread statements 3; SI 1999/416 provision not named 3 (its parent 1998 c.45 now held and read); SI 1997/2971 provision not named 2; SI 2017/524 and SI 2023/1267 same or not named 2 each; 2003 c.43 1; SI 2009/1890 no powers clause 1. Reviewing them is the Extent reader's in round 4 (withheld.json). Report `data/reports/extent-reader/wwc-after-fetch-3.txt`.
- **Stale after the fetch:** change register 111 of 1,261 builds (extent rules 105, amending reader 50 with 22 amending laws on other text, law text 1). The usual re-read and rebuild after a fetch; Jason's call (below).
