#!/usr/bin/env bash
# Artificial Field Kit, AFK: install, update, and report the kit in a
# repository.
#
#   bash <kit checkout>/.claude/afk/afk.sh install <repository>
#       Copy the kit-owned files from a checkout of the kit into a repository
#       and write .claude/afk/MANIFEST. Commits nothing.
#   bash .claude/afk/afk.sh status
#       Print the one line session-open reports as Kit:. Changes nothing.
#   bash .claude/afk/afk.sh update
#       Fetch the kit from the source MANIFEST records, install it over the
#       copy here, bring the repository's own files to the current release,
#       and print what is left for the session. Commits nothing.
#   bash .claude/afk/afk.sh coordinator on|off
#       Install or remove the rules for a project's coordinator and threads,
#       and set Coordinator in CLAUDE.md to match. Commits nothing.
#   bash .claude/afk/afk.sh ready <task slug>
#       Pass only when the task's block in TASKS.md records the owner's
#       answered round and their request to close. Changes nothing.
#
# Kit-owned files are everything under .claude/afk/ and the three skill
# directories, and the outside skills and agents the kit mirrors under
# vendor/ that a repository installs: every one vendor/SOURCES marks
# everywhere, and the ones its CLAUDE.md names under Security skills. Each
# mirrored skill goes to .claude/skills/<name>/ and each agent to
# .claude/agents/, and MANIFEST lists them under vendored. A mirrored skill
# or agent whose place already holds one of the repository's own stops the
# install, which changes nothing. An install replaces the kit-owned files
# whole and writes, adds or rewrites the kit's pointer block at the top of
# AGENTS.md. In a repository that already had the kit, any release, it
# then brings the repository's own files to the current release: CLAUDE.md
# gains its import and every Session Settings key it lacks, and TASKS.md
# and HANDOFF.md take the current template's text above their first
# section and the current format of their lines, with nothing else in them
# touched. From a release before 2.0.0, when the kit was Claude-Kit and
# lived in .claude/kit/, it also removes .claude/kit/, points the
# CLAUDE.md import at .claude/afk/HOUSE.md, and lists every other file that
# still names the old paths. Last it prints what it changed and one
# checklist of what only a session can do, read from the repository as it
# is now, so no release's steps are read from CHANGELOG.md.
# An install or update refuses to overwrite a kit-owned file edited in place
# unless given --discard-local-edits, because the edit may be the only copy
# of a fix that belongs in the kit.
#
# Needs bash, git, and sha256sum or shasum. Nothing else.

set -euo pipefail

AFK_DIRS=(".claude/afk" ".claude/skills/session-open" ".claude/skills/session-close" ".claude/skills/go-public")
MANIFEST=".claude/afk/MANIFEST"
# Installed only where the Coordinator setting is yes.
COORDINATOR_FILES=(".claude/afk/coordinator.md" ".claude/afk/templates/project-instructions.txt")
# Where a release before 2.0.0 installed itself.
OLD_DIRS=(".claude/kit" ".claude/skills/session-open" ".claude/skills/session-close")
OLD_MANIFEST=".claude/kit/MANIFEST"
TMP_DIR=""
trap '[ -z "$TMP_DIR" ] || rm -rf "$TMP_DIR"' EXIT

die() {
  printf 'afk.sh: %s\n' "$*" >&2
  exit 1
}

usage() {
  sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

sha() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# Every kit-owned file under a root, as paths relative to it, sorted, without
# the manifest and without anything Python caches. Given "old", the files of
# a release before 2.0.0.
kit_files() {
  local root="$1" dir dirs=("${AFK_DIRS[@]}") manifest="$MANIFEST"
  if [ "${2:-}" = old ]; then
    dirs=("${OLD_DIRS[@]}")
    manifest="$OLD_MANIFEST"
  fi
  for dir in "${dirs[@]}"; do
    [ -d "$root/$dir" ] || continue
    (cd "$root" && find "$dir" -type f \
      ! -path "$manifest" ! -name '*.pyc' ! -path '*/__pycache__/*')
  done | LC_ALL=C sort
}

# Whether a repository's Session Settings say it is worked through a
# project's coordinator.
coordinator_on() {
  [ -f "$1/CLAUDE.md" ] && [ "$(setting "$1/CLAUDE.md" Coordinator)" = yes ]
}

# The kit-owned files a kit checkout installs into a repository: all of
# them, less the coordinator's where Coordinator is not yes.
wanted_files() {
  if coordinator_on "$2"; then
    kit_files "$1"
  else
    kit_files "$1" | grep -vxF "$(printf '%s\n' "${COORDINATOR_FILES[@]}")"
  fi
}

# "<sha256>  <path>" for every kit-owned file under a root, or, given a
# repository as well, for the ones a kit checkout installs into it.
kit_sums() {
  local root="$1" file
  if [ -n "${2:-}" ]; then wanted_files "$root" "$2"; else kit_files "$root"; fi | while IFS= read -r file; do
    printf '%s  %s\n' "$(sha "$root/$file")" "$file"
  done
}

manifest_field() {
  sed -n "s/^$1: //p" "$2" | head -n 1
}

# "<sha256>  <path>" for every file the manifest lists.
manifest_sums() {
  sed -n 's/^  \([0-9a-f]\{64\}  .*\)$/\1/p' "$1"
}

# Kit-owned files whose content no longer matches the manifest, one per line,
# including files the manifest lists that are gone and files it does not list.
# Given "old", against the manifest of a release before 2.0.0.
local_edits() {
  local root="$1" which="${2:-}" manifest="$MANIFEST" want path listed
  [ "$which" = old ] && manifest="$OLD_MANIFEST"
  manifest_sums "$root/$manifest" | while read -r want path; do
    if [ ! -f "$root/$path" ]; then
      printf '%s (deleted)\n' "$path"
    elif [ "$(sha "$root/$path")" != "$want" ]; then
      printf '%s\n' "$path"
    fi
  done
  # Read whole before the search: grep -q stops at its match, and a pipe still
  # writing a long manifest to it then fails, which reads as no match.
  listed="$(manifest_sums "$root/$manifest" | cut -c67-)"
  { kit_files "$root" "$which"; [ "$which" = old ] || installed_files "$root"; } | while IFS= read -r path; do
    grep -qxF "$path" <<< "$listed" \
      || printf '%s (added)\n' "$path"
  done
}

repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || die "not inside a git repository"
}

# Clone the source into a directory, quietly and without prompting. The "--"
# keeps a source that begins with a dash from being read as an option. The
# clone is blobless and sparse: it holds the kit-owned files and
# vendor/SOURCES, and the mirrors under vendor/ stay unfetched until
# sparse_add asks for the ones a repository installs.
fetch_source() {
  local source="$1" into="$2"
  case "$source" in
    /*) source="file://$source" ;;
  esac
  GIT_TERMINAL_PROMPT=0 git clone --quiet --depth 1 --filter=blob:none --sparse \
    -- "$source" "$into" >/dev/null 2>&1 || return 1
  git -C "$into" sparse-checkout set --no-cone /VERSION /.claude/afk/ /.claude/kit/ \
    /.claude/skills/session-open/ /.claude/skills/session-close/ /.claude/skills/go-public/ \
    /vendor/SOURCES >/dev/null 2>&1
}

# An update is fetched by the release the repository has, whose sparse clone
# leaves out a directory the kit has gained since. Check out every one this
# release installs.
sparse_own() {
  local src="$1"
  [ "$(git -C "$src" config --bool core.sparseCheckout 2>/dev/null)" = true ] || return 0
  GIT_TERMINAL_PROMPT=0 git -C "$src" sparse-checkout add "${AFK_DIRS[@]/#//}" >/dev/null 2>&1 \
    || die "could not fetch the whole kit"
}

# Check out, in a sparse clone of the kit, the mirrors a plan installs.
sparse_add() {
  local src="$1" plan="$2" from patterns=()
  [ "$(git -C "$src" config --bool core.sparseCheckout 2>/dev/null)" = true ] || return 0
  [ -n "$plan" ] || return 0
  while read -r _ from _; do
    patterns+=("/$from")
  done <<< "$plan"
  GIT_TERMINAL_PROMPT=0 git -C "$src" sparse-checkout add "${patterns[@]}" >/dev/null 2>&1 \
    || die "could not fetch the mirrors this repository installs"
}

# The skill names a repository's CLAUDE.md lists under Security skills, in
# backticks, one per line. Nothing for none, or for no CLAUDE.md.
security_skills() {
  local claude="$1/CLAUDE.md" value
  [ -f "$claude" ] || return 0
  value="$(awk '
    /^- \*\*Security skills:\*\*/ { on = 1; sub(/^- \*\*Security skills:\*\*/, ""); print; next }
    on && (/^- / || /^$/ || /^#/) { exit }
    on { print }
  ' "$claude")"
  grep -oE '`[^`]+`' <<< "$value" | tr -d '`' || true
}

# Every file under vendor/ in a kit checkout, relative to it. A sparse clone
# lists the files it has not fetched as well.
vendor_files() {
  local src="$1"
  if [ -d "$src/.git" ] || [ -f "$src/.git" ]; then
    git -C "$src" ls-files -- vendor
  elif [ -d "$src/vendor" ]; then
    (cd "$src" && find vendor -type f)
  fi
}

# What a kit checkout installs into a repository from its mirrors, one line
# each: "skill <directory under vendor/> .claude/skills/<name>" or
# "agent <file under vendor/> .claude/agents/<file>". vendor/SOURCES gives
# each source's skills and agents as "<folder>/*", or "-" for none.
vendor_plan() {
  local src="$1" target="$2" wanted files name repo path skills agents install
  [ -f "$src/vendor/SOURCES" ] || return 0
  wanted="$(security_skills "$target")"
  files="$(vendor_files "$src")"
  local found="" skill dir file
  while read -r name repo path skills agents install; do
    if [ "$skills" != "-" ]; then
      dir="vendor/$name/${skills%/\*}"
      while IFS= read -r skill; do
        [ -n "$skill" ] || continue
        if [ "$install" = everywhere ] || grep -qxF "$skill" <<< "$wanted"; then
          printf 'skill %s .claude/skills/%s\n' "$dir/$skill" "$skill"
          found+="$skill"$'\n'
        fi
      done < <(grep -E "^$dir/[^/]+/SKILL\.md\$" <<< "$files" | sed "s#^$dir/##; s#/SKILL\.md\$##")
    fi
    if [ "$agents" != "-" ]; then
      dir="vendor/$name/${agents%/\*}"
      while IFS= read -r file; do
        [ -n "$file" ] || continue
        printf 'agent %s .claude/agents/%s\n' "$dir/$file" "$file"
      done < <(grep -E "^$dir/[^/]+\.md\$" <<< "$files" | sed "s#^$dir/##")
    fi
  done < <(grep -vE '^[[:space:]]*(#|$)' "$src/vendor/SOURCES")
  while IFS= read -r skill; do
    [ -n "$skill" ] || continue
    grep -qxF "$skill" <<< "$found" \
      || die "CLAUDE.md names $skill under Security skills, and the kit mirrors no skill by that name"
  done <<< "$wanted"
}

# The mirrored skill directories and agent files MANIFEST lists as installed.
manifest_vendored() {
  [ -f "$1" ] || return 0
  sed -n '/^vendored:$/,$ s/^  \(\.claude\/.*\)$/\1/p' "$1"
}

# Every file under the mirrors a manifest lists as installed, relative to root.
installed_files() {
  local root="$1" unit
  manifest_vendored "$root/$MANIFEST" | while IFS= read -r unit; do
    [ -e "$root/$unit" ] || continue
    (cd "$root" && find "$unit" -type f)
  done | LC_ALL=C sort
}

# "<sha256>  <path>" for the files a plan installs, at the paths they take
# in the repository.
plan_sums() {
  local src="$1" plan="$2" from to file files
  [ -n "$plan" ] || return 0
  files="$(vendor_files "$src")"
  while read -r _ from to; do
    grep -E "^$from(/|\$)" <<< "$files" | while IFS= read -r file; do
      printf '%s  %s\n' "$(sha "$src/$file")" "$to${file#"$from"}"
    done
  done <<< "$plan"
}

# Sort "<sha256>  <path>" lines by path.
by_path() {
  LC_ALL=C sort -k2
}

# The kit's pointer for AI coding tools other than Claude Code, at the top
# of the repository's AGENTS.md. AGENTS.md is the repository's own: the kit
# writes only the block between its markers, and leaves the rest as it is.
# A symbolic link is left alone, because writing it would write the file it
# points at, often CLAUDE.md.
POINTER_START='<!-- afk:pointer:start'
POINTER_END='<!-- afk:pointer:end -->'
agents_pointer() {
  local target="$1" block="$2" agents="$1/AGENTS.md" starts ends
  [ -f "$block" ] || return 0
  if [ -L "$agents" ]; then
    printf 'AGENTS.md is a link, so the kit wrote no pointer into it. Replace it with a file for tools other than Claude Code to find the kit\n'
    left "Replace the AGENTS.md link with a file holding the repository's own text, if any, and run the update again, so tools other than Claude Code find the kit"
    return 0
  fi
  if [ ! -e "$agents" ]; then
    cp "$block" "$agents"
    printf 'Wrote AGENTS.md, the pointer for AI coding tools other than Claude Code\n'
    return 0
  fi
  starts="$(grep -c "^$POINTER_START" "$agents" || true)"
  ends="$(grep -cxF "$POINTER_END" "$agents" || true)"
  if [ "$starts" = 0 ] && [ "$ends" = 0 ]; then
    { cat "$block"; printf '\n'; cat "$agents"; } > "$agents.afk"
    mv "$agents.afk" "$agents"
    printf 'Added the kit'"'"'s pointer to the top of AGENTS.md, above the text already there\n'
    left "Remove any text below the kit's pointer in AGENTS.md that only repeats HOUSE.md"
  elif [ "$starts" = 1 ] && [ "$ends" = 1 ]; then
    awk -v block="$block" -v start="$POINTER_START" -v end="$POINTER_END" '
      index($0, start) == 1 { while ((getline line < block) > 0) print line; skip = 1; next }
      skip && $0 == end { skip = 0; next }
      !skip { print }
    ' "$agents" > "$agents.afk"
    if cmp -s "$agents" "$agents.afk"; then
      rm -f "$agents.afk"
    else
      mv "$agents.afk" "$agents"
      printf 'Rewrote the kit'"'"'s pointer in AGENTS.md\n'
    fi
  else
    printf 'AGENTS.md has a broken kit pointer, %s start and %s end markers, so the kit left it as it is. Remove the block and run the update again\n' "$starts" "$ends"
    left "Remove the broken kit pointer block from AGENTS.md and run the update again"
  fi
}

# What an update brings up to date beyond the kit-owned files, and what it
# leaves for the session. Each is one line, printed after the install. The
# update reads the repository as it is now, so a repository several
# releases behind reaches the current release in one pass, whatever it
# started from, and no step is read from CHANGELOG.md.
UPDATED=()
LEFT=()
updated() { UPDATED+=("$*"); }
left() { LEFT+=("$*"); }

# Replace a file with its rewrite when the two differ. Returns 1 when they
# do not, so the caller reports only what changed.
replace_if_changed() {
  local file="$1"
  if cmp -s "$file" "$file.afk"; then
    rm -f "$file.afk"
    return 1
  fi
  mv "$file.afk" "$file"
}

# The Session Settings section of a CLAUDE.md, from its heading to the next.
settings_section() {
  awk '/^## /{ on = ($0 ~ /^## Session Settings[[:space:]]*$/) } on' "$1"
}

# The value of a Session Settings key, its first line only.
setting() {
  settings_section "$1" | sed -n "s/^- \*\*$2:\*\* *//p" | head -n 1 | tr -d '`'
}

# The repository's owner and name, from its remote. The owner is the path
# segment before the name, as First Run in session-open reads it.
remote_part() {
  local url
  url="$(git -C "$1" remote get-url origin 2>/dev/null || true)"
  url="${url%/}"
  url="${url%.git}"
  case "$2" in
    name) [ -n "$url" ] && printf '%s\n' "${url##*[/:]}" || basename "$1" ;;
    owner)
      url="${url%[/:]*}"
      [ -n "$url" ] && [ "${url##*[/:]}" != "$url" ] && printf '%s\n' "${url##*[/:]}" ;;
  esac
}

# A value for a Session Settings key the repository lacks, derived as First
# Run derives it, or the template's default. Prints "<value>\t<how>", with
# how empty for a default, and nothing when the template's value is a
# placeholder the update cannot fill.
derive_setting() {
  local target="$1" key="$2" default="$3" value
  case "$key" in
    Owner)
      value="$(remote_part "$target" owner)"
      printf '%s\t%s\n' "${value:-the owner}" "from the repository's remote"
      ;;
    "Default branch")
      value="$(git -C "$target" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || true)"
      if [ -n "$value" ]; then
        printf '`%s`\t%s\n' "${value#origin/}" "from the remote's default branch"
      else
        printf '%s\t\n' "$default"
      fi
      ;;
    "Title prefix")
      value="$(remote_part "$target" name | tr -cs 'A-Za-z0-9' ' ' \
        | awk '{ for (i = 1; i <= NF; i++) printf "%s", toupper(substr($i, 1, 1)) }')"
      printf '%s\t%s\n' "${value:-none}" "the first letter of each word of the repository's name"
      ;;
    *)
      case "$default" in
        *"<"*) ;;
        *) printf '%s\t\n' "$default" ;;
      esac
      ;;
  esac
}

# Add one line to the Session Settings section: after the whole bullet of
# the key named, or before the first bullet when none is named.
insert_setting() {
  local claude="$1"
  AFTER="$2" LINE="$3" awk '
    BEGIN { after = ENVIRON["AFTER"]; line = ENVIRON["LINE"]; mark = "- **" after ":**" }
    /^## / { on = ($0 ~ /^## Session Settings[[:space:]]*$/) }
    pending && !/^[ \t]+[^ \t]/ { print line; pending = 0; done = 1 }
    on && !done && after == "" && /^- \*\*/ { print line; done = 1 }
    on && !done && after != "" && index($0, mark) == 1 { pending = 1 }
    { print }
    END { if (pending) print line }
  ' "$claude" > "$claude.afk"
  mv "$claude.afk" "$claude"
}

# CLAUDE.md: the import, every Session Settings key in the template, in
# its order, and the kit's old paths in the settings' values. Nothing else
# in the file is touched.
bring_claude() {
  local target="$1" claude="$1/CLAUDE.md" template="$1/.claude/afk/templates/CLAUDE.md"
  if ! grep -qx '@\.claude/afk/HOUSE\.md' "$claude"; then
    { printf '@.claude/afk/HOUSE.md\n\n'; cat "$claude"; } > "$claude.afk"
    mv "$claude.afk" "$claude"
    updated "CLAUDE.md: added the import of the house rules, @.claude/afk/HOUSE.md, as its first line"
  fi

  local present key default value how previous="" derived
  present="$(settings_section "$claude" | sed -n 's/^- \*\*\([^*]*\):\*\*.*/\1/p')"
  while IFS= read -r key; do
    if grep -qxF "$key" <<< "$present"; then
      previous="$key"
      continue
    fi
    default="$(sed -n "s/^- \*\*$key:\*\* *//p" "$template" | head -n 1)"
    derived="$(derive_setting "$target" "$key" "$default")"
    if [ -z "$derived" ]; then
      left "Add the Session Settings key $key to CLAUDE.md, as HOUSE.md defines it under Session Settings keys"
      continue
    fi
    value="${derived%%$'\t'*}"
    how="${derived#*$'\t'}"
    insert_setting "$claude" "$previous" "- **$key:** $value"
    previous="$key"
    if [ -n "$how" ]; then
      updated "CLAUDE.md: added the Session Settings key $key: $value, $how"
    else
      updated "CLAUDE.md: added the Session Settings key $key: $value, the default"
    fi
    if [ "$key" = Coordinator ]; then
      left "Ask the owner, as a numbered question, whether this repository is worked through a project whose coordinator opens the sessions as threads, such as a Claude Code Project: a. yes, b. no, recommending yes when this session is such a thread and no otherwise. On yes, run bash .claude/afk/afk.sh coordinator on, do what it prints, and commit it. On no, nothing is left: the coordinator's rules are not installed"
    fi
    if [ "$key" = "Title prefix" ]; then
      left "Check Title prefix in CLAUDE.md, set to $value from the repository's name. When the repository's titles already use another acronym, or should have none, change it"
    fi
  done < <(sed -n 's/^- \*\*\([^*]*\):\*\*.*/\1/p' "$template")

  # Before 2.0.0 the kit lived in .claude/kit/. A setting's value is a live
  # instruction, so its old paths change; the rest of the file is listed
  # by the move for the session to read.
  awk '
    /^## / { on = ($0 ~ /^## Session Settings[[:space:]]*$/) }
    on { gsub(/\.claude\/kit\//, ".claude/afk/"); gsub(/kit\.sh/, "afk.sh"); gsub(/KIT_SOURCE/, "AFK_SOURCE") }
    { print }
  ' "$claude" > "$claude.afk"
  replace_if_changed "$claude" \
    && updated "CLAUDE.md: changed the kit's paths before 2.0.0, .claude/kit/ and kit.sh, to .claude/afk/ and afk.sh in the Session Settings" \
    || true
}

# Replace the text above a heading with the template's text above it. That
# text is the kit's description of the file, never the repository's record.
refresh_top() {
  local file="$1" template="$2" heading="$3" name
  name="$(basename "$file")"
  if ! grep -qxF "$heading" "$file"; then
    left "$name has no $heading heading, so the update did not bring its format up to date. Rebuild it from .claude/afk/templates/$name, keeping every entry"
    return 1
  fi
  { sed -n "/^$heading\$/q;p" "$template"; sed -n "/^$heading\$/,\$p" "$file"; } > "$file.afk"
  replace_if_changed "$file" \
    && updated "$name: rewrote the text above $heading from the current template" \
    || true
}

# TASKS.md: the text above Open Tasks, holder lines before 1.10.0, which
# read ACTIVE and INACTIVE, and a task dropped before 1.10.0, which is now
# DISMISSED.
bring_tasks() {
  local target="$1" tasks="$1/TASKS.md" count
  refresh_top "$tasks" "$target/.claude/afk/templates/TASKS.md" "## Open Tasks" || return 0
  count="$(grep -cE '^(ACTIVE|INACTIVE) \| [^|]+ \| ' "$tasks" || true)"
  if [ "$count" != 0 ]; then
    sed -E 's/^ACTIVE (\| [^|]+ \| )/HOLDING \1/; s/^INACTIVE (\| [^|]+ \| )/DROPPED \1/' "$tasks" > "$tasks.afk"
    mv "$tasks.afk" "$tasks"
    updated "TASKS.md: renamed $count holder lines, ACTIVE to HOLDING and INACTIVE to DROPPED"
  fi
  awk '
    function flush() {
      if (n && dropped) { for (i = 1; i <= n; i++) {
        if (block[i] ~ /^\*\*Status:\*\* DONE[[:space:]]*$/) block[i] = "**Status:** DISMISSED"
        sub(/^\*\*Dropped:\*\*/, "**Dismissed:**", block[i]) } }
      for (i = 1; i <= n; i++) print block[i]
      n = 0; dropped = 0
    }
    /^##/ { flush() }
    /^\*\*Dropped:\*\*/ { dropped = 1 }
    { block[++n] = $0 }
    END { flush() }
  ' "$tasks" > "$tasks.afk"
  replace_if_changed "$tasks" \
    && updated "TASKS.md: marked each task with a Dropped: line DISMISSED, its line now Dismissed:" \
    || true
  if ! grep -qx '## Closed Tasks' "$tasks"; then
    printf '\n## Closed Tasks\n' >> "$tasks"
    updated "TASKS.md: added the Closed Tasks heading"
  fi
  local slug
  for slug in temp import backfill coord; do
    grep -qx "\*\*Slug:\*\* \`$slug\`" "$tasks" \
      && left "Rename the task whose slug is $slug in TASKS.md, and its branch if it has one: /session-open $slug no longer resumes a task"
  done
  return 0
}

# HANDOFF.md: the text above the Session Log, the Open Questions heading
# before 1.6.0, the Session Log's Developer column, every section the
# template has, and Credentials In Transit, which references replaced.
bring_handoff() {
  local target="$1" handoff="$1/HANDOFF.md" template="$1/.claude/afk/templates/HANDOFF.md"
  refresh_top "$handoff" "$template" "## Session Log" || return 0
  if grep -q '^## Open Questions For ' "$handoff"; then
    sed 's/^## Open Questions For .*/## Open Questions/' "$handoff" > "$handoff.afk"
    mv "$handoff.afk" "$handoff"
    updated "HANDOFF.md: renamed its Open Questions For heading to Open Questions"
  fi
  awk '
    /^## / { on = ($0 == "## Session Log"); row = 0 }
    on && /^\|/ {
      row++
      if (row == 1) add = ($0 !~ /\| *Developer *\|/)
      if (add && match($0, /^\|[^|]*\|/)) {
        cell = (row == 1) ? " Developer |" : (row == 2) ? "---|" : " not recorded |"
        $0 = substr($0, 1, RLENGTH) cell substr($0, RLENGTH + 1)
      }
    }
    { print }
  ' "$handoff" > "$handoff.afk"
  replace_if_changed "$handoff" \
    && updated "HANDOFF.md: added the Session Log's Developer column, not recorded in each earlier row" \
    || true

  local heading next found body
  while IFS= read -r heading; do
    grep -qxF "$heading" "$handoff" && continue
    # The template's section, placed before the next of its sections the
    # file has, or at the end.
    body="$(awk -v h="$heading" '/^## /{ on = ($0 == h) } on' "$template")"
    found=""
    while IFS= read -r next; do
      if [ -n "$found" ] && grep -qxF "$next" "$handoff"; then
        found="$next"
        break
      fi
      [ "$next" = "$heading" ] && found=pending
    done < <(grep '^## ' "$template")
    if [ "$found" = pending ] || [ -z "$found" ]; then
      { cat "$handoff"; printf '\n%s\n' "$body"; } > "$handoff.afk"
    else
      NEXT="$found" BODY="$body" awk '$0 == ENVIRON["NEXT"] && !done { print ENVIRON["BODY"]; print ""; done = 1 } { print }' \
        "$handoff" > "$handoff.afk"
    fi
    mv "$handoff.afk" "$handoff"
    updated "HANDOFF.md: added the ${heading#\#\# } section"
  done < <(grep '^## ' "$template")

  if grep -qx '## Credentials In Transit' "$handoff"; then
    body="$(awk '/^## /{ on = ($0 == "## Credentials In Transit"); next } on && NF' "$handoff")"
    if [ "$body" = "None." ]; then
      awk '
        /^## / { skip = ($0 == "## Credentials In Transit") }
        skip { next }
        { print }
      ' "$handoff" > "$handoff.afk"
      mv "$handoff.afk" "$handoff"
      updated "HANDOFF.md: removed the empty Credentials In Transit section, which session references replaced"
    else
      left "HANDOFF.md holds values under Credentials In Transit. Move each into a session reference's companion with secrets.py place, or into its home, then remove the section, unless the authority file requires it"
    fi
  fi
}

# The state a repository holds that no file shows the update: what only a
# session can check, from the repository as it is now.
bring_rest() {
  local target="$1" claude="$1/CLAUDE.md" credentials
  credentials="$(setting "$claude" Credentials)"
  if [ "$credentials" = "kit standard" ] && [ ! -f "$target/secrets-recipients.txt" ]; then
    left "Credentials is kit standard and there is no secrets-recipients.txt: run Setting it up in .claude/afk/credentials.md, or set Credentials to none when the repository holds no credentials and will hold none"
  fi
  left "Through the session's GitHub access, confirm Automatically delete head branches is on, and, when the repository is public, secret scanning with push protection. Each one off is an Action needed: line in the reply"
}

# Bring a repository that already had the kit up to the current release,
# then print what changed and what is left. A repository whose CLAUDE.md
# has no Session Settings has not run First Run, which writes all of it.
bring_up_to_date() {
  local target="$1" format
  if [ ! -f "$target/CLAUDE.md" ] || [ -z "$(settings_section "$target/CLAUDE.md")" ]; then
    left "CLAUDE.md has no Session Settings section: run /session-open, whose First Run writes it with TASKS.md and HANDOFF.md"
  else
    bring_claude "$target"
    format="$(setting "$target/CLAUDE.md" "State file format")"
    if [ "$format" = "kit templates" ]; then
      [ -f "$target/TASKS.md" ] && bring_tasks "$target"
      [ -f "$target/HANDOFF.md" ] && bring_handoff "$target"
    else
      left "State file format is not kit templates, so the update left TASKS.md and HANDOFF.md as they are. Check them against the rule the authority file names"
    fi
    bring_rest "$target"
  fi
}

# The Project instructions are new to the repository or changed in this
# release. A Claude Code Project keeps them in its settings, which no file
# reaches, and its coordinator cannot read the repository, so the session
# gives them whole in its reply for the coordinator to compare and apply.
project_instructions() {
  left "When this session is a thread of a Claude Code Project: the Project instructions are new to this repository or changed in this release. In the session's own reply, under a line reading Project instructions:, give the text of .claude/afk/templates/project-instructions.txt whole, in a fenced block of its own, with the developer prefix the session took from the current instructions in place of <PREFIX>, or <PREFIX> left when they name none, with a line saying the instructions name no developer prefix. The coordinator compares it with the instructions and replaces them when they differ, or gives it to the owner to paste. Outside a Claude Code Project, skip this item"
}

print_report() {
  local line n=0
  if [ "${#UPDATED[@]}" -gt 0 ]; then
    printf 'Brought up to date:\n'
    for line in "${UPDATED[@]}"; do printf '  %s\n' "$line"; done
  fi
  if [ "${#LEFT[@]}" -gt 0 ]; then
    printf 'Left for the session, the whole of what this update requires:\n'
    for line in "${LEFT[@]}"; do n=$((n + 1)); printf '  %s. %s\n' "$n" "$line"; done
  fi
}

cmd_install() {
  local target="" discard=0 arg
  for arg in "$@"; do
    case "$arg" in
      --discard-local-edits) discard=1 ;;
      -*) die "unknown option: $arg" ;;
      *) [ -z "$target" ] || die "one repository at a time"; target="$arg" ;;
    esac
  done
  [ -n "$target" ] || die "usage: afk.sh install <repository>"

  local src
  src="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  [ -f "$src/VERSION" ] || die "$src is not a checkout of the kit: it has no VERSION file"
  [ -d "$target" ] || die "no such directory: $target"
  target="$(cd "$target" && pwd)"
  git -C "$target" rev-parse --git-dir >/dev/null 2>&1 || die "$target is not a git repository"
  [ "$src" != "$target" ] || die "this is the kit's own repository, which runs on its source files"
  sparse_own "$src"

  # go-public came in 2.18.0. One that no manifest lists is the repository's
  # own skill, and may be the only copy of it.
  local public=".claude/skills/go-public"
  if [ -e "$target/$public" ] \
    && { [ ! -f "$target/$MANIFEST" ] || ! grep -qF "  $public/" "$target/$MANIFEST"; }; then
    die "$public holds a skill of the repository's own, where the kit installs one. Rename or remove it first; nothing was changed"
  fi

  # A release before 2.0.0 is moved when the target has its manifest and
  # none of its own.
  local old=""
  if [ ! -f "$target/$MANIFEST" ] && [ -f "$target/$OLD_MANIFEST" ]; then
    old=old
  fi

  # A repository that had the kit is brought up to date after the install.
  local had=""
  if [ -f "$target/$MANIFEST" ] || [ -n "$old" ]; then
    had=yes
  fi

  if { [ -f "$target/$MANIFEST" ] || [ -n "$old" ]; } && [ "$discard" -eq 0 ]; then
    local edits
    edits="$(local_edits "$target" "$old")"
    if [ -n "$edits" ]; then
      printf 'afk.sh: these kit-owned files were edited in place:\n%s\n' "$edits" >&2
      die "move the change into the kit first, or run again with --discard-local-edits"
    fi
  fi

  local version commit source
  version="$(tr -d '[:space:]' < "$src/VERSION")"
  commit="$(git -C "$src" rev-parse HEAD 2>/dev/null || echo unknown)"
  source="${AFK_SOURCE:-$(git -C "$src" config --get remote.origin.url 2>/dev/null || echo unknown)}"

  # The mirrors this repository takes. One already in place that no kit
  # install wrote is the repository's own, and may be the only copy of it.
  local plan previous clashes="" kind from to
  plan="$(vendor_plan "$src" "$target")"
  previous="$(manifest_vendored "$target/$MANIFEST")"
  if [ -n "$plan" ]; then
    while read -r kind from to; do
      if [ -e "$target/$to" ] && ! grep -qxF "$to" <<< "$previous"; then
        clashes+="  $to"$'\n'
      fi
    done <<< "$plan"
  fi
  if [ -n "$clashes" ]; then
    printf 'afk.sh: these hold a skill or agent of the repository'"'"'s own, where a mirrored one installs:\n%s' "$clashes" >&2
    die "rename or remove them first; nothing was changed"
  fi
  sparse_add "$src" "$plan"

  local path
  if [ ! -f "$target/$MANIFEST" ] && [ -z "$old" ]; then
    kit_files "$target" | while IFS= read -r path; do
      printf 'afk.sh: replacing %s, which no kit install wrote\n' "$path" >&2
    done
  fi

  # The Project instructions the repository had, to tell after the install
  # whether this release changed them.
  local instructions="templates/project-instructions.txt" before=""
  [ -f "$target/.claude/afk/$instructions" ] && before="$(cat "$target/.claude/afk/$instructions")"

  local dir
  for dir in "${AFK_DIRS[@]}"; do
    rm -rf "${target:?}/$dir"
  done
  if [ -n "$previous" ]; then
    while IFS= read -r path; do
      rm -rf "${target:?}/$path"
    done <<< "$previous"
  fi
  [ -z "$old" ] || rm -rf "${target:?}/.claude/kit"
  wanted_files "$src" "$target" | while IFS= read -r path; do
    mkdir -p "$target/$(dirname "$path")"
    cp "$src/$path" "$target/$path"
  done
  if [ -n "$plan" ]; then
    while read -r kind from to; do
      mkdir -p "$target/$(dirname "$to")"
      cp -R "$src/$from" "$target/$to"
    done <<< "$plan"
  fi
  chmod +x "$target/.claude/afk/afk.sh"

  {
    printf '# Written by afk.sh install. Never edit by hand.\n'
    printf 'version: %s\n' "$version"
    printf 'source: %s\n' "$source"
    printf 'commit: %s\n' "$commit"
    printf 'files:\n'
    { kit_sums "$target"; plan_sums "$src" "$plan"; } | by_path | sed 's/^/  /'
    if [ -n "$plan" ]; then
      printf 'vendored:\n'
      while read -r kind from to; do
        printf '  %s\n' "$to"
      done <<< "$plan"
    fi
  } > "$target/$MANIFEST"

  printf 'Installed Artificial Field Kit %s, commit %s, into %s\n' "$version" "${commit:0:7}" "$target"
  agents_pointer "$target" "$target/.claude/afk/templates/AGENTS.md"
  [ -z "$old" ] || move_old "$target"
  [ -z "$had" ] || bring_up_to_date "$target"
  if coordinator_on "$target" && [ "$(cat "$target/.claude/afk/$instructions")" != "$before" ]; then
    project_instructions
  fi
  print_report
}

# The rest of the move from a release before 2.0.0. The import in CLAUDE.md
# is rewritten here, because without it the house rules stop loading. Every
# other mention of the old paths is listed for the session to change, by
# the checklist item below, because only it can tell a live instruction
# from a record of what happened.
move_old() {
  local target="$1" files
  printf 'Moved the kit from .claude/kit/ to .claude/afk/\n'
  if [ -f "$target/CLAUDE.md" ] && grep -qx '@\.claude/kit/HOUSE\.md' "$target/CLAUDE.md"; then
    sed 's#^@\.claude/kit/HOUSE\.md$#@.claude/afk/HOUSE.md#' "$target/CLAUDE.md" > "$target/CLAUDE.md.afk"
    mv "$target/CLAUDE.md.afk" "$target/CLAUDE.md"
    printf 'Pointed the import in CLAUDE.md at .claude/afk/HOUSE.md\n'
  else
    printf 'CLAUDE.md has no line @.claude/kit/HOUSE.md to point at .claude/afk/HOUSE.md\n'
  fi
  files="$(git -C "$target" grep --untracked -lI -e '\.claude/kit' -e 'kit\.sh' -e 'KIT_SOURCE' -e 'KIT_PRIVATE_TERMS' -e 'Claude-Kit' \
    -- . ':!.claude/references' ':!.claude/imported' ':!.claude/afk' ':!.claude/skills/session-open' ':!.claude/skills/session-close' 2>/dev/null || true)"
  if [ -n "$files" ]; then
    printf 'These files still name the kit as it was before 2.0.0:\n'
    printf '%s\n' "$files" | sed 's/^/  /'
    left "In each file listed above as naming the kit before 2.0.0, change every live instruction: .claude/kit/ to .claude/afk/, kit.sh to afk.sh, KIT_SOURCE to AFK_SOURCE, KIT_PRIVATE_TERMS to AFK_PRIVATE_TERMS and Claude-Kit to Artificial Field Kit, including a build or CI step that runs secrets.py or secrets-decrypt.mjs. Leave records as they are: closed task blocks, the session log, decisions, .claude/references/, .claude/imported/ and earlier task names"
  fi
}

cmd_status() {
  local root
  root="$(repo_root)"

  if [ ! -f "$root/$MANIFEST" ]; then
    if [ -f "$root/VERSION" ] && [ -f "$root/.claude/afk/afk.sh" ] && [ -f "$root/.claude/afk/HOUSE.md" ]; then
      printf '%s, the kit source itself\n' "$(tr -d '[:space:]' < "$root/VERSION")"
    else
      printf 'not installed\n'
    fi
    return 0
  fi

  local version source edits state
  version="$(manifest_field version "$root/$MANIFEST")"
  source="$(manifest_field source "$root/$MANIFEST")"
  edits="$(local_edits "$root" | paste -sd ',' - | sed 's/,/, /g')"

  TMP_DIR="$(mktemp -d)"
  if ! fetch_source "$source" "$TMP_DIR/kit"; then
    state="source unreachable"
  elif [ ! -f "$TMP_DIR/kit/VERSION" ]; then
    state="the source has no release on its default branch"
  else
    local latest plan
    latest="$(tr -d '[:space:]' < "$TMP_DIR/kit/VERSION")"
    plan="$(vendor_plan "$TMP_DIR/kit" "$root")"
    sparse_add "$TMP_DIR/kit" "$plan"
    if [ "$({ kit_sums "$TMP_DIR/kit" "$root"; plan_sums "$TMP_DIR/kit" "$plan"; } | by_path)" = "$(manifest_sums "$root/$MANIFEST" | by_path)" ]; then
      state="current"
    elif [ "$latest" = "$version" ]; then
      state="differs from the source at the same version"
    elif [ "$(printf '%s\n%s\n' "$version" "$latest" | sort -V | tail -n 1)" = "$latest" ]; then
      state="$latest available"
    else
      state="ahead of the source, which is at $latest"
    fi
  fi

  if [ -n "$edits" ]; then
    printf '%s, %s, edited locally: %s\n' "$version" "$state" "$edits"
  else
    printf '%s, %s\n' "$version" "$state"
  fi
}

cmd_update() {
  local root discard=""
  root="$(repo_root)"
  case "${1:-}" in
    "") ;;
    --discard-local-edits) discard="$1" ;;
    *) die "unknown option: $1" ;;
  esac
  [ -f "$root/$MANIFEST" ] || die "no $MANIFEST here: install the kit first"

  # The update runs the installer it fetches, so it names where that comes
  # from before fetching it, for whoever reads the output to confirm.
  local source
  source="$(manifest_field source "$root/$MANIFEST")"
  printf 'afk.sh: updating from %s, the source .claude/afk/MANIFEST names\n' "$source"
  TMP_DIR="$(mktemp -d)"
  fetch_source "$source" "$TMP_DIR/kit" || die "cannot fetch the kit from $source"
  [ -f "$TMP_DIR/kit/.claude/afk/afk.sh" ] || die "$source holds no kit"
  AFK_SOURCE="$source" bash "$TMP_DIR/kit/.claude/afk/afk.sh" install "$root" $discard
}

# Set the first line of a Session Settings key CLAUDE.md already has.
set_setting() {
  local claude="$1"
  KEY="$2" VALUE="$3" awk '
    BEGIN { mark = "- **" ENVIRON["KEY"] ":**" }
    /^## / { on = ($0 ~ /^## Session Settings[[:space:]]*$/) }
    on && index($0, mark) == 1 { print mark " " ENVIRON["VALUE"]; next }
    { print }
  ' "$claude" > "$claude.afk"
  mv "$claude.afk" "$claude"
}

# Turn the coordinator's rules on or off. On installs again from the source,
# so it runs only at the release the repository already has: taking a newer
# one is the owner's separate decision. Off fetches nothing.
cmd_coordinator() {
  local root path source version latest want="${1:-}" done_flag="${2:-}"
  root="$(repo_root)"
  case "$want $done_flag" in
    "on "|"off "|"off --ledger-done") ;;
    *) die "usage: afk.sh coordinator on, or afk.sh coordinator off [--ledger-done]" ;;
  esac
  [ -f "$root/$MANIFEST" ] || die "no $MANIFEST here: install the kit first. The kit's own repository sets Coordinator in CLAUDE.md by hand"
  [ -f "$root/CLAUDE.md" ] && [ -n "$(setting "$root/CLAUDE.md" Coordinator)" ] \
    || die "CLAUDE.md has no Coordinator key under Session Settings: run /session-open in a new repository, or afk.sh update in one that has the kit"

  if [ "$want" = on ]; then
    source="$(manifest_field source "$root/$MANIFEST")"
    version="$(manifest_field version "$root/$MANIFEST")"
    TMP_DIR="$(mktemp -d)"
    fetch_source "$source" "$TMP_DIR/kit" || die "cannot fetch the kit from $source"
    latest="$(tr -d '[:space:]' < "$TMP_DIR/kit/VERSION")"
    [ "$latest" = "$version" ] \
      || die "the source is at $latest and this repository at $version: take the update first, then run this again. Nothing was changed"
    path="$(local_edits "$root")"
    [ -z "$path" ] || die "these kit-owned files were edited in place, so nothing was changed: $path"
    set_setting "$root/CLAUDE.md" Coordinator yes
    AFK_SOURCE="$source" bash "$TMP_DIR/kit/.claude/afk/afk.sh" install "$root"
    printf 'The coordinator'"'"'s rules are on\n'
    return 0
  fi

  if [ -z "$done_flag" ]; then
    printf 'Nothing was changed. The coordinator may hold decisions no file here has, in its ledger. First have it open a thread with /session-open coord and let that close, or confirm the ledger is empty. Then run: bash .claude/afk/afk.sh coordinator off --ledger-done\n'
    return 0
  fi
  set_setting "$root/CLAUDE.md" Coordinator none
  for path in "${COORDINATOR_FILES[@]}"; do
    rm -f "${root:?}/$path"
    PATH_GONE="$path" awk 'substr($0, 69) != ENVIRON["PATH_GONE"]' "$root/$MANIFEST" > "$root/$MANIFEST.afk"
    mv "$root/$MANIFEST.afk" "$root/$MANIFEST"
  done
  printf 'The coordinator'"'"'s rules are off: removed %s, and set Coordinator to none in CLAUDE.md. Tasks, references and the rest of the kit are as they were\n' "$(printf '%s and ' "${COORDINATOR_FILES[@]}" | sed 's/ and $//')"
  printf 'Action needed, by the owner: in the Project'"'"'s settings, delete the Project instructions that begin "Each repository here uses Artificial Field Kit", unless another repository in that Project still uses its coordinator, and delete the scheduled task AFK Check-In\n'
}

# Whether a task may merge: its block in TASKS.md must record the round the
# owner answered, or skipped, and their request to close, no earlier than
# the last time a session took the task. A BLOCKED or DISMISSED task needs
# only the request, and an import, backfill or coord task takes no round.
cmd_ready() {
  local root slug="${1:-}" block status grilled asked held missing=""
  [ -n "$slug" ] && [ "$#" -eq 1 ] || die "usage: afk.sh ready <task slug>"
  slug="${slug#task/}"
  root="$(repo_root)"
  [ -f "$root/TASKS.md" ] || die "no TASKS.md here"
  block="$(SLUG="**Slug:** \`$slug\`" awk '
    function flush() { if (hit) printf "%s", text; text = ""; hit = 0 }
    /^###? / { flush() }
    $0 == ENVIRON["SLUG"] { hit = 1 }
    { text = text $0 "\n" }
    END { flush() }
  ' "$root/TASKS.md")"
  [ -n "$block" ] || die "TASKS.md has no task with the slug $slug"

  status="$(sed -n 's/^\*\*Status:\*\* *//p' <<< "$block" | sed -n 1p)"
  held="$(sed -nE 's/^HOLDING \| .* \| ([0-9]{6} [0-9]{6})$/\1/p' <<< "$block" | sed -n 1p)"
  grilled="$(sed -nE '/^\*\*Grilled:\*\* (round [0-9]+ answered|skipped) by [^,<>]+, [0-9]{4}-[0-9]{2}-[0-9]{2}$/p' <<< "$block" | sed -n 1p)"
  asked="$(sed -nE '/^\*\*Close asked:\*\* by [^,<>]+, [0-9]{6} [0-9]{6}$/p' <<< "$block" | sed -n 1p)"

  if [ -z "$grilled" ] && [ "$status" != BLOCKED ] && [ "$status" != DISMISSED ] \
    && ! grep -qE '^(import|backfill|coord)-[0-9]{12}$' <<< "$slug"; then
    missing+="  No Grilled: line. The owner has not answered a round of questions on this task, or it was not recorded"$'\n'
  fi
  if [ -z "$asked" ]; then
    missing+="  No Close asked: line. The owner has not asked to close this task, or it was not recorded"$'\n'
  elif [ -n "$held" ] && [[ "${asked##*, }" < "$held" ]]; then
    missing+="  The Close asked: line is from before this task was last taken, $held. The owner has not asked to close it since"$'\n'
  fi
  if [ -n "$missing" ]; then
    printf 'afk.sh: %s is not ready to merge:\n%s' "$slug" "$missing" >&2
    die "ask the owner. Write a line only for what they said"
  fi
  printf '%s is ready to merge\n' "$slug"
  [ -z "$grilled" ] || printf '  %s\n' "$grilled"
  printf '  %s\n' "$asked"
}

case "${1:-}" in
  install) shift; cmd_install "$@" ;;
  status) shift; cmd_status "$@" ;;
  update) shift; cmd_update "$@" ;;
  coordinator) shift; cmd_coordinator "$@" ;;
  ready) shift; cmd_ready "$@" ;;
  -h|--help|help) usage 0 ;;
  *) usage 1 ;;
esac
