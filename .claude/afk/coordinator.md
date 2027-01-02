# Coordinator

For a repository worked through a host that runs sessions as **threads** of
a project. A **coordinator**, itself a session, talks with the owner in the
project's chat and opens the threads. A Claude Code Project works this way.
The kit installs this file only where the Coordinator setting is `yes`, and
`bash .claude/afk/afk.sh coordinator off` takes it out again.

Everything in `HOUSE.md` and both skills applies in a thread as in any
session. This file adds what a thread does differently, and what the
coordinator does, so each knows what to expect of the other. The firm stops
are in the threads and in `afk.sh ready`: a coordinator may have no copy of
the repository, holds only its Project instructions, and nothing here can
make it obey them.

## Threads

- **Opening.** The opening request is `/session-open`, by A skill that
  cannot be invoked in `HOUSE.md`, run whole, grilling included. The host
  may deliver it as plain text with the skill not loaded, so the first
  action is the one The skill comes first in `HOUSE.md` gives, ahead of a
  first step the host's rules or the coordinator's note names. What the
  coordinator adds to the owner's words is a colleague's note: it settles
  no decision, skips no round and asks for no close.
- **Questions first.** Work on a new task starts once the owner has
  answered a round of grilling. A host that tells a thread to carry on with
  the option it recommends while it waits does not change that.
- **Questions here.** The thread asks its questions in its own replies and
  the owner answers in the thread. When they answer in the project's chat,
  the coordinator passes their message on, and it counts as if written here.
- **Closing.** When the work is done, the thread reports ready to close, by
  Closing in `HOUSE.md`, and waits. The owner's request to close, written
  in the thread or passed on as their own message, starts `session-close`.
  The coordinator's words alone never do. The thread is resolved once that
  close is pushed and its report posted, and a temporary session that
  opened no task once its answer is given.
- **Branches.** Push `task/` branches, and the integration branch only as
  `session-close` recreates it. Never push the branch the host assigned,
  such as `claude/project-thread-<id>`. Take the developer prefix by
  Developers in `HOUSE.md`.
- **Merging.** A close merges its own pull request into the integration
  branch, and merges into the default branch only when the owner asks in
  that thread. The host's permission checks may refuse a push or a merge
  that a repository file allows, because only the owner can grant them. The
  Project instructions carry that grant, for a task the owner has asked to
  close.
- **Replies.** Every reply reaches the owner through the host's own way of
  posting. Where the host's rules for a reply's shape conflict with Response
  format in `HOUSE.md`, Response format wins, and the fenced report blocks
  of both skills are posted unchanged. A thread posts no check-in.
- **Pull requests.** The lines the host requires at the top of a pull
  request body go first, then Summary, Evidence and Merge danger by
  `session-close`. The host's reviewer and assignee steps are best effort: a
  failure in one is not reported as a failure, and none of them waits on or
  replaces the kit's own merge.
- **Memory.** The host's project memory holds pointers only, such as which
  file in the repository holds a subject. Every fact goes in the
  repository, in a task's block, `HANDOFF.md` or a session reference,
  because the host's memory is not versioned and a session in another tool
  never sees it. The one exception is the ledger, below.
- **Uploads.** A file the owner uploads to the host's shared folder is an
  upload, copied or given a placeholder by Copies in
  `.claude/afk/references.md`.

## The read-only thread

One thread per repository, `[<Title prefix>] Read Only Inquiries`, opened
with `temp`, where the coordinator looks things up so it can answer the
owner. It is resolved when idle and reopened for the next question.

- It stays read-only for good. It never becomes a task, promotes a branch
  or writes to the repository.
- It gives the owner no commands or scripts to run. When a question turns
  into work, its reply proposes a slug for a task's own thread, and the
  owner decides.
- When a decision was made in it, or something was ruled out, its reply ends
  with one line for each, `Ledger: <kind>: <what and why>`, which the
  coordinator writes into the ledger.

## The coordinator

The coordinator does little, so that a small model can do it reliably. Its
rules are in the Project instructions, whose text is
`.claude/afk/templates/project-instructions.txt`:

- It opens a thread only when the owner asks for one, with `/session-open
  <slug>` and the owner's words unchanged, and announces it by its slug. The
  read-only thread is the only one it opens unasked.
- It writes in sections, one per task, each headed by the task's slug in
  bold.
- It says which threads wait on the owner and links them, rather than
  repeating their questions.
- It keeps the check-in and the ledger, below.

**Check-in.** A rule to post every so often does nothing without a timer,
because a session acts only when something wakes it. So the coordinator ends
every turn with a one-time message to itself set 15 minutes out, for as long
as any thread is open, and keeps an hourly scheduled task behind it for the
turn where it forgets. Each one has it read every open thread's state again
and post one line for each.

**Project instructions.** When an install or update brings their text new or
changed, by First Run in `session-open` or the checklist the update prints,
the thread's reply gives it under a line reading `Project instructions:`,
whole, in a fenced block of its own, with the developer prefix the current
instructions name in place of `<PREFIX>`. When they name none, it leaves
`<PREFIX>` and says so, because the kit is public and holds no developer's
prefix. The block is for the coordinator, which compares it with the
Project's instructions and replaces them when they differ.

## The ledger

Work the coordinator does itself, such as answering, troubleshooting,
brainstorming, making an artifact or setting up a scheduled task, and what
is decided or ruled out in the read-only thread, touches no repository, so
without a record it is lost when the coordinator's context is summarized or
the coordinator is replaced. No session is warned before either, so nothing
waits for that moment.

- **Where.** A document in the host's project memory for each repository,
  `afk-ledger-<repository>.md`, with a line in the memory's index pointing
  to it, so a replacement coordinator finds it. Work that concerns no one
  repository goes in the ledger of the repository the owner names.
- **An entry** is written the turn something happens, for what no task's
  thread is carrying into the repository: numbered, never renumbered, one
  line, `<n>. <YYYY-MM-DD> <kind>: <what>. Source: <where it came from>.`
  The kind is one of `decision`, naming who made it and why, including a
  decision against something, `fact`, `value`, `made`, for something made
  outside the repository with its link, schedule or place, `gotcha`,
  `question`, `unverified` and `credential`, which names a credential by its
  label and where its value went, never the value.
- **Bringing it in.** The coordinator asks the owner for a thread opened
  with `/session-open coord`, naming the ledger and its last entry, when
  the owner closes out, when no task's thread is open and a ledger holds
  entries, and when a ledger nears the size the host's memory keeps a
  document to. The owner's yes opens it. When its reply says which entries
  it imported, the coordinator deletes those and keeps any written since.

## Turning it off

`bash .claude/afk/afk.sh coordinator off` removes this file and the Project
instructions' text and sets Coordinator to `none`. It first says to bring in
the ledger, and removes nothing until it is run again with `--ledger-done`.
The owner deletes the text from the Project's settings, where no file
reaches. Tasks, references and the rest of the kit stay, and every session
works on without a coordinator. `coordinator on` brings it back.
