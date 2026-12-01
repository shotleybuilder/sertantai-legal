End-of-work housekeeping for sertantai-legal: find what is stale, unpushed, open or eating disk, then clear it with Jason's go. **Read-only until Jason picks.** Run it after a session closes, after a pipeline round's retrospective (WORKFLOW "Running a new family", item 14), or when Jason asks "anything to tidy?".

Scope: this repo, its dev database (port 5436), the NAS snapshots, and this machine's temp space. Other repos (hub, compliance, auth) are **reported, never touched**.

## 1. Scan (read-only)

Collect the results into one table: item, size or count, owner, suggestion.

1. **Sessions.**
   - Find open sessions: `grep -rl '^status: \(active\|pending\|suspended\)' .claude/sessions` (subdirectories included).
   - An active session that is finished needs closing.
   - An obsolete pending stub is closed with a reason.
   - Uncommitted session docs need committing, by path.
   - Respect lanes: never touch another lane's session.
2. **Git.**
   - `git status --short` and `git log --oneline origin/main..HEAD`, across both lanes.
   - Nothing may be left staged: `git diff --cached --name-only`.
3. **GitHub issues.**
   - List them: `gh issue list --state open`, and the `devkit-drift` label above all.
   - For each one, check whether recent work did it (search commits and session docs for `#N`).
   - Mark each done, partly done, still open, or a feature.
4. **Database.**
   - Ad hoc tables in `public` that are not the schema's: `lat_reparse_*`, snapshot or restore tables.
   - Run `select tablename from pg_tables where schemaname='public' and (tablename like 'lat_reparse%' or tablename like '%_snapshot%' or tablename like '%restore%')`.
   - Restore points belong on the NAS, never in the DB (memory: backup finesse).
5. **NAS** (`/mnt/nas/sertantai-data/data/snapshots/`).
   - The age of `latest/manifest.json`.
   - How many restore points there are, and their total size.
   - The archive's size.
   - Suggest pruning restore points older than 7 days, keeping any switch-over restore point.
6. **Files.**
   - The Credo-diff clones in `/tmp` and the RAM-backed tmp (`scripts/maintenance/credo-diff.sh` should leave none).
   - Old session scratchpads under `/tmp/claude-1000/`.
   - `frontend/test-results` and `frontend/playwright-report`.
   - Stray `.env.bak*` inside the repo, which risks a secrets commit.
   - Large gitignored reports under `backend/data/reports/` that are older than the last round.
7. **Running processes.**
   - Stray `mix phx.server`, `mix lat.*`, `vite` or `beam.smp` processes from earlier runs (`ps -eo pid,etime,cmd | grep -E 'beam|vite'`).
   - Leftover `systemd-run --user` scopes (`systemctl --user list-units --type=scope`).
   - The Phoenix server that hosts Zenoh on :7447 is not stale: never stop it mid-publish.
8. **Hooks and session index.**
   - `git config core.hooksPath` must be `.githooks`. If it is not, run `.githooks/setup.sh`, on Jason's go.
   - `.githooks/sertantai-light.sh` must match the hub's master: `~/Desktop/sertantai-hub/devkit/drift.sh --repo legal`, read-only.
   - Report whether `~/.config/sertantai/tenant-names` has any names. If it is empty, the tenant-name scan is off.
   - `/usr/bin/python3 scripts/maintenance/session_index.py --root .` must report no YAML warning. A warning means a session's bugs are missing from the index, and the doc gets fixed.
9. **Memory.** Look for any durable fact learned (a decision, a new rule from Jason) that belongs in auto-memory and is not there yet.

## 2. Report and ask

Show the table in three groups:
- **Must:** unpushed commits, staged or uncommitted docs, open sessions, secrets at risk.
- **Should:** stale tables, restore points, files and processes; issues to close.
- **Report only:** other owners.

Then ask with **AskUserQuestion** (multi-select). Every deletion, push, issue comment or close, and DB drop is Jason's go.

## 3. Act on the picks

- Delete by exact name, never by broad prune. Never `docker-compose down`, and never a named volume.
- Commit by path. Push only with the go, after listing `origin/main..HEAD`; then verify what GitHub received.
- Issue comments say what was done, with the commits. Close an issue only with the go.
- Update memory.

## 4. Confirm

Re-run the parts of step 1 that changed. Then report:
- what was cleared, with sizes;
- what is left, and why;
- the git state: whether any commits are unpushed.
