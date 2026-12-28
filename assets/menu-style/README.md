# FCG shared menu artwork

The contact sheet groups existing destinations to show the style. Keep the live menu routes, card hand, tabs, club colours and touch targets in StickerBook.lua. The four panels are illustrations for review, not replacement menu layouts. No new currencies, tabs or screens.

## Imports

Import controls.png as a single 1024 × 512 alpha sheet. Four columns and four rows of 256 × 128. Cell i starts at (256 × (i mod 4), 128 × floor(i / 4)). For individual imports split at the same boundaries. Use a nine-slice centre from (32,32) to (224,96) relative to each cell. Preserve corners. If the atlas path cannot slice subrectangles, use individual imports. Scale corners down for small controls. Preview uses 14 px caps on full-size cards. Never stretch the whole atlas across a button.

| Index | Purpose |
|---|---|
| 0–3 | Idle, hover, pressed, disabled |
| 4–7 | Tab, selected tab with underline, focus outline, title |
| 8–11 | Panel, list row, card, selected card |
| 12–15 | Dialog, input, progress track, progress fill |

Use as white-tinted transparent overlays on existing dynamic fills. Use the existing Skin layer under Label and BtnIcon, keeping the current state logic. Avoid doubling strokes. Keep overlays passive. For keyboard and gamepad draw focus independently of selected state. Disabled art does not block input by itself. Preserve the existing colour fallback on load failure. Leave kit samples, custom crests, player cards and pitch controls alone.

## Sections

Use the four 1024 × 248 illustrations in wide areas only. Right-align the image, with live headings on the dark left. On phones, keep the current compact title and icon if the illustration would displace content. Do not squeeze a panorama into a small title pill.

- team.jpg covers Pick Team, Squad and Your Player.
- cards.jpg covers Packs, Sticker Book and Market, including Shop, Odds, Album, Trading and opening controls. Retain pack opening effects.
- club.jpg covers Ground, Edit Club, Celebrations, Scout, Trophy Room and Club Info. Preserve the kit and badge editors.
- play.jpg covers League, Friendly, Cups and Tour. Use the existing league artwork for standings, results and fixtures. Keep gold for the primary action. Keep home and away order on the match card.

## Remaining surfaces

Home and Extras keep live club branding and the central Play card. Apply the shared controls to Missions, Medals, Feedback, Looks, Welcome, New Club and Credits. Use panel and dialog overlays for offers, warnings, confirmations and trades. Keep red for irreversible actions, green for confirmation and W/D/L letters on results. Do not cover the pitch or obscure the score and replay buttons during matches. Preserve reduced motion.

## Studio handoff

Check white, dark and yellow kits, long names, narrow phone landscape, tablet, desktop and controller. Check every edge at small sizes for bleed, the active tab, controller focus, Extras, back navigation, modal cancel, scrolling and locked controls. No Studio test or Roblox upload in this art PR.
