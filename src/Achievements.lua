-- Football Sticker Game: ACHIEVEMENTS (definitions and the checker)
-- ModuleScript named exactly `Achievements`, in ReplicatedStorage (the server checks and pays,
-- the client only reads the list to draw the ACHIEVEMENTS screen and the pop-ups).
-- Missing module = no achievements; the rest of the game still runs.
--
-- Everything is earned by playing. Each one pays once (a few coins, a few give a pack).
-- Saved in profile.achievements = { [id] = unix time earned } and profile.stats (counters).
-- Nothing here talks to Roblox: the server passes in what it knows (see Ach.check).

local Ach = {}

-- GIANT KILLER: beat a team whose rating is this much higher than yours. A team's rating is
-- its starting eleven's average overall as they take the field (the same number as the crowd
-- and "strength" use: levels and the player-manager in, 25% off anyone out of position),
-- taken at kick-off. League clubs go from 55.8 (Dungannon Swiftlets) to 85.9 (Not So Real
-- Madrid); the starting lads are about 75. 10 points is about two star levels (a 75 side
-- beating an 86 side: starters win that about 1 in 10). 15 points is a 71 side beating an 86.
Ach.GIANT_GAP = 10
Ach.SUPER_GIANT_GAP = 15
Ach.LAST_GASP_MINUTE = 85

Ach.TIERS = {
	bronze = { name = "BRONZE", rim = { 205, 127, 50 } },
	silver = { name = "SILVER", rim = { 192, 198, 210 } },
	gold = { name = "GOLD", rim = { 255, 200, 40 } },
}

Ach.CATEGORIES = {
	{ id = "goals", name = "GOALS", colour = { 230, 80, 60 } },
	{ id = "defence", name = "DEFENCE", colour = { 50, 120, 210 } },
	{ id = "results", name = "RESULTS", colour = { 40, 160, 90 } },
	{ id = "giant", name = "GIANT KILLERS", colour = { 150, 60, 190 } },
	{ id = "collect", name = "COLLECTING", colour = { 240, 150, 30 } },
	{ id = "club", name = "YOUR CLUB", colour = { 0, 160, 170 } },
	{ id = "comps", name = "COMPETITIONS", colour = { 200, 50, 120 } },
	{ id = "players", name = "PLAYERS", colour = { 90, 100, 220 } },
	{ id = "you", name = "YOUR SHOT / YOUR SAVE", colour = { 120, 140, 40 } },
	{ id = "fun", name = "JUST FOR FUN", colour = { 255, 110, 180 } },
}

-- need: how much of `stat` it takes. stat names a progress value (see Ach.progress).
-- icon: a few plain letters/numbers drawn in the badge until GPT's art is in.
Ach.LIST = {
	-- GOALS
	{ id = "first-goal", name = "First Goal", about = "Your team scores a goal.", cat = "goals", tier = "bronze", coins = 25, stat = "goals", need = 1, icon = "1" },
	{ id = "hat-trick", name = "Hat-trick Hero", about = "One of your players scores 3 in a match.", cat = "goals", tier = "silver", coins = 100, stat = "hatTricks", need = 1, icon = "3" },
	{ id = "goals-100", name = "Goal Machine", about = "Your team scores 100 goals.", cat = "goals", tier = "silver", coins = 150, stat = "goals", need = 100, icon = "100" },
	{ id = "goals-500", name = "Golden Boot", about = "Your team scores 500 goals.", cat = "goals", tier = "gold", coins = 300, packs = 1, stat = "goals", need = 500, icon = "500" },
	-- DEFENCE
	{ id = "clean-sheet", name = "Clean Sheet", about = "Finish a match without letting a goal in.", cat = "defence", tier = "bronze", coins = 25, stat = "cleanSheets", need = 1, icon = "0" },
	{ id = "brick-wall", name = "Brick Wall", about = "Keep 10 clean sheets.", cat = "defence", tier = "silver", coins = 150, stat = "cleanSheets", need = 10, icon = "10" },
	{ id = "fortress", name = "Fortress", about = "Win 5 home matches in a row.", cat = "defence", tier = "gold", coins = 200, stat = "bestHomeWinStreak", need = 5, icon = "H5" },
	-- RESULTS
	{ id = "first-win", name = "First Win", about = "Win a match.", cat = "results", tier = "bronze", coins = 25, stat = "wins", need = 1, icon = "W" },
	{ id = "on-a-roll", name = "On a Roll", about = "Win 5 matches in a row.", cat = "results", tier = "silver", coins = 150, stat = "bestWinStreak", need = 5, icon = "5W" },
	{ id = "thrashing", name = "Thrashing", about = "Win by 5 goals or more.", cat = "results", tier = "silver", coins = 100, stat = "thrashings", need = 1, icon = "+5" },
	{ id = "comeback", name = "Comeback Kings", about = "Win after being 2 goals down.", cat = "results", tier = "gold", coins = 200, stat = "comebacks", need = 1, icon = "CK" },
	{ id = "last-gasp", name = "Last-Gasp", about = "Score the winner in the 85th minute or later.", cat = "results", tier = "silver", coins = 100, stat = "lastGasps", need = 1, icon = "85'" },
	-- GIANT KILLERS (Mark: "if you beat a team 3 times better than you")
	{ id = "giant-killer", name = "GIANT KILLER", about = "Beat a team rated 10 or more above yours.", cat = "giant", tier = "silver", coins = 150, stat = "giantKills", need = 1, icon = "GK" },
	{ id = "super-giant-killer", name = "SUPER GIANT KILLER", about = "Beat a team rated 15 or more above yours.", cat = "giant", tier = "gold", coins = 300, packs = 1, stat = "superGiantKills", need = 1, icon = "SGK" },
	-- COLLECTING
	{ id = "stickers-100", name = "Sticker Collector", about = "Collect 100 stickers.", cat = "collect", tier = "bronze", coins = 50, stat = "cards", need = 100, icon = "100" },
	{ id = "stickers-500", name = "Sticker Hoarder", about = "Collect 500 stickers.", cat = "collect", tier = "silver", coins = 150, stat = "cards", need = 500, icon = "500" },
	{ id = "stickers-1000", name = "Sticker Superstar", about = "Collect 1000 stickers.", cat = "collect", tier = "gold", coins = 300, packs = 1, stat = "cards", need = 1000, icon = "1K" },
	{ id = "first-shiny", name = "Shiny!", about = "Get your first shiny sticker.", cat = "collect", tier = "bronze", coins = 50, stat = "shinies", need = 1, icon = "S" },
	{ id = "first-legend", name = "Living Legend", about = "Get a LEGEND card.", cat = "collect", tier = "gold", coins = 200, stat = "legends", need = 1, icon = "L" },
	{ id = "first-gold-star", name = "Gold Star", about = "Fill a club's whole page to win its gold star.", cat = "collect", tier = "gold", coins = 200, stat = "goldStars", need = 1, icon = "★" },
	-- YOUR CLUB
	{ id = "ground-upgrade", name = "Builder", about = "Buy your first ground upgrade.", cat = "club", tier = "bronze", coins = 50, stat = "upgrades", need = 1, icon = "B" },
	{ id = "max-stands", name = "Sold Out", about = "Build your stands all the way up.", cat = "club", tier = "gold", coins = 300, stat = "stands", need = 1, icon = "SO" },
	{ id = "kit-designer", name = "Kit Designer", about = "Design your own kit.", cat = "club", tier = "bronze", coins = 25, stat = "kit", need = 1, icon = "K" },
	{ id = "club-name", name = "What's in a Name", about = "Give your club its own name.", cat = "club", tier = "bronze", coins = 25, stat = "named", need = 1, icon = "N" },
	-- COMPETITIONS
	{ id = "server-cup", name = "Cup Winners", about = "Win a Server Cup.", cat = "comps", tier = "gold", coins = 300, packs = 1, stat = "serverCups", need = 1, icon = "CUP" },
	{ id = "cl-final", name = "Big Night", about = "Reach a Champions League final.", cat = "comps", tier = "gold", coins = 250, stat = "clFinals", need = 1, icon = "CL" },
	{ id = "derby-win", name = "Derby Day", about = "Win a derby (beat another player's team).", cat = "comps", tier = "bronze", coins = 50, stat = "derbyWins", need = 1, icon = "D" },
	{ id = "derby-10", name = "King of the Derby", about = "Win 10 derbies.", cat = "comps", tier = "silver", coins = 200, stat = "derbyWins", need = 10, icon = "D10" },
	-- PLAYERS
	{ id = "player-lv5", name = "Top of the Class", about = "One of your stickers reaches LV 5.", cat = "players", tier = "silver", coins = 100, stat = "bestLevel", need = 5, icon = "LV5" },
	{ id = "me-lv10", name = "Gaffer on the Pitch", about = "Your player-manager reaches LV 10.", cat = "players", tier = "silver", coins = 150, stat = "meLevel", need = 10, icon = "10" },
	-- YOUR SHOT / YOUR SAVE
	{ id = "shots-10", name = "Sharpshooter", about = "Score 10 of your own shots.", cat = "you", tier = "silver", coins = 100, stat = "shotsScored", need = 10, icon = "SH" },
	{ id = "saves-10", name = "Safe Hands", about = "Make 10 saves as the keeper.", cat = "you", tier = "silver", coins = 100, stat = "savesMade", need = 10, icon = "SV" },
	-- JUST FOR FUN (Mark: "expand that"): daft ones, small rewards
	{ id = "super-sub", name = "SUPER SUB", about = "Off the bench and straight on the scoresheet!", cat = "fun", tier = "bronze", coins = 30, stat = "superSubs", need = 1, icon = "SS" },
	{ id = "full-house", name = "FULL HOUSE", about = "Every upgrade at your ground maxed out. Posh!", cat = "fun", tier = "gold", coins = 50, stat = "allMaxed", need = 1, icon = "FH" },
	{ id = "bench-warmer", name = "BENCH WARMER", about = "Your team won without you. Rude!", cat = "fun", tier = "bronze", coins = 10, stat = "benchWins", need = 1, icon = "BW" },
	{ id = "butterfingers", name = "BUTTERFINGERS", about = "Let in 5 in one match. Someone get the keeper some gloves!", cat = "fun", tier = "bronze", coins = 10, stat = "butterfingers", need = 1, icon = "BF" },
	{ id = "bore-draw", name = "NIL-NIL BORE DRAW", about = "A 0-0. Wake up, everybody!", cat = "fun", tier = "bronze", coins = 10, stat = "boreDraws", need = 1, icon = "0-0" },
	{ id = "goal-fest", name = "GOAL FEST", about = "8 or more goals in one match. Bonkers!", cat = "fun", tier = "silver", coins = 30, stat = "goalFests", need = 1, icon = "8+" },
	{ id = "own-worst-enemy", name = "OWN WORST ENEMY", about = "Lost 5-0 or worse. Shake it off: next match!", cat = "fun", tier = "bronze", coins = 10, stat = "heavyDefeats", need = 1, icon = "OW" },
	{ id = "last-minute-larry", name = "LAST-MINUTE LARRY", about = "Score in the 90th minute. Cutting it fine!", cat = "fun", tier = "bronze", coins = 20, stat = "larrys", need = 1, icon = "90'" },
	{ id = "loyal-fan", name = "LOYAL FAN", about = "Play 7 days in a row. True devotion!", cat = "fun", tier = "silver", coins = 30, stat = "bestStreak", need = 7, icon = "7D" },
	{ id = "shopaholic", name = "SHOPAHOLIC", about = "Buy 10 players from the market. Big spender!", cat = "fun", tier = "bronze", coins = 20, stat = "marketBuys", need = 10, icon = "£" },
	{ id = "pack-rat", name = "PACK RAT", about = "Open 100 packs. That's a lot of wrappers!", cat = "fun", tier = "silver", coins = 50, stat = "packsOpened", need = 100, icon = "PR" },
	{ id = "snap", name = "SNAP!", about = "Three of the same sticker in one pack. Snap, snap, snap!", cat = "fun", tier = "silver", coins = 30, stat = "snaps", need = 1, icon = "x3" },
	{ id = "dressed-to-impress", name = "DRESSED TO IMPRESS", about = "Walk to League Arch in your club kit.", cat = "fun", tier = "bronze", coins = 20, stat = "archInKit", need = 1, icon = "DI" },
	{ id = "what-a-save", name = "WHAT A SAVE!", about = "Tip one away from the top corner in YOUR SAVE.", cat = "fun", tier = "silver", coins = 30, stat = "topSaves", need = 1, icon = "WS" },
	{ id = "cheeky-chip", name = "CHEEKY CHIP", about = "Score YOUR SHOT high down the middle. Cheeky!", cat = "fun", tier = "silver", coins = 30, stat = "chips", need = 1, icon = "CC" },
	{ id = "yellow-fever", name = "YELLOW FEVER", about = "3 yellow cards in one match. Calm down, lads!", cat = "fun", tier = "bronze", coins = 10, stat = "yellowFevers", need = 1, icon = "YF" },
	{ id = "zero-to-hero", name = "FROM ZERO TO HERO", about = "Your player-manager reaches LV 30. Legend!", cat = "fun", tier = "gold", coins = 50, stat = "meLevel", need = 30, icon = "30" },
}
Ach.BY_ID = {}
for i, a in ipairs(Ach.LIST) do
	a.order = i
	Ach.BY_ID[a.id] = a
end

-- GPT's medal pictures (Round 5, 256x256, uploaded 19 Dec 2026; docs/art/import-19dec-ids.csv).
-- AchUI.badge in StickerBook shows them (greyed while locked); an id missing here = the drawn badge.
Ach.IMAGES = {
	["bench-warmer"] = "rbxassetid://91582429388249",
	["bore-draw"] = "rbxassetid://136421812080345",
	["brick-wall"] = "rbxassetid://104851837985201",
	["butterfingers"] = "rbxassetid://74756434338677",
	["cheeky-chip"] = "rbxassetid://78101331105373",
	["cl-final"] = "rbxassetid://91898696830417",
	["clean-sheet"] = "rbxassetid://99318429688287",
	["club-name"] = "rbxassetid://83018736474469",
	["comeback"] = "rbxassetid://84932129836284",
	["derby-10"] = "rbxassetid://82898748922456",
	["derby-win"] = "rbxassetid://126214977880486",
	["dressed-to-impress"] = "rbxassetid://108981142133047",
	["first-goal"] = "rbxassetid://120899357566220",
	["first-gold-star"] = "rbxassetid://117163718636744",
	["first-legend"] = "rbxassetid://94549096404958",
	["first-shiny"] = "rbxassetid://92915886945251",
	["first-win"] = "rbxassetid://106113970429264",
	["fortress"] = "rbxassetid://83368493855990",
	["full-house"] = "rbxassetid://85795247212905",
	["giant-killer"] = "rbxassetid://80381325761402",
	["goal-fest"] = "rbxassetid://120567893039915",
	["goals-100"] = "rbxassetid://123429042411878",
	["goals-500"] = "rbxassetid://121444373530466",
	["ground-upgrade"] = "rbxassetid://129214822536957",
	["hat-trick"] = "rbxassetid://128665738664428",
	["kit-designer"] = "rbxassetid://103454566045556",
	["last-gasp"] = "rbxassetid://131040242974252",
	["last-minute-larry"] = "rbxassetid://113633659071140",
	["loyal-fan"] = "rbxassetid://129487877078419",
	["max-stands"] = "rbxassetid://126935653999644",
	["me-lv10"] = "rbxassetid://132291624554463",
	["on-a-roll"] = "rbxassetid://116256088936479",
	["own-worst-enemy"] = "rbxassetid://80372933710013",
	["pack-rat"] = "rbxassetid://78732131816132",
	["player-lv5"] = "rbxassetid://128068133961534",
	["saves-10"] = "rbxassetid://126191721629485",
	["server-cup"] = "rbxassetid://118647186201229",
	["shopaholic"] = "rbxassetid://110629271102878",
	["shots-10"] = "rbxassetid://101644591941215",
	["snap"] = "rbxassetid://104898280211997",
	["stickers-100"] = "rbxassetid://84765521491879",
	["stickers-1000"] = "rbxassetid://81657823638993",
	["stickers-500"] = "rbxassetid://121250818194411",
	["super-giant-killer"] = "rbxassetid://73760087203617",
	["super-sub"] = "rbxassetid://135459786350263",
	["thrashing"] = "rbxassetid://139814923088889",
	["what-a-save"] = "rbxassetid://83950420501291",
	["yellow-fever"] = "rbxassetid://81973654584120",
	["zero-to-hero"] = "rbxassetid://100345019781537",
}

-- counters kept in profile.stats (all whole numbers, missing = 0)
Ach.STATS = { "goals", "cleanSheets", "wins", "winStreak", "bestWinStreak", "homeWinStreak", "bestHomeWinStreak",
	"hatTricks", "thrashings", "comebacks", "lastGasps", "giantKills", "superGiantKills", "shotsScored", "savesMade",
	"derbyWins", "cards", "clFinals",
	-- just for fun
	"superSubs", "benchWins", "butterfingers", "boreDraws", "goalFests", "heavyDefeats", "larrys", "marketBuys",
	"packsOpened", "snaps", "archInKit", "topSaves", "chips", "yellowFevers", "bestStreak" }

-- from a save: known ids with a time only
function Ach.clean(saved)
	local out = {}
	if type(saved) ~= "table" then return out end
	for id, at in pairs(saved) do
		local n = tonumber(at)
		if type(id) == "string" and Ach.BY_ID[id] and n and n == n and n > 0 then out[id] = math.floor(n) end
	end
	return out
end
function Ach.cleanStats(saved)
	local out = {}
	for _, k in ipairs(Ach.STATS) do
		local n = type(saved) == "table" and tonumber(saved[k]) or 0
		out[k] = (n and n == n and n > 0 and n < 1e9) and math.floor(n) or 0
	end
	return out
end

-- An old save (no stats yet): start the counters from what it already shows.
-- profile.history is the last 8 results (newest first); celebs.goals counts every goal scored for you.
function Ach.seed(profile)
	local s = profile.stats
	s.goals = math.max(s.goals, profile.celebs and tonumber(profile.celebs.goals) or 0)
	s.wins = math.max(s.wins, profile.record and tonumber(profile.record.won) or 0)
	local clean, thrash, run, running = 0, 0, 0, true
	local bore, fest, heavy, butter = 0, 0, 0, 0
	for _, h in ipairs(profile.history or {}) do
		local us, them = tonumber(h.scored) or 0, tonumber(h.conceded) or 0
		if them == 0 then clean += 1 end
		if us - them >= 5 then thrash += 1 end
		if us == 0 and them == 0 then bore += 1 end
		if us + them >= 8 then fest += 1 end
		if us == 0 and them >= 5 then heavy += 1 end
		if them >= 5 then butter += 1 end
		if running and us > them then run += 1 else running = false end
	end
	s.cleanSheets = math.max(s.cleanSheets, clean)
	s.thrashings = math.max(s.thrashings, thrash)
	s.winStreak = math.max(s.winStreak, run)
	s.bestWinStreak = math.max(s.bestWinStreak, run)
	s.boreDraws = math.max(s.boreDraws, bore)
	s.goalFests = math.max(s.goalFests, fest)
	s.heavyDefeats = math.max(s.heavyDefeats, heavy)
	s.butterfingers = math.max(s.butterfingers, butter)
end

local function sameKit(a, b)
	for _, slot in ipairs({ "home", "away", "keeper" }) do
		local x, y = a.kits and a.kits[slot], b.kits and b.kits[slot]
		if type(x) == "table" and type(y) == "table" then
			for k, v in pairs(y) do
				if x[k] ~= v then return false end
			end
		end
	end
	return a.home == b.home and a.away == b.away and a.trim == b.trim and a.pattern == b.pattern
end

-- How far along each stat is. ctx = { Data = FootballData, upgrades = { {id=, max=}, ... } } (from the server).
function Ach.progress(profile, ctx)
	local Data = ctx.Data
	local s = profile.stats or Ach.cleanStats(nil)
	local p = {}
	for _, k in ipairs(Ach.STATS) do p[k] = s[k] or 0 end
	p.goals = math.max(p.goals, profile.celebs and tonumber(profile.celebs.goals) or 0)
	p.wins = math.max(p.wins, profile.record and tonumber(profile.record.won) or 0)
	-- the sticker book
	local total, shinies, legends, golds = 0, 0, 0, 0
	for key, rec in pairs(profile.collection or {}) do
		local e = Data.BY_KEY[key]
		if e and not e.me and type(rec) == "table" and (rec.count or 0) > 0 then
			total += rec.count
			if e.gold then
				golds += 1 -- a gold star comes shiny: it doesn't count as your first shiny
			elseif (rec.shiny or 0) > 0 then
				shinies += 1
			end
			if e.edition == "LEGEND" then legends += 1 end
		end
	end
	p.cards = math.max(p.cards, total) -- the most you've ever had (selling spares doesn't lose it)
	p.shinies, p.legends, p.goldStars = shinies, legends, golds
	-- the ground and the club
	-- Levels bought with Robux (LOOKS SHOP: profile.looks.robuxGround) never count: these pay coins.
	local g = profile.ground or {}
	local paid = type(profile.looks) == "table" and type(profile.looks.robuxGround) == "table" and profile.looks.robuxGround or {}
	local upgrades, allMaxed, standsMaxed = 0, #(ctx.upgrades or {}) > 0, false
	for id, level in pairs(g) do upgrades += math.max(0, (tonumber(level) or 0) - (tonumber(paid[id]) or 0)) end
	for _, u in ipairs(ctx.upgrades or {}) do
		local level = (tonumber(g[u.id]) or 0) - (tonumber(paid[u.id]) or 0)
		if level < u.max then allMaxed = false end
		if u.id == "stands" and level >= u.max then standsMaxed = true end
	end
	p.upgrades = upgrades
	p.stands = standsMaxed and 1 or 0
	p.allMaxed = allMaxed and 1 or 0
	p.kit = (profile.style and Data.style and not sameKit(Data.style(profile.style), Data.style())) and 1 or 0
	p.named = type(profile.nameText) == "string" and profile.nameText ~= "" and 1 or 0
	p.bestStreak = math.max(p.bestStreak, type(profile.streak) == "table" and tonumber(profile.streak.count) or 0)
	-- competitions (profile.trophies from Competitions; profile.derbies from the derby-matches branch, if there)
	local t = type(profile.trophies) == "table" and profile.trophies or {}
	p.serverCups = tonumber(t.serverCups) or 0
	p.clFinals = math.max(p.clFinals, tonumber(t.championsLeagues) or 0) -- a CL winner reached the final
	local derbyW = 0
	if type(profile.derbies) == "table" then
		for _, d in pairs(profile.derbies) do
			if type(d) == "table" then derbyW += tonumber(d.w) or 0 end
		end
	end
	p.derbyWins = math.max(p.derbyWins, derbyW)
	-- levels
	local best = 1
	if Data.levelOf then
		for _, xp in pairs(profile.xp or {}) do best = math.max(best, Data.levelOf(xp)) end
	end
	p.bestLevel = best
	p.meLevel = (type(profile.me) == "table" and Data.meLevelOf) and Data.meLevelOf(profile.me.xp) or 0
	return p
end

-- Earn everything the profile now proves and pay for it (once: an id already in
-- profile.achievements is never paid again). Returns the newly earned definitions, in order.
function Ach.check(profile, ctx, now)
	profile.achievements = profile.achievements or {}
	profile.stats = profile.stats or Ach.cleanStats(nil)
	local p = Ach.progress(profile, ctx)
	profile.stats.cards = p.cards
	profile.stats.bestStreak = p.bestStreak
	local got = {}
	for _, a in ipairs(Ach.LIST) do
		if not profile.achievements[a.id] and (p[a.stat] or 0) >= a.need then
			profile.achievements[a.id] = now or os.time()
			profile.coins = (profile.coins or 0) + (a.coins or 0)
			profile.packs = (profile.packs or 0) + (a.packs or 0)
			table.insert(got, a)
		end
	end
	if #got > 0 then profile.dirty = true end
	return got
end

-- 0 = no giant killed, 1 = GIANT KILLER, 2 = SUPER GIANT KILLER (a win is needed too)
function Ach.giantLevel(mine, theirs)
	mine, theirs = tonumber(mine), tonumber(theirs)
	if not mine or not theirs then return 0 end
	local gap = theirs - mine
	if gap >= Ach.SUPER_GIANT_GAP - 1e-9 then return 2 end
	if gap >= Ach.GIANT_GAP - 1e-9 then return 1 end
	return 0
end

-- After a match: count it. info = {
--   side = "home"/"away" (which side of r is ours), r = Engine.result,
--   atHome = played at your ground, derby = against another player's team,
--   mine / theirs = team ratings at kick-off (may be nil), you = this side had your shot / your save,
--   meKey = your player-manager's key (nil = no card) }
-- Returns a line about a giant killed (for the pop-up), or nil.
function Ach.afterMatch(profile, info)
	profile.stats = profile.stats or Ach.cleanStats(nil)
	local s = profile.stats
	local r, side = info.r, info.side or "home"
	local other = side == "home" and "away" or "home"
	local us = side == "home" and r.homeGoals or r.awayGoals
	local them = side == "home" and r.awayGoals or r.homeGoals
	local won = us > them or r.pens ~= nil and r.pens.won == side -- (a cup tie on penalties)
	if r.forfeit == side then -- he left the match: his winning runs are over, and nothing else counts
		s.winStreak = 0
		if info.atHome then s.homeWinStreak = 0 end
		profile.dirty = true
		return nil
	end
	local given = r.forfeit ~= nil -- the other one left: a win, but not a clean sheet, a thrashing or a giant killed
	s.goals += r.scored and r.scored[side] or us
	if them == 0 and not given then s.cleanSheets += 1 end
	if won then
		s.wins += 1
		s.winStreak += 1
	else
		s.winStreak = 0
	end
	s.bestWinStreak = math.max(s.bestWinStreak, s.winStreak)
	if info.atHome then
		s.homeWinStreak = won and s.homeWinStreak + 1 or 0
		s.bestHomeWinStreak = math.max(s.bestHomeWinStreak, s.homeWinStreak)
	end
	if won and us - them >= 5 and not given then s.thrashings += 1 end
	if won and info.derby then s.derbyWins += 1 end
	-- just for fun: the scoreline
	if us == 0 and them == 0 then s.boreDraws += 1 end
	if us + them >= 8 then s.goalFests += 1 end
	if them >= 5 then s.butterfingers += 1 end
	if us == 0 and them >= 5 then s.heavyDefeats += 1 end
	-- who came off the bench (an XI man with an "on" minute after kick-off)
	local subs = {}
	for _, e in ipairs((side == "home" and r.homeXI or r.awayXI) or {}) do
		if (tonumber(e.on) or 0) > 0 and e.player and e.player.name then subs[e.player.name] = true end
	end
	-- won without your player-manager playing
	if won and info.meKey and r.played then
		local played = false
		for _, x in ipairs(r.played[side] or {}) do
			if x.key == info.meKey and (tonumber(x.minutes) or 0) > 0 then played = true end
		end
		if not played then s.benchWins += 1 end
	end
	-- go through the events in order: hat-tricks, how far behind we were, who scored the winner
	local scorers, a, b, worst, winnerMinute, subScored, larry, yellows = {}, 0, 0, 0, nil, false, false, 0
	for _, ev in ipairs(r.events or {}) do
		if ev.kind == "goal" then
			if ev.side == side then
				a += 1
				if ev.who then
					scorers[ev.who] = (scorers[ev.who] or 0) + 1
					if subs[ev.who] then subScored = true end
				end
				if a == b + 1 then winnerMinute = ev.minute end -- went ahead: the winner if we stay ahead
				if (tonumber(ev.minute) or 0) == 90 then larry = true end
				if info.you and ev.yours then s.shotsScored += 1 end
			elseif ev.side == other then
				b += 1
			end
			worst = math.min(worst, a - b)
		elseif ev.kind == "save" and ev.side == other and info.you and ev.yours and ev.dived ~= false then
			s.savesMade += 1
		elseif ev.side == side and (ev.kind == "yellow" or ev.card == "yellow") then
			yellows += 1 -- cards come with the match-choices branch; nothing to count until then
		end
	end
	for _, n in pairs(scorers) do
		if n >= 3 then s.hatTricks += 1 end
	end
	if subScored then s.superSubs += 1 end
	if larry then s.larrys += 1 end
	if yellows >= 3 then s.yellowFevers += 1 end
	if won and worst <= -2 and not given then s.comebacks += 1 end
	if us > them and not given and winnerMinute and winnerMinute >= Ach.LAST_GASP_MINUTE then s.lastGasps += 1 end
	local giant = won and not given and Ach.giantLevel(info.mine, info.theirs) or 0
	if giant >= 1 then s.giantKills += 1 end
	if giant >= 2 then s.superGiantKills += 1 end
	profile.dirty = true
	if giant >= 1 then
		return string.format("You beat a team rated %d with a team rated %d!", math.floor(info.theirs + 0.5), math.floor(info.mine + 0.5))
	end
	return nil
end

-- YOUR SHOT / YOUR SAVE taken by hand (shot = MatchEngine's lastShot). Top row = 2, middle column = 2.
function Ach.shotTaken(profile, shot)
	if type(shot) ~= "table" or shot.auto then return end
	profile.stats = profile.stats or Ach.cleanStats(nil)
	if shot.defend and shot.outcome == "save" and shot.row == 2 and shot.col ~= 2 then
		profile.stats.topSaves += 1
	elseif not shot.defend and shot.outcome == "goal" and shot.row == 2 and shot.col == 2 then
		profile.stats.chips += 1
	end
end

-- A pack opened (keys = the cards in it): PACK RAT and SNAP!
function Ach.packOpened(profile, keys)
	profile.stats = profile.stats or Ach.cleanStats(nil)
	profile.stats.packsOpened += 1
	local n = {}
	for _, k in ipairs(keys) do
		n[k] = (n[k] or 0) + 1
		if n[k] == 3 then profile.stats.snaps += 1 end
	end
end

-- What the screen needs: when each was earned, and how far along the rest are
-- ROBLOX BADGES (Mark, 28 Dec: they show on a player's own Roblox profile): achievement id -> the badge's id. 0 = not made yet.
-- Mark's PC makes them on the Creator Dashboard; the pictures are GPT's (assets/roblox-badges/<achievement id>.png).
-- Given for the achievement, so anybody who's earned it already gets the badge the next time he joins.
Ach.BADGES = {
	["first-goal"] = 0, ["first-win"] = 0, ["hat-trick"] = 0, ["clean-sheet"] = 0, ["giant-killer"] = 0,
	["what-a-save"] = 0, ["cheeky-chip"] = 0, ["loyal-fan"] = 0, ["goals-100"] = 0, ["full-house"] = 0,
}
Ach.badged = setmetatable({}, { __mode = "k" }) -- profile -> the ones asked about since he joined
function Ach.giveBadges(player, profile)
	for id, badge in pairs(Ach.BADGES) do
		if badge ~= 0 and profile.achievements and profile.achievements[id] then
			local done = Ach.badged[profile] or {}
			Ach.badged[profile] = done
			if not done[id] then
				done[id] = true
				task.spawn(function()
					local ok, err = pcall(function()
						local service = game:GetService("BadgeService")
						if not service:UserHasBadgeAsync(player.UserId, badge) then service:AwardBadgeAsync(player.UserId, badge) end
					end)
					if not ok then
						done[id] = nil -- (asked again the next time he earns something, or joins)
						warn("[Badges] " .. id .. ": " .. tostring(err))
					end
				end)
			end
		end
	end
end

function Ach.state(profile, ctx)
	local p = Ach.progress(profile, ctx)
	local have = {}
	for _, a in ipairs(Ach.LIST) do have[a.id] = math.min(a.need, p[a.stat] or 0) end
	return { earned = profile.achievements or {}, have = have, total = #Ach.LIST }
end

-- What a pop-up or summary shows (sent to the client)
function Ach.card(a, line)
	return { id = a.id, name = a.name, about = a.about, tier = a.tier, cat = a.cat, icon = a.icon,
		coins = a.coins or 0, packs = a.packs or 0, line = line }
end

return Ach
