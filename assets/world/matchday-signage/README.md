# FCG League matchday signs

Twelve editable, anchored Roblox signs. These use mesh-free aluminium frames,
posts and printed SurfaceGuis: no decals, asset IDs, scripts, prompts or logo
substitutes. Wayfinding uses colour plus words and pictograms, never colour alone.
The footprint of each sign is roughly 8.4 studs wide and its top is 5.52 studs
above where it is planted. All parts are noncolliding and non-queryable.

- **FCG_Town_Matchday_Signs.rbxmx**: 4 signs for the existing town: club grounds,
  West Park, League Square and East End. The League Square board is a pointer
  to the existing big screen, not a replacement scoreboard.
- **FCG_East_And_Finals_Signs.rbxmx**: 8 additional signs for the proposed
  extension in PR #16 only: promenade, crossing, club turnoff, stadium approach,
  finals welcome and the exit back to the main road. Do not import this set
  until the road and arena are present. Directional boards are single-faced
  intentionally: cloning the face to the back would send fans the wrong way.
- **placement-and-checks.json**: individual coordinates, front directions and
  offline clearance/ground checks. Coordinates are world-relative: preserve the
  transforms in the import, do not add the stadium's (850, 0, 0) a second time.
- **FCG-Matchday-Signs-Preview.jpg**: typography and surfaces shown from front,
  using the same text and colours as the models. Not a Studio screenshot.

Leave all existing club signs, saved badges and custom stadium names alone.
These are public wayfinding props. If the neutral stadium is renamed, update
the editable text references (two short names and three full names;
see the placement file for the five affected boards). "Cup Final" is venue
dressing, not a live fixture claim; use "FINALS VENUE" off matchday if wired to
the fixture. No ticketing, new gate or other mechanic is implied.

Offline proof: 12/12 model faces and their three text fields parsed; 72/72
parts are noncolliding. Checked 12/12 proposed board boxes against named source
geometry and main walking corridors. In Studio, walk both directions along the
main road, inspect all four old-town signs, then all eight extension signs after
PR #16 is installed. Verify crossing sightlines, stadium entrance and way out,
both footings, and that titles read at phone and console distances. No Roblox
import, playtest or live publication was run.
