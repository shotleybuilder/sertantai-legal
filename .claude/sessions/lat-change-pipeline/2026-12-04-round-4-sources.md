---
session: 'Round 4: Sources'
status: active
opened: '2026-12-04'
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md   # approved 2026-12-04
family: Round 4
step: Sources
---

# Session: Round 4: Sources (ACTIVE)

## Problem

Sources (step 1) for round 4. The aim: every document the later steps need for QQ's 199 laws with rows in the 31 families is held locally, or known to be absent upstream (AIMS `coverage-from-lgu`). Two gaps:
- "Round 4" as a `--family` reads 447 laws with rows, and 248 of them are outside QQ's register (Making laws Decision 4).
- 9 parked Sources bugs and 111 builds staled by the pre-round fetch wait for this step.

## Todo

- ⬜ Measure: session doc; meta row opened; baseline gate on QQ's 199 laws via `--laws` before any fix (`round-4-0.txt`); extended golden baseline; `mix lat.stale` for the 111 inherited builds
- ⬜ Find: each parked bug sized against the baseline (store-path mismatches, 2010 c.4 and SI 2019/473 reach, the NI orders upstream, the consolidation repeal)
- ⬜ Fix, test first, one batch: Decision 1 (the round's register in `Rounds` and `family_filter`); the held-under-another-path check (parked bug 2); rows 1 and 6 confirmed fixed
- ⬜ Rebuild then fetch, round 1 (Jason's go): fetch the gate's failures; restore point `sources-round-4-build`; build QQ's 199 laws once (`lat.vocabulary --build --family "Round 4"`, under systemd-run MemoryMax); full-needs gate
- ⬜ Rebuild then fetch, further rounds (Jason's go each fetch): until 0 failures; register differences dry run → Jason → restore point → re-scrape; rebuild laws whose feed moved
- ⬜ Settle (Jason's go): restore point; rebuild the 111 inherited stale builds; `lat.stale` re-checked; known limits (rows 4, 5, 7, 8, 9 as decided) into RULES
- ⬜ Check: two gate runs identical; targeted tests and `mix test`; Credo, format, codegen; extended golden; step close (Jason's go), which is also the Sources sweep
- ⬜ Close: WORKFLOW Sources (round figures, the round register); RULES; meta row; index entries; session close; push on Jason's go with bcb1f3e7

## Dependencies

- ✅ `2026-12-03-round-4-making-laws.md` closed (Decision 4: QQ's register is the round's scope)
- ✅ `2026-12-01-round-four-sources-and-staleness.md` closed (#217 sweep, #201 no clock; 111 stale builds left to this step)

## Pass rule (fixed)

1. **Scope:** `mix lat.sources --family "Round 4"` reads 199 laws, and `rounds_test` holds the round's register.
2. **Held:** every needed document is held, or absent with a reason (no XML upstream, 404, or a named known limit). The gate prints 0 failures.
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

## Parking list

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
