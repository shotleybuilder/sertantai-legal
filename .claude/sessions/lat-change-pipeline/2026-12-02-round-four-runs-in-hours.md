---
session: 'Round 4 readiness: runs in hours'
type: feature
status: active
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md
issues: [219, 191]
opened: '2026-12-02'
---

# Session: Round 4 readiness: runs in hours (ACTIVE)

## Problem

At the second round's rate, round 4 (31 families, about 6,600 live laws) would take about 10 h for the label apply and about 12 h for `--stored` (#219). The family fold is already shared through the disk cache, the width is set by the guard, and the build runs largest first (#191). The label switch's dry run, `--stored` and apply, the labels stage of `--build --stale`, and `lat.label_checked` still fold uncached, in the wrong order, or one at a time. Round 4 also needs its name and families in `ChangeVocabulary.Rounds`.

## Todo

Plan: `~/.claude/plans/gleaming-doodling-matsumoto.md`, approved 2026-12-02 (round name "Round 4", Jason).

- ✅ Build: the session doc (active, this plan), and the round 4 meta's lines for #214, #215 and #216 confirmed in the index (Extent reader, Commencement reader, Label fold)
- ✅ Measure: baseline — each long run timed on Waste, Water and Climate cold and warm, byte outputs kept (dry run and `--stored` csvs and rows, label gate, golden); `:tprof` on the slowest fold; projection to 6,600 laws (read-only, about 1.5 h, Jason's go)
- ⬜ Decide: a target per run, to Jason in this doc (question, aim, options, recommendation), then into WORKFLOW
- ⬜ Build, test first: `LabelSource.timeline` through `FoldCache`; dry run and `--stored` weighted largest first; `label_run` weighted; `lat.label_checked` through `FamilyFold`
- ⬜ Build, test first: the apply on `LawRunner` (guard width, weighted), refold without re-building where `StaleStages` says the stored changes are current; a timing line per run to `pipeline-runs.jsonl`
- ⬜ Build, test first: "Round 4" in `ChangeVocabulary.Rounds` with its 31 families, and the test
- ⬜ Verify: step 2's runs again — outputs byte-identical, wall times against baseline and target; the apply proven by its dry-run equivalence, no apply write
- ⬜ Close: WORKFLOW lines, the meta's ticks, #219 and #191 closed, push (Jason's go)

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
