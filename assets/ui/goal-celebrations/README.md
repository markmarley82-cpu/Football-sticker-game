# FCG League: 36 collectible celebrations, actual match scorer geometry

Replaces all six placeholder-avatar celebration sets from the first revision.
The original moves remain knee slide, backflip, aeroplane arms, robot dance,
belly flop and cup your ear. New: fist pump, take a bow, binoculars, the shrug,
the dab and star jump. The second batch adds The Archer, Air Guitar, Heart Hands, The Salute, Disco Point, Muscle Flex, Penguin Waddle, Spin & Point, Air Drums, Double Stomp, One-Knee Point and Heel Click. The third batch adds Cartwheel, Rock the Baby, Moonwalk, Take a Seat, Shadowbox, Raise the Roof, High Kick, Forward Roll, Hopscotch, Freeze Frame, Badge Tap and The Sprinkler. All have 512×512 normal and locked PNGs (72 total) and
individual pose sheets with four poses from the front and side (288 views).
The existing 960×128 illustrated header remains. The two new contact sheets show cards 25–30 and 31–36; cards 01–24 and their pose sheets are byte-identical to the previous revision.

## Where the figures came from

The art runs the exact geometry source from
[CardPlayer.lua at de880fdd](https://github.com/markmarley82-cpu/Football-sticker-game/blob/de880fdd6fe29bb4ceb5eb9e0b57bde2c62d514c/src/CardPlayer.lua)
and its normal appearance resolver. The offline renderer substitutes only
root/limb rotations and a viewing camera; it doesn't invent a separate body,
face, kit, hair, boots, beard or proportion template. Each illustration uses
an existing roster appearance and its kit options from FootballData. See the
manifest for the actual sample players. These are rendered illustrations,
not screenshots or a live Roblox test. The pose-sheet filenames retain
`-r6` for compatibility with the first branch; the contents now use the
game's actual articulated match-scorer geometry, not generic R6 bodies.

## Runtime rule: pose the actual scorer, never swap the person

`MatchDay.dress` already resolves the actor via CardPlayer for shots and saves.
Use that same appearance/actor data for all 36 moves: player identity, current
shirt/trim/shorts/socks/boots, custom club crest, face, hair, beard, skin,
keeper state, and assigned shirt number if present. Apply the reference
rotation to the existing player parts; do not use a second, generic character
model, and don't replace an away or custom kit with the art sample's colours.
The static cards demonstrate the move; the actor that scores owns the real
animation on every goal, including after a substitution and in a replay.
If celebration cards are shown with live player customisation, use a viewport
render from the same resolved look rather than treating these PNGs as player
portraits.

The manifest has each move's four visual key targets, suggested seconds,
and local angle triples in degrees (X/Y/Z, in CardPlayer's coordinate space).
Use the same joints as CardPlayer: pelvis/root, shoulders, elbows, hips and
knees. Lift is an art framing cue; Claude should choose runtime trajectories
that keep feet and body contacts aligned with the pitch. Keep the reveal
cosmetic; it must not affect goals, cards, rewards or match state.

Offline verification: 144 poses from the match geometry, each viewed in two
directions. Decoded 72/72 square cards, 36/36 pose sheets, and the header.
In Studio, score as distinct home/away players and a sub, with a custom kit
and crest. Check all 36 moves finish and return to play, and replay uses the
same actor. No animations, Studio import, testing, code wiring or publishing
are included in this art PR.
