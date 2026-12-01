# Session Reference: Flag Project Instructions Updates

**Task:** `project-instructions`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-01 02:22:04 UTC
**Commits:** `064b291..bd6f184` on `task/project-instructions`
**Companion:** none

## Current State

Release 2.9.0 is merged into `preview`, not into `main`, which waits for
MrFieldTech to ask.

## Decisions

- The Project instructions text is the kit-owned file
  `.claude/afk/templates/project-instructions.txt`, raised only when new
  or changed. MrFieldTech, 2026-12-01.
- The coordinator compares a thread's `Project instructions:` block with
  the Project's instructions and replaces them when they differ, telling
  the owner in one line; it gives the block to the owner only when it
  cannot edit them. MrFieldTech, 2026-12-01.
- The instructions keep one read-only thread per repository, `[ACRONYM]
  Read Only Inquiries`. MrFieldTech, 2026-12-01.
- The developer prefix stays in the instructions, and the session fills
  it in from them. MrFieldTech, 2026-12-01.

## Verified Facts

- `afk.sh install` adds the checklist item on a first install and when
  the installed copy differs, and not on a repeat install. Source:
  `bash check.sh`, which passes.

## Exact Values

- The checklist item opens: `When this session is a thread of a Claude Code Project: the Project instructions`

## Artifacts

- `.claude/afk/templates/project-instructions.txt`, `afk.sh`'s
  `project_instructions`, Project threads in `HOUSE.md`, First Run item 5
  in `session-open`, `README.md`, `check.sh`, `CHANGELOG.md` 2.9.0.

## Gotchas

- A repository on a release before 2.9.0 has no copy of the file, so its
  first update to 2.9.0 always raises the instructions.

## Flagged As Unverified

- That a coordinator whose instructions predate 2.9.0 acts on a
  `Project instructions:` block. Verified by: the first update in another
  repository.

## Open Questions

None.

## Credentials

None.

## Subjects

### Claude Code Project instructions

**Slug:** `project-instructions`
**Kind:** process

- The text lives in `.claude/afk/templates/project-instructions.txt`, and
  `README.md` quotes it. Source: `check.sh`.
