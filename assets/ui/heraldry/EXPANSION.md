# FCG badge library

![108 designs](FCG-108.jpg)

Each row is a separate sheet. The first row uses Heraldry.png and manifest.csv. Rows 2–12 use Heraldry-N.png and expansion.csv. Each new name refers to crests/NAME.png (512 square full colour) and symbols/NAME.png (340 square white mask). The 1020 square sheets have 3 × 3 tiles of 340 pixels. Use x and y as the upper left offset, preserve padding and tint only the mask. Colours in the two manifests are suggestions.

| Page | Group |
|---|---|
| 1 | Originals |
| 2 | Land animals |
| 3 | Birds |
| 4 | Sea and harbour |
| 5 | Landmarks |
| 6 | Trees and flowers |
| 7 | Heritage and trades |
| 8 | Belfast and the coast |
| 9 | Football |
| 10 | Traditional heraldry |
| 11 | Music and crafts |
| 12 | Matchday |

Page and cell are art coordinates. Do not overwrite live badge IDs. Assign stable keys for new choices, validate them server-side and preserve existing saves. The Belfast skyline motifs are stylised. The standalone crests are fixed-colour options. For editable designs use masks over the selected base.

## Club lettering

![Initials](FCG-Initials.png)

The alpha masks use DejaVu Serif Bold. initials.csv maps A–Z to Letters-1.png through Letters-3.png with 256 × 320 cells. Keep the same height for each letter. For one to three letters centre the run using inkWidth plus 12 source pixels between letters. Use the existing approved initials from Badge.initials and fall back to live lettering for unsupported characters. The 12 optional combos/ files are 512 × 256 white masks. Retain their aspect ratio. No new free text is required.

The atlas cells were compared against all 134 source masks offline. The images need Roblox import and editor integration before they appear. Verify the selector at phone size with contrasting colours. Keep custom colours and crests when rejoining.
