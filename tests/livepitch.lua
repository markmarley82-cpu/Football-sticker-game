-- LIVE MATCH ON YOUR REAL PITCH (branch live-pitch): src/LivePitchServer.lua and src/LivePitch.lua's plain
-- helpers, with small Roblox stand-ins, plus source checks of the hooks in StickerServer, StickerBook and MatchDay.
-- Part 1: the client helpers (score, a minute's events, the LIVE sign words, MatchDay's result, which pitches
--         get built, where the pitch is).
-- Part 2: the server: who gets the match (near the ground, the player himself), only pitch events (no
--         commentary), the minute from his screen (clamped, never backwards, rate limited, nobody else's),
--         new events only in ticks, walking away and back, the stop minute, full time, the clock for a screen that
--         never reports, a match finished without a step, leaving, no ground = nothing.
-- Part 3: the hooks (source checks).
local checks = 0
local function ok(c, m)
	checks += 1
	if not c then
		error("FAIL: " .. m, 2)
	end
end

------------------------------------------------------------
-- Roblox stand-ins
------------------------------------------------------------
local vmt = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, vmt) end
vmt.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
vmt.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
vmt.__index = function(a, k) if k == "Magnitude" then return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z) end end
Vector3 = { new = v3, zero = v3() }
local cmt = {}
local function cf(p, yaw) return setmetatable({ p = p or v3(), yaw = yaw or 0 }, cmt) end
cmt.__mul = function(a, b) return cf(a.p + b.p, a.yaw + b.yaw) end -- enough for these checks (no positions turned)
CFrame = { new = function(x, y, z)
	if type(x) == "table" then return cf(x) end
	return cf(v3(x, y, z))
end, Angles = function(_, y, _) return cf(v3(), y) end }

local LivePitch = dofile("LivePitch.lua")
local LPS = dofile("LivePitchServer.lua")

------------------------------------------------------------
-- PART 1: the client helpers
------------------------------------------------------------
local evs = {
	{ kind = "save", minute = 4, side = "home", shooter = "A" },
	{ kind = "goal", minute = 12, side = "home", shooter = "A", who = "A" },
	{ kind = "goal", minute = 30, side = "away", shooter = "B", who = "B" },
	{ kind = "sub", minute = 40, side = "home", on = "C", off = "A" },
	{ kind = "halftime", minute = 45 },
	{ kind = "goal", minute = 70, side = "home", shooter = "C", who = "C" },
	{ kind = "miss", minute = 70, side = "away", shooter = "B" },
}
local h, a = LivePitch.score(evs, 11)
ok(h == 0 and a == 0, "no goals before 12'")
h, a = LivePitch.score(evs, 12)
ok(h == 1 and a == 0, "the goal counts in its own minute")
h, a = LivePitch.score(evs, 90)
ok(h == 2 and a == 1, "2-1 at full time")
ok(#LivePitch.eventsAt(evs, 70) == 2 and LivePitch.eventsAt(evs, 70)[1].kind == "goal", "a minute's events in order")
ok(#LivePitch.eventsAt(evs, 5) == 0, "a quiet minute")
local info = { home = "Wee Rovers", away = "Celtick" }
ok(LivePitch.signText(info, evs, 34, false) == "LIVE: WEE ROVERS v CELTICK 1-1 34'", "LIVE sign: " .. LivePitch.signText(info, evs, 34, false))
ok(LivePitch.signText(info, evs, 45, false):sub(1, 10) == "HALF TIME:", "half time on the sign")
ok(LivePitch.signText(info, {}, 45, false):sub(1, 5) == "LIVE:", "45' before the whistle is still LIVE")
ok(LivePitch.signText(info, evs, 90, true, { 3, 1 }) == "FULL TIME: WEE ROVERS v CELTICK 3-1", "full time uses the final score")
ok(LivePitch.signText(info, evs, 80, true, { 3, 1 }):sub(1, 5) == "LIVE:", "ended but the pitch is still catching up: LIVE")
ok(LivePitch.signText(info, {}, 0, false) == "LIVE: WEE ROVERS v CELTICK 0-0 0'", "kick off")
local r = LivePitch.result({ home = "X" })
ok(r.home == "X" and r.away == "AWAY" and r.weather == "SUN" and #r.homeXI == 0 and r.homeKit.shirt and r.awayKit.shirt, "MatchDay result with defaults")
ok(r.homeGoals == 0 and r.awayGoals == 0, "result starts 0-0")
local games = {
	[1] = { origin = v3(0, 0, -110), own = true },
	[2] = { origin = v3(220, 0, -110) },
	[3] = { origin = v3(-220, 0, -110) },
	[4] = { origin = v3(0, 0, 110) },
}
local from = v3(200, 0, -100)
local pick = LivePitch.pick(games, from, 2, nil)
ok(pick[2] and pick[1] == nil, "your own match isn't built while you're not watching it")
local n = 0
for _ in pairs(pick) do n += 1 end
ok(n == 2, "at most 2 built")
ok(pick[3] == nil or pick[4] == nil, "the nearest are built")
pick = LivePitch.pick(games, from, 1, 1)
ok(pick[1] and not pick[2], "watching your own: yours first (a phone builds only that)")
pick = LivePitch.pick(games, from, 1, nil)
ok(pick[2] and not pick[3], "a phone: only the nearest")
local w = LivePitch.worldFrame(v3(0, 0, 110), true)
ok(w.p.Z == 110 and math.abs(w.yaw - math.pi) < 1e-9, "south row: turned round")
w = LivePitch.worldFrame(v3(-220, 0, -110), false)
ok(w.p.X == -220 and w.yaw == 0, "north row: not turned")

------------------------------------------------------------
-- PART 2: the server
------------------------------------------------------------
local Players = { list = {} }
function Players:GetPlayers() return self.list end
local sent = {}
local handler
Instance = { new = function(class)
	ok(class == "RemoteEvent", "only a RemoteEvent is made")
	return { FireClient = function(_, p, pkt) table.insert(sent, { to = p, pkt = pkt }) end,
		OnServerEvent = { Connect = function(_, f) handler = f end } }
end }
local function person(id, pos)
	local root = { Position = pos }
	local p = { UserId = id, Parent = Players }
	p.Character = { FindFirstChild = function(_, name) return name == "HumanoidRootPart" and p.root or nil end }
	p.root = root
	table.insert(Players.list, p)
	return p
end
local GROUND = v3(0, 0, -110)
local owner = person(1, v3(5, 3, -60)) -- at his ground
local near = person(2, v3(40, 3, -20)) -- 100 studs away: watching
local far = person(3, v3(220, 3, -110)) -- next ground: not
local clock = 0
local ticker
local lives, finals = {}, {}
local hook = LPS.start({ Players = Players, remotes = {}, now = function() return clock end,
	every = function(secs, f) ok(secs == LPS.TICK, "ticks every TICK") ticker = f end,
	groundOf = function(p) if p == owner or p.UserId == 9 then return GROUND, p.UserId == 9 end return nil end,
	celebOf = function() return "knee-slide" end,
	ownCelebsOf = function() return { ["Big Tam"] = "backflip" } end,
	liveOf = function(p) return lives[p] end,
	finalOf = function(p) return finals[p] end })
ok(type(handler) == "function" and type(ticker) == "function", "remote and ticker hooked up")
local function to(p, t)
	local out = {}
	for _, s in ipairs(sent) do if s.to == p and (not t or s.pkt.t == t) then table.insert(out, s.pkt) end end
	return out
end
local function clear() sent = {} end
local function xi(name)
	local out = {}
	for i = 1, 11 do out[i] = { name = name .. i, line = i == 1 and "GK" or "MID", look = "", shirtNumber = i, ovr = 70, fit = 100, key = "K" .. i } end
	return out
end
local raw = {
	{ kind = "buildup", minute = 2, side = "home", text = "X wins it", who = "H5" },
	{ kind = "goal", minute = 3, side = "home", text = "GOAL!", who = "H9", shooter = "H9", passer = "H7", why = "because" },
	{ kind = "score", minute = 3, side = "home", text = "1-0" },
	{ kind = "save", minute = 4, side = "away", text = "Off the post and saved!", who = "A9", shooter = "A9", passer = "A8" },
	{ kind = "card", minute = 5, side = "away", text = "Booked", who = "A4" },
}
local live1 = {}
lives[owner] = live1
local out = { home = "Wee Rovers", away = "Celtick", weather = "RAIN", homeKit = { shirt = { 1, 2, 3 } }, awayKit = { shirt = { 4, 5, 6 } },
	homeCrest = { symbol = 1 }, awayCrest = "nope", topScorers = { H9 = true }, homeXI = xi("H"), awayXI = xi("A"), events = raw, minute = 5, homeGoals = 1, awayGoals = 0,
	notes = { "secret" }, stats = {} }
hook.step(owner, out, false, live1)
local s = to(near, "start")[1]
ok(s and s.id == 1, "a watcher near the ground gets the match")
ok(to(owner, "start")[1] ~= nil, "the player himself gets it (WATCH ON PITCH)")
ok(#to(far) == 0, "nobody at the next ground gets it")
ok(#s.events == 2 and s.events[1].kind == "goal" and s.events[2].kind == "save", "only pitch events (no build-up, score line, card)")
ok(s.events[1].shooter == "H9" and s.events[1].passer == "H7" and s.events[1].text == nil and s.events[1].why == nil, "events keep who, not the commentary")
ok(s.events[2].post == true and s.events[1].post == nil, "off the post is flagged")
ok(s.info.home == "Wee Rovers" and s.info.weather == "RAIN" and #s.info.homeXI == 11 and s.info.homeXI[1].line == "GK", "teams and weather")
ok(s.info.homeXI[1].ovr == nil and s.info.homeXI[1].key == nil and s.info.notes == nil and s.info.awayCrest == nil, "nothing more than the pitch needs")
ok(s.origin == GROUND and s.turn == false and s.celeb == "knee-slide" and s.his["Big Tam"] == "backflip", "where the pitch is, the celebrations")
ok(s.info.topScorers.H9 == true and LivePitch.result(s.info).topScorers.H9 == true, "his top scorers, for their red trail")
ok(s.minute == 0, "starts at the screen's minute (0: the screen hasn't kicked off)")
clear()
ticker()
ok(#sent == 0, "nothing new: nothing sent")
-- the screen reports
clock = 1
handler(owner, "minute", 3)
ticker()
local t = to(near, "tick")[1]
ok(t and t.minute == 3 and #t.events == 0, "the screen's minute reaches the watcher")
clear()
clock = 1.05
handler(owner, "minute", 4)
ticker()
ok(#sent == 0, "a second report within REPORT_GAP is ignored")
clock = 2
handler(owner, "minute", 9)
ticker()
ok(to(near, "tick")[1].minute == 5, "never past what the server has played")
clear()
clock = 3
handler(owner, "minute", 2)
ticker()
ok(#sent == 0, "never backwards")
handler(near, "minute", 1)
handler(far, "minute", 1)
handler(owner, "nonsense", 1)
handler(owner, "minute", "x")
clock = 4
handler(owner, "minute", 0 / 0)
ticker()
ok(#sent == 0, "other players, other kinds, rubbish: nothing")
-- walking away and back
near.root.Position = v3(300, 3, 300)
ticker()
ok(to(near, "stop")[1] ~= nil, "walked away: stop")
clear()
ticker()
ok(#to(near) == 0, "away: nothing more")
near.root.Position = v3(10, 3, -100)
ticker()
s = to(near, "start")[1]
ok(s and s.minute == 5 and #s.events == 2, "back: the whole match so far")
clear()
-- the next step: new events only
table.insert(raw, { kind = "sub", minute = 8, side = "home", text = "SUB", on = "S1", off = "H9" })
table.insert(raw, { kind = "miss", minute = 9, side = "home", text = "wide", who = "H10", shooter = "H10" })
out.minute = 10
out.pendingShot = { minute = 9, choice = "corner" }
hook.step(owner, out, false, live1)
t = to(near, "tick")[1]
ok(t and #t.events == 2 and t.events[1].kind == "sub" and t.events[1].on == "S1" and t.events[2].kind == "miss", "a tick carries only the new events")
ok(t.stopAt == 9, "the stop minute (his next shot / save / choice)")
clear()
clock = 5
handler(owner, "minute", 9)
ticker()
ok(to(near, "tick")[1].minute == 9, "minute 9")
-- full time
clear()
out.minute = 90
out.pendingShot = nil
out.homeGoals, out.awayGoals = 2, 1
lives[owner] = nil
hook.step(owner, out, true, live1)
local e = to(near, "end")[1]
ok(e and e.final[1] == 2 and e.final[2] == 1, "full time: the final score")
ok(e.minute == 9, "his screen still has minutes to show: the pitch waits for it")
clear()
clock = 6
handler(owner, "minute", 60)
ticker()
ok(to(near, "end")[1].minute == 60, "after full time on the server, the screen carries on reporting")
clear()
clock = 12 -- no reports for 6 s
ticker()
ok(to(near, "end")[1].minute == 63, "his screen stopped: the pitch catches up 3 a tick")
for _ = 1, 20 do ticker() end
ok(hook.matches[owner].shown == 90, "caught up to 90")
clear()
clock = 80
ticker()
ok(to(near, "stop")[1] and to(owner, "stop")[1] and hook.matches[owner] == nil, "a minute after full time: everyone's pitch stops")
-- a screen that never reports: the server's clock
clear()
clock = 100
local live2 = {}
lives[owner] = live2
hook.step(owner, { home = "A", away = "B", events = {}, minute = 5, homeXI = {}, awayXI = {} }, false, live2)
ok(to(near, "start")[1].minute == 0, "a new match starts at 0")
clock = 100 + LPS.FALLBACK_MINUTE * 2 + 0.01
ticker()
ticker()
ok(hook.matches[owner].shown == 2, "no reports: a minute each FALLBACK_MINUTE (" .. hook.matches[owner].shown .. ")")
clock = 200
for _ = 1, 10 do ticker() end
ok(hook.matches[owner].shown == 5, "but never past what's played")
-- finished without a step (left at half time, the 240 s rule)
clear()
lives[owner] = nil
finals[owner] = { 0, 3 }
ticker()
e = to(near, "end")[1]
ok(e and e.final[2] == 3, "finished elsewhere: full time with the saved result")
-- a new match replaces the old one at once
clear()
local live3 = {}
lives[owner] = live3
hook.step(owner, { home = "A", away = "C", events = {}, minute = 5, homeXI = {}, awayXI = {} }, false, live3)
ok(to(near, "start")[1] and to(near, "start")[1].info.away == "C", "a new match: a fresh start")
-- leaving
clear()
owner.Parent = nil
ticker()
ok(to(near, "stop")[1] and hook.matches[owner] == nil, "he left: stop")
-- no ground: nothing
clear()
local nobody = person(7, v3(0, 3, -110))
hook.step(nobody, { events = {}, minute = 5 }, false, {})
ok(#sent == 0 and hook.matches[nobody] == nil, "no ground: nothing sent")
-- a south-row ground is turned
local south = person(9, v3(0, 3, -110))
hook.step(south, { home = "S", away = "T", events = {}, minute = 5 }, false, {})
s = to(south, "start")[1]
ok(s and s.turn == true, "south row: turn sent")
hook.step(south, nil, false, {})
ok(true, "a missing payload doesn't error")

------------------------------------------------------------
-- PART 3: the hooks (source checks)
------------------------------------------------------------
local server = io.open("StickerServer.lua"):read("*a")
local book = io.open("StickerBook.lua"):read("*a")
local md = io.open("MatchDay.lua"):read("*a")
local client = io.open("LivePitch.lua"):read("*a")
local function count(s, pat)
	local n = 0
	for _ in s:gmatch(pat) do n += 1 end
	return n
end
ok(count(server, "LivePitchHook and live%.interactive then pcall%(LivePitchHook%.step, player, out, true, live%)") == 1, "full time hook in respond")
ok(count(server, "LivePitchHook and live%.interactive then pcall%(LivePitchHook%.step, player, out, false, live%)") == 1, "step hook in respond")
ok(server:find('FindFirstChild%("LivePitchServer"%)') ~= nil and server:find("if not module then return end") ~= nil, "missing module = off")
ok(server:find("\n%s*LivePitchHook = require%(module%)%.start%(") ~= nil, "started with a ctx, kept in a global")
ok(server:find("\nlocal LivePitchHook") == nil, "no new top-level local in StickerServer")
ok(book:find('screens%.livePitch then pcall%(screens%.livePitch%.minute, minute, result%.challenge == true%)') ~= nil, "the match screen reports each minute")
ok(book:find('WaitForChild%("LivePitch", 10%)') ~= nil and book:find("screens%.livePitch = h") ~= nil, "StickerBook starts the client")
ok(book:find("\nlocal LivePitch") == nil and book:find("\nlocal LP") == nil, "no new top-level local in StickerBook")
ok(md:find("local world=layout%.world or nil") ~= nil, "MatchDay world mode")
ok(md:find("if world then cf=world%*cf end") ~= nil, "men drawn on the real pitch")
ok(md:find("real%.CFrame=world%*x") ~= nil, "the ball drawn on the real pitch")
ok(md:find("if world then stadium=Instance%.new%(\"Model\"%) else") ~= nil, "no second stadium on the real pitch")
ok(md:find("if kit and not simple then") ~= nil and md:find("ipairs%(simple and {} or {%-1,1}%)") ~= nil, "phones: no kit prints, no bench")
ok(md:find("if hz then") ~= nil, "phones: capped update rate")
ok(md:find("function scene%.ball%(%)") ~= nil, "the stand camera can follow the ball")
ok(client:find("MatchDay%.start, folder") ~= nil and client:find("world = g%.W") ~= nil, "the client uses MatchDay's own play")
ok(client:find("Sounds%.cues%(") ~= nil and client:find("InverseTapered") ~= nil, "crowd and whistles: MatchSounds as 3D sounds")
ok(client:find("WATCH ON PITCH") ~= nil and client:find("BACK TO MATCH") ~= nil, "WATCH ON PITCH and back")
ok(client:find("Heartbeat") == nil, "one loop per match (MatchDay's), no extra per-frame loop for the men")

-- RED CARDS: the man goes from the real pitch too (yellows aren't sent)
local red = LPS.slimEvent({ kind = "card", card = "red", minute = 30, side = "away", who = "X" })
ok(red and red.who == "X" and red.side == "away" and LPS.slimEvent({ kind = "card", card = "yellow", minute = 30, side = "away", who = "X" }) == nil, "only reds are sent to the pitch")
ok(LPS.slimEvent({ kind = "pens", minute = 120 }) ~= nil and client:find("scene%.sendOff") ~= nil, "the whistles of extra time, and he's taken off")

-- TICKETS: the two views and the score box's clock (the server half is in tests/duel.lua)
local eye, aim = LivePitch.seatView("TV", v3(40, 0, 10))
ok(eye.Y == LivePitch.CAMERA.height and eye.Z == LivePitch.CAMERA.back and eye.X > 0 and aim.X > 0, "TV follows the ball")
eye, aim = LivePitch.seatView("STAND", v3(40, 0, 10))
ok(eye.X == LivePitch.SEAT.x and eye.Z < -32 and aim.X > 0, "STAND: his own seat, turning to the ball")
ok(LivePitch.seatClock(44, false, "half") == "HALF TIME" and LivePitch.seatClock(90, true) == "FT" and LivePitch.seatClock(12, false, "choice") == "12'  CHOOSING...", "the clock's words")
ok(book:find('"TicketOffer"') ~= nil and book:find('"WatchMatch"') ~= nil, "the invitation, and the card on MORE GAMES")

print(string.format("livepitch: %d checks passed", checks))
