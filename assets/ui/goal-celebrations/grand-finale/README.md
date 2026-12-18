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

Use the **5.3-second stadium-wide** sequence in `reward-and-effect.json`.
A slow light wave sweeps the stands and arch. Teal, pink and violet comets
launch from opposing sides, then a wide gold willow canopy falls behind the
stadium. No numbers, text or badge are drawn by the fireworks. Use the current
stadium perimeter; the accompanying preview is an example over League Arch’s
actual pre-existing model, not a requirement that a goal be played at League Arch.

- `FCG-Grand-Finale-Wide.jpg`: current stadium-scale effect render.
- `willow-tail.png`, `arch-wash.png`, `pearl-glint.png`: 128×128 alpha sprites
  for the new sequence. Keep the eight existing FX textures for the accents.
- The earlier close-up render and reward cards remain for art reference; the
  current show is the stadium-wide version without numerals.

Use bounded emitters and keep the effect behind the pitch, clear of UI and
keeper prompts. Do not add screen flashes or shake. Clean up temporary
state at skip, replay exit, restart and rejoin. Reduced effects: a single
soft willow sparkle and a slow arch tint, without beams. Original goal and
next kickoff timing must remain unchanged.

## Studio acceptance

Try 35/36 vs 36/36, including repeated copies not satisfying a missing unique
move. Check persisted unlock after rejoin. Test a confirmed goal as one home
player and one away player with distinct custom kits; confirm style is
maintained through replay and clear on skip. Check smaller phone view and
reduced effects; confirm score, timer and next kickoff still behave the same.
No code, Roblox upload, unlock, runtime fireworks or Studio tests are included.

