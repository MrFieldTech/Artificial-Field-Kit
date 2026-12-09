# Session Reference: Have The Coordinator Post Status Check-Ins

**Task:** `status-check-in`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-09 19:09:35 UTC
**Commits:** `4c3d9f2..2714588` on `task/status-check-in`
**Companion:** none

## Current State

Release 2.12.0 is merged into `preview`. Not promoted into `main`.

## Decisions

- While any thread is open, the coordinator posts the owner a short
  check-in about every 10 to 15 minutes, even when nothing needs them: one
  or two lines on what is running, what finished, and either "nothing is
  waiting on you" or exactly what is; skipped when the owner wrote in the
  last minute, stopped when no thread is open. It is the coordinator's
  alone, and threads post none. MrFieldTech, 2026-12-09.

## Verified Facts

- `bash check.sh` passes at 2.12.0. Source: the run in this session.
- `bash refresh.sh --check` reported `emilkowalski-skills cdc447a..1251a9d
  available` and every other mirror `current`. Source: the run in this
  session.

## Exact Values

- The new clause: `while any thread is open, post me a short check-in about every 10 to 15 minutes, even when nothing needs me, one or two lines saying what is running, what finished, and either "nothing is waiting on you" or exactly what is, skipped when I wrote in the last minute and stopped when no thread is open; this check-in is the coordinator's alone, and threads post none.`

## Artifacts

- `.claude/afk/templates/project-instructions.txt`, `README.md`, Project
  threads in `HOUSE.md`, `CHANGELOG.md` 2.12.0, `VERSION`.

## Gotchas

None.

## Flagged As Unverified

- Whether a coordinator can wake itself on a timer to keep the check-in
  going while no one writes.

## Open Questions

None.

## Credentials

None.

## Subjects

### Claude Code Project instructions

**Slug:** `project-instructions`
**Kind:** process

- From 2.12.0 the coordinator posts a status check-in about every 10 to
  15 minutes while any thread is open. Source:
  `.claude/afk/templates/project-instructions.txt`.
