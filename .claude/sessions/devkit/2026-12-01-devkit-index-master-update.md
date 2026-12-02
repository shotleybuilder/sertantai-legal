---
session: 'Devkit: index master update'
type: ops
status: pending
opened: '2026-12-02'
---

# Session: Devkit: index master update (PENDING)

## Problem

The hub's `session_index.py` master changed (hub e34bf73: it reads `.claude/versions` roadmaps), so drift shows legal's INDEX DRIFT. Legal's copy must be the master byte for byte, with `--check` clean. From the deploy-and-versions parking list (2026-12-01).

## Todo

- ⬜ Build: copy the hub's `devkit/session_index.py` master over `scripts/maintenance/session_index.py`; keep `session-index.conf`
- ⬜ Test: `--check` clean; rebuild the index with no `WARN: YAML parse error`; open bugs count unchanged
- ⬜ Verify: `drift.sh --repo legal` INDEX PASS
- ⬜ Close: commit by path

## Dependencies

- ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md`
