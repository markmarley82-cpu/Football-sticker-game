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
-- LIKE REAL FOOTBALL (Mark, 25 Dec: "tune matches to real football"; the real numbers: docs/FOOTBALL-MATCH-CALIBRATION.md in #89).
-- GAME: how the score changes a side's next chance. behind = a goal down, they push; ahead = they sit on it; level late = nobody wants to lose it
local GAME = { behind = 1.12, ahead = 0.94, level = 1 }
-- WHEN: attacks come quicker as men tire and gaps open (each quarter of an hour, then the last five minutes)
local WHEN = { 0.84, 0.90, 0.98, 1.00, 1.04, 1.14, 1.60 }
-- HOST: the side at home, when it's somebody's ground (Season fixtures and friendlies; none in cups, challenges or player v player)
local HOST = 1.045
-- EFFORTS: a shot from miles out, one that hits a leg. They count in the SHOTS and never stop the match (the ones you see are the chances)
local EFFORT, EFFORT_ON = 0.85, 0.20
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
local OUT_OF_POSITION = 0.75 -- a role not next to his own (another line, the far side): 25% worse
local NEIGHBOUR_ROLE = 0.90  -- the role next to his own in the same line: 10% worse (same as FootballData)
local NEIGHBOURS = {
	LB = { CB = true }, CB = { LB = true, RB = true }, RB = { CB = true },
	LM = { CM = true }, CM = { LM = true, RM = true }, RM = { CM = true },
	LW = { ST = true }, ST = { LW = true, RW = true }, RW = { ST = true },
}
local GK_OUTFIELD = 0.30    -- a keeper playing outfield, or vice versa

-- Stamina
-- Match fitness (0 to 100) comes in from the team sheet: a tired man plays worse.
-- At FIT_FULL or above there's no effect; at 0 he plays at TIRED_FLOOR.
-- Was 60 until 19 Dec 2026 (Mark: "team fitness doesn't seem to work"): a man at 76% after one match
-- played at full strength and showed LEGS 100%. Now every bit counts: 76% fit = 96% of himself.
local FIT_FULL = 100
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
-- ONE AGAINST ONE (player v player; Mark, 22 Dec): one picks where to shoot while the other picks where to dive.
-- Chance it goes in: he dived to the wrong side / right side, wrong height (fingertips) / the very spot.
local VERSUS = {
	clean = { wrong = 0.88, half = 0.50, right = 0.10 },
	ok = { wrong = 0.70, half = 0.32, right = 0.05 },
	tame = { wrong = 0.40, half = 0.12, right = 0 },
}
local RIGHT_WAY = {
	clean = { high = 0.35, low = 0.20, middle = 0.05 },
	ok = { high = 0.18, low = 0.10, middle = 0.02 },
	tame = { high = 0, low = 0, middle = 0 },
}

-- QUICK CHOICES: now and then one of your team's moments stops the match for a quick
-- call (a free kick, a corner, a counter attack, under pressure at the back, late on when
-- you're losing, or when they're down to ten). The right call for the match-up comes off
-- more often, a poor one less: the players' stats still matter most. A penalty for you
-- becomes YOUR SHOT. Nobody choosing = the safe default, which plays exactly as before.
local CHOICES = 5             -- most a match
local CHOICE_FIRST, CHOICE_LAST = 8, 87 -- none before or after these minutes
local CHOICE_GAP = 15         -- match minutes between two choices (about 25-35 s on screen)
local STOP_GAP = 5            -- no stop of any kind (shot, save, choice) this soon after another
local CHOICE_EDGE = 0.80      -- a perfect call: this much more likely to make a chance (a bad one: this much less)
local CHOICE_FINISH = 0.25    -- ...and this much more likely to go in
local PRESSURE_SHARE = 0.35   -- their attack comes along while a choice is due: how often it's yours to call
local PENALTY_SHARE = 0.03    -- of your attacking moments
-- FREE KICKS (Mark, 25 Dec: "hard to miss the wall": more than half hit it, wherever he aimed). Of the ones that would have
-- hit it: how many still do, over the top / low / too weak. The rest are saved or go wide, so no more goals than before.
local WALL_HITS = { high = 0.12, low = 0.45, weak = 0.9 }
local FREEKICK_VERSUS = 0.7   -- player v player: it's from 25 yards, so it goes in this much less than one against one
local PENALTY_RATE = 0.76     -- penalties that go in when nobody takes it
local NUDGE_MINUTES = 10      -- ALL OUT ATTACK! / KEEP IT TIGHT last this long
local ALL_OUT = { attack = 1.30, defence = 0.80 }
local GO_FOR_IT = { attack = 1.20, defence = 0.92 } -- they're down to ten: ATTACK!
local KEEP_TIGHT = { attack = 0.95, defence = 1.12 }

-- CARDS: fouls sometimes get a yellow card (about 3 a match between both teams, more for
-- DEFEND and for tired legs); two yellows = red. A straight red is rare. A man sent off
-- is gone for the rest of the match (no sub for him) and his side plays at TEN_MEN.
local BOOKING_RATE = 0.0195   -- per team per minute
local STRAIGHT_RED = 0.00046  -- per team per minute (about 1 match in 12)
local BOOKING_STYLE = { ATTACK = 0.85, NEUTRAL = 1, DEFEND = 1.35 }
local CARD_LINE = { GK = 0, DEF = 3, MID = 2, FWD = 1 } -- who gets booked (keepers never, here)
local TEN_MEN = 0.90          -- attack, defence and control for each man sent off
local BOOKED_CAREFUL = 0.22    -- a man already booked is this much less likely to be booked again
-- OFFSIDE AND DIVES (Mark, 25 Dec). offside = of the attacks that come to nothing at all (no shot, no effort), how many end with the
-- flag up (about 1 a match); most = never more than this in a match, gap = minutes between two; first = none this soon after a kick off.
-- dives = share of matches with a dive in them, booked = how many of those get a yellow (the others are waved away)
local STOPS = { offside = 0.75, most = 2, gap = 10, first = 5, dives = 0.25, booked = 0.5 }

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
	if NEIGHBOURS[natural] and NEIGHBOURS[natural][playing] then
		return NEIGHBOUR_ROLE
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
	"GOAL! %s tucks it away!",
	"GOAL! %s scores! What a finish!",
	"GOAL! %s pokes it over the line!",
}
local SAVES = {
	"%s shoots... saved by %s!",
	"%s lets fly... %s catches it!",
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
		if lines[e.line] and not e.sentOff then
			total += e.s[key]
		end
	end
	local roll = math.random() * total
	for _, e in ipairs(xi) do
		if lines[e.line] and not e.sentOff then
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
		if SHOOTERS[e.line] and not e.sentOff then
			total += e.s.att * shooterOdds(e)
		end
	end
	local roll = math.random() * total
	for _, e in ipairs(xi) do
		if SHOOTERS[e.line] and not e.sentOff then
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

-- SCOUTED (Mark, 27 Dec: "is the scouting serving any purpose"): their danger man (the likeliest scorer) has your best defender
-- on him all match, so he's below his best. mark() goes in after startMatch, before a ball is kicked.
local MARKED_PLAYS = 0.8
local function dangerMan(xi)
	local top, most
	for _, e in ipairs(xi) do
		local threat = SHOOTERS[e.line] and (e.base or e.s).att * shooterOdds(e) or 0
		if threat > (most or 0) then top, most = e, threat end
	end
	return top
end

-- Set every player's stats for this minute, then rate both teams
local function refresh(m, minute, withNotes)
	for _, side in ipairs(m.sides) do
		for _, e in ipairs(side.xi) do
			local k = energy(e, minute)
			local free = e.marked and MARKED_PLAYS or 1 -- (scouted: a man on him all match)
			e.s = { att = e.base.att * k * free, def = e.base.def * k, pas = e.base.pas * k * free, gk = e.base.gk * k }
		end
	end
	local h, a = rateTeam(m.sides[1].xi), rateTeam(m.sides[2].xi)
	applyTactics(h, a, m.home.name, m.away.name, withNotes, m.sides[1].style, m.sides[2].style)
	applyTactics(a, h, m.away.name, m.home.name, withNotes, m.sides[2].style, m.sides[1].style)
	for i, r in ipairs({ h, a }) do
		local side = m.sides[i]
		-- down to ten (or fewer): everyone has more to cover
		local k = TEN_MEN ^ (side.reds or 0)
		r.attack *= k
		r.defence *= k
		r.control *= k
		-- a quick choice's push for a few minutes (ALL OUT ATTACK! and the like)
		local n = side.nudge
		if n and minute <= n.untilMinute then
			r.attack *= n.attack
			r.defence *= n.defence
		end
	end
	m.sides[1].r, m.sides[2].r = h, a
end

-- kind is one of: "halftime", "buildup", "goal", "score", "save", "miss", "injury", "sub", "tactic", "card", "choice", "offside", "dive"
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
	"Oh no! %s goes down after a heavy tackle. He's holding his leg!",
	"%s pulls up holding his leg. On comes the physio!",
	"Ouch! %s takes a knock and stays down. On comes the physio!",
}

-- Kick off: set up a match that can be played a half at a time.
-- A lineup slot can carry fitness = 0..100 (match fitness before kick off).
-- host = "home" / "away": whose ground it is (nil = nobody's)
local function startMatch(home, away, host)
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
		home = home, away = away, minute = 0, events = {}, attacks = {}, efforts = {}, injuries = {}, notes = {}, cards = {}, goodCalls = {},
		sides = {
			{ team = home, side = "home", xi = build(home), style = cleanStyle(home.style), goals = 0, attacks = 0, shots = 0, onTarget = 0, subs = 0, off = {} },
			{ team = away, side = "away", xi = build(away), style = cleanStyle(away.style), goals = 0, attacks = 0, shots = 0, onTarget = 0, subs = 0, off = {} },
		},
	}
	refresh(m, 1, m.notes)
	for _, side in ipairs(m.sides) do
		-- tired men: one line a side (21 Dec: four separate lines ran off the bottom of the TEAM TALK panel)
		local tired = {}
		for _, e in ipairs(side.xi) do
			if e.outOfPosition then
				table.insert(m.notes, string.format("%s: %s is out of position at %s, so he's 25%% worse.", side.team.name, e.player.name, e.role))
			end
			if (e.fit or 100) < FIT_FULL then
				table.insert(tired, e)
			end
		end
		if #tired == 1 then
			local e = tired[1]
			table.insert(m.notes, string.format("%s: %s is tired (%d%% fit) and won't be at his best.", side.team.name, e.player.name, math.floor(e.fit)))
		elseif #tired > 1 then
			table.sort(tired, function(x, y) return x.fit < y.fit end)
			local more = #tired - 2
			table.insert(m.notes, string.format("%s: %s and %s%s are tired (down to %d%% fit).", side.team.name,
				tired[1].player.name, tired[2].player.name, more > 0 and (" + " .. more .. " more") or "", math.floor(tired[1].fit)))
		end
		-- Form on the day: the luck that lets underdogs win
		side.form = (1 + (math.random() * 2 - 1) * LUCK) * (side.team.edge or 1) * (side.side == host and HOST or 1)
		-- Injuries are rare: each team has a small chance of one per match
		if math.random() < INJURY_CHANCE then
			side.injuryMinute = math.random(5, 88)
		end
	end
	if math.random() < STOPS.dives then
		m.diveAt = math.random(10, 80) -- the first quiet minute from here on
	end
	return m
end

-- which = the side that did the scouting. Returns the marked man's name and his marker's.
local function mark(m, which)
	local mine, theirs = m.sides[which == "away" and 2 or 1], m.sides[which == "away" and 1 or 2]
	local man, marker = dangerMan(theirs.xi), nil
	for _, e in ipairs(mine.xi) do
		if e.line == "DEF" and (not marker or e.base.def > marker.base.def) then marker = e end
	end
	if not man or not marker then return nil end
	man.marked = true
	mine.marking = man.player.name
	refresh(m, 1, nil)
	return man.player.name, marker.player.name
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

-- EXTRA TIME AND PENALTIES (Mark, 28 Dec: "I forgot about extra time and penalty shootouts for cup games"). m.knockout = true (an FCG
-- Cup tie): level after 90 goes on to 120, and still level after that is a shootout (m.pens: Engine.kick below). Any other
-- match never gets here. CUP on a table: this file is near Luau's limit of locals.
-- A penalty isn't a chance in open play: the keeper reads you less often (reads), their man hides it better (tell = how much less
-- often the hint is true), and going the wrong way nearly always costs you (wrong). Measured in tests/cup.lua: playing it well wins
-- about seven in ten, guessing about one in three.
local CUP = { minutes = 120, kicks = 5, reads = 0.2, tell = 0.4, wrong = 0.8 }
function CUP.last(m) return m.extra and CUP.minutes or 90 end -- the minute this match ends in, as far as anyone knows
function CUP.whistle(m, minute)
	local a, b = m.sides[1], m.sides[2]
	if not m.knockout then return end
	if minute == 90 and a.goals == b.goals and not m.extra then
		m.extra = true
		if m.youShoot then m.shotsLeft = math.max(m.shotsLeft or 0, 1) end -- one more of each for you
		if m.youSave then m.savesLeft = math.max(m.savesLeft or 0, 1) end
		if m.youChoose then m.choicesLeft = math.max(m.choicesLeft or 0, 1) end
		for _, left in pairs(m.duel or {}) do -- (two players: one more of each for both)
			for _, k in ipairs({ "shotsLeft", "savesLeft", "choicesLeft" }) do left[k] = math.max(left[k] or 0, 1) end
		end
		say(m, 90, string.format("All square after 90 minutes: %s %d - %d %s. EXTRA TIME!", m.home.name, a.goals, b.goals, m.away.name), nil, "extratime")
	elseif minute == 105 and m.extra then
		say(m, 105, string.format("Half time in extra time: %s %d - %d %s.", m.home.name, a.goals, b.goals, m.away.name), nil, "extrahalf")
	elseif minute == CUP.minutes and m.extra and a.goals == b.goals and not m.pens then
		say(m, minute, "Nothing can split them. PENALTIES!", nil, "pens")
		m.pens = { home = {}, away = {} }
		CUP.kick(m)
	end
end
-- who has won a shootout, from both lists of kicks (true = in); nil = not over. home always goes first.
function CUP.winner(home, away, each)
	local h, a = 0, 0
	for _, x in ipairs(home) do if x then h += 1 end end
	for _, x in ipairs(away) do if x then a += 1 end end
	if #home <= each and #away <= each then
		if h > a + each - #away then return "home" end
		if a > h + each - #home then return "away" end
	end
	if #home == #away and #home >= each and h ~= a then return h > a and "home" or "away" end
	return nil
end
local function endOfMinute(m, minute)
	CUP.whistle(m, minute)
	if minute == 45 then
		say(m, 45, string.format("HALF TIME: %s %d - %d %s", m.home.name, m.sides[1].goals, m.sides[2].goals, m.away.name), nil, "halftime")
	end
end

------------------------------------------------------------
-- CARDS: a foul, now and then a booking. Two yellows (or a straight red) and he's off.
------------------------------------------------------------
local FOULS = {
	"%s clatters into %s.",
	"%s hauls down %s.",
	"%s goes in late on %s.",
	"%s trips %s as he gets away.",
}
-- WHO GETS THE STOPS. A normal match: m.youShoot / youSave / youChoose name one side and the counts sit on m.
-- PLAYER V PLAYER (Mark, 22 Dec: "you should both get choices"): m.duel = { home = {...}, away = {...} }, each with its
-- own shotsLeft, savesLeft, choicesLeft... These give the counts for a side, or nil if a stop isn't his.
local function shotBook(m, side)
	return m.duel and m.duel[side] or m.youShoot == side and m or nil
end
local function saveBook(m, side)
	return m.duel and m.duel[side] or m.youSave == side and m or nil
end
local function choiceBook(m, side)
	return m.duel and m.duel[side] or m.youChoose == side and m or nil
end
local function bookings(m, minute)
	for n, side in ipairs(m.sides) do
		local other = m.sides[3 - n]
		local roll = math.random()
		local rate = BOOKING_RATE * (BOOKING_STYLE[side.style] or 1)
		local straight = roll < STRAIGHT_RED
		if straight or roll < STRAIGHT_RED + rate then
			-- defenders most, and tired legs make late tackles
			local total, list = 0, {}
			for _, e in ipairs(side.xi) do
				if not e.sentOff then
					local w = (CARD_LINE[e.line] or 0) * (2 - math.min(1, energy(e, minute))) * (e.yellow and BOOKED_CAREFUL or 1)
					if w > 0 then
						total += w
						table.insert(list, { e = e, w = w })
					end
				end
			end
			local pickRoll, who = math.random() * total, nil
			for _, x in ipairs(list) do
				pickRoll -= x.w
				if pickRoll <= 0 then
					who = x.e
					break
				end
			end
			who = who or (list[#list] and list[#list].e)
			local fouled = pickWeighted(other.xi, { FWD = true, MID = true }, "att")
			if who and fouled then
				local foul = string.format(pickOne(FOULS), who.player.name, fouled.player.name)
				local card = (straight or who.yellow) and "red" or "yellow"
				local text, why
				if card == "yellow" then
					who.yellow = true
					text = "Booked! " .. foul
					why = string.format("Yellow card for %s. One more and he's off!", who.player.name)
				else
					local second = not straight
					who.sentOff, who.offAt = true, minute
					side.reds = (side.reds or 0) + 1
					m.dirty = true
					text = (second and "Second yellow! " or "Straight red! ") .. foul
					why = string.format("%s is sent off. %s are down to %d men!", who.player.name, side.team.name, #side.xi - side.reds)
					local theirs = choiceBook(m, other.side)
					if theirs and minute >= 55 then
						theirs.tenMenDue = true -- your chance to call it: go for it, or keep it tight?
					end
				end
				say(m, minute, text, side.side, "card", { card = card, who = who.player.name, player = who.player.name,
					against = fouled.player.name, why = why, second = card == "red" and not straight or nil })
				table.insert(m.cards, { side = side.side, name = who.player.name, key = who.key, card = card, minute = minute })
			end
		end
	end
end

------------------------------------------------------------
-- OFFSIDE AND DIVES (STOPS). Neither ever touches a chance: an offside is an attack that had already come to nothing, so shots
-- and goals stay as they were, and no goal, shot or choice of yours is ever taken away. Each has its minute to itself.
------------------------------------------------------------
function STOPS.free(m, minute)
	local last = m.events[#m.events]
	return minute % 45 >= STOPS.first and not (last and last.minute == minute)
end
function STOPS.flag(m, minute, att, def)
	if (m.offsides or 0) >= STOPS.most or minute - (m.offsideAt or -99) < STOPS.gap
		or not STOPS.free(m, minute) or math.random() >= STOPS.offside then
		return
	end
	local man = pickWeighted(att.xi, { FWD = true }, "att")
	local passer = pickOther(att.xi, PASSERS, "pas", { [man] = true })
	if man.line ~= "FWD" or man.sentOff or passer == man or passer.sentOff then
		return -- (nobody left up front)
	end
	m.offsides, m.offsideAt = (m.offsides or 0) + 1, minute
	say(m, minute, string.format("OFFSIDE! %s was too far forward.", man.player.name), att.side, "offside",
		{ who = man.player.name, passer = passer.player.name, why = string.format("Free kick to %s.", def.team.name) })
end
function STOPS.dive(m, minute)
	if not m.diveAt or minute < m.diveAt or not STOPS.free(m, minute) then
		return
	end
	local n = math.random(2)
	local side, other = m.sides[n], m.sides[3 - n]
	local man = pickWeighted(side.xi, { FWD = true, MID = true }, "att")
	local near = pickWeighted(other.xi, DEFENDERS, "def")
	if man.sentOff or man.line == "GK" or near.sentOff or near.line == "GK" then
		return -- (tries again next minute)
	end
	m.diveAt = nil
	local name = man.player.name
	-- a man on a yellow is only waved away: a dive never gets anybody sent off
	if not man.yellow and math.random() < STOPS.booked then
		man.yellow = true
		say(m, minute, string.format("Booked for diving! Nobody touched %s.", name), side.side, "card", { card = "yellow", dive = true,
			who = name, player = name, near = near.player.name, why = string.format("Yellow card for %s. One more and he's off!", name) })
		table.insert(m.cards, { side = side.side, name = name, key = man.key, card = "yellow", minute = minute })
	else
		say(m, minute, string.format("No foul! Nobody touched %s.", name), side.side, "dive",
			{ who = name, near = near.player.name, why = "The ref says play on." })
	end
end

------------------------------------------------------------
-- QUICK CHOICES
------------------------------------------------------------
local function bestOf(xi, lines, score, avoid)
	local best, bestScore
	for _, e in ipairs(xi) do
		if lines[e.line] and not e.sentOff and e ~= avoid then
			local v = score(e)
			if not bestScore or v > bestScore then
				best, bestScore = e, v
			end
		end
	end
	return best
end
local function average(xi, lines, key)
	local total, n = 0, 0
	for _, e in ipairs(xi) do
		if lines[e.line] and not e.sentOff then
			total += e.s[key]
			n += 1
		end
	end
	return n > 0 and total / n or 50
end
local function clampQ(x)
	return math.max(-1, math.min(1, x))
end
local function wideMen(side)
	local n = 0
	for _, e in ipairs(side.xi) do
		if not e.sentOff and (e.role == "LW" or e.role == "RW" or e.role == "LM" or e.role == "RM") then
			n += 1
		end
	end
	return n
end

-- The buttons for each kind of moment (key, words on the button). The last is the safe default.
local CHOICE_KINDS = {
	freekick = { title = "FREE KICK!", options = { { "SHOOT", "SHOOT" }, { "CROSS", "CROSS" }, { "SHORT", "PASS SHORT" } } },
	corner = { title = "CORNER!", options = { { "NEAR", "NEAR POST" }, { "FAR", "FAR POST" }, { "SHORT", "SHORT" } } },
	counter = { title = "COUNTER ATTACK!", options = { { "RUN", "RUN AT THEM" }, { "WIDE", "PASS WIDE" }, { "WAIT", "WAIT FOR SUPPORT" } } },
	pressure = { title = "UNDER PRESSURE!", options = { { "PLAYOUT", "PLAY IT OUT" }, { "HOOF", "HOOF IT" } } },
	allout = { title = "TIME FOR A CHANGE?", options = { { "ALLOUT", "ALL OUT ATTACK!" }, { "CALM", "KEEP CALM" } } },
	tenmen = { title = "THEY'RE DOWN TO 10!", options = { { "ATTACK", "ATTACK!" }, { "TIGHT", "KEEP IT TIGHT" } } },
}

-- Is a choice due? Not too soon after the last stop, and only so many a match.
local function choiceDue(m, minute, side)
	local b = choiceBook(m, side)
	return b ~= nil and (b.choicesLeft or 0) > 0 and minute >= math.max(CHOICE_FIRST, b.nextChoice or 0)
		and (minute <= CHOICE_LAST or minute > 92 and minute <= CUP.minutes - 3) and minute - (m.lastStop or -99) >= STOP_GAP
end

-- Make a choice stop: c.q[key] says how good each call is for this match-up (-1 to 1, the
-- server keeps it), c.hints the numbers shown on the buttons so you can work it out.
local function makeChoice(m, minute, kind, att, def, text, people)
	local c = { choice = kind, minute = minute, att = att, def = def, q = {}, hints = {}, people = people or {} }
	local info = CHOICE_KINDS[kind]
	c.default = info.options[#info.options][1]
	for _, o in ipairs(info.options) do
		c.q[o[1]] = 0
	end
	local b = choiceBook(m, kind == "pressure" and def.side or att.side)
	b.choicesLeft -= 1
	b.nextChoice = minute + CHOICE_GAP
	m.lastStop = minute
	m.pending = c
	c.setup = say(m, minute, text, kind == "pressure" and def.side or att.side, "choice",
		{ who = people and people.who and people.who.player.name, step = "setup", call = kind })
	return c
end

local function attackChoice(m, minute, att, def)
	local roll = math.random()
	local keeperE = keeperOf(def.xi)
	local gk = round(keeperE.s.gk)
	if roll < PENALTY_SHARE then
		-- a penalty: YOUR SHOT from the spot
		local taker = bestOf(att.xi, SHOOTERS, function(e) return e.s.att end)
		local c = {
			minute = minute, att = att, def = def, shooter = taker, penalty = true,
			versus = m.duel ~= nil or nil, -- player v player: he can dive for it
			passer = taker, defender = pickWeighted(def.xi, DEFENDERS, "def"), keeperE = keeperE,
			shot = taker.s.att * att.form, keeper = def.r.keeper * def.form,
		}
		local fouled = c.defender
		say(m, minute, string.format("PENALTY! %s is brought down in the box by %s!", taker.player.name, fouled.player.name), att.side, "choice",
			{ who = taker.player.name, step = "setup", call = "penalty", fouled = taker.player.name, by = fouled.player.name })
		c.firstShotEvent = #m.events + 1
		att.shots += 1
		local b = choiceBook(m, att.side)
		b.choicesLeft -= 1
		b.nextChoice = minute + CHOICE_GAP
		m.lastStop = minute
		m.pending = c
		return c
	end
	roll = (roll - PENALTY_SHARE) / (1 - PENALTY_SHARE)
	local ourAtt = function(e) return e.s.att end
	local theirDef = average(def.xi, DEFENDERS, "def")
	local bigDef = bestOf(def.xi, DEFENDERS, function(e) return e.s.def end)
	if roll < 0.34 then
		local taker = bestOf(att.xi, { MID = true, FWD = true }, function(e) return e.s.att + e.s.pas end)
		local header = bestOf(att.xi, { FWD = true }, ourAtt, taker) or bestOf(att.xi, { MID = true, DEF = true }, ourAtt, taker)
		local fouled = header or taker
		local c = makeChoice(m, minute, "freekick", att, def,
			string.format("Foul on %s, 25 yards out! A free kick in a shooting spot.", fouled.player.name), { who = taker, taker = taker, header = header })
		c.setup.fouled = fouled.player.name -- (the 3D view shows him brought down)
		c.setup.header = header and header.player.name -- (...and puts him in the box for the cross)
		local a, h = round(taker.s.att), round(header.s.att)
		c.q.SHOOT = clampQ((a - gk) / 10 + (def.style == "DEFEND" and 0.2 or 0))
		c.q.CROSS = clampQ((h - theirDef) / 10 + (def.r.n.DEF <= 3 and 0.3 or def.r.n.DEF >= 5 and -0.3 or 0))
		c.hints.SHOOT = string.format("%s ATT %d v keeper %d", taker.player.name, a, gk)
		c.hints.CROSS = string.format("%s ATT %d v their defence %d", header.player.name, h, round(theirDef))
		c.hints.SHORT = "Keep the ball, build it up"
		return c
	elseif roll < 0.66 then
		local taker = bestOf(att.xi, { MID = true, FWD = true }, function(e) return e.s.pas end)
		local header = bestOf(att.xi, { FWD = true }, ourAtt, taker) or bestOf(att.xi, { MID = true, DEF = true }, ourAtt, taker)
		local c = makeChoice(m, minute, "corner", att, def,
			string.format("%s wins a corner for %s!", header.player.name, att.team.name), { who = taker, taker = taker, header = header })
		c.setup.header = header.player.name
		local h, big = round(header.s.att), round(bigDef and bigDef.s.def or theirDef)
		c.q.NEAR = clampQ((h - gk) / 10)
		c.q.FAR = clampQ((h - big) / 10 + (def.r.n.DEF <= 3 and 0.3 or 0))
		c.hints.NEAR = string.format("%s ATT %d v keeper %d", header.player.name, h, gk)
		c.hints.FAR = string.format("%s ATT %d v %s %d", header.player.name, h, bigDef and bigDef.player.name or "their big man", big)
		c.hints.SHORT = "Play it short and keep it"
		return c
	end
	local runner = bestOf(att.xi, { FWD = true }, ourAtt) or bestOf(att.xi, { MID = true }, ourAtt)
	local wide = bestOf(att.xi, { MID = true, FWD = true }, function(e)
		return e.s.att + ((e.role == "LW" or e.role == "RW" or e.role == "LM" or e.role == "RM") and 30 or 0)
	end, runner) or runner
	local c = makeChoice(m, minute, "counter", att, def,
		string.format("%s breaks away! It's a counter attack!", runner.player.name), { who = runner, runner = runner, wide = wide })
	local a = round(runner.s.att)
	local openFlanks = ((def.r.roles.LB or 0) == 0 and 1 or 0) + ((def.r.roles.RB or 0) == 0 and 1 or 0)
	c.q.RUN = clampQ((a - theirDef) / 10 + (def.style == "ATTACK" and 0.4 or def.style == "DEFEND" and -0.4 or 0))
	c.q.WIDE = clampQ((wideMen(att) > 0 and 0.2 or -0.5) + 0.4 * openFlanks - (def.r.n.DEF >= 5 and 0.4 or 0))
	c.hints.RUN = string.format("%s ATT %d v their defence %d%s", runner.player.name, a, round(theirDef),
		def.style == "ATTACK" and ", they're pushed up" or def.style == "DEFEND" and ", they're sitting deep" or "")
	c.hints.WIDE = openFlanks > 0 and "They have no full back on one side!" or def.r.n.DEF >= 5 and "Their back five covers the wings"
		or wideMen(att) > 0 and string.format("%s is out wide", wide.player.name) or "You have nobody wide"
	c.hints.WAIT = "Let the others catch up"
	return c
end

local function pressureChoice(m, minute, att, def)
	-- they're attacking you: you call it
	local presser = bestOf(att.xi, { FWD = true }, function(e) return e.s.att end) or pickShooter(att.xi)
	local passer = bestOf(def.xi, { DEF = true, MID = true }, function(e) return e.s.pas end)
	local c = makeChoice(m, minute, "pressure", att, def,
		string.format("%s are pressing high! %s has the ball deep in your half.", att.team.name, passer.player.name), { who = passer, passer = passer, presser = presser })
	local ourPas = average(def.xi, { DEF = true, MID = true }, "pas")
	local theirPress = average(att.xi, { FWD = true, MID = true }, "att")
	c.q.PLAYOUT = clampQ((ourPas - theirPress) / 10 - (att.style == "ATTACK" and 0.4 or 0))
	c.hints.PLAYOUT = string.format("Your passing %d v their pressing %d%s", round(ourPas), round(theirPress), att.style == "ATTACK" and ", and they're all over you" or "")
	c.hints.HOOF = "Get it clear, no risks"
	return c
end

-- Start of a minute: late on and losing, or they've just gone down to ten
local function lateChoiceFor(m, minute, me, them)
	if not choiceDue(m, minute, me.side) then
		return nil
	end
	local b = choiceBook(m, me.side)
	if b.tenMenDue then
		b.tenMenDue = nil
		local c = makeChoice(m, minute, "tenmen", me, them, string.format("%s are down to %d men! What now?", them.team.name, #them.xi - (them.reds or 0)))
		c.hints.ATTACK = me.goals > them.goals and "Go for more goals" or "Go and win it!"
		c.hints.TIGHT = me.goals > them.goals and "Hold on to what you've got" or "Stay solid, no silly goals"
		return c
	end
	if not b.allOutAsked and minute >= 68 and minute <= 82 and me.goals < them.goals then
		b.allOutAsked = true
		local c = makeChoice(m, minute, "allout", me, them, string.format("%d minutes left and you're %d down. Time for a change?", 90 - minute, them.goals - me.goals))
		c.hints.ALLOUT = "Everyone forward for 10 minutes (more goals, but gaps at the back)"
		c.hints.CALM = "Keep playing your game"
		return c
	end
	return nil
end
local function lateChoice(m, minute)
	return lateChoiceFor(m, minute, m.sides[1], m.sides[2]) or lateChoiceFor(m, minute, m.sides[2], m.sides[1])
end

-- What the commentator says about your call
local CALL_WORDS = {
	SHOOT = "%s goes for goal from 25 yards...",
	CROSS = "%s whips the free kick into the box...",
	SHORT = "%s plays it short. Patient stuff...",
	NEAR = "%s drives it in to the near post...",
	FAR = "%s floats it to the far post...",
	RUN = "%s puts his head down and runs at them...",
	WIDE = "%s spreads it wide...",
	WAIT = "%s slows it down and waits for support...",
	PLAYOUT = "%s keeps his head and plays it out from the back...",
	HOOF = "%s just hoofs it up the pitch!",
	ALLOUT = "ALL OUT ATTACK! %s throw everyone forward!",
	CALM = "%s keep calm and carry on.",
	ATTACK = "%s go for it against the ten men!",
	TIGHT = "%s keep it tight. No silly goals.",
}
local CALL_FAILS = {
	SHOOT = "...and it's charged down by the wall!",
	CROSS = "...headed clear by %s.",
	SHORT = "...but %s nicks it back.",
	NEAR = "...flicked away by %s.",
	FAR = "...but %s rises highest and heads it clear.",
	RUN = "...but %s stands him up and takes it.",
	WIDE = "...but %s cuts it out.",
	WAIT = "...and by the time they arrive, %s has it.",
}

-- Play out the call: kind is what was picked (anything else = the safe default)
local function resolveChoice(m, c, pick)
	local att, def, minute = c.att, c.def, c.minute
	if pick == nil or c.q[pick] == nil then
		pick = c.default
	end
	c.picked = pick
	local q = c.q[pick] or 0
	local people = c.people
	local good = q > 0.15
	if c.choice == "allout" or c.choice == "tenmen" then
		local push = pick == "ALLOUT" and ALL_OUT or pick == "ATTACK" and GO_FOR_IT or pick == "TIGHT" and KEEP_TIGHT or nil
		if push then
			att.nudge = { untilMinute = minute + NUDGE_MINUTES, attack = push.attack, defence = push.defence }
			m.dirty = true
		end
		say(m, minute, string.format(CALL_WORDS[pick], att.team.name), att.side, "choice", { step = "call", call = pick })
		return
	end
	local caller = people.who
	say(m, minute, string.format(CALL_WORDS[pick], caller and caller.player.name or att.team.name), c.choice == "pressure" and def.side or att.side, "choice",
		{ who = caller and caller.player.name, step = "call", call = pick, good = good or nil })
	if good and caller then
		m.goodCalls[caller.player.name] = (m.goodCalls[caller.player.name] or 0) + 1
	end
	if c.choice == "pressure" then
		-- their attack goes on: play it out well and they get nothing, badly and they pounce
		local base = CHANCE_RATE * 2 * edge(att.r.attack * att.form, def.r.defence * def.form)
		local p = math.max(0.02, math.min(0.95, base * (1 - CHOICE_EDGE * q)))
		if math.random() >= p then
			say(m, minute, pick == "HOOF" and "Cleared! The danger's gone." or "Lovely! Out of trouble with the ball at your feet.", def.side, "choice", { step = "end", call = pick })
			return
		end
		if pick == "PLAYOUT" then
			say(m, minute, string.format("Oh no! %s is caught on the ball by %s!", people.passer.player.name, people.presser.player.name), def.side, "choice", { step = "end", call = pick })
		end
		local shooter = pick == "PLAYOUT" and people.presser or pickShooter(att.xi)
		local ch = { minute = minute, att = att, def = def, shooter = shooter,
			passer = pickWeighted(att.xi, PASSERS, "pas"), defender = pickWeighted(def.xi, DEFENDERS, "def"), keeperE = keeperOf(def.xi),
			firstShotEvent = #m.events + 1, shot = shooter.s.att * att.form, keeper = def.r.keeper * def.form }
		att.shots += 1
		local goalOdds = FINISH_RATE * 2 * edge(ch.shot, ch.keeper)
		local roll = math.random()
		finishChance(m, ch, roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss")
		return
	end
	-- your attack: does it make a chance?
	local base = CHANCE_RATE * 2 * edge(att.r.attack * att.form, def.r.defence * def.form)
	local p = math.max(0.02, math.min(0.95, base * (1 + CHOICE_EDGE * q)))
	local defender = pickWeighted(def.xi, DEFENDERS, "def")
	if c.choice == "freekick" and pick == "SHOOT" and people.taker then
		-- FREE KICKS (Mark, 20 Dec: "make SHOOT playable"): the match stops again for YOUR SHOT from 25 yards with the
		-- wall in place. What happens is settled HERE with exactly the old odds (over the wall at all: p; then in:
		-- goalOdds); the tap and the power bar only choose where it goes and how it looks, so no new advantage.
		local taker = people.taker
		local ch = { minute = minute, att = att, def = def, shooter = taker, passer = taker, defender = defender,
			keeperE = keeperOf(def.xi), shot = taker.s.att * att.form, keeper = def.r.keeper * def.form, freekick = true,
			versus = m.duel ~= nil or nil, finish = FREEKICK_VERSUS * (1 + CHOICE_FINISH * q) } -- (player v player: the keeper picks his dive too. Mark, 25 Dec)
		if math.random() >= p then
			ch.fkOutcome = "wall"
		else
			local goalOdds = math.min(0.9, FINISH_RATE * 2 * edge(ch.shot, ch.keeper) * (1 + CHOICE_FINISH * q))
			local roll = math.random()
			ch.fkOutcome = roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss"
		end
		ch.firstShotEvent = #m.events + 1
		m.pending = ch
		return
	end
	if math.random() >= p then
		local fail = CALL_FAILS[pick]
		say(m, minute, string.format(fail, defender.player.name), att.side, "choice", { step = "end", call = pick, who = defender.player.name })
		return
	end
	local shooter, passer
	if pick == "SHOOT" then
		shooter, passer = people.taker, people.taker
	elseif pick == "CROSS" or pick == "NEAR" or pick == "FAR" then
		shooter, passer = people.header, people.taker
	elseif pick == "RUN" then
		shooter, passer = people.runner, people.runner
	elseif pick == "WIDE" then
		passer = people.wide
		shooter = pickShooter(att.xi)
		for _ = 1, 4 do
			if shooter ~= passer then break end
			shooter = pickShooter(att.xi)
		end
	else
		shooter, passer = pickShooter(att.xi), people.taker or people.runner
	end
	local ch = { minute = minute, att = att, def = def, shooter = shooter, passer = passer or shooter, defender = defender,
		keeperE = keeperOf(def.xi), firstShotEvent = #m.events + 1, shot = shooter.s.att * att.form, keeper = def.r.keeper * def.form }
	att.shots += 1
	local goalOdds = math.min(0.9, FINISH_RATE * 2 * edge(ch.shot, ch.keeper) * (1 + CHOICE_FINISH * q))
	local roll = math.random()
	local ev = finishChance(m, ch, roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss")
	ev.call = pick
end

local function sweetWidth(shot)
	return SWEET_MIN + (SWEET_MAX - SWEET_MIN) * math.max(0, math.min(1, (shot - 40) / 60))
end

local takeShot -- below: playTo needs it

-- YOUR FIRST MATCH (Mark, 31 Dec: "build the one-minute first match"; 46 of the 61 new players who kicked off never saw full
-- time): your shots and your save come when they're put, not when the dice say. m.moments = { { minute, "shot" or "save" }, ... }.
-- Nothing comes before the first of them. Judged as any other: you can miss, he can score. The same side's next chance is left out for it (m.owed), so the odds stay near.
function STOPS.moment(m, minute)
	local due = m.moments[1]
	if not due or minute < due[1] then return false end
	table.remove(m.moments, 1)
	local saving = due[2] == "save"
	local att, def = m.sides[saving and 2 or 1], m.sides[saving and 1 or 2]
	local shooter = pickShooter(att.xi)
	local c = {
		minute = minute, att = att, def = def, shooter = shooter, passer = pickWeighted(att.xi, PASSERS, "pas"),
		defender = pickWeighted(def.xi, DEFENDERS, "def"), keeperE = keeperOf(def.xi),
		firstShotEvent = #m.events + 1, shot = shooter.s.att * att.form, keeper = def.r.keeper * def.form,
	}
	if saving then c.defend, c.tell, c.tellRow = true, math.random(1, 3), math.random(1, 2) end
	att.attacks += 1
	att.shots += 1
	table.insert(m.attacks, { minute = minute, side = att.side })
	for _, s in ipairs(buildMove(att, def, shooter, c.defender, true)) do
		say(m, minute, s.text, att.side, "buildup", { who = s.who, against = s.against, why = s.why, step = s.step })
	end
	m.owed = m.owed or {}
	m.owed[att.side] = (m.owed[att.side] or 0) + 1
	m.pending, m.lastStop = c, minute
	return true
end

-- Play on up to (and including) a minute: 45 for the first half, 90 for the rest
local function playTo(m, last)
	if m.pending then
		takeShot(m, nil) -- nobody took it: the stats decide
	end
	local sides = m.sides
	for minute = m.minute + 1, last do
		m.minute = minute
		-- whose style was on top, minute by minute (Engine.why, at full time; reads only)
		for i, side in ipairs(sides) do
			local mineNow, theirsNow = cleanStyle(side.style), cleanStyle(sides[3 - i].style)
			if BEATS[mineNow] == theirsNow then
				side.styleMins = (side.styleMins or 0) + 1
				side.styleBeat = { mineNow, theirsNow }
			end
		end
		for _, side in ipairs(sides) do
			if side.injuryMinute == minute then
				local e = side.xi[math.random(1, #side.xi)]
				for _ = 1, 10 do
					if not e.sentOff then break end
					e = side.xi[math.random(1, #side.xi)]
				end
				e.hurt = true
				m.dirty = true
				local ev = say(m, minute, string.format(pickOne(OUCH), e.player.name), side.side, "injury")
				ev.player = e.player.name
				table.insert(m.injuries, { side = side.side, name = e.player.name, key = e.key, player = e.player, minute = minute })
			end
		end
		for _, side in ipairs(sides) do
			if side.nudge and minute == side.nudge.untilMinute + 1 then
				side.nudge = nil -- a quick choice's push has run its course
				m.dirty = true
			end
		end
		-- tiredness creeps in slowly, so re-rate every 5 minutes or after a change
		if m.dirty or minute % 5 == 1 then
			refresh(m, minute, nil)
			m.dirty = false
		end
		bookings(m, minute) -- after the re-rate, so a sub just on has his stats
		if m.dirty then
			refresh(m, minute, nil) -- someone was sent off
			m.dirty = false
		end
		-- late on and losing, or they've just gone down to ten: your call
		if lateChoice(m, minute) then
			return
		end
		if m.moments and STOPS.moment(m, minute) then return end
		local h, a = sides[1].r, sides[2].r
		if not (m.moments and minute == 1) and math.random() < ATTACK_RATE * (minute > 90 and 1 or minute > 85 and WHEN[7] or WHEN[math.ceil(minute / 15)]) then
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
			-- a quick choice for you? (your attack, or theirs coming at you)
			if choiceDue(m, minute, att.side) then
				if attackChoice(m, minute, att, def) then
					return
				end
			elseif choiceDue(m, minute, def.side) and math.random() < PRESSURE_SHARE and pressureChoice(m, minute, att, def) then
				return
			end

			local myAttack = att.r.attack * att.form
			local theirDefence = def.r.defence * def.form
			local up = att.goals - def.goals
			local game = up == -1 and GAME.behind or up > 0 and GAME.ahead or up == 0 and minute > 60 and GAME.level or 1
			local chance = CHANCE_RATE * 2 * edge(myAttack, theirDefence) * game
			-- (YOUR FIRST MATCH: this side has had one early, so its next one doesn't come. Not more goals, sooner ones)
			local early = m.owed and (m.owed[att.side] or 0) > 0
			if early and math.random() < chance then
				m.owed[att.side] -= 1
			elseif math.random() < chance then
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
				local gapOk = minute - (m.lastStop or -99) >= STOP_GAP -- never two stops back to back
				local shots, saves = shotBook(m, att.side), saveBook(m, def.side)
				local stopRate = m.duel and 1 or YOUR_SHOT_RATE -- (shared between two, so every open chance is somebody's)
				local yours = gapOk and shots ~= nil and (shots.shotsLeft or 0) > (minute <= 45 and 1 or 0)
					and math.random() < stopRate
				-- or is it yours to save?
				local saving = gapOk and not yours and saves ~= nil and (saves.savesLeft or 0) > (minute <= 45 and 1 or 0)
					and math.random() < stopRate
				-- two players: his shot AND his save, at the same moment
				local versus = m.duel ~= nil and yours and (saves.savesLeft or 0) > (minute <= 45 and 1 or 0)
				-- every goal gets the full build-up, and so do plenty of near
				-- misses, so a long move doesn't give the ending away
				for _, s in ipairs(buildMove(att, def, shooter, c.defender, yours or saving or roll < goalOdds or math.random() < 0.45)) do
					say(m, minute, s.text, att.side, "buildup", { who = s.who, against = s.against, why = s.why, step = s.step })
				end
				if yours or saving then
					-- stop here: the match waits for takeShot
					if saving then
						saves.savesLeft -= 1
						c.defend = true
						c.tell = math.random(1, 3) -- where he's looking: left, middle or right...
						c.tellRow = math.random(1, 2) -- ...low or high
					else
						shots.shotsLeft -= 1
						if versus then
							saves.savesLeft -= 1
							c.versus = true
						end
					end
					m.pending = c
					m.lastStop = minute
					return
				end
				finishChance(m, c, roll < goalOdds and "goal" or roll < goalOdds + 0.45 * (1 - goalOdds) and "save" or "miss")
			elseif math.random() < EFFORT then
				local on = math.random() < EFFORT_ON
				att.shots += 1
				if on then att.onTarget += 1 end
				table.insert(m.efforts, { minute = minute, side = att.side, on = on or nil })
			else
				STOPS.flag(m, minute, att, def)
			end
		end
		STOPS.dive(m, minute)
		endOfMinute(m, minute)
	end
end

-- Whose stop is it? "home" / "away", or nil when nothing's waiting
local function pendingSide(m)
	local c = m.pending
	if not c then
		return nil
	end
	return (c.defend or c.choice == "pressure") and c.def.side or c.att.side
end

-- Is this side waited for? (ONE AGAINST ONE waits for both)
local function pendingFor(m, side)
	return m.pending ~= nil and (m.pending.versus or pendingSide(m) == side) or false
end

-- What the screen needs to show the shot you're about to take. forSide: player v player only
local function pendingShot(m, forSide)
	local c = m.pending
	if not c then
		return nil
	end
	if c.versus and forSide == c.def.side then
		-- you're the keeper, and he's choosing his spot right now: no hint
		return { defend = true, versus = true, shootout = c.shootout, penalty = c.penalty, freekick = c.freekick, minute = c.minute, who = c.shooter.player.name,
			keeper = c.keeperE.player.name, att = round(c.shot), gk = round(c.keeper) }
	end
	if c.choice then
		-- a quick choice: the buttons and the numbers to help you pick (not which is best)
		local info = CHOICE_KINDS[c.choice]
		local options = {}
		for _, o in ipairs(info.options) do
			table.insert(options, { key = o[1], label = o[2], hint = c.hints[o[1]] })
		end
		local mine = c.choice == "pressure" and c.def or c.att
		return {
			choice = c.choice, minute = c.minute, title = info.title, text = c.setup and c.setup.text,
			who = c.people.who and c.people.who.player.name, side = mine.side, options = options, default = c.default,
		}
	end
	if c.defend then
		return {
			defend = true, minute = c.minute, who = c.shooter.player.name, keeper = c.keeperE.player.name,
			att = round(c.shot), gk = round(c.keeper), hint = c.tell, hintRow = c.tellRow, shootout = c.shootout, penalty = c.shootout,
		}
	end
	local width = sweetWidth(c.shot)
	return {
		minute = c.minute, who = c.shooter.player.name, keeper = c.keeperE.player.name, penalty = c.penalty,
		freekick = c.freekick, versus = c.versus, shootout = c.shootout, att = round(c.shot), gk = round(c.keeper),
		sweet = { SWEET_START, SWEET_START + width }, highCut = HIGH_SHOT,
	}
end

-- Take your shot. aim = { col = 1..3 (left to right), row = 1 (low) or 2 (high), power = 0..1 },
-- or nil to let the players' stats decide, as in any other chance.
-- dive = { col, row } in ONE AGAINST ONE: the other player's keeper (col as HE sees it, looking out from his goal), or
-- nil if he didn't dive. m.lastSave is then the same shot from the keeper's end.
function takeShot(m, aim, dive)
	local c = m.pending
	m.lastSave = nil
	if not c then
		return
	end
	local mover = pendingSide(m)
	m.pending = nil
	if c.choice then
		-- a quick choice: aim = { choice = "SHOOT" } (anything else = the safe default)
		resolveChoice(m, c, type(aim) == "table" and aim.choice or nil)
		if m.pending then
			return -- SHOOT on a free kick: the shot itself is the next stop (same minute)
		end
		endOfMinute(m, c.minute)
		return
	end
	local walled = c.freekick and (c.fkOutcome or "wall") == "wall"
	local power = c.freekick and aim and (aim.power or 0.7)
	if power and (power > 0.97 or power > SWEET_START + sweetWidth(c.shot) - (aim.row == 2 and HIGH_SHOT or 0)) then
		walled, c.fkOutcome = false, "miss" -- hit too hard: over the wall AND over the bar, as the power bar says (it could hit the wall, or go in)
	end
	if walled and aim then
		-- where he puts it counts: high clears the wall, low or weak might not
		local kind = (aim.power or 0.7) < 0.33 and "weak" or aim.row == 2 and "high" or "low"
		if math.random() >= WALL_HITS[kind] then
			walled = false
			c.fkOutcome = math.random() < 0.45 and "save" or "miss"
		end
	end
	if c.versus and not aim and dive and not walled then
		-- he never took his shot: it's an ordinary save, against the computer's shooter
		aim, dive = { col = dive.col, row = dive.row, timing = "good" }, nil
		c.saveOnly, c.tell, c.tellRow = true, math.random(1, 3), math.random(1, 2)
	end
	local shot = { auto = aim == nil, defend = c.defend, penalty = c.penalty, freekick = c.freekick }
	-- one against one, and it's over the wall: his spot against the other one's dive decides, as in any one against one
	local picked = c.freekick and c.versus and not walled and aim ~= nil
	if picked then c.att.shots += 1 end
	if c.freekick and not picked then
		local out = c.fkOutcome or "wall"
		local col, row = math.random(1, 3), math.random(1, 2)
		local power = 0.7
		if aim then col, row, power = aim.col, aim.row, aim.power or 0.7 end
		shot.col, shot.row = col, row
		local name, keeperName = c.shooter.player.name, c.keeperE.player.name
		if out ~= "wall" then c.att.shots += 1 end
		if out == "wall" then
			shot.outcome, shot.keeperCol = "wall", 2
			if c.versus and dive then shot.keeperCol, shot.keeperRow = 4 - dive.col, dive.row or 1 end -- (he dived, and it never got there)
			say(m, c.minute, string.format("%s goes for goal... and it's charged down by the wall!", name), c.att.side, "choice",
				{ step = "end", call = "SHOOT", who = c.defender.player.name })
		elseif out == "goal" then
			-- in: the keeper went the wrong way, or it was out of his reach in the top corner
			shot.outcome = "goal"
			repeat shot.keeperCol = math.random(1, 3) until shot.keeperCol ~= col or row == 2
			local ev = finishChance(m, c, "goal", string.format("GOAL! %s curls the free kick over the wall and in!", name),
				shot.keeperCol ~= col and string.format(shot.keeperCol == 2 and "%s never moved!" or "%s went the wrong way!", keeperName) or "Right into the top corner: he couldn't reach it!")
			ev.call = "SHOOT"
		elseif out == "save" then
			shot.outcome, shot.keeperCol = "save", col
			local ev = finishChance(m, c, "save", string.format("%s bends it over the wall... but %s gets across and holds it!", name, keeperName), "Right way, and a great stop")
			ev.call = "SHOOT"
		else
			-- a miss: over the bar if you hit it too hard (or let it go), the post now and then, otherwise just wide
			shot.keeperCol = col
			local hard = power > SWEET_START + sweetWidth(c.shot) - (row == 2 and HIGH_SHOT or 0) or power > 0.97
			shot.outcome = (not hard and math.random() < 0.3) and "post" or "miss"
			local ev = finishChance(m, c, "miss", shot.outcome == "post" and string.format("%s curls it over the wall... and off the post!", name)
				or string.format("%s gets it up and over the wall... and over the bar!", name), shot.outcome == "post" and "So close!" or "Just too much on it")
			ev.call = "SHOOT"
		end
	elseif c.versus and aim and dive then
		-- ONE AGAINST ONE: both picked at the same moment. His left is your right, so the dive is turned round here
		local col, row, power = aim.col, aim.row, aim.power
		local kc, kr = 4 - dive.col, dive.row or 1
		local top = SWEET_START + sweetWidth(c.shot) - (row == 2 and HIGH_SHOT or 0)
		local quality = (power > top or power > 0.97) and "over" or power >= SWEET_START and "clean" or power >= 0.33 and "ok" or "tame"
		shot.col, shot.row, shot.keeperCol, shot.keeperRow, shot.quality = col, row, kc, kr, quality
		local name, keeperName = c.shooter.player.name, c.keeperE.player.name
		if quality == "over" then
			shot.outcome = "miss"
			finishChance(m, c, "miss", string.format("%s leans back and blazes it over the bar!", name), "Too much power!")
		else
			local read = kc ~= col and "wrong" or kr ~= row and "half" or "right"
			-- a better shooter or keeper still counts for a bit
			local chance = math.min(0.95, VERSUS[quality][read] * (0.8 + 0.4 * edge(c.shot, c.keeper)) * (c.finish or 1))
			if math.random() < chance then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, read == "wrong" and string.format("%s went the wrong way!", keeperName)
					or read == "half" and string.format("%s got the right side but the wrong height!", keeperName)
					or string.format("%s picked the very spot, and still couldn't keep it out!", keeperName))
			elseif read == "wrong" and c.freekick and math.random() < 0.6 then
				shot.outcome = "miss"
				finishChance(m, c, "miss", string.format("%s sends %s the wrong way... but it dips just over the bar!", name, keeperName), "So close!")
			elseif read == "wrong" then -- (never a save: he went the other way)
				shot.outcome = "post"
				finishChance(m, c, "miss", string.format(quality == "tame" and "%s sends %s the wrong way... but scuffs it against the post!"
					or "%s sends %s the wrong way... and hits the post!", name, keeperName), "So close!")
			else
				shot.outcome = "save"
				finishChance(m, c, "save", read == "right" and string.format("%s picks the very spot and keeps it out!", keeperName) or nil,
					read == "half" and "Right side, and just enough of a hand on it"
					or string.format("%s read %s perfectly!", keeperName, name))
			end
		end
	elseif (c.defend or c.saveOnly) and aim then
		-- YOUR SAVE. aim = { col = 1..3, row = 1 (low) or 2 (high), timing = "early" / "good" / "late" }
		local col, row, timing = aim.col, aim.row or 1, aim.timing
		local trueTell = TELL_TRUE + 0.4 * (edge(c.keeper, c.shot) - 0.5)
		local ease = c.shootout and m.pensEase or 0
		if c.shootout then trueTell -= CUP.tell - 0.3 * ease end
		local wrongIn = c.shootout and CUP.wrong - 0.35 * ease or SAVE_WRONG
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
				finishChance(m, c, "save", string.format("%s gets both hands to it and hangs on!", keeperName), "Right side, and you stretched just enough!")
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
			if roll < wrongIn then
				shot.outcome = "goal"
				finishChance(m, c, "goal", nil, why)
			elseif roll < wrongIn + SAVE_POST then
				shot.outcome = "post"
				finishChance(m, c, "miss", string.format("%s sends %s the wrong way... and hits the post!", c.shooter.player.name, keeperName), "Lucky escape!")
			else
				shot.outcome = "miss"
				finishChance(m, c, "miss", string.format("%s sends %s the wrong way... and drags it wide!", c.shooter.player.name, keeperName), "Phew!")
			end
		end
	elseif aim then
		local col, row, power = aim.col, aim.row, aim.power
		local aimed = m.duel and m.duel[mover] or m -- he remembers where YOU went last time
		local top = SWEET_START + sweetWidth(c.shot) - (row == 2 and HIGH_SHOT or 0)
		local quality = (power > top or power > 0.97) and "over" or power >= SWEET_START and "clean" or power >= 0.33 and "ok" or "tame"
		-- the keeper guesses: a better shooter fools him more, and he remembers where you went last time
		local reads = KEEPER_READS - 0.4 * (edge(c.shot, c.keeper) - 0.5) + (aimed.lastAimCol == col and SAME_AGAIN or 0) - (c.shootout and CUP.reads + 0.1 * (m.pensEase or 0) or 0)
		local keeperCol = col
		if math.random() >= reads then
			repeat
				keeperCol = math.random(1, 3)
			until keeperCol ~= col
		end
		aimed.lastAimCol = col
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
				finishChance(m, c, "goal", nil, wrongWay and string.format(keeperCol == 2 and "%s never moved!" or "%s went the wrong way!", c.keeperE.player.name)
					or spot == "high" and "Right into the top corner: he couldn't reach it!" or "Too good for him, even though he guessed right!")
			elseif wrongWay and quality ~= "tame" then
				shot.outcome = "post"
				finishChance(m, c, "miss", string.format(keeperCol == 2 and "%s leaves the keeper standing... and hits the post!" or "%s sends the keeper the wrong way... and hits the post!", name), "So close!")
			else
				shot.outcome = "save"
				shot.keeperCol = col -- he's there to catch it (a weak one could be "saved" while he dived the other way)
				finishChance(m, c, "save", nil, quality == "tame" and "Not enough power on it"
					or string.format("%s guessed the right way!", c.keeperE.player.name))
			end
		end
	else
		-- nobody's taking it: the stats decide, as in any other chance
		local goalOdds = c.penalty and PENALTY_RATE or FINISH_RATE * 2 * edge(c.shot, c.keeper)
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
	if c.versus then
		-- the keeper's end of it, for his screen (left and right turned round)
		local function turned(s)
			return { outcome = s.outcome, col = 4 - (s.col or 2), row = s.row, keeperCol = 4 - (s.keeperCol or 2), keeperRow = s.keeperRow,
				quality = s.quality, penalty = s.penalty, freekick = s.freekick, timing = "good" }
		end
		if c.saveOnly then -- (worked out from the keeper's end already: turn it for the shooter instead)
			m.lastSave = shot
			m.lastSave.defend = true
			shot = turned(shot)
		else
			m.lastSave = turned(shot)
			m.lastSave.defend = true
		end
	end
	if aim or c.defend or c.versus then
		-- the screen already acted this one out, so it isn't played twice
		for idx = c.firstShotEvent, #m.events do
			local kind = m.events[idx].kind
			if kind == "goal" or kind == "save" or kind == "miss" then
				m.events[idx].yours = true
				-- player v player: whose screen has acted it out (a shooter who never took his shot sees it as a normal one)
				m.events[idx].by = c.versus and (aim and not c.saveOnly and "both" or c.def.side) or mover
				m.events[idx].dived = aim ~= nil -- (21 Dec) a YOUR SAVE let go by (SKIP, no tap) doesn't count as your save
			end
		end
	end
	shot.who = c.shooter.player.name
	m.lastShot = shot
	if c.shootout then
		if m.pens then CUP.taken(m, c) end
		return
	end
	endOfMinute(m, c.minute)
end

-- PENALTY SHOOTOUT (DuelServer): the next kick, waiting for both players: which = "home" or "away" shoots, n = his n-th kick.
-- Best finisher first, everyone but the keeper takes one before anybody has a second. No minutes pass (takeShot leaves the clock alone).
local function spotKick(m, which, n)
	local att, def = m.sides[which == "away" and 2 or 1], m.sides[which == "away" and 1 or 2]
	local takers = {}
	for i, e in ipairs(att.xi) do
		if e.line ~= "GK" and not e.sentOff then table.insert(takers, { e = e, i = i }) end
	end
	table.sort(takers, function(x, y) if x.e.s.att ~= y.e.s.att then return x.e.s.att > y.e.s.att end return x.i < y.i end)
	local taker = takers[(n - 1) % #takers + 1].e
	att.shots += 1
	m.pending = {
		minute = m.minute, att = att, def = def, shooter = taker, penalty = true, versus = true, shootout = true, firstShotEvent = #m.events + 1,
		passer = taker, defender = pickWeighted(def.xi, DEFENDERS, "def") or keeperOf(def.xi), keeperE = keeperOf(def.xi),
		shot = taker.s.att * att.form, keeper = def.r.keeper * def.form,
	}
	return m.pending
end
-- a cup tie's shootout, against the computer: the next kick is YOUR SHOT or YOUR SAVE (or neither, when nobody's playing it)
function CUP.kick(m)
	local side = #m.pens.home == #m.pens.away and "home" or "away"
	local c = spotKick(m, side, #m.pens[side] + 1)
	c.versus = m.duel ~= nil or nil -- (two players: one shoots, the other dives)
	c.att.shots -= 1 -- (a shootout isn't in the match's numbers)
	c.before = { #m.events }
	for i, x in ipairs(m.sides) do c.before[i + 1] = { goals = x.goals, shots = x.shots, onTarget = x.onTarget } end
	if m.youSave and m.youSave ~= side then
		c.defend, c.tell, c.tellRow = true, math.random(1, 3), math.random(1, 2)
	end
end
-- a shootout and nothing else, against the computer (DuelServer's Pens.solo): m is a match that's only just been started
-- ease = 1 (a kind one) to 0 (a cup tie's) and on below that: how well their man hides it, how often he misses, how often their keeper reads you
function CUP.only(m, ease)
	m.pensEase = ease
	m.pens = { home = {}, away = {} }
	m.youShoot, m.youSave = "home", "home"
	CUP.kick(m)
end
-- taken: it goes on the list, and the match itself (score, scorers, shots) stays as it was after 120 minutes
function CUP.taken(m, c)
	local P = m.pens
	table.insert(P[c.att.side], m.lastShot.outcome == "goal")
	while #m.events > c.before[1] do table.remove(m.events) end
	for i, x in ipairs(m.sides) do for k, v in pairs(c.before[i + 1]) do x[k] = v end end
	P.won = CUP.winner(P.home, P.away, CUP.kicks)
	if not P.won then CUP.kick(m) end
end
-- all the way to the end, extra time and penalties too, with the stats deciding every stop
-- LEAVE A MATCH AND YOU LOSE IT (Mark, 29 Dec: "No quit scumming if you leave a game while in play you take the L"). side = who left.
-- 0-3, or the score as it stands if he's already losing by three or more; in a shootout he misses the rest and they score theirs.
-- m.scored = what was really scored (goals nobody scored don't pay). Nothing more happens in the match after this.
function CUP.forfeit(m, side)
	if m.forfeit or m.pens and m.pens.won or not m.pens and not m.pending and m.minute >= CUP.last(m) then return end
	local him, them = m.sides[side == "away" and 2 or 1], m.sides[side == "away" and 1 or 2]
	m.forfeit, m.pending = side, nil
	m.scored = { home = m.sides[1].goals, away = m.sides[2].goals }
	m.playedTo = m.minute -- (minutes on the pitch stop here)
	local score
	if m.pens then
		local P = m.pens
		while not P.won do
			local kicker = #P.home == #P.away and "home" or "away"
			table.insert(P[kicker], kicker ~= side)
			P.won = CUP.winner(P.home, P.away, CUP.kicks)
		end
		score = "on penalties"
	else
		if them.goals - him.goals < 3 then him.goals, them.goals = 0, 3 end
		score = string.format("%d-%d", them.goals, him.goals)
	end
	local last = CUP.last(m)
	say(m, math.min(m.minute + 1, last), string.format("%s have left the match! %s win it %s.", him.team.name, them.team.name, score), them.side, "forfeit")
	m.minute = last
end
function CUP.finish(m)
	if m.forfeit then return end
	playTo(m, 90)
	if CUP.last(m) > 90 then playTo(m, CUP.last(m)) end
	while m.pens and m.pending do takeShot(m, nil) end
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
	if not old or old.sentOff or side.subs >= MAX_SUBS or not player then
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
		if e.hurt and not e.sentOff and squad then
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

-- MAN OF THE MATCH, from what happened: goals 3, the pass for a goal 2, a keeper's save 1,
-- a clean sheet 1, a good quick call 1, a yellow -1, a red -4; the winners get +0.5 and
-- his rating breaks any tie. Can be from either team.
local MOTM_POINTS = { goal = 3, assist = 2, save = 1, cleanSheet = 1, goodCall = 1, yellow = -1, red = -4, won = 0.5 }
local function manOfTheMatch(m)
	local score, info = {}, {}
	local function add(side, name, pts)
		local k = side .. "|" .. tostring(name)
		if score[k] then
			score[k] += pts
		end
	end
	for i, side in ipairs(m.sides) do
		local other = m.sides[3 - i]
		for _, list in ipairs({ side.xi, side.off }) do
			for _, e in ipairs(list) do
				local k = side.side .. "|" .. e.player.name
				info[k] = { side = side.side, name = e.player.name, key = e.key }
				score[k] = (e.player.ovr or 50) / 1000 + (side.goals > other.goals and MOTM_POINTS.won or 0)
			end
		end
		if other.goals == 0 then
			add(side.side, keeperOf(side.xi).player.name, MOTM_POINTS.cleanSheet)
		end
	end
	for _, ev in ipairs(m.events) do
		local other = ev.side == "home" and "away" or "home"
		if ev.kind == "goal" then
			add(ev.side, ev.who, MOTM_POINTS.goal)
			if ev.passer and ev.passer ~= ev.who then
				add(ev.side, ev.passer, MOTM_POINTS.assist)
			end
		elseif ev.kind == "save" then
			add(other, ev.against, MOTM_POINTS.save)
		elseif ev.kind == "card" then
			add(ev.side, ev.who, ev.card == "red" and MOTM_POINTS.red or MOTM_POINTS.yellow)
		elseif ev.kind == "choice" and ev.good then
			add(ev.side, ev.who, MOTM_POINTS.goodCall)
		end
	end
	local best, bestScore
	for k, v in pairs(score) do
		if not bestScore or v > bestScore or (v == bestScore and k < best) then
			best, bestScore = k, v
		end
	end
	return best and info[best] or nil
end

-- Everything about the match so far
local function result(m)
	local sides = m.sides
	local total = math.max(1, sides[1].attacks + sides[2].attacks)
	local homePossession = math.floor(100 * sides[1].attacks / total + 0.5)
	local function minutes(side)
		local list = {}
		for _, e in ipairs(side.xi) do
			table.insert(list, { key = e.key, player = e.player, minutes = (e.offAt or m.playedTo or m.minute) - (e.on or 0) })
		end
		for _, e in ipairs(side.off) do
			table.insert(list, { key = e.key, player = e.player, minutes = (e.off or m.playedTo or m.minute) - (e.on or 0) })
		end
		return list
	end
	return {
		homeGoals = sides[1].goals,
		awayGoals = sides[2].goals,
		minute = m.minute,
		finished = m.minute >= CUP.last(m) and not (m.pens and not m.pens.won),
		last = CUP.last(m), extra = m.extra, pens = m.pens, -- (a cup tie: see CUP)
		events = m.events,
		notes = m.notes,
		homeXI = sides[1].xi,
		awayXI = sides[2].xi,
		attacks = m.attacks,
		efforts = m.efforts,
		injuries = m.injuries,
		cards = m.cards,
		forfeit = m.forfeit, scored = m.scored, -- (somebody left: see CUP.forfeit)
		motm = not m.forfeit and m.minute >= CUP.last(m) and not m.pending and manOfTheMatch(m) or nil,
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

-- HALF-TIME COACH (Mark 21 Dec: "a half-time tactics tip... make sure there's a graphic
-- involved with it so they learn through seeing"). Looks only: it reads the match, never
-- changes it. Three zones of the pitch, each compared with the other team's matching zone:
--   DEF = your defence v their attack, MID = your midfield v theirs, ATT = your attack v
--   their defence. 1 = the usual match-up (COACH_PAR), above = better than usual.
-- Their style for the second half: a computer club changes at half time (managerChanges),
-- so theyChange = true predicts that (losing -> ATTACK, 2+ up -> DEFEND).
local COACH_EVEN = 0.08 -- within 8% either way = EVEN
-- An attack total is usually smaller than a defence total (LINE_JOBS), so attack v defence is
-- measured against the usual ratio: the median of every club v every club at kick off, both
-- NEUTRAL (8930 pairs, 21 Dec 2026: quartiles 0.71 / 0.84 / 1.02). Re-measure if LINE_JOBS change.
local COACH_PAR = 0.84
local COUNTER = { NEUTRAL = "ATTACK", DEFEND = "NEUTRAL", ATTACK = "DEFEND" } -- what beats each style
local function coach(m, which, theyChange)
	local me = sideOf(m, which)
	local them = me == m.sides[1] and m.sides[2] or m.sides[1]
	local a, b = me.r, them.r
	local function verdict(x)
		return x >= 1 + COACH_EVEN and "good" or x <= 1 - COACH_EVEN and "bad" or "even"
	end
	local zones = {}
	local function zone(key, label, mine, theirs)
		local ratio = mine / math.max(0.0001, theirs)
		table.insert(zones, { key = key, label = label, ratio = math.floor(ratio * 100 + 0.5) / 100, verdict = verdict(ratio) })
	end
	zone("DEF", "DEFENCE", a.defence * COACH_PAR, b.attack)
	zone("MID", "MIDFIELD", a.control, b.control)
	zone("ATT", "ATTACK", a.attack, b.defence * COACH_PAR)
	-- their style next half
	local now = cleanStyle(them.style)
	local next, why = now, nil
	if theyChange then
		local diff = them.goals - me.goals
		if diff < 0 and now ~= "ATTACK" then
			next, why = "ATTACK", "losing"
		elseif diff >= 2 and now ~= "DEFEND" then
			next, why = "DEFEND", "winning"
		end
	end
	local mine = cleanStyle(me.style)
	local best = COUNTER[next]
	local total = math.max(1, me.attacks + them.attacks)
	local out = {
		zones = zones, you = mine, them = next, themNow = now, why = why, best = best,
		possession = math.floor(100 * me.attacks / total + 0.5), shots = me.shots, theirShots = them.shots,
		tips = {},
	}
	-- 1-2 short tips, most useful first: hurt, the style battle, the weakest zone, tired legs, out of position
	local function tip(kind, textLine, extra)
		local t = { kind = kind, text = textLine }
		for k, v in pairs(extra or {}) do
			t[k] = v
		end
		table.insert(out.tips, t)
	end
	local hurt, tired, wrong
	for slot, e in ipairs(me.xi) do
		if not e.sentOff then
			local legs = energy(e, m.minute)
			if e.hurt and not hurt then
				hurt = { e = e, slot = slot }
			elseif not e.hurt and legs < 0.85 and (not tired or legs < tired.legs) then
				tired = { e = e, slot = slot, legs = legs }
			end
			if e.outOfPosition and e.line ~= "GK" and not wrong then
				wrong = { e = e, slot = slot }
			end
		end
	end
	if hurt then
		tip("hurt", string.format("%s is hurt. Take him off and bring on a %s.", hurt.e.player.name, hurt.e.role), { slot = hurt.slot })
	end
	if why then
		tip("style", string.format("%s, so they'll come out %s. %s beats %s!", why == "losing" and "They're losing" or "They're 2 goals up", next == "ATTACK" and "ATTACKING" or "DEFENDING", best, next), { best = best })
	elseif mine == best then
		tip("style", string.format("Your %s beats their %s. Keep it!", mine, next), { best = best, keep = true })
	else
		tip("style", string.format("They play %s. %s beats %s: try %s.", next, best, next, best), { best = best })
	end
	local worst
	for _, z in ipairs(zones) do
		if z.verdict == "bad" and (not worst or z.ratio < worst.ratio) then
			worst = z
		end
	end
	if worst then
		local words = {
			DEF = "Their forwards are too quick for your defence. Bring on a better DEFENDER.",
			MID = string.format("They're winning the midfield (you've had %d%% of the ball). A better MIDFIELDER would help.", out.possession),
			ATT = "Your forwards can't get past their defence. Bring on a better STRIKER.",
		}
		tip("zone", words[worst.key], { zone = worst.key })
	end
	if tired then
		tip("tired", string.format("%s is tired (LEGS %d%%). Fresh legs from the bench!", tired.e.player.name, math.floor(tired.legs * 100 + 0.5)), { slot = tired.slot })
	end
	if wrong then
		tip("position", string.format("%s is out of position at %s: he plays worse there.", wrong.e.player.name, wrong.e.role), { slot = wrong.slot })
	end
	while #out.tips > 2 do
		table.remove(out.tips)
	end
	return out
end

-- WHY YOU WON OR LOST (22 Dec, GPT's review: the boys should see what made the difference). One true reason from
-- the match just played, and what to try next time. Looks only: it reads the match, never changes it.
-- ratings = { home, away } at kick-off. Gives { text, tip (nil after a win), kind }. Short: it goes on the full-time card.
-- Only a clear difference counts (the limits below); the biggest one is shown. Weights are roughly "how many goals".
local function why(m, which, ratings)
	local me = sideOf(m, which)
	local them = me == m.sides[1] and m.sides[2] or m.sides[1]
	local helped, hurt = {}, {}
	local function add(list, kind, weight, textLine, tip)
		table.insert(list, { kind = kind, weight = weight, text = textLine, tip = tip })
	end
	-- style: on top for at least 30 minutes more than the other side
	local net = (me.styleMins or 0) - (them.styleMins or 0)
	if net >= 30 then
		add(helped, "style", net / 90 * 1.2, string.format("Your %s beat their %s!", me.styleBeat[1], me.styleBeat[2]))
	elseif net <= -30 then
		local a, b = them.styleBeat[1], them.styleBeat[2]
		add(hurt, "style", -net / 90 * 1.2, string.format("Their %s beat your %s.", a, b), string.format("%s beats %s: try it!", COUNTER[a], a))
	end
	-- cards
	local reds = (them.reds or 0) - (me.reds or 0)
	if reds > 0 then
		add(helped, "red", 1.1 * reds, string.format("They were down to %d men!", 11 - them.reds))
	elseif reds < 0 then
		add(hurt, "red", -1.1 * reds, string.format("You were down to %d men.", 11 - me.reds), "Tired legs get more cards. Rest them!")
	end
	-- the scout's man (you paid to know about him)
	if me.marking then
		local scored = 0
		for _, ev in ipairs(m.events) do
			if ev.kind == "goal" and ev.side == them.side and ev.who == me.marking then scored += 1 end
		end
		if scored == 0 then add(helped, "scout", 0.6, string.format("Your scout got it right: %s never scored!", me.marking)) end
	end
	-- the ball
	local total = me.attacks + them.attacks
	local ball = total >= 8 and math.floor(100 * me.attacks / total + 0.5) or 50
	if ball >= 56 then
		add(helped, "ball", (ball - 50) / 14, string.format("You won the midfield: %d%% of the ball!", ball))
	elseif ball <= 44 then
		add(hurt, "ball", (50 - ball) / 14, string.format("They won the midfield: %d%% of the ball.", 100 - ball), "A better MIDFIELDER would help.")
	end
	-- the better team on paper
	local gap = ratings and ratings.home and ratings.away and math.floor(ratings.home + 0.5) - math.floor(ratings.away + 0.5) or 0
	if which == "away" then gap = -gap end
	if gap >= 4 then
		add(helped, "rating", gap / 9, string.format("Better players: you're rated %d higher!", gap))
	elseif gap <= -4 then
		add(hurt, "rating", -gap / 9, string.format("They're rated %d higher than you.", -gap), "Keep playing: your lads level up!")
	end
	-- the team sheet
	local wrong, tired = 0, 0
	for _, e in ipairs(me.xi) do
		if e.outOfPosition then wrong += 1 end
		if (e.fit or 100) < 60 then tired += 1 end
	end
	if wrong > 0 then
		add(hurt, "position", 0.35 * wrong, wrong == 1 and "One man was out of position." or wrong .. " men were out of position.", "AUTO PICK puts them right.")
	end
	if tired >= 2 then
		add(hurt, "tired", 0.2 * tired, tired .. " of your men were tired.", "AUTO PICK rests tired men.")
	end
	-- chances: keepers and finishing
	local mySaves, theirSaves = math.max(0, them.onTarget - them.goals), math.max(0, me.onTarget - me.goals)
	if mySaves >= 4 and mySaves > theirSaves then
		add(helped, "saves", mySaves / 8, string.format("Your keeper was brilliant: %d saves!", mySaves))
	end
	if theirSaves >= 4 and theirSaves > mySaves then
		add(hurt, "saves", theirSaves / 8, string.format("Unlucky! Their keeper made %d saves.", theirSaves), "Play like that again. A better STRIKER helps!")
	end
	local function best(list)
		local top
		for _, x in ipairs(list) do if not top or x.weight > top.weight then top = x end end
		return top
	end
	if me.goals > them.goals then
		local x = best(helped)
		if not x then
			x = gap <= -4 and { kind = "underdog", text = string.format("What a win! They're rated %d higher!", -gap) }
				or { kind = "goals", text = string.format("%d goal%s from %d shot%s: great finishing!", me.goals, me.goals == 1 and "" or "s", me.shots, me.shots == 1 and "" or "s") }
		end
		return { kind = x.kind, text = x.text }
	end
	local x = best(hurt)
	if x then return { kind = x.kind, text = x.text, tip = x.tip } end
	if me.goals == them.goals then
		return { kind = "even", text = "Two even teams!", tip = "Try another style at half time." }
	end
	return { kind = "goals", text = string.format("Close one! Shots: you %d, them %d.", me.shots, them.shots), tip = "Try another style at half time." }
end

------------------------------------------------------------
return {
	why = why,
	coach = coach,
	COACH_EVEN = COACH_EVEN,
	COUNTER = COUNTER,
	simulateMatch = simulateMatch,
	startMatch = startMatch,
	mark = mark,
	dangerMan = dangerMan,
	playTo = playTo,
	setStyle = setStyle,
	substitute = substitute,
	managerChanges = managerChanges,
	result = result,
	takeShot = takeShot,
	spotKick = spotKick,
	onlyPens = CUP.only,
	shootoutWinner = CUP.winner,
	lastMinute = CUP.last,
	KICKS = CUP.kicks,
	finish = CUP.finish,
	forfeit = CUP.forfeit,
	pendingShot = pendingShot,
	pendingSide = pendingSide,
	pendingFor = pendingFor,
	YOUR_SHOTS = YOUR_SHOTS,
	YOUR_SAVES = YOUR_SAVES,
	CHOICES = CHOICES,
	CHOICE_KINDS = CHOICE_KINDS,
	MOTM_POINTS = MOTM_POINTS,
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
