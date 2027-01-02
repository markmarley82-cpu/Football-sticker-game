-- Football Sticker Game: Sticker Server (packs, team, matches, coins,
-- grounds, upgrades, challenges, saving)
-- This is a Script. It goes in ServerScriptService.
-- It needs the FootballData module in ReplicatedStorage, and the
-- MatchEngine and StadiumBuilder modules next to it in ServerScriptService.
--
-- Saving needs the game saved to Roblox, and in Studio it also needs
-- Game Settings > Security > "Enable Studio Access to API Services" on.
-- Without that the game still works, it just won't save.

------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------
local STARTING_PACKS = 1          -- packs a brand new player starts with...
local WELCOME_PACKS = 2           -- ...and one more after each of the first matches, this many (3 in all, as before: Mark 23 Dec, FIRST FIVE MINUTES)
local PACK_EVERY_SECONDS = 3600   -- a free pack for every hour played (set to 30 to test)
local CARDS_PER_PACK = 5
-- (the 1 in 10 shiny chance is Data.SHINY_CHANCE in FootballData, so the shop's odds match)
local AUTOSAVE_SECONDS = 30       -- save anything new this often

-- Coins: earned by playing matches, spent on packs
local STARTING_COINS = 0
-- PACK PRICES (coins only, never Robux) are in Data.PACK_TIERS in FootballData, with each pack's odds:
-- MATCHDAY 150, SILVER 400, GOLD 1000, LEGENDARY 2500, CLASSIC 6000 (21 Dec play test: "balance it out"). PACK_PRICE / LEGEND_PACK_PRICE are read from it below.
local COINS_FOR_PLAYING = 10
local COINS_FOR_A_DRAW = 10       -- on top of playing
local COINS_FOR_A_WIN = 30        -- on top of playing
local COINS_PER_GOAL = 5
-- FAIR PAY (Mark, 19 Dec: "the better your team is, the less coins you get for winning against lower
-- teams"). NORMAL matches against league clubs only (picked on PLAY MATCH): the win bonus and goal coins
-- (never the 10 for playing, the draw bonus or gate money) are scaled by the gap between the two teams'
-- ratings at kick-off (strength(), the same numbers GIANT KILLER uses). Season fixtures, derbies/challenges,
-- cups, Champions League, missions, achievements, streak and free packs are unchanged.
local FAIR_PAY = {
	fullWithin = 5,       -- opponent up to this many points below you (or stronger) = full pay
	cutPerPoint = 0.06,   -- each point weaker beyond that takes 6% off
	floor = 0.20,         -- never less than 20% (never zero)
	bonusPerPoint = 0.03, -- opponent stronger than you: +3% for each point above you...
	bonusCap = 0.50,      -- ...up to +50%
	goodMatch = 5,        -- PLAY MATCH says GOOD MATCH for clubs within this many points either side of you
}
-- A LEAGUE win pays more the higher your division (29 Dec, Mark: "Do whats best in the interest of retention"). Going up used
-- to cut your pay: the teams get harder, so fewer wins and goals (about 46 coins a match at first, 36 in Division 1).
FAIR_PAY.divisionWin = { [1] = 60, [2] = 30 } -- (were 30 and 15: doubled with the rest, below)
-- DOUBLE MATCH PAY (29 Dec, Mark: "Aye, write those three now"): what a LEAGUE or FCG CUP match pays (playing, win or draw, goals)
-- times this. Friendlies (gate only), challenges (a derby win is double already), server cups and what the ground earns are as before.
FAIR_PAY.season = 2
-- ...ONLY FOR A MATCH THAT'S PLAYED (29 Dec, Mark: "Yea"): over in less than this many seconds from kick-off (SKIP pressed early),
-- it pays the old amount, win bonus and all. SHORT and FAST take 100 s or more, so nobody who watches his match loses out.
FAIR_PAY.played = 60
-- SHOOTOUTS AGAINST THE COMPUTER: { w, l, run = wins in a row, best = the longest run, day, paid = how many paid coins that day }
function FAIR_PAY.solo(saved)
	saved = type(saved) == "table" and saved or {}
	local o = {}
	for _, k in ipairs({ "w", "l", "run", "best", "day", "paid" }) do
		local n = tonumber(saved[k])
		o[k] = n and n == n and math.clamp(math.floor(n), 0, 1e9) or 0
	end
	return o
end
-- CROSSBAR CHALLENGE and the kick-about pitch (ModuleScript "Crossbar" in ReplicatedStorage). Missing = neither is there.
FAIR_PAY.crossbar = (function()
	local module = game:GetService("ReplicatedStorage"):FindFirstChild("Crossbar")
	local ok, m = pcall(function() return module and require(module) end)
	return ok and type(m) == "table" and m.clean and m or nil
end)()
function FAIR_PAY.cross(saved) -- what's saved: best, hits, goes and today's coins
	if FAIR_PAY.crossbar then return FAIR_PAY.crossbar.clean(saved) end
	return type(saved) == "table" and saved or {}
end
local ARCH_X = 740 -- League Arch's forecourt starts about here (DRESSED TO IMPRESS achievement)
local MATCH_COOLDOWN = 45         -- seconds between kick-offs, so coins can't be farmed (was 10: abandoning and restarting paid a full match every 10 s)
local GATE_MONEY_PER_LEVEL = 0    -- was 5 a level a home match; 0 since looks-shop: upgrades can be bought with
                                  -- Robux, so the ground is pride and looks only (Mark, 19 Dec 2026)
local COINS_FOR_DEFENDING = 15    -- when someone challenges your ground and you don't lose
-- DERBY MATCHES (Mark, 18 Dec): every challenge between two players on the server is a derby
local DERBY_PAY_MULTIPLIER = 2    -- the winner's match coins (playing + win + goals, never gate money)
local DERBY_DOUBLES_PER_DAY = 5   -- double pay at most this many times a UTC day for each pair, then normal pay
local DERBY_CROWD_RATING = 100    -- the host ground's seats fill right up (90+ is a sellout) while the derby plays
-- Selling spare stickers (you always keep one): coins by stars, rare shiny ones pay double
-- 22 Dec: was 2/4/7/12/20, so a spare 5-star (6000 to buy) sold for 20. Still far below what a pack costs: see
-- tests/packtiers.lua (selling every card of a pack never pays for the pack)
local SELL_PRICES = { [1] = 3, [2] = 6, [3] = 12, [4] = 30, [5] = 150 } -- (29 Dec: 5-star 100 -> 150; any more and a top team nearly gets a pack's price back)
local SELL_PER_LEVEL = 3 -- a levelled copy (if one is ever sold) pays this much more for each level after LV 1
-- Stamina: playing a full match uses this much fitness (out of 100). Attacking
-- runs the legs off them, defending is easier. Players get it back over time
-- (even when you're offline) and a bit more for every match they sit out.
local FITNESS_PER_MATCH = 25
local STYLE_EFFORT = { ATTACK = 1.2, NEUTRAL = 1.0, DEFEND = 0.8 }
local FITNESS_BACK_PER_MINUTE = 3 -- real minutes: knackered to fresh in about half an hour
local FITNESS_BACK_RESTING = 15 -- for each of your matches he sits out
local MATCH_STEP = 5 -- the server plays this many minutes ahead of the screen, so subs come on quickly
local HALF_TIME_LIMIT = 240 -- seconds: a match left waiting (half time or your shot) is finished for you after this
-- Injuries: a hurt player misses this many of your next matches (picked at random)
local INJURY_MATCHES_MIN, INJURY_MATCHES_MAX = 1, 2
local RED_CARD_BAN = 2 -- a man sent off misses this many of your matches (counted like injuries)
local MOTM_XP = 5 -- Man of the Match: bonus XP for his sticker (or your player-manager ladder)
-- Goal celebrations (looks only): everyone starts with these three, and every
-- GOALS_PER_CELEB goals your team scores unlocks the next one in Celebrations.MOVES order
local CELEBS_START = { "knee-slide", "fist-pump", "aeroplane" }
local GOALS_PER_CELEB = 5

-- Where the grounds go in the world: two rows of three. With GPT's town the south row
-- (4-6) is turned round so every ground's gate faces the main road at Z = 0.
local PLOT_ORIGINS = {
	Vector3.new(-220, 0, -110), Vector3.new(0, 0, -110), Vector3.new(220, 0, -110),
	Vector3.new(-220, 0, 110), Vector3.new(0, 0, 110), Vector3.new(220, 0, 110),
}
local STORE_NAME = "StickerBook_v4" -- fresh start (Mark 25 Dec 2026: "wipe saves"); v1, v2 and v3 are not read (and not deleted)

------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
local PACK_PRICE = Data.PACK_TIER.normal.price -- MATCHDAY PACK, about 10-15 minutes of playing (Mark, 18 Dec: was 100)
local LEGEND_PACK_PRICE = Data.PACK_TIER.legend.price -- about 4-5 hours of playing (Mark, 18 Dec: was 1000)
local Badge=require(ReplicatedStorage:WaitForChild("BadgeDesigner"))
local Crests=require(ReplicatedStorage:WaitForChild("ClubCrests"))
-- GPT's goal celebrations (ModuleScript "Celebrations" in ReplicatedStorage). If it's
-- missing the game still runs; saved celebrations are kept as they are.
local Celebs
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Celebrations", 10)) end)
	if ok and type(m) == "table" and m.BY_KEY then Celebs = m else warn("[Stickers] No Celebrations module: celebrations are off.") end
end
-- ACHIEVEMENTS (ModuleScript "Achievements" in ReplicatedStorage). Missing = no achievements.
local Ach
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Achievements", 10)) end)
	if ok and type(m) == "table" and m.LIST then Ach = m else warn("[Stickers] No Achievements module: achievements are off.") end
end
-- DAILY MISSIONS (ModuleScript "Missions" in ReplicatedStorage). Missing = no missions.
local Missions
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Missions", 10)) end)
	if ok and type(m) == "table" and m.POOL then Missions = m else warn("[Stickers] No Missions module: daily missions are off.") end
end
local TextService = game:GetService("TextService")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

-- LEAGUE ARCH DISPLAY: the big screen over the players' tunnel at League Arch (and the
-- FINALS WELCOME sign) show whatever is set here, as workspace attributes ArchTitle,
-- ArchHome, ArchAway, ArchScore, ArchStatus. status: "NEXT FINAL", "LIVE", "FULL TIME",
-- or "" = no final on (the screen then says LEAGUE ARCH / FINALS VENUE).
-- e.g. setArch("SERVER CUP FINAL", "Linfeeld", "Mark's FC", "2-1", "LIVE")
local function setArch(title, home, away, score, status)
	workspace:SetAttribute("ArchTitle", tostring(title or ""))
	workspace:SetAttribute("ArchHome", tostring(home or ""))
	workspace:SetAttribute("ArchAway", tostring(away or ""))
	workspace:SetAttribute("ArchScore", tostring(score or ""))
	workspace:SetAttribute("ArchStatus", tostring(status or ""))
end
if workspace:GetAttribute("ArchStatus") == nil then
	setArch("", "", "", "", "") -- idle until a final is on
end

-- Your own club name. What the player typed is saved; everyone sees it only after
-- Roblox's filter has passed it (checked again every time they join). A name that
-- comes back with any #s, or a filter that fails, means the old name stays.
local NAME_MIN, NAME_MAX, NAME_WAIT = 3, 24, 60
local function cleanName(text)
	if type(text) ~= "string" then return nil end
	text = text:gsub("%s+", " "):match("^%s*(.-)%s*$")
	if #text < NAME_MIN or #text > NAME_MAX then return nil, "Use 3 to 24 letters." end
	if text:find("[^%w %.'&%-]") then return nil, "Letters, numbers, spaces and . ' & - only." end
	for _, club in ipairs(Data.CLUBS) do
		if club.name:lower() == text:lower() then return nil, "That's already a club in the league." end
	end
	return text
end
local function filterName(text, player)
	local ok, shown = pcall(function()
		return TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(shown) == "string" and shown ~= "" and not shown:find("#") then
		return shown
	end
	return nil
end
-- the club crest sheets (same as CREST_IMAGES in StickerBook)
local CREST_IMAGES={
	A="rbxassetid://123104366844157",
	B="rbxassetid://99920539147708",
	C="rbxassetid://128702642559409",
	D="rbxassetid://94970912839835",
	E="rbxassetid://91585372665200", -- GPT's sheets E and F (28 newer clubs), uploaded 19 Dec 2026
	F="rbxassetid://94966715178773",
	G="rbxassetid://134593633168454", -- GPT's sheet G (16 lower-league clubs, Round 6), uploaded 19 Dec 2026
}
local Season=require(script.Parent:WaitForChild("Season"))
-- Server cups and the weekly Champions League (ModuleScript "Competitions" next to this
-- script). Missing = no competitions; everything else still works.
local Comp
do
	local ok, m = pcall(function() return require(script.Parent:FindFirstChild("Competitions")) end)
	if ok and type(m) == "table" and m.start then Comp = m else warn("[Stickers] No Competitions module: cups are off.") end
end
-- GPT's matchday streets (ModuleScript "MatchdayStreets" in ReplicatedStorage; StadiumBuilder builds the
-- forecourt): fans walk in when a match plays at a ground, the open-top bus for a new trophy. Missing = none.
local Streets = (function()
	local m = ReplicatedStorage:FindFirstChild("MatchdayStreets")
	local ok, s = false, nil
	if m then ok, s = pcall(require, m) end
	return ok and type(s) == "table" and s or nil
end)()
-- FACE-TO-FACE TRADING (ModuleScript "TradeServer" next to this script; it needs "TradeRules" in
-- ReplicatedStorage, which the MARKET board's like-for-like check uses too). Missing = no trading face to face.
-- One table (Trade.server, Trade.rules) so the main chunk only gains one local.
local Trade = {}
do
	local ok, m = pcall(function() return require(script.Parent:FindFirstChild("TradeServer")) end)
	if ok and type(m) == "table" and m.start then Trade.server = m else warn("[Stickers] No TradeServer module: face-to-face trading is off.") end
	local okR, r = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("TradeRules", 10)) end)
	if okR and type(r) == "table" and r.check then Trade.rules = r else Trade.server = nil end
end
local Engine = require(script.Parent:WaitForChild("MatchEngine"))
local stadiumSource=script.Parent:WaitForChild("StadiumBuilder")
local Builder=require(stadiumSource)
local preview=stadiumSource:Clone()
preview.Name="GroundPreview"
local function strength(xi)
	local total=0
	for _,slot in ipairs(xi) do
		local p=slot.player
		total=total+p.ovr*Engine.positionPenalty(Engine.roleOf(p),slot.role or slot.line)
	end
	return total/math.max(1,#xi)
end
FAIR_PAY.ratings = {} -- league club name -> its kick-off rating (the same eleven the engine picks)
for i,c in ipairs(Data.CLUBS) do
	local xi=Engine.pickXI(c.squad,c.formation)
	FAIR_PAY.ratings[c.name]=strength(xi)
	preview:SetAttribute("Rating"..i,FAIR_PAY.ratings[c.name])
end
-- FAIR PAY: what share of the win bonus and goal coins a normal match against a league club pays
-- (1 = full pay, 0.2 = the floor, up to 1.5 against a much stronger club)
function FAIR_PAY.multiplier(mine, theirs)
	mine, theirs = tonumber(mine), tonumber(theirs)
	if not mine or not theirs or mine ~= mine or theirs ~= theirs then
		return 1
	end
	local gap = theirs - mine -- above 0: they're stronger
	if gap > 0 then
		return 1 + math.min(FAIR_PAY.bonusCap, gap * FAIR_PAY.bonusPerPoint)
	end
	local beyond = -gap - FAIR_PAY.fullWithin
	if beyond <= 0 then
		return 1
	end
	return math.max(FAIR_PAY.floor, 1 - beyond * FAIR_PAY.cutPerPoint)
end
-- FRIENDLY GATE (Mark, 21 Dec: friendlies pay "gate only", "scaled by the popularity of the 2 clubs"): the only
-- coins a friendly pays, win or lose. Popularity comes from playing, never Robux (stands can be bought): a league
-- club's is its rating (FAIR_PAY.ratings: Dungannon ~56 to Not So Real Madrid ~86), yours is your eleven's rating
-- at kick-off. Each mapped 55 -> 0, 86 -> 1; gate = MIN + (MAX - MIN) x the average. Kept under a league win.
FAIR_PAY.gateMin, FAIR_PAY.gateMax, FAIR_PAY.popLow, FAIR_PAY.popHigh = 5, 30, 55, 86
function FAIR_PAY.friendlyGate(mine, theirs)
	local function pop(r)
		return math.clamp(((tonumber(r) or FAIR_PAY.popLow) - FAIR_PAY.popLow) / (FAIR_PAY.popHigh - FAIR_PAY.popLow), 0, 1)
	end
	return math.floor(FAIR_PAY.gateMin + (FAIR_PAY.gateMax - FAIR_PAY.gateMin) * (pop(mine) + pop(theirs)) / 2 + 0.5)
end
-- THE STANDS, BURGER VAN AND CLUB SHOP (Mark, 24 Dec: "why would you build a burger van if you weren't going to make money from a
-- burger van"): coins at every HOME league or cup game, win or lose; never a friendly or a challenge, so skipping friendlies
-- can't farm it. How much is in Builder.UPGRADES (earns). A level someone paid Robux for before it went coins only earns nothing.
-- No id = the whole ground; id (and level) = just that one, at that level.
function FAIR_PAY.stalls(profile, id, level)
	local total = 0
	for _, u in ipairs(Builder.UPGRADES) do
		if u.earns and (not id or u.id == id) then
			local paid = not profile.tester and type(profile.looks) == "table" and type(profile.looks.robuxGround) == "table"
				and tonumber(profile.looks.robuxGround[u.id]) or 0
			total += u.earns[(level or profile.ground[u.id] or 0) - paid] or 0
		end
	end
	return total
end
-- the coins a match pays (playing + draw/win + goals; gate money is added separately).
-- fair = FAIR_PAY.multiplier (1 for anything that isn't a normal match against a league club)
function FAIR_PAY.coins(goalsFor, goalsAgainst, fair, pensWon)
	local scaled = COINS_PER_GOAL * goalsFor + ((goalsFor > goalsAgainst or pensWon) and COINS_FOR_A_WIN or 0)
	local coins = COINS_FOR_PLAYING + math.floor(scaled * (fair or 1) + 0.5)
	if goalsFor == goalsAgainst and not pensWon then
		coins += COINS_FOR_A_DRAW
	end
	return coins, scaled
end
preview.Parent=ReplicatedStorage
local fillSeats={}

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
local SecondHalfRemote = Instance.new("RemoteFunction")
SecondHalfRemote.Name = "SecondHalf"
SecondHalfRemote.Parent = remotes
local PlayOnRemote = Instance.new("RemoteFunction")
PlayOnRemote.Name = "PlayOn"
PlayOnRemote.Parent = remotes
local applyChanges -- below: your subs and style changes
local TakeShotRemote = Instance.new("RemoteFunction")
TakeShotRemote.Name = "TakeShot"
TakeShotRemote.Parent = remotes
local BuyPackRemote = Instance.new("RemoteFunction")
BuyPackRemote.Name = "BuyPack"
BuyPackRemote.Parent = remotes
local BuyUpgradeRemote = Instance.new("RemoteFunction")
BuyUpgradeRemote.Name = "BuyUpgrade"
BuyUpgradeRemote.Parent = remotes
local OpenManagerEvent = Instance.new("RemoteEvent")
OpenManagerEvent.Name = "OpenManager"
OpenManagerEvent.Parent = remotes
local ChallengeResultEvent = Instance.new("RemoteEvent")
ChallengeResultEvent.Name = "ChallengeResult"
ChallengeResultEvent.Parent = remotes
-- TESTERS: Mark's three boys. Put their Roblox user IDs in here (the number in the
-- address of their Roblox profile page), e.g. [123456789] = true.
-- Testers get every pack level free (0 coins: Matchday, Silver, Gold, Legendary; Mark 19 Dec
-- 21:20; market cards, upgrades and REFRESH still cost coins), everything in the Robux shop
-- free, and a quiet edge in matches:
-- their team plays a little better on the day. Nothing on screen says so.
local TESTERS = {
	[4898169271] = true, -- Markiepoo9009
	[8220737144] = true, -- JohnathonClothingFan
	[4898204210] = true, -- Matthewpoo9009
	[8083398768] = true, -- Mark (20 Dec: "I forgot to include myself in the free upgrades and free packs")
}
-- TESTERS_ON = false for the BETA (Mark 22 Dec 2026: "ready for a beta test no free stuff"):
-- nobody, the creator included, gets free packs, free Robux items or a match edge. true = back on.
local TESTERS_ON = false
local TESTER_EDGE = TESTERS_ON and 1.08 or 1 -- how much better a tester's team plays (1 = no edge)
local function isTester(player)
	if not player or not TESTERS_ON then return false end
	-- the game's own creator always tests for free too (a user-owned game)
	return TESTERS[player.UserId] == true
		or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end

-- Daily login streak: come back each day for a bigger reward. Miss a day and it
-- starts again at day 1. Day 7 is the big one, then the week starts over (the
-- streak count keeps going up for bragging rights). Days change at midnight GMT.
local STREAK_REWARDS = {
	-- upped (Mark, 20 Dec: "the daily streak needs upped"; tried tripled, then "put it back to one times"):
	-- was 20/30/40/50/60+1/75/100+2 (375 coins, 3 packs a week, when a pack costs 150); now 1,000 coins and
	-- 6 packs a week
	{ coins = 50 }, { coins = 75, packs = 1 }, { coins = 100 }, { coins = 125, packs = 1 },
	{ coins = 150 }, { coins = 200, packs = 1 }, { coins = 300, packs = 3 },
}
local StreakEvent = Instance.new("RemoteEvent")
StreakEvent.Name = "Streak"
StreakEvent.Parent = remotes
local NoticeEvent = Instance.new("RemoteEvent")
NoticeEvent.Name = "Notice"
NoticeEvent.Parent = remotes
local AchievementEvent = Instance.new("RemoteEvent")
AchievementEvent.Name = "Achievement"
AchievementEvent.Parent = remotes
-- IN-WORLD PACK OPENING (src/PackShow.lua): the cards someone pulled, sent to players standing near him
local PackShowEvent = Instance.new("RemoteEvent")
PackShowEvent.Name = "PackShow"
PackShowEvent.Parent = remotes
local ClubAction=Instance.new("RemoteFunction")
ClubAction.Name="ClubAction"
ClubAction.Parent=remotes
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
		if type(key) == "string" and type(rec) == "table" and not Data.isMe(key) then -- your own card is never a sticker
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
	if e.me then
		return key == profile.meKey -- only your own player-manager card, never someone else's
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
	local me = profile.meKey and Data.BY_KEY[profile.meKey]
	if me then
		table.insert(list, me) -- you, the player-manager
	end
	for key, rec in pairs(profile.collection) do
		local e = Data.BY_KEY[key]
		if e and rec.count > 0 then
			table.insert(list, e)
		end
	end
	return list
end

local function suspended(profile, key)
	return (profile.suspended and profile.suspended[key] or 0) > 0
end
-- can't play: injured, or banned after a red card (Auto Pick, kick-off cover and subs skip him)
local function injured(profile, key)
	return (profile.injuries and profile.injuries[key] or 0) > 0 or suspended(profile, key)
end

-- Fitness: only tired players are stored (key -> 0..100); everyone else is 100.
-- Recovery over time is worked out whenever we look.
local function recover(profile)
	profile.fitness = profile.fitness or {}
	local now = os.time()
	local elapsed = math.max(0, now - (profile.fitnessTime or now))
	profile.fitnessTime = now
	local gain = elapsed / 60 * FITNESS_BACK_PER_MINUTE
	if gain > 0 then
		for key, fit in pairs(profile.fitness) do
			fit += gain
			profile.fitness[key] = fit < 100 and fit or nil
		end
	end
end
local function fitnessOf(profile, key)
	return profile.fitness and profile.fitness[key] or 100
end

-- Player levels: XP is saved per sticker (key -> XP, missing = 0). Levels are
-- worked out here on the server only, so the screen can't fake them.
local function levelOf(profile, key)
	return Data.levelOf(profile.xp and profile.xp[key] or 0)
end
-- A player at a level: a copy with the level's small boost
-- (ATT, DEF and PAS, or a keeper's one rating), or just himself at LV 1
local function boosted(p, level)
	local bonus = Data.LEVEL_BOOST * ((tonumber(level) or 1) - 1)
	if bonus <= 0 then
		return p
	end
	local copy = table.clone(p)
	copy.ovr = math.min(99, p.ovr + bonus)
	if p.pos ~= "GK" then
		copy.att = math.min(99, p.att + bonus)
		copy.def = math.min(99, p.def + bonus)
		copy.pas = math.min(99, p.pas + bonus)
	end
	return copy
end
-- The player as he plays for you, with his level's boost
local function levelled(profile, key, p)
	return boosted(p, levelOf(profile, key))
end

------------------------------------------------------------
-- YOUR PLAYER-MANAGER CARD: you, in your own team. Key "ME|<UserId>" (Data.meEntry).
-- profile.me = { id, name, role, xp, rating, matches, changedAt, picked, always, hair, skin }.
-- His stats come from his own long XP ladder (Data.ME_XP_LEVELS), so he never gets
-- the sticker levels' boost (profile.xp never holds his key).
------------------------------------------------------------
local function newMe(player)
	return { id = player.UserId, name = player.DisplayName, role = "CM", xp = 0, rating = Data.ME_START, matches = 0, changedAt = 0,
		picked = false, always = true, hair = "dark", skin = nil }
end
local function cleanMe(saved, player)
	local me = newMe(player)
	if type(saved) == "table" then
		if Data.ROLE_LINE[saved.role] then me.role = saved.role end
		me.xp = math.clamp(math.floor(tonumber(saved.xp) or 0), 0, Data.ME_XP_LEVELS[Data.ME_MAX_LEVEL])
		me.rating = Data.meRating(saved.rating, Data.meLevelOf(me.xp)) -- (saves before 27 Dec have none)
		me.matches = math.max(0, math.floor(tonumber(saved.matches) or 0))
		me.changedAt = math.max(0, math.floor(tonumber(saved.changedAt) or 0))
		me.picked = saved.picked == true
		me.always = saved.always ~= false
		me.toPlace = saved.toPlace == true or nil -- (he changed position while banned: he moves when he's back)
		for _, h in ipairs(Data.ME_HAIR) do
			if h.name == saved.hair then me.hair = h.name end
		end
		me.skin = Data.cleanRGB(saved.skin)
	end
	return me
end
local function meInfo(profile)
	local me = profile.me
	return { id = me.id, name = me.name, role = me.role, xp = me.xp, rating = me.rating, skin = me.skin, hair = me.hair, club = profile.clubName }
end
-- (re)make his card in Data.BY_KEY after any change (level, position, looks)
local function refreshMe(profile)
	local e = Data.registerMe(meInfo(profile))
	profile.meKey = e.key
	return e
end
-- seconds until you can change position again (free until his first match)
local function meWait(profile)
	local me = profile.me
	if not me.picked or me.matches == 0 then return 0 end
	return math.max(0, me.changedAt + Data.ME_ROLE_WAIT - os.time())
end
local function waitText(seconds)
	if seconds >= 86400 then
		local d = math.ceil(seconds / 86400)
		return d .. (d == 1 and " day" or " days")
	elseif seconds >= 3600 then
		local h = math.ceil(seconds / 3600)
		return h .. (h == 1 and " hour" or " hours")
	end
	local m = math.max(1, math.ceil(seconds / 60))
	return m .. (m == 1 and " minute" or " minutes")
end
-- what the screen needs to draw him (it builds the same card with Data.meEntry)
local function meState(profile)
	local info = meInfo(profile)
	info.picked, info.always, info.matches = profile.me.picked, profile.me.always, profile.me.matches
	info.changeIn = meWait(profile)
	return info
end
-- Put him into a team (slots in formation order): a slot of his own role if there is one,
-- else his line, else any outfield slot (a keeper only goes in goal), in place of the
-- weakest man there. Returns the name of the man he replaced, or nil.
local function putMeIn(profile, slots, formation)
	local me = profile.meKey and Data.BY_KEY[profile.meKey]
	local shape = Data.parseFormation(formation)
	if not me or not shape or table.find(slots, me.key) then return nil end
	if injured(profile, me.key) then return nil end -- (21 Dec) not while he's hurt or banned
	local role = Data.roleOf(me.player)
	local best, bestScore
	for i, key in ipairs(slots) do
		local slotRole = Data.roleFor(shape, i)
		-- his own position, then the one next to it (only 10% worse), then his line, then anywhere
		local tier = slotRole == role and 0 or Data.roleFit(role, slotRole) >= Data.NEIGHBOUR_ROLE and 1
			or Data.ROLE_LINE[slotRole] == Data.ROLE_LINE[role] and 2 or 3
		local e = Data.BY_KEY[key]
		if tier < 3 or (role ~= "GK" and slotRole ~= "GK") then
			local score = tier * 1000 + (e and levelled(profile, key, e.player).ovr or -1) -- an empty slot first
			if not bestScore or score < bestScore then best, bestScore = i, score end
		end
	end
	if not best then return nil end
	local out = Data.BY_KEY[slots[best]]
	slots[best] = me.key
	return out and out.player.name or nil
end

-- Best team for a formation from everyone you own (fit players only)
local function autoTeam(profile, formation, style)
	local entries = ownedEntries(profile)
	local byPlayer = {}
	local players = {}
	local best={}
	for _,e in ipairs(entries) do
		local name=e.player.name
		if not injured(profile, e.key) and (not best[name] or levelled(profile, best[name].key, best[name].player).ovr<levelled(profile, e.key, e.player).ovr) then best[name]=e end
	end
	-- (21 Dec) fewer than 11 fit men (a wee squad with bans and knocks): fill up with hurt or banned ones rather
	-- than saving a team of 9 with nobody in goal; kick-off still swaps them for anyone fit who turns up
	local fit = 0
	for _ in pairs(best) do fit += 1 end
	if fit < 11 then
		for _,e in ipairs(entries) do
			local name=e.player.name
			if not best[name] then best[name]=e fit += 1 end
		end
	end
	recover(profile)
	for _, e in pairs(best) do
		-- a tired man counts for less, so Auto Pick rests him (a levelled-up man counts a bit more)
		local proxy = setmetatable({ ovr = levelled(profile, e.key, e.player).ovr * Engine.fitFactor(fitnessOf(profile, e.key)) }, { __index = e.player })
		byPlayer[proxy] = e.key
		table.insert(players, proxy)
	end
	table.sort(players, function(a, b) return a.name < b.name end) -- same squad, same pick
	formation = Data.parseFormation(formation) and formation or "4-4-2"
	local xi = Engine.pickXI(players, formation)
	-- pickXI returns the team in slot order: GK, defence, midfield, attack
	local slots = {}
	for _, x in ipairs(xi) do
		table.insert(slots, byPlayer[x.player])
	end
	if profile.me and profile.me.always and #slots == 11 then
		putMeIn(profile, slots, formation) -- "always pick me" (YOUR PLAYER screen)
	end
	-- job 4f: he's in, but not in a slot of his own position although the formation has one
	-- (pickXI gave that slot to a better man of the same position and put him in a gap): move him
	-- into it in place of the weakest man there, and give his old slot to whoever fits it best
	-- (the man he moved out, or someone not playing)
	local meAt = profile.meKey and #slots == 11 and table.find(slots, profile.meKey)
	local shape = Data.parseFormation(formation)
	if meAt and shape and Data.BY_KEY[profile.meKey] then
		local meRole = Data.roleOf(Data.BY_KEY[profile.meKey].player)
		local oldRole = Data.roleFor(shape, meAt)
		local target, low
		if oldRole ~= meRole then
			for i, key in ipairs(slots) do
				local e = Data.BY_KEY[key]
				if Data.roleFor(shape, i) == meRole and e then
					local ovr = levelled(profile, key, e.player).ovr
					if not low or ovr < low then target, low = i, ovr end
				end
			end
		end
		if target then
			local was = slots[target]
			slots[target] = profile.meKey
			local playing = {}
			for _, k in ipairs(slots) do
				local e = Data.BY_KEY[k]
				if e then playing[e.player.name] = true end
			end
			local best, bestScore
			for _, proxy in ipairs(players) do
				local key = byPlayer[proxy]
				if key ~= profile.meKey and not playing[proxy.name] then
					local score = proxy.ovr * Data.roleFit(Data.roleOf(proxy), oldRole)
					if not bestScore or score > bestScore then best, bestScore = key, score end
				end
			end
			if best then
				slots[meAt] = best
			else
				slots[target] = was -- nobody to fill his old slot: leave the team as it was
			end
		end
	end
	return { formation = formation, slots = slots, style = Data.cleanStyle(style or (profile.team and profile.team.style)) }
end

local function validTeam(profile, team)
	if type(team) ~= "table" or type(team.slots) ~= "table" then
		return false
	end
	if type(team.formation) ~= "string" or not table.find(Data.FORMATIONS, team.formation) or #team.slots ~= 11 then
		return false
	end
	local seen = {}
	for i = 1, 11 do
		local key = team.slots[i]
		if type(key) ~= "string" or seen[key] or not owns(profile, key) then
			return false
		end
		if seen[Data.BY_KEY[key].player.name] then return false end
		seen[Data.BY_KEY[key].player.name]=true
		seen[key] = true
	end
	return true
end

-- After you pick (or change) your position: if you're in the team and a slot suits your
-- new position better, move there (the best fit off the bench takes your old place);
-- if you're not in it and "always pick me" is on, come in for the weakest man in your
-- position. Returns a short line for the screen, or nil.
local function placeMe(profile)
	local team = profile.team
	local shape = team and Data.parseFormation(team.formation)
	local me = profile.meKey and Data.BY_KEY[profile.meKey]
	if not shape or not me then return nil end
	if injured(profile, me.key) then return nil end -- banned after a red card: he keeps his place, and moves when he's back (me.toPlace, updateSuspensions)
	local role = Data.roleOf(me.player)
	local slots = table.clone(team.slots)
	local function tier(i)
		local r = Data.roleFor(shape, i)
		return r == role and 0 or Data.roleFit(role, r) >= Data.NEIGHBOUR_ROLE and 1
			or Data.ROLE_LINE[r] == Data.ROLE_LINE[role] and 2 or 3
	end
	local at = table.find(slots, me.key)
	local line
	if at then
		local bestTier = 3
		for i = 1, 11 do
			if i ~= at then bestTier = math.min(bestTier, tier(i)) end
		end
		if tier(at) <= bestTier then return nil end -- already in the right place
		slots[at] = "" -- move out, then in where he fits
		putMeIn(profile, slots, team.formation)
		-- fill his old place with the best fit who isn't playing
		local playing = {}
		for _, k in ipairs(slots) do
			local e = Data.BY_KEY[k]
			if e then playing[e.player.name] = true end
		end
		local oldRole = Data.roleFor(shape, at)
		local best, bestScore
		for _, e in ipairs(ownedEntries(profile)) do
			if not playing[e.player.name] and not injured(profile, e.key) then
				local score = levelled(profile, e.key, e.player).ovr * Data.roleFit(Data.roleOf(e.player), oldRole)
				if not bestScore or score > bestScore then best, bestScore = e, score end
			end
		end
		if not best then return nil end
		slots[at] = best.key
		line = string.format("You moved to %s. %s plays %s.", Data.roleFor(shape, table.find(slots, me.key)), best.player.name, oldRole)
	elseif profile.me.always then
		local out = putMeIn(profile, slots, team.formation)
		if not out then return nil end
		line = string.format("You're in the team at %s, in for %s.", Data.roleFor(shape, table.find(slots, me.key)), out)
	else
		return nil
	end
	if not validTeam(profile, { formation = team.formation, slots = slots }) then return nil end
	team.slots = slots
	return line
end

-- The team that takes the field. Injured men in the saved team are
-- covered by the best fit player left on the bench (the saved team
-- isn't changed, so he walks back in when he's fit).
local function myTeamForMatch(profile)
	recover(profile)
	local shape = Data.parseFormation(profile.team.formation)
	local lineup, squad, cover = {}, {}, {}
	local inTeam = {}
	for _, key in ipairs(profile.team.slots) do
		inTeam[Data.BY_KEY[key].player.name] = true
	end
	local bench = {}
	for _, e in ipairs(ownedEntries(profile)) do
		if not inTeam[e.player.name] and not injured(profile, e.key) then
			table.insert(bench, e)
		end
	end
	for i, key in ipairs(profile.team.slots) do
		local role = Data.roleFor(shape, i)
		if injured(profile, key) then
			local best, bestScore
			for n, e in ipairs(bench) do
				local score = levelled(profile, e.key, e.player).ovr * Data.roleFit(Data.roleOf(e.player), role) * Engine.fitFactor(fitnessOf(profile, e.key))
				if not bestScore or score > bestScore then
					best, bestScore = n, score
				end
			end
			if best then
				local sub = table.remove(bench, best)
				table.insert(cover, string.format("%s is %s, so %s plays %s.", Data.BY_KEY[key].player.name,
					suspended(profile, key) and "suspended" or "injured", sub.player.name, role))
				key = sub.key
			end
		end
		local p = levelled(profile, key, Data.BY_KEY[key].player) -- his level's boost counts in the match
		table.insert(lineup, { player = p, line = Data.lineFor(shape, i), role = role, key = key, fitness = fitnessOf(profile, key) })
		table.insert(squad, p)
	end
	return { name = profile.clubName, formation = profile.team.formation, style = Data.cleanStyle(profile.team.style),
		kit=Data.strip(profile.style,"home"), awayKit=Data.strip(profile.style,"away"), keeperKit=Data.strip(profile.style,"keeper"), crest=profile.style, shirtNumbers=profile.shirtNumbers, squad = squad, lineup = lineup, cover = cover }
end

-- After a match: injured men count down a match, and anyone new
-- who got hurt (side is "home" or "away") is out for a match or two.
local function updateInjuries(profile, r, side)
	profile.injuries = profile.injuries or {}
	for key, left in pairs(profile.injuries) do
		profile.injuries[key] = left > 1 and left - 1 or nil
	end
	local news = {}
	for _, hurt in ipairs(r.injuries or {}) do
		if hurt.side == side and hurt.key and Data.BY_KEY[hurt.key] and not Data.BY_KEY[hurt.key].starter then
			local out = math.random(INJURY_MATCHES_MIN, INJURY_MATCHES_MAX)
			profile.injuries[hurt.key] = out
			table.insert(news, string.format("%s is injured and will miss %d match%s.", hurt.name, out, out == 1 and "" or "es"))
		elseif hurt.side == side and hurt.key then
			-- your starting lads are tough: just a knock, back for the next game
			table.insert(news, string.format("%s took a knock but he'll be fine for the next game.", hurt.name))
		end
	end
	profile.dirty = true
	return news
end

-- After a match: banned men count down one of your matches, and anyone of yours sent off
-- (side is "home" or "away") misses the next RED_CARD_BAN. Your player-manager too.
local function updateSuspensions(profile, r, side)
	profile.suspended = profile.suspended or {}
	for key, left in pairs(profile.suspended) do
		profile.suspended[key] = left > 1 and left - 1 or nil
	end
	local news = {}
	for _, c in ipairs(r.cards or {}) do
		if c.side == side and c.card == "red" and c.key and Data.BY_KEY[c.key] then
			profile.suspended[c.key] = RED_CARD_BAN
			table.insert(news, string.format("%s was sent off and is suspended for your next %d matches.", c.name, RED_CARD_BAN))
		end
	end
	-- YOUR PLAYER changed position while he was banned: his ban's done, so now he moves
	local me = profile.me
	if me and me.toPlace and not injured(profile, profile.meKey) then
		me.toPlace = nil
		local line = placeMe(profile)
		if line then table.insert(news, "You're back. " .. line) end
	end
	profile.dirty = true
	return news
end

-- After a match: everyone who played for you (side is "home" or "away") earns XP for his
-- sticker, by minutes on the pitch, plus a bit for his goals and for a win. Only playing
-- earns it. Returns one short line if anyone went up a level (e.g. "X is now LV 2!").
function fillSeats.whoPlayed(r, side) -- the keys of everyone who got on (a field: StickerServer is near Luau's local limit)
	local keys = {}
	for _, x in ipairs(r.played and r.played[side] or {}) do
		if x.key and Data.BY_KEY[x.key] and (tonumber(x.minutes) or 0) > 0 then table.insert(keys, x.key) end
	end
	return keys
end
-- A PLAYER'S OWN CELEBRATION (Mark, 25 Dec: "unlocked by each player's own goals (say 10) and only his to use"): when he has
-- `goals` for your club (profile.hall.goals: season, cups and challenges, not friendlies) you pick any of the moves for him,
-- unlocked for the team or not. It's his alone, and he does it instead of the team one. Kept in profile.celebs.his[sticker key].
local ownCeleb = { goals = 10, trail = 50 }
function ownCeleb.count(p, key)
	return p.hall and p.hall.goals and p.hall.goals[key] or 0
end
-- everyone who has one, as long as he's still yours: { [sticker key] = move key }
function ownCeleb.list(p)
	local out = {}
	for key, move in pairs(p.celebs.his or {}) do
		if owns(p, key) and ownCeleb.count(p, key) >= ownCeleb.goals then out[key] = move end
	end
	return out
end
-- A TOP SCORER'S TRAIL (Mark, 27 Dec): everyone of yours with `trail` goals for the club has a thin red line behind his boots when he attacks
-- (MatchDay.TRAIL). Earned, never sold, and nothing new to save. { [player's name] = true }, or nil if there's nobody yet
function ownCeleb.hot(p)
	local out
	for key, n in pairs(p.hall and p.hall.goals or {}) do
		local e = Data.BY_KEY[key]
		if e and (tonumber(n) or 0) >= ownCeleb.trail and owns(p, key) then
			out = out or {}
			out[e.player.name] = true
		end
	end
	return out
end
-- the same lad on a new card: his celebration comes with him
function ownCeleb.move(p, from, to)
	local his = p.celebs and p.celebs.his
	if his and his[from] and from ~= to then
		his[to] = his[to] or his[from]
		his[from] = nil
	end
end
-- { key = sticker, move = celebration or false (back to the team's) } -> done?, what to say
function ownCeleb.pick(p, value)
	local key = type(value) == "table" and value.key
	local move = type(value) == "table" and value.move
	local e = type(key) == "string" and Data.BY_KEY[key]
	if not e or not owns(p, key) then return false, "He isn't one of your players." end
	local name = e.player.name
	local got = ownCeleb.count(p, key)
	if got < ownCeleb.goals then
		return false, string.format("%s has %d of the %d goals he needs.", name, got, ownCeleb.goals)
	end
	p.celebs.his = p.celebs.his or {}
	if move == false then
		p.celebs.his[key] = nil
		p.dirty = true
		return true, name .. " does the team's celebration again."
	end
	local mv = Celebs and type(move) == "string" and Celebs.BY_KEY[move]
	if not mv then return false, "That isn't a celebration." end
	if Celebs.FINALE and move == Celebs.FINALE.key then return false, Celebs.FINALE.name .. " belongs to the whole team." end
	for other, theirs in pairs(ownCeleb.list(p)) do
		if other ~= key and theirs == move then return false, mv.name .. " is " .. Data.BY_KEY[other].player.name .. "'s. Pick another." end
	end
	for other, theirs in pairs(p.celebs.his) do
		if theirs == move then p.celebs.his[other] = nil end -- (somebody you've since sold had it: it's this man's now)
	end
	p.celebs.his[key] = move
	p.dirty = true
	return true, string.format("%s is all his! %s does it every time he scores.", mv.name, name)
end
local function giveXP(profile, r, side)
	profile.xp = profile.xp or {}
	local ours = side == "away" and r.awayGoals or r.homeGoals
	local theirs = side == "away" and r.homeGoals or r.awayGoals
	local won = ours > theirs or r.pens ~= nil and r.pens.won == side -- (a cup tie on penalties)
	local goals = {} -- player name -> goals he scored for us
	for _, ev in ipairs(r.events or {}) do
		if ev.kind == "goal" and ev.side == side and ev.who then
			goals[ev.who] = (goals[ev.who] or 0) + 1
		end
	end
	-- HALL OF FAME: career goals per player (by key), clean sheets, the best XI ever; then send the boards
	if HALL then
		local byKey = {}
		for _, x in ipairs(r.played and r.played[side] or {}) do
			local e = x.key and Data.BY_KEY[x.key]
			if e and goals[e.player.name] then byKey[x.key] = goals[e.player.name] end
		end
		local okRating, rating = pcall(function() return strength(myTeamForMatch(profile).lineup) end)
		-- (the other one left: the goals really scored, and no clean sheet for it)
		HALL.record(profile, byKey, r.forfeit and math.max(1, theirs) or theirs, okRating and rating or nil, r.scored and r.scored[side] or ours, won)
		profile.ownCelebNews = {}
		for key, n in pairs(byKey) do
			local now = profile.hall.goals[key]
			if now >= ownCeleb.goals and now - n < ownCeleb.goals and Data.BY_KEY[key] then table.insert(profile.ownCelebNews, Data.BY_KEY[key].player.name) end
		end
		HALL.credit(profile, "apps", fillSeats.whoPlayed(r, side)) -- PLAYER CAREERS
		if profile.userId then task.spawn(HALL.submit, profile.userId, profile, Data) end
	end
	local news = {}
	-- Man of the Match: if he's yours, +MOTM_XP and one more on his count (profile.motm)
	local motm = r.motm and r.motm.side == side and r.motm.key and Data.BY_KEY[r.motm.key] and r.motm or nil
	if motm and Data.BY_KEY[motm.key].me and motm.key ~= profile.meKey then
		motm = nil -- someone else's player-manager card: not ours to reward
	end
	local motmLine
	if motm then
		profile.motm = profile.motm or {}
		profile.motm[motm.key] = (profile.motm[motm.key] or 0) + 1
		motmLine = string.format("Man of the Match: %s! +%d XP", motm.name, MOTM_XP)
	end
	for _, x in ipairs(r.played and r.played[side] or {}) do
		local e = x.key and Data.BY_KEY[x.key]
		local minutes = math.clamp(tonumber(x.minutes) or 0, 0, 90)
		local gain = e and Data.XP_PER_MATCH * minutes / 90 + Data.XP_PER_GOAL * (goals[e.player.name] or 0)
			+ (won and Data.XP_FOR_A_WIN or 0) + (motm and x.key == motm.key and MOTM_XP or 0)
		if e and e.me then
			-- you: your own long ladder (only your own card, on your own profile)
			if minutes > 0 and x.key == profile.meKey and profile.me then
				local me = profile.me
				local before = Data.meLevelOf(me.xp)
				me.xp = math.min(Data.ME_XP_LEVELS[Data.ME_MAX_LEVEL], math.floor(me.xp + gain + 0.5))
				me.matches += 1
				-- he grows quietly, in step with the other ten of your team
				local mates = {}
				for _, k in ipairs(profile.team and profile.team.slots or {}) do
					local mate = k ~= x.key and Data.BY_KEY[k]
					if mate then table.insert(mates, levelled(profile, k, mate.player).ovr) end
				end
				me.rating = Data.meGrow(me.rating, Data.meLevelOf(me.xp), mates)
				local after = refreshMe(profile).level
				if after > before then
					table.insert(news, { name = e.player.name, level = after })
				end
			end
		elseif e and minutes > 0 then
			local before = levelOf(profile, x.key)
			local xp = math.floor((profile.xp[x.key] or 0) + gain + 0.5)
			profile.xp[x.key] = math.min(Data.XP_LEVELS[Data.MAX_LEVEL], xp) -- no need to count past the top level
			local after = levelOf(profile, x.key)
			if after > before then
				table.insert(news, { name = e.player.name, level = after })
			end
			-- a YOUNG PROSPECT grows: his XP has earned the next card (same lad, XP comes with him)
			local stage = e.prospect and Data.prospectStage(profile.xp[x.key])
			-- only if you still own him (21 Dec: swapping him away mid-match then growing him made a free copy)
			local owned = profile.collection[x.key]
			if stage and stage > e.prospect.stage and owned and owned.count > 0 then
				local grown = Data.BY_KEY[Data.prospectKey(e.prospect.seed, stage)]
				local rec = profile.collection[grown.key] or { count = 0, shiny = 0 }
				rec.count += 1
				profile.collection[grown.key] = rec
				local old = profile.collection[x.key] -- the same lad: his younger card goes
				if old then old.count -= 1 if old.count <= 0 then profile.collection[x.key] = nil end end
				for i, k in ipairs(profile.team.slots) do if k == x.key then profile.team.slots[i] = grown.key end end
				profile.xp[grown.key] = math.max(profile.xp[grown.key] or 0, profile.xp[x.key])
				profile.xp[x.key] = nil
				-- so does all the rest kept by his card (21 Dec: a banned or hurt lad got away with it by growing, and he
				-- lost his shirt number and his goals in the Hall of Fame). Not if you still own another of the younger card.
				if not profile.collection[x.key] then
					for _, kept in ipairs({ profile.suspended, profile.injuries, profile.shirtNumbers, profile.fitness }) do
						if kept[x.key] ~= nil then kept[grown.key], kept[x.key] = kept[x.key], nil end
					end
					local motms = profile.motm or {}
					if motms[x.key] then motms[grown.key], motms[x.key] = (motms[grown.key] or 0) + motms[x.key], nil end
					if HALL then HALL.move(profile, x.key, grown.key) ownCeleb.move(profile, x.key, grown.key) end -- his career: games, goals, trophies
				end
				table.insert(news, 1, { name = e.player.name, level = after, grown = grown.player.ovr })
			end
		end
	end
	profile.dirty = true
	-- one short line, even when the whole team goes up together
	-- (the second answer is the Man of the Match line, if he's yours)
	if news[1] and news[1].grown then
		return string.format("%s has grown! Now rated %d.", news[1].name, news[1].grown), motmLine
	elseif #news == 1 then
		return string.format("%s is now LV %d!", news[1].name, news[1].level), motmLine
	elseif #news == 2 then
		return string.format("%s and %s levelled up!", news[1].name, news[2].name), motmLine
	elseif #news > 2 then
		return string.format("%s, %s and %d more levelled up!", news[1].name, news[2].name, #news - 2), motmLine
	end
	return nil, motmLine
end

-- Fill a club's whole page and you're given its gold star player.
local function checkGold(profile)
	local won = {}
	for clubName, keys in pairs(Data.CLUB_KEYS) do
		local gold = Data.gold[clubName]
		if gold and not (profile.collection[gold.key] and profile.collection[gold.key].count > 0) then
			local full = true
			for _, k in ipairs(keys) do
				local rec = profile.collection[k]
				if not rec or rec.count <= 0 then
					full = false
					break
				end
			end
			if full then
				profile.collection[gold.key] = { count = 1, shiny = 1 }
				profile.dirty = true
				table.insert(won, string.format("PAGE COMPLETE! %s's GOLD STAR %s (%d) has joined your club!", clubName, gold.player.name, gold.player.ovr))
			end
		end
	end
	return won
end

-- A trade has one immutable decision. If a server stops between the two
-- preparations, the first reconnect closes the unfinished trade as cancelled.
local function decision(id,proposed)
	return tryStore("Resolving trade",function()
		return store:UpdateAsync(id,function(existing) return existing or proposed end)
	end)
end
local function exchange(collection,give,take)
	collection[give].count=collection[give].count-1
	local rec=collection[take] or {count=0,shiny=0}
	rec.count=rec.count+1
	collection[take]=rec
end

------------------------------------------------------------
-- GOAL CELEBRATIONS (looks only: they never change a match)
------------------------------------------------------------
local function newCelebs()
	local c = { owned = {}, pick = CELEBS_START[1], goals = 0, want = nil, his = {} }
	for _, key in ipairs(CELEBS_START) do c.owned[key] = true end
	return c
end
local function celebKnown(key)
	return type(key) == "string" and #key <= 40 and (Celebs == nil or Celebs.BY_KEY[key] ~= nil)
end
-- THE GRAND FINALE (Celebrations.FINALE): yours once every one of its needs (the 36 moves) is in your SAVED
-- collection. Worked out each time, never stored, never sold, never the "next" unlock.
local function isFinale(key)
	return Celebs ~= nil and Celebs.FINALE ~= nil and key == Celebs.FINALE.key
end
local function hasFinale(owned)
	if not (Celebs and Celebs.FINALE) then return false end
	for _, key in ipairs(Celebs.FINALE.needs) do
		if owned[key] ~= true then return false end
	end
	return true
end
-- from a save: keep good keys only, the three starters always, old saves get the defaults
local function cleanCelebs(saved)
	local c = newCelebs()
	if type(saved) ~= "table" then return c end
	if type(saved.owned) == "table" then
		for key, yes in pairs(saved.owned) do
			if yes == true and celebKnown(key) and not isFinale(key) then c.owned[key] = true end
		end
	end
	if celebKnown(saved.pick) then c.pick = saved.pick end -- checked against what's owned on join
	c.goals = math.max(0, math.floor(tonumber(saved.goals) or 0))
	if celebKnown(saved.want) and not c.owned[saved.want] and not isFinale(saved.want) then c.want = saved.want end
	local n = 0
	for key, move in pairs(type(saved.his) == "table" and saved.his or {}) do
		if type(key) == "string" and #key <= 60 and celebKnown(move) and not isFinale(move) and n < 500 then
			c.his[key] = move
			n += 1
		end
	end
	return c
end
local function ownsCeleb(profile, key)
	if isFinale(key) then return profile.tester or hasFinale(profile.celebs.owned) end
	return profile.tester or profile.celebs.owned[key] == true
end
-- the next one still locked, in Celebrations.MOVES order (wanted first when asked)
local function nextCeleb(profile, preferWanted)
	if not Celebs then return nil end
	local want = profile.celebs.want
	if preferWanted and want and Celebs.BY_KEY[want] and not isFinale(want) and not profile.celebs.owned[want] then
		return Celebs.BY_KEY[want]
	end
	for _, mv in ipairs(Celebs.MOVES) do
		if not profile.celebs.owned[mv.key] then return mv end
	end
	return nil
end
local function giveCeleb(profile, mv)
	profile.celebs.owned[mv.key] = true
	if profile.celebs.want == mv.key then profile.celebs.want = nil end
	profile.dirty = true
end
-- at payout: add the goals your team scored; each GOALS_PER_CELEB unlocks the next move.
-- Returns a line for full time, or nil.
local function celebGoals(profile, goals)
	local c = profile.celebs
	goals = math.max(0, math.floor(tonumber(goals) or 0))
	if goals == 0 then return nil end
	local before = c.goals
	c.goals = before + goals
	profile.dirty = true
	local names = {}
	local hadFinale = hasFinale(c.owned)
	for _ = 1, math.floor(c.goals / GOALS_PER_CELEB) - math.floor(before / GOALS_PER_CELEB) do
		local mv = nextCeleb(profile, false)
		if not mv then break end
		giveCeleb(profile, mv)
		table.insert(names, mv.name)
	end
	if not hadFinale and hasFinale(c.owned) then
		table.insert(names, Celebs.FINALE.name .. " (you've collected them all!)")
	end
	local lines = {}
	if #names > 0 then table.insert(lines, "New celebration: " .. table.concat(names, ", ") .. "!") end
	-- (giveXP, just before this, noted anybody who got to his 10th goal)
	for _, name in ipairs(profile.ownCelebNews or {}) do
		table.insert(lines, string.format("%s has %d goals: pick his OWN celebration!", name, ownCeleb.goals))
	end
	profile.ownCelebNews = nil
	if #lines == 0 then return nil end
	return table.concat(lines, "  ")
end
-- what the screen needs: testers see everything owned
local function celebState(profile)
	local c = profile.celebs
	local owned = {}
	for key in pairs(c.owned) do owned[key] = true end
	if profile.tester and Celebs then
		for _, mv in ipairs(Celebs.MOVES) do owned[mv.key] = true end
	end
	if Celebs and Celebs.FINALE and (profile.tester or hasFinale(c.owned)) then owned[Celebs.FINALE.key] = true end
	return { owned = owned, pick = c.pick, goals = c.goals, want = c.want, every = GOALS_PER_CELEB,
		his = ownCeleb.list(profile), hisGoals = ownCeleb.goals,
		toNext = GOALS_PER_CELEB - c.goals % GOALS_PER_CELEB, free = profile.tester == true }
end

-- PLAYER MARKET: a saved transfer list is kept only for the period it was made in
local function cleanMarket(saved)
	if type(saved)~="table" or saved.period~=Data.marketPeriod() or type(saved.keys)~="table" then return nil end
	local keys={}
	for i,k in ipairs(saved.keys) do
		if not Data.marketOk(k) or i>#Data.MARKET_SLOTS then return nil end
		keys[i]=k
	end
	if #keys==0 then return nil end
	local m={period=saved.period,keys=keys,bought={},
		refreshes=math.clamp(math.floor(tonumber(saved.refreshes) or 0),0,Data.MARKET_REFRESHES)}
	if type(saved.bought)=="table" then
		for _,slot in ipairs(saved.bought) do
			if type(slot)=="number" and keys[slot] and not table.find(m.bought,slot) then table.insert(m.bought,slot) end
		end
	end
	return m
end

-- DERBY records from a save: only sensible numbers, at most 50 rivals
local function cleanDerbies(saved, lastRival)
	local function cutText(s, most) -- at most this many bytes, never half a letter: a name cut in the middle of one can't be saved at all
		if type(s) ~= "string" or not utf8.len(s) then return "?" end
		if #s <= most then return s end
		while most > 0 and s:byte(most + 1) >= 0x80 and s:byte(most + 1) < 0xC0 do most -= 1 end
		return s:sub(1, most)
	end
	local out, n = {}, 0
	if type(saved) == "table" then
		for key, d in pairs(saved) do
			if n < 50 and type(key) == "string" and key:match("^%d+$") and type(d) == "table" then
				local function count(x) return math.max(0, math.floor(tonumber(x) or 0)) end
				out[key] = { w = count(d.w), d = count(d.d), l = count(d.l), day = count(d.day), doubles = count(d.doubles),
					pw = count(d.pw), pl = count(d.pl), pday = count(d.pday), paid = count(d.paid),
					name = cutText(d.name, 40) }
				n += 1
			end
		end
	end
	return out, (type(lastRival) == "string" and out[lastRival]) and lastRival or nil
end

-- What the screens need: every record (challenge prompts) and the last rival (Club screen)
local function derbyState(profile)
	local records = {}
	for key, d in pairs(profile.derbies or {}) do
		records[key] = { w = d.w, d = d.d, l = d.l, name = d.name }
	end
	return { records = records, rival = profile.lastRival and records[profile.lastRival] or nil }
end

-- SESSION LOCK (21 Dec): every save marks the save as in use by this server; the leave-save clears it. A server
-- loading a save another server still has (a quick rejoin) waits for that server's leave-save first, so the two
-- never save over each other (that used to switch saving off for the whole new session).
local SESSION={job=tostring(game.JobId or ""),leaving={},pending=0,LOCK_SECONDS=60}
-- "1 second", "2 seconds"
function SESSION.secondsWord(n) return n==1 and "1 second" or string.format("%d seconds",n) end
-- WHERE NEW PLAYERS STOP (Mark, 29 Dec): five steps, each told to Roblox once a player, for the Funnel page of the game's own
-- Analytics (create.roblox.com). Only counts: it changes nothing in the game. profile.steps = the last one reached (saved);
-- saves from before this never start it, nor does a save that didn't load. Roblox only takes these from the published game.
SESSION.STEPS={"Joined","Opened first pack","Kicked off first match","Finished first match","Started a second match"}
function SESSION.step(player,profile,n)
	if not profile or not profile.canSave or n<=(profile.steps or #SESSION.STEPS) or not SESSION.STEPS[n] then return end
	profile.steps=n
	profile.dirty=true
	local ok,err=pcall(function() game:GetService("AnalyticsService"):LogOnboardingFunnelStepEvent(player,n,SESSION.STEPS[n]) end)
	if not ok then warn("[Steps] "..tostring(err)) end
end
-- he left in his very first match: how many seconds after kick off, and what was on his screen (Analytics > Explore,
-- "Left first match"). Nothing about who he is. "Watching": as far as the server knows; it's up to 5 minutes ahead of him.
function SESSION.leftFirst(player,profile)
	local live=profile.live
	if not profile.canSave then return end
	local p=live.m.pending
	local doing=p and (p.choice and "A choice" or p.defend and "His save" or "His shot") or "Watching"
	local ok,err=pcall(function()
		game:GetService("AnalyticsService"):LogCustomEvent(player,"Left first match",math.floor(os.clock()-(live.kickOff or os.clock())),{
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name]="Doing - "..doing,
			[Enum.AnalyticsCustomFieldKeys.CustomField02.Name]=string.format("Minute - %d",live.m.minute),
		})
	end)
	if not ok then warn("[Steps] "..tostring(err)) end
end
-- a match kicks off: the second one only counts once he's finished one
function SESSION.kickedOff(player,profile) SESSION.step(player,profile,(profile.steps or 0)>=4 and 5 or 3) end
local function loadProfile(player)
	local profile = {
		season=Season.new(),style=Data.style(),shirtNumbers={},
		packs = STARTING_PACKS,
		steps = 0, -- WHERE NEW PLAYERS STOP: the last of SESSION.STEPS reached
		welcomePacks = WELCOME_PACKS, -- free packs still to come, one after each of a new player's first matches
		legendPacks = 0, -- legendary packs bought with coins, not opened yet
		silverPacks = 0, -- silver packs bought with coins, not opened yet
		goldPacks = 0, -- gold packs bought with coins, not opened yet
		classicPacks = 0, -- CLASSIC packs (all-time greats, 21 Dec) bought with coins, not opened yet
		playSeconds = 0,
		collection = {},
		coins = STARTING_COINS,
		record = { played = 0, won = 0, drawn = 0, lost = 0 },
		team = nil,
		history = {}, -- recent results, newest first
		streak = { day = 0, count = 0 }, -- login streak: last day claimed, days in a row
		injuries = {}, -- sticker key -> matches still to miss
		suspended = {}, -- sticker key -> matches still banned (red card)
		motm = {}, -- sticker key -> Man of the Match awards
		fitness = {}, -- sticker key -> fitness 0 to 100 (only tired players are listed)
		fitnessTime = os.time(),
		xp = {}, -- sticker key -> experience from matches played (missing = 0, LV 1)
		ground = { stands = 0, lights = 0, screen = 0, shop = 0 },
		clubName = player.DisplayName .. " FC", -- display names are already filtered by Roblox
		lastMatch = -math.huge,
		canSave = false, -- only save if we loaded properly, so a failed load never wipes a save
		dirty = false,
		-- shop: receipts already handed over (so Roblox's retries never give twice), whether
		-- this player has ever paid Robux, and what Roblox's rules allow where they live
		receipts = {},
		paid = false,
		passes = {},
		randomOk = false,
		tradeOk = false,
		wearKit = true, -- wear your home kit on your avatar (Club Studio's WEAR KIT button)
		matchView = "3d", -- the match screen's view: "3d" (standard) or "flat" (2D LITE, low power)
		tutorialDone = false, -- seen (or skipped) the HOW TO PLAY tour; anyone who has played a match counts as done
		clubCreated = false, -- CREATE YOUR CLUB wizard finished (or skipped); old saves with matches or a rename count as done
		clubStep = 1, -- the wizard step reached (1-5), so leaving half way starts there next time
		celebs = newCelebs(), -- goal celebrations: owned, pick, goals scored for you, want (to buy)
		tester = isTester(player), -- testers own every celebration (not saved)
		trophies = { serverCups = 0, championsLeagues = 0 }, -- won in competitions (Club screen)
		cl = Comp and Comp.cleanCL(nil) or nil, -- Champions League: this week's points, matches counted today
		me = newMe(player), -- your own player-manager card (old saves get a new one)
		derbies = {}, -- DERBY record v each player: [tostring(UserId)] = { w, d, l, name, day, doubles }
		lastRival = nil, -- tostring(UserId) of the last derby opponent (Club screen)
		solo = FAIR_PAY.solo(nil), -- shootouts against the computer
		cross = FAIR_PAY.cross(nil), -- the crossbar challenge
		mute = nil, -- true = SOUND OFF (EXTRAS)
		achievements = {}, -- ACHIEVEMENTS: id -> unix time earned
		stats = Ach and Ach.cleanStats(nil) or {}, -- counters for achievements (goals, clean sheets, streaks...)
		userId = player.UserId, -- daily missions are picked by user id and day (not saved)
		hall = HALL and HALL.clean(nil) or nil, -- HALL OF FAME counts (career goals per player, clean sheets, best XI)
		missions = nil, -- DAILY MISSIONS: today's { day, list, progress, done, bonus, form } (made on join / a new day)
		market = nil, -- PLAYER MARKET: this period's transfer list { period, refreshes, keys, bought } (made when first looked at)
		f2f = nil, -- FACE-TO-FACE TRADING: { held (escrow), log, blocks, off } (TradeServer cleans it on join)
	}
	refreshMe(profile)
	if store then
		local waitUntil = os.clock() + 30
		while SESSION.leaving[player.UserId] and os.clock() < waitUntil do task.wait(0.25) end -- left and back on this server
		local ok, saved
		for _ = 1, 13 do
			ok, saved = tryStore("Loading " .. player.Name, function()
				return store:GetAsync(saveKey(player))
			end)
			local lock = ok and type(saved) == "table" and type(saved.lock) == "table" and saved.lock or nil
			local busy = lock and tostring(lock.job) ~= SESSION.job and os.time() - (tonumber(lock.t) or 0) < SESSION.LOCK_SECONDS
			if not busy or not player.Parent then break end
			task.wait(5) -- another server is still saving this player (a quick rejoin): give it a moment
		end
		if ok and type(saved)=="table" and saved.pendingTrade then
			local tx=saved.pendingTrade
			local resolved,outcome=decision(tx.id,"cancel")
			if not resolved then
				ok=false
			elseif outcome=="commit" then
				saved.collection=cleanCollection(saved.collection)
				exchange(saved.collection,tx.give,tx.take)
			end
		end
		if ok then
			profile.canSave = true
			if type(saved) == "table" then
				profile.revision=saved.revision
				-- A completed trail survives a rejoin until UTC midnight, even before the choice.
				profile.stampReady=tonumber(saved.stampReady)
				profile.stampPaid=tonumber(saved.stampPaid)
				if HALL then profile.hall = HALL.clean(saved.hall) end
				profile.me=cleanMe(saved.me,player)
				refreshMe(profile) -- before the team is checked, so a team with you in it is kept
				profile.packs = math.max(0, math.floor(tonumber(saved.packs) or STARTING_PACKS))
				profile.steps = math.clamp(math.floor(tonumber(saved.steps) or #SESSION.STEPS), 0, #SESSION.STEPS) -- (older saves aren't new players)
				profile.welcomePacks = math.clamp(math.floor(tonumber(saved.welcomePacks) or 0), 0, WELCOME_PACKS) -- (older saves had all 3 at the start)
				profile.legendPacks = math.max(0, math.floor(tonumber(saved.legendPacks) or 0))
				profile.silverPacks = math.max(0, math.floor(tonumber(saved.silverPacks) or 0))
				profile.goldPacks = math.max(0, math.floor(tonumber(saved.goldPacks) or 0))
				profile.classicPacks = math.max(0, math.floor(tonumber(saved.classicPacks) or 0))
				profile.playSeconds = math.max(0, math.floor(tonumber(saved.playSeconds) or 0))
				profile.collection = cleanCollection(saved.collection)
				profile.style=Data.style(saved.style)
				if type(saved.nameText)=="string" and cleanName(saved.nameText) then profile.nameText=saved.nameText end
				if type(saved.badgeTyped)=="string" and Data.badgeWords(saved.badgeTyped) then profile.badgeTyped=saved.badgeTyped end
				if type(saved.groundText)=="string" and cleanName(saved.groundText) then profile.groundText=saved.groundText end
				if type(saved.receipts)=="table" then
					for _,id in ipairs(saved.receipts) do
						if type(id)=="string" and #profile.receipts<50 then table.insert(profile.receipts,id) end
					end
				end
				profile.paid=saved.paid==true
				profile.wearKit=saved.wearKit~=false
				profile.matchView=saved.matchView=="flat" and "flat" or "3d"
				profile.scouted=type(saved.scouted)=="string" and #saved.scouted<200 and saved.scouted or nil -- SCOUT: the fixture you've paid to scout
				profile.tutorialDone=saved.tutorialDone==true
				profile.derbies,profile.lastRival=cleanDerbies(saved.derbies,saved.lastRival)
				profile.solo=FAIR_PAY.solo(saved.solo)
				profile.cross=FAIR_PAY.cross(saved.cross)
				profile.mute=saved.mute==true or nil
				profile.leftNews=type(saved.leftNews)=="string" and #saved.leftNews<200 and saved.leftNews or nil
				profile.market=cleanMarket(saved.market) -- nil (a fresh list) if it's from an older period or bad
				if type(saved.f2f)=="table" then profile.f2f=saved.f2f end -- trading: held cards are given back on join (TradeServer)
				profile.celebs=cleanCelebs(saved.celebs)
				if type(saved.looks)=="table" then profile.looks=saved.looks end -- LOOKS SHOP (LooksServer tidies it)
				if Missions then
					-- today's set kept (cleaned); another day's or a bad one = a new set (made after the team is checked)
					profile.missions=type(saved.missions)=="table" and Missions.clean(saved.missions,player.UserId,Missions.dayOf(os.time()),nil) or nil
				elseif type(saved.missions)=="table" then
					profile.missions=saved.missions -- no module: keep them as they are
				end
				if Ach then
					profile.achievements=Ach.clean(saved.achievements)
					profile.stats=Ach.cleanStats(saved.stats)
					profile.achRetro=type(saved.achievements)~="table" -- first join since achievements came in
				elseif type(saved.achievements)=="table" then
					profile.achievements,profile.stats=saved.achievements,saved.stats -- no module: keep them as they are
				end
				if type(saved.trophies)=="table" then
					for k in pairs(profile.trophies) do
						profile.trophies[k]=math.max(0,math.floor(tonumber(saved.trophies[k]) or 0))
					end
				end
				-- no Competitions module: keep the saved points as they are
				if Comp then profile.cl=Comp.cleanCL(saved.cl) elseif type(saved.cl)=="table" then profile.cl=saved.cl end
				profile.season=Season.clean(saved.season) -- old 5-round seasons carry on into home and away (Season.clean)
				profile.coins = math.max(0, math.floor(tonumber(saved.coins) or STARTING_COINS))
				if type(saved.record) == "table" then
					for k in pairs(profile.record) do
						profile.record[k] = math.max(0, math.floor(tonumber(saved.record[k]) or 0))
					end
				end
				-- CREATE YOUR CLUB: saves from before the wizard count as done if they've played or renamed
				if saved.clubCreated ~= nil then
					profile.clubCreated = saved.clubCreated == true
				else
					profile.clubCreated = profile.record.played > 0 or profile.nameText ~= nil
				end
				profile.clubStep = math.clamp(math.floor(tonumber(saved.clubStep) or 1), 1, 5)
				if type(saved.streak) == "table" then
					profile.streak.day = math.max(0, math.floor(tonumber(saved.streak.day) or 0))
					profile.streak.count = math.max(0, math.floor(tonumber(saved.streak.count) or 0))
				end
				if type(saved.history) == "table" then
					for _, h in ipairs(saved.history) do
						if type(h) == "table" and type(h.opponent) == "string" and #profile.history < 8 then
							table.insert(profile.history, {
								opponent = h.opponent,
								scored = math.max(0, math.floor(tonumber(h.scored) or 0)),
								conceded = math.max(0, math.floor(tonumber(h.conceded) or 0)),
								pens = (h.pens == "W" or h.pens == "L") and h.pens or nil,
							})
						end
					end
				end
				if type(saved.ground) == "table" then
					for _, u in ipairs(Builder.UPGRADES) do
						profile.ground[u.id] = math.clamp(math.floor(tonumber(saved.ground[u.id]) or 0), 0, u.max)
					end
				end
				if validTeam(profile, saved.team) then
					profile.team = { formation = saved.team.formation, slots = saved.team.slots, style = Data.cleanStyle(saved.team.style) }
				end
				if type(saved.fitness) == "table" then
					for key, fit in pairs(saved.fitness) do
						local n = tonumber(fit)
						if type(key) == "string" and Data.BY_KEY[key] and n and n >= 0 and n < 100 then
							profile.fitness[key] = n
						end
					end
				end
				profile.fitnessTime = tonumber(saved.fitnessTime) or os.time()
				if type(saved.xp) == "table" then
					for key, xp in pairs(saved.xp) do
						local n = tonumber(xp)
						if type(key) == "string" and Data.BY_KEY[key] and n and n > 0 then
							profile.xp[key] = math.min(Data.XP_LEVELS[Data.MAX_LEVEL], math.floor(n))
						end
					end
				end
				-- red card bans and Man of the Match counts (your own player-manager key too)
				local function cardKey(key)
					return type(key) == "string" and (Data.BY_KEY[key] ~= nil or key == "ME|" .. tostring(player.UserId))
				end
				if type(saved.suspended) == "table" then
					for key, left in pairs(saved.suspended) do
						local n = tonumber(left)
						if cardKey(key) and n and n >= 1 then
							profile.suspended[key] = math.min(RED_CARD_BAN, math.floor(n))
						end
					end
				end
				if type(saved.motm) == "table" then
					for key, count in pairs(saved.motm) do
						local n = tonumber(count)
						if cardKey(key) and n and n >= 1 then
							profile.motm[key] = math.min(100000, math.floor(n))
						end
					end
				end
				if type(saved.injuries) == "table" then
					for key, left in pairs(saved.injuries) do
						local n = tonumber(left)
						if type(key) == "string" and Data.BY_KEY[key] and n and n >= 1 then
							profile.injuries[key] = math.min(INJURY_MATCHES_MAX, math.floor(n))
						end
					end
				end
    if type(saved.shirtNumbers)=="table" then
     local claimed={}
     local keys={}
     for key,n in pairs(saved.shirtNumbers) do
      if type(key)=="string" and Data.validShirtNumber(n) and owns(profile,key) then table.insert(keys,key) end
     end
     table.sort(keys)
     for _,key in ipairs(keys) do
      local n=saved.shirtNumbers[key]
      if not claimed[n] then profile.shirtNumbers[key],claimed[n]=n,true end
     end
    end
				print(string.format("[Stickers] Loaded %s: %d packs", player.Name, profile.packs))
			else
				print("[Stickers] New player " .. player.Name .. ", starting with " .. STARTING_PACKS .. " packs")
			end
		else
			warn("[Stickers] Couldn't load " .. player.Name .. "'s stickers, so this session won't be saved.")
		end
	end
	if type(profile.nameText) == "string" then
		profile.clubName = filterName(profile.nameText, player) or profile.clubName
	end
	-- your typed ground name (Mark 21 Dec): filtered again every join like the club name; refused = the picked name
	if type(profile.groundText) == "string" then profile.groundName = filterName(profile.groundText, player) end
	Season.setup(profile.season,Data.CLUBS,profile.clubName)
	refreshMe(profile) -- the club name may have changed
	-- your own words on the badge: filtered again every join, like the club name
	profile.style.badgeText = type(profile.badgeTyped) == "string" and filterName(profile.badgeTyped, player) or nil
	-- SEASONS THAT NEVER PAID OR MOVED ON (Mark, 24 Dec): the packs for titles already won, and a finished season goes on to the next
	local seasonNews, won = {}, nil
	for _, x in ipairs(Season.owed(profile.season)) do
		profile[x.reward.field] = (profile[x.reward.field] or 0) + 1
		profile.dirty = true
		table.insert(seasonNews, string.format("Season %d, Division %d: here's the %s you won!", x.season, x.division, x.reward.name))
		won = won and won .. " + " .. x.reward.name or x.reward.name
	end
	if Season.advance(profile.season) then
		Season.setup(profile.season, Data.CLUBS, profile.clubName)
		profile.dirty = true
		table.insert(seasonNews, profile.season.news)
	end
	if not profile.team then
		profile.team = autoTeam(profile, "4-4-2")
	end
	profile.goldNews = checkGold(profile) -- anyone who completed a page before gold stars existed
	seasonNews.won = won
	profile.seasonNews = seasonNews
	if Ach and profile.achRetro then Ach.seed(profile) end -- an old save: counters start from what it shows
	if Missions then
		Missions.ensure(profile, player.UserId) -- a new day (or a new player): a new set, with this morning's formation
		if not profile.missions.form then profile.missions.form = profile.team and profile.team.formation end
	end
	if not ownsCeleb(profile, profile.celebs.pick) then profile.celebs.pick = CELEBS_START[1] end
	return profile
end

local function uniqueId()
	return game:GetService("HttpService"):GenerateGUID(false)
end

-- Only one writer per local profile. A revision check also stops a delayed
-- save from another server overwriting a newer collection or pending trade.
local function writeProfile(player,p,pending,release)
	local revision=uniqueId()
	local ok,result=tryStore("Saving "..player.Name,function()
		return store:UpdateAsync(saveKey(player),function(old)
			if old and old.revision==revision then return old end
			if (old and old.revision)~=p.revision then return nil end
			return {
				version=3,revision=revision,pendingTrade=pending,
				lock=not release and {job=SESSION.job,t=os.time()} or nil,
				season=p.season,style=p.style,shirtNumbers=p.shirtNumbers,packs=p.packs,steps=p.steps,welcomePacks=p.welcomePacks,legendPacks=p.legendPacks,silverPacks=p.silverPacks,goldPacks=p.goldPacks,classicPacks=p.classicPacks,playSeconds=p.playSeconds,
				collection=p.collection,coins=p.coins,record=p.record,team=p.team,
				stampReady=p.stampReady,stampPaid=p.stampPaid,
				history=p.history,streak=p.streak,ground=p.ground,injuries=p.injuries,suspended=p.suspended,motm=p.motm,fitness=p.fitness,fitnessTime=p.fitnessTime,xp=p.xp,
				nameText=p.nameText,groundText=p.groundText,badgeTyped=p.badgeTyped,receipts=p.receipts,paid=p.paid,wearKit=p.wearKit,matchView=p.matchView,celebs=p.celebs,tutorialDone=p.tutorialDone,
				clubCreated=p.clubCreated,clubStep=p.clubStep,scouted=p.scouted,hall=p.hall,
				trophies=p.trophies,cl=p.cl,market=p.market,
				derbies=p.derbies,lastRival=p.lastRival,solo=p.solo,cross=p.cross,mute=p.mute,leftNews=p.leftNews,
				achievements=p.achievements,stats=p.stats,missions=p.missions,f2f=p.f2f,looks=p.looks,
				me={role=p.me.role,xp=p.me.xp,rating=p.me.rating,matches=p.me.matches,changedAt=p.me.changedAt,picked=p.me.picked,
					always=p.me.always,hair=p.me.hair,skin=p.me.skin,toPlace=p.me.toPlace},
			}
		end)
	end)
	if ok and result and result.revision==revision then
		p.revision=revision
		return true
	end
	if ok then p.canSave=false end
	return false
end

local function saveProfile(player,p,always,release)
	if release then p.released=true end
	while p.writing do task.wait(.1) end
	release=release or p.released -- (a save still on its way when he left: it goes in, but never locks his save again)
	if not p.canSave or not (p.dirty or always) then return end
	-- a button that saves straight away (shirt number, kit...): at most one such save every 10 s per player,
	-- or one player could use up the server's DataStore budget; the change stays dirty for the autosave
	if not always and p.savedAt and os.clock()-p.savedAt<10 then return true end
	p.savedAt=os.clock()
	p.writing=true
	p.dirty=false
	local saved=writeProfile(player,p,nil,release)
	if not saved then p.dirty=true end
	p.writing=false
	return saved
end

local function swap(a,p,b,q,give,take)
	local id="trade_"..uniqueId()
	p.writing,q.writing=true,true
	local prepared=writeProfile(a,p,{id=id,give=give,take=take})
		and writeProfile(b,q,{id=id,give=take,take=give})
	local resolved,outcome=true,"cancel"
	if prepared then resolved,outcome=decision(id,"commit") end
	if not resolved then
		-- Preserve both recovery markers when a write may have succeeded.
		p.canSave,q.canSave=false,false
	elseif outcome=="commit" then
		exchange(p.collection,give,take)
		exchange(q.collection,take,give)
	end
	p.dirty,q.dirty=true,true
	p.writing,q.writing=false,false
	if not resolved then return "Trade pending. Rejoin to recover your stickers." end
	return outcome=="commit" and "Trade complete." or "Swap cancelled. Neither sticker was transferred."
end

local function gateMoney(profile)
	local g = profile.ground
	return GATE_MONEY_PER_LEVEL * (g.stands + g.screen + g.shop)
end

local function upgradeList(profile)
	local list = {}
	for _, u in ipairs(Builder.UPGRADES) do
		local level = profile.ground[u.id]
		table.insert(list, {
			id = u.id,
			name = u.name,
			level = level,
			max = u.max,
			cost = u.costs[level + 1], -- nil when maxed out
			next = u.about[level + 1],
			nextCapacity=u.id=="stands" and level<u.max and Builder.capacity(level+1) or nil,
			perk = u.perk,
			earns = u.earns and FAIR_PAY.stalls(profile, u.id) or nil, -- coins a home game now, and once the next level is up
			nextEarns = u.earns and level < u.max and FAIR_PAY.stalls(profile, u.id, level + 1) or nil,
		})
	end
	return list
end

local achCtx = { Data = Data, upgrades = Builder.UPGRADES } -- what the achievements checker needs to know
-- FAIR PAY on the PLAY MATCH list: for each league club, what a 1-0 win would pay you now (playing, win
-- bonus and one goal, scaled, plus gate money), the share (%) and whether it's a GOOD MATCH for your level.
-- Only for show: the pay itself is worked out at full time from the kick-off ratings.
function FAIR_PAY.state(profile)
	local ok, mine = pcall(function() return strength(myTeamForMatch(profile).lineup) end)
	if not ok or type(mine) ~= "number" then
		return nil
	end
	local gate = gateMoney(profile)
	local clubs = {}
	for _, c in ipairs(Data.CLUBS) do
		local theirs = FAIR_PAY.ratings[c.name]
		local fair = FAIR_PAY.multiplier(mine, theirs)
		clubs[c.name] = {
			win = FAIR_PAY.coins(1, 0, fair) + gate,
			gate = FAIR_PAY.friendlyGate(mine, theirs), -- what a friendly v them pays (all a friendly pays, 21 Dec)
			pct = math.floor(fair * 100 + 0.5),
			good = theirs ~= nil and math.abs(theirs - mine) <= FAIR_PAY.goodMatch or nil,
		}
	end
	return { rating = mine, full = FAIR_PAY.coins(1, 0, 1) + gate, clubs = clubs }
end

local function stateFor(profile)
	local s=profile.season
	Season.daily(profile,nil,math.floor(os.time()/86400))
	return {
		goal=Season.goal(s,Data.CLUBS) or Season.pageGoal(Data.CLUB_KEYS,function(k) local r=profile.collection[k] return r~=nil and r.count>0 end), -- the one thing to play for (home, full time)
		style=profile.style, shirtNumbers=Data.lineupNumbers(profile.team.slots,profile.shirtNumbers), season=s,ranking=Season.ranking(s),
		league=Season.fixture(s,"league",Data.CLUBS),cup=Season.fixture(s,"cup",Data.CLUBS),
		fixtures=Season.fixtures(s,Data.CLUBS), -- the season's fixture list, next one marked (SEASON screen, PLAY NEXT FIXTURE)
		clubName = profile.clubName,
		groundName = profile.groundName, -- typed ground name (filtered); nil = Data.venue(style)
		wearKit = profile.wearKit,
		matchView = profile.matchView,
		mute = profile.mute,
		tutorialDone = profile.tutorialDone or profile.record.played > 0, -- old saves with matches played count as done
		clubCreated = profile.clubCreated or profile.record.played > 0, -- CREATE YOUR CLUB wizard done (see loadProfile)
		clubStep = profile.clubStep,
		ground = profile.ground,
		groundCapacity=Builder.capacity(profile.ground.stands),
		upgrades = upgradeList(profile),
		gateMoney = gateMoney(profile),
		packs = profile.packs,
		secondsToNext = PACK_EVERY_SECONDS - (profile.playSeconds % PACK_EVERY_SECONDS),
		collection = profile.collection,
		saving = profile.canSave,
		coins = profile.coins,
		packPrice = profile.tester and 0 or PACK_PRICE, -- testers: packs free
		legendPacks = profile.legendPacks,
		legendPrice = profile.tester and 0 or LEGEND_PACK_PRICE,
		silverPacks = profile.silverPacks,
		goldPacks = profile.goldPacks,
		classicPacks = profile.classicPacks,
		packLevel = fillSeats.packLevel(profile), -- your team's level: the MATCHDAY and SILVER odds go by it
		-- every pack level: { id = { owned, price } } (prices from Data.PACK_TIERS)
		tiers = (function()
			local out = {}
			for _, t in ipairs(Data.PACK_TIERS) do
				out[t.id] = { owned = profile[t.save] or 0, price = profile.tester and 0 or t.price }
			end
			return out
		end)(),
		record = profile.record,
		team = profile.team,
		history = profile.history,
		streak = profile.streak,
		injuries = profile.injuries,
		suspended = profile.suspended,
		motm = profile.motm,
		careers = profile.hall and { apps = profile.hall.apps, goals = profile.hall.goals, honours = profile.hall.honours } or nil,
		fitness = (function() recover(profile) return profile.fitness end)(),
		xp = profile.xp,
		sellPrices = SELL_PRICES,
		shop = {tester=profile.tester, randomOk=profile.randomOk, tradeOk=profile.tradeOk, paid=profile.paid, passes=profile.passes, canSave=profile.canSave},
		celebs = celebState(profile),
		trophies = profile.trophies,
		me = meState(profile), -- your own player-manager card
		derby = derbyState(profile), -- derby records v each player (challenge prompt, Club screen)
		achievements = Ach and Ach.state(profile, achCtx) or nil, -- earned (with dates) and progress
		missions = Missions and (function()
			Missions.ensure(profile, profile.userId) -- past midnight UTC: the new day's set
			return Missions.state(profile)
		end)() or nil, -- DAILY MISSIONS: today's three and the bonus
		fairPay = FAIR_PAY.state(profile), -- PLAY MATCH: what a win pays v each club, GOOD MATCH
		-- SCOUT (MY CLUB): the opponent report is paid for once per fixture; the scout's trip finds a prospect
		scout = { price = profile.tester and 0 or SCOUT_PRICE, seen = SCOUT_KEY(profile) ~= nil and profile.scouted == SCOUT_KEY(profile), man = SCOUT_MAN(profile),
			prospectPrice = profile.tester and 0 or PROSPECT_PRICE },
	}
end

-- ACHIEVEMENTS: earn (and pay for) everything the profile now proves. Each one pops up on the
-- player's screen; quiet = an old save's first join, so one summary card instead of a pile.
-- line: extra words for a giant killed. Returns how many were earned.
local function achieve(player, profile, quiet, line)
	if not Ach then return 0 end
	local got = Ach.check(profile, achCtx)
	if player then Ach.giveBadges(player, profile) end
	if #got == 0 then return 0 end
	local cards, coins, packs = {}, 0, 0
	for _, a in ipairs(got) do
		table.insert(cards, Ach.card(a, (a.cat == "giant") and line or nil))
		coins += a.coins or 0
		packs += a.packs or 0
	end
	if player and player.Parent then
		if quiet then
			AchievementEvent:FireClient(player, { summary = true, list = cards, coins = coins, packs = packs })
		else
			for _, c in ipairs(cards) do AchievementEvent:FireClient(player, c) end
		end
	end
	return #got
end

-- DAILY MISSIONS: tell the player about each one finished (the same pop-up queue as
-- achievements, so it waits for a match or pack opening), and keep the lines for the
-- full-time card while a match is on. got = what Missions.add / afterMatch returned.
local function missionsDone(player, profile, got)
	if not got or #got == 0 then return 0 end
	if profile.live then
		profile.live.missionNews = profile.live.missionNews or {}
		for _, x in ipairs(got) do table.insert(profile.live.missionNews, Missions.newsLine(x)) end
	end
	if player and player.Parent then
		for _, x in ipairs(got) do
			AchievementEvent:FireClient(player, { mission = true, bonus = x.bonus or nil, id = x.id, name = x.name, about = x.about,
				tier = x.tier, coins = x.coins or 0, packs = x.packs or 0 })
		end
	end
	return #got
end
local function missionStep(player, profile, id, n)
	if not Missions then return 0 end
	return missionsDone(player, profile, Missions.add(profile, player.UserId, id, n or 1))
end

-- The first time you're on each day: carry the streak on (or start again) and pay out
local function streakDay()
	return math.floor(os.time() / 86400)
end
-- The street builder is the only source of a completed lap. A post also reopens an
-- unclaimed prize. Only the choice and the day shown on the card go over ClubAction.
SESSION.stampCoins=100
function SESSION.stampVisit(player,finish)
	local p=profiles[player]
	if not p or p.released then return true end
	local day=streakDay()
	if p.stampPaid==day then
		if finish then NoticeEvent:FireClient(player,finish.." • Daily prize collected") end
		return finish~=nil
	end
	if finish and p.stampReady~=day then
		p.stampReady=day
		p.dirty=true
	end
	if p.stampReady~=day then return false end
	NoticeEvent:FireClient(player,finish or "All 8 stamps collected!",{stampDay=day,coins=SESSION.stampCoins})
	-- Never stall the prompt waiting for a write. A claim also writes both fields with the balance.
	if finish and p.canSave then
		task.defer(function()
			if profiles[player]==p and not p.released and p.stampReady==day then saveProfile(player,p,true) end
		end)
	end
	return true
end

function SESSION.claimStamp(player,p,value)
	local day=streakDay()
	if p.released or not p.canSave then
		return {message="Saving unavailable. Rejoin and visit a stamp post today."}
	end
	if p.stampPaid==day then return {message="Daily prize already collected."} end
	if type(value)~="table" or value.day~=day or p.stampReady~=day then
		return {message="Collect all 8 stamps for today's prize."}
	end
	local choice=value.choice
	if choice~="coins" and choice~="pack" then return {message="Choose coins or a pack."} end
	-- Consume the offer before the first yield. Concurrent taps cannot get both payouts.
	p.stampPaid,p.stampReady,p.dirty=day,nil,true
	local message
	if choice=="coins" then
		p.coins+=SESSION.stampCoins
		message=SESSION.stampCoins.." coins added!"
	else
		p.packs+=1
		message="1 Matchday Pack added!"
	end
	local saved=saveProfile(player,p,true)
	if profiles[player]==p and not p.released then StateChanged:FireClient(player,stateFor(p)) end
	if not saved then message=message.." Save not confirmed." end
	return {message=message,applied=true}
end

local function claimStreak(player, profile)
	local today = streakDay()
	local st = profile.streak
	if st.day == today then
		return false
	end
	st.count = (st.day == today - 1) and st.count + 1 or 1
	st.day = today
	local slot = (st.count - 1) % #STREAK_REWARDS + 1
	local reward = STREAK_REWARDS[slot]
	profile.coins += reward.coins or 0
	profile.packs += reward.packs or 0
	profile.dirty = true
	StateChanged:FireClient(player, stateFor(profile))
	StreakEvent:FireClient(player, { count = st.count, slot = slot, coins = reward.coins or 0, packs = reward.packs or 0, rewards = STREAK_REWARDS })
	return true
end

------------------------------------------------------------
-- OPENING A PACK (done here, so it can't be faked)
------------------------------------------------------------
-- kind = a pack level from Data.PACK_TIERS: "silver", "gold", "legend" (LEGENDARY: at least one
-- 4-star+, 1 in 5 shiny). Anything else opens a MATCHDAY PACK (the normal pack).
-- In-world pack opening: everyone else within PACK_SHOW_RANGE studs of the opener sees the show over his
-- head (the opener plays it from OpenPack's answer, so he isn't sent it). Looks only; returns who was sent it.
local PACK_SHOW_RANGE = 100 -- same as PackShow.RANGE
local function packShowNearby(player, tierId, cards)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return {} end
	local light = {}
	for i, c in ipairs(cards) do light[i] = { key = c.key, shiny = c.shiny, isNew = c.isNew } end
	local sent = {}
	for _, other in ipairs(Players:GetPlayers()) do
		local oc = other ~= player and other.Character
		local oroot = oc and oc:FindFirstChild("HumanoidRootPart")
		if oroot and (oroot.Position - root.Position).Magnitude <= PACK_SHOW_RANGE then
			PackShowEvent:FireClient(other, { userId = player.UserId, name = player.DisplayName, tier = tierId, cards = light })
			table.insert(sent, other)
		end
	end
	return sent
end
-- inWorld = true when the opener's screen plays it in the world (then nearby players are sent it too)
-- WHO GETS INTO YOUR TEAM (22 Dec): the best of these cards tried in your saved eleven, one at a time, each where he
-- helps most (levels and positions as strength() counts them). Changes nothing: the screen shows it, and PUT HIM IN
-- sends the new slots through SetTeam, which checks them as usual. nil = nobody gets in.
function fillSeats.packFits(profile, cards)
	local team = profile.team
	local shape = team and Data.parseFormation(team.formation)
	if not shape or #team.slots ~= 11 then return nil end
	local slots = table.clone(team.slots)
	local function worth(key, i)
		local p = levelled(profile, key, Data.BY_KEY[key].player)
		return p.ovr * Engine.positionPenalty(Engine.roleOf(p), Data.roleFor(shape, i))
	end
	local function total()
		local n = 0
		for i, k in ipairs(slots) do n += worth(k, i) end
		return n / 11
	end
	local before, ins, left = total(), {}, {}
	for _, c in ipairs(cards) do
		if not injured(profile, c.key) and not table.find(left, c.key) then table.insert(left, c.key) end
	end
	for _ = 1, #left do
		local best
		for n, key in ipairs(left) do
			local name, twin = Data.BY_KEY[key].player.name, nil
			for i, k in ipairs(slots) do if Data.BY_KEY[k].player.name == name then twin = i end end
			for i, k in ipairs(slots) do
				-- never two of the same man; never in place of you if ALWAYS PICK ME is on
				if (not twin or twin == i) and not (k == profile.meKey and profile.me and profile.me.always) then
					local gain = worth(key, i) - worth(k, i)
					if gain >= 1 and (not best or gain > best.gain) then best = { gain = gain, n = n, key = key, slot = i, out = k } end
				end
			end
		end
		if not best then break end
		table.remove(left, best.n)
		slots[best.slot] = best.key
		-- a card from this same pack that a better one has just pushed out again isn't "in"
		for n = #ins, 1, -1 do if ins[n].key == best.out then best.out, best.gain = ins[n].out, best.gain + ins[n].gain table.remove(ins, n) end end
		table.insert(ins, { key = best.key, out = best.out, role = Data.roleFor(shape, best.slot), gain = math.floor(best.gain + 0.5) })
	end
	if #ins == 0 then return nil end
	table.sort(ins, function(a, b) return a.gain > b.gain end)
	return { ins = ins, slots = slots, formation = team.formation, before = math.floor(before * 10 + 0.5) / 10, after = math.floor(total() * 10 + 0.5) / 10 }
end
-- YOUR TEAM'S LEVEL for the MATCHDAY and SILVER packs (Data.PACK_TIERS): the average of your saved eleven, with the levels
-- they've played up to. Sent as packLevel in the state, so the ODDS screen shows the same chances used here.
function fillSeats.packLevel(profile)
	local total, n = 0, 0
	for _, key in ipairs(profile.team and profile.team.slots or {}) do
		local e = Data.BY_KEY[key]
		if e then total, n = total + levelled(profile, key, e.player).ovr, n + 1 end
	end
	return n > 0 and math.floor(total / n + 0.5) or Data.PACK_START_LEVEL
end
OpenPackRemote.OnServerInvoke = function(player, kind, inWorld)
	local profile = profiles[player]
	local tier = Data.packTier(kind)
	local legend = tier.id == "legend"
	if not profile or profile.opening or (profile[tier.save] or 0) <= 0 then
		return nil
	end
	profile.opening = true
	local week = math.floor(os.time()/604800)
	profile[tier.save] -= 1
	local drawn, shinyChance = Data.tierPack(tier.id, week, CARDS_PER_PACK, fillSeats.packLevel(profile)), tier.shiny
	local cards = {}
	for _, e in ipairs(drawn) do
		local shiny = math.random() < shinyChance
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
	Season.daily(profile,"pack",math.floor(os.time()/86400))
	local gold = checkGold(profile)
	if Ach then
		local keys = {}
		for i, c in ipairs(cards) do keys[i] = c.key end
		Ach.packOpened(profile, keys)
		achieve(player, profile)
	end
	missionStep(player, profile, "open-pack")
	SESSION.step(player, profile, 2)
	profile.opening = false
	if inWorld == true then
		local ok, err = pcall(packShowNearby, player, tier.id, cards)
		if not ok then warn("[Stickers] pack show: " .. tostring(err)) end
	end
	local okFits, fits = pcall(fillSeats.packFits, profile, cards)
	if not okFits then warn("[Stickers] who gets in: " .. tostring(fits)) end
	return { cards = cards, gold = gold, legend = legend, tier = tier.id, fits = okFits and fits or nil, state = stateFor(profile) }
end

------------------------------------------------------------
-- TEAM, MATCHES AND COINS
------------------------------------------------------------
-- Pick a team. Send slots to set it by hand, or leave them out
-- to have the best team picked for that formation.
-- refill a ground's seats at most every 3 s (each refill makes or removes hundreds of fans): SetTeam, YOUR PLAYER
-- changes. Kept on fillSeats (a field, not a new local: StickerServer is near Luau's local limit). 21 Dec: meRole /
-- meAlways called it straight away, so a cheat client could spam it.
function fillSeats.later(player, profile)
	if not fillSeats[player] or profile.seatsPending then return end
	local wait = math.max(0, (profile.seatsAt or -math.huge) + 3 - os.clock())
	profile.seatsPending = true
	task.delay(wait, function()
		profile.seatsPending = nil
		profile.seatsAt = os.clock()
		if profiles[player] == profile and fillSeats[player] then
			fillSeats[player](strength(myTeamForMatch(profile).lineup))
		end
	end)
end
SetTeamRemote.OnServerInvoke = function(player, formation, slots, style)
	local profile = profiles[player]
	-- only the game's own formations (a made-up string was saved and shown to other players unfiltered)
	if not profile or type(formation) ~= "string" or not table.find(Data.FORMATIONS, formation) then
		return nil
	end
	style = Data.cleanStyle(style or profile.team.style)
	local team
	if slots == nil then
		team = autoTeam(profile, formation, style)
	else
		team = { formation = formation, slots = slots, style = style }
		if not validTeam(profile, team) then
			return nil
		end
		local copy = {}
		for i = 1, 11 do
			copy[i] = slots[i]
		end
		team.slots = copy
	end
	-- he's been moved by hand (or the shape's changed) since he picked a new position: leave him where he's been put
	if slots and profile.me and (formation ~= profile.team.formation
		or table.find(team.slots, profile.meKey) ~= table.find(profile.team.slots, profile.meKey)) then profile.me.toPlace = nil end
	profile.team = team
	-- the crowd follows the team, but at most every 3 s (each change makes or removes hundreds of fans)
	fillSeats.later(player, profile)
	profile.dirty = true
	return stateFor(profile)
end

-- HALL OF FAME (src/HallOfFame.lua, ServerScriptService or ReplicatedStorage): whole-game boards and the hall at League Arch.
-- A global like FRIENDLY_LABEL (local limit). Missing module = no hall, everything else runs.
HALL = (function()
	local ok, mod = pcall(function()
		local sss = game:GetService("ServerScriptService")
		local m = (sss and sss:FindFirstChild("HallOfFame")) or ReplicatedStorage:FindFirstChild("HallOfFame")
		return m and require(m)
	end)
	if ok and mod then mod.init({ DataStoreService = DataStoreService, Players = Players, warn = warn, now = os.time }) end
	return ok and mod or nil
end)()
FRIENDLY_LABEL = "FRIENDLY - no XP or league points, gate money only" -- a global (StickerServer is near Luau's local limit too)
-- SCOUT (Mark, 20 Dec): "make it cost coins to scout the opposite team"; the scout also finds young prospects.
-- Globals for the same reason as FRIENDLY_LABEL. SCOUT_KEY = the next fixture (season, round, opponent).
SCOUT_PRICE = 25
PROSPECT_PRICE = 75
PROSPECT_MAX = 12 -- prospects at once
SCOUT_KEY = function(profile)
	local s = profile.season
	if not s then return nil end
	local kind, name, _, f = Season.nextFixture(s, Data.CLUBS)
	return f and string.format("%s|%s%s|%s", tostring(s.number), tostring(kind), tostring(f.round), tostring(name)) or nil
end
-- the danger man your lads will mark: only once the report is paid for (Engine.mark, in kickOff)
SCOUT_MAN = function(profile)
	local key = SCOUT_KEY(profile)
	if not key or profile.scouted ~= key then return nil end
	local _, name = Season.nextFixture(profile.season, Data.CLUBS)
	for _, c in ipairs(Data.CLUBS) do
		if c.name == name then
			local e = Engine.dangerMan(Engine.pickXI(c.squad, c.formation))
			return e and e.player.name or nil
		end
	end
	return nil
end
local function findClub(name)
	for _, c in ipairs(Data.CLUBS) do
		if c.name == name then
			return c
		end
	end
	return nil
end

local broadcast
local updateGround -- defined with the grounds below

local function sheet(xi,assigned,minute)
	local keys,out={},{}
	for i,e in ipairs(xi) do keys[i]=e.key or tostring(i) end
	local numbers=Data.lineupNumbers(keys,assigned or {})
	for i, e in ipairs(xi) do
		table.insert(out, { shirtNumber=numbers[i], name = e.player.name, look=e.player.look, line = e.line, role = e.role, key = e.key,
			ovr = e.player.ovr, fit = math.floor(e.fit or 100), hurt = e.hurt or false, outOfPosition = e.outOfPosition or false,
			card = e.sentOff and "red" or e.yellow and "yellow" or nil,
			energy = minute and math.floor(100 * Engine.energy(e, minute) + 0.5) or nil })
	end
	return out
end

-- A shop pitch pattern only shows while the Pitch Patterns pass is owned
local function pitchFor(profile)
	local n=profile.style.pitch
	return (n>Data.FREE_PITCHES and not profile.passes.pitch) and 1 or n
end
local function venueFor(profile,owner,rating)
 return {levels=profile.ground,clubName=profile.clubName,ownerName=owner,
  kit=Data.strip(profile.style,"home"),seats=Data.colours[profile.style.seats],
  pitch=pitchFor(profile),venue=profile.groundName or Data.venue(profile.style,profile.clubName),crest=Badge.key(profile.style),
  record=profile.record,rating=rating}
end
-- After a match: players who played use up fitness, the rest get some back
local function useFitness(profile, r, side)
	recover(profile)
	local effort = STYLE_EFFORT[r.styles and r.styles[side]] or 1
	local played = {}
	for _, x in ipairs(r.played and r.played[side] or {}) do
		if x.key and Data.BY_KEY[x.key] then
			played[x.key] = true
			local fit = fitnessOf(profile, x.key) - FITNESS_PER_MATCH * effort * math.clamp(x.minutes, 0, 90) / 90
			profile.fitness[x.key] = math.max(0, math.floor(fit + 0.5))
		end
	end
	for key, fit in pairs(profile.fitness) do
		if not played[key] then
			fit += FITNESS_BACK_RESTING
			profile.fitness[key] = fit < 100 and fit or nil
		end
	end
	profile.dirty = true
end

-- Who could come off the bench: owned, fit, not already in the team
local function benchFor(profile, xiNames)
	local list = {}
	local seen = {}
	for _, e in ipairs(ownedEntries(profile)) do
		local name = e.player.name
		if not xiNames[name] and not injured(profile, e.key) and (not seen[name] or levelled(profile, seen[name].key, seen[name].player).ovr < levelled(profile, e.key, e.player).ovr) then
			seen[name] = e
		end
	end
	for _, e in pairs(seen) do
		table.insert(list, { key = e.key, name = e.player.name, role = Data.roleOf(e.player), ovr = levelled(profile, e.key, e.player).ovr, fit = math.floor(fitnessOf(profile, e.key)) })
	end
	table.sort(list, function(a, b) return a.ovr > b.ovr end)
	return list
end

-- What the screen needs to show a match (so far)
local function payload(profile, live, r)
	local opponent = live.opponent
	local myKit,theirKit,myKeeper,theirKeeper
	if live.visiting then
		-- a live match at another player's ground: the same four strips he sees (worked out from the home side)
		theirKit,myKit,theirKeeper,myKeeper=Data.matchStrips(opponent.crest,live.mine,true)
	else
		myKit,theirKit,myKeeper,theirKeeper=Data.matchStrips(profile.style,opponent,live.atHome)
	end
	-- LATEST SCORES: a league match's half time shows the round's other matches (half-time scores only; Season.others)
	local atHalf = live.mode == "league" and live.m.minute == 45 and not live.secondHalf and not live.m.pending
	if atHalf and not live.others then
		live.others = Season.others(profile.season, findClub, Engine.simulateMatch)
	end
	return {
		scores = atHalf and Season.scores(live.others) or nil,
		strength=strength(r.homeXI),seats=Data.colours[profile.style.seats],
		topScorers = ownCeleb.hot(profile), -- (who runs with a red trail: looks only)
		home = profile.clubName,homeKit=myKit,awayKit=theirKit,
		homeKeeperKit=myKeeper,awayKeeperKit=theirKeeper,
		homeCrest=profile.style,awayCrest=opponent.crest,
		-- a league fixture away to a computer club is shown at their ground (looks only: gate money and the rest as ever)
		stadium=live.mode=="league" and live.homeFixture==false and not opponent.isPlayer and Builder.awayGround(opponent,strength(r.awayXI))
			or live.atHome and venueFor(profile,live.ownerName,strength(live.mine.lineup)) or opponent.stadium,
		weather=live.weather,
		away = opponent.name,
		homeGoals = r.homeGoals,
		awayGoals = r.awayGoals,
		awarded = r.forfeit == "away" or nil, -- the other one left: it's your win
		minute = r.minute,
		-- a cup tie that's level: 120 minutes, then the shootout (yours first; the goals above stay as they were)
		last = r.last, extraTime = r.extra,
		cupPens = r.pens and { mine = table.clone(r.pens.home), theirs = table.clone(r.pens.away), kicks = Engine.KICKS,
			won = r.pens.won == "home" or nil, lost = r.pens.won == "away" or nil } or nil,
		halfTime = live.m.minute == 45 and not live.secondHalf and not live.m.pending,
		-- HALF-TIME COACH: zones, their next style and 1-2 tips (Engine.coach; looks only)
		coach = live.m.minute == 45 and not live.secondHalf and not live.m.pending and Engine.coach
			and Engine.coach(live.m, "home", opponent.squad ~= nil and not opponent.isPlayer) or nil,
		pendingShot = Engine.pendingShot(live.m), -- your shot, your save, or a quick choice (pendingShot.choice)
		motm = r.motm,
		interactive = live.interactive or nil, -- a normal match: coin toss and quick choices
		packAtFullTime = live.interactive and not live.visiting and (profile.welcomePacks or 0)>0 or nil,
		first = live.first or nil, -- your very first match: straight to kick off, and shorter on the screen
		lastShot = live.m.lastShot,
		events = r.events,
		notes = r.notes,
		styles = r.styles,
		subsUsed = r.subsUsed.home,
		maxSubs = Engine.MAX_SUBS,
		homeFormation = live.mine.formation,
		awayFormation = opponent.formation,
		stats = r.stats,
		attacks = r.attacks,
		efforts = r.efforts,
		homeXI = sheet(r.homeXI,live.mine.shirtNumbers,live.m.minute),
		awayXI = sheet(r.awayXI,opponent.shirtNumbers),
		contest = live.contest, -- which competition and round (Season.contest): on the match screen from start to finish
		matchLabel = live.matchLabel, -- "FRIENDLY - doesn't count for the league" or the fixture (PlayMatch)
		friendly = live.friendly or nil,
	}
end

-- Kick off and play the first half. opponent is a club, or another player's team.
-- atHome: gate money from your ground is paid at full time.
-- interactive: some of your chances stop the match so you can take the shot yourself
-- a new player's very first match: a shot straight from kick off, a save, a shot near the end, and nothing else to answer
-- (docs/FIRST-MATCH-PLAN.md; MatchEngine STOPS.moment). About a minute on the screen.
FAIR_PAY.first = { { 2, "shot" }, { 32, "save" }, { 74, "shot" } }
FAIR_PAY.firstPlayed = 20 -- seconds before it counts as played, not skipped (FAIR_PAY.played is for a whole match)
local function kickOff(player, profile, opponent, atHome, mode, interactive)
	profile.lastMatch = os.clock()
	local mine = myTeamForMatch(profile)
	if isTester(player) then
		mine.edge = TESTER_EDGE
	end
	-- whose ground: the host gets a wee lift (MatchEngine HOST). An away day in the league is theirs; challenges and ties are nobody's
	local awayDay = mode == "league" and select(2, Season.fixture(profile.season, "league", Data.CLUBS)) == false
	local m = Engine.startMatch(mine, opponent, awayDay and "away" or atHome and "home" or nil)
	m.knockout = mode == "cup" or nil -- an FCG Cup tie: extra time and penalties if it's level (MatchEngine CUP)
	if interactive then
		m.youShoot = "home"
		m.shotsLeft = Engine.YOUR_SHOTS
		m.youSave = "home"
		m.savesLeft = Engine.YOUR_SAVES
		m.youChoose = "home" -- quick choices: free kicks, corners, counters...
		m.choicesLeft = Engine.CHOICES
	end
	local first = interactive == true and profile.record.played == 0
	if first then m.shotsLeft, m.savesLeft, m.choicesLeft, m.moments = 0, 0, 0, table.clone(FAIR_PAY.first) end
	for i, line in ipairs(mine.cover) do
		table.insert(m.notes, i, line)
	end
	-- SCOUTED: this very fixture's report is paid for, so their danger man is marked (league and cup fixtures only)
	if mode and profile.season and profile.scouted and profile.scouted == SCOUT_KEY(profile) then
		local kind, name = Season.nextFixture(profile.season, Data.CLUBS)
		if kind == mode and name == opponent.name and not opponent.isPlayer then
			local man, marker = Engine.mark(m, "home")
			if man then table.insert(m.notes, 1, string.format("SCOUTED! %s is marking their danger man, %s.", marker, man)) end
		end
	end
	if atHome and not awayDay and type(profile.standLine) == "string" then table.insert(m.notes, 1, profile.standLine) end -- NAME A STAND (it says "Kick off at your ground")
	local ratings = { home = strength(m.sides[1].xi), away = strength(m.sides[2].xi) } -- for GIANT KILLER, at kick-off
	Engine.playTo(m, MATCH_STEP)
	local live = { m = m, ratings = ratings, mine = mine, opponent = opponent, atHome = atHome, mode = mode, started = os.clock(), ownerName = player.DisplayName, interactive = interactive,
		weather = "SUN" } -- Mark: no weather (no rain, snow or night in matches)
	live.interactive = interactive == true
	live.kickOff = live.started -- (started is set again at every step; this isn't: FAIR_PAY.played)
	live.first = first
	-- FAIR PAY: only a normal match (no Season fixture) against a league club
	live.fair = not mode and not opponent.isPlayer and FAIR_PAY.ratings[opponent.name] ~= nil and findClub(opponent.name) == opponent
	profile.live = live
	return live
end

-- The computer manager's half-time changes (once)
local function startSecondHalf(live)
	if live.secondHalf then
		return
	end
	live.secondHalf = true
	local opponent = live.opponent
	if opponent.squad and not opponent.isPlayer then
		Engine.managerChanges(live.m, "away", opponent.squad)
	end
end

-- Play the rest of the match (nobody takes any more shots) and pay out.
-- quit = he's left the game: he loses it, with no coins and no XP (Engine.forfeit)
local function fullTime(player, profile, quit)
	local live = profile.live
	profile.live = nil
	local m, opponent, atHome = live.m, live.opponent, live.atHome
	if quit then Engine.forfeit(m, "home") end
	if not m.forfeit then startSecondHalf(live) end
	m.youShoot, m.youSave, m.youChoose, m.moments = nil, nil, nil, nil
	Engine.finish(m)
	local r = Engine.result(m)
	local left = r.forfeit == "home" -- he left (a match between two players comes here with it done already: DuelServer)
	local scored = r.scored and r.scored.home or r.homeGoals -- (goals nobody scored don't pay)
	if live.cupTie then -- SERVER CUP: XP and the cup's own prizes, nothing else (Competitions settles it)
		local extra = live.cupTie.done(r)
		local out = FAIR_PAY.cupLook(live, payload(profile, live, r))
		for k, v in pairs(extra or {}) do out[k] = v end
		out.state = stateFor(profile)
		return r, out
	end
	local pensWon = r.pens ~= nil and r.pens.won == "home" -- a cup tie won on penalties is a win (r's goals stay level)
	local injuryNews = updateInjuries(profile, r, "home")
	for _, line in ipairs(updateSuspensions(profile, r, "home")) do
		table.insert(injuryNews, line)
	end
	useFitness(profile, r, "home")
	-- FRIENDLIES (Mark, 21 Dec: "No xp for friendly games for players or team gate only"): a match picked from
	-- PLAY MATCH gives no XP (stickers, player-manager, MOTM; so no Hall of Fame either) and pays gate money only
	-- (0 since looks-shop). Season fixtures, challenges, cups and CL ties are unchanged.
	local levelNews, motmNews
	if not live.friendly and not left then
		levelNews, motmNews = giveXP(profile, r, "home")
	end
	local celebNews = not left and celebGoals(profile, scored) or nil -- every few goals: a new celebration
	Season.daily(profile,r.homeGoals,math.floor(os.time()/86400))
	-- FAIR PAY: the win bonus and goal coins scaled by the kick-off ratings (normal matches v league clubs only)
	local fair = live.fair and live.ratings and FAIR_PAY.multiplier(live.ratings.home, live.ratings.away) or 1
	local coins, fullScaled = FAIR_PAY.coins(scored, r.awayGoals, fair, pensWon or r.forfeit == "away")
	local gate = atHome and gateMoney(profile) or 0
	if live.friendly then
		coins, fullScaled = 0, 0
		gate = FAIR_PAY.friendlyGate(live.ratings and live.ratings.home,
			FAIR_PAY.ratings[live.opponent.name] or (live.ratings and live.ratings.away))
	end
	local skipped = live.mode ~= nil and not left and os.clock() - (live.kickOff or 0) < (live.first and FAIR_PAY.firstPlayed or FAIR_PAY.played)
	if live.mode and not skipped then coins *= FAIR_PAY.season end
	if left then coins, fullScaled, gate = 0, 0, 0 end
	local divisionBonus -- { coins, division }: a league win above Division 3 (the division he's in as he plays it)
	if live.mode == "league" and not left and r.homeGoals > r.awayGoals and FAIR_PAY.divisionWin[profile.season.division] then
		divisionBonus = { coins = FAIR_PAY.divisionWin[profile.season.division], division = profile.season.division }
		if skipped then divisionBonus.coins = math.floor(divisionBonus.coins / FAIR_PAY.season) end
		coins += divisionBonus.coins
	end
	coins += gate
	profile.record.played += 1
	if r.homeGoals > r.awayGoals or pensWon then
		profile.record.won += 1
	elseif r.homeGoals == r.awayGoals and not r.pens then
		profile.record.drawn += 1
	else
		profile.record.lost += 1
	end
	profile.coins += coins
	-- a new player's other free packs: one after each of the first matches, win or lose
	local welcomePack
	if (profile.welcomePacks or 0) > 0 then
		profile.welcomePacks -= 1
		profile.packs += 1
		welcomePack = true
	end
	local fairNews
	if live.fair and fullScaled > 0 then
		local diff = math.floor(fullScaled * fair + 0.5) - fullScaled -- coins less (or more) than full pay
		if diff < 0 and r.homeGoals > r.awayGoals then
			fairNews = string.format("Easy win: %s are well below your team, so only %d coins. Try a club nearer your level!", opponent.name, coins)
		elseif diff < 0 then
			fairNews = string.format("%s are well below your team, so your goals paid less. Try a club nearer your level!", opponent.name)
		elseif diff > 0 and r.homeGoals > r.awayGoals then
			fairNews = string.format("Big win: %s are stronger than your team, so +%d bonus coins!", opponent.name, diff)
		end
	end
	local stalls = live.homeFixture and not left and FAIR_PAY.stalls(profile) or 0 -- what the stands, burger van and club shop took
	coins += stalls
	profile.coins += stalls
	-- Champions League points for this week: SEASON FIXTURES only (league and cup, live.mode, set by the
	-- server in PlayMatch). Anything picked from PLAY MATCH is a friendly: coins and XP, no points, no table.
	local clNews
	if live.mode then
		clNews = Comp and profile.cl and Comp.matchPlayed(player, profile, r.homeGoals, r.awayGoals) or nil
	elseif not opponent.isPlayer then
		clNews = "FRIENDLY: gate money only (bigger clubs, bigger crowd), no XP or Champions League points."
	end
	table.insert(profile.history, 1, { opponent = opponent.name, scored = r.homeGoals, conceded = r.awayGoals, pens = r.pens and (pensWon and "W" or "L") or nil })
	while #profile.history > 8 do
		table.remove(profile.history)
	end
	profile.dirty = true
	r.ratings, r.derby = live.ratings, opponent.isPlayer == true -- the challenge code uses these for the home side
	-- FRIENDLIES pay gate money only (Mark, 21 Dec late: "fix that"): no achievements or daily missions from them
	if Ach and not live.friendly then
		local line = Ach.afterMatch(profile, { r = r, side = "home", atHome = atHome and live.homeFixture ~= false, derby = r.derby, you = live.interactive,
			mine = live.ratings and live.ratings.home, theirs = live.ratings and live.ratings.away, meKey = profile.meKey })
		achieve(player, profile, false, line)
	end
	local missionNews = live.missionNews or {} -- missions finished during the match (a great call)
	if Missions and not live.friendly and not left then
		local meName = profile.meKey and Data.BY_KEY[profile.meKey] and Data.BY_KEY[profile.meKey].player.name or nil
		local got = Missions.afterMatch(profile, player.UserId, { r = r, side = "home", you = live.interactive, meName = meName,
			formation = live.mine and live.mine.formation })
		missionsDone(player, profile, got)
		for _, x in ipairs(got) do table.insert(missionNews, Missions.newsLine(x)) end
	end
	updateGround(player)
	if atHome then broadcast(player,r,"home",{name=opponent.name,club=opponent}) end
	local out = payload(profile, live, r)
	out.injuryNews = injuryNews
	out.levelNews = levelNews
	out.motmNews = motmNews
	out.celebNews = celebNews
	out.clNews = clNews
	out.missionNews = #missionNews > 0 and missionNews or nil
	out.coinsEarned = coins
	out.gateMoney = gate
	out.stalls = stalls > 0 and stalls or nil
	out.divisionBonus = divisionBonus
	out.skippedPay = skipped or nil -- the full-time card says how to get double
	out.welcomePack = welcomePack
	out.fairPay = live.fair and not live.friendly and { pct = math.floor(fair * 100 + 0.5), mine = live.ratings.home, theirs = live.ratings.away } or nil
	out.fairPayNews = fairNews
	do -- WHY YOU WON OR LOST: the full-time card (Engine.why; looks only)
		local okWhy, w = pcall(Engine.why, m, "home", live.ratings)
		if okWhy then out.why = w else warn("[Stickers] why: " .. tostring(w)) end
	end
	if live.mode then
		if live.mode == "league" then -- FULL TIME SCORES: the very ones that go in the table
			live.others = live.others or Season.others(profile.season, findClub, Engine.simulateMatch)
			out.scores = Season.scores(live.others, true)
		end
		local number = profile.season.number
		out.trophyParty = Season.finish(profile.season,live.mode,r,findClub,Engine.simulateMatch,live.others)
		if out.scores then
			for place, row in ipairs(Season.ranking(profile.season)) do
				if row == profile.season.tableRows[1] then out.scores.place = place end
			end
		end
		local reward = out.trophyParty and out.trophyParty.reward
		if reward then profile[reward.field] = (profile[reward.field] or 0) + 1 end
		-- league and cup both over: straight on to the next season, so going up happens there and then
		if Season.advance(profile.season) then
			Season.setup(profile.season, Data.CLUBS, profile.clubName)
			if reward then profile.season.news ..= " " .. reward.name .. " won!" end
		end
		out.competition=profile.season.news
		out.newSeason=profile.season.number~=number or nil -- (its goal is for the home screen, not for this match's card)
		-- PLAYER CAREERS: a league title or the FCG Cup goes to everyone who played in the match that won it
		if HALL and out.trophyParty and (out.trophyParty.kind=="champions" or out.trophyParty.kind=="cup") then
			HALL.credit(profile,"honours",fillSeats.whoPlayed(r,"home"))
		end
	end
	out.state = stateFor(profile)
	return r, out
end

-- SERVER CUP: what's different on the match screen in one of its ties
function FAIR_PAY.cupLook(live, out)
	if live.cupTie then out.cupTie, out.backTo, out.contest = true, "CUPS", live.cupTie.contest end
	return out
end

-- The whole match with no half-time changes (challenges, or a match left at half time)
local function playAndPay(player, profile, opponent, atHome)
	kickOff(player, profile, opponent, atHome)
	return fullTime(player, profile)
end

-- Where the server stops next: the next few minutes, but never past half time or full time
local function nextStop(live)
	local m = live.m
	return math.min(live.secondHalf and Engine.lastMinute(m) or 45, (math.floor(m.minute / MATCH_STEP) + 1) * MATCH_STEP)
end

-- After any step of a live match: a few minutes more, your shot, half time, or full time (paid)
local function respond(player, profile)
	local live = profile.live
	local m = live.m
	live.started = os.clock()
	if not m.pending and m.minute >= Engine.lastMinute(m) then
		local _, out = fullTime(player, profile)
		SESSION.step(player, profile, 4)
		if LivePitchHook and live.interactive then pcall(LivePitchHook.step, player, out, true, live) end -- LIVE PITCH
		return out
	end
	local r = Engine.result(m)
	local out = FAIR_PAY.cupLook(live, payload(profile, live, r))
	if LivePitchHook and live.interactive then pcall(LivePitchHook.step, player, out, false, live) end -- LIVE PITCH
	do -- (at a stop too: the screen is still playing the minutes before it, and SUBS can be open)
		-- who could come on: not anyone on the pitch, or already taken off
		local names = {}
		for _, e in ipairs(r.homeXI) do
			names[e.player.name] = true
		end
		for _, e in ipairs(m.sides[1].off) do
			names[e.player.name] = true
		end
		out.bench = benchFor(profile, names)
	end
	out.state = stateFor(profile)
	return out
end

local function tooSoon(profile)
	local wait = MATCH_COOLDOWN - (os.clock() - profile.lastMatch)
	return wait > 0 and math.ceil(wait) or nil
end

PlayMatchRemote.OnServerInvoke = function(player, clubName,mode)
	local profile = profiles[player]
	if not profile or profile.duel then return nil end -- (duel: a live match against another player)
	if profile.live then
		-- a match left at half time: finish it as it stands first
		fullTime(player, profile)
	end
	-- mode "league" / "cup" / "next" (PLAY NEXT FIXTURE) = a SEASON FIXTURE: the server picks the
	-- opponent from the season, so a fixture can't be faked. No mode = a FRIENDLY (any club).
	if mode then
		if mode=="next" then
			mode=Season.nextFixture(profile.season,Data.CLUBS)
			if not mode then return { noFixture = true } end
		end
		if mode~="cup" and mode~="league" then return nil end
		clubName=Season.fixture(profile.season,mode,Data.CLUBS)
	end
	local club = findClub(clubName)
	if not club or profile.opening then
		return nil
	end
	local wait = tooSoon(profile)
	if wait then
		return { tooSoon = wait }
	end
	local homeFixture = mode and select(2, Season.fixture(profile.season, mode, Data.CLUBS)) == true or false
	local live = kickOff(player, profile, club, true, mode, true)
	SESSION.kickedOff(player, profile)
	live.homeFixture = homeFixture -- (kickOff's atHome is true for every match picked here, away ones too)
	live.matchLabel = mode and Season.label(profile.season, mode, Data.CLUBS) or FRIENDLY_LABEL
	live.contest = mode and Season.contest(profile.season, mode) or nil
	live.friendly = not mode
	return respond(player, profile)
end

-- Your shot: aim = { col = 1..3, row = 1..2, power = 0..1 }, or nil to let the stats decide.
-- Your save (pendingShot.defend): aim = { col = 1..3, row = 1..2, timing = "early" / "good" / "late" }.
-- Then the match plays on to the next stop.
TakeShotRemote.OnServerInvoke = function(player, aim)
	local profile = profiles[player]
	local live = profile and profile.live
	local duel = profile and not live and DuelHook or nil -- PLAYER V PLAYER: the same buttons, one match for two
	local pending, diving = live and live.m.pending or nil, false
	if duel then pending, diving = duel.pending(player) end -- diving: one against one, and he's the keeper
	if not pending and not duel then
		return nil
	end
	local clean
	if not pending then
		clean = nil
	elseif pending.choice then
		-- a quick choice: only one of the buttons it offered (anything else = the safe default)
		local pick = type(aim) == "table" and aim.choice
		if type(pick) == "string" and pending.q[pick] ~= nil then
			clean = { choice = pick }
		end
	elseif type(aim) == "table" and (pending.defend or diving) then
		-- your save: which way you dived, and when
		local col, row = tonumber(aim.col), tonumber(aim.row or 1)
		local timing = aim.timing
		if col and row and col % 1 == 0 and row % 1 == 0 and col >= 1 and col <= 3 and row >= 1 and row <= 2
			and (timing == "early" or timing == "good" or timing == "late") then
			clean = { col = col, row = row, timing = timing }
		end
	elseif type(aim) == "table" then
		local col, row, power = tonumber(aim.col), tonumber(aim.row), tonumber(aim.power)
		if col and row and power and power == power and col % 1 == 0 and row % 1 == 0
			and col >= 1 and col <= 3 and row >= 1 and row <= 2 then
			clean = { col = col, row = row, power = math.clamp(power, 0, 1) }
		end
	end
	if duel then
		local _, out = duel.takeShot(player, clean)
		return out
	end
	if Missions and not live.friendly and clean and clean.choice and Missions.isBestCall(live.m.pending.q, clean.choice) then
		missionStep(player, profile, "good-call") -- pressed the best button (the server's own numbers)
	end
	-- Measure actual responses separately from auto-resolved attempts. Includes load,
	-- network and decision time, so this is not a rendering benchmark.
	if live.first and profile.canSave and not live.firstResponse and pending and not pending.defend and not pending.choice then
		live.firstResponse=true
		local seconds=math.floor(os.clock()-live.kickOff)
		local mode=clean and "Aimed" or "Automatic"
		task.spawn(function()
			pcall(function()
				game:GetService("AnalyticsService"):LogCustomEvent(player,"First shot response",seconds,{
					[Enum.AnalyticsCustomFieldKeys.CustomField01.Name]=mode,
				})
			end)
		end)
	end
	Engine.takeShot(live.m, clean)
	if Ach and not live.friendly and clean and not clean.choice then Ach.shotTaken(profile, live.m.lastShot) end -- WHAT A SAVE! / CHEEKY CHIP
	-- SHOOT on a free kick leaves its own YOUR SHOT stop waiting: send it to the screen (playTo would take it for you)
	if not live.m.pending then
		Engine.playTo(live.m, nextStop(live))
	end
	return respond(player, profile)
end

-- Your changes: style, and subs (each only if you own him, he's fit, and he isn't
-- already on or been taken off; the engine also stops at three subs a match)
function applyChanges(profile, m, changes, which)
	which = which or "home" -- "away" = the ground's owner in a live match between two players
	local mine = m.sides[which == "away" and 2 or 1]
	if type(changes) ~= "table" then
		return
	end
	if changes.style ~= nil then
		Engine.setStyle(m, which, Data.cleanStyle(changes.style))
	end
	if type(changes.subs) == "table" then
		local onPitch = {}
		for _, e in ipairs(mine.xi) do
			onPitch[e.player.name] = true
		end
		for _, e in ipairs(mine.off) do
			onPitch[e.player.name] = true
		end
		for n, sub in ipairs(changes.subs) do
			if n > Engine.MAX_SUBS then break end
			local key = type(sub) == "table" and sub.key
			local slot = type(sub) == "table" and tonumber(sub.slot)
			local e = type(key) == "string" and Data.BY_KEY[key]
			if e and slot and slot % 1 == 0 and slot >= 1 and slot <= #mine.xi
				and owns(profile, key) and not injured(profile, key) and not onPitch[e.player.name] then
				if Engine.substitute(m, which, slot, levelled(profile, key, e.player), key, fitnessOf(profile, key)) then
					onPitch[e.player.name] = true
				end
			end
		end
	end
end

-- Half time: change style and bring on up to three subs, then play the second half.
-- changes = { style = "ATTACK", subs = { { slot = 9, key = "Club|Player" }, ... } }
SecondHalfRemote.OnServerInvoke = function(player, changes)
	local profile = profiles[player]
	local live = profile and profile.live
	if profile and not live and DuelHook then
		local _, out = DuelHook.secondHalf(player, changes)
		return out
	end
	if not live or live.secondHalf or live.m.pending or live.m.minute < 45 then
		return nil
	end
	local m = live.m
	applyChanges(profile, m, changes)
	startSecondHalf(live)
	Engine.playTo(m, nextStop(live))
	return respond(player, profile)
end

-- Play on a few more minutes, making any changes first (subs any time, or a new style).
-- changes is the same as at half time, or nil.
PlayOnRemote.OnServerInvoke = function(player, changes)
	local profile = profiles[player]
	local live = profile and profile.live
	if profile and not live and DuelHook then
		local _, out = DuelHook.playOn(player, changes)
		return out
	end
	if not live or live.m.pending then
		return nil
	end
	local m = live.m
	if m.minute == 45 and not live.secondHalf then
		return respond(player, profile) -- half time: that's SecondHalf's job
	end
	applyChanges(profile, m, changes)
	Engine.playTo(m, nextStop(live))
	return respond(player, profile)
end

BuyUpgradeRemote.OnServerInvoke = function(player, id)
	local profile = profiles[player]
	if not profile then
		return nil
	end
	for _, u in ipairs(Builder.UPGRADES) do
		if u.id == id then
			local level = profile.ground[id]
			local cost = u.costs[level + 1]
			if not cost or profile.coins < cost then
				return nil
			end
			profile.coins -= cost
			profile.ground[id] = level + 1
			profile.dirty = true
			updateGround(player, true)
			achieve(player, profile)
			return stateFor(profile)
		end
	end
	return nil
end

-- kind "silver", "gold" or "legend" buys that pack level with coins (never Robux; price from
-- Data.PACK_TIERS, never from the client). Coins can be bought with Robux, so like the Robux packs
-- these are only sold where Roblox's paid random item rules allow (randomOk). Testers pay like anyone.
BuyPackRemote.OnServerInvoke = function(player, kind)
	local profile = profiles[player]
	local tier = Data.PACK_TIER[kind]
	if tier and tier.id ~= "normal" then
		if not profile or not profile.randomOk or profile.coins < (profile.tester and 0 or tier.price) then
			return nil
		end
		profile.coins -= profile.tester and 0 or tier.price -- testers: free
		profile[tier.save] = (profile[tier.save] or 0) + 1
		profile.dirty = true
		return stateFor(profile)
	end
	local price = (profile and profile.tester) and 0 or PACK_PRICE -- testers: free
	if not profile or profile.coins < price then
		return nil
	end
	profile.coins -= price
	profile.packs += 1
	profile.dirty = true
	return stateFor(profile)
end

GetStateRemote.OnServerInvoke = function(player)
	local profile = profiles[player]
	return profile and stateFor(profile) or nil
end

------------------------------------------------------------
-- GROUNDS: every player gets a plot with their own stadium
------------------------------------------------------------
local groundsFolder = Instance.new("Folder")
groundsFolder.Name = "Grounds"
groundsFolder.Parent = workspace

-- ChatGPT's league-table TV, beside the spawn between the two rows of grounds. Only the
-- casing is built here; each player's own screen shows their own division on it.
local LEAGUE_TV_SPOT = Vector3.new(30, 0, 19)
do
	local module = ReplicatedStorage:FindFirstChild("LeagueTV")
	local ok, LeagueTV = pcall(require, module)
	if module and ok and not workspace:FindFirstChild("LeagueTableTV") then
		LeagueTV.build(workspace, LEAGUE_TV_SPOT)
	end
end

-- ChatGPT's East Town, League Arch finals stadium, shop row, signs and the two
-- TO LEAGUE ARCH / BACK TO TOWN pads (WorldArt, EastTownArt, LeagueArchArt in ReplicatedStorage).
do
	local module = ReplicatedStorage:FindFirstChild("WorldArt")
	local ok, WorldArt = pcall(require, module)
	if module and ok and not workspace:FindFirstChild("LeagueArch") then
		task.spawn(WorldArt.buildAll, workspace)
	end
end
-- HALL OF FAME beside League Arch: built once, boards read every 5 minutes
if HALL and not workspace:FindFirstChild("HallOfFame") then
	task.spawn(HALL.start, workspace)
end
local plotOwner = {} -- plot number -> player
local plotOf = {} -- player -> plot number
local groundModel = {} -- player -> Model

-- Only the player who is standing on a changing site needs moving. The main street
-- and both rows of pavements stay open. No client-controlled teleports or economy events.
do
	local function clearSite(origin)
		for _,visitor in ipairs(Players:GetPlayers()) do
			local ch=visitor.Character
			local root=ch and ch:FindFirstChild("HumanoidRootPart")
			if root then
				local pos=root.Position
				if math.abs(pos.X-origin.X)<91 and math.abs(pos.Z-origin.Z)<83 and pos.Y<45 then
					local spot=Vector3.new(origin.X,5,math.sign(origin.Z)*21)
					-- A character leaving during the swap must never prevent the old site being removed.
					local moved,err=pcall(ch.PivotTo,ch,CFrame.lookAt(spot,Vector3.new(origin.X,5,origin.Z)))
					if not moved then warn("[Town] "..tostring(err)) end
				end
			end
		end
	end
	local module=ReplicatedStorage:FindFirstChild("TownArt")
	local ok,town=pcall(require,module)
	if module and ok then
		task.spawn(function()
			local model=workspace:FindFirstChild("Town") or town.build(workspace)
			if not model or not town.neighbourhoods then return end
			-- FIVE SHOTS, the stalls and the evening light (src/TownLife.lua, ModuleScript in ReplicatedStorage; missing = none of them)
			local games
			local okLife,life=pcall(require,ReplicatedStorage:FindFirstChild("TownLife"))
			if okLife and type(life)=="table" then
				pcall(life.evening)
				local good,made=pcall(life.server,{remotes=remotes,kit=town.kit,
					tell=function(player,msg) NoticeEvent:FireClient(player,msg) end,
					busy=function(player) return not SESSION.busy or SESSION.busy(player) end,
					name=function(player) return profiles[player] and profiles[player].clubName or "Somebody" end,
					colours=function(player)
						local p=profiles[player]
						local k=p and p.style and Data.strip(p.style,"home")
						if not k then return end
						return Color3.fromRGB(k.shirt[1],k.shirt[2],k.shirt[3]),Color3.fromRGB(k.trim[1],k.trim[2],k.trim[3])
					end})
				if good then games=made else warn("[TownLife] "..tostring(made)) end
			end
			local sync=town.neighbourhoods(model,PLOT_ORIGINS,plotOwner,function(player,msg)
				NoticeEvent:FireClient(player,msg)
			end,clearSite,SESSION.stampVisit,games)
			-- Install before the first wait. A late builder always reads the current owner.
			SESSION.syncStreet=function(i)
				local good,reason=pcall(sync,i)
				if not good then warn("[Town] "..tostring(reason)) end
			end
			for i=1,#PLOT_ORIGINS do
				SESSION.syncStreet(i)
				task.wait()
			end
		end)
	end
end

local function lastResultText(profile)
	local h = profile.history[1]
	if not h then
		return "WELCOME!"
	end
	return string.format("LAST: %d - %d v %s", h.scored, h.conceded, string.upper(h.opponent))
end

local challenge -- defined below

local function buildGround(player)
	local profile = profiles[player]
	local plot = plotOf[player]
	if not profile or not plot then
		return
	end
	if groundModel[player] then
		groundModel[player]:Destroy()
	end
	local model,fill = Builder.build(groundsFolder, PLOT_ORIGINS[plot], profile.ground, {
		clubName = profile.clubName,
		ownerName = player.DisplayName,
		record = profile.record,
		lastResult = lastResultText(profile),
		trophies = profile.trophies, -- GPT's trophy cabinet in the Honours room (stands 3+)
		kit=Data.strip(profile.style,false),seats=Data.colours[profile.style.seats],pitch=pitchFor(profile),venue=profile.groundName or Data.venue(profile.style,profile.clubName),crest=Badge.key(profile.style),crestRects=Badge.rects(profile.style,12),
		rating = strength(myTeamForMatch(profile).lineup),
		turn = plot >= 4 and ReplicatedStorage:FindFirstChild("TownArt") ~= nil, -- south row faces the road
		streets = true, -- GPT's matchday streets on the forecourt (MatchdayStreets module)
	})
	fillSeats[player]=fill
	model.Name = "Ground_" .. player.UserId
	model:SetAttribute("OwnerUserId", player.UserId)
	groundModel[player] = model
	local board = model:FindFirstChild("ClubSign")
	board:FindFirstChild("ChallengePrompt").Triggered:Connect(function(visitor)
		-- live, both choosing (src/DuelServer.lua), once he says yes; without that module: played in one go
		if DuelHook and visitor ~= player then DuelHook.ask(visitor, player) else challenge(visitor, player) end
	end)
	board:FindFirstChild("ManagePrompt").Triggered:Connect(function(visitor)
		if visitor == player then
			OpenManagerEvent:FireClient(player)
		end
	end)
end

-- After a match or upgrade: refresh the sign and screen, or rebuild
updateGround = function(player, rebuild)
	local model = groundModel[player]
	local profile = profiles[player]
	if not model or not profile then
		return
	end
	if rebuild then
		-- at most one rebuild every 8 s (it remakes the whole ground for everyone); a later change waits
		-- and the rebuild then uses the newest design
		local wait = (profile.rebuiltAt or -math.huge) + 8 - os.clock()
		if wait <= 0 then
			profile.rebuiltAt = os.clock()
			buildGround(player)
		elseif not profile.rebuildPending then
			profile.rebuildPending = true
			task.delay(wait, function()
				profile.rebuildPending = nil
				if profiles[player] == profile then
					profile.rebuiltAt = os.clock()
					buildGround(player)
				end
			end)
		end
		return
	end
	local sign = model:FindFirstChild("ClubSign"):FindFirstChild("SignGui")
	sign:FindFirstChild("SignText").Text = string.upper(profile.clubName)
	local r = profile.record
	sign:FindFirstChild("SignRecord").Text = string.format("Manager: %s   P%d  W%d  D%d  L%d", player.DisplayName, r.played, r.won, r.drawn, r.lost) -- (as StadiumBuilder writes it)
	local screen = model:FindFirstChild("BigScreen")
	if screen then
		local sg = screen:FindFirstChild("ScreenGui")
		if sg:FindFirstChild("Face") then
			sg.ScreenText.Text = lastResultText(profile)
			local idle = screen:FindFirstChild("IdleGui")
			if idle then
				idle.IdleText.Text, idle.IdleName.Text = lastResultText(profile), string.upper(profile.clubName)
			end
		else
			sg:FindFirstChild("ScreenText").Text = string.upper(profile.clubName) .. "\n" .. lastResultText(profile)
		end
	end
end

-- GPT's colour scoreboard: put the visitors' name and badge in the right-hand well,
-- or clear it (no opponent). away = { name, club = a league club } or { name, style }
local function boardVisitors(sg, away)
	local well = sg:FindFirstChild("AwayWell")
	if not well then
		return
	end
	well:ClearAllChildren()
	well.BackgroundTransparency = 1
	sg.AwayName.Text = away and string.upper(away.name) or ""
	if not away then
		return
	end
	pcall(function() -- a badge that won't draw just leaves the well empty
		if away.style then
			Badge.mount(well, Data.style(away.style), 0, 0, 72)
		elseif away.club and away.club.kit then
			Crests.mount(well, away.club, CREST_IMAGES)
		end
	end)
end

-- Play the match on the ground's big screen, on the server's clock, so anyone
-- standing there sees the same thing. us is which side the ground's owner was.
-- GOAL FIREWORKS (shop pass): rockets go up from round the pitch and burst in club colours.
-- Soft and spaced out (CLAUDE.md: flashes stay under three a second).
local function fireworks(player)
	local plot, p = plotOf[player], profiles[player]
	if not plot or not p then return end
	local origin = PLOT_ORIGINS[plot]
	local kit = Data.strip(p.style, "home")
	local colours = {}
	for _, c in ipairs({kit.shirt, kit.trim, {255, 214, 60}, {255, 255, 255}}) do
		table.insert(colours, Color3.fromRGB(c[1], c[2], c[3]))
	end
	task.spawn(function()
		for i = 1, 8 do
			local colour = colours[(i - 1) % #colours + 1]
			local x, z = math.random(-45, 45), math.random(-28, 28)
			local top = origin + Vector3.new(x, math.random(55, 72), z)
			local rocket = Instance.new("Part")
			rocket.Name = "Firework"
			rocket.Anchored, rocket.CanCollide, rocket.CanQuery, rocket.CanTouch = true, false, false, false
			rocket.Material = Enum.Material.Neon
			rocket.Color = colour
			rocket.Size = Vector3.new(0.8, 2, 0.8)
			rocket.Position = origin + Vector3.new(x, 4, z)
			rocket.Parent = workspace
			-- a bright tail on the way up, so the rocket is easy to follow
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = Vector3.new(0, -0.8, 0), Vector3.new(0, 0.8, 0)
			a0.Parent, a1.Parent = rocket, rocket
			local tail = Instance.new("Trail")
			tail.Attachment0, tail.Attachment1 = a0, a1
			tail.Color = ColorSequence.new(colour, Color3.new(1, 1, 1))
			tail.LightEmission = 1
			tail.Lifetime = 0.4
			tail.WidthScale = NumberSequence.new(1, 0)
			tail.FaceCamera = true
			tail.Parent = rocket
			local burst = Instance.new("ParticleEmitter")
			burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			burst.Color = ColorSequence.new(colour)
			burst.LightEmission = 1
			burst.Brightness = 6
			burst.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(0.25, 4.5), NumberSequenceKeypoint.new(1, 0)})
			burst.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1)})
			burst.Lifetime = NumberRange.new(1.6, 2.6)
			burst.Speed = NumberRange.new(38, 56)
			burst.SpreadAngle = Vector2.new(180, 180)
			burst.Drag = 2.5
			burst.Acceleration = Vector3.new(0, -12, 0)
			burst.Rate = 0
			burst.Parent = rocket
			-- one soft glow at the middle of each burst (no harsh flash)
			local core = Instance.new("ParticleEmitter")
			core.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			core.Color = ColorSequence.new(colour)
			core.LightEmission = 1
			core.Brightness = 3
			core.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 10), NumberSequenceKeypoint.new(1, 18)})
			core.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)})
			core.Lifetime = NumberRange.new(0.5)
			core.Speed = NumberRange.new(0)
			core.Rate = 0
			core.Parent = rocket
			local up = TweenService:Create(rocket, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = top})
			up:Play()
			up.Completed:Connect(function()
				rocket.Transparency = 1
				tail.Enabled = false
				burst:Emit(150)
				core:Emit(1)
				local glow = Instance.new("PointLight")
				glow.Color, glow.Range, glow.Brightness = colour, 40, 2
				glow.Parent = rocket
				task.delay(0.35, function() glow.Enabled = false end)
			end)
			Debris:AddItem(rocket, 4.5)
			task.wait(0.5)
		end
	end)
end

local DERBY_INTRO_SECONDS = 3
-- How long broadcast takes to play a result (the same waits), so a derby crowd stays that long
local function feedSeconds(result, derby)
	local total, last = derby and DERBY_INTRO_SECONDS or 0, 0
	for _, e in ipairs(result.events) do
		if e.kind ~= "score" then
			total += math.max(1.2, (e.minute - last) * 0.6)
			last = e.minute
		end
	end
	return total + 3
end

broadcast = function(player, result, us, away)
	local model = groundModel[player]
	local screen = model and model:FindFirstChild("BigScreen")
	if not screen then
		return
	end
	local sg = screen.ScreenGui
	local words = sg.ScreenText
	local final = words.Text
	local board = sg:FindFirstChild("Face") ~= nil
	local idle = screen:FindFirstChild("IdleGui") -- your badge in the middle, between matches
	if idle then
		idle.Enabled, sg.Enabled = false, true
	end
	if board then
		boardVisitors(sg, away)
		sg.HomeScore.Text, sg.AwayScore.Text, sg.Phase.Text = "0", "0", away and away.derby and "DERBY" or "LIVE"
	end
	local showing = (model:GetAttribute("Feed") or 0) + 1
	model:SetAttribute("Feed", showing)
	if Streets then -- the visitors' coach and fans arrive, then everyone walks out at full time (looks only)
		pcall(function()
			local p = profiles[player]
			local ours = us == "away" and result.awayGoals or result.homeGoals
			local theirs = us == "away" and result.homeGoals or result.awayGoals
			Streets.matchDay(model, {
				awayKit = away and (away.style and Data.strip(away.style, "home") or away.club and away.club.kit) or nil,
				homeKit = p and Data.strip(p.style, "home") or nil,
				homeBadge = p and Badge.key(p.style) or nil,
				seconds = feedSeconds(result, away and away.derby),
				big = away ~= nil and away.derby ~= nil, -- the team coach comes out for a derby
				result = (ours or 0) > (theirs or 0) and "win" or (ours or 0) < (theirs or 0) and "loss" or "draw",
			})
		end)
	end
	local function stopped() -- the ground was rebuilt, or a newer match has started
		return not screen.Parent or model:GetAttribute("Feed") ~= showing
	end
	task.spawn(function()
		local ours, theirs, last = 0, 0, 0
		words.Text = "KICK OFF"
		if away and away.derby then -- DERBY DAY: A v B, then kick off
			words.Text = away.derby
			task.wait(DERBY_INTRO_SECONDS)
			if stopped() then
				return
			end
		end
		local tag = away and away.derby and "DERBY  " or ""
		for _, e in ipairs(result.events) do
			if e.kind ~= "score" then
				task.wait(math.max(1.2, (e.minute - last) * 0.6))
				if stopped() then
					return
				end
				last = e.minute
				if e.kind == "goal" then
					if e.side == us then
						ours += 1
						local owner = profiles[player]
						if owner and owner.passes.fireworks then fireworks(player) end
						model:SetAttribute("OwnerGoals", (model:GetAttribute("OwnerGoals") or 0) + 1) -- LOOKS SHOP goal effects
					else
						theirs += 1
					end
				end
				if board then
					sg.HomeScore.Text, sg.AwayScore.Text = tostring(ours), tostring(theirs)
					sg.Phase.Text = e.kind == "halftime" and "HALF TIME" or (last .. "'")
					words.Text = tag .. (e.kind == "halftime" and "HALF TIME" or e.text)
				else
					words.Text = string.format("%s%d'   %d - %d\n%s", tag, last, ours, theirs, e.kind == "halftime" and "HALF TIME" or e.text)
				end
			end
		end
		if board and not stopped() then
			sg.Phase.Text = "FULL TIME"
		end
		task.wait(3)
		if not stopped() then
			words.Text = final
			if idle then
				idle.Enabled, sg.Enabled = true, false
			end
		end
	end)
end

local function sendHome(player)
	local model = groundModel[player]
	local character = player.Character
	if model and character then
		local spot = model:FindFirstChild("SpawnSpot")
		character:PivotTo(spot.CFrame + Vector3.new(0, 3, 0))
	end
end

local function claimPlot(player)
	for i = 1, #PLOT_ORIGINS do
		if not plotOwner[i] then
			plotOwner[i] = player
			plotOf[player] = i
			if SESSION.syncStreet then SESSION.syncStreet(i) end
			buildGround(player)
			player.CharacterAdded:Connect(function(character)
				task.wait(0.2)
				local p = profiles[player]
				local spot = p and p.respawnAt
				if spot then -- just took the kit off: stay where you were
					p.respawnAt = nil
					character:PivotTo(spot)
				else
					sendHome(player)
				end
			end)
			sendHome(player)
			return
		end
	end
	-- more players than grounds (the game's server size should be 6: Mark's setting on the Creator page): he can still play every match
	warn("[Grounds] No free plot for " .. player.Name)
	NoticeEvent:FireClient(player, "Every ground here is taken. Yours gets built as soon as someone leaves!")
end

local function freePlot(player)
	local plot = plotOf[player]
	if plot then
		plotOwner[plot] = nil
		plotOf[player] = nil
	end
	if groundModel[player] then
		groundModel[player]:Destroy()
		groundModel[player] = nil
		fillSeats[player]=nil
	end
	if not plot then return end
	for _, other in ipairs(Players:GetPlayers()) do -- the first one waiting for a ground gets this one
		if other ~= player and profiles[other] and not plotOf[other] and not SESSION.leaving[other.UserId] then
			local ok, err = pcall(claimPlot, other)
			if not ok then warn("[Grounds] " .. tostring(err)) end
			break
		end
	end
	if SESSION.syncStreet then SESSION.syncStreet(plot) end
end

------------------------------------------------------------
-- YOUR KIT ON YOUR AVATAR: walk about the world in your home kit with your badge on
-- the chest. Done on the server so everyone sees it. Looks only, never touches a match.
-- WEAR KIT in Club Studio turns it off (saved as profile.wearKit).
------------------------------------------------------------
local KIT_PIXELS = 100 -- picture detail on the body, per stud
local CLOTHES = { Shirt = true, Pants = true, ShirtGraphic = true } -- your own clothes come off

local function kitColour(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- a picture on one face of a body part; everything the kit adds is called KitWear
local function kitFace(part, face)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "KitWear"
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = KIT_PIXELS
	sg.LightInfluence = 1
	sg.ClipsDescendants = true
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = part
	return sg
end

-- a block of colour, placed by fractions of the face (0.5, 0.5 is the middle)
local function kitBlock(parent, x, y, w, h, colour, angle)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = colour
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.Rotation = angle or 0
	f.Parent = parent
	return f
end

-- THE PATTERN SITS ON THE SHIRT (Mark, 24 Dec: "the pattern on the kits floats just in front of the kit"). The pattern is drawn on
-- the flat front of the body, and most Roblox bodies are curved, so it hung in the air. While the kit is on you wear Roblox's plain
-- square body (flat front and back, like the players); your own head, hair, hats and size stay. WEAR KIT OFF gives your body back.
local dressKit
local function kitBody(player, character, humanoid)
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 or character:GetAttribute("KitBody") then return false end
	character:SetAttribute("KitBody", true)
	task.spawn(function()
		-- after a respawn "appearance loaded" comes before he's in the world, and Roblox refuses then (24 Dec: the pattern
		-- floated again after every reset): wait until he's in, and check it took
		local ok, err
		for _ = 1, 5 do
			local t0 = os.clock()
			while not character:IsDescendantOf(workspace) and os.clock() - t0 < 10 do task.wait() end
			local p = profiles[player]
			if player.Character ~= character or not p or not p.wearKit then character:SetAttribute("KitBody", nil) return end
			ok, err = pcall(function()
				local desc = humanoid:GetAppliedDescription()
				for _, k in ipairs({ "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Shirt", "Pants", "GraphicTShirt" }) do desc[k] = 0 end
				desc.BodyTypeScale, desc.ProportionScale = 0, 0
				humanoid:ApplyDescription(desc)
			end)
			if ok and humanoid:GetAppliedDescription().Torso == 0 then break end
			task.wait(0.5)
		end
		if not ok then warn("[Stickers] Kit body: " .. tostring(err)) end
		if player.Character == character then dressKit(player) end
	end)
	return true
end

function dressKit(player)
	local p = profiles[player]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not p or not p.wearKit or not humanoid then
		return
	end
	if kitBody(player, character, humanoid) then return end -- (it comes back here once the body is on)
	local kit = Data.strip(p.style, "home")
	local shirt, sleeves, shorts, socks, trim =
		kitColour(kit.shirt), kitColour(kit.sleeves or kit.shirt), kitColour(kit.shorts), kitColour(kit.socks or kit.shirt), kitColour(kit.trim)

	-- take off their own clothes and anything from the last kit
	for _, thing in ipairs(character:GetChildren()) do
		if CLOTHES[thing.ClassName] then
			thing:Destroy()
		end
	end
	for _, thing in ipairs(character:GetDescendants()) do
		if thing.Name == "KitWear" then
			thing:Destroy()
		end
	end

	-- body colours: shirt on the body, sleeves on the arms, shorts on the legs. The head stays as it was.
	local all = {}
	for _, thing in ipairs(character:GetChildren()) do
		if thing:IsA("BodyColors") then
			table.insert(all, thing)
		end
	end
	if #all == 0 then
		local colours = Instance.new("BodyColors")
		local head = character:FindFirstChild("Head")
		if head then
			colours.HeadColor3 = head.Color
		end
		colours.Parent = character
		all[1] = colours
	end
	for _, colours in ipairs(all) do
		colours.TorsoColor3 = shirt
		colours.LeftArmColor3, colours.RightArmColor3 = sleeves, sleeves
		colours.LeftLegColor3, colours.RightLegColor3 = shorts, shorts
	end

	-- shirt pattern front and back, badge on the left chest (the right as you look at him)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if torso then
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = kitFace(torso, face)
			for _, panel in ipairs(kit.panels or {}) do
				kitBlock(sg, 0.5 + panel[1], 0.5 - panel[2], panel[3], panel[4], trim, -panel[5])
			end
			if face == Enum.NormalId.Front then
				local size = math.max(16, math.floor(math.min(torso.Size.X, torso.Size.Y) * KIT_PIXELS * 0.26))
				local holder = Instance.new("Frame")
				holder.BackgroundTransparency = 1
				holder.AnchorPoint = Vector2.new(0.5, 0.5)
				holder.Position = UDim2.fromScale(0.72, 0.3)
				holder.Size = UDim2.fromOffset(size, size)
				holder.ZIndex = 2
				holder.Parent = sg
				pcall(Badge.mount, holder, p.style, 0, 0, size) -- a badge that won't draw just leaves a plain shirt
			end
		end
	end

	-- socks, boots and bare arms. Roblox draws each R15 arm and leg in one colour whatever its pieces are set to (24 Dec: he
	-- was blue from neck to toe), so they're painted on flat, as the R6 socks are.
	if humanoid.RigType == Enum.HumanoidRigType.R15 then
		local head = character:FindFirstChild("Head")
		local skin, boots = head and head.Color or sleeves, Color3.fromRGB(24, 26, 34)
		for name, colour in pairs({ LowerLeg = socks, Foot = boots, LowerArm = skin, Hand = skin }) do
			for _, side in ipairs({ "Left", "Right" }) do
				local part = character:FindFirstChild(side .. name)
				if part then
					for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Bottom }) do
						if face ~= Enum.NormalId.Bottom or name == "Hand" or name == "Foot" then
							kitBlock(kitFace(part, face), 0.5, 0.5, 1, 1, colour)
						end
					end
				end
			end
		end
	else
		for _, name in ipairs({ "Left Leg", "Right Leg" }) do
			local leg = character:FindFirstChild(name)
			if leg then
				for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
					local sg = kitFace(leg, face)
					kitBlock(sg, 0.5, 0.76, 1, 0.48, socks)
					kitBlock(sg, 0.5, 0.55, 1, 0.05, trim)
				end
			end
		end
	end
end

-- dress each new character once Roblox has put their own look on it
local function onCharacter(player, character)
	character.ChildAdded:Connect(function(child)
		local p = profiles[player]
		if p and p.wearKit and CLOTHES[child.ClassName] then
			task.defer(function()
				if child.Parent == character then
					child:Destroy()
				end
			end)
		end
	end)
	-- in case their look was already on before we were listening
	task.delay(1, function()
		if player.Character == character then
			dressKit(player)
		end
	end)
end

local function watchKit(player)
	player.CharacterAppearanceLoaded:Connect(function()
		dressKit(player)
	end)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		onCharacter(player, player.Character)
		dressKit(player)
	end
end

------------------------------------------------------------
-- DERBY MATCHES (Mark, 18 Dec: "When the boys play each other, it's flagged as a derby,
-- bigger crowd, double coins for the winner"). Every challenge is between two players on
-- this server, so every challenge is a derby. All decided here on the server.
------------------------------------------------------------
local function derbyToday()
	return math.floor(os.time() / 86400)
end

-- profile's record v the other player (made the first time they meet)
local function derbyWith(profile, other)
	local key = tostring(other.UserId)
	local d = profile.derbies[key]
	if not d then
		d = { w = 0, d = 0, l = 0, day = 0, doubles = 0 }
		profile.derbies[key] = d
	end
	d.name = other.DisplayName
	return d, key
end

-- double-coin derbies this pair has had today (both saves agree after each derby; take the higher)
local function derbyDoublesToday(a, b)
	local today, n = derbyToday(), 0
	for _, d in ipairs({ a, b }) do
		if d.day == today then
			n = math.max(n, d.doubles)
		end
	end
	return n
end

-- a normal win's match coins (playing + win + goals; no gate money)
local function winCoins(goals)
	return COINS_FOR_PLAYING + COINS_FOR_A_WIN + COINS_PER_GOAL * goals
end

-- The host ground's seats fill right up (and its fans cheer harder: the "Derby" attribute)
-- for as long as the big screen plays the derby, then back to the normal crowd
local derbyCrowd = {} -- owner -> which derby is filling the ground
local derbyCount = 0
local function derbyCrowdFor(owner, seconds)
	derbyCount += 1
	local token = derbyCount
	derbyCrowd[owner] = token
	local model = groundModel[owner]
	if model then
		model:SetAttribute("Derby", true)
	end
	if fillSeats[owner] then
		fillSeats[owner](DERBY_CROWD_RATING)
	end
	task.delay(seconds, function()
		if derbyCrowd[owner] ~= token then
			return -- a newer derby is on
		end
		derbyCrowd[owner] = nil
		local m, p = groundModel[owner], profiles[owner]
		if m then
			m:SetAttribute("Derby", nil)
		end
		if p and fillSeats[owner] then
			fillSeats[owner](strength(myTeamForMatch(p).lineup))
		end
	end)
end

-- After a challenge: records, the winner's double coins (capped), what each side is told.
-- r is from the challenger's side (home). Returns the defender's coins and his notice words.
local function settleDerby(visitor, vp, owner, op, r, result)
	local mine, rivalKey = derbyWith(vp, owner)
	local theirs, myKey = derbyWith(op, visitor)
	vp.lastRival, op.lastRival = rivalKey, myKey
	local home, away = r.homeGoals, r.awayGoals
	local winner = home > away and "challenger" or away > home and "defender" or nil
	local used = derbyDoublesToday(mine, theirs)
	local doubled = winner ~= nil and used < DERBY_DOUBLES_PER_DAY
	local capped = winner ~= nil and not doubled
	if doubled then
		local today = derbyToday()
		for _, d in ipairs({ mine, theirs }) do
			d.doubles = d.day == today and d.doubles + 1 or 1
			d.day = today
		end
	end
	if winner == "challenger" then
		mine.w += 1
		theirs.l += 1
	elseif winner == "defender" then
		mine.l += 1
		theirs.w += 1
	else
		mine.d += 1
		theirs.d += 1
	end
	vp.dirty, op.dirty = true, true

	-- the challenger: his match coins (never gate money) doubled when he wins
	local extra = 0
	if doubled and winner == "challenger" then
		extra = ((result.coinsEarned or 0) - (result.gateMoney or 0)) * (DERBY_PAY_MULTIPLIER - 1)
		vp.coins += extra
		result.coinsEarned = (result.coinsEarned or 0) + extra
	end
	-- the defender: +15 for not losing as before, but a derby win pays double a normal win
	local earned = (away >= home and r.forfeit ~= "away") and COINS_FOR_DEFENDING or 0
	if doubled and winner == "defender" then
		earned = winCoins(r.scored and r.scored.away or away) * DERBY_PAY_MULTIPLIER
	end
	local capLine = string.format("Double derby coins used up for today (%d a day v %%s): normal pay.", DERBY_DOUBLES_PER_DAY)
	local myNews = (doubled and winner == "challenger") and string.format("DERBY WINNER! Double coins: +%d extra.", extra)
		or capped and string.format(capLine, owner.DisplayName)
		or nil
	local theirNews = (doubled and winner == "defender") and "DERBY WINNER! Double coins."
		or capped and string.format(capLine, visitor.DisplayName)
		or nil
	result.derby = {
		title = string.format("DERBY DAY: %s v %s", vp.clubName, op.clubName),
		rival = owner.DisplayName,
		won = winner == "challenger",
		doubled = doubled and winner == "challenger",
		capped = capped,
		record = { w = mine.w, d = mine.d, l = mine.l },
	}
	result.derbyNews = myNews
	return earned, theirNews, { w = theirs.w, d = theirs.d, l = theirs.l }
end

-- Walk up to someone's sign and challenge them: your team v theirs
-- duel = a live match just finished (DuelServer): it's paid here like any challenge, and what each player's
-- full-time screen says comes back as { home = visitor's, away = owner's }
challenge = function(visitor, owner, duel)
	if visitor == owner then
		OpenManagerEvent:FireClient(owner)
		return
	end
	local vp, op = profiles[visitor], profiles[owner]
	if not vp or not op or (not duel and (vp.opening or vp.duel or op.duel)) then
		return
	end
	local wait = not duel and tooSoon(vp)
	if wait then
		NoticeEvent:FireClient(visitor, string.format("Your lads need a breather! Challenge again in %s.", SESSION.secondsWord(wait)))
		return
	end
	if vp.live then
		fullTime(visitor, vp)
	end
	local defenders = duel and duel.away.live.mine or myTeamForMatch(op)
	defenders.stadium=venueFor(op,owner.DisplayName,strength(defenders.lineup))
	defenders.isPlayer = true
	if isTester(owner) then
		defenders.edge = TESTER_EDGE
	end
	local r, result
	if duel then
		vp.live = duel.home.live
		r, result = fullTime(visitor, vp)
		if r.forfeit ~= "home" then SESSION.step(visitor, vp, 4) end -- (not for the one who left)
		if r.forfeit ~= "away" then SESSION.step(owner, op, 4) end
	else
		r, result = playAndPay(visitor, vp, defenders, false)
	end
	result.challenge = true
	local earned, derbyNews, theirRecord = settleDerby(visitor, vp, owner, op, r, result)
	result.state = stateFor(vp) -- after the derby coins and record
	if not duel then ChallengeResultEvent:FireClient(visitor, result) end

	-- the home side's view of it
	local verdict
	op.record.played += 1
	if r.awayGoals > r.homeGoals then
		op.record.won += 1
		verdict = "You won!"
	elseif r.awayGoals == r.homeGoals then
		op.record.drawn += 1
		verdict = "A draw."
	else
		op.record.lost += 1
		verdict = "You lost."
	end
	op.coins += earned
	table.insert(op.history, 1, { opponent = vp.clubName, scored = r.awayGoals, conceded = r.homeGoals })
	while #op.history > 8 do
		table.remove(op.history)
	end
	op.dirty = true
	local hurtNews = updateInjuries(op, r, "away")
	for _, line in ipairs(updateSuspensions(op, r, "away")) do
		table.insert(hurtNews, line)
	end
	useFitness(op, r, "away")
	local gone = r.forfeit == "away" -- he left: he's lost it, and gets nothing for it
	local levelNews, motmNews
	if not gone then levelNews, motmNews = giveXP(op, r, "away") end -- the defenders played too, so they earn XP
	local celebNews = not gone and celebGoals(op, r.scored and r.scored.away or r.awayGoals) or nil -- their goals count towards celebrations too
	if Ach then
		-- the defenders played too: their side of it counts (no your shot/save in a challenge)
		local line = Ach.afterMatch(op, { r = r, side = "away", atHome = true, derby = true,
			mine = r.ratings and r.ratings.away, theirs = r.ratings and r.ratings.home, meKey = op.meKey })
		achieve(owner, op, false, line)
	end
	updateGround(owner)
	broadcast(owner,r,"away",{name=vp.clubName,style=vp.style,derby=result.derby.title}) -- the challenger is the "home" side of the result
	derbyCrowdFor(owner, feedSeconds(r, true))
	if duel then
		-- he played too: his daily missions count, and his news is on his own full-time screen (no pile of messages)
		local missionNews = {}
		if Missions and not gone then
			local e = op.meKey and Data.BY_KEY[op.meKey]
			local got = Missions.afterMatch(op, owner.UserId, { r = r, side = "away", you = false, meName = e and e.player.name or nil,
				formation = defenders.formation })
			missionsDone(owner, op, got)
			for _, x in ipairs(got) do table.insert(missionNews, Missions.newsLine(x)) end
		end
		StateChanged:FireClient(owner, stateFor(op))
		local d = result.derby
		-- WHY YOU WON OR LOST, from each side (Engine.why; looks only)
		local okWhy, theirWhy = pcall(Engine.why, duel.m, "away", duel.home.live.ratings)
		return {
			home = { why = result.why, coinsEarned = result.coinsEarned, gateMoney = result.gateMoney, injuryNews = result.injuryNews, levelNews = result.levelNews,
				motmNews = result.motmNews, celebNews = result.celebNews, missionNews = result.missionNews, derby = d, derbyNews = result.derbyNews,
				welcomePack = result.welcomePack },
			away = { why = okWhy and theirWhy or nil, coinsEarned = earned, injuryNews = hurtNews, levelNews = levelNews, motmNews = motmNews, celebNews = celebNews,
				missionNews = #missionNews > 0 and missionNews or nil, derbyNews = derbyNews,
				derby = { title = d.title, rival = visitor.DisplayName, won = r.awayGoals > r.homeGoals, capped = d.capped, record = theirRecord } },
		}
	end
	for _, line in ipairs(hurtNews) do
		NoticeEvent:FireClient(owner, line)
	end
	if levelNews then
		NoticeEvent:FireClient(owner, levelNews)
	end
	if motmNews then
		NoticeEvent:FireClient(owner, motmNews)
	end
	if celebNews then
		NoticeEvent:FireClient(owner, celebNews)
	end
	NoticeEvent:FireClient(owner, string.format("DERBY DAY! %s challenged you at your ground: %s %d - %d. %s%s", vp.clubName, op.clubName,
		r.awayGoals, r.homeGoals, verdict, earned > 0 and (" +" .. earned .. " coins") or ""))
	if derbyNews then
		NoticeEvent:FireClient(owner, derbyNews)
	end
	NoticeEvent:FireClient(owner, string.format("Your derby record v %s: %d-%d-%d", visitor.DisplayName, theirRecord.w, theirRecord.d, theirRecord.l))
	StateChanged:FireClient(owner, stateFor(op))
end

------------------------------------------------------------
-- Two managers each post a spare. One asks for the swap, the other confirms.
local offers,requests,throttle={},{},{}
local function spare(p,k)
	local rec=p and p.collection[k]
	-- a young prospect is one of a kind: he can be swapped (your only copy) unless he's in your team
	if rec and Data.BY_KEY[k] and Data.BY_KEY[k].prospect then return rec.count>0 and not table.find(p.team.slots,k) end
	return rec and Data.BY_KEY[k] and not Data.BY_KEY[k].youth and rec.count>1 and rec.count>rec.shiny
end
local function cancel(who)
	offers[who]=nil
	for other,q in pairs(requests) do
		if other==who or q.sender==who then requests[other]=nil end
	end
end
-- An offer that's no longer good (he's been sold, or a prospect's been put in the team) comes off the board, and
-- the requests it was part of go too, so nobody's left blocked. Run before every look at the board.
function SESSION.sweepOffers()
	local gone
	for who,key in pairs(offers) do
		if profiles[who] and not spare(profiles[who],key) then gone=gone or {} table.insert(gone,who) end
	end
	for _,who in ipairs(gone or {}) do cancel(who) end
end
local function award(profile,key)
	local rec=profile.collection[key] or {count=0,shiny=0}
	rec.count=rec.count+1
	profile.collection[key]=rec
	profile.dirty=true
end
Players.PlayerRemoving:Connect(function(p) cancel(p) throttle[p]=nil end)
local function paidKitColour(t)
	for _,slot in ipairs(Data.kitSlots) do
		for _,key in ipairs({"shirt","trim","shorts","socks","sleeves"}) do
			if not Data.kitColourFree(t.kits[slot][key]) then return true end
		end
	end
	return false
end
-- Roblox's rules: where paid items can't be swapped, a player who has paid can't swap at all
-- (we can't tell a bought sticker from a won one)
local function swapBlocked(q) return q.paid and not q.tradeOk end
local SWAP_BLOCKED="Swapping is switched off for this account because of the rules where you live."

------------------------------------------------------------
-- PLAYER MARKET: buy players for coins from your own transfer list (Data.marketList).
-- Coins only, a fixed price for each card, so it's not a paid random item. Testers pay too.
------------------------------------------------------------
-- this period's list (a new one when the 6 hours are up), saved in the profile so it's
-- the same list when you rejoin, and buying one doesn't change the rest
local function marketNow(player,p)
	local period=Data.marketPeriod()
	local m=p.market
	if not m or m.period~=period then
		local list=Data.marketList(player.UserId,period,0,function(k) return owns(p,k) end)
		local keys={}
		for i,x in ipairs(list) do keys[i]=x.key end
		m={period=period,refreshes=0,keys=keys,bought={}}
		p.market=m
		p.dirty=true
	end
	return m
end
local function marketState(player,p)
	local m=marketNow(player,p)
	local items={}
	for i,k in ipairs(m.keys) do
		local e=Data.BY_KEY[k]
		table.insert(items,{slot=i,key=k,stars=e.stars,price=Data.MARKET_PRICES[e.stars],
			sold=table.find(m.bought,i)~=nil,owned=owns(p,k)})
	end
	return {items=items,secondsLeft=(m.period+1)*Data.MARKET_PERIOD-os.time(),
		refreshPrice=Data.MARKET_REFRESH_PRICE,canRefresh=m.refreshes<Data.MARKET_REFRESHES}
end
local function marketBuy(player,p,value)
	local m=marketNow(player,p)
	local slot=type(value)=="table" and value.slot
	local key=type(value)=="table" and value.key
	if type(slot)~="number" or type(key)~="string" or m.keys[slot]~=key or not Data.marketOk(key) then
		return "That player isn't on your list any more. Have a look at the new one."
	end
	if table.find(m.bought,slot) then return "SOLD: you've already bought him from this list." end
	local e=Data.BY_KEY[key]
	local price=Data.MARKET_PRICES[e.stars]
	if p.coins<price then
		return string.format("%s costs %d coins. You have %d: win a few more matches!",e.player.name,price,p.coins)
	end
	p.coins-=price
	table.insert(m.bought,slot)
	local rec=p.collection[key] or {count=0,shiny=0}
	rec.count+=1 -- a plain copy, never shiny
	p.collection[key]=rec
	p.dirty=true
	local message=string.format("Signed %s (%s) for %d coins!",e.player.name,e.club.name,price)
	for _,line in ipairs(checkGold(p)) do message=message.."  "..line end
	if p.canSave then saveProfile(player,p) end
	return message,true
end
local function marketRefresh(player,p)
	local m=marketNow(player,p)
	if m.refreshes>=Data.MARKET_REFRESHES then return "You've had a new list already. The next one comes by itself." end
	if p.coins<Data.MARKET_REFRESH_PRICE then return "A new list costs "..Data.MARKET_REFRESH_PRICE.." coins." end
	p.coins-=Data.MARKET_REFRESH_PRICE
	m.refreshes+=1
	local list=Data.marketList(player.UserId,m.period,m.refreshes,function(k) return owns(p,k) end)
	m.keys={}
	for i,x in ipairs(list) do m.keys[i]=x.key end
	m.bought={}
	p.dirty=true
	return "A new transfer list!",true
end

ClubAction.OnServerInvoke=function(player,action,value)
	local p=profiles[player]
	if not p or (throttle[player] or 0)>os.clock() then return nil end
	throttle[player]=os.clock()+.25
	if action=="stampPrize" then return SESSION.claimStamp(player,p,value) end
	SESSION.sweepOffers()
	local s=p.season
	local message=""
	local applied=false
	if (action=="post" or action=="request" or action=="accept") and not p.canSave then
		message="Trading needs a saved profile. Rejoin when saving is available."
	elseif p.writing then
		message="Saving in progress. Try again shortly."
 elseif action=="shirtNumber" then
  local key=type(value)=="table" and value.key
  local n=type(value)=="table" and value.number
  local inXI=false
  for _,candidate in ipairs(p.team.slots) do if candidate==key then inXI=true break end end
  if type(key)~="string" or not inXI then
   message="Select a player in your starting XI."
  elseif not Data.validShirtNumber(n) then
   message="Enter a whole number from 1 to 99."
  else
   local taken=false
   for other,number in pairs(p.shirtNumbers) do
    if other~=key and number==n and owns(p,other) then taken=true break end
   end
   if taken then message="That shirt number is already assigned."
   else
    for other,number in pairs(p.shirtNumbers) do
     if other~=key and number==n then p.shirtNumbers[other]=nil end
    end
    p.shirtNumbers[key]=n
    p.dirty=true
    applied=true
    if not p.canSave then message="Number assigned for this session only."
    else message=saveProfile(player,p) and "Shirt number saved." or "Number applied. Save not confirmed." end
   end
  end
	elseif action=="mute" then -- SOUND ON / OFF (your own screen does it; this only remembers it)
		p.mute=value==true or nil
		p.dirty=true
		applied=true
	elseif action=="style" or action=="kitStyle" then
		local t=Data.style(value)
		t.boots=p.style.boots -- (what you've bought, never what the screen sent)
		t.badgeText=p.style.badgeText -- (only words Roblox's filter has passed: ClubAction "badgeText")
		-- a ★ pitch only being tried out in EDIT YOUR CLUB must not stop your kits being saved
		if action=="kitStyle" and not p.passes.pitch and t.pitch>Data.FREE_PITCHES then t.pitch=p.style.pitch end
		if t.kits.home.shirt==t.kits.away.shirt then message="Choose different home and away shirts."
		elseif action=="kitStyle" and (t.kits.keeper.shirt==t.kits.home.shirt or t.kits.keeper.shirt==t.kits.away.shirt) then message="Choose a different goalkeeper shirt."
		elseif not p.passes.goldKit and paidKitColour(t) then message="★ colours need GOLD KIT COLOURS from the SHOP (on the PACKS screen)."
		elseif not p.passes.pitch and t.pitch>Data.FREE_PITCHES then message="★ pitches need PITCH PATTERNS from the SHOP (on the PACKS screen)."
		elseif os.clock()<(p.styleTime or 0) then message=string.format("Wait a moment: you can save again in %s.",SESSION.secondsWord(math.ceil(p.styleTime-os.clock())))
		else
			p.style=t
			applied=true
			-- 5 s between design changes; 1.5 s while CREATE YOUR CLUB is still going, so a new
			-- player tapping NEXT quickly through badge, kit and stadium isn't kept waiting
			-- (21 Dec) only the first 4 while setting up: a client that never finishes the wizard can't rebuild the ground every 1.5 s
			local quick=not p.clubCreated and p.record.played==0 and (p.quickStyles or 0)<4
			p.quickStyles=(p.quickStyles or 0)+1
			p.styleTime=os.clock()+(quick and 1.5 or 5)
			p.dirty=true
			updateGround(player,true)
			dressKit(player) -- new kit or badge: put it on
			if action=="kitStyle" and p.canSave and not quick then
    local saved=saveProfile(player,p)
    message=saved and "Kits saved." or "Kits applied. Save not confirmed."
   else
    message=p.canSave and "Design applied." or "Design applied for this session only. Saving is off."
   end
		end
	elseif action=="matchView" then
		-- the match screen's view (3D standard, flat = 2D LITE): looks only, saved with the rest
		if value~="flat" and value~="3d" then message="Choose 3d or flat."
		else
			applied=true
			if p.matchView~=value then
				p.matchView=value
				p.dirty=true
			end
			message=""
		end
	elseif action=="wearKit" then
		if type(value)~="boolean" then message="Choose on or off."
		elseif os.clock()<(p.wearTime or 0) then message="Wait a moment before changing again."
		else
			p.wearTime=os.clock()+3
			applied=true
			if p.wearKit~=value then
				p.wearKit=value
				p.dirty=true
			end
			if value then
				dressKit(player)
				message="You're wearing your club kit."
			else
				-- back to your own clothes: a fresh character, standing where you were
				local character=player.Character
				if character and character.Parent then p.respawnAt=character:GetPivot() end
				task.spawn(function() player:LoadCharacter() end)
				message="Back in your own clothes."
			end
		end
	elseif action=="tutorialDone" then
		-- the first-time HOW TO PLAY tour was finished or skipped: don't show it by itself again
		applied=true
		if not p.tutorialDone then
			p.tutorialDone=true
			p.dirty=true
		end
	elseif action=="clubSetup" then
		-- CREATE YOUR CLUB (first join): the step reached, so leaving half way starts there
		-- next time, or "done". The name, badge, kit and ground are saved by the usual actions.
		if value=="done" then
			applied=true
			if not p.clubCreated then
				p.clubCreated=true
				p.dirty=true
				saveProfile(player,p)
			end
		elseif type(value)=="number" and value%1==0 and value>=1 and value<=5 then
			applied=true
			if p.clubStep~=value then
				p.clubStep=value
				p.dirty=true
			end
		else
			message="Pick a step."
		end
	elseif action=="clubName" then
		local text,why=cleanName(value)
		if not text then message=why or "Type a name for your club."
		elseif os.clock()<(p.nameTime or 0) then
			message=string.format("You can rename again in %s.",SESSION.secondsWord(math.ceil(p.nameTime-os.clock())))
		else
			-- one try a minute, even if it's turned down; while the club is being made the first 5 come quicker, so a
			-- new player whose name Roblox turns down isn't stuck on the first screen for a minute
			local quick=not p.clubCreated and p.record.played==0 and (p.quickNames or 0)<5
			p.quickNames=(p.quickNames or 0)+1
			p.nameTime=os.clock()+(quick and 2 or NAME_WAIT)
			local shown=filterName(text,player)
			if not shown then message="Roblox didn't allow that name. Try another."
			else
				p.clubName=shown
				p.nameText=text
				refreshMe(p) -- your player-manager card plays for the new name too
				s.tableRows[1].name=shown
				p.dirty=true
				applied=true
				updateGround(player,true)
				if quick then message="Club renamed." -- ("clubSetup" done saves it all in one go)
				elseif p.canSave then message=saveProfile(player,p) and "Club renamed and saved." or "Club renamed. Save not confirmed."
				else message="Club renamed for this session only. Saving is off." end
			end
		end
	elseif action=="badgeText" then
		-- your own words on the badge (Mark, 24 Dec): through Roblox's filter like the club name. Empty = back to the list's.
		local blank=type(value)=="string" and value:match("^%s*$")~=nil
		local text=Data.badgeWords(value)
		if not blank and not text then message="Up to 16 letters, numbers, spaces and . ' & - only."
		elseif os.clock()<(p.badgeTextTime or 0) then
			message=string.format("You can change the words again in %s.",SESSION.secondsWord(math.ceil(p.badgeTextTime-os.clock())))
		else
			p.badgeTextTime=os.clock()+10
			local shown=not blank and filterName(text,player) or nil
			if not blank and not shown then message="Roblox didn't allow those words. Try others."
			else
				p.style.badgeText=shown
				p.badgeTyped=not blank and text or nil
				p.dirty=true
				applied=true
				updateGround(player,true)
				dressKit(player)
				message=blank and "Your own words are off the badge." or "Your words are on the badge."
			end
		end
	elseif action=="groundName" then
		-- your own ground name, typed (Mark 21 Dec): same rules, filter and one try a minute as the club name.
		-- Empty = back to the name picked from the list (STADIUM + ENDING).
		local blank=type(value)=="string" and value:match("^%s*$")~=nil
		local text,why=cleanName(value)
		if not blank and not text then message=why or "Type a name for your ground."
		elseif os.clock()<(p.groundTime or 0) then
			message=string.format("You can rename the ground again in %s.",SESSION.secondsWord(math.ceil(p.groundTime-os.clock())))
		else
			p.groundTime=os.clock()+NAME_WAIT
			local shown=not blank and filterName(text,player) or nil
			if not blank and not shown then message="Roblox didn't allow that name. Try another."
			else
				p.groundName=shown
				p.groundText=not blank and text or nil
				p.dirty=true
				applied=true
				updateGround(player,true)
				local what=blank and "Ground name back to "..Data.venue(p.style,p.clubName).."." or "Ground renamed."
				if p.canSave then message=what..(saveProfile(player,p) and " Saved." or " Save not confirmed.")
				else message=what.." (This session only: saving is off.)" end
			end
		end
	elseif action=="celebPick" then
		-- the celebration your scorer does in the 3D match view
		if not celebKnown(value) or not ownsCeleb(p,value) then message="You haven't unlocked that celebration yet."
		else
			if p.celebs.pick~=value then p.celebs.pick=value p.dirty=true end
			applied=true
			message=(Celebs and Celebs.BY_KEY[value] and Celebs.BY_KEY[value].name or "That celebration").." picked."
		end
	elseif action=="celebHis" then
		applied,message=ownCeleb.pick(p,value)
	elseif action=="celebWant" then
		-- the locked one you'd like to buy (the Robux fast forward gives you this one)
		if not celebKnown(value) or not Celebs then message="That isn't a celebration."
		elseif isFinale(value) then message="THE GRAND FINALE can't be bought: collect all "..#Celebs.MOVES.." to get it."
		elseif ownsCeleb(p,value) then message="You already have that one."
		else
			p.celebs.want=value
			p.dirty=true
			applied=true
		end
	elseif action=="meRole" then
		-- YOUR PLAYER: where you play. Free until your first match, then once a week.
		local me=p.me
		local wait=meWait(p)
		if type(value)~="string" or not Data.ROLE_LINE[value] then message="Pick a position."
		elseif value==me.role and me.picked then message="You already play "..value.."."
		elseif wait>0 and value~=me.role then message="You can change position again in "..waitText(wait).."."
		else
			if me.picked and me.matches>0 then me.changedAt=os.time() end
			me.role=value
			me.picked=true
			refreshMe(p)
			local out=injured(p,p.meKey)
			me.toPlace=out and (me.always or table.find(p.team.slots,p.meKey)~=nil) or nil
			local line=placeMe(p)
			if me.toPlace then line="You're out for now: you'll play there when you're back." end
			p.dirty=true
			applied=true
			fillSeats.later(player,p)
			message="You play "..string.upper(Data.ROLE_NAMES[value]).." ("..value..")!"..(line and ("  "..line) or "")
		end
	elseif action=="meAlways" then
		-- "always pick me": AUTO PICK puts you in even when someone's better
		if type(value)~="boolean" then message="Choose on or off."
		else
			p.me.always=value
			p.dirty=true
			applied=true
			if value and injured(p,p.meKey) then p.me.toPlace=true end -- (he comes in when he's back)
			local line=value and placeMe(p) or nil
			if line then fillSeats.later(player,p) end
			message=(value and "AUTO PICK will always pick you." or "AUTO PICK only picks you when you're one of the best.")..(line and ("  "..line) or "")
		end
	elseif action=="meHair" then
		-- looks only
		local ok=false
		for _,h in ipairs(Data.ME_HAIR) do if h.name==value then ok=true end end
		if not ok then message="Pick a hair colour."
		else
			p.me.hair=value
			refreshMe(p)
			p.dirty=true
			applied=true
			message="Looking sharp!"
		end
	elseif action=="next" and Season.advance(s) then
		Season.setup(s,Data.CLUBS,p.clubName)
		p.dirty=true
	elseif action=="train" then
		local e=Data.academy[s.youth+1]
		if not e then message="Academy complete."
		elseif p.coins<30 then message="Training costs 30 coins."
		else
			p.coins=p.coins-30
			s.youth=s.youth+1
			if s.youth%4~=1 then
				local prev=Data.academy[s.youth-1].key
				for i,k in ipairs(p.team.slots) do if k==prev then p.team.slots[i]=e.key end end
				-- he's the same lad, trained up: his XP comes with him
				if p.xp[prev] then
					p.xp[e.key]=math.min(Data.XP_LEVELS[Data.MAX_LEVEL],(p.xp[e.key] or 0)+p.xp[prev])
					p.xp[prev]=nil
				end
				if HALL then HALL.move(p,prev,e.key) ownCeleb.move(p,prev,e.key) end
			end
			award(p,e.key)
			fillSeats.later(player,p)
			message=e.player.name.." trained to "..e.player.ovr
		end
	elseif action=="scout" then
		-- SCOUT THE NEXT OPPONENT: once per fixture, SCOUT_PRICE coins (testers free)
		local key=SCOUT_KEY(p)
		local price=p.tester and 0 or SCOUT_PRICE
		if not key then message="No match to scout just now."
		elseif p.scouted==key then applied=true
		elseif p.coins<price then message="Scouting costs "..price.." coins. Play a match to earn some!"
		else
			p.coins=p.coins-price
			p.scouted=key
			p.dirty=true
			applied=true
			message="Your scout's report is in!"
		end
	elseif action=="scoutProspect" then
		-- SEND THE SCOUT: PROSPECT_PRICE coins, he finds a brand-new young prospect (stage 1 card;
		-- name, position, rating and potential all come from the seed, see Data.prospect)
		local price=p.tester and 0 or PROSPECT_PRICE
		local count=0
		for k,rec in pairs(p.collection) do if rec.count>0 and Data.BY_KEY[k] and Data.BY_KEY[k].prospect then count+=1 end end
		if count>=PROSPECT_MAX then message="Your academy's full ("..PROSPECT_MAX.." prospects). Sell or swap one first."
		elseif p.coins<price then message="Sending the scout costs "..price.." coins. Play a match to earn some!"
		else
			local key
			for _=1,20 do
				local k=Data.prospectKey(math.random(1,999999),1)
				if not p.collection[k] then key=k break end
			end
			if key then
				p.coins=p.coins-price
				award(p,key)
				local e=Data.BY_KEY[key]
				applied=true
				message=string.format("Your scout found %s! %s, rated %d now, POTENTIAL %d.",e.player.name,e.player.pos,e.player.ovr,e.prospect.potential)
			else message="Your scout came back empty-handed. Try again." end
		end
	elseif action=="sellProspect" then
		-- sell a prospect: worth more the better he is now and the higher his potential (Data.prospectValue)
		local e=type(value)=="string" and Data.BY_KEY[value]
		local rec=e and e.prospect and p.collection[value]
		if not rec or rec.count<1 then message="You haven't got him."
		elseif table.find(p.team.slots,value) then message="He's in your team. Pick someone else first."
		elseif offers[player]==value then message="He's listed for a swap. Take him off first."
		else
			local worth=Data.prospectValue(e)
			rec.count-=1
			if rec.count<=0 then p.collection[value]=nil end
			p.xp[value]=nil
			p.coins+=worth
			p.dirty=true
			applied=true
			message=string.format("Sold %s for %d coins.",e.player.name,worth)
		end
	elseif action=="market" then
		applied=true -- just look: the list comes back with every answer
	elseif action=="marketBuy" then
		message,applied=marketBuy(player,p,value)
	elseif action=="marketRefresh" then
		message,applied=marketRefresh(player,p)
	elseif action=="sell" or action=="sellall" then
		-- sell spare copies for coins: you always keep one, and the spare
		-- you've listed for a swap stays put
		local function price(k,shiny,level)
			local e=Data.BY_KEY[k]
			return (SELL_PRICES[e.stars] or 2)*(shiny and 2 or 1)+SELL_PER_LEVEL*((level or 1)-1)
		end
		-- Levels: a sticker's XP stays on the copy you keep, so the spare sold is
		-- always a plain un-levelled one (level 1 below). If a levelled copy is
		-- ever sold, pass its level to price() for SELL_PER_LEVEL more per level.
		local function sellOne(k)
			local rec=p.collection[k]
			local e=Data.BY_KEY[k]
			if not rec or not e or e.youth or e.gold or rec.count<=1 then return 0 end
			-- the one on the swap board is a plain copy: it stays, and so does the one you always keep
			if offers[player]==k and (rec.count<=2 or rec.count-rec.shiny<=1) then return 0 end
			local shiny=rec.count<=rec.shiny -- sell a plain copy first if there is one
			local earned=price(k,shiny,1) -- a spare, never the levelled copy you keep
			rec.count=rec.count-1
			if shiny then rec.shiny=rec.shiny-1 end
			rec.shiny=math.min(rec.shiny,rec.count)
			return earned
		end
		local total,sold=0,0
		if action=="sell" and type(value)=="string" then
			local got=sellOne(value)
			if got>0 then total,sold=got,1 end
		elseif action=="sellall" then
			for k in pairs(p.collection) do
				while true do
					local got=sellOne(k)
					if got==0 then break end
					total,sold=total+got,sold+1
				end
			end
		end
		if sold>0 then
			p.coins=p.coins+total
			p.dirty=true
			message=string.format("Sold %d spare sticker%s for %d coins.",sold,sold==1 and "" or "s",total)
		else
			message="No spares to sell. You always keep one of each."
		end
	elseif (action=="post" or action=="request" or action=="accept") and swapBlocked(p) then
		message=SWAP_BLOCKED
	elseif action=="buy" and type(value)=="string" then
		local item,isPass
		for _,x in ipairs(Data.SHOP.products) do if x.key==value then item=x end end
		for _,x in ipairs(Data.SHOP.passes) do if x.key==value then item,isPass=x,true end end
		local celebItem=Data.SHOP.celebration
		if celebItem and value==celebItem.key then item=celebItem end
		if item and item.retired then item=nil end -- packs are coins only now
		if not item then message="That isn't in the shop."
		elseif item==celebItem and not nextCeleb(p,true) then message="You've unlocked every celebration already!"
		elseif item==celebItem and isTester(player) then
			-- free for the boys: the wanted one (or the next locked one)
			local mv=nextCeleb(p,true)
			giveCeleb(p,mv)
			message=mv.name.." unlocked. On the house!"
		elseif item==celebItem and item.id==0 then message="That isn't in the shop yet."
		elseif isTester(player) then
			-- the boys get it free: no Robux asked
			if isPass then
				p.passes[item.key] = true
				if item.key == "pitch" then buildGround(player) end
			else
				p.packs += item.packs or 0
				p.coins += item.coins or 0
			end
			p.dirty = true
			message = item.name .. " added. On the house!"
		elseif isPass then
			if p.passes[item.key] then message="You already have "..item.name.."."
			else MarketplaceService:PromptGamePassPurchase(player,item.id) end
		elseif item.random and not p.randomOk then message="Sorry, packs and coins for Robux aren't available where you live."
		elseif not p.canSave then message="Saving is off just now, so the shop is closed. Try again later."
		else MarketplaceService:PromptProductPurchase(player,item.id) end
	elseif action=="post" and type(value)=="string" and spare(p,value) then
		cancel(player)
		offers[player]=value
		message="Spare listed. Refresh to see requests."
	elseif action=="cancel" then cancel(player)
	elseif (action=="request" or action=="accept") and type(value)=="table" then
		local other=type(value.id)=="number" and value.id%1==0 and math.abs(value.id)<2^53 and Players:GetPlayerByUserId(value.id)
		local q=profiles[other]
		local give,take=offers[player],offers[other]
		if q and swapBlocked(q) then message="That player can't swap stickers where they live."
		elseif Trade.rules and give and take and not Trade.rules.likeForLike(Data.BY_KEY[give],Data.BY_KEY[take]) then
			message="NOT A FAIR SWAP: like for like only (a 4-star for a 4-star, a LEGEND for a LEGEND)."
		elseif q and q.canSave and not q.writing and other~=player and give and take and give~=take and give==value.give and take==value.take and spare(p,give) and spare(q,take) then
			if action=="request" and not requests[other] then
				requests[other]={sender=player,give=give,take=take}
				NoticeEvent:FireClient(other,player.Name.." wants to swap. Open MARKET > TRADE & SELL to review.")
				message="Request sent."
			elseif action=="accept" and requests[player] and requests[player].sender==other and requests[player].give==take and requests[player].take==give then
				cancel(player)
				cancel(other)
				message=swap(player,p,other,q,give,take)
				for _,line in ipairs(checkGold(p)) do message=message.."  "..line end
				for _,line in ipairs(checkGold(q)) do NoticeEvent:FireClient(other,line) end
				if profiles[other]==q then
					StateChanged:FireClient(other,stateFor(q))
					NoticeEvent:FireClient(other,message)
				end
			else message="Request unavailable. Refresh the board." end
		else message="Offer changed. Refresh the board." end
	end
	if Missions and applied then
		if action=="marketBuy" then missionStep(player,p,"market-buy") end
		-- "Show off a celebration": step 1 = pick one (then a goal in a match is step 2)
		if (action=="celebPick" or action=="celebHis" and value.move) and Missions.progressOf(p,"celebrate")==0 then missionStep(player,p,"celebrate") end
	end
	if Ach then
		if action=="marketBuy" and applied then p.stats.marketBuys+=1 end -- SHOPAHOLIC
		achieve(player,p) -- kit, club name, gold stars from the market or a swap...
	end
	local board={}
	for owner,key in pairs(offers) do
		if owner~=player and profiles[owner] then
			table.insert(board,{name=owner.Name,id=owner.UserId,key=key,incoming=requests[player]~=nil and requests[player].sender==owner})
		end
	end
	return {state=stateFor(p),board=board,mine=offers[player],message=message,applied=applied==true,market=marketState(player,p)}
end

-- Your player-manager card takes your Roblox avatar's skin colour (head colour). Saved, so a
-- failed look-up keeps the last one (or the default tan).
local function readSkin(player, profile)
	local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(player.UserId) end)
	local c = ok and desc and desc.HeadColor
	if not c then return false end
	local rgb = { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	local old = profile.me.skin
	if old and old[1] == rgb[1] and old[2] == rgb[2] and old[3] == rgb[3] then return false end
	profile.me.skin = rgb
	profile.dirty = true
	refreshMe(profile)
	return true
end

-- JOINING AND LEAVING
------------------------------------------------------------
-- What Roblox's rules allow this player, and which shop passes they own. If Roblox can't be
-- asked, play safe: no Robux packs or coins, and no swapping once they've paid.
local function checkShop(player, profile)
	local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
	profile.randomOk = ok and type(info) == "table" and info.ArePaidRandomItemsRestricted == false
	profile.tradeOk = ok and type(info) == "table" and info.IsPaidItemTradingAllowed == true
	for _, pass in ipairs(Data.SHOP.passes) do
		local asked, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
		profile.passes[pass.key] = (asked and owns) or nil
	end
	if isTester(player) then
		-- testers: every pass unlocked, and the shop works for them wherever they live
		for _, pass in ipairs(Data.SHOP.passes) do
			profile.passes[pass.key] = true
		end
		profile.randomOk = true
	end
end

local function onJoin(player)
	local profile = loadProfile(player)
	checkShop(player, profile)
	if player.Parent then
		profiles[player] = profile
		SESSION.step(player, profile, 1)
		-- take the SESSION LOCK now: before this the first save came 30 s in (autosave), so a server hop in the first
		-- 30 s wasn't covered: lost progress, and saving off for the whole next session (tests/sessionlock.lua)
		task.spawn(function()
			saveProfile(player, profile, true)
			profile.savedAt = nil -- this one doesn't use up the player's own "save now" (one per 10 s)
		end)
		StateChanged:FireClient(player, stateFor(profile))
		for _, line in ipairs(profile.goldNews or {}) do
			NoticeEvent:FireClient(player, line)
		end
		if profile.leftNews then -- he left his last match half way: told once
			NoticeEvent:FireClient(player, profile.leftNews)
			profile.leftNews = nil
			profile.dirty = true
		end
		local sn = profile.seasonNews
		if sn and #sn > 0 then -- one card of its own, after the streak card (a corner notice was hidden behind it)
			if AchievementEvent then
				AchievementEvent:FireClient(player, { summary = true, season = true, won = sn.won, lines = { table.unpack(sn) } })
			else
				for _, line in ipairs(sn) do NoticeEvent:FireClient(player, line) end
			end
		end
		claimPlot(player)
		watchKit(player)
		claimStreak(player, profile)
		if Comp and profile.cl then Comp.joined(player, profile) end
		if Trade.server then Trade.server.joined(player, profile) end -- anything held when a server stopped mid-trade
		-- achievements the save already proves: an old save's first time gets one summary card
		if achieve(player, profile, profile.achRetro) > 0 then StateChanged:FireClient(player, stateFor(profile)) end
		profile.achRetro = nil
		task.spawn(function()
			if readSkin(player, profile) and profiles[player] == profile then
				StateChanged:FireClient(player, stateFor(profile))
			end
		end)
	end
end

------------------------------------------------------------
-- ROBUX SHOP: Roblox calls ProcessReceipt for every purchase (again and again until it
-- hears PurchaseGranted). Each receipt is handed over once, and only once it is saved.
------------------------------------------------------------
local PRODUCT = {}
for _, item in ipairs(Data.SHOP.products) do PRODUCT[item.id] = item end
-- Unlock a Celebration (looks only): id 0 until the product is made
local CELEB_PRODUCT = Data.SHOP.celebration
if CELEB_PRODUCT and CELEB_PRODUCT.id ~= 0 then PRODUCT[CELEB_PRODUCT.id] = CELEB_PRODUCT end

MarketplaceService.ProcessReceipt = function(receipt)
	-- LOOKS SHOP products (src/LooksServer.lua) first; nil = not one of its products
	local looksModule = script.Parent:FindFirstChild("LooksServer")
	if looksModule then
		local ok, decision = pcall(function() return require(looksModule).receipt(receipt) end)
		if ok and decision then return decision end
		if not ok then warn("[Looks] " .. tostring(decision)) end
	end
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local p = player and profiles[player]
	local item = PRODUCT[receipt.ProductId]
	if not p or not item or not p.canSave then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox tries again next time they join
	end
	if table.find(p.receipts, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local wasPaid = p.paid
	-- a celebration: the one they asked for, or the next locked one. Not a random item and
	-- not a sticker, so it doesn't mark them as paid (that's only for swapping rules).
	local celeb = item == CELEB_PRODUCT and nextCeleb(p, true) or nil
	local wasWanted = p.celebs.want
	if celeb then giveCeleb(p, celeb) end
	p.packs += item.packs or 0
	p.coins += item.coins or 0
	table.insert(p.receipts, receipt.PurchaseId)
	while #p.receipts > 50 do table.remove(p.receipts, 1) end
	if item ~= CELEB_PRODUCT then p.paid = true end
	p.dirty = true
	if saveProfile(player, p, true) then
		StateChanged:FireClient(player, stateFor(p))
		if item == CELEB_PRODUCT then
			NoticeEvent:FireClient(player, celeb and ("Thanks! New celebration: " .. celeb.name .. "!") or "Thanks! You already had every celebration.")
		else
			NoticeEvent:FireClient(player, "Thanks! " .. item.name .. " added.")
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- not saved: take it back, and Roblox will try again later
	if celeb then
		p.celebs.owned[celeb.key] = nil
		p.celebs.want = wasWanted
	end
	p.packs = math.max(0, p.packs - (item.packs or 0))
	p.coins = math.max(0, p.coins - (item.coins or 0))
	local at = table.find(p.receipts, receipt.PurchaseId)
	if at then table.remove(p.receipts, at) end
	p.paid = wasPaid
	StateChanged:FireClient(player, stateFor(p))
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	local p = profiles[player]
	if not bought or not p then return end
	for _, pass in ipairs(Data.SHOP.passes) do
		if pass.id == passId then
			p.passes[pass.key] = true
			if pass.key == "pitch" then buildGround(player) end
			StateChanged:FireClient(player, stateFor(p))
			NoticeEvent:FireClient(player, "Thanks! " .. pass.name .. " unlocked.")
		end
	end
end)

------------------------------------------------------------
-- COMPETITIONS: server cups and the weekly Champions League (src/Competitions.lua)
------------------------------------------------------------
-- League Arch's display. The league-arch branch adds setArch(title, home, away, score, status)
-- (status "NEXT FINAL", "LIVE", "FULL TIME" or "" for idle); until then this does nothing.
-- After merging, setArch must be defined above this point (a local or a global).
local function archShow(title, home, away, score, status)
	if setArch then
		local ok, err = pcall(setArch, title, home, away, score, status)
		if not ok then warn("[Competitions] setArch: " .. tostring(err)) end
	end
end

-- your saved team as it takes the field now (testers' TESTER_EDGE as in any match)
local function teamFor(player)
	local profile = profiles[player]
	if not profile or not profile.team then return nil end
	local t = myTeamForMatch(profile)
	t.isPlayer = true
	if isTester(player) then t.edge = TESTER_EDGE end
	return t
end
-- what other servers need to play your team when you're not on: keys, levels, style, badge
local function snapshot(player)
	local p = profiles[player]
	if not p or not p.team then return nil end
	local levels = {}
	for i, key in ipairs(p.team.slots) do levels[i] = levelOf(p, key) end
	return { id = player.UserId, name = p.clubName, style = p.style, formation = p.team.formation,
		teamStyle = p.team.style, slots = table.clone(p.team.slots), levels = levels, at = os.time(),
		me = p.me and meInfo(p) or nil } -- your own card, so other servers can build him
end
-- a snapshot back into a team for MatchEngine (fresh legs, no injuries). nil if it's broken.
local function teamFromSnapshot(snap)
	local shape = Data.parseFormation(snap.formation)
	if not shape or type(snap.slots) ~= "table" or #snap.slots ~= 11 then return nil end
	local style = Data.style(snap.style)
	local lineup, squad = {}, {}
	for i, key in ipairs(snap.slots) do
		local e = Data.BY_KEY[key]
		if Data.isMe(key) then
			-- a player-manager is built from the snapshot (he may not be on this server)
			local info = type(snap.me) == "table" and snap.me
			e = info and Data.ME_PREFIX .. math.floor(tonumber(info.id) or 0) == key and Data.meEntry(info) or nil
		end
		if not e then return nil end
		local level = math.clamp(math.floor(tonumber(snap.levels and snap.levels[i]) or 1), 1, Data.MAX_LEVEL)
		local p = boosted(e.player, level)
		lineup[i] = { player = p, line = Data.lineFor(shape, i), role = Data.roleFor(shape, i), key = key, fitness = 100 }
		squad[i] = p
	end
	return { name = tostring(snap.name or "Club"), formation = snap.formation, style = Data.cleanStyle(snap.teamStyle),
		kit = Data.strip(style, "home"), awayKit = Data.strip(style, "away"), keeperKit = Data.strip(style, "keeper"),
		crest = style, squad = squad, lineup = lineup, cover = {}, isPlayer = true,
		edge = TESTERS_ON and TESTERS[tonumber(snap.id) or 0] and TESTER_EDGE or nil }
end
-- league clubs, weakest first (the wee local ones fill a server cup)
local clubsByStrength = {}
do
	local rated = {}
	for i, c in ipairs(Data.CLUBS) do rated[i] = { club = c, rating = strength(Engine.pickXI(c.squad, c.formation)) } end
	table.sort(rated, function(a, b) return a.rating < b.rating end)
	for i, x in ipairs(rated) do clubsByStrength[i] = x.club end
end
if Comp then
	local ok, err = pcall(Comp.start, {
		Data = Data, Engine = Engine, Players = Players, remotes = remotes, profiles = profiles,
		DataStoreService = store and DataStoreService or nil, -- saving off = no Champions League
		isStudio = game:GetService("RunService"):IsStudio(),
		teamFor = teamFor, snapshot = snapshot, teamFromSnapshot = teamFromSnapshot,
		giveXP = giveXP, sheet = sheet, strength = strength, stateFor = stateFor,
		clubsByStrength = clubsByStrength, arch = archShow,
		-- A SERVER CUP TIE PLAYED LIVE. tieBusy: something else is on his screen. tieSolo: against the computer (it runs foe's
		-- team: a wee club, or a player who isn't there). tieDuel: two players, one match. cup = { contest, done(r) -> his extra }
		-- for tieSolo, { contest, settle(D) } for tieDuel. Both give back the match, or nil if it couldn't start.
		tieBusy = function(player)
			local p = profiles[player]
			return not p or p.live ~= nil or p.duel ~= nil or p.opening == true or (Trade.server ~= nil and Trade.server._trades[player] ~= nil)
		end,
		tieSolo = function(player, foe, cup)
			local p = profiles[player]
			if not p or p.live or p.duel then return nil end
			local mine = teamFor(player)
			if not mine then return nil end
			local m = Engine.startMatch(mine, foe)
			m.knockout = true
			m.youShoot, m.youSave, m.youChoose = "home", "home", "home"
			m.shotsLeft, m.savesLeft, m.choicesLeft = Engine.YOUR_SHOTS, Engine.YOUR_SAVES, Engine.CHOICES
			Engine.playTo(m, MATCH_STEP)
			p.live = { m = m, mine = mine, opponent = foe, atHome = true, started = os.clock(), ownerName = player.DisplayName, interactive = true,
				weather = "SUN", cupTie = cup, ratings = { home = strength(m.sides[1].xi), away = strength(m.sides[2].xi) } }
			ChallengeResultEvent:FireClient(player, respond(player, p))
			return m
		end,
		tieDuel = function(a, b, cup)
			if not DuelHook then return nil end
			local D = DuelHook.begin(a, b, nil, cup)
			return D and D.m
		end,
		-- it's gone on too long and the others are waiting: the computer finishes it
		tieStop = function(player, m)
			local p = profiles[player]
			if not p then return end
			if p.live and p.live.m == m then fullTime(player, p) elseif p.duel and p.duel.m == m then DuelHook.playOut(p.duel) end
		end,
		saveNow = function(player, p) return saveProfile(player, p, true) end, -- a prize kept while away: saved at once
		notice = function(player, msg) NoticeEvent:FireClient(player, msg) end,
		pushState = function(player)
			local p = profiles[player]
			if p then
				achieve(player, p) -- a Server Cup or Champions League prize may have earned one
				StateChanged:FireClient(player, stateFor(p))
				-- a new trophy goes in the cabinet at your ground
				local t, g = p.trophies or {}, groundModel[player]
				local nowWon = (t.serverCups or 0) + (t.championsLeagues or 0)
				if g and g:GetAttribute("Trophies") ~= nil and g:GetAttribute("Trophies") ~= nowWon then
					local more = nowWon > (g:GetAttribute("Trophies") or 0)
					buildGround(player)
					if Streets and more then -- GPT's open-top bus parade with the new trophy (looks only)
						pcall(Streets.parade, groundModel[player], { kit = Data.strip(p.style, "home"), badge = Badge.key(p.style) })
					end
				end
			end
		end,
		-- Champions League: how far you got (QF, SF, F, W), for the BIG NIGHT achievement
		clFinish = function(player, p, finish)
			if Ach and p.stats and (finish == "F" or finish == "W") then p.stats.clFinals += 1 end
		end,
	})
	if not ok then
		warn("[Stickers] Competitions didn't start: " .. tostring(err))
		Comp = nil
	end
end

if Trade.server then
	local ok, err = pcall(Trade.server.start, {
		Data = Data, Rules = Trade.rules, Players = Players, remotes = remotes, profiles = profiles,
		saving = store ~= nil, decision = store and decision or nil, newId = uniqueId,
		save = function(player, p) p.dirty = true return saveProfile(player, p, true) end,
		listed = function(player) return offers[player] end, -- the MARKET board's listed spare is kept
		swapBlocked = swapBlocked, SWAP_BLOCKED = SWAP_BLOCKED, checkGold = checkGold,
		notice = function(player, msg) NoticeEvent:FireClient(player, msg) end,
		pushState = function(player)
			local p = profiles[player]
			if p then StateChanged:FireClient(player, stateFor(p)) end
		end,
	})
	if not ok then
		warn("[Stickers] Face-to-face trading didn't start: " .. tostring(err))
		Trade.server = nil
	end
end
-- LIVE MATCH ON YOUR REAL PITCH (src/LivePitchServer.lua, ModuleScript in ServerScriptService; missing = off).
-- A global (LivePitchHook), not a local: this chunk is at Luau's 200-local limit. respond() calls it.
;(function()
	local module = script.Parent:FindFirstChild("LivePitchServer")
	if not module then return end
	local ok, err = pcall(function()
		LivePitchHook = require(module).start({
			Players = Players, remotes = remotes,
			groundOf = function(player)
				local plot = plotOf[player]
				if not plot or not groundModel[player] then return nil end
				return PLOT_ORIGINS[plot], plot >= 4 and ReplicatedStorage:FindFirstChild("TownArt") ~= nil -- as buildGround
			end,
			celebOf = function(player)
				local p = profiles[player]
				return p and p.celebs and p.celebs.pick or nil
			end,
			ownCelebsOf = function(player) -- { [player's name] = his own celebration }
				local p, out = profiles[player], {}
				for key, move in pairs(p and p.celebs and ownCeleb.list(p) or {}) do out[Data.BY_KEY[key].player.name] = move end
				return out
			end,
			liveOf = function(player)
				local p = profiles[player]
				return p and p.live
			end,
			finalOf = function(player)
				local p = profiles[player]
				local h = p and p.history and p.history[1]
				return h and { h.scored, h.conceded } or nil
			end,
			stream = function(player, at) -- TICKETS: a fan's device needs that ground, wherever he's standing
				task.spawn(function() pcall(function() player:RequestStreamAroundAsync(at, 5) end) end)
			end,
		})
	end)
	if not ok then
		LivePitchHook = nil
		warn("[Stickers] Live pitch didn't start: " .. tostring(err))
	end
end)()

-- PLAYER V PLAYER, LIVE (src/DuelServer.lua, ModuleScript in ServerScriptService; missing = challenges in one go).
-- A global (DuelHook), like LivePitchHook: this chunk is at Luau's 200-local limit.
;(function()
	local module = script.Parent:FindFirstChild("DuelServer")
	if not module then return end
	local ok, err = pcall(function()
		DuelHook = require(module).start({
			Engine = Engine, profiles = profiles, remotes = remotes, STEP = MATCH_STEP, tooSoon = tooSoon, payload = payload, state = stateFor,
			changes = function(...) applyChanges(...) end,
			later = task.delay,
			-- TICKETS to watch a match between two players
			pitch = LivePitchHook, everyone = function() return Players:GetPlayers() end,
			push = function(player)
				local p = profiles[player]
				if p then StateChanged:FireClient(player, stateFor(p)) end
			end,
			notice = function(player, words) if player.Parent then NoticeEvent:FireClient(player, words) end end,
			show = function(player, out) ChallengeResultEvent:FireClient(player, out) end,
			trading = function(player) return Trade.server ~= nil and Trade.server._trades[player] ~= nil end,
			bench = function(profile, m, side)
				local s, names = m.sides[side == "away" and 2 or 1], {}
				for _, list in ipairs({ s.xi, s.off }) do
					for _, e in ipairs(list) do names[e.player.name] = true end
				end
				return benchFor(profile, names)
			end,
			-- the match itself: the visitor is the engine's "home" (as in every challenge), at the owner's ground
			kickOff = function(visitor, vp, owner, op)
				local theirs = myTeamForMatch(op)
				theirs.stadium = venueFor(op, owner.DisplayName, strength(theirs.lineup))
				theirs.isPlayer = true
				if isTester(owner) then theirs.edge = TESTER_EDGE end
				local live = kickOff(visitor, vp, theirs, false)
				vp.live = nil -- it's vp.duel's now
				SESSION.kickedOff(visitor, vp)
				SESSION.kickedOff(owner, op)
				-- both screens show the same kits: the owner's home strip and the visitor's away one
				live.visiting, live.mine.visiting = true, true
				return live, { m = live.m, mine = theirs, opponent = live.mine, atHome = true, ownerName = owner.DisplayName, weather = live.weather }
			end,
			settle = function(D) return challenge(D.home.player, D.away.player, D) end,
			-- PENALTY SHOOTOUT: the same two teams, nothing played; a few coins, and a shootout record v each other (in the derby record)
			find = function(id) return Players:GetPlayerByUserId(id) end,
			near = function(a, b, studs)
				local x, y = a.Character and a.Character:FindFirstChild("HumanoidRootPart"), b.Character and b.Character:FindFirstChild("HumanoidRootPart")
				return x ~= nil and y ~= nil and (x.Position - y.Position).Magnitude <= studs
			end,
			pensOff = function(visitor, vp, owner, op)
				local mine, theirs = myTeamForMatch(vp), myTeamForMatch(op)
				theirs.stadium = venueFor(op, owner.DisplayName, strength(theirs.lineup))
				theirs.isPlayer, mine.visiting = true, true
				local m = Engine.startMatch(mine, theirs)
				return { m = m, mine = mine, opponent = theirs, visiting = true, atHome = false, ownerName = visitor.DisplayName, weather = "SUN" },
					{ m = m, mine = theirs, opponent = mine, atHome = true, ownerName = owner.DisplayName, weather = "SUN" }
			end,
			-- AGAINST THE COMPUTER: a club about as good as he is, better with every win in a row; never the same one twice running
			soloOff = function(player, profile)
				local mine = myTeamForMatch(profile)
				local want = strength(mine.lineup) - 4 + 1.5 * math.min(profile.solo.run, 10)
				local list = {}
				for _, club in ipairs(Data.CLUBS) do
					if club.name ~= profile.soloFoe then table.insert(list, { club = club, gap = math.abs((FAIR_PAY.ratings[club.name] or 0) - want) }) end
				end
				table.sort(list, function(x, y) if x.gap ~= y.gap then return x.gap < y.gap end return x.club.name < y.club.name end)
				local foe = list[math.random(math.min(6, #list))].club
				profile.soloFoe = foe.name
				return { m = Engine.startMatch(mine, foe), mine = mine, opponent = foe, atHome = true, ownerName = player.DisplayName, weather = "SUN" }
			end,
			soloSettle = function(profile, won, left) -- left = he shut the game: a loss with no coins
				local WIN, LOSE, PAID = 20, 10, 5 -- the same coins as one against another player, 5 a day
				local s, today = profile.solo, derbyToday()
				if s.day ~= today then s.day, s.paid = today, 0 end
				local coins = not left and s.paid < PAID and (won and WIN or LOSE) or 0
				if not left then s.paid += 1 end
				local was = s.best
				if won then
					s.w, s.run = s.w + 1, s.run + 1
					s.best = math.max(s.best, s.run)
				else
					s.l, s.run = s.l + 1, 0
				end
				profile.coins += coins
				profile.dirty = true
				return { coinsEarned = coins, soloRecord = { w = s.w, l = s.l, run = s.run, best = s.best, new = won and s.run > was and s.run > 1 or nil },
					pensNews = coins == 0 and string.format("Shootout coins used up for today (%d a day). Play on for your best run!", PAID) or nil }
			end,
			pensSettle = function(D)
				local WIN, LOSE, PAID = 20, 10, 5 -- coins, and how many shootouts a day v the same player pay (a match win is about 50)
				local out, today = {}, derbyToday()
				local h, a = D.home, D.away
				local hd, ad = derbyWith(h.profile, a.player), derbyWith(a.profile, h.player)
				local paid = 0
				for _, d in ipairs({ hd, ad }) do if d.pday == today then paid = math.max(paid, d.paid or 0) end end
				for side, d in pairs({ home = hd, away = ad }) do
					local p, won = D[side].profile, D.pens.won == side
					local coins = (paid >= PAID or D.quit == side) and 0 or won and WIN or LOSE
					if won then d.pw = (d.pw or 0) + 1 else d.pl = (d.pl or 0) + 1 end
					d.pday, d.paid = today, paid + 1
					p.coins += coins
					p.dirty = true
					out[side] = { coinsEarned = coins, pensRecord = { w = d.pw or 0, l = d.pl or 0, rival = d.name },
						pensNews = coins == 0 and string.format("Shootout coins used up for today (%d a day v %s). Play on for the record!", PAID, d.name) or nil }
				end
				return out
			end,
		})
	end)
	if not ok then
		DuelHook = nil
		warn("[Stickers] Live player matches didn't start: " .. tostring(err))
	end
end)()

Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onJoin, p)
end

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	SESSION.leaving[player.UserId] = true
	SESSION.pending += 1
	-- LEAVE A MATCH AND YOU LOSE IT (Mark, 29 Dec). Unless the whole server's shutting down (an update): Roblox says so within a
	-- moment, so wait for that first. The last player leaving shuts the server too, but that IS him leaving (BindToClose, below)
	if profile and (profile.live or profile.duel) and not SESSION.closing then task.wait(1) end
	local closing = SESSION.closing == true
	if profile and DuelHook then -- a live match against another player: finished and paid first
		local ok, told = pcall(DuelHook.leaving, player, closing)
		if ok and told then profile.leftNews = told end
	end
	if profile and profile.live then
		local m = profile.live.m
		if profile.live.first and not closing then SESSION.leftFirst(player, profile) end
		-- HIS VERY FIRST MATCH doesn't count if he leaves it (Mark, 1 Jan: "Yes, stop it"; a 3-0 defeat is a poor welcome back):
		-- as if it never kicked off, so it's his first match again next time. (A Server Cup tie has other players waiting on it.)
		if profile.live.first and not closing and not profile.live.cupTie then
			profile.live, profile.dirty = nil, true
			profile.leftNews = "No harm done: your first match is still waiting for you!"
		else
			pcall(fullTime, player, profile, not closing)
		end
		if m.forfeit then
			local r = Engine.result(m)
			profile.leftNews = string.format("You left your last match, so it counts as a %s.",
				r.pens and "defeat on penalties" or string.format("%d-%d defeat", r.awayGoals, r.homeGoals))
		end
	end
	freePlot(player)
	if profile and Trade.server then pcall(Trade.server.leaving, player, profile) end -- held cards go back before the save
	if profile and Comp and profile.cl then
		Comp.leaving(player, profile) -- this week's points and team, for the Champions League
	end
	if profile then
		profiles[player] = nil
		pcall(saveProfile, player, profile, true, true) -- true, true = save now and let go of the lock
		if HALL then pcall(HALL.submit, player.UserId, profile, Data, true) end -- the hall's boards, one last time
	end
	-- his card goes with him (snapshots carry their own copy), unless he's already back on
	local back = false
	for _, other in pairs(profiles) do
		if other.me and other.me.id == player.UserId then back = true end
	end
	if not back then Data.forgetMe(player.UserId) end
	SESSION.leaving[player.UserId] = nil
	SESSION.pending -= 1
end)

game:BindToClose(function(reason)
	SESSION.closing = reason ~= Enum.CloseReason.ServerEmpty -- (everybody's gone: whoever left, left)
	local waiting = 0
	for player, profile in pairs(profiles) do
		if SESSION.leaving[player.UserId] then continue end -- (his own leave-save is on its way: waited for below)
		waiting += 1
		task.spawn(function()
			pcall(saveProfile, player, profile, true, true)
			waiting -= 1
		end)
	end
	local started = os.clock()
	while (waiting > 0 or SESSION.pending > 0) and os.clock() - started < 25 do -- (a player's leave-save still going)
		task.wait(0.2)
	end
end)

-- CROSSBAR CHALLENGE and the kick-about pitch, by West Park (src/Crossbar.lua, ModuleScript in ReplicatedStorage)
SESSION.busy = function(player) -- in a match, a player v player game or a trade (TownLife asks too)
	local p = profiles[player]
	return not p or p.live ~= nil or p.duel ~= nil or Trade.server ~= nil and Trade.server._trades[player] ~= nil
end
;(function()
	if not FAIR_PAY.crossbar then warn("[Stickers] No Crossbar module: no crossbar challenge.") return end
	local ok, err = pcall(FAIR_PAY.crossbar.server, {
		Players = Players, remotes = remotes, profiles = profiles, day = derbyToday,
		busy = SESSION.busy,
		push = function(player)
			local p = profiles[player]
			if p then StateChanged:FireClient(player, stateFor(p)) end
		end,
		notice = function(player, words) NoticeEvent:FireClient(player, words) end,
	})
	if not ok then warn("[Stickers] The crossbar challenge didn't start: " .. tostring(err)) end
end)()

------------------------------------------------------------
-- LOOKS SHOP (src/LooksServer.lua, ModuleScript in ServerScriptService; missing = no looks shop).
-- In its own function so it adds no locals to this chunk.
------------------------------------------------------------
;(function()
	local module = script.Parent:FindFirstChild("LooksServer")
	local ok, LooksServer = pcall(function() return module and require(module) end)
	if not ok or type(LooksServer) ~= "table" then
		warn("[Stickers] No LooksServer module: the looks shop is off. " .. tostring(LooksServer))
		return
	end
	LooksServer.start({
		profiles = profiles,
		save = saveProfile,
		rebuild = function(player) updateGround(player, true) end,
		stateChanged = function(player, profile) StateChanged:FireClient(player, stateFor(profile)) end,
		notice = function(player, text) NoticeEvent:FireClient(player, text) end,
		isTester = isTester,
		badgeKey = Badge.key,
		upgrades = Builder.UPGRADES,
		remotes = remotes,
	})
end)()

------------------------------------------------------------
-- FEEDBACK (src/FeedbackServer.lua, ModuleScript in ServerScriptService; missing = no feedback).
-- Ideas, wants and bug reports from players, saved in the DataStore Feedback_v1 (key "inbox").
-- In its own function so it adds no locals to this chunk.
------------------------------------------------------------
;(function()
	local module = script.Parent:FindFirstChild("FeedbackServer")
	local ok, FeedbackServer = pcall(function() return module and require(module) end)
	if not ok or type(FeedbackServer) ~= "table" or not FeedbackServer.start then
		warn("[Stickers] No FeedbackServer module: the FEEDBACK button can't send. " .. tostring(FeedbackServer))
		return
	end
	local started, err = pcall(FeedbackServer.start, {
		Players = Players, remotes = remotes,
		DataStoreService = DataStoreService,
		TextService = game:GetService("TextService"),
		HttpService = game:GetService("HttpService"),
		isStudio = game:GetService("RunService"):IsStudio(),
		creatorId = game.CreatorType == Enum.CreatorType.User and game.CreatorId or 0,
		version = game.PlaceVersion,
		info = function(player)
			local p = profiles[player]
			if not p then return nil end
			return { club = p.clubName, level = p.me and Data.meLevelOf(p.me.xp) or 0 }
		end,
	})
	if not started then warn("[Stickers] Feedback didn't start: " .. tostring(err)) end
end)()

------------------------------------------------------------
-- FREE PACK FOR EVERY HOUR PLAYED, AND AUTOSAVE
------------------------------------------------------------
task.spawn(function()
	local sinceSave = 0
	while true do
		task.wait(1)
		sinceSave += 1
		for player, profile in pairs(profiles) do
			if profile.live and os.clock() - profile.live.started > (profile.live.cupTie and not profile.live.cupTie.patient and 150 or HALF_TIME_LIMIT) then -- (the others in the cup are waiting)
				local ok, _, out = pcall(fullTime, player, profile)
				if ok and out then
					StateChanged:FireClient(player, out.state)
					NoticeEvent:FireClient(player, string.format("Your match was finished for you: %s %d - %d %s", out.home, out.homeGoals, out.awayGoals, out.away))
					if out.celebNews then NoticeEvent:FireClient(player, out.celebNews) end
				end
			end
			if profile.streak.day ~= streakDay() then
				claimStreak(player, profile) -- still on at midnight: today's reward
			end
			profile.playSeconds += 1
			if Ach and profile.playSeconds % 5 == 0 and profile.wearKit and (profile.stats.archInKit or 0) == 0 then
				-- DRESSED TO IMPRESS: at League Arch (X 740 and on) wearing your kit
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root and root.Position.X >= ARCH_X then
					profile.stats.archInKit = 1
					if achieve(player, profile) > 0 then StateChanged:FireClient(player, stateFor(profile)) end
				end
			end
			if profile.playSeconds % PACK_EVERY_SECONDS == 0 then
				profile.packs += 1
				profile.dirty = true
				StateChanged:FireClient(player, stateFor(profile))
				NoticeEvent:FireClient(player, "You got a free pack for playing! It's in CARDS.")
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
