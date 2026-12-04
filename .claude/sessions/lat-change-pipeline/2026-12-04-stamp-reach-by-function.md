---
session: 'Round 4 readiness: stamp reach by function'
type: feature
status: closed
opened: '2026-12-04'
closed: '2026-12-04'
outcome: success
plan: .claude/plans/2026-12-04-stamp-reach-by-function.md   # approved 2026-12-04 (after the plan review)

summary: >
  The 16 LAT Change Pipeline stamps now hash only the functions their stage
  runs (hash: :reach, read from compiled BEAM), and ParserVersion holds
  sweet_xml and jason's lock entries instead of all of mix.lock. A one-off
  restamp translated what provably named the same code (parses stale 1,442 →
  361, none newly stale); the builds and readings staled by #219 and Making
  laws stay stale for one re-run each (Decision 3, A).

decisions:
  - what: Reach is read from compiled BEAM debug info, not source
    why: the compiler resolves imports, aliases, defaults, structs and compile-time attributes, settling the plan review's construct list
    result: 15 reach unit tests by construct; no dynamic call in any of the 16 stamps
  - what: legacy/0 dropped; lat.restamp works the old values out from git at the base revision 930f9bae
    why: a stamp's own file is in its list, so moving its use options changes its :code digest
    result: the method reproduces stored values exactly (ad5f5dc7e290 at 321604f3; 9eadc72a747c at 15f092d2)
  - what: Already-stale stamps are left stale (Decision 3, A)
    why: one re-run per stage costs minutes; retroactive clearing needs worktree compiles and new one-use code
    result: 1,250 builds, the folds and readings re-run once in round 4; reach stops these cascades from now on
  - what: LabelVersion (the old label path) is translated by text too
    why: its :text list holds five reach stamps' modules; moving their options staled QQ's 199 labels
    result: 199 labels_refreshed events translated on Jason's go; labels_version back to 362
  - what: Pass item 3 recorded as measured (Jason)
    why: ListedPlaces.expand/3 is not reached by the Commencement orders; the order path never calls it
    result: the caption edit would have staled 853 amending readings, not 853 + 1,228

metrics:
  reach: { stamps: 16, fallback: 0, dynamic_calls: 0, build_reached: 1029, build_total: 1776, fold_reached: 327, fold_total: 1284 }
  restamp: { extent_rules: 15859, commencement_rules: 58992, parses: 1283, labels_refreshed: 199 }
  stale: { parser_before: 1442, parser_after: 361, builds_before: 1250, builds_after: 1250, labels_version_after: 362 }
  parser_history: { stored_values: 10, placed: 9 }
  checks: { mix_test: 12834, failures: 0, extended_golden: "43/50 (baseline)" }
  machine_minutes: 10

lessons:
  - title: Count every stamp that hashes the moved stamps' own files
    detail: Moving a stamp's use options changed LabelVersion's :text digest (its list holds five stamp modules), staling 199 labels; the dry run of the planned stores missed it, lat.stale against the baseline caught it.
    tag: tooling
  - title: A history walk must include every input of the old method
    detail: The parser history first walked no mix.lock commits, so it missed the Ash bump's value (7bfd55165131); the dry run showed 1 of 10 placed, which pointed at it.
    tag: tooling
  - title: A translation cannot clear what was already stale
    detail: Every stored build, fold and reader value was stale under the old method at the base (#219 on 2026-12-03), so the restamp moved none of them; reach helps from now on, not retroactively.
    tag: data

bugs: []

artifacts:
  - backend/lib/sertantai_legal/scraper/source_version/reach.ex
  - backend/lib/sertantai_legal/scraper/restamp.ex
  - backend/lib/sertantai_legal/scraper/restamp/git.ex
  - backend/lib/sertantai_legal/scraper/restamp/stores.ex
  - backend/lib/mix/tasks/lat.stamps.ex
  - backend/lib/mix/tasks/lat.restamp.ex
  - backend/test/sertantai_legal/architecture/stamp_reach_test.exs
  - backend/data/reports/stamps/
  - /mnt/nas/sertantai-data/data/snapshots/restore-points/2026-12-04-stamp-reach

depends_on:
  - 2026-12-01-round-four-sources-and-staleness.md
  - 2026-12-02-round-four-runs-in-hours.md

enables:
  - Round 4 Sources resumes (todo 2, Find) with stamps that move only on run code
---

# Session: Round 4 readiness: stamp reach by function (CLOSED)

## Problem

Each pipeline stamp hashes whole files, so an edit to any function in a stamped file stales every law that stamp covers, even a function the stage never runs. #219 added `Store.counts/0`, used only by the label switch, and that alone staled all 1,250 builds. `ParserVersion` hashes the whole `mix.lock`, so an Ash and Ecto bump staled 1,442 parses. Jason chose to break the round 4 rule and lay this foundation first (2026-12-04). Round 4: Sources is suspended until it lands.

## Todo

- ✅ Measure: session doc and meta note; issue (Jason: none); stamp storage columns confirmed in code (the plan's Design 4 table); dynamic calls counted per stamp from the BEAM; `lat.stale` baseline (`stamp-reach-0.txt`)
- ✅ Fix, test first: `SourceVersion.Reach` and `hash: :reach` (pass item 1) — 70ea5b53, ef38d163; 15 reach tests
- ✅ Fix, test first: `mix lat.stamps --reach`, then the stamps moved one commit each, in the table's order, with the architecture tests and pass item 3 at each — a2907a4d … 54f8add8 (16 commits); `data/reports/stamps/reach-all.txt`
- ✅ Fix, test first: `ParserVersion` `deps:` (pass item 5) — d30c68a3
- ✅ Fix, test first: `mix lat.restamp`, with `legacy/0` and the parser history (hand-built stamps, a temp git repo) — 743034dd; `legacy/0` replaced by the base revision (Design adjustments)
- ✅ Settle (Jason's go): dry run with counts; restore point; write; `lat.stale` against the baseline (pass item 4); `legacy/0` removed after
- ✅ Check: `mix test`, Credo, format, codegen; extended golden; hooks — 12,834 / 0 failures; golden 43/50 (the baseline's seven)
- ✅ Close: RULES, WORKFLOW, `scraper/CLAUDE.md`; meta note and the Sources Decision 2 pointer; session close; push on Jason's go (with bcb1f3e7, 126ff087, facf09cf)

## Dependencies

- ✅ `2026-12-01-round-four-sources-and-staleness.md` (#218: `hash: :code`)
- ✅ `2026-12-02-round-four-runs-in-hours.md` (#219)
- ⏸️ `2026-12-04-round-4-sources.md`, suspended until this session closes

## Pass rule (fixed)

The pass rule is the plan's items 1–7, held there word for word:
1. reach unit tests by construct;
2. each stamp's reach listed, with the architecture tests unchanged;
3. the three cases: `Store.counts/0` not reached by the build, while `ListedPlaces.expand/3` and `Fold.fold_rows/3` are reached;
4. the translation leaves no law newly stale, and the parser stamp's stale count falls by the translated count;
5. the parser stamp moves on a `sweet_xml` or `jason` lock change, not on Ash;
6. the checks;
7. the docs.

**The stop:**
- over 10% of a stamp's reached functions on the dynamic fallback;
- the parser history places fewer than 80% of its stored values;
- reach drops a function a stage needs;
- the digest differs between dev and test;
- a reader logic change is needed;
- still red after 1½ days.

## Measure and Find (todo 1)

- **Baseline:** `lat.stale --strict --switched` (`data/reports/stamps/stamp-reach-0.txt`) is the same as Sources' measure:
  - builds: `code_version` 1,250, `commencement_reader` 1,228, `amending_reader` 853, `extent_rules` 103;
  - labels: `fold_version` 1,080, `labels_version` 362;
  - parses: `parser_version` 1,442.
- **Stamp storage, confirmed in the DB:**
  - `provision_changes.code_version` (394,950 rows, 1 value);
  - `lat_events.provenance->code_version` on `changes_built` (68,083);
  - `lat_events.provenance->fold_version` on `labels_refreshed` (9,506);
  - `lat_label_timeline.code_version` (812,331 rows, 7 values; the fold's or the old path's label version, `LabelRefresh.code_version/1`);
  - `commencement_rules.reader_version`; `extent_rules.reader_version`;
  - `lat_events.parser_version` on `parsed` (15,573, 10 values);
  - the files `data/cache/amendment-index/*.json` `"reader"` and `data/cache/enabling/*.json` `"parser"`.
- **Dynamic calls, from the BEAM probe of all 16 stamps:** **none**, so no stamp falls back.

  | Stamp | Functions reached / in its files |
  |---|---|
  | build `Version` | 1,029 / 1,776 |
  | `FoldVersion` | 327 / 1,284 |
  | Commencement clause | 537 / 719 |
  | Commencement orders | 321 / 606 |
  | Commencement effects | 17 / 72 |
  | `ClmlRows` | 37 / 85 |
  | Extent read | 464 / 624 |
  | Extent document | 365 / 533 |
  | Extent catalogue | 12 / 14 |
  | Amending reader | 378 / 489 |
  | Amending catalogue | 379 / 483 |
  | `FeedVersion` | 24 / 35 |
  | Feed patterns | 346 / 1,420 |
  | Markup patterns | 274 / 1,443 |
  | Commencement catalogue | 494 / 797 |
  | Order catalogue | 424 / 1,055 |

- **dev and test digests agree** (the build `Version`: 75b3c0899340 in both).
- **Finding: the caption regex would not have staled the commencement orders under reach.**
  - The order read path calls `AmendingLaw.Text.words_of/2` and its siblings, never `Text.of`, so it never reaches `ListedPlaces.expand/3`.
  - Of the three 2026-12-03 cascades, reach would have prevented two: the 1,250 builds (`Store.counts/0`) and the 1,228 order readings. The 853 amending readings would remain.

## Design adjustments in the build

- **`legacy/0` dropped.** A stamp's own file is in its list, so changing its `use` options changes its `:code` digest. `legacy/0` would not reproduce the value the stores hold. `mix lat.restamp` works the old value out from git at the commit before each stamp moved, applying `SourceVersion.code/1` to the files there; that is text only, with no compile needed.
- **A module named as a value reaches its public functions** (a GenServer or behaviour callback module is called by OTP, not our code). A struct literal's module and a module's own name don't count. Test first (`reach_test`, 15 cases).
- **The compiler's own exports are never entry points** (`__info__/1` holds the export list, `module_info`).

## Restamp design (todo 5), as built

- **Base revision 930f9bae**, the commit before the reach work. The stores hold the `:code` digests of then: the last build ran before it.
- **A reach stamp's stored value is translated only when none of its files' code moved since the base**, other than the stamps' own modules, whose `use` options moved and nothing else. That is checked file by file (`SourceVersion.code/1` at the base against disk), with the named deps' lock entries too. Otherwise the stamp is named and nothing is translated.
- **`ParserVersion`, by history:**
  - every commit touching its patterns or `parser_version.ex` since the stamp began (2026-10-15, 49bb934d);
  - at each one, the patterns that commit named, the old value (every byte, all of `mix.lock`) and the new (the parser files with the `sweet_xml` and `jason` entries);
  - a stored old value is translated when every commit giving it gives today's new value.
  - Stored: 10 distinct values plus 7,691 parses from before the stamp (null, never translated).
- **The plan's storage table, corrected:** the enabling cache's `"parser"` is `EnactedBy.EnablingCache.ParserVersion`, a separate `:text` stamp that never held `mix.lock`. It is not moved and not translated.

## Reach, all 16 stamps (todo 3)

- **Moved:** every stamp is on reach, each in its own commit, with the architecture tests green at each (72 to 74 tests). There is no fallback and no dynamic call in any stamp. dev and test digests agree.
- **Pass item 3, as measured:**
  - `Store.counts/0` is not reached by the build ✅.
  - `Fold.map_rows/3` (the plan named it `fold_rows/3`, since renamed) and `Label.reaches?/2` are reached by the fold ✅.
  - `ListedPlaces.expand/3` is reached by the Amending reader ✅, but **not** by the Commencement orders: the order path never calls it (see Measure). The plan expected it there. That is the pass rule's wording, not a fault: reach is right and narrower. **For Jason.**
- **Files with no function reached:** 347 lines over the 16 stamps (`reach-all.txt`). Each such module is in its stamp's list by module-level reach (`ModuleReach`: an alias, a struct, or a call from a function the stage never runs). One reason covers them all, and `files/0` keeps them, as planned.

## Restamp dry run (todo 6, read-only)

`data/reports/stamps/restamp-dry-run.txt`, base 930f9bae:

| Stamp | Translated | Left as they were |
|---|---|---|
| Extent read | 1 value, 15,859 rules | 0 |
| Commencement effects | 1 value, 58,992 rules | the other read paths' values |
| `ParserVersion` | 2 values, 1,283 parses (`4cf7d6e7fbc2` 1,084; `7bfd55165131` 199) | 9, incl. the pre-stamp nulls |
| build, fold, Amending reader, Commencement clause and orders | 0 | all |

- **Why the build, fold and reader stamps translate nothing:** every value they hold was stale under the old method at the base. #219 (fff25b98) edited files in their lists on 2026-12-03, and Making laws (e1d0a63e) edited `listed_places.ex`. The plan keeps those stale (Switch-over owns them, Sources Decision 2), so pass item 4 holds with none newly stale.
- **The method is checked against history.** Read from git at earlier commits, it gives the stored values exactly: the Amending reader's `ad5f5dc7e290` is its digest at 321604f3; the Commencement clause's `9eadc72a747c` at 15f092d2.
- **The parser history places 9 of 10 stored values** (90%; the stop is under 80%). `29a88e78df50` (749 parses, 2026-10-23) matches no commit: it was parsed from uncommitted code and stays stale.
- **Fixed in the dry run:** the task first walked no `mix.lock` commits, so it missed the Ash bump's value. 743034dd includes them.

## Decision 3: clear the already-stale stamps too?

- **Question:** the translation moves only values that were current at the base. Reach shows that some of what staled them was never run: `Store.counts/0` staled all 1,250 builds. Should `lat.restamp` also clear those, by working out the reach digest at the commit each stored value came from?
- **Aim:** labels you can trust on the date you pick (`AIMS.md`), at a round in hours.
- **Options:**
  - **A, as planned:** leave them stale. The stages re-run once, at a cost of minutes (the build about 11 min, orders 2 min, amending 2½ min). The Amending reader would re-read anyway, because e1d0a63e is in its reach. From then on, reach stops the cascades.
  - **B, retroactive:** compile each held revision in a worktree and compare its reach digest with today's. That is a few compiles of about 5 minutes each, new code used once, and a re-approved plan, because the plan dropped this (review finding 5).
- **Recommendation: A.** The one-off re-runs cost less than B's build, and Switch-over already owns the switched families' staleness.

## Settle (todo 6)

- **Restore point:** `restore-points/2026-12-04-stamp-reach` (`lat_events`, `extent_rules`, `commencement_rules`).
- **Write:** `data/reports/stamps/restamp-write.txt`, covering 15,859 extent rules, 58,992 commencement rules, 1,283 parses, and then, on Jason's second go, 199 `LabelVersion` events.
- **`lat.stale` against the baseline** (`stamp-reach-1.txt` against `-0.txt`): builds, labels, folds and readings are identical; parses stale fell from 1,442 to 361. Nothing is newly stale.

## Outcome

| Pass item | | Figure |
|---|---|---|
| 1. Reach unit tests | ✅ | 15 by construct |
| 2. Reach listed; architecture tests unchanged | ✅ | `reach-all.txt`; 74 architecture tests green at every move |
| 3. The cases | ✅ | as measured: `expand/3` is reached by the Amending reader only (Jason) |
| 4. Translation | ✅ | none newly stale; parses 1,442 → 361 |
| 5. Parser stamp moves only on its deps | ✅ | `parser_version_test` |
| 6. Checks | ✅ | `mix test` 12,834 / 0 failures; format, Credo, codegen clean; golden 43/50, as in the baseline |
| 7. Docs | ✅ | RULES `stamps-move-on-the-code-their-stage-runs`, WORKFLOW, `scraper/CLAUDE.md` (9d0f1372) |

- **Docs:** RULES, WORKFLOW and `scraper/CLAUDE.md`. Nothing that compliance reads changed.
- **Changelog:** none. This is local admin tooling, seen by none of the four audiences.
- **Knowledge:** none.
- **Parking list:** the `LabelVersion` `mix.lock` line goes to Switch-over (it retires the old label path) and is already named in the meta.

## Plan review

Done by `sertantai:plan-reviewer` (Fable) on the first draft: 3 Blockers, 4 Majors and 1 Nit, all taken. The plan's last section has the triage.

## Parking list

- Old label path: `LabelVersion` still lists all of `mix.lock` (out of scope here: the old path). It goes when the old path is retired at Switch-over.

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| 2026-12-04 | sertantai:plan-reviewer | Fable | review of the first plan draft | 65,972 | 8 findings, all taken into the plan |

No other agent was used.
