-- DuelServer: PLAYER V PLAYER, LIVE (Mark, 22 Dec 2026: "when two players are playing against each other, it should feel
-- like you're playing the computer, so you should both get choices. And have to watch the game... make the skip button
-- available but only if both players agree").
-- ModuleScript named exactly `DuelServer`, in ServerScriptService next to StickerServer.
-- Missing = challenges are played in one go, as before.
--
-- How it works: a challenge asks the other player first (ACCEPT / NOT NOW). Then ONE match runs here for both. Each
-- screen is the normal match screen: it shows its own player as "home" and asks for the next few minutes with the same
-- remotes as a normal match (PlayOn, TakeShot, SecondHalf). Here those calls WAIT until both players have got that far
-- (or the one whose shot / save / choice it is has made it), then each gets the match from his own side.
-- A player who leaves: the match is finished as it stands, both are paid, the other one watches the rest.
-- Nobody can hold it up for ever: after WAIT seconds the match goes on without his answer.
local Duel = {}
local Pens = {} -- PENALTY SHOOTOUT, below

Duel.ASK_LIFE = 20 -- seconds to answer a challenge
Duel.ASK_AGAIN = 10 -- seconds before asking the same or another player again
Duel.NO_AGAIN = 60 -- ...and before asking somebody who's just said NOT NOW
Duel.AGAIN_LIFE = 300 -- REMATCH works for this long after full time
Duel.KICKS = 5 -- a shootout: this many each, then sudden death
Duel.WAIT = 75 -- longest wait at one stop (20 s + 12 s for a shot, 20 s for the SUBS panel, and slow talkers)
Duel.WAIT_AWAY = 6 -- ...once he's missed two in a row (he's put the phone down); back to normal when he answers
Duel.SKIP_LIFE = 20 -- a "let's skip" waits this long for the other player to agree
Duel.TICKET = 5 -- coins to watch a match between two other players
Duel.GATE_SHARE = 1 -- how much of the ticket money the home club gets at full time (1 = all of it)
Duel.TICKET_GAP = 0.5 -- seconds between one player's ticket presses
Duel.TICKET_BACK = 30 -- seconds in which a screen that can't show the match gets its coins back

local ctx -- see Duel.start
local event -- RemoteEvent "Duel"
local asks = {} -- owner -> { from, at }
local lastAsk = {} -- visitor -> os.clock()
local saidNo = {} -- visitor -> { [owner] = when he said NOT NOW }
local lastFoe = {} -- player -> { foe, pens, host, at }: who REMATCH is against

local function now() return ctx.now() end
local function nameOf(p) return p.DisplayName or p.Name end
local function send(player, info) if event and player.Parent then event:FireClient(player, info) end end
local function other(side) return side == "home" and "away" or "home" end

------------------------------------------------------------
-- THE MATCH FROM ONE SIDE. The engine has the visitor as "home" and the ground's owner as "away"; every screen shows
-- its own player as "home", so the owner's copy is turned round. What the other player did with his own shot, save or
-- choice is acted out by his screen only, and "You read him perfectly!" isn't said to the man who missed.
------------------------------------------------------------
local WAITING = { choice = "%s is making a decision...", shot = "%s is lining up a shot...", save = "%s's keeper is getting ready..." }
local THINKING = { allout = "%s are behind, and the manager has a big decision to make.", tenmen = "%s's manager has a decision to make about the ten men." }

local function swapped(t) return { home = t.away, away = t.home } end
function Duel.viewOf(r, side)
	local turn = side == "away"
	local function to(s) return turn and s and other(s) or s end
	local out = {}
	for k, v in pairs(r) do out[k] = v end
	out.events = {}
	for i, e in ipairs(r.events) do
		local c = {}
		for k, v in pairs(e) do c[k] = v end
		c.side = to(e.side)
		if e.yours and e.by ~= side and e.by ~= "both" then c.yours, c.dived, c.why = nil, nil, nil end
		if e.kind == "choice" and e.step == "setup" and e.side ~= side and THINKING[e.call] then
			c.text = string.format(THINKING[e.call], e.side == "home" and r.homeName or r.awayName)
		end
		c.by = nil
		out.events[i] = c
	end
	out.attacks = {}
	for i, a in ipairs(r.attacks) do out.attacks[i] = { minute = a.minute, side = to(a.side) } end
	out.efforts = {}
	for i, a in ipairs(r.efforts or {}) do out.efforts[i] = { minute = a.minute, side = to(a.side), on = a.on } end
	if turn then
		out.homeGoals, out.awayGoals = r.awayGoals, r.homeGoals
		out.homeXI, out.awayXI = r.awayXI, r.homeXI
		if r.pens then out.pens = { home = r.pens.away, away = r.pens.home, won = r.pens.won and other(r.pens.won) } end -- (a cup tie's shootout)
		out.forfeit, out.scored = to(r.forfeit), r.scored and swapped(r.scored) or nil
		out.styles, out.subsUsed, out.stats = swapped(r.styles), swapped(r.subsUsed), swapped(r.stats)
		if r.motm then
			out.motm = {}
			for k, v in pairs(r.motm) do out.motm[k] = v end
			out.motm.side = to(r.motm.side)
		end
	end
	return out
end

-- what one player's screen is sent
local function payloadFor(D, S)
	local E, m = ctx.Engine, D.m
	local r = E.result(m)
	r.homeName, r.awayName = m.home.name, m.away.name
	local out = ctx.payload(S.profile, S.live, Duel.viewOf(r, S.side), S.side)
	out.homeName, out.awayName = nil, nil
	local his = E.pendingFor(m, S.side)
	out.pendingShot = his and E.pendingShot(m, S.side) or nil
	if out.pendingShot and out.pendingShot.side then out.pendingShot.side = "home" end
	out.lastShot = S.lastShot
	out.halfTime = m.minute == 45 and not m.pending and not D.secondHalf
	out.coach = out.halfTime and E.coach and E.coach(m, S.side, false) or nil
	out.challenge = true
	out.duel = { with = nameOf(D[other(S.side)].player) }
	if D.cup then out.contest, out.backTo = D.cup.contest, "CUPS" end
	if m.pending and not his then
		local c = m.pending
		out.duel.waiting = string.format(WAITING[c.choice and "choice" or c.defend and "save" or "shot"], out.duel.with)
	end
	out.derby = not D.cup and { title = string.format("DERBY DAY: %s v %s", S.profile.clubName, D[other(S.side)].profile.clubName) } or nil
	out.bench = ctx.bench(S.profile, m, S.side) -- (always: SUBS can be open while the match waits at a shot)
	out.state = ctx.state(S.profile)
	if D.pens then Pens.payload(D, S, out) end
	return out
end

------------------------------------------------------------
-- PENALTY SHOOTOUT (Mark, 28 Dec): walk up to somebody and play one, no match first. Five kicks each, turn about, then sudden
-- death. The same live game as a match (D, wait, progress) with nothing but ONE AGAINST ONE penalties in it (Engine.spotKick).
-- D.pens = { home = { true, false... }, away = {...}, won = side }. The one who asked shoots first; in a rematch, the other one.
-- It never counts as a match: no record, tiredness, injuries or XP. Coins: ctx.pensSettle.
------------------------------------------------------------
function Pens.winner(home, away) return ctx.Engine.shootoutWinner(home, away, Duel.KICKS) end
function Pens.next(D)
	local P = D.pens
	local side = #P.home == #P.away and "home" or "away"
	ctx.Engine.spotKick(D.m, side, #P[side] + 1)
end
-- a kick's been taken: true = that settles it
function Pens.taken(D, side)
	local P = D.pens
	table.insert(P[side], D.m.lastShot.outcome == "goal")
	P.won = Pens.winner(P.home, P.away)
	if not P.won then Pens.next(D) end
	return P.won ~= nil
end
function Pens.payload(D, S, out)
	local P = D.pens
	out.events, out.derby, out.notes, out.coach, out.halfTime, out.bench = {}, nil, {}, nil, nil, nil
	out.shootout = { mine = table.clone(P[S.side]), theirs = table.clone(P[other(S.side)]), kicks = Duel.KICKS,
		won = P.won and P.won == S.side or nil, lost = P.won and P.won ~= S.side or nil, left = P.left }
end

-- AGAINST THE COMPUTER (Mark, 28 Dec: "Go ahead"): the same screen and kicks with nobody else needed, from MORE GAMES. The kicks are
-- a cup tie's (Engine.onlyPens: YOUR SHOT, then YOUR SAVE). D.solo: no second side, so nothing here ever waits.
-- Coins and the winning run: ctx.soloSettle. Each win in a row brings a better club next time (ctx.soloOff),
-- and kicks that are a bit harder: the first is a kind one, the sixth is a cup tie's.
Pens.SOLO_LIFE = 150 -- seconds without a kick (his screen has gone wrong): it's dropped, so he can play again
Pens.SOLO_GAP = 1 -- seconds between two presses
function Pens.look(D, extra)
	local S, P = D.home, D.m.pens
	local out = ctx.payload(S.profile, S.live, ctx.Engine.result(D.m))
	out.cupPens, out.events, out.notes, out.coach, out.halfTime, out.bench = nil, {}, {}, nil, nil, nil
	out.homeGoals, out.awayGoals = 0, 0
	for _, x in ipairs(P.home) do if x then out.homeGoals += 1 end end
	for _, x in ipairs(P.away) do if x then out.awayGoals += 1 end end
	out.shootout = { mine = table.clone(P.home), theirs = table.clone(P.away), kicks = Duel.KICKS,
		won = P.won == "home" or nil, lost = P.won == "away" or nil }
	out.solo, out.backTo = true, "HUB" -- (CONTINUE: back to MORE GAMES)
	for k, v in pairs(extra or {}) do out[k] = v end
	out.state = ctx.state(S.profile)
	S.stop = D.m.pending
	return out
end
function Pens.solo(player)
	local p = ctx.profiles[player]
	if not p or not ctx.soloOff then return end
	if now() - (p.soloAt or -math.huge) < Pens.SOLO_GAP then return end
	p.soloAt = now()
	local why = (p.duel or p.live) and "Finish your match first." or p.opening and "Finish opening your pack first."
		or ctx.trading and ctx.trading(player) and "Finish the trade first." or nil
	if why then ctx.notice(player, why) return end
	local live = ctx.soloOff(player, p)
	ctx.Engine.onlyPens(live.m, 1 - 0.2 * math.min(p.solo and p.solo.run or 0, 7))
	local D = { solo = true, m = live.m, at = now(), home = { side = "home", player = player, profile = p, live = live } }
	p.duel = D
	local function check()
		if p.duel ~= D then return end
		if now() - D.at > Pens.SOLO_LIFE then Pens.soloEnd(D) else ctx.later(30, check) end
	end
	if ctx.later then ctx.later(30, check) end
	ctx.show(player, Pens.look(D))
	return D
end
-- it stops here. left = he's shut the game: a loss, and no coins for it. Otherwise (no kick for ages) the computer takes the rest
function Pens.soloEnd(D, left)
	if D.done then return end
	local S = D.home
	D.done, S.profile.duel = true, nil
	for _ = 1, left and 0 or 100 do
		if D.m.pens.won or not D.m.pending then break end
		ctx.Engine.takeShot(D.m, nil)
	end
	ctx.soloSettle(S.profile, not left and D.m.pens.won == "home", left)
end
function Pens.soloKick(D, S, aim)
	if not D.m.pending or S.stop ~= D.m.pending then return nil end
	D.at = now()
	ctx.Engine.takeShot(D.m, aim)
	if not D.m.pens.won then return Pens.look(D) end
	D.done, S.profile.duel = true, nil
	return Pens.look(D, ctx.soloSettle(S.profile, D.m.pens.won == "home"))
end

------------------------------------------------------------
-- THE CLOCK: one match, two players
------------------------------------------------------------
local function moved(D)
	D.v += 1
	D.at = now()
	D.home.answer, D.away.answer = nil, nil
end
local function nextStop(D)
	return math.min(D.secondHalf and ctx.Engine.lastMinute(D.m) or 45, (math.floor(D.m.minute / ctx.STEP) + 1) * ctx.STEP)
end

------------------------------------------------------------
-- TICKETS (Mark: "watch other players' matches when two players play each other, by buying a ticket"). Everyone else in the
-- server is told a match is on; a ticket holder's screen plays it out on the owner's real pitch (LivePitchServer, which
-- keeps each part back until both players' screens have shown it). Nothing a fan sends reaches the match.
-- D.fans[player] = { paid, at, back (he's had his coins back) }. The coins go to the home club at full time.
------------------------------------------------------------
local gates = {} -- match number -> D: the matches tickets are on sale for
local gateNo = 0
local lastTicket = setmetatable({}, { __mode = "k" }) -- player -> now()

local function busyFan(player)
	local p = ctx.profiles[player]
	return not p or p.duel ~= nil or p.live ~= nil
end
local function gateList()
	local list = {}
	for no, D in pairs(gates) do
		table.insert(list, { id = no, home = D.away.profile.clubName, away = D.home.profile.clubName })
	end
	table.sort(list, function(x, y) return x.id < y.id end)
	return list
end
-- which matches are on, for the MORE GAMES card; new = one that's just started (not for anyone in a match)
local function tellGates(new)
	if not ctx.everyone then return end
	local list = gateList()
	for _, player in ipairs(ctx.everyone()) do
		send(player, { t = "matches", list = list, price = Duel.TICKET, new = not busyFan(player) and new or nil })
	end
end
local function openGate(D, first)
	local pitch = ctx.pitch
	if not pitch then return end -- no LivePitchServer: nowhere to watch from
	for _, side in ipairs({ "home", "away" }) do pitch.leaveSeat(D[side].player) end
	if not pitch.duelStart(D, D.away.player, D.home.player, first) then return end
	gateNo += 1
	D.gateNo, D.fans = gateNo, {}
	gates[gateNo] = D
	tellGates(gateNo)
end
local function showFans(D)
	if not D.fans then return end
	local m = D.m
	local r = ctx.Engine.result(m)
	r.homeName, r.awayName = m.home.name, m.away.name
	local v = Duel.viewOf(r, "away") -- the pitch is the owner's: he's "home" on it
	local why = m.pending and "choice" or m.minute == 45 and not D.secondHalf and "half" or nil
	ctx.pitch.duelStep(D, v.events, m.minute, why, D.done and { v.homeGoals, v.awayGoals } or nil, r.last)
end
local function payBack(D, fan)
	local F, p = D.fans[fan], ctx.profiles[fan]
	if not F or F.back then return end
	F.back = true
	if not p then return end -- he's gone: his save's closed
	p.coins += F.paid
	p.dirty = true
	if ctx.push then ctx.push(fan) end
end
-- full time: no more tickets, and what the home club takes at the gate (words for the owner's full-time screen)
local function shutGate(D)
	if not D.fans then return nil end
	gates[D.gateNo] = nil
	local fans, money = 0, 0
	for _, F in pairs(D.fans) do
		if not F.back then
			fans += 1
			money += F.paid
		end
	end
	money = math.floor(money * Duel.GATE_SHARE)
	tellGates(nil)
	if money <= 0 then return nil end
	D.away.profile.coins += money
	D.away.profile.dirty = true
	return string.format("%d %s bought a ticket: +%d coins.", fans, fans == 1 and "fan" or "fans", money)
end
function Duel.ticket(player, no)
	local at = lastTicket[player]
	if at and now() - at < Duel.TICKET_GAP then return end
	lastTicket[player] = now()
	local p = ctx.profiles[player]
	if not p then return end
	local D = type(no) == "number" and gates[no] or nil
	if not D or D.done then ctx.notice(player, "That match is over. No coins taken.") return end
	if busyFan(player) then ctx.notice(player, "Finish your match first.") return end
	if p.opening then ctx.notice(player, "Finish opening your pack first.") return end
	if ctx.trading and ctx.trading(player) then ctx.notice(player, "Finish the trade first.") return end
	local F = D.fans[player]
	if F and F.back then ctx.notice(player, "You can't watch that match. You got your coins back.") return end
	if not F and p.coins < Duel.TICKET then
		ctx.notice(player, string.format("A ticket is %d coins. Play a match to earn some!", Duel.TICKET))
		return
	end
	ctx.pitch.leaveSeat(player) -- one match at a time
	if not F then -- (a ticket lasts the whole match: he can leave and come back)
		p.coins -= Duel.TICKET
		p.dirty = true
		D.fans[player] = { paid = Duel.TICKET, at = now() }
		if ctx.push then ctx.push(player) end
	end
	local ok, seated = pcall(ctx.pitch.admit, D, player)
	if not ok or not seated then
		pcall(ctx.pitch.leaveSeat, player)
		payBack(D, player)
		ctx.notice(player, "The match can't be shown. You got your coins back.")
	end
end
-- his screen couldn't show it: his coins back, once, and only just after he bought it
function Duel.ticketBack(player)
	for _, D in pairs(gates) do
		local F = D.fans[player]
		if F and not F.back and not D.done and now() - F.at <= Duel.TICKET_BACK then
			ctx.pitch.leaveSeat(player)
			payBack(D, player)
			ctx.notice(player, "The match can't be shown. You got your coins back.")
			return
		end
	end
end
function Duel.sendMatches(player)
	local at = lastTicket[player]
	if at and now() - at < Duel.TICKET_GAP then return end
	lastTicket[player] = now()
	send(player, { t = "matches", list = gateList(), price = Duel.TICKET })
end
-- the owner's leaving and his ground goes with him: nobody can watch the rest
local function groundGone(D)
	if not D.fans then return end
	for fan, F in pairs(D.fans) do
		if not F.back then
			payBack(D, fan)
			ctx.notice(fan, "The home team left, so you got your coins back.")
		end
	end
	ctx.pitch.duelClose(D)
end

-- full time: paid once, each side's last look at the match kept for his screen
local function finish(D)
	if D.done then return end
	D.done = true
	for _, side in ipairs({ "home", "away" }) do
		D[side].profile.duel = nil
	end
	for _, side in ipairs(D.cup and {} or { "home", "away" }) do -- (no rematch of a cup tie)
		lastFoe[D[side].player] = { foe = D[other(side)].player, pens = D.pens ~= nil, host = D.away.player, at = now() }
	end
	local ok, extra = pcall(D.cup and D.cup.settle or D.pens and ctx.pensSettle or ctx.settle, D)
	if not ok then warn("[Duel] full time: " .. tostring(extra)) end
	local okGate, gate = pcall(shutGate, D) -- TICKETS: the owner's told on his full-time screen
	if not okGate then warn("[Duel] gate: " .. tostring(gate)) end
	if okGate and gate and ok and type(extra) == "table" and extra.away then
		extra.away.derbyNews = (extra.away.derbyNews and extra.away.derbyNews .. "  " or "") .. gate
	end
	pcall(showFans, D)
	for _, side in ipairs({ "home", "away" }) do
		local S = D[side]
		local okP, out = pcall(payloadFor, D, S)
		if okP then
			for k, v in pairs(ok and type(extra) == "table" and extra[side] or {}) do out[k] = v end
			out.duel = nil -- it's only a recording now: this player can skip on his own
			out.duelDone = true
			out.rematch = not D.quit and not D.cup and { name = nameOf(D[other(side)].player), pens = D.pens ~= nil } or nil
			out.state = ctx.state(S.profile)
			S.final = out
		else
			warn("[Duel] last look: " .. tostring(out))
			S.final = { gone = true }
		end
	end
	D.v += 1
end

-- play whatever's left with nobody choosing anything (both skipped, or one left)
local function playOut(D)
	if D.done then return end
	if D.pens then -- one left (the other one wins), or something broke: it stops here
		local P = D.pens
		local h, a = ctx.Engine.result(D.m).homeGoals, ctx.Engine.result(D.m).awayGoals
		P.won = P.won or D.quit and other(D.quit) or h > a and "home" or a > h and "away" or math.random() < 0.5 and "home" or "away"
		P.left = D.quit ~= nil or nil
		D.m.pending, D.home.lastShot, D.away.lastShot = nil, nil, nil
		finish(D)
		return
	end
	D.m.duel = nil
	if D.forfeit and D.m.pens then D.m.pending, D.home.lastShot, D.away.lastShot = nil, nil, nil end -- (a cup tie's shootout: no more kicks)
	for _ = 1, 2 do -- (twice: a free kick's own shot)
		local c = D.m.pending
		if not c then break end
		local mover = D[ctx.Engine.pendingSide(D.m)]
		ctx.Engine.takeShot(D.m, nil)
		-- what his screen acts out if he answers now: this stop, never the one before it
		if not c.choice then
			if mover then mover.lastShot = c.defend and D.m.lastShot or nil end
			if c.versus then D[c.def.side].lastShot = D.m.lastSave end
		end
	end
	D.secondHalf = true
	if D.forfeit then ctx.Engine.forfeit(D.m, D.quit) end -- (he left: he loses it)
	ctx.Engine.finish(D.m) -- (a cup tie: extra time and penalties too)
	finish(D)
end

local function applyWaiting(D)
	for _, side in ipairs({ "home", "away" }) do
		local S = D[side]
		if S.changes then
			ctx.changes(S.profile, D.m, S.changes, side)
			S.changes = nil
		end
	end
end

-- one step on, if everyone it waits for is there. Called by whoever's waiting.
local function progress(D)
	if D.done then return end
	local E, m = ctx.Engine, D.m
	local function late(S)
		return now() - D.at > (S.missed >= 2 and Duel.WAIT_AWAY or Duel.WAIT)
	end
	if m.pending then
		-- the one whose stop it is, or both of them (one against one: a shot and a dive)
		local c = m.pending
		for _, side in ipairs({ "home", "away" }) do
			local S = D[side]
			if E.pendingFor(m, side) and not S.answer and not late(S) then return end
		end
		for _, side in ipairs({ "home", "away" }) do
			local S = D[side]
			if E.pendingFor(m, side) then S.missed = S.answer and 0 or S.missed + 1 end
		end
		local mover = D[E.pendingSide(m)]
		local keeper = c.versus and D[c.def.side] or nil
		E.takeShot(m, mover.answer and mover.answer.aim or nil, keeper and keeper.answer and keeper.answer.aim or nil)
		mover.lastShot = m.lastShot
		if keeper then keeper.lastShot = m.lastSave end
		if D.pens then
			local over = Pens.taken(D, mover.side)
			moved(D)
			if over then finish(D) end
			return
		end
		if not m.pending then applyWaiting(D) end -- subs sent in while the other player was choosing
	else
		for _, side in ipairs({ "home", "away" }) do
			local S = D[side]
			if S.ready ~= D.v then
				if not late(S) then return end
				S.missed += 1
			end
		end
		applyWaiting(D)
		if m.minute == 45 then D.secondHalf = true end
	end
	-- on to the next stop, except: a free kick's own shot comes next, or it's half time (that waits for both)
	if not m.pending and not (m.minute == 45 and not D.secondHalf) and m.minute < E.lastMinute(m) then
		E.playTo(m, nextStop(D))
	end
	moved(D)
	if m.minute >= E.lastMinute(m) and not m.pending then finish(D) else pcall(showFans, D) end
end

-- is there anything new for this player's screen? It can only take a new part of the match at a later minute, at half
-- time, or when the stop is his.
local function fresh(D, S)
	if D.v <= S.seen then return false end
	local m = D.m
	return ctx.Engine.pendingFor(m, S.side) or m.minute > S.minute or (m.minute == 45 and not m.pending and not D.secondHalf)
end
local function look(D, S)
	local out = payloadFor(D, S)
	S.seen, S.minute = D.v, D.m.minute
	S.stop = ctx.Engine.pendingFor(D.m, S.side) and D.m.pending or nil
	return out
end

local finals = setmetatable({}, { __mode = "k" }) -- player -> S: the last look, kept for a screen that's still playing
local function wait(D, S)
	S.calling = true
	while true do
		local ok, err = pcall(progress, D)
		if not ok then
			warn("[Duel] " .. tostring(err))
			pcall(playOut, D)
			finish(D)
		end
		if S.final or (not D.done and fresh(D, S)) then break end
		ctx.wait(0.1)
	end
	S.calling = false
	if S.final then
		finals[S.player] = nil -- he has it
		return S.final
	end
	return look(D, S)
end

-- The three match remotes, for a player in a live match against another. handled = false: not in one.
local function mine(player)
	local p = ctx.profiles[player]
	local D = p and p.duel
	return D, D and D[D.home.player == player and "home" or "away"]
end
local function run(player, act)
	local D, S = mine(player)
	if not D then
		S = finals[player]
		if S and S.final then
			finals[player] = nil
			return true, S.final
		end
		return false
	end
	if S.calling then return true, nil end
	act(D, S)
	return true, wait(D, S)
end
function Duel.playOn(player, changes)
	local solo = mine(player)
	if solo and solo.solo then return true, nil end -- (kicks only)
	return run(player, function(D, S)
		if type(changes) == "table" then
			-- on top of any still waiting to go on (a new sub for the same man takes over)
			local was, subs, at = S.changes, {}, {}
			for _, list in ipairs({ was and was.subs or false, changes.subs or false }) do
				for i, sub in ipairs(type(list) == "table" and list or {}) do
					if i > 6 then break end
					if type(sub) == "table" and type(sub.slot) == "number" then
						if not at[sub.slot] then table.insert(subs, sub) at[sub.slot] = #subs else subs[at[sub.slot]] = sub end
					end
				end
			end
			S.changes = { style = changes.style or was and was.style or nil, subs = subs }
		end
		S.missed = 0 -- his screen is there: he gets the full wait again
		if not D.m.pending and S.seen == D.v then S.ready = D.v end
	end)
end
Duel.secondHalf = Duel.playOn
-- aim is already cleaned by StickerServer (Duel.pending gives it the stop to check against)
function Duel.takeShot(player, aim)
	local solo, his = mine(player)
	if solo and solo.solo then return true, Pens.soloKick(solo, his, aim) end
	return run(player, function(D, S)
		-- only the stop his screen was shown (an answer that comes too late doesn't count for the next one)
		if D.m.pending and S.stop == D.m.pending then S.answer = { aim = aim } end
	end)
end
function Duel.pending(player)
	local D, S = mine(player)
	local c = D and S.stop == D.m.pending and D.m.pending or nil
	return c, c ~= nil and c.versus and c.def.side == S.side -- (true: he's the one diving)
end

------------------------------------------------------------
-- SKIP: only when both agree
------------------------------------------------------------
local function tellSkip(D, go)
	for _, side in ipairs({ "home", "away" }) do
		local S, O = D[side], D[other(side)]
		send(S.player, { t = "skip", mine = S.skipAt ~= nil, theirs = O.skipAt ~= nil, go = go, name = nameOf(O.player), seconds = Duel.SKIP_LIFE })
	end
end
function Duel.skip(player)
	local D, S = mine(player)
	if D and (D.pens or D.solo) then return end -- (nothing to skip: it's all kicks)
	if not D or D.done then
		-- the match is over and his screen is only catching up: nobody left to ask
		if finals[player] then send(player, { t = "skip", mine = true, theirs = true, go = true }) end
		return
	end
	local O = D[other(S.side)]
	if O.skipAt and now() - O.skipAt > Duel.SKIP_LIFE then O.skipAt = nil end
	if S.skipAt and now() - S.skipAt > Duel.SKIP_LIFE then S.skipAt = nil end
	if S.skipAt then
		S.skipAt = nil -- pressed again: changed his mind
	else
		S.skipAt = now()
	end
	if S.skipAt and O.skipAt then
		playOut(D)
		tellSkip(D, true)
	else
		tellSkip(D, false)
	end
end

------------------------------------------------------------
-- ASKING, STARTING, LEAVING
------------------------------------------------------------
-- why these two can't play now (nil = they can)
local function whyNot(visitor, owner, pens)
	local p, q = ctx.profiles[visitor], ctx.profiles[owner]
	if not p or not q or visitor == owner then return "You can't challenge that player just now." end
	if p.duel or p.live then return "Finish your match first." end
	if q.duel or q.live then return nameOf(owner) .. " is playing a match. Try again in a minute." end
	if p.opening then return "Finish opening your pack first." end
	if q.opening then return nameOf(owner) .. " is opening a pack. Try again in a moment." end
	if ctx.trading and (ctx.trading(visitor) or ctx.trading(owner)) then return "Finish the trade first." end
	local rest = not pens and ctx.tooSoon(p)
	if rest then return string.format("Your lads need a breather! Challenge again in %d seconds.", rest) end
	return nil
end

-- how (optional) = { pens = a shootout, again = REMATCH }
function Duel.ask(visitor, owner, how)
	how = how or {}
	local why = whyNot(visitor, owner, how.pens)
	if why then ctx.notice(visitor, why) return end
	local wait = Duel.ASK_AGAIN - (now() - (lastAsk[visitor] or -math.huge))
	if wait > 0 then ctx.notice(visitor, string.format("Wait %d seconds before challenging again.", math.ceil(wait))) return end
	local no = saidNo[visitor] and saidNo[visitor][owner]
	if no and now() - no < Duel.NO_AGAIN then
		ctx.notice(visitor, string.format("%s said not now. Try again in %d seconds.", nameOf(owner), math.ceil(Duel.NO_AGAIN - (now() - no))))
		return
	end
	local a = asks[owner]
	if a and a.from ~= visitor and now() - a.at < Duel.ASK_LIFE then
		ctx.notice(visitor, nameOf(owner) .. " has a challenge waiting. Try again in a moment.")
		return
	end
	lastAsk[visitor] = now()
	local mineAsk = { from = visitor, at = now(), pens = how.pens, again = how.again }
	asks[owner] = mineAsk
	if ctx.later then
		ctx.later(Duel.ASK_LIFE + 2, function()
			if asks[owner] ~= mineAsk then return end -- he answered, or one of them left
			asks[owner] = nil
			ctx.notice(visitor, "No answer from " .. nameOf(owner) .. ".")
		end)
	end
	send(owner, { t = "ask", id = visitor.UserId, name = nameOf(visitor), club = ctx.profiles[visitor].clubName, seconds = Duel.ASK_LIFE,
		pens = how.pens, again = how.again })
	ctx.notice(visitor, (how.again and "Rematch? Asking " or how.pens and "Shootout challenge sent to " or "Challenge sent to ") .. nameOf(owner) .. ". Waiting for a yes...")
end

-- cup = a SERVER CUP tie (Competitions): { contest = for the match screen, settle(D) -> { home = extra, away = extra } }
local function begin(visitor, owner, pens, cup)
	local p, q = ctx.profiles[visitor], ctx.profiles[owner]
	local live, theirs = ((pens or cup) and ctx.pensOff or ctx.kickOff)(visitor, p, owner, q) -- a live table for each side, sharing one match
	local m = live.m
	local function stops() return { shotsLeft = ctx.Engine.YOUR_SHOTS, savesLeft = ctx.Engine.YOUR_SAVES, choicesLeft = ctx.Engine.CHOICES } end
	m.duel = { home = stops(), away = stops() }
	local function side(which, player, profile, l)
		return { side = which, player = player, profile = profile, live = l, seen = 0, minute = 0, ready = -1, missed = 0 }
	end
	if cup then
		m.knockout = true
		ctx.Engine.playTo(m, ctx.STEP)
	end
	local D = { m = m, v = 1, at = now(), secondHalf = false, cup = cup,
		home = side("home", visitor, p, live), away = side("away", owner, q, theirs) }
	if pens then
		D.pens = { home = {}, away = {} }
		Pens.next(D)
	end
	p.duel, q.duel = D, D
	finals[visitor], finals[owner] = D.home, D.away
	local first
	for _, S in ipairs({ D.home, D.away }) do
		first = look(D, S) -- (the owner's comes last: the one the fans' pitch is set up from)
		ctx.show(S.player, first)
	end
	if pens then return D end -- (no tickets for a shootout)
	local okGate, err = pcall(openGate, D, first)
	if not okGate then warn("[Duel] tickets: " .. tostring(err)) end
	pcall(showFans, D) -- (the first few minutes are played already)
	return D
end
Duel.begin = begin
Duel.playOut = playOut -- (a cup tie that's gone on too long: Competitions)

function Duel.answer(player, yes)
	local a = asks[player]
	asks[player] = nil
	if not a or now() - a.at > Duel.ASK_LIFE + 2 or not ctx.profiles[a.from] then
		if yes then ctx.notice(player, "That challenge has gone.") end
		return
	end
	if not yes then
		saidNo[a.from] = saidNo[a.from] or {}
		saidNo[a.from][player] = now()
		ctx.notice(a.from, nameOf(player) .. " can't play just now.")
		if a.again then send(a.from, { t = "againNo" }) end
		return
	end
	local why = whyNot(a.from, player, a.pens)
	if why then
		ctx.notice(a.from, "The match couldn't start: " .. why)
		ctx.notice(player, "The match couldn't start.")
		return
	end
	asks[a.from] = nil
	-- a rematch is at the other one's ground (and in a shootout the other one shoots first)
	local L = a.again and lastFoe[player]
	if L and L.host == player then begin(player, a.from, a.pens) else begin(a.from, player, a.pens) end
end

-- SHOOTOUT: he pressed the button over another player's head
Duel.NEAR = 25 -- studs (the button works from 7; both may be walking)
function Duel.shootout(player, id)
	local foe = type(id) == "number" and ctx.find and ctx.find(id) or nil
	if not foe or foe == player or not ctx.profiles[foe] or not ctx.pensOff then return end
	if ctx.near and not ctx.near(player, foe, Duel.NEAR) then return end
	Duel.ask(player, foe, { pens = true })
end

-- REMATCH on the full-time screen: the same two, the same game. If the other one has pressed it too, it starts.
function Duel.again(player)
	local L = lastFoe[player]
	if not L or not ctx.profiles[L.foe] or now() - L.at > Duel.AGAIN_LIFE then
		ctx.notice(player, "That rematch has gone.")
		return
	end
	local a = asks[player]
	if a and a.from == L.foe and a.again and now() - a.at <= Duel.ASK_LIFE then
		Duel.answer(player, true)
		return
	end
	Duel.ask(player, L.foe, { pens = L.pens, again = true })
	if not asks[L.foe] or asks[L.foe].from ~= player then send(player, { t = "againNo" }) end -- not asked (he's been told why): his button's ready again
end

-- he's leaving (call this before his profile is saved): he loses the match (Engine.forfeit) and the other one's paid for the win.
-- closing = the server's shutting down, which isn't his fault: the rest is played out. Gives back what to tell him next time he's on
function Duel.leaving(player, closing)
	local D, S = mine(player)
	local told
	if D and D.solo then
		Pens.soloEnd(D, not closing)
		told = not closing and "You left your last shootout, so it counts as a loss." or nil
	elseif D and not D.done then
		local O = D[other(S.side)]
		D.quit = S.side
		D.forfeit = not closing and not D.pens
		if S.side == "away" then pcall(groundGone, D) end
		playOut(D)
		local r = D.m.forfeit == S.side and ctx.Engine.result(D.m) or nil
		local score = r and (r.pens and "on penalties" or math.max(r.homeGoals, r.awayGoals) .. "-" .. math.min(r.homeGoals, r.awayGoals))
		ctx.notice(O.player, D.pens and nameOf(player) .. " left, so you win the shootout!" or r and string.format("%s left, so you win %s!", nameOf(player), score)
			or nameOf(player) .. " left, so the rest was played without choices. You can watch it or SKIP.")
		if not closing then
			told = D.pens and "You left your last shootout, so it counts as a loss."
				or r and string.format("You left your last match, so it counts as a %s.", r.pens and "defeat on penalties" or score .. " defeat") or nil
		end
		send(O.player, { t = "left", name = nameOf(player) })
	end
	if ctx.pitch then pcall(ctx.pitch.leaveSeat, player) end
	asks[player], lastAsk[player], finals[player], saidNo[player], lastFoe[player] = nil, nil, nil, nil, nil
	for _, who in pairs(saidNo) do who[player] = nil end
	for who, L in pairs(lastFoe) do if L.foe == player then lastFoe[who] = nil end end
	for owner, a in pairs(asks) do
		if a.from == player then
			asks[owner] = nil
			send(owner, { t = "askGone" })
		end
	end
	return told
end

-- c = { Engine, profiles, remotes, STEP, now, wait, notice(player, words), show(player, payload), tooSoon(profile), trading(player),
--   later(seconds, fn) (nil = nobody's told when a challenge isn't answered), payload(profile, live, r), bench(profile, m, side), changes(profile, m, changes, side), state(profile),
--   for tickets (all optional): pitch (LivePitchServer's hook; nil = no tickets), everyone() -> players, push(player) (his new coins),
--   shootouts (optional): pensOff (as kickOff, nothing played), pensSettle(D) (as settle), find(userId) -> player, near(a, b, studs),
--   shootouts against the computer (optional): soloOff(player, profile) -> live, soloSettle(profile, won, left) -> extra for his screen,
--   kickOff(visitor, vp, owner, op) -> his live, the owner's live, settle(D) -> { home = extra, away = extra } }
function Duel.start(c)
	ctx = c
	ctx.now = ctx.now or os.clock
	ctx.wait = ctx.wait or task.wait
	event = c.event
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = "Duel"
		event.Parent = c.remotes
	end
	Duel._event, Duel._ctx, Duel._pens = event, ctx, Pens -- for tests
	event.OnServerEvent:Connect(function(player, what, value)
		local ok, err = pcall(function()
			if what == "answer" then Duel.answer(player, value == true)
			elseif what == "skip" then Duel.skip(player)
			elseif what == "shootout" then Duel.shootout(player, value)
			elseif what == "solo" then Pens.solo(player)
			elseif what == "again" then Duel.again(player)
			elseif what == "ticket" then Duel.ticket(player, value)
			elseif what == "seatLeave" then if ctx.pitch then ctx.pitch.leaveSeat(player) end
			elseif what == "ticketBack" then Duel.ticketBack(player)
			elseif what == "matches" then Duel.sendMatches(player)
			end
		end)
		if not ok then warn("[Duel] " .. tostring(err)) end
	end)
	return Duel
end

return Duel
