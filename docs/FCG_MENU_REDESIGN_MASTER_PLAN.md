# FCG — Menu redesign master report
Date: 2026-12-24 | Status: proposal for Mark's approval | Audience: Claude / development team

## Executive summary
The menus feel formulaic because repeated grids and generic panels obscure the distinct purposes of football management, collecting and club ownership. Preserve existing approved card artwork, club badges, kits, stadiums, parody teams and game systems. Explore three alternatives using identical player data before choosing a direction. Recommended hybrid: Headquarters for home/club development, Broadcast for competition, Collection for cards and trading. No pay-to-win additions. No production code changes authorized by this report.

## A. Football Broadcast
Professional football TV presentation: deep navy, electric blue, teal and yellow, angled panels, stadium lighting, bold score typography, dynamic club colours, animated wipes and an event-driven news ticker. Avoid copying real broadcaster branding.
Home wireframe:
```
FCG | HOME SQUAD LEAGUE MARKET | BALANCE
+------------------------+----------------+
| MATCHDAY LIVE          | LEAGUE TABLE   |
| Home badge VS Away     | Position/form  |
|      PLAY MATCH        | Promotion zone |
+------------------------+----------------+
| CLUB NEWS | TRANSFERS | PACK OF THE DAY |
+-----------------------------------------+
| NEWS TICKER                             |
```
Screen-by-screen:
- Home: next fixture hero with both badges, opponent, competition, kickoff action; league position, form and news secondary.
- Squad: televised starting XI, bench, player cards, position and fitness, selection and formation controls.
- League: table, promotion/relegation zones, recent form, competition tabs and club detail.
- Transfers: player comparisons, scouting reports, actual transfer headlines and clear transaction confirmation.
- Packs: reveal studio, rarity lighting, skip option and reward summary.
- Club: profile with custom badge, kit, stadium and achievements.
- Shop: merchandise storefront, cosmetic previews, transparent price and ownership.
- Match: scoreboard, commentary, event overlays, unobstructed pitch; consistent injury, red card, penalty and free-kick graphics.
- Results: score, stats, player ratings, rewards and next fixture.
- Promotion: trophy, confetti, crowd chant, final standings and continuation.
Signature features: Matchday Live adapts to finals and promotion deciders; news generated only from actual game events (signings, injuries, streaks, promotion); transfer deadline presentation only if supported by game rules; player of the week from real stats. No fabricated events.
Art estimate: 6 broadcast backgrounds, 8 score/match templates, 10 news graphics, 12 navigation icons, 6 competition headers, 12 event overlays, 6 trophy/promotion graphics = 60 proposed assets. Audit existing assets before producing duplicates.
Strength: football atmosphere and information clarity. Risk: crowded phone layout; collapse secondary statistics and ticker.

## B. Club Headquarters
Interactive isometric club grounds as the main menu. Use existing chunky low-poly stadium style and surrounding world. Club colours propagate to signs, flags and kits. Select facilities directly; never require walking to access menus.
Wireframe:
```
FCG | YOUR CLUB HQ | BALANCE
  TRAINING       STADIUM       CLUB SHOP
                  PLAY
  ACADEMY        CLUBHOUSE     TRANSFERS
HOME | SQUAD | MATCH | CARDS | MORE
```
Facilities and screen designs:
- Main stadium: next fixture, opponent badges, match history, ground upgrades.
- Training centre: formations, squad selection, tactics, fitness; dressing-room player cards.
- Manager office: tactical pitch board, team talks and formation controls.
- Clubhouse: large TV with league standings, news and fixtures.
- Card shop: physical pack displays and pack opening.
- Museum: sticker album, display cabinets, legends, completed sets, club history and trophy room.
- Kit workshop/club shop: mannequins, badge editor, kits, boots and cosmetic effects with live previews.
- Transfer office: player comparisons, contracts, offers, trading and history.
- Academy: reserved navigation location only if corresponding gameplay exists; otherwise hide.
- Promotion: street celebrations, flags, team bus, fans and trophy presentation.
Stadium progression proposal: Grassroots (small ground/basic clubhouse); Semi-professional (improved stands/floodlights/training); Professional (large stands/shop/busy streets); Elite (modern ground/museum/more fans); Legendary (flagship arena/trophies/championship atmosphere). Reflect sporting achievements, not Robux spending. Use existing progression rules or obtain approval before adding tiers.
Environmental details: supporters, team buses, flags, weather, evening floodlights, celebrations, increasing crowd density. Optional rotate/zoom; quick-access bar always available. Prefer existing world assets and a lightweight static fallback on low-end phones.
Art estimate: 8 facility buildings, 5 stadium models, 8 interiors, 24 props, 12 supporter variations, 10 celebration decorations, 10 navigation markers = 77 proposed assets.
Strength: distinctive identity, ownership and progression. Risk: rendering load and slower navigation; direct shortcuts and device-adaptive scene complexity.

## C. Ultimate Card Collection
Cards become the main visual attraction: layered player artwork, bold type, teal/yellow/navy accents, distinct rarity effects. Retain approved frames and actual rarity names; illustrative tiers Common, Rare, Epic, Elite, Legend, Classic Legend must be reconciled with current data.
Wireframe:
```
FCG | BUILD YOUR LEGACY | BALANCE
+----------------------+------------------+
| FEATURED CARD FAN    | NEXT FIXTURE     |
| Favourite players    | OPEN PACKS       |
|                      | COLLECTION %     |
+----------------------+------------------+
HOME | TEAM | COLLECTION | TRADE | CLUB
```
Screen designs:
- Home: featured player cards, collection progress, prominent next fixture.
- Squad: pitch-based card arrangement, position indicators, bench; chemistry only if already supported.
- Collection: digital sticker album, themed pages, missing silhouettes, completion progress and page-turn animation.
- Packs: physical pack carousel, distinct rarity reveal, skip and multi-pack summary; preserve pack odds and reward logic.
- Trading: large side-by-side cards, exact offer contents, clear confirmation and transaction status.
- League: club badges, captain cards and league position.
- Club: collectible profile card, favourite player showcase.
- Shop: live character preview for cosmetics; ownership and equipped state.
- Achievements: collectible achievement cards and completion rewards.
- Results: match ratings, standout player cards and earned reward reveal.
Signature features: living album, favourite-card showcase, enlarged card inspection/rotation, rarity-specific reveal sequences, classic legend vintage museum treatment, physical collectible reward presentation. Missing stickers encourage collection without forcing purchases.
Art estimate: 8 section backgrounds, 6 rarity backgrounds, 6 inspection environments, 10 album themes, 12 navigation graphics, 10 completion graphics, 12 achievement/reward frames = 64 proposed assets.
Strength: collecting identity and mobile-friendly card focus. Risk: football management becomes secondary; keep match action prominent.

## Shared design and engineering
- Common menu controller and data adapters; three selectable prototypes behind a development-only flag. Do not duplicate game logic, remote events, save schemas or purchases. Existing menu remains fallback. Use actual repository conventions after reading project instructions.
- PC: wide dashboard, hover, keyboard/mouse, optional detailed statistics. Tablet: touch layout using extra space. Phone: landscape-first compact layouts, safe-area handling, readable text, minimum proposed 44px touch targets, scrollable detail panels. Console: explicit gamepad focus graph, bumper navigation, back action and no hover-only controls.
- All primary destinations within two selections; consistent back behavior, preserve scroll/selection where appropriate; no forced animation or walking. Show loading, empty, error, disabled and confirmation states.
- Club identity inherited from actual player settings. Use existing FCG logo, consistent typography, contrast, spacing, icon language and card aspect ratios. Distinguish rarity with text/shape as well as colour; reduced motion; avoid excessive particles.
- Lazy-load assets, reuse textures, pool UI objects where appropriate, disconnect listeners and unload inactive screens; avoid full-screen 3D scenes on low-end devices.
- Clear Robux versus earned currency; no pay-to-win messaging or paid competitive advantage. Keep receipt processing and trade validation server-authoritative. Do not change economic rules.
- Art delivery: transparent assets where required, no baked dynamic text, responsive crops, consistent resolution, original files preserved. Confirm Roblox import dimensions and actual repo paths before export. Include contact sheet, asset manifest, intended screen, dimensions, transparency, and asset ID mapping after import.

## Comparative assessment (subjective, not tested)
| Criterion | Broadcast | HQ | Collection |
|---|---:|---:|---:|
| Visual identity | 9 | 10 | 9 |
| Football atmosphere | 10 | 10 | 8 |
| Collecting | 7 | 8 | 10 |
| Mobile usability | 9 | 7 | 9 |
| Originality | 8 | 10 | 8 |
| Ease of implementation | 8 | 5 | 9 |
| Expansion | 9 | 10 | 9 |

## Recommended hybrid
HQ: home, stadium, club development, customisation. Broadcast: fixtures, league, match, results, news, promotion. Collection: squad, packs, album, trading, rewards. Shared top/bottom navigation and transitions preserve orientation. Do not implement all 201 estimated assets automatically; counts overlap and existing art should be reused. Mark approves direction after comparable prototypes.

## Implementation roadmap (provisional effort, not commitments)
1. Audit existing menus, assets, navigation, game state and device issues (1–2 days).
2. Build three home-screen prototypes with same data and navigation (2–4 days).
3. Test phone/tablet/PC/console layouts and compare task completion (1–2 days).
4. Mark selects direction or hybrid (1 day).
5. Produce approved missing artwork and asset manifest (3–6 days).
6. Redesign individual screens incrementally (4–7 days).
7. Integrate animations, transitions and reduced motion (2–3 days).
8. Regression testing and optimisation (2–4 days).
One branch/PR per approved round; do not merge without review. Report changed files, commit SHA, screenshots and tests.

## Acceptance and bug regression checklist
- [ ] Three home prototypes shown at matching screen sizes, same data, both fixture badges and same primary tasks.
- [ ] Open match, squad, packs, album, trade and shop in at most two selections; back returns correctly.
- [ ] Test narrow phone, tablet, desktop and console with Roblox device emulator and real devices where available; no clipping, tiny buttons, unsafe areas or unreachable gamepad focus.
- [ ] Test pack opening, card-back scaling, skip, duplicate handling, persistence after rejoin.
- [ ] Test trades with disconnects, double-clicks, changed offers, invalid cards and insufficient inventory; no loss or duplication.
- [ ] Test Robux receipts, retry/idempotency, owned cosmetics, equipped effects and boots appearing correctly.
- [ ] Test formations, substitutions, results, league table, promotion, club colours and correct player kits.
- [ ] Test repeated menu open/close cycles for memory/listener growth; compare frame time, load time and memory to baseline on target devices.
- [ ] Test reduced motion, readable rarity labels, contrast, loading/error states and animation skip.
- [ ] Verify existing save data and game rules unchanged; no regressions in gameplay.
- [ ] Attach screenshots/video, test results, changed file list and commit hash; distinguish verified bugs from suspected issues.

## Limitations and approval
These are design proposals and schematic text previews, not finished artwork or verified source-code findings. Final image generation was unavailable at planning time. Current source code and runtime have not been audited successfully; proposed quantities, tiers, feature assumptions and schedules require verification. No game code or assets changed by this report. Claude should inspect the actual repository and present prototypes before implementing production redesign.
