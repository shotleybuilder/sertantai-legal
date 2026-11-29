---
session: 'Waste, Water and Climate: Merge retrospective'
status: closed
opened: 2026-11-29
closed: 2026-11-29
outcome: success
family: Waste, Water and Climate (round)
step: Merge
issue: 210
summary: >
  A look back at the round's Merge step (one day, three rebuilds, four decisions) and a code review of its Merge code: 10 findings checked against the code, 8 confirmed or plausible, 1 rejected, none reaching a name written this step.
  Jason took all ten actions (seven code, three procedure) into one issue, #210, labelled step:merge.
decisions:
  - what: "All ten actions go in one issue (#210, step:merge)"
    why: "Jason 2026-11-29: All ten (Recommended); every action is Merge's own code or the step's procedure"
    result: "#210 with A1-A10, each with its size and source"
  - what: The review's latent rule faults were measured before being sized
    why: "a fault in the gate's naming rules matters only if it gave a wrong name; the dry-run dumps hold every change the names came from"
    result: "0 of the unjoined and 'names no amending provision' changes lacked law text; no name to revisit"
metrics:
  step: { hours: 6.25, rebuilds: 3, rebuild_minutes: [18, 9, 12], decisions: 4, names: 426, by_shape: 385, by_hand: 41, commits: 6 }
  code_review: { findings: 10, confirmed: 7, plausible: 1, rejected: 1, minor: 1 }
lessons:
  - title: "A preview of one step's output cannot see a check that reads what it drops"
    detail: "MergePreview diffed Merge's keys and aliases; the third rebuild came from the commencement check reading a feed record Decision 1 dropped. Pre-flight the step close's cheap checks on the previewed laws (#210 A7)."
    tag: tooling
  - title: "Measure a review's finding on the run's own dumps before sizing it"
    detail: "Two rule faults in MergeReview looked able to give false names; the --dump files showed no change of that shape in any family, so the fix is a latent guard, not a re-review of 426 names."
    tag: tooling
  - title: "Never call a file another lane's without an active session in that lane"
    detail: "Two earlier steps' uncommitted files were left out of every commit as 'the other lane's'; grep -rl '^status: active' showed only the round's meta session, in this lane (#210 A10)."
    tag: tooling
bugs: []
artifacts:
  - .claude/sessions/lat-change-pipeline/2026-11-29-merge-retrospective.md
depends_on:
  - 2026-11-29-waste-water-and-climate-merge
enables:
  - "#210: the Merge retrospective's actions"
  - "Waste, Water and Climate: Evidence"
---

# Session: Waste, Water and Climate: Merge retrospective (CLOSED)

## Problem

The round's Merge step closed partial on 2026-11-29 (`2026-11-29-waste-water-and-climate-merge.md`, commits `23a9163f` to `bf782c17`): four decisions, three rebuilds, 426 gate names, and one step-close failure of the step's own making (the proven feed errors). Before the Evidence step, look back at how it ran, review the step's code, and raise the actions as one GitHub issue (label `step:merge`).

## Todo

- ✅ How the step ran: time, rebuilds, decisions, what went wrong and what worked (from the session, commits and logs)
- ✅ Code review of the step's Merge code (`11db75af..cca55f46`, lib and tests), findings verified against the code
- ✅ Actions: each with its owner and size; Jason decides which go in
- ✅ One GitHub issue with the actions, label `step:merge`: #210 (all ten, Jason 2026-11-29)
- ✅ Close: frontmatter, the round meta, the index

## Dependencies

- ✅ `2026-11-29-waste-water-and-climate-merge.md` closed (bf782c17)

## How the step ran (todo 1)

- **Time:** one day, plan 08:40 to close 15:00 (about 6¼ hours), against a 1½-day box. Six commits, about 1,600 lines in lib and tests (`MergeReview` 400 lines new).
- **Rebuilds:** three of the five families, 18, 9 and 12 minutes, each after a restore point, none failed.
  - The 1st after Decisions 1 and 3.
  - The 2nd after Decision 4, a class the name dry run found only after the 1st rebuild.
  - The 3rd after the step's own fault: Decision 1's first form dropped the feed's record on a proven error's row, and the step close's commencement check (416 stale entries) caught it. The in-memory preview compared Merge's output only, so it could not see a check that reads the dropped record.
- **Decisions:** four, all taken as recommended except Decision 1. There I recommended the narrow (b) against RULES `feed-differences-are-patterns-by-feed-coverage`, which already said the feed comes first. Jason chose the rule as written.
- **What worked:**
  - The gate review in code: `MergeReview` checks the shapes, `propose/3` names 385 of 426 groups by rule, and 41 were read by hand.
  - The invisible-split scan, as a gate item.
  - A preview in memory before every write (`merge_check --preview`).
  - No agent was used in the step.
- **What went wrong:**
  - The third rebuild (above).
  - My early probe scripts were Python, until Jason's "why not have an exs that persists".
  - At the close I called the round's meta session and the yardstick figures "the other lane's" without checking. There was no other lane. They were earlier steps' uncommitted files, and they stayed out of every commit until Jason asked (`53ee94a2`).
  - A slip in a question: I called commit `cca55f46` "a37d…".

## Code review (todo 2)

`/code-review medium` on `11db75af..cca55f46` (lib and tests) returned 10 findings. Each was checked against the code. Where a finding bears on names written this step, it was measured on the dry-run dumps (`*-2.json`, the unnamed groups the names came from).

| # | Finding | Verdict | Reach this step |
|---|---|---|---|
| 1 | `MergeReview` rule "unjoined" passes a change with no law-text record (`naming` 0 when it has no law-text refs) | Confirmed, latent | 0: every unjoined change in the five families had law text |
| 2 | "legislation.gov.uk names no amending provision" accepts `named: nil`, which also means "no law-text record" | Confirmed, latent | 0: all 71 such changes had law text |
| 3 | `naming` counts changes beside the record, while `Partner.choose` counts events (`Candidates.event`); one effect placed on a row and its parent counts 2 ("several") | Plausible | not measured |
| 4 | The review's ref matching (`in`, its own `within?`/`prefix?`) is not `Partner`'s (`canonical/1`: art./reg./rule → p.; `chain/1`), so the review can disagree with the rule it audits | Confirmed | Mostly safe: a mismatch sends the group to hand reading. The unsafe side is the invisible-split scan missing a pair |
| 5 | `OwnCommencement.feed_first/3` keeps only the giving-way record's key as an alias; its own aliases and its claims (commenced_by, partial, extent) are dropped | Confirmed (aliases); the claims are a design question | the 461 records that gave way; their aliases not counted |
| 6 | The `dropped` check reads aliases only | Rejected: a change's aliases carry its own key (`merge.ex` 57, 122) | none |
| 7 | `Primary.feed_errors/1` re-reads and decodes the register once a law, by a backend-relative path, beside `Commencement.FeedErrors`, the module that owns the file | Confirmed | build time only; two readers of one file |
| 8 | `feed_errors.json` is in the build-wide `Version`, so one new entry stales every built law in every family | Confirmed | none yet. The next register entry would stale the corpus. Against "stamps that follow what changed" (Commencement reader retrospective) |
| 9 | `MergePreview` diffs keys and aliases only: a fix that changes a change's claims and not its aliases previews as no change | Confirmed | Decisions 1, 3 and 4 all moved aliases, so they showed. The third rebuild's fault (a check downstream) was outside any Merge diff |
| 10 | `feed_first` scans every record giving way for each change (changes × records giving way) | Confirmed, minor | small per law |

## Actions (todo 3, for Jason)

All are Merge's own code or the step's procedure, so they can go in one issue labelled `step:merge`. Each code item is TDD; none needs a rebuild except A5 and A6, which move build output.

| # | Action | From | Size |
|---|---|---|---|
| A1 | The review's rules "unjoined" and "names no amending provision" require a law-text record (and `named` tells "no law text" from "the feed names nothing") | review 1, 2 | small; no name changes |
| A2 | `naming` counts events as `Partner` does | review 3 | small |
| A3 | The review uses `Partner`'s ref matching (`canonical`, `chain`, `key_refs`) instead of its own | review 4 | small; may name a few hand-read groups by shape next round |
| A4 | `Primary.feed_errors/1` reads through `Commencement.FeedErrors`, once a build, not once a law | review 7 | small |
| A5 | The proven feed errors become a per-law build input (`Store.Inputs`), not part of the build-wide version | review 8 | medium; the stamp moves once, so the next build is a full one |
| A6 | `feed_first` carries the giving-way record's aliases; whether its other claims (commenced_by, extent) are kept is decided with Evidence | review 5, 10 | small, then a preview; the claims question is Evidence's |
| A7 | `MergePreview` diffs claims as well as aliases; the pre-flight before a Merge rebuild runs the step close's cheap checks (the commencement check's feed errors) on the previewed laws | review 9; the third rebuild | small–medium |
| A8 | WORKFLOW §7 and the merge-check skill: the names' dry run (`--dump`, `propose/3`) runs in Find, from the stored builds, before the first fix, so every fix class is found before one rebuild | the second rebuild | docs |
| A9 | Decisions: when a recommendation goes against a RULES rule, the rule is quoted beside it (`session-start`, step session, Decisions) | Decision 1 | docs |
| A10 | `session-close`: before the commits, every modified or untracked file is placed by its session's frontmatter. A file is "another lane's" only if an active session in another lane holds it, never by guess | the meta-session slip | docs |

Left as it is: the parked `exact-name-build-order` (Merge, 2 changes) stays open with its size.

**Docs changed:** none. The three procedure actions (A8–A10) are #210's, done when it is worked. No rule was decided.
