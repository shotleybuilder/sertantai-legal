# Session profile: sertantai-legal

Read by the shared `/sertantai:session-start` and `/sertantai:session-close`, and by the shared agents `sertantai:*` (devkit plugin `sertantai`, master in `sertantai-hub/devkit/`). It adds to their steps, never removes one. Taken from legal's own `session-start` and `session-close` commands, retired 2026-12-01 (#205).

## Sessions
- Dir: `.claude/sessions/` or a topic folder in it (`lat-change-pipeline/`, `devkit/` …), `YYYY-MM-DD-<slug>.md` (`YYYY-MM-DD-issue-<N>.md` for one issue). Format, the bugs block and the closing frontmatter: `.claude/sessions/README.md`.
- Index: the hub's master copy, never edited here; legal's setting is in `scripts/maintenance/session-index.conf`. `/usr/bin/python3 scripts/maintenance/session_index.py --check` must be clean. Then `/usr/bin/python3 scripts/maintenance/session_index.py` rebuilds `sessions.db` (gitignored); read its output: a `WARN: YAML parse error` drops the session and its bugs from the index.
- Find: pending and suspended sessions by the index (`SELECT id, title, status, opened FROM sessions WHERE status IN ('suspended','pending')`); active ones by `grep -rl '^status: active' .claude/sessions` (the index lags).
- Plans: the close copies the plan into `.claude/plans/<name>.md`.
- After close, optional (only when Jason asks): `/housekeeping`.

## Scope
Name the modules, mix tasks, tables, migrations and Svelte routes that are in, and what is out. For the LAT Change Pipeline, scope is one step for one family, never another step's code (Extras, Step session). Cross-service: sertantai-compliance reads the same dev database (`sertantai_legal_dev`, :5436) and takes reference data by the delta sync; fractalaw by Zenoh (:7447) — or "none".

## Agents
- Planned freely: `sertantai:summariser` (Haiku) for long run output; `sertantai:clerk` (Sonnet) for large paperwork from dictation only. The session itself makes every commit (by path) and every index rebuild (Jason 2026-12-01: legal's committing clerk retired).
- Named in an approved plan: `fixer` (Fable, local) for one class of the Commencement, Amending-law, Feed or Extent reader or the Label fold, only when the session cannot land the fix, on Jason's approval with reasons; `reviewer` (Fable, local) for a document against one standard in `.claude/review-standards/`.
- Only when Jason asks: `sertantai:code-reviewer`, `sertantai:plan-reviewer`, `sertantai:debugger` (Fable); `gemini-review` (the skill, gemini-2.5-flash; reports to `backend/data/code-reviews/`).
- **No agent QA or testing in a step session** (Jason 2026-11-13): the pass is code alone, and a plan holds no agent check or sample. One agent pass at most, at a round's retrospective.
- Record each call in the doc's "Agent use" table.

## Stack
Read by the plugin's agents.
- An Elixir/Phoenix/Ash backend (`backend/`): UK/AU legislation scraping, LAT parsing, definitions, the LAT Change Pipeline (`lib/sertantai_legal/change_vocabulary/`, `lat_*` mix tasks), Zenoh publishing to fractalaw. Local only, not deployed (Jason 2026-12-01: `deploy=none` in the hub's `devkit/fleet.conf`; no deploy scripts; reference data reaches production by the delta sync, the `prod-data-sync` skill).
- A SvelteKit/TypeScript admin frontend (`frontend/`).
- PostgreSQL in Docker (`docker-compose.dev.yml`), port 5436, database `sertantai_legal_dev`, shared with sertantai-compliance. `uk_lrt` and `lat` are views over partitioned `legal_register` and `legal_articles`.
- Stored legislation.gov.uk XML: `backend/data/cache/clml/` (read offline; never re-fetch the corpus). Reports: `backend/data/reports/`.
- Commands: `mix` from `backend/`, `npm` from `frontend/`, `/usr/bin/python3` (never bare `python3`), `psql -h localhost -p 5436 -U postgres -d sertantai_legal_dev`.
- Search: `backend/lib/`, `backend/test/`, `backend/config/`, `backend/priv/repo/`, `frontend/src/`, `scripts/`, `docs/` (pipeline: `docs/lat-change-pipeline/`; read its README and RULES first).

## Secrets
`.env*` (except the tracked `frontend/.env.development`), `GEMINI_API_KEY`, database URLs with credentials, `/etc/nas-creds`, the GlitchTip tokens (`~/.config/sertantai/glitchtip-*-token`), and the contents of `~/.config/sertantai/tenant-names` (never print it). Not a secret but treated as one: a legislation.gov.uk effect id (`key-` followed by 32 hex characters) trips GitHub's push protection; quote only its last six characters, never write a whole one into a file or commit message.

## Agent limits
- Never write to the dev database without Jason's go: no `mix ash.reset`, `ash_postgres.drop`, `ecto.rollback`, applies, re-parses or rebuilds. Never `docker-compose down` (only `stop`). Never `DROP VIEW uk_lrt` (its INSTEAD OF triggers go with it). Never `mix sync.run --clean`.
- Never fetch from legislation.gov.uk or run a corpus-wide or long run (re-parse, re-read, rebuild, scoreboard, step close) without Jason's go; heavy runs go under `systemd-run --user --scope -q -p MemoryMax=14G -p MemorySwapMax=0`.
- Never bare `mix credo diff`: use `scripts/maintenance/credo-diff.sh` (each bare run leaves a 170 MB clone in RAM-backed /tmp).
- Never edit frozen expectations (golden, held catalogue expectations, `labels.json`, checked rows) or a step's pass rule.
- Never edit, close or suspend another lane's session (frontmatter `lane:`). Stage by path; never leave anything staged (the index is shared with other lanes).
- Never name a tenant or customer other than the code name QQ.

## Checks
- From `backend/`: `mix test` (or the plan's targeted tests), `mix format --check-formatted`, `mix compile --warnings-as-errors`, `scripts/maintenance/credo-diff.sh` (the Credo ratchet: complexity 9, nesting 2, arity 8), `mix ash.codegen --check`.
- From `frontend/`: `npm run check`, `npm test`.
- A LAT Change Pipeline step: its pass rule's gates, and `mix lat.step_close --family "F" --step "S"` (Extras, Step close).
- Session docs: `/usr/bin/python3 scripts/maintenance/session_index.py --check`.

## Docs
CLAUDE.md, `docs/lat-change-pipeline/` (RULES for a decided rule, DATA-ARCHITECTURE for a table or flow, GLOSSARY for a term, WORKFLOW for the process), `docs/README.md` (the index), the skills in `.claude/skills/`, `.claude/review-standards/`, `.claude/sessions/README.md`. A change compliance reads (shared tables, the delta sync) names the compliance follow-up.

## Local agents
- `fixer`: legal-only (Fable), fixes one class in a hard LAT Change Pipeline step from an approved plan item; no plugin agent of that name.
- `reviewer`: legal-only (Fable), reviews a document against one of legal's `.claude/review-standards/`; no plugin agent of that name.

## Extras

### Lanes (concurrent Claudes)
- Jason may run more than one Claude at once, each a lane, named in frontmatter as `lane: <name>`; none means `build`. One non-meta ACTIVE session per lane: resolve only active sessions in your own lane.
- Shared working tree: `git commit -m "…" -- <paths>`; never `git add -A`, `git commit -a` or a whole `.claude/sessions` directory. If another lane's uncommitted work fails a hook, tell Jason; never `--no-verify`.
- Heavy runs: ask Jason first; another lane may be running one.

### Step session (LAT Change Pipeline: one step for one family; `docs/lat-change-pipeline/WORKFLOW.md`)
From the 2026-11-03 retrospective (two weeks on one family, 1,000+ line sessions, scope that grew, pass rules that moved) and the Waste, Water and Climate retrospective (2026-12-01).
- **Title and file:** "<Family>: <Step name>" (e.g. "OH&S: Merge"), `.claude/sessions/lat-change-pipeline/<date>-<family>-<step-name>.md`. Names, never codes, in anything Jason reads.
- **Before the plan, list what other steps parked for this one,** and put every item in the plan as a todo or as out of scope with a reason (Jason 2026-11-25: Sources missed a bug only in the index):
  `gh issue list --label "step:<label>" --state open` and `sqlite3 .claude/sessions/sessions.db "SELECT pattern, affected, session_id FROM open_bugs WHERE step='<Step name>';"`
- **The plan states,** besides the plugin's items:
  - **Parked for this step:** each item above and what the plan does with it.
  - **Aim:** one sentence tied to `docs/lat-change-pipeline/AIMS.md`.
  - **Inputs and outputs:** tables and files read and written.
  - **Pass rule:** fixed now, checked in code first (table rules, checked-row fixtures, catalogues, golden from inputs). **Golden and fixtures** frozen for the step.
  - **Out of scope:** above all, other steps' code.
  - **Time box and machine time:** each long run's minutes, recorded in the session and the round meta's row apart from session time. A round must run in hours once production-fit; measure against that, never against a check line the process wrote.
  - **Todos:** at most 8, each under one of the six phases: Measure, Find, Fix, Settle, Rebuild then fetch, Check and close. The todo before the close check is the **Sources sweep**: `mix lat.sources --family F` (the gate), and `--fetch` for any document not held or stale, inside the approved plan (RULES `sources-fetch-failures-swept-each-step`). The last todo before the close is the step close check.
- **Round 4 (the final round) rules** (Waste, Water and Climate retrospective, Decision 3):
  - every parked item is closed in the step: a fix, or a known limit Jason decides; none goes out of scope only for being parked;
  - fixes are found once and batched, with one heavy check per batch, never one per fix;
  - the time box is 1 day, or 2 for the hard readers (Commencement, Amending-law);
  - groundwork (stamps, splits, procedures) found mid-round goes to the parking list for after the round, never a session between steps.
- **Scope held:** new work found mid-step goes to `## Parking list` with its owning step. A bug in another step's code is raised with the `bug-raise` skill and parked, never fixed in-step unless Jason says so for that bug. Changing the pass rule, golden or scope means a new plan, approved again.
- **Agents:** the plan names each delegated part and its agent (WORKFLOW "Models per part"); the session itself (Opus) makes the plan, the decisions and pass/fail.

### Step close (at `/sertantai:session-close`, before the frontmatter is written)
- **The close check:** `mix lat.step_close --family "F" --step "<Step name>"` (read-only, minutes; ask Jason first, as for any run). It re-runs every gate up to the step, the checked rows and the family's stale laws, and exits non-zero on any failure. Record its lines in the session.
- A failure is parked with the owner it names (`bug-raise`), never fixed in the closing step, with one exception: a Sources failure that is only a fetch (documents not held or stale) is the closing step's own: run the sweep, never pass it on as "inherited" (#217). The step closes only on PASS, or with each failure parked and Jason told.
- **The step report** (Jason 2026-11-19), in the terminal and written into the session as `## Step report`. Four tables, plain words, no codes:
  1. Verdict and pass rule: PASSED / FAILED; one row per pass-rule item, ✅ or ⚠️, with the figure.
  2. The phases as run: what happened in each of the six.
  3. Decisions, in plain words: the question, what was chosen, what it means for Jason.
  4. Bugs by owner: this step fixed; this step left open (sized); passed to other steps; inherited (from `mix lat.step_close`'s "Bugs by owner" lines).

  Jason reads only this report; the session doc is Claude's log, never point him at it.

### Commits and pushes
- Never `--no-verify` (Jason 2026-12-01). A docs-only commit runs only the light checks (seconds); any other runs the full checks. Commit code alone and check it passed; session docs separately.
- Before a push, list `origin/main..HEAD` (other lanes' commits too); after it, check what GitHub received.
- Results go in session docs, not GitHub issue comments, unless Jason asks.
