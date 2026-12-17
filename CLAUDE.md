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
- 26 clubs: 22 parody big clubs, plus 4 wee local underdogs (Linfeeld, Glentoe-Ran,
  Crustaders, Cliftonvillains) whose players are completely made up. Keep local-club
  names neutral: nothing that hints at Belfast's sectarian divides.
- Avatars are blocky Roblox lads with a nod to the real player: skin tone, hair, beard,
  height. Nothing closer than that.
- Stats are kept simple: ATT, DEF, PAS (keepers have one rating).
- Look and feel: Championship Manager style manager window (navy panels, header with
  coins/packs/record, side menu: Club, Squad, Tactics, Play Match, Packs, Sticker Book)
  over a 3D world. Mark wants the 3D world kept (stadium base, walking about,
  multiplayer). Close the window to walk about; the MANAGER button reopens it.
  Sticker cards stay bright and cartoony: they're the treat.
- Card artwork: ChatGPT draws blank card frames (normal + rare); code overlays the
  avatar, name, stars and stats. Slot positions are in LAYOUT in StickerBook.

## Files
| File | Type | Goes in |
|---|---|---|
| src/FootballData.lua | ModuleScript, named exactly `FootballData` | ReplicatedStorage |
| src/MatchEngine.lua | ModuleScript, named exactly `MatchEngine` | ServerScriptService |
| src/StickerServer.lua | Script (packs, team, matches, coins, saving) | ServerScriptService |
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
- Play Match: pick any club, watch it live: scoreboard, clock, possession/shots stats,
  commentary, half-time pause, Normal/Fast/Skip. Coins: 10 for playing, +10 draw,
  +30 win, +5 a goal. 10s cooldown between matches. A pack costs 100 coins.
- All checked on the server; the client can't fake teams, matches or coins.

## Next up
- Naming your own club (needs Roblox text filtering).
- The stadium, upgrades, multiplayer challenges.
