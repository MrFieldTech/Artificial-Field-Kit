# Session Reference: Stop Depending On GitHub To Run The Checks

**Task:** `github-inquiry`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2026-12-30 19:47:50 UTC
**Commits:** `fcd45d9..fb4a92d` on `task/github-inquiry`
**Companion:** none

## Current State

This repository has no GitHub workflow. A pull request merges on the
session's own passing run of `bash check.sh`. The workflow stays on `main`
until `preview` is next promoted. No kit-owned file changed, so there is no
release.

## Decisions

- GitHub's check is removed here and the session's own run is what a merge
  rests on. GRM / MRFIELDTECH, 2026-12-30.
- Pull requests 80, 81 and 82 may merge into `preview` once `check.sh`
  passes in their own threads, without GitHub. GRM / MRFIELDTECH,
  2026-12-30.

## Verified Facts

- Every run created here from 18:10 UTC on 2026-12-30 stayed `queued` with
  no runner. Source: `gh api` on the repository's Actions runs, last read at
  19:41 UTC.
- A run started by hand in another of the owner's repositories queued for 7
  minutes. Source: MrFieldTech, 2026-12-30.
- GitHub's status page read all systems operational, after an Actions runner
  incident marked resolved at 16:21 UTC. Source: its public API.
- Standard GitHub runners are free in public repositories. GitHub Free
  includes $12 of compute a month for private ones, and with no payment
  method usage past it is blocked, not charged. Source: GitHub's Actions
  billing documentation, a copy dated 2026-12-29.
- Neither `main` nor `preview` is protected. Source: `gh api` on each branch.
- The kit installs no workflow into a repository. Source: a search of the
  kit-owned files.

## Exact Values

None.

## Artifacts

- Removed `.github/workflows/check.yml`. Changed `check.sh`, `CLAUDE.md`,
  `README.md` and `HANDOFF.md`.

## Gotchas

- `session-close` step 8 waits for GitHub's checks with no limit, so a stuck
  queue holds every close in a repository that has a workflow.
- `check.sh` now fails without `age`, which it used to skip outside CI.
- A repository secret no longer reaches `check.sh`: the private terms come
  only from the `AFK_PRIVATE_TERMS` environment variable or an untracked
  `.private-terms` file.

## Flagged As Unverified

- Why GitHub starts no runs. Verified by: the queue clearing, or GitHub
  Support.
- Whether an Actions budget of $0 marked `Usage blocked` affects a public
  repository. Verified by: GitHub Support or its billing documentation.

## Open Questions

- Should `session-close` stop waiting for a check GitHub never starts?

## Credentials

None.

## Subjects

### GitHub Actions

**Slug:** `github-actions`
**Kind:** service

- Started no runs on the owner's account on 2026-12-30, cause unknown.
  Source: the runs above.
- No longer used by this repository. Source: `CLAUDE.md`, Project rules.
