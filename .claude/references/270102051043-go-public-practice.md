# Session Reference: Add A Self-Contained Practice For Making A Repository Public

**Task:** `go-public-practice`, DONE at close
**Repository:** MrFieldTech/Artificial-Field-Kit
**Developer:** GRM / MRFIELDTECH
**Written:** 2027-01-02 05:10:43 UTC
**Commits:** `d8b144f..7c74897` on `task/go-public-practice`
**Companion:** none

## Current State

Release 2.18.0, which adds `/go-public`, is built and passes `bash check.sh`.
The owner asked for the merge into `preview` and not for one into `main`.

## Decisions

Each by GRM / MRFIELDTECH, 2026-12-31 to 2027-01-02, over five rounds:

- Going public is a skill of its own that runs only when asked, and is never
  raised while a repository is private.
- Anything that has to go, today or in an old commit, means a clean copy of
  one commit. Nothing that has to go means publishing in place. No force
  push.
- The original becomes `<name>.OLD`, private and archived, and the copy takes
  its name. Its pull request and issue numbers gain a `p` in the copy.
- Changes are made in the original, before the copy.
- Plain credentials are replaced at their service. Encrypted ones need not
  be, because the copy never holds them.
- Findings are reported by category with counts, in the reply alone.
- A second, fresh session repeats the review, started by `review`, `check`
  or the like.
- AFK's own files stay in a published repository. `.claude/imported/` does
  not.
- Only the owner makes a repository public.

## Verified Facts

- Making a repository public shows its Actions history and logs, erases
  stars and watchers and disables push rulesets. Source: GitHub's
  documentation, Setting repository visibility, read 2026-12-31.
- After a force push, old commits stay reachable through pull requests,
  cached views and forks, and `refs/pull/` is read only. Source: GitHub's
  documentation, Removing sensitive data from a repository, read 2026-12-31.
- A new repository under a renamed one's old name ends the redirect. Source:
  GitHub's documentation, Renaming a repository, read 2027-01-01.
- Pointing a Cloudflare Pages project at another repository takes deleting
  the project and making it again. Source: Cloudflare's documentation, Pages
  known issues, read 2027-01-02.
- `git log -p` leaves out what a merge commit alone adds, so the scan reads
  every stored file version instead. Source: `check.sh` section 8, which
  plants one.

## Exact Values

- The scanner: `gitleaks`, installed by `apt-get install -y gitleaks`, package
  `8.16.0-1ubuntu0.24.04.3`

## Artifacts

- Added `.claude/skills/go-public/`, with `SKILL.md` and `go_public.py`.
- Changed `HOUSE.md`, `session-open`, `afk.sh`, `check.sh`, `README.md`,
  `CLAUDE.md`, `CHANGELOG.md` and `VERSION`.

## Gotchas

- An update is fetched by the release a repository already has, whose sparse
  clone leaves out any skill directory the kit gained since. `afk.sh install`
  now checks out its own directories itself.
- A kit update rewrites the text above the first section of `TASKS.md` and
  `HANDOFF.md`, so a note put there is lost.
- `check.sh` now needs `gitleaks` as well as `age`.

## Flagged As Unverified

- That the whole run works. Verified by: the owner's first real run.
- That this reference names none of the owner's private terms:
  `AFK_PRIVATE_TERMS` was not set. Verified by: `bash check.sh` with it set.

## Open Questions

- Should `check.sh` run one section when given its number? The owner can
  answer.

## Credentials

None.

## Subjects

### Artificial Field Kit

**Slug:** `artificial-field-kit`
**Kind:** project

- Release 2.18.0 installs a third skill of its own, `go-public`. Source:
  `.claude/afk/afk.sh`.
