# Session Reference: Keep The Host Prefix Rule To Project Threads

**Task:** `scope-host-prefix`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-01 00:11:55 UTC
**Commits:** `65d43f0..edec58c` on `task/scope-host-prefix`
**Companion:** none

## Current State

Release 2.6.1 keeps 2.5.0's host prefix rule to project threads and
defines a missing Title prefix key as none. `bash check.sh` passes.

## Decisions

- Fix both edge cases as 2.6.1 and promote `preview` to `main`.
  GRM / MRFIELDTECH, 2026-12-01.

## Verified Facts

- Outside a project thread, 2.5.0's Developers rule refused a `claude/`
  branch prefix that a developer may have set themselves. Source: the
  2.5.0 text of `HOUSE.md`.

## Exact Values

- Release: `2.6.1`

## Artifacts

- `HOUSE.md`: Developers and Titles.

## Gotchas

- `AFK_PRIVATE_TERMS` was not set, so private terms were not checked.

## Flagged As Unverified

- Whether Claude Code's default Branch prefix is `claude`. Verified by:
  Claude Code's settings documentation.

## Open Questions

None.

## Credentials

None.

## Subjects

None.
