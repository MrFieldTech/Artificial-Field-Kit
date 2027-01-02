# Session Reference: Keep Threads With Attachments On Session Open

**Task:** `coord-thread-fail`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2027-01-01 22:06:45 UTC
**Commits:** `c7a48fb..9fdc498` on `task/coord-thread-fail`
**Companion:** none

## Current State

Release 2.17.0 is built and passes `bash check.sh`. The owner asked for the
merge into `preview` and not for one into `main`.

## Decisions

Each by GRM / MRFIELDTECH, 2027-01-01:

- The fix is wording in the Project instructions and the kit's rules, with no
  Claude Code hook.
- A thread opens an attached file only after claiming the task's branch, or
  earlier only when no slug was given and the file is needed to choose the
  task.
- While a question holds up the claim, a thread may research the request and
  reports nothing until the claim.
- The emilkowalski skills update ships in this task's release.

## Verified Facts

- A thread opened with `/session-open <slug>` and an attached file planned to
  read the file and recommend changes, with no claim or round of questions in
  its checklist. Source: the owner's screenshot, 2026-12-31.
- A thread opened with `/session-open <slug>` and no attachment had the
  skill's text loaded by the host. Source: this task's own thread.
- A file sent in a later message of a thread is listed in that message, with
  the path it is saved at. Source: the same thread.
- `fix-layout-shift` at `f5ea3bc` keeps a signed-in session in memory, where
  `3ee2f06` saved it to `auth.json`. Source: upstream's diff.

## Exact Values

- The emilkowalski skills mirror: `f5ea3bc`

## Artifacts

- Changed `HOUSE.md`, `session-open`, `coordinator.md`, `references.md`,
  `templates/project-instructions.txt`, `README.md`, `CHANGELOG.md` and
  `VERSION`, and refreshed `vendor/emilkowalski-skills/`.

## Gotchas

- The Project instructions live in each Project's settings, so a Project
  keeps the old text until it is replaced there.

## Flagged As Unverified

- That an attachment is what keeps the host from running `/session-open` as
  a command. Verified by: the opening event of a thread opened with one.
- That the new wording holds. Verified by: the next thread opened with an
  attachment on 2.17.0.
- That this reference names none of the owner's private terms:
  `AFK_PRIVATE_TERMS` was not set. Verified by: `bash check.sh` with it set.

## Open Questions

- Should `session-open` point at `writing-for-agents.md` before a task's
  first edit to an instruction file? The owner can answer.

## Credentials

None.

## Subjects

### Claude Code Projects

**Slug:** `claude-code-projects`
**Kind:** service

- A thread's opening `/session-open` ran as a command when the message had no
  attachment. Source: this task's own thread, 2026-12-31.
