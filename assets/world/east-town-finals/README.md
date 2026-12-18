# FCG League: East Town and League Arch Stadium

**Editable art and placement handoff only.** No game script, live place,
saved team, current town asset, or Roblox server setting is modified.
League Arch Stadium is a working name for an original neutral venue.

- `FCG_East_Town_Extension.rbxmx`: positioned town extension, starting at
  the east end of the existing main road. Keep all existing six grounds,
  market square, TV, park and canal. Includes a fourth crossing, footways,
  lamp posts, pennants, and a wide approach to the final venue.
- `FCG_League_Arch_Stadium.rbxmx`: local origin; translate to
  **(850, 0, 0)**. 100×64 pitch with neutral blue/teal seating, roof,
  broad open gate approach, and arch. West-facing entrance toward the road.
  The editable stadium sign is deliberately blank; let the venue config
  supply the working or final name. Other surfaces are not club-branded.
- `geometry.json`: the same editable boxes; `placement.json`: positions;
  `static-checks.json`: checks and part counts. The 3D picture is a render
  of these models, not a Studio screenshot.

## Integration sequence

1. Add two optional owned plots at **(530, 0, -110)** and **(530, 0, 110)**.
   Only the south one turns 180°; derive that from the plot's position or
   explicit metadata. Do not extend the current `plot >= 4` test to eight
   entries: it would turn the new north stadium the wrong way. Keep
   approaches, prompts and owner spawns facing the main road.
2. Keep the neutral finals venue outside the owned plot table. The world
   model is decorative scenery with walkable road/forecourt; use the
   existing MatchDay 100×64 field coordinates in the view. Show only one
   field and one model in the finals view: do not stack default stadium
   art on top of the finals bowl. Use the two actual finalist crests on the
   scoreboard and result, not the last host's badge.
3. Wire this to the current Cup final (`season.cup == 3` **at kickoff**).
   A tied final's rematch should remain at the neutral ground. Do not use
   this venue for regular league or early cup games. Keep settlement,
   trophy and save behaviour intact and do not award an owned-ground gate
   bonus for a neutral final. A separate venue field should not affect
   the user's custom stadium name.
4. Do not increase the place player cap until the eight-plot route,
   claim/release, and performance are verified. If more connections than
   plots are allowed, place people without a plot at a public spawn, not at
   the finals ground or in someone else's stadium. This handoff does not
   change or verify the current live server cap.

## Verified offline, and not verified

Checked all 8 plot footprints for overlap and checked the old road seam,
both new ground links, and the route to the finals forecourt in the
layout data. The neutral stadium is outside all eight home plot bounds.
279 arena parts + 92 world extension parts, before the two home grounds
and any crowd/cup effects. Only road, grass, deck and plinth travel
surfaces are solid in the import; the bowl and rails are visual scenery.
No Studio import, traversal, camera, load, or match test was run.

Studio acceptance: walk all 8 entrances from the main road; test
simultaneous ownership/claim and release, a vacant plot and overflow.
Play early cup and league as before; check final kickoff, a tied replay,
win/loss settlement, both custom club crests, replay camera, saved trophy
and return to owned ground. Capture a phone and a tablet pass, and check
frame time/streaming with all 8 plots occupied before enabling a larger
server. Include counts and pictures.
