-- Football Sticker Game: Sticker Server (packs, team, matches, coins, saving)
-- This is a Script. It goes in ServerScriptService.
-- It needs the FootballData module in ReplicatedStorage and the
-- MatchEngine module next to it in ServerScriptService.
--
-- Saving needs the game saved to Roblox, and in Studio it also needs
-- Game Settings > Security > "Enable Studio Access to API Services" on.
-- Without that the game still works, it just won't save.

------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------
local STARTING_PACKS = 3          -- packs a brand new player starts with
local PACK_EVERY_SECONDS = 3600   -- a free pack for every hour played (set to 30 to test)
local CARDS_PER_PACK = 5
local SHINY_CHANCE = 0.10         -- 1 in 10 cards comes out RARE and shiny
local AUTOSAVE_SECONDS = 30       -- save anything new this often

-- Coins: earned by playing matches, spent on packs
local STARTING_COINS = 0
local PACK_PRICE = 100
local COINS_FOR_PLAYING = 10
local COINS_FOR_A_DRAW = 10       -- on top of playing
local COINS_FOR_A_WIN = 30        -- on top of playing
local COINS_PER_GOAL = 5
local MATCH_COOLDOWN = 10         -- seconds between matches, so coins can't be farmed
local STORE_NAME = "StickerBook_v1"

------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
local Engine = require(script.Parent:WaitForChild("MatchEngine"))

-- How the sticker screen talks to this script
local remotes = Instance.new("Folder")
remotes.Name = "StickerRemotes"
local OpenPackRemote = Instance.new("RemoteFunction")
OpenPackRemote.Name = "OpenPack"
OpenPackRemote.Parent = remotes
local GetStateRemote = Instance.new("RemoteFunction")
GetStateRemote.Name = "GetState"
GetStateRemote.Parent = remotes
local StateChanged = Instance.new("RemoteEvent")
StateChanged.Name = "StateChanged"
StateChanged.Parent = remotes
local SetTeamRemote = Instance.new("RemoteFunction")
SetTeamRemote.Name = "SetTeam"
SetTeamRemote.Parent = remotes
local PlayMatchRemote = Instance.new("RemoteFunction")
PlayMatchRemote.Name = "PlayMatch"
PlayMatchRemote.Parent = remotes
local BuyPackRemote = Instance.new("RemoteFunction")
BuyPackRemote.Name = "BuyPack"
BuyPackRemote.Parent = remotes
remotes.Parent = ReplicatedStorage

local store
do
	local ok, err = pcall(function()
		store = DataStoreService:GetDataStore(STORE_NAME)
	end)
	if not ok then
		warn("[Stickers] Saving is OFF: " .. tostring(err))
		store = nil
	end
end

------------------------------------------------------------
-- PLAYER SAVES
------------------------------------------------------------
local profiles = {} -- player -> profile

local function saveKey(player)
	return "player_" .. player.UserId
end

-- Retry a DataStore call a few times; returns ok, result
local function tryStore(what, fn)
	local lastErr
	for attempt = 1, 3 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		warn(string.format("[Stickers] %s failed (try %d of 3): %s", what, attempt, tostring(result)))
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	return false, lastErr
end

local function cleanCollection(raw)
	local out = {}
	if type(raw) ~= "table" then
		return out
	end
	for key, rec in pairs(raw) do
		if type(key) == "string" and type(rec) == "table" then
			out[key] = {
				count = math.max(0, math.floor(tonumber(rec.count) or 0)),
				shiny = math.max(0, math.floor(tonumber(rec.shiny) or 0)),
			}
		end
	end
	return out
end

------------------------------------------------------------
-- YOUR TEAM: 11 sticker keys in formation order
------------------------------------------------------------
local function owns(profile, key)
	local e = Data.BY_KEY[key]
	if not e then
		return false
	end
	if e.starter then
		return true
	end
	local rec = profile.collection[key]
	return rec ~= nil and rec.count > 0
end

local function ownedEntries(profile)
	local list = {}
	for _, e in ipairs(Data.STARTERS) do
		table.insert(list, e)
	end
	for key, rec in pairs(profile.collection) do
		local e = Data.BY_KEY[key]
		if e and rec.count > 0 then
			table.insert(list, e)
		end
	end
	return list
end

-- Best team for a formation from everyone you own
local function autoTeam(profile, formation)
	local shape = Data.parseFormation(formation) or Data.parseFormation("4-4-2")
	local entries = ownedEntries(profile)
	local byPlayer = {}
	local players = {}
	for _, e in ipairs(entries) do
		byPlayer[e.player] = e.key
		table.insert(players, e.player)
	end
	local xi = Engine.pickXI(players, shape)
	-- pickXI returns lines in order GK, DEF, MID, FWD
	local slots = {}
	for _, line in ipairs({ "GK", "DEF", "MID", "FWD" }) do
		for _, x in ipairs(xi) do
			if x.line == line then
				table.insert(slots, byPlayer[x.player])
			end
		end
	end
	return { formation = Data.parseFormation(formation) and formation or "4-4-2", slots = slots }
end

local function validTeam(profile, team)
	if type(team) ~= "table" or type(team.slots) ~= "table" then
		return false
	end
	if not Data.parseFormation(team.formation) or #team.slots ~= 11 then
		return false
	end
	local seen = {}
	for i = 1, 11 do
		local key = team.slots[i]
		if type(key) ~= "string" or seen[key] or not owns(profile, key) then
			return false
		end
		seen[key] = true
	end
	return true
end

local function myTeamForMatch(profile)
	local shape = Data.parseFormation(profile.team.formation)
	local lineup, squad = {}, {}
	for i, key in ipairs(profile.team.slots) do
		local p = Data.BY_KEY[key].player
		table.insert(lineup, { player = p, line = Data.lineFor(shape, i) })
		table.insert(squad, p)
	end
	return { name = Data.MY_TEAM_NAME, formation = profile.team.formation, squad = squad, lineup = lineup }
end

local function loadProfile(player)
	local profile = {
		packs = STARTING_PACKS,
		playSeconds = 0,
		collection = {},
		coins = STARTING_COINS,
		record = { played = 0, won = 0, drawn = 0, lost = 0 },
		team = nil,
		history = {}, -- recent results, newest first
		lastMatch = -math.huge,
		canSave = false, -- only save if we loaded properly, so a failed load never wipes a save
		dirty = false,
	}
	if store then
		local ok, saved = tryStore("Loading " .. player.Name, function()
			return store:GetAsync(saveKey(player))
		end)
		if ok then
			profile.canSave = true
			if type(saved) == "table" then
				profile.packs = math.max(0, math.floor(tonumber(saved.packs) or STARTING_PACKS))
				profile.playSeconds = math.max(0, math.floor(tonumber(saved.playSeconds) or 0))
				profile.collection = cleanCollection(saved.collection)
				profile.coins = math.max(0, math.floor(tonumber(saved.coins) or STARTING_COINS))
				if type(saved.record) == "table" then
					for k in pairs(profile.record) do
						profile.record[k] = math.max(0, math.floor(tonumber(saved.record[k]) or 0))
					end
				end
				if type(saved.history) == "table" then
					for _, h in ipairs(saved.history) do
						if type(h) == "table" and type(h.opponent) == "string" and #profile.history < 8 then
							table.insert(profile.history, {
								opponent = h.opponent,
								scored = math.max(0, math.floor(tonumber(h.scored) or 0)),
								conceded = math.max(0, math.floor(tonumber(h.conceded) or 0)),
							})
						end
					end
				end
				if validTeam(profile, saved.team) then
					profile.team = { formation = saved.team.formation, slots = saved.team.slots }
				end
				print(string.format("[Stickers] Loaded %s: %d packs", player.Name, profile.packs))
			else
				print("[Stickers] New player " .. player.Name .. ", starting with " .. STARTING_PACKS .. " packs")
			end
		else
			warn("[Stickers] Couldn't load " .. player.Name .. "'s stickers, so this session won't be saved.")
		end
	end
	if not profile.team then
		profile.team = autoTeam(profile, "4-4-2")
	end
	return profile
end

local function saveProfile(player, profile, always)
	if not profile.canSave or not (profile.dirty or always) then
		return
	end
	profile.dirty = false
	local ok = tryStore("Saving " .. player.Name, function()
		store:SetAsync(saveKey(player), {
			version = 1,
			packs = profile.packs,
			playSeconds = profile.playSeconds,
			collection = profile.collection,
			coins = profile.coins,
			record = profile.record,
			team = profile.team,
			history = profile.history,
		})
	end)
	if ok then
		print("[Stickers] Saved " .. player.Name)
	else
		profile.dirty = true -- try again next time
	end
end

local function stateFor(profile)
	return {
		packs = profile.packs,
		secondsToNext = PACK_EVERY_SECONDS - (profile.playSeconds % PACK_EVERY_SECONDS),
		collection = profile.collection,
		saving = profile.canSave,
		coins = profile.coins,
		packPrice = PACK_PRICE,
		record = profile.record,
		team = profile.team,
		history = profile.history,
	}
end

------------------------------------------------------------
-- OPENING A PACK (done here, so it can't be faked)
------------------------------------------------------------
OpenPackRemote.OnServerInvoke = function(player)
	local profile = profiles[player]
	if not profile or profile.opening or profile.packs <= 0 then
		return nil
	end
	profile.opening = true
	profile.packs -= 1
	local cards = {}
	for _ = 1, CARDS_PER_PACK do
		local e = Data.drawSticker()
		local shiny = math.random() < SHINY_CHANCE
		local rec = profile.collection[e.key]
		local isNew = rec == nil
		if isNew then
			rec = { count = 0, shiny = 0 }
			profile.collection[e.key] = rec
		end
		rec.count += 1
		if shiny then
			rec.shiny += 1
		end
		table.insert(cards, { key = e.key, shiny = shiny, isNew = isNew })
	end
	profile.dirty = true
	profile.opening = false
	return { cards = cards, state = stateFor(profile) }
end

------------------------------------------------------------
-- TEAM, MATCHES AND COINS
------------------------------------------------------------
-- Pick a team. Send slots to set it by hand, or leave them out
-- to have the best team picked for that formation.
SetTeamRemote.OnServerInvoke = function(player, formation, slots)
	local profile = profiles[player]
	if not profile or not Data.parseFormation(formation) then
		return nil
	end
	local team
	if slots == nil then
		team = autoTeam(profile, formation)
	else
		team = { formation = formation, slots = slots }
		if not validTeam(profile, team) then
			return nil
		end
		local copy = {}
		for i = 1, 11 do
			copy[i] = slots[i]
		end
		team.slots = copy
	end
	profile.team = team
	profile.dirty = true
	return stateFor(profile)
end

local function findClub(name)
	for _, c in ipairs(Data.CLUBS) do
		if c.name == name then
			return c
		end
	end
	return nil
end

PlayMatchRemote.OnServerInvoke = function(player, clubName)
	local profile = profiles[player]
	local club = findClub(clubName)
	if not profile or not club or profile.opening then
		return nil
	end
	if os.clock() - profile.lastMatch < MATCH_COOLDOWN then
		return { tooSoon = math.ceil(MATCH_COOLDOWN - (os.clock() - profile.lastMatch)) }
	end
	profile.lastMatch = os.clock()

	local r = Engine.simulateMatch(myTeamForMatch(profile), club)
	local coins = COINS_FOR_PLAYING + COINS_PER_GOAL * r.homeGoals
	profile.record.played += 1
	if r.homeGoals > r.awayGoals then
		coins += COINS_FOR_A_WIN
		profile.record.won += 1
	elseif r.homeGoals == r.awayGoals then
		coins += COINS_FOR_A_DRAW
		profile.record.drawn += 1
	else
		profile.record.lost += 1
	end
	profile.coins += coins
	table.insert(profile.history, 1, { opponent = club.name, scored = r.homeGoals, conceded = r.awayGoals })
	while #profile.history > 8 do
		table.remove(profile.history)
	end
	profile.dirty = true

	local function sheet(xi)
		local out = {}
		for _, e in ipairs(xi) do
			table.insert(out, { name = e.player.name, line = e.line, outOfPosition = e.outOfPosition or false })
		end
		return out
	end
	return {
		home = Data.MY_TEAM_NAME,
		away = club.name,
		homeGoals = r.homeGoals,
		awayGoals = r.awayGoals,
		events = r.events,
		notes = r.notes,
		stats = r.stats,
		attacks = r.attacks,
		homeXI = sheet(r.homeXI),
		awayXI = sheet(r.awayXI),
		coinsEarned = coins,
		state = stateFor(profile),
	}
end

BuyPackRemote.OnServerInvoke = function(player)
	local profile = profiles[player]
	if not profile or profile.coins < PACK_PRICE then
		return nil
	end
	profile.coins -= PACK_PRICE
	profile.packs += 1
	profile.dirty = true
	return stateFor(profile)
end

GetStateRemote.OnServerInvoke = function(player)
	local profile = profiles[player]
	return profile and stateFor(profile) or nil
end

------------------------------------------------------------
-- JOINING AND LEAVING
------------------------------------------------------------
local function onJoin(player)
	local profile = loadProfile(player)
	if player.Parent then
		profiles[player] = profile
		StateChanged:FireClient(player, stateFor(profile))
	end
end

Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onJoin, p)
end

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile then
		profiles[player] = nil
		saveProfile(player, profile, true)
	end
end)

game:BindToClose(function()
	local waiting = 0
	for player, profile in pairs(profiles) do
		waiting += 1
		task.spawn(function()
			saveProfile(player, profile, true)
			waiting -= 1
		end)
	end
	local started = os.clock()
	while waiting > 0 and os.clock() - started < 25 do
		task.wait(0.2)
	end
end)

------------------------------------------------------------
-- FREE PACK FOR EVERY HOUR PLAYED, AND AUTOSAVE
------------------------------------------------------------
task.spawn(function()
	local sinceSave = 0
	while true do
		task.wait(1)
		sinceSave += 1
		for player, profile in pairs(profiles) do
			profile.playSeconds += 1
			if profile.playSeconds % PACK_EVERY_SECONDS == 0 then
				profile.packs += 1
				profile.dirty = true
				StateChanged:FireClient(player, stateFor(profile))
			end
		end
		if sinceSave >= AUTOSAVE_SECONDS then
			sinceSave = 0
			for player, profile in pairs(profiles) do
				-- play time counts towards the next free pack, so keep it
				task.spawn(saveProfile, player, profile, true)
			end
		end
	end
end)
