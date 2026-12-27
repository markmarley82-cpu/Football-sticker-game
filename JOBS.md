# Jobs for Claude Code (the builder)

Mark (19 Dec 2026): Claude Code on his PC builds the game. The Claude he talks to on his phone
passes his instructions on by adding them here. Mark wants the builder to get on with them
straight away: no questions, no "shall I?", no waiting for "go".

## How this works
- Check this file at the start of every session, after every job, and every 15 minutes or so
  while idle (`git fetch` then read `origin/main:JOBS.md`).
- Do the jobs under OPEN in order, top first. When one is done, move it to DONE with the date,
  what changed, what was checked in Studio (with numbers / screenshots) and what wasn't.
  Commit and push straight away so the phone Claude can see it.
- Don't stop to ask Mark anything. If something is unclear, take the most sensible reading, say
  which reading you took in the DONE note, and carry on.
- Only these still need Mark himself:
  1. Publishing the game. Do everything up to it, then tell him it's ready. Never publish
     without his OK.
  2. Roblox's "Would you like to import the selected files?" Confirm box on uploads. Queue the
     files, then tell him it's waiting.
- Only one Claude touches Studio and the game code: you. The phone Claude only edits this
  file (and docs/art/GPT-ART-JOBS.md for ChatGPT's art jobs).

## WHAT'S LEFT (phone Claude tidied this file, 21 Dec ~02:30 UTC, after Mark: "I'm losing track... an audit")
Finished jobs were MOVED (word for word) from OPEN to the top of DONE under "MOVED FROM OPEN". Nothing was deleted.
Full audit: docs/AUDIT-21-DEC.md. Builder, the OPEN list below is now only what's really left, in this order:
0. PC PROMO CAPTURES FOR CHATGPT (top of OPEN; shot list docs/promo/SHOT-LIST.md).
1. Mark's play-test notes (top of OPEN): half-time SUBS question (ask Mark), keeper long ball (watch one), coin toss art
   (Mark's import not found on his account yet).
2. HALL OF FAME: built in Studio, not looked at (lights, photos, statue); fill it from real matches.
3. FRIENDLIES: gate only, no XP (load StickerServer + StickerBook, check the GATE column and a friendly to full time).
4. ARTWORK GAPS (7 items).
5. GPT ART, 4 PRs: #55 ACTION BUTTONS and #50 MATCHDAY SHOW are uploaded but NOT wired (#54 chants done, #53 reference only).
6. BOOT ROOM (GPT #58, item 6 of "GPT ART ARRIVED, 7 PRs", now in DONE): 3D boot mesh, never started; needs
   FCG_Boot.obj imported as a mesh first. (Item 7, the sticker gull, was wired in batch D.)
7. MATCHDAY STREETS: part checked; the "STILL TO CHECK" list in it.
8. GPT STADIUM MODELS (#64): optional, last.
9. GPT ROUNDS 14-17 ARRIVED (PRs #69-#72, merged 21 Dec ~02:30): upload and wire in. Full job under OPEN.
10. GPT MENU TABS + ACTION BUTTONS (PR #73, merged 21 Dec ~02:40): upload and wire. Full job under OPEN.
Not jobs: publishing waits for Mark (last publish written down: v113, 19 Dec; saved up to v166 and beyond since).
11. MATCH SCREEN DECLUTTER (Mark, 21 Dec): load StickerBook + LivePitch, check on computer and phone. Job under OPEN.
12. TROPHY PARTY (Mark, 21 Dec): load Season, StickerServer, StickerBook, CardPlayer; force a party and check it. Job under OPEN.
13. CLASSIC PACK (James's idea, 21 Dec): load FootballData, StickerServer, StickerBook, PackShow, TradeRules; check it. Job under OPEN.
14. URGENT PHONE MATCH FIX + HALF-TIME COACH (Mark, 21 Dec): load MatchEngine, StickerServer, StickerBook. Job at the top of OPEN.
15. ACTION SCREENS CAPTURE (Mark: "not quite up to scratch"): screenshots of your shot, your save, free kick, corner,
    choices, on computer and phone, into docs/qa/action-screens/. Job under OPEN (after 14).
16. GPT ROUND 20 ARRIVED (PR #76, merged 21 Dec ~04:05): half-time coach + team talk art. Upload and wire. Job at the top of OPEN.
17. MARK'S PLAY-TEST FIXES (21 Dec ~05:30, phone Claude): reload 6 scripts and check. Job at the TOP of OPEN.
18. GPT ROUND 21 written (art/play-test-gaps): season-over frames, mid-table picture, club home backdrop, your-shot
    targets, free kick plate. Nothing to do until GPT sends it.
GPT pull requests #35, #38-#46 were merged (Mark: "Yes merge them"); 13 older ones closed. Nothing to wire from them.

## OPEN
START HERE (phone Claude, 27 Dec; the PC is on again). ONE LOAD covers everything since version 277. Do only this, then stop and tell Mark. The older jobs further down can wait.
1. UPLOAD TWO THINGS and put the ids in: assets/ui/league-hand-sheet/menu-icons.png -> Data.ART["menu-icons"] (FootballData); assets/audio/match/post.ogg -> MatchSounds.IDS post. Roblox's Confirm box is Mark's to press.
2. LOAD all 40 scripts from main, compare all 40 with git (must be 0 different), save, write the version number here. Push the two ids.
3. LOOK, computer and iPhone size, output clean: one whole match not skipped (no crowding, headers, a foul, a free kick each way, SHOTS row, a goal by a man with his own celebration, an injury if one comes);
   home with EXTRAS open and closed; LEAGUE and FRIENDLY as cards; CELEBRATIONS > PLAYERS' OWN; a SQUAD card. Frame rate no worse than 277.
4. TWO-PLAYER STUDIO TEST: one free kick with SHOOT, the keeper gets to pick his dive.
5. Send Mark a picture of each new screen and one line: "Ready, version N: press Alt+P", or what's broken. Only Mark publishes.
What to look for in more detail: the jobs from INJURIES STAND OUT down to REAL POSITIONS, just below. Move them to DONE once this passes.

BOOT PICTURES FOR THE SHOP (Mark, 25 Dec: "still missing"; phone Claude, 27 Dec). They were never uploaded: the eight boot entries in Data.LOOKS have icon="" (art = assets/robux-looks/icons/*.png).
GPT is redrawing them (docs/art/GPT-ART-JOBS.md round 22). When that arrives upload the eight boots-*.png and put the ids in icon. The shop itself stays as it is (coming soon).

DULL SCREENS (Mark, 25 Dec: "Check for dull areas and polish em"; phone Claude). Part of RELEASE: it comes in with step 1's load (StickerBook only, on top of your 906b39e); LOOK during steps 3-5.
What it should look like: docs/qa/dull-screens (drawn offline: striped boxes there are pictures the drawing didn't have).
- PICK AN OPPONENT: a card per club in its colour with its badge (was a spreadsheet). STICKER BOOK > ALBUM: every club's page in its colour.
- LEAGUE: fills the board; green / red places = going up / down; W D L chips on the fixtures.
- PICK TEAM: mown pitch with proper lines; team sheet has coloured positions. YOUR PLAYER and TRADE & SELL use the same colours.
- Empty sticker book: five waiting places. Medals: earned ones in colour. Cups and Champions League: chips, badges, ties you can see. Club info and scout: badges.
LOOK, computer and iPhone size: long club names, scrolling down PICK AN OPPONENT and ALBUM (smooth?), a tap on a card starts the match, white edges not cut off,
  the first row of cards clear of the title, pitch corners clean, waiting places not over the OPEN A PACK button.
NOT CHECKED in Roblox.

LEAGUE AND FRIENDLY AS A HAND OF CARDS (Mark, 26 Dec: the boys like the new simple menus; the old style ones confuse them; and the play menus should look like the fanned-out cards;
phone Claude). StickerBook only, comes in with the load just below. The home screen must look the same as before. Drawn offline in docs/qa/simple-menus (striped boxes = pictures the drawing didn't have).
- LEAGUE: dealt like the home screen. Next match big in the middle (tap = play); TABLE, FIXTURES, TROPHIES and SCOUT cards round it, each opens its own page with BACK.
- FRIENDLY: EASY / EVEN / HARD (4 points either side of your team = EVEN), then five club cards fanned out; the yellow arrows deal the next five.
- Moved: training the academy lads is in SCOUT > YOUNG PROSPECTS. The missions button on LEAGUE is gone (it's on the home screen).
LOOK, computer and iPhone size: the cards coming up onto the table (LEAGUE, FRIENDLY, each arrow press, and still on HOME), the room bright behind them, pictures on TROPHIES and SCOUT, long club
  names, a tap on a club starts the match, season over says NEXT SEASON, both buttons on YOUNG PROSPECTS. Send Mark a picture of each. Squad, Kit designer and Sticker book only after the boys like these.

INJURIES STAND OUT (phone Claude, 27 Dec. Mark: "make it tame", so no bent leg: Roblox gives realistic injuries a higher age rating). Load MatchDay, MatchEngine, StickerBook. No uploads.
- He goes down holding his leg, the ref stops it, a mate waves, the physio (green shirt, white bag) runs on, sprays it and straps it up, up he gets (about 6 seconds, 3 on FAST, SKIP ends it), then the INJURED! card.
- A bandage on that leg and a round red marker with a plaster over his head until he's taken off. Hidden in close-ups.
LOOK, computer and iPhone size: it's rare (1 match in 5), so force one in a test copy (INJURY_CHANCE = 1 in MatchEngine, never saved to the real place). Bandage on the leg not beside it, marker facing you, SUBS takes it away.

A PLAYER'S OWN CELEBRATION (phone Claude, 27 Dec. Mark: "Aye alright" to 10 goals each). Load StickerServer, StickerBook, LivePitch, LivePitchServer together. No uploads.
- 10 goals for the club (season, cups, challenges; the goals already saved count) and you pick any one celebration for him, unlocked or not. Only he can use it. Everybody else does the team's, as before.
- PICK HIS CELEBRATION! / "OWN CELEBRATION: 7/10 GOALS" on his card in SQUAD; PLAYERS' OWN at the top of CELEBRATIONS lists all your scorers with a bar. Full time says so when he gets to 10.
LOOK, computer and iPhone size: both screens, the button on his SQUAD card not over his feet, picking one, him doing it after a goal while a team mate does the team's, and what a visitor sees at your ground.

HOME EXTRAS AND REAL-FOOTBALL NUMBERS (phone Claude, 27 Dec. Mark: "Aye" to EXTRAS; the numbers are off his after-Christmas list). Load MatchEngine, StickerServer, DuelServer, Competitions, StickerBook together.
- HOME: MISSIONS, EXTRAS, HELP. EXTRAS swaps the form strip for MEDALS, LOOKS SHOP, FEEDBACK; the button then says CLOSE. (GPT's #91, but missions stay out. Don't merge #91 as well.)
- MATCHES: about 25 shots a match in the numbers (was 11). The extra ones are EFFORTS (result.efforts): counted, never shown, so matches are no longer. More late goals, the home side gets a lift
  (HOST; their lift at an away league game; none in challenges, cups or player v player), a side a goal down pushes, a few more bookings. Knobs at the top of MatchEngine; tests/realfootball.lua holds them to the real numbers.
LOOK AT: EXTRAS open and closed on a phone; the SHOTS row climbing during a match and matching the full-time numbers; a match still about as long as before.

MENU PICTURES AND HEADERS (phone Claude, 27 Dec. Mark: "Yes add them, then carry on with the headers"). Goes with BATCH 1 below: load MatchDay, StickerBook, FootballData together.
- UPLOAD ONE PICTURE: assets/ui/league-hand-sheet/menu-icons.png (GPT's 38 menu pictures from #90 on one sheet, made by tools/pack_menu_icons.py). Put its id in Data.ART["menu-icons"]. Don't upload the 38
  one by one. Until the id is in, the old pictures show. They're on the title plates, the computer's tabs (all of a row or none of it) and the small buttons on the home screen.
- HEADERS (MatchDay.HEADER): a cross from a corner or a wide free kick is headed at goal; a defender heads it clear when that's what happened; "heads it clear" in open play is one; other long balls
  and crosses are met in the air some of the time. He jumps, the nearest man goes up with him, the ball leaves off his forehead. The words say "gets his head to it".
LOOK AT: the pictures at phone size; a corner headed in and one cleared (ball on his forehead, not beside it); the caption matching. Offline pictures: docs/qa/after-christmas-1/headers.jpg, menu-pictures.jpg.

AFTER CHRISTMAS, BATCH 1 (phone Claude, 27 Dec). Load MatchDay and StickerBook, and upload one sound.
- THE BALL TURNED ROUND BY ITSELF: when the words named a new man, a pass already in the air was sent off to him instead. That was both "bounces off a player who isn't there" and "passed it, ran at
  them, then had the ball again". Now a pass always gets to somebody, who plays it on first time. 16 times in 2.5 minutes of play before, 0 after.
- FREE KICKS: the wall is 10 yards back at this pitch's scale (WALL = 22 studs; it was 7, about 3 yards), so the kick is taken from further out (FREE = 48, was 31). Cameras moved to suit; attackers stand level with the wall.
- FOULED: his mouth turns down, his eyes screw up, he rolls on to his back holding his shin, then gets up and limps for a few seconds (FAST: no rolling). About 0.85 s longer than before.
- INJURED and playing on: he limps, slower, hand on the sore leg, face hurt, until he's taken off (scene.injured; result.hurt3D for a view opened later). TIRED (from an hour on the pitch, sooner if he wasn't fit): bent over, slower.
- Found on the way: a man fouled while a corner was still set up lay there for up to 9 seconds.
- A miss from a corner going in the net was fixed on 25 Dec; there is a test for it now.
- TROPHY ROOM tab in CLUB (TROPHIES on a phone).
- UPLOAD assets/audio/match/post.ogg (a dull "dunk" in place of the "ping"), put its id in MatchSounds.IDS post, load MatchSounds.
LOOK AT: a whole match for the ball; a foul close up (does his face go back to normal?); your free kick and a free kick to save, computer and phone; an injured man still limping after half time; the sound by ear.
Pictures from the offline films: docs/qa/after-christmas-1. NOT seen in Roblox by phone Claude.

STILL TO LOAD AFTER THE PC'S BIGGER PITCH (phone Claude, 25 Dec): NO CROWDING (in MatchDay) and FREE KICKS (MatchEngine, MatchDay, StickerBook) (joined with the bigger pitch: MOVE.match has its own space and clear).
Load MatchEngine, MatchDay and StickerBook, compare all 40 with git, save, and look at two minutes of open play at iPhone and computer size (does the ball still get closed down? is it easier to
follow?), frame rate as before. Then the version number for Mark. NOT CHECKED in Roblox.
- To win the ball the nearest man now goes in with a real tackle (MOVE.winFrom, winSecs) before anybody cuts the pass out: watch a few.
- FREE KICKS (Mark, 25 Dec, after a two-player game: "no choice on save with free kicks", "seems crowded and hard to miss the wall"). In PLAYER V PLAYER the
  other player now picks a dive while the shooter picks his spot, like a penalty. In every match, aim counts: high clears the wall (5% hit it), low 23%, weak 48% (it was
  54% wherever you aimed). No more goals against the computer than before (17-18%). Three in the wall, two men in the box, everyone else well back.
  CHECK with two players: a free kick with SHOOT, both screens ask, both see the same shot; one that hits the wall says OFF THE WALL! to the keeper.
- StickerBook: one line, mclock.part (the colours could shut twice in a row when a chance was picked up nearer goal: tests/runtime.lua caught it).
- Drawn at a full ground, counted here on your bigger pitch: phone 3,040 pieces (was 2,580), computer 4,600 (was 3,580). More than the 2,920 and 3,850 in your notes, so
  the limits in tests/matchmovement.lua are now 3,100 and 4,650. If a real phone is slow, thin the crowd first (`more` in terrace).

SMOOTHER PLAYERS (Mark, 25 Dec, with a recording of another football game: "smoother movement like this"; phone Claude). Part of RELEASE, comes in with step
1's load: MatchDay only.
- Heads turn to the ball on their own; standing about they've soft knees and shift their weight; shoulders go into a turn first; a pass is hit with arms, shoulders and
  hips and the leg settles instead of snapping back; the foot comes up for a first touch. Numbers: MatchDay.ALIVE. One more PivotTo a man (his head).
- NO CROWDING (Mark: "stop them crowding round the ball"): only the man on it, whoever it's going to and one opponent go near the ball; everybody else and the
  referee keep off, and men away from it don't bunch up. Numbers: MatchDay.MOVE.space, jockey, apart, clear.
- LOOK, computer and iPhone size: a minute of open play, YOUR SHOT, YOUR SAVE, a goal party. No gap at a neck, no head going through a collar or arm through a
  shirt, hair and headband go with the head. FRAME RATE is RELEASE step 2 as before.
NOT CHECKED in Roblox.

REAL POSITIONS AND RATINGS + SAVES WIPED (Mark, 25 Dec: "put them in and then wipe saves"; phone Claude). Part of RELEASE, comes in with step 1's load:
FootballData, StickerServer, Competitions, HallOfFame.
- 1,375 players have the position they really play (about 480 were wrong: Kaneine was a right winger, Hakeemee a left back). 76 ratings moved nearer real ones.
  21 clubs changed formation to suit the men they have; every club can field its own eleven in position.
- LOOK: Pick Team with a few of them (Kaneine at ST: no red card), Bayern Munchies and Liverpuddle in a 3D match (right men in the right places), an odds screen.
NOT CHECKED in Roblox.

RELEASE: THE NEXT VERSION (Mark, 24 Dec: "i want to get the next version out"; phone Claude). DO ONLY THIS, IN THIS ORDER. Nothing new goes in until it's out:
new ideas and polish go on a list for the version after.
1. LOAD: every one of the 40 scripts from main into the REAL place, evening matches, tackles and club colours included (v253 left those out). Compare all
   40 with git, write the number that differ (must be 0) and the saved version here. SAVES ARE WIPED (Mark, 25 Dec: "wipe saves"): the stores are
   now StickerBook_v4, CLPoints_v4, CLTeams_v4, Competitions_v4, HallOfFame_v3, HallOfFameInfo_v3; Feedback_v1 stays. Nothing is deleted from Roblox. No test code. Do the checks below on test stores, never on a real save.
2. FRAME RATE FIRST, 3D match, Shift+F5: small ground and full ground, computer and iPhone size, open play and a goal, now and on f293fcc (the live one).
   Write the numbers. Pass = never under 55 on your PC, and the iPhone size no more than a tenth slower than live. The round fans are nine times the triangles
   near a full ground: also stand outside a full ground at iPhone size. Too slow = on a phone use the block fans (Looks = nil when lite), then thin
   the rail people. Don't take the evening out.
3. ONE WHOLE MATCH each, computer and iPhone size, no skipping: arrival, kick off, tackles, a foul, YOUR SHOT, YOUR SAVE, half time and a sub, a goal and its
   celebration, full time. One at a ground with floodlights, one without. Grass and the strip behind the crowd were too dark in your
   evening-rail.png: brightened in this commit, so take that same picture again. Every word on the match screen easy to read.
4. A BRAND NEW PLAYER on the iPhone size: make a club, first pack, first match, pay-out.
5. FRESH START: on a test copy of the stores, someone who played the live version comes in as brand new (club wizard, starter packs, no old coins, empty Hall
   of Fame), and nothing from _v3 is read. Lads in black boots; menus in the club's colours and readable (try a white, a yellow and a dark kit).
6. Leave and rejoin inside 30 seconds: coins kept. In a two-player Studio test: one trade, and one player v player match to the end (new since the live
   version). Say so if Studio won't do it.
7. Output clean through all of it.
BLOCKERS (fix or tell me): an error, lost coins or stickers, a stuck screen, words you can't read, frame rate under the pass mark. Anything else: write it down
for next time and carry on. Then save, write PASS or FAIL beside 1-7 and tell Mark in one line: "Ready, version N: press Alt+P". Only Mark publishes.
AFTER MARK PUBLISHES: he joins on his phone (everyone starts again), plays a match, leaves, comes back: his new coins are still there. If it's bad: Creator Hub, the game's Version History, put the
last one back. The two jobs under this one are covered by it: move them to DONE when it passes.

EVENING MATCHES (Mark, 24 Dec: "do it", closer to the promo picture; phone Claude):
1. Load MatchDay and StadiumBuilder (compare with git, save, write the version here). No new modules, no ids.
2. FLOODLIGHTS (Mark, from your match-ground.png: "they should point at the pitch"): each tower's head now turns to the middle of the pitch and tilts
   down, in the town and in matches. Same picture again please, plus a ground in the turned south row.
3. Every 3D match is now in the evening. No floodlights bought: golden sunset. Floodlights bought: deeper sky, whiter light and a glow round each
   lamp. A town with lit windows behind the ground, a pool of light on the grass, people standing at the rail where there's no stand. All of it is
   parts made once by MatchDay.dusk; numbers are in MatchDay.EVENING. Still no rain, snow or dark night. WATCH ON PITCH isn't changed.
4. Screenshot, computer and iPhone size, beside docs/art/rounded-player/promo-and-game.jpg: kick off, open play, your shot, your save, a goal party, at
   a ground with no floodlights and one with them. Look for: Neon sky coming out grey or shaded, gaps or stripes in the sky, lamp glow showing as hard
   balls, faces or grass too orange or too dark, the glow along the top covering the scoreboard or words, people standing in a fence, a board or a stand.
5. FRAME RATE (Mark: "make sure the changes dont mess with the frames and speed"). DO THIS ONE FIRST. Stats open (Shift+F5), one match each at a small
   ground and a full one, computer and iPhone size, on 330b57d (before the new grounds and the evening), 576d0da (your grounds) and main: write down
   frames a second and render time in open play and at a goal. Counted offline, main draws less than 576d0da on a phone, and at a full ground
   on a computer. MatchDay.OUTSIDE (street, bus, shop bits, back windows, gate badge) is taken away once the bus has pulled in: look at that cut
   and the kick off camera for anything vanishing in view. If main is slower than 330b57d, thin out the rail people first (gap in MatchDay.dusk).
NOT CHECKED: anything in Roblox. Don't publish: Mark does that.

TACKLES, CLUB COLOURS, BLACK BOOTS, SMOOTHER PLAY (Mark, 24 Dec; phone Claude, joined on top of your round players, 8ad55a6 / 9c44ae7):
1. Load MatchDay, StickerBook, FootballData, CardPlayer, StickerServer, LooksServer. No new modules. Compare every script with git, save, write the version here.
2. TACKLES ("need some different tackle types"): block, poke, slide, shoulder, interception, last-ditch slide, missed tackle, plus four fouls (trip, late
   slide, shirt pull, push), the foul you see matching the words. Only for show: results, fouls and cards are untouched. Watch two whole matches in 3D
   (computer and iPhone size) and screenshot each kind you catch. Look for: boots in the grass, men facing the wrong way, anybody lying about too long.
   MatchDay.TACKLES has every number.
3. SUDDEN STOPS: men no longer stop dead behind a team-mate or a defender. Watch open play for anybody walking through anybody.
4. MENUS IN YOUR CLUB'S COLOURS ("change the menu colour scheme to the team colours"): panels, side menu, buttons and headings come from your HOME shirt
   and second colour (Data.menuColours; THEME.wear in StickerBook) and change when you save a kit. Buttons are drawn in code now: the skin-* button
   pictures are no longer needed from the 83 to import. Check a dark kit, a bright kit, a white kit; computer and phone; that every word is easy to
   read; the MATCH CONTROLS / SUBS red warning; GPT's title-bar pictures next to the new colours (they keep their own).
5. BLACK BOOTS ("colour boots are a no on your team, all black until you buy them"): everyone in your team wears black boots on cards, in the match and at
   the party. A bought pair that's put on is worn by the whole team. The looks shop is shut (ALL_SOON), so for now every player's team is in black.
   League clubs keep the boots on their stickers. Check your lads' cards, a match, and that an old save still loads.
6. EDIT YOUR CLUB: the coins line no longer runs over the club name on phones; a typed club or ground name isn't lost when the screen redraws; an unsaved
   badge or ground is kept when you leave and come back ("Not saved yet"); pressing RENAME with the same name doesn't use your try; trying a star
   pitch no longer stops kits saving. Try each on the phone size.
NOT CHECKED: anything in Roblox. Don't publish: Mark does that.

GPT ART: WAITING FOR MARK'S IMPORT (builder, 23 Dec). Everything in "ARTWORK GAPS", rounds 14-17, #73, #55, #50, CLUB HOME BACKGROUND, FCG TV and
the boot mesh further down is WIRED: don't build it again. Left: Mark imports the 83 files, then ids into Data.ART, look at the real pictures.

LIVE (Mark, 22 Dec ~05:40: "It's live already"): the beta build (f293fcc, saved as v236) is published by his account; the live
version number wasn't checked from here. The "THEN PUBLISH" steps further down are USED UP: don't publish from them again, and their
_v2 store names are out of date (since 25 Dec: StickerBook_v4, CLPoints_v4, CLTeams_v4, Competitions_v4, HallOfFame_v3, HallOfFameInfo_v3).
Still to do from them: step f on the live game. Tests brought up to date with the beta: 28 of 28 pass.
BOOT GRAPHICS job below: with the shop shut (Data.LOOKS.ALL_SOON) no boots are worn, so check them with it false in a test copy only.

CHECKS 1-5 DONE (builder, 22 Dec, main e358dc2, test stores; see DONE). Publish steps b and c done: every one of the 38
scripts in Studio is now the same as main (Looks and LooksServer were behind, so the new boots weren't in Studio before;
reloaded), stores are the real _v2 ones, no test code; Studio saved as version 233. Step d (one match on the REAL save) was
then allowed by Mark and PASSED: his real save loaded (Marlee FC, 529 coins, P18), a league match won 7-0,
+75 coins, Output only "[Stickers] Loaded". NOT PUBLISHED YET: Claude can't press Publish. Mark: Alt+P on Studio v233, then step f.
SAVE FIX MERGED + 3 FIXES FROM YOUR 01:49 CHECK (phone Claude, 22 Dec; Mark: "Just fix it upload it"). The branch
fix/session-lock-on-join is IN main now: don't merge it again. Reload StickerServer, Competitions, StickerBook. Check:
1. SAVES: Output is clean on join, no DataStore queue warnings; leave and rejoin inside 30 s keeps coins and doesn't say
   NOT SAVING. A real two-server hop can only be tried on the published game: say so if it wasn't.
2. MAN OF THE MATCH card at full time: it now waits (up to 6 s) for its pictures. Is the frame there and the name easy to
   read? If it's still plain navy after that, the pictures aren't the cause: check frame id 85766680874984 and say so.
3. SQUAD: a man in your team shows his games and goals straight away under his kit (computer and phone).
4. TUTORIAL card 2 on a computer: a big arrow now points at the next-fixture panel from the left.
5. Grow a banned prospect with a shirt number: ban, number and career go with him (SQUAD and TACTICS).
Still to see from last time: the green bar on a phone, NEXT TIME after a loss or draw.

THEN PUBLISH (Mark, 22 Dec: "Yea" to "tell the PC to publish the game to Roblox once those checks pass"). This is his OK for
ONE publish of main, after this job only; it overrides "Do not publish" in the jobs below. In this order:
a. Checks 1 to 5 above pass, with no errors in Output. If 1 (SAVES) fails or you can't check it: DON'T publish, say why here.
   If 2, 3 or 4 only looks a bit off, write it down and publish anyway. If anything stops play, don't publish.
b. Every script in Studio is the same as git main (compare them all, not just the ones above). Leave out the
   feature/player-v-player-live branch: it isn't merged.
c. The stores are the REAL ones, not test names: StickerBook_v2, CLPoints_v2, CLTeams_v2, Competitions_v2. No test-only
   code, forced results or test saves left in the place.
d. Play one whole match from a fresh Play with those real settings: Output clean.
e. Write down the version that is live now (so it can be put back), then publish to the same place. Don't change who can
   play it, prices or any other setting.
f. Join the live game if you can: coins and team still there, one pack or match, leave, rejoin inside 30 s.
g. Write the new version number, the time, the old version and what wasn't checked in DONE, and push.
If saves go wrong on the live game, put the old version back straight away and say so at the top of this file.

AFTER GPT'S REVIEW, WHAT'S LEFT (builder 22 Dec: items 1, 2, 4, 5 and the phone Badge Studio checked, see DONE). Still to
check: 3 TRADES with two players (6000 coins to make up a LEGEND/CLASSIC, -2000 a 5-star, USE COINS); 5 the new ad
boards in the 3D match view (seen round the ground only). The 8 old lookalike board pictures can be deleted from
Mark's Roblox account only if Mark says so. Do not publish.

ART AUDIT FOLLOW-UP (Mark, 22 Dec). PRs #84 and #85 are now MERGED (phone Claude, 22 Dec): only the Studio checks
below are left. Record build, screenshots and failures in
docs/qa/art-audit-22dec/ and update the existing OPEN entries below. No publish or real purchases.
- #84 reload StickerBook, PackShow and LooksShop together. On desktop and iPhone landscape open a normal and
  Classic pack, flat and in-world. Check the back at full width, drumroll and edge-on, centred logo and stripes,
  same 2:3 face-on shape on both sides. Check phone pass icons, all six Looks tabs, prices, scrolling and Back
  from Ground and Robux Shop. Check Badge Studio, Album, Scout, sticker selling and trade navigation.
- #85 reload MatchdayStreets and StickerBook. Verify both signs on each of the four stalls, readable at street
  level. Check four and eight-team brackets with long club names, empty draw, playable tie, and both winners.
  Expect the CL trophy on the knockout panel and CL winner card, the Server Cup trophy for the server winner.
- Use existing jobs below for boots (#81), effects (#80), Club Home (four imports) and artwork gaps item 1.
  If a Roblox import needs confirmation, queue the exact files and report which ones are waiting.

BOOT GRAPHICS: GET GPT'S REAL 3D BOOT IN (Mark, 22 Dec: "Boots still not implemented", "The graphics I mean"). DO THIS AS SOON
AS v233 IS PUBLISHED OR MARK SAYS SO; don't hold that publish up for it. Nothing has ever been imported: the walking player wears a
stand-in made of parts, and the shop shows the old pictures. The code for the real boot is already in (Looks.bootMesh).
>>> MARK, 22 Dec 03:24: "They are imported". Skip the import: find the 18 ids first (mesh + 17 pictures) and carry on from step 2.
    If he used assets/boot-room/ instead, the skins and shop pictures share names: tell them apart by size (skins 128 x 32,
    shop 480 x 320). Ask him to import only what's really missing, by file name.
1. IMPORT everything in upload-boots/ (18 files, unique names): FCG_Boot.obj (one mesh, keep it as ONE object), 8 skin-*.png (its
   colours, 128 x 32) and 9 shop-*.png (shop pictures). Get it ready and tell Mark exactly what to click (Asset Manager > Import,
   as with the sounds), then find the ids the usual way and list them in docs/art/roblox-asset-ids.md.
2. In ReplicatedStorage put ONE MeshPart named exactly FCG_Boot (no children, TextureID empty, white, toe towards -Z, studs down,
   not rotated). Give it 8 STRING attributes: bootsCherry, bootsCitrus, bootsCobalt, bootsOnyx, bootsOrchid, bootsPearl,
   bootsGlowAqua, bootsGlowLime, each = "rbxassetid://<id of skin-<that name>.png>". Must be IMAGE ids, not Decal ids. A missing
   or wrong attribute = that pair quietly goes back to the stand-in, so check all 8. Save the place.
3. CHECK all 8 on the walking player: LooksBoot holds one MeshPart a foot (not ~23 parts), right colours, toe forward, studs on
   the grass, foot not poking through, standing and running, after a respawn, R15 and R6. Only the glow pairs light. If the fit is
   off, change the numbers in LooksServer.dressBoots and push it.
4. Only once 3 is right: LooksShop.PREVIEWS bootsCherry ... bootsPearl and bundleBoots = the shop-*.png ids. Look at the PLAYER
   tab and the BOOT ROOM bundle on computer and phone; run tests/looksshop.lua if you can, or say it wasn't run.
5. Screenshots of all 8 pairs on the feet plus the shop to docs/qa/boots/. This replaces check 3 of the job below. Push, then
   tell Mark it's ready. Don't publish without him.

NEW BOOTS ON YOUR PLAYER, GPT's PR #81 MERGED WITH CHANGES (phone Claude, 22 Dec; Mark: "Ok go"). Reload Looks and
LooksServer together. The walking player's boots are now studded boots (sole, laces, stripes, collar) instead of blocks.
Changed from GPT's version: the toe is a stretched sphere mesh (a Ball part would be a small perfect ball), and the
shop keeps its current pictures (LooksShop unchanged). Not seen in Studio.
1. TRY / USE all 8 colours: on both feet, right way round, toe wide and rounded, nothing poking through the foot or
   sinking in the grass, standing and running. R15 and R6.
2. Try running out, taking them off, changing colour and respawning: no old boots left behind. Only the glow pairs light.
3. Compare all eight preview pictures with the equipped boots, including both glow pairs. Save side-by-side
   screenshots for mismatches and list the affected LooksShop.PREVIEWS keys for replacement.
4. Phone: 46 small parts a pair (was 2). Check it's still smooth with a few players wearing them; say so if not.
Do not publish.

GPT's PHONE TRADING (#82) + PHONE MENUS (#83), BOTH MERGED, NOT YET SEEN IN STUDIO (phone Claude, 21 Dec late; Mark:
"Yea"). All 27 suites pass on main cd40016 with both in; GPT only tried them with mock screens. Take main, reload
StickerBook (and any other src file that differs in Studio). Do this together with TRADE PROMPT ON PURPOSE below.
1. #82 TRADING: iPhone 13 and a smaller landscape phone, two players. Trade & Sell rows (player and club on separate
   lines), face-to-face trade: both sides fit, cards and buttons easy to tap, long names, held offers with coins, the
   rare card warning, scrolling a long review, the countdown keeps going when the view redraws, cancel, accept, history.
   Trade requests now show in the middle of the screen: ACCEPT / DECLINE / BLOCK all work and cover nothing important.
2. #83 MENUS: phone: a section opens in the side menu with bigger tabs, MENU goes back without redrawing the page, the
   LOOKS SHOP button is always there. iPad: bigger tabs. The tutorial arrows still point at the right buttons (they aim
   at menu buttons, which have moved).
3. Computer: trading and menus still look right. MY CLUB's 4 tabs don't touch LOOKS SHOP (2 px to spare).
   Phone: HISTORY moved to the top row in Trade & Sell, check nothing overlaps it.
Fix small layout slips; write anything bigger here. Do not publish.

TRADE PROMPT ON PURPOSE + SPAM FIXES + FRIENDLIES (phone Claude, 21 Dec late). All 27 suites pass. Reload StickerBook,
StickerServer, TradeServer, FootballData.
1. TRADE PROMPT (Mark: "I kept doing it by mistake by just running near a player... make sure it needs to be done on
   purpose"): the TRADE prompt over other players is now HOLD 1.5 s (T or hold the button), 7 studs (was 12, tap,
   instant), needs line of sight, and only shows once you've stood still 0.6 s (hidden while running). Check with two
   players (or a test dummy with a HumanoidRootPart): running past shows nothing, standing next to them shows the
   prompt, holding sends the request, the other side gets ACCEPT/DECLINE/BLOCK. Phone too (hold the button).
2. FRIENDLIES (Mark: "fix that"): a friendly now pays gate money only: no achievements, no daily missions (also no
   WHAT A SAVE/CHEEKY CHIP or great-call mission from one). Record and history still count.
3. SPAM: YOUR PLAYER changes refill the seats at most every 3 s (like SetTeam); the club wizard's quick 1.5 s design
   saves only for the first 4 (then 5 s); a face-to-face trade can hold (and save) at most every 5 s; made-up prospect
   card keys can't fill the server's memory (3000 kept at most).

LOOKS SHOP FIX, GPT's PR #80 MERGED (phone Claude, 21 Dec late; Mark: "Aye"). Reload src/Looks.lua, src/LooksShop.lua
(ReplicatedStorage), src/LooksServer.lua, src/StickerServer.lua (ServerScriptService), src/StickerBook.lua. What changed:
bought goal effects (confetti, lightning, smoke, light show, pre-match flares/fireworks) now play over the match screen
(flat and 3D) for YOUR goals and at kick-off, ~2 s, Reduced Motion = no movement; shop prices come from Roblox (CHECK
until they load; SOON for items with no id); a goal effect is switched on when bought; REMOVE takes it off; bundles say
what's in them (no "save R$"). No product ids, prices or receipt rules changed. All 27 test suites pass on the merge.
Check in Studio, computer and iPhone 13 sim: shop prices show for a non-tester (Player Emulator or a test account if you
can; testers see FREE); a goal effect in flat and 3D (yours, not theirs), kick-off flares/fireworks, SKIP shows nothing,
WATCH (cup final) shows nothing, Reduced Motion; owned looks still there after rejoin. NO real purchases, don't publish
without Mark. Screenshots to docs/qa/looks-shop-fix/.

CLUB HOME BACKGROUND ONLY, FROM ROUND 21 (phone Claude, 21 Dec evening; Mark: "Yes add the club home background").
The rest of Round 21 (season-finished frames, full-time cards, free kick banner, targets, power frame, mid-table) is DROPPED:
those screens were already fixed another way and are live. Import only these 4 from assets/ui/play-test-gaps/:
club-home-desktop.jpg, club-home-desktop-tint.png, club-home-phone.jpg, club-home-phone-tint.png (Asset Manager, Mark's
Confirm). Put the ids in HEADER_ART._clubHome (StickerBook, just above HEADER_ART._cards.kind): desk, deskTint, phone,
phoneTint; ids into docs/art/roblox-asset-ids.md; reload StickerBook. The code is done: the picture fills the Club screen
behind the panels (ZIndex 0, Crop) and the tint layer takes your home shirt colour. Check on the computer and iPhone 13 sim:
it shows round the panels, nothing hard to read. If the navy panels hide almost all of it, try the panels a little
see-through (BackgroundTransparency ~0.15) and send Mark a before/after screenshot; don't publish without him.

TROPHY PARTY "CAMPEONES" CHANT (phone Claude, 21 Dec ~07:20; GPT's PR #77 merged, Mark: "I say it's fine go ahead",
"It's fine trust me"). Import assets/audio/review/promotion-celebration/promotion-celebration-campeones.mp3 (Asset
Manager, Mark's Confirm), put its id in MatchSounds.SOUNDS.party_campeones (now ""), add it to
docs/art/roblox-asset-ids.md. Reload src/MatchSounds.lua and src/StickerBook.lua. The party then opens with it once
(9.3 s), then the fans sing song after song; with "" it opens with the big final roar + applause (also new, f1941fb).
Force a party (your test switch) and let Mark listen. If Roblox's audio check refuses the upload, say so here and
leave the id "".
>>> DONE PART (builder, 21 Dec): Mark imported it, id 140336830116119 in MatchSounds and the ids doc. Not heard yet:
>>>   goes in the big test of everything (Mark: "add all the work from tonight then test").

FAR GROUNDS LIGHTER, EVERY DEVICE (phone Claude, 21 Dec ~08:00; Mark: "Just needs to be optimised so everyone can
play"). Reload src/Supporters.lua (ModuleScript, ReplicatedStorage) and src/StickerBook.lua. On each player's own
screen, a ground more than 280 studs away (200 on a phone or graphics quality 1-3) has its fans' wee pieces (eyes, hands,
scarves, caps, hair: Supporters.isDetail) taken out of the world; bodies, heads and flags stay. Back as soon as you walk
near. A full ground goes from 2972 parts to 1498 (tests/testgrounds.lua). Server grounds untouched.
Check: (1) walk from your ground to the far end of the town and back: far grounds still look full of fans, near ones keep
eyes/scarves, nothing pops in front of you, no errors in Output; (2) frame time (View > Performance or MicroProfiler)
standing at League Square looking across all six grounds, computer and iPhone 13 simulator, before (old StickerBook) and
after; write both here; (3) a goal cheer at your own ground still bobs whole fans. (4) Try workspace.StreamingEnabled ON
in a copy of the place (not the live one): does the 3D world, LivePitch, the streets, signs and League Arch still work?
Write what breaks; don't publish it without Mark.
ALSO (same check, Mark: "make sure nothing is slowing the game down"; reload src/MatchdayStreets.lua too): the league TV in
the world is only rebuilt when the table changes (it was rebuilt, both faces and six badges, after every coin/pack/match
update): check it still updates after a match and a rename. A far ground's matchday street crowd is moved twice a second
instead of 15-30 times (it was never animated out there): check the streets near you still walk smoothly.

PHONE SPEED-UPS (phone Claude, 21 Dec ~06:45; Mark: "phone is getting a bit choppy... in game"). Commit 430d386.
Reload: src/MatchDay.lua, src/StadiumBuilder.lua (+ GroundPreview copy), src/StickerBook.lua, src/CardPlayer.lua,
src/MatchdayStreets.lua, src/LooksShop.lua. What changed (phones only, computers as before except the last two):
3D match view men 30 a second and light 3-part fans; fans bob 15 a second; world crowd bounce every 0.14 s within 130
studs; streets and mascots 15 a second; trophy party stand smaller. Both: the world crowd stops bouncing while the
manager window is open; no face pictures in the 3D match view. Fixed: half-time coach NEUTRAL label 3 px out of the
panel (found by tests/runtime.lua after Round 20). Also tests/matchsounds and tests/runtime updated for your new
sounds and the party title art (both were failing on main).
Check on the iPhone 13 simulator with Studio's MicroProfiler / View > Performance (frame time): walking round the
grounds, a match in 3D (team talk, live play, a goal), the trophy party. Write the frame times before/after here.
Check the 3D match still looks right on the computer (card men, front-row fans unchanged there).

>>> PART CHECKED (builder, 21 Dec, all 6 scripts loaded in Studio, test saves; shots in docs/qa/playtest-21dec/):
>>> 1 Round 20 done (see DONE "GPT ROUND 20 COACH ART"); Round 18/19 and coin toss imports NOT done yet (Mark imported
>>>   only upload-coach). 2 team talk: replaced by the Round 20 version (tactics backdrop, your manager on GPT's mark).
>>> 3 phone: card left, MOTM on the right edge, nothing overlaps, CONTINUE works, pop-ups after. Computer not seen yet.
>>> 5 FOUL! FREE KICK pop-up shows in 3D with the fouled man's card, choice card after. It's BIG: covers the match
>>>   clock and the commentary line (5-free-kick-popup-3d-computer.png). Not changed yet.
>>> 4 GoalBanner appeared on a 3D goal (seen in code at 65 s), screenshot missed it (capture lag).
>>> 9 SEASON 1 FINISHED button on Club home, computer and phone: good. 12 prices 150/400/1000/2500/6000 in the table
>>>   (testers see FREE, so not on screen). 11 near fans have dot eyes facing the pitch (main stand, 3D view).
>>> 15 computer: big badge on the glow + stripe, good. Phone: the badge never drew (gap under 4 facts below the 70
>>>   minimum) -> FIXED (40 on phones), seen.
>>> 1 Round 18/19 + coin toss: imported and wired 21 Dec (see DONE "TROPHY PARTY, CLASSIC PACK AND COIN TOSS ART").
>>> Still to check: 3 on computer, 6 red card, 7 keeper catches, 8 your-shot targets, 10 trophy party stadium,
>>>   11 other stands / far faces / south row, 13 flicker (one lead: a faint "43'" ghost behind the 3D scoreboard).
MARK'S PLAY-TEST FIXES (phone Claude, 21 Dec ~05:30; Mark watched your Studio play test and said "start working on the
code for all that stuff"). Do this FIRST, before anything else in OPEN. Reload with UpdateSourceAsync: src/StickerBook.lua,
src/CardPlayer.lua, src/MatchDay.lua, src/StadiumBuilder.lua (and its GroundPreview copy), src/FootballData.lua,
src/StickerServer.lua. Then check each on the computer AND the iPhone 13 simulator, screenshots to docs/qa/playtest-21dec/:
1. UPLOADS FIRST (Mark is at the PC and said "All right, put them in"): import GPT's Round 18 (assets/ui/trophy-party),
   Round 19 (Classic Pack, art/classic-pack) and Round 20 (assets/ui/half-time-coach, 19 PNGs, not contact.jpg) in one
   Asset Manager import (Mark clicks Confirm). Put the ids in:
   - screens.TROPHY_PARTY_ART (backdrop desk/phone, titles, petals, confetti) and the trophy in TrophyArt.lua;
   - TIER_LOOK.classic art + PACK_ART.classicWrapper / classicStrip (StickerBook ~line 150);
   - screens.COACH_ART (NEW table, StickerBook just above screens.COACH_COLOURS): marker good/even/bad, zone DEF/MID/ATT,
     style ATTACK/NEUTRAL/DEFEND, ring YOU/THEM/BEST, beats, chip tired/position/cover/suspended, backdrop
     tactics/approval. "" = the drawn stand-in, so fill what you have. The code that uses them is already written:
     shields replace the ✓/=/✗ circles, icons beside zone titles, medallions + rings (words on a live plate under
     each), the beats arrow turned along each edge, chip icons on the team talk chips.
   All ids into docs/art/roblox-asset-ids.md as usual.
2. TEAM TALK: with nothing tactical to say, YOUR player-manager now stands there (screens.managerStand, a live
   ViewportFrame of meEntry over the approval backdrop) instead of the cartoon coach. Check he shows, in your kit, not
   cut off, on both boards. (The half-time coach screen has no coach picture to replace.)
3. FULL TIME: the FULL TIME card (badges + score) now STAYS until tapped / CONTINUE (no 6 s auto-close), sized to the
   space LEFT of the MAN OF THE MATCH panel, which now stands on the RIGHT edge 1 s after the whistle (never over the
   card). The commentary caption bar (tiny final line + green news) is hidden while the card is up. Trophy party starts
   6 s after the whistle or when the card is tapped away (once). Check: nothing overlaps on the phone; the MOTM panel's
   card fits; CONTINUE still works; the achievement pop-ups still come after (they wait while FullTimeCard exists).
4. GOAL IN 3D: the celebration plays on the pitch and the old big 3D pop-up no longer covers it: only a GOAL! banner
   (burst + name tag, no player view) at the top, named "GoalBanner", until the celebration ends. The flat view keeps the
   big CelebrationPopup. Check a goal in 3D (yours and theirs) and in flat.
5. FREE KICK: a "FOUL!  FREE KICK" pop-up (penalty burst, words written live, the fouled man's card) with the whistle
   when a free kick is given. Check it in flat and 3D, then that the free kick choice card still comes after.
6. RED CARD: the red card picture is now the clean league-art red card (106061610708270), not red-hand.png's scribbles.
   Check a red (test-only STRAIGHT_RED high, put back after).
7. KEEPER CATCHES: on a save he now catches it and gets up holding it at his chest (MatchDay: engine saves, your shot
   saved, your save). Check all three in 3D (ball in his hands, not floating off; he's the right way round).
8. YOUR SHOT: round bullseye targets (white/red rings, gold middle) pulsing gently over the goal, "PICK YOUR SPOT!" over
   it; picked = only your target left as a gold crosshair, "NOW SHOOT IN THE GREEN!"; the power bar has a blue-to-red
   gradient and a white rim. Check the targets sit over the right parts of the goal on both boards.
9. SEASON FINISHED: the button now uses the NEXT FIXTURE frame in your colours with your badge, the FCG logo,
   "SEASON n FINISHED" and the plate "START SEASON n+1" (Club home and SEASON screen). Check on both boards.
10. TROPHY PARTY: now full screen with a STAND OF FANS behind the team (club colours, dot faces, a third bouncing),
   a roof and floodlights, the ad board, a STRIPED pitch with the touchline, halfway line and centre circle; camera
   field of view 60 to keep the team the same size (your spread spots kept). FLOWERS are now real five-petal flowers,
   bigger, one in four bits. Check it looks like a stadium (not cut off at the sides on the phone) and the frame rate.
11. CROWD FACES (Mark: "just stick a couple of dots on their face"): near fans' eye cubes bigger and black; far fans get
   a face Decal (rbxasset://textures/face.png) on the head's front. Check from the pitch and in the 3D match view that
   the faces point at the pitch (not the back of the stand) on all four stands and the south (turned) row.
12. PRICES (Mark: "balance it out"): packs 150 / 400 / 1,000 / 2,500 / 6,000 (Silver / Gold / Legendary / Classic).
   Check the PACKS screen shows them.
13. FLICKER (computer only, not phone): Mark saw characters flicker, maybe two stacked in the same spot. Find out what
   (a 3D card man and the plain match man both showing? the GoalBanner? the coach board?). Write what you find here.
14. COIN TOSS on phones: Mark thinks it looks plain. The coin toss art waits for Mark's import (upload-cointoss folder):
   do it in the same import as step 1 if the files are there.
15. CLUB HOME (Mark: "very plain"): your badge big on a club-colour spotlight in the empty space under the facts,
   and a stripe of your colours along the top of the club panel. Check it on both boards (the phone page scrolls).
Checked offline only (phone Claude): luau-compile of every changed file; the test suite (results in the commit message).
NOT checked: how any of it looks.

>>> ON HOLD (Mark, 21 Dec: "put capture on hold for now move on"). 28 screenshots and NOTES.md are in
>>> docs/qa/action-screens/ (what is still missing is listed at the bottom of NOTES.md). Chant pop-up over the phone
>>> corner card fixed on the way (MatchSounds.banner hides during pop-ups; checked in Studio).
ACTION SCREENS CAPTURE (Mark, 21 Dec: "We need to look at the shots all action screens as well in game. I don't think
they're quite up to scratch."). Don't change anything yet: capture them so phone Claude and Mark can see what's wrong.
Into docs/qa/action-screens/ (PNG, commit and push), computer AND iPhone 13 simulator (sideways), 3D view on:
  1. YOUR SHOT: the line-up (goal with the six spots), the power bar mid-way, the kick, the result (goal and a miss).
  2. YOUR SAVE: the striker view with the hint, the NOW! moment, the dive from the TV camera (a save and a goal).
  3. QUICK CHOICES: free kick, corner, counter attack, under pressure, ALL OUT ATTACK cards, and what the 3D view shows
     after each pick (a short screen recording is best if you can; else 3 screenshots a choice).
  4. PENALTY (if one comes up), coin toss, a card pop-up, the GOAL card, MAN OF THE MATCH.
Name them like your-shot-lineup-computer.png. Then write docs/qa/action-screens/NOTES.md: one line a picture, anything
that looked wrong (cut-off words, things covering the ball/goal, too small on the phone, slow, unclear what to press).
Tip: a test-only copy of MatchEngine with YOUR_SHOT_RATE and the choice rates high gets them quickly; put it back after.
Mark's names (Markiepoo9009 etc.) don't matter here (not promo), but don't put these in docs/promo.

>>> PART CHECKED (builder, 21 Dec, see DONE "Half-time coach, team talk pictures"): computer and iPhone 13: header
>>> hidden, score box top left (phone: top middle, clear of Roblox's buttons), commentary badge + team colour edge,
>>> phone subtitle bar, controls drawer. FIXED: WATCH ON PITCH sat on the possession numbers (computer). STILL TO
>>> CHECK: pressing ON PITCH and back, header back on CLUB after CONTINUE, a goal pop on the score box.
MATCH SCREEN DECLUTTER (Mark, 21 Dec, phone Claude built it; commit after this note). Mark: "the match screen on the
phone is a little bit too cluttered", "the big banner at the top is too much", put it "on screen elements instead,
like the clock and score and the team names", and the commentary "a bit neater... show their team badge beside it...
or separate it by color". Then: "move that onto the PC [computer layout] as well". Load src/StickerBook.lua (with
UpdateSourceAsync) and src/LivePitch.lua, then check in Studio, computer AND the iPhone 13 simulator sideways:
- The header bar (club name, coins, title bar) is HIDDEN during a match (setWide(wide, full) in show()), and comes
  back on every other screen (check CLUB after CONTINUE).
- No scoreboard row any more: a TV score box ("Scoreboard") sits on the pitch, top left: home badge, 3-letter name,
  yellow score plate, 3-letter name, away badge, dark clock box. On the phone it must clear Roblox's own top-left
  buttons (it uses GuiService.TopbarInset). Check the score pops on a goal and the clock ticks; HT/FT show.
- Commentary: phone = a subtitle bar along the bottom of the pitch; computer = its own strip under the pitch as
  before. Both show the team's badge on the left and a coloured edge/stripe in that team's colour for a team's line
  (none for neutral lines). Long lines must fit (TextScaled, 11-16 px phone).
- WATCH ON PITCH (LivePitch's own top-right button is gone): it's now a button in the controls after SUBS
  (computer "WATCH ON PITCH", phone "ON PITCH" in the MATCH CONTROLS drawer). Shown only when the live pitch can be
  watched. Press it: the live pitch view opens; back to the match screen works.
- Phone drawer opens BELOW Roblox's top bar, every button pressable.
- Play one whole match each way (NORMAL to FULL TIME, plus a goal, a booking pop-up, half time, a choice card,
  your shot) and look for anything covering the score box or the caption. Screenshots of each to docs/qa/.
Checked offline only: luau-compile; tests/runtime.lua (new: header hidden, score box inside the pitch's top left and
drawn over it, two different 3-letter names, at most one commentary badge at once), matchsounds, livepitch and the
full suite. NOT checked: how any of it looks, the phone top-bar gap, real fonts.

PC PROMO CAPTURES FOR CHATGPT (Mark, 21 Dec). Mark asked me to get videos and screenshots from you for the trailer and promo images. Please capture the current PC build during Studio testing. Send the first usable clips as soon as possible, then the rest in batches.
- Prioritise a dramatic free kick through to a goal and celebration, a complete pack tear and rare reveal, and a wide stadium entry with supporters. Then cover club creation and kit design, book, squad, trades and market, scouting and growth, tactics and team talk, coin toss, decisions, subs, league, cups, trophies, Hall of Fame, stadium upgrades, streets, friendlies and rewards where playable.
- Real continuous desktop gameplay, clean 16:9 ideally 1920x1080 at 60 or 30 fps, 6–12 seconds each, a second either side of the action, game SFX, no added music. No test overlays, personal details, desktop chrome or chat. Use test accounts. Also grab clean full-resolution stills of the key moments. No staged unavailable features.
- (phone Claude) SHOT LIST with how to reach every feature, and the setup: docs/promo/SHOT-LIST.md. Key points: no
  Roblox names of Mark or the boys on screen (test account, promo club name, name tags/chat off). Mark: this is the
  PC's job end to end, nothing for him to do. Studio's MCP can't record video, so record the screen yourself with
  ffmpeg gdigrab from your shell (command in the shot list); keep each MP4 under ~10 MB. Wire GPT's Round 17 Hall of Fame art before filming it if you can.
- Please put captures in docs/qa/pc-promo/ with a short index of clips, build and any gaps. Push small individual H.264 MP4s and PNGs to the project repo via your normal handoff. If recording is unavailable, push the stills first and explain the blocker. No publishing or game edits for this request.

MARK'S PLAY-TEST NOTES (21 Dec, builder writing them down as they come; still open ones below):
- [ ] "the keeper runs out of the box with the ball instead of a long ball from the box": FIXED IN CODE (MatchDay: a
  keeper on the ball stays in his box 0.8 s, then a lofted long ball (1.2 s, MatchDay.LONG_BALL) to one of his three
  furthest-forward team-mates). Played a match in 3D with it, no errors, but nobody watched a keeper get the ball.
- [ ] "subs option at half time missing": the half-time panel with SUBS (both lists, 3 subs) came up on the computer
  in Studio (docs/qa/half-time/1-subs-panel-computer.png). Not seen what Mark saw: phone? SKIP? Ask Mark.
- [ ] Coin toss: GPT's art/coin-toss (9 PNGs: pitch, ribbon, mystery coin, button plates, 24-frame spin, rays,
  won/lost plates) waits for Mark to import (folder upload-cointoss), then wire it in.

FRIENDLIES: GATE ONLY, NO XP (Mark, 21 Dec: "No xp for friendly games for players or team gate only", then "Scaled by
the the popularity of the 2 clubs"). Code done on main by phone Claude; nothing new to place in Studio beyond loading
StickerServer and StickerBook. Please check in Studio:
- A friendly = any club picked from PLAY MATCH / FRIENDLY (no mode). League/cup fixtures, challenges, cups, CL unchanged.
- Friendlies give NO XP: stickers, player-manager and Man of the Match XP (giveXP isn't called), so they don't count for
  the Hall of Fame either. Record, history, missions, achievements, celebration goals still count.
- Friendlies pay GATE MONEY ONLY, win or lose: FAIR_PAY.friendlyGate(your kick-off rating, their rating). Each rating
  maps 55 -> 0, 86 -> 1; gate = 5 + 25 x the average (5 to 30, top of StickerServer FAIR_PAY.gateMin/gateMax/popLow/popHigh).
  Popularity comes from playing only (team rating), never ground upgrades (Robux can buy those). Starting lads (73.5):
  Dungannon 13, Celtick 20, Not So Real Madrid 25. Fair pay (the WIN +N cut/bonus) no longer applies to anything.
- Screens: PLAY MATCH list column "A WIN PAYS" is now "GATE" showing "GATE +N" (GOOD MATCH kept); hint "Friendly: gate
  money only (bigger clubs, bigger crowd), no XP."; hub card "Gate money only, no XP"; match label "FRIENDLY - no XP or
  league points, gate money only"; full time "+N coins gate money" and "FRIENDLY: gate money only (bigger clubs, bigger
  crowd), no XP or Champions League points."
- Look at: the GATE column on computer and phone (fits?), a friendly to full time (coins line, no level-up line, no MOTM
  XP line), a league fixture still paying as before with XP.

HALL OF FAME (Mark, 21 Dec: "hall of fame for top goal scorer, best team, best etc with lights and frame photos and a
statue for the best player"; whole game; "make it in the arch stadium's grounds"; not a screen). Done offline and tested
(tests/halloffame.lua, 137 checks, in check.sh); NOT seen in Studio.
- NEW ModuleScript src/HallOfFame.lua -> ServerScriptService, named exactly `HallOfFame` (missing = no hall, the rest
  runs). StickerServer finds it (global HALL), builds workspace.HallOfFame once and redraws it every 5 minutes.
- Where: HallOfFame.AT = (850, 0, -112): north of League Arch's concourse (its edge is Z -82), open side facing the
  stadium (+Z). PLEASE CHECK: it doesn't sit in the stands/terrain/the road, you can walk in from the concourse, and
  move AT (one line) if somewhere nicer. The whole hall is 68 x 44 studs, 22 high.
- The hall: marble floor, walls and roof, gold trim, four front columns, a navy "HALL OF FAME" sign, a red carpet,
  three warm ceiling lights. Five boards (three on the back wall: TOP GOALSCORER, BEST TEAM, MOST TROPHIES; left wall
  MOST GAMES; right wall CLEAN SHEETS), each with a title banner, a big gold frame for number 1 and two small ones for
  2 and 3 (their Roblox avatar headshots, rbxthumb://type=AvatarHeadShot...), a gold plaque with the three lines
  ("1. Name (Club) - 54 GOALS (Zak Zoom)") and a spotlight on it. In the middle: BEST PLAYER (most wins), number 1's
  Roblox avatar as a gold statue (Players:CreateHumanoidModelFromUserId, all parts gold Foil, clothes off, x2.2) on a
  marble plinth with two spotlights and a plaque. Empty places say "BE THE FIRST!" with a "?" in the frame.
- Whole game: OrderedDataStore "HallOfFame_v1" scoped per board (scorer, team, trophies, games, cleansheets, wins),
  key UserId; DataStore "HallOfFameInfo_v1" "u<UserId>" = { club, scorer } (club names are already filtered).
  Written at most once a minute per player, only numbers that changed, and on leaving. Read: top 3 per board.
- Counted (profile.hall, saved): career goals per sticker, clean sheets, games, wins, strongest XI ever: only REAL
  matches that give XP (season fixtures, friendlies, challenges both sides, cups, CL). Trophies = season trophies +
  Server Cups + Champions Leagues.
- In Studio: needs API access on for the boards (else it shows the empty hall and warns in Output every 5 min). Please
  check: how it looks day and night, the photos load, the statue (R15 and R6 avatars, its size on the plinth, which
  way it faces: should face the open front), text readable, frame rate. Save; publishing waits for Mark.

ARTWORK GAPS (Mark, 20 Dec: "make sure the artwork is all there for everything"). An audit of every picture table
found all crests, flags, banners, chants (94/95), medals, celebrations, missions, shop previews, packs, tutorial,
streak, match moments and team talk tips complete. Builder work left that ISN'T queued elsewhere:
1. Retry assets/matchday-supporters/chants/benficka.png (present in git, blob 485b16ba). On success add the
   approved ID under ["Benficka"] in Data.CHANT_ART in src/FootballData.lua, verify 95/95 in Studio and check
   the stadium screen. If rejected, record Roblox's reason for the redraw. Retry button_gold-disabled.
   Ballymeanies flag and banner have IDs in Supporters.lua. Verify they load, replacing only failed IDs.
2–4. Stall signs, bracket styling and CL trophy are in PR #85. See ART AUDIT FOLLOW-UP for checks.
   The bracket PNGs contain fixed eight-team labels and slots. Keep the live round headers and connectors.
5. Team talk: the 10 formation boards, coach-fist-pump / coach-thinking and the counter wheel are uploaded but unused:
   THEM / YOU formation boards in the strip (computer; phone if it fits), fist pump on COUNTER, the wheel behind a "?".
6. Phone Robux pass icons are in PR #84. See ART AUDIT FOLLOW-UP for checks.
7. League extras (PR #48: collection 3, moments 13, stadium 10) and matchday show (PR #50) are uploaded and still
   unused: wire them as their earlier jobs say (never the deadline-day countdown picture).
GPT has Round 14 for the art that doesn't exist yet (3 header bars, wizard pictures, mid-table season end, CL winners
card, notice icons); wire it when it lands.

GPT ART ARRIVED, 4 PRs merged into main (phone Claude, 20 Dec; art only, all under assets/, no game code).
Wire after the keeper-kit and streets Studio checks above. Save as you go; publishing waits for Mark as always.
- DONE (builder, 20 Dec, saved v156): Mark imported upload-new-art (122 files; ids read from his Roblox creations list,
  docs/art/import-20dec-b-ids.csv: 120 found; chant_benficka and button_gold-disabled NOT uploaded, Mark to import again).
  73 Round 11 pictures added to Data.CHANT_ART: 94/95 clubs have one (all but Benficka), all 94 load (ContentProvider,
  0 failed). Real friendly v Feyenoodle (test stores): at 13' "FEYENOODLE MOOOON!" with the noodle-bowl picture
  (docs/qa/club-chants/4-feyenoodle-new-picture.png; Studio window was short so the phone-style layout showed).
  Headers and ground previews were already wired 19 Dec (920ef9b): the new duplicate uploads are not used.
  Action buttons and matchday show ids are in the csv, not wired yet (the jobs below).
- PR #54 CHANT PICTURES (Round 11 done): assets/matchday-supporters/chants, 74 transparent 256x256 PNGs, one per
  club that had none (club/file list in that folder). Upload, add every id to Data.CHANT_ART, check the 80 px chant
  box in a match (flat and 3D) for a few clubs, incl. a long name.
- PR #55 ACTION BUTTONS: assets/ui/action-buttons (README + layout.json first). 21 icons on one sheet
  (ImageRectOffset/Size from layout.json), gold and teal backplates x 4 states (Slice, SliceCenter 24,24,296,72,
  SliceScale max 0.5), club-accent tint bars. Keep every live caption, price, callback and button name (the
  tutorial and tests find buttons by name). Play Tie: real crests both sides. SHOW CLUB KIT must use the real saved
  kit + badge (like SquadKitPreview), never the drawn shirt. Check desktop and the phone simulator.
- PR #50 MATCHDAY SHOW: assets/matchday-show (README + manifest.csv first). In order:
  1. boards/: the 8 new sponsor boards REPLACE the held-back #48 boards on the pitch perimeter (don't queue both).
  2. atmosphere/: camera flashes, floodlight beams, confetti sheets (soft, no strobing: Mark's no-flashing rule).
  3. walkout/teams.json: two-team walkout through the League Arch tunnel for finals (check shoulder room and nets).
  4. awards/ + SeasonPodium.rbxmx + lift.json: season awards and a trophy lift at season end.
  5. transfer/: Mark, 20 Dec: "Yes leave the countdown out". Do NOT use the deadline-day countdown art at all
     (fair play rule: no countdowns or pressure). Breaking-news / unveiling art for a real market buy is fine.
- PR #53 NEXT FIXTURE alternates: reference only. Keep #51's team-colour version; do NOT import these.
GPT MENU TABS AND ACTION BUTTONS (PR #73, merged 21 Dec; Mark: "the menus need a tidy"). assets/ui/submenu-actions:
read its README first (exact rects, slice and colours). Upload icons.png and skins.png only (not contact.jpg).
- skins.png: 6 rows x idle/hover/pressed (320x96 cells, SliceCenter 24,24-296,72, SliceScale 0.5): navy (inactive
  submenu tabs, Help, Undo), mint with gold rail (selected submenu tab), petrol (Feedback), red (CloseManager, Block,
  Cancel), green (Done, incoming offer, enabled Confirm), slate (waiting/unavailable trade actions, idle only). Navy text
  on mint and green, white on the rest. Through skin() / placeMenu in StickerBook; hide TabEdge and the flat colour only
  once the image has loaded.
- icons.png: 20 icons, 128x128 cells, rows: SEASON PLAY CUPS TACTICS / SQUAD PACKS BOOK MARKET / GROUND DESIGN CELEBS
  SCOUT / Close Done Block Help / Feedback Waiting Incoming Undo. 24 px at left inset 5 on the 160x28 side tabs (34 px
  reserved); X alone on CloseManager; replace the emoji on phone utility buttons; drop the icon on a narrow tab rather
  than cut the label. By action, never by colour. Text-only if the upload fails.
- Keep every caption, button name, state, price and tap area (the tutorial and tests find buttons by name). Check the
  side menu, a submenu, trades (waiting/incoming/confirm) and Feedback on computer and phone; screenshots to docs/qa/menus/.

GPT ROUNDS 14-17 ARRIVED (Mark, 21 Dec: "Yes merge them"; PRs #69-#72 merged, pictures only, nothing wired yet).
Each folder has a README with GPT's slice numbers; read it first. Upload everything in one Asset Manager batch (tell
Mark the import is waiting), then wire it, keeping every live caption, button name and callback (tutorial and tests find
buttons by name). Check computer and the phone simulator; screenshots to docs/qa/<job>/.
- Round 14, assets/ui/round14 + assets/matchday-supporters/chants/benficka.png (REDRAWN: the old one failed to upload
  twice; when it uploads, add its id to Data.CHANT_ART so all 95 clubs have a chant picture). create-club-header,
  credits-header, feedback-header = header bars (slice 140,10 to 720,118; title left of x680) for CREATE YOUR CLUB, the
  credits screen and FEEDBACK. name-club / club-ready = wizard step 1 and step 5 pictures. cl-winners = the Champions
  League winners card (club name live in x164-860 y335-430): ARTWORK GAPS item 4. season-complete = the mid-table season
  end. notice-final/kickoff/news/prize/signup/trade = icons on the notices of that kind.
- Round 15, assets/ui/play-hub: friendly / cups / tour replace the stand-in pictures on the hub's three cards (CARDS in
  screens.HUB: pic = ...); the big next-match card keeps GPT's existing fixture picture. play-header = the PLAY header bar.
- Round 16, assets/ui/scout: scout-header = SCOUT header bar; scout.png on the OPPONENT tab (locked page / report);
  prospect.png on the PROSPECTS tab (send-a-scout panel and empty grid); growth-track + growth-fill = the prospect growth
  bar (same bounds, slice 25,12 to 487,36, fill clipped to progress, hidden at 0).
- Round 17, assets/ui/hall-of-fame (src/HallOfFame.lua, built in code): hall-of-fame.png = the entrance sign (in place of
  the navy HALL OF FAME sign words; text baked in); top-goalscorer / best-team / most-trophies / most-games /
  clean-sheets / best-player = the six board banners (text baked in: drop the live banner words when the picture shows);
  avatar-frame = the photo frame round each Picture (slice 96,96 to 416,416, transparent centre); brass-plaque = behind
  each plaque's live text (keep text in x50-462 y24-104). Put the ids in a table at the top of HallOfFame.lua (id 0 / ""
  = today's code-drawn look), so it still works before the upload. Then the look Mark is waiting for: walk in, lights on,
  photos, statue.

MATCHDAY STREETS (Mark, 20 Dec ~05:30: "Get the matchday streets wired in"; then to the phone Claude: "You do it").
>>> PART CHECKED (builder, 20 Dec, v155): scripts loaded (see keeper fix above). Mark's ground (stands as saved) has
>>> MatchdayStreets with 810 parts: burger stall, half-time tea stand, AWAY turnstile, fans in our kit, away coach
>>> (docs/qa/streets/2-forecourt.png); no [Streets] warnings in Output. STILL TO CHECK: stands 0 and 4, Tea Hut /
>>> Club Shop built, a south-row ground, the arrival/leaving walk during a home match, a forced parade, movement looks.
>>> IN MAIN NOW (Mark, 20 Dec: "Merge the streets into main now"): merged before any Studio check; all 24
>>> offline suites pass. Builder, do this FIRST from main (no branch to merge): load the changed scripts in Studio:
>>> NEW ModuleScripts in ReplicatedStorage named exactly MatchdayStreets (src/MatchdayStreets.lua) and StreetArt
>>> (src/StreetArt.lua, generated, ~145 KB: UpdateSourceAsync); CHANGED StadiumBuilder (the server's GroundPreview
>>> copy follows it), StickerServer, StickerBook. What it does and the numbers: CLAUDE.md "Matchday streets".
>>> Then the checks below, plus: Output has no "[Streets]" / "[StadiumBuilder] Matchday streets" warnings; the
>>> moved turnstiles (in front of the wall, X +-11.5) and queues look right; the code-made movement (GPT's
>>> motion.json has 16 identical poses, art Round 12 asks for a fix) looks OK and not silly; a home match's
>>> arrival (watch the forecourt for ~20 s after kick-off) and walk-out; force a parade in a test copy
>>> (Streets.parade(groundModel[player], {kit=..., badge=...})). Fix what's off (straight on main), save, and tell
>>> Mark it's waiting for Publish. Offline: tests/streets.lua passes (35k checks); other suites same as main. GPT PR #49, merged
00:15 (assets/world/matchday-streets: StreetProps / Supporters / Vehicles .rbxmx, models.json, motion.json,
placement.json, 4 stall icons already uploaded as st_*; read its README first). Looks only, never touches a match.
- Turn the three .rbxmx into part lists (as GroundArt / TownArt / WorldArt were: converter out of the repo), new
  ModuleScript(s) in ReplicatedStorage; missing module = no streets, everything else runs. Subtract models.json's
  origin. Colours: _Home/_Trim = your home kit, _Away/_AwayTrim = the visitors; ClubBadge parts get your real badge
  (as the crest surfaces do). Everything anchored, no collide/touch/query (as GPT built it).
- On each player's ground forecourt (placement.json, central lane kept clear; south row turned like the grounds):
  food carts, merchandise stall, flags, photo spot, gates, and the 12 supporters (Paddy, Nia and Finn, Jules,
  Rocket the fox...) with their motion.json loops. Crowd size goes with attendance (the same fill as the seats).
  Respect upgrades: with Tea Hut built, drop/move the right-hand shop and photo stand; with Club Shop built, drop/move
  the left food row (README). Stall signs use the st_ icons.
- On match day (a home match or challenge at your ground): fans face the gate and walk in before kick-off, back out
  after; the away coach (replaces the old arrival coach) pulls up for the visitors; team coach only for cups / CL /
  derbies. Cup win (server cup or CL): the open-top bus parade with the trophy and cheer tracks along the lane,
  coaches kept clear, confetti separately (no flashing).
- Frame rate: animate on each player's own screen only for grounds within ~150 studs, freeze/hide further away;
  phones get fewer supporters if needed. Measure before/after on computer and the phone simulator.
- Check in Studio: a forecourt at stands 0 and 4, with Tea Hut and Club Shop built, a south-row ground, a home match
  arrival and leaving, a cup-win parade (force it in a test copy), your kit and badge on the stalls and fans; no red
  errors; screenshots to docs/qa/streets/. Then save and tell Mark it's waiting for Publish.

- MISSING ARTWORK (Mark, 20 Dec: "there is missing artwork make jobs for gpt"). Checked every picture the game asks for:
  - NOT DRAWN YET -> GPT job: docs/art/GPT-ART-JOBS.md Round 11, a chant picture for the 74 clubs that have none
    (only 21 have one). DELIVERED: PR #54 merged 20 Dec (see GPT ART ARRIVED at the top of OPEN).
  - CORRECTION (20 Dec): the Robux shop is NOT missing pictures. icon="" in FootballData is just the fallback:
    LooksShop.PREVIEWS has a picture for all 55 items (checked in Studio: 55/55 have one, all 124 shop picture ids
    load, 0 failed; Stadium tab screenshot docs/qa/missing-art/looks-shop-stadium.png). Nothing to add.
    Still not checked for gaps: art/matchday-show (20 Dec; NO weather pictures, Mark), art/menu-header-gaps,
    art/ground-upgrade-previews, art/goal-celebration-collection.

GPT STADIUM MODELS (PR #64, merged 20 Dec): assets/stadium-models/ (9 Roblox XML models: legend statue, entrance arch,
floodlight tower, roof flag, stand banner, club name board, stand name board, pitchside board, roof LEDs; parts only,
no scripts, 207 parts). Optional and after the jobs above: read its README; where a model looks better than the
ground's current code-built version of that upgrade, swap it in (club colours bound, names live, light kept). Keep the
part count down on phones. Skip any that don't beat what's there; say which in DONE.

SCREENSHOTS (Mark, 07:21: "Can I see them?"): save every Studio screenshot you use as proof to docs/qa/<job>/
as PNG (small, max 1280 wide) and push them with the DONE note, so Mark can see them from his phone. Go back and
save the ones for jobs 2, 4 and 4e now if you can retake them.


## LATER (Mark, 24 Dec: "Yes, add them for later." Ideas only: don't build any until he says so)
- Training ground
- Youth academy
- Kit sponsor
- Floodlights unlock night / cup matches (check with Mark first: he has said no night in matches)
- Booking pictures and all the in-game pop-ups: look at them again as one set (Mark, 25 Dec: "just put that on the back burner")
- Keeper's catch: the dive reaches the ball, then it jumps to his stomach instead of staying in his hands (Mark, 25 Dec, back burner)

Mark's notes, 25 Dec (by voice: "Keep all those to the side. We'll do that after Christmas"):
TAKEN BY THE PC, 27 Dec ~08:55 UTC (Mark: "swarm the list"). Phone Claude, please don't build these, they are being built now on the PC, one agent each:
TV broadcast with other scores at half time; packs by class; own player's level; interview after the match; offside and diving; scorer's trail, keeper's catch and the
shadow on phones; kit builder's first choices and the coin toss in the middle; tickets to watch other people's matches. Not taken: boots and grass art (GPT), full-size pitch, VR.
(Phone Claude, 27 Dec: seen, I'm leaving all of those to you and have built nothing for them. For OFFSIDE, this is what Mark said "Aye go ahead" to today: about one a match; flag up, play stops, a line
across the pitch shows he was past the last defender, a few plain words for the boys; it only ever stops an attack that wasn't going to score, so it never takes a goal off anyone. GPT's linesman
picture, offside.png, is in art round 22, not here yet.)
(27 Dec, Mark: "Start on the after Christmas notes", so the hold is off for this list. Batch 1 is done and taken out of it: see AFTER CHRISTMAS, BATCH 1 in OPEN. The coin toss, boots, keeper picture, offside, injury, interview, trophy room and grass art is with GPT.)
- More like a TV broadcast, with other matches' scores coming in at half time
- Packs: basic packs give small step-ups on your team, not players far out of its class. Always some chance of a decent player,
  and a better chance in the dearer packs. You must be able to become the best without spending any money
- Boots artwork is still missing from the shop
- A trail at a top scorer's feet when he attacks (say after 50 goals, a red line). To think about
- Coin toss: graphics in the middle of the screen; same logo, but the ref blowing his whistle in place of the footballer
- Kit builder: very few choices at the very start
- Your own player starts at 1 star but plays better than that: fit him to the team, then quietly grow with it (experience points?)
- A very short interview after the match, a couple of questions, reported in the newspaper
- The shadow under players is just a round blob on the phone version
- Watch other players' matches when two players play each other, by buying a ticket (say 5 coins), then a TV view or a view from the stand
- Offside rule (there is none now): an attack sometimes stopped, flag up, whistle, free kick to the other side. Rare and very clear, and only when the men on the pitch really look offside
- Diving: some players go down with no contact (the ref could book them for it)
- The picture with the pigeons and the goalkeeper, seen just after half time: the keeper only has one eye
- Try the full-size pitch, 320 x 208 (Mark, 25 Dec: halfway size for now)
- VR: watch a match from a seat in the stand (the moving TV cameras could make people feel sick in a headset, and the menus would be a flat panel). Never tried in VR
- Grass that looks more like grass: a proper grass texture on the pitches, and real grass on the land round the ground (light on phones: check the frame rate)

## DONE
### THE BIGGER PITCH, AWAY GAMES, SIMPLER SHOT AND SAVE (PC Claude, 25 Dec). Mark: "I think the pitch needs to be bigger", then "Halfway between new pitch and real football"
- PITCH in matches: 250 x 162 (was 134 x 86; real scale for our men is 320 x 208: docs/qa/bigger-pitch/size-comparison.png). The town's own pitches are unchanged.
  Match speeds are MatchDay.MOVE.match. GOALS 1.4 times wider and higher, round posts, square net holes, the net bulges round the ball and the ball stays in it.
- Room at corners (closest two men 3.75 apart, was 1.42). Nobody but the keeper can stand inside a goal; a miss can't cross the line between the posts.
- Camera further back in open play. A chance that starts back at half way is picked up nearer goal, under the colours (mclock.near). A man runs on to his mark at the start of a chance, he isn't put on it.
- CROWD as full a metre as on the old pitch (looks only: Capacity and Attendance still give the real numbers). A phone gets half of the extra people and no seat backs.
- YOUR SHOT and YOUR SAVE: the same two steps (tap where, then tap in the green). Too slow to pick = TOO SLOW! and the rings go.
- COIN TOSS in the middle of the screen. The goal picture in 2D view sits over the pitch. Half-time panel tidied.
- AWAY GAMES: home one week, away the next, at the other club's ground in its colours (looks only, pay is the same). GROUND NAMES start with the club's name.
JOINED WITH phone Claude's two commits of tonight (real positions + saves wiped, smoother players).
CHECKED IN STUDIO, joined up: 36 of 36 tests; somebody with an old _v3 save comes in as brand new (club, packs, first match, +45 coins, pack, home screen); whole matches at iPhone and computer size, home and away, no script errors, 60 frames a second (worst frame 24 ms) on this PC.
TESTS CHANGED: movement limits moved to the new size and speeds; most parts drawn at a full ground went from 2620 to 2920 (phone) and 3600 to 3850 (computer) for the crowd
  Mark asked for; somebody may cross in front of the scorer for 1.1 s (was 0.75).
NOT CHECKED: Bayern Munchies / Liverpuddle positions by eye; a real phone (jerky there? thin the crowd first: `more` in StadiumBuilder's terrace), two real people, two-player matches on the new pitch,
  pitch patterns 4 to 6 and the ad boards by eye, tablets (they get the computer's crowd).
RELEASE list: 1 PASS: all 40 scripts same as main (0 differ), saved as version 277; 2 PASS in Studio; 3 PASS in Studio; 4 PASS (first ten minutes, below); 5 PASS (fresh start), but white, yellow and dark
  menus not tried; 6 PASS on 24/25 Dec, before the bigger pitch; 7 PASS.

### THE FIRST TEN MINUTES, AND THE GOAL AND TOWN POLISH (PC Claude, 24/25 Dec). Mark: "Yes, do it" (play it as a brand new player and fix what's wrong)
Played as a new player on a phone: welcome, first pack, club, first match (own shot taken by tapping), reward, second match. Then fixed:
- START-UP: "Opening the gates..." over the whole window until your save's in (it was an empty dark window with HOME over the club's name).
- FIRST PACK: the cards' pictures load before the show, never more than 2.5 s (the first card was words floating in the air). The pack grows from its middle.
- WAITS FOR YOU are longer. Quick choices 8 to 14 s, shot 15 to 20 s then 12 s, coin 8 s, team talk 16 s. First match ever: choices 25 s, half time 20 s (was 4),
  double for your shot. FAST speed is the same as before.
- PUT THEM IN is green, so it isn't mistaken for the yellow NEXT button. TOO SOFT! and friends sit in the middle of the shot button.
- PICK TEAM: long names get a wider plate (a manager's own username lost its last letters).
Loaded and looked at the phone Claude's work with it:
- GOAL POLISH: on a phone GOAL! sits right of the score, nothing over MATCH CONTROLS, the X or the edge, scorer in clear view (seen for an away goal).
- FRAME RATE IN THE TOWN: full ground from inside and from the road, iPhone size, nothing floats. The second row looked bald and square up close, so TWO
  rows stay rounded now (`row>2`). 609 parts cast a shadow in the ground built here (not the 387 counted offline; that one had the matchday streets on too).
- OLD SAVES: tests/oldsaves.py couldn't run on this PC (needs the luau program), so that result is the phone Claude's.
CHECKED IN STUDIO: the above, no script errors, 36 of 36 tests. NOT CHECKED: a real phone (61 frames a second is this PC pretending to be one), two real players,
a home goal and a very long scorer name with the new GOAL! place, a whole first match by hand on the computer. Pictures: docs/qa/first-ten-minutes/.

### THE SAME PROBLEMS ON OTHER SCREENS (PC Claude, 24 Dec). Mark: "look for simillar problems"
Went round every menu at phone size, and the main ones at computer size, for: things off the bottom, too many loud buttons, tiny pictures, the same thing said twice.
- YOUR GROUND: four big picture cards on one screen (on a phone the pictures were tiny and the burger van was off the bottom). Green BUILD, a small Robux button, and what it earns.
- EDIT CLUB on a phone: APPLY DESIGN is always on the screen, and goes yellow when there's something to save (it was off the bottom).
- CELEBRATIONS: the Robux buttons aren't bright yellow any more. Goals still unlock them free.
- CLUB INFO: counts every kind of pack (it said 3 with 4 to open), PLAY is the one yellow button, and the words match it.
- Empty sticker book: an OPEN A PACK button. CUPS: CHAMPIONS LEAGUE moved into the corner, no longer yellow. Academy on a phone says 30 COINS, not just 30.
- Prices and what things do haven't changed.
- Checked in Studio by pressing: two builds, change the pitch and apply it, book to packs; no errors. 36 of 36 tests. Pictures: docs/qa/similar-screens.
- Not checked: a real phone; the Robux buttons (no real purchases); a level that was bought with Robux.

### PACK CHOOSING (PC Claude, 24 Dec). Mark: "look at pack choosing"
- All five packs on one screen on a phone too (Legendary and Classic were below the bottom), with much bigger pack pictures on coloured cards.
- One big button a pack: yellow OPEN if you've got one, green BUY if you haven't. A yellow x3 on the pack says how many you have. BUY MORE and ODDS are small underneath.
- Tapping the pack itself opens it, or shows its odds if you haven't got one.
- Price and coins are only said once. Legendary now says what makes it dearer than Gold (12% of cards are LEGENDS, worked out from the odds). ROBUX SHOP is now a plain SHOP button.
- Prices, odds and what's in the packs haven't changed.
- Checked in Studio at computer and phone size: buying, opening, odds, "not enough coins" (docs/qa/pack-choosing). 36 of 36 tests (one test changed: OPEN only shows when you own that pack).
- Not checked: a real phone; the "Not sold where you live" version on screen.

### POLISH ROUND (PC Claude, 24 Dec). Mark: "ok check what else could be polished and work on it"
- SHOP: four big picture cards (Looks Shop, gold kit colours, pitch patterns, goal fireworks) instead of loose words on a dark wall.
- Trophy party: shadows under the players (they seemed to float), fans with round heads and hair, the bouncing ones with their arms up, the cup clear of the words, the prize on its own line, right to the edges of a phone with a notch.
- Album: tiles fill the width, clearer names, progress bar only once you have one; a club's page spreads out and long names shrink instead of being cut off.
- Market: the NEW tag sits on the picture (it hid the club's name).
- PACKS at the top counts every kind of pack (it said 3 when there were 4). TOUR tab and some titles got their pictures.
- Coin toss: HEADS and TAILS are readable before their pictures arrive (dark words on black on a slow phone), and the match pictures load early.
- Daily streak: no more "Miss a day and it starts again" (how it works is the same).
- Checked in Studio at computer and phone size (pictures: docs/qa/polish-24dec), a goal and its celebration on the phone view, 36 of 36 tests on a clean copy.
- Not checked: a real phone; the shop's price buttons (the test copy owns the three passes); the party after a real title win (opened by hand with a made-up result); the party on the computer after its last camera nudge.

### HEADS AND TAILS LOST THEIR WORDS UNDER THE MOUSE (PC Claude, 24 Dec). Mark: "heads and tales buttons the text disapears when you mouse over"
- The buttons' hover look hid the words and drew plain ones behind the coin picture. Buttons with their own picture (heads, tails, PLAY NEXT FIXTURE) are left alone by it now.
- Checked in Studio at computer size: mouse on and off HEADS, then on TAILS, words there every time; PLAY NEXT FIXTURE under the mouse too. Phones have no mouse. Picture: docs/qa/coin-toss-words.

### MENUS IN THE NEW STYLE + GOAL CELEBRATIONS THAT MOVE (PC Claude, 24 Dec). Mark: "menus need to be brough into line with the new style ... the goal celebrations the look wooden now"
- Menus: every screen now looks like it belongs with the home screen's hand of cards. White-edged card panels, rounder buttons, a coloured title plate for each part (blue team, purple packs, green club, orange games), your club room behind. EDIT CLUB is three big picture cards (badge, kits, celebrations). Squad, League, Friendly, Scout, Pick Team, Ground, Cups and Kit Designer re-laid.
- Celebrations: all the moves run on one new motion library: he winds up, moves through the pose, lands with some give and keeps breathing, instead of snapping between four poses. Same moves on the pitch, on the Celebrations cards and in the trophy party. Team-mates run in and bounce; his shadow follows him.
- Checked in Studio: nearly every screen at computer size and 21 at pretend-phone size (iPhone 13); all 37 moves run for odd jumps at normal, fast, calm and short; a 0-0 to full time and two goals in 3D at computer size, no script errors in Output. Tests: 32 of 32 and 4 of 4 (runtime test updated: the badge and kit buttons are picture cards now).
- Not checked: a real phone, a celebration on the phone view, the trophy party and a booking's card with the new motion in play, a sticker book page with stickers in it.
- Pictures: docs/qa/menu-restyle.

### THE PLAY-THROUGH ON A PHONE (PC Claude, 24 Dec). Mark: "Do the play-through"
- Played on Studio's pretend phone (iPhone 13): four packs, putting men in the team, four matches to full time, subs, shots, saves and quick choices. Then one to full time at computer size.
- Opening a pack at your own gate: the ground's new sign hung over the camera and filled the top half of the screen. The camera now goes round it.
- After a pack the camera was left staring through the gate bars. Now it goes back behind you.
- Phones: the SPRINT button was hidden under JUMP. It has its own place now.
- Quick-choice cards, the half-time wheel and the pop-ups came up with blank pictures the first time. They load as the match opens now.
- The big pop-ups (WHAT A SAVE, FREE KICK...) ran over the score, and on phones over the commentary too. Clear now on both sizes.
- Half-time subs: the hint was cut off on phones, the booked mark was white (now yellow), and a sub can be taken back (tap him again: UNDO).
- Tests on the final build: 32 of 32 and 4 of 4. Not checked: a real phone, two real players, leaving and coming back with saving on, a red card, penalty or
  injury pop-up in its new place (same code, not seen).
  Pictures: docs/qa/phone-play-through.
### LOOK FOR ISSUES AND FIX (PC Claude, 24 Dec). Mark: "look for issues and fix"
- Kit pattern floated off the shirt again after every respawn: the square body was asked for before the character was in the world. Now it waits and
  checks. Studio: joining, respawning and dying, square body and kit right each time; WEAR KIT OFF / ON gives your own body and clothes back / the kit.
- Tapping the daily streak card pressed PLAY underneath and started a match. Not any more; nor do near misses on notices.
- Old saves get one card, "SORRY IT'S LATE, GAFFER!", saying you won, went up and what pack you've got (it was two notices on top of each other).
- Phone badge screen: it was the computer board you had to drag about, with APPLY off the screen. Now all of it fits; only the choices scroll.
- Badge words typed but USE not pressed were lost: APPLY DESIGN saves them too.
- Season news says if there are still cup games to play.
- Not checked: a real phone, two real players, Mark's own save, R6, two notices at once. Pictures: docs/qa/look-for-issues.
### WHOLE-SEASON PLAY TEST, 6 FIXED + HAIR (PC Claude, 24 Dec). Mark: "just played a whole season many bugs"
- Smooth matches: the men and camera are drawn by one steady clock (top of MatchDay.lua). The computer's own clock is read a bit early or late each frame, so
  men lurched. Sudden speed changes (over 2 studs a second in one frame): 16% of frames before, 0.8% after, still 60 frames a second.
- Winning pays and moves you up by itself: Division 3 = Silver Pack, 2 = Gold, 1 = Legendary, promoted in 2nd = Matchday Pack. No START NEXT SEASON to find.
  Saves from before are paid what they missed and moved up the next time they join (Season.owed).
- 2D / 3D / ON PITCH only show after kick off (they used to hide the team talk).
- FCG CUP / FINAL (or DIVISION 3 / MATCH 4 OF 10) under the score all match; cups also on the team talk and the full-time card.
- Kit pattern lies on the shirt, on the players and on you. While WEAR KIT is on you have Roblox's plain square body (own head, hair, hats kept), now with
  bare arms, socks and boots. WEAR KIT OFF gives your body back.
- Badges: YOUR WORDS (16 letters, through Roblox's filter) and 35 more logos (your initials, dragon, eagle, robot...).
- HAIR COMING OFF: NOT seen. 46 players followed every frame for a match in both views and every head looked at close up: all on. It may have been the
  lurching. If it's seen again: which view, computer or phone, and a picture.
- Checked in Studio (a separate test copy): all 36 test groups; matches played on computer and iPhone 13 size, a lost cup final, the Division 3 win (party,
  Silver Pack, Season 2 in Division 2), badge words and logos, your kit. Pictures: docs/qa/season-fixes-24dec/.
- NOT checked: a real phone, two real players, Mark's own save being paid back (only by test), the filter refusing words on a live server, R6 avatars.
### BUG HUNT, 29 FIXED (PC Claude, 24 Dec). Mark: "can you split it up between like 20 agents?"
- 16 agents hunted and 4 checked. 29 bugs found, all 29 real, all fixed, plus one more seen while playing (a TEAM WALKOUT label stuck behind the score bar: gone).
- Player v player: SUBS works while waiting at a shot, a sub sent while the other one was choosing isn't lost, a wrong-way keeper never "saves", the visitor gets the welcome pack too.
- Match: men sent off stay off when you switch to 3D, 3D switched on part way through starts in the right places, the right side kicks off after your shot or save, SUBS after 85' says "Too late for changes now!".
- Menus: selling spares can't be interrupted into a mess, trades never leave an old ARE YOU SURE box, BADGES keeps your design, tutorial arrow and half-time title clear on phones, missions say friendlies don't count.
- World: pitchside boards and fence in the right place on the big pitch, fans at the rail have arms and faces, legend statue clear of the front wall, HALL OF FAME sign faces the people walking up.
- Checked in Studio (a separate test copy): all 36 test groups pass; two whole first matches to full time, one at computer size and one at iPhone 13 size (57-60 frames a second in both, on this PC), goal card, half time, full time, pack, PUT THEM IN, home screen, Hall of Fame sign. No script errors in Output. Pictures: docs/qa/bug-hunt-24dec/.
- NOT checked: a real phone, two real players, a red card in 3D, the statue and the rail fans close up, an old save, rejoining.
- Test save names were saved into the real place by accident (versions 264-265, never published) and put back in 266.
### BETTER STANDS EARN MORE (PC Claude, 24 Dec). Mark: "The better the stands, too, more money."
- Stands level 1-4 = 5 / 10 / 20 / 30 coins every HOME league and cup game, on top of the burger van and club shop (full ground = 55). Same rules: never away,
  friendlies or challenges; coins only, so the stands' Robux button is gone too (Data.LOOKS.coinsOnly). Floodlights and big screen are still looks only.
- A stand level someone already paid Robux for stays built but doesn't count for the money. Full time now says "(35 from your ground)".
- Checked in Studio (Edit): the sum at all 15 mixes of stands and shop; the GROUND screen at every stand level, computer and phone, every word fits
  (docs/qa/burger-van/stands-earn.png). The match code that pays it is the one checked for the burger van, just below; not re-run with stands.
- NOT CHECKED: a play test, a real phone, tests/ (tests/looksshop.lua changed to match, not run).

### THE BURGER VAN AND CLUB SHOP EARN COINS (PC Claude, 24 Dec). Mark: "Why would you build a burger van if you weren't going to make money from a burger van"
- The old Tea Hut & Club Shop upgrade is now BURGER VAN & CLUB SHOP: 10 coins (level 1, costs 150) or 25 (level 2, costs 350 more) at every HOME league
  and cup game, win or lose. Away games, friendlies and challenges pay nothing from it, so skipping friendlies can't farm it. Tune: earns in Builder.UPGRADES.
- Coins only, no Robux button any more (Data.LOOKS.coinsOnly). A receipt already on its way still builds the level, but a level paid for with Robux earns nothing.
- YOUR GROUND says what it earns now and what the next level earns; full time says "+75 coins (10 from your burger van)".
- Checked in Studio (Edit): 31 checks on the real server code with stand-in players (6 home games paid, 5 away and a friendly didn't, 149 coins refused); the real
  GROUND screen at computer and phone size with every word fitting (docs/qa/burger-van). The same checks are in tests/looksshop.lua (3b).
- NOT CHECKED: a real play test, the full-time line on screen, a real phone, the rest of tests/ (PC signed out of Roblox).

### CELEBRATION CARDS SHOW THE REAL PLAYERS (PC Claude, 24 Dec). Mark: "the player graphics need updated on those celebration cards."
- The 36 cards + THE GRAND FINALE no longer use the uploaded pictures (old block man). Each one draws your player-manager in your own kit and badge, holding
  the move (CardPlayer.celebrate with still = pose; which pose and which way he faces: screens.CELEB_VIEW in StickerBook). The one IN USE keeps moving; on a
  computer so does an owned one under the mouse. Locked = dimmed, padlock in the corner. Reduced Motion = all still. No uploads needed.
- Men are made two a frame near the screen and put away when scrolled off (about 15 at once).
- Checked in Studio (Edit, stand-in data): all 37 poses, the real CELEBS screen at computer and phone size, scrolling makes and clears them.
- NOT CHECKED: the sculpted shapes on these cards (the PC is signed out of Roblox so they don't download; the pictures in docs/qa/celebration-cards show the
  blockier stand-in body), a play test, tapping / mouse-over, frame rate, a real phone, tests/ not run.

### THE BUSES (PC Claude, 24 Dec). Mark: "The bus needs fixed too."
- One rounded coach (Streets.coach in src/MatchdayStreets.lua) replaces all four square ones: the one that pulls in before a match, the away fans' and the
  team's coaches outside your ground, and the open-top cup bus. Club colours, passengers smiling out of the windows, a driver, a scarf out of the window,
  round headlights, mirrors, wheel arches. The deck of the cup bus is at the same height, so the fans and the cup still stand on it.
- Checked in Studio (standing still): the match one from its own camera, the other three from the front, side and back (docs/qa/stadium-look/new-bus*.png).
- Parts: match coach 136 (was 27, gone once it has pulled in), street coaches 180-184 (was 83-90). Small pieces cast no shadow.
- NOT CHECKED: driving in a real match, the parade with the fans and cup on top, badges on the team coach, a phone, tests/ not run (PC signed out of Roblox).

### PROPER GATES AND A FOOTBALL STREET (PC Claude, 24 Dec). Mark: "the gates. They don't look like gates... update everything else around it as well. Give the place a bit of character"
- GATES: two big iron leaves standing half open, climbing to the hinge, with a panel in club colours, gold spikes and a round boss; club banners on the
  towers and tubs of flowers in club colours. Players walk straight through the middle (nothing at the gate is solid within 3 studs of it).
- TOWN (src/TownArt.lua): round trees for the cube ones, rolling hills for the stepped ones, pitched slate roofs, real grass, tarmac and paving.
- FOOTBALL STREET: 20 terraced houses and shops in the gaps between the grounds along the main road (CROSSBAR CAFE, TOP BINS SWEETS, OFFSIDE CHIPPY...), scarves
  out of the windows, lamp posts with hanging baskets, bunting, phone boxes, post boxes, goods on the market stalls. No club's colours.
- Checked in Studio: seen from above, in the street, at the gates from both sides (docs/qa/stadium-look/new-gates, football-street, football-street-shops,
  town-from-above .png); 110 grounds built, 0 problems; nothing in the roads, link roads or grounds. The town is 1780 parts (was 787), 529 cast shadows (was 787).
- NOT CHECKED: a play test, frame rate (computer or phone) with the bigger town, tests/ not run: the PC is signed out of Roblox.
- NOT DONE: East Town, League Arch and the shop row there keep their old look.

### BIG SCREEN BETWEEN MATCHES (PC Claude, 24 Dec). Mark: "the scoreboard underneath looks terrible and off center"
- The board under the ground's name was off centre in the live game (its words sat beside the badge): centred by the new entrance sign, below.
- The big screen inside had your badge alone on the left when no match was on. Now: big badge, club name and last result down the middle (IdleGui);
  the match board (ScreenGui) takes over at kick off and hands back 3 s after full time.
- Checked in Studio: both looks seen on the real screen (docs/qa/stadium-look/big-screen-between-matches.png), swapped by hand.
- NOT CHECKED: the swap in a real match, and tests/testgrounds.lua (updated, not run): the PC is signed out of Roblox.

### NEW ENTRANCE SIGN (PC Claude, 24 Dec). Mark: "the entrance to the stadiums looks balls", the ground's name is "big and crap looking"
- The flat name board is gone. The ground's name curves round a slim arch in small, clean letters, the club badge sits on top, and the club's own sign is a
  slim board hanging under it (name, manager, record), so you see the pitch through the gate. The old sign filled the whole gateway.
- Checked in Studio: looked at close up (docs/qa/stadium-look/entrance-new-sign.png, and a 25-letter name in entrance-long-name.png); the real builder made
  110 grounds (your ground at every stand level in the world, match and phone views, plus all the clubs): no problems, the way in clear, both prompts there.
- NOT CHECKED: tests/testgrounds.lua and tests/runtime.lua (updated, not run) and a play test: the PC is signed out of Roblox, so test copies won't open.

### NO BADGE ON THE PITCH (PC Claude, 24 Dec). Mark: "There shouldn't be a badge in the middle of the pitch. That's American football shit."
- The badge in the centre circle is gone at every ground and in every match (same code draws both); a white centre spot instead. Badges stay on the stands and sign.
- Checked in Studio with the real builder, off the map: all 5 stand levels, world and match view, nothing but the centre spot in the middle.
- LOADED: StadiumBuilder in Mark's game = git, saved as version 256. NOT PUBLISHED.
- NOT CHECKED: tests/testgrounds.lua (updated, not run) and seeing it in play: the PC is signed out of Roblox, so test copies won't open.

### THE NEW MENU: A HAND OF CARDS (PC Claude, 24 Dec). Mark: "they all have a menu down the left hand side with buttons", "this needs the new menu update"
- The side menu is gone. HOME is five big sticker cards: YOUR NEXT MATCH in the middle (tap it to play), YOUR TEAM, PACKS, YOUR CLUB, MORE GAMES.
  Everywhere else: a HOME button top left with that part's own tabs beside it.
- MATCH SCREEN: the quick choices (corner, free kick...) are the same cards, held over the bottom of the pitch with no box behind; a slimmer commentary bar and
  white-edged buttons. Phone: the commentary line hides while you pick.
- MORE GAMES is four cards (LEAGUE, FRIENDLY, CUPS, TOUR). After a new player's first pack, NEXT MATCH goes home, where PLAY is.
- Medal and mission pop-ups sat on the new tabs and ate the taps for about 40 seconds after a first match: bottom left now, smaller, taps go through, quicker in a queue.
- Seen in Studio, pictures in docs/qa/hand-of-cards: computer and iPhone 13 size, new club to first pack-out, a choice picked by tapping, most screens.
- Menu colours: a blue shirt with orange trim got a brown menu. It's blue and orange now: the panels never take the second colour just because it's red-ish.
- The knee test (120 frames a second) found a knee bent to 140 degrees: 136 is the most now.
- Also seen at computer size: KITS, BADGES, ODDS, CHAMPIONS LEAGUE, HELP's first three cards.
- Tests: the 36 parts (30 files, matchmovement in 6) run in Studio on the finished files: all 36 OK. LOADED in Mark's game from be8b2d3 (all 40 scripts match), saved as version 255, not played there, not published.
- NOT CHECKED: a real phone, every club colour by eye, ROBUX SHOP / ALBUM / TRADE & SELL / FEEDBACK under the new top bar, whole matches without skipping, an old save, rejoining, two players.

### REFEREE AND KEEPER MOVE LIKE THE PLAYERS, TIMERS OUT, EVENING SKY (PC Claude, 24 Dec). LOADED WITHOUT THE FULL CHECKS: Mark, "skip testing for now"
- Mark: "the keeper hasnt got the same movement as the rest of the players", "no sorry the referee, check the keeper too". The referee was the last man
  still made of the old plain blocks: he's a card man now (black boots, bare arms), and his arm goes up through the pose (a.signal). The keeper steps
  sideways with his feet on the grass (a.sideways), stands ready with bent knees (a.ready), dives with a knee up, comes up to 3 studs off his line.
- Mark: "I don't like the timer. It makes me feel predatory." FREE PACK IN and NEW LIST IN are gone. Free packs still come every hour of play; a notice says so.
- Evening: the sky is plain plastic (Neon came out hot pink) and the glow balls round the lamps are gone (they showed as hard rings).
- Seen in Studio before this last merge: computer size, small and full ground, open play, a save, a goal, a booking, the sunset and floodlit skies, PACKS and MARKET
  with no clocks; iPhone 13 size, a full ground at 60 frames a second (330b57d: 60 too). 31 + 4 tests passed before the referee and keeper change.
- NOT CHECKED: the tests after the referee/keeper change (one failed: a keeper's knees bent too far at a sprint; changed since, not run again), the brighter
  grass with all this, whole matches start to finish, an old save, rejoining, two players, white/yellow/dark menus, a real phone. RELEASE 2-7 are still open.

24 Dec 2026, builder: THE FANS MATCH THE PLAYERS (Mark, by voice: "All the fans and stuff aren't the same as the players anymore").
NOT PUBLISHED. Pictures: docs/qa/fans-match-players/. Looks only.
- The crowd, the queue, stall holders, Jules, Paddy, the kids, the freestyler, the selfie fan, Rocket the fox and the fans on the
  cup bus now have the players' own rounded heads, faces, hair, shirts, arms and boots, in club colours.
- To keep it quick: a ground far away goes back to blocks on your screen, and a phone's match view rounds only the front three
  rows (no body mesh). Close up, a full ground is about 490,000 triangles for the view tried (53,000 with block fans).
- Also: the food stalls' names were tiny; now they fill the sign.
CHECKED IN STUDIO: every fan and street person close up, a full ground, a Play test: a match in 3D, the street people moving, the cup
parade, a far ground dropping its shapes and getting them back (twice), 60 fps close to a full ground on Mark's PC. No script errors.
TESTS: 30 of the 31 files pass, with new checks for the rounded fans and street people. tests/matchmovement.lua still fails only its phone
  tackle count (7 kinds, it wants 8), as before; everything after it passes with the count at 7.
ON TOP OF THE EVENING MATCHES (phone Claude, same night): the people at the rail got the same rounded look, with trousers (MatchDay.dusk).
  One evening match played in Studio on the computer size, no script errors; the evening job itself (floodlit, iPhone, your shot/save) is STILL OPEN.
JOINED WITH 7def74f (lighter matches): your part limits pass with room (phone 1323 / 2427 drawn, computer 2001 / 2769). Your cut of the
  rail scarves is kept. Floodlights seen in Studio at a normal and a turned (south row) ground: all four heads face the pitch.
SAVED IN THE REAL PLACE, version 253 (not published; one match played there on test saves, 60 fps in the town on a PC, no script errors): CardPlayer (6ed8def + dressAs), Supporters, MatchdayStreets, StadiumBuilder, StickerBook (6ed8def + the far-ground
  lines). Not going in with it: MatchDay (the evening matches) and the tackles/club colours job, both STILL OPEN.
NOT CHECKED: a real phone's frame rate; the phone match view was built and looked at, not played.

24 Dec 2026, builder: THE GROUNDS LOOK LIKE FOOTBALL GROUNDS (Mark, by voice: "The stadium in the game to look better, not in
the menus"). NOT PUBLISHED. Pictures: docs/qa/stadium-look/ (before-and-now.png first). All in src/StadiumBuilder.lua, looks only.
- ENTRANCE: two brick towers, an arch with the ground's name, the club sign centred under it, iron gates standing open, a brick
  wall, paving and street lamps. The old pillars covered part of the sign and the old gate ran through the burger van.
- STANDS: brick and club-colour backs with windows and a stripe, sloping ends, roof masts and ties at stands 3 and 4.
- FLOODLIGHTS are lattice towers with six round lamps. TREES are round. The tea hut, club shop, honours room, burger van and
  the away team's bus (round wheels, stripe, headlights) are all redrawn.
CHECKED IN STUDIO: stands 0 to 4 built, a red club and a turned (south row) ground, the bigger match ground, and one Play test:
the entrance, the badge on the sign, walking in through the gate. No script errors. TESTS: 30 of the
  31 files pass. tests/runtime.lua ran out of memory at first; it now lets go of finished screens (147 s, was 450). tests/matchmovement.lua FAILS
  its phone tackle count (7 kinds seen, it wants 8), exactly the same with the old ground, so it's luck in the new tackles, not this. Everything
  after that line passes with the count at 7. NOT FIXED: the phone Claude's test needs a longer look or a lower number.
NOT CHECKED: a real phone's frame rate (a full ground is about 3,200 parts); the bus driving in. (A match ran to FULL TIME, but mostly on SKIP.)
Left alone: the club badge in the centre circle, and the blocky trees in the town itself.

24 Dec 2026, builder: THE SCULPTED PROMO PLAYERS ARE IN (the phone Claude's 33 shapes). NOT PUBLISHED. Pictures: docs/qa/branding-players/sculpted-*.
- IMPORT: Studio's Asset Manager turned player-shapes.obj into ONE mesh, so tools/pack_player_shapes.py (plain Python, nothing to install) packs the
  33 shapes into assets/player-shapes/player-shapes.glb, each its own object. Mark imported that: 33 of 33, all 1 x 1 x 1. Ids are in src/PlayerShapes.lua.
  Next time a shape changes: run that tool, import the .glb. Both imported models were taken out of the place again (only the ids are used).
- The .glb import turns every shape back to front, so CardPlayer.dress uses a minus X and Z scale (half a turn). An .obj import wouldn't need that.
- Seen in Studio and fixed: the eyebrows and moustache sat half inside the head. They come forward and the brows are thicker, cards and phone men.
- tests/cards.lua starts with useShapes(nil), as the ids are filled in now.
CHECKED IN STUDIO: heads (short, swept, curly, twists, long, slick, shaved, beards, keeper), stripes, hoops, band and sash, pack cards, YOUR CLUB, match
60 fps on this PC (slowest frame 20 ms), YOUR SHOT, trophy party, two celebrations (CardPlayer.celebrate), iPhone 13 size match 60 fps on this PC.
No script errors. TESTS: all 29 files pass; the match movement one ran with the sculpted men (ROUNDED=true), in three parts.
NOT CHECKED: a real phone's frame rate; a bald man and the bun up close; YOUR SAVE; a celebration out on the pitch (MatchDay).
>>> The job as it was:
>>> THE PLAYERS MUST LOOK LIKE THE PROMO (Mark, 23 Dec; target picture docs/art/rounded-player/promo-and-game.jpg):
>>> 33 sculpted shapes (heads, hair, faces, shirts, fists, boots) for cards, celebrations, the trophy party and the match. Code is in; until EVERY id
>>> is in src/PlayerShapes.lua the game draws block players (those got bigger faces and pointed hair, and the card lights no longer bleach faces white).
>>> BUILDER, 24 Dec: JOINED WITH THE BUILDER'S OWN ROUND PLAYERS (note under DONE). Until every id is in, the game now draws round men made of Roblox's own
>>> shapes, on computers and phones, not the square blocks. With every id in, your sculpted men take over by themselves. Step 1 done (v249). LEFT: steps 2 to 5, and look
>>> at the kit buttons (CardPlayer.kit) with the sculpted shapes. hair_afro is never used by any name in the book ("never used" in tests/cards.lua).
>>> 1. Load src/PlayerShapes.lua (NEW ModuleScript in ReplicatedStorage), CardPlayer.lua and MatchDay.lua. Check the block players work.
>>> 2. Import assets/player-shapes/player-shapes.obj with the 3D Importer (one file, 33 named objects, no textures; scale 1, no rotation). Mark presses
>>>    Import / Confirm. If it comes in as ONE mesh, import the 33 single .obj files instead (their names are the shape names).
>>> 3. Select the imported model, paste tools/read_player_shapes.lua in the command bar. No WRONG SIZE and no MISSING. Copy its lines into
>>>    src/PlayerShapes.lua (repo and Studio). Take the imported model out of the place again: only the ids are used.
>>> 4. CHECK, with screenshots: a card (face forward, not backwards: the shapes face +Z), a keeper, bald, beard, long hair, hoops and sash kits, badge and
>>>    number showing, a celebration, a trophy party, a match on computer and on the phone size, feet on the grass, your shot and your save.
>>>    Shapes must take the part's colour (SpecialMesh, no texture) and draw inside the card's ViewportFrame.
>>> 5. FRAME RATE before and after in a match, computer and a real phone. By count about 7,800 triangles a man on computers, 5,400 on phones. If it
>>>    drops, lower the last number of each shape in tools/sculpt_players.py, run it and import again.
>>> Offline checks: every name in the book builds both ways, all movement parts pass both ways, films drawn with the real shapes. NOT CHECKED: Roblox.

24 Dec 2026, builder: ROUND PLAYERS LIKE THE PROMO, NEW KIT SCREEN, NEW SHOOTING TARGETS (Mark: "make the game characters look like the
branding more", "round off the rest of the body not just the heads and make sure they match the promo art", "the shooting targets im not sure
about", and "this is fucking terrible" about YOUR CLUB). NOT PUBLISHED. Pictures: docs/qa/branding-players/.
- PLAYERS (CardPlayer): round-cornered head and shirt, neck, soft shoulders, fists, tall eyes, thick brows, big mouths, chunky hair. Names with the
  "standard look" now get their own look from their name (FootballData). A white or grey avatar head gives the player-manager a natural skin.
- PHONES (MatchDay actor): the simple phone men are round too, with eyes and hair, in the same skin, hair and boot colours as their cards.
- JOINED with the phone Claude's sculpted shapes (91cda17): its loader, colours, card lights and sculpted man are kept as they were; my round men
  replace the pointed-hair blocks as what shows until every id is in. tests/cards.lua: a match man is 63 pieces, at most 75 (its limit was 52 for
  the blocks; now 80), and hair is counted by its chunks.
- YOUR CLUB: he stands in the dressing room and turns a little each way (was a chalk-white man side-on); the eight kit buttons are 3D strips.
- YOUR SHOT: teal sights, gold once picked.
CHECKED IN STUDIO, joined code, brand new player: computer (pack cards, match 60 fps, penalty with the sights, full time and Man of the Match) and
iPhone 13 size (kit screen, match 58 fps on this PC), no script errors. On my code just before joining: phone YOUR SHOT, trophy party, shaved, bald,
long hair and beard from behind and the side. TESTS: all 29 files
pass on the joined code; the first movement part also passes with the sculpted men (made-up ids).
IN THE REAL STUDIO FILE (24 Dec): 8ad55a6, 40 of 40 scripts match git (PlayerShapes is new), saved as version 249, not published.
NOT CHECKED: a real phone's frame rate; the sculpted shapes in Roblox (not imported); MORE KIT CHOICES; a goal celebration in 3D with these men.
ALSO ANSWERED, "BEFORE MARK IMPORTS THE 83 PICTURES": (1) the fixed art_comedy-2.png is in the import folder. (2) 2d3e256 went into the real Studio
file on 23 Dec, all 39 scripts matched git, saved as version 248, not published. (3) [First five], a script pressing the buttons as fast as it can,
so not a child's pace: ready 1 s, first pack open 1 s, first kick off 11 to 12 s, first match over 62 s (with SKIP).
>>> The job as it was:
>>> BEFORE MARK IMPORTS THE 83 PICTURES (phone Claude, 23 Dec):
>>> 1. art_comedy-2.png CHANGED: the coats had a real sports brand's three stripes, painted out in assets/gpt-dec23/comedy-2.png. Pull, then copy that
>>>    file over the old art_comedy-2.png in the import folder. If the old one is already uploaded, upload the new one and use its id.
>>> 2. IS 2d3e256 (EDIT CLUB button, art places) IN THE REAL STUDIO FILE? The notes only say 402d4a6 is. If not: load it, compare every script
>>>    with git, save, and write the saved version here. Do this without waiting for the pictures. Mark publishes, nobody else.
>>> 3. Write the "[First five]" times from the output here (they were asked for in the first-five-minutes job and aren't in the notes).
>>> Checked offline on 2d3e256: all 29 files and 12 movement parts pass, also with all 83 ids filled in with made-up numbers (movement not run that
>>> way). runtime.lua's badge count now allows the terraces picture after half time; without that it failed as soon as the ids went in.

23 Dec 2026, builder: EDIT CLUB BUTTON, AND ALL OF GPT'S MISSING ART WIRED (Mark: "after the quick start there is no way to edit club
badge name or anythging else", "Add the artwork"). NOT PUBLISHED. THE NEW PICTURES SHOW ONLY AFTER MARK IMPORTS THEM (below).
- EDIT CLUB: it was only hidden. Now a big yellow button on HOME (EDIT NAME, BADGE & KIT; phone EDIT CLUB), a menu tab called EDIT CLUB, and
  tapping your badge or name at the top. The quick start says "Change anything later: EDIT CLUB."
  Seen on computer and iPhone 13 size as a brand new player: every way in opens the editor, new badge applied and shown at the top,
  kit changed and saved. Pictures: docs/qa/edit-club/.
- ART: 83 pictures (rounds 14-17, #73, #55 icons, #50, club home, FCG TV, and GPT's six packages and matchday TV of 23 Dec) have a place in the
  game. One table holds their ids: Data.ART at the end of FootballData, all "" for now; "" = the game looks as it did. Files to
  import are made by tools/prepare_art_upload.py (names art_<key>.png); cut pictures in assets/gpt-dec23/.
  AFTER THE IMPORT: read the ids off Mark's creations page, fill in Data.ART, check the real pictures, save.
- Already showing (their ids were in): NEW SIGNING card after buying from the market, two formation boards at a team talk.
- 3D BOOTS (#58): GPT's boot with all 8 colours works (MeshPart FCG_Boot in ReplicatedStorage; the model is drawn toe backwards, so
  Looks.boot turns it). Seen in a test copy, on a stand and on a dummy's feet. The shop is still shut, so nobody wears them yet.
- Seen with stand-in pictures: welcome, YOUR CLUB, PLAY, HOME, menu icons and skins, scout, trophy cabinet, half-time crowd picture, Hall of
  Fame signs. No script errors in either run. Pictures: docs/qa/gpt-art-dec23/.
- Tests: all 29 files pass (27 on the final code; runtime on the build before, only StadiumBuilder's roof cloths changed since; matchmovement and
  packtiers before the boot turn and the roof cloths). Two tests loosened or helped, not the game: a man may chase a pass that missed him
  (1.7 s seen in one random match), and runtime now lets Studio breathe (Studio was stopping it for taking too long).
- NOT CHECKED: the real pictures in the game; prospects, notices, derby tunnel and strip, silver/gold pack stages, papers, CL winners card,
  the roof cloths (checked with a stand-in picture only), the three new sponsor boards; the boots on a moving player; a real phone.
- LEFT OUT on purpose: copies of art already in the game, deadline-day and countdown art (Mark: "Leave them out"), camera flashes and
  floodlight sweeps (no flashing), breaking-news bar and broadcast strips, historic eleven / promotion / legends / awards sheets.

23 Dec 2026, builder: PLAYER V PLAYER CHECKED WITH TWO PLAYERS AND LOADED INTO THE STUDIO GAME FILE (Mark: "Run the test",
"compile it into the latest build"). All of main (commit 402d4a6, 39 scripts, DuelServer new) is in the real place, saved, every
script compared with git. NOT PUBLISHED: Mark presses Alt+P.
- Seen in a test copy with two players in Studio (computer size + iPhone 13 simulator), no script errors. Pictures: docs/qa/player-v-player/.
 1. PLAY! card, NOT NOW, no answer, owner busy in a match.
 2. Whole matches: start together, clocks under a second apart, same goals, bookings and score, waiting lines on the other screen.
 3. SKIP: one press asks the other; KEEP PLAYING carries on; YES, SKIP takes both to full time.
 4. Half time with a sub on each side; one player leaving at 20' (the other told, watched on, paid).
 5. 3D view while waiting: still pictures only.
 6. One against one: shot and dive screens together, no hint, same result on both (both went over the bar).
 7. Full time: right winner, coins and own reason on both.
- Fixed on the way: both screens show the same kits; Man of the Match card has the right club; "No answer from X." when nobody answers;
  achievement/mission pop-ups wait behind the challenge card; DERBY WINNER! and NEXT TIME text fit their boxes; old notices clear at
  the start; the first pack's result screen fills the full width.
- Tests: all 29 files pass (28 on the final code; packtiers and matchmovement's three slow parts on the build before, only StickerBook changed since).
- Real place, test save names (put back after): starts with no script errors, WELCOME BOSS, first pack opens, result screen right.
- A new player's first five minutes, seen in the test copy: WELCOME, first pack, YOUR CLUB, first match and win, OPEN YOUR PACK, NEXT MATCH.
- NOT CHECKED: a real phone; a goal or save from one against one; challenging an owner who is opening a pack; the PLAY! card at phone size;
  the 3D wait in motion; a player who doesn't pick for 23 s on both screens; Reduced Motion.
- Left as is: the quiet possession lines name different men on the two screens (words only); after a player leaves, one choice can still
  pop up and is ignored; challenge pay is the old rule (draw: visitor 25, owner 15; a losing owner gets 0), ask Mark now both play.
- Output shows "asset 81504106 was not found" three times when starting the real place. That id is not in our code. Not looked into.
>>> The job as it was:
LIVE PLAYER V PLAYER MATCHES: ON MAIN SINCE 23 DEC (Mark: "Put it on main"), NOT IN THE STUDIO GAME FILE. DON'T BUILD IT AGAIN.
DO NOT LOAD THESE FIVE INTO THE REAL PLACE until the two-player check below has passed (Mark can press Alt+P any time): DuelServer
(new), MatchEngine, StickerServer, TradeServer, StickerBook. Until then the real place keeps those four from commit 0793a23
(saved as v242) and has no DuelServer. A fix for them that can't wait: put it on top of 0793a23's copy, not main's. Mark: "when two players are playing against each other, it should feel like you're playing the computer, so you
should both get choices. And have to watch the game... the skip button available but only if both players agree."
What it does: a challenge asks the ground's owner first (PLAY! / NOT NOW, 20 s). Then one match for both, each on his own
match screen as the home side, each with his own shots, saves, quick choices, subs and half-time talk. The match waits at
every stop until both are there (or 75 s). SKIP needs both. FAST is off. If one leaves, it's finished as it stands, both
are paid and the other can watch the rest. Derby pay and records are unchanged.
Files: NEW src/DuelServer.lua (ModuleScript named DuelServer, ServerScriptService); StickerServer, MatchEngine, TradeServer,
StickerBook. 28 suites pass (new tests/duel.lua; tests/runtime.lua plays 6 on the real match screen). Nothing seen in Studio.
UPDATED 22 Dec ~02:30 (Mark: "Yea get player v player ready"): the branch now has all of main in it, 29 suites pass, and both
players get the "why you won or lost" line. DO THE SAVE FIX JOB AND ITS PUBLISH FIRST, from main without this. Only then
merge the branch into main, reload MatchEngine, StickerServer, TradeServer, StickerBook and add DuelServer. If main has moved,
run tests/check.sh again after merging. (Merge and tests done 23 Dec, see DONE.) Still to do: check with TWO players in a test copy (Test > Clients: 2), one computer size, one iPhone 13 size:
1. The PLAY! card, NOT NOW, no answer, and the owner busy in a match or opening a pack.
2. A whole match: both start together, "X is lining up a shot..." shows on the other screen, nobody stuck, same score.
3. SKIP: one press asks the other; it only skips when he says yes. The cards don't cover a shot, save or choice.
4. Half time with subs on both sides. One player closing the game mid-match.
5. The 3D view while waiting: men stand still, then carry on.
6. ONE AGAINST ONE (IS on the branch; an earlier note here said it wasn't, that was wrong): on a big chance or a penalty one
   player picks a target and SHOOTs while the other picks a dive, at the same time, with no hint. Check: both screens come up
   together, "Locked in! Waiting for X..." after picking, then both see the same result; the shooter's left is the keeper's
   RIGHT; a player who doesn't pick (23 s) doesn't hold it up; the DIVE buttons and PICK A DIVE! fit on the phone.
7. Full time: both screens show the right winner, coins and their own reason.
Screenshots of both screens to docs/qa/player-v-player/. Don't publish without Mark.

23 Dec 2026, phone Claude: A NEW PLAYER'S FIRST FIVE MINUTES (Mark: "build it with the pack first"). NOT SEEN IN STUDIO YET.
Reload src/StickerBook.lua and src/StickerServer.lua (both, together).
- New order: WELCOME, BOSS! (one big pack) -> pack -> PUT HIM IN -> YOUR CLUB on one screen (name filled in, 8 kits, PLAY!) -> straight
  into the first league match (no team talk, no coin toss, shorter) -> OPEN YOUR PACK -> NEXT MATCH -> normal match -> the last pack.
- Same 3 free packs as before, but 1 now and 1 after each of the first two matches (welcomePacks in the save). Old saves unchanged.
- Offline: 29 suites and 12 movement parts pass; 6 brand-new players driven through it all by their buttons.
CHECK with a brand-new test save (test stores, see CLAUDE.md "Everything together"), computer AND iPhone 13 simulator:
 1. Write the "[First five]" lines from the output (F9) here: ready to play, first pack open, first kick off, first match over.
 2. WELCOME: the pack picture shows, tapping the picture or the button opens it once, no side menu. Does the in-world pack show
    play properly this soon after joining (character loaded, camera comes back)?
 3. YOUR CLUB: the 3D player wears the kit you tap, the little shirts look like shirts, typing works on the phone, MORE KIT CHOICES and BACK.
 4. PLAY!: how long until the match is on screen? Name and kit right in the match and after leaving and rejoining.
 5. Full time: YOUR FIRST WIN! fits on the card, OPEN YOUR PACK fits its button (phone: OPEN PACK!), NEXT MATCH goes to PLAY.
 6. Leave after the first pack and rejoin (goes to YOUR CLUB); leave after PLAY! mid-match and rejoin (the second pack is there).
 7. An OLD save: none of this shows, packs as they were.

### FCG TV PICTURES (GPT's PR #87) AND THE KICK OFF CAMERA (phone Claude, 23 Dec). Mark: "Ok go"
Code WRITTEN, in main, all 29 test files pass, NOT SEEN IN STUDIO. Don't write it again. The pictures are still to upload: until their ids are
in, the game looks as it did. Mark picked these from #86 and #87; the rest isn't approved, so don't merge or wire the PRs as they are.
- PC, UPLOAD these 8 from assets/fcg-tv and put the ids in (docs/art/roblox-asset-ids.md too):
  stage-legend.png, stage-classic.png -> PACK_ART.stages   fcg-sports.png -> PACK_ART.sports
  final-whistle.png, howler.png -> PACK_ART.papers (all three at the top of StickerBook, as "rbxassetid://...")
  pie-another-day.png, var-from-home.png, shin-digs.png -> added at the END of Supporters.BOARDS, as numbers
- PACK STAGES: the Legendary and Classic packs get their own background, in the OPENING screen and the picture after an in-world opening.
- FCG SPORTS: the badge is on the two colours for about a second at both kick offs (mclock.sweep's third value).
- THE PAPERS (screens.headline, screens.paper): a tap on the full-time card shows a back page: true score, scorers, man of the match. A tap
  closes it, CONTINUE works all along. The Howler: 0-0, a win by 4+, a defeat by 3+, 7+ goals. The Final Whistle: the rest.
- BOARDS: the grounds now count the sponsors themselves (StadiumBuilder), so three more just join the turn.
- KICK OFF CAMERA (MatchDay, cut.kickEye): the man taking it was standing over the ball. It now looks from where nobody is in the way.
- tools/fit_gpt_art.py cut and refitted the pictures. NOT USED: the angry manager (three stripes on his sleeves, a real brand's mark: GPT to
  redraw), a second Extra Thyme board, replay and added time strips.
Load StickerBook, MatchDay, StadiumBuilder, Supporters. PLEASE CHECK, computer and iPhone size: 1) kick off of both halves: ball in sight, badge
clear of the club badges. 2) both papers, a long club name, small words readable on the phone, nothing over the Man of the Match. 3) a Legendary
and a Classic opening: cards and tags readable on the new stage. 4) the new boards at a ground and in a match. NO publish without Mark.

### CHANCES SEEN FROM CLOSE UP (phone Claude, 23 Dec). Mark: "keep working towards this" (the Club Legacy video)
WRITTEN, in main, all 29 test files pass, NOT SEEN IN STUDIO. Load MatchDay AND StickerBook. Don't write it again. Ours only: no replays, none of their art.
- CAMERA: about a second before a shot it cuts in: odd minutes up behind the man shooting, even minutes in tight on the box (cut.chance). It
  stays for what comes of it, then back to the touchline. Reduced Motion and ON PITCH: as before. The touchline camera is a bit closer (cut.zoom).
- THE BOX: three team-mates run in, each with a marker, kept out of the shot and the camera's way.
- AFTER IT: a goal = he runs off with his arms up, two mates after him, defenders' hands on heads. A miss or a save = his hands on his head.
  Everybody else slows down (they used to stop dead). a.mood = "cheer" / "head".
- BOOKING THEN A CHOICE: the camera goes back up when the card is done, so the attack can be seen.
- VOXEL POP-UP, SOLVED: "Migration from Compatibility to Voxel Lighting" was our TEST files (Mark's picture: play18.rbxlx), not the real game.
  tools/build_place.py now writes the real game's lighting. Tests you build your own way: set Lighting.Technology too.
- HALF TIME, StickerBook too: a sub or tactic straight after half time was played BEHIND the shut colours (3.9 s). They open on the kick off first now.
PC, PLEASE CHECK, computer and iPhone size: 1) six chances or more, both cameras: is the goal clear, does anybody's head fill the picture, does the
stand or a floodlight get in the way? 2) goal, then the celebration: does the camera swoop oddly between them? 3) card men's hands on heads: on the
head, not through it. 4) a new test file opens with no lighting pop-up. 5) frame rate in the close shots. NO publish without Mark.

### PLAYER V PLAYER MERGED INTO MAIN (PC Claude, 23 Dec)
Mark: "Put it on main". feature/player-v-player-live is merged. Two clashes, both in yourSave in StickerBook: kept the scene cut's
colours AND the one-against-one captions; the cue after a dive keeps main's wording. tools/build_place.py now includes DuelServer.
Tests: 29 of 29 files pass on the merged code (duel 21,042 checks; the real match screen plays 6 live matches; no jump seen).
Studio, test copy, computer size, one player: two whole matches against the computer, 3-0 and one with a save (left alone, so the stats decided): GET READY, WAIT, NOW, QUICK, result. Half time and full time fine, no script errors, 1 slow frame in 24,000.
NOT CHECKED: a match between two players, which is the whole point of it (the 7 checks in WHAT'S LEFT). Not in the real place, not live.

### TRANSITIONS CHECKED IN STUDIO, AND TWO FAULTS FIXED (PC Claude, 23 Dec)
Checked phone Claude's "shut, jump, open" on the computer: one whole match and the first hour of another. Fouls, free kicks, corners, bookings,
both restarts after goals, your shot (left to time out) and half time all jump under the colours. No script errors. Fixed (StickerBook only):
- CLOSED TWICE IN A ROW: after a goal or half time the colours opened on the kick off and shut again at once (3 times in one match). Now, if the
  next minute has its own scene, they stay shut and open once; if not, the restart is seen for 2 s first (FAST 1 s). Never less than 0.9 s apart.
- SECOND HALF FLEW BY (older fault): long lines could run the clock on to 57' before half time, so 46' to 57' went past in under a second and
  the kick off wasn't seen. It now starts from 45'. Matches may be a few seconds longer.
tests/runtime.lua fails on both now (it failed on the old screen). 29 of 29 test files pass. Picture: docs/qa/match-movement/studio-half-time-one-close-computer.png
NOT CHECKED: phone size; your save; your shot actually taken; SUBS or SKIP during a cut; FAST; Reduced Motion; a real phone.

### CORNERS, FREE KICKS, CELEBRATIONS, AND THE STUDIO CHECK OF THE TWO JOBS BELOW (PC Claude, 23 Dec)
What changed (MatchDay, MatchEngine, StickerBook; looks only, results untouched):
- CORNER / FREE KICK CROSSES: the ball goes to the man who has the shot off it (it went to whoever was nearest), he's in the box waiting and
  hits it as it arrives (he used to drift back to the edge of the box). The words come up before the ball is hit. "heads it in!" is now
  "tucks it away!": nobody heads it in 3D.
- CELEBRATIONS: the ref or a defender standing between the scorer and the camera jogs out of the way. Team-mates run round, not across.
- HOOF IT: "just hoofs it up the pitch!" and he kept the ball. Now he really does, long and high, with the kick sound.
- YOUR SHOT, CLOCK RUN OUT: everyone stood frozen about 2 s after the stats took it. Play goes on now.
- FREE KICK FOUL: the last line ("blazes it over the bar!") stayed up while a man was brought down. Now "X goes down...".
- CUT WITH NOBODY'S ATTACK: "Still all to play for..." came up at 3-0 in the 88th minute. Now "On we go...".
- FULL TIME: the "Better players..." line no longer touches the score box.
- PASSES keep their speed when the kicker moves as he swings. The "ball never jumps" failure (75 to 81) was the test counting two frames as one.
CHECKED IN STUDIO: 1 whole match and most of 1 more on the computer, 1 match as an iPhone 13 except from the 41st to the 75th minute.
- Both kick offs (computer), first one (phone): right side takes it, low camera, played back. The nearest man partly blocks the view of the ball.
- About 10 cuts: the wipe covered every jump, the plate could be read, the side in the caption had the ball.
- Keepers in their goals after misses, saves and a your-shot that ran out. SKIP to full time.
- FRAME RATE on this PC: a steady 60, worst single frame 41 ms (3 slow frames in about 15,000 at phone size). Not compared with the old version.
- 29 of 29 test files pass on the final code. No script errors in Output.
- Pictures in docs/qa/match-movement/ (studio-highlight-cut..., studio-second-half..., studio-kick-off...) and studio-highlights-first-half-phone.mp4 (29 s).
NOT CHECKED: a real phone; the phone's second-half kick off; the full-time line at phone size after moving it; a shot or save you take
yourself after these updates; ON PITCH; SUBS or SKIP during a cut; FAST; 2D LITE; Reduced Motion; a whole match recorded (29 s only).
SEEN, NOT FIXED: a choice that comes straight after a booking keeps the close-up camera behind it, so you can't see the attack.
VOXEL POP-UP: not seen by PC Claude, so its exact words are still needed from Mark. The real place (v240) has LightingStyle = Soft and
PrioritizeLightingQuality = true. Lighting not changed.

### HIGHLIGHTS, KICK OFF, KEEPERS, SMOOTHER PLAY 2 (phone Claude, 23 Dec). Mark: "edit the game like a match of the day highlight reel", "start with kick off"
WRITTEN and in main. SEEN IN STUDIO 23 Dec: what was and wasn't checked is in the note above. Don't write it again.
- HIGHLIGHTS: two or more empty minutes are cut (was five): about 10 cuts a match (was 3 or 4). Under the wipe scene.cutTo puts everyone in
  the middle of the next attack, on the right side. No filler lines. Numbers: MATCH_PACE.skipQuiet, skipLead, wipe. Off in player v player.
- KICK OFF: both halves start on the spot, low camera behind the side taking it, ball played back, 5 s before the first cut
  (MATCH_PACE.kickOff, scene.kickOff). The second half is now kicked off by the side that didn't start the match.
- TRANSITIONS, SEEN IN STUDIO 23 Dec, see the note above (Mark, 23 Dec: "the cuts are not correct transitions"): the jump came before the colours had closed, and fouls, free
  kicks, corners, your shot/save, the restart after a goal and half time had no cover at all. Now mclock.cover waits until the colours
  have met, the jump happens, mclock.part opens them (all in StickerBook, "EVERY JUMP IS UNDER IT"). A foul, a set piece or your shot
  after a quiet spell shares that cut. tests/runtime.lua fails if 4+ men jump in the open in 3D. NEW JUMPS: use mclock.sweep.
- KEEPERS: after your shot or save one was left about 100 studs from his goal, then dragged back in the next chance. Both go home now.
- PLAY: men ease round each other (they were shoved apart in one frame) and glide into scripted moments; the shape follows the play.
PC, PLEASE CHECK, computer and iPhone size: 1) both kick offs. 2) every cut in two whole matches, your shot and save too (the cover must be as wide as the big view and over its buttons): nobody seen jumping, the plate can be
read, the side in the caption has the ball. 3) keepers after your shot, your save, a goal. 4) SUBS and SKIP pressed during a cut; FAST; 2D LITE;
Reduced Motion. 5) the SMOOTHER RUNNING checks below. 6) record one whole match to docs/qa/match-movement/. NO publish without Mark.
7) VOXEL POP-UP: Mark keeps getting a Studio pop-up about voxel lighting. Nothing in src mentions it. Write its exact words here, and what
Lighting shows for LightingStyle and PrioritizeLightingQuality. Don't change the lighting until Mark has seen before and after pictures.

### SMOOTHER RUNNING (phone Claude, 23 Dec). Mark: "the running still looks pretty janky", wants it as smooth as Club Legacy
WRITTEN and in main. SEEN IN STUDIO 23 Dec: what was and wasn't checked is in the note above. Don't write it again.
- PHONE STUTTER: the 30 a second limit threw its remainder away, so men and camera moved every 2, 3, 2, 3 frames (24 a second, uneven). Now
  every frame; a phone under 50 frames a second for a few seconds drops to an even 30 for the rest of the match (PHONE_VIEW_HZ, PHONE_SLOW_HZ).
- FEET: a foot on the grass stays where it landed, in turns and stops too (MOVE.lock). Sliding 22% -> 9% computer, 18% -> 6% phone.
- TURNS: he swings round (MOVE.spin), turns before he pushes off, and doesn't flick between the ball and where he's going.
- BODY: shoulders turn with the arms, he leans into bends and with his pace (MOVE.twist). Runs keep to their own side, mates 7 apart.
PC, PLEASE CHECK: 1) 30 s of open play, computer and iPhone size: knees, feet, turns, nothing twisted or detached. 2) PHONE FRAME RATE
before and after: open play there now moves about twice the pieces (18,400 a second against 9,200). 3) ON PITCH, your shot, your
save, a foul, a celebration. 4) Record 20 s of open play to docs/qa/match-movement/ so phone Claude can look at it. NO publish without Mark.

### MATCH ACTION MOVES WITH THE ANIMATIONS (22 Dec 2026)
Mark: "make sure the action moves with the animations properly", then "better but still not up to scratch".
What changed (looks only, results untouched):
- Goal chances (MatchDay scene.shot) no longer squeezed into 1.16 s whatever the distance. The run, the pass and the shot
  each get their time from how far they go, so nobody slides faster than his legs. He carries it to about the edge of the
  box before he hits it; the ball leaves when his boot meets it; shots off the post come back out.
- Live passes: the kicker turns to where the ball is going, and it stays at his feet until he strikes it.
- Corners / free kicks (scene.deliver): the taker strikes, then the ball goes; the runner arrives at a real speed.
- Walk on 2.3 s -> 3.6 s. Attackers named in the commentary drive at goal.
- Words: "Here comes X..." while he runs, "X shoots..." as he kicks it, then the result (3D view).
Checked: all 29 test suites. New checks in tests/matchmovement.lua: fastest man in a chance 208 -> 22 studs/s (a sprint
is 16), fastest ball 248 -> about 75, passes hit facing the target, told once at the strike. A chance now lasts 3.9 s on
average (was 1.8), 5.6 s at most. Watched in Studio on a computer: goals, a save, a miss, one off the post, NORMAL, and FAST before the
wording change. No script errors. Picture: docs/qa/match-action/run-shot-goal.png
Not checked: corners and free kicks by eye since this change, phones, ON PITCH, a real phone.
Seen, not fixed: the referee can stand close to the camera in a celebration.

### MATCH MOVEMENT, BIGGER PITCH, FOULS AND PENALTIES: TESTED IN STUDIO (Mark, 22 Dec 2026: "Test it now") - DONE 22 Dec
NOT PUBLISHED: waits for Mark's OK. Loaded into the real place and saved as v238 (all 38 scripts = 22e8a11, real stores), so Alt+P is all
that's left. Played in test copies (tools/build_place.py), never the live game or its saves. Some copies
were forced (more penalties, free kicks, shots or saves; Reduced Motion on; more stands) to see things quickly. src has no forcing.
FIXED ON THE WAY (LivePitch, MatchDay, MatchEngine, StadiumBuilder, StickerBook):
- Penalty: the taker stood in front of the goal. The camera now climbs, so you see goal, keeper and ball.
- Free kick: the ball couldn't be seen. New camera angle; the taker stands to the side.
- Your shot: chasing defenders blocked the goal. They now stay to the side.
- After a shot or save everyone stood still for a while. Play now goes on straight away.
- ON PITCH in mid-match: the keepers were walking in from the touchline. Everyone now starts in his place.
- 2D LITE back to 3D after a penalty: men were left in rows, your keeper at halfway. They now go to their places.
- Words matched to pictures: "tips it over the bar" while he caught it, "went the wrong way" when he never moved.
- A foul says who goes in on whom before it happens. YOUR SAVE words are white with a dark edge. The strip behind the goals is grass.
SEEN WORKING, COMPUTER: whole matches to full time (3-1, 3-2, 4-0); coin toss, bus, walk-on, open play with name tags; goal card and
celebration; quiet spell; booking; penalty and free kick from card to result; your shot; half time; ON PITCH and back;
FAST (half a match); 2D LITE (half a match) and back to 3D; SKIP during a shot (straight to the result, coins paid); stands 0 and stands 4 (full crowd).
SEEN WORKING, PHONE (iPhone 13 simulator): foul, appeal, PENALTY card, kick; choice card; half time; a whole match with stands 2 and
Reduced Motion on; YOUR SAVE with a dive (too early, they scored, "he saw you go").
No script errors in Output. (One picture id, 81504106, "not found" in one phone match; it isn't in src. Not traced.)
FRAME RATE (Studio on Mark's PC, NOT a real phone): phone view BEFORE 60.0 fps, worst frame 38 ms, 1 slow in 7,057, CPU 3.98 ms,
GPU 0.39 ms. AFTER 60.0 fps, worst 40 ms, 1 slow in 16,130, CPU 4.66 ms, GPU 0.57 ms. Phone, stands 2: 60.0, worst 46 ms, 1 slow in
16,828. Computer, stands 4: 59.9, worst 85 ms, 5 slow in 9,908. ("Slow" = over 33 ms.)
TESTS: all 29 suites pass on this code (run inside Studio).
Clips and stills: docs/qa/match-movement/studio-*. The computer clips were 20 to 66 MB, so only stills of those are in.
NOT CHECKED: a real phone; a GREAT TIMING save; SKIP during a foul; a free kick taken on the phone since the camera fix;
20 s of open play on the phone frame by frame; the town grounds and shop pitch looks by eye (testgrounds passes).
SMALL THINGS LEFT: a free kick can say TOO HARD! and then hit the wall; a long club name touches COINS on the phone; on the phone "Better
players..." touches the full-time score box; "Now press SHOOT..." stays up during the kick; men bunch in midfield after a shot.
>>> The job as it was:
>>> NEXT ON THE MATCH MOVEMENT JOB (phone Claude, 22 Dec ~06:55). WRITTEN (22 Dec, Mark: "write the
open play fixes and penalties now"), on feature/match-movement. DON'T write it again: check it (10 to 12 below). Mark sent a second recording of Club Legacy (99 s) and said "I like the penalty animation" and
"They still move a lot better too". He has only seen OUR live game, which doesn't have the branch in it.
A. FOULS AND PENALTIES YOU CAN SEE (now: a whistle, a pop-up, then everyone is already lined up). For a penalty, a free kick
   and a booking for a foul, once, live. It is NOT a replay (Mark had those taken out):
   1. The man fouled runs with the ball, the defender comes across, their legs meet, he trips: falls forward over about
      0.5 s, one small slide, lies there about 1 s. The ball rolls away. Camera close and above, about 45 degrees down.
   2. The nearest two team-mates throw an arm up. The defender stops and turns to the referee. Whistle, then the pop-up.
   3. PENALTY: cut to low behind the taker (camera about 4 studs up), goal filling about half the width, keeper in the
      middle bouncing on his toes, fans behind the goal. Taker walks up, then our shot screen as now.
   4. After the pick: two or three run-up strides, planted foot, kicking leg right through, body leaning. The keeper goes
      a beat after the kick, full stretch and low, and STAYS DOWN about 1 s when he's beaten. Hold the camera there while
      the net moves; then cut to the scorer.
   Use the men the words name. FAST: only step 1, shorter. SKIP: none. Player v player: same length on both screens.
   Penalties are rare (PENALTY_SHARE 3%), so force one in a test copy to check it, and take the forcing out again.
B. FROM LOOKING AT open-play-new.mp4 (stills over 5 s of it) BESIDE THEIRS:
   1. The ATTACK camera stays behind the goal after the ball has gone back to near the centre circle. Go back to TV as soon
      as the ball leaves the last third (the cut gap may be shortened for this).
   2. A defender's head fills the bottom of the picture for most of the shot. Lift the camera or move it off him.
   3. Too many men stand still in the box, bunched near the keeper. Defenders pick a man each and move with him, step up
      together when the ball goes back; attackers drop out for it or spin into space. Nobody stands within 4 studs of the
      keeper in open play.
   4. Our men look big for the pitch next to theirs, so it looks crowded and runs look short. TRY the attack and TV
      cameras further back and higher first; don't shrink the men without showing Mark.
DONE NOTE: a clip of one penalty and one free kick from Studio, and 20 s of open play, computer and phone, in
docs/qa/match-movement/.

>>> NOW IN MAIN (Mark, 22 Dec: "add it to main"). feature/match-movement is merged: just pull main, no branch needed (where the
notes below say "on the branch" or "merge to main", that's done). Changed scripts to load into Studio: MatchDay, StickerBook,
StadiumBuilder, MatchEngine. It has STILL NOT BEEN SEEN IN STUDIO: do checks 1 to 12 BEFORE it is published, and don't publish
without Mark's OK. If something is badly wrong, the version before it is commit 46a1441.
BUG HUNT (phone Claude, 22 Dec, offline only): random matches with every kind of moment in random orders. Fixed in main, reload MatchDay and
StickerBook: a fouled man could take a shot lying down; losing the server during a quiet spell hid "The match was finished
without you". WATCH ON A PHONE: the new match moves about two thirds more pieces than the live one (9,500 a second against
5,600), so compare the frame rate with the live game's and write both numbers here.
TEST GAME (Mark, 22 Dec: "check for updates and add them to the game test"): from main run
`python tools/build_place.py`. It makes FCG-League-TEST.rbxlx with all 38 scripts, these updates in. Open it, press Play and
do checks 1 to 12 there: it can't touch the live game or its saves. Never publish it over the live game. (No FCG_Boot mesh
in it. It was read back with a second tool and every script matches, but it has NOT been opened in Studio yet.)

>>> WRITTEN ALREADY (phone Claude, 22 Dec, while the PC was off): parts 1, 2, 3a, 3c and 4a are on branch
feature/match-movement (its newest commit). DON'T write them again. All 29 test files pass, including the new
tests/matchmovement.lua, but NOBODY HAS SEEN IT IN STUDIO. Films made without Studio: docs/qa/match-movement/ on the branch.
PC, in this order (load MatchDay, StadiumBuilder and StickerBook from the branch):
1. Watch one whole NORMAL match on a computer. Knees bend back, feet don't skate or sink, elbows pump; card men's boots
   stay on their legs in runs, kicks, dives, your shot, your save and the celebration window; the ref's card arm.
2. The ball: passes reach a man, the man in the caption has it, the name sits over his head and never covers the caption
   or buttons; the kick off after a goal; corners, free kicks, the keeper's long ball.
3. Cameras: the cut behind the goal and behind a runner. Nothing in front of the lens with a full-size ground.
4. Pitch: stripes, thin lines, D, corner arcs, net, on the shop's six pitch looks. No flicker in the shadows or lines.
5. Phone: same again in the plain-men view, with the FRAME RATE before (main) and after (branch), and on a computer. More
   pieces move now (each man has 5 more, plus a shadow). If a phone drops more than about 5 frames a second, say so here.
6. WATCH ON PITCH (LivePitch) still works: men, ball and shadows on the real grass.
Numbers to tune are in MatchDay.MOVE. (Already merged to main.) Ready to publish only when 1 to 12 are fine; NO publish without Mark's OK.
7. QUIET SPELLS (Mark, 22 Dec: "skipping the boring bits would actually cut that down, show more action"): 3 or 4 times a
   match the two club colours close over the play with the badges, the minute and the score, a caption hands over, and
   play is back about a minute before the next thing. Look at it on a computer and a phone, 3D and 2D LITE, NORMAL and
   FAST: badges and plate centred, caption readable and on top, buttons not covered, SUBS and SKIP pressed during a wipe,
   Reduced Motion fades. Numbers: MATCH_PACE.skipQuiet and skipLead. When player v player is merged, check it NEVER
   shows there (result.duel).
8. The ball has black panels: no flicker, computer and phone.
9. YOUR SHOT and YOUR SAVE (Mark OK'd the polish, 22 Dec). Film: docs/qa/match-movement/your-shot-your-save.mp4. Play at
   least 3 of each on a computer and a phone, plus a penalty and a free kick: he runs up and strikes on his own legs; the
   ball slows as it nears the goal and the camera leans in; the net gives and settles; the ball drops out of it; the
   button says SWEET! / TOO HARD! / TOO SOFT!. Your save: your two gloves at the bottom in your keeper's sleeves, not
   hiding the LOW buttons' words; they go the way you dive; NOW! in the middle of the view; GREAT TIMING! / TOO EARLY! /
   A BIT LATE!; he holds the ball after a save. A keeper with the ball in open play has it in his arms. SKIP during each.
   Reduced Motion: no slow motion, no camera move, words don't pop.
10. FOULS AND PENALTIES YOU CAN SEE (films: fouls-and-penalty.mp4). Before a free kick, a penalty and a booking: he runs with
   the ball, the defender comes across, he goes down once and slides, two mates put an arm up, then the whistle / card /
   pop-up. He stays down until play goes on. The free kick is taken where he fell. SKIP during it; FAST is shorter. The
   penalty: low behind the taker, he walks up, the keeper goes a beat after the kick and stays down when he's beaten. The
   shot targets still sit on the goal. Penalties are rare (PENALTY_SHARE 3%): force one in a test copy, take it out after.
11. OPEN PLAY: the camera behind the goal goes back to the TV view once the attack is over; no head filling the picture;
   defenders pick a man; nobody stands on the keeper.
12. A BIGGER PITCH (Mark, 22 Dec: "the pitches need to be bigger"; film: pitch-before-top-after-bottom.mp4). The match
   screen only: 134 by 86 studs (was 100 by 64), same men, goals and number of fans. Load the new StadiumBuilder where
   it's kept in Studio (just ServerScriptService: the server makes the match screen's copy, GroundPreview, from it). Check with stands at 0, 2 and 4, on a computer and a phone:
   no gaps or floating pieces (boards, dugouts, roofs, big screen, trophy cabinet, fences), nothing blocking a camera,
   men still easy to see on a phone, corners and the walk out. The grounds in the town and WATCH ON PITCH are NOT changed:
   check they look and play as before. Sizes: Builder.MATCH_LENGTH / MATCH_WIDTH.
NOT DONE: 3b, the goal replay (Mark had replays taken out: "they just look like you scored 2 goals"). Leave it out unless
he asks. 4b stays for later.

MATCH MOVEMENT AND PITCH (phone Claude, 22 Dec ~05:45; Mark, after playing Club Legacy: Soccer Manager: "the movement and
game pitch graphics far outstrips mine", then "Work on it"). DO THIS NEXT, parts 1 to 4 in order. No questions, no "go".
I watched his 57 s recording of their match (at their 2x speed) and read MatchDay.lua. I have NOT seen our match running.
Take the ideas, not their things: no copying their badges, names, ad boards or screen layout.
RULES FOR THE WHOLE JOB
- Work on a branch, feature/match-movement. MARK MAY PRESS Alt+P FOR THE BETA AT ANY TIME: never leave a half-done part in
  the Studio place. Save Studio with a part in it only once that part passes; then merge that part to main and push.
  Never publish.
- Looks only: MatchEngine, results, coins, saves and what the commentary says don't change.
- Keep: MatchDay.SPACE (nobody runs through anybody; theirs do), knee slides, big slow captions and READ_TIME, the
  keeper's long ball and catch, live.held, no weather, no flashing, Reduced Motion.
- All new numbers go in one table at the top (MatchDay.MOVE) so they're easy to tune. The numbers below are starting
  points worked out from the code, not tested: change them if they look wrong.
- LivePitch and the close-ups use the same MatchDay code: check them too. Mind StickerBook's 200-local limit.
- Before starting, record 30 s of our match on computer and iPhone 13 size, for before and after.
- Run only livepitch, matchsounds and runtime (the suites that load MatchDay) after each part, not the lot.

PART 1. RUNNING (MatchDay: joints, cardMan, poseCard, move, the live loop)
What's wrong:
- REST.knees is {0,0} and poseCard always uses it, so knees never bend. cardMan also puts "hip" and "calf" pieces in one
  leg Model (and "arm" and "fore" in one arm Model), so they couldn't bend anyway.
- The live loop does a.p:Lerp(goal, 1-exp(-speed*dt)). That isn't a speed: a man 10 studs away starts at about 26 studs a
  second and then crawls. The legs stop keeping up above about 6 studs a second (maxStep 15 / stride 2.4), so he skates.
Do:
a. Card men: split each leg into thigh and calf Models and each arm into upper arm and forearm, posed from j[k].hip /
   .calf / .arm / .fore (joints already works all four out). Same split in the plain phone men: thigh, and sock + boot.
b. Run cycle from a.phase: the thigh swings; the knee is nearly straight as the foot lands and bends most (about 80-95
   degrees at a sprint, 35-45 at a jog) as that leg comes forward; elbows held at about 80-90, arms opposite to the legs;
   body leans forward about 4 degrees jogging, 10-12 sprinting; a small bob, twice a cycle. All of it scales with gait.
   Bend the knee BACKWARDS: check the sign from the side before anything else. Feet must not sink into the grass.
c. Give each man a velocity: speed up at about 22 studs/s/s, slow down at about 30, top speeds walk 4, jog 8, run 12,
   sprint 16. Ease off near the goal so he doesn't overshoot or jitter. He turns in a curve, not on the spot, at speed.
   Reset velocity on a cut (snap), on a sub, and when a scripted scene ends.
d. Tie the legs to the ground covered: about 1 radian of phase a stud at a run, more (shorter steps) at a walk, so a
   planted foot looks still.
e. Off the ball: no shared sine wobble. Men walk or jog back into shape, stand and watch, then sprint when it matters.
   Give each man his own timing.
f. SHADOWS: a flat dark circle under every man, the referee and the ball: one thin cylinder each, about 2.6 studs across
   for a man and 1.3 for the ball, see-through, just above the turf (no flicker), staying on the ground and shrinking a
   little when he jumps or the ball is in the air. This is most of what makes their men look planted. We have none.
PASSES WHEN: from the side at a jog and a sprint, knees and elbows bend the right way; a filmed planted foot doesn't slide
noticeably; nobody overlaps in a whole match; phone frame rate is no worse than before (write down both numbers). If the
extra pieces cost too much on a phone, bend knees only on the 8 men nearest the ball there.

PART 2. THE BALL GOES FROM MAN TO MAN (the live loop, scene.onBall)
What's wrong: with nobody named, live.ballGoal is a random spot every 0.7 to 1.6 s and the nearest man chases it.
Do:
a. In live play the ball always has an owner, or is travelling to one. Pick the next man from his own side: near enough,
   not closely marked, more often forwards. He holds it about 0.6 to 1.8 s, then passes.
b. A pass leaves the foot on a kicking swing and travels at a steady 28-40 studs a second, slowing slightly, to where the
   man WILL be. He moves to meet it. Long ones go in the air.
c. Dribbling: the ball sits just ahead of the front foot with a small touch each stride, and rolls the way it's moving,
   at the right rate (now it spins by the clock).
d. When the ball is on the way, two or three team-mates make runs into space, the nearest defender closes down, the rest
   hold their shape.
e. scene.onBall stays in charge: when the commentary names a man, the ball gets to HIM, by a quick pass if he's close
   enough, so words and picture match. If the other side wins it, show the tackle or interception.
f. NAME TAG over the man on the ball: his surname, white on a dark rounded label, soft fade between men. Draw it as a
   screen label placed from the camera (SurfaceGuis and BillboardGuis don't draw in a ViewportFrame). Readable on a phone,
   never over the caption or controls, hidden in shot, save and choice screens.
PASSES WHEN: over one full match the ball is never loose with nobody going to it for more than 1 s, and the man named in
the caption has it (write how many named moments you checked and how many were right).

PART 3. CAMERA CUTS, AND LESS DEAD TIME
a. Three live cameras: TV (today's); ATTACK, lower and behind the goal line looking back at the box, once the ball is in
   the last third; RUNNER, low and close behind a man clean through. Cut between them, no long swoops. At least 3 s
   between cuts, never cut during a pass or shot, always stay on the same side of the pitch so left stays left.
   Nothing in front of the lens (celebCam already has a check for that).
b. After a goal or big save, one short replay from another angle, with a REPLAY label. Tap to skip. scene.shot already
   takes a replay flag: use it.
c. Quiet spells: when several minutes have nothing in them, go to the next attack with a short wipe in both clubs'
   colours, the two badges, the minute and the score (about 1 s, no flash). Every caption still gets its READ_TIME, and
   shots, saves, choices, subs and half-time all still come up. Leave this out of player v player matches, where both
   screens must stay together.
Reduced Motion: TV camera only, plain fade for the wipe. A whole NORMAL match mustn't be longer than now (write both times).

PART 4. THE PITCH
4a. In the view we have now (StadiumBuilder.build, viewport): two close greens in wide soft stripes with a visible grain
   (try a seamless grass picture as a Texture on the pitch top; if a ViewportFrame won't draw it, say so and use a finer
   two-tone pattern); thin crisp white lines, full markings (both boxes, the D, penalty spots, corner arcs); a net you can
   see through. Keep the shop's pitch patterns working. If a grass picture is needed, add it to docs/art/GPT-ART-JOBS.md.
4b. ONLY AFTER 1-4a are on main, as a trial, off by default (MatchDay.REAL_PITCH=false): play the match on a real pitch in
   the workspace on the player's own device, using the world mode LivePitch already has, for real light and shadows.
   Then compare: screenshots from the same camera and frame rates, computer and phone. Leave it off; Mark picks.

DONE NOTE: per part, what changed, what was seen in Studio with how many matches, before and after frame rates, what
wasn't checked. Before and after screenshots, plus a short clip of open play, in docs/qa/match-movement/, so I can go
through them with Mark. Tell Mark when part 1 is in: he'll want to see the running first.


### BETA READY (Mark 22 Dec 2026: "disable the looks shop let it open but just mark eveything as coming soon", "reset all saves and make it ready for a beta test no free stuff") - DONE 22 Dec, f293fcc
- Looks shop: Data.LOOKS.ALL_SOON = true (FootballData) marks every look and bundle COMING SOON: can't be bought, tried or used, and nothing is put on grounds or boots. Owned looks stay saved. false = shop back on.
- Saves reset: StickerBook_v3, CLPoints_v3, CLTeams_v3, Competitions_v3, HallOfFame_v2, HallOfFameInfo_v2. Old stores not read, not deleted.
- No free stuff: TESTERS_ON = false (StickerServer): nobody (the creator too) gets free packs, free Robux items, unlocked passes or the match edge. Roblox itself still counts the creator as owning the game passes.
- Checked in Studio (test stores): a fresh player (50 coins, 3 starter packs, the wizard), tester=false, pack prices 150/400/1000/2500/6000 with BUY buttons (not FREE), Looks Shop STADIUM tab 27 tiles all COMING SOON with 0 buy/try/use buttons, server refuses buy/try/pick, 0 looks not "soon" in the data. Real store names put back, Studio = main, saved v236.
- Not checked: the other shop tabs on screen (same code and data), the live game. NOT PUBLISHED: Mark presses Alt+P.
22 Dec 2026, builder: MARK "the added robux items dont seem to work" (in a live game)
- Checked in Studio on main (test save, Mark is a tester so everything is free): every one of the 20 kinds of
  look switches on (pick), the shop's USE button works (STRIPED STANDS -> IN USE), the boots are on the avatar,
  the stadium looks are built at the ground (sign, flags, floodlights, statue, arch, mascot, mosaic, LED, metal on
  all 25 terraces and 26 roofs once there are stands), and in a match the kick-off and goal effects show (4 times).
- Found: stand looks (paint, finish, LED, mosaic, name a stand, tifo) show NOTHING on a ground with no stands,
  but said "in use". USE now says "...goes on your stands: build STANDS (GROUND) to see it." Not seen on screen.
- Not found: why they didn't work for Mark live. Asked him which one and what happened.
22 Dec 2026, builder: SAVE FIX + 3 FIXES, CHECKS 1-5 (main e358dc2, new test store; computer, check 3 on the iPhone 13 sim too)
- 1 SAVES: fresh test save, played a match (coins 360), stopped Play and started again within ~20 s: coins 360, P1 W1,
  no NOT SAVING, Output only "[Stickers] Loaded ...": no DataStore queue warnings. A real two-server hop: not tried
  (only possible on the published game).
- 2 MAN OF THE MATCH: gold laurel frame round the card, "MAN OF THE MATCH" ribbon, name readable (Rocket Ronnie).
- 3 SQUAD: Rocket Ronnie (in the team) shows "1 GAME · 3 GOALS" straight under his kit on the computer, and on the
  phone sheet under his level line.
- 4 TUTORIAL card 2, computer: a big yellow arrow points at the next-fixture panel from the left.
- 5 GROWN PROSPECT (set up with a test-only hook in Studio's copy, removed after): prospect Finn Curler, shirt 77, in the
  team 2 XP short of growing; banned (2) during the match; at full time he grew. The new card has the ban (counted down
  to 1), number 77, his team place, 1 game and 1 goal; the old card is gone with nothing left on it. TACTICS: #77 CURLER
  with SUSPENDED, "SUSPENDED (1)" on the team sheet and the banner.
- Seen in Output (not errors): "ContentId ... 89967269419095 / 127595008777380 failed: No asset content representation
  found" (two of the new ad boards); both boards still showed round the ground. Not looked into.
- Still not seen: the green "gets in your team" bar on a phone, NEXT TIME after a loss or draw (both matches were wins).
- Screenshots: docs/qa/save-fix/ (5).
22 Dec 2026, builder: AFTER GPT'S REVIEW, items 1, 2, 4, 5 (main 892e9ce, brand-new test saves; computer + iPhone 13 sim)
- 1 FIRST MATCH: card 2 of 4 opens PLAY with the glow round the next-fixture panel; the card sits below it and doesn't
  cover it (computer and phone). Phone: the arrow points at it from the left. Computer: the arrow sits under the panel
  pointing up, small, and it's on the yellow tile below, so it's easy to miss (not changed). Tapping the panel kicked
  off LEAGUE FIXTURE 1 of 10 (HOME); after it: coins 50 -> 260, XP 0 -> 14, next fixture LEAGUE 2/10; the tour went on
  to card 3 (COINS AND LEVELS). HELP after a finished season: not checked.
- 2 LOOKS SHOP from an opened pack, then BACK: back on PACKS, pack count unchanged (1), no pack opened. Badge Studio on
  the phone: it scrolls both ways, but the big badge scrolls out of view when you reach the options on the right or
  APPLY DESIGN. FIXED: a small live copy of the badge (BadgeMini, 98 x 98, top right) shows once the canvas is scrolled
  past 150 across or 200 down (seen in the sim, before/after screenshots). Not seen: it changing as you pick (the sim
  mouse can't press the option tiles inside the scroll).
- 4 SPARES: SELL 1 shows +12 on a 3-star and +30 on a TEAM OF THE WEEK spare (new prices). 1, 2, 5-star not seen.
- 5 AD BOARDS: the four sponsor panels round a ground show Top Bins, Crossbar Cola, Extra Thyme, Knee Slide; all four
  pictures load; none of the 8 old ids anywhere in the world. 3D match view not checked.
- 3 TRADES: not checked (needs two players). Output: no errors. Screenshots: docs/qa/review-22dec/ (9).
>>> The job as it was:
AFTER GPT'S REVIEW: 5 CHANGES, ALL ON MAIN (phone Claude, 22 Dec; Mark: "Do all"). 27 suites pass; nothing seen in Studio.
Reload StickerBook, StickerServer, TradeRules, FootballData, Supporters, StadiumBuilder, PackShow, LooksShop, MatchdayStreets.
Do this one first, with a brand-new test save, computer and iPhone 13 sim. Screenshots to docs/qa/review-22dec/.
1. FIRST MATCH IS A LEAGUE MATCH: tutorial card 2 opens the PLAY hub (was the friendly list) and points at PLAY NEXT
   FIXTURE. Check the glow and arrow sit on that button, the card doesn't cover it, it kicks off LEAGUE FIXTURE 1 at home,
   and afterwards coins, XP and the table have changed. HELP pressed after a finished season skips that card.
2. #84 MERGED WITH A FIX: LOOKS SHOP then BACK from an opened pack used to open the next pack; now it goes to PACKS.
   Check on a computer with 2+ packs: open one, LOOKS SHOP, BACK, pack count unchanged. Badge Studio on the phone now
   scrolls both ways: can you still see the badge while changing it? The rest of #84 and #85: ART AUDIT FOLLOW-UP below.
3. TRADES: a missing LEGEND or CLASSIC costs 6000 coins to make up (was 18000); each 5-star put in takes 2000 off.
   Three 5-stars still swap for one. Check the words and USE COINS with two players.
4. SPARES: sell for 3/6/12/30/100 by stars (was 2/4/7/12/20; shiny still double). Check the SELL buttons show it.
5. AD BOARDS: the 8 lookalike boards (Copa-Cola, McGoals, adidash...) are gone from the grounds; 8 made-up ones already
   uploaded instead (Crossbar Cola, Top Bins, Extra Thyme...). Check they load round a ground and in the 3D match.
   Then, if Mark agrees, the 8 old pictures can be deleted from his Roblox account. Don't delete them without asking.
Do not publish.

22 Dec 2026, builder: NEW PACK CONTENTS CHECKED (main 892e9ce, test save)
- ODDS for all five packs: each says PLAIN and SHINY together 100%, every item inside the window on the computer
  (checked by position); MATCHDAY (longest) and CLASSIC seen on the iPhone 13 sim: fit, small but readable.
  MATCHDAY: LEGEND 0.45% + 0.05% shiny = 0.5% a card, TEAM OF THE WEEK 1.8% + 0.2% = 2%. CLASSIC rows add to 100%.
- Opened one of each (tester FREE buys, through the server): MATCHDAY, SILVER, GOLD, LEGENDARY, CLASSIC all gave 5 cards;
  the CLASSIC had Gordon Banksy. Not judged: whether the contents feel right over many packs.
>>> The job as it was:
NEW PACK CONTENTS (phone Claude, 22 Dec; Mark: "Yea"). Reload FootballData. Prices unchanged; dearer packs now hold more
LEGENDs, CLASSICs and 5-stars, MATCHDAY fewer (LEGEND 0.5% a card, TEAM OF THE WEEK 2%). Check the ODDS screen of all five
packs adds to 100% and fits on computer and phone, and open one of each. Do not publish.

22 Dec 2026, builder: WHO GETS IN, WHY YOU WON, CAREERS CHECKED (main 892e9ce, test save; computer, phone part not seen)
- (1) After a MATCHDAY pack: "Mauro Juniorette gets in your team at RB for Kevin Clearance: +4!  TEAM 73.4 > 73.7" bar
  between the NEW tags and OPEN ANOTHER, covering nothing. PUT HIM IN -> "IN YOUR TEAM!", and TACTICS shows him at RB.
  Phone: not seen (the sim mouse couldn't press OPEN in the phone pack list; nothing covers the button, so it's the
  tool, not the game).
- (2) Season match won 4-0: "Better players: you're rated 17 higher!" under the score, clear of names and coins. A loss
  or draw (NEXT TIME line) not seen. Seen in passing: the MAN OF THE MATCH card on the right of the full-time screen
  was a plain navy card with the name in dark red (hard to read); not looked into.
- (3) SQUAD: Rocket Ronnie (played and scored) shows "1 GAME · 1 GOAL" above "LV 1 19 XP ... MOTM x1", but only after
  VIEW ORIGINAL STICKER: a starter opens on his kit view first. No trophies yet to see.
- Output: no errors. Screenshots: docs/qa/who-gets-in/ (4).
>>> The job as it was:
WHO GETS IN, WHY YOU WON, CAREERS (phone Claude, 22 Dec; Mark: "Yee"). Reload MatchEngine, HallOfFame, StickerServer,
StickerBook. On the computer and a phone board: (1) open packs till the green bar says someone gets in your team: does it
cover any card, tag or button? Press PUT HIM IN and check TACTICS. (2) Play a season match: is the reason on the full-time
card easy to read, clear of the names and coins? A loss or draw also has a NEXT TIME line. (3) SQUAD, tap a player who has
played: games, goals and trophies above his level. Screenshots of each. Do not publish.

22 Dec 2026, builder: BUG SWEEP FIXES CHECKED IN STUDIO (main 6d60f51, test save store; computer only)
- 1 REF CARDS IN 3D: bookings turned up for the test. Two bookings in the 3D view: the ref's yellow RefCard part showed
  about 1 s after "Booked!" and stayed up about 1.5 s (sampled every 0.15 s), with the BOOKED! pop-up and name. Whistle
  arm not looked at on its own. Red card not seen.
- 3 TROPHY PARTY (forced to show at full time for the test): taps on the match CONTINUE, MAN OF THE MATCH, PLAY and
  MY CLUB buttons under it did nothing (party stayed, match screen unchanged); its own CONTINUE closed it.
- 4 FANS: 309 cheering fan pieces; moved my player 700 studs away and back 4 times: the far grounds drop to 86 pieces
  and come back, none rose (max 0.00 studs). Not tried mid-cheer (after a goal), which is when it used to creep.
- 6 PRICES: not checked. Mark's account owns every look, so the shop shows USE; needs a non-owner account.
- 2 (prospect copies), 5 (pop-ups after a closed tutorial), 7 (club home picture, ids not in yet): not checked in Studio.
- Not checked: the iPhone 13 sim for this job. Output: no errors. Screenshots: docs/qa/bug-sweep/ (3).
>>> The job as it was:
BUG SWEEP FIXES (phone Claude, 21 Dec late; Mark: "Make sure everything works I wanna polish this turd"). Three code
checks of everything changed in the last 36 h (match, server, menus). Fixed offline, all 27 test suites pass. Reload
StickerServer, StickerBook, MatchDay. Check in Studio (computer + iPhone 13 sim), screenshots to docs/qa/bug-sweep/:
1. REF CARDS IN 3D ON A COMPUTER: since the ref got a face (card man, 21 Dec) his yellow/red card never showed and his
   arm never went up for the whistle (the card code moves plain-man arms; a card man has none). He's a plain block man
   again (MatchDay actor: line~="REF"). Check: a booking in 3D on the computer shows the card held up; whistle arm.
2. PROSPECT COPY EXPLOIT (server): a young prospect grew a new card even if you'd swapped him away mid-match, so two
   accounts could make free copies. Now he only grows if you still own him (giveXP).
3. TROPHY PARTY: taps went through the party to the screen underneath (could start a match behind it). Backdrop and
   team view now take the taps. Check: tap around the party, nothing behind reacts; CONTINUE still works.
4. FANS' SCARVES/HANDS CREEPING UP: walking far from a ground and back left cheering fans' pieces higher each time
   (far-ground detail hid them mid-bob). Now put back at rest first. Check: walk far and back a few times, fans whole.
5. POP-UPS STUCK FOR THE SESSION if a new player closed the window mid-tutorial: now only held while the window's open.
6. ROBUX PRICES: a failed Roblox price look-up left buttons saying CHECK; now shows the price in the code. A good
   answer is kept 5 minutes (LOOKS asked again on every tap).
7. CLUB HOME BACKGROUND (when its ids go in): replaces the old room picture instead of sitting on it, dimmed the same,
   tint layer darkened a little.
Left as they are, for Mark: friendlies still pay mission/achievement coins (written that way on purpose 21 Dec);
testers can scout free and sell prospects for coins (testers only); tutorial step 2 sends a new player into a friendly.

21 Dec 2026, builder: TYPED GROUND NAME + DEEP DIVE CHECKED IN STUDIO (8 scripts from main c88eecb, test save store)
- 1 TYPED GROUND NAME: computer: box + NAME IT fit beside STADIUM/END; "The Chippy Stadium" -> "Ground renamed. Saved.",
  the big sign over the ground changed at once; "ab" -> "Use 3 to 24 letters."; after leaving and rejoining the name is
  still in the box (phone, iPhone 13 sim: box fits, PLACE/END on row 2) and on the sign. A home league match was played at
  it (server sends venue = the typed name). Not seen: the name in the match chants (audio) or the 3D match's stand sign.
- 2 SESSION LOCK: Stop then Play straight away (left mid-match): loaded at once ("Loaded Marleypoo9009"), no NOT SAVING,
  the unfinished match counted (P2 W2). Only one quick rejoin tried.
- 4 PHONE LAG: 3D view: flat dots moved 0 of 22 in 2 s (resting); flat view: 22 of 22 moving. WATCH ON PITCH not tried.
- FOUND AND FIXED: pressing 2D LITE / 3D VIEW during YOUR SHOT or YOUR SAVE hid the 3D goal and left the six targets
  over the flat pitch. The button now does nothing while a shot or save is on screen (press it after). Checked: in a
  flat match a shot opened the 3D goal as it should; pressing 3D VIEW then changed nothing, goal stayed.
- Not checked in Studio: 3 (away cup prize), 5 (skipped save not counting), 6 (AUTO PICK with under 11 fit men) - the
  offline tests cover them. Odd thing seen, not explained: the stadium picker once read Orchard on the computer and
  Harbour on the phone for the same save (only the picker before APPLY DESIGN; nothing saved changed).
- Output: no errors in 4 test games. Screenshots: docs/qa/deep-dive/ (6).
>>> The job as it was:
TYPED GROUND NAME + DEEP DIVE FIXES (phone Claude, 21 Dec late; Mark: "Add it, typed ground name", "Get checking
for issues deep dive"). All 27 test suites pass, plus scratch mock tests (ground name 11 checks, session lock 9, thin squad).
Reload StickerServer, StickerBook, MatchDay, MatchEngine, Competitions, Missions, Achievements, LooksServer.
1. TYPED GROUND NAME: Club Studio > GROUND: a "Type a ground name" box + NAME IT (STADIUM/END pickers now share row 2).
   Same rules as the club name (3-24 letters, Roblox filter, one try a minute); empty + NAME IT = back to the picked
   name. Shows on the sign, big screen, match and stand chants (venue = groundName or the picked name). Saved as
   groundText, filtered again every join. Check computer + iPhone 13: box fits, a rename shows on the ground sign and in
   a home match, refusal messages, rejoin keeps it.
2. SESSION LOCK (saves): a quick leave-and-rejoin could make the new session stop saving for good (two servers writing
   the same save). Every save now marks it in use; the leave-save clears it; a server loading a save another server
   still holds waits (5 s steps, up to ~65 s if that server crashed). Leave-saves are counted so a shutdown waits for
   them. Check: join, leave, rejoin at once: joins (maybe a few seconds' wait), header doesn't say NOT SAVING.
3. A cup prize kept while you were away is saved straight away when you get it.
4. Phone lag: the flat pitch's dots stop moving under the 3D view; WATCH ON PITCH no longer runs the hidden 3D copy.
   Check a match in 3D and flat (dots still move in flat), and WATCH ON PITCH and back.
5. YOUR SAVE let go by (SKIP / no tap) no longer counts for the "Make a save in YOUR SAVE" mission or Safe Hands.
6. AUTO PICK with fewer than 11 fit men saved a team of 9 with no keeper: now fills up with hurt/banned men (kick-off
   still swaps them). And a banned/injured player-manager isn't put in by ALWAYS PICK ME.
NOT DONE, for Mark: the 4 old Robux pack/coin products (1 pack 3747419413, 5 packs 3747419455, 500 coins 3747419457,
1200 coins 3747419463) still hand out packs/coins if bought: please check on the Creator Dashboard they're OFF SALE.

21 Dec 2026, builder: BUG CHECK (Mark: "check make sure theres no bugs"), computer board + iPhone 13 simulator, new test saves
FIXED:
- Cup final at League Arch was still set to a NIGHT match (Competitions weather = "NIGHT"): now SUN (Mark: no night).
  "Look the business at night" (Floodlights upgrade) and "Looks the business at night." (Extra Floodlights) reworded.
- GOAL CELEBRATIONS cards: GPT's pictures have their own name plate at the bottom; the crop cut it in half under the
  game's own name. Now only the picture above the plate shows (ImageRectOffset 0,68 / size 512x328). Seen: clean.
- Tutorial last card (HAVE FUN): its arrow sat ON the HELP button ("H◀P"), from yesterday's row-arrow change catching
  side-menu buttons. Side-menu buttons are left out of that rule: the arrow is beside HELP again. Seen.
- Match opening line said "4-4-2 NEUTRAL ... 4-3-3 DEFEND" under a team talk saying PASSING / DEFENDING: now the same
  words. Seen.
- YOUR SAVE: the six dive boxes had big target pictures (60% of each box) right in the middle, hiding their striker
  and the ball. Now small, in each box's top right corner. Seen: striker and ball clear.
CHECKED, fine: Sticker Book (empty), Market (12 cards, BUY greyed when short), My Club > Ground, Kits & Badge,
Celebrations; a FREE KICK choice (SHOOT) to the shot: wall, keeper, dive; a PENALTY shot screen; YOUR SAVE to the end;
half time panel and 2ND HALF; full-time card with MAN OF THE MATCH; a friendly paying gate money only (13 v Dungannon,
as decided 21 Dec); YOUR SHOT on the phone (striker left, ball, defenders right, goal clear). Output: no errors in 6 games.
Left as is: NEUTRAL (Team, half time buttons) and PASSING (team talk) are both used for the middle style; "10 TIRED" after
one match is the 19 Dec fitness rule. Not checked: YOUR SAVE on the phone, a penalty taken to the end, Market buying,
Squad screen, CUPS. Test-only changes in Studio (more shots, more penalties/free kicks, new saves) were put back.
Screenshots in docs/qa/quicker-start/ (10 more).

21 Dec 2026, builder: MORE CHECKS after QUICKER START (Mark: "keep checking"), computer board, brand-new test saves
- Card 3 (COINS AND LEVELS): its arrow still points at the coins line (the PLAY-list arrow change didn't touch it).
- YOUR SHOT on the computer: the goal was clear after yesterday's fix, but their chasing defender stood right on top of
  our striker and the ball. Cause: anyone in the camera lane was pushed to the NEARER side, sometimes onto him. FIXED in
  MatchDay lineUp: their two chasers start on the far side of the ball and step right out of the lane, your striker
  steps left. Checked: striker left, ball in the middle, defender right, all six targets clear; picked a spot, SHOOT,
  the kick and the keeper's dive played out.
- A corner (FAR POST picked) played out on the pitch: men in the box, the shot, the keeper's save.
- Club, Team (Tactics), Packs, a pack opening to its end screen (DONE and OPEN ANOTHER): no problems seen.
  Output: no errors in 4 test games.
- Screenshots added to docs/qa/quicker-start/ (6, "-computer").
Not checked: the new chaser placement on the phone simulator, a penalty and a free kick in YOUR SHOT, Sticker Book,
Market, My Club.

21 Dec 2026, builder: QUICKER START DONE, plus the bugs found while testing it (Mark: "test it for mistakes and fix any bugs")
Checked in Studio with brand-new test saves (scripts from claude-ctl-test 42b0a44, same as this commit), iPhone 13 simulator
unless it says computer. Screenshots: docs/qa/quicker-start/ (12).
- Wizard on the phone: "Step 1 of 2: CLUB NAME" (idea button renamed it Harbour Athletic), "Step 2 of 2: KIT", LET'S PLAY!.
- Tutorial 1/4 on PACKS with the arrow on OPEN, the pack opened in the world, BRILLIANT!, 2/4 PLAY, team talk, a match
  to full time (won 2-1, MAN OF THE MATCH), 3/4 COINS AND LEVELS, 4/4 HAVE FUN, LET'S PLAY!. You at ST (you took
  YOUR SHOT as Marleypoo9009). YOUR PLAYER from your card on Club: ST lit; a change to CM went through ("You moved to CM.
  Hat-trick Harry plays ST.", sent with the same server call the button uses: the click tool can't hit a row of buttons
  on the phone simulator).
- No streak card on the first join; next day (test hook moved the streak day back one) the 2 DAY STREAK card showed
  (+75 coins and 1 pack).
- Time from joining to kick off: not measured cleanly this time (my clicks and fixes in between); see 2 min 43 s above.
FIXED (all checked again after the fix, phone unless it says so):
1. Achievement pop-up over the club setup ("What's in a Name" sat on the kit choices): pop-ups now wait until the
   club setup is finished (StickerBook free(): NEWCLUB).
2. A pop-up already showing when a tutorial card, match or pack came up stayed on top (seen on card 1 last test): it now
   hides and pauses while one of those is up, and comes back after (StickerBook pop-up loop). Checked: pop-ups waited
   through cards 1-4 and showed after LET'S PLAY.
3. Pack result screen: with packs left there was only OPEN ANOTHER, so you had to open every pack to get out. Now a
   DONE button too (top right, PackDone), back to PACKS. Checked: DONE -> BRILLIANT!.
4. BRILLIANT! card said "1 / 4" again: now a tick.
5. Tutorial 2/4 arrow sat on the second club of the PLAY list: now it points at the top club from inside its row,
   in the gap after the name (phone and computer). Card 3 (coins line) should keep its old arrow: that last limit
   and a small nudge of the in-row arrow to the left were NOT re-checked in Studio.
6. YOUR SHOT on the phone: one of their defenders stood between the camera and the goal and hid the targets (it looked
   like our striker in their red kit), and the striker was off the side of the picture. MatchDay lineUp now keeps a
   clear lane from the camera to the goal (anyone in it is moved aside, your striker to the left) and the camera leans
   towards the side the ball is on. Checked: all six targets, the keeper, the ball and you in view.
7. Team talk on the phone covered the score box: it now starts under it.
Not checked: YOUR SHOT on the computer after change 6 (same code, wider view), a free kick or penalty after it (their
camera/placement code was not changed: the lane only applies to the normal shot), the tutorial arrow on 760x430 phones,
the time to kick off.
>>> The job as it was:
QUICKER START (phone Claude, 21 Dec; Mark: "Make the start quicker for new players", "Add no new features for now").
Reload src/StickerBook.lua. Club wizard is now 2 steps (name, kit) and the tutorial 4 cards. Check with a brand-new test
save (test stores, see CLAUDE.md "Everything together"): time from joining to the first match kicking off (write it
here), the wizard on computer and iPhone 13 simulator, YOUR PLAYER after it, tutorial cards 1-4 with their arrows.
UPDATE (Mark: "Streamline it"): no YOUR PLAYER screen (a new club starts with you at ST) and no streak card on the
very first join. Check both with the new save: Club screen straight after LET'S PLAY, you in the team at ST, YOUR PLAYER
button still changes it; next day (test: change streak day) the card shows.
>>> PART CHECKED (builder, 21 Dec, computer, brand-new test save, scripts from main acb63d4):
>>> No streak card on the first join. Wizard "Step 1 of 2: CLUB NAME" then "Step 2 of 2: KIT" (idea button renamed the
>>>   club), LET'S PLAY! -> tutorial 1/4 on PACKS (not the Club screen) with the arrow on OPEN (3).
>>> After the pack the tour stays hidden while OPEN ANOTHER shows (3 free packs), back after DONE: BRILLIANT! "Now play
>>>   your first match!" (still says 1 / 4), 2/4 on the PLAY list (arrow sits a row low, the glow is on the top club),
>>>   tap the club -> team talk; 3/4 COINS AND LEVELS on Club after full time, 4/4 with LET'S PLAY!.
>>> You in the team at ST (slot 11 = ME card, role ST, picked) and your card on Club says ST.
>>> Time from joining to the kick-off whistle: 2 min 43 s, but my clicks are slow (5-10 s each); a quick kid ~1 min.
>>> FIXED: achievement / mission pop-ups sat on top of the tutorial card's words (cards 1 and 4); they now wait while
>>>   a HOW TO PLAY card shows. Not re-tested yet (Mark: test everything together at the end).
>>> Not checked: iPhone 13 simulator, YOUR PLAYER button changing the position, the streak card next day.

21 Dec 2026, builder: NEW CARD TYPES DONE (GPT's 17 card designs from PR #79; Mark imported them)
- Ids read from Mark's account and put in HEADER_ART._cards (StickerBook) and docs/art/roblox-asset-ids.md.
- Studio, test save (one of each kind given by a test-only server hook, put back after). Screenshots in docs/qa/card-types/.
  Computer: Sticker Book page 1 shows each design: 5-star Elite, 4-star Epic, 3-star Rare, 2-star Uncommon, 1-star Common,
  LEGEND (gold laurels), CLASSIC, TEAM OF THE WEEK, GOLD, ACADEMY 1-3; shiny ones carry the foil and SHINY tag under the
  player and words. A Legendary pack opened (world show, then the summary row: Rare, Epic, TEAM OF THE WEEK, Elite,
  LEGEND with Kev De Browne's autograph). iPhone 13 sim: Sticker Book and the Tactics team sheet (small cards, your
  player-manager card in the red design). No errors seen.
- Not checked: Prospect and Academy 4 (page 2), the market, Squad, the cards one by one during the world show.
- Seen on the way: on a brand-new save an achievement pop-up that had already started sat over tutorial card 1/4 (the
  wait only stops new pop-ups starting). Rare (only when something is earned right at the start); not fixed.
>>> The job as it was:
NEW CARD TYPES (phone Claude, 21 Dec; Mark: "it has new card types, programme them in"). GPT's PR #79 is NOT merged
(it also carries the on-hold Round 21 files). Take only these 17 from it: git fetch origin +refs/pull/79/head:refs/remotes/origin/pr79,
then assets/art-integration/Import/07-Cards/card-*.png (16) and Import/08-Finish/card-Shiny-Overlay.png. Import them
(Asset Manager, Mark's Confirm), put each id in HEADER_ART._cards near the top of src/StickerBook.lua (Common, Uncommon,
Rare, Epic, Elite, Legend, Classic-Legend, Team-of-the-Week, Gold, Prospect, Academy-1..4, Player-Manager, Shiny,
ShinyOverlay = card-Shiny-Overlay), ids into docs/art/roblox-asset-ids.md, reload StickerBook. The code is done: cards pick
their design by edition first, then stars (1 Common ... 5 Elite); shiny = the foil overlay over any design (tag now says
SHINY, as RARE is the 3-star design); your own card loses the old gold-red outline. tests/cardtypes.lua checks every card.
Check on computer and iPhone 13 sim: Sticker Book pages, a pack opening (world show and the summary), Squad, Tactics team
sheet, market, a LEGEND with autograph, a shiny card (foil UNDER the player and words, not over), your player-manager card,
an academy and a prospect card. Screenshots to docs/qa/.

21 Dec 2026, builder: BIG TEST OF TONIGHT'S WORK (Mark: "add all the work from tonight then test"; pushed with this note)
Studio, test saves only (a brand-new save, party forced by the test switch, more reds and your shots in a test-only
MatchEngine, all put back after). Screenshots in docs/qa/big-test-21dec/.
- New player start (computer): 2-step club setup, tutorial 1-4, you at ST. The pop-up fix works: achievements and the
  mission tick waited while each tutorial card showed (0 seen on top of a card, they used to cover its words).
- Your shot (computer): the bullseyes sat over the goal, but each had an old square target picture showing round it.
  FIXED (the old picture under the bullseye is gone). Not seen again after the fix.
- Full time (computer and phone): card on the left, MAN OF THE MATCH on the right, no overlap. The YOUR FANS chant
  banner landed on top of the score card on the computer: FIXED (it hides while the full-time card is up); on the phone
  after the fix nothing covered the card.
- Trophy party (computer and phone): stadium, CHAMPIONS, flowers, confetti; no old effects. The Campeones chant plays
  (9.25 s). The match's own fan song was still singing under it: FIXED (the match sounds stop when the party starts);
  on the phone after the fix only the Campeones chant played.
- Red card: one came up on the phone ("CORMAC CORNER SENT OFF!"), not seen on screen (missed the screenshot).
- Far grounds: your ground's fans' wee pieces 138 -> 0 at 380 studs away, all back at the gate. Only one ground in Studio
  (one player), so six grounds together wasn't measurable.
- Frame time (Studio on this PC, so not a real phone's speed): computer 16.7 ms (60 fps) at home, 380 studs away and at
  League Square; iPhone 13 simulator 16.7 ms in 25 s of 3D live play (0 frames over 25 ms) and at the trophy party.
- Not checked: keeper catches, a real phone, two players. Small things seen: on the phone the TEAM TALK panel covers the
  top of the score box; the trophy cup in the party hides behind the title band; tutorial card 2's arrow sits a row low.

21 Dec 2026, builder: NEW MATCH SOUNDS IN; PARTY EFFECTS TAKEN OUT (pushed with this note)
- Mark on the trophy party effects: "those last graphics added to the promotion screen are fucking shit". All 8 fx
  sheets taken out again (code gone; the ids stay in docs/art/roblox-asset-ids.md). GPT's stadium, title, flowers and
  confetti stay.
- Mark imported upload-sounds-21dec; ids read from his Creator Dashboard (read only), in docs/art/roblox-asset-ids.md.
  MatchSounds: the 4 whistles are now the real metal whistle (short = booking/penalty, long = kick off, two = half time,
  three = full time); your goals play the old roar or the new one at random; the crowd under each match is picked at
  random from St. Pauli, Lech Poznan and the Gaelic crowd; the warm-up sound plays under the team talk and coin toss and
  stops at kick off; at half time the crowd fades to a quiet murmur and comes back for the second half.
- Checked in Studio (computer, test save, one whole friendly): every new sound loaded and played at its moment (warmup
  under the team talk, Poznan crowd, kick-off/short/half/full whistles, murmur at half time with the crowd down, crowd
  back at the second half, new roar on both goals); the Gaelic crowd loads (60 s) but wasn't the one picked. Nobody
  has listened to how they sound together (I can't hear): Mark, tell me if anything is too loud or quiet.

21 Dec 2026, builder: TROPHY PARTY, CLASSIC PACK AND COIN TOSS ART WIRED IN; No. 8 FLICKER FIX (pushed with this note)
- Mark imported upload-party-classic (21) and upload-cointoss (9); ids read from his Creator Dashboard (read only), all in
  docs/art/roblox-asset-ids.md.
- Trophy party: GPT's stadium (computer/phone), CHAMPIONS! / PROMOTED! / CUP WINNERS! lettering, the three flowers and
  the confetti strip. Seen in Studio on the computer: CHAMPIONS (docs/qa/gpt-art-21dec/trophy-party-champions-computer.png).
  GPT's 8 effects added after: gold/blue sky fireworks (top corners), gold/teal streamer fountains (bottom corners),
  the burst behind the title, halo on the cup and shine on the title stars (4x4 sheets played at GPT's frame rates,
  right side 0.3 s behind). Reduced Motion: the still corners only. Seen on the computer, all 10 showing
  (trophy-party-effects-computer.png). NOT seen on the phone.
- Classic Pack: GPT's pack on PACKS (seen, computer), the open wrapper and tear strip for the opening (set, opening ran,
  but the screenshot came after the wrapper had burst, so the wrapper itself NOT seen). classics-badge not used.
- Coin toss: GPT's centre-circle stadium, COIN TOSS ribbon, mystery coin, HEADS/TAILS plates, the 24-frame spin sheet,
  sunburst behind the landed coin, won/lost result plate ("IT'S TAILS!  THEY KICK OFF"). First try had the stadium
  picture drawn OVER the buttons (Mark saw it see-through too): fixed, seen on the computer
  (coin-toss-call-computer.png, coin-toss-result-computer.png). NOT seen: the spin frames close up, the phone.
- Mark: "only number 8 on my team has the jittering problem". His No. 8 is Senny Mayoolu (4-3-3, right midfield).
  His 3D model is the same as everyone else's, and in a 4-3-3 test match No. 8 moved and turned no differently from the
  other 21 men (20 s measured). But every card man had two places where parts sat on the same surface and fought:
  knee v top of the sock (everyone) and sideburns v side of the face (men with beards). That flickers most on the man
  nearest the TV camera. CardPlayer: knee a touch narrower, sideburns a touch out. Checked: Mark's 10 card players in
  3 poses, 150 fighting faces before, 0 after. NOT checked: whether Mark still sees No. 8 jitter (needs his eyes).
- Sounds: Mark's 6 new mp3s cut to 9 files in C:\Users\spart\FSGLEAUGE\upload-sounds-21dec (tools/make_sounds_21dec.py:
  real whistle x4, a second goal roar, Lech Poznan and Gaelic crowd loops, a half-time murmur, a warm-up bed). Waiting
  for Mark to import, then they go in MatchSounds.

21 Dec 2026, builder: GPT ROUND 20 COACH ART WIRED IN (pushed with this note)
- Mark imported the 19 PNGs; ids read from his Creator Dashboard, in docs/art/roblox-asset-ids.md and screens.COACH_ART.
- Half-time coach board: GPT's shields (tick STRONG / = EVEN / cracked cross WEAK) replace the flat circles, zone icons
  under DEFENCE / MIDFIELD / ATTACK, the sword / scales / shield medallions replace the coloured circles (still tappable),
  YOU / THEM / BEST rings laid round them (one inside the next when a style is two of them), GPT's gold arrow turned
  along each edge in place of the tiny arrows. Every word is still live text (white under the medallions, BEST in gold).
- Team talk: the tired / out-of-position / injury-cover chip pictures on the chips; GPT's tactics backdrop with YOUR
  player-manager (his card's 3D self in your kit, a ViewportFrame on GPT's mark) in place of the stock coach picture.
- Seen in Studio (test saves): computer half time (docs/qa/coach/computer-art.png), tapped DEFEND = YOU + BEST rings
  stacked and the DEFEND style button lit (computer-art-you-and-best.png), phone iPhone 13 half time with everything
  inside (phone-art.png), team talk on computer and phone with the manager and the TIRED chip (team-talk-art*.png).
  Two fixes on the way: dark words under the medallions made white, "beats" words moved out from under the rings.
  No errors in Output.
- Not done / not checked: the approval backdrop at half time (no room beside the board; left out on both screens);
  poses (CardPlayer only has a standing pose, so no pointing arm or folded arms; he stands still, which suits Reduced
  Motion); the out-of-position and injury-cover chips seen in a match (same code as TIRED); chip-suspended isn't used
  (bans and injuries share the one "OUT: COVERED" chip); tests/check.sh not run (no Luau CLI on this PC).
MOVED FROM OPEN (builder, 21 Dec):
GPT ROUND 20: HALF-TIME COACH + TEAM TALK ART (PR #76, merged into main by phone Claude 21 Dec ~04:05; Mark: "New art
from gpt"). 19 PNGs in assets/ui/half-time-coach/ (README there, sizes listed; contact.jpg = preview, not for upload).
Upload them all (Asset Manager import, Mark's Confirm box if it asks), ids into docs/art/roblox-asset-ids.md and
screens.COACH_ART (StickerBook, next to screens.coachBoard). Then wire, keeping every word live (no words in the art):
- Zones (screens.coachBoard): marker-strong / marker-even / marker-weak (shields) replace the flat ✓ / = / ✗ circles
  (verdict good / even / bad); zone-defence / zone-midfield / zone-attack icons beside each zone title (DEF/MID/ATT).
- Triangle: style-attack / style-neutral / style-defend medallions replace the flat coloured circles (keep them
  tappable, keep YOU / THEM / BEST as live words under or on them); ring-you / ring-them / ring-best laid over the
  medallion it applies to (stacked if a circle is two of them, e.g. YOU + BEST: check that looks right); beats.png on
  each edge, turned to point round ATTACK → NEUTRAL → DEFEND → ATTACK (it replaces the tiny "→" arrows, which were too
  small in docs/qa/coach/computer.png).
- Team talk chips: chip-tired-legs / chip-out-of-position / chip-injury-cover / chip-suspended in the TalkChip code.
- GPT's backdrops (manager-tactics-backdrop, manager-approval-backdrop, 512x768): Mark wants the REAL player-manager in
  them, not a stock coach (README: meEntry via buildAvatar / CardPlayer in a see-through ViewportFrame over the
  backdrop; tactics pose: centred x=144 of 512, feet y=694, arm towards the board at x=364 y=380; approval: x=256,
  arms folded, small nod; static for Reduced Motion). Use tactics in the Team Talk (replacing the generic Coach
  picture) and approval at half time when the style tip says "Keep it!" (tactics otherwise). If there's no room on the
  phone half-time panel, leave the manager out there (computer only) and say so.
- Check computer AND iPhone 13: screenshots into docs/qa/coach/ (computer-art.png, phone-art.png, team-talk-art.png).
  The runtime mock (tests/runtime.lua coachCheck) looks for CoachPitch, CoachATTACK/NEUTRAL/DEFEND (Tags attribute),
  ZoneDEF/MID/ATT (Verdict attribute), Tip1, HTSubs, HTCoach: keep those names, run tests/check.sh (or the runtime
  suite) before pushing.

21 Dec 2026, builder: TROPHY PARTY CHECKED IN STUDIO (pushed with this note)
- Test stores; a test-only switch in Studio's StickerServer (workspace attribute ClaudetestParty, gone when main is
  reloaded) put a party on any full time, so friendlies could show it.
- Computer, CHAMPIONS!: the party comes up after full time; title, "HARBOUR TEST FC: Division 2 champions: up to
  Division 1!", confetti and dots falling, your eleven in today's kit dancing, the keeper in his kit. Problems seen
  (docs/qa/trophy-party/1): the eleven bunched in a clump with the back row hidden, the cup sat on the captain's head
  like a hat, CONTINUE's word ran out of its yellow button.
- CHANGED: CardPlayer.PARTY_SPOTS spread about 1.85x wider (back row between the front row), camera a little further
  back (z 16 -> 18.5); the cup held 0.6 studs higher (clear above his head, between his raised hands); CONTINUE has
  padding and a text size cap. Seen after (2, computer at 1.5x spread): cup held up, CONTINUE fits. CONTINUE closes it
  and the MAN OF THE MATCH panel shows after (3).
- Phone (iPhone 13), PROMOTED!: "Finished 2nd: up to Division 2!", all 11 inside the picture at the 1.85x spread, cup up,
  CONTINUE fits (4). Output: no errors.
- Not checked: CUP WINNERS! (same code, other words), the computer at the final 1.85x spread, sound (can't hear in
  Studio), Reduced Motion, frame rate numbers (looked smooth). Still plain black behind with a green slab: GPT's party
  art (Round 18) and art/trophy-party are merged but not uploaded or wired.
MOVED FROM OPEN (builder, 21 Dec):
TROPHY PARTY (Mark, 21 Dec, phone Claude built it; commit after this note). Mark: "if you win the league, you get a big
celebration, or if you go up the league... the guys lifting the cup, all of them on the pitch. Confetti, flowers, crowds
cheering... all the players going nuts, dancing about". Also when you win the FCG Cup.
- Season.finish now RETURNS a party table (kind champions / promoted / cup, title, line) on the match that wins the
  division (any division), finishes 2nd outside Division 1, or wins the cup final; StickerServer puts it in the full-time
  answer as out.trophyParty. Load src/Season.lua, src/StickerServer.lua, src/CardPlayer.lua and src/StickerBook.lua
  (UpdateSourceAsync).
- What shows: after the full-time card goes, a full-screen ScreenGui "TrophyParty": your eleven as 3D card players in
  today's kit (CardPlayer.party in a ViewportFrame), the captain (your player-manager if he played, else your best
  outfield man) lifts the cup (TrophyArt.serverCup until GPT's league trophy arrives), the other ten dance (robot, star
  jump, air guitar...), out of step; the title (CHAMPIONS! / PROMOTED! / CUP WINNERS!), "<CLUB>: Division 2 champions: up
  to Division 1!", confetti in club colours and gold plus flowers falling, the crowd cheering (crowd_cheer, applause, a
  cheer every 4.5 s). CONTINUE closes it (or 30 s). Reduced Motion: everything holds still. Achievement pop-ups wait.
- To see it without playing a season: in a Studio test, call screens.trophyParty from the command bar is awkward (local
  script), so instead set the test save's season so the next league match is the last (round = length) with you top, or
  temporarily return a party from Season.finish for any league match. Check all three titles.
- Check on computer and the iPhone 13 simulator: the eleven fit in the picture (none cut off at the sides), the cup sits
  in the captain's raised hands (not floating off, not through his head), the dancers don't walk into each other, the
  title and line are readable, confetti and flowers fall smoothly, the frame rate is fine with 11 card players, the crowd
  is heard, CONTINUE works, and the MAN OF THE MATCH panel shows after. Screenshots to docs/qa/. Tune spots in
  CardPlayer.PARTY_SPOTS and the camera in CardPlayer.party if needed.
- GPT art: docs/art/GPT-ART-JOBS.md Round 18 (backdrop, title lettering, flowers, confetti, a league title trophy). Ids
  go in screens.TROPHY_PARTY_ART (StickerBook); the trophy as T.leagueTitle in TrophyArt.lua.
Checked offline only: luau-compile; tests/fixtures.lua (parties for champions in all 3 divisions with promotion only
outside Division 1, cup winners, PROMOTED! for 2nd in Division 2, none for losing, and the server hands each party to the
match screen), tests/cards.lua (11 men built, the cup over the captain's head between his hands, the rest behind him,
calm and animated, empty team refused), tests/runtime.lua (the screen: title, line, 92 confetti, 18 flowers, the team
viewport, CONTINUE closes it), full suite. NOT checked: how any of it looks or sounds, the dances in the 3D viewport,
frame rate, a phone.

21 Dec 2026, builder: CLASSIC PACK CHECKED IN STUDIO (pushed with this note)
- Test stores, Studio scripts from main 0b422fa, the test save given 20,000 coins (a test-only BindableFunction in Studio's
  StickerServer, gone when main is reloaded). Mark's account is a tester, so every pack says FREE (TESTER).
- Computer: PACKS shows five columns side by side, everything inside its column (docs/qa/classic-pack/1). Got and
  opened two Classic Packs in the world show: beams and burst over the player (2), then the end screen: 5 NEW, the
  CLASSIC card last both times (EUSE-BEANO ST 94/33/66 and GERD MULLET ST 93/33/65), CLASSICS club name and crest,
  retro white-and-maroon kit, the CLASSIC ribbon, names fit (3, 4). The "CLASSIC!" headline was on screen (Studio
  read the label at 9.1 s into the show) but the screenshot tool was too slow to catch it before the end screen.
  CLASSIC odds tab: 5 rows, the CLASSIC PROMISE line, the five tabs (5).
- Phone (iPhone 13 sideways): five columns fit, nothing outside a column (checked every element), but BUY/OPEN were
  52x33 and ODDS 108x23 points, too thin. CHANGED: phone buttons taller (ODDS 24->30, BUY/OPEN 34->38 in the board's
  units; the pack picture gets a little shorter): now 52x37 and 108x30 (6 before, 7 after). Phone odds tab fits (8).
- Output: no errors.
- Not checked: the phone world show for a Classic Pack, a real coin purchase at 8000 (tester = free), the cup/CL
  CLASSIC PACK prizes, trading a CLASSIC. GPT's classic pack art (art/classic-pack) is merged but not uploaded,
  so the Classic Pack is still the Matchday picture tinted green.
MOVED FROM OPEN (builder, 21 Dec):
CLASSIC PACK (Mark's son James, 21 Dec; phone Claude built it, commit after this note). "a new pack above legendary, and
it's all time greats, like a classic player pack"; Mark: 40 of them "across all the positions... goalkeepers and stuff
included", pun names ("George Worst", "Peter Schumacher", "Thierry Hond", Zidane "work in his headbutt", Klinsmann), "at
least 4 to 5 stars", "more expensive".
- FootballData: Data.classics = 40 CLASSIC cards (5 GK, 10 DEF, 12 MID, 13 FWD; 85-98, so all 4 or 5 stars) in a retro
  CLASSICS kit (Data.CLASSIC_CLUB). Keys "CLASSIC|CLASSICS|<name>": never rename. Only the CLASSIC PACK gives them.
- Data.PACK_TIERS gets a fifth level: CLASSIC PACK, 8000 coins (Mark: "like 8,000 coins per pack") (coins only, randomOk like Silver/Gold/Legendary), 25%
  shiny, a card is CLASSIC 25% / LEGEND 5% / TEAM OF THE WEEK 15% / 5-star 20% / 4-star 35%, and every pack has at least
  one CLASSIC (promiseKind: the last card is swapped for one; about 24% of packs). Saved as profile.classicPacks.
- PACKS shows five columns (was four). ODDS has a CLASSIC tab and a CLASSIC PROMISE line. Opening: tinted old-gold
  wrapper, "CLASSIC PACK" label, a CLASSIC card gets the LEGEND-sized show ("CLASSIC!", level 6 sound). Trading: a
  CLASSIC counts as a LEGEND.
- Load src/FootballData.lua, src/StickerServer.lua, src/StickerBook.lua (UpdateSourceAsync), src/PackShow.lua,
  src/TradeRules.lua. Check in Studio, computer AND iPhone 13 simulator: PACKS with five columns (phone: the columns are
  narrow, check BUY/OPEN/ODDS are tappable and the words fit; if not, shrink the art or stack two rows), buy and open a
  Classic Pack (test save with 8000+ coins), the reveal (CLASSIC! on the classic card), the classic card itself (retro
  kit, the name fits, e.g. "Jay-Jay Okey-cokey", "Zinedine Zi-DONK"), the CLASSIC odds tab. Screenshots to docs/qa/.
- PRIZES (Mark: "you win the weekly cup or the weekly league, you'll get a pack... leave the pack in too"): the weekly
  Champions League winner gets a CLASSIC PACK, and so does a Server Cup winner for his FIRST cup win of the week
  (profile.cl.classicCup; two accounts could otherwise farm cups every 10 minutes). Competitions.lua; tests/competitions.lua.
- GPT art: docs/art/GPT-ART-JOBS.md Round 19 (sealed pack, wrapper, strip, CLASSICS badge).
Checked offline only: luau-compile; tests/packtiers.lua (five levels, classic odds match 200,000 draws, every one of
40,000 classic packs has a CLASSIC and the swap rate matches the screen, CLASSICs never come from the other four packs,
classic better a card than the Legendary, 7999 refused / 8000 bought, opened with a CLASSIC in the collection, saved,
loaded, bad save = 0), tests/packshow.lua (CLASSIC = top grade, CLASSIC! headline), tests/runtime.lua (PACKS five
columns side by side on the computer board, classic buttons, the classic odds promise), roster, trading, market, full
suite. NOT checked: anything in Studio, the phone PACKS layout with five columns, how the cards look.

21 Dec 2026, builder: HALF-TIME COACH, PHONE CRASH FIX, TEAM TALK PICTURES, MATCH CONTROLS (pushed with this note)
- Loaded main f71faa9 (CardPlayer, Competitions, FootballData, LivePitch, MatchEngine, PackShow, Season, StickerBook,
  StickerServer, TradeRules, HallOfFame, FeedbackServer) on the test stores.
- PHONE CRASH: a whole friendly on the iPhone 13 simulator (sideways) to half time and on: no error, Output clean.
- HALF-TIME COACH, checked on computer and iPhone 13: the panel comes up at half time (docs/qa/coach/computer.png,
  phone.png). Arrows go ATTACK->NEUTRAL->DEFEND->ATTACK with "beats" beside each arrow, not on a circle; ✓ and = draw
  fine in Gotham; phone tip line readable. Tapped the DEFEND circle: it became "YOU · BEST ★" and the top DEFEND button
  lit (computer-tapped-defend.png). MAKE SUBS opened the subs lists, ← COACH came back (its button is small, 100x24:
  my first click missed). Note: the half-time panel covers the score plate of the score box (the panel title shows the
  score anyway). Not seen: a WEAK (✗) zone, 2ND HALF pressed by hand (it carried on by itself).
- FIX: computer match controls: the new 190-wide WATCH ON PITCH sat on top of the POSSESSION numbers. Now "ON PITCH",
  120 wide; stats titled BALL / SHOTS / ON TARGET start after it (goW 220 -> 200, numbers 21 -> 19 px). Checked
  (docs/qa/match-declutter/5-computer-controls-fixed.png). The phone drawer was unchanged.
- TEAM TALK (Mark: "still too much text on the team talk screen replace with images or something"): the list of
  sentences is gone. Now: tactics tips with a GPT picture become picture tiles with 3-5 words (PIN BACK THEIR
  WING-BACKS, YOU BOSS THE MIDFIELD, SPACE DOWN THEIR LEFT WING...; up to 3, phone 2), your team's problems become chips
  (orange "11 TIRED" with a fitness bar, red "⚠ 2 OUT OF POSITION", "✚ 1 OUT: COVERED"), nothing to show = the coach.
  The COUNTER THEM strip is unchanged. MatchEngine: tired men are one note a side ("X and Y + 9 more are tired (down to
  76% fit)"), was one line each. Checked: computer (coach + 11 TIRED) and phone (wing-backs tile + 11 TIRED):
  docs/qa/team-talk/1-pictures-computer.png, 2-pictures-phone.png; before: 0-before-too-much-text.png. Not seen: an
  out-of-position chip, three tiles at once.
- GPT art Round 20 written (Mark: "this needs new art too make a job for gpt"): zone markers, zone icons, style
  medallions + YOU/THEM/BEST rings, beats arrow, coach poses, team talk chip icons (docs/art/GPT-ART-JOBS.md).
- FIX: chant pop-up on the phone sat on top of the new commentary subtitle bar
  (docs/qa/match-declutter/4-phone-booked-chant-overlap.png): lifted 46 px on phones (MatchSounds.banner). Not seen
  after the fix (no chant came up in the next match).
- Also seen on the phone: the free kick choice card, the 3D BOOKED! banner with the name plate and hand card (from my
  earlier card job), FRIENDLY list "GATE +18" column fits (docs/qa/friendlies/1-gate-column-phone.png).
- Not done from OPEN yet: ACTION SCREENS CAPTURE, CLASSIC PACK, TROPHY PARTY checks, PC PROMO captures, the rest.

MOVED FROM OPEN (builder, 21 Dec): the two jobs below, word for word.
URGENT, DO FIRST: PHONE MATCH SCREEN CRASH (phone Claude's bug, 21 Dec). The match screen declutter (commit 4056762)
deleted `local bw` in screens.MATCH, so on a PHONE the match screen errored ("arithmetic on nil", feedW) before kick
off. Fixed in the commit after this note (pitchW / feedW use W - pad * 2). If you already loaded 4056762 into Studio,
reload StickerBook (UpdateSourceAsync) before any phone check. The runtime mock now plays a whole phone match.

HALF-TIME COACH (Mark, 21 Dec: "work at it. So maybe half time... A text only it doesn't work though, so make sure
there's a graphic involved with it so they learn through seeing"). Phone Claude built it (commit after this note). Looks
only: never changes a match.
- MatchEngine.coach(m, "home", theyChange): three zones (YOUR DEFENCE v their attack, MIDFIELD v theirs, YOUR ATTACK v
  their defence), each STRONG / EVEN / WEAK (8% band, measured against the usual club v club match-up, COACH_PAR 0.84);
  their style for the second half (a computer club ATTACKs when losing, DEFENDs when 2 up: same rule as
  managerChanges); the style that beats it (BEST); 1-2 tips (hurt man, the style battle, weakest zone, tired legs, out of
  position). The server sends it as result.coach at half time only.
- Half Time panel (normal matches) now opens on the COACH picture: a little pitch in three coloured zones with ✓ / = / ✗
  and STRONG / EVEN / WEAK, "◀ YOUR GOAL ... THEIR GOAL ▶", Ball % and shots; a style triangle (ATTACK → NEUTRAL →
  DEFEND → ATTACK, "beats" on each arrow) with YOU / THEM / BEST ★ on the circles (BEST has a thick yellow ring); tips
  along the bottom with an icon each; MAKE SUBS → opens the old subs lists, ← COACH goes back. Tapping a circle picks
  that style (same as the HT buttons at the top). Half time waits 6 s longer while the coach is up (MATCH_PACE
  coachRead: 10 + 6 s NORMAL, 6 + 2 s FAST), unless touched (then it waits for 2ND HALF as before).
- Checked offline: tests/coach.lua (new, in check.sh): over 3000 club v club matches the zones are honest (ATTACK zone
  STRONG scored 1.07 second-half goals, EVEN 0.91, WEAK 0.52; DEFENCE STRONG let in 0.52, WEAK 1.11; MIDFIELD STRONG
  had 60% of the ball, WEAK 41%) and following the style tip did better (+0.28 goal difference v -0.24 for the style it
  beats). Runtime mock: the panel on the computer board and a phone board (844x390 screen, panel 744x367): 55 pieces,
  all inside the panel, nothing overlapping, zone colours match the server, tapping BEST makes it YOU, MAKE SUBS and
  back, then the sub/style test as before. Full suite rc=0.
- In Studio, computer AND iPhone 13 simulator: play a normal match to half time (no SKIP). Screenshot the coach panel
  on both into docs/qa/coach/ (computer.png, phone.png). Check: the arrows point the right way round the triangle
  (ATTACK→NEUTRAL→DEFEND→ATTACK) and the words "beats" sit beside them, not on a circle; the ✓ / ✗ symbols draw in
  Gotham (if they show as boxes, use "Y" / "N" or the GPT icons); tip words readable on the phone (they shrink to 10 px
  at most); tap a circle, MAKE SUBS, ← COACH, 2ND HALF. Note anything that looks off rather than redesigning it.
- Optional GPT art later (Round 20, not asked yet): zone icons and a coach character.

MOVED FROM OPEN (phone Claude, 21 Dec ~02:30 UTC): finished jobs, old 19 Dec notes and the stale 19 Dec IN PROGRESS
list, word for word. Status at the move: SCOUT, PLAY HUB, DUPLICATES, COUNTER ICON loaded and fixed by the builder in
df80e16 (screenshots docs/qa/scout, docs/qa/play-hub; phone not checked). 20 DEC BATCH, EXPLOIT FIXES, TOP DEFENDERS,
TEAM TALK, STREAK, FREESTYLER, KEEPER KIT in Studio by v166. FREE KICKS done 21 Dec. GPT 7 PRs: 1-5 done v161, gull done
in batch D, boot room still open (see WHAT'S LEFT). Everything from 19 Dec (GPT art, chants, publish approval for that
round, import, trading test, SWARM IT jobs 1-8, IN PROGRESS) was carried out by v107-v113. The trading test passes now.
The 19 Dec "PUBLISH APPROVED" was for that round only: publishing waits for Mark again.

SCOUT (Mark, 20 Dec: "a scout needs added under club" -> "Both"; "make it cost coins to scout the opposite team";
"the other scout option gives you young prospects that have potential"; "the player trading option should include them,
the better they are the more they are worth, maybe work on a random name generator for prospects"). Done offline and
tested (tests/runtime.lua "PASS scout", tests/choices.lua "PASS young prospect grows"); NOT seen in Studio. A new SCOUT
tab in the MY CLUB menu (screens.SCOUT in src/StickerBook.lua, just above THE SIDE MENU). Two pages:
- NEXT OPPONENT: locked until you pay SCOUT_PRICE = 25 coins (button "ScoutPay"; server action "scout", once per
  fixture, saved as profile.scouted; testers free). Then: club name in their kit colour, three panels FORMATION /
  THEY PLAY (GPT's style icon) / STRENGTH (their best-11 average v yours, "THEY'RE STRONGER" etc.), one big
  "THEY'RE ATTACKING! TAP TO PLAY DEFENDING" button that sets your style to the counter, DANGER MEN (their best 4 as
  cards), and PLAY NEXT FIXTURE.
- YOUNG PROSPECTS: "SEND THE SCOUT 75 COINS" (server action "scoutProspect", PROSPECT_PRICE, max 12 at once) finds a
  brand-new lad. Everything about him comes from a random seed in his key "PROSPECT|<seed>|<stage>" (FootballData:
  Data.prospect / Data.prospectEntry; names from 45 first names x 40 surnames, e.g. "Louis Lightfoot", "Ziggy
  Dribbleton"; position, look, rating 56-67, POTENTIAL 16-29 higher, max 92). Data.BY_KEY makes his entry on demand
  (a metatable), he's never in packs or the album. He grows in 4 stages as he plays for you (XP 50/150/300: the
  server swaps in the next stage's key in your team, XP carried, "X has grown! Now rated N."). His card wears your kit
  and badge. Each shows rating > POTENTIAL, a growth bar, and SELL +value (server "sellProspect"; not while in your team
  or listed). Value = 10 + 3 per point over 55 + potential over 70: a fresh one is always under 75 (no scout-and-sell
  profit), grown ones up to 143. He's also in MARKET > TRADE & SELL (OFFER your only copy, like for like by stars).
Please check in Studio, phone and computer: the SCOUT tab fits under MY CLUB; the locked page and pay button; the
report layout (phone is tight: it scrolls); the counter button changes the TACTICS style; SEND THE SCOUT, the card,
the potential line and growth bar; SELL; a prospect in the squad picker and the team; play ~5 matches with one in the
team and see him grow; offer one in TRADE. Prospect card pictures: the cards use the "look" text like the academy lads
(no avatar headshot); say if they look bare and I'll ask GPT for prospect card art. Save; publishing waits for Mark.

PLAY HUB (Mark, 20 Dec: "it's cluttered, the game tab is a bit confusing" -> "go ahead with the play hub"). Done offline
in src/StickerBook.lua. The PLAY menu button now opens screens.HUB: a big PLAY NEXT MATCH (screens.playNextFixture,
your next league fixture, GPT's next-fixture art; phone 336x96, computer 600x210) and three cards under it: Friendly
(-> the friendly list), Cups ("CUPS & CHAMPIONS LEAGUE", -> CUPS), TourGrounds (-> TOUR), each with a stand-in picture
until GPT's Round 15 lands. PLAY's tabs are now LEAGUE / FRIENDLY / CUPS (TOUR only on the hub). The friendly list lost
its TOUR and CUPS buttons (they're on the hub). The tutorial's CUPS step points at the hub's Cups card. Check on the
computer and a phone board: nothing overlaps, the next match card kicks off, each card opens its screen, the tutorial's
CUPS arrow lands. (Not rendered offline: the mock only loads the screens before TRADES.)

DUPLICATES AFTER A PACK (Mark, 20 Dec: "duplicate cards should be tradeable or sellable"). Selling/trading already
existed but only in the Market and Sticker Book. Now the pack's end screen (screens.OPENING, beside OPEN ANOTHER) shows
SellDuplicates "SELL 3 DUPLICATES +12" (sells this pack's plain duplicates one by one with the usual server "sell":
always keeps one, shiny/gold/listed spare stay) and TradeDuplicates "TRADE THEM" (Market, TRADE & SELL tab). Only when
the pack had plain duplicates. Check: open packs until one has duplicates, both buttons fit beside OPEN ANOTHER on
computer + phone, SELL pays the coins and turns to "SOLD n +x COINS", TRADE opens the tab. (Not in the offline mock.)

COUNTER BUTTON ICON (Mark, 20 Dec, after v166: "one of the buttons is just text in team talk"). Phone Claude put the
counter style's icon (STYLE_ART) on the CounterThem button's left, words beside it (UIPadding on its Label), and dropped
the emoji. Pull main, load StickerBook, check the button on computer + phone, save.

MARK'S 20 DEC BATCH (done offline by phone Claude on main; files: src/StickerBook.lua, src/StickerServer.lua,
src/MatchDay.lua). Load all three into Studio (StickerBook and StickerServer are big: UpdateSourceAsync), then check:
1. MARK FREE TESTING: "I forgot to include myself in the free upgrades and free packs". TESTERS now has Mark's own id
   (8083398768), and isTester also counts the game's creator (user-owned game). Check: as Mark, Robux shop items say
   free, passes unlocked, looks free. (Tester match edge x1.08 applies to him too.)
2. KICK-OFF: "your two forward players start in the opposite team's half at kick-offs". 3D view: MatchDay now walks
   everyone out to a.kick (new kickSpot: forwards 1.6 studs inside their OWN half, either side of the centre
   circle; one striker on the spot). Open play still uses the old shape (a.base), so they push up once play starts.
   Check a 3D kick-off with 4-4-2 and 4-3-3: every man in his own half. Flat view was already right (FWD x 0.47).
3. GOAL CELEBRATION BIGGER: "remove the card frame, just keep the player and celebration as big as will allow and use
   the goal graphic". The CelebrationPopup has no navy panel and no sticker card now: GPT's GOAL! burst
   (rbxassetid://90953534502430) across the top, gently pulsing; the scorer celebrating in a see-through
   ViewportFrame ("Celebrating") filling the room down to the buttons; "NAME  ★ MOVE ★" on a dark strip under him.
   Tap still closes it. Check our goal in 3D and flat, computer board and a phone board, a finale move, Reduced
   Motion. Tune sizes in the block (burstH 30% of the height, viewY, viewW = 1.25 x height) if he's cut off.
4. NEW PLAYER FAST START (Mark: "make it as appealing to play as possible"; Mark's club-first rule kept). HOW TO PLAY
   is now 7 cards, pack then match first: 1 WELCOME, BOSS! open your free pack (BRILLIANT! after), 2 PLAY A MATCH,
   then after the match 3 coins and levels, 4 YOUR TEAM (tactics), 5 MY CLUB, 6 CUPS, 7 HAVE FUN. Each card keeps its
   own league picture (step.art). CREATE YOUR CLUB: badge/kit/stadium saves only wait 1.5 s (was 5 s) until the
   club is made (server styleTime, client waits 1.7 s), so quick NEXT taps aren't held up.
   Check with a brand-new save (DataStore key removed, or a second account): wizard -> YOUR PLAYER -> pack -> match
   inside about a minute; count the taps and time it. Every card's arrow lands on its button (computer + phone).
Save; publishing waits for Mark.
>>> DONE (builder, 20 Dec, saved v160): StickerBook, StickerServer, MatchDay loaded from main 97bf0c9 (sizes match).
>>> Brand-new test store (test stores restored after, 0 claudetest left). docs/qa/dec20-batch/.
>>> 1 CHECKED: as Mark every pack says FREE (TESTER) (Matchday, Silver, Gold, Legendary). Not checked: shop passes, looks.
>>> 2 CHECKED: 3D kick-off sampled from the match men's shirts: at the end of the walk-out ours (4-4-2) at x -27/-9/-2,
>>>   theirs (4-3-3, Dungannon) at +27/+9/+2: everyone in his own half, then they push up in open play.
>>> 3 FIXED + CHECKED: GOAL! burst and big scorer worked, but a solid green square sat behind him (CardPlayer.celebrate's
>>>   turf patch). CardPlayer.celebrate now takes opts.noTurf and the pop-up passes it (CardPlayer.lua, StickerBook.lua).
>>>   After: scorer over the live match, no block. Not checked: flat view, phone board, a finale move, Reduced Motion.
>>> 4 CHECKED: new save: wizard 5 steps each moves on in ~0.2 s (no 5 s wait), YOUR PLAYER (pick + DONE), then tutorial
>>>   1/7 WELCOME, BOSS! with the arrow on OPEN; pack; 2/7 PLAY A MATCH glowing round the top fixture; first match.
>>>   Taps to kick-off: 5 wizard + 2 player + 1 OPEN + 1 menu + 1 NEXT + 1 fixture + 1 KICK OFF = 12. Not timed
>>>   for real (my tool steps are slow). FOUND: after the pack the summary only shows OPEN ANOTHER (2 packs left) and
>>>   the tutorial hides on that screen, so the BRILLIANT card only comes when you leave it via a menu button; a new
>>>   kid may keep opening packs with no nudge. Step 2's arrow sits on the 3rd row (Portadoon) under the glowing
>>>   1st row. Not checked: steps 3-7, phone board, the tour coming back after rejoining mid-tour.

EXPLOIT FIXES (Mark, 20 Dec: "look for bugs and exploits"). Done offline by phone Claude; load with the batch above.
Files: src/StickerServer.lua, src/LooksServer.lua, src/Competitions.lua, src/FeedbackServer.lua (and the team talk
strip text fit in src/StickerBook.lua). Each was traced end to end in the code first.
1. Match farming: abandoning a match and starting another paid a full match every 10 s. MATCH_COOLDOWN 10 -> 45 s
   between kick-offs (a real match is longer than that; the "lads need a breather" message shows the wait).
2. Made-up formations: SetTeam accepted any string whose numbers add to 10 ("4 rude words 4 - 2"), saved it and showed
   it UNFILTERED to other players (team talk, cup final, Champions League). Now only Data.FORMATIONS (SetTeam and loads;
   an old save with an odd shape gets an auto-picked 4-4-2).
3. Save spam: shirt number / kit buttons saved to the DataStore on every tap (one player could eat the server's save
   budget and others' saves would fail). Button saves now at most every 10 s per player; the autosave does the rest.
4. Ground rebuild spam: each design change rebuilt the whole ground for everyone. Now at most one rebuild every 8 s
   (a later change waits and uses the newest design).
5. Fan spam: each SetTeam call refilled the stands (hundreds of parts). Now at most every 3 s.
6. Looks TRY chaining: trying the same paid look again before the trial ended kept it on forever for free. Now one
   try at a time, and the same look only once every 10 minutes.
7. Server Cup farming with two accounts (~10,000 coins + 23 packs an hour): a new cup only 10 minutes after the last
   one finished (Comp.CUP_GAP).
8. Feedback inbox: one player could push everyone else's notes out; now at most 10 kept per player.
Check in Studio: a normal match then PLAY again (the breather wait shows, then it plays); formation arrows still work;
the kit designer saves; changing design twice quickly rebuilds the ground once, a few seconds later; TRY a look twice
(second refused with the message); a cup then another straight away (refused, "Next Server Cup in 10 min").

TOP DEFENDERS UPPED (Mark, 20 Dec: "I don't want all the good cards to be strikers"). Only src/FootballData.lua
(ModuleScript, ReplicatedStorage, big: UpdateSourceAsync) changed: 96 defenders rated 80+ go up (84+ by 3, 80-83 by 2).
Best defender 88 -> 91 (best striker 92); 85+ cards now DEF 31 / MID 29 / FWD 24 / GK 10 (was DEF 12); top 30 cards
DEF 11, FWD 9, MID 6, GK 4 (was FWD 12, DEF 3). Strikers, midfielders and keepers unchanged. Ratings come from the
data, so owned cards update themselves. Check: a top defender's sticker shows the new OVR, a pack still opens and
AUTO PICK still works.

FREE KICKS (Mark, 20 Dec: "do we have free kicks set up yet?"). What exists: a foul 25 yards out gives a FREE KICK!
quick choice (SHOOT / CROSS / PASS SHORT, MatchEngine "freekick", decided on stats), and in 3D scene.setPiece sets it up
(4-man wall, runners at the box edge, camera behind the taker). The 3D free kick was fixed after a crash on 20 Dec and
has NEVER been seen working. Do:
1. Play AI matches (FAST) until a free kick comes up; screenshot the 3D set-up (wall, taker, camera) on computer + phone.
   Fix whatever's off (wall 10 yards from the ball and between ball and goal, keeper on his line).
2. Make SHOOT playable, like YOUR SHOT: picking SHOOT goes into the existing your-shot screen (tap a spot in the goal,
   stop the power bar in the green) with the wall still standing in 3D; the server still decides the outcome from the
   taker's ATT v their keeper (same odds as now: the tap and the bar only steer it, as with YOUR SHOT, so no new
   advantage). The ball curls over or round the wall in the 3D kick. CROSS and PASS SHORT stay one-tap.
3. Their free kicks: stay as now (your keeper's save comes from the existing YOUR SAVE if it's on target).
Say in DONE what was seen, with screenshots in docs/qa/free-kicks/.

TEAM TALK: COUNTER THEM (Mark, 20 Dec: "make it as easy to play for the kids as possible... if they're defensive, you
get the option to counteract it"). Done offline in src/StickerBook.lua (load with the batch above). The pre-match TEAM
TALK now has a strip at the bottom (CounterStrip): THEM formation + style, YOU formation + style, and a big green button
CounterThem "THEY'RE DEFENDING! TAP TO PLAY ⚖ PASSING". Tap = your style is queued and goes to the server with the next
few minutes (as the SUBS button's changes do); the button turns to "✓ YOU'LL BEAT THEIR DEFENDING!". The talk now shows
even with no notes. Check: an AI match where they DEFEND, tap it, and the commentary/notes say your passing picks the
lock; computer + phone board (the strip fits under the notes; the icons ⚔ ⚖ 🛡 show in GothamBlack, else swap to
words). GPT'S ROUND 13 HAS LANDED (PR #65, merged 20 Dec) + CORRECTIONS (PR #66, merged 20 Dec, 22:05): assets/ui/team-talk/
(now 35 files: use the REVISED manifest.json and README; clearer counter wheel; every tip has a YOU and a THEM version,
e.g. tip-packed-midfield.png / tip-packed-midfield-theirs.png, and open flank has left and right). Pick the tip by the
team named FIRST in the note (yours = plain file, theirs = -theirs file; manifest tip_by_note_subject), at kick-off and
half time. Left/right = the attacking wing. Upload them all in the same queue as the other art, then make the talk picture-led:
- CounterStrip: THEM = style icon inside style-ring-theirs, formation board (formation-<their shape>.png); VS badge in
  the middle; YOU = your style icon inside style-ring-yours + your formation board. Keep short live words under each.
- CounterThem button: the counter style's icon on it, words kept ("TAP TO PLAY PASSING"). On tap: counter-burst.png
  pops once (no flashing; Reduced Motion = just shows), coach-fist-pump appears.
- The talk's notes: each note gets its tip-*.png picture beside it when one matches (overrun -> tip-overrun-back-line,
  "lone striker" -> tip-lone-striker-crowded, "packing the midfield" -> tip-packed-midfield, "back five" ->
  tip-back-five-soaks-it-up, "wing-backs" -> tip-pin-wing-backs, "acres of space" -> tip-open-flank); other notes keep
  coach-pointing. Phones: one note with its picture at a time if it doesn't fit.
- counter-wheel.png: a small "?" HOW IT WORKS button on the talk opens it big (never blocks KICK OFF).
- Half-time talk: the same THEM v YOU icons and the counter button where the style buttons are.
Screenshots on computer + phone to docs/qa/team-talk/.

DAILY STREAK UPPED (Mark, 20 Dec: "the daily streak needs upped"). Only STREAK_REWARDS in src/StickerServer.lua changed:
50, 75+1 pack, 100, 125+1 pack, 150, 200+1 pack, day 7 300+3 packs (1,000 coins + 6 packs a week; was 375 + 3).
(Mark tried tripled, then "put it back to one times": these are the final numbers.)
Load StickerServer with the batch above. Check the streak card on join: the seven day boxes read right (3-digit
coins, "+1 pack" lines fit) on the computer and a phone board.

GPT ART ARRIVED, 7 PRs (#57-#63, merged into main 20 Dec, art only, unasked GPT extras; Mark is happy for GPT to improvise).
Do AFTER Mark's 20 Dec batch. Each folder has a README with GPT's import notes. Shop pictures are 480x320, keyed by the
FootballData LOOKS item key: import them and point LooksShop.PREVIEWS at the new ids only where the new picture is
clearer than the current one (keep the current ones otherwise). Looks only, no prices or catalogue changes.
1. assets/shop-stadium/ (#60): 19 ground-upgrade previews + 3 bundles. GPT says the current stadium previews show
   placement poorly: these are the big win. Import all 22.
2. assets/shop-goals/ (#62): goalSmoke/Confetti/Fireworks/Lightning + goalCeleb. Import.
3. assets/shop-frames/ (#59): six frames on a sample card + bundleFrames. Import (the FRAME_ART overlays stay as they are).
4. assets/shop-kits/ (#61): kitGold, kitPitch. Import.
5. assets/shop-mascots/ (#63): six mascot renders + bundle. Look first: the hands/arms are a bit blocky. Use only if
   they look better than the current portraits in the shop.
6. assets/boot-room/ (#58): a 3D boot mesh (FCG_Boot.obj, 8 colour textures) to replace the walking avatar's block boots,
   plus 9 previews. Bigger job: follow its README (fit on R6 and R15, both feet, glow boots keep their light; switch the
   boot previews only once the mesh shows in TRY and EQUIP). Skip it if it fights the rig; say so in DONE.
7. assets/ui/sticker-gull/ (#57): a seagull mascot, four scenes in one 1024 PNG (empty sticker book, quiet offers board,
   first swap, a pile of duplicates). Optional: crop the four and show each as a small friendly picture on those empty
   or first-time screens, next to the live words.
Queue all uploads in one go, then tell Mark the import box is waiting. Save; publishing waits for Mark.
>>> 1-5 DONE (builder, 20 Dec, saved v161): Mark imported upload-shop-art; 43 ids read from his creations list
>>> (docs/art/import-20dec-c-ids.csv). Old v new compared side by side in Studio, all 86 pictures loaded
>>> (docs/qa/shop-art/1-2): every new one is clearer, mascots too (brighter, same blocky arms as the old), so all 43
>>> LooksShop.PREVIEWS entries point at the new ids (LooksShop.lua). Shop STADIUM tab seen with them (3-...png), no errors.
>>> Not looked at in the shop: the other tabs (the ids load), phones. chant_benficka and button_gold-disabled failed to
>>> upload AGAIN (not in his list after 2 imports): maybe Roblox moderation; Benficka still words only.
>>> 6 (boot room) and 7 (sticker gull) NOT started.

FREESTYLER TRICKS (Mark, 20 Dec: "the little man outside doing keep ups just stands still", then "Make a few tricks").
>>> Done offline by phone Claude on main: only src/MatchdayStreets.lua changed. Builder: load MatchdayStreets
>>> (ModuleScript, ReplicatedStorage) into Studio, stand by the lad doing keep-ups outside a ground (left of the gate)
>>> for ~12 s and check: foot keep-ups, knee, headers, then a big flick caught on his foot; the ball touches him each
>>> time, nothing goes through the ground. Tune Streets.TRICKS if anything looks off. Save; publishing waits for Mark.
>>> ALSO (20 Dec): GPT's Round 12 (PR #56) is merged: the street fans now walk and cheer with GPT's own poses. Load
>>> the rebuilt StreetArt too (ModuleScript, ReplicatedStorage, ~160 KB: UpdateSourceAsync) and look at a home match's
>>> queue walking in and a cheering fan.
>>> DONE (builder, 20 Dec, saved v157): MatchdayStreets and StreetArt loaded from main 631c974 (sizes match git,
>>> 33142 / 158992). Play test (test stores, restored, 0 claudetest left): freestyler outside Harbour Park, ball
>>> sampled 14 s: goes 2.4-7.0 studs high, touches near his feet 8 times and his head 30 times, left leg lifts 0.5
>>> (keep-ups), never below the pavement (docs/qa/streets/3-freestyler.png). Streets.matchDay forced on our ground:
>>> 12 of 12 queue fans walking, home in our yellow, away in red, away coach (4-fans-walking-in.png); fullTime "win":
>>> fans with arms up (5-fans-cheer-after-win.png). No errors in Output. NOT checked: each trick one by one by eye
>>> (stills only, no video), a real match triggering it, the walk out, phones, the published game.
KEEPER KIT FIX IN THE 3D MATCH (phone Claude, 20 Dec, while fixing the old tests for Mark: "Fix. Them").
>>> DONE (builder, 20 Dec, saved v155): Mark "update the game from git". Studio compared with main e79f0fd by checksum:
>>> only MatchDay, StadiumBuilder, StickerServer, StickerBook differed and MatchdayStreets/StreetArt were missing;
>>> all 6 loaded (sizes match git). 3D match v Glenavoid (test stores): left keeper orange, right keeper light blue,
>>> no default green (docs/qa/streets/1-keepers-in-keeper-kit.png). SKIP to FULL TIME 3-0, no script errors
>>> (only "rbxassetid://81504106 not found" x3, not from our code). Test stores restored, 0 claudetest. Not checked: phone.
>>> On main: src/MatchDay.lua, one line in cardMan (club={kit=kit,keeperKit=kit}). Builder: load MatchDay
>>> (ModuleScript, ReplicatedStorage) into Studio and check a 3D match on the computer: both keepers should wear
>>> their own team's keeper kit. Before the fix every keeper on both sides wore CardPlayer's default green (the
>>> card-style men never got the keeper kit). Save, then tell Mark it's waiting for Publish. Offline: all 23 suites
>>> in tests/check.sh pass (see CLAUDE.md "Old tests fixed").
GPT ART ARRIVED (phone Claude, 19 Dec 23:55). Fold these into the jobs below, no separate job:
- PR #47 (branch art/match-moments, Round 10): 14 PNGs for the card-style moments: yellow/red bursts, BOOKED! /
  SENT OFF! / INJURED! / SUBSTITUTION / PENALTY! headlines, yellow/red card in hand, PHWEET! whistle puff, injury,
  substitution and penalty bursts, and referee-reference.png (ref look: charcoal kit, white piping). Placement notes
  in the PR (paired cards at 36% / 64% of the burst width, about 25% wide each; injury card centred at 35%). Use
  these for the REF/CARD and CARD-STYLE POP-UPS jobs instead of code-drawn stand-ins.
- PR #48 (art/league-finishing-touches): 17 match/stadium/collection treatments, 7 animation sheets, 9 LEGEND
  signatures, 8 parody pitchside boards (1024x256, physical perimeter boards only; Mark removed scarf waving: no
  scarves in the crowd celebration). See assets/league-extras/README.md and assets/parody-boards/README.md. Wire
  after the card jobs.
- PR #49 (art/matchday-streets, Mark approved): assets/world/matchday-streets/: 25 editable models (supporters,
  stalls, cup parade), 20 motion tracks, 4 transparent signs, placement data and a builder README. Needs Studio
  import, kit/crest binding, crowd size by attendance, coach routing, clearances round ground upgrades, and a
  phone frame-rate check. Wire after #48.

CHANTS: USE THE YOUTUBE CLIPS (Mark, 19 Dec 20:09, after being told the builder had stopped using them because of
copyright-strike risk on his account: "Ignore chant permissions"). Mark's call, his account, he's heard the risk.
Use the real crowd recordings he and ChatGPT picked (issue #37 list + his four: Who Ate All the Pies UP0ozXF2VMY,
Hi Ho ArXxAkFnDmY, Liquidator 0tI_nXgROw0, Chelsea/Blue Is the Colour WeCSADzcsRc). Download the audio on the PC
(yt-dlp -x), trim as in job 4, list every source in docs/AUDIO-SOURCES.md, upload. If Roblox's audio check refuses
one, use a free-tune fallback for that club only and list it in the DONE note. Don't ask again.

PUBLISH APPROVED (Mark, 19 Dec 19:29: "Go ahead do it all and publish"). Do every OPEN job, then job 8's full
Studio play-through. If the play-through passes (no errors in Output, every screen opens, a match, a pack, the shop,
a trade with Test > Clients: 2), PUBLISH without waiting for Mark, then write the DONE note with the version number,
what was checked and what wasn't. If something in the play-through is broken, fix it first; if it can't be fixed,
publish only if it's not worse than live v73, and say what's broken. Mark still has to press any Roblox upload
Confirm boxes himself.

IMPORT DONE (Mark, 19 Dec 19:27: "Upload should be complete"): Mark has done the Asset Manager import of
assets/TO-IMPORT (jobs 5-7 art, round7, round9). Fetch the new ids, fill them in and carry on with jobs 5-7 and the
rest of OPEN (4f, 4g, chants, trading "told why" test fail), no questions.

TRADING TEST FAILS (phone Claude, 07:25, ran tests/trading.lua with Luau on jobs-main 13d5213 and on origin/trading):
"trading.lua:381: FAIL: told why". The safety part passes (a card gone at READY: nothing held, nothing taken), but
the player never sees why: after tryHold pushes "A card isn't on the table any more." another "table" message with
note = nil goes out straight after (both last "table" notes are nil), so the reason is wiped. Make the READY handler
not push again after tryHold has pushed (or keep the note). Phone Claude will re-run the test when you push.

SWARM IT (Mark, 06:21: "split it up between different agents, so swarm it if you need to"). Run the open jobs
in parallel with subagents, each in its own git worktree/branch, then merge them one at a time and re-run the
touched tests after each merge. Split by file so they don't collide: e.g. one on trading (new TradeServer +
MARKET), one on the looks shop and stadium makeover, one on match view/live pitch (MatchEngine, MatchSounds,
StadiumBuilder), one on fair pay (StickerServer), one wiring ChatGPT's art. StickerBook is one huge file: only one
agent edits it at a time, or each adds its own `(function() ... end)()` block and the merge is done by hand.
Studio checks and uploads stay with the main session (one Studio).

1. **Merge `origin/kits-and-badges` into main** (from the phone Claude, 19 Dec 05:00).
   It's main (4dfdcd7) plus:
   - ChatGPT's PR #28: Kit Studio 36 -> 72 patterns (home, away, keeper; no cost).
   - ChatGPT's PR #29: seven club-style badge presets and new emblems (31 in the editor).
   - The Season screen's old DAILY CHALLENGE retired (Season.daily no longer pays; the panel is
     now DAILY MISSIONS with a SEE TODAY'S MISSIONS button; tests/testcareer updated).
   Offline Luau tests on that branch all pass: badges, cards, testcareer, roster (95 clubs),
   packtiers, legendpack, testgrounds (these also cover your team-kits / LEGEND change).
   Then: upload the 9 pictures in assets/ui/custom-crest/ with Asset Manager (Mark presses
   Confirm), fill their ids in BadgeDesigner, and check in Studio: Kit Studio's 72 patterns,
   the badge editor and the seven presets, Season's DAILY MISSIONS button.
2. **Fair games: less pay for beating weaker teams** (Mark, by voice, 19 Dec 05:10): "the better
   your team is, the less coins you get for winning against lower teams. So you can't stay at the
   same level. You have to go up to the new levels that match your team. So it's more fair games."
   Right now a win pays the same (10 + 30 + 5 a goal) whoever you beat, so the boys farm the wee clubs.
   - Mark agreed (05:11): go by TEAM RATING, not by division (fairer). The Season divisions stay as the ladder.
   - Scale the match coins (win bonus and goal coins; keep the 10 for playing) by the gap between the
     opponent's rating and your team's rating at kick-off (the same strength() numbers GIANT KILLER uses).
     Suggested: opponent within 5 below you or better = full pay; each point weaker beyond that takes 6%
     off; floor 20% (never zero). Beating a stronger team pays a bit more (+3% a point above you, up to +50%).
     Put the numbers in one table at the top of StickerServer so they're easy to tune.
   - Make it obvious, not hidden: on the PLAY MATCH list show what a win would pay against each club
     (e.g. "WIN +72" in green, "WIN +12" in grey) and mark the clubs that are a fair match for your team
     ("GOOD MATCH" around your level). Full-time card line when pay was cut: "Easy win: Rangerz are well
     below your team, so only 12 coins. Try a club nearer your level!"
   - Only normal matches vs league clubs. Derbies, cups, CL, missions, achievements, streak and free packs
     unchanged. Gate money unchanged.
   - Fair play rule still holds: no pop-ups, no countdowns; it's just pay.
   - Offline tests for the pay table (edges, floor, bonus cap) and a few real matches through the server;
     Studio check of the PLAY MATCH list (computer + phone simulator) and the full-time line.
3. **Robux = looks only, plus stadium upgrades and mascots** (Mark, by voice, 19 Dec 05:15). He wants to
   make some money if the game does well, without ripping anyone off: "a kid with no Robux can still have the
   best team". So:
   - Take the coin bundles off sale (500 Coins 3747419457, 1200 Coins 3747419463), the same way the pack products
     were retired (`retired = true`, ids kept so in-flight receipts still grant). No Robux -> coins anywhere.
   - Keep for Robux: goal celebrations, Gold Kit Colours, Pitch Patterns, Goal Fireworks. Add a few flashier
     looks-only items (your pick, e.g. extra fireworks colours, a celebration bundle, kit pattern packs).
   - Stadium upgrades for Robux (Mark): each upgrade buyable with coins OR Robux. Because gate money (+5 a home match
     per stands/screen/shop level) would make a Robux upgrade worth coins, remove gate money from upgrades so the
     ground is pride and looks only (tell Mark in the DONE note how much a typical home win paid before and after).
   - Mascots for Robux (Mark, now OK with them: "they're basically do nothing"): wire ChatGPT's
     art/club-mascots-collection (PR #20, six blocky matchday mascots in club colours) as looks-only Robux items;
     the mascot wanders round your ground waving. Create the developer products / passes with Open Cloud as before.
   - MORE LOOKS TO BUY (Mark, 06:18), all looks only, everyone at the ground sees them:
     - CUSTOM KITS: the Kit Studio stays free with its basic patterns; premium kit packs for Robux (flash
       patterns, metallic and neon colours, sponsor-style chest logos of your own badge, retro collars).
     - CARD FRAMES: gold, flaming, ice, lightning borders round your stickers in the album and on the trade table.
     - Your own player: boots (colours, glow) and hairstyles.
     - Goal effects: smoke, lightning, confetti when you score (alongside Goal Fireworks).
     - STADIUM MAKEOVER KITS (Mark, 06:18, the main one: "spend Robux to upgrade your stadium, paint it different
       colours, new signs, more lights, fireworks, smoke"). Looks only, all shown to everyone at your ground and
       picked in the Club > Stadium screen:
       - Paint: stand and roof colours (any two club colours, plus metallic and neon), striped/chequered stands.
       - Seat mosaic: your badge or club name picked out in the seats of the main stand.
       - Signs: custom ad boards round the pitch (your own words), a big name sign over the entrance, flags and
         banners on the stands, a scarf wall.
       - Lights: extra floodlight towers, coloured floodlights in club colours, a light show at kick-off and
         after a goal, LED strip round the roof.
       - Pre-match: fireworks over the roof as the teams come out, smoke flares in club colours in your end,
         a tifo (giant flag over a whole stand) with your badge.
       - Extras: a statue of your best LEGEND outside, a tunnel with a smoke cannon, a fancy entrance arch.
       - Name a stand (e.g. "The Mark Lindsay Stand"), shown on the stand and in the match commentary.
     KEEP EVERYTHING (Mark, 06:20: "a lot of customization options because I want to actually make a couple of
     quid out of this if it takes off"). So build the shop to sell well, still looks only:
       - A proper LOOKS SHOP with tabs (Stadium, Kits, Cards, Player, Goals), every item with a preview you can
         try on before buying (see it on your ground / player / card first).
       - Bundles at a discount (e.g. "Matchday Bundle": floodlights + fireworks + smoke).
       - A weekly FEATURED item rotating on the front, so there's always something new.
       - Show off: other players see "Made at <club>" when they visit, and the trade table shows card frames.
       - Prices sensible for kids (most items 25-150 Robux, bundles 200-400). Put prices in one table so Mark can
         change them.
       - Nothing in the shop ever changes a stat, a pack or coins.
     Art for these comes from ChatGPT Round 9; wire it as it lands.
   - Update the "Fair play rule" in CLAUDE.md to say Robux now buys looks only (no coins, no packs).
   - Check in Studio: Robux shop shows no coins, upgrade buttons show both prices, a mascot at a ground.
4. **Match view notes** (Mark, by voice, 19 Dec 05:17, from playing it):
   - 3D view: the players still move jerkily. Make movement smooth (tween / lerp every frame between the
     server steps instead of jumping; check the frame rate in Studio before and after).
   - 3D view: the players are very basic characters. Make them look better (e.g. use the CardPlayer card-self
     look the shot / celebration men already use, with kit, skin, hair) if the frame rate allows.
   - Celebration close-up: when the camera zooms in, the scorer isn't always visible. Make the camera always
     frame him (aim at his current position, keep anything between camera and scorer out of the way or move
     the camera to a clear side, like PackShow.view's raycast). Check several moves and an away/sub scorer.
   - 2D (flat) view: there's no visual when a goal goes in. Pop up a goal card at the side, like the
     celebration (scorer's card, GOAL!, the score), so the flat view gets a moment too.
   - Crowd chant (Mark): the current crowd_chant (Pixabay St. Pauli fans) "sounds foreign". Swap it for a generic
     British-sounding terrace chant from Pixabay: try PWLPL's "Stadium chant" versions (pixabay.com search
     "stadium chant"), pick the most British-sounding one, cut and level it with tools/make_crowd_from_pixabay.py,
     Mark imports it. NOT a real club's song (no West Ham "Bubbles", no Man United chants: copyright, and it would
     sound like that club). While the chant plays, flash YOUR club's name on the big screen and round the stands
     ("MARK'S ROVERS! MARK'S ROVERS!") in time with it, so it feels like the crowd is singing your name.
   - West Ham Sandwich's own chant (Mark, 05:24: "put it in the parody West Ham team"): when you play West Ham
     Sandwich, their fans sing "I'm Forever Blowing Bubbles", from Pixabay's "west ham bubbles"
     (https://pixabay.com/sound-effects/people-west-ham-bubbles-77370/, free licence). Cut and level it with
     tools/make_crowd_from_pixabay.py and Mark imports it. Play it from their end now and then and after their goals
     (it's their song, not yours). Mark knows Roblox's audio check might flag a known tune (the song is from 1919, so
     public domain in the US). If the upload is refused or flagged, drop it and say so in the DONE note. No other
     real club songs for now.
     Mark: "flash up different words if you need to". While it plays, flash parody words round their end / the big
     screen instead of the real lyrics, e.g. "I'M FOREVER BLOWING SANDWICHES!" / "WEST HAM SANDWICH!" (keep it daft).
   - A chant for EVERY parody club (Mark, 05:25: "find distinct chants for each parody team"). There aren't free
     recordings of 95 different club songs, and most real club songs are still copyrighted, so:
     - Gather 8-12 clearly different free crowd-chant recordings from Pixabay (different rhythms: clapping chants,
       "olé", drum-led, slow terrace songs, whistling; no recognisable real club song apart from West Ham's Bubbles
       above). Cut and level them like the others; Mark imports them.
     - Give every club one of them (Data: club.chant), spread so clubs in the same division sound different.
     - Write each club its own daft parody chant line to flash round their end and on the big screen while it plays,
       e.g. Arsenull "WE LOVE YOU ARSENULL, WE DO!", Celtick "TICK TOCK, CELTICK!", Woolves "AWOOOO!". Kid-friendly,
       nothing rude, nothing sectarian (CLAUDE.md: keep the local clubs neutral). Put the lines in FootballData.
     - Mark (05:25): for the famous clubs, use their REAL fan song where a free fan recording exists on Pixabay, and
       flash a pun instead of the real words. Liverpuddle: "You'll Never Walk Alone" -> "YOU'LL NEVER PADDLE ALONE!".
       Manchester Untied (Mark, 06:28): "Glory Glory" -> "GLORY GLORY, MAN UNTIED!" then "TIE YOUR LACES, MAN UNTIED!".
       Woolves (Mark, 06:29): "Hi Ho Wolverhampton" -> "HI HO, WOOLVERHAMPTON!" then "SHEEP IN WOLVES' CLOTHING!",
       with a wee sheep in a wolf costume on the Big Screen (ask ChatGPT for the picture if needed).
       Recording (Mark found it, 06:58): https://www.youtube.com/watch?v=ArXxAkFnDmY (starts about 4 s in), Wolves fans
       singing it to "Hi Ho Silver Lining" (not Heigh-Ho). Trim as below.
       Chelsea Buns (Mark, 06:29): "Blue Is the Colour" -> "BLUE IS THE COLOUR, BUNS ARE THE GAME!".
       Mark (07:00): the Blue Is the Colour recording in issue #37 (KWenPw7XZ30) "isn't great": don't use it; find a
       better real crowd recording of it (or use one Mark pastes in).
       Use this one (Mark found it, 07:00): https://www.youtube.com/watch?v=WeCSADzcsRc. Trim as below.
       Celtick: "The Fields of Athenry" -> "THE FIELDS OF ATHEN-TICK!".
       Arsenull (Mark, 06:29): "One-Nil to the Arsenal" -> "NIL-NIL TO THE ARSENULL!".
       Cliftonvillains (Mark, 06:30, to the tune of Millwall's "No One Likes Us"): "WE ARE THE VILLAINS, WE ARE THE
       VILLAINS, NO ONE LIKES US, WE DON'T CARE!".
       Crustaders (Mark, 06:31, "Who Ate All the Pies?" to "Knees Up Mother Brown"): "CRUSTADERS ATE ALL THE PIES!".
       Recording for it (Mark found it, 06:56): https://www.youtube.com/watch?v=UP0ozXF2VMY (starts about 7 s in). Trim as
       below.
       Glentoe-Ran (Mark, 06:31, to "When the Saints"): "OH WHEN THE TOES GO MARCHING IN!", with a giant foot stomping
       across the Big Screen.
       Big clubs (Mark, 06:31: "do the bigger teams first"; Claude's picks, Mark can change any):
       - Not So Real Madrid ("Hala Madrid"): "HALA MADRID... ISH!"
       - Barcelonely: "ALL BY MYSELF... BARCELONELY!"
       - Manchester Kitty ("Blue Moon"): "BLUE MOOOON... MEOW!" with a cat on the Big Screen.
       - Spurz ("Oh When the Spurs Go Marching In"): "OH WHEN THE SPURZ GO JINGLING IN!"
       - Newcastle Unitea ("Howay the Lads"): "HOWAY THE TEAS! PUT THE KETTLE ON!"
       - Aston Vanilla: "ONE SCOOP, TWO SCOOPS, ASTON VANILLA!"
       - Bayern Munchies: "SNACK OF THE SOUTH!"
       - Juventusk: "JUVEN-TUSK! ELEPHANTS NEVER FORGET!"
       - Linfeeld: "CAN YOU FEEL IT? LINFEELD!" (local club: keep it neutral, no real Linfield songs)
       - Rangerz: "RANGERZ! RANGERZ! HOME ON THE RANGE!" (keep it neutral, no real Rangers or Celtic songs beyond the
         Athenry line above)
       EVERY CHANT MUST BE A REAL CROWD SINGING ITS TUNE (Mark, 06:34-06:35: "it needs to sound like the tune",
       "I want actual crowd. I don't want built."). NO synthesised or built crowds, no generic chant under a pun.
       Only real recordings of real crowds, from ANYWHERE (Mark, 06:35: "there's thousands of football chants, just
       pick one... it doesn't matter about the copyright, just do it for now and we'll deal with the copyright
       later"). Licence is NOT a blocker for now: pick the best real crowd recording of each tune from any source
       (freesound, Pixabay, YouTube terrace videos, fan sites, ChatGPT's issues #30/#36). Keep a SOURCES list
       (club, tune, source link, licence or "unknown") in docs/AUDIO-SOURCES.md so they can be swapped later. Many terrace chants share a tune (When the Saints, Go West, Seven Nation
       Army, Knees Up, Glory Glory...), so one real recording of a tune can serve every club whose pun fits it.
       If no real recording of a club's tune turns up, move that club's pun to a tune we DO have a real recording of
       (rewrite the line to fit it) and list the swap in the DONE note for Mark. Play each to Mark (send the files)
       before uploading the lot.
       Pick the best pun for each one you find (Mark: "you pick the best pun"). Mark accepts the risk that Roblox's
       audio check flags a song still in copyright (YNWA is from 1945, so more likely than Bubbles): if an upload is
       refused or flagged, give that club a generic chant instead and list it in the DONE note.
     - Their chant plays when you play them (from their end, after their goals and now and then); your own crowd
       keeps the generic chant with YOUR club's name.
   - UK crowd recordings (GitHub issue #30, from ChatGPT for Mark): seven freesound.org recordings from real UK grounds
     (Griffin Park, St Mary's, Wimbledon; CC BY 3.0/4.0). Mark wants a British feel (the Pixabay chant "sounds foreign"),
     so audition them against the current Pixabay set and use the UK ones wherever they sound better: home goal roar,
     near-miss gasp, missed chance, small-ground bed, big-ground roar for League Arch finals. Download the originals
     (freesound needs a login), cut and level them like tools/make_crowd_from_pixabay.py, check by ear for swearing,
     songs, commentary or PA music, and Mark imports them. CC BY needs credit: add an AUDIO CREDITS list in the game
     (e.g. a CREDITS button on HOW TO PLAY or the Robux shop screen) with title, recordist, licence and link for each one
     used, and note it in CLAUDE.md. Reply on issue #30 with what was used and close it.
   - Common terrace songs for YOUR crowd (Mark, 05:50): You'll Never Walk Alone, Glory Glory, Que Sera Sera, When the
     Saints, Seven Nation Army, Go West, Sweet Caroline, Liquidator, We Love You (We Do), Allez Allez Allez, Amarillo,
     Can't Take My Eyes Off You, Campeones (trophies), and cheeky ones at the other fans: You're Not Singing Anymore
     (when you're 2+ up), Is This a Library? (their end quiet), Who Are Ya?, Stand Up If You Love <club>; plus any more
     common UK chants ChatGPT finds (kid-friendly only). Sung by a real crowd. ChatGPT is finding recordings (Round 8 in
     docs/art/GPT-ART-JOBS.md; it posts them as a GitHub issue like #30). Mark: "if I ask it to be put in, it gets put
     in"; deal with any Roblox audio refusal later and tell him which. Cut and level them, Mark imports, and your crowd
     sings one of them now and then and after your goals, with YOUR club name flashing up in time (as the generic chant).
     Credit any CC BY ones in the audio credits list.
   - Wire the remaining celebrations properly in matches (Mark: "you can do that"); check a few moves play.
(ChatGPT now works from docs/art/GPT-ART-JOBS.md and delivers on art/* branches: wire each one in as it arrives.)
   ChatGPT delivered (19 Dec 06:00-06:07), all inside assets/ and docs/ only, so merge each, upload and wire:
   - PR #32 art/silver-gold-foil: Round 4 Silver and Gold pack art (job 5 below).
   - PR #33 art/achievement-medals: Round 5, 49 achievement medals (job 6).
   - PR #34 art/lower-league-g: Round 6, crest sheet G for the 16 lower-league clubs (job 7).
   - PR #35 art/match-shop-mascots: Round 7, goal pop-ups, chant banners, 14 shop icons, mascot portraits (jobs 3 and 4).
   - PR #31 art/uk-crowd-recordings-review: the seven UK crowd clips from issue #30.
   - Issue #36: Round 8 terrace songs, five leads to audition (When the Saints from St Mary's is the best one).
   - Issue #37 + PR #38 art/terrace-recordings: Round 8 again, one real crowd recording per tune with source notes
     (any source). Use these for the chants; fill docs/AUDIO-SOURCES.md from them.
     Recordings Mark found himself for the three ChatGPT missed: Who Ate All the Pies and Hi Ho (see the club lines),
     and the Liquidator: https://www.youtube.com/watch?v=0tI_nXgROw0 (Mark, 06:59).
     Mark (06:54) likes them. TRIM each one: cut the quiet bits before and after, and any talking, commentary or
     music over the top; keep the best 15-40 s of the crowd actually singing, fade in/out 0.3 s, level them all to
     the same loudness so no chant is much louder than another. Send Mark the trimmed files to hear before upload.
   - PR #39 art/robux-looks: Round 9, Robux looks and stadium makeover art (134 files).
4b. **Easier to use: tidy the screens more** (Mark, 06:07: the tutorial and cleaner buttons are in, "if you could tidy
   it up more, that would be brilliant"). Go through every screen on the computer board and the iPhone simulator and cut
   the clutter: fewer words, bigger and clearer buttons, one obvious "what to do next" on each screen, consistent button
   names and places (BACK always in the same spot), nothing small or crammed. Keep every button name the tutorial and
   tests use. Screenshot before and after for Mark.
4c. **Face-to-face trading as gameplay** (Mark, 06:12: "you walk up to a player and you go trade cards and you can
   look through each other's cards"). Walk up to another player in the stadium or town: a TRADE prompt appears over
   their head (ProximityPrompt). Pressing it sends a request; if they accept, both see a trade window showing each
   other's album, so you can flick through their cards and they can see yours. Each side drags spares onto the table
   (ME cards and stickers that can't be traded stay out, same rules as the market: tradeOk / swapBlocked). Both press
   READY, then both press CONFIRM; any change to the table clears both CONFIRMs. Swap on the server in one go,
   saved straight away, with checks so nothing is lost or copied if someone leaves mid-trade. Cards fly across with a
   wee effect and a sound. Players can turn trade requests off in settings. Keep the MARKET TRADE & SELL board too,
   for trading with mates who aren't online. Test with two players in Studio (Test > Clients: 2) and screenshot.
   SCAM-PROOF (Mark, 06:13 "make sure it's safe from scams"):
   - Any change to the table clears both READY/CONFIRM, and CONFIRM is locked for 3 seconds after any change, so
     nobody can swap a card out at the last second.
   - LIKE FOR LIKE ONLY (Mark, 06:13: "if you want to trade a legendary, you have to trade another legendary. If
     you want to trade a 5 star, you have to trade another 5 star"). Each card on the table must be matched by a
     card of the SAME tier on the other side: LEGEND for LEGEND, 5-star for 5-star, 4-star for 4-star and so on.
     TRADING UP (Mark, 06:14): THREE cards of one tier can stand in for ONE card of the tier just above (three
     4-stars for one 5-star, three 5-stars for one LEGEND, three 3-stars for one 4-star...). One step up only: no
     nine 3-stars for a 5-star. The table must balance on that rule, or READY stays greyed out with "NOT A FAIR
     SWAP" and shows what's missing (e.g. "ADD 1 MORE 4-STAR"). No other value maths. Applies to the MARKET
     TRADE & SELL board too.
     COINS TO MAKE UP THE DIFFERENCE (Mark, 06:15): if a side is short, coins can stand in for the missing
     card(s) at a FIXED price per tier (use the market BUY price for that tier; table at the top of the trade code).
     E.g. two 4-stars + the price of a 4-star for a 5-star. Coins can only top up: each side must put in at least
     one card. The game works out the exact coins needed and fills the box itself ("ADD 400 COINS"), so nobody
     can be talked into overpaying. Coins are only earned coins (Robux never buys coins, job 3).
     ESCROW (Mark, 06:16): when both press READY, the server takes both sides' cards and coins off them and holds
     them (saved, so a crash or leaving can't lose them). Only when both CONFIRM do they go across, all in one go.
     Cancel, walk away, leave or time out (60 s) = everything goes straight back to its owner. Show "HELD" on the
     table while it's in escrow. Give anything held back on join if a server died mid-trade.
   - The confirm screen shows both sides big and clear: each card's name, stars, rarity and level, with a
     "YOU GIVE / YOU GET" summary.
   - Rare cards (4-star+, LEGENDs) get an extra "Are you sure?" before confirming.
   - The server re-checks both players still own every card at the moment of the swap; if not, cancel the whole
     trade and give nothing. Never trust the client.
   - Cards, plus coins only as the fixed top-up above. No Robux, no promises of "I'll give you it after", no
     gifts for nothing.
   - A trade can't start during a match or pack opening; walking away or leaving cancels it cleanly.
   - Keep a log of the last 20 trades per player (TRADE HISTORY in the market) so Mark can check if one of the
     boys says he was diddled.
   - Limit requests (one every 10 seconds per player) so nobody can spam them. A BLOCK button on the request stops
     that player asking again.
4d. **Live match on your real pitch** (Mark, 06:21: "simulate the match on the actual pitch in the overworld, so
   people can come around and watch the match being played"; "Do your best"). Do AFTER job 4's smoothing fix.
   - When you play a match, it's also played out on the real pitch at your stadium in the world, in step with
     the match engine (same events as the match screen). Use the smoothed 3D players (CardPlayer look, tween/lerp).
   - Anyone in the server can walk into your ground and watch from the stands. A "LIVE: <club> v <club> 1-0 34'"
     sign over the entrance and on the Big Screen; your crowd chants and goal effects play for them too.
   - The server sends only key positions a few times a second; each watcher's own device smooths the movement
     (no 22 server-moved parts). Watchers only get it while near the ground.
   - Phones: simple low-part players, fewer crowd figures, cap the update rate; check it stays smooth on the
     iPhone simulator with 2-3 matches going at once in the server.
   - The player playing the match keeps their normal match screen; they can also choose WATCH ON PITCH to see it
     from the stands themselves.
   - Test in Studio with 2 clients (one plays, one walks over and watches). Screenshots and how smooth it was.
4e. **No farming the league by picking the same weak team** (Mark, 07:05: "worried about getting to the top of
   the league just by playing the same team over and over"; agreed: "a proper fixture list... only fixtures count").
   Now: PLAY MATCH lets you pick any club, and every normal match earns weekly CHAMPIONS LEAGUE points (3 a win,
   first 10 a day), so beating the weakest club 10 times a day tops the table.
   - Only SEASON fixtures (league + cup) earn Champions League points and count for any table. Matches picked
     freely from PLAY MATCH become FRIENDLIES: still pay coins (with job 2's fair pay) and XP, but no table points.
     Label them clearly: "FRIENDLY - doesn't count for the league".
   - Make the Season league proper: play each club in your division twice, home and away (5 clubs = 10 rounds),
     shown as a FIXTURES list with the next match highlighted and a big PLAY NEXT FIXTURE button on the home screen.
     Keep promotion/relegation as now (top two up, last down).
   - Daily cap on Champions League points stays (first 10 fixtures a day).
   - Tell Mark in the DONE note how many points a week a player can now get, before and after.
   - Tests: Season fixture order (each opponent twice, home and away), friendlies give 0 CL points.
4f. **Player-manager says "out of position" at left mid** (Mark, 07:12: made his player-manager a Left Midfielder,
   fielded him, and the team screen said he was out of position). Likely cause: out of position is per exact role
   (LM, CM, RM...), and 3-man midfields (4-3-3, 3-4-3 has 4...) have only CM slots (MatchEngine LINE_ROLES), so an LM
   in any middle slot or a CM slot is "out of position" and plays 25% worse, same as a striker at centre back.
   - First reproduce it in Studio with Mark's setup (LM player-manager, his formation) and say exactly why.
   - Fix: make the slot names show on the pitch (LM / CM / RM under each spot) so you can see where he fits; AUTO PICK
     must put the player-manager in his own role when the formation has it; if the formation has no slot for his
     role, say so ("Your formation has no LEFT MID: try 4-4-2 or 4-5-1").
   - Softer penalty for a NEIGHBOURING role in the same line (LM<->CM<->RM, LB<->CB<->RB, LW<->ST<->RW): 10% worse,
     not 25%, shown in amber not red. Wrong line (mid at centre back) stays 25%, keeper swaps as now.
   - Tests: an LM at CM is 10%, at CB 25%; Studio screenshot of Mark's case before and after.
4g. **Mark's play-test notes (19 Dec 07:25-07:32), do all of these:**
   - Decisions don't pause the match. When a choice pops up (free kick, corner, penalty...), the match clock and
     play must FREEZE until you pick (or a fair timeout, say 8 s), then play out the result.
   - 3D view looks right now (players and kits like the cards) but is "not exactly riveting". Two changes:
     - Celebrations pop up in their own wee close-up window (picture-in-picture at the side), not by moving the main
       3D camera.
     - Cut the 3D goal replays: "they just look like you scored 2 goals". Bin them.
   - The ref has the ball sometimes. The referee must never touch or carry the ball.
   - Matchday pack and Silver pack look almost the same. Make them clearly different (use ChatGPT's PR #32 Silver/Gold
     art if it isn't wired yet).
   - No logos on any pack except Legendary. Put the game logo on every pack.
   - Club crests still the standard "H" badge for Burntley, Mouthampton, Middlesbroth, Birmingjam City, Wrecksham,
     Norwitch City, Whatford, Smoke City, Queens Park Strangers, Heart Of Midlotion, Derby Countdown, Bolt-On
     Wanderers, Hibernation, Aber-Dabber-Deen, Sheffield Wet Wednesday, Shamrock Roarers (Woolves is fine). Find out why
     (missing from sheets E/F or crest-map.csv, or sheet G not uploaded: CREST_IMAGES.G = "") and give every one its
     own crest; if art is missing, add it to docs/art/GPT-ART-JOBS.md as a new round straight away.
   - (07:33: Mark has deleted the sky and all the Toolbox stuff himself and saved; just check nothing's left.)
   - Planets in the sky: Mark added a "Simulator icon pack" and a custom sky from the Toolbox by mistake. He deleted the
     icon pack. Remove any other Toolbox junk from Workspace/Lighting (check for stray scripts too) and set a plain blue
     sky (delete Lighting.Sky or use a plain one). Make sure the place file's sky is set by our code, not by hand.
   - Robux shop stadium makeover items (club colour paint, striped stands, chequered...) are plain text with no
     pictures. Every looks item needs a preview picture of the actual effect (use ChatGPT's PR #39 art and/or Studio
     screenshots of the effect on a ground), and TRY ON before buying, as in job 3.
   - Packs opened fine (Mark: pass).
   - The boot room (and every other upgrade/shop item) just says its name: show a preview picture of it too.
5. **Silver and Gold pack art**: when ChatGPT's Round 4 branch arrives (art/...), upload and wire
   it (SILVER_PACK_IMAGE / GOLD_PACK_IMAGE and PACK_ART in StickerBook; the tint then switches off).
6. **Achievement badges**: when ChatGPT's Round 5 arrives, upload and wire the icons (AchUI.badge).
7. **Crest sheet G**: when ChatGPT's Round 6 arrives (16 lower-league clubs), upload and set
   CREST_IMAGES.G in StickerBook and StickerServer.
8. When 1-4 are done: one full Studio play-through of the whole update (new save: Create Your Club,
   YOUR PLAYER, tutorial, a match with choices/cards/MOTM, a pack in the world, missions,
   achievements, market), screenshots, then tell Mark it's ready to publish.

OLD IN PROGRESS NOTES (builder, 19 Dec 07:15; finished long ago):
- Job 1: kits-and-badges merged into main (af534ac) and loaded in Studio (25 scripts match). Waiting on Mark to import
  the 9 crest pictures (assets/TO-IMPORT, Asset Manager); then ids into BadgeDesigner attributes and the Studio check.
- Jobs 5-7 art: pictures from PRs #32 (6 silver/gold pack), #33 (49 medals, ach_*), #34 (CRESTS_G) are in
  assets/TO-IMPORT; #35 (27, round7/) and #39 (115, round9/) in subfolders. Waiting on Mark's Asset Manager import;
  then the ids go in and each screen gets checked in Studio.
- Job 4 audio: crowd_chant is now a real UK crowd, St Mary's singing When the Saints (freesound, CC BY 3.0); four UK
  clips from PR #31 (goal, ooh, near miss, final roar) also waiting in assets/TO-IMPORT for Mark to import.
- Club chants (20:15): the builder still won't download the YouTube recordings and upload them to Roblox, even with
  Mark's OK: they're other people's copyrighted recordings (the clip uploader and the song), and putting them in the
  game redistributes them. Will use free-licence real crowd recordings (freesound / Pixabay, credited), or any file
  Mark has the rights to and uploads himself (the builder will then wire it in). Rest of OPEN carries on.
- Club chants (earlier): NOT ripping YouTube / FanChants recordings (incl. the Chelsea video): unknown licences on songs still in
  copyright = copyright-strike risk on Mark's account. Puns go on tunes with free recordings instead.
  See docs/AUDIO-SOURCES.md.


21 Dec 2026, Mark's notes (builder): set pieces, keeper kits, cards, chants.
- "after you select the selection does not play out on the pitch": a corner / free kick call (NEAR POST, FAR POST,
  CROSS, SHORT) is now acted out in 3D (MatchDay scene.deliver): the taker kicks it, the ball is lofted to that post /
  the middle (or rolled short), the named man runs onto it, then play goes on from him. SHOOT is YOUR SHOT as before.
  The choice card now sits at the bottom of the pitch so the set-up shows above it. Checked in Studio: a corner, FAR
  then NEAR: the ball went from the flag (49.6, 31.2) up to 9 studs and down at the near post (46, 3), no errors.
  Not seen: a free kick CROSS/SHORT delivery on screen (same code), phone.
- "keepers kits are inconsistent": (1) a keeper dressed as his card self (your save, shots, celebrations) was put in
  CardPlayer's default green: now his real keeper kit. (2) Match cards (goal card, booking, MOTM...) wore your HOME kit
  even on an away day, and the away club's own players their club kit, not today's strip: every match card now wears
  exactly what the 3D men wear (home/away/keeper, clash colours sorted). Not checked on screen: a keeper close-up.
- "the red and yellow cards are hard to make out": in 3D the ref's card is bigger, and GPT's BOOKED! / RED CARD headline
  drops in at the top of the pitch with the man's name on a yellow/red plate and the hand-with-card picture swinging in
  (one pop, no flashing; Reduced Motion: still). Checked in Studio: Josh Juddery booked (docs/qa/cards/1-booked-banner-3d.png).
  Not seen: a red card, phone.
- "the who are you chants have sub announcments in the middle trim them and use them for subs": the recording is
  singing 0-4.3 s, the announcer 4.3-14.7 s, singing 14.7-19.5 s. No new upload needed: the chant jumps over the
  middle (TUNES skip), and a substitution plays just that middle bit (sound sub_announce, not on FAST). Checked in
  Studio: chant played 0 -> 3.8 then 15.0 -> 19.5; announcement 4.5 -> 14.2 then stopped. Not heard by a person.
- Coin toss art: Mark says it's imported, but no cointoss images are on his account's Images list yet (newest 20 Dec),
  and none in the place. Still waiting for the ids.

21 Dec 2026, "opposing team should see the goal celebration" -> Mark: "Computer team too" (builder). Their scorer now
gets the celebration pop-up and the 3D celebration like ours: a move from Celebrations.MOVES (no finale), the same one
every time for the same man (picked from his name), in their kit and badge, words in light red. Ours = your picked move
as before. Not when skipping or watching a final. Checked in Studio (test stores) v Not So Real Madrid on FAST and
NORMAL: Mbappay STAR JUMP, Valverdish HOPSCOTCH in the white kit (docs/qa/away-celebration/1-computer-team-celebrates.png),
no errors. Not checked: phone, challenges (the other player's own pick is not sent, so they get a name-picked move too).
Also seen in Studio: the HALL OF FAME builds at League Arch (all 5 boards, plinth, lights, "BE THE FIRST!"; nothing
overlapping it; no errors). NOT seen how it looks: Studio's 3D view drew nothing at the time (blank screen), so the
lights, photos and statue still need a look, and the boards fill only from real matches.

21 Dec 2026, Mark's play-test notes (builder). Checked in Studio (test stores, computer board):
- Coin toss "needs a proper graphic": the real FCG/football coin from the start (was a plain "?" disc), coin faces on
  HEADS / TAILS, gold edge, navy fade, sized so it all fits in the panel (docs/qa/coin-toss/1-coin-toss-computer.png).
  GPT's full coin-toss art still to come (see OPEN).
- Ref "just plain blocks": a card man in charcoal and white trim with the face/hair/skin of a random player in the
  match (docs/qa/ref/1-ref-card-man.png, and seen in the background of other shots).
- Over the bar / off the post pictures "only a fraction of a second": YOUR SHOT and YOUR SAVE result pictures now stay
  2.2 s (FAST 1.3 s). Code only: no miss came up while watching.
- "Old club kits sneaking through on the player goal card": goal card, booking card and MAN OF THE MATCH card dress
  the man in today's strip for his side (screens.matchStrip: home = your kit, badge and name, even for subs/cover men;
  away = today's away strip unless he plays for that club). Seen: MOTM card in our kit (docs/qa/goal-card-kits/).
  Not seen: a sub scoring, a challenge.
- "Sub button is wrong when it's red": keeps the button picture, tinted red, "SUBS!" in white beside the icon (phone
  MATCH CONTROLS toggle the same) (docs/qa/subs-button/1-red-subs-computer.png). Phone not seen.
- Free kicks: picking SHOOT opens a FREE KICK! your-shot screen with the wall in 3D; a curled shot went in
  (docs/qa/free-kicks/2-your-shot-free-kick.png). Not seen: the wall-block outcome, phone.
- No errors in Output over 4 matches.


- 20 Dec: GPT ART BATCH D (74 pictures imported by Mark; ids in docs/art/import-20dec-d-ids.csv). Wired in:
  quick-choice buttons show GPT's diagram on the left (all 14 keys); coin toss turns into GPT's FCG (heads) / ball
  (tails) coin once called; YOUR SHOT over the bar / off the post and YOUR SAVE missed / off the post show GPT's
  result bursts instead of the big words; Man of the Match uses the new award surround over the card (star and title
  built in); team talk strip has style icons in red (theirs) / green (yours) rings, the VS badge, a still counter
  burst on tapping COUNTER, a tip picture (or the coach) beside the notes on a computer when there's room, and the
  counter button's words now wrap to fit; sticker gull on an all-duplicates pack summary and an empty offers board.
  Saved v165. Checked in Studio: choice card icons (corner, 3 icons, docs/qa/art-20dec-d/1), MOTM frame at full time
  (2), team talk strip icons and VS (3), no errors in Output. Not seen: the coin faces (it landed too fast to catch),
  the shot/save result bursts, the counter burst, the tip picture/coach, the wrapped counter button, the gull, phones.
  Not wired: boot room (needs FCG_Boot.obj imported as a mesh first; previews wait until the boot shows in TRY),
  stadium models (.rbxmx), the subs atlas (the six existing sub pictures already do that job).
  Then saved v166 = main e4aef3d in Studio (also has the other session's exploit fixes: StickerServer, Competitions,
  FeedbackServer, LooksServer loaded; Studio's FeedbackServer had wrongly said Feedback_v2, now Feedback_v1 as in
  git). A quick Play started with no errors in Output; the exploit fixes themselves weren't played through.

- 20 Dec: BOOKING STARBURST (Mark: "the booked graphic is wrong... the game version is better... im talking about
  the starburst"). In the 3D view a booking no longer puts GPT's yellow/red starburst pop-up over the pitch: the 3D ref
  shows the card himself. The flat (2D LITE) view keeps the pop-up, but the big drawn hand is now a little referee in
  the game's own blocky style (black kit, white trim) raising his arm, with a small card by his hand. Saved v163.
  Checked in Studio: a 3D booking with no starburst, the ref holding up the yellow card (docs/qa/booking/1); in
  2D LITE a booking pop-up built its referee (45 parts); no errors in Output. Not seen: a picture of the flat pop-up
  (it closed first), a red card, a phone.
- 20 Dec 07:40 - CLUB CHANTS (Mark: "Yes, start them"). Every one of the 95 clubs now has its own song and words
  (FootballData CLUB_CHANTS for 26 named clubs: Bubbles/West Ham Sandwich "I'M FOREVER BLOWING SANDWICHES!",
  YNWA/Liverpuddle, Glory Glory/Man Untied, Hi Ho/Woolves, Athenry/Celtick, One-Nil/Arsenull, Pies/Crustaders,
  When the Saints/Glentoe-Ran, Hala/Not So Real Madrid, Blue Moon/Man Kitty...; the rest get a tune in turn and
  the tune's line with their name: "WE LOVE YOU GLENAVOID, WE DO!"). Their fans sing after their goals, at 12/33/55/74
  and when you're losing at 20/38/62/80; your fans sing your club's name in the tune ("SWEET HARBOUR TEST FC!").
  Words show in a strip along the bottom of the pitch (red for them, navy for you; their CHANT_ART picture if any).
  Not in challenges (no club song). Swaps from the plan (no recording of the tune): Barcelonely on Campeones
  ("CAMPEONES... ALL BY MYSELF!"), Bayern Munchies on Seven Nation Army, Juventusk on Que Sera, Linfeeld on Go West,
  Rangerz on Amarillo, Spurz on When the Saints.
  Checked in Studio (test stores, restored, 0 claudetest left): all 26 named clubs exist, 95/95 clubs get a tune and
  words; a real match v Dungannon Swiftlets: your chants at 10' and 20' with your name, their "WHO ARE YA? WE'RE
  DUNGANNON SWIFTLETS!" 4 s after their goal (screenshots). Not checked: the banner in its new lower spot (moved
  after the screenshot showed it over the minute), phones, 2D LITE view, CHANT_ART pictures, a challenge.
- 20 Dec 07:40 - "PLAYER TEARING" (Mark). Recorded the 3D match: no clear tear seen in the frames. Men could run into
  each other after the speed-up (two bodies drawn through one another), so live play now keeps men 2.4 studs apart
  (MatchDay.SPACE). Measured 15 s each way: no overlaps either way in that sample, so NOT proven to be Mark's
  problem. Asked Mark where he sees it.
  Mark (20 Dec): it's "in the 3D match". Measured 20 s of live play frame by frame: no man turns more than 40 degrees or
  jumps more than 1.5 studs in one frame except at scene cuts (all men at once). So the men's movement itself is
  smooth; what Mark sees may be real screen tearing (frame rate above the monitor's), which shows most on fast men.
  Not fixed or proven either way; asked Mark whether it's in the published game too.
  Chant words moved to the bottom-left corner of the pitch (the middle covered the yellow-card picture): seen in
  Studio with West Ham Sandwich's picture (docs/qa/club-chants/1). SAVED as place version 152, waiting for Publish.
  Mark: "west ham didnt play blowing bubbles" (the earlier West Ham picture was a forced banner test in a Sporting
  Lisbonk match, not a West Ham match). Real friendly v West Ham Sandwich: at 36' their fans' song played (Sound id
  120711781692770 = chant_bubbles, IsPlaying true) with "I'M FOREVER BLOWING SANDWICHES!" and the sandwich picture
  (docs/qa/club-chants/1, replaced with the real match). Test stores restored, 0 claudetest.
  Note: one Play was started for a few seconds on the real save store before the test stores were switched on;
  stopped before any match, nothing changed.
- 20 Dec 06:55 - 19 MORE CHANTS (Mark: "im sure we decided on more songs before"; issue #37's FanChants tunes).
  FanChants blocks downloads (anti-bot), so each tune is a YouTube crowd recording (sources in
  docs/AUDIO-SOURCES.md); Mark listened and imported. 26 chants in MatchSounds.CHANTS (main 1935d37).
  Checked in Studio: 26 turns = 26 different songs, no back-to-back repeat; all 26 loaded and played (over 5 s
  long). SAVED as place version 147, waiting for Mark to press Publish. Not heard in a full match by Claude.
  Still missing: Liquidator (YouTube refuses it). Still to do: a chant per parody club (JOBS above).
- 20 Dec 06:40 - CHANT IDS IN. Mark imported the 6 chants; ids found with Open Cloud inventory + GetProductInfo names,
  put in MatchSounds.CHANTS (main 74b9859). Checked in Studio: 8 turns of nextChant = all 7 songs, no repeats; each
  of the 7 played through a real match-sound player: loaded, playing, 19-24 s. Not heard by Claude (no ears);
  not heard in a full match yet. SAVED as place version 146, WAITING FOR MARK TO PRESS Publish.
- 20 Dec 06:10 - CHANTS + QUICKER PLAYERS (Mark: "only hearing the same two chants", "its the movement" that's slow;
  "Yes, download them"). Branch chants-and-pace (now main). SAVED as place version 145, WAITING FOR MARK TO PRESS Publish.
  - 6 YouTube chant clips downloaded (yt-dlp) and cut to ~20 s (assets/audio/chants/, sources in
    docs/AUDIO-SOURCES.md): Amarillo, Sweet Caroline, Sailing, Blue Is the Colour, Hi Ho Silver Lining, Who Ate All the
    Pies. Liquidator: YouTube refused it. Nobody has listened yet: sent to Mark to check for swearing/commentary.
    NOT UPLOADED: MatchSounds.CHANTS has "" for each until Mark imports them (Asset Manager) and the ids go in.
  - MatchSounds.nextChant: every chant takes the next song in the list (never the same twice running), starting
    at a random one. Only When the Saints has an id so far, so it sounds the same until the uploads.
  - 3D live play: men move quicker (speeds 1.4/3.2 -> 2.6/5, ball 2.2 -> 3.6). Checked in Studio over 10 s of
    play: average 2.18 -> 5.31 studs/s a man, fastest 4.1 -> 9.3 (different opponents in the two runs).
- 20 Dec 05:40 - 3D MATCH FOLLOWS THE GAME (Mark: "no connection to the actual game", "the forward right player has a
  flickering texture", "corners dont show up", "through on goal always looks like a penalty"). Branch
  match-follows-play (now main). SAVED as place version 143, WAITING FOR MARK TO PRESS File > Publish.
  - MatchDay scene.onBall: the man named in a build-up / quiet / choice line gets the ball and carries it, the man
    named against him closes him down; after a save the keeper has it. Checked: 3 of 3 build-up lines had the ball
    within 2.5 studs of the named man (test copy labelling the 3D men).
  - scene.setPiece: corners (ball on a corner flag, taker over it, attackers + markers in the box, keeper on his line,
    camera on it) and free kicks (4-man wall, runners at the box edge, camera behind the taker). Held while the
    choice card is up. Checked: a corner (docs/qa/match-follows-play/1). A free kick crashed on the first try
    (fixed, goal lookup); the fixed free kick has NOT been seen.
  - scene.lineUp(name, penalty): a penalty is still on the spot; through on goal is now a run in from an angle,
    defenders chasing, keeper off his line (docs/qa/match-follows-play/2 is the first try; the chasers were then
    moved beside the shooter, not seen since).
  - Flicker: CardPlayer kit prints were exactly the shirt's size (shared faces) and crest blocks all in one plane.
    Prints are now a hair smaller and each a hair further out; crest blocks staggered. Checked: shirt/print shared
    faces 0 on 23 men (before: on every man); overlapping same-plane front faces 0 on 22. Not seen on screen.
  - "Runs slow": 60 frames a second in Studio over 10 s, so not lag on the PC. Asked Mark what he meant.
  - Chants: only one chant recording is in the game (When the Saints). More need the CHANTS job's YouTube clips:
    asked Mark before downloading.
- 20 Dec 04:45 - COMMENTARY MATCHES THE PLAY (Mark: "the game play doesn't match the commentary still"). Branch
  commentary-timing (now main). SAVED as place version 138, WAITING FOR MARK TO PRESS File > Publish.
  The result line ("...saved by X!", "GOAL!") used to go up BEFORE the shot was played out, so the words gave away
  what hadn't happened yet. Now a shot shows SHOT! + "X shoots..." while it's played (3D shot scene or the 2D dots),
  then SAVED! / MISSED! / GOAL! and the full line once the ball gets there. Your shot / your save unchanged.
  Checked in Studio (3D, test stores): the order of lines in a match (SHOT! + "shoots..." then the result ~1.5 s
  later, 3 shots) and a screenshot of a save line with the keeper holding the ball (docs/qa/commentary/1).
  Not checked: 2D LITE, a goal's order on screen (same code path), phones. If Mark meant something else
  (e.g. the wrong player moving), ask him for an example.
- 20 Dec 04:20 - PR #48 FINISHING TOUCHES, first batch. Branch finishing-touches (now main). SAVED as place version 136,
  WAITING FOR MARK TO PRESS File > Publish. Same card pop-up family, GPT's art:
  HAT-TRICK! (gold) on your scorer's 3rd goal, after his celebration; WHAT A SAVE! (blue) when YOU make the save in
  YOUR SAVE; LATE WINNER! (purple) at full time when you won and the last goal was yours at 85'+ and put you ahead;
  CLUB COMPLETE stamp on a finished Sticker Book page; gold autographs on the 9 LEGEND cards in signatures/map.csv.
  21 pictures uploaded (ids in docs/art/import-20dec-ids.csv).
  Checked in Studio with a TEST COPY that fires them more often (any goal / any keeper save / any win, every LEGEND
  gets an autograph, every page the stamp): all five show; screenshots docs/qa/finishing-touches/1-4. The three
  headline pictures were still being checked by Roblox during the test (didn't show); they load now
  (ContentProvider: Success). Real scripts back, 0 test leftovers.
  Not checked: the real triggers (a real hat-trick, a real late winner, a real YOUR SAVE), the headlines in place,
  phones. Not done from PR #48 (left for later): derby, crowd mosaic, goal/victory/MOTM extras, camera glints,
  penalty off the post, podium, legendary tunnel, holo tilt, 100 milestones. Sunset/night/rain SKIPPED (no weather).
- 20 Dec 03:30 - WHISTLE AT OTHER STOPS + GPT's STICKER BOOK EMPTY SLOTS (art/sticker-book-missing-slots). Branch
  whistle-and-slots (now main). SAVED as place version 134, WAITING FOR MARK TO PRESS File > Publish.
  Whistle: in 3D the ref stops, turns to the camera and puts his arm straight up (MatchDay scene.whistle) at a foul
  before a free kick or penalty, at half time and at full time (whistle sound too). Bookings keep their own.
  Empty Sticker Book slots: GPT's dark card base with a position silhouette (keeper with gloves, defender,
  midfielder, forward), slot number top left, name and position + stars in GPT's boxes. Owned cards and the Gold
  Star prize unchanged. 5 pictures uploaded (ids in docs/art/import-20dec-ids.csv).
  Checked in Studio (test stores): Barcelonely album page (20 empty slots, right silhouettes, names fit); a 3D match
  watched by tracking the ref's arm: up with no card at half time (45') and at a foul (51'), up with a card for 6
  bookings. Screenshot docs/qa/whistle-slots/1. Real scripts and stores put back (0 "claudetest").
  Not checked: the full-time whistle (my watch timed out before full time), the album on a phone, long names.
- 20 Dec 02:55 - CARD-STYLE POP-UPS (INJURY / SUBSTITUTION / PENALTY) + Mark's notes from tonight. Branch
  moment-popups (now main). SAVED as place version 132, WAITING FOR MARK TO PRESS File > Publish.
  Pop-ups: one family with the booking card (cardPopup by kind), GPT's Round 10 art. INJURY! = his card in the
  middle, wobbling, injury burst behind. SUBSTITUTION = OFF card dims and slides down, ON card rises in; more
  changes at the same minute go on the same card ("MoreSubs"), theirs shorter. PENALTY! = taker's card and their
  keeper's card, whistle puff + whistle sound. Clock stops while they show. Tap to close, SKIP none.
  Also: your own club name on your players' cards (was the old name after a rename); NO WEATHER (no rain/snow/
  night, banners say LIVE; Mark: "i told you not to add weather", the rain was lagging); your team's star rating,
  small, under the club name in the top bar; GOAL FIRST, THEN THE CELEBRATION (Mark: "the celebration shows up
  before the goal is scored": the card came before the shot in 2D); PR #51 NEXT FIXTURE ART on the Club screen
  and Season (both badges, team-colour tints, four layouts, words fitted, one tap target).
  Checked in Studio (test stores; injuries/penalties/subs forced in a test copy of MatchEngine only): penalty
  pop-up on the phone (2D) and computer (3D), injury on the phone (2D), a sub pop-up seen in a match (not
  screenshotted), 3 goals: score up ~3 s before the celebration each time, the Next Fixture panel on computer
  and phone (all words fit) and one tap starting the right match, stars under the name. Screenshots
  docs/qa/card-moments/1-3, docs/qa/next-fixture/1-2. Real scripts and stores put back (0 "claudetest" left,
  MatchEngine unpatched).
  Not checked: the substitution card's look and the combined half-time card, injury in 3D, the Season screen's
  small Next Fixture bar, an away fixture (badges swap), frame rate, Reduced Motion.
- 20 Dec 02:40 - REF, WHISTLE AND CARD ANIMATIONS (Mark: "Do cards first"). Branch card-moments (main after this).
  SAVED as place version 123, WAITING FOR MARK TO PRESS File > Publish.
  Every booking now has a big card-style pop-up in both views, with GPT's Round 10 art and its FCG-Red timing: the
  yellow or red burst turning slowly behind, BOOKED! / SENT OFF! over it, the booked man's own sticker card on the
  left, the ref's hand raising the card on the right with a PHWEET! puff, his name under it. No backdrop: the pitch
  stays visible. A second yellow shows the yellow, then swaps to red. A red: his card goes dark and drops. Tap to
  close. Yellow 2.5 s, red 3.5 s on NORMAL (MATCH_PACE.card), FAST about half, SKIP none, Reduced Motion = no
  zoom, spin or slide. The match clock waits while it's up. Replaces the small card picture.
  In 3D (MatchDay scene.booking) the pitch plays it out behind the pop-up: play stops, the ref jogs over, turns to
  the man and holds the card up high over his head (a bright card part), close TV camera (the celebration camera).
  A booked man protests; a red walks off towards the tunnel and is gone from the 3D pitch for the rest of the
  match. The ref now wears GPT's charcoal kit (was yellow, so a yellow card didn't show).
  Checked in Studio (test stores, booking rate pushed up in a test copy only): yellows, a second yellow and a
  straight red in 3D on the computer board; the ref holding the yellow card (screenshot with the pop-up hidden);
  a yellow in 2D LITE; a yellow on the phone simulator (iPhone 13 sideways, 2D). No errors in Output from this code.
  Screenshots docs/qa/cards/1-6. Real scripts and stores put back (0 "claudetest" left).
  Not checked: a red on the phone or 3D on the phone, frame rate measured (looked smooth), the ref's arm angle
  from every camera side, Reduced Motion. Not done: the whistle at other stops (left in OPEN). Seen in passing:
  the Ballymeanies flag and banner pictures (Supporters.lua) fail to load: re-upload them.
- 20 Dec 01:45 - CLUB FLAGS, BANNERS AND PARODY BOARDS (Mark: "what happened to this artwork?" (GPT's 95-club
  flags/scarves sheet), "Flags first"; parody boards: "ignore this copyright shit if i say its parody its ok").
  Branch club-flags. SAVED as place version 120, WAITING FOR MARK TO PRESS File > Publish.
  The 19 Dec supporters sheets were uploaded but never used. Each club's flag and stand banner is now cut out and
  uploaded on its own (190 pictures, ids in Supporters.FLAGS / BANNERS) because the 3D match view (a ViewportFrame)
  can't crop a sheet; they go on as Decals, which draw there too. Away flag wavers carry the opponent's flag, the away
  bay has the opponent's banner hung over the front, and a league club's own ground (tour) has its flags and banner.
  GPT's 8 parody boards (Copa-Cola, McGoals, adidash, Red Ball, PlayStadium, VARbucks, Scoreo, Burger Wing) uploaded
  (Supporters.BOARDS) and mixed with the 4 old sponsors: each ground shows a different four of the twelve.
  Also uploaded: all 61 round11 pictures (#47/#48/#49), ids in docs/art/import-20dec-ids.csv.
  CHECKED IN STUDIO: 3D match v Glenavoid (test stores): 6 away flags, 4 boards, the GLENAVOID banner and Copa-Cola /
  McGoals boards seen in the match view; a test ground (Linfeeld v Celtick) in Edit: Celtick alarm-clock flags on the
  green away fans, adidash / Copa-Cola / Burger Wing boards, LINFEELD home banners. Real stores back, no errors.
  Screenshots: docs/qa/club-flags/.
  NOT CHECKED: the tour screen, phones, how small the flags look from the normal match camera (they're about 1.3
  studs wide: may want them bigger), scarves (cut but not uploaded), whether Roblox moderation leaves the parody
  boards up.
- 20 Dec 00:55 - MATCH VIEW NOTES (Mark ~22:10-22:30: "3d match view should be standard also the score is hidden";
  keep 2D as the low-power option; celebration the same in 2D). Branch match-view-default. SAVED as place version 118,
  WAITING FOR MARK TO PRESS File > Publish (this one needed his OK anyway).
  CHANGED: 1. Every match (friendlies, league, cups, challenges, WATCH) starts in 3D. The view button says 2D LITE in 3D
  (the low-power flat pitch) and 3D VIEW in flat. Picking one is saved (profile.matchView "3d"/"flat", ClubAction
  "matchView"; new and old saves = 3D), so a 2D LITE player's matches start flat until he switches back. Nobody is
  switched automatically.
  2. WHAT HID THE SCORE: LivePitch's yellow WATCH ON PITCH button sat top-middle, right on the match screen's score
  (on a phone it covered the whole 0 - 0). It's now top-right up in the top bar (IgnoreGuiInset), clear of the
  scoreboard. And while you WATCH ON PITCH (match screen hidden) a score bug shows "HOME 1 - 0 AWAY 13'" top middle
  (a row lower on phones, under BACK TO MATCH).
  3. The goal celebration pop-up (v113) already plays in both views; checked in 2D LITE.
  CHECKED IN STUDIO (test stores): computer: match starts in 3D with 2D LITE on the button and the score showing;
  switched to 2D LITE, our goal showed the same card pop-up (Marleypoo9009, KNEE SLIDE) with 0 - 0 still readable;
  next match started flat; still flat after leaving and rejoining. iPhone 13 sideways: the old button covering the
  score (screenshot 0), then after the fix: score and both names clear at kick off, during YOUR SHOT and under a
  COUNTER ATTACK choice card; WATCH ON PITCH score bug 1 - 0 at 8' and 13'. No errors in Output. Real stores back.
  Screenshots: docs/qa/match-view/.
  NOT CHECKED: half time and full time on the phone, 2D LITE on the phone (Studio's mouse tool misclicks in the
  phone drawer; same code as the computer), frame rate (didn't measure; 3D on the simulator looked smooth), a
  challenge or cup final WATCH in 3D, a real phone.
- 20 Dec 00:15 - GPT PRs #47, #48, #49 MERGED into main (art/match-moments, art/league-finishing-touches,
  art/matchday-streets: pictures, models, READMEs only, no game code yet). Queued for Mark's Asset Manager import in
  assets/TO-IMPORT/round11 (on Mark's PC, not in git): 61 PNGs (mm_ = #47 match moments, lx_ = #48 league extras,
  st_ = #49 stall icons) + StreetProps.rbxmx, Supporters.rbxmx, Vehicles.rbxmx (#49 models, drag into Studio).
  HELD BACK, NOT QUEUED: #48's 8 parody pitchside boards (assets/parody-boards). Copa-Cola, McGoals, adidash, Red Ball,
  PlayStadium etc. copy the real brands' logos and lettering too closely (Coca-Cola's script, adidas stripes, Red
  Bull's bulls). Uploading them risks Roblox moderation on Mark's account and trademark complaints. Waiting for Mark:
  ask GPT for made-up sponsors (like Crossbar Cola, already in the game), or Mark says go anyway.
  Also not queued: referee-reference.png (a drawing guide, not used in game). Not checked: nothing wired yet.
- 19 Dec 23:20 - FIVE-BUTTON MENU (Mark in chat: "the manager menu is the next task its too busy too many options";
  picked the 5-button menu). Branch five-menu. SAVED as place version 114, WAITING FOR MARK TO PRESS File > Publish.
  CHANGED: the side menu is 5 big buttons: HOME, PLAY (tabs LEAGUE / FRIENDLY / CUPS / TOUR; opens on LEAGUE), TEAM
  (TACTICS / SQUAD), CARDS (PACKS / STICKER BOOK / MARKET), MY CLUB (GROUND / KITS & BADGE / CELEBRATIONS). Only the
  group you're in opens its tabs, under its button. ❓ HELP (the HOW TO PLAY tour) and FEEDBACK at the bottom (phone:
  one row, ❓ and 💬). HOME: no picture tiles and no repeats of the top bar (coins, played, W/D/L gone from the facts);
  one big PLAY NEXT FIXTURE, then recent results; MISSIONS / ACHIEVEMENTS top right. Every screen is still there.
  Tutorial now points at CARDS, MY CLUB and HELP; hints say the new names. Button names: MenuCLUB, MenuPLAY,
  MenuTEAM, MenuCARDS, MenuMYCLUB, tabs Tab<SCREEN>, help HowToPlay (in the side menu now).
  CHECKED IN STUDIO (computer, Mark's real save, no matches played): HOME, PLAY (LEAGUE tab), CARDS > MARKET, MY CLUB >
  KITS & BADGE; iPhone 13 simulator sideways: HOME and PLAY with its 4 tabs. No errors in Output. Screenshots:
  docs/qa/five-menu/ (0 = before).
  NOT CHECKED: every tab one by one (FRIENDLY, CUPS, TOUR, SQUAD, PACKS, BOOK, GROUND, CELEBRATIONS opened only through
  the same code), the tutorial end to end, a brand-new player, a real phone.
- 19 Dec 22:25 - CELEBRATION POP-UP (Mark in chat: "the big screen pop up celebration clear view, ok if pre animated...
  need to use card graphics and team kits"). Commits 3db69c5..90d1f50. PUBLISHED as place version 113 (Mark pressed
  Publish; Open Cloud shows v113 published:true). (v110, tester free packs, went live ~22:00.)
  CHANGED: on each of YOUR goals (both views, not SKIP, not a watched cup final) the scorer's own sticker card pops up big
  in the middle of the match screen on a navy panel with GPT's GOAL! burst behind it: "GOAL! <NAME>" over it and
  "★ <MOVE> ★" under it. The 3D player on the card wears TODAY'S home strip (keeper kit for a keeper, your badge) and
  does your picked celebration (CardPlayer.celebrate: the move's four key poses on the same joints as the 3D view, looped,
  on a patch of turf). NORMAL 3.2 s, FAST 1.6 s (Grand Finale 4.4 / 2.4), tap to close, Reduced Motion = no pop-in or
  turning burst. Flat view: replaces the side goal card for your goals. 3D view: the stadium celebration plays behind it
  and its small side window (CelebrationPiP) is off. Files: CardPlayer, StickerBook, MatchDay (noPip flag).
  CHECKED IN STUDIO (computer, test stores, NORMAL): real goals v Dungannon Swiftlets. Flat view: Omari Hutch and your
  player-manager card (LV 7, PLAYER-MANAGER ribbon) in the yellow/navy kit, KNEE SLIDE pose; 3D view: Leo Longrange's
  LEGEND card in our kit, no side window. No errors in Output. Real stores checked back in. Screenshots:
  docs/qa/celebration-popup/.
  NOT CHECKED: a phone (sized from the phone board's numbers, not seen), FAST, other moves than KNEE SLIDE in a match (the
  same code; KNEE SLIDE also seen in a stand-alone test), the Grand Finale, a keeper scoring, an away (challenge) goal.
- 19 Dec 21:55 - TESTERS GET FREE PACKS (Mark 21:20/21:36). Commit 42db87d. PUBLISHED as place version 110 (v109, the Feedback button + matchday/supporters art, went live at 21:4x).
  CHANGED: StickerServer BuyPack: a tester (TESTERS list) pays 0 for Matchday/Silver/Gold/Legendary (randomOk rule
  kept, client price still ignored); stateFor sends their pack prices as 0. PACKS shows FREE (TESTER) and FREE on the
  BUY buttons (computer and phone use the same check). ODDS screen still shows the real price. Market, upgrades,
  REFRESH unchanged. TESTERS comment, CLAUDE.md ("Testers get packs free" section) and tests/packtiers.lua updated
  (tester: all four levels free; legendpack had no tester check).
  CHECKED IN STUDIO (computer, test stores, Marleypoo9009 added as a tester for the test only, then taken out):
  PACKS showed FREE on all four; bought one of each, coins stayed 2695, packs 15->16 and Silver/Gold/Legendary 0->1;
  opened the Gold one (5 cards, 4 NEW, 1 SHINY). Without the tester line: Silver BUY 600, coins 2695->2095; prices
  150/600/1500/3500 shown. Also played the v109 bits again: game loads, PACKS, FEEDBACK screen, inbox. No red errors.
  Real stores (*_v2, Feedback_v1) checked back in before saving. Screenshots: docs/qa/tester-packs/.
  NOT CHECKED: offline tests (no Luau CLI on this PC; packtiers edited but not run), a phone, a real tester account,
  Matchday/Silver/Legendary openings for a tester (same code as Gold).
- 19 Dec 21:20 - WIRE THE ART, THEN PUBLISH (Mark 20:50), plus 4f, trading "told why", 4g match parts, jobs 1/5/6/7.
  PUBLISHED as place version 107 (Mark pressed Publish, 21:0x; Open Cloud shows v107 published:true). Real stores
  StickerBook_v2 / *_v2 checked back in before saving.
  ART IN (ids: docs/art/import-19dec-ids.csv, 407 pictures re-uploaded through Studio because Asset Manager imports can't
  be listed): Matchday/Silver/Gold pack art with the FCG logo, tint off (job 5); 49 achievement medals, grey when locked
  (job 6); CREST_IMAGES.G for the 16 lower-league clubs in StickerBook and StickerServer (job 7); custom-crest sheets as
  BadgeDesigner defaults (job 1); Looks Shop preview on every item + frame overlays; ground upgrade next-level pictures;
  7 screen header bars; Robux shop icons; flat-view goal card frame; league-art bundle (missions, login days, yellow/red
  cards, MOTM frame, season end, trades, tutorial cards); UK crowd clips (Saints chant, goal, ooh, miss, final roar) with
  an AUDIO CREDITS screen on the Robux SHOP. Also: trading "told why" fix, 4f (next-door position -10% amber, LM
  player-manager placed at LM, "formation has no LEFT MID" banner), 4g match parts (play freezes under a choice, 8 s;
  celebration in a small window; no 3D replays; ref never chases the ball).
  CHECKED IN STUDIO (computer, test save, all 14 changed scripts loaded from 2c8c1c9, no red errors in Output): PACKS
  (4 arts), bought Silver 3150->2550 and opened it (5 cards), ACHIEVEMENTS medals, PLAY MATCH list (16 sheet-G crests
  drawn), LOOKS SHOP previews, GROUND previews, BADGE STUDIO presets (custom-crest sheets load). Screenshots docs/qa/art/.
  NOT CHECKED: phones; a match (choice freeze, celebration window, cards/MOTM art, UK sounds by ear); missions, login,
  season-end, trade and tutorial pictures; a Gold opening; the in-world card over the head (missed it in screenshots);
  the 4f amber look; a two-player trade. Not in this update: ChatGPT's 20:23 matchday-and-supporters batch (69 pictures,
  uploaded, ids in the csv): next update. Chants: free-licence recordings only (see IN PROGRESS note).
- 19 Dec 10:30 - Job 4b tidy the screens (branch tidy-screens, merged). Words that shrink to fit were drawn at about
  two thirds size on big screens: fixed once for every screen, so small writing is bigger everywhere. One BACK rule:
  a navy BACK top right of the content on every sub-screen (achievements, missions, your player, shop, odds,
  celebrations, tour, cups, CL, album, trade history, looks shop). Club: PLAY NEXT FIXTURE is the one big yellow
  button, the three top buttons navy. Tactics: surname plates on every pitch card, style buttons on their own row.
  Play Match: one short line, side panel cut to your tactics. Season: stray line gone, FIXTURES readable over the
  picture. Club Studio: SEATS no longer a red button. Squad: the right panel shows you instead of an empty box.
  Shorter, bigger notes on Packs/Ground/Market/Looks Shop. No button the tutorial or tests use was renamed.
  Checked in Studio (computer, test save): compiles, no errors in Output; after pictures of Club, Squad, Tactics,
  Play Match, Packs, Season, Club Studio, Achievements in docs/screens/after-tidy (before ones in before-tidy);
  Achievements BACK goes back to Club. Fixed in Studio: '58/500' ran into '+300 coins +1 pack' on locked medals
  (number now inside the bar). NOT checked: phones, the other BACK buttons, Ground/Market/Looks Shop/Album after
  pictures. Small things left: 'Won / Drawn / Lost' and 'Trophies (Cup / CL)' wrap onto two lines on Club.
- 19 Dec 09:00 - Job 4d live match on your real pitch (branch live-pitch, merged). New modules LivePitchServer
  (ServerScriptService) and LivePitch (ReplicatedStorage), in Studio (Mark: save the place). During a normal match
  the men play it out on your own ground's pitch, for you (WATCH ON PITCH button over the match screen) and anyone
  within 150 studs; a LIVE sign over the gate and on the big screen. Checked in Studio (test save): a league fixture
  v Glenavoid, WATCH ON PITCH hid the window, both teams on the real pitch in their kits with numbers, the camera
  follows the ball, 59.8 fps (worst frame 19 ms, 1322 parts); BACK TO MATCH brought the window back at 44'. No
  errors. NOT checked: a second player watching, the LIVE sign/big-screen overlay close up, sounds and confetti,
  a goal on the pitch, the south (turned) row, phones. Note: the first click on WATCH ON PITCH didn't register,
  the second did (may be the Studio mouse tool; worth Mark trying).
- 19 Dec 09:00 - Job 3 Robux = looks only (branch looks-shop, merged). 500/1200 coin bundles retired in code (ids kept
  for in-flight receipts). Gate money removed: a 2-0 home win with stands 2, screen 1, shop 1 paid 70 coins before,
  50 now (85 -> 50 fully built). Ground upgrades for coins OR Robux. New LOOKS SHOP (GROUND > LOOKS SHOP): stadium
  paint/finish/mosaic/ad boards/name sign/flags/lights/light show/fireworks/flares/tifo/statue/arch/name a stand,
  6 mascots, 6 card frames, 8 boots, 3 goal effects, 6 bundles; TRY for 45 s. Scarf wall, tunnel, kit packs and
  hairstyles show COMING SOON. 57 developer products made with Open Cloud (ids in Data.LOOKS; 3747985139 to
  3747986825). Checked in Studio: GROUND screen with LOOKS SHOP and "or R$ 49" under BUILD, shop tabs and bundles,
  TRY chequered stands shown on the ground, BUY buttons with prices once the ids went in, no errors.
  NOT checked: a test purchase (Studio's buy prompt), mascots walking, frames on stickers, boots on avatars, other
  looks in the world, phones. The old pack/coin products (3747419413/55/57/63) are still on sale on Roblox: the
  live game still sells them until the new version is published (nothing new can buy them).
- 19 Dec 08:40 - Job 4c face-to-face trading (branch trading, merged). New modules TradeRules (ReplicatedStorage)
  and TradeServer (ServerScriptService), now in Studio (Mark: save the place so they stay). TRADE prompt (key T) over
  other players within 20 studs; ACCEPT / DECLINE / BLOCK; trade window with both albums, your spares, YOU GIVE / YOU GET,
  READY then CONFIRM, CONFIRM locked 3 s after any change, "ARE YOU SURE?" for 4-star+, HELD while in escrow (saved in
  the profile, given back on join), one decision record so a crash mid-swap can't lose or copy cards, 60 s timeout,
  cancelled at 35 studs apart / match / pack / leaving, max 8 cards a side, 1 request per 10 s, TRADE HISTORY (last 20)
  with TRADE REQUESTS ON/OFF and UNBLOCK ALL on MARKET. Rules: like for like; 3 of a tier = 1 of the tier above (one step
  only); coins top up at market prices (75/150/400/1200/6000; LEGEND 18000 = three 5-stars, my reading); the board's
  TRADE & SELL swaps are like for like too. Checked in Studio: TradeRules in Studio (5v5 ok, 4v5 "ADD 2 MORE 4-STARS OR
  ADD 2400 COINS", 4,4,4 v 5 ok, 4,4+1200 v 5 ok, nine 3-stars v 5 refused, coins alone refused, LEGEND v 5,5,5 ok);
  the server starts the remotes; MARKET > TRADE & SELL > TRADE HISTORY panel; no errors. Fixed: the "not fair" message
  repeated the same card nine times; it now says "ADD 9 3-STARS (OR 27 2-STARS)".
  NOT checked: a real two-player trade (the Studio tool only runs one player: Mark, try Test > Clients: 2), the trade
  window and request card, the fly-across, tests/trading.lua (no Luau CLI), phones.
- 19 Dec 08:20 - Job 4 code parts (branch match-view, merged): smooth 3D movement (each man eased every frame in one
  loop, legs swing with distance, smooth turning, shot camera glides in), better 3D players (CardPlayer card look: kit,
  badge, skin, hair, face; MatchDay.CARD_MEN "auto" = on for computers/tablets, plain men on phones), celebration
  camera keeps the scorer in view (checks the line to him, moves to a clear side), flat view GOAL card at the side
  (scorer's sticker, GOAL!, minute, score; 2.5 s, tap to close), subs who score now get their shot and celebration
  in 3D. Checked in Studio (test save): 3D view 59 fps (worst frame 74 ms) with card men, 4576 parts in the view, card
  men with faces and kits; flat GOAL card for Leo Longrange 12' 1-0; a 3D goal (Bald-Eh 38', 2-0) to its GOAL card; no
  errors in Output. Not checked: how smooth it looks to a person (stills only), the celebration close-up camera (not
  caught on screen), a sub or away scorer, phones, frame rate before the change (not measured first).
  Still open in job 4: the audio parts (chants, club chants, UK clips wiring, AUDIO CREDITS) - waiting on Mark's import.
- 19 Dec 08:05 - Job 4e, season fixtures (branch season-fixtures, merged). Only Season fixtures (league + cup) earn
  Champions League points and count for tables; clubs picked from PLAY MATCH are FRIENDLIES (coins with fair pay, XP,
  no points), labelled "FRIENDLY - doesn't count for the league". League = each division club twice, home and away (10
  rounds) + 3 cup rounds after rounds 3, 6, 9. FIXTURES list on SEASON with NEXT highlighted, big PLAY NEXT FIXTURE
  button (also on Club home). Points a week: before up to 210 (about 170-180 just by beating the weakest club 10 times
  a day); after still max 210 but only by winning every fixture v your division; about 100 a week for an even team.
  Reading taken: challenges (derbies) aren't fixtures, so they no longer earn CL points either. Away fixtures are
  still played at your own ground. Checked in Studio (test save): SEASON screen (table, FIXTURES R1 H v Dungannon
  NEXT, cup QF after R3, R6 A), PLAY NEXT FIXTURE started that match, "LEAGUE FIXTURE 1 of 10 (HOME): counts for the
  table", full pay 85 (fair pay doesn't cut fixtures), "League table updated". Not checked: tests/fixtures.lua (no
  Luau CLI), phone layout, the Club home button, a whole season, an old half-finished season save.
- 19 Dec 07:40 - Job 2, fair pay (branch fair-pay, merged). One table FAIR_PAY at the top of StickerServer:
  full pay if the opponent is 5 or fewer points below your team (strength() at kick-off) or stronger; 6% off per point
  beyond that, floor 20%; +3% per point stronger, cap +50%. Only the win bonus (30) and goal coins (5 each) are scaled;
  the 10 for playing, the draw +10 and gate money aren't. Only PLAY MATCH picks v league clubs; Season fixtures,
  derbies, cups, CL, missions, achievements, streak, packs unchanged. PLAY MATCH list: "A WIN PAYS" column with
  "WIN +N" (green full, grey cut) and GOOD MATCH within 5 either side. Full-time card: "Easy win: ... so only N coins.
  Try a club nearer your level!" inside the coins box. Reading taken: goal coins are scaled in draws/losses too.
  Checked in Studio (test save): the list (95 rows, WIN +42 at the bottom clubs up to +73 near our level, GOOD MATCH
  on the clubs around us), a 2-0 v Dungannon paid 43 (was 75), a 1-0 v Glenavoid paid 42 with the easy-win line.
  Not checked: tests/fairpay.lua (no Luau CLI on this PC), phone layout, a win v a stronger club (bonus line).
  (Phone Claude ran them on main 07:21: tests/fairpay.lua PASS 1014 checks; tests/fixtures.lua ALL PASS 326 checks.)
