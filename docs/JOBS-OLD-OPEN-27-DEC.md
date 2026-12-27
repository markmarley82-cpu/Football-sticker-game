# The old OPEN list, word for word, as it stood on 27 Dec
Tidied away after an audit of every job in it (Mark: "work though eveything left please"). What was really left is in JOBS.md, OPEN.
Old notes here that say "publish" are finished with: don't act on them.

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


