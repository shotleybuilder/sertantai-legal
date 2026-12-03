# Code review: fff25b98 (Round 4 readiness: runs in hours)

Reviewer: `sertantai:code-reviewer` (fresh context), against `.claude/review-standards/code.md`, 2026-12-03, at Jason's request. Target: `git show fff25b98` only.

1. **Major, correctness.** `Fold.fold_rows/3` (`fold.ex:71-87`) uses a bare `Task.async_stream`, whose tasks are linked to the caller. A row that raises in a law of 500 rows or more sends an exit signal that kills the caller. No guard can catch that signal, so these are bypassed:
   - `LawRunner.safely/2`'s per-law `{:error, …}`;
   - `LabelRefresh`'s rescue and its `labels_failed` event;
   - `FamilyFold`'s report.

   The apply would stop part-way. Fix: catch inside each chunk and re-raise in the caller, or use `async_stream_nolink`. Test it with a raising fold at `workers: 3`.
2. **Major, tests.** The `workers` field in `PipelineRun.Log` is never filled: none of the four callers passes it, so every line logs null. Fix: resolve the count with `Guard.workers/1` in the caller, pass it to both `LawRunner` and the log, and make the field `fetch!`.
3. **Major, tests.** The apply's new path in the mix task has no test: the built and stale sets, the refold-or-run choice, the `rows:` cache, the reading of failures. Fix: move the plan and the per-law call into a module that takes its runners as arguments, and test the refold, build-first and failed cases.
4. **Nit, speed.** The inner fan-out (`default_workers/1`) is hidden from the guard. Each chunk copies the law's changes and facts. Fix: pass `workers:` down, or let the guard set the inner count.
5. **Nit.** `Store.builds/0` is queried twice per apply. The log's helpers are borrowed from `CatalogueRun.Log`; move them to a shared module.
