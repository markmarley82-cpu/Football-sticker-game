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
- 13 parody clubs based on current squads, with ATT/DEF/PAS stats and rough looks.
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
