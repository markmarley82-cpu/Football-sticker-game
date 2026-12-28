-- MATCH SOUNDS (branch match-sounds): src/MatchSounds.lua with small Roblox stand-ins.
-- Part 1: which cues each moment plays (goal yours / theirs, save, miss, post, booking, kick off, half and full
--         time, coin toss, choice, Man of the Match, win), FAST plays fewer (no ooh), SKIP none.
-- Part 2: the player: "" ids are skipped silently (nothing made, nothing errors), filled ids make Sounds with the
--         right volume and timing, master VOLUME 0 = silence, the crowd bed (flat quieter than 3D, fades, stops).
-- Part 3: the match screen (StickerBook) and the 3D view (MatchDay) call each moment where it happens (source check;
--         the real screen is played in a scratch copy of tests/runtime.lua, see CLAUDE.md "Match sounds").
local checks = 0
-- your goals take turns at random between crowd_cheer and crowd_cheer2 (PC, 21 Dec): pin the coin so the
-- checks below always see crowd_cheer (math.random() with no arguments only; ranges still random)
local realRandom = math.random
math.random = function(a, b)
	if a == nil then return 0.99 end
	return realRandom(a, b)
end
local function ok(c, m)
	checks += 1
	if not c then
		error("FAIL: " .. m, 2)
	end
end

------------------------------------------------------------
-- Roblox stand-ins
------------------------------------------------------------
local made = {}
local function newInst(class)
	local o = { ClassName = class, children = {}, dead = false, playing = false, Volume = 0.5 }
	function o:Destroy()
		self.dead = true
		self.Parent = nil
	end
	function o:Play()
		self.playing = true
		self.plays = (self.plays or 0) + 1
	end
	function o:Stop()
		self.playing = false
	end
	o.Ended = { Connect = function(_, f) o.onEnded = f end }
	function o:FindFirstChild(name)
		for _, c in ipairs(made) do
			if c.Parent == self and c.Name == name and not c.dead then return c end
		end
	end
	made[#made + 1] = o
	return o
end
Instance = { new = newInst }
TweenInfo = { new = function(secs) return { secs = secs } end }
local tweens = {}
local Tween = { Create = function(_, obj, info, props)
	return { Play = function()
		tweens[#tweens + 1] = { obj = obj, secs = info.secs, props = props }
		for k, x in pairs(props) do obj[k] = x end
	end }
end }
local delayed = {}
local function delay(secs, f)
	delayed[#delayed + 1] = { secs = secs, f = f }
end
local function runDelayed()
	local list = delayed
	delayed = {}
	for _, d in ipairs(list) do d.f() end
	return list
end

local MS = dofile("MatchSounds.lua")

------------------------------------------------------------
-- PART 1: the cue table
------------------------------------------------------------
local function keys(list)
	local out = {}
	for _, c in ipairs(list) do out[#out + 1] = c[1] end
	return table.concat(out, ",")
end
local function find(list, key)
	for _, c in ipairs(list) do
		if c[1] == key then return c end
	end
end
ok(keys(MS.cues("kickoff")) == "whistle_kickoff", "kick off whistle")
ok(keys(MS.cues("halftime")) == "whistle_half", "half time whistle")
ok(keys(MS.cues("fulltime")) == "whistle_full", "full time whistle")
-- your goal: the big roar only
local yours = MS.cues("goal", { mine = true })
ok(keys(yours) == "crowd_cheer,crowd_chant" and yours[1][2] == 1, "your goal = full cheer, then a chant, got " .. keys(yours))
ok(find(yours, "crowd_chant")[3] == MS.CHANT_AFTER_GOAL and MS.CHANT_AFTER_GOAL > 0, "the chant starts after the roar")
-- their goal: the groan and the away end's smaller cheer (both played, yours bigger)
local theirs = MS.cues("goal", { mine = false })
ok(find(theirs, "crowd_groan") and find(theirs, "crowd_cheer"), "their goal = groan + away cheer, got " .. keys(theirs))
ok(find(theirs, "crowd_cheer")[2] == MS.AWAY_CHEER and MS.AWAY_CHEER < 1, "away cheer smaller than yours")
ok(not find(yours, "crowd_groan"), "no groan on your goal")
-- saves, misses, posts
ok(keys(MS.cues("save")) == "crowd_ooh", "save = ooh")
ok(keys(MS.cues("miss")) == "crowd_miss", "miss = the UK near-miss groan")
ok(keys(MS.cues("miss", { post = true })) == "post,crowd_ooh", "off the post = clang + ooh")
ok(keys(MS.cues("save", { post = true })) == "post,crowd_ooh", "post = clang + ooh")
ok(find(MS.cues("save", { post = true }), "crowd_ooh")[3] > 0, "the ooh comes after the clang")
-- FAST: fewer (no ooh), the clang still plays
ok(keys(MS.cues("save", { fast = true })) == "", "FAST: no ooh on a save")
ok(keys(MS.cues("miss", { fast = true, post = true })) == "post", "FAST: post clang only")
ok(keys(MS.cues("goal", { mine = true, fast = true })) == "crowd_cheer", "FAST: goals still cheer")
-- bookings
local booking = MS.cues("booking")
ok(keys(booking) == "whistle_short,card", "booking = whistle + card sting, got " .. keys(booking))
ok(booking[2][3] == MS.CARD_AFTER and booking[1][3] == 0, "card sting after the whistle")
-- coin toss: lands as the coin lands
local coin = MS.cues("coin", { spin = 2 })
ok(keys(coin) == "coin" and math.abs(coin[1][3] - (2 - MS.COIN_LAND)) < 1e-9, "coin timed to land at 2 s")
ok(MS.cues("coin", { spin = 1 })[1][3] == 1 - MS.COIN_LAND, "FAST coin (1 s spin)")
ok(MS.cues("coin", { spin = 0 })[1][3] == 0, "Reduced Motion coin (no spin) plays at once")
ok(keys(MS.cues("choice")) == "choice", "choice pop")
ok(keys(MS.cues("motm")) == "crowd_applause", "Man of the Match applause")
ok(keys(MS.cues("applause")) == "crowd_applause", "full time applause")
ok(keys(MS.cues("win")) == "crowd_cheer", "a win at full time cheers")
ok(keys(MS.cues("win", { big = true })) == "crowd_final_roar", "a final / big win = the big UK roar")
ok(MS.BIG_WIN == 3, "big win = 3+ goals")
ok(#MS.CREDITS == 6, "6 CC BY credits (+ the trophy party crowd)")
for _, c in ipairs(MS.CREDITS) do
	ok(#c == 5 and c[2] ~= "" and c[3] ~= "" and string.find(c[4], "CC BY", 1, true) and string.find(c[5], "^https://freesound%.org/"), "credit has title, recordist, licence, link: " .. tostring(c[1]))
end
ok(MS.cues("motm", { at = 1.2 })[1][3] == 1.2, "at = wait before")
for _, k in ipairs({ "kick", "net", "post" }) do
	ok(keys(MS.cues(k)) == k, "3D " .. k)
end
-- SKIP: nothing at all
for _, m in ipairs({ "kickoff", "halftime", "fulltime", "goal", "save", "miss", "booking", "coin", "choice", "motm", "win", "kick", "net", "post" }) do
	ok(#MS.cues(m, { skipping = true, mine = true, post = true }) == 0, "SKIP plays nothing for " .. m)
end
ok(#MS.cues("nonsense") == 0, "unknown moment = nothing")
-- every cue names a sound in SOUNDS and VOLUMES (so a filled id always plays)
local everyKey = {}
for _, m in ipairs({ "kickoff", "halftime", "fulltime", "booking", "coin", "choice", "motm", "win", "kick", "net", "post", "chant", "miss", "sub" }) do
	for _, c in ipairs(MS.cues(m, { spin = 2 })) do everyKey[c[1]] = true end
end
for _, c in ipairs(MS.cues("win", { big = true })) do everyKey[c[1]] = true end
for _, info in ipairs({ { mine = true }, { mine = false }, { post = true } }) do
	for _, c in ipairs(MS.cues(info.post and "save" or "goal", info)) do everyKey[c[1]] = true end
end
everyKey.crowd_loop = true
-- PC's 21 Dec sounds: the quiet beds (sounds.bed, not cues) and the second goal roar (picked at random; pinned above)
everyKey.warmup, everyKey.crowd_murmur, everyKey.crowd_cheer2 = true, true, true
everyKey.party_campeones = true -- played by the trophy party itself (StickerBook screens.trophyParty), not a match cue
local n = 0
for k in pairs(everyKey) do
	n += 1
	-- away_chant has no fixed id: it plays the away club's own tune (picked when the match starts)
	ok((MS.SOUNDS[k] ~= nil or k == "away_chant") and MS.VOLUMES[k], "SOUNDS/VOLUMES have " .. k)
end
local inTable = 0
for k, id in pairs(MS.SOUNDS) do
	inTable += 1
	ok(everyKey[k], "sound " .. k .. " is used by some moment")
	ok(id == "" or string.find(id, "^rbxassetid://%d+$"), k .. " id is \"\" or an rbxassetid")
end
ok(n == inTable + 1 and inTable >= 22, "every sound + the away chant, all used: " .. n .. "/" .. inTable)
-- a substitution: the stadium announcer (cut from the who-are-ya recording, 21 Dec), not on FAST or SKIP
ok(keys(MS.cues("sub")) == "sub_announce", "a sub = the announcer")
ok(#MS.cues("sub", { fast = true }) == 0 and #MS.cues("sub", { skipping = true }) == 0, "no announcer on FAST or SKIP")
-- the UK recordings (branch looks-crests)
ok(MS.SOUNDS.crowd_chant == "rbxassetid://99139892594217", "chant = St Mary's When the Saints")
ok(MS.SOUNDS.crowd_cheer == "rbxassetid://117061136188916" and MS.SOUNDS.crowd_ooh == "rbxassetid://107351855816718"
	and MS.SOUNDS.crowd_miss == "rbxassetid://127568510437194" and MS.SOUNDS.crowd_final_roar == "rbxassetid://119930519264607", "UK goal / ooh / miss / final roar ids")
print(string.format("PASS cue table: goal yours/theirs, save/miss/post, booking, kick off, half/full time, coin, choice, MOTM, win, 3D kick/net/post; FAST no ooh; SKIP none (%d checks)", checks))

------------------------------------------------------------
-- PART 2: the player
------------------------------------------------------------
-- "" ids: everything asked for, nothing made, nothing errors
-- the ids are uploaded now: blank them (and the chant tunes) to check "" stays silent
local savedIds, savedChants = table.clone(MS.SOUNDS), table.clone(MS.CHANTS)
for k in pairs(MS.SOUNDS) do MS.SOUNDS[k] = "" end
for i in ipairs(MS.CHANTS) do MS.CHANTS[i] = "" end
local savedLoops = MS.CROWD_LOOPS
MS.CROWD_LOOPS = {} -- the PC's three crowds (21 Dec): each match picks one; blank here too
local screen = newInst("Frame")
local before = #made
local p = MS.new(screen, { tween = Tween, delay = delay })
for _, m in ipairs({ "kickoff", "goal", "save", "booking", "coin", "choice", "halftime", "fulltime", "motm", "kick", "net", "post" }) do
	p.cue(m, { mine = true, spin = 2, post = true })
end
p.crowd("flat")
p.crowd("3D")
p.crowd(nil)
runDelayed()
ok(#made == before, "\"\" ids: no Sound or Folder made (" .. (#made - before) .. ")")
ok(#p.played == 0 and #p.cued == 12, "\"\" ids: 12 moments asked for, none played")

-- ids filled in
for k in pairs(MS.SOUNDS) do MS.SOUNDS[k] = "rbxassetid://" .. k end
MS.CROWD_LOOPS = savedLoops
local function soundsMade(from)
	local list = {}
	for i = from + 1, #made do
		if made[i].ClassName == "Sound" then list[#list + 1] = made[i] end
	end
	return list
end
before = #made
p = MS.new(screen, { tween = Tween, delay = delay })
p.cue("goal", { mine = true })
local s = soundsMade(before)
ok(#s == 1 and s[1].SoundId == "rbxassetid://crowd_cheer" and s[1].playing, "your goal plays the cheer")
ok(math.abs(s[1].Volume - MS.VOLUMES.crowd_cheer) < 1e-9, "cheer at its volume")
ok(s[1].Parent and s[1].Parent.Name == "MatchSounds" and s[1].Parent.Parent == screen, "in a MatchSounds folder on the screen")
s[1].onEnded()
ok(s[1].dead, "a finished one-shot is tidied away")
local d = runDelayed()
s = soundsMade(before)
ok(#d == 1 and d[1].secs == MS.CHANT_AFTER_GOAL and #s == 2 and s[2].SoundId == "rbxassetid://crowd_chant", "then the fans sing")
s[2]:Stop()
before = #made
p.cue("goal", { mine = false })
s = soundsMade(before)
ok(#s == 1 and s[1].SoundId == "rbxassetid://crowd_groan", "their goal: the groan at once")
d = runDelayed()
s = soundsMade(before)
-- the away chant is also queued, but plays only when the away club has a tune (none here)
ok(#d == 2 and #s == 2 and s[2].SoundId == "rbxassetid://crowd_cheer", "then the away cheer")
ok(math.abs(s[2].Volume - MS.VOLUMES.crowd_cheer * MS.AWAY_CHEER) < 1e-9, "away cheer quieter than yours")
before = #made
p.cue("booking")
ok(#soundsMade(before) == 1 and soundsMade(before)[1].SoundId == "rbxassetid://whistle_short", "booking: whistle first")
d = runDelayed()
ok(d[1].secs == MS.CARD_AFTER and soundsMade(before)[2].SoundId == "rbxassetid://card", "then the card sting")
before = #made
p.cue("coin", { spin = 2 })
ok(#soundsMade(before) == 0 and delayed[1].secs == 2 - MS.COIN_LAND, "coin waits so it lands with the coin")
runDelayed()
ok(soundsMade(before)[1].SoundId == "rbxassetid://coin", "coin played")
for _, m in ipairs({ "choice", "halftime", "fulltime", "kickoff", "motm", "save" }) do
	before = #made
	p.cue(m)
	local want = ({ choice = "choice", halftime = "whistle_half", fulltime = "whistle_full", kickoff = "whistle_kickoff",
		motm = "crowd_applause", save = "crowd_ooh" })[m]
	ok(#soundsMade(before) == 1 and soundsMade(before)[1].SoundId == "rbxassetid://" .. want, m .. " plays " .. want)
end
before = #made
p.cue("save", { fast = true })
ok(#soundsMade(before) == 0, "FAST save: nothing")
p.cue("goal", { mine = true, skipping = true })
ok(#soundsMade(before) == 0, "SKIP goal: nothing")
-- one id left "" while the rest are filled: just that one is skipped
MS.SOUNDS.card = ""
before = #made
p.cue("booking")
runDelayed()
ok(#soundsMade(before) == 1 and soundsMade(before)[1].SoundId == "rbxassetid://whistle_short", "\"\" card id skipped, whistle still plays")
MS.SOUNDS.card = "rbxassetid://card"

-- the crowd bed
before = #made
p.crowd("flat")
local loop = soundsMade(before)[1]
local crowdIds = { ["rbxassetid://crowd_loop"] = true }
for _, id in ipairs(MS.CROWD_LOOPS or {}) do crowdIds[id] = true end -- one of the three crowds (PC, 21 Dec)
ok(loop and loop.Looped and loop.playing and crowdIds[loop.SoundId], "crowd loop starts, looped")
local flatVol = loop.Volume
ok(math.abs(flatVol - MS.CROWD.flat * MS.VOLUMES.crowd_loop) < 1e-9, "flat level")
p.crowd("flat")
ok(#soundsMade(before) == 1, "same mode again: nothing new")
p.crowd("3D")
ok(loop.Volume > flatVol and #soundsMade(before) == 1, "3D louder, same loop")
p.crowd("flat")
ok(math.abs(loop.Volume - flatVol) < 1e-9, "back to flat")
p.crowd(nil)
ok(loop.Volume == 0 and tweens[#tweens].secs == MS.CROWD_FADE and loop.playing, "full time: fades over CROWD_FADE")
runDelayed()
ok(not loop.playing and loop.dead, "then stops")
before = #made
p.crowd("3D", 0)
local loop2 = soundsMade(before)[1]
p.crowd(nil, 0.5)
ok(tweens[#tweens].secs == 0.5, "SKIP fades quickly")
runDelayed()
ok(loop2.dead, "SKIP: loop gone")

-- master volume
MS.VOLUME = 0.5
before = #made
p.cue("choice")
ok(math.abs(soundsMade(before)[1].Volume - MS.VOLUMES.choice * 0.5) < 1e-9, "master VOLUME scales")
MS.VOLUME = 0
before = #made
p.cue("goal", { mine = true })
p.crowd("3D")
p.cue("booking")
runDelayed()
ok(#soundsMade(before) == 0, "VOLUME 0 = silence")
MS.VOLUME = 1

-- stop (leaving the screen)
before = #made
local q = MS.new(screen, { tween = Tween, delay = delay })
q.crowd("flat")
q.cue("goal", { mine = false })
q.stop()
runDelayed()
local after = soundsMade(before)
ok(#after == 2 and crowdIds[after[1].SoundId] and after[2].SoundId == "rbxassetid://crowd_groan",
	"stopped: loop + groan only, the delayed away cheer doesn't play (" .. #after .. ")")
ok(after[1].dead, "stopped: crowd loop gone")
q.crowd("flat")
ok(#soundsMade(before) == 2, "stopped: crowd doesn't come back")
print(string.format("PASS player: \"\" ids skipped (nothing made), filled ids play with volumes and timing, crowd flat < 3D, fades, VOLUME 0, stop (%d checks)", checks))

------------------------------------------------------------
-- PART 3: where the match screen and the 3D view call them
------------------------------------------------------------
local book = io.open("StickerBook.lua"):read("*a")
local match = assert(book:match("screens%.MATCH = function%(result%)(.-)\n%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-\n"), "match screen found")
local function after(anchor, call, within)
	local i = string.find(match, anchor, 1, true)
	ok(i, "anchor " .. anchor)
	local j = string.find(match, call, i, true)
	ok(j and j - i < (within or 400), call .. " just after " .. anchor)
end
after('local function showGoal(ev, minute)', 'sounds.on("goal", { mine = mine })', 1800)
after('"Kick off!", nil, THEME.accent)', 'sounds.on("kickoff")', 200)
after('if ev.kind == "halftime" then', 'sounds.on("halftime")', 400)
after('if ev.kind == "halftime" then', 'sounds.on("kickoff")', 2000)
after('pop, wasClosed = cardPopup(ev, secs)', 'sounds.on("booking")', 80)
after('local spin = MATCH_PACE.coinSpin * quick', 'sounds.on("coin", { spin = calm and 0 or spin })', 80)
after('local function yourChoice(info)', 'sounds.on("choice")', 7000)
after('clockT.Text = result.shootout and "PENS" or "FULL TIME"', 'sounds.on("fulltime")', 200)
after('clockT.Text = result.shootout and "PENS" or "FULL TIME"', '"motm" or "applause"', 1900)
after('local saved = ev.kind == "save"', 'sounds.on(saved and "save" or "miss"', 1200)
after('skipping = true', 'sounds.crowd(nil, 0.5)', 80)
ok(not string.find(book, "playSound", 1, true), "the old silent playSound is gone")
ok(string.find(match, 'soundIds.play = MatchSnd.mod and function(name)', 1, true), "3D view routed through MatchSounds")
local md = io.open("MatchDay.lua"):read("*a")
ok(string.find(md, 'if type(soundIds.play)=="function" then pcall(soundIds.play,name) return end', 1, true), "MatchDay hook")
local _, kicks = string.gsub(md, 'sound%("kick"%)', "")
local _, nets = string.gsub(md, 'sound%("net"%)', "")
local _, posts = string.gsub(md, 'sound%("post"%)', "")
-- 9 kicks: the pass for an offside, a header in open play (27 Dec), a defender hoofing it clear, the pass for the shot (22 Dec), shot, your shot, your save, the keeper's long ball and a corner/free kick delivery (21 Dec)
ok(kicks == 9 and nets == 3 and posts == 3, string.format("MatchDay: kick in shot/kick/save/keeper long ball/hoof/set piece (%d), net on 3 goals (%d), post 3 (%d)", kicks, nets, posts))
print(string.format("PASS wiring: match screen calls goal/kick off/half time/second half/booking/coin/choice/full time/MOTM/save-miss/SKIP; MatchDay kick/net/post (%d checks)", checks))

------------------------------------------------------------
-- PART 4: the match view fixes (branch match-view; source checks, like part 3)
------------------------------------------------------------
local function has(text, s, m) ok(string.find(text, s, 1, true), m or s) end
-- MatchDay: smooth men drawn in the one live loop (no tweens per man), card men with a switch, a camera that
-- can see the scorer, subs and stand-ins
has(md, "MatchDay.CARD_MEN=\"auto\"", "CARD_MEN switch at the top, auto (plain men on phones)")
has(md, "MatchDay.SMOOTH={", "SMOOTH numbers at the top")
has(md, "MatchDay.CELEB_CAM={", "CELEB_CAM numbers at the top")
local _, loops = string.gsub(md, "RenderStepped:Connect", "")
ok(loops == 1, "one RenderStepped loop for the live play (" .. loops .. ")")
ok(not string.find(md, "TweenService", 1, true), "no tweens in MatchDay (nothing to pile up)")
has(md, "drawn=shown:Lerp(p,1-math.exp(-SM.follow*dt))", "live men ease towards where the play puts them")
has(md, "local go=math.min(step/strideLength(a,gaitAt(a.speed)),(MV.maxSteps+", "legs go by the ground he covers, not the clock (tests/matchmovement.lua measures it)")
has(md, "a.yaw+=a.turning*dt", "men turn smoothly") has(md, "math.clamp(off*rate,-MV.spin,MV.spin)", "and never in a flick")
has(md, "cardMen=not phone", "auto = plain men on a phone")
has(md, "if cardMen and kit and line~=\"BENCH\" then a.card=cardMan(a,kit,crest,shirtNumber) end", "card men for the 22 and the ref")
has(md, "if a.card then poseCard(a,cf,celebrate,swing,dive) else posePlain", "card men posed on joints")
has(md, "a.rig:PivotTo(cf*lean)", "plain men: one PivotTo for the rigid parts")
has(md, "local camPos,toCam,near=celebCam(spot,d,scorer)", "celebration camera picks a clear side")
has(book, "THEME.markPitch(pitch, PW, PH, areaY)", "pick team: a mown pitch with its lines")
has(book, "screens.handCard(\"Fixture\"", "friendlies: a card for every club")
has(book, "key = \"EASY\"", "friendlies: easy, even or hard")
has(book, "screens.placeChip(panel,i,h,size-1)", "league: who goes up and down is coloured")
has(book, "\"WaitingSlot\"", "an empty sticker book shows five places waiting")
has(book, "if p:GetAttribute(\"BackRow\") then", "phones: the back rows' rounded shapes go")
has(book, "local clear = bug.x + bug.w + 8", "a phone's GOAL! banner sits right of the score box, not over it")
has(md, "local focus=(here*j.body).Position+V(0,.4,0)", "celebration camera aims at him every frame")
has(md, "if clearTo(focus,camGoal,near,scorer)<.999 then camGoal=celebCam(spot,d,scorer,near) end", "re-checks the view")
has(md, "if not scorer then scorer=standIn(d) end", "a stand-in when the scorer has no 3D man")
has(md, "function scene.sub(side,off,on,look)", "scene.sub renames the man coming off")
has(md, "for _,s in ipairs(type(result.subs3D)==\"table\" and result.subs3D or {}) do", "subs made before the 3D view are replayed")
-- StickerBook: subs reach the 3D view, phones get plain men, the flat view's goal card
local _, phones = string.gsub(match, "{ pad, midY, sceneW, midH, phone = PHONE }", "")
ok(phones == 3, "all three MatchDay.start calls say if it's a phone (" .. phones .. ")")
after("local function swapDot(side, off, on)", "pcall(scene.sub, side, off, on, look)", 900)
after("local function regroup(r)", "r.subs3D = dots.subs3D", 80)
after('sounds.on("goal", { mine = mine })', "if not in3D() and not ev.celebPopped then", 600)
after('sounds.on("goal", { mine = mine })', 'panel.Name = "FlatGoalCard"', 1800)
after('panel.Name = "FlatGoalCard"', "local entry = ev.who and screens.matchStrip(findSticker(ev.who, ev.side), ev.side)", 1600)
after('panel.Name = "FlatGoalCard"', "pcall(makeCard, entry, false, UDim2.fromOffset(cardW, cardH))", 2000)
after('panel.Name = "FlatGoalCard"', '{ "GOAL!", 0.46,', 2600)
after('panel.Name = "FlatGoalCard"', 'string.format("%d - %d", score.home, score.away)', 3000)
after("if not in3D() and not ev.celebPopped then", "local calm = GuiService.ReducedMotionEnabled", 100)
after('panel.Name = "FlatGoalCard"', "panel.Activated:Connect", 4000)
after("panel.Activated:Connect", "local secs = speed == MATCH_PACE.FAST and 1.2 or 2.5", 600)
after("local secs = speed == MATCH_PACE.FAST and 1.2 or 2.5", "while not done and not skipping and content.Parent and os.clock() - shownAt < secs do", 200)
local card = match:match('panel.Name = "FlatGoalCard"(.-)panel:Destroy%(%)')
ok(card and not string.find(card, "Flash", 1, true) and not string.find(card, "RepeatCount", 1, true), "goal card: no flashing")
after("if in3D() and scene.celebrate and not result.watch then", "pcall(scene.celebrate, ev, pick, speed == MATCH_PACE.FAST, speed.celebrate)", 300) -- both sides celebrate (21 Dec)
print(string.format("PASS match view: smooth men, card men switch, celebration camera, subs in 3D, flat goal card (%d checks)", checks))
------------------------------------------------------------
-- PART 5: match fixes (branch match-4g; source checks, like parts 3 and 4)
------------------------------------------------------------
-- 1. a quick choice / your shot / your save freezes the clock AND the play until you pick (8 s on NORMAL)
has(book, "choice = 14,", "NORMAL: 14 s to pick a quick choice (24 Dec: 8 s was too quick to read three cards)")
has(book, "choice = 25 })", "a new player's first match: 25 s")
has(book, "choice = 4,", "FAST: 4 s to pick a quick choice")
after("local function movePlayers(dt)", "if dots.frozen then", 60)
after("mclock.stop() -- the game waits for you: so does the clock", "dots.frozen = true", 200)
after("so does the play: the flat dots", "if scene and scene.hold then pcall(scene.hold, true) end", 160)
after("so does the play: the flat dots", "aim = yourChoice(p)", 480)
local _, thaws = string.gsub(match, "dots%.frozen = false\r?\n%s*if scene and scene%.hold then pcall%(scene%.hold, false%) end\r?\n%s*mclock%.go%(%)", "")
ok(thaws == 2, "the play starts again with the clock, after the result and if the match was finished (" .. thaws .. ")")
has(md, "function scene.hold(on)", "MatchDay: scene.hold")
has(md, "if busy>0 or not live.on or live.held or", "MatchDay: the live play stands still while held")
-- 2. the celebration close-up is a picture-in-picture window; the main camera stays on the match
has(md, 'pipBox.Name="CelebrationPiP"', "celebration window")
has(md, "pipCam.CFrame=CFrame.lookAt(camPos,focus)", "the close-up camera is the window's own")
has(md, "camera(spot,false,true)", "the main camera stays on the TV angle")
has(md, "if pipBox then pipBox:Destroy() end", "the window goes after the celebration")
local celeb = md:match("function scene%.celebrate(.-)\n\tfunction scene%.sub")
ok(celeb and not string.find(celeb, "TweenService", 1, true) and not string.find(celeb, "Flash", 1, true), "celebration window: no tweens, no flashing")
-- 3. no goal replays in the 3D view
ok(not string.find(book, "\"REPLAY GOAL", 1, true), "no REPLAY GOAL button (only a comment saying so)")
ok(not string.find(book, "speed.replay", 1, true) and not string.find(book, "replay = true", 1, true), "no replay after a goal")
ok(not string.find(match, "scene.shot(ev, false, true)", 1, true) and not string.find(match, "scene.shot(lastGoal", 1, true), "scene.shot never asked for a replay")
-- 4. the referee never chases, carries or touches the ball
has(md, 'a.line~="BENCH" and a.line~="GK" and a.line~="REF" and a~=skip and (not side or a.side==side)', "the ref is never the chaser")
has(md, 'elseif a.line=="REF" then', "the ref has his own spot in live play and shots")
has(md, "target=toward(initial[i],pose(d*(14+GX),flank*16),MV.run*now)", "the ref keeps out of a shot")
print(string.format("PASS match fixes: choices freeze the play, celebration window, no replays, ref off the ball (%d checks)", checks))
print("ALL MATCH SOUNDS CHECKS PASS: " .. checks)
