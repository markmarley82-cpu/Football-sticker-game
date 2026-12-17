-- Football Sticker Game: Sticker Book (cards and packs)
-- This is a LocalScript. It goes in StarterPlayer > StarterPlayerScripts.
-- It needs the FootballData module in ReplicatedStorage and the
-- StickerServer script in ServerScriptService (packs and saving
-- happen on the server, so nobody can cheat and nothing gets lost).

------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------
-- (Packs, odds and the free-pack timer are set in StickerServer.)
local REVEAL_DELAY = 0.45         -- seconds between cards flipping in
local MATCH_LINE_DELAY = 0.4      -- seconds between commentary lines

-- CARD ARTWORK: upload the blank card frames (Window > Asset Manager >
-- Import), right-click each one > Copy Asset ID, and paste the
-- number in below, e.g. "rbxassetid://1234567890".
-- Leave them as "" to use the plain built-in card instead.
local CARD_IMAGE = ""
local RARE_IMAGE = ""

-- Where things sit on the artwork, as fractions of the card
-- (x, y = top-left corner; w, h = width and height).
-- If the player or text lands in the wrong spot, nudge these.
local LAYOUT = {
	badge = { x = 0.065, y = 0.05, w = 0.095, h = 0.062 },
	club = { x = 0.19, y = 0.055, w = 0.74, h = 0.06 },
	picture = { x = 0.045, y = 0.13, w = 0.91, h = 0.57 },
	rare = { x = 0.66, y = 0.145, w = 0.26, h = 0.055 },
	position = { x = 0.06, y = 0.733, w = 0.23, h = 0.046 },
	stars = { x = 0.33, y = 0.727, w = 0.6, h = 0.058 },
	name = { x = 0.07, y = 0.812, w = 0.86, h = 0.056 },
	stats = { x = 0.06, y = 0.9, w = 0.88, h = 0.04 },
}

------------------------------------------------------------
-- SERVICES AND DATA
------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
local localPlayer = Players.LocalPlayer

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

local ALL = Data.ALL
local remotes = ReplicatedStorage:WaitForChild("StickerRemotes")
local OpenPackRemote = remotes:WaitForChild("OpenPack")
local GetStateRemote = remotes:WaitForChild("GetState")
local StateChanged = remotes:WaitForChild("StateChanged")
local SetTeamRemote = remotes:WaitForChild("SetTeam")
local PlayMatchRemote = remotes:WaitForChild("PlayMatch")
local BuyPackRemote = remotes:WaitForChild("BuyPack")

------------------------------------------------------------
-- LOOKS: turn "dark skin, short black twists, beard" into colours
------------------------------------------------------------
local SKIN = {
	light = Color3.fromRGB(241, 204, 170),
	tan = Color3.fromRGB(214, 165, 120),
	brown = Color3.fromRGB(160, 105, 65),
	dark = Color3.fromRGB(105, 65, 40),
	standard = Color3.fromRGB(245, 205, 48), -- classic Roblox yellow
}
local HAIR = {
	blond = Color3.fromRGB(230, 195, 95),
	fair = Color3.fromRGB(215, 180, 110),
	ginger = Color3.fromRGB(190, 95, 40),
	lightbrown = Color3.fromRGB(150, 100, 60),
	brown = Color3.fromRGB(95, 60, 35),
	dark = Color3.fromRGB(40, 28, 20),
}

local function has(text, word)
	return string.find(text, word, 1, true) ~= nil
end

local function readLook(look)
	look = string.lower(look or "")
	local r = { skin = SKIN.standard, hair = HAIR.dark, style = "short", beard = nil, tall = false }

	if has(look, "light skin") then
		r.skin = SKIN.light
	elseif has(look, "tan skin") then
		r.skin = SKIN.tan
	elseif has(look, "brown skin") then
		r.skin = SKIN.brown
	elseif has(look, "dark skin") then
		r.skin = SKIN.dark
	end

	if has(look, "blond") then
		r.hair = HAIR.blond
	elseif has(look, "fair hair") then
		r.hair = HAIR.fair
	elseif has(look, "ginger") then
		r.hair = HAIR.ginger
	elseif has(look, "light brown") then
		r.hair = HAIR.lightbrown
	elseif has(look, "brown hair") then
		r.hair = HAIR.brown
	end

	if has(look, "shaved") then
		r.style = "shaved"
	elseif has(look, "bun") then
		r.style = "bun"
	elseif has(look, "long") or has(look, "longer") then
		r.style = "long"
	elseif has(look, "curly") or has(look, "twists") or has(look, "afro") then
		r.style = "curly"
	elseif has(look, "slicked") or has(look, "swept") then
		r.style = "slicked"
	end

	if has(look, "full beard") or has(look, ", beard") then
		r.beard = "full"
	elseif has(look, "light beard") or has(look, "stubble") then
		r.beard = "light"
	end

	r.tall = has(look, "tall") or has(look, "big lad")
	return r
end

------------------------------------------------------------
-- THE AVATAR: a blocky footballer built from parts
------------------------------------------------------------
local function buildAvatar(viewport, entry)
	local look = readLook(entry.player.look)
	local kit = entry.club.kit or Data.MY_KIT
	local shirt, trim, shorts = rgb(kit.shirt), rgb(kit.trim), rgb(kit.shorts)
	local isKeeper = entry.player.pos == "GK"
	if isKeeper then
		-- keepers wear a different colour
		shirt, trim = Color3.fromRGB(60, 200, 90), Color3.fromRGB(20, 20, 20)
	end

	local model = Instance.new("Model")
	model.Name = "Avatar"
	local function block(size, pos, color, transparency)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.CFrame = CFrame.new(pos)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Transparency = transparency or 0
		p.Parent = model
		return p
	end

	local black = Color3.fromRGB(20, 20, 20)
	local legH = look.tall and 1.15 or 1
	-- legs: boots, socks, shorts
	for _, x in ipairs({ -0.5, 0.5 }) do
		block(Vector3.new(1, 0.3, 1.15), Vector3.new(x, 0.15, -0.05), black)
		block(Vector3.new(1, 0.9 * legH, 1), Vector3.new(x, 0.3 + 0.45 * legH, 0), shirt)
	end
	local hip = 0.3 + 0.9 * legH
	block(Vector3.new(2, 0.8, 1), Vector3.new(0, hip + 0.4, 0), shorts)
	-- torso with kit pattern
	local chest = hip + 0.8
	block(Vector3.new(2, 2, 1), Vector3.new(0, chest + 1, 0), shirt)
	local f = -0.51 -- front face of torso
	if kit.pattern == "sash" or kit.pattern == "band" then
		block(Vector3.new(2.02, 0.4, 1.02), Vector3.new(0, chest + 1.2, 0), trim)
	elseif kit.pattern == "stripe" then
		block(Vector3.new(0.45, 2.02, 1.02), Vector3.new(0, chest + 1, 0), trim)
	elseif kit.pattern == "stripes" then
		for _, x in ipairs({ -0.6, 0, 0.6 }) do
			block(Vector3.new(0.3, 2.02, 1.02), Vector3.new(x, chest + 1, 0), trim)
		end
	elseif kit.pattern == "hoops" then
		for _, y in ipairs({ 0.4, 1.1, 1.8 }) do
			block(Vector3.new(2.02, 0.35, 1.02), Vector3.new(0, chest + y, 0), trim)
		end
	end
	block(Vector3.new(0.8, 0.12, 0.05), Vector3.new(0, chest + 1.94, f), trim) -- collar
	-- arms: sleeves then skin
	for _, x in ipairs({ -1.5, 1.5 }) do
		block(Vector3.new(1, 0.8, 1), Vector3.new(x, chest + 1.6, 0), shirt)
		block(Vector3.new(1, 1.2, 1), Vector3.new(x, chest + 0.6, 0), isKeeper and black or look.skin)
	end
	-- head and face
	local headY = chest + 2.6
	block(Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, headY, 0), look.skin)
	for _, x in ipairs({ -0.25, 0.25 }) do
		block(Vector3.new(0.16, 0.22, 0.05), Vector3.new(x, headY + 0.15, -0.61), black)
	end
	block(Vector3.new(0.4, 0.08, 0.05), Vector3.new(0, headY - 0.2, -0.61), black)
	-- hair
	local top = headY + 0.6
	if look.style == "curly" then
		block(Vector3.new(1.45, 0.6, 1.45), Vector3.new(0, top + 0.2, 0.05), look.hair)
		block(Vector3.new(1.45, 0.7, 0.2), Vector3.new(0, headY + 0.25, 0.68), look.hair)
	elseif look.style == "long" then
		block(Vector3.new(1.3, 0.3, 1.3), Vector3.new(0, top + 0.1, 0), look.hair)
		block(Vector3.new(1.3, 1.3, 0.2), Vector3.new(0, headY - 0.05, 0.68), look.hair)
		for _, x in ipairs({ -0.66, 0.66 }) do
			block(Vector3.new(0.12, 0.9, 1.2), Vector3.new(x, headY + 0.1, 0.05), look.hair)
		end
	elseif look.style == "bun" then
		block(Vector3.new(1.28, 0.28, 1.28), Vector3.new(0, top + 0.08, 0), look.hair)
		block(Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, top + 0.25, 0.55), look.hair)
	elseif look.style == "slicked" then
		block(Vector3.new(1.28, 0.4, 1.3), Vector3.new(0, top + 0.12, 0.03), look.hair)
	elseif look.style == "short" then
		block(Vector3.new(1.26, 0.22, 1.26), Vector3.new(0, top + 0.06, 0), look.hair)
		block(Vector3.new(1.26, 0.18, 0.08), Vector3.new(0, top - 0.12, -0.62), look.hair)
	end
	-- beard
	if look.beard then
		local t = (look.beard == "light") and 0.45 or 0
		block(Vector3.new(1.22, 0.32, 0.06), Vector3.new(0, headY - 0.42, -0.62), look.hair, t)
		for _, x in ipairs({ -0.62, 0.62 }) do
			block(Vector3.new(0.06, 0.55, 0.6), Vector3.new(x, headY - 0.3, -0.3), look.hair, t)
		end
	end

	model.Parent = viewport
	local cam = Instance.new("Camera")
	cam.FieldOfView = 50
	local midY = (headY + 0.6) / 2
	cam.CFrame = CFrame.lookAt(Vector3.new(2.6, midY + 0.8, -6.8), Vector3.new(0, midY, 0))
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Ambient = Color3.fromRGB(190, 190, 190)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -1, 1)
end

------------------------------------------------------------
-- THE CARD
------------------------------------------------------------
local shinyGradients = {}

local function label(parent, text, size, pos, color, font)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = size
	t.Position = pos
	t.Text = text
	t.TextScaled = true
	t.Font = font or Enum.Font.GothamBlack
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.Parent = parent
	return t
end

local function outline(textLabel, color)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Color = color or Color3.fromRGB(15, 25, 60)
	s.Thickness = 1.5
	s.Parent = textLabel
end

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

local POSITION_NAMES = { GK = "GK", DEF = "DEF", MID = "MID", FWD = "ST" }

local function makeBuiltCard(entry, shiny, size)
	local p = entry.player
	local kit = entry.club.kit or Data.MY_KIT
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = size or UDim2.fromScale(1, 1)
	card.BackgroundColor3 = shiny and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 170, 180)
	corner(card, 14)

	local border = Instance.new("UIStroke")
	border.Thickness = 4
	border.Color = shiny and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 214, 0)
	border.Parent = card
	if shiny then
		-- rainbow border and background that spin
		for _, target in ipairs({ border, card }) do
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 200)),
				ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 230, 80)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 255, 160)),
				ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 180, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 120, 255)),
			})
			g.Parent = target
			table.insert(shinyGradients, g)
		end
	end

	-- inner picture: sky to grass
	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -14)
	inner.Position = UDim2.fromOffset(7, 7)
	inner.BackgroundColor3 = Color3.new(1, 1, 1)
	inner.ClipsDescendants = true
	inner.Parent = card
	corner(inner, 10)
	local sky = Instance.new("UIGradient")
	sky.Rotation = 90
	sky.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 150, 240)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(150, 205, 255)),
		ColorSequenceKeypoint.new(0.56, Color3.fromRGB(60, 170, 60)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 120, 40)),
	})
	sky.Parent = inner

	-- club bar along the top with a badge in the kit colours
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 0.15)
	bar.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
	bar.Parent = inner
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromScale(0.16, 0.8)
	badge.Position = UDim2.fromScale(0.03, 0.1)
	badge.BackgroundColor3 = rgb(kit.shirt)
	badge.Parent = bar
	corner(badge, 6)
	local badgeRing = Instance.new("UIStroke")
	badgeRing.Color = rgb(kit.trim)
	badgeRing.Thickness = 2
	badgeRing.Parent = badge
	local clubName = label(bar, string.upper(entry.club.name), UDim2.fromScale(0.76, 0.8), UDim2.fromScale(0.22, 0.1))
	clubName.TextXAlignment = Enum.TextXAlignment.Left

	if shiny then
		local rare = label(inner, "RARE", UDim2.fromScale(0.3, 0.08), UDim2.fromScale(0.67, 0.17), Color3.fromRGB(255, 220, 60))
		rare.BackgroundTransparency = 0
		rare.BackgroundColor3 = Color3.fromRGB(80, 30, 120)
		corner(rare, 6)
	end

	-- the player
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 0.56)
	view.Position = UDim2.fromScale(0, 0.15)
	view.Parent = inner
	buildAvatar(view, entry)

	-- position pill and stars
	local pill = label(inner, POSITION_NAMES[p.pos] or p.pos, UDim2.fromScale(0.22, 0.08), UDim2.fromScale(0.04, 0.715))
	pill.BackgroundTransparency = 0
	pill.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
	corner(pill, 8)
	local stars = label(inner, string.rep("★", entry.stars), UDim2.fromScale(0.68, 0.08), UDim2.fromScale(0.29, 0.715), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Left
	outline(stars)

	-- name banner
	local banner = Instance.new("Frame")
	banner.Size = UDim2.fromScale(0.94, 0.11)
	banner.Position = UDim2.fromScale(0.03, 0.8)
	banner.BackgroundColor3 = Color3.fromRGB(255, 214, 0)
	banner.Parent = inner
	corner(banner, 6)
	label(banner, string.upper(p.name), UDim2.new(1, -8, 0.9, 0), UDim2.new(0, 4, 0.05, 0), Color3.fromRGB(15, 25, 60))

	-- stats
	local statText
	if p.pos == "GK" then
		statText = string.format("SAVING %d", p.ovr)
	else
		statText = string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)
	end
	local statLabel = label(inner, statText, UDim2.fromScale(0.94, 0.07), UDim2.fromScale(0.03, 0.92), Color3.new(1, 1, 1), Enum.Font.GothamBold)
	outline(statLabel)

	return card
end

-- Card drawn on top of uploaded artwork
local shineGradients = {}

local function slot(parent, name)
	local l = LAYOUT[name]
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(l.w, l.h)
	f.Position = UDim2.fromScale(l.x, l.y)
	f.Parent = parent
	return f
end

local function makeImageCard(entry, shiny, size)
	local p = entry.player
	local kit = entry.club.kit or Data.MY_KIT
	local card = Instance.new("ImageLabel")
	card.Name = "Card"
	card.Size = size or UDim2.fromScale(1, 1)
	card.BackgroundTransparency = 1
	card.Image = shiny and RARE_IMAGE ~= "" and RARE_IMAGE or CARD_IMAGE
	card.ScaleType = Enum.ScaleType.Stretch

	local badge = slot(card, "badge")
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = rgb(kit.shirt)
	corner(badge, 6)
	local ring = Instance.new("UIStroke")
	ring.Color = rgb(kit.trim)
	ring.Thickness = 2
	ring.Parent = badge

	local clubName = label(slot(card, "club"), string.upper(entry.club.name), UDim2.fromScale(1, 1), UDim2.new())
	clubName.TextXAlignment = Enum.TextXAlignment.Left
	outline(clubName)

	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Parent = slot(card, "picture")
	buildAvatar(view, entry)

	label(slot(card, "position"), POSITION_NAMES[p.pos] or p.pos, UDim2.fromScale(1, 1), UDim2.new())
	local stars = label(slot(card, "stars"), string.rep("★", entry.stars), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Left
	outline(stars)
	label(slot(card, "name"), string.upper(p.name), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(15, 25, 60))

	local statText = p.pos == "GK" and string.format("SAVING %d", p.ovr)
		or string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)
	local statLabel = label(slot(card, "stats"), statText, UDim2.fromScale(1, 1), UDim2.new(), Color3.new(1, 1, 1), Enum.Font.GothamBold)
	outline(statLabel)

	if shiny then
		local rare = label(slot(card, "rare"), "RARE", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 220, 60))
		rare.BackgroundTransparency = 0
		rare.BackgroundColor3 = Color3.fromRGB(80, 30, 120)
		corner(rare, 6)
		-- a sweep of light across the card
		local shine = Instance.new("Frame")
		shine.Size = UDim2.fromScale(1, 1)
		shine.BackgroundColor3 = Color3.new(1, 1, 1)
		shine.BackgroundTransparency = 0.55
		shine.Parent = card
		corner(shine, 14)
		local g = Instance.new("UIGradient")
		g.Rotation = 30
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = shine
		table.insert(shineGradients, g)
	end
	return card
end

local function makeCard(entry, shiny, size)
	if CARD_IMAGE ~= "" then
		return makeImageCard(entry, shiny, size)
	end
	return makeBuiltCard(entry, shiny, size)
end

-- spin the rainbows and sweep the shine
RunService.RenderStepped:Connect(function()
	local sweep = ((os.clock() * 0.6) % 2) - 1
	for i = #shineGradients, 1, -1 do
		local g = shineGradients[i]
		if g.Parent == nil then
			table.remove(shineGradients, i)
		else
			g.Offset = Vector2.new(sweep * 1.5, 0)
		end
	end
	local angle = (os.clock() * 90) % 360
	for i = #shinyGradients, 1, -1 do
		local g = shinyGradients[i]
		if g.Parent == nil then
			table.remove(shinyGradients, i)
		else
			g.Rotation = angle
		end
	end
end)

------------------------------------------------------------
-- SCREENS
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "StickerBook"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = localPlayer:WaitForChild("PlayerGui")

-- Pack and sticker book screens go on their own layer that covers the
-- whole screen, right up under Roblox's own buttons at the top
local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "StickerScreens"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.DisplayOrder = 10
overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlayGui.Parent = gui.Parent
local TOP = 70 -- keep titles clear of Roblox's buttons at the top

local function button(parent, text, size, pos, color)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = color
	b.Text = text
	b.TextScaled = true
	b.Font = Enum.Font.GothamBlack
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 10)
	outline(b)
	return b
end

-- Top bar
local HUD_WIDTH = 900
local hud = Instance.new("Frame")
hud.Size = UDim2.fromOffset(HUD_WIDTH, 60)
hud.Position = UDim2.new(0.5, -HUD_WIDTH / 2, 0, 10)
hud.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
hud.BackgroundTransparency = 0.15
hud.Parent = gui
corner(hud, 12)
local hudFit = Instance.new("UIScale")
hudFit.Scale = math.min(1, (workspace.CurrentCamera.ViewportSize.X - 20) / HUD_WIDTH)
hudFit.Parent = hud
local function hudButton(text, x, color)
	return button(hud, text, UDim2.fromOffset(128, 44), UDim2.fromOffset(x, 8), color)
end
local openBtn = hudButton("OPEN PACK", 8, Color3.fromRGB(255, 170, 0))
local bookBtn = hudButton("MY STICKERS", 144, Color3.fromRGB(0, 170, 180))
local teamBtn = hudButton("MY TEAM", 280, Color3.fromRGB(60, 120, 230))
local matchBtn = hudButton("PLAY MATCH", 416, Color3.fromRGB(40, 170, 70))
local buyBtn = hudButton("BUY PACK", 552, Color3.fromRGB(200, 80, 200))
local info = label(hud, "", UDim2.fromOffset(204, 44), UDim2.fromOffset(688, 8), Color3.new(1, 1, 1), Enum.Font.GothamBold)

-- Full-screen overlay used for packs and the book
local function overlay()
	local o = Instance.new("Frame")
	o.Size = UDim2.fromScale(1, 1)
	o.BackgroundColor3 = Color3.fromRGB(10, 15, 35)
	o.BackgroundTransparency = 0.1
	o.ZIndex = 10
	o.Parent = overlayGui
	hud.Visible = false
	return o
end

------------------------------------------------------------
-- STATE
------------------------------------------------------------
-- All of this comes from the server
local packs = 0
local secondsToNext = 0
local collection = {} -- key -> { count = n, shiny = n }
local saving = true
local coins = 0
local packPrice = 100
local record = { played = 0, won = 0, drawn = 0, lost = 0 }
local team = nil -- { formation = "4-4-2", slots = { 11 sticker keys } }
local busy = false

local function collectedCount()
	local n = 0
	for _ in pairs(collection) do
		n += 1
	end
	return n
end

local function refreshHud()
	local left = math.max(0, secondsToNext)
	info.Text = string.format("Packs: %d   Coins: %d\nFree pack in %d:%02d%s", packs, coins, math.floor(left / 60), math.floor(left % 60), saving and "" or "\n(not saving!)")
	openBtn.BackgroundColor3 = packs > 0 and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(110, 110, 110)
	buyBtn.Text = string.format("BUY PACK\n%d coins", packPrice)
	buyBtn.BackgroundColor3 = coins >= packPrice and Color3.fromRGB(200, 80, 200) or Color3.fromRGB(110, 110, 110)
end

------------------------------------------------------------
-- OPENING A PACK
------------------------------------------------------------
local function applyState(state)
	if not state then
		return
	end
	packs = state.packs
	secondsToNext = state.secondsToNext
	collection = state.collection
	saving = state.saving
	coins = state.coins or coins
	packPrice = state.packPrice or packPrice
	record = state.record or record
	team = state.team or team
	refreshHud()
end

local function openPack()
	if busy or packs <= 0 then
		return
	end
	busy = true
	local ok, result = pcall(function()
		return OpenPackRemote:InvokeServer()
	end)
	if not ok or not result then
		busy = false
		return
	end
	applyState(result.state)
	local cardCount = #result.cards

	local o = overlay()
	local title = label(o, "PACK OPENED!", UDim2.new(1, 0, 0, 50), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0))
	outline(title)

	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 290)
	row.Position = UDim2.new(0, 0, 0.5, -145)
	row.Parent = o
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 14)
	layout.Parent = row
	-- shrink to fit small screens
	local camera = workspace.CurrentCamera
	local fit = Instance.new("UIScale")
	fit.Scale = math.min(1, (camera.ViewportSize.X - 40) / (cardCount * 194))
	fit.Parent = row

	for i, pulled in ipairs(result.cards) do
		local entry = Data.BY_KEY[pulled.key]
		local shiny = pulled.shiny
		local isNew = pulled.isNew

		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(180, 260)
		holder.LayoutOrder = i
		holder.Parent = row
		local card = makeCard(entry, shiny)
		card.Parent = holder
		local pop = Instance.new("UIScale")
		pop.Scale = 0
		pop.Parent = holder
		if isNew then
			local tag = label(holder, "NEW!", UDim2.fromOffset(70, 26), UDim2.new(0.5, -35, 1, 4), Color3.fromRGB(90, 255, 140))
			outline(tag)
		end
		TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		task.wait(REVEAL_DELAY)
	end

	local done = button(o, "DONE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -90), Color3.fromRGB(0, 170, 180))
	done.MouseButton1Click:Connect(function()
		o:Destroy()
		hud.Visible = true
		busy = false
	end)
end

------------------------------------------------------------
-- THE STICKER BOOK
------------------------------------------------------------
local function openBook()
	if busy then
		return
	end
	busy = true
	local o = overlay()
	local title = label(o, string.format("MY STICKERS  %d / %d", collectedCount(), #ALL), UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0))
	outline(title)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -40, 1, -(TOP + 140))
	scroll.Position = UDim2.fromOffset(20, TOP + 54)
	scroll.BackgroundTransparency = 1
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 10
	scroll.Parent = o
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(144, 208)
	grid.CellPadding = UDim2.fromOffset(12, 30)
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local order = 0
	for _, entry in ipairs(ALL) do
		local rec = collection[entry.key]
		if rec then
			order += 1
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = order
			holder.Parent = scroll
			local card = makeCard(entry, rec.shiny > 0)
			card.Parent = holder
			if rec.count > 1 then
				local dup = label(holder, "x" .. rec.count, UDim2.fromOffset(60, 24), UDim2.new(0.5, -30, 1, 2), Color3.new(1, 1, 1))
				outline(dup)
			end
		end
	end
	if order == 0 then
		label(scroll, "No stickers yet. Open a pack!", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 40))
	end

	local close = button(o, "CLOSE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -70), Color3.fromRGB(0, 170, 180))
	close.MouseButton1Click:Connect(function()
		o:Destroy()
		hud.Visible = true
		busy = false
	end)
end

------------------------------------------------------------
-- SHARED BITS FOR THE NEW SCREENS
------------------------------------------------------------
local function closeOverlay(o)
	o:Destroy()
	hud.Visible = true
	busy = false
end

local function scrollList(parent, size, pos)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = size
	scroll.Position = pos
	scroll.BackgroundTransparency = 1
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 10
	scroll.Parent = parent
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = scroll
	return scroll
end

local function row(parent, text, order, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -20, 0, 40)
	b.BackgroundColor3 = color or Color3.fromRGB(30, 45, 95)
	b.Text = text
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.LayoutOrder = order
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 8)
	return b
end

local function starText(n)
	return string.rep("★", n) .. string.rep("☆", 5 - n)
end

local function ownedEntries()
	local list = {}
	for _, e in ipairs(Data.STARTERS) do
		table.insert(list, e)
	end
	for _, e in ipairs(ALL) do
		local rec = collection[e.key]
		if rec and rec.count > 0 then
			table.insert(list, e)
		end
	end
	return list
end

local function setTeam(formation, slots)
	local ok, state = pcall(function()
		return SetTeamRemote:InvokeServer(formation, slots)
	end)
	if ok and state then
		applyState(state)
		return true
	end
	return false
end

------------------------------------------------------------
-- MY TEAM: formation and who plays where
------------------------------------------------------------
local LINE_NAMES = { GK = "GK", DEF = "DEF", MID = "MID", FWD = "ST" }

local function openTeam()
	if busy or not team then
		return
	end
	busy = true
	local o = overlay()
	outline(label(o, "MY TEAM", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0)))

	local formLabel = label(o, "", UDim2.fromOffset(200, 40), UDim2.new(0.5, -100, 0, TOP + 50), Color3.new(1, 1, 1))
	outline(formLabel)
	local prevBtn = button(o, "<", UDim2.fromOffset(50, 40), UDim2.new(0.5, -160, 0, TOP + 50), Color3.fromRGB(60, 120, 230))
	local nextBtn = button(o, ">", UDim2.fromOffset(50, 40), UDim2.new(0.5, 110, 0, TOP + 50), Color3.fromRGB(60, 120, 230))
	local autoBtn = button(o, "AUTO PICK", UDim2.fromOffset(150, 40), UDim2.new(0.5, 180, 0, TOP + 50), Color3.fromRGB(255, 170, 0))
	local recordLabel = label(o, "", UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, TOP + 96), Color3.fromRGB(200, 220, 255), Enum.Font.GothamBold)

	local listArea = Instance.new("Frame")
	listArea.BackgroundTransparency = 1
	listArea.Size = UDim2.new(0, 640, 1, -(TOP + 210))
	listArea.Position = UDim2.new(0.5, -320, 0, TOP + 130)
	listArea.Parent = o
	local content -- rebuilt every time the team changes

	local render, openPicker
	render = function()
		if content then
			content:Destroy()
		end
		content = scrollList(listArea, UDim2.fromScale(1, 1), UDim2.new())
		formLabel.Text = team.formation
		recordLabel.Text = string.format("Played %d   Won %d   Drawn %d   Lost %d", record.played, record.won, record.drawn, record.lost)
		local shape = Data.parseFormation(team.formation)
		for i, key in ipairs(team.slots) do
			local line = Data.lineFor(shape, i)
			local e = Data.BY_KEY[key]
			local p = e.player
			local stats = p.pos == "GK" and string.format("SAVING %d", p.ovr) or string.format("ATT %d  DEF %d  PAS %d", p.att, p.def, p.pas)
			local wrong = p.pos ~= line
			local b = row(content, string.format("  %s   %s  (%s)   %s%s", LINE_NAMES[line], p.name, e.club.name, stats,
				wrong and ("   OUT OF POSITION (" .. LINE_NAMES[p.pos] .. ")") or ""), i, wrong and Color3.fromRGB(140, 50, 50) or nil)
			b.MouseButton1Click:Connect(function()
				openPicker(i, line)
			end)
		end
	end

	-- Choose who plays in slot i
	openPicker = function(i, line)
		if content then
			content:Destroy()
		end
		content = scrollList(listArea, UDim2.fromScale(1, 1), UDim2.new())
		local cancel = row(content, "  < BACK TO TEAM", 0, Color3.fromRGB(90, 90, 90))
		cancel.MouseButton1Click:Connect(render)
		local choices = ownedEntries()
		table.sort(choices, function(a, b)
			local aFits, bFits = a.player.pos == line, b.player.pos == line
			if aFits ~= bFits then
				return aFits
			end
			return a.player.ovr > b.player.ovr
		end)
		for n, e in ipairs(choices) do
			local inTeamAt
			for j, key in ipairs(team.slots) do
				if key == e.key then
					inTeamAt = j
				end
			end
			local p = e.player
			local b = row(content, string.format("  %s  %s  (%s)  %s %d%s", starText(e.stars), p.name, e.club.name, LINE_NAMES[p.pos], p.ovr,
				inTeamAt and "   [in team]" or ""), n, p.pos == line and Color3.fromRGB(30, 95, 60) or nil)
			b.MouseButton1Click:Connect(function()
				local slots = {}
				for j = 1, 11 do
					slots[j] = team.slots[j]
				end
				if inTeamAt then
					slots[inTeamAt] = slots[i] -- swap places
				end
				slots[i] = e.key
				setTeam(team.formation, slots)
				render()
			end)
		end
	end

	local function shiftFormation(step)
		local idx = 1
		for k, f in ipairs(Data.FORMATIONS) do
			if f == team.formation then
				idx = k
			end
		end
		idx = (idx - 1 + step) % #Data.FORMATIONS + 1
		setTeam(Data.FORMATIONS[idx], nil)
		render()
	end
	prevBtn.MouseButton1Click:Connect(function()
		shiftFormation(-1)
	end)
	nextBtn.MouseButton1Click:Connect(function()
		shiftFormation(1)
	end)
	autoBtn.MouseButton1Click:Connect(function()
		setTeam(team.formation, nil)
		render()
	end)

	render()
	local close = button(o, "CLOSE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -70), Color3.fromRGB(0, 170, 180))
	close.MouseButton1Click:Connect(function()
		closeOverlay(o)
	end)
end

------------------------------------------------------------
-- PLAY A MATCH: pick an opponent, then watch the commentary
------------------------------------------------------------
local function clubRating(club)
	local total = 0
	for _, p in ipairs(club.squad) do
		total += p.ovr
	end
	return total / #club.squad
end

local function watchMatch(result)
	local o = overlay()
	outline(label(o, string.format("%s  v  %s", string.upper(result.home), string.upper(result.away)), UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0)))
	local feed = scrollList(o, UDim2.new(0, 760, 1, -(TOP + 200)), UDim2.new(0.5, -380, 0, TOP + 56))
	local skip = false
	local skipBtn = button(o, "SKIP", UDim2.fromOffset(160, 44), UDim2.new(0.5, -80, 1, -130), Color3.fromRGB(90, 90, 90))
	skipBtn.MouseButton1Click:Connect(function()
		skip = true
	end)
	local n = 0
	local function line(text, color)
		n += 1
		local t = label(feed, text, UDim2.new(1, -20, 0, 30), UDim2.new(), color or Color3.new(1, 1, 1), Enum.Font.GothamBold)
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.LayoutOrder = n
		if not skip then
			task.wait(MATCH_LINE_DELAY)
		end
	end
	for _, note in ipairs(result.notes) do
		line("TACTICS: " .. note, Color3.fromRGB(150, 200, 255))
	end
	line("KICK OFF!", Color3.fromRGB(255, 214, 0))
	for _, ev in ipairs(result.events) do
		local isGoal = string.find(ev.text, "GOAL", 1, true) ~= nil
		line(string.format("%d'  %s", ev.minute, ev.text), isGoal and Color3.fromRGB(90, 255, 140) or nil)
	end
	skipBtn:Destroy()
	local verdict = result.homeGoals > result.awayGoals and "YOU WON!" or (result.homeGoals == result.awayGoals and "A DRAW" or "YOU LOST")
	local final = label(o, string.format("FULL TIME %d - %d   %s   +%d coins", result.homeGoals, result.awayGoals, verdict, result.coinsEarned), UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 1, -140), Color3.fromRGB(255, 214, 0))
	outline(final)
	applyState(result.state)
	hud.Visible = false
	local done = button(o, "DONE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -80), Color3.fromRGB(0, 170, 180))
	done.MouseButton1Click:Connect(function()
		closeOverlay(o)
	end)
end

local function openMatch()
	if busy then
		return
	end
	busy = true
	local o = overlay()
	outline(label(o, "PICK AN OPPONENT", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0)))
	local message = label(o, "Wee local clubs at the top, the giants at the bottom", UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, TOP + 46), Color3.fromRGB(200, 220, 255), Enum.Font.GothamBold)
	local list = scrollList(o, UDim2.new(0, 640, 1, -(TOP + 170)), UDim2.new(0.5, -320, 0, TOP + 84))
	local clubs = {}
	for _, c in ipairs(Data.CLUBS) do
		table.insert(clubs, { club = c, rating = clubRating(c) })
	end
	table.sort(clubs, function(a, b)
		return a.rating < b.rating
	end)
	local starting = false
	for n, c in ipairs(clubs) do
		local b = row(list, string.format("  %s   %s   (%s)", starText(Data.starsFor(math.floor(c.rating + 0.5))), c.club.name, c.club.formation), n)
		b.MouseButton1Click:Connect(function()
			if starting then
				return
			end
			starting = true
			local ok, result = pcall(function()
				return PlayMatchRemote:InvokeServer(c.club.name)
			end)
			starting = false
			if not ok or not result then
				message.Text = "Couldn't start the match. Try again."
			elseif result.tooSoon then
				message.Text = string.format("Your lads need a breather! Next match in %d seconds.", result.tooSoon)
			else
				o:Destroy()
				watchMatch(result)
			end
		end)
	end
	local close = button(o, "CLOSE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -70), Color3.fromRGB(0, 170, 180))
	close.MouseButton1Click:Connect(function()
		closeOverlay(o)
	end)
end

local function buyPack()
	if busy then
		return
	end -- the server checks you can afford it
	local ok, state = pcall(function()
		return BuyPackRemote:InvokeServer()
	end)
	if ok and state then
		applyState(state)
	end
end

openBtn.MouseButton1Click:Connect(function()
	task.spawn(openPack)
end)
bookBtn.MouseButton1Click:Connect(openBook)
teamBtn.MouseButton1Click:Connect(openTeam)
matchBtn.MouseButton1Click:Connect(function()
	task.spawn(openMatch)
end)
buyBtn.MouseButton1Click:Connect(buyPack)

------------------------------------------------------------
-- STARTING UP: get your saved stickers from the server
------------------------------------------------------------
StateChanged.OnClientEvent:Connect(applyState)
refreshHud()
task.spawn(function()
	-- the server may still be loading your save, so keep asking
	local state
	repeat
		local ok, result = pcall(function()
			return GetStateRemote:InvokeServer()
		end)
		state = ok and result or nil
		if not state then
			task.wait(1)
		end
	until state
	applyState(state)
end)

-- count down to the next free pack between server updates
task.spawn(function()
	while true do
		task.wait(1)
		secondsToNext -= 1
		refreshHud()
	end
end)
