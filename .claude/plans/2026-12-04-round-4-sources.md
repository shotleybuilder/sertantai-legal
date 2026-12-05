# Plan: Round 4: Sources — re-plan for Decision 3 (trust the feed from 2002)

**Session:** `.claude/sessions/lat-change-pipeline/2026-12-04-round-4-sources.md` (ACTIVE). This is plan 2. It replaces todos 5–8 and pass item 2. Todos 1–4 stay as done.

## Context

Fetch round 1 fetched 1,523 documents. The build that followed named more amending laws, so the gate's needs went from 3,904 to 7,220, with 2,160 failing (`round-4-1.txt`). Every failure is for one of QQ's 199 laws, so this is not a cascade.

Jason (2026-12-04), Decision 3: trust legislation.gov.uk's feed for amending laws made from 2002, and cut the territory documents for them. He chose "Cut territory only":
- a seeded sample of their texts per family is fetched instead, to improve the readers;
- the dates and backlog needs stay for every year, because they fill gaps the feed itself leaves;
- every document needed for laws before 2002 is still fetched.

**What the cut costs, from RULES §7.** Extent is bounded by the feed's own effect extent first (`legislation-gov-uk-over-the-law-where-they-differ`). So the amending law's extent clause decides only where the feed is silent, or as a ceiling. Its application clause is lost for those laws. The Amending-law reader no longer reads a not-yet-held post-2002 amending law: its changes come from the feed and markup, derived. Bodies already held (2,284) are still read.

## The rule (one change in `Sources.needs/2`)

An amending law **made from 2002** is *feed-trusted* where none of the law's changes by it falls in a feed gap (`:a` undated, or `:b` unrecorded). For a feed-trusted law, the gate does not need:
- `:amending` `{law, :body}` and `{law, :schedules}`. Its Act `:feed` stays, as the dates source.
- `:introduction`, and the `:enabling_parent` that follows from it.

A post-2002 amending law that **does** have a gap change keeps its body, because an SI dates itself in its body (moduledoc item 4) and gap B's instruction is in its text.

**Year:** from the law name (`UK_<type>_<year>_<n>`).

**The cut, measured on `round-4-1.txt` before the gap condition:**

| Need | Documents |
|---|---|
| bodies | 507 |
| Schedules | 122 |
| introductions | 534 |
| enabling parents | 3 |
| **At most** | **1,166 of 2,160** |

The gap condition keeps some back; the real figure is measured at todo 6.

**A new need, `:sample`.** Per family of the round's laws, a seeded sample of up to 5 feed-trusted amending laws: their body, their Schedules where one makes a change, and an SI's introduction. A law already held counts toward the 5. The seed is fixed in code. A law's family is its `legal_register.family`, and laws with none count as "(none)". It is for the reader work after the round (parking list); the gate holds it so the texts are kept.

## Files

- `backend/lib/sertantai_legal/scraper/sources.ex`:
  - `needs/2` filters amenders through `feed_trusted?/2` (pure: law, gaps);
  - the moduledoc gains item 7 (`:sample`) and the 2002 rule;
  - `@order` adds `:sample`;
  - `sample/3` is pure (amenders by family, held set, seed).
- `backend/lib/mix/tasks/lat.sources.ex`: passes each law's family and the round's sample into `needs`.
- `backend/lib/sertantai_legal/scraper/sources/held.ex`: adds the family to `law/1`.
- `backend/test/sertantai_legal/scraper/sources/sources_test.exs` (test first):
  - a post-2002 SI with no gap change needs no body or introduction;
  - with a gap-A change, it keeps its body;
  - a 2001 SI keeps everything;
  - an Act's feed stays;
  - the sample is seeded, repeatable, holds at most 5 per family, and counts held laws first.
- `docs/lat-change-pipeline/RULES.md`: a new rule in §7, `feed-trusted-from-2002` (what is cut, why, the derived tier, Decision 3), and a pointer added to `sources-fetch-failures-swept-each-step`.
- `docs/lat-change-pipeline/WORKFLOW.md`: the Sources step note.
- The session doc: Decision 3 marked decided, plan 2 and the new todos.

**Out:**
- every reader's and the fold's code;
- the label tiers, which already go derived when the feed sets a field;
- the reader improvement from the sample (parking list, owned by the Amending-law reader, after the round);
- the 111 inherited stale builds (todo 7, unchanged).

## Pass rule (item 2 reworded; the rest unchanged)

2. **Held:** every needed document under the 2002 rule is held, or absent with a reason (no XML upstream, a 404, or a named known limit). The gate prints 0 failures. The sample is held for every family.

**The stop is unchanged:**
- over 3,000 documents in a fetch round;
- over 5 fetch rounds;
- a register difference that changes a live status;
- another step's code needed;
- red after 1 day.

**Frozen:** golden 27, extended 23, the checked rows.

## Todos (replacing 5–8)

5. ⬜ **Fix, test first:** the 2002 rule and `:sample` in `Sources` (targeted tests, Credo, format). Commit the code alone. RULES and WORKFLOW go in a second commit.
6. ⬜ **Measure:** the gate with no fetch (about 10 min), to get the failure count under the rule, by category and year. The result goes in the session.
7. ⬜ **Rebuild then fetch, round 2 and later (Jason's go each fetch):**
   - fetch the failures (about 1,000, roughly 1½ h at round 1's rate);
   - restore point `sources-round-4-build-2`;
   - build the 199 (5 min);
   - the gate;
   - repeat until 0 failures, or the stop;
   - then the register differences dry run → Jason → restore point → re-scrape.
8. ⬜ **Settle, Check and close** (as todos 6–8 were):
   - the 111 stale builds;
   - known limits for rows 4, 5, 7, 8 and 9 into RULES (Jason);
   - two identical gate runs;
   - `mix test`, Credo, format and codegen;
   - extended golden;
   - step close (Jason's go);
   - the meta row and session close;
   - push on Jason's go.

## Runs that write (each needs Jason's go)

- each fetch round;
- each restore point and build;
- the re-scrape;
- the step close;
- the push.

## Time box

The step's 1 day is unchanged. Machine time so far: 2 h 14 min (fetch 1 h 59 min, build 4¾ min, gate 9½ min).

## Verification

- `mix test test/sertantai_legal/scraper/sources`.
- The gate before and after the rule, compared by category and year against the split in Decision 3.
- `mix lat.sources --family "Round 4" --all` run twice and compared with `cmp`.
