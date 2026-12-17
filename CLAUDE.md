# Football Sticker Game: notes for Claude

Mark is making this Roblox game for his three sons. He's new to Roblox Studio and
wants Claude to do the building; he tests and gives notes.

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
- 51 clubs, 927 player stickers: 41 parody big clubs with full squads (14 to 26 players,
  from the real Dec 2026 squads), plus 10 wee local underdogs (Linfeeld, Glentoe-Ran,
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
  +30 win, +5 a goal. 10s cooldown between matches. A pack costs 100 coins.
- All checked on the server; the client can't fake teams, matches or coins.

## Grounds and challenges
- 6 plots (two rows of three). Each player gets one on joining, their stadium is built
  from parts by StadiumBuilder, and they spawn there. Plot freed when they leave.
- Upgrades (saved): Stands 0-4, Floodlights 0-2, Big Screen 0-1, Tea Hut & Club Shop 0-2.
  Costs in StadiumBuilder.UPGRADES. Gate money: +5 coins per home match for each
  stands, screen and shop level.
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

## Next up
- Naming your own club (needs Roblox text filtering).
