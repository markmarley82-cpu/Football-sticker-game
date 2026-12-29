-- Football Sticker Game: Competitions (server cups and the weekly Champions League)
-- This is a ModuleScript. It goes in ServerScriptService and MUST be named
-- Competitions. StickerServer starts it with Comp.start(ctx) (see the bottom of
-- StickerServer for what ctx holds). If it's missing the game still runs.
--
-- SERVER CUP: players on the same server sign up (90 s), the server fills the
-- draw to 4 or 8 with wee league clubs and plays a round every 45 s. The final is
-- announced 30 s ahead and played at League Arch; everyone can watch it.
-- YOUR OWN TIES ARE YOURS TO PLAY (Mark, 28 Dec: "Aye, start with the Server Cup"): when a round starts, each player still in is asked
-- PLAY! or PLAY IT FOR ME. Two who both say PLAY play each other (DuelServer); one plays the computer, which runs the other team;
-- nobody = worked out at once, as before. The next round waits for the ties being played.
-- CHAMPIONS LEAGUE: SEASON FIXTURES (league and cup, from the SEASON screen or PLAY NEXT
-- FIXTURE) earn weekly points (3 a win, 1 a draw, 10 fixtures a day counted). Friendlies picked
-- from PLAY MATCH and challenges earn none (StickerServer fullTime decides). Each Monday last week's top 8 (or top 4)
-- go into a knockout, one tie per round, played by whichever player plays it first: live, with his own shots, saves and
-- choices (Mark, 28 Dec: "Aye go"), against the other club run by the computer, or against him if he's on this server and says PLAY!
-- Whoever starts it has the tie to himself (claimTie), and leaving half way doesn't get him another go.
-- Fair play: nothing bought helps. Prizes are coins, packs and trophies.

local Comp = {}

------------------------------------------------------------
-- NUMBERS
------------------------------------------------------------
Comp.SIGNUP_SECONDS = 90     -- server cup sign-ups stay open this long
Comp.ROUND_GAP = 45          -- seconds between rounds
Comp.FIRST_ROUND_WAIT = 8    -- after sign-ups close, the first round
Comp.FINAL_WARNING = 30      -- the final is announced this long before kick-off
Comp.FINAL_SHOW_SECONDS = 100 -- League Arch's display runs the final over this long, then FULL TIME
Comp.TIE_ASK = 45            -- your tie's card waits this long for PLAY! or PLAY IT FOR ME
Comp.TIE_HOLD = 180          -- ...and this long for you to finish what you're doing before it's shown at all
Comp.TIE_MAX = 720           -- a tie still being played after this is finished by the computer
Comp.FINAL_SETTLE = 20       -- a final that was played live: the players' screens show the end of it before the prizes
Comp.CUP_KEEP = 300          -- a finished cup stays on the CUPS screen this long
Comp.CUP_GAP = 600           -- a new Server Cup only this long after the last one finished (two accounts could
                             -- otherwise farm a cup's coins and pack every ~2.5 minutes; exploit fix, 20 Dec)
Comp.MIN_HUMANS, Comp.MAX_HUMANS = 2, 8
Comp.CUP_ENTRY_COINS = 30    -- everyone who entered
Comp.CUP_RUNNER_UP_COINS = 100 -- on top of the entry coins
Comp.CUP_WIN_COINS, Comp.CUP_WIN_PACKS = 300, 1 -- on top of the entry coins, plus a trophy
-- CLASSIC PACK prizes (Mark, 21 Dec: "you win the weekly cup or the weekly league, you'll get a pack"): the
-- Champions League winner gets one, and a Server Cup winner gets one, but only for his FIRST Server Cup win
-- of the week (cl.classicCup = that week), so two accounts can't farm cups every 10 minutes for them.
Comp.CUP_WIN_CLASSIC, Comp.CL_WIN_CLASSIC = 1, 1

Comp.CL_WIN, Comp.CL_DRAW = 3, 1 -- weekly points
Comp.CL_DAILY_CAP = 10       -- matches a day that count (so it isn't just hours played)
-- prize by how far you got (not added together); the winner also gets packs and a trophy
Comp.CL_PRIZES = { QF = 50, SF = 100, F = 200, W = 500 }
Comp.CL_WIN_PACKS = 2
Comp.CL_PLAY_COOLDOWN = 10
Comp.CL_CLAIM = 1500         -- a tie somebody has started is his for this long (after that his server must have crashed)
Comp.CL_RENEW = 300          -- ...and while it's still being played here that starts again this often
-- day of the UTC week (0 = Monday) when a round's unplayed ties are simulated by the
-- server: quarter finals on Wednesday, semis on Friday, the final on Sunday
local SIM_DAY = { [4] = 2, [2] = 4, [1] = 6 } -- by number of ties in the round

-- DataStores
Comp.POINTS_STORE = "CLPoints_v4"   -- OrderedDataStore, scope "w<week>", key "<UserId>" = points
Comp.TEAMS_STORE = "CLTeams_v4"     -- DataStore, key "u<UserId>" = saved team snapshot
Comp.MAIN_STORE = "Competitions_v4" -- DataStore, key "cl_<week>" = draw + results, "prize_<UserId>" = prizes waiting

------------------------------------------------------------
-- PURE HELPERS (no Roblox needed: the offline tests use these)
------------------------------------------------------------
local WEEK_START = 4 * 86400 -- 5 Jan 1970 was a Monday
function Comp.weekOf(t) return math.floor((t - WEEK_START) / 604800) end
function Comp.dayOf(t) return math.floor(((t - WEEK_START) % 604800) / 86400) end -- 0 Mon .. 6 Sun

-- A knockout for n = 4 or 8 slots. ties in play order: round 1 pairs the slots
-- (1v2, 3v4 ...), later ties take the winners of two earlier ties.
function Comp.bracket(n)
	local ties, prev = {}, {}
	for i = 1, n / 2 do
		table.insert(ties, { round = 1, a = 2 * i - 1, b = 2 * i })
		prev[i] = #ties
	end
	local round = 1
	while #prev > 1 do
		round += 1
		local nxt = {}
		for i = 1, #prev, 2 do
			table.insert(ties, { round = round, from = { prev[i], prev[i + 1] } })
			table.insert(nxt, #ties)
		end
		prev = nxt
	end
	for _, t in ipairs(ties) do
		t.size = math.floor(2 ^ (round - t.round) + 0.5) -- ties in this round: 4, 2 or 1
	end
	return ties, round
end
-- seeds into bracket slots so 1 and 2 can only meet in the final
Comp.SEED_SLOTS = { [8] = { 1, 8, 4, 5, 2, 7, 3, 6 }, [4] = { 1, 4, 2, 3 } }

function Comp.roundName(size)
	return size == 4 and "QUARTER FINALS" or size == 2 and "SEMI FINALS" or "FINAL"
end

-- which slots play in tie i (nil while an earlier tie isn't decided). res[i] = { win = "a"/"b", ... }
function Comp.sides(ties, res, i)
	local t = ties[i]
	if t.a then return t.a, t.b end
	local function winner(j)
		local r = res[j]
		if not r then return nil end
		local a, b = Comp.sides(ties, res, j)
		return r.win == "a" and a or b
	end
	return winner(t.from[1]), winner(t.from[2])
end

-- a penalty shoot-out: five each, then sudden death
function Comp.penalties(rand)
	rand = rand or math.random
	local a, b = 0, 0
	for _ = 1, 5 do
		if rand() < 0.75 then a += 1 end
		if rand() < 0.75 then b += 1 end
	end
	while a == b do
		if rand() < 0.75 then a += 1 end
		if rand() < 0.75 then b += 1 end
	end
	return a, b
end

-- the result of a tie from a match: { ag, bg, pa, pb, win }
function Comp.tieResult(ag, bg)
	local res = { ag = ag, bg = bg }
	if ag == bg then
		res.pa, res.pb = Comp.penalties()
		res.win = res.pa > res.pb and "a" or "b"
	else
		res.win = ag > bg and "a" or "b"
	end
	return res
end

-- ...from a match somebody played (extra time and penalties already in it). flip: b was the match's home side
function Comp.playedResult(r, flip)
	local ag, bg = r.homeGoals, r.awayGoals
	if flip then ag, bg = bg, ag end
	if ag ~= bg or not (r.pens and r.pens.won) then return Comp.tieResult(ag, bg) end
	local n = { home = 0, away = 0 }
	for side in pairs(n) do for _, k in ipairs(r.pens[side]) do if k then n[side] += 1 end end end
	local a = flip and "away" or "home"
	return { ag = ag, bg = bg, pa = n[a], pb = n[flip and "home" or "away"], win = r.pens.won == a and "a" or "b" }
end

function Comp.scoreText(res)
	if not res then return "" end
	local s = res.ag .. " - " .. res.bg
	if res.pa then s ..= string.format(" (%d-%d pens)", res.pa, res.pb) end
	if res.by == "walkover" then s = "walkover" end
	return s
end

-- weekly points: count one match (goals for / against). Returns points earned (0 once
-- the day's cap is reached) and whether it counted. cl = profile.cl
function Comp.countMatch(cl, now, gf, ga)
	local week, day = Comp.weekOf(now), math.floor(now / 86400)
	if cl.week ~= week then cl.week, cl.points = week, 0 end
	if cl.day ~= day then cl.day, cl.today = day, 0 end
	if cl.today >= Comp.CL_DAILY_CAP then return 0, false end
	cl.today += 1
	local got = gf > ga and Comp.CL_WIN or gf == ga and Comp.CL_DRAW or 0
	cl.points += got
	return got, true
end

-- a clean profile.cl from a save (old saves: nothing yet)
function Comp.cleanCL(saved)
	local cl = { week = -1, points = 0, day = -1, today = 0, prized = {}, classicCup = -1 }
	if type(saved) ~= "table" then return cl end
	local function int(x, lo) return math.max(lo, math.floor(tonumber(x) or lo)) end
	cl.classicCup = int(saved.classicCup, -1)
	cl.week, cl.points = int(saved.week, -1), int(saved.points, 0)
	cl.day, cl.today = int(saved.day, -1), int(saved.today, 0)
	if type(saved.prized) == "table" then
		for _, w in ipairs(saved.prized) do
			if type(w) == "number" and #cl.prized < 8 then table.insert(cl.prized, math.floor(w)) end
		end
	end
	return cl
end

-- how far a player got in a finished-or-running draw: nil (still in, or not in it),
-- or "QF" / "SF" / "F" (lost there) or "W" (won it)
function Comp.finishOf(ties, res, slot)
	for i, t in ipairs(ties) do
		local a, b = Comp.sides(ties, res, i)
		if (a == slot or b == slot) and res[i] then
			local won = (res[i].win == "a") == (a == slot)
			if not won then return t.size == 4 and "QF" or t.size == 2 and "SF" or "F" end
			if t.size == 1 then return "W" end
		end
	end
	return nil
end

------------------------------------------------------------
-- EVERYTHING BELOW NEEDS THE GAME (Comp.start)
------------------------------------------------------------
local ctx, Data, Engine
local Players
local NewsEvent
local cup, lastCup, lastFinal -- the one server cup, the one before, and the last final to watch

local function now() return os.clock() end
local function notice(player, msg) if player and player.Parent then ctx.notice(player, msg) end end

-- League Arch's display (the helper is added by the league-arch branch; safe without it)
local archCup -- what a server cup wants shown, or nil
local archCL -- what the Champions League final wants shown, or nil
local function archRefresh()
	local a = archCup or archCL
	if a then
		ctx.arch(a[1], a[2], a[3], a[4], a[5])
	else
		ctx.arch("LEAGUE ARCH", "", "", "", "")
	end
end

-- Kits for a neutral ground: a player's team uses the game's usual clash rules
local WHITE = { shirt = { 240, 240, 240 }, trim = { 30, 34, 54 }, shorts = { 240, 240, 240 }, socks = { 240, 240, 240 } }
local function kitsFor(home, away)
	if type(home.crest) == "table" then
		return Data.matchStrips(home.crest, away, true)
	end
	local keeper = Data.strip(Data.style(), "keeper")
	local hk, ak = home.kit or Data.MY_KIT, away.kit or WHITE
	local d = math.abs(hk.shirt[1] - ak.shirt[1]) + math.abs(hk.shirt[2] - ak.shirt[2]) + math.abs(hk.shirt[3] - ak.shirt[3])
	if d < 135 then ak = away.awayKit or WHITE end
	return hk, ak, home.keeperKit or keeper, away.keeperKit or keeper
end

-- What the match screen needs to play a finished match back (nobody can change it)
local ARCH_GROUND = { levels = { stands = 4, lights = 2, screen = 1, shop = 2 }, clubName = "LEAGUE ARCH", ownerName = "FCG",
	record = { played = 0, won = 0, drawn = 0, lost = 0 }, rating = 95, seats = { 200, 200, 210 }, pitch = 1, venue = "League Arch" }
local function matchView(r, home, away, extra)
	local hk, ak, hkk, akk = kitsFor(home, away)
	local out = {
		strength = ctx.strength(r.homeXI), seats = { 200, 200, 210 },
		home = home.name, away = away.name, homeKit = hk, awayKit = ak, homeKeeperKit = hkk, awayKeeperKit = akk,
		homeCrest = home.crest, awayCrest = away.crest,
		stadium = table.clone(ARCH_GROUND), weather = "SUN", -- Mark: no night (was NIGHT for the cup final)
		homeGoals = r.homeGoals, awayGoals = r.awayGoals, minute = r.last or 90, last = r.last, extraTime = r.extra, halfTime = false,
		events = r.events, notes = r.notes, styles = r.styles, subsUsed = r.subsUsed.home, maxSubs = Engine.MAX_SUBS,
		homeFormation = home.formation, awayFormation = away.formation, stats = r.stats, attacks = r.attacks, efforts = r.efforts,
		homeXI = ctx.sheet(r.homeXI, home.shirtNumbers), awayXI = ctx.sheet(r.awayXI, away.shirtNumbers),
		coinsEarned = 0, motm = r.motm,
	}
	out.stadium.kit = hk
	for k, v in pairs(extra or {}) do out[k] = v end
	return out
end

-- Give prizes: online = straight into the profile (saved with it); offline = waiting in
-- the DataStore until they next join. what = { coins, packs, serverCups, championsLeagues }
local mainStore, teamStore -- DataStores (nil = not available)
local function addPrize(profile, what)
	profile.coins += what.coins or 0
	profile.packs += what.packs or 0
	profile.classicPacks = (profile.classicPacks or 0) + (what.classicPacks or 0)
	-- a Server Cup's CLASSIC PACK: once a week (cl.classicCup); a second cup win that week gets the rest only
	if (what.cupClassic or 0) > 0 and profile.cl then
		local wk = Comp.weekOf(os.time())
		if profile.cl.classicCup ~= wk then
			profile.cl.classicCup = wk
			profile.classicPacks += what.cupClassic
		end
	end
	profile.trophies.serverCups += what.serverCups or 0
	profile.trophies.championsLeagues += what.championsLeagues or 0
	profile.dirty = true
end
Comp._addPrize = addPrize -- for tests/competitions.lua
local function givePrize(userId, what, line)
	local player = Players:GetPlayerByUserId(userId)
	local profile = player and ctx.profiles[player]
	-- (his save didn't load: this profile is never saved, so his prize waits in the store for the next time he joins)
	local waits = profile and profile.canSave == false and mainStore ~= nil
	if profile and not waits then
		addPrize(profile, what)
		ctx.pushState(player)
		if line then notice(player, line) end
		return
	end
	if waits and line then notice(player, line .. " It's kept for you: rejoin to get it.") end
	if not mainStore then
		warn("[Competitions] Prize for " .. userId .. " not given: saving is off.")
		return
	end
	task.spawn(function()
		local ok, err = pcall(function()
			mainStore:UpdateAsync("prize_" .. userId, function(old)
				old = type(old) == "table" and old or {}
				for k, v in pairs(what) do old[k] = (tonumber(old[k]) or 0) + v end
				return old
			end)
		end)
		if not ok then warn("[Competitions] Couldn't keep a prize for " .. userId .. ": " .. tostring(err)) end
	end)
end

------------------------------------------------------------
-- SERVER CUP
------------------------------------------------------------
local function humansIn(c)
	local n = 0
	for _ in pairs(c.humans) do n += 1 end
	return n
end

-- names and results for the screen's bracket (hideLast = the final isn't shown yet)
local function bracketView(ties, res, nameOf, mySlot, hideFinal, styleOf) -- styleOf = a player's own club design, for his badge
	local rounds = {}
	for i, t in ipairs(ties) do
		local r = rounds[t.round]
		if not r then
			r = { name = Comp.roundName(t.size), ties = {} }
			rounds[t.round] = r
		end
		local a, b = Comp.sides(ties, res, i)
		local done = res[i] and not (hideFinal and t.size == 1)
		table.insert(r.ties, {
			a = a and nameOf(a) or "?", b = b and nameOf(b) or "?",
			aStyle = a and styleOf(a) or nil, bStyle = b and styleOf(b) or nil,
			score = done and Comp.scoreText(res[i]) or "", win = done and res[i].win or nil,
			you = mySlot ~= nil and (a == mySlot or b == mySlot),
		})
	end
	return rounds
end

local function cupStatus(c)
	if c.phase == "signup" then
		return string.format("Sign-ups close in %d s. %d of %d joined.", math.max(0, math.ceil(c.closes - now())), humansIn(c), Comp.MAX_HUMANS)
	elseif c.open then
		local left = 0
		for _, T in ipairs(c.open) do if not T.res then left += 1 end end
		if c.phase == "final" then return "The final is being played right now!" end
		return string.format("%s: %d %s being played right now.", Comp.roundName(c.nextSize or 4), left, left == 1 and "tie is" or "ties are")
	elseif c.phase == "playing" then
		if c.finalAt then
			return string.format("Final at League Arch in %d s!", math.max(0, math.ceil(c.finalAt - now())))
		end
		return string.format("%s in %d s.", Comp.roundName(c.nextSize or 4), math.max(0, math.ceil(c.nextAt - now())))
	elseif c.phase == "final" then
		return c.played and "The final's just finished!" or "The final is LIVE at League Arch! Press WATCH FINAL."
	elseif c.phase == "done" then
		return c.champion and (c.champion .. " won the Server Cup!") or "The Server Cup is over."
	end
	return ""
end

local function cupView(player)
	local c = cup or lastCup
	local v = { phase = c and c.phase or "none", canWatch = lastFinal ~= nil, canStart = cup == nil or cup.phase == "done",
		rules = string.format("%d-%d players on this server. Free to enter. Play your own ties, or let your team play them for you. Wee league clubs fill the gaps. A round every %d s; the final is at League Arch. Prizes: everyone %d coins, runner-up +%d, winner +%d and %d pack and a trophy.",
			Comp.MIN_HUMANS, Comp.MAX_HUMANS, Comp.ROUND_GAP, Comp.CUP_ENTRY_COINS, Comp.CUP_RUNNER_UP_COINS, Comp.CUP_WIN_COINS, Comp.CUP_WIN_PACKS) }
	if not c then return v end
	v.status = cupStatus(c)
	v.starter = c.starterName
	v.isStarter = player.UserId == c.starter and c.phase == "signup"
	v.joined = c.humans[player.UserId] ~= nil
	v.humans = humansIn(c)
	v.minHumans = Comp.MIN_HUMANS
	-- seconds to the next thing (sign-ups closing, the next round, the final), for the countdown
	local nextAt = c.phase == "signup" and c.closes or c.phase == "playing" and not c.open and (c.finalAt or c.nextAt) or nil
	v.secs = nextAt and math.max(0, nextAt - now()) or nil
	for _, T in ipairs(c.open or {}) do
		for _, A in ipairs(T.asks) do v.tieWaiting = v.tieWaiting or (A.player == player and A.asked and not A.say and not T.at) or nil end
	end
	v.entrants = {}
	for _, e in ipairs(c.order) do table.insert(v.entrants, { name = e.name, human = true, you = e.id == player.UserId }) end
	if c.ties then
		local mine
		for slot, e in ipairs(c.slots) do if e.id == player.UserId then mine = slot end end
		local res = c.res
		for _, T in ipairs(c.open or {}) do -- the tie he's just played himself: he knows the score, so his own box has it
			for _, A in ipairs(T.res and T.players or {}) do
				if A.player == player then res = table.clone(res) res[T.i] = T.res end
			end
		end
		v.bracket = bracketView(c.ties, res, function(s) return c.slots[s].name end, mine, not c.revealed, function(s)
			local e = c.slots[s]
			local p = e.id and Players:GetPlayerByUserId(e.id)
			return p and ctx.profiles[p] and ctx.profiles[p].style or e.look
		end)
	end
	return v
end

local function pushCup()
	for _, p in ipairs(Players:GetPlayers()) do
		if ctx.profiles[p] then NewsEvent:FireClient(p, { kind = "cup", cup = cupView(p) }) end
	end
end

-- a cup entrant's team for this match: a player still here plays his saved team as it is
-- now, one who has left plays the team he entered with; a club is a league club
local function cupTeam(e)
	if e.club then return e.club end
	local player = Players:GetPlayerByUserId(e.id)
	if player and ctx.profiles[player] then
		local t = ctx.teamFor(player)
		if t then e.team = t end
	end
	return e.team
end

-- flip: show it the other way round (b at home); the result is always kept a v b
local function playCupTie(c, i, flip)
	local a, b = Comp.sides(c.ties, c.res, i)
	local ea, eb = c.slots[a], c.slots[b]
	local ta, tb = cupTeam(ea), cupTeam(eb)
	local home, away = ta, tb
	if flip then home, away = tb, ta end
	local r = Engine.simulateMatch(home, away)
	local ag, bg = r.homeGoals, r.awayGoals
	if flip then ag, bg = bg, ag end
	local res = Comp.tieResult(ag, bg)
	-- playing earns XP for anyone still here (nothing else: no fitness or injuries)
	for side, e in pairs({ home = flip and eb or ea, away = flip and ea or eb }) do
		local player = e.id and Players:GetPlayerByUserId(e.id)
		local profile = player and ctx.profiles[player]
		if profile then
			local line = ctx.giveXP(profile, r, side)
			if line then notice(player, line) end
		end
	end
	return res, r, ea, eb, home, away
end

local function cupLine(ea, eb, res)
	return string.format("%s %s %s", ea.name, Comp.scoreText(res), eb.name)
end

------------------------------------------------------------
-- THE TIES OF A ROUND. c.open = this round's ties still going, each { i, ea, eb, size, since, asks = { { e, player, say } }, m, res, r, flip }.
-- say = nil until he's answered, then "yes" or "no". cupTick moves them on; the match itself runs on its own.
------------------------------------------------------------
local function openTies(c, only)
	c.open = {}
	for i, t in ipairs(c.ties) do
		if not c.res[i] and (only and i == only or not only and t.round == c.round) then
			local a, b = Comp.sides(c.ties, c.res, i)
			local T = { i = i, ea = c.slots[a], eb = c.slots[b], size = t.size, since = now(), asks = {} }
			for _, e in ipairs({ T.ea, T.eb }) do
				local player = e.id and Players:GetPlayerByUserId(e.id)
				if player and ctx.profiles[player] and ctx.tieBusy then
					table.insert(T.asks, { e = e, player = player })
					if ctx.tieBusy(player) then notice(player, "Your Server Cup tie is ready! Finish what you're doing and you're on.") end
				end
			end
			table.insert(c.open, T)
		end
	end
end
-- his full-time screen: how the cup stands for him, and his players' XP
local function tieExtra(T, r, side, e)
	local won = (T.res.win == "a") == (e == T.ea)
	local player = Players:GetPlayerByUserId(e.id)
	local profile = player and ctx.profiles[player]
	local line = profile and r.forfeit ~= side and ctx.giveXP(profile, r, side) or nil -- (he left: none)
	local final = T.size == 1
	local foe = e == T.ea and T.eb or T.ea
	return { coinsEarned = 0, levelNews = line,
		competition = final and (won and "YOU'VE WON THE SERVER CUP!" or "Server Cup runners-up! So close.")
			or won and "You're through to the " .. string.lower(Comp.roundName(T.size / 2)) .. " of the Server Cup!" or "Out of the Server Cup. Unlucky!",
		trophyParty = final and won and { kind = "cup", title = "CUP WINNERS!", line = "Server Cup winners: beat " .. foe.name .. " in the final" } or nil }
end
local function startTie(c, T)
	local yes = {}
	for _, A in ipairs(T.asks) do
		if A.say == "yes" and ctx.profiles[A.player] and not ctx.tieBusy(A.player) then table.insert(yes, A) end
	end
	local contest = { name = "SERVER CUP", round = T.size == 4 and "QUARTER FINAL" or T.size == 2 and "SEMI FINAL" or "FINAL", cup = true }
	if #yes == 2 then
		T.home, T.away = T.ea, T.eb
		T.home.team, T.away.team = cupTeam(T.home), cupTeam(T.away)
		T.m = ctx.tieDuel(yes[1].player, yes[2].player, { contest = contest, settle = function(D)
			local r = Engine.result(D.m)
			T.res, T.r = T.res or Comp.playedResult(r, false), r
			return { home = tieExtra(T, r, "home", T.ea), away = tieExtra(T, r, "away", T.eb) }
		end })
	end
	if not T.m and yes[1] then
		local e = yes[1].e
		local foe = e == T.ea and T.eb or T.ea
		T.flip = e == T.eb
		T.home, T.away = e, foe
		local against = cupTeam(foe)
		T.m = ctx.tieSolo(yes[1].player, against, { contest = contest, done = function(r)
			T.res, T.r = T.res or Comp.playedResult(r, T.flip), r
			local other = foe.id and Players:GetPlayerByUserId(foe.id)
			if other and ctx.profiles[other] then -- he let the computer play it: his men still get their XP
				local line = ctx.giveXP(ctx.profiles[other], r, "away")
				if line then notice(other, line) end
			end
			return tieExtra(T, r, "home", e)
		end })
	end
	T.at = now()
	T.players = yes
	if T.m then return end
	-- nobody's playing it: all at once
	T.players = nil
	if T.size == 1 then return end -- (the final has its own show: playFinal)
	T.res = playCupTie(c, T.i)
end
local clAnswer -- (the Champions League's own card: below)
local clAsks = {} -- player -> { say }: he's in a Champions League tie that's just being asked about
-- his Server Cup card's up, or he's said yes and it's about to start. One card at a time (29 Dec: with both up, PLAY! on this
-- one started the Champions League tie)
local function cupWaiting(player)
	for _, T in ipairs(cup and cup.open or {}) do
		for _, A in ipairs(T.asks) do
			if A.player == player and A.asked and A.say ~= "no" and not T.at then return true end
		end
	end
	return false
end
-- moves every tie on; true once they've all been played (or, for the final, once it's known nobody's playing it)
local function tickTies(c)
	local t, going = now(), false
	for _, T in ipairs(c.open) do
		if not T.at then
			local waiting = false
			for _, A in ipairs(T.asks) do
				if not A.say then
					if not ctx.profiles[A.player] then
						A.say = "no"
					elseif not A.asked then
						if not ctx.tieBusy(A.player) and not clAsks[A.player] then
							A.asked = t
							NewsEvent:FireClient(A.player, { kind = "tie", round = string.lower(Comp.roundName(T.size)):gsub("s$", ""),
								foe = (A.e == T.ea and T.eb or T.ea).name, seconds = Comp.TIE_ASK })
						elseif t - T.since > Comp.TIE_HOLD then
							A.say = "no"
						end
					elseif t - A.asked > Comp.TIE_ASK then
						A.say = "no"
					end
				end
				waiting = waiting or not A.say
			end
			if not waiting then
				local ok, err = pcall(startTie, c, T)
				if not ok then
					warn("[Competitions] Cup tie: " .. tostring(err))
					T.at, T.players = t, nil
					if T.size > 1 and not T.res then T.res = playCupTie(c, T.i) end
				end
				pushCup()
			end
		elseif T.m and not T.res and t - T.at > Comp.TIE_MAX then
			for _, A in ipairs(T.players or {}) do pcall(ctx.tieStop, A.player, T.m) end
			if not T.res then -- (his screen and his match are both gone)
				Engine.finish(T.m)
				T.r = Engine.result(T.m)
				T.res = Comp.playedResult(T.r, T.flip)
			end
		end
		if not T.at or T.m and not T.res then going = true end
	end
	return not going
end
local function answerTie(player, yes)
	local said = clAnswer and clAnswer(player, yes)
	if said then return said end
	for _, T in ipairs(cup and cup.open or {}) do
		for _, A in ipairs(T.asks) do
			if A.player == player and A.asked and not A.say and not T.at then
				if yes and ctx.tieBusy(player) then return "Finish what you're doing first, then press PLAY!" end
				A.say = yes and "yes" or "no"
				for _, B in ipairs(T.asks) do
					if yes and B ~= A and not B.say then return "You're ready! Waiting for " .. B.e.name .. "..." end
				end
				return yes and "Kick off!" or "Your team will play it for you."
			end
		end
	end
	return "That tie has been played."
end

-- every tie of this round has been played: tell everyone, and set the clock for the next one
local function closeRound(c)
	for _, T in ipairs(c.open) do
		local res = T.res
		c.res[T.i] = res
		local played = {}
		for _, A in ipairs(T.players or {}) do played[A.e] = true end
		for _, e in ipairs({ T.ea, T.eb }) do
			local player = e.id and Players:GetPlayerByUserId(e.id)
			if player and not played[e] then -- (who played it: his own full-time screen says it, and may not have got there yet)
				local won = (res.win == "a") == (e == T.ea)
				notice(player, string.format("Server Cup %s: %s. %s", string.lower(Comp.roundName(T.size)), cupLine(T.ea, T.eb, res),
					won and "You're through!" or "You're out. Unlucky!"))
			end
		end
	end
	c.open = nil
	c.round += 1
	local nextSize
	for _, t in ipairs(c.ties) do if t.round == c.round then nextSize = t.size end end
	c.nextSize = nextSize
	if nextSize == 1 then
		c.finalAt = now() + Comp.ROUND_GAP
	else
		c.nextAt = now() + Comp.ROUND_GAP
	end
	pushCup()
end

local function closeSignup(c)
	if humansIn(c) < Comp.MIN_HUMANS then
		for _, e in ipairs(c.order) do
			notice(Players:GetPlayerByUserId(e.id), "Not enough players joined the Server Cup, so it's off. Try again!")
		end
		cup = nil
		pushCup()
		return
	end
	local humans = {}
	for _, e in ipairs(c.order) do table.insert(humans, e) end
	for i = #humans, 2, -1 do -- shuffle
		local j = math.random(i)
		humans[i], humans[j] = humans[j], humans[i]
	end
	local size = #humans <= 4 and 4 or 8
	-- humans on the odd slots first so they meet the wee clubs in round one
	local order = size == 4 and { 1, 3, 2, 4 } or { 1, 3, 5, 7, 2, 4, 6, 8 }
	local slots = {}
	for i, e in ipairs(humans) do slots[order[i]] = e end
	-- fill with the weakest league clubs (the wee local ones), in a random order
	local pool = {}
	for i = 1, math.min(10, #ctx.clubsByStrength) do pool[i] = ctx.clubsByStrength[i] end
	for i = #pool, 2, -1 do
		local j = math.random(i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	local n = 0
	for s = 1, size do
		if not slots[s] then
			n += 1
			slots[s] = { club = pool[n], name = pool[n].name }
		end
	end
	c.slots, c.ties, c.res = slots, Comp.bracket(size), {}
	c.round, c.phase = 1, "playing"
	c.nextSize = size == 8 and 4 or 2
	c.nextAt = now() + Comp.FIRST_ROUND_WAIT
	for _, e in ipairs(c.order) do
		notice(Players:GetPlayerByUserId(e.id), string.format("Server Cup draw made: %d teams. Open CUPS to see the bracket.", size))
	end
	pushCup()
end

-- T = the final as a player (or two) has just played it; nil = worked out now, and shown at League Arch
local function playFinal(c, T)
	c.phase = "final"
	c.open = nil
	local fi = #c.ties
	local a, b = Comp.sides(c.ties, c.res, fi)
	local ea, eb = c.slots[a], c.slots[b]
	-- a player's team at home on the screen if there is one (only for show)
	local flip = ea.club ~= nil and eb.club == nil
	local res, r, _, home, away
	if T then
		flip, res, r, home, away = T.flip == true, T.res, table.clone(T.r), cupTeam(T.home), cupTeam(T.away)
		r.events = {}
		for i, e in ipairs(T.r.events) do -- (for everyone else: nobody at home has acted any of it out)
			local x = table.clone(e)
			x.yours, x.dived, x.by, x.why = nil, nil, nil, nil
			r.events[i] = x
		end
		c.played = true
	else
		res, r, _, _, home, away = playCupTie(c, fi, flip)
	end
	local winner = res.win == "a" and ea or eb
	local scoreLine = Comp.scoreText(res)
	local view = matchView(r, home, away, {
		contest = { name = "SERVER CUP", round = "FINAL", cup = true },
		watch = true, backTo = "CUPS", winnerName = winner.name,
		competition = "Server Cup final at League Arch: " .. cupLine(ea, eb, res) .. ". " .. winner.name .. " win the cup!",
	})
	lastFinal = view
	c.finalRes = res
	pushCup()
	for _, p in ipairs(T and {} or Players:GetPlayers()) do
		NewsEvent:FireClient(p, { kind = "final", home = home.name, away = away.name })
	end
	-- League Arch's display: LIVE with the score as it goes, then FULL TIME
	task.spawn(function()
		local hg, ag, at = 0, 0, 1
		local events = r.events or {}
		local step = Comp.FINAL_SHOW_SECONDS / 90
		archCup = { "SERVER CUP FINAL", home.name, away.name, T and r.homeGoals .. " - " .. r.awayGoals or "0 - 0", "LIVE" }
		archRefresh()
		if T then task.wait(Comp.FINAL_SETTLE) end -- (everyone's seen the score at League Arch as it went)
		for minute = 1, T and 0 or 90 do
			task.wait(step)
			while events[at] and (events[at].minute or 0) <= minute do
				local e = events[at]
				if e.kind == "goal" then
					if e.side == "home" then hg += 1 else ag += 1 end
					archCup = { "SERVER CUP FINAL", home.name, away.name, hg .. " - " .. ag, "LIVE" }
					archRefresh()
				end
				at += 1
			end
		end
		local shown = r.homeGoals .. " - " .. r.awayGoals
		if res.pa then
			local hp, ap = res.pa, res.pb
			if flip then hp, ap = ap, hp end
			shown ..= string.format(" (%d-%d P)", hp, ap)
		end
		archCup = { "SERVER CUP FINAL", home.name, away.name, shown, "FULL TIME" }
		archRefresh()
		-- now everyone can know: results, prizes, trophy
		c.res[fi] = res
		c.revealed = true
		c.phase = "done"
		c.champion = winner.name
		c.clearAt = now() + Comp.CUP_KEEP
		Comp.lastCupEnded = now()
		local loser = res.win == "a" and eb or ea
		for _, e in ipairs(c.order) do
			local what = { coins = Comp.CUP_ENTRY_COINS }
			local line = string.format("Server Cup: %s won the final %s. +%d coins for playing.", winner.name, scoreLine, Comp.CUP_ENTRY_COINS)
			if e == winner then
				what.coins += Comp.CUP_WIN_COINS
				what.packs = Comp.CUP_WIN_PACKS
				what.serverCups = 1
				what.cupClassic = Comp.CUP_WIN_CLASSIC
				line = string.format("YOU WON THE SERVER CUP! +%d coins, %d pack and the trophy for your Club (and a CLASSIC PACK for your first cup win this week).", what.coins, Comp.CUP_WIN_PACKS)
			elseif e == loser then
				what.coins += Comp.CUP_RUNNER_UP_COINS
				line = string.format("Server Cup runners-up! +%d coins.", what.coins)
			end
			givePrize(e.id, what, line)
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if not c.humans[p.UserId] then
				notice(p, string.format("Server Cup final: %s %s %s. %s win the cup!", ea.name, scoreLine, eb.name, winner.name))
			end
		end
		pushCup()
	end)
end

local function cupTick()
	local c = cup
	if not c then return end
	local t = now()
	if c.phase == "signup" and t >= c.closes then
		closeSignup(c)
	elseif c.phase == "playing" then
		if c.finalAt then
			if not c.announced and t >= c.finalAt - Comp.FINAL_WARNING then
				c.announced = true
				local a, b = Comp.sides(c.ties, c.res, #c.ties)
				local ea, eb = c.slots[a], c.slots[b]
				archCup = { "SERVER CUP FINAL", ea.name, eb.name, "", "NEXT FINAL" }
				archRefresh()
				for _, p in ipairs(Players:GetPlayers()) do
					NewsEvent:FireClient(p, { kind = "finalSoon", home = ea.name, away = eb.name, seconds = Comp.FINAL_WARNING })
				end
				pushCup()
			end
			if t >= c.finalAt then
				c.phase = "final"
				openTies(c, #c.ties)
				pushCup()
			end
		elseif c.open then
			if tickTies(c) then closeRound(c) end
		elseif t >= c.nextAt then
			openTies(c)
			if tickTies(c) then closeRound(c) else pushCup() end
		end
	end
	if c.phase == "final" and c.open then
		local T = c.open[1]
		local on = T.m ~= nil
		if tickTies(c) then
			playFinal(c, T.res and T.r and T or nil)
		elseif T.m then -- being played: the score at League Arch as it goes
			if not on then
				for _, p in ipairs(Players:GetPlayers()) do
					local playing = false
					for _, A in ipairs(T.players) do playing = playing or A.player == p end
					if not playing then notice(p, string.format("The Server Cup final has kicked off: %s v %s! The score's up at League Arch.", T.home.name, T.away.name)) end
				end
			end
			local shown = T.m.sides[1].goals .. " - " .. T.m.sides[2].goals
			if shown ~= T.shown then
				T.shown = shown
				archCup = { "SERVER CUP FINAL", T.home.name, T.away.name, shown, "LIVE" }
				archRefresh()
			end
		end
	elseif c.phase == "done" and t >= (c.clearAt or 0) then
		lastCup = c
		cup = nil
		archCup = nil
		archRefresh()
	end
end

local function joinCup(player)
	local c = cup
	local profile = ctx.profiles[player]
	if not c or c.phase ~= "signup" then return "Sign-ups are closed." end
	if not profile then return "Your club is still loading." end
	if c.humans[player.UserId] then return "You're already in." end
	if humansIn(c) >= Comp.MAX_HUMANS then return "The Server Cup is full (8 players)." end
	local team = ctx.teamFor(player)
	if not team then return "Pick your team first." end
	local e = { id = player.UserId, name = profile.clubName, team = team, look = profile.style } -- look = his badge, for the bracket
	c.humans[player.UserId] = e
	table.insert(c.order, e)
	pushCup()
	return "You're in the Server Cup!"
end

local function startCup(player)
	if cup and cup.phase ~= "done" then return "There's already a Server Cup on. Only one at a time." end
	local rest = Comp.lastCupEnded and math.ceil(Comp.lastCupEnded + Comp.CUP_GAP - now())
	if rest and rest > 0 then
		return string.format("The cup's being polished! Next Server Cup in %d min.", math.ceil(rest / 60))
	end
	local profile = ctx.profiles[player]
	if not profile then return "Your club is still loading." end
	if cup then lastCup = cup end
	cup = { phase = "signup", starter = player.UserId, starterName = profile.clubName, closes = now() + Comp.SIGNUP_SECONDS,
		humans = {}, order = {} }
	archCup = nil
	archRefresh()
	joinCup(player)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			NewsEvent:FireClient(p, { kind = "signup", by = profile.clubName, seconds = Comp.SIGNUP_SECONDS })
		end
	end
	return "Server Cup sign-ups are open for 90 s. Everyone on the server can JOIN."
end

------------------------------------------------------------
-- CHAMPIONS LEAGUE (across all servers)
------------------------------------------------------------
local clOff -- why it can't run here (nil = fine)
local drawCache = {} -- week -> { draw = table or false, at = os.clock() }
local tableCache = nil -- { week, rows = { {id, points} }, at }
local nameCache = {} -- userId -> { name, style, at }

local function storeCall(what, fn)
	if clOff then return false end
	local ok, result = pcall(fn)
	if not ok then
		warn("[Competitions] " .. what .. " failed: " .. tostring(result))
		local msg = tostring(result)
		if ctx.isStudio and (msg:find("Studio") or msg:find("API") or msg:find("403")) then
			clOff = "The Champions League is not available in Studio (turn on API access in Game Settings > Security)."
		end
	end
	return ok, result
end

local function pointsStore(week)
	local ok, s = storeCall("Points store", function()
		return ctx.DataStoreService:GetOrderedDataStore(Comp.POINTS_STORE, "w" .. week)
	end)
	return ok and s or nil
end

-- names and badges of the top clubs come from their team snapshots
local function nameOf(userId)
	local c = nameCache[userId]
	if c and now() - c.at < 300 then return c end
	local ok, snap = storeCall("Reading a team", function() return teamStore:GetAsync("u" .. userId) end)
	if ok then
		c = { name = type(snap) == "table" and snap.name or ("Club " .. userId), style = type(snap) == "table" and snap.style or nil, at = now() }
		nameCache[userId] = c
	end
	return c or { name = "Club " .. userId }
end

-- the top 50 for a week: { { id, points } } (cached for a minute)
local function readTable(week, fresh)
	if not fresh and tableCache and tableCache.week == week and now() - tableCache.at < 60 then return tableCache.rows end
	local ordered = pointsStore(week)
	if not ordered then return nil end
	local ok, rows = storeCall("Reading the table", function()
		local page = ordered:GetSortedAsync(false, 50):GetCurrentPage()
		local out = {}
		for _, item in ipairs(page) do
			local id = tonumber(item.key)
			if id and (tonumber(item.value) or 0) > 0 then table.insert(out, { id = id, points = item.value }) end
		end
		return out
	end)
	if not ok then return nil end
	tableCache = { week = week, rows = rows, at = now() }
	return rows
end

-- this week's draw: made by the first server to look, from last week's top 8 (or 4)
local function newDraw(week)
	local rows = readTable(week - 1, true)
	tableCache = nil
	if not rows then return nil end
	local n = #rows >= 8 and 8 or #rows >= 4 and 4 or 0
	local draw = { week = week, size = n, seeds = {}, slots = {}, res = {} }
	for i = 1, n do
		local who = nameOf(rows[i].id)
		draw.seeds[i] = { id = rows[i].id, name = who.name, style = who.style, points = rows[i].points }
	end
	if n > 0 then
		for s, seed in ipairs(Comp.SEED_SLOTS[n]) do draw.slots[s] = seed end
	end
	return draw
end

local function readDraw(week, fresh)
	local c = drawCache[week]
	if not fresh and c and now() - c.at < 30 then return c.draw or nil end
	if not mainStore then return nil end
	local ok, draw = storeCall("Reading the draw", function() return mainStore:GetAsync("cl_" .. week) end)
	if not ok then return c and c.draw or nil end
	if draw == nil and week == Comp.weekOf(os.time()) then
		local made = newDraw(week)
		if made then
			ok, draw = storeCall("Making the draw", function()
				return mainStore:UpdateAsync("cl_" .. week, function(old) return old or made end)
			end)
			if not ok then draw = nil end
		end
	end
	drawCache[week] = { draw = draw or false, at = now() }
	return draw
end

-- results live under string keys ("t1".."t7") so the DataStore keeps them safely
local function resList(draw)
	local res = {}
	for i = 1, 7 do res[i] = draw.res and draw.res["t" .. i] or nil end
	return res
end

-- store one tie's result. Only the first result is ever kept; returns the kept one
local function commitTie(week, i, result)
	local kept
	local ok = storeCall("Saving a tie", function()
		mainStore:UpdateAsync("cl_" .. week, function(old)
			if type(old) ~= "table" then return nil end
			old.res = old.res or {}
			if not old.res["t" .. i] then old.res["t" .. i] = result end
			kept = old.res["t" .. i]
			return old
		end)
	end)
	drawCache[week] = nil
	return ok and kept or nil
end

-- PLAY pressed: the tie is his while he plays it. "ok", "taken" (the other one is playing it now), "played", or nil (couldn't ask)
local function claimed(draw, i, userId) -- by somebody else, just now
	local c = draw.claim and draw.claim["t" .. i]
	return c ~= nil and c.who ~= userId and os.time() - c.at < Comp.CL_CLAIM
end
local function claimTie(week, i, userId, drop)
	local said
	local ok = storeCall("Starting a tie", function()
		mainStore:UpdateAsync("cl_" .. week, function(old)
			said = nil
			if type(old) ~= "table" then return nil end
			if old.res and old.res["t" .. i] then said = "played" return nil end
			if claimed(old, i, userId) then said = "taken" return nil end
			old.claim = old.claim or {}
			old.claim["t" .. i] = not drop and { who = userId, at = os.time() } or nil
			said = "ok"
			return old
		end)
	end)
	drawCache[week] = nil
	return ok and said or nil
end

local function snapTeam(userId)
	local ok, snap = storeCall("Reading a team", function() return teamStore:GetAsync("u" .. userId) end)
	if not ok then return nil, false end
	return type(snap) == "table" and ctx.teamFromSnapshot(snap) or nil, true
end

-- the server plays a tie nobody played in time (both teams from their snapshots)
local function simulateTie(week, draw, i, ties)
	local res = resList(draw)
	local a, b = Comp.sides(ties, res, i)
	local sa, sb = draw.seeds[draw.slots[a]], draw.seeds[draw.slots[b]]
	local ta, okA = snapTeam(sa.id)
	local tb, okB = snapTeam(sb.id)
	if not okA or not okB then return false end
	local result
	if ta and tb then
		local r = Engine.simulateMatch(ta, tb)
		result = Comp.tieResult(r.homeGoals, r.awayGoals)
		result.by = "sim"
	else
		-- a team that can't be found loses (both missing: the higher seed goes through)
		result = { ag = 0, bg = 0, by = "walkover", win = (ta or (not tb and draw.slots[a] < draw.slots[b])) and "a" or "b" }
	end
	result.at = os.time()
	return commitTie(week, i, result) ~= nil
end

local function tieOpen(ties, res, i)
	local a, b = Comp.sides(ties, res, i)
	return a ~= nil and b ~= nil and res[i] == nil
end

-- play out anything left too long: past its round's simulation day (a past week: everything)
local function settle(week)
	local draw = readDraw(week)
	if not draw or (draw.size or 0) == 0 then return draw end
	local day = week < Comp.weekOf(os.time()) and 7 or Comp.dayOf(os.time())
	local ties = Comp.bracket(draw.size)
	local changed = false
	for i, t in ipairs(ties) do
		local res = resList(draw)
		if tieOpen(ties, res, i) and day >= SIM_DAY[t.size] and not claimed(draw, i, nil) then -- (not one being played now)
			if simulateTie(week, draw, i, ties) then
				changed = true
				draw = readDraw(week, true) or draw
			end
		end
	end
	return draw, changed
end

local function seedSlotOf(draw, userId)
	for s, seed in ipairs(draw.slots or {}) do
		if draw.seeds[seed] and draw.seeds[seed].id == userId then return s end
	end
	return nil
end

-- prizes for a week you were in, once it's decided how far you got
local function checkPrizes(player, profile, week)
	local draw = readDraw(week)
	if not draw or (draw.size or 0) == 0 or table.find(profile.cl.prized, week) then return end
	local slot = seedSlotOf(draw, player.UserId)
	if not slot then return end
	local finish = Comp.finishOf(Comp.bracket(draw.size), resList(draw), slot)
	if not finish then return end
	table.insert(profile.cl.prized, week)
	while #profile.cl.prized > 8 do table.remove(profile.cl.prized, 1) end
	local what = { coins = Comp.CL_PRIZES[finish] }
	local line
	if finish == "W" then
		what.packs, what.championsLeagues, what.classicPacks = Comp.CL_WIN_PACKS, 1, Comp.CL_WIN_CLASSIC
		line = string.format("CHAMPIONS LEAGUE WINNERS! +%d coins, %d packs, a CLASSIC PACK and the trophy.", what.coins, what.packs)
	else
		line = string.format("Champions League: out in the %s. +%d coins for getting there.",
			finish == "QF" and "quarter finals" or finish == "SF" and "semi finals" or "final", what.coins)
	end
	addPrize(profile, what)
	if ctx.clFinish then ctx.clFinish(player, profile, finish) end -- achievements (reached the final)
	ctx.pushState(player)
	notice(player, line)
end

-- what the final shows at League Arch on every server
local function clArch(draw)
	archCL = nil
	if draw and (draw.size or 0) > 0 then
		local ties = Comp.bracket(draw.size)
		local res = resList(draw)
		local fi = #ties
		local a, b = Comp.sides(ties, res, fi)
		if a and b then
			local ha, hb = draw.seeds[draw.slots[a]].name, draw.seeds[draw.slots[b]].name
			archCL = { "CHAMPIONS LEAGUE FINAL", ha, hb, res[fi] and Comp.scoreText(res[fi]) or "", res[fi] and "FULL TIME" or "NEXT FINAL" }
		end
	end
	archRefresh()
end

-- A TIE THAT'S JUST BEEN PLAYED: kept (tried again if the store doesn't answer: he's played a whole match for it), then the
-- prizes, once his screen has had time to show the end. T = { week, i, size, a, b (user ids) }
local clOn = {} -- the ties being played on this server: T -> { me, at }. The claim's kept up while they are (clTick)
local function keepTie(T, result, who)
	clOn[T] = nil
	local function mark(on) for _, x in ipairs(who) do x.profile.clSaving = on end end
	mark(true)
	for _, x in ipairs(who) do x.profile.clHold = now() + Comp.FINAL_SETTLE end
	task.spawn(function()
		local kept
		for try = 1, 6 do
			kept = commitTie(T.week, T.i, result)
			if kept then break end
			task.wait(try * 2)
		end
		mark(nil)
		if not kept or kept.who ~= result.who or kept.at ~= result.at then
			for _, x in ipairs(who) do
				notice(x.player, kept and "That tie had already been played: " .. Comp.scoreText(kept) or "The Champions League couldn't save your tie. Sorry! You can play it again.")
			end
			return
		end
		task.wait(Comp.FINAL_SETTLE)
		for _, x in ipairs(who) do
			if ctx.profiles[x.player] == x.profile then checkPrizes(x.player, x.profile, T.week) end -- (gone: he gets it when he's next on)
		end
		clArch(readDraw(T.week, true))
	end)
end
-- his full-time screen. side = which side of the match he was
local function clExtra(T, r, side, x, result, foeName)
	local won = (result.win == "a") == (T.a == x.player.UserId)
	return { coinsEarned = 0, backTo = "CL", levelNews = r.forfeit ~= side and ctx.giveXP(x.profile, r, side) or nil,
		competition = string.format("Champions League %s: %s", string.lower(Comp.roundName(T.size)):gsub("s$", ""),
			won and (T.size == 1 and "CHAMPIONS!" or "you're through!") or "you're out. Unlucky!"),
		trophyParty = won and T.size == 1 and { kind = "champions", title = "CHAMPIONS!", line = "Champions League winners: beat " .. foeName .. " in the final" } or nil }
end
function clAnswer(player, yes)
	local ask = clAsks[player]
	if not ask or ask.say then return nil end
	if yes and ctx.tieBusy(player) then return "Finish what you're doing first, then press PLAY!" end
	ask.say = yes and "yes" or "no"
	return yes and "Kick off!" or "Your team will play it for you."
end
-- T is claimed: kick off. me = { player, profile }; other = his seed; theirs = his team; foe = { player, profile } if he's playing too
local function startCL(T, me, other, theirs, foe)
	local flip = T.b == me.player.UserId -- (he's always the match's home side)
	local contest = { name = "CHAMPIONS LEAGUE", round = T.size == 4 and "QUARTER FINAL" or T.size == 2 and "SEMI FINAL" or "FINAL", cup = true }
	local function resultOf(r)
		local result = Comp.playedResult(r, flip)
		result.by, result.who, result.at = "play", me.player.UserId, os.time()
		return result
	end
	clOn[T] = { me = me, at = now() }
	if foe then
		local m = ctx.tieDuel(me.player, foe.player, { contest = contest, settle = function(D)
			local r = Engine.result(D.m)
			local result = resultOf(r)
			keepTie(T, result, { me, foe })
			return { home = clExtra(T, r, "home", me, result, other.name), away = clExtra(T, r, "away", foe, result, me.profile.clubName) }
		end })
		if m then return true end
	end
	return ctx.tieSolo(me.player, theirs, { contest = contest, patient = true, done = function(r)
		local result = resultOf(r)
		keepTie(T, result, { me })
		return clExtra(T, r, "home", me, result, other.name)
	end }) ~= nil
end

-- PLAY your tie. The match comes to his screen like a challenge does (started = true); message = why it can't
local function playTie(player)
	local profile = ctx.profiles[player]
	if clOff or not mainStore then return { message = clOff or "The Champions League is resting just now. Try later." } end
	if not profile or profile.clBusy then return { message = "Just a moment..." } end
	if now() - (profile.clPlayAt or -math.huge) < Comp.CL_PLAY_COOLDOWN then return { message = "Your lads need a breather. Try again in a few seconds." } end
	profile.clBusy = true
	profile.clPlayAt = now()
	local out = (function()
		local week = Comp.weekOf(os.time())
		local draw = readDraw(week, true)
		if not draw or (draw.size or 0) == 0 then return { message = "There's no Champions League this week." } end
		local slot = seedSlotOf(draw, player.UserId)
		if not slot then return { message = "You're not in this week's Champions League." } end
		local ties = Comp.bracket(draw.size)
		local res = resList(draw)
		local i
		for j in ipairs(ties) do
			local a, b = Comp.sides(ties, res, j)
			if (a == slot or b == slot) and not res[j] then i = j end
		end
		if not i then return { message = "You've no tie to play just now." } end
		local a, b = Comp.sides(ties, res, i)
		if not (a and b) then return { message = "Your next opponent isn't known yet." } end
		local meA = a == slot
		local other = draw.seeds[draw.slots[meA and b or a]]
		if ctx.tieBusy(player) then return { message = "Finish what you're doing first." } end
		if clAsks[player] then return { message = "You've been asked to play it: press PLAY! on the card." } end
		if cupWaiting(player) then return { message = "Your Server Cup tie's ready: play that one first." } end
		local theirs, okRead = snapTeam(other.id)
		if not okRead or not ctx.teamFor(player) then return { message = "Couldn't get the teams. Try again in a minute." } end
		local id = player.UserId
		local said = claimTie(week, i, id)
		if ctx.tieBusy(player) or cupWaiting(player) then -- (something started while the store was answering)
			if said == "ok" then claimTie(week, i, id, true) end
			return { message = "Finish what you're doing first." }
		end
		if said == "taken" then return { message = other.name .. " is playing this tie right now! Come back soon for the result." } end
		if said == "played" then return { message = "This tie has just been played." } end
		if said ~= "ok" then return { message = "Couldn't reach the Champions League. Try again in a minute." } end
		if not theirs then
			local kept = commitTie(week, i, { ag = 0, bg = 0, by = "walkover", win = meA and "a" or "b", who = id, at = os.time() })
			if not kept then return { message = "Couldn't save the result, so it didn't count. Try again in a minute." } end
			checkPrizes(player, profile, week)
			clArch(readDraw(week, true))
			return { message = "Your opponent's team couldn't be found, so you go through on a walkover." }
		end
		local T = { week = week, i = i, size = ties[i].size, a = meA and id or other.id, b = meA and other.id or id }
		local me = { player = player, profile = profile }
		local function go(foe)
			local ok, on = pcall(startCL, T, me, other, theirs, foe)
			if ok and on then return true end
			if not ok then warn("[Competitions] Champions League tie: " .. tostring(on)) end
			clOn[T] = nil
			claimTie(week, i, id, true) -- given back
			return false
		end
		-- the other one's on this server too: does he want to play it?
		local foePlayer = Players:GetPlayerByUserId(other.id)
		local foeProfile = foePlayer and ctx.profiles[foePlayer]
		if foeProfile and not ctx.tieBusy(foePlayer) and not clAsks[foePlayer] and not cupWaiting(foePlayer) then
			local ask = {}
			clAsks[foePlayer], clAsks[player] = ask, { say = "yes" }
			NewsEvent:FireClient(foePlayer, { kind = "tie", cup = "Champions League", round = string.lower(Comp.roundName(T.size)):gsub("s$", ""),
				foe = profile.clubName, seconds = Comp.TIE_ASK })
			task.spawn(function()
				local t0 = now()
				while not ask.say and now() - t0 < Comp.TIE_ASK and ctx.profiles[foePlayer] and ctx.profiles[player] do task.wait(0.25) end
				clAsks[foePlayer], clAsks[player] = nil, nil
				if not ctx.profiles[player] or ctx.tieBusy(player) then
					claimTie(week, i, id, true)
					if ctx.profiles[player] then notice(player, "Your Champions League tie didn't start: you were busy. Press PLAY TIE again.") end
					return
				end
				local yes = ask.say == "yes" and ctx.profiles[foePlayer] == foeProfile and not ctx.tieBusy(foePlayer)
				if not yes then theirs = ctx.profiles[foePlayer] and ctx.teamFor(foePlayer) or theirs end
				if not go(yes and { player = foePlayer, profile = foeProfile } or nil) then notice(player, "The tie couldn't start. Try again in a minute.") end
			end)
			return { message = "Asking " .. other.name .. " if they want to play it with you..." }
		end
		if not go() then return { message = "The tie couldn't start. Try again in a minute." } end
		return { started = true }
	end)()
	profile.clBusy = false
	return out
end

local function clView(player)
	local profile = ctx.profiles[player]
	local v = { rules = string.format("Season fixtures (league and cup) earn points: %d a win, %d a draw (%d fixtures a day count; friendlies and challenges don't). Each Monday last week's top 8 (top 4 if fewer) play a knockout: quarter finals open Monday, semis Wednesday, final Friday. Play your tie whenever you like; one left unplayed is simulated. Prizes: quarter finals %d, semis %d, final %d, winners %d coins + %d packs + a CLASSIC PACK + trophy.",
		Comp.CL_WIN, Comp.CL_DRAW, Comp.CL_DAILY_CAP, Comp.CL_PRIZES.QF, Comp.CL_PRIZES.SF, Comp.CL_PRIZES.F, Comp.CL_PRIZES.W, Comp.CL_WIN_PACKS) }
	if clOff or not mainStore then
		v.off = clOff or "The Champions League is resting just now. Try again later."
		return v
	end
	if not profile then return v end
	local t = os.time()
	local week = Comp.weekOf(t)
	local cl = profile.cl
	v.points = cl.week == week and cl.points or 0
	v.today = cl.day == math.floor(t / 86400) and cl.today or 0
	v.cap = Comp.CL_DAILY_CAP
	v.day = Comp.dayOf(t)
	local rows = readTable(week)
	if rows then
		v.table = {}
		for i, row in ipairs(rows) do
			if row.id == player.UserId then v.rank = i end
			if i <= 8 then
				local who = nameOf(row.id)
				table.insert(v.table, { rank = i, name = who.name, style = who.style, points = row.points, you = row.id == player.UserId })
			end
		end
		v.ranked = #rows
	end
	local draw = readDraw(week)
	if draw then
		v.size = draw.size or 0
		if v.size > 0 then
			local ties = Comp.bracket(draw.size)
			local res = resList(draw)
			local slot = seedSlotOf(draw, player.UserId)
			v.bracket = bracketView(ties, res, function(s) return draw.seeds[draw.slots[s]].name end, slot, false, function(s) return draw.seeds[draw.slots[s]].style end)
			if slot then
				for i, tie in ipairs(ties) do
					local a, b = Comp.sides(ties, res, i)
					if (a == slot or b == slot) and not res[i] then
						v.myTie = { round = Comp.roundName(tie.size), open = a ~= nil and b ~= nil, playing = claimed(draw, i, player.UserId) or nil,
							opponent = (a and b) and draw.seeds[draw.slots[a == slot and b or a]].name or nil }
					end
				end
				v.finish = Comp.finishOf(ties, res, slot)
			end
		end
	end
	return v
end

-- a normal match or challenge finished: count its points (StickerServer's fullTime calls this).
-- Returns a short line for full time, or nil.
function Comp.matchPlayed(player, profile, gf, ga)
	local got, counted = Comp.countMatch(profile.cl, os.time(), gf, ga)
	profile.clSnapDirty = true
	profile.dirty = true
	if not counted then
		return string.format("Champions League: %d fixtures a day count, so this one didn't.", Comp.CL_DAILY_CAP)
	end
	profile.clPointsDirty = true
	if got > 0 then
		return string.format("Champions League: +%d points (%d this week).", got, profile.cl.points)
	end
	return nil
end

-- send weekly points and the team snapshot to the DataStores (only what changed)
local function flush(player, profile, force)
	if clOff or not teamStore then return end
	if profile.canSave == false then return end -- his save didn't load: these aren't his real points or team, and they'd go over them
	if profile.clPointsDirty then
		local ordered = pointsStore(profile.cl.week)
		-- marked as sent BEFORE sending (21 Dec): a match that finishes during the send marks it again, so its points
		-- go next time (they used to be wiped as "sent"). A failed send is put back.
		local points = profile.cl.points
		if ordered then
			profile.clPointsDirty = false
			if not storeCall("Saving points", function() ordered:SetAsync(tostring(player.UserId), points) end) then
				profile.clPointsDirty = true
			end
		end
	end
	if profile.clSnapDirty and (force or now() - (profile.clSnapAt or -math.huge) > 60) then
		local snap = ctx.snapshot(player)
		if snap then
			profile.clSnapDirty = false
			if storeCall("Saving a team", function() teamStore:SetAsync("u" .. player.UserId, snap) end) then
				profile.clSnapAt = now()
			else
				profile.clSnapDirty = true
			end
		end
	end
end

-- a prize kept for you while you were away (server cup) comes back when you join
local function claimWaiting(player, profile)
	if not mainStore or not profile.canSave then return end
	local got
	local ok = storeCall("Claiming prizes", function()
		mainStore:UpdateAsync("prize_" .. player.UserId, function(old)
			if type(old) ~= "table" or next(old) == nil then
				got = nil
				return nil
			end
			got = old
			return {}
		end)
	end)
	if ok and got then
		addPrize(profile, {
			coins = math.max(0, math.floor(tonumber(got.coins) or 0)), packs = math.max(0, math.floor(tonumber(got.packs) or 0)),
			classicPacks = math.max(0, math.floor(tonumber(got.classicPacks) or 0)),
			cupClassic = math.max(0, math.floor(tonumber(got.cupClassic) or 0)),
			serverCups = math.max(0, math.floor(tonumber(got.serverCups) or 0)),
			championsLeagues = math.max(0, math.floor(tonumber(got.championsLeagues) or 0)),
		})
		-- saved at once (21 Dec): the store's copy is already emptied, so waiting for the autosave risked losing it.
		-- (If this save fails the change stays unsaved-yet and the autosave keeps trying, as for anything else.)
		if ctx.saveNow then pcall(ctx.saveNow, player, profile) end
		ctx.pushState(player)
		notice(player, string.format("Prizes from while you were away: +%d coins.", math.floor(tonumber(got.coins) or 0)))
	end
end

function Comp.joined(player, profile)
	task.spawn(function()
		claimWaiting(player, profile)
		local week = Comp.weekOf(os.time())
		for back = 0, 6 do checkPrizes(player, profile, week - back) end -- (away a few weeks: it's still his. cl.prized remembers 8, so never twice)
		if cup then NewsEvent:FireClient(player, { kind = "cup", cup = cupView(player) }) end
	end)
end

function Comp.leaving(player, profile)
	local t0 = now()
	while profile.clSaving and now() - t0 < 10 do task.wait(0.1) end -- (a tie finished for him as he left)
	pcall(flush, player, profile, true)
end

-- every half second: the server cup moves on
function Comp.cupTick()
	local ok, err = pcall(cupTick)
	if not ok then warn("[Competitions] Cup: " .. tostring(err)) end
end
-- every minute: save points and teams, settle old ties, prizes, League Arch
function Comp.clTick()
	if clOff or not mainStore then return end
	local ok, err = pcall(function()
		for player, profile in pairs(ctx.profiles) do flush(player, profile) end
		-- a slow one (a phone put down now and then) is still his after CL_CLAIM: only a crashed server lets it go
		local renew = {}
		for T, on in pairs(clOn) do
			if not ctx.profiles[on.me.player] or not ctx.tieBusy(on.me.player) then clOn[T] = nil
			elseif now() - on.at > Comp.CL_RENEW then on.at = now() table.insert(renew, { T, on.me.player.UserId }) end
		end
		for _, x in ipairs(renew) do claimTie(x[1].week, x[1].i, x[2]) end
		local week = Comp.weekOf(os.time())
		settle(week - 1)
		local draw = settle(week)
		for player, profile in pairs(ctx.profiles) do
			if now() >= (profile.clHold or 0) then -- (not while his screen's still showing the end of the tie)
				checkPrizes(player, profile, week)
				checkPrizes(player, profile, week - 1)
			end
		end
		clArch(draw)
	end)
	if not ok then warn("[Competitions] Champions League: " .. tostring(err)) end
end

------------------------------------------------------------
-- START: ctx comes from StickerServer
------------------------------------------------------------
function Comp.start(c)
	ctx = c
	Data, Engine, Players = c.Data, c.Engine, c.Players
	local remotes = c.remotes
	local action = Instance.new("RemoteFunction")
	action.Name = "Competition"
	action.Parent = remotes
	NewsEvent = Instance.new("RemoteEvent")
	NewsEvent.Name = "CompetitionNews"
	NewsEvent.Parent = remotes

	if not c.DataStoreService then
		clOff = c.isStudio and "The Champions League is not available in Studio (turn on API access in Game Settings > Security)."
			or "The Champions League is resting just now (saving is off). Try again later."
	else
		local ok, err = pcall(function()
			mainStore = c.DataStoreService:GetDataStore(Comp.MAIN_STORE)
			teamStore = c.DataStoreService:GetDataStore(Comp.TEAMS_STORE)
		end)
		if not ok then
			mainStore, teamStore = nil, nil
			clOff = c.isStudio and "The Champions League is not available in Studio (turn on API access in Game Settings > Security)."
				or "The Champions League is resting just now. Try again later."
			warn("[Competitions] Champions League is off: " .. tostring(err))
		end
	end

	local busy = {}
	action.OnServerInvoke = function(player, what)
		if busy[player] then return { message = "Just a moment..." } end
		busy[player] = true
		local ok, out = pcall(function()
			if what == "cup" then return { cup = cupView(player) }
			elseif what == "start" then local m = startCup(player); return { message = m, cup = cupView(player) }
			elseif what == "join" then local m = joinCup(player); return { message = m, cup = cupView(player) }
			elseif what == "go" then
				local cc = cup
				if cc and cc.phase == "signup" and cc.starter == player.UserId and humansIn(cc) >= Comp.MIN_HUMANS then
					closeSignup(cc)
					return { message = "Sign-ups closed. The draw is made!", cup = cupView(player) }
				end
				return { message = "You need at least 2 players to start.", cup = cupView(player) }
			elseif what == "tieYes" or what == "tieNo" then local m = answerTie(player, what == "tieYes"); return { message = m, cup = cupView(player) }
			elseif what == "watch" then return { match = lastFinal }
			elseif what == "cl" then return { cl = clView(player) }
			elseif what == "clPlay" then return playTie(player)
			end
			return nil
		end)
		busy[player] = nil
		if not ok then warn("[Competitions] " .. tostring(out)); return { message = "Something went wrong. Try again." } end
		return out
	end

	-- the server cup's clock, and the Champions League's (tests call the ticks themselves)
	if not c.noLoops then
		task.spawn(function()
			while true do
				task.wait(0.5)
				Comp.cupTick()
			end
		end)
		task.spawn(function()
			task.wait(5)
			while true do
				Comp.clTick()
				task.wait(55 + math.random() * 10) -- servers don't all ask at once
			end
		end)
	end
	archRefresh()
end

return Comp
