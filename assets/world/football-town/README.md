# One Studio build: town, league-table TV and supporters

Art-only handoff for Claude. Start from current main; don't merge old feature branches.
Import these three packages in the same private Roblox Studio test place. The preview
images are offline references, not textures to import and not in-game evidence.

| Package | Original editable contents | Preview |
|---|---|---|
| [Road-facing town](FCG-Road-Facing-Grounds-Art.zip?raw=true) | Town model, six plot placements and instructions | [Map](Road-Facing-Grounds.webp) |
| [Main-world standings TV](FCG-World-League-TV-Art.zip?raw=true) | Two-sided casing, 1200 × 670 blank face and layout | [TV](World-League-TV.webp) |
| [Supporters](FCG-Supporter-Art.zip?raw=true) | Eight poses each in near and far detail, model index and placement | [Crowd](Supporters.webp) |

## Install order

1. **Town and roads.** Import the scenery at its authored world coordinates. The revised
   package supersedes the original town. Keep the same six plot centres. Rotate complete
   southern grounds (plots 4–6) 180° about each saved plot centre on build and rebuild;
   leave 1–3 unchanged. Local stadium fronts remain +Z, so the southern row's world
   fronts are −Z. Gate approach links meet plot edges at world Z −28 / +28 at each of
   X −220 / 0 / +220. North entrance streets sit at Z −34 and south at +34. Include
   signs, spawn, shop, prompts and crowd seat anchors in the transform; do not mirror.
   Today `StadiumBuilder.build` and `StickerServer` assume unrotated plots, so audit
   all world-space anchors and leave isolated match/mini-game scenes unchanged. Check
   spawn facing each gate and match-return at each row. Keep pitches level and keep
   scenery separate from any individual club plot.
2. **League TV.** One shared physical TV at **world X +30, Z +19**, off the middle
   crossing. That anchor overrides X=0 in the standalone TV notes. Put a viewer-local
   SurfaceGui on both marked faces (+Z Back, −Z Front) using the blank face PNG and
   `league-tv-layout.json`. The manager state already supplies the player's season,
   server-sorted rank rows, saved club name and badge; this is each player's division,
   not a public global ladder. Use the verified official logo, current club badge
   renderer, a loading state, and up-to-date results. Refresh on season load, completed
   league match and next season. Keep the separate match scoreboard untouched.
3. **Supporters.** Swap the existing seat occupants for the templates; never double
   up a seat or override rating-based attendance. Keep the away bay and Visitors
   tagging. Face the pitch in side and end stands, including the rotated south row.
   One detail level per occupied seat; default to lightweight far models in packed
   stands until profiled. Tint each section to its own saved club colours even in
   kit clashes. Use the custom crest slot on the flag, and retain goal reactions
   as coherent model movement; current client code looks for individual part names.

## Studio proof before calling this playable

- **6/6 routes:** from the main road, walk all six gate paths on foot and confirm
  signs, prompt access, spawn and return from a match. Cover both rows with the
  first and highest stadium upgrade, and inspect road/curb height at each crossing.
- **2 clients, 2 TV faces:** different saved divisions and custom club names/badges
  produce different viewer-local tables on the same TV; no names or badges leak
  between clients. Check long names, negative GD, no-data, a played match and next
  season. Capture the view from a phone as well as desktop.
- **5 stand levels:** check occupied and empty seats, both home and away colours,
  including a custom badge, a goal reaction, and normal and rotated grounds.
  Compare full stands on desktop and phone for clipping and performance.
- Record Studio build/version, what was checked (counts), pictures and anything
  untested in the integration PR, linked back here. Do not publish Roblox from
  this art-only handoff.

Offline check: all 3 ZIPs and 10 archive entries passed integrity checks, all 3
Roblox model XMLs parsed (no script objects), 6 placement records and 6 standings
slots checked, and all 16 supporter models counted. Source reviewed at main
`86930c7d375291d9ce187dfba70158a69ec93f69`. See [hashes](asset-manifest.json).
