---
session: "Waste, Water and Climate: Labels side by side"
status: closed
opened: 2026-12-01
closed: 2026-12-01
outcome: partial

summary: >
  Step 12 for the Waste, Water and Climate round. The round's baseline is 565 laws, 108,897 rows and 211,896 periods, with 0 breaks. Of those rows, 42,995 agree, 40,991 differ today, 12,808 differ only in history and 12,103 have no stored timeline. Two runs were identical. Golden is 27/27 from inputs, and the switched families are unmoved (--strict --switched exit 0). The step close fails only on the four failures already parked: Sources 27, Extent reader 9, checked rows 51, and stale labels 565 (Switch-over).

decisions:
  - what: "No held refold in this step"
    why: "Store and build had already refolded the 527 switched laws on Jason's go, with --stored 0 rows differing; nothing has been built since"
    result: "--strict --switched exit 0, switched families 0 of 527 stale"

metrics:
  round_side_by_side: { laws: 565, rows: 108897, periods: 211896, breaks: 0, agree: 42995, differ_today: 40991, history_only: 12808, no_today: 12103, status_differs: 5935, undated_start: 7435, undated_change: 7087 }
  runs_seconds: { strata: 14, strata_2: 14, golden_inputs: 288, stale_switched: 26, step_close_minutes: 20 }
  golden: "27/27 from inputs"
  step_close: "7 gates PASS; Sources 27, Extent reader 9, Checked rows 51, Stale laws 565 FAIL (parked)"

lessons:
  - title: "A warm fold cache makes Labels side by side a seconds-long step"
    detail: "Store and build's step close folded all 565 laws, so --strata on 108,897 rows ran in 14 s. Run this step straight after the previous step's close, before any rebuild or code change invalidates the cache."
    tag: tooling

bugs: []

artifacts:
  - backend/data/reports/labels-side-by-side/wwc-strata.txt (gitignored, with -2, golden, stale and step close)
  - docs/lat-change-pipeline/WORKFLOW.md

depends_on:
  - 2026-11-30-waste-water-and-climate-store-and-build.md

enables:
  - "Waste, Water and Climate: Switch-over (the baseline to explain by cause)"
---

# Session: Waste, Water and Climate: Labels side by side (CLOSED)

## Problem

Step 12 of the LAT Change Pipeline for the Waste, Water and Climate round (six families, 565 built laws). The round's new labels are built beside today's old-path timeline, with nothing written, and every difference is counted. That count is the baseline for Switch-over.

Unlike Fire and OH&S, there is no held refold of the switched families here. Store and build already refolded them on Jason's go (`--stored` 0 rows differing). So this step only checks that they have not moved.

The plan is in `~/.claude/plans/gleaming-doodling-matsumoto.md`. Jason approved it on 2026-12-01. No bugs are parked on this step.

## Todo

- ✅ Measure: open the session and the meta row
- ✅ Check: the round's `--strata` twice, diffed; `wwc-strata.txt`; pass rule 1; profile against the earlier families
- ✅ Check: golden from inputs
- ✅ Check: `lat.stale --strict --switched`
- ✅ Step close: `mix lat.step_close --family "Waste, Water and Climate" --step "Labels side by side"` (Jason's go)
- ✅ Close: WORKFLOW §12 note, retirement list if gaps move, frontmatter, index, meta row, commits by path, pickup memory, step report

## Pass rule (fixed)

1. **The round's strata:**
   - 0 periods break the table's rules;
   - the four side-by-side totals add up to the rows folded (565 laws, none unfolded);
   - the gaps are printed by shape;
   - a second run is identical once log lines are filtered out.
2. **Golden:** 27/27 from inputs.
3. **The switched families are unmoved:** `lat.stale --strict --switched` exits 0.
4. **Step close:** every failure is already parked with its owner. Four are known: Sources 27, Extent reader 9, checked rows 51, and stale labels 565, which are left to Switch-over.

## Dependencies

- ✅ Waste, Water and Climate: Store and build (closed partial 2026-11-30, pushed dd718759)

## The round's strata (`backend/data/reports/labels-side-by-side/wwc-strata.txt`, `-2.txt`)

- **Runs:** 14 s each, with the fold cache warm from Store and build's step close. With log lines filtered out, the two outputs are identical.
- **Folded:** 565 laws and 108,897 rows, none unfolded.
- **Timeline rows:** 211,896 periods, 0 breaking the table's rules.
- **Side by side:** 108,897 = 42,995 agree + 40,991 differ today + 12,808 differ only in history + 12,103 no stored timeline. The totals add up.
- **Gaps by shape:** undated start 7,435 and undated change 7,087.
- **Pass rule 1 met.**

| Family | Rows | Agree | Differ today | History only | No stored timeline |
|---|---|---|---|---|---|
| Waste, Water and Climate (round) | 108,897 | 39% | 38% | 12% | 11% |
| Fire and OH&S (round, 2026-11-17) | 27,206 | 39% | 26% | 30% | 5% |
| Environmental Protection (2026-11-12) | 35,766 | 37% | 50% | 7% | 6% |
| Maritime Safety (2026-11-06) | 24,434 | 77% | 10% | 4% | 9% |

**Where the round differs, for Switch-over to explain by cause:**
- **Territory alone (9,274 rows) and in force from alone (9,001)** are the largest of the differences today. Territory is EP's pattern: devolved laws and partial extents.
- **Status differs in 5,935 rows.** The largest are status with in force from, changed by and territory (1,898), and status with in force from and changed by (1,793).
- **No stored timeline (12,103, 11%)** is the highest share so far. These are rows the old path never labelled; they are not differences of value.
- **Shapes:** the prospective rule acts on 78,241 rows, but only 220 rows are prospective today. Most are rows that a later commencement reached before it came into force.
- **Gaps** are about 7% of rows each, against Fire and OH&S's 9% and 1%. Undated changes are proportionally far more frequent here.

**Current statuses:** 99,462 in force; 3,320 repealed; 2,951 repealed and saved; 2,944 partly in force; 220 prospective.

## Golden and the switched families

- **Golden from inputs:** 27/27 (`wwc-golden-inputs.txt`, 4 min 48 s, 1 worker). Pass rule 2 met.
- **`lat.stale --strict --switched`:** exit 0, with 0 of 527 switched families' labels stale and 0 of 1,261 built laws stale (`wwc-stale-strict-switched.txt`, 26 s). 1,117 laws have stale labels on `labels_version` (the old path's labels: the round's 565 and other unswitched families), which is Switch-over's work. Pass rule 3 met.

## Step close (`wwc-step-close-2026-12-01.txt`, about 20 min)

- **PASS:** Feed reader, Markup reader, Commencement reader, Amending-law reader, Merge, Evidence, Label fold.
- **FAIL, all already parked:** Sources 27 (Sources), Extent reader 9 (Extent reader), checked rows 51 (traced with `--list` to the steps whose changes moved them), stale labels 565 (old-path labels, Switch-over).
- **Pass rule 4 met.**

## Docs changed

- WORKFLOW §12 has the round's note.
- RULES, DATA-ARCHITECTURE and GLOSSARY are unchanged: no rule was decided and no table or term is new.
- The retirement list is unchanged: this step found no new gap in the new path.

## Step report

| Pass rule | Result |
|---|---|
| **Verdict** | **PASSED on its own rule; the close fails only on the four parked failures** |
| Strata: 0 breaks, totals add up, two runs identical | ✅ 211,896 periods, 0 breaks; 108,897 = 42,995 + 40,991 + 12,808 + 12,103; identical |
| Golden from inputs | ✅ 27/27 |
| Switched families unmoved | ✅ `--strict --switched` exit 0, 0 of 527 |
| Step close, every failure parked | ⚠️ Sources 27, Extent reader 9, checked rows 51, stale labels 565, all parked |

| Phase | What happened |
|---|---|
| Measure | Session and meta row opened; nothing parked for this step |
| Find / Fix / Settle | Nothing to fix; no code changed |
| Rebuild then fetch | None needed; the switched refold was done at Store and build |
| Check and close | Strata twice (14 s each), golden 27/27, stale check, step close (about 20 min) |

| Decision | Chosen | What it means |
|---|---|---|
| Hold a refold of the switched families? | No: Store and build already did it | Their labels stay as written; 0 are stale |

| Bugs by owner | |
|---|---|
| This step fixed | none |
| This step left open | none |
| Passed to other steps | none |
| Inherited | Sources 27, Extent reader 9, checked rows 51, stale labels 565 |
