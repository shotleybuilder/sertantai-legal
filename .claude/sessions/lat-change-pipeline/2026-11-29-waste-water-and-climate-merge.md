---
session: 'Waste, Water and Climate: Merge'
status: closed
opened: 2026-11-29
closed: 2026-11-29
outcome: partial
family: 'Waste, Water and Climate (round)'
summary: >
  The round's and the four switched families' merge gates PASS: 426 groups named, 385 by shape in code (MergeReview.propose) and 41 read by hand.
  Four Merge fixes, each test first and previewed in memory: the feed first (#200), with proven errors kept; a dropped row's ending on its row; the one exact amending provision among several events.
  Three rebuilds, 0 failed; golden 27/27, mix test green; the step close fails only on other steps' checks (Sources 19, Extent reader 9, Checked rows 52, Stale labels 565).
decisions:
  - what: "Decision 1 (#200): the feed's commencement date first unless proven wrong; the Reader where the feed is silent"
    why: "Jason 2026-11-29: 'Feed date wins unless proven wrong. That's what Feed first means.'"
    result: "1,114 rows in 69 laws take the feed's date; on a proven error nothing gives way (the feed record is the commencement check's evidence: cca55f46)"
  - what: "Decision 2: the Feed reader's bare 'Sch.' parked with the Feed reader"
    why: "another step's code, about 16 changes"
    result: "raised (feed-affecting-bare-schedule-dropped), groups named known"
  - what: "Decision 3: a dropped row's ending joins only an event on its own row"
    why: "Merge's own code, 61 events in 31 laws over the triage size"
    result: "fixed in Merge.lines/2 (8aca0c98)"
  - what: "Decision 4: the one feed effect naming the record's own amending provision exactly is its partner"
    why: "Merge's own code, 21 changes by 11 amending laws; the strongest join the gate already accepts"
    result: "fixed in Partner.choose (9363e985): 14 records joined in 6 laws; provision-below-words cases kept apart by design"
metrics:
  strata_round: { J: 17127, U: 154, C: 92, J_before: 17192, U_before: 167 }
  join_rate_round: { law_text: "14,375/16,551 (86.9%)", markup: "12,138/13,160 (92.2%)" }
  names: { added: 426, by_shape: 385, by_hand: 41, merges_json: 779 }
  gates: { round: PASS, fire_and_ohs: PASS, environmental_protection: PASS, maritime: PASS, occupational: PASS }
  golden: "27/27"
  mix_test: "13,076 passed"
  scan_to_read: { before: 49, after: 13 }
lessons:
  - title: "Before dropping a record, find every reader of it"
    detail: "Decision 1's first form dropped the feed's record on a proven error's row; the commencement check proves each feed_errors.json entry against the stored feed record and failed 416 entries. Only the step close caught it."
    tag: data
  - title: "Name gate groups by shape in code, read only the rest"
    detail: "MergeReview.propose/3 writes a dry run of names per cause's rule; 385 of 426 groups named that way, 41 read by hand. Rules tested first."
    tag: tooling
  - title: "A join excluded for a reason keeps its reason even with an exact name"
    detail: "Joining a provision-level insertion below the feed's words change on its parent would make the label read the parent inserted whole; Decision 4 kept those 6 apart."
    tag: data
artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/merge_review.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/merge_preview.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/merge/own_commencement.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/merge/partner.ex
  - backend/test/fixtures/merge/merges.json
  - backend/data/reports/merge/wwc-gate-review-1.md
  - backend/data/reports/merge/wwc-step-close-2-2026-11-29.txt
depends_on:
  - 2026-11-26-waste-water-and-climate-amending-law-reader
enables:
  - "Waste, Water and Climate: Evidence"
bugs:
  - pattern: "Regulation (EC) 1013/2006's amending SI 2019/473 Schedules not fetched (backlog), newly needed after the merge's joins"
    category: backlog-not-fetched
    module: sources
    affected: "1 law"
    fix: "mix lat.sources --family F --fetch (on Jason's go)"
    step: Sources
    issue: 206
    status: open
  - pattern: "The feed reader drops a bare 'Sch.' from an effect's affecting provisions ('art. 14(2)(b) Sch.' read as reg.14(2)(b); 'Sch.' alone as nothing), so a repeals-table record joins an effect naming nothing and borrows its key (e.g. NISI 2007/611 on NISI 1997/2778: art.2(2)'s effect lent to 7 rows each holding its own)"
    category: feed-affecting-bare-schedule-dropped
    module: change_vocabulary/readers/feed (FeedAffecting.refs)
    affected: "about 16 changes in 2-3 laws of the round; 16,032 held feed effects carry a bare 'Sch.'"
    fix: "read a bare 'Sch.' as the law's Schedule (sch) so a repeals-table record meets its own effect"
    step: Feed reader
    status: open
  - pattern: "A legacy note's citation listing many pieces is read as its last piece (e.g. 1989 c.15 on 1974 c.40 s.14(11), s.3(5), s.95, Sch.23 paras 4-6)"
    category: note-citation-bracketed-list-read-short
    module: change_vocabulary/readers/markup
    affected: "about 20 records in the Waste, Water and Climate round (adds to the open bug)"
    fix: "read every piece of the note's citation list"
    step: Markup reader
    status: open
  - pattern: "legislation.gov.uk edits the words after a read-as modification (Water Act 2003 s.36(2) on the Water Industry Act 1991: M_F_ substitutions throughout); the markup carries them as text changes with no law-text change (rule 9: a modification opens no version)"
    category: modification-editorial-text
    module: change_vocabulary/readers/markup or label fold
    affected: "268 markup-alone changes (one Act)"
    fix: "decide whether legislation.gov.uk's editorial text after a modification opens a version (rule 9)"
    step: Markup reader
    status: open
  - pattern: "On a law the feed covers, the Reader's commencement where the feed is silent on the row and its holders, on a day apart from the law's start (14,593 rows, 92 laws; 3,262 on a day the feed uses elsewhere), or under a fed holder on another day (5,318 rows, 48 laws): a bug on either side (Jason 2026-11-29, Decision 1)"
    category: covered-law-row-feed-silent
    module: commencement/ (the commencement check's review)
    affected: "19,911 rows"
    fix: "group by wording and judge in the commencement check (feed coverage), as the feed differences"
    step: Commencement reader
    status: open
  - pattern: "An amendment's date: where the amending law's commencement and the feed's date differ, Evidence picks the commencement (§7), against feed first (Decision 1 of Waste, Water and Climate: Merge)"
    category: amendment-date-feed-first
    module: change_vocabulary/evidence.ex
    affected: "880 changes in about 60 laws (2026-11-25)"
    fix: "the feed's date first unless proven wrong, as for commencements (#200's Evidence half)"
    step: Evidence
    status: open
  - pattern: "A law-text record whose one exact-named feed effect the partner rule chooses on the stored changes is left apart in the build's join order (e.g. NISR 2011/127 reg.45(2)(b) on NISR 2005/300 reg.2(1); Water Act 2003 s.42(3)(a) on WIA s.96(1))"
    category: exact-name-build-order
    module: change_vocabulary/merge.ex (join order and candidates)
    affected: "2 changes in 2 laws"
    fix: "trace the build's candidates at the join (markup joined first, or another record taking the effect) and join on the exact name"
    step: Merge
    status: open
  - pattern: "A legacy note's affecting provision 'Sch. Pt. IV {para. 4(2)(e)}' is read as Sch. Pt. IV, dropping the braced paragraph, so it never meets the feed's sch.para.4(2)(e) (SSI 2006/181 on the Civic Government (Scotland) Act 1982 s.17)"
    category: note-braced-paragraph-dropped
    module: change_vocabulary/readers/markup
    affected: "10 notes, one law (known limit, below the triage size)"
    fix: "read the braced paragraph as the provision within the Part"
    step: Markup reader
    status: open
  - pattern: "Exactly one feed effect beside a law-text record names its own amending provision, yet several partners kept it apart (WSI 2013/755 Sch.2 para.265(2)(a) on WRA s.15(1))"
    category: exact-amending-provision-several-partners
    module: change_vocabulary/merge/partner.ex
    affected: "14 changes joined in 6 laws (Decision 4, 9363e985)"
    fix: "Partner.choose narrows to the one event naming the record's amending provision exactly"
    step: Merge
    status: fixed
  - pattern: "A dropped row's ending (#dropped) joined the feed effect of its parent's substitution, so the substitution stood apart (asp 2019/15 s.18 on asp 2009/12 s.33)"
    category: dropped-over-join
    module: change_vocabulary/merge.ex (lines/2)
    affected: "61 events in 31 laws (Decision 3, 8aca0c98)"
    fix: "a #dropped record takes only an event on its own row"
    step: Merge
    status: fixed
  - pattern: "On a law the feed covers, the Commencement reader's differing commencement stood beside the feed's record and the label took the Reader's date (#200; NISR 2011/127 reg.28)"
    category: feed-first-commencement
    module: change_vocabulary/merge/own_commencement.ex (feed_first/3)
    affected: "1,114 rows in 69 laws (Decision 1, 8aca0c98)"
    fix: "the feed's date first unless proven wrong (feed_errors.json)"
    step: Merge
    status: fixed
---

# Session: Waste, Water and Climate: Merge (CLOSED)

## Problem

Step 7 of the LAT Change Pipeline for the round. Aim: one change per real event, whichever sources state it (no over-join, no split, no misplacement). After the Amending-law reader's Settle the round's merge gate has 357 groups not named (about 2,000 changes) and the four switched families 88. Parked on Merge: #200 (the Reader's differing commencement beside the feed's record) and six smaller classes.

## Todo

- ✅ 1. Measure: session, the five families' strata and gates saved (`wwc-*-0-2026-11-29`), the invisible-split scan written
- ✅ 2. Find: review every unnamed group by shape in code, U/C/markup alone read beside neighbours; probe "operation differs" inheriting no status; the 2003 c.37 and SI 2021/511 groups; the scan; parked items and #200 measured; `wwc-gate-review-1.md` (dry run)
- ✅ 3. Decisions for Jason: Decision 1 (#200), any `fix:` class, the parked items, other steps' faults parked
- ✅ 4. Settle the names (after the rebuild: the fixes move the groups) in `merges.json` (sorted); the five gates
- ✅ 5. Fix any decided class, test first; in-memory preview on full keys; pre-flight (skipped if none)
- ✅ 6. Restore point and rebuild (Jason's go); gates, strata, golden 27/27, `mix test`, Credo diff (skipped if no code)
- ✅ 7. Step close `mix lat.step_close --family "Waste, Water and Climate" --step "Merge"` (Jason's go)
- ✅ 8. Close: WORKFLOW step 7, RULES, skill history, bugs, commits by path, pickup memory, step report

## Dependencies

- ✅ Waste, Water and Climate: Amending-law reader closed and pushed (2026-11-29, `11db75af`)
- ✅ The round's change register is current (`lat.stale`: change register 0)

## Pass rule (fixed, plan approved 2026-11-29)

1. The round's merge gate prints PASS (every group `known:` in `test/fixtures/merge/merges.json`).
2. The four switched families' gates print PASS.
3. No regression: U, C and spread no higher than the baseline below, unless a decided fix explains it.
4. The invisible-split scan (law-text-only changes against their law's feed claims) runs in code; every hit named or fixed.
5. Golden 27/27 from inputs.
6. `mix test` no new failures; Credo diff and hooks clean.
7. The join rate and a quality statement published.
8. The step close recorded; each failure parked with its owner.

Triage size: 10 changes, or 2 or more amending laws. Frozen: `golden.exs`, `disagreements.json`, every family's checked rows, existing `merges.json` entries (added to only). No agent QA.

## Baselines (2026-11-29, before any change)

Reports `backend/data/reports/merge/wwc-*-{gate,strata}-0-2026-11-29.txt`.

| Family | J | U | C | Join rate, law text | Join rate, markup | Spread keys | Gate |
|---|---|---|---|---|---|---|---|
| Round | 17,192 | 167 | 92 | 14,427/16,540 (87.2%) | 12,138/13,160 (92.2%) | 175 | FAIL: 1,775 groups, 357 not named |
| Fire and OH&S | 3,343 | 38 | 0 | 2,995/3,398 (88.1%) | 1,973/2,059 (95.8%) | 64 | FAIL: 475, 30 not named |
| ENVIRONMENTAL PROTECTION | 4,984 | 41 | 16 | 4,172/4,736 (88.1%) | 3,519/3,673 (95.8%) | 38 | FAIL: 739, 24 not named |
| Maritime Safety | 2,408 | 9 | 0 | 2,186/2,401 (91.0%) | 1,670/1,691 (98.8%) | 19 | FAIL: 341, 12 not named |
| OH&S: Occupational | 2,649 | 25 | 0 | 2,099/2,637 (79.6%) | 1,690/1,880 (89.9%) | 62 | FAIL: 471, 22 not named |

## Parked for this step

- #200: the Reader's differing commencement beside the feed's record on covered laws (Decision 1).
- `Merge.Compound` expands only the feed's last two groups (size unknown).
- A "substituted for" removal and insertion of one number, and class E removals repeating the feed's "repealed": one change seen twice.
- A legacy note pairing two territories with two instruments (EPA 1990 s.6(6A)/(6B); about 100 notes in 27 laws).
- A stale-effect-id ChangeId whose note is the feed's (17 ChangeIds, 6 laws, 0 in the round).
- `Partner.same_day?` ignoring the law's own commencement date (Road Traffic Act 1988; 5 rows).
- A range's middle provisions without the `#made` key (CLP Art 2(39)–(42); 3 effects).
- Town and Country Planning's twin-apart: recorded only.

## Find (todo 2): review 1

Report `backend/data/reports/merge/wwc-gate-review-1.md`. Tooling persists: `ChangeVocabulary.MergeReview` (shape checks per gate entry; the invisible-split scan) and `mix lat.merge_check --gate --dump FILE` (tests `merge_review_test.exs`, 8). Every unnamed group was checked by shape and the failing ones read. Most are one event, joined right (lent, operation differs, legacy ids, SI 2021/511). The faults found, by owner:
- **Merge (own):** a dropped row's ending joins its parent's substitution effect, leaving the substitution apart (61 events store-wide, 31 laws). Decision 3.
- **Feed reader:** a bare "Sch." dropped from the affecting provisions, so a repeals-table record joins the wrong effect (about 16 changes, 2–3 laws in the round; 16,032 held effects carry the form). Decision 2.
- **Markup reader:** a legacy note's citation list read as its last piece (about 20 in the round; open bug grows).
- **Markup reader / Label fold:** legislation.gov.uk's editorial text after a modification (Water Act 2003 s.36(2): 268 markup alone) — rule 9 question, to raise.
- **Commencement reader:** the law's own date apart from the feed's (Water Act 2003 Sch.9), the open `amending-date-against-feed-keeps-apart`.
- Known limits: a note citation error by legislation.gov.uk (4), one-law feed forms (5), `n2` keys (2), WSI 2013/755's children (4).

Scan (pass item 4): round 270 hits, 223 in no stratum, 174 by design (rows a parent's substitution no longer makes), 49 read: 22 the Merge over-join, 25 parent-and-children by design, 2 two feed effects.

## Decision 1 (decided)

- **Question:** on a law the feed covers, should Merge stop the Commencement reader's differing commencement from standing beside the feed's record (#200)?
- **Aim:** `binds-on-date`; RULES `feed-differences-are-patterns-by-feed-coverage`.
- **Options:** (a) the feed first on every covered law; (b) the feed first only on the named `known:` patterns' rows; (c) no change, RULES reconciled.
- **Measure:** (b) reaches 83 provisions in the six named laws; (a) reaches about 2,000 differing rows in the round, unread.
- **Recommendation:** (b).
- **Decided (Jason 2026-11-29):** "Feed date wins unless proven wrong. That's what Feed first means. Reader used when there is no Feed. When there is a Feed but no date from Feed needs careful handling - could point to a bug on either side." So (a), the rule as written in RULES. The build:
  - on a row whose own commencement the feed dates (by the law, or the order the reader read), a Reader commencement the feed doesn't date gives way to the feed's (`Merge.OwnCommencement`);
  - unless the row is a proven feed error (`feed_errors.json`): then the Reader's date stands and the feed's differing one gives way;
  - no feed record: the Reader alone;
  - a covered law's row the feed leaves undated, with a Reader date: kept, and listed in the gate for review (a bug on either side).
  - The amendment dates (880 changes, Evidence §7) are the Evidence step's: raised there.

## Decision 2: the Feed reader's bare "Sch."

- **Question:** the feed reader drops a bare "Sch." from an effect's affecting provisions, so a repeals-table record joins an effect that names nothing (NISI 2007/611 on NISI 1997/2778: one effect lent to 7 rows that each hold their own). Fix it here or park it?
- **Aim:** `one-record-per-change`.
- **Options:** (a) park it with the Feed reader (`bug-raise`) and name the groups known; (b) fix it in this step on your say-so.
- **Recommendation:** (a). It is the Feed reader's code and about 16 changes in the round.
- **Decided (Jason 2026-11-29):** (a), park with the Feed reader.

## Decision 3: a dropped row's ending joins its parent's substitution

- **Question:** should a `#dropped` record (a row the substitution's quote no longer makes) be kept from joining a feed effect on a provision above it?
- **Aim:** `one-record-per-change`: today the substitution itself stands apart as law text alone, and the effect carries a child's repeal.
- **Options:** (a) fix in Merge, test first: a `#dropped` record never takes an event above its row; (b) name the groups known.
- **Recommendation:** (a). It is Merge's own code, 61 events in 31 laws, over the triage size. It needs a rebuild of the affected laws (todo 6).
- **Decided (Jason 2026-11-29):** (a), fix in Merge, test first.

## Fix (todo 5)

Commit `8aca0c98` (hooks clean; 6,751 tests in change vocabulary, architecture and commencement pass; Credo diff adds nothing).
- Decision 1: `Merge.OwnCommencement.feed_first/3`, with the law's proven feed errors from `Primary.feed_errors/1`. `feed_errors.json` is in the build's version, so a change to the register stales the builds (`StageSplitTest` counts a data file read by its path).
- Decision 3: `Merge.lines/2`.
- Preview: `mix lat.merge_check --preview --laws …` (`MergePreview`, new) on the 100 laws either fix reaches. On the 61 laws whose only staleness is the code, every difference is the fixes':
  - 461 Reader commencements give way to the feed's date (SI 2020/1095's 22 proven feed errors keep the Reader's);
  - 107 dropped-row endings stand on their own rows and the substitutions join their effects (NISI 1997/2778 reg.42A: the 2007 ending had sat on the feed's 2013 insertion);
  - about 120 "commenced through its parts" dates follow their children.

  The other 28 laws are stale on their inputs too (amendment rules read since their build, outside the five families).
- RULES: `feed-differences-are-patterns-by-feed-coverage` (the build now takes the feed first), `quote-dropped-numbers-are-repealed` (Merge keeps it on its row).

## Rebuild and check (todo 6), first pass

- Restore point `wwc-merge-rebuild` (provision_changes, provision_change_claims, lat_events). The five families were rebuilt from 10:56 to 11:14 with 0 failed; 527 switched laws' labels were refolded.
- The strata after it (`wwc-*-gate-strata-1-2026-11-29.txt`) are no worse than the baseline:
  - the round's J fell 17,192 → 17,127 (the dropped-row endings left their parents), U 167 and C 92 unchanged;
  - the law-text join rate is 86.8%, against 87.2% (the same 65 endings, now apart by design);
  - spread 175, unchanged.
- The invisible-split scan's hits to read fell from 49 to 13 in the round.
- The names: `MergeReview.propose/3` (TDD) names a group by shape when every change passes its cause's rule. Of 445 unnamed groups, `--dump` writes 398 proposed names as a dry run (`*.names.json`); 47 are left to read by hand.

## Decision 4: exactly one feed effect names the change's own amending provision

- **Question:** a law-text change stays apart even though, of the feed's effects beside it by the same law, exactly one names the very amending provision the law's text gives, with the same operation family. Should Merge join them?
  - Examples: WSI 2013/755 Sch.2 para.248 inserts WIA s.141(1)(a) and (b), and the feed records "words inserted in s.141(1)" by para.248. The "inside the words" rule keeps a provision below a words change apart.
  - WSI 2013/755 Sch.2 para.265(2)(a) on WRA s.15(1): five feed effects lie beside it, one naming para.265(2)(a) and two naming para.265(2), so "several partners" keeps it apart.
  - SI 2015/21 reg.12(2)(i)(i) on SI 2002/2677 reg.2(1): one of ten effects names it.
- **Aim:** `one-record-per-change`. As things stand the event is two changes, and the label sees the law text's record and the feed's separately.
- **Options:**
  - (a) Fix in Merge, test first. When the partner rule finds no single partner, a candidate of the same operation family whose feed effect names exactly the law text's amending provision, and is the only one to, is its partner. The "inside the words" rule and "several partners" give way to that one exact name. Then preview, and rebuild the laws it reaches.
  - (b) Name the groups known (split, visible).
- **Recommendation:** (a). It is Merge's own code. There are 18 changes by 10 amending laws in the round and 3 in OH&S: Occupational, over the triage size. The same amending provision is the strongest join the gate already accepts ("same amending provision, same operation": by design). The three SI 2019/539 changes ("repealed" against the feed's substitution of the parent) differ in operation family and stay apart.
- **Decided (Jason 2026-11-29):** (a), fix in Merge, test first.
- **Fixed** in `9363e985`: `Partner.choose` narrows, after the operation family, to the one event naming the record's amending provision exactly, and two exact names stay several (TDD on WSI 2013/755 para.265(2)(a) on WRA s.15(1)). Preview on the 6 laws it reaches: 14 law-text records join their exact effect, and 2 re-pair from an effect naming the parent to the one naming the record's own provision (WIA s.24(1A), WRA s.15(2)), both read right.
- **Scope, as built:** the "inside the words" cases (WIA s.141(1)(a)–(b), s.186(1)(a)–(b), REACH Art 26(3)(a)–(b): 6 changes) stay apart by design. Joining them would carry the law text's provision-level insertion onto the parent the feed records as words, and the label would read the parent as inserted whole. The exclusion's reason stands, so the groups are named known.

## Rebuild and check (todo 6), second pass, and the names (todo 4)

- Restore point `wwc-merge-rebuild-2`. Five families rebuilt 13:15–13:24 with 0 failed; 3 switched laws' labels refolded (the rest built identical).
- Strata (`wwc-*-gate-strata-2-2026-11-29.txt`) against the baseline:

  | Family | J | U | C | Law-text join | Spread |
  |---|---|---|---|---|---|
  | Round | 17,192 → 17,127 | 167 → 154 | 92 | 87.2% → 86.9% | 175 |
  | Fire and OH&S | 3,343 → 3,326 | 38 | 0 | 88.1% → 87.6% | 64 |
  | ENVIRONMENTAL PROTECTION | 4,984 → 4,977 | 41 → 38 | 16 | 88.1% → 87.9% | 38 |
  | Maritime Safety | 2,408 → 2,404 | 9 | 0 | 91.0% → 90.9% | 19 |
  | OH&S: Occupational | 2,649 → 2,607 | 25 → 24 | 0 | 79.6% → 78.0% | 62 |

  U, C and spread are no higher. J and the law-text join rate fall only by the dropped-row endings now on their own rows (Decision 3) and the Reader's commencements giving way (Decision 1).
- **The names:** 426 added to `merges.json` (`6bba7ad0`, add only, sorted): 385 by shape (`MergeReview.propose/3`) and 41 read by hand (review 1, "Names read by hand"). **The five gates PASS** (`wwc-*-gate-3-2026-11-29.txt`).
- **The invisible-split scan:** 24 hits to read (round 13, Fire 4, ENVIRONMENTAL PROTECTION 5, Maritime 2), each named in review 1 under five shapes:
  - dropped endings on n1 twin rows (7);
  - an instruction's other operation (10);
  - repeals Schedules with several partners (4);
  - dates apart (2);
  - SI 2025/1129 on SI 2013/1675 (2, known limit).
- **Raised:** `exact-name-build-order` (Merge, 2 changes) and `note-braced-paragraph-dropped` (Markup reader, 10 notes, known limit).

## Third rebuild and the step close (todos 6–7)

- **First step close** (`wwc-step-close-2026-11-29.txt`): Merge PASS, but the Commencement reader FAILed on 416 stale feed errors. The cause was this step's own code: Decision 1's first form dropped the feed's record on a proven error's row, and the check proves each entry against it.
  - **The fix** (`cca55f46`, TDD): on a proven error nothing gives way. The preview brought 76 feed records back in 9 laws and moved nothing else.
  - **The rebuild:** restore point `wwc-merge-rebuild-3`, the five families rebuilt with 0 failed, no switched label changed. The four switched gates PASS (`wwc-*-gate-4`).
- **The step close, again** (`wwc-step-close-2-2026-11-29.txt`): **FAIL**, only on other steps' checks.
  - PASS: Feed reader, Markup reader, Commencement reader (stale feed errors 0), Amending-law reader and Merge.
  - Sources 19. The Amending-law reader's close had 18; the new one is SI 2019/473's Schedules for Reg 1013/2006, not fetched, which Sources owns (#206).
  - Extent reader 9 (#207, as before).
  - Checked rows 52, down from 56; no row is newly moved.
  - Stale laws 565, the old-path labels as before. The 169 code-version-stale built laws lie outside the five families.
- Golden 27/27 (`golden.txt`), `mix test` 13,076 passed, and the Credo diff is clean (the hooks on every commit).

## Step report

**1. Verdict and pass rule:** step close FAIL. This step's own gate PASS on all five families; the failures are other steps', parked.

| Pass rule | Result |
|---|---|
| The round's gate PASS | ✅ every group named (426 added) |
| The four switched families' gates PASS | ✅ all four |
| No regression in U, C, spread | ✅ the round's U 167 → 154; C and spread unchanged |
| Invisible-split scan, every hit named | ✅ 24 hits named in five shapes |
| Golden 27/27 | ✅ |
| `mix test`, Credo diff, hooks | ✅ 13,076 passed |
| Join rate and quality statement | ✅ law text 86.9%, markup 92.2% |
| Step close recorded, failures parked | ⚠️ FAIL on Sources 19, Extent reader 9, Checked rows 52, Stale labels 565 |

**2. The phases as run:**

| Phase | What happened |
|---|---|
| Measure | Baselines for five families; the invisible-split scan in code |
| Find | Every unnamed group checked by shape in code; the parked items and #200 measured |
| Fix | Four Merge fixes, test first and previewed in memory: feed first, a dropped ending on its row, the exact amending provision, proven errors kept |
| Settle | 426 names: 385 by shape in code, 41 read by hand |
| Rebuild | Three rebuilds of the five families, each after a restore point, 0 failed |
| Check and close | Gates PASS, golden 27/27, tests green; the step close failed only on other steps' checks |

**3. Decisions:**

| Question | Chosen | What it means |
|---|---|---|
| Where the feed dates a commencement and our reading differs, which wins? | The feed, unless proven wrong | Labels take the feed's date on 1,114 rows; proven feed errors keep our date |
| The Feed reader drops a bare "Sch." | Park with the Feed reader | Named known here; the Feed reader fixes it |
| A dropped row's ending took its parent's substitution | Fix in Merge | The substitution now joins its effect (61 events) |
| One feed effect names the exact amending provision among several | Fix in Merge | 14 more joins; 6 provision-below-words cases kept apart, so a parent never reads as inserted whole |

**4. Bugs by owner:**

| Owner | Bugs |
|---|---|
| This step, fixed | the feed first (#200's Merge half); the dropped over-join; the exact amending provision among several partners |
| This step, left open | a record left apart in the build's join order though the exact name is held (2 changes in 2 laws) |
| Passed to other steps | Feed reader: a bare "Sch." dropped. Markup reader: notes read short (about 20), a braced paragraph dropped (10 notes), editorial text after a modification (268). Commencement reader: covered-law rows the feed leaves undated (19,911 rows). Evidence: amendment dates feed first (880). Sources: SI 2019/473's Schedules (#206) |
| Inherited | Sources 18, Extent reader 9 (#207), checked rows, stale labels |

**Docs changed:** RULES (`feed-differences-are-patterns-by-feed-coverage`, `quote-dropped-numbers-are-repealed`, new `the-exact-amending-provision-decides`, and a Known-limits row); WORKFLOW §7 (Waste, Water and Climate); the merge-check skill's history.
