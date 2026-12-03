# Code review: Round 4: Making laws (b65c41c0..HEAD, backend/ and docs/)

Reviewer: `sertantai:code-reviewer` (fresh context), 2026-12-03, against `.claude/review-standards/code.md`. All five sections checked. The diff's four test files pass (49 tests). Findings 1–3 and 5 were read from the code and migrations, not reproduced by a run. Saved by the session (the reviewer is read-only). Triage: the session doc, "Code review".

## 3. Correctness

### 1. Caption pattern swallows a "must" before the bracket — Blocker
- Where: `backend/lib/sertantai_legal/scraper/making_laws.ex:73`
- The optional `(?:\s+of\s+(?:the|that|this)\s+[^()]{1,80}?)?` runs over any 80 non-bracket characters, verbs included, to reach any later bracket holding a space; `unstandard/1` then blanks the whole match.
- Input: "The holder of a permit under regulation 12 of the 2016 Regulations must keep records (whether written or electronic) for two years." Match: "regulation 12 of the 2016 Regulations must keep records (whether written or electronic)". "must" is removed and the provision reads `:standard`, not `:requirement`.
- The new test (`making_laws_test.exs:189`) only has the modal after the bracket or the caption straight after the citation.
- Fix: let the "of …" tail hold only a law's title, or blank only the bracket. Add a test with the modal between citation and bracket.

### 2. Doubled control mapping is not dropped; the rename then breaks the unique index — Major
- Where: `backend/lib/sertantai_legal/legal/duplicate_law.ex:73` (`@by_key`), `:246` (`held_by_to`)
- `control_mappings` is keyed `["control_id", "section_id"]`, but `section_id` embeds the law name. `from` holding `UK_uksi_2012_801:reg.3` and `to` holding `UK_wsi_2012_801:reg.3` for the same control never match, so the plan drops 0, and `rename!` then hits `control_mappings_unique_mapping_index`, aborting the transaction.
- Fix: compare the key with `from`'s section id renamed, as `move_links!` does. Add the test.

### 3. No pairs raises — Major
- Where: `duplicate_law.ex:197-205`
- `swap!([])` raises "the pairs are not one swap of type code". After the merge `welsh_pairs/0` returns `[]`, so the documented dry run crashes.
- Fix: `plan([])` returns `%{pairs: [], renames: []}`; test it.

### 4. `from` not in the register fails with a clause error — Nit
- Where: `duplicate_law.ex:325` (`retire!/1`)
- `merge!` raises `FunctionClauseError` after the drops and renames (rolled back); `to` has a named error, `from` none.
- Fix: check both register records before any write.

## 4. Tests

### 5. `welsh_pairs/0` positive form and link move untested — Major
- Where: `backend/test/sertantai_legal/legal/duplicate_law_test.exs:66-72`
- The only `welsh_pairs/0` test is a `refute`. `move_links!/2` has no test, nor the `:jsonb` rename or the definitions drop. The laws are synthetic; the standard asks for a named real law.
- Fix: assert the setup pair is in `welsh_pairs()`; add a definition-link case and a jsonb case, with one pair named from the 31.

## 2. Speed

### 6. Rename scans run twice on apply — Nit
- Where: `duplicate_law.ex:168`, `:231`, `:307`
- `merge!` counts all 51 columns with a regex scan, then `rename!` scans them again: 102 sequential scans. `pair_plan/1` issues about 40 queries a pair.
- Fix: in `merge!`, take `renames` from each UPDATE's `num_rows`.

## 1. Architecture

### 7. Reused `--tag` now stops the run — Nit
- Where: `backend/lib/sertantai_legal/scraper/lat_reparse.ex:299`; `backend/lib/sertantai_legal/restore.ex:36`
- `Restore.copy!` is a plain `CREATE TABLE`; re-running `mix lat.reparse --tag x` or `live.application --batch N --parse` after a stopped batch raises "relation already exists". Neither moduledoc says a tag is single-use.
- Fix: say so in both moduledocs, or raise a named error before the copy.

### 8. `in_register/2` in the mix task — Nit
- Where: `backend/lib/mix/tasks/lat.making_laws.ex:88`
- A query and a filter in the mix task; it belongs beside the family's law list.
