# FCG League matchday show

One art pack for review. The 37-second offline preview uses illustrative match scenery, sample names, stats and a mock timer. No live events, weather, game scripts or uploads. Studio import, device performance and animation playback remain untested.

## Pitch perimeter and atmosphere

Use the eight 4:1 sponsor panels on physical pitchside boards only. This is the replacement set for the held-back parody boards. Do not queue both sets. The preview cycles groups of boards every two seconds to show all eight.

Each transparent atmosphere PNG contains sixteen 256 × 256 cells in four columns. Read left to right, starting at top left. Use a 0.7-second camera flash once on a small area of the crowd, a slow three-second looping beam below each lamp and a 2.4-second confetti burst from the stage corners. Stagger effects and omit flash and moving effects in reduced motion mode. The full-screen flash is intentionally absent.

## Two-team tunnel

Use the existing League Arch neutral tunnel in assets/world/league-arch-walkout. The file walkout/teams.json provides 18 seconds of positions at 12 Hz with an inclusive final frame. The film shows a seven-second excerpt from 00:08. Each slot contains stadium-local X, Z, yaw in radians from positive Z and a walk flag. Null means offstage. Bind actual lineups, including their own kits. Ground the feet on the local surface, interpolate positions, smooth turns by the shortest angle and drive leg poses by distance. Stop at the final mark. Allow skipping.

The routes follow the existing split round the goal then continue towards midfield. The offline check measures centre points only. Check shoulder clearance and net geometry in Studio before use.

## Transfer graphics

On deadline-day display the real countdown in the yellow ribbon centred at (665,423). Breaking-news has a blank lower row at (430,122) with 760 pixels of usable width. Use confirmed events only. The unveiling reserves the left 360 pixels for the player. Centre the player's name at (665,414) and club at (665,497). The clock and contract are separate icons too.

## Awards

On the three 1024 × 576 backgrounds, centre the winner's name on the gold ribbon at (665,414) within 530 pixels, then place the earned stat or competition at (650,480). Use the supplied individual trophy icons for smaller views. Fit the longest names before display.

SeasonPodium.rbxmx is a non-colliding visual model facing positive Z with a deck at Y 2.12. Use anchored presentation figures. Add the competition name to FrontCaption. The 1.3-second lift.json clip uses the Home figure in assets/world/matchday-streets as the proxy, with the same part paths and local position plus three basis columns as motion.json. Retarget to the winning captain. Play at 20 Hz once, hold the last pose and attach the cup graphic at cupCenterY relative to the feet, about 3.15 studs high. The other players can use the existing cheer loops. Confirm the trophy clears different hairstyles and adapt hand placement for the live rig.
