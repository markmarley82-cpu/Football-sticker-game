-- LOOKS SHOP in the world: the stadium makeover, goal effects and match-day shows at a
-- player's ground. ModuleScript named exactly `LooksWorld` in ServerScriptService (LooksServer
-- uses it). Built on the server, so everyone at the ground sees the same thing. Looks only.
--
-- Everything is placed from the ground's own frame (base): x along the pitch, z = 0 on the
-- halfway line, main stand at -Z, entrance and road at +Z, y = 0 the ground under the plot.
-- That's the frame StadiumBuilder builds in before it turns the south row round.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local World = {}
local V, C = Vector3.new, Color3.fromRGB
local WHITE, NAVY, GOLD = C(245, 245, 245), C(19, 37, 61), C(255, 195, 38)

-- The ground's frame, worked out from its own parts (so turned grounds work too):
-- Runoff sits on the plot centre, Forecourt on the road side (+Z).
function World.frame(model)
	local runoff = model:FindFirstChild("Runoff")
	local fore = model:FindFirstChild("Forecourt")
	if not runoff or not fore then return nil end
	local o = runoff.Position - V(0, 1.07, 0)
	local turned = fore.Position.Z < runoff.Position.Z
	return CFrame.new(o) * (turned and CFrame.Angles(0, math.pi, 0) or CFrame.new())
end

local function part(parent, name, size, cf, colour, material, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function words(p, text, face, colour, back, font)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "LooksWords"
	gui.Face = face or Enum.NormalId.Back
	gui.CanvasSize = Vector2.new(math.max(200, math.floor(p.Size.X * 40)), math.max(40, math.floor(p.Size.Y * 40)))
	gui.LightInfluence = 0
	gui.ZOffset = 2
	gui.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = back and 0 or 1
	t.BackgroundColor3 = back or NAVY
	t.TextColor3 = colour or WHITE
	t.Font = font or Enum.Font.GothamBlack
	t.TextScaled = true
	t.Text = text
	t.Parent = gui
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Parent = t
	return gui
end

-- Your real badge on a part face (each player's StickerBook draws it from the key, like the
-- stadium's own badges: see StadiumBuilder badge()).
local function badgeGui(p, key, face)
	if not key then return end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BadgeGui"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(280, 280)
	gui.LightInfluence = 0
	gui.MaxDistance = 300
	gui:SetAttribute("BadgeKey", key)
	gui:SetAttribute("BadgeSize", 280)
	gui.Parent = p
end

-- Remember a part's own look the first time it's painted, so taking a look off puts it back.
local function paint(p, colour, material, reflect)
	if p:GetAttribute("LooksColor") == nil then
		p:SetAttribute("LooksColor", p.Color)
		p:SetAttribute("LooksMaterial", p.Material.Name)
		p:SetAttribute("LooksReflect", p.Reflectance)
	end
	if colour then p.Color = colour end
	if material then p.Material = material end
	if reflect then p.Reflectance = reflect end
end

-- Put every painted part, hidden sign and coloured light back as the builder made it.
function World.undress(model)
	local old = model:FindFirstChild("Looks")
	if old then old:Destroy() end
	for _, d in ipairs(model:GetDescendants()) do
		if d:GetAttribute("LooksGone") ~= nil then -- a sponsor's picture that was covering your words
			d.Transparency = d:GetAttribute("LooksGone")
			d:SetAttribute("LooksGone", nil)
		end
		if d:IsA("SurfaceGui") and d.Name == "LooksWords" then
			d:Destroy()
		elseif d:IsA("BasePart") and d:GetAttribute("LooksColor") ~= nil then
			d.Color = d:GetAttribute("LooksColor")
			d.Material = Enum.Material[d:GetAttribute("LooksMaterial")] or Enum.Material.SmoothPlastic
			d.Reflectance = d:GetAttribute("LooksReflect") or 0
			d:SetAttribute("LooksColor", nil)
		elseif d:IsA("SurfaceGui") and d:GetAttribute("LooksHid") then
			d.Enabled = true
			d:SetAttribute("LooksHid", nil)
		elseif d:IsA("PointLight") and d:GetAttribute("LooksLight") ~= nil then
			d.Color = d:GetAttribute("LooksLight")
			d:SetAttribute("LooksLight", nil)
		end
	end
end

-- The ground's parts by name, each with its place in the ground's frame.
local function survey(model, base)
	local by = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			local list = by[d.Name]
			if not list then
				list = {}
				by[d.Name] = list
			end
			table.insert(list, { p = d, at = base:PointToObjectSpace(d.Position) })
		end
	end
	return function(name) return by[name] or {} end
end

-- The main stand's seats (z < 0, the long stand): front/back, bottom/top
local function mainStand(parts)
	local box
	for _, s in ipairs(parts("Seat")) do
		local a = s.at
		if a.Z < -30 and math.abs(a.X) < 50 then
			box = box or { x0 = a.X, x1 = a.X, y0 = a.Y, y1 = a.Y, zf = a.Z, zb = a.Z }
			box.x0, box.x1 = math.min(box.x0, a.X), math.max(box.x1, a.X)
			box.y0, box.y1 = math.min(box.y0, a.Y), math.max(box.y1, a.Y)
			box.zf, box.zb = math.max(box.zf, a.Z), math.min(box.zb, a.Z)
		end
	end
	local roofY, roofZ
	for _, r in ipairs(parts("Roof")) do
		if r.at.Z < -30 and math.abs(r.at.X) < 50 then
			roofY = math.max(roofY or -math.huge, r.at.Y)
			roofZ = math.max(roofZ or -math.huge, r.at.Z + r.p.Size.Z / 2)
		end
	end
	if box then box.roofY, box.roofZ = roofY, roofZ end
	return box
end

-- A flat panel lying on the main stand's seats (badge mosaic, tifo), centred at x (ground frame).
local function onStand(folder, base, box, x, width, name, colour, transparency)
	local front = V(x, box.y0 + 0.9, box.zf)
	local back = V(x, box.y1 + 0.9, box.zb)
	local along = back - front
	local len = along.Magnitude + 2.8
	local d = along.Unit
	local up = V(1, 0, 0):Cross(d) -- up the stand and out towards the pitch
	local mid = (front + back) / 2 + up * 0.9
	local cf = base * CFrame.fromMatrix(mid, V(1, 0, 0), up)
	return part(folder, name, V(width or len, 0.12, len), cf, colour or NAVY, nil, transparency)
end

-- Build `on` (slot -> item, from Looks.active) into the ground. info = { club, trim (Color3),
-- clubName, crest (badge key), ads, stand (filtered words or nil), legend (name), owner }.
-- Returns the Looks folder (or nil if the ground isn't one StadiumBuilder made).
function World.dress(model, on, info)
	World.undress(model)
	local base = World.frame(model)
	if not base then return nil end
	local folder = Instance.new("Folder")
	folder.Name = "Looks"
	folder.Parent = model
	local parts = survey(model, base)
	local club, trim = info.club or C(0, 190, 190), info.trim or WHITE
	local function at(x, y, z, ry) return base * CFrame.new(x, y, z) * CFrame.Angles(0, ry or 0, 0) end
	local box = mainStand(parts)
	local any = false

	-- PAINT
	local paintKey = on.paint and on.paint.key
	if paintKey then
		any = true
		-- the rows, lowest first (counted: working them out from the height gave the same number twice)
		local rowOf, heights = {}, {}
		for _, t in ipairs(parts("Terrace")) do
			local h = math.floor(t.at.Y * 20 + 0.5)
			if not rowOf[h] then rowOf[h] = 0 table.insert(heights, h) end
		end
		table.sort(heights)
		for i, h in ipairs(heights) do rowOf[h] = i end
		for _, t in ipairs(parts("Terrace")) do
			local row = rowOf[math.floor(t.at.Y * 20 + 0.5)]
			local c = club
			if paintKey == "paintStripes" then c = row % 2 == 0 and club or trim end
			paint(t.p, c)
		end
		for _, r in ipairs(parts("Roof")) do
			local i = math.floor((r.at.X + r.at.Z) / 12)
			local c = trim
			if paintKey ~= "paintClub" then c = i % 2 == 0 and club or trim end
			paint(r.p, c)
		end
		if paintKey == "paintChequers" then
			for _, name in ipairs({ "Seat", "SeatBack" }) do
				for _, s in ipairs(parts(name)) do
					local i = math.floor((s.at.X + s.at.Z) / 7) + math.floor(s.at.Y / 1.65 + 0.5)
					paint(s.p, i % 2 == 0 and club or trim)
				end
			end
		end
	end
	-- FINISH
	if on.finish then
		any = true
		if on.finish.key == "finishMetallic" then
			for _, name in ipairs({ "Terrace", "Roof", "Pillar", "Rib", "FloodlightPole" }) do
				for _, x in ipairs(parts(name)) do paint(x.p, nil, Enum.Material.Metal, 0.15) end
			end
		else
			for _, name in ipairs({ "Pillar", "Eave", "GateCap", "ScreenTrim" }) do
				for _, x in ipairs(parts(name)) do paint(x.p, trim, Enum.Material.Neon) end
			end
		end
	end
	-- SEAT MOSAIC: your badge across the main stand's seats (two of them on a long stand)
	if on.mosaic and box and info.crest then
		any = true
		local long = box.x1 - box.x0 > 60
		for _, x in ipairs(long and { -24, 24 } or { 0 }) do
			local p = onStand(folder, base, box, x, nil, "LooksMosaic", NAVY, 1)
			p.Size = V(p.Size.Z, p.Size.Y, p.Size.Z) -- square, so the badge isn't stretched
			badgeGui(p, info.crest, Enum.NormalId.Top)
		end
	end
	-- YOUR OWN AD BOARDS: your words (or your club name) over the sponsor boards
	if on.ads then
		any = true
		for _, s in ipairs(parts("SponsorPanel")) do -- (their pictures stand in front of the boards)
			local hide = s.p:GetChildren()
			table.insert(hide, s.p)
			for _, d in ipairs(hide) do
				if d:IsA("BasePart") or d:IsA("Decal") then
					d:SetAttribute("LooksGone", d.Transparency)
					d.Transparency = 1
				end
			end
		end
		for _, b in ipairs(parts("Board")) do
			for _, g in ipairs(b.p:GetChildren()) do
				if g:IsA("SurfaceGui") and g.Enabled then
					g.Enabled = false
					g:SetAttribute("LooksHid", true)
				end
			end
			paint(b.p, club)
			words(b.p, string.upper(info.ads or info.clubName or ""), Enum.NormalId.Back, trim)
		end
	end
	-- BIG NAME SIGN over the entrance
	if on.sign then
		any = true
		local sign = part(folder, "LooksNameSign", V(30, 4, 0.6), at(0, 19.6, 62), NAVY)
		words(sign, string.upper(info.clubName or ""), Enum.NormalId.Back, trim)
		words(sign, string.upper(info.clubName or ""), Enum.NormalId.Front, trim)
		for _, y in ipairs({ 17.4, 21.8 }) do part(folder, "LooksNameSignGlow", V(30.4, 0.3, 0.7), at(0, y, 62), club, Enum.Material.Neon) end
		for _, x in ipairs({ -14, 14 }) do part(folder, "LooksNameSignPost", V(0.6, 17.4, 0.6), at(x, 8.7, 62), NAVY) end
	end
	-- FLAGS on the roofs (or along the back of the stands with no roof)
	if on.flags then
		any = true
		local spots = {}
		for i, r in ipairs(parts("Roof")) do
			if i % 2 == 1 then table.insert(spots, r.at + V(0, r.p.Size.Y / 2, 0)) end
		end
		if #spots == 0 and box then
			for x = box.x0, box.x1, 12 do table.insert(spots, V(x, box.y1 + 1.5, box.zb - 1)) end
		end
		for i, s in ipairs(spots) do
			if i > 14 then break end
			part(folder, "LooksFlagPole", V(0.25, 6, 0.25), at(s.X, s.Y + 3, s.Z), C(200, 200, 205), Enum.Material.Metal)
			local f = part(folder, "LooksFlag", V(3.6, 2.2, 0.12), at(s.X + 1.9, s.Y + 4.8, s.Z), i % 2 == 0 and trim or club)
			part(folder, "LooksFlagStripe", V(3.6, 0.5, 0.14), at(s.X + 1.9, s.Y + 4.8, s.Z), i % 2 == 0 and club or trim)
			if i % 3 == 1 then badgeGui(f, info.crest, Enum.NormalId.Back) end
		end
	end
	-- EXTRA FLOODLIGHT TOWERS behind the main stand
	if on.towers then
		any = true
		for _, x in ipairs({ -40, 40 }) do
			part(folder, "FloodlightPole", V(1.5, 46, 1.5), at(x, 23, -62), C(170, 170, 175), Enum.Material.Metal)
			part(folder, "LampFrame", V(8, 5, 1.3), at(x, 47, -61.5), NAVY)
			local lamp = part(folder, "FloodlightLamp", V(7, 4, 1.5), at(x, 47, -60.8), C(255, 250, 220), Enum.Material.Neon)
			local glow = Instance.new("PointLight")
			glow.Brightness, glow.Range = 3, 60
			glow.Parent = lamp
		end
	end
	-- COLOURED FLOODLIGHTS: every lamp (the ground's and the extra ones) in club colours
	if on.lightColour then
		any = true
		local i = 0
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "FloodlightLamp" then
				i += 1
				local c = i % 2 == 0 and trim or club
				paint(d, c)
				for _, l in ipairs(d:GetChildren()) do
					if l:IsA("PointLight") then
						if l:GetAttribute("LooksLight") == nil then l:SetAttribute("LooksLight", l.Color) end
						l.Color = c
					end
				end
			end
		end
	end
	-- LED ROOF STRIP under every roof edge
	if on.led then
		any = true
		for _, e in ipairs(parts("Eave")) do
			local strip = part(folder, "LooksLED", V(e.p.Size.X, 0.25, math.min(e.p.Size.Z, 0.4)), e.p.CFrame * CFrame.new(0, -e.p.Size.Y / 2 - 0.15, 0), club, Enum.Material.Neon)
			if e.p.Size.Z > e.p.Size.X then strip.Size = V(math.min(e.p.Size.X, 0.4), 0.25, e.p.Size.Z) end
		end
	end
	-- LEGEND STATUE on the forecourt (clear of the brick front wall: 24 Dec)
	if on.statue then
		any = true
		local function g(name, size, x, y, z) return part(folder, name, size, at(-61 + x, y, 58 + z, math.pi), GOLD, Enum.Material.Metal) end
		local plinth = part(folder, "LooksPlinth", V(4, 3, 4), at(-61, 1.5, 58), C(120, 124, 130), Enum.Material.Slate)
		g("LooksStatue", V(0.9, 2.2, 0.9), -0.55, 4.1, 0)
		g("LooksStatue", V(0.9, 2.2, 0.9), 0.55, 4.1, 0)
		g("LooksStatue", V(2.2, 2.4, 1.2), 0, 6.4, 0)
		g("LooksStatue", V(1.5, 1.5, 1.5), 0, 8.4, 0)
		g("LooksStatue", V(0.8, 2.4, 0.8), -1.5, 7.6, 0) -- arm up, saluting the crowd
		g("LooksStatue", V(0.8, 2.2, 0.8), 1.5, 6.3, 0)
		local plaque = part(folder, "LooksPlaque", V(3.6, 1.4, 0.2), at(-61, 1.6, 60.05), NAVY)
		words(plaque, "LEGEND\n" .. string.upper(info.legend or "OUR LEGEND"), Enum.NormalId.Back, GOLD)
		plinth:SetAttribute("Legend", info.legend or "")
	end
	-- ENTRANCE ARCH over the way in
	if on.arch then
		any = true
		for _, x in ipairs({ -9, 9 }) do
			part(folder, "LooksArchPost", V(1.6, 16, 1.6), at(x, 8, 56), club)
			part(folder, "LooksArchCap", V(2.2, 0.8, 2.2), at(x, 16.4, 56), trim, Enum.Material.Neon)
		end
		local top = part(folder, "LooksArchTop", V(20, 2.6, 1.2), at(0, 15, 56), NAVY)
		words(top, string.upper(info.clubName or ""), Enum.NormalId.Back, trim)
		words(top, "WELCOME TO " .. string.upper(info.clubName or ""), Enum.NormalId.Front, trim)
	end
	-- NAME A STAND: your words along the front of the main stand's roof (or above the top row)
	if on.standName and box and info.stand then
		any = true
		local y = box.roofY and box.roofY + 2.2 or box.y1 + 4
		local z = box.roofZ and box.roofZ + 0.2 or box.zb
		local sign = part(folder, "LooksStandName", V(math.min(60, box.x1 - box.x0 + 8), 3.2, 0.5), at((box.x0 + box.x1) / 2, y, z), NAVY)
		words(sign, string.upper(info.stand), Enum.NormalId.Back, trim)
	end
	-- MASCOT: a marker only. Each player's own game builds ChatGPT's mascot on it and walks it
	-- round the forecourt waving (LooksShop.startWorld), so no moving parts are sent from here.
	if on.mascot and on.mascot.mascot then
		any = true
		local spot = part(folder, "LooksMascot", V(1, 1, 1), at(0, 0, 0), WHITE, nil, 1)
		spot:SetAttribute("Kind", on.mascot.mascot)
		spot:SetAttribute("Club", club)
		spot:SetAttribute("Trim", trim)
	end
	-- "MADE AT <CLUB>": visitors see whose makeover this is
	if any then
		local plaque = part(folder, "LooksMadeAt", V(8, 2.2, 0.3), at(-14, 4.2, 66.4), NAVY)
		words(plaque, "STADIUM MAKEOVER\nMADE AT " .. string.upper(info.clubName or ""), Enum.NormalId.Back, GOLD)
	end
	return folder
end

------------------------------------------------------------
-- SHOWS: kick-off (light show, fireworks, flares, tifo) and goals (smoke, lightning, confetti).
-- Soft and spaced out: no flashing faster than three times a second (CLAUDE.md).
------------------------------------------------------------
local function showFolder(model)
	local f = model:FindFirstChild("LooksShow")
	if not f then
		f = Instance.new("Folder")
		f.Name = "LooksShow"
		f.Parent = model
	end
	return f
end

local function emitter(p, props)
	local e = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do e[k] = v end
	e.Parent = p
	return e
end

-- Lights sweep the stands in club colours: the lamps change colour every 0.6 s, softly.
function World.lightShow(model, info, seconds)
	local lamps = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "FloodlightLamp" then table.insert(lamps, d) end
	end
	local base = World.frame(model)
	local f = showFolder(model)
	local beams = {}
	if base then
		for i = 1, 4 do
			local x = ({ -45, -15, 15, 45 })[i]
			local b = part(f, "LooksBeam", V(1.2, 60, 1.2), base * CFrame.new(x, 30, -20) * CFrame.Angles(0, 0, math.rad(i % 2 == 0 and 18 or -18)), i % 2 == 0 and info.trim or info.club, Enum.Material.Neon, 0.6)
			table.insert(beams, b)
			Debris:AddItem(b, seconds + 1)
		end
	end
	task.spawn(function()
		local before = {}
		-- (another show already going, like a goal in the middle of the kick off one: its colours aren't the lamps' own)
		local run = (model:GetAttribute("LooksShowRun") or 0) + 1
		model:SetAttribute("LooksShowRun", run)
		for _, l in ipairs(lamps) do
			before[l] = l:GetAttribute("LooksShowColor") or l.Color
			l:SetAttribute("LooksShowColor", before[l])
		end
		local colours = { info.club, info.trim, WHITE }
		local t0 = os.clock()
		local step = 0
		while os.clock() - t0 < seconds and model.Parent and model:GetAttribute("LooksShowRun") == run do
			step += 1
			for i, l in ipairs(lamps) do
				if l.Parent then TweenService:Create(l, TweenInfo.new(0.5), { Color = colours[(i + step) % #colours + 1] }):Play() end
			end
			for i, b in ipairs(beams) do
				if b.Parent then
					TweenService:Create(b, TweenInfo.new(0.55), { CFrame = b.CFrame * CFrame.Angles(0, 0, math.rad((step + i) % 2 == 0 and 36 or -36)) }):Play()
				end
			end
			task.wait(0.6)
		end
		if model:GetAttribute("LooksShowRun") ~= run then return end -- (the newer show puts them back)
		for l, c in pairs(before) do
			if l.Parent then
				TweenService:Create(l, TweenInfo.new(0.3), { Color = c }):Play()
				l:SetAttribute("LooksShowColor", nil)
			end
		end
	end)
end

-- Fireworks over the main stand's roof as the teams come out
function World.fireworks(model, info, count)
	local base = World.frame(model)
	if not base then return end
	local f = showFolder(model)
	task.spawn(function()
		for i = 1, count or 6 do
			local colour = i % 2 == 0 and info.trim or info.club
			local x = math.random(-40, 40)
			local start = base * CFrame.new(x, 4, -48)
			local rocket = part(f, "LooksFirework", V(0.7, 1.8, 0.7), start, colour, Enum.Material.Neon)
			local burst = emitter(rocket, {
				Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(colour), LightEmission = 1,
				Brightness = 5, Size = NumberSequence.new(3, 0), Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(34, 48),
				SpreadAngle = Vector2.new(180, 180), Drag = 2.5, Acceleration = V(0, -12, 0), Rate = 0,
			})
			local up = TweenService:Create(rocket, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = start + V(0, math.random(55, 70), 0) })
			up:Play()
			up.Completed:Connect(function()
				rocket.Transparency = 1
				burst:Emit(120)
			end)
			Debris:AddItem(rocket, 4)
			task.wait(0.55)
		end
	end)
end

-- Smoke flares in club colours along your end
function World.flares(model, info, seconds)
	local base = World.frame(model)
	if not base then return end
	local f = showFolder(model)
	for i, z in ipairs({ -22, -8, 8, 22 }) do
		local p = part(f, "LooksFlare", V(0.4, 1, 0.4), base * CFrame.new(54, 1.6, z), i % 2 == 0 and info.trim or info.club, Enum.Material.Neon)
		emitter(p, {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(i % 2 == 0 and info.trim or info.club),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 9) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(4, 6), Rate = 14, Speed = NumberRange.new(4, 7), SpreadAngle = Vector2.new(15, 15),
			Acceleration = V(0, 2, 0), RotSpeed = NumberRange.new(-20, 20),
		})
		Debris:AddItem(p, seconds)
	end
end

-- The tifo: a giant flag with your badge over the whole main stand for a while
function World.tifo(model, info, seconds)
	local base = World.frame(model)
	if not base then return end
	local box = mainStand(survey(model, base))
	if not box then return end
	local f = showFolder(model)
	local flag = onStand(f, base, box, (box.x0 + box.x1) / 2, box.x1 - box.x0 + 6, "LooksTifo", info.club)
	local mid = part(f, "LooksTifoBadge", V(flag.Size.Z, 0.05, flag.Size.Z), flag.CFrame * CFrame.new(0, 0.1, 0), info.club, nil, 1)
	badgeGui(mid, info.crest, Enum.NormalId.Top)
	for _, e in ipairs({ -1, 1 }) do
		part(f, "LooksTifoEdge", V(flag.Size.X, 0.14, 0.8), flag.CFrame * CFrame.new(0, 0.02, e * (flag.Size.Z / 2 - 0.4)), info.trim)
	end
	for _, p in ipairs(f:GetChildren()) do
		if p.Name:sub(1, 9) == "LooksTifo" then Debris:AddItem(p, seconds) end
	end
end

-- GOAL EFFECTS when the owner scores at home: kind "smoke", "lightning" or "confetti"
function World.goal(model, info, kind)
	local base = World.frame(model)
	if not base then return end
	local f = showFolder(model)
	if kind == "smoke" then
		for _, x in ipairs({ -52, 52 }) do
			for i, z in ipairs({ -6, 6 }) do
				local p = part(f, "LooksGoalSmoke", V(0.5, 0.5, 0.5), base * CFrame.new(x, 1.5, z), info.club, nil, 1)
				local e = emitter(p, {
					Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(i % 2 == 0 and info.trim or info.club),
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 12) }),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
					Lifetime = NumberRange.new(3, 4.5), Rate = 0, Speed = NumberRange.new(8, 14), SpreadAngle = Vector2.new(35, 35),
					Acceleration = V(0, 3, 0),
				})
				e:Emit(40)
				Debris:AddItem(p, 5)
			end
		end
	elseif kind == "lightning" then
		task.spawn(function()
			for strike = 1, 2 do
				for _, x in ipairs({ -50, 50 }) do
					local top = V(x + math.random(-6, 6), 60, math.random(-10, 10))
					local pos = top
					for _ = 1, 6 do
						local nxt = pos + V(math.random(-4, 4), -9.5, math.random(-4, 4))
						local mid = (pos + nxt) / 2
						local len = (nxt - pos).Magnitude
						local cf = CFrame.lookAt(mid, nxt)
						local bolt = part(f, "LooksBolt", V(0.6, 0.6, len), base * cf, Color3.fromRGB(200, 230, 255), Enum.Material.Neon)
						Debris:AddItem(bolt, 0.45)
						pos = nxt
					end
				end
				task.wait(0.9) -- two strikes, well under three flashes a second
			end
		end)
	else -- confetti
		for _, x in ipairs({ -30, 0, 30 }) do
			local p = part(f, "LooksConfetti", V(30, 0.5, 40), base * CFrame.new(x, 45, 0), info.club, nil, 1)
			local e = emitter(p, {
				Texture = "rbxasset://textures/particles/sparkles_main.dds",
				Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, info.club), ColorSequenceKeypoint.new(0.5, info.trim), ColorSequenceKeypoint.new(1, GOLD) }),
				Size = NumberSequence.new(0.8), Lifetime = NumberRange.new(5, 7), Rate = 0, Speed = NumberRange.new(2, 5),
				SpreadAngle = Vector2.new(180, 180), Acceleration = V(0, -6, 0), Drag = 1, RotSpeed = NumberRange.new(-200, 200),
				Rotation = NumberRange.new(0, 360), Shape = Enum.ParticleEmitterShape.Box,
			})
			e:Emit(160)
			Debris:AddItem(p, 8)
		end
	end
end

return World
