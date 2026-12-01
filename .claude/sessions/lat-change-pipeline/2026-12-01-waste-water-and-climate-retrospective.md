---
session: 'Waste, Water and Climate: Retrospective'
status: closed
opened: '2026-12-01'
closed: '2026-12-01'
outcome: success
family: 'Waste, Water and Climate (round)'
parent: lat-change-pipeline/2026-11-17-second-qq-round-meta.md
summary: >
  The second QQ round (six families, 565 laws) took 15 days where a production round must run in hours (Jason 2026-12-01), and open bugs rose 107 to 140
  (91 closed, 74 new parked); half the time went into two readers' fix loops and a fifth into groundwork between steps.
  Decided: Sources as a sweep, staleness narrowed in devkit before round 4, round 4 as one round of the 31 remaining
  families made faster; the owed agent check found the round's largest open class (9,513 rows with no territory).
decisions:
  - what: Sources as a sweep (step 1 fetches every amending law's documents; each reader fetches its needs before its close)
    why: six closes passed Sources 19-27 on as inherited though RULES said sweep; the rule lived only in the docs
    result: RULES sources-fetch-failures-swept-each-step amended; WORKFLOW; pending round-four-sources-and-staleness
  - what: Staleness narrowed before round 4 (Sources freshness by upstream change, later steps' stamps by static reach, shared amending readers out of other versions)
    why: whole stamps cost a round's re-read or refold, carried three rounds; the 30-day rule moved the gate by the calendar
    result: pending round-four-sources-and-staleness
  - what: Round 4 as one round of the 31 remaining QQ families, groundwork before it, batched fixes, 1-day time boxes, Merge to Switch-over as one session, a split at Making laws over about 2,000 built laws
    why: 8 days of 15 went to per-fix heavy checks and 3 to mid-round groundwork; the late steps ran 2-3 a day
    result: WORKFLOW "After the second QQ round"
  - what: Run the owed agent check now (50 seeded rows, seed 1202, Sonnet)
    why: decided at the Fire and OH&S retrospective; nothing independent had read the labels against the law
    result: 43 OK, 6 WRONG (4 confirmed in 2 classes, 1 plausible, 2 by design), 1 gap; 119k tokens
metrics:
  run: { days: 15, families: 6, days_per_family: 2.5, laws_switched: 565, switched_refolded: 527, step_sessions: 13, between_sessions: 20, commits: 294, session_commits: 115, lib_added: 25858, lib_removed: 8595 }
  agents: { fixer_fable_tokens: 3900000, fixer_calls: 39, agent_check_sonnet_tokens: 118863 }
  bugs: { new_closed: 50, new_parked: 74, existing_fixed: 41, existing_parked: 66, open_before: 107, open_after: 140 }
  golden_extended: { pass: 43, of: 50 }
  agent_check: { rows: 50, ok: 43, wrong: 6, confirmed: 4, plausible: 1, by_design: 2, gap: 1 }
lessons:
  - title: A check line written by the process is not the target
    detail: 'The meta set 6 days a family and the retrospective reported 15 against 36 as met. Jason: there was never 36 days allowed; a round must run in hours when production-fit. Measure against the target, and split machine time from session time.'
    tag: tooling
  - title: A rule in the docs but not in the close's code is dropped, again
    detail: 'RULES sources-fetch-failures-swept-each-step (2026-11-14) said the next step fetches; six closes called Sources 19-27 inherited because lat.step_close prints "owned by the Sources step" and no plan template names the sweep. The Fire and OH&S retrospective had the same lesson for the extended golden.'
    tag: tooling
  - title: The first independent read found what every code check missed
    detail: 'One 4-minute agent pass over 50 rows found 9,513 rows with no territory today (175 laws). A null territory breaks no table rule, and the side by side compared it with an old label that was null too. Code checks compare our sources with each other; only a read against the law checks the answer.'
    tag: data
  - title: Groundwork mid-round costs days; after it, steps run in hours
    detail: '3 days of no step running (ten sessions between the Commencement and Extent readers), after which the last seven steps ran in 3 days. Round 4 does it in devkit first.'
    tag: tooling
  - title: Partial closes stop being a signal when they fail on the same parked items
    detail: 'Seven of 14 closes were partial on the same inherited Sources, Extent and checked-row failures; a fetch-only failure must be the closing step own, so the close can pass.'
    tag: tooling
bugs:
  - pattern: "Rows with no extent attribute get no territory in any period, though the law's extent is held (register geo_extent UK, text clause E+W+S+NI): 9,513 rows today in 175 laws (e.g. SI 2025/910 reg.22(f), SI 2025/100 reg.8(4))"
    category: law-extent-not-carried-to-unrestricted-rows
    issue: 214
    module: amending_law/extent (row extent from the law's own extent clause)
    affected: 9513
    fix: "carry the law's held extent (its extent clause, then the register) to rows with no extent of their own; the Label fold's territory then follows; a table rule that today's in-force territory is never null"
    step: Extent reader
    status: open
  - pattern: "A commencement of a range read as commencing provisions inserted into the range later, and the fold does not clip periods before a provision's insertion (asp 2009/12 s.35C: in force 2009-10-31 by SSI 2009/341's sections 33 to 43, inserted 2020-03-23 by asp 2019/15); up to 3,692 provisions hold a commencement before their own whole insertion"
    category: commenced-before-insertion
    issue: 215
    module: commencement (range expansion) and label (start at the latest whole insertion)
    affected: 3692
    fix: "a range commencement reaches only provisions existing on its date; the fold starts a row at its latest whole insertion (batch 3 rule) even when an earlier commencement names it; size the 3,692 for re-insertions first"
    step: Commencement reader
    status: open
  - pattern: "A row whose words are inserted for specified purposes only reads in force, not partly in force (1991 c.59 s.45(7), Environment Act 2021 s.96(6)(c) by SI 2022/988, 2022-09-29)"
    category: partial-words-insertion-status
    issue: 216
    module: label
    affected: 1
    fix: "state the rule: does a partial words insertion make the row in_force_partial; then fold to it"
    step: Label fold
    status: open
  - pattern: "lat.step_close names a fetch-only Sources failure 'owned by the Sources step', so later steps park it as inherited against RULES sources-fetch-failures-swept-each-step"
    category: step-close-sources-owner
    issue: 217
    module: mix lat.step_close (ChangeVocabulary.Gate.Steps)
    affected: 6 step closes
    fix: "name the closing step the owner of fetch-only Sources failures; add the sweep to the step-session plan template"
    step: Tooling
    status: open
artifacts:
  - backend/data/reports/retrospective/waste-water-and-climate-bugs.md
  - docs/lat-change-pipeline/WORKFLOW.md
  - docs/lat-change-pipeline/RULES.md
  - .claude/sessions/lat-change-pipeline/2026-12-01-round-four-sources-and-staleness.md
  - .claude/sessions/lat-change-pipeline/2026-11-17-second-qq-round-meta.md
depends_on:
  - lat-change-pipeline/2026-12-01-waste-water-and-climate-switch-over
  - lat-change-pipeline/2026-11-17-fire-and-ohs-retrospective
enables:
  - lat-change-pipeline/2026-12-01-round-four-sources-and-staleness
  - 'Round 4: the 31 remaining QQ families'
---

# Session: Waste, Water and Climate: Retrospective (CLOSED)

## Problem

The second QQ round is switched: six families, 565 laws, 2026-11-17 to 12-01 (15 days). Round 4 takes the remaining QQ families and is meant to be the final round, closing the outstanding bugs. Jason (2026-12-01): Sources went wrong in this round, the staleness rules need updating, and round 4 must be much quicker. Devkit sessions come before round 4; this retrospective comes first. It measures the round from the step sessions and the index, not from memory, and records what to change.

## Todo

- ✅ Measure each step: days, plan changes, agent tokens, commits; the round against Fire and OH&S and the target of a round in hours (the meta's check line, 36 days; open bugs below 119); the meta's missing step rows filled
- ✅ Bug status four ways by owning step (new closed, new parked, existing fixed, existing parked); full lists to `backend/data/reports/retrospective/waste-water-and-climate-bugs.md`
- ✅ Where the time went: step days against the readiness and split sessions between steps, long runs, waits, refolds
- ✅ Sources: what went wrong in the round (19 → 27 failing, #206), and what round 4 changes
- ✅ Staleness: what restaled that should not have, what stayed fresh that should not have; the rules to change
- ✅ The round's lessons from its step sessions: what worked, what drifted, what repeated
- ✅ Decisions for Jason: round 4's scope and shape (final round, bugs closed), speed, Sources, staleness, the agent check owed from the last retrospective
- ✅ Record (RULES, WORKFLOW, meta's Retrospective row, meta closed, pickup memory) and close; commits by path, no push unless asked

## Dependencies

- ✅ Waste, Water and Climate: Switch-over closed (8ae884af, not pushed)
- ✅ Fire and OH&S: Retrospective (the measures and the four-way bug method)

## 1. The run measured

| | Fire and OH&S (5 families) | Waste, Water and Climate (6 families) |
|---|---|---|
| Calendar days | 5 | **15** (2026-11-17 to 12-01): 2.5 a family |
| Laws switched | 139, plus 388 refolded | **565**, plus 527 refolded (4 times the laws) |
| Sessions | 14 steps | 13 steps, plus **20 sessions between steps** (2 retrospectives, 2 readiness reviews, 3 stamps, 3 procedures, 2 splits, 3 inside the Amending-law reader, code review, speed fixes, catalogues, staleness, decouple) |
| Session lines | 5,262 | about 10,700 (steps 6,060) |
| Commits | 33 | **294** (115 session); 117 on 11-21/22 alone (the Commencement reader's code review and speed fixes) |
| Code | | `backend/lib` +25,858 / −8,595 lines |
| Steps closed the day opened | 11 of 14 | 8 of 14 (Making laws, Feed and Markup readers 2 days; Commencement and Amending-law readers 4) |
| Step closes | every PASS or parked | Making laws to Extent reader success; Amending-law reader to Switch-over **partial**, each on other steps' checks (Sources 19 → 27, Extent reader 9, checked rows 48–52) |
| Fixer (Fable) | 5.1M, 24 calls | about 3.9M, 39 calls (the Markup reader's only partly recorded), Feed to Commencement reader only; from 11-21 the session made every fix (Fable last resort) |
| Extended golden | 41/50 | 43/50 (2 fixed by the Commencement reader; 7 parked with owners) |

**Against the target: missed by far.** A round must run in hours once in production (Jason 2026-12-01); the meta's check line of 6 days a family (36) was never a standard and is withdrawn. Open bugs also **missed**: 107 → 140 (section 2).

**Machine time against session time.** The Switch-over's runs alone were about 3 hours (apply 54 min, refold 23, `--stored` 63, step close 20, golden and tests 10); each earlier step close was another 20 min. The rest of the 15 days was session work: fix loops, decisions, groundwork. In production there is no fix loop, so the round's time is its runs, and those scale with the laws: at this round's rate per law, round 4's apply alone would take about 10 hours and `--stored` about 12. Hours needs both: every step running unattended (production hardening) and the runs themselves made faster (#191). The six late steps ran at 2–3 a day (Merge to Switch-over in 3 days).

## 2. Bug status

Full lists: `backend/data/reports/retrospective/waste-water-and-climate-bugs.md`. A bug counts once, under its latest status, matched by class slug or pattern; open counts by the same rule (the raw `open_bugs` view holds 174 rows, duplicates included).

| | Fire and OH&S | Waste, Water and Climate |
|---|---|---|
| New and closed | 18 | **50** (Amending-law reader 16, Markup reader 14) |
| New and parked | 52 | **74** (Commencement reader 20, Sources 8, Markup reader 8, LAT parser 7, Extent, Feed, Merge 6 each) |
| Existing and fixed | 51 | 41 (Amending-law reader 17, Commencement reader 7, Sources 5) |
| Existing and parked | 65 | 66 (Register 14, Commencement reader 14, Extent reader 8, fractalaw 6) |
| Open before → after | 114 → 119 | **107 → 140** |

Closing held (91 against 69), but finding rose with the round's size: 124 new, 22 a family against 14. The Commencement reader owns the most open (34), then the Register (16) and the Extent reader (14).

## 3. Where the time went

| Days | Work |
|---|---|
| 11-17 to 11-20 (4) | Making laws, Sources, Feed and Markup readers: 2 days each for three, fix loops on classes earlier rounds left as known limits (Jason 11-19: fix, not known limits) |
| 11-20 to 11-23 (4) | Commencement reader: heavy checks after every fix cost three days (its lesson); suspended a day for the code review; 117 commits of review and speed fixes over the weekend |
| 11-23 to 11-25 (3) | **No step ran.** Ten sessions: the Commencement reader retrospective and what it ordered (procedures, staleness, decouple, two splits, feed differences as patterns), the Extent reader readiness, stamps and procedures |
| 11-26 (1) | Extent reader, and the Amending-law reader's readiness, stamps and procedures |
| 11-26 to 11-29 (4) | Amending-law reader, with three sessions inside it (EU naming, amending Schedules, yield: ten fix batches) |
| 11-29 to 12-01 (3) | Merge, Evidence, Label fold, Measures, Store and build, Labels side by side, Switch-over |

About half the calendar went into the two hardest readers' fix loops (8 days) and a third into groundwork between steps (3 days). That groundwork paid: every step after it ran in a day, and the last seven in three. The runs themselves cost hours, not days: the apply 54 min, `--stored` over nine families 63 min, the refold 23 min, each step close about 20 min (13 of them, about 4½ hours).

## 4. Sources

The Sources step passed on 11-18 (4,523 needs, 0 failures, after six fetch rounds and 2,673 documents). From then on it was never re-run as a step, and failures reached every step close after it:
- **The readers widened the needs.** Each reader read amending laws the Sources step had not been asked for: the Commencement reader's close showed 113 (swept by the Extent reader), the Amending-law reader's 19 (#206: EU Schedules, feeds, introductions of newly read amending laws), the Measures' 27.
- **The calendar moved the gate.** A held copy with no newer validity date is fresh for 30 days only, so 8 copies fetched on 10-30 failed between two passes of one afternoon (19 → 27, nothing fetched). That bug is parked with Sources.
- **A rule said sweep it, and six steps parked it.** RULES `sources-fetch-failures-swept-each-step` (Jason 2026-11-14) makes a fetch-only Sources failure the next step's first todo. From Merge to Switch-over, every plan put #206 out of scope and every close called Sources 19–27 "inherited" (the Switch-over's plan, this session's own, included). The step close's own line says "owned by the Sources step", and no plan template names the sweep. This is the Fire and OH&S lesson again: a rule in RULES but not in a checklist or in code is dropped silently. #206 is still open; its fetch would also clear most of the Extent reader's 9.
- **The needs rule itself is narrow.** An amending law's Schedules are needed only on the feed's backlog, so 14,003 Schedule-made text changes in 396 amending laws were never read from the law's text (parked with Sources; the Amending-law reader fetched them in its own session instead).

The cause is the shape, not a reader: Sources is a step at the start, but its needs come from every reader after it, and the rule meant to catch that lived only in the docs.

## 5. Staleness

From the round's 26 staleness lessons:
- **Version stamps that over-reach** (fixed for three readers in the round): one stamp over a whole reader made every fix a round re-read; a stamp hashing a folder staled everything when a tool file landed in it; shared amending-law readers sit in 5–8 versions, so an amendment-only edit stales commencement and extent rules (parked, Commencement reader); a type-only edit in `law_start` stales every build; registering a known-limits list refolds every switched family. The Merge, Evidence, Label fold and build stamps were not narrowed.
- **Stale reasons a re-read cannot clear:** the Amending-law reader's 122 uncleared pairs (fixed to 0); laws stored by old reader code that read differently now.
- **The calendar rule in Sources** (section 4): staleness by age, not by upstream change.
- **Switched families carry every round:** a reader edit opens their gates and their refold (527 laws this round, 388 the last). The cost grows with each family switched.
- **Fresh when it should not be:** a fetch can stale a reading with nothing marking it (NISR 2025/33's Schedules added 2 extent rows).

## 6. Lessons of the round

**What worked:**
- **Groundwork between steps.** Each reader's retrospective, readiness review, stamps and procedures cost a day or two, and the steps after them ran in a day.
- **Fixing, not naming.** Classes earlier rounds left as known limits were fixed (Markup reader 14 new closed, Amending-law reader 33 closed); the session made every fix from 11-21 without Fable.
- **Code checks before writes.** Golden and the checked rows caught what in-memory previews could not (Evidence, the Amending-law reader's close); digests proved stamp fixes (Store and build).
- **A warm fold cache** made Labels side by side a seconds-long step.

**What drifted or repeated:**
1. **Heavy checks per fix.** The Commencement reader's three days, and its code review's "a heavy check after every fix multiplies a slow check's cost". The Amending-law reader's yield session batched instead (ten batches, each from the fresh diff before).
2. **Version cascades, third round running.** Narrowed for three readers; still whole for the steps after.
3. **Sources as a one-time step** (section 4).
4. **Tools that write when they should not:** the catalogue's `--accept` dropped or rewrote held examples (three lessons); a draws pass wrote record files; a catalogue run without `--accept` wrote fixtures.
5. **Partial closes as normal.** Seven of the 14 closed partial on the same three inherited failures. A close that always fails on known parked items stops being a signal.

## 7. Decisions for Jason

**Round 4's size** (the meta's table, less this round): 31 families, **6,636 live UK laws**, 1,039 bodies held, 231 QQ laws; 50 QQ laws have no family. This round's six were 1,531 live laws, 565 built. Round 4 is about 4 times this round, so it cannot run at this round's 15 days a round-of-six without the changes below.

**Decision 1: Sources in round 4.**
- **Question:** how does Sources keep up with the readers' needs?
- **Aim:** `binds-on-date`: a row with no source held has no label from the law.
- **Options:**
  - (a) **Sources as a sweep.** Step 1 fetches every amending law's body, Schedules, feed and introduction the round's laws name, not only the backlog. Every reader step's last todo before its close runs the Sources gate and fetches its new needs (in the approved plan, so no separate go). No close inherits a Sources failure.
  - (b) As now, with one Sources session before Switch-over.
- **Recommendation: (a).** This round's every close from the Amending-law reader on failed on Sources, and nothing reopened it. The wider fetch at step 1 also gives the Amending-law reader the 14,003 Schedule-made changes this round fetched mid-step.
- **Decided (Jason, 2026-12-01): (a), Sources as a sweep.**

**Decision 2: staleness, before round 4.**
- **Question:** which staleness rules change, in a devkit session before the round?
- **Aim:** time; `binds-on-date` holds either way.
- **Options:**
  - (a) **All three:** Sources fresh until legislation.gov.uk shows a change (its validity or feed date), not for 30 days; the Merge, Evidence, Label fold and build stamps narrowed to static reach, as the three readers' were; the shared amending-law readers out of the commencement and extent versions.
  - (b) The Sources calendar rule only; the stamps to production hardening.
- **Recommendation: (a).** With 31 families and 1,092 switched laws, every whole-stamp edit costs a round's re-read or refold. The narrowing has been carried three rounds.
- **Decided (Jason, 2026-12-01): (a), all three, in a devkit session before round 4.**

**Decision 3: round 4's shape.**
- **Question:** how is the round made quick, and the outstanding bugs closed?
- **Aim:** `binds-on-date` for the rest of QQ's register.
- **Options:**
  - (a) **One round, the 31 families, with:**
    - the groundwork done in devkit before it, never mid-round (this round lost 3 days between steps);
    - fixes found once and batched, one heavy check per batch (the Commencement reader's lesson);
    - each step's plan closing its parked bugs (fix, or a known limit you decide), time-boxed at 1 day, the hard readers 2;
    - Merge to Switch-over as one session, one plan and one close (they ran at 2–3 a day);
    - Making laws measuring the built size first: over about 2,000 built laws, the round splits in two there.
  - (b) Two rounds of about 15 families, each through every step.
- **Recommendation: (a).** Bugs owned outside the pipeline (Register 16, fractalaw 6, Definitions, LAT parser, the old label path) go to their own sessions, not the round.
- **Decided (Jason, 2026-12-01): (a), one round of the 31 families, made faster as listed.**

**Decision 4: the agent check owed** (Fire and OH&S retrospective, Decision 2: "one agent check at the end of the next round, costed then").
- **Question:** does one agent read the switched labels against the law, now?
- **Aim:** `binds-on-date`: nothing independent has read the labels against the law's text.
- **Options:**
  - (a) Run it now: 50 seeded rows of this round's switched labels; on a date, is the row in force and where, read from the stored text and orders. Read-only, Sonnet, about 150k tokens and 30 minutes. Findings parked by owner for round 4.
  - (b) Drop it.
- **Recommendation: (a).** It was decided and owed, and round 4 is the last chance to feed its findings into the readers' plans.
- **Decided (Jason, 2026-12-01): (a), run now (section 8).**

## 8. The agent check (Decision 4)

One read-only pass (Sonnet, 119k tokens, 4 min) over 50 seeded switched rows (seed 1202, 41 laws, 97 periods; sample `scratchpad/agent-sample-1202.json`, not kept). Its verdict: 43 OK, 6 WRONG, 1 gap. Each WRONG was checked against the store in this session:

| Rows | Agent's finding | Checked | Reach in the round |
|---|---|---|---|
| 41, 47 (SI 2025/910 reg.22(f), SI 2025/100 reg.8(4)) | no territory in any period; the law extends UK | **Confirmed.** Every row of both laws has no extent; the register holds UK | **9,513 rows today with no territory, in 175 laws; 9,117 in laws whose register extent is held** |
| 26 (asp 2009/12 s.35C) | in force from 2009, but inserted 2020 | **Confirmed.** SSI 2009/341's "sections 33 to 43" is read as commencing s.35C and its children; the fold does not clip periods before the insertion | up to 3,692 provisions hold a commencement dated before their own whole insertion (an upper bound: a repeal and re-insertion is legitimate) |
| 19 (1991 c.59 s.45(7)) | the 2022 words inserted "for specified purposes", label in force | **Plausible.** The stored change is a partial words insertion; whether it makes the row partly in force is the fold's rule to state | 1 seen |
| 2, 37 (NISI 2006/3336) | partly in force with no start or order | **Not a fault.** The fold leaves in_force_from and commenced_by empty while partly in force (D1); the brief left that rule out | — |

**What it shows.** No gate, catalogue, checked row or golden case found the territory class: a null territory breaks no table rule, and the side by side compared with an old label that was null too. The first independent read of the labels found the round's largest open class in ten minutes. Both confirmed classes are parked for round 4 (frontmatter).

## Docs changed

- WORKFLOW: "After the second QQ round" (the target measured: a round in hours; Sources as a sweep; staleness before round 4; round 4's shape; the agent check).
- RULES `sources-fetch-failures-swept-each-step`: from round 4, step 1's wider fetch and each reader's sweep before its close; a fetch-only failure is the closing step's own.
- No DATA-ARCHITECTURE or GLOSSARY change: no table, flow or term is new.
- New PENDING session: `2026-12-01-round-four-sources-and-staleness.md` (Decisions 1 and 2's code, and #206's fetch).

## Action items (2026-12-01, after the close)

Issues: #214 (no territory, Extent reader), #215 (range commencement before insertion), #216 (partial words insertion), #217 (the step close and the Sources sweep), #218 (stamps), #219 (a round in hours). Docs: `session-start` (machine time, the round 4 rules, the Sources sweep todo), `session-close` 6b (fetch-only Sources failures are the closing step's own), WORKFLOW (round 4 prerequisites, the retrospective's hours measure and agent pass). The round 4 meta (PENDING) holds the "Before the round" list.
