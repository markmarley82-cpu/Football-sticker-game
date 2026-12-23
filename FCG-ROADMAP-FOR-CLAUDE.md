# FCG League · From 7/10 towards 9/10

23 December 2026 · Planning reference for Claude and Mark · [Earlier review](FCG-REVIEW-FOR-CLAUDE.md) · [Builder log](JOBS.md) · [Playtest sheet](docs/PLAYTEST-SHEET.md)

**Mark is already working on some fixes.** He hasn't specified which ones. Keep current work in place. This document adds no automatic jobs and gives no publishing instructions. Before taking up an item, compare the current job log, commits, open branches and local Studio changes. Record who owns overlapping work and link existing proof. If a fix already exists, test the remaining gap instead of rebuilding it.

The 7/10 is a provisional review of source and recorded Studio evidence. The phase scores are ambitions. Reassess them from real player behaviour, device tests and regressions.

## Where to start

- The tutorial already points to a league fixture. Time the journey on a fresh account before changing it. Keep the pack-to-team recommendations, result explanations and career tracking.
- The [23 December log](JOBS.md) records movement, highlights, keepers, set pieces and celebration changes with 29/29 test files passing at that point. Reproduce the reported booking close-up persisting into a tactical choice and the partially obscured kick-off ball on the latest build. Check [match captures](docs/qa/match-movement/).
- Verify live persistence early. Check coins, team and cards before and after one normal match or pack, leave and rejoin within 30 seconds. Use an authorised test account. Keep real saves intact. Distinguish GitHub, Studio and published versions.
- Start with a baseline using the playtest sheet. Prioritise save loss, broken trades and blocked controls over optional presentation work.

## 1. First five minutes · 7.4

Offer Quick Start alongside full club creation, with editable defaults. Aim for a first pack within 15 seconds and competitive kick-off within 90 seconds of gaining control. Log loading time separately. Highlight the best pull and show who it replaces. Remove interruptions. Celebrate the first win and give a clear next objective after any result.

**Proof** — Time both routes. Test fresh, skipped and returning sessions. Confirm the fixture counts, rewards match the result and the squad survives rejoining.

## 2. Matches · 7.9

Fix obstructed views and sliding first. Check acceleration, stops, turns, goalkeeper dives and recovery, headings, tackles and shots. Match commentary to visible action. Add varied celebrations and optional, skippable goal replays where useful.

Trial stadium introductions, animated line-ups, a clearer scoreboard, substitution graphics, injury-time cues, half-time highlights and full-time statistics. Give home and away fans distinct reactions to chances, heavy defeats, promotions and finals. Use club colours on banners.

**Proof** — Capture kick-off, booking into choice, save, goal and full time. Check fast mode, reduced motion, 2D, spectator view, substitutions and skipping during cuts. Confirm presentation changes preserve the match result.

## 3. Mobile · 8.2

Cover every screen on small and large phones, tablets and PC. Set readable text and touch sizes, simplify crowded panels, standardise back navigation and button feedback, and prevent notification overlap. Prioritise trading and card-back proportions throughout the pack reveal.

**Proof** — Record device, aspect ratio and screenshots. Have a newcomer change the squad, find a fixture, open a pack and complete a trade unaided. Separate real hardware results from Studio emulation.

## 4. Club identity · 8.5

Audit existing careers and Hall of Fame first. Fill meaningful gaps in appearances, hat-tricks, captaincy, fan favourites, player of the season and club legends. Preserve trophies, results, promotions, record wins and defeats, rivalries and an all-time XI. Explore transfer reactions, headlines, derby pressure, relegation battles and end-of-season awards.

**Proof** — Follow one player through a milestone, season rollover and rejoin. Reconcile records with match results. Ask players which footballer or moment they remember.

## 5. Collecting and social play · 8.8

Differentiate rare and Classic reveals. Improve collection rewards, duplicate handling, wishlists, trade discovery and privacy-respecting friend matches for missing cards. Explore public trophy displays, spectating big matches and stadium upgrades that visibly matter. Measure actual earnings and time to a useful signing before changing prices. Preserve fair trades and no pay-to-win.

**Proof** — Compare new and established clubs across wins, draws and losses. Check duplicate-heavy packs, trade cancellation and disconnects. Verify both inventories.

## 6. Reliability and polish · 9.0

Run this work throughout. Extract match, trading, shop, collection and club screens from StickerBook incrementally, with regression checks after each. Test save recovery, rapid reconnects and simultaneous transactions in isolated test stores. Profile loading and frame times on lower-end devices. Audit missing art, audio, placeholders, unused code and obsolete assets before cleanup.

**Proof** — Run the current regression suite, document gaps and repeat independent playtests. Report observed failures, including any lost or duplicated items.

## Proposed acceptance targets

| Measure | Target |
|---|---:|
| First pack / competitive kick-off | ≤15 s / ≤90 s |
| New players finishing their first match | ≥85% |
| New players voluntarily starting a second match | ≥70% |
| New players returning on day 1 / day 7 | ≥35% / ≥15% |
| Low-end physical phone during matches | Stable 30 FPS or better |
| Confirmed save losses / critical UI overlaps | 0 / 0 |
| Automated regression suite | 100% pass |

Report counts, sample sizes, build and test dates. Use first-time players as the denominator for session measures and only cohorts old enough for each return window. A handful of observed sessions can reveal usability problems. Retention needs a larger cohort.

| Review category | Current | Goal |
|---|---:|---:|
| First five minutes | 6.5 | 9.5 |
| Matches | 8 | 9.5 |
| Collecting | 8 | 9.5 |
| Economy | 6.5 | 9 |
| Mobile | 6 | 9 |
| Stadium and world | 6.5 | 9 |
| Trading | 6.5 | 8.5 |
| Retention | 7 | 9 |
| Technical foundation | 4 | 8.5 |

## Coordination

Mark directs, playtests, approves and publishes. Claude handles implementation, integration and regression tests. ChatGPT supports artwork, interface design, audio and independent reviews. Mark's current assignments take priority.

Avoid additional currencies, rarity tiers and unnecessary menus. Define where artwork will appear before commissioning it. For each completed item record the owner, commit or Studio version, checks, counts, screenshots or clips, regressions and anything untested. Preserve existing functionality throughout.
