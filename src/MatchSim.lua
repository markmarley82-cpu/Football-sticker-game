-- Football Sticker Game: Match Simulator (step 3)
-- This is a Script. It goes in ServerScriptService. It needs the FootballData module in ReplicatedStorage.
-- The match report appears in the Output window (Window > Output).

------------------------------------------------------------
-- YOUR SETTINGS: change these and press Play again
------------------------------------------------------------
-- Any shape that adds up to 10 outfield players works, e.g.
-- "4-4-2", "4-3-3", "4-5-1", "3-5-2", "3-4-3", "5-3-2", "5-4-1",
-- "3-3-4", "4-2-4", "4-2-3-1"
local MY_FORMATION = "4-4-2"

-- "random", or type a club name from FootballData, e.g. "Celtick"
local OPPONENT = "random"

-- Seconds between commentary lines (0 = all at once)
local COMMENTARY_DELAY = 0.6

------------------------------------------------------------
-- PLAYERS AND CLUBS live in the FootballData module
-- (ReplicatedStorage). Your team name is set in there too.
------------------------------------------------------------
local Data
if game then
	Data = require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData"))
else
	Data = require("./FootballData") -- for testing outside Roblox
end
local P = Data.P
local MY_SQUAD = Data.MY_SQUAD
local CLUBS = Data.CLUBS
local MY_TEAM_NAME = Data.MY_TEAM_NAME

------------------------------------------------------------
-- ENGINE SETTINGS (tuned by playing thousands of test matches)
------------------------------------------------------------
local ATTACK_RATE = 0.30    -- chance each minute that someone goes forward
local CHANCE_RATE = 0.48    -- how often an attack becomes a shot
local FINISH_RATE = 0.28    -- how often a shot goes in (before the keeper)
local CONTROL_POWER = 1.5   -- how much midfield control decides possession

-- Formation match-ups (see applyTactics below)
local OVERLOAD = 1.35        -- forwards >= opposition defenders
local LONE_STRIKER = 0.92    -- one striker against a back four or five
local PACKED_MIDFIELD = 1.25 -- two or more extra midfielders
local BACK_FIVE = 0.75       -- back five against three or more forwards
local PIN_WINGBACKS = 1.10   -- front two plus 4+ midfielders vs a back five
local TWO_ON_THREE = 1.12    -- front two against a back three
local STAT_POWER = 2.0      -- how much better players beat worse ones
local LUCK = 0.10           -- how much a team's form can swing on the day

-- Playing out of position: rating is multiplied by this
local NEAR_POSITION = 0.85  -- e.g. a midfielder playing in defence
local FAR_POSITION = 0.70   -- e.g. a defender playing up front
local GK_OUTFIELD = 0.30    -- a keeper playing outfield, or vice versa

------------------------------------------------------------
-- FORMATIONS
------------------------------------------------------------
local function parseFormation(text)
	local nums = {}
	for n in string.gmatch(text, "%d+") do
		table.insert(nums, tonumber(n))
	end
	if #nums < 3 then
		return nil
	end
	local def, fwd = nums[1], nums[#nums]
	local mid = 0
	for i = 2, #nums - 1 do
		mid += nums[i]
	end
	if def + mid + fwd ~= 10 then
		return nil
	end
	return { DEF = def, MID = mid, FWD = fwd }
end

------------------------------------------------------------
-- PICKING THE TEAM
------------------------------------------------------------
local LINE_ORDER = { "GK", "DEF", "MID", "FWD" }
local LINE_INDEX = { GK = 0, DEF = 1, MID = 2, FWD = 3 }

local function positionPenalty(natural, playing)
	if natural == playing then
		return 1
	end
	if natural == "GK" or playing == "GK" then
		return GK_OUTFIELD
	end
	if math.abs(LINE_INDEX[natural] - LINE_INDEX[playing]) == 1 then
		return NEAR_POSITION
	end
	return FAR_POSITION
end

-- How each line uses a player's rating
-- How much each line adds to the team's attack, midfield control and defence
local LINE_JOBS = {
	DEF = { attack = 0.10, control = 0.25, defence = 1.00 },
	MID = { attack = 0.30, control = 1.00, defence = 0.30 },
	FWD = { attack = 1.00, control = 0.25, defence = 0.10 },
}

-- A player's own stats, cut down if he's out of position
local function statsAs(p, line)
	local k = positionPenalty(p.pos, line)
	local gk = 10
	if line == "GK" then
		gk = (p.pos == "GK") and p.ovr or p.ovr * k
	end
	return { att = p.att * k, def = p.def * k, pas = p.pas * k, gk = gk }
end

-- Best players in their own positions first, then fill any gaps
-- with whoever loses the least by playing out of position.
local function pickXI(squad, shape)
	local need = { GK = 1, DEF = shape.DEF, MID = shape.MID, FWD = shape.FWD }
	local used, xi = {}, {}

	for _, line in ipairs(LINE_ORDER) do
		local cands = {}
		for i, p in ipairs(squad) do
			if p.pos == line then
				table.insert(cands, i)
			end
		end
		table.sort(cands, function(a, b)
			return squad[a].ovr > squad[b].ovr
		end)
		for _, i in ipairs(cands) do
			if need[line] > 0 then
				used[i] = true
				need[line] -= 1
				table.insert(xi, { player = squad[i], line = line, s = statsAs(squad[i], line) })
			end
		end
	end

	for _, line in ipairs(LINE_ORDER) do
		while need[line] > 0 do
			local best, bestScore = nil, -1
			for i, p in ipairs(squad) do
				if not used[i] then
					local score = p.ovr * positionPenalty(p.pos, line)
					if score > bestScore then
						best, bestScore = i, score
					end
				end
			end
			if not best then
				break
			end
			used[best] = true
			need[line] -= 1
			table.insert(xi, { player = squad[best], line = line, s = statsAs(squad[best], line), outOfPosition = true })
		end
	end
	return xi
end

------------------------------------------------------------
-- TEAM STRENGTH: midfield control, attack, defence, keeper
------------------------------------------------------------
local function rateTeam(xi)
	local t = { control = 0, attack = 0, defence = 0, keeper = 10, n = { DEF = 0, MID = 0, FWD = 0 } }
	for _, e in ipairs(xi) do
		local s = e.s
		if e.line == "GK" then
			t.keeper = s.gk
		else
			t.n[e.line] += 1
			local w = LINE_JOBS[e.line]
			t.attack += w.attack * s.att
			t.control += w.control * s.pas
			t.defence += w.defence * s.def
		end
	end
	return t
end

-- Formation match-ups: this is where tactics beat raw quality.
local function applyTactics(me, opp, myName, oppName, notes)
	-- Attack-heavy shapes overrun thin back lines...
	if me.n.FWD >= opp.n.DEF then
		me.attack *= OVERLOAD
		table.insert(notes, string.format("%s have %d up front against a back %d. They could overrun them!", myName, me.n.FWD, opp.n.DEF))
	elseif me.n.FWD == 1 and opp.n.DEF >= 4 then
		me.attack *= LONE_STRIKER
		table.insert(notes, string.format("%s's lone striker could get crowded out by %s's back %d.", myName, oppName, opp.n.DEF))
	elseif me.n.FWD == 2 and opp.n.DEF == 3 then
		me.attack *= TWO_ON_THREE
		table.insert(notes, string.format("%s's front two will go one-on-one with %s's back three.", myName, oppName))
	end
	-- ...packed midfields starve balanced teams of the ball...
	if me.n.MID - opp.n.MID >= 2 then
		me.control *= PACKED_MIDFIELD
		table.insert(notes, string.format("%s are packing the midfield, %d against %d.", myName, me.n.MID, opp.n.MID))
	end
	-- ...and a back five soaks up attack-heavy teams.
	if me.n.DEF >= 5 and opp.n.FWD >= 3 then
		opp.attack *= BACK_FIVE
		table.insert(notes, string.format("%s's back five should soak up %s's front %d.", myName, oppName, opp.n.FWD))
	end
	-- Two up top stretch a back five and pin the wing-backs.
	if opp.n.DEF >= 5 and me.n.FWD == 2 and me.n.MID >= 4 then
		me.control *= PIN_WINGBACKS
		table.insert(notes, string.format("%s's front two can pin back %s's wing-backs.", myName, oppName))
	end
end

------------------------------------------------------------
-- COMMENTARY
------------------------------------------------------------
local BUILD_UP = {
	"%s picks it up in midfield...",
	"%s spreads it wide...",
	"%s threads a lovely pass through...",
	"%s wins it back and drives forward...",
	"%s plays a quick one-two...",
}
local GOALS = {
	"GOAL! %s smashes it into the top corner!",
	"GOAL! %s slots it home!",
	"GOAL! %s heads it in!",
	"GOAL! %s scores! What a finish!",
	"GOAL! %s pokes it over the line!",
}
local SAVES = {
	"%s shoots... saved by %s!",
	"%s lets fly... %s tips it over the bar!",
	"%s goes for goal... straight at %s.",
}
local MISSES = {
	"%s shoots... just wide!",
	"%s blazes it over the bar!",
	"%s hits the post!",
	"%s scuffs it. That was a big chance!",
}

local function pickOne(list)
	return list[math.random(1, #list)]
end

local function pickWeighted(xi, lines, key)
	local total = 0
	for _, e in ipairs(xi) do
		if lines[e.line] then
			total += e.s[key]
		end
	end
	local roll = math.random() * total
	for _, e in ipairs(xi) do
		if lines[e.line] then
			roll -= e.s[key]
			if roll <= 0 then
				return e
			end
		end
	end
	return xi[#xi]
end

local SHOOTERS = { FWD = true, MID = true, DEF = true }
local PASSERS = { MID = true, DEF = true, FWD = true }

local function shooterOdds(e)
	-- forwards shoot most, defenders rarely
	if e.line == "FWD" then
		return 1
	elseif e.line == "MID" then
		return 0.45
	end
	return 0.12
end

local function pickShooter(xi)
	local total = 0
	for _, e in ipairs(xi) do
		if SHOOTERS[e.line] then
			total += e.s.att * shooterOdds(e)
		end
	end
	local roll = math.random() * total
	for _, e in ipairs(xi) do
		if SHOOTERS[e.line] then
			roll -= e.s.att * shooterOdds(e)
			if roll <= 0 then
				return e
			end
		end
	end
	return xi[#xi]
end

local function keeperName(xi)
	for _, e in ipairs(xi) do
		if e.line == "GK" then
			return e.player.name
		end
	end
	return "the keeper"
end

------------------------------------------------------------
-- THE MATCH
------------------------------------------------------------
-- 0.5 when equal; closer to 1 the more x beats y
local function edge(x, y)
	local a, b = x ^ STAT_POWER, y ^ STAT_POWER
	return a / (a + b)
end

local function simulateMatch(home, away)
	local hShape = parseFormation(home.formation) or parseFormation("4-4-2")
	local aShape = parseFormation(away.formation) or parseFormation("4-4-2")
	local hXI, aXI = pickXI(home.squad, hShape), pickXI(away.squad, aShape)
	local h, a = rateTeam(hXI), rateTeam(aXI)
	local notes = {}
	applyTactics(h, a, home.name, away.name, notes)
	applyTactics(a, h, away.name, home.name, notes)

	-- Form on the day: the luck that lets underdogs win
	local hForm = 1 + (math.random() * 2 - 1) * LUCK
	local aForm = 1 + (math.random() * 2 - 1) * LUCK

	local sides = {
		{ team = home, xi = hXI, r = h, form = hForm, goals = 0 },
		{ team = away, xi = aXI, r = a, form = aForm, goals = 0 },
	}
	local events = {}
	local function say(minute, text)
		table.insert(events, { minute = minute, text = text })
	end

	for minute = 1, 90 do
		if minute == 46 then
			say(45, string.format("HALF TIME: %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name))
		end
		if math.random() < ATTACK_RATE then
			-- Who has the ball? Midfield control decides.
			local hc = (h.control * hForm) ^ CONTROL_POWER
			local ac = (a.control * aForm) ^ CONTROL_POWER
			local att, def
			if math.random() < hc / (hc + ac) then
				att, def = sides[1], sides[2]
			else
				att, def = sides[2], sides[1]
			end

			local myAttack = att.r.attack * att.form
			local theirDefence = def.r.defence * def.form
			if math.random() < CHANCE_RATE * 2 * edge(myAttack, theirDefence) then
				local passer = pickWeighted(att.xi, PASSERS, "pas")
				local shooter = pickShooter(att.xi)
				if passer ~= shooter and math.random() < 0.6 then
					say(minute, string.format(pickOne(BUILD_UP), passer.player.name))
				end
				local shot = shooter.s.att * att.form
				local keeper = def.r.keeper * def.form
				local goalOdds = FINISH_RATE * 2 * edge(shot, keeper)
				local roll = math.random()
				if roll < goalOdds then
					att.goals += 1
					say(minute, string.format(pickOne(GOALS), shooter.player.name))
					say(minute, string.format("    %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name))
				elseif roll < goalOdds + 0.45 * (1 - goalOdds) then
					say(minute, string.format(pickOne(SAVES), shooter.player.name, keeperName(def.xi)))
				else
					say(minute, string.format(pickOne(MISSES), shooter.player.name))
				end
			end
		end
	end

	return {
		homeGoals = sides[1].goals,
		awayGoals = sides[2].goals,
		events = events,
		notes = notes,
		homeXI = hXI,
		awayXI = aXI,
	}
end

------------------------------------------------------------
-- RUN IT
------------------------------------------------------------
local function wait(seconds)
	if seconds > 0 and task and task.wait then
		task.wait(seconds)
	end
end

local function printTeamSheet(team, xi)
	print(string.format("%s (%s)   numbers are ATT/DEF/PAS", team.name, team.formation))
	for _, line in ipairs(LINE_ORDER) do
		local names = {}
		for _, e in ipairs(xi) do
			if e.line == line then
				local p = e.player
				local label
				if line == "GK" then
					label = string.format("%s (%d)", p.name, p.ovr)
				else
					label = string.format("%s (%d/%d/%d)", p.name, p.att, p.def, p.pas)
				end
				if e.outOfPosition then
					label ..= " [out of position, normally " .. e.player.pos .. "]"
				end
				table.insert(names, label)
			end
		end
		if #names > 0 then
			print(string.format("  %s: %s", line, table.concat(names, ", ")))
		end
	end
end

local function findClub(name)
	if name ~= "random" then
		for _, c in ipairs(CLUBS) do
			if string.lower(c.name) == string.lower(name) then
				return c
			end
		end
		print("Couldn't find a club called '" .. name .. "', so picking one at random.")
	end
	return CLUBS[math.random(1, #CLUBS)]
end

local function playMatch()
	if not parseFormation(MY_FORMATION) then
		print("'" .. MY_FORMATION .. "' doesn't add up to 10 outfield players, so using 4-4-2.")
		MY_FORMATION = "4-4-2"
	end
	local mine = { name = MY_TEAM_NAME, formation = MY_FORMATION, squad = MY_SQUAD }
	local opp = findClub(OPPONENT)
	local result = simulateMatch(mine, opp)

	print("==========================================")
	print(string.format("KICK OFF: %s vs %s", mine.name, opp.name))
	print("==========================================")
	printTeamSheet(mine, result.homeXI)
	printTeamSheet(opp, result.awayXI)
	print("------------------------------------------")
	for _, note in ipairs(result.notes) do
		print("TACTICS: " .. note)
	end
	wait(COMMENTARY_DELAY * 2)
	for _, ev in ipairs(result.events) do
		print(string.format("%d'  %s", ev.minute, ev.text))
		wait(COMMENTARY_DELAY)
	end
	print("------------------------------------------")
	print(string.format("FULL TIME: %s %d - %d %s", mine.name, result.homeGoals, result.awayGoals, opp.name))
	print("==========================================")
end

playMatch()
