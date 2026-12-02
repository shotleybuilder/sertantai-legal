# Plan: Round 4 readiness: Sources sweep and staleness

**Type:** feature. **Session:** resume the pending `.claude/sessions/lat-change-pipeline/2026-12-01-round-four-sources-and-staleness.md`. **Version:** none, because legal is `roadmap=none`. This is groundwork before round 4, from the Waste, Water and Climate retrospective, Decisions 1 and 2. **Issues:** #217, #201, #218, #206.

## Context

The retrospective decided that these land before round 4.

- **Sources failures passed on as inherited.** Six step closes passed Sources failures on as "inherited". `Gate.Step.line/1` (`change_vocabulary/gate/step.ex:55`) prints "owned by the Sources step", and `StepBugs.inherited?/2` (`gate/step_bugs.ex:192`) files any other step's failure as inherited. The `Step` struct has a count but no kind, so a fetch-only failure looks the same as a code fault.
- **Schedules needed only on the backlog.** `Sources.needs/2` (`scraper/sources.ex:79`) needs an amending law's Schedules only on the feed's backlog (gap B). As a result, 14,003 Schedule-made changes went unread. They were fetched by hand on 2026-11-27, and the parked bug `amending-schedules-not-needed` is still open.
- **Freshness by the calendar.** `Sources.stale?/4` (`sources.ex:189`) falls back to "older than 30 days". Feeds are judged by age only (`feed_status/3`). Documents not in the register (amending laws, orders) are judged by age only.
- **Stamps.** Reach is already exact at file level for every stamp: `stage_split_test`, `version_coverage_test` and the read-stamp tests check this with `test/support/module_reach.ex`. The waste comes from `SourceVersion` (`scraper/source_version.ex`) hashing each file's whole text:
  - a type-only edit in `law_start.ex` stales every build;
  - `KnownLimits` lists its files in code (`known_limits.ex:23`), and that code is in `FoldVersion`, so registering a family's list refolds all 527 switched laws;
  - a doc or type edit to the shared `amending_law/doc.ex` stales the commencement and extent reads too. `text.ex` is already out of `Clause` and Extent; in `Orders` it is a real call.
- **#206:** 19 Waste, Water and Climate sources are not held or are stale. The Extent reader's 9 no-bound groups wait on that fetch.

## Your decisions (2026-12-02)

1. **Code hash for all pipeline stamps.** Stamps hash the code alone (the quoted AST with `@doc`, `@moduledoc`, `@spec`, `@type`, `@typep`, `@opaque` and line metadata stripped) for:
   - the build (`ChangeVocabulary.Version`);
   - `FoldVersion`;
   - the reader stamps: the Commencement read versions, the Extent read versions, the Amending-law `ReaderVersion` and `CatalogueVersion`, the feed and markup catalogue versions, and `FeedVersion`.

   `ParserVersion` and `LabelVersion` keep whole-text hashing, so there is no LAT reparse. One re-read, rebuild and refold moves the stamps, and the digests prove no output moves.
2. **No clock.** A register law's copy is stale only when the register's `md_dct_valid_date` moves past the date stamped at fetch, or past the copy's own `dct:valid`. For documents the register doesn't hold (amending laws, orders, their feeds), a held copy is fresh; the monthly cycle refreshes them. A register law's feed is judged by the register's change counts, which `report/3` already checks.

## Scope

**In:**
- `scraper/sources.ex`, `sources/held.ex` and `mix lat.sources` (needs; freshness; a `--stamp` backfill of the meta files);
- `legislation_gov_uk/clml_store.ex` (a `register_valid` meta field written at fetch);
- `change_vocabulary/gate/step.ex`, `gate/step_bugs.ex` and `mix lat.step_close`;
- `scraper/source_version.ex` (a `hash: :code` option) and each pipeline stamp listed above;
- `change_vocabulary/known_limits.ex` (its files found by glob at run time);
- their tests;
- RULES (freshness, and the sweep rule's code); WORKFLOW;
- the round-4 meta's "Before the round" tick.

**Out:**
- any reader's, Merge's, Evidence's or the fold's logic;
- `ParserVersion` and `LabelVersion`;
- function-level reach;
- #214, #215, #216, #219/#191 (the meta session's other items);
- the other parked Sources bugs not named here (PDF-only repealing schedules, consolidations, NI orders not held, Welsh SIs held under uksi). These are round-4 Sources-step items.

**Cross-repo:** none. Compliance reads no stamp. Fractalaw: none, because labels don't move.

## Parked bugs this closes

- **Sources:**
  - `amending-schedules-not-needed` (2026-11-27);
  - the 30-day calendar bug (2026-11-18);
  - the 19 not held (2026-11-26, #206);
  - the SI 2019/473 Schedules (2026-11-29);
  - 2010 c.4's Schedules (2026-11-27). The widened needs plus the fetch should cover this; if they don't, it stays open with a reason.
- **Commencement reader:** the shared readers in the reader versions (2026-11-26). Doc, type and comment edits no longer stale. A logic edit to `doc.ex` is a real dependency and stays one, so the bug is marked fixed with that note.

## Pass rule (fixed)

1. **Step close.** A Sources failure made only of not-fetched, incomplete or stale documents prints as the closing step's own: "fetch before this close: `mix lat.sources --family F --fetch`". `StepBugs` lists it under this step's open items, not as inherited. A Sources code fault still names Sources. The tests show both.
2. **Needs.** `needs/2` needs every amending law's body, Schedules and introduction, and every amending Act's feed, under the category `:amending`. A unit test shows each. A dry run on Waste, Water and Climate records the needs before and after.
3. **Freshness.** `stale?` uses no clock. Unit tests cover:
   - a register law stamped and then revised (stale);
   - a register law unrevised for a year (fresh);
   - a non-register document held a year (fresh);
   - a feed held a year (fresh).

   `--stamp` backfills `register_valid` only where the register's date is on or before the copy's `fetched_at`.
4. **Stamps.**
   - The code hash gives the same digest across a doc, spec, type, comment or whitespace edit, and a different one for a body edit (tests).
   - Adding a known-limits file moves no stamp.
   - Every architecture reach test still passes: reach exact, and every stamp fresh.
5. **No output moves.** After the re-read, rebuild and refold under the new stamps:
   - the `lat.changes_digest --built` files are byte-identical, before and after;
   - the refold changes 0 label rows;
   - `mix lat.stale --strict` shows 0 stale.
6. **#206.** After the fetch, `mix lat.sources --family "Waste, Water and Climate"` prints PASS, and the Extent reader's gate is re-run on the family with the 9 groups recorded.
7. **Checks.**
   - `mix test` (default) passes;
   - `compile --warnings-as-errors`, format and `credo-diff.sh` are clean;
   - `ash.codegen --check` is clean, with no migration;
   - hooks pass, nothing staged, no `--no-verify`.

**The stop:**
- the digests or refold differ (a stamp change moved output);
- the widened needs add more than about 1,500 documents to fetch for Waste, Water and Climate (I bring the count to you first);
- a migration is needed;
- still red after about 1 day.

## Todos (feature)

1. **Build:** resume the session doc (active, with this plan, todos re-homed).
2. **Build, test first:** the step close owns fetch-only Sources failures (`Step` gains a kind; `lat.sources` sets it; `Step.line`, `StepBugs`, and the tests that held the old wording) (#217).
3. **Build, test first:** `needs/2` widened (`:amending`: body, Schedules, introduction; the Act's feed). Dry-run counts on Waste, Water and Climate (#217).
4. **Build, test first:** freshness with no clock: `register_valid` stamped at fetch, `stale?` and `feed_status` without age, and the `--stamp` backfill (on your go, because it writes meta files) (#201).
5. **Build, test first:** the `SourceVersion` code hash for the pipeline stamps, and `KnownLimits` by glob. Reach tests green (#218).
6. **Verify:** take the digests before. Re-read, rebuild and refold under the new stamps (your go, with a restore point of the tables they write). Compare the digests, the refold count and `lat.stale` (#218).
7. **Build:** the Waste, Water and Climate fetch (your go), then the Sources gate and the Extent reader's gate re-run, with the 9 recorded (#206).
8. **Close:** RULES and WORKFLOW lines, the parked bugs marked fixed, the round-4 meta's line ticked, the issues closed, and the push (your go).

## Agents

`sertantai:summariser` (Haiku) for long run output, if needed. No others.

## Runs that write (each needs your go)

- the `--stamp` meta backfill (store files);
- the restore point (`nas-backup.sh --tables … --tag`), then the re-read, rebuild and refold (about 45 min of machine time, under systemd-run MemoryMax);
- the Waste, Water and Climate fetch from legislation.gov.uk (count shown first);
- closing #217, #201, #218 and #206;
- the push.

## Time box

1 day of session time. Machine time is about 1 hour, recorded apart.
