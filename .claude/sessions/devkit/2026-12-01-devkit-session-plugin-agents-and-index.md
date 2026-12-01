---
session: 'Devkit: session plugin, profile, agents and index'
type: ops
status: closed
opened: '2026-12-01'
closed: '2026-12-01'
issue: 205
outcome: success
summary: >
  Legal adopted the hub devkit's session plugin: /sertantai:session-start and /sertantai:session-close read
  legal's new .claude/session-profile.md, and the format moved to .claude/sessions/README.md. The local
  commands, clerk and summariser were retired for the shared ones, and session_index.py is the hub's
  master; drift PLUGIN, START, CLOSE, AGENTS and INDEX PASS, and #205 is closed.
decisions:
  - what: "Legal's committing clerk is retired for sertantai:clerk (Decision 1 a, Jason)"
    why: "A second same-name agent is the drift #205 removes; commits by path are seconds of the session's time"
    result: "The session commits and rebuilds the index; the clerk's legal rules moved to the profile's Secrets and Agent limits"
  - what: "Legal's format goes in a new .claude/sessions/README.md, the step rules in the profile's Extras"
    why: "The plugin reads 'the format' from a README legal did not have; the profile is injected into every start and close, so the step rules stay in view"
    result: "Nothing from the retired commands lost"
metrics:
  index: { sessions: 596, bugs: 1232, open_bugs: 178, check_items_fixed: 10, docs_fixed: 9 }
  drift: { plugin: PASS, start: PASS, close: PASS, agents: PASS, index: PASS }
lessons:
  - title: "A plugin installed mid-session is not loaded in that session"
    detail: "/sertantai:session-close was unknown to the session that installed the plugin; this close was run by hand from the skill's text. Restart before first use."
    tag: tooling
  - title: "The shared session-start is user-only"
    detail: "disable-model-invocation hides it from a model, so a fresh claude -p cannot list it; prove it by its profile injection, and by Jason's first live use."
    tag: tooling
artifacts:
  - .claude/settings.json
  - .claude/session-profile.md
  - .claude/sessions/README.md
  - scripts/maintenance/session_index.py
  - scripts/maintenance/session-index.conf
  - .gitignore
  - CLAUDE.md
  - docs/lat-change-pipeline/WORKFLOW.md
  - docs/lat-change-pipeline/DATA-ARCHITECTURE.md
depends_on:
  - 2026-12-01-devkit-git-hooks-and-housekeeping.md
enables:
  - "Devkit: auth keys and error tracking (#213, #211)"
  - "Round 4 step sessions via /sertantai:session-start"
---

# Session: Devkit: session plugin, profile, agents and index (CLOSED)

## Problem

The repos' session commands have drifted. The hub serves one shared `session-start` and `session-close` (plugin `sertantai`), five shared agents, and one `session_index.py`. Each repo keeps its differences in `.claude/session-profile.md` and `session-index.conf` (#205 and its two comments). The drift check on 2026-12-01 reads PLUGIN MISSING, START DRIFT:1, CLOSE DRIFT:4, AGENTS MISSING and INDEX DRIFT. This lands before round 4, because every round 4 step session starts from these commands.

## Todo

- ✅ Install the plugin, scope project (`claude plugin marketplace add …/devkit --scope project`, then `install sertantai@sertantai-devkit`); commit `.claude/settings.json`
- ✅ Write `.claude/session-profile.md` (Sessions, Scope, Agents, Checks, Docs, Extras, Stack, Secrets, Agent limits, Local agents). Take it from the local `session-start.md` and `session-close.md`, nothing lost. Extras carries:
  - step sessions (plan mode, parked bugs from gh and the index, pass rule, ≤8 todos by phase);
  - the round 4 rules and the Sources sweep todo (added 2026-12-01);
  - step close 6b (fetch-only Sources failures are the closing step's own) and the four-table step report;
  - lanes, the bugs block, resume by index query; never `--no-verify` (2026-12-01)
- ✅ Write `.claude/sessions/README.md`, legal's format: the creation skeleton and closing frontmatter now in the local commands (bugs block with `step:`, metrics, tagged lessons, `depends_on`), the step sessions' six phases, `type` optional (step sessions carry none). The plugin's skills read "the format" from it, and legal has none yet
- ✅ Delete the local `session-start.md` and `session-close.md`; point CLAUDE.md, the READMEs and the skills (`bug-raise`, step skills, WORKFLOW) at `/sertantai:session-start` and `/sertantai:session-close`; keep `deploy`, `lrt-scrape`, `github-create-issue` and both `session-definition-*`
- ✅ Agents (decision for Jason): `summariser` moves to `sertantai:summariser`. `clerk`: ours commits and rebuilds the index, and the fleet's never touches git, so either move (the session commits, by path) or keep it as a local agent with the reason. `fixer` and `reviewer` are listed as local agents
- ✅ Session index: copy the hub's master `session_index.py` byte-identical; `session-index.conf` with `max_lines=300`; run `--check` and fix its list (unquoted `: ` in artifacts and enables items, `depends_on` not a list, a closed session missing `closed` and `outcome`)
- ✅ Proof: a fresh session's `/sertantai:session-start` shows the profile; the agent list shows `sertantai:*` with no plain copies of the five; `devkit/drift.sh --repo legal` shows PLUGIN, START, CLOSE, AGENTS and INDEX PASS
- ✅ Close #205 with the commits (closed 2026-12-01 with a comment naming them)

## Dependencies

- ✅ `2026-12-01-devkit-git-hooks-and-housekeeping.md` first (the hub's order; its commits go through the new hooks)

## Decision 1: the clerk agent

**Question:** legal's `clerk` ticks todos, writes bug entries, rebuilds the index and commits named paths. The plugin's `sertantai:clerk` has no shell: it writes long paperwork from dictation and never touches git. Which does legal keep?

**Aim:** the round 4 step sessions run fast and the repos stop drifting (#205).

**Options:**
- (a) **Move to `sertantai:clerk`.** The session itself commits by path and rebuilds the index, as it mostly does now. Legal's clerk rules (no effect ids, other lanes, bug entries per bug-raise) go into the profile's Agent limits and Extras. AGENTS passes with no exemption.
- (b) **Keep legal's clerk as a local override,** listed under `## Local agents` with the reason. The drift check shows it as exempt. Two clerks are listed, and the bare name reaches ours.

**Recommendation:** (a). Commits are a few seconds of the session's own time; a second same-name agent is the drift #205 exists to remove.

**Decided (Jason 2026-12-01): (a),** move to `sertantai:clerk`.

## Results

- **Index** (f1d4cac1): the hub's master copied byte-identical, `session-index.conf` `max_lines=300`. `--check` listed 10 items in 9 docs (6 unquoted `: ` list items, one `depends_on` string, LH-04 missing `closed` and `outcome`, set to 2026-10-08 and partial from its git history); all fixed, `--check` clean. Old and new copies index the same 596 sessions, 1,232 bugs and 178 open bugs, `open_bugs` row for row.
- **Plugin and profile** (75b5ce73): `sertantai@sertantai-devkit` enabled at project scope. Legal had no format README, so `.claude/sessions/README.md` now holds the creation skeleton, the bugs block, the closing frontmatter and the definition-session extras from the retired commands; the profile holds the step session, step close and report, lanes and commits. Local `session-start`, `session-close`, `clerk` and `summariser` removed; references repointed (CLAUDE.md, WORKFLOW, DATA-ARCHITECTURE, 11 skills, the plan standard, github-create-issue).
- **Agents:** Decision 1 (a). The clerk's legal rules (effect ids, other lanes, stage by path) are in the profile's Secrets and Agent limits. The shared summariser has no `/usr/bin/python3` for JSON; it reads JSON with Read and grep.
- **Proof:** `drift.sh --repo legal`: PLUGIN, START, CLOSE, HOUSEKEEPING, INDEX and AGENTS PASS (DEPLOY, ERRORS, VERSIONS are the next two devkit sessions'). A fresh `claude -p` session lists `sertantai:clerk`, `sertantai:summariser`, `sertantai:code-reviewer`, `sertantai:plan-reviewer`, `sertantai:debugger`, `fixer`, `reviewer`, with no plain copies, and `sertantai:session-close`. `sertantai:session-start` is user-only (`disable-model-invocation`), so a model cannot list it; its profile injection (`cat "$CLAUDE_PROJECT_DIR/.claude/session-profile.md"`) prints the profile. The first live use is the next session Jason opens.

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
| 2026-12-01 | `claude -p` (fresh session) | Haiku | List the agents and session commands it sees | small | as above |


## Outcome

- PASS: `drift.sh --repo legal` PLUGIN, START, CLOSE, HOUSEKEEPING, INDEX and AGENTS (DEPLOY, ERRORS, VERSIONS belong to the next two devkit sessions).
- PASS: `session_index.py --check` clean; old and new index identical on open bugs.
- PASS: a fresh session lists the shared agents and no plain copies of the five.
- #205 closed. No parking list. No plan file (a pending session resumed without re-planning), so none copied.
- Docs changed: CLAUDE.md, WORKFLOW (models per part, the step process's home), DATA-ARCHITECTURE, the check skills, `.claude/sessions/README.md` (new), `.claude/session-profile.md` (new).
