# A shorter first match: the plan (30 Dec 2026)

**Step A is written (30 Dec, for version 300). DON'T BUILD B AND C YET.** They wait for Mark's go, after the Funnel from his advert is in (31 Dec or later).
Build them if a lot of people reach "Kicked off first match" and don't reach "Finished first match".

Why: Mark watched a stranger make their club, kick off, and leave half way through the first match. One person, so not proof.

## What it's like now (measured offline, 30 Dec)
16 pretend first matches on each timing, flat view, every card answered after about 1 second (a real person is slower;
the PC's first match as a stranger took about 3 minutes in 3D):

| | kick off to full time | first thing to press |
|---|---|---|
| now (MATCH_PACE.FIRST) | 109 to 182 s, about 144 | 3 to 26 s; 15 s or more in 4 of 16 |
| the same match on the SHORT timings | 52 to 130 s, about 99 | 3 to 13 s |

**The first match is the slowest one in the game.** MATCH_PACE.FIRST (StickerBook) was copied from NORMAL on 23 Dec. When SHORT
came in on 29 Dec, FIRST only got its `short = true` (what's left out), not its quicker lines, goals, cuts and half time.

## Step A: the quick win (small, looks only): WRITTEN, not seen in Studio. Measured the same way: 144 s down to 99
- MATCH_PACE.FIRST = SHORT's timings, but keep the long waits for the player: choice 25, and your shot and save as they are.
  Half time 8 s (and 3 more for the coach's picture), not 20. FIRSTFULL stays as it is. About 45 s off, no result changed.

## Step B: something to do straight away
- Only in the very first match (`live.first`, StickerServer kickOff): the first moment is YOUR SHOT, in the first 3 match minutes,
  about 10 s after kick off. A real shot, judged as usual: it can miss.
- Then one save or one quick choice before half time, and the second shot after it (FIRST_STOPS has 2, 1 and 1; what's new is
  that they're spread out and the first comes early). A flag on the match for MatchEngine, off for every other match.
- One short line on the first shot: "Tap where you want it, then press SHOOT."

## Step C: about a minute in all
- After A and B, measure again. If it's still over about 75 s with quick answers: no half-time stop in the first match, and only
  goals and your own moments shown. Everything else goes in Key Moments, as SHORT does now.
- Full time goes straight to the free pack, as now.

## What stays the same
- The score is still played for real: no fixed win. Pay, XP, league points and the free pack as now.
- No countdown, no pressure. Second match onwards untouched. No weather. SKIP and FULL still there.
- Leaving still counts as a defeat; look at whether that should be so in the very first match (coming back to a 3-0 defeat is a
  poor welcome). Mark's rule, so ask him first.

## To know more next time
- A custom event when someone leaves during their first match: the match minute, and whether a card was waiting for them. Nothing
  about who they are. Don't change the five Funnel steps: the numbers before and after wouldn't match.

## Checks
- Offline: 16+ first matches with the same clock: the length, when the first card comes, always a shot first; second matches
  the same as before; the result odds not moved by more than chance; every suite.
- Studio: a brand-new save on the phone simulator, three first matches, timed.
- Live: the share of players getting from "Kicked off" to "Finished", before and after.
