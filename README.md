# Football Sticker Game (Roblox)

Collect parody footballer stickers, build your team, and play
Championship Manager style text matches.

## Where each script goes in Roblox Studio

| File | Type | Put it in | Name |
|---|---|---|---|
| `src/FootballData.lua` | ModuleScript | ReplicatedStorage | `FootballData` (exactly) |
| `src/CardPlayer.lua` | ModuleScript | ReplicatedStorage | `CardPlayer` |
| `src/MatchEngine.lua` | ModuleScript | ServerScriptService | `MatchEngine` (exactly) |
| `src/StadiumBuilder.lua` | ModuleScript | ServerScriptService | `StadiumBuilder` (exactly) |
| `src/StickerServer.lua` | Script | ServerScriptService | any |
| `src/StickerBook.lua` | LocalScript | StarterPlayer > StarterPlayerScripts | any |

## What's in it so far
- Match engine: formations that counter each other, players out of position play worse, luck for upsets, minute-by-minute commentary.
- 32 clubs: 28 parody big clubs based on current squads, plus 4 wee local underdogs, with ATT/DEF/PAS stats and rough looks.
- Sticker cards and packs: 5 cards a pack, 1 in 10 rare, a free pack every hour played, sticker book with duplicates.
- Card artwork: set `CARD_IMAGE` and `RARE_IMAGE` in StickerBook to uploaded asset IDs.

## Saving
Stickers, packs and play time save to a DataStore (StickerServer). In Studio this needs the place saved to Roblox and Game Settings > Security > Enable Studio Access to API Services turned on.

## Team, matches and coins
My Team lets you pick a formation and your XI from your starting lads and stickers. Play Match plays any club with live commentary and pays coins; coins buy packs.

## Not done yet

## 32-club edition

Place CardPlayer alongside FootballData before replacing StickerBook. Keep the frame IDs from Studio. Import assets/ui/CRESTS_A.png and CRESTS_B.png whole and set CRESTS_A and CRESTS_B to their rbxassetid:// values. Replace the previous B sheet even if already imported. The last six cells now contain AS Aroma, Lazy-O, Olympic Marshmallow, AS Monocle, FC Door-to and Spooning Lisbon. The manager screen and stadium use the main branch design. The existing 286 stickers and 12 starter keys are unchanged. All 352 collectible players are in the weighted pack pool.
