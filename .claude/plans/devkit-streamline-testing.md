# Plan: Devkit: streamline testing (legal)

**Type:** feature. **Session:** resume the pending `.claude/sessions/devkit/2026-12-01-devkit-streamline-testing.md`. **Version:** none, because legal has no `.claude/versions/` and is `roadmap=none` in the hub's fleet.conf. This is a devkit change.

## Context

The push of the deploy-and-versions work is held: 6 commits, 78b664fe..6af8ba06. One of those pushes was refused because a single store-reading checked row hit the 60 s ExUnit timeout under load: `MakingLawsCheckedTest`, the Water Industry Act 1991, stuck in `AmendingLaw.Text.before/2`. The module passed 379/379 on its own, but it took 4m43s.

The pre-push hook (`.githooks/pre-push`) runs everything on every push, whatever changed: dialyzer, sobelow, deps.audit, unused deps, usage rules, the full `mix test` and `npm run test:run`. Store-reading tests (`@moduletag :clml_store`, 14 files) run in every local `mix test`, because `test_helper.exs` skips them only where the store is absent, as in CI.

Your direction (2026-12-01): review whether that test belongs in the normal harness, or run it only manually or exceptionally, and streamline testing so the push goes through.

**Aim:** a push runs only the checks its changes need, and the default `mix test` never reads the CLML corpus, so the held commits push green.

## Recommended decisions (approval of this plan decides them)

1. **Store-reading tests leave the default run.**
   - `test_helper.exs` always excludes `:clml_store`. Today it does so only when `data/cache/clml` is missing.
   - A new alias `mix test.store` runs them (`test --only clml_store`).
   - Step sessions name them in their targeted tests, as they already name checked rows.
   - CI is unchanged, since it already skips them.
   - Why: they check the corpus reading for a step, not the code a push changes. That is "manually or exceptionally".
2. **Pre-push is scoped by what the pushed range touches.** The changed files are read from git's ref lines on stdin, which the hook already saves.
   - **Docs only** (`*.md`, `docs/**`, `.claude/**`): effect keys and the light checks only.
   - **`frontend/**`:** adds the frontend tests.
   - **`backend/**`:** adds dialyzer, sobelow, deps.audit, unused deps, usage rules and `mix test`.
   - **`.tool-versions`, `.githooks/**` or `.github/**`:** runs everything.
   - The effect-key and light checks always run on every pushed commit, as now.
3. **The Water Industry Act slowness** is found and timed (todo 3).
   - `before/2` runs `Enum.take(at)` over `doc.ids` for every top provision, which is quadratic on a long Act.
   - The fix belongs to the Amending-law reader's code. This is a devkit session, not a step session, so it is raised with `bug-raise` and parked to that step, with the measured time, and not fixed here. It no longer blocks a push once decision 1 is made.
4. **Out:** `mix test --stale`, which goes to the parking list as a later option, and offering the scoping to the hub's other repos, which is a note in the Outcome.

## Scope

- **In:**
  - `backend/test/test_helper.exs`;
  - `backend/mix.exs`, for the `test.store` alias;
  - `.githooks/pre-push`;
  - `.githooks/README.md` and CLAUDE.md "Git Commit Rules", for the push lines;
  - the session doc.
- **Out:**
  - any lib code, including `amending_law/text.ex`, which is parked;
  - CI workflows;
  - the hub's light checks;
  - frozen checked rows (none edited, only where they run);
  - the frontend session's work.
- **Cross-repo:** none. Compliance, fractalaw and the hub are untouched. Pre-push is legal's own.
- **The deploy-and-versions session stays active alongside this one.** Its close (todo 8: the #204 close and the #220 comment) waits on this push. Its todo 1, the hub `fleet.conf` line, is ticked as done in hub c854d05.

## Pass rule (fixed)

1. `mix test` (default) runs no `:clml_store` test. The excluded count is shown, and the suite passes.
2. `mix test.store` runs the 14 store modules and passes, including 379/379 checked making-laws rows.
3. A dry run of the pre-push hook against synthetic ref lines picks the right checks:
   - docs-only: light checks only;
   - frontend-only: frontend tests;
   - backend: backend checks;
   - `.githooks/` change: everything.
4. The default suite's time before and after is recorded. "Before" is the measure run in todo 2.
5. The commit hooks pass and nothing is staged; no `--no-verify`.
6. The held commits push with the new hook passing (on your go).

**The stop:** come back to you if:
- excluding the store tests makes another test fail;
- the hook's range detection can't be made reliable for a new branch with no remote sha. In that case it falls back to everything.

## Todos (feature phases)

1. **Build:** resume the session doc (active, with this plan). Tick the deploy session's todo 1 (hub c854d05).
2. **Measure:** one timed default `mix test --slowest 20` under systemd-run (about 10–15 min, read-only), giving the store tests' share and the top slow tests.
3. **Find:** time `MakingLaws.classify` on the Water Industry Act alone, and confirm `before/2`'s quadratic take. Raise it with `bug-raise` to the Amending-law reader.
4. **Build, test first:** take `:clml_store` out of the default run and add the `mix test.store` alias. Run `mix test.store`, then commit.
5. **Build:** scope the pre-push hook by the changed paths, with the full run as fallback. Update the README and CLAUDE.md lines, then commit.
6. **Verify:** a dry run of the hook on each case (docs, frontend, backend, hooks). Record the timed default suite after the change.
7. **Push:** list `origin/main..HEAD`, push on your go, and check what GitHub received.
8. **Close:** the session doc and the parking list (`--stale`, offering the scoping to the hub). Then the deploy session's close: #204 closed with a comment, and a comment on #220, as already approved.

## Agents

None planned. `sertantai:summariser` may read the long test output.

## Runs that write (your go)

- The push to GitHub (todo 7).
- The #204 close and the #220 comment (approved earlier with "yes to all 3", done after the push).
- No DB write, no fetch.
- The measure run (todo 2) is read-only and is approved with this plan.

## Time box

Half a day.

## Verification

- `cd backend && mix test` passes, with `:clml_store` excluded.
- `mix test.store` passes.
- `printf 'refs/heads/main <sha> refs/heads/main <base>\n' | .githooks/pre-push` on commits of each kind, made in a scratch branch with a dry-run flag (`PREPUSH_DRY_RUN=1` prints the chosen checks and exits). Done in a scratch worktree, never on main.
- The real push.
