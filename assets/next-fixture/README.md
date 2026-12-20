# FCG League • Play Next Fixture

Art only for screens.playNextFixture in StickerBook. preview.png is a layout mock-up with sample fixture data and two existing club crests. Import the other six transparent PNGs only. Each base image has a corresponding -pressed version. Use the whole existing button as the hit target. Place live crests and labels above the art and hide the old duplicate caption.

| PNG pair | Pixels | Home / away crest centres as fractions of width | Centre Y | Square size in button heights | Title centre X,Y | Match line Y |
|---|---|---|---|---|---|---|
| club | 1024×360 | .125 / .875 | .46 | .578 | .546, .467 | .785 |
| phone | 1024×168 | .071 / .929 | .49 | .643 | .534, .318 | .735 |
| season | 1024×100 | .076 / .924 | .49 | .80 | .534, .318 | .735 |

Keep badges square and fit inside each slot. Always order names and crests home first. When nextF.home is true, draw the player's saved custom badge on the left and nextF.name's ClubCrests badge on the right. Reverse both for away games. Keep the same opponent lookup and use a neutral fallback for missing badges.

Centre PLAY NEXT FIXTURE in bold condensed navy on the yellow face. On press move only the title down by 6 source pixels for Club or 2 for the other layouts. Centre the live fixture line in white. Club shows HOME and AWAY under the badges at .834 height and nextF.label in the top pill at .153. For phone and season append the short competition label to the names. Remove the competition label first if space runs out, then shorten long names. Keep the existing season-finished and unknown-fixture controls when no nextF exists.

The preview uses the current Club button sizes and a compact 530×50 sample. Verify the variable-width 40px Season row, saved custom badges, long names and touch input in Studio.
