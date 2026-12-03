---
session: 'Round 4 readiness: runs in hours'
type: feature
status: closed
plan: .claude/plans/round-four-runs-in-hours.md
issues: [219, 191]
opened: '2026-12-02'
closed: '2026-12-03'
outcome: success
summary: >
  Each long label run profiled. One law's fold set every cold pass's floor (the Water Industry Act 1991, 22 min),
  because every row worked out every change's ancestors by regex. The fold's search was made to give the same
  answers with no repeated regex, and heavy laws now fold across the cores; the switch's runs read the disk cache,
  heaviest first, and the apply builds only laws not current. All 14 families' outputs are byte-identical; a cold
  Waste, Water and Climate gate went from 1,587 s to 356 s, and round 4's cold pass is projected at 6–8 min. Round 4's
  31 families are in Rounds.
decisions:
  - what: "B: the fold's search sped up with no rule touched, under an output proof (Jason 2026-12-03)"
    why: "most label passes in a round are cold (a rebuild invalidates the cache); the rows-by-changes scan on two laws was the floor"
    result: "Water Industry Act 1,340 s to 163 s; 42 of 42 outputs identical"
  - what: "Targets for round 4: a cold label pass at most 10 min, warm at most 3 min, the apply at most 15 min"
    why: "a round in hours; round 4 time boxes are 1–2 days a step"
    result: "projected 6–8, 1–2, and under 15 min; written in WORKFLOW"
  - what: "The stamps moved by this code change are left to round 4's rebuilds (Jason)"
    why: "the outputs are identical, and round 4's steps rebuild anyway"
    result: "lat.stale lists the built laws until then"
metrics:
  baseline_s: { gate_cold_wwc: 1587, gate_warm_wwc: 58, stored_14: 2280, dry_14: 2270, checked: 150, golden: 269 }
  after_s: { gate_cold_wwc: 356, gate_warm_wwc: 61, stored_14: 214, dry_14: 75, checked: 3, golden: 235 }
  one_law_fold_s: { water_industry_act_before: 1340, water_industry_act_after: 163, hswa_before: 17.7, hswa_after: 5.2 }
  peak_rss_gb: { heaviest_law: 1.77, any_run: 2.2 }
  round4_size: { live_laws: 6678, with_rows: 436, rows: 218025, changes: 126589 }
  verify: { files_identical: 42, files_differ: 0, golden: "27/27" }
  machine_time_min: { baseline: 109, verify: 15 }
  tests: { default_suite: 12776, failures: 0 }
lessons:
  - title: "Profile before choosing the fix: the cost was in a helper, not the obvious filter"
    detail: "The planned index on reaches? would have saved little: about 2,900 regex runs a row came from LatRef.ancestors/1, called on every change's target from Existence and Version. Guarding each regex and cutting levels by binary search halved the time; chunking rows across the cores did the rest."
    tag: tooling
  - title: "Call-tracing profilers run out of memory on a whole law's fold"
    detail: ":tprof hit 14 GB and :eprof 12 GB on the Health and Safety at Work Act (millions of calls). Profile a law of about 500 rows with :eprof, and time the larger ones with :timer.tc."
    tag: tooling
  - title: "One fold serves the switch's three runs"
    detail: "The FoldCache key holds the stored timeline, so --stored, the dry run and the apply after them share a fold; only a write or a rebuild moves the key."
    tag: tooling
  - title: "A speed-only change moves every code-hash stamp it touches"
    detail: "lat_ref.ex and store.ex sit in the build's version, so a behaviour-identical change stales every built law; prove the outputs equal and leave the rebuild to the next step that rebuilds."
    tag: tooling
bugs: []
artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/label.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/fold.ex
  - backend/lib/sertantai_legal/scraper/lat_ref.ex
  - backend/lib/sertantai_legal/scraper/pipeline_run/log.ex
  - backend/lib/mix/tasks/lat.label_switch.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/rounds.ex
  - backend/data/reports/runs-in-hours/
  - docs/lat-change-pipeline/WORKFLOW.md
depends_on:
  - 2026-12-01-round-four-sources-and-staleness.md
enables:
  - Round 4's Making laws step
---

# Session: Round 4 readiness: runs in hours (CLOSED)

## Problem

At the second round's rate, round 4 (31 families, about 6,600 live laws) would take about 10 h for the label apply and about 12 h for `--stored` (#219). The family fold is already shared through the disk cache, the width is set by the guard, and the build runs largest first (#191). The label switch's dry run, `--stored` and apply, the labels stage of `--build --stale`, and `lat.label_checked` still fold uncached, in the wrong order, or one at a time. Round 4 also needs its name and families in `ChangeVocabulary.Rounds`.

## Todo

Plan: `.claude/plans/round-four-runs-in-hours.md`, approved 2026-12-02 (round name "Round 4", Jason).

- ✅ Build: the session doc (active, this plan), and the round 4 meta's lines for #214, #215 and #216 confirmed in the index (Extent reader, Commencement reader, Label fold)
- ✅ Measure: baseline — each long run timed on Waste, Water and Climate cold and warm, byte outputs kept (dry run and `--stored` csvs and rows, label gate, golden); `:tprof` on the slowest fold; projection to 6,600 laws (read-only, about 1.5 h, Jason's go)
- ✅ Decide: a target per run, to Jason in this doc (question, aim, options, recommendation), then into WORKFLOW
- ✅ Build, test first: `LabelSource.timeline` through `FoldCache`; dry run and `--stored` weighted largest first; `label_run` weighted; `lat.label_checked` through `FamilyFold`
- ✅ Build, test first: the apply on `LawRunner` (guard width, weighted), refold without re-building where `StaleStages` says the stored changes are current; a timing line per run to `pipeline-runs.jsonl`
- ✅ Build, test first: "Round 4" in `ChangeVocabulary.Rounds` with its 31 families, and the test
- ✅ Verify: step 2's runs again — outputs byte-identical, wall times against baseline and target; the apply proven by its dry-run equivalence, no apply write
- ✅ Close: WORKFLOW lines, the meta's ticks, #219 and #191 closed, push (Jason's go)

## Pass rule (fixed)

1. Profile: each long run timed on Waste, Water and Climate (565 laws), cold and warm, by phase (dry run, `--stored`, the apply's per-law parts read-only, labels stage, `step_close`); `:tprof` on the slowest law's fold; figures recorded with the 6,600-law projection.
2. Targets: one per run for round 4's size, decided by Jason, written in WORKFLOW ("A round in hours").
3. Same output: dry-run and `--stored` per-law csvs and `--rows` files byte-identical before and after (all 14 switched families); `lat.label_check --gate` identical on Waste, Water and Climate; golden 27/27 (extended as before).
4. Faster: each changed run against its own baseline; the projection meets its target, or the gap is stated.
5. Rounds: round 4's name and 31 families by exact register name; a test proves each is a register family and none overlaps an earlier round.
6. Checks: targeted tests, then `mix test`; compile `--warnings-as-errors`, format, `credo-diff.sh`, `ash.codegen --check` clean; hooks pass; nothing staged.

**The stop:** an output differs; a fix needs the fold's logic; a target needs a design choice; still red after 1 day.

## Scope

In: `mix lat.label_switch`, `LabelSwitch`, `LabelSource.timeline/1`, `LabelRefresh.run/1` and `refold/1`, `lat.vocabulary --build --stale`'s `label_run`, `mix lat.label_checked`, `ChangeVocabulary.Rounds`, a run timing log, WORKFLOW, the round 4 meta. Out: the fold's logic, every reader, Merge and Evidence; ParserVersion; #214, #215, #216 (their steps: Extent reader, Commencement reader, Label fold; indexed); Flow and whole-store scans (#192); any label change. Cross-repo: none.

## Dependencies

- ✅ `2026-12-01-round-four-sources-and-staleness.md` (closed 2026-12-02)

## Parking list

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| 2026-12-02 | Explore | (default) | map of the label tools' folds, the build's order, the guard | about 62k | the dry run, `--stored`, the apply and `label_checked` fold uncached |

## Results

### Baseline (2026-12-02/03, todo 2)

Outputs and logs are in `backend/data/reports/runs-in-hours/baseline/` (`times.tsv`, per-family csv and rows files, gate logs, checked, golden). Every run exited 0. The fold cache was moved aside first (`data/cache/label-fold.before-baseline`).

| Run | Waste, Water and Climate (565 laws) | All 14 switched families |
|---|---|---|
| Label gate, cold | 1,587 s (Water & Wastewater 1,356) | — |
| Label gate, warm (cache) | 58 s (Water & Wastewater 32) | — |
| `--stored` (uncached) | 1,573 s | 2,280 s |
| Dry run (uncached) | 1,562 s | 2,270 s |
| `lat.label_checked` | 150 s (744 rows; "NOT PASSED" as before, 48 changed) | |
| Golden | 269 s, 27/27 | |
| Build (last session's) | 1,261 laws in 636 s, 4 wide | |

**One law is the floor.** In the cold gate, the Water Industry Act 1991 finished at 1,340 s, while every other Water & Wastewater law was done by 293 s. A law's fold costs about rows × changes:
- the Water Industry Act: 8,308 rows × 12,363 changes, about 22 min;
- the Health and Safety at Work Act: 879 × 2,217, 17.7 s.

On the Health and Safety at Work Act, 4.3 s of the 17.7 s is `LabelSource.rows/1` matching every row against every change (`Label.reaches?/2`). The fold does the same scan inside (`label.ex` :92, :102, :244; `Label.Undated`; `Label.Start`). `:tprof` over the whole fold ran out of memory at 14 GB, so the split was timed directly.

**Round 4's size today.**
- 6,678 live laws, of which 436 hold rows now: 218,025 rows and 126,589 changes; cost 279 M (rows × changes).
- The Town and Country Planning Act 1990 alone is 100 M (7,055 × 14,231), as heavy as the Water Industry Act.
- Next heaviest: UK_ukpga_1991_22 at 30 M, UK_ukpga_1997_8 at 29 M, UK_ukpga_1988_52 at 24 M.

**Projection for round 4, as built today** (about 13 s per M of cost, 4 wide):

| Run | Round 4 | Note |
|---|---|---|
| A cold label pass (gate, dry run, `--stored`) | about 25 min each with largest-first; up to about 40 min without | The Planning Act alone is about 22 min. |
| A warm pass (cache, nothing rebuilt) | about 1–2 min | 27× faster on Waste, Water and Climate. |
| The apply, sequential | about 75 min | Fold about 60 min, plus builds about 15 min. |
| The apply, 4 wide, largest first | about 25 min | Floored by the Planning Act. |
| `label_checked` and golden | about 7 min | Independent of the round's size. |

A step rebuilds after each fix batch, and a rebuild invalidates the cache (it is keyed on `changes_built`). So in the round most label passes are **cold**: the cache alone doesn't bring them to minutes. The floor is the one-law scan.

## Decision: targets for round 4's runs (todo 3)

**Question.** What time should each run meet at round 4's size? And may this session make the fold's search for the changes reaching a row use an index, without changing which changes reach it?

**The aim it bears on:** a round in hours once production-fit (AIMS; feedback "Round in hours"). Round 4 is the last round, with time boxes of 1–2 days a step. A cold pass of 25–40 min, several times a step, eats that box.

**Options.**
- **A. The plan as approved: cache, largest first, the apply wide.** Targets:
  - a cold label pass at most 30 min;
  - a warm pass at most 3 min;
  - the apply at most 30 min.

  The fold's modules are not touched. The Planning Act stays at about 22 min, the floor of every cold pass.
- **B. A plus an index for the reaching search.** Group the changes by target once. Then each row tests only the changes on its own id, on `*`, or on one of its ancestors, using the same `Label.reaches?/2` and keeping the changes' order. Which changes reach a row cannot change: `reaches?` is true only for those targets.
  - It touches `LabelSource`, `Label` and `Label.Undated`/`Label.Start`: the search only, no rule.
  - Proof: the 14 families' csv and rows files are byte-identical, the gate is identical, and golden is 27/27.
  - Targets: a cold label pass at most 10 min, a warm pass at most 3 min, the apply at most 15 min (to be confirmed by the first measure of the Planning Act after the change).
- **C. A, and park the index for after the round** (with ParserVersion).

**Recommendation: B.** Cold passes are the round's common case, and the scan is the floor: rows × changes on two laws. It is a search change under an output proof, with no rule and no label touched. Because this widens the approved scope (the fold's modules were out), it needs your go.

**Decided: B** (Jason, 2026-12-03). The scope widens to the fold's search; the rules are not touched. The targets go into WORKFLOW at the close, with the measured figures.

### The build (todos 4–6, commit fff25b98)

The profile found that the scan was not the `reaches?` filter alone. Every row also worked out the ancestors of every change's target by regex (`LatRef.ancestors/1`, from `Existence` and `Version`): about 2,900 regex runs a row. The changes, all with the same answers:

| Change | Where | Proof |
|---|---|---|
| A row's ancestors once per filter: `Label.reacher/1` | `Label` (:92, :102, `reaching/3`), `LabelSource` | `reacher/1` equals `reaches?/2` over the reach test's grid |
| `part_arabic/1` runs its regex only on "pt." refs | `Label` | `holds?/2` cases |
| `LatRef.ancestors/1`: each regex only where it can match; a level cut at its last parenthesis | `LatRef` | the old code kept verbatim in the test, equal over 10,368 ids |
| A heavy law's rows folded in chunks across the cores (from 500 rows) | `Fold.labels/5` | the same labels with 1 worker or 3 |
| The dry run and `--stored` through `FoldCache`, heaviest first | `lat.label_switch`, `LabelSource.timeline/2`, `LabelSwitch.timeline/3` | `timeline/3` test |
| The apply on `LawRunner`, heaviest first; a built and current law refolded without a second build; reads its dry run's cache | `lat.label_switch`, `LabelSwitch.apply_action/3`, `LabelRefresh.refold/2` | `apply_action/3` test |
| The labels stage weighted and logged | `lat.vocabulary` `label_run` | — |
| `lat.label_checked` through `FamilyFold`, weighted | `lat.label_checked`, `FamilyFold` `:weight` | the weight test |
| One JSON line a run to `data/reports/pipeline-runs.jsonl` | `PipelineRun.Log` (new) | log test |
| `Store.counts/0`, the shared weight (the build's own, moved) | `Store`, `lat.vocabulary` | counts test |
| "Round 4", 31 families | `Rounds` | each a register family (`Models`), none in an earlier round; all 31 also in the live register |

**One law's fold, before → after:**
- asp 2005/3: 3.0 s → 0.7 s;
- the Health and Safety at Work Act: 17.7 s → 5.2 s;
- the Water Industry Act 1991: 1,340 s → 163 s;
- the Town and Country Planning Act 1990: 364 s (no baseline; that run overlapped the full test suite).

**Checks:**
- targeted folders: 4,292 passed;
- `mix test`: 12,776 passed;
- compile `--warnings-as-errors` clean, format clean;
- `credo-diff.sh`: no issue added;
- the hooks passed.

**Finding: the stamps move.** `lat_ref.ex` and `store.ex` are in the build's version, and the fold files in `FoldVersion` (stamps hash the code). So after this commit `lat.stale` lists every built law's changes as stale and every switched law's labels too, although no output differs (todo 7 proves it). One `lat.vocabulary --build --stale` run, about 11 min plus the labels stage, clears the changes. The switched labels already wait on the parked ParserVersion re-parse. Round 4's families are not built yet, so the round is not affected.

### Verify (todo 7, 2026-12-03, Jason's go)

The same runs, after fff25b98: `backend/data/reports/runs-in-hours/after/` (`times.tsv` now holds each run's peak RSS). The cache was set aside first (`data/cache/label-fold.before-verify`), so the gate's first pass is cold.
- Every run exited 0.
- **Same output:** 42 of 42 csv and rows files are byte-identical (the dry run and `--stored`, all 14 switched families).
- Every gate, `--stored`, dry-run, checked-rows and golden log is identical to the baseline's, apart from timing lines.
- Golden is 27/27. Checked rows are as before (744 rows, the same "NOT PASSED" counts).

| Run | Baseline | After | Note |
|---|---|---|---|
| Label gate, cold (Waste, Water and Climate) | 1,587 s | 356 s | Water & Wastewater 1,356 → 264 s |
| Label gate, warm | 58 s | 61 s | |
| `--stored`, the 8 families not just folded (cold) | 709 s | 196 s | |
| `--stored`, all 14 | 2,280 s | 214 s | Waste, Water and Climate read the gate's cache |
| Dry run, all 14 | 2,270 s | 75 s | reads `--stored`'s cache: one fold serves both |
| `lat.label_checked` | 150 s | 3 s | warm |
| Golden | 269 s | 235 s | |
| Peak RSS, any run | — | 2.2 GB | |

**Projection for round 4** (279 M cost today; the Planning Act about 3–6 min alone):
- a cold label pass about 6–8 min;
- a warm pass, or a dry run after `--stored`, about 1–2 min;
- the apply: after its dry run each law's fold is a cache hit and the build is skipped where current, so it is mostly writes; well under 15 min. It was not run (no apply write in this session).

Every target in the decision (cold at most 10 min, warm at most 3, the apply at most 15) is met on this projection. The apply's figure will be confirmed by its first logged run (`pipeline-runs.jsonl`).

## Outcome

Pass rule:
1. Profile: PASS (baseline and the floor laws timed; `:tprof` replaced by `:eprof` on a smaller law and `:timer.tc`, after the profilers ran out of memory).
2. Targets: PASS (decided, in WORKFLOW).
3. Same output: PASS (42 of 42 files, logs, golden 27/27).
4. Faster: PASS (projection within every target).
5. Rounds: PASS (31 families).
6. Checks: PASS (12,776 tests, compile, format, credo-diff, hooks).

The doc that changed is WORKFLOW, which took the targets and the "Landed" line. No new rule went to RULES. The parking list is empty. Changelog: none (internal run times; no audience outside legal). Push and the closing of #219 and #191 on Jason's go (2026-12-03).

## Code review after close (2026-12-03, Jason's request)

`sertantai:code-reviewer` on fff25b98; report at `backend/data/code-reviews/round-four-runs-in-hours-code-fff25b98.md`.

| # | Finding | Triage |
|---|---|---|
| 1 | A raising row in a law of 500+ rows kills the run (linked chunk tasks) | **Taken.** Confirmed: `LawRunner.safely/2` catches raises and throws in its own process, not a linked task's exit signal. Fix: each chunk returns its raise, and the caller re-raises it, so the behaviour equals one worker. Test with `workers: 3`. |
| 2 | The log's `workers` is always null | **Taken.** Resolve the count with `Guard.workers/1` once; pass it to `LawRunner` and the log. |
| 3 | The apply's path is untested in the task | **Taken.** Move the plan and per-law call to `LabelSwitch.Apply` with its runners injected; test the refold, build-first and failed cases. |
| 4 | The inner fan-out is hidden from the guard | **Contested.** Measured: the heaviest law peaks at 1.77 GB RSS with its chunks, within the guard's 1.8 GB a law; the verify's highest peak was 2.2 GB under MemoryMax 14G. Kept as a note for round 4's first logged runs. |
| 5 | `Store.builds/0` queried twice; borrowed log helpers | **Taken** (the second query, by deriving `built` from `StaleStages.changes/0`). **Contested** (the shared helper module: two callers, one-line borrowings). |

Fixed on Jason's go (2026-12-03), commit 3c4b011e:
1. **Raising rows:** `Fold.map_rows/3` hands back each chunk's raise and raises it in the caller (test: a raising row with 1 and 3 workers).
2. **Workers in the log:** `LawRunner.workers_for/2` resolves the count once for the run and its log line; `:workers` is now required in the log.
3. **The apply:** moved to `LabelTools.SwitchApply`, its runners injected, with 3 tests.
5. **One builds query:** the built laws come from `StaleStages.changes/0`'s keys.

Checks:
- 12,781 tests passed; Credo adds nothing; the hooks passed.
- Environmental Protection and Noise `--stored` are byte-identical to the baseline, with `workers: 4` logged.

