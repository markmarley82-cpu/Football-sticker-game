# FCG League matchday and supporters

One art task requested by Mark. Source snapshot 03aa43d. PNGs for import. Review JPGs and the CSV are reference only. Keep live labels, percentages, names, prices and controls.

## Stadium import

Six 1024 × 1024 sheets in stands. Look up the exact club in stands/map.csv. Add the offset below to cellX and cellY for ImageRectOffset and use the listed ImageRectSize. No rescaling before slicing. Preserve the aspect ratio. The last cell in sheet 6 is unused.

| Design | Offset | Size |
| --- | --- | --- |
| Flag | 0, 0 | 124 × 96 |
| Crowd card display | 132, 0 | 124 × 96 |
| Scarf | 0, 100 | 256 × 56 |
| Rail banner | 0, 160 | 256 × 96 |

All 95 clubs use their shirt and trim RGBs. 21 clubs use mascots, including five embedded from PRs #41 and #45. The other 74 use football wordmarks. No crest sheet dependencies. Check the existing Liverpuddle mapping separately before using it in live UI.

## Other folders

- chants — 16 chant illustrations, 256 × 256. Slugs match club names. Juventusk uses the elephant joke from JOBS.md. Keep captions and sound separate.
- health — 256 × 256 bag, injury and recovered. The three 192 × 192 batteries follow fitColour at 80+, 60–79 and below 60. File names are visual descriptions. Retain the existing under-60 tired warning.
- roles — ten 192 × 192 natural positions named by Data.ROLES, attacking upwards. Wrong-position triangle 256 × 256. Keep the calculated penalty live.
- subs — on, off and board, 256 × 256.
- penalty — spot for the introduction, goal, saved and miss, 256 × 256. Only distinguish saves from misses when the result identifies which happened.
- derby — versus icon 256 × 256, day banner 1024 × 256 and clubs 1024 × 320. Put live badges inside 176 × 176 boxes centred at (212,160) and (812,160).
- market — sign, sell, spares, refresh, 256 × 256. Refresh costs coins. Keep the current price visible.
- controls — shoot, dive, tactics, view-3d, attack, neutral and defend at 256 × 256. Normal, fast, skip and six high/low goalkeeper targets at 192 × 192. Directions follow the displayed button grid.

Verified offline for PNG sizes, alpha, clear margins, all role IDs, distinct club coordinates and nonempty slices. No Studio test or upload.
