Open a new session or resume a PENDING/SUSPENDED session.

## New session

1. **Agree the session title and scope** with the user. The title should be short and descriptive — "Reconciliation Engine", "LAT Queue Bugs", "Baserow Sync Fix". Not a task description. If a GitHub Issue is provided, include the issue number in the filename.

2. **Check for related sessions**: Read existing session files in `.claude/sessions/` to understand what's already been done. Look for:
   - PENDING sessions on the same topic (resume instead of creating new)
   - CLOSED sessions that this work depends on (note in Dependencies)
   - Avoid duplicating work already captured elsewhere

3. **Create the session file** at `.claude/sessions/YYYY-MM-DD-<slug>.md` (or `.claude/sessions/YYYY-MM-DD-issue-<N>.md` for issue-linked sessions) using today's date and a kebab-case slug from the title. Use the Write tool.

4. **Structure the document** with skeleton frontmatter followed by the session body:

```markdown
---
session: <Title>
status: active
lane: <lane>        # omit for the main coding lane (default: build)
opened: <YYYY-MM-DD>
---

# Session: <Title> (ACTIVE)

## Problem

1-3 sentences. What's broken, missing, or needed? Why now? Include a concrete example if possible.

## Todo

- ⬜ First item
- ⬜ Second item
- ⬜ Third item

## Dependencies

- ✅ or ⬜ for each prerequisite — what must exist before this work can proceed
```

The `## Todo` list is the **spine of the document**. It must be:
- **Flat** — no subsection headings (no `### Phase 0`, `### Phase 1`). Just a single list.
- **Scannable** — one line per item, brief descriptions
- **Front and centre** — immediately after `## Problem`, before anything else

Detail sections are **appended below** as work progresses, in the same order as the todo items. Each detail section can reference its todo item. The result is a structured document that grows organically — the todo list is the index, the sections below are the content.

For PENDING sessions (scoped but not starting now), use `status: pending` in the frontmatter and `(PENDING)` in the heading.

5. **Keep it lean at creation**. The session doc grows during the session as decisions, results, and findings are added. Don't front-load with speculative sections. The following sections get **added as work progresses**, not at creation:
   - Architecture decisions (when a choice is made)
   - Results / metrics (when measured)
   - Gemini review feedback (when requested)
   - Comparison tables (when data exists)

6. **Bugs block** — when investigating data quality or code issues, log discovered bugs in the frontmatter as you find them. Don't batch at session close — add each bug as it's discovered so findings survive session compaction. Bugs are indexed into SQLite on session close/rebuild.

```yaml
bugs:
  - pattern: "Short description of the bug pattern"
    category: <diagnostic category or free text>
    module: <which module needs fixing>
    affected: <count of affected records, if known>
    fix: "Suggested fix approach"
    step: <owning step name, e.g. "Amending-law reader" — see the bug-raise skill>
    status: <open | fixed | moved>
```

For "fix bugs" sessions, query open bugs at the start:
```bash
sqlite3 .claude/sessions/sessions.db \
  "SELECT pattern, module, affected FROM open_bugs ORDER BY affected DESC;"
```

When fixing a bug from a previous session, add a `bugs` entry with `status: fixed` in the current session's frontmatter — the indexer picks up the latest status on rebuild.

## Step session (LAT Change Pipeline, or any planned multi-step workflow)

A session that runs one step of the LAT Change Pipeline for one family (steps and checks: `docs/lat-change-pipeline/WORKFLOW.md`). These rules come from the 2026-11-03 retrospective: two weeks on one family, sessions of 1,000+ lines, scope that grew mid-step, and pass rules that moved.

1. **Plan mode first.** Enter plan mode before any work. Before the plan is written, list what other steps parked for this one. Every item listed goes into the plan, as a todo, or as out of scope with a reason:
   ```bash
   gh issue list --label "step:<label>" --state open
   sqlite3 .claude/sessions/sessions.db "SELECT pattern, affected, session_id FROM open_bugs WHERE step='<Step name>';"
   ```
   (Jason 2026-11-25: the Sources step missed a parked bug that was only in the session index.) The plan states:
   - **Parked for this step:** each item above, with what the plan does with it.
   - **Aim:** one sentence, tied to `docs/lat-change-pipeline/AIMS.md`.
   - **Inputs and outputs:** tables and files read and written.
   - **Pass rule:** fixed now, and checked in code first (table rules, checked-row fixtures, catalogues, golden from inputs).
   - **Golden and fixtures:** frozen for the step.
   - **Out of scope:** above all, other steps' code.
   - **Time box,** and the machine time: each long run's minutes, recorded in the session and the meta row apart from session time (Waste, Water and Climate retrospective, 2026-12-01: a round must run in hours once production-fit; measure against that, never against a check line the process wrote).
   - **Round 4 (the final round) rules** (same retrospective, Decision 3):
     - every parked item above is closed in the step: a fix, or a known limit Jason decides; none goes out of scope only for being parked;
     - fixes are found once and batched, with one heavy check per batch, never one per fix;
     - the time box is 1 day, or 2 for the hard readers (Commencement, Amending-law);
     - groundwork (stamps, splits, procedures) found mid-round goes to the parking list for after the round, never a session between steps.
   - **Todos:** at most 8, each under one of the six phases: Measure, Find, Fix, Settle, Rebuild then fetch, Check and close (`docs/lat-change-pipeline/WORKFLOW.md`, "How a step is run").

   Jason approves it at ExitPlanMode. The todos go into the session as approved.
   The todo before the close check is the **Sources sweep**: `mix lat.sources --family F` (the gate), and `--fetch` for any document not held or stale, inside the approved plan (RULES `sources-fetch-failures-swept-each-step`; the retrospective's Decision 1, after six closes passed Sources 19–27 on as "inherited").
   The last todo before the close is the step's close check, `mix lat.step_close --family F --step S` (`session-close`, step 6b).
2. **Name, not code.** Title "<Family>: <Step name>" (e.g. "OH&S: Merge"); file `.claude/sessions/lat-change-pipeline/<date>-<family>-<step-name>.md`. No codes in anything written for Jason.
3. **Scope held.**
   - New work found mid-step goes to a `## Parking list` section, one line each with its owning step, never to the todos.
   - A bug in another step's code is raised with the `bug-raise` skill and parked; never fixed in-step unless Jason says so for that bug.
   - Changing the pass rule, golden or scope means a new plan, approved again.
4. **Small.**
   - Per-round logs (agent verdicts, batch notes, long tables) go to report files under `backend/data/reports/`; the session holds decisions, results and pointers.
   - The index warns over 300 lines.
   - A split is its own named session, never a letter suffix.
5. **Decisions** go to Jason in plain words, written in the session doc first:
   - the question;
   - the aim it bears on;
   - the options;
   - a recommendation.

   The terminal question points to it. The decision is recorded in `docs/lat-change-pipeline/RULES.md` if it is a rule.
6. **Agents** carry out approved plan items or run a step as a separate session. The plan names each part it delegates and the agent that does it (`.claude/agents/`; WORKFLOW "Models per part"): `fixer` (Fable) for the misreads of the Commencement, Amending-law, Feed and Extent readers and the Label fold; `summariser` (Haiku) for long run output; `clerk` (Sonnet) for paperwork and commits; the session itself (Opus 5.5) for the plan, decisions and pass/fail. **No agent QA or testing in a step** (Jason 2026-11-13): the pass is code alone, and a plan holds no agent check or sample. Whether an agent helps a family's final QA is decided at its retrospective.

## Resume a PENDING or SUSPENDED session

0. **Find the session** by querying the SQLite index (sessions may live in subdirectories that glob misses):
   ```bash
   sqlite3 .claude/sessions/sessions.db \
     "SELECT id, title, status, opened FROM sessions WHERE status IN ('suspended','pending') ORDER BY opened DESC;"
   ```
   The `id` column is the relative path to the session file (under `.claude/sessions/`). If the user names a specific topic, add `AND title LIKE '%keyword%'` to narrow results.

1. **Read the existing session file** thoroughly — understand what was done, what's outstanding, what's deferred.
2. **Change the status** in both the frontmatter (`status: active`) and the heading (`(ACTIVE)`).
3. **Review the work items** — confirm which are still relevant. Remove or update stale items.
4. **Check dependencies** — have they been resolved since the session was paused?
5. **Brief the user** on the current state: what's done, what's next, any blockers resolved.

## Lanes (concurrent Claudes)

Jason may run more than one Claude on this project at once, each on a separate thread of work. Each thread is a **lane**, named in session frontmatter as `lane: <name>`; no field means `lane: build`, the main coding lane.

- **One non-meta ACTIVE session per lane.** Before opening or resuming a session, find active ones with `grep -rl '^status: active' .claude/sessions` (the SQLite index lags until a rebuild) and resolve only those in your own lane.
- **Never close, suspend or edit another lane's session.** A finding for another lane goes to Jason or to a PENDING stub.
- **Shared working tree:** stage your own files by path — never `git add -A`, `git commit -a`, or a whole `.claude/sessions` directory. Another lane's uncommitted work can fail the pre-commit compile/credo checks; if it does, tell Jason rather than reaching for `--no-verify`.
- **Heavy runs** (corpus scripts, re-parses, scoreboards): ask Jason first — another lane may be running one.

## Conventions

- **File naming**: `YYYY-MM-DD-<slug>.md` — date is when the session opened, not when work started. The slug is a name, never a code (no `cv-s05f`)
- **Statuses**: `ACTIVE` (current work), `PENDING` (scoped but not started), `SUSPENDED` (started, paused with reason), `CLOSED` (done, has YAML frontmatter)
- **Work items**: `⬜` pending, `✅` done, `⏸️` deferred, `❌` abandoned
- **One session = one coherent piece of work**. If scope expands, split into a new session and link via depends_on/enables
- **Session docs are living documents** — update them as work progresses, don't batch updates at the end
- **Tick off items as you complete them**, not in bulk at session close

## What NOT to put in session docs

- Raw command output or logs (summarise the finding)
- Code snippets longer than 10 lines (reference the file path instead)
- Speculative future work beyond the current scope (create a PENDING session for that)
- Duplicate content from CLAUDE.md or skills
