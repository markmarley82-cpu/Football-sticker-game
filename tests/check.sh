#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
runner="${LUAU:-luau}"
if ! command -v "$runner" >/dev/null 2>&1; then
 echo "Install the Luau CLI or set LUAU to its path." >&2
 exit 1
fi
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
for suite in leaguetv plots leaving servercup feedback realfootball roster testgrounds testcareer cards crossbar badges competitions playermanager legendpack packtiers packgrowth packshow market derby achievements choices coach missions owncelebs matchsounds fairpay fixtures trading looksshop livepitch streets halloffame cardtypes sessionlock menucolours kits grass runtime; do
 python3 tests/bundle.py "tests/$suite.lua" >"$temp/$suite.luau"
 "$runner" "$temp/$suite.luau"
done
python3 tests/bundle.py tests/duel.lua >"$temp/duel.luau" # player v player, live
"$runner" "$temp/duel.luau"
