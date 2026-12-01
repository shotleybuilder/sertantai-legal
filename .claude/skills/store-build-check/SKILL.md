---
name: Store Build Check
description: The change register's acceptance check for one family. It proves the build repeatable (two builds, digests compared), times it, shows what is stale (mix lat.stale, with a seeded hand sample drawn twice and checked by SQL), and re-runs every step's gate after the build (mix lat.gates). Use it when a family reaches step 11, and after any change to the build or the store.
---

> **LAT Change Pipeline — step: Store and build.** Where it sits, its inputs, outputs and pass rule: `docs/lat-change-pipeline/WORKFLOW.md`. Terms and former codes (CV-…): `docs/lat-change-pipeline/GLOSSARY.md`.
>
> **Process (retrospective, 2026-11-03):**
> - Plan the step in plan mode first, with its pass rule fixed and golden frozen (`/sertantai:session-start`, the profile's Step session).
> - The check is code first: table rules, checked-row fixtures, pattern catalogues, golden from inputs.
> - **No agent QA or testing in a step** (Jason 2026-11-13). The pass is code alone: gates, catalogues, checked rows, golden from inputs. Whether an agent helps a family's final QA is decided at its retrospective. Any agent prompt below is history only; never run it in a step.
> - Bugs in another step's code are raised with `bug-raise` and parked, never fixed here.

# Store Build Check (CV-S11, per family)

## Purpose

The change register (`provision_changes`, `provision_change_claims`, the `changes_built` events) is:
1. **repeatable**: the same inputs give the same stored changes;
2. **fast enough**: the family build fits a fix round;
3. **honest about staleness**: every built law whose code or inputs moved since its build shows as stale, with the reason.

## Steps

Ask Jason before the builds: they write the three tables. Say how long they take.

1. **Restore point** (seconds): `./scripts/nas/nas-backup.sh --tables provision_changes,provision_change_claims,lat_events --tag <tag>`.
2. **Build A with the check.** First rebuild every other built law that is stale (`mix lat.stale --list`; `mix lat.vocabulary --build --laws …`), so golden scores fresh changes. Then `mix lat.vocabulary --check --family "F"`: it builds the family, prints the conflict counts and golden from the store, and re-runs every step's gate (`mix lat.gates --family F`, below). The build prints its wall time (`build_time`).
3. **Digest:** `mix lat.changes_digest --built --out A.tsv`: every built law, about 8 s. Two runs over one store must match.
4. **Build B:** the same builds with `--build` (no gates), then digest to `B.tsv`. `cmp A.tsv B.tsv` must be identical (`build_repeatable`).
5. **Staleness:** `mix lat.stale` (about 2 s). It must show 0 of the built laws stale; laws holding LAT with no build are counted apart. `--list` names each stale law with its reasons.
6. **Golden from inputs:** `mix lat.vocabulary --golden` (about 3 min): all pass.
7. **Hand check:** `mix lat.stale --sample FILE --family "F" --built 20 --unbuilt 10 --seed S` (`Measures.StaleSample`, seed tuple `{s, 11, 11}`) draws 20 of the family's built laws and 10 unbuilt laws from every law holding LAT, each with its latest build event, current code version, inputs taken now and verdict. Draw it twice and `cmp`, then check a few items by SQL (Environmental Protection: 3). No agent (2026-11-13).

**Pass:** digests identical; build time accepted by Jason; 0 built laws stale after the build; the hand check finds no verdict wrong; golden all-pass; every failing gate is already parked with its owning step.

**Every step's gate** (`mix lat.gates --family F`, Maritime Safety 2026-11-06): a rebuild after a step closes can move that step's gate, so the build's check re-runs all nine (Sources, Feed, Markup, Commencement, Extent, Amending-law, Merge, Evidence, Label fold). Each check task returns its `ChangeVocabulary.Gate.Step`; one line per step, non-zero exit on any failure. A failure is its step's, parked there with `bug-raise`, never fixed here. The label gate folds the family (about 12½ min on Maritime); `--check --no-gates` skips them all for a fix round.

**The build's version** (`ChangeVocabulary.Version`) covers only what a build reads. A step's check or a measure is never in it: put it in `except:` and `VersionCoverageTest` says whether the build reaches it (Maritime: `measures/*.ex` and seven sample-drawing checks taken out).

**Reasons** (`ChangeStaleness`): `no_build`, `code_version` (`ChangeVocabulary.Version`), or an input moved: `lat_rows`, `law_text`, `feed`, `amendment_rules`, `commencement_rules`, `extent_rules` (`Store.Inputs`). An input the build didn't record counts as moved.

## Agent prompt (history only: no agent QA in a step, 2026-11-13)

Fill in FILE.

```
You are checking the staleness report of a legal-data service's change register (CV-S11
acceptance hand check). READ-ONLY: do not edit any file, do not fetch from the internet,
do not write to the database, do not run mix tasks. You may read files, run read-only psql
SELECTs, stat files, and use /usr/bin/python3.

Input: FILE — laws, each with `law`, `built` and `verdict` (the code's staleness reasons;
[] = fresh); built items also with `event_at`, `event` (the latest changes_built provenance:
code_version, changes, claims, inputs), `current_code_version` and `inputs_now`.

DB: PGPASSWORD=postgres psql -h localhost -p 5436 -U postgres -d sertantai_legal_dev -Atc "..."
Tables: provision_changes (law_name, code_version, built_at, id), provision_change_claims
(change_id), lat_events (law_name, event, at, provenance), legal_articles, amendment_rules
(amends, read_at), commencement_rules (commences, source_law, read_at), extent_rules
(source_law, read_at). Files under backend/data/cache/clml (follow the symlink): law text
{type}/{year}/{num}/body|schedules/…data.xml.gz; feed changes/affected/{type}/{year}/{num}/data.feed.page-N.gz.

Rule: a built law is stale when its changes were built by code other than
current_code_version, or an input moved since the build: its LAT rows, stored law text,
stored feed, or the latest read_at of the amendment rules (amends = law), commencement
rules (commences = law, or source_law among inputs.commencement_sources) or extent rules
(source_law among inputs.affecting). No build: [no_build].

For each built item check independently: the event is the latest; stored row and claim
counts and code_version match it, built_at near event_at; code version current; no
text/feed file modified after event_at; your own max(read_at) per rules kind equals the
recorded value; every input key recorded. For each unbuilt item: LAT rows held, no stored
changes, no changes_built event. Is the verdict right?

Output: a compact table (#, law, OK/WRONG/doubtful, note with evidence when not OK),
counts, then a VERDICTS block (one JSON object, no code fence):
VERDICTS
{"step":"s11","family":"<slug>","stratum":"staleness","seed":N,"round":N,"items":[{"id":"<law>","group":"<law>","verdict":"ok|wrong|doubtful|gap","fault":"own|upstream|known","pattern":""}]}
Be rigorous and skeptical; WRONG needs evidence. Under 700 words.
```

## History

- Maritime Safety (2026-11-06). Two parked bugs fixed first: the measures were taken out of the build's version, and `lat.gates` now re-runs every step's gate.
  - The first digests differed for 18 of 138 laws with nothing stored moving: the conflicts are derived on read, and `Conflicts.values` listed them in atom-table order (Decision 2, B, fixed).
  - After the fix, all 285 digests are identical across two builds. Maritime builds 117 laws in 39 s; the big golden Acts are about 3 times slower with 4 workers (parked); 0 stale.
  - Gates: 7 pass, and the 2 that fail are parked (Extent, Amending). Hand check at seed 1111. Session `.claude/sessions/lat-change-pipeline/2026-11-06-maritime-safety-store-and-build.md`.
- Environmental Protection (2026-11-11), with no agent pass (Jason).
  - Two parked bugs fixed: restore copies now go to the `restore` schema (`SertantaiLegal.Restore`), and `--conflicts` groups print in a fixed order.
  - 106 built laws were stale on older commencement readings. They were re-read in their own modes, then `--build --stale` ran (107 laws, and 266 switched labels refolded).
  - All 445 digests are identical. EP built 122 laws in about 5½ min with 1 worker (VM up; EPA 1990 189 s, accepted). 0 stale.
  - Gates: 6 pass, and the 3 that fail (Sources 69, Extent 2, Amending 4) were parked in Measures.
  - Sample at seed 1211, byte-identical twice, 3 items checked by SQL. Golden 27/27. Session `.claude/sessions/lat-change-pipeline/2026-11-11-environmental-protection-store-and-build.md`.
- OH&S (first family, 2026-10-31): 168 laws, digests identical, family build 51 s (family + golden 204 s, EPA 1990 alone 156 s; accepted, no cache), 0 stale after, hand check seed 1101 30/30. Session `.claude/sessions/change-vocabulary/2026-10-22-cv-s11-store-build.md`.
- Fire and OH&S, a round (2026-11-16/17), with no agent pass.
  - The two parked bugs were fixed: `--family` takes an exact name (`Rounds.resolve/2`), and a build exits non-zero on any failed law.
  - The switched families' commencement readings were re-read in their modes. Golden then fell to 26/27: TCPA s.78(4BA)'s pass had rested on a wrong W territory.
  - Made right by design (Jason): an Act's Royal Assent from its introduction (Sources' `:royal_assent`), a Part's rule written out as its sections, and limited list items partly in. The last was found as a regression of the second by reading the fix's reach change by change.
  - Each reader fix stales all 544 builds. The store-wide re-read by mode took about 21 min, then about 6 min to rebuild with 3 workers.
  - Results: 544 digests identical across two builds; 0 stale; golden 27/27; hand sample at seed 1117, 3/3 by SQL.
  - The switched families' refold (2,239 rows) was held to Labels side by side (Decision 4 b).
  - Gates: the round's and Maritime's PASS; EP's and Occupational's new failures (5) parked.
  - Session `.claude/sessions/lat-change-pipeline/2026-11-16-fire-and-ohs-store-and-build.md`.
- Waste, Water and Climate, a round (2026-11-30), with no agent pass.
  - #212 fixed test first: `ModuleReach` followed only a file's last module. With every module followed, `id_field.ex` (the affecting law's name in `ChangesFeed`) was found missing from seven versions and stamped. That staled every build, the commencement reads and all 527 switched labels once.
  - The stale readings were re-read by mode (about 14 min, no fetch). All 1,261 built laws were rebuilt (1,024 s, 2 workers). 87 digests moved: 86 from inputs the re-read moved, and one (UK_ukpga_1883_3) from a same-day stage order, which was re-parked with the Commencement reader. The stamp move itself altered no output.
  - The switched labels' dry run showed 0 of about 98,000 rows differing. They were then refolded on Jason's go (527 laws, 423 s).
  - Results: 565 digests identical across two builds (175 s and 194 s, 4 workers; accepted); `lat.stale --strict --switched` exit 0; golden 27/27 from the store and from inputs; sample at seed 1131 byte-identical twice, 3/3 by SQL.
  - Gates: 7 pass; Sources (27) and the Extent reader (9) fail, both already parked.
  - `mix test`: the new reach test timed out under the full suite's load. `source/1` queued on the file server, so each module's source is now worked out once per reach.
  - Session `.claude/sessions/lat-change-pipeline/2026-11-30-waste-water-and-climate-store-and-build.md`.
