-- TOWN LIFE (Mark, 2 Jan 2027, version 303): people about the town, stalls that give you something, FIVE SHOTS as a real game, the
-- crowd at League Arch and the evening light. ModuleScript named exactly `TownLife`, in ReplicatedStorage. Missing = the town and the
-- stadium are still there, without these.
--
-- TownLife.server(ctx) and TownLife.client(ctx) are called once each (StickerServer, StickerBook).
-- FIVE SHOTS: the server takes two numbers from the shooter (how far across, how high), says what happened and every screen draws the
-- same kick. It pays nothing and saves nothing: points for the board only, so there's nothing to win by cheating it.
-- The walkers and the crowd's wave are drawn by each screen for itself: the server does nothing for them.

local TownLife = {}
local V, C, A = Vector3.new, Color3.fromRGB, CFrame.Angles
local NAVY, GOLD, WHITE, TEAL = C(16, 38, 66), C(255, 196, 35), C(252, 246, 225), C(16, 147, 148)
TownLife.SKIN = { C(147, 86, 52), C(240, 176, 113), C(97, 55, 36), C(211, 139, 88) }
TownLife.SHIRT = { C(214, 58, 58), C(48, 104, 206), C(250, 196, 48), C(56, 156, 92), C(240, 126, 48), C(126, 82, 190), C(244, 244, 244) }
TownLife.HAIR = { C(56, 39, 34), C(30, 26, 30), C(168, 110, 52), C(224, 186, 110), C(150, 150, 156) }

------------------------------------------------------------ the afternoon light
-- A bright Saturday afternoon, tuned under the real place's own lighting (soft shadows, light off the sky). Don't add a Sky: it puts a
-- hard blue line along the horizon.
-- ON = false puts the place's own light back.
TownLife.SKY = { ON = true, clock = 16.2, bright = 3, ambient = C(138, 130, 120), outdoor = C(150, 145, 138), top = C(50, 34, 10),
	haze = C(214, 226, 240), decay = C(150, 170, 200), density = 0.24, hazy = 0.5, glare = 0, glow = 0.3, rich = 0.1, deep = 0.06, tint = C(255, 249, 238) }
function TownLife.evening()
	local s = TownLife.SKY
	if not s.ON then return end
	local L = game:GetService("Lighting")
	L.ClockTime, L.Brightness = s.clock, s.bright
	L.Ambient, L.OutdoorAmbient, L.ColorShift_Top = s.ambient, s.outdoor, s.top
	local air = L:FindFirstChildOfClass("Atmosphere")
	if not air then
		air = Instance.new("Atmosphere")
		air.Parent = L
	end
	air.Color, air.Decay, air.Density, air.Haze, air.Glare = s.haze, s.decay, s.density, s.hazy, s.glare
	local function one(class, values)
		local x = L:FindFirstChildOfClass(class)
		if not x then
			x = Instance.new(class)
			x.Parent = L
		end
		for k, v in pairs(values) do x[k] = v end
	end
	one("BloomEffect", { Intensity = s.glow, Size = 18, Threshold = 2 })
	one("ColorCorrectionEffect", { Saturation = s.rich, Contrast = s.deep, TintColor = s.tint })
end

------------------------------------------------------------ a person: feet at 0, looking along -Z
-- { name, where its middle is, size, what colour, the joint it swings on (legs and arms) }
TownLife.BODY = {
	{ "Leg", V(-0.5, 1, 0), V(0.96, 2, 1), "legs", V(-0.5, 2, 0) },
	{ "Leg", V(0.5, 1, 0), V(0.96, 2, 1), "legs", V(0.5, 2, 0) },
	{ "Arm", V(-1.44, 3.05, 0), V(0.86, 1.9, 0.96), "shirt", V(-1.44, 3.8, 0) },
	{ "Arm", V(1.44, 3.05, 0), V(0.86, 1.9, 0.96), "shirt", V(1.44, 3.8, 0) },
	{ "Body", V(0, 3, 0), V(2, 2, 1), "shirt" },
	{ "Scarf", V(0, 3.95, -0.02), V(1.5, 0.4, 1.24), "scarf" },
	{ "Scarf end", V(0.45, 3.4, -0.56), V(0.42, 1.1, 0.14), "scarf" },
	{ "Head", V(0, 4.68, 0), V(1.5, 1.25, 1.25), "skin" },
	{ "Hair", V(0, 5.16, 0.06), V(1.36, 0.46, 1.32), "hair" },
	{ "Shoe", V(-0.5, 0.26, -0.16), V(0.98, 0.52, 1.36), "shoes", V(-0.5, 2, 0) },
	{ "Shoe", V(0.5, 0.26, -0.16), V(0.98, 0.52, 1.36), "shoes", V(0.5, 2, 0) },
	{ "Hand", V(-1.44, 2.05, -0.02), V(0.74, 0.62, 0.8), "skin", V(-1.44, 3.8, 0) },
	{ "Hand", V(1.44, 2.05, -0.02), V(0.74, 0.62, 0.8), "skin", V(1.44, 3.8, 0) },
	{ "Eyes", V(0, 4.76, -0.64), V(0.78, 0.35, 0.07), "eyes" },
	{ "Smile", V(0.03, 4.36, -0.63), V(0.52, 0.14, 0.07), "eyes" },
}
TownLife.SAME = { [1] = 1, [4] = 1, [10] = 1, [13] = 1 } -- (left leg and its shoe swing with the right arm and its hand)
-- THE PLAYERS' OWN SHAPES (CardPlayer), so the town's people match them: part -> { shape, its size, nudge }. Not here yet = plain blocks
TownLife.ROUND = { Leg = { "knee", V(0.94, 2.1, 1) }, Arm = { "sleeve", V(0.86, 1.95, 0.94) }, Body = { "torso", V(1.98, 2.05, 1.16) }, Head = { "head", V(1.47, 1.44, 1.36) },
	Shoe = { "boot", V(0.9, 0.62, 1.4) }, Hand = { "ball", V(0.66, 0.66, 0.72) }, Eyes = { "eyes", V(0.79, 0.35, 0.07) }, Smile = { "smirk", V(0.52, 0.14, 0.07) } }
TownLife.STYLES = { "hair_short", "hair_swept", "hair_curly", "hair_slick", "hair_long", "hair_short", "hair_bun", "hair_twists" }
local Looks, asked
function TownLife.looks()
	if not asked then
		asked = true
		pcall(function()
			local m = require(game:GetService("ReplicatedStorage"):FindFirstChild("CardPlayer"))
			if m.dressAs and m.shapes() then Looks = m end
		end)
	end
	return Looks
end
local function round(p, name, style)
	local r = TownLife.ROUND[name]
	if name == "Hair" then
		local a = Looks.shapes()[style]
		if not a then return end
		Looks.dressAs(p, style, { a.s[1] * 0.97, a.s[2] * 0.97, a.s[3] * 0.97 }, true)
		-- (where that hair sits on that head, turned round: these people look along -Z)
		p:FindFirstChildOfClass("SpecialMesh").Offset = V(-a.c[1], 4.68 + a.c[2] * 0.97 - 5.16, -a.c[3] * 0.97 - 0.06)
	elseif r then
		Looks.dressAs(p, r[1], { r[2].X, r[2].Y, r[2].Z }, true)
	end
end
-- look = { shirt, legs, skin, hair, scarf (nil = none) }. Gives back the parts in BODY's order (a missing scarf is false)
function TownLife.person(make, at, look)
	local parts = {}
	local rounded = TownLife.looks()
	for i, b in ipairs(TownLife.BODY) do
		local colour = look[b[4]] or b[4] == "shoes" and C(48, 46, 56) or b[4] == "eyes" and C(34, 28, 32) or nil
		if i > 9 and not rounded then colour = nil end
		if colour then
			local p = make("Fan " .. string.lower(b[1]), at * CFrame.new(b[2]), b[3], colour)
			p.CastShadow = b[1] == "Body"
			if rounded then
				round(p, b[1], look.style or "hair_short")
			elseif b[1] == "Head" then
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Head
				mesh.Scale = V(1.05, 1.1, 1.1)
				mesh.Parent = p
				local face = Instance.new("Decal")
				face.Texture = "rbxasset://textures/face.png"
				face.Parent = p
			end
			parts[i] = p
		else
			parts[i] = false
		end
	end
	return parts
end
function TownLife.look(n, scarf)
	return { shirt = TownLife.SHIRT[1 + n % #TownLife.SHIRT], legs = n % 3 == 0 and C(62, 74, 98) or n % 3 == 1 and C(44, 48, 60) or C(120, 106, 88),
		skin = TownLife.SKIN[1 + (n * 3) % #TownLife.SKIN], hair = TownLife.HAIR[1 + (n * 2) % #TownLife.HAIR], style = TownLife.STYLES[1 + n % #TownLife.STYLES], scarf = scarf }
end

------------------------------------------------------------ the stalls
-- Four in the square, four outside League Arch. Free. A pie, hot dog or programme is in your hand for a while; a scarf is in your
-- club's colours and stays on till you take it off at a scarf stall. It's only to look at.
TownLife.KEEP = 45 -- seconds
TownLife.STALLS = {
	{ "pie", V(-31, 0.9, -19), "PIES" }, { "scarf", V(-20, 0.9, -19), "SCARVES" }, { "programme", V(20, 0.9, -19), "PROGRAMMES" }, { "hotdog", V(31, 0.9, -19), "HOT DOGS" },
	{ "pie", V(753, 1, -47) }, { "scarf", V(753, 1, -58) }, { "programme", V(753, 1, 47) }, { "hotdog", V(753, 1, 58) }, -- (the arch's own: LeagueArchArt has the stalls and signs)
}
TownLife.ASK = { pie = "Get a pie", scarf = "Put on a scarf", programme = "Get a programme", hotdog = "Get a hot dog" }
-- what's in his hand: { offset, size, colour, shape }
TownLife.GOODS = {
	pie = { { V(0, 0, 0), V(0.5, 1.15, 1.15), C(206, 142, 74), "Cylinder" }, { V(0, 0.27, 0), V(0.12, 0.9, 0.9), C(232, 178, 104), "Cylinder" } },
	hotdog = { { V(0, 0, 0), V(0.55, 0.45, 1.5), C(226, 170, 100) }, { V(0, 0.22, 0), V(0.3, 0.3, 1.75), C(176, 70, 48) }, { V(0, 0.39, 0), V(0.1, 0.08, 1.4), C(250, 204, 40) } },
	programme = { { V(0, 0.35, 0), V(1, 1.4, 0.12), NAVY }, { V(0, 0.6, -0.07), V(0.8, 0.3, 0.04), GOLD }, { V(0, 0.1, -0.07), V(0.8, 0.5, 0.04), WHITE } },
}
function TownLife.give(character, kind, one, two)
	local old = character:FindFirstChild(kind == "scarf" and "FCGScarf" or "FCGSnack")
	if old then
		old:Destroy()
		if kind == "scarf" then return nil end -- (pressed again: off it comes)
	end
	local holder = character:FindFirstChild(kind == "scarf" and "UpperTorso" or "RightHand") or character:FindFirstChild(kind == "scarf" and "Torso" or "Right Arm")
	if not holder then return nil end
	local m = Instance.new("Model")
	m.Name = kind == "scarf" and "FCGScarf" or "FCGSnack"
	local function stick(offset, size, colour, shape)
		local p = Instance.new("Part")
		p.Name = "Bit"
		p.Size, p.Color, p.Material = size, colour, Enum.Material.SmoothPlastic
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
		if shape then p.Shape = Enum.PartType[shape] end
		local cf = shape == "Cylinder" and CFrame.new(offset) * A(0, 0, math.pi / 2) or CFrame.new(offset)
		p.CFrame = holder.CFrame * cf
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = holder, p, cf
		w.Parent = p
		p.Parent = m
	end
	local s = holder.Size
	if kind == "scarf" then
		local wide = s.X * 0.82 / 5
		for k = -2, 2 do stick(V(k * wide, s.Y / 2 + 0.02, 0), V(wide, 0.42, s.Z + 0.4), k % 2 == 0 and one or two) end
		for k = 0, 2 do stick(V(s.X * 0.22, s.Y / 2 - 0.35 - k * 0.42, -s.Z / 2 - 0.1), V(0.5, 0.42, 0.16), k % 2 == 0 and two or one) end
	else
		-- (an old-style arm is long: its hand is the bottom of it)
		local down = holder.Name == "Right Arm" and -s.Y / 2 or 0
		for _, g in ipairs(TownLife.GOODS[kind]) do stick(V(g[1].X, g[1].Y + down + 0.1, g[1].Z - 0.55), g[2], g[3], g[4]) end
	end
	m.Parent = character
	return m
end

------------------------------------------------------------ FIVE SHOTS
local F = { HALF = 12, HIGH = 8, FROM = 90, GOAL = 120, BALLS = 5, BALL = 0.95, GROUND = 1.09, FLY = 0.62, IDLE = 60, READY = 0.5 }
TownLife.five = F
F.ACROSS = { 1.5, 1.3, 1.12, 0.96, 0.82 } -- seconds for the marker to go from one side to the other, ball by ball
F.UP = { 1.15, 1, 0.88, 0.78, 0.7 } -- and from the grass to over the bar
F.REACH = { 0.24, 0.28, 0.32, 0.36, 0.4 } -- how far either side of his dive he gets to (the goal's half width is 1)
F.DIVE = 0.62 -- where he dives to
local function wave(t, secs)
	local u = (t / secs) % 2
	return u > 1 and 2 - u or u
end
function F.across(ball, t) return (wave(t + F.ACROSS[ball] / 2, F.ACROSS[ball]) * 2 - 1) * 1.12 end -- (starts in the middle)
function F.up(ball, t) return wave(t, F.UP[ball]) * 1.2 end
-- x: -1 to 1 = post to post. y: 0 to 1 = grass to bar. dive: -1, 0 or 1. Gives back what happened and the points
function F.result(ball, x, y, dive)
	if y > 1.05 then return "over", 0 end
	if math.abs(x) > 1.04 then return "wide", 0 end
	if math.abs(x) > 0.96 or y > 0.95 then return "post", 0 end
	if math.abs(x) > 0.74 and y > 0.68 then return "corner", 2 end -- top corner: he never gets there
	if y <= 0.82 and math.abs(x - dive * F.DIVE) <= F.REACH[ball] then return "saved", 0 end
	return "goal", 1
end
-- which way he goes: a guess, leaning to where you've been putting them
function F.guess(been, r)
	local w = { 1 + (been[-1] or 0) * 0.8, 0.7 + (been[0] or 0) * 0.8, 1 + (been[1] or 0) * 0.8 }
	r = r * (w[1] + w[2] + w[3])
	return r < w[1] and -1 or r < w[1] + w[2] and 0 or 1
end
-- the ball t seconds after it's struck: across, above the grass, how far out (the goal line is F.GOAL)
function F.at(k, t)
	local tx, ty = k.x * F.HALF, F.BALL + k.y * (F.HIGH - F.BALL)
	local u = math.min(1, t / F.FLY)
	if t <= F.FLY then
		return tx * u, F.BALL + (ty - F.BALL) * u + 1.5 * u * (1 - u), F.FROM + (F.GOAL - F.FROM) * u
	end
	local s = t - F.FLY
	local side = tx < 0 and -1 or 1
	if k.what == "goal" or k.what == "corner" then return tx, math.max(F.BALL, ty - 16 * s * s), F.GOAL + math.min(2.8, s * 16) end
	if k.what == "saved" then return tx + side * s * 7, math.max(F.BALL, ty + 3 * s - 18 * s * s), F.GOAL - 1.6 - s * 15 end
	if k.what == "post" then return tx - side * s * 5, math.max(F.BALL, ty - 14 * s * s), F.GOAL - s * 17 end
	return tx * (1 + s), math.max(F.BALL, ty + (k.what == "over" and 6 * s or -8 * s * s)), F.GOAL + s * 42
end
F.LAST = F.FLY + 0.9
-- the keeper then: across, the height of his middle, how far he's tipped over (radians)
function F.keeper(k, t)
	local u = math.clamp((t - 0.14) / (F.FLY - 0.14), 0, 1)
	u = u * (2 - u)
	local x, y, tip = k.dive * F.DIVE * F.HALF, 2.9, 0
	if k.what == "saved" then x, y = k.x * F.HALF * 0.86, math.clamp(1.2 + k.y * 5, 1.6, 5) end
	if math.abs(x) > 1.5 then tip = -(x < 0 and -1 or 1) * math.rad(74) if k.what ~= "saved" then y = 2.2 end
	elseif k.what ~= "saved" then y = 3.5 end
	return x * u, 2.9 + (y - 2.9) * u, tip * u
end
TownLife.KEEPER = { shirt = C(250, 204, 40), legs = C(34, 38, 52), skin = TownLife.SKIN[2], hair = TownLife.HAIR[1] }

-- one pitch's goalkeeper, button and board. base = the plot's own frame (depth 82 is its middle), make = the town's part maker
local function spot(base, x, y, d) return base * CFrame.new(x, F.GROUND + y, d - 82) end
TownLife.spot = spot

------------------------------------------------------------ the server
-- ctx = { remotes, tell(player, words), busy(player), name(player), colours(player), kit (TownArt's builders) }
function TownLife.server(ctx)
	local Players = game:GetService("Players")
	local kit = ctx.kit
	local event = Instance.new("RemoteEvent")
	event.Name = "FiveShots"
	event.Parent = ctx.remotes
	local S = { event = event, pitches = {}, goes = {}, today = {} }
	local function rootOf(player)
		local c = player.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return c and h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil, c
	end
	local function ask(part, action, title, range, go)
		local p = Instance.new("ProximityPrompt")
		p.Name = "TownPrompt"
		p.ActionText, p.ObjectText = action, title
		p.MaxActivationDistance = range
		p.RequiresLineOfSight = false
		p.HoldDuration = 0
		p.Parent = part
		p.Triggered:Connect(function(player)
			local root, character = rootOf(player)
			if root and (root.Position - part.Position).Magnitude <= range + 3 then go(player, character) end
		end)
		return p
	end

	-- the best three on this server, on every pitch's board
	function S.board()
		local list = {}
		for _, b in pairs(S.today) do table.insert(list, b) end
		table.sort(list, function(a, b) if a.best ~= b.best then return a.best > b.best end return a.at < b.at end)
		local words = {}
		for i = 1, 3 do
			if list[i] then table.insert(words, string.format("%d. %s  %d", i, list[i].name, list[i].best)) end
		end
		local said = #words > 0 and table.concat(words, "     ") or "NOBODY YET. HAVE A GO!"
		for _, pitch in pairs(S.pitches) do pitch.label.Text = said end
	end
	function S.pitch(id, model, base)
		local make = kit.maker(model)
		local stand = Instance.new("Model")
		stand.Name = "Keeper"
		TownLife.person(kit.maker(stand), spot(base, 0, 0, F.GOAL - 1.2), TownLife.KEEPER)
		stand.Parent = model
		local function board(y, high, words, colour)
			local p = make("Challenge board", spot(base, 0, y, F.GOAL + 1), V(25, high, 0.6), NAVY)
			kit.words(p, words, colour, Enum.NormalId.Front)
			return p:FindFirstChildOfClass("SurfaceGui"):FindFirstChildOfClass("TextLabel")
		end
		board(13, 2.6, "FIVE SHOTS: BEAT THE KEEPER", GOLD)
		local label = board(10.8, 1.7, "", WHITE)
		local mark = make("Kick spot", spot(base, 0, 0.05, F.FROM), V(5, 0.1, 5), GOLD)
		local pitch = { id = id, model = model, base = base, label = label }
		S.pitches[id] = pitch
		pitch.prompt = ask(mark, "PLAY", "Five Shots", 11, function(player) S.go(player, pitch) end)
		S.board()
	end
	function S.drop(id) -- somebody's claimed the plot
		local pitch = S.pitches[id]
		S.pitches[id] = nil
		if pitch and pitch.who then S.leave(pitch.who) end
	end

	local function ball(player, g, first)
		g.readyAt = os.clock()
		event:FireClient(player, "ball", { base = g.pitch.base, id = g.pitch.id, ball = g.ball, points = g.points, first = first, best = S.today[player.UserId] and S.today[player.UserId].best })
	end
	function S.leave(player)
		local g = S.goes[player]
		if not g then return end
		S.goes[player] = nil
		if g.pitch.who == player then
			g.pitch.who = nil
			g.pitch.prompt.Enabled = true
		end
		local root = rootOf(player)
		if root then root.Anchored = false end
		event:FireClient(player, "off")
	end
	function S.go(player, pitch)
		local root, character = rootOf(player)
		if not root or S.pitches[pitch.id] ~= pitch then return end
		if ctx.busy(player) then ctx.tell(player, "Finish what you're doing first!") return end
		if pitch.who and pitch.who ~= player then ctx.tell(player, "Somebody's having a go. You're next!") return end
		local g = S.goes[player]
		if g and not g.over then return end
		if g and g.pitch ~= pitch then S.leave(player) end
		g = { pitch = pitch, ball = 1, points = 0, been = {} }
		S.goes[player] = g
		pitch.who = player
		pitch.prompt.Enabled = false
		root.Anchored = true
		-- a wee step behind the ball and to its left, looking at the goal
		character:PivotTo(spot(pitch.base, -1, 3, F.FROM - 2.8) * A(0, math.pi, 0))
		ball(player, g, true)
	end
	function S.shoot(player, x, y)
		local g = S.goes[player]
		if not g or g.over or g.flying or os.clock() - g.readyAt < F.READY then return end
		if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y then return end
		x, y = math.clamp(x, -1.12, 1.12), math.clamp(y, 0, 1.2)
		if not rootOf(player) then S.leave(player) return end
		g.flying = true
		local dive = F.guess(g.been, math.random())
		local side = x < -0.3 and -1 or x > 0.3 and 1 or 0
		g.been[side] = (g.been[side] or 0) + 1
		local what, points = F.result(g.ball, x, y, dive)
		g.points += points
		event:FireAllClients("kick", { id = g.pitch.id, base = g.pitch.base, who = player.UserId, x = x, y = y, dive = dive, what = what, points = g.points })
		task.delay(F.LAST + 1, function()
			if S.goes[player] ~= g then return end
			g.flying = false
			if g.ball < F.BALLS then
				g.ball += 1
				ball(player, g)
				return
			end
			g.over, g.readyAt = true, os.clock()
			local was = S.today[player.UserId]
			local new = g.points > 0 and (not was or g.points > was.best)
			if new then
				S.today[player.UserId] = { name = ctx.name(player), best = g.points, at = os.clock() }
				S.board()
			end
			event:FireClient(player, "done", { points = g.points, best = math.max(g.points, was and was.best or 0), new = new })
		end)
	end
	event.OnServerEvent:Connect(function(player, what, x, y)
		if what == "shoot" then S.shoot(player, x, y)
		elseif what == "again" then
			local g = S.goes[player]
			if g and g.over then S.go(player, g.pitch) end
		elseif what == "off" then S.leave(player) end
	end)
	Players.PlayerRemoving:Connect(function(player)
		S.leave(player)
		if S.today[player.UserId] then
			S.today[player.UserId] = nil
			S.board()
		end
	end)
	-- off you go if you've stood there doing nothing, lost your character or started a match
	function S.tick(now)
		for player, g in pairs(table.clone(S.goes)) do
			if not g.flying and (now - g.readyAt > F.IDLE or not rootOf(player) or ctx.busy(player)) then S.leave(player) end
		end
	end
	task.spawn(function()
		while true do
			task.wait(1)
			S.tick(os.clock())
		end
	end)

	-- the stalls
	local model = Instance.new("Model")
	model.Name = "TownStalls"
	local make = kit.maker(model)
	S.stalls = {}
	for i, s in ipairs(TownLife.STALLS) do
		local kind, at, words = s[1], s[2], s[3]
		local part
		if words then
			part = make("Market sign", CFrame.new(at.X, 7.9, -16.5), V(6.4, 1.3, 0.3), NAVY)
			kit.words(part, words, GOLD)
			TownLife.person(make, CFrame.new(at.X, at.Y, -21.9) * A(0, math.pi, 0), TownLife.look(i * 2))
		end
		local counter = make("Stall counter top", CFrame.new(at + V(0, 2.2, 0)), V(0.4, 0.2, 0.4), NAVY)
		counter.Transparency = 1
		S.stalls[i] = ask(counter, TownLife.ASK[kind], "Free", 8, function(player, character)
			local now = os.clock()
			if S.last and S.last[player] and now - S.last[player] < 0.7 then return end
			S.last = S.last or setmetatable({}, { __mode = "k" })
			S.last[player] = now
			local one, two = ctx.colours(player)
			local thing = TownLife.give(character, kind, one or GOLD, two or NAVY)
			if thing and kind ~= "scarf" then
				task.delay(TownLife.KEEP, function() if thing.Parent then thing:Destroy() end end)
			end
		end)
	end
	model.Parent = workspace
	return S
end

------------------------------------------------------------ the crowd at League Arch
-- One see-through strip a row and bay with a picture of a full row of supporters on it, so a packed ground costs less than the few
-- block people did. CROWD = the uploaded picture (assets/league-arch-crowd/crowd-rows.png); "" = LeagueArchArt keeps the block people.
-- The picture is four rows of eight: three of them facing you, and the bottom one their backs (for the other side of the strip).
TownLife.CROWD = ""
TownLife.FAN = 1.9 -- studs a fan
TownLife.TALL = 4.4 -- a row of the picture, in studs
function TownLife.strip(make, cf, wide, pick)
	local n = math.max(1, math.floor(wide / TownLife.FAN))
	local p = make("Crowd strip", cf * CFrame.new(0, TownLife.TALL / 2, 0), V(n * TownLife.FAN, TownLife.TALL, 0.05), WHITE)
	p.Transparency, p.CastShadow = 1, false
	for _, side in ipairs({ { Enum.NormalId.Front, pick % 3 }, { Enum.NormalId.Back, 3 } }) do
		local t = Instance.new("Texture")
		t.Face = side[1]
		t.Texture = string.match(TownLife.CROWD, "^%d+$") and "rbxassetid://" .. TownLife.CROWD or TownLife.CROWD
		t.StudsPerTileU, t.StudsPerTileV = TownLife.FAN * 8, TownLife.TALL * 4
		t.OffsetStudsU, t.OffsetStudsV = (pick * 5 % 8) * TownLife.FAN, side[2] * TownLife.TALL
		t.Parent = p
	end
	return n
end
-- the wave: how far up a strip is, `turn` round the ground (radians), t seconds in. Once round in WAVE, then a rest
TownLife.WAVE, TownLife.REST = 9, 16
function TownLife.lift(turn, t)
	local at = t % (TownLife.WAVE + TownLife.REST)
	if at > TownLife.WAVE then return 0 end
	local d = at / TownLife.WAVE * (2 * math.pi + 1) - 0.5 - turn % (2 * math.pi)
	return math.abs(d) < 0.5 and math.cos(d * math.pi) ^ 2 * 1.3 or 0
end

------------------------------------------------------------ the people walking about
-- { from, to } along clear pavement (tests/streets.lua checks nothing's in the way)
TownLife.WALKS = {
	{ V(-232, 1.04, 8.8), V(-176, 1.04, 8.8) }, { V(-60, 1.04, 8.8), V(-112, 1.04, 8.8) },
	{ V(-50, 1.04, 8.8), V(-6, 1.04, 8.8) }, { V(56, 1.04, 8.8), V(6, 1.04, 8.8) },
	{ V(66, 1.04, 8.8), V(140, 1.04, 8.8) }, { V(228, 1.04, 8.8), V(150, 1.04, 8.8) },
	{ V(-120, 1.04, -8.8), V(-214, 1.04, -8.8) }, { V(-64, 1.04, -8.8), V(-110, 1.04, -8.8) },
	{ V(-8, 1.04, -8.8), V(-54, 1.04, -8.8) }, { V(4, 1.04, -8.8), V(62, 1.04, -8.8) },
	{ V(150, 1.04, -8.8), V(74, 1.04, -8.8) }, { V(160, 1.04, -8.8), V(228, 1.04, -8.8) },
	{ V(748, 1, 35), V(748, 1, 62) }, { V(748, 1, -62), V(748, 1, -35) },
}
TownLife.SAY = { "Up the %s!", "Did you see that save?", "Referee!", "Two pies, please.", "We're going up this year!", "My cat could've scored that.",
	"Never offside!", "Is it kick off yet?", "I've got a sticker stuck to me.", "Five more for a full page!", "That's a belter of a scarf.", "Mind the puddle.",
	"He's hit the corner flag again.", "I'm only here for the chips." }

------------------------------------------------------------ the traffic and the balloons (each screen draws its own)
-- A red double decker and two cars, round and round the high street and the road to League Arch. They drive on the left, stop for
-- you if you're in the road, and can't push or hurt anybody. { middle, size, colour, shape }: front = -Z, the road's top is 0.
local RED, GLASS, DARK, CREAM = C(214, 48, 52), C(150, 212, 236), C(40, 44, 56), C(252, 244, 224)
local function wheels(list, x, z)
	for _, a in ipairs({ -x, x }) do for _, b in ipairs({ -z, z }) do table.insert(list, { V(a, 1.1, b), V(0.7, 2.2, 2.2), DARK, "Cylinder" }) end end
	return list
end
TownLife.RIDES = {
	bus = wheels({ { V(0, 5.6, 0), V(5.6, 9.2, 17), RED }, { V(0, 4.6, -0.4), V(5.7, 2, 14.4), GLASS }, { V(0, 8.3, 0), V(5.7, 1.9, 15.6), GLASS }, { V(0, 6.3, 0), V(5.74, 0.5, 17.06), CREAM },
		{ V(0, 4.3, -8.5), V(4.6, 2.6, 0.16), GLASS }, { V(0, 8.3, -8.5), V(4.8, 1.9, 0.16), GLASS }, { V(0, 10.35, 0), V(5.4, 0.4, 16.6), CREAM }, { V(0, 6.6, -8.56), V(4.4, 1, 0.2), DARK, words = "9 LEAGUE ARCH" },
		{ V(-1.9, 2, -8.54), V(0.8, 0.8, 0.14), C(255, 236, 170) }, { V(1.9, 2, -8.54), V(0.8, 0.8, 0.14), C(255, 236, 170) } }, 2.5, 5.4),
}
local function car(colour)
	return wheels({ { V(0, 2, 0), V(4.6, 1.9, 9.6), colour }, { V(0, 3.6, 0.5), V(4.1, 1.6, 5.2), GLASS }, { V(0, 4.5, 0.5), V(4.2, 0.3, 4.6), colour }, { V(0, 1.4, 0), V(4.7, 0.4, 9.9), DARK },
		{ V(-1.5, 2.2, -4.84), V(0.9, 0.6, 0.12), C(255, 240, 190) }, { V(1.5, 2.2, -4.84), V(0.9, 0.6, 0.12), C(255, 240, 190) }, { V(0, 2.3, 4.84), V(4, 0.4, 0.12), C(200, 40, 44) } }, 2.1, 3)
end
TownLife.RIDES.yellow, TownLife.RIDES.blue = car(C(250, 200, 50)), car(C(60, 130, 220))
TownLife.ROAD = { from = -336, to = 700, lane = 4, y = 1.03, pace = 17 }
-- d studs round the loop: out on one side, a half turn, back on the other
function TownLife.drive(d)
	local R = TownLife.ROAD
	local long, turn = R.to - R.from, math.pi * R.lane
	d = d % (2 * (long + turn))
	if d < long then return CFrame.new(R.from + d, R.y, -R.lane) * A(0, -math.pi / 2, 0) end
	d = d - long
	if d < turn then
		local a = d / R.lane
		return CFrame.new(R.to + math.sin(a) * R.lane, R.y, -math.cos(a) * R.lane) * A(0, -math.pi / 2 - a, 0)
	end
	d = d - turn
	if d < long then return CFrame.new(R.to - d, R.y, R.lane) * A(0, math.pi / 2, 0) end
	local a = (d - long) / R.lane
	return CFrame.new(R.from - math.sin(a) * R.lane, R.y, math.cos(a) * R.lane) * A(0, math.pi / 2 - a, 0)
end
-- is somebody in the way? cf = the front half of the ride's road, half = half its length
function TownLife.blocked(cf, half, people)
	for _, p in ipairs(people) do
		local l = cf:Inverse() * p
		if math.abs(l.X) < 3.9 and l.Z < half + 1 and l.Z > -half - 11 and math.abs(l.Y) < 9 then return true end
	end
	return false
end
TownLife.BALLOONS = { { V(-112, 82, -70), 26, "football" }, { V(118, 96, 74), 24, C(246, 120, 96), C(255, 236, 180) }, { V(560, 84, -96), 26, C(90, 180, 226), C(255, 214, 90) } }

-- ctx = { remotes, player, gui, text, btn, box, corner, theme, sounds, dress, windowOpen(), setWindowOpen(on), touch(on), phone(), club() (name, colour, colour), kit }
function TownLife.client(ctx)
	local Run, Input = game:GetService("RunService"), game:GetService("UserInputService")
	local U = { walkers = {}, strips = {} }
	local function eye()
		local cam = workspace.CurrentCamera
		return cam and cam.CFrame.Position or V(0, 0, 0)
	end
	local function sound(key, vol)
		local s = ctx.sounds
		local id = s and s.SOUNDS and s.SOUNDS[key]
		if not id or id == "" or (s.VOLUME or 0) <= 0 then return end
		local o = Instance.new("Sound")
		o.SoundId = id
		o.Volume = (s.VOLUMES[key] or 0.5) * (vol or 1) * s.VOLUME
		o.Parent = ctx.gui
		o:Play()
		task.delay(5, function() o:Destroy() end)
	end

	-- THE WALKERS. Half as many on a phone, and only the near ones move
	local folder = Instance.new("Folder")
	folder.Name = "TownWalkers"
	folder.Parent = workspace
	local _, one, two = ctx.club()
	for i, w in ipairs(TownLife.WALKS) do
		if not ctx.phone() or i % 2 == 1 then
			local look = TownLife.look(i, TownLife.SHIRT[1 + (i * 3) % #TownLife.SHIRT])
			if i % 3 == 1 then look.shirt, look.scarf, U.yours = one or look.shirt, two or look.scarf, true end -- your own fans
			if look.scarf == look.shirt then look.scarf = WHITE end
			local m = Instance.new("Model")
			m.Name = "Walker"
			local k = { from = w[1], to = w[2], long = (w[2] - w[1]).Magnitude, pace = 5.2 + i % 4 * 0.7, at = i * 23 % 97 / 97, yours = i % 3 == 1, model = m }
			k.at = k.at * k.long * 2
			k.parts = TownLife.person(ctx.kit.maker(m), CFrame.new(w[1]), look)
			m.Parent = folder
			table.insert(U.walkers, k)
		end
	end
	local said = {}
	local function speak(k, now)
		if U.talk and now < U.talk or now - (k.spoke or -60) < 40 then return end
		k.spoke, U.talk = now, now + 9
		local n
		repeat n = math.random(#TownLife.SAY) until n ~= said[1]
		said[1] = n
		local line = TownLife.SAY[n]
		if string.find(line, "%%s") then line = string.format(line, k.yours and ctx.club() or "lads") end
		local b = Instance.new("BillboardGui")
		b.Name = "Bubble"
		b.Size = UDim2.fromOffset(190, 34)
		b.StudsOffset = V(0, 2, 0)
		b.MaxDistance, b.AlwaysOnTop = 50, true -- (an awning in front used to cut the words in half)
		b.Adornee = k.parts[8]
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3, t.TextColor3 = WHITE, NAVY
		t.Font, t.TextScaled = Enum.Font.GothamBold, true
		t.Text = " " .. line .. " "
		t.Parent = b
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 15
		cap.Parent = t
		ctx.corner(t, 10)
		b.Parent = k.model
		task.delay(4.5, function() b:Destroy() end)
	end
	-- where a walker is: there and back, turning round at each end
	function U.stand(k)
		local d = k.at % (k.long * 2)
		local back = d > k.long
		local p = k.from + (k.to - k.from) * ((back and k.long * 2 - d or d) / k.long)
		local way = (k.to - k.from) * (back and -1 or 1)
		return CFrame.new(p) * A(0, math.atan2(-way.X, -way.Z), 0), p
	end
	local function walk(dt, now, list, to)
		local from = eye()
		for _, k in ipairs(U.walkers) do
			k.at = k.at + k.pace * dt
			local cf, p = U.stand(k)
			local far = (p - from).Magnitude
			if far < 190 then
				local swing = math.sin(k.at * 1.15) * 0.6
				for i, b in ipairs(TownLife.BODY) do
					local part = k.parts[i]
					if part then
						local at = b[2]
						if b[5] then
							local a = TownLife.SAME[i] and swing or -swing
							table.insert(to, cf * CFrame.new(b[5]) * A(a, 0, 0) * CFrame.new(at - b[5]))
						else
							table.insert(to, cf * CFrame.new(at))
						end
						table.insert(list, part)
					end
				end
				if far < 26 and not ctx.windowOpen() and not U.g then speak(k, now) end
			end
		end
	end

	-- THE TRAFFIC
	local function build(name, list)
		local m = Instance.new("Model")
		m.Name = name
		local make = ctx.kit.maker(m)
		local ride = { parts = {}, sets = {}, half = list[1][2].Z / 2 }
		for i, b in ipairs(list) do
			local p = make(name, CFrame.new(0, -200, 0), b[2], b[3], nil, b[4])
			p.CastShadow = i == 1
			if b.words then ctx.kit.words(p, b.words, C(255, 214, 90), Enum.NormalId.Front) end
			ride.parts[i], ride.sets[i] = p, CFrame.new(b[1])
		end
		m.Parent = folder
		return ride
	end
	U.rides = {}
	do
		local R = TownLife.ROAD
		local round = 2 * (R.to - R.from + math.pi * R.lane)
		for i, name in ipairs({ "bus", "yellow", "blue" }) do
			local ride = build("Ride " .. name, TownLife.RIDES[name])
			ride.d, ride.pace = (i - 1) * round / 3 + 240, R.pace
			U.rides[i] = ride
		end
	end
	local function traffic(dt, list, to)
		local people = {}
		for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then table.insert(people, root.Position) end
		end
		local from = eye()
		local R = TownLife.ROAD
		local round = 2 * (R.to - R.from + math.pi * R.lane)
		for i, ride in ipairs(U.rides) do
			local ahead = U.rides[i % #U.rides + 1]
			local stop = TownLife.blocked(TownLife.drive(ride.d), ride.half, people) or (ahead.d - ride.d) % round < ride.half + ahead.half + 12
			ride.pace = stop and math.max(0, ride.pace - 46 * dt) or math.min(R.pace, ride.pace + 12 * dt) -- (brakes hard, pulls away gently)
			ride.d = ride.d + ride.pace * dt
			local cf = TownLife.drive(ride.d)
			local near = (cf.Position - from).Magnitude < 420
			if near or ride.near then -- (once more when it goes out of sight, so it isn't left standing)
				if not near then cf = CFrame.new(0, -200, 0) end
				ride.near = near
				for k, p in ipairs(ride.parts) do
					table.insert(list, p)
					table.insert(to, cf * ride.sets[k])
				end
			end
		end
	end

	-- THE BALLOONS: they hang over the town and drift a wee bit
	U.balloons = {}
	for i, b in ipairs(TownLife.BALLOONS) do
		local m = Instance.new("Model")
		m.Name = "Balloon"
		local make = ctx.kit.maker(m)
		local k = { parts = {}, sets = {}, at = b[1], turn = i * 2 }
		local size, ball = b[2], b[3] == "football"
		local function bit(name, at, sz, colour, shape, mat)
			local p = make(name, CFrame.new(b[1]) * at, sz, colour, mat, shape)
			p.CastShadow = false
			table.insert(k.parts, p)
			table.insert(k.sets, at)
			return p
		end
		local top = bit("Balloon top", CFrame.new(), V(size, size, size), ball and C(255, 255, 255) or b[3], "Ball")
		if ball and ctx.dress then
			task.spawn(function() -- (the football's picture can come in after we do)
				for _ = 1, 60 do
					pcall(ctx.dress, top)
					if #top:GetChildren() > 0 then break end
					task.wait(1)
				end
			end)
		end
		if not ball then
			for q = 0, 3 do bit("Balloon stripe", A(0, q * math.pi / 4, 0), V(size * 0.16, size * 1.006, size * 1.006), b[4], "Egg") end
		end
		bit("Balloon neck", CFrame.new(0, -size * 0.47, 0), V(size * 0.42, size * 0.3, size * 0.42), ball and RED or b[4], "Egg")
		bit("Balloon basket", CFrame.new(0, -size * 0.86, 0), V(4.4, 3.2, 4.4), C(176, 120, 72), nil, Enum.Material.WoodPlanks)
		bit("Balloon basket rim", CFrame.new(0, -size * 0.86 + 1.7, 0), V(4.9, 0.5, 4.9), CREAM)
		for _, x in ipairs({ -1.9, 1.9 }) do for _, z in ipairs({ -1.9, 1.9 }) do bit("Balloon rope", CFrame.new(x, -size * 0.69, z), V(0.16, size * 0.24, 0.16), DARK) end end
		m.Parent = folder
		table.insert(U.balloons, k)
	end
	function U.float(now, list, to)
		for _, k in ipairs(U.balloons) do
			local cf = CFrame.new(k.at + V(math.sin(now * 0.05 + k.turn) * 14, math.sin(now * 0.31 + k.turn) * 2.2, math.cos(now * 0.06 + k.turn) * 9)) * A(0, now * 0.04 + k.turn, 0)
			for i, p in ipairs(k.parts) do
				table.insert(list, p)
				table.insert(to, cf * k.sets[i])
			end
		end
	end

	-- THE WAVE at League Arch. The strips come and go as Roblox loads the place, so they're looked for again now and then
	local arch = V(897, 0, 0) -- (WorldArt.ARCH_AT)
	local function look(now)
		U.looked = now
		local m = workspace:FindFirstChild("LeagueArch")
		m = m and m:FindFirstChild("Finish")
		for p in pairs(U.strips) do if not p.Parent then U.strips[p] = nil end end
		for _, p in ipairs(m and m:GetChildren() or {}) do
			if p.Name == "Crowd strip" and not U.strips[p] then
				U.strips[p] = { home = p.CFrame, turn = math.atan2(p.Position.Z, p.Position.X - arch.X), up = 0 }
			end
		end
	end
	local function crowd(now, list, to)
		if (eye() - arch).Magnitude > 330 then return end
		if now - (U.looked or -9) > 4 then look(now) end
		for p, s in pairs(U.strips) do
			local up = TownLife.lift(s.turn, now)
			if up ~= s.up then
				s.up = up
				table.insert(list, p)
				table.insert(to, s.home + V(0, up, 0))
			end
		end
	end
	local since = 0
	Run.Heartbeat:Connect(function(dt)
		if not ctx.windowOpen() then -- (every frame: a bus that goes in steps looks broken)
			local list, to = {}, {}
			traffic(math.min(dt, 0.1), list, to)
			U.float(os.clock(), list, to)
			workspace:BulkMoveTo(list, to, Enum.BulkMoveMode.FireCFrameChanged)
		end
		since = since + dt
		if since < 1 / 31 then return end -- (30 times a second is plenty)
		local list, to, now = {}, {}, os.clock()
		if not ctx.windowOpen() then walk(since, now, list, to) end -- (the menu or a match is over the town)
		if not ctx.windowOpen() then crowd(now, list, to) end
		since = 0
		if #list > 0 then workspace:BulkMoveTo(list, to, Enum.BulkMoveMode.FireCFrameChanged) end
	end)

	-- FIVE SHOTS, this screen's side
	local event = ctx.remotes:WaitForChild("FiveShots", 30)
	if not event then return U end
	local T = ctx.theme
	local function plain(name, size, colour)
		local p = Instance.new("Part")
		p.Name = name
		p.Size, p.Color, p.Material = size, colour, Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		p.Parent = workspace
		return p
	end
	local balls, marks = {}, {} -- pitch -> its ball, and which kick it's on
	local function ballOn(id, base)
		local b = balls[id]
		if not b then
			b = plain("FiveBall", V(F.BALL * 2, F.BALL * 2, F.BALL * 2), C(255, 255, 255))
			b.Shape = Enum.PartType.Ball
			if ctx.dress then pcall(ctx.dress, b) end
			balls[id] = b
		end
		marks[id] = (marks[id] or 0) + 1
		b.CFrame = spot(base, 0, F.BALL, F.FROM)
		return b
	end
	local function keeperAt(id, base, x, y, tip)
		local town = workspace:FindFirstChild("Town")
		local block = town and town:FindFirstChild("Neighbourhood" .. id)
		local m = block and block:FindFirstChild("Keeper")
		if not m then return end
		local cf = spot(base, x, y, F.GOAL - 1.2) * A(0, 0, tip) * CFrame.new(0, -2.9, 0)
		for _, p in ipairs(m:GetChildren()) do
			local n = p:GetAttribute("Bit")
			if not n then -- (first time: which bit of him is it?)
				local here = spot(base, 0, 0, F.GOAL - 1.2):Inverse() * p.CFrame
				for i, b in ipairs(TownLife.BODY) do
					if (here.Position - b[2]).Magnitude < 0.1 then n = i end
				end
				if n then p:SetAttribute("Bit", n) end
			end
			local b = n and TownLife.BODY[n]
			if b then
				-- arms up over his head once he's diving
				local arms = b[1] == "Arm" and (math.abs(tip) > 0.2 or y > 3.2)
				p.CFrame = cf * CFrame.new(arms and V(b[2].X * 0.75, 5.2, -0.3) or b[2])
			end
		end
	end
	function U.say(s, good)
		local g = U.g
		if g and g.words then g.words.Text, g.words.TextColor3 = s, good and T.accent or T.text end
	end
	function U.head()
		local g = U.g
		if g and g.top then g.top.Text = string.format("BALL %d OF %d     POINTS %d", g.ball, F.BALLS, g.points) end
	end
	local WORDS = { goal = "GOAL!", corner = "TOP CORNER! 2 POINTS!", saved = "SAVED!", post = "OFF THE FRAME!", over = "OVER THE BAR!", wide = "WIDE!" }
	function U.fly(k)
		local mine = k.who == ctx.player.UserId
		if not mine and (eye() - spot(k.base, 0, 0, F.GOAL).Position).Magnitude > 200 then return end
		local b = ballOn(k.id, k.base)
		local mark, t0, rang, loud = marks[k.id], os.clock(), false, mine and 1 or 0.4
		sound("kick", loud)
		task.spawn(function()
			while marks[k.id] == mark do
				local t = os.clock() - t0
				b.CFrame = spot(k.base, F.at(k, math.min(t, F.LAST))) * A(t * 10, 0, 0)
				keeperAt(k.id, k.base, F.keeper(k, t))
				if t >= F.FLY and not rang then
					rang = true
					local good = k.what == "goal" or k.what == "corner"
					sound(good and "net" or k.what == "post" and "post" or "kick", good and loud or loud * 0.7)
					if good then sound("crowd_cheer", loud * 0.5) elseif mine then sound("crowd_ooh", 0.5) end
					if mine and U.g then
						U.g.points = k.points
						U.say(WORDS[k.what], good)
						U.head()
					end
				end
				if t > F.LAST + 0.7 then break end
				Run.Heartbeat:Wait()
			end
			if marks[k.id] ~= mark then return end
			keeperAt(k.id, k.base, 0, 2.9, 0)
			if not (mine and U.g) then
				b:Destroy()
				balls[k.id] = nil
			end
		end)
	end
	-- the first tap stops it going across, the second stops it going up
	function U.tap()
		local g = U.g
		if not g or not g.live then return end
		local t = os.clock() - g.t0
		if t < F.READY * (g.x and 0.3 or 1) + 0.05 then return end
		if not g.x then
			g.x, g.t0 = F.across(g.ball, t), os.clock()
			U.say("NOW STOP IT HOW HIGH!")
			if g.button then g.button.Text = "SHOOT!" end
			local l = g.button and g.button:FindFirstChild("Label")
			if l then l.Text = "SHOOT!" end
			return
		end
		g.y, g.live = F.up(g.ball, t), false
		event:FireServer("shoot", g.x, g.y)
	end
	function U.stop(quiet)
		local g = U.g
		U.g = nil
		if not g then return end
		for _, o in ipairs({ g.frame, g.line, g.ring }) do o:Destroy() end
		for _, c in ipairs({ g.loop, g.keys }) do c:Disconnect() end
		local cam = workspace.CurrentCamera
		if cam then cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70 end
		if not ctx.windowOpen() then ctx.touch(true) end
		marks[g.id] = (marks[g.id] or 0) + 1
		if balls[g.id] then balls[g.id]:Destroy() balls[g.id] = nil end
		keeperAt(g.id, g.base, 0, 2.9, 0)
		if not quiet then event:FireServer("off") end
	end
	local function area()
		local s = ctx.gui.AbsoluteSize
		return s.X > 0 and s.X or 1280, s.Y > 0 and s.Y or 720
	end
	local function start(info)
		U.stop(true)
		if ctx.windowOpen() then ctx.setWindowOpen(false) end
		local W, H = area()
		local small = H < 500
		local g = { id = info.id, base = info.base, ball = info.ball, points = info.points }
		U.g = g
		ctx.touch(false)
		local f = Instance.new("TextButton") -- (a tap anywhere does it: no wee button to find)
		f.Name = "FiveGo"
		f.Text = ""
		f.AutoButtonColor = false
		f.Selectable = false
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundTransparency = 1
		f.ZIndex = 50
		f.MouseButton1Down:Connect(U.tap)
		f.Parent = ctx.gui
		g.frame = f
		local top = ctx.box(f, math.floor(W / 2 - 170), small and 6 or 16, 340, small and 34 or 44, T.header, "FiveTop")
		ctx.corner(top, 10)
		g.top = ctx.text(top, "", 8, 0, 324, small and 34 or 44, small and 16 or 20, T.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		g.words = ctx.text(f, "", math.floor(W / 2 - 200), small and 44 or 68, 400, small and 30 or 40, small and 19 or 26, T.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		g.words.BackgroundTransparency, g.words.BackgroundColor3 = 0.15, T.header
		ctx.corner(g.words, 8)
		local kw, kh, edge = small and 150 or 220, small and 60 or 76, small and 14 or 40
		g.button = ctx.btn(f, "STOP!", W - kw - edge, H - kh - edge, kw, kh, T.good or T.accent, small and 24 or 32, T.header)
		g.button.Name = "FiveTap"
		g.button.MouseButton1Down:Connect(U.tap)
		local q = ctx.btn(f, "LEAVE", 12, math.floor(H / 2) - 22, small and 90 or 110, 44, T.panel2, 16)
		q.Name = "FiveLeave"
		q.Activated:Connect(function() U.stop() end)
		g.line = plain("FiveLine", V(0.35, F.HIGH, 0.2), GOLD)
		g.ring = plain("FiveRing", V(F.BALL * 2.3, F.BALL * 2.3, 0.3), GOLD)
		g.ring.Transparency = 1
		g.keys = Input.InputBegan:Connect(function(i)
			if Input:GetFocusedTextBox() then return end
			if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA then U.tap() end
		end)
		g.loop = Run.RenderStepped:Connect(function()
			if U.g ~= g then return end
			if ctx.windowOpen() then U.stop() return end
			local cam = workspace.CurrentCamera
			if cam then
				cam.CameraType, cam.FieldOfView = Enum.CameraType.Scriptable, 50
				cam.CFrame = CFrame.lookAt(spot(g.base, -4.5, 8, F.FROM - 19).Position, spot(g.base, 0, 4.2, F.GOAL).Position)
			end
			local t = os.clock() - (g.t0 or 0)
			local x = g.x or F.across(g.ball, t)
			local y = g.y or g.x and F.up(g.ball, t) or 0
			g.line.CFrame = spot(g.base, x * F.HALF, F.HIGH / 2, F.GOAL - 2.4)
			g.ring.CFrame = spot(g.base, x * F.HALF, F.BALL + y * (F.HIGH - F.BALL), F.GOAL - 2.7)
			g.line.Transparency = g.live and (g.x and 0.6 or 0) or 1
			g.ring.Transparency = g.live and g.x and 0 or 1
		end)
	end
	function U.ball(info)
		if info.first or not U.g then start(info) end
		local g = U.g
		g.ball, g.points, g.x, g.y, g.t0, g.live = info.ball, info.points, nil, nil, os.clock(), true
		g.button.Text = "STOP!"
		local l = g.button:FindFirstChild("Label")
		if l then l.Text = "STOP!" end
		U.say("TAP TO STOP THE GOLD LINE")
		U.head()
		ballOn(g.id, g.base)
		keeperAt(g.id, g.base, 0, 2.9, 0)
	end
	function U.done(r)
		local g = U.g
		if not g then return end
		g.live = false
		g.words.Visible, g.button.Visible = false, false
		g.frame:FindFirstChild("FiveLeave").Visible = false
		local W, H = area()
		local w, h = 400, 190
		local c = ctx.box(g.frame, math.floor((W - w) / 2), math.floor((H - h) / 2), w, h, T.header, "FiveDone")
		ctx.corner(c, 12)
		local function line(s, y, tall, size, colour)
			return ctx.text(c, s, 10, y, w - 20, tall, size, colour, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end
		line(r.points >= 8 and "UNREAL!" or r.new and "NEW BEST!" or r.points == 0 and "NOT YOUR DAY!" or "GOOD GO!", 8, 34, 26, T.accent)
		line(r.points == 1 and "1 POINT" or string.format("%d POINTS", r.points), 42, 42, 34, T.text)
		line("Your best today: " .. r.best .. ". Top corners are worth 2!", 86, 24, 15, T.text)
		local again = ctx.btn(c, "GO AGAIN", 16, h - 64, 178, 50, T.good or T.accent, 20, T.header)
		again.Name = "FiveAgain"
		again.Activated:Connect(function()
			if U.g ~= g or g.asked then return end
			g.asked = true
			event:FireServer("again")
		end)
		local out = ctx.btn(c, "DONE", w - 194, h - 64, 178, 50, T.panel2, 20)
		out.Name = "FiveOut"
		out.Activated:Connect(function() U.stop() end)
	end
	event.OnClientEvent:Connect(function(what, info)
		if what == "ball" then U.ball(info)
		elseif what == "kick" then U.fly(info)
		elseif what == "done" then U.done(info)
		elseif what == "off" then U.stop(true) end
	end)
	return U
end

return TownLife
