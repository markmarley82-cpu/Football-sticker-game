## FCG League and fixtures

16 runtime images. contact.jpg is a mock-up with sample results and existing Classic crests. Left column is desktop, right is phone. The bottom row isolates the central card and form strip for review. Keep the surrounding menu, navigation, live badge mounts, focus targets, scroll behaviour and Extras toggle. No gameplay changes or Roblox IDs in this PR.

### Shared layers

Use stadium-desktop.jpg (1280 × 660) or stadium-phone.jpg (760 × 390) behind the League table and Fixtures, cropped to fill. Add a navy wash at 33% opacity. For Home retain the existing club scene. Keep all overlays non-interactive and behind live text. Retain the current colour fallbacks until uploads load.

Use sheet.png (300 × 220) behind LeagueSheet and FixtureSheet. Nine-slice inside (24,24) to (276,196). Stretch title.png and row*.png (960 × 64) horizontally, keeping end caps with a central slice from (64,16) to (896,48) and SliceScale no larger than row height / 64. Alternate row and row-alt. Keep titles and Back as live controls.

### StickerBook.lua

- screens.leagueTable and screens.placeChip. Keep P, GD and PTS. Use row-club for the manager and gold text. Use rank-up for places 1–2 in divisions 2 and 3, rank-down for last in 1 and 2, rank elsewhere. Keep screens.placeWords. Centre the live number at 56% height for up, 44% for down and 50% otherwise. Arrows indicate zones, not position changes.
- screens.fixtureList. Retain game and cup round, NEXT, REPLAY, OUT and automatic scroll. Use row-next for f.next. Show the manager badge first and opponent second to match gf and ga, separated by a live V. Keep the venue suffix for pending league games. Use the existing badge height, reserve 2.2 badge widths and keep the 96 px result area. If a long name no longer fits, fall back to the single opponent crest before truncating. Keep the 38/56 px rows.
- Completed fixtures and Home Form share win, draw and loss plates (96 × 96). Overlay live W, D or L in navy, navy or white respectively. Preserve existing match ordering. No extra history screen.
- screens.matchCard. Fit head-to-head.png (768 × 960) over the live split club colours, behind both badges. Keep home on the left, away on the right and swap colours with the badges. Preserve live club names, competition, venue, cooldown and season-finished state. Fit play.png (640 × 224) to PlayPlate with a central slice (48,48) to (592,176). Keep the entire card clickable.

### Studio checks after import

Check all three divisions, a long custom name, home and away fixtures, a cup replay and elimination, a finished season, an empty form strip and Extras open/close. Test touch, mouse and controller focus. No Studio run performed for this art package.
