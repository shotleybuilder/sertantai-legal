---
session: 'Round 4 readiness: Sources sweep and staleness'
status: pending
opened: '2026-12-01'
---

# Session: Round 4 readiness: Sources sweep and staleness (PENDING)

## Problem

The Waste, Water and Climate retrospective (Decisions 1 and 2, Jason 2026-12-01) decided changes to land before round 4. In that round, six step closes passed Sources failures (19–27) on as "inherited", though RULES `sources-fetch-failures-swept-each-step` says sweep them. Version stamps for the later steps still stale whole rounds, and Sources' 30-day freshness rule moves the gate by the calendar.

## Todo

- ⬜ (#217) Sources step 1 needs: every amending law's body, Schedules, feed and introduction the round's laws name, not only the backlog (`Sources.needs/2`; the parked `:backlog` bug, 14,003 Schedule-made changes)
- ⬜ (#217) `lat.step_close`: a fetch-only Sources failure is named the closing step's own (not "owned by the Sources step"); the step-session plan template gains the sweep as the last todo before the close
- ⬜ (#201) Sources freshness: a held copy stays fresh until legislation.gov.uk shows a change (validity or feed date), not for 30 days (the parked calendar bug)
- ⬜ (#218) Merge, Evidence, Label fold and build stamps narrowed to static reach, as the Commencement, Extent and Amending-law readers' were; digests prove no output moves
- ⬜ (#218) Shared amending-law readers (`amending_law/text.ex`, `doc.ex`) out of the commencement and extent versions (the parked Commencement reader bug)
- ⬜ #206: the round's Sources fetch (on Jason's go), and the Extent reader's 9 re-checked after it

## Dependencies

- ✅ Waste, Water and Climate: Retrospective (Decisions 1 and 2)
