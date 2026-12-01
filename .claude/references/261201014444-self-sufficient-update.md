# Session Reference: Make Updates Self Sufficient

**Task:** `self-sufficient-update`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-01 01:44:44 UTC
**Commits:** `4ca1154..28f6007` on `task/self-sufficient-update`
**Companion:** none

## Current State

Release 2.8.0 is merged into `preview`, not into `main`, which waits for
MrFieldTech to ask.

## Decisions

- `afk.sh update` brings a repository to the current release in one
  pass, reading its current state, and prints one checklist of what only
  a session can do; `CHANGELOG.md` is history, not steps. MrFieldTech,
  2026-12-01.
- Close into `preview` only; merge `preview` into `main` only when asked.
  MrFieldTech, 2026-12-01, correcting the coordinator's first brief.
- With State file format `kit templates`, the text above the first
  section of `TASKS.md` and `HANDOFF.md` is rewritten from the template.
  GRM / MRFIELDTECH, 2026-12-01.

## Verified Facts

- At 2.7.0, `afk.sh update` changed no project-owned file but the
  `AGENTS.md` pointer and, from 1.x, the `CLAUDE.md` import. Source:
  `.claude/afk/afk.sh` at `a12a9e5`.
- This repository's `TASKS.md` lacked the two field lines 2.7.0 added to
  the template. Source: `diff` against `.claude/afk/templates/TASKS.md`.
- `bash check.sh` passes at `28f6007`. Source: the command.

## Exact Values

- Release: `2.8.0`; update slug `afk-update-2-8-0`.
- Checklist heading the update prints: `Left for the session, the whole
  of what this update requires:`.

## Artifacts

- `.claude/afk/afk.sh`: `bring_up_to_date` and the functions it calls,
  run by `install` when the repository already had the kit.
- `check.sh` section 6: an update from a repository several releases
  behind.
- `README.md` Update section, `CHANGELOG.md` 2.8.0, a `CLAUDE.md` project
  rule.

## Gotchas

- `check.sh` greps the 1.x move's output; a checklist line mentioning
  `.claude/references/` tripped a loose `grep -q 'references'`, now
  anchored to the file list.

## Flagged As Unverified

- No real repository has run 2.8.0's update. Verified by: the first one
  to update.

## Open Questions

None.

## Credentials

None.

## Subjects

None.
