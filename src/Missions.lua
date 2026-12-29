-- Football Sticker Game: DAILY MISSIONS (the pool, the picks and the checker)
-- ModuleScript named exactly `Missions`, in ReplicatedStorage (the server counts and pays,
-- the client reads the pool's words for the MISSIONS screen). Missing module = no missions;
-- the rest of the game still runs.
--
-- Every UTC day each player gets three small missions: one EASY, one MEDIUM, one FUN, picked
-- from the pool below by their user id and the day, so rejoining gives the same three.
-- Everything is done by playing. Each mission pays once (coins only), finishing all three
-- pays a small bonus once (a Matchday pack). Missing a day loses nothing: there's no streak
-- and nothing counts down. Saved in profile.missions = { day, list, progress, done, bonus, form }.
-- Nothing here talks to Roblox: the server passes in what happened.

local M = {}

-- Rewards. Earnings are about 500-1000 coins an hour, so a whole day's missions (175 coins and a
-- 150-coin pack) are about 20-40 minutes' worth: a nice extra, not something that moves prices.
M.REWARDS = { easy = 40, medium = 75, fun = 60 }
M.BONUS_PACKS = 1 -- finishing all three: one Matchday pack (profile.packs)
M.TIERS = {
	{ id = "easy", name = "EASY", colour = { 70, 180, 90 } },
	{ id = "medium", name = "MEDIUM", colour = { 60, 140, 230 } },
	{ id = "fun", name = "FUN", colour = { 255, 110, 180 } },
}

-- The pool. need = how many it takes today. No derby missions (they'd need another player).
M.POOL = {
	easy = {
		{ id = "play-2", name = "Play 2 matches", about = "League, cup and challenge matches count, not friendlies.", need = 2 },
		{ id = "goals-3", name = "Score 3 goals", about = "Goals in league, cup and challenge matches today.", need = 3 },
		{ id = "open-pack", name = "Open a pack", about = "Any pack: a free one counts.", need = 1 },
	},
	medium = {
		{ id = "win", name = "Win a match", about = "Win a league, cup or challenge match (not a friendly).", need = 1 },
		{ id = "clean-sheet", name = "Keep a clean sheet", about = "Finish a match without letting a goal in.", need = 1 },
		{ id = "motm", name = "Get Man of the Match", about = "One of your players is the star of a match.", need = 1 },
		{ id = "good-call", name = "Make a great call", about = "Pick the best button in a quick choice during a match.", need = 1 },
	},
	fun = {
		{ id = "your-shot", name = "Score with YOUR SHOT", about = "Take a shot yourself in a match and score.", need = 1 },
		{ id = "your-save", name = "Make a save in YOUR SAVE", about = "Dive the right way and keep it out.", need = 1 },
		{ id = "me-score", name = "Score as the player-manager", about = "Put yourself in the team and get on the scoresheet.", need = 1 },
		{ id = "celebrate", name = "Show off a celebration", about = "Pick one in YOUR CLUB, CELEBRATIONS, then score.", need = 2 },
		{ id = "new-formation", name = "Try a new formation and win", about = "Win with a different formation from this morning's.", need = 1 },
		{ id = "market-buy", name = "Sign a player", about = "Buy any player from the MARKET.", need = 1 },
	},
}
M.ORDER = { "easy", "medium", "fun" }
M.BY_ID = {}
for _, tier in ipairs(M.ORDER) do
	for _, d in ipairs(M.POOL[tier]) do
		d.tier = tier
		d.coins = M.REWARDS[tier]
		M.BY_ID[d.id] = d
	end
end

-- Pictures (ChatGPT's league-art bundle, assets/league-art/missions; uploaded 19 Dec 2026).
-- One per mission id, plus "bonus" for all three done. Looks only: the counts and rewards
-- on the screen stay live text. An id missing here = the old plain tier tag / tick badge.
M.IMAGES = {
	["play-2"] = "rbxassetid://98085420303796",
	["goals-3"] = "rbxassetid://99455088112091",
	["open-pack"] = "rbxassetid://74179300687055",
	["win"] = "rbxassetid://78575321197429",
	["clean-sheet"] = "rbxassetid://77699568066944",
	["motm"] = "rbxassetid://137772945452592",
	["good-call"] = "rbxassetid://92903071807588",
	["your-shot"] = "rbxassetid://136354331283761",
	["your-save"] = "rbxassetid://114457789930745",
	["me-score"] = "rbxassetid://112450018061402",
	["celebrate"] = "rbxassetid://105503834840923",
	["new-formation"] = "rbxassetid://98450176177435",
	["market-buy"] = "rbxassetid://81397846167389",
	bonus = "rbxassetid://122557799207537",
}

-- The picture for a mission id (or "bonus"); also finds it by the mission's name (the
-- pop-up only gets the name). nil = no picture.
function M.imageFor(id, name)
	if id and M.IMAGES[id] then return M.IMAGES[id] end
	if name then
		for key, d in pairs(M.BY_ID) do
			if d.name == name then return M.IMAGES[key] end
		end
	end
	return nil
end

function M.dayOf(now)
	return math.floor((tonumber(now) or 0) / 86400)
end

-- Park-Miller numbers (whole-number maths only, so every Luau gives the same picks)
local function random(seed)
	local x = seed % 2147483646 + 1
	return function(n)
		x = (x * 16807) % 2147483647
		return x % n + 1
	end
end

-- The day's three ids, easy / medium / fun: the same for the same player and day.
function M.pick(userId, day)
	local id = math.floor(math.abs(tonumber(userId) or 0))
	local d = math.floor(tonumber(day) or 0)
	local rand = random((id % 1000003) * 7919 + (d % 1000003) * 104729 + 12345)
	for _ = 1, 4 do rand(2) end
	local list = {}
	for i, tier in ipairs(M.ORDER) do
		local pool = M.POOL[tier]
		list[i] = pool[rand(#pool)].id
	end
	return list
end

-- A new day's set. form = the formation you had when they were made ("Try a new formation").
function M.fresh(userId, day, form)
	return { day = day, list = M.pick(userId, day), progress = { 0, 0, 0 }, done = { false, false, false }, bonus = false,
		form = type(form) == "string" and form or nil }
end

-- From a save: today's set kept (progress cleaned), anything else = a new set.
function M.clean(saved, userId, day, form)
	if type(saved) ~= "table" or tonumber(saved.day) ~= day or type(saved.list) ~= "table" then
		return M.fresh(userId, day, form)
	end
	local out = M.fresh(userId, day, form)
	for i, tier in ipairs(M.ORDER) do
		local d = M.BY_ID[saved.list[i]]
		if not d or d.tier ~= tier then return M.fresh(userId, day, form) end
		out.list[i] = d.id
		local done = type(saved.done) == "table" and saved.done[i] == true
		local n = type(saved.progress) == "table" and tonumber(saved.progress[i]) or 0
		n = (n and n == n) and math.floor(n) or 0
		out.done[i] = done
		out.progress[i] = done and d.need or math.clamp(n, 0, d.need - 1) -- only ever paid by the server as it happens
	end
	out.bonus = saved.bonus == true and out.done[1] and out.done[2] and out.done[3]
	if type(saved.form) == "string" and #saved.form <= 8 then out.form = saved.form end
	return out
end

-- Today's set (a new day makes a new one). Returns it.
function M.ensure(profile, userId, now)
	local day = M.dayOf(now or os.time())
	local m = profile.missions
	if type(m) ~= "table" or m.day ~= day then
		m = M.fresh(userId, day, profile.team and profile.team.formation)
		profile.missions = m
		profile.dirty = true
	end
	return m
end

-- Move a mission on by n (if it's one of today's and not done). Pays when it's done, and the
-- bonus when all three are. Returns what was finished: { { name, coins, packs, tier, bonus } }.
function M.add(profile, userId, id, n, now)
	local m = M.ensure(profile, userId, now)
	local got = {}
	n = math.floor(tonumber(n) or 0)
	if n <= 0 then return got end
	for i, mid in ipairs(m.list) do
		local d = M.BY_ID[mid]
		if mid == id and d and not m.done[i] then
			m.progress[i] = math.min(d.need, m.progress[i] + n)
			if m.progress[i] >= d.need then
				m.done[i] = true
				profile.coins = (profile.coins or 0) + d.coins
				table.insert(got, { id = d.id, name = d.name, about = d.about, tier = d.tier, coins = d.coins, packs = 0 })
			end
			profile.dirty = true
		end
	end
	if #got > 0 and not m.bonus and m.done[1] and m.done[2] and m.done[3] then
		m.bonus = true
		profile.packs = (profile.packs or 0) + M.BONUS_PACKS
		table.insert(got, { id = "bonus", name = "All three missions done!", about = "Bonus: a Matchday pack. New missions tomorrow.",
			tier = "bonus", coins = 0, packs = M.BONUS_PACKS, bonus = true })
	end
	return got
end

-- How far along a mission is (nil if it isn't one of today's)
function M.progressOf(profile, id)
	local m = profile.missions
	if type(m) ~= "table" then return nil end
	for i, mid in ipairs(m.list or {}) do
		if mid == id then return m.progress[i], m.done[i] end
	end
	return nil
end

-- After one of your matches. info = { r = Engine.result, side = "home"/"away", you = your shot/save
-- were on (a normal match), meName = your player-manager's name (nil = none), formation = the one
-- you played }. Returns what was finished.
function M.afterMatch(profile, userId, info, now)
	M.ensure(profile, userId, now)
	local r, side = info.r, info.side or "home"
	local other = side == "home" and "away" or "home"
	local us = side == "home" and r.homeGoals or r.awayGoals
	local them = side == "home" and r.awayGoals or r.homeGoals
	local shots, saves, meGoals = 0, 0, 0
	for _, ev in ipairs(r.events or {}) do
		if ev.kind == "goal" and ev.side == side then
			if info.you and ev.yours then shots += 1 end
			if info.meName and ev.who == info.meName then meGoals += 1 end
		elseif ev.kind == "save" and ev.side == other and info.you and ev.yours and ev.dived ~= false then
			saves += 1
		end
	end
	local got = {}
	local function add(id, n)
		for _, x in ipairs(M.add(profile, userId, id, n, now)) do table.insert(got, x) end
	end
	add("play-2", 1)
	add("goals-3", r.scored and r.scored[side] or us) -- (scored: the other one left, and these are the real ones)
	local won = us > them or r.pens ~= nil and r.pens.won == side -- (a cup tie on penalties)
	if won then add("win", 1) end
	if them == 0 and not r.forfeit then add("clean-sheet", 1) end
	if r.motm and r.motm.side == side then add("motm", 1) end
	add("your-shot", shots)
	add("your-save", saves)
	add("me-score", meGoals)
	local step = M.progressOf(profile, "celebrate")
	if step == 1 and us > 0 then add("celebrate", 1) end -- picked one earlier today, now scored
	local m = profile.missions
	if won and m.form and info.formation and info.formation ~= m.form then add("new-formation", 1) end
	return got
end

-- A quick choice answered by pressing a button: q = how good each button is (the server's
-- numbers), pick = the one pressed. The best call = nothing scores higher, and it's a good one.
function M.isBestCall(q, pick)
	if type(q) ~= "table" or q[pick] == nil then return false end
	local mine = q[pick]
	if mine <= 0.15 then return false end -- the engine's "good call" line
	for _, x in pairs(q) do
		if x > mine then return false end
	end
	return true
end

-- What the screen needs (sent in the state): the three missions and the bonus.
function M.state(profile)
	local m = profile.missions
	if type(m) ~= "table" then return nil end
	local list = {}
	for i, id in ipairs(m.list) do
		local d = M.BY_ID[id]
		if d then
			table.insert(list, { id = id, name = d.name, about = d.about, tier = d.tier, need = d.need,
				have = m.progress[i] or 0, done = m.done[i] == true, coins = d.coins })
		end
	end
	return { day = m.day, list = list, bonus = m.bonus == true, bonusPacks = M.BONUS_PACKS }
end

-- The full-time line
function M.newsLine(x)
	if x.bonus then return string.format("All three missions done! +%d Matchday pack", x.packs or M.BONUS_PACKS) end
	return string.format("Mission done: %s +%d coins", x.name, x.coins or 0)
end

return M
