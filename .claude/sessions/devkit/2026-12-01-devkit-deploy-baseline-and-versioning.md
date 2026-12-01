---
session: 'Devkit: deploy baseline and versioning'
status: pending
opened: '2026-12-01'
issues: [204]
---

# Session: Devkit: deploy baseline and versioning (PENDING)

## Problem

The hub has one deploy baseline for the fleet: shared `devkit/deploy/lib.sh`, a per-repo `deploy.conf`, staged scripts, and `/sertantai:deploy` as an ops session. Versioning puts the app's semver on the image label. Both briefs are comments on #204. Legal's `scripts/deployment/` is the older split set (`build-backend.sh`, `build-frontend.sh`, `push-*.sh`, `deploy-prod.sh`). The drift check reads DEPLOY MISSING.

## Todo

- ⬜ Decision for Jason, first: CLAUDE.md says legal is "local only, not deployed to production", yet the `deploy` and `production-deployment` skills exist. Is legal deployed? If not, ask the hub to mark DEPLOY not applicable for legal, and stop here
- ⬜ Adopt the baseline: copy `lib.sh`; `deploy.conf` from `deploy.conf.example`; `build.sh`, `push.sh`, `test-container.sh`, `deploy-dev.sh`, staged `deploy-prod.sh` sourcing it (the hub's `scripts/deployment/` as the example); retire the split set
- ⬜ Versioning: `release.sh` byte-identical; `VERSION_MIX="backend/mix.exs"`, `VERSION_PACKAGES="frontend/package.json"`; the version label in `build.sh`, `require_version_label` in `push.sh`; the CI "Release versions match" step; `CHANGELOG.md` with `## [Unreleased]`
- ⬜ The first deploy on the new scripts runs in dev first, as its own ops session (`/sertantai:deploy`), each stage on Jason's go
- ⬜ Proof: `devkit/drift.sh --repo legal` shows DEPLOY PASS; close #204's deploy part

## Dependencies

- ⬜ `2026-12-01-devkit-session-plugin-agents-and-index.md` (`/sertantai:deploy` comes with the plugin)
