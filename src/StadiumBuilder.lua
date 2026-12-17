-- Football Sticker Game: Stadium Builder
-- This is a ModuleScript. It goes in ServerScriptService and MUST be
-- named StadiumBuilder. StickerServer uses it to build each player's
-- ground from blocks, bigger and better as they buy upgrades.
--
-- Everything is built around the centre of the pitch (origin), with the
-- pitch running along X. Plots never rotate, so positions are simple sums.

local Builder = {}

-- What can be upgraded, how far, and what each level costs
Builder.UPGRADES = {
	{ id = "stands", name = "Stands", max = 4, costs = { 150, 300, 600, 1000 },
		about = { "A proper stand down one side", "A second stand across the pitch", "Stands behind both goals", "Bigger stands with roofs" },
		perk = "+5 coins a match for every level (bigger crowds)" },
	{ id = "lights", name = "Floodlights", max = 2, costs = { 200, 500 },
		about = { "Two floodlight towers", "Four floodlight towers" }, perk = "Look the business at night" },
	{ id = "screen", name = "Big Screen", max = 1, costs = { 400 },
		about = { "A big screen showing your last result" }, perk = "+5 coins a match (adverts)" },
	{ id = "shop", name = "Tea Hut & Club Shop", max = 2, costs = { 150, 350 },
		about = { "A tea hut", "A club shop" }, perk = "+5 coins a match for every level" },
}

Builder.PITCH_LENGTH = 100
Builder.PITCH_WIDTH = 64

local WHITE = Color3.fromRGB(245, 245, 245)
local WOOD = Color3.fromRGB(120, 85, 55)
local CONCRETE = Color3.fromRGB(170, 170, 175)
local GRASS_A = Color3.fromRGB(70, 160, 70)
local GRASS_B = Color3.fromRGB(60, 145, 62)

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- Build a stadium. levels = { stands = 0..4, lights = 0..2, screen = 0..1, shop = 0..2 }
-- info = { clubName, ownerName, record = { played, won, drawn, lost }, lastResult = "..." , kit = { shirt, trim } }
-- Returns the Model.
function Builder.build(parent, origin, levels, info)
	local model = Instance.new("Model")
	model.Name = "Stadium"
	local L, W = Builder.PITCH_LENGTH, Builder.PITCH_WIDTH
	local club = rgb(info.kit.shirt)
	local trim = rgb(info.kit.trim)

	local function block(name, size, offset, color, material, transparency)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = CFrame.new(origin + offset)
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Transparency = transparency or 0
		p.Parent = model
		return p
	end

	-- the ground the stadium sits on
	block("Ground", Vector3.new(L + 80, 1, W + 100), Vector3.new(0, 0.5, 0), Color3.fromRGB(95, 110, 95), Enum.Material.Concrete)

	-- pitch with mown stripes
	local stripes = 10
	for i = 1, stripes do
		local x = -L / 2 + (i - 0.5) * L / stripes
		block("Pitch", Vector3.new(L / stripes, 0.4, W), Vector3.new(x, 1.2, 0), i % 2 == 0 and GRASS_A or GRASS_B, Enum.Material.Grass)
	end

	-- white lines
	local function line(size, offset)
		block("Line", size, offset + Vector3.new(0, 1.45, 0), WHITE)
	end
	line(Vector3.new(L, 0.1, 0.6), Vector3.new(0, 0, -W / 2))
	line(Vector3.new(L, 0.1, 0.6), Vector3.new(0, 0, W / 2))
	line(Vector3.new(0.6, 0.1, W), Vector3.new(-L / 2, 0, 0))
	line(Vector3.new(0.6, 0.1, W), Vector3.new(L / 2, 0, 0))
	line(Vector3.new(0.6, 0.1, W), Vector3.new(0, 0, 0))
	for i = 0, 15 do -- centre circle
		local a = i * math.pi / 8
		line(Vector3.new(1.8, 0.1, 0.6), Vector3.new(math.sin(a) * 9, 0, math.cos(a) * 9))
	end
	for _, side in ipairs({ -1, 1 }) do -- penalty boxes
		line(Vector3.new(0.6, 0.1, 30), Vector3.new(side * (L / 2 - 16), 0, 0))
		line(Vector3.new(16, 0.1, 0.6), Vector3.new(side * (L / 2 - 8), 0, -15))
		line(Vector3.new(16, 0.1, 0.6), Vector3.new(side * (L / 2 - 8), 0, 15))
	end

	-- goals
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (L / 2 + 0.4)
		block("GoalPost", Vector3.new(0.5, 6, 0.5), Vector3.new(x, 4.4, -6), WHITE)
		block("GoalPost", Vector3.new(0.5, 6, 0.5), Vector3.new(x, 4.4, 6), WHITE)
		block("Crossbar", Vector3.new(0.5, 0.5, 12.5), Vector3.new(x, 7.4, 0), WHITE)
		block("Net", Vector3.new(3, 6, 12), Vector3.new(x + side * 1.8, 4.4, 0), WHITE, Enum.Material.ForceField, 0.6)
	end

	-- a stand: stepped rows of seats along one side
	local function stand(name, center, alongX, length, tiers, seatColor, roof, rowColor)
		for t = 1, tiers do
			local depth = 3
			local out = 2 + (t - 0.5) * depth
			local height = 2.5 + t * 2.2
			local size = alongX and Vector3.new(length, height, depth) or Vector3.new(depth, height, length)
			local offset = alongX and Vector3.new(center.X, height / 2 + 1, center.Z + center.Y * out)
				or Vector3.new(center.X + center.Y * out, height / 2 + 1, center.Z)
			block(name, size, offset, t % 2 == 0 and seatColor or (rowColor or trim), Enum.Material.SmoothPlastic)
		end
		if roof then
			local reach = 2 + tiers * 3
			local top = 2.5 + tiers * 2.2 + 6
			local size = alongX and Vector3.new(length, 0.8, reach) or Vector3.new(reach, 0.8, length)
			local offset = alongX and Vector3.new(center.X, top, center.Z + center.Y * (reach / 2 + 1))
				or Vector3.new(center.X + center.Y * (reach / 2 + 1), top, center.Z)
			block(name .. "Roof", size, offset, CONCRETE, Enum.Material.Metal)
		end
	end
	-- center = Vector3(x, direction, z): direction says which way the stand steps back
	local s = levels.stands or 0
	local tiers = s >= 4 and 5 or 3
	if s == 0 then
		stand("RicketyStand", Vector3.new(0, -1, -W / 2), true, 30, 2, WOOD, false, Color3.fromRGB(140, 105, 70))
	end
	if s >= 1 then
		stand("NorthStand", Vector3.new(0, -1, -W / 2), true, L - 6, tiers, club, s >= 4)
	end
	if s >= 2 then
		stand("SouthStand", Vector3.new(0, 1, W / 2), true, L - 6, tiers, club, s >= 4)
	end
	if s >= 3 then
		stand("WestStand", Vector3.new(-L / 2 - 3, -1, 0), false, W - 10, tiers, club, false)
		stand("EastStand", Vector3.new(L / 2 + 3, 1, 0), false, W - 10, tiers, club, false)
	end

	-- floodlights
	local lights = levels.lights or 0
	local corners = {}
	if lights >= 1 then
		corners = { Vector3.new(-L / 2 - 10, 0, -W / 2 - 24), Vector3.new(L / 2 + 10, 0, W / 2 + 24) }
	end
	if lights >= 2 then
		table.insert(corners, Vector3.new(L / 2 + 10, 0, -W / 2 - 24))
		table.insert(corners, Vector3.new(-L / 2 - 10, 0, W / 2 + 24))
	end
	for _, c in ipairs(corners) do
		block("FloodlightPole", Vector3.new(1.5, 40, 1.5), c + Vector3.new(0, 21, 0), CONCRETE, Enum.Material.Metal)
		local lamp = block("FloodlightLamp", Vector3.new(7, 4, 1.5), c + Vector3.new(0, 42, 0), Color3.fromRGB(255, 250, 220), Enum.Material.Neon)
		local glow = Instance.new("PointLight")
		glow.Brightness = 3
		glow.Range = 60
		glow.Parent = lamp
	end

	-- big screen behind the west goal, showing your last result
	if (levels.screen or 0) >= 1 then
		local x = -L / 2 - 24
		block("ScreenPost", Vector3.new(1.5, 18, 1.5), Vector3.new(x, 10, -8), CONCRETE, Enum.Material.Metal)
		block("ScreenPost", Vector3.new(1.5, 18, 1.5), Vector3.new(x, 10, 8), CONCRETE, Enum.Material.Metal)
		local screen = block("BigScreen", Vector3.new(1, 12, 22), Vector3.new(x, 24, 0), Color3.fromRGB(15, 15, 20))
		local sg = Instance.new("SurfaceGui")
		sg.Name = "ScreenGui"
		sg.Face = Enum.NormalId.Right -- faces the pitch (+X)
		sg.PixelsPerStud = 25
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.Parent = screen
		local t = Instance.new("TextLabel")
		t.Name = "ScreenText"
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3 = Color3.fromRGB(10, 20, 40)
		t.TextColor3 = Color3.fromRGB(255, 204, 0)
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.Text = string.upper(info.clubName) .. "\n" .. (info.lastResult or "WELCOME!")
		t.Parent = sg
	end

	-- tea hut and club shop by the entrance
	local shop = levels.shop or 0
	if shop >= 1 then
		local hut = Vector3.new(L / 2 - 10, 0, W / 2 + 26)
		block("TeaHut", Vector3.new(10, 7, 8), hut + Vector3.new(0, 4.5, 0), Color3.fromRGB(230, 220, 190), Enum.Material.WoodPlanks)
		block("TeaHutRoof", Vector3.new(12, 1, 10), hut + Vector3.new(0, 8.5, 0), Color3.fromRGB(180, 50, 40))
		block("TeaHutSign", Vector3.new(6, 2, 0.4), hut + Vector3.new(0, 6, 4.2), WHITE)
	end
	if shop >= 2 then
		local store = Vector3.new(-L / 2 + 14, 0, W / 2 + 26)
		block("ClubShop", Vector3.new(16, 9, 10), store + Vector3.new(0, 5.5, 0), club)
		block("ClubShopRoof", Vector3.new(18, 1, 12), store + Vector3.new(0, 10.5, 0), trim)
		block("ClubShopDoor", Vector3.new(3, 6, 0.4), store + Vector3.new(0, 4, 5.2), Color3.fromRGB(60, 40, 30))
	end

	-- the club sign at the entrance, with the prompts to challenge or manage
	local signPos = Vector3.new(0, 0, W / 2 + 30)
	block("SignPost", Vector3.new(1, 8, 1), signPos + Vector3.new(-7, 4.5, 0), WOOD)
	block("SignPost", Vector3.new(1, 8, 1), signPos + Vector3.new(7, 4.5, 0), WOOD)
	local board = block("ClubSign", Vector3.new(18, 6, 0.6), signPos + Vector3.new(0, 9, 0), club)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "SignGui"
	sg.Face = Enum.NormalId.Back -- faces away from the pitch (+Z), towards visitors
	sg.PixelsPerStud = 25
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.Parent = board
	local t = Instance.new("TextLabel")
	t.Name = "SignText"
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	local r = info.record
	t.Text = string.format("%s\nManager: %s\nP%d  W%d  D%d  L%d", string.upper(info.clubName), info.ownerName, r.played, r.won, r.drawn, r.lost)
	t.Parent = sg
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = t

	local challenge = Instance.new("ProximityPrompt")
	challenge.Name = "ChallengePrompt"
	challenge.ActionText = "Challenge"
	challenge.ObjectText = info.clubName
	challenge.HoldDuration = 0.5
	challenge.MaxActivationDistance = 14
	challenge.RequiresLineOfSight = false
	challenge.Parent = board
	local manage = Instance.new("ProximityPrompt")
	manage.Name = "ManagePrompt"
	manage.ActionText = "Manage your club"
	manage.ObjectText = info.clubName
	manage.MaxActivationDistance = 14
	manage.RequiresLineOfSight = false
	manage.Enabled = false -- the owner's own game switches this on for them
	manage.Parent = board

	-- where the owner appears
	local spawnSpot = Instance.new("Part")
	spawnSpot.Name = "SpawnSpot"
	spawnSpot.Anchored = true
	spawnSpot.CanCollide = false
	spawnSpot.Transparency = 1
	spawnSpot.Size = Vector3.new(4, 1, 4)
	spawnSpot.CFrame = CFrame.new(origin + Vector3.new(0, 4, W / 2 + 38))
	spawnSpot.Parent = model

	model.Parent = parent
	return model
end

return Builder
