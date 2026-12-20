# FCG League match decisions

![Review sheet](FCG-Match-Day.jpg)

Art only. Designed against MatchEngine and StickerBook at 9c4b992. The JPG includes example captions, a sample card and percentages for review. Only the PNGs are for the game. layout.json contains the option keys, offsets and existing substitution IDs.

## Quick choices

Use choices/<option key>.png inside each existing YourChoice button. All 14 are transparent 256 × 256 squares. Keep the whole button tappable and leave the timer, defaults, player-specific hints and labels live. At 66 units tall try 36–40 square on the left and reserve the remaining width for text. Desktop can use 60 in a 100-high button. Preserve the existing text layout when space is tight.

| Situation | Keys in engine order |
|---|---|
| Free kick | SHOOT, CROSS, SHORT |
| Corner | NEAR, FAR, SHORT |
| Counter | RUN, WIDE, WAIT |
| Pressure | PLAYOUT, HOOF |
| Late change | ALLOUT, CALM |
| Opponent down to ten | ATTACK, TIGHT |

The field points up. Teal marks teammates, red marks opponents, gold marks movement. Both set pieces share SHORT. Near and far are relative to the illustrated corner.

## Coin toss and shot results

- coin/heads.png and coin/tails.png are 384 × 384. FCG is heads, ball is tails. Keep the question mark before the call and the labelled buttons throughout the choice. Change faces at the thin edge of the existing flip. Preserve the landed result, audio and Reduced Motion.
- outcomes/ contains three 768 × 256 graphics. Use off-the-post.png for post before handling a generic miss. Use over-the-bar.png where YOUR SHOT already says OVER THE BAR and missed.png for the other MISSED outcome. Use one burst per result in place of the matching large caption. Keep accessible text, current timings and the goal and save presentations. Avoid stacking a penalty miss graphic on a post.

## Award

award/man-of-the-match.png is a 640 × 960 surround with a transparent opening. Fit the current player card at x 124, y 194, width 392 and height 566 in that space. Scale the group together. Put the frame above the card, the live name and club below. Replace the old separate star and title in this variant. Keep tap to dismiss and the full-time card order. The character in the proof is only an example.

## Substitutions

Reuse the six existing Data.MATCHDAY_ART images by ID or the packed subs/subs-status.png (576 × 384). The atlas has 192 × 192 cells. Row one is on, off, injury. Row two is fresh, tired, exhausted. Keep names, fit or legs percentages and sent-off labels live. Show the change direction next to the relevant name. Injury takes precedence over fitness. Use the current fitColour cutoffs of 80 and 60. Never mark a sent-off player as available. At small row heights prefer the live values over clipping.

## Verification

Matched 15 option slots to 14 files. Checked 21 PNG sizes and alpha, all six atlas crops against resized source art, the diagrams at 40 px, and the award with a sample sticker. Studio, touch targets, live events and motion still need checks in the builder's test place.
