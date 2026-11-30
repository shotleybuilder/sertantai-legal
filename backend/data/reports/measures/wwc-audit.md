# Waste, Water and Climate: Measures — audit (2026-11-30)

Every data figure in the round's ten step sessions' closing `metrics:`, against today's store. Today's values come from draws pass 1 (seed 1130, before any code change; HEAD a19f125a). A moved figure is dated from the saved step-close logs (`data/reports/*/wwc-step-close*.txt`).

Out of scope (the WORKFLOW's audit rule): event figures, meaning fetches, parses, rebuild seconds, writes, fixer calls, tokens and test counts.

## By step

| Step | Figure (published) | Today | Verdict |
|---|---|---|---|
| Making laws | live UK 1,531; making 544, not making 751, no verdict 235 | 1,516; 534, 751, 231 | **Moved, and one finding.** 14 laws revoked at Sources' rescrape (2026-11-18): NISR 1996/217, SI 2008/2164 and others, 13 of them making. 5 verdicts moved by later fetches of their text: asp 2013/5 and SI 2005/968 (2026-11-18), NISR 2007/194 (2026-11-22, Commencement reader), NISR 2018/200 and SI 2006/1054 (2026-11-27, amending Schedules). **Finding:** the published 1,531 is one more than the step's own verdicts (544 + 751 + 235 = 1,530) and its report (`making-laws/waste-water-and-climate.csv`, 1,530 laws). It was a hand-written total. The task prints the right count. |
| Sources | needs after build 4,523; failures 0; register differences 0 | 4,549; 19; 0 | **Moved.** Needs were 4,660 at the Commencement reader's close (2026-11-23) and 4,549 from the Merge close (2026-11-29) on. Failures were 113 at the Commencement reader's close (Extent sweeps) and 19 from the Amending-law reader's close. The 19 are parked with Sources ("amending laws first read … lack Schedules, feeds or introductions"). |
| Feed reader | effects 31,135 in 565 laws; placed 20,264; faults 0 | the same | Same |
| Markup reader | 11,640 changes in 267 laws; note placements 7,132; faults 0; keys 8,211 / 3,072 / 357 | the same | Same |
| Commencement reader | rows 109,705; our faults 0; leftovers not named 0; feed errors 690 | the same | Same |
| Extent reader | our faults 0; not named 0; known 302 | 0; 9; 301 | **Moved.** The 9 come from amending laws first read in the Amending-law reader. They are parked with the Extent reader (that session). |
| Extent reader | bound by law text 68.4% | 68.6% (18,354 / 26,768) | **Moved**, by the Amending-law reader's writes and Merge's and Evidence's rebuilds |
| Extent reader | yardstick: agree 13,257, law wider 2,591, law narrower 136, disjoint 2, feed only 1,437, law only 2,086, neither 6,984 | 13,266, 2,578, 138, 2, 1,413, 2,310, 7,061 | **Moved**, the same |
| Amending-law reader | round gate 808 groups, all named | 813, all named | **Moved.** 777 at the Merge close, 813 from the Evidence close (2026-11-29) |
| Amending-law reader | operation agreement 93.4% (round) | 94.1% | **Moved** between the check of 2026-11-28 and today, by Merge's and Evidence's rebuilds. The fix below doesn't move it. |
| Amending-law reader | checked rows changed 56 | 51 | **Moved** at Evidence (stated in its metrics). Traced at the Label fold's close: 48 Commencement reader, 3 Switch-over. |
| Merge | J 17,127, U 154, C 92; join rate 86.9% law text, 92.2% markup; five gates PASS | the same | Same |
| Evidence | V 1,318, D 304, A 21,965; gates PASS | the same | Same |
| Label fold | five gates PASS; 211,896 periods, 0 breaking; undated start 7,435, undated change 7,087; checked rows 51 changed | the same | Same |
| all | golden 27/27 | checked at the step's Check | — |

## Register

Every figure above has a register row, except these:

| Figure | Where | Status |
|---|---|---|
| The Commencement reader's yardstick against the feed (agree, differ, feed error, …, difference groups) | `lat.measures` (`Measures.FeedYardstick`, `feed_yardstick_test`) | **New row** |
| The Extent reader's yardstick against the feed (agree, law wider, law narrower, …, no bound where the feed speaks) | `lat.measures` (`Measures.ExtentYardstick`, `extent_yardstick_test`) | **New row** |
| The Amending-law reader's yardstick against legislation.gov.uk (operation and level classes, agreement where both state it, the gate's D and L) | `lat.measures` (`Measures.AmendingYardstick`, `amending_yardstick_test`) | **New row** |
| Markup: agreement with the feed's affecting law over all notes (55,744 of 56,117) | the fixer's probe | Hand tally, report only |
| Feed: reach classes in the store (`reach_store`) | a probe | Report only |
| Label fold: the fold diff by fix (202 rows) | `fold_diff.exs`, scratch | Report only |
| Making laws: checked laws 216 | the cases in `making_laws_checked_test` | Report only (a test's size) |
| The amending yield, 84.8% (`feed_text_changes_met`) | `yield/feed_yield.py` | Report only, as registered; not re-run |

## Measure fault, fixed (e3d53844)

`Measures.AmendingYardstick` counted 26,823 text changes where every other figure has 26,768. The extra 55 are changes whose operation is `applied`, stated by the law text alone. Applied is not a text change (rule 9). `classify/1` now uses `Coverage.text?/1`'s population.

Agreement where both state it is unchanged. `law_only` goes from 2,009 to 1,954.

## Hand check (seed 1130)

All three items are classed right:
- #10 Water Industry Act 1991 s.162(4);
- #44 Water Resources Act 1991 s.16(1);
- #50 Regulation (EU) 1103/2010 Art.1(1A), `not_read`: an amendment to an earlier amending provision, "(as inserted)" by SI 2020/1540, which is the yield's known unmet class.
