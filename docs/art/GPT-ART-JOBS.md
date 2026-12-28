# READ THIS FIRST: ChatGPT's work file (Mark, 19 Dec 2026)

Mark: ChatGPT does ALL the artwork for FCG League, so Claude can get on with the building. This file is your
job list. Check it every time you start, do the OPEN rounds top first, and don't wait to be asked.
- House style: bright, cartoony, blocky Roblox look, same family as the approved pack. Original art only:
  no real club crests, real kits or real faces. Kids' game, so keep it daft and friendly.
- Deliver each round on its own art/<name> branch with a PR, runtime PNGs inside Roblox's 1024x1024 limit,
  plus a short README/manifest (file, size, what it's for). No Studio, no uploads, no game code: Claude Code on
  Mark's PC (the builder) uploads and wires your art in (it follows JOBS.md in the repo root).
- When a round is delivered, move it to DONE below with the date and the branch/PR.

### STRICT RULES (Mark: be very straight, don't go off on your own)
1. Do ONLY what an OPEN round asks for. Nothing extra, nothing "while I'm here", no new ideas.
2. One round at a time, top of the OPEN list first. One branch and one PR per round.
3. Only add files under assets/ (and the round's README/manifest). Do NOT touch src/, tests/, tools/,
   JOBS.md, CLAUDE.md or anything else. Do NOT edit game code. Do NOT merge anything into main.
4. Use the EXACT file names, sizes and folders the round gives. If a size isn't given, stay inside 1024x1024.
5. Do NOT redo or "improve" art that is already done unless a round says so.
6. If something in a round is unclear, do the simplest version that matches the words, and write in the PR
   what you weren't sure about. Don't invent extra parts.
7. When a round is delivered, move it to DONE with the date and PR number, then go STRAIGHT ON to the next OPEN
   round. Don't stop to ask Mark "shall I carry on?" or wait for a yes. Keep going until OPEN is empty.

## OPEN

Nothing open (28 Dec 2026): all 24 rounds are delivered. Wait for a new round here; don't start anything else. Where the whole game is up to: the top of JOBS.md.

## DONE

Delivered 28 Dec 2026 on `art/crossbar-and-badges` in #102 for review.

### Round 24 (from Claude, 28 Dec 2026): CROSSBAR CARD AND ROBLOX BADGES
Branch art/crossbar-and-badges, folder assets/roblox-badges/, one PR. NO words baked in. Same bright, blocky family as everything else; no real crests, kits or faces.
1. hub-crossbar.png, 512x512, transparent: a football smacking off a golden crossbar, stars where it hits. It goes on the CROSSBAR card on MORE GAMES (beside assets/ui/play-hub's cards; match them).
2. TEN ROBLOX BADGES, 512x512 each. Roblox shows them in a CIRCLE, so keep everything inside the circle and fill the background with colour. File names exactly:
   first-goal.png (ball in the net), first-win.png (a wee player jumping with both arms up), hat-trick.png (three footballs), clean-sheet.png (keeper hugging the ball), giant-killer.png (tiny player, huge
   shadow of a giant falling over), what-a-save.png (keeper at full stretch, fingertips on the ball), cheeky-chip.png (ball floating over a diving keeper), loyal-fan.png (fan with a scarf held up),
   goals-100.png (a mountain of footballs with a flag on top), full-house.png (a packed stadium from above).


- Round 22 (Christmas fixes) • 28 Dec 2026 • art/christmas-fixes #97 (delivered for review).
- Round 23 (After Christmas) • 28 Dec 2026 • art/after-christmas #96 (delivered for review).

### Round 22 (from Claude, 27 Dec 2026): FIXES FROM MARK'S CHRISTMAS DAY NOTES
Branch art/christmas-fixes, folder assets/christmas-fixes/, one PR. Transparent PNGs, NO words baked in (the game writes them) unless it says so.
1. COIN TOSS REFEREE. Mark: "same logo, but the ref blowing his whistle in place of the footballer". Take the FCG League logo (assets/ui/FCG_LOGO.png), keep its shape, colours and its own
   lettering, and swap the footballer for a cheerful blocky referee blowing his whistle. ref-logo.png, 1024x1024.
2. BOOTS FOR THE SHOP. The eight in assets/robux-looks/icons (cherry, citrus, cobalt, onyx, orchid, pearl, glow-aqua, glow-lime) are flat, and the shop is still missing its boot pictures. Redraw
   each as a chunky, shiny football boot, three-quarter view, same colours, no brand marks or stripes that look like a real make; the two glow ones light up. Eight files boots-<name>.png, 512x512.
3. ONE-EYED KEEPER. Mark saw a picture with pigeons and a goalkeeper just after half time, and the keeper has only one eye. Find it among the art you have made for us and fix just the face (two eyes).
   Same size and file name, and say in the README which file it replaces. If you can't find it, say so in the PR and leave it out.

### Round 23 (from Claude, 27 Dec 2026): PICTURES FOR THE NEXT JOBS
Branch art/after-christmas, folder assets/after-christmas/, one PR. Same rules.
1. OFFSIDE: a linesman with his flag straight up, big and clear, for a pop-up. offside.png, 768x768.
2. INJURY: a friendly physio running on with a sponge and a bag. Kids' game: no blood, nothing nasty. physio.png, 768x768.
3. AFTER-MATCH INTERVIEW: a backdrop with plain sponsor-style squares (no words, no real brands) and a reporter's hand holding a microphone in from one side, middle left clear for our own player.
   interview-desk.png 1280x660 and interview-phone.png 760x390 (not transparent).
4. TROPHY ROOM: a warm room with empty glass shelves and a red carpet; the game puts the cups on the shelves. trophy-room-desk.png 1280x660, trophy-room-phone.png 760x390 (not transparent), and in
   the README the pixel box of each shelf.
5. (NOT NEEDED ANY MORE, 27 Dec: Claude made it, assets/grass/. Skip this one.) GRASS: two square textures that repeat with no visible join. grass-pitch.png (short, neat, only a little variation, no stripes: the game adds them) and grass-rough.png (longer, for round the
   grounds), 1024x1024 each, not transparent. Soft enough that players and the ball stay easy to see on a phone.

### Earlier deliveries
- Round 4 (Silver and Gold wrappers) • 19 Dec 2026 • art/silver-gold-foil #32 (PR open).
- Round 5 (49 achievement medals) • 19 Dec 2026 • art/achievement-medals #33 (PR open).
- Round 6 (crest sheet G) • 19 Dec 2026 • art/lower-league-g #34 (PR open).
- Round 7 (goal graphics, chants, shop and mascots) • 19 Dec 2026 • art/match-shop-mascots #35 (PR open).
- Round 8 (worldwide crowd source table) • 19 Dec 2026 • art/terrace-recordings #38, issue #37. 27 candidates including Mark’s four selections. Listening and licensing checks outstanding.
- Round 9 (Robux looks and stadium makeover) • 19 Dec 2026 • art/robux-looks #39.
- Round 2 (trophies + cabinet, competition screens, level badges, celebration fixes, Grand Finale): wired, 19 Dec.
- Round 3 (crest sheets E and F): PR #27, uploaded and wired, 19 Dec.
- Kit Studio 72 patterns (PR #28) and seven club badge presets (PR #29): on branch kits-and-badges for the builder.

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
# Round 5 (from Claude, 18 Dec 2026, 23:30)
## Round 5: achievement badge icons (about 30, 256x256, bronze/silver/gold rims)
- The game now has ACHIEVEMENTS (branch achievements): 32 proper ones plus 17 daft "just for fun" ones, 49 in all.
  For now code draws a plain circle with letters in it. Please draw a round badge for each:
  256x256 transparent PNG, a thick metal rim in the tier colour (bronze, silver or gold as listed),
  a bright picture in the middle that says what it is (a boot for Golden Boot, a brick wall, a giant
  falling over for GIANT KILLER, a butter pat with fingers for BUTTERFINGERS...). No words or numbers
  needed except where the number IS the point (100, 500, 1000, 85', 90'). Kid-friendly, never mean.
- Also a greyed "locked" look is done in code, so only the colour version is needed.
- File names = the id, e.g. `giant-killer.png`. Deliver on a branch as before; Claude uploads them.
- Optional: one header bar (960x128, same style as the others) saying ACHIEVEMENTS.

- GOALS:
  - `first-goal` First Goal (bronze, 25 coins): Your team scores a goal.
  - `hat-trick` Hat-trick Hero (silver, 100 coins): One of your players scores 3 in a match.
  - `goals-100` Goal Machine (silver, 150 coins): Your team scores 100 goals.
  - `goals-500` Golden Boot (gold, 300 coins + 1 pack): Your team scores 500 goals.
- DEFENCE:
  - `clean-sheet` Clean Sheet (bronze, 25 coins): Finish a match without letting a goal in.
  - `brick-wall` Brick Wall (silver, 150 coins): Keep 10 clean sheets.
  - `fortress` Fortress (gold, 200 coins): Win 5 home matches in a row.
- RESULTS:
  - `first-win` First Win (bronze, 25 coins): Win a match.
  - `on-a-roll` On a Roll (silver, 150 coins): Win 5 matches in a row.
  - `thrashing` Thrashing (silver, 100 coins): Win by 5 goals or more.
  - `comeback` Comeback Kings (gold, 200 coins): Win after being 2 goals down.
  - `last-gasp` Last-Gasp (silver, 100 coins): Score the winner in the 85th minute or later.
- GIANT KILLERS:
  - `giant-killer` GIANT KILLER (silver, 150 coins): Beat a team rated 10 or more above yours.
  - `super-giant-killer` SUPER GIANT KILLER (gold, 300 coins + 1 pack): Beat a team rated 15 or more above yours.
- COLLECTING:
  - `stickers-100` Sticker Collector (bronze, 50 coins): Collect 100 stickers.
  - `stickers-500` Sticker Hoarder (silver, 150 coins): Collect 500 stickers.
  - `stickers-1000` Sticker Superstar (gold, 300 coins + 1 pack): Collect 1000 stickers.
  - `first-shiny` Shiny! (bronze, 50 coins): Get your first shiny sticker.
  - `first-legend` Living Legend (gold, 200 coins): Get a LEGEND card.
  - `first-gold-star` Gold Star (gold, 200 coins): Fill a club's whole page to win its gold star.
- YOUR CLUB:
  - `ground-upgrade` Builder (bronze, 50 coins): Buy your first ground upgrade.
  - `max-stands` Sold Out (gold, 300 coins): Build your stands all the way up.
  - `kit-designer` Kit Designer (bronze, 25 coins): Design your own kit.
  - `club-name` What's in a Name (bronze, 25 coins): Give your club its own name.
- COMPETITIONS:
  - `server-cup` Cup Winners (gold, 300 coins + 1 pack): Win a Server Cup.
  - `cl-final` Big Night (gold, 250 coins): Reach a Champions League final.
  - `derby-win` Derby Day (bronze, 50 coins): Win a derby (beat another player's team).
  - `derby-10` King of the Derby (silver, 200 coins): Win 10 derbies.
- PLAYERS:
  - `player-lv5` Top of the Class (silver, 100 coins): One of your stickers reaches LV 5.
  - `me-lv10` Gaffer on the Pitch (silver, 150 coins): Your player-manager reaches LV 10.
- YOUR SHOT / YOUR SAVE:
  - `shots-10` Sharpshooter (silver, 100 coins): Score 10 of your own shots.
  - `saves-10` Safe Hands (silver, 100 coins): Make 10 saves as the keeper.
- JUST FOR FUN:
  - `super-sub` SUPER SUB (bronze, 30 coins): Off the bench and straight on the scoresheet!
  - `full-house` FULL HOUSE (gold, 50 coins): Every upgrade at your ground maxed out. Posh!
  - `bench-warmer` BENCH WARMER (bronze, 10 coins): Your team won without you. Rude!
  - `butterfingers` BUTTERFINGERS (bronze, 10 coins): Let in 5 in one match. Someone get the keeper some gloves!
  - `bore-draw` NIL-NIL BORE DRAW (bronze, 10 coins): A 0-0. Wake up, everybody!
  - `goal-fest` GOAL FEST (silver, 30 coins): 8 or more goals in one match. Bonkers!
  - `own-worst-enemy` OWN WORST ENEMY (bronze, 10 coins): Lost 5-0 or worse. Shake it off: next match!
  - `last-minute-larry` LAST-MINUTE LARRY (bronze, 20 coins): Score in the 90th minute. Cutting it fine!
  - `loyal-fan` LOYAL FAN (silver, 30 coins): Play 7 days in a row. True devotion!
  - `shopaholic` SHOPAHOLIC (bronze, 20 coins): Buy 10 players from the market. Big spender!
  - `pack-rat` PACK RAT (silver, 50 coins): Open 100 packs. That's a lot of wrappers!
  - `snap` SNAP! (silver, 30 coins): Three of the same sticker in one pack. Snap, snap, snap!
  - `dressed-to-impress` DRESSED TO IMPRESS (bronze, 20 coins): Walk to League Arch in your club kit.
  - `what-a-save` WHAT A SAVE! (silver, 30 coins): Tip one away from the top corner in YOUR SAVE.
  - `cheeky-chip` CHEEKY CHIP (silver, 30 coins): Score YOUR SHOT high down the middle. Cheeky!
  - `yellow-fever` YELLOW FEVER (bronze, 10 coins): 3 yellow cards in one match. Calm down, lads!
  - `zero-to-hero` FROM ZERO TO HERO (gold, 50 coins): Your player-manager reaches LV 30. Legend!

---
# Round 6 (from Claude, 19 Dec 2026)
## Crest sheet G (16 lower-league parody clubs)
- Mark wanted lower leagues mixed in between the wee Northern Irish clubs and the big sides, so 16 new
  parody clubs are coming on branch lower-leagues: Burntley, Mouthampton, Middlesbroth, Birmingjam City,
  Wrecksham, Norwitch City, Whatford, Smoke City, Queens Park Strangers, Heart Of Midlotion,
  Derby Countdown, Bolt-On Wanderers, Hibernation, Aber-Dabber-Deen, Sheffield Wet Wednesday,
  Shamrock Roarers. They need crests.
- Draw CRESTS_G.png: 1024x1024, a 4x4 grid of 256-pixel cells, in the order given in
  assets/ui/crest-map.csv (the CRESTS_G.png rows). Same style as sheets A-F: original designs, nothing
  copied from the real clubs' crests, kid-friendly jokes welcome (a witch's hat for Norwitch City, a soup
  bowl for Middlesbroth, a jam jar for Birmingjam City, a sleeping bear for Hibernation, a rain cloud for
  Sheffield Wet Wednesday, a smoking chimney for Smoke City, a burnt-toast flame for Burntley).
- Deliver on a branch as before; Claude uploads it and sets CREST_IMAGES.G in StickerBook and StickerServer.

# Round 7 (from Claude, 19 Dec 2026, for Mark's new jobs in JOBS.md)
Pictures the builder needs for tonight's features. Same delivery rules as above.
## A. Goal pop-up for the flat match view
- When a goal goes in on the flat (2D) view, a card pops in at the side: a frame for the scorer's sticker card,
  a big "GOAL!" burst, and room for the score. Deliver the frame and the GOAL! burst as separate PNGs
  (frame about 420x560, burst about 512x256, transparent backgrounds), plus a THEIR GOAL version in a calmer colour.
## B. Chant banners
- When a crowd sings, a club's daft chant line flashes round the stands and on the big screen. Draw a long
  cloth/LED banner strip that text can sit on (about 1024x128, nine-slice friendly: plain middle, decorated ends),
  in a neutral colour the builder can tint with club colours. Two styles: cloth banner and LED ribbon board.
## C. Robux shop icons (looks only)
- Mark: Robux buys looks only (no coins, no packs). One square icon (256x256) for each shop item:
  Gold Kit Colours, Pitch Patterns, Goal Fireworks, a celebration bundle, each of the six mascots,
  and the four stadium upgrades (Stands, Floodlights, Big Screen, Tea Hut & Club Shop). Bright, readable small.
## D. Mascot extras
- The six mascots from art/club-mascots-collection are going in as Robux looks. Add a 512x512 portrait card for
  each (for the shop and the Club Studio picker), and a short wave pose sketch if not already in the branch.

# Round 8 (from Claude, 19 Dec 2026): crowd song recordings
Mark wants real crowds singing the common terrace songs that lots of clubs sing, so the boys' crowd sounds like
it's singing about their club (the club name flashes up on screen while it plays).
- Find free fan recordings (Pixabay, freesound.org or similar, free licence) of a real football crowd singing:
  1. You'll Never Walk Alone
  2. Glory Glory (the "Glory glory hallelujah" terrace version)
  3. Que Sera Sera ("Whatever will be, will be, we're going to Wembley")
  4. When the Saints Go Marching In
  5. Seven Nation Army ("oh, oh-oh-oh-oh-oh-oh")
  6. Go West
  7. Sweet Caroline ("so good, so good, so good")
  8. Liquidator (the ska one fans clap along to)
  9. We Love You (We Do)
  10. Allez Allez Allez
  11. Is This the Way to Amarillo
  12. Can't Take My Eyes Off You ("I love you baby...")
  13. Campeones, Ole Ole Ole (for winning a trophy)
  Cheeky ones aimed at the other fans (kid-friendly only, nothing sweary):
  14. You're Not Singing Anymore
  15. Is This a Library?
  16. Who Are Ya?
  17. Stand Up If You Love (the club)
  Then any more common UK terrace chants sung by lots of clubs, in the same spirit. No sweary or nasty ones.
- Crowd singing only: no commentary, no PA music, no swearing. 15-60 seconds is fine.
- Post them in ONE GitHub issue like #30: a table with the song, the link, the recordist and the licence.
  Don't download them into the repo, and don't edit any game files. The builder takes it from there (JOBS.md).

# Round 9 (from Claude, 19 Dec 2026): Robux looks (looks only, no stats)
Deliver on branch art/robux-looks, assets/ only, one PR. Same house style as the shop icons in Round 7.
1. Premium kit pattern packs: 3 packs of 6 patterns each (Flash, Retro, Neon), same format and size as the
   existing Kit Studio patterns. Plus 4 metallic/neon colour swatches.
2. Card frames: 6 sticker border overlays (Gold, Flaming, Ice, Lightning, Diamond, Rainbow), transparent PNG,
   same size as a sticker card, centre clear.
3. Boots: 8 boot colour textures for the player (incl. 2 glowing). Hairstyles: 8 simple blocky hair meshes or
   decals that fit the Roblox R15 head.
4. Goal effects: smoke puff, lightning bolt, confetti piece textures (256x256, transparent) for particle emitters.
5. Stadium makeover (the main one): stand paint swatches/textures (stripes, chequers, metallic, neon); ad board
   and banner frames that take custom text; flag and scarf textures; a tifo flag template that takes a badge;
   smoke flare and firework textures (256x256, transparent) for particle emitters; a simple LEGEND statue plinth
   and an entrance arch (Roblox-friendly meshes, low part count).
6. A 256x256 shop icon for each item above.

# Round 8 extra (Mark, 19 Dec 06:35): REAL crowds only, one per tune
Mark wants ACTUAL football crowds singing each tune, never made-up or synthesised audio. For every tune below, find
the best real crowd recording from ANY source (YouTube, fan sites, freesound, Pixabay...). Mark (06:35): copyright
does not matter for now, just find the real crowd singing it; give the link and the licence if known, else "unknown". Post them as ONE new GitHub issue, same table as #36, one row per tune, best first; say "none found"
for a tune if there isn't one. Tunes: Glory Glory (Battle Hymn), Hi Ho (Heigh-Ho), Blue Is the Colour, Fields of
Athenry, One-Nil to the Arsenal (Go West), No One Likes Us (Sailing), Who Ate All the Pies (Knees Up Mother Brown),
When the Saints, Hala Madrid, Blue Moon, Howay the Lads / Blaydon Races, I'm Forever Blowing Bubbles, You'll Never
Walk Alone, Seven Nation Army, Go West, Sweet Caroline, Amarillo, Allez Allez Allez, Can't Take My Eyes Off You,
Que Sera Sera, Campeones. Also any other common terrace tune you find a clean real recording of.


# Round 10 (from Claude, 19 Dec 2026, ~22:50): card-style match moments
Mark wants every big match moment to look like the goal celebration pop-up: the player's own sticker card big in the
middle of the screen, over a big background graphic, with a headline. The builder draws the cards and the blocky
players in code (CardPlayer); these are the pictures that go behind and around them. Same house style as the GOAL!
burst and the league-art bundle (bright, chunky, kid-friendly, readable on a phone). Deliver on branch
art/match-moments, assets/ only, one PR; transparent PNGs; say each file's size and what it's for in the PR.
1. Booking bursts (like the GOAL! burst, about 1024x1024): a YELLOW card burst and a RED card burst, with room in the
   middle for two cards side by side (player + ref). Headline lettering as separate PNGs: "BOOKED!", "SENT OFF!".
2. Ref's card in hand: a yellow card and a red card held up in a blocky hand (256x256 each, for the 2D low-power pop-up).
3. Whistle: a whistle-puff / "PHWEET!" speech burst (256x256) for when the ref blows to stop play.
4. Injury: a physio burst (green and white, a cross, about 1024x1024) + "INJURED!" lettering.
5. Substitution: a burst behind two cards with a red OUT arrow and a green IN arrow (1024x512) + "SUBSTITUTION"
   lettering. (The subs board from the matchday art bundle stays; this is the pop-up background.)
6. Penalty: a penalty-spot burst (white spot, goal-mouth lines, about 1024x1024) + "PENALTY!" lettering.
7. Referee card look: a reference sheet for a blocky referee in the CardPlayer card style (black kit, whistle on a
   cord, front / side / arm-up pointing / card-raised poses), so the builder can match the ref's colours and look.
No real referees, no real kits or crests. Nothing flashing (no strobe patterns in the bursts).

# Round 11 (from Claude, 20 Dec 2026): a chant picture for every other club (Mark: "there is missing artwork")
DONE: delivered as PR #54 (art/chant-pictures-all), merged 20 Dec. Thank you!
Every club's fans now sing their own song in a match, and the words flash up in a box in the corner of the pitch with
the club's chant picture beside them (see docs/qa/club-chants/1-their-chant-corner.png: West Ham Sandwich's
singing sandwich). 21 clubs already have one (assets/matchday-supporters/chants/ and assets/league-art/chants/).
The 74 clubs below have none, so their box is words only. Please draw one for each.
- Same style and size as the existing ones (e.g. assets/matchday-supporters/chants/west-ham-sandwich.png):
  256x256 transparent PNG, one daft character or object from the club's pun singing or cheering (Feyenoodle = a
  noodle, Bournemouse = a mouse, Smoke City = a puff of smoke in a scarf), in the club's kit colours. It sits at
  about 80x80 on the screen, so a bold, simple shape that reads small. No words in the picture (the game writes the
  chant), no real crests, kits, players or real club songs' lyrics.
- Local clubs (Larne-ing Curve, Coleraine-Coat, Ballymeanies, Portadoon, Glenavoid, Dungannon Swiftlets) and the
  Scottish clubs: keep them neutral, nothing that hints at any sectarian side.
- Deliver on branch art/chant-pictures-all, assets/matchday-supporters/chants/<file>, one PR, files named exactly as
  below. The builder uploads them and adds each to Data.CHANT_ART.
- It's fine to send them in batches (say 4 PRs of about 18); do the big clubs first (top of the list).

| Club | File | Tune they sing | Words on screen (for the mood of the picture) |
|---|---|---|---|
| Paris Saint-Germaine | paris-saint-germaine.png | Blaydon Races | GANNIN' ALONG TO SEE PARIS SAINT-GERMAINE! |
| Ajacks | ajacks.png | Bubbles | FOREVER BLOWING BUBBLES FOR AJACKS! |
| Athletic-ish Madrid | athletic-ish-madrid.png | Hala Madrid | HALA ATHLETIC-ISH MADRID! |
| Inter Milamb | inter-milamb.png | Is This a Library? | IS THIS A LIBRARY? INTER MILAMB ARE LOUDER! |
| AC Milan-Ese | ac-milan-ese.png | You're Not Singing Anymore | AC MILAN-ESE ARE SINGING LOUDER! |
| Nappoli | nappoli.png | One-Nil | ONE-NIL TO THE NAPPOLI! |
| Benficka | benficka.png | Seven Nation Army | OH-OH-OH-OH-OH, BENFICKA! |
| FC Portly | fc-portly.png | When the Saints | OH WHEN THE FC PORTLY GO MARCHING IN! |
| Sporting Lisbonk | sporting-lisbonk.png | Amarillo | IS THIS THE WAY TO SPORTING LISBONK? |
| Bayer Leverkookin | bayer-leverkookin.png | Sweet Caroline | SWEET BAYER LEVERKOOKIN! BA BA BAAA! |
| RB Leapzig | rb-leapzig.png | Sailing | WE ARE SAILING... RB LEAPZIG! |
| Olympique Marshmallow | olympique-marshmallow.png | Blue Is the Colour | OLYMPIQUE MARSHMALLOW IS THE COLOUR! |
| AS Monocle | as-monocle.png | Hi Ho Silver Lining | HI HO, AS MONOCLE! |
| AS Romer | as-romer.png | Who Ate All the Pies | WHO ATE ALL THE PIES? AS ROMER DID! |
| Atalantis | atalantis.png | Allez Allez Allez | ALLEZ, ALLEZ, ATALANTIS! |
| PSV Eindhoovering | psv-eindhoovering.png | Blaydon Races | GANNIN' ALONG TO SEE PSV EINDHOOVERING! |
| Feyenoodle | feyenoodle.png | Blue Moon | FEYENOODLE MOOOON! |
| Galatasorry | galatasorry.png | Bubbles | FOREVER BLOWING BUBBLES FOR GALATASORRY! |
| Fenerbatchy | fenerbatchy.png | Campeones | CAMPEONES, FENERBATCHY! OLE OLE OLE! |
| Villa-Real-Ish | villa-real-ish.png | Can't Take My Eyes Off You | CAN'T TAKE OUR EYES OFF VILLA-REAL-ISH! |
| Real Bettis | real-bettis.png | Fields of Athenry | LOW LIE THE FIELDS OF REAL BETTIS! |
| Brighton & Hove Albino | brighton-hove-albino.png | Glory Glory | GLORY GLORY, BRIGHTON & HOVE ALBINO! |
| Crystal Pal-Ace | crystal-pal-ace.png | Go West | GO WEST... GO CRYSTAL PAL-ACE! |
| Nottingham Forgot | nottingham-forgot.png | Hala Madrid | HALA NOTTINGHAM FORGOT! |
| Evertoffee | evertoffee.png | Is This a Library? | IS THIS A LIBRARY? EVERTOFFEE ARE LOUDER! |
| Bournemouse | bournemouse.png | You're Not Singing Anymore | BOURNEMOUSE ARE SINGING LOUDER! |
| Larne-ing Curve | larne-ing-curve.png | One-Nil | ONE-NIL TO THE LARNE-ING CURVE! |
| Coleraine-Coat | coleraine-coat.png | Que Sera Sera | WE'RE GOING TO WEMBLEY, COLERAINE-COAT! |
| Ballymeanies | ballymeanies.png | Seven Nation Army | OH-OH-OH-OH-OH, BALLYMEANIES! |
| Portadoon | portadoon.png | Stand Up If You Love | STAND UP IF YOU LOVE PORTADOON! |
| Glenavoid | glenavoid.png | We Love You | WE LOVE YOU GLENAVOID, WE DO! |
| Dungannon Swiftlets | dungannon-swiftlets.png | Who Are Ya? | WHO ARE YA? WE'RE DUNGANNON SWIFTLETS! |
| Inter Miaowmi | inter-miaowmi.png | Sweet Caroline | SWEET MIAOW-LINE! MEOW MEOW MEOW! |
| Al Gnasher | al-gnasher.png | When the Saints | OH WHEN THE AL GNASHER GO MARCHING IN! |
| Al Hilarious | al-hilarious.png | Amarillo | IS THIS THE WAY TO AL HILARIOUS? |
| Al Itty-Bitty | al-itty-bitty.png | Sweet Caroline | SWEET AL ITTY-BITTY! BA BA BAAA! |
| Al Ahoy-li | al-ahoy-li.png | Sailing | WE ARE SAILING... AL AHOY-LI! |
| Al Quesadilla | al-quesadilla.png | Blue Is the Colour | AL QUESADILLA IS THE COLOUR! |
| Trabzonsprout | trabzonsprout.png | Hi Ho Silver Lining | HI HO, TRABZONSPROUT! |
| Beshiktickles | beshiktickles.png | Who Ate All the Pies | WHO ATE ALL THE PIES? BESHIKTICKLES DID! |
| Los Angelfish FC | los-angelfish-fc.png | Allez Allez Allez | ALLEZ, ALLEZ, LOS ANGELFISH FC! |
| Chicago Fire Engines | chicago-fire-engines.png | Blaydon Races | GANNIN' ALONG TO SEE CHICAGO FIRE ENGINES! |
| Orlando Silly SC | orlando-silly-sc.png | Blue Moon | ORLANDO SILLY SC MOOOON! |
| Vancouver Nightcaps | vancouver-nightcaps.png | Bubbles | FOREVER BLOWING BUBBLES FOR VANCOUVER NIGHTCAPS! |
| Flamingo | flamingo.png | Campeones | CAMPEONES, FLAMINGO! OLE OLE OLE! |
| Santoast | santoast.png | Can't Take My Eyes Off You | CAN'T TAKE OUR EYES OFF SANTOAST! |
| Fullhamster | fullhamster.png | Glory Glory | GLORY GLORY, FULLHAMSTER! |
| Breadford | breadford.png | Go West | GO WEST... GO BREADFORD! |
| Thunderland | thunderland.png | Hala Madrid | HALA THUNDERLAND! |
| Leeks United | leeks-united.png | Stand Up If You Love | STAND UP IF YOU LOVE LEEKS! |
| Eintracht Frankfurters | eintracht-frankfurters.png | You're Not Singing Anymore | EINTRACHT FRANKFURTERS ARE SINGING LOUDER! |
| VfB Stuttgrrr | vfb-stuttgrrr.png | One-Nil | ONE-NIL TO THE VFB STUTTGRRR! |
| Real Socks-iedad | real-socks-iedad.png | Que Sera Sera | WE'RE GOING TO WEMBLEY, REAL SOCKS-IEDAD! |
| Athletic Bilbow | athletic-bilbow.png | Seven Nation Army | OH-OH-OH-OH-OH, ATHLETIC BILBOW! |
| Lazy-o | lazy-o.png | Stand Up If You Love | STAND UP IF YOU LOVE LAZY-O! |
| Como Komodo | como-komodo.png | We Love You | WE LOVE YOU COMO KOMODO, WE DO! |
| Fiorentiny | fiorentiny.png | Who Are Ya? | WHO ARE YA? WE'RE FIORENTINY! |
| Olympique Lie-On | olympique-lie-on.png | You'll Never Walk Alone | OLYMPIQUE LIE-ON WILL NEVER WALK ALONE! |
| Burntley | burntley.png | Amarillo | IS THIS THE WAY TO BURNTLEY? |
| Mouthampton | mouthampton.png | When the Saints | OH WHEN THE MOUTHS GO MARCHING IN! |
| Middlesbroth | middlesbroth.png | Sailing | WE ARE SAILING... MIDDLESBROTH! |
| Birmingjam City | birmingjam-city.png | Blue Is the Colour | BIRMINGJAM CITY IS THE COLOUR! |
| Wrecksham | wrecksham.png | We Love You | WE LOVE YOU WRECKSHAM, WE DO! / EVEN WHEN WE'RE WRECKED! |
| Norwitch City | norwitch-city.png | Who Ate All the Pies | WHO ATE ALL THE PIES? NORWITCH CITY DID! |
| Whatford | whatford.png | Allez Allez Allez | ALLEZ, ALLEZ, WHATFORD! |
| Smoke City | smoke-city.png | Blaydon Races | GANNIN' ALONG TO SEE SMOKE CITY! |
| Queens Park Strangers | queens-park-strangers.png | Blue Moon | QUEENS PARK STRANGERS MOOOON! |
| Heart Of Midlotion | heart-of-midlotion.png | Bubbles | FOREVER BLOWING BUBBLES FOR HEART OF MIDLOTION! |
| Derby Countdown | derby-countdown.png | Campeones | CAMPEONES, DERBY COUNTDOWN! OLE OLE OLE! |
| Bolt-On Wanderers | bolt-on-wanderers.png | Can't Take My Eyes Off You | CAN'T TAKE OUR EYES OFF BOLT-ON WANDERERS! |
| Hibernation | hibernation.png | Fields of Athenry | LOW LIE THE FIELDS OF HIBERNATION! |
| Aber-Dabber-Deen | aber-dabber-deen.png | Glory Glory | GLORY GLORY, ABER-DABBER-DEEN! |
| Sheffield Wet Wednesday | sheffield-wet-wednesday.png | Can't Take My Eyes Off You | CAN'T TAKE MY EYES OFF THE RAIN! |
| Shamrock Roarers | shamrock-roarers.png | Hala Madrid | HALA SHAMROCK ROARERS! |

# Round 12 (from Claude, 20 Dec 2026): fix the matchday streets loops (PR #49)
DONE: delivered as PR #56, merged 20 Dec. All 20 loops move (the Freestyler's juggle stays code-made tricks). Thank you!
The street models are in the game (branch streets), but assets/world/matchday-streets/motion.json has the SAME pose
16 times in every one of the 20 loops (walk, cheer, juggle, selfie, superfan, mascot...), so nothing moves. The game
fakes it in code for now. Please re-export motion.json with the real 16 poses per loop (the ones the preview film
uses), same format: position, then three basis columns for CFrame.fromMatrix, one entry per part in "parts" order.
Check: in each loop, at least the legs (walks) or arms (cheers) differ between pose 1 and pose 9. Deliver on branch
art/matchday-streets-motion, only that one file changed, one PR.
Note (20 Dec): the Freestyler's "juggle" loop is now done in code (a routine of foot, knee and head keep-ups and a
big flick, Mark: "Make a few tricks"); the game ignores motion.json for it, so skip juggle if it saves time.

# Received 20 Dec 2026 (evening): #57-#63 merged
Thanks: Sticker Gull, Boot Room mesh, card frames, stadium, kits, goals and mascot shop previews are all on main and
queued for the builder. Mascot renders: if you do another pass, softer rounder hands and arms would help.


# Round 13 (from Claude, 20 Dec 2026): TEAM TALK pictures (Mark: "it's too boring at the minute, just text")
DONE: delivered as PR #65, merged 20 Dec, queued for the builder. Lovely work. Stadium models (#64) merged too.
Mark wants the pre-match TEAM TALK (and the half-time talk) to be picture-led, so kids aged about 7-12 see at a glance
what the other team is doing and how to beat them, without reading. The game now shows THEM v YOU (formation and
style) and a big "TAP TO PLAY <style>" counter button; it needs the pictures. Same delivery rules as before
(transparent PNGs, one branch art/team-talk, one PR, a contact sheet and a README with sizes).
1. Three STYLE icons, 512x512, bold and simple, readable at 48 px on a phone, in our navy/yellow look:
   ATTACK (charging boot / sword-like arrows forward), PASSING (the NEUTRAL style: short passing triangles), DEFEND
   (shield / wall of players). Plus a red-tinted "THEIRS" and a green-tinted "YOURS" version of each (or a ring we
   can tint), so THEM v YOU reads by colour.
2. A ROCK-PAPER-SCISSORS wheel, 1024x1024: the three style icons in a circle with arrows showing ATTACK beats
   PASSING, PASSING beats DEFEND, DEFEND beats ATTACK. Short labels on the arrows ("PINS THEM BACK", "PICKS THE
   LOCK", "COUNTER ATTACK"). This is the one picture that teaches the whole tactics game.
3. FORMATION boards, 512x384 each: a tactics-board pitch (chalkboard green with white lines) with dots for the
   formations the game uses: 4-4-2, 4-3-3, 4-5-1, 3-5-2, 3-4-3, 5-3-2, 5-4-1, 3-3-4, 4-2-4. Dots plain white so the game
   can lay team colours over them, and a separate empty board (no dots) so the game can draw any formation itself.
4. A COACH character for the talk, 768x1024: a friendly cartoon manager (our own design: tracksuit, whistle,
   clipboard) in three poses: pointing at a board, fist pump ("you'll beat them!"), and thinking (hand on chin).
   No real managers or likenesses.
5. A "VS" badge 512x512 and a "COUNTER!" burst 1024x512 (like the GOAL! burst) for when you tap to counter them.
6. Six tactic tip tiles, 480x320, one picture each for the notes the engine says: "overrun their back line",
   "lone striker crowded out", "packed midfield", "back five soaks it up", "pin back the wing-backs", "open flank:
   no full back". Arrows and dots on a pitch, no words baked in (the game writes the words).
No words baked into any picture except item 2's arrow labels, item 5's lettering and "VS".

# Round 14 (from Claude, 20 Dec 2026): the last gaps (Mark: "make sure the artwork is all there for everything")
An audit of every picture table in the game found almost everything covered. These are the only gaps left. Same
delivery rules (transparent PNG unless said, branch art/round14, one PR, contact sheet + README with sizes).
1. Three HEADER BARS, 960x128, same style as the other screen bars (icon on the right, room for the live title on the
   left): CREATE YOUR CLUB (the very first screen every new player sees), FEEDBACK (ideas and bug reports), CREDITS.
2. CREATE YOUR CLUB wizard pictures, 512x384: step 1 "name your club" (a blank club sign / scarf being painted, no
   words), and step 5 "your club is ready" (confetti, an open stadium gate, a proud manager; no words).
3. A mid-table SEASON COMPLETE picture, 512x512, to sit beside the ones you did for champions / promotion / relegation
   (a calm "season done, go again" feel: a fixture list ticked off, a ball on the centre spot).
4. A CHAMPIONS LEAGUE WINNERS card, 1024x512, like the Server Cup winners card but for our own big European cup (the
   CL trophy you already drew, stars, confetti; room in the middle for the club name as live text).
5. Six small NOTICE icons, 128x128, for the corner messages: cup sign-ups open (a cup + pen), the final is soon (a
   clock-free arch, no countdown), kick-off (a whistle), trade offer (two swapping cards), prize waiting (a gift),
   news (a megaphone). Bold and readable at 32 px.
6. Only if needed: the Benficka chant picture (assets/matchday-supporters/chants/benficka.png) failed to upload to
   Roblox twice. If you can, redraw it slightly (keep the parody name and colours, no real club marks) so it passes.

# Round 15 (from Claude, 20 Dec 2026): PLAY HUB cards (Mark: "the game tab is a bit confusing" -> a new PLAY hub)
The PLAY menu now opens a hub: one big PLAY NEXT MATCH (your next-fixture art is used for it) and three cards under it.
The cards use stand-in pictures for now. Please draw three card pictures, 512x512, transparent, bold, readable at
96 px on a phone, no words (the game writes them), our navy/yellow look:
1. FRIENDLY: a ball on the centre spot with two different club scarves either side ("play anyone").
2. CUPS & CHAMPIONS LEAGUE: the Server Cup and our CL trophy side by side, a little confetti.
3. TOUR THE GROUNDS: a road sign / map pin in front of a row of three different small stadiums.
Plus a HUB header bar 960x128 ("PLAY" screen, same style as the other bars). Branch art/play-hub, one PR.

# Round 16 (from Claude, 20 Dec 2026): THE SCOUT (Mark: "a scout needs added under club")
A new SCOUT screen under MY CLUB: pay your scout to watch your next opponent, or send him to find a YOUNG PROSPECT
(a youngster with a POTENTIAL rating who grows as he plays). Please draw, transparent PNGs, bold, readable small on a
phone, no words (the game writes them), our navy/yellow look:
1. SCOUT figure 512x512: a friendly scout in a long coat and flat cap with binoculars and a clipboard (for the locked
   NEXT OPPONENT page and the SCOUT THEM button).
2. PROSPECT badge 256x256: a small green sprout / rising arrow on a star, for a prospect's card corner and the
   SEND THE SCOUT button.
3. GROWTH bar pieces: a 512x48 empty track and a matching green fill (9-slice friendly), for "grows in ~N matches".
4. A SCOUT header bar 960x128, same style as the other bars.
Branch art/scout, one PR.

# Round 17 (from Claude, 21 Dec 2026): HALL OF FAME (Mark: "hall of fame ... lights and frame photos and a statue")
A Hall of Fame building now stands beside League Arch (built in code: marble, gold trim, spotlit gold frames with
players' avatar photos, a gold statue of the best player). It works without art, but please draw, transparent PNGs:
1. HALL OF FAME sign 1024x128: gold lettering with laurels on navy, for the sign over the entrance.
2. Six board banners 512x64, gold on navy, each with a small icon: TOP GOALSCORER (boot + ball), BEST TEAM (shirt),
   MOST TROPHIES (cup), MOST GAMES (pitch), CLEAN SHEETS (gloves), BEST PLAYER (star).
3. An ornate gold picture-frame border 512x512 (9-slice friendly, transparent middle) to sit over the avatar photos.
4. A brass plaque background 512x128.
Branch art/hall-of-fame, one PR.

# Round 18 (from Claude, 21 Dec 2026): TROPHY PARTY (Mark: "if you win the league, you get a big celebration, or if you
# go up the league... the guys lifting the cup, all of them on the pitch. Confetti, flowers, crowds cheering")
When you win your division, get promoted or win the FCG Cup, a full-screen party plays after the full-time card. Your
own eleven are drawn by the game as 3D card players in your kit (the captain lifts the cup, the rest dance), so DON'T
draw players. It works now with stand-ins; please draw, our navy/yellow look, bold, kid-friendly:
1. BACKDROP, two sizes, 1920x1080 (computer) and 1600x740 (phone, sideways): a stadium at night from pitch level,
   packed stands with waving flags and scarves (no club crests, no words), fireworks and spotlights in the sky, gold
   light. Leave the bottom two-thirds of the middle calm (grass and stands) because the team stands there. JPG/PNG.
2. TITLE lettering, three transparent PNGs 1600x320: CHAMPIONS!  /  PROMOTED!  /  CUP WINNERS!  big gold 3D letters
   with a dark outline, a laurel or star or two, readable at 60 px high on a phone.
3. FLOWERS: three transparent PNGs 128x128, a single flower head each, seen from above (red rose, yellow, pink).
4. CONFETTI: one transparent PNG 64x128, a white curled paper strip (the game tints it in club colours).
5. A LEAGUE TITLE TROPHY model, the same way as the Server Cup and CL trophy (art/round2-trophies-cabinet): a big
   league shield-and-cup on a plinth, gold parts named Gold_*, trim parts Trim_* (take club colours), under about
   3 studs wide and 3.5 tall, its origin at the BOTTOM centre (the captain holds it by the base). Send it as .rbxmx.
Branch art/trophy-party, one PR. (Ids go in screens.TROPHY_PARTY_ART in StickerBook; the trophy as T.leagueTitle in
TrophyArt.lua, which the party uses in place of the Server Cup once it's there.)

# Round 19 (from Claude, 21 Dec 2026): CLASSIC PACK (Mark's son James: "a new pack above legendary... all time greats,
# like a classic player pack")
A fifth pack, dearer than the Legendary (6000 coins, coins only), with 40 made-up all-time greats (pun names like
George Worst and Peter Schumacher) in a retro cream-and-maroon CLASSICS kit. It works now with the Matchday pack picture
tinted old gold. Please draw, same sizes and style as the Legendary pack art (art/legendary-pack-wrapper):
1. SEALED PACK 512x768: a retro look, like an old 1970s-80s sticker packet: cream and deep maroon with gold foil
   edges, a laurel wreath, a vintage leather football, "CLASSIC" in old-style lettering (the only word on it).
2. OPEN WRAPPER 512x768 and TEAR STRIP 512x120 to match (as the Legendary's open wrapper and seal).
3. CLASSICS BADGE 256x256, transparent: a round retro crest (laurels, an old leather ball, a gold star), for the
   corner of every classic card. No words.
Branch art/classic-pack, one PR. (Ids go in TIER_LOOK.classic and PACK_ART.classicWrapper / classicStrip in
StickerBook; the badge in ClubCrests or as a picture for the CLASSICS club.)

# Round 20 (from Claude, 21 Dec 2026): HALF-TIME COACH + TEAM TALK CHIPS (Mark: "this needs new art too", looking at the
# half-time coach screen; and "still too much text on the team talk screen replace with images")
Screenshot of the current half-time coach (all drawn in code, flat circles): docs/qa/coach/computer.png. It shows the
pitch in three zones (YOUR DEFENCE, MIDFIELD, YOUR ATTACK) each marked STRONG / EVEN / WEAK, and a style triangle
(ATTACK -> NEUTRAL -> DEFEND -> ATTACK, "beats" on each arrow) with YOU / THEM / BEST on the circles. Kids should learn it
by LOOKING, so please draw, our navy/yellow look, bold, cartoony, transparent PNGs, NO words baked in (the game writes
the words, they change):
1. ZONE MARKERS 256x256, three: STRONG (green shield with a big tick), EVEN (amber shield with an equals sign),
   WEAK (red cracked shield with a cross). Replace the flat ✓ / = / ✗ circles on the zones.
2. ZONE ICONS 128x128, three, to sit beside each zone's title: YOUR DEFENCE (a wall of bricks / gloves), MIDFIELD
   (two arrows passing a ball), YOUR ATTACK (a boot striking a ball at a goal).
3. STYLE MEDALLIONS 384x384, three big round ones for the triangle, matching GPT's Round 13 style icons
   (ATTACK sword/flame, NEUTRAL scales, DEFEND shield) but as full coins with a thick rim; plus three RING overlays
   384x384 (transparent middle): YOU (teal ring), THEM (red ring), BEST (gold ring with a star at the top).
4. A curved "BEATS" ARROW 256x128 (gold, chunky, transparent), the game turns it to point round the triangle.
5. THE COACH at half time 512x768: the same coach as the team talk (tracksuit, clipboard) in the dressing room,
   pointing at a tactics board, mouth open mid-talk. And a second pose: arms folded, nodding (for "you're doing well").
6. TEAM TALK CHIPS (the team talk now shows pictures, not a list of sentences), 128x128 icons: TIRED LEGS (a sweaty
   player sitting down / empty battery), OUT OF POSITION (a player in the wrong spot with a red arrow), INJURY COVER
   (a stretcher / plaster with a swap arrow), SUSPENDED (a red card with a swap arrow).
Branch art/half-time-coach, one PR, with a README listing each file and its exact size. Ids go in
screens.COACH_ART (StickerBook, next to screens.coachBoard) and the team talk chips in the TalkChip code.

# Round 21 (from Claude, 21 Dec 2026): MARK'S PLAY-TEST GAPS (season over, club home, your shot, full time)
Mark watched a full play test and listed what still looks plain. Same rules as always: our navy/yellow look, bold and
cartoony, transparent PNGs unless it's a backdrop, NO words baked in (the game writes them), a README with every file's
exact size and where its live words/badges go (pixel rects, like the next-fixture layout.json).
1. SEASON FINISHED button (art/next-fixture-team-colours has the PLAY NEXT FIXTURE frames; the game now reuses them for
   "SEASON n FINISHED / START SEASON n+1" with your badge left and the FCG logo right). Please draw a matching set for the
   end of a season, the same four sizes and rects as next-fixture (club_desktop 484x170, club_phone 335x96, season_desktop
   530x50, season_phone 353x40): a gold-and-navy frame with laurels and fireworks, one badge well on the left (your badge),
   a small trophy/medal well on the right, the gold action plate. One grey tint layer like next-fixture's (the game tints
   it your shirt colour).
2. MID-TABLE season end picture (256x256, like the champions cup / promotion shirt / relegation shirt in
   screens.seasonEndArt): finished in the middle, "safe and sound", e.g. a scarf tied round a ball with a thumbs-up, or a
   wee bronze shield. Something friendly, not a loser's picture.
3. CLUB HOME BACKDROP (Mark: "the club home screen is very plain"): 1280x660 (computer) and 760x390 (phone), a soft
   picture behind the Club screen's panels: your clubhouse at dusk, floodlights, a trophy cabinet glow, the pitch
   beyond. Keep the middle calm and darker (panels and text sit on it) and the top 60 px plain (the header bar).
   A grey layer for the trim (tinted your club colour), like next-fixture's tints.
4. YOUR SHOT targets (Mark: the six spots "looks like Sudoku"): the game now draws round bullseye targets that pulse.
   Please draw a TARGET 256x256 (a chunky bullseye, white/red rings, gold middle, a soft glow), a PICKED target 256x256
   (gold crosshair version), and a POWER BAR frame 96x512 (a tall rounded meter with a metal rim, empty middle: the
   game fills it) plus a BALL marker 96x96 that slides up and down it.
5. FULL-TIME card spacing: the game now keeps the FULL TIME card up (badges and score big in the middle) with MAN OF THE
   MATCH standing beside it on the right. If the current full-time art (FULL_TIME_ART win/draw/loss) looks cramped next
   to a 250 px wide panel on a 1280 board, a slightly narrower version (900x440 computer, 600x380 phone, same wells)
   would help.
6. FREE KICK pop-up headline 1024x224 ("FOUL! FREE KICK" is written by the game for now over the penalty burst):
   the lettering-free plate with a whistle and a ball on the grass, same style as the BOOKED!/PENALTY! headlines
   in assets/match-moments (we write the words on it).
Branch art/play-test-gaps, one PR.
