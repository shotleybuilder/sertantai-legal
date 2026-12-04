---
session: 'Round 4 readiness: stamp reach by function'
type: feature
status: active
opened: '2026-12-04'
plan: ~/.claude/plans/gleaming-doodling-matsumoto.md   # approved 2026-12-04 (after the plan review)
---

# Session: Round 4 readiness: stamp reach by function (ACTIVE)

## Problem

Each pipeline stamp hashes whole files, so an edit to any function in a stamped file stales every law that stamp covers, even a function the stage never runs. #219 added `Store.counts/0`, used only by the label switch, and that alone staled all 1,250 builds. `ParserVersion` hashes the whole `mix.lock`, so an Ash and Ecto bump staled 1,442 parses. Jason chose to break the round 4 rule and lay this foundation first (2026-12-04). Round 4: Sources is suspended until it lands.

## Todo

- ⬜ Measure: session doc and meta note; issue (Jason's go); stamp storage columns confirmed in code (the plan's Design 4 table); dynamic calls counted per stamp from the BEAM; `lat.stale` baseline (`stamp-reach-0.txt`)
- ⬜ Fix, test first: `SourceVersion.Reach` and `hash: :reach` (pass item 1)
- ⬜ Fix, test first: `mix lat.stamps --reach`, then the stamps moved one commit each, in the table's order, with the architecture tests and pass item 3 at each
- ⬜ Fix, test first: `ParserVersion` `deps:` (pass item 5)
- ⬜ Fix, test first: `mix lat.restamp`, with `legacy/0` and the parser history (hand-built stamps, a temp git repo)
- ⬜ Settle (Jason's go): dry run with counts; restore point; write; `lat.stale` against the baseline (pass item 4); `legacy/0` removed after
- ⬜ Check: `mix test`, Credo, format, codegen; extended golden; hooks
- ⬜ Close: RULES, WORKFLOW, `scraper/CLAUDE.md`; meta note and the Sources Decision 2 pointer; session close; push on Jason's go (with bcb1f3e7, 126ff087, facf09cf)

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

## Plan review

Done by `sertantai:plan-reviewer` (Fable) on the first draft: 3 Blockers, 4 Majors and 1 Nit, all taken. The plan's last section has the triage.

## Parking list

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| 2026-12-04 | sertantai:plan-reviewer | Fable | review of the first plan draft | 65,972 | 8 findings, all taken into the plan |
