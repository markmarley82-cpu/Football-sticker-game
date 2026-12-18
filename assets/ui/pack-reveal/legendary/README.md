# FCG League Legendary Pack artwork

Art-only handoff for the `legendary-pack` branch (`3789bbf`, v71 per repo notes).
Uses the original FCG League logo, not a new approximation.

| File | Size | Use |
|---|---:|---|
| legendary-pack.png | 512×768 RGBA | Sealed pack art, for the Legendary slot on Packs or a stationary preview. |
| legendary-wrapper-open.png | 512×768 RGBA | Reveal wrapper. Upper 121 rows are intentionally transparent; keep full canvas. |
| legendary-tear-strip.png | 512×121 RGBA | Separate top seal. Align to the wrapper top-left; then run the existing tear tween. |
| FCG-Legendary-Pack.jpg | 930×540 | Offline comparison, not an in-game capture or runtime asset. |

Upload the three PNGs as images. Use the open wrapper and matching strip only when `legend` is true in `revealPack`. Keep the existing 232×348 wrapper and 232×55 tear-strip layout, white image tint, centre placement, layer order and tween. Leave the ordinary Matchday Pack images unchanged. In Packs, use the sealed image in a distinct Legendary art slot or the existing art panel when Legendary is selected; do not present regular and Legendary openings as the same product. Make no changes to eligibility, odds, coins, stock, save data, card awards, or the opening animation timing.

Offline checks: 3/3 PNGs decode at the dimensions above; image lettering checked at 232×348 and 167×251; reassembling wrapper and strip at native size produces zero differing pixels from the sealed PNG. No Roblox asset IDs, imports, Studio or device tests. Verify the Legendary strip tears without a visible join and a normal opening is unchanged, in desktop and phone landscape.
