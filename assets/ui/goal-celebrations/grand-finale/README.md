# The Grand Finale | FCG League collection reward

Collect all **36 ordinary celebrations** to earn this extra cosmetic. It is not
number 37 of the required set, not a regular pack drop, and not a purchase.
The exact prerequisite keys are in `reward-and-effect.json`; award once
and retain it on rejoin. The existing 36 moves and their art are unchanged.

## Art and timing

- `grand-finale.png` and `grand-finale-locked.png`: 512×512 normal and locked cards.
- `fx/*.png`: eight transparent 128×128 textures, ready to import independently.
  The 512×256 atlas is included for reference or atlas-aware tooling. Its
  coordinates are in the handoff file. Do not point a particle emitter at the
  whole atlas; use the individual sprite that the effect needs.
- `grand-finale-pose-reference.png`: five front/side key pose targets rendered from
  actual CardPlayer model parts. Use the existing resolved scorer appearance
  for the real sequence, including custom kit, badge and replay identity.
- `FCG-Grand-Finale.jpg`: staged preview, not a Roblox Studio screenshot.

The sequence is 3.2 seconds: gold glints near the ground, two broad outward
series of prismatic comets, staggered sky bursts, then a soft gold crown
behind and above the scorer. Keep the effect behind the pitch and out of the
HUD and keeper prompts. Avoid camera shake, white screen flashes, or a burst
attached to a player. Use bounded emitters and guarantee cleanup on skip,
restart, replay-exit and rejoin. For reduced-effects mode, use one soft crown
and eight glints. No audio or other assets are required for that fallback.

## Studio acceptance

Try 35/36 vs 36/36, including repeated copies not satisfying a missing unique
move. Check persisted unlock after rejoin. Test a confirmed goal as one home
player and one away player with distinct custom kits; confirm style is
maintained through replay and clear on skip. Check smaller phone view and
reduced effects; confirm score, timer and next kickoff still behave the same.
No code, Roblox upload, unlock, runtime fireworks or Studio tests are included.
