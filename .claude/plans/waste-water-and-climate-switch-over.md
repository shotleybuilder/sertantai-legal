# Plan: Waste, Water and Climate: Switch-over

## Context

This is step 13, the last step of the LAT Change Pipeline for the round "Waste, Water and Climate". The round has six families: WASTE, WATER & WASTEWATER, CLIMATE CHANGE, POLLUTION, AIR QUALITY and NOISE, with 565 built laws.

Labels side by side closed on 2026-12-01 and was pushed (1c5c883a). Its baseline for the 108,897 rows:

| Class | Rows |
|---|---|
| Agree | 42,995 |
| Differ today | 40,991 |
| Differ only in history | 12,808 |
| No stored timeline | 12,103 |

The step explains every difference. It then writes the round's `lat_label_timeline` from its merged changes and adds the six families to `:label_families`.

**State of the store (read-only checks, 2026-12-01):**
- The round's 565 laws are stale only on `labels_version` (the old-path labels this step replaces).
- None is parser-stale, so nothing needs a re-parse before the apply.
- The change register has 0 stale.
- The switched families' labels have 0 of 527 stale.

The round is four times the size of Fire and OH&S (27,206 rows), so the hand looks are sized by cause and law, never row by row.

**Aim:** every provision of the round gets labels from its merged changes, and each difference from today's label is explained or named. This serves AIMS `binds-on-date`: the labels answer "does it bind me on the date I pick" from the sources, not the old path.

**Session:** `.claude/sessions/lat-change-pipeline/2026-12-01-waste-water-and-climate-switch-over.md` (lane build), with the round meta's row.

## Parked for this step

| Item | What the plan does |
|---|---|
| `shadow-cause-dates-todays-period`: the shadow names a status or date cause's evidence only by today's period start and a change's full date. A staged change, or a row in force from its start and amended later, reads "none dated". About 27 rows in Fire and OH&S; wording only. | **Fixed first, test first.** It is this step's own code (`LabelShadow.deciding/3`), and `label_shadow.ex` is not in the fold version, so no refold. In a round this size, false "none dated" classes would send the hand looks after the wrong rows. |
| SI 2009/1348 reg.20(5) and (5)(b): checked rows resting on a feed record legislation.gov.uk has since dropped (2 rows) | **Re-reviewed against the sources held now.** The expectation is either accepted by the rule that moves it, or the fold is shown wrong and parked with its owner. The `--accept` runs only after a dry run and your decision (frozen expectations). |
| NISR 2006/1 reg.6: the checked row holds the parent wholly in force from 2008, against the rule `commenced-through-its-parts`, which gives 2011 (1 row) | The same as the row above. |
| #191 (performance) | **Out of scope** (an enhancement). |

**The other 48 changed checked rows are not this step's.** OSRPA's 31 and REACH's 16 are the Commencement reader's, and NISI 1997/1774 is #209. They stay parked with those steps. They are switched families' rows, already written; this round's apply does not move them.

## Inputs and outputs

- **Read:**
  - the fold's periods (fold cache, warm);
  - `lat_label_timeline`;
  - the stored changes and claims;
  - `legal_articles` text (the text-gone scan);
  - the checked rows and the known-limit lists.
- **Written:**
  - `lat_label_timeline` for the 565 laws (through `LabelRefresh`), after a restore point of `lat_label_timeline`, `lat_change_log`, `provision_changes`, `provision_change_claims` and `lat_events`;
  - the switched families' labels, refolded only if a fold-version file moves (the known-limits registration does);
  - `config :sertantai_legal, :label_families` (the six names);
  - `backend/data/reports/switch-over/waste-water-and-climate-known-limits.md` and its entry in `KnownLimits`, if any rows are named;
  - `switch_checked.json`, only for the 3 rows above and only on your decision;
  - the reports under `backend/data/reports/switch-over/wwc-*`;
  - the docs.

## Pass rule (fixed now; Fire and OH&S's, sized for the round)

1. **Causes:** `lat.label_shadow` sorts every differing row by cause, and the report is saved.
2. **Hand looks:** each cause naming no evidence ("none dated", "no repeal held", "undated") gets 12 seeded rows read by hand (seed **1201**), plus a profile by law. A class over 100 rows with no evidence, or more than 5 new classes, goes to you before any fix or name.
3. **The text-gone scan:** rows whose law text is "[Repealed]" or dots only, but whose new label reads in force. Each class is named or decided.
4. **Rules:** `lat.label_rules` finds 0 breaches outside the named known limits. `legacy_unconfirmed` is listed apart.
5. **Checked rows:** every row matches except the known rows, the upstream row, and the 48 rows parked with the Commencement reader and #209. The 3 Switch-over rows are resolved.
6. **Golden:** 27/27 from inputs.
7. **Dry run:** all 565 laws fold, with 0 rule breaks.
8. **After the apply:**
   - `--stored` shows 0 rows differing on every law written, with none failed, the switched families included if refolded;
   - `lat.stale --strict --switched` exits 0;
   - `mix test` and Credo diff are clean.
9. **Step close:** Stale laws PASS. Every other failure is already parked with its owner. Expected: Sources 27, Extent reader 9 and checked rows 48.

**Frozen:**
- golden and the extended golden;
- every gate's held names;
- `labels.json`;
- the checked rows, except the 3 rows above on your decision.

No reader or fold logic changes. Any fault found is parked (`bug-raise`) unless you give leave for that bug.

## Todos (8)

1. **Measure:**
   - open the session and the meta row;
   - run `lat.label_checked --list` early and save it, to confirm the 51 changed and that nothing new has moved since Labels side by side.
2. **Fix (`shadow-cause-dates-todays-period`), test first:**
   - a failing test in `label_shadow_test` (a staged change dated from its first stage; a row in force from its start and amended later);
   - then the fix in `LabelShadow.deciding/3`, matching a change's stage dates and the period where the row came into force;
   - `mix test` on the label tests, Credo diff, and a code commit with the hooks.
3. **Find, causes and rules:**
   - `lat.label_shadow --family "Waste, Water and Climate"` and `lat.label_rules`, both saved under `systemd-run … MemoryMax=14G`;
   - the text-gone scan (SQL over the dry-run rows and `legal_articles`, saved).
4. **Find, hand looks:**
   - 12 seeded rows for each no-evidence cause (seed 1201), and the large classes profiled by law and rule, each named by a rule, read right, or parked;
   - a decision for you, written in the session first, for any class over 100 rows with no evidence and for the 3 checked rows (with the dry run of `--accept`).
5. **Settle:**
   - `--list` each rule breach;
   - small classes named in `waste-water-and-climate-known-limits.md`, registered in `KnownLimits` (a code commit with the hooks);
   - the checked rows decided;
   - `label_checked` and golden from inputs.
6. **Dry run, then the write on your go:**
   - `lat.label_switch --family "Waste, Water and Climate" --rows`, with today's statuses old and new;
   - then a restore point; the six names in `:label_families` (a commit with the hooks); `--apply` for the round; and the switched families' refold, if the fold version moved, in the same sitting.
7. **Check:**
   - `--stored` for the round and for each refolded family;
   - `lat.stale --strict --switched`;
   - `mix test` and Credo diff;
   - the step close (on your go), saved, with each failure and its owner.
8. **Close:**
   - WORKFLOW §13 and the skill's history;
   - RULES, if a decision makes a rule;
   - the meta row (the round complete);
   - the frontmatter and the index;
   - commits by path;
   - the pickup memory;
   - the four-table step report.

   No push unless you ask.

## Out of scope

- The Sources fetch (#206, Sources 27) and the Extent reader's 9.
- The Commencement reader's 47 checked rows and #209.
- Reading repeals schedules for text-gone rows (Amending-law reader), and #191.
- Any reader or fold fix without your leave.

## Runs that need your go

| Run | Time (Fire and OH&S as guide, ×4 rows) | Writes |
|---|---|---|
| `label_shadow`, `label_rules`, `label_checked` | minutes with the cache warm; up to about 40 min cold | the fold cache, reports |
| Golden from inputs, `mix test` | about 5 min each | nothing |
| Dry run `--rows` | about 5–10 min | reports |
| Restore point | seconds | NAS |
| `--apply` for the round | about 15 min | `lat_label_timeline`, `lat_change_log`, `lat_events` |
| The switched families' refold (527 laws) | about 25 min | their labels |
| Step close | about 20 min | a report |

Approving this plan counts as your go for the read-only runs (shadow, rules, checked, golden, dry run, tests). The write (restore point, config, apply, refold) and the step close each get their own question.

## Time box

One day, plus a day if a decision needs a fix with leave.

## Verification

- The shadow and the rules are saved.
- Every no-evidence cause has a hand look, and every class is named.
- The text-gone scan is run.
- The rules show 0 breaches outside the known limits, and the checked rows pass the rule above.
- Golden is 27/27, and the dry run gives 565 folded with 0 breaks.
- After the apply, `--stored` shows 0 differing, `--strict --switched` exits 0, and `mix test` is green.
- The step close is saved.
