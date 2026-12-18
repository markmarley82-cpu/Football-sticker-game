# FCG League illustrated menu

![Approved menu art preview](menu-preview.webp)

This is artwork only. Use the three menu tiles for the existing Play Match, Packs and Your Ground destinations. The preview uses example values and is not a Studio screenshot.

- **Match:** `tiles/tile-match.png` (1280 × 420).
- **Packs:** `tiles/tile-packs.png` (800 × 480).
- **Your Ground:** `tiles/tile-ground.png` (800 × 480).

Each tile has transparent corners, a quiet left area for live labels and a matching editable SVG. Preserve its aspect ratio. The illustrated foil packs and stadium are menu artwork only; do not replace the in-game pack/card assets or the 3D stadium with them.

## Buttons and panels

`controls/` has sixteen text-free button state skins, a focus ring and three surfaces. The 320 × 96 PNGs use nine-slice bounds (24, 24)–(296, 72), with sample scale 0.5. Use yellow for equivalent primary actions, teal for active navigation and secondary actions, and purple for the Packs chip. Keep labels and hit areas separate from the art. Use the focus ring for keyboard/controller selection, not hover.

Preview and PNG file checks are offline. Before shipping, check the three existing destinations on desktop and touch, button input states, label fit with long club names, and controllers. No IDs, code, place files or live Roblox experience changes are included.
