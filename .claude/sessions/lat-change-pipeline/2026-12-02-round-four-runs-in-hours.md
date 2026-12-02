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
- ⬜ Measure: baseline — each long run timed on Waste, Water and Climate cold and warm, byte outputs kept (dry run and `--stored` csvs and rows, label gate, golden); `:tprof` on the slowest fold; projection to 6,600 laws (read-only, about 1.5 h, Jason's go)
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
