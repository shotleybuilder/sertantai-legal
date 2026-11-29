---
session: 'Waste, Water and Climate: Evidence'
status: closed
lane: build
opened: 2026-11-29
closed: 2026-11-29
outcome: partial
family: Waste, Water and Climate (round)
step: Evidence

summary: >
  Evidence now takes legislation.gov.uk's value over the law's text where they differ like for like (operation and level where the feed places the effect, the amendment date with its partly flag and commencing law, the feed's effect extent as the bound, capped by the amending law's own extent), with a register for proven errors. All five Evidence gates and Merge's gate PASS, golden 27/27, after four rebuilds with none failed.
  The step close fails only on inherited checks: Sources 19, Extent reader 9, checked rows 51 (52 at Merge), stale labels 565.

decisions:
  - what: "Decisions 1-3: legislation.gov.uk's value over the law's text where they differ, unless proven wrong (operation and level placed on the row; amendment date with partial and commenced_by; feed effect extent bounding first)"
    why: "RULES amending-legislation-gov-uk-first-where-it-speaks, extent-feed-first-where-it-speaks, feed-differences-are-patterns-by-feed-coverage (#203, #202, #200)"
    result: "RULES section 7 legislation-gov-uk-over-the-law-where-they-differ; errors register legislation_gov_uk_errors.json (empty), a per-law build input"
  - what: "Decision 4: the gate's groups named by shape, written as keys"
    why: "a dry run of why the winner won covers the widest groups in code; nothing read twice"
    result: "evidence.json 99 -> 393 entries, added only"
  - what: "Decision 5: the feed's earlier partial stage keeps its own commencing law; like-for-like counts it no disagreement"
    why: "the stage and the commencing law go together (stages-go-with-the-date)"
    result: "fixed test first, then rebuilt; conflicts are worked out on read, so the gate showed it at once"
  - what: "Stamp gap: this step's dependency only; the rest parked (#212)"
    why: "ModuleReach follows only a file's last module; fixing it exposed 8 stamps, other steps' code"
    result: "Evidence.Resolved and Conflicts.Report split out; conflicts.ex and evidence/resolved.ex in Version and FoldVersion"
  - what: "Decision 6: the amending law's extent is a ceiling on the feed's effect extent (their overlap)"
    why: "no law changes what lies beyond its extent: the GB-only Mines Regulations 2014 against the feed's E+W+S+NI broke two checked rows (596 changes store-wide)"
    result: "territory moved on 323 changes in the five families; checked rows 54 -> 51; golden 27/27"
  - what: "Decision 7: this step names Merge's 21 operation-differs groups its rules moved"
    why: "the cause is this step's rule; MergeReview.propose/3 named all 21, 0 by hand"
    result: "merges.json 779 -> 800 entries, added only; Merge's gate PASS"

metrics:
  strata_after: { round: "V 1,318 D 304 A 21,965", fire: "V 219 D 34", ep: "V 460 D 93", maritime: "V 116 D 9", occupational: "V 125 D 17" }
  strata_baseline: { round: "V 1,248 D 304", fire: "V 227 D 34", ep: "V 440 D 93", maritime: "V 92 D 9", occupational: "V 122 D 17" }
  gates: { evidence_five: PASS, merge: PASS, golden: "27/27", checked_rows_changed: 51 }
  rebuilds: { count: 4, failed: 0, laws: 1092, labels_refolded: 527 }

lessons:
  - title: Golden and the checked rows caught what the in-memory preview could not
    detail: "The preview showed the winners moved but not whether they were right: golden caught a territorial sunset read as repealed in part (Coronavirus Act s.78), the step close two checked rows (a GB-only revoker given NI). Run golden and the checked rows on the previewed values before a rebuild."
    tag: data
  - title: A feed-first rule needs the primary's limits as ceilings
    detail: "legislation.gov.uk first where it speaks still cannot exceed what the amending law can reach; its own extent caps the feed's effect extent. State a rule's ceilings when it is decided."
    tag: data
  - title: A rule change in one step moves the next step's gate
    detail: "Merge's gate inherits by the chosen values, so Evidence's overrides opened 21 Merge groups; the step close's rerun of earlier gates found them."
    tag: tooling
  - title: ModuleReach follows only a file's last module
    detail: "conflicts.ex was in no version while the build decided overrides through it; nested modules in one file hide dependencies from the stamps (#212)."
    tag: tooling

bugs:
  - pattern: "A substitution's quote re-listing numbers the provision already holds is read as inserting them; the feed (substituted) is right and now wins (e.g. EPA 1990 s.153(1)(b)-(zz) by SI 2015/479 art.2; (aaa), dropped from the quote, read as substituted, not repealed)"
    category: quote-new-numbers-already-held
    module: amendment/ (Amendment.Reader, the quote new-numbers rule)
    affected: "about 50 changes, 1 amending law (EPA 1990); store-wide not counted"
    fix: "a number the quote makes that the provision already holds is substituted; one the quote drops is repealed"
    step: Amending-law reader
    status: open
  - pattern: "A law's own commencement read as bringing provisions in partly where legislation.gov.uk's feed says complete on the same day (e.g. SI 2012/2079 reg.51, the feed 'complete + purposes')"
    category: own-commencement-partly-against-feed-complete
    module: commencement/ (own clause, partial)
    affected: "42 changes in 3 laws (SI 2012/2079 35, SI 2024/1332 6, SI 2015/1469 1)"
    fix: "read the clause's purposes against the feed's complete record; partly only where the clause keeps purposes back"
    step: Commencement reader
    status: open
  - pattern: "ModuleReach follows only a file's last module, so code stamps miss files their code reaches and the coverage tests can't see it (e.g. evidence.ex: Version missed conflicts.ex)"
    category: module-reach-last-module-only
    module: test/support/module_reach.ex; the stamps it exposes
    affected: "8 stamps; the build's own part fixed here (8f177833)"
    fix: "group modules by file and follow each; then complete each stamp and re-read or rebuild what moves"
    step: Store and build
    status: open
    issue: 212
  - pattern: "Evidence takes the law's text first for operation and level where legislation.gov.uk speaks"
    category: amending-legislation-gov-uk-first-not-built
    module: change_vocabulary/evidence.ex
    affected: "846 in the round"
    fix: "built (Decision 1): the feed's operation and level placed on the row override the law's where they differ"
    step: Evidence
    status: fixed
  - pattern: "An amendment's date: where the commencement and the feed differ, Evidence picks the commencement"
    category: amendment-date-feed-first
    module: change_vocabulary/evidence.ex
    affected: "880 changes in about 60 laws"
    fix: "built (Decision 3): the feed's date with its partly flag and commencing law"
    step: Evidence
    status: fixed

artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/evidence.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/evidence/resolved.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/conflicts.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/conflicts/report.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/legislation_gov_uk_errors.ex
  - backend/test/fixtures/evidence/evidence.json
  - backend/test/fixtures/evidence/legislation_gov_uk_errors.json
  - backend/test/fixtures/merge/merges.json
  - docs/lat-change-pipeline/RULES.md
  - docs/lat-change-pipeline/WORKFLOW.md
  - .claude/skills/evidence-check/SKILL.md
  - backend/data/reports/evidence/wwc-*-2026-11-29.txt

depends_on:
  - 2026-11-29-waste-water-and-climate-merge
  - 2026-11-29-merge-retrospective

enables:
  - "Waste, Water and Climate: Label fold"
---

# Session: Waste, Water and Climate: Evidence (CLOSED)

## Problem

The round's changes are merged (Merge closed partial, `bf782c17`). Evidence still takes the law's text first on every attribute (RULES §7 `primary-first-derived-fills`), against three decided rules that put legislation.gov.uk first where it speaks: operation and level (#203), extent (#202) and amendment dates (#200's Evidence half). The round's gate has 215 groups not named.

## Todo

- ✅ 1 Measure: the five baselines (`wwc-*-gate-strata-0`); `mix lat.evidence_check --preview` (a candidate table resolved in memory) sizes each decision
- ✅ 2 Find: the decisions' shapes read in the sources (the gate's 215 groups are read by shape in todo 6, after the rebuild, since the decided rules move their winners)
- ✅ 3 Decisions for Jason: 1 operation and level (#203), 2 extent (#202), 3 amendment dates (#200, #210 A6), any `fix:` class; other steps' faults parked
- ✅ 4 Fix, test first: the decided table and the errors register, RULES §7; preview the winners and the switched families' labels; the pre-flight with the step close's cheap checks
- ✅ 5 Rebuild (on Jason's go): restore point, the five families
- ✅ 6 Settle: names after the rebuild (dry run, then `evidence.json`), five gates
- ✅ 7 Check: golden 27/27, `mix test`, Credo diff, strata, winners, gaps
- ✅ 8 Step close (on Jason's go), docs, commits, the step report

## Dependencies

- ✅ Merge closed (`bf782c17`); its retrospective (#210)

## Pass rule (fixed, plan approved 2026-11-29)

1. The round's Evidence gate PASS (every group named in `evidence.json`).
2. The four switched families' gates PASS.
3. No regression: V and D no higher than the baseline unless a decided rule explains it; winners moved listed by attribute and family.
4. Golden 27/27. A broken golden provision is read in the law; a proven legislation.gov.uk error goes to the errors register with its proof; golden is never edited.
5. `mix test` no new failures; Credo diff and hooks clean.
6. Published: winners by source per attribute, gaps, a quality statement.
7. The switched families' label change previewed before any rebuild that refolds them.
8. The step close recorded, each failure parked with its owner.

Triage size: 10 changes or 2+ amending laws. Frozen: `golden.exs`, `disagreements.json`, `merges.json`, checked rows, existing `evidence.json` entries (add only). No agent QA.

## Baselines (2026-11-29, before any change)

| Family | V | D | A | Gate |
|---|---|---|---|---|
| Round | 1,248 | 304 | 22,035 | FAIL: 494 groups, 215 not named |
| Fire and OH&S | 227 | 34 | 4,611 | FAIL: 91, 13 not named |
| ENVIRONMENTAL PROTECTION | 440 | 93 | 6,286 | FAIL: 180, 26 not named |
| Maritime Safety | 92 | 9 | 3,599 | FAIL: 61, 7 not named |
| OH&S: Occupational / Personal Safety | 122 | 17 | 3,342 | FAIL: 59, 13 not named |

The round's V by attribute: operation law_text/feed 646, law_text/markup 215; date commencement/feed 143; level law_text/feed 136, law_text/markup 111; commenced_by 98; partial 81; territory and the rest 21. Reports `backend/data/reports/evidence/wwc-*-gate-strata-0-2026-11-29.txt`.

## Measure (todo 1): the preview

Commit `223c73cd` (hooks clean; change_vocabulary 4,218 tests pass):
- `Evidence.resolve/4` takes its rules as data: the table, the bound's sources and the overrides (`Evidence.rules/0`; the build's defaults resolve as before).
- `EvidencePreview.feed_first/2` makes a candidate. Where the winner is the law's text and legislation.gov.uk gives another value, legislation.gov.uk's value is used: its own entries in the table's order, with their conditions. Where they agree, the law's text stays the winner, with its primary tier. `:bound` puts the feed's effect extent first.
- `mix lat.evidence_check --preview NAME,… --diff FILE` resolves the stored claims again in memory. Its residual against the stored values is at most 9 changes a family (markup facts not loaded).
- **The stamp:** `evidence.ex` is in the build's version, so every built law is now code-stale although its output is unchanged. The step's rebuild (todo 5) clears it.

Two shapes were tried and dropped, and the drops shape the decisions:
- **Putting legislation.gov.uk first in the table** moved thousands of agreeing changes off the law's text (14,375 operations in the round) and turned their tiers derived. The rules ask for legislation.gov.uk's value where they differ, not for the law's agreeing claim to stop counting.
- **The feed's operation on every row its event reaches:** 353 of the round's 491 "inserted → substituted" were the feed's substitution of a parent, lent by Merge to a child the quote makes (WIA s.42(1A)(a) by asp 2024/15 s.2(20)(a)). The feed's operation speaks for the provision it places the effect on, as its level already does (`:placed_here`).

Reach (values that change; `backend/data/reports/evidence/wwc-preview-1-2026-11-29.txt`):

| Family | Operation | Level | Date (and partial, commenced by) | Extent and application |
|---|---|---|---|---|
| Round | 405 (feed 315, markup 90) | 239 | 242 (partial 99, commenced_by 98) | 1 |
| Fire and OH&S | 116 (markup 89) | 27 | 93 (76, 25) | 0 |
| ENVIRONMENTAL PROTECTION | 155 | 55 | 57 (12, 17) | 15 |
| Maritime Safety | 37 | 14 | 28 (22, 3) | 0 |
| OH&S: Occupational / Personal Safety | 76 (markup 66) | 22 | 22 (15, 0) | 3 |

- **Extent** reaches almost nothing: a feed extent narrower than the provision already wins the territory (`{:feed, :effect_extent, :narrower_than_provision}`), and where the law's extent is narrower than the feed's it rarely cuts below the provision's own extent.
- **The round's operation moves by shape:**
  - repealed → repealed_in_part 164 (feed);
  - substituted → inserted 101 (feed) and 44 (markup);
  - inserted → substituted 29 (feed) and 20 (markup);
  - repealed → inserted 19 (markup).

  The markup's moves are the doubtful side: it wraps a substitution's new numbers as one Substitution (Fire and OH&S: Evidence), and in Occupational 49 are "repealed → inserted" by the markup.
- **The round's dates:** 242 amendments, none an own commencement (Merge now joins those), in 109 laws. The feed is later on 121 and earlier on 121. WIA 1991 has 59, NISI 2006/3336 55.

## Find (todo 2), first part: the shapes behind the decisions

The preview's operation moves (789 in the five families) were split by the law's level and the feed's qualification (`op2-detail.tsv` in the scratchpad), and one example of each doubtful shape was read in the sources:
- **The law's "words repealed" against the feed's "repealed in part" (92; and 90 of the 137 level moves are the same changes):** one event in two vocabularies. WRA 1991 s.17(4) by 1994 c.39 Sch.14 (the repeals table repeals words); the feed calls it "repealed in part", placed on the provision. No real disagreement: the law's reading is more exact, and taking the feed's would make a words repeal a partial repeal of the provision (in force partly).
- **The feed's "in part" qualified by territory, purposes or provisions (about 150):** the feed is right. WIA 1991 s.48 by 2014 c.21 Sch.7 para.57: repealed "for certain purposes", and the markup keeps the text.
- **The feed's "inserted" against the law's "substituted" (about 130):** the feed is right. asp 2002/3 s.29C by asp 2005/3 s.21(1): "for section 29 there is substituted" sections 29 to 29E. 29C is a new number, which the law's own rule `quote-new-numbers-are-inserted` would read as inserted: an Amending-law reader miss.
- **The markup against the law (about 180, none with the feed placed on the row):** the markup is wrong where read. 1996 c.37 s.9(4)n1 by 2003 c.37 s.42(5): the law's "repealed" is the ending the quote no longer makes (Merge, Decision 3), and the markup's "inserted" belongs to the new s.9(4B), where the feed places it. In Fire and OH&S: Evidence, the markup's one Substitution wrapping a substitution's new numbers was wrong 7 times in 8.
- After those rules, the feed overrides the law's operation on **247 changes in the round** (substituted → inserted 101, repealed → in part qualified 95, inserted → substituted 30, the rest 21). In the switched families: ENVIRONMENTAL PROTECTION 130, Maritime 30, Fire 20, Occupational 7.

## Decision 1: operation and level (#203)

- **Question:** how does legislation.gov.uk come first for a change's operation and level?
- **Rule served (quoted):** RULES `amending-legislation-gov-uk-first-where-it-speaks`: "Where legislation.gov.uk (the feed, else the change markup) gives a change's operation or level, its value is used, unless the amending law's own words prove it wrong (a legislation.gov.uk error, with its proof)."
- **Aim:** `binds-on-date`, `fix-where-owned`.
- **Options:**
  - (a) **As measured (recommended):**
    - legislation.gov.uk's value is used where it differs from the law's text; where they agree, the law's text stays the winner and its tier stays primary;
    - the feed's operation speaks only for the provision it places the effect on, as its level does;
    - the law's "words repealed" and the feed's "repealed in part" are one reading: neither the operation nor the level is overridden;
    - the markup does not override the law's text. **This narrows the rule's "else the change markup"**: the markup was wrong on both shapes read;
    - `by` stays the law's;
    - legislation.gov.uk's proven errors go in one register, `test/fixtures/evidence/legislation_gov_uk_errors.json` (law, row, attribute and the proof in the law's words), empty to start.

    Reach: the round 247 operations, level about 60.
  - (b) The rule as written, the markup included: about 180 more changes take the markup's value, and on the readings above those are wrong.
  - (c) No build: the label keeps the law's text, and RULES is reconciled.
- **Recommendation:** (a). It obeys the rule where legislation.gov.uk is right on every shape read, and keeps the law's reading where legislation.gov.uk's says the same thing in other words or comes from the markup's wrapping. The markup's narrowing goes into RULES with this evidence.
- **Decided (Jason 2026-11-29):** "legislation.gov.uk's, with two exceptions (Recommended)": (a).

## Decision 2: extent (#202)

- **Question:** does the feed's effect extent come first in bounding a change?
- **Rule served (quoted):** RULES `extent-feed-first-where-it-speaks`: "Where legislation.gov.uk's feed gives a change's effect extent, the feed's extent is used, unless the amending law's own words prove it wrong."
- **Aim:** `binds-on-date`.
- **Reach:** 19 changes in five families (the round 1, ENVIRONMENTAL PROTECTION 15, Occupational 3). A feed extent narrower than the provision already wins the territory today, and the law's narrower extent rarely cuts below the provision's own.
- **Options:**
  - (a) **Build it as written (recommended):** the feed's effect extent first in the bound, the Extent reader's where the feed gives none; application (`law_text territory`) stays the law's, since it is a separate statement from extent.
  - (b) Build application too: no further reach in the preview's figure.
  - (c) No build: RULES records that the table already gives the feed's narrower extent.
- **Recommendation:** (a). It is small and does as the rule says.
- **Decided (Jason 2026-11-29):** "Yes, as the rule says (Recommended)": (a).

## Decision 3: amendment dates (#200, Evidence's half; #210 A6)

- **Question:** where an amendment's commencement date and the feed's differ, which governs?
- **Rule served (quoted):** RULES `feed-differences-are-patterns-by-feed-coverage`. You decided at Merge: "Feed date wins unless proven wrong. That's what Feed first means. Reader used when there is no Feed."
- **Aim:** `binds-on-date`.
- **Reach:** the round 242 amendments in 109 laws, the feed later on 121 and earlier on 121; the switched families 57 / 93 / 28 / 22.
- **Options:**
  - (a) **The feed's date where they differ (recommended):**
    - the "partial" flag and the commencing law go with the date's source, as the stages already do (`stages-go-with-the-date`): the round's partial 99 and commenced_by 98;
    - a proven feed error keeps our date: amendments go in the new register (Decision 1), own commencements stay in `feed_errors.json`;
    - #210 A6's answer: a commencement record that gave way keeps no claim beside the feed's, since its date, partial and commencing law are the feed's now.
  - (b) The feed's date only, partial and commenced_by left to the table: 99 partial flags would come from a source whose date is not the one used.
  - (c) No change.
- **Recommendation:** (a). It is your Merge ruling, carried to amendments.
- **Decided (Jason 2026-11-29):** "Yes, with its partly flag and commencing law (Recommended)": (a).

## Fix (todo 4): the decided rules built

- **Built** (test first; 14 new or restated tests failed first, now 4,288 pass in change_vocabulary and architecture):
  - `Evidence` `@overrides`: operation and level from the feed where it places the effect; date from the feed; no markup entries.
  - `@bound`: the feed's effect extent, then the law's extent.
  - The date taken from the feed brings its partial flag and commencing law (nil where the feed gives none).
  - The override fires only where `Conflicts.like_for_like?/5` calls it a disagreement (now public). So "words repealed" against "repealed in part" and the feed's earlier partial stage stay the law's, with no hand-written list.
  - `Conflicts` reports the disagreement whichever side wins. The markup's "inserted" for "substituted" stays agreement; the feed's is now a reported disagreement.
  - `LegislationGovUkErrors` reads `test/fixtures/evidence/legislation_gov_uk_errors.json` (empty; "LAW target attribute" to proof), passed by `Primary` into the build. It is a per-law input in `Store.Inputs` (`:legislation_gov_uk_errors`), and its module is in `Version`, its data not.
- **Restated tests** (the decided rule, not the old one): the law's text against markup and feed (the operation is now the feed's); the commencement over the feed (now with no feed date); the stages (the feed's date the same); the conflicts order (the feed placed elsewhere). `evidence_preview_test` runs on an explicit law-first base.
- **Winners moved against the stored values** (in memory, `--preview`; the line the rerun does not reproduce):

  | Family | operation to feed | level to feed | date to feed (commencing law) | territory |
  |---|---|---|---|---|
  | Round | 249 | 141 | 143 (41) | 1 |
  | Fire and OH&S | 20 | 9 | 18 (9) | 1 (0 values) |
  | ENVIRONMENTAL PROTECTION | 129 | 30 | 45 (12) | 0 |
  | Maritime Safety | 30 | 13 | 6 (3) | 0 |
  | OH&S: Occupational | 7 | 17 | 7 (0) | 3 |

- **V in memory** (round, conflicts): 1,571 to 1,506. The 65 fewer are law-against-markup reports on changes the feed now wins, where the markup agrees with the winner (level 46, operation 19). The law-against-feed report stands.
- **Credo diff:** no new issues.
- **RULES:** §7 `legislation-gov-uk-over-the-law-where-they-differ` (new). `primary-first-derived-fills` names its exceptions. `disagreements-reported-not-reconciled` reports whichever wins. The build lines of `extent-feed-first-where-it-speaks`, `amending-legislation-gov-uk-first-where-it-speaks` and `feed-differences-are-patterns-by-feed-coverage` are written.
- **Labels previewed** (scratch `label_preview.exs`: a renamed copy of `LabelSource` folding the re-resolved changes, old rules against decided; nothing written, the fold's code untouched):
  - Maritime Safety: 14 laws, 107 rows move (in force from 42, status 37, territory 36, changed by 35, commenced by 33).
  - Fire and OH&S: 14 laws, 72 rows (most UK_asp_2005_5, 34).
  - ENVIRONMENTAL PROTECTION: 13 laws, 784 rows; EPA 1990 592 of them (status 462, changed by 478). Two shapes, both the decisions':
    - EPA Part I ss.1-28, by 1999 c.24 Sch.3: the feed's whole repeal is in force only "for S." from 2015-04-01 (SSI 2015/74) and prospective elsewhere, so the feed's staged "repealed in part" is right. The law's text took the repeal as done; the label moves from repealed to partly in force.
    - s.153(1) by SI 2015/479 art.2: (b) to (zz) existed before (SI 1995/1085, 1995/3099), so the feed's "substituted", and "repealed" for (aaa), is right. The law's "inserted" is an Amending-law reader miss (the new-numbers rule on numbers already held).
  - OH&S: Occupational: 11 laws, 48 rows (REACH 23).
  - No fold errors in any family.

## Rebuild (todo 5)

- Restore point `wwc-evidence-rebuild` (provision_changes, provision_change_claims, lat_events, lat_label_timeline). The five families were rebuilt 17:53 to 18:01, 1,092 laws, 0 failed (`wwc-rebuild-1-2026-11-29.txt`). The switched laws were refolded by `--build --stale` 18:02 to 18:11: 527 labels, 0 failed (`wwc-relabel-1-2026-11-29.txt`). The stored values now reproduce the decided rules (the preview's residual is back to the 13 changes it never reproduced).

## Settle (todo 6): the gates after the rebuild, and the names' dry run

- **Gates** (`wwc-*-gate-strata-1`): not named round 231 (was 215), Fire 15 (13), EP 32 (26), Maritime 12 (7), Occupational 16 (13).
- **V rose** in every family (round 1,248 to 1,365). All of the rise is operation law against feed, law "substituted" against the feed's "inserted": 120 in the round (101 won by the feed, 19 by the law where the feed places it elsewhere), 24 in Maritime Safety. These used to be counted as agreeing and are now disagreements by the decided rule (A fell by the same). Law-against-markup fell (operation 215 to 196, level 111 to 65): those reports go where the feed wins and the markup agrees with it.
- **The names' dry run** (`settle_dry.exs`, in scratch: each unnamed group's changes sorted by why the winner won; no group of unknown shape):

  | Shape | Round | Fire | EP | Maritime | Occupational |
  |---|---|---|---|---|---|
  | the feed won (differs from the law) | 131 (476) | 14 (21) | 23 (69) | 11 (35) | 13 (20) |
  | the feed places the effect elsewhere (law won) | 11 (13) | 1 (1) | 3 (3) | 0 | 2 (2) |
  | both of those in one group | 8 (82) | 0 | 1 (9) | 0 | 0 |
  | the markup never overrides (law won) | 33 (50) | 0 | 2 (3) | 1 (1) | 1 (1) |
  | markup against feed, no law claim (table order) | 38 (174) | 0 | 2 (13) | 0 | 0 |
  | application stays the law's | 0 | 0 | 1 (7) | 0 | 0 |
  | dates agree; "partly" or commencing law differs | 10 (128) | 0 | 0 | 0 | 0 |

  (groups, with changes in brackets)
- **The last shape, read:**
  - Commencing law, 4 groups, 47 changes (2014 c.21 on WIA s.33A to C, asp 2013/5, 2010 c.29, 2021 c.30). The feed's commencing law is its earlier partial stage's (WIA s.33A: the feed 6 Apr 2015 partly by SI 2015/773; the law 18 Dec 2015 by SI 2015/1938). The date check already treats an earlier partial stage as no other date; the commencing-law check does not. It is Evidence's own like-for-like gap. The label is right (the law's full date and its commencing law), but the report is false.
  - Partly, 6 groups, 81 changes. Three are known limits RULES names (NISR 2007/194's table limits 36, WSI 2004/1488's territory paragraph 2, SI 2009/359's application exception 1). Three are an own commencement read "partly" where the feed says complete on the same day (SI 2012/2079 35, SI 2024/1332 6, SI 2015/1469 1). Those are the Commencement reader's.

## Decision 4: naming the gate's groups by shape

- **Question:** may the groups be named by their shape, as the dry run sorts them?
- **Aim:** `fix-where-owned` (the gate names who owns each difference); `binds-on-date`.
- **Rule served:** `legislation-gov-uk-over-the-law-where-they-differ` and `amending-legislation-gov-uk-first-where-it-speaks` (where legislation.gov.uk speaks, a reader's misread is a known limit and the feed the yardstick).
- **Options:**
  - (a) Each group keyed "cause @ amending law" in `evidence.json` with its shape's status: the feed won "known: legislation-gov-uk-speaks"; the feed elsewhere, the markup, the table order and application "known: by design" with the rule; the three named known limits by name; the three own-commencement "partly" groups "known: the Commencement reader's", parked there. Written by a checked script, sorted.
  - (b) As (a), but the feed-won shape is ruled in the gate's code (like the Amending-law reader's gate), with no keys written.
  - (c) Read every group by hand.
- **Recommendation:** (a). It is the plan's order (a dry run, then names written), and every key stays reviewable. (b) changes the gate in the step that is checked by it.
- **Decided (Jason 2026-11-29):** "By shape, written as keys (Recommended)": (a).

## Decision 5: the commencing law of the feed's earlier partial stage

- **Question:** fix the conflict check so the feed's commencing law on an earlier partial stage is no claim, as its date already is?
- **Aim:** `binds-on-date` (no label changes; the report is false).
- **Rule served:** `disagreements-reported-not-reconciled` (only like-for-like claims are compared).
- **Options:**
  - (a) Fix it test first in `Conflicts`. Then rebuild the five families again (about 8 minutes; labels unchanged) and drop the 4 groups.
  - (b) Name the 4 groups "known: by design" and park the fix.
- **Recommendation:** (a). It is Evidence's own class, 47 changes and four amending laws, over the triage size.
- **Decided (Jason 2026-11-29):** "Fix it, then rebuild (Recommended)": (a).

## Settle (todo 6), done

- Decision 5's fix (`2c3a667c`): conflicts are derived on read (`Evidence.derive/1`), so it moved no stored value. `--build --stale` found 0 laws stale and 0 labels to refold. V: round 1,365 to 1,318, Fire and OH&S 229 to 219.
- Names (Decision 4 (a), `settle_names.exs` in scratch, dry run then `--write`): 294 keys added to `evidence.json` (99 to 393), sorted; no existing entry changed. By shape: legislation-gov-uk-speaks 184, by design 95, both in one group 9, the Commencement reader's 6 (3 known limits by name, 3 parked).
- **Five gates PASS** (`wwc-*-gate-strata-3`).

## Check (todo 7)

- **Golden, first run: 26/27.** The Coronavirus Act 2020 s.78 broke. Its s.89(1) sunset repeals s.78 for E+W+S (the law's text gives the territory), and the feed writes "repealed in part". The override made the territorial repeal a partial one, so Wales was never taken out. That is one reading, as "words repealed" is, so `like?/5` treats it as no disagreement (`e6e1bc98`). It moved no stored value in the five families.
- **The stamp gap found on the way.** The build has decided overrides through `Conflicts` since Decision 1, but `conflicts.ex` was in no version, because `ModuleReach` follows only a file's last module (`evidence.ex`: `Resolved`). Fixing `ModuleReach` exposed 8 stamps (Jason: this step's dependency only, the rest parked, #212). So `Evidence.Resolved` moved to its own file, `Conflicts.Report` (the checks' report, reader code) was split out with its 7 callers migrated, and `conflicts.ex` and `evidence/resolved.ex` are now in `Version` and `FoldVersion`. `ChangeStaleness` compares the errors register as an input, missed in `2aa73093` and found by the full suite (`8f177833`).
- **Rebuild 3:** restore point `wwc-evidence-rebuild-2`, then 1,092 laws and 527 labels 19:32 to 19:48, 0 failed.
- **After it:** five gates PASS (`wwc-*-gate-strata-4`). V: round 1,318, Fire 219, EP 460, Maritime 116, Occupational 125. D is unchanged in every family. **Golden 27/27** (`wwc-golden-2`). `mix test`: the full suite's one failure (staleness inputs) fixed; the affected tests pass. Credo diff: no new issues.

## Step close (todo 8), first run

- `wwc-step-close-2026-11-29.txt`: FAIL. Evidence PASS. Sources 19, Extent reader 9 and stale laws 565 are as at Merge's close. Two results are this step's doing:
  - **The Merge gate, 21 groups "operation differs"** (it passed at Merge's close). Merge's gate flags any change with an operation conflict and inherits the Amending-law reader's statuses by the chosen values; since Decision 1 those values and the conflicts moved (law inserted against feed substituted 84, law substituted against feed inserted 50, the markup 18, others 12). `merges.json` is frozen for this step.
  - **Checked rows 52 to 54:** SI 2008/1597 reg.27(2)(e) and (h), revoked by the Mines Regulations 2014 (SI 2014/3248). The feed's effect extent is E+W+S+NI; the Regulations' text is `RestrictExtent="E+W+S"` throughout (98 marks), so the feed bounding first takes the rows out of NI too, which is wrong.
- **The shape behind the checked rows:** the feed's effect extent includes NI and the amending law's own extent does not. 596 changes in 68 laws, 45 amending laws (SI 2014/3248 121, SI 2013/3135 83, SI 2022/8 54).

## Decision 6: the amending law's extent as a ceiling

- **Question:** where the feed's effect extent is wider than the amending law's own extent, does the law's extent cut it?
- **Aim:** `binds-on-date` (a revocation by a GB-only law must not end the provision in NI).
- **Rule served:** `extent-feed-first-where-it-speaks` ("unless the amending law's own words prove it wrong"). An amending law cannot change what lies beyond its own extent, so its extent clause is that proof wherever the feed is wider.
- **Options:**
  - (a) The bound is the feed's effect extent cut to the amending law's extent where both speak (their overlap). The feed still narrows where it is narrower, and still bounds alone where the law is silent. Test first, then rebuild the five families and refold (about 15 minutes).
  - (b) Errors register entries, one per change (596), each with its proof.
  - (c) No change: the 596 bound by the feed, two checked rows wrong.
- **Recommendation:** (a). It is the rule's own exception, read once in code, not 596 times by hand.
- **Decided (Jason 2026-11-29):** "Yes: the overlap of the two (Recommended)": (a). Built test first (`86a559b7`), RULES (`8f21abd4`); in-memory reach: territory moved on 92 round changes, 68 Fire, 6 EP, 2 Maritime, 155 Occupational (the law's extent where the feed is wider). Restore point `wwc-evidence-rebuild-3`, rebuild 4 20:50 to 21:10, 1,092 laws and 527 labels, 0 failed.
## Decision 7: the Merge gate's 21 groups

- **Question:** who names the 21 "operation differs" groups this step's rules moved?
- **Aim:** `fix-where-owned`.
- **Options:**
  - (a) This step names them in `merges.json` (lifting its freeze for these 21 only) by the same shapes as Decision 4. The Merge gate passes again.
  - (b) Park them with Merge; the step close records them as caused here.
- **Recommendation:** (a). The cause is this step's rule, and the shapes are those already named in `evidence.json`.
- **Decided (Jason 2026-11-29):** "This step, by shape (Recommended)": (a). `mix lat.merge_check --gate --dump` proposed all 21 by `MergeReview.propose/3` (one event; the operation is the Amending-law reader's and Evidence's), 0 to read by hand; added, sorted, nothing changed (`a74611d7`, 779 to 800 entries).
## Step close (todo 8), second run

- `wwc-step-close-2-2026-11-29.txt`: Feed, Markup, Commencement, Amending-law readers, **Merge** and **Evidence** PASS. Inherited and unchanged: Sources 19, Extent reader 9, stale laws 565 (labels version on unswitched laws; change register 0). Checked rows **51** (52 at Merge's close; the two Mines rows back, one more matching), the rest as at Merge.
- After Decision 6: golden **27/27** (`wwc-golden-3`); five gates PASS (`wwc-*-gate-strata-5`), V and D as after rebuild 3 (round 1,318 / 304, Fire 219 / 34, EP 460 / 93, Maritime 116 / 9, Occupational 125 / 17); the change_vocabulary and architecture tests pass.
- Docs: WORKFLOW §8 (the round's paragraph), the evidence-check skill (step 2a, the preview), RULES §7 and the three rules' build lines.

## Parking list

- Amending-law reader: quote-new-numbers-already-held — a quote re-listing held numbers read as inserting them (EPA 1990 s.153(1) by SI 2015/479)
- Commencement reader: own-commencement-partly-against-feed-complete — the law's own commencement read partly where the feed says complete the same day (SI 2012/2079, 42 changes)
- Store and build: module-reach-last-module-only — #212 (8 stamps; this step stamped its own Conflicts dependency)

## Parked for this step

- #203 operation and level, #202 extent, #200 amendment dates: Decisions 1–3.
- #210 A6 (the giving-way commencement's other claims): answered in Decision 3; the code is Merge's.

## Step report

**1. Verdict: PASSED for Evidence** (the step close fails only on inherited checks)

| Pass rule | Result |
|---|---|
| The round's Evidence gate PASS | ✅ every group named (393 names) |
| The four switched families' gates PASS | ✅ Fire, EP, Maritime, Occupational |
| No regression in V and D, unless a rule explains it | ✅ D unchanged; V up (round 1,248 to 1,318), all from the feed's "inserted" against the law's "substituted" now reported (Decision 1) |
| Golden 27/27 | ✅ 27/27 |
| Tests, Credo diff and hooks clean | ✅ |
| Winners, gaps and a quality statement published | ✅ strata reports |
| The label change previewed before the rebuild | ✅ |
| The step close recorded, failures parked | ⚠️ Sources 19, Extent reader 9, checked rows 51, stale labels 565: inherited |

**2. The phases as run**

| Phase | What happened |
|---|---|
| Measure | Five baselines; a new in-memory preview sized each rule |
| Find | The shapes behind the three rules were read in the sources |
| Fix | The three rules built test first, with an errors register; a territorial sunset fixed after golden caught it; a stamp gap closed |
| Settle | 294 groups named by shape |
| Rebuild | Four rebuilds of the five families, none failed |
| Check and close | The first step close caught two checked rows and 21 Merge groups. The extent ceiling and the Merge names fixed both. Golden 27/27, every gate passes |

**3. Decisions, in plain words**

| Question | Chosen | What it means |
|---|---|---|
| Where the law's text and legislation.gov.uk differ, which wins? (1–3) | legislation.gov.uk, unless proven wrong | Labels follow legislation.gov.uk's operation, date and extent; proven errors go in one register |
| How are the gate's groups named? (4) | By shape, in code | 294 names from a dry run, none read twice |
| The feed's earlier partial stage? (5) | It keeps its own commencing law | No false conflict on staged commencements |
| The stamp gap? | This step's part only | The rest is parked (#212) |
| Can the feed's extent exceed the amending law's? (6) | No: their overlap | A GB-only revocation no longer ends a provision in NI |
| Who names Merge's 21 new groups? (7) | This step | Merge's gate passes again |

**4. Bugs by owner**

| Owner | Bugs |
|---|---|
| This step, fixed | 2: operation and level first (#203); amendment date first (#200); also #202's extent bound |
| This step, left open | none |
| Passed to other steps | Amending-law reader: a quote re-listing held numbers (about 50 changes); Commencement reader: own commencement read partly against a complete feed (42 changes); Store and build: module reach (#212, 8 stamps) |
| Inherited | Sources 19, Extent reader 9, checked rows 51, stale labels 565 |
