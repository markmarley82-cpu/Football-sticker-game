# FCG League · Third critical review · Build 294
29 December 2026 · [Source tested](https://github.com/markmarley82-cpu/Football-sticker-game/tree/bbd5e9fb8b22957609850c5996425354669a2c90) · [Previous review](FCG-REVIEW-FOR-CLAUDE-2026-12-29.md) · [Bug report and reproduction steps](FCG-294-Bugs.md)

**7/10. Fix the Market before promoting trading.** Matches and mobile navigation improved. Two reproduced Market bugs and uncertainty about progression keep the overall judgement at 7. The original score on 22 December was 5.5.

## Same nine criteria

| Area | Original | Previous | 294 | Evidence and judgement |
| --- | ---: | ---: | ---: | --- |
| First five minutes | 4 | 8 | 8 | In six simulated starts the test reported the pack seen at 6 seconds, kick-off at 19 seconds and match completion at 218 seconds, with a maximum of 268. All six were wins. The script assumed three seconds per tap and no manual shots. Try a two-to-three-minute opener and watch whether children choose another match. |
| Matches | 6 | 7 | 8 | Following the coach's tactical tip produced a mean second-half goal difference of +0.29 across 1,526 simulated cases. Picking the disadvantaged style produced −0.25 across 1,436. Interactive shooting, saves, substitutions and penalties add depth. Test interruption frequency with real players. |
| Collecting | 7 | 8 | 8 | Parody players, shimmers and one-tap substitutions give the collection character. One evolving account received immediate team recommendations in 53 of 400 normal packs. This 13.3% figure cannot predict a beginner's odds. Give reserves and duplicates lasting value. |
| Economy | 5 | 6 | 6.5 | Increased division rewards help. High-tier packs still risk long stretches without a useful signing. Measure real earnings and time to improvement before changing prices. |
| Mobile experience | 4 | 6 | 7 | Champions League navigation and applying a free pitch design passed at 844×390, 667×375 and 568×320 in mocks. Check physical touch accuracy, readability, heat and frame rate on devices. |
| Stadium and world | 5 | 7 | 7 | One full ground had 3,652 parts including 2,194 supporter parts. Distance optimisation hid 1,474. Measure performance on phones and voluntary visits to other grounds. |
| Trading | 6 | 7 | 5 | Direct trading passed 10,943 checks. Separate Market probes reproduced a sale of a reserved card, blocked requests and a prospect remaining listed after selection in the XI. Both builds 292 and 294 were affected. No invalid swap completed. |
| Retention | 5 | 7 | 7 | Promotions, careers, missions, competitions, achievements and stadium development offer reasons to return. Review the onboarding funnel alongside real return rates. |
| Technical foundation | 4 | 6 | 6.5 | Save compatibility is encouraging. Large scripts and uncovered edge cases remain maintenance risks. Split one screen at a time with regression coverage. |

## Economy

| Pack | Price | Simulated resale if all are spares | Recovery |
| --- | ---: | ---: | ---: |
| Matchday | 150 | 73 | 49% |
| Silver | 400 | 192 | 48% |
| Gold | 1,000 | 338 | 34% |
| Legendary | 2,500 | 556 | 22% |
| Classic | 6,000 | 812 | 14% |

Investigate guaranteed progress after repeated disappointing high-tier packs. Preserve the no-pay-to-win approach.

## Test scope

All 41 scripts compiled. All 38 standard suites plus cup and trade-screen tests passed. The checks included 28,093 for abandonment, 894 for match rewards, 9,168 for coaching and over 12.5 million for pack levels. All 24 simulated managers survived save migration from 292 to 294 and back. Extended movement results were partial. Testing used Luau with mocked Roblox services. Live servers, persistent production saves, purchases and physical phones remain unverified.

## Proposed beta targets

Measure first-match completion (75%), voluntary second matches (60%), next-day returns (25%), seven-day returns (10%) and average sessions (15 minutes). These are project goals, not observed results or industry benchmarks.

## Commercial assessment

Separate scores out of ten: concept 8.5, branding 8.5, promotional artwork 8, football personality 8.5, feature depth 9, accessibility 7, monetisation philosophy 9, demonstrated replayability 6 and release confidence 6.5.

## Recommended order

1. Fix both Market bugs and add regression cases for mixed plain and shiny collections, pending requests and lineup changes.
2. Stress-test phones and tablets with full grounds.
3. Measure real player drop-off and returns.
4. Improve value after disappointing premium-tier packs.
5. Refine match pacing through observed play.
6. Verify multiplayer disconnects, shutdowns, reconnects and persistence in Roblox.
7. Separate oversized scripts incrementally.
8. Record a trailer from current gameplay.

Pause major features and run a small public beta once the critical checks pass. An 8.5 is a possible target after refinement. Higher confidence depends on evidence that players return.
