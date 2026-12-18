# Session Reference: Give The Coordinator Its Own Session Close

**Task:** `coordinator-session-close`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-09 22:26:14 UTC
**Commits:** `498e27f..1c6e115` on `task/coordinator-session-close`
**Companion:** none

## Current State

Release 2.13.0 is written, checked by `bash check.sh`, and closed into
`preview`. It gives a Claude Code Project's coordinator a ledger per
repository in project memory and adds `/session-open coord` to bring it in.

## Decisions

- The coordinator writes each ledger entry the turn it happens instead of
  saving at compaction, because no session is warned before compaction or
  replacement. GRM / MRFIELDTECH, 2026-12-09.
- The ledger is a project memory document, `afk-ledger-<repository>.md`,
  pointed to from the memory index, as the one exception to memory holding
  pointers only. GRM / MRFIELDTECH, 2026-12-09.
- Ledger entries have eight kinds, one per reference heading: decision,
  fact, value, made, gotcha, question, unverified, credential.
  GRM / MRFIELDTECH, 2026-12-09.
- `/session-open coord` opens `coord-<yymmddhhmmss>`, writes a reference
  and `HANDOFF.md` entries, closes itself, and names the entries imported
  for the coordinator to delete. GRM / MRFIELDTECH, 2026-12-09.
- Triggers: the owner closes out or asks, no repository thread is open
  while a ledger holds entries, or a ledger nears the memory size limit.
  GRM / MRFIELDTECH, 2026-12-09.

## Verified Facts

- A project thread can list and read the host's project memory by path.
  Source: this session's memory tools, listing `/channel_private/`.
- The coordinator writes project memory: its index holds lines the
  coordinator added. Source: the index as this session read it.
- The project files folder was empty when this thread started, so nothing
  shows whether the coordinator can write there. Source: `ls -la` of it.
- `status-check-in`'s pull request into `preview` merged before this close.
  Source: `gh api` on the pull request, `merged: true`.

## Exact Values

- Ledger name: `afk-ledger-<repository>.md`
- Ledger line: `<n>. <YYYY-MM-DD> <kind>: <what>. Source: <where>.`
- Import task slug: `coord-<yymmddhhmmss>`, 18 characters
- Line a `coord` reply adds: `Ledger: entries <first> to <last> imported into <reference name>`

## Artifacts

- Release 2.13.0: `VERSION`, `CHANGELOG.md`, `.claude/afk/HOUSE.md`,
  `.claude/skills/session-open/SKILL.md`, `.claude/afk/afk.sh`,
  `.claude/afk/templates/project-instructions.txt`, `README.md`.

## Gotchas

- `check.sh` installs from a clone of HEAD, so a version bump fails its
  status check until the bump is committed.

## Flagged As Unverified

- That a coordinator can write a memory document beyond its index, and the
  size the host lets one grow. Verified by: the first `coord` thread.

## Open Questions

None.

## Credentials

None.

## Subjects

### Claude Code Project coordinator

**Slug:** `claude-code-project-coordinator`
**Kind:** process

- Gets no notice before its context is summarized or it is replaced, so a
  record must be written as work happens. Source: the host's own
  instructions to its sessions, as this thread reads them.
- Keeps `afk-ledger-<repository>.md` in project memory from release
  2.13.0. Source: `.claude/afk/HOUSE.md`, Project threads.
