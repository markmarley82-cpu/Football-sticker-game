# Round 21 play-test artwork

Use [02-Match-and-club-layout.json](02-Match-and-club-layout.json) for the pixel coordinates of every live label, crest, plate and panel. Each rectangle is [left, top, width, height] from the top left of the named image at its native size. Scale all layers together. The contact sheet shows examples with live content simulated. Keep it out of the game.

## Placement

- Season finish buttons use the club crest and league emblem in the existing fixture slots. On narrow season strips both are at the left. Draw the action text inside actionPlate.
- Align each matching tint PNG at (0,0) over the base at the same size. Apply the club shirt colour to this layer before drawing crests and labels.
- Club home reserves the top 48 image pixels (60 design pixels) for the header.
- Centre the targets, mid-table icon and ball on their anchors. Swap target-picked for target on selection. Clip the power fill with a rounded mask at (18,18), 60 by 476. The ballCentre entry gives endpoints (48,48) to (48,464).
- Leave the player of the match beside the desktop result panel. The 900 pixel panel plus a 24 pixel gap and 250 pixel player panel leaves 106 pixels on a 1280 pixel board.
- Centre the free kick headline in (224,65,640,88).

## Runtime files

- ball.png  96x96
- club-home-desktop-tint.png  1024x528
- club-home-phone-tint.png  760x390
- finished-club-desktop-tint.png  484x170
- finished-club-desktop.png  484x170
- finished-club-phone-tint.png  335x96
- finished-club-phone.png  335x96
- finished-season-desktop-tint.png  530x50
- finished-season-desktop.png  530x50
- finished-season-phone-tint.png  353x40
- finished-season-phone.png  353x40
- free-kick.png  1024x224
- full-time-draw-desktop.png  900x440
- full-time-draw-phone.png  600x380
- full-time-loss-desktop.png  900x440
- full-time-loss-phone.png  600x380
- full-time-win-desktop.png  900x440
- full-time-win-phone.png  600x380
- mid-table.png  256x256
- power-frame.png  96x512
- target-picked.png  256x256
- target.png  256x256
- club-home-desktop.jpg  1024x528
- club-home-phone.jpg  760x390
