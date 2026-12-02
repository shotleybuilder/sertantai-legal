---
session: 'Devkit: streamline testing'
type: feature
status: active
opened: '2026-12-01'
plan: .claude/plans/devkit-streamline-testing.md
---

# Session: Devkit: streamline testing (ACTIVE)

## Problem

Every push runs everything: dialyzer, sobelow, the deps audit, usage rules, the full `mix test` (13,139 tests) and the frontend suite, whatever the push touched. On 2026-12-01 a backend-upgrade push was refused by one timeout: `MakingLawsCheckedTest` "UK_ukpga_1991_56 is making (enrichment)" (the Water Industry Act 1991) passed 60 s inside `AmendingLaw.Text.before/2` (`Enum.take`), after passing in the afternoon's full run. That module holds 379 hand-checked making-laws rows, each reading the law from the local CLML store (`@moduletag :clml_store`, async); the tag is skipped only where the store is absent (CI), so every local push reads the corpus. Jason (2026-12-01): review how sensible that test is in the normal harness, or run it only manually or exceptionally; streamline testing on the project.

## Todo

Plan: `.claude/plans/devkit-streamline-testing.md`, approved 2026-12-02 (decisions: store-reading tests out of the default run, `mix test.store` on demand; pre-push scoped by the paths a push touches; the Water Industry Act slowness raised to the Amending-law reader, not fixed here).

- ✅ Build: resume the session doc (active, with this plan); tick the deploy session's todo 1 (hub c854d05)
- ⬜ Measure: one timed default `mix test --slowest 20` under systemd-run; the store tests' share and the top slow tests
- ⬜ Find: time `MakingLaws.classify` on the Water Industry Act alone; confirm `before/2`'s quadratic take; `bug-raise` to the Amending-law reader
- ⬜ Build, test first: `:clml_store` out of the default run; `mix test.store` alias; `mix test.store` passes; commit
- ⬜ Build: scope the pre-push hook by changed paths (full run as fallback); README and CLAUDE.md lines; commit
- ⬜ Verify: dry run of the hook on each case (docs, frontend, backend, hooks); the timed default suite after
- ⬜ Push: list `origin/main..HEAD`, push on Jason's go, check what GitHub received
- ⬜ Close: session doc, parking list (`--stale`, offer the scoping to the hub); then the deploy session's close (#204 close and comment, #220 comment)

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
