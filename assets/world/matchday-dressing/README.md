# FCG League: matchday shop row and stadium dressing

This is the scenery pass, not the direction boards from #17. Both models are editable
Roblox geometry with native SurfaceGuis, not flat image mock-ups. They are staged for
the expanded town and neutral stadium in #16. Import neither into the existing map
until those locations exist.

- **FCG_Matchday_Shop_Row.rbxmx:** three individual street buildings on the south side
  of East Promenade, before Crossing 04. The Final Whistle has a hanging pub sign,
  amber lanterns and planters; Extra Time has a striped chippy awning; Touchline has
  scarves in the window. Public pavement runs from the existing footway to the row.
  Front doors and displays are decorative; no interiors, sales or prompts. The three
  rear building hulls and the continuous pavement are solid.
- **FCG_League_Arch_Dressing.rbxmx:** two numbered turnstile banks sit on either shoulder
  of the main entry, under a neutral venue nameplate and around a clear central route. North and South Stand plates mount at
  the first tier. Eight low boards sit outside the touchlines and carry four fictional parody sponsors on each touchline: Crossbar Cola,
  Offside O’s, Nutmeg Mobile and VAR-Vision. No real logos, sponsor deals, or asset uploads. Gates and advertising are scenery, not mechanics.
- **placement-and-checks.json:** world-space bounds for every module, counts, and the
  measured clear gap. Preserve world transforms; do not offset 850 studs a second time.
- **FCG-Matchday-Scenery.jpg:** render of the actual models with existing #16 geometry.
  The camera is cropped for detail and shows the original board faces. See the
  updated **FCG-Parody-Sponsors.jpg** for the current eight pitchside faces
  (four designs, repeated once on the opposite touchline). Neither is a Studio capture.

Offline checks: 3/3 shops clear of the promenade and reserved plot strip, 2/2 turnstile
banks leave 12.68 studs clear between them, 8/8 adverts lie outside the pitch,
and both stand fascias face the pitch. Both XML files parsed (204 parts, 19 printed
faces). In Studio check the row's connection to the footway, entrance sightline by
controller and phone, movement past the gate and child avatar clearance, and both
touchlines from the 3D match camera. No Studio import or live tests have been run.

Do not change or cover any saved club crest, team kit or custom home-ground name.
No live publication is part of this change.

## Current product campaign art

The older flat graphic contact sheet remains for comparison only. Use the four
production PNGs and preview in `sponsor-campaigns/`. Each PNG is 1376×102, with
the main brand sized for viewing at broadcast distance and the joke secondary.
Upload each once to the owner’s Roblox experience, then enter the four asset IDs
in the two corresponding `CampaignImage_<slug>` nodes identified in
`sponsor-campaigns/campaign-assets.json`. Make each ImageLabel visible only after
its texture is available. It covers the older native lettered fallback with no
additional Parts. Test both touchlines before removing the fallback. No image
IDs are supplied yet: none has been uploaded to Roblox.
