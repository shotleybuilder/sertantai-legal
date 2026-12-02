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
- ⬜ Build, test first: the step close owns fetch-only Sources failures (`Step` gains a kind; `lat.sources` sets it; `Step.line`, `StepBugs` and the tests that held the old wording) (#217)
- ⬜ Build, test first: `needs/2` widened (`:amending`: body, Schedules, introduction; the Act's feed); dry-run counts on Waste, Water and Climate (#217)
- ⬜ Build, test first: freshness without a clock: `register_valid` stamped at fetch, `stale?` and `feed_status` without age, the `--stamp` backfill (Jason's go: writes meta files) (#201)
- ⬜ Build, test first: the `SourceVersion` code hash for the pipeline stamps, `KnownLimits` by glob; reach tests green (#218)
- ⬜ Verify: digests before; re-read, rebuild and refold under the new stamps (Jason's go, restore point of the tables they write); digests, refold count and `lat.stale` compared (#218)
- ⬜ Build: the Waste, Water and Climate fetch (Jason's go), then the Sources gate and the Extent reader's gate re-run, the 9 recorded (#206)
- ⬜ Close: RULES and WORKFLOW lines, parked bugs marked fixed, the round-4 meta's line ticked, issues closed, push (Jason's go)

## Pass rule (fixed)

1. A Sources failure only of not-fetched, incomplete or stale documents prints as the closing step's own ("fetch before this close: `mix lat.sources --family F --fetch`") and `StepBugs` lists it under this step's open items, not inherited; a Sources code fault still names Sources. Tests show both.
2. `needs/2` needs every amending law's body, Schedules and introduction, and every amending Act's feed (`:amending`); a unit test shows each; a Waste, Water and Climate dry run records the needs before and after.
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

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|

## Results
