# Session Reference: Resolve The Idle Read Only Thread

**Task:** `resolve-idle-readonly`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-01 06:07:07 UTC
**Commits:** `f00e38d` on `task/resolve-idle-readonly`
**Companion:** none

## Current State

Release 2.11.0 is merged into `preview`. Not promoted into `main`.

## Decisions

- The read-only inquiry thread is resolved when idle and reopened for the
  next question. MrFieldTech, 2026-12-01.
- A merge to the default branch asked for in a thread's opening request
  does not count for `session-close` step 9; the rule stays as it is.
  MrFieldTech, 2026-12-01.

## Verified Facts

- `bash check.sh` passes at 2.11.0. Source: the run in this session.
- `bash refresh.sh --check` reported every mirror `current`. Source: the
  run in this session.

## Exact Values

- The new wording: `which never creates branches or writes to the repository, is resolved when idle, and is reopened for the next question`

## Artifacts

- `.claude/afk/templates/project-instructions.txt`, `README.md`, Project
  threads in `HOUSE.md`, `CHANGELOG.md` 2.11.0, `VERSION`.

## Gotchas

None.

## Flagged As Unverified

None.

## Open Questions

None.

## Credentials

None.

## Subjects

### Claude Code Project instructions

**Slug:** `project-instructions`
**Kind:** process

- From 2.11.0 the read-only inquiry thread is resolved when idle and
  reopened for the next question. Source:
  `.claude/afk/templates/project-instructions.txt`.
