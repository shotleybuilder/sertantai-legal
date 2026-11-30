# Waste, Water and Climate: Label fold — review 1 (2026-11-30)

Every unnamed group of the five baselines (`wwc-*-gate-0-2026-11-30.txt`), each parked bug, and the changed checked rows, read by shape in the stored changes and the sources. Rows were folded with `mix lat.vocabulary --law L --provision P --stored`.

## Unnamed groups

| Group | Rows | Shape | Read | Owner | Proposed |
|---|---|---|---|---|---|
| no_made_period @ NISI 1999/662, 1997/2778, 1994/1896, 1978/1049, 1981/158, 1997/2777, 2006/3336 | 239 (7 laws) | NI Orders commenced by order; no law start held (`by_order`); the row begins at its first dated change | The original commencement orders are not held (1999/662: only 4 commencements, all of 2007). C10 gap | Sources / Commencement reader (orders not held) | known: a gap |
| before_amender @ EU 2019/1842 | 86 (1 law) | SI 2025/100's changes dated 2025-02-02 by the feed; the Order was made 2025-02-05, and its art.2(2) commences it the next day (2025-02-06, the commencement claim) | The feed's InForce date is before the Order was made: proven wrong. Evidence's feed-first rule (Decision 3) let it win. Store-wide: 14 changes, 12 of them SI 2025/100's | Evidence | known: upstream, parked |
| before_amender @ SI 2001/838, 2001/1136, 2007/3072 | 15 (3 laws) | Finance Acts 2014, 2013, 2008 amending climate change levy and RTFO rules from a day before Royal Assent | Retrospective effect, as Finance Acts provide; legislation.gov.uk dates them so. Right in law | none | known: by design |
| start: a container's insertion after its own @ WIA 1991, SI 2020/1265 | 28 (2 laws) | The gate's check takes any Part insertion in the law that day: WIA Pt IV Ch 2A (2015) for s.66E, which is in Pt III Ch 2A; SI 2020/1265 Pt 4ZA (2026) for reg.44A, in Pt 7 | The rows start at their section's whole substitution (s.66E 2015, reg.44A(3)(a) 2026): the existence rule (a provision under a substitution begins with it unless a source shows it before). The check is wrong, not the label | Label fold (gate) | fix the check |
| saved_not_saved @ SI 2001/1701 | 1 | reg.2(1)(b)[NI]: SI 2019/696's saved repeal is E+W+S; NI's repeal by SI 2020/1112 has no saving | The label is right; the rule ignores the saving's territory | Label fold (gate) | fix the check |
| territory: an ancestor insertion's territory lost @ NISR 2017/90 (Fire and OH&S) | 3 | reg.42(1A): SI 2019/696 Sch.32 para.27 substitutes Part 4 of the NI Regulations, but legislation.gov.uk restricts Sch.32 to E+W+S (never applied in NI) | The NI rows rightly keep NI; the check counts a disjoint ancestor insertion | Label fold (gate) | fix the check |
| no_made_period @ SI 1992/3004 (Occupational) | 23 | The rows are commenced through their parts (`Parts`): the synthetic first-stage record names no law, so `Label.Made` reads it as another law's commencement and drops the made period (1992-12-01 to 1993-01-01) | The checked rows hold the made period (reg.22(2), reg.4(2)(c)). A fold fault | Label fold | fix |
| no_made_period @ NISR 2006/1 (Occupational) | 1 | The same, reg.6 (and its checked row) | as above | Label fold | fix |

## Checked rows changed (51)

- OSRPA 1963 31, REACH 16: parked with the Commencement reader (`order-commencement-read-partial`, `earlier-amending-provision-dated-by-amender`) and REACH Art.3's named limit.
- NISI 1997/1774 reg.7(3): #209 (Commencement reader).
- NISR 2006/1 reg.6: the parts made-period fault above.
- SI 2009/1348 reg.20(5), (5)(b): the rows now begin 2011-10-24 with reg.20's substitution by SI 2011/1885. Jason accepted (2026-11-01) that a made reg.20(5) existed because SI 2011/1885 revokes reg.20(5)(a),(b). That evidence then came from a feed record which the rebuilds dropped; the same revocations are now stored from the law's text, dated the substitution's day. The existence rule counts only a change before the substitution. A fold fault: a provision's revocation by the substituting law shows it existed.
- **#208 (CLP Art.37(5)(c)(iv), (7)–(9)): all 7 match their checked periods now**, after Evidence's rebuilds. Fixed upstream; the issue can close.

## Parked bugs

| Bug | Now | Proposed |
|---|---|---|
| A repeal commenced only in partial stages folds as removed from its first stage (EPA s.75(3)) | EPA s.75(3) is partly in force 2003-04-01 to 2006-04-15, then repealed and saved; EA 1995 s.67(2) and 2005 c.16 s.1 right | fixed (by Fire and OH&S's stages fold) |
| A section whose subsections commence apart takes no partial period (NERC 2006 s.61) | Still: s.61 prospective until 2007-05-10 while s.61(1) is partly in force from 2006-10-01 | fix: a section with a later full commencement of its own takes a partial period from an earlier commencement of one of its parts (as `Parts` does where it has none) |
| A Part or Chapter row takes the law's start while every provision it holds is prospective (asc 2025/4) | Still: Pt 2, Pt 2 Ch 1 in force from 2025-09-12 | fix: a Part or Chapter row takes its status from the rows it holds while none of them is in force |
| A Scottish SI's insertion reaches the England and Wales version (EPA s.78G(7)(a)[E+W]) | The described fault no longer shows (no SSI 2005/658 period); the row has E+W+S before the 2006 split (C3) | release the 8 rows from the named limits and let the gate judge them |
| Extended golden SI 1981/917 reg.8(2): first period missing | reg.8 substituted whole 2015; nothing held before shows reg.8(2), except the made text (held: `uksi/1981/917/made`) | park: the made text as evidence of existence is a new input to the fold (made text held for 1,323 laws) |
| Extended golden SI 1989/462 reg.7(2) | no made period, no 1990 version, no extent | park, the extent half with the Extent reader; read in todo 4 |
| Extended golden SI 2013/1471 reg.15(5)(b): an inserter revoked before it took effect still credited | still credits SI 2017/238 and 2017/304 | park (the known class of an amending law revoked before its change took effect) |
| EU directives after IP completion day | unchanged | stays parked: needs the Windsor Framework list for directives |
| The law's own commencement label as a read-through | unchanged | stays parked: a new output, for the retrospective |

## Evidence's label moves on the switched families

Evidence read the two EPA shapes (592 of 784 rows) in the law: Part I by 1999 c.24 partly in force for S. only, and s.153(1) substituted. The rest (Maritime 107, Fire 72, Occupational 48, EP 192) are judged by code: the gates and the 744 checked rows show no row moved by Evidence's rules except those traced above.
