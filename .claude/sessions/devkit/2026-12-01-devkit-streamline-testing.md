---
session: 'Devkit: streamline testing'
type: feature
status: closed
opened: '2026-12-01'
closed: '2026-12-02'
plan: .claude/plans/devkit-streamline-testing.md
outcome: success
topics: [devkit]

summary: >
  The default backend suite went from 6m05s to 2m02s by taking the store-reading tests (mix test.store, 379) and
  the frozen scoring-run tests (mix test.frozen, 7) out of it; the reader and pipeline unit tests stay as the
  cross-step regression net. Pre-push now runs only the checks the pushed files need, and the held upgrade push
  went through (12 commits, 2m57s).

decisions:
  - what: Store-reading (:clml_store) tests out of the default mix test, run by mix test.store
    why: they check a step's reading of the corpus, not the code a push changes; 40% of the suite; one timed out under load and blocked a push
    result: default 6m05s -> 2m28s; store tests 379 passed in 4m43s on their own
  - what: Frozen scoring-run tests (:frozen_run) out, run by mix test.frozen (Jason)
    why: 7 tests re-checking old Python runs byte for byte held ~26 s of 79 s summed test time
    result: default 2m28s -> 2m02s
  - what: Reader and pipeline unit tests kept in the default run
    why: a step's pass is a data verdict while its code keeps changing, and steps share modules; ~9,500 tests cost ~40 s
    result: the cross-step regression net kept
  - what: Pre-push scoped by the pushed files (docs none, backend/ backend checks, frontend/ frontend tests, toolchain/hooks/CI/other everything)
    why: every push ran dialyzer and both suites whatever it touched
    result: dry runs right on 7 cases; an unreadable range falls back to everything

metrics:
  default_suite: { before: "6m05s", after_store: "2m28s", after_frozen: "2m02s", tests_after: 12753 }
  store_suite: { tests: 379, wall: "4m43s" }
  water_industry_act: { ids: 23047, classify_alone: "25.3s" }
  reader_tests: { count: 9500, summed_time: "40s" }
  fixed_start_up: "~55s"

lessons:
  - title: Test count is not test time
    detail: the 9,500 reader tests summed ~40 s; 7 frozen-run tests and 379 corpus tests were most of the cost, and ~55 s of wall time is loading ~600 test files before any test runs. Measure per area (mix test --slowest writes per-test times) before cutting tests.
    tag: tooling
  - title: A dead pre-push check can hide for months
    detail: usage_rules 0.1.26 has no usage_rules.check task, so the hook has printed "not available - skipping" since the project was renamed; a skip that is only a warning is never noticed.
    tag: tooling

bugs:
  - pattern: "The making-laws classifier's amending-text reading is quadratic on a long Act: AmendingLaw.Text.before/2 takes Enum.take(doc.ids, at) and splits it for every top provision (e.g. Water Industry Act 1991, 23,047 ids: 25 s alone, past ExUnit's 60 s under load)"
    category: amending-text-before-quadratic
    module: SertantaiLegal.Scraper.AmendingLaw.Text
    affected: 10 checked laws over 5 s (ukpga 1991/56 25 s, 1990/43 16 s, 1995/25 11 s)
    fix: "Index the earlier ids once per doc (a position-ordered tuple or per-Part lists) so before/2 slices instead of re-taking the list"
    step: Amending-law reader
    status: open
  - pattern: "The pre-push usage-rules check has never run: usage_rules 0.1.26 has no `usage_rules.check` task, so the hook prints 'not available - skipping' on every push"
    category: dead-usage-rules-check
    module: .githooks/pre-push
    affected: every push since the project rename
    fix: "Drop the check, or replace it with what usage_rules offers (mix usage_rules.sync --check, if that exists in the version used)"
    step: Devkit
    status: open

artifacts:
  - .githooks/pre-push
  - .githooks/README.md
  - CLAUDE.md
  - backend/test/test_helper.exs
  - backend/mix.exs
  - backend/test/sertantai_legal/scraper/checks/extent_census_test.exs
  - backend/test/sertantai_legal/scraper/checks/extent_shapes_test.exs

depends_on:
  - 2026-12-01-devkit-deploy-baseline-and-versioning.md

enables:
  - pushes that run only what they touch; the Amending-law reader's quadratic before/2 parked to its step
---

# Session: Devkit: streamline testing (CLOSED)

## Problem

Every push runs everything: dialyzer, sobelow, the deps audit, usage rules, the full `mix test` (13,139 tests) and the frontend suite, whatever the push touched. On 2026-12-01 a backend-upgrade push was refused by one timeout: `MakingLawsCheckedTest` "UK_ukpga_1991_56 is making (enrichment)" (the Water Industry Act 1991) passed 60 s inside `AmendingLaw.Text.before/2` (`Enum.take`), after passing in the afternoon's full run. That module holds 379 hand-checked making-laws rows, each reading the law from the local CLML store (`@moduletag :clml_store`, async); the tag is skipped only where the store is absent (CI), so every local push reads the corpus. Jason (2026-12-01): review how sensible that test is in the normal harness, or run it only manually or exceptionally; streamline testing on the project.

## Todo

Plan: `.claude/plans/devkit-streamline-testing.md`, approved 2026-12-02 (decisions: store-reading tests out of the default run, `mix test.store` on demand; pre-push scoped by the paths a push touches; the Water Industry Act slowness raised to the Amending-law reader, not fixed here).

- ✅ Build: resume the session doc (active, with this plan); tick the deploy session's todo 1 (hub c854d05)
- ✅ Measure: one timed default `mix test --slowest 20` under systemd-run; the store tests' share and the top slow tests
- ✅ Find: time `MakingLaws.classify` on the Water Industry Act alone; confirm `before/2`'s quadratic take; `bug-raise` to the Amending-law reader
- ✅ Build, test first: `:clml_store` out of the default run; `mix test.store` alias; `mix test.store` passes; commit
- ✅ Build: scope the pre-push hook by changed paths (full run as fallback); README and CLAUDE.md lines; commit
- ✅ Verify: dry run of the hook on each case (docs, frontend, backend, hooks); the timed default suite after
- ✅ Build: the frozen scoring-run tests out of the default run, `mix test.frozen` (Jason 2026-12-02, added after the per-area measure)
- ✅ Push: list `origin/main..HEAD`, push on Jason's go, check what GitHub received
- ✅ Close: session doc, parking list (`--stale`, offer the scoping to the hub); then the deploy session's close (#204 close and comment, #220 comment)

## Pass rule (fixed)

1. `mix test` (default) runs no `:clml_store` test; the excluded count shown; the suite passes.
2. `mix test.store` runs the 14 store modules and passes (379/379 checked making-laws rows included).
3. A dry run of the pre-push hook picks the right checks: docs-only light checks only; frontend-only the frontend tests; backend the backend checks; `.githooks/` everything.
4. The default suite's time before and after recorded.
5. Commit hooks pass, nothing staged, no `--no-verify`.
6. The held commits push with the new hook passing (Jason's go).

**The stop:** excluding the store tests makes another test fail; the hook's range detection can't be made reliable (then it falls back to everything).

## Dependencies

- ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md` (the upgrade push that showed it)

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|

## Parking list

- Devkit: `mix test --stale` for backend-only lib pushes — dropped for now: the suite is 2m02s, ~55 s of it fixed start-up that `--stale` does not remove; revisit if the suite grows.
- Hub: offer the pre-push scoping (by pushed paths) as a devkit pattern — dropped as an item: noted in the Outcome for a hub session (pre-push is each repo's own).
- Devkit: the usage-rules pre-push check never runs — bug entry `dead-usage-rules-check` (step Devkit).

## Results

- **Measure (before):** default `mix test --slowest 20`, quiet machine (load 0.5): 6m05s wall, 13,139 passed, 2 skipped, 305 excluded. The top 20 took 144 s (39.8%); 16 of them are checked making-laws rows (Water Industry Act 1991 25.3 s, Environmental Protection Act 1990 16.4 s, Environment Act 1995 11.0 s), the rest frozen extent-check reports (~5 s each).
- **Find:** the Water Industry Act 1991 alone: load 13 ms, `Doc.new` 3.6 s, `MakingLaws.classify` 25.3 s over 23,047 ids. `Text.before/2` re-takes and splits the ids list for each top provision (the timeout's stack): quadratic. Raised to the Amending-law reader (bugs above), not fixed here.
- **Pre-push scoped (f6d772c6):** `push_scope` reads the pushed range from git's ref lines; dry runs (`PREPUSH_DRY_RUN=1`) on real commits: docs-only (b19f935f) none; backend (7fe84048) backend only; frontend (e79db6b4) frontend only; a `.githooks` commit both; the held range both (it touches `.tool-versions` and CI); an unknown remote sha, a new branch and a delete fall back to both.
- **Store tests out (see the commit after f6d772c6):** `test_helper.exs` always excludes `:clml_store`; `mix test.store` (alias, test env via `cli/0`) runs them: 379 passed in 4m43s. Default `mix test` after: **2m28s** (was 6m05s), 12,760 passed, 2 skipped, 684 excluded (305 + the 379 store tests: nothing lost). Slowest now the frozen extent-check reports (~5 s each).
- **Per area (after run):** the reader and pipeline unit tests are ~9,500 of 12,760 but ~40 s of the 79 s summed test time (change vocabulary 4,251 tests 7.9 s; Commencement 2,495 8.1 s; Amending-law 1,883 5.4 s). Kept in the default run: a step's pass is a data verdict, its code keeps changing and the steps share modules (`AmendingLaw.Doc`, `Text`), so these are the cross-step regression net. About 55 s of the wall time is fixed (loading ~600 test files, sandbox) before any test runs.
- **Frozen runs out (Jason 2026-12-02):** `@describetag :frozen_run` on the extent census run-07 and extent shapes run-03 describes (7 tests, ~26 s of test time); `mix test.frozen` 7 passed. Default `mix test` now **2m02s**, 12,753 passed, 2 skipped, 691 excluded.

## Outcome

Pushed 2026-12-02 (76052062..ce71d1c3; the scoped hook ran backend and frontend, every check passed, 2m57s).

1. PASS — `mix test` runs no `:clml_store` (or `:frozen_run`) test: 12,753 passed, 2 skipped, 691 excluded.
2. PASS — `mix test.store` 379 passed (4m43s); `mix test.frozen` 7 passed.
3. PASS — pre-push dry runs: docs-only none, frontend-only frontend, backend backend, `.githooks` both; new branch, unknown remote sha and delete fall back to both.
4. PASS — default suite 6m05s before, 2m02s after.
5. PASS — hooks on every commit, nothing staged, no `--no-verify`.
6. PASS — the held commits pushed with the new hook passing.

Docs changed: CLAUDE.md (Git Commit Rules: the scoped pre-push, `mix test.store`), `.githooks/README.md`, `test_helper.exs`'s notes. Knowledge: devkit — legal's pre-push is scoped by the pushed files (a pattern for the hub to offer; a hub session updates the note).

