---
session: "Waste, Water and Climate: Switch-over"
status: closed
opened: 2026-12-01
closed: 2026-12-01
outcome: partial
family: "Waste, Water and Climate (round)"

summary: >
  Step 13, the round's last. Every difference between the new labels and today's was explained by cause. 2,197 rows were named known limits and keep their old labels (NI Orders with no commencement order held, text gone with no repeal held, an own clause not read). The six families were then switched: 565 laws written, 0 failed, and the 527 switched laws refolded. --stored shows 0 rows differing in all nine families, --strict --switched exits 0, golden is 27/27 and mix test is green. The step close fails only on the parked Sources 27, Extent reader 9 and checked rows 48.

decisions:
  - what: "Decision 2 (a): the three parked checked rows take the fold's periods"
    why: "SI 2009/1348 reg.20(5) and (5)(b) rested on a feed record that is gone; NISR 2006/1 reg.6 is wholly in force from 2011 by reg.1(b)"
    result: "switch_checked.json updated (91fcd2f8); checked rows 51 to 48, all other steps'"
  - what: "Decision 3 (a): the NI Orders' rows with no commencement order held keep their old labels"
    why: "the new label is unknown for want of the orders (Sources, Commencement reader); the old label is the better answer until they are held"
    result: "1,934 rows named known limits"
  - what: "Decision 4 (a): the 340 rule-breach rows switch on their new label"
    why: "in every group the new label is as good as the old or better; keeping the old would keep no label or one missing the Finance Act"
    result: "239 NI Orders' made period, 101 credited before their maker; named in labels.json"
  - what: "Decision 5 (a): rows whose text is gone with no repeal held keep their old labels"
    why: "Fire and OH&S's class: the repeals sit in schedules the Amending-law reader does not read"
    result: "260 rows named known limits, 10 of them EU rows"
  - what: "The switched families refolded in the same sitting"
    why: "known_limits.ex is in the fold version, so registering the round's list staled all 527 switched laws"
    result: "527 folded again in 23 min, 0 failed; --stored 0 differing in all eight"

metrics:
  shadow: { rows: 108897, agree: 53278, differ_today: 43547, history_only: 12072 }
  rules: { breaching: 340, legacy_unconfirmed: 286 }
  known_limits: { rows: 2197, ni_orders: 1934, text_gone: 260, own_clause: 3, all_families: 2445 }
  dry_run: { laws: 565, folded: 565, periods_old: 176842, periods_new: 211896 }
  checked_rows: { all: 744, match: 648, known: 47, upstream: 1, changed: 48 }
  stored: { round_laws: 565, round_rows: 106034, round_periods: 213748, differ: 0, families: 9 }
  runs_minutes: { apply: 54, refold: 23, stored_nine: 63, golden: 4.7, mix_test: 5.4, step_close: 20 }
  golden: "27/27 from inputs"
  mix_test: "13,116 passed, 0 failed"
  step_close: "8 gates PASS (Stale laws among them); Sources 27, Extent reader 9, Checked rows 48 FAIL (parked)"

lessons:
  - title: "Check that the known-limits list loads every row it names"
    detail: "KnownLimits.parse/1 read a row id up to the first space, so an EU row (art.Article 5(4)) was silently dropped from every list. Compare KnownLimits.sids() with the file's row count after registering a list."
    tag: tooling
  - title: "Registering a known-limits list refolds every switched family"
    detail: "known_limits.ex is in the fold version. Budget for --build --stale over all switched laws and a --stored run per switched family in the same sitting as the apply (86 min with a VM up)."
    tag: tooling
  - title: "Classes of thousands of rows are named by one decision, not row by row"
    detail: "1,934 NI Order rows had no new label because no commencement order is held. A seeded sample and a profile by law sized the class, and one decision named it."
    tag: data

bugs:
  - pattern: "The shadow names a status or date cause's evidence by today's period start and a change's full date only, so a staged change (dated from its first stage) or a row in force from its start and amended later reads 'none dated' (Pipe-lines Act 1962 s.9(7); NISR 1997/195 reg.10(2))"
    category: shadow-cause-dates-todays-period
    module: ChangeVocabulary.LabelShadow (deciding/3)
    affected: "about 27 rows of causes in Fire and OH&S; wording only, labels right"
    fix: "fixed (565b91ef): a change carries each stage's date; prospective→in force is named by the day the row came into force, else the row's start"
    step: Switch-over
    status: fixed
  - pattern: "A provision beside a part commenced through its parts skips the law's partial stage: NISR 2006/1 reg.6(1), (2), (5), (6), (7) read prospective until 2008-04-06, where reg.1 brings the Regulations in on 2006-04-06 for every sector but music and entertainment (in force partly from 2006, as reg.6(3) and reg.10 are)"
    category: sibling-of-staged-part-skips-law-partial
    module: change_vocabulary/label (Parts / ancestor commencement reach)
    affected: "5 rows in 1 law (a switched family, OH&S: Occupational)"
    fix: "the law's partial stage reaches a provision with no commencement of its own even when a sibling's parts give its parent one"
    step: Label fold
    status: open
  - pattern: "A checked row's expectation rests on a feed record legislation.gov.uk has since dropped (SI 2009/1348 reg.20(5), (5)(b): the accepted made reg.20(5) rested on SI 2011/1885 revoking reg.20(5)(a),(b), no longer in the feed; no other source shows the row before 2011)"
    category: checked-row-source-dropped
    module: test/fixtures/change_vocabulary/switch_checked.json
    affected: "2 checked rows"
    fix: "fixed (91fcd2f8, Decision 2 a): accepted at the fold's periods; SI 2011/1885's quote makes reg.20(5) new, the made text is not held"
    step: Switch-over
    status: fixed
  - pattern: "A checked row holds a parent wholly in force before its last part commences, against commenced-through-its-parts (NISR 2006/1 reg.6: checked in force from 2008-04-06, the 2011 stage read as reg.6(4)'s alone; the fold gives 2011-04-06)"
    category: checked-row-against-parts-rule
    module: test/fixtures/change_vocabulary/switch_checked.json
    affected: "1 checked row"
    fix: "fixed (91fcd2f8, Decision 2 a): accepted at the fold's periods, wholly in force 2011-04-06 by reg.1(b)"
    step: Switch-over
    status: fixed
artifacts:
  - backend/lib/sertantai_legal/scraper/change_vocabulary/label_shadow.ex
  - backend/lib/sertantai_legal/scraper/change_vocabulary/known_limits.ex
  - backend/data/reports/switch-over/waste-water-and-climate-known-limits.md
  - backend/test/fixtures/change_vocabulary/switch_checked.json
  - backend/config/config.exs
  - backend/data/reports/switch-over/wwc-* (gitignored; shadow, rules, dry run, apply, refold, stored, step close)
  - docs/lat-change-pipeline/WORKFLOW.md
  - .claude/skills/switch-over-check/SKILL.md

depends_on:
  - 2026-12-01-waste-water-and-climate-labels-side-by-side.md

enables:
  - "The round's retrospective; the next round's families"
---

# Session: Waste, Water and Climate: Switch-over (CLOSED)

## Problem

This is step 13 for the Waste, Water and Climate round. Its six families are WASTE, WATER & WASTEWATER, CLIMATE CHANGE, POLLUTION, AIR QUALITY and NOISE, with 565 laws. The step explains every difference between the round's new and old labels, then writes the round's `lat_label_timeline` from its merged changes (AIMS `binds-on-date`).

- **Baseline** (Labels side by side): 108,897 rows. 42,995 agree, 40,991 differ today, 12,808 differ only in history, and 12,103 have no stored timeline.
- **Parked on this step:**
  - `shadow-cause-dates-todays-period` (from Fire and OH&S; this step's own code);
  - SI 2009/1348 reg.20(5) and (5)(b), 2 checked rows (from the Label fold);
  - NISR 2006/1 reg.6, 1 checked row (from the Label fold).
- **Store:** the round is stale only on `labels_version`. None of it is parser-stale, the change register has 0 stale, and the switched families have 0 of 527.
- **Plan:** `~/.claude/plans/gleaming-doodling-matsumoto.md`, approved by Jason on 2026-12-01.

## Todo

- ✅ 1 Measure: session and meta row; early `label_checked --list`
- ✅ 2 Fix, test first: `shadow-cause-dates-todays-period` (`LabelShadow.deciding/3`); code commit with hooks
- ✅ 3 Find: `label_shadow` and `label_rules` for the round; the text-gone scan
- ✅ 4 Find: hand looks (seed 1201) per no-evidence cause, large classes profiled; decisions for Jason (classes over 100 rows, the 3 checked rows)
- ✅ 5 Settle: rule breaches listed; known limits named and registered; checked rows decided; `label_checked`; golden from inputs
- ✅ 6 Dry run `--rows` → Jason → restore point, six names in `:label_families`, `--apply`, switched refold if the fold version moved
- ✅ 7 Check: `--stored` 0, `--strict --switched` 0, `mix test`, Credo; the step close (Jason's go)
- ✅ 8 Close: WORKFLOW §13, skill history, RULES if any, meta row, frontmatter, index, commits, memory, step report

## Pass rule (fixed)

1. The causes are saved.
2. Each no-evidence cause has a hand look of 12 seeded rows (seed 1201) and a profile by law. A class over 100 rows with no evidence, or more than 5 new classes, goes to Jason.
3. The text-gone scan is run, and each class is named or decided.
4. The rules show 0 breaches outside the named known limits.
5. The checked rows match, apart from known, upstream, and the 48 rows parked with the Commencement reader and #209. The 3 Switch-over rows are resolved.
6. Golden is 27/27 from inputs.
7. The dry run folds all 565 laws with 0 rule breaks.
8. After the apply: `--stored` shows 0 differing with none failed; `--strict --switched` exits 0; `mix test` and Credo are clean.
9. Step close: Stale laws PASS. Any other failure is already parked; the expected ones are Sources 27, Extent reader 9 and checked rows 48.

## Dependencies

- ✅ Waste, Water and Climate: Labels side by side (closed 2026-12-01, pushed 1c5c883a)

## Parking list

- Label fold: `sibling-of-staged-part-skips-law-partial` — NISR 2006/1 reg.6(1), (2), (5)–(7) prospective until 2008, skipping the 2006 partial stage (5 rows, a switched family)

## Early checks

- **Checked rows** (`switch-over/wwc-checked-early.txt`, 3 min): 744 in all, with 645 match, 47 known, 1 upstream and 51 changed. These are the same 51 as at the Label fold: OSRPA 31 and REACH 16 (Commencement reader), NISI 1997/1774 1 (#209), SI 2009/1348 2 and NISR 2006/1 1 (this step). Nothing has moved since Labels side by side.
- **Stale** (`lat.stale --family … --reasons`): 565 laws, all on `labels_version`. None is parser-stale, so nothing needs a re-parse before the apply.

## The shadow fix (565b91ef)

`LabelShadow` wording fix, this step's parked bug. It has two parts:
- a change carries each of its stages' dates, not only the first;
- prospective→in force is looked up on the day the row came into force (the first period of today's unbroken run out of prospective). Where no commencement is dated that day and the row is at its start, the cause reads "the row's start".

Three new tests failed first. The checks then passed: 11/11 shadow tests, 4,257 change-vocabulary and task tests, and Credo diff with no new issues. The hooks passed. `label_shadow.ex` is outside the fold version, so no labels move.

## Causes and rules (todo 3)

- **Shadow** (`switch-over/wwc-shadow.txt`, 8 min 45 s): 108,897 rows as at 2026-12-01. 53,278 agree, 43,547 differ today, and 12,072 differ only in history. There are 120 causes. With the fix, "none dated" is small: about 140 rows across 10 causes.
- **The causes naming no evidence, or no old or new period, to look at:**

  | Cause | Rows |
  |---|---|
  | today: old unknown, new in force (the old path held no period) | 9,012 |
  | today: new unknown, old in force | 1,937 |
  | today: repealed→in force (no repeal held), plus 4 partly | 231 |
  | today: in_force_from new undated (in force) | 120 |
  | the "none dated" causes together | about 140 |

- **Rules** (`wwc-rules.txt`, 20 s): 340 rows breach, with 288 `legacy_unconfirmed` listed apart. All three groups were already named in `labels.json` at the Label fold (Decision 1 a):
  - `no_made_period`, 239 rows. These are 7 NI Orders whose commencement orders are not held (NISI 1999/662 95, 1997/2778 61, 1994/1896 31, 1978/1049 30, 1981/158 15, 1997/2777 5, 2006/3336 2). It is a gap, parked with Sources and the Commencement reader.
  - `before_amender`, 86 rows. legislation.gov.uk's feed dates SI 2025/100's changes to EU 2019/1842 2025-02-02, before the Order was made. This is upstream, parked with Evidence.
  - `before_amender`, 15 rows. A Finance Act's retrospective effect on SI 2001/838 (12), SI 2001/1136 (2) and SI 2007/3072 (1). This is right in law.
- **`KnownLimits` keeps a listed row's old label.** That suits a wrong new label, but not the Finance Act rows, which are right. So each group's old label is to be compared before it is named.

## The parked checked rows (Jason 2026-12-01: "Fix the parked bugs")

The step's three parked bugs:
- `shadow-cause-dates-todays-period` is fixed (565b91ef, above).
- The other two are checked rows whose expectation no longer agrees with the fold. Each was read against the store and the law's text. The fold's periods now, set against the expectation, are the dry run of `--accept`.

**SI 2009/1348 reg.20(5) and (5)(b)** (`checked-row-source-dropped`):
- **The expectation** (accepted by Jason on 2026-11-01) has reg.20(5) existing from 2009 (prospective, then in force from 2009-07-01), versioned by SI 2011/1885 and then by SI 2020/1111. It has (5)(b) existing from 2009, repealed 2011–2020, then reinserted. It rested on a feed record of SI 2011/1885 revoking reg.20(5)(a),(b), and legislation.gov.uk's feed no longer holds that record.
- **The sources held now:**
  - SI 2011/1885 reg.8, "For regulation 20, substitute—", quotes a (5) with no items ("…complies with the requirements of the Directives.").
  - The store's repeals of (5)(a),(b) by SI 2011/1885 are its `#dropped` rows. They are derived from today's rows against the quote, so they are not a source that the rows were there (`Label.Existence`, CV-06 round 2, written for exactly this row).
  - SI 2009/1348's made text is not held; only the revised text, valid 2023-08-04, is.
- **The fold:**
  - reg.20(5) begins 2011-10-24 (SI 2011/1885), then 2020-12-31 (SI 2020/1111);
  - (5)(a) begins 2020-12-31;
  - (5)(b) begins 2020-12-31, then 2023-01-01 (SI 2021/1370).

  This is the rule that the quote alone is evidence a provision is new (Jason 2026-10-30), and the first reviewer's "should begin 2011-10-24".

**NISR 2006/1 reg.6** (`checked-row-against-parts-rule`):
- **The expectation:** partly in force 2006-04-06, wholly in force 2008-04-06.
- **The law's text,** reg.1(b): "regulation 6(4) shall not come into operation in relation to the master and crew of a seagoing ship until 6th April 2011". The commencement rules hold it (reg.6(4) qualified 2006, dated 2011).
- **The fold:** partly in force 2006-04-06, wholly in force 2011-04-06. A regulation is wholly in force only once all of it is (`commenced-through-its-parts`). The expectation's note read the 2011 stage as reg.6(4)'s alone (C9), but C9 stops a child's change opening a period on its parent. It does not make a parent wholly in force while part of it is not.

### Decision 2: the three checked rows (for Jason)

**Question.** Should the fold's current periods become the expected ones for these 3 rows?

**Aim.** `binds-on-date` and `law-text-wins`. A checked row must rest on a source held, or on the law's text.

**Options.**
- **(a) Accept all three** with `--accept`, each with its why. Recommended. Changed checked rows go from 51 to 48, and those 48 are all other steps' (Commencement reader 47, #209 1).
  - reg.20(5) and (5)(b): no held source shows them before 2011 and 2020. The quote is the evidence, and the dropped feed record is gone. If SI 2009/1348's made text is ever held and shows them, the made-text input the Label fold parked (`golden-original-period-dropped`, for the round's retrospective) brings the history back.
  - reg.6: the law's own reg.1(b).
- **(b) Accept reg.6 only.** Mark reg.20(5) and (5)(b) `known`, pending the made text as an input. This keeps your 2026-11-01 call, but on a source that is now gone.
- **(c) Leave all three changed and parked.** The step close's checked rows stay at 51.

**Recommendation: (a).**

**Decision 2: (a)**, Jason 2026-12-01. All three rows were accepted at the fold's periods, each with its why (91fcd2f8, hooks passed). The changed checked rows go from 51 to 48: OSRPA 31 and REACH 16 (Commencement reader), and NISI 1997/1774 1 (#209).
- No test reads the fixture. The full suite ran while I looked for one: 13,114 of 13,115 passed. The one failure did not repeat under `--failed`, and the first push of 1c5c883a failed its hook once in the same way, so there may be a flaky test. It is checked at todo 7.

## Dry run (`wwc-dry-run.txt`, `.csv`, `-rows.tsv`; 25 min 18 s, no cache)

565 laws folded, 0 not. Of 107,349 rows, 56,926 move, and the periods go from 176,842 to 211,896.

| Today | Old | New |
|---|---|---|
| In force | 91,869 | 94,657 |
| Partly in force | 990 | 2,999 |
| Prospective | 1,124 | 637 |
| Repealed | 2,617 | 2,968 |
| Repealed (saved) | 1,491 | 2,853 |
| Unknown | 1 | 0 |

## Hand looks (todo 4; seed 1201)

### Rows with no new label (dry run: 3,199 rows in force today → none)

Every one of these rows has 0 new periods.
- **Headings and signed blocks:** 1,233 (759 `h.` and 474 `signed`).
- **Tables:** about 60.

The fold leaves these out by design: it folds provision rows only (retirement list, gap 4). No switched family keeps such rows after its switch (EP, Maritime and Fire hold 0). So this follows precedent, and there is nothing to decide.

- **NI Orders with no commencement order held:** 1,933 rows in 5 Orders (NISI 1999/662 560, 1997/2777 448, 1978/1049 397, 1997/2778 350, 1994/1896 178).
  - No law start is dated (by order), and a row with no dated change of its own gets no period at all.
  - The shadow's sample of 12 (`wwc-samples/new-unknown.json`) is all NI Order rows with new `[]`. Their old labels read in force from 2024-01-01 or 2025-01-24, which are the old path's dates, not the law's.
  - This is the gap parked at the Label fold (`ni-order-commencement-orders-not-held`, Sources and the Commencement reader). It is over 100 rows, so **Decision 3**.
- **Small:** NISR 2016/76 reg.11, (1) and (2) (old in force from 2026-11-18), and NISI 2006/3336 Part XI (old in force from 2026-04-06). 4 rows.

### The rule breaches: the new label against the old (340 rows)

| Group | Rows | Old label | New label |
|---|---|---|---|
| NI Orders, no made period | 239 | none | in force from the first dated change (for example, NISI 1999/662 reg.10 from 2007-04-01 by NISI 2006/3336) |
| EU 2019/1842 by SI 2025/100 | 86 | none | in force from 2025-02-02 (the feed's date; right is 2025-02-06), Evidence's |
| Finance Acts' retrospective effect | 15 | no Finance Act version | the Finance Act's version from its retrospective day (SI 2001/1136 reg.5(1) from 2013-03-26 by FA 2013), right in law |

In every group the new label is as good as the old one or better. `KnownLimits` would keep the old label, which here is none, or one missing the Finance Act. So **Decision 4**.

### Text gone, but in force on the new label (`wwc-text-gone-in-force.tsv`)

- **The scan:** rows whose text is "[Repealed]", "Revoked" or "Omitted", or only dots. The new status today comes from the dry run's moved rows, else from today's stored label, which the new one equals. 1,834 rows have their text gone; 1,549 of them read repealed or repealed (saved) on the new label.
- **In force on the new label:** 260 rows in 40 laws. 158 are dots only and 102 have a repeal word. Their old labels are repealed for 242, unknown for 17 and in force for 1.
- **By law:** Water Act 1945 47, 1989 c.15 37, 1973 c.37 22, 1980 c.45 19, 1974 c.40 12, 1956 c.52 12, and 34 others.
- **Read:** Water Act 1945 s.1 is "[Repealed]" (E+W). The store holds only its 1945 commencement: the repeal sits in pre-1991 repeal schedules that the feed doesn't list.
- This is Fire and OH&S's class (`text-gone-no-repeal-held`, Decision 1 b there), parked with the Amending-law reader and Sources. It is over 100 rows, so **Decision 5**.

### The causes naming no evidence (`wwc-samples/strata/`: 12 rows of each of 129 causes, seed 1201, 1,145 rows)

| Cause | Rows | Finding |
|---|---|---|
| new unknown, old in force | 1,937 | NI Orders with no orders held (Decision 3) |
| old unknown, new in force | 9,012 | the old path never labelled these rows (145 laws: SI 2023/1394 1,394, SI 2008/594 506, NI Orders, retained EU law from 2020-12-31). New labels are added and no old one is lost; the sample reads right |
| repealed→in force (no repeal held) | 231 | mostly text gone, no repeal held (Decision 5). Where the text shows, the old path's repeals were false (asp 2009/12 s.88(2)(g): text present, commenced 2009, nothing repeals it; Parts with rows in force) |
| in_force_from new undated (in force) | 120 | undated insertions (EA 1995 into WRA 1991 s.161A–D; 1996 c.37 s.9(4B)–(4F)): in force, date unknown (`unknown-over-guess`, C10) |
| in force→repealed / repealed (saved) (none dated) | 47 | undated repeals dated from the repealer (`never-before-its-maker`: 1994 c.39 on 1980 c.45, EA 1995 on WRA 1991); Parts closing on their last row (`Label.Containers`); savings the feed names. Right by rule |
| in_force_from old undated, new none dated | 50 | the same: an undated repeal dated from the repealer |
| in force→partly (none dated) | 22 | COPA 1974 s.13: EPA 1990's text repeals it, undated, with the text still showing, so partly in force (C7). The old label ignored the repeal |
| partly→in force (none dated) | 12 | undated insertions by EA 1995 and 1994 c.39, begun at the inserting law (`never-before-its-maker`) |
| one-row causes | 9 | staged versions dated earlier (WRA s.17D, WA 2003); a Part in force with its rows (NISI 2007/611 pt.58); a repeal of a provision never commenced (1983 c.35 s.4(1)(b)) |

No new fold class was found. **The stop:** three classes are over 100 rows with no evidence for the new value (Decisions 3 and 5) or with a rule breach (Decision 4), so they go to Jason before any name.

### Decision 3: NI Orders' rows with no new label (for Jason)

**Question.** 1,933 provision rows in 5 NI Orders read in force today on the old label and have no label on the new one. Their commencement orders are not held. So no law start is dated, and a row with no dated change of its own gets no period.

**Aim.** `binds-on-date`. With no period, compliance would get no status for these provisions at all.

**Options.**
- **(a) Name them known limits (recommended).** They keep their old label: in force, with the old path's dates (2024-01-01 and similar), which are unchecked. They leave the list when Sources fetches the Orders' commencement orders and the Commencement reader reads them. That is the gap already parked at the Label fold (`ni-order-commencement-orders-not-held`).
- **(b) Switch them as they are,** with no label. Honest about the gap, but 1,933 live provisions would lose their status.
- **(c) Fetch the commencement orders first** (Sources, a fetch, then a re-read and rebuild). That is its own session; this step waits for it.

### Decision 4: the 340 rule-breach rows switch on their new label (for Jason)

**Question.** `label_rules` finds 340 rows breaching, all named at the Label fold (`labels.json`, Decision 1 a there). `KnownLimits` would keep their old label. But for every group the new label is as good as the old or better: the NI Orders' 239 rows and EU 2019/1842's 86 have no old label at all, and the Finance Acts' 15 old labels miss the Act's version.

**Aim.** `binds-on-date` and `fix-where-owned`.

**Options.**
- **(a) Switch them on the new label (recommended).** Pass rule 4 counts a breach named in `labels.json` as named. Each group stays parked with its owner: Sources and the Commencement reader for the NI Orders, Evidence for EU 2019/1842; the Finance Acts are right in law.
- **(b) Name them known limits.** They keep their old label: none, or one without the Finance Act's version.

### Decision 5: text gone, repeal not held (for Jason)

**Question.** 260 rows in 40 laws have their text gone ("[Repealed]", "Revoked", "Omitted" or dots), but no source we read holds their repeal, so the new label reads in force. 242 of them are repealed on the old label. The largest are the Water Act 1945 (47), 1989 c.15 (37), 1973 c.37 (22) and 1980 c.45 (19). The repeals are in pre-1991 schedules that the feed doesn't list.

**Aim.** `binds-on-date`.

**Options.**
- **(a) Name them known limits (recommended),** as Fire and OH&S's Decision 1 b did. They keep their old label: repealed for 242, unknown for 17, in force for 1. The class stays parked with the Amending-law reader and Sources (`text-gone-no-repeal-held`).
- **(b) A fold rule:** text gone with no repeal held reads repealed from the row's start. This guesses the history, and it is another step's code.
- **(c) Switch them as they are.** 260 rows would read in force against the law's text.

**If 3 (a) and 5 (a):** the known-limits file names 1,933 + 260 = 2,193 rows, registered in `KnownLimits`. That is a fold-version edit, so the 527 switched laws are refolded at the apply (about 25 min, longer with the VM up).

**Decisions 3 (a), 4 (a) and 5 (a)**, Jason 2026-12-01.
- **The known limits** are in `switch-over/waste-water-and-climate-known-limits.md`: 2,197 rows.
  - NI Orders: 1,934 rows (NISI 2006/3336 Part XI included);
  - NISR 2016/76 reg.11, (1) and (2): 3 rows, its own commencement clause unread (`clause_unread`), Commencement reader;
  - text gone: 260 rows. The 10 EU rows among them are worded apart: the repeal is not held, or a later change dated by the feed undoes it (EU 2019/1842 Art.5(4): SI 2025/100's repeal 2025-02-02, its insertion of Art.5 2025-02-06).
- **`KnownLimits`:**
  - the file is registered;
  - `parse/1` fixed, test first: an EU row's id holds a space ("art.Article 5(4)"), and the old pattern `UK_[^ |]+` dropped such rows.
  - It is in the fold version, so the round and the 527 switched laws fold afresh.
- **The 340 rule-breach rows** switch on their new label (Decision 4 a). Pass rule 4 counts a breach named in `labels.json` as named.

## Settle (todo 5)

- **Code** (38dc46a9, hooks passed, Credo no new issue): the `KnownLimits.parse/1` fix and the file registered. The label-switch tests pass 8/8.
- **Rules after the limits** (`wwc-rules-after-limits.txt`; the round folded afresh one law at a time, with the VM detected): 340 rows breach. These are Decision 4 a's three groups named in `labels.json`, so they switch on the new label. 286 `legacy_unconfirmed` rows are listed apart. Pass rule 4 met.
- **Checked rows** (`wwc-checked.txt`): 744 in all, with 648 match, 47 known, 1 upstream and 48 changed. The 48 are OSRPA 31 and REACH 16 (Commencement reader) and NISI 1997/1774 1 (#209). Pass rule 5 met.
- **Golden from inputs** (`wwc-golden.txt`): 27/27. Pass rule 6 met.
- **Dry run** (above): 565 folded, 0 not. It was taken before the known limits, and the limits only keep old rows. Pass rule 7 met.

## The write (todo 6; Jason: Go, 2026-12-01)

- **Restore point** `wwc-switch-over-apply` (`wwc-restore.log`): lat_label_timeline, lat_change_log, provision_changes, provision_change_claims, lat_events.
- **Config** (9f50f777, hooks passed): the six families in `:label_families`.
- **Apply** (`wwc-apply.txt`, 54 min one law at a time with the VM up): 565 laws written, 0 failed.
- **Switched refold** (`known_limits.ex` moved the fold version): `mix lat.vocabulary --build --stale --workers 1`, `wwc-refold.log`.
- **Refold** (`wwc-refold.log`, 23 min, 1 worker): 0 built laws stale; 527 switched laws folded again, 0 failed.

## Check (todo 7)

- **`--stored`** (`wwc-stored.txt`, 63 min with the VM up): 0 rows differ in every family.
  - The round: 565 laws, 106,034 rows, 213,748 periods.
  - The eight earlier families are unchanged: OH&S 149, Maritime 117, EP 122, FIRE 26, Dangerous and Explosive 38, Gas & Electrical 12, Mines & Quarries 12, Offshore 51.
  - The round's counts differ from the dry run's by base only. The dry run counted the register's rows that get no new periods (headings and signed blocks, about 1,300). The kept known-limit rows add 1,852 periods.
- **`lat.stale --strict --switched`**: exit 0, with 0 of 1,092 switched laws stale. The 552 laws stale on labels and the parser belong to the families not yet switched.
- **`mix test`** (`wwc-mix-test.txt`, 326 s): 13,116 passed, 2 skipped, 0 failed. The flaky failure seen earlier did not come back.
- **Credo:** no code has changed since 9f50f777. The hooks on 38dc46a9 and 9f50f777 ran the Credo diff, which found no new issue.
- **Step close** (`wwc-step-close-2026-12-01.txt`): PASS for Feed reader, Markup reader, Commencement reader, Amending-law reader, Merge, Evidence, Label fold and Stale laws (0 stale). FAIL, all already parked: Sources 27, Extent reader 9, checked rows 48. Pass rule 9 met.

## Docs changed

- WORKFLOW §13 has the round's note, and the `switch-over-check` skill has its history.
- RULES is unchanged. Decisions 2 to 5 apply the known-limit and checked-row practice already written; no new rule was decided.
- DATA-ARCHITECTURE and GLOSSARY are unchanged: there is no new table or term.

## Step report

| Pass rule | Result |
|---|---|
| **Verdict** | **PASSED on its own rule; the close fails only on the three parked failures** |
| Every difference sorted by cause | ✅ 108,897 rows: 53,278 agree, 43,547 differ today, 12,072 in history only |
| Hand looks and the text-gone scan | ✅ no new fold class; three large classes went to you (Decisions 3, 4, 5) |
| Rules: 0 breaches outside the named ones | ✅ 340, all named (Decision 4) |
| Checked rows | ✅ 48 changed, all other steps' (Commencement reader 47, #209 1) |
| Golden from inputs | ✅ 27/27 |
| Dry run | ✅ 565 of 565 fold |
| After the apply | ✅ 0 rows differ in all nine families; 0 of 1,092 switched laws stale; 13,116 tests pass |
| Step close | ⚠️ Sources 27, Extent reader 9, checked rows 48, all parked; stale laws now PASS |

| Phase | What happened |
|---|---|
| Measure | Checked rows listed early: 51 changed, nothing new moved |
| Find | Shadow and rules over 108,897 rows; dry run; seeded hand looks (seed 1201); text-gone scan |
| Fix | The shadow's dates (staged changes, prospective rows); the known-limits list reading EU ids with a space |
| Settle | 2,197 rows named known limits; 3 checked rows accepted; golden 27/27 |
| Rebuild then fetch | Restore point; six families switched; 565 laws written; 527 switched laws refolded |
| Check and close | 0 differing in nine families; stale 0; tests green; step close |

| Decision | Chosen | What it means |
|---|---|---|
| The 3 parked checked rows | Take the fold's periods | Two rested on a feed record that is gone; NISR 2006/1 reg.6 is fully in force from 2011 |
| 1,934 NI Order rows with no new label | Keep old labels | They keep today's label until the commencement orders are held |
| 340 rows breaking a rule | New label | The new label is as good or better in every group |
| 260 rows with their text gone and no repeal held | Keep old labels | They stay repealed until the repeals schedules are read |

| Bugs by owner | |
|---|---|
| This step fixed | 3: the shadow's dates; two checked-row expectations (3 rows) |
| This step left open | none |
| Passed to other steps | Label fold: a provision beside a part commenced through its parts skips the law's partial stage (5 rows, NISR 2006/1) |
| Inherited | Sources 27, Extent reader 9, checked rows 48 |
