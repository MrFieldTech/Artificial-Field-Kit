# Session Reference: Move The Project Thread Rules Into The Kit

**Task:** `project-threads`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-11-30 23:52:43 UTC
**Commits:** `3289c04..9b9e72f` on `task/project-threads`
**Companion:** none

## Current State

Release 2.5.0 is written and `bash check.sh` passes. It moves the rules a
Claude Code Project's instructions carried into `HOUSE.md` and both skills.

## Decisions

- Titles are Title Case words with spaces, as in `[EXP] Project Repo
  Practices`. GRM / MRFIELDTECH, 2026-11-30.
- The kit names no developer prefix; it says the Project instructions name
  it. GRM / MRFIELDTECH, 2026-11-30.
- The coordinator's rules go inline in the Project instructions, because
  the coordinator cannot read the repository. GRM / MRFIELDTECH,
  2026-11-30.

## Verified Facts

- In a Claude Code Project thread the checkout starts detached at `main`,
  so `git rev-parse --abbrev-ref HEAD` prints `HEAD`, and the host's
  assigned branch begins `claude/project-thread-`. Source: this session's
  commands and its environment notes.
- The Project's coordinator has no copy of the repository. Source:
  MrFieldTech, relaying the coordinator, 2026-11-30.
- `gh` GraphQL calls such as `gh repo view` are refused in this host; `gh
  api` REST calls work. Source: the error `gh repo view` printed.

## Exact Values

- Release: `2.5.0`
- Update slug: `afk-update-2-5-0`
- New Session Settings key: `Title prefix`, `AFK` here

## Artifacts

- `HOUSE.md`: A skill that cannot be invoked, Titles, Project threads, and
  the Developers prefix rule.
- `README.md`: Claude Code Projects, the short instructions to paste.

## Gotchas

- `AFK_PRIVATE_TERMS` was not set, so this reference and `check.sh` did
  not check private terms.

## Flagged As Unverified

- No thread has run on 2.5.0. Verified by: the first Project thread after
  the instructions are shortened.

## Open Questions

None.

## Credentials

None.

## Subjects

### Claude Code Projects

**Slug:** `claude-code-projects`
**Kind:** service

- A coordinator session talks with the owner in the project's chat and
  starts a thread per piece of work; it cannot read repository files.
  Source: MrFieldTech, 2026-11-30.
- Thread skills marked `disable-model-invocation` cannot be invoked as
  commands there. Source: the Project instructions, 2026-11-30.
