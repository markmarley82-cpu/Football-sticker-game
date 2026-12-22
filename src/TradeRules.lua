-- Football Sticker Game: TRADE RULES (face-to-face trading and the MARKET's TRADE & SELL board)
-- ModuleScript in ReplicatedStorage, named exactly "TradeRules". The server (TradeServer,
-- StickerServer) decides with it; the client uses the same code to grey out READY and say
-- what's missing, so the two can't disagree. Pure maths: no Roblox services in here.
--
-- Mark (19 Dec, job 4c):
-- * LIKE FOR LIKE ONLY: every card on the table is matched by a card of the SAME tier on the
--   other side (LEGEND for LEGEND, 5-star for 5-star ...).
-- * TRADING UP: THREE cards of one tier can stand in for ONE card of the tier just above
--   (three 4-stars for a 5-star). One step only: never nine 3-stars for a 5-star.
-- * COINS make up the difference: a missing card can be paid for in coins at a FIXED price for
--   its tier (the market BUY price; table below). The game works out the exact amount and fills
--   it in itself, so nobody can be talked into overpaying. Coins only top up: each side must put
--   in at least one card. No other value maths.
local Rules = {}

------------------------------------------------------------
-- PRICES: coins that stand in for one missing card of each tier.
-- Tiers 1-5 = the market BUY price for that many stars (Data.MARKET_PRICES in FootballData:
-- change one, change the other; tests/trading.lua checks they match). A LEGEND or CLASSIC is never on
-- the market: 6000, the price of a CLASSIC PACK, which always has a CLASSIC in it (22 Dec; was 18000,
-- three 5-stars, far more than just buying the pack). Three 5-stars still swap for one, and each
-- 5-star put in takes a third off the coins.
------------------------------------------------------------
Rules.PRICES = { [1] = 75, [2] = 150, [3] = 400, [4] = 1200, [5] = 6000, [6] = 6000 }
Rules.TOP = 6 -- the highest tier (LEGEND)
Rules.UP = 3 -- this many of a tier stand in for one of the tier above
Rules.TABLE_MAX = 8 -- most cards one side can put on the table
Rules.RARE = 4 -- giving a card of this tier or above asks "Are you sure?" first
Rules.NAMES = { [1] = "1-STAR", [2] = "2-STAR", [3] = "3-STAR", [4] = "4-STAR", [5] = "5-STAR", [6] = "LEGEND" }

-- A sticker's tier: LEGEND cards top the lot, TEAM OF THE WEEK counts as a 5-star, everyone else
-- by his stars. nil = can't be traded (no entry, your own player-manager card, starters, academy,
-- gold stars).
function Rules.tierOf(entry)
	if type(entry) ~= "table" or entry.me or entry.starter or entry.youth or entry.gold then return nil end
	if entry.edition == "LEGEND" or entry.edition == "CLASSIC" then return 6 end -- CLASSICs (21 Dec) count as LEGENDs
	if entry.edition == "TEAM OF THE WEEK" then return 5 end
	local s = tonumber(entry.stars)
	if not s then return nil end
	return math.clamp(math.floor(s), 1, 5)
end

-- "1 MORE 4-STAR" / "3 3-STARS"
local function cardsWords(n, tier, more)
	return string.format("%d%s %s%s", n, more and " MORE" or "", Rules.NAMES[tier], n == 1 and "" or "S")
end

-- counts[tier] = how many cards of that tier, from a list of tiers
function Rules.counts(tiers)
	local c = {}
	for _, t in ipairs(tiers or {}) do
		if type(t) == "number" and Rules.NAMES[t] then c[t] = (c[t] or 0) + 1 end
	end
	return c
end

local function total(c)
	local n = 0
	for t = 1, Rules.TOP do n += c[t] or 0 end
	return n
end
Rules.total = total

-- What each side is short of. countsA / countsB = the cards each side has put on the table.
-- Returns shortA, shortB: { units = { { tier, count, coins, up } }, coins = total coins to fill
-- them, cards = cards missing }. tier/count = add this many cards of this tier; coins = or pay
-- this instead; up = the tier the unit stands in for (a trading-up unit, so ONE card of tier
-- `up` would also do).
-- Worked top tier first. A side with spare cards at a tier makes the other side short there;
-- a shortfall can be met with three cards of the tier below (one step only, so a shortfall met
-- that way can't step down again) or coins. A missing card costs its tier's price, or for a
-- trading-up unit the price of the missing lower cards, whichever is less (towards a LEGEND: a third
-- of his price for each 5-star still missing).
function Rules.balance(countsA, countsB)
	local P = Rules.PRICES
	local short = { a = { units = {}, coins = 0, cards = 0 }, b = { units = {}, coins = 0, cards = 0 } }
	local conv = { a = {}, b = {} } -- trading-up units waiting at this tier: { up, left }
	local function add(side, unit)
		table.insert(short[side].units, unit)
		short[side].coins += unit.coins
		short[side].cards += unit.count
	end
	for t = Rules.TOP, 1, -1 do
		local have = { a = countsA[t] or 0, b = countsB[t] or 0 }
		-- trading-up units first: they can't step down again, so only this tier's cards fill them
		for _, side in ipairs({ "a", "b" }) do
			for _, u in ipairs(conv[side]) do
				local pay = math.min(have[side], u.left)
				have[side] -= pay
				u.left -= pay
				if u.left > 0 then
					local coins = math.min(P[u.up], u.left * P[t])
					if u.up == Rules.TOP then coins = math.min(coins, math.ceil(P[u.up] * u.left / Rules.UP)) end
					add(side, { tier = t, count = u.left, up = u.up, coins = coins })
				end
			end
		end
		-- like for like
		local m = math.min(have.a, have.b)
		have.a -= m
		have.b -= m
		-- spare cards at this tier: the other side is short one each
		local nextConv = { a = {}, b = {} }
		for _, pair in ipairs({ { "a", "b" }, { "b", "a" } }) do
			local extra, owes = have[pair[1]], pair[2]
			if extra > 0 then
				if t > 1 then
					for _ = 1, extra do table.insert(nextConv[owes], { up = t, left = Rules.UP }) end
				else
					add(owes, { tier = 1, count = extra, coins = extra * P[1] })
				end
			end
		end
		conv = nextConv
	end
	return short.a, short.b
end

-- Words for one side's shortfall: "ADD 1 MORE 4-STAR", plus the coins way: "ADD 1200 COINS".
function Rules.shortText(s)
	if not s or #s.units == 0 then return nil end
	-- the same kind of missing card is said once with its count ("3 3-STARS (OR 9 2-STARS)"), not over and over
	local parts, order = {}, {}
	for _, u in ipairs(s.units) do
		local full = u.up and u.count == Rules.UP
		local key = full and ("up" .. u.up) or ((u.up and "part" or "card") .. u.tier)
		if not parts[key] then
			parts[key] = { n = 0, u = u, full = full }
			table.insert(order, key)
		end
		parts[key].n += full and 1 or u.count
	end
	local words = {}
	for _, key in ipairs(order) do
		local p = parts[key]
		if p.full then
			table.insert(words, string.format("%s (OR %s)", cardsWords(p.n, p.u.up), cardsWords(p.n * Rules.UP, p.u.tier)))
		else
			table.insert(words, cardsWords(p.n, p.u.tier, p.u.up ~= nil))
		end
	end
	return "ADD " .. table.concat(words, " + ")
end

-- The whole check, for one side's point of view as well as the server's.
-- mine / theirs = { tiers = { tier, ... }, coins = n }.
-- Returns a result: ok (the table is fair as it stands, coins included), mineShort / theirShort
-- (balance() for each), needMine / needTheirs (exact coins each side must add to make it fair),
-- and words: message (for the side called "mine"), theirMessage.
function Rules.check(mine, theirs)
	local cm, ct = Rules.counts(mine.tiers), Rules.counts(theirs.tiers)
	local sm, st = Rules.balance(cm, ct)
	local coinsM, coinsT = math.floor(tonumber(mine.coins) or 0), math.floor(tonumber(theirs.coins) or 0)
	local r = { mineShort = sm, theirShort = st, needMine = sm.coins, needTheirs = st.coins }
	local function words(c, s, coinsIn, who)
		if total(c) == 0 then return who == "you" and "PUT A CARD ON THE TABLE" or "WAITING FOR THEM TO PUT A CARD ON" end
		if coinsIn > 0 and coinsIn ~= s.coins then return "COINS DON'T MATCH: PRESS USE COINS AGAIN" end
		if s.cards == 0 then return nil end
		if coinsIn == s.coins then return nil end -- topped up with exactly the right coins
		local w = Rules.shortText(s)
		return string.format("%s: %s OR ADD %d COINS", who == "you" and "NOT A FAIR SWAP" or "THEY NEED TO", w, s.coins)
	end
	r.message = words(cm, sm, coinsM, "you")
	r.theirMessage = words(ct, st, coinsT, "them")
	r.ok = r.message == nil and r.theirMessage == nil
	-- each side at least one card (coins only top up), and nothing at all = not a trade
	if total(cm) == 0 or total(ct) == 0 then r.ok = false end
	if coinsM < 0 or coinsT < 0 then r.ok = false end
	return r
end

-- The MARKET's TRADE & SELL board swaps one sticker for one: like for like only.
function Rules.likeForLike(entryA, entryB)
	local a, b = Rules.tierOf(entryA), Rules.tierOf(entryB)
	return a ~= nil and a == b
end

return Rules
