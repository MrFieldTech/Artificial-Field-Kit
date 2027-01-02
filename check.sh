#!/usr/bin/env bash
# Checks the kit before it merges. Run from anywhere: bash check.sh
#
# 1. No kit-owned file holds an address, and neither one nor a session
#    reference holds a name on the private list of project terms when one is
#    given.
# 2. No file in the repository holds an em dash or an en dash, outside the
#    mirrors under vendor/.
# 3. The scripts parse, each skill's frontmatter is whole, every practice
#    is pointed at and every pointer names a practice that exists, the
#    AGENTS.md pointer names files that exist and opens this repository's
#    AGENTS.md, and every kit-owned directory keeps LF line endings.
# 4. A task block's field lines and holder lines read the same wherever a
#    kit-owned file or this repository's TASKS.md writes them out.
# 5. VERSION is a version number, CHANGELOG.md has an entry for it, and the
#    README's update block names it.
# 6. An install into a scratch repository works end to end: the manifest,
#    the status line, the guard against overwriting local edits, the
#    pointer in AGENTS.md, an update bringing a repository's own files to
#    the current release, the coordinator's rules turning on and off, the
#    merge check, the mirrored skills and agents, and the TODO sweep.
# 7. The secrets tool stores, places, locks, checks, shows, rekeys and
#    decrypts values with age, and prints the steps for keys. Fails when
#    age is not installed. The Node decrypter is tested when
#    node is installed, fully when CHECK_NODE_MODULES names a node_modules
#    directory holding the age-encryption package.
# 8. The script behind /go-public finds everything planted in a made-up
#    repository, and its copy carries no history. Fails when gitleaks is
#    not installed.
# 9. This repository's own TODO.md is current.
#
# Exits non-zero on the first section that fails, after printing why.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
AFK_ROOT="$(pwd)"

AFK_OWNED=(.claude/afk .claude/skills/session-open .claude/skills/session-close .claude/skills/go-public)

fail() {
  printf 'check: %s\n' "$*" >&2
  exit 1
}

# 1. A kit-owned file is installed into every repository, public or private,
# so it may name no project, person, account, host or address.
#
# Addresses are caught by pattern: a web address, an email address, or a
# host name under a common top-level domain.
ADDRESS='https?://|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}|\b[A-Za-z0-9-]+\.(com|net|org|io|dev|app|gg|co|us|me|ai)\b'
# grep exits 1 when nothing matches and 2 when it cannot search, which must
# fail the check rather than pass it.
#
# A standard writes addresses with a placeholder for the host, such as
# https://www.<domain>/, which name no project. A whole address is allowed
# when its host is a <placeholder> or localhost, or when it is the sitemap
# protocol's XML namespace or the escaped prefix a check command greps for.
ALLOWED='^((https?://)?(www\.)?<[a-z-]+>|https?://localhost[:/]|http://www\.sitemaps\.org/schemas/sitemap/0\.9$|https://www\\\.$)'
status=0
# The licenses of the mirrors under .claude/afk/licenses/ are upstream's text,
# kept whole, and name only their own license's address.
hits="$(grep -rnIE --exclude-dir=licenses "$ADDRESS" "${AFK_OWNED[@]}")" || status=$?
[ "$status" -ne 0 ] && [ "$status" -ne 1 ] && fail "the address pattern could not be searched"
bad=""
while IFS= read -r line; do
  [ -n "$line" ] || continue
  text="${line#*:*:}"
  tokens="$(grep -oE "[^[:space:]\`\"'(]*(${ADDRESS})[^[:space:]\`\"')]*" <<< "$text" || true)"
  if grep -vqE "$ALLOWED" <<< "$tokens"; then bad+="$line"$'\n'; fi
done <<< "$hits"
if [ -n "$bad" ]; then
  printf '%s' "$bad"
  fail "the lines above hold an address, which belongs to one project"
fi
# Names cannot be caught by pattern, so they come from a list kept out of
# this public repository: the AFK_PRIVATE_TERMS environment variable, or an
# untracked .private-terms file, holding one extended regular expression. Add
# a term there whenever a project's detail leaks in. Without either, this
# part is skipped and the line below says so.
terms="${AFK_PRIVATE_TERMS:-}"
if [ -z "$terms" ] && [ -f .private-terms ]; then
  terms="$(tr -d '\n' < .private-terms)"
fi
# This repository's own session references and copies are public too, so
# they are held to the same list. CLAUDE.md has the close redact a match
# before a reference is committed, and a copy holding one is not made.
TERMS_SCANNED=("${AFK_OWNED[@]}")
[ -d .claude/references ] && TERMS_SCANNED+=(.claude/references)
[ -d .claude/imported ] && TERMS_SCANNED+=(.claude/imported)
if [ -n "$terms" ]; then
  status=0
  grep -rnIE "$terms" "${TERMS_SCANNED[@]}" || status=$?
  [ "$status" -ne 0 ] && [ "$status" -ne 1 ] && fail "the private terms are not a valid pattern"
  [ "$status" -eq 0 ] && fail "the lines above name something that belongs to one project"
  echo "check: kit-owned files hold no address, and they, the references and the copies name no project"
else
  echo "check: kit-owned files hold no address (no private terms given, so names were not checked)"
fi

# 2. The house rules forbid the em dash and the en dash, in the kit as
#    everywhere else. The mirrors under vendor/ are kept bit for bit as
#    upstream wrote them, and are not the kit's writing.
if git ls-files -z -- . ':!vendor' | xargs -0 grep -nI -e $'\xe2\x80\x94' -e $'\xe2\x80\x93' --; then
  fail "the lines above hold an em dash or an en dash"
fi
echo "check: no em dash or en dash"

# 3. Syntax, skill frontmatter, and line endings. A checkout on Windows
# turns LF into CRLF unless .gitattributes says otherwise, and bash cannot
# run afk.sh with CRLF endings.
bash -n .claude/afk/afk.sh
for script in .claude/afk/todo_sweep.py .claude/afk/secrets.py .claude/skills/go-public/go_public.py; do
  python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$script"
done
if command -v node >/dev/null 2>&1; then
  node --check .claude/afk/secrets-decrypt.mjs
fi
for skill in session-open session-close go-public; do
  file=".claude/skills/$skill/SKILL.md"
  [ "$(sed -n 1p "$file")" = "---" ] || fail "$file does not open with frontmatter"
  grep -qx "name: $skill" "$file" || fail "$file does not name itself $skill"
  grep -qx "disable-model-invocation: true" "$file" || fail "$file can be invoked by the model"
  grep -q '^description: ' "$file" || fail "$file has no description"
done
# A practice is read only when a pointer names it, so a practice no pointer
# names is never read, and a pointer to a missing file sends a session
# nowhere. HOUSE.md's Practices section is where every practice is named.
practices_section="$(sed -n '/^## Practices$/,/^## /p' .claude/afk/HOUSE.md)"
[ -n "$practices_section" ] || fail "HOUSE.md has no Practices section"
for file in .claude/afk/practices/*.md; do
  grep -qF "\`$(basename "$file")\`" <<< "$practices_section" \
    || fail "HOUSE.md's Practices section does not name $file"
done
for name in $(grep -oE '`[a-z-]+\.md`' <<< "$practices_section" | tr -d '`' | sort -u); do
  [ -f ".claude/afk/practices/$name" ] || fail "HOUSE.md names the practice $name, which does not exist"
done
standards_section="$(sed -n '/^## Standards$/,/^## /p' .claude/afk/HOUSE.md)"
[ -n "$standards_section" ] || fail "HOUSE.md has no Standards section"
for file in .claude/afk/standards/*.md; do
  grep -qF "\`$(basename "$file")\`" <<< "$standards_section" \
    || fail "HOUSE.md's Standards section does not name $file"
done
for name in $(grep -oE '`[a-z-]+\.md`' <<< "$standards_section" | tr -d '`' | sort -u); do
  [ -f ".claude/afk/standards/$name" ] || fail "HOUSE.md names the standard $name, which does not exist"
done
for path in $(grep -rhoE '\.claude/afk/standards/[a-z-]+\.md' "${AFK_OWNED[@]}" | sort -u); do
  [ -f "$path" ] || fail "a kit-owned file points at $path, which does not exist"
done
for path in $(grep -rhoE '\.claude/afk/practices/[a-z-]+\.md' "${AFK_OWNED[@]}" | sort -u); do
  [ -f "$path" ] || fail "a kit-owned file points at $path, which does not exist"
done
for dir in "${AFK_OWNED[@]}"; do
  grep -qx '\* text eol=lf' "$dir/.gitattributes" 2>/dev/null \
    || fail "$dir has no .gitattributes keeping LF line endings"
done
if grep -rlI $'\r' "${AFK_OWNED[@]}"; then
  fail "the files above hold a carriage return"
fi
echo "check: scripts parse, skills are whole, practices and standards are pointed at, and line endings stay LF"

# The pointer for other tools names the files a session reads first, and
# this repository's own AGENTS.md carries the current pointer.
for path in CLAUDE.md .claude/afk/HOUSE.md .claude/skills/session-open/SKILL.md \
  .claude/skills/session-close/SKILL.md; do
  grep -qF "\`$path\`" .claude/afk/templates/AGENTS.md \
    || fail "the AGENTS.md template does not name $path"
  [ -f "$path" ] || fail "the AGENTS.md template names $path, which does not exist"
done
pointer_lines="$(wc -l < .claude/afk/templates/AGENTS.md)"
[ "$(head -n "$pointer_lines" AGENTS.md)" = "$(cat .claude/afk/templates/AGENTS.md)" ] \
  || fail "AGENTS.md does not open with the current .claude/afk/templates/AGENTS.md"

# 4. A task block's format is written out in more than one file, and a
# field or holder line added to one copy and missed in another is caught
# nowhere else. .claude/afk/templates/TASKS.md is the source. Every fenced
# example of the format in a kit-owned file, and in this repository's
# TASKS.md, must read exactly as the template's: the whole field block, and
# a holder line as one of the template's two lines or both in its order.
# Only text above a TASKS.md file's Open Tasks heading is read, so a task's
# own lines are never compared.
python3 - "${AFK_OWNED[@]}" TASKS.md <<'EOF' || fail "a task block's format differs from .claude/afk/templates/TASKS.md, as printed above"
import pathlib, re, sys

def examples(path):
    text = pathlib.Path(path).read_text(encoding="utf-8")
    if pathlib.Path(path).name == "TASKS.md":
        text = text.split("\n## Open Tasks", 1)[0]
    blocks, block = [], None
    for line in text.splitlines():
        if line.startswith("```"):
            if block is not None:
                blocks.append(block)
            block = None if block is not None else []
        elif block is not None:
            block.append(line)
    return blocks

# The holder words before 1.10.0 are matched too, so a copy left on them fails.
holder = re.compile(r"(HOLDING|DROPPED|(IN)?ACTIVE) \| ")
template = ".claude/afk/templates/TASKS.md"
blocks = examples(template)
holders = [b for b in ([l for l in b if holder.match(l)] for b in blocks) if b]
labels = re.compile(r"\*\*[A-Z][a-z]+:\*\* ")
fields = [b for b in ([l for l in b if labels.match(l)] for b in blocks) if b]
if len(holders) != 1 or len(fields) != 1:
    sys.exit(f"check: {template} must hold one fenced holder example and one fenced field block")
holders, fields = holders[0], fields[0]
field = re.compile("|".join(re.escape(l.split(" ", 1)[0] + " ") for l in fields))

files = []
for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    files += sorted(p.rglob("*.md")) if p.is_dir() else [p]
bad = False
for path in files:
    for block in examples(path):
        found = [l for l in block if holder.match(l)]
        if found and found != holders and not (len(found) == 1 and found[0] in holders):
            print(f"{path}: holder lines\n  " + "\n  ".join(found), file=sys.stderr)
            bad = True
        found = [l for l in block if field.match(l)]
        if found and found != fields:
            print(f"{path}: field lines\n  " + "\n  ".join(found), file=sys.stderr)
            bad = True
sys.exit(1 if bad else 0)
EOF
echo "check: task block formats match the template"

# 5. Every release is numbered and recorded.
version="$(tr -d '[:space:]' < VERSION)"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "VERSION holds '$version', not a version number"
grep -q "^## $version\b" CHANGELOG.md || fail "CHANGELOG.md has no '## $version' entry"
grep -qx "/session-open afk-update-${version//./-}" README.md \
  || fail "README.md's update block does not open with /session-open afk-update-${version//./-}"
echo "check: version $version is recorded"

# The Project instructions README.md gives are the ones an install or update
# asks a Claude Code Project to paste.
readme_instructions="$(awk '/^## Claude Code Projects$/{f=1} f&&/^```text$/{g=1;next} g&&/^```$/{exit} g' README.md)"
[ "$readme_instructions" = "$(cat .claude/afk/templates/project-instructions.txt)" ] \
  || fail "README.md's Project instructions differ from .claude/afk/templates/project-instructions.txt"
echo "check: README.md quotes the Project instructions the kit installs"

# 6. End to end, in a scratch repository with nothing of its own.
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
repo="$scratch/repo"
git init --quiet "$repo"
git -C "$repo" -c user.name=check -c user.email=check@example.invalid \
  commit --quiet --allow-empty -m "empty"

# Install from a clean clone of this checkout's HEAD, so uncommitted edits do
# not make the status line disagree with itself.
git clone --quiet "file://$AFK_ROOT" "$scratch/kit"
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" >/dev/null

for file in $(cd "$scratch/kit" && find "${AFK_OWNED[@]}" -type f | sort); do
  case "$file" in
    .claude/afk/coordinator.md|.claude/afk/templates/project-instructions.txt)
      [ ! -e "$repo/$file" ] || fail "install gave $file to a repository whose Coordinator is not yes"
      continue ;;
  esac
  [ -f "$repo/$file" ] || fail "install left out $file"
  grep -q "  $file\$" "$repo/.claude/afk/MANIFEST" || fail "MANIFEST does not list $file"
done
[ -x "$repo/.claude/afk/afk.sh" ] || fail "install left afk.sh without its execute bit"

status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
[ "$status" = "$version, current" ] || fail "status after install reads '$status', not '$version, current'"

printf '\nA local edit.\n' >> "$repo/.claude/afk/HOUSE.md"
status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
case "$status" in
  *"edited locally: .claude/afk/HOUSE.md"*) ;;
  *) fail "status did not report a local edit: '$status'" ;;
esac
if AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" >/dev/null 2>&1; then
  fail "install overwrote a kit-owned file edited in place"
fi
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" --discard-local-edits >/dev/null
status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
[ "$status" = "$version, current" ] || fail "status after reinstall reads '$status'"

(cd "$repo" && bash .claude/afk/afk.sh update >/dev/null)
status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
[ "$status" = "$version, current" ] || fail "status after update reads '$status'"
echo "check: install, status, and update work"

# An update is fetched by the release a repository has, whose sparse clone
# knows nothing of a skill the kit gained since, and the skill must still
# arrive. One of the repository's own by that name stops the install.
narrow="$scratch/narrow"
git clone --quiet --sparse "file://$scratch/kit" "$narrow"
git -C "$narrow" sparse-checkout set --no-cone /VERSION /.claude/afk/ /.claude/kit/ \
  /.claude/skills/session-open/ /.claude/skills/session-close/ /vendor/SOURCES
[ ! -e "$narrow/.claude/skills/go-public" ] || fail "the narrow clone is not narrow, so it tests nothing"
taken="$scratch/taken"
git init --quiet "$taken"
mkdir -p "$taken/.claude/skills/go-public" && printf 'ours\n' > "$taken/.claude/skills/go-public/SKILL.md"
AFK_SOURCE="$scratch/kit" bash "$narrow/.claude/afk/afk.sh" install "$taken" >/dev/null 2>&1 \
  && fail "install replaced a go-public skill of the repository's own"
[ "$(cat "$taken/.claude/skills/go-public/SKILL.md")" = ours ] && [ ! -e "$taken/.claude/afk" ] \
  || fail "an install stopped by the repository's own go-public skill changed something"
rm -r "$taken/.claude"
AFK_SOURCE="$scratch/kit" bash "$narrow/.claude/afk/afk.sh" install "$taken" >/dev/null
[ -f "$taken/.claude/skills/go-public/go_public.py" ] || fail "an update fetched by an older release left out go-public"
echo "check: a skill the kit gained reaches a repository on an older release"

# The kit's pointer at the top of AGENTS.md, for tools other than Claude
# Code: written when missing, added above a repository's own text, rewritten
# in place when stale, and never written through a link.
pointer="$scratch/kit/.claude/afk/templates/AGENTS.md"
cmp -s "$repo/AGENTS.md" "$pointer" || fail "install did not write AGENTS.md from its template"
own="$scratch/own"
git init --quiet "$own"
printf '# Our rules\n\nthe repository'"'"'s own\n' > "$own/AGENTS.md"
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$own" >/dev/null
[ "$(head -n "$(wc -l < "$pointer")" "$own/AGENTS.md")" = "$(cat "$pointer")" ] \
  || fail "install did not put the kit's pointer at the top of an AGENTS.md that had none"
grep -qx "the repository's own" "$own/AGENTS.md" || fail "install lost the text of an AGENTS.md that was there"
sed 's/^# Instructions For Any AI Coding Tool$/# A stale pointer/' "$own/AGENTS.md" > "$own/AGENTS.md.old"
mv "$own/AGENTS.md.old" "$own/AGENTS.md"
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$own" >/dev/null
grep -q 'A stale pointer' "$own/AGENTS.md" && fail "install did not rewrite a stale pointer in AGENTS.md"
[ "$(grep -c '^<!-- afk:pointer:start' "$own/AGENTS.md")" = 1 ] || fail "install wrote the pointer into AGENTS.md twice"
grep -qx "the repository's own" "$own/AGENTS.md" || fail "rewriting the pointer lost the text below it"
linked="$scratch/linked"
git init --quiet "$linked"
printf 'the settings\n' > "$linked/CLAUDE.md"
ln -s CLAUDE.md "$linked/AGENTS.md"
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$linked" >/dev/null
[ "$(cat "$linked/CLAUDE.md")" = "the settings" ] || fail "install wrote the pointer through an AGENTS.md link"
echo "check: AGENTS.md takes the kit's pointer and keeps the repository's own text"

# An update brings a repository's own files to the current release in one
# pass, whatever release it had: CLAUDE.md gains every Session Settings key
# it lacks and keeps the rest, TASKS.md and HANDOFF.md take the current
# format, a second update changes nothing, and what only a session can do
# is printed as one checklist.
behind="$scratch/behind"
git init --quiet "$behind"
git -C "$behind" remote add origin https://example.invalid/someone/Field-Notes_app.git
AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$behind" >/dev/null
cat > "$behind/CLAUDE.md" <<'BEHIND'
@.claude/afk/HOUSE.md

# Project

## Session Settings

- **Owner:** someone
- **Default branch:** `main`
- **Regenerate:** `python3 .claude/kit/todo_sweep.py
  --exclude x`
- **Credentials:** none
- **State file format:** kit templates

## Project rules

- the repository's own rule
BEHIND
cat > "$behind/TASKS.md" <<'BEHIND'
# Tasks

an old description

## Open Tasks

### One

INACTIVE | GRM / X | 261001 000000
ACTIVE | GRM / X | 261001 000000

**Slug:** `one`
**Status:** ACTIVE

### Two

**Slug:** `temp`
**Status:** DONE
**Dropped:** not wanted
BEHIND
cat > "$behind/HANDOFF.md" <<'BEHIND'
# Session Handoff

an old description

## Session Log

| Date | Tasks touched | Work commits |
|---|---|---|
| 2026-01-01 | `one` | `abc1234` |

## Decisions Made

- a decision

## Open Questions For someone

- a question?

## Credentials In Transit

None.

## Flagged As Unverified

- a flag
BEHIND
brought="$(AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$behind")"
template_keys="$(sed -n 's/^- \*\*\([^*]*\):\*\*.*/\1/p' "$scratch/kit/.claude/afk/templates/CLAUDE.md")"
behind_keys="$(sed -n '/^## Session Settings$/,/^## Project rules$/ s/^- \*\*\([^*]*\):\*\*.*/\1/p' "$behind/CLAUDE.md")"
[ "$behind_keys" = "$template_keys" ] \
  || fail "the update did not give CLAUDE.md every Session Settings key in the template's order: $(paste -sd , <<< "$behind_keys")"
grep -qx -- '- \*\*Owner:\*\* someone' "$behind/CLAUDE.md" || fail "the update changed a Session Settings value it should keep"
grep -qx -- '- \*\*Title prefix:\*\* FNA' "$behind/CLAUDE.md" || fail "the update did not derive Title prefix from the repository's name"
grep -qx '  --exclude x`' "$behind/CLAUDE.md" || fail "the update broke a setting that runs over two lines"
grep -qF 'python3 .claude/afk/todo_sweep.py' "$behind/CLAUDE.md" || fail "the update left a setting naming .claude/kit/"
grep -qx -- "- the repository's own rule" "$behind/CLAUDE.md" || fail "the update lost CLAUDE.md's own text"
[ "$(sed -n '/^## Open Tasks$/q;p' "$behind/TASKS.md")" = "$(sed -n '/^## Open Tasks$/q;p' "$scratch/kit/.claude/afk/templates/TASKS.md")" ] \
  || fail "the update did not take the template's text above Open Tasks"
grep -qx 'HOLDING | GRM / X | 261001 000000' "$behind/TASKS.md" || fail "the update did not rename an ACTIVE holder line"
grep -qx 'DROPPED | GRM / X | 261001 000000' "$behind/TASKS.md" || fail "the update did not rename an INACTIVE holder line"
grep -qx '\*\*Dismissed:\*\* not wanted' "$behind/TASKS.md" || fail "the update did not turn a Dropped: line into Dismissed:"
[ "$(grep -c '^\*\*Status:\*\* DISMISSED$' "$behind/TASKS.md")" = 1 ] || fail "the update did not mark the dropped task, and only it, DISMISSED"
grep -qx '## Closed Tasks' "$behind/TASKS.md" || fail "the update did not add the Closed Tasks heading"
grep -qx '| 2026-01-01 | not recorded | `one` | `abc1234` |' "$behind/HANDOFF.md" || fail "the update did not add the Session Log's Developer column"
grep -qx '## Open Questions' "$behind/HANDOFF.md" || fail "the update did not rename Open Questions For"
grep -q 'Credentials In Transit' "$behind/HANDOFF.md" && fail "the update kept an empty Credentials In Transit section"
[ "$(grep '^## ' "$behind/HANDOFF.md")" = "$(grep '^## ' "$scratch/kit/.claude/afk/templates/HANDOFF.md")" ] \
  || fail "HANDOFF.md's sections after the update are not the template's, in its order"
grep -qx -- '- a flag' "$behind/HANDOFF.md" || fail "the update lost HANDOFF.md's own text"
grep -q '^Left for the session' <<< "$brought" || fail "the update printed no checklist"
grep -qE '^  [0-9]+\. Rename the task whose slug is temp' <<< "$brought" || fail "the checklist did not name a task whose slug is temp"
grep -qE '^  [0-9]+\. Check Title prefix' <<< "$brought" || fail "the checklist did not ask to check a derived Title prefix"
for file in CLAUDE.md TASKS.md HANDOFF.md; do cp "$behind/$file" "$scratch/$file.once"; done
again="$(AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$behind")"
for file in CLAUDE.md TASKS.md HANDOFF.md; do
  cmp -s "$behind/$file" "$scratch/$file.once" || fail "a second update changed $file"
done
grep -q '^Brought up to date' <<< "$again" && fail "a second update reported changes"
echo "check: an update brings a repository's own files to the current release in one pass"

# An install asks a Claude Code Project to paste its instructions when they
# are new to the repository or changed, and not otherwise.
asks='When this session is a thread of a Claude Code Project: the Project instructions'
fresh="$scratch/fresh"
git init --quiet "$fresh"
printf '## Session Settings\n\n- **Coordinator:** yes\n' > "$fresh/CLAUDE.md"
grep -qF "$asks" <<< "$(AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$fresh")" \
  || fail "a first install did not ask for the Project instructions"
grep -qF "$asks" <<< "$(AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$fresh")" \
  && fail "an install that kept the Project instructions asked for them"
printf 'older instructions\n' > "$fresh/.claude/afk/templates/project-instructions.txt"
grep -qF "$asks" <<< "$(AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$fresh" --discard-local-edits)" \
  || fail "an install that changed the Project instructions did not ask for them"
echo "check: an install asks for the Project instructions only when they are new or changed"

# The coordinator's rules come and go with their setting. An update that adds
# the key asks about it, on installs both files and reports current, off
# changes nothing until the ledger is dealt with, and then removes only them.
grep -qE '^  [0-9]+\. Ask the owner, as a numbered question, whether this repository is worked through a project' <<< "$brought" \
  || fail "an update that added Coordinator did not ask about it"
grep -q 'whether this repository is worked through a project' <<< "$again" && fail "a second update asked about Coordinator again"
coordinator_files=(.claude/afk/coordinator.md .claude/afk/templates/project-instructions.txt)
in_behind() { (cd "$behind" && bash .claude/afk/afk.sh "$@"); }
cp "$behind/.claude/afk/MANIFEST" "$scratch/manifest.off"
grep -qF "$asks" <<< "$(in_behind coordinator on)" || fail "coordinator on did not give the Project instructions"
for file in "${coordinator_files[@]}"; do
  [ -f "$behind/$file" ] || fail "coordinator on did not install $file"
done
grep -qx -- '- \*\*Coordinator:\*\* yes' "$behind/CLAUDE.md" || fail "coordinator on did not set the key"
status="$(in_behind status)"
[ "$status" = "$version, current" ] || fail "status with the coordinator on reads '$status'"
in_behind coordinator off >/dev/null
[ -f "$behind/.claude/afk/coordinator.md" ] || fail "coordinator off removed the rules before the ledger was dealt with"
in_behind coordinator off --ledger-done >/dev/null
for file in "${coordinator_files[@]}"; do
  [ ! -e "$behind/$file" ] || fail "coordinator off left $file"
done
cmp -s "$behind/.claude/afk/MANIFEST" "$scratch/manifest.off" || fail "coordinator off did not put MANIFEST back as it was"
cmp -s "$behind/CLAUDE.md" "$scratch/CLAUDE.md.once" || fail "coordinator off did not put CLAUDE.md back as it was"
status="$(in_behind status)"
[ "$status" = "$version, current" ] || fail "status with the coordinator off reads '$status'"
echo "check: the coordinator's rules turn on and off with their setting"

# A task merges only when its block records the round the owner answered and
# a request to close made since the task was last taken.
gate="$scratch/gate"
git init --quiet "$gate"
ready() {
  local slug="$1" want="$2" got=pass
  { printf '# Tasks\n\n## Open Tasks\n\n### Other\n\n**Slug:** `other`\n**Grilled:** round 9 answered by GRM / X, 2026-01-01\n**Close asked:** by GRM / X, 991231 000000\n\n### This\n\n%s\n\n**Slug:** `%s`\n' "HOLDING | GRM / X | 260102 000000" "$slug"
    shift 2; printf '%s\n' "$@"; printf '\n## Closed Tasks\n'; } > "$gate/TASKS.md"
  (cd "$gate" && bash "$AFK_ROOT/.claude/afk/afk.sh" ready "$slug" >/dev/null 2>&1) || got=refuse
  [ "$got" = "$want" ] || fail "afk.sh ready gave $got, not $want, for $slug with: $*"
}
round='**Grilled:** round 1 answered by GRM / X, 2026-01-02'
close='**Close asked:** by GRM / X, 260102 010000'
ready one refuse '**Status:** DONE'
ready one refuse '**Status:** DONE' "$round"
ready one refuse '**Status:** DONE' "$close"
ready one refuse '**Status:** DONE' "$round" '**Close asked:** by GRM / X, 260101 000000'
ready one refuse '**Status:** DONE' '**Grilled:** round 1 asked' "$close"
ready one pass '**Status:** DONE' "$round" "$close"
ready one pass '**Status:** DONE' '**Grilled:** skipped by X, 2026-01-02' "$close"
ready one pass '**Status:** BLOCKED' "$close"
ready one refuse '**Status:** BLOCKED'
ready coord-260102000000 pass '**Status:** DONE' "$close"
ready coord-260102000000 refuse '**Status:** DONE'
echo "check: a task merges only with an answered round and a request to close"

# The mirrors: every skill and agent vendor/SOURCES installs everywhere is
# installed and listed, a by-name skill only when Security skills names it,
# and an unknown name, a local edit and a clash each stop the install.
everywhere="$(sed -n '/^vendored:$/,$ s/^  //p' "$repo/.claude/afk/MANIFEST")"
for source in $(grep -vE '^[[:space:]]*(#|$)' vendor/SOURCES | awk '$6 == "everywhere" {print $1}'); do
  [ -f "$repo/.claude/afk/licenses/$source.txt" ] || fail "install left out the license of $source"
done
for unit in $everywhere; do
  [ -e "$repo/$unit" ] || fail "install left out $unit, which MANIFEST lists"
done
grep -qx '\.claude/agents/[^/]*\.md' <<< "$everywhere" || fail "install installed no mirrored agent"
expected_skills="$(grep -vE '^[[:space:]]*(#|$)' vendor/SOURCES | awk '$6 == "everywhere" && $4 != "-" {print $1, $4}' \
  | while read -r source glob; do git ls-files "vendor/$source/${glob%/\*}" | grep -cE "^vendor/$source/${glob%/\*}/[^/]+/SKILL\.md$"; done \
  | awk '{ s += $1 } END { print s + 0 }')"
[ "$(grep -c '^\.claude/skills/' <<< "$everywhere")" = "$expected_skills" ] \
  || fail "install installed $(grep -c '^\.claude/skills/' <<< "$everywhere") mirrored skills, not the $expected_skills vendor/SOURCES installs everywhere"
by_name_source="$(grep -vE '^[[:space:]]*(#|$)' vendor/SOURCES | awk '$6 == "by-name" {print $1, $4}' | awk 'NR == 1')"
if [ -n "$by_name_source" ]; then
  read -r source glob <<< "$by_name_source"
  named="$(git ls-files "vendor/$source/${glob%/\*}" | sed -n "s#^vendor/$source/${glob%/\*}/\([^/]*\)/SKILL\.md\$#\1#p" | awk 'NR == 1')"
  [ ! -e "$repo/.claude/skills/$named" ] || fail "install installed $named, which Security skills does not name"
  printf '# Project\n\n- **Security skills:** `%s`\n' "$named" > "$repo/CLAUDE.md"
  AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" >/dev/null
  [ -f "$repo/.claude/skills/$named/SKILL.md" ] || fail "install left out $named, which Security skills names"
  status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
  [ "$status" = "$version, current" ] || fail "status with a Security skill reads '$status'"
  printf '\nA local edit.\n' >> "$repo/.claude/skills/$named/SKILL.md"
  case "$(cd "$repo" && bash .claude/afk/afk.sh status)" in
    *"edited locally: .claude/skills/$named/SKILL.md"*) ;;
    *) fail "status did not report a local edit to a mirrored skill" ;;
  esac
  if AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" >/dev/null 2>&1; then
    fail "install overwrote a mirrored skill edited in place"
  fi
  printf '# Project\n\n- **Security skills:** none\n' > "$repo/CLAUDE.md"
  AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" --discard-local-edits >/dev/null
  [ ! -e "$repo/.claude/skills/$named" ] || fail "install kept $named after Security skills stopped naming it"
fi
printf '# Project\n\n- **Security skills:** `no-such-skill`\n' > "$repo/CLAUDE.md"
if AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$repo" >/dev/null 2>&1; then
  fail "install ran with a Security skill the kit does not mirror"
fi
rm "$repo/CLAUDE.md"
status="$(cd "$repo" && bash .claude/afk/afk.sh status)"
[ "$status" = "$version, current" ] || fail "status after the mirror checks reads '$status'"
clash="$scratch/clash"
git init --quiet "$clash"
first="$(sed -n 1p <<< "$everywhere")"
mkdir -p "$(dirname "$clash/$first")"
printf 'the repository'"'"'s own\n' > "$clash/$first.own"
mv "$clash/$first.own" "$clash/$first"
if AFK_SOURCE="$scratch/kit" bash "$scratch/kit/.claude/afk/afk.sh" install "$clash" >/dev/null 2>&1; then
  fail "install replaced $first, which the repository wrote"
fi
[ ! -e "$clash/.claude/afk" ] || fail "install changed a repository it refused"
echo "check: the mirrors install, by name where asked, and stop on a clash"

# refresh.sh, against a local upstream: a refresh records the commit, a
# check reads current, then available once upstream changes the mirrored
# path but not for a change elsewhere, a skip holds until the next version,
# and changes lists the commit.
up="$scratch/upstreams/owner/repo"
mkdir -p "$up/plugins/one" "$up/other"
git init --quiet "$up"
printf 'license\n' > "$up/plugins/one/LICENSE"
printf 'first\n' > "$up/plugins/one/SKILL.md"
printf 'elsewhere\n' > "$up/other/file"
upcommit() {
  git -C "$up" add -A
  git -C "$up" -c user.name=check -c user.email=check@example.invalid commit --quiet -m "$1"
}
upcommit "first"
mirror="$scratch/mirror"
mkdir -p "$mirror/vendor"
cp refresh.sh "$mirror/"
printf 'one  owner/repo  plugins/one  -  -  everywhere\n' > "$mirror/vendor/SOURCES"
git init --quiet "$mirror"
refresh() { (cd "$mirror" && AFK_VENDOR_BASE="file://$scratch/upstreams" bash refresh.sh "$@"); }
refresh one >/dev/null
cmp -s "$up/plugins/one/SKILL.md" "$mirror/vendor/one/SKILL.md" || fail "refresh.sh did not mirror the source"
[ -f "$mirror/.claude/afk/licenses/one.txt" ] || fail "refresh.sh did not copy the license"
grep -qx "commit: $(git -C "$up" rev-parse HEAD)" "$mirror/vendor/one.upstream" || fail "refresh.sh did not record the commit"
git -C "$mirror" add -A
git -C "$mirror" -c user.name=check -c user.email=check@example.invalid commit --quiet -m mirror
[ "$(refresh --check)" = "one current" ] || fail "refresh.sh --check reads '$(refresh --check)' after a refresh"
printf 'moved\n' > "$up/other/file"
upcommit "elsewhere"
[ "$(refresh --check)" = "one current" ] || fail "refresh.sh --check offered a change outside the mirrored path"
printf 'second\n' > "$up/plugins/one/SKILL.md"
upcommit "second version"
case "$(refresh --check)" in
  "one "*"available") ;;
  *) fail "refresh.sh --check reads '$(refresh --check)', not available" ;;
esac
changes="$(refresh --changes one)"
grep -q 'second version' <<< "$changes" || fail "refresh.sh --changes did not list the commit"
grep -q 'elsewhere' <<< "$changes" && fail "refresh.sh --changes listed a commit outside the mirrored path"
grep -qx '+second' <<< "$(refresh --diff one SKILL.md)" || fail "refresh.sh --diff did not show the change"
refresh --skip one >/dev/null
case "$(refresh --check)" in
  "one "*"skipped") ;;
  *) fail "refresh.sh --check reads '$(refresh --check)' after a skip" ;;
esac
printf 'third\n' > "$up/plugins/one/SKILL.md"
upcommit "third version"
case "$(refresh --check)" in
  "one "*"available") ;;
  *) fail "refresh.sh --check did not offer the version after a skipped one" ;;
esac
refresh one >/dev/null
grep -q '^skipped:' "$mirror/vendor/one.upstream" && fail "a refresh kept the skip"
echo "check: refresh.sh refreshes, checks, lists changes and skips"

# A repository on a release before 2.0.0, when the kit was Claude-Kit in
# .claude/kit/, updates by running .claude/kit/kit.sh from the source with
# KIT_SOURCE set to the source its manifest names. The forwarder there must
# move it to .claude/afk/ and the kit's new address, losing nothing.
old="$scratch/old"
git init --quiet "$old"
mkdir -p "$old/.claude/kit/templates" "$old/.claude/skills/session-open" "$old/.claude/skills/session-close"
printf 'old house rules\n' > "$old/.claude/kit/HOUSE.md"
printf 'old sweep\n' > "$old/.claude/kit/todo_sweep.py"
printf 'old template\n' > "$old/.claude/kit/templates/TASKS.md"
printf 'old open\n' > "$old/.claude/skills/session-open/SKILL.md"
printf 'old close\n' > "$old/.claude/skills/session-close/SKILL.md"
old_manifest() {
  printf '# Written by kit.sh install. Never edit by hand.\nversion: 1.16.0\n'
  printf 'source: https://github.com/MrFieldTech/Claude-Kit\ncommit: unknown\nfiles:\n'
  for f in .claude/kit/HOUSE.md .claude/kit/templates/TASKS.md .claude/kit/todo_sweep.py \
    .claude/skills/session-close/SKILL.md .claude/skills/session-open/SKILL.md; do
    printf '  %s  %s\n' "$( (sha256sum "$old/$f" 2>/dev/null || shasum -a 256 "$old/$f") | cut -d' ' -f1)" "$f"
  done
}
old_manifest > "$old/.claude/kit/MANIFEST"
printf '@.claude/kit/HOUSE.md\n\n# Project\n\n- **Regenerate:** `python3 .claude/kit/todo_sweep.py`\n' > "$old/CLAUDE.md"
printf '# Tasks\n\nthe project queue\n' > "$old/TASKS.md"
mkdir -p "$old/.claude/references"
printf 'ran .claude/kit/kit.sh\n' > "$old/.claude/references/261015000000-old.md"
git -C "$old" add -A
git -C "$old" -c user.name=check -c user.email=check@example.invalid commit --quiet -m "1.16.0"

printf 'a local edit\n' >> "$old/.claude/kit/HOUSE.md"
if KIT_SOURCE=https://github.com/MrFieldTech/Claude-Kit bash "$scratch/kit/.claude/kit/kit.sh" install "$old" >/dev/null 2>&1; then
  fail "the move from .claude/kit/ overwrote a kit-owned file edited in place"
fi
git -C "$old" checkout --quiet -- .claude/kit/HOUSE.md
moved="$(KIT_SOURCE=https://github.com/MrFieldTech/Claude-Kit bash "$scratch/kit/.claude/kit/kit.sh" install "$old")"
[ ! -e "$old/.claude/kit" ] || fail "the move left .claude/kit/ behind"
for file in $(cd "$scratch/kit" && find "${AFK_OWNED[@]}" -type f | sort); do
  case "$file" in .claude/afk/coordinator.md|.claude/afk/templates/project-instructions.txt) continue ;; esac
  cmp -s "$scratch/kit/$file" "$old/$file" || fail "the move did not install $file"
done
grep -qx 'source: https://github.com/MrFieldTech/Artificial-Field-Kit' "$old/.claude/afk/MANIFEST" \
  || fail "the move did not record the kit's new address in the manifest"
[ "$(sed -n 1p "$old/CLAUDE.md")" = "@.claude/afk/HOUSE.md" ] || fail "the move did not point CLAUDE.md's import at .claude/afk/HOUSE.md"
grep -qF 'python3 .claude/kit/todo_sweep.py' "$old/CLAUDE.md" || fail "the move changed CLAUDE.md beyond its import"
[ "$(cat "$old/TASKS.md")" = "$(printf '# Tasks\n\nthe project queue')" ] || fail "the move changed TASKS.md"
grep -qx '  CLAUDE.md' <<< "$moved" || fail "the move did not list CLAUDE.md as still naming .claude/kit/"
grep -q '^  \.claude/references' <<< "$moved" && fail "the move listed a session reference, which is a record and stays"
printf '# TODO\n\nGenerated by `.claude/kit/todo_sweep.py` from every `TODO:` in the repository.\n' > "$old/TODO.md"
(cd "$old" && python3 .claude/afk/todo_sweep.py >/dev/null 2>&1) \
  || fail "the sweep refused a TODO.md written by its release before 2.0.0"
echo "check: a repository on a release before 2.0.0 moves to .claude/afk/"

# The sweep: a question, a statement, a wrapped question, a marker in
# backticks and one in a code fence, and a file the sweep must not read.
cat > "$repo/notes.md" <<'EOF'
# Notes

TODO: Who owns the backup schedule?

TODO: the port number.

TODO: Which host does the nightly job run on, and
who is told when it fails?

The convention is `TODO: <question>`, which is not itself a TODO.

```
TODO: inside a fence, which is an example.
```
EOF
printf 'x = 1  # TODO: Is this still used?\n' > "$repo/code.py"
printf 'TODO: never read?\n' > "$repo/key.secrets.md"
mkdir -p "$repo/.claude/references"
printf 'TODO: never read either?\n' > "$repo/.claude/references/261015000000-check.md"
git -C "$repo" add notes.md code.py key.secrets.md .claude/references
(cd "$repo" && python3 .claude/afk/todo_sweep.py >/dev/null)
expected='# TODO

Generated by `.claude/afk/todo_sweep.py` from every `TODO:` in the repository. Never edit it by
hand: answer each question where it is asked, then run the sweep again.

**4 open, in 2 files.** 1 is not yet written as a question.

## `code.py`

- Line 1: Is this still used?

## `notes.md`

- Line 3: Who owns the backup schedule?
- Line 5: the port number. **Not yet a question.**
- Line 7: Which host does the nightly job run on, and who is told when it fails?
'
[ "$(cat "$repo/TODO.md")" = "${expected%$'\n'}" ] || {
  diff <(printf '%s' "$expected") "$repo/TODO.md" >&2 || true
  fail "the sweep wrote something other than expected, diff above"
}
(cd "$repo" && python3 .claude/afk/todo_sweep.py --check >/dev/null) \
  || fail "the sweep calls its own fresh output stale"
printf 'TODO: A new question?\n' >> "$repo/code.py"
if (cd "$repo" && python3 .claude/afk/todo_sweep.py --check >/dev/null 2>&1); then
  fail "the sweep missed a stale TODO.md"
fi
printf '# My own list\n' > "$repo/TODO.md"
if (cd "$repo" && python3 .claude/afk/todo_sweep.py >/dev/null 2>&1); then
  fail "the sweep overwrote a TODO.md it did not write"
fi
echo "check: the TODO sweep works"

# 7. The secrets tool, in a scratch repository of its own, with keys made
# outside it as the owner would make them. Values are fixed strings, so a
# grep for one proves it never reached a file in plaintext.
if command -v age >/dev/null 2>&1 && command -v age-keygen >/dev/null 2>&1; then
  srepo="$scratch/srepo"
  keys="$scratch/keys"
  mkdir -p "$keys"
  git init --quiet "$srepo"
  cp -R "$repo/.claude" "$srepo/"
  cp "$scratch/kit/.claude/afk/templates/HANDOFF.md" "$srepo/HANDOFF.md"
  # The template has no Credentials In Transit since 1.6.0. An older
  # HANDOFF.md keeps one, and the tool still reads it there.
  printf '\n## Credentials In Transit\n\nNone.\n' >> "$srepo/HANDOFF.md"
  for k in one two three; do age-keygen -o "$keys/$k" 2>/dev/null; done
  pub() { age-keygen -y "$keys/$1"; }
  secrets() { (cd "$srepo" && python3 .claude/afk/secrets.py "$@"); }

  (cd "$srepo" && python3 .claude/afk/secrets.py check >/dev/null) \
    || fail "secrets check fails on a repository with no secrets"
  if printf 'v' | secrets set secrets/svc.secrets.md "Token" >/dev/null 2>&1; then
    fail "secrets set encrypted with no secrets-recipients.txt"
  fi
  printf '# Owner\n%s\n# Recovery\n%s\n' "$(pub one)" "$(pub two)" > "$srepo/secrets-recipients.txt"

  secrets set secrets/svc.secrets.md "Token" >/dev/null <<< 'check-value-one'
  printf 'check-line-a\ncheck-line-b' | secrets set secrets/svc.secrets.md "Private key" >/dev/null
  secrets set secrets/svc.secrets.md "Token" >/dev/null <<< 'check-value-two'
  secrets set HANDOFF.md "Pending token" >/dev/null <<< 'check-value-transit'
  age -a -r "$(pub one)" -r "$(pub two)" > "$scratch/block" <<< 'check-value-placed'
  secrets place secrets/svc.secrets.md "Placed" < "$scratch/block" >/dev/null
  age -a -r "$(pub one)" > "$scratch/block" <<< 'x'
  if secrets place secrets/svc.secrets.md "Short" < "$scratch/block" >/dev/null 2>&1; then
    fail "secrets place took a block encrypted to fewer keys than secrets-recipients.txt lists"
  fi
  if printf 'v' | secrets set notes.md "Token" >/dev/null 2>&1; then
    fail "secrets set wrote to a file that is not a .secrets.md file"
  fi
  if grep -rq 'check-value\|check-line' "$srepo/secrets" "$srepo/HANDOFF.md"; then
    fail "a value reached a file in plaintext"
  fi
  secrets check >/dev/null || fail "secrets check fails on values set and placed by the tool"

  shown="$(secrets show secrets/svc.secrets.md --identity "$keys/two")"
  for want in '`check-value-two`' 'check-line-a' 'check-line-b' '`check-value-placed`'; do
    grep -qF -- "$want" <<< "$shown" || fail "secrets show did not give back $want"
  done
  grep -q 'check-value-one' <<< "$shown" && fail "secrets set kept a replaced value"
  [ "$(grep -c '^\*\*Token\*\*$' "$srepo/secrets/svc.secrets.md")" = 1 ] \
    || fail "secrets set added a second Token label instead of replacing its value"
  grep -qF '`check-value-transit`' <<< "$(SECRETS_AGE_KEY="$(cat "$keys/one")" secrets show HANDOFF.md)" \
    || fail "secrets show did not read a value in transit with SECRETS_AGE_KEY"

  printf -- '---\nslug: old\nupdated: 2026-01-01\n---\n\n**Password**\n\n`check-plain`\n\n**Codes**\n\n```\ncheck-code-1\ncheck-code-2\n```\n' \
    > "$srepo/old.secrets.md"
  if secrets check >/dev/null 2>&1; then fail "secrets check passed a file holding plaintext"; fi
  secrets lock old.secrets.md >/dev/null
  grep -q 'check-plain\|check-code' "$srepo/old.secrets.md" && fail "secrets lock left plaintext behind"
  secrets check >/dev/null || fail "secrets check fails after lock"
  grep -qF 'check-code-2' <<< "$(secrets show old.secrets.md --identity "$keys/one")" \
    || fail "secrets lock lost a value of more than one line"

  cp "$srepo/HANDOFF.md" "$scratch/handoff"
  sed -i.bak 's/^\*\*Pending token\*\*$/&\n\n`check-leak`/' "$srepo/HANDOFF.md"
  if secrets check >/dev/null 2>&1; then fail "secrets check passed plaintext under Credentials In Transit"; fi
  cp "$scratch/handoff" "$srepo/HANDOFF.md"
  printf -- '---\nslug: other\nupdated: 2026-01-01\n---\n' > "$srepo/wrong.secrets.md"
  if secrets check >/dev/null 2>&1; then fail "secrets check passed a file whose slug is not its name"; fi
  rm "$srepo/wrong.secrets.md" "$srepo/HANDOFF.md.bak"

  printf '%s\n' "$(pub three)" > "$srepo/secrets-recipients.txt"
  secrets rekey --identity "$keys/one" >/dev/null
  grep -qF '`check-value-transit`' <<< "$(secrets show HANDOFF.md --identity "$keys/three")" \
    || fail "secrets rekey did not re-encrypt HANDOFF.md to the new key"
  grep -qF 'check-code-1' <<< "$(secrets show old.secrets.md --identity "$keys/three")" \
    || fail "secrets rekey did not re-encrypt to the new key"
  if secrets show secrets/svc.secrets.md --identity "$keys/one" >/dev/null 2>&1; then
    fail "a removed key still reads a value after rekey"
  fi
  grep -qF "$(pub three)" <<< "$(secrets steps)" || fail "secrets steps does not write the keys in"

  # A session reference's companion is a secrets file like any other, and
  # no build decrypts it.
  companion=".claude/references/261015000000-check.secrets.md"
  secrets set "$companion" "Token" >/dev/null <<< 'check-value-companion'
  grep -qx 'slug: 261015000000-check' "$srepo/$companion" || fail "a companion's slug is not its name"
  secrets check >/dev/null || fail "secrets check fails on a companion"

  # A copy under .claude/imported/ keeps its source's encryption and a name
  # its frontmatter does not give. Check reads it, and rekey and both
  # decrypters leave it alone.
  imported=".claude/imported/session-import/261015000000-check-261017000000.secrets.md"
  mkdir -p "$srepo/.claude/imported/session-import"
  age -a -r "$(pub one)" > "$scratch/block" <<< 'check-value-imported'
  { printf -- '---\nslug: 261015000000-check\nupdated: 2026-10-15\n---\n\n**Token**\n\n```age\n'
    cat "$scratch/block"; printf '```\n'; } > "$srepo/$imported"
  cp "$srepo/$imported" "$scratch/imported"
  secrets check >/dev/null || fail "secrets check fails on a copy under .claude/imported/"
  secrets rekey --identity "$keys/three" >/dev/null || fail "secrets rekey tried to re-encrypt a copy"
  cmp -s "$srepo/$imported" "$scratch/imported" || fail "secrets rekey changed a copy under .claude/imported/"

  # Decrypt for a build: a copy at the same path under a gitignored
  # directory, the check build's placeholders, and every refusal.
  printf '/build-secrets/\n' > "$srepo/.gitignore"
  if secrets decrypt --out "$srepo/build-secrets" >/dev/null 2>&1; then
    fail "secrets decrypt ran with no key"
  fi
  if SECRETS_AGE_KEY="$(cat "$keys/three")" secrets decrypt --out "$srepo/tracked" >/dev/null 2>&1; then
    fail "secrets decrypt wrote into a directory git does not ignore"
  fi
  if SECRETS_AGE_KEY="$(cat "$keys/one")" secrets decrypt --out "$srepo/build-secrets" >"$scratch/out" 2>&1; then
    fail "secrets decrypt passed with a key that reads no value"
  fi
  grep -qF 'old.secrets.md: Password will not decrypt' "$scratch/out" \
    || fail "secrets decrypt did not name the file and label that would not decrypt: $(cat "$scratch/out")"
  [ -e "$srepo/build-secrets" ] && fail "secrets decrypt wrote files before every value decrypted"
  SECRETS_AGE_KEY="$(cat "$keys/three")" secrets decrypt --out "$srepo/build-secrets" >/dev/null \
    || fail "secrets decrypt failed with a key that reads every value"
  copy="$srepo/build-secrets/secrets/svc.secrets.md"
  for want in '`check-value-two`' 'check-line-a' '`check-value-placed`' '**Token**' 'slug: svc'; do
    grep -qF -- "$want" "$copy" || fail "secrets decrypt did not write $want"
  done
  grep -q 'BEGIN AGE' "$copy" && fail "secrets decrypt left an encrypted block in its copy"
  grep -qF 'check-code-1' "$srepo/build-secrets/old.secrets.md" || fail "secrets decrypt missed a file"
  [ -e "$srepo/build-secrets/HANDOFF.md" ] && fail "secrets decrypt wrote HANDOFF.md"
  [ -e "$srepo/build-secrets/.claude" ] && fail "secrets decrypt wrote a session reference's companion"
  [ "$(cd "$srepo" && git status --porcelain --untracked-files=all | grep -c build-secrets)" = 0 ] \
    || fail "the decrypted copy is not ignored by git"
  rm -rf "$srepo/build-secrets"
  mkdir "$scratch/noage"
  ln -s "$(command -v python3)" "$(command -v git)" "$scratch/noage/"
  SECRETS_CHECK_BUILD=1 PATH="$scratch/noage" \
    secrets decrypt --out "$srepo/build-secrets" >/dev/null \
    || fail "a check build needed a key or the age tool"
  grep -q 'check-value' "$copy" && fail "a check build wrote a real value"
  grep -qF '`secrets-check-build-placeholder`' "$copy" || fail "a check build wrote no placeholder"

  keys_out="$(secrets keys)"
  for want in age-key-owner.txt age-key-build.txt age-key-recovery.txt SECRETS_AGE_KEY; do
    grep -qF "$want" <<< "$keys_out" || fail "secrets keys does not mention $want"
  done
  grep -qF age-key-ops.txt <<< "$(secrets keys owner ops)" || fail "secrets keys ignored the holders named"
  grep -q age-key-build <<< "$(secrets keys owner ops)" && fail "secrets keys added a holder not named"

  # The Node decrypter must write what secrets.py writes.
  if command -v node >/dev/null 2>&1; then
    rm -rf "$srepo/build-secrets"
    (cd "$srepo" && SECRETS_CHECK_BUILD=1 node .claude/afk/secrets-decrypt.mjs --out build-secrets >/dev/null) \
      || fail "the Node decrypter failed a check build"
    grep -qF '`secrets-check-build-placeholder`' "$copy" || fail "the Node check build wrote no placeholder"
    [ -e "$srepo/build-secrets/.claude" ] && fail "the Node decrypter wrote a session reference's companion"
    if (cd "$srepo" && node .claude/afk/secrets-decrypt.mjs --out build-secrets >/dev/null 2>&1); then
      fail "the Node decrypter ran with no key"
    fi
    if (cd "$srepo" && SECRETS_CHECK_BUILD=1 node .claude/afk/secrets-decrypt.mjs --out tracked >/dev/null 2>&1); then
      fail "the Node decrypter wrote into a directory git does not ignore"
    fi
    if [ -n "${CHECK_NODE_MODULES:-}" ]; then
      ln -s "$CHECK_NODE_MODULES" "$srepo/node_modules"
      printf 'node_modules\n' >> "$srepo/.gitignore"
      SECRETS_AGE_KEY="$(cat "$keys/three")" secrets decrypt --out "$scratch/py-out" >/dev/null
      rm -rf "$srepo/build-secrets"
      (cd "$srepo" && SECRETS_AGE_KEY="$(cat "$keys/three")" node .claude/afk/secrets-decrypt.mjs --out build-secrets >/dev/null) \
        || fail "the Node decrypter failed with a key that reads every value"
      diff -r "$scratch/py-out" "$srepo/build-secrets" >&2 \
        || fail "the Node decrypter wrote something other than secrets.py decrypt, diff above"
      if (cd "$srepo" && SECRETS_AGE_KEY="$(cat "$keys/one")" node .claude/afk/secrets-decrypt.mjs --out build-secrets >/dev/null 2>&1); then
        fail "the Node decrypter passed with a key that reads no value"
      fi
    fi
  fi
  echo "check: the secrets tool works"
else
  # No other run tests it: a session's own run is this repository's only check.
  fail "age is not installed, so the secrets tool cannot be tested. Install it, such as with: sudo apt-get install -y age"
fi

# 8. The script behind /go-public, on a made-up repository with something
# private planted in every place one can hide. Each must be found, the copy
# must hold none of the history, and a copy that does must be refused.
# Credentials are made here, at random, so this public file holds none.
command -v gitleaks >/dev/null 2>&1 \
  || fail "gitleaks is not installed, so /go-public cannot be tested. Install it, such as with: sudo apt-get install -y gitleaks"
gp="$AFK_ROOT/.claude/skills/go-public/go_public.py"
pub="$scratch/pub"
mkdir -p "$pub/text"
fake() { printf 'ghp_%s' "$(python3 -c 'import secrets, string; print("".join(secrets.choice(string.ascii_letters + string.digits) for _ in range(36)))')"; }
src="$pub/src"
git init --quiet -b main "$src"
g() { git -C "$src" -c user.name="Pat Planted" -c user.email=pat@planted-mail.net "$@"; }
save() { g add -A -f && g commit --quiet -m "$1"; }
mkdir -p "$src/docs" "$src/.github/workflows"
cat > "$src/TASKS.md" <<'PUB'
# Tasks

## Open Tasks

### One

Done in pull request 27, after #3 and issues 4 and 5. Not #999.

## Closed Tasks
PUB
cat > "$src/HANDOFF.md" <<'PUB'
# Session Handoff

## Session Log

See https://github.com/someone/plain-app/pull/12.
PUB
printf '.a { color: #123; }\n/* see PR #7 */\n' > "$src/style.css"
printf 'the #123 entry\n' > "$src/notes.md"
printf '#!/bin/sh\n' > "$src/run.sh" && chmod +x "$src/run.sh"
printf 'on:\n  pull_request_target:\n' > "$src/.github/workflows/ci.yml"
printf 'Call 555-201-4477 or write kim@private-client.org\n8.8.4.4 and 192.0.2.7\n' > "$src/docs/contact.md"
printf '\000\001' > "$src/logo.bin"
save "first"
fake > "$src/gone.txt" && save "a deleted credential"
rm "$src/gone.txt" && save "remove it"
printf 'key = "%s" # gitleaks:allow\n' "$(fake)" > "$src/hushed.py" && save "a hushed one"
rm "$src/hushed.py" && save "remove that"
printf 'copied\n' > "$src/Zephyr-Ledger.md" && save "a private name in a file name"
rm "$src/Zephyr-Ledger.md" && g commit --quiet -a -m "for client zephyr ledger, $(fake)"
mkdir -p "$src/.claude/imported/other" && printf 'a copy\n' > "$src/.claude/imported/other/a.md"
printf 'x\n' > "$src/prod.secrets.md" && save "what never goes"
unclean="$(g rev-parse HEAD)"
rm -r "$src/.claude/imported" "$src/prod.secrets.md" && save "take it out"
# A merge that adds what neither side had, which git log -p leaves out.
g checkout --quiet -b side && printf 's\n' > "$src/side.md" && save "side"
g checkout --quiet main && printf 'm\n' > "$src/main.md" && save "main"
g merge --quiet --no-commit --no-ff side >/dev/null 2>&1
fake > "$src/evil.txt" && save "merge" && rm "$src/evil.txt" && save "after"
# A closed pull request that never merged, reachable by its ref alone.
g checkout --quiet -b closed && fake > "$src/pr.txt" && save "closed" \
  && g update-ref refs/pull/9/head HEAD && g checkout --quiet main && g branch --quiet -D closed
g tag -a v1 -m "tagged $(fake)"
printf 'Zephyr_Ledger asked. %s\nsee someone/hidden-thing\n' "$(fake)" > "$pub/text/pull-9.md"
printf 'projects: Zephyr Ledger\nPat Planted\n' > "$pub/names"
git clone --quiet --mirror "file://$src" "$pub/src.git"
scan() { python3 "$gp" scan "$pub/src.git" --names "$pub/names" --text "$pub/text" --owner someone --name plain-app "$@"; }
found="$(scan --details credentials)" || fail "the go-public scan did not run"
for spot in gone.txt hushed.py evil.txt pr.txt prod.secrets.md "commit message" "tag message" "text pull-9.md"; do
  grep -qF "$spot" <<< "$found" || fail "the go-public scan missed the credential in: $spot"
done
grep -q 'ghp_' <<< "$found" && fail "the go-public scan printed a credential"
while IFS='|' read -r category want; do
  grep -qF "$want" <<< "$(scan --details "$category")" || fail "the go-public scan missed $want under $category"
done <<'PUB'
people|555-201-4477
people|kim@private-client.org
people|pat planted
projects|in a file name: zephyr-ledger
projects|name the owner gave: zephyr ledger
projects|name the owner gave: zephyr_ledger
projects|someone/hidden-thing
places|8.8.4.4
author|pat@planted-mail.net
afk|.claude/imported/other/a.md
workflows|pull_request_target
unread|logo.bin
PUB
grep -qF 192.0.2.7 <<< "$(scan --details places)" && fail "the go-public scan reported an address kept for examples"
grep -q '^Credentials \[credentials\]: none$' <<< "$(python3 "$gp" scan "$pub/src.git" --names "$pub/names" --since "$(g rev-parse HEAD)" 2>&1)" \
  && fail "the go-public scan with --since left out a pull request the commit does not reach"
mkdir -p "$pub/bin"
for tool in git python3; do ln -s "$(command -v "$tool")" "$pub/bin/$tool"; done
status=0
PATH="$pub/bin" python3 "$gp" scan "$pub/src.git" --names "$pub/names" >/dev/null 2>&1 || status=$?
[ "$status" = 2 ] || fail "the go-public scan ran on without gitleaks"
cp "$pub/names" "$src/names"
python3 "$gp" scan "$pub/src.git" --names "$src/names" >/dev/null 2>&1 && fail "the go-public scan took a names file kept in a repository"
rm "$src/names"

reviewed="$(g rev-parse HEAD)"
publish() {
  python3 "$gp" copy "$pub/src.git" --commit "$1" --into "$2" --branch main \
    --author "someone <1+someone@users.noreply.example>" --last-number 50 --owner someone --name plain-app
}
publish "$unclean" "$pub/unclean" >/dev/null 2>&1 && fail "go-public copied a commit holding files that must not go"
publish "$reviewed" "$pub/new" >/dev/null || fail "go-public did not copy the reviewed commit"
new="$pub/new"
grep -qF 'pull request 27p, after #3p and issues 4p and 5p. Not #999.' "$new/TASKS.md" || fail "go-public did not renumber TASKS.md"
grep -qF 'plain-app/pull/12p.' "$new/HANDOFF.md" || fail "go-public did not renumber a pull request address"
grep -qF 'color: #123;' "$new/style.css" && grep -qF 'PR #7p' "$new/style.css" || fail "go-public renumbered a color, or missed a comment"
for file in TASKS.md HANDOFF.md; do
  grep -q 'pull requests and issues of the$' "$new/$file" || fail "go-public left its note out of $file"
done
[ -x "$new/run.sh" ] || fail "go-public lost a file's execute bit"
[ "$(git -C "$new" log --all --format='%an %ae %cn %ce')" = "someone 1+someone@users.noreply.example someone 1+someone@users.noreply.example" ] \
  || fail "go-public's copy is not one commit by the author given"
git clone --quiet --mirror "file://$new" "$pub/new.git"
python3 "$gp" prove "$pub/src.git" "$pub/new.git" --commit "$reviewed" >/dev/null || fail "go-public refused a clean copy"
git -C "$src" push --quiet "$pub/new.git" main:refs/heads/old 2>/dev/null
python3 "$gp" prove "$pub/src.git" "$pub/new.git" --commit "$reviewed" >/dev/null 2>&1 && fail "go-public passed a copy holding old commits"
echo "check: go-public finds everything planted, and its copy carries no history"

# 9. This repository keeps its own TODO.md by the sweep it ships. This file is
# excluded because the fixtures above are TODOs by design, and vendor/ because
# its mirrors are upstream's.
python3 .claude/afk/todo_sweep.py --exclude check.sh --exclude 'vendor/*' --check
