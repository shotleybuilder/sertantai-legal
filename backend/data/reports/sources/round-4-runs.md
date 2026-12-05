# Round 4: Sources — run log

Moved from `.claude/sessions/lat-change-pipeline/2026-12-04-round-4-sources.md` at its close (2026-12-05). Every run's machine time and result, in order.

## Rebuild then fetch, round 1 (todo 4)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-1.txt`) | 1 h 59 min | 3,904 needs; 1,560 failures; fetched 1,523, failed 37 (32 legislation.gov.uk 500s, 4 502s, one `:no_title` order for 2006 c.91) |
| Restore point `2026-12-04-sources-round-4-build` | 17 s | provision_changes 394,950; provision_change_claims 3,269,914; lat_events 119,599 |
| Build, QQ's 199 laws (`round-4-build-1.txt`) | 4 min 45 s (4 workers, MemoryMax 14G) | 199 built, 0 failed |
| Full-needs gate (`round-4-1.txt`) | 9 min 36 s | FAIL: needs 7,220 (was 3,904), failures 2,160 |

The needs grew because the build read the newly held feeds and amending laws, which name more amending laws, introductions, dates and backlog. Failures by category: amending 815 (767 not fetched, 48 stale), introduction 603, dates 340, backlog 333, royal assent 54, enabling parent 15. Own laws and feeds are all held. The next fetch round is todo 5 (Jason's go).

## Measure under the 2002 rule (plan 2)

The gate run (`round-4-2.txt`) took 7 min 58 s and still FAILs: needs 4,713 (was 7,220), failures 1,138 (was 2,160).

| Category | From 2002 | Before 2002 |
|---|---|---|
| amending (bodies, Schedules, Acts' feeds) | 150 | 87 |
| introduction | 68 | 69 |
| enabling parent | 0 | 9 |
| dates | 305 | 35 |
| backlog | 179 | 154 |
| Royal Assent | 53 | 1 |
| sample | 28 | — |

From 2002, 150 amending and 68 introductions remain, from laws with a change in a feed gap. The sample is 201 documents across the families, 173 of them already held.

## Rebuild then fetch, round 2 (Jason's go)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-2.txt`) | 1 h 10 min | 1,138 failures; fetched 1,134, failed 4 (2 legislation.gov.uk 500s, 1 502, the 2006 c.91 order list `:no_title`) |
| Restore point `2026-12-04-sources-round-4-build-2` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 119,798 |
| Build, the 199 (`round-4-build-2.txt`) | 4 min 29 s | 199 built, 0 failed |
| Gate (`round-4-3.txt`) | 9 min 41 s | FAIL: needs 4,904, failures 214 |

The failures are 207 commencing orders newly named by the rebuilt changes (dates 123, backlog 84; 103 for laws before 2002), 5 enabling parents and 2 stale backlog Schedules. Every amending text, introduction, Royal Assent and sample need is held.

Disk: on 2026-12-04 `/var` fell to 669 MB free during the fetch. Jason chose to prune Docker's build cache and dangling images, which freed 6 GB (now 7.7 GB free). No volume was touched.

## Rebuild then fetch, round 3 (Jason's go)

| Run | Machine time | Result |
|---|---|---|
| Gate + `--fetch` (`round-4-fetch-3.txt`) | 22 min | 214 failures; fetched 210, failed 4 |
| Restore point `2026-12-04-sources-round-4-build-3` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 119,997 |
| Build, the 199 (`round-4-build-3.txt`) | 4 min 47 s | 199 built, 0 failed |
| Gate (`round-4-4.txt`) | 9 min 37 s | FAIL: needs 4,904; failures 4; register differences 80 |

**The 4 failures:**
- **Three are legislation.gov.uk gateway errors** (502 and 504), not a fault of ours: SI 2016/896's Schedules, and SI 2017/189's body and Schedules (for the Equality Act 2010). A retry should fetch them.
- **One is legislation.gov.uk's own error:** the order list for "ukpga 2006/91" (for the Road Traffic Act 1988 s.91).
  - One note in the Road Traffic Act 1988 (commentary c19274941, "Words in s. 91 substituted (27.2.2007)") cites the Road Safety Act 2006 as c.91.
  - Its 113 other citations give c.49, the right chapter.
  - There is no 2006 c.91: our stored copy is a 404.
  - So one change on s.91 is credited to a law that doesn't exist. I had earlier called this "the Companies Act 2006 order list"; that was wrong.
  - Recommendation: a known limit, per the rabbit-hole triage: one law, and legislation.gov.uk's own data.

**Register differences:** 80 laws' feeds differ from the register's statistics (pass item 3). Next comes the dry run (`scripts/sources/register_dry_run.exs`). It re-reads them from legislation.gov.uk with no DB write, so it needs Jason's go.

## Retry, known limit and register dry run (Jason's go)

**The retry** (`round-4-fetch-4.txt`) fetched SI 2016/896's Schedules. SI 2017/189's body and Schedules failed again, with a 502 and a timeout.

**The known limit** for "2006 c.91" (ba5e30e2, c1267b1c):
- An Act that legislation.gov.uk doesn't have (its body a stored 404) has no order list. That need is absent, never a failure (`Sources.order_list_status/2`).
- RULES `a-law-legislation-gov-uk-does-not-have-is-absent`.

**The register dry run** (`round-4-register-dry-run.txt`) took 10 min 10 s over 80 laws and wrote nothing to the DB.
- 76 re-read; 4 hit legislation.gov.uk 502s (asc 2023/3, asp 2003/2, SI 2006/3368, SI 2014/1643).
- **56 of the 76 now match the feed.** The re-scrape clears them.
- **20 still differ:**
  - 11 are capped at one page of 1,000 effects (`register-stats-capped-at-1000`, as in `explained.json`): the Road Traffic Act 1988, the Town and Country Planning Act 1990, the Food Safety Act 1990, the New Roads and Street Works Act 1991, the Road Traffic Act 1991, the Employment Rights Act 1996, the Town and Country Planning (Scotland) Act 1997, the Equality Act 2010, the Data Protection Act 2018, SI 1986/1078 and SI 2010/2214.
  - 6 read more than our stored feed held, so legislation.gov.uk has moved. The dry run rewrote those feeds, and the next gate recounts them.
  - 3 read fewer, below the cap (the Wildlife and Countryside Act 1981, the Energy Act 2004, the Building Safety Act 2022), and their cause is to be found.
- **Live status moves (5):**

| Law | Before → after | Read |
|---|---|---|
| Public Health Act 1961 | in force → part revoked | stored 0/0 before; plausible |
| SI 2024/110 | in force → part revoked | fresh 56/6, more than the stored feed; plausible |
| Regulation (EC) 273/2004 (drug precursors) | in force → **revoked** by SI 2026/607 | that revocation is for N.I. only, and the law's own regions are unknown. This is the parked Register bug (a one-territory revocation read as whole). **Wrong; don't apply** |
| Regulation (EC) 111/2005 (drug precursors trade) | in force → **revoked** by SI 2026/607 | the same |
| Data Protection Act 2018 | part revoked → **in force** | capped: it read 969 of 2,214 effects, so it missed the revocations. **Wrong; don't apply** |

**Recommendation:**
- Re-scrape the 73 others, after a restore point of `legal_register`.
- Leave out those 3, and the 4 laws that hit errors, until a retry.
- Then `lat.stale` names the laws whose feed moved, for a rebuild and the gate. The capped laws go into `explained.json` after Jason reviews them.

## Register re-scrape (Jason's go: all 76)

- **Restore point** `2026-12-04-sources-round-4-register`: legal_register_uk, 19,782 rows.
- **The re-scrape** (`round-4-register-apply.txt`, the dry run's `--apply` over 76 laws) applied all 76. The 4 laws whose dry run hit gateway errors were left for a retry.
- **Jason chose all 76** over the 73 recommended. So the three moves read as wrong are applied: Regulations (EC) 273/2004 and 111/2005 are now revoked (SI 2026/607 revokes them for N.I. only), and the Data Protection Act 2018 is now in force (the 1,000-effect cap). The restore point holds their earlier values. The N.I.-only case is the parked Register bug, a one-territory revocation read as whole.
- **The other live moves:** the Public Health Act 1961 and SI 2024/110, both in force → part revoked.

**`lat.stale` after it** (`round-4-stale-after-register.txt`). All 199 Round 4 laws are stale:
- **feed, 73 laws:** this step's, rebuilt next.
- **commencement reader 188, amending reader 157, extent reader 118:** the newly fetched documents aren't read yet (413 amending laws, 623 extent readings). Those re-reads are the round's reader steps', not Sources'.
- **labels_version, 199 laws:** the known Switch-over staleness.

## Rebuild after the re-scrape (Jason's go), 2026-12-05

| Run | Machine time | Result |
|---|---|---|
| Restore point `2026-12-05-sources-round-4-build-4` | ~20 s | provision_changes 492,086; provision_change_claims 4,060,401; lat_events 120,196 |
| SI 2017/189 retry | seconds | body fetched; Schedules failed again (no longer needed after the build) |
| Dry run of the 4 (`round-4-register-dry-run-2.txt`) | ~1 min | all read. asp 2003/2, SI 2006/3368 and SI 2014/1643 now match the feed; asc 2023/3 reads 532/10 against a feed of 599–601; no live moves |
| Build of the 199 (`round-4-build-4.txt`) | 5 min 26 s | 199 built, 0 failed |
| Gate (`round-4-5.txt`) | 9 min 27 s | FAIL: needs 4,902; failures 4; register differences 18 |

**The 4 failures** are new needs named by this build:
- nia 2026/10, a new Northern Ireland Act amending the Climate Change Act 2009. It needs its feed and its introduction (for its Royal Assent).
- The sample for a new family, Historic Environment: wsi 2026/143's body and introduction.

**The 18 register differences:**

| Group | Laws | Proposed |
|---|---|---|
| Now matching | asp 2003/2, SI 2006/3368, SI 2014/1643 | re-scrape (their dry run is clean) |
| Capped at one page of 1,000 effects | the Road Traffic Act 1988, the Town and Country Planning Act 1990, the Food Safety Act 1990, the New Roads and Street Works Act 1991, the Road Traffic Act 1991, the Employment Rights Act 1996, the Town and Country Planning (Scotland) Act 1997, the Equality Act 2010, the Data Protection Act 2018, SI 1986/1078, SI 2010/2214 (11) | `explained.json`, `register-stats-capped-at-1000` |
| Below the cap, cause not found | the Wildlife and Countryside Act 1981 (feed 942 vs register 866), the Energy Act 2004 (994 vs 978), the Building Safety Act 2022 (642 vs 636), asc 2023/3 (601 vs 532) | Register's code (the stage reads fewer effects than the stored feed holds): park with the Register; `explained.json` as a known limit only on Jason's decision |

## Re-scrape with every page (Decision 4), 2026-12-05

- **Dry run** (`round-4-register-dry-run-3.txt`, 3 min 5 s): all 18 differing laws now read exactly their feed. That includes the 4 that looked to be below the cap: the Wildlife and Countryside Act 1981, the Energy Act 2004, the Building Safety Act 2022 and asc 2023/3. The only live move is the Data Protection Act 2018, in force → part revoked, which is right.
- **Restore point** `2026-12-05-sources-round-4-register-2` (legal_register_uk, 19,782 rows). Then the re-scrape (`round-4-register-apply-2.txt`, 3 min 3 s) applied all 18. The Data Protection Act 2018 now reads 2,214 changes and is part revoked.
- **`lat.stale`:** no Round 4 build is stale on its feed. Every law left stale is on reader readings (commencement 188, amending 157, extent 119) or on `labels_version`. Those are the reader steps' and Switch-over's.
- **Still wrong, from Jason's choice of all 76:** Regulations (EC) 273/2004 and 111/2005 read revoked, from an N.I.-only revocation (the parked Register bug, a one-territory revocation read as whole). The restore point `sources-round-4-register` holds their earlier status.

## The gate passes (2026-12-05)

- **Fetch round 5** (`round-4-fetch-5.txt`): nia 2026/10's feed and introduction, and wsi 2026/143's body and introduction. 4 fetched, 0 failed.
- **The gate** (`round-4-6.txt`, 9 min 22 s) **PASSES:** needs 4,902, failures 0, register differences 0. Pass items 2 and 3 are met.
- **Machine time for the fetch rounds,** recorded for the meta row:
  - fetching about 3 h 35 min (1 h 59 min, 1 h 10 min, 22 min, and two short retries);
  - builds about 25 min (5 builds);
  - gates about 66 min;
  - the register: about 16 min of dry runs and re-scrapes.

## Settle and Check (2026-12-05)

**Settle:**
- **Known limits:** all five decided (Jason), written as RULES `sources-known-limits-round-4`.
- **The 9 parked Sources items** are closed in the index: 4 fixed or fetched, 5 known limits (a188388d).
- **Pass item 6:** the switched families' stale counts are recorded with their causes (`round-4-stale-after-register.txt`) and handed to Switch-over. Round 4's own reader staleness belongs to the reader steps.

**Check:**

| Check | Machine time | Result |
|---|---|---|
| Restore point `2026-12-05-sources-round-4-check` | ~20 s | taken |
| Build of the 199 (`round-4-build-5.txt`) | 5 min 56 s | 199 built, 0 failed |
| Gate twice (`round-4-7a.txt`, `round-4-7b.txt`) | 9 min 23 s + 9 min 21 s | identical (`cmp`); PASS, 0 failures, 0 register differences |
| `mix test` | 3 min 8 s | 12,846 passed, 0 failures (2 skipped, 691 excluded) |
| format, `ash.codegen --check` | — | clean; Credo by the hooks on every code commit |
| Extended golden (`round-4-golden-extended.txt`) | 1 min 59 s | 43/50, the same verdicts as the baseline |
