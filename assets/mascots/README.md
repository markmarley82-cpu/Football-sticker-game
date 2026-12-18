# FCG League club mascot pack

Six original, editable Roblox Studio models: Bear, Seagull, Bulldog, Sheep,
Badger and Fox. Each also has a regular and a locked 512 × 512 PNG for the
mascot picker. The card portraits are renders of the supplied geometry.

## Studio handoff

1. Import the six `models/*.rbxmx` as templates. Their forward axis is local
   **−Z**. Their invisible `MascotRoot` PrimaryPart sits 0.13 studs above the
   sole: place that pivot 0.13 studs above the ground plane.
2. Clone the selected template for a club. Set the colour of every BasePart
   named exactly `Shirt` to the club primary and `Trim` to its secondary
   (includes scarf, hem, cuffs and trim badge). Do not recolour animal fur
   and markings. The plain diamond is not a real or baked-in club crest.
3. The models are anchored and noncolliding. Move the clone with Model:PivotTo.
   Each arm has an invisible shoulder at its PrimaryPart; animate the
   `WaveArm` model around this point relative to the mascot’s current world
   pose. Reset the wave pose each loop; do not accumulate rotations. Move
   only on the existing fan/staff routes, not across the pitch.
4. Upload each regular and locked picker PNG once. Map their IDs in
   `mascot-assets.json`; its null fields deliberately are not working asset
   IDs. Card colours are preview colours, not saved-club branding. No
   scripts, unlocks, uploads, shop, or match statistics are added here.

## Round 2 offline art checks

Six individual silhouette revisions: towering thin-legged seagull, low wide
badger, broad bear, jowly bulldog, woolly sheep and lean fox. Approximate
height is 5.68–7.51 studs at the supplied native scale, compared with a
~5.20-stud standing proxy from the existing card player proportions (not the
height of every possible Roblox avatar). Keep native scales when comparing.

- Models: 6/6 XML files parsed. 44–53 BaseParts each (280 total); the three
  original PrimaryPart references and all three Shirt and nine Trim BaseParts
  were checked in every model. Ellipsoids use built-in Sphere SpecialMeshes,
  with no external mesh asset IDs.
- Picker: 12/12 PNGs decoded at 512 × 512. Portraits and locked cards are
  rendered from the new geometry, not drawings of different mascot designs.
  See the updated contact sheet for all cards and the shared-scale lineup.
- Not checked: import, avatar clearance, waving and pickup interaction,
  actual saved-club palette swaps or phone picker readability in Roblox
  Studio. No live asset IDs, upload, wiring or publishing in this draft.
