# FCG Badge Studio Plus

![Examples](FCG-Plus.png)

Studio.html is the interactive art reference. Serve the heraldry folder from a local HTTP server and open Studio.html. The relative version needs its neighbouring image folders. The standalone version supplied to Mark embeds all PNGs.

- **Shield** offers 32 silhouettes, 16 patterns and six edge styles. Each outline is in outlines/ and in the two 1024-square sheets as 256-square alpha cells. See outlines.csv for offsets. Outline slots are local to the art pack. Keep existing saved Roblox choices stable.
- **Symbols** has three independent slots, painted in order. Each uses a named white mask and has separate colour, size, x/y offsets and rotation. Choose a slot before picking a symbol. Arrange three adjusts positions and sizes only. Extreme positions may intentionally crop at the outline.
- **Initials** layers up to three letters over the motifs. Use Centre initials for an initials-only design after removing symbols.
- **Ribbon**, **Laurels** and **Year** have independent visibility, colours, scales and vertical positions. The white finishes are aligned on a 512-square canvas. Ribbon and laurel numbers 4 through 12 extend the first three styles. Year uses 1 through 3. Zero hides the layer. See Studio.html for the drawing order and exact offsets.
- **Save PNG** exports a transparent 1024-square image. **Save design** exports editable JSON. **Load design** is for this preview's JSON. It does not read Roblox saves.

Use the preview to check proportions alongside FINISHES.md. For Roblox integration, keep all names filtered, validate choice ranges on the server and map existing IDs without changing saved designs. These files provide art and an offline reference. No Roblox upload, save migration or live UI change is included.
