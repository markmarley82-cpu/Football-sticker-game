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

## Checks

Verified all six XML imports structurally offline: 40–47 parts each
(260 total), a root and two shoulder references per model, three Shirt and
nine Trim parts in each, and noncolliding parts. Decoded all twelve distinct
512 × 512 picker PNGs and visually reviewed the six portraits and lock states
in the contact sheet. The models haven't been imported or animated in Studio.
Check recolours on two contrasting saved clubs, all six models posing and
walking, and both picker states on a phone before wiring into the live game.
