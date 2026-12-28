# FCG League (Roblox)

Collect parody footballer stickers, build your team, and play
matches with commentary and 3D highlights.

## Where each script goes in Roblox Studio

| File | Type | Put it in | Name |
|---|---|---|---|
| `src/FootballData.lua` | ModuleScript | ReplicatedStorage | `FootballData` (exactly) |
| `src/CardPlayer.lua` | ModuleScript | ReplicatedStorage | `CardPlayer` |
| `src/BadgeDesigner.lua` | ModuleScript | ReplicatedStorage | `BadgeDesigner` |
| `src/ClubCrests.lua` | ModuleScript | ReplicatedStorage | `ClubCrests` |
| `src/MatchDay.lua` | ModuleScript | ReplicatedStorage | `MatchDay` |
| `src/Celebrations.lua` | ModuleScript | ReplicatedStorage | `Celebrations` |
| `src/MatchSounds.lua` | ModuleScript | ReplicatedStorage | `MatchSounds` (match screen sounds) |
| `src/WorldArt.lua` | ModuleScript | ReplicatedStorage | `WorldArt` |
| `src/EastTownArt.lua` | ModuleScript | ReplicatedStorage | `EastTownArt` |
| `src/LeagueArchArt.lua` | ModuleScript | ReplicatedStorage | `LeagueArchArt` |
| `src/Missions.lua` | ModuleScript | ReplicatedStorage | `Missions` (daily missions) |
| `src/Season.lua` | ModuleScript | ServerScriptService | `Season` |
| `src/MatchEngine.lua` | ModuleScript | ServerScriptService | `MatchEngine` (exactly) |
| `src/StadiumBuilder.lua` | ModuleScript | ServerScriptService | `StadiumBuilder` (exactly) |
| `src/Competitions.lua` | ModuleScript | ServerScriptService | `Competitions` (server cups, Champions League) |
| `src/TradeRules.lua` | ModuleScript | ReplicatedStorage | `TradeRules` (fair-swap rules, used by server and client) |
| `src/TradeServer.lua` | ModuleScript | ServerScriptService | `TradeServer` (face-to-face trading) |
| `src/DuelServer.lua` | ModuleScript | ServerScriptService | `DuelServer` (live player v player; not in the Studio game file yet, see JOBS.md) |
| `src/LivePitchServer.lua` | ModuleScript | ServerScriptService | `LivePitchServer` (live match on your real pitch: server) |
| `src/Crossbar.lua` | ModuleScript | ReplicatedStorage | `Crossbar` (crossbar challenge and the kick-about pitch) |
| `src/LivePitch.lua` | ModuleScript | ReplicatedStorage | `LivePitch` (live match on your real pitch: watchers' devices) |
| `src/MatchdayStreets.lua` | ModuleScript | ReplicatedStorage | `MatchdayStreets` (exactly: matchday streets) |
| `src/StreetArt.lua` | ModuleScript | ReplicatedStorage | `StreetArt` (exactly: GPT's street models, generated) |
| `src/StickerServer.lua` | Script | ServerScriptService | any |
| `src/StickerBook.lua` | LocalScript | StarterPlayer > StarterPlayerScripts | any |

## What's in it so far
- Match engine: formations that counter each other, players out of position play worse, luck for upsets, minute-by-minute commentary.
- 79 clubs and 1415 player stickers: 69 parody pro clubs with full squads based on the current (Dec 2026) squads (Europe, plus the Saudi Pro League, Turkey, MLS and Brazil, where Messy, Ronaldough, Neymarmalade and Mo Salad play), plus 10 wee local underdogs, with ATT/DEF/PAS stats and rough looks. Each club picks its best XI for its formation.
- Sticker cards and packs: 5 cards a pack, 1 in 10 rare, a free pack every hour played, sticker book with duplicates.
- Card artwork: set `CARD_IMAGE` and `RARE_IMAGE` in StickerBook to uploaded asset IDs.

## Positions, tactics and injuries
- Every player has a proper position: GK, LB, CB, RB, LM, CM, RM, LW, ST, RW. Play him anywhere else and he's 25% worse (a keeper outfield is far worse). The Tactics screen shows each slot's position, warns about anyone out of position or injured, and shows Attack / Midfield / Defence / Keeper bars.
- Playing style: ATTACK beats NEUTRAL, NEUTRAL beats DEFEND, DEFEND beats ATTACK. The fixture list shows each club's style so you can pick the one that beats it.
- Injuries are rare (about one in ten matches). The player limps off and misses one or two matches; a bench player covers automatically.
- Match screen: before kick-off the Team Talk shows the tactics battle; then one big line of commentary at a time across the middle.

## Half time and stamina
- At half time you can switch style and make up to three subs. The computer managers make changes too.
- Players get tired: a full match uses about a quarter of their fitness (more if you attack). They get it back over time and by resting, so rotate your squad. Tired players play worse, and everyone fades late in a match, so fresh subs help.

## Album, gold stars and spares
- Album: a page for every club with empty spaces for the stickers you're missing. Fill a page to win that club's GOLD STAR player (their best man, boosted), who you can't get from packs.
- Sell spare stickers for coins (you always keep one).

## Saving
Stickers, packs and play time save to a DataStore (StickerServer). In Studio this needs the place saved to Roblox and Game Settings > Security > Enable Studio Access to API Services turned on.

## Team, matches and coins
My Team lets you pick a formation and your XI from your starting lads and stickers. Play Match plays any club with live commentary and pays coins; coins buy packs.

## Design your club badge

Open Club Studio and choose Design Club Badge. Classic offers 12 traditional designs. Emblems adds a ship, castle, crossed hammers, winged football, oak, bridge, peaks and rose. Lettering combines 12 place names and eight club types, with a choice of a full name, initials, founding year from 1850 to 2026, FC or no lettering. These words are decorative and leave the manager and team name unchanged. Opening Lettering with an older shape switches the draft to a roundel. Undo restores the prior shape. Use one of the four classic outlines to keep lettering visible. The smaller header and thumbnails omit lettering so the emblem remains legible.

Presets still contains the original 16 designs. Pick a preset or combine a shape, backdrop, logo, rim and inset. Use Colours to change the base, backdrop, border, symbol and accent individually. Pick a swatch or type a six-digit hex colour. Match My Kit copies the home, away and trim colours to the base, backdrop and border. Shuffle makes a fresh combination. Undo remembers up to 40 changes during this edit.

Keep Draft returns to the club settings with the design. Cancel discards just this edit. Apply Design submits the whole club design, including kit and venue changes. Saving across sessions requires DataStore access. The badge appears in the manager header and on the stadium sign. The hand-drawn pixel symbols use built-in frames and require no Roblox asset uploads. Existing profiles keep their selected mascot, shape and original kit colours.

Run a two-client Studio test to check the visitor view, a rejoin and the frame rate on the target devices. The automated tests use mock UI and storage.

## Cards and match animation

CardPlayer builds 3D models from each player description and club kit. Optional appearance fields include skin, hair, style, beard, build, boots, face, pose, headband, tape and captain. Packs open with a foil tear, then reveal duplicates, new cards, shinies, weekly editions and Legends in that order. The presentation leaves pack odds and saved sticker keys unchanged.

MatchDay animates a passing leg, shooting leg and goalkeeper dive with recovery, plus a jump, run or spin after goals. Highlights follow the server result.

## FCG League matchdays

Use all the scripts in src/ together. Run `python tools/build_place.py` at the repository root to build FCG-League-TEST.rbxlx, a separate test place holding every script (it is not kept in git). Open it in Studio and press Play. Never publish it over the live game. Use a separate test experience for DataStore checks to keep live profiles untouched.

- Season runs a five-match round robin. The top two move up and the bottom club drops a division within three divisions. Finish the league and cup before advancing. Cup draws require a replay. The museum records division wins and cups.
- For a daily pack and 25 coins, play twice, score three goals in total and open a pack within one UTC day. The academy charges 30 coins per training step, four steps for each of three players.
- Each pack slot rolls 1% for a Legend and 5% for Team of the Week. Eleven choices rotate each Thursday UTC. Sticker Book previews the weekly selection. Old editions stay in the album. The 1510 keys cover 1415 base cards, 79 weekly editions, four Legends and 12 academy stages.
- Trades require two managers in one server. Each posts a spare, one requests and the other accepts. Refresh to review offers. Shiny copies, academy cards and the last copy are protected. Trading requires two save-enabled profiles. The server records each proposed swap on both profiles before writing one shared decision. Reconnecting applies committed trades and cancels incomplete preparations. If a decision cannot be confirmed, saving stops for both profiles until rejoin. Test in private before enabling public trading. Shut down older test servers before testing this version so older scripts cannot overwrite new records.
- Club Studio combines venue words with custom kits and crests. The away shirt appears when visiting another manager. Weather cycles through sun, rain, snow and night. Playback stages the server events, including the last goal replay. Advertising boards cycle colours.
- Optional media requires Roblox asset IDs. Import the two PNGs in assets/cards, four 1024×1024 PNGs in assets/ui and four WAVs in assets/audio into the experience. Set CARD_IMAGE, RARE_IMAGE, CREST_IMAGES (A to D) and the four matching soundIds in StickerBook. Use rbxassetid:// followed by the actual numeric ID. Each cropped crest uses a 256×256 cell. The file assets/ui/crest-map.csv lists all 51 cells. Keep any IDs already assigned in Studio. Empty settings use built-in cards and silent matches.
- Run `bash tests/check.sh` with Perl and texlua from the repository. These tests use mock services and a Lua syntax conversion. They do not run the Roblox client. Test the new buttons, trades, replay, sound permissions and pack persistence after stopping and restarting in Studio.

## Stadium art and attendance

Update StadiumBuilder and StickerServer in ServerScriptService and StickerBook in StarterPlayerScripts together. Keep the names and script types from the table above. Preserve existing card image IDs in StickerBook. The 3D ground itself needs no uploads. The server provides a client copy of the visual builder called GroundPreview.

- Open Play Match and select Tour Grounds. Choose Previous, Next or Rotate. Each club has a named venue using its colours and one of several shared stand configurations. One preview is built at a time. These are models to inspect. The six walkable plots belong to human managers.
- Your Ground shows current fans and capacity. The server averages the selected eleven's overall ratings after MatchEngine position penalties. Unselected players do not contribute. At 55 overall about 14% of seats fill, rising linearly to 100% at 90 with a 10% minimum. The result rounds to whole people. Changing the team updates only the crowd. Stand upgrades add seats. Attendance is visual and does not change gate money or saves.
- Stand levels 0–4 progress from wooden benches to a covered terrace, second stand and training pitch, goal stands and suites, then a four-sided arena with glowing roof edges. Shop, floodlight and screen levels are independent.
- The public big screen plays match events on a shared server timer and returns to the last result. It runs independently of a manager's pause and skip controls.

Studio checks still needed: try two clients, edit a lineup, compare both views of the crowd, trigger a challenge, inspect the big screen, walk through the south entrance and test frame rate at six full stadiums. Check save and reload on a separate test place.

## Kit Designer

Open **Club Studio → Design Team Kits**. The Home, Away and Goalkeeper tabs have
separate shirt, sleeve, trim, shorts and sock colours, six patterns, three collars,
and four fictional sponsor marks (or none). The rotating player preview shows the
club crest and the selected kit. **Save All Three Kits** applies them and reports
whether the server confirmed the save. Leaving via **Back Without Saving**
discards the kit edits. Older saves retain their existing home/away colours and
pattern and receive a tangerine keeper strip.

Your home strip is used in hosted matches, your away strip when challenging another
ground, and the goalkeeper always uses the separate keeper kit. If the opposing
shirt is too similar, only the opposition changes to a contrasting strip. No media
upload is needed for the crest, sponsor marks or kit patterns.

`bash tests/check.sh` drives the editor callbacks, mocks the DataStore rejoin and
assembles both match views from the loaded profile. For live acceptance in a
separate Studio test place with DataStore access, save visibly distinct strips,
stop and rejoin, check the rotating preview, then play a home fixture and a
two-client away challenge. Verify the saved outfield strips, both keepers, crest
legibility, and performance at kickoff and during replays. Those live checks are
not covered by the mock harness.

### Squad kits and shirt numbers

Select a starting-XI player in **Squad** to see his current club kit, not the kit
on the collectible. The assigned goalkeeper slot wears the goalkeeper strip.
**View Original Sticker** leaves the collectible's artwork and original club
unchanged. Edit a shirt number from 1 to 99 and choose **Assign Number**. Explicit
assignments stay with their player after a rejoin and when the formation changes.
Unassigned starters receive distinct numbers automatically. Both teams display
numbers in the 3D match. Substitutes wear their team's outfield strip.

The match keeps the manager's chosen strip; an opponent with a clashing shirt uses
its own alternate if available and distinct, otherwise a contrasting version of
its current strip. Pattern and detailing are retained on the contrast variant.

### Stadium identity and upgrades

The home ground uses the club's home colours and seating choice. Read the
initials across the main stand's seat band and look for the crest on the side of
the entrance sign facing the pitch. Upgraded stands also carry two crest panels.
The **Ground** menu lists the next stand capacity before purchase; physical
capacity grows 16 → 72 → 120 → 216 → 360 with the existing upgrade levels.
Attendance remains driven by the starting XI and grows with capacity.
Challenges display the **host's** ground, crest and seating, not the visitor's.

The geometry harness covers the entrance and initials at all five stand levels,
all 90 upgrade combinations and 51 tour grounds. The runtime harness buys the
stand upgrades and opens a challenge match on the host's ground. Roblox Studio
still needs a walk-in visual check, a two-client challenge and a frame-rate check
at full capacity.
