-- Football Sticker Game: Match Engine
-- This is a ModuleScript. It goes in ServerScriptService and MUST be
-- named MatchEngine. StickerServer uses it to play matches.
-- (It replaces the old MatchSim script, which can be deleted.)
--
-- A team is { name = "...", formation = "4-4-2", squad = { players } }
-- and can also have lineup = { { player = p, line = "DEF" }, ... }
-- to say exactly who plays where. Without a lineup, the best
-- players are picked automatically.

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

-- A team the player picked by hand: a list of { player = p, line = "DEF" }
local function lineupXI(lineup)
	local xi = {}
	for _, slot in ipairs(lineup) do
		table.insert(xi, {
			player = slot.player,
			line = slot.line,
			s = statsAs(slot.player, slot.line),
			outOfPosition = slot.player.pos ~= slot.line,
		})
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

------------------------------------------------------------
-- THE BUILD-UP: who won the ball, who passed it and who got beaten,
-- and why, from the players' own stats. This only tells the story of a
-- chance. It never changes whether the chance goes in.
------------------------------------------------------------
local BALL_WINNERS = { DEF = true, MID = true }
local BALL_LOSERS = { MID = true, FWD = true }
local DEFENDERS = { DEF = true }

local function round(n)
	return math.floor(n + 0.5)
end

-- Like pickWeighted, but tries not to pick someone already in the move
local function pickOther(xi, lines, key, avoid)
	local e
	for _ = 1, 8 do
		e = pickWeighted(xi, lines, key)
		if not avoid[e] then
			break
		end
	end
	return e
end

-- Returns a list of steps: { text, why, who, against, step }
local function buildMove(att, def, shooter, defender, full)
	local steps = {}
	local shooterName, defenderName = shooter.player.name, defender.player.name

	if full then
		-- 1. someone wins the ball
		local winner = pickOther(att.xi, BALL_WINNERS, "def", { [shooter] = true })
		local loser = pickWeighted(def.xi, BALL_LOSERS, "pas")
		local w, l = round(winner.s.def), round(loser.s.pas)
		if w >= l then
			table.insert(steps, { step = "win", who = winner.player.name, against = loser.player.name,
				text = string.format(pickOne({ "%s robs %s of the ball!", "%s slides in and takes it off %s!" }), winner.player.name, loser.player.name),
				why = string.format("Defending %d beats passing %d", w, l) })
		else
			table.insert(steps, { step = "win", who = winner.player.name, against = loser.player.name,
				text = string.format("Sloppy from %s! %s picks up the loose ball.", loser.player.name, winner.player.name),
				why = "A bad pass gives the ball away" })
		end
		-- 2. the pass
		local passer = pickOther(att.xi, PASSERS, "pas", { [shooter] = true, [winner] = true })
		if passer ~= shooter and passer ~= winner then
			local pas = round(passer.s.pas)
			table.insert(steps, { step = "pass", who = passer.player.name,
				text = string.format(pickOne({ "%s looks up and slides it through to %s...", "%s spots the run and picks out %s...", "%s whips it in towards %s..." }), passer.player.name, shooterName),
				why = string.format("Passing %d", pas) })
		end
	else
		local passer = pickOther(att.xi, PASSERS, "pas", { [shooter] = true })
		if passer ~= shooter then
			table.insert(steps, { step = "pass", who = passer.player.name,
				text = string.format(pickOne(BUILD_UP), passer.player.name),
				why = string.format("Passing %d", round(passer.s.pas)) })
		end
	end

	-- 3. the shooter against his marker
	local a, d = round(shooter.s.att), round(defender.s.def)
	local numbers = string.format("Attack %d against defence %d", a, d)
	local text
	if att.r.n.FWD >= def.r.n.DEF and math.random() < 0.6 then
		text = string.format("%s is in space! There aren't enough defenders back!", shooterName)
		numbers = string.format("%d up front against a back %d", att.r.n.FWD, def.r.n.DEF)
	elseif a >= d + 8 then
		text = string.format(pickOne({ "%s is too quick for %s! Through on goal...", "%s leaves %s for dead! Must score..." }), shooterName, defenderName)
	elseif a <= d - 8 then
		text = string.format(pickOne({ "%s gets a lucky bounce off %s! Here's a chance...", "%s somehow wriggles past %s..." }), shooterName, defenderName)
	else
		text = string.format(pickOne({ "%s turns past %s and shapes to shoot...", "%s just beats %s to it..." }), shooterName, defenderName)
	end
	table.insert(steps, { step = "duel", who = shooterName, against = defenderName, text = text, why = numbers })
	return steps
end

local function whyGoal(shooter, keeperE)
	local a, k = round(shooter.s.att), round(keeperE.s.gk)
	if a >= k + 8 then
		return string.format("Attack %d was too much for saving %d", a, k)
	elseif a <= k - 8 then
		return string.format("Against the odds! Attack %d beats saving %d", a, k)
	end
	return string.format("Attack %d just beats saving %d", a, k)
end

local function whySave(shooter, keeperE)
	local a, k = round(shooter.s.att), round(keeperE.s.gk)
	if k >= a then
		return string.format("Saving %d beats attack %d", k, a)
	end
	return string.format("What a stop! Saving %d keeps out attack %d", k, a)
end

local function keeperOf(xi)
	for _, e in ipairs(xi) do
		if e.line == "GK" then
			return e
		end
	end
	return xi[1]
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
	local hXI = home.lineup and lineupXI(home.lineup) or pickXI(home.squad, hShape)
	local aXI = away.lineup and lineupXI(away.lineup) or pickXI(away.squad, aShape)
	local h, a = rateTeam(hXI), rateTeam(aXI)
	local notes = {}
	applyTactics(h, a, home.name, away.name, notes)
	applyTactics(a, h, away.name, home.name, notes)

	-- Form on the day: the luck that lets underdogs win
	local hForm = 1 + (math.random() * 2 - 1) * LUCK
	local aForm = 1 + (math.random() * 2 - 1) * LUCK

	local sides = {
		{ team = home, xi = hXI, r = h, form = hForm, goals = 0, side = "home", attacks = 0, shots = 0, onTarget = 0 },
		{ team = away, xi = aXI, r = a, form = aForm, goals = 0, side = "away", attacks = 0, shots = 0, onTarget = 0 },
	}
	local events = {}
	local attacks = {} -- { minute, side } for every spell of possession, so screens can show possession live
	-- kind is one of: "halftime", "buildup", "goal", "score", "save", "miss"
	-- more can add: who and against (player names), why (the reason) and step ("win", "pass" or "duel")
	local function say(minute, text, side, kind, more)
		local ev = { minute = minute, text = text, side = side, kind = kind }
		for k, v in pairs(more or {}) do
			ev[k] = v
		end
		table.insert(events, ev)
	end

	for minute = 1, 90 do
		if minute == 46 then
			say(45, string.format("HALF TIME: %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name), nil, "halftime")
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
			att.attacks += 1
			table.insert(attacks, { minute = minute, side = att.side })

			local myAttack = att.r.attack * att.form
			local theirDefence = def.r.defence * def.form
			if math.random() < CHANCE_RATE * 2 * edge(myAttack, theirDefence) then
				local shooter = pickShooter(att.xi)
				local defender = pickWeighted(def.xi, DEFENDERS, "def")
				local keeperE = keeperOf(def.xi)
				local shot = shooter.s.att * att.form
				local keeper = def.r.keeper * def.form
				local goalOdds = FINISH_RATE * 2 * edge(shot, keeper)
				local roll = math.random()
				att.shots += 1
				-- every goal gets the full build-up, and so do plenty of near
				-- misses, so a long move doesn't give the ending away
				for _, s in ipairs(buildMove(att, def, shooter, defender, roll < goalOdds or math.random() < 0.45)) do
					say(minute, s.text, att.side, "buildup", { who = s.who, against = s.against, why = s.why, step = s.step })
				end
				if roll < goalOdds then
					att.goals += 1
					att.onTarget += 1
					say(minute, string.format(pickOne(GOALS), shooter.player.name), att.side, "goal",
						{ who = shooter.player.name, against = keeperE.player.name, why = whyGoal(shooter, keeperE) })
					say(minute, string.format("    %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name), att.side, "score")
				elseif roll < goalOdds + 0.45 * (1 - goalOdds) then
					att.onTarget += 1
					say(minute, string.format(pickOne(SAVES), shooter.player.name, keeperE.player.name), att.side, "save",
						{ who = shooter.player.name, against = keeperE.player.name, why = whySave(shooter, keeperE) })
				else
					say(minute, string.format(pickOne(MISSES), shooter.player.name), att.side, "miss",
						{ who = shooter.player.name, against = defender.player.name, why = string.format("%s did just enough to put the shot off", defender.player.name) })
				end
			end
		end
	end

	local total = math.max(1, sides[1].attacks + sides[2].attacks)
	local homePossession = math.floor(100 * sides[1].attacks / total + 0.5)

	return {
		homeGoals = sides[1].goals,
		awayGoals = sides[2].goals,
		events = events,
		notes = notes,
		homeXI = hXI,
		awayXI = aXI,
		attacks = attacks,
		stats = {
			home = { possession = homePossession, shots = sides[1].shots, onTarget = sides[1].onTarget },
			away = { possession = 100 - homePossession, shots = sides[2].shots, onTarget = sides[2].onTarget },
		},
	}
end

------------------------------------------------------------
return {
	simulateMatch = simulateMatch,
	parseFormation = parseFormation,
	pickXI = pickXI,
	positionPenalty = positionPenalty,
	statsAs = statsAs,
	FORMATIONS = { "4-4-2", "4-3-3", "4-5-1", "3-5-2", "3-4-3", "5-3-2", "5-4-1", "3-3-4", "4-2-4" },
}
