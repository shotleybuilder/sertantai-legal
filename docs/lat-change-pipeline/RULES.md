# LAT Change Pipeline: Rules

**DRAFT — for Jason to confirm.** Drafted 2026-11-03 (retrospective action 9). Each rule says what the **code does today** on the OH&S core family. Where a ruling and the code differ, the rule says so under **Differs**. Conflicting or reversed rulings are listed at the end under [Open decisions](#open-decisions), numbered so they can be answered in one batch.

## How to read a rule

Each rule has:
- a **name** (a short descriptive slug);
- one plain sentence;
- an **example** (a real provision);
- the aim or **principles** it serves (`AIMS.md`: one aim, `binds-on-date`, and six principles);
- the **code** that applies it;
- its **test**;
- its **origin** (session file and the date of the ruling).

Paths are short:
- **Code** is under `backend/lib/sertantai_legal/scraper/change_vocabulary/` unless it starts with `Amendment.`, `AmendingLaw.` or `Commencement.` (then `backend/lib/sertantai_legal/scraper/`).
- **Tests** are under `backend/test/sertantai_legal/scraper/change_vocabulary/`, except those starting `amendment/` or `amending_law/` (under `backend/test/sertantai_legal/scraper/`).
- **Golden** means the 27 provisions in `backend/test/fixtures/change_vocabulary/golden.exs`, run from inputs by `mix lat.vocabulary --golden`. **Extended golden** means the 23 in `golden_extended.exs`.
- **Origins** name session files in `.claude/sessions/change-vocabulary/`, without their date prefix.

**The label in brief.** A provision row has periods in `lat_label_timeline`. Each period has:
- `status`;
- `in_force_from`;
- `territory`;
- `changed_by` (one law, for compliance);
- `changed_by_all` (every law that made the text);
- `commenced_by`.

The fold works out a tier for each field (`primary` = the legal text, `derived` = legislation.gov.uk), but the table does not store it.

---

## 0. Making laws

Step 0 (added 2026-11-04). Code: `backend/lib/sertantai_legal/scraper/making_laws.ex` (`MakingLaws`), task `mix lat.making_laws`; tests `backend/test/sertantai_legal/scraper/making_laws_test.exs` and `making_laws_checked_test.exs`. Origin: `.claude/sessions/lat-change-pipeline/2026-11-04-maritime-safety-making-laws.md`.

### `making-from-own-text`
A law is making when at least one of its own provisions states a requirement ("shall" or "must") on someone, read outside quoted inserted text and outside standard phrases ("shall be construed", "shall apply", "shall be guilty", "shall not affect", "shall extend to", "shall remain in force", "shall be conclusive evidence" and the rest, an aside between "shall" and its verb allowed), and outside commencement words the commencement reader reads as no statement of its own. One such provision makes the whole law making, whatever else it amends.
- **Example:** SI 2026/306 (EPIRB and PLB Registration… (Amendment) Regulations): reg. 5(1) "The owner and master of a ship must ensure that every EPIRB … is registered". It is making, despite "(Amendment)" in its title.
- **Not:** the Food and Environment Protection Act 1985 (Guernsey) Order 1987, art. 3 "Part II … shall extend to the Bailiwick" (extent, not a requirement).
- **Designation (Fire and OH&S, Decision 1, Jason 2026-11-13):** an order that establishes an offshore safety zone ("A safety zone is (hereby) established around …") is making. The zone has legal effect of its own: the Petroleum Act 1987 s.23 forbids entry. This is `MakingLaws`'s `:designation` kind, and it covers 34 orders in the round.
- **Standard wording, Waste, Water and Climate (2026-11-18):**
  - "shall have the same meanings" (SSI 2005/22 reg.8(5));
  - an instrument's Parliamentary procedure, "shall (not) be subject to annulment / subsection" (Water Industry Act 1999 s.14(2));
  - money provided by Parliament or paid into the Consolidated Fund (the same Act s.16);
  - a law's own commencement by pronoun, "They come into force …" (SI 2020/1444 reg.1(2)).

  A duty "subject to" or "paid by" someone stays a requirement, and "is liable to pay … a fee" is one (SI 2020/1444 reg.3(1)).
- **Known limit, entry into force (Waste, Water and Climate, Decision 2):** "This Regulation shall enter into force …" is not yet commencement wording for the Commencement reader (`eu-enter-into-force`, parked there). A retained EU law's entry-into-force article therefore reads as a requirement, and 15 EU amending laws are held not making by review until that reader's fix. Making laws reads no commencement words of its own (`commencement_read_test`).
- **Read with its items:** a lead-in ending "shall–" takes its verb from each list item, so a saving ("shall– (a) remain in effect, (b) be deemed …": SSI 2006/475 art. 3) is standard wording. An aside may have two parts ("shall, except …, or …, be construed": SI 1974/2013 reg. 6).
- **Known limit:** any other law that designates (areas, directives, enactments) states no "shall" and reads changes only or no verdict; a designation's own effect is left to a human review (SSI 2026/57, Environmental Protection Decision 1; the Fire and Rescue National Framework Order 2012, Fire and OH&S Decision 2). An exemption worded "shall not … be required" reads as a requirement (the Fire Precautions Order 1989 art. 5(1); reviewed to not making, Fire and OH&S Decision 4). A prohibition stated only as an offence ("A person who supplies … is guilty of an offence") is standard wording (NI Single-use Vapes Regulations 2024; 2 laws in Environmental Protection, below the triage size).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `MakingLaws.kind/2`, `classify/1` · **Test:** `making_laws_test` "an own requirement", "mixed", "standard wording: extent, a commencement read as no statement, evidence, an aside after shall" · **Origin:** making-laws (Jason 2026-11-04); environmental-protection-making-laws (2026-11-08); fire-and-ohs-making-laws (2026-11-13); waste-water-and-climate-making-laws (2026-11-18)

### `changes-only-is-not-making`
A law whose operative provisions all change other laws (amend, revoke, modify, or commence them) is not making. Duties in the text it inserts belong to the law it amends.
- **Example:** Port State Control (Amendment) Regulations 2003 (SI 2003/1636): every provision amends or modifies the 1995 Regulations. Its old duty types had said making. A commencement worded "the day appointed for the coming into force of …" (EPA 1990 (Commencement No. 19) Order 2012) is a change too. So is a law that only modifies another ("has effect as if"): SI 2006/2988, reviewed to not making (Jason, Environmental Protection Decision 2).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `MakingLaws.kind/2` (the amending-law reader's clause operations and repeals tables) · **Test:** `making_laws_test` "amending only", "inserted text stating a duty" · **Origin:** making-laws (Jason 2026-11-04)

### `no-making-verdict-without-text`
Powers only ("may"), changes with powers, standard wording only (for example, text that is all repealed), no text held, or no provisions upstream (legislation.gov.uk holds a scanned print only, `NumberOfProvisions="0"`: the Cremation Regulations 1952) gives no verdict. The stored value stands, and the law goes to Jason's list.
- **Example:** Merchant Shipping (Port State Control) Regulations 2011: every regulation is ". . .". The register marks it in force (parked against the register).
- **Serves:** `unknown-over-guess` · **Code:** `MakingLaws.classify/1` · **Test:** `making_laws_test` "powers only", "standard wording only", "no text", "no provisions upstream" · **Origin:** making-laws (Jason 2026-11-04)

### `law-text-below-review-and-enrichment`
The text verdict is the resolver's `law_text` tier. It ranks below a human review and fractalaw's DRRP enrichment, and above every estimate: legacy duty types, triage, legacy `is_making` and the detector. Each tier it overrules is kept as dissent.
- **Example:** SI 2026/306's review said not making against its text; the review was corrected to making (Jason), not overruled by the text tier.
- **Serves:** `law-text-wins`, `unknown-over-guess` · **Code:** `Taxa.MakingResolver` (`@tiers`), `Legal.Making.evidence/1` · **Test:** `making_resolver_test` "the law's text …" · **Origin:** making-laws (Jason 2026-11-04)

### `lat-rows-for-making-laws-only`
LAT holds rows only for live making laws. Laws that only amend or commence are read from the XML store, never given rows. The Making laws step decides which laws are making and parses them before Sources.
- **Example:** Maritime Safety: 117 making (16 with rows before the step; 101 parsed in it), 51 not making. Environmental Protection: 116 making (53 with rows before; 63 parsed), 258 not making; only legislation.gov.uk's UK law is read (the family's 23 Australian laws are outside the pipeline). Fire and OH&S (a round of five families): 133 making by text (93 with rows before; 39 parsed, 34 of them safety-zone orders; SI 1989/76 reviewed not making), 65 not making, 21 no verdict (9.6%); laws misfiled in its families were refiled before the parse, never parsed into them (Decision 6). Waste, Water and Climate (a round of six families, 1,531 live UK laws, about 1,115 fetched): 544 making (182 with rows before; 375 parsed), 751 not making, 235 no verdict (15.3%, accepted: 82 are scanned prints before 1988; Decision 1); one misfiled law refiled (Decision 4). Round 4 (31 families, 6,620 live UK laws; scoped to QQ's register, Decision 4): 244 laws, 184 making (9 parsed, 3,232 rows; EU 2016/1387 then reviewed not making, its rows dropped, Decision 7), 41 not making, 19 no verdict (7.8%); 9 not-making laws holding rows keep them (Decision 5); 31 Welsh SIs held as uksi and wsi merged into the wsi name before the verdicts (Decision 1).
- **Serves:** `binds-on-date` · **Code:** `mix lat.making_laws`, `mix lat.reparse --store only` · **Test:** pass rule 5 of the step · **Origin:** maritime-safety-meta Decision 1 (Jason 2026-11-04)

### `family-re-parses-its-parser-stale-laws`
Each family's Making laws step re-parses its laws that were parsed by older parser code, after a read-only text diff (`mix lat.text_diff --laws … --store only`) shows what would move. So the parser backlog clears family by family, and no whole-corpus re-parse is needed.
- **Example:** 165 of the 266 switched laws were parser-stale. The text diff moved 1 row (a duplicate heading in the Merchant Shipping Act 1979), and the re-parse re-stamped all 165.
- **Serves:** `binds-on-date` · **Code:** `mix lat.text_diff`, `mix lat.reparse --store only` · **Test:** `lat.stale --strict --switched` · **Origin:** silent staleness #193, Decision 1 (Jason 2026-11-07)

### `a-round-is-its-exact-families`
A round of families runs each step once over all its families: `--family` takes the round's name, and the scope is the laws whose register family is exactly one of its names (the display marker dropped). A plain family name still matches as a substring, so earlier families' runs are unchanged.
- **Example:** `--family "Fire and OH&S"` gives 100 laws with rows from five families; `--family "OH&S"` would have added the switched OH&S: Occupational / Personal Safety's 149.
- **Serves:** `prove-one-family` · **Code:** `ChangeVocabulary.Rounds`, `Amendment.PatternSource.family_laws/1` and `family_filter/1` · **Test:** `rounds_test.exs`, `architecture/family_scope_test.exs` · **Origin:** round-scope (Jason 2026-11-13)

## 1. Status

### `five-statuses`
A period's status is one of `in_force`, `in_force_partial`, `prospective`, `repealed` or `repealed_saved`. Nothing else is written, and periods never overlap.
- **Example:** a row with an unknown status or two overlapping periods stops the write for its law.
- **Serves:** `binds-on-date` · **Code:** `LabelPeriods.violations/1`; `LabelSwitch.timeline/2` refuses to write · **Test:** `label_periods_test` "an overlap, an open period before another, an empty period, an unknown status" · **Origin:** `cv-05-consumers` (2026-10-31)

### `period-only-on-change`
A day opens a new period only when it changes a label field. A day that changes only tiers or nothing at all is merged into the running period.
- **Example:** a feed commencement re-stating a provision already in force opens no period.
- **Serves:** `binds-on-date` · **Code:** `Label.fold/3` (`visible/1`) · **Test:** golden · **Origin:** `cv-s09-label-fold` (round 1, 2026-10-30)

### `prospective-until-commenced`
A provision whose only commencement comes after its start is prospective until then. A made version's "Prospective" markup holds only as at the day its text is valid: a commencement after that day overrides it.
- **Example:** NISR 1997/248's made text marks every row prospective. The rows are in force from their commencement (730 rows were wrongly prospective before this rule).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Label.Start.period/4` (`markup_prospective?/3`) · **Test:** `label_fold_test` "the markup's Prospective holds only as at the text's valid day" · **Origin:** `cv-s09-label-fold` (round 1, 2026-10-30)

### `inserted-into-uncommenced-host`
A row inserted into a provision that its own law has not yet brought into force is prospective until that law commences it.
- **Example:** 2007 c.19 s.7(3)(aa), inserted 2008-04-01 into s.7, is prospective until SI 2008/401 brings s.7 in on 2008-04-06.
- **Serves:** `binds-on-date` · **Code:** `Label.Start` (`host_prospective?/3`) · **Test:** `label_fold_test` "inserted into a provision not yet in force" · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (round 9)

### `partial-commencement-is-partial`
A commencement for some purposes only makes the provision partly in force. One on the start day makes it partly in force from the start, not prospective.
- **Example:** SI 1992/3004 reg.20(2).
- **Purposes include powers:** a stage in force only "for enabling the exercise of power to make regulations" is for some purposes (CJA 2003 s.254(6A)).
- **Serves:** `binds-on-date` · **Code:** `Label.Start.period/4`, `Label.Day.apply/4`; `Qualification` (purposes class) · **Test:** `label_fold_test` "a partial commencement on the start day"; `qualification_test` · **Origin:** `cv-s09-label-fold` (round 1, 2026-10-30); purposes include powers: Jason 2026-11-04, `maritime-safety-feed-reader` Decision 2

### `commencement-for-one-territory`
A commencement for one territory puts the provision in force there and widens where it is in force. Each such commencement opens a new period. A wholly-for-one-territory commencement ("for W. in so far as not already in force") counts as one. A provision already partly in force everywhere stays partly in force until every territory is wholly commenced: one status per period, and never "in force" where it is only partly in force. A completing stage that names or excepts a territory ("wholly in force for E.", "…except in relation to W.") is partial: complete there only. A staged removal's stages carry their territory as commencements do.
- **Example:** CROW 2000 s.13 is in force for England in 2004 and for Wales in 2005. MSA 1995 s.85(8), partly in force from 2006-07-19: still partly in force after WSI 2007/204 (Wales, 2007-04-02), and in force everywhere from SI 2007/1375 (E, S, NI, 2007-07-01).
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Label.Day` (`commenced_for/4`, `full_in/2`, `partial_until_all/3`), `Label.Facts.territory_only/1` · **Test:** `label_fold_test` "a commencement for one territory"; "a row partly in force, fully commenced one territory at a time" · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (golden convention C13); the partial case Jason 2026-11-06 (option A, Gemini Flash agreeing), `maritime-safety-label-fold` Decision 2; territorial completion partial and removal-stage territory: Jason 2026-11-13, Fire and OH&S: Feed reader, Decision 3 (`Qualification.partial?/1`, `Readers.Feed.stage_claims/3`; `feed_territorial_completion_test`, `feed_removal_stage_territory_test`)

### `most-specific-commencement`
A provision commenced in its own right takes no ancestor's commencement. Otherwise the nearest ancestor's applies, then the whole law's.
- **Example:** SI 2008/401 commences 2007 c.19 s.2(1) "except paragraph (d)", so (d) keeps its own date.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Label.fold/3` (`nearest_commencements/1`) · **Test:** `label_fold_test` "the most specific commencement governs" · **Origin:** `cv-s09-label-fold` (batch 1, 2026-10-30)

### `commenced-through-its-parts`
A parent whose children are commenced one by one is partly in force from the first child's commencement.
- **Example:** European Union (Withdrawal) Act 2018 s.6 (golden).
- **Serves:** `binds-on-date` · **Code:** `ChangeVocabulary.Parts` (source `:parts`, derived) · **Test:** golden · **Origin:** `cv-03-readers` (2026-10-21); `cv-s09-label-fold` (round 1)

### `partly-in-from-a-part-ahead-of-its-own-day`
A provision with a full commencement of its own is partly in force from the first commencement of a provision directly under it, where that comes earlier and some part is not yet wholly in force then. Not where its own commencement is for one territory (the territories say where it stands), nor where every part is wholly in force that day (the sources disagree on the day; it is not partly in).
- **Example:** NERC 2006 s.61: s.61(1) partly from 2006-10-01, the section wholly from 2007-05-10 (SI 2007/816). Not: ukpga 2003/33 s.10(2), commenced for S by SSI 2005/52; SI 2025/1218 reg.4, its paragraphs 2027-05-18 by its clause and reg.4 2027-05-19 by the feed. 115 rows in about 40 laws moved, history only.
- **Serves:** `binds-on-date` · **Code:** `Label.EarlyPart.add/2` (in `Label.fold/3`, after `Stages.unfold/1`; a `parts:` record as `ChangeVocabulary.Parts` makes) · **Test:** `label_fold_test` "a part commenced before its section's own full commencement" · **Origin:** Jason 2026-11-30, Waste, Water and Climate: Label fold, Decision 4

### `container-prospective-while-its-rows-are`
A Part, Chapter or Title row is prospective, in place of its in force periods, until the first day a row it holds is not prospective. Only rows that are not containers count, and only where each of them is there by the container's first in force day (a row begun later says nothing of before).
- **Example:** asc 2025/4 Pt 2, Pt 3, their Chapters and Pt 4, in force from 2025-09-12 while every section waited for orders: now prospective. Not: NISR 2017/90 Pt 4, its regulations begun by the 2020 substitution. 59 container rows; 16 change today's status (asc 2025/4 13, anaw 2016/3 Pt 3, asp 2026/6 Pt 1, nia 2016/13 Pt 1), each holding only prospective rows.
- **Serves:** `binds-on-date` · **Code:** `Label.Containers.open/2` (before `close/2`, `Fold`) · **Test:** `label_containers_test` "a Part or Chapter is prospective while every row it holds is" · **Origin:** Jason 2026-11-30, Waste, Water and Climate: Label fold, Decision 4

### `part-takes-no-date-while-a-provision-is-left`
A Part or Chapter no rule names takes its date from its first provision to come in only while no provision in it is left to an order or partly in. Otherwise it takes no date, so the fold cannot carry a neighbour's day to a provision never brought in. A row no rule speaks to (the signature) holds nothing back; a cross-heading still takes its first provision's day (the fold does not carry a heading's date down).
- **Example:** Health and Care Act 2022 Pt 5: s.132 in for making regulations on 28 May 2022, s.138 left to regulations; Pt 5 takes no date, and s.138(2)(a) reads prospective (golden). 83 Parts or Chapters in 27 laws lost a borrowed date.
- **Serves:** `binds-on-date` · **Code:** `Readers.OwnCommencement` (`borrowed/4`, `held_back?/1`) · **Test:** `own_commencement_test` "a Part with a provision left to an order takes no date from its first provision in force" · **Origin:** Jason 2026-11-23, Waste, Water and Climate: Commencement reader, Decision 21 (a)

### `whole-new-text-ends-partial`
A whole substitution or insertion that is fully in force ends a partial status, because the partly commenced text is gone.
- **Example:** HSWA 1974 s.10, substituted by SI 2008/960.
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` · **Test:** `label_fold_test` "a whole substitution fully in force ends a partial status" · **Origin:** `cv-s09-label-fold` (round 1)

### `removal-in-part-is-partial-only-if-kept`
A removal "in part" leaves the provision partly in force only when its text is kept (RetainText) or the removal is staged for some purposes. If the words are gone, it is a words repeal and opens a new version.
- **Example:** Factories Act 1961 s.125(2)(j).
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` · **Test:** `label_fold_test` "a removal in part (C7)" · **Origin:** golden convention C7 (`cv-01-architecture-review`, 2026-10-21); `cv-s09-label-fold` (round 1)

### `modification-is-not-a-change`
A modification ("shall have effect as if …", "be read as if …") changes no text and opens no period.
- **Example:** SI 1981/917 reg.8(2): a 1993 "modified as follows … for regulation 8 substitute" is not a version (extended golden).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Amendment.Reader` (`@modification`); `Placement` (`@text_changes`); `Readers.Feed` ("modified" has no level) · **Test:** extended golden SI 1981/917 reg.8(2) · **Origin:** Jason 2026-10-22 ("I agree the logic"); Jason 2026-10-30, `cv-s09-label-fold`
- **Forms** (Jason 2026-11-06, option A; Maritime Safety: Amending-law reader): "has effect as if", "shall have effect as if", "shall apply … as if", "applies … as if", "be read as if" and "be construed as if" are modifications, in the instruction's own words only. "as if" inside quoted or affected words is part of a real amendment ("omit 'and as if references …'", SI 2026/607; "before 'as if' insert", SI 2019/696). Deeming provisions and transitional savings ("shall continue to apply … as if …") are modifications. **One exception:** the older "shall have effect as if the following section(s) were inserted" (EMASA 1972 s.3 on Factories Act 1961 s.10A) is an insertion; legislation.gov.uk applies it as text. **In code** (Environmental Protection: Amending-law reader, 2026-11-10): `@modification` reads these forms in the instruction's own words with quotes removed (`Reader.no_change?/1`); SI 1995/3128 reg.10(3) on MSA 1995 s.97(1) gives no change. Review: `backend/data/code-reviews/2026-11-06-as-if-modifications*.md`.
- **A Schedule of modifications** (Waste, Water and Climate: Amending-law reader, Settle, 2026-11-28): where the provision a Schedule's Reference names says the provisions "shall have effect subject to the modifications specified in" it, the Schedule's "for … there shall be substituted" changes no text (`Reader.ModifyingSchedule`; SI 1974/1885 Sch.2 on the Explosives Act 1875 had read as 42 changes; SIs 1974/1941, 1943, 1986 and 2013 the same). "subject to the following modifications" in an instruction's own words is the same form (`@modification`).
- **Differs:** a pointer "Section 125 … shall be modified as follows—" now has its items read as insertions (SI 1988/1655 reg.23 on Factories Act 1961 s.125(7)–(9); `Amendment.Reader.items/4`, test `amendment/reader_test` "modified as follows"). See open decision 7.

---

## 2. In force from (dates)

### `in-force-from-current-text`
`in_force_from` is the day the current text took effect: the start, or the latest text change or commencement. It is empty while the provision is prospective or partly in force.
- **Example:** HSWA 1974 s.11(1) is in force from 1974 under its first wording, then from 2008 under the 2008 substitution.
- **Serves:** `binds-on-date` · **Code:** `Label.Start.period/4`, `Label.Day.apply/4` · **Test:** golden; `label_fold_test` "a change to it before the substitution: it was there" · **Origin:** D1, Jason 2026-10-13 (lat-refactor sessions); `cv-02-vocabulary` (2026-10-21); Jason 2026-10-31, `cv-06-switch-over`

### `commencement-opens-a-version`
Each commencement opens a period with its own date. Its law goes in `commenced_by`.
- **Example:** HSWA 1974 s.78 is commenced by SI 1974/1439.
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` · **Test:** `label_fold_test` "commenced_by: a commencing order" · **Origin:** D1 (2026-10-13), re-stated 2026-10-21; split into `commenced_by` 2026-10-30 (see open decision 1)

### `renumbering-opens-a-period`
A renumbering is a text change. It opens a period dated by the renumbering and credited to its law.
- **Example:** SI 2017/544 reg.1(1) is in force from 2024-11-04 for its renumbered period (golden).
- **Serves:** `binds-on-date` · **Code:** `Label.Facts.text_changes/0` · **Test:** golden · **Origin:** golden convention C4 (`cv-01-architecture-review`, 2026-10-21)

### `date-from-the-law-first`
A change's date comes from the law's commencement (its clause and the orders read), then the law's own text, then the feed's first stage, then the feed.
- **Example:** HSWA 1974 s.47(4) is dated 2013-10-01 by ERRA 2013's commencement, not by the feed's earlier "specified purposes" stage.
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`@table` `date`) · **Test:** `evidence_test` "a commencement read from the law dates the change over the feed" · **Origin:** Jason 2026-10-21, `cv-03-readers` (this reversed "effects first", 2026-10-18)

### `feed-placeholder-date-is-no-date`
A feed stage qualified "in accordance with" its law's own clause, and dated on the day that law was made (an SI) or passed (an Act), gives no date. legislation.gov.uk then holds the day as a placeholder for the clause it points to, so the change takes its date from another source or is left as a gap. A stage qualified this way on any other day keeps its date.
- **Example:** SI 2016/562's Schedule 2 changes to SI 2006/2988 and EPA 1990 Part IIA. The feed says "coming into force in accordance with art. 1(2)-(5)" and dates them 2016-05-04, the day the Order was made, but they come in on "the main commencement day", the Protocols' entry into force for the UK. Finance Act 2026 Sch.14 is the second case: "with effect in accordance with Sch. 14 para. 18", dated on Royal Assent.
- **Serves:** `unknown-over-guess` · **Code:** `Readers.AffectingMade` (the `{:law, :made}` claim, from `legal_register`'s made or enactment date); `Evidence` (`:not_made_day`) · **Test:** `affecting_made_test` · **Origin:** the agent pass, Environmental Protection: Evidence (Decision 4, Jason 2026-11-11; 15 changes in 2 laws)

### `partial-follows-its-date`
"Partial" is taken from the same source as the date. A date the law gives, with no partial claim of its own, is the day the change is fully in force.
- **Example:** HSWA 1974 s.47(4).
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`partial_with_date/1`) · **Test:** `evidence_test` "partial is the date's" · **Origin:** `cv-s08-evidence` (batch 1, 2026-10-29)

### `territorial-stages-date-only-the-undated`
An amending provision commenced territory by territory and never in full dates its changes from its first stage, partly in force. It does so only where no other source dates the change: the stage ranks after the feed's date, names no commencing order, and an order for one territory alone dates nothing, because that order is a devolved Act's whole reach.
- **Example:** EA 1995 s.57 inserted EPA 1990 Part IIA, commenced for England on 2000-04-01, Scotland on 2000-07-14 and Wales in 2001. Part IIA is in force in part from 2000-04-01, no longer from EA 1995's making. HSWA's Railways Act 2005 changes keep the feed's 2006-04-01. TCPA 1990 s.78(4BA), by anaw 2015/4 for Wales only, keeps the feed's stages.
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Readers.AmendingCommencement` (`claims/3`); `Evidence` (`{:commencement, :date_staged}`, `:partial_staged`) · **Test:** `amending_commencement_test` "commenced territory by territory"; `evidence_test` "a territory-by-territory commencement's first stage" · **Origin:** Environmental Protection: Switch-over, Decision 3 (B), Jason 2026-11-12; each later stage as its own change (A) is parked with the Amending-law reader

### `schedule-commences-with-its-introducer`
A Schedule comes into force with the provision that gives it effect.
- **Example:** Energy Act 2013 Sch.12 is commenced by SI 2014/251.
- **Serves:** `law-text-wins` · **Code:** `Commencement.ScheduleEffect`; `Readers.AmendingCommencement` · **Test:** not found in the change-vocabulary suite · **Origin:** Jason 2026-10-29, `cv-s08-evidence`

### `no-royal-assent-for-acts-by-order`
An Act brought in by orders we don't hold has no start date, never Royal Assent. No period is written before the first dated day: the row is unknown until then.
- **Example:** Control of Pollution Act 1974 s.101 (golden: `in_force_from` empty).
- **Serves:** `unknown-over-guess` · **Code:** `LabelSource` (start), `LabelPeriods.periods/4` (no period from the 1900-01-01 placeholder) · **Test:** `label_periods_test` "no period from the placeholder start" · **Origin:** golden convention C10 (`cv-01-architecture-review`, 2026-10-21); `cv-06-switch-over` (2026-10-31)

### `left-to-an-order-date-unknown`
A provision its own law leaves to an order we don't hold reads in force from the law's start, with its in-force date unknown (a counted gap). It never takes the law's start as its in-force date. A dated insertion or a start-day commencement still dates it.
- **Example:** 157 rows in Environmental Protection, OH&S and Maritime Safety (`OwnCommencement` `:by_order`) read in force from the law's start with that day as in_force_from.
- **Serves:** `unknown-over-guess` · **Code:** `LabelSource` (`by_order`), `Label.Start` (`by_order_undated?/2`) · **Test:** `label_fold_test` "a row its own law leaves to an order we don't hold" · **Origin:** Jason 2026-11-11, Environmental Protection: Label fold, Decision 8 (the parked J6)

### `own-clause-early-start`
A row its own law's clause commences before the law's general start, once the law is made, begins on that day: prospective from the making, in force from the clause's day.
- **Example:** WSI 2026/103 brings Part 7 into force the day after it was made, though its general start is 2027-10-01 (1,720 rows in 4 laws).
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Label.Start.early_own/2`; gate check `start: an own commencement before the law's start dropped` · **Test:** `label_fold_test` "its own law's clause commencing it before the law's general start" · **Origin:** the agent pass, Environmental Protection: Label fold (2026-11-11)

### `a-qualifier-binds-its-own-item`
In a commencement list, "so far as relating to …", "in relation to …" or "except …" qualifies only the item it follows. The other items of the statement come in fully, and are kept by name when the day is unread.
- **Example:** 1996 c.53 s.148: ss.126–145 fully on 1996-09-24, s.147 in relation to; 1984 c.12 s.110(4): Sch.7 Part III stays named (unread) beside s.109(6) "so far as relating to that Part".
- **Serves:** `law-text-wins` · **Code:** `LawStart.Provisions` (`list_groups`, `subject_groups`, `beside/2`), `Commencement.OwnClause.group_when/1` · **Test:** `own_clause_statements_test` · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer call 2; held moves accepted by Decision 4 a

### `completing-form-is-full`
"So far as not already in force", "to the extent that it has not already come into force" and "has not already been commenced" complete a provision's start: a full start, for the place the words name. Only a place, with no completing words, leaves it partial.
- **Example:** SI 2006/266 brings in the Railways Act 2005 Sch.3 "to the extent that it has not already come into force" on 2006-04-01 (HSWA s.11(1), s.14, s.16); SI 1992/2984 brings in 1991 c.22 Sch.8 for England and Wales, fully.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Commencement.Order` (`@full`), `Order.Territory.completing/1` · **Test:** `order_list_reading_test`, `order_day_forms_test` · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer calls 4 and 6

### `another-laws-entries-are-not-the-acts`
In an order's list, entries that name another law's provisions belong to that law, never to the Act commenced: a repeals Schedule's "entries relating to …", and another Order's Articles under "Schedule 4 in so far as it relates to —".
- **Example:** SI 2005/1909's "The entries relating to Schedule 2, Schedule 3 and Schedule 6 of the Railways Act 1993" were read as the Railways Act 2005's own Sch.3, so HSWA's changes took 2005-07-24 (20 checked rows); NISR 2006/257's "Articles 3 to 20 and 49A to 52 of … the Fire Services (Northern Ireland) Order 1984".
- **Serves:** `law-text-wins` · **Code:** `Order.Entries`, `Order.drop_other_laws/2` (`@other_order_articles`), `Order.named?/2` (an Act's title never matched as the tail of a longer one) · **Test:** `order_list_reading_test`, `order_day_forms_test` · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer calls 4 and 6

### `devolved-order-carries-no-territory`
A devolved legislature's order on its own legislature's Act carries no territory of its own; the Act's extent gives it. A place named in an item's heading or a table's description is the provision's subject, never its territory.
- **Example:** SSI 2025/170 on an asp: "everywhere, fully" (the asp's extent bounds it); SI 1972/1763's table "Possession of firearms by persons convicted of crime in Northern Ireland" gives no NI.
- **Serves:** `law-text-wins`, `no-default-territory` · **Code:** `Order.Territory` (`of_title/1`, `of_type/2`), `Order.Asides` · **Test:** `order_list_reading_test` · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer call 1; held moves accepted by Decision 4 a

### `held-amenders-derived`
The amending laws whose own commencement clauses are read are derived in code: the amending laws of a family's stored changes that are held, less laws with LAT rows (read with their own law) and commencement orders. They are never listed by hand.
- **Example:** Fire and OH&S: 319 laws to read, 112 of them with no rules before; `rules_not_held` 106 → 50.
- **Serves:** `fix-where-owned` · **Code:** `Commencement.HeldAmenders`; `mix lat.commencement --amenders --family F`, `--read-amending --family F` · **Test:** `held_amenders_test` · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer call 3

### `a-re-read-reads-every-stored-order`
A re-read of a law's orders reads its cached order list and every order whose rules for it are stored. An order dropped from the list loses its rules only if its own text no longer commences the law.
- **Example:** 1995 c.25 by SIs 1996/2560 and 1996/396; 2000 c.38 by SI 2002/2024 (36 rules in the round).
- **Serves:** `law-text-wins` · **Code:** `Store.order_sources/1`, `mix lat.commencement --read-orders --family F` · **Test:** `store_test` "order_sources/1" · **Origin:** Fire and OH&S: Commencement reader (2026-11-14), fixer call 5

### `a-step-re-reads-its-sources-rules`
A step's re-read takes every commencement source the family's changes cite whose rules are on older reader code: own clauses (`--read`, `--read-amending --law`), feed rules (`--effects --law`, from the store only) and orders (`--read-orders --held`). Then the family is rebuilt.
- **Example:** Fire and OH&S: 129 source laws (88 with LAT rows in other families, 40 with feed rules, 2 with orders) took the round's Commencement reader stale laws from 56 to 0.
- **Serves:** `fix-where-owned` · **Code:** `Store.Inputs.readers/3`; `mix lat.commencement --effects --law A,B` (`effects_scope/1`, `effects_writes/2`) · **Test:** `lat_commencement_effects_scope_test` · **Origin:** Jason 2026-11-14, Fire and OH&S: Commencement reader, Decisions 5 a and 6 a

### `feed-pending-dated-applies`
A change the feed holds prospective and not yet applied applies on its date where the feed gives one. legislation.gov.uk's text lags; the date stands. An undated one changes nothing (`Undated.pending?`).
- **Example:** 240 such changes in three families: 186 undated (skipped), 54 dated (applied).
- **Serves:** `source-authority` · **Code:** `Label.Undated` (`pending?/1`) · **Test:** `label_fold_test` "never one the feed holds prospective and unapplied" · **Origin:** Jason 2026-11-11, Environmental Protection: Label fold, Decision 9 (the parked J4)

### `royal-assent-only-when-nothing-else`
An Act with no commencement clause is in force on Royal Assent (Interpretation Act 1978 s.4). An amending Act's Royal Assent dates only what no other rule reaches. Its "first start" is its orders' earliest date, not its Royal Assent.
- **Example:** ERDRA 1998's changes to HSWA 1974 s.24 date from 1998-08-01 (SI 1998/1658), not from Royal Assent on 8 April.
- **Serves:** `law-text-wins`, `unknown-over-guess` · **Code:** `Readers.OwnCommencement`; `Readers.AmendingCommencement`; `Readers.AmenderStart.first_start/1` · **Test:** `amender_start_test` "an Act's Royal Assent only when nothing else dates it" · **Origin:** `cv-s08-evidence` (batch 1, 2026-10-29); `cv-06-switch-over` (batch 5, 2026-11-02)
- **Differs:** an Act whose own commencement section is repealed still falls back to Royal Assent (HSWA 1974 s.79 by the 1985 c.9 repeal; 1920 c.65). See open decision 9.

### `purposes-staged-last-completes`
A provision brought in by items that each name a purpose of their own, none "for all other purposes", is partly in force from the first item's day and fully from the last's. What each purpose means (a class of person, property or activity) is fractalaw's to tag, not the reader's.
- **Example:** SI 2015/962 reg.1(3): "Part 3 comes into force— (a) on 1st April 2017 in relation to non-domestic PR property, (b) on 1st October 2017 in relation to domestic PR property": Part 3 partly in force from 1 April 2017, fully from 1 October 2017 (498 rows agreeing with the feed).
- **Serves:** `binds-on-date` · **Code:** `LawStart.Provisions` (`list_head/5`, `last_purpose_completes/1`) · **Test:** `own_clause_purpose_stages_and_named_forms_test` "a provision's items each for a purpose" · **Origin:** Jason 2026-11-22, Waste, Water and Climate: Commencement reader, Decision 14 (b) ("partly in force from 1 April to 1 October and fully thereafter")

### `purpose-names-own-provisions`
Where a narrow purpose names the law's own provisions ("for the purposes of regulations 1, 2 and 3"), it is a list: those provisions are fully in force on its day, every other provision from the last day, and none is partly in force. A narrow purpose that names no provision of the law keeps the law partly in force until the last day. The law as a whole reads partly in force between the days as a read-through of its provisions' labels (the Label fold's question).
- **Example:** SI 2018/1221 reg.2: regs 1–3 fully on the 22nd day after laying, the rest on exit day; SI 2015/776 art.18(1) and SI 1991/346 the same shape.
- **Serves:** `binds-on-date` · **Code:** `LawStart.PurposeStages.settle/2` · **Test:** `law_start` purpose-stage tests (SI 2015/776, SI 1991/346, SI 2018/1221) · **Origin:** Jason 2026-11-21, Waste, Water and Climate: Commencement reader, Decision 2

### `eu-applies-from-is-the-start`
An EU law's "It/This Regulation shall apply from <day>" is its start, before EUR-Lex's date; "Article(s) N shall apply from <day>" dates those articles; "shall enter into force" is read as commencement words. Directives are left out (`eu-directive`).
- **Example:** EUR 2016/879, 2018/2066, 2019/2088 (staged articles); 11 laws with a whole-law apply-from day.
- **Serves:** `binds-on-date` · **Code:** `LawStart.EuWords`, `LawStart.Eu` (`:eu_applies_from`), `SentencePatterns` · **Test:** `own_clause_eu_applies_from_test` · **Origin:** Jason 2026-11-21, Waste, Water and Climate: Commencement reader, Decision 4 ("The commencement reader works to extract info from commencing text")

### `commencement-feed-gate-is-two-way`
The Commencement reader's check compares every row with the feed's commencement record, and every `differ`, `feed_only` and `feed_partial_only` row is grouped by cause and each group statused: ours (`fix:`), the Feed reader's (moved to it), or a yardstick difference (`known:`); each names its owning step (`feed-differences-are-patterns-by-feed-coverage`). A difference the law's own words prove the feed wrong is a feed error, written row by row with its proof to `feed_errors.json` through the accept path; a difference with no proof in the words is not a feed error.
- **Example:** SI 2024/1332 reg.1(3)(b): 32 rows the feed has fully in force from 12 December 2024, the words bringing them in only for interpretation; SI 2012/2079 Part 9 (a 2021 for 2012 typo in the feed).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Commencement.FeedDifferences`, `Commencement.FeedErrors`; `lat.commencement_check`; `test/fixtures/commencement_check/feed_differences.json`, `feed_errors.json` · **Test:** `feed_differences_test`, `feed_errors_test` · **Origin:** Jason 2026-11-21, Decision 5 ("it cannot be a one way Gate"); Decisions 12 and 14 (c), 2026-11-22

### `feed-differences-are-patterns-by-feed-coverage`
A difference between the feed and the Commencement reader is read as a pattern, as in the catalogues, and the pattern is looked for in the laws whose commencement legislation.gov.uk's feed does not hold. That cut is practical: does the feed give the data for the law? A law is covered when its stored feed holds a dated coming-into-force record (Decision 1 (a), Jason 2026-11-24): 559 of the 1,644 laws with LAT (109 of 508 before 2002, 450 of 1,136 from 2002), since a law wholly in force on one day has none. An order's wording is judged by whether the Act's feed holds a record made by that order. Where the feed holds it, the feed is the date, unless the law's own words prove it wrong (a feed error, then the Reader). Where it doesn't, the Reader is the source of truth, and the feed's differences elsewhere make it accurate. So a pattern the laws without feed data hold is the Reader's to fix. A pattern found only in laws the feed covers is a known limit for the Reader, and the feed is the yardstick. A pattern whose Reader reading is right and whose difference is the feed's own staging (one order per territory) is a yardstick difference wherever it is held. The build takes the feed's date (Merge, #200; Jason 2026-11-29: "Feed date wins unless proven wrong. That's what Feed first means. Reader used when there is no Feed."). On a row whose coming into force the feed dates, a Reader commencement on a day the feed doesn't hold gives way to the feed's. On a row proven a feed error (`feed_errors.json`), nothing gives way: the Reader's date governs, and the feed's record stays as the error's evidence, since the commencement check proves each entry against it (dropping it staled 416 entries, 2026-11-29). A row the feed doesn't date keeps the Reader's. A covered law's row the feed leaves undated with a Reader date apart from the law's start, or a row whose fed holder has another day, needs careful handling, since it may be a bug on either side. Those rows are the Commencement reader check's to review. The amendment dates' rule is Evidence's (§7 `legislation-gov-uk-over-the-law-where-they-differ`): the feed's date likewise, with its partial flag and commencing law. The Reader grows no more complex than the laws only it reads require. Every difference is owned by one of our steps, never by legislation.gov.uk: we take what it gives.
- **Example:** the 9 wordings of 2026-11-25. Held where the feed is silent, so fixed in the Reader: a provision tied to another law's provision (SI 2006/641 reg.15, by the Water Act 2003 s.7's order), an item's own bracketed exception mid-list (SI 1964/191 Sch.1 Pt III), alternative days, whichever is later (SI 2020/1265 art.25; NISI 1999/662 stays unread, one day dated by no source). Held only where the feed speaks, so known: NISR 2011/127's omitted paragraph, SI and WSI 2016/359's purpose stages, NISR 2007/194's table limits, SI 2009/359's application exception, WSI 2004/1488's territory paragraph. A yardstick difference: 2003 c.33's one order per territory.
- **The build:** 1,114 rows in 69 laws the feed dates had a Reader commencement on another day (2026-11-29). Of the covered laws' rows the feed leaves undated, 49,587 fall on the law's start; 14,593 in 92 laws fall on another day, and 5,318 in 48 laws sit under a fed holder on another day.
- **Serves:** `binds-on-date` · **Code:** the build: `Merge.OwnCommencement.feed_first/3`, `Primary.feed_errors/1`; `Commencement.FeedDifferences` (`owner/3`); `Commencement.FeedCoverage` (`of/1`, `by?/2`); `Commencement.Review.DifferencePatterns` (`verdict/2`, `status/4`); `mix lat.difference_patterns [--rejudge [--write]]`; `mix lat.commencement_check --coverage`; `Measures.FeedYardstick` (by owning step) · **Test:** `feed_differences_test`, `feed_coverage_test`, `difference_patterns_test`, `feed_yardstick_test` · **Origin:** Jason 2026-11-23, Commencement reader staleness, Decision 1; coverage cut and re-judging, Jason 2026-11-24 (Decisions 1 and 2, session "Commencement reader: feed differences as patterns")

### `a-re-read-writes-only-changed-rules`
A commencement re-read writes a source's rules only when they differ from those stored in the write's scope. Identical rules move only the reader stamp, and `read_at` stays, so no build that read them goes stale. Each rule is stamped by its own read path (clause, orders, feed), so a fix to one path stales only its own rules and the builds reading them.
- **Example:** the round re-read with unchanged code: 1,534 laws, 0 written, all "unchanged (stamp only)", in 29 s; an orders-only edit moves only the orders stamp.
- **Serves:** `binds-on-date` (at a cost a step can carry) · **Code:** `Commencement.Store.write_changed/3`, `Store.stale_condition/1`; `Commencement.ReadVersion` (`Clause`, `Orders`, `Effects`) · **Test:** `store_test` "an identical re-read writes nothing but the reader stamp"; `CommencementReadStampsTest` · **Origin:** Jason 2026-11-23, Commencement reader retrospective, Decision 1 (a); Commencement reader staleness

### `instrument-stating-no-day-on-its-made-date`
An instrument (never an Act, a Church Measure or an EU text) that states no day for any of its own provisions is in force at the start of its made date (`ukm:Made`): the general rule for instruments, as an Act's is Royal Assent. A sentence bringing in another law's provisions ("The following provisions of the 2014 Act come into force on …") is not the instrument's own day. legislation.gov.uk's "in force at made date" annotation points to the rule (it states no date itself), and the feed confirms it.
- **Example:** the Water Act 2014 (Commencement No. 3 …) Order 2015 (SI 2015/773) and No. 9 (SI 2017/462): their articles from 16 March 2015 and 22 March 2017, 209 rows agreeing with the feed. Reach in the own-clause catalogue: 14 of 870 laws, all commencement orders.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `LawStart.resolve/1` (`:instrument_made`) · **Test:** `law_start_test` "an instrument stating no day of its own"; `own_clause_other_law_list_test` · **Origin:** Jason 2026-11-22, Waste, Water and Climate: Commencement reader, Decision 14 (a)
- **Differs:** an instrument whose words are not held (revoked, its text shown as dots) states nothing, so the rule does not apply: SI 2019/107, revoked, had been dated its made date across 62 insertions into SI 2012/3038 (`worded?/1`, `law_start_test` "dotted rows").

### `inserted-differences-known-where-the-feed-dates`
The feed holds every effect from 2002. Where it dates an insertion, the inserting law's commencement as we read it is a check on the feed, not a date the label lacks: the reader's dating of insertions earns its keep only for effects the feed does not hold, before 2002. So a difference between the two, once the faults that cross laws are fixed, is a known limit named by its wording, not chased. It is a feed error only with proof in the law's own words (the feed-error register); a difference alone is no evidence.
- **Example:** the Waste, Water and Climate gate's "inserted, differ, ours dated via the feed" group: 278 rows, of which the SI 2004/641 Schedule table misread (about 150) and the revoked SI 2019/107 (62) were our faults and fixed; the 79 left (an Act's Royal Assent against the feed's order, about 16 rows across five Acts, and single-law wordings) are `known:`.
- **Serves:** `binds-on-date`, `fix-where-owned` · **Code:** `FeedDifferences.inserted_groups/1`; `test/fixtures/commencement_check/feed_differences.json` · **Test:** the commencement check's feed gate · **Origin:** Jason 2026-11-22, Waste, Water and Climate: Commencement reader, Decision 16 ("We cannot claim feed error w/o evidence. Blast radius excludes post 2002 because we have the feed.")

### `law-start-stored-with-the-build`
A law's own start is resolved by `LawStart` in the build, from the same input the old register's collector reads (`LawStart.Input`), and stored on the build's `changes_built` event. The label fold and golden read that, never the old register.
- **Example:** on 2026-11-07 the build's start equalled the old register's for all 285 built laws. The Factories Act 1961's is 1962-04-01, from its clause, not Royal Assent.
- **Serves:** `one-record-per-change`, `binds-on-date` · **Code:** `ChangeVocabulary.Build.start/1`, `Store.write/4`, `Store.start/1`, `LabelSource` (`start/1`) · **Test:** `law_start/input_test`; `store_db_test` "the law's start is stored with its build" · **Origin:** Jason 2026-11-02, `cv-06-switch-over` (then read from `lat_change_log`); moved to the build 2026-11-07, Maritime Safety: Switch-over (Jason: "Fix the bug as held by this step")

### `royal-assent-from-the-acts-own-introduction`
A clause counting from Royal Assent counts from the Act's own date. That is the register's made date, else the stored text's `ukm:EnactmentDate`, else the Act's own introduction: its `DateOfEnactment`, or that document's `ukm:EnactmentDate` when the text is empty. Sources holds the introduction of any Act whose date is held nowhere else (`:royal_assent`). An introduction that states no date leaves the clause unread.
- **Example:** the Planning (Wales) Act 2015 has no date in the register or in its current body. Its introduction gives "{6 July 2015}", so s.58(2) ("at the end of the period of two months beginning with the day on which this Act receives Royal Assent") dates 2015-09-06.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `LawStart.DateOfEnactment`, `LawStart.Input` (`stated_made/1`), `Sources` (`:royal_assent`) · **Test:** `law_start/date_of_enactment_test`; `sources_test` "royal assent: …" · **Origin:** Fire and OH&S: Store and build, Decision 3 (Jason 2026-11-16: "right by design")
- **Differs:** asp 2002/5's introduction states none (a known limit). 2006 c.91 has no introduction upstream.

### `a-part-reaches-its-sections`
A commencement rule naming a Part or Chapter of an amending law we hold no rows for is written out, when its rules are read, as the provisions that Part holds, from the law's own document. A Schedule's Part already was. The build reads stored rules with no row context, so an unexpanded Part reached nothing.
- **Example:** anaw 2015/4 s.58(2)(b) ("Parts 3 to 8, so far as is necessary for enabling the Welsh Ministers to … make regulations") reaches s.47(1), which inserts TCPA 1990 s.78(4BA). That provision is partly in force from 2015-09-06 and fully in force from 2017-05-05 by WSI 2017/546 (golden). The order's date and the stage now share one source, so `stages-go-with-the-date` keeps both.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Commencement.PartScope`, `Commencement.AmendingRead`; check `mix lat.commencement_check --part-items` (`Review.PartItems`) · **Test:** `commencement/part_scope_test` · **Origin:** Fire and OH&S: Store and build, Decision 3
- **Differs:** Part rules written by orders are not yet written out (63 rules in 19 laws, parked: Commencement reader).

### `limited-items-are-partly-in`
A list item whose provisions are limited is partly in, never full. The limit can be a qualifier ("so far as", "for the purposes of", "to the extent") or a relative clause ("any provision of Parts 1 to 7 which— confers a power to make regulations …", "the provisions of Parts 2 to 8 that— …"). The plain items of the same list stay full. Once Parts are written out as their sections, a limited item read as full would date a whole Part.
- **Example:** the Agriculture Act 2020 s.57(1): (a) "sections 17 and 18" and (d) "this Part" are full on Royal Assent. (b) and (c) are qualified, so NERC 2006 s.89A (inserted by s.34, Part 4) dates 2021-01-11, not 2020-11-11.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `LawStart.ListItems` · **Test:** `commencement/own_clause_limited_items_test` · **Origin:** Fire and OH&S: Store and build, Decision 4 (b); the check over every Part item: 178 items, 34 limited, none left dated full

### `an-orders-last-item-limit-binds-that-item`
In an order's list, a limit after the final ", and <item>" binds only that item. Examples of a limit: "in so far as it relates to …", "so far as …", "for the purposes of …". The items before it are full, unless the limit covers the whole list. It does where:
- a comma sets it off;
- it is plural after a single provision;
- the earlier items carry limits of their own, or are a Schedule's repeals;
- a further limit follows;
- it completes the item or names a place.
- **Example:** SI 1991/96 reg.2, "Sections 86(2), … 89(4), 90(1), (2) and (7), 94(1) and (2) and 96(2) and (3) of the Act, and section 162(1) of the Act in so far as it relates to paragraphs 10(3) and 15(3) to (5) of Schedule 15 …, shall come into force on 14th January 1991". EPA ss.89(4) and 96(2), (3) are wholly in force on 1991-01-14; only s.162(1) is partly in force.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Commencement.Order.LastItemLimit` · **Test:** `commencement/order_last_item_limit_test` · **Check:** `mix lat.commencement_check --order-limits` (198 rules with purposes over 3+ refs; 21 of the form, 13 split, 8 left whole and named) · **Origin:** Fire and OH&S: Labels side by side, Decision 1 (c)

---

## 3. Territory

### `territory-from-extent-narrowed`
A row's territory starts as its extent. It is narrowed by its insertion's territory, by a commencement for one territory, and by the law's application clauses in force then.
- **Example:** SI 2013/1471 reg.15(5)(b) takes its inserting law's narrower extent.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Label.Start` (`territory/5`) · **Test:** `label_fold_test` "its insertion's territory (C14)" · **Origin:** `cv-s09-label-fold` (2026-10-30)

### `devolved-law-applies-in-its-territory`
A devolved law's own provisions apply where its type puts it (wsi, anaw, asc → W; ssi, asp → S; the NI types → NI), or else where its own title does ("(Wales)", "(England)", "(England and Northern Ireland)", "(Scotland)"). The evidence is the law's own type or title, never its register extent.
- **Example:** SI 2017/544 extends to E+W and applies in W. Environmental Protection's 7,736 rows that differ on territory alone all come from this rule, against the old path's extent.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Fold.own_territory/3`, `LawTerritory.territory/3`, `LawTerritory.title_place/1` · **Test:** golden SI 2017/544 reg.1(1) · **Origin:** `cv-s09-label-fold`; written down at Environmental Protection: Switch-over (2026-11-12). The title place can come from a cited law's title: SI 2021/1309, 28 rows, to look at

### `law-text-sets-territory`
A provision's own application clause, and its context in the law it amends, outrank the CLML's stated extent.
- **Examples:**
  - HSWA 1974 s.78 amends a GB-only Act, so it is E+W+S.
  - SI 2012/3038 reg.1A applies in NI only from 2021.
- **Serves:** `law-text-wins` · **Code:** `Readers.Application`; `Evidence` (`territory` order) · **Test:** `application_test` · **Origin:** Jason 2026-10-21 ("Agree c6 and c11"), `cv-01-architecture-review`; built 2026-10-22, `cv-03-readers`

### `application-is-not-a-version`
An application clause narrows where a provision applies. It never opens a new version of the text.
- **Example:** SI 2012/3038 reg.1A.
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` (`:applied`) · **Test:** `application_test` "every provision applies in NI from the clause's date; not a new version" · **Origin:** `cv-03-readers` (2026-10-22)

### `application-to-cases-is-not-territory`
A sentence limiting which persons, things or activities a law covers is not territory. It is left for fitness (fractalaw).
- **Example:** "a disapplication of things" in an amending SI is read as no bound.
- **Serves:** `binds-on-date`, `prove-one-family` · **Code:** `AmendingLaw.Extent.Applies` (`ApplicationClause.cases?/1`) · **Test:** `amending_law/extent/applies_test` · **Origin:** Jason 2026-10-27, `cv-s05-extent-reader`; `application-scope-handoff`

### `change-territory-evidence-order`
A change's territory comes from:
1. the law's text;
2. the feed's application;
3. the markup's Extent;
4. the feed's effect extent, when narrower than the provision;
5. the affecting law's territory, but only for a removal whose text is kept and narrower than the provision;
6. a devolved legislature's competence, but only for an insertion by its own Act.

The amending provision's extent clause bounds whatever is chosen: extent is not application.
- **Example:** RTA 1988 s.4(6): the repeal is cut to E+W by SOCPA 2005 s.179, so the provision stays in force in Scotland from 2006.
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`@table` `territory`, `bound/3`) · **Test:** `evidence_test` "the legal text wins over the markup and the feed"; `note_date_test` competence cases · **Origin:** `cv-01-architecture-review` (2026-10-21); `cv-03-readers` (2026-10-22)

### `no-default-territory`
A change that no source places has unknown territory, never "UK". A repeal of a provision whose extent is unknown leaves nothing in force.
- **Example:** SI 1987/605, revoked E+W+S with no extent held, reads repealed, not "in force NI".
- **Serves:** `unknown-over-guess` · **Code:** `Label.Facts.after_repeals/2` · **Test:** `label_fold_test` "an unknown extent leaves no remainder" · **Origin:** reply to Gemini, `cv-00-meta` (2026-10-21); `cv-s09-label-fold` (round 2)

### `unread-extent-gives-no-bound`
A sentence saying where provisions extend that is not read in full is recorded as unread. Its provisions get no bound, never the default.
- **Example:** SOCPA 2005 Sch.7 para 27(4) ("The repeal of section 4(8) extends also to Scotland") gave no bound until a later round read it.
- **Serves:** `unknown-over-guess` · **Code:** `AmendingLaw.Extent.Unread` · **Test:** `amending_law/extent_test` · **Origin:** Jason 2026-10-26, `cv-s05-extent-reader` (round 6)

### `powers-of-an-act-stating-no-extent`
An SI that states no extent extends as far as its enabling provisions. Each provision is placed by its parent Act's own extent clause. Where the parent Act states nothing of the provision, the provision takes the extent legislation.gov.uk states on it (`RestrictExtent`). "Nothing" means either of two cases:
- the parent states no extent at all (no default and no lists);
- the parent gives no default and none of its lists names the provision.

A statement on the provision left unread, or one over the whole Act, withholds it. The rule stays all or nothing: one provision with neither leaves the SI unbound.
- **Example:** the European Communities Act 1972 has no extent clause. Its s.2 is stated E+W+S+N.I., so the 45 Maritime Safety SIs made under s.2(2) are bound to the UK, where before they had no territory. The Government of Wales Act 2006 gives lists only, and none names s.150, so SI 2013/1821 takes s.150's stated extent. The Finance Act 1973's s.59(5) is conditional and unread over the whole Act, so the SIs made under its s.56 stay unbound.
- **Serves:** `law-text-wins`, `unknown-over-guess` · **Code:** `AmendingLaw.Extent.StatedExtent`, `Extent.Lookup.from_powers/3` (`silent_on?/2`), `Extent.Powers` · **Test:** `amending_law/extent/stated_extent_test`, `lookup_test` "a parent Act stating no extent", "a parent with lists and no default naming the provision nowhere" · **Origin:** Jason 2026-11-05, Decision 2, `maritime-safety-extent-reader`; widened by Jason 2026-11-09, Decision 2, `environmental-protection-extent-reader`

### `partly-excepted-provision-in-a-widening-list`
A list item that excepts part of its own provision is read where the list widens the extent: an "also" list, or "Only the following provisions … extend to Northern Ireland". The provision is in the list, and its excepted subdivisions are narrowed back to the default by a "not" list. In a "not" list (narrowing), the provision is read as its other subdivisions, and the excepted ones keep the default; a change cited to the whole provision stays withheld, since part of it extends there and part does not. In a list that sets the extent ("only", "named"), the provision stays withheld (round 11).
- **Example:** EPA 1990 s.164(4), "section 153 except subsection (1)(k) and (m)": s.153 extends to the UK, and s.153(1)(k) and (m) to E+W+S. The 22 SIs made under s.153 are bound to the UK.
- **Serves:** `law-text-wins` · **Code:** `Extent.ListItems` (`holding`), `Extent.Lists.lists/3`, `Lists.only_following/3` · **Test:** `extent/exceptions_test`, `environmental_protection_forms_test` "section 153 except subsection (1)(k) and (m)" · **Origin:** Jason 2026-11-09, Decision 3, `environmental-protection-extent-reader`; the narrowing list added in `fire-and-ohs-extent-reader` (2026-11-15: Energy Act 2004 s.198(4)(d) "Part 3 (with the exception of section 151(5))", `Extent.Subdivisions`, `Lookup.not_over_unread/2`)

### `exception-naming-the-provisions-amended`
A same-extent statement whose exception names the provisions it amends is read: every amendment the law makes takes the extent of the provision it amends, and a change whose own target lies in the provisions excepted takes the law's default. The exception is matched on the change's target (the amended law, and the Part holding the target from that law's rows). Any other naming of another Act's provisions in an exception stays unread (round 12). The law must state a default.
- **Example:** Energy Act 2016 s.85(2), "An amendment (other than an amendment of Part 1A of the Petroleum Act 1998) or repeal made by this Act has the same extent as the provision to which it relates": its 43 changes to Part 1A are bound to the UK (s.85(3), as s.74(1) says), and the other 169 follow their enactment.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Extent.AmendedExcepted`, `Extent.ChangeTarget` (`within`, `change/4`), `ChangeVocabulary.Primary.parts/1` · **Test:** `amending_law/extent/fire_and_ohs_forms_test`, `change_vocabulary/extent_within_part_test` · **Origin:** Jason 2026-11-15, Decision 1, `fire-and-ohs-extent-reader` (the readers' wiring authorised in-step)

### `act-stating-no-clause-takes-whole-act-extent`
legislation.gov.uk often states an Act's extent once, on the whole Act (its root element), and on no provision. An Act stating no extent clause and no lists takes that whole-Act extent:
- as an enabling Act, for a provision that states none of its own;
- as an amending Act, as its changes' bound, but only where none of its provisions states a different extent.

The order is: the law's own default and lists, then an SI's powers, then this stated extent, then a devolved legislature's competence.
- **Example:** the Merchant Shipping (Pollution) Act 2006 states E+W+S+N.I. only on the whole Act. SI 2006/1265, made under its s.1, and the Wreck Removal Convention Act 2011's changes to the Merchant Shipping Act 1995 are bound to the UK, where before they had no territory.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Extent.StatedExtent` (`root/1`, `uniform/1`), `Extent.stated`, `Extent.Lookup.of/2`, `Extent.Powers` · **Test:** `amending_law/extent/stated_extent_test`, `lookup_test` "an Act stating no clause" · **Origin:** Jason 2026-11-05, Decision 3, `maritime-safety-extent-reader`

### `powers-named-act-wins-over-a-wrong-link`
Where an SI's powers clause names an Act in words and its citation link points to another law, the Act named wins, where the register holds that title for one law only. A title the register holds for two laws names neither, and the link stands.
- **Example:** the Drainage (EIA) Regulations (NI) 2017 (NISR 2017/88) name "section 2(2) of the European Communities Act 1972", but legislation.gov.uk links 1972 c.28 (the Employment Medical Advisory Service Act). Its 69 changes to Northern Ireland laws were bound to E+W+S; they now take the ECA's UK. "Freedom of Information (Scotland) Act 2002" is held as asp 2002/13 and a ukpga duplicate, so SSI 2008/339 keeps its link.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `EnactedBy.EnablingProvisions` (`marked/4`, `named_other?/3`, `last_act/3`), `EnablingCache.titles/1` · **Test:** `enabling_provisions_test` "Waste, Water and Climate: Extent reader", `enabling_cache_titles_test` · **Origin:** Jason 2026-11-26, Decision 1, `waste-water-and-climate-extent-reader` (diff over 2,830 held introductions: 3 laws move, all gains)

### `extension-qualified-within-its-place-reads-as-the-place`
An extension whose qualifier only narrows within the place it names is read as that place: its upper bound. The amended provision's own extent narrows where a change lands, and a purpose limit is fractalaw's tagging, never a split by the reader. A qualifier that names the place's own enactments follows them.
- **Examples:** the Water Act 2014 s.93(2), "Sections 61 and 62 and Schedule 8 extend also to Scotland, but only so far as required for the purposes of regulations …", reads also Scotland. The Natural Heritage (Scotland) Act 1991 s.28(5), "so much of … as relates to enactments extending to England and Wales shall extend also to England and Wales", reads also E+W. The Further and Higher Education Act 1992 s.56(4)(e), "Schedules 1 and 2, so far as they affect any enactment which does not extend to Scotland", in a "do not extend to Scotland" list, follows the enactment (same extent).
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Extent.UpperBounds`, `Extent.SameItems` · **Test:** `waste_water_climate_forms_test` "Decision 2" · **Origin:** Jason 2026-11-26, Decision 2, `waste-water-and-climate-extent-reader`

### `ancestor-insertion-territory`
A row whose own insertion names no territory takes the territory of the nearest insertion holding it that does.
- **Example:** SI 1999/2228 reg.3B(10)(b): reg.3B was inserted by SI 2017/592 for England only, so the row is E, not E+W.
- **Serves:** `law-text-wins` · **Code:** `Label.Start` (`insertion_territory/4`); gate check `territory: an ancestor insertion's territory lost` · **Test:** `label_fold_test` "an ancestor's insertion territory narrows a row" · **Origin:** the agent pass, Environmental Protection: Label fold (2026-11-11; 10 rows in 4 laws)

### `insertion-takes-inserting-territory`
Inserted text takes the inserting law's narrower territory. Laws inserting the same row on the same day for different territories insert it in their union.
- **Example:** HSWA 1974 s.23(4)(a): SI 2005/1541 inserts it for E+W and SSI 2006/475 for S, so it is E+W+S.
- **Serves:** `binds-on-date` · **Code:** `Label.Start` (`insertion_territory/4`) · **Test:** `label_fold_test` "inserted the same day by laws for different territories" · **Origin:** Gemini golden review taken 2026-10-30 (C14); `cv-s09-label-fold` (round 9)

### `one-territory-repeal-narrows`
A whole repeal for some territories takes them out. The provision stays in force where it remains (also when it is repealed but saved in one territory).
- **Example:** SI 2010/404 reg.14 (golden).
- **Serves:** `binds-on-date` · **Code:** `Label.Facts.after_repeals/2`; `Label.Day.apply/4` · **Test:** golden · **Origin:** golden conventions C1, C12 (`cv-01-architecture-review`, 2026-10-21)

### `windsor-changes-reach-gb-only`
For an EU instrument the Windsor Framework keeps in NI, a UK change on or after 2020-12-31 reaches GB only. NI keeps the EU text.
- **Examples:**
  - CLP Art 2(17) is E+W+S from 2020-12-31.
  - REACH Art 140 is omitted for GB and stays in force in NI.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Windsor.confine/2`; `Label.Day` (`:windsor`); `LabelRules` (`:windsor_ni`) · **Test:** `windsor_test`; `label_rules_test` "a UK change to a Windsor law" · **Origin:** Jason 2026-10-30 ("Hold a small Windsor list"), `cv-s09-label-fold`
- **Checked:** both entries (REACH, CLP) are checked by Jason (2026-11-11, Environmental Protection: Label fold, Decision 6), and `Windsor.listed?/1` requires the flag. This closes open decision 11.

---

### `extent-feed-first-where-it-speaks`
The feed-coverage rule (`feed-differences-are-patterns-by-feed-coverage`) applies to extent too. Where legislation.gov.uk's feed gives a change's effect extent, the feed's extent is used, unless the amending law's own words prove it wrong (a feed error, with its proof). Where the feed gives none, the Extent reader's reading of the amending law is the only source. So a misread the changes without a feed extent hold is the Reader's to fix, and one found only where the feed speaks is a known limit. The build does this (Waste, Water and Climate: Evidence, Decision 2, Jason 2026-11-29): the feed's effect extent bounds the change first, the amending law's extent where the feed gives none; where both speak, the amending law's extent is a ceiling on the feed's (their overlap, Decision 6); application (the law's territory clause) stays the law's. A proven feed error on the extent (`legislation_gov_uk_errors.json`) keeps the law's bound (§7 `legislation-gov-uk-over-the-law-where-they-differ`).
- **Example:** of the 35,322 stored text changes where both give an extent, 89% agree. Of the 3,881 that differ, the law is wider on 3,114 (feed NI against law UK: 934), narrower on 706 and disjoint on 61. The feed alone speaks on 16,215 changes, the law alone on 6,463, and neither on 18,007 (2026-11-25).
- **The check uses it** (Extent reader step procedures, 2026-11-25): in the family gate, a no-bound cause's changes the feed gives an effect extent are `known: feed-speaks` unless reviewed, so only the changes this reader alone bounds are reviewed; the feed yardstick is recorded per family for the measures.
- **Serves:** `binds-on-date`, `fix-where-owned` · **Code:** the check: `Extent.Withheld.items/3`, `Measures.ExtentYardstick`; the build: `Evidence` (`@bound`, `bound/3`) · **Test:** `withheld_test` "split by feed coverage", `extent_yardstick_test`; the build: `evidence_test` "the feed's effect extent bounds the change first" · **Origin:** Jason 2026-11-25, Extent reader readiness review, Decision 2 (b) ("Feed first where it speaks")

### `amending-legislation-gov-uk-first-where-it-speaks`
The feed-coverage rule (`feed-differences-are-patterns-by-feed-coverage`) applies to a change's operation and level too. Where legislation.gov.uk (the feed, else the change markup) gives a change's operation or level, its value is used, unless the amending law's own words prove it wrong (a legislation.gov.uk error, with its proof). Where it gives none, the Amending-law reader's reading is the only source. So a misread the changes only this reader states hold (the gate's L stratum, and what legislation.gov.uk leaves out) is the Reader's to fix; one found only where legislation.gov.uk speaks (D) is a known limit, and D stays the yardstick. The build does this (Waste, Water and Climate: Evidence, Decision 1, Jason 2026-11-29), with two narrowings: the feed's value overrides, never the markup's alone (its one Substitution wraps a substitution's new numbers, so it reads "inserted" where the law and the feed agree on "substituted"), and the feed's operation and level speak only for the provision the feed places the effect on (§7 `legislation-gov-uk-over-the-law-where-they-differ`).
- **Example:** of 76,119 stored text changes, legislation.gov.uk gives the operation on 70,660 (93%) and the law's text on 36,091; where both speak they agree on 28,293 and differ on 2,339; the law's text alone speaks on 5,459. The round: 10,755 agree, 846 differ, 1,711 the law's text only, 13,236 legislation.gov.uk only (2026-11-26, `backend/data/reports/amending-reader/readiness/feed-vs-law.sql`, corrected the same day: its first count took commencements for text changes, 104,935 and 95%).
- **Serves:** `binds-on-date`, `fix-where-owned` · **Code:** the check: `Amendment.Disagreement.status/4` (a D group with no reviewed status is `known: legislation-gov-uk-speaks`), the yardstick `Measures.AmendingYardstick` (Amending-law reader: step procedures, 2026-11-26); the build: `Evidence` (`@overrides`, `override/5`) · **Test:** `disagreement_test.exs` (by coverage), `amending_yardstick_test.exs`; the build: `evidence_test` "legislation.gov.uk first where it differs" · **Origin:** Jason 2026-11-26, Amending-law reader readiness review, Decision 2 ("legislation.gov.uk first")

## 4. Changed by and commenced by

### `changed-by-all-lists-the-makers`
`changed_by_all` lists every law that made the current text: several laws when parallel changes take effect together, and never the law itself.
- **Example:** SI 2000/1043 reg.11(3) from 2005-07-16 is changed by both SI 2005/894 and WSI 2005/1806.
- **Serves:** `binds-on-date` · **Code:** `Label.Facts.makers/2`, `by/2`; `Label.Day.apply/4` · **Test:** golden; `label_periods_test` "changed_by keeps one law …" · **Origin:** D1 (2026-10-13); golden convention C5 (2026-10-21); column added by Jason 2026-10-31 ("add, don't replace")

### `earlier-amendment-credited`
A law that amended the amending law before it took effect is credited too, where its change reaches the row.
- **Example:** REACH Art 127E is changed by SI 2019/758 and by SI 2019/858.
- **Serves:** `binds-on-date` · **Code:** `Label.Facts.earlier_amendment?/1`; `Label.Day`; `EffectVerb.made_by/1` · **Test:** `label_fold_test` "an earlier amendment to the amending law made the text too"; `effect_verb_made_by_test` · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (batch 2)

### `commenced-by-apart`
`commenced_by` holds the law that brought the text into force when it is not one of the text's makers. It is empty when the law commenced itself.
- **Example:** HSWA 1974 s.78 is commenced by SI 1974/1439.
- **Serves:** `binds-on-date` · **Code:** `Label.Facts.commencers/3` · **Test:** `label_fold_test` "commenced_by: a commencing order, apart from the laws that made the text" · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (batch 1). This superseded the 2026-10-21 ruling that put the commencing law in `changed_by`.

### `changed-by-one-law-for-compliance`
The table's single `changed_by` is the law that made the text, else the last law in `commenced_by`. Among several makers it is the principal maker, never an amender of the amending law before that law took effect (an earlier-amendment credit), unless only credits made the text. Of those it is the latest made, by year and then number, whatever the series.
- **Example:** REACH Art 127E(10) on 2020-12-31 writes SI 2019/758, the exit SI, not SI 2020/1577, which amended it before exit day. SI 1999/3242 reg.10(1)(c) on 2006-10-01 writes SSI 2006/457 over SI 2005/1541.
- **Serves:** `binds-on-date` · **Code:** `LabelPeriods.periods/4` (`one_law/2`) · **Test:** `label_periods_test` "changed_by: the law that made the text, never an amender of the amender"; "… the latest made by year then number"; "… the law that commenced it" · **Origin:** Jason 2026-10-31 ("add, don't replace"), `cv-05-consumers`; Jason 2026-11-06, Maritime Safety: Labels side by side, Decision 1 (A; Gemini concurred). This closes open decision 1.

### `repeal-credits-the-repealer`
On a repealed or repealed_saved period, `changed_by` holds the repealing laws.
- **Example:** NISR 1997/248 Pt IV is credited to the laws that revoked regulations 13–17.
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4`; `Label.Undated.repealed_at_start/3`; `Label.Containers.close/2` · **Test:** `label_containers_test` "credited to their laws" · **Origin:** `cv-s09-label-fold` (2026-10-30; no separate ruling)

### `by-from-the-law-first`
The law that made a change comes from the law's text, then the feed, then the note's structured citation link.
- **Example:** 1,295 stored changes take `by` from the note's `Citation` link alone.
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`@table` `by`) · **Test:** `evidence_test` · **Origin:** `cv-01-architecture-review` (2026-10-21); the note exception is Jason 2026-10-28, `cv-s07-merge` (see open decision 3)

### `commenced-by-from-the-law-first`
The commencing law comes from the commencement reader (the law's clause, an order read). Failing that, it comes from the order the feed's stage names, which is derived.
- **Example:** HSWA 1974 s.51A(2)(b) is commenced by SI 2006/378, from the feed.
- **Serves:** `law-text-wins`, `coverage-from-lgu` · **Code:** `Evidence` (`commenced_by`); `Readers.Feed` · **Test:** `evidence_test` · **Origin:** `cv-s09-label-fold` (round 2, 2026-10-30)

### `made-record-is-the-makers`
The feed's record of an earlier maker ("words inserted by S.I. 2019/696, Sch. 12 para. 6(b)(ii) (as substituted)") is the maker's: its `by` the maker, its amending provision as the Type writes it, without the later law's territory, competence or extent clause. No made record is made where the feed holds the maker's own effect for that instruction.
- **Example:** SI 2008/1597 reg. 7(2)(f), the effect by SI 2020/1460: the made record names SI 2019/696 Sch. 12 para. 6(b)(ii), so SI 2019/696's own text joins it.
- **Serves:** `one-record-per-change` · **Code:** `Readers.FeedMaker`, `EffectVerb.made_at/1` · **Test:** `feed_made_record_test` · **Origin:** Fire and OH&S: Feed reader (Fix 5), 2026-11-13; 532 made records in 65 laws

### `as-amended-by-chain-credits-feed-law`
A two-link "as amended by" chain credits the law the feed names as affecting. The chain itself stays a pointer.
- **Example:** REACH as changed by SI 2019/1144, itself amended by SI 2020/1577.
- **Serves:** `coverage-from-lgu` · **Code:** no rule of its own: follows `by-from-the-law-first`; `Readers.Markup` cites no "(as amended by …)" aside · **Test:** none found · **Origin:** Jason 2026-10-29, `cv-s08-evidence`

### `unapplied-prospective-makes-nothing`
An undated change that the feed holds as prospective and unapplied is not in the text, so it is not credited.
- **Example:** PRA 2002's insertion of HSWA 1974 s.51A(2A)–(2B), never in force.
- **Serves:** `binds-on-date` · **Code:** `Label.Undated` (`pending?/1`) · **Test:** `label_fold_test` "a prospective change never applied" · **Origin:** `cv-06-switch-over` (batch 4, 2026-11-01)

### `expiry-is-the-laws-own`
A law's own sunset is a removal by the law itself, so it has no `changed_by`.
- **Example:** Coronavirus Act 2020 s.78.
- **Serves:** `law-text-wins` · **Code:** `Readers.Expiry` · **Test:** `expiry_test` · **Origin:** Jason 2026-10-22, `cv-04-merge-evaluator`

---

## 5. Existence and versions

### `exists-from-its-insertion`
A row is labelled from its law's start, or from the latest whole insertion of it or of anything holding it, whichever is later. It is never labelled from its law's start if it came later.
- **Examples:**
  - SI 2009/1348 reg.19B is labelled from 2011, not 2009.
  - HSWA 1974 s.51A(2E)(b) is labelled from 2005, inside an s.51A of 1998.
- **Serves:** `binds-on-date` · **Code:** `Label.Start.start/2` · **Test:** `label_fold_test` "inserted later: from its insertion"; "the latest insertion starts it" · **Origin:** `cv-s09-label-fold` (rounds 1 and 3, 2026-10-30)

### `never-before-its-maker`
No period credits a law, or begins its text, before that law existed. An undated whole insertion by a later law begins the row at that law's first dated record on the row or anything holding it, else at its making, with in_force_from unknown. An undated whole repeal by a later law, its text gone, reads repealed from the same day. An undated substitution or other maker by a law made after a period's start is not credited to it.
- **Examples:**
  - EPA 1990 Part IIA, inserted by EA 1995 s.57 with no source dating it, begins in 1995, not 1990 (674 rows).
  - EPA ss.30–50 and s.143, repealed by EA 1995 Sch.24, undated, read repealed from 1995, not 1990.
  - EPA s.126, substituted by 1999 c.28 with no date: its 1991 text keeps its own maker.
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Label.Start.inserter_born/5`, `made_after?/3`; `Label.Undated.date_late_repeals/2`; `LabelSource` (`made_of`) · **Test:** `label_fold_test` "Environmental Protection: Label fold (2026-11-11)" · **Origin:** Jason 2026-11-11, Environmental Protection: Label fold, Decisions 1 and 7 (the parked undated-change-before-its-law)

### `version-begins-with-its-sibling`
A territorial version with no insertion of its own begins no earlier than its sibling's dated insertion of the number, or of one holding it. Its in-force date is unknown.
- **Example:** EPA s.106(4A)[E+W] and (4B)(a)[E+W], inserted in the S text by SSI 2002/541 on 2002-12-05, are not labelled from 1990.
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Label.Start.sibling_born/5`; `LabelRules` (`before_insertion` skips another version's later insertion) · **Test:** `label_fold_test` "a version with no insertion of its own"; `label_rules_test` "a later insertion for another version" · **Origin:** Jason 2026-11-11, Environmental Protection: Label fold, Decision 4

### `heading-insertion-never-restarts`
A Part's or Chapter's insertion later than the row's own dated record (its commencement or insertion) never moves the row's start: the heading came round text already there.
- **Example:** EA 1995 ss.11–16A, there since 1996 or 2002, under the Chapter 1A heading WSI 2013/755 inserted.
- **Serves:** `binds-on-date` · **Code:** `Label.Start.start/2` (`container_after_own?/2`) · **Test:** `label_fold_test` "a container's later insertion never moves" · **Origin:** Jason 2026-11-11, Environmental Protection: Label fold, Decision 5

### `legacy-addition-never-moves-start`
An insertion claimed only by old-style markup (`d…p…` ids) does not move the start, unless the amending law's text or the feed also says "inserted". Such rows are listed apart as `legacy_unconfirmed`.
- **Examples:**
  - OSRPA 1963 ss.4–16 keep their start.
  - Factories Act 1961 s.10A moves, because EMASA 1972 s.3 says "as if … inserted".
- **Serves:** `law-text-wins`, `unknown-over-guess` · **Code:** `Label.Start.legacy_only?/1`; `LabelRules` (`:legacy_unconfirmed`) · **Test:** `label_fold_test` "a legacy markup Addition alone never moves it"; `label_rules_test` "listed apart" · **Origin:** Jason 2026-10-29, `cv-s08-evidence`; `cv-06-switch-over` (batch 2, 2026-11-01)
- **Differs:** `Label.Undated.makers/2` still counts such an insertion as the text's maker, which blanks the date (Factories Act 1961, 50 periods). See open decision 6.

### `evidence-it-existed`
A sub-provision under a whole substitution begins at that substitution, unless a source shows it was there before. The same holds for a number that the substitution's quote makes. Evidence that it was there:
- the text held predates the substitution (the made text predates everything);
- a dated change to it or under it;
- an order naming it;
- a repeal of it on the same day.

Numbers a quote drops are no evidence.
- **Examples:**
  - CLP Art 37(9) begins with SI 2026/484.
  - HSWA 1974 s.11(1) keeps its 1974 history.
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Label.Existence` (`born/5`, `begin/5`, `existed?/4`) · **Test:** `label_fold_test` "evidence it existed (Jason 2026-10-31)" · **Origin:** Jason 2026-10-30 ("quote alone is evidence"), reconciled 2026-10-31 ("Evidence it existed"), `cv-06-switch-over` (see open decision 8)

### `quote-new-numbers-are-inserted`
In a substitution, the numbers the instruction names stay substituted. Every other number its quote makes is inserted, children included.
- **Example:** "for subsection (2) substitute (2), (2A), (2B)": HSWA 1974 s.47(2A) and (2B) are inserted by ERRA 2013.
- **Serves:** `law-text-wins` · **Code:** `Amendment.Reader.NewNumbers` · **Test:** `amendment/reader_test` · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (rounds 5–6)

### `feed-substituted-for-new-numbers-inserted`
Where a feed effect's Type names what was substituted for ("substituted for Art. 15(1)"), a target it names stays substituted, and a target beside it under a number it does not name is inserted.
- **New numbers in place of words or of others** ("reg. 3(k)(l)" "substituted for full stop"; "s. 39A-39E" "substituted for s. 39 40") are inserted.
- **A number the Type names that is no target** gets its removal: SSI 2014/364 "(i)-(iii)" for "(i)-(iv)" removes (iv).
- **A letter range ranks as legislation numbers:** a…z, aa…zz, aaa.
- **Example:** REACH Art 15(1A) by SI 2019/556 reg. 25 ("for paragraph 1 substitute— 1 … 1A …") is inserted, not substituted. EPA 1990 s.153(1) "(a)-(aaa)" by SI 2015/479 art. 2 reads substituted.
- **Serves:** `one-record-per-change` · **Code:** `Readers.FeedSubstitutedFor`, `Readers.FeedSubstitutedRemoved`, `Readers.Feed.placed/5` · **Test:** `feed_substituted_for_test`, `feed_substituted_for_forms_test`, `feed_substituted_removed_test` · **Origin:** Fire and OH&S: Feed reader (Fix 8), 2026-11-13, 1,269 effects in 288 laws; widened at Waste, Water and Climate: Feed reader (class E), 2026-11-19, 720 records in 216 laws

### `text-change-carries-its-stages`
A text change brought in by stages is one change from its first stage, and carries every stage as read in `feed.stages`: its date, commencing order, territory (`in_force_for`, `in_force_except`), qualification and whether it is partial. A text change commenced on one day by several orders lists each order. The Label fold reads the stages.
- **Example:** the Fire Safety Order 2005's words changes by the Building Safety Act 2022, commenced for E. by SI 2023/362 and for W. by WSI 2023/914, both 2023-10-01.
- **Serves:** `binds-on-date`, `unknown-over-guess`, `one-record-per-change`, `fix-where-owned` · **Code:** `Readers.Feed.text_staged/2`, `stage_read/1` · **Test:** `feed_text_stages_test` · **Origin:** Jason 2026-11-13, Fire and OH&S: Feed reader, Decisions 2 (b) and 3 (a); 6,413 effects carry stages

### `stages-fold-as-commencements`
A change with chosen stages (`stages-go-with-the-date`) folds each stage as a commencement. What that means depends on the change:
- **A whole insertion** begins at its first stage, partly in force where that stage is partial. Each later stage commences it further, with its own date, order, territory and whether it is partial. C13 applies per territory.
- **A text change** (words, a substitution) is one version from its first stage. A later stage on the same day credits its order too. A later day's stage opens nothing, so a staged words change's later stages are not shown (a known limit).
- **A whole removal:** see `staged-removal-in-part-then-repealed`.
- **Example:** 2013 c.32 inserts HSWA s.13(6A). It is partly in force from 2014-03-10 and fully from 2014-04-01, both by SI 2014/251; it had been labelled only from 2014-04-01.
- **Serves:** `binds-on-date` · **Code:** `Label.Stages.unfold/1` (at the top of `Label.fold/3`); `LabelRules` (`before_insertion` reads an insertion at its first stage) · **Test:** `label_stages_test` · **Origin:** Jason 2026-11-15, Fire and OH&S: Label fold, Decision 2 (a); 442 changes in four families (EPA Part IIA 673 rows to in force once every territory is commenced)

### `quote-dropped-numbers-are-repealed`
A whole substitution whose quote no longer makes an old number ends that provision.
- **Example:** SI 2026/867 on reg.12A.
- **Serves:** `law-text-wins` · **Code:** `Readers.AmendingLaw.Dropped` · **Test:** `amending_law_dropped_test` · **Origin:** `cv-s09-label-fold` (round 7, 2026-10-30)
- **Merge keeps it on its row:** the ending of a dropped row joins only an event on its own row, never the substitution's effect on a provision above it. That effect is the substitution's, and the law's own record of the substitution joins it.
  - **Example:** asp 2019/15 s.18 on asp 2009/12 s.33. The ending of s.33(2A)(c) had taken the feed's substitution of s.33, so "For section 33 … substitute" stood apart as the law's text alone: 61 events in 31 laws.
  - **Code:** `Merge` (`lines/2`) · **Test:** `merge_test` "a row a whole substitution no longer makes" · **Origin:** Jason 2026-11-29, Waste, Water and Climate: Merge, Decision 3 (a)

### `reinsertion-of-an-existing-row-is-substitution`
A quote that "inserts" a row which a source shows was already there substitutes its text instead.
- **Example:** NISR 1999/305 reg.11(2)(a), in the 1999 made text, is re-quoted in 2003.
- **Serves:** `law-text-wins` · **Code:** `Label.Existence.reread/4` · **Test:** `label_fold_test` "a quote's insertion of a row in the made text held" · **Origin:** `cv-06-switch-over` (2026-10-31)

### `no-commencement-before-existence`
A commencement dated before the provision existed never reaches it.
- **Example:** CROW 2000 s.1A(a) is not reached by the law's own start record.
- **Serves:** `binds-on-date` · **Code:** `Label.fold/3` · **Test:** golden (CROW rows) · **Origin:** `cv-s09-label-fold` (round 2, 2026-10-30)

### `child-change-never-reaches-parent`
A change to a child never opens a period on its parent. A whole-provision change reaches the rows under it only when a source states that it is whole.
- **Example:** a markup Addition on CROW 2000 s.1, wrapping s.1(6A)–(6C) with no stated level, no longer reaches all of s.1.
- **Serves:** `binds-on-date` · **Code:** `Label.reaches?/2` · **Test:** `label_fold_test` "a change whose level no source states never reaches what lies under it" · **Origin:** golden convention C9 (2026-10-21); `cv-s09-label-fold` (round 2)

### `part-change-reaches-its-rows`
A whole change on a Part, Chapter or Title reaches the rows inside it. A Part row keeps its own heading changes.
- **Examples:**
  - REACH Art 139B, in Title XVA inserted by SI 2019/758.
  - CLP Title V keeps its heading change.
- **Serves:** `binds-on-date` · **Code:** `Label.fold/3` (`within/2`), `Label.containers/2` · **Test:** `label_fold_test` "a whole insertion of the Part holding it reaches it"; "a Part row keeps its own heading changes" · **Origin:** `cv-s09-label-fold` (round 5); `cv-06-switch-over` (round 1)

### `bracketed-part-is-a-locator`
A Part, Chapter or Title that a feed effect names in brackets beside a provision or range ("s. 130A-130E (Pt. 6) (Ch. 1A)") says where the provision sits; it is not a target. The change goes on the provisions alone. A container named outside brackets ("Pt. 4 heading", "s. 13 Pt. 4") stays a target.
- **Example:** MSA 1995: the 1997 Act's insertion of ss.130A–130E reached the whole of Part VI (773 rows, 529 losing their periods from 1996); it now reaches ss.130A–130E.
- **Serves:** `binds-on-date`, `coverage-from-lgu` · **Code:** `Readers.Feed.located/3` · **Test:** `feed_targets_test` "a Part or Chapter in brackets beside a provision locates it, never a target" · **Origin:** Jason 2026-11-06, Maritime Safety: Switch-over, Decision 2 (B; Gemini concurred). The store holds 310 such effects in 50 laws, 18 of which move a label.

### `earlier-amendment-in-either-form`
An amendment to an earlier amending law changes that law's provision, not this law's text: no operation, marked `earlier_amendment`. This holds whether the feed writes "… in earlier amending provision S.I. N/N" or names the law straight after "earlier amending" ("… in earlier amending S.S.I. 2019/103, reg. 10").
- **Example:** SSI 2009/440 reg.15(3)(b): "words substituted in earlier amending S.S.I. 2019/103, reg. 10" by SI 2020/1091 was read as a substitution in reg.15(3)(b)'s own words.
- **Serves:** `one-record-per-change` · **Code:** `EffectVerb.earlier_amendment?/1`, `EffectVerb.kind/1` (not `EffectKind`, which counts toward the parser's version) · **Test:** `effect_verb_earlier_test` · **Origin:** Jason 2026-11-09, Environmental Protection: Feed reader, Decision 2. The short form is 8 effects in the store: 7 in two Environmental Protection laws, none in OH&S or Maritime Safety.

### `each-stage-its-own-order`
Each stage of a change brought in by stages names the order that commenced it on that stage's date (`commenced_by`), never the first stage's. Where two orders commence one stage on the same date (one for E., one for W.), each is its own stage with its own order and territory, keyed `id@date~2` after the first.
- **Example:** Environment Act 1995 Sch. 8 para. 8(5): repealed for E. on 2003-11-18 by SI 2003/2938, for W. on 2003-11-27 by WSI 2003/3034. Both stages had been credited to SI 2003/2938.
- **Serves:** `binds-on-date` · **Code:** `Readers.Feed` (`staged_removal/2`, `stage_claims/3`; commencements by `stage_facts/3`) · **Test:** `feed_facts_test` "a removal in stages: each stage credited to its own commencing order" · **Origin:** Jason 2026-11-09, Environmental Protection: Feed reader, Decision 4 (Gemini concurred). The fix reaches 50 effects in 4 Environmental Protection laws, 3 in one OH&S law and 1 in one Maritime Safety law. Same-date stages: Fire and OH&S: Feed reader (Fix 1; `feed_same_date_stages_test`), 121 effects in 29 laws, the Regulatory Reform (Fire Safety) Order 2005 among them.

### `container-repealed-with-last-child`
A Part, Chapter or Title is repealed (or repealed_saved) on the day its last child is, credited to the repealing laws. This is the one exception to `child-change-never-reaches-parent`.
- **Example:** NISR 1997/248 Pt IV.
- **Serves:** `binds-on-date` · **Code:** `Label.Containers.close/2` · **Test:** `label_containers_test` · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (round 6)

### `versions-share-history`
A provision with territorial versions (s.23[E+W], s.23[S]) shares its history up to the split. Before the split, a change counts if it overlaps the territory the row then had, or if the version's own text carries it. After the split, only the version's own territory counts.
- **Examples:**
  - SI 2008/1597 reg.21(2)(a)[NI] keeps SI 2015/1682.
  - HSWA 1974 s.23(4)[NI] goes back to its 1975 text.
- **Serves:** `binds-on-date` · **Code:** `Label.fold/3` (`for_version?/3`, `own_text_at_split/5`); `Label.Version` · **Test:** `label_fold_test` batches 7–9 · **Origin:** golden convention C3 (2026-10-21); Jason 2026-10-30 ("union before the split"), `cv-s09-label-fold` (rounds 7–8)

### `versions-split-when-texts-part`
The versions split on the first day a change under the provision appears in some versions' text and not the others. This can be earlier than legislation.gov.uk's version start.
- **Example:** HSWA 1974 s.16 splits in 2006, not 2015.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Label.Version.diverged/3` · **Test:** `label_fold_test` "versions part when their texts do" · **Origin:** Jason 2026-11-01 ("when the section parts"), `cv-06-switch-over`

### `split-day-repeal-reaches-the-version`
On its split day, a version takes its own territory before that day's changes. A repeal on that day therefore reaches it.
- **Example:** HSWA 1974 s.14(7)[NI] is repealed (saved) by SI 2016/1142.
- **Serves:** `binds-on-date` · **Code:** `Label.Version.enter/4` · **Test:** `label_fold_test` "a version split the day its territory is repealed" · **Origin:** `cv-s09-label-fold` (round 9)

---

### `later-insertion-is-the-innermost-change`
legislation.gov.uk nests a later insertion inside the earlier changes around it. In a provision's number, the innermost Addition is the change that inserted the provision. A change wrapped round it is not a change to that provision or to anything under it, provided two things hold:
- its note cites a law of an earlier year than the inner change's (an unknown year is never earlier);
- it has no words of its own in the provision.

A legacy inner change counts as well, because a legacy Addition round a number is read as an insertion. The change is placed on all its occurrences first, so a provision it covers whole stays covered.
- **Examples:**
  - HSWA 1974 s.11(4AA) was inserted by 2015 c.20 inside 2013 c.32's Addition of s.11(4A), and inside SI 2008/960's substitution of ss.11–13. Only 2015 c.20 is placed on s.11(4AA).
  - TCPA 1990 s.78(4BA) is placed for the 2015 Welsh Act's legacy `M_F_…` insertion, not for 2008 c.29's (golden).
  - **Not wrappers:** the Local Employment Act 1960 s.32(1)(h)(iii), where a 1982 repeal is marked round a 1973 change (the outer change is later); and the Marriage Act 1949 s.5(2), where the 1986 Act's Addition has words of its own beside a 2015 substitution marked round the number.
- **Serves:** `binds-on-date`, `one-record-per-change` · **Code:** `Readers.Markup.NestedAdditions`; `Readers.Markup` (`wrapped?/3`, `note_year/2`) · **Test:** `markup_nested_additions_test` · **Origin:** Fire and OH&S: Markup reader (the parked `markup-nested-addition-later-row`, moved from the Feed reader); Jason 2026-11-14, Decision 2 (a): a legacy inner counts

### `feed-range-is-its-ends-sequence`
A feed range made by its effect ("reg. 19A-19F inserted", or substituted whole) covers the provisions of its ends' own sequence. A provision named by more letters than either end (19AA) is left out when the feed records another law inserting it. A range the effect did not make reaches every provision between its ends.
- **Example:** SI 2009/1348 "reg. 19A-19F" by SI 2011/1885 no longer reaches reg.19AA, 19AB or 19BA–19CB. OLA 1984 "s. 1(6A)-(6C)" no longer reaches s.1(6AA). TCPA 1990 "s. 174(2A)-(2B)" keeps (2AA)–(2AC), which its own law made. Store: 55 effects in 35 laws, 121 targets dropped, none added.
- **Serves:** `one-record-per-change` · **Code:** `Readers.FeedRange`; `Readers.Feed` (`spanned/3`, `later/2`) · **Test:** `feed_range_sequence_test` · **Origin:** Fire and OH&S: Feed reader (patch held), landed with `later-insertion-is-the-innermost-change` in Fire and OH&S: Markup reader, as the two halves pass golden only together

## 6. Undated changes

### `fold-uses-dated-changes`
The day-by-day fold uses only dated changes. An undated words change on a row with a dated start is left out and does not show on the label.
- **Example:** 2,048 OH&S rows were reached by a change no source dates (CV-S09 strata, 2026-10-29).
- **Serves:** `unknown-over-guess` · **Code:** `Label.fold/3` (filters `resolved.date != nil`) · **Test:** golden · **Origin:** `cv-s09-label-fold` (2026-10-29)
- **Differs:** Jason 2026-10-30 ("We do need a date, cannot have 1995 text as never in force") asks for the date to be found. Rows still undated are neither shown as gaps nor listed. See open decision 4.

### `note-points-to-a-date`
An undated change takes its date from the amending law's own commencement, at the amending provision that the feed record (else the note) names. The deepest named provisions decide. If they disagree, there is no date. The date is tiered derived.
- **Example:** SI 1995/2923 on Factories Act 1961 s.138.
- **Serves:** `law-text-wins`, `unknown-over-guess` · **Code:** `Readers.NoteDate`; `Label.Facts` (`pointed/3`) · **Test:** `note_date_test` · **Origin:** Jason 2026-10-22 ("Use Notes as pointers when we have a gap"), `cv-07-primary-coverage`

### `amender-first-start`
This is the last gap-filler. A change still undated takes the earliest day its amending law's own commencement rules date. It is never used for a change marked prospective.
- **Example:** the Building Act 1984 Sch.7 repeals of HSWA 1974 ss.61–71 are dated from 1984-12-01.
- **Serves:** `unknown-over-guess` (a lower bound), `binds-on-date` · **Code:** `Readers.AmenderStart` · **Test:** `amender_start_test` · **Origin:** Jason 2026-11-01 ("amending law's first start"), `cv-06-switch-over`
- **Differs:** the module says "a derived date", but its `via` claim is the string `"amender_first_start"`. `Facts.pointed/3` treats only `:note` and `:feed` as derived, so the label tiers this date primary. See open decision 12.

### `undated-insertion-made-the-text`
A whole insertion by another law that no source dates, on the row or its nearest ancestor, made the row's text, and that law is credited. The row's own law's commencements never reach it. This applies only when the law's text or the feed states the insertion.
- **Examples:**
  - HSWA 1974 s.34(6), inserted by the Gas Act 1986.
  - HSWA 1974 s.25A(1), inserted by CPA 1987.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Label.Undated.insertion/3`, `makers/2`; `Label.fold/3` · **Test:** `label_fold_test` "an undated insertion by another law" · **Origin:** `cv-s09-label-fold` (rounds 2–4, 2026-10-30)

### `undated-substitution-leaves-date-unknown`
Text made by another law's whole substitution that no source dates leaves `in_force_from` empty from then. It never takes the date of the text it replaced.
- **Example:** HSWA 1974 s.22(4) by CPA 1987, before CPA's orders were fetched.
- **Serves:** `unknown-over-guess` · **Code:** `Label.Day` (`undated_maker?/2`) · **Test:** `label_fold_test` "text another law substituted, undated" · **Origin:** Jason 2026-10-30 ("until it is held, in_force_from is nil"), `cv-s09-label-fold` (batch 7)

### `undated-start-takes-undated-changes`
On a start no source dates, the row's undated words changes are credited, and so is the nearest undated substitution of an ancestor. On a dated start they are not.
- **Examples:**
  - REACH Art 118(2)(c).
  - REACH Art 40(1)(a).
  - CLP Art 54.
- **Serves:** `binds-on-date` · **Code:** `Label.Undated.words/2`, `ancestor_substitutions/3` · **Test:** `label_fold_test` "an undated words change on an undated start made its text" · **Origin:** Jason 2026-10-30, `cv-s09-label-fold` (batch 3)

### `undated-repeal-with-text-gone`
An undated whole repeal of the row or an ancestor, where the text no longer shows, makes the row repealed from its start, unless the feed holds that repeal prospective and unapplied: then it makes nothing (`unapplied-prospective-makes-nothing`).
- **Example:** CLP Art 25(5), deleted by Regulation (EU) 286/2011.
- **Not:** Ports Act 1991 s.29, a heading row with no text of its own, whose repeal by the Local Government Act 2003 Sch.8 is prospective and unapplied (it read repealed from 1991).
- **Serves:** `binds-on-date` · **Code:** `Label.Undated.repeals/3`, `repealed_at_start/3` · **Test:** `label_fold_test` "an undated whole repeal with its text gone", "an undated whole repeal never applied" · **Origin:** `cv-s09-label-fold` (round 3); `parked-owner-bugs` 2026-11-08

### `named-date-gap`
Some rows have a change no source dates, and the amending law's commencement is not held. These are named date gaps: listed in a file, listed apart by the rules check, and kept on their old label.
- **Example:** HSWA 1974 s.34(6) (Gas Act 1986).
- **Serves:** `unknown-over-guess`, `fix-where-owned` · **Code:** `KnownLimits`; `LabelSwitch.merge_kept/3`; list `backend/data/reports/change-vocabulary/cv-06-date-gaps.md` (7 rows) · **Test:** `label_switch_test` "a known limit keeps its old periods" · **Origin:** Jason 2026-11-01 ("Named gap"); 2026-11-02 (keep the old label), `cv-06-switch-over` (see open decision 5)

---

## 7. Source authority and evidence order

### `primary-first-derived-fills`
Each source has a tier:
- **primary:** the law's text and its commencement;
- **derived:** legislation.gov.uk's markup, its feed, the law's metadata, and "commenced through its parts".

For every attribute the primary sources come first. Derived sources fill only what the law's text doesn't say. Three exceptions, where legislation.gov.uk's feed speaks and differs: a change's operation and level, its amendment date, and the bound of its extent (`legislation-gov-uk-over-the-law-where-they-differ`, below).
- **Example:** an operation the amending law states beats the feed's.
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`@tiers`, `@table`) · **Test:** `evidence_test` "derived sources fill what the legal text doesn't say, marked derived" · **Origin:** Jason 2026-10-21, `cv-00-meta`

### `legislation-gov-uk-over-the-law-where-they-differ`
Where the feed gives another value than the law's text, the feed's value is used for four things, unless the law's own words prove the feed wrong. A proven error goes in `test/fixtures/evidence/legislation_gov_uk_errors.json`, keyed "LAW target attribute", with its proof in the law's words. Where they agree, the law's text stays the winner, and its tier stays primary. The four:
- **operation and level:** only where the feed places the effect on the change's own provision, never on a row Merge lent the event to (WIA s.42(1A)(a): the feed substitutes s.42(1A), the quote inserts (a)). The markup never overrides. The law's "words repealed" and the feed's "repealed in part" are one reading, so the law's operation and level stay (WRA 1991 s.17(4) by 1994 c.39 Sch.14). `by` stays the law's.
- **amendment date:** the feed's date where it differs from the commencement's, with the feed's partial flag and commencing law (nil where the feed gives none). An earlier stage the feed marks partial is no other date, so the law's full date stands (HSWA s.47(4)).
- **extent:** the feed's effect extent bounds the change first, else the amending law's extent (`extent-feed-first-where-it-speaks`). The amending law's extent is a ceiling: where both speak, the bound is their overlap, since no law changes what lies beyond its own extent (Decision 6: the GB-only Mines Regulations 2014 against the feed's E+W+S+NI, 596 changes store-wide). Application stays the law's.

The disagreement is still reported, whichever side wins (`disagreements-reported-not-reconciled`). "Differs" is the conflict check's like for like (`Conflicts.like_for_like?/5`), so what is overridden is exactly what is reported. The register is a per-law build input, never the build-wide version, so an entry stales only its own law (the Merge retrospective, #210).
- **Example:** asp 2002/3 s.29C by asp 2005/3 s.21(1): "for section 29 there is substituted" ss.29-29E. The feed's "inserted" (a new number) is right; the law's text reads the whole quote as substituted. The round's moves against the stored values (2026-11-29, in memory): operation 249, level 141, date 143 (with 41 commencing laws), territory 1.
- **Serves:** `binds-on-date`, `fix-where-owned` · **Code:** `Evidence` (`@overrides`, `@bound`, `rules/1`, `override/5`), `LegislationGovUkErrors`, `Store.Inputs` (`:legislation_gov_uk_errors`) · **Test:** `evidence_test` "legislation.gov.uk first where it differs", `legislation_gov_uk_errors_test` · **Origin:** Jason 2026-11-29, Waste, Water and Climate: Evidence, Decisions 1-3 (#203, #202, #200)

### `feed-trusted-from-2002`
legislation.gov.uk's feed is trusted for the changes made by amending laws from 2002. Sources does not fetch such a law's text where none of its changes falls in a feed gap: not its body, its Schedules, its introduction or its enabling parents.
- **A law that still needs its text:** one with a change the feed leaves undated (gap A) or doesn't record (gap B). Its body dates an SI, and its text holds gap B's instruction.
- **Every year:** an amending Act's own feed (its dates), the commencing orders, the backlog and the Royal Assent needs, and every document needed for a law before 2002.
- **What it costs:**
  - The territory of a change by a feed-trusted law comes from the feed's effect extent (`extent-feed-first-where-it-speaks`) and the markup, with a derived tier. The amending law's application clause and extent ceiling are lost where its text is not held.
  - The Amending-law reader reads only the texts held. The 2,284 amending laws already held in Round 4 are still read.
- **The readers' sample:** instead of those texts, each family's seeded sample of up to 5 feed-trusted amending laws is held, held ones first (`:sample`, seed 2002). It is for improving the reading of the full text.
- **Example:** Round 4 (QQ's 199 laws), after fetch round 1. There were 2,160 failures. 1,749 were documents from 2002, and 1,166 of those were bodies, Schedules, introductions and parents.
- **Serves:** `coverage-from-lgu`, `binds-on-date` · **Code:** `Sources.feed_trusted?/2`, `Sources.trusted/1`, `Sources.needs/2`, `Sources.sample/3`, `Sources.sample_needs/2`; `mix lat.sources` (`sample/1`) · **Test:** `sources_test` "feed-trusted from 2002 (Decision 3)" · **Origin:** Jason 2026-12-04, Round 4: Sources, Decision 3 ("We have the Feed step. And we trust it for the data we need for post 2002 laws")

### `disagreements-reported-not-reconciled`
A primary and a derived claim that disagree are both kept, and the disagreement is reported as a conflict. It is reported whichever side wins (since 2026-11-29 legislation.gov.uk wins some, `legislation-gov-uk-over-the-law-where-they-differ`). Only like-for-like claims are compared:
- a substitution the markup shows as an insertion is no conflict (the markup only: the feed's "inserted" against the law's "substituted" is a quote's new number, and is reported);
- the order commencing a change is not the law making it, so there is no conflict between them.
- **Example:** HSWA 1974 s.84(5): the legacy markup says "inserted", the law says "repealed". This is no conflict, and the law wins.
- **Serves:** `law-text-wins`, `one-record-per-change` · **Code:** `Conflicts` (`values/1`, `like?/5`) · **Test:** `conflicts_test` · **Origin:** Jason 2026-10-21; `cv-04-merge-evaluator` (2026-10-22); `cv-s08-evidence` (2026-10-29)

### `operation-order`
The operation comes from the law's text, then commencement, then the feed, then the markup.
- **Example:** an Addition in the markup marks a substitution's new words. The feed's "substituted" was right in 12 of 12 cases.
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`operation`) · **Test:** `evidence_test` "the feed's operation outranks the markup's" · **Origin:** Jason 2026-10-29, `cv-s08-evidence` (see open decision 13 for the history)

### `legacy-markup-fills-never-contradicts`
An old-style markup Addition placed inside a provision's text claims no operation. One placed round the provision's number claims "inserted". A legacy operation fills a gap but never contradicts the law.
- **Example:** Forestry Act 1967 s.1(4)(a), inserted by SI 1999/1747 (golden).
- **Serves:** `law-text-wins`, `coverage-from-lgu` · **Code:** `Readers.Markup`; `Conflicts.like?/5` · **Test:** `evidence_test` "a legacy markup operation fills a gap but never contradicts the law" · **Origin:** Jason 2026-10-29 (twice, the same day), `cv-s08-evidence` (see open decision 6)

### `level-order`
"Whole provision or words" comes from:
1. the law's text;
2. commencement;
3. the markup where it is sure (the number is wrapped, or part of the text is covered);
4. the feed, but only for the provision it placed the event on;
5. the markup's "covering all the words" signal.

If no source states the level, it reaches nothing below the row. An own repeal with no stated level, on a row still showing text, is a words repeal.
- **Example:** SI 2018/816 reg.23(1)(a)(ii).
- **Serves:** `law-text-wins` · **Code:** `Evidence` (`level`); `Readers.Markup.Level`; `Label.reaches?/2`; `Label.Day` · **Test:** `evidence_test` "the feed's level speaks only for the provision it placed the event on"; `markup_level_test` · **Origin:** `cv-s08-evidence` (batches 1 and 3, 2026-10-29); `cv-s09-label-fold` (round 4)

### `quoted-number-is-not-own`
The markup is sure of a whole provision only when the change wraps the provision's own number. A number inside quoted text (a BlockAmendment), with no row id of its own, belongs to the quote. A change that inserts quoted paragraphs changes the provision's words.
- **Example:** SI 2006/2988 reg.5(6), "For subsection (7), substitute—": a later insertion of the quoted (aa) and (ab) is words in reg.5(6), as its note says. Also SI 2019/775 reg.153(6) and PACE 1984 s.114(2)(b)(i); 312 changes across the store.
- **Serves:** `law-text-wins` · **Code:** `Readers.Markup` (`quoted/3`, `number/2`); `Readers.Markup.Level` · **Test:** `markup_level_test` "a number inside quoted text is not the provision's own" · **Origin:** Jason 2026-11-09, Environmental Protection: Markup reader, Decision 3 (found by the agent check, seed 61)

### `tier-per-field`
Each label field takes its tier from the changes that set it. It is derived if any of them is derived. A commencement date found through a feed or note pointer is derived. An empty field has no tier.
- **Example:** HSWA 1974 s.43(6): the text's makers keep their tier through a later commencement.
- **Serves:** `law-text-wins` · **Code:** `Label.Facts.tiers/3`; `Label.Day` (`retier/3`); `Label.Made` (the made period's emptied fields); `Gate.Label` (`tier: empty field`) · **Test:** `label_fold_test` "a field's tier changes only with its value"; `label_made_test` "the made period's emptied fields have no tier" · **Origin:** Jason 2026-10-21 ("every label value carries its tier"); `cv-04-merge-evaluator` (2026-10-22); tiers counted from round 3, `cv-s09-label-fold` (2026-10-30); the made period, `maritime-safety-label-fold` (2026-11-06)
- **Differs:** tiers are not written. `lat_label_timeline` has no tier column, so compliance never sees them. See open decision 12.

### `readers-carry-the-fold-decides`
A reader records what its source says, as a claim. What it means for a label is decided by the fold.
- **Example:** a feed commencement "for E.W.S." is carried as `in_force_for`, and the fold makes it a territory.
- **Serves:** `one-record-per-change` · **Code:** `Readers.Feed` (`in_force_for`); `Label.Facts.territory_only/1` · **Test:** `label_fold_test` "a commencement for one territory" · **Origin:** Jason 2026-10-23, `cv-s02-feed-reader`

### `one-record-per-event`
Sources are merged by identity: the effect id first, otherwise a secondary key (amended law, target, affecting law and provision, operation family, position). Each real event is one change.
- **Example:** HSWA 1974 s.27(1): three ChangeIds on one note, by SI 2008/960 art.11(2), are one change.
One instruction naming several provisions is one event: its other places take the event's feed facts, unless the feed records the instruction per place (another effect by the same law names the same amending provision). Then each place joins its own effect, or stays apart (Environmental Protection: Merge, Decision 3, 2026-11-10).

The feed's compound amending provision names each of its pieces. "reg.4(2)(a)(b)" is reg.4(2)(a) and reg.4(2)(b), so both law-text records join the one effect. The pieces are siblings only when they are of one kind:
- letters, numbers or roman numerals, both alike;
- never a nesting ("(a)(i)");
- never an ambiguous pair ("(h)(i)").

An effect naming the provision as written wins over one naming it only as a piece. Two related joins follow from this:
- a second legacy note joins where the compound names its piece apart;
- a later record finds the event where the feed placed it, after an earlier record moved it (Fire and OH&S: Merge, Decisions 1 and 4, 2026-11-15).

- **Serves:** `one-record-per-change` · **Code:** `Merge`, `Merge.Candidates`, `Merge.Partner`, `Merge.Precise`, `Merge.Shared`, `Merge.Copies`, `Merge.OwnCommencement`, `Merge.Compound`; the family gate `MergeGate` (`merges.json`) · **Test:** `merge_identity_test`, `merge_compound_test`, `merge_test`, `merge_own_commencement_test`, `merge_gate_test` · **Origin:** `cv-01-architecture-review` (2026-10-21); `docs/lat-change-pipeline/CHANGE-IDENTITY-DESIGN.md` (Jason 2026-10-28); the code gate, Maritime Safety: Merge (Decision 1, 2026-11-06)

### `the-exact-amending-provision-decides`
Of several events by a record's law near its provision, the one whose feed effect names exactly the record's own amending provision is its partner, when it alone does and its operation family agrees. One naming the paragraph around it, or a sibling, gives way. Two that name it exactly stay several: the record stays apart, with no snowball. A provision-level record below a words change on its parent stays apart, even with the exact name. Joining it would move a provision's insertion onto the parent the feed records as words, and the label would read the parent as inserted whole.
- **Example:** WSI 2013/755 Sch.2 para.265(2)(a) on WRA 1991 s.15(1), beside five feed effects: two name para.265(2), and one each names (a), (b) and (c). 14 law-text records joined in 6 laws. WIA s.141(1)(a)–(b) by para.248 stays apart, a provision below the feed's words change.
- **Serves:** `one-record-per-change` · **Code:** `Merge.Partner.choose/2` (`exact?/2`) · **Test:** `merge_test` "one feed effect naming the record's own amending provision" · **Origin:** Jason 2026-11-29, Waste, Water and Climate: Merge, Decision 4 (a)

### `new-provisions-carry-their-event`
A new provision that a joined change makes below it (an amendment substituting words that brings in new paragraphs) stays its own change. It still takes the event's key and the event's feed dates, which are marked as placed on the parent. Its operation, level and territory stay the law text's, and its own commencement still wins where it speaks.
- **Example:** 2009 c.25 Sch.21 para.34, "in subsection (6), for 'where' to the end substitute — (a) … (c)". MSA 1995 s.271(6)(a)–(c) are inserted on 25 Jul 2013, with s.271(6)'s effect; before, they had no date of their own or the Royal Assent date.
- **Serves:** `binds-on-date`, `one-record-per-change`, `unknown-over-guess` (the date is a source fact: legislation.gov.uk's markup wraps the new paragraphs under the one effect id) · **Code:** `Merge.Copies` · **Test:** `merge_copies_test` · **Origin:** Jason with Gemini 2026-11-06, Maritime Safety: Merge (Decision 2)

### `feed-affecting-range-names-every-provision`
A feed effect's affecting provisions name every provision they list. The text is read piece by piece, with the kind in force:
- **A range** ("regs 11-14") is every provision from start to end. Ends that cannot be counted between (lettered, roman, different depths, over 100 apart) name the two ends.
- **A list or a bare continuation** ("arts. 2 3 Sch. 1", "art. 3-6 8-10", "s. 10(2)(a) (4)") names each one listed.
- **An attached bracketed number of the same form is a sibling,** as the feed's own children name them: "s. 52(8)(9)" is s.52(8) and s.52(9). A different form nests: "(1)(a)".
- **A bracket tail naming another law** ("(adding …)", "(substituting …)", "(amending …)", "(replacing …)", "(modifying …)" …) is not read. Its provisions are the other law's.
- **Example:** SI 2000/1335 regs 11-14 on SI 1998/2241; SSI 2009/247 "art. 3-6 8-10"; 1976 c.57 "s. 74(4) 102(substituting 1968 c 47 s. 10)" gives s.74(4) and s.102.
- **Serves:** `one-record-per-change` · **Code:** `Readers.FeedAffecting.refs/1`, `Readers.FeedAffectingSpan`, `Readers.FeedAffectingSiblings` · **Test:** `feed_affecting_range_test`, `feed_affecting_list_test`, `feed_affecting_tail_test`, `feed_affecting_siblings_test` · **Origin:** Fire and OH&S: Feed reader (Fix 4), 2026-11-13, 2,561 effects in 290 laws; Waste, Water and Climate: Feed reader (classes C, F, G; Decision 2 b), 2026-11-19: 6,232, 242 and 8,722 effects

### `feed-heading-by-any-name-is-words`
A feed effect on a provision's heading under any of its names — a trailing "title", "sidenote", "shoulder note", or a "cross-heading" whose ref is the provision under it — is at words level and marks the heading; never the whole provision. A container Title ("Title 14A") and the law's own title are not.
- **Example:** SI 2009/995 "reg. 10 Title" substituted by SI 2012/630 reg. 19(2)(a).
- **Serves:** `binds-on-date` · **Code:** `Readers.Feed` (`level/1`, `part?/1`, `titled?/1`) · **Test:** `feed_title_locator_test` · **Origin:** Fire and OH&S: Feed reader (Fix 7), 2026-11-13; 340 effects in 104 laws

### `feed-trailing-part-is-words`
A whole verb on a part written after the linked provision (a Table, Form, proviso, Note, footnote, Figure or side note) changes part of that provision's text. It is at words level on the provision, never the provision replaced or repealed. A Form the feed links itself, and a Table held as its own row, keep the whole reading. A punctuation mark (a comma, a bracket, a dash) is words level too.
- **Example:** SI 2023/331 reg. 9(a), "for the table entitled … substitute the table", recorded as "reg. 6(2) Table 1 substituted". WCA 1981 "Sch. 5 Note 2 omitted" is not Schedule 5 repealed.
- **Serves:** `binds-on-date` · **Code:** `Readers.Feed` (`@words_level`, `part?/1`, `relevel/3`), `Readers.FeedPart` · **Test:** `feed_trailing_part_test`, `feed_punctuation_level_test` · **Origin:** Waste, Water and Climate: Feed reader (classes B, D), 2026-11-19; 563 effects in 99 laws, plus 4

### `feed-ref-names-what-the-text-holds`
A feed ref is named as our rows name it, and otherwise it is given its true unplaced reason, never "not converted":
- an EU Annex's piece or an Appendix is the Annex or Appendix whole (schedule not parsed);
- a Part's heading is the Part;
- a Scheme's paragraph is its row;
- a Chapter or cross-heading the text doesn't hold is not in text;
- one the text holds with no row is row missing.
- **Example:** EU Decision 2003/33 "Annex s. 2.2.1" is schedule not parsed; SI 2001/838 "Pt. 3 heading" is `pt.III`.
- **Serves:** `coverage-from-lgu` · **Code:** `Readers.FeedAnnex`, `Readers.FeedParagraph`, `Readers.FeedGroup`, `Placement` · **Test:** `feed_unconverted_refs_test`, `placement_test` · **Origin:** Waste, Water and Climate: Feed reader (class A), 2026-11-19; the round's 62 faults

### `feed-is-the-coverage-baseline`
The feed and the markup give coverage. The law's text is read for territory, dates, its own clauses and changes not yet in the feed. Fetches go one hop out, whole documents counted, with Jason's go. An amendment to an amending law is one hop.
- **Example:** CV-07 fetched and read the 144 OH&S amending laws; it did not widen the reader to match the feed's 7,448 changes.
- **Serves:** `coverage-from-lgu` · **Code:** `mix lat.sources` (`Sources`, the CLML store) · **Test:** sources gate (`mix lat.sources --family F`) · **Origin:** Jason 2026-10-22, `cv-07-primary-coverage`; effects first (memory, 2026-10-18)

### `sources-fetch-failures-swept-each-step`
A step's rebuild can need sources the Sources step never needed: a note newly read cites another law, or a stored copy goes stale. When a step close's Sources gate fails only on documents not fetched or stale, it is not parked until the next round's Sources step. The next step sweeps it up: its first todo, before its baseline, is `mix lat.sources --family F --fetch` (Jason's go), and its own step close re-runs the Sources gate to prove it. A Sources failure that needs a code change stays parked with Sources, for the next round. **From round 4** (Waste, Water and Climate retrospective, Decision 1, Jason 2026-12-01; by evidence, Jason 2026-12-02): Step 1 needs every amending law's body; its Schedules where a change by it is made by a Schedule (the affecting provision named) or the feed doesn't record it; an amending Act's own feed; an introduction only where it is read (an SI with no default extent, since a list states only the provisions it names: SI 2019/583; an Act with no Royal Assent held). The chain ends at the amending law: its own amending laws are never needed. Every reader step runs the gate and fetches its own new needs as its last todo before the close, inside its approved plan. A fetch-only failure at a close is the closing step's own, never "inherited": the gate names the fetch ("fetch before this close"), and the step report lists it under the step's own open items.
- **Example:** the Fire and OH&S Markup reader's close failed Sources on 9 documents: SI 1992/1728 for the Offshore Safety Act 1992, needed once a newly read note named it; 3 stale backlog schedules; and the Feed reader's 3 not fetched. The Commencement reader opens with the fetch.
- **By evidence:** for Waste, Water and Climate the blanket wording (every body, Schedules, introduction and feed) gave 1,515 documents to fetch, 1,145 of them introductions and 249 of 270 Schedules with no change made by one; by evidence, 122. Of the family's 1,163 amending laws, 790 touch one family law.
- **Serves:** `coverage-from-lgu` · **Code:** `mix lat.sources --fetch`; `Sources.needs/2` (`:amending`, `change_facts/1` `schedule_made`), `Sources.gate_step/2`; `Gate.Step` `kind: :fetch`, `Gate.StepBugs`; `mix lat.step_close` (the Sources gate) · **Test:** the sources gate; `sources_test` (needs, gate step), `step_test`, `step_bugs_test` · **Origin:** Jason 2026-11-14, after the Fire and OH&S Markup reader ("how do we correct the Sources 9 within the workflow now that Sources is 2 steps ago?"); by evidence, Jason 2026-12-02 (session "Round 4 readiness: Sources sweep and staleness", #217)
- **From 2002:** an amending law the feed is trusted for needs no text (`feed-trusted-from-2002`, Round 4: Sources, Decision 3).

### `a-held-copy-is-fresh-until-the-register-moves`
A stored copy is stale only when legislation.gov.uk shows a change: the register's validity date (`md_dct_valid_date`, kept by the monthly pull) is after both the copy's own `dct:valid` and the register date stamped on it at fetch. No clock. A document the register doesn't hold (most amending laws, orders) is fresh while held; the monthly cycle refreshes it. A feed read whole is held; the register's change counts judge it.
- **Example:** 12 Clean Air Act 1956 smoke-control SIs fetched 2026-10-19/20 went stale on 2026-11-19 under the 30-day rule, between two runs of one step close, with nothing changed upstream. SI 1990/2226 has no `dct:valid` of its own, so only the stamp can say it is current. The backfill stamped 1,598 Waste, Water and Climate copies.
- **Serves:** `coverage-from-lgu` · **Code:** `ClmlStore.fresh?/2`, `ClmlStore.stamp/3` (`register_valid` meta), `Client.fetch_xml/2` (`law_valid` stamped), `Sources.stale?/2`, `Sources.stamp?/2`, `mix lat.sources --stamp` · **Test:** `sources_test` "stale: has the register moved past the copy we hold?", `clml_store_test` · **Origin:** Jason 2026-11-19 (#201: "the monthly register pull is the trigger"); held = fresh for non-register documents, Jason 2026-12-02

### `read-a-law-for-our-scope`
A law is read from our LAT rows to the law, never from the law to our rows. A scoped law (its LAT holds fragments only) is read for the scope we hold. A change beyond its fragments is outside our LAT scope: it is accounted for, but it is no row fault.
- **Example:** the Aggregates Tax and Devolved Taxes Administration (Scotland) Act 2024 is in the LAT only for s.64, the commencement power its two commencement Regulations are made under. Its 131 commencements of ss.1–63 are `outside_lat_scope`. A change partly in scope is placed on its held rows, and the rest is outside the scope: the Fire Precautions Act 1971 holds s.1, s.12, s.37 and s.40, and one repeal note covers about 60 of its sections (Fire and OH&S: Markup reader).
- **Serves:** `coverage-from-lgu` · **Code:** `MarkupPlacement.classify/3` (`held.scope`), `mix lat.markup_check` · **Test:** `markup_placement_test` "a scoped law: …" · **Origin:** Jason 2026-11-09, Environmental Protection: Markup reader, Decision 1 ("we are back-to-front … we should go from our LAT rows (our scope) to the law"). The Sources bug `scoped-law-body-not-needed` is the same direction at the fetch.

---

### `stages-go-with-the-date`
A change's chosen stages come from the source of its chosen date: the law's commencement's own stages where the commencement dates the change, and the feed's stages where the feed does. With any other date source, or none, there are no stages. legislation.gov.uk's stages never stand beside the law's date. The stages are worked out on read (`Resolved.stages`), never stored.
- **Example:** FSA 2005 ss.39A–39C by the Police and Fire Reform (Scotland) Act 2012. They came in on 8 Aug 2012 only in relation to some purposes, and wholly on 1 Apr 2013 by SSI 2013/51. These are the commencement's stages, never the feed's single "complete" record of 8 Aug 2012.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Evidence.derive/1` (`stages/2`) · **Test:** `evidence_test` "the stages are the date's own source's" · **Origin:** Jason 2026-11-15, Fire and OH&S: Evidence, Decision 2 (a); 136 of the round's changes carry stages, and in 31 of them the commencement's date displaces the feed's stages

## 8. Notes

### `notes-never-decide`
A note's words never set a label field. A note may point to where to look: which records are one event, and which amending provision to read for a date.
- **Example:** an Addition whose note says "repealed" is not read as a repeal from the note's verb.
- **Serves:** `law-text-wins` · **Code:** `Readers.Markup` (note claims are `:note`, `:cited_text`, `:affecting`, which no evidence row uses except `:cited`) · **Test:** `conflicts_test`; `note_law_test` · **Origin:** memory `notes-are-hints` (2026-10-09, 2026-10-12, 2026-10-15); `cv-01-architecture-review` (2026-10-21)
- **Differs:** see `note-citation-as-last-by` and open decision 3.

### `note-for-identity`
A note's id and the provision it cites decide only which records are one event. The note never narrows copies or refuses a partner. A note citing the wrong paragraph never keeps a dated record apart from the one event on its provision that day.
- **Example:** HSWA 1974 s.28: three markup copies across its versions point to one note and are one change.
- **Serves:** `one-record-per-change` · **Code:** `Merge.Candidates`; `Merge.Partner`; `Readers.NoteLaw` (identity only) · **Test:** `merge_identity_test`; `note_law_test` · **Origin:** Jason 2026-10-22 ("decision - yes"), `cv-04-merge-evaluator`; Jason 2026-10-28, `cv-s07-merge`

### `note-citation-as-last-by`
When neither the law's text nor the feed names the law that made a change, the note's structured `Citation` link does. The note's free text never does.
- **Example:** HSWA 1974 s.28(5)(b) `d29p11427`: "S.I. 2004/ 1822" in the note's words is for identity only.
- **Serves:** `coverage-from-lgu` (in tension with `law-text-wins`) · **Code:** `Evidence` (`by: {:markup, :cited}`); `Readers.Markup` · **Test:** `note_law_test` · **Origin:** Jason 2026-10-28, `cv-s07-merge` (decision 3, "the one named exception")

### `legacy-change-keyed-by-its-note`
A legacy change (ChangeId `M_F_…`, `d29p…`) whose note is an effect id takes that id as its key, where it is safe: the note is that change's alone, and no change element's own key. The change is still read as legacy markup for its operation (`legacy-markup-fills-never-contradicts`). A note shared by several legacy changes, or one that is already an element's key, keys nothing (a known limit).
- **Example:** SI 2014/560's change to the 1978 Act's s.21 now carries its operation, level, note and cited law under the feed's effect id, where it had been a bare note placement beside a legacy record. Store: 330 such changes under 241 notes; 62 of them are left out (25 shared notes, 37 already keys).
- **Serves:** `one-record-per-change` · **Code:** `Readers.Markup.note_keys/1`, used by the reader and `MarkupPatterns.changes/1` · **Test:** `markup_note_key_test` · **Origin:** Jason 2026-11-14, Fire and OH&S: Markup reader, Decision 1 (a) (#188)

### `a-changes-note-is-any-of-its-elements`
A change's note is the note of any of its elements, not only the first's. An element may link its note by a child `<CommentaryRef Ref=…/>` instead of the attribute.
- **Example:** the Mines and Quarries Act 1954 s.80, `d30p2508`: the note hangs on a child CommentaryRef of the first element, and the cited law and amending provisions are now carried. Store: 212 changes gained their note.
- **Serves:** `coverage-from-lgu` · **Code:** `Readers.Markup` (`child_note/1`, `claims/5`) · **Test:** `markup_reader_test` "a note linked by a child CommentaryRef …", "a change's note is any of its elements' …" · **Origin:** Fire and OH&S: Markup reader (the parked `child-commentaryref`)

### `amending-citation-after-by`
A note's amending law is the first Citation after its operative "by" (the first outside every bracket), itself outside any bracket but the instrument's own number bracket, and not past a ";" that closes another law's pieces. "(as inserted / substituted / added by Y)" after a provision of X names Y; "(as amended by Y)" keeps X. Where Citations follow the "by" and none qualifies, no law is cited. A bracket that opens with a date is the note's date, never its law.
- **Example:** the Food Hygiene Regulation 852/2004: "applied by X (as inserted by SI 2020/1504, reg. 11(2))" cites SI 2020/1504, as the feed does (inserted 81 to 0, substituted 228 to 9); the Salmon … (Scotland) Act 2003 s.64(3) "added by 1989 (c.15) … (as amended by asp 15)" cites the Water Act 1989, no longer the law itself.
- **Serves:** `one-record-per-change` (the pointer joins the feed's twin), `binds-on-date` (`NoteDate` dates from the amending provision) · **Code:** `Readers.Markup.NoteCitation` (`amending/1`, `unlinked/1`) · **Test:** `markup_note_citation_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (fixes 7, 12); notes with a feed effect naming the feed's law 55,554 → 55,744 of 56,117

### `amending-pieces-are-the-listed-ones`
The amending provisions are the pieces listed after the amending Citation, through pieces and list words, to the first other words or Citation ("(with …)", "(subject to …)", "(as …)", another law). Marks are read as given; with none, the pieces are read from the words. Where the only operative mark is on an instrument's regulation, article or rule 1 (its citation and commencement), the listed pieces are the pointers, provision 1 left out. A piece written in words or braces is read from the words.
- **Example:** the Mines and Quarries Act 1954 s.34 by SI 1988/1729: reg.12(1)(a), no longer reg.1(1); 1990 c.10 s.31(3) no longer lists its "(with s. 111)" savings piece.
- **Serves:** `binds-on-date`, `one-record-per-change` · **Code:** `Readers.Markup.FirstProvisionList`, `Readers.Markup.ListEnd` · **Test:** `markup_plural_list_test`, `markup_list_end_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (Decision 2 a; fixes 1, 4, 10)

### `joined-ref-split-where-settled`
A note piece's id joining sibling provisions is split where its shape settles it: a number climbs back to the number before it (`section-86-2-c-5-8` is s.86(2)(c), s.86(5), s.86(8)); a part after one of its own form stands beside it (`(c)(d)`); a Schedule after a provision is its own piece. A lower form nests. A shape the id cannot settle (`(a)(i)(viii)`, `(i)(ii)`) is carried as given, never dropped.
- **Example:** 2003 c.1 s.446R(4). Split pieces are ids of the amending law in 5,841 of 6,188 checkable.
- **Serves:** `one-record-per-change`, `coverage-from-lgu` · **Code:** `Readers.Markup.JoinedSectionRef` · **Test:** `markup_compound_ref_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (fix 11); 1,883 claim sets in 145 laws

### `copied-note-pieces-are-the-copys`
A Citation whose id is a pre-copy id plus "n<digits>", named by no piece, is a copy: its pieces are renamed to it. Where a piece's SectionRef contradicts its words, the words win.
- **Example:** 1967 c.10 s.8(2): the marked amending piece, no longer its commencement piece too.
- **Serves:** `one-record-per-change` · **Code:** `Readers.Markup.CopiedNotePieces` · **Test:** `markup_copied_note_pieces_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (Decision 5 a, fix 9)

### `territory-pairs-its-instrument`
Where every element of a change states one Extent, and its note pairs that territory with one instrument, the change cites that instrument and its pieces.
- **Example:** SI 2000/1043 reg.11(3)(b): the Welsh words by SI 2005/1806 Sch.11 para.29 (the feed keys it to SI 2005/894; Evidence weighs it).
- **Serves:** `law-text-wins`, `one-record-per-change` · **Code:** `Readers.Markup.TerritoryCitations` · **Test:** `markup_territory_citations_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (Decision 4 a, fix 8)

### `substitution-pairs-its-own-note`
A Repeal and Addition pair as their SubstitutionRef says, except where it names an Addition under another note and an Addition under the Repeal's own note is named by none: then the Repeal pairs with its own note's Addition. A retained Repeal's own-note Addition gives the change's territory.
- **Example:** the Waste and Emissions Trading Act 2003 s.25(2); the Taxes Management Act 1970 s.12AAA(9), substituted by the Finance Act 2021.
- **Serves:** `one-record-per-change`, `law-text-wins` · **Code:** `Readers.Markup.SubstitutionPairs`, `Readers.Markup.SubstitutionTerritory` · **Test:** `markup_substitution_pairs_test`, `markup_substitution_territory_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (fixes 2, 5)

### `copied-change-id-keyed-by-its-note`
A lettered copy of another element's ChangeId ("…w") whose CommentaryRef is a different effect is keyed by its note.
- **Example:** SI 2014/2384.
- **Serves:** `one-record-per-change` · **Code:** `Readers.Markup.CopiedChangeIds` · **Test:** `markup_copied_change_id_test` · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (fix 3)

### `eu-section-not-held`
A change in an EU Section's heading inside a Chapter is unplaced with the reason `eu_section_not_held` (the LAT holds no row for EU Sections), not a reader fault.
- **Example:** the Waste Shipments Regulation 2006/1013 title IV chapter 2 sections 1, 2.
- **Serves:** `coverage-from-lgu` · **Code:** `MarkupPlacement` (`nowhere/2`) · **Test:** `markup_placement_test` "a change in an EU Section's heading is not held, not a fault" · **Origin:** Waste, Water and Climate: Markup reader, 2026-11-19 (Decision 1 a); the row is the LAT parser's (`eu-section-no-row`)

### `note-only-placement-claims-no-level`
A change placed only by a note claims no level, except beside the provision the feed names.
- **Example:** Forestry Act 1967 s.1(4)(a).
- **Serves:** `law-text-wins` · **Code:** `Merge.Precise` · **Test:** `merge_precise_test` · **Origin:** `cv-s08-evidence` (batch 1, 2026-10-29)

---

## 9. Repeals and savings

### `repeal-everywhere-is-repealed-nowhere`
A whole repeal takes its territory out. With nothing left the row is repealed, with territory "nowhere" in the fold.
- **Example:** SI 2010/404 reg.14 (golden).
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4`; `Label.Facts.after_repeals/2` · **Test:** golden · **Origin:** golden conventions C1, C2 (`cv-01-architecture-review`, 2026-10-21)

### `repeal-period-as-the-table-records`
In the timeline, a repealed or repealed_saved period has `in_force_from` set to the repeal's day and an empty territory.
- **Example:** every repealed_saved period in the old timeline (5,727 of 5,727) does the same.
- **Serves:** `binds-on-date` · **Code:** `LabelPeriods.periods/4` · **Test:** `label_periods_test` "a repeal as the table records it" · **Origin:** Jason 2026-10-31 ("keep the table's rule"), `cv-06-switch-over`
- **Differs:** the fold's explicit "nowhere" (convention C2: "nowhere" is not the same as empty = unknown) becomes empty in the table. See open decision 2.

### `saving-makes-repealed-saved`
A repeal is repealed_saved when the law's text or the feed names a saving. Whether the saving reaches this row is not judged. The law's text is read first.
- **Examples:**
  - HSWA 1974 s.78.
  - SI 1992/3004 reg.27(2) for OSRPA (read from the law's text).
- **Serves:** `law-text-wins`, `binds-on-date` · **Code:** `Evidence` (`saved`); `Amendment.Reader.Savings`; `LabelRules` (`:saved_not_saved`) · **Test:** `amendment/reader/savings_test`; `label_rules_test` "a repeal its law's text saves, labelled repealed" · **Origin:** D3, `cv-03-readers` (2026-10-21); Jason 2026-10-30 ("D3 stands"); `cv-06-switch-over` (2026-10-31)

### `territorial-limit-is-not-a-saving`
"except in so far as it extends to Northern Ireland" limits where a repeal reaches. It is not a saving.
- **Example:** Factories Act 1961 s.77(2), by SI 1974/1941.
- **Serves:** `binds-on-date` · **Code:** `Amendment.Reader.Savings` · **Test:** `amendment/reader/savings_test` · **Origin:** `cv-06-switch-over` (batch 2, 2026-11-01)
- **Differs:** the limit's territory is not yet read, so the repeal is labelled everywhere (`cv-06b-routed-fixes`, bug 3).

### `purpose-removal-with-text-gone`
A removal of the provision kept for some purposes, with its text gone and not retained, makes it repealed (saved where a saving is named). If a later removal by the same law finishes it, the provision is partly in force until then.
- **Examples:**
  - SI 2009/716 reg.15.
  - HSWA 1974 s.47(5): partly in force from 2013-04-25 to 2013-10-01.
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` (`finished_later?`) · **Test:** `label_fold_test` "revoked except for some purposes, its text gone" · **Origin:** `cv-s09-label-fold` (rounds 9–10, 2026-10-30)

### `substitution-dropping-the-row-is-its-repeal`
A whole substitution whose new text no longer holds the row is its repeal by the substituting law.
- **Example:** CLP Art 37A, replaced with Art 37 by SI 2026/484.
- **Serves:** `binds-on-date` · **Code:** `Label.Day` (`taken_away/3`) · **Test:** `label_fold_test` "a whole substitution whose new text no longer holds it" · **Origin:** `cv-s09-label-fold` (round 10)

### `own-repeal-beats-parent-substitution`
A row's own whole repeal outranks a substitution, on the same day, of a provision holding it.
- **Example:** SI 1999/3242 reg.22(2), by SI 2003/2457.
- **Serves:** `binds-on-date` · **Code:** `Label.Existence.own_repeal_first/2` · **Test:** `label_fold_test` "repealed, not remade" · **Origin:** `cv-06-switch-over` (round 1, 2026-10-31)

### `same-day-repeal-and-substitution`
When a whole repeal and a whole substitution fall on the same day and the revised text shows the substitution, the substitution governs. Both laws are credited.
- **Example:** CLP Art 45(4).
- **Serves:** `binds-on-date` · **Code:** `Label.Day.apply/4` · **Test:** `label_fold_test` "a same-day whole repeal and substitution" · **Origin:** `cv-s09-label-fold` (round 4)

### `staged-removal-in-part-then-repealed`
A whole removal brought in by stages is removed in part at each partial stage and repealed at the full one, as the feed reader's own staged removals are (`Readers.Feed.staged_removal/2`). It has three exceptions:
- a partial stage for one territory alone is the repeal there (`one-territory-repeal-narrows`);
- a removal with a territory of its own folds only its stages for one territory alone, before the full one, so the rest of the row keeps its status;
- a removal is not unfolded where a whole insertion or substitution of the same target follows its first stage, since the provision was made again.

A removal resolved as whole, with only partial stages read, keeps its repeal on its date.
- **Examples:**
  - SI 1992/3004 repeals parts of the Factories Act 1961 and OSRPA 1963: partly in force from 1993-01-01 (new workplaces), repealed from 1996-01-01.
  - The Petroleum Act 1998 s.17A, repealed for E+W+S by 2004 c.20, stays in force in NI.
  - EPA 1990 s.75(2)(a)[S], made again by SSI 2011/226, is not reached.
- **Serves:** `binds-on-date` · **Code:** `Label.Stages` (`removal/2`, `made_again?/3`) · **Test:** `label_stages_test` "a staged removal" · **Origin:** Fire and OH&S: Label fold (2026-11-15/16), Decisions 2 (a) and 6 (a)

### `whole-law-revoked-provision-by-provision`
A provision repeal whose level no source states reaches the rows under it when one law, on one day, repeals every top-level provision of the law. Parts and Chapters don't count, since they follow their children. The law is then revoked whole. The level stays unstated, and no whole-law record is made. The rule runs only where the fold holds every row of the law, never on a scoped LAT.
- **Example:** SI 2009/716 revokes SI 2008/2337 as reg.1 to reg.7 (feed). Its 14 sub-rows (reg.1(1), reg.2(a) …) had read in force; now all 21 rows read repealed and saved.
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Label.WholeLaw`; `Label.reaches?/2`; `Fold.labels/5` (`all_rows`); `LabelSource` (`scoped?/1`) · **Test:** `label_whole_law_test` · **Origin:** Jason 2026-11-15, Fire and OH&S: Label fold, Decision 3 (a)

### `revival-only-when-the-text-shows-it`
A repealed row comes back only with a later whole substitution or insertion of it or an ancestor, and only where the revised text, valid after that change, shows it. A body held only as made shows no later change.
- **Examples:**
  - SI 2022/1378 reg.9(9) comes back.
  - NISR 1993/37 reg.3(1)(d) stays repealed.
- **Serves:** `binds-on-date` · **Code:** `Label.Day` (`revised?/2`) · **Test:** `label_fold_test` "a body held only as made shows no later change" · **Origin:** `cv-s09-label-fold` (rounds 2, 3, 6)

### `sunset-is-a-removal`
A law's own sunset, and the orders continuing it, are removals. The latest order for a section and territory governs.
- **Example:** Coronavirus Act 2020 s.78 expires in Wales on 2022-03-25 and in NI on 2024-03-25.
- **Serves:** `law-text-wins` · **Code:** `Readers.Expiry` · **Test:** `expiry_test` · **Origin:** Jason 2026-10-22, `cv-04-merge-evaluator`

### `repeal-by-consolidation-as-drafted`
A repeal by a consolidating Act is labelled as the Act drafts it.
- **Example:** the Factories Act 1937 is repealed by the 1961 Act.
- **Serves:** `law-text-wins` · **Code:** no rule of its own. It needs the repeal read, and the 1937 case is a known limit (repeal tables not read) · **Test:** extended golden 1937/67 (failing, upstream) · **Origin:** Gemini golden review taken 2026-10-30, `cv-s09-label-fold`

### `amending-places-read-as-the-amended-law-numbers-them`
An amending instruction's place is read in the amended law's own numbering. A Schedule's paragraphs and a table's entries are never the law's own provisions.
- **The forms** (Environmental Protection: Amending-law reader, Decision 1 and Decision 2):
  - An Order's "article N" is reg.N, its rows' prefix (WSI 2013/755: "In article 11, for paragraphs (2) to (4) substitute" had made reg.2–reg.9).
  - A bare "paragraph N" (unbracketed), or the nearest lead-in naming a Schedule ("Amend Schedule 7 …", "Schedule 2 is amended in accordance with …"), places the instruction in a Schedule: no rule while Schedules are not read (2006 c.16 s.61(2) had made 1995 c.25 ss.2, 3).
  - "The entry relating to/for section N" names a table's entry, not section N. Its table's provision comes only from the instruction or its parents; otherwise there is no rule.
  - A repeals table's "In section 48—" over its list items is those items, never the whole section (2005 c.16 Sch.5).
  - A quote numbered only in its group's title ("45C Separate collection …", its Pnumber empty) is that number's provision (SSI 2012/148, asc 2026/4).
  - An "(i)" under a parent's letter is a sub-paragraph.
  - An id-less list of instructions under a provision ("(c) in the definition of “the IBC Code” for “1998” substitute “2007”;", numbered from the list's Start) is each item's own provision (SI 2011/2616 Sch.1 para.2; Amending-law reader: parked bugs). A list of places or words is its provision's words.
  - A range of brackets is every bracket between ("subsections (1) to (5) are repealed", "(1)(b)(i) to (iii)").
  - "In section 17— <items of words> shall cease to have effect" is those words, never the section (LGSA 1994 Sch.13).
  - A quote is the body of the provision named only for that number exactly, starting at (1) or (a) ("For Article 15a substitute— 1. 2." is never art.15's; "for regulation 45 … substitute— 80" never reg.45(80)).
  - An aside "as it has effect before … comes into force" names neither the law nor a place (asc 2023/3 Sch.13 para 72).
- **More forms** (Fire and OH&S: Amending-law reader, Decisions 1 and 3):
  - **Asides.** An aside in brackets after a provision describes it, at any depth of brackets and after "of the <law>". Examples: "regulation 10 (… regulations 4, 5 and 6 of the … 2013 (ITOER (NI) 2013))", and "(as continued in force by order under section 36 of …)". So do the clauses "the entry relating to …" and "has the meaning assigned to it in section N". None names the amended law or a place; when the law named outside them isn't held, there is no rule (SI 2019/696, 2017 c.3, 2004 c.20, SI 1996/2089).
  - **A quote after a subsection.** "In section 5B (…) after subsection (5) insert— (5A) …", where the quote's numbers are N or grow from N, is the named provision's subsections: s.5B(5A), never s.5A.
  - **A verb in a caption.** An item whose only verb sat in its caption takes its parent's: "The following provisions are repealed— … (b) sections 71(2) and (3) and 72 to 75 of that Act (which provide …)" (2011 c.20 s.47(b)).
  - **Schedules and Annexes.** "Schedules N and M", "Annexes I and II", and a bare lead-in "Paragraph N is amended as follows." (not for EU law) are Schedule places: no rule, and never a sibling's place. Examples: "Omit Schedules 1 and 2." under "Omit sections 119 to 121." (NISR 2006/425), and "Paragraph 9 is amended …— For sub-paragraph (3) substitute" (2016 c.20).
  - **Lists of provisions.** A list that repeats the provision word before each item is read item by item, never crossed: "In each of regulation 46(2)(a) (…) and regulation 60(b)(i) (…)" (SI 2017/879), and "section 78A(7)(b)(i), section 78C(10)(b), …" (SSI 2005/658). A law title's year ("… Regulations 2001, regulation 6(3)") is never a list item.
- **EU law** (Amending-law reader: EU article naming, 2026-11-27):
  - Targets are spelt as the rows are: `art.Article 10(3)`, never `art.10(3)` (every EU rule had dropped: 4,454 rules on 54 EU laws).
  - An EU paragraph's bare number is a bracket, a point after it included: "In paragraph 5(a)—" is Article 10(5)(a), in a parent's words too.
  - A quoted Article ("After Article 53, insert— Article 53A … 1 … 2") is Article 53A and its paragraphs, never Articles 1, 2.
  - An EU law's title names no law amended: "Regulation (EC) No 1272/2008 of the European Parliament … and amending Regulation (EC) No 1907/2006 is amended" names CLP alone, a defined term inside the title ("(REACH)") too.
  - Words in a paragraph the EU law's rows don't hold are words in the Article (Regulation 2019/631's rows hold no paragraphs). A whole paragraph's change there has no row.
- **An amending law's own Schedules** (Amending-law reader: amending Schedules, 2026-11-27) are read as its body is:
  - **Fetched with the body.** Every amending law with LAT-row targets holds its Schedules (396 laws fetched; the Sources need rule raised so new families get them too).
  - **A lead lends its brackets.** "Regulation 36(3) … is amended as follows." then "In sub-paragraph (a)" is reg.36(3)(a), as a parent's words are. The lead's own words after "amended" ("in accordance with subsections (2) to (4)") place nothing.
  - **Paragraphs by Part.** A Schedule numbering its paragraphs by Part is read by its Part's ids (`schedule-29-part-1-paragraph-3`); its sub-paragraphs may carry no Part; a pointer without the Part finds the paragraph by its shortId.
  - **One top provision for every Schedule form** (numbered, unnumbered, by Part): a sub-paragraph reads its paragraph's lead and the law it names.
  - **A Schedule's title names its law** with any capitals ("Health and Safety at Work Etc. Act 1974").
  - **A condition names no law amended:** ", if paragraphs 4 and 5 of Schedule 11 to LURA 2023 are in force," and an opening "If … in force," leave the Schedule title's law (asc 2026/7 Sch.1 on TCPA 1990).
  - **An amendments table** is read row by row: "Provision | Amendment" in the law its title names; a law column ("Regulations to be amended | Regulation … | Amendments to be made"; "Title | Extent of amendment"), an empty or spanning cell being the one above; a table with no header runs on from the one before; a cell's paragraphs that each begin "In …" and a cell's list under its lead are instructions each.
- **Every provision legislation.gov.uk records as changing a held law's text yields a rule** (Amending-law reader: yield, 2026-11-27):
  - **Places listed elsewhere in the amending law** are read into the lead: another sub-paragraph's list ("In each of the provisions listed in sub-paragraph (3)—", SI 2026/386), a Schedule's list or "Regulation | Provision" table (SI 2014/1771). The pointer names no place: "(3)" is never a bracket, nor a caption's "provisions mentioned in paragraph (a)".
  - **A list whose every item names its own law** is the instruction once per item ("In each of the regulations specified in paragraph (2), omit …" over "regulation 2(1) of the … Regulations 1997", SI 2018/1221; 2025 c.18 s.88(12) with its citations): each item's place and law go together, and a clause naming only another law places nothing for this one.
  - **An item under its lead's verb:** a place alone ("In the following places for … substitute …— (a) article 5(1)"), brackets alone ("In each of the following subsections, …— (aa) (2)(b)"), a quote alone ("omit— (aa) “33ZA,”"), a quoted term under "in the following definitions, for … substitute—".
  - **Naming:** a defined term is its definition, never a later mention; 'The “principal Act” is …'; "(NI 19)" after a title's year; a colon inside a title's bracket ("(Working Time: Inland Waterways)"); an EU law named by its maker, date and opening words with no number ("Commission Decision of 24 March 2009 establishing …").
  - **Tables:** an amendments table's item column is no place and a bare number takes the header's word ("Item | Regulation, etc | Extent of amendment"); "Column 1 | Column 2" whose first column names laws; an instrument's revocations table is read as an Act's repeals table ("Legislation | Reference | Extent of Revocation"; "In Article 30—" over its items), a list's bare bracket the item before's sibling ("15(6) and (6A), 17").
  - **A list of laws, each "Title: places"** ("Access to Justice Act 1999: sections 17, 17A, 21 and 54 to 57,", 2013 c.22 Sch.9 para.52), or of places each naming its law ("section 3A(1), (5)(a) and (7) of the 1989 Act", "section 48(1) of that Act", 2004 c.20 s.179(3)): one part per place and law, never crossed; a Schedule place of a named law is an item with no rule; an aside naming another law ("until its repeal by the Courts and Legal Services Act 1990 is fully in force") is no place; a list mixing readable and unreadable items is left unread, never crossed.
  - **A revocations table's line listing several provisions** ("Regulations 9(7)(b), 13 and 14", "Regulation 12(3); regulation 18(5), (6) and (8); and regulation 24", "Regulations 12 and 22(2) and (4), and Schedule 1") is one entry per place, its Schedule tail no body place; ";" splits only where every part names a provision.
  - **A bare bracket is a sibling at its own level** ("29(9)(f), (g) and (h)" is 29(9)(g), "109(3)(b), (4)(b)" is 109(4)(b)).
  - **Naming:** a caption naming a term defines nothing ("(definition of “local authority”)"), and a term in a caption names no law ("Section 411 (company insolvency rules)"); a definition inside made text (a BlockAmendment) is the amended law's; "is defined in article 2(1) of the … Order" is a thing under the Order; a title never starts inside a number ("45(1E) of the …"), and an "and" inside a title is no clause break ("Mines and Quarries (Tips) Act 1969").
  - **The many-laws guard:** an instruction naming three or more laws in one sentence is no law's alone, its laws counted outside captions and a title's "(which …)" aside ("section 105(2) of the … Act 2005 (c. 16) (which postpones … the … Act 1999 …)"); a list is told apart only when it has two or more parts, each with an instruction's verb ("omit", "there shall be substituted"; never "until its repeal", "the inserted references") and its own law.
  - **What names no law amended:** a heading's subject ("Fees payable in relation to the Explosives Regulations 2014 …: …", "in connection with …"); a caption after a capitalised provision as after a lower-case one ("Regulation 9 (fees payable in relation to …) is amended"); a table entry's subject and its law ("in the entry relating to regulation 16 of the Explosives Regulations 2014"), in the instruction, its context and the earlier texts searched for the law. So a law named once by a pointer ("The … (Fees) Regulations 2022 are amended in accordance with regulations 3 to 15") stays the law of every provision it points to (SI 2023/247, SI 2024/322).
  - **A title matches whatever its "the"s:** "(Application of the Companies Act 2006)" in the law's own words names the register's "(Application of Companies Act 2006)" (SI 2012/2301 on SI 2008/1911).
  - **A table entry's provision is never the place,** in the context too: "In the entry for section 10 of the Road Traffic Act 1988, in the third column—" in s.83's table is s.83 (2015 c.20 Sch.11 para.14).
  - **By design, no rule:** the amending words gone (dots in the revised text); "Blanket amendment"; an amendment of an earlier amending law (the feed's "… by S.I. 2019/277 … (as amended)"); a modification (rule 9).
  - **Known limits:** a letter-first provision number ("Article A1(6)(b)": 21 changes, 10 laws; the number shape is in 98 patterns); a tax Act's undefined short names ("ICTA", 2009 c.10; other families); a cross-law table naming law and provision in one cell (SI 2022/500, SI 2023/149); words that "become paragraph (a)"; one-law wordings below the triage size (SI 2008/1482 reg.8, SI 2026/392's Table B cells; 2025 c.18 s.70(8)(b) "for “were omitted” substitute" read as a repeal; 2013 c.27 s.25(9)'s places inline after its verb, one change; a revocations line qualified "insofar as …" or naming words, SI 2012/3118, SI 2015/398, one row each); a list mixing definitions and Schedules (2002 c.41 s.66(3)); a bracket inside a table entry's column read under the table's provision ("in paragraph (b)" as s.83(b), 2015 c.20 Sch.11).
  - **Carried to a later version** (Jason 2026-11-28, for the January deadline): the 22 round groups of 10+ changes left at the yield close (NISR 2016/146's "Title | Reference | Extent of amendment" table, 44 changes; ten groups not yet probed, about 200; the rest named). They are this step's open bugs, not known limits, and are fixed in a later version's round, never in another step. The publishable figure is the yield as it stands: 84.8% of the feed's text changes on the round and switched families met by a rule (`yield/feed_yield.py` over a fresh read).
- **Serves:** `law-text-wins` · **Code:** `Reader.law_ref/4` (`:order`), `Reader.Scope` (`bare_paragraph?`, `schedule_lead_in?`, `@schedule_place`, `@paragraph_lead`), `Clauses` (`@group`, `@captioned`, `@meaning_aside`, `@entry_described`, `with_parent_verb/1`), `Targets` (`subsection_anchor/2`, `@again`, `@no_year`), `Clauses.no_entry_names/1`, `Reader.rules/5`, `RepealTable.lead_in_items/1`, `AmendingLaw.Text` (`titled/3`), `AmendingLaw.Doc.ListItems`, `Targets` (`@bracket_range`, `body?/2`), `Clauses` (`words_listed?`, `no_effect_asides/1`), `LawNamed.placed_by/3`, `LawNamed.lead/3`, `AmendingLaw.Locator`, `AmendingLaw.Text.top/1`, `Reader.AmendmentTable`, `Clauses` (`@effect_aside`, `@opening_condition`), `AmendingLaw.ListedPlaces`, `Reader.EuDatedTitle`, `Clauses` (`places_lead/2`, `quote_item/2`, `definition_item/2`), `LawNamed.scoped/4` (`others_only?`), `Scope` (`told_apart?`), `RepealTable` (`as_sections/2`), `ProvisionTable` (`sibling/2`), `DefinedTerms` (`law?/1`, `@plain`, `unchaptered/1`), `ListedPlaces` (`each_place/1`, `law_items`, `that_law`), `RepealTable` (`listed/1`, `no_schedule_tail`), `Clauses` (`in_title?`, `no_subject`, `@provision_ref`, `@entry_named`), `Scope` (`told_apart?`, `laws_listed`), `LawNamed` (`uncaptioned`, `norm/1`, `clause_numbers`), `DefinedTerms` (`@naming_bracket`, `@thing_under`) · **Test:** `amendment/reader/environmental_protection_forms_test.exs`, `amendment/reader/amending_schedules_test.exs`, `amending_law/locator_test.exs`, `amendment/reader/parked_forms_test.exs`, `amendment/reader/fire_and_ohs_forms_test.exs`, `amendment/reader/yield_forms_test.exs` · **Origin:** Environmental Protection: Amending-law reader (2026-11-10); Fire and OH&S: Amending-law reader (2026-11-15); Amending-law reader: amending Schedules (2026-11-27); Amending-law reader: yield (2026-11-27)

### `commencement-and-level-forms-of-an-amending-provision`
A commencement naming what an amendment inserts changes nothing. Words stay words however legislation.gov.uk marks them.
- **The forms** (Environmental Protection: Amending-law reader, Decision 1 and Decision 2):
  - Under a parent lead-in "the following regulations come into force …—", "regulation 6, insofar as new regulation 3(1)(a) … to be inserted" gives no rule. A definition's "the day when this section comes into force" and "the coming into force of this paragraph" are not commencements.
  - "in the appropriate place insert— <definition>" is words.
  - A quote marked as an inline amendment leaves an empty slot ("omit <quote>,", "after <quote> insert <quote>.") and is words, unless a provision named is what goes.
  - "the amount of £25 … substituted the amount of £50" is words.
  - "the definition of “X” shall be deleted and the following substituted / replaced with the following definition—" is one substitution (SI 1996/1592, SI 1997/2776).
- **Serves:** `law-text-wins` · **Code:** `Reader` (`no_change?/1`, `@commencing`), `Clauses.operation/1` (`words_inserted?`, `inline_words?`), `AmendingLaw.Operation` (`words?`) · **Test:** `environmental_protection_forms_test.exs` · **Origin:** Environmental Protection: Amending-law reader (2026-11-10)

### `repeal-table-rows-follow-their-enactment`
A repeals table that names an enactment in a row of its own gives the rows under it to that enactment, up to the next enactment named. When we don't hold that law, its rows go with it and are never given to another law. The rule holds whichever laws a read is for, all of them or only the law being built. "In full" is the whole section.
- **Example:** the Mines Regulations 2014 (SI 2014/3248) Sch. 3 lists "Mines and Quarries Act 1954", then "Section 19 | In full" and its other sections, then "Mines and Quarries (Tips) Act 1969". These had been read as whole-section repeals of HSWA 1974, the only law held, so 17 HSWA sections were repealed from 2015-04-06.
- **Serves:** `binds-on-date`, `law-text-wins` · **Code:** `Amendment.Reader.RepealTable.rows/2` (`named_rows/3`, `row_kind/1`), `Reader.ProvisionTable` (`@whole`) · **Test:** `repeal_table_test` "a row naming an enactment takes the rows under it …" · **Origin:** OH&S: Amending-law reader repair (2026-11-07), found by Maritime Safety: Switch-over's checked rows

---

## 10. Made, not yet in force

### `made-before-start-is-prospective`
A provision its own law commences exists from the law's making and is prospective until its start. This applies only where nothing else dates the provision. An amendment inserting words in it on the start day does not date it: only an insertion of the provision does.
- **Example:** SI 2017/469 art.1(1) and art.11. Words inserted on the start day: SI 1993/3138 reg.81 by SI 1994/541.
- **Serves:** `binds-on-date` · **Code:** `Label.Made.from/5`; `LabelRules` (`:no_made_period`) · **Test:** `label_made_test` (including "an insertion of words on the start day doesn't date the provision"); `label_rules_test` · **Origin:** LR-39; Jason 2026-10-31 ("add it"), `cv-06-switch-over`; the words case `maritime-safety-label-fold` (2026-11-06)
- **Own clause:** legislation.gov.uk's record of the law's own commencement (the law itself, no order) counts as its own clause and keeps the made period (WSI 2010/1821, SI 2025/1218: 232 rows; Jason 2026-11-11, Environmental Protection: Label fold, Decision 2; `Label.Made.own_clause?/2`).
- **Through its parts:** a provision commenced through its parts (a `parts:` record, which names no law) keeps the made period when every part commenced that day is its own law's (SI 1992/3004 reg.27, NISR 2006/1 reg.6: 24 rows; Jason 2026-11-30, Waste, Water and Climate: Label fold, Decision 3 (a); `Label.Made.own_parts?/3`).

### `law-commenced-by-order-begins-at-making`
A law with no start held but commenced by an order begins at its making, prospective, when a dated commencement follows. Otherwise its start stays unknown.
- **Examples:**
  - NISI 1997/1774 was made 1997-07-22 and commenced by SR 1998/235.
  - NISI 1998/2795's start stays unknown: its order is not held.
- **Serves:** `binds-on-date`, `unknown-over-guess` · **Code:** `Label.Made.by_order/2` · **Test:** `label_made_test` "from its making, prospective, when a dated commencement follows" · **Origin:** `cv-06-switch-over` (batch 2, 2026-11-01)

### `eu-law-has-no-made-period`
EU law gets no made period. Its start is unknown before its first dated change.
- **Example:** REACH and CLP.
- **Serves:** `unknown-over-guess` · **Code:** `Label.Made.by_order/2` (`UK_eu…`); `LabelRules` (`eu`) · **Test:** `label_made_test` (REACH stays undated) · **Origin:** `cv-06-switch-over` (2026-10-31)

---

## 11. Known limits and gaps

### `gap-is-not-wrong`
A value no source claims is a gap. It is published by cause, and never counted as wrong.
- **Example:** `commenced_by` for an EU amender.
- **Serves:** `unknown-over-guess` · **Code:** the check tools and quality statements (the `evidence-check` skill prompt) · **Test:** none in code · **Origin:** Jason 2026-10-29, `cv-s08-evidence`

### `a-law-legislation-gov-uk-does-not-have-is-absent`
Where a note cites an Act that legislation.gov.uk does not have, and its body is a stored 404, the Act's order list is absent with a reason, never a failure. The change stays credited to the law the note names, as the note states it.
- **Example:** the Road Traffic Act 1988's note on s.91 ("Words in s. 91 substituted (27.2.2007)", commentary c19274941) cites the Road Safety Act 2006 as "2006 c.91". Its 113 other citations of that Act give c.49, the right chapter, and there is no 2006 c.91.
- **Below the triage size:** it is one law, and the error is legislation.gov.uk's own (`rabbit-hole triage`).
- **Serves:** `coverage-from-lgu`, `unknown-over-guess` · **Code:** `Sources.order_list_status/2`, `Sources.Held.status/2` · **Test:** `sources_test` "an Act legislation.gov.uk doesn't have has no order list (absent)" · **Origin:** Jason 2026-12-04, Round 4: Sources (known limit)

### `sources-known-limits-round-4`
Five parked Sources items are known limits (Jason 2026-12-05, Round 4: Sources). None of them reaches QQ's gate except the Northern Ireland orders, and none can be fixed from our side until the text exists to fetch, or a round needs it.
- **A repeal made by a later consolidation that is not held.** The Factories Act 1937 s.108(1)(a) was repealed by the Factories Act 1961 on 1962-04-01, but the 1961 Act's Seventh Schedule is itself repealed, and its revised text holds only dots. The row stays in force until the made text is held (extended golden).
- **Repealing schedules held only as PDF** (6 laws), or in forms we don't read (27 rows; 39 rows in all). Their rows hold no repeal. The gate counts them as absent: legislation.gov.uk has no XML for them (SI 1995/2586, confirmed at the fetch).
- **The Schedules of the Corporation Tax Act 2010 (2010 c.4)** are not held, so its Sch.1 gives no rule (186 changes). They are not in QQ's needs, and are fetched when a round needs them.
- **The Schedules of SI 2019/473** (the Environment and Wildlife (Legislative Functions) (EU Exit) Regulations, amending Regulation (EC) 1013/2006) are not held. Not in QQ's needs; the same rule applies.
- **Northern Ireland orders whose commencing orders aren't held** (NISI 1999/662, 1997/2778, 1994/1896, 1978/1049, 1981/158, 1997/2777 and 2006/3336; 239 rows). They have no law start, so each row begins at its first dated change. Two of them amend QQ's laws, so their dates stay unknown, a gap (`gap-is-not-wrong`).
- **Serves:** `unknown-over-guess`, `coverage-from-lgu` · **Code:** `Sources.needs/2` (absent needs), `mix lat.sources` · **Test:** the sources gate · **Origin:** Jason 2026-12-05, Round 4: Sources (the Round 4 rule: every parked item closed in the step, by a fix or a known limit)

### `known-limits-keep-the-old-label`
The named missing-repeal rows and the named date gaps keep the old register's label. Every other OH&S row, including the 47 known checked rows, takes the new one.
- **Example:** Factories Act 1961 s.8 keeps "repealed" (by the PDF-only SI 1977/746).
- **Serves:** `binds-on-date`, `fix-where-owned` · **Code:** `KnownLimits.sids/0`; `LabelSwitch.merge_kept/3` · **Test:** `label_switch_test` · **Origin:** Jason 2026-11-02, `cv-06-switch-over` (see open decision 5)

| Limit | Rows (OH&S) | What the label does | Listed in | Origin |
|---|---|---|---|---|
| Schedules are not parsed into LAT | 1,704 of 6,568 feed effects target a schedule we don't hold | No label on schedule provisions | `cv-00-meta` "Known limits" | Jason 2026-10-22 |
| Repeals no reader holds (PDF-only schedules, forms not read) | 39 | Old label kept | `backend/data/reports/change-vocabulary/cv-06a-known-limits.md` | Jason 2026-10-31 / 2026-11-02 |
| Date gaps: amending law's commencement not held | 7 | Old label kept | `backend/data/reports/change-vocabulary/cv-06-date-gaps.md` | Jason 2026-11-01 / 2026-11-02 |
| Checked rows judged wrong, fix owned by an earlier step | 47 | New label, flagged `known` | `backend/test/fixtures/change_vocabulary/switch_checked.json`; `cv-06b-routed-fixes` | Jason 2026-11-02 / 2026-11-03 |
| Insertions only legacy markup claims | 32 | Start not moved; listed apart | `mix lat.label_rules` (`legacy_unconfirmed`) | `cv-06-switch-over`, 2026-11-01 |
| EU directives after 2020-12-31 (Windsor) | 15 directives | No rule; Directive 90/269 Art 8b(1) held out of golden | `cv-s09-label-fold` bugs | Jason 2026-10-30 |
| ~~EU law gets no change from its amending SIs' own text~~ (fixed: Amending-law reader: EU article naming, 2026-11-27; written at the round's Settle) | 5 checked rows | Feed and markup only until the write | `cv-06b-routed-fixes` bug 1 | 2026-11-02 |
| EU Articles held without their paragraphs (Regulation 2019/631, 1272/2008 Art 42, 2005/111 Art 33 …): a whole paragraph's change has no row | 27 EU rules, 6 EU laws | No change from the law's text (words fall to the Article) | `eu-paragraphs-not-parsed`, LAT parser | 2026-11-27 |
| EU one-provision readings below the triage size: a disambiguated row (`article-36-3n1` named `art.Article 36(3n1)`), a definitions Article numbered (1)(N) by the parse, a quote's nesting under a point | 34 EU rules | No change from the law's text | `2026-11-27-amending-law-reader-eu-article-naming` | 2026-11-27 |
| Amending-Schedule readings below the triage size: a quote whose number is in its own text (asc 2026/7 Sch.2 para.89(b), 90(b): 2 rules), an amendments table row placed coarse (SI 2013/1644 on RTA 1988 s.118, 3; SI 2008/960 on 1995 c.15 s.1(2A), 1) | 6 changes, 3 laws | No change from the law's text | `2026-11-27-amending-law-reader-amending-schedules` | 2026-11-27 |
| An amender revoked or withdrawn before it took effect is still credited | 2+ (NISR 1999/90 reg.2(1), 2003/34 reg.7(12)) | Credited | `cv-06b-routed-fixes` | 2026-11-02 |
| Commencement orders not held or PDF-only (HSWA orders Nos. 2–6; about 756 listed orders) | many | `in_force_from` empty or a later order's date | `cv-s04-commencement-reader` | Jason 2026-10-23 |
| Amending laws' schedules not held | CLP-wide; HSWA s.28(9) | Missed insertions | `cv-s09-label-fold` bugs | 2026-10-30 |
| Headings and signature blocks not folded | e.g. HSWA 1974 7 of 1,035 rows | Old periods only | `cv-05-consumers` | 2026-10-31 |
| Application to cases (scope) not read | 61 laws | Not territory; handed to fractalaw | `application-scope-handoff` | Jason 2026-10-27 |
| A laid-relative commencement ("on the 22nd day after the day on which these Regulations are laid": SI 2018/1221 reg.2) | Maritime Safety: 2 changes | Undated (`no_text_rules`) | `2026-11-05-maritime-safety-commencement-reader` Decision 1 (C) | Jason 2026-11-05 |
| A tax Act's year of effect ("has effect in relation to tax for the year 1992-93 …": TCGA 1992 s.289(1)) | Maritime Safety: 17 changes | Dated by Royal Assent (1992-03-06) | same, Decision 1 (D) | Jason 2026-11-05 |
| A legislation.gov.uk note pointer with note words in it ("s.26(5)(6)(subst.1982 c 36 s 39(2)") | Maritime Safety: 1 change | Falls to the law's by-order rule | same, Decision 1 (F) | Jason 2026-11-05 |
| One-law commencement wordings: a form found in one law (or its NI twin) below the triage size, named in the leftovers check rather than chased — a sector-only deferral (SI 2005/1643, NISR 2006/1 reg.15(3)), a treaty day notified in the Gazettes (SI 1998/1258), a list with no dash (SI 2002/3153), a bracketed "apart from" (1998 c.8 s.17(1)), and the others listed. Environmental Protection adds five: a day another instrument's start sets (WSI 2006/2797 art.3), an item's bracketed exception (2007 c.28 s.245(2)), an item qualified by its entries (2007 c.28 s.245(4)), an inverted "There shall come into force … sections …" (asp 2001/8 s.81(2)), "The provisions to which this subsection applies …" by order in England and in Wales (2008 c.17 s.325(4)) | Maritime Safety and OH&S: 12 statements; Environmental Protection: 5, under 10 rows | As read (often undated) | `leftovers.json` `known:` statuses ("RULES.md: one-law commencement wordings"); `2026-11-05-commencement-leftovers-reader-misses`; `2026-11-09-environmental-protection-commencement-reader` Decision 1 | plan triage rule, 2026-11-05; Jason 2026-11-09 (Decision 1) |
| One-law extent wordings: a form found in one law below the triage size, named in the extent gate (`withheld.json`) rather than chased. Examples: a qualified list item ("so far as relating to paragraphs 9 and 68 …", 2015 c.20 s.114), "(including paragraph 1, but not the rest, of Schedule 14)" (1999 c.22 s.109), lettered per-subsection extents ("In this section— (a) subsection (1) shall extend …", 2003 c.39 ss.100–101), a subject-matter extent ("To the extent that these Regulations concern the importation of …", SI 2005/1082) | Maritime Safety: 9 laws, 15 changes | No bound (unread withholds) | `withheld.json` `known:` statuses; `2026-11-05-maritime-safety-extent-reader` | plan triage rule, 2026-11-05 |
| Extent statements withheld by design, and one-law extent wordings (Environmental Protection): a qualified Schedule ("Schedule 24 … so far as relating to that Part", EA 1995 s.125(8)); a conditional whole-Act clause placing an enabling section nowhere (Finance Act 1973 s.59(5), 3 SIs); an unnumbered Schedule (SI 2012/2654); extent and application in one statement ("extends to England and Wales and applies to England only", SIs 2019/458, 2019/1517, 2020/1444); a provision with part of it excepted in a list that sets or narrows the extent (`partly-excepted-provision-in-a-widening-list`); three catalogue misreads held `pending:` (TULRCA 1992 s.301 "(apart from section 212A(6)) to Scotland", 1981 c.22 s.97, 1996 c.44 s.14), each at most one change; and 26 more one-law wordings under 10 changes | Environmental Protection: 36 causes, 267 changes | No bound (withheld); the 3 misreads as read | `withheld.json` `known:` statuses; `extent_patterns/expected.json` `pending:`; `2026-11-09-environmental-protection-extent-reader` | Jason 2026-11-09, Decisions 1 and 5 |
| Extent statements withheld by design, and one-law extent wordings (Fire and OH&S): a Part's own extent beside its amendments' same extent (LDEDCA 2009 s.147(1), 2 SIs' powers; the `own` rule kind parked, Decision 3); qualified statements (SI 2014/469 art.3(5)(a); 2013 c.24 s.102(5)(b) "also … so far as Parts 1 and 4 of the [HSWA] extend there"); a conditional same extent (2002 c.30 s.108); changes whose amending provision no source names, in a law whose reading turns on it (CPA 1987, Energy Act 2016); unnumbered-Schedule paragraphs (SI 2004/1822); the Finance Act 1973 s.56 SIs; an enabling Act not in the register (SI 1970/1681); and the one-law wordings under 10 changes | Fire and OH&S and the switched families: 66 causes | No bound (withheld) | `withheld.json` `known:` statuses; `2026-11-14-fire-and-ohs-extent-reader` | Jason 2026-11-15, Decisions 2, 3 and 5 |
| Extent statements withheld by design, and one-law extent wordings (Waste, Water and Climate round): changes whose amending provision no source names (2014 c.21 68, 1992 c.43 54, SI 2018/98 15 with its conditional Northern Ireland extension, and one-law rest); a list-only Act with no default (1992 c.43 s.56: 14; parked `list-only-act-no-default`, 32 Acts, a rule not yet decided); SIs not on legislation.gov.uk (SI 1995/2586, 2000/323); powers-parser one-law wordings (SI 2007/611 an unnumbered Schedule, SI 2013/139 "the following sections of …"); 1980 c.65's other Part statements (19). The Environmental Protection row's three `pending:` misreads (TULRCA 1992 s.301, 1981 c.22 s.97, 1996 c.44 s.14) are read since this round (Decision 3) | the round and the switched families: 42 causes | No bound (withheld) | `withheld.json` `known:` statuses; `2026-11-26-waste-water-and-climate-extent-reader` | Jason 2026-11-26, Decisions 2 and 3 |
| One-law amendment wordings: a form found in one law below the triage size (under 3 changes), named in the amending-law gate (`disagreements.json`) rather than chased. Examples: "At the end of the Regulations insert— SCHEDULE …" read as words on the last regulation (SI 2014/1616); a table's numbers "for the first number in each row substitute" read whole (SI 2022/1269); quoted words "(1B)" read as a place (SI 2018/667); "omit paragraph (a) (<heading>), and the “or” following it" read as words (2015 c.20 s.55(a)); "omit … and substitute" kept as two records (SI 2018/1109); "delete “of” and insert" against the feed's one substitution (SI 2013/1473) | Maritime Safety: 8 wordings, 13 changes | The law's reading kept | `backend/data/reports/amending-reader/maritime-gate-review-1.md` (K1–K8) | 2026-11-06 |
| One-law amendment wordings (Environmental Protection), named in `disagreements.json` rather than chased: an abbreviated law name, "FA 2001", read as SI 2001/4027 (2023 c.30); an aside's places read as targets (SI 2008/1482 reg.8); a quote "6A" after "section 6(6)" read as sections (asc 2026/4 s.37); a quote of a regulation's body (NISR 2015/231); two laws in one sentence (1991 c.26 s.2(6)); "Omit Schedules 2A and 2B" read as s.75 (SI 2011/988); a list of places read in part (WSI 2013/755 Sch.5 para 40); Schedule captions naming regulations (SSI 2009/221 reg.2(16)); "any surviving reference to £25 is hereby repealed" (WSI 2004/909); an inline quote after "paragraph (3)(a)" (NIA 2016/13); the adjective "inserted" read as the operation (SI 2025/82) | Environmental Protection: 11 wordings, about 25 changes | The law's reading kept | `backend/data/reports/amending-reader/environmental-protection-gate-review-1.md` (EP-K2–K14) | 2026-11-10 |
| One-law amendment wordings (Fire and OH&S), named in `disagreements.json` rather than chased. FO-K1: a quote restating its regulation's number, "For regulation 3(1) there shall be substituted— 3 (1) …", read as reg.3(3)(1) (NISR 2007/165; EP-K6's class, now two laws). FO-K2: a parent's words after its list place its items on reg.2(4)(b) (SI 2005/3117 Sch.9 para.5). FO-K3, level wordings: "omit paragraphs (3) and (4) and the words from …" read as words (SI 2005/1082); an inline quote stripped from "in subsection (6), “metropolitan” shall be omitted" (SI 1975/1636); "insert into the relevant place" (SI 2012/2400) and "At the start of paragraph (1) insert" (SI 2015/398) read as provisions; the law's own quote mark "”2007”" (asc 2021/1); a repeals table's "“and” after paragraph (b)" (2008 c.32); words to the end of (a) quoted as (a) (SI 2026/185); a Table's paragraph read as s.1 (1974 c.36) | Fire and OH&S: 9 wordings, about 18 changes | The law's reading kept | `backend/data/reports/amending-reader/fire-and-ohs-gate-review-1.md` (K1–K3) | 2026-11-15 |
| One-law amendment wordings (Waste, Water and Climate, the Settle), named in `disagreements.json` rather than chased: "Before Schedule A1 insert—" read as s.1(1) (2026 c.23 Sch.25 para.4(2), 5); "In each of Articles 39(5)(a) and 40(3)(a)" giving the second place the first's number (SI 2023/1267, 2); "In paragraphs (b) and (c)" placed under both s.96(6) and (7) (2007 c.15 Sch.10 para.26, 3); a deletion in regulation 6(1) also placed on reg.7(1) (SI 1994/1386 reg.3, 5); "in regulation 2 (Interpretation), in paragraph (1)(b)" items crossed (NISR 2020/330 reg.12(3), 7); a two-letter Article "Article 3za" read as Articles 1–6 (SI 2025/100 art.14, 7); "Regulation (EC) No" read as a place "(EC)" (2); REACH Article 3's definition rows hold no CLML id (136 of 1,322), so a words change read right on 3(11), (13), (14) or 3(20)(b), (c) is lifted to Article 3 by the vocabulary's held set (SI 2019/758 Sch.1 para.4(6), (9), 3; the rows' ids are the LAT parse's) | Waste, Water and Climate: 8 wordings, about 34 changes | The law's reading kept | `backend/data/reports/amending-reader/wwc/review-settle.md` | 2026-11-28 |
| One-law merge forms below triage, named in the merge gate (`merges.json`): an EU consolidation marker with no cited law joined into a UK SI's change on the same Article (SI 2019/270, EU 2009/391 Art 6(1)); legislation.gov.uk's markup carrying effect ids its feed doesn't hold, so with the law's start misread each pair stays apart (SI 2018/1221 reg.3(2)(e), (j)); legislation.gov.uk's markup reaching a row its feed doesn't name (SI 2004/2883 reg.2(6) on reg.7C) | Maritime Safety: 3 forms, 6 changes | Merged as read | `backend/data/reports/merge/maritime-gate-review-1.md` | 2026-11-06 |
| Merge forms below triage (Environmental Protection and OH&S), named in the merge gate (`merges.json`), each record kept visible: one event in two id-less records, the law's text and legacy markup, with no feed effect (the merge joins an id-less record only to one with an id: 1999 c.29 s.367(3), (5)); the feed naming the operative provision ("the Schedule has effect") while the law's text or markup names the Schedule — unrelated provisions, so left apart (SI 2023/149 reg.2(1) on EPA s.33(8)(a); SI 1996/3022 reg.2 on the Factories Act s.68); two law-text records for one feed effect, the second left apart (NISR 2017/86 reg.20(a)(ii)); legislation.gov.uk's own ids: markup effect ids its feed doesn't place (SI 1999/3206 reg.4(e), wsi 2013/755 Sch.4 para.94(2), SI 1995/2036 Sch.3), an affecting provision named "s.73" for reg.73 (SI 2005/894), an alias joining a later law's "amendment to earlier affecting provision" with a commencement id (SI 1995/2038 reg.6(8)); an "in each place" words change kept on the parent (NISR 2010/160 reg.28 by NISR 2019/6) | 3 + 2 + 1 changes (Decision 1); legislation.gov.uk's ids 5; in each place 1 | Both records kept apart, as read | `backend/data/reports/merge/environmental-protection-gate-review-1.md`, `ohs-gate-review-2026-11-10.md` | Jason 2026-11-10, Environmental Protection: Merge (Decision 1) |
| Merge forms below triage (Fire and OH&S), named in the merge gate (`merges.json`), each record kept visible. Several partners for one record: a repeals Schedule naming a section that the feed records per paragraph (SI 2005/1082 Sch.6; NISR 2006/425 s.83; 2008 c.32 Sch.6), and two legacy notes on one place. One feed effect for several items, where the second law-text record joins only where the feed names it apart, with no snowball (SI 2000/3097 reg.2(b)(i)–(iii)). Unrelated provisions: the feed naming reg.6(3) where the law's text has reg.6(4) (SI 2023/861), and a note citing Sch.5 para.45 where the law's text has Sch.4 para.41(b) (1984 c.12). No tie-break between a maker's own effect and its made record (SI 2014/1638 reg.68(1), by SI 2019/696 Sch.16 para.27(b): Decision 3) | 1 to 3 changes each | Kept apart, as read | `backend/data/reports/merge/fire-and-ohs-gate-review-1.md` | Fire and OH&S: Merge (2026-11-15) |
| Merge forms below triage (Waste, Water and Climate), named in the merge gate (`merges.json`), each record kept visible: a legacy note's 'Sch. Pt. IV {para. 4(2)(e)}' read without its braced paragraph (SSI 2006/181, 10 notes; Markup reader `note-braced-paragraph-dropped`); a record left apart in the build's join order though the exact name is held (NISR 2011/127 reg.45(2)(b); 2003 c.37 s.42(3)(a): Merge `exact-name-build-order`); art./reg. naming on one row (NISI 2006/3336 art.291(6)); SI 2025/1129 on SI 2013/1675's n1 twin rows | 1 to 10 changes each | Kept apart, as read | `backend/data/reports/merge/wwc-gate-review-1.md` | Waste, Water and Climate: Merge (2026-11-29) |
| One-change evidence forms below triage, named in the evidence gate (`evidence.json`): one change repealed by two provisions of one law commenced on different days, the table taking the first commencement claim not the earlier (2003 c.20 s.112(8) and Sch.8 on MSA 1995 s.311); a cross-heading's insertion read as words from the markup where the feed's provision is right (SI 2006/1244 on MSA 1995 h.162); legislation.gov.uk's markup wrapping a paragraph's number on a sentence's substitution, so the whole paragraph is chosen (SI 2019/270 reg.3(8)(b) on EU 2009/391 Art 8(1)) | Maritime Safety: 3 changes | Chosen as the table orders | `backend/data/reports/evidence/maritime-gate-review-1.md` | 2026-11-06 |
| Evidence forms from legislation.gov.uk's own records (Environmental Protection, OH&S, Maritime Safety), named in the evidence gate (`evidence.json`): a note citing a Welsh SI by its UK S.I. number (Citation URI `uksi/2011/971`, "S.I. 2011/971") where the feed has `wsi/2011/971`, one law under two names, so a `by` disagreement is reported though the feed's name is chosen and right (Decision 2: laws are never matched by year and number alone); the feed dating an amendment at the amended law's own later start (SSI 2025/28 on SSI 2024/269; SI 2025/369 on SI 2025/278), the law's date chosen; a feed year slip (SI 1996/1592: 2006 for 1996) and other later feed dates (SI 1996/2092 reg.21(8); SI 2025/514's day count); a substitution worded "for X insert Y" (SI 2015/1637 Sch. para 3(a)) and the feed's Type error where the law's text holds no claim (SI 2019/758 Sch.1 para 95(3)(d) on REACH Art 138(1)), the feed's inserted chosen; two orders commencing one provision on one day for two territories, commenced_by holding one (2003 c.38: SI 2004/690 and WSI 2004/999) | Welsh SI citations 29 changes in 5 laws; later amended-law starts 11; feed dates 4; operation 2; two orders 2 | Chosen as the table orders; the conflict kept visible | `backend/data/reports/evidence/environmental-protection-gate-review-1.md` | Jason 2026-11-11, Environmental Protection: Evidence (Decisions 1–3) |
| Evidence forms below triage (Fire and OH&S), named in the evidence gate (`evidence.json`): a legacy markup record of another law (its note cites SR 2000/93) joined to the feed's "words substituted", its provision level taken where the feed's words is right (NISR 2015/325 on apni 1929/13 s.24A(a)); a Chapter heading "substituted for s.45 cross-heading" that the markup wraps whole (asp 2012/8 on FSA 2005 Pt 2 Ch 8C); one note for two laws by territory, "added (E.W.) by S.I. 2013/602 … (S.) by asp 8" (2004 c.21 s.35(6)) | 1 change each (3 for the note) | Level as chosen; `by` the feed's (right) | `fire-and-ohs-gate-review-1.md` | Jason 2026-11-15, Fire and OH&S: Evidence, Decision 3 |
| Label forms below triage (Environmental Protection), named in `labels.json`: SI 2025/1218's clause "18 months after the day on which they are made" gives 2027-05-18 while legislation.gov.uk's own record gives 2027-05-19, so the row reads prospective for the day; SSI 2025/165 reg.9's clause stage "subject to paragraph (5)" left on the general start; HSWA s.78's stored row extent E+W+S+NI where C11 gives E+W+S, so NI reads in force after the 2006 repeals (golden passes on its own extent) | 14 + 1 + 3 rows | As the fold reads them | `test/fixtures/label/labels.json`; the session | Jason 2026-11-11, Environmental Protection: Label fold |
| Label forms below triage (Fire and OH&S), named in `labels.json`, or held as the convention's cost. A made period is dropped where an order commencing the row after its start reaches it (`Label.Made.dated_otherwise?/3`): asp 2012/8 ss.101, 113, 117, 122, partly in force from 2012-08-08 by s.129(1), wholly from 2013-04-01 by SSI 2013/51. A staged words change's later stages are not shown (`stages-fold-as-commencements`): 2013 c.32's words in HSWA s.11(4)(a), s.18(7), s.27(1)(b), s.28(4)[S], s.44(7)(b), dated 2014-03-10, not 2014-04-01 | 9 rows (asp 2012/8); 34 HSWA rows | No made period; dated from the first stage | `backend/data/reports/label/fire-and-ohs-label-review-1.md`; the session | Jason 2026-11-15/16, Fire and OH&S: Label fold, Decisions 1 (a) and 6 (a) |
| One-row label forms below triage, named in the label gate (`labels.json`): an undated whole repeal beside a dated one reads repealed from the start (MSA 1970 s.42(1): 1992 c.52 dated, NISI 1995/1980 undated); an amending law's change the law's text alone states left undated while its other changes are dated (SI 1975/2220 reg.2 by SI 1998/929); one subsection's deemed day taken as an amending Act's start (1997 c.28 s.28(5): MSA 1995 s.284(4), s.85(3) dated 1996-09-15) | Maritime Safety: 4 rows | Credited from the start, or dated too early | `test/fixtures/label/labels.json` | 2026-11-06 |
| Feed records that are legislation.gov.uk's own errors, carried as read: HSWA 1974 s.48 "revoked in part" by SI 1996/1513 reg. 13 (`feed-error-hswa-s48`: reg. 13 omits words from SI 1977/500 reg. 3(1); only reg. 11 touches s.48); REACH Art 3(A2) "omitted in earlier amending provision" without "words" (SI 2020/1577 reg. 4(6)(b) omits words); two misnested refs (`section-276-iiia` for s.276(c)(iiia), 2023 c.30; `section-17-1-iiia` for s.17(1)(c)(iiia), 1984 c.60), catalogue patterns held `pending:` | 4 effects | As the feed reads (the misnested refs on the parent) | `feed_patterns/expected.json` `pending:`; `2026-11-13-fire-and-ohs-feed-reader` | Jason 2026-11-13, Fire and OH&S: Feed reader, Decision 1 |
| Markup forms below triage (Fire and OH&S: Markup reader), carried as read: a legacy note's plural citation marks only one piece operative, so its other piece is not an affecting pointer. It is usually the commencement provision ("ss. 57(4), 147(3)", Environment Act 2021). (The "arts. 1, 2" form, where only an instrument's article 1 is marked, is read since 2026-11-19: `amending-pieces-are-the-listed-ones`; EPA s.153(1)(ee) now points at the amending article, not article 1.) EU markup in unnumbered ListItems placed on the Article (Directive 98/24 art.2(b)(i), (b)(iii)). Schedule-part wrapper ids, under schedules not parsed (SI 2008/1597 sch.2.pt.9, pt.11). 62 legacy changes whose note is shared or already a key (`legacy-change-keyed-by-its-note`). A legacy inner Addition round a number that was no insertion (the Countryside (Scotland) Act 1967 s.48A: a 2000 "ceases to have effect" inside the 1981 insertion) takes the outer, earlier insertion's claim off the row, its start unchanged (`later-insertion-is-the-innermost-change`, Decision 2 a) | 0 (EPA, read since 2026-11-19); 4; 0 in the round; 62; about 72 rows | As read | `2026-11-14-fire-and-ohs-markup-reader` | Jason 2026-11-14 (the plan; Decisions 1 a, 2 a) |
| Commencement forms below triage (Waste, Water and Climate: Commencement reader), named rather than chased: a list opening "This regulation, …" read as the whole law, its named sub-provisions finer than a law without LAT rows holds (SI 2018/1251 reg.1(3), SI 2025/418 reg.1(2), bug `this-regulation-list-read-as-rest`, the held SI 2018/1251 example `pending:`); a clause made in force on its first day while the feed stages it with the rest (WSI 2016/359 reg.1, and its English twin SI 2016/359); an order applying "in relation to England only except article 2(d) which extends to Scotland only" (SI 2009/359 art.1(2), the Water Act 2003 s.58(10)); "…, whichever is later" after the items (SI 2020/1265 art.25); the commencing paragraph omitted in the current text (NISR 2011/127 reg.28–31); a Scheme's paragraphs (SI 2000/2911); a regulation tied to another Act's start left with that provision (SI 2006/641 reg.15); "Subject to paragraph (2)" where (2) places only some of the sections (WSI 2004/1488 on the Waste and Emissions Trading Act 2003, s.19 and s.35(c) read partly), and that Act's one order per territory, whose first stage the feed takes from England's order; a Schedule row whose first item's long exception ("Article 280 except, in the application of it …, in so far as it relates to a discharge from a public sewer … (as … defined in Articles 2 and 9(6) of the 1999 Order …)") swallows the rest of its list, so Articles 281–289 read nothing and 290–291 only the later order's date (NISR 2007/194 Sch.1 Pt II, on the Water and Sewerage Services (Northern Ireland) Order 2006; the pattern seen once in the orders catalogue; post-2002, the feed dates them, and the feed comparison shows the difference: Jason 2026-11-23) | SI 2018/1251 and SI 2025/418: 2 laws; the others 1 to 20 rows each | As read (the whole law for the two; otherwise our reading, the feed's date beside it) | `leftovers.json` and `feed_differences.json` `known:` statuses; `2026-11-20-waste-water-and-climate-commencement-reader` | Jason 2026-11-22 |
| Amending laws whose commencement no rule holds (Waste, Water and Climate: Commencement reader, Decision 19 (2)): an amendment to a round law by a law whose own clause is unread because its made text isn't stored, and that the feed doesn't date (mostly before 2002), is left undated (`undated: rules_not_held`). These laws are one hop away and date only the amendment, never our law's own commencement, so their made bodies aren't fetched | 450 changes (96 text changes) from 112 amending laws, 93 of them before 2002; 36 more changes name no amending law; 1996 c.61 (87) and SI 2019/123 (19) are the largest | Undated (the gap-filler's `rules_not_held`) | the round check's gap-filler (`lat.commencement_check`); `2026-11-20-waste-water-and-climate-commencement-reader` | Jason 2026-11-22 |
| An SI's introduction with no powers clause on legislation.gov.uk (the designation or draft-approval recital only, or no preamble: SI 2011/1043, 1999/1820, 1977/445) | Maritime Safety: 3 changes | No bound from powers | `withheld.json` | 2026-11-05 |
| Sources needs legislation.gov.uk does not meet: asp 2002/5's introduction states no Royal Assent date (empty `DateText`, no `EnactmentDate`); SI 2006/475 has no XML (its body a stored 404, counted absent); NISR 1993/452 has no provisions upstream (`NumberOfProvisions` 0) | 1 law each; SI 2006/475 2 changes (Occupational) | Absent, not failing; no Royal Assent date, no bound from the text | the session | Waste, Water and Climate: Sources, 2026-11-18 |
| legislation.gov.uk's feed children split a small pair straight after a number both ways ("art. 33(a)(b)": 135 as siblings, 133 nested), so no rule matches both; read as siblings | 136 effects store-wide, 41 in the five families (mostly the Highways Act 1980 and the Sewerage (Scotland) Act 1968) | The affecting pointer names both | `2026-11-18-waste-water-and-climate-feed-reader` Fix 5 | 2026-11-19 |
| An enabling Act not on legislation.gov.uk (stored as a 404: the Merchant Shipping (Registration, etc.) Act 1993, repealed 1996) | Maritime Safety: SI 1994/541, 24 changes | No bound from powers | `withheld.json` | 2026-11-05 |
| Provisions named by power or as Schedule entries, not by number ("so much of any provision of this Act as authorises the making of any order": ICTA 1988 s.843(3), SSCBA 1992 s.289(2); Schedule entries, SI 2003/835) | 3 statements | Undated by the clause | same | 2026-11-05 |
| Commencement forms below triage (Fire and OH&S: Commencement reader), named in `leftovers.json` or parked: a start staged by the cases it applies to, read at its first date (SI 1988/1729 reg.1(1)(a): 1989 for most mines, 1994 for existing miscellaneous mines; 8 changes); "This section has effect from" (LGA 1985 s.84(3), not in the round); an event day (SI 2017/720 reg.2(2), "when the installation arrives"); "This Act except … on the transfer date" unread (1971 c.10 s.40(2)); a purpose-limited date read as the whole start (SI 2006/1244 reg.1(4), 93 Maritime labels, parked with Maritime's next pass) | Fire and OH&S: 8 changes; Maritime Safety: 93 | The first date, or undated | `leftovers.json`; the session | 2026-11-14 |

---

## 12. Store and build

### `earlier-families-rebuild-once-per-round`
During a step, gates and checks run on the family's own laws (`--family`, `--laws`). The families switched before it are brought up to date once per fix round, with `mix lat.vocabulary --build --stale`, before that round's regression gates. They are never rebuilt after each edit. The walk rebuilds only the stage an edit can change. A fold-only edit re-folds labels and rebuilds no change. A reader edit rebuilds every built law's changes, but folds labels again only where the output digest moved.
- **Example:** after the split (#194), one walk rebuilt 285 laws in 198 s and re-folded 266 switched laws in 95 s. Every change digest and timeline was byte-equal, and `lat.stale --strict --switched` gave 0. The Maritime switch-over had paid four full rebuilds in one step.
- **Serves:** `binds-on-date` · **Code:** `StaleStages`, `lat.vocabulary --build --stale`, `ChangeVocabulary.Version`, `FoldVersion` · **Test:** `architecture/stage_split_test.exs`, `stale_stages_test.exs` · **Origin:** stage versions #194 (scaling review item 1, Jason 2026-11-07)

### `stamps-hash-the-code-not-the-text`
Every LAT Change Pipeline stamp (the build, the fold, the readers' and catalogues') hashes each file it reaches by the code it compiles: docs, specs, types, comments and layout never move it. Reach stays exact at file level (the architecture reach tests). A data list the code reads at run time (a family's known limits) is data, never a code edit, so registering one moves no stamp: its laws' own fold inputs carry it. The LAT parser's and the register's stamps keep every byte.
- **Example:** a type-only edit in `law_start.ex` staled every build; registering Waste, Water and Climate's known-limits list refolded all 527 switched laws; a doc edit to the shared `amending_law/doc.ex` staled every commencement and extent read.
- **Serves:** `binds-on-date` (a round in hours) · **Code:** `SourceVersion` (`hash: :code`, `code/1`), `KnownLimits.files/0` · **Test:** `source_version_test` "code/1", `known_limits_files_test`, `architecture/version_coverage_test.exs` · **Origin:** Waste, Water and Climate retrospective, Decision 2 (#218); code hash for every pipeline stamp, Jason 2026-12-02

### `stamps-move-on-the-code-their-stage-runs`
A pipeline stamp moves only when a function its stage runs changes, or a dependency it names. Each of the 16 pipeline stamps (`hash: :reach`) names its entry files: the files its reach test starts from. Its digest covers the functions reachable from those files' public functions within its own file list, read from the compiled code (imports, defaults, structs and compile-time attributes come resolved), plus its data files and named lock entries. `files/0` stays at module level, so the architecture reach tests are unchanged.
- **Rules:**
  - A module named as a value (a callback module) reaches its public functions.
  - A call whose module or function is not literal falls back to the whole list. There are none today; `StampReachTest` holds that.
  - The Elixir and OTP versions are in every reach digest, so a toolchain bump moves every reach stamp: that is a real change.
  - A fix in a function a stage runs still costs one re-run of that stage. A re-run that finds its output unchanged stops the chain (readings unchanged keep `read_at`; builds unchanged keep their digest).
  - `ParserVersion` names `sweet_xml` and `jason`, never all of `mix.lock`.
  - A change of stamp method is translated once by `mix lat.restamp`, and only where a stored value provably names the same code. Already-stale values stay stale.
- **Example:** `Store.counts/0`, used only by the label switch, staled all 1,250 builds (#219); the build stamp no longer reaches it. The Ash and Ecto bump staled 1,442 parses; 1,081 were translated back.
- **Serves:** `binds-on-date` (a round in hours) · **Code:** `SourceVersion` (`hash: :reach`, `reach_version/1`), `SourceVersion.Reach`, `Restamp`, `mix lat.stamps --reach`, `mix lat.restamp` · **Test:** `source_version/reach_test.exs`, `architecture/stamp_reach_test.exs`, `restamp_test.exs`, `parser_version_test.exs` · **Origin:** stamp reach by function, Jason 2026-12-04 (Round 4 readiness)

## Convention letters in code comments

Code comments and the golden file still cite the 2026-10 convention letters. Here they are by rule name:

| Letter | Rule |
|---|---|
| C1, C12 | `one-territory-repeal-narrows` |
| C2 | `repeal-everywhere-is-repealed-nowhere` |
| C3 | `versions-share-history`, `versions-split-when-texts-part` |
| C4 | `renumbering-opens-a-period` |
| C5 | `changed-by-all-lists-the-makers`, `earlier-amendment-credited` |
| C6, C11 | `law-text-sets-territory` |
| C7 | `removal-in-part-is-partial-only-if-kept` |
| C8 | `windsor-changes-reach-gb-only` |
| C9 | `child-change-never-reaches-parent` |
| C10 | `no-royal-assent-for-acts-by-order` |
| C13 | `commencement-for-one-territory` |
| C14 | `insertion-takes-inserting-territory` |
| D1 | `in-force-from-current-text`, `commencement-opens-a-version` |
| D3 | `saving-makes-repealed-saved` |
| rule 9 | `modification-is-not-a-change` |

---

## Open decisions

Each item gives the rulings with their dates, what the code does now, the aim at stake, and a recommendation. Answer by number (keep, change or a different option).

### 1. What `changed_by` means — DECIDED 2026-11-06
- **Decided:** Jason 2026-11-06 (Maritime Safety: Labels side by side, Decision 1, A): the principal maker, then the latest made; see `changed-by-one-law-for-compliance`. The note below is kept as the record.
- **Rulings:**
  - 2026-10-13 (D1): the laws that made the current text. A commencement is a version, and its law is credited.
  - 2026-10-21: golden normalised to D1, so the commencing order is in `changed_by` (HSWA s.78 had [], 2021 c.30 s.8 had SI 2022/48: applied unevenly).
  - 2026-10-30: `commenced_by` split off, so `changed_by` holds the text's makers only.
  - 2026-10-31 (`cv-05`): one law kept for compliance, "the last listed".
  - 2026-10-31 (`cv-06`): "the law that made the text, else the law that commenced it — the old labels' meaning".
- **Code:**
  - `LabelPeriods` writes `List.last(changed_by_all) || List.last(commenced_by)`.
  - The list is sorted by name, so with several makers the choice is alphabetical. SI 2000/1043 reg.11(3) gets WSI 2005/1806, and REACH Art 127E gets SI 2019/858, the amender of the amender.
  - On repeal periods it is the repealer.
- **Aim:** `binds-on-date`.
- **Recommendation:**
  - Keep the 2026-10-31 meaning: the text's maker, else the commencer.
  - Choose among several makers deliberately: the maker of the latest dated change, and never an earlier-amendment credit.
  - State that a repealed period names the repealer.
  - Compliance should read `changed_by_all` for the full answer.

### 2. A repealed row's territory: "nowhere" or empty
- **Rulings:**
  - 2026-10-21 (convention C2): territory has an explicit "nowhere", distinct from empty = unknown.
  - 2026-10-31: "keep the table's rule": a repealed period's territory is empty, and `in_force_from` is the repeal's day.
- **Code:** the fold makes "nowhere"; `LabelPeriods` writes empty (and keeps "nowhere" with any other status).
- **Serves:** `unknown-over-guess` (empty already means unknown) vs `binds-on-date`.
- **Recommendation:** write "nowhere" for repealed periods once compliance can read it. Until then the status already says "repealed", so keep the table's rule for v0.1 and record it as a known difference.

### 3. Notes: pointers, or a source of facts?
- **Rulings:**
  - 2026-10-09, 2026-10-12, 2026-10-15: never a fact from a note, "for any field, ever".
  - 2026-10-21: notes are never claims.
  - 2026-10-22: the note as a pointer for identity ("decision - yes").
  - 2026-10-22: notes point to where to read a date ("Use Notes as pointers when we have a gap").
  - 2026-10-28: the note's structured citation as the last fallback for `by`, "the one named exception".
- **Code:**
  - Identity and date pointers are in use (`Merge.Partner`, `Readers.NoteDate`); dates found this way are tiered derived.
  - `Evidence` takes `by` from `{:markup, :cited}` for 1,295 changes.
- **Serves:** `law-text-wins`, `unknown-over-guess` vs `coverage-from-lgu`.
- **Recommendation:**
  - Restate the rule as "notes point; they never decide": pointers to identity and to where to read are kept.
  - Keep the `by` exception only as a pointer to the law to read. Once that law's text or the feed confirms the law, it is no longer an exception.
  - Until then, show it as derived and count it in the quality statement.

### 4. Undated changes on a dated start
- **Rulings:**
  - 2026-10-30, J5: "We do need a date, cannot have 1995 text as never in force": credit it, and find the date.
  - 2026-10-30, batch 7: an undated substitution whose order is not held keeps `in_force_from` empty until the order is held.
  - 2026-10-30, round 10: an undated change after a dated start is upstream; the reader must attach the amending law's date.
  - 2026-10-30, H7: on a dated start, an undated words change "stays a gap".
  - 2026-11-01: date it at the "amending law's first start".
  - 2026-11-01: "Named gap".
- **Code:**
  - Undated whole substitutions empty `in_force_from`.
  - Undated words changes on a dated start are dropped silently (`fold-uses-dated-changes`; 2,048 rows were reached by one at 2026-10-29).
  - `AmenderStart` dates some changes at a lower bound.
  - 7 rows are named gaps on their old label.
- **Serves:** `unknown-over-guess`, `binds-on-date`.
- **Recommendation:**
  - One rule: find the date from the law (`NoteDate`, then the amending law's commencement).
  - If none is found, the period shows "date unknown" and the row is listed as a gap by cause.
  - Treat `AmenderStart` as a lower bound shown as such ("not before"), not as the date.

### 5. Known-limit rows keep the old label
- **Ruling:** 2026-11-02: the 39 missing-repeal rows and the named date gaps keep the old label.
- **Code:** `LabelSwitch.merge_kept/3`.
- **Problem:** the old label can be the very guess the new rules forbid. HSWA 1974 s.79's old repeal is dated at Royal Assent by default.
- **Aim:** `unknown-over-guess` vs `binds-on-date`.
- **Recommendation:**
  - Keep the old label for the 39 missing repeals: the old "repealed" is right, and the revised text says so.
  - For date gaps, write the new label with `in_force_from` empty, not the old guessed date.

### 6. Old-style markup Additions
- **Rulings:**
  - 2026-10-29: a legacy Addition "claims no operation".
  - The same day, after golden failed: "round the number = inserted".
  - 2026-10-30 (round 4): a markup-only insertion credits its law but doesn't drop the row's own commencements.
  - 2026-11-01: a legacy-only insertion never moves the start, and is listed apart.
- **Code:**
  - `Start.legacy_only?/1` ignores such insertions for the start.
  - `Undated.makers/2` still counts them as the text's maker. This blanked 50 Factories Act 1961 periods after its start moved to 1962 (`cv-06b`).
- **Serves:** `law-text-wins`, `unknown-over-guess`.
- **Recommendation:**
  - One rule everywhere: a legacy-only Addition places a change and may credit its law, but never moves a start or blanks a date.
  - Fix `Undated.makers` in the fold step (it is routed to `cv-06b`).

### 7. Modifications vs amendments
- **"as if" part ruled 2026-11-06** (Jason, option A): see `modification-is-not-a-change`, Forms. Still open: "modified as follows" followed by plain text amendments.
- **Rulings:**
  - 2026-10-22: a modification changes no label.
  - 2026-10-30 ("rule 9"): "modified as follows … for regulation 8 substitute" is not a version (SI 1981/917 reg.8(2)).
  - 2026-11-01 (`cv-06` batch 2, no explicit ruling): "Section 125 … shall be modified as follows—" has its items read as insertions (Factories Act 1961 s.125(7)–(9)).
- **Code:** both cases are applied, by different paths.
- **Aim:** `law-text-wins`.
- **Recommendation:** decide by the drafting, not the case.
  - "as if …" and "modified … in its application to …" are modifications.
  - "modified as follows" with plain text amendments is an amendment.
  - Check SI 1981/917 reg.8(2) and SI 1988/1655 reg.23 against that test, and record the result in one rule.

### 8. "The quote alone is evidence" vs "evidence it existed"
- **Rulings:**
  - 2026-10-30: a substitution's quote alone is evidence that a child is new.
  - 2026-10-31: "Evidence it existed": a child predates the substitution where a source shows it, otherwise it begins at the substitution.
- **Code:** `Label.Existence` applies the reconciled rule.
- **Aim:** `law-text-wins`.
- **Recommendation:** confirm the reconciled rule (`evidence-it-existed`) as the only one, and retire the 2026-10-30 wording.

### 9. Royal Assent as a start
- **Rulings:**
  - 2026-10-21 (C10): never Royal Assent for an Act commenced by orders.
  - 2026-10-29: Royal Assent only where no other rule reaches.
  - 2026-11-02: an amending Act's first start is its orders', not Royal Assent.
  - 2026-11-02: HSWA s.79 is a "named gap" because the repealing Act's commencement section is itself repealed.
- **Code:**
  - The narrowed rules apply in the readers.
  - An Act whose commencement section is repealed still falls back to Royal Assent (HSWA s.79 via 1985 c.9; 1920 c.65, open since 2026-10-30).
  - (Done 2026-11-07: the law's own start is stored with the build, `law-start-stored-with-the-build`.)
- **Aim:** `unknown-over-guess`.
- **Recommendation:**
  - Royal Assent is a start only for an Act that says nothing else, as enacted.
  - If the commencement section is repealed in the revised text, read the as-enacted section. If it is not held, the start is unknown.
  - (Done 2026-11-07: the start is off `lat_change_log`.)

### 10. Golden: frozen or grown
- **Rulings:**
  - 2026-10-29: "golden grows to about 50 before round 1".
  - 2026-10-30: "growing golden mid-workflow was a mistake": back to 27, and the 23 new cases held for the next pass.
  - 2026-10-31: "stick with the passing 27 golden".
  - 2026-11-17 (Fire and OH&S retrospective, Decision 2): the extended golden gates from now on. The 50 (`mix lat.vocabulary --golden --extended`) gate every step of the next round from its first step. The recommendation below had been carried by three families without being done.
- **Code:** `golden.exs` (27), `golden_extended.exs` (23).
- **Problem:** the 27 were also edited by rulings during the pass (D1 2026-10-21, HSWA s.78 2026-10-24, `commenced_by` 2026-10-30, TCPA/EUWA 2026-10-30).
- **Aim:** `prove-one-family`.
- **Recommendation:**
  - Golden is frozen for a pass.
  - A ruling that changes an expected value is dated in the golden file, and re-runs the steps it affects.
  - The extended 23 join at the next family's pass, from the first step.

### 11. The Windsor list is relied on unchecked
- **Closed 2026-11-11** (Environmental Protection: Label fold, Decision 6): Jason checked both entries; `Windsor.listed?/1` requires `checked: true`. EP's retained EU instruments are not listed (parked with the EU directives).
- **Ruling:** 2026-10-30: "hold a small Windsor Framework Annex 2 list, checked by Jason".
- **Code:**
  - Both entries are `checked: false`.
  - `Windsor.listed?/1` ignores the flag, and the rules check and 160 OH&S rows (territory E+W+S+NI → E+W+S) rely on it.
  - EU directives are held out with no rule.
- **Serves:** `law-text-wins`, `binds-on-date`.
- **Recommendation:**
  - Jason checks the two citations.
  - Until then, the code should require `checked: true` before it confines a change, or the 160 rows should be listed as resting on an unchecked source.
  - Directives: hold the Annex 2 list for the family's 15 directives before writing a rule.

### 12. Tiers are carried but not delivered
- **Rulings:**
  - 2026-10-21: "every label value carries its tier".
  - 2026-10-22: tiers per field, derived when read.
  - 2026-10-30: tiers count in the check.
  - Two tier questions are still unruled: repealed_saved when the saving comes from the feed, and `commenced_by` when its law comes from the feed.
- **Code:**
  - The fold computes tiers. `lat_label_timeline` has no tier column, so compliance never sees them.
  - Golden has no expected tiers.
  - `AmenderStart` dates are tiered primary despite being documented as derived.
- **Serves:** `law-text-wins`, `binds-on-date`.
- **Recommendation:**
  - Decide whether compliance needs tiers in v0.1. If yes, add a column (one JSON map) with the switch of the next family. If no, drop "carries its tier" from the aims of v0.1 and keep tiers for the conflict report only.
  - Either way, fix the `AmenderStart` tier and rule the two open questions as derived.

### 13. The evidence order was reversed twice
- **Rulings:**
  - 2026-10-18: "effects first".
  - 2026-10-21 (CV-01 draft): markup, then feed, then the amending law.
  - 2026-10-21 (authority): the law's text first.
  - 2026-10-29: the feed above the markup for operation.
- **Code:** law text, then commencement, then feed, then markup (`Evidence`).
- **Serves:** `law-text-wins`, `coverage-from-lgu`.
- **Recommendation:** confirm the current table as written in this file. Any change to it goes through this file first.

### 14. The pass rule changed four times
- **Rulings:**
  - 2026-10-22/23: no wrong outside known patterns.
  - 2026-10-24: no new defect in the sample.
  - 2026-10-28: pooled 95% upper bound under 2% (rows) and 5% (laws).
  - 2026-10-31: 15 rows per cause plus a pooled bound.
  - 2026-11-01: decided by code (rules plus checked rows plus golden), "a pass that doesn't rely on agents".
- **Code:** `mix lat.verdicts` (bounds), and `mix lat.label_rules` with `mix lat.label_checked` (switch-over).
- **Aim:** `prove-one-family`.
- **Recommendation:**
  - The code-decided pass is the default for every step.
  - No agent QA or testing in a step (Jason 2026-11-13); whether an agent helps a family's final QA is decided at its retrospective.
  - The pass rule is fixed in the step's plan and never changed mid-step.

### 15. Fixing other steps' code inside a step
- **Rulings:**
  - 2026-10-26: route work to its owning session.
  - 2026-10-28: "misreads only".
  - 2026-10-29: "fix every class in CV-S08".
  - 2026-10-30: fold batches included reader fixes.
  - 2026-10-31: "U12 first"; "all of it".
  - 2026-11-02: "boiling the ocean": name and route, never fix by default.
- **Code:** fixes made before 2026-11-02 stay. `cv-06b` holds the routed ones.
- **Aim:** `fix-where-owned`.
- **Recommendation:**
  - Route by default.
  - Fix in-step only a class over the step's threshold that blocks its pass, with Jason's go for that class.
  - Name everything else as a known limit.

### 16. "One re-parse and one relabel for v0.1"
- **Ruling:** 2026-10-21.
- **What happened:**
  - One LAT re-parse of 128 laws (2026-10-23).
  - About ten amending-law read passes and many rebuilds (2026-10-25 to 2026-11-02).
  - One relabel (2026-11-02).
- **Aim:** `prove-one-family`.
- **Recommendation:** restate it as "one relabel per family, written once after its pass". Re-reads and rebuilds are allowed after a pre-flight shows which laws change, with a restore point and Jason's go.

### 17. Savings that may not reach the row
- **Ruling:** 2026-10-30 ("D3 stands"): repealed_saved whenever a saving is named, without judging whether it reaches the row (Gemini's amendment to SI 2008/2337 reg.5 not taken).
- **Code:** as ruled. Savings read from the law's text (2026-10-31) doubled repealed_saved rows on OH&S (494 → 925).
- **Aim:** `binds-on-date`.
- **Recommendation:**
  - Keep it for v0.1, because judging reach needs a new reader.
  - Publish the share of repealed_saved rows whose saving names other provisions, so a user knows "saved" may not apply to them.
