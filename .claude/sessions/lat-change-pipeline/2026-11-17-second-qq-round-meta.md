---
session: 'LAT Change Pipeline: second QQ round — Meta Session'
type: meta
status: closed
closed: '2026-12-01'
outcome: success
summary: >
  The second QQ round, Waste, Water and Climate: six families, 565 laws switched in 15 days (2026-11-17 to 12-01),
  every step closed (seven partial on inherited checks); retrospective closed the same day.
opened: '2026-11-17'
family: 'Waste, Water and Climate (round)'
---

# Session: LAT Change Pipeline: second QQ round — Meta Session (CLOSED)

## Problem

The next round takes the QQ legal register's families not already covered (Jason, 2026-11-17). Eight families are switched. QQ's register (laws QQ marks `yes`) touches 37 more, and 50 QQ laws have no family. Taken whole, as a round's scope must be (rule `a-round-is-its-exact-families`), those 37 families hold 8,167 live UK laws. Only 1,452 of them have law text in the local store, and 350 are QQ's own. The first round was 219 live laws, 91 fetched. The round's scope must be decided before Making laws (step 0) is planned.

## Todo

- ✅ Decision 1: the round's scope: (b) the environment cluster (Jason 2026-11-17)
- ✅ Tooling: "Waste, Water and Climate" in `ChangeVocabulary.Rounds`, its six families by exact name, with a test (ee5b3c17)
- ✅ Making laws (step 0): `2026-11-17-waste-water-and-climate-making-laws.md` (closed 2026-11-18)
- ✅ Sources (step 1): `2026-11-18-waste-water-and-climate-sources.md` (closed 2026-11-18)
- ✅ Feed reader (step 2): `2026-11-18-waste-water-and-climate-feed-reader.md` (closed 2026-11-19)
- ✅ Markup reader (step 3): `2026-11-19-waste-water-and-climate-markup-reader.md` (closed 2026-11-20)
- ✅ Commencement reader (step 4): `2026-11-20-waste-water-and-climate-commencement-reader.md` (closed 2026-11-23)
- ✅ Before the Extent reader (Jason 2026-11-23, the Commencement reader retrospective, Decision 1), in order:
  1. ✅ `2026-11-23-commencement-reader-retrospective.md` (closed 2026-11-23)
  2. ✅ `2026-11-23-commencement-reader-step-procedures.md`: tasks for the step's procedures, feed figures in Measures, WORKFLOW rules (closed 2026-11-23)
  3. ✅ `2026-11-23-commencement-reader-staleness.md`: staleness that follows what changed (closed 2026-11-23)
  4. ✅ `2026-11-23-commencement-reader-old-path-decouple.md`: the new path off the old dater and register (closed 2026-11-23)
  5. ✅ `2026-11-23-commencement-reader-order-split.md`: split the order reader (closed 2026-11-24); its second part, `2026-11-24-commencement-reader-clause-split.md` (split the clause reader), closed 2026-11-24
  6. ✅ `2026-11-23-commencement-reader-feed-differences-as-patterns.md`: feed differences as patterns, judged by what the feed covers (closed 2026-11-25; the build's part with Merge, #200)
  7. ✅ `2026-11-23-extent-reader-readiness-review.md`: the retrospective's questions asked of the Extent reader (closed 2026-11-25; spec EXTENT-READER.md; the extent feed-first rule, its build with Evidence, #202)
  8. ✅ `2026-11-25-extent-reader-stamps.md`: stamps that follow what changed, the mixed modules split, the build's stamp to the lookup only (readiness review, Decision 1) (closed 2026-11-25)
  9. ✅ `2026-11-25-extent-reader-step-procedures.md`: the extents write's preview and stale mode, the re-read substep, the feed yardstick by coverage, the skill and WORKFLOW §5 (readiness review, Decision 1) (closed 2026-11-25)
- ✅ Extent reader (step 5): `2026-11-26-waste-water-and-climate-extent-reader.md` (closed 2026-11-26; check PASS, causes 135 → 0 not named, bound by the law's text 40.9% → 68.4%; the switched families PASS; one rule for Jason: `list-only-act-no-default`)
- ✅ Before the Amending-law reader (Jason 2026-11-26), in order:
  1. ✅ `2026-11-26-amending-law-reader-readiness-review.md`: the Commencement and Extent retrospectives' lessons applied (closed 2026-11-26; spec AMENDING-LAW-READER.md; rule `amending-legislation-gov-uk-first-where-it-speaks`)
  2. ✅ `2026-11-26-amending-law-reader-stamps.md`: stamps that follow what changed, the mixed modules split, the build's fallback dropped (Decision 1) (closed 2026-11-26; `:amending_reader`, 23 reader files out of the build's version; golden's 596 amenders written)
  3. ✅ `2026-11-26-amending-law-reader-step-procedures.md`: `--read --stale --family`, the re-read substep, `lat.stale`, the gate by coverage, the skill and WORKFLOW §6 (Decisions 1 and 2) (closed 2026-11-26; `Amendment.TextAmenders`, 122 uncleared pairs → 0)
- ✅ Amending-law reader (step 6): `2026-11-26-waste-water-and-climate-amending-law-reader.md` (closed partial 2026-11-29, pushed `11db75af`; every gate of the round and the four switched families PASS, round 808 groups named, golden 27/27; the step close fails only on other steps' checks). Three named sessions inside it before its Settle write:
  1. ✅ `2026-11-27-amending-law-reader-eu-article-naming.md`: EU laws' changes from their amending SIs' own text, six reader faults fixed (closed 2026-11-27)
  2. ✅ `2026-11-27-amending-law-reader-amending-schedules.md`: amending laws' own Schedules read, 396 laws' Schedules fetched, six classes fixed (closed 2026-11-27)
  3. ✅ `2026-11-27-amending-law-reader-yield.md`: a rule for 84.8% of the feed's text changes on held laws (from 81.1%), ten fix batches (closed partial 2026-11-28)
- ✅ Merge (step 7): `2026-11-29-waste-water-and-climate-merge.md` (closed partial 2026-11-29, `bf782c17`, not pushed; the five merge gates PASS, 426 groups named, golden 27/27, tests green; the feed's commencement date first unless proven wrong (#200), the exact amending provision decides; the step close fails only on other steps' checks: Sources 19 (#206), Extent reader 9 (#207), checked rows 52, stale labels 565)
  - ✅ `2026-11-29-merge-retrospective.md`: how the step ran and a code review of its Merge code; ten actions (seven code, three procedure) in #210 (`step:merge`) (closed 2026-11-29)
- ✅ Evidence (step 8): `2026-11-29-waste-water-and-climate-evidence.md` (closed partial 2026-11-29, not pushed; legislation.gov.uk over the law where they differ (#203, #202, #200), the amending law's extent a ceiling; five Evidence gates and Merge's PASS, golden 27/27; the step close fails only on Sources 19, Extent reader 9, checked rows 51, stale labels 565)
- ✅ Label fold (step 9): `2026-11-30-waste-water-and-climate-label-fold.md` (closed partial 2026-11-30, not pushed; a made period through parts, an early part, a container prospective while its rows are, the gate's checks exact, 11 names; five Label fold gates PASS, golden 27/27; the switched families refolded, 109 rows; the step close fails only on Sources 19, Extent reader 9, checked rows 51, stale labels 565)
- ✅ Measures (step 10): `2026-11-30-waste-water-and-climate-measures.md` (closed partial 2026-11-30, not pushed; audit: every figure the same or moved with a dated cause, Making laws' 1,531 a hand total for 1,530; the amending yardstick fixed (55 applied changes were text changes); draws replicate at seed 1130; golden 27/27; the step close fails only on Sources 27 (8 by the calendar), Extent reader 9, checked rows 51, stale labels 565)
- ✅ Store and build (step 11): `2026-11-30-waste-water-and-climate-store-and-build.md` (closed partial 2026-11-30: 565 digests identical, build ~3 min accepted, 0 stale built laws or switched labels, golden 27/27 both ways, sample seed 1131 identical, 3/3 by SQL; #212 fixed; stage order parked with the Commencement reader; close fails only on Sources 27, Extent 9, checked rows 51, stale labels 565)
- ✅ Labels side by side (step 12): `2026-12-01-waste-water-and-climate-labels-side-by-side.md` (closed partial 2026-12-01: 565 laws, 108,897 rows, 211,896 periods, 0 breaks; 42,995 agree, 40,991 differ today, 12,808 history only, 12,103 no stored timeline; two runs identical; golden 27/27; switched families 0 of 527 stale; close fails only on Sources 27, Extent 9, checked rows 51, stale labels 565)
- ✅ Switch-over (step 13): `2026-12-01-waste-water-and-climate-switch-over.md` (closed partial 2026-12-01: six families switched, 565 laws written, 0 failed; 2,197 rows known limits (NI Orders 1,934, text gone 260, own clause 3); 340 rule-breach rows on the new label; 527 switched laws refolded; --stored 0 differing in nine families; 0 of 1,092 switched stale; golden 27/27; tests green; close fails only on Sources 27, Extent 9, checked rows 48). **The round is complete.**
- ✅ Retrospective: `2026-12-01-waste-water-and-climate-retrospective.md` (closed 2026-12-01: 15 days against 36, open bugs 107 → 140; Decisions 1–4: Sources as a sweep, staleness narrowed before round 4, round 4 one round of the 31 families made faster, the agent check run: 9,513 rows with no territory found). Next: `2026-12-01-round-four-sources-and-staleness.md` and the devkit sessions, then round 4.

## Dependencies

- ✅ Fire and OH&S switched, its retrospective closed (2026-11-17)
- ✅ The Credo hook's /tmp copies fixed (9ec6cd27)
- ✅ The extended golden's baseline: 41/50 (RULES Decision 10)

## Sizes (2026-11-17)

Live UK laws per family (not revoked), the bodies already in the local store, and QQ's own laws. Of the families with no name, 3,832 are live UK, and 45 of those are QQ's.

| Family | Live UK | Text held | QQ |
|---|---|---|---|
| ENERGY | 699 | 128 | 9 |
| WILDLIFE & COUNTRYSIDE | 665 | 105 | 19 |
| AGRICULTURE | 539 | 32 | 2 |
| ANIMALS & ANIMAL HEALTH | 531 | 15 | 1 |
| WASTE | 476 | 134 | 45 |
| FISHERIES & FISHING | 439 | 22 | 3 |
| WATER & WASTEWATER | 400 | 117 | 24 |
| TOWN & COUNTRY PLANNING | 374 | 45 | 22 |
| PLANNING & INFRASTRUCTURE | 373 | 78 | 4 |
| TRANSPORT: Harbours & Shipping | 317 | 20 | 2 |
| PLANT HEALTH | 308 | 13 | 4 |
| CLIMATE CHANGE | 307 | 76 | 21 |
| HEALTH: Coronavirus | 273 | 13 | 3 |
| MARINE & RIVERINE | 252 | 25 | 7 |
| FOOD | 239 | 15 | 4 |
| TRANSPORT: Road Safety | 210 | 47 | 26 |
| POLLUTION | 191 | 57 | 11 |
| HR: Insurance / Compensation / Wages / Benefits | 150 | 9 | 5 |
| PUBLIC: Building Safety | 146 | 83 | 15 |
| HR: Employment | 138 | 43 | 15 |
| NUCLEAR & RADIOLOGICAL | 121 | 44 | 13 |
| AIR QUALITY | 118 | 21 | 16 |
| HEALTH: Public | 116 | 45 | 12 |
| HEALTH: Drug & Medicine Safety | 102 | 23 | 5 |
| TRANSPORT: Roads & Vehicles | 98 | 10 | 2 |
| TRANSPORT: Air Safety | 97 | 39 | 6 |
| PUBLIC: Consumer / Product Safety | 94 | 59 | 18 |
| GMOs | 57 | 11 | 1 |
| PUBLIC | 56 | 25 | 11 |
| PUBLIC: Data | 51 | 21 | 4 |
| TREES: Forestry & Timber | 49 | 12 | 3 |
| TRANSPORT: Rail Safety | 39 | 26 | 3 |
| NOISE | 39 | 8 | 2 |
| HISTORIC ENVIRONMENT | 31 | 8 | 1 |
| BUILDINGS | 28 | 9 | 3 |
| AGRICULTURE: Pesticides | 27 | 8 | 4 |
| HR: Working Time | 17 | 6 | 4 |
| **Total** | **8,167** | **1,452** | **350** |

## Decision 1: the round's scope

**The question.** Which families does the second QQ round take?

**The aim it bears on.** `binds-on-date`, for QQ's laws first. Also the order (WORKFLOW, "The order after Environmental Protection"). That phase was to end "after 4 QQ families", and the first round took 5. The rest of the register was to come after production hardening, so a large round now runs ahead of that order.

**The options.**
- **(a) Every uncovered family in one round:** 8,167 live laws and about 6,700 bodies to fetch, 37 times the first round's laws. The check line (6 days a family) allows 222 days. Step 0's fetch and text verdicts alone would take days. Recommended against.
- **(b) A cluster round, the environment families beside EP:** WASTE, WATER & WASTEWATER, CLIMATE CHANGE, POLLUTION, AIR QUALITY and NOISE. That is 1,531 live laws, 413 bodies held, about 1,100 to fetch, and 119 QQ laws. It is 7 times the first round's laws, with the largest QQ share of any cluster. The remaining families follow in later cluster rounds.
- **(c) A small cluster round, the public-safety families:** PUBLIC: Building Safety, PUBLIC: Consumer / Product Safety, PUBLIC, PUBLIC: Data and BUILDINGS. That is 375 live laws, 197 bodies held, about 180 to fetch, and 51 QQ laws. It is close to the first round's size.
- **(d) QQ's 350 laws only, not whole families.** This breaks `a-round-is-its-exact-families`, and switching is by family (`:label_families`). It would need a law-list scope through every step and a partial switch. Recommended against.

**Decided (Jason, 2026-11-17): (b).** The round is named "Waste, Water and Climate": 1,531 live UK laws (the task's scope, `live` not revoked), 182 with LAT rows.

**The recommendation.** (b) The environment cluster. It holds a third of QQ's uncovered laws. It extends the pipeline into families that cite EP's laws, so EP's held work carries over. It is large enough to show what scale costs before production hardening, and that is the question Jason's "run all steps without stopping" turns on. If the step 0 fetch of about 1,100 bodies is too much for one round, choose (c) first.

## How this session runs

As the first round (`2026-11-13-fire-and-ohs-meta.md`): one session a step, `<date>-waste-water-and-climate-<step-name>.md`, opened in plan mode. Each step's plan starts from its parked bugs. The extended golden (50) gates every step: no new failure past the 9 of the baseline (RULES Decision 10). Fold-version edits are batched before one write (Fire and OH&S retrospective, Decision 3). The check line is at most 6 days a family, so 36 for the round; new reader bugs and open bugs (119) should fall.

## Step status

| Step | Session | Opened | Closed | Days | Pass rule met | Plan changes | Bugs closed / parked | Agent tokens (model) | Commits |
|---|---|---|---|---|---|---|---|---|---|
| Making laws | `2026-11-17-waste-water-and-climate-making-laws.md` | 2026-11-17 | 2026-11-18 | 2 | yes, but no verdict is 15.3% (accepted, Decision 1 a) | Decision 2's form taken out (a bird's nest; Jason): 15 EU reviews instead; parser-stale re-stamp of 190 | 0 closed / 9 parked (7 golden, 2 LAT parser) + `eu-enter-into-force` re-parked with its fix | 0 (no agents) | ee5b3c17, 4e10c1f7, 7e3a8554, 1b8d75bd, 004c94b6 |
| Sources | `2026-11-18-waste-water-and-climate-sources.md` | 2026-11-18 | 2026-11-18 | 1 | yes: gate PASS (4,523 needs, 0 failures, 0 register differences); step close Stale laws 224 parked with the readers | Decision 1 (b) narrowed the order-list fix; Decision 2 (a) fetched the switched families' 117; Decision 3 (a) re-scraped all 119; 23 laws rebuilt, 2 Maritime labels refolded | 6 closed (1 moved to the Register) / 5 parked (Register 2, Commencement reader 2, Extent reader 1) | not recorded | 556c5d6a, 515de15f, 6acaf483 |
| Feed reader | `2026-11-18-waste-water-and-climate-feed-reader.md` | 2026-11-18 | 2026-11-19 | 2 | yes: our faults 62 → 0, seed 67 repeatable, golden 41/50 the same 9; step close Stale laws 224 (parked at Sources) | Decision 2 (b) added two classes the plural-list fix uncovered (bracket tails, attached siblings) | 4 closed, 2 moved / 8 parked (Feed reader 3, Markup reader 2, Merge 1, LAT parser 2) | fixer ×7 (about 1.1M tokens, Fable) | df1727ac |
| Markup reader | `2026-11-19-waste-water-and-climate-markup-reader.md` | 2026-11-19 | 2026-11-20 | 2 | yes: our faults 2 → 0, switched families 0, seed 67 repeatable, golden 41/50 the same 9; step close Stale laws 224 (parked at Sources) | Decision 3: fix, not known limits (Jason) — fixes 7–12 added for classes the first fixes uncovered; time box one day → two | 15 closed / 11 parked (Markup reader 5, Merge 3, Feed reader 2, LAT parser 1) | fixer ×12 + 2 revisions (fixes 10–12 about 0.9M tokens, Fable) | f4cb1c73 |
| Commencement reader | `2026-11-20-waste-water-and-climate-commencement-reader.md` | 2026-11-20 | 2026-11-23 | 4 | yes: our faults 0, leftovers named, the new two-way feed gate all statused (690 proven feed errors), switched families PASS, golden 43/50 (7 the Label fold's); step close Sources 113 (Extent reader sweeps) and Stale laws 565 (other steps'; this reader 0) | suspended a day for the code review; resumed on the new loop; Decisions 1–21 | 7 earlier bugs closed / 10 parked (Commencement reader 9, Label fold 1), 2 passed (Register, Sources) | fixer ×20 (about 1.9M tokens, Fable) before Decision 3 | 3876fac6 |
| Extent reader | `2026-11-26-waste-water-and-climate-extent-reader.md` | 2026-11-26 | 2026-11-26 | 1 | yes: causes 135 → 0 not named, bound by the law's text 40.9% → 68.4%, switched families PASS | none | 2 closed / 5 parked | 0 (the session's fixes) | see the session |
| Amending-law reader | `2026-11-26-waste-water-and-climate-amending-law-reader.md` | 2026-11-26 | 2026-11-29 | 4 | partial: every gate PASS, 808 groups named, golden 27/27; close fails on other steps' checks | three named sessions inside it (EU naming, amending Schedules, yield) | 24 closed / 12 parked | 0 | 11db75af (pushed) |
| Merge | `2026-11-29-waste-water-and-climate-merge.md` | 2026-11-29 | 2026-11-29 | 1 | partial: five gates PASS, 426 groups named; close fails on Sources 19, Extent 9, checked rows 52, stale labels 565 | none | 3 closed / 8 parked | 0 | c46fad9c |
| Evidence | `2026-11-29-waste-water-and-climate-evidence.md` | 2026-11-29 | 2026-11-29 | 1 | partial: five gates PASS; close as Merge's, checked rows 51 | none | 2 closed / 3 parked | 0 | see the session |
| Label fold | `2026-11-30-waste-water-and-climate-label-fold.md` | 2026-11-30 | 2026-11-30 | 1 | partial: five gates PASS, 11 names, extended golden 43/50 | none | 6 closed / 11 parked | 0 | see the session |
| Measures | `2026-11-30-waste-water-and-climate-measures.md` | 2026-11-30 | 2026-11-30 | 1 | partial: every figure the same or moved with a cause; close Sources 27 (8 by the calendar) | none | 1 closed / 0 parked | 0 | see the session |
| Store and build | `2026-11-30-waste-water-and-climate-store-and-build.md` | 2026-11-30 | 2026-11-30 | 1 | partial: 565 digests identical, 0 stale built | none | 4 closed / 1 parked | 0 | see the session |
| Labels side by side | `2026-12-01-waste-water-and-climate-labels-side-by-side.md` | 2026-12-01 | 2026-12-01 | 1 | partial: 0 breaks, two runs identical | none | 0 / 0 | 0 | 1c5c883a (pushed) |
| Switch-over | `2026-12-01-waste-water-and-climate-switch-over.md` | 2026-12-01 | 2026-12-01 | 1 | partial: 565 written, `--stored` 0 differing in nine families; close Sources 27, Extent 9, checked rows 48 | none | 3 closed / 1 parked | 0 | 565b91ef–8ae884af |

## Hashes rewritten before the push (2026-11-29)

Two Merge reports held a full effect id (push protection), shortened by rewriting the unpushed range; the hashes cited before then map old→new: bf733c04→e7400867, 74f588bf→3b764610, a74611d7→c9fe9754, 8f21abd4→24926d94, 86a559b7→00c63e5c, fc152769→2d19c006, 4acae1c2→dc448e3f, 8f177833→e3ce511c, e6e1bc98→b227378e, 07c6584b→2780baee, e0689feb→55e90028, 2c3a667c→2af227ce, 0ea9ad85→b64f7d30, d6828c3f→e0e3b23b, 65f89cfa→5058caf3, 7037d0c5→3de66e2e, 2aa73093→4477c375, 223c73cd→245f7d0b, fd6c50da→5b4e9f55, 53ee94a2→9753dca6, bf782c17→c46fad9c.
