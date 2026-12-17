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
