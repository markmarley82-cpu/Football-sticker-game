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
## League art (ChatGPT's art/league-art-bundle, uploaded 19 Dec 2026; wired on branch league-art)
PNGs kept in assets/league-art (README there says how each must be used). Ids from docs/art/import-19dec-ids.csv
(rows round10/league-art_...). Prefix rbxassetid://.

| File | Asset id | Used in |
|---|---|---|
| missions/play-2.png | 98085420303796 | Missions.IMAGES["play-2"]: MISSIONS row picture + mission pop-up |
| missions/goals-3.png | 99455088112091 | Missions.IMAGES["goals-3"] |
| missions/open-pack.png | 74179300687055 | Missions.IMAGES["open-pack"] |
| missions/win.png | 78575321197429 | Missions.IMAGES["win"] |
| missions/clean-sheet.png | 77699568066944 | Missions.IMAGES["clean-sheet"] |
| missions/motm.png | 137772945452592 | Missions.IMAGES["motm"] |
| missions/good-call.png | 92903071807588 | Missions.IMAGES["good-call"] |
| missions/your-shot.png | 136354331283761 | Missions.IMAGES["your-shot"] |
| missions/your-save.png | 114457789930745 | Missions.IMAGES["your-save"] |
| missions/me-score.png | 112450018061402 | Missions.IMAGES["me-score"] |
| missions/celebrate.png | 105503834840923 | Missions.IMAGES["celebrate"] |
| missions/new-formation.png | 98450176177435 | Missions.IMAGES["new-formation"] |
| missions/market-buy.png | 81397846167389 | Missions.IMAGES["market-buy"] |
| missions/bonus.png | 122557799207537 | Missions.IMAGES.bonus: MISSIONS bonus row + ALL MISSIONS DONE! pop-up |
| login/day-1.png .. day-7.png | 126982041416982, 126210060995547, 125961074344221, 91037342693656, 74484438361447, 86889824623159, 75873273170403 | daily streak card (StreakEvent): today's day (info.slot) beside the TODAY line |
| match/yellow.png | 140227431849068 | match card pop-up (cardPopup), a booking |
| match/red.png | 106061610708270 | match card pop-up, sent off |
| match/suspended.png | 134719746398413 | TACTICS card ribbon SUSPENDED / BANNED (small icon, was the wee red card) |
| match/motm-frame.png | 107290225725404 | MAN OF THE MATCH panel: behind the real card (card in the central 500 x 730 of 640 x 960) |
| match/motm-award.png | 121666536856795 | MAN OF THE MATCH panel, top right (was the gold ★) |
| season/champions.png | 103268027766702 | SEASON (computer + phone) after the league ends: first place (any division) |
| season/promotion.png | 133617293831167 | SEASON: nextDivision < division (not first) |
| season/relegation.png | 103323924465596 | SEASON: nextDivision > division |
| trade/offer.png | 110068659393975 | MARKET > TRADE & SELL beside "Offering ..." (your spare on the board); face-to-face request card |
| trade/review.png | 125850699843080 | TRADE & SELL when someone asked to swap with your offer; trade window message line while HELD |
| trade/success.png | 97011945576575 | only after the server confirms: TRADE & SELL message "Trade complete."; trade window TRADE DONE! (FaceTradeEvent closed + done) |
| tutorial/01-welcome.png .. 08-finish.png | 108607103869841, 82165597032001, 113955000951986, 107288977162473, 71788029825293, 137008138374435, 93437122508167, 71556030620358 | HOW TO PLAY speech cards 1-8 (in place of the FCG logo) |
| chants/liverpuddle.png | 124237693296868 | screens.CHANT_ART["Liverpuddle"]: NOT shown yet (TODO: no big-screen chant picture hook) |
| chants/manchester-untied.png | 133009055276138 | screens.CHANT_ART["Manchester Untied"]: NOT shown yet (TODO) |

### For the Roblox game page (Mark sets these)
Not used in the game: set them on Creator Hub (experience icon and thumbnails). Promotional only: no reward or purchase offer.

| File | Asset id | For |
|---|---|---|
| listing/icon.png (512 x 512) | 79643992838537 | experience icon |
| listing/collect.png (1024 x 576) | 85289009325179 | thumbnail |
| listing/volley.png (1024 x 576) | 108389027805543 | thumbnail |

## Matchday and supporters (branch supporters-art, 19 Dec 2026)

ChatGPT's art/matchday-and-supporters (assets/matchday-supporters). Ids from docs/art/import-19dec-ids.csv. In code:
stands = Supporters.SHEETS / CLUB_ART (src/Supporters.lua); chants = Data.CHANT_ART; the rest = Data.MATCHDAY_ART[folder][name] (FootballData).

| Picture | Id |
|---|---|
| chants/arsenull.png | 133189442361925 |
| chants/aston-vanilla.png | 98096179466906 |
| chants/barcelonely.png | 105515176300401 |
| chants/bayern-munchies.png | 90388857792918 |
| chants/borussia-dortmunch.png | 122359261036286 |
| chants/celtick.png | 107746537072837 |
| chants/chelsea-buns.png | 106019216138487 |
| chants/cliftonvillains.png | 112303773059036 |
| chants/crustaders.png | 131085727773422 |
| chants/juventusk.png | 75599167257960 |
| chants/linfeeld.png | 108910753951068 |
| chants/newcastle-unitea.png | 91725120243798 |
| chants/not-so-real-madrid.png | 116616248084120 |
| chants/rangerz.png | 131869768067923 |
| chants/spurz.png | 109174871984067 |
| chants/west-ham-sandwich.png | 140011363451233 |
| controls/attack.png | 75561926927790 |
| controls/defend.png | 83308376648246 |
| controls/dive.png | 85939475238038 |
| controls/fast.png | 116996725890684 |
| controls/high-left.png | 133990929384332 |
| controls/high-middle.png | 118897744946265 |
| controls/high-right.png | 97858656366555 |
| controls/low-left.png | 87538398364516 |
| controls/low-middle.png | 109564555032083 |
| controls/low-right.png | 107823677251907 |
| controls/neutral.png | 140316233338153 |
| controls/normal.png | 102120027179716 |
| controls/shoot.png | 76546261712220 |
| controls/skip.png | 112823456820092 |
| controls/tactics.png | 86810299949058 |
| controls/view-3d.png | 79924953017487 |
| derby/clubs.png | 73493068528487 |
| derby/day.png | 118792905679949 |
| derby/versus.png | 103088565686117 |
| health/bag.png | 133563457659118 |
| health/exhausted.png | 99098223587590 |
| health/fresh.png | 109734893705776 |
| health/injury.png | 92442675040383 |
| health/recovered.png | 84609759470962 |
| health/tired.png | 78558210767503 |
| market/refresh.png | 131129283529417 |
| market/sell.png | 131926703075927 |
| market/sign.png | 115183675213923 |
| market/spares.png | 112532931058261 |
| penalty/goal.png | 81708292569395 |
| penalty/miss.png | 125806046258905 |
| penalty/saved.png | 104767262931711 |
| penalty/spot.png | 99569724692786 |
| roles/CB.png | 103432124207760 |
| roles/CM.png | 102028691089164 |
| roles/GK.png | 74826611237537 |
| roles/LB.png | 100747026142264 |
| roles/LM.png | 105063352013927 |
| roles/LW.png | 104502150938248 |
| roles/RB.png | 132326528955475 |
| roles/RM.png | 129861918666412 |
| roles/RW.png | 138203922593899 |
| roles/ST.png | 114879961407039 |
| roles/wrong.png | 106567921121387 |
| stands/stand-1.png | 110800853683701 |
| stands/stand-2.png | 125328258417776 |
| stands/stand-3.png | 104135847585528 |
| stands/stand-4.png | 112125032113986 |
| stands/stand-5.png | 127813010719754 |
| stands/stand-6.png | 101511385029883 |
| subs/board.png | 71998452956031 |
| subs/off.png | 85022047696623 |
| subs/on.png | 118147249487837 |

## Round 20: half-time coach + team talk (uploaded 21 Dec 2026, Mark imported assets/ui/half-time-coach)
| File | Id |
|---|---|
| beats.png | 102490135021033 |
| chip-injury-cover.png | 95374701827774 |
| chip-out-of-position.png | 114187918290265 |
| chip-suspended.png | 72486923129256 |
| chip-tired-legs.png | 107637497371421 |
| manager-approval-backdrop.png | 75985704118461 |
| manager-tactics-backdrop.png | 137186811787119 |
| marker-even.png | 111223864730847 |
| marker-strong.png | 101266883893727 |
| marker-weak.png | 133589312038634 |
| ring-best.png | 97466191182811 |
| ring-them.png | 91485988794714 |
| ring-you.png | 135143554326875 |
| style-attack.png | 79432192231764 |
| style-defend.png | 75618073016759 |
| style-neutral.png | 92898914345090 |
| zone-attack.png | 78389276333015 |
| zone-defence.png | 71289178125114 |
| zone-midfield.png | 82000657193973 |
Wired in StickerBook as screens.COACH_ART.

## Round 18: trophy party (uploaded 21 Dec 2026, Mark imported upload-party-classic)
| File | Id |
|---|---|
| champions.png | 80983152081737 |
| cup-winners.png | 132652445497428 |
| promoted.png | 127192719034978 |
| confetti.png | 83220225490797 |
| pink.png | 89842081772491 |
| yellow.png | 130536555296136 |
| rose.png | 121487274647539 |
| stadium-pc.jpg | 126804867902112 |
| stadium-phone.jpg | 97448859604183 |
| fx-burst.png | 114890344275740 |
| fx-fountain.png | 132603117945117 |
| fx-halo.png | 108108669777159 |
| fx-shine.png | 116403396469624 |
| fx-gold-sky.png | 123999549447358 |
| fx-blue-sky.png | 123042698826875 |
| fx-gold-streamers.png | 119621463414140 |
| fx-teal-streamers.png | 111000460785584 |
Wired in StickerBook as screens.TROPHY_PARTY_ART (the fx sheets: see JOBS).

## Round 19: Classic Pack (uploaded 21 Dec 2026)
| File | Id |
|---|---|
| classic-pack.png | 92913585837277 |
| classic-wrapper-open.png | 83681858781093 |
| classic-tear-strip.png | 86047664218877 |
| classics-badge.png | 133805400332001 |
Wired in StickerBook: TIER_LOOK.classic art, PACK_ART.classicWrapper / classicStrip. classics-badge not used yet.

## Coin toss (assets/ui/coin-toss, uploaded 21 Dec 2026, Mark imported upload-cointoss)
| File | Id |
|---|---|
| centre-circle.png | 86329724695545 |
| title.png | 106472330932109 |
| mystery.png | 117512390811259 |
| call-heads.png | 71521188554178 |
| call-tails.png | 140640891218668 |
| spin.png | 76346759413019 |
| landing.png | 81849539852695 |
| result-won.png | 85758443703513 |
| result-lost.png | 128769471790461 |
Wired in StickerBook coinToss (TOSS table).

## Mark's 21 Dec sounds (Pixabay, cut by tools/make_sounds_21dec.py, imported from upload-sounds-21dec)
| File | Id |
|---|---|
| fcg_whistle_short.ogg | 96366702563952 |
| fcg_whistle_kickoff.ogg | 112281143446357 |
| fcg_whistle_half.ogg | 123510251982587 |
| fcg_whistle_full.ogg | 102342590174388 |
| fcg_goal_roar2.ogg | 139057915577702 |
| fcg_crowd_poznan.ogg | 87314384589531 |
| fcg_crowd_gaelic.ogg | 133845699804259 |
| fcg_crowd_murmur.ogg | 78439947851697 |
| fcg_warmup.ogg | 98264883228606 |
Wired in MatchSounds (SOUNDS, CROWD_LOOPS).

## Trophy party chant (GPT PR #77, imported 21 Dec from upload-campeones)
| promotion-celebration-campeones.mp3 | 140336830116119 | MatchSounds.SOUNDS.party_campeones |

## Card types (GPT PR #79, imported by Mark 21 Dec; HEADER_ART._cards in StickerBook)

| File | Id |
|---|---|
| card-Common.png | 104882575558722 |
| card-Uncommon.png | 72330292886062 |
| card-Rare.png | 82087332406876 |
| card-Epic.png | 95999182424300 |
| card-Elite.png | 128198234337463 |
| card-Legend.png | 88685824437354 |
| card-Classic-Legend.png | 97258100281344 |
| card-Team-of-the-Week.png | 126844699483052 |
| card-Gold.png | 81242116511496 |
| card-Prospect.png | 93489243869266 |
| card-Academy-1.png | 93834725623632 |
| card-Academy-2.png | 138513667848315 |
| card-Academy-3.png | 131627401548635 |
| card-Academy-4.png | 108523130110063 |
| card-Player-Manager.png | 123946365729377 |
| card-Shiny.png | 106489164255638 |
| card-Shiny-Overlay.png | 125452131287690 |

## The 83 missing pictures (Data.ART, imported by Mark 24 Dec 2026 from upload-missing-art)

| art_<name>.png | id |
|---|---|
| act-icons | 99852847523275 |
| board-pie | 133931027983431 |
| board-shin | 131269948751299 |
| board-var | 77779945601552 |
| cabinet | 130650067195251 |
| chant-benficka | 121726720035151 |
| cl-winners | 122787838981101 |
| club-ready | 82017255563891 |
| comedy-1 | 130807438767326 |
| comedy-2 | 133950780413159 |
| comedy-3 | 101410911371754 |
| comedy-4 | 122536905430490 |
| comedy-5 | 125356067819944 |
| comedy-6 | 135486737770522 |
| derby-strip | 74855914309880 |
| derby-tunnel | 125020404471996 |
| drape-scallop | 94762625986645 |
| drape-stripe | 76497301988008 |
| fcg-sports | 139914819766411 |
| ground-1 | 139777147151571 |
| ground-2 | 133371862980689 |
| ground-3 | 137949039216845 |
| ground-4 | 97481237050728 |
| ground-5 | 97697601227983 |
| ground-6 | 136143185325132 |
| growth-fill | 114717064495637 |
| growth-track | 101341423644494 |
| hdr-credits | 118027286976133 |
| hdr-feedback | 106780342636158 |
| hdr-newclub | 136578049500255 |
| hdr-play | 88521850182492 |
| hdr-scout | 82835418753681 |
| hof-cleansheets | 107634465688746 |
| hof-frame | 102999121940421 |
| hof-games | 73149040745480 |
| hof-plaque | 71508143693701 |
| hof-scorer | 124557878798015 |
| hof-sign | 88963559874334 |
| hof-team | 80387418952841 |
| hof-trophies | 93543657093388 |
| hof-wins | 90060569113929 |
| home-desk | 82712215031062 |
| home-desk-tint | 93275920575141 |
| home-phone | 90456600953274 |
| home-phone-tint | 72251122958684 |
| hub-cups | 87713683785255 |
| hub-crossbar | 86313205847606 |
| hub-friendly | 84600788371087 |
| hub-tour | 140704180833379 |
| lion-tifo | 134744077936445 |
| name-club | 120868577447723 |
| notice-final | 88368226100623 |
| notice-kickoff | 123606594695680 |
| notice-news | 117007333555018 |
| notice-prize | 88551869072947 |
| notice-signup | 106144119518878 |
| notice-trade | 131274273181553 |
| paper-final | 124252389701313 |
| paper-howler | 93203057800944 |
| prospect | 95017563293619 |
| scout | 92214346507400 |
| season-complete | 117789442579402 |
| skin-green-1 | 87012161308154 |
| skin-green-2 | 137479376448838 |
| skin-green-3 | 103264672229353 |
| skin-mint-1 | 103082720020170 |
| skin-mint-2 | 79183568236472 |
| skin-mint-3 | 128397773856520 |
| skin-navy-1 | 116515281478938 |
| skin-navy-2 | 105720857304546 |
| skin-navy-3 | 122332135348819 |
| skin-petrol-1 | 80173397765169 |
| skin-petrol-2 | 91767147592892 |
| skin-petrol-3 | 113026001718939 |
| skin-red-1 | 107957046263046 |
| skin-red-2 | 97158715610207 |
| skin-red-3 | 90742468959433 |
| skin-slate-1 | 119024664732304 |
| skin-slate-2 | 74313474184317 |
| skin-slate-3 | 115599395802519 |
| stage-classic | 110484649498668 |
| stage-gold | 130512762907324 |
| stage-legend | 78895911755209 |
| stage-silver | 91112579440713 |

## Imported by Mark, 28 Dec 2026 (evening): the TO-IMPORT folder, all wired in

| Picture | Id |
|---|---|
| badge-crests-1 | 126094760300794 |
| badge-crests-2 | 100679978176777 |
| badge-crests-3 | 72703717842696 |
| badge-crests-4 | 124320459293398 |
| badge-crests-5 | 103099902504914 |
| badge-laurels | 82070354049787 |
| badge-ribbons | 87293854043429 |
| boots-cherry-new | 94074320006348 |
| boots-citrus-new | 102670515770281 |
| boots-cobalt-new | 79861593559449 |
| boots-glow-aqua-new | 99591629876201 |
| boots-glow-lime-new | 95615429791807 |
| boots-onyx-new | 106977931032356 |
| boots-orchid-new | 116123275026676 |
| boots-pearl-new | 116825950186357 |
| coin-toss-ref | 76509140529498 |
| comedy-5-new | 110988936203759 |
| fulltime-draw-compact | 71970643520555 |
| fulltime-draw-desktop | 137680126381594 |
| fulltime-loss-compact-dry | 104766641763320 |
| fulltime-loss-desktop-dry | 129919472783164 |
| fulltime-win-compact | 73494309400896 |
| fulltime-win-desktop | 136667061975838 |
| interview-desk | 124985802425357 |
| interview-phone | 117220667431629 |
| league-draw | 121943924049206 |
| league-head-to-head | 75309747434527 |
| league-loss | 85619630592896 |
| league-play | 102742179281870 |
| league-rank | 94824446587131 |
| league-rank-down | 72854334184358 |
| league-rank-up | 91016135439030 |
| league-row | 101132408610593 |
| league-row-alt | 76689435450403 |
| league-row-club | 101338437102865 |
| league-row-next | 137288405965602 |
| league-sheet | 108144365281610 |
| league-stadium-desktop | 86399681762744 |
| league-stadium-phone | 73951332830966 |
| league-win | 121661646882799 |
| match-events | 124440270544689 |
| match-market-icons | 119158478442788 |
| offside | 102093080803225 |
| referees | 81630713395341 |
| trade-desk | 86803193367081 |
| trophy-room-desk | 72439874774305 |
| trophy-room-phone | 131421632063147 |
