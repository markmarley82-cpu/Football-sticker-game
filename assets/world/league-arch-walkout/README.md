# League Arch | the finalists' walkout

Editable, native Roblox art for the neutral stadium in draft PR #16.
The eastern opening becomes a proper team tunnel with a teal carpet,
gold floor stripes, two line-up lanes and lit side panels. It opens
towards the pitch; the two walkout lanes peel around the goal mouth,
rather than putting players in the goal. The big screen sits above the
tunnel at the opposite end to the ceremonial arch.

- `FCG_League_Arch_Walkout.rbxmx`: 53 parts, including the separate team
  tunnel, screen shell and editable `CupFinalScreen` SurfaceGui. Artwork
  only. No scripts, camera code, thumbnail IDs, sound or match-state logic.
- `placement-and-bindings.json`: exact stadium-local team paths and
  editable screen fields. Parent under the neutral arena using the same
  transform. Add `(850, 0, 0)` only when placing in world space.
- `FCG-League-Arch-Walkout.jpg`: offline model render and screen-face
  proof. The names and dashes are placeholders, not live match data.

The screen is intentionally blank of real crests before lineup. Bind
`FinalistACrest` and `FinalistBCrest` to the actual two clubs' saved
designs, not the last home team's artwork. Bind both names, scores and
match state to the real fixture, including a replay or a draw; do not
change the custom home-ground name. Leave the neutral display neutral.
Use a dash until scores are live. Keep the usual match HUD, scoreboard
semantics and phone controls intact.

Offline: both paths were sampled at 150 locations against the source
stadium geometry and new art at player height, with 0.45 stud margin.
Checked two prospective views of the display against the new shell.
In Studio walk both lines with actual avatars, check the paths past the
posts and verify phone/console text visibility with two contrasting saved
club identities and long names. No installation or live playtest.
