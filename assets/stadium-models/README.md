# Stadium cosmetic models

![Geometry preview](Stadium-Models.jpg)

Nine editable Roblox XML models. Each has an invisible Pivot PrimaryPart. All parts are anchored with collision, touch and query disabled. No scripts or external meshes. The picture is a Blender rendering of the XML geometry. Materials and light response will vary in Studio.

## Placement for LooksWorld

Use World.frame(model) for local coordinates in studs. Positive Z faces the forecourt. Clone only for active cosmetics into the existing removable looks folder. Replace the corresponding placeholder geometry. Retain the existing purchase, trial and cleanup behaviour. Apply saved primary colour to parts named Club and secondary to Trim. Preserve all fixed materials. Keep text live via the existing words helper and respect filtering.

| Model in models/ | Visible parts | Key and placement |
|---|---:|---|
| Legend.rbxmx | 54 | statue · (-44, 1.08, 54). Put LEGEND and info.legend on LooksPlaque Back. Retain Legend attribute on Plinth2. |
| EntranceArch.rbxmx | 53 | arch · (0, 1.08, 56). LooksArchTop takes the club name on Back and welcome on Front. Inset text 5% horizontally. Clear width 14.55 at base. |
| Floodlight.rbxmx | 43 | extraLights · two copies at (±40, 0, -62). Keep one existing PointLight on FloodlightLamp per tower, brightness 3 and range 60. Retain colourLights traversal. Grille faces the pitch. |
| RoofFlag.rbxmx | 17 | flags · pivot at existing roof spot. Swap primary and trim on alternate flags. Put badgeGui on invisible FlagCrest Back where the old flag took a crest. |
| StandBanner.rbxmx | 6 | flags · top rod at the outer fascia. Allow 6.15 studs below the rod. Use at stand ends clear of names and sightlines. |
| ClubSign.rbxmx | 11 | nameSign · (0, 19.6, 62). LooksNameSign takes club text on both faces. Posts land on existing gate caps. |
| StandSign.rbxmx | 7 | standName · use current sign centre. Fit the 60-stud width to the old panel by scaling local X offsets and widths only. Filtered stand name goes on LooksStandName Back. |
| PitchBoard.rbxmx | 7 | adBoards · match the existing Board CFrame. Hide its old face during use. Preserve ClubBoard. Use filtered words on the new Board Back. Reserve 1 stud per end. |
| RoofLED.rbxmx | 9 | ledRoof · centre below each eave with 0.18 stud clearance to strip centre. Rotate around Y for long Z edges. Fit the 12-stud strip to the span by scaling local X sizes and offsets. |

## Checks

207 visible parts across the nine templates, nine pivots and one transparent crest surface. Parsed the XML, checked rotation determinants, part sizes, collision settings and unique references per file. Rendered each model from its saved geometry. No Studio test yet.

In Studio check both ground orientations, a long club name, colour changes, sign overlap, the flag crest, night lighting, player clearance and trial expiry. Check frame time with all stands populated before repeating flag and LED assemblies across every visible stadium.
