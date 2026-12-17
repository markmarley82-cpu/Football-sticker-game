# Football Sticker Game (Roblox)

Collect parody footballer stickers, build your team, and play
Championship Manager style text matches.

## Where each script goes in Roblox Studio

| File | Type | Put it in | Name |
|---|---|---|---|
| `src/FootballData.lua` | ModuleScript | ReplicatedStorage | `FootballData` (exactly) |
| `src/CardPlayer.lua` | ModuleScript | ReplicatedStorage | `CardPlayer` |
| `src/MatchSim.lua` | Script | ServerScriptService | any |
| `src/StickerServer.lua` | Script | ServerScriptService | any |
| `src/StickerBook.lua` | LocalScript | StarterPlayer > StarterPlayerScripts | any |

## What's in it so far
- Match engine: formations that counter each other, players out of position play worse, luck for upsets, minute-by-minute commentary.
- 26 clubs: 22 parody big clubs based on current squads, plus 4 wee local underdogs, with ATT/DEF/PAS stats and rough looks.
- Sticker cards and packs: 5 cards a pack, 1 in 10 rare, a free pack every hour played, sticker book with duplicates.
- Card artwork: set `CARD_IMAGE` and `RARE_IMAGE` in StickerBook to uploaded asset IDs.

## Saving
Stickers, packs and play time save to a DataStore (StickerServer). In Studio this needs the place saved to Roblox and Game Settings > Security > Enable Studio Access to API Services turned on.

## Not done yet
- Building your team from your stickers
- Stadium, coins, multiplayer challenges

## Modular card players

Install CardPlayer and FootballData as ModuleScripts in ReplicatedStorage before updating StickerBook. Keep any existing CARD_IMAGE and RARE_IMAGE IDs when replacing the client script. Empty IDs use the built-in frame. StickerServer and save keys are unchanged.

In FootballData, edit Data.CARD_LOOKS using the existing club and player names separated by |. Only supply the fields you want to change. For example, to give a current striker the sample cover player's look, replace his row with

```lua
["Not So Real Madrid|Vinny Junior Junior"] = {
    skin="brown", hair="black", style="curly", beard="none",
    face="grin", pose="kick", side=1, boots={20,24,42},
    kit={shirt={0,190,190}, trim={255,214,0}, shorts={20,30,80}, pattern="sash"},
},
```

Omitted values inherit the player's description, role and club kit. Overrides are visual only. Milo is a design example and isn't added to packs.

- skin accepts light, tan, brown, dark, deep or an RGB triple.
- hair accepts black, dark, brown, lightbrown, fair, blond, ginger, silver or an RGB triple.
- style accepts shaved, short, swept, slick, curly, twists, afro, long or bun.
- face accepts smile, grin or focus. beard accepts none, stubble or full.
- build accepts regular, broad, slim, tall or small.
- pose accepts kick, run, dribble or save. side accepts 1 or -1. ball=false hides the ball.
- boots, tape and headband take RGB triples. captain=true adds an armband.
- kit accepts shirt, trim, shorts, socks (RGB triples) and pattern (plain, stripe, stripes, sash, band or hoops). Keepers use gloves and a separate strip. Set club.keeperKit to customise it.
- For a preview without changing player data call CardPlayer.mount(viewport, entry, overrides) on a fresh ViewportFrame.

Studio check: open a pack, compare the same player in the album, check the rare label, then resize the window and inspect both feet and hair. Check the Output window for errors.

## FCG League lobby and reveal

Use the scripts from this branch together. Install CardPlayer and FootballData under ReplicatedStorage, StickerServer in ServerScriptService and StickerBook under StarterPlayerScripts. Replace existing scripts of the same name so there is only one running copy of each.

Import the following eight PNGs and fill in the matching settings at the top of StickerBook with the image IDs, using the rbxassetid:// prefix. Empty settings use built-in artwork or club initials. The crest sheets are imported whole.

| PNG | Setting |
|---|---|
| assets/cards/CARD_IMAGE.png | CARD_IMAGE |
| assets/cards/RARE_IMAGE.png | RARE_IMAGE |
| assets/ui/FCG_LOGO.png | LOGO_IMAGE |
| assets/ui/STICKER_PACK.png | PACK_IMAGE |
| assets/ui/STICKER_BOOK.png | BOOK_IMAGE |
| assets/ui/CARD_BACK.png | BACK_IMAGE |
| assets/ui/CRESTS_A.png | CRESTS_A |
| assets/ui/CRESTS_B.png | CRESTS_B |

The two crest sheets are 1024 square. Sheet A contains clubs 1–16 and sheet B contains clubs 17–26 and six unused symbols. StickerBook maps the sheet cells by club name. New clubs without artwork use initials.

Check in Studio at 1280 × 720 and at a narrow window size. Open one pack and confirm the counter drops by one. Watch the foil split, five flips and any rare celebration. Choose Done and open My Stickers. Scroll down and back up, checking that portraits return and the quantity under duplicates remains legible. Close the album, return to the game, then reopen the lobby from the shortcut. Stop and rejoin to check the saved collection. Test on a separate published test place with its own data.
