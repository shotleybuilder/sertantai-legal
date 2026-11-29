# Waste, Water and Climate: Merge, gate review 1 (2026-11-29)

The round's gate had 357 groups not named (1,967 changes); the switched families had 88. Every change was checked by shape in code with `mix lat.merge_check --gate --dump FILE` (`ChangeVocabulary.MergeReview`, new and tested; it persists for the next family). The checks are:
- `named`: the law text's amending provision is one legislation.gov.uk names;
- `one_family`: one operation family across the sources;
- `cites_law`: the markup note cites the amending law;
- `dates_agree`;
- `placed_related`;
- `partners`: changes beside it, stated by another source.

The groups that failed a check were then read in the stored claims, the notes and the amending law's text.

## Findings so far (in progress)

### One event, joined right (by design or known)

- **A joined event lent to a provision its effect doesn't name** (95 groups, 497 changes). In every change but those listed below, the law text names the feed effect's own amending provision, the sources state one operation family, and the dates agree (where they differ, the date is the Commencement reader's). The exceptions are each by design:
  - new paragraphs carrying the event's key (`Merge.Copies`);
  - `n1` rows ended under a substitution (`quote-dropped-number`);
  - a placement on a sibling (NISR 2017/88 reg.20(1) on NISI 1973/69 reg.2(2B), where the feed has reg.2(2)).
- **Operation differs** (37 groups, 308). Every entry is named or within the named provision, and placed where the feed places it: one event. The operation value is the Amending-law reader's and Evidence's. 185 of them carry the Amending-law reader's by-design causes (`quote-new-number`, `quote-dropped-number`). A group inherits only when every entry is named there, so the mixed groups are named here.
- **Legacy markup id** (14 groups, 146). This covers EU consolidation markup ids (`O003002M051`) and legacy ids joined to the effect at the same place: one event.
- **SI 2021/511 on SI 2012/3038** (106, repealed/repealed in part). One effect, "revoked in part", placed on every Part, which the markup shows as repealed. The operation value is Evidence's.

### Markup alone: legislation.gov.uk's editorial text for a modification

- **Water Act 2003 s.36(2) on the Water Industry Act 1991** (213 markup alone, plus 55 of the 67 "beside its joined twin"). Section 36(2) is a read-as modification: "each reference to the Director General … is to have effect as a reference to the Water Services Regulation Authority". The feed records it as "modified" on the whole Act, and the law-text reader rightly gives no text change (rule 9). Legislation.gov.uk then edited the words throughout (`M_F_` markup "substituted"). One event each, with nothing to join; by design for the Merge.
  - The question whether the label should take a modification's editorial text as a version is the Markup reader's and the Label fold's (rule 9). **To raise.**

### Splits and an over-join, by owner

1. **Over-join: the feed reader drops a bare "Sch."** (`FeedAffecting.refs("Sch.") == []`; "art. 14(2)(b) Sch." → `reg.14(2)(b)`). A law text's repeals-table record (`sch`) can't meet its own row's effect, so it joins the one effect by its law that names nothing, and borrows that effect's key.
   - NISI 2007/611 on NISI 1997/2778: art.2(2)'s effect is lent to 7 other rows, each of which has its own effect.
   - SSI 2006/181 on 1974 c.40 s.30Y, s.30Z.
   - The round: 10 lent changes in 2 laws, plus 6 more "names no amending provision". 16,032 held feed effects carry a bare "Sch.".
   - Owner: **Feed reader** (Decision 2).
2. **A note citation read as its last piece only** (the Markup reader's parked `note-citation-bracketed-list-read-short`). Legacy notes listing many pieces ("ss. 58(7), …, Sch. 25 para. 48(5)(c), Sch. 26 paras. 3(1)(2), 17, 40(4), 57(6), 58") are read as the last piece. Seen at:
   - 1989 c.15 on 1974 c.40 s.14(11), s.3(5), s.95, and on Sch.23 paras 4–6 (s.30A, s.51, s.56: about 13);
   - 1984 c.54 s.106(4);
   - 1989 c.29 s.21(2);
   - SI 2001/2237 s.97(4A).

   That's about 20 records in the round. Owner: **Markup reader** (an open bug; its size grows).
3. **Two feed effects for one event** (Water Act 2003 s.49(3) on WIA s.20(1)(c) and s.20(4)(b)). The feed holds one effect citing s.49(3) and another citing "s. 49(3)(4)", where (4) is a saving. The law text and the note each see two partners and stay apart: four records of one event. To size.
4. **A law's commencement date apart from the feed's** (Water Act 2003 Sch.9 repeals: law 2004-03-17, feed 2004-04-01 or 2005-10-01; s.28, s.39, s.86(1), s.96). Kept apart by the day rule. Owner: the Commencement reader's open `amending-date-against-feed-keeps-apart`.
5. **Legislation.gov.uk's own note citation error** (Water Act 2003 Sch.8 para.26(2), (3), (5) and para.8(3), where the law and the feed have para.27 and para.8(4)). 4 records: a known limit.
6. **One-law feed forms:** Water Act 2003 Sch.7 para.27(5)(a)(v) (b), and para.28(3) on the Water Resources Act (5 records). A known limit.
7. **Over-join (Merge's own): a dropped row's ending joins its parent's substitution effect.** Under a whole substitution, the Amending-law reader writes the substitution itself, and a `#dropped` repeal for each held row the quote no longer makes (`AmendingLaw.Dropped`). The partner rule waives the operation family when the amending provision is the same one (`Partner.family?`). So the first `#dropped` record (a child row's repeal) takes the feed's substitution effect on the parent and is lent up to it (`law_text placed` = the child). The law text's own substitution record on the parent then finds the event already holding a law-text record and stays apart, as law text alone.
   - Example: asp 2019/15 s.18 on asp 2009/12 s.33. The feed's `5f5766` substitutes s.33; it holds the `#dropped` repeal of s.33(2A)(c); the substitution "For section 33 … substitute" stands apart.
   - Example: 2010 c.29 s.36 on the Water Industry Act 1991 s.76.
   - Size in the store: 61 feed events hold a `#dropped` record from a row below them (31 amended laws, 37 amending laws). In 48 of them the law text's substitution on the same provision stands alone. In the round's scan, 22 of the 49 hits to read; Fire and OH&S 4, ENVIRONMENTAL PROTECTION 8, Maritime 2, OH&S 1 (these counts include a few several-operation keys, below).
   - Owner: **Merge** (this step). **Decision 3.**

### The invisible-split scan (pass item 4)

`MergeReview.invisible_splits/1`, printed by `mix lat.merge_check --gate --dump`, lists every law-text-only change beside a feed effect by its law, on a related provision, whose affecting provisions name the law text's own amending provision.

| Family | Hits | In a stratum | Rows a parent's substitution no longer makes (apart by design) | To read |
|---|---|---|---|---|
| Round | 270 | 47 | 174 | 49 |
| Fire and OH&S | 66 | 12 | 38 | 17 |
| ENVIRONMENTAL PROTECTION | 32 | 7 | 11 | 15 |
| Maritime Safety | 23 | 3 | 17 | 3 |
| OH&S: Occupational | 73 | 10 | 55 | 8 |

The hits to read, by shape:
- **Held twice** (round 22, the others 15): the dropped-row over-join above (finding 7), plus a few several-operation keys (`#inserted`/`#repealed`/`#substituted`: one amending provision making two operations on one row, where the feed records one). The latter are by design.
- **Parent and children** (round 25, the others 27): the law text substitutes the whole provision; the feed records an effect on each piece, joined there with the law text's quoted records. The parent's record has several partners and stays apart by design (no snowball). The label takes the law text's own record.
- **Same target, apart** (round 2, Fire and OH&S 1): two feed effects for one instruction (several partners): known.

### Known limits measured

- `n2`/`iin1` law-text keys (SI 2009/890 reg.83(3); SI 2019/720 on Regulation 649/2012 Article 8(2)): 2 in the whole change register.
- #200 option (b) reach: rows in the six named feed-difference laws where the law's own commencement date differs from the feed's: 83 provisions (2003 c.37 34, NISI 2006/3336 18, SI 2016/359 12, WSI 2016/359 12, 2003 c.33 6, NISR 2011/127 1).

## Names read by hand (after the second rebuild, 2026-11-29)

385 groups are named by shape (`MergeReview.propose/3`, the rules in code). The 41 below were read beside their neighbours:

- **candidate @ UK_eudr_2018_851:** EU consolidation markers on Articles 2 and 3's points beside the feed's several effects on the Article (and Article 2(2) beside its point (e)): left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_eur_2014_660:** EU consolidation markers on Article 50's inserted paragraphs beside the feed's several effects on the Article: left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_eur_2018_259:** EU consolidation markers on Articles 3 and 4's points beside the feed's several effects on the Article or paragraph: left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_eudr_2013_38:** EU consolidation markers on Article 2(1)'s inserted points beside the feed's several effects on Article 2(1): left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_eur_2018_258:** EU consolidation markers on Articles 4 and 8's points beside the feed's effects on the point or its pieces: left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_eudr_2017_2110:** EU consolidation markers on Article 2's inserted definitions (25)-(27) beside the feed's several effects on Article 2: left apart by design, several partners (KM-EU, Jason 2026-10-28)
- **candidate @ UK_ssi_2006_181:** one event split: the legacy notes read 'Sch. Pt. IV {para. 4(2)(e)}' as Sch. Pt. IV, the braced paragraph dropped, so they never meet the feed's sch.para.4(2)(e) (Civic Government (Scotland) Act 1982 s.17; 10 notes, one law: the Markup reader's known limit note-braced-paragraph-dropped)
- **markup alone @ UK_ukpga_1989_15:** legacy markup alone: Water Act 1989 Sch.26 and Sch.27 Pt I on HSWA 1974; the feed holds no effect by the Act on these provisions, nothing to join (legacy record, visible)
- **markup alone @ UK_nisi_2006_3336:** a legacy note on NISI 1999/662 reg.3(1) (art.291(6)) beside the law text's own record of it, both apart (art./reg. naming; 1 change, one law: visible known limit)
- **markup alone @ UK_ukpga_1989_29:** a legacy note (Sch.17 para.35(1)) on HSWA s.21(2); the feed's effect beside it is another event: nothing to join (1 change)
- **markup alone @ UK_uksi_2001_2237:** a legacy note naming the SI's operative reg.2 on WIA s.97(4A); the feed's effect names its Schedule (operative-provision-and-its-schedule, known limit; 1 change)
- **unjoined @ UK_ukpga_2003_37:** Water Act 2003 Sch.9's repeals beside the feed's effects naming the operative paragraphs (several partners, apart by design); and s.42(3)(a) on WIA s.96(1), left apart in the build's join order though the partner rule chooses the feed's exact effect on the stored changes (Merge, parked: exact-name-build-order, 2 changes in 2 laws)
- **unjoined @ UK_nisr_2011_127:** reg.45(2)(b)'s definitions in NISR 2005/300 reg.2(1): its sub-points (i)-(v) each a law-text record beside the feed's one effect naming (b) (parent and children, several partners: apart by design); (b) itself left apart in the build's join order (Merge, parked: exact-name-build-order)
- **unjoined @ UK_wsi_2013_755:** the law's text inserts paragraphs (WIA s.141(1)(a)-(b), WRA s.186(1)(a)-(b)) where the feed records words inserted in the parent by the same paragraph: kept apart by design, a provision below a words change (Decision 4 scope: the join would read the parent as inserted whole); and Sch.4 para.322 on SI 2009/890 reg.83(3), nothing beside it to join
- **unjoined @ UK_uksi_2019_758:** REACH: Sch.1 para.24(3)(b) inserting Art 26(3)(a)-(b) below the feed's words change on Art 26(3) (apart by design, Decision 4 scope), and Art 3's definitions beside several feed effects naming their paragraphs (several partners, apart by design)
- **several markup records @ UK_uksi_2019_620:** several markup elements of one event (the feed's effects for reg.6(4)(a)(i) and (b) on s.37's inserted subsections, each joined with the law's text and its markup): one event per effect, by design
- **related amending provision @ UK_ukpga_1982_43:** one event: the legacy note names s.57 (or Sch.4 Pt I) where the law's text names s.57(a)/(b) (or Sch.4): related; the markup's Addition for a repeal by the same provision (HSWA s.84(5), Jason 2026-10-28)
- **related amending provision @ UK_ukpga_1984_54:** one event: the legacy note names Sch.9 para.78(3) / 81(3) where the law's text names its sub-paragraph: related, the operation the reader's
- **related amending provision @ UK_uksi_2016_1154:** one event: the feed names Sch.29's paragraph without its Part (sch.29.para.5 for sch.29.pt.2.para.5): the same paragraph, related
- **related amending provision @ UK_uksi_2008_2852:** one event: the feed names Sch.10's paragraph without its Part (sch.10.para.6 for sch.10.pt.3.para.6): the same paragraph, related
- **related amending provision, dates differ @ UK_uksi_2008_2852:** one event (the feed naming Sch.10's paragraph without its Part); the date is the Commencement reader's
- **a joined event lent to a provision its effect doesn't name @ UK_uksi_2008_2852:** one event: the feed names Sch.10 para.10 without its Part (Pt 5), lent to reg.31(2) by the one instruction (by design, Merge joined_instruction)
- **markup alone beside its joined twin @ UK_ukpga_2004_21:** one event split: the legacy note 'ss. 53, 61, Sch. 1 para. 76' read as ss.53, 61 only, so it stays apart from the joined change (the Markup reader's parked note-citation-bracketed-list-read-short; 5 changes)
- **markup alone beside its joined twin @ UK_nisr_2011_127:** M_F_ markers on reg.2(1)'s words by reg.45(2)(b), one per place of words, beside the same law's records (KM: one marker per place of words; visible)
- **markup alone beside its joined twin @ UK_nisi_2007_611:** distinct by amending provision: the legacy note names art.6(1), the joined changes art.7(1) and 8(1) (legislation.gov.uk's legacy record; visible)
- **markup alone beside its joined twin @ UK_nisr_2003_496:** distinct by amending provision: the M_F_ note names Sch.5 para.2(3)(a), the joined change para.2(3)(b) (visible)
- **markup alone beside its joined twin @ UK_eudr_2018_851:** an EU consolidation marker on Article 2(2) beside the joined change on its point (e) (KM-EU: one marker per place of words): by design
- **markup alone beside its joined twin @ UK_nia_2014_7:** a markup effect id (s.9(3)(a)) the feed doesn't hold, beside the joined s.9(4) change (the parked ChangeId-differs-from-EffectId split; 1 change)
- **markup alone beside its joined twin @ UK_nisr_2016_333:** an M_F_ marker on reg.2's words by reg.3(1) beside the same law's joined change (KM: one marker per place of words): by design
- **markup alone beside its joined twin @ UK_nisr_2019_240:** an M_F_ marker on reg.19(2) by reg.5 beside the joined change on its point (b) (KM: one marker per place of words): by design
- **markup alone beside its joined twin @ UK_ukpga_1995_25:** distinct or legislation.gov.uk's slip: the legacy note names Sch.22 para.114, the joined change para.115 (1 change, visible)
- **markup alone beside its joined twin @ UK_ukpga_1999_9:** legacy markup (s.6) on WIA s.144B; nothing beside it names that provision (1 change, visible)
- **markup alone beside its joined twin @ UK_ukpga_2008_17:** legacy markup (Sch.8 para.57(2)) on WIA s.97 beside another event of the law (1 change, visible)
- **markup alone beside its joined twin @ UK_ukpga_2010_29:** an M_F_ marker (Sch.2 para.47(6)) on WRA s.165 beside another event of the law (1 change, visible)
- **markup alone beside its joined twin @ UK_ukpga_2013_24:** a markup effect id (Sch.6 para.184(4)) the feed doesn't hold, beside the joined para.184(5)(b) change (the parked ChangeId-differs-from-EffectId split; 1 change)
- **markup alone beside its joined twin @ UK_uksi_2004_1261:** a legacy note naming the SI's operative reg.5 where the joined change names its Schedule (operative-provision-and-its-schedule, known limit; 1 change)
- **markup alone beside its joined twin @ UK_ukpga_1998_17:** distinct by amending provision: the legacy note names Sch.3 para.5(1), the joined change Sch.4 para.33(2)(c) (1 change, visible)
- **two law-text records @ UK_asp_2014_3:** the law's text states one repeal twice (Sch.3 para.13(8) and (9)) on s.87(c), the feed's one effect: one event (by design)
- **same effect id, dates differ @ UK_nia_2016_7:** one effect id (feed, markup and the law's text); the date is the Commencement reader's
- **legislation.gov.uk names no amending provision, dates differ @ UK_uksi_2012_1923:** the feed's effect names no amending provision (the law's Schedule), one event; the date is the Commencement reader's
- **law-text copy apart from its joined event @ UK_uksi_2007_2903:** a second law-text record (Sch.1) of the repeal already joined on reg.2(1) (the law's text states it in its operative provision and its Schedule): one change, by design
- **unjoined @ UK_nisi_2006_3336:** art.291(6) on NISI 1999/662 reg.3(1), apart (1 change, visible known limit)

## The invisible-split scan's hits to read (second rebuild)

24 hits, none a fault of Merge's own above the triage size:

| Shape | Hits | Examples | Why apart |
|---|---|---|---|
| A dropped ending on an n1 twin row, beside the feed's substitution of that row | 7 | WIA s.23(4)(b)n1; SI 2010/740 reg.7(1)n1; SI 2006/2988 reg.5(8)(e)n1 | operations differ (removal / text change); Decision 3 keeps the ending on its row |
| A law-text record of the instruction's other operation (#inserted, #repealed, #substituted) beside the feed's one effect of another family | 10 | WIA s.156(8); EPA s.78A(8); SI 1998/2241 reg.2(1) | operation family differs: one record per operation |
| A repeals Schedule's record beside several feed effects naming the paragraph and the Schedule | 4 | 1980 c.45 s.76(3); 1875 c.17 s.108; EPA s.88(9) | several partners: no snowball |
| Dates apart | 2 | NIA 2011/5 s.5(2)(b) on NISI 1997/2778 reg.5A(2) (2011 / feed 2023) | the date is the Commencement reader's |
| SI 2025/1129 reg.4(b), (c) on SI 2013/1675 reg.3(4), (5), beside the feed's substitution on the n1 twin already holding the dropped ending | 2 | | one law, known limit |
