---
session: 'LAT Change Pipeline: round 4 — Meta Session'
type: meta
status: active
opened: '2026-12-01'
family: 'round 4 (the remaining QQ families)'
---

# Session: LAT Change Pipeline: round 4 — Meta Session (ACTIVE)

## Problem

Round 4 takes the 31 QQ families not yet switched: 6,636 live UK laws, 1,039 bodies held, 231 QQ laws, plus 50 QQ laws with no family (sizes: `2026-11-17-second-qq-round-meta.md`). It is the final round, and it closes the outstanding bugs. It must run far faster: the target is a round in hours once production-fit (Jason 2026-12-01). The Waste, Water and Climate round took 15 days. Decisions: `2026-12-01-waste-water-and-climate-retrospective.md`.

## Before the round

Every item is ticked before Making laws is planned:

- ✅ Devkit sessions (`.claude/sessions/devkit/`), in order:
  1. ✅ `2026-12-01-devkit-git-hooks-and-housekeeping.md` (#204 hooks; closed 2026-12-01, 4750865c)
  2. ✅ `2026-12-01-devkit-session-plugin-agents-and-index.md` (#205; 75b5ce73): step sessions now start with `/sertantai:session-start`, the step rules in `.claude/session-profile.md`
  3. ✅ `2026-12-01-devkit-auth-keys-and-error-tracking.md` (#213, #211; closed 2026-12-01)
  4. ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md` (#204; closed 2026-12-02, `deploy=none`)
- ✅ `2026-12-01-round-four-sources-and-staleness.md` closed (2026-12-02; Waste, Water and Climate Sources PASS; no label moved; parser stamp parked for after the round; 111 builds stale after the fetch are round 4 Sources' rebuild, Jason):
  - #217: Sources step 1 wider; the step close owns fetch-only failures;
  - #201: freshness by upstream change;
  - #218: stamps narrowed;
  - #206: the WWC fetch, and the Extent reader's 9 re-checked
- ✅ #214: rows with no territory (9,513), with its table rule. It is the Extent reader's, and is fixed in round 4's Extent reader step unless Jason brings it forward. Confirmed in the index under the Extent reader 2026-12-02
- ✅ #215 (range commencement before insertion) and #216 (partial words insertion) are in their steps' parked lists, and so are named in those plans. Confirmed in the index (Commencement reader, Label fold) 2026-12-02
- ✅ #219 / #191: each long run profiled and given a target before the round. Round 4's apply at this round's rate would be about 10 h. Done 2026-12-03 (`2026-12-02-round-four-runs-in-hours.md`): a cold label pass at round 4's size about 6–8 min (target 10), warm 1–2 (target 3), the apply under 15; outputs byte-identical
- ✅ The round's name and its exact families in `ChangeVocabulary.Rounds`, with a test. Done 2026-12-03: "Round 4", 31 families
- ✅ Making laws measures the built size first. Over about 2,000 built laws, the round splits in two there (Decision 3). Taken into the Making laws plan (2026-12-03, pass rule 5)

## How this session runs

As the second round, with the retrospective's changes:
- **Sources as a sweep.** Each reader's last todo before its close is the Sources gate and its fetch; a fetch-only failure is never "inherited".
- **Parked bugs.** Each step's plan closes its parked bugs (a fix, or a known limit Jason decides).
- **Batched fixes.** Fixes are found once and batched, with one heavy check per batch.
- **Time box.** 1 day a step, or 2 for the Commencement and Amending-law readers.
- **No groundwork between steps.** Groundwork found mid-round is parked for after the round.
- **Merge to Switch-over as one session,** with one plan and one close.
- **The extended golden (50) gates.**
- **The step-status table records machine minutes apart from session time,** against the target of hours.

## Scope: QQ's register (Making laws, Decision 4)

Jason (2026-12-03): "qq-first is the scope of round 4". Every step of round 4 runs on the laws of the 31 families that are in QQ's register: 244 live UK laws (`mix lat.making_laws --org`). The families' other live UK laws, about 6,380 of 6,620, are not decided, fetched or parsed in round 4. They wait until after round 4, as their own piece of work, to be planned then. The step close's "stale laws" count still includes them, so a later step reads its close against this scope.

## Paused for groundwork (Jason, 2026-12-04)

Round 4: Sources was suspended after its measure, and resumed on 2026-12-04 once stamp reach landed. The round 4 rule (groundwork after the round, never between steps) is broken on purpose: pipeline stamps hash whole files, so a one-form fix stales every law the stamp covers. Two output-identical edits (#219 and Making laws' caption regex) left 1,250 switched builds stale.
- A new session first made stamp reach by function: `2026-12-04-stamp-reach-by-function.md`, **closed 2026-12-04**.
  - All 16 pipeline stamps now move only on the functions their stage runs. `ParserVersion` holds `sweet_xml` and `jason`, not all of `mix.lock`.
  - The restamp translated what provably named the same code: parses stale fell from 1,442 to 361. Nothing became newly stale.
  - The builds, folds and readings staled by #219 and Making laws stay stale (Decision 3, A); each stage re-runs once.
  - Machine time: under 10 min (restamp 16 s, `lat.stale` 1½ min twice, extended golden about 5 min, `mix test` 100 s).
- The switched families' staleness is cleared once, at Switch-over (Sources Decision 2).

## Step status

| Step | Session | Opened | Closed | Session days | Machine time | Pass rule met | Bugs closed / parked | Agent tokens (model) | Commits |
|---|---|---|---|---|---|---|---|---|---|
| Making laws | `2026-12-03-round-4-making-laws.md` | 2026-12-03 | 2026-12-04 | 1 | 80 min (re-stamp 21, Welsh merge 12, round runs 11, golden 8, fetch 7, apply 6, text diff 5, rest 10) | yes on QQ's 244 laws (Decision 4); close FAIL on inherited gates only | 8 closed / 0 parked | code review ~1 call (Fable) | 8 code, 7 docs |
| Sources | `2026-12-04-round-4-sources.md` | 2026-12-04 | 2026-12-05 | 2 (paused for stamp reach) | ~6 h (fetch 3 h 35, gates ~85 min, builds ~31 min, register 16 min, tests and golden 5 min, step close 11 min) | yes on QQ's 199 laws (gate 0 failures, 0 register differences); close FAIL on inherited gates only | 13 closed (5 known limits) / 2 parked (Register, Amending-law reader) | none | 7 code, 14 docs |
