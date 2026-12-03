---
session: 'Round 4: Making laws'
status: active
opened: '2026-12-03'
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md   # approved 2026-12-03
issue: 189
family: Round 4
step: Making laws
---

# Session: Round 4: Making laws (ACTIVE)

## Problem

This is step 0 of round 4, the final round: the 31 families in `ChangeVocabulary.Rounds` "Round 4", with 6,620 live UK laws. Of those, 436 hold LAT rows. Today's estimates mark 2,104 as making, and 1,702 of those have no rows. Each law is decided making or not from its own text, and the making laws get rows. The built size decides whether the round splits (Decision 3, about 2,000).

Jason (2026-12-03) asked to leave the step clean: no open action and no open bug of its own, with a code review of the diff at the end. He also put two things in the session: the round 4 meta's housekeeping, and #189 (`lat.reparse` tables in `public`).

## Todo

- ⬜ Measure: the session doc; the meta's housekeeping (devkit lines ticked, set active, the step row opened); the extended golden baseline; a read-only run on held text; a projected built size
- ⬜ Find: size the parked bugs: the EU entry-into-force reach in the round; every Welsh pair in the register and what refers to each uksi copy; #189's three callers
- ⬜ Fix, test first, in one batch: #189 (`Restore.copy!`, and the skip when no law has rows); the new standard forms from the held text; the Welsh retirement task as a dry run
- ⬜ Rebuild then fetch: the fetch of the bodies and Schedules not held (about 5,600; Jason's go; timed); two full runs, byte-identical; the decisions to Jason in the session doc (the no-verdict list, checked-law disagreements, EU entry-into-force laws, Welsh pairs, misfiled laws, not-making laws holding rows, and the split if the built size is over 2,000)
- ⬜ Settle: restore points; the apply of the verdicts and of the decided Welsh retirement (Jason's go); tell fractalaw
- ⬜ Rebuild then fetch: the parse of the making laws without rows (`lat.reparse --store only`; Jason's go; timed); the re-stamp of the parser-stale laws after a text diff; confirm 0 tables in `public`
- ⬜ Check: the code review of the step's diff (`sertantai:code-reviewer`), its findings fixed in one batch; the extended golden, `mix test`, Credo and the hooks; the step close (Jason's go)
- ⬜ Close: RULES section 0 and WORKFLOW; the meta's row; the index entries; #189 closed on Jason's go; the session close; the push on Jason's go

## Dependencies

- ✅ Round 4 meta "Before the round": all done (devkit sessions closed; runs in hours; "Round 4" in `ChangeVocabulary.Rounds`)
- ✅ Waste, Water and Climate: Making laws (`2026-11-17-waste-water-and-climate-making-laws.md`): the last use of the step

## Pass rule (fixed)

1. **Rule.** The rule is unit-tested by kind, including any new forms the round shows.
2. **Checked laws.** The classifier agrees with every checked law in the round. Each disagreement is decided by Jason, and the laws are added to the checked test.
3. **Accounted.** All 6,620 live UK laws are accounted for, and the no-verdict list is at most 10% or decided by Jason. Scanned prints are counted in it.
4. **Repeatable.** Two runs give a byte-identical CSV.
5. **Built size.** It is measured from the verdicts before any parse. Over about 2,000, Jason decides the split first.
6. **Rows.** Every making law has rows after the parse, or is named with a reason. Every parser-stale law is re-stamped after a text diff. Every not-making law that holds rows is decided by Jason.
7. **Parked bugs closed.**
   - Welsh pairs: retired, or a known limit Jason decides; all three entries closed.
   - EU entry-into-force: reach measured, the round's laws decided, the Making laws entry moved to the Commencement reader.
8. **#189.** A batch with no rows makes no table. A batch with rows makes a copy only in `restore`, never in `public`. Both are tested, and after the parse `public` holds 0 `lat_reparse_*` tables.
9. **Meta.** The devkit lines are ticked, the meta is active, and the step's row is filled with machine minutes apart from session time.
10. **Checks.** The extended golden has no failure outside todo 1's baseline. The architecture tests pass before any write. `mix test` has 0 failures. Format, compile, `credo-diff.sh` and `ash.codegen --check` are clean, and the hooks pass.
11. **Code review.** `sertantai:code-reviewer` reads the step's diff. Every finding is fixed with a test, or contested with evidence.
12. **Close.** `mix lat.step_close --family "Round 4" --step "Making laws"` passes. The parking list is empty apart from bugs owned by later round 4 steps, each sized in the index.

**The stop (back to Jason before any write):**
- the no-verdict list is over 10%;
- a new form reaches more than 50 laws;
- the built size is over 2,000;
- a fix needs another step's code beyond #189;
- the Welsh retirement reaches more than the pairs found;
- the session is still red after 1 day.

**Golden and fixtures.** The golden 27 and the extended 23 are frozen, and so are the earlier rounds' checked laws.

**Out of scope.**
- Every other step's code, above all `commencement/` (`@cif`, the Commencement reader's).
- The Australian laws.
- The 50 QQ laws with no family.
- Fetching feeds (the Sources step's).

The Sources sweep does not apply: Making laws comes before Sources.

## Parked bugs read in (step Making laws)

1. `eu-enter-into-force` (68 laws, 106 rows, 2 verdicts). Its fix belongs to the Commencement reader (Waste, Water and Climate Decision 2b). Here: its reach in the round is measured, each law is decided by reading, and the Making laws entry is moved.
2. `welsh-si-held-as-uksi-and-wsi` (11 pairs), with the Register's `welsh-si-held-under-uk-name` and `welsh-si-two-register-records`.
3. #189 (LAT parser, by Jason's say): `lat.reparse` writes tables into `public`. The open entries from Maritime, EP and Fire and OH&S are closed with it.

## Parking list

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
