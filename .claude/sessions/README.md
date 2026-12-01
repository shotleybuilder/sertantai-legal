# Sessions

One file per unit of work, under `.claude/sessions/` or a topic folder in it (`lat-change-pipeline/`, `devkit/`, `drrp/` …): `YYYY-MM-DD-<slug>.md`, or `YYYY-MM-DD-issue-<N>.md` for a session that tracks one GitHub issue. The date is the day the session opened. The slug is a name, never a code (no `cv-s05f`).

Open with `/sertantai:session-start` and close with `/sertantai:session-close` (the hub's devkit plugin `sertantai`). Legal's differences are in `.claude/session-profile.md`, above all the LAT Change Pipeline's step sessions. This README is the format both read. It replaces legal's own `session-start` and `session-close` commands (2026-12-01, #205).

## Index and validation

- `scripts/maintenance/session_index.py` is a byte-identical copy of the hub's master `devkit/sessions/session_index.py`; never edit it here. Legal's setting is in `scripts/maintenance/session-index.conf` (`max_lines=300`).
- `/usr/bin/python3 scripts/maintenance/session_index.py --check` validates every doc; it must be clean. `/usr/bin/python3 scripts/maintenance/session_index.py` rebuilds `.claude/sessions/sessions.db` (gitignored): read its output, as a `WARN: YAML parse error` leaves the session and every bug it holds out of the index.
- Quote YAML values that contain `: `, a `#`, or start with a backtick or a quote. Items of `artifacts`, `depends_on` and `enables` are strings: an unquoted `: ` turns one into a mapping, which `--check` refuses. `depends_on` is always a list.
- Docs under `archive/` are indexed, never checked.
- Open bugs: `sqlite3 .claude/sessions/sessions.db "SELECT pattern, module, affected, step FROM open_bugs ORDER BY affected DESC;"`. A bug's pattern text is its identity: a later `status: fixed` entry with the same pattern closes it.
- Find a session to resume: `sqlite3 .claude/sessions/sessions.db "SELECT id, title, status, opened FROM sessions WHERE status IN ('suspended','pending') ORDER BY opened DESC;"` (`id` is the path under `.claude/sessions/`). The index lags until a rebuild, so find active ones with `grep -rl '^status: active' .claude/sessions`.

## Statuses and types

- **Status:** `active` (current work), `pending` (scoped, not started), `suspended` (started, paused with a reason), `closed`. The heading carries it: `(ACTIVE)`, `(PENDING)`, `(SUSPENDED)`, `(CLOSED)`.
- **Type** (optional): `review`, `bugfix`, `feature`, `ops`, or `meta` for a round's or programme's umbrella session. A LAT Change Pipeline **step session** carries no type: its todos sit under the step's six phases, Measure, Find, Fix, Settle, Rebuild then fetch, Check and close (`docs/lat-change-pipeline/WORKFLOW.md`, "How a step is run"). Other sessions' phases are the hub's: review (Read, Review, Triage, Fix, Verify, Close), bugfix (Reproduce, Find, Fix, Verify, Close), feature (Build, Test, Verify in dev, Close), ops (Prepare, Run, Smoke-test, Close), meta (Track, Close).
- **Todo marks:** `⬜` pending, `✅` done, `⏸️` deferred (with the reason), `❌` abandoned.

## The doc at creation (from the approved plan)

```markdown
---
session: <Title>
status: active
lane: <lane>        # omit for the main coding lane (default: build)
opened: <YYYY-MM-DD>
plan: ~/.claude/plans/<name>.md   # approved YYYY-MM-DD
issue: <N>          # optional
---

# Session: <Title> (ACTIVE)

## Problem

1-3 sentences. What's broken, missing, or needed? Why now? A concrete example if there is one.

## Todo

- ⬜ First item
- ⬜ Second item

## Dependencies

- ✅ or ⬜ for each prerequisite
```

The `## Todo` list is the **spine of the document**: flat (no `### Phase` headings), one line per item, straight after `## Problem`. At most 8 todos. Copy them word for word from the approved plan.

Detail sections are **appended below** as work goes, in todo order. Keep it lean at creation: decisions, results, review feedback and comparison tables are added when they exist, not before.

- **Parking list:** a `## Parking list` section, one line per item found mid-session, with its owning step (`<step>: <class slug> — <one line>`). It never goes onto the Todo.
- **Decisions** for Jason: a `## Decision N: <question>` section giving the question, the aim it bears on (`docs/lat-change-pipeline/AIMS.md` for pipeline work), the options and a recommendation; his answer is added with its date. The terminal question points to it. A decided rule goes into `docs/lat-change-pipeline/RULES.md`.
- **Agent use:** a session that calls agents keeps an `## Agent use` table (Date, Agent, Model, Task, Tokens, Outcome).
- **Small:** per-round logs (agent verdicts, batch notes, long tables, raw output) go to report files under `backend/data/reports/`; the session holds decisions, results and pointers. The index warns over 300 lines. A split is its own named session, never a letter suffix.
- **Not in a session doc:** raw command output, code over 10 lines (reference the path), speculative work beyond scope (a PENDING session instead), duplicates of CLAUDE.md or skills.
- **Changing the pass rule, scope or todos** means a new plan, approved again, its path added to `plan:`.

### Bugs block (the session's Findings)

Legal logs bugs in the frontmatter as they are found, not at close, so they survive compaction and are indexed. The `bug-raise` skill names the owning step.

```yaml
bugs:
  - pattern: "Short description of the bug pattern (e.g. <law> <provision>)"
    category: <class slug>
    module: <which module needs fixing>
    affected: <count of affected records, if known>
    fix: "Suggested fix approach"
    step: <owning step name, e.g. "Amending-law reader">
    status: <open | fixed | moved>
    issue: <N>          # when raised on GitHub
```

Fixing a bug from an earlier session: add an entry with the same pattern and `status: fixed` here. For a "fix bugs" session, start from `open_bugs`.

## On close (`/sertantai:session-close`)

The skeleton frontmatter (from the opening `---` to the closing `---`) is replaced; everything below it stays:

```yaml
---
session: <session title>
status: closed
lane: <lane>        # if any
opened: <YYYY-MM-DD>
closed: <YYYY-MM-DD>
plan: .claude/plans/<name>.md     # the repo copy
issue: <N>                        # if any
outcome: <success | partial | failed | deferred>
topics: [<slug>, ...]             # optional; sertantai-hub devkit/knowledge/topics.conf

summary: >
  2-3 sentence summary of what was accomplished and the key result.

decisions:
  - what: <what was decided>
    why: <the evidence or constraint that drove it>
    result: <outcome, quantitative if possible>

metrics:
  <metric_name>: { <key>: <value>, ... }

lessons:
  - title: <one-line lesson>
    detail: <context and explanation>
    tag: <infrastructure | sync | schema | zenoh | baserow | data | tooling>

bugs:
  - <every entry already logged, kept as written; plus fixed entries for open bugs this session fixed>

artifacts:
  - <path to file created or modified>

depends_on:
  - <session filename without path>

enables:
  - <what future work this unblocks>
---
```

- **Bugs:** keep every entry logged during the session, never rewrite one. Then read `open_bugs` and add a `status: fixed` entry for each open bug the session's work fixed; if unsure, ask Jason. Every bug carries `step:`.
- **Lessons** are the most valuable section: what surprised, what failed, what Jason corrected, what worked unexpectedly well. "DROP VIEW uk_lrt destroys INSTEAD OF triggers" is a lesson; "we updated the view" is a decision. Don't invent them; fewer is fine.
- **Metrics** specific: `governed_duties: 1494`, not `duties: many`. Summary under 3 sentences. Decisions need a `why`.
- **The body:** heading `(CLOSED)`; open todos `⏸️ (deferred — reason)`; each parking-list item becomes a bug entry with its step, a pending session or an issue, or is dropped with a reason; a short `## Outcome` gives the pass rule line by line (PASS/FAIL) and says which doc changed (`RULES.md` for a rule, `DATA-ARCHITECTURE.md` for a table or flow, `GLOSSARY.md` for a term, CLAUDE.md, a skill) or why none did.
- **Then:** copy the plan into `.claude/plans/`, run `--check` (clean), commit by path, rebuild the index and confirm the session's bugs are in it: `sqlite3 .claude/sessions/sessions.db "SELECT count(*) FROM bugs WHERE session_id LIKE '%<slug>%';"`.

### Definition sessions (opened by `/session-definition-bugfind-start` or `/session-definition-bugfix-start`)

- Every finding or fix is in `bugs:`: `status: open` for an investigation, `fixed` for a fix session.
- If the diagnostic ran, its baseline goes in `metrics:` as `diagnostic: { family, cross_refs, linked, unlinked, actionable, ceiling, term_not_found, no_citation, parent_unparsed, parent_revoked }`, for comparison next time.
- Investigation sessions `enable` fix sessions; fix sessions `depend_on` investigation sessions.
- After the rebuild: `sqlite3 .claude/sessions/sessions.db "SELECT pattern, status FROM bugs WHERE session_id LIKE '%<slug>%';"`.

## Archive

`/usr/bin/python3 scripts/maintenance/session_index.py --archive` moves sessions closed over 30 days ago to `archive/` and rebuilds; `--paths <folder>` archives every closed session in a folder (the `session-archive` skill).
