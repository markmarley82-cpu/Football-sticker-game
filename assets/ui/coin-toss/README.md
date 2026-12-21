# FCG coin toss

![Call and both sample landings](FCG-Coin-Toss.jpg)

Use these nine PNGs with StickerBook.coinToss. The JPG is an offline example where the player called heads twice. Keep the random result, timing, sound, phone blocking and skip behaviour unchanged. FCG is heads, football is tails. This sheet uses the same faces as PR #67 and includes both landings so it can be used independently.

| File | Size | Placement |
|---|---|---|
| centre-circle.png | 1024 × 576 | Fill the toss area behind the controls. Keep the centre in view. |
| title.png | 800 × 128 | Top ribbon. Centre live COIN TOSS text between the stars. Hide while the coin is airborne. |
| mystery.png | 384 × 384 | Show before the call in place of the question mark. |
| call-heads.png and call-tails.png | 400 × 128 | Apply to existing CallHEADS and CallTAILS buttons. Centre live words at 61% of width and 45% of height. Keep the whole target tappable. |
| spin.png | 1000 × 1000 | 5 columns of 200 × 200 cells in row order. Use frames 0 through 23, leave 24 blank. |
| landing.png | 512 × 512 | Static rays behind the landed coin at 1.5 times coin size. |
| result-won.png and result-lost.png | 768 × 104 | Use call == landed to select the plate. Show the landed face name above and live YOU KICK OFF or THEY KICK OFF in the plate. |

Use the existing eased angle in radians. Select round(angle × 12 / π) modulo 24. Offset is 200 times (column, row), starting at zero. Keep the image square during the arc because the 3D render already includes the changing perspective. Heads lands at frame 0, tails at 12. The edge is visible at 6 and 18. Reduced Motion jumps straight to the final face. On small screens prioritise the call buttons and live result over the decorative ribbon.

Checked offline at 1024 × 576. Test all four call and landing combinations in Studio on desktop and phone, including fast playback, timeout and Reduced Motion. No game code or upload IDs included.
