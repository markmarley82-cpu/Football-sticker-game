# FCG League • Submenus and action buttons

Art-only handoff against 629c9bb. In src/StickerBook.lua the shared skin function accepts accent and panel2. The twelve nested sidebar tabs use custom colours in placeMenu. Feedback, CloseManager, Block, Cancel and several trade and feedback states also use other colours. Keep existing artwork on the main menu and unrelated controls.

## submenu-skins.png • 960 × 576 RGBA

Use a 320 × 96 source rectangle at (column × 320, row × 96). Columns 0–2 are idle, hover and pressed. Use local SliceCenter (24,24)–(296,72), SliceScale 0.5. Hide TabEdge and the flat background only once the image is loaded.

- 0 navy • inactive submenu, Help, Undo
- 1 mint with gold rail • selected submenu
- 2 petrol • Feedback
- 3 red • CloseManager, Block, Cancel
- 4 green • Done, incoming offer, enabled green Confirm
- 5 slate • waiting or unavailable trade actions. Use idle only and preserve disabled input rules.

Use navy live text on mint and green. Use white on other rows. Keep the original caption, wrapping, state, price, localisation and hit target. No skin on transparent tap areas, custom kit swatches, overlays or player cards.

## submenu-icons.png • 512 × 640 RGBA

Read left to right by row. Each cell is 128 × 128 at (column × 128, row × 128).

- SEASON / PLAY / CUPS / TACTICS
- SQUAD / PACKS / BOOK / MARKET
- GROUND / DESIGN / CELEBS / SCOUT
- Close or Cancel / Done or Confirm / Block / Help
- Feedback / Waiting / Incoming offer / Undo

On desktop use a 24px icon at left inset 5px on a 160 × 28 tab. Reserve 34px for it. Centre the X alone on CloseManager. Use the two utility symbols instead of emoji on phone. For narrow tabs keep the full live label and omit the icon if measured text needs the space. Apply icons by action, never globally by colour. Retain text-only fallback on import failure.

contact.jpg is an enlarged layout preview with sample labels. The Close caption identifies the glyph for review only. Import the two PNGs only. No Roblox Studio test.
