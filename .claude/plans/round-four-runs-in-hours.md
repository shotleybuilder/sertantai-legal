# Plan: Round 4 readiness: runs in hours

**Type:** feature. **Title:** "Round 4 readiness: runs in hours". **File:** `.claude/sessions/lat-change-pipeline/2026-12-02-round-four-runs-in-hours.md`. **Version:** none, because legal is `roadmap=none`; this is the round 4 meta's "Before the round" groundwork. **Issues:** #219, #191.

## Context

The round 4 meta has four items left before Making laws is planned.
- **#219 / #191:** each long run profiled and given a target. At the second round's rate, round 4 (31 families, about 6,600 live laws) takes about 10 h for the apply and about 12 h for `--stored`.
- **The round's name and families** in `ChangeVocabulary.Rounds`, with a test.
- **#214** (rows with no territory) is the Extent reader step's; **#215 / #216** are in their steps' parked lists. These need no work now. This session only confirms they are in the index under those steps, and ticks the meta's lines.

What is already done (the map, 2026-12-02):
- the family fold is shared through the disk cache: `FamilyFold.rows/2` and `FoldCache.rows/2` (`label_tools/`);
- parallel width is set by `Guard.workers/1` (`law_runner/guard.ex`);
- the build runs the largest laws first (`lat.vocabulary` `weight:` by change count).

So #191's main proposals are in place for shadow, rules and the label check. The runs #219 measured are the ones still outside them:
- **`lat.label_switch` dry run and `--stored`:** run `LabelSwitch.timeline/2`, then `LabelSource.timeline/1`, then `rows/1`, uncached, at guard width with no weight. This is 63 min over nine families.
- **`--apply`:** a sequential `for` over `LabelRefresh.run/1`. For a switched law, that is `Build.law` (a second build of a law just built) and then a refold. This is 54 min.
- **`lat.vocabulary --build --stale` labels stage:** the refold at guard width with no weight. This is 23 min for 527 laws.
- **`lat.step_close`:** about 20 min. `lat.label_checked` folds its fixture's laws uncached in a sequential `for`.

## Aim

Every long run the round repeats scales to about 6,600 laws in hours, not days. Each run is profiled, has a written target, and is proven to give the same output.

## Scope

**In:**
- `mix lat.label_switch` (dry run, `--stored`, `--apply`), `LabelSwitch`;
- `LabelSource.timeline/1` (through `FoldCache`);
- `LabelRefresh.run/1` and `refold/1` (no second build where the stored changes are current);
- `lat.vocabulary --build --stale`'s `label_run` (weight);
- `mix lat.label_checked` (through `FamilyFold`);
- `ChangeVocabulary.Rounds` (the round 4 entry) and its test;
- a timing line per run (`CatalogueRun.Log`-style, to `data/reports/pipeline-runs.jsonl`);
- WORKFLOW (the targets), the round 4 meta's ticks.

**Out:**
- the fold's own logic (`Label.fold/3`, `Fold.labels/5`), every reader, Merge and Evidence;
- ParserVersion (parked for after the round);
- #214, #215, #216 (their steps);
- Flow and the whole-store scans (#192);
- any label change.

**Cross-repo:** none.

## Pass rule (fixed)

1. **Profile.** Each long run is timed on Waste, Water and Climate (565 laws), cold and warm cache, by phase: the dry run, `--stored`, the apply's per-law parts (timed read-only), the labels stage and `step_close`. `:tprof` runs on the slowest law's fold. The figures are recorded with the 6,600-law projection.
2. **Targets.** One target per run for round 4's size, written in WORKFLOW ("A round in hours"). Each proposed target goes to Jason as a decision first.
3. **Same output.** After the changes:
   - the dry-run and `--stored` per-law csvs and `--rows` files are byte-identical to before (all 14 switched families);
   - `lat.label_check --gate` output is identical on Waste, Water and Climate;
   - golden is 27/27 (and the extended golden as before).
4. **Faster.** Each changed run's wall time is measured against its own baseline, and the projection meets its target or the gap is stated.
5. **Rounds.** Round 4's name and its 31 families are listed by exact register name. A test proves every name is a register family and that none overlaps an earlier round.
6. **Checks.** Targeted tests, then `mix test` (default); compile `--warnings-as-errors`, format, `credo-diff.sh`, and `ash.codegen --check` clean; hooks pass; nothing staged.

**The stop:**
- an output differs (go back to Jason before anything writes);
- a fix needs the fold's logic changed;
- a target can't be met without a design choice (Jason decides);
- still red after 1 day.

## Todos (feature)

1. **Build:** the session doc (active, this plan), and the round 4 meta's lines for #214, #215 and #216 confirmed in the index.
2. **Measure:** a baseline. Time each long run on Waste, Water and Climate, cold and warm, and keep the byte outputs for comparison (dry run and `--stored` csvs and rows, the label gate, golden). `:tprof` on the slowest fold. Project to 6,600 laws. (The read-only runs total about 1.5 h of machine time, on your go.)
3. **Decide:** a target per run, put to you in the session doc (question, aim, options, recommendation), then written in WORKFLOW.
4. **Build, test first:**
   - `LabelSource.timeline` through `FoldCache`;
   - the dry run and `--stored` weighted, largest first;
   - `label_run` weighted;
   - `lat.label_checked` through `FamilyFold`.
5. **Build, test first:** the apply. Use `LawRunner` (guard width, weighted). Where `StaleStages` says the stored changes are current, refold without re-building. A timing line goes to `pipeline-runs.jsonl` for each run.
6. **Build, test first:** "Round 4" (your name, 2026-12-02) in `ChangeVocabulary.Rounds` with its 31 families, and the test.
7. **Verify:** re-run step 2's runs. Outputs byte-identical, wall times against baseline and target. The apply is proven by its dry-run equivalence; no apply write.
8. **Close:** WORKFLOW lines, the meta's ticks, #219 and #191 closed, the push (your go).

## Agents

`sertantai:summariser` (Haiku) for long run output, if needed. No others.

## Runs that write (each needs your go)

- the measurement and verify runs: read-only, but long (about 1.5 h each round of runs), so on your go;
- no DB write is planned. The disk fold cache (`data/cache/label-fold/`) is written by the cached runs;
- closing #219 and #191, and the push.

## Time box

1 day of session time. Machine time is about 3 h (two rounds of runs), recorded apart.
