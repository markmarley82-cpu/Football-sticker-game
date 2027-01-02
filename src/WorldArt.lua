-- ChatGPT's world art round the town (branch world-art): East Town and its shop row,
-- the League Arch finals stadium (with players' tunnel, big display and dressing),
-- the matchday signs, and the four parody sponsors on the pitchside ad boards.
-- ModuleScript named exactly WorldArt in ReplicatedStorage, next to EastTownArt and
-- LeagueArchArt (the part lists). StickerServer builds it all once; StadiumBuilder uses
-- the sponsors for each ground's ad boards.

local WorldArt = {}

-- Pictures still to upload to Roblox. 0 = not uploaded yet: the boards then show the
-- sponsor's name in its own colours instead, so nothing looks broken.
WorldArt.WORLD_IMAGES = {
	["crossbar-cola.png"] = 135123236960178, -- assets/world/matchday-dressing/sponsor-campaigns
	["offside-os.png"] = 73948839716766,
	["nutmeg-mobile.png"] = 85924139043906,
	["var-vision.png"] = 94469390375670,
}

-- The four parody sponsors (GPT's matchday-dressing). bg = the picture's own background
-- colour, used round the picture and for the lettered stand-in.
WorldArt.SPONSORS = {
	{ name = "CROSSBAR COLA", tag = "ALL FIZZ. NO VAR.", file = "crossbar-cola.png", bg = { 139, 40, 60 }, ink = { 255, 244, 220 }, tagInk = { 255, 205, 110 } },
	{ name = "OFFSIDE O'S", tag = "THE BREAKFAST THAT WENT TOO EARLY.", file = "offside-os.png", bg = { 255, 209, 81 }, ink = { 28, 48, 100 }, tagInk = { 110, 60, 10 } },
	{ name = "NUTMEG MOBILE", tag = "FULL BARS. NO DEFENCE.", file = "nutmeg-mobile.png", bg = { 7, 83, 72 }, ink = { 230, 255, 245 }, tagInk = { 130, 240, 200 } },
	{ name = "VAR-VISION", tag = "NOW WITH 100% MORE REPLAYS.", file = "var-vision.png", bg = { 30, 14, 61 }, ink = { 255, 240, 250 }, tagInk = { 255, 160, 220 } },
}

-- Where League Arch sits in the world. GPT's placement.json had it at X = 850; it's half as big again now (LeagueArchArt.bigger),
-- so its middle is further out and the front wall is where it was.
WorldArt.ARCH_AT = Vector3.new(897, 0, 0)

-- The two teleport pads: one beside League Square, one on the League Arch forecourt.
-- arrive = where you land (a few studs off the other pad, so you don't bounce back).
WorldArt.PADS = {
	{ name = "TO LEAGUE ARCH", at = Vector3.new(58, 0.56, 20), arrive = CFrame.new(735, 4.5, 0) * CFrame.Angles(0, -math.pi / 2, 0) },
	{ name = "BACK TO TOWN", at = Vector3.new(742, 1.12, -15), arrive = CFrame.new(58, 4.5, 10) },
}
WorldArt.PAD_WAIT = 4 -- seconds before the same player can use a pad again

-- "rbxassetid://..." for an uploaded picture, or nil while it's still 0
function WorldArt.image(file)
	local id = WorldArt.WORLD_IMAGES[file]
	if id and id ~= 0 then
		return "rbxassetid://" .. id
	end
	return nil
end

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- GUI properties are kept as plain numbers in the part lists; turn them into Roblox values.
local ENUMS = { Face = "NormalId", Font = "Font", TextXAlignment = "TextXAlignment", ScaleType = "ScaleType", SizingMode = "SurfaceGuiSizingMode" }
local function value(key, v)
	if key == "Position" or key == "Size" then
		return UDim2.new(v[1], v[2], v[3], v[4])
	elseif key == "CanvasSize" then
		return Vector2.new(v[1], v[2])
	elseif key:sub(-6) == "Color3" then
		return rgb(v)
	elseif ENUMS[key] then
		return Enum[ENUMS[key]][v]
	end
	return v
end

local function makeGui(node, parent)
	local obj = Instance.new(node[1])
	for key, v in pairs(node[2]) do
		obj[key] = value(key, v)
	end
	for _, child in ipairs(node[3] or {}) do
		makeGui(child, obj)
	end
	obj.Parent = parent
	return obj
end

local MATERIALS = { Plastic = Enum.Material.Plastic, SmoothPlastic = Enum.Material.SmoothPlastic, Neon = Enum.Material.Neon, Grass = Enum.Material.Grass }

-- Build one of GPT's part lists ({PARTS=, GUIS=}) into a Model. at = CFrame (or nil for
-- world positions). Parts with g="..." go into a sub-model of that name (each sign, shop...).
function WorldArt.build(art, parent, name, at)
	local model = Instance.new("Model")
	model.Name = name
	local groups = {}
	for i, d in ipairs(art.PARTS) do
		local p = Instance.new("Part")
		p.Name = d[1]
		p.Anchored = true
		p.CanCollide = d.solid == true
		p.CanTouch = false
		p.CanQuery = d.solid == true
		p.CastShadow = not d.noShadow
		p.Size = Vector3.new(d[2][1], d[2][2], d[2][3])
		local c = d[3]
		local cf = #c > 3 and CFrame.new(c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12]) or CFrame.new(c[1], c[2], c[3])
		p.CFrame = at and at * cf or cf
		p.Color = rgb(d[4])
		p.Material = MATERIALS[d.mat or "Plastic"] or Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if d.turf then -- blades of grass, once the picture's uploaded (Data.turf)
			pcall(function() require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData", 3)).turf(p, d.turf, 14) end)
		end
		for _, node in ipairs(art.GUIS[i] or {}) do
			makeGui(node, p)
		end
		local holder = model
		if d.g then
			holder = groups[d.g]
			if not holder then
				holder = Instance.new("Model")
				holder.Name = d.g
				holder.Parent = model
				groups[d.g] = holder
			end
		end
		p.Parent = holder
		if i % 200 == 0 then task.wait() end
	end
	model.Parent = parent
	return model
end

-- GPT's arch ad boards have a hidden CampaignImage_<file> picture over lettered artwork:
-- show the picture once it's uploaded.
local function showCampaigns(root)
	for _, obj in ipairs(root:GetDescendants()) do
		if obj:IsA("ImageLabel") and obj.Name:sub(1, 14) == "CampaignImage_" then
			local image = WorldArt.image(obj.Name:sub(15) .. ".png")
			if image then
				obj.Image = image
				obj.Visible = true
			end
		end
	end
end

-- One of the four sponsors on a ground's pitchside board (n = 1..4). The face is
-- covered in the sponsor's colour with the picture on top (or its name while the
-- picture is 0).
function WorldArt.adBoard(part, n, face)
	local s = WorldArt.SPONSORS[(n - 1) % #WorldArt.SPONSORS + 1]
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SponsorGui"
	gui.Face = face or Enum.NormalId.Back
	gui.CanvasSize = Vector2.new(600, 100)
	gui.LightInfluence = 0.3
	local back = Instance.new("Frame")
	back.Name = "SponsorColour"
	back.Size = UDim2.fromScale(1, 1)
	back.BorderSizePixel = 0
	back.BackgroundColor3 = rgb(s.bg)
	back.Parent = gui
	local image = WorldArt.image(s.file)
	if image then
		local pic = Instance.new("ImageLabel")
		pic.Name = "Campaign"
		pic.Size = UDim2.fromScale(1, 1)
		pic.BackgroundTransparency = 1
		pic.ScaleType = Enum.ScaleType.Fit -- the picture is long and thin: keep its shape
		pic.Image = image
		pic.Parent = back
	else
		local function words(name, text, y, h, font, colour)
			local t = Instance.new("TextLabel")
			t.Name = name
			t.Position = UDim2.fromScale(0.04, y)
			t.Size = UDim2.fromScale(0.92, h)
			t.BackgroundTransparency = 1
			t.Font = font
			t.TextScaled = true
			t.TextColor3 = rgb(colour)
			t.Text = text
			t.Parent = back
		end
		words("Sponsor", s.name, 0.06, 0.62, Enum.Font.GothamBlack, s.ink)
		words("Tagline", s.tag, 0.68, 0.26, Enum.Font.GothamBold, s.tagInk)
	end
	gui.Parent = part
	return gui
end

-- The League Arch display and the FINALS WELCOME sign follow workspace attributes
-- that the server sets with setArch: ArchTitle, ArchHome, ArchAway, ArchScore, ArchStatus.
-- ArchStatus "" = no final on: the display says LEAGUE ARCH / FINALS VENUE.
local function setText(root, name, text)
	for _, obj in ipairs(root:GetDescendants()) do
		if obj.Name == name and obj:IsA("TextLabel") then
			obj.Text = text
		end
	end
end
function WorldArt.showArch(arch, signs)
	local function get(key)
		local v = workspace:GetAttribute(key)
		return v ~= nil and tostring(v) or ""
	end
	local status = get("ArchStatus")
	local screen = arch and arch:FindFirstChild("CupFinalScreen", true)
	if screen then
		if status == "" then
			setText(screen, "Competition", "LEAGUE ARCH")
			setText(screen, "FinalistAName", "")
			setText(screen, "FinalistBName", "")
			setText(screen, "ScoreA", "")
			setText(screen, "ScoreB", "")
			setText(screen, "MatchState", "FINALS VENUE")
		else
			local title = get("ArchTitle")
			setText(screen, "Competition", string.upper(title ~= "" and title or "CUP FINAL"))
			setText(screen, "FinalistAName", string.upper(get("ArchHome")))
			setText(screen, "FinalistBName", string.upper(get("ArchAway")))
			-- "2-1" or "2 - 1" -> 2 and 1; a dash until there's a score (NEXT FINAL)
			local a, b = get("ArchScore"):match("(%d+)%D+(%d+)")
			setText(screen, "ScoreA", (status ~= "NEXT FINAL" and a) or "—")
			setText(screen, "ScoreB", (status ~= "NEXT FINAL" and b) or "—")
			setText(screen, "MatchState", string.upper(status))
		end
	end
	-- the finals welcome sign on the approach: "CUP FINAL" is the venue's dressing,
	-- so it says FINALS VENUE when nothing is on, and the competition's name when it is
	local welcome = signs and signs:FindFirstChild("FinalsWelcome", true)
	if welcome then
		local title = get("ArchTitle")
		for _, obj in ipairs(welcome:GetDescendants()) do
			if obj.Name == "Title" and obj:IsA("TextLabel") then
				obj.TextScaled = true
				obj.Text = (status ~= "" and title ~= "") and string.upper(title) or "FINALS VENUE"
			end
		end
	end
end
function WorldArt.watchArch(arch, signs)
	WorldArt.showArch(arch, signs)
	for _, key in ipairs({ "ArchTitle", "ArchHome", "ArchAway", "ArchScore", "ArchStatus" }) do
		workspace:GetAttributeChangedSignal(key):Connect(function()
			WorldArt.showArch(arch, signs)
		end)
	end
end

-- Server helper: what the League Arch display shows. status = "NEXT FINAL", "LIVE",
-- "FULL TIME", or "" for no final on. StickerServer has the same setArch.
function WorldArt.setArch(title, home, away, score, status)
	workspace:SetAttribute("ArchTitle", tostring(title or ""))
	workspace:SetAttribute("ArchHome", tostring(home or ""))
	workspace:SetAttribute("ArchAway", tostring(away or ""))
	workspace:SetAttribute("ArchScore", tostring(score or ""))
	workspace:SetAttribute("ArchStatus", tostring(status or ""))
end

local padUsed = {} -- player -> when they last used a pad
-- A teleport pad with a sign over it. Stepping on it takes you to the other end.
local function pad(parent, info)
	local model = Instance.new("Model")
	model.Name = info.name
	local function part(name, size, cf, colour, material, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = solid == true
		p.CanTouch = false
		p.Size = size
		p.CFrame = cf
		p.Color = colour
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local base = info.at
	part("PadBase", Vector3.new(7, 0.3, 7), CFrame.new(base + Vector3.new(0, 0.15, 0)), Color3.fromRGB(19, 37, 61), nil, true)
	local glow = part("Pad", Vector3.new(5.6, 0.12, 5.6), CFrame.new(base + Vector3.new(0, 0.36, 0)), Color3.fromRGB(13, 193, 179), Enum.Material.Neon, true)
	glow.CanTouch = true
	part("PadPost", Vector3.new(0.4, 7, 0.4), CFrame.new(base + Vector3.new(0, 3.5, -3.3)), Color3.fromRGB(118, 141, 157))
	local board = part("PadSign", Vector3.new(7, 1.6, 0.3), CFrame.new(base + Vector3.new(0, 7.4, -3.3)), Color3.fromRGB(19, 37, 61))
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(440, 100)
		gui.LightInfluence = 0.2
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextColor3 = Color3.fromRGB(255, 213, 65)
		t.Text = info.name
		t.Parent = gui
		gui.Parent = board
	end
	local Players = game:GetService("Players")
	local last = padUsed -- shared by both pads, so you can't bounce straight back
	glow.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not player or not humanoid or humanoid.Health <= 0 then
			return
		end
		if last[player] and os.clock() - last[player] < WorldArt.PAD_WAIT then
			return
		end
		last[player] = os.clock()
		character:PivotTo(info.arrive)
	end)
	model.Parent = parent
	return model
end

-- League Arch on its own (stadium, tunnel and display, dressing) at `at`
-- (default ARCH_AT). A finals view could build it too.
function WorldArt.buildLeagueArch(parent, at)
	local Arch = require(script.Parent:WaitForChild("LeagueArchArt"))
	local where = CFrame.new(at or WorldArt.ARCH_AT)
	local model = Instance.new("Model")
	model.Name = "LeagueArch"
	WorldArt.build(Arch.STADIUM, model, "Stadium", where)
	WorldArt.build(Arch.WALKOUT, model, "Walkout", where)
	WorldArt.build(Arch.DRESSING, model, "Dressing", where)
	Arch.bigger(model, where)
	showCampaigns(model)
	model.Parent = parent
	return model
end

-- Everything, once, by the server: East Town (road, shop row, signs), the old town's four
-- signs, League Arch, the two pads, and the display following setArch.
function WorldArt.buildAll(parent)
	local East = require(script.Parent:WaitForChild("EastTownArt"))
	local east = Instance.new("Model")
	east.Name = "EastTown"
	WorldArt.build(East.EXTENSION, east, "Extension")
	WorldArt.build(East.SHOP_ROW, east, "ShopRow")
	local signs = WorldArt.build(East.EAST_SIGNS, east, "EastSigns")
	east.Parent = parent
	WorldArt.build(East.TOWN_SIGNS, parent, "TownSigns")
	local arch = WorldArt.buildLeagueArch(parent)
	-- the finishing off uses the town's builders; if it ever fails, GPT's stadium and road are still there
	local town = script.Parent:FindFirstChild("TownArt")
	local okTown, Town = pcall(require, town)
	local okLife, Life = pcall(require, script.Parent:FindFirstChild("TownLife"))
	Life = okLife and type(Life) == "table" and Life or nil
	if town and okTown and Town.kit then
		for _, job in ipairs({
			function() East.finish(east, Town.kit) end,
			function() require(script.Parent:WaitForChild("LeagueArchArt")).finish(arch, CFrame.new(WorldArt.ARCH_AT), Town.kit, Life) end,
		}) do
			local good, why = pcall(job)
			if not good then warn("[WorldArt] " .. tostring(why)) end
		end
	end
	local pads = Instance.new("Model")
	pads.Name = "LeagueArchPads"
	for _, info in ipairs(WorldArt.PADS) do
		pad(pads, info)
	end
	pads.Parent = parent
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		padUsed[player] = nil
	end)
	WorldArt.watchArch(arch, signs)
	return east, arch
end

return WorldArt
