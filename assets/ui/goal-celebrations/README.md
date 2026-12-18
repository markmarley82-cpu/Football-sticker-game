# FCG League: collectible goal celebrations

Six original designs for the football collection screen: knee slide, backflip,
aeroplane arms, robot dance, belly flop and cup your ear.

- `cards/*.png`: 12 square 512×512 PNGs; six normal plus six greyscale locked
  versions with padlocks. Use the corresponding saved unlock state, not the art
  itself, to decide whether a celebration may be equipped.
- `poses/*-r6.png`: every move has four reference moments, each drawn from the
  front and side of the same R6-style, straight-limbed figure. The approximate
  timestamps are pose targets, not a KeyframeSequence or runtime animation.
- `celebrations-header.png`: 960×128 illustrated plate, same size and blank
  left/title area as the existing menu headers. Render the title CELEBRATIONS
  natively over that space; don't stamp it over the trophy.
- `manifest.json`: exact keys, file paths, timings and pose planning data.
  Read root triples as pitch, roll, yaw with +Z forward in this art coordinate
  system. Read arms/legs in left-screen-to-right-screen order in the front
  view; reverse the stored roll sign for limb geometry in the reference
  renderer. The sheets show the actual visual result; adapt axes, contacts and
  direction to the actual Roblox rig, which this data does not replace.

## Integration

Keep these cosmetic. Apply the selected celebration to the actual scorer after a
goal is confirmed; do not use it for disallowed goals or interrupt remaining
active play. Verify that the celebration ends cleanly, the updated time/score
stay right and skip/replay behavior stays intact. Default sensibly if nothing
is selected. Leave the other players' identities, wearables, kits and real
card illustrations unchanged. No animations, asset IDs, code, unlocks,
purchases or publication are included.

Offline: checked 12/12 cards for size/alpha (all load), 6/6 front/side reference
sheets (48 pose views), and the header size against the existing play header.
Checked all six silhouettes on the contact sheet. No Roblox Studio import,
rig animation or device testing performed.
