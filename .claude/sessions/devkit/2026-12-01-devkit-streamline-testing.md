---
session: 'Devkit: streamline testing'
type: feature
status: pending
opened: '2026-12-01'
---

# Session: Devkit: streamline testing (PENDING)

## Problem

Every push runs everything: dialyzer, sobelow, the deps audit, usage rules, the full `mix test` (13,139 tests) and the frontend suite, whatever the push touched. On 2026-12-01 a backend-upgrade push was refused by one timeout: `MakingLawsCheckedTest` "UK_ukpga_1991_56 is making (enrichment)" (the Water Industry Act 1991) passed 60 s inside `AmendingLaw.Text.before/2` (`Enum.take`), after passing in the afternoon's full run. That module holds 379 hand-checked making-laws rows, each reading the law from the local CLML store (`@moduletag :clml_store`, async); the tag is skipped only where the store is absent (CI), so every local push reads the corpus. Jason (2026-12-01): review how sensible that test is in the normal harness, or run it only manually or exceptionally; streamline testing on the project.

## Todo

- ⬜ Measure: `mix test --slowest 30` and the time per area (store-reading `:clml_store` tests vs the rest); the time of each pre-push check
- ⬜ Find: why the Water Industry Act 1991 row takes ~60 s (`AmendingLaw.Text.before/2`'s `Enum.take`; quadratic on a long Act?) — a fix there belongs to the Making laws / Amending-law reader step's code, raised with `bug-raise` if so
- ⬜ Decide (Jason): store-reading checked rows out of the default run — excluded by default, run by `mix lat.step_close` (which already re-runs checked rows), by a step's own gates, or `mix test --only clml_store` on demand; or kept with a per-module time budget
- ⬜ Build: the pre-push hook scoped by what the push touched — docs-only skips the long checks; `frontend/**` only runs the frontend; `backend/**` only runs the backend; `.tool-versions`, `.githooks/`, CI files, `mix.lock` or `package-lock.json` run all
- ⬜ Consider: `mix test --stale` for backend-only lib changes, with the full suite whenever `mix.lock`, `config/`, `test/support/`, `priv/repo/migrations/` or `.tool-versions` changed
- ⬜ Verify: a docs-only push, a frontend-only push and a backend push each run what they should; the timed suite before and after
- ⬜ Close: offer the scoping to the hub as a devkit pattern (pre-push is legal's own; the light checks are the hub's master)

## Dependencies

- ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md` (the upgrade push that showed it)
