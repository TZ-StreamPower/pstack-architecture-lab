#!/usr/bin/env python3
"""Check docs/notes/: every claim line cites upstream as `path:line`, and every cite resolves.

A claim line is a bullet, a paragraph line, or a table body row. Headings, table
headers, and the README intro are exempt. Paths are relative to upstream/pstack/.
Run scripts/sync-upstream.sh first.
"""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
up = root / "upstream" / "pstack"
notes = root / "docs" / "notes"
cite = re.compile(r"`([\w./-]+\.md):(\d+)(?:-(\d+))?`")

if not up.is_dir():
    sys.exit("upstream/pstack missing: run scripts/sync-upstream.sh")

errors = []
lengths = {}
for f in sorted(notes.glob("*.md")):
    rel = f.relative_to(root)
    in_table_header = False
    for n, line in enumerate(f.read_text().splitlines(), 1):
        s = line.strip()
        for path, a, b in cite.findall(line):
            p = up / path
            if not p.is_file():
                errors.append(f"{rel}:{n}: no such upstream file {path}")
                continue
            if path not in lengths:
                lengths[path] = p.read_text().splitlines()
            lines = lengths[path]
            for k in {int(a), int(b or a)}:
                if not 1 <= k <= len(lines) or not lines[k - 1].strip():
                    errors.append(f"{rel}:{n}: {path}:{k} is out of range or blank")
        if not s or s.startswith("#"):
            continue
        if s.startswith("|"):
            nxt_sep = re.fullmatch(r"\|[\s|:-]+\|", s)
            if nxt_sep:
                continue
            if not in_table_header:
                in_table_header = True  # first row of a table is its header
                continue
        else:
            in_table_header = False
        if f.name == "README.md" and not s.startswith("|"):
            continue
        if not cite.search(line):
            errors.append(f"{rel}:{n}: claim without a cite: {s[:60]}")

for e in errors:
    print(e)
if errors:
    sys.exit(1)
print(f"notes OK ({len(list(notes.glob('*.md')))} files)")
