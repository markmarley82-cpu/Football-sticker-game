# Round 20 • Half-time and team talk

Mark's direction supersedes the two painted coach poses. Use the actual player-manager from YOUR PLAYER at half time and in the team talk. No generic coach image is included. The two transparent stage layers need a live character over them.

## Builder placement
- Reuse meEntry with buildAvatar and CardPlayer.mount in a transparent ViewportFrame, as on the player's own card. Preserve current appearance, position, keeper or home strip and custom crest. No ball. Refresh when the player's look changes.
- manager-tactics-backdrop places the board on the right. Centre the manager at x=144 of 512, feet y=694. Pose the arm towards the magnets at x=364 y=380.
- manager-approval-backdrop leaves centre clear. Centre the manager at x=256, feet y=694, arms folded with a small approving nod. Use static poses for reduced motion.
- Replace the generic Coach fallback in Team Talk. Keep the live tip diagrams. Until meEntry loads show the board alone. Do not swap in a stock character.
- screens.coachBoard uses good / even / bad for strong / even / weak and DEF / MID / ATT for defence / midfield / attack. Mount the matching markers and zone icons. Overlay rings on the medallions and rotate beats.png along each edge. All labels remain live.
- chip-* files are the four Team Talk indicators. Check narrow screens, ring stacking and manager poses in Studio. Art only. No gameplay code or live avatar behaviour was changed here.

## Runtime files
- beats.png • 256x128 PNG
- chip-injury-cover.png • 128x128 PNG
- chip-out-of-position.png • 128x128 PNG
- chip-suspended.png • 128x128 PNG
- chip-tired-legs.png • 128x128 PNG
- manager-approval-backdrop.png • 512x768 PNG
- manager-tactics-backdrop.png • 512x768 PNG
- marker-even.png • 256x256 PNG
- marker-strong.png • 256x256 PNG
- marker-weak.png • 256x256 PNG
- ring-best.png • 384x384 PNG
- ring-them.png • 384x384 PNG
- ring-you.png • 384x384 PNG
- style-attack.png • 384x384 PNG
- style-defend.png • 384x384 PNG
- style-neutral.png • 384x384 PNG
- zone-attack.png • 128x128 PNG
- zone-defence.png • 128x128 PNG
- zone-midfield.png • 128x128 PNG
