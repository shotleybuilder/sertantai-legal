# Plan: Devkit: index master update (legal)

**Type:** ops. **Session:** resume the pending `.claude/sessions/devkit/2026-12-01-devkit-index-master-update.md`. **Version:** none, because legal is `roadmap=none` and this is a fleet devkit copy.

## Context

The drift check shows legal's INDEX column as DRIFT, and it is now the only red one. drift.sh passes INDEX only when `scripts/maintenance/session_index.py` is byte-identical to the hub master, `devkit/sessions/session_index.py`. The master is the same locally and on origin (md5 17d5021b).

The master has gained roadmap support (hub e34bf73):
- `--versions`;
- a `versions` table;
- a session's optional `version: "X.Y"`, validated against `.claude/versions/vX.Y.md`, but only when that directory exists.

Legal has no `.claude/versions/`, so the new checks don't apply to it.

**Dry run (read-only):** the master's `--check` on legal's root exits 0, and no legal session has a `version:` line. Baseline counts: 599 sessions, 1,234 bugs, 180 open.

## Scope

- **In:**
  - `scripts/maintenance/session_index.py`, replaced by the master byte for byte. `session-index.conf` (`max_lines=300`) is kept.
  - The session doc.
- **Out:**
  - editing the master;
  - creating `.claude/versions/`, since legal is `roadmap=none` (the hub's call, already made);
  - hub#221 (the roadmap brief), which `roadmap=none` answers. Comment on it only if you ask.
- **Cross-repo:** none.

## Pass rule (fixed)

1. `md5sum` of legal's copy equals the master's.
2. `--check` is clean.
3. The rebuild prints no `WARN: YAML parse error`. Sessions stay at 599, bugs at 1,234 and open bugs at 180, before and after.
4. `drift.sh --repo legal` shows INDEX PASS, with every other column as before.
5. The commit hooks pass; no `--no-verify`.

**The stop:** come back to you if the counts change, or if the master's `--check` flags any legal session.

## Todos (ops)

1. **Build:** resume the session doc (active, with this plan). Copy the master over legal's copy.
2. **Test:** run `--check` and the rebuild, and compare the counts.
3. **Verify:** `drift.sh --repo legal` shows INDEX PASS.
4. **Close:** commit by path, close the session, and push on your go.

## Runs that write

- The push (your go).
- No DB write; the index is the gitignored `sessions.db`.

## Time box

30 minutes.
