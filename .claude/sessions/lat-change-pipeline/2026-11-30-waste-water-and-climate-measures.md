---
session: 'Waste, Water and Climate: Measures'
status: closed
opened: 2026-11-30
closed: 2026-11-30
outcome: partial
family: 'Waste, Water and Climate (round)'
parent: lat-change-pipeline/2026-11-17-second-qq-round-meta.md

summary: >
  Every in-scope figure the round's ten step sessions published was checked against today's store: the same, or moved
  with a dated cause, plus one hand-written total one too high (Making laws' 1,531 live laws, 1,530). Every check ran twice
  at seed 1130: samples byte-identical, outputs identical but for explained moves. One measure fault fixed test first:
  the amending yardstick counted 55 applied changes as text changes. The step close fails only on the four inherited items.

decisions:
  - what: The pass rule, Fire and OH&S's unchanged (no agent pass; 3 items read by hand)
    why: Jason, plan approved 2026-11-30; no agent QA in any step (2026-11-13)
    result: rules 1-5 met; rule 6 recorded, failing only on inherited items
  - what: Fix the amending yardstick's population in-step, test first
    why: a measure fault in Measures' own code (one name, two meanings for "text changes"); the plan's Fix todo
    result: e3d53844; text changes 26,823 to 26,768, law only 2,009 to 1,954; agreement 94.1% unchanged
  - what: Keep the amending yield (84.8%) report only
    why: registered so; its 22 groups left are carried to a later version (Jason 2026-11-28)
    result: not re-run; register unchanged

metrics:
  audit: { steps: 10, same: 6, moved_explained: 4, hand_total_wrong: 1, gates_failing_now: 2, register_rows_added: 3 }
  replicability: { samples_identical: 11, printed_identical: 10, printed_explained: 3, pass_minutes: 27, seed: 1130 }
  round_today: { stored_changes: 138915, text_changes: 26768, law_and_derived: 14542, law_only: 1954, derived_only: 10272, undated: 1208, commenced_by_named: 16504 }
  switched_today: { fire_and_ohs_text_changes: 5053, ep_text_changes: 8124, maritime_text_changes: 3200, occupational_text_changes: 5120 }
  hand_check: { items_read: 3, wrong: 0, agent_tokens: 0 }
  regression: { golden: "27/27", mix_test: 13111, measures_tests: 78 }
  step_close: { sources: "FAIL 27 (19 + 8 by the calendar, parked)", extent_reader: "FAIL 9 (parked)", checked_rows: "FAIL 51 (traced)", stale_laws: "FAIL 565 (labels; change register 0)", other_gates: PASS }

lessons:
  - title: A figure's count can carry two meanings without either being wrong in its own test
    detail: The amending yardstick and the measures both said "text changes" but differed by 55 applied changes; each module's tests passed. Comparing totals across the printed figures of one run found it; do that first in every Measures audit.
    tag: data
  - title: A draws pass is not read-only for the record files
    detail: lat.amending_check --strata and lat.extent_check rewrite their yardstick records, so lat.measures afterwards prints the latest pass, not the step close's. The step's published yardstick figures stay in its session metrics.
    tag: tooling
  - title: The Sources gate can move between two passes of one afternoon
    detail: 8 copies fetched on 2026-10-30 at 17:02 crossed the 30-day freshness line between pass 1 and pass 2 (19 to 27 failures, nothing fetched). The parked calendar bug makes Sources' figure unreplicable across a boundary; compare Sources by its list, not its count.
    tag: tooling
  - title: Published totals written by hand drift from the task's
    detail: Making laws' 1,531 was one over its own verdicts (1,530). Copy totals from the task's printed lines into closing metrics, never sum by hand.
    tag: data

bugs:
  - pattern: "The amending yardstick counted law-text applied changes as text changes, law only (55 in the round: 26,823 text changes against the measures' 26,768)"
    category: yardstick-counts-applied
    module: measures/amending_yardstick.ex
    affected: 55 changes
    fix: "classify/1 counts Coverage.text?/1's population (e3d53844)"
    step: Measures
    status: fixed

artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/measures/amending_yardstick.ex
  - backend/test/sertantai_legal/scraper/change_vocabulary/measures/amending_yardstick_test.exs
  - backend/data/reports/measures/wwc-audit.md
  - backend/data/reports/measures/wwc-step-close-2026-11-30.txt
  - backend/data/reports/amending-reader/yardstick/waste-water-and-climate.json
  - .claude/skills/measures-check/SKILL.md
  - docs/lat-change-pipeline/WORKFLOW.md

depends_on:
  - 2026-11-30-waste-water-and-climate-label-fold.md

enables:
  - "Waste, Water and Climate: Store and build (step 11)"
---

# Session: Waste, Water and Climate: Measures (CLOSED)

## Problem

Step 10 of the LAT Change Pipeline for the Waste, Water and Climate round. Every figure the round's ten step sessions published must be believable: one name and one meaning, printed by tested code, replicable. Evidence's rebuilds and the Label fold's refold have moved the store since several closed. No Measures bugs are parked. Plan: `~/.claude/plans/gleaming-doodling-matsumoto.md`, approved by Jason on 2026-11-30.

## Todo

- ✅ 1. Measure: session and meta row; draws pass 1 at seed 1130 (the round); `lat.measures` baselines for the four switched families
- ✅ 2. Find: audit every figure of the ten round sessions' closing `metrics:` (`backend/data/reports/measures/wwc-audit.md`); failing gates parked with their steps
- ✅ 3. Find: register gaps — a register row over tested code, or "hand tally, report only"
- ✅ 4. Find: hand check — 3 seed-1130 hand-sample items read by me; `measures/` tests
- ✅ 5. Fix: one measure fault, test first — the amending yardstick counted 55 applied changes as text changes (e3d53844)
- ✅ 6. Check: draws pass 2 against pass 1; switched `lat.measures` against baselines; golden 27/27; `mix test`
- ✅ 7. Step close: `mix lat.step_close --family "Waste, Water and Climate" --step "Measures"`
- ✅ 8. Close: register, skill history, WORKFLOW §10, frontmatter, index, meta row, commits by path, pickup memory, step report

## Dependencies

- ✅ Waste, Water and Climate: Label fold closed partial (a19f125a, not pushed)
- ✅ Fire and OH&S: Measures (`draws.sh`, the hand sample, the register)

## Pass rule (DECIDED: plan approved, Jason 2026-11-30)

1. **Register complete:** every data figure in the round sessions' closing `metrics:` has a register entry, a task and a test, or is marked "hand tally, report only".
2. **Audit:** each figure is the same, moved by a named later commit or step close, or a finding. A gate failing today is parked with its step (known: Sources 19, Extent reader 9, checked rows 51, stale laws 565, all parked).
3. **Replicable:** two `draws.sh` passes at seed 1130 give byte-identical samples and identical filtered outputs.
4. **Hand check, no agent pass:** the hand sample replicates; the measure-fault classes stay tested; 3 items read by me.
5. **No regression:** `mix test`; golden 27/27; the switched families' `lat.measures` unchanged from this step's baseline.
6. **Step close recorded**, each failure with its owner.

## Parking list

## Draws pass 1 (before any code change)

Seed 1130, `draws.sh` (scratchpad `measures/wwc-p1/`), about 26 min, every check exit 0. Making laws 311 s, Sources 264 s, Feed 237 s, Markup 263 s, Commencement 163 s, the rest 11–94 s (the label fold 52 s from the fold cache). Gates: all PASS but Sources (19) and Extent reader (9), both parked (Amending-law reader session). Switched baselines (`switched-baseline.out`, `ep-baseline.out`): Fire and OH&S 5,053 text changes, Environmental Protection 8,124, Maritime Safety 3,200, Occupational 5,120. `lat.measures` takes the register's family name (EP's is `ENVIRONMENTAL PROTECTION`; "Environmental Protection" is no family).

**A run writes a record:** `lat.amending_check --strata` rewrites `data/reports/amending-reader/yardstick/<family>.json` (tracked) and `lat.extent_check` its extent yardstick (data/, untracked), so a draws pass is not scratchpad only. The amending record is committed at the close as today's.

## Audit (report `backend/data/reports/measures/wwc-audit.md`)

Every gate passes today except the two already parked. Moved figures dated from the saved step-close logs; see the report.

## Hand check (no agent pass)

Three seed-1130 items read by me, all classed right:
- #10 Water Industry Act 1991 s.162(4), substituted by the Water Industry Act 1999 s.10(4): `law_only` — the feed claims its law and amending provision but no operation.
- #44 Water Resources Act 1991 s.16(1), by 1994 c.19 Sch.11 para.4(4): `law_only`, the same (the markup's claim is the Schedule, no operation).
- #50 Regulation (EU) 1103/2010 Art.1(1A), substituted by SI 2019/620 reg.8(2)(za) "(as inserted)" by SI 2020/1540: `not_read` is right — the read pass's pointers for SI 2019/620 come from effects whose affecting law is 2019/620, and this one's is SI 2020/1540; the yield's known unmet class "amends an earlier amending law".

`measures/` tests: 78 pass (Maritime's measure-fault classes held).

## Fix: the amending yardstick's text changes (a measure fault)

The yardstick (`Measures.AmendingYardstick`) printed 26,823 text changes where every other figure has 26,768: it counted 55 changes whose operation is `applied` (law text only) as text changes, `law_only`. Applied is no text change (rule 9). `classify/1` now takes `Coverage.text?/1`'s population (chosen operation); test first (red, then green). Operation agreement where both state it is unchanged (94.1%); `law_only` 2,009 → 1,954 at the next record. Commit e3d53844.

## Register gaps

Three rows over code already tested: `commencement_yardstick` (`Measures.FeedYardstick`), `extent_yardstick` (`Measures.ExtentYardstick`), `amending_yardstick` (`Measures.AmendingYardstick`), all printed by `lat.measures --family`. Report only: the markup fixer's affecting-law agreement probe, the feed's reach classes, the Label fold's fold diff, Making laws' checked-law count, the amending yield (as registered). **Finding:** Making laws' published 1,531 live laws was one over its own verdicts and report (1,530), a hand-written total; the task prints the right count.

## Verify

- **Draws pass 2** against pass 1 (seed 1130, `wwc-p2/`, about 27 min): all 11 samples byte-identical (`cmp`, `making.csv` and the hand sample included); 10 of 13 printed outputs identical once log, compile, path and record-time lines are filtered. The three that differ are explained:
  - `amending.out` and `measures.out`: the yardstick fix (law only 2,009 → 1,954), as intended. A third run of the two on the fixed code (`wwc-p3/`) replicates pass 2 exactly.
  - `sources.out`: failures 19 → 27. The 8 new ones are copies fetched on 2026-10-30 at about 17:02 (SI 1989/1146 and others, for the Clean Air Act 1945 c.42) that crossed the 30-day freshness line between the passes. That is the parked Sources bug "the gate flips by the calendar". Nothing was fetched or changed. The list prints 20 of 27.
- **The switched families' `lat.measures`:** unchanged; only the block order differs. Their amending yardstick records keep the old population until their next `lat.amending_check --strata`.
- **Golden:** 27/27. **`mix test`:** 13,111 passed, 2 skipped, 0 failures.

## Step close (`backend/data/reports/measures/wwc-step-close-2026-11-30.txt`)

Feed, Markup, Commencement, Amending-law reader, Merge, Evidence and Label fold PASS. FAIL, all inherited and parked: Sources 27 (19, plus 8 crossing the 30-day freshness line today: the parked calendar bug), Extent reader 9, Checked rows 51 (traced at the Label fold), Stale laws 565 (the round's labels; change register 0).

## Docs

- The `measures-check` skill: three register rows (the yardsticks) and the history.
- WORKFLOW step 10: the Waste, Water and Climate note.
- RULES: no rule decided. DATA-ARCHITECTURE and GLOSSARY: no table, flow or term changed.
- The parking list is empty.

## Step report

**1. Verdict:** Measures' own pass rule PASSED; the step close FAILS only on the four inherited items.

| Pass rule | | Figure |
|---|---|---|
| Register complete | ✅ | 3 rows added (the yardsticks); 5 figures marked report only |
| Audit | ✅ | 6 steps the same, 4 moved with dated causes, 1 hand-written total wrong (1,531 for 1,530) |
| Replicable | ✅ | 11/11 samples identical; 10/13 outputs identical, 3 explained |
| Hand check | ✅ | 3/3 classed right; no agent |
| No regression | ✅ | golden 27/27; `mix test` 13,111, 0 failures; switched measures unchanged |
| Step close | ⚠️ | Sources 27, Extent reader 9, checked rows 51, stale laws 565: all inherited |

**2. Phases:** Measure (pass 1, baselines) · Find (audit, register, hand check) · Fix (the yardstick, test first) · Check (pass 2, golden, tests) · Close (step close, docs).

**3. Decisions:** the pass rule as last round's; the yardstick fixed in-step; the yield stays report only.

**4. Bugs by owner:** this step fixed 1 (the yardstick); left open 0; passed on 0; inherited 4.
