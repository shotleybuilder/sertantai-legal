# Plan: Round 4: Making laws

**Type:** step session (LAT Change Pipeline step 0). **Title:** "Round 4: Making laws". **File:** `.claude/sessions/lat-change-pipeline/2026-12-03-round-4-making-laws.md`. **Version:** none; legal is `roadmap=none`. **Issues:** #189 (Jason: in this session).

## Context

Round 4 is the last round: the 31 families in `ChangeVocabulary.Rounds` "Round 4". Every item in the meta's "Before the round" list is done. Jason wants this step left clean: no open action, no open bug of its own, and a code review of its diff at the end. He has put two things in it besides the step: the round 4 meta session's housekeeping, and #189.

**Read-only measure (2026-12-03):**
- The round has 6,620 live UK laws.
- 436 of them hold LAT rows.
- 2,104 are making by today's estimate, and 1,702 of those have no rows.

So the built size could reach about 2,100, near Decision 3's split line of about 2,000. The text verdicts decide the real figure.

## Parked for this step

1. **`eu-enter-into-force`.** EU "shall enter into force" isn't read as commencement wording. It affects 68 laws and 106 rows, and 2 verdicts would move. The index lists it under Making laws (Fire and OH&S commencement reader), but Waste, Water and Climate Decision 2b gave the fix (`@cif`) to the Commencement reader. That fix is a bird's nest here, because LabelVersion hashes `commencement/` and any change there stales every label.
   - **Plan:** measure its reach in the round, and decide each affected law by reading, as last round did (reviews).
   - Close the Making laws entry as `moved` to the Commencement reader, where round 4's Commencement reader step closes it.
2. **`welsh-si-held-as-uksi-and-wsi`.** 11 Welsh SIs are held twice, as uksi and as wsi, each with its own rows. Two related Register entries are open: `welsh-si-held-under-uk-name` and `welsh-si-two-register-records`.
   - **Plan:** find every pair in the register, and what refers to each uksi copy (rows, changes, labels, edges; compliance reads the register).
   - Retire the uksi duplicates through a dry-run task. Jason decides the retirement, then it is applied on his go with a restore point.
   - Close all three entries.
3. **#189 (LAT parser, by Jason's say).** `lat.reparse` writes `lat_reparse_<tag>` and `_cm` into `public`, even for a batch with no rows. No code reads them back (`LatReparse.snapshot!/2`).
   - **Plan, test first:**
     - skip the copy when no law in the batch has rows;
     - otherwise copy through `SertantaiLegal.Restore.copy!/4` into the `restore` schema. That is the same fix the other snapshot-before-apply tasks got.
   - The callers are `mix lat.reparse`, `live.application` and `lat_admin_controller`.
   - Mark the three open LAT parser entries (Maritime, EP, Fire and OH&S) fixed, and close #189 on Jason's go.

## Aim

Every live law in round 4 is decided making or not from its own text, and every making law has LAT rows (AIMS `binds-on-date`). The step leaves no open action and no open bug of its own.

## Inputs and outputs

**Read:**
- `legal_register` (`uk_lrt`);
- the CLML store;
- `legal_articles`.

**Written, each on Jason's go:**
- the verdicts (`Making.record`);
- `data/reports/making-laws/round-4.csv`;
- the fetched bodies and Schedules;
- LAT rows from the parse;
- the Welsh retirement;
- restore points (NAS `--tables … --tag`, plus `restore` schema copies).

**Cross-service:**
- compliance reads `legal_register` and `legal_articles`, so the new rows and the retirement reach it by the delta sync later;
- fractalaw is told of the newly parsed laws for taxa enrichment.

## Scope

**In:**
- `lat.making_laws` and `making_laws*` (new standard forms the round shows);
- `making_laws_checked_test.exs` (the round's checked laws added);
- `LatReparse` and `lat.reparse` (#189);
- a Welsh-pair retirement task;
- the meta session.

**Out:**
- every other step's code. Above all `commencement/` (`@cif`, the Commencement reader's; it stales every label).
- the 124 Australian laws;
- the 50 QQ laws with no family, because no round can take them (Register);
- fetching feeds, which is the Sources step's.

**Sources sweep:** it does not apply here. Making laws comes before Sources, and the meta sets the sweep for the readers.

## Pass rule (fixed)

1. **Rule.** The rule is unit-tested by kind, including any new forms the round shows.
2. **Checked laws.** The classifier agrees with every checked law in the round. Each disagreement is decided by Jason, and the laws are added to the checked test.
3. **Accounted.** All 6,620 live UK laws are accounted for, and the no-verdict list is at most 10% or decided by Jason. Scanned prints with no text upstream are counted in it.
4. **Repeatable.** Two runs give a byte-identical CSV.
5. **Built size.** It is measured from the verdicts before any parse. Over about 2,000, Jason decides the split first.
6. **Rows.** Every making law has rows after the parse, or is named with a reason. Every parser-stale law in the round is re-stamped after a text diff. Every not-making law that holds rows is decided by Jason, not parked.
7. **Parked bugs closed.**
   - Welsh pairs: retired, or a known limit Jason decides; all three entries closed.
   - EU entry-into-force: reach measured, the round's laws decided, the Making laws entry moved.
8. **#189.**
   - A batch with no rows makes no table.
   - A batch with rows makes a copy only in `restore`, never in `public`.
   - Both are tested.
   - After the parse, `public` holds 0 `lat_reparse_*` tables.
9. **Meta.** The devkit lines are ticked, the meta is active, and the step's row is filled with machine minutes apart from session time.
10. **Checks.**
    - The extended golden has no failure outside todo 1's baseline.
    - The architecture tests pass before any write.
    - `mix test` has 0 failures.
    - Format, `compile --warnings-as-errors`, `credo-diff.sh` and `ash.codegen --check` are clean, and the hooks pass.
11. **Code review.** `sertantai:code-reviewer` reads the step's diff. Every finding is fixed with a test, or contested with evidence. None is left open.
12. **Close.** `mix lat.step_close --family "Round 4" --step "Making laws"` passes. The parking list is empty at close, apart from bugs owned by later round 4 steps, each sized in the index under its step.

**The stop (back to Jason before any write):**
- the no-verdict list is over 10%;
- a new form reaches more than 50 laws;
- the built size is over 2,000;
- a fix needs another step's code beyond #189;
- the Welsh retirement reaches more than the pairs found;
- the session is still red after 1 day.

**Golden and fixtures.** The golden 27 and the extended 23 are frozen, and so are the earlier rounds' checked laws.

## Todos

1. **Measure:**
   - the session doc;
   - the meta's housekeeping (devkit lines ticked, set active, the step row opened);
   - the extended golden baseline;
   - a read-only run on held text;
   - a projected built size.
2. **Find:** size the parked bugs:
   - the EU entry-into-force reach in the round;
   - every Welsh pair in the register and what refers to each uksi copy;
   - #189's three callers.
3. **Fix, test first, in one batch:**
   - #189 (`Restore.copy!`, and the skip when no law has rows);
   - the new standard forms from the held text;
   - the Welsh retirement task as a dry run.
4. **Rebuild then fetch:**
   - the fetch of the bodies and Schedules not held (about 5,600; Jason's go; timed);
   - two full runs, byte-identical;
   - the decisions to Jason in the session doc: the no-verdict list, checked-law disagreements, EU entry-into-force laws, Welsh pairs, misfiled laws, not-making laws holding rows, and the split if the built size is over 2,000.
5. **Settle:**
   - restore points;
   - the apply of the verdicts and of the decided Welsh retirement (Jason's go);
   - tell fractalaw.
6. **Rebuild then fetch:**
   - the parse of the making laws without rows (`lat.reparse --store only`; Jason's go; timed);
   - the re-stamp of the parser-stale laws after a text diff;
   - confirm 0 tables in `public`.
7. **Check:**
   - the code review of the step's diff (`sertantai:code-reviewer`), its findings fixed in one batch;
   - the extended golden, `mix test`, Credo and the hooks;
   - the step close (Jason's go).
8. **Close:**
   - RULES section 0 and WORKFLOW;
   - the meta's row;
   - the index entries;
   - #189 closed on Jason's go;
   - the session close;
   - the push on Jason's go.

## Agents

- `sertantai:summariser` (Haiku) for long run output.
- `sertantai:code-reviewer` (Fable) on the step's diff, which Jason asked for; approving this plan is the go for that call.
- No fixer, and no agent QA.

## Runs that write (each needs Jason's go; approving the plan does not give it)

- The fetch (hours, timed).
- Restore points, then the verdict apply.
- The Welsh retirement.
- The parse and the re-stamp.
- `lat.step_close` (read-only, but long).
- Closing #189.
- The push.

## Time box

1 day of session time (round 4 rule). Machine time (fetch, runs, parse, step close) is recorded apart in the meta's row.

## Verification

- Targeted tests:
  - `making_laws_test`;
  - `making_laws_checked_test`;
  - `lat_reparse_test`, with new cases: no rows means no table; rows means a `restore.` copy, none in `public`;
  - the Welsh task's dry-run test.
- The full `mix test`.
- The extended golden, diffed against the baseline.
- Two `lat.making_laws` runs compared with `cmp`.
- A `pg_tables` query showing 0 `lat_reparse%` tables.
- `session_index.py --check`.
- `lat.step_close` PASS.
