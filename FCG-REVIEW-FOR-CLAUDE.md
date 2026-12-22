# FCG League review for Claude · 22 December 2026

**5.5/10. Hold public release.** This is a source review and design judgement. No Roblox Studio session, device test or retention study was run. These are recommendations for discussion with Mark.

The game asks players to care about a club, a collection, a stadium and a market before it has shown them why one more match is worth playing. Pause expansion until unfamiliar players can get from a pack to a meaningful result and explain why they want another fixture.

## First problem to investigate

The [tutorial](src/StickerBook.lua#L11858-L11882) points new players at the first opponent on [PLAY](src/StickerBook.lua#L3704-L3800). That route starts a friendly. The [server](src/StickerServer.lua#L1899-L1960) awards gate money only, with no XP or league points. Club home already offers [Play Next Fixture](src/StickerBook.lua#L10131-L10146).

Guide a new manager through opening a pack, seeing how a signing affects the team and playing the next competitive fixture. Show the result in the table and explain the rewards. Keep friendlies clearly labelled and available.

Test on a fresh save, a skipped tutorial and a returning save. Check the actual match type, rewards, table and saved progress after rejoining. A loss should still explain what happened. Confirm friendlies still leave XP and league points unchanged.

## Assessment

| Area | Score | Criticism and recommendation |
| --- | --- | --- |
| First five minutes | 4/10 | The default route includes five club setup screens, personal player creation and a tour. Let players accept defaults and customise later. Trial targets are a first pack within 15 seconds and competitive kick-off within 90 seconds. |
| Matches | 6/10 | [Tactics](src/MatchEngine.lua#L311-L340), fitness and substitutions matter in the simulation. Test whether players notice. Show an exploitable weakness, offer a meaningful decision and explain its impact afterwards using actual match events. |
| Collecting | 7/10 | Parody footballers give the collection character. More rarity tiers risk making old favourites disposable. Explore complementary abilities, combinations and career records before increasing power. |
| Economy | 5/10 | [Three starting packs and an hourly free pack](src/StickerServer.lua#L13-L24) may hide a slow grind. [Prices](src/FootballData.lua#L2821-L2839) run from 150 through 400, 1,000 and 2,500 to 6,000 coins. The 6–12 hour Classic estimate is a developer estimate. Measure actual earnings, duplicate value and time to the next useful signing before changing prices. Consider milestones and targeted progress. |
| Mobile | 4/10 provisional | Test whether players can find a fixture, change the squad, open packs and complete a trade unaided. Check the card back during opening and trade controls on a small phone and tablet. Evaluate Home, Squad, Play, Cards and Club as the main destinations against the existing menu. |
| Stadium and world | 5/10 | Measure repeat visits. See whether spectators, trading and visible promotion celebrations give people reasons to return before adding more scenery. |
| Trading | 6/10 | [Fixed valuations and tier rules](src/TradeRules.lua) protect players but may make deals feel mechanical. Keep safeguards and test wishlists, duplicate discovery and trade history. |
| Retention | 5/10 | Give players a reason to remember their own club. Record promotion winners, decisive saves, rivalries and club records. Check whether players remember a footballer by name and choose a second match. |
| Technical foundation | 4/10 | StickerBook exceeds 12,000 lines. Both client and server contain comments about Luau local limits. Extract one screen at a time with regression checks. File size alone does not establish runtime lag. |

## Recommended order

1. Fix the first session and verify competitive progression.
2. Make tactical decisions and their consequences visible.
3. Simplify mobile navigation using observed failures.
4. Measure the economy across wins, draws, losses and duplicate-heavy packs.
5. Give players individual histories.
6. Make pack reveals explain what the pull changes.
7. Test the social value of stadium ownership.
8. Split oversized scripts incrementally.
9. Repeat independent playtests after changes.
10. Polish artwork once the main interactions are settled.

Start baseline testing before making changes. Record device, build, time to first pack and competitive match, wrong taps, help requested, rewards and whether the player voluntarily starts another match. Capture screenshots and report untested cases. Avoid adding currencies, pack tiers, extra menus and decorative locations while the main loop remains unproven.
