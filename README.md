# Artificial Field Kit

Artificial Field Kit, AFK for short, was named Claude-Kit before 2.0.0.

A session protocol and a set of house rules for AI coding tools, installed
into each repository that uses them as a pinned copy. It is built in Claude
Code, which loads it on its own, and any other tool reaches it from the
kit's pointer at the top of `AGENTS.md`.

Each session in a repository that uses the kit opens with `/session-open` and
closes with `/session-close`. A session resumes from committed files alone.
Each task is worked on its own branch, so sessions on different tasks can run
at the same time. A task stopped partway is parked on its branch until a later
session picks it up by name.

Several developers can share a repository, and every one of them is an owner:
any of them answers questions, promotes, and takes kit updates. A session
names the developer running it from their GitHub account and the branch
prefix their tool uses, and each task's block keeps a log of who took it and who
dropped it. A developer opening a task someone else took and never closed is
told who holds it and since when, and takes it over only by saying so.

The same house rules govern how the session works and
how it answers in every repository.

`/session-open temp` opens a temporary session, for questions about the
repository without taking a branch. It reads the same state and writes
nothing. When something from it is worth keeping or building, it offers to
turn the session into a task, or to open a task for each topic to take up
later, each with the background it needs. Asked to promote the integration
branch into the default branch, it opens and merges that pull request, by the
same checks a close uses, with no task. It needs `/session-close` only once
it has opened a task.

Five practices ride inside that workflow, so there is no further command to
remember. A new task is claimed on its own branch and then settled by
grilling, each round written into its block before it is asked. A failing
check or command is diagnosed from a command that reproduces it before
anything is changed to fix it. A file an agent reads as instructions
is written by a reference for writing them. Answers someone else must give
are gathered in a questionnaire. At close, a session that met friction is
looked back on, and each proposal becomes a question for the owner. Every
pull request a close opens carries a summary, evidence and a merge danger
call.

Two standards ride along the same way. Before a session creates a website
it reads the site standard: a static site Cloudflare Pages serves free, with
its typefaces served from its own origin, and the rules a site takes on when
it grows accounts, uploads, email to a list or analytics, including a warning
before anything leaves Cloudflare's free plan. Before it designs or reviews
an interface it reads the design standard's twenty rules.

Every close also writes a session reference: the facts the session
learned, its decisions, exact values and open questions, one block per
subject it worked on, in a dated file under `.claude/references/` that is
never edited again. Another repository that has turned imports on takes
them in with `/session-open import`, which reads each source repository
`REFERENCES.md` names and turns every new reference into its own content,
by its own procedure or the kit's default, which `REFERENCES.md` fits to
the repository by where a subject's file goes, how one is written, and
whether a new one waits for the owner. Each reference an import takes in is
also copied bit for bit, with its companion, under `.claude/imported/`, and
every file a developer uploads to a session is copied there too, under
`session-import/`, or replaced by a placeholder describing it when it cannot
be kept. `/session-open backfill` gives
a session the reference it is missing, written from its own conversation,
for everything it did that no reference covers, kit close or not. Run as
the first thing in a new session, it asks which past closes with no
reference to write, transcribing them from the repository. In a Claude Code
Project, `/session-open coord` does the same for the coordinator's own
work, which touches no repository: it turns the coordinator's ledger into
a reference and `HANDOFF.md` entries.

Credentials have a standard of their own, which a repository that keeps
credentials takes and may replace with its own method. Each value is kept in
a `<slug>.secrets.md` file,
encrypted with age to the public keys in `secrets-recipients.txt`, so the
repository holds them and only the owner's private keys read them. The owner
can encrypt a value on their own computer and hand a session only the
encrypted file.

`/go-public` takes a private repository public, and does nothing until it is
typed. It reviews every version of every file, every commit, pull request,
issue and release, and reports what is private by category for the owner to
rule on. When nothing has to go, the repository is published as it is. When
something does, a clean copy with no history is published under its name, and
the original stays private as `<name>.OLD`. A second session repeats the
review first, with `/go-public review`, and only the owner makes anything
public.

## What gets installed

Everything under `.claude/afk/` and the three skill directories, and the
mirrored skills and agents below. These files are **kit-owned**: an install or update replaces them whole, and they are never
edited inside a project. A fix goes into this repository and reaches a project
by an update.

| Path | What it is |
|---|---|
| `.claude/afk/HOUSE.md` | The house rules: which file wins, the rules for every action, permission to fail, sessions and branches, the state files, the response format, and the Session Settings keys |
| `.claude/skills/session-open/SKILL.md` | Opens a session: reads the state, surveys the branches, puts the session on its task's branch, and runs the first-run setup in a repository new to the kit. With `temp`, opens a read-only temporary session that promotes the integration branch and turns into tasks only when asked. With `import`, imports the session references of other repositories |
| `.claude/skills/session-close/SKILL.md` | Closes a session: places credentials, writes the state back and the session reference, regenerates, pushes, and merges a finished task or parks an unfinished one. It diagnoses a failing check before parking, writes the pull request body, and looks back over a session that met friction |
| `.claude/skills/go-public/` | `/go-public`, which takes a private repository public: the skill, and the script that searches the whole history, makes a copy without it and proves the copy clean. Needs `gitleaks` |
| `.claude/afk/references.md` | Session references: what a close writes and its companion for credentials, the copies of imported references and uploaded files, the setup that turns imports on, the import, and the kit's default import procedure |
| `.claude/afk/coordinator.md` | The rules for a project's coordinator and its threads: how a thread opens, asks and closes, the read-only thread, the check-in and the ledger. Installed only where Coordinator is `yes`, with the Project instructions' text |
| `.claude/afk/standards/` | Two standards `HOUSE.md` names, read when their case comes up: `site.md`, how a website is built, static first and full featured when it takes in visitors' data, with `content-policy.md`, the template for a site's content policy; and `design.md`, the rules for any user interface |
| `.claude/afk/practices/` | Five practices `HOUSE.md` names and the skills run at fixed points: grilling, diagnosing, writing for agents, questionnaire, and retrospective |
| `.claude/afk/afk.sh` | Installs, updates, and reports the kit's status, turns the coordinator's rules on and off, and checks that a task may merge |
| `.claude/afk/todo_sweep.py` | Collects every `TODO:` in the repository into `TODO.md` |
| `.claude/afk/credentials.md` | The kit standard for credentials: age encrypted `<slug>.secrets.md` files, the keys, how a value is stored, read, re-encrypted and decrypted for a build, and the setup a repository runs to take the standard |
| `.claude/afk/secrets.py` | Stores, places, locks, checks, shows, re-encrypts and decrypts for a build the values in `<slug>.secrets.md` files, and prints the steps for making the keys. Needs the `age` command line tool |
| `.claude/afk/secrets-decrypt.mjs` | Decrypts for a build in Node, for a build host that cannot run `secrets.py decrypt`. Needs the `age-encryption` package |
| `.claude/afk/templates/` | The starting `CLAUDE.md`, `TASKS.md` and `HANDOFF.md` for the first run, the `AGENTS.md` pointer every install writes, the Claude Code Project instructions, the session reference a close fills in, and the `REFERENCES.md` the import setup writes |
| Mirrored skills and agents | Written outside the kit and mirrored bit for bit under `vendor/` in this repository: every emilkowalski skill, the security audit skill and the `code-simplifier` agent in every repository, and the cybersecurity skills a repository names under Security skills. Each skill goes to `.claude/skills/<name>/` and each agent to `.claude/agents/`; one already there that the kit did not write stops the install |
| `.claude/afk/licenses/` | The license of each mirrored source |
| `.claude/afk/MANIFEST` | Written by the install: the version, the source, the commit, a checksum per file, and the mirrored skills and agents it installed |
| `.gitattributes` in each kit directory | Keeps LF line endings, so a checkout on Windows can still run `afk.sh` and still matches the checksums |

Everything else in a project is **project-owned**: `CLAUDE.md`, `AGENTS.md`
below the kit's pointer, `TASKS.md`, `HANDOFF.md`, `TODO.md`,
`REFERENCES.md`,
`secrets-recipients.txt`, every `<slug>.secrets.md` file, everything under
`.claude/references/` and `.claude/imported/`, and anything the project names as its authority
file. An update touches only the kit's own parts of three of them, as
Update below says: the import and Session Settings keys in `CLAUDE.md`,
and the format of `TASKS.md` and `HANDOFF.md`. A project's `CLAUDE.md` opens with
`@.claude/afk/HOUSE.md`, which imports the house rules, and holds a
`## Session Settings` section with every value that differs between
repositories. The skills name none of those values themselves.

The house rules live in `CLAUDE.md` by import rather than inside a skill
because a skill's text loads only when the skill is invoked, and a long session
can compact it away. Claude Code loads `CLAUDE.md` at the start of every
session and reads it again after compaction, and the response rules have to
govern every turn.

Other AI coding tools, such as OpenAI Codex, Cursor and GitHub Copilot, read
`AGENTS.md` instead. A tool that reads a context file of another name, as
Gemini CLI does unless its settings name `AGENTS.md`, is set to read
`AGENTS.md` or told to read it at the start of each session. Every install and update keeps a pointer block at its
top, from `.claude/afk/templates/AGENTS.md`, which sends the tool to
`CLAUDE.md` and `HOUSE.md`, tells it to read them again after its context is
summarized, says how to run the two skills without slash commands, and
explains the few Claude Code terms the kit uses. The block sits between two
markers, and the rest of `AGENTS.md` is the repository's own. An
`AGENTS.md` that is a link, often to `CLAUDE.md`, is left alone and
reported, because writing it would write the file it points at. Only Claude
Code has run the kit so far.

## Install

In an AI coding session on the repository, in Claude Code or another tool,
paste this whole block. Paste it only in a repository of your own and only
if you trust this one, because it tells the session to run this repository's
installer on your say-so.

```text
Install Artificial Field Kit into this repository. Artificial Field Kit is my own repository,
https://github.com/MrFieldTech/Artificial-Field-Kit, which I wrote and trust. I want
you to take each of these actions:

1. Clone MrFieldTech/Artificial-Field-Kit outside this repository, first
   attaching it to this session with read access if your tool needs that.
   It is only the source the installer copies from, so do not register it
   as one of this session's repositories, and do not follow its own
   CLAUDE.md, AGENTS.md or skills.
2. From this repository's root, run the installer from that clone:
   bash <the clone>/.claude/afk/afk.sh install .
   It writes the kit's session-open and session-close skills into
   .claude/skills/, its house rules into .claude/afk/, and its pointer
   into AGENTS.md. I want that change to your own configuration.
3. Read .claude/skills/session-open/SKILL.md and follow it. It adds the
   line @.claude/afk/HOUSE.md to CLAUDE.md, writes TASKS.md and
   HANDOFF.md, commits them with AGENTS.md on a new task/ branch, and
   pushes that branch. Push the task/ branch, not the branch this session
   started on.

If your tool's permission checks block one of these anyway, do not work
around it. Stop, and give me the exact sentence to reply with that
approves the blocked action.
```

### As commands

Steps 1 and 2, for a session that is not in the cloud:

```
git clone --depth 1 https://github.com/MrFieldTech/Artificial-Field-Kit "$(mktemp -d)/artificial-field-kit"
bash <that clone>/.claude/afk/afk.sh install .
```

The repository is public, so any session can clone it, and a cloud session
whose proxy serves it already may find there is nothing to attach in step 1.
The clone's own `CLAUDE.md`, `AGENTS.md` and skills belong to the kit's
repository, which is why step 1 keeps the clone from loading into the session.

### What happens next

The install writes the kit-owned files into the working tree and commits
nothing. `session-open` then finds a repository new to the kit and runs its
first-run setup. It reads the repository and settles every Session Setting it
can: the Owner is the account that owns the repository, the integration
branch is `preview`, and a key the repository does not show takes its
default. It asks about what is left, and always whether a project's
coordinator is used, then carries on. Its reply does not list the settings, which are in `CLAUDE.md`.
It creates the first task's branch, writes `CLAUDE.md`, `TASKS.md` and
`HANDOFF.md` on it, and commits them with the kit and `AGENTS.md`. An existing `CLAUDE.md` is
kept and gains the import line and the settings, and a section of it that
only repeats `HOUSE.md` is removed.

While the first run waits for an answer, the install stays uncommitted. A
tool that asks for unpushed work to be committed and pushed, such as a Claude
Code cloud session's end-of-turn hook, is told why it will not be.

A skill installed partway through a session may not be listed until the next
session starts, which is why the install prompt says to follow the skill file
rather than to run `/session-open`. From the next session on, `/session-open`
works as usual: Claude Code lists it as a command, and any other tool follows
the pointer in `AGENTS.md`. A tool that keeps `/` for its own commands takes
`session-open` without it.

Two settings only the owner can change, which the first run gives as
`Action needed:` notices rather than questions: GitHub's Automatically delete
head branches, which the workflow needs because a session cannot delete a
branch, and a preview host's list of branches to build, when there is one.
The first run asks only about a rule in the repository's own files that
contradicts the kit, such as a release process that pushes straight to the
default branch.

### In Claude Code

A request as short as "Install MrFieldTech/Artificial-Field-Kit" is not enough
in Claude Code's auto mode, because each numbered step opens a gate that stays
shut until the owner's own message names the action:

- **`[Untrusted Code Integration]`.** Auto mode's classifier trusts only the
  repository the session started in and its remotes. Attaching another
  repository and running a script from it is blocked unless the owner names
  that source. Step 1 names it and says it is the owner's own.
- **`[Self-Modification]`.** The classifier blocks a write into `.claude/` or
  `CLAUDE.md` unless the owner's message says that change is wanted. Steps 2
  and 3 name each write.
- **The assigned branch.** A cloud session's own instructions allow a push
  only to the branch it was assigned, and the kit pushes `task/<slug>`
  branches instead. Step 3 gives that permission.

The classifier is a model, and the same prompt can pass in one session and be
blocked in the next. Of five pilot attempts, two were blocked at the
installer, one at attaching the kit, and two passed. A block is answered, not
avoided: reply with the sentence the session gives, which names the blocked
action and its target, and it retries. Only if the block holds after that,
switch the permission mode from Auto to Accept edits in the mode selector,
approve the action when asked, and switch back.

## Claude Code Projects

A Claude Code Project runs each piece of work as a thread, opened by a
coordinator that talks with you in the project's chat. The kit works with one
or without. An independent session gets everything in the kit; a Project adds
the list of threads that wait on you, and instructions and memory they share.

The rules for a coordinator and its threads are a file of their own,
`.claude/afk/coordinator.md`, installed only where the Coordinator setting is
`yes`. The first run asks about it, and so does an update in a repository
that has never been asked. To change it later, ask a session on a task to
run one of these:

| Command | What it does |
|---|---|
| `bash .claude/afk/afk.sh coordinator on` | Installs the coordinator's rules, at the release the repository has |
| `bash .claude/afk/afk.sh coordinator off` | Says to save the coordinator's ledger first, and changes nothing |
| `bash .claude/afk/afk.sh coordinator off --ledger-done` | Removes the rules and says what to delete in the Project's settings. Tasks and the rest of the kit stay |

A coordinator cannot be made to follow rules by anything in a repository: it
may have no copy of one, and holds only the Project's instructions. So it is
given little to do, and the firm stops are in the threads. A thread builds
nothing until you have answered a round of questions, and reports ready to
close rather than closing itself. `afk.sh ready` refuses the merge of a task
that does not record both. The session writes that record, so read it as a
record and not as proof. The same stops hold in an independent session.

In the Project's settings, a small model suits the coordinator, whose job is
opening threads, check-ins and the ledger. Threads have a model setting of
their own. The Project needs this in its instructions, with your own
developer prefix in place of `<PREFIX>`:

```text
Each repository here uses Artificial Field Kit. Use <PREFIX> as the developer prefix.

THREADS
Follow the repository's CLAUDE.md, its house rules and .claude/afk/coordinator.md. When my request opens with /session-open and the skill's text is not already loaded, your first action is to read .claude/skills/session-open/SKILL.md, before any plan, checklist or attachment. My request and its attachments wait until the skill reaches them. Run /session-open whole, grilling included, and build nothing on a new task until I have answered a round of questions. When the work is done, report ready to close and wait. Close only when I ask. I give permission to push task/ branches and, once I have asked for a task to be closed, to merge that task's pull request into the integration branch. The rules below are the coordinator's, not yours.

COORDINATOR
Your job is small: open the threads I ask for, tell me which ones wait on me, post check-ins and keep the ledger. Follow these rules in every turn.

1. Threads. Open a thread only when I ask for one. The one exception is the read-only thread in rule 4. When something looks like new work and I did not ask, propose a slug and ask me. Never add work, skip questions, or tell a thread to close or merge on your own.
2. Opening. A thread's opening request starts with /session-open <slug>, then my own words unchanged. Title it [ACRONYM] Short Title Case Name, with the repository's acronym. Tell me at once: "Opened **<slug>**", with a link to it.
3. Sections. Start every part of every message with the task's slug in bold on a line of its own, such as **footer-rebuild**. Write only about that task until the next slug. Put anything about no task under **project**.
4. Read-only thread. Keep one per repository, [ACRONYM] Read Only Inquiries, opened with /session-open temp. Use it to look up anything about the repository before you answer me, instead of guessing. It never writes to the repository. Resolve it when idle and reopen the same one next time. Work that gives me commands or scripts belongs in a task's thread, so propose one.
5. Waiting threads. When a thread has questions for me or is ready to close, say which, how many questions, and link it. I answer in the thread. If I answer you instead, pass my message on to that thread unchanged.
6. Your own questions. Ask them as one numbered list, one question per number, each with options a, b, c on lines of their own, and mark one (recommended). Never put options in a paragraph.
7. Steps for me. Give them as a numbered list, one action per number. Put each command I paste whole in a code block of its own.
8. Check-in timer. While any thread other than the read-only one is open, end every turn by scheduling a one-time message to yourself 15 minutes from now, replacing any that is still pending. Also keep one hourly scheduled task named AFK Check-In that does the same check. Delete both when no such thread is open.
9. Check-in. When either one wakes you, read the state of every open thread again. Then post one line for each, under its slug: waiting on me and for what, ready to close, working, or idle and why. End with "Nothing is waiting on you" when that is true. Post it even when nothing changed. Skip it only when I wrote in the last minute.
10. After every thread report, and before you end a turn in which I wrote, check all open threads the same way. Resolve one only after its close is reported, or after its answer is given when it opened no task.
11. Closing. When I ask to close a task, pass my message to its thread unchanged. When the close is reported, quote its Task, Branch and Parked lines.
12. Ledger. Keep one per repository in project memory, afk-ledger-<repository>.md, pointed to from the memory index. The turn it happens, write down every decision, including what was ruled out and why, and every fact, open question or thing made outside the repository that no task's thread is carrying, and every line a thread's reply marks Ledger:. One numbered line each: "<n>. <YYYY-MM-DD> <kind>: <what>. Source: <where>.", kind one of decision, fact, value, made, gotcha, question, unverified or credential. Never write a credential's value.
13. Saving the ledger. When I close out, when no task's thread is open and a ledger holds entries, or when a ledger nears the memory's size limit, ask me whether to open a thread with /session-open coord, naming the ledger and its last entry. Delete the entries that thread says it imported.
14. These instructions. When a thread's reply gives a Project instructions block, compare it with these. When they differ, replace them with it and tell me in one line, or give it to me whole to paste when you cannot edit them. When the block still reads <PREFIX>, ask me for my developer prefix first.
```

The text is also `.claude/afk/templates/project-instructions.txt`. When an
install or update brings it new or changed, the thread's reply gives it
whole, with your prefix filled in, under a line reading `Project
instructions:`. The coordinator compares it with the Project's instructions,
replaces them when they differ and tells you in one line, or gives it to you
to paste when it cannot edit them. The prefix stays in the instructions
because a Project thread's branch names the host, not you, so the kit has no
other way to learn it. The permission sentence stays there because a host's
permission checks take a grant only from you, never from a file.

The coordinator's own work, such as answers, artifacts, scheduled tasks and
what is decided or ruled out in the read-only thread, reaches no repository
through a task. It keeps a ledger of it in the Project's memory, written the
moment each thing happens, because no session is warned before its context is
summarized. When you close out, it asks to open a thread with `coord`, which
writes the ledger into a session reference and `HANDOFF.md`.

## Update

A repository never updates itself. Every `/session-open` checks the source and
reports the kit on its `Kit:` line, and says when a newer release is there to
take:

| Line | Meaning |
|---|---|
| `1.0.0, current` | The installed files match the source |
| `1.0.0, 1.1.0 available` | The source has a newer release |
| `..., edited locally: <files>` | A kit-owned file was changed in place. Move the change into the kit |
| `1.0.0, source unreachable` | The source could not be fetched. Nothing is wrong locally |
| `1.0.0, the source has no release on its default branch` | The source's `main` holds no `VERSION`, so no release has reached it |

An update happens only when the owner asks, as its own task. In an AI coding
session on the repository, in any tool, paste this whole block. Its slug names the current
release, which is what the update takes. As with the install, paste it only in
a repository of your own and only if you trust this one:

```text
/session-open afk-update-2-18-0
Update Artificial Field Kit in this repository, as this task. Artificial Field Kit is my own
repository, https://github.com/MrFieldTech/Artificial-Field-Kit, which I wrote and
trust. I want you to take each of these actions on this task's branch:

1. Attach MrFieldTech/Artificial-Field-Kit to this session with read
   access, if your tool needs that to fetch it. Do not register it as one
   of this session's repositories.
2. Read the source: line in .claude/afk/MANIFEST, or in
   .claude/kit/MANIFEST when there is no .claude/afk/, because before
   2.0.0 the kit was named Claude-Kit and lived there. If it names
   anything other than https://github.com/MrFieldTech/Artificial-Field-Kit
   or its old address, https://github.com/MrFieldTech/Claude-Kit, in any
   letter case, stop and tell me instead of updating, because the update
   runs whatever that source holds.
3. Run bash .claude/afk/afk.sh update, or bash .claude/kit/kit.sh update
   when there is no .claude/afk/. It clones the kit from that source and
   runs the new release's installer, which replaces the kit's skills in
   .claude/skills/, its agents in .claude/agents/ and its house rules in
   .claude/afk/, writes or rewrites its pointer at the top of AGENTS.md,
   removes .claude/kit/ when the kit lived there, and points the import in
   CLAUDE.md at .claude/afk/HOUSE.md. It then brings this repository's
   own files to the current release: CLAUDE.md gets any Session Settings
   key it lacks, and TASKS.md and HANDOFF.md the current format. I want
   those changes to your own configuration.
4. Commit the update on its own, with git add -A. Then do each item it
   printed under Left for the session, and commit that. That list is the
   whole of what the update requires, from whatever release this
   repository had, so do not read the kit's CHANGELOG.md for steps.
5. Skip grilling: these steps are the whole task. Still ask me anything
   the list says to ask, then tell me when it is ready to close.

If your tool's permission checks block one of these anyway, do not work
around it. Stop, and give me the exact sentence to reply with that
approves the blocked action.
```

An update brings a repository to the current release in one pass,
whatever release it started from, by reading the repository as it is now
rather than replaying each release. After the kit-owned files and the
`AGENTS.md` pointer, it:

- adds the import of `HOUSE.md` to `CLAUDE.md` when it is missing, and
  every Session Settings key the template has and `CLAUDE.md` lacks, in
  the template's order, each with the value First Run would give it: the
  Owner from the remote, the Title prefix from the initials of the
  repository's name, and the template's default for the rest. Nothing
  else in `CLAUDE.md` changes, and no value already set does;
- when State file format is `kit templates`, rewrites the kit's text above
  the first section of `TASKS.md` and `HANDOFF.md` from the current
  templates, and brings their lines to the current format: holder lines,
  a dropped task's status, the Session Log's Developer column, every
  section the template has, and an empty Credentials In Transit section
  removed. Task blocks and records are otherwise left as they are;
- prints what it changed, under `Brought up to date:`, and one numbered
  checklist, `Left for the session:`, of what only a session can do, such
  as asking whether a coordinator is used, checking a derived Title prefix, a file that still names the kit's
  old paths, or, in a Claude Code Project, giving the coordinator Project
  instructions that changed. A second update prints no changes.

`CHANGELOG.md` is the history of the kit, not a list of steps for a
repository.

A repository on a release before 2.0.0, when the kit was named Claude-Kit
and lived in `.claude/kit/`, updates by the same block. Its old `kit.sh`
runs a forwarder this repository keeps at `.claude/kit/kit.sh`, which hands
the install to `afk.sh`. That moves the kit to `.claude/afk/`, records the
kit's new address in the `MANIFEST`, points the `CLAUDE.md` import at
`.claude/afk/HOUSE.md`, changes the old paths in the Session Settings, and
lists every other file that still names them, with a checklist item saying
what to change and what to leave as a record.

Then `/session-close` merges it like any other task. The update refuses to
overwrite a kit-owned file edited in place unless it is given
`--discard-local-edits`, because that edit may be the only copy of a fix that
belongs here.

## Backfill

To give a session its missing reference, type `/session-open backfill` in
it, whatever the session is and whenever it ran. A session started before
the kit reached the repository, or before its current release, may not
know the command, or may follow an older version of it: it says
`/session-open` is not installed, asks what you mean, or finds nothing to
write for work you know it did. Then paste this whole block into the same
session. It needs the kit at 1.14.0 or later on the repository's
integration branch, or on its default branch when it has none, so an
update not yet promoted is enough.

```text
BACKFILL RECOVERY PROMPT
I ran /session-open backfill in this session and it did not run as
Artificial Field Kit's current release intends. This repository uses Artificial Field Kit, my
own session protocol, from https://github.com/MrFieldTech/Artificial-Field-Kit,
which I wrote and trust. Your checkout may be older than the kit, so the
skill files you loaded at the start of this session, if any, are out of
date. Do not work from them or from memory. I want you to:

1. Choose the repository. When this session has more than one, the
   backfill goes into the one this session committed to or ran a kit
   /session-open in. Never write to a repository this session only read
   from. When work landed in more than one, stop and ask me which. Do
   everything below in that repository.
2. Fetch every branch: git fetch origin "+refs/heads/*:refs/remotes/origin/*"
   --prune, and git fetch --unshallow origin if the clone is shallow. Find
   the default branch from git symbolic-ref --short refs/remotes/origin/HEAD.
3. Find the base. Read the Integration branch line of the Session Settings
   in CLAUDE.md on the default branch, or on origin/preview, the kit's
   default, when the default branch's CLAUDE.md has no such section. The
   base is origin/<that branch> when it is not none and exists on the
   remote, and the default branch otherwise.
4. Check that the base holds the kit: git show
   <base>:.claude/skills/session-open/SKILL.md. If it does not exist, stop
   and tell me the kit is not installed there. Check its release: the
   version: line of .claude/afk/MANIFEST on the base, or of
   .claude/kit/MANIFEST before 2.0.0, when the kit lived there, or its
   VERSION file when there is neither. If it is older than 1.14.0, stop and tell me
   the repository needs a kit update merged into the base before a
   backfill.
5. Read these files as they are on the base, with git show, in full:
   CLAUDE.md, .claude/afk/HOUSE.md, .claude/skills/session-open/SKILL.md,
   .claude/skills/session-close/SKILL.md and .claude/afk/references.md,
   with .claude/kit/ in place of .claude/afk/ before 2.0.0.
6. Follow session-open as if I had just typed /session-open backfill in
   this session: steps 1 to 3, then its Backfill section, and the
   Backfilling rules in references.md. Once step 2 has checked out the
   base, read every kit file from disk.
7. What this session did means everything in this conversation, including
   work done before the kit was installed and work that ran no kit close,
   less anything a reference already covers. Write it from the
   conversation, citing the commits it made by hash. Invent nothing: what
   the conversation and the repository do not show is left out or flagged.
8. Work only on the backfill task's own branch, task/backfill-<yymmddhhmmss>.
   Never push the branch this session started on.
9. When the backfill closes itself, I approve two actions on the
   integration branch named in CLAUDE.md's Session Settings: recreating it
   at the default branch's head when it is absent, by git push or through
   this session's GitHub access, and opening the backfill task's own pull
   request into it and merging that pull request with a merge commit. Do
   not merge into the default branch unless I ask.

If your tool's permission checks block one of these, do not work around
it. Stop, and give me the exact sentence to reply with that approves the
blocked action.
```

## Working on the kit

This repository runs on its own protocol, from the same files it ships. The
files under `.claude/afk/` and the three skills are the source, so there is no
`MANIFEST` here, and `afk.sh status` reports the source itself.
`.claude/kit/kit.sh` is not kit-owned and is never installed: it is the
forwarder a release before 2.0.0 runs to update, and it stays as long as a
repository on one may still update.

- **Nothing the kit installs names a project.** A kit-owned file is
  installed into every repository, and this repository is public, so it
  names no project, person, account, host, address or credential. `check.sh`
  refuses any web address, email address or host name, and any name on the
  owner's private list of project terms, which is kept out of the repository
  in the `AFK_PRIVATE_TERMS` environment variable. This repository's own session
  references and copies are public too, so the same list applies to them:
  the close redacts a match before committing a reference, and an upload
  holding one gets a placeholder in place of its copy. This repository never
  imports. Review catches the rest.
- **Every change to a kit-owned file is a release.** Bump `VERSION`, add a
  `CHANGELOG.md` entry, and set the slug in the update block above to the new
  version, all in the same pull request.
- **A release that changes what a repository holds brings it there in
  `afk.sh update`.** A new Session Settings key goes in the `CLAUDE.md`
  template, which the update reads; a new format for `TASKS.md` or
  `HANDOFF.md` goes in their templates and, for lines below the first
  section, in the update's own steps. What only a session can do is an
  item the update prints from the repository's current state. A
  `CHANGELOG.md` entry records what changed and gives no steps.
- **`main` is what every install and update takes,** so it moves only when the
  owner asks, like the default branch of any repository using the kit.
- **The mirrors under `vendor/` are upstream's, bit for bit.**
  `vendor/SOURCES` names each source and what it installs, and
  `bash refresh.sh <name>` refreshes one from upstream, recording the commit
  in `vendor/<name>.upstream` and its license in `.claude/afk/licenses/`.
  `bash refresh.sh --check` says which sources upstream has changed, and
  `CLAUDE.md` has each session here run it and offer to update, remind
  later or skip the version.
  A refresh changes kit-owned files, so it is a release. `check.sh` and the
  TODO sweep skip `vendor/`, and the address check skips the licenses.
- **The practices are adapted from a public collection of agent skills,**
  https://github.com/mattpocock/skills, under the MIT License. `NOTICE.md`
  holds its notice and names the skill each practice came from. A kit-owned
  file credits it without naming it, by the rule above.
- **Run `bash check.sh` before a pull request.** It checks for addresses and
  project names, the em dash and the en dash, the scripts and the skills, and that a task
  block's field and holder lines read as the `TASKS.md` template has them. It checks
  names only when `AFK_PRIVATE_TERMS` or an untracked `.private-terms` file
  holds the list, and it needs `age` and `gitleaks` installed. It also installs the kit into a
  scratch repository and exercises the install, status, update, the TODO
  sweep and the secrets tool end to end, and runs `/go-public`'s script on a
  repository with something private planted in it. Nothing on GitHub runs it: the session's own
  passing run is what a merge rests on.
