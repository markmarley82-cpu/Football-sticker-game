# Roblox image IDs for GPT's approved art pack

Uploaded 18 Dec 2026 from branch art/approved-fcg-pack (062f8e0) to Mark's account.

| File | Asset |
|---|---|
| tiles/tile-match.png | 114718944633445 |
| tiles/tile-packs.png | 108257200187673 |
| tiles/tile-ground.png | 79819899202414 |
| full-time/fulltime-win-desktop.png | 130182910622291 |
| full-time/fulltime-draw-desktop.png | 140306304592233 |
| full-time/fulltime-loss-desktop.png | 76218252845759 |
| full-time/fulltime-win-compact.png | 102567449345878 |
| full-time/fulltime-draw-compact.png | 111758795002214 |
| full-time/fulltime-loss-compact.png | 103224084519424 |
| headers/club.png | 139138321811159 |
| headers/squad.png | 138862912912675 |
| headers/tactics.png | 75424257421412 |
| headers/play.png | 125432683765688 |
| headers/match.png | 92568449329675 |
| headers/tour.png | 133380391303623 |
| headers/ground.png | 81203756506587 |
| headers/packs.png | 103997315750365 |
| headers/opening.png | 112829394767229 |
| headers/book.png | 74257211614743 |
| headers/album.png | 124312078681991 |
| headers/album-club.png | 97772345445500 |
| headers/season.png | 121626931737851 |
| headers/design.png | 103418582191873 |
| headers/kits.png | 118656030415433 |
| headers/badges.png | 97903561230948 |
| headers/trades.png | 137918293908566 |
| pack-reveal/stage-standard.png | 127257135579017 |
| pack-reveal/stage-shiny.png | 104588239240682 |
| pack-reveal/burst-standard.png | 136677449016914 |
| pack-reveal/burst-shiny.png | 113008089862823 |
| pack-reveal/pedestal.png | 99620091493287 |
| pack-reveal/wrapper-open.png | 73509995727883 |
| pack-reveal/wrapper-tear-strip.png | 130204121968994 |
| scoreboard/FCG-Scoreboard-Face.png | 92835866378348 |
| controls/button-focus.png | 91007892408633 |
| controls/button-nav-default.png | 111763534618294 |
| controls/button-nav-hover.png | 105408490192390 |
| controls/button-nav-pressed.png | 72035423606000 |
| controls/button-nav-selected.png | 129263747286526 |
| controls/button-primary-default.png | 110215761846034 |
| controls/button-primary-hover.png | 111468547270777 |
| controls/button-primary-pressed.png | 73179387541125 |
| controls/button-primary-disabled.png | 114093403447244 |
| controls/button-secondary-default.png | 127852796957035 |
| controls/button-secondary-hover.png | 76866602510651 |
| controls/button-secondary-pressed.png | 93383976060122 |
| controls/button-secondary-disabled.png | 105937609485271 |
| controls/button-utility-default.png | 81964025113595 |
| controls/button-utility-hover.png | 75992907581106 |
| controls/button-utility-pressed.png | 72611638963918 |
| controls/button-utility-disabled.png | 116283505305523 |
| controls/surface-header-teal.png | 131585409878013 |
| controls/surface-pack-chip-violet.png | 109133424380106 |
| controls/surface-panel-navy.png | 85101224625572 |

## Goal celebrations (uploaded 18 Dec 2026)
Header celebrations-header 119489306979031. The 36 card ids are in src/Celebrations.lua (image=).
Locked cards are not uploaded: the screen greys the normal card.

## Legendary Pack (GPT's art/legendary-pack-wrapper, uploaded 18 Dec 2026)
Files in assets/ui/pack-reveal/legendary (see its README).
| File | Asset id | Used in StickerBook |
|---|---|---|
| legendary-pack.png (512x768 sealed pack) | 105345774100506 | LEGEND_PACK_IMAGE, PACKS screen beside the normal pack |
| legendary-wrapper-open.png (reveal wrapper, top 121 rows clear) | 107885270939143 | PACK_ART.legendWrapper, revealPack when legend |
| legendary-tear-strip.png (512x121 seal) | 127910728337275 | PACK_ART.legendStrip, revealPack when legend |

## Wired 19 Dec 2026 (branch art-wire; all ids in docs/art/import-19dec-ids.csv)
| Picture | Asset id | Where |
|---|---|---|
| round10 matchday-pack (teal, FCG logo) | 123417567634732 | StickerBook PACK_IMAGE: MATCHDAY column on PACKS |
| round10 matchday-wrapper-open | 137256089982480 | PACK_ART.wrapper: OPENING stage + PackShow (in the world) |
| round10 matchday-tear-strip | 75991949022268 | PACK_ART.strip: same |
| silver-pack / silver-wrapper-open / silver-tear-strip | 127128338857337 / 106623115101352 / 138320757081195 | SILVER_PACK_IMAGE, PACK_ART.silverWrapper / silverStrip (tint off) |
| gold-pack / gold-wrapper-open / gold-tear-strip | 139652041644763 / 72278335715245 / 70532750555970 | GOLD_PACK_IMAGE, PACK_ART.goldWrapper / goldStrip (tint off) |
| ach_<id> (49 medals, 256x256) | see csv | Achievements.IMAGES[id] -> AchUI.badge (screen tiles, pop-up card) |
| headers: achievements, missions, market, shop, odds, yourplayer, looks | 81905336763499, 98692150191574, 79413009221383, 94275605204027, 120306115211792, 83985576149503, 74676582257279 | HEADER_ART.ACHIEVEMENTS / MISSIONS / MARKET (+TRADES) / SHOP / ODDS / YOURPLAYER / LOOKS (title()) |
| ground-upgrades stands-1..4, lights-1..2, screen-1, shop-1..2 | see csv | screens.GROUND `preview` table: next level's picture on each upgrade row |
| round7 shop_gold-kit-colours, shop_pitch-patterns, shop_goal-fireworks | 110418538185713, 88889970030123, 102199671798990 | Robux SHOP pass rows (computer only) |
| round7 shop_goal-frame / shop_goal-burst | 81467814879963 / 90953534502430 | flat-view goal card, your goal |
| round7 shop_their-goal-frame / shop_their-goal-burst | 70810883263398 / 127889412841660 | flat-view goal card, their goal |
| round10 chant-screen woolves / glentoe-ran / manchester-kitty | 114467540166058 / 80547273154720 / 78022651008489 | StadiumBuilder.CHANT_SCREENS only (TODO: no per-club chant hook yet) |
Not wired (no screen for them yet): round7 shop_celebration-bundle, shop_stands/floodlights/big-screen/tea-hut-club-shop
(the GROUND rows use the round 10 previews), the six mascot shop icons and mascots_cards_* (Looks Shop / mascot picker),
shop_chant-cloth / chant-led, shop_wave-pose (a pose reference, not a picture to show).
