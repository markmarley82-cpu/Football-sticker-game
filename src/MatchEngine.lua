-- Football Sticker Game: Match Engine
-- This is a ModuleScript. It goes in ServerScriptService and MUST be
-- named MatchEngine. StickerServer uses it to play matches.
-- (It replaces the old MatchSim script, which can be deleted.)
--
-- A team is { name = "...", formation = "4-4-2", style = "NEUTRAL", squad = { players } }
-- and can also have lineup = { { player = p, line = "DEF", role = "LB", key = "..." }, ... }
-- to say exactly who plays where. Without a lineup, the best
-- players are picked automatically, each in his own role if possible.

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
local OPEN_FLANK = 1.10      -- a winger with no full back marking him (each side)
local STAT_POWER = 2.0      -- how much better players beat worse ones
local LUCK = 0.10           -- how much a team's form can swing on the day

-- Playing style: Attack beats Neutral, Neutral beats Defend, Defend beats Attack
local STYLE_ATTACK = { attack = 1.15, defence = 0.88 }
local STYLE_DEFEND = { attack = 0.88, defence = 1.15 }
local STYLE_WIN = 1.30       -- bonus for the style that beats the other one

-- Playing out of position: stats are multiplied by this
local OUT_OF_POSITION = 0.75 -- any other role: 25% worse
local GK_OUTFIELD = 0.30    -- a keeper playing outfield, or vice versa

-- Injuries: rare. About one injury every ten matches for each team.
local INJURY_CHANCE = 0.10   -- per team per match
local INJURED_PLAYS = 0.55   -- a hurt man's stats after he goes down (the sub isn't as good)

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
local ROLE_LINE = { GK = "GK", LB = "DEF", CB = "DEF", RB = "DEF", LM = "MID", CM = "MID", RM = "MID", LW = "FWD", ST = "FWD", RW = "FWD" }
local DEFAULT_ROLE = { GK = "GK", DEF = "CB", MID = "CM", FWD = "ST" }
local LINE_ROLES = {
	DEF = { [3] = { "CB", "CB", "CB" }, [4] = { "LB", "CB", "CB", "RB" }, [5] = { "LB", "CB", "CB", "CB", "RB" } },
	MID = { [2] = { "CM", "CM" }, [3] = { "CM", "CM", "CM" }, [4] = { "LM", "CM", "CM", "RM" }, [5] = { "LM", "CM", "CM", "CM", "RM" } },
	FWD = { [1] = { "ST" }, [2] = { "ST", "ST" }, [3] = { "LW", "ST", "RW" }, [4] = { "LW", "ST", "ST", "RW" } },
}
local function lineRoles(line, n)
	local t = LINE_ROLES[line] and LINE_ROLES[line][n]
	if t then
		return t
	end
	t = {}
	for i = 1, n do
		t[i] = DEFAULT_ROLE[line]
	end
	return t
end

-- Every role a formation needs, in team-sheet order (GK, defence left to right, ...)
local function formationRoles(shape)
	local list = { "GK" }
	for _, line in ipairs({ "DEF", "MID", "FWD" }) do
		for _, r in ipairs(lineRoles(line, shape[line])) do
			table.insert(list, r)
		end
	end
	return list
end

local function roleOf(p)
	return p.role or DEFAULT_ROLE[p.pos] or "CM"
end

-- How well someone plays away from his best spot. Works with roles (LB, ST...)
-- or with whole lines (DEF, FWD...).
local function positionPenalty(natural, playing)
	if natural == playing then
		return 1
	end
	if natural == "GK" or playing == "GK" then
		return GK_OUTFIELD
	end
	return OUT_OF_POSITION
end

-- How each line uses a player's rating
-- How much each line adds to the team's attack, midfield control and defence
local LINE_JOBS = {
	DEF = { attack = 0.10, control = 0.25, defence = 1.00 },
	MID = { attack = 0.30, control = 1.00, defence = 0.30 },
	FWD = { attack = 1.00, control = 0.25, defence = 0.10 },
}

-- A player's own stats, cut down if he's out of position
local function statsAs(p, role)
	if role == "DEF" or role == "MID" or role == "FWD" then
		role = (ROLE_LINE[roleOf(p)] == role) and roleOf(p) or DEFAULT_ROLE[role]
	end
	local k = positionPenalty(roleOf(p), role)
	local gk = 10
	if role == "GK" then
		gk = (p.pos == "GK") and p.ovr or p.ovr * k
	end
	return { att = p.att * k, def = p.def * k, pas = p.pas * k, gk = gk }
end

-- Best man for each role first, then fill any gaps with whoever
-- loses the least by playing out of position.
-- shape can be a formation like "4-3-3" or { DEF = 4, MID = 3, FWD = 3 }.
local function pickXI(squad, shape)
	if type(shape) == "string" then
		shape = parseFormation(shape)
	end
	shape = shape or parseFormation("4-4-2")
	local roles = formationRoles(shape)
	local used, filled, xi = {}, {}, {}
	local function put(slot, i)
		local role = roles[slot]
		used[i] = true
		filled[slot] = { player = squad[i], line = ROLE_LINE[role], role = role, s = statsAs(squad[i], role),
			outOfPosition = roleOf(squad[i]) ~= role }
	end
	-- players in their own role, best first
	for slot, role in ipairs(roles) do
		local best
		for i, p in ipairs(squad) do
			if not used[i] and roleOf(p) == role and (not best or p.ovr > squad[best].ovr) then
				best = i
			end
		end
		if best then
			put(slot, best)
		end
	end
	-- gaps: whoever suits it best
	for slot, role in ipairs(roles) do
		if not filled[slot] then
			local best, bestScore = nil, -1
			for i, p in ipairs(squad) do
				if not used[i] then
					local score = p.ovr * positionPenalty(roleOf(p), role)
					if ROLE_LINE[roleOf(p)] == ROLE_LINE[role] then
						score += 0.5 -- same line breaks ties
					end
					if score > bestScore then
						best, bestScore = i, score
					end
				end
			end
			if best then
				put(slot, best)
			end
		end
	end
	for slot = 1, #roles do
		if filled[slot] then
			table.insert(xi, filled[slot])
		end
	end
	return xi
end

-- A team picked by hand: a list of { player = p, line = "DEF", role = "LB" }
local function lineupXI(lineup)
	local xi = {}
	for _, slot in ipairs(lineup) do
		local role = slot.role or DEFAULT_ROLE[slot.line]
		table.insert(xi, {
			player = slot.player,
			key = slot.key,
			line = ROLE_LINE[role] or slot.line,
			role = role,
			s = statsAs(slot.player, role),
			outOfPosition = roleOf(slot.player) ~= role,
		})
	end
	return xi
end

------------------------------------------------------------
-- TEAM STRENGTH: midfield control, attack, defence, keeper
------------------------------------------------------------
local function rateTeam(xi)
	local t = { control = 0, attack = 0, defence = 0, keeper = 10, n = { DEF = 0, MID = 0, FWD = 0 }, roles = {} }
	for _, e in ipairs(xi) do
		local s = e.s
		t.roles[e.role] = (t.roles[e.role] or 0) + 1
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

local function cleanStyle(s)
	return (s == "ATTACK" or s == "DEFEND") and s or "NEUTRAL"
end
local BEATS = { ATTACK = "NEUTRAL", NEUTRAL = "DEFEND", DEFEND = "ATTACK" }

-- Formation and style match-ups: this is where tactics beat raw quality.
-- notes can be nil when re-rating a team mid-match (after an injury).
local function applyTactics(me, opp, myName, oppName, notes, myStyle, oppStyle)
	local function note(text)
		if notes then
			table.insert(notes, text)
		end
	end
	-- Attack-heavy shapes overrun thin back lines...
	if me.n.FWD >= opp.n.DEF then
		me.attack *= OVERLOAD
		note(string.format("%s have %d up front against a back %d. They could overrun them!", myName, me.n.FWD, opp.n.DEF))
	elseif me.n.FWD == 1 and opp.n.DEF >= 4 then
		me.attack *= LONE_STRIKER
		note(string.format("%s's lone striker could get crowded out by %s's back %d.", myName, oppName, opp.n.DEF))
	elseif me.n.FWD == 2 and opp.n.DEF == 3 then
		me.attack *= TWO_ON_THREE
		note(string.format("%s's front two will go one-on-one with %s's back three.", myName, oppName))
	end
	-- ...packed midfields starve balanced teams of the ball...
	if me.n.MID - opp.n.MID >= 2 then
		me.control *= PACKED_MIDFIELD
		note(string.format("%s are packing the midfield, %d against %d.", myName, me.n.MID, opp.n.MID))
	end
	-- ...and a back five soaks up attack-heavy teams.
	if me.n.DEF >= 5 and opp.n.FWD >= 3 then
		opp.attack *= BACK_FIVE
		note(string.format("%s's back five should soak up %s's front %d.", myName, oppName, opp.n.FWD))
	end
	-- Two up top stretch a back five and pin the wing-backs.
	if opp.n.DEF >= 5 and me.n.FWD == 2 and me.n.MID >= 4 then
		me.control *= PIN_WINGBACKS
		note(string.format("%s's front two can pin back %s's wing-backs.", myName, oppName))
	end
	-- Wingers love a flank with no full back on it.
	local r, o = me.roles, opp.roles
	local leftWide = (r.LW or 0) + (r.LM or 0) > 0
	local rightWide = (r.RW or 0) + (r.RM or 0) > 0
	if leftWide and (o.RB or 0) == 0 then
		me.attack *= OPEN_FLANK
		note(string.format("%s's left wing has acres of space: %s have no right back!", myName, oppName))
	end
	if rightWide and (o.LB or 0) == 0 then
		me.attack *= OPEN_FLANK
		note(string.format("%s's right wing has acres of space: %s have no left back!", myName, oppName))
	end
	-- Playing style
	myStyle, oppStyle = cleanStyle(myStyle), cleanStyle(oppStyle)
	if myStyle == "ATTACK" then
		me.attack *= STYLE_ATTACK.attack
		me.defence *= STYLE_ATTACK.defence
	elseif myStyle == "DEFEND" then
		me.attack *= STYLE_DEFEND.attack
		me.defence *= STYLE_DEFEND.defence
	end
	if BEATS[myStyle] == oppStyle then
		if myStyle == "ATTACK" then
			me.control *= STYLE_WIN
			note(string.format("%s are attacking and pinning %s back!", myName, oppName))
		elseif myStyle == "NEUTRAL" then
			me.attack *= STYLE_WIN
			note(string.format("%s's patient passing could pick %s's defensive lock.", myName, oppName))
		else
			me.attack *= STYLE_WIN
			note(string.format("%s are sitting deep, ready to hit %s on the counter!", myName, oppName))
		end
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
	local hXI = home.lineup and lineupXI(home.lineup) or pickXI(home.squad, hShape)
	local aXI = away.lineup and lineupXI(away.lineup) or pickXI(away.squad, aShape)
	local hStyle, aStyle = cleanStyle(home.style), cleanStyle(away.style)
	local notes = {}
	local h, a
	local function rate(withNotes)
		h, a = rateTeam(hXI), rateTeam(aXI)
		applyTactics(h, a, home.name, away.name, withNotes, hStyle, aStyle)
		applyTactics(a, h, away.name, home.name, withNotes, aStyle, hStyle)
	end
	rate(notes)
	for _, pair in ipairs({ { home.name, hXI }, { away.name, aXI } }) do
		for _, e in ipairs(pair[2]) do
			if e.outOfPosition then
				table.insert(notes, string.format("%s: %s is out of position at %s, so he's 25%% worse.", pair[1], e.player.name, e.role))
			end
		end
	end

	-- Form on the day: the luck that lets underdogs win
	local hForm = 1 + (math.random() * 2 - 1) * LUCK
	local aForm = 1 + (math.random() * 2 - 1) * LUCK

	local sides = {
		{ team = home, xi = hXI, r = h, form = hForm, goals = 0, side = "home", attacks = 0, shots = 0, onTarget = 0 },
		{ team = away, xi = aXI, r = a, form = aForm, goals = 0, side = "away", attacks = 0, shots = 0, onTarget = 0 },
	}
	local events = {}
	local attacks = {} -- { minute, side } for every spell of possession, so screens can show possession live
	-- kind is one of: "halftime", "buildup", "goal", "score", "save", "miss", "injury"
	local function say(minute, text, side, kind)
		table.insert(events, { minute = minute, text = text, side = side, kind = kind })
		return events[#events]
	end

	-- Injuries are rare: each team has a small chance of one per match
	local injuries = {}
	for _, side in ipairs(sides) do
		if math.random() < INJURY_CHANCE and #side.xi > 0 then
			side.injuryMinute = math.random(5, 88)
			side.injured = side.xi[math.random(1, #side.xi)]
		end
	end
	local OUCH = {
		"Oh no! %s goes down after a heavy tackle. He's limping off!",
		"%s pulls up holding his hamstring. He can't carry on!",
		"Ouch! %s takes a knock and has to come off injured.",
	}

	for minute = 1, 90 do
		if minute == 46 then
			say(45, string.format("HALF TIME: %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name), nil, "halftime")
		end
		for _, side in ipairs(sides) do
			if side.injuryMinute == minute then
				local e = side.injured
				for k, v in pairs(e.s) do
					e.s[k] = v * INJURED_PLAYS
				end
				rate(nil)
				sides[1].r, sides[2].r = h, a
				local ev = say(minute, string.format(pickOne(OUCH), e.player.name), side.side, "injury")
				ev.player = e.player.name
				table.insert(injuries, { side = side.side, name = e.player.name, key = e.key, player = e.player, minute = minute })
			end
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
				local passer = pickWeighted(att.xi, PASSERS, "pas")
				local shooter = pickShooter(att.xi)
				if passer ~= shooter and math.random() < 0.6 then
					say(minute, string.format(pickOne(BUILD_UP), passer.player.name), att.side, "buildup")
				end
				local firstShotEvent=#events+1
				local shot = shooter.s.att * att.form
				local keeper = def.r.keeper * def.form
				local goalOdds = FINISH_RATE * 2 * edge(shot, keeper)
				local roll = math.random()
				att.shots += 1
				if roll < goalOdds then
					att.goals += 1
					att.onTarget += 1
					say(minute, string.format(pickOne(GOALS), shooter.player.name), att.side, "goal")
					say(minute, string.format("    %s %d - %d %s", home.name, sides[1].goals, sides[2].goals, away.name), att.side, "score")
				elseif roll < goalOdds + 0.45 * (1 - goalOdds) then
					att.onTarget += 1
					say(minute, string.format(pickOne(SAVES), shooter.player.name, keeperName(def.xi)), att.side, "save")
				else
					say(minute, string.format(pickOne(MISSES), shooter.player.name), att.side, "miss")
				end
				for idx=firstShotEvent,#events do
					events[idx].passer=passer.player.name
					events[idx].shooter=shooter.player.name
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
		injuries = injuries,
		styles = { home = hStyle, away = aStyle },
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
	formationRoles = formationRoles,
	roleOf = roleOf,
	rateTeam = rateTeam,
	FORMATIONS = { "4-4-2", "4-3-3", "4-5-1", "3-5-2", "3-4-3", "5-3-2", "5-4-1", "3-3-4", "4-2-4" },
}
