# FCG League: matchday and manager artwork handoff

These are the same 16 finished background exports from the art review. No game
files, current card or badge art, or existing approved menu strips are replaced.
Select the desktop or landscape phone plate using the existing layout decision.
Keep actual names, logos, crests, prices and controls in the foreground.

| Existing screen or phase | Plate stem |
| --- | --- |
| Fixture preview inside Play Match | matchday/FCG_Fixture |
| Existing kickoff UI, before the live pitch | matchday/FCG_Kickoff |
| Half-time team talk only | matchday/FCG_HalfTime |
| Full-time overlay, behind the existing result card | matchday/FCG_FullTime |
| Club or Season | manager/FCG_Menu_Club |
| Tactics | manager/FCG_Menu_Tactics |
| Ground or Tour outer menu, not the stadium viewport | manager/FCG_Menu_Ground |
| Pack shop, not Pack Opening | manager/FCG_Menu_Packs |

The complete route inventory is in manager/ROUTES.txt. Use the existing opaque
title strip for Tactics and opaque standings rows for Season. Images are
decorative and non-interactive. Keep existing solid-colour fallbacks. Do not
introduce a second kickoff, add wait time, or show plates during live play,
timed shots/saves, mid-match substitutions or replays.

## Verification and remaining work

- All 16 JPEGs decoded and matched intended sizes: 1600 × 900 and 1504 × 738.
- The JPEGs were extracted byte-for-byte from the two delivered ZIPs.
- These files have no Roblox asset IDs and are not wired in.
- On a private Studio build, check both landscape orientations on a notched
  phone, plus tablet and controller focus. Use a long custom name and crest.
  Check kickoff skip, half-time to second half, win/draw/loss, Replay,
  Continue, and a timed shot or save with no background layer visible.
