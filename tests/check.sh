#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
root="$PWD"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
# Convert Luau compound assignments for the Lua 5.3 harness.
for f in src/*.lua; do
 perl -pe 's/([\w.\[\]]+) ([+*\/-])= /$1 = $1 $2 /g' "$f" >"$temp/$(basename "$f")"
done
cd "$temp"
for suite in testgrounds testcareer cards badges runtime; do
 texlua "$root/tests/$suite.lua"
done
