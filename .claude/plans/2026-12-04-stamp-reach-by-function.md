# Plan: Round 4 readiness: stamp reach by function

**Type:** feature. **Title:** "Round 4 readiness: stamp reach by function". **File:** `.claude/sessions/lat-change-pipeline/2026-12-04-stamp-reach-by-function.md`. **Version:** none (legal is `roadmap=none`); it is round 4 groundwork, which Jason chose to run mid-round on purpose ("we've hardly started round 4 and need the foundations right"). **Issues:** a GitHub issue is created at the start on Jason's go, since it must outlive the round. No devkit-drift briefs. Legal has no GlitchTip project.

## Context

Round 4: Sources was suspended on 2026-12-04, after its measure found every switched build, reading and label stale. The cause was two code edits, both proven not to change output (`data/reports/sources/round-4-stale-0.txt`). Jason asked whether #218 had landed properly.

**What already works:**
- **#218:** doc, spec, type and comment edits stale nothing.
- **Unchanged readings stop the chain.** A re-read that finds a law's readings unchanged moves only their stamp, not `read_at`. So no build goes stale (`Commencement.Store.write_changed/3`, `Extent.Store`, `Amendment.Store`; `Store.Inputs`).
- **Unchanged builds stop the chain too.** Labels compare the build's output digest and the fold's other inputs (#194).

**What is too wide: a stamp's reach is a whole file.**

| Edit | Stamp moved | Laws stale | Function reached by the stage? |
|---|---|---|---|
| #219 added `Store.counts/0`, used by the label switch only | build `Version` | 1,250 builds | **No** |
| #219 `Label.reaches?/2`, `part_arabic`, `Fold.fold_rows` | `FoldVersion` | 1,080 labels | Yes (output-identical) |
| Making laws' `@caption` regex, read by `ListedPlaces.expand/3` | Amending `ReaderVersion`, Commencement `ReadVersion.Orders` | 853 + 1,228 readings | Yes (output-identical) |

**Reach by function saves only the first kind.**
- The other two edited code the stage runs. No stamp can know such an edit leaves the output unchanged without running it, so they cost one re-run of their stage, and the cutoff above then stops the chain.
- Re-read times for scale, from the session logs: orders 118 s for 1,133 orders (`2026-11-25` Commencement reader); 873 amending laws in 154 s (`2026-12-01` Sources and staleness); the build about 11 min (`2026-12-02` runs in hours, line 204).

**The parser stamp is the same problem, wider.** `ParserVersion` hashes the whole `mix.lock`. The 2026-12-01 upgrade (7fe84048) bumped Ash and Ecto, not `sweet_xml` or `jason`, and no parser file has changed since 2026-11-03. Yet 1,442 parses are stale.

## Aim

A stamp moves only when a function its stage actually runs changes, or a dependency it uses. A fix in a function the stage reaches costs one re-run of that stage, and the existing cutoff stops the chain.

## Design

### 1. `hash: :reach`: the digest narrows; `files/0` does not

**Unchanged:**
- A stamp keeps its `patterns`. `files/0`, `fresh?/0`, `@external_resource` and every architecture reach test stay as they are. That includes `StageSplitTest`, `VersionCoverageTest` and the three `*_read_stamps_test`s, which compare `files/0` with `ModuleReach` at module level.
- RULES "reach stays exact at file level" still holds for the file list.

**New:**
- The stamp names its **entry files**, the files its reach test already starts from (the table below).
- Its digest covers only the functions reachable from the entry files' public functions, within its own file list. Each function is hashed by its compiled form, plus the `deps:` lock entries and the data files it lists by bytes, as today.

**The call graph and the hashing come from the compiled BEAM, not from source** (`:beam_lib` debug info, Erlang abstract code, line annotations stripped). This settles the reviewer's construct list by the compiler:
- `import` and `alias` (all forms) resolve to remote calls;
- default arguments produce their arities;
- struct literals become `__struct__` calls;
- compile-time attributes (`@caption`, `@place_list Places.place_list()`) are inlined as values in the functions that read them, so changing the value changes those functions;
- module-body code runs at compile time, and what it makes shows in the functions.

**The rules:**
- A local or remote call to a literal module and function follows that function.
- A function capture follows its target.
- A call to a protocol function follows every implementation in the app.
- A call whose module is not a literal (a variable module, `apply/3` with a variable) is **dynamic**, and the fallback is conservative: every function in the stamp's file list, which is today's digest.
- A boundary file (`@io`, other stamps, a stamp's `boundaries/0`) is reached but not followed, as in the tests.

**Computed at run time,** cached in `:persistent_term`, because it needs the compiled modules. No stamp is read at compile time (checked: none is).

The digest records the Elixir and OTP versions it was compiled under. A toolchain bump moves every reach stamp. That is a real code change and is said so in RULES.

**Modules:**
- `SourceVersion.Reach`: pure, from `[{module, beam_binary}]` and entry modules to the reached functions and a digest.
- `SourceVersion`, which uses it for `hash: :reach`.

### 2. Entry files per stamp

All paths are under `lib/sertantai_legal/scraper/`.

| Stamp | Entry files | Source of the entry |
|---|---|---|
| `ChangeVocabulary.Version` | `change_vocabulary/build.ex` | `StageSplitTest` `@build` |
| `FoldVersion` | `change_vocabulary/label_switch.ex`, `change_vocabulary/fold.ex` | `StageSplitTest` `@fold` |
| `Commencement.ReadVersion.Clause` | `commencement/own_read.ex`, `commencement/amending_read.ex` | `commencement_read_stamps_test` |
| `Commencement.ReadVersion.Orders` | `commencement/order_read.ex` | same |
| `Commencement.ReadVersion.Effects` | `commencement/effects.ex` | same |
| `Commencement.ClmlRows.Version` | `commencement/clml_rows.ex` | its moduledoc (`ClmlRows`) |
| `AmendingLaw.Extent.ReadVersion` | `amending_law/extent/reader.ex`, `amending_law/extent/powers.ex` | `extent_read_stamps_test` |
| `Extent.ReadVersion.Document` | `amending_law/extent/reader.ex` | same |
| `Extent.ReadVersion.Catalogue` | `amending_law/extent/patterns/example.ex`, `amending_law/extent/sweep.ex` | same |
| `Amendment.ReaderVersion` | `amendment/read_law.ex` | `amendment_read_stamps_test` |
| `Amendment.CatalogueVersion` | `amendment/catalogue_read.ex` | same |
| `LegislationGovUk.FeedVersion` | `legislation_gov_uk/changes_feed.ex` | its moduledoc |
| `FeedPatterns.Version` | `change_vocabulary/feed_patterns/law_read.ex` | its moduledoc (`LawRead`) |
| `MarkupPatterns.Version` | `change_vocabulary/markup_patterns/law_read.ex` | same |
| `CommencementCatalogue.Version` | `commencement_catalogue/law_read.ex`, `commencement_catalogue/law_scan.ex` | same |
| `OrderCatalogue.Version` | `order_catalogue/law_read.ex` | same |

`ParserVersion`, `LabelVersion` and the enabling cache's stamp stay on `:text` and are not moved.

### 3. `ParserVersion` takes `deps: ~w(sweet_xml jason)`, not all of `mix.lock`

These are the only dependencies the parser's files call. `Ecto.UUID` makes row ids and `Ash.Type.Enum` defines `SectionType`'s values; neither shapes the parse's output, and RULES says so.

### 4. `mix lat.restamp`: translate the stored stamps once

Changing the method changes every value, which by itself would stale everything. A stored value is rewritten only where it provably names the same code.

| Stamp | Stored in | Rule |
|---|---|---|
| build `Version` | `lat_events` `changes_built` `code_version`; `provision_changes.code_version` | stored == old-method current → new current |
| `FoldVersion` | `lat_events` `labels_refreshed` `fold_version` | same |
| Commencement clause, orders and effects | `commencement_rules.reader_version`, by its read path | same |
| `Extent.ReadVersion` | `extent_rules.reader_version` | same |
| `Amendment.ReaderVersion` | `data/cache/amendment-index/*.json` `"reader"` | same |
| `ParserVersion` (`:text`) | `lat_events` `parsed` `parser_version`; `data/cache/enabling/*.json` `"parser"` | history, below |
| caches keyed on a stamp: `ClmlRows`, feed and markup `LawRead`, `CommencementCatalogue` `LawRead` and `MergeRead`, `OrderCatalogue` `LawRead`, `Amendment` `CatalogueRead`, `FoldCache`, `FeedCache`, `Extent.ReadCache` | cache files | **not translated: they go cold once** (a cold catalogue run is about 7 min; the rest are seconds to minutes), listed in the session |

The column names are confirmed in todo 1 against `Store`, `LabelRefresh`, the stores and `LatPersister`. Any not named here is added to the table before the write.

**Pipeline stamps.**
- "Old-method current" is the `:code` digest of today's file list. The stamp module keeps it as `legacy/0` until the translation is done, then drops it.
- A stored value that is already stale stays stale. The switched families' existing staleness stays with Switch-over (Sources Decision 2).

**`ParserVersion`, by history** (a text hash, so no compile is needed):
1. List the distinct stored values.
2. For each commit touching the stamp's patterns or `mix.lock` since 2026-10-01 (`git log --format=%H`):
   - glob the patterns at that commit (`git ls-tree`);
   - read the files and `mix.lock` there (`git show`);
   - work out the old value.
3. Where a stored value matches a commit's old value, and the new method gives the same value at that commit as today, rewrite the stored value to today's new value.

**The write:**
- `--dry-run` prints per stamp: the distinct stored values, how many are translated, and how many are left.
- The write follows on Jason's go, after a restore point:
  `scripts/nas/nas-backup.sh --tables lat_events,provision_changes,commencement_rules,extent_rules --tag stamp-reach`
  plus a copy of `data/cache/amendment-index/` and `data/cache/enabling/` on the NAS beside it.

## Scope

**In:**
- `scraper/source_version.ex` and the new `scraper/source_version/reach.ex`;
- the 16 stamps above and `parser_version.ex`;
- the new tasks `lib/mix/tasks/lat.stamps.ex` (`--reach [--stamp M]`) and `lib/mix/tasks/lat.restamp.ex` (`--dry-run`, `--stamp M`);
- the tests `test/sertantai_legal/scraper/source_version/reach_test.exs`, `test/mix/tasks/lat_restamp_test.exs` and `parser_version_test.exs`;
- RULES (`stamps-hash-the-code-not-the-text` extended), WORKFLOW and `scraper/CLAUDE.md`;
- the round 4 meta and the Sources session's pointer.

**Out:**
- every reader's, Merge's, Evidence's and the fold's logic;
- `LabelVersion` and the old label path;
- any re-read, rebuild or refold;
- the caches' warm-up;
- per-law dynamic reach;
- round 4 Sources;
- the architecture tests' assertions, which stay unchanged.

**Cross-repo:** none.

## Pass rule (fixed)

1. **Reach unit tests** (`reach_test.exs`, on modules compiled in the test with `Code.compile_string`):
   - **The digest is unchanged for:**
     - a new unreached function;
     - an edited unreached function;
     - a doc, spec or comment edit.
   - **The digest changes for an edit to:**
     - a reached body;
     - a module attribute a reached function reads (a regex);
     - a function reached only by a capture;
     - an imported function;
     - a default-argument function;
     - a compile-time attribute computed from another module;
     - a protocol implementation.
   - **A dynamic call** falls back to the whole file list.
2. **Each stamp's reach is listed.**
   - `mix lat.stamps --reach` prints, per stamp, its entry files, the reached functions, the functions not reached, and the functions on the dynamic fallback.
   - The session names the reason for each file list module with no reached function.
   - Every architecture reach test passes unchanged.
3. **The cases.**
   - `Store.counts/0` is not in the build `Version`'s reached functions.
   - `ListedPlaces.expand/3` is in the Commencement orders' and the Amending reader's.
   - `Fold.fold_rows/3` is in `FoldVersion`'s.
4. **The translation.**
   - After the write, `lat.stale --strict --switched` counts by reason for the pipeline stamps equal the baseline (`stamp-reach-0.txt`): none newly stale.
   - The parser stamp stale count falls from 1,442 by the translated count, recorded.
   - Restore point first; Jason's go.
5. **The parser stamp moves** on a `sweet_xml` or `jason` lock change, and not on an `ash` one (tests).
6. **Checks:**
   - `mix test` with 0 failures;
   - format, `compile --warnings-as-errors`, `credo-diff.sh` and `ash.codegen --check`;
   - the hooks;
   - the extended golden unchanged.
7. **Docs:** RULES and WORKFLOW say:
   - how a stamp's entry files are set and checked;
   - that a fix in reached code costs one re-run of its stage, with the cutoff stopping the chain;
   - that a toolchain bump moves every reach stamp.

**The stop (back to Jason):**
- any stamp with over 10% of its reached **functions** on the dynamic fallback;
- the parser history translation places fewer than 80% of the distinct stored `parser_version` values;
- reach drops a function that a stage's test shows the stage needs;
- the digest differs between `MIX_ENV=dev` and `test` for the same code;
- a change to reader logic is needed;
- still red after 1½ days.

## Todos

1. **Measure:**
   - the session doc and the meta note;
   - the issue (Jason's go);
   - the stamp storage columns confirmed in code (the table in Design 4);
   - dynamic calls counted per stamp from the BEAM;
   - the `lat.stale` baseline (`stamp-reach-0.txt`).
2. **Fix, test first:** `SourceVersion.Reach` and `hash: :reach` (pass item 1).
3. **Fix, test first:** `mix lat.stamps --reach`, then the stamps moved **one commit each**, in the table's order, with the architecture tests and pass item 3 run at each.
4. **Fix, test first:** `ParserVersion` `deps:` (pass item 5).
5. **Fix, test first:** `mix lat.restamp`, with `legacy/0` and the parser history (the tests use hand-built stamps and a temp git repo).
6. **Settle (Jason's go):**
   - the dry run, with its counts in the session;
   - the restore point;
   - the write;
   - `lat.stale` against the baseline (pass item 4);
   - `legacy/0` removed after.
7. **Check:** `mix test`, Credo, format and codegen; the extended golden; the hooks.
8. **Close:**
   - RULES, WORKFLOW and `scraper/CLAUDE.md`;
   - the meta note, and the Sources Decision 2 pointer;
   - the session close;
   - the push on Jason's go (with `bcb1f3e7`, `126ff087`, `facf09cf`).

## Agents

- `sertantai:plan-reviewer` (Fable): run on the first draft, as Jason asked. Findings and their triage are below.
- `sertantai:summariser` (Haiku) for long test output.

## Runs that write (each needs Jason's go)

- the GitHub issue;
- the restore point and the `lat.restamp` write;
- the push.

## Time box

1½ days of session time. Machine time is small: tests, the history pass, `lat.stale` and the restamp.

## Verification

- `mix test test/sertantai_legal/scraper/source_version* test/mix/tasks/lat_restamp_test.exs test/sertantai_legal/architecture`.
- `mix lat.stamps --reach`, reviewed in the session.
- `mix lat.restamp --dry-run`, then the write, then `mix lat.stale --strict --switched` compared with `stamp-reach-0.txt`.
- The full `mix test`, and the extended golden.

## Plan review (`sertantai:plan-reviewer`, 2026-12-04) and triage

| # | Finding | Severity | Triage |
|---|---|---|---|
| 1 | The architecture tests can't both pass unchanged and allow dropped modules | Blocker | **Taken:** `files/0` stays at module level, and only the digest narrows (Design 1). |
| 2 | Entry points and fallbacks were left to the builder | Blocker | **Taken:** the entry-file table (Design 2), taken from the reach tests and moduledocs; the fallbacks are settled in Design 1. |
| 3 | Reach was unspecified for `import`, compile-time attributes, structs, aliases, defaults and module body | Blocker | **Taken, by a change of method:** the graph and the hashing come from the compiled BEAM, where the compiler resolves each construct. Each has a named test (pass item 1). |
| 4 | Stored stamps are wider than the restore-point list | Major | **Taken:** the storage table (Design 4). Caches go cold, by choice, and are listed. The restore-point command is named. |
| 5 | The translation search was under-defined | Major | **Taken:** pipeline stamps translate only today's current values (`legacy/0`); the parser history is defined. Retroactive clearing of already-stale pipeline stamps is dropped, since Switch-over owns it. |
| 6 | `ParserVersion` deps unnamed, restamp not covered | Major | **Taken:** `sweet_xml` and `jason`, with the evidence; it is translated by history, the enabling cache included. |
| 7 | New tasks had no files, options or tests | Major | **Taken:** named in Scope; the stamps move one commit each (todo 3). |
| 8 | Unmeasured claims; the stop had no unit | Nit | **Taken:** the timings now name their sessions, and the unit is functions. |
