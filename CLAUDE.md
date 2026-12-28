# Football Sticker Game: notes for Claude

Mark is making this Roblox game for his three sons. He's new to Roblox Studio and
wants Claude to do the building; he tests and gives notes.

**READ JOBS.md FIRST (19 Dec 2026).** Claude Code on Mark's PC is the builder. Mark's
instructions from his phone are added to JOBS.md. Check it at the start of every session,
after every job and every ~15 minutes while idle, and do the OPEN jobs straight away with
no questions. Only publishing and Roblox's upload Confirm box still wait for Mark.

## The game
- Rags to riches: you start as a wee club with a tiny ground and a squad of nobodies.
- Collect player stickers from packs, build your team from them, play other teams.
- Matches are Championship Manager style text commentary, decided by player stats,
  formations and some luck. Formations must matter (e.g. 3-3-4 can beat a 4-4-2).
- Your own stadium is your base (the backdrop). Upgrade it with coins over time.
- Multiplayer: walk up to other players' grounds and challenge them.
- A free pack for every hour played. Coins for playing, winning and goals buy packs.
- Rare shiny cards (about 1 in 10) for the kids to chase.

## Decisions so far
- Opponents are parody clubs (Not So Real Madrid, Barcelonely, Celtick...) based on
  the real current squads, with daft names. No real crests, kits copied, or faces.
- The player names his own club.
- 79 clubs, 1415 player stickers: 69 parody pro clubs with full squads (14 to 27 players,
  from the real Dec 2026 squads; see "More stars" below), plus 10 wee local underdogs (Linfeeld, Glentoe-Ran,
  Crustaders, Cliftonvillains, Larne-ing Curve, Coleraine-Coat, Ballymeanies, Portadoon,
  Glenavoid, Dungannon Swiftlets) whose players are completely made up. Keep local-club
  names neutral: nothing that hints at Belfast's sectarian divides.
- Extra players for an existing club go in MORE_PLAYERS; whole new clubs go in NEW_CLUBS.
  Never rename an existing club or player: the sticker key is "Club|Player", so a rename
  loses that sticker from everyone's save. Each real player sits at one club only.
- Avatars are blocky Roblox lads with a nod to the real player: skin tone, hair, beard,
  height. Nothing closer than that.
- Stats are kept simple: ATT, DEF, PAS (keepers have one rating).
- Look and feel: Championship Manager style manager window (navy panels, header with
  coins/packs/record, side menu: Club, Squad, Tactics, Play Match, Packs, Sticker Book)
  over a 3D world. Mark wants the 3D world kept (stadium base, walking about,
  multiplayer). Close the window to walk about; the MANAGER button reopens it.
  Sticker cards stay bright and cartoony: they're the treat.
- Two layouts in StickerBook: a 1280 x 660 board for computers and tablets, and a smaller
  phone board (about 760 x 390, bigger writing) when PHONE is true. Check both when
  changing a screen. Phones are held sideways.
- Card artwork: ChatGPT draws blank card frames (normal + rare); code overlays the
  avatar, name, stars and stats. Slot positions are in LAYOUT in StickerBook.

## Files
| File | Type | Goes in |
|---|---|---|
| src/FootballData.lua | ModuleScript, named exactly `FootballData` | ReplicatedStorage |
| src/MatchEngine.lua | ModuleScript, named exactly `MatchEngine` | ServerScriptService |
| src/StadiumBuilder.lua | ModuleScript, named exactly `StadiumBuilder` | ServerScriptService |
| src/StickerServer.lua | Script (packs, team, matches, coins, grounds, challenges, saving) | ServerScriptService |
| src/CardPlayer.lua | ModuleScript, named exactly `CardPlayer` | ReplicatedStorage |
| src/StickerBook.lua | LocalScript | StarterPlayer > StarterPlayerScripts |
| src/PackShow.lua | ModuleScript, named exactly `PackShow` (in-world pack opening) | ReplicatedStorage |
| src/TradeRules.lua | ModuleScript, named exactly `TradeRules` (fair-swap rules: server and client) | ReplicatedStorage |
| src/TradeServer.lua | ModuleScript, named exactly `TradeServer` (face-to-face trading) | ServerScriptService |
| (newer modules) | see README | |

## Working with Mark
- When he's giving notes (e.g. talking through a play test), just collect them. Don't
  start work until he's finished and says go.
- Never say something works without proof from the game (test output or screenshots,
  with how many checked). Say plainly what wasn't checked.
- Once a whole job is authorised, carry it through without asking for go at every step.
- Use the Roblox Studio MCP tools to put scripts in place, playtest, and read Output
  rather than asking him to copy and paste.

## Saving
Packs are opened on the server (StickerServer) and saved to the DataStore
`StickerBook_v1`, key `player_<UserId>`. A failed load means that session is not
saved, so a bad load can never wipe a good save. In Studio, saving needs
Game Settings > Security > Enable Studio Access to API Services.

## Team, matches and coins
- My Team: pick a formation and who plays where from your starting lads plus any
  stickers you own. Auto Pick chooses the best. Saved as 11 sticker keys (GK, DEF, MID, FWD order).
- Play Match: pick any club, watch it live: scoreboard with scorers, a pitch with dots and
  the ball, a picture of the player on the ball, a big caption saying what happened and why,
  key moments, half-time pause, Normal/Fast/Skip. Every goal gets a build-up (who won the
  ball, the pass, the beaten defender) and a celebration. Players move all the time
  and there are six kinds of attack, never the same twice running. MatchEngine writes the build-up
  (events carry who, against, why, step); it never changes the result. Flashes stay soft
  and under three a second. Coins: 10 for playing, +10 draw,
  +30 win, +5 a goal. 10s cooldown between matches. A pack costs 150 coins (was 100 until the
  player-market branch; see "Player market" for the earnings maths).
- All checked on the server; the client can't fake teams, matches or coins.

## Grounds and challenges
- 6 plots (two rows of three). Each player gets one on joining, their stadium is built
  from parts by StadiumBuilder, and they spawn there. Plot freed when they leave.
- Upgrades (saved): Stands 0-4, Floodlights 0-2, Big Screen 0-1, Tea Hut & Club Shop 0-2.
  Since 24 Dec 2026 the last one is BURGER VAN & CLUB SHOP (earns 10 / 25) and the stands earn too (5 / 10 / 20 / 30): coins at every
  home league or cup game, so both are coins only, never Robux (FAIR_PAY.stalls; live.homeFixture; Data.LOOKS.coinsOnly). The rest:
  Costs in StadiumBuilder.UPGRADES. Coins or Robux (looks-shop branch); no gate money any more
  (was +5 coins per home match for each stands, screen and shop level).
- StadiumBuilder was drawn by ChatGPT (branch stadium-art). Stands 0-4 go from wooden benches
  to a four-sided arena. Builder.build returns the model and a fill(rating) function.
- Crowd: seats fill by the picked eleven's average rating, less anyone out of position (14% at
  55, full at 90, never under 10%). Changing the team changes the crowd. Only for show: it
  doesn't change gate money and isn't saved. Cheering is done on each player's own screen.
- Big screen plays home matches and challenges live on the server's clock, then shows the last result.
- TOUR GROUNDS (on Play Match): a look at every club's ground, one at a time. Names and stand
  levels are in StadiumBuilder.VENUES, so a new club needs a line there. Screens use a copy of
  the builder that the server puts in ReplicatedStorage as GroundPreview.
- Club sign at the entrance shows club, manager and record. Its prompt says Manage on
  your own ground (opens the manager window) and Challenge on anyone else's.
- Challenge: your saved team v theirs at their ground. You're paid as normal (no gate
  money); they get +15 if they don't lose and a notice. Both records update.
- Club name for now is DisplayName + " FC" (display names are already filtered).

## Positions, styles and injuries (branch match-day-upgrades, built on classic-crests)
- Every player has a role as well as a line: GK, LB/CB/RB, LM/CM/RM, LW/ST/RW. Roles
  are worked out per club from its formation and stats (giveRoles in FootballData);
  set one by hand in ROLE_OVERRIDES ["Club|Player"]. Each formation slot has a role
  (Data.roleFor). The role next to his own in the same line (LM<->CM<->RM, LB<->CB<->RB,
  LW<->ST<->RW) = stats x0.90 (10% worse, amber on Tactics; job 4f); any other role (another line,
  or the far side: LM at RM) = x0.75 (Mark's 25%, red); keeper swaps x0.30. Data.roleFit
  (FootballData) and MatchEngine positionPenalty must agree (tests/playermanager.lua checks all 100 pairs).
- Playing style ATTACK / NEUTRAL / DEFEND, saved with the team (team.style). Attack
  beats Neutral, Neutral beats Defend, Defend beats Attack. Clubs: giants ATTACK,
  wee clubs DEFEND (club.style overrides). Wingers get a bonus against a side with no
  full back on that flank. Tuned so the right style moves wins from ~17% to ~30% in
  an even game, and a jumbled out-of-position team drops from ~22% to ~5%.
- Injuries: about 1 in 10 matches per team. He limps off (plays at 55% after), then
  misses 1-2 of your matches (profile.injuries, saved). Injured men in the saved team
  are covered at kick-off by the best fit bench player; the saved team isn't changed.
  The starting lads only take knocks. Challenge defenders can get injured too.
- Gold stars: fill every sticker on a club's page (ALBUM) to win GOLD|Club|Player, its
  best player +6, never in packs. Checked after packs, trades and on join.
- Selling spares: SELL 1 under a duplicate or SELL ALL SPARES. Always keeps one, plain
  copies go before shiny, the spare listed for a swap is kept. Gold/academy never sold.
- Match screen: one commentary line at a time, big and bold across the middle of the
  3D match, held long enough to read (READ_TIME). Team Talk before kick-off shows the
  tactics battle. Stats are one small line at the bottom.
- Tested in Studio on the consolidated branch (Dec 2026), see below.

## Half time and stamina (branch halftime-stamina, built on recovery/classic-crest-art)
- Matches are played a half at a time. PlayMatch kicks off and returns the first half
  (halfTime = true, bench list). At half time the Half Time panel lets you change style
  and make up to 3 subs (tap a man off, tap a bench man on); SecondHalf plays the rest
  and pays out. A match left at half time is finished as it stands when you kick off
  again, leave, or after HALF_TIME_LIMIT (180s). Challenges play straight through.
- Computer managers change at half time too: swap an injured man, ATTACK if losing,
  DEFEND if 2+ up (Engine.managerChanges).
- Stamina: profile.fitness (only tired men stored, 0-100, saved). A full match uses 25
  (x1.2 ATTACK, x0.8 DEFEND, by minutes played); back 3 a real minute (also offline)
  and +15 for each match sat out. Below 60% fit a player plays worse, down to 82% of
  himself at 0. Everyone fades after 60 minutes on the pitch (up to 15% by 90), so a
  half-time sub is fresh legs. Auto Pick rests tired men. Fitness shows on Squad
  (FIT column), Tactics and the half-time panel.

## Consolidated branch (Dec 2026)
- Branch `consolidated` holds everything: all of GPT's branches (stadium-identity,
  halftime-stamina, kit designer, crests, seasons, trades) plus Claude's match screen,
  phone layouts and card art. Main and the GPT branches are left as they were.
- Match screen: the flat pitch (with player pictures, captions and Key Moments) is the
  main view. A 3D button switches to GPT's MatchDay view and back (FLAT). Team Talk,
  half-time panel (style, subs), injuries and REPLAY GOAL work in both.
- On phones, ALBUM, SEASON, CLUB STUDIO (design, kits, badges) and TRADES (now MARKET, own phone layout) show the
  computer board shrunk to fit (DESK_ONLY in StickerBook); the rest have phone layouts.
- Checked in Studio: a full match (team talk, 3D view, half-time sub, injury, full
  time, replay), opening packs, sticker book, squad details, tactics, tour grounds and
  every menu button, with no errors in Output. Not checked: on a real phone, a
  challenge between two players, the badge and kit designers in depth, trades.

## Your shot (branch your-shot)
- Up to 3 times a match (no more than 2 before half time) one of your chances stops the
  match: in the 3D stadium your man lines up in front of goal. Tap one of six spots in the
  goal, then press SHOOT while the power bar is in the green. Only normal matches, not
  challenges.
- The server judges it (Engine.takeShot): too much power = over the bar, too little = an
  easy save. The keeper guesses a side (more often if you go the same way twice);
  wrong way = usually a goal, right way = top corners still sometimes go in. A better
  shooter gets a bigger green zone. Numbers at the top of MatchEngine (YOUR_SHOT...).
  In 200 test matches: about 1.7 shots a match, good aim scores about half the time.
- The match is played in steps: PlayMatch / TakeShot / SecondHalf each play on to the
  next stop (your shot, half time or full time). Skip, leaving, or waiting 30s lets the
  stats decide, as before. MatchDay.lineUp and MatchDay.kick act it out in 3D.

## Your save (branch your-save)
- Up to 3 times a match (2 before half time) one of their chances stops the match and you
  are the keeper, seeing their striker through your own eyes in the 3D stadium. The caption
  says where he's looking. Tap LEFT, MIDDLE or RIGHT when the side panel says NOW!
  (WAIT... before, QUICK! after). The dive is then shown from a TV camera at the side.
- Engine.takeShot with pendingShot.defend: aim = { col, timing = early/good/late }. The
  hint is true 80% of the time for an equal keeper (more for a better one). Diving early
  means he puts it the other way. Numbers at the top of MatchEngine (TELL_TRUE, SAVE_...).
  Over 300 test matches: follow the hint on NOW and 15% go in; not diving 26%; guessing
  49%; too early 59%. Not diving at all lets the stats decide.

## Subs any time (branch subs-any-time)
- The server plays 5 minutes ahead of the screen (MATCH_STEP). At each step the screen
  calls PlayOn, sending any changes made with the SUBS button (same shape as half time:
  style + subs). A sub picked at 24' comes on at 25' or so. Still 3 subs a match; a man
  taken off can't come back on.
- The team sheet now carries energy (Engine.energy: fitness, fading after 60 minutes,
  injuries), shown as LEGS % in the changes panel. Below 85% (or hurt) the SUBS button
  goes red and the caption says so: the worst man only, at most 3 warnings a match.
- Your shot / your save: the shooter and keeper are their sticker-card selves
  (CardPlayer.geometry) in poses stand, run, kick and save, put back to the plain
  match men afterwards (MatchDay dress / undressAll).
- Checked in Studio: a sub mid-match (on a minute later), half time, warnings, SKIP to
  full time with pay, card players at the shot line-up and in the TV-camera dive, no
  errors in Output. Not checked: a real phone (bar widths worked out, not seen).

## GPT's approved art (branch gpt-art)
- GPT's pack (art/approved-fcg-pack) is merged in: pictures and two Roblox models only.
  All 54 runtime PNGs are uploaded to Mark's account; ids in docs/art/roblox-asset-ids.md
  and as HEADER_ART / TILE_ART / FULL_TIME_ART at the top of StickerBook.
- Wired in: a coloured header bar behind every screen title (title() picks it from
  currentScreen; nine-slice so the icon end keeps its shape), three picture tiles on the
  Club home (Play Match, Packs, Your Ground; the whole tile is the button), and the
  full-time card (win/draw/loss art, both badges, score, verdict, coins; tap or 6s to clear).
- Checked in Studio: all 10 menu screens plus the album with no text under a header bar,
  the tiles, and a win at full time. Not checked: draw and loss cards (same code, other
  picture), phones.
- Pack opening (branch pack-stage): GPT's spotlit stage and pedestal, the real pack
  wrapper shakes and its strip tears off, then colour effects by card grade (gradeShow in
  revealPack): NEW a teal glow; SHINY violet beams + burst and the stage turns violet;
  special edition gold beams, burst, star explosion and a shake; LEGEND rainbow beams,
  one soft gold flash, a big star explosion and a bigger shake. Effects sit behind the
  cards (ZIndex -1) and inside the stage. Reduced motion: no spin, shake or growing.
  Labels sit on dark tags. Checked in Studio: all four grades (a test-only copy forcing
  grades by card position) and two real packs with no errors. Not checked: phones.
- Still to wire: the big-screen casing, dugouts, button skins.

## Your kit everywhere (branch player-kits)
- Your starting lads and academy cards wear the kit you designed in Club Studio (home, or
  the keeper kit for a GK) with your badge, not the old teal Data.MY_KIT: buildAvatar and
  the card frames use ourStrip(entry). Starters' stickers carry your club's name.
- The match ON THE BALL picture dresses whoever has the ball in today's strip for his side
  (home or away kit, keeper kits too), not the kit on his sticker.
- Note: Data.style({}) defaults to the same teal as MY_KIT, so a save with no design still
  looks teal. Checked in Studio with Mark's real kit design copied to the test save: the
  squad kit view, a starter's sticker, and home and away ON THE BALL pictures. No errors.

## Supporters and league TV (branch supporters-tv)
- From GPT's art/football-town-tv-supporters (the town/road part is NOT done yet).
- SINCE 24 DEC the fans and street people wear the players' sculpted shapes (PlayerShapes): Supporters.rounded and
  MatchdayStreets' Streets.rounded re-dress GPT's block data, CardPlayer.dressAs puts the mesh on. Names, roles, Seat and part
  sizes for isDetail are unchanged. Far grounds drop the meshes (StickerBook's ground watcher); a phone's match view rounds
  the front three rows only. Change a player's shape and the fans follow.
- Supporters: GPT's eight fan models turned into data (src/Supporters.lua, ModuleScript in
  ReplicatedStorage). StadiumBuilder builds them on each filled seat: full pose (Near) on the
  front two rows of the side stands, the 3-part Far look elsewhere. Home fans wear the club
  kit colours (some swapped), the away bay wears the away shirt. One fan in five cheers
  (Raised Scarf / Flag Waver); their parts are named Cheer... and carry a Seat attribute so
  goal bobbing moves each fan as one. No Supporters module = old block fans.
- League TV: src/LeagueTV.lua (ReplicatedStorage) holds GPT's casing; StickerServer builds
  it at LEAGUE_TV_SPOT (30, 0, 19), beside the spawn. StickerBook drawLeagueTV puts the
  player's own division table on both faces (viewer-local SurfaceGuis in PlayerGui,
  face picture rbxassetid://116448951314121), redrawn on every state update.
- Checked in Studio: both TV faces, your row highlighted with your badge; fans at stand
  level 1 and 4 (231 fans = 1444 parts, about double the old blocks), end stands, away
  bay, the 3D match view; 48 cheering fans all keep one seat. No errors.
- Not checked: a phone, two players seeing different tables, a goal cheer in person,
  promotion/relegation chips in divisions 1-2, the flag crest (left blank).
- The place needs saving in Studio (File > Save / Publish) so the two new modules stay.

## Phone check (branch phone-fixes, Dec 2026)
- Checked with Studio's Device Simulator as an iPhone 13 held sideways: all 10 menu
  screens, opening a pack, a match (team talk, your shot, full-time card), the league TV.
- Fixed: the header's club name shrinks to one line (fitClubName) and the phone status
  line is short (coins, packs, free pack; the record is on Club); match stats under the
  big KICK OFF / CONTINUE button hide while it shows; shorter Play Match hint; Season
  table headings sit over their numbers (all screens); league TV screen brighter.
- Still small on phones: Season, Club Studio and Trades use the shrunk computer board
  (DESK_ONLY), so their writing is small but readable. Not checked on a real phone.
- Note: the Studio mouse tool clicks in the wrong place across a row of buttons while
  the simulator is on; menu buttons (one column) are fine.

## Your club everywhere (branch club-identity)
- Stadium: your badge painted in the centre circle (CentreCrest, from crestRects), the two
  middle pitch-side boards carry your club name in club colours (ClubBoard, so MatchDay's
  ad cycling leaves them alone), corner flags in club colour with a trim stripe. Already
  there before: crest plates on the stands and entrance, pennants, dugouts, gate, fans.
- Entrance: a brick gatehouse since 24 Dec 2026 (GateFoot, GateBand and GateRoof towers, open gates; the ground's name in single GroundName letters round a curved Arch, badge on top, slim ClubSign hung under it). Keep
  X -3..3 clear at Z 32-76 so players can walk in (tests/testgrounds.lua checks it).
- Season table: every club has its badge, yours is your own design.
- The menus keep the game's navy/yellow look (not your club colours) so they stay readable.
- Checked in Studio: centre badge, boards, flags, sign, Season table; no errors.

## Dugouts and colour scoreboard (branch gpt-dugouts-scoreboard)
- GPT's art/touchline-dugouts and assets/grounds/scoreboard, turned into part lists in
  src/GroundArt.lua (ModuleScript in ReplicatedStorage; converter kept out of the repo).
  GPT's teal parts take the club colour, gold parts the trim.
- Dugouts at (±22, 1.2, 35.4) grow with the stands: Touchline Bench (0-1), Covered Bench
  (2), Club Dugout (3-4). Old Bench/BenchBack/Visor/EndPanel only if GroundArt is missing.
- Big screen (still the Screen upgrade): GPT's casing round the same BigScreen part, and
  its face picture (rbxassetid://92835866378348) with labels the server fills: Header,
  HomeWell (your badge from crestRects), AwayWell (opponent: club crest sheet, or a
  challenger's own badge), names, Phase (minute / HALF TIME / FULL TIME), the two scores
  and ScreenText (commentary, then "LAST: ..."). No opponent = empty away well.
- Checked in Studio: dugouts at level 4 and part counts at all five levels (16/16/30/53/53),
  a live home match on the board to FULL TIME 2-2 with Glenavoid's crest, no errors.
  Not checked: a challenge on the board, night time, phones.
- Needs saving in Studio: GroundArt is a new module.

## Name your club, flags, button skins, town, phone (branch club-name)
- Club name: Club Studio has a CLUB NAME box + RENAME. Server (ClubAction "clubName"):
  3-24 letters/numbers/spaces/. ' & -, not a league club's name, one try a minute (even
  if refused), then TextService FilterStringAsync + GetNonChatStringForBroadcastAsync; any
  # or a failed filter = refused. Saved as nameText (what was typed) and filtered again
  on every join; the old DisplayName + " FC" is the fallback. Renaming rebuilds the
  ground (sign, boards, scoreboard) and the season table row.
- Supporters' flags: home flag wavers carry the club badge (SurfaceGui FlagCrest on both
  sides of the cloth); the flag and pole are lifted 0.75 so they clear the head.
- GPT button skins (illustrated-menu/controls, ids in docs/art/roblox-asset-ids.md): btn()
  calls skin(b): an ImageLabel "Skin" (nine-slice) and a TextLabel "Label" copying the
  button's text. accent = yellow skin, panel2 = navy skin, selected side-menu (Nav
  attribute) = teal; hover/press pictures by GuiState. A button whose screen sets its
  own BackgroundTransparency stays plain (e.g. the save-game dive zones).
- GPT town (src/TownArt.lua, ReplicatedStorage, 787 parts at world positions): built once
  into workspace.Town by StickerServer. The south row (plots 4-6) is built with info.turn:
  StadiumBuilder turns every part 180 degrees about the plot centre, and fans who sit
  later are turned too (their Seat attribute as well). Gates then meet the road at Z +-48,
  spawns at Z +-40 facing their gate.
- Phone: tactics names fit the room between neighbours (shrink to 8); SEASON has its own
  phone layout (phoneSeason) and is no longer DESK_ONLY.
- Studio note: StickerBook is now over 200,000 characters, so setting .Source fails; load
  it with ScriptEditorService:UpdateSourceAsync instead.
- Checked in Studio: rename (refusals for too short, a league club, bad characters, the
  one-minute wait; then a rename shown in the header, sign, boards, scoreboard, league
  TV, and still there after rejoining), flag badge close up, buttons on Club, Club Studio
  and a full match to FULL TIME, the town from above and the road, a turned test ground
  (gate Z 48, spawn Z 40 facing the gate, 272 fans), the scoreboard at night, phone
  Season and Tactics (iPhone 13 simulator). No errors in Output.
- Not checked: a real second player on a south plot, a challenge between two players,
  walking every street, the Roblox filter on a live server (Studio lets most names
  through), promotion/relegation chips, a real phone.

## FCG logo on the cards (branch card-logo)
- makeCard stamps the FCG League logo (LOGO_IMAGE, ImageLabel FCGLogo) in the top-left
  corner of the picture on every card: packs, sticker book, anywhere makeCard is used.
- Checked in Studio: a real pack (5 cards incl. a shiny) and sticker book page 1, no errors.
  Not checked: phones.

## Robux shop (branch shop, Dec 2026)
- Made on Mark's game with Open Cloud (can't be deleted, only renamed/repriced/off sale):
  developer products 1 Sticker Pack 3747419413 (25 R$), 5 Sticker Packs 3747419455 (99),
  500 Coins 3747419457 (99), 1200 Coins 3747419463 (199); game passes Gold Kit Colours
  2132726323 (75), Pitch Patterns 2128812533 (75), Goal Fireworks 2130446511 (99).
  Ids live in Data.SHOP (FootballData). Prices shown come from Roblox (GetProductInfo).
- Screens: PACKS has ROBUX SHOP and PACK ODDS / DETAILS buttons. SHOP lists everything;
  ODDS (Data.packOdds) shows every kind of card's chance, plain and shiny, adding to 100%.
  Data.packOdds must match Data.packDraw: change one, change the other.
- Roblox rules for paid random items: packs AND coins count (coins buy packs). On join
  PolicyService decides randomOk / tradeOk (failure = not allowed). Not randomOk: packs
  and coins for Robux are hidden with a sorry message. A player who has paid (profile.paid)
  and isn't tradeOk can't swap stickers at all.
- ProcessReceipt: hands over packs/coins once per PurchaseId (profile.receipts, last 50,
  saved) and only says PurchaseGranted once the save worked; otherwise it takes it back
  and Roblox retries. Never grants while saving is off.
- Passes: UserOwnsGamePassAsync on join, PromptGamePassPurchaseFinished mid-game. The
  game's creator owns every pass automatically (so Mark sees OWNED). Kit colours 13-16
  (★ in the picker) and pitches 4-6 (★ DIAGONAL / RINGS / DIAMONDS, bolder greens) are
  refused by the server without the pass; a ground only draws a ★ pitch while the pass
  is owned (pitchFor). Fireworks: broadcast() fires 6 rockets in club colours on each
  home goal at the owner's ground.
- Checked in Studio (test save): shop and odds screens, 200,000 test draws match the
  shown odds (within 0.13%), a test purchase of 1 pack (0 -> 1) and 500 coins
  (2905 -> 3405), both saved with receipts, all three ★ pitches, rockets launched at
  the home ground on a goal (server saw them). Not checked: how the firework bursts
  look in play, the blocked-country view (Player Emulator), a pass bought by someone
  who isn't the creator, phones.

## GPT's phone match and phone kit editor (branch gpt-phone, Dec 2026)
- Merged GPT's fix/phone-match-layout, feature/phone-kit-studio and fix/offline-luau-tests.
- Phone match: the pitch fills the screen; NORMAL/FAST/SKIP/3D/SUBS sit in a drawer
  behind MATCH CONTROLS. Phone Kit Designer: HOME/AWAY/KEEPER tabs, Colours, Pattern &
  collar, Sponsor, a dressing-room picture (rbxassetid://104309081151528, GPT's
  assets/ui/KIT_STUDIO_BG.jpg; the KitStudioImage attribute can override it). KITS is no
  longer DESK_ONLY.
- tests/ needs the standalone Luau CLI (not installed on Mark's PC), so not run.
- Checked in Studio as an iPhone 13 sideways: kit editor (tabs, colours with all 16
  swatches, both Back buttons), a match (team talk, controls drawer, your shot), no
  errors. Not checked: kit save from the phone editor, a whole match to full time,
  a real phone.
- Older GPT branches (51 crests, menus, dugouts, town/TV/supporters, league UI,
  expanded roster, card players) are already in main in later forms.

## Checks after gpt-phone, bigger fireworks (branch fireworks-bigger)
- Phone (iPhone 13 simulator): PACKS shop buttons, SHOP and ODDS fit (odds writing small
  but readable); phone Kit Designer save (away shirt changed, "Kits saved.", in the
  test save); a whole match on the phone to FULL TIME.
- Fireworks: seen in play on a real home goal (small and pale), so made bigger: 8
  rockets with a Trail, 150 sparks size 3-4.5, faster, Brightness 6, one soft glow
  per burst. Seen again via a test-only trigger: a big clear burst over the ground.
- While the manager window is open, Backdrop dims the world, so fireworks show best
  with the window closed or in the 3D match view.
- Studio's mouse tool sometimes stops sending clicks mid play test; restart Play.

## Streak, testers, card backs, six-spot saves (branches login-streak, dad-jobs)
- Daily login streak (STREAK_REWARDS in StickerServer): upped 20 Dec to 50, 75+1 pack, 100, 125+1 pack, 150,
  200+1 pack, day 7 300 + 3 packs (1,000 coins + 6 packs a week; was 375 + 3). Tripled briefly, then Mark: back to this., then the week repeats. Miss a day: back to 1. Claimed on join and
  at midnight GMT if still on. Big card (StreakEvent) with the FCG logo faded behind.
- TESTERS (user IDs, top of StickerServer): Markiepoo9009, JohnathonClothingFan, Matthewpoo9009. Robux shop items free (packs, coins,
  passes), all passes unlocked, and TESTER_EDGE (x1.08 form) in their matches.
- Card backs: the FCG League logo (LOGO_IMAGE) instead of plain "FCG LEAGUE" lettering.
- Your save: six dive spots (high/low x left/middle/right), same as shooting. Hint says height
  too. Right side wrong height = SAVE_HALF odds. Tuned so following the hint is no easier
  than before (~18.5% goal v 18.8%).

## Kit on your avatar (branch avatar-kits)
- Walking about the world you wear your HOME kit (StickerServer dressKit): your own
  Shirt/Pants/ShirtGraphic come off, BodyColors put the shirt on the body, sleeves on the
  arms, shorts on the legs; socks on the lower legs and feet (R15) or painted on the bottom
  half of each leg (R6). Shirt pattern (kit.panels) front and back and your badge
  (Badge.mount) on the left chest, all SurfaceGuis called KitWear. Head, face, hair and
  accessories are left alone.
- Put on when the character's look loads (CharacterAppearanceLoaded, and again 1s after
  spawning) and whenever a kit or badge is saved (ClubAction "style" / "kitStyle").
- Club Studio WEAR KIT ON/OFF button: ClubAction "wearKit" (true/false, one change every
  3s), saved as profile.wearKit (default on). OFF reloads the character (LoadCharacter) and
  puts you back where you were standing (profile.respawnAt), not at your ground.
- Done on the server, so other players see it. Looks only: never touches a match.
- Checked in Studio 18 Dec (branch kits-and-levels, see below). Not checked: R6, mesh bodies
  (Rthro etc.), a second player seeing it.

## Player levelling (branch player-levelling)
- Every match a sticker plays for you earns XP (profile.xp["Club|Player"], saved like
  fitness; old saves = none). Full 90 minutes 10 XP (subs by minutes), +2 a goal, +2 a win.
  Challenges count for both sides. Numbers in FootballData (XP_LEVELS, LEVEL_BOOST...).
- LV 1-5 at 0/50/150/300/500 XP (about 0/5/15/30/50 matches). Each level after 1 adds +1
  to ATT, DEF and PAS (keepers +1 rating), so LV 5 = +4. Only on the server (levelled() in
  StickerServer, used for the match team, subs, cover, bench and Auto Pick).
- Cards show a bright "LV n" ribbon from LV 2; squad details show "LV 3  180 XP (120 to LV 4)".
  Full time says who went up in one line. Starters, academy (XP carries over when
  trained) and gold stars level too. Never sold or traded: XP stays on the copy you keep,
  spares sell at the plain price (SELL_PER_LEVEL is there if a levelled copy is ever sold).
- Checked with the offline Luau tests and mocks only (boost, 12 matches, save/load, bad
  saves, selling, challenge, academy). Checked in Studio 18 Dec (branch kits-and-levels, see below).

## Where things are (18 Dec 2026, 06:10)
- main = the live game (published v66): everything from tonight is merged in (match-day
  upgrades, half time/stamina, scene art, tactics fix, streak, testers, card backs, six-spot
  saves, TV 3D view, kits on avatars, levelling, goal celebrations + Robux unlock).
- Work branches from tonight (merged, safe to delete later): match-day-upgrades,
  halftime-stamina, tactics-header-fix, login-streak, dad-jobs, tv-view, avatar-kits,
  player-levelling, kits-and-levels, celebs-anim, celebs-ui, celebrations, scene-plates.
- studio/celebrations-patch.json was a one-off patch file Studio fetched; not part of the game.
- Known gap: Studio's MatchDay had a small difference from git (a backToMatch line); check
  Studio against main before big MatchDay changes.
- GPT art waiting to be wired in: art/club-mascots-collection (Mark not sure about the mascots
  yet). The shop row, sponsors, signs, East Town and League Arch are wired in on branch
  world-art (not merged, not checked in Studio yet: see "World art" below).

## Fair play rule (Mark, 18 Dec 2026)
- It's a kids' game: nothing predatory. Anything that makes your team better is earned by
  playing, never only by paying. Robux buys looks only: kits, celebrations, mascots, pitches, stadium
  looks, card frames, boots, goal effects, and ground upgrades (which are looks only, no gate money).
  NO coins and NO packs for Robux (both retired on branch looks-shop; ids kept so in-flight receipts
  still grant). Nothing bought with Robux changes a stat, a pack, coins or a match.
  No countdown timers, "last chance" offers or pressure pop-ups.

## Ideas list (Mark, 18 Dec 2026 call) - not started
1. [x built, not checked in Studio: branch competitions] Wembley-style national stadium (GPT is
   drawing it). Server cups: players on the same server sign up, knockout rounds between their
   teams, the final is played at Wembley.
2. [x built, not checked in Studio: branch competitions] Weekly Champions League: the top 8 TEAMS
   each week (by results, not goals, so it isn't just who plays most hours) go in automatically.
   Few players on a server: top 4.
3. Goal celebrations to unlock and collect (knee slide, backflip, daft dance); your scorer does
   it in the 3D view. Art and poses: ask GPT.
4. Club mascot: a daft big animal in your colours, picked and named by you, wanders round your
   ground waving. New ones unlock as you go up. Art: ask GPT.
5. Player levelling: experience for every match played; level up = small stat boost and a
   star or shinier border on the sticker; a levelled player sells for a bit more.
6. Players wear their own club kit and badge on their avatar in game; maybe ready-made kits
   in the Marketplace (looks only, see fair play rule).

## Ideas for later
- Ready-made kits to buy on the Roblox Marketplace (real avatar clothing): a later idea.

## Studio check, kits-and-levels (18 Dec 2026)
- Branch kits-and-levels = tv-view + avatar-kits + player-levelling, all applied in Studio.
- Checked: R15 avatar in the yellow/navy striped home kit with the badge on the chest, own
  clothes off; WEAR KIT OFF gives own clothes back, ON dresses again; a skipped match gave a
  starter 10 XP ("LV 1  10 XP (40 to LV 2)" under his sticker). No errors in Output.
- Not checked: R6 avatars, the LV ribbon on a card (nobody at LV 2 yet), the full-time
  level-up line, challenges, phones, other players seeing the kit.

## Goal celebrations (branch celebs-ui)
- GPT's 36 moves are in src/Celebrations.lua (ModuleScript `Celebrations` in ReplicatedStorage;
  card image ids are 0 until uploaded, HEADER_IMAGE too). Looks only: never changes a match.
- Saved as profile.celebs = { owned, pick, goals, want } (old saves get the defaults). Everyone
  owns KNEE SLIDE, FIST PUMP and AEROPLANE ARMS; KNEE SLIDE is picked to start.
- Unlocks by playing: every 5 goals your team scores (normal matches, challenges both sides,
  counted at full time) unlocks the next locked move in MOVES order: 33 to unlock = 165 goals.
  Full time says "New celebration: THE DAB!" (a notice for challenges / auto-finished matches).
  Numbers: CELEBS_START and GOALS_PER_CELEB at the top of StickerServer.
- ClubAction "celebPick" (must own it) and "celebWant" (the locked one you'd like to buy).
- Robux fast forward: one developer product, Data.SHOP.celebration (key "celeb", id 0 for now:
  TODO make the product and fill in the id). ProcessReceipt gives the wanted move (or the next
  locked one), once per PurchaseId, only after the save works (same as the shop). It doesn't
  set profile.paid (not a sticker, not random). Id 0 = no BUY button, and "buy" "celeb" is refused.
- Testers own every move (profile.tester, not saved) and get FREE buttons (unlocks it for real).
- Screen: Club Studio > GOAL CELEBRATIONS (356,398, beside APPLY DESIGN) opens CELEBRATIONS: a
  scrolling grid of the 36 cards (a coloured tile with the name until the art is uploaded).
  Owned: tap to pick, the picked one says IN USE. Locked: grey, padlock, the next one says
  "x more goals", BUY R$ (or FREE) when allowed. Own phone layout (fewer columns), not DESK_ONLY.
- Match: after one of your goals (your shot too) in the 3D view, StickerBook calls
  scene.celebrate(ev, pick, fast) if MatchDay has it (pcall). Not when skipping; FAST passes fast.
- Checked: Luau compile of all changed files; offline mock (scratch copy of tests/runtime.lua):
  pick/want refusals, shop closed at id 0, goals counted over 12 matches with unlock lines,
  save/load, a tester (all 36, free unlock, pick kept); the screen in the mock on the computer
  board (36 cards, 1 IN USE, padlocks on the locked ones, TAP TO PICK, no BUY at id 0, BUY on
  every locked card with an id, BACK). Not checked in Studio yet: how the screen looks on
  computer or phone, a real Robux purchase, the celebration in a match, a challenge.
- Note: tests/runtime.lua already fails on MatchDay.start (mock has no Connect) and its
  StickerBook mocks lack GetAttributeChangedSignal; both from before this branch.

## Live game (18 Dec 2026, 05:09)
- Published as version 64: TV-style 3D match view, kits on avatars, player levelling (branch
  kits-and-levels, which also has main's notes). Main itself has not had this code merged yet.

## Celebrations in 3D (branch celebs-anim)
- MatchDay `scene.celebrate(e, key, fast)`: after a goal has been shown, the scorer (side
  e.side, name e.shooter or e.who) does move `key` from Celebrations.MOVES. Not wired into
  StickerBook yet: call it after scene.shot for a goal, with the scorer's chosen move.
- He is dressed as his card self (dress, same as shots/saves: real kit, badge, face) and
  his parts are put on CardPlayer's joints: root = pelvis, arms = shoulders, elbows,
  legs = hips, knees (index 1 = CardPlayer's i = -1 side). REST in MatchDay must match
  CardPlayer's "stand" pose; change one, change the other.
- The four key poses are eased one into the next (times x1.6, about 2-2.5 s with a 0.4 s
  hold); fast = about 1 s. Each frame he is lifted so his lowest point sits on the turf,
  plus the pose's lift. Close camera from the touchline side; up to 3 nearest team-mates
  jog over. Then back to the plain match man and live play. Looks only.
- Missing module, unknown key, no scorer or a closed view: it just returns.
- Checked offline only (texlua with a CFrame stand-in): parts land on the right joints
  for 6 looks incl. keepers, all 36 moves run. Not checked in Studio yet: how any move
  looks, the camera, team-mates' runs, a sub or away scorer.

## Live game (18 Dec 2026, 05:55)
- Published as version 65: goal celebrations (36, Celebrations screen in Club Studio, unlock every
  5 goals, scorer acts it out in 3D). Robux unlock product made by Mark: 3747466966 (Data.SHOP.celebration).
- Checked in Studio: the screen (3/36, padlocks, next in 5 goals) and a your-shot goal in 3D:
  KNEE SLIDE close-up with team-mates running in, then the goal card. No errors.
- Not checked: other moves, away/sub scorers, an unlock at 5 goals, testers, phones.
- Published as version 66 (18 Dec, 06:02): Robux unlock live, product 3747466966 at R$ 25 (Mark set
  the price). Checked in Studio: BUY R$ 25 on every locked card. No test purchase made.

## World art: East Town, League Arch, shops, signs (branch world-art)
- Not checked in Studio yet. Checked offline only: Luau compile of every changed file, a mock
  build of everything (part counts below, display states, both pads, sponsor boards with id 0
  and with an id), tests/testgrounds, and a mock ground with the four sponsor boards.
- GPT's branches merged in: art/east-town-league-arch-finals, art/league-arch-walkout,
  art/matchday-shops-and-stadium, art/football-town-matchday-signage (files in assets/world/).
  Their .rbxmx models are turned into part lists (converter kept out of the repo):
  src/EastTownArt.lua and src/LeagueArchArt.lua (data), src/WorldArt.lua (builder, sponsors,
  pictures, display, pads). All three are ModuleScripts in ReplicatedStorage, named exactly
  WorldArt, EastTownArt, LeagueArchArt. Save the place in Studio after adding them.
- StickerServer builds it all once (WorldArt.buildAll), like the town:
  workspace.EastTown (road on from X 354 to the finals walk-up, lamps, crossing 04: 92 parts;
  shop row on East Promenade X 406-445, Z 12-36: 155; eight East/finals signs: 48),
  workspace.TownSigns (four signs in the old town: 24), workspace.LeagueArch at X 850
  (stadium 279, tunnel and display 53, dressing 49 = 381; the arch is 78 studs high),
  workspace.LeagueArchPads (8). About 710 parts, the old town is 787.
- Small changes to GPT's files: the new road starts at X 354 and its grass at X 400 so they
  don't sit in the same plane as the old town's; West Park sign moved 0.6 east off a tree;
  the Club Turnoff sign says STRAIGHT ON ALONG THE MAIN ROAD (not USE CROSSING 04).
- GPT's two extra owned plots at (530, 0, +-110) are NOT added (still 6 plots); the two short
  road links to them at X 530 lead nowhere for now.
- Getting there: walk east along the main road (about a minute from the west grounds; GPT's
  signs point the way), or the pads: TO LEAGUE ARCH beside League Square (58, 0, 20) and
  BACK TO TOWN on the arch forecourt (742, 1, -15). Step on one; 4s wait before another.
- League Arch display (CupFinalScreen over the tunnel) and the FINALS WELCOME sign follow
  workspace attributes ArchTitle, ArchHome, ArchAway, ArchScore, ArchStatus. Set them with
  `setArch(title, home, away, score, status)` in StickerServer (near the top; WorldArt.setArch
  is the same). status "NEXT FINAL" (scores show a dash), "LIVE", "FULL TIME", or "" = idle
  (LEAGUE ARCH / FINALS VENUE). score like "2-1". The two crest squares stay plain for now.
- Sponsors: WorldArt.SPONSORS (Crossbar Cola, Offside O's, Nutmeg Mobile, VAR-Vision). Every
  ground's four "Board"s get one each (WorldArt.adBoard, from StadiumBuilder); the two
  ClubBoards keep the club name. The front of each board is covered in the sponsor's colour, so
  MatchDay's colour cycling now only shows on the edges. League Arch's eight boards use GPT's
  own artwork. Without WorldArt the boards keep the old words.
- Pictures to upload (ids 0 until then, in WorldArt.WORLD_IMAGES; 0 = lettered stand-in):
  crossbar-cola.png, offside-os.png, nutmeg-mobile.png, var-vision.png
  (assets/world/matchday-dressing/sponsor-campaigns, 1376 x 102 each).
- Not done: a finals match view at League Arch (MatchDay's job), finalist crests on the display.
- To check in Studio: walk the road to League Arch and back, both pads, the shop row and all 12
  signs, the arch display in all four states, sponsor boards on a ground and in the 3D match
  view, frame rate with the arch in view, phones.
## Server cups and Champions League (branch competitions)
Not checked in Studio yet. New ModuleScript src/Competitions.lua -> ServerScriptService, named
exactly `Competitions` (missing = no cups, the rest still runs). StickerServer starts it with
Comp.start(ctx) near the bottom; numbers are at the top of Competitions.lua.
- Way in: Play Match > CUPS & CHAMPIONS LEAGUE (top of the list on a phone). CUPS and CL screens
  are DESK_ONLY (the computer board shrunk on a phone). Club screen: "Trophies (Cup / CL)" line
  (profile.trophies.serverCups / championsLeagues, saved).
- SERVER CUP (one at a time per server): START A SERVER CUP opens sign-ups for 90 s; everyone on
  the server gets a notice with JOIN. The starter can START NOW with 2+. 2-8 players, filled to 4
  (2-4 players) or 8 (5-8) with clubs picked at random from the 10 weakest (the wee local clubs);
  players go on odd slots first so they meet clubs in round one. Entry free. Each player's saved
  team plays (myTeamForMatch, TESTER_EDGE as usual); someone who leaves still plays with the team
  he entered with. First round 8 s after the draw, then a round every 45 s, played by MatchEngine
  (no your-shot/your-save), draws go to penalties (5 each at 75%, then sudden death). Cup matches
  give XP to players still on, but no fitness, injuries, coins, record or CL points.
- Final: announced 30 s ahead ("NEXT FINAL" at League Arch), then played. Everyone gets a WATCH
  notice; WATCH plays the finished match in the normal match screen (flat or 3D) at League Arch
  (a stands-4 ground called LEAGUE ARCH) with result.watch = true: no SUBS, no celebrations,
  "X WIN!" at full time, CONTINUE goes to CUPS. Nothing a watcher presses reaches the server. WATCH
  FINAL on CUPS replays the last final. The arch shows LIVE with the score over 100 s, then FULL
  TIME; only then do the bracket, notices and prizes show the result (so they don't spoil it).
- Cup prizes: everyone who entered 30 coins; runner-up +100; winner +300, +1 pack and a Server
  Cup trophy. Online: straight into the profile (saved). Left already: kept in Competitions_v1
  key prize_<UserId> and handed over next time they join.
- CHAMPIONS LEAGUE: (changed on branch season-fixtures: only SEASON FIXTURES earn points now, see
  "Season fixtures" below) 3 win, 1 draw, 0 loss; only the first 10 a UTC day count.
  profile.cl = { week, points, day, today, prized } (saved). Weeks start Monday 00:00 UTC.
- DataStores: OrderedDataStore `CLPoints_v1`, scope "w<week>", key "<UserId>" = that week's points
  (SetAsync of the total, every ~minute and on leaving). DataStore `CLTeams_v1`, key "u<UserId>" =
  saved team snapshot { id, name, style (kit/badge), formation, teamStyle, slots (11 keys), levels }
  (refreshed at most once a minute after a match, and on leaving). DataStore `Competitions_v1`:
  "cl_<week>" = the draw { week, size, seeds {id,name,style,points}, slots, res {t1..t7} },
  "prize_<UserId>" = prizes waiting.
- The draw: made by the first server to look in a new week, from last week's top 8 by points (top 4
  if fewer than 8 have points; none if fewer than 4), UpdateAsync so every server gets the same.
  Seeded 1v8, 4v5, 2v7, 3v6 (1 and 2 only meet in the final). A tie is played when either player
  presses PLAY TIE on the CL screen: his team now v the other's snapshot, written with UpdateAsync
  so only the first result is ever kept. Semis/final open as soon as both ties feeding them are
  done. Ties nobody played are simulated from snapshots on Wednesday (QF), Friday (SF), Sunday
  (final); a missing snapshot loses (walkover). Played ties give XP to the player who played.
- CL prizes (by how far you got, paid once a week when you're on): QF 50, SF 100, final 200, winner
  500 + 2 packs + Champions League trophy. The CL final shows at League Arch on every server
  ("CHAMPIONS LEAGUE FINAL", NEXT FINAL then FULL TIME); a server cup final takes the arch first.
- League Arch: the league-arch branch adds setArch(title, home, away, score, status). StickerServer
  calls it only through archShow (`if setArch then ... end`, pcall), so this branch works without
  it. After merging, setArch must be defined ABOVE archShow in StickerServer (or be a global).
- Remotes: RemoteFunction `Competition` (actions cup, start, join, go, watch, cl, clPlay);
  RemoteEvent `CompetitionNews` (kind cup / signup / finalSoon / final). Full time shows a
  "Champions League: +3 points" line (clNews).
- DataStore failures: every call is pcalled; a failed tie save means the match didn't count;
  points stay in the profile and are sent again. Studio with API access off: the CL screen says
  "not available in Studio"; server cups still work.
- Checked offline only (tests/competitions.lua, 76 checks; run by tests/check.sh): brackets, week maths, penalties, the 10 a
  day cap, 3- and 5-player cups by the clock (prizes, trophy, a leaver's prize kept and claimed on
  rejoin, the arch LIVE/FULL TIME calls, watch payload), save/load, points and snapshots in the
  stores, a full CL week (draw, seeding, PLAY TIE, no second result, failed save, simulated QFs on
  Wednesday and the rest by Sunday, prizes paid once, a 7th seed paid on rejoin, CL final on the
  arch), a failed read, the Studio message. Client mock (scratch copy of tests/runtime.lua): CUPS in 4 states, CL screen, PLAY TIE,
  Play Match button, Club trophies line, a watched match to full time with no SUBS.
- Not checked: anything in Studio, how the screens look, phones, two real players on a server,
  the 3D view of the final, real DataStores across servers, setArch (not in this branch).

## Live game (18 Dec 2026, 21:59)
- Published as version 68: League Arch (East Town, tunnel, finalists display, sponsors), shop row,
  signs, server cups and the weekly Champions League (branch arch-and-cups, now main).
- Checked in Studio: League Arch from above and inside (sponsor boards show), shop row and signs,
  Cups screen (sign-up started, waiting for 2+), Champions League screen, Club trophies line. No errors.
- Not checked: a whole cup (needs 2 players), watching a final, a real CL week, walking/pads, phones.

## Sprint (branch sprint)
- src/Sprint.lua: LocalScript in StarterPlayer > StarterPlayerScripts, named "Sprint". Tap Shift
  (or controller L3, or the SPRINT button on phones) to walk twice as fast (WalkSpeed 16 -> 32);
  tap again to walk (Mark wanted tap, not hold). The phone button is yellow while on. Bound at High priority and sinks Shift, so Shift sprints
  instead of switching Roblox shift lock. Reset to walking on respawn. World only, not matches.
## Tutorial (branch tutorial)
- Not checked in Studio yet. Checked offline only: Luau compile of both changed files, luau-analyze (nothing
  new but the usual Roblox globals), and a mock run (scratch copy of tests/runtime.lua, kept out of the repo).
- HOW TO PLAY: 8 short speech cards (bright yellow, FCG logo, big navy writing, "n / 8", NEXT and SKIP
  TUTORIAL; the last one says LET'S PLAY!). Each step opens its screen and a bouncing arrow plus a soft
  glow point at the real button: 1 welcome (Club), 2 OPEN A PACK (they really open one; BRILLIANT! card
  after; no packs = points at the PACKS menu button), 3 TACTICS (AUTO PICK + the three style buttons),
  4 PLAY MATCH (the first wee local club; kicking off for real is fine), 5 coins/levels/celebrations
  (the header), 6 CLUB STUDIO menu button, 7 CUPS & CHAMPIONS LEAGUE button, 8 HOW TO PLAY button.
- All the code is one block before screens.TRADES in StickerBook (startTutorial). Hooks: `local
  startTutorial` near `local action`; Club screen HOW TO PLAY button (top right of RECENT RESULTS,
  everyone, any time); PACKS' open button named OpenPack; startup calls startTutorial(true).
- Placement: the tour is a Frame in app (ZIndex 100, ZIndexBehavior Sibling, so no notice-layer ZIndex
  trouble). Buttons are found by name on the screen showing and placed every frame from AbsolutePosition
  (divided by the board's UIScale), so desktop and phone boards both work and redraws are followed. Only
  the card takes taps; the arrow and glow don't, so the real button underneath still works. The card goes
  above or below, whichever covers less of the button.
- Never blocks: a step whose screen or button isn't there is skipped (e.g. no team = no TACTICS step);
  hidden during a match or a pack opening, then carries on (after a match it moves to step 5).
- Reduced motion: no arrow bounce, no glow pulse, no pop-in. Otherwise the glow pulses about once every
  2 s and the arrow bobs about once a second (no flashing).
- Saved: profile.tutorialDone (StickerServer: default false, loaded, saved in writeProfile). ClubAction
  "tutorialDone" sets it (autosave). stateFor sends tutorialDone = flag or record.played > 0, so existing
  players never get it by itself. Shown by itself once per new player: after the daily streak card has
  gone and not during a match. Leaving mid-tour (no finish or skip) = it comes up again next time.
- To check in Studio: a brand new save (tour starts after the streak card), every step's arrow on the
  computer board and the iPhone 13 simulator, opening the pack from step 2, a match from step 4, SKIP,
  HOW TO PLAY replay, the flag saved after rejoining, an old save with matches never seeing it.
## Player-manager card (branch player-manager)
Not checked in Studio yet. The boys' idea: you are a player in your own team, with your own card that levels up.
- Every manager gets his own card: himself. Key "ME|<UserId>" (never "Club|Player", so it can't clash with or be
  renamed like a sticker). Name = Roblox DisplayName, club = your club, wears your kit and badge (ourStrip, starter = true).
  Made in code by Data.meEntry/registerMe (FootballData), never in Data.ALL: so never in packs, the album, gold stars,
  selling or swaps (cleanCollection also drops any ME key). owns() only accepts your OWN ME key.
- Saved as profile.me = { role, xp, matches, changedAt, picked, always, hair, skin } (UpdateAsync revision save as
  usual). Old saves get a fresh one on join (LV 1, not picked); their saved team is kept as it was.
- YOUR PLAYER screen (shown on join until a position is picked; also from the Club card / YOUR PLAYER button):
  10 position buttons laid out like a pitch, hair colour (8, looks only), ALWAYS PICK ME on/off (default ON), DONE.
  Position is free until your first match, then one change a week (Data.ME_ROLE_WAIT). ClubAction "meRole",
  "meAlways", "meHair". Picking a position moves you into a slot for it (best bench man takes your old slot), or,
  with ALWAYS on, brings you in for the weakest man in that position. Skin colour = your Roblox avatar's head colour
  (Players:GetHumanoidDescriptionFromUserId on join, saved; failure keeps the last one / tan).
- Numbers (FootballData): LV 1 = 75 overall (55 before 27 Dec), LV 30 = 90; saved as me.rating, up 1 at most a match (Data.meGrow). Stats shaped by line
  (FootballData PROFILE: a striker at LV 1 is ATT 55 DEF 19 PAS 39; a CB at LV 30 DEF 90). XP rules as stickers
  (10 a full match by minutes, +2 a goal, +2 a win). Ladder Data.ME_XP_LEVELS: LV 2 at 25 XP, each step 5 more
  (25, 30, 35 ...), LV 30 at 2755 XP = about 230 full matches. His XP never goes in profile.xp (so no sticker boost).
  Earned only by playing (normal matches, challenges both sides, cups, CL ties). Nothing extra for testers.
- Matches: plays like any sticker; AUTO PICK always includes him while ALWAYS is on (putMeIn); off = only if good enough.
  Only takes knocks (starter), gets tired like anyone. Commentary uses his name. In 3D he's a normal match man in your
  kit (his look words give the your-shot/celebration man his skin and hair).
- Card: gold-to-red turning frame, red PLAYER-MANAGER ribbon, purple "LV n" (from LV 1), captain's armband, his skin
  and hair. Squad: first row (purple, "★ Name (YOU, LV n)"), details show "LV 3/30  80 XP (30 to LV 4)". Tactics pick
  list says (YOU). Club: big card + level line + XP bar + YOUR PLAYER button (computer); on a phone a small card at the
  left of the Recent Results box (tap it).
- Cups / Champions League: snapshots carry `me` (his card info) so other servers build him (teamFromSnapshot);
  a snapshot can only use the card of its own user id. The server forgets a leaver's card from Data.BY_KEY.
- Checked offline only: tests/playermanager.lua (in check.sh, 2358 checks: ladder, card stats, never in packs/album,
  another's card refused, positions incl. keeper swap, hair, always pick, Auto Pick, 12 matches to LV 5 (142 XP),
  commentary names him, once-a-week rule, knocks only, never sold/swapped, save/load, old and bad saves, challenge
  XP, snapshot with him offline, skin from avatar, card picture). Client mock (scratch copy of tests/runtime.lua):
  Club card, YOUR PLAYER on computer and phone boards (every button inside the panel, picking/hair/always work),
  Squad first row, Tactics pick list. tests/competitions.lua mock fixed (workspace attributes; arch log read from them):
  76 checks pass again.
- Not checked: anything in Studio (how the card, ribbons and screen look, phone sizes on a real phone, the
  avatar skin look-up on a live server), a real cup/CL week with him in it, two players on a server.
## More stars (branch more-stars, Dec 2026)
- Not checked in Studio yet. Boys' note: more recognisable players, still parody (Messi -> Messy).
- 28 new clubs in NEW_CLUBS (476 players), squads from Wikipedia's Sep-Dec 2026 squad lists:
  Saudi: Al Gnasher (Ronaldough, Sadio Many, Joao Felix-the-Cat), Al Hilarious (Theo, Martinelli,
  Bounou, Koulibaly), Al Itty-Bitty, Al Ahoy-li (Ivan Tonic), Al Quesadilla (Quinones, Reijnders,
  Retegui). Turkey: Trabzonsprout (Mo Salad), Beshiktickles (Vlahovic, Trossard). MLS: Inter Miaowmi
  (Lionel Messy, Luis Swarez, De Pole, Case-Me-Row), Los Angelfish FC (Son Heung-Mint), Chicago Fire
  Engines (Lewan-goal-ski), Orlando Silly SC (Greasemann), Vancouver Nightcaps (Thomas Muddler).
  Brazil: Flamingo, Santoast (Neymarmalade). England: West Ham Sandwich, Fullhamster, Breadford,
  Thunderland, Leeks United, Woolves. Spain: Real Socks-iedad, Athletic Bilbow (Nico Willy-Wonka).
  Germany: Eintracht Frankfurters, VfB Stuttgrrr. Italy: Lazy-o, Como Komodo (Nico Pizzazz),
  Fiorentiny. France: Olympique Lie-On.
- MORE_STARS (a second table next to MORE_PLAYERS, merged the same way): 12 summer 2026 signings for
  clubs already in (Spurz, Chelsea Buns, Not So Real Madrid, Manchester Kitty, Newcastle Unitea,
  Bayern Munchies, Sporting Lisbonk). Players already in the game at an old club were left there.
- Crests: the new clubs sit on sheets E and F in ClubCrests (cells and assets/ui/crest-map.csv).
  Those sheets aren't drawn yet, so CREST_IMAGES E/F = "" and the clubs show the shirt-coloured
  badge (the existing fallback). Draw CRESTS_E (16) and CRESTS_F (12), upload, set the two ids in
  StickerBook and StickerServer. (CRESTS_D's 13 empty cells are blank in the picture, so not used.)
- VENUES: a line for each new club (variants 52-79). Season.setup now splits the clubs into three
  equal divisions by strength (17 each with 51 clubs, as before; odd ones go in Division 1); the
  10 wee local clubs are still the 10 weakest, so server cups still fill with them.
- Packs: odds still come from packDraw (no change to the rules), but there are many more 2-star
  cards, so a 5-star is now 0.88% a card (was 1.42%) and 4-star 10.2% (was 14.1%).
- Existing clubs' best players (gold stars, Team of the Week) are unchanged. A page someone had
  finished (e.g. Spurz, now 30) shows gaps again, but a gold star already won is kept.
  The weekly Team of the Week rotation now cycles 79 clubs, so this week's eleven change.
- Avoided on purpose: Mason Greenwood (kids' game). Not added (club unclear): Benzema, Darwin Nunez.
- New offline test tests/roster.lua (in check.sh): no duplicate clubs/keys/names, every club has a
  VENUES line, crest cell, kit, formation, gold star and a full side, stats 1-99, odds add to 100%
  and match 200,000 draws, every club turns up in a season division.
- Checked offline: Luau compile; roster, testgrounds, testcareer, cards, badges, runtime pass.
  tests/competitions.lua already failed on main (its workspace mock has no GetAttribute, then
  archLog is nil at line 201); same failure with and without this branch.

## Shorter matches (branch shorter-matches)
Not checked in Studio yet. Kids' note (18 Dec): "the matches take too long". Only what is shown
and for how long changed: results, the engine and the server are untouched (StickerServer,
MatchEngine not changed).
- All the numbers are in MATCH_PACE at the top of StickerBook (NORMAL, FAST, and the team talk,
  SUBS panel and your-shot waits). "A bit longer/shorter" = change lineMin/lineMax, goal,
  quietEvery there. (CLAUDE.md's old READ_TIME / MATCH_SPEEDS / BREAK_WAIT are gone.)
- NORMAL: minute 0.12 -> 0.08 s; a commentary line stays up 0.8 s + 0.02 s a letter (why line
  counts half), 1.6-2.4 s (build-up steps were 1.4 s, saves/misses/injuries 1.8 s); only 1 in 3
  quiet spells gets a line (was every one, 1.7 s each); build-up lines shown: the last 2 before
  a goal, 1 before your shot/save, 1 before the engine's long moves that are saved or missed,
  0 before other saves/misses (the shot line says it). Left-out lines change nothing.
  GOAL card 3.8 -> 2.6 s, then 0.6 s (was 1.5) before kick off; replay kept (about 2.5 s);
  celebration capped at 1.8 s (MatchDay scene.celebrate(e, key, fast, seconds): new 4th
  argument; was about 2-2.5 s); in 3D the save/miss animation counts towards the line's time.
- Half time carries on by itself after 10 s (was 30 s) unless the panel is touched (then it
  waits, as before). Team talk 15 -> 12 s. SUBS panel mid-match 30 -> 20 s if untouched.
  Your shot: 15 s to tap a spot (was 30), 8 s to press SHOOT (was 12). Your save unchanged.
- FAST: minute 0.04 s (3D was held at 0.08), lines 0.6-0.9 s, no quiet lines, 1 build-up line
  before a goal or your shot/save, none before other chances, GOAL card 1.3 s (was 1.6),
  no replay (as before), quick celebration, half time 6 s.
- Server: MATCH_STEP 5 and HALF_TIME_LIMIT (240 s in the code, not 180) unchanged. The longest
  client waits without a server call are now shorter than before, so nothing finishes early.
- Estimates, KICK OFF to FULL TIME (500 engine matches timed with the client's rules; your shots
  and saves taken in about 8 s each; half time left alone):
  NORMAL flat 3:07 -> 2:00, NORMAL 3D 3:37 -> 2:16, FAST flat 1:03, FAST 3D 1:11 (about 31 s of
  that is your 4-5 shots and saves a match).
- Checked offline only: Luau compile and analyze (no new warnings); tests (same results as main:
  competitions fails on the GetAttribute mock, runtime on MatchDay.start's Connect); a scratch copy
  of tests/runtime.lua with those mocks patched plays whole matches on the real match screen to
  FULL TIME (flat, no 3D or your shot in the mock, team talk included, nobody pressing): NORMAL
  163 s -> 90 s average over 20, FAST 81 s -> 40 s, SKIP at once and after 40 s both reach FULL
  TIME with CONTINUE, the half-time sub/style test still passes.
- Not checked: anything in Studio, how readable 1.6-2.4 s lines are for the kids, the 3D view
  (replay, capped celebration), your shot/save timeouts, phones.

## Legendary pack (branch legendary-pack)
Not checked in Studio yet. Mark's call (18 Dec): a Legendary Pack, COINS ONLY (never Robux), fair play rule kept.
- Price 3500 coins (LEGEND_PACK_PRICE, top of StickerServer; was 1000 until the player-market branch, about 4-5
  hours of playing; a normal pack is 150). Testers get nothing extra.
- (PACKS layout replaced on branch pack-tiers: see Pack levels.) PACKS screen, a new bottom row: gold LEGENDARY PACK / 3500 coins (BuyPack "legend": the server checks
  and takes the coins, adds 1 to profile.legendPacks; saved, old saves 0), OPEN LEGENDARY (n) (OpenPack
  "legend", the normal OPENING stage), LEGENDARY ODDS. Buying and opening are separate (like normal packs).
  The desktop panel is now 372 tall (was 300); on phones the rows are packed tighter (phone L table).
- Coins can be bought with Robux, so the buy button is hidden (and BuyPack "legend" refused) when
  randomOk is false, with "Legendary packs aren't sold where you live." Opening one you already own is
  still allowed. (Normal BUY A PACK with coins was never blocked by randomOk; left as it was.)
- Cards (Data.legendDraw, FootballData): each of the 5 drawn on its own, out of 100: LEGEND 5, TEAM OF
  THE WEEK 15, 5-star 15, 4-star 30, 3-star 35 (a player inside a star level by the usual weights).
  Shiny 1 in 5 (Data.LEGEND_SHINY_CHANCE 0.20; normal packs 0.10). 4-STAR PROMISE (Data.legendPack): if
  no card is 4-star or better, the last card is swapped for a 5-star (1 in 3) or 4-star (2 in 3)
  (Data.LEGEND_TOP). That happens in about 0.5-1.5% of packs, depending on this week's Team of the Week.
- ODDS: Data.legendOdds(week) must match legendDraw/legendPack: change one, change the other. The ODDS
  screen has a LEGENDARY PACK ODDS / NORMAL PACK ODDS button; the legendary table shows the per-card rows
  plus the promise line with this week's swap chance and the swapped-in card's odds.
- Opening: same reveal stage and grade effects, plus the wrapper and strip tinted gold, gold beams/burst
  behind the pack (gradeShow 3) and a ★ LEGENDARY ★ label under the pedestal; headings say LEGENDARY PACK.
  Gold stars and the album update after it as for normal packs (same server code path).
- Checked offline only: Luau compile and analyze (no new warnings); tests/roster.lua (200,000 cards per
  week for 2 weeks match legendOdds within 0.1%, every one of 40,000 packs has a 4-star+, swap rate
  matches); new tests/legendpack.lua (in check.sh, real StickerServer: blocked without randomOk, 999
  coins refused, 2500 -> 1500 -> 500, normal pack price unchanged, save/load, old and bad saves = 0,
  4000 packs keep the promise (prices in the test updated to 3500 on the player-market branch), shiny 19.7%, gold star after a page is completed); playermanager,
  testcareer, cards pass; runtime fails at MatchDay.start's Connect as before. A scratch copy of
  tests/runtime.lua (mocks patched, not in the repo): PACKS on the computer board and phone boards
  760x390, 844x390, 760x430 (insets 44 and 58), sold and not sold: every panel item inside the panel,
  no buttons overlap; both ODDS tables inside the screen; buying through the button; opening 2 through
  OPENING (OPEN ANOTHER, then DONE); the legendary reveal (gold wrapper and strip, label).
- Not checked: anything in Studio, how the gold button, odds table and gold opening look, a real phone,
  the blocked-country view.

## Live game (18 Dec 2026, 22:39)
- Published as version 71: 488 new stickers and 28 new clubs (Lionel Messy, Ronaldough...), player-manager
  card, shorter matches (MATCH_PACE), tutorial (HOW TO PLAY), tap-to-sprint, coins-only Legendary Pack.
- Checked in Studio: YOUR PLAYER pick (ST) and his card; he scored in a match (14 XP after it); tutorial
  steps 1-2 and BRILLIANT after a pack; new clubs in a pack; a normal match ~2.5 min with auto half
  time; sprint 16->32 on a tap; Legendary Pack bought (2320->1320 coins) and opened (gold, LEGENDARY).
  No errors in Output.
- Not checked: phones, 3D view with the new timings, a brand-new account tutorial end to end,
  crest sheets E/F (GPT to draw; plain badges till then).

## Player market (branch player-market)
Not checked in Studio yet. Mark (18 Dec): "a player market where you can make trades or buy new cards for coin".
Coins only: no Robux anywhere in the market. Testers pay like anyone.
- Side menu: TRADES is now MARKET (one screen, two tabs: BUY and TRADE & SELL). show("TRADES") still works
  and opens the TRADE & SELL tab. MARKET has its own phone layout (TRADES was DESK_ONLY; it isn't any more).
- PRICES (one table, Data.MARKET_PRICES in FootballData, with the maths in its comment). Earnings basis: a win
  pays about 50-75 coins (10 playing + 30 win + 5 a goal + gate money), about 15 matches an hour, so roughly
  500-1000 coins an hour. Mark asked to "stretch the play time a little", and for a 5-star to cost more:
  | | coins | about |
  |---|---|---|
  | 1-star | 75 | 5-10 min |
  | 2-star | 150 | 10-15 min (a pack) |
  | 3-star | 400 | 25-50 min |
  | 4-star | 1200 | 1.5 hours |
  | 5-star | 6000 | 6-12 hours |
  | REFRESH NOW | 150 | once a list |
  | normal pack (PACK_PRICE) | 150 | was 100 |
  | Legendary Pack (LEGEND_PACK_PRICE) | 3500 | was 1000, 4-5 hours |
  Wins needed (at ~60-75 a win): 4-star about 16-20 wins, 5-star about 80-100 wins, pack 2-3 wins.
  Coin rewards themselves are unchanged. Selling spares pays 3-100 since 22 Dec (SELL_PRICES 3/6/12/30/100, was 2-20): selling
  every card of a pack brings back about half a MATCHDAY PACK at most (tests/packtiers.lua), so buying to sell never pays.
- BUY tab = your own transfer list: 12 normal player stickers (never LEGEND, TEAM OF THE WEEK, GOLD, academy,
  starters or ME cards: Data.marketOk). Slots: 6 x 1-2 star, 4 x 3-star, 2 x 4-star; about 1 list in 4 has a
  5-star in place of the second 4-star (Data.MARKET_FIVE_STAR 0.25; 103 of 400 in the test). Slots 1, 2, 3 and
  7 look for a card you don't own (NEW badge; OWNED otherwise). Best first.
- A new list every 6 hours UTC (Data.MARKET_PERIOD; 00/06/12/18). Data.marketList(userId, period, refreshes,
  owned) uses its own Park-Miller random numbers, so a seed always gives the same list. The server saves the list
  it made (profile.market = { period, refreshes, keys, bought }), so it's the same after rejoining and buying one
  doesn't change the rest. Each card can be bought once a list (SOLD after). REFRESH NOW: 150 coins, once a period.
- Server (ClubAction): "market" (look), "marketBuy" {slot, key} (the key must be the one in that slot of YOUR
  saved list; price from the server; coins checked; adds a plain copy, never shiny; checkGold after; saves at once
  if saving is on), "marketRefresh". Every ClubAction answer now carries `market` (items with slot, key, stars,
  price, sold, owned; secondsLeft; refreshPrice; canRefresh).
- Not a paid random item: you see the card and the price before paying. Coins can be bought with Robux, but the
  market isn't blocked by randomOk (fixed price, not random).
- Screen: "NEW LIST IN 3h 12m" (changes at most every 20 s, no flashing; a new list loads by itself at 0),
  REFRESH NOW 150 COINS, a note line (answers from the server), then a scrolling grid of cards (makeCard) with
  NEW/OWNED badge, name, club, stars and price, BUY n (yellow if you can afford it) or SOLD.
  GONE 24 Dec 2026 (Mark: "I don't like the timer. It makes me feel predatory."): the market clock and FREE PACK IN in the header. Don't add one back.
  Note (old): the fair play rule says "no countdown timers"; this one was asked for by Mark's brief and only says when
  the next list comes. Remove MarketClock if it feels like pressure.
- TRADE & SELL tab = everything TRADES did (post a spare = OFFER, REQUEST/ACCEPT on the board, REFRESH,
  WITHDRAW; tradeOk/swapBlocked/SWAP_BLOCKED unchanged; only plain spares can be offered; ME cards never) plus
  SELL 1 on every spare row and SELL ALL SPARES (same server "sell"/"sellall": keeps one, keeps the listed spare).
  The swap notice now says "Open MARKET > TRADE & SELL to review."
- Legendary Pack art (GPT, art/legendary-pack-wrapper, copied into assets/ui/pack-reveal/legendary; ids in
  docs/art/roblox-asset-ids.md): PACKS shows the sealed pack (105345774100506) beside the normal pack (desktop:
  normal 552,50 320x480, legendary 886,140 176x264 with a LEGENDARY PACK label; phone: the art column split, normal
  on top). A legendary opening uses the open wrapper (107885270939143) and its seal (127910728337275), white (the
  gold tint is gone), same 232x348 / 232x55 layout and tween. Normal packs unchanged.
- Checked offline only: luau-compile; tests/market.lua (new, in check.sh: 10964 checks: prices, what can be
  listed, 400 periods each deterministic and different, 6/4/2 mix, 5-star rate, NEW slots, no coins refused,
  buy plain + SOLD/OWNED, can't buy twice, 8 made-up buys refused, server price used, save/load keeps the list and
  SOLD, old/bad/old-period saves, refresh 150 once a period, new period, gold star after buying a club's last card,
  testers pay, selling, ME never sold); legendpack (3500/150 prices), playermanager, roster, testcareer, cards,
  badges, testgrounds, competitions pass. tests/runtime.lua still fails at MatchDay.start's Connect as before. A
  scratch copy of tests/runtime.lua (mocks patched, not in the repo): MARKET on the computer board (1080x600) and
  phone boards 760x390, 844x390, 760x430, 900x414: 12 cards, every item inside its parent, no buttons overlapping,
  BUY through the button (coins taken, SOLD, OWNED), REFRESH (then REFRESHED THIS TIME), tabs, OFFER, WITHDRAW,
  SELL; PACKS on the same boards with the legendary art inside; legendary reveal uses the new wrapper and strip.
- Not checked: anything in Studio (how the grid, badges and countdown look, the Legendary art on PACKS and in the
  reveal, a real phone), two players trading through the new tab, the list rolling over at 6 hours live,
  real DataStores.

## Live game (18 Dec 2026, 23:01)
- Published as version 73: player market (BUY list + TRADE & SELL), packs coins only (150), Robux shop
  coins and looks only, Legendary Pack 3500 with GPT's purple-and-gold art, market prices (1*75 2*150
  3*400 4*1200 5*6000, refresh 150).
- Checked in Studio: market list, bought a 3-star for 400 (1320->920, SOLD, OWNED), Trade & Sell tab,
  Packs screen with both packs, Robux shop without packs. No errors.
- Not checked: opening a Legendary Pack with the new wrapper, a real two-player swap, the 6-hour list
  roll-over, phones.

## Pack levels (branch pack-tiers)
Not checked in Studio yet. Mark (18 Dec): "there should be a few different levels before the [legendary]... rare,
extra rare, whatever". Four packs, all COINS ONLY (never Robux), fair play rule kept. Testers pay like anyone.
- One table to tune: Data.PACK_TIERS in FootballData (id, name, price, save field, shiny, kinds = weights out of
  1000, promise, top = the swapped-in card). StickerServer reads its prices from it (PACK_PRICE / LEGEND_PACK_PRICE
  are now taken from it); the ODDS screen reads the same table, so odds and draws can't drift apart.
  Data.tierDraw / tierTopDraw / tierPack / tierOdds(id, week) do all four; legendDraw/legendPack/legendOdds are
  wrappers (same Legendary odds as before). Unknown ids = MATCHDAY.
  | pack | coins | shiny | LEGEND | TOTW | 5-star | 4-star | 3-star | 2-star | 1-star | promise |
  |---|---|---|---|---|---|---|---|---|---|---|
  | MATCHDAY (id normal, the old pack) | 150 | 10% | 1% | 5% | 0.90% | 10.14% | 35.98% | 27.98% | 19.01% | none |
  | SILVER (silver) | 600 | 12% | 0.5% | 2% | 4.5% | 20% | 45% | 28% | - | one 3-star+ (swap: 4-star 1 in 5, 3-star 4 in 5) |
  | GOLD (gold) | 1500 | 15% | 2% | 8% | 8% | 32% | 50% | - | - | one 4-star+ (swap: 5-star 1 in 4, 4-star 3 in 4) |
  | LEGENDARY (legend) | 3500 | 20% | 5% | 15% | 15% | 30% | 35% | - | - | one 4-star+ (swap: 5-star 1 in 3, 4-star 2 in 3) |
  MATCHDAY's star rows come from packDraw's sticker weights (unchanged). The swap happens in about 0.17% of Silver,
  3.1% of Gold and 0.5% of Legendary packs (this week; it moves a little with the Team of the Week).
  Per card on average: MATCHDAY 2.55 stars (17% 4-star+), SILVER 3.05 (27%), GOLD 3.64 (50%), LEGENDARY 3.92 (65%).
  CHANGED 22 Dec (Mark OKed it): the numbers in this table are the old ones; Data.PACK_TIERS and
  Data.MATCHDAY_LEGEND / MATCHDAY_TOTW have the new. Prices stay. The dearer packs are now better value for LEGENDs and
  5-stars, MATCHDAY still gives the most cards. Measured income: ~1000 coins an hour. What it was before:
  Coins a card: 30 / 120 / 300 / 700, so the cheaper packs are still the best value per coin (nothing pushes kids
  to the dear ones); the dearer ones are just better cards, and the Legendary has by far the most LEGENDs, Team of
  the Week, 5-stars and shinies. At ~500-1000 coins an hour: Silver about 40-70 min, Gold 1.5-3 hours, Legendary 4-5.
  Team of the Week is the 11 best-of-club players that week: some weeks a few are from wee clubs with fewer stars,
  so "no 1-star players in Silver" means the player cards.
- Saves: profile.packs = MATCHDAY (free hourly, streak and cup prize packs all still this),
  profile.silverPacks, profile.goldPacks (new, old saves 0, bad values 0), profile.legendPacks = LEGENDARY (as before).
  stateFor also sends silverPacks, goldPacks and tiers = { id = { owned, price } }.
- Server: BuyPack(kind) "silver"/"gold"/"legend": refused without randomOk (coins can be bought with Robux) or
  without enough coins; price only from the table. BuyPack(nil/anything else) = MATCHDAY 150, never blocked by
  randomOk (as before). OpenPack(kind) opens that level from its own count (allowed without randomOk: already
  bought); the answer carries tier = id (legend = true still for the Legendary).
- PACKS screen: a row of four columns, cheapest to dearest: name, art (Matchday and Legendary have GPT's art;
  Silver and Gold are the Matchday picture tinted silver / gold until GPT's Round 4 art is uploaded: set
  SILVER_PACK_IMAGE / GOLD_PACK_IMAGE and PACK_ART.silver*/gold* in StickerBook and the tint goes), what's in it
  (computer only), price, "You have n", BUY + OPEN, ODDS. Top row: Coins, note line, ROBUX SHOP, PACK ODDS /
  DETAILS (phone: ALL ODDS). Not sold: the BUY spot says "Not sold where you live" and the note says so.
  Old button names kept (OpenPack for the tutorial, PackArt, LegendPackArt, BuyLegend, OpenLegend, LegendOdds);
  new: BuySilver/OpenSilver/SilverOdds/SilverPackArt and the Gold ones, columns Pack_<id>.
- ODDS: title "<PACK> ODDS", per-kind table, the promise line in the pack's colour, tabs MATCHDAY / SILVER / GOLD /
  LEGENDARY at the bottom next to BACK. Rows shrink a little on phones when the table is long. Phone wording of the
  intro and promise is shorter.
- Opening: revealPack(cards, kind) (true = legend still works). Silver/Gold: the normal wrapper and strip tinted
  silver/gold, a silver/gold glow and beams behind the pack, and "★ SILVER PACK ★" / "★ GOLD PACK ★" under the
  pedestal; headings say SILVER PACK / GOLD PACK. OPEN ANOTHER opens the same level.
- Checked offline only: luau-compile and luau-analyze (no new warnings); new tests/packtiers.lua (in check.sh):
  each level's odds add to 100% and match 200,000 cards drawn (weeks 3 and 7, within 0.25%), every one of 40,000
  packs a level keeps its promise and the swap rate matches the screen, the Legendary and Matchday odds are exactly
  as before, each level is clearly better a card than the one before, prices 150/600/1500/3500, blocked without
  randomOk (Matchday not), 599/1499 refused, a sent price ignored, testers pay, save/load, old and bad saves 0,
  opening uses only its own count (also without randomOk), 8000 Silver and 8000 Gold packs through the server
  (promise every time, shiny 11.9% / 15.0%). roster, legendpack (gold-star mock now patches Data.tierPack),
  market, playermanager, testcareer, cards, badges, testgrounds, competitions pass; runtime fails at MatchDay.start's
  Connect as on main. A scratch copy of tests/runtime.lua (mocks patched, not in the repo): PACKS and all four ODDS
  tabs on the computer board (1080x600) and phone boards 760x390, 667x375, 844x390, 760x430, 900x414, 932x430
  (632x346 to 719x386), sold and not sold: every item inside its parent, no buttons overlapping, a rough text size
  check (1562 labels), columns in price order, BUY silver through the button (2000 -> 1400), gold refused with the
  note, tabs, opening Silver twice (OPEN ANOTHER, then DONE) and Gold with their labels, tinted wrappers and glow.
- Not checked: anything in Studio, how the four columns, tinted art, odds tabs and silver/gold openings actually
  look, a real phone, the blocked-country view, real DataStores.
## Derby matches (branch derby-matches)
Not checked in Studio yet. Mark (18 Dec): "Rivalry matches. When the boys play each other, it's flagged as a
derby, bigger crowd, double coins for the winner." Every challenge is between two players on the same server,
so every challenge is a derby (Roblox friends or not). All decided on the server (settleDerby in StickerServer).
- Numbers (top of StickerServer): DERBY_PAY_MULTIPLIER 2, DERBY_DOUBLES_PER_DAY 5 (per pair, UTC day),
  DERBY_CROWD_RATING 100 (90+ is a sellout); DERBY_INTRO_SECONDS 3 (beside broadcast).
- Pay: the winner's match coins (playing + win + goals, never gate money) are doubled. Challenger win:
  2 x (10 + 30 + 5 a goal) = 80 + 10 a goal. Defender win: double a normal win (80 + 10 a goal) instead of the
  old +15. Draw: normal pay (challenger 20 + 5 a goal, defender +15). Loser: normal pay.
- Anti-farming: double pay at most 5 times a UTC day for each pair (counted only when doubled, kept in both
  saves, the higher count wins). After that a win pays as normal (defender back to +15) and the winner is told
  "Double derby coins used up for today (5 a day v <name>): normal pay." The 10 s match cooldown still applies.
- Record per pair: profile.derbies[tostring(otherUserId)] = { w, d, l, name, day, doubles } and
  profile.lastRival (saved; old saves = none; cleanDerbies keeps at most 50, bad numbers = 0).
  stateFor sends derby = { records, rival }.
- Screens: match screen caption "DERBY DAY: <challenger club> v <defender club>", the clock says DERBY DAY
  before kick-off, commentary opens with "It's derby day! ...". Full-time card verdict "DERBY WINNER!" when the
  challenger wins; news lines "DERBY WINNER! Double coins: +n extra." (or the cap line) and
  "Derby record v <name>: W-D-L". Defender (no match screen): notices "DERBY DAY! ... challenged you ...",
  "DERBY WINNER! Double coins." (or the cap line), "Your derby record v <name>: W-D-L".
  Challenge prompt (set on each player's own screen in tidyPrompts): "DERBY: Challenge <club>" /
  "Your derby record v <name>: 2-1-0". Club screen: an extra line "Derby record   v <name>: W-D-L" for the
  most recent rival (shrinks to fit; rows a bit closer on the computer board with 11 lines).
- Crowd: the host ground's seats fill to 100% and its model gets the "Derby" attribute for as long as the big
  screen takes to play the match (feedSeconds, even with no big screen), then back to the normal fill. Fans on
  a Derby ground bob higher and more often (same slow wave, no flashing). Big screen: "DERBY DAY: A v B" for 3 s,
  Phase "DERBY" at the start, then every line starts "DERBY". Changing the team mid-derby sets the normal crowd
  early (those calls weren't touched).
- Testers: nothing extra.
- Checked offline only: luau-compile; tests/derby.lua (new, in check.sh, 236 checks: challenger win doubled,
  defender win doubled instead of +15, draws normal, the 5-a-day cap both ways with notices, the pair count in both
  saves, crowd full then normal, an older derby's timer not emptying a newer one, records mirrored, state for
  Club/prompt, save/load, cap still on after rejoining, new day doubles again, bad/old saves); roster,
  playermanager, market, competitions pass. tests/runtime.lua fails at MatchDay.start's Connect as on main.
- Not checked: anything in Studio, the client screens (caption, DERBY WINNER card, Club line, prompt text, cheer)
  even in the mock, two real players, phones.
## Create your club (branch new-club-setup)
Not checked in Studio yet. Mark (18 Dec): "when you first join the game, you should be prompted to create your team. Not go
straight into it and then have to edit it afterwards. You get to pick your kit, your badge, your team name, your stadium name."
- CREATE YOUR CLUB wizard (screens.NEWCLUB in StickerBook, one block just before HOW TO PLAY). Shown on the very first join,
  before YOUR PLAYER and the tutorial. Whole board (no side menu, no close button: setWide in show). Top: CREATE YOUR CLUB,
  "Step n of 5: <STEP>" and five dots; a big question; live preview on the left, choices on the right (scrolls on a phone);
  big buttons along the bottom: BACK (not on step 1), SKIP, SKIP ALL (computer: "SKIP ALL, JUST PLAY"), NEXT / LET'S PLAY!.
  1. CLUB NAME "What's your club called?": name box (starts as "<DisplayName> FC") + "Or tap an idea:" (<DisplayName> Rovers,
     <Place> Athletic, <DisplayName> United, <Place> Wanderers; never a league club's name). NEXT = ClubAction "clubName"
     (same rules, filter and one-try-a-minute as RENAME); a refusal shows the server's reason and stays on the step.
     Unchanged name = no rename.
  2. BADGE "Pick your club badge": LOGO (the 16 presets, Badge.preset), SHAPE (first 12), MAIN COLOUR (field), LOGO COLOUR
     (symbol), SURPRISE ME!; big live badge. Saved with "style".
  3. KIT "Pick your home kit": SHIRT (sleeves and socks follow), 2ND COLOUR (trim), SHORTS, PATTERN; free colours only (1-12);
     live preview on your own player (meEntry) turning in a ViewportFrame. Saved with "kitStyle". If the home shirt matches the
     away or keeper shirt they quietly move to another colour (server rule). Away/keeper: CLUB STUDIO later.
  4. STADIUM "Name your stadium": STADIUM (Data.places) + ENDING (Data.ends), preview "ORCHARD ROAD", "Home of <club>".
     Saved with "style".
  5. DONE "Your club is ready!": badge, kit, "Welcome to <Club>!", "Home ground: <venue>", "Next: pick where YOU play in your
     team." LET'S PLAY! = "clubSetup" "done", then YOUR PLAYER (if no position yet) and the tutorial, as before.
- Phones: the wizard's own simple pickers on both boards (the full Kit Designer / Badge Studio buttons lead back into Club
  Studio, so they weren't reused as they are; the same saved style fields and server actions are).
- The server allows one design change every 5 s: the wizard waits out the rest before saving (and retries once on "Wait a
  moment"), and 0.3 s between two requests (ClubAction's quarter-second throttle).
- Saved as it goes: each NEXT saves its part, then ClubAction "clubSetup" n (profile.clubStep 1-5, saved). Leaving half way =
  the wizard starts at that step next join. profile.clubCreated (saved, default false); stateFor sends clubCreated (flag or
  played > 0) and clubStep. Old saves without the field: done if they've played a match or renamed (nameText), so they never
  see it. Nothing new costs anything; no new rules.
- OpenManagerEvent (walking to your sign) doesn't replace the wizard.
- "Make sure it follows through into the game" (Mark): every place that draws YOUR club, checked in code:
  header badge + name (applyState/relayout: manager.style, clubName); Club screen; cards of your starting lads, academy and
  player-manager (kit via ourStrip, name via clubNameOf); Squad kit view (ourStrip + Badge.rects); match scoreboard, ON THE BALL
  picture and full-time card (server payload homeKit/homeKeeperKit/homeCrest = profile.style); 3D match view (MatchDay: same
  payload, stadium from venueFor); ground: sign, boards, centre circle, flags, dugouts, big screen (buildGround: crest key,
  crestRects, home strip, Data.venue, clubName; rebuilt on every "style"/"kitStyle"/"clubName"); Season table and league TV
  (your row by manager.style); cups (names from the live server snapshot); challenges (challenger badge on the owner's screen:
  vp.style); avatar kit (dressKit: p.style); fireworks (home kit).
  FIXED: the badge corner of your own lads' cards (starters, academy, player-manager) showed the old teal starter kit bands
  (Crests.mount fallback on Data.MY_KIT): now your designed badge (cardCrest, scaled, cached per design).
  FIXED: your own row in the Champions League table now uses your current badge and name (the table's copy comes from your
  last team snapshot, so it could be old).
  Left as is: academy cards still say "ACADEMY 1-4" in the club slot (their edition label); other servers' CL draw shows your
  badge as of your last match or leaving; league clubs on crest sheets E/F still have plain kit-colour badges until GPT
  draws them (that's the "different logos" on some league clubs).
- Checked offline only: luau-compile and luau-analyze (nothing new but Roblox globals); tests roster, playermanager, market,
  legendpack, badges, cards, testcareer, testgrounds, competitions pass. A scratch copy of tests/runtime.lua (not in the repo):
  server (new player defaults, bad steps refused, step and done saved across a rejoin, old saves: matches/renamed = done,
  nothing = wizard) and the wizard through its buttons on the computer board (1280x600) and phone boards 760x390, 844x390,
  760x430, 900x414: every item inside its parent, no buttons overlapping, empty / too short / filtered names refused with
  the reason, idea button, rename, badge, BACK, kit with the clash fix, stadium "ORCHARD ROAD" (saved inside the 5 s wait),
  welcome card, LET'S PLAY -> YOUR PLAYER, SKIP, leaving at step 2 and rejoining there, SKIP ALL; player-manager card badge
  = your badge, a league card keeps its crest. 233 checks.
- Not checked: anything in Studio (how it looks, the kit preview turning, the 5 s wait feeling slow on a quick NEXT, the
  streak card on top on the first join, the real Roblox filter, a real phone), the CL table fix on a live week, the tutorial
  starting after LET'S PLAY for someone who already has a position.

## Luau local limit (18 Dec 2026)
- StickerBook's main chunk is near Luau's 200-local limit (compile error "Out of local registers").
  New screens go inside their own (function() ... end)() block, not a bare do...end (a do block
  shares the chunk's registers). The CREATE YOUR CLUB wizard is wrapped that way.
## Club screens tidy (branch club-screen-tidy)
Not checked in Studio yet. Mark (18 Dec): "a really overcrowded scene. It's running off the edges".
Layout only: same buttons, same names (HowToPlay, TilePlay/TilePacks/TileGround, YourPlayerCard,
YourPlayerButton, ClubNameInput, RenameClub, WearKit, Celebrations), same actions.
- CLUB, computer: left panel ClubInfo = your badge + club name (shrinks to fit) + key facts (Manager,
  Formation, Played, Won/Drawn/Lost, Coins, Login streak, Trophies) + a MORE line (squad, stickers,
  packs to open). Centre YouPanel = your card (176 wide) + level line + XP bar + YOUR PLAYER.
  Right = the three picture tiles, RECENT RESULTS under them (up to 5-6 rows, opponent names shrink to
  fit). HOW TO PLAY sits top right beside the title (the tour still finds it by name).
- CLUB, phone: one scrolling sheet (ClubScroll). First screenful: facts (left) + tiles (right); scroll
  down for your card (tap it for YOUR PLAYER) and RECENT RESULTS.
- Facts come from clubFacts() inside screens.CLUB: one entry per row { label, value, name }. The derby
  record goes in at the "DERBY ROW" comment (name it DerbyRow); 8 rows fit on every board (checked with a
  long rival name), and the phone panel grows if there are more.
- CLUB STUDIO: sections on a grid, all buttons 328 x 40 on the computer: YOUR CLUB (name box + RENAME,
  DESIGN CLUB BADGE), KITS (DESIGN TEAM KITS, WEAR KIT), GROUND (STADIUM, ENDING, PITCH, SEATS),
  EXTRAS (GOAL CELEBRATIONS); right: your badge, the ground's name, APPLY DESIGN; message line under.
  Long button words shrink to fit. DESIGN is no longer DESK_ONLY: phones get the same sections in two
  columns on a scrolling sheet (StudioScroll), with the message line on top.
- New helpers live inside the screen functions (no new top-level locals: StickerBook is near Luau's
  200-local limit).
- Checked offline only: luau-compile; tests playermanager (3390), market (10964), roster pass;
  tests/runtime.lua still stops at MatchDay.start's Connect as before. A scratch copy of tests/runtime.lua
  (not in the repo) measured every element on CLUB and CLUB STUDIO with a busy save (24-letter club name,
  1234567 coins, 128-day streak, 8 results) on the computer board and phones 760x390, 844x390, 760x430,
  900x414 and 844x390 / 760x390 with a 58 px top bar. Before: computer 0 found; Club on phones 4-10
  problems each (RECENT RESULTS label running out of its box, the level line under HOW TO PLAY, result
  lines cut off, streak wrapping); Club Studio on phones was the shrunk computer board, all 16 words at
  9-11 px. After: 0 outside a panel or the screen, 0 overlaps, 0 cut off, nothing under 11 px on all 7
  boards (with and without matches, and with a derby row). Same buttons on every board; 13-14 pressed on
  each board and all go where they did before.
- Not checked: how it looks in Studio (real Gotham widths, the picture tiles, the scroll on a real
  phone), the badge preview size on phones, the YOUR PLAYER screen and other screens (unchanged).
## Achievements (branch achievements)
Not checked in Studio yet. Mark (18 Dec): "First hat-trick", "Ten clean sheets", "if you beat a team 3 times better than
you, GIANT KILLER achievement", then "expand that" (a JUST FOR FUN set of daft ones). 49 in all: 32 proper, 17 fun.
- New ModuleScript src/Achievements.lua -> ReplicatedStorage, named exactly `Achievements` (the server checks and pays,
  the client reads the list for the screen). Missing = no achievements, everything else runs. Save the place after adding it.
- Earned by playing only, each pays ONCE (coins 10-300, four give a pack). All of them together: 5015 coins and 4 packs,
  spread over many hours (earnings are ~500-1000 coins an hour), so they don't upset the market/pack prices.
- GIANT KILLER rule: a team's rating = its starting eleven's average overall as they take the field (strength() in
  StickerServer: levels and the player-manager in, 25% off anyone out of position), taken at KICK-OFF for both sides
  (live.ratings). Win (not draw) against a team rated 10+ above yours = GIANT KILLER; 15+ = SUPER GIANT KILLER (both if
  15+). Why 10/15 and not 15/25: league clubs only go from 55.8 (Dungannon Swiftlets) to 85.9 (Not So Real Madrid) and the
  starting lads are 75.5, so 25 can never happen and 15 is only possible with a weak/jumbled side. 10 points is about two
  star levels; starters beat the top clubs about 1 time in 10 (2000 sims: NSRM 10%, Arsenull 11%). Numbers:
  Ach.GIANT_GAP / SUPER_GIANT_GAP at the top of Achievements.lua. The pop-up says "You beat a team rated 86 with a team rated 75!".
- Saved in the profile (same UpdateAsync revision save): profile.achievements = { [id] = unix time earned } and
  profile.stats (counters: goals, cleanSheets, wins, winStreak/best, homeWinStreak/best, hatTricks, thrashings, comebacks,
  lastGasps, giantKills, superGiantKills, shotsScored, savesMade, derbyWins, cards, clFinals, and the fun ones).
  Bad saved values are dropped/cleaned (Ach.clean / cleanStats).
- Old saves: on the first join after this update (no achievements in the save) the counters are seeded from what the
  save shows (celebs.goals, record.won, the last 8 results for clean sheets/thrashings/run of wins/0-0s etc.) and
  everything the save proves (stickers, shinies, LEGEND, gold star, upgrades, name, kit, trophies, levels, streak) is
  granted and paid with ONE summary card ("WELCOME BACK, GAFFER! You've already earned 10 achievements... +750 coins",
  SEE THEM / GREAT!), not a pile of pop-ups.
- Server hooks (StickerServer, all `if Ach`): achieve(player, profile, quiet, line) checks and pays (Ach.check) and fires
  RemoteEvent `Achievement`. Called at full time (Ach.afterMatch, home side; your shots/saves only in your own normal
  matches), for the defender of a challenge (away side, counts as a derby), after opening a pack (PACK RAT, SNAP!),
  buying an upgrade, every ClubAction (kit, name, market buys = SHOPAHOLIC, swaps), on join (summary for old saves),
  Competitions pushState (cup/CL prizes) and ctx.clFinish (one line in Competitions.checkPrizes: reached the CL final).
  TakeShot: Ach.shotTaken (WHAT A SAVE! = your save, top row, left/right; CHEEKY CHIP = your shot scored top middle).
  DRESSED TO IMPRESS: the 1-second loop looks every 5 s for you at X >= 740 (League Arch) with WEAR KIT on.
  stateFor sends achievements = { earned, have (progress), total }.
- Other branches: derby wins = the larger of our own count (challenge wins) and profile.derbies[*].w (derby-matches
  branch) if it's there. YELLOW FEVER counts match events with kind "yellow" (or card "yellow") for your side, so it does
  nothing until the match-choices cards are merged (check the event names match then). Nothing needs Man of the Match.
  Not done (not server-checkable fairly): SPRINTER (sprint is client-only), TOURIST (tour is client-only).
- Screen: Club > ACHIEVEMENTS n/49 button (computer: under YOUR PLAYER; without the card: in the results header; phone:
  a yellow row at the bottom of the club list). ACHIEVEMENTS screen (own phone layout, not DESK_ONLY): "12 / 49 earned
  · 650 coins won", BACK TO CLUB, then a scrolling grid by category (5 columns computer, 3 phone). Earned = colour badge,
  tier-coloured edge, "✓ 18 Dec 2026" and the reward; locked = grey badge, a progress bar and "7/10". Uses the CLUB header
  bar until GPT draws one. The side menu lights CLUB.
- Badges are drawn in code (AchUI.badge): a circle with a tier rim (bronze/silver/gold), the category colour inside and
  the icon letters (e.g. GK, 85', ★). GPT art job: docs/art/GPT-ART-JOBS.md Round 5.
- Pop-up: one card at a time at the top of the screen, badge + ACHIEVEMENT UNLOCKED! + name + description + reward; grows
  in gently (none with Reduced Motion), no flashing, 4.5 s or tap. Queued: waits while a match or pack is playing, the
  full-time card or the streak card is up. Own ScreenGui (AchievementPopups, DisplayOrder 6, ZIndexBehavior Sibling) so
  the notice-layer ZIndex trouble can't happen. All client code is in one (function() ... end)() block before
  screens.CLUB (no new top-level locals: StickerBook is near Luau's 200-local limit).
- The list (id, name, tier, reward, what to do):
- GOALS:
  - `first-goal` First Goal (bronze, 25 coins): Your team scores a goal.
  - `hat-trick` Hat-trick Hero (silver, 100 coins): One of your players scores 3 in a match.
  - `goals-100` Goal Machine (silver, 150 coins): Your team scores 100 goals.
  - `goals-500` Golden Boot (gold, 300 coins + 1 pack): Your team scores 500 goals.
- DEFENCE:
  - `clean-sheet` Clean Sheet (bronze, 25 coins): Finish a match without letting a goal in.
  - `brick-wall` Brick Wall (silver, 150 coins): Keep 10 clean sheets.
  - `fortress` Fortress (gold, 200 coins): Win 5 home matches in a row.
- RESULTS:
  - `first-win` First Win (bronze, 25 coins): Win a match.
  - `on-a-roll` On a Roll (silver, 150 coins): Win 5 matches in a row.
  - `thrashing` Thrashing (silver, 100 coins): Win by 5 goals or more.
  - `comeback` Comeback Kings (gold, 200 coins): Win after being 2 goals down.
  - `last-gasp` Last-Gasp (silver, 100 coins): Score the winner in the 85th minute or later.
- GIANT KILLERS:
  - `giant-killer` GIANT KILLER (silver, 150 coins): Beat a team rated 10 or more above yours.
  - `super-giant-killer` SUPER GIANT KILLER (gold, 300 coins + 1 pack): Beat a team rated 15 or more above yours.
- COLLECTING:
  - `stickers-100` Sticker Collector (bronze, 50 coins): Collect 100 stickers.
  - `stickers-500` Sticker Hoarder (silver, 150 coins): Collect 500 stickers.
  - `stickers-1000` Sticker Superstar (gold, 300 coins + 1 pack): Collect 1000 stickers.
  - `first-shiny` Shiny! (bronze, 50 coins): Get your first shiny sticker.
  - `first-legend` Living Legend (gold, 200 coins): Get a LEGEND card.
  - `first-gold-star` Gold Star (gold, 200 coins): Fill a club's whole page to win its gold star.
- YOUR CLUB:
  - `ground-upgrade` Builder (bronze, 50 coins): Buy your first ground upgrade.
  - `max-stands` Sold Out (gold, 300 coins): Build your stands all the way up.
  - `kit-designer` Kit Designer (bronze, 25 coins): Design your own kit.
  - `club-name` What's in a Name (bronze, 25 coins): Give your club its own name.
- COMPETITIONS:
  - `server-cup` Cup Winners (gold, 300 coins + 1 pack): Win a Server Cup.
  - `cl-final` Big Night (gold, 250 coins): Reach a Champions League final.
  - `derby-win` Derby Day (bronze, 50 coins): Win a derby (beat another player's team).
  - `derby-10` King of the Derby (silver, 200 coins): Win 10 derbies.
- PLAYERS:
  - `player-lv5` Top of the Class (silver, 100 coins): One of your stickers reaches LV 5.
  - `me-lv10` Gaffer on the Pitch (silver, 150 coins): Your player-manager reaches LV 10.
- YOUR SHOT / YOUR SAVE:
  - `shots-10` Sharpshooter (silver, 100 coins): Score 10 of your own shots.
  - `saves-10` Safe Hands (silver, 100 coins): Make 10 saves as the keeper.
- JUST FOR FUN:
  - `super-sub` SUPER SUB (bronze, 30 coins): Off the bench and straight on the scoresheet!
  - `full-house` FULL HOUSE (gold, 50 coins): Every upgrade at your ground maxed out. Posh!
  - `bench-warmer` BENCH WARMER (bronze, 10 coins): Your team won without you. Rude!
  - `butterfingers` BUTTERFINGERS (bronze, 10 coins): Let in 5 in one match. Someone get the keeper some gloves!
  - `bore-draw` NIL-NIL BORE DRAW (bronze, 10 coins): A 0-0. Wake up, everybody!
  - `goal-fest` GOAL FEST (silver, 30 coins): 8 or more goals in one match. Bonkers!
  - `own-worst-enemy` OWN WORST ENEMY (bronze, 10 coins): Lost 5-0 or worse. Shake it off: next match!
  - `last-minute-larry` LAST-MINUTE LARRY (bronze, 20 coins): Score in the 90th minute. Cutting it fine!
  - `loyal-fan` LOYAL FAN (silver, 30 coins): Play 7 days in a row. True devotion!
  - `shopaholic` SHOPAHOLIC (bronze, 20 coins): Buy 10 players from the market. Big spender!
  - `pack-rat` PACK RAT (silver, 50 coins): Open 100 packs. That's a lot of wrappers!
  - `snap` SNAP! (silver, 30 coins): Three of the same sticker in one pack. Snap, snap, snap!
  - `dressed-to-impress` DRESSED TO IMPRESS (bronze, 20 coins): Walk to League Arch in your club kit.
  - `what-a-save` WHAT A SAVE! (silver, 30 coins): Tip one away from the top corner in YOUR SAVE.
  - `cheeky-chip` CHEEKY CHIP (silver, 30 coins): Score YOUR SHOT high down the middle. Cheeky!
  - `yellow-fever` YELLOW FEVER (bronze, 10 coins): 3 yellow cards in one match. Calm down, lads!
  - `zero-to-hero` FROM ZERO TO HERO (gold, 50 coins): Your player-manager reaches LV 30. Legend!
- Checked offline only: luau-compile of all changed files; luau-analyze (only the usual Roblox globals); new
  tests/achievements.lua (in check.sh, 440 checks: the list, giant-killer thresholds 9.9/10/15 and win-only, every one of the
  49 triggered by a crafted result or profile plus near-misses, no double payouts, retro grant on an old save with one
  summary card, save/load, bad saves, a new player gets nothing, 15 real matches through the server with your shots and
  saves, packs/upgrades/FULL HOUSE/market/kit through the real remotes, a challenge counting both sides); roster,
  playermanager, market, competitions, legendpack, testcareer pass. A scratch copy of tests/runtime.lua (mocks patched,
  not in the repo): the ACHIEVEMENTS screen on the computer board (1080x600) and a phone board (632x383): 49 tiles, every
  tile and everything in it inside, dates on the earned ones, "7/10" progress, the Club button count and it opens the screen.
  (tests/runtime.lua itself still fails as on main.) tests/derby.lua is on the derby-matches branch, not run here.
- Not checked in Studio yet: how the screen, badges and pop-ups look (computer and phone), the pop-up queue after a real
  full-time card, the summary card on a real old save, DRESSED TO IMPRESS walking to the arch, a real cup/CL prize,
  real DataStores, a real phone.
## Match choices, coin toss and cards (branch match-choices)
Not checked in Studio yet. Boys' notes (18 Dec): "bored just watching it for 2.5 minutes... a coin flip to see who
kicks off, and more choice"; then red and yellow cards, and Man of the Match. Only normal matches get the coin toss
and choices (kickOff's `interactive`); challenges, cups and Champions League ties stay automatic. Cards and Man of the
Match are in every match (they're in the engine).
- COIN TOSS (client only, looks only): after the team talk, HEADS / TAILS buttons (5 s, then HEADS for you), the coin
  spins about 2 s (FAST: half; reduced motion: no spin), "It's TAILS! You won the toss: you kick off!". The winner has
  the ball at kick off on the screen. Never sent to the server, never changes the match. MATCH_PACE.coinCall / coinSpin.
- QUICK CHOICES (server: MatchEngine, numbers at the top under QUICK CHOICES): up to 5 a match (CHOICES), not before
  minute 8 or after 87, at least 15 match minutes apart (CHOICE_GAP, about 25-35 s on screen), and no stop of any kind
  (your shot, your save, a choice) within 5 minutes of another (STOP_GAP; your shots and saves now obey it too). Made
  from one of your attacks (or one of theirs) when a choice is due; it reuses the pending stop: m.pending = { choice =
  kind, q, hints, default }, Engine.pendingShot gives the screen { choice, title, text, options = {key, label, hint},
  default } (never q), and TakeShot carries { choice = "KEY" }. Anything that isn't one of the buttons offered (or no
  answer, SKIP, leaving, the 240 s finish) = the safe default, which plays exactly like the old engine.
  | moment | buttons (last = default) | a good call when (q, -1..1, from the numbers shown on the buttons) |
  |---|---|---|
  | Free kick in a shooting spot | SHOOT / CROSS / PASS SHORT | SHOOT: taker ATT beats their keeper (+ a bit v DEFEND); CROSS: your best forward beats their back line's DEF (+ v a back 3, - v a back 5) |
  | Corner | NEAR POST / FAR POST / SHORT | NEAR: your forward v their keeper; FAR: your forward v their best defender (+ v a back 3) |
  | Counter attack | RUN AT THEM / PASS WIDE / WAIT FOR SUPPORT | RUN: your best forward v their back line (+ v ATTACK, they're pushed up; - v DEFEND); WIDE: you have a wide man (+ for each flank with no full back, - v a back 5) |
  | Under pressure at the back (their attack) | PLAY IT OUT / HOOF IT | PLAY IT OUT: your DEF+MID passing beats their FWD+MID attack (- v ATTACK, they press) |
  | Penalty for you (3% of your moments) | YOUR SHOT (the existing screen, "PENALTY!") | no aim = 76% go in |
  | Late on (68-82') and losing | ALL OUT ATTACK! / KEEP CALM | ALL OUT: attack x1.30, defence x0.80 for 10 minutes |
  | They're down to 10 (a red for them from 55') | ATTACK! / KEEP IT TIGHT | ATTACK: x1.20 / x0.92; TIGHT: x0.95 / x1.12, for 10 minutes |
  Effect: chance of a shot = the normal attack's chance x (1 + 0.8 q) (CHOICE_EDGE), and it goes in x (1 + 0.25 q)
  (CHOICE_FINISH); under pressure their chance x (1 - 0.8 q). Who shoots follows the call (SHOOT = the taker, CROSS /
  NEAR / FAR = the header, RUN = the runner, WIDE = the wide man's pass), so the 3D view acts it out with the usual shot
  scene (passer -> shooter). Commentary: setup line ("Foul on X, 25 yards out!"), call line ("X goes for goal from 25
  yards..."), then the shot as usual or an ending line ("...headed clear by Y."). Event kind "choice" (step setup /
  call / end).
- Screen: a card over the middle (title, "Your call! Pick one, or it's PASS SHORT.", 2-3 big buttons with the label and
  the numbers, a bar that empties): 6 s on NORMAL, 3 s on FAST (MATCH_PACE.choice), nothing on SKIP. Key Moments get
  FREE KICK / CORNER... and CALL lines.
- Pace (to keep the length): NORMAL minute 0.08 -> 0.07, quietEvery 3 -> 5, the setup line doesn't wait (the card shows),
  call line 0.75 and ending line 0.6 of a normal line (callHold / endHold); FAST minute 0.04 -> 0.035.
  Estimate (500 matches timed with the client's rules, flat view, kids picking in 3 s on NORMAL / 2 s on FAST, your
  shots/saves 8 s, half time 10 s): NORMAL 122 s on main -> 135 s here (7.6 stops a match instead of 4.7; coin toss
  5.4 s included), FAST 64 s -> 71 s. With nobody pressing anything (every choice running out at 6 s) the mock match
  screen took 134 s from the team talk to FULL TIME.
- CARDS (MatchEngine, under CARDS): each minute each side may get a booking (BOOKING_RATE 0.0165, x1.35 DEFEND, x0.85
  ATTACK), defenders most (CARD_LINE), tired legs more, a man already booked x0.3 (BOOKED_CAREFUL); keepers never.
  Second yellow = red; a straight red is STRAIGHT_RED 0.00046 a minute a side. Sent off: gone for the match (pickers skip
  him, no sub can replace him, his minutes stop), his side x0.90 attack/defence/control per red (TEN_MEN). Event kind
  "card" (card = yellow/red, second). Screen: "Booked! X clatters into Y." caption, a yellow/red card pop-up with his
  name (pops in, no flashing), BOOKED / RED in Key Moments, a coloured block and his name after the scorers on the
  scoreboard (RichText), his dot leaves the flat pitch, "SENT OFF" (not tappable) in the SUBS panel and the team sheet
  `card` field. Not done: the 3D men aren't taken off after a red.
- SUSPENSIONS: a red for one of YOUR men (normal matches and challenges, both sides' profiles) = profile.suspended[key]
  = RED_CARD_BAN (2, top of StickerServer), counted down after each of your matches (updateSuspensions, like injuries;
  saved, loaded, cleaned). injured() now also means suspended, so Auto Pick, kick-off cover ("X is suspended, so Y plays
  CB"), the bench and subs all skip him; the player-manager too. Screens say SUSPENDED (n) where they said INJURED.
  Cups / CL snapshots: no bans carried.
- MAN OF THE MATCH (MatchEngine manOfTheMatch, in result.motm at full time): goal 3, the pass for a goal 2, a keeper's
  save 1, clean sheet 1, a good quick call 1, yellow -1, red -4, winners +0.5, rating breaks ties; either team. If he's
  yours: +5 XP (MOTM_XP; his sticker, or your player-manager ladder), profile.motm[key] += 1 (saved), "Man of the
  Match: X! +5 XP" at full time (giveXP's second answer; challenges send it as a notice to the home side). Full time:
  "★ MAN OF THE MATCH" panel over the pitch with his card and a gold star (tap it away; hidden for REPLAY), spotlight
  and a Key Moments line. Squad details: "LV 3 ... ★ MOTM x3". Competitions' watch view carries motm too.
- Numbers from tests/choices.lua (500 matches each, same clubs and random start per match, you at home):
  | | goals for - against | won / drawn / lost | stops a match | cards a match |
  |---|---|---|---|---|
  | no choices (main's stops) | 1.73 - 1.60 | 42.4 / 19.2 / 38.4 | 4.3 | 2.97 Y, 0.14 R |
  | choices, default every time | 1.76 - 1.57 | 42.4 / 17.8 / 39.8 | 7.6 (4.3 choices) | 2.95 Y, 0.16 R (0.08 straight) |
  | choices, best call every time | 2.18 - 1.58 | 49.4 / 16.4 / 34.2 | 7.5 | |
  | choices, worst call every time | 1.66 - 1.63 | 38.6 / 22.2 / 39.2 | 7.6 | |
  | automatic (challenges/cups) | 1.70 - 1.57 | 45.2 / 17.0 / 37.8 | 0 | 3.11 Y, 0.16 R |
  Over 6000 matches: default 41.3% wins, best call 46.7% (+5.4), worst 39.3%. A red in about 1 match in 7 (half of
  them second yellows), a straight red about 1 in 12. MOTM from your team about half the time (two thirds with the best calls).
- Bug found by the mock and fixed: bookings ran before the minute's re-rate, so a half-time sub (no stats yet) crashed
  SecondHalf. Bookings now come after the re-rate (tests/choices.lua plays 6 matches with three half-time subs).
- Checked offline only: luau-compile of every changed file; tests/choices.lua (new, in check.sh: the simulations above,
  every kind seen, 400+ rubbish picks and 400+ timeouts played the default, no sub for a man sent off, PlayMatch/TakeShot
  with choices and rubbish from the client, left on a choice and finished by the 240 s rule, half-time subs, bans for 2
  matches incl. the player-manager and a real match counting down, MOTM XP/counts, save/load, bad saves); roster,
  playermanager (its "commentary names him" check now plays on until he scores), market, competitions,
  testcareer, cards, badges, testgrounds, legendpack pass. tests/runtime.lua still stops at MatchDay.start's Connect as
  on main; a scratch copy with the mocks patched (not in the repo) plays the real match screen: a whole match with
  nobody pressing (134 s, FULL TIME), the half-time sub/style test (this is where the bookings bug showed), and 6 more
  matches: TAILS called on the coin each time, choice buttons pressed in 3 (5 cards each) and left to run out in 3,
  1-4 card pop-ups a match, the MAN OF THE MATCH panel at every full time, the choice card inside the 1280 board;
  80-147 s each. (Its later Kit Designer part fails on a `script:GetAttribute` mock, nothing to do with matches.)
- Not checked: anything in Studio: how the coin, choice card, card pop-up and MOTM panel look, phone sizes (worked out,
  not seen), the 3D view acting out crosses/headers, the 3D men after a red, whether 6 s is right for the boys.
## Team selection cards (branch team-sheet-cards)
Not checked in Studio yet. Mark (18 Dec): "The team selection needs work should have cards in positions and warning for
out of place players". All inside screens.TACTICS (no new top-level locals).
- Pitch: the REAL sticker card in every formation spot (Mark 18 Dec: "Needs the actual card"): makeCard(entry, shiny,
  UDim2.fromOffset(w, h)), the same card the Sticker Book / Squad / packs draw, shiny if his collection record says so,
  your own player-manager card (gold-red frame, ribbon) for you. Each spot (Frame SpotN on the Cards layer) holds
  CardFrame (the card, red UIStroke Border 4 px when he's out of position, accent when it's the spot being picked),
  Warnings (overlays) and on top a clear TextButton SlotN (attribute OutOfPosition; tap = the pick list; tutorial and
  tests use the names). Size: 2 wide by 3 high, four rows down the pitch: computer 72x109, phones 46x70 (760x430: 53x80).
  Overlays: the position this spot wants (yellow pill top left, red if he isn't one), shirt number top right on a navy
  chip if there's room.
- On each card, a ribbon across the bottom (a bit wider than the card so the words stay 10 px+), in this order:
  SUSPENDED (phone BANNED; black, with a wee red card), ✚ INJURED (white, red writing, card shaded), out of position
  (red, "⚠ IS A CB -25%", phone "⚠ CB -25%"; the cut comes from Data.roleFit, so a keeper swap says -70%), TIRED 45%
  (orange). A fitness bar (orange under 60) sits above it when he isn't 100%; computer cards with no ribbon show the %.
- Shine: shiny cards and your own card add gradients to shineGradients / shinyGradients; the RenderStepped loop drops
  them once their Parent is nil, and show() clears content (Destroy cascades), so TACTICS redraws don't pile them up.
- Banner (TeamWarning, never a pop-up, never blocks PLAY MATCH): computer = a red strip under the pitch, "⚠ 2 players
  out of position: they play 25% worse. Tap AUTO PICK or tap the red cards to fix." with suspended / injured / tired on a
  second line (orange strip if nobody is out of position). Phone = the side panel is now YOUR TEAM: the warning box,
  "Tap a card to change a player." and the four strength bars (phones didn't have them before); the old list is
  computer only (the cards are the team sheet on a phone).
- Pick list: grouped, right position first: "✓ PLAYS LB: NO PENALTY" (green, "✓ LB 72"), then "⚠ OTHER POSITIONS: PLAY
  WORSE HERE" (red edge, red "CM 72 → 54 -25%"), then "✚ INJURED OR SUSPENDED". Rows PickRight / PickWrong.
- Checked offline only (real cards, 19 Dec): luau-compile of all 21 src files; tests playermanager (3390), choices (71807),
  achievements (444), derby (320), packtiers pass. The scratch copy of tests/runtime.lua (not in the repo) drew TACTICS
  for all 9 formations, a clean team and a problem squad (2 out of position, 1 injured, 1 suspended, 1 tired), on the
  computer board and phones 760x390, 844x390, 760x430, 900x414, 932x430: 108 screens, a real makeCard card (2:3) in
  all 11 spots every time, no card or ribbon overlapping another, every spot on the pitch, nothing outside its parent,
  cut off or under 10 px; exactly 2 red cards and 1 red-card strip; banner has all four counts. Pick list on all 6
  boards: right-position rows first, red cards 2 -> 0 by tapping SlotN and picking. Only finding (old): the computer pick
  list's longest note is 9.8 px on a 1280x720 screen.
- Not checked: anything in Studio (how 11 real cards with 3D players look and how fast they draw, whether the card
  words are readable at 46x70 on a phone, that taps reach SlotN over the card, the stroke colours), a real phone.
- Checked offline only: luau-compile of every src file; tests playermanager (3390), roster, derby (320), packtiers,
  choices (71807), achievements (444) pass (after merging big-update 4ef5e16). A scratch copy of tests/runtime.lua (not in
  the repo) drew TACTICS for all 9 formations, a clean team and a squad with 2 out of position, 1 injured, 1 suspended,
  1 tired, on the computer board (1080x600) and phones 760x390, 844x390, 760x430, 900x414, 932x430: 108 screens, every
  element inside its parent and the screen, no overlaps, nothing cut off or under 10 px (rough Gotham widths); exactly 2
  red cards and 1 red-card strip each time; the banner has all four counts. Pick list on all 6 boards: right-position rows
  first, then the wrong ones with their cut; tapping red cards and the first right-position player fixed both (2 -> 0),
  and the out-of-position line left the banner. Only finding: the computer pick list's longest note sits at 10 px, which
  is 9.8 px on a 1280x720 screen (the board shrinks a little there).
- Not checked: anything in Studio (real Gotham widths, how 11 little 3D players look and how fast they draw, the red
  border/strip colours), a real phone.

## In-world pack opening (branch world-pack-opening)
Not checked in Studio yet. Mark (19 Dec): "Make opening a pack an ingame thing the cards flash up above the players heads
with all the effects". Looks only: the server still draws the cards; odds, prices and pack contents are unchanged.
- New ModuleScript src/PackShow.lua -> ReplicatedStorage, named exactly `PackShow` (save the place after adding it).
  Missing = packs open on the OPENING stage as before. New RemoteEvent StickerRemotes.PackShow (made by StickerServer).
- What happens (any pack level, from OPEN on PACKS or OPEN ANOTHER): the manager window and MANAGER button hide, the camera
  swings in front of your player (closer on a phone), the pack (its own art; Silver/Gold tinted) rises over his head in a
  glow of its colours (Silver/Gold/Legendary also get light beams), shakes, the strip tears off and it bursts (glow ring,
  sparkles). Then each card flashes up over his head one at a time, worst first and the best last (PackShow.order): the
  card back shows, flips round to the real sticker face (StickerBook's makeCard in a BillboardGui, so shiny cards shimmer
  as in the book), a burst picture turns behind it, and the NEW / SHINY / DUPLICATE tag sits under it. Effects by grade
  (PackShow.GRADE): duplicate = none; NEW = teal glow, ring, a few sparkles; SHINY = violet beams, more sparkles, keeps
  twinkling, "SHINY!"; 5-star / Team of the Week = gold beams, gold ring, sparkles + confetti, "5 STAR!" / "TEAM OF THE
  WEEK!", a gentle camera shake; LEGEND = rainbow-and-gold beams, the biggest burst, "LEGEND!", a slightly bigger shake.
  No flashes or strobes: the light swells and fades. Sounds: see "Pack sounds" below (branch pack-sounds).
- Then the window comes back with the usual end screen (the cards in a row with their tags and "SILVER PACK OPENED  5 NEW
  ...  2 SHINY", gold star banners, DONE / OPEN ANOTHER), drawn by screens.worldPack.summary.
- TAP anywhere = 3x faster (PackShow.FAST); SKIP ▶▶ (bottom right) = straight to the end screen. Timings: a 5-card pack
  takes about 7.3 s (5 duplicates) to 10 s (with a LEGEND and its drum roll); tapping after the first card about 4.6 s;
  SKIP ends at once.
  Tune with PackShow.GRADE[n].hold, PACK_TIME, GAP, END_HOLD.
- Reduced Motion (GuiService.ReducedMotionEnabled): no spinning, pop, rise animation or shake; a third of the particles.
- Others see it: OpenPack(kind, true) (the second argument only when the opener's screen plays it in the world) makes the
  server send { userId, name, tier, cards } to every other player whose character is within 100 studs (packShowNearby,
  PACK_SHOW_RANGE in StickerServer = PackShow.RANGE). Their screen plays the same show over the opener's head with
  "<name> is opening a GOLD PACK" over the pack, no camera change, no buttons; at most 3 at once (PackShow.MAX_OTHERS),
  billboards hidden beyond 120 studs, all cleaned up after (about 10 s). The opener isn't sent it (he plays his own).
- Falls back to the OPENING stage (as before, unchanged) when: PackShow missing, no character / no HumanoidRootPart /
  dead, the camera isn't the normal one (Custom), a kit/stadium orbit view, the window closed, or the show errors
  (warn in Output, then the stage plays). The character going mid-show (reset, leave) stops it and cleans up.
- Code: all StickerBook client code is one (function() ... end)() block just before GROUND (no new top-level locals);
  screens.OPENING asks screens.worldPack.ok() and passes the flag. Button names unchanged (OpenPack, OpenAnother...);
  the tutorial's OPEN A PACK step still completes (currentScreen is OPENING during the show). New names: ScreenGui
  PackShowControls (PackShowTap, PackShowSkip, PackShowTitle); workspace Folder PackShow (ShowAnchor, Beam, Pulse parts,
  BillboardGuis Pack, Card, Who).
- Checked offline only: luau-compile of all 22 src files; luau-analyze PackShow (only Roblox globals); new
  tests/packshow.lua (in check.sh, 12145 checks): grades and order (LEGEND last, server list untouched), tags/headlines,
  timings, the fallback rule (no character, no root, dead, busy, camera taken), all four pack levels through the show with
  Roblox stand-ins (a face for all 5 cards in order, every part/emitter/light/billboard destroyed, frame hook disconnected,
  camera back to Custom, effects counted), a plain pack is a small show, Reduced Motion, someone else's show (name label,
  camera untouched), tap faster, SKIP, character gone mid-show, the buttons; and the real StickerServer: the old call sends
  nothing, in-world sends to the 2 players within 100 studs only (not 150 studs, not unspawned, not the opener) with the
  exact cards, the tier for Gold, no character = opened but nothing sent, only `true` counts, 2000 in-world packs (shiny
  ~10%, real cards). packtiers, legendpack, playermanager (3390), achievements (444), market (10964) pass;
  tests/runtime.lua stops at MatchDay.start's Connect as before.
- Not checked: anything in Studio: how it actually looks (billboard sizes, the card face and its 3D player inside a
  BillboardGui, beams/rings/particles, the camera framing), readability on a real phone (card is about 60% of the screen
  height on the opener's phone; others far away see it small), another player watching, frame rate, the tutorial's
  first pack, R6 characters, StickerBook in the runtime mock with the new block.
- Pack sounds (branch pack-sounds). Mark (19 Dec): "The card openings should have an audio cue, open from lowest to
  highest with the audio more intense the higher the card level". Original sounds made by tools/make_pack_sounds.py
  (synthesised, no samples) in assets/audio/pack/ (README there; `--check` prints levels and draws
  pack_sounds_sheet.png). All about equally loud (rising only 3.5 dB from reveal_1 to legend): bigger = richer.
  IDS TO FILL AFTER UPLOAD: every one is "" in PackShow.SOUNDS, so the game is silent until Mark uploads the .ogg files
  (Creator Hub > Audio) and puts the rbxassetid:// ids in. A "" id is skipped (the rest still play).
  | File | Key | When it plays |
  |---|---|---|
  | pack_shake.ogg | pack_shake | the pack rising and shaking |
  | pack_tear.ogg | pack_tear | the strip tearing off; Silver/Gold/Legendary play it deeper and louder (LOOK[tier].tear = PlaybackSpeed 1/0.95/0.9/0.84, volume x1/1.1/1.2/1.3) |
  | reveal_1.ogg | reveal_1 | card level 1: a 1-star duplicate (soft pluck) |
  | reveal_2.ogg | reveal_2 | level 2: a 2-star, or any NEW 1-star (two-note chime) |
  | reveal_3.ogg | reveal_3 | level 3: a 3-star (strummed chord, sparkle) |
  | reveal_4.ogg | reveal_4 | level 4: a 4-star or any SHINY (rising arpeggio, shimmer) |
  | reveal_5.ogg | reveal_5 | level 5: a 5-star or TEAM OF THE WEEK (fanfare, bells, cymbal swell) |
  | legend.ogg | legend | level 6: a LEGEND (drum-roll pickup, big fanfare, choir) |
  | shiny_sparkle.ogg | shiny_sparkle | on top of any shiny card's own sound |
  | drumroll.ogg | drumroll | under the LAST card's back (it waits 0.7 s, DRUMROLL_WAIT) when that card is level 4+ |
  Card level = PackShow.level (PackShow.CUES maps it to the file). The cards now come up by LEVEL, lowest first
  (PackShow.order: level, then duplicate/new/shiny, then stars, then the server's order), so the sounds only ever get
  bigger. Fixes Mark's Studio pack, where NEW cards came in the server's order (3-star, 1-star, 4-star...). The end
  screen row (W.summary) and the OPENING stage fallback (revealPack) use the same order; the stage's effects grade
  now also counts a plain 5-star as special (as the world show always did).
  Where they play: the world show = 3D Sounds in the show's anchor part over the opener's head (RollOffMinDistance 12,
  RollOffMaxDistance 100 = RANGE, InverseTapered), so nearby players hear it; someone else's show plays at
  OTHERS_VOLUME 0.6. Volumes per sound in PackShow.VOLUMES, all of them x PackShow.VOLUME (1; 0 = off; the game has
  no sound volume setting to follow yet). A sound still ringing when the show ends finishes in a PackShowEcho part
  (Debris, 3 s); SKIP cuts them. The OPENING stage fallback plays the same cues flat (PackShow.playLocal ->
  SoundService:PlayLocalSound) if the PackShow module is there.
- Studio fixes (19 Dec, from Mark's Studio test: screen filled by a giant blocky badge, no 3D player on the card,
  "Manage your club" prompt over the card, cards out of order):
  - Camera: it was 11 studs in front of the player even when something was there; at his club sign it sat inside the
    sign, so the whole screen was the sign's pixel badge. Now PackShow.view raycasts (ignoring his character, the show
    and see-through parts) and picks the first clear spot: in front, then 35/70/110 degrees either side, then behind;
    if all are blocked it comes in closer (not under 5 studs). 12 studs back (phone 10), looking at 3.2 studs above the
    root (phone 4.2), 1.2 higher: feet to headline in view, card clearly above his head. Numbers in PackShow.VIEW.
  - The burst picture behind the card is a little smaller (0.75 / 0.92 of the billboard width, was 0.8 / 1).
  - The card's 3D player: ViewportFrames don't draw in a BillboardGui in the workspace, only in one in PlayerGui. The
    billboards now go in PlayerGui (opts.guiParent, Adornee = the anchor) and are destroyed at the end.
  - Hidden while it plays, put back after: the opener's name tag / health bar (Humanoid.DisplayDistanceType None), any
    BillboardGui or ProximityPrompt in his character, and on your own show every ProximityPrompt
    (ProximityPromptService.Enabled false).
- Checked offline only (pack-sounds): luau-compile of all src files, luau-analyze PackShow (only Roblox globals);
  tools/make_pack_sounds.py --check (10 of 10: 44.1 kHz mono, 0.7-2.6 s, peaks -1.2 to -10.3 dBFS, no clipping,
  9-29 KB); tests/packshow.lua (12239 checks, new: every level -> sound incl. LEGEND, TOTW, 5-star, duplicate 1-star,
  new 1-star, shiny + sparkle; Mark's Studio pack in the right order; 8000 packs across all 4 levels never go down a
  level; the sounds in order in the show with ids filled in, deeper Legendary tear, quieter for others, "" skipped,
  VOLUME 0, SKIP; billboards in PlayerGui; prompts/name tag hidden and restored; the camera picking a clear side,
  coming closer when boxed in, ignoring see-through parts). packtiers, legendpack pass.
- Not checked: nobody has listened to the sounds in the game (or at all, by a person); how loud they feel next to the
  match sounds; the new camera spot, the 3D player on the card and the hidden prompt in Studio; the OPENING stage
  fallback's sounds and order (no runtime mock run); a phone.

## Lower-league clubs (branch lower-leagues)
- Not checked in Studio yet. Mark: keep the 10 wee Northern Irish clubs "but mix in some other lower
  leagues from England etc". 16 new parody clubs in LOWER_CLUBS (FootballData, after NEW_CLUBS), 261
  players loosely based on the Nov-Dec 2026 squads on Wikipedia. Each real player at one club only
  (Kyle Walker / Ward-Prowse are already at West Ham Sandwich, Hatate at Celtick, Ahmedhodzic elsewhere,
  so left out). Now 95 clubs, 1676 player stickers.
- Ratings (best-eleven average, the PLAY MATCH number) fill the gap between Linfeeld (64.8) and the
  big leagues (Rangerz / Vancouver Nightcaps 71.2):
  | Club | Real club | Rating |
  |---|---|---:|
  | Shamrock Roarers | Shamrock Rovers (League of Ireland) | 65.4 |
  | Sheffield Wet Wednesday | Sheffield Wednesday (League One) | 65.5 |
  | Aber-Dabber-Deen | Aberdeen | 65.5 |
  | Hibernation | Hibernian | 65.8 |
  | Bolt-On Wanderers | Bolton Wanderers | 66.1 |
  | Derby Countdown | Derby County | 66.7 |
  | Heart Of Midlotion | Heart of Midlothian | 67.0 |
  | Queens Park Strangers | QPR | 67.7 |
  | Smoke City | Stoke City | 67.7 |
  | Whatford | Watford | 68.3 |
  | Norwitch City | Norwich City | 68.5 |
  | Wrecksham | Wrexham | 68.9 |
  | Birmingjam City | Birmingham City | 69.7 |
  | Mouthampton | Southampton | 69.9 |
  | Middlesbroth | Middlesbrough | 69.9 |
  | Burntley | Burnley | 70.7 |
  (Coventry, Ipswich and Hull aren't in the 2026-27 Championship, so not used.)
- All above Linfeeld on purpose: the server cup fills with the 10 weakest clubs, which are still the 10
  wee local ones. PLAY MATCH sorts by rating, so they sit between the local clubs and the rest.
- Season divisions: 95 clubs = 31 a division (Division 1 gets 32). Division 3 is now the 10 local clubs,
  the 16 lower-league ones and the 5 weakest others.
- Crests: sheet G (cells + assets/ui/crest-map.csv), CREST_IMAGES.G = "" in StickerBook and StickerServer,
  so shirt-coloured badges until GPT draws CRESTS_G (art job Round 6). VENUES variants 80-95, stands 2-3.
- Packs: lower-league stickers have Data.LOWER_LEAGUE_WEIGHT = 0.35 of the normal weight for their stars,
  so 261 mostly 1-star lads don't swamp the packs. Matchday pack now: 1-star 25.0% (was 19.0%), 2-star
  26.4% (28.0), 3-star 32.6% (36.0), 4-star 9.2% (10.1), 5-star 0.81% (0.90). At weight 1 it would have
  been 1-star 33.6%, 5-star 0.69%. Odds screen and draws use the same weights (roster test checks it).
- Team of the Week: the lower-league clubs are left out of the weekly rotation (their best would be 2-3
  star TOTW cards, which made the Legendary pack fail tests/packtiers.lua's "clearly better than Gold"
  check). The rotation is exactly as before, so this week's eleven didn't change. Gold stars, album
  pages, market, opponents, GIANT KILLER all work off Data.CLUBS / the rating as for any club.
- tests/playermanager.lua: the "12 matches counted" check now counts only matches he could play (he can
  be sent off and banned since match choices; it failed here when the last club in the list changed).
- Checked offline: luau-compile on all 21 src files; roster (95 clubs, 1676 stickers), packtiers
  (7,756,882 checks), market (10,980), playermanager (3,928), achievements (444), derby (320), choices
  (70,751), legendpack, cards, testcareer, testgrounds, badges, competitions (76) pass. runtime has its
  known failure (same as without this branch).
- Not checked: anything in Studio (the fallback badges, grounds, PLAY MATCH list on computer and phone,
  album pages), whether the parody names land with the boys.

## Badges in the world (branch crest-surfaces)
Not checked in Studio yet. Mark (19 Dec): his badge showed as a "pixel turkey" in the centre circle and on the back of
the club sign. It was Badge.rects(style, 12): a 12 x 12 grid of coloured blocks.
- Now the world shows the real badge, the same picture as Club "YOUR BADGE" / Club Studio (BadgeDesigner.mount).
  StadiumBuilder's badge() puts a see-through carrier part (Transparency 1, no collide) with an EMPTY SurfaceGui
  "BadgeGui" (FixedSize canvas 280 px for 8+ studs, else 160; LightInfluence 0 so it reads day and night;
  AlwaysOnTop false; MaxDistance 300) tagged with attributes BadgeKey (Badge.key) and BadgeSize. Only the key
  replicates. Each player's own StickerBook (track(), the same Grounds watcher that already draws the sign's front
  badge from CrestDesign) decodes it and calls Badge.mount: classic lettered badges at 112 squares a side (lettering
  as text), others at 56, like the screens. pcall'd: a badge that won't draw leaves the carrier empty.
- Surfaces: centre circle (CentreCrest, 11 x 11, Top face, top of the badge meant to point at the main stand),
  the two main-stand crests (StandCrest, 3.12, Back face = towards the pitch), the pitch side of the entrance sign
  (EntranceCrest, 4.4, Front face: reads the right way round from inside the ground, no mirroring), and the big
  screen's HomeWell (Frame tagged BadgeKey / BadgeSize 72). The sign's street face was already the real badge.
- 3D match view (MatchDay) is a ViewportFrame, where SurfaceGuis don't draw: MatchDay passes viewport = true and
  finer blocks (Badge.rects at 24 a side, lettering off, crestSamples = 24; up to ~190 parts a crest), so no 12x12 there either.
- Fallback: no badge key but crestRects = the old blocks (emblem() now takes any grid size via info.crestSamples).
  Left at 12x12 on purpose: supporters' flag badges (FlagCrest, hundreds of tiny flags) and kit crests on match men.
  League clubs' grounds (TOUR) never had a crest (initials), so ClubCrests sheets aren't involved.
- Studio scripts that change: StadiumBuilder (ModuleScript, ServerScriptService; the server's GroundPreview copy
  follows it), StickerBook (LocalScript, StarterPlayerScripts; load with UpdateSourceAsync), MatchDay (ModuleScript,
  ReplicatedStorage). BadgeDesigner (ModuleScript, ReplicatedStorage), StickerServer, ClubCrests, FootballData unchanged.
- Cost: a classic badge is ~750 frames at 112 (others ~250-550 at 56); a ground is about 4 badges, drawn on each
  player's own screen only.
- Checked offline only: luau-compile on all src; tests/testgrounds.lua has a new check (5 stand levels: one carrier
  each for centre/entrance, two for the stands, every BadgeGui has the key, size 160+, LightInfluence 0, see-through
  carrier, centre carrier 11 x 11 not block squares; the scoreboard home well tagged; viewport build = 24-a-side
  blocks and no BadgeGui); roster, playermanager, derby, badges, testcareer pass; runtime has its known failure.
- Not checked: anything in Studio: how the badges look, whether the centre one points the right way (if it's upside
  down, turn the CentreCrest carrier 180 degrees), crispness, frame rate with 6 grounds, night, the south (turned)
  row, phones, the client fill (StickerBook track) running for real.

## Fresh start (Dec 2026 update)
- Mark: "Dont keep saves from before this update". STORE_NAME is now StickerBook_v2 and the
  competition stores are CLTeams_v2 / Competitions_v2 / CLPoints_v2. Nothing is carried over (Robux
  buys included). The v1 stores are not read and were NOT deleted (Mark not asked about deleting).

## Daily missions (branch daily-missions)
Not checked in Studio yet. Three small missions a day for the boys, done by playing; fair play rule kept (no countdown,
no streak, no "last chance": the screen only says "New missions tomorrow"; missing a day loses nothing).
- New ModuleScript src/Missions.lua -> ReplicatedStorage, named exactly `Missions` (server counts and pays, the client
  reads the tier colours). Missing = no missions, everything else runs. Save the place after adding it.
- Each UTC day: one EASY, one MEDIUM, one FUN, picked by Missions.pick(userId, day) (Park-Miller, whole numbers), so the
  same player gets the same three all day and after rejoining. Each pays ONCE; all three = a bonus of 1 Matchday pack
  (profile.packs), once. A whole day = 175 coins + 1 pack (~20-40 minutes of normal earnings), so prices aren't upset.
  | tier (coins) | id | mission | counted |
  |---|---|---|---|
  | EASY (40) | play-2 | Play 2 matches | full time (normal matches and challenges you start) |
  | | goals-3 | Score 3 goals | your goals at full time, added up over the day |
  | | open-pack | Open a pack | OpenPack, any level |
  | MEDIUM (75) | win | Win a match | full time |
  | | clean-sheet | Keep a clean sheet | full time |
  | | motm | Get Man of the Match | result.motm on your side |
  | | good-call | Make a great call | TakeShot on a quick choice: the button pressed has the top q of those offered and q > 0.15 (the engine's "good call"); no answer / the clock = never |
  | FUN (60) | your-shot | Score with YOUR SHOT | your goals with ev.yours (normal matches) |
  | | your-save | Make a save in YOUR SAVE | their shots saved with ev.yours |
  | | me-score | Score as the player-manager | a goal by your ME card |
  | | celebrate | Show off a celebration (need 2) | step 1 ClubAction celebPick, step 2 a goal in a match after it |
  | | new-formation | Try a new formation and win | a win with a formation other than missions.form (the one you had when the day's set was made) |
  | | market-buy | Sign a player | ClubAction marketBuy that went through |
  No derby missions. Challenge defenders, cups and CL ties don't count (keep it simple). Numbers: Missions.REWARDS /
  BONUS_PACKS / POOL at the top of Missions.lua.
- Saved in the profile (same revision save): profile.missions = { day, list (3 ids), progress, done, bonus, form }.
  Missions.clean on load: another day's set, an unknown id or one in the wrong slot = a fresh set; progress clamped
  (not-done ones below their need, done ones full), bonus only with all three done. A new day (join, stateFor, or any
  hook after midnight UTC) = a new set. profile.userId (not saved) is the pick seed.
- Server hooks (StickerServer, all `if Missions`): fullTime (Missions.afterMatch, home side), TakeShot (good-call),
  OpenPack, ClubAction marketBuy / celebPick. missionsDone fires the existing `Achievement` RemoteEvent with
  { mission = true, bonus, name, about, coins, packs } and, during a match, keeps the line for full time.
  stateFor sends missions = { day, list = { id, name, about, tier, need, have, done, coins }, bonus, bonusPacks }.
- Screen: Club > MISSIONS n/3 button (green; computer 150 wide left of ACHIEVEMENTS, phone "MISSIONS" 92 wide; the phone
  ACHIEVE button is now 132 wide, was 150, to make room). MISSIONS screen (own phone layout): "1 / 3 done today ·
  New missions tomorrow", BACK TO CLUB, three rows (tier tag, name, what to do, progress bar, "+75 coins", "2/3" or
  ✓ DONE; done rows go green), the bonus row (★ BONUS: finish all three / +1 Matchday pack, ✓ when earned) and a note.
  Code in one (function() ... end)() block before screens.CLUB (Luau local limit). Side menu lights CLUB.
- Pop-up: the achievements queue (waits for a match, pack opening, full-time card, streak card): green tick badge,
  MISSION COMPLETE! / ALL MISSIONS DONE! (gold star), name, what it was, reward. Needs the Achievements module (the
  pop-up code lives in its block). Full-time card / Key Moments: "✓ Mission done: Win a match +75 coins".
- Note: the Season screen still has its older DAILY CHALLENGE (Season.daily: 2 matches, 3 goals, a pack = 25 coins +
  1 pack), left as it was. It overlaps play-2/goals-3/open-pack; drop one if it feels like double.
- Checked offline only: luau-compile of every src file, luau-analyze Missions; new tests/missions.lua (in check.sh,
  72258 checks: the pool and rewards, 18000 user-days of picks (same each time, one per tier, every mission turns up),
  isBestCall, all 13 missions finished through the real remotes (29 real matches, a pack, a market buy, celebPick,
  SetTeam) with every coin accounted for, worst / no-answer calls never count, a goal before picking a celebration
  doesn't count, a win in the morning's formation doesn't, each toast once, bonus once (+1 pack exactly), nothing paid
  after, full-time lines, a new day / missed days / a match after midnight, save/load and 7 kinds of bad save, and no
  countdown or pressure words or clock reading in the screen, pop-up, Club button or module); playermanager (3928),
  achievements (444; also run with the Missions module in: passes once mission pop-ups are told apart), choices
  (70751), market (10980), packtiers pass. tests/runtime.lua has its known failure (MatchDay.start's Connect). A scratch
  copy of tests/runtime.lua (not in the repo) drew CLUB and MISSIONS (none / some / all done + bonus, and the longest
  words in the pool) with a busy save on the computer board and phones 760x390, 844x390, 760x430, 900x414 and 760x390 /
  844x390 with a 58 px bar: 49 screens, 0 outside a panel or the screen, 0 overlaps, 0 cut off, nothing under 11 px;
  top row title | MISSIONS | ACHIEVE | HOW TO PLAY in order with gaps (phone 760: title ends ~256, MISSIONS 270-362,
  ACHIEVE 368-500, HOW 506-624 of 632); MISSIONS, BACK TO CLUB and ACHIEVEMENTS buttons go where they should. The
  three missions and the bonus fit without scrolling on every board (the note line scrolls on the 58 px bar phones).
- Not checked: anything in Studio (real Gotham widths, the green button, the pop-up and the full-time line in a real
  match, a real midnight roll-over, real DataStores), the pop-up card in the mock, a real phone.
## Match sounds (branch match-sounds)
Not checked in Studio yet. Matches were silent (the old Pro Sound Effects AudioPlayers in StickerBook never played;
they are gone). Original sounds made by tools/make_match_sounds.py (synthesised, no samples, nothing downloaded) in
assets/audio/match/ (README there; `--check` prints levels, lengths and the loop seam and draws match_sounds_sheet.png).
- New ModuleScript src/MatchSounds.lua -> ReplicatedStorage, named exactly `MatchSounds` (save the place after adding it).
  Missing = matches stay silent, everything else runs. SOUNDS (ids), VOLUMES (per sound), VOLUME (master, like
  PackShow.VOLUME; 0 = off; the game has no mute/volume setting to follow yet), CROWD (flat 0.45 / 3D 1 of the bed),
  AWAY_CHEER 0.35, CROWD_FADE 2.5 s, COIN_LAND 0.85 s, CARD_AFTER 0.25 s. MatchSounds.cues(moment, info) is the table of
  what plays when; MatchSounds.new(parent) plays them (Sounds in a MatchSounds Folder on the match screen, so leaving
  the screen stops them).
- IDS TO FILL AFTER UPLOAD: every id is "" in MatchSounds.SOUNDS, so matches stay silent until Mark uploads the 15 .ogg
  files (Creator Hub > Audio) and puts the rbxassetid:// ids in. A "" id is skipped silently (the rest still play).
  | File | Key | When it plays |
  |---|---|---|
  | crowd_loop.ogg | crowd_loop | under the match from kick off (8 s loop): flat view quieter, 3D louder (follows the 3D button); fades at full time, quick fade on SKIP |
  | crowd_cheer.ogg | crowd_cheer | YOUR goal (full roar); THEIR goal at 35% (the away end, with the groan); a win at full time (1 s after the whistle) |
  | crowd_groan.ogg | crowd_groan | their goal |
  | crowd_ooh.ogg | crowd_ooh | every save / miss (both sides, your shot/save results too); not on FAST |
  | crowd_applause.ogg | crowd_applause | full time, 1.2 s after the whistle, with the MAN OF THE MATCH panel |
  | whistle_kickoff.ogg | whistle_kickoff | kick off and the second-half kick off |
  | whistle_half.ogg | whistle_half | half time |
  | whistle_full.ogg | whistle_full | full time |
  | whistle_short.ogg | whistle_short | a booking (yellow or red) |
  | card.ogg | card | the card pop-up, 0.25 s after the whistle |
  | kick.ogg | kick | 3D view only: each shot struck (MatchDay scene.shot, your shot scene.kick, your save scene.save); replays too |
  | net.ogg | net | 3D view only: the ball hits the net (goals and their replays) |
  | post.ogg | post | off the post: flat view with the ooh; 3D as the ball hits it (engine shots whose line says "post", your shot/save outcome "post") |
  | choice.ogg | choice | a quick-choice card appears |
  | coin.ogg | coin | the coin toss: started so its landing clink (0.85 s in) comes as the coin lands (Reduced Motion: at once) |
- FAST: everything but the crowd ooh. SKIP: nothing (the crowd fades in 0.5 s and nothing plays after, full time included).
  Reduced Motion doesn't change sounds. Challenges, cups and the cup final WATCH view are the same match screen, so the same
  cues ("yours" = the home side, as the screen's colours already do). A challenge result that arrives while you're busy
  (just a notice) and the defender's notices have no match screen, so no sounds.
- Wiring: StickerBook has one top-level table MatchSnd (replaces the old SOUNDS / soundPlayers / playSound: 3 locals out,
  1 in) that loads the module the first time a match starts (FindFirstChild, else WaitForChild 3 s). Inside screens.MATCH:
  `sounds` (MatchSnd.player(content)) and sounds.on(moment, info), which adds this match's FAST / SKIP. MatchDay's
  sound(name) now calls soundIds.play(name) when StickerBook sets it (only with the module there); StickerBook plays
  kick / net / post from it and ignores MatchDay's own whistle/cheer/chant names (it does those itself).
- Checked offline only: luau-compile of all 23 src files; luau-analyze MatchSounds (only Roblox globals);
  tools/make_match_sounds.py --check (15 of 15: 44.1 kHz mono, loop 8.00 s, cheer 3.60, ooh/groan 1.50, applause 2.60,
  the rest 0.35-1.95 s; each within 1.5 dB of its target level; peaks -2.3 to -13.1 dBFS, no clipping; 5-72 KB; loop seam
  0.19 of a normal sample step, the 200 ms across the join +2.6 dB of the loop's usual level). New tests/matchsounds.lua
  (in check.sh, 150 checks: every moment's cues incl. goal yours/theirs, save/miss/post, booking, kick off, half/full time,
  coin timing, choice, MOTM, win, 3D kick/net/post; FAST no ooh; SKIP none; "" ids make nothing and don't error, one ""
  id skipped while the rest play; volumes; crowd flat < 3D, fade, stop; VOLUME 0; stop() cancels delayed cues; the match
  screen and MatchDay call each moment). choices (70751), playermanager (3928), packshow (12239) pass; tests/runtime.lua
  has its known failure (MatchDay.start's Connect). A scratch copy of tests/runtime.lua (mocks patched, not in the repo)
  played the REAL match screen with every id filled in, 11 matches: NORMAL flat x6 (incl. 4-0, 3-2, 0-1), FAST x3, SKIP,
  NORMAL 3D; 9 counted by asserts (5 NORMAL, 3 FAST, 3D), the first NORMAL one printed only (same pattern). In those: 2 kick-off whistles, 1 half, 1 full, a coin per coin toss, a pop per choice card
  (3-5 a match), whistle + sting per card pop-up (0-6), a full cheer per goal for and a groan + small cheer per goal
  against (+1 cheer for a win), one ooh per SAVED/MISSED line (none on FAST), applause with the MOTM panel, the crowd
  faded at full time; SKIP: no sound after the skip; 3D: crowd at the 3D level, kick 13 / net 4 (2 goals + their
  replays) / a post clang.
- Not checked: anything in Studio; nobody has listened to the sounds (in the game or at all); how loud they are next to
  each other and next to the pack sounds; the Sound objects under a GUI Folder actually playing in Roblox (they should:
  a Sound not in a part plays everywhere); the TweenService fade on Sound.Volume; a phone; your shot/save scenes'
  kick/post timing (not in the mock); whether the boys find the whistles too much.

## Everything together (branch everything, 19 Dec 2026)
- = big-update (all of the other session's branches: achievements, missions, market, sounds,
  crest surfaces, world pack opening, lower leagues, team-sheet cards...) + GPT's crest sheets
  E and F (art/new-club-crests-e-f), uploaded: E rbxassetid://91585372665200,
  F rbxassetid://94966715178773, set in CREST_IMAGES in StickerBook and StickerServer.
- Studio had been loaded with an earlier copy of crest-surfaces (nothing in it missing from git).
- New ModuleScripts made in Studio: MatchSounds and Missions (ReplicatedStorage).
- Saves: the real stores are StickerBook_v2, CLPoints_v2, CLTeams_v2, Competitions_v2. For a
  Studio test, gsub all four (StickerServer STORE_NAME and Comp.*_STORE in Competitions), not
  just STORE_NAME. Put them back after.
- Checked in Studio (test stores): Club screen with MISSIONS / ACHIEVEMENTS, Play Match list with
  the new crests (Inter Miaowmi, Leeks United, Trabzonsprout, Breadford...), the cat crest on the
  scoreboard and full-time card, a match (coin toss, SKIP) to FULL TIME, no errors in Output.
- Not checked: sounds (all 25 ids are still "": the .ogg files need uploading; the MCP upload
  needs assets/audio approved in Studio's Assistant Settings > MCP Permissions), phones.
- Known: MAN OF THE MATCH panel covers half of the home badge and name on the full-time card.
- GPT art still not wired: art/round2-trophies-cabinet, art/competition-screens,
  art/clearer-celebrations-player-levels, art/grand-finale-v66-handoff, art/club-mascots-collection
  (Mark unsure about mascots).
- Two Claude sessions shared one Studio on 18-19 Dec and overwrote each other's play tests.
  Before loading scripts, compare Studio with git and check no other session is running.

## Sounds uploaded (branch sounds, 19 Dec 2026)
- Mark imported all 25 .ogg files with Studio's Asset Manager (Window > Asset Manager > Import; the
  MCP upload folder setting couldn't be found). Ids found with Open Cloud inventory-items
  (inventoryItemAssetTypes=AUDIO) + GetProductInfo names, filled into MatchSounds.SOUNDS and
  PackShow.SOUNDS.

## Team kits and LEGENDs (branch team-kits, 19 Dec 2026)
- Mark: "players for a team need to wear the new team's kit", "kits for everyone", "team only", "new badges too".
  Anyone in your team wears your kit (home; keeper kit for a GK) and has your badge in the card corner, on the
  team's screens only: Tactics team sheet, Squad details (if he's in the eleven), the GOAL card and MAN OF THE
  MATCH card (findSticker, home side, your team). How: a copy of his entry with teamKit = true; isOurs() counts
  teamKit, so ourStrip/cardCrest/buildAvatar dress him. Sticker Book, packs and market keep his own club's kit.
  The 3D match men already wore the team kit (MatchDay actor kit = homeKit).
- Mark: "only main parody players should be legends; local lads can be trained up but not main cards".
  LEGEND cards (Data.editions, the pack pool) are now 9 parody stars as a boosted edition in their own club's
  kit: Lionel Messy 96, Cristiano Ronaldough 95, Kylian Mbappay 96, Erling Haalandslide 96, Kev De Brownie 94,
  Jude Bellringham 94, Virgil van Dyke 93, William Salibaba 93, Tibo Cortwah 93 (LEGENDS table in FootballData,
  keys "LEGEND|<club>|<name>": never rename). The old made-up four (Leo Longrange, Mick Midfield, Sandy
  Safehands, Rocky Block) are still cards (owners keep them) but no longer come out of packs.
- Checked in Studio (test saves): 9 legends in the pool, old Leo card still known; Tactics: 11 of 11 cards in
  your stripes with your badge, keeper in your keeper kit; Sticker Book: a team player in his club's kit;
  a match: 2 goal cards and MOTM card with your badge/kit; no errors.
- Not checked: Squad details screen, a phone, a LEGEND pulled from a pack, offline tests (packtiers/roster use
  #Data.editions; not run, no Luau CLI here).

## GPT round 2 art + MOTM fix (branch art-and-motm, 19 Dec 2026)
- Full time: the MAN OF THE MATCH panel stays hidden while the full-time card is up (6 s or tap), then shows.
- Merged art/round2-trophies-cabinet, art/competition-screens, art/clearer-celebrations-player-levels,
  art/grand-finale-v66-handoff. 22 pictures uploaded with the MCP (ids in StickerBook HEADER_ART / HEADER_ART._comp
  and Celebrations). HEADER_ART._comp holds the non-header pictures (StickerBook is at the local limit).
- CUPS / CL screens: GPT's header bars; the SERVER CUP bar in the left panel; FINAL AT LEAGUE ARCH picture until
  the draw; once a final is won, a CUP WINNERS card under it (trophy in the well, winner's name).
- Club screen: Trophies row shows GPT's two trophies (grey + padlock until won) with "xN".
- Trophy cabinet: src/TrophyArt.lua (ModuleScript in ReplicatedStorage, part lists made from GPT's .rbxmx; save the
  place). StadiumBuilder puts it in front of the Honours room (stands 3+) at 0.33 scale facing the street, Trim in
  the club colour, every CL trophy then Server Cup on the 9 shelves (info.trophies). The model's "Trophies"
  attribute is the count; Competitions' pushState rebuilds the ground when it changes. Old plain cups only
  without TrophyArt.
- Level badges: sticker LV 2-5 show GPT's bronze/silver/gold/platinum/diamond badge instead of the "LV n" ribbon
  (hidden LevelWords label keeps the words). The player-manager's LV 1-30 keeps the purple ribbon.
- HIGH KICK and BACKFLIP cards: GPT's clearer pictures (image ids only).
- THE GRAND FINALE: Celebrations.FINALE (not in MOVES; in BY_KEY). Yours when all 36 keys in FINALE.needs are in
  your saved collection (hasFinale, worked out each time, never stored); testers have it. Never sold: celebWant
  refuses it, nextCeleb skips it, saves drop it from owned/want. Full time line when the 36th unlock completes the
  set. Celebrations screen: 37th card, "COLLECT ALL 36", no BUY. MatchDay plays its poses on their own 3.8 s clock
  (FAST half), not the usual cap, with a cyan/pink landing ring and a gold burst (Neon parts: particles don't
  show in the ViewportFrame), all removed after. GPT's fx PNGs are not used.
- Checked in Studio (test saves): Club trophies row; a test ground with 2 CL + 3 cups in the cabinet (screenshot) and
  Mark's own ground with an empty cabinet; CUPS (headers, League Arch picture) and CL screens; the Celebrations
  screen (37 cards, new HIGH KICK art, finale COLLECT ALL 36 without BUY); the server refusing to sell or let
  you pick the finale; with this account briefly a tester, the finale picked and run in a 3D match (its ring
  parts appeared); MOTM hidden 6 s then shown. No errors.
- Not checked: how the finale looks (no screenshot of it), the CUP WINNERS card (needs a finished cup), a level
  badge on a real LV 2+ card, the cabinet's left-to-right fix (made after the screenshot), phones.

## Real crowd sounds (branch art-and-motm, 19 Dec 2026)
- Mark: "the crowd audio sounds like shit". The five crowd sounds are now Pro Sound Effects recordings from
  Roblox's free library (licensed by Roblox): crowd_loop 9112779886 (Fight Crowd Walla 1, loops), crowd_cheer
  9120974125 (Wrestling Crowd surges), crowd_ooh 9114013034 (Crowd Reaction "Oh!"), crowd_groan 9114010280,
  crowd_applause 9112766176. MatchSounds.CLIPS plays a piece of each long one (from, len, fade), picked from a
  loudness map (AudioAnalyzer), not by ear. Old made-up ids are in the comment in MatchSounds.SOUNDS.
- Checked in Studio (test saves): a match: 5 cheers played 8.8-13 s of the surge, 12 oohs 0.9-1.9 s, the bed looped
  the whole match. Not checked: how they sound (nobody has listened), the groan and the applause, phones.

## 45-second halves and fitness fix (branch art-and-motm, 19 Dec 2026)
- Mark: "45 seconds halves times pauses and game pauses while you make a choice keep the timer". The match clock
  (mclock in screens.MATCH, StickerBook) now runs in real time: MATCH_PACE.NORMAL.half = 45 s a half (FAST 22.5).
  It stands still while the game waits: quick choices, your shot/save, a goal (card, replay, celebration), the
  SUBS panel and half time. Minute n shows once the clock reaches n; a long commentary line uses up the minutes
  after it (the clock doesn't stop for reading). speed.minute is now only the 3D view's shortest step.
- Mark: "team fitness doesn't seem to work". Fitness was saved and went down (25 a match), but MatchEngine's
  FIT_FULL was 60: anyone above 60% played at full strength and showed LEGS 100%. FIT_FULL is now 100: 76% fit
  plays at 96%, 50% at 91%, 0% at 82% (TIRED_FLOOR unchanged); the late-match fade is unchanged.
- Checked in Studio (test saves): a NORMAL match, kick off to half time 102 s with about 55 s of stops, second
  half 57 s; the SUBS panel held the clock at 3'; the save had every starter at 76% after a match; Engine numbers
  above. Not checked: a quick choice holding the clock (none came up while timed), FAST, the 3D view's timing,
  Auto Pick resting tired men, phones.

## Pixabay terrace crowd (branch art-and-motm, 19 Dec 2026)
- Mark: "i want it to have a real football feel". The crowd is now real recordings from Pixabay's free sound
  effects, cut and levelled by tools/make_crowd_from_pixabay.py (sources and cut points listed there; needs
  pip install miniaudio numpy soundfile). Pixabay's licence: fine in a game, not to be passed on as standalone files,
  so assets/audio/pixabay-src and assets/audio/match-pixabay are in .gitignore. Mark imported the six .ogg files
  with Asset Manager; ids in MatchSounds.SOUNDS. CLIPS is empty now (the files are already cut).
- crowd_loop = St. Pauli v Bochum terraces (45 s loop), crowd_chant = fans singing (18 s, new: 4.5 s after your
  goal, and at 20/38/62/80' while level or winning; one at a time; not on FAST or SKIP or watch).
- Zedge ringtones were NOT used (Mark asked): many are TV rips and real club songs; Roblox's audio copyright check
  would count against Mark's account. The PSE ids tried earlier are in the SOUNDS comment.
- Checked in Studio (test saves): a 4-0 match: the loop looped, 5 roars, 5 chants (4 after goals, 1 at a set
  minute), 5 gasps, applause at full time, every one loaded and played to the end. Not checked: the groan (no
  goal against), how any of it sounds (nobody has listened), phones.
## GPT art round 2 + new crests (branch wire-gpt-art)
Not checked in Studio yet. Mark (19 Dec): "The reskins ok go". Merged GPT's art/new-club-crests-e-f (latest redesign),
art/clearer-celebrations-player-levels, art/competition-screens, art/round2-trophies-cabinet. NOT the mascots
(art/club-mascots-collection: Mark isn't sure).
- NOTHING IS UPLOADED YET: every new id is "" (0 in Celebrations), and each falls back to the old look. The list, order and
  target constants: docs/art/UPLOAD-ROUND-2.md (20 PNGs). After uploading: `python3 tools/fill_ids.py ids.txt` (lines
  "<file name> <id>"; finds each constant by its `-- upload: <path>` comment; --dry-run to preview).
- Crests E/F: GPT's cells match ClubCrests and assets/ui/crest-map.csv exactly (28 of 28, sheet letters too; every badge
  inside its 256 cell, F's bottom row blank), so no map change. CREST_IMAGES.E/F in StickerBook and StickerServer.
- Level badges (lv1-5, bronze to diamond): SCENE_ART.round2.levels in StickerBook (kept inside SCENE_ART: no new top-level
  locals). makeCard puts the badge (LevelBadge, attribute Level) where the "LV n" ribbon was, from LV 2 as before; your
  player-manager card keeps its purple text ribbon (LV 1-30, no art for that). Squad details (computer preview and phone
  details) get a 28 px badge before the level line. No id = the text ribbon as before.
- Celebrations: Celebrations.NEW_CARDS["high-kick"/"backflip"] replace those two cards' pictures once filled; 0 = the old
  uploaded pictures stay. The locked versions aren't used (the screen greys the normal one).
- CUPS / CL (still DESK_ONLY): cups-header and champions-league-header are the title bars (HEADER_ART.CUPS/CL when filled;
  title() keeps their right end from x 600 as drawn, not 720). SERVER CUP panel: server-cup-header bar. An 8-team bracket
  (cup or CL) goes on GPT's bracket picture with names/scores in the manifest's slots (MAP in drawBracket; the phone picture is
  used in these panels because it fits bigger, never stretched); badges hidden (ties don't carry them; names take the room),
  scores only after a result, pens/walkover after the winner's name, a yellow ring on your tie. 4-team cups and no art = the
  old columns. CUPS left panel: League Arch card while the final is next/live (cupView.atArch), CUP WINNERS card with the
  champion's crest or badge and name when done (cupView.champion; Competitions: human entries now carry style), else the
  players list. Server Cup trophy beside the rules, CL trophy top right of the knockout panel (gold if you've won one,
  locked picture if not). Club screen Trophies fact: two small trophies before "n / n". Notices "YOU WON THE SERVER CUP!" /
  "CHAMPIONS LEAGUE WINNERS!" get the trophy picture. Trophy models / cabinet (.rbxmx) not used.
- Studio scripts that change: StickerBook (UpdateSourceAsync), StickerServer (crest ids only), Celebrations, Competitions,
  ClubCrests (comment only).
- Checked offline only: luau-compile all 22 src files (also with fake ids filled); roster, competitions (76),
  playermanager (3928), achievements (444) pass. tools/fill_ids.py on a scratch copy: all 20 filled (22 lines, crests in both
  scripts), unknown name / bad id refused, dry run writes nothing. A scratch layout harness (tests/runtime.lua's mocks, not in
  the repo) with fake ids on the computer board and phones 760x390, 844x390, 900x414: CUPS in 6 states (sign-up, 4-team,
  8-team, final, done with a league club, done with you), CL, CLUB, SQUAD details, a notice: 6139 inside/overlap checks,
  0 problems (it does catch a trophy moved onto the rules). Smallest new text: 12 px scores on the CUPS/CL board = 7.1 px on a
  760x390 phone (the shrunk DESK_ONLY board; the old "to play" line was the same size). Without ids: 24 screens show the old
  look (plain bracket, players list, text ribbon, Play Match bar), old celebration pictures.
- Not checked: anything in Studio, the real pictures in Roblox (no uploads yet; the mock only measures boxes), real Gotham
  widths, how the badges read at card size, a real cup/CL week, a real phone. tests/runtime.lua still has its known failure.

## Old Daily Challenge retired (19 Dec 2026)
- Mark: "Do what's best". Season.daily no longer pays (no-op); the Season screen's DAILY panel is now
  "DAILY MISSIONS" with a SEE TODAY'S MISSIONS button (show("MISSIONS")). tests/testcareer updated.

## Fair pay (branch fair-pay)
Not checked in Studio yet, and the offline test was NOT run (no Luau CLI on Mark's PC). JOBS.md job 2, Mark (19 Dec):
"the better your team is, the less coins you get for winning against lower teams... so it's more fair games".
- One table at the top of StickerServer: FAIR_PAY = { fullWithin 5, cutPerPoint 0.06, floor 0.20, bonusPerPoint 0.03,
  bonusCap 0.50, goodMatch 5 }. The helpers hang off the same table (FAIR_PAY.ratings, .multiplier, .coins, .state) so
  StickerServer's main chunk gains only one local (it is about as close to Luau's register limit as StickerBook).
- Ratings: strength() at kick-off for both sides (live.ratings, the GIANT KILLER numbers). Opponent from 5 below you
  upwards = full pay; each point weaker beyond 5 takes 6% off; never under 20%. Opponent stronger: +3% a point above
  you, up to +50%. Only the win bonus (30) and goal coins (5 a goal, in any result) are scaled, rounded to whole coins;
  the 10 for playing, the draw's +10 and gate money never are. Starting lads (~75) v the weakest club: a 1-0 win pays
  17 + gate (was 45 + gate); v a club 10 points above: 56 + gate.
- Only normal PLAY MATCH matches against a league club (live.fair: no Season mode, not a player). Season fixtures
  (league and cup modes: you can't pick the opponent), derbies/challenges (both sides), server cups, Champions League,
  missions, achievements, streak, free packs and gate money are unchanged.
- State: stateFor sends fairPay = { rating, full, clubs = { [club name] = { win, pct, good } } }: win = what a 1-0
  win would pay now (scaled + gate), pct = the share, good = within 5 either side. Only for show; the pay is worked out
  at full time on the server from the kick-off ratings (club ratings are the same eleven the engine picks, cached in
  FAIR_PAY.ratings, also the GroundPreview Rating attributes).
- Full time: result.fairPay = { pct, mine, theirs } and result.fairPayNews: "Easy win: <club> are well below your team,
  so only N coins. Try a club nearer your level!" (N = all the coins, gate included); a draw/loss with goals cut:
  "<club> are well below your team, so your goals paid less..."; a win v a stronger club: "Big win: <club> are stronger
  than your team, so +N bonus coins!". No pop-ups, no countdowns.
- StickerBook (no new top-level locals; all inside screens.PLAY and the full-time code): PLAY MATCH computer list has
  a new column A WIN PAYS ("WIN +72", green at full pay or more, white 60-99%, grey under 60%) with GOOD MATCH under
  it; STRENGTH/RATING columns a bit narrower. Phone rows: club name on top (shrinks to fit), "WIN +17  GOOD MATCH" under
  it. The side panel's pay sentence mentions it. Full-time card: the fair-pay line under the coins (FairPay label) and
  in the news/Key Moments ("● ..."). Button names unchanged.
- Offline test tests/fairpay.lua (in check.sh), written but NOT run: table edges (exactly 5 below, just past, the
  floor and cap exactly, bad numbers), whole-coin pay incl. draws/losses, the state figures for every club, real
  matches through the remotes v the weakest, the nearest and the strongest club (every coin from the kick-off
  ratings, the full-time lines), Season league fixtures and derby challenges paid as before.
- Not checked: running any test, anything in Studio (the new column and phone rows, the card line's fit on GPT's
  full-time art, which may sit on the frame's bottom edge), whether the numbers feel right to the boys.
## Season fixtures (branch season-fixtures)
Not checked in Studio yet. JOBS.md 4e (Mark, 19 Dec): "worried about getting to the top of the league just by playing the
same team over and over". Before, every PLAY MATCH match earned Champions League points, so beating the weakest club
10 times a day topped the table.
- FIXTURES vs FRIENDLIES (decided on the server, never the client): PlayMatch(club, mode). mode "league" / "cup" / "next"
  = a SEASON FIXTURE: the server takes the opponent from the season (Season.fixture / Season.nextFixture), whatever club
  name the client sends; any other mode is refused. No mode (a club picked from PLAY MATCH) = a FRIENDLY. live.mode
  says which; fullTime only calls Comp.matchPlayed (CL points) and Season.finish (the table) for fixtures. Friendlies
  still pay coins (whatever the pay table says), XP, fitness, record, missions and achievements as before.
  Challenges (derbies) aren't fixtures either: no CL points for either side now (they were the challenger's).
- Labels: payload.matchLabel / payload.friendly. Match screen: a line at kick off, "FRIENDLY - doesn't count for the
  league" (dim) or "LEAGUE FIXTURE 3 of 10 (AWAY): counts for the table" / "FCG CUP SEMI-FINAL: a season fixture"
  (accent). Full time (◆ line, clNews): "FRIENDLY - doesn't count for the league: no Champions League points."
  PLAY MATCH's hint line says "FRIENDLY - doesn't count for the league (play your fixtures on SEASON)" (phone: the
  first part only; it used to show your formation and style there). FRIENDLY_LABEL is a global in StickerServer.
- The league (src/Season.lua): you + 5 clubs of your division, each twice: rounds 1-5 at home (exactly the old 5-round
  schedule), rounds 6-10 the same pairings with home and away swapped (Season.pairings; every club plays once a round,
  all 30 home-and-away pairings once). Season.ROUNDS 10. The cup's 3 rounds sit after league rounds 3, 6, 9
  (Season.CUP_AFTER) in the fixture list: L L L CUP-QF L L L CUP-SF L L L CUP-F L (13). A cup draw = replay (stays
  next); knocked out = the later cup rounds show OUT. Promotion/relegation unchanged: top two up, last down, at the end
  of the 10 rounds; START NEXT SEASON once the league and cup are both done.
  Away fixtures are still played at YOUR ground (atHome stays true: your gate money, your stadium in 3D). "Away" is the
  fixture list's H/A only for now; a real away ground needs a club stadium in the match payload (not done).
- Saved season (profile.season): v = 2, length = 10, results[round] = {gf, ga} (yours), cupResults[k], cupOut.
  Season.clean on load: old saves (no v) half way through the 5-round season carry on into round 6-10 (their first 5
  rounds were the same fixtures); an old save already finished (round 6 with nextDivision) stays 5 rounds long so START
  NEXT SEASON works, then the next season is 10. Bad numbers are clamped, a table of the wrong size starts the season again,
  a missing/rubbish season = a new one.
- State: stateFor sends fixtures = Season.fixtures(s) (kind, round, name, home, label, done, out, gf, ga, next).
  (league / cup are still sent as before.)
- Screens: SEASON (computer): league table (rows 33 apart, "Top two go up, last goes down" by the LEAGUE heading), then
  FIXTURES (a scrolling list: "R3  H  v Club   2-1  W", cup rows "CUP QF", the next one in accent with NEXT / REPLAY,
  OUT rows dim; scrolled to the next one) and a big PLAY NEXT FIXTURE button (two lines: "v Club (HOME) · LEAGUE 3 / 10";
  "SEASON FINISHED / START NEXT SEASON" when it's all played). Phone: table rows 25 apart, the button, then the list.
  The old LEAGUE / QUARTER-FINAL option buttons are gone (playRound is still there, unused). CLUB home: the same big
  button (named PlayNextFixture) under the three tiles (computer 52 high, RECENT RESULTS 60 shorter; phone 44 high in
  the scrolling page). Both are screens.fixtureList / screens.playNextFixture (on the screens table, no new top-level
  locals). No existing button renamed.
- Competitions: rules text on the CL screen and the over-the-cap line now say fixtures ("10 fixtures a day count").
- CHAMPIONS LEAGUE POINTS A WEEK (the cap is unchanged: the first 10 fixtures a UTC day count, 3 a win, 1 a draw):
  | | most possible | what it takes |
  |---|---|---|
  | before | 30 a day, 210 a week | any 10 matches: pick the weakest club (Dungannon Swiftlets, rated ~56 v the starting lads' ~75) 10 times a day; an estimated 75-85% wins = about 25 a day, 170-180 a week, with no skill |
  | after | 30 a day, 210 a week | win all 10 fixtures every day: every club in your division home and away plus the cup; a whole season (11-13+ fixtures) is about a day at the cap |
  Realistic after: against a division as good as you (the tests/choices.lua numbers: ~42% wins, ~19% draws) 10 fixtures
  = about 14-15 points a day, about 100 a week at the cap. A team too good for its division wins it and goes up after
  10 league rounds (one day), so you can't stay in an easy division: the points come from being good, not from hours.
  Playing 4 fixtures a day = about 6 a day, 40 a week. (Estimates from the old simulation numbers: not re-simulated,
  the Luau CLI isn't on this PC.)
- Tests: new tests/fixtures.lua (in check.sh): each opponent twice (home once, away once), all 30 pairings, every club
  once a round, cup after rounds 3/6/9, next-fixture order through a whole season (cup replay, cup out, OUT rows never
  next), results kept, promotion and relegation, old half-way and finished saves, bad saves; on the real StickerServer
  with the real Competitions points code: friendlies v a division club = 0 points and no table, still pay and XP; a
  "league" request with a made-up club plays the season's opponent; bad modes/clubs refused; PLAY NEXT FIXTURE through 13
  fixtures (10 counted, the cap line after), a friendly after the cap, a new day; season over = noFixture, then START NEXT
  SEASON; a challenge = no points either side; save/load of the season, results and points; an old 5-round save through
  the real load (cup QF next after round 3); a rubbish season. tests/testcareer.lua (10 rounds, each club twice home and
  away) and tests/competitions.lua (friendlies 0, fixtures via PlayMatch "next" capped at 10, challenge 0) updated.
- NOT RUN: the Luau CLI isn't installed on this PC, so none of the tests above (new or changed) have been run, and
  nothing was compiled. Not checked: anything in Studio, how the fixture list and the big buttons look (computer and
  phone; the RichText two-line caption), the kick-off label, Club's shorter RECENT RESULTS box, merging with fair-pay /
  trading / looks-shop / match-view (all four touch StickerBook/StickerServer).
## Match view fixes (branch match-view)
Not checked in Studio yet. JOBS.md job 4 (Mark, 19 Dec): code parts only (the chants are another session's job).
- Smooth 3D men (MatchDay): the live play already eased everyone's target, but the drawing jerked: legs snapped
  between a full stride and none as a man crossed a tiny speed line, he flipped to face every wobble, the TV camera
  cut into each shot, and every man was ~30 separate CFrame writes a frame. Now move() draws him smoothly in the same
  one RenderStepped loop (no tweens): in live play the drawn man (a.shown) eases to where the play puts him
  (1 - e^(-follow*dt) a frame, so a new chaser or attack never makes him jump); in scripted moments (shots, your
  shot/save, celebration) he's drawn exactly on the already smooth path; he turns smoothly (towards where he's
  going, or the ball when standing); his legs swing by distance covered (none standing, full at a run); a cut
  (t = 0, a jump over 7 studs, not drawn for 0.3 s) puts him there at once. The shot camera now glides from the live
  camera. Plain men's body, head, shorts, hair and kit prints are one Model (one PivotTo a frame) + 6 limb parts.
  Numbers: MatchDay.SMOOTH at the top (follow 14, turn 9, gait 7, walk 5, stride 2.4, maxStep 15, snap 7, stale 0.3,
  camera 5). Shots start from where the men are drawn (a.shown).
- Card men: MatchDay.CARD_MEN at the top: "auto" (default) = the 22 players are their sticker-card selves
  (CardPlayer.geometry: kit, badge, skin, hair, face, shirt number on the back) on computers and tablets, plain men
  on phones (StickerBook passes layout.phone = PHONE to all three MatchDay.start calls; without it a screen under
  500 high counts as a phone); true = always, false = never. Each card man is 5 rigid Models (body+head, 2 arms,
  2 legs) on CardPlayer's joints (REST, joints, same as the celebration), so his run is 5 PivotTos a frame; the
  tiniest bits (eye glints, studs, teeth, tongue, dimple, soles) are left off. Bench, managers and referee stay plain.
  The your-shot / your-save / celebration poses still swap in a separate "Star" model as before.
- Celebration camera (scene.celebrate): ViewportFrames can't raycast, so it checks by hand (like PackShow.view): the
  line from the scorer's chest and head to the camera against the stadium's solid parts (Transparency < 0.5, over 0.8
  studs; listed once, then only those near him) and the other men as drawn. It tries the old touchline close-up, then
  35/70/110 degrees either way, then the far side; boxed in = closer on the side with most room (not under 6 studs).
  The scorer faces that camera; every frame the camera aims at his body where it is now (lifts, slides), and every
  0.25 s re-checks and glides to a clear side if someone walks in. MatchDay.CELEB_CAM (height 7, fov 34, closest 6,
  recheck 0.25, glide 4).
- Subs and stand-ins: scene.sub(side, off, on, look) renames the 3D man coming off (card men are rebuilt with the
  new man's look). StickerBook's swapDot calls it and keeps the list (dots.subs3D, copied onto each new result by
  regroup as result.subs3D) so a 3D view built later (switching from FLAT, or your shot) replays them. A name with no
  3D man: scene.shot / celebrate use the man last shown shooting, else his side's outfield man nearest the ball,
  dressed with the scorer's name (dress(..., as)). Before this a sub's goal showed no shot and no celebration in 3D.
- Wiring checked in code: scene.celebrate(ev, pick, FAST, speed.celebrate) runs for every home goal while the 3D view
  is showing (engine goals after scene.shot + replay; your shot after scene.kick/backToMatch), not for away goals,
  watched finals or SKIP; MatchDay.celebrate itself handles side "away" or 1/-1. A view switched on from FLAT is built
  by sync3D at the end of the minute, so a goal in that same minute is still a flat one (gets the flat card).
- Flat view goal card (StickerBook showGoal, after the goal roar, only when not in 3D): a navy card slides in at the
  side of the pitch away from the end where the dots celebrate (yours: left; theirs: right): the scorer's sticker
  (makeCard via findSticker; no card if he isn't found), GOAL! (yellow yours / soft red theirs), "Name 23'", the score.
  2.5 s (FAST 1.2 s) or a tap (FlatGoalCard is a TextButton), then slides out; the big GOAL card follows as before.
  Reduced Motion: appears and goes without sliding. No flashing. SKIP: not shown. Code inside showGoal in a
  (function() ... end)() block (no new locals in the match screen or main chunk). Flat matches are ~2.5 s longer a goal.
- Checked offline only: block/bracket balance of the changed files (a Python counter: function/if/do vs end, repeat vs
  until, brackets) and the new source checks emulated in Python. The Luau CLI isn't installed on this PC, so nothing
  was compiled or run: tests/matchsounds.lua has a new PART 4 (33 source checks: the constants, one RenderStepped loop,
  no tweens, the smoothing lines, card men switch, celebration camera, stand-in, scene.sub and the replay, phone flag on
  all three MatchDay.start calls, swapDot/regroup, the flat card's place, makeCard, GOAL!, score, Reduced Motion, tap,
  2.5/1.2 s, no flashing, the celebrate call) but it hasn't been run.
- Not checked: anything in Studio: the frame rate before/after (Mark asked; card men are ~45 parts each vs ~30 plain,
  set CARD_MEN = false if it drops), how smooth it looks, the card men's run cycle direction (kick leg and arm swing
  signs worked out on paper), the shirt number on card men's backs, the celebration camera on several moves and
  grounds, an away or sub scorer for real, the flat card on computer and phone, tests/runtime.lua (still its known
  MatchDay.start Connect failure; its mock has no Model:PivotTo, MatchDay falls back to per-part CFrames there).
## Face-to-face trading (branch trading)
Not checked in Studio yet. Job 4c (Mark, 19 Dec 06:12-06:16): walk up to a player, TRADE, look through each other's
albums, swap spares, safe from scams. Cards and coins only (coins only as the fixed top-up); no Robux, no "I'll give
you it after", no gifts for nothing.
- New ModuleScripts: src/TradeRules.lua -> ReplicatedStorage `TradeRules` (pure rules, the server and the client use the
  same code); src/TradeServer.lua -> ServerScriptService `TradeServer` (started from StickerServer with Trade.start(ctx),
  like Competitions). TradeServer makes RemoteFunction `FaceTrade` and RemoteEvent `FaceTradeEvent` in StickerRemotes.
  Missing TradeServer or TradeRules = no face-to-face trading (the MARKET board then also skips the like-for-like check);
  everything else runs. Save the place after adding them.
- RULES (TradeRules, numbers at the top): tiers 1-STAR .. 5-STAR, TEAM OF THE WEEK = 5-STAR, LEGEND above (tierOf; gold
  stars, academy, starters and ME cards can't be traded). Like for like; THREE of a tier stand in for ONE of the tier just
  above (one step only: nine 3-stars are no 5-star). Coins can fill a missing card at a fixed price: PRICES = the market
  BUY price (75/150/400/1200/6000; must match Data.MARKET_PRICES, the test checks), LEGEND 18000 (three 5-stars). A
  missing card costs its tier's price, or the missing lower cards' price if that's less (two 4-stars + 1200 for a
  5-star). Each side needs at least one card. READY is greyed with "NOT A FAIR SWAP: ADD 1 MORE 4-STAR OR ADD 1200 COINS";
  USE COINS puts in exactly that (the server works it out; any other amount isn't fair). TABLE_MAX 8 cards a side.
- The MARKET TRADE & SELL board is like for like too (StickerServer "request"/"accept": "NOT A FAIR SWAP: like for like
  only"). Still one spare for one spare there (no coins on the board).
- What can go on the table: plain spares (you keep one, shiny copies stay yours, the spare listed on the MARKET board is
  kept), same as the board. tradeOk / swapBlocked as the board. Needs a saved profile (canSave) when saving is on.
- Flow: TRADE prompt (ProximityPrompt TradePrompt in each other player's HumanoidRootPart, made on each player's own
  screen, key T, 12 studs). Server checks: within 20 studs, not in a match (profile.live) or opening a pack, not already
  trading, one request every 10 s per player, the other hasn't BLOCKED you or turned requests OFF. Request card (right of
  the screen): ACCEPT / DECLINE / BLOCK, goes after 20 s. Trade window (own ScreenGui FaceTradeGui; computer board
  1000x590, phone board 740x372, scaled to fit): YOU GIVE / YOU GET tables (real cards, tier under each, x2, coins),
  READY/CONFIRMED ticks, YOUR SPARES (tap to put one on; tap a card on your table to take one off) and <NAME>'S ALBUM
  (everything they own, with spares marked) tabs, the message line, USE COINS, READY, CONFIRM, CANCEL, seconds left.
- Any change (a card, coins, NOT READY) clears both READY/CONFIRM and locks CONFIRM for 3 s (CONFIRM_LOCK).
- ESCROW: both READY -> the server checks it all again (fair, every card still a spare, coins there), takes both sides'
  cards and coins off them into profile.f2f.held = { id, with, withId, give, take } and saves both at once (a failed save
  = called off, all back). The window says HELD and shows YOU GIVE / YOU GET in full (name, club, stars, tier, plain, LV 1:
  a traded copy is a plain spare, its XP stays on the copy you keep). Rare cards (4-STAR+) ask "ARE YOU SURE?" first.
- Both CONFIRM: re-check both held lots still match the table, then ONE decision record ("f2f_<guid>" in the main store,
  first writer wins, the same decision() the board's swap uses), then each gets exactly what the other had taken off him,
  saved. Crash between: on join (Trade.joined) a held lot asks the decision record "cancel": no commit written = your own
  back; commit written = you get the swap. Store down on join = it stays held (and saved) and is asked again (5 tries).
- Called off (everything straight back, saved): CANCEL, 60 s with nothing happening (TIMEOUT), more than 35 studs apart
  (WALK_AWAY), leaving (StickerServer's PlayerRemoving calls Trade.leaving before the save), a match or a pack starting.
- Done: cards fly across the window, a sound (PackShow reveal_4, if PackShow is there), "TRADE DONE!", a notice with what
  you got and gave, gold stars checked (checkGold).
- TRADE HISTORY: profile.f2f.log, the last 20 trades (when, with whom, gave, got), on MARKET > TRADE & SELL (TRADE HISTORY
  button top right on a computer, HISTORY at the right of the note line on a phone). The panel also has TRADE REQUESTS:
  ON/OFF (profile.f2f.off) and UNBLOCK ALL (n) (profile.f2f.blocks). StickerServer saves profile.f2f as it is
  (loadProfile keeps saved.f2f; TradeServer.clean tidies it on join).
- StickerServer changes (small): load TradeServer/TradeRules at the top, f2f in loadProfile and writeProfile, the board's
  like-for-like line, Trade.joined in onJoin, Trade.leaving in PlayerRemoving, Trade.start(ctx) before PlayerAdded.
  StickerBook: one (function() ... end)() block before DAILY STREAK (all of it waits for the remotes in a task), which
  also wraps screens.MARKET to add the TRADE HISTORY button.
- Checked: nothing has been run. The Luau CLI isn't installed on this PC, so tests/trading.lua (new, in check.sh: the rules
  incl. 3000 random tables, requests/range/spam/block/OFF/decline, escrow and the save, CONFIRM lock, a change while held,
  the swap with nothing made or lost, history (20), leaving mid-trade, crash while held, crash after the commit, store
  down on join, ownership re-check at READY and at the swap, decision/save failures, timeout, walking away, match/pack,
  the real StickerServer saving f2f and the board refusing a 4-star for a 3-star) was written but NOT run, and nothing was
  compiled (only a bracket/keyword balance check by script).
- Not checked: everything in Studio (two players: Test > Clients: 2), the window and request card on computer and phone,
  the prompt over players, the fly-across, real DataStores, a server crash for real.
## Looks shop (branch looks-shop)
Not checked in Studio yet, and NOT RUN AT ALL: the Luau CLI isn't installed on Mark's PC, so tests/looksshop.lua
(new, in check.sh) and every changed file were only checked by eye and a rough block-balance script.
JOBS.md job 3: "Robux = looks only, plus stadium upgrades and mascots".
- Robux buys looks only, nothing else. The coin bundles (500 Coins 3747419457, 1200 Coins 3747419463) are
  retired like the packs (`retired = true`, ids kept): never offered, "buy" refuses them, but a receipt Roblox is
  still retrying is handed over once (ProcessReceipt's PRODUCT map still has every Data.SHOP product).
- Gate money is gone (GATE_MONEY_PER_LEVEL = 0 in StickerServer; the code is kept so fullTime is unchanged).
  A typical home win, 2-0, at stands 2 / screen 1 / shop 1: before 10 + 30 + 2x5 + 5x4 = 70 coins (fully built
  85); after 50. Away wins and challenges never had it. Market/pack prices are unchanged (the Player market
  section's "50-75 a win" is now about 50-60). Screens no longer mention gate money (Club tile, help text, GROUND).
- Ground upgrades: each level for coins as before OR Robux (Data.LOOKS.upgrades: one developer product a level).
  A Robux product gives the NEXT level up (whatever level it was made for), so nobody pays for one they already
  built with coins; fully built = granted, nothing happens. Levels bought with Robux are kept in
  profile.looks.robuxGround and never count for coin-paying achievements (Builder, Sold Out, Full House:
  Achievements.progress subtracts them).
- New files: src/Looks.lua (ModuleScript `Looks`, ReplicatedStorage: shared rules), src/LooksShop.lua (ModuleScript
  `LooksShop`, ReplicatedStorage: the screen, card frames, mascots walking), src/MascotArt.lua (ModuleScript
  `MascotArt`, ReplicatedStorage: GPT's six mascots from art/club-mascots-collection as part lists; remake with
  `py tools/make_mascot_art.py`), src/LooksServer.lua (ModuleScript `LooksServer`, ServerScriptService: receipts,
  actions, dressing grounds/boots), src/LooksWorld.lua (ModuleScript `LooksWorld`, ServerScriptService: the
  stadium makeover parts and shows). Missing modules = no looks shop, everything else runs. Save the place after.
- Prices: ONE table, Data.LOOKS in FootballData (items, bundles, upgrades, TRY_SECONDS, WORDS_MIN/MAX).
  Most items R$ 25-150, bundles 199-399 (always cheaper than the parts; refused once you own most of it).
- LOOKS SHOP screen (screens.LOOKS; GROUND's "★ LOOKS SHOP" and the old SHOP's middle column, both named
  OpenLooksShop): tabs STADIUM / KITS / CARDS / PLAYER / GOALS / BUNDLES, a FEATURED THIS WEEK strip (one item
  a week in turn, no countdown, no discount), tiles with TRY (45 s at your ground or on you), BUY R$ (id 0 =
  the price shows, no button), USE / IN USE (one per slot), WORDS for ad boards and the stand name, OWNED,
  COMING SOON. Passes (Gold Kit, Pitch, Fireworks) and the celebration unlock are shown in KITS/GOALS but still
  bought through the old SHOP code. Testers get everything free (FREE button, granted for real).
- Done: shop framework, receipts, stadium paint (club colour / stripes / chequers), metallic/neon finish,
  seat mosaic (your badge), ad boards with your words, big name sign, flags, extra and coloured floodlights,
  kick-off light show, pre-match fireworks, smoke flares, tifo, LEGEND statue (your best LEGEND card's name),
  entrance arch, NAME A STAND (sign over the main stand + first kick-off commentary line), six mascots (walk the
  forecourt waving; drawn on each player's own screen from a LooksMascot marker, only within 260 studs), card
  frames (drawn in code until GPT's frames are uploaded; shown round your own stickers in the BOOK/ALBUM; the
  player attribute CardFrame + LooksShop.frameCard(card, frame) are there for the trade table), boots (avatar),
  goal effects (smoke / lightning / confetti at your ground on your home goals: OwnerGoals attribute),
  "MADE AT <CLUB>" plaque at the gate so visitors see it.
- TODO (COMING SOON in the shop): scarf wall, smoke-cannon tunnel, premium kit packs (flash/neon/retro),
  hairstyles. Card frames on the trade table (the trading branch can call LooksShop.frameCard with the
  owner's CardFrame attribute). Frame pictures and all icons (assets from art/robux-looks: set item.icon /
  item.image to the rbxassetid ids; "" = drawn in code).
- Your own words (ad boards, stand name): 3-28 letters/numbers/spaces/. ' & - !, once a minute, then
  TextService FilterStringAsync + GetNonChatStringForBroadcastAsync; any # or a failed filter = refused. Saved as
  typed and filtered again on every join.
- Receipts (LooksServer.receipt, asked first by StickerServer's ProcessReceipt): once per PurchaseId
  (profile.receipts), only PurchaseGranted after the save worked, otherwise taken back (looks and ground) and
  NotProcessedYet. Never with saving off. Saved as profile.looks = { owned, pick, words, robuxGround }
  (Looks.clean on load; bad saves = empty).
- PRODUCTS TO CREATE (developer products, Open Cloud), then put the ids in Data.LOOKS (`id = 0` now):
  | key | name | R$ |
  |---|---|---|
  | paintClub | CLUB COLOUR PAINT | 49 |
  | paintStripes | STRIPED STANDS | 75 |
  | paintChequers | CHEQUERED STANDS | 75 |
  | finishMetallic | METALLIC FINISH | 99 |
  | finishNeon | NEON FINISH | 99 |
  | mosaic | SEAT MOSAIC | 99 |
  | adBoards | YOUR OWN AD BOARDS | 75 |
  | nameSign | BIG NAME SIGN | 49 |
  | flags | FLAGS & BANNERS | 49 |
  | extraLights | EXTRA FLOODLIGHTS | 75 |
  | colourLights | COLOURED FLOODLIGHTS | 99 |
  | lightShow | KICK-OFF LIGHT SHOW | 125 |
  | ledRoof | LED ROOF STRIP | 49 |
  | preFireworks | PRE-MATCH FIREWORKS | 99 |
  | flares | SMOKE FLARES | 75 |
  | tifo | TIFO | 125 |
  | statue | LEGEND STATUE | 150 |
  | arch | ENTRANCE ARCH | 99 |
  | standName | NAME A STAND | 99 |
  | mascotBear / mascotSeagull / mascotBulldog / mascotSheep / mascotBadger / mascotFox | BEAR / SEAGULL / BULLDOG / SHEEP / BADGER / FOX MASCOT | 99 each |
  | frameGold | GOLD FRAME | 49 |
  | frameFlaming / frameIce / frameLightning | FLAMING / ICE / LIGHTNING FRAME | 75 each |
  | frameDiamond / frameRainbow | DIAMOND / RAINBOW FRAME | 99 each |
  | bootsCherry / Citrus / Cobalt / Onyx / Orchid / Pearl | CHERRY ... PEARL BOOTS | 25 each |
  | bootsGlowAqua / bootsGlowLime | GLOW AQUA / GLOW LIME BOOTS | 49 each |
  | goalSmoke / goalConfetti | GOAL SMOKE / GOAL CONFETTI | 49 each |
  | goalLightning | GOAL LIGHTNING | 75 |
  | bundleMatchday | MATCHDAY BUNDLE (bundle) | 199 |
  | bundleMakeover | STADIUM MAKEOVER (bundle) | 249 |
  | bundleGoalParty | GOAL PARTY (bundle) | 225 |
  | bundleFrames | FRAME COLLECTION (bundle) | 349 |
  | bundleBoots | BOOT ROOM (bundle) | 199 |
  | bundleMascots | MASCOT SQUAD (bundle) | 399 |
  | upgrades.stands 1-4 | STANDS LEVEL 1 / 2 / 3 / 4 | 49 / 75 / 99 / 149 |
  | upgrades.lights 1-2 | FLOODLIGHTS LEVEL 1 / 2 | 49 / 99 |
  | upgrades.screen 1 | BIG SCREEN | 75 |
  | upgrades.shop 1-2 | TEA HUT / CLUB SHOP | 49 / 75 |
  Not to create (COMING SOON or existing): scarfWall, tunnel, kitFlash/Neon/Retro, hair*, and the passes/celebration
  (kitGold, kitPitch, goalFireworks, goalCeleb point at the existing Data.SHOP items).
- Studio objects: the five new ModuleScripts above; StickerServer makes RemoteFunction StickerRemotes.LooksAction
  and RemoteEvent StickerRemotes.LooksChanged through LooksServer.start (nothing to make by hand).
- Not checked: anything (no Luau here: not compiled, not run). In Studio: how everything looks (paint, mosaic,
  signs, lights, shows, mascots walking/waving, boots on R15/R6, frames), positions on the turned south row,
  frame rate with six dressed grounds, a real purchase, the filter on a live server, the shop on a phone.

## Live match on the pitch (branch live-pitch)
Not checked in Studio yet. JOBS.md job 4d (Mark, 06:21: "simulate the match on the actual pitch in the overworld, so
people can come around and watch"). Looks only: no match, coin or save changes.
- What happens: while someone plays a normal match (PLAY MATCH / a fixture: the interactive ones, always at his own
  ground), the same match is played out on the real pitch at his ground, in step with his match screen. Players near
  that ground (LivePitchServer.RANGE 150 studs from the pitch centre; grounds are 220 apart) see the 22 men, the ball,
  shots, saves, goals, subs and the scorer's celebration; "LIVE: <CLUB> v <CLUB> 1-0 34'" (HALF TIME / FULL TIME)
  hangs over the entrance gate, and his Big Screen (if built) shows LIVE, the names, the score and the minute; the
  crowd bed, chants (MatchSounds.CHANT_MINUTES and after a home goal), cheers/groans, oohs, whistles, kick/net/post
  play as 3D Sounds at the ground (MatchSounds.cues, the same table as the match screen); a goal puts GOAL! <NAME> on
  both signs for 4 s and confetti in the scorer's kit colours at that end. Full time: everyone stops, whistle and
  applause, the crowd fades, the men stay 20 s (LivePitch.LINGER), then go. Challenges, cups and CL ties don't show.
- How watchers get it (no server-moved parts, no positions sent): StickerServer's respond() hands each step's payload
  to LivePitchServer (hook.step). It keeps only pitch events (goal/save/miss/sub/halftime with side, shooter, passer,
  who, on/off, a post flag; no commentary) and fires RemoteEvent StickerRemotes.LivePitch to players near the ground
  (and to the player himself wherever he is): "start" once (teams/kits/badges/weather, pitch centre + turned flag,
  his picked celebration, all events so far), "tick" when something changed (the minute his screen shows + new
  events only + his next stop minute), at most every LivePitchServer.TICK 0.3 s, "end" (final score), "stop" (walked
  away / left / a minute after full time). The minute: StickerBook's match loop reports each minute it shows
  (screens.livePitch.minute -> FireServer "minute", at most every 0.15 s with a trailing send); the server takes it
  only from the match's own player, never backwards, never past what it has played (REPORT_GAP 0.12). A screen that
  never reports gets the server's clock (FALLBACK_MINUTE 1.2 s a minute). The server plays up to 5 minutes ahead, so
  watchers hold the next few events already but only play them when his screen gets there.
- Each watcher's device (src/LivePitch.lua) replays it with MatchDay's own play: MatchDay.start in a new WORLD MODE
  (layout.world = CFrame of the pitch centre, turned 180 for the south row like StadiumBuilder info.turn): the same
  live play, SMOOTH easing, CARD_MEN, scene.shot / sub / celebrate / finish, drawn at world * (pitch spot); no second
  stadium, fans, weather or banner; the camera is a spare nobody looks through. The driver walks the minutes: a
  minute's shot events run scene.shot, then scene.minute points the play at that attack; 3+ minutes behind his screen
  = quick shots, 8+ behind (just walked in, SKIP) = no shots, straight to the minute. Walking in mid-match starts at
  the current minute (score from the events), subs so far applied. Kick off seen from the start = the walk-out.
- Phones (StickerBook's PHONE): plain men (CARD_MEN "auto"), no kit prints or bench men (layout.simple), the men moved
  at most 20 times a second (layout.hz = LivePitch.PHONE_HZ), and only ONE pitch built (MAX_PITCHES_PHONE 1; computers
  2, nearest first). More matches than that nearby: the signs still show, the men only on the nearest. Fewer crowd
  figures is NOT done (the fans are the server-built ground's).
- WATCH ON PITCH (the playing player): a yellow button at the top centre of the screen (own ScreenGui
  LivePitchControls, DisplayOrder 5) while his match screen is up, not while his screen is stopped for his shot /
  save / choice. It hides the manager window (setWindowOpen(false)), builds his own match on his pitch and puts the
  camera at the 3D view's TV spot (height 22, 40 back from the centre, LivePitch.CAMERA) following the ball. BACK TO
  MATCH, his next shot/save/choice minute (stopAt from the server), minute 90 or the match ending bring the window
  back. The match screen keeps running underneath the whole time. His own match is never built otherwise.
- Code: src/LivePitchServer.lua (new, ServerScriptService), src/LivePitch.lua (new, ReplicatedStorage). StickerServer:
  two lines in respond() + one (function() ... end)() block above Players.PlayerAdded starting it with a ctx
  (groundOf, celebOf, liveOf, finalOf); kept in a GLOBAL LivePitchHook (the chunk is at the 200-local limit).
  StickerBook: one line after clockT.Text in the match loop + one (function() ... end)() block before IN-WORLD PACK
  OPENING (task.spawn, waits 10 s for the module) setting screens.livePitch. MatchDay: world mode (layout.world /
  simple / hz, the ball kept as a proxy whose CFrame writes go to world * spot, scene.ball()). No new top-level locals.
  Missing LivePitchServer = no remote, the client gives up after 15 s; missing LivePitch = nothing; both = as before.
- Studio objects needed: ModuleScript `LivePitchServer` in ServerScriptService and ModuleScript `LivePitch` in
  ReplicatedStorage (new), updated StickerServer (Script), StickerBook (LocalScript; load with UpdateSourceAsync),
  MatchDay (ModuleScript, ReplicatedStorage). The RemoteEvent StickerRemotes.LivePitch is made by the server. Save the
  place after adding the modules.
- Checked offline only: block/bracket balance of every changed file (Python counter), top-level locals unchanged in
  StickerServer and StickerBook (Python counter). New tests/livepitch.lua (in check.sh: helpers, the server with
  stand-ins: who gets it, event slimming, minute clamped / never backwards / rate limited / only his, walk away and
  back, new events only, stop minute, full time and catch-up, fallback clock, finished without a step, leaving, no
  ground, south row; source checks of the hooks) but the Luau CLI isn't installed on this PC, so NOTHING was compiled
  or run (tests/livepitch.lua included).
- Not checked: anything in Studio: that it compiles; the men on the real pitch (positions/turn on a south-row ground,
  the ball proxy, card men in the world, first-frame placement), the walk-out from the tunnel side, how in step it
  feels with his screen, shots/celebrations in the world, the LIVE sign and Big Screen overlay (face, size, ZOffset
  over the server's board), the 3D sounds and confetti, WATCH ON PITCH (button place over the match screen on
  computer and phone, the stand camera inside each stand level, coming back for a choice/shot/save), frame rate with
  2-3 matches at once (Test > Clients: 3) and on the iPhone simulator, two real clients. The Big Screen's own replay
  after full time (broadcast) is unchanged, so it replays the match on the board after the live one.

## Tidy screens (branch tidy-screens)
Job 4b, not checked in Studio yet. Layout and words only: no rules, prices, server code or remotes changed.
No button Name the tutorial or tests use was renamed or removed. Before pictures: docs/screens/before-tidy.
- Small words everywhere (the big one): words that shrink to fit (TextScaled + UITextSizeConstraint, e.g.
  every fitText) were capped in SCREEN pixels while the board is scaled up by `fit` (UIScale), so on a
  1920 screen they came out about 2/3 of the size meant (Club facts were ~10 px). One pcall'd block right
  after `fit` is made scales every UITextSizeConstraint under the board by fit.Scale (BaseMax / BaseMin
  attributes keep the sizes the screen asked for) and again when the scale changes. No new top-level locals.
- THE BACK RULE: every screen reached from another screen goes back with screens.backButton(parent, name,
  go): a navy "BACK" button in the top right of the content area, always the same size and place
  (computer 140 x 40 at CW-156, 8, text 18; phone 96 x 30 at CW-104, 3, text 15). Old Names kept, new ones
  where there were none: ACHIEVEMENTS AchBack, MISSIONS MissionBack, YOUR PLAYER YourPlayerBack (only once a
  position is picked), SHOP ShopBack, ODDS OddsBack (pack tabs now use the whole bottom row), CELEBRATIONS
  BackToStudio, TOUR Fixtures (out of the bottom bar), CUPS CupsBack (to PLAY; CHAMPIONS LEAGUE moved left of
  it), CHAMPIONS LEAGUE CLBack, ALBUM AlbumBack / AlbumPageBack (were MY STICKERS / ALL PAGES), TRADE HISTORY
  HistoryBack (the panel now fills the content area), LOOKS SHOP LooksBack (LooksShop.lua, same numbers).
  Not changed: the Kit Designer and Badge Studio (their own BACK TO KIT / CANCEL / KEEP DRAFT editor
  buttons), the CREATE YOUR CLUB wizard (BACK = previous step), the match screen.
- CLUB: HOW TO PLAY, ACHIEVEMENTS and MISSIONS are navy, so PLAY NEXT FIXTURE (66 tall, 22 text; phone
  50 / 17) is the one yellow thing; fact labels and values bigger; MORE line is "Squad · Stickers · Packs";
  tile words shorter and bigger.
- SQUAD: one short line; the right panel shows the first row (you) straight away, never an empty box.
- TACTICS (computer): style buttons on their own row under the title with the style's one-line note beside
  them (the top row is just the formation and a wider AUTO PICK). Every pitch card has a NamePlate with his
  surname in capitals (14 px, phone 12) along the bottom; the warning ribbon sits just above it.
- PLAY MATCH: one short line; side panel is just your tactics and the three "beats" lines; CUPS & CHAMPIONS
  LEAGUE is the yellow button, TOUR ALL THE GROUNDS navy under it.
- PACKS: shorter, bigger pack notes ("2★ and up. One 3★+ every pack."), bigger owned/odds words.
- SEASON: no "League table updated." line (other news still shows); headings bolder with a dark outline so
  FIXTURES reads over the room picture; small notes bigger.
- CLUB STUDIO: SEATS is a navy button with a colour swatch (was a whole red button); no small KITS note;
  APPLY DESIGN yellow; shorter message line.
- GROUND, MARKET, LOOKS SHOP, TRADE HISTORY: shorter lines, small words up to 14+ (phone 12+).
- Checked offline only: block/bracket balance of StickerBook and LooksShop (rough script), no new top-level
  locals, tests' text and Name look-ups grepped (runtime presses DESIGN CLUB BADGE, DESIGN TEAM KITS, APPLY
  DESIGN by text: unchanged; livepitch wants BACK TO MATCH: kept). No Luau compile on this PC.
- Not checked: anything in Studio (computer or phone): how big the scaled fit-to-box words now look, that
  nothing new overlaps (Gotham widths), the name plates on 46 x 70 phone cards, every BACK button.

## Out of position at left mid (branch fixes-4f, job 4f)
Not checked in Studio. Mark (19 Dec 07:12): his LM player-manager showed "out of position".
- Why: out of position is per exact role. Slot roles come from LINE_ROLES (FootballData Data.lineRoles /
  MatchEngine): a 2- or 3-man midfield is all CM (4-3-3, 5-3-2, 3-3-4, 4-2-4 have no LM), so an LM anywhere in
  it was "out of position" at -25%, the same as a striker at centre back. Also, in a formation that HAS a LM
  slot, AUTO PICK could leave him at CM: pickXI gives the LM slot to a better LM (Wee Gerry 78) and can put him
  in a CM gap, and putMeIn only ran when he wasn't in the team at all.
- Now: next-door role x0.90 (see Positions above). AUTO PICK (autoTeam) moves the player-manager into a slot of
  his own role when the formation has one (in for the weakest man there; his old slot goes to the best fit,
  usually the man he moved out). putMeIn / placeMe prefer own role, then next door, then his line.
- Tactics: amber (255,176,0) card border, ribbon "⚠ IS A LM -10%" (navy writing), amber role pill and team-sheet
  row; red stays for -25% and keeper swaps. Every spot's yellow role pill is a bit wider with a navy outline.
  Banner: "1 player a bit out of position: 10% worse" (amber strip if nobody is red), and if your
  player-manager's position isn't in the formation: "Your formation has no LEFT MIDFIELD: try 4-4-2 or 4-5-1 or
  3-5-2" (Data.formationsWith). Pick list groups: ✓ PLAYS LM, then ≈ PLAYS NEARBY: -10% (amber, rows PickNear,
  NearMark edge, group GroupNear), then OTHER POSITIONS (red), then injured. Spot attribute NearPosition.
- Trading (same branch): READY no longer pushes a second "table" message after tryHold (it wiped "A card isn't
  on the table any more."); tests/trading.lua:381 "told why".
- Checked: nothing run (no Luau CLI on this PC). tests/playermanager.lua has new checks (section 12).
## Match fixes (branch match-4g)
Not checked in Studio yet. JOBS.md job 4g, the match parts (Mark's play test, 19 Dec 07:25).
- Decisions pause the match. Why it didn't: the match clock (mclock) already stopped for a choice, your shot
  and your save, and the server waits (it only finishes a match after HALF_TIME_LIMIT 240 s with no call;
  MATCH_STEP / PlayOn don't run while a stop is pending). But the play itself never stopped: the flat dots
  (movePlayers, its own Heartbeat loop) kept passing and tackling, and the 3D men and ball (MatchDay's live
  play, its own RenderStepped loop) kept running under the card, so the match looked like it carried on.
  Now the stop block in screens.MATCH sets dots.frozen (movePlayers does nothing) and calls scene.hold(true)
  (MatchDay: live.held, the live play stands still; scripted moments still play), and puts both back with the
  clock after the result (or if the match was finished without you). MATCH_PACE.choice: NORMAL 6 -> 8 s,
  FAST 3 -> 4 s.
- Celebrations in their own window: scene.celebrate now plays the close-up in a small picture-in-picture
  (Frame CelebrationPiP with a ViewportFrame CloseUp, top right of the 3D view, about a third of its width,
  the move's name along the bottom). It has its own camera (the same clear-side celebration camera as before)
  and copies of the scorer's card self (moved with him every frame), the finale's sparks and the stadium parts
  near him, on a turf part. The main camera stays on the match: it glides to the TV angle on him (team-mates
  still jog over in the main view). Appears and goes with no sliding, tweens or flashing. Any error making the
  window = the old close-up on the main camera. The live pitch (world mode) has no window, unchanged.
- Goal replays binned: no slow replay after a goal in 3D (MATCH_PACE replay gone) and no REPLAY GOAL button at
  full time (viewB hidden). MatchDay scene.shot keeps its replay argument (tests/runtime.lua uses it); nothing
  in the game passes it any more.
- Referee off the ball (MatchDay, so the 3D view and the live pitch): the live play's chaser (the man on the
  ball) skips line "REF" (before, with no attack that minute any man could be the chaser, the ref included);
  the ref follows play about 9 studs across from the ball; in a shot he goes to the far side (d*14, flank*16),
  away from the pass and the strike. Kick-off/restarts have no carrier in MatchDay; the flat view has no ref.
- Checked offline only: block/bracket balance (Python counter) of MatchDay, StickerBook and the test; no new
  top-level locals (StickerBook: only a field on dots). tests/matchsounds.lua PART 5 (source checks for all
  four) written but NOT run: no Luau CLI on this PC.
- Not checked: anything in Studio: that it compiles, the frozen play under a choice card (flat and 3D), the
  window's size/place on computer and phone, how the copied stadium looks in it, frame rate while it plays,
  the ref in live play and shots.

## Art wired 19 Dec (branch art-wire)
Not checked in Studio. Jobs 5, 6 and the pack / preview parts of 4g. Ids: docs/art/roblox-asset-ids.md "Wired 19 Dec 2026".
- Packs: Matchday now uses GPT's round 10 teal pack (FCG logo) on PACKS, the OPENING stage and the in-world show
  (PACK_IMAGE, PACK_ART.wrapper / strip). Silver and Gold have their own art (SILVER_PACK_IMAGE, GOLD_PACK_IMAGE,
  PACK_ART.silver*/gold*), so the tint is off everywhere (PackShow gets the art from StickerBook's packArt; its
  LOOK.tint fields are no longer used). All four packs carry the FCG logo in the art itself: no overlay needed.
  Matchday is teal/yellow, Silver silver/blue, Gold gold/brown, Legendary purple/gold.
- Achievements: Achievements.IMAGES[id] = the 49 medals. AchUI.badge shows the picture (ImageLabel AchBadge, attribute
  Medal = id): full colour when earned, ImageColor3 grey + 0.35 transparent while locked; no id = the drawn badge.
  Used by the screen tiles and the pop-up card.
- Header bars: ACHIEVEMENTS, MISSIONS, MARKET (and TRADES), SHOP, ODDS, YOURPLAYER, LOOKS have GPT's own bars
  (HEADER_ART; LooksShop already calls StickerBook's title(), so no LooksShop change).
- GROUND: each upgrade row shows a picture of its NEXT level (tag NEXT; BUILT with the top level once full) on the
  left (computer 128x96, phone 96x72; Frame UpgradePreview); name, pips and words moved right. No button renamed.
- Robux SHOP: icons on the Gold Kit Colours, Pitch Patterns and Goal Fireworks rows (computer only, ShopIcon).
- Flat-view goal card: GPT's goal frame (yours / theirs) with the scorer's card in its window, the GOAL! burst over the
  lower card, scorer + minute and the score in the frame's bottom bar. Panel is now 0.75 x its height (was 0.6).
- Chant pictures: StadiumBuilder.CHANT_SCREENS (Woolves, Glentoe-Ran, Manchester Kitty) only, TODO: no per-club chant
  moment exists for the big screen yet.
- Not wired: round 7 celebration-bundle, the stands/floodlights/big-screen/tea-hut icons, mascot icons and cards,
  chant-cloth / chant-led strips, wave-pose.
- Checked offline only: no Luau on this PC, nothing compiled or run. Block balance and no new top-level locals checked
  by script; tests/matchsounds.lua's goal-card distance checks measured (all inside their limits).
- Not checked: anything in Studio: how the new packs, medals, header bars, previews, shop icons and goal frame look
  (computer or phone), that every id loads.
## Looks previews, crest G, UK sounds (branch looks-crests)
Not checked in Studio, and NOT RUN: no Luau CLI on this PC (changes checked by eye; tests updated but not run).
Ids from docs/art/import-19dec-ids.csv (Mark's 19 Dec import).
- Crest sheet G (jobs 4g, 7): CREST_IMAGES.G = rbxassetid://134593633168454 in StickerBook and StickerServer (the
  only two sheet lists; MatchDay/LivePitch/LeagueTV take crests from them). ClubCrests cells and assets/ui/crest-map.csv
  already matched ChatGPT's CRESTS_G.md (16 clubs, 4 x 4, 256 px), so the 16 lower-league clubs now get their own
  crest instead of the plain shirt-coloured badge. No crest art is missing (no new GPT-ART-JOBS round).
- Custom crest sheets (job 1): BadgeDesigner.ATLAS_DEFAULTS holds CrestBases, CrestFieldsA-D, CrestRimsA-B,
  CrestEmblemsA/B. Used when the ModuleScript attribute of that name is empty (an attribute still wins), so the
  place file needs no hand-set attributes. CrestEmblemsRevision defaults to 2 (all 32 emblems) when the emblem
  attribute is empty, else 1 as before.
- LOOKS SHOP previews (jobs 3, 4g): LooksShop.PREVIEWS = ChatGPT's 480 x 320 product diagram for every Data.LOOKS
  key (61: items, coming-soon placeholders and bundles; round10/robux-dlc-previews_<key>). LooksShop.previewOf(item)
  (item.preview in Data.LOOKS wins if ever set). Each tile shows it big at 3:2 across the top (computer up to 136 px
  tall, phone 76; tiles grew by the same, the words and TRY / BUY / USE buttons are unchanged); the FEATURED THIS
  WEEK strip is taller (84 / 44) with the preview on the left, name and about beside it, SEE IT. Without a preview a
  tile falls back to the round 9 icon (LooksShop.ICONS, matched from the item's art= file), then the old drawings.
- Card frames: LooksShop.FRAME_ART = round 9 frames_* (512 x 768 overlays), drawn over the sticker by frameCard
  (stretched edge to edge, ZIndex 9) on top of the coded gradient edge. item.image still wins if set.
- Not used: round 9 boots_* textures (boot block faces: LooksServer dresses boots with plain colours, unchanged),
  kits_* / swatches_* / effects_* / stadium_* (no matching code yet). The LOOKS header (round10 headers_looks) goes
  in StickerBook HEADER_ART, which the screen-headers job (other session) owns; LooksShop uses StickerBook's title().
- UK sounds (job 4): MatchSounds.SOUNDS crowd_chant = fcg_chant_saints (St Mary's, When the Saints), crowd_cheer =
  fcg_uk_goal, crowd_ooh = fcg_uk_ooh, NEW crowd_miss = fcg_uk_miss, NEW crowd_final_roar = fcg_uk_final_roar; the
  old Pixabay ids are in comments. Cues: a save or off the post = ooh; a plain miss = crowd_miss; FAST still
  neither. Full time: "win" with big = the final roar for a League Arch final (result.watch, whoever wins) or a win
  by MatchSounds.BIG_WIN (3)+; other wins the cheer at 0.8 as before. Volumes miss 0.7, final roar 0.9 (by guess).
- AUDIO CREDITS: MatchSounds.CREDITS (sound, title, recordist, licence, link for the five CC BY clips, from
  docs/AUDIO-SOURCES.md and assets/audio/review/uk-crowd/CREDITS.md) + CREDITS_NOTE. SHOP has a CREDITS button
  (CreditsButton, third column under the three passes; the note line is now two columns wide so they don't meet)
  -> screens.CREDITS (own (function() ... end)() block, no new top-level locals): a scrolling text panel
  (CreditsScroll / CreditsText), BACK top right (CreditsBack, screens.backButton).
- Tests: tests/matchsounds.lua part 1 updated (miss = crowd_miss, post miss = ooh, big win = final roar, 18 sounds,
  ids may be filled, the UK ids, 5 credits); tests/looksshop.lua checks every item/bundle has its own preview, every
  frame an overlay, tiles/featured draw it, TRY/BUY still there. Neither run (no Luau CLI).
- Not checked: anything in Studio: sheet G on Play Match / scoreboard / album, the custom crest designer with the
  default sheets (and whether emblems 26-32 are really on the uploaded sheets), how the previews look (they are
  diagrams, not Studio captures), tile sizes on a phone, the frame overlays on real stickers, nobody has listened to
  the five UK clips in the game (levels next to the Pixabay ones), the CREDITS screen.
## League art wired (branch league-art)
Not checked in Studio yet, and nothing compiled or run (no Luau CLI on this PC). ChatGPT's art/league-art-bundle
(PNGs in assets/league-art, its README says how each is used; ids in docs/art/roblox-asset-ids.md "League art").
Looks only: every number, caption, button and button Name stays live. No new top-level locals in StickerBook.
- MISSIONS: Missions.IMAGES[id] (+ bonus) and Missions.imageFor(id, name) in src/Missions.lua. MISSIONS screen: a picture
  down the left of each row (84 px computer / 52 phone; the tier tag, words and bar move right) and on the bonus row.
  Mission pop-up: the picture in place of the green tick badge, with a small green ✓ on its corner (bonus: the bonus
  picture, no tick). The pop-up finds it by the mission's name (the server event has no id). No module = old look.
- Daily streak card: today's day-1..day-7 picture (info.slot) at the bottom left, the TODAY line beside it (shrinks to fit).
- Match: card pop-up uses the yellow / red pictures (square, no tilt). TACTICS: the SUSPENDED / BANNED ribbon has the
  suspended picture as a 14-16 px icon (was a wee red card; may be too small to read). MAN OF THE MATCH panel: motm-frame
  behind the real card (card fitted in the frame's central 500 x 730 of 640 x 960), motm-award top right (was the ★).
- SEASON (computer and phone): once the league is over (nextDivision set) screens.seasonEndArt draws champions (1st, any
  division), promotion (nextDivision < division) or relegation (nextDivision > division) at the TROPHY MUSEUM; the shelf
  gets narrower. Nothing for mid-table.
- Trades: TRADE & SELL: a picture beside "Offering ...": success only when the server's answer starts "Trade complete.",
  review when someone has asked to swap with your offer, offer while you have one on the board. Face-to-face: offer picture
  on the request card, review picture by the message line while both sides are HELD, the handshake (success) over TRADE
  DONE! only (FaceTradeEvent closed with done = the server has swapped).
- HOW TO PLAY: speech card n shows tutorial picture n (01-08) where the FCG logo was (110 px computer / 62 phone).
- Chants: screens.CHANT_ART (Liverpuddle, Manchester Untied) ids only, TODO: no big-screen chant picture hook yet.
- Listing icon / collect / volley: for the Roblox game page, not in the game (ids in roblox-asset-ids.md).
- Not checked: anything in Studio (that StickerBook still compiles, how every picture looks and fits, phones), whether the
  suspended icon reads at that size, the MOTM frame lining up with the card, the season pictures at a real season end.

## Live game (19 Dec 2026, 21:05)
- Published as place version 107: new pack art (all 4 with logo, Silver/Gold no tint), achievement medals, crest sheet G,
  Looks Shop previews, ground previews, header bars, league art, UK crowd clips + AUDIO CREDITS, 4f positions, 4g match
  fixes, trading "told why". Checked in Studio: see JOBS.md DONE 19 Dec 21:20 and docs/qa/art/. Not checked: phones, a
  match with the new art and sounds, a two-player trade.

## Matchday and supporters art (branch supporters-art)
Not checked in Studio, and nothing compiled or run (no Luau CLI on this PC; checked by eye only). ChatGPT's
art/matchday-and-supporters copied into assets/matchday-supporters; ids in docs/art/roblox-asset-ids.md "Matchday and
supporters". Looks only: every number, name, price and button (and button Name/size) stays live. No new top-level locals.
- Tables: Supporters.SHEETS (6 stand sheets), Supporters.PIECES (flag/crowd/scarf/banner offsets from the README),
  Supporters.CLUB_ART[club] = { sheet, cellX, cellY } for all 95 clubs (from stands/map.csv), Supporters.artFor(club, piece)
  -> image, ImageRectOffset, ImageRectSize, and Supporters.paint(part, face, club, piece) (SurfaceGui ImageLabel).
  Data.CHANT_ART (FootballData) = all 21 chant pictures (the 5 older + 16 new); StadiumBuilder.CHANT_SCREENS and
  StickerBook screens.CHANT_ART now point at it. Data.MATCHDAY_ART[folder][name] = controls, roles, health, subs,
  penalty, derby, market pictures.
- StickerBook helpers (fields on screens): mdsArt(folder, name), mdsPic(parent, folder, name, x, y, w, h, Name),
  btnIcon(button, folder, name): a small picture left of the words, only if there's room (phone buttons are often too
  narrow, so they stay words only); a skinned button's Label moves right by half the picture.
- Wired: match NORMAL / FAST / SKIP / 3D VIEW / SUBS (tactics picture) icons; ATTACK / NEUTRAL / DEFEND icons on TACTICS
  and the half-time / SUBS panel style buttons; YOUR SHOT: target picture under each of the six spot buttons (row 2 =
  high), shoot icon on SHOOT!; YOUR SAVE: target picture behind each dive button's words and the dive icon in its
  corner; PENALTY!: spot picture at the start of the title bar, then goal / saved / miss picture after the kick
  (save = saved, miss and post = miss; a penalty goal now holds 0.9 s for it); SUBS panel: board picture before
  the HALF TIME / CHANGES header; MARKET: sign on BUY, refresh on REFRESH NOW (price stays in the words), sell on SELL 1,
  spares on SELL ALL SPARES (market and the album's button).
- NOT wired yet (skipped to get it out quickly): stands on the away bay / TOUR GROUNDS (the 3D match view and TOUR are
  ViewportFrames, where SurfaceGuis don't draw; would need a Texture crop or world parts), chant picture on the big
  screen, roles (pill icon, wrong-position triangle), health (batteries, injury picture), subs on/off arrows,
  derby banner / versus / clubs picture, team talk style icons. The tables are ready for them.
- Not checked: anything in Studio (that StickerBook still compiles, how the icons sit, every id loads), phones.
## Feedback button (branch feedback)
Not checked in Studio yet. Mark (19 Dec): "add a feedback button for play testers suggestions and request".
- New ModuleScript src/FeedbackServer.lua -> ServerScriptService, named exactly `FeedbackServer`. StickerServer starts it
  in its own (function() ... end)() block after LOOKS SHOP (no new top-level locals). Missing = no feedback (the screen
  says "Feedback isn't switched on yet."). Save the place after adding it.
- Button FeedbackButton ("💬 FEEDBACK", teal, for everyone): computer = bottom of the side menu beside the FCG logo
  (where the "FCG League" words were; they're gone); phone = an extra 11th slot at the bottom of the side menu
  (relayout divides the phone menu by #menuOrder + 1 when screens.placeFeedback exists). Hidden where the side menu is
  (match, create your club, phone pack opening / kit editor).
- FEEDBACK screen (own phone layout, BACK top right = FeedbackBack, back to the screen you came from; side menu lights
  nothing): "Tell us what you think!", FeedbackIdea / FeedbackWant / FeedbackBug (💡 IDEA, 🙏 I WANT..., 🐞 SOMETHING'S
  BROKEN), FeedbackBox (multi-line, 300 max, FeedbackCount "n / 300"), "Don't put your real name, address or passwords in
  here.", FeedbackSend, FeedbackStatus ("Thanks! Sent to the boss."). The draft survives redraws.
- Server: RemoteFunction StickerRemotes.Feedback, { action = "send", kind, text, screen } / "inbox" { showDone } / "done"
  { id, done }. kind idea/want/bug; text trimmed (control characters out), 3-300 letters (utf8); one send a minute and
  20 a UTC day per player (in memory, and again inside UpdateAsync from the store, so hopping servers doesn't get round
  it). A failed save says "try again later" (Studio: "Feedback can't be saved in Studio.") and doesn't use up the minute.
  Nothing paid for sending (can't be farmed). Club, player-manager level, game.PlaceVersion and os.time are added by the
  server; the client only sends which screen it was on.
- Store: DataStore `Feedback_v1`, key `inbox` = { entries = [newest first, max 300] }, each { id (GUID), userId, name
  (DisplayName), club, kind, text (RAW, as typed), screen, level, version, t (unix), done }. Plain JSON only.
- Builder reading it: Open Cloud GET
  `/cloud/v2/universes/10789213495/data-stores/Feedback_v1/entries/inbox` (value = the JSON above). To mark one done
  from outside, edit `done` in the same JSON (or use the INBOX in game).
- INBOX (FeedbackInbox, only for Mark 8083398768 and game.CreatorId of a user-owned game; the server checks too):
  newest 60 not done (FeedbackShowDone = SHOW DONE / HIDE DONE), each row: kind tag, name · club · LV · date · screen ·
  version, the text, DONE / UNDO (FeedbackDone). Every text is filtered on the server for the reader
  (TextService:FilterStringAsync(text, writer) + GetNonChatStringForUserAsync(reader), cached per entry); a failed filter
  shows "(couldn't show this one)".
- Checked offline only: rough block/bracket balance of FeedbackServer, StickerBook, StickerServer and the test (no Luau
  CLI on this PC, so tests/feedback.lua, added to check.sh, has NOT been run). Not checked: anything in Studio (how it
  looks on computer and phone, the 11-slot phone menu, emoji in Gotham), the real filter on offline writers, real DataStores.

## Testers get packs free (19 Dec 2026, Mark 21:20)
- TESTERS (top of StickerServer) pay 0 coins for every pack level (BuyPack: Matchday, Silver, Gold, Legendary);
  stateFor sends their pack prices as 0 and PACKS shows FREE (TESTER) / FREE. randomOk still applies. Market cards,
  ground upgrades and REFRESH NOW still cost testers coins. Older notes saying "testers pay like anyone" are about
  those, not packs. tests/packtiers.lua checks all four levels free for a tester.

## Matchday streets (branch streets, 20 Dec 2026)
Written offline by the phone Claude (Mark: "You do it"); NOT checked in Studio yet. GPT's PR #49
(assets/world/matchday-streets). Looks only: never touches a match, coins or a save.
- Two new ModuleScripts in ReplicatedStorage, named exactly MatchdayStreets (code) and StreetArt (data, GENERATED by
  `python3 tools/make_street_art.py`: never edit it by hand; StreetArt is ~145 KB, so load it with UpdateSourceAsync).
  Missing either = no streets, everything else runs. Save the place after adding them.
- StadiumBuilder.build builds them on a player's own ground when info.streets (buildGround passes it; never the 3D
  match view or the tour), before the south-row turn so they turn with the ground: GPT's food carts + vendors, club
  shop stall, selfie stand, flags and banners (your badge on them, street side only), HOME/AWAY turnstiles, a home
  queue of 2-6 fans by attendance (Streets.queueSize), and four characters looping: Jules the superfan, Rocket the
  fox (waves), the freestyler (kicks), a selfie fan. Kit colours by part suffix (_Home/_Trim, _Away/_AwayTrim).
- Moved from GPT's placement: the turnstiles were inside the front wall (GateWing X 8-22 at Z 62), so they're in
  front of it at X +-11.5, Z 63.4, and the queue rows at Z 65.6 / 67.75 / 69.9. Left out where an upgrade stands
  (Streets.skip): Tea Hut -> right-hand stall, selfie stand, right banner; Club Shop -> the left food row; stands 3+
  (Honours room) -> chip cart, its vendor, left banner. tests/streets.lua checks all 45 stands/shop/attendance
  layouts against the wall, piers, lane, trees and upgrades.
- Match day (StickerServer broadcast -> Streets.matchDay): the visitors' queue and coach in their colours (the team
  coach too for a derby); fans walk street -> turnstiles for ARRIVE (20 s), the forecourt is empty while the big
  screen plays the match, then at its full time they walk out (after a win the home fans cheer for 4 s first).
  Folder attributes Mode (idle/arrive/match/leave), Since (server time), Result, Day (a newer match cancels an older
  one's timers). Cup / Champions League trophy (pushState, when the trophy count goes up) -> Streets.parade: the
  open-top bus drives along the street with the cup (x1.7) and cheering fans on the deck, confetti in your colours.
- The client (StickerBook starts Streets.startClient) moves everything on each player's own screen: only grounds
  within RANGE 160 (phones 110) animate; far ones are left as built. 30 steps a second, one BulkMoveTo.
- GPT's motion.json is broken in this first export: all 16 poses of every loop are the same (and its rotations are
  basis COLUMNS for CFrame.fromMatrix: the converter transposes them). The converter marks those loops still = true
  and Streets.motion adds the movement in code (legs/arms swing for walking, bounce + waving arms for cheering, kick
  for the freestyler, gentle sway for the rest). When GPT sends a fixed motion.json, re-run the converter: loops that
  move are used as they are. GPT art job: Round 12 in docs/art/GPT-ART-JOBS.md.
- Checked offline only: luau-compile of every changed file; tests/streets.lua (35k checks: 25 models / 20 loops, all
  45 forecourt layouts, colours, badge keys, nothing collides or blocks, a match day on a normal and a turned ground
  with walkers heading the right way, coaches in and out, the quiet match, the cheering walk-out, back to idle, a
  newer match overriding an older one, the parade with the deck riding the bus, smooth steps, far grounds left
  alone). All other suites give the same results as main (feedback, competitions, packshow, matchsounds, fairpay,
  looksshop, runtime already fail on main).
- Not checked: anything in Studio (how it looks, real badge drawing, frame rate with 6 grounds, phones, the GPT
  colours on the carts, whether the code-made movement looks right).

- FREESTYLER TRICKS (Mark, 20 Dec: "the little man outside doing keep ups just stands still", "Make a few tricks"):
  the first code kicked his RIGHT (standing) leg while GPT's pose has the LEFT foot up under a fixed ball, so he
  looked frozen. Now "juggle" is code-only (Streets.CODE_TRACKS; GPT's frames ignored): Streets.ROUTINE plays
  4 foot keep-ups, 3 off the knee, 3 headers (arms out), then a big flick (ball ~4.5 studs up, he looks up with
  arms raised) caught back on the foot; about 11 s, on the server clock (Streets.trickAt), so everyone near sees the
  same trick. Numbers per trick in Streets.TRICKS (time, height, contact point, leg/head/arm angles); motion()'s
  limb function can now also return an offset and its own pivot. tests/streets.lua samples a whole routine at 30 fps:
  ball on foot / thigh / head at every touch, flick > 4 studs, no part jumps > 0.75 a frame, boot never in the
  ground, standing foot still. Side-view drawing of all 52 frames: docs/qa/streets/3-freestyler-tricks-offline.png.
  Not seen in Studio yet.
- GPT ROUND 12 (PR #56, 20 Dec): motion.json now has 16 real poses in every loop; src/StreetArt.lua rebuilt with
  tools/make_street_art.py (fit 0.0001 studs, no loop marked still). So the code-made walking/cheering in
  Streets.motion is now only a fallback for a still loop; the Freestyler's "juggle" stays code-only (tricks).
  Measured at 60 fps: walks move up to 1.3 studs, cheers 0.84, selfie 0.31; worst step 0.08 a frame, no jump where a
  loop wraps. Drawn: docs/qa/streets/4-gpt-round12-loops-offline.png (walk, cheer, superfan). Not seen in Studio yet.
## Old tests fixed (branch fix-tests, 20 Dec 2026)
- Mark: "Fix. Them". All 23 suites in tests/check.sh pass again (feedback, competitions, packshow, matchsounds,
  fairpay, looksshop and runtime had been failing on main).
- One REAL game bug found (by runtime): in the 3D match view the card-style men (MatchDay cardMan) were built without
  a keeperKit, so CardPlayer dressed every keeper on both sides in its default green. Fixed in MatchDay (keeperKit=kit).
  Not checked in Studio yet (JOBS.md).
- The rest were tests behind the game: sound ids now uploaded (tests blank them where they check "" stays silent),
  the goal chant and away chant, gate money 0 (looks-shop), bundles from 199 R$, every looks product now has a real
  id, LEGENDs now club stars with crests, packs revealed lowest level first, the badge editor opening on another tab,
  the desktop pattern list, team kit on a squad sticker, card men naming the shirt part "Jersey", a red-card ban
  changing the bench, the match clock on Heartbeat. Mock gaps filled: feedback's `noStore and nil or {...}` always
  gave a store; competitions' script.Parent had no FindFirstChild; runtime's stand-ins got RenderStepped/Heartbeat
  Connect, GetAttributeChangedSignal, FindFirstChild, PivotTo, ZIndex/Rotation defaults, Destroying, and a small
  coroutine scheduler for task.spawn (the card-style pop-ups' spinning loops ran for ever when spawn ran on the spot).
- runtime now plays a whole match on the real match screen to FULL TIME (about 182 s at NORMAL, nobody pressing).

## Mark's 20 Dec batch (phone Claude, main; not checked in Studio yet)
- Tutorial reordered (fast to the fun): 7 cards, pack -> match -> coins/levels -> tactics -> MY CLUB -> cups -> help.
  The welcome card is merged into the pack card. Each step carries its own picture (step.art from ART, the old 01-08).
  CREATE YOUR CLUB still comes first (Mark's 18 Dec rule). Design saves: server gap 1.5 s while not clubCreated (5 s after).
- Goal celebration pop-up: no panel, no sticker card. GOAL! burst on top (pulses, no spin), the celebrating man in his own
  transparent ViewportFrame "Celebrating" as big as fits between the top of the match screen and the buttons (controlsY),
  "NAME ★ MOVE ★" strip (GoalWords) under him. MoveName/Back/Card children are gone.
- 3D kick-off: MatchDay kickSpot / a.kick; forwards wait just inside their own half (x = -1.6 * dir), enter() walks to
  a.kick; open play keeps field()/a.base.
- TESTERS: Mark's own id 8083398768 added; isTester also true for the game's creator (user-owned game).
- Exploit fixes (20 Dec, phone Claude): MATCH_COOLDOWN 45 s; formations must be in Data.FORMATIONS (SetTeam, validTeam);
  saveProfile non-"always" saves at most every 10 s per player (p.savedAt; returns true, stays dirty); updateGround
  rebuild at most every 8 s (profile.rebuiltAt / rebuildPending); fans (fillSeats) from SetTeam at most every 3 s
  (profile.seatsAt / seatsPending); LooksServer TRY: one at a time + same key once per TRY_AGAIN (600 s);
  Competitions CUP_GAP 600 s after a cup's final (Comp.lastCupEnded); FeedbackServer PER_USER_KEEP 10.
  Known and left: Your shot / Your save timing is the client's (inherent; a bot gets ~60% goals, never certain).


## SCOUT (20 Dec 2026)
SCOUTED = MARKED (27 Dec): a paid report for this fixture puts your best defender on their danger man all match (MatchEngine.mark / dangerMan, MARKED_PLAYS .8, called in kickOff; league and cup only).
The name goes to the client as manager.scout.man, only once paid. tests/realfootball.lua measures the edge.
MY CLUB > SCOUT (screens.SCOUT). NEXT OPPONENT report costs SCOUT_PRICE 25 coins once per fixture (profile.scouted,
saved). YOUNG PROSPECTS: SEND THE SCOUT (PROSPECT_PRICE 75, max 12) finds a generated lad, key "PROSPECT|<seed>|<stage>";
Data.prospect(seed) makes name/position/rating/potential, Data.BY_KEY builds his entry on demand (metatable). He grows
4 stages by XP (Data.PROSPECT_GROW) in giveXP; sellable (Data.prospectValue, stage 1 always < 75) and swappable.
Card levels: +1 overall/ATT/DEF/PAS per level after LV1 (Data.LEVEL_BOOST), so LV5 = +4.

## Friendlies: gate only, no XP (21 Dec 2026)
- Mark: "No xp for friendly games for players or team gate only", "scaled by the popularity of the 2 clubs".
  A friendly (PLAY MATCH, no season mode) gives no XP (giveXP skipped: stickers, player-manager, MOTM, so no Hall of
  Fame either) and pays only FAIR_PAY.friendlyGate(your kick-off rating, their rating): 5-30 coins, win or lose
  (55 -> 0, 86 -> 1 each, averaged). Never from ground upgrades (Robux). Fair pay's WIN cut/bonus no longer applies
  (it was friendlies only); FAIR_PAY.state sends `gate` per club for the PLAY MATCH "GATE +N" column.
- Checked offline only (fairpay, fixtures, looksshop, playermanager, halloffame tests). Not checked in Studio.

## Match screen declutter (21 Dec 2026, phone Claude)
Not checked in Studio yet (builder job at the top of JOBS.md OPEN). Mark: phone match screen "too cluttered", "the
big banner at the top is too much", score/clock/team names as on-screen elements, commentary neater with the team's
badge or colour. Then "move that onto the PC as well", so both layouts:
- During MATCH the header bar is hidden (setWide(wide, full)); the pitch starts at the top.
- The scoreboard row is gone: a TV score box "Scoreboard" sits on the pitch top left (badges, 3-letter names from
  bug.short, yellow ScorePlate, ClockBox). On phones it starts right of Roblox's top-left buttons (TopbarInset).
- Commentary: phone = subtitle bar on the bottom of the pitch; computer = its own strip as before. Both show the
  team's badge (HomeBadge/AwayBadge) and a coloured edge in that team's colour for a team's line.
- WATCH ON PITCH moved from LivePitch's own button into the controls (opts.watchInMenu, handle.canWatch); phone
  "ON PITCH" in the drawer. The phone drawer starts below the top bar.
- Checked offline only: full tests/check.sh passes; runtime.lua checks header hidden, score box on the pitch.

## Trophy party (21 Dec 2026, phone Claude)
Not checked in Studio yet (JOBS.md OPEN). Win your division, go up (2nd outside Division 1) or win the FCG Cup: after the
full-time card, a full-screen TrophyParty ScreenGui: your eleven as 3D card players (CardPlayer.party: captain lifts the
cup, ten dance), title, line, confetti and flowers, crowd cheering, CONTINUE. Season.finish returns the party table;
StickerServer sends it as out.trophyParty. GPT art Round 18; ids in screens.TROPHY_PARTY_ART (0 = code stand-ins).
Looks only, nothing paid.

## Classic Pack (21 Dec 2026, phone Claude; James's idea)
Not checked in Studio yet (JOBS.md OPEN). A fifth pack level above the Legendary: CLASSIC PACK, 8000 coins, coins only,
at least one of the 40 CLASSIC cards (Data.classics, made-up pun legends, all 4-5 stars, retro CLASSICS kit) every
pack. Mark's names: George Worst, Peter Schumacher, Thierry Hond, Zinedine Zi-DONK (the headbutt), Jurgen Klinsdive
(the dive); the rest are Claude's. Keys "CLASSIC|CLASSICS|<name>": never rename. Odds in Data.PACK_TIERS (promiseKind
"CLASSIC"); saved as profile.classicPacks. GPT art Round 19.
Also a prize: the weekly Champions League winner, and a Server Cup winner's first cup win of the week
(profile.cl.classicCup), get a Classic Pack (Comp.CL_WIN_CLASSIC / CUP_WIN_CLASSIC).

## Half-time coach (21 Dec 2026)
Not checked in Studio yet. Mark: "work at it. So maybe half time... A text only it doesn't work though, so make sure
there's a graphic involved with it so they learn through seeing." Looks only.
- MatchEngine.coach(m, which, theyChange) (above the return table): zones DEF / MID / ATT, each good / even / bad
  (COACH_EVEN 8%, COACH_PAR 0.84 = the median attack/defence ratio over every club pair; re-measure if LINE_JOBS
  change), their next style (managerChanges' rule for computer clubs), best = COUNTER[their style], 1-2 tips
  (hurt, style, weakest zone, tired, out of position). StickerServer payload: result.coach at half time only.
- StickerBook: screens.coachBoard (just above screens.MATCH; board named CoachBoard, zones ZoneDEF/MID/ATT with a
  Verdict attribute, circles CoachATTACK/NEUTRAL/DEFEND with a Tags attribute, tips Tip1/Tip2). teamTalk opens on it at
  half time (view "coach"); HTSubs = MAKE SUBS →, HTCoach = ← COACH. MATCH_PACE coachRead adds 6 s (FAST 2 s).
- Checked offline: tests/coach.lua (3000 matches: the zones and the style tip are honest, numbers in JOBS.md);
  runtime mock on the computer board and a phone board (all inside, no overlaps, buttons work).
- Fixed on the way: the match declutter had deleted `local bw`, so phone matches crashed before kick off. The runtime
  mock now plays a whole phone match.

## Play-test fixes (21 Dec 2026, ~05:30, phone Claude)
Mark watched the PC's Studio play test and gave 12 notes, then "start working on the code for all that stuff".
Not checked in Studio yet (job at the top of JOBS.md OPEN). Checked offline: luau-compile, tests/check.sh rc=0.
- Packs 150 / 400 / 1,000 / 2,500 / 6,000 (Data.PACK_TIERS; Mark: "balance it out a bit more", Classic "Six").
- Full time: the FULL TIME card stays until tapped / CONTINUE, sized left of the MAN OF THE MATCH panel (right edge,
  shown 1 s after the whistle); the commentary caption bar hides while the card is up; trophy party once (6 s or card gone).
- Goal in 3D: GoalBanner only (burst + name) while scene.celebrate plays; flat view keeps CelebrationPopup.
- FOUL! FREE KICK pop-up (cardPopup kind "freekick"). Red card picture = league-art red card 106061610708270.
- Keeper catches on saves (MatchDay: engine saves, your shot, your save), gets up holding the ball.
- Your shot: pulsing bullseye targets, PICK YOUR SPOT!, gold crosshair, gradient power bar.
- SEASON FINISHED: the next-fixture frame in your colours, your badge + FCG logo, START SEASON n+1.
- Trophy party: full-screen viewport; CardPlayer.party opts.stadium (striped lined pitch, stand of fans with dot faces,
  a third bouncing, roof, floodlights, ad board) and opts.fov (60); five-petal flowers, one bit in four.
- Crowd faces: near fans' eye cubes 0.17 and black; far fans a face Decal (rbxasset://textures/face.png).
- screens.COACH_ART (GPT Round 20 slots, "" = drawn stand-in), screens.coachPic, screens.managerStand (your own
  player-manager instead of the cartoon coach in the team talk).
- Club home: your badge big on a club-colour spotlight under the facts, a club-colour stripe on the panel.
- GPT Round 21 job written (season-over frames, mid-table picture, club home backdrop, your-shot targets, free kick plate).
- Not done: the flicker (computer only; PC to find what flickers), coin toss phone art (waits for Mark's import).

## Quicker start (21 Dec 2026)
Mark: "Make the start quicker for new players", then "Add no new features for now". Steps cut only, nothing added.
- CREATE YOUR CLUB: 2 steps, CLUB NAME then KIT ("Step n of 2"); LET'S PLAY! on the kit step goes straight in.
  BADGE, STADIUM and the welcome card are skipped (the code is still there): badge and ground stay as they start
  and MY CLUB changes them. SKIP ALL on the name step goes straight in. Old saves half way (clubStep 2-5) land on KIT.
- HOW TO PLAY: 4 cards (open a pack, play a match, coins and levels, have fun); YOUR TEAM, MY CLUB and CUPS are gone.
- Then Mark: "Streamline it" (think like an impatient kid): no YOUR PLAYER screen for a new club (carryOn sends
  meRole "ST": he starts up front, in the team; the Club screen's YOUR PLAYER button changes it, first change free as
  changedAt starts at 0); no streak card on a brand-new player's very first day (count 1 and clubCreated false; the
  coins are still given; the card shows from day 2); tutorial words cut to a few each ("Open your free pack!",
  "Tap the top club to play!", "Matches earn coins. Coins buy packs!"). Checked in the mock: auto ST, in the team,
  change later allowed, SKIP ALL too (8 checks). The streak skip and tutorial words weren't run in a mock.
- Checked offline only: a scratch copy of tests/runtime.lua drove the wizard (20 checks: 2 dots, NEXT/BACK/SKIP,
  LET'S PLAY saves clubCreated, SKIP ALL, old steps 2-5 land on KIT and finish). Tutorial not run in a mock.

## Live game (21 Dec 2026, evening)
- Mark: "It's been published". Live includes main up to 5f54f53/5aa454e: new card types (GPT's 17 designs), quicker
  start (2-step club wizard, start at ST, 4 short tutorial cards), far-ground fan detail and other speed-ups, trophy
  party with the Campeones chant. Version number not given. Round 21 art still on hold; no new features for now.

## Your team matters more: who gets in, why you won, careers (22 Dec 2026, Mark: "Yee")
Not checked in Studio yet. No new modules.
- WHO GETS INTO YOUR TEAM: after a pack a green bar (IntoTeam) says who gets in, for whom and the team rating before and
  after; PUT HIM IN / PUT THEM IN (PutInTeam) sends the slots through SetTeam. Worked out by fillSeats.packFits (StickerServer)
  against the saved eleven, never dropping you while ALWAYS PICK ME is on. No bar = nobody gets in. On a phone the cards
  shrink a little to make room.
- WHY YOU WON OR LOST: MatchEngine.why(m, side, ratings): one true reason (style, cards, the ball, ratings, out of
  position, tired, keepers) and, unless you won, one thing to try. On the full-time card (Why, WhyTip) and in Key Moments.
  Your own matches only, not challenges you defend, cups or CL ties. It never changes a match.
- PLAYER CAREERS: profile.hall.apps / honours beside the goals already counted. Squad details show "24 GAMES · 12 GOALS ·
  1 TROPHY". Trophies = league title or FCG Cup, for everyone who played in the match that won it (Server Cups and the
  Champions League aren't in it). Friendlies don't count. Games start from this update; goals go back further. A grown
  prospect or trained academy lad keeps his career.

## Tackles, club colours, black boots (24 Dec 2026)
Not checked in Studio yet. No new modules.
- TACKLES: MatchDay.TACKLES (poses and times), `tackleFor` picks one from where they are, speed and side; a.act = the one he's
  doing. Only for show: who wins the ball, fouls and cards never change. Fouls: scene.foul's `how` = trip / slide / pull / push,
  set by mclock.foul in StickerBook from the engine's words (MatchEngine FOULS): change one, change the other.
- MENU COLOURS: Data.menuColours(shirt, trim) and THEME.wear in StickerBook. The menus are no longer always navy and yellow: they
  follow your home kit. Red still means a warning. New screens: use THEME, not fixed colours. tests/menucolours.lua checks all 256
  kits can be read. Button pictures (skin-*) aren't used any more.
- BOOTS: Data.strip gives every strip of yours `boots`: Data.BLACK_BOOTS, or the pair bought and put on (style.boots, set only by
  LooksServer.apply). CardPlayer and MatchDay wear kit.boots; clubs without it keep the boots on their stickers.
- SMOOTHNESS: MOVE.ease 42 and KEEP APART only takes off speed towards the man in front, not all of it.
- python3 tools/film_match.py out.mp4 tackles|fouls films them.

## Grass (27 Dec 2026)
Not checked in Studio yet. Data.turf(part, name, tile, faces) puts see-through blades (a Texture named "Grass") on a part; nothing happens while the id in Data.ART is "".
- Pitch = one see-through sheet (GrassBlades) for the whole of it, never a Texture on every Pitch part. New lawns: Material Grass, then Data.turf(p, "grass-long", 16); in the
  WorldArt lists, mat="Grass", turf="grass-long". python3 tools/make_grass_art.py draws the pictures; tools/film_match.py ... --grass films them as if they were in. tests/grass.lua.

## Evening matches (24 Dec 2026)
Not checked in Studio yet. No new modules. Mark: "do it" (closer to the promo picture).
- MatchDay.EVENING has two looks: sunset (no floodlights) and floodlit (levels.lights 1+). MatchDay.dusk(stadium, evening, o) builds the sky, town, lamp
  glow and people at the rail once, and recolours the grass and what's round it. A ViewportFrame has no sky, real lights or shadows, so it's all still
  parts (Neon = its own colour) plus one see-through gradient (EveningGlow). lite (phones) = fewer.
- Mark's "no weather, no night" still stands: keep it bright. tests/matchmovement.lua (THE EVENING) checks how bright it is, the number of parts,
  that nobody stands on the pitch and that nothing moves. The real ground (WATCH ON PITCH) isn't touched.
- python3 tools/film_match.py out.mp4 look [--stands 0-4] [--lights 0-2] draws six stills in the match's own light.
- Floodlight heads (StadiumBuilder, `head`) are built facing the middle of the pitch: hang anything new on a tower with on(part, x, y, z), front = -Z.
- Roblox's Grass draws about a third darker than its colour: EVENING's grass and ground numbers allow for it, and film_match.py now darkens Grass by .68 to match.
- FRAME RATE: MatchDay.OUTSIDE names what's taken away after the bus arrives (outside, behind walls, too small to see): add new outside detail to it.
  Fans move 30 times a second at most (15 on a phone). THE EVENING test has a limit on parts drawn and parts moved a frame: don't raise it, cut something.

## The hand of cards (24 Dec 2026): how the menu works now
- No side menu any more (older notes that say "side menu" are out of date). screens.CLUB = five cards; the header holds HOME and the tabs
  everywhere else (screens.placeMenu, GROUPS in THE HAND OF CARDS block of StickerBook: a new screen needs a line there).
- screens.handCard(name, cx, cy, w, h, turn, colour, parent) draws a card: home, MORE GAMES and the match's quick choices all use it. Use it for new menus.
- screens.OVERVIEW is the old club facts page (YOUR CLUB > CLUB INFO). Button names: MenuCLUB = HOME, MenuTEAM, MenuCARDS, MenuMYCLUB, MenuPLAY, Tab<SCREEN>, PlayNextFixture = PLAY.
- Pop-ups go bottom left and let taps through. Never put one over the header: the tabs are there.

## Season fixes (24 Dec 2026)
- MatchDay's os.clock is its own STEADY CLOCK (top of the file; MatchDay.clock). Anything that moves in a match must use it, never the real clock or a
  RenderStepped dt, or it judders against the rest.
- Seasons roll over by themselves in fullTime (Season.advance + setup). Season.REWARDS = the packs, s.paid = last season paid, Season.owed = old saves.
- style.badgeText only ever comes from ClubAction "badgeText" (filtered); the client's copy is ignored. Logos 33+ are Badge.marks: add to the END only.
- Roblox draws each R15 limb in one colour whatever its parts say, so socks, boots and arms are painted with SurfaceGuis (dressKit), on a square body (kitBody).
- Text is never drawn over 100 pixels (UIScale doesn't help).

## Issue hunt (24 Dec 2026)
- kitBody (StickerServer): ApplyDescription fails until the character is in workspace (CharacterAppearanceLoaded is too early). It waits, retries and checks.
- Pop-up cards need Active = true (and a shade if a big button is behind), or taps go through to PLAY.
- BADGES has its own phone layout: tabs on top, options shrunk into BadgeChoices, buttons pinned. Test both boards when adding a tab.

## The play-through (24 Dec 2026)
- PackShow.view also checks nothing hangs just in front of the lens (rays up and to the sides from the camera), not only the line to the player.
- New match pictures go in screens.CHOICE_ART / POPUP_ART / COACH_ART (StickerBook): screens.loadMatchArt fetches those tables as the first match opens.
- PreloadAsync with a plain id string reports Failure even for good pictures: hand it an ImageLabel. "No asset content representation" lines in Studio's
  Output were harmless each time looked at (the pictures did show).
- Studio's screenshots don't draw BillboardGuis that are AlwaysOnTop.

## Menus in the card style, celebration motion (24 Dec 2026)
- Panels: THEME.cardEdge(frame) gives the white card edge (names CardCorner / CardEdge); ClearAllChildren on one means calling it again.
  THEME.partColour(screen) = the title plate's colour. screens.pictureCard = a big picture button, screens.clubRoom = the room behind a page.
- skin() styles any button with words, except ones in the header colour (table headings).
- Celebrations.motion(move, {fast, seconds, calm, loop}) and Celebrations.rig drive every celebration (MatchDay, CardPlayer, trophy party):
  change how a move flows there (REST, BEATS, FLOW, TRAVEL, HEADS), not in the callers.
- FRAME RATE IN THE TOWN (24 Dec): StadiumBuilder's `shades` = what casts a shadow (not small bits, not anything flat); testgrounds has a limit on it.
  On phones StickerBook's ground watcher turns fans behind the front two rows back into blocks (attribute BackRow).
- Saves: `python3 tests/oldsaves.py f293fcc` plays on the live commit's own server, loads those saves in this version and back again. Run it before every release.
- MENU COLOURS (25 Dec): THEME.line / THEME.roleChip = one colour per line of the team; THEME.clubColour(club) = a club's colour, dark enough for white words;
  THEME.tiles = a scrolling grid; THEME.markPitch = the pick-team grass. Use these before a plain rowA/rowB list.
- POSITIONS (25 Dec): WHERE in FootballData says where each known player really plays (club -> role -> names); a new real player goes in there too, or his role is
  guessed from his stats. tests/roster.lua checks the names. If a club can't fill its formation, tests/runtime.lua fails: change its formation, or move a man in WHERE.
- SAVES WIPED (25 Dec, Mark): StickerBook_v4, CLPoints_v4, CLTeams_v4, Competitions_v4, HallOfFame_v3, HallOfFameInfo_v3. Older ones aren't read and weren't deleted.
- ALIVE (25 Dec): MatchDay.ALIVE = head to the ball (a.gaze / a.nod; a.look is his face and hair, don't reuse it), idle stance, kick and first touch. The card man's head is
  its own piece (rig.head). Things that switch on and off go through soft() so nothing jolts. tools/film_match.py out.mp4 near films it from close by.
- THE BALL IN OPEN PLAY (27 Dec): never start a new pass while one is in the air (live.fly): let it arrive, then pass on. tests/matchmovement.lua counts turns with nobody near. Free kick wall = WALL, 10 yards at the pitch's scale.
- MATCH POP-UPS (27 Dec, one set): the looks are in screens.POPUP_ART; screens.popHead = the headline (live LuckiestGuy letters in three layers, not a picture: Mark
  didn't like the old slanted ones), screens.popPlate = the name plate, cardPopup lays them out. A new moment = a new entry there, never its own layout. GOAL! uses the same two.
- PENALTY SHOOTOUT and REMATCH (28 Dec, two players): the rules are DuelServer's `Pens` (Duel.KICKS each, then sudden death), each kick is MatchEngine.spotKick, the screen is mclock.pens in
  screens.MATCH (it reuses yourShot / yourSave). Started from ShootoutPrompt over another player (P, hold 1 s, only while you stand still). Never a match on the record; coins in StickerServer pensSettle.
  REMATCH = Duel.again: the same two, the other ground, the other one shoots first; both pressing it starts it. NOT NOW holds for a minute (Duel.NO_AGAIN). Tests: tests/duel.lua part 10, tests/runtime.lua.
- FCG CUP, LEVEL AFTER 90 (28 Dec): MatchEngine `CUP` (m.knockout, set only for a season cup tie): on to 120, then a shootout against the computer (m.pens), kick by kick through takeShot.
  A match's end is Engine.lastMinute(m), never a plain 90; Engine.finish(m) plays any match right out. The match's own goals stay level: who went through is r.pens.won (server), result.cupPens (screen),
  pf/pa in season.cupResults. On screen: mclock.extra (whistles, kick offs), then the same mclock.pens. Odds of these kicks are in CUP (reads, tell, wrong); measure with tests/cup.lua before changing them.
- INJURIES (27 Dec): MatchDay scene.injury(side,name,fast,stop) plays it once with the physio (a temporary actor), cut.mend(a) draws the bandage and plaster marker while a.hurt; StickerBook mclock.injury.
  Keep it tame (Mark): no blood, no broken or bent limbs.
- A PLAYER'S OWN CELEBRATION (27 Dec): StickerServer `ownCeleb` (goals = 10, read from profile.hall.goals), kept in profile.celebs.his[sticker key] = move, sent as celebs.his / hisGoals,
  ClubAction "celebHis" {key, move or false}. No two men share a move, never the finale, moves with his career when his card changes. StickerBook screens.celebOf / celebList / CELEBS(message, him);
  LivePitch gets `his` by name. tests/owncelebs.lua.
- REAL FOOTBALL (27 Dec): GAME / WHEN / HOST / EFFORT at the top of MatchEngine, checked by tests/realfootball.lua. Efforts count in the shots and are never events. startMatch(home, away, host).
- HEADERS (27 Dec): MatchDay.HEADER; live.fly.headU = when in its flight a ball is head high; scene.deliver leaves the ball in the air and scene.shot (or live play) takes it from there. New menu pictures: THEME.act / screens.MENU_ICONS.
- SIMPLE SCREENS (26 Dec): the boys like the home screen's fanned-out cards; full, old style screens confuse them, and flat tidy boxes aren't it either. One big thing to tap,
  few words, extra numbers on a page of their own. screens.hand(top, screen) = the home hand (side 1, 2, 4, 5, then match(), then deal()), used by home and LEAGUE;
  screens.matchCard = the big card; screens.deal(cards) = the cards coming up; screens.handCard = one tilted card. FRIENDLY: EASY / EVEN / HARD by manager.fairPay.rating, five to a hand.
- FREE KICKS (25 Dec): MatchEngine WALL_HITS (high / low / weak) and FREEKICK_VERSUS (player v player, both pick). Film: tools/film_match.py out.mp4 savefk. Tests: tests/duel.lua part 8.
- NO CROWDING (25 Dec): MatchDay.MOVE.space / jockey / goIn (round the ball), apart / clear (everywhere else). tests/matchmovement.lua counts them.

## Match pitch, away grounds, shot and save (25 Dec 2026)
- The match pitch is Builder.MATCH_LENGTH x MATCH_WIDTH (250 x 162), goals Builder.goal(). In MatchDay GX / GZ = how much it grew each way (0 on the town's
  100 x 64): write a position as town number + GX, never a bare number. MOVE.match = the big pitch's own speeds.
- Builder.awayGround(club, rating) = a computer club's ground for an away league match (looks only). Data.venue(t, club) needs the club's name.
- YOUR SHOT and YOUR SAVE share screens.aimRing, goldRing, stepLine, tapSide, timeBar and tapAnywhere: change both by changing those.
