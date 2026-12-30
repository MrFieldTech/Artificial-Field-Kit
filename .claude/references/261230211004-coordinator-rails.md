# Session Reference: Put The Coordinator On Rails

**Task:** `coordinator-rails`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-30 21:10:04 UTC
**Commits:** `8d019cc..15d3b8a` on `task/coordinator-rails`
**Companion:** none

## Current State

Release 2.16.0 is built and passes `bash check.sh`. The owner asked for the
merge into `preview` and its promotion into `main`. No coordinator has run on
the new Project instructions yet.

## Decisions

Each by GRM / MRFIELDTECH, 2026-12-30:

- The coordinator's rules stay in this kit, in a file installed only by a
  setting, with a way to turn them off.
- A task closes only at the owner's request, and every new task asks at least
  one round unless the owner skips it.
- Both are recorded in the task's block, and a kit command refuses the merge
  without them, in every session.
- The coordinator does little, and points at waiting threads rather than
  repeating their questions.
- The coordinator opens only the read-only thread unasked, and that thread is
  for its own lookups.
- A timer 15 minutes out, with an hourly scheduled task behind it, drives the
  check-in.
- A mirror update here is raised only by a session opened with no other task
  branch on the remote.
- The coordinator runs on Haiku 5.5 for a trial, and the owner stops using a
  coordinator if it still goes quiet.

## Verified Facts

- The coordinator had set no timer for itself, and its one check-in on
  2026-12-30 before this release followed a thread's report within seconds.
  Source: the project's scheduled tasks, completed ones included, and its
  chat.
- Project memory held no ledger three weeks after 2.13.0 asked for one.
  Source: a listing of the project's memory.
- Three tasks here ran no grilling round: `self-sufficient-update`,
  `project-threads` and `coordinator-session-close`. Source: their blocks in
  `TASKS.md`, and the last one's thread.
- A Project has a model setting for the coordinator and another for threads,
  and its instructions hold up to 16,000 characters. Source: Claude Code's
  documentation on Projects, read 2026-12-30.
- That documentation gives no way to turn off the coordinator in one Project,
  only for a Team or Enterprise organization, or to pause or archive the
  Project. Source: the same page.
- Haiku 5.5 lists at $0.10 in and $0.50 out per million tokens for prompts up
  to 100,000 tokens, Sonnet 5.6 at $2 and $10. Source: Anthropic's pricing
  page, read 2026-12-30.
- A repository on 2.13.0 updates to 2.16.0, is asked about the coordinator,
  and turns it on and off. Source: a scratch repository, by `afk.sh update`,
  `coordinator on` and `coordinator off --ledger-done`.

## Exact Values

- Turn the coordinator's rules on: `bash .claude/afk/afk.sh coordinator on`
- Turn them off: `bash .claude/afk/afk.sh coordinator off --ledger-done`
- Check that a task may merge: `bash .claude/afk/afk.sh ready <slug>`

## Artifacts

- Added `.claude/afk/coordinator.md`. Rewrote
  `.claude/afk/templates/project-instructions.txt`. Changed `HOUSE.md`,
  `grilling.md`, both skills, `afk.sh`, `check.sh`, `README.md` and the
  `CLAUDE.md` and `TASKS.md` templates.

## Gotchas

- A rule that asks a session to do something every so often does nothing
  unless it also names what wakes the session.
- `check.sh` tests a clone of `HEAD`, so a new file left out of the commit
  fails it as an install that lost the file.
- A repository that already used a coordinator loses its rules file in the
  update to 2.16.0 until the owner answers the question the update asks.

## Flagged As Unverified

- That a coordinator sets its timer and keeps the numbered rules, on Haiku
  5.5 or any model. Verified by: a check-in posted within 20 minutes while a
  task's thread is open and nobody writes.
- That a larger model keeps the rules better. Verified by: the same trial on
  Sonnet.

## Open Questions

None.

## Credentials

None.

## Subjects

### Project coordinator

**Slug:** `project-coordinator`
**Kind:** process

- Cannot read the repository, and holds only its Project instructions.
  Source: `.claude/afk/coordinator.md`.
- Its rules are optional from 2.16.0, by the Coordinator setting. Source:
  `CHANGELOG.md`.
