# FCG League · Second critical review for Claude
29 December 2026 · [Original review, 22 December](FCG-REVIEW-FOR-CLAUDE.md) · [Reviewed revision](https://github.com/markmarley82-cpu/Football-sticker-game/tree/c2cbdc2fc07b6bf06f43fa4159e1d581fde3afea) · [Testing notes](JOBS.md)

**7/10, up from 5.5/10. Start controlled public testing. Hold substantial advertising spend until we know where new players stop and whether they return.**

This review uses the same nine criteria as the original. Overall scores are rounded design judgements. I assessed source, repository screenshots and Claude’s testing records. I did not run Roblox Studio, test physical devices or measure live retention. The 29 December abandonment and bug fixes were awaiting Studio verification. Confirm the published version before attributing behaviour to it.

The biggest improvement is the opening sequence. A player can now open a pack, see who improves the team and play a competitive fixture. The biggest remaining uncertainties are phone usability, progression after the welcome rewards, and save reliability. Slow feature expansion while testing these.

## Scorecard

| Area | 22 Dec | 29 Dec | Assessment |
| --- | ---: | ---: | --- |
| First five minutes | 4 | **8** | The pack comes first, club creation is simpler and the shorter first match counts in the league. The next two welcome packs arrive after matches even on losses. A scripted Studio run reached kick-off in 11–12 seconds and finished in 62 seconds with skipping. Measure unaided children separately. |
| Matches | 6 | **7** | Team talks, interactive decisions, referee incidents, shootouts and celebrations give matches personality. Frequent interruptions could break the rhythm. Players should be able to explain the result and identify one change for next time. |
| Collecting | 7 | **8** | Parody players, card treatments and personal footballers stand out. The pack result identifies an upgrade and offers a one-tap substitution. Keep ordinary favourites useful before adding rarity tiers. |
| Economy | 5 | **6** | Missions, guarantees and duplicate sales help. Pack prices remain 150, 400, 1,000, 2,500 and 6,000 coins. The Classic estimate of 6–12 hours is a developer estimate. Fair purchases can coexist with a frustrating grind. Measure time to a useful signing after welcome rewards. |
| Mobile experience | 4 | **6** | The next fixture stands out and visual match choices are clearer. Trade controls still look crowded. Phone-sized Studio screenshots leave real touch accuracy and performance unverified. |
| Stadium and world | 5 | **7** | Street supporters, custom grounds, league displays, trophy celebrations, Hall of Fame and server competitions help the town feel inhabited. Check whether players voluntarily visit other grounds and watch games. |
| Trading | 6 | **7** | Value checks, coin adjustments, duplicate offers, confirmations and trade history protect players. Fixed values can make exchanges mechanical. Finding a partner in a quiet server remains a concern. Test wanted cards or wishlists. |
| Retention | 5 | **7** | Missions, promotions, career records, achievements and stadium improvements give clubs a history. Watch for personal ambitions such as winning promotion with a favourite striker. Day-one and day-seven return rates are unknown. |
| Technical foundation | 4 | **6** | Regression coverage, documented Studio runs and save fixes are encouraging. StickerBook grew from over 12,000 lines to roughly 18,600. StickerServer, FootballData and MatchEngine are roughly 4,600, 4,100 and 2,200 lines. This raises maintenance risk. File size alone cannot establish lag. |

## Recommended work in priority order

These are recommendations for discussion with Mark. The targets are design goals. Record observed failures and the build tested before making changes.

1. **Physical phones and tablets · target 8/10.** From a fresh save, find a fixture, change the squad, open packs and complete a two-player trade. Check card backs, trade controls and crowded match screens. Record device, wrong taps, help requested and stalls.
2. **Economy · 8/10.** Follow several careers beyond the free packs. Compare wins, draws, losses and duplicate-heavy runs. Log net coins per hour, resale value and time between useful upgrades before adjusting prices.
3. **Saving and reconnecting · 8/10.** Verify solo and two-player departures, including leaving during a shot. Rejoin and check the table, opponent result and one-time notice. Test a server shutdown separately so a forced closure does not give a player a defeat. Follow the open checks in JOBS.md.
4. **Tactical feedback and pacing · 8.5/10.** Count interruptions and time spent watching play. Ask players why they won or lost. Explain decisions with actual match events and check whether players change tactics next time.
5. **Trading · 8/10.** Observe two unfamiliar players finding a wanted card, balancing an offer and confirming it. Simplify the steps that cause mistakes. Trial a wishlist while keeping safeguards.
6. **First session · 9/10.** Observe unfamiliar children playing without help. Retain the original trial targets of a first pack within 15 seconds and competitive kick-off within 90 seconds. Check a skipped tutorial, a loss and a returning save. Verify rewards and league position.
7. **Retention · 8/10.** Record voluntary second matches, exit points, stadium visits and day-one and day-seven returns. Ask which footballer they remember and what they want to do next.
8. **Maintainability.** Extract one screen at a time from StickerBook with regression checks before and after each move. Keep refactoring separate from gameplay changes.

## Artwork and marketing

These additional design judgements do not affect the nine-category score.

| Area | Score out of 10 |
| --- | ---: |
| Branding | 8.5 |
| Card artwork | 8.5 |
| Menu presentation | 7.5 |
| Visual consistency | 7 |
| Marketing potential | 8 |
| Originality of personality | 8 |

Lead with **NO PAY TO WIN** alongside real gameplay footage. Mark confirmed purchases confer no competitive advantage. Keep that promise as the shop changes. Parody clubs, colourful cards and comic football moments make the game recognisable.

The game is ready for small groups of genuine players. Prioritise the points where they get stuck, stop playing or choose another match before expanding the campaign.
