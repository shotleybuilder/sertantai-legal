---
session: 'Waste, Water and Climate: Label fold'
status: closed
lane: build
opened: '2026-11-30'
closed: '2026-11-30'
outcome: partial
family: 'Waste, Water and Climate (round)'
plan: /var/home/jason/.claude/plans/gleaming-doodling-matsumoto.md

summary: >
  The round's Label fold gate and the four switched families' gates pass, every group named; five fold fixes (a made period through parts,
  an early part, a container prospective while its rows are, the gate's three checks exact) each test first, their reach read row by row,
  which found four more faults fixed in-step. The switched families were refolded (109 rows in 18 laws, exactly as predicted); the step close
  fails only on the four items inherited from earlier steps (Sources 19, Extent reader 9, checked rows 51, stale labels 565).

decisions:
  - what: "Name the NI Orders' gap (7 laws), the Finance Acts' retrospective dates (3) and EU 2019/1842 (upstream, Evidence) in labels.json"
    why: "a gap, right in law, and an upstream fault parked with its owner; none a fold fault"
    result: "11 names; the round's gate PASS"
  - what: "Make the gate's container, ancestor-territory and saving checks exact"
    why: "32 rows flagged with right labels: the checks took a Part not holding the row, a disjoint insertion, a saving outside the version"
    result: "no label moved; Fire and OH&S and Occupational PASS"
  - what: "Keep the made period through a provision's parts; withdraw the existence half"
    why: "the parts record names no law, so the made period was dropped; the existence half rested on a feed record legislation.gov.uk has since dropped"
    result: "24 rows gain the made period; SI 2009/1348's 2 checked rows parked with Switch-over"
  - what: "Fix NERC s.61 (early part) and asc 2025/4 (container) in the fold; keep EPA s.78G's 8 named rows"
    why: "the new fold gives s.78G(7)(a)[E+W] a worse label than the old (misses England's 2000 commencement)"
    result: "115 early-part rows, 59 container rows, 16 today; asc's 13 named limits released"

metrics:
  gates: {round: PASS, fire_and_ohs: PASS, environmental_protection: PASS, maritime_safety: PASS, occupational: PASS}
  round_baseline: {groups_not_named: 14, rows: 380}
  golden: {passed: 27, of: 27}
  golden_extended: {passed: 43, of: 50}
  checked_rows: {checked: 744, match: 645, known: 47, upstream: 1, changed: 51}
  fold_diff: {rows: 202, laws: 42, early_part: 115, container: 59, made_period: 24, other: 4, today: 16}
  refold: {laws: 527, failed: 0, rows_changed: 109, laws_changed: 18, stored_status_moves: 3}
  round_gaps: {undated_start_before: 7450, undated_start_after: 7435, undated_change: 7087}
  round_periods: {before: 211811, after: 211896, breaking_rules: 0}
  mix_test: {passed: 13109, of: 13110, flaky_rerun_pass: 1}

lessons:
  - title: Read a fold fix's reach row by row before trusting the gate
    detail: "Copy data/cache/label-fold/ before the run and diff each law's rows by sid at HEAD against now; sort by fix and read samples against the stored changes. Four faults the tests and the gates passed were caught this way: a container judged by rows begun later (NISR 2017/90 Pt 4), by its Chapters' own labels (asc 2025/4 Pt 2), an early part from a territorial commencement (ukpga 2003/33 s.10(2)), and from parts all in on one day (SI 2025/1218 reg.4)."
    tag: tooling
  - title: A checked row's expectation can rest on a source legislation.gov.uk later drops
    detail: "SI 2009/1348 reg.20(5) was accepted on a feed record of SI 2011/1885 revoking reg.20(5)(a),(b) that the current feed no longer holds; the fix proposed for it was withdrawn on reading the store. Read the store before proposing a fold fix for a checked row."
    tag: data
  - title: Compare statuses with the baseline's exact query
    detail: "The baseline counted last periods (valid_to is null); a today-view count showed thousands of false moves. Recover the baseline's command before comparing."
    tag: tooling
  - title: A fix found mid-run means stopping the run
    detail: "The Settle run was stopped and restarted when the Part-holding-Chapters fault was found: gate runs compile at each step, so a lib edit mid-run mixes code versions across families."
    tag: tooling

bugs:
  - pattern: "A section whose subsections commence apart takes no partial period from a partly commenced subsection (NERC 2006 s.61: s.61(1), (6) from 2006-10-01; EA 2021 s.69: s.69(1) for specified purposes 2023-04-01)"
    category: section-not-partial-from-its-subsections
    module: change_vocabulary/label/early_part.ex
    affected: "115 rows in ~40 laws (fold diff at HEAD against now)"
    fix: "Label.EarlyPart: partly in force from a part's earlier commencement; not where its own commencement is for one territory, nor where every part is wholly in force that day"
    step: Label fold
    status: fixed
  - pattern: "A Part or Chapter row takes the law's start, in force and undated, while every provision it holds is prospective by order (asc 2025/4 Pt 2, Pt 3 and their Chapters, Pt 4)"
    category: container-in-force-before-its-rows
    module: change_vocabulary/label/containers.ex
    affected: "56 container rows in 20 laws; asc 2025/4's 13 named limits released"
    fix: "Label.Containers.open/2: prospective until the first row it holds (not a container) is not, where every such row is there by its first in force day"
    step: Label fold
    status: fixed
  - pattern: "A repeal commenced only in partial stages, none full, folds as removed from its first stage (EPA s.75(3) 2003-04-01; EA 1995 s.67(2) 2004-08-06; 2005 c.16 s.1 2007-08-01)"
    category: partial-only-repeal-folded-as-whole
    module: change_vocabulary/label/stages.ex
    affected: "6 rows, history only"
    fix: "already fixed by Fire and OH&S's stages fold (EPA s.75(3) partly in force 2003-04-01 to 2006-04-15, then repealed and saved)"
    step: Label fold
    status: fixed
  - pattern: "CLP Art.37(7)-(9) ended in GB by SI 2019/720's 1-5 substitution (2020-12-31) are not revived by SI 2026/484's later E+W+S substitution of Article 37 (7 checked rows)"
    category: revival-after-territorial-ending
    module: change_vocabulary/evidence
    affected: "7 checked rows, all match now"
    fix: "fixed upstream by Evidence's rebuilds; #208 can close"
    step: Label fold
    status: fixed
    issue: 208
  - pattern: "A provision commenced through its parts loses its made period: the synthetic parts record names no law, so Label.Made reads it as another law's commencement (SI 1992/3004 reg.27, NISR 2006/1 reg.6)"
    category: parts-commencement-drops-made-period
    module: change_vocabulary/label/made.ex
    affected: "24 rows (SI 1992/3004 23, NISR 2006/1 1) and 1983 c.35 s.4"
    fix: "Label.Made: a parts record is its own law's when every part commenced that day is"
    step: Label fold
    status: fixed
  - pattern: "The gate's container, ancestor-territory and saving checks counted a Part not holding the row, a disjoint ancestor insertion and a saving outside the version's territory (WIA s.66E, NISR 2017/90 reg.42(1A), SI 2001/1701 reg.2(1)(b)[NI])"
    category: gate-checks-inexact
    module: change_vocabulary/gate/label.ex, label_rules.ex
    affected: "32 rows, labels right"
    fix: "the checks made exact (Label.holds?/2; Territory.disjoint?)"
    step: Label fold
    status: fixed
  - pattern: "A Scottish SI's insertion reaches the England and Wales version of a provision (EPA 1990 s.78G(7)(a)[E+W]): the described fault no longer shows, but the new fold misses England's 2000-04-01 commencement (in force only from 2001-07-01 by WSI 2001/2351, E+W+S before the 2006 split)"
    category: devolved-insertion-reaches-other-version
    module: change_vocabulary/label
    affected: "8 rows, kept as named limits (the old label is better)"
    fix: "a territorial commencement by a Welsh order narrowing the shared history before a version split; read with the Extent reader's territory work"
    step: Label fold
    status: open
  - pattern: "legislation.gov.uk's feed dates an amending Order's changes before the Order was made, and the feed-first rule lets that date win (EU 2019/1842 by SI 2025/100: 2025-02-02, made 2025-02-05, its art.2(2) gives 2025-02-06)"
    category: feed-date-before-amender-made
    module: change_vocabulary/evidence
    affected: "86 rows, 14 changes store-wide"
    fix: "a feed date before the amending law's making loses to the law's own commencement claim"
    step: Evidence
    status: open
  - pattern: "An NI Order's paragraphs take the Order's one-month date where its art.1(3) leaves their Part to order (NISI 2002/3153 Part IV, arts.28-33: paragraphs 2003-01-18, the articles 2003-02-03 by NISR 2003/49)"
    category: clause-exception-not-reaching-lower-rows
    module: commencement/
    affected: "181 changes in 1 law"
    fix: "the clause's exception (a Part left to order) reaches every row under the Part, not only the article rows"
    step: Commencement reader
    status: open
  - pattern: "NI Orders commenced by orders none of which is held: no law start, each row begins at its first dated change with no made period (NISI 1999/662, 1997/2778, 1994/1896, 1978/1049, 1981/158, 1997/2777, 2006/3336)"
    category: ni-order-commencement-orders-not-held
    module: sources
    affected: "7 laws, 239 rows (named known: a gap)"
    fix: "hold the NI commencement orders (the feed's coming-into-force effects name them); fetch by count"
    step: Sources
    status: open
  - pattern: "A checked row's expectation rests on a feed record legislation.gov.uk has since dropped (SI 2009/1348 reg.20(5), (5)(b): the accepted made reg.20(5) rested on SI 2011/1885 revoking reg.20(5)(a),(b), no longer in the feed; no other source shows the row before 2011)"
    category: checked-row-source-dropped
    module: test/fixtures/change_vocabulary/switch_checked.json
    affected: "2 checked rows"
    fix: "re-review the expectation against the sources held now"
    step: Switch-over
    status: open
  - pattern: "A checked row holds a parent wholly in force before its last part commences, against commenced-through-its-parts (NISR 2006/1 reg.6: checked in force from 2008-04-06, the 2011 stage read as reg.6(4)'s alone; the fold gives 2011-04-06)"
    category: checked-row-against-parts-rule
    module: test/fixtures/change_vocabulary/switch_checked.json
    affected: "1 checked row"
    fix: "re-review the expectation against commenced-through-its-parts"
    step: Switch-over
    status: open
  - pattern: "Extended golden: a row's first period before a 2015 substitution is missing (SI 1981/917 reg.8(2): got only 2015-04-06 on; the 1993 modification drafted as a substitution is not a version)"
    category: golden-original-period-dropped
    module: change_vocabulary/label
    affected: "1 golden provision"
    fix: "left open: only the made text shows reg.8(2) before 2015; the made text as evidence of existence is a new input to the fold (held for 1,323 laws), a decision for the round's retrospective"
    step: Label fold
    status: open
  - pattern: "Extended golden: an ancestor's substitution, dated by the amending law, does not reach the row, and the row has no extent (SI 1989/462 reg.7(2): expected a 1990-01-29 version by SI 1989/2367 and E+W+S)"
    category: golden-ancestor-substitution-not-reached
    module: change_vocabulary/label
    affected: "1 golden provision"
    fix: "left open: its extent half is the Extent reader's; the fold half waits on the extent"
    step: Label fold
    status: open
  - pattern: "Extended golden: an inserter revoked before it took effect is still named among the amenders (SI 2013/1471 reg.15(5)(b): got by SI 2017/238 and SI 2017/304; expected SI 2017/304 alone)"
    category: golden-revoked-inserter-named
    module: change_vocabulary/label
    affected: "1 golden provision"
    fix: "left open: the known class of an amending law revoked before its change took effect; needs the revocation of the amending law read, one golden row"
    step: Label fold
    status: open
  - pattern: "EU directives (eudr) after IP completion day: no rule fits all. A directive's end depends on whether the Windsor Framework keeps it in NI (Jason 2026-10-30). Needs that source; golden Directive 90/269 Art 8b(1) is held out"
    category: label
    module: change_vocabulary/label
    affected: "15 OH&S directives"
    fix: "left open: needs the Windsor Framework list for directives, a source not held"
    step: Label fold
    status: open
  - pattern: "The law as a whole's commencement label, as a read-through of its provisions' labels on the date picked, is held nowhere (SI 2015/776 reads partly in force between its two days only as a read-through)"
    category: law-commencement-read-through
    module: change_vocabulary/label
    affected: "every law commenced in stages"
    fix: "left open: a new output, not a fold fault; a decision for the round's retrospective"
    step: Label fold
    status: open

artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/label/early_part.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/label/containers.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/label/made.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/gate/label.ex
  - backend/test/fixtures/label/labels.json
  - backend/data/reports/label/wwc-label-review-1.md
  - backend/data/reports/label/wwc-gate-2-2026-11-30.txt
  - backend/data/reports/label/wwc-step-close-2026-11-30.txt

depends_on:
  - 2026-11-29-waste-water-and-climate-evidence

enables:
  - "Waste, Water and Climate: Measures (step 10)"
---

# Session: Waste, Water and Climate: Label fold (CLOSED)

## Problem

Step 9 of the LAT Change Pipeline for the round. A provision's resolved changes must fold into the right label periods (status, territory, in force from, changed by, commenced by, a tier per field). No Label fold gate has run on the round yet. Ten bugs are parked on this step (#208 among them), and Evidence handed on its label moves on the switched families to be judged here.

## Todo

- ✅ 1 Measure: the session and meta row; baselines (round gate and strata, four switched gates, golden and extended golden, checked rows traced by owner)
- ✅ 2 Find: unnamed groups by shape (names dry run first); each parked bug sized by reach (`--laws`, HEAD against candidate); Evidence's label moves read against the law; `wwc-label-review-1.md`
- ✅ 3 Decisions for Jason: names and known limits, a fix or limit per parked bug and new class, other steps' faults parked
- ✅ 4 Fix, test first: decided fold fixes; after each, a status diff at HEAD against now, checked rows `--list`, golden on the affected laws
- ✅ 5 Settle: names dry run, `labels.json` (sorted), five gates
- ✅ 6 Rebuild (on Jason's go, only if a fix moved them): restore point (`lat_label_timeline`), refold the four switched families' labels
- ✅ 7 Check: golden 27/27 and extended, `mix test`, Credo diff, statuses against baseline, shapes, gaps, quality statement
- ✅ 8 Step close and close: `mix lat.step_close --family "Waste, Water and Climate" --step "Label fold"`, WORKFLOW §9, skill, RULES, bugs, index, meta, commits, memory, step report

## Dependencies

- ✅ Waste, Water and Climate: Evidence (closed partial 2026-11-29, pushed `6fd225ce`)

## Pass rule (fixed in the plan)

1. The round's gate (`--gate --all --strata`) PASS: every group named in `labels.json`.
2. The four switched families' gates PASS.
3. No regression: current statuses in the five families unchanged, except moves a decided fix explains, listed by law and status.
4. Golden 27/27; the extended golden run, each failure named with its owner.
5. Checked rows: none left untraced; #208's 7 match if the fix is decided.
6. `mix test` no new failures; Credo diff and hooks clean.
7. Published: shapes, gaps, statuses, a quality statement.
8. The step close recorded, each failure parked with its owner.

Triage size: 3 rows. Frozen: `golden.exs`, `golden_extended.exs`, every family's checked rows, existing `labels.json` entries (added to only). No agent QA.

## Parking list

- Evidence: feed-date-before-amender-made — EU 2019/1842 by SI 2025/100, the feed's 2025-02-02 before the Order's making (86 rows; 14 changes store-wide)

## Measure (todo 1): baselines, 2026-11-30

Runs 07:12 to 08:04 (`backend/data/reports/label/wwc-*-0-2026-11-30.txt`): the round's gate and strata took 33 min (565 laws), the four switched gates 1 to 4 min each (warm cache).

| Scope | Laws | Rows | Groups | Not named | Undated start | Undated change |
|---|---|---|---|---|---|---|
| Round | 565 | 108,897 | 27 | **14** (380 rows) | 7,450 | 7,087 |
| Fire and OH&S | 139 | 27,206 | 7 | **1** (3 rows) | 2,432 | 1,054 |
| Environmental Protection | 122 | 35,766 | 3 | 0 | 1,239 | 6,969 |
| Maritime Safety | 117 | 24,434 | 0 | 0 | 484 | 203 |
| Occupational | 149 | 20,371 | 7 | **2** (24 rows) | 2,271 | 377 |

- Round current statuses: in force 99,462; repealed 3,320; repealed and saved 2,951; partly in force 2,944; prospective 220. Periods 211,811, 0 breaking the table's rules.
- Golden **27/27**. Extended golden 43/50, as at the Commencement reader's close (CLP Art 2(17), 1937 c.67 s.108(1)(a), OSRPA s.76, SI 1981/917 reg.8(2), SI 1989/462 reg.7(2), SI 2013/1471 reg.15(5)(b), SI 2015/51 reg.33).
- Checked rows 744: match 645, known 47, upstream 1, **changed 51** (OSRPA 31, REACH 16, SI 2009/1348 2, NISI 1997/1774 1, NISR 2006/1 1).
  - **#208's CLP Art.37 rows no longer change:** they match since Evidence's rebuilds (to confirm by the law in todo 2).
  - New since the Amending-law reader's list: NISR 2006/1 reg.6, SI 2009/1348 reg.20(5) and (5)(b).
- Switched statuses: the stored timelines, `wwc-switched-statuses-0-2026-11-30.txt`.

## Find (todo 2): the review

`backend/data/reports/label/wwc-label-review-1.md`. In short:
- **Gaps and by design (names):** NI Orders with no commencement order held, 7 laws, 239 rows (a gap); Finance Acts' retrospective dates, 3 laws, 15 rows (right in law).
- **Upstream:** EU 2019/1842, 86 rows: the feed dates SI 2025/100's changes 2025-02-02, before the Order was made (2025-02-05; its art.2(2) gives 2025-02-06). Evidence's.
- **The gate's own checks (32 rows, labels right):** the container check takes a Part in the law that does not hold the row (28); the ancestor-territory check counts a disjoint insertion (NISR 2017/90, 3); the saving check ignores the saving's territory (SI 2001/1701, 1).
- **Fold faults:** a provision commenced through its parts loses its made period (the synthetic record names no law: SI 1992/3004 23, NISR 2006/1 1 and a checked row); a revocation of a provision by the substituting law, the same day, is not counted as evidence it existed (SI 2009/1348 reg.20(5), 2 checked rows).
- **Parked bugs:** partial-stages repeal fixed already; NERC s.61 and asc 2025/4 still show (fix); EPA s.78G's named rows no longer show their fault (release); the three extended golden faults parked (made text a new input; extent; a revoked inserter).
- **#208:** the 7 CLP rows match their checked periods now (fixed by Evidence's rebuilds).
- **Evidence's label moves:** its two EPA shapes were read in the law at Evidence; the rest judged by the gates and checked rows.

## Decisions (todo 3)

**Decision 1, names.** Aim: `binds-on-date` (each group named with its reason).
- (a) Name `known:` the NI Orders' gap (7 groups), the Finance Acts' retrospective dates (3 groups) and EU 2019/1842 (upstream, parked with Evidence). Recommended.
- (b) Hold EU 2019/1842 unnamed until Evidence fixes it (the round's gate fails until then).

**Decision 2, the gate's three checks.** Aim: `fix-where-owned`. (a) Make them exact (the row's own containers; an ancestor insertion overlapping the row's territory; a saving reaching the version's territory), test first; no label moves. Recommended. (b) Name the 32 rows `known:`.

**Decision 3, two fold faults.** Aim: `binds-on-date`.
- Made period through parts: (a) a commencement record through a provision's parts counts as its own law's when its parts' stages are its own law's; fix in `Label.Made`. Recommended.
- Existence: (a) a revocation of the provision, or of one under it, by the substituting law on the substitution's day shows it existed before; fix in `Label.Existence`. Recommended. Each sized by reach (HEAD against now) before the switched refold.

**Decision 4, parked bugs.** Aim: `binds-on-date`, `fix-where-owned`.
- NERC s.61: (a) a section with a later full commencement of its own takes a partial period from an earlier commencement of one of its parts. Recommended.
- asc 2025/4: (a) a Part or Chapter row takes its status from the rows it holds while none of them is in force. Recommended.
- EPA s.78G's 8 named rows: (a) released from the named limits, judged by the gate. Recommended.
- Partial-stages repeal: closed fixed. The extended golden three, EU directives and the read-through: stay parked with their reasons. #208 closed (fixed upstream).

**Decided (Jason 2026-11-30):** Decision 1 (a) "Name all three"; Decision 2 (a) "Fix the three checks"; Decision 3 (a) "Fix both"; Decision 4 "Recommended set".

## Fix (todo 4)

- **Decision 2, the gate's checks** (test first, 3 tests failing then passing): `Gate.Label` container check takes only a Part or Chapter holding the row (`Label.holds?/2`, a Part written either way); the ancestor-territory check skips an insertion disjoint from the row's territory; `LabelRules` saved_not_saved skips a saving disjoint from the territory the row had.
- **Decision 3, made period through parts** (test first): `Label.Made.from/5` takes the law's changes; a `parts:` commencement is its own law's clause when every part commenced that day is.
- **Decision 3, existence (SI 2009/1348 reg.20(5)): withdrawn, not a fold fault.** The feed held now (fetched 2026-11-13) records only SI 2011/1885's substitution of reg.20; the revocation of reg.20(5)(a),(b) that the accepted checked row rested on (Jason 2026-11-01) is no longer in it. The store's only revocation is the quote's dropped rows (`#dropped`), which `Existence.existed?/4` rightly ignores (CV-06 round 2: derived from the quote, no source). The 2 checked rows stay changed, traced to the source: legislation.gov.uk dropped the record. Parked with Switch-over (the checked rows' owner) to re-review the expectation.
- **Decision 4, NERC s.61** (test first): `Label.EarlyPart` (new): a provision with a later full commencement of its own is partly in force from the earliest commencement of a provision directly under it; the record is keyed `parts:` like `ChangeVocabulary.Parts`, so `Label.Made` reads it the same way. In the fold, never the build (no rebuild).
- **Decision 4, asc 2025/4** (test first): `Label.Containers.open/2`: a Part or Chapter row is prospective, its in force periods, until the first day a row it holds is not, where every row it holds is there by its first in force day. The pre-flight caught a first cut that read rows begun later as prospective (NISR 2017/90 Pt 4, its regulations begun by the 2020 substitution); a test holds it. Called before `close/2` in `Fold`.
- **Decision 4, EPA s.78G's 8 named rows: kept named.** The fault the limit describes (an SSI 2005/658 period before the insertion) no longer shows, but the new fold gives s.78G(7)(a)[E+W] E+W+S before the 2006 split and in force only from 2001-07-01 (WSI 2001/2351), missing England's 2000-04-01; the old label kept (in force E+W from 2000-04-01) is better. Told Jason 2026-11-30.
- Tests: the change-vocabulary suite 4,245 pass. Credo diff: no new issues (a nesting in `held_from_start?` split).
- Pre-flight (`--gate --laws`): Occupational (SI 1992/3004, NISR 2006/1) PASS; Fire and OH&S (NISR 2017/90, asc 2025/4) PASS; round (WIA 1991, SI 2020/1265, SI 2001/1701) PASS. Fold diff at HEAD against now (scratch `fold_diff.exs` over the fold cache copied before the run): SI 1992/3004 23 rows gain the made period; NISR 2006/1 reg.6 the made period, reg.6(3), (4) a partial period from their parts (the checked row reg.6(3)(e) holds that shape); asc 2025/4 11 Part and Chapter rows prospective.
- **Gates on the new code** (`wwc-*-1-2026-11-30.txt`, 11:05–11:43): Fire and OH&S, Maritime, Occupational PASS; EP 1 group not named (`no_made_period` NISI 2002/3153, 23 rows); round 11 not named (the 10 named in Decision 1, and NISI 2006/3336's 2). Checked rows unchanged (51 changed, the same rows). Fold diff at HEAD against now: 246 rows, ~60 laws (`fold_diff.exs`): containers 56, early part ~165, made period 24, other 4 (made period through parts, e.g. 1983 c.35 s.4(1) from Royal Assent).
- **Early part, two guards found by reading the reach** (tests first): (1) its own commencement for one territory gives no partial period from its parts (ukpga 2003/33 s.10(2), for S by SSI 2005/52: the fold had made it partly in force today); (2) every part wholly in force on the early day is a disagreement of sources on the day, not a part (SI 2025/1218 reg.4, its paragraphs 2027-05-18 by its clause, reg.4 2027-05-19 by the feed; NISI 2002/3153 reg.28–33, the paragraphs 2003-01-18 by the Order's one-month rule, the articles 2003-02-03 by NISR 2003/49).
- **Upstream, found there:** NISI 2002/3153 art.1(3) leaves Part IV to order, but its articles' paragraphs take the one-month date (181 changes, 2003-01-18). The Commencement reader's: the clause's exception not reaching a Part's lower rows. Parked.
- **Containers, a Part holding Chapters** (test first): the Part was judged by its Chapters' own labels, still in force before they were opened (asc 2025/4 Pt 2, Pt 3 stayed in force); only rows that are not containers count. asc 2025/4's 13 named limits released from `fire-and-ohs-known-limits.md` (the table's rule: a row leaves when its owning step fixes the class). Tests 4,246 pass; Credo diff clean.
- **Names written** (Decision 1 a): 11 entries in `labels.json` (the 7 NI Orders, the 3 Finance Acts' SIs, EU 2019/1842); additions only (the old last line takes a comma).
- The Settle run (`wwc-*-2-2026-11-30.txt`) stopped once and restarted when the Part fault was found.

## Settle (todo 5), 2026-11-30

Run `wwc-*-2-2026-11-30.txt` on the final code:
- **The five gates PASS** (groups not named 0): the round (565 laws, 108,897 rows), Fire and OH&S, Environmental Protection, Maritime Safety, Occupational.
- Golden 27/27; extended golden 43/50, the same 7 as the baseline.
- Checked rows: the same 51 changed, each traced: OSRPA 31 and REACH 16 (Commencement reader), NISI 1997/1774 (#209), SI 2009/1348 2 (Switch-over, the source dropped), NISR 2006/1 reg.6 (its made period now matches; the 2011 day left: the checked row holds reg.6 wholly in force from 2008, reading the 2011 stage as reg.6(4)'s alone, against `commenced-through-its-parts`; Switch-over to re-review).
- **Fold diff at HEAD against now: 202 rows in 42 laws.** By fix: early part 115, containers 59, made period through parts 24, other 4 (the made period through parts on rows `fold_diff` sorts as "other"). **Today's status moves 16**, all containers holding only prospective rows: asc 2025/4 13, anaw 2016/3 Pt 3, asp 2026/6 Pt 1, nia 2016/13 Pt 1.
- By switched family: Fire and OH&S 52 rows in 6 laws (13 today); Environmental Protection 30 in 9 (3 today); Occupational 26 in 2; Maritime Safety 1 in 1; the round's other laws 93 in 24 (not switched: Switch-over's).

## Rebuild (todo 6), 2026-11-30 (Jason's go)

- Restore point `restore-points/2026-11-30-wwc-label-fold-2026-11-30` (`lat_label_timeline` 768,388 rows, `lat_events`), 13:10.
- `mix lat.vocabulary --build --stale --family F` for the four switched families: changes stage 0 stale; labels 139 + 122 + 117 + 149 = 527 laws refolded (fold version), 0 failed, 13:10–13:23.
- Stored rows against the restore point (`pg_restore` to text, compared by row): **109 rows in 18 laws changed, as the fold diff predicted**; today's status moved for 4.
- Last-period statuses against `wwc-switched-statuses-0` (same query, `valid_to is null`, `wwc-switched-statuses-2`): one move only, EP in force −3 / prospective +3 (anaw 2016/3 Pt 3, asp 2026/6 Pt 1, nia 2016/13 Pt 1, each holding only prospective rows). asc 2025/4's Parts were stored prospective already (their named limits kept the old label).

## Check (todo 7)

- Golden 27/27; extended 43/50, the same 7 (`wwc-golden-*-2`).
- `mix test`: 13,109 of 13,110; the one failure passed on rerun (flaky; none in the change-vocabulary suite, 4,246 pass). Credo diff: no new issues. Code commit `44c3c2a1`, hooks passed.
- **Shapes** (round): prospective 78,241, text change 29,058, ancestor 26,647, applied 8,629, partial 6,848, repealed 6,287, territory narrowed 3,249, version 1,285, several laws 1,281, in force for 959, parts 326, renumbered 161.
- **Gaps** (round): undated start 7,450 → 7,435; undated change 7,087 (unchanged). Periods 211,811 → 211,896, 0 breaking the table's rules.
- **Statuses** (round, current): in force 99,462; repealed 3,320; repealed and saved 2,951; partly in force 2,944; prospective 220 (unchanged).
- **Quality statement.** Every breach of the label rules, the table's rules and the gate's checks in the round and the four switched families is named: 24 groups in the round, each a gap, an upstream fault parked with its owner, or right in law; none a fold fault. Golden passes 27 of 27 from inputs. The checked rows' 51 differences are each traced to an owning step (Commencement reader 48, Switch-over 3). The fold's figures are a bound on fold faults only: upstream faults (EU 2019/1842's feed dates, NISI 2002/3153's Part IV paragraphs) and gaps (7 NI Orders, 7,435 undated starts) stand as named.

## Step close (todo 8), 2026-11-30

`mix lat.step_close --family "Waste, Water and Climate" --step "Label fold"` (`backend/data/reports/label/wwc-step-close-2026-11-30.txt`): Feed reader, Markup reader, Commencement reader, Amending-law reader, Merge, Evidence, **Label fold PASS**; FAIL only on the four inherited at Evidence's close: Sources 19, Extent reader 9, checked rows 51 (traced), stale laws 565 (the round is not switched: Switch-over's and Store and build's). Closed partial.

Docs changed: RULES (`partly-in-from-a-part-ahead-of-its-own-day`, `container-prospective-while-its-rows-are`, the made period through parts), WORKFLOW §9 (the round's block; the container check holds the row), the label-check skill (read a fix's reach row by row). Parking list: each item is a bug entry with its step.

## Step report

**1. Verdict and pass rule: PASSED for the Label fold; the step close FAILS only on the four inherited items.**

| Pass rule | | Figure |
|---|---|---|
| The round's gate PASS | ✅ | 14 groups not named → 0 (24 named) |
| The four switched gates PASS | ✅ | Fire and OH&S, Environmental Protection, Maritime Safety, Occupational |
| No status regression except explained moves | ✅ | stored: 3 EP Parts to prospective, each holding only prospective rows; the round's current statuses unchanged |
| Golden 27/27; extended named | ✅ | 27/27; extended 43/50, the same 7, each with its owner |
| Checked rows traced | ✅ | 51 changed: Commencement reader 48, Switch-over 3 |
| `mix test`, Credo, hooks | ✅ | 13,109/13,110 (one flaky, passed on rerun); Credo no new issue; hooks passed |
| Shapes, gaps, statuses, quality statement | ✅ | undated starts 7,450 → 7,435; periods 211,896, 0 breaking the rules |
| Step close recorded, failures parked | ⚠️ | Label fold PASS; Sources 19, Extent reader 9, checked rows 51, stale laws 565 inherited |

**2. The phases as run**

| Phase | What happened |
|---|---|
| Measure | Baselines: round 14 groups not named (380 rows), Fire and OH&S 1, Occupational 2; golden 27/27; checked rows 51 changed |
| Find | Every group read by shape: 3 names, 3 gate checks wrong, 2 fold faults; 10 parked bugs sized |
| Fix | 5 fixes test first; reading the reach row by row found 4 more faults, each fixed with a test |
| Settle | 11 names; the five gates PASS (one run stopped and restarted on a late fix) |
| Rebuild | Restore point; the four switched families refolded, 527 laws: 109 rows in 18 laws changed, as predicted |
| Check and close | Golden, tests, Credo, statuses; step close: Label fold PASS, 4 inherited failures |

**3. Decisions, in plain words**

| Question | Chosen | What it means |
|---|---|---|
| How to treat the 11 unexplained groups? | Name all three kinds | NI Orders with no orders held are a gap; Finance Acts' backdating is right in law; EU 2019/1842's wrong feed date goes to Evidence |
| The gate's three wrong checks? | Fix them | They flagged 32 right labels; no label moved |
| Two fold faults? | Fix both | The made period is kept through a provision's parts (24 rows). The second was withdrawn on reading: legislation.gov.uk dropped the record it rested on, so it goes to Switch-over |
| The parked bugs? | The recommended set | A section partly in force from a part that comes in first (115 rows); a Part prospective while all its rows are (59 rows, asc 2025/4's 13 named limits released); EPA s.78G's 8 rows kept named, because the new label would be worse |
| Refold the switched families? | Yes, with a restore point | 109 stored rows corrected; 3 Parts in Environmental Protection now read prospective |

**4. Bugs by owner**

| | Bugs |
|---|---|
| This step, fixed (6) | a section partly in force from its parts; a Part in force before its rows; a staged-only repeal; CLP Art.37 not revived (#208, closed); the made period through parts; the gate's three checks |
| This step, left open (6) | EPA s.78G's 8 rows (the old label is better); 3 extended golden rows (the made text a new input; the extent half the Extent reader's; a revoked inserter); EU directives (a source not held); the whole-law read-through (a new output) |
| Passed to other steps (5) | Commencement reader: NISI 2002/3153 Part IV's paragraphs dated by the one-month rule (181 changes). Evidence: a feed date before the amending Order was made (86 rows). Sources: the NI Orders' commencement orders (7 laws, 239 rows). Switch-over: 2 checked rows whose source was dropped; 1 against the parts rule |
| Inherited (4) | Sources 19; Extent reader 9; checked rows 51; stale laws 565 |
