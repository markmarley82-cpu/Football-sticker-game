# Football Sticker Game (Roblox)

Collect parody footballer stickers, build your team, and play
matches with commentary and 3D highlights.

## Where each script goes in Roblox Studio

| File | Type | Put it in | Name |
|---|---|---|---|
| `src/FootballData.lua` | ModuleScript | ReplicatedStorage | `FootballData` (exactly) |
| `src/MatchDay.lua` | ModuleScript | ReplicatedStorage | `MatchDay` |
| `src/Season.lua` | ModuleScript | ServerScriptService | `Season` |
| `src/MatchEngine.lua` | ModuleScript | ServerScriptService | `MatchEngine` (exactly) |
| `src/StadiumBuilder.lua` | ModuleScript | ServerScriptService | `StadiumBuilder` (exactly) |
| `src/StickerServer.lua` | Script | ServerScriptService | any |
| `src/StickerBook.lua` | LocalScript | StarterPlayer > StarterPlayerScripts | any |

## What's in it so far
- Match engine: formations that counter each other, players out of position play worse, luck for upsets, minute-by-minute commentary.
- 51 clubs and 927 player stickers: 41 parody big clubs with full squads based on the current (Dec 2026) squads, plus 10 wee local underdogs, with ATT/DEF/PAS stats and rough looks. Each club picks its best XI for its formation.
- Sticker cards and packs: 5 cards a pack, 1 in 10 rare, a free pack every hour played, sticker book with duplicates.
- Card artwork: set `CARD_IMAGE` and `RARE_IMAGE` in StickerBook to uploaded asset IDs.

## Saving
Stickers, packs and play time save to a DataStore (StickerServer). In Studio this needs the place saved to Roblox and Game Settings > Security > Enable Studio Access to API Services turned on.

## Team, matches and coins
My Team lets you pick a formation and your XI from your starting lads and stickers. Play Match plays any club with live commentary and pays coins; coins buy packs.

## FCG League matchdays

Use all seven scripts together. The bundled FCG-Matchdays.rbxlx is a separate test place. Open a copy in Studio. Use a separate test experience for DataStore checks to keep live profiles untouched.

- Season runs a five-match round robin. The top two move up and the bottom club drops a division within three divisions. Finish the league and cup before advancing. Cup draws require a replay. The museum records division wins and cups.
- For a daily pack and 25 coins, play twice, score three goals in total and open a pack within one UTC day. The academy charges 30 coins per training step, four steps for each of three players.
- Each pack slot rolls 1% for a Legend and 5% for Team of the Week. Eleven choices rotate each Thursday UTC. Sticker Book previews the weekly selection. Old editions stay in the album. The 994 keys cover 927 base cards, 51 weekly editions, four Legends and 12 academy stages.
- Trades require two managers in one server. Each posts a spare, one requests and the other accepts. Refresh to review offers. Shiny copies, academy cards and the last copy are protected. Saves are per profile. A server crash during two separate writes could lose one side of a swap. Test in private before enabling public trading.
- Club Studio uses preset venue words, mascot names and badge shapes. The away shirt appears when visiting another manager. Weather cycles through sun, rain, snow and night. Playback stages the server events, including the last goal replay. Advertising boards cycle colours.
- Optional media requires Roblox asset IDs. Import the two PNGs in assets/cards and four WAVs in assets/audio into the experience. Set CARD_IMAGE, RARE_IMAGE and the four matching soundIds in StickerBook. Keep any IDs already assigned in Studio. Empty settings use built-in cards and silent matches.
- Run `bash tests/check.sh` with Perl and texlua from the repository. These tests use mock services and a Lua syntax conversion. They do not run the Roblox client. Test the new buttons, trades, replay, sound permissions and pack persistence after stopping and restarting in Studio.

## Stadium art and attendance

Update StadiumBuilder and StickerServer in ServerScriptService and StickerBook in StarterPlayerScripts together. Keep the names and script types from the table above. Preserve existing card image IDs in StickerBook. The 3D ground itself needs no uploads. The server provides a client copy of the visual builder called GroundPreview.

- Open Play Match and select Tour Grounds. Choose Previous, Next or Rotate. Each club has a named venue using its colours and one of several shared stand configurations. One preview is built at a time. These are models to inspect. The six walkable plots belong to human managers.
- Your Ground shows current fans and capacity. The server averages the selected eleven's overall ratings after MatchEngine position penalties. Unselected players do not contribute. At 55 overall about 14% of seats fill, rising linearly to 100% at 90 with a 10% minimum. The result rounds to whole people. Changing the team updates only the crowd. Stand upgrades add seats. Attendance is visual and does not change gate money or saves.
- Stand levels 0–4 progress from wooden benches to a covered terrace, second stand and training pitch, goal stands and suites, then a four-sided arena with glowing roof edges. Shop, floodlight and screen levels are independent.
- The public big screen plays match events on a shared server timer and returns to the last result. It runs independently of a manager's pause and skip controls.

Studio checks still needed: try two clients, edit a lineup, compare both views of the crowd, trigger a challenge, inspect the big screen, walk through the south entrance and test frame rate at six full stadiums. Check save and reload on a separate test place.
