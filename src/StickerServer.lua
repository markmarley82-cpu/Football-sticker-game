-- Football Sticker Game: Sticker Server (packs and saving)
-- This is a Script. It goes in ServerScriptService.
-- It needs the FootballData module in ReplicatedStorage.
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
local STORE_NAME = "StickerBook_v1"

------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))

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

local function loadProfile(player)
	local profile = {
		packs = STARTING_PACKS,
		playSeconds = 0,
		collection = {},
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
				print(string.format("[Stickers] Loaded %s: %d packs", player.Name, profile.packs))
			else
				print("[Stickers] New player " .. player.Name .. ", starting with " .. STARTING_PACKS .. " packs")
			end
		else
			warn("[Stickers] Couldn't load " .. player.Name .. "'s stickers, so this session won't be saved.")
		end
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
