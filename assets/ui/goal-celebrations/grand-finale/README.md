# The Grand Finale | player goal celebration

The current reward is **one celebration by the scorer**, in the same goal
camera from start to finish. No cut to an empty pitch or a stadium-wide show.
No numbers or words in the live effect, or on the revised reward cards.

The player takes a step, jumps into a full spin, lands in a low spark ring
and punches the air to trigger the gold finishing burst. Sparks fire behind
the player so the actual face, number, current kit and crest stay visible.
Use the current match location, not a special stadium scene.

- `grand-finale.png` and `grand-finale-locked.png`: current 512×512 reward cards.
- `grand-finale-pose-reference.png`: front and side checkpoints from the same
  character geometry used in MatchDay. There are more key poses in JSON than
  shown on the sheet so the aerial rotation can be interpolated continuously.
- `FCG-Grand-Finale-Player.jpg`: current offline render. Earlier scenery previews
  are historical references only and must not be used as the celebration.
- `reward-and-effect.json`: 3.8-second art timeline; cues keyed to lift-off,
  touchdown and fist pump. The original effect sprites are reusable.
  No new camera cuts, no white-screen flashes, no sparks connected to UI.

The reward still requires ownership of all regular celebrations. It never
counts towards its own unlock and is not in packs or the shop. The guard
checks the unique keys, rather than number of owned items, and awards once.

Studio acceptance: use an actual home and away scorer with different
custom crests and kits. Keep them head-to-boots in frame on phone, in replay
and when skipping the effect. Verify all effects finish on return to play;
do not hold kickoff or affect scoring. In reduced effects, retain the
player's movement with two soft glints and a low gold ring only. No art
upload, animation code or Roblox Studio testing was run in this PR.
