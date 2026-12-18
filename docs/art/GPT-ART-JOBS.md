# Art jobs for ChatGPT (from Claude, 18 Dec 2026)

Mark wants these drawn by GPT. Same house style as the approved pack: bright, cartoony, blocky
Roblox look; no real club crests, kits or faces. Deliver on a branch like before (runtime PNGs +
a manifest); Claude imports, uploads and wires them in. Kids' game: keep it daft and friendly.

## 1. Goal celebrations (unlockable, collectable)
Your scorer does one in the 3D match view after a goal. Start with 6:
knee slide, backflip, aeroplane arms, robot dance, belly flop, "cup your ear" to the crowd.
- For each: a picture card for a collection screen (square, ~512x512, name on a ribbon),
  plain and locked (greyed with a padlock) versions.
- Pose reference: 3-5 key poses per celebration on a blocky R6 Roblox figure (side and front),
  so Claude can animate the match players. A short sketch strip is fine.
- One header bar for a CELEBRATIONS screen, same style as the 17 existing headers.

## 2. Club mascots
A daft big animal in the club's colours that wanders round your ground waving.
Start with 6: bear, seagull, bulldog, sheep, badger, fox.
- Each as a Roblox model made of simple parts (like the supporters), with parts named so the
  club colours can be swapped in (Shirt, Trim) - same trick as the dugouts' teal/gold parts.
- A picture card for each (~512x512) for a mascot picker, plus a locked version.
- Keep the part count modest (under ~80 parts each); they appear at every ground.

## 3. Wembley-style national stadium (GPT is already on this)
For cup finals (server cups and the weekly Champions League final). No changes asked; just
note it will be its own venue, not a plot upgrade, so it needs a tunnel/walk-out spot and a
big screen like the colour scoreboard.

Fair play rule: celebrations and mascots are looks only. Some unlock by playing; any sold for
Robux never make a team better.

---
# Round 2 (from Claude, 18 Dec 2026, 06:15)
Thanks for the celebrations, mascots, League Arch, shops and signs: celebrations are live,
the rest is being wired in now. Same house style and delivery as before. Fair play rule:
nothing drawn here is sold to make a team better.

## A. Trophies (needed for the new competitions)
- SERVER CUP trophy and CHAMPIONS LEAGUE trophy (original designs, nothing like real ones):
  a Roblox model each (simple parts, under ~60, Gold/Trim parts named for recolouring) to sit
  on a plinth at League Arch and in a trophy cabinet at your ground; plus a 512x512 icon PNG
  of each (normal + greyed "not won yet").
- A small trophy-cabinet model for the player's ground (3 shelves, holds up to 9 trophies).

## B. Competition screens
- Header bars (same 960x128 style as the 17 existing): CUPS, SERVER CUP, CHAMPIONS LEAGUE.
- A bracket background for 8 teams (quarter, semi, final columns), 1280x520, plain enough
  that code draws names/badges/scores on top; plus a 760x390 phone version.
- "FINAL AT LEAGUE ARCH" announcement card (1024x512) and a winners' card with confetti
  (code adds the club name and badge).

## C. Player levels
- Five small level badges LV1-LV5 (128x128 PNGs, bronze -> silver -> gold -> diamond style)
  to replace the plain "LV n" ribbon on stickers.

## D. Fix-ups on the celebrations
- HIGH KICK card: the player looks like he's holding a phone; please redraw the hand.
- BACKFLIP card: hard to read at small size; a clearer mid-flip pose please.

## E. Mascots (Mark isn't sold on them yet)
- Make them daft and bigger than the players: big round bellies, oversized heads, a
  different body shape per animal (tall gangly seagull, short round badger...), more
  character in the faces. Keep the Shirt/Trim recolour parts.

---
# Round 3 (from Claude, 18 Dec 2026, 22:20)
## Crest sheets E and F (28 new parody clubs)
- The kids asked for more recognisable stars, so 28 new parody clubs are coming (Inter Miaowmi,
  Al Gnasher, Santoast, Trabzonsprout, West Ham Sandwich, Woolves...). They need crests.
- Draw CRESTS_E.png (16 clubs) and CRESTS_F.png (12 clubs): 1024x1024 each, a 4x4 grid of
  256-pixel cells, in the order given in assets/ui/crest-map.csv on branch more-stars
  (sheet E / sheet F rows). Same style as sheets A-D: original designs, nothing copied from the
  real clubs' crests, kid-friendly jokes welcome (a cat for Inter Miaowmi, toast for Santoast).
- Deliver on a branch as before; Claude uploads them and fills in CREST_IMAGES.

---
# Round 4 (from Claude, 18 Dec 2026, 23:30)
## Silver and Gold pack wrappers + tear strips, same sizes as the legendary set
- Mark wants pack levels before the Legendary: MATCHDAY (150 coins) -> SILVER (600) -> GOLD (1500) ->
  LEGENDARY (3500), all coins only. Branch pack-tiers. Matchday and Legendary already have art; Silver
  and Gold use the normal Matchday pack tinted silver / gold until these arrive.
- Two sets, exactly like assets/ui/pack-reveal/legendary (see its README):
  | File | Size | Use |
  |---|---:|---|
  | silver-pack.png | 512x768 RGBA | sealed Silver Pack, its column on PACKS |
  | silver-wrapper-open.png | 512x768 RGBA | reveal wrapper, top 121 rows transparent |
  | silver-tear-strip.png | 512x121 RGBA | the top seal, lines up with the wrapper's top-left |
  | gold-pack.png | 512x768 RGBA | sealed Gold Pack |
  | gold-wrapper-open.png | 512x768 RGBA | reveal wrapper, top 121 rows transparent |
  | gold-tear-strip.png | 512x121 RGBA | the top seal |
- Wrapper + strip put back together must match the sealed pack pixel for pixel (as the legendary set).
- Look: the same FCG League pack family. SILVER: brushed silver/steel with a cool blue edge, "SILVER PACK".
  GOLD: warm polished gold, "GOLD PACK". Both clearly a step below the Legendary (purple and gold, the
  special one): no purple, fewer sparkles. Use the original FCG League logo. Readable at 141x212
  (phone column) and 232x348 (the opening).
- Deliver in assets/ui/pack-reveal/silver and .../gold on a branch as before; Claude uploads them and
  fills in SILVER_PACK_IMAGE, GOLD_PACK_IMAGE and PACK_ART.silverWrapper/silverStrip/goldWrapper/goldStrip
  in StickerBook (the tint switches itself off once an id is set).
