# Compact live-match layout on phones

Fixes the crowded landscape phone match display. Desktop and the Kit Designer
remain separate. No score, match engine, controls/action availability, save,
timeout or server changes.

- Collapsed match screen: a one-row scoreboard, one line of immediate commentary,
  and almost the full width for either the tactics pitch or 3D view.
- One **Match Controls** button opens a drawer with Normal, Fast, Skip, 3D/Flat,
  Subs, stats, key moments and the explanatory commentary line. An injury or
  tired-player alert also appears on the collapsed button.
- Kickoff, half-time and the substitution panel still show their normal
  Continue button. The drawer closes and stays hidden over required prompts
  and during the existing shoot/dive interaction. It stays closed afterwards.
- Full time keeps Replay and Continue visible; the stats and feed remain in
  Match Details. No-goal matches don't add a Replay button.

## Offline checks (Luau 0.750)
- Full StickerBook compiled. Mocked callbacks checked initial state, drawer
  open/close, auto-hide/restoration for a required prompt, injury alert, full-time
  details and abandoned match. This did not exercise Roblox instances or input.
- Used the source scale formula for two landscape safe-area estimates:
  - 664 × 394: pitch **288 × 216 → 744 × 251** in UI coordinates, about 3.0× area.
  - 752 × 369: pitch **301 × 156 → 778 × 195**, about 3.2× area.
  - Match Controls & Continue buttons land at approximately 45 px high in
    both estimates. Existing minigame hit zones are not counted in that check.
- Verified code outside the MATCH route is byte-identical and the actual
  TakeShot call, 3D goal setup, keeper setup, half-time, Subs and replay hooks
  are still present. Counts and diagrams are not device proof.

## Studio / device QA still needed
On a small phone and a notched phone, in both landscape orientations:
1. Play a full match in flat and 3D. Check long club names, a double-digit
   score, clock 90+, one-line commentary and Match Controls at normal speed.
2. Open Match Controls while the pitch is live; use all five controls, including
   a sub mid-match. Ensure key-moment history scrolls and the sub alert is not lost.
3. Leave drawer open as kickoff, half-time or a shot/save triggers. Confirm the
   drawer closes, the active prompt remains usable and Back to Match restores play.
   Exercise shooting, keeper dive, timeout, skip and two-stage goal/power taps.
4. Full time with and without a goal: replay, details and return to Club/Season.
   Check an abandoned match exits without an empty drawer or a Replay action.
5. Confirm desktop layout remains the same, and note any controller or tablet
   follow-up under #11. No device passes claimed by this PR.
