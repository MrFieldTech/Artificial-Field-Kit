# Session Reference: Refresh The Emil Kowalski Skills To 2.0.0

**Task:** `kowalski-update-v2`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-30 18:17:09 UTC
**Commits:** `3c754e5..95bad59` on `task/kowalski-update-v2`
**Companion:** none

## Current State

Release 2.14.0 mirrors emilkowalski/skills at `3ee2f06`; `bash check.sh`
passed on it.

## Decisions

- The slug is `kowalski-update-v2`, after upstream's 2.0.0 label. GRM /
  MRFIELDTECH, 2026-12-30.
- The Cloudflare and cybersecurity mirror updates belong to other sessions.
  GRM / MRFIELDTECH, 2026-12-30.

## Verified Facts

- Upstream merged `animate` into `emil-design-eng`, and
  `review-animations`, `find-animation-opportunities`, `remove-animations`
  and `animation-performance` into `improve-animations`. Source: `bash
  refresh.sh --diff emilkowalski-skills`.
- Upstream added `fix-layout-shift` and `ui-research`. Source: the same.
- `afk.sh update` removes a mirrored skill that upstream dropped. Source: a
  scratch repository updated from 2.13.0 to 2.14.0, 2026-12-30.

## Exact Values

- Release: `2.14.0`
- Upstream commit: `3ee2f06`, from `cdc447a`

## Artifacts

- `vendor/emilkowalski-skills/` and its `.upstream` record.

## Gotchas

- `fix-layout-shift` has the session install `playwright-core` in the
  project it checks and write its reports and videos under
  `out/layout-shift/`. Source: its `SKILL.md`.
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

- Mirrored at `3ee2f06` from 2026-12-30. Source: `vendor/emilkowalski-skills.upstream`.
