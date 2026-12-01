---
session: 'Waste, Water and Climate: Store and build'
status: closed
opened: 2026-11-30
closed: 2026-11-30
outcome: partial
family: 'Waste, Water and Climate (round)'
parent: lat-change-pipeline/2026-11-17-second-qq-round-meta.md

summary: >
  The change register is repeatable, timed and honest about staleness: 565 digests identical across two builds (175 s and
  194 s, accepted), lat.stale --strict --switched exit 0, golden 27/27 from the store and from inputs, the sample at seed 1131
  byte-identical twice and 3/3 by SQL. #212 was fixed test first (ModuleReach follows every module in a file; id_field.ex
  stamped in seven versions); the step close fails only on the four inherited items.

decisions:
  - what: Fix #212 before the re-read and rebuild, so the stamps move once
    why: the plan; a stamp fix stales every build, the commencement reads and the switched labels
    result: eb809d52; 1,261 builds, 1,239 commencement-read laws and 527 switched labels stale once, then re-read and rebuilt
  - what: Re-park the same-day stage order with the Commencement reader
    why: the stages are built in readers/amending_commencement.ex stages/1, the reader's code; it moves a digest only across a re-read, never between two builds
    result: one digest moved for it (UK_ukpga_1883_3); A and B identical
  - what: Rebuild the changes with --build --laws, and refold the switched labels only after a dry run and Jason's go
    why: --build --stale refolds every switched label whose fold stamp moved; labels are written only on Jason's go
    result: dry run 0 of about 98,000 rows differ; Jason refold (2026-11-30); 527 laws in 423 s, 0 failed
  - what: Accept the build time
    why: Jason, 2026-11-30
    result: round 565 laws about 3 min (4 workers); all 1,261 about 17 min (2 workers); switched refold about 7 min
  - what: Fix the new reach test's timeout in-step
    why: this step's own test (#212); Path.relative_to_cwd per reference queued on the file server under the full suite's load
    result: d366df43; sources worked out once per reach; mix test 13,111/13,112 before, the one failure fixed, hooks passed

metrics:
  stamps: { versions_stamped: 7, file: id_field.ex, builds_staled: 1261, commencement_read_laws_staled: 1239, switched_labels_staled: 527 }
  reread: { minutes: 14, feed_rule_acts: 159, feed_rules: 58992, orders_laws: 17, own_clause_lat_laws: 1325, without_lat: 2127, amending_read: 292, amending_changed: 86, extents: 761 }
  rebuild: { laws: 1261, seconds: 1024.5, workers: 2, failed: 0, digests_moved: 87, moved_by_inputs: 86, moved_by_stage_order: 1 }
  refold: { laws: 527, rows_dry_run: 98000, rows_differ: 0, seconds: 422.7 }
  repeatability: { laws: 565, build_a_s: 175.1, build_b_s: 194.4, workers: 4, digests: identical, check_s: 2730 }
  staleness: { built_stale: 0, built: 1261, switched_labels_stale: 0, old_path_labels: 1117, round_labels: 565, sample_seed: 1131, sample: identical, sql_checked: 3, wrong: 0 }
  regression: { golden_store: "27/27", golden_inputs: "27/27", mix_test: "13111/13112, the one fixed", architecture_tests: 70 }
  step_close: { sources: "FAIL 27 (parked)", extent_reader: "FAIL 9 (parked)", checked_rows: "FAIL 51 (traced)", stale_laws: "FAIL 565 (labels; change register 0)", other_gates: PASS }

lessons:
  - title: A stamp fix that moves no output is proved by digests, not by reading the code
    detail: Stamping id_field.ex staled every build. Taking the digests before the rebuild and comparing after showed 87 moved, each explained by moved inputs or the parked stage order; nothing moved for the stamp itself.
    tag: tooling
  - title: --build --stale refolds switched labels whose fold stamp moved
    detail: A stamp in FoldVersion stales every switched family's labels. Rebuild the changes with --build --laws first, dry-run the switched labels with lat.label_switch --stored, and refold only on Jason's go.
    tag: tooling
  - title: A test fast alone can time out in the full suite on file-server calls
    detail: ModuleReach.source/1 called Path.relative_to_cwd per reference (thousands per test); 0.6 s alone, over 60 s under mix test's load. Read the working directory once and look sources up in a map.
    tag: tooling

bugs:
  - pattern: '--family matches by substring: --family "OH&S" built four OH&S families (189 laws, 40 extra, 9,713 changes) in the Evidence rebuild'
    category: family-name-substring
    module: change_vocabulary/rounds.ex
    affected: every --family task
    fix: "exact name (126ead5f)"
    step: Store and build
    status: fixed
  - pattern: "mix lat.vocabulary --build printed 'built 117 laws in 0.1 s' with every law FAILED ('no stored CLML body', files present); a rerun built them"
    category: build-reports-success-on-all-failed
    module: mix lat.vocabulary
    affected: 1 build
    fix: "failures counted, non-zero exit (126ead5f)"
    step: Store and build
    status: fixed
  - pattern: "ModuleReach follows only a file's last module, so code stamps miss files their code reaches and the coverage tests can't see it (e.g. evidence.ex: Version missed conflicts.ex)"
    category: module-reach-last-module-only
    module: test/support/module_reach.ex
    affected: 7 versions (id_field.ex missing); every build, the commencement reads and switched folds stale once
    fix: "every module in a file followed; id_field.ex stamped (eb809d52); sources once per reach (d366df43)"
    step: Store and build
    status: fixed
    issue: 212
  - pattern: "Same-day commencement stages keep the store's row order, so a rebuild can swap two stages' order (e.g. UK_ukpga_1974_40 s.105(1), SI 1991/2288 on 1991-11-01); seen again in 3 digests"
    category: stage-order-follows-store-order
    module: change_vocabulary build
    affected: 3 laws
    fix: "moved to the Commencement reader (readers/amending_commencement.ex stages/1)"
    step: Store and build
    status: moved
  - pattern: "Same-day commencement stages follow the commencement rules' row order, so a re-read can swap two stages and move a digest with nothing changed (e.g. UK_ukpga_1974_40 s.105(1), SI 1991/2288 on 1991-11-01; UK_ukpga_1883_3, SI 1999/2657 on 1999-11-12)"
    category: stage-order-follows-store-order
    module: change_vocabulary/readers/amending_commencement.ex (stages/1)
    affected: 3 laws
    fix: "sort the stages by date, then commenced_by, in_force_for, qualification"
    step: Commencement reader
    status: open

artifacts:
  - backend/test/support/module_reach.ex
  - backend/test/sertantai_legal/architecture/module_reach_test.exs
  - backend/data/reports/store-and-build/wwc-*
  - .claude/skills/store-build-check/SKILL.md
  - docs/lat-change-pipeline/WORKFLOW.md

depends_on:
  - 2026-11-30-waste-water-and-climate-measures.md

enables:
  - 'Waste, Water and Climate: Labels side by side (step 12)'
---

# Session: Waste, Water and Climate: Store and build (CLOSED)

## Problem

Step 11 for the round. The change register must be repeatable, fast enough for a fix round and honest about staleness. The round's 565 built laws are fresh. 169 other built laws are stale on the Merge and Evidence stamps (13 of them golden laws). #212 (`ModuleReach` blind to all but a file's last module) and the same-day stage order are parked here. Plan: `/var/home/jason/.claude/plans/gleaming-doodling-matsumoto.md` (approved 2026-11-30).

## Todo

- ✅ 1. Measure: session, meta row, the two already-fixed bugs logged, stale baseline saved (`data/reports/store-build/wwc-stale-before-2026-11-30.txt`)
- ✅ 2. Fix #212 test first; coverage tests; stamp what they name; staleness again
- ✅ 3. Fix or re-park the same-day stage order (re-parked: Commencement reader)
- ✅ 4. Restore point; re-read stale readings by mode; `--build --stale` (refold of switched labels only on Jason's go)
- ✅ 5. Build A: `--check` on the round, digest A
- ✅ 6. Build B, digest B, `cmp`; `lat.stale --strict --switched`; golden from inputs; sample seed 1131 twice + 3 by SQL; `mix test`
- ✅ 7. Step close
- ✅ 8. Close: skill history, WORKFLOW §11, frontmatter, index, meta row, commits, pickup, step report

## Dependencies

- ✅ Measures closed and pushed (07b5797f)

## Parking list

- Commencement reader: stage-order-follows-store-order — same-day stages follow the rules' row order (`amending_commencement.ex` `stages/1`)

## 1. Measure

Baseline (`mix lat.stale --list`, 2026-11-30):
- round: 565 built, 0 stale; 565 labels stale (`labels_version`, old path, left to Switch-over);
- switched families: 0 of 527 labels stale;
- other built laws: 169 of 1,261 stale, all `code_version`; reader reasons commencement 146, extent 99 (919 amending laws on old extent code, 108 not read), amending 64. Families: Building Safety 43, Consumer / Product Safety 40, Road Safety 26, Town & Country Planning 25, Nuclear 21, Plant Health 5, Coronavirus 5, Forestry 3, none 1. 13 are golden laws.

## 2. #212

`module_reach_test.exs` failed first (dozens of files missed across multi-module files). With every module in a file followed, the coverage and stage-split tests found one file missing from seven versions: `id_field.ex`, which builds the affecting law's name in `ChangesFeed`. It is stamped in `Version`, `FoldVersion`, `FeedVersion`, `FeedPatterns.Version`, `MarkupPatterns.Version`, `ReadVersion.Clause` and `ReadVersion.Effects`. 54 architecture tests pass (eb809d52).

Stamps moved, as #212 foresaw: 1,261 of 1,261 builds stale (`code_version`), commencement reader 1,239, switched labels 527 of 527 (`fold_version`). Nothing that shapes a reading changed, so a re-read and rebuild should give the same digests: that comparison is evidence in itself.

## 3. Same-day stage order

The stages are built in `readers/amending_commencement.ex` (`stages/1`), in the order of the commencement rules' entries. That is the Commencement reader's code, so the bug is re-parked there. It moves a digest only across a re-read, never between two builds.

## 4. Re-read and rebuild (Jason's go, 2026-11-30)

- **Digest before** (scratchpad `pre.tsv`): 1,261 built laws, taken before any rebuild, to compare with after.
- **Restore point** `2026-11-30-store-and-build-wwc` (NAS): commencement_rules 84,580; extent_rules 15,097; amendment_rules 70,153; provision_changes 400,511; provision_change_claims 3,298,247; lat_events 114,451; lat_label_timeline 768,454.
- **Re-read lists** (`data/reports/store-and-build/wwc-reread-*.txt`, the stale rules the built laws read, by mode): feed rules 159 commenced Acts; orders 17 laws (`--held`); own clauses 1,325 LAT laws and 2,127 without LAT; then `lat.amending --read --stale` and `--extents --stale --cached`. No fetch.
- **Re-read results** (`wwc-reread-*.log`, `wwc-reread-summary.txt`), every mode exit 0, no errors, about 14 min in all:
  - feed rules: 159 Acts, 1,079 instruments, 58,992 rules, all unchanged (stamp only), 149 s;
  - orders `--held`: 17 laws, 44 orders, 538 rules, 7 s;
  - own clauses: 1,325 LAT laws, 1 written (3 rules), 48 s; 2,127 without LAT, none written, 189 s;
  - `lat.amending --read --stale`: 292 amending laws, 86 changed (rules 5,989 → 7,789), 224 s: the 169 laws stale before this step;
  - `--extents --stale --cached`: 761 laws, 212 s.
- **`lat.stale` after the re-read:** 0 on a reader. The inputs that moved (amendment rules 80, extent rules 83, commencement rules 3, law text 7) are all outside the round and the switched families (Consumer / Product Safety 23, Building Safety 22, Town & Country Planning 21, Road Safety 15, Nuclear 12, 8 others).
- **The build without a refold:** `--build --stale` would refold all 527 switched laws (their fold stamp moved). So the changes are rebuilt with `--build --laws` (the 1,261, `wwc-build-stale-laws.txt`), and the switched labels' dry run goes to Jason before any refold.
- **The rebuild:** 1,261 laws in 1,024.5 s (2 workers; the guard chose them), 0 failed (`wwc-build-all.log`). `lat.stale`: 0 of 1,261 built laws stale.
- **Digests before and after** (`wwc-A0.tsv` against the pre-rebuild copy): 87 moved. 86 are among the 169 stale before this step, whose inputs moved at the amending and extent re-reads. The one other is UK_ukpga_1883_3: its 73 changes are identical, and of its 697 claims one differs, a same-day `stages` list in another order (SI 1999/2657, 1999-11-12). That is the parked `stage-order-follows-store-order` class, now with the Commencement reader. Nothing else moved: the #212 stamp change altered no output.
- **The switched labels' dry run** (`lat.label_switch --family F --stored`, each of the 8 switched families; `wwc-switched-dry-run.txt`): 527 laws, 98,000 rows, **0 differ**; today's statuses identical in every family. Jason: refold (2026-11-30). `--build --stale` then refolds them (identical rows, new fold stamp).
- **The refold:** `--build --stale`, 0 built laws stale, 527 switched laws folded again in 422.7 s, 0 failed (`wwc-build-stale-refold.log`). `lat.stale --strict --switched` exit 0: 0 of 1,261 built laws, 0 of 527 switched laws' labels stale. The 1,117 old-path labels left (the round's 565 among them) are for Switch-over.

## 5. Build A (`--check` on the round)

`wwc-build-a-check.log`, `wwc-check-summary.txt`. Build A: 565 laws in **175.1 s** (4 workers), 0 failed; the whole `--check` (build, golden from the store, nine gates, the label fold over 108,897 rows) 2,730 s. Golden from the store **27/27**. Gates: PASS Feed reader, Markup reader, Commencement reader, Amending-law reader, Merge, Evidence, Label fold; FAIL Sources (27, parked with Sources) and Extent reader (9, parked with the Extent reader): the two known, nothing new. Exit 1 is those two.

## 6. Build B and the checks

- **Build B** (`--build`): 565 laws in **194.4 s**, 0 failed. Digest A (`wwc-A.tsv`) and B (`wwc-B.tsv`): `cmp` **identical**.
- **Golden from inputs:** **27/27** (275 s).
- **Staleness sample** at seed 1131, drawn twice (`wwc-stale-sample-a.json`, `-b.json`): `cmp` **identical**. 20 built, 10 unbuilt. Change register (code a018ade6a5a6): 0 of 1,261 built laws stale; switched families 0 of 527.
- **Three items by SQL**, all as the sample says:
  - UK_eur_2020_1079 (fresh): latest `changes_built` event at code a018ade6a5a6, 50 changes = 50 rows in `provision_changes`; `amendment_rules` max `read_at` where amends it 2026-11-28 12:05:30.898 and `commencement_rules` over it and SI 2025/367 2026-11-23 06:48:06.377, both equal to the event's inputs.
  - UK_wsi_2004_1606 (fresh): 36 changes = 36 rows; no amendment rules amend it (input null); commencement 2026-11-23 06:47:58.495 equal.
  - UK_ukpga_2003_40 (`no_build`): 8 LAT rows, 0 changes, no build event.
- **`mix test`:** 13,111 of 13,112, one failure: the new #212 test timed out (60 s) under the full suite's load, as each `ModuleReach.source/1` queued on the file server for the working directory (0.6 s alone). Fixed in-step (d366df43): each module's source is worked out once per `reach`; 70 architecture and census tests pass, the hooks passed.
- **Build time:** about 3 minutes for the round's 565 laws, 17 minutes for all 1,261 built laws (2 workers), 7 minutes to refold the 527 switched labels. Jason: accepted (2026-11-30).

## 7. Step close

`wwc-step-close-2026-11-30.txt` (Jason's go, 2026-11-30): FAIL on the four inherited items only — Sources 27 (Sources), Extent reader 9 (Extent reader), checked rows 51 (744: match 645, known 47, changed 51, upstream 1; traced, as Measures), stale laws 565 (the round's old-path labels, for Switch-over; change register 0). Seven gates PASS. Bugs by owner: this step fixed 4 (one moved), left open 0, passed to the Commencement reader 1.

## 8. Close

Docs changed: WORKFLOW §11 (the round's note) and the `store-build-check` history; no rule decided (RULES unchanged), no table or term changed. The Parking list's one item is the Commencement reader bug in the frontmatter.

## Step report

**Verdict: PASSED on its own pass rule; the step close fails only on the four inherited items.**

| Pass rule | | Figure |
|---|---|---|
| Repeatable | ✅ | 565 digests identical across two builds |
| Timed | ✅ | 175 s and 194 s for the round; accepted |
| Not stale | ✅ | 0 of 1,261 built laws, 0 of 527 switched labels |
| Gates | ⚠️ | 7 pass; Sources 27 and Extent reader 9 fail, already parked |
| Golden | ✅ | 27/27 from the store and from inputs |
| Hand check | ✅ | sample at seed 1131 identical twice; 3 of 3 right by SQL |
| Parked items | ✅ | the stamp gap fixed; stage order passed to the Commencement reader |
| No regression | ✅ | mix test clean after one test fixed; switched families' gates pass |
