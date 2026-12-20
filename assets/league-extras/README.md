# FCG League • 17 finishing touches

Art and offline animation reference based on aad6a7e. The film uses example cards, a reconstructed view of the pitch and a selected Legend reveal. It is silent. The examples do not represent pack odds. No game scripts, Studio changes or uploads are included.

The contact sheet follows the film from left to right. Each example runs for 2.5 seconds. Paths below omit .png. Use manifest.csv for exact dimensions. Images with animation frames use 4 columns and 4 rows, read left to right from the upper left. Each cell is 256 × 256. Play a single row-major pass over the duration specified below, looping only while visible. Static assets use the full image.

## Live presentation

Keep the pitch visible behind match overlays and leave the existing score, minute and commentary unobstructed. Use the live sticker face, name, kit, stats and confirmed event. Match cards settle in 0.45 seconds. Bring in the headline 0.17 seconds after the card starts, hold and fade in the final 0.33 seconds. Use one treatment per event. Honour skip and reduced motion. A static pose and headline can replace motion. Disable camera glints, fireworks and sweeps for reduced motion.

| Start (s) | Touch | Placement and trigger |
| --- | --- | --- |
| 0 | Derby | Slide live club badges inward over moments/gold and stop either side of moments/collision. Use moments/derby above. Preview uses Eastvale Town and Harbour Athletic. |
| 2.5 | Crowd mosaic | Use the same club map at (132,0) relative to the cell, 124 × 96. Raise rows with a short stagger. stadium/mosaic supplies the neutral shading layer. |
| 5 | Sunset, night and rain | Crossfade stadium/sunset to night, attach beam to lamps, tile rain in front of the pitch only. Each is independently usable. |
| 7.5 | Goal | moments/goal with gold behind the scorer and gold-tinted confetti. Use the chosen celebration. |
| 10 | Camera glints | Use stadium/glint on a few separated supporters after a goal. One soft pass, no full-screen flash. |
| 12.5 | Great save | moments/save with blue. Animate the keeper diving to the ball inside the featured sticker. Use only when the keeper is the subject of the save. |
| 15 | Penalty off the post | Move moments/football to the inside edge of moments/post, reverse horizontal motion and let the ball fall away. Raise the player's hands to his head. Use coral. Never show for a save or an unclassified miss. |
| 17.5 | Hat-trick | moments/hat-trick, gold-ball and three sequential star images on the scorer's third goal. |
| 20 | Late winner | moments/late on purple with gold stars. Only after the deciding goal is confirmed by the result and matches the game's late-goal rule. |
| 22.5 | Player of the match | moments/motm above the awarded player. Use spotlight behind the card and stadium/cup to the right. |
| 25 | Win | moments/victory on mint. Animate the supporters cheering with arms raised and layer two copies of confetti tinted with the live club colours. |
| 27.5 | Trophy | stadium/podium is a dedicated presentation stage. Place the trophy base at (50%,71%). Use the earned cup or the generic cup example, with staggered fireworks on each side. |
| 30 | Legendary tunnel | collection/tunnel behind the existing assets/ui/pack-reveal/legendary wrapper and tear strip. Show the actual award. The example is one possible reveal. |
| 32.5 | Holographic tilt | Clip stadium/shine to the rare sticker. Map tilt to frames 0–15. Keep text and face legible. |
| 35 | Club completion | Stamp collection/complete once after the last missing sticker for that club is confirmed. |
| 37.5 | 100 milestones | Use collection/100-goals and 100-appearances independently for verified player totals. The preview displays both for comparison. moments/medal is the blank base. |
| 40 | Autograph | For a confirmed LEGEND edition, look up the exact player in signatures/map.csv. Reveal the fictional gold lettering from left to right over 1.7 seconds. Skip unknown players. No real signatures. |

Studio integration and testing remain with the builder. When a trigger is unavailable, retain the asset for that feature. Never infer a result, trophy or paid reward from the artwork.
