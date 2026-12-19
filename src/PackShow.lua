-- PackShow: opening a pack out in the 3D world (branch world-pack-opening).
-- ModuleScript named exactly `PackShow`, in ReplicatedStorage. Used by StickerBook (client).
--
-- The pack appears above your player's head (tinted for its level), shakes, the strip tears
-- off and it bursts open; then each card flashes up one at a time over his head, big, with
-- light beams, sparkles, confetti, a glow ring and a light, scaled to how good the card is.
-- Everyone nearby sees it too (the server sends them the cards: StickerServer packShowNearby).
-- Looks only: the server has already drawn the cards. Nothing here changes what you get.
--
-- Grades (same idea as the OPENING screen): 0 duplicate, 1 new, 2 shiny,
-- 3 Team of the Week / special edition / 5-star, 4 LEGEND. Best card last.
-- No flashing: lights swell and fade slowly. Reduced Motion (calm) = no spinning,
-- no shake, no pop, fewer particles.
local PackShow = {}

PackShow.RANGE = 100        -- studs: other players this close see your pack opening
PackShow.MAX_OTHERS = 3     -- other people's shows on your screen at once (more are skipped)
PackShow.HEIGHT = 6.2       -- studs above the HumanoidRootPart where the cards hang
PackShow.CARD_W, PackShow.CARD_H = 4.4, 6.6 -- the card's size in studs
-- Sounds: "" = silent (the game has no sound ids uploaded yet). Put rbxassetid:// ids here.
PackShow.SOUNDS = { tear = "", card = "", big = "" }
PackShow.SPARKLE = "rbxasset://textures/particles/sparkles_main.dds" -- built into Roblox

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
-- each pack level's colours: main (light, ring) and second (beams, sparkles)
PackShow.LOOK = {
	normal = { name = "MATCHDAY PACK", main = rgb(80, 230, 200), second = rgb(255, 214, 0), beams = 0 },
	silver = { name = "SILVER PACK", main = rgb(205, 216, 235), second = rgb(255, 255, 255), beams = 8, tint = rgb(200, 212, 232) },
	gold = { name = "GOLD PACK", main = rgb(255, 190, 50), second = rgb(255, 236, 150), beams = 10, tint = rgb(255, 200, 70) },
	legend = { name = "LEGENDARY PACK", main = rgb(150, 80, 220), second = rgb(255, 205, 40), beams = 14 },
}
-- effects for each card grade
PackShow.GRADE = {
	[0] = { colours = { rgb(170, 180, 200) }, sparkles = 0, beams = 0, light = 0, ring = false, hold = 0.7 },
	[1] = { colours = { rgb(80, 230, 200) }, sparkles = 10, beams = 0, light = 2, ring = true, hold = 0.8 },
	[2] = { colours = { rgb(190, 110, 255), rgb(240, 180, 255) }, sparkles = 28, beams = 8, light = 3, ring = true, shimmer = true, hold = 1.0 },
	[3] = { colours = { rgb(255, 205, 40), rgb(255, 240, 160) }, sparkles = 45, confetti = 40, beams = 12, light = 4, ring = true, shake = 0.12, hold = 1.3 },
	[4] = { colours = { rgb(255, 205, 40), rgb(255, 80, 80), rgb(255, 170, 40), rgb(80, 230, 120), rgb(70, 170, 255), rgb(190, 110, 255) },
		sparkles = 70, confetti = 70, beams = 16, light = 5, ring = true, shake = 0.18, hold = 1.6 },
}
PackShow.PACK_TIME = 1.3  -- the pack rising, shaking and bursting (calm: shorter)
PackShow.END_HOLD = 0.5
PackShow.GAP = 0.2         -- between cards
PackShow.FAST = 3         -- tap to speed up: this many times quicker

-- How good a pulled card is (entry = Data.BY_KEY[pull.key])
function PackShow.grade(pull, entry)
	if not entry then return pull.shiny and 2 or pull.isNew and 1 or 0 end
	if entry.edition == "LEGEND" then return 4 end
	if entry.edition or (entry.stars or 0) >= 5 then return 3 end
	if pull.shiny then return 2 end
	return pull.isNew and 1 or 0
end

-- The order the cards flash up: worst first, the best saved for last (a copy; the input is untouched)
function PackShow.order(cards, byKey)
	local list = {}
	for i, pull in ipairs(cards or {}) do
		list[i] = { key = pull.key, shiny = pull.shiny == true, isNew = pull.isNew == true, index = i,
			grade = PackShow.grade(pull, byKey and byKey[pull.key]) }
	end
	table.sort(list, function(a, b)
		return a.grade < b.grade or (a.grade == b.grade and a.index < b.index)
	end)
	return list
end

-- Seconds the whole show takes (for 5 cards about 6-10 s; tapping makes it FAST times quicker)
function PackShow.duration(ordered, calm, fast)
	local t = calm and 1.0 or PackShow.PACK_TIME
	for _, pull in ipairs(ordered) do
		-- the back shows, it flips, the card holds, then a short gap
		t += PackShow.GRADE[pull.grade].hold + PackShow.GAP + (pull.grade >= 2 and 0.33 or 0.2)
	end
	t += PackShow.END_HOLD
	return fast and t / PackShow.FAST or t
end

-- The words under a card, like the OPENING screen's tag
function PackShow.tag(pull)
	return (pull.shiny and "SHINY  /  " or "") .. (pull.isNew and "NEW" or "DUPLICATE")
end
-- The big line over a special card (nil = none)
function PackShow.headline(pull, entry)
	if pull.grade == 4 then return "LEGEND!" end
	if entry and entry.edition then return entry.edition .. "!" end
	if pull.grade == 3 then return "5 STAR!" end
	if pull.shiny then return "SHINY!" end
	return nil
end

-- Can this player's pack open in the world? (otherwise the OPENING screen is used)
-- busy = the game is in a match or another view that owns the camera.
function PackShow.canPlay(player, camera, busy)
	if busy or not player or not camera then return false end
	local char = player.Character
	if not char or not char.Parent then return false end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return false end
	if camera.CameraType ~= Enum.CameraType.Custom then return false end
	return true
end

-- Which players are close enough to see it. others = { { player = p, pos = Vector3 }, ... }
-- (the server does the same in packShowNearby)
function PackShow.nearby(origin, others, range)
	local list = {}
	for _, o in ipairs(others) do
		if o.pos and (o.pos - origin).Magnitude <= (range or PackShow.RANGE) then
			table.insert(list, o.player)
		end
	end
	return list
end

------------------------------------------------------------
-- THE SHOW
------------------------------------------------------------
-- opts:
--   root      the opener's HumanoidRootPart (the show follows it)
--   tier      pack level id: normal / silver / gold / legend
--   cards     the server's pulls { key, shiny, isNew }
--   byKey     Data.BY_KEY
--   makeFace  function(pull, entry) -> a GuiObject card (StickerBook's makeCard); sized to fill
--   makeBack  optional function() -> GuiObject (the card back before it flips)
--   packImage, stripImage, burstImage, tint   the pack's art (tint = colour for the wrapper)
--   calm      Reduced Motion
--   own       true for your own pack: the camera frames you, gentle shake on the big ones
--   camera    workspace.CurrentCamera (own only)
--   phone     smaller screen: the camera comes in closer
--   who       the opener's name (shown to everyone else over the pack)
--   onCard    optional function(i, pull) as each card shows
--   parent    where the 3D bits go (default workspace)
-- Returns a handle: handle.skip(), handle.faster(), handle.finished, handle.wait(), handle.folder
function PackShow.play(opts)
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")
	local root = opts.root
	local look = PackShow.LOOK[opts.tier] or PackShow.LOOK.normal
	local calm = opts.calm == true
	local ordered = PackShow.order(opts.cards, opts.byKey)
	local handle = { finished = false, speed = 1, skipped = false, shown = {} }
	local conns = {}

	local folder = Instance.new("Folder")
	folder.Name = "PackShow"
	folder.Parent = opts.parent or workspace
	handle.folder = folder
	-- an invisible anchor over the player's head; everything hangs off it
	local anchor = Instance.new("Part")
	anchor.Name = "ShowAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Parent = folder
	local lift = 2.5 -- the pack rises from here to HEIGHT
	local function place()
		if root and root.Parent then
			anchor.CFrame = CFrame.new(root.Position + Vector3.new(0, lift, 0))
		end
	end
	place()
	local att = Instance.new("Attachment")
	att.Parent = anchor
	local light = Instance.new("PointLight")
	light.Brightness = 0
	light.Range = 16
	light.Color = look.main
	light.Parent = anchor

	local function tween(obj, t, props, style)
		if handle.skipped then
			for k, v in pairs(props) do obj[k] = v end
			return nil
		end
		local tw = TweenService:Create(obj, TweenInfo.new(t / handle.speed, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end
	-- wait t seconds of show time (quicker after a tap; at once after SKIP)
	local function sleep(t)
		local left = t
		while left > 0 and not handle.skipped and not handle.aborted do
			local dt = task.wait(math.min(0.05, left))
			left -= (dt or 0.05) * handle.speed
		end
	end
	local function sound(name)
		local id = PackShow.SOUNDS[name]
		if not id or id == "" or handle.skipped then return end
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = opts.own and 0.6 or 0.35
		s.RollOffMaxDistance = PackShow.RANGE
		s.Parent = anchor
		s:Play()
	end
	-- particles: one emitter for sparkles, one for confetti; both fired in bursts
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "Sparkles"
	sparkles.Texture = PackShow.SPARKLE
	sparkles.Rate = 0
	sparkles.Lifetime = NumberRange.new(0.8, 1.4)
	sparkles.Speed = NumberRange.new(6, 12)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	sparkles.LightEmission = 1
	sparkles.Drag = 3
	sparkles.Parent = att
	local confetti = Instance.new("ParticleEmitter")
	confetti.Name = "Confetti"
	confetti.Texture = PackShow.SPARKLE
	confetti.Rate = 0
	confetti.Lifetime = NumberRange.new(1.5, 2.4)
	confetti.Speed = NumberRange.new(10, 18)
	confetti.SpreadAngle = Vector2.new(70, 70)
	confetti.EmissionDirection = Enum.NormalId.Top
	confetti.Acceleration = Vector3.new(0, -18, 0)
	confetti.Drag = 1.2
	confetti.RotSpeed = NumberRange.new(-200, 200)
	confetti.Rotation = NumberRange.new(0, 360)
	confetti.Size = NumberSequence.new(0.35)
	confetti.Squash = NumberSequence.new(0.6)
	confetti.Parent = att
	local function burst(emitter, n, colours)
		if handle.skipped or n <= 0 then return end
		local keys = {}
		for i, c in ipairs(colours) do
			keys[#keys + 1] = ColorSequenceKeypoint.new(#colours == 1 and 0 or (i - 1) / (#colours - 1), c)
		end
		if #keys == 1 then keys[2] = ColorSequenceKeypoint.new(1, colours[1]) end
		emitter.Color = ColorSequence.new(keys)
		emitter:Emit(calm and math.ceil(n / 3) or n)
	end
	-- the light swells and fades (never blinks)
	local function glow(level, colour)
		if level <= 0 then return end
		light.Color = colour
		tween(light, 0.35, { Brightness = level, Range = 12 + level * 2.5 })
		task.delay(0.9, function()
			if light.Parent and not handle.skipped then tween(light, 0.6, { Brightness = level * 0.3 }) end
		end)
	end
	-- a flat glowing disc that grows and fades: the pulse
	local function ring(colour, size)
		if handle.skipped then return end
		local cam = workspace.CurrentCamera
		local disc = Instance.new("Part")
		disc.Name = "Pulse"
		disc.Shape = Enum.PartType.Cylinder
		disc.Anchored, disc.CanCollide, disc.CanQuery, disc.CanTouch, disc.CastShadow = true, false, false, false, false
		disc.Material = Enum.Material.Neon
		disc.Color = colour
		disc.Transparency = 0.45
		disc.Size = Vector3.new(0.1, 1, 1)
		local at = anchor.Position
		local eye = cam and cam.CFrame.Position or (at + Vector3.new(0, 0, 10))
		-- a cylinder's flat face is along its X axis: turn X towards the camera, set a little behind the card
		local back = CFrame.lookAt(at, eye) * CFrame.new(0, 0, 0.6)
		disc.CFrame = back * CFrame.Angles(0, math.rad(90), 0)
		disc.Parent = folder
		tween(disc, calm and 0.4 or 0.7, { Size = Vector3.new(0.1, size, size), Transparency = 1 })
		task.delay(1, function() if disc.Parent then disc:Destroy() end end)
	end
	-- light beams fanning out behind the card, turned to face whoever is looking, slowly spinning
	local fan = { parts = {}, spin = 0, on = false }
	local function beams(n, colours, long)
		for _, p in ipairs(fan.parts) do p:Destroy() end
		fan.parts = {}
		if n <= 0 or handle.skipped then return end
		for b = 1, n do
			local p = Instance.new("Part")
			p.Name = "Beam"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			p.Color = colours[(b - 1) % #colours + 1]
			p.Size = Vector3.new(0.35, long, 0.05)
			p.Transparency = 1
			p:SetAttribute("Angle", 360 * b / n)
			p.Parent = folder
			fan.parts[b] = p
			tween(p, 0.3, { Transparency = 0.35 })
		end
		fan.long = long
	end
	local function fadeBeams()
		for _, p in ipairs(fan.parts) do
			if p.Parent then tween(p, 0.4, { Transparency = 1 }) end
		end
	end

	-- a billboard over the head: the pack, then each card. Sized in studs so it sits in the world.
	local function billboard(name, w, h)
		local bb = Instance.new("BillboardGui")
		bb.Name = name
		bb.Adornee = anchor
		bb.Size = UDim2.fromScale(w, h)
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.MaxDistance = PackShow.RANGE + 20
		bb.ResetOnSpawn = false
		bb.Parent = anchor
		return bb
	end
	local function label(parent, words, y, h, colour, edgeColour)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromScale(0, y)
		t.Size = UDim2.fromScale(1, h)
		t.Text = words
		t.TextScaled = true
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = colour
		t.Parent = parent
		local s = Instance.new("UIStroke")
		s.Thickness = 2
		s.Color = edgeColour or rgb(20, 16, 40)
		s.Parent = t
		return t
	end

	-- every frame: follow the player, turn the beams to the camera, and (own) frame the camera
	local cam = opts.own and opts.camera or nil
	local oldCam = cam and { type = cam.CameraType, cf = cam.CFrame, subject = cam.CameraSubject }
	local shake = { amount = 0, till = 0 }
	if cam then cam.CameraType = Enum.CameraType.Scriptable end
	local stepper = RunService.RenderStepped or RunService.Heartbeat
	conns[#conns + 1] = stepper:Connect(function(dt)
		if not root or not root.Parent then
			handle.aborted = true
			return
		end
		place()
		local eyeCam = workspace.CurrentCamera
		local eye = eyeCam and eyeCam.CFrame.Position
		if eye and #fan.parts > 0 then
			if not calm then fan.spin += (dt or 0.016) * 25 end
			local base = CFrame.lookAt(anchor.Position, eye) * CFrame.new(0, 0, 0.8)
			for _, p in ipairs(fan.parts) do
				local a = math.rad((p:GetAttribute("Angle") or 0) + fan.spin)
				p.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, fan.long / 2 + 1.2, 0)
			end
		end
		if cam then
			-- in front of the player, a little above, looking at the cards (closer on a phone)
			local front = root.CFrame.LookVector
			front = Vector3.new(front.X, 0, front.Z)
			if front.Magnitude < 0.1 then front = Vector3.new(0, 0, -1) end
			front = front.Unit
			local focus = root.Position + Vector3.new(0, opts.phone and PackShow.HEIGHT - 0.4 or PackShow.HEIGHT - 2, 0)
			local dist = opts.phone and 8 or 11
			local cf = CFrame.lookAt(focus + front * dist + Vector3.new(0, 1, 0), focus)
			if shake.amount > 0 and os.clock() < shake.till then
				local k = shake.amount * (shake.till - os.clock()) / 0.35
				cf = cf * CFrame.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0)
			end
			cam.CFrame = cf
		end
	end)

	local function finish()
		if handle.finished then return end
		handle.finished = true
		handle.aborted = true -- stops the show's own loop if it's still going
		for _, c in ipairs(conns) do c:Disconnect() end
		if cam and oldCam then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = oldCam.subject
		end
		folder:Destroy()
	end
	handle.skip = function() handle.skipped = true end
	handle.faster = function() handle.speed = PackShow.FAST end
	handle.wait = function(limit)
		local waited = 0
		while not handle.finished and waited < (limit or 40) do
			waited += task.wait(0.05) or 0.05
		end
		finish()
	end

	local function run()
		-- 1. THE PACK: rises over the head, glows in its colours, shakes, tears open, bursts
		local packBB = billboard("Pack", 3.2, 4.8)
		if opts.who then
			local name = billboard("Who", 8, 1.1)
			name.StudsOffset = Vector3.new(0, 3.3, 0)
			label(name, opts.who .. " is opening a " .. look.name, 0, 1, look.second)
		end
		local wrap = Instance.new("ImageLabel")
		wrap.Name = "Wrapper"
		wrap.BackgroundTransparency = 1
		wrap.AnchorPoint = Vector2.new(0.5, 0.5)
		wrap.Position = UDim2.fromScale(0.5, 0.5)
		wrap.Size = UDim2.fromScale(1, 1)
		wrap.Image = opts.packImage or ""
		wrap.ImageColor3 = opts.tint or Color3.new(1, 1, 1)
		wrap.Parent = packBB
		local strip = Instance.new("ImageLabel")
		strip.Name = "TearStrip"
		strip.BackgroundTransparency = 1
		strip.Size = UDim2.fromScale(1, 55 / 348)
		strip.Image = opts.stripImage or ""
		strip.ImageColor3 = opts.tint or Color3.new(1, 1, 1)
		strip.Parent = packBB
		light.Color = look.main
		tween(light, 0.4, { Brightness = 2.5 })
		if look.beams > 0 then beams(look.beams, { look.main, look.second }, 7) end
		-- up it goes
		local start = os.clock()
		while lift < PackShow.HEIGHT and not handle.skipped and not handle.aborted do
			local dt = task.wait(0.03) or 0.03
			lift = math.min(PackShow.HEIGHT, lift + dt * handle.speed * (calm and 20 or 9))
			if os.clock() - start > 2 then break end
		end
		lift = PackShow.HEIGHT
		place()
		if not calm then
			for k = 1, 4 do
				tween(wrap, 0.06, { Rotation = (k % 2 == 0) and -6 or 6 })
				tween(strip, 0.06, { Rotation = (k % 2 == 0) and -6 or 6 })
				sleep(0.07)
			end
			wrap.Rotation, strip.Rotation = 0, 0
		else
			sleep(0.2)
		end
		sound("tear")
		tween(strip, 0.3, { Position = UDim2.fromScale(0.6, -0.5), Rotation = calm and 0 or 35, ImageTransparency = 1 })
		sleep(0.15)
		tween(wrap, 0.3, { ImageTransparency = 1, Size = UDim2.fromScale(1.3, 1.3) })
		ring(look.main, 12)
		burst(sparkles, 30, { look.main, look.second })
		sleep(calm and 0.35 or 0.45)
		packBB:Destroy()
		fadeBeams()

		-- 2. THE CARDS: one at a time over the head, best last
		local cardBB = billboard("Card", PackShow.CARD_W * 1.9, PackShow.CARD_H * 1.45)
		handle.cardBillboard = cardBB
		for i, pull in ipairs(ordered) do
			if handle.aborted or handle.skipped then break end
			local g = PackShow.GRADE[pull.grade]
			local entry = opts.byKey and opts.byKey[pull.key]
			for _, c in ipairs(cardBB:GetChildren()) do c:Destroy() end
			-- the glow/burst picture behind the card, then the card, its tag, a headline
			local cw, ch = 1 / 1.9, 1 / 1.45 * 0.86
			if g.ring and opts.burstImage then
				local halo = Instance.new("ImageLabel")
				halo.Name = "Halo"
				halo.BackgroundTransparency = 1
				halo.Image = opts.burstImage
				halo.ImageColor3 = g.colours[1]
				halo.ImageTransparency = pull.grade >= 2 and 0.1 or 0.35
				halo.AnchorPoint = Vector2.new(0.5, 0.5)
				halo.Position = UDim2.fromScale(0.5, 0.45)
				halo.SizeConstraint = Enum.SizeConstraint.RelativeXX -- a square, as wide as the billboard (or a bit less)
				halo.Size = UDim2.fromScale(pull.grade >= 3 and 1 or 0.8, pull.grade >= 3 and 1 or 0.8)
				halo.ZIndex = 1
				halo.Parent = cardBB
				if not calm then tween(halo, g.hold + 0.3, { Rotation = 45 }, Enum.EasingStyle.Linear) end
			end
			local holder = Instance.new("Frame")
			holder.Name = "CardHolder"
			holder.BackgroundTransparency = 1
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Position = UDim2.fromScale(0.5, 0.45)
			holder.Size = UDim2.fromScale(0, ch) -- starts edge-on: it flips round to face you
			holder.ZIndex = 2
			holder.Parent = cardBB
			local back = opts.makeBack and opts.makeBack()
			if back then
				back.Size = UDim2.fromScale(1, 1)
				back.Parent = holder
				tween(holder, 0.12, { Size = UDim2.fromScale(cw, ch) })
				sleep(pull.grade >= 2 and 0.25 or 0.12) -- a big one keeps you waiting a moment longer
				tween(holder, 0.08, { Size = UDim2.fromScale(0, ch) })
				sleep(0.08)
				back:Destroy()
			end
			local face = opts.makeFace and opts.makeFace(pull, entry)
			if face then
				face.AnchorPoint = Vector2.new(0, 0)
				face.Position = UDim2.fromScale(0, 0)
				face.Size = UDim2.fromScale(1, 1)
				face.Parent = holder
			end
			local pop = Instance.new("UIScale")
			pop.Scale = calm and 1 or 0.4
			pop.Parent = holder
			tween(holder, 0.14, { Size = UDim2.fromScale(cw, ch) })
			tween(pop, 0.2, { Scale = pull.grade >= 2 and not calm and 1.08 or 1 }, Enum.EasingStyle.Back)
			-- effects by grade
			sound(pull.grade >= 3 and "big" or "card")
			glow(g.light, g.colours[1])
			if g.ring then ring(g.colours[1], pull.grade >= 3 and 18 or 11) end
			beams(g.beams, g.colours, pull.grade >= 4 and 12 or 9)
			burst(sparkles, g.sparkles, g.colours)
			if g.confetti then burst(confetti, g.confetti, PackShow.GRADE[4].colours) end
			sparkles.Rate = (g.shimmer and not calm) and 10 or 0 -- a shiny card keeps twinkling
			if g.shake and cam and not calm and not handle.skipped then
				shake.amount, shake.till = g.shake, os.clock() + 0.35
			end
			local head = PackShow.headline(pull, entry)
			if head then
				label(cardBB, head, 0, 0.075, g.colours[1]).ZIndex = 4
			end
			local tagColour = pull.shiny and rgb(255, 214, 0) or pull.isNew and rgb(80, 220, 120) or rgb(190, 196, 210)
			local pill = Instance.new("Frame")
			pill.Name = "Tag"
			pill.BackgroundColor3 = rgb(16, 22, 52)
			pill.AnchorPoint = Vector2.new(0.5, 0)
			pill.Position = UDim2.fromScale(0.5, 0.45 + ch / 2 + 0.015)
			pill.Size = UDim2.fromScale(pull.shiny and 0.62 or 0.46, 0.075)
			pill.ZIndex = 3
			pill.Parent = cardBB
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(0.5, 0)
			round.Parent = pill
			label(pill, PackShow.tag(pull), 0.1, 0.8, tagColour).ZIndex = 4
			table.insert(handle.shown, pull)
			if opts.onCard then pcall(opts.onCard, i, pull) end
			sleep(g.hold)
			if pull.grade >= 2 and not calm then tween(pop, 0.15, { Scale = 1 }) end
			fadeBeams()
			sleep(PackShow.GAP)
		end
		sleep(PackShow.END_HOLD)
	end

	task.spawn(function()
		local ok, err = pcall(run)
		if not ok then warn("[PackShow] " .. tostring(err)) end
		finish()
	end)
	return handle
end

-- The opener's buttons during the show: tap anywhere to speed up, SKIP to jump to the end.
-- Returns the ScreenGui (destroy it when the show is over).
function PackShow.controls(playerGui, handle, words, phone)
	local sg = Instance.new("ScreenGui")
	sg.Name = "PackShowControls"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 5
	local tap = Instance.new("TextButton")
	tap.Name = "PackShowTap"
	tap.BackgroundTransparency = 1
	tap.Text = ""
	tap.Size = UDim2.fromScale(1, 1)
	tap.Parent = sg
	tap.MouseButton1Click:Connect(function() handle.faster() end)
	local top = Instance.new("TextLabel")
	top.Name = "PackShowTitle"
	top.BackgroundTransparency = 1
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, phone and 8 or 20)
	top.Size = UDim2.fromOffset(phone and 420 or 640, phone and 30 or 40)
	top.Font = Enum.Font.GothamBlack
	top.TextScaled = true
	top.TextColor3 = rgb(255, 214, 0)
	top.Text = (words or "PACK") .. "   ·   TAP TO SPEED UP"
	top.Parent = sg
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Color = rgb(15, 25, 60)
	edge.Parent = top
	local skip = Instance.new("TextButton")
	skip.Name = "PackShowSkip"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -16, 1, -16)
	skip.Size = UDim2.fromOffset(phone and 120 or 150, phone and 48 or 54)
	skip.BackgroundColor3 = rgb(15, 25, 60)
	skip.TextColor3 = rgb(255, 214, 0)
	skip.Font = Enum.Font.GothamBlack
	skip.TextSize = phone and 20 or 22
	skip.Text = "SKIP ▶▶"
	skip.Parent = sg
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 10)
	round.Parent = skip
	skip.MouseButton1Click:Connect(function() handle.skip() end)
	sg.Parent = playerGui
	return sg
end

return PackShow
