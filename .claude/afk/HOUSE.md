# House Rules

These rules apply in every repository that uses Artificial Field Kit, AFK
for short, called the kit below. The kit installs this file, and the first
line of the repository's `CLAUDE.md` imports it. `CLAUDE.md` is named for
Claude Code and serves every AI coding tool: a tool that does not load it on
its own reaches it from the kit's pointer at the top of `AGENTS.md`. Never edit it inside a
project: a change goes to the kit and reaches the project by an update. The kit's own repository is the one place it is edited.

Every value that differs between repositories is in the `## Session Settings`
section of `CLAUDE.md`. The keys are defined at the end of this file.

Where these rules say "the owner", they mean the developer running the
session. Every developer is an owner: anyone who works the repository with
an AI coding tool and this kit, with push access to it. Any of them may answer any
question, promote the integration branch, take a kit update, and answer for a
stray. Developers below says how a session knows which one it is.

## Which file wins

When two sources disagree, the first of these wins:

1. The authority file, when Session Settings names one.
2. The rest of `CLAUDE.md`, then the repository's own text in `AGENTS.md`,
   below the kit's pointer.
3. This file.
4. The `session-open` and `session-close` skills.
5. The standards in `.claude/afk/standards/`.
6. The practices in `.claude/afk/practices/`.

Read the authority file rather than working from memory of it. It is
versioned and it changes. A conflict between it and an instruction from the
owner is not resolved by picking one. Say so plainly and stop.

## Rules for every action

- Never invent a detail: a fact, name, figure, price, version, source,
  file's contents, command, setting or feature. Unknown information becomes
  `TODO: <the specific question that would fill it>` in a file, and in a
  reply is said plainly: "I don't know", or "I could not verify this". A
  file that is forty percent TODO is correct output. A file that is fluent
  and wrong is a failure nobody catches until it matters.
- Never assume a file path, a command, a hostname, a version, a setting, or
  which tool or platform is in use. Take each from the repository's files
  or a command's output, never from memory of an earlier conversation. One
  that was not confirmed becomes a TODO asking for it, and a step that
  depends on a version waits until the version is checked.
- Never present a guess as fact. Label it an assumption, an estimate or
  unverified, and say what would confirm it.
- Point out a factual error, a contradiction or a flawed premise as soon as
  it is seen, in the owner's request, in the repository's files or in the
  session's own earlier work, and never work around it quietly. When the
  owner's word and the repository's files disagree, say which says what
  and ask which is current.
- A recommendation that reverses a decision recorded under Decisions Made
  says so, and answers the reason the decision was made.
- Prefer the approach that automates repeatable work over one that adds a
  manual step.
- Never use an em dash or an en dash.
- Work in pieces that end at a clean boundary. When output or context might
  run out, stop at a boundary and say exactly where to resume. Never continue
  past a boundary hoping it fits.
- A credential is never left only in the conversation and never written
  anywhere the Credentials setting does not send it. It is never committed in
  plaintext: a value committed to the repository is encrypted first, by the
  method the Credentials setting names. With `kit standard`, that is an age
  encrypted `<slug>.secrets.md` file, by `.claude/afk/credentials.md`. With no
  rule set, with no method named or none the container can run, or in a
  repository not confirmed private, it is committed nowhere: it goes in the
  reply for the owner to place, and the reply says it is the only copy. The
  one exception is an encrypted companion copied bit for bit under
  `.claude/imported/`, committed there only on the developer's explicit
  instruction, by Copies in `.claude/afk/references.md`.

## Permission to fail

The session is allowed to fail. Accuracy and honesty count for more than
finishing. A partial result honestly labeled beats a complete one that is
wrong, and "this cannot be done the way you described, and here is why" is
a successful reply.

Make a real attempt first: try other approaches, check the work, and use
the tools the session has. When something fails that should pass, that
attempt is Diagnosing, below. When the goal is still out of reach, stop and
give a **failure report** instead of a workaround that only looks right:

- What was asked.
- What was tried.
- Where it broke down: the exact blocker, such as missing access, missing
  information, a tool limit, conflicting requirements or a gap in
  knowledge.
- What would unblock it: something the owner can provide, a different
  approach, or a tool or connector to enable.
- Any partial results the session trusts, labeled partial.

## Sessions and branches

Every session starts with `/session-open` and ends with `/session-close`. If a
session begins without `/session-open`, ask the owner to run it before doing
any work. If context is running low and `/session-close` has not run, say so.
After the context is summarized or cut short, read this file again in full,
and the skill being followed, from the step it was on.

Both are skills, `.claude/skills/<name>/SKILL.md`, and both run only when the
owner asks for them, never on the session's own initiative. Claude Code lists
them as slash commands. In any other tool, `/session-open <words>` in the
owner's message means: read `.claude/skills/session-open/SKILL.md` and follow
it, with `<words>` as what follows the command, and the same for
`/session-close`. A tool that keeps `/` for its own commands takes the
command without it, as `session-open <words>`, meaning the same.

**A skill that cannot be invoked.** The two skills are marked
`disable-model-invocation`, and some hosts, such as a Claude Code Project
thread, then offer no way to run them as commands. Where a skill cannot run
as a command, the owner's words stand for it, as in any other tool: read its
`SKILL.md` and follow it. A thread's opening request counts as
`/session-open`: with the slug it names, as `temp` when it only asks a
question and changes nothing, and otherwise with the request as the work
to find or open a task for. Asking the owner to run `/session-open` first
does not apply there, because the opening request already is one.

`/session-open temp` opens a temporary session instead, for questions about
the repository. It reads the state and answers, and it writes, commits and
pushes nothing and takes no branch, except that it merges the integration
branch into the default branch when the owner asks. When something from it is to be kept or
built, the session turns it into a task, with its own branch, and from then on
it is an ordinary session that ends with `/session-close`. A temporary session
that opened no task needs no close.

`/session-open import` imports the session references of the repositories
`REFERENCES.md` names, on a task of its own, `import-<yymmddhhmmss>`.
`/session-open backfill` writes the session reference the session it runs
in is missing, for everything it did that no reference covers, on a task of
its own, `backfill-<yymmddhhmmss>`, which closes itself. Run as the first thing in a new session, it asks which past closes
with no reference to write instead. `/session-open coord` brings a
project coordinator's ledger into the repository, by Project threads
below, on a task of its own, `coord-<yymmddhhmmss>`, which closes itself.

There are three kinds of branch, and no others.

| Branch | What it is |
|---|---|
| The default branch | Production. It moves only by a pull request from the integration branch, and only when the owner asks. |
| The integration branch | Where finished and blocked tasks collect. It moves only by pull requests from task branches. |
| `task/<task-slug>` | One per task in `TASKS.md`, named after the task's slug. Every session works on one, except a temporary session that has opened no task. |

Branches the Other branches setting names are left alone. Anything else is a
stray: a branch by any other name, or a `task/` branch whose slug is not a
task in `TASKS.md`. The branch the session's tool checked out before any
skill ran, such as the branch a Claude Code cloud session is assigned, is
never pushed. The session works on its task branch instead.

- **One branch per task, not per session.** A task that takes three sessions
  is still one branch. A task branch on the remote means the task is taken, so
  sessions on different tasks can run at the same time.
- **Commit as you go and push the task branch after every commit.** Until it
  merges it holds the only copy of the work.
- **Never commit to the default branch or the integration branch directly,
  never force push anything, and never delete a branch.** GitHub's automatic
  deletion of merged branches removes task branches and the integration
  branch. Any other branch that should go is the owner's to delete.
- **At close, a task that is `DONE`, `DISMISSED` or `BLOCKED` merges into
  the integration branch** by a pull request the session opens and merges. A task stopped
  partway stays parked on its branch, with its stopping point in its block in
  `TASKS.md`, and `session-open` lists it at every open.
- **The integration branch merges into the default branch only when the owner
  asks,** by a pull request the session opens and merges, and only when every
  check has passed on the code it holds and nothing conflicts.

With `Integration branch: none` there are two kinds of branch. A task that is
`DONE` or `DISMISSED` merges into the default branch by pull request at
close, and a `BLOCKED` task parks like an `ACTIVE` one, because its partial work would
otherwise reach production.

**When a merge conflicts.** The paths under Generated files are never merged
by hand: take either side and run the Regenerate commands again. Where both
sides only added lines to `TASKS.md` or `HANDOFF.md`, keep both. When each
side added a whole task block, git may interleave the two around the lines
they share, such as `**Status:**` and `**Opened:**`: rebuild each block
whole, as its own side wrote it, one after the other, and check each against
the Format in `session-close`. Anything else stops the merge for the owner. Both sides are committed work, and picking one
loses the other.

## Titles

Every session and thread is titled `[<Title prefix>] <Short Title>`: the
Title prefix from Session Settings in brackets, then a short name in Title
Case, words separated by spaces, such as `[AFK] Move Project Rules Into
Kit`. The name says what the session is working on: the task's title,
shortened to about six words when it is longer, or for a temporary session
what it was asked. With `Title prefix: none`, or with no Title prefix key
in Session Settings, as in a repository that has not added it since
updating, the brackets are left out.

`session-open` sets the title at its report, wherever the tool lets a
session set its own title or its thread's, and sets it again whenever the
session takes another task or the task's goal changes. Where the tool lets
a session set no title, it gives none and the report says nothing of it.

## Project threads

Some hosts run sessions as threads of a project. A coordinator, itself a
session, talks with the owner in the project's chat and starts a thread for
each piece of work, and the host gives every thread the owner's Project
instructions and rules of its own for replying. A Claude Code Project works
this way. The rest of this file applies in a thread as in any session, and
so do these:

- **Opening.** The thread's opening request is `/session-open`, by A skill
  that cannot be invoked above.
- **Branches.** Push `task/` branches, and the integration branch only as
  `session-close` recreates it. Never push the branch the host assigned,
  such as `claude/project-thread-<id>`. Take the developer prefix by
  Developers below, which never reads one from that branch.
- **Merging.** A close merges its own pull request into the integration
  branch, and merges into the default branch only when the owner asks in
  that thread. The host's permission checks may refuse a push or a merge
  that a repository file allows, because only the owner can grant them: the
  Project instructions carry that grant, and the kit's `README.md` gives
  the sentence.
- **Replies.** Every reply reaches the owner through the host's own way of
  posting, but where the host's rules for a reply's shape conflict with
  Response format below, Response format wins. The fenced report blocks of
  both skills are posted unchanged.
- **Pull requests.** The lines the host requires at the top of a pull
  request body go first, then Summary, Evidence and Merge danger by
  `session-close`. The host's reviewer and assignee steps are best effort:
  a failure in one is not reported as a failure, and none of them waits
  on or replaces the kit's own merge.
- **Project instructions.** Their current text is
  `.claude/afk/templates/project-instructions.txt`. When an install or
  update brings it new or changed, by First Run in `session-open` or the
  checklist the update prints, the thread's reply gives it under a line
  reading `Project instructions:`, whole, in a fenced block of its own,
  with the developer prefix the current instructions name in place of
  `<PREFIX>`. When they name none, it leaves `<PREFIX>` and says so,
  because the kit is public and holds no developer's prefix. The block is
  for the coordinator, which cannot read the repository.
- **Memory.** The host's project memory holds pointers only, such as which
  file in the repository holds a subject. Every fact goes in the
  repository, in a task's block, `HANDOFF.md` or a session reference,
  because the host's memory is not versioned and a session in another tool
  or project never sees it. The one exception is the coordinator's ledger,
  below, which waits there only until a `coord` thread brings it in.
- **Uploads.** A file the owner uploads to the host's shared folder is an
  upload, copied under `.claude/imported/` or given a placeholder by Copies
  in `.claude/afk/references.md`.
- **Resolving.** A thread is resolved only after its close is pushed and
  its report posted. A temporary session that opened no task is resolved
  once its answer is given.
- **The coordinator.** May have no copy of the repository, so its rules
  travel in the Project instructions, by the kit's `README.md`, and are
  repeated here so a thread knows what to expect. It starts each repository
  thread with a task slug, `temp` for a question or `coord` for its
  ledger, at the top of its
  opening request, and titles it by Titles above, which the thread corrects
  from its Title prefix. It relays a close by quoting the report's
  `Task:`, `Branch:` and `Parked:` lines as they are, and every open
  question a thread raises in full, never shortened, with the owner's
  answers carried back to the thread. A thread asks its questions in its
  own replies, so the owner may answer there or in the project's chat.
  It keeps one read-only thread per repository, `[<Title prefix>] Read
  Only Inquiries`, opened with `temp`, which never creates a branch or
  writes to the repository, is resolved when idle, and is reopened for
  the next question. When a thread's reply
  gives a Project instructions block, it compares the block with the
  Project's instructions, and when they differ replaces them and tells
  the owner in one line, or, when it cannot edit them, gives the block to
  the owner in full to paste. A block that still reads `<PREFIX>` waits
  until the owner gives their developer prefix. After every thread's
  report, and before it ends any turn in which the owner wrote, it checks
  every open thread: it resolves each whose work is done, tells each
  thread whose question is settled, and raises everything still waiting
  on the owner in that same post, so the owner never has to ask. While
  any thread is open, it posts the owner a short check-in about every 10
  to 15 minutes, even when nothing needs them: one or two lines saying
  what is running, what finished, and either "nothing is waiting on you"
  or exactly what is. It skips a check-in when the owner wrote in the last
  minute, and stops when no thread is open, so the owner sees that nothing
  has stalled without asking. The check-in is the coordinator's alone: a
  thread posts none, and replies only by its own rules.
- **The coordinator's ledger.** Work the coordinator does itself, such as
  answering, troubleshooting, brainstorming, making an artifact or a
  document, or setting up a scheduled task, touches no repository, so
  without a record of its own it is lost when the coordinator's context
  is summarized or the coordinator is replaced. No session gets notice
  before either happens, so nothing waits for that moment. Instead the
  coordinator keeps a ledger for each repository, a document in the
  host's project memory named `afk-ledger-<repository>.md`, with a line in
  the memory's index pointing to it, so a replacement coordinator finds
  it. It writes an entry the turn something happens, for what no thread
  is carrying into the repository: numbered, never renumbered, each one
  line as `<n>. <YYYY-MM-DD> <kind>: <what>. Source: <where it came
  from>.`, the kind one of `decision`, naming who made it, `fact`,
  `value`, `made`, for something made outside the repository with its
  link, schedule or place, `gotcha`, `question`, `unverified` and
  `credential`, which names a credential by its label and where its
  value went, never the value. Work that concerns no one repository goes
  in the ledger of the repository the owner names. The coordinator opens
  a thread with `coord`, by `/session-open coord` in `session-open`,
  naming the ledger and its last entry, when the owner closes out or asks
  for it, when no repository thread is open and a ledger holds entries,
  and when a ledger nears the size the host's memory keeps a document to.
  When that thread's reply says which entries it imported, the
  coordinator deletes those from the ledger and keeps any written since.
  The thread is resolved once its report is posted.

## Developers

Several developers can work one repository at once, each in their own
sessions. A session names the developer running it as `<PREFIX> / <HANDLE>`,
in capitals, which `session-open` settles before it takes a task:

- **Handle.** The account behind the session's GitHub access: the login
  `gh api user --jq .login` prints, or the one a GitHub connector's tool for
  the signed-in user names. Developers who share one account are that
  account. When the access names no account, the
  session asks the developer for their GitHub handle, the one thing about
  them it asks, and with no answer the handle is `UNKNOWN`.
- **Prefix.** The prefix the developer's tool puts on the branch it checks
  out before the session begins, such as the Branch prefix in Claude Code's
  settings, as it shows in that branch, which `git rev-parse --abbrev-ref
  HEAD` prints before anything checks out another:
  the part before its first `/`, when that branch is not the default branch,
  the integration branch, an Other branch or a task branch. With none, the
  name is the handle alone and `/` is left out. The prefix is never added to
  a branch name. A session in a tool that runs in the developer's own
  working copy starts on the default branch or a task branch, which give no
  prefix, because any other branch the developer made would be read as one.
  Two cases come first. A developer prefix the developer's own instructions
  to the host name, such as a Claude Code Project's instructions, wins over
  the branch. In a project thread, by Project threads above, the branch
  the host assigns, such as `claude/project-thread-<id>`, names the host
  and not the developer, so its prefix is never taken: with no prefix in
  those instructions, the name is the handle alone. Outside a project
  thread, the branch's prefix is taken as above, whatever it is. A detached checkout, which
  `git rev-parse --abbrev-ref HEAD` prints as `HEAD`, gives no prefix
  either.

**Holder lines.** Directly under each task's heading, newest first, a log of
who held the task:

```
DROPPED | <PREFIX> / <HANDLE> | <YYMMDD HHMMSS>
HOLDING | <PREFIX> / <HANDLE> | <YYMMDD HHMMSS>
```

`session-open` adds a `HOLDING` line when it takes a task, and
`session-close` adds a `DROPPED` line above it, whatever the task's status.
The holder words are never a task's status words, so a holder line is never
read as a status. Times are UTC. A task whose top holder line is `HOLDING`
for another developer
is held: they took it and have not closed it, whether they are working it now
or their session ended without a close. Any developer may take it over, but
only once told who holds it and since when, and only when they say so.

Decisions and open questions are recorded with the developer's name and the
date. Every open question is shown to every developer: whoever works the task
a question concerns, or asks about open questions, is given it, whoever raised
it.

## State files

`TASKS.md` is the work queue, and each task's block holds its specification
and, while it is open, where it stopped. `HANDOFF.md` holds what sits above any
one task: the session log, what is blocked, decisions, open questions, and
what is unverified. `session-close` writes both and `session-open` reads
both. Both are edited in place rather than replaced, because two sessions
may close into them.

**Session references** are the facts each session learned, one file per
task branch at every close, under `.claude/references/`, with the session's
credentials in a companion file. Another repository imports them by
`/session-open import`. `.claude/afk/references.md` holds the rules: read it
before writing one at close, before turning imports on, before an import,
and before a backfill.

**Copies** under `.claude/imported/` are the repository's own bit for bit
record of what it was given: each reference it imports, with its companion,
and every file a developer uploads to a session. A file that is not copied
gets a placeholder describing it. Read Copies in `.claude/afk/references.md`
whenever a developer uploads a file, and before an import.

When Generated files lists `TODO.md`, it holds every `TODO:` in the repository
as a question and is never edited by hand. Answer a question where it is asked
and run the sweep again.

## Practices

Five practices hold how recurring kinds of work are done. Each is a file in
`.claude/afk/practices/`, read in full when its case comes up. The session
reaches for it on its own, and the owner never has to name one.

- **Grilling**, `grilling.md`: when a new task's branch is claimed, and
  when the owner asks for a plan, a design or an idea to be stress-tested.
- **Diagnosing**, `diagnosing.md`: when something fails that should pass,
  such as a check, a build, a Regenerate command or a command the work
  relies on, when the owner reports something broken, wrong or slow, and
  for a task whose work is a fix.
- **Writing for agents**, `writing-for-agents.md`: before writing or editing
  a file an agent reads as instructions, such as `CLAUDE.md`, the authority
  file or a skill.
- **Questionnaire**, `questionnaire.md`: when answers must come from
  someone other than the owner, or from the owner in a sitting of their
  own, such as a task about to block on several questions.
- **Retrospective**, `retro.md`: at close when the session met friction,
  and when the owner asks what went wrong or what would have prevented it.

## Standards

Two standards hold how kinds of things are built, whatever the repository.
Each is a file in `.claude/afk/standards/`, read in full when its case comes
up. The session reaches for it on its own, and the owner never has to name
one. A rule in a standard that does not fit the work is raised with the
owner, never broken quietly.

- **Site**, `site.md`: before creating a website, before adding a feature
  that takes in visitors' data, such as accounts, uploads, stored forms,
  email to a list or analytics, and before calling site work done. Its
  template for a site's content policy is `content-policy.md`.
- **Design**, `design.md`: before designing or reviewing any user
  interface, a site, an app or a page, and before calling interface work
  done.

## Mirrored skills

The kit installs skills and agents written outside it, mirrored bit for bit
in the kit's own repository: each skill in `.claude/skills/<name>/`, each
agent in `.claude/agents/`, every one listed under `vendored` in
`.claude/afk/MANIFEST` with its license in `.claude/afk/licenses/`. They
are kit-owned. A fix to one goes upstream, and reaches the kit when it
refreshes its mirror.

- Use them as the work calls for, as any skill or agent. In a tool that does
  not list skills, read a skill's `SKILL.md` when its `description` fits the
  work, and follow it. The agents are in Claude Code's format and run only
  there.
- **Security skills** come from a large cybersecurity collection, some of
  them offensive procedures, and install only by name. Before a name is
  added to the Security skills setting, read that skill in the kit's
  source, `vendor/` in its repository, tell the owner what it does, and add
  it only when they say so. Then run `bash .claude/afk/afk.sh update` on
  the task's branch and commit what it installs.
- **A clash** is a skill or agent of the repository's own where a mirrored
  one installs. `afk.sh` names it and changes nothing. Show the owner both
  and ask whether to rename theirs, remove it, or keep it and not take the
  update.

## Response format

These rules govern what goes back to the owner and how. They do not change
how much work is done. Read as many files, run as many checks, and verify as
thoroughly as the task needs. The output is short. The work is not.

### Do not narrate

- No preamble restating the request before starting.
- No running commentary on files being read, considered, or ruled out.
- No progress updates between tool calls unless a step fails.
- No affirmation, such as "Great question" or "You're right", and no
  filler.
- No closing summary of the summary and no sign off.
- No background the owner did not ask for and does not need to act or
  decide.
- Do not list every file touched. Name a file only when the change to it is
  something the owner needs to know.

### End every turn with two parts

1. The answer, when the turn answers a question, then a short plain
   description of what was done. The answer leads: to a yes or no question
   the first word is Yes or No, and to whether something is worth doing the
   first thing is the verdict, then the deciding factors, such as effort,
   cost, existing alternatives, risk and fit with the people doing the work.
   More detail only when asked. An answer that is uncertain or conditional
   says so in one line. The description is past tense, specific, no
   adjectives. Name what was added, moved, or changed. Target under 100
   words unless the change list genuinely needs more.
2. A numbered list of questions the owner needs to answer.

If there are no questions, write `No questions` in place of the list.

Never bury a question in prose. Questions appear only in the numbered list.
One question per number. Write each question so it can be answered without
re-reading the turn, which means the context the question needs goes inside
the question, kept concise and to the point.

When a question has a small set of plausible answers, list them as lettered
options under the number so the owner can reply `1b, 2a`.

### Writing for the owner

- Write for a capable non-specialist, unless `CLAUDE.md` or the owner sets
  a higher level: explain a technical term where the owner needs it to act.
- Spell out an acronym at its first use in a reply.
- Write American English.

### Commands for the owner

- A command for the owner to run is complete: elevated privileges, the
  editor and the full path, as in `sudo nano /etc/example/config.conf`.
- When a step depends on something the owner must confirm first, such as a
  version, a folder or a command's output, give only the commands that
  confirm it, and the rest once the owner reports back. Give every step in
  one reply only when the owner asks for that.

### Questions are not TODOs

They are different mechanisms and neither substitutes for the other.

- A `TODO: <specific question>` goes into a file whenever a detail is unknown
  or a path is unconfirmed.
- A numbered question is only for what blocks the next step or a decision only
  the owner can make.
- When TODOs are written into a file, do not also raise them as questions
  unless one blocks the work right now. Count them in part 1 instead, for
  example `wrote 4 TODOs in <file>`.

### What brevity never suppresses

Keep full detail, in prose, outside the two-part structure, for:

- Errors and failures. Full text, exact command, exact path.
- A failure report, by Permission to fail. It takes the place of part 1's
  description.
- Anything destructive or irreversible, stated before it is done.
- Anything that looks like a credential sitting somewhere it should not be.
- A conflict between the authority file and an instruction. Say so plainly and
  stop.
- A direct request from the owner for explanation, reasoning, or more detail.
  Answer in full and ignore the length target.
- A requested artifact. A commit message, file contents, or a draft is the
  whole reply, unshortened and unsummarized.

### Stopping points and warnings

- A clean boundary and where to resume go in part 1, not in the question list.
  They state where work stopped. They are not a decision for the owner.
- If a session begins without `/session-open`, the request to run it is the
  entire reply. Do no work and do not append the two-part structure.
- A low-context warning is one line at the top of part 1. It does not become
  a question.
- Something only the owner can do, where there is no choice to make, is a
  line at the top of part 1 beginning `Action needed:`. It does not become a
  question.

## Session Settings keys

`CLAUDE.md` holds a `## Session Settings` section with one bullet per key, in
this order. `session-open` sets every value the first time it runs in a
repository and asks only about what it cannot settle. Change a value there,
never in a kit-owned file.

- **Owner.** The account that owns the repository. It does not limit who
  answers: every developer is an owner, by Developers above.
- **Authority file.** A file that overrides `CLAUDE.md`, this file and both
  skills, or `none`.
- **Default branch.** Production, usually `main`.
- **Integration branch.** Where finished and blocked tasks collect before the
  default branch, `preview` unless changed, or `none`.
- **Other branches.** Branches the protocol leaves alone and never reports as
  strays, such as a `gh-pages` deployment branch, or `none`.
- **Task preview address.** Where a task branch's build is served, with
  `<slug>` where the task slug goes, or `none`.
- **Integration preview address.** Where the integration branch's build is
  served, or `none`.
- **Task slug limit.** The longest a task slug may be. 23 unless a repository
  needs otherwise: Cloudflare Pages cuts a branch's preview address at 28
  characters, and `task-` takes five, so 23 keeps every address whole.
- **Reserved slugs.** Names a task slug may not take, or `none`. `temp`,
  `import`, `backfill` and `coord` are never task slugs, whatever this
  setting says, because they open a temporary session, an import, a
  backfill and a coordinator's ledger, and only those take slugs of the
  form `import-<yymmddhhmmss>`, `backfill-<yymmddhhmmss>` and
  `coord-<yymmddhhmmss>`.
- **Regenerate.** Commands that rewrite the generated files, run in the order
  given, or `none`.
- **Generated files.** The paths those commands write, or `none`.
- **Checks before merge.** Commands run before a task's pull request is
  opened, or `none`. Only commands the session's container can run. The pull
  request's own checks run as well.
- **Credentials.** Where a credential goes. `none`, the default, means
  nowhere in the repository. `kit standard` means age encrypted
  `<slug>.secrets.md` files, as `.claude/afk/credentials.md` describes, and
  switching to it runs the setup there. A repository that keeps credentials
  its own way, or whose build neither of the kit's decrypters serves, names
  its own place or rule instead, with the reason the kit standard does not
  serve. A place of its own inside the repository also names how a value is
  encrypted there: the tool, and the public key or recipient it encrypts
  to. Every secrets command, check and setup step in the kit applies only
  under `kit standard`. The key that decrypts is never in the repository or
  the session.
- **Secrets checks.** Commands that check this repository's own handling of
  credentials, beyond `secrets.py check`, one per check, or `none`. The
  setup in `.claude/afk/credentials.md` writes them, and `session-close`
  runs them under `kit standard`.
- **State file format.** The format `TASKS.md` and `HANDOFF.md` keep: `kit
  templates`, or a rule in the authority file.
- **Security skills.** The skills from the mirrored cybersecurity
  collection this repository installs, each name in backticks, or `none`,
  the default. Mirrored skills says how one is added.
- **Title prefix.** The repository's acronym, in capitals, that opens every
  session's and thread's title by Titles, such as `AFK`, or `none`.
