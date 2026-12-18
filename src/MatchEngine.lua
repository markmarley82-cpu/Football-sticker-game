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

-- Stamina
-- Match fitness (0 to 100) comes in from the team sheet: a tired man plays worse.
-- At FIT_FULL or above there's no effect; at 0 he plays at TIRED_FLOOR.
local FIT_FULL = 60
local TIRED_FLOOR = 0.82
-- Everyone fades late on: after 60 minutes on the pitch, down to FADE less by 90 minutes.
-- A sub coming on at half time never gets there, so fresh legs matter.
local FADE = 0.15
local MAX_SUBS = 3

-- Injuries: rare. About one injury every ten matches for each team.
local INJURY_CHANCE = 0.10   -- per team per match
local INJURED_PLAYS = 0.55   -- a hurt man's stats after he goes down (the sub isn't as good)

-- YOUR SHOT: some of your team's chances stop the match so you can take the shot.
-- You pick a spot in the goal and stop a power bar. The keeper guesses a side.
local YOUR_SHOTS = 3          -- most per match (no more than 2 before half time)
local YOUR_SHOT_RATE = 0.6    -- chance one of your chances is yours to take
local SWEET_START = 0.58      -- the power bar's green zone starts here...
local SWEET_MIN, SWEET_MAX = 0.10, 0.32 -- ...and is this wide (better shooters get more)
local HIGH_SHOT = 0.06        -- aiming high makes the green zone this much shorter
local KEEPER_READS = 0.55     -- how often an equal keeper guesses the right side
local SAME_AGAIN = 0.15       -- he's more likely to guess it if you go the same side again
-- chance it goes in: keeper went the wrong way / guessed right (top corner, bottom corner, middle)
local WRONG_WAY = { clean = 0.90, ok = 0.75, tame = 0.40 }
-- YOUR SAVE: some of their chances stop the match so you can be the keeper. A hint says
-- where the shooter is looking; dive to one of six spots (left, middle or right, high or
-- low: the same spots you aim at when shooting) when it says NOW.
local YOUR_SAVES = 3          -- most per match (no more than 2 before half time)
local TELL_TRUE = 0.80        -- how often the hint is right with an equal keeper
-- chance they score: you went the right way in time / right way but late / wrong way
local SAVE_GOOD, SAVE_LATE, SAVE_WRONG = 0.08, 0.45, 0.62
local SAVE_HALF_GOOD, SAVE_HALF_LATE = 0.55, 0.70 -- right side, wrong height: a fingertip at best
local SAVE_POST = 0.12        -- wrong way, but it hits the post (the rest go wide)
local RIGHT_WAY = {
	clean = { high = 0.35, low = 0.20, middle = 0.05 },
	ok = { high = 0.18, low = 0.10, middle = 0.02 },
	tame = { high = 0, low = 0, middle = 0 },
}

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

-- How much of his best a player gives this minute
local function fitFactor(fit)
	fit = fit or 100
	return TIRED_FLOOR + (1 - TIRED_FLOOR) * math.min(1, math.max(0, fit) / FIT_FULL)
end
local function energy(e, minute)
	local played = minute - (e.on or 0)
	local fade = 1
	if played > 60 then
		fade = 1 - FADE * math.min(1, (played - 60) / 30)
	end
	return fitFactor(e.fit) * fade * (e.hurt and INJURED_PLAYS or 1)
end

local function newEntry(player, role, key, fitness, onMinute)
	return {
		player = player, key = key, role = role, line = ROLE_LINE[role],
		base = statsAs(player, role), fit = fitness or 100, on = onMinute or 0,
		outOfPosition = roleOf(player) ~= role,
	}
end

-- Set every player's stats for this minute, then rate both teams
local function refresh(m, minute, withNotes)
	for _, side in ipairs(m.sides) do
		for _, e in ipairs(side.xi) do
			local k = energy(e, minute)
			e.s = { att = e.base.att * k, def = e.base.def * k, pas = e.base.pas * k, gk = e.base.gk * k }
		end
	end
	local h, a = rateTeam(m.sides[1].xi), rateTeam(m.sides[2].xi)
	applyTactics(h, a, m.home.name, m.away.name, withNotes, m.sides[1].style, m.sides[2].style)
	applyTactics(a, h, m.away.name, m.home.name, withNotes, m.sides[2].style, m.sides[1].style)
	m.sides[1].r, m.sides[2].r = h, a
end

-- kind is one of: "halftime", "buildup", "goal", "score", "save", "miss", "injury", "sub", "tactic"
-- more can add: who and against (player names), why (the reason) and step ("win", "pass" or "duel")
local function say(m, minute, text, side, kind, more)
	local ev = { minute = minute, text = text, side = side, kind = kind }
	for k, v in pairs(more or {}) do
		ev[k] = v
	end
	table.insert(m.events, ev)
	return ev
end

local OUCH = {
	"Oh no! %s goes down after a heavy tackle. He's limping off!",
	"%s pulls up holding his hamstring. He can't carry on!",
	"Ouch! %s takes a knock and has to come off injured.",
}

-- Kick off: set up a match that can be played a half at a time.
-- A lineup slot can carry fitness = 0..100 (match fitness before kick off).
local function startMatch(home, away)
	local function build(team)
		local shape = parseFormation(team.formation) or parseFormation("4-4-2")
		local xi = {}
		if team.lineup then
			for _, slot in ipairs(team.lineup) do
				local role = slot.role or DEFAULT_ROLE[slot.line]
				table.insert(xi, newEntry(slot.player, role, slot.key, slot.fitness, 0))
			end
		else
			for _, e in ipairs(pickXI(team.squad, shape)) do
				table.insert(xi, newEntry(e.player, e.role, e.key, 100, 0))
			end
		end
		return xi
	end
	local m = {
		home = home, away = away, minute = 0, events = {}, attacks = {}, injuries = {}, notes = {},
		sides = {
			{ team = home, side = "home", xi = build(home), style = cleanStyle(home.style), goals = 0, attacks = 0, shots = 0, onTarget = 0, subs = 0, off = {} },
			{ team = away, side = "away", xi = build(away), style = cleanStyle(away.style), goals = 0, attacks = 0, shots = 0, onTarget = 0, subs = 0, off = {} },
		},
	}
	refresh(m, 1, m.notes)
	for _, side in ipairs(m.sides) do
		for _, e in ipairs(side.xi) do
			if e.outOfPosition then
				table.insert(m.notes, string.format("%s: %s is out of position at %s, so he's 25%% worse.", side.team.name, e.player.name, e.role))
			end
			if (e.fit or 100) < FIT_FULL then
				table.insert(m.notes, string.format("%s: %s is tired (%d%% fit) and won't be at his best.", side.team.name, e.player.name, math.floor(e.fit)))
			end
		end
		-- Form on the day: the luck that lets underdogs win
		side.form = (1 + (math.random() * 2 - 1) * LUCK) * (side.team.edge or 1)
		-- Injuries are rare: each team has a small chance of one per match
		if math.random() < INJURY_CHANCE then
			side.injuryMinute = math.random(5, 88)
		end
	end
	return m
end

-- How a chance ends: kind is "goal", "save" or "miss". text and why can replace the usual words.
local function finishChance(m, c, kind, text, why)
	local att, def, shooter, keeperE = c.att, c.def, c.shooter, c.keeperE
	local minute, name = c.minute, shooter.player.name
	local ev
	if kind == "goal" then
		att.goals += 1
		att.onTarget += 1
		ev = say(m, minute, text or string.format(pickOne(GOALS), name), att.side, "goal",
			{ who = name, against = keeperE.player.name, why = why or whyGoal(shooter, keeperE) })
		say(m, minute, string.format("    %s %d - %d %s", m.home.name, m.sides[1].goals, m.sides[2].goals, m.away.name), att.side, "score")
	elseif kind == "save" then
		att.onTarget += 1
		ev = say(m, minute, text or string.format(pickOne(SAVES), name, keeperE.player.name), att.side, "save",
			{ who = name, against = keeperE.player.name, why = why or whySave(shooter, keeperE) })
	else
		ev = say(m, minute, text or string.format(pickOne(MISSES), name), att.side, "miss",
			{ who = name, against = c.defender.player.name, why = why or string.format("%s did just enough to put the shot off", c.defender.player.name) })
	end
	-- the 3D view acts out the last pass and the shot
	for idx = c.firstShotEvent, #m.events do
		m.events[idx].passer = c.passer.player.name
		m.events[idx].shooter = name
	end
	return ev
end

local function endOfMinute(m, minute)
	if minute == 45 then
		say(m, 45, string.format("HALF TIME: %s %d - %d %s", m.home.name, m.sides[1].goals, m.sides[2].goals, m.away.name), nil, "halftime")
	end
end

local function sweetWidth(shot)
	return SWEET_MIN + (SWEET_MAX - SWEET_MIN) * math.max(0, math.min(1, (shot - 40) / 60))
end

local takeShot -- below: playTo needs it

-- Play on up to (and including) a minute: 45 for the first half, 90 for the rest
local function playTo(m, last)
	if m.pending then
		takeShot(m, nil) -- nobody took it: the stats decide
	end
	local sides = m.sides
	for minute = m.minute + 1, last do
		m.minute = minute
		for _, side in ipairs(sides) do
			if side.injuryMinute == minute then
				local e = side.xi[math.random(1, #side.xi)]
				e.hurt = true
				m.dirty = true
				local ev = say(m, minute, string.format(pickOne(OUCH), e.player.name), side.side, "injury")
				ev.player = e.player.name
				table.insert(m.injuries, { side = side.side, name = e.player.name, key = e.key, player = e.player, minute = minute })
			end
		end
		-- tiredness creeps in slowly, so re-rate every 5 minutes or after a change
		if m.dirty or minute % 5 == 1 then
			refresh(m, minute, nil)
			m.dirty = false
		end
		local h, a = sides[1].r, sides[2].r
		if math.random() < ATTACK_RATE then
			-- Who has the ball? Midfield control decides.
			local hc = (h.control * sides[1].form) ^ CONTROL_POWER
			local ac = (a.control * sides[2].form) ^ CONTROL_POWER
			local att, def
			if math.random() < hc / (hc + ac) then
				att, def = sides[1], sides[2]
			else
				att, def = sides[2], sides[1]
			end
			att.attacks += 1
			table.insert(m.attacks, { minute = minute, side = att.side })

			local myAttack = att.r.attack * att.form
			local theirDefence = def.r.defence * def.form
			if math.random() < CHANCE_RATE * 2 * edge(myAttack, theirDefence) then
				local shooter = pickShooter(att.xi)
				local c = {
					minute = minute, att = att, def = def, shooter = shooter,
					passer = pickWeighted(att.xi, PASSERS, "pas"), -- for the 3D view: who lays it on
					defender = pickWeighted(def.xi, DEFENDERS, "def"),
					keeperE = keeperOf(def.xi),
					firstShotEvent = #m.events + 1,
					shot = shooter.s.att * att.form,
					keeper = def.r.keeper * def.form,
				}
				local goalOdds = FINISH_RATE * 2 * edge(c.shot, c.keeper)
				local roll = math.random()
				att.shots += 1
				-- is this one yours to take? (two at most before half time)
				local yours = m.youShoot == att.side and (m.shotsLeft or 0) > (minute <= 45 and 1 or 0)
					and math.random() < YOUR_SHOT_RATE
				-- or is it yours to save?
				local saving = not yours and m.youSave == def.side and (m.savesLeft or 0) > (minute <= 45 and 1 or 0)
					and math.random() < YOUR_SHOT_RATE
				-- every goal gets the full build-up, and so do plenty of near
				-- misses, so a long move doesn't give the ending away
				for _, s in ipairs(buildMove(att, def, shooter, c.defender, yours or saving or roll < goalOdds or math.random() < 0.45)) do
					say(m, minute, s.text, att.side, "buildup", { who = s.who, against = s.against, why = s.why, step = s.step })
				end
				if yours or saving then
					-- stop here: the match waits for takeShot
					if saving then
						m.savesLeft -= 1
						c.defend = true
						c.tell = math.random(1, 3) -- where he's looking: left, middle or right...
						c.tellRow = math.random(1, 2) -- ...low or high
					else
						m.shotsLeft -= 1
					end
					m.pending = c
					return
				end
				finishChance(m, c, roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss")
			end
		end
		endOfMinute(m, minute)
	end
end

-- What the screen needs to show the shot you're about to take
local function pendingShot(m)
	local c = m.pending
	if not c then
		return nil
	end
	if c.defend then
		return {
			defend = true, minute = c.minute, who = c.shooter.player.name, keeper = c.keeperE.player.name,
			att = round(c.shot), gk = round(c.keeper), hint = c.tell, hintRow = c.tellRow,
		}
	end
	local width = sweetWidth(c.shot)
	return {
		minute = c.minute, who = c.shooter.player.name, keeper = c.keeperE.player.name,
		att = round(c.shot), gk = round(c.keeper),
		sweet = { SWEET_START, SWEET_START + width }, highCut = HIGH_SHOT,
	}
end

-- Take your shot. aim = { col = 1..3 (left to right), row = 1 (low) or 2 (high), power = 0..1 },
-- or nil to let the players' stats decide, as in any other chance.
function takeShot(m, aim)
	local c = m.pending
	if not c then
		return
	end
	m.pending = nil
	local shot = { auto = aim == nil, defend = c.defend }
	if c.defend and aim then
		-- YOUR SAVE. aim = { col = 1..3, row = 1 (low) or 2 (high), timing = "early" / "good" / "late" }
		local col, row, timing = aim.col, aim.row or 1, aim.timing
		local trueTell = TELL_TRUE + 0.4 * (edge(c.keeper, c.shot) - 0.5)
		local ballCol, ballRow = c.tell, c.tellRow or math.random(1, 2)
		if timing == "early" or math.random() >= trueTell then
			-- he saw you go early, or he was kidding you all along: any other of the six spots
			local avoidCol, avoidRow = ballCol, ballRow
			if timing == "early" then
				avoidCol, avoidRow = col, row
			end
			repeat
				ballCol, ballRow = math.random(1, 3), math.random(1, 2)
			until ballCol ~= avoidCol or ballRow ~= avoidRow
		end
		shot.col, shot.row, shot.keeperCol, shot.keeperRow, shot.timing = ballCol, ballRow, col, row, timing
		local right = ballCol == col and ballRow == row
		local half = ballCol == col and ballRow ~= row
		local keeperName = c.keeperE.player.name
		local roll = math.random()
		if half then
			if roll < (timing == "good" and SAVE_HALF_GOOD or SAVE_HALF_LATE) then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, ballRow == 2 and "Right side, but he put it over your hands!" or "Right side, but he kept it low under you!")
			else
				shot.outcome = "save"
				finishChance(m, c, "save", string.format("%s gets a fingertip to it!", keeperName), "Right side, and you stretched just enough!")
			end
		elseif right then
			if roll < (timing == "good" and SAVE_GOOD or SAVE_LATE) then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, "Right way, but a fraction too late!")
			else
				shot.outcome = "save"
				finishChance(m, c, "save", string.format("%s goes the right way and keeps it out!", keeperName),
					timing == "good" and "You read him perfectly!" or "Right way, and just in time!")
			end
		else
			local why = timing == "early" and "You went too early, and he saw you go!" or "He put it the other way!"
			if roll < SAVE_WRONG then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, why)
			elseif roll < SAVE_WRONG + SAVE_POST then
				shot.outcome = "post"
				finishChance(m, c, "miss", string.format("%s sends %s the wrong way... and hits the post!", c.shooter.player.name, keeperName), "Lucky escape!")
			else
				shot.outcome = "miss"
				finishChance(m, c, "miss", string.format("%s sends %s the wrong way... and drags it wide!", c.shooter.player.name, keeperName), "Phew!")
			end
		end
	elseif aim then
		local col, row, power = aim.col, aim.row, aim.power
		local top = SWEET_START + sweetWidth(c.shot) - (row == 2 and HIGH_SHOT or 0)
		local quality = (power > top or power > 0.97) and "over" or power >= SWEET_START and "clean" or power >= 0.33 and "ok" or "tame"
		-- the keeper guesses: a better shooter fools him more, and he remembers where you went last time
		local reads = KEEPER_READS - 0.4 * (edge(c.shot, c.keeper) - 0.5) + (m.lastAimCol == col and SAME_AGAIN or 0)
		local keeperCol = col
		if math.random() >= reads then
			repeat
				keeperCol = math.random(1, 3)
			until keeperCol ~= col
		end
		m.lastAimCol = col
		shot.col, shot.row, shot.keeperCol, shot.quality = col, row, keeperCol, quality
		local name = c.shooter.player.name
		if quality == "over" then
			shot.outcome = "miss"
			finishChance(m, c, "miss", string.format("%s leans back and blazes it over the bar!", name), "Too much power!")
		else
			local spot = col == 2 and "middle" or row == 2 and "high" or "low"
			local wrongWay = keeperCol ~= col
			local chance = wrongWay and WRONG_WAY[quality] or RIGHT_WAY[quality][spot]
			if math.random() < chance then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, wrongWay and string.format("%s went the wrong way!", c.keeperE.player.name)
					or spot == "high" and "Right into the top corner: he couldn't reach it!" or "Too good for him, even though he guessed right!")
			elseif wrongWay and quality ~= "tame" then
				shot.outcome = "post"
				finishChance(m, c, "miss", string.format("%s sends the keeper the wrong way... and hits the post!", name), "So close!")
			else
				shot.outcome = "save"
				finishChance(m, c, "save", nil, quality == "tame" and "Not enough power on it"
					or string.format("%s guessed the right way!", c.keeperE.player.name))
			end
		end
	else
		-- nobody's taking it: the stats decide, as in any other chance
		local goalOdds = FINISH_RATE * 2 * edge(c.shot, c.keeper)
		local roll = math.random()
		shot.outcome = roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss"
		finishChance(m, c, shot.outcome)
		-- where it went and where the keeper dived, for the 3D view
		shot.col, shot.row = math.random(1, 3), math.random(1, 2)
		shot.keeperCol = shot.col
		if shot.outcome ~= "save" then
			repeat
				shot.keeperCol = math.random(1, 3)
			until shot.keeperCol ~= shot.col
		end
	end
	if aim or c.defend then
		-- the screen already acted this one out, so it isn't played twice
		for idx = c.firstShotEvent, #m.events do
			local kind = m.events[idx].kind
			if kind == "goal" or kind == "save" or kind == "miss" then
				m.events[idx].yours = true
			end
		end
	end
	shot.who = c.shooter.player.name
	m.lastShot = shot
	endOfMinute(m, c.minute)
end

local function sideOf(m, which)
	return which == "away" and m.sides[2] or m.sides[1]
end

-- Change style mid-match ("home" or "away")
local function setStyle(m, which, style)
	local side = sideOf(m, which)
	style = cleanStyle(style)
	if style ~= side.style then
		side.style = style
		m.dirty = true
		say(m, m.minute, string.format("%s switch to %s!", side.team.name, style), side.side, "tactic")
	end
end

-- Bring a man on for the player in slot (1 to 11). He plays that slot's role.
-- Returns false if that's not allowed (no subs left, or he's already played).
local function substitute(m, which, slot, player, key, fitness)
	local side = sideOf(m, which)
	local old = side.xi[slot]
	if not old or side.subs >= MAX_SUBS or not player then
		return false
	end
	for _, e in ipairs(side.xi) do
		if e.player == player or e.player.name == player.name then
			return false
		end
	end
	for _, e in ipairs(side.off) do
		if e.player == player or e.player.name == player.name then
			return false
		end
	end
	side.subs += 1
	old.off = m.minute
	table.insert(side.off, old)
	local e = newEntry(player, old.role, key, fitness, m.minute)
	side.xi[slot] = e
	m.dirty = true
	say(m, m.minute, string.format("SUB: %s comes on for %s.", player.name, old.player.name), side.side, "sub", { on = player.name, off = old.player.name })
	return true
end

-- A computer manager's half-time team talk: swap any injured man, chase
-- the game if losing, shut up shop if well ahead.
local function managerChanges(m, which, squad)
	local side = sideOf(m, which)
	local other = side == m.sides[1] and m.sides[2] or m.sides[1]
	local diff = side.goals - other.goals
	if diff < 0 then
		setStyle(m, which, "ATTACK")
	elseif diff >= 2 then
		setStyle(m, which, "DEFEND")
	end
	for slot, e in ipairs(side.xi) do
		if e.hurt and squad then
			local best, bestScore
			for _, p in ipairs(squad) do
				local busy = false
				for _, x in ipairs(side.xi) do
					busy = busy or x.player == p
				end
				for _, x in ipairs(side.off) do
					busy = busy or x.player == p
				end
				if not busy then
					local score = p.ovr * positionPenalty(roleOf(p), e.role)
					if not bestScore or score > bestScore then
						best, bestScore = p, score
					end
				end
			end
			if best then
				substitute(m, which, slot, best, nil, 100)
			end
		end
	end
end

-- Everything about the match so far
local function result(m)
	local sides = m.sides
	local total = math.max(1, sides[1].attacks + sides[2].attacks)
	local homePossession = math.floor(100 * sides[1].attacks / total + 0.5)
	local function minutes(side)
		local list = {}
		for _, e in ipairs(side.xi) do
			table.insert(list, { key = e.key, player = e.player, minutes = m.minute - (e.on or 0) })
		end
		for _, e in ipairs(side.off) do
			table.insert(list, { key = e.key, player = e.player, minutes = (e.off or m.minute) - (e.on or 0) })
		end
		return list
	end
	return {
		homeGoals = sides[1].goals,
		awayGoals = sides[2].goals,
		minute = m.minute,
		finished = m.minute >= 90,
		events = m.events,
		notes = m.notes,
		homeXI = sides[1].xi,
		awayXI = sides[2].xi,
		attacks = m.attacks,
		injuries = m.injuries,
		styles = { home = sides[1].style, away = sides[2].style },
		subsUsed = { home = sides[1].subs, away = sides[2].subs },
		played = { home = minutes(sides[1]), away = minutes(sides[2]) },
		stats = {
			home = { possession = homePossession, shots = sides[1].shots, onTarget = sides[1].onTarget },
			away = { possession = 100 - homePossession, shots = sides[2].shots, onTarget = sides[2].onTarget },
		},
	}
end

-- The whole match in one go, nobody changing anything at half time
local function simulateMatch(home, away)
	local m = startMatch(home, away)
	playTo(m, 90)
	return result(m)
end

------------------------------------------------------------
return {
	simulateMatch = simulateMatch,
	startMatch = startMatch,
	playTo = playTo,
	setStyle = setStyle,
	substitute = substitute,
	managerChanges = managerChanges,
	result = result,
	takeShot = takeShot,
	pendingShot = pendingShot,
	YOUR_SHOTS = YOUR_SHOTS,
	YOUR_SAVES = YOUR_SAVES,
	fitFactor = fitFactor,
	energy = energy,
	MAX_SUBS = MAX_SUBS,
	parseFormation = parseFormation,
	pickXI = pickXI,
	positionPenalty = positionPenalty,
	statsAs = statsAs,
	formationRoles = formationRoles,
	roleOf = roleOf,
	rateTeam = rateTeam,
	FORMATIONS = { "4-4-2", "4-3-3", "4-5-1", "3-5-2", "3-4-3", "5-3-2", "5-4-1", "3-3-4", "4-2-4" },
}
