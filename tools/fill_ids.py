#!/usr/bin/env python3
"""Fill uploaded Roblox image ids into the game's constants in one go.

Every constant waiting for an upload has a comment on its line:  -- upload: <png path>
(see docs/art/UPLOAD-ROUND-2.md for the list and order). Give this script lines of

    <file name or path> <asset id>

e.g.  lv1.png 123456789012   or   assets/ui/CRESTS_E.png rbxassetid://123456789012

from a file or stdin:

    python3 tools/fill_ids.py ids.txt
    python3 tools/fill_ids.py --dry-run ids.txt
    pbpaste | python3 tools/fill_ids.py -

String constants get "rbxassetid://<id>", number constants (Celebrations.lua) get the bare id.
A file named on two lines of the code (CRESTS_E / CRESTS_F: StickerBook and StickerServer)
is filled in both. Unknown names are reported and nothing is written.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
MARK = re.compile(r"--\s*upload:\s*(\S+)")


def markers():
    """{path: [(file, line index)]} for every '-- upload:' line in src/*.lua"""
    found = {}
    for name in sorted(os.listdir(SRC)):
        if not name.endswith(".lua"):
            continue
        full = os.path.join(SRC, name)
        with open(full, encoding="utf-8") as f:
            lines = f.read().split("\n")
        for i, line in enumerate(lines):
            m = MARK.search(line)
            if m:
                found.setdefault(m.group(1), []).append((full, i))
    return found


def parse(text):
    pairs = []
    for n, raw in enumerate(text.splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = line.split()
        if len(parts) < 2:
            raise SystemExit(f"line {n}: need '<file> <id>', got: {raw!r}")
        name, ident = parts[0], parts[-1]
        m = re.fullmatch(r"(?:rbxassetid://)?(\d{5,20})", ident)
        if not m:
            raise SystemExit(f"line {n}: {ident!r} is not a Roblox asset id")
        pairs.append((name, m.group(1)))
    return pairs


def resolve(name, found):
    name = name.replace("\\", "/")
    if name in found:
        return name
    hits = [p for p in found if p.endswith("/" + name) or os.path.basename(p) == os.path.basename(name)]
    if len(hits) == 1:
        return hits[0]
    return None


def set_value(line, ident):
    head, sep, tail = line.partition("--")
    # the value is after the last '=' (or the whole head for a list entry like  "", )
    cut = head.rfind("=")
    keep, value = (head[: cut + 1], head[cut + 1:]) if cut >= 0 else ("", head)
    if re.search(r'"[^"]*"', value):
        value = re.sub(r'"[^"]*"', f'"rbxassetid://{ident}"', value, count=1)
    elif re.search(r"\b\d+\b", value):
        value = re.sub(r"\b\d+\b", ident, value, count=1)
    else:
        raise ValueError("no value to fill on: " + line.strip())
    return keep + value + sep + tail


def main(argv):
    dry = "--dry-run" in argv
    args = [a for a in argv if a != "--dry-run"]
    if len(args) != 1:
        raise SystemExit(__doc__)
    text = sys.stdin.read() if args[0] == "-" else open(args[0], encoding="utf-8").read()
    pairs = parse(text)
    found = markers()
    bad = [n for n, _ in pairs if not resolve(n, found)]
    if bad:
        print("Not found in the code (check the name against docs/art/UPLOAD-ROUND-2.md):")
        for n in bad:
            print("  " + n)
        return 1
    files = {}
    for name, ident in pairs:
        path = resolve(name, found)
        for full, i in found[path]:
            lines = files.setdefault(full, open(full, encoding="utf-8").read().split("\n"))
            lines[i] = set_value(lines[i], ident)
            print(f"{os.path.relpath(full, ROOT)}:{i + 1}  {path} -> {ident}")
    if not dry:
        for full, lines in files.items():
            with open(full, "w", encoding="utf-8") as f:
                f.write("\n".join(lines))
    left = sorted(set(found) - {resolve(n, found) for n, _ in pairs})
    if left:
        print(f"\nStill waiting for an id ({len(left)}):")
        for p in left:
            print("  " + p)
    print("\n(dry run: nothing written)" if dry else "\nDone.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
