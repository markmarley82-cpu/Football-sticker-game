-- Football Sticker Game: FACE-TO-FACE TRADING (job 4c)
-- ModuleScript in ServerScriptService, named exactly "TradeServer". StickerServer starts it with
-- Trade.start(ctx) near the bottom (like Competitions). Missing = no face-to-face trading; the
-- MARKET's TRADE & SELL board and everything else still work.
--
-- Walk up to another player, press TRADE over his head, he gets ACCEPT / DECLINE / BLOCK. Then both
-- put spares on the table (TradeRules decides what's fair: like for like, three-for-one one step
-- up, fixed coin top-ups worked out by the game). Both READY = ESCROW: the server takes both sides'
-- cards and coins off them and holds them in the profile (saved, so a crash or leaving can't lose
-- them; given back on join). Both CONFIRM (locked for 3 s after any change) = the swap, all in one
-- go, with one decision record so a crash half way can never give twice. Cancel, walk away, leave,
-- a match or a pack, or 60 s with nothing happening = everything goes straight back.
local Trade = {}

------------------------------------------------------------
-- NUMBERS
------------------------------------------------------------
Trade.REQUEST_RANGE = 20 -- studs: how close you must be to ask
Trade.WALK_AWAY = 35 -- studs apart = the trade is called off
Trade.REQUEST_EVERY = 10 -- seconds between requests from one player (no spamming)
Trade.REQUEST_LIFE = 20 -- seconds a request waits for an answer
Trade.TIMEOUT = 60 -- seconds with nothing happening = called off, everything back
Trade.CONFIRM_LOCK = 3 -- seconds CONFIRM stays locked after any change
Trade.LOG = 20 -- trades kept in each player's TRADE HISTORY
Trade.BLOCKS = 200 -- most players one player can block
Trade.THROTTLE = 0.15 -- seconds between actions from one player

local ctx, Data, Rules, Players
local Event -- RemoteEvent FaceTradeEvent: server -> client (request, table, closed)
local trades = {} -- player -> the trade he's in
local requests = {} -- asked player -> { from = player, at = clock }
local lastAsk = {} -- player -> clock of his last request
local lastAct = {} -- player -> clock of his last action
local count = 0

local function now() return os.clock() end
local function fire(player, info)
	if Event and player and player.Parent ~= nil then Event:FireClient(player, info) end
end
local function say(player, msg)
	if ctx.notice and player and player.Parent ~= nil then ctx.notice(player, msg) end
end

------------------------------------------------------------
-- THE SAVED PART: profile.f2f = { held, log, blocks, off } (StickerServer saves it as it is)
------------------------------------------------------------
local function cleanCards(raw)
	local out = {}
	if type(raw) ~= "table" then return out end
	for key, n in pairs(raw) do
		n = tonumber(n)
		if type(key) == "string" and #key <= 120 and n and n >= 1 and n < 1000 then out[key] = math.floor(n) end
	end
	return out
end
local function cleanLot(raw)
	raw = type(raw) == "table" and raw or {}
	return { cards = cleanCards(raw.cards), coins = math.max(0, math.floor(tonumber(raw.coins) or 0)) }
end
local function cutText(s, most) -- at most this many bytes, never half a letter: a name cut in the middle of one can't be saved at all
	if type(s) ~= "string" or not utf8.len(s) then return "?" end
	if #s <= most then return s end
	while most > 0 and s:byte(most + 1) >= 0x80 and s:byte(most + 1) < 0xC0 do most -= 1 end
	return s:sub(1, most)
end
function Trade.clean(raw)
	local f = { log = {}, blocks = {}, off = false, held = nil }
	if type(raw) ~= "table" then return f end
	f.off = raw.off == true
	if type(raw.blocks) == "table" then
		for _, id in ipairs(raw.blocks) do
			if type(id) == "number" and id % 1 == 0 and #f.blocks < Trade.BLOCKS then table.insert(f.blocks, id) end
		end
	end
	if type(raw.log) == "table" then
		for _, e in ipairs(raw.log) do
			if type(e) == "table" and #f.log < Trade.LOG then
				table.insert(f.log, { t = math.floor(tonumber(e.t) or 0), with = cutText(tostring(e.with or "?"), 40),
					withId = math.floor(tonumber(e.withId) or 0), gave = cleanLot(e.gave), got = cleanLot(e.got) })
			end
		end
	end
	local h = raw.held
	if type(h) == "table" and type(h.id) == "string" then
		f.held = { id = h.id, with = cutText(tostring(h.with or "?"), 40), withId = math.floor(tonumber(h.withId) or 0),
			give = cleanLot(h.give), take = cleanLot(h.take) }
	end
	return f
end
local function f2f(profile)
	if type(profile.f2f) ~= "table" or type(profile.f2f.log) ~= "table" then profile.f2f = Trade.clean(profile.f2f) end
	return profile.f2f
end

local function addCards(profile, cards)
	for key, n in pairs(cards) do
		local rec = profile.collection[key] or { count = 0, shiny = 0 }
		rec.count += n
		profile.collection[key] = rec
	end
end
local function giveBack(profile, lot)
	addCards(profile, lot.cards)
	profile.coins += lot.coins
end
local function copyCards(cards)
	local c = {}
	for k, n in pairs(cards) do c[k] = n end
	return c
end
local function sameCards(a, b)
	for k, n in pairs(a) do if b[k] ~= n then return false end end
	for k, n in pairs(b) do if a[k] ~= n then return false end end
	return true
end
local function logTrade(profile, other, gave, got)
	local f = f2f(profile)
	table.insert(f.log, 1, { t = os.time(), with = other.name, withId = other.id,
		gave = { cards = copyCards(gave.cards), coins = gave.coins }, got = { cards = copyCards(got.cards), coins = got.coins } })
	while #f.log > Trade.LOG do table.remove(f.log) end
end

------------------------------------------------------------
-- WHAT CAN GO ON THE TABLE: plain spares only (you always keep one, shiny cards stay yours, the
-- spare listed on the MARKET board is kept), never your own card, starters, academy or gold stars.
------------------------------------------------------------
local function givable(player, profile, key)
	local e = type(key) == "string" and Data.BY_KEY[key]
	if not e or Rules.tierOf(e) == nil or Data.isMe(key) then return 0 end
	local rec = profile.collection[key]
	if not rec then return 0 end
	local n = math.min(rec.count - 1, rec.count - rec.shiny)
	if ctx.listed and ctx.listed(player) == key then n -= 1 end
	return math.max(0, n)
end
Trade.givable = givable

local function busyNow(profile) return profile.live ~= nil or profile.duel ~= nil or profile.opening == true end
local function where(player)
	if ctx.position then return ctx.position(player) end
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	return root and root.Position
end
local function apart(a, b)
	local pa, pb = where(a), where(b)
	if not pa or not pb then return math.huge end
	return (pa - pb).Magnitude
end
local function canSave(p) return not ctx.saving or p.canSave end

------------------------------------------------------------
-- THE TABLE
------------------------------------------------------------
local function other(t, player) return t.a == player and t.b or t.a end
local function tiersOf(side)
	local list = {}
	for key, n in pairs(side.cards) do
		local tier = Rules.tierOf(Data.BY_KEY[key])
		for _ = 1, n do table.insert(list, tier) end
	end
	return list
end
local function checkFor(t, player)
	local me, them = t.sides[player], t.sides[other(t, player)]
	return Rules.check({ tiers = tiersOf(me), coins = me.coins }, { tiers = tiersOf(them), coins = them.coins })
end
local function cardList(side)
	local list = {}
	for key, n in pairs(side.cards) do table.insert(list, { key = key, n = n, tier = Rules.tierOf(Data.BY_KEY[key]) }) end
	table.sort(list, function(x, y) if x.tier ~= y.tier then return x.tier > y.tier end return x.key < y.key end)
	return list
end
local function sideView(side)
	return { cards = cardList(side), coins = side.coins, ready = side.ready, confirm = side.confirm, useCoins = side.useCoins }
end
function Trade.view(t, player)
	local them = other(t, player)
	local r = checkFor(t, player)
	local p = ctx.profiles[player]
	return {
		id = t.n, with = { id = them.UserId, name = them.DisplayName or them.Name },
		mine = sideView(t.sides[player]), theirs = sideView(t.sides[them]),
		held = t.held, lock = math.max(0, Trade.CONFIRM_LOCK - (now() - t.changed)),
		timeLeft = math.max(0, Trade.TIMEOUT - (now() - t.active)),
		fair = r.ok, message = r.message, theirMessage = r.theirMessage, needCoins = r.needMine,
		myCoins = p and p.coins or 0,
	}
end
local function push(t, note)
	for _, pl in ipairs({ t.a, t.b }) do
		if ctx.profiles[pl] then fire(pl, { kind = "table", view = Trade.view(t, pl), note = note }) end
	end
end

-- ESCROW: take both sides' cards and coins and hold them in the profiles (saved)
local function hold(t)
	local id = ctx.newId()
	for _, pl in ipairs({ t.a, t.b }) do
		local p, side = ctx.profiles[pl], t.sides[pl]
		local o = other(t, pl)
		local theirs = t.sides[o]
		for key, n in pairs(side.cards) do
			p.collection[key].count -= n
		end
		p.coins -= side.coins
		f2f(p).held = { id = id, with = o.DisplayName or o.Name, withId = o.UserId,
			give = { cards = copyCards(side.cards), coins = side.coins }, take = { cards = copyCards(theirs.cards), coins = theirs.coins } }
		p.dirty = true
	end
	t.held, t.id = true, id
end
-- give both held lots back to their owners (in memory; saved straight after by the caller)
local function release(t)
	if not t.held then return end
	for _, pl in ipairs({ t.a, t.b }) do
		local p = ctx.profiles[pl] or t.profiles[pl]
		local f = p and f2f(p)
		if f and f.held and f.held.id == t.id then
			giveBack(p, f.held.give)
			f.held = nil
			p.dirty = true
		end
	end
	t.held, t.id = false, nil
end
local function saveBoth(t)
	for _, pl in ipairs({ t.a, t.b }) do
		local p = t.profiles[pl]
		if p and ctx.profiles[pl] == p then task.spawn(ctx.save, pl, p) end
	end
end

local function close(t, reason, done)
	if t.closed then return end
	t.closed = true
	local wasHeld = t.held
	release(t)
	for _, pl in ipairs({ t.a, t.b }) do
		if trades[pl] == t then trades[pl] = nil end
		fire(pl, { kind = "closed", reason = reason, done = done })
	end
	if wasHeld then saveBoth(t) end
end
Trade.cancel = function(player, reason)
	local t = trades[player]
	if t then close(t, reason or "Trade called off. Everything went back.") end
end

-- any change to the table: anything held goes back, both READY/CONFIRM cleared, CONFIRM locked
-- again, coin top-ups off (keepCoins: a coin top-up itself, which doesn't change the other side's)
local function changed(t, keepCoins)
	if t.held then release(t); saveBoth(t) end
	for _, side in pairs(t.sides) do
		side.ready, side.confirm = false, false
		if not keepCoins then side.useCoins, side.coins = false, 0 end
	end
	t.changed, t.active = now(), now()
end

-- Both READY: check everything again on the server, then hold it all and save
local function tryHold(t)
	-- (21 Dec) each hold saves both players: at most one every 5 s, or two players looping READY could use up
	-- the server's saves for everyone
	if t.lastHold and now() - t.lastHold < 5 then
		for _, side in pairs(t.sides) do side.ready, side.confirm = false, false end
		push(t, "Wait a moment, then press READY again.")
		return
	end
	local r = checkFor(t, t.a)
	local problem = not r.ok and "NOT A FAIR SWAP" or nil
	for _, pl in ipairs({ t.a, t.b }) do
		local p, side = ctx.profiles[pl], t.sides[pl]
		if not p then problem = "Someone left." break end
		for key, n in pairs(side.cards) do
			if givable(pl, p, key) < n then problem = "A card isn't on the table any more." end
		end
		if p.coins < side.coins then problem = "Not enough coins for the top-up." end
	end
	if problem then
		changed(t)
		push(t, problem)
		return
	end
	hold(t)
	t.lastHold = now()
	t.changed = now() -- CONFIRM locked for 3 s from here too
	if ctx.saving then
		t.busy = true
		local okA = ctx.save(t.a, t.profiles[t.a])
		local okB = ctx.save(t.b, t.profiles[t.b])
		t.busy = false
		if t.closed then return end
		if not (okA and okB) then
			close(t, "Couldn't save the trade, so it was called off. Everything went back.")
			return
		end
	end
	push(t, "HELD: both sides are safe with the referee. Check them, then CONFIRM.")
end

-- Both CONFIRM: re-check both held lots are still there, decide once, then swap in one go
local function trySwap(t)
	local pa, pb = ctx.profiles[t.a], ctx.profiles[t.b]
	local ok = pa == t.profiles[t.a] and pb == t.profiles[t.b] and t.held
	if ok then
		for _, pl in ipairs({ t.a, t.b }) do
			local h = f2f(t.profiles[pl]).held
			local side = t.sides[pl]
			if not h or h.id ~= t.id or not sameCards(h.give.cards, side.cards) or h.give.coins ~= side.coins then ok = false end
		end
	end
	if not ok then
		close(t, "Something changed, so the trade was called off. Nobody got anything; everything went back.")
		return
	end
	local outcome = "commit"
	if ctx.decision then
		t.busy = true
		local resolved, out = ctx.decision(t.id, "commit")
		if not resolved then resolved, out = ctx.decision(t.id, "cancel") end -- find out what was written, if anything
		t.busy = false
		outcome = resolved and out or "cancel"
		if t.closed then return end
	end
	if outcome ~= "commit" then
		close(t, "The trade couldn't be finished, so everything went back.")
		return
	end
	-- each gets exactly what the other one had taken off him (so nothing is made or lost)
	local ha, hb = pa.f2f.held, pb.f2f.held
	giveBack(pa, hb.give)
	giveBack(pb, ha.give)
	pa.f2f.held, pb.f2f.held = nil, nil
	logTrade(pa, { name = t.b.DisplayName or t.b.Name, id = t.b.UserId }, ha.give, hb.give)
	logTrade(pb, { name = t.a.DisplayName or t.a.Name, id = t.a.UserId }, hb.give, ha.give)
	pa.dirty, pb.dirty = true, true
	t.held = false
	t.closed = true
	trades[t.a], trades[t.b] = nil, nil
	for _, pl in ipairs({ t.a, t.b }) do
		local p = t.profiles[pl]
		local mine, theirs = pl == t.a and ha or hb, pl == t.a and hb or ha
		local news = {}
		if ctx.checkGold then for _, line in ipairs(ctx.checkGold(p)) do table.insert(news, line) end end
		fire(pl, { kind = "closed", done = true, reason = "TRADE DONE!", gave = mine.give, got = theirs.give, news = news })
		if ctx.pushState then ctx.pushState(pl) end
	end
	if ctx.saving then
		t.busy = true
		ctx.save(t.a, pa)
		ctx.save(t.b, pb)
		t.busy = false
	end
end

------------------------------------------------------------
-- REQUESTS
------------------------------------------------------------
local function blocked(p, userId) return table.find(f2f(p).blocks, userId) ~= nil end
-- why these two can't start a trade (nil = they can)
local function whyNot(player, target)
	local p, q = ctx.profiles[player], target and ctx.profiles[target]
	if not p or not q or target == player then return "You can't trade with that player." end
	local name = target.DisplayName or target.Name
	if trades[player] then return "Finish your trade first." end
	if trades[target] then return name .. " is already trading." end
	if busyNow(p) then return "You can't trade during a match or while opening a pack." end
	if busyNow(q) then return name .. " is busy (a match or a pack). Try again in a moment." end
	if ctx.swapBlocked and ctx.swapBlocked(p) then return ctx.SWAP_BLOCKED or "Swapping is switched off for this account." end
	if ctx.swapBlocked and ctx.swapBlocked(q) then return name .. " can't swap stickers where they live." end
	if not canSave(p) or not canSave(q) then return "Trading needs a saved profile. Rejoin when saving is working." end
	if f2f(p).held or f2f(q).held then return "A trade is still being sorted out. Try again in a moment." end
	if apart(player, target) > Trade.REQUEST_RANGE then return "Walk closer to " .. name .. " to trade." end
	return nil
end

local function openTrade(a, b)
	count += 1
	local function side() return { cards = {}, coins = 0, ready = false, confirm = false, useCoins = false } end
	local t = { n = count, a = a, b = b, sides = { [a] = side(), [b] = side() }, profiles = { [a] = ctx.profiles[a], [b] = ctx.profiles[b] },
		changed = now(), active = now(), held = false }
	trades[a], trades[b] = t, t
	for _, pl in ipairs({ a, b }) do fire(pl, { kind = "open", view = Trade.view(t, pl) }) end
	return t
end

local function request(player, userId)
	local target = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	if not target then return { message = "You can't trade with that player." } end
	local name = target.DisplayName or target.Name
	local wait = Trade.REQUEST_EVERY - (now() - (lastAsk[player] or -math.huge))
	if wait > 0 then return { message = string.format("Wait %d s before asking again.", math.ceil(wait)) } end
	local why = whyNot(player, target)
	if why then return { message = why } end
	local q = ctx.profiles[target]
	if f2f(q).off or blocked(q, player.UserId) then return { message = name .. " isn't taking trade requests just now." } end
	local waiting = requests[target]
	if waiting and waiting.from ~= player and now() - waiting.at < Trade.REQUEST_LIFE then
		return { message = name .. " has a trade request waiting. Try again in a moment." }
	end
	lastAsk[player] = now()
	requests[target] = { from = player, at = now() }
	fire(target, { kind = "request", from = { id = player.UserId, name = player.DisplayName or player.Name }, seconds = Trade.REQUEST_LIFE })
	return { message = "Trade request sent to " .. name .. "." }
end

local function answer(player, value)
	local req = requests[player]
	if type(value) ~= "table" or not req or req.from.UserId ~= value.id or now() - req.at > Trade.REQUEST_LIFE then
		return { message = "That request has gone." }
	end
	requests[player] = nil
	local from = req.from
	if value.block then
		local f = f2f(ctx.profiles[player])
		if not blocked(ctx.profiles[player], from.UserId) and #f.blocks < Trade.BLOCKS then table.insert(f.blocks, from.UserId) end
		ctx.profiles[player].dirty = true
		say(from, (player.DisplayName or player.Name) .. " said no thanks.")
		return { message = (from.DisplayName or from.Name) .. " is blocked: no more requests from them." }
	end
	if not value.yes then
		say(from, (player.DisplayName or player.Name) .. " said no thanks.")
		return { message = "Request declined." }
	end
	local why = whyNot(from, player)
	if why then
		say(from, "The trade couldn't start: " .. why)
		return { message = why }
	end
	local t = openTrade(from, player)
	return { view = Trade.view(t, player) }
end

------------------------------------------------------------
-- ACTIONS (RemoteFunction FaceTrade)
------------------------------------------------------------
local function albumOf(viewer, userId)
	local target = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	local t = trades[viewer]
	if not target or not (target == viewer or (t and other(t, viewer) == target)) then return nil end
	local p = ctx.profiles[target]
	if not p then return nil end
	local list = {}
	for key, rec in pairs(p.collection) do
		local e = Data.BY_KEY[key]
		if e and rec.count > 0 then
			table.insert(list, { key = key, count = rec.count, shiny = rec.shiny, spare = givable(target, p, key), tier = Rules.tierOf(e) })
		end
	end
	table.sort(list, function(x, y)
		local tx, ty = x.tier or 0, y.tier or 0
		if tx ~= ty then return tx > ty end
		return x.key < y.key
	end)
	return list
end

function Trade.act(player, what, value)
	local p = ctx.profiles[player]
	if not p then return nil end
	local f = f2f(p)
	local looking = what == "status" or what == "album" or what == "history"
	if not looking then
		-- no spamming: one change at a time (looking through albums is free)
		if now() - (lastAct[player] or -math.huge) < Trade.THROTTLE then return { message = "Just a moment..." } end
		lastAct[player] = now()
	end
	if what == "status" then
		local t = trades[player]
		return { off = f.off, blocks = #f.blocks, view = t and Trade.view(t, player) or nil }
	elseif what == "request" then return request(player, value)
	elseif what == "answer" then return answer(player, value)
	elseif what == "history" then return { log = f.log, off = f.off, blocks = #f.blocks }
	elseif what == "setting" then
		if type(value) == "table" then
			if value.off ~= nil then f.off = value.off == true end
			if value.clearBlocks then f.blocks = {} end
			p.dirty = true
		end
		return { off = f.off, blocks = #f.blocks, message = f.off and "Trade requests are OFF." or "Trade requests are ON." }
	elseif what == "album" then return { album = albumOf(player, value) }
	end
	local t = trades[player]
	if not t then return { message = "You're not trading just now." } end
	if t.busy then return { message = "Just a moment...", view = Trade.view(t, player) } end
	local side = t.sides[player]
	local note, pushed
	if what == "cancel" then
		close(t, (player.DisplayName or player.Name) .. " called the trade off. Everything went back.")
		return { message = "Trade called off." }
	elseif what == "put" then
		if t.held then changed(t) end -- the held cards go back first, so they count as spares again
		local key = type(value) == "table" and value.key
		local n = type(value) == "table" and tonumber(value.n)
		if type(key) ~= "string" or not n or n % 1 ~= 0 or n < 0 then return { message = "That card can't go on the table.", view = Trade.view(t, player) } end
		if n > givable(player, p, key) then return { message = "That's not a spare you can trade.", view = Trade.view(t, player) } end
		local onTable = 0
		for k, m in pairs(side.cards) do if k ~= key then onTable += m end end
		if onTable + n > Rules.TABLE_MAX then return { message = "The table's full (" .. Rules.TABLE_MAX .. " cards a side).", view = Trade.view(t, player) } end
		side.cards[key] = n > 0 and n or nil
		changed(t)
	elseif what == "coins" then
		if value then
			if t.held then changed(t) end
			local need = checkFor(t, player).needMine
			if need <= 0 then return { message = "No coins needed.", view = Trade.view(t, player) } end
			local spare = p.coins
			if spare < need then return { message = string.format("The top-up is %d coins. You have %d.", need, spare), view = Trade.view(t, player) } end
			changed(t, true)
			side.coins, side.useCoins = need, true -- exactly what's needed: the game fills it in
			note = string.format("%s added %d coins to make up the difference.", player.DisplayName or player.Name, need)
		else
			changed(t, true)
			side.coins, side.useCoins = 0, false
		end
	elseif what == "ready" then
		if value == false then
			if t.held then changed(t) else side.ready, side.confirm = false, false end
			t.active = now()
		else
			local r = checkFor(t, player)
			if not r.ok then return { message = r.message or r.theirMessage or "NOT A FAIR SWAP", view = Trade.view(t, player) } end
			side.ready = true
			t.active = now()
			-- tryHold always tells both players (HELD or why not): don't push again and wipe its note
			if t.sides[other(t, player)].ready and not t.held then tryHold(t); pushed = true end
		end
	elseif what == "confirm" then
		if not t.held then return { message = "Both press READY first.", view = Trade.view(t, player) } end
		local left = Trade.CONFIRM_LOCK - (now() - t.changed)
		if left > 0 then return { message = string.format("CONFIRM unlocks in %d s.", math.ceil(left)), view = Trade.view(t, player) } end
		side.confirm = true
		t.active = now()
		if t.sides[other(t, player)].confirm then
			trySwap(t)
			if t.closed then return { message = "Done." } end
		end
	else
		return { message = "?", view = Trade.view(t, player) }
	end
	if not t.closed and not pushed then push(t, note) end
	return { view = not t.closed and Trade.view(t, player) or nil }
end

------------------------------------------------------------
-- JOINING, LEAVING, AND THE CLOCK
------------------------------------------------------------
-- Anything held when a server stopped mid-trade: ask the decision record (the first to ask after
-- a crash closes an unfinished trade as cancelled), then hand over the swap or give it all back.
local function settle(player, profile)
	local f = f2f(profile)
	local h = f.held
	if not h then return true end
	local outcome = "cancel"
	if ctx.decision then
		local resolved, out = ctx.decision(h.id, "cancel")
		if not resolved then return false end
		outcome = out
	end
	if ctx.profiles[player] ~= profile or f.held ~= h then return true end
	if outcome == "commit" then
		giveBack(profile, h.take)
		logTrade(profile, { name = h.with, id = h.withId }, h.give, h.take)
		say(player, "Your trade with " .. h.with .. " was finished while you were away. Check TRADE HISTORY in the MARKET.")
		if ctx.checkGold then for _, line in ipairs(ctx.checkGold(profile)) do say(player, line) end end
	else
		giveBack(profile, h.give)
		say(player, "Your last trade with " .. h.with .. " didn't finish, so your cards and coins are back.")
	end
	f.held = nil
	profile.dirty = true
	if ctx.save then ctx.save(player, profile) end
	if ctx.pushState then ctx.pushState(player) end
	return true
end
Trade.settle = settle

function Trade.joined(player, profile)
	profile.f2f = Trade.clean(profile.f2f)
	if not profile.f2f.held then return end
	task.spawn(function()
		for try = 1, 5 do
			if ctx.profiles[player] ~= profile then return end
			if settle(player, profile) then return end
			task.wait(10 * try)
		end
	end)
end

function Trade.leaving(player, profile)
	local t = trades[player]
	local waited = 0
	while t and t.busy and waited < 30 do waited += task.wait(0.1) or 0.1 end -- let a save or a swap finish first
	t = trades[player]
	if t then close(t, (player.DisplayName or player.Name) .. " left, so the trade was called off. Everything went back.") end
	requests[player] = nil
	for asked, r in pairs(requests) do if r.from == player then requests[asked] = nil end end
	lastAsk[player], lastAct[player] = nil, nil
end

-- every half second: timeouts, walking away, a match or pack starting, old requests
function Trade.tick()
	local seen = {}
	for _, t in pairs(trades) do
		if not seen[t] and not t.busy and not t.closed then
			seen[t] = true
			local pa, pb = ctx.profiles[t.a], ctx.profiles[t.b]
			if not pa or not pb then
				close(t, "Someone left, so the trade was called off. Everything went back.")
			elseif now() - t.active > Trade.TIMEOUT then
				close(t, "Nobody did anything for a while, so the trade closed. Everything went back.")
			elseif apart(t.a, t.b) > Trade.WALK_AWAY then
				close(t, "You walked away from each other, so the trade was called off. Everything went back.")
			elseif busyNow(pa) or busyNow(pb) then
				close(t, "A match or a pack started, so the trade was called off. Everything went back.")
			end
		end
	end
	for asked, r in pairs(requests) do
		if now() - r.at > Trade.REQUEST_LIFE or not ctx.profiles[asked] or not ctx.profiles[r.from] then
			requests[asked] = nil
			fire(asked, { kind = "requestGone" })
		end
	end
end

-- for tests
Trade._trades = trades
Trade._requests = requests

------------------------------------------------------------
-- START: ctx comes from StickerServer
------------------------------------------------------------
function Trade.start(c)
	ctx = c
	Data, Players = c.Data, c.Players
	Rules = c.Rules or require(game:GetService("ReplicatedStorage"):WaitForChild("TradeRules", 10))
	assert(type(Rules) == "table" and Rules.check, "TradeRules missing")
	ctx.newId = ctx.newId or function() return game:GetService("HttpService"):GenerateGUID(false) end
	if c.remotes then
		local fn = Instance.new("RemoteFunction")
		fn.Name = "FaceTrade"
		fn.Parent = c.remotes
		Event = Instance.new("RemoteEvent")
		Event.Name = "FaceTradeEvent"
		Event.Parent = c.remotes
		fn.OnServerInvoke = function(player, what, value)
			local ok, out = pcall(Trade.act, player, what, value)
			if not ok then warn("[Trade] " .. tostring(out)); return { message = "Something went wrong. Try again." } end
			return out
		end
	end
	Event = c.event or Event
	if not c.noLoops then
		task.spawn(function()
			while true do
				task.wait(0.5)
				local ok, err = pcall(Trade.tick)
				if not ok then warn("[Trade] " .. tostring(err)) end
			end
		end)
	end
end

return Trade
