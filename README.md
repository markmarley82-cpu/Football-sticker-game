# Football Sticker Game (Roblox)

Collect parody footballer stickers, build your team, and play
Championship Manager style text matches.

## Where each script goes in Roblox Studio

| File | Type | Put it in | Name |
|---|---|---|---|
| `src/FootballData.lua` | ModuleScript | ReplicatedStorage | `FootballData` (exactly) |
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

## Not done yet

## Stadium art and attendance

Update StadiumBuilder and StickerServer in ServerScriptService and StickerBook in StarterPlayerScripts together. Keep the names and script types from the table above. Preserve existing card image IDs in StickerBook. No new assets need uploading. The server provides a client copy of the visual builder called GroundPreview.

- Open Play Match and select Tour Grounds. Choose Previous, Next or Rotate. Each club has a named venue using its colours and one of several shared stand configurations. One preview is built at a time. These are models to inspect. The six walkable plots belong to human managers.
- Your Ground shows current fans and capacity. The server averages the selected eleven's overall ratings after MatchEngine position penalties. Unselected players do not contribute. At 55 overall about 14% of seats fill, rising linearly to 100% at 90 with a 10% minimum. The result rounds to whole people. Changing the team updates only the crowd. Stand upgrades add seats. Attendance is visual and does not change gate money or saves.
- Stand levels 0–4 progress from wooden benches to a covered terrace, second stand and training pitch, goal stands and suites, then a four-sided arena with glowing roof edges. Shop, floodlight and screen levels are independent.
- The public big screen plays match events on a shared server timer and returns to the last result. It runs independently of a manager's pause and skip controls.

Studio checks still needed: try two clients, edit a lineup, compare both views of the crowd, trigger a challenge, inspect the big screen, walk through the south entrance and test frame rate at six full stadiums. Check save and reload on a separate test place.
