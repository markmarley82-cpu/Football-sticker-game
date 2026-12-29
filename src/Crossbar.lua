-- CROSSBAR CHALLENGE and the KICK-ABOUT PITCH (Mark, 28 Dec: "the crossbar challenge shouldn't be in my ground, make it a mini
-- game on the map"). ModuleScript named exactly `Crossbar`, in ReplicatedStorage. Missing = neither is there; the rest runs.
--
-- CROSSBAR CHALLENGE: past West Park, in the south-west corner of the town. Five balls. Tap KICK! when the marker's on the gold
-- line to hit the bar; every hit moves you a line further back. Four can play at once, at the same goal, each on his own spot.
-- KICK-ABOUT PITCH: in West Park, two small goals and a ball. Run into it.
--
-- Crossbar.server(ctx) and Crossbar.client(ctx) are called once each (StickerServer, StickerBook). The server decides every kick
-- from where the marker was stopped; every screen in the server then draws the same flight (Crossbar.flight).
-- Coins are only for hitting it, and only so many a day. No clock on it: take as long as you like over a ball.

local Crossbar = {}

Crossbar.AT = Vector3.new(-352, 0.68, 256) -- the middle of the goal line, on the grass. You kick towards +Z.
Crossbar.HALF, Crossbar.HEIGHT = 8.4, 8.4 -- the match pitch's goal (StadiumBuilder.goal(true))
Crossbar.LINES = { 22, 27, 32, 37, 42 } -- how far out each line is
Crossbar.LANES = { -3, 3, -9, 9 } -- where the four stand, across the pitch
Crossbar.BALLS = 5
Crossbar.BALL = 0.75 -- its radius
Crossbar.NEAR = 1.15 -- the middle of the ball this close to the middle of the bar = it hits it
Crossbar.LINE_AT = 0.6 -- where the bar is on the meter, 0 (bottom) to 1 (top)
Crossbar.SPAN = { 14, 17, 20, 23, 26 } -- studs from the bottom of the meter to the top, from each line (more = a thinner gold line)
Crossbar.SWEEP = { 1.2, 1.12, 1.04, 0.97, 0.9 } -- seconds for the marker to go from one end to the other
Crossbar.COINS_HIT, Crossbar.COINS_ALL, Crossbar.COINS_DAY = 5, 10, 60 -- each hit, all five, and the most in a day
Crossbar.IDLE = 90 -- not kicked for this long: he's wandered off, so somebody else can have the spot
Crossbar.READY = 0.6 -- a kick can't come sooner than this after the ball's put down

Crossbar.PITCH = { at = Vector3.new(-327, 0.68, 118), halfX = 14, halfZ = 27, goal = 4.5, high = 5 } -- the kick-about pitch
Crossbar.KICK_NEAR = 3.4

-- what's saved: { best, hits, goes, day, paid }
function Crossbar.clean(saved)
	saved = type(saved) == "table" and saved or {}
	local o = {}
	for _, k in ipairs({ "best", "hits", "goes", "day", "paid" }) do
		local n = tonumber(saved[k])
		o[k] = n and n == n and math.clamp(math.floor(n), 0, 1e9) or 0
	end
	o.best = math.min(o.best, Crossbar.BALLS)
	return o
end

-- how high the ball is when it gets to the goal (above the grass), for the marker stopped at p (0 to 1) from this line
function Crossbar.height(line, p)
	return math.max(Crossbar.BALL, Crossbar.HEIGHT + (p - Crossbar.LINE_AT) * Crossbar.SPAN[line])
end
-- "bar", "over" or "under" (a goal, but that's not the game); close = only just missed
function Crossbar.result(line, p)
	local d = Crossbar.height(line, p) - Crossbar.HEIGHT
	if math.abs(d) <= Crossbar.NEAR then return "bar" end
	return d > 0 and "over" or "under", math.abs(d) <= Crossbar.NEAR + 1.2
end
-- half the gold line's height on the meter (0 to 1)
function Crossbar.gold(line)
	return Crossbar.NEAR / Crossbar.SPAN[line]
end
-- where the marker is, t seconds after the ball's put down: up and down, at a steady speed
function Crossbar.marker(line, t)
	local u = (t / Crossbar.SWEEP[line]) % 2
	return u > 1 and 2 - u or u
end
-- THE FLIGHT: { x, y, z } from the goal line's middle (z = towards the net), every 1/60 s, and when it gets to the goal
-- k = { lane, line, p, x = where along the goal }
function Crossbar.flight(k)
	local out = Crossbar.LINES[k.line]
	local x0, h, R = Crossbar.LANES[k.lane], Crossbar.height(k.line, k.p), Crossbar.BALL
	local what = Crossbar.result(k.line, k.p)
	local secs = 0.5 + out / 85
	local arc = math.min(out * 0.09, h * 0.5)
	local n = math.floor(secs * 60 + 0.5)
	local list = {}
	for i = 0, n do
		local u = i / n
		table.insert(list, { x0 + (k.x - x0) * u, R + (h - R) * u + arc * 4 * u * (1 - u), -out * (1 - u) })
	end
	local G, dt = 60, 1 / 60
	local x, y, z = k.x, h, 0
	local vx, vz = (k.x - x0) / secs, out / secs
	local vy = (h - R) / secs - arc * 4 / secs
	if what == "bar" then -- off the bar: up if it caught the top half of it, down if the bottom, and back out
		vy, vz, vx = (h - Crossbar.HEIGHT) * 9 + 5, -vz * 0.32, vx * 0.6
	end
	for _ = 1, 108 do
		vy -= G * dt
		x, y, z = x + vx * dt, y + vy * dt, z + vz * dt
		if y < R then y, vy, vx, vz = R, -vy * 0.55, vx * 0.75, vz * 0.75 end
		if what == "under" and z > 3.2 then z, vz, vx = 3.2, 0, 0 end -- in the net
		table.insert(list, { x, y, z })
	end
	return list, secs
end

------------------------------------------------------------
-- BUILDING IT (the server, once)
------------------------------------------------------------
local V, C = Vector3.new, Color3.fromRGB
local WHITE, NAVY, GOLD = C(245, 245, 245), C(19, 37, 61), C(255, 213, 65)
local GRASS, GRASS_2 = C(76, 158, 76), C(66, 144, 68)

local function builder(model)
	return function(name, x, y, z, w, h, d, colour, material, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = solid == true, solid == true, false
		p.Size = V(w, h, d)
		p.CFrame = CFrame.new(x, y, z)
		p.Color = colour
		p.Material = material or Enum.Material.SmoothPlastic
		p.CastShadow = w * h * d > 6 and h > 0.5
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
end
local function words(part, face, list, w, h)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(w, h)
	gui.LightInfluence = 0.2
	local made = {}
	for i, l in ipairs(list) do
		local t = Instance.new("TextLabel")
		t.Name = "Words" .. i
		t.Position, t.Size = UDim2.fromScale(0.04, l[2]), UDim2.fromScale(0.92, l[3])
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextColor3 = l[4] or WHITE
		t.Text = l[1]
		t.Parent = gui
		made[i] = t
	end
	gui.Parent = part
	return made
end
-- a goal on its line at x, z; back = +1 or -1, which way the net goes
local function goal(make, x, y, z, half, high, deep, back)
	for _, s in ipairs({ -1, 1 }) do
		make("GoalPost", x + s * half, y + high / 2, z, 0.5, high, 0.5, WHITE, nil, true)
		make("GoalStay", x + s * half, y + high / 2, z + back * deep, 0.22, high, 0.22, C(170, 178, 188))
		local side = make("GoalNet", x + s * half, y + high / 2, z + back * deep / 2, 0.08, high, deep, WHITE)
		side.Transparency = 0.72
	end
	local bar = make("Crossbar", x, y + high, z, half * 2 + 0.5, 0.5, 0.5, WHITE, nil, true)
	make("GoalNet", x, y + high / 2, z + back * deep, half * 2, high, 0.08, WHITE).Transparency = 0.72
	make("GoalNet", x, y + high, z + back * deep / 2, half * 2, 0.08, deep, WHITE).Transparency = 0.72
	return bar
end

function Crossbar.build(parent)
	local model = Instance.new("Model")
	model.Name = "CrossbarChallenge"
	local make = builder(model)
	local A = Crossbar.AT
	-- the grass, in stripes, with a line to kick from at each distance
	local far = Crossbar.LINES[#Crossbar.LINES]
	for i = 0, 5 do
		make("ChallengeGrass", A.X, A.Y - 0.05, A.Z + 4 - (i + 0.5) * (far + 12) / 6, 30, 0.1, (far + 12) / 6, i % 2 == 0 and GRASS or GRASS_2, Enum.Material.Grass, true)
	end
	make("GoalLine", A.X, A.Y + 0.02, A.Z, 30, 0.06, 0.4, WHITE)
	for i, out in ipairs(Crossbar.LINES) do
		make("KickLine", A.X, A.Y + 0.02, A.Z - out - 0.9, 26, 0.06, 0.3, i == #Crossbar.LINES and GOLD or WHITE)
		local n = make("LineNumber", A.X - 14, A.Y + 0.03, A.Z - out - 0.9, 1.8, 0.06, 1.8, NAVY)
		n.CFrame *= CFrame.Angles(0, math.rad(90), 0) -- (the right way up from behind the ball)
		words(n, Enum.NormalId.Top, { { tostring(i), 0.05, 0.9, GOLD } }, 100, 100)
	end
	local bar = goal(make, A.X, A.Y, A.Z, Crossbar.HALF, Crossbar.HEIGHT, 4.2, 1)
	bar.Color = GOLD
	bar.Material = Enum.Material.Neon
	-- the sign and the board, either side of the goal, facing the players
	local FRONT = Enum.NormalId.Front
	for _, s in ipairs({ -1, 1 }) do
		for _, e in ipairs({ -6, 6 }) do make("BoardPost", A.X + s * 21 + e, A.Y + 5, A.Z + 3, 0.5, 10, 0.5, C(118, 141, 157), nil, true) end
	end
	local sign = make("ChallengeSign", A.X + 21, A.Y + 8, A.Z + 2.6, 14, 8, 0.4, NAVY, nil, true)
	words(sign, FRONT, { { "CROSSBAR CHALLENGE", 0.06, 0.42, GOLD }, { "Five balls. Hit the bar!\nEvery hit moves you back.", 0.54, 0.38 } }, 560, 320)
	local board = make("ChallengeBoard", A.X - 21, A.Y + 8, A.Z + 2.6, 14, 8, 0.4, NAVY, nil, true)
	local lines = words(board, FRONT, { { "BEST ON THIS SERVER", 0.05, 0.2, GOLD }, { "Nobody yet. Have a go!", 0.28, 0.16 }, { "", 0.45, 0.16 }, { "", 0.62, 0.16 }, { "", 0.79, 0.16 } }, 560, 320)
	-- where you ask for a go: a stand off to the side (behind the lines it was in front of the camera)
	local stand = make("ChallengeStand", A.X - 26, A.Y + 1.7, A.Z - far - 5, 5, 3.4, 1.4, NAVY, nil, true)
	words(stand, FRONT, { { "HAVE A GO!", 0.15, 0.7, GOLD } }, 300, 200)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CrossbarPrompt"
	prompt.ActionText = "HAVE A GO"
	prompt.ObjectText = "CROSSBAR CHALLENGE"
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = stand

	-- THE KICK-ABOUT PITCH in West Park
	local P = Crossbar.PITCH
	local K = P.at
	for i = 0, 5 do
		make("KickaboutGrass", K.X, K.Y - 0.05, K.Z - P.halfZ + (i + 0.5) * P.halfZ / 3, P.halfX * 2, 0.1, P.halfZ / 3, i % 2 == 0 and GRASS or GRASS_2, Enum.Material.Grass, true)
	end
	for _, s in ipairs({ -1, 1 }) do
		make("KickaboutLine", K.X, K.Y + 0.02, K.Z + s * P.halfZ, P.halfX * 2, 0.06, 0.3, WHITE)
		make("KickaboutLine", K.X + s * P.halfX, K.Y + 0.02, K.Z, 0.3, 0.06, P.halfZ * 2, WHITE)
		goal(make, K.X, K.Y, K.Z + s * P.halfZ, P.goal, P.high, 2.6, s)
	end
	make("KickaboutLine", K.X, K.Y + 0.02, K.Z, P.halfX * 2, 0.06, 0.3, WHITE)
	for _, e in ipairs({ -3, 3 }) do make("BoardPost", K.X + P.halfX + 1.2, K.Y + 3, K.Z + e, 0.4, 6, 0.4, C(118, 141, 157), nil, true) end
	local score = make("KickaboutBoard", K.X + P.halfX + 1, K.Y + 5, K.Z, 0.4, 3.4, 8, NAVY, nil, true)
	local tally = words(score, Enum.NormalId.Left, { { "KICK-ABOUT", 0.06, 0.32, GOLD }, { "0 - 0", 0.42, 0.52 } }, 400, 170)

	-- the way there, by the main road
	for _, e in ipairs({ -3.4, 3.4 }) do make("BoardPost", -341 + e, 3.6, 16, 0.4, 6, 0.4, C(118, 141, 157), nil, true) end
	local way = make("CrossbarWay", -341, 5.4, 15.8, 8.6, 3, 0.3, NAVY, nil, true)
	words(way, FRONT, { { "CROSSBAR CHALLENGE", 0.06, 0.46, GOLD }, { "and kick-about, straight through the park", 0.56, 0.36 } }, 430, 150)
	model.Parent = parent
	return { model = model, prompt = prompt, board = lines, tally = tally[2] }
end

------------------------------------------------------------
-- THE SERVER
-- ctx = { remotes, profiles, busy(player) -> true while he's in a match, push(player), notice(player, words), day() }
------------------------------------------------------------
function Crossbar.server(ctx)
	local Players = ctx.Players
	local built = Crossbar.build(workspace)
	local event = Instance.new("RemoteEvent")
	event.Name = "Crossbar"
	event.Parent = ctx.remotes
	local goes, lanes, today = {}, {}, {} -- player -> his go; lane -> player; user id -> { name, best }
	local S = { goes = goes, lanes = lanes, event = event, built = built, today = today }
	local function rootOf(player)
		local c = player.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return c and h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil, c
	end

	local function showBoard()
		local list = {}
		for _, b in pairs(today) do table.insert(list, b) end
		table.sort(list, function(a, b) if a.best ~= b.best then return a.best > b.best end return a.at < b.at end)
		for i = 1, 4 do
			local b = list[i]
			built.board[i + 1].Text = b and string.format("%s   %d / %d", b.name, b.best, Crossbar.BALLS) or i == 1 and "Nobody yet. Have a go!" or ""
		end
	end

	local function place(player, g)
		local root, character = rootOf(player)
		if not root then return end
		root.Anchored = true
		local A = Crossbar.AT
		-- a wee step behind the ball and to its left (his right foot's on it), facing the goal
		character:PivotTo(CFrame.new(A.X + Crossbar.LANES[g.lane] + 0.9, A.Y + 3, A.Z - Crossbar.LINES[g.line] - 2.6) * CFrame.Angles(0, math.pi, 0))
	end
	local function ball(player, g, first)
		g.readyAt = os.clock()
		event:FireClient(player, "ball", { lane = g.lane, line = g.line, ball = g.ball, hits = g.hits, first = first, best = g.best, menu = g.from ~= nil or nil })
	end
	function S.leave(player)
		local g = goes[player]
		if not g then return end
		goes[player] = nil
		if lanes[g.lane] == player then lanes[g.lane] = nil end
		local root, character = rootOf(player)
		if root then
			root.Anchored = false
			if g.from then character:PivotTo(g.from) end -- he came from the menu: back to where he was
		end
		event:FireClient(player, "off")
	end
	function S.go(player, menu)
		local profile = ctx.profiles[player]
		if not profile then return end
		if ctx.busy(player) then ctx.notice(player, "Finish what you're doing first!") return end
		local root = rootOf(player)
		if not root then return end
		local g = goes[player]
		if g and not g.over then return end
		if not g then
			local lane
			for i = 1, #Crossbar.LANES do
				if not lanes[i] then lane = i break end
			end
			if not lane then ctx.notice(player, "All four spots are taken at the crossbar challenge. Try again in a minute!") return end
			lanes[lane] = player
			g = { lane = lane, from = menu and root.CFrame or nil }
			goes[player] = g
			task.spawn(function() pcall(function() player:RequestStreamAroundAsync(Crossbar.AT, 5) end) end)
		end
		g.line, g.ball, g.hits, g.over = 1, 1, 0, false
		g.best = profile.cross.best
		place(player, g)
		ball(player, g, true)
	end

	function S.finish(player, g)
		local profile = ctx.profiles[player]
		g.over, g.readyAt = true, os.clock()
		if not profile then return end
		local c = profile.cross
		local day = ctx.day()
		if c.day ~= day then c.day, c.paid = day, 0 end
		local coins = g.hits * Crossbar.COINS_HIT + (g.hits == Crossbar.BALLS and Crossbar.COINS_ALL or 0)
		local pay = math.clamp(Crossbar.COINS_DAY - c.paid, 0, coins)
		c.paid += pay
		profile.coins += pay
		c.goes += 1
		c.hits += g.hits
		local new = g.hits > c.best
		c.best = math.max(c.best, g.hits)
		profile.dirty = true
		local t = today[player.UserId]
		if g.hits > 0 and (not t or g.hits > t.best) then
			today[player.UserId] = { name = profile.clubName, best = g.hits, at = os.clock() }
			showBoard()
		end
		event:FireClient(player, "done", { hits = g.hits, best = c.best, new = new or nil, coins = pay, full = coins > pay or nil })
		ctx.push(player)
	end

	function S.kick(player, p)
		local g = goes[player]
		if not g or g.over or g.flying or os.clock() - g.readyAt < Crossbar.READY then return end
		if type(p) ~= "number" or p ~= p then return end
		p = math.clamp(p, 0, 1)
		if not rootOf(player) then S.leave(player) return end
		g.flying = true
		local what, close = Crossbar.result(g.line, p)
		local k = { id = player.UserId, lane = g.lane, line = g.line, p = p, x = (math.random() * 2 - 1) * Crossbar.HALF * 0.6, what = what, close = close or nil }
		if what == "bar" then g.hits += 1 end
		event:FireAllClients("kick", k)
		local _, secs = Crossbar.flight(k)
		task.delay(secs + 1.5, function()
			if goes[player] ~= g then return end
			g.flying = false
			if g.ball >= Crossbar.BALLS then S.finish(player, g) return end
			g.ball += 1
			if what == "bar" then
				g.line = math.min(g.line + 1, #Crossbar.LINES)
				place(player, g)
			end
			ball(player, g)
		end)
	end

	event.OnServerEvent:Connect(function(player, what, value)
		if what == "go" then S.go(player, true)
		elseif what == "again" then
			local g = goes[player]
			if g and g.over then S.go(player) end
		elseif what == "kick" then S.kick(player, value)
		elseif what == "off" then S.leave(player) end
	end)
	built.prompt.Triggered:Connect(function(player) S.go(player) end)
	Players.PlayerRemoving:Connect(function(player) S.leave(player) end)

	-- THE KICK-ABOUT BALL
	local P = Crossbar.PITCH
	local spot = P.at + V(0, 3, 0)
	local football = Instance.new("Part")
	football.Name = "KickaboutBall"
	football.Shape = Enum.PartType.Ball
	football.Size = V(2, 2, 2)
	football.Color = WHITE
	football.Material = Enum.Material.SmoothPlastic
	football.CustomPhysicalProperties = PhysicalProperties.new(0.35, 0.6, 0.6)
	football.CFrame = CFrame.new(spot)
	football.Parent = built.model
	pcall(function() football:SetNetworkOwner(nil) end) -- the server moves it, so everybody sees the same ball
	local K = { ball = football, a = 0, b = 0, kicked = {}, outAt = nil, near = os.clock() }
	S.kickabout = K
	function K.reset()
		football.AssemblyLinearVelocity, football.AssemblyAngularVelocity = V(0, 0, 0), V(0, 0, 0)
		football.CFrame = CFrame.new(spot)
		K.outAt, K.scored = nil, nil
	end
	function K.step(now)
		local at = football.Position
		local x, y, z = at.X - P.at.X, at.Y - P.at.Y, at.Z - P.at.Z
		-- in the goal (the ball all the way over, between the posts and under the bar)
		if not K.scored and math.abs(z) > P.halfZ + 0.8 and math.abs(z) < P.halfZ + 4 and math.abs(x) < P.goal and y < P.high then
			K.scored = true
			if z > 0 then K.a += 1 else K.b += 1 end
			built.tally.Text = string.format("%d - %d", K.a, K.b)
			event:FireAllClients("goal")
			K.outAt = now
		elseif not K.outAt and (math.abs(x) > P.halfX + 2 or math.abs(z) > P.halfZ + 2) then
			K.outAt = now
		end
		if K.outAt and now - K.outAt > 1.6 or y < -20 then K.reset() return end
		if K.scored then return end
		if y < 1.25 then -- rolling: the grass slows it
			local v = football.AssemblyLinearVelocity
			if v.X * v.X + v.Z * v.Z > 1 then football.AssemblyLinearVelocity = V(v.X * 0.9, v.Y, v.Z * 0.9) end
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local root = rootOf(player)
			if root then
				local d = at - root.Position
				local flat = math.sqrt(d.X * d.X + d.Z * d.Z)
				if flat < 60 then K.near = now end
				if flat < Crossbar.KICK_NEAR and flat > 0.05 and math.abs(d.Y) < 4.5 and now - (K.kicked[player] or -1) > 0.3 then
					local v = root.AssemblyLinearVelocity
					local pace = math.sqrt(v.X * v.X + v.Z * v.Z)
					if pace > 2 then -- (standing beside it does nothing)
						K.kicked[player] = now
						-- mostly the way he's running, a bit the way the ball is from him
						local dx, dz = v.X / pace * 0.7 + d.X / flat * 0.3, v.Z / pace * 0.7 + d.Z / flat * 0.3
						local n = math.max(0.1, math.sqrt(dx * dx + dz * dz))
						local hard = math.min(14 + pace * 0.85, 45) -- (seen in Studio: at 20 one touch from the middle was a goal)
						football.AssemblyLinearVelocity = V(dx / n * hard, 7 + pace * 0.25, dz / n * hard)
						event:FireAllClients("touch")
					end
				end
			end
		end
		if now - K.near > 60 and K.a + K.b > 0 then -- everybody's away: nil-nil for the next lot
			K.a, K.b = 0, 0
			built.tally.Text = "0 - 0"
			K.reset()
		end
	end
	Players.PlayerRemoving:Connect(function(player) K.kicked[player] = nil end)
	-- off you go if you've wandered away, lost your character or started a match
	function S.tick(now)
		for player, g in pairs(goes) do
			if not g.flying and (now - g.readyAt > Crossbar.IDLE or not rootOf(player) or ctx.busy(player)) then S.leave(player) end
		end
	end
	task.spawn(function()
		local last = 0
		while true do
			task.wait(0.1)
			local now = os.clock()
			local ok, err = pcall(K.step, now)
			if not ok and not K.warned then K.warned = true warn("[Crossbar] " .. tostring(err)) end
			if now - last > 1 then last = now S.tick(now) end
		end
	end)
	return S
end

------------------------------------------------------------
-- EACH SCREEN
-- ctx = { remotes, player, gui (where its pieces go), phone(), text, btn, box, corner (StickerBook's own), theme, sounds
--         (MatchSounds or nil), dress(part) (the real football, if it's in), windowOpen(), setWindowOpen(on), touch(on), back() }
------------------------------------------------------------
function Crossbar.client(ctx)
	local event = ctx.remotes:WaitForChild("Crossbar", 30)
	if not event then return nil end
	local Run, Input, Players = game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("Players")
	local A, T = Crossbar.AT, ctx.theme
	local U = { g = nil, card = nil }
	local balls, marks = {}, {} -- user id -> his ball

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
	local function near(at, studs)
		local cam = workspace.CurrentCamera
		return cam and (cam.CFrame.Position - at).Magnitude < studs
	end

	local function ballFor(id, lane, line)
		local b = balls[id]
		if not b then
			b = Instance.new("Part")
			b.Name = "ChallengeBall"
			b.Shape = Enum.PartType.Ball
			b.Size = V(Crossbar.BALL * 2, Crossbar.BALL * 2, Crossbar.BALL * 2)
			b.Color = WHITE
			b.Anchored = true
			b.CanCollide, b.CanTouch, b.CanQuery = false, false, false
			b.Parent = workspace
			if ctx.dress then pcall(ctx.dress, b) end
			balls[id] = b
		end
		marks[id] = (marks[id] or 0) + 1 -- (any flight still going stops)
		b.CFrame = CFrame.new(A.X + Crossbar.LANES[lane], A.Y + Crossbar.BALL, A.Z - Crossbar.LINES[line])
		return b
	end
	local function dropBall(id)
		marks[id] = (marks[id] or 0) + 1
		if balls[id] then balls[id]:Destroy() balls[id] = nil end
	end

	-- his leg goes back and through (whichever sort of Roblox body he has)
	local function swing(player)
		local c = player and player.Character
		if not c then return end
		local upper, torso = c:FindFirstChild("RightUpperLeg"), c:FindFirstChild("Torso")
		local hip = upper and upper:FindFirstChild("RightHip") or torso and torso:FindFirstChild("Right Hip")
		if not hip or U.swinging and U.swinging[hip] then return end
		U.swinging = U.swinging or {}
		U.swinging[hip] = true
		local r6 = upper == nil
		task.spawn(function()
			-- (Transform, after the animations each frame: Roblox's new avatar joints won't let anything write C0)
			local t0 = os.clock()
			while hip.Parent do
				local t = os.clock() - t0
				if t > 0.55 then break end
				local a = t < 0.14 and -40 * t / 0.14 or t < 0.26 and -40 + 120 * (t - 0.14) / 0.12 or 80 * (1 - (t - 0.26) / 0.29)
				hip.Transform = r6 and CFrame.Angles(0, 0, math.rad(-a)) or CFrame.Angles(math.rad(a), 0, 0)
				Run.PreSimulation:Wait()
			end
			hip.Transform = CFrame.new()
			U.swinging[hip] = nil
		end)
	end

	-- one kick, on everybody's screen
	function U.fly(k)
		local mine = k.id == ctx.player.UserId
		if not mine and not near(A, 260) then return end
		swing(Players:GetPlayerByUserId(k.id))
		local b = ballFor(k.id, k.lane, k.line)
		local mark = marks[k.id]
		local list, secs = Crossbar.flight(k)
		local loud = mine and 1 or 0.4
		task.spawn(function()
			task.wait(0.2) -- (the leg gets there first)
			if marks[k.id] ~= mark then return end
			sound("kick", loud)
			local t0, rang = os.clock(), false
			while marks[k.id] == mark do
				local t = os.clock() - t0
				local i = math.min(#list, math.floor(t * 60) + 1)
				local at = list[i]
				b.CFrame = CFrame.new(A.X + at[1], A.Y + at[2], A.Z + at[3]) * CFrame.Angles(t * (rang and -6 or 11), 0, 0)
				if t >= secs and not rang then
					rang = true
					if k.what == "bar" then sound("post", loud) sound("crowd_cheer", loud * 0.5)
					elseif k.what == "under" then sound("net", loud) end
					if mine then
						U.say(k.what == "bar" and "OFF THE BAR!" or k.close and "SO CLOSE!" or k.what == "over" and "OVER IT!" or "IN THE NET, BUT NO BAR!", k.what == "bar")
						if k.what ~= "bar" and k.close then sound("crowd_ooh", 0.6) end
						if k.what == "bar" and U.g then U.g.hits += 1 U.head() end
					end
				end
				if i >= #list then break end
				Run.Heartbeat:Wait()
			end
			if not (mine and U.g) and marks[k.id] == mark then dropBall(k.id) end
		end)
	end

	-- YOUR GO: the camera behind you, the meter and the button
	function U.head()
		local g = U.g
		if g and g.top then g.top.Text = string.format("BALL %d OF %d     HITS %d", g.ball, Crossbar.BALLS, g.hits) end
	end
	function U.say(s, good)
		local g = U.g
		if g and g.words then g.words.Text = s g.words.TextColor3 = good and T.accent or T.text end
	end
	local function area()
		local s = ctx.gui.AbsoluteSize
		return s.X > 0 and s.X or 1280, s.Y > 0 and s.Y or 720
	end
	function U.camera(g)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local out = Crossbar.LINES[g.line]
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 55
		-- (over his right shoulder: from the other side he stands in front of his own ball)
		-- far enough back that the ball at his feet is in the picture
		cam.CFrame = CFrame.lookAt(V(A.X + Crossbar.LANES[g.lane] - 5, A.Y + 8.5, A.Z - out - 20), V(A.X, A.Y + 5, A.Z))
	end
	function U.kick()
		local g = U.g
		if not g or not g.live or os.clock() - g.t0 < Crossbar.READY + 0.05 then return end
		g.live = false
		g.stopped = Crossbar.marker(g.line, os.clock() - g.t0)
		event:FireServer("kick", g.stopped)
	end
	function U.stop(quiet)
		local g = U.g
		U.g = nil
		if g then
			if g.frame then g.frame:Destroy() end
			if g.loop then g.loop:Disconnect() end
			if g.keys then g.keys:Disconnect() end
			local cam = workspace.CurrentCamera
			if cam then cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70 end
			if not ctx.windowOpen() then ctx.touch(true) end
			dropBall(ctx.player.UserId)
			if not quiet then event:FireServer("off") end
		end
	end
	local function start(first)
		U.stop(true)
		if ctx.windowOpen() then ctx.setWindowOpen(false) end
		local W, H = area()
		local small = H < 500
		local g = { lane = first.lane, line = first.line, ball = first.ball, hits = first.hits }
		U.g = g
		ctx.touch(false) -- (no thumbstick or jump button in the way)
		local f = Instance.new("Frame")
		f.Name = "CrossbarGo"
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundTransparency = 1
		f.ZIndex = 50
		f.Parent = ctx.gui
		g.frame = f
		local top = ctx.box(f, math.floor(W / 2 - 170), small and 6 or 16, 340, small and 34 or 44, T.header, "CrossbarTop")
		ctx.corner(top, 10)
		g.top = ctx.text(top, "", 8, 0, 324, small and 34 or 44, small and 16 or 20, T.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		g.words = ctx.text(f, "TAP KICK! ON THE GOLD LINE", math.floor(W / 2 - 300), small and 46 or 72, 600, small and 34 or 50, small and 24 or 36, T.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		g.words.TextStrokeTransparency = 0.3
		if small then -- (on a phone it's over the boards)
			g.words.Position, g.words.Size = UDim2.fromOffset(math.floor(W / 2 - 180), 44), UDim2.fromOffset(360, 30)
			g.words.BackgroundTransparency, g.words.BackgroundColor3 = 0.15, T.header
			g.words.TextSize = 20
			ctx.corner(g.words, 8)
		end
		-- KICK! under your right thumb with the meter over it: the ball and the whole goal are clear of them (28 Dec, seen in Studio)
		local kw, kh, edge = small and 170 or 240, small and 64 or 80, small and 14 or 40
		local kx, ky = W - kw - edge, H - kh - edge
		local mh, mw = small and 190 or 330, small and 44 or 60
		local mx, my = kx + math.floor((kw - mw) / 2), ky - mh - (small and 12 or 24)
		local m = ctx.box(f, mx, my, mw, mh, T.header, "CrossbarMeter")
		ctx.corner(m, 10)
		g.gold = ctx.box(m, 4, 0, mw - 8, 10, T.accent, "GoldLine")
		g.mark = ctx.box(m, -8, 0, mw + 16, 6, Color3.new(1, 1, 1), "Marker")
		g.mark.ZIndex = 5
		g.mh = mh
		local b = ctx.btn(f, "KICK!", kx, ky, kw, kh, T.good or T.accent, small and 26 or 34, T.header)
		b.Name = "CrossbarKick"
		b.MouseButton1Down:Connect(U.kick) -- (the press, not the letting go)
		g.button = b
		local q = ctx.btn(f, "LEAVE", 12, math.floor(H / 2) - 22, small and 90 or 110, 44, T.panel2, 16)
		q.Name = "CrossbarLeave"
		q.Activated:Connect(function() U.stop() end)
		g.keys = Input.InputBegan:Connect(function(i)
			if Input:GetFocusedTextBox() then return end -- (a space in the chat isn't a kick)
			if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA then U.kick() end
		end)
		g.loop = Run.RenderStepped:Connect(function()
			if U.g ~= g then return end
			if ctx.windowOpen() then U.stop() return end -- he's opened his menu, or a match has started
			U.camera(g)
			if g.t0 then
				local p = g.live and Crossbar.marker(g.line, os.clock() - g.t0) or g.stopped or 0
				g.mark.Position = UDim2.fromOffset(-8, math.floor((1 - p) * g.mh) - 3)
			end
		end)
	end
	function U.ball(info)
		if info.first or not U.g then
			start(info)
			U.menu = info.menu -- (he came from MORE GAMES, so DONE goes back there; not if he walked up)
		end
		local g = U.g
		g.line, g.ball, g.hits = info.line, info.ball, info.hits
		g.t0, g.live, g.stopped = os.clock(), true, nil
		local half = Crossbar.gold(g.line) * g.mh
		g.gold.Position = UDim2.fromOffset(4, math.floor((1 - Crossbar.LINE_AT) * g.mh - half))
		g.gold.Size = UDim2.fromOffset(g.gold.Size.X.Offset, math.max(6, math.floor(half * 2)))
		U.say(info.first and "TAP KICK! ON THE GOLD LINE" or info.line > 1 and "LINE " .. info.line .. " OF " .. #Crossbar.LINES or "TRY AGAIN!")
		U.head()
		U.camera(g)
		ballFor(ctx.player.UserId, g.lane, g.line)
	end
	function U.done(r)
		local g = U.g
		if not g then return end
		g.live = false
		g.words.Visible = false
		for _, name in ipairs({ "CrossbarKick", "CrossbarMeter", "CrossbarLeave" }) do -- (the card has its own way out)
			local o = g.frame:FindFirstChild(name)
			if o then o.Visible = false end
		end
		local W, H = area()
		local small = H < 500
		local w, h = 420, small and 210 or 236
		local c = ctx.box(g.frame, math.floor((W - w) / 2), math.floor((H - h) / 2), w, h, T.header, "CrossbarDone")
		ctx.corner(c, 12)
		local function line(s, y, tall, size, colour)
			local t = ctx.text(c, s, 10, y, w - 20, tall, size, colour, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			return t
		end
		line(r.hits == Crossbar.BALLS and "ALL FIVE! UNREAL!" or r.new and "NEW BEST!" or r.hits == 0 and "NOT YOUR DAY!" or "GOOD GO!", 10, 36, 28, T.accent)
		line(string.format("%d OUT OF %d", r.hits, Crossbar.BALLS), 48, 44, 38, T.text)
		line(string.format("Your best: %d", r.best) .. (r.coins > 0 and string.format("     +%d coins", r.coins) or ""), 94, 26, 18, T.text)
		if r.full then line(string.format("That's today's coins used up (%d a day). Play on for your best!", Crossbar.COINS_DAY), 118, 22, 13, T.text) end
		local again = ctx.btn(c, "GO AGAIN", 16, h - 66, 188, 52, T.good or T.accent, 20, T.header)
		again.Name = "CrossbarAgain"
		again.Activated:Connect(function()
			if U.g ~= g or g.asked then return end
			g.asked = true
			event:FireServer("again")
		end)
		local out = ctx.btn(c, "DONE", w - 204, h - 66, 188, 52, T.panel2, 20)
		out.Name = "CrossbarOut"
		out.Activated:Connect(function()
			local menu = U.menu
			U.stop()
			if menu then ctx.back() end
		end)
	end
	-- the MORE GAMES card
	function U.play()
		if U.g or os.clock() - (U.at or -9) < 1.5 then return end
		U.at = os.clock()
		event:FireServer("go")
	end
	event.OnClientEvent:Connect(function(what, info)
		if what == "ball" then U.ball(info)
		elseif what == "kick" then U.fly(info)
		elseif what == "done" then U.done(info)
		elseif what == "off" then U.stop(true) U.menu = nil
		elseif what == "touch" then if near(Crossbar.PITCH.at, 70) then sound("kick", 0.6) end
		elseif what == "goal" then if near(Crossbar.PITCH.at, 90) then sound("net", 0.8) sound("crowd_cheer", 0.5) end end
	end)
	Players.PlayerRemoving:Connect(function(p) dropBall(p.UserId) marks[p.UserId] = nil end)
	-- the real football on the kick-about ball, on this screen
	if ctx.dress then
		task.spawn(function()
			while true do -- (it comes back plain if you've been far enough away for Roblox to drop it)
				local place = workspace:FindFirstChild("CrossbarChallenge")
				local b = place and place:FindFirstChild("KickaboutBall")
				if b and not b:FindFirstChildOfClass("SpecialMesh") then pcall(ctx.dress, b) end
				task.wait(3)
			end
		end)
	end
	return U
end

return Crossbar
