# FCG League artwork handoff · 21 December 2026

Only Import contains runtime files. Review existing Studio uploads first. The 78 files are candidates for integration, not a count of missing Roblox uploads. Guides/Import-register.csv lists each filename and SHA-256 with space for an asset ID and separate desktop and phone checks. Source paths refer to the working folders. All control labels, player data and navigation remain live.

## First pass

1. Shared navigation. Import the two 01 sheets from PR 73. Verify idle, hover, pressed and unavailable states and long labels on small phones. Check the 30 IDs in Guides/Existing-IDs.csv from docs/art/import-20dec-b-ids.csv before duplicating work. They are absent as direct IDs from StickerBook.lua, but other modules may use them. The deadline-day artwork is intentionally excluded. Batch 10 is the missing disabled gold button from PR 55. Check contrast alongside the three existing gold states.
2. Club to match. PR 78 has 24 images including mid-table.png. Verify matching tint layers, long club names, the season rollover action, the shot marker at both limits, free kick text and the player of the match beside results. The desktop club background and tint are 1024 × 528. Stretch both together to 1280 × 660. The desktop bracket in 09 is 1024 × 416 for a 1280 × 520 board. Keep live bracket results above it.
3. Batches 03–06 correspond to PRs 69–72. Check Benficka loads, headers and notices fit, the play hub uses the right three pictures, growth clips at zero and full, and Hall banners have no duplicate text. The PR guides describe original artwork. Preview sheets are excluded from Import.
4. Player cards. Use one card base underneath the existing live layers. Preserve proportional StickerBook LAYOUT slots. The 682 × 1023 PNGs retain 2:3. The CSV gives rounded sample positions. Proposed names for one through five stars are Common, Uncommon, Rare, Epic and Elite. Match special editions first. CLASSIC maps to Classic-Legend. Treat shiny separately from three stars. Use either card-Shiny for a full rainbow base or batch 08 over a tier base. Check cards in the book, packs and trades with a long name and autograph.

## Code and Studio checks still needed

- The pass row explicitly skips icons on phones. Try a reserved icon space only where labels and buy controls fit. Check the three passes on a narrow screen.
- MatchdayStreets builds stall captions as text. Check the existing stall icons before making more art.
- Verify the Boot Room mesh separately. This package covers 2D images only.
- Coin toss, Classic wrapper, trophy party and half-time art already have source references. Check them in play before any reimport.

No Studio import, code changes, device tests or publishing were performed.
