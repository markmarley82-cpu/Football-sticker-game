# Crest sheets E and F

FCG League, Round 3. Original parody-club crests for the roster expansion; no copied real club crest, player likeness, or kit. The two runtime PNGs belong in assets/ui, and the matching SVGs are editable masters.

| Sheet | Pixels | Cells populated |
| --- | --- | --- |
| CRESTS_E.png | 1024 × 1024 RGBA | 16 of 16 |
| CRESTS_F.png | 1024 × 1024 RGBA | 12 of 16; bottom row transparent |

Atlas slots match the existing assets/ui/crest-map.csv exactly. manifest.json lists the existing club names and pixel rectangles without changing save keys. FCG-New-Club-Crests.jpg shows the art and 31 px renders for comparison; it is not a Studio screenshot.

Integration: upload both PNGs under the game's creator account; add the Roblox image IDs to CREST_IMAGES where the crest montage references are declared. Keep the A–D image IDs and existing cell map. Don't change roster, player appearance, kit colours or save keys. Use an ordinary test account to confirm the badges resolve in Album, Pack Opening and Market, with a few from the corners of each atlas. Verify original clubs and the custom crest still use their normal paths.

Offline checks: all 28 mapped cells have art fully inside the cell; all four unused cells are transparent; both atlases decode at 1024 × 1024 RGBA. Peeked at badge identification at 31 px; full club names rely on the game's labels at that size. No Roblox upload, asset IDs, integration, or Studio test in this art PR.
