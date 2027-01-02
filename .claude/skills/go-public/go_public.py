#!/usr/bin/env python3
"""The repeatable parts of /go-public: search, copy and prove.

SKILL.md beside this file says when each is run and what the session judges.

  go_public.py scan <mirror> --names <file> [--text <dir>]
               [--owner <account> --name <repository>] [--since <commit>]
               [--details <category>]
      Search everything a repository holds: every version of every file on
      every ref, every commit and tag message, and every file under the text
      folder, where the session saves pull requests, issues and releases.
      Prints categories with counts. --details prints one category's
      findings. --since leaves out what was already reachable from a commit.
      Needs gitleaks, and stops with exit status 2 without it.
  go_public.py copy <mirror> --commit <commit> --into <new directory>
               --branch <branch> --author "<name> <email>"
               --last-number <n> --owner <account> --name <repository>
      Write one commit's files as the only commit of a new repository. Pull
      request and issue numbers up to <n> gain a p, and TASKS.md and
      HANDOFF.md a line that says so. Refuses files that must not go.
  go_public.py prove <mirror> <copy> --commit <commit>
      Fail unless the copy holds one first commit, none of the original's
      commits, and no content from the original but that commit's files.

<mirror> and <copy> are made with git clone --mirror, which fetches every
ref, pull requests included. The names file holds one term a line, as
"<category>: <term>", or the term alone for a person or project. It is kept
outside every repository. A credential's value is never printed.

Needs python3 and git. scan needs gitleaks.
"""

import argparse
import collections
import hashlib
import ipaddress
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

CATEGORIES = {
    "credentials": "Credentials",
    "people": "People",
    "projects": "Clients and other projects",
    "places": "Places",
    "author": "Who made it",
    "business": "Business details",
    "license": "Other people's work",
    "workflows": "Workflows a stranger could reach",
    "afk": "Files that never go public",
    "unread": "Files no search can read",
}
NOTE = (
    "Numbers ending in `p`, such as `27p`, are pull requests and issues of the\n"
    "private original, and so are commits from before this repository's first\n"
    "one. None of them can be opened from here.\n"
)
IMPORTED = ".claude/imported/"
AGE = b"-----BEGIN AGE ENCRYPTED FILE-----"
SECRET_NAME = re.compile(
    r"(^|/)(\.env(\.(?!example$|sample$|template$)[^/]*)?|id_(rsa|dsa|ecdsa|ed25519)|[^/]*\.(pem|pfx|p12|key|keystore|jks|kdbx|secrets\.md))$",
    re.I,
)
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}")
IDENTITY = re.compile(r"^\s*(?:co-authored-by|signed-off-by|claude-session)\s*:|requested by \*\*|/code/session_|/code/project/", re.I)
RULES = [
    ("credentials", "private key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY(?: BLOCK)?-----|AGE-SECRET-KEY-1")),
    ("credentials", "encrypted value", re.compile(r"-----BEGIN AGE ENCRYPTED FILE-----")),
    ("credentials", "possible password or key", re.compile(r"(?i)\b(?:[a-z0-9]+[_-])*(?:password|passwd|secret|token|api[_-]?key)\b[\"']?\s*[:=]\s*[\"'][^\"'\s$<{]{6,}[\"']")),
    ("credentials", "scanner told to look away", re.compile(r"gitleaks:allow")),
    ("people", "phone number", re.compile(r"(?<![\w.-])(?:\+\d{1,3}[ .-]?)?(?:\(\d{3}\) ?|\d{3}[.-])\d{3}[.-]\d{4}(?![\w-])")),
    ("places", "street address", re.compile(r"\b\d{1,6} (?:[NSEW]\.? )?(?:[A-Z][a-z]+ ){1,3}(?:St|Street|Ave|Avenue|Rd|Road|Blvd|Boulevard|Dr|Drive|Ln|Lane|Ct|Court|Way|Pl|Place|Pkwy|Parkway)\b")),
    ("places", "home folder", re.compile(r"(?:/home/|/Users/|[A-Za-z]:\\+Users\\+)[A-Za-z0-9._-]+")),
    ("business", "marked private", re.compile(r"(?i)\b(?:confidential|proprietary|internal use only|do not (?:share|distribute)|under nda|non-disclosure)\b")),
    ("business", "amount of money", re.compile(r"(?:[$\u20ac\u00a3]\s?\d[\d,]*(?:\.\d\d)?)(?![\w}])")),
    ("license", "rights reserved", re.compile(r"(?i)\ball rights reserved\b")),
    ("license", "copyright line", re.compile(r"(?i)\bcopyright\b.{0,20}\b(?:19|20)\d\d\b.*")),
]
URL_HOST = re.compile(r"\bhttps?://(?:[^/\s@\"'<>]*@)?([A-Za-z0-9.-]+\.[A-Za-z]{2,})", re.I)
IPV4 = re.compile(r"(?<![\w.])(?:\d{1,3}\.){3}\d{1,3}(?![\w.]*\d)")
IPV6 = re.compile(r"(?<![\w:])(?:[0-9a-fA-F]{1,4}:){2,7}(?::?[0-9a-fA-F]{1,4}){1,6}(?![\w:])")
DOCS = [ipaddress.ip_network(n) for n in ("192.0.2.0/24", "198.51.100.0/24", "203.0.113.0/24", "2001:db8::/32", "0.0.0.0/8")]
RISKY = re.compile(r"(?m)^[^#\n]*\b(pull_request_target|workflow_run|issue_comment|self-hosted)\b")


def die(message, status=1):
    print(f"go_public.py: {message}", file=sys.stderr)
    sys.exit(status)


def git(repo, *args, data=None, text=True, env=None):
    run = subprocess.run(["git", "-C", str(repo), *args], input=data, capture_output=True, env=env)
    if run.returncode:
        die(f"git {args[0]} failed in {repo}: {run.stderr.decode(errors='replace').strip()}")
    return run.stdout.decode("utf-8", "replace") if text else run.stdout


def contents(repo, shas):
    """Yield (sha, type, bytes) for objects, through one git process."""
    shas = list(shas)
    if not shas:
        return
    with tempfile.TemporaryFile() as want:
        want.write("".join(s + "\n" for s in shas).encode())
        want.seek(0)
        proc = subprocess.Popen(["git", "-C", str(repo), "cat-file", "--batch"], stdin=want, stdout=subprocess.PIPE)
        for _ in shas:
            head = proc.stdout.readline().decode().split()
            if len(head) != 3:
                die(f"{repo} is missing object {head[0] if head else '?'}, so it cannot be read whole")
            body = proc.stdout.read(int(head[2]))
            proc.stdout.read(1)
            yield head[0], head[1], body
        proc.wait()


def tree(repo, commit):
    """{path: (mode, type, sha)} for a commit."""
    out = {}
    for row in git(repo, "ls-tree", "-r", "-z", "--full-tree", commit).split("\0"):
        if row:
            meta, path = row.split("\t", 1)
            mode, kind, sha = meta.split()
            out[path] = (mode, kind, sha)
    return out


def whole(repo):
    if git(repo, "rev-parse", "--is-shallow-repository").strip() != "false":
        die(f"{repo} is a shallow clone, which hides history. Make it with git clone --mirror")
    if git(repo, "rev-parse", "--is-bare-repository").strip() != "true":
        die(f"{repo} is not a mirror. Make it with git clone --mirror, which fetches every ref")


def manifest_sums(body):
    return {m.group(2): m.group(1) for m in re.finditer(r"(?m)^  ([0-9a-f]{64})  (.+)$", body.decode("utf-8", "replace"))}


def term_pattern(term):
    """A term however it is joined: Field Notes, field-notes, FieldNotes."""
    words = [re.escape(w) for w in re.split(r"[\s_.-]+", term.strip()) if w]
    return re.compile(r"(?<![A-Za-z0-9])" + r"[\s_.-]*".join(words) + r"(?![A-Za-z0-9])", re.I) if words else None


def read_names(path):
    path = pathlib.Path(path).resolve()
    if not path.is_file():
        die(f"no names file at {path}")
    probe = subprocess.run(["git", "-C", str(path.parent), "rev-parse", "--show-toplevel"], capture_output=True)
    if probe.returncode == 0:
        die("the names file is inside a repository. Keep it outside, so it can never be committed")
    terms = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        head, sep, rest = line.partition(":")
        category = head.strip().lower()
        if sep and category in CATEGORIES:
            term = rest.strip()
        else:
            category, term = "people", line
        pattern = term_pattern(term)
        if pattern:
            terms.append((category, pattern))
    return terms


class Findings:
    def __init__(self):
        self.rows = collections.defaultdict(lambda: collections.defaultdict(set))

    def add(self, category, kind, value, where, today):
        self.rows[category][(kind, value)].add((where, today))

    def summary(self):
        for key, title in CATEGORIES.items():
            found = self.rows.get(key, {})
            if not found:
                print(f"{title} [{key}]: none")
                continue
            now = sum(1 for spots in found.values() if any(t for _, t in spots))
            kinds = collections.Counter(kind for kind, _ in found)
            print(f"{title} [{key}]: {len(found)} found, {now} in today's files, {len(found) - now} only in history or text")
            for kind, count in kinds.most_common():
                print(f"  {count} {kind}")

    def details(self, key):
        for (kind, value), spots in sorted(self.rows.get(key, {}).items()):
            places = sorted({where + ("" if today else " (not in today's files)") for where, today in spots})
            print(f"{kind}: {value}")
            for place in places[:5]:
                print(f"  {place}")
            if len(places) > 5:
                print(f"  and {len(places) - 5} more")


def public_ip(text):
    try:
        ip = ipaddress.ip_address(text)
    except ValueError:
        return False
    return not (ip.is_loopback or ip.is_multicast or ip.is_unspecified or any(ip in n for n in DOCS if n.version == ip.version))


def search(text, where, today, found, terms, owner, name):
    for number, line in enumerate(text.splitlines(), 1):
        spot = f"{where}:{number}"
        made = bool(IDENTITY.search(line))
        for category, kind, pattern in RULES:
            for match in pattern.finditer(line):
                value = f"at {spot}" if category == "credentials" else match.group(0).strip()[:120]
                found.add(category, kind, value, spot, today)
        for match in EMAIL.finditer(line):
            value = match.group(0).lower()
            domain = value.rsplit("@", 1)[1]
            if re.search(r"(^|\.)(example|invalid|test|localhost)(\.[a-z]+)?$", domain):
                continue
            found.add("author" if made or "noreply" in value else "people", "email address", value, spot, today)
        if made:
            found.add("author", "line naming who made it", line.strip()[:120], spot, today)
        for match in URL_HOST.finditer(line):
            host = match.group(1).lower().rstrip(".")
            if not re.search(r"(^|\.)example(\.[a-z]+)?$|\.(invalid|test)$", host):
                found.add("places", "web address", host, spot, today)
        for pattern in (IPV4, IPV6):
            for match in pattern.finditer(line):
                if public_ip(match.group(0)):
                    found.add("places", "IP address", match.group(0), spot, today)
        for category, pattern in terms:
            for match in pattern.finditer(line):
                found.add(category, "name the owner gave", match.group(0).lower(), spot, today)
        if owner:
            for match in re.finditer(rf"(?i)(?<![\w.-]){re.escape(owner)}/([A-Za-z0-9_.-]+)", line):
                other = re.sub(r"(?i)\.git$", "", match.group(1)).rstrip(".")
                if other and other.lower() != (name or "").lower():
                    found.add("projects", "another repository of the owner", f"{owner}/{other}", spot, today)


def run_gitleaks(folder, labels, found):
    tool = shutil.which("gitleaks")
    if not tool:
        die("gitleaks is not installed, so credentials cannot be searched for and the review stops here", 2)
    version = subprocess.run([tool, "version"], capture_output=True, text=True).stdout.strip()
    with tempfile.TemporaryDirectory() as out:
        report = pathlib.Path(out) / "report.json"
        run = subprocess.run(
            [tool, "detect", "--no-git", "--redact", "--no-banner", "--source", str(folder),
             "--report-format", "json", "--report-path", str(report), "--exit-code", "9"],
            capture_output=True, text=True, cwd=out)
        if run.returncode not in (0, 9) or not report.is_file():
            die(f"gitleaks failed, so the review stops here: {run.stderr.strip()}", 2)
        rows = json.loads(report.read_text() or "[]") or []
    if run.returncode == 9 and not rows:
        die("gitleaks reported a finding and listed none, so the review stops here", 2)
    for row in rows:
        file = pathlib.Path(row["File"]).name
        where, today = labels.get(file, (file, False))
        spot = f"{where}:{row.get('StartLine', '?')}"
        found.add("credentials", f"gitleaks {row['RuleID']}", f"at {spot}", spot, today)
    return version


def cmd_scan(args):
    repo = args.mirror
    whole(repo)
    terms = read_names(args.names)
    found = Findings()
    limit = ["--not", args.since] if args.since else []
    paths = collections.defaultdict(set)
    for row in git(repo, "rev-list", "--objects", "--all", *limit).splitlines():
        sha, _, path = row.partition(" ")
        paths[sha].add(path)
    # rev-list names each object once, by the first path it meets. Every path
    # it ever had matters, because a name can be the finding.
    for line in git(repo, "-c", "core.quotePath=false", "log", "--all", "-m", "--root", "--raw", "--no-abbrev",
                    "--no-renames", "--format=", *limit).splitlines():
        if line.startswith(":"):
            meta, path = line.split("\t", 1)
            _, mode, _, sha, _ = meta[1:].split()
            if set(sha) != {"0"}:
                paths[sha].add(path)
                if mode == "160000":
                    found.add("unread", "submodule", path, path, False)
    head = tree(repo, "HEAD")
    now = collections.defaultdict(set)
    for path, (_, _, sha) in head.items():
        now[sha].add(path)

    commits = [c for c in git(repo, "rev-list", "--all", *limit).split()]
    people = git(repo, "log", "--all", "--format=%an <%ae>%n%cn <%ce>", *limit).splitlines() if commits else []
    for person, count in collections.Counter(people).items():
        found.add("author", "name and email on commits", person, f"{count} times on commits", False)
        for category, pattern in terms:
            for match in pattern.finditer(person):
                found.add(category, "name the owner gave, on commits", match.group(0).lower(), f"{count} times on commits", False)

    # Files an install wrote are the kit's own, already public, when their
    # content is exactly what a MANIFEST in this repository recorded.
    kit = set()
    blobs = [s for s in paths if any(paths[s])]
    for sha, kind, body in contents(repo, [s for s in blobs if any(p.endswith("/MANIFEST") and p.startswith(".claude/") for p in paths[s])]):
        if kind == "blob":
            kit.update((p, h) for p, h in manifest_sums(body).items())

    skipped = read = 0
    with tempfile.TemporaryDirectory() as folder:
        folder = pathlib.Path(folder)
        labels = {}

        def stage(label, body, today):
            # A credential in an oddly named file is still one, so gitleaks is
            # shown every text as plain .txt, which none of its rules skip.
            file = f"{len(labels)}.txt"
            labels[file] = (label, today)
            (folder / file).write_bytes(body)

        for sha, kind, body in contents(repo, paths):
            if kind == "commit" or kind == "tag":
                text = body.partition(b"\n\n")[2].decode("utf-8", "replace")
                label = f"{kind} message {sha[:10]}"
                search(text, label, False, found, terms, args.owner, args.name)
                stage(label, text.encode(), False)
                continue
            if kind != "blob":
                continue
            names = sorted(p for p in paths[sha] if p) or [f"file {sha[:10]}"]
            today = bool(now.get(sha))
            shown = sorted(now[sha])[0] if today else names[0]
            digest = hashlib.sha256(body).hexdigest()
            if all((p, digest) in kit for p in names):
                skipped += 1
                continue
            read += 1
            for path in names:
                live = path in now.get(sha, ())
                if SECRET_NAME.search(path):
                    found.add("credentials", "file that usually holds one", path, path, live)
                if path.startswith(IMPORTED):
                    found.add("afk", "copy from another repository or an upload", path, path, live)
                for category, pattern in terms:
                    for match in pattern.finditer(path):
                        found.add(category, "name the owner gave, in a file name", match.group(0).lower(), path, live)
                if path.startswith(".github/workflows/"):
                    for match in RISKY.finditer(body.decode("utf-8", "replace")):
                        if live:
                            found.add("workflows", match.group(1), path, path, live)
            if body.startswith(b"version ") and b"//git-lfs" in body[:40]:
                found.add("unread", "large file stored elsewhere", shown, shown, today)
            if b"\0" in body[:8000] and not body.startswith((b"\xff\xfe", b"\xfe\xff")):
                found.add("unread", "binary file", shown, shown, today)
                stage(shown, body, today)
                continue
            text = body.decode("utf-16" if body.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8", "replace")
            search(text, shown, today, found, terms, args.owner, args.name)
            stage(shown, text.encode(), today)
        for ref in git(repo, "for-each-ref", "--format=%(refname)").splitlines():
            for category, pattern in terms:
                if pattern.search(ref):
                    found.add(category, "name the owner gave, in a branch or tag", ref, ref, False)
        texts = 0
        if args.text:
            base = pathlib.Path(args.text)
            if not base.is_dir():
                die(f"no text folder at {base}")
            for file in sorted(p for p in base.rglob("*") if p.is_file()):
                texts += 1
                label = f"text {file.relative_to(base)}"
                text = file.read_text(encoding="utf-8", errors="replace")
                search(text, label, False, found, terms, args.owner, args.name)
                stage(label, text.encode(), False)
        version = run_gitleaks(folder, labels, found)

    if args.details:
        found.details(args.details)
        return
    print(f"Commit: {git(repo, 'rev-parse', 'HEAD').strip()}")
    print(f"Read: {len(commits)} commits, {read} versions of files, {texts} saved texts, {len(terms)} names")
    print(f"Skipped: {skipped} files of Artificial Field Kit, unchanged and already public")
    print(f"Gitleaks: {version}")
    print(f"License file: {'yes' if any(re.match(r'(?i)(licen[sc]e|copying)(\.|$)', p) for p in head) else 'no'}")
    print(f"README: {'yes' if any(re.match(r'(?i)readme(\.|$)', p) for p in head) else 'no'}")
    print(f"Security policy: {'yes' if any(re.search(r'(?i)(^|/)security\.md$', p) and p.count('/') < 2 for p in head) else 'no'}")
    print()
    found.summary()


def renumber(text, prose, last, owner, name):
    """Mark the original's pull request and issue numbers with a p."""
    def mark(match):
        return match.group(0) + "p" if 0 < int(match.group(0)) <= last else match.group(0)

    number = r"\d+(?![\w])"
    own = re.escape(f"{owner}/{name}")
    text = re.sub(rf"(?i)({own}/(?:pull|issues)/)(\d+)(?![\w])",
                  lambda m: m.group(1) + re.sub(number, mark, m.group(2)), text)
    lead = r"(?i)(?<![\w/-])(?:pull[ \t\n]+requests?|PRs?|issues?)[ \t\n]+"
    some = r"#?\d+(?![\w.]*\d)(?!\w)"
    text = re.sub(rf"{lead}{some}(?:(?:,[ \t\n]*(?:and[ \t\n]+|or[ \t\n]+)?|[ \t\n]+(?:and|or|to)[ \t\n]+){some})*",
                  lambda m: re.sub(rf"(?<!\w){number}", mark, m.group(0)), text)
    if prose:
        text = re.sub(rf"(?<![\w&/#(])(#)({number})|(?<=\()(#)({number})(?=\))",
                      lambda m: "#" + re.sub(number, mark, m.group(2) or m.group(4)), text)
    return text


def noted(path, text):
    heading = {"TASKS.md": "## Open Tasks\n", "HANDOFF.md": "## Session Log\n"}.get(path)
    if not heading:
        return text
    if f"\n{heading}" not in text:
        die(f"{path} has no {heading.strip()} heading to put the note about old numbers under")
    return text.replace(f"\n{heading}", f"\n{heading}\n{NOTE}", 1)


def cmd_copy(args):
    repo, into = args.mirror, pathlib.Path(args.into)
    whole(repo)
    if into.exists():
        die(f"{into} already exists")
    match = re.fullmatch(r"(.+) <([^<>\s]+@[^<>\s]+)>", args.author)
    if not match:
        die('--author reads "<name> <email>"')
    files = tree(repo, args.commit)
    bad = sorted(p for p in files if p.startswith(IMPORTED) or p.endswith(".secrets.md"))
    sums = {}
    kit = files.get(".claude/afk/MANIFEST")
    if kit:
        sums = manifest_sums(next(contents(repo, [kit[2]]))[2])
    bodies = {s: b for s, _, b in contents(repo, {s for _, k, s in files.values() if k == "blob"})}
    bad += sorted(p for p, (_, k, s) in files.items() if k == "blob" and p not in sums and re.search(rb"(?m)^" + re.escape(AGE), bodies[s]))
    if bad:
        die("these must be gone from the reviewed commit before it is copied:\n  " + "\n  ".join(dict.fromkeys(bad)))

    subprocess.run(["git", "init", "--quiet", str(into)], check=True)
    rows, changed = [], []
    for path, (mode, kind, sha) in files.items():
        if kind == "blob":
            body = bodies[sha]
            if mode != "120000" and path not in sums and path != ".claude/afk/MANIFEST" and b"\0" not in body:
                try:
                    text = body.decode("utf-8")
                except UnicodeDecodeError:
                    text = None
                if text is not None:
                    prose = path.lower().endswith((".md", ".txt", ".rst"))
                    new = noted(path, renumber(text, prose, args.last_number, args.owner, args.name)).encode()
                    if new != body:
                        changed.append(path)
                        body = new
            sha = git(into, "hash-object", "-w", "--stdin", data=body).strip()
        rows.append(f"{mode} {sha}\t{path}\0")
    git(into, "update-index", "-z", "--index-info", data="".join(rows).encode())
    made = git(into, "write-tree").strip()
    if not changed and made != git(repo, "rev-parse", f"{args.commit}^{{tree}}").strip():
        die("the copy's files differ from the reviewed commit, so it is not to be used")
    env = dict(os.environ)
    for role in ("AUTHOR", "COMMITTER"):
        env[f"GIT_{role}_NAME"], env[f"GIT_{role}_EMAIL"] = match.groups()
    commit = git(into, "commit-tree", made, "-m", "First public version", env=env).strip()
    git(into, "symbolic-ref", "HEAD", f"refs/heads/{args.branch}")
    git(into, "update-ref", f"refs/heads/{args.branch}", commit)
    git(into, "reset", "--hard", "--quiet")
    print(f"Copied {len(files)} files of {args.commit} into {into} as commit {commit} on {args.branch}")
    print(f"Numbers or the note changed in {len(changed)} files:")
    for path in changed:
        print(f"  {path}")
    links = [p for p, (_, k, _) in files.items() if k == "commit"]
    if links:
        print("Submodules, which point at other repositories: " + ", ".join(links))


def cmd_prove(args):
    whole(args.mirror)
    whole(args.copy)

    def everything(repo):
        out = collections.defaultdict(set)
        for row in git(repo, "cat-file", "--batch-all-objects", "--batch-check=%(objectname) %(objecttype)").splitlines():
            sha, kind = row.split()
            out[kind].add(sha)
        return out

    old, new = everything(args.mirror), everything(args.copy)
    wrong = []
    roots = git(args.copy, "rev-list", "--all", "--max-parents=0").split()
    if len(roots) != 1:
        wrong.append(f"the copy has {len(roots)} first commits, not one")
    shared = (old["commit"] & new["commit"]) | (old["tag"] & new["tag"])
    if shared:
        wrong.append(f"the copy holds {len(shared)} of the original's commits or tags, such as {sorted(shared)[0]}")
    reviewed = {sha for _, _, sha in tree(args.mirror, args.commit).values()}
    extra = (old["blob"] & new["blob"]) - reviewed
    if extra:
        wrong.append(f"the copy holds {len(extra)} of the original's file versions that the reviewed commit does not, such as {sorted(extra)[0]}")
    if wrong:
        die("the copy is not clean:\n  " + "\n  ".join(wrong))
    print(f"Clean: {len(new['commit'])} commits, one of them first, and nothing of the original's but the files of {args.commit}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    scan = sub.add_parser("scan")
    scan.add_argument("mirror")
    scan.add_argument("--names", required=True)
    scan.add_argument("--text")
    scan.add_argument("--owner")
    scan.add_argument("--name")
    scan.add_argument("--since")
    scan.add_argument("--details", choices=list(CATEGORIES))
    scan.set_defaults(run=cmd_scan)
    copy = sub.add_parser("copy")
    copy.add_argument("mirror")
    for flag in ("--commit", "--into", "--branch", "--author", "--owner", "--name"):
        copy.add_argument(flag, required=True)
    copy.add_argument("--last-number", type=int, required=True)
    copy.set_defaults(run=cmd_copy)
    prove = sub.add_parser("prove")
    prove.add_argument("mirror")
    prove.add_argument("copy")
    prove.add_argument("--commit", required=True)
    prove.set_defaults(run=cmd_prove)
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
