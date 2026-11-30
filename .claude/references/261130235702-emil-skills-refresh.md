# Session Reference: Refresh The Mirrored Design Skills

**Task:** `emil-skills-refresh`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-11-30 23:57:02 UTC
**Commits:** `7e22222..0e41495` on `task/emil-skills-refresh`
**Companion:** none

## Current State

Release 2.6.0 mirrors emilkowalski/skills at `cdc447a`; `bash check.sh`
passes and `bash refresh.sh --check` reports it current.

## Decisions

- Update the mirror now, as its own release. GRM / MRFIELDTECH, 2026-11-30.

## Verified Facts

- Upstream added `skills/ask-emil/` and `.claude-plugin/` between `f7ce8c0`
  and `cdc447a`. Source: `bash refresh.sh --changes emilkowalski-skills`.

## Exact Values

- Release: `2.6.0`
- Upstream commit: `cdc447a`

## Artifacts

- `vendor/emilkowalski-skills/` and its `.upstream` record.

## Gotchas

- `AFK_PRIVATE_TERMS` was not set, so private terms were not checked.

## Flagged As Unverified

None.

## Open Questions

None.

## Credentials

None.

## Subjects

### emilkowalski/skills mirror

**Slug:** `emilkowalski-skills`
**Kind:** project

- Mirrored at `cdc447a` from 2026-11-30. Source: `vendor/emilkowalski-skills.upstream`.
