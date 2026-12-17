-- Football Sticker Game: the game screens (Championship Manager style),
-- sticker cards and packs
-- This is a LocalScript. It goes in StarterPlayer > StarterPlayerScripts.
-- It needs the FootballData module in ReplicatedStorage and the
-- StickerServer script in ServerScriptService (packs and saving
-- happen on the server, so nobody can cheat and nothing gets lost).

------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------
-- (Packs, odds and the free-pack timer are set in StickerServer.)
local REVEAL_DELAY = 0.45         -- seconds between cards flipping in

-- CARD ARTWORK: upload the blank card frames (Window > Asset Manager >
-- Import), right-click each one > Copy Asset ID, and paste the
-- number in below, e.g. "rbxassetid://1234567890".
-- Leave them as "" to use the plain built-in card instead.
local CARD_IMAGE = "rbxassetid://89851033322656"
local RARE_IMAGE = "rbxassetid://138945496974211"

-- OTHER ARTWORK (assets/ui), set the same way. Leave as "" to go without.
local LOGO_IMAGE = "rbxassetid://74708995998614"       -- FCG League logo, under the menu
local PACK_IMAGE = "rbxassetid://88094457496130"       -- sticker pack, on the PACKS screen
local BOOK_IMAGE = "rbxassetid://108974985117711"       -- sticker book, on the STICKER BOOK screen
local CARD_BACK_IMAGE = "rbxassetid://109347148470237"  -- back of a card, before it flips over

-- TEAM LOGOS: the four crest sheets (CRESTS_A, B, C and D), uploaded whole.
-- A club keeps its plain kit-colour badge until its sheet is filled in.
local CREST_SHEETS = {
	"rbxassetid://123104366844157", -- CRESTS_A
	"rbxassetid://99920539147708", -- CRESTS_B
	"rbxassetid://128702642559409", -- CRESTS_C
	"rbxassetid://94970912839835", -- CRESTS_D
}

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
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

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
local BuyUpgradeRemote = remotes:WaitForChild("BuyUpgrade")
local OpenManagerEvent = remotes:WaitForChild("OpenManager")
local ChallengeResultEvent = remotes:WaitForChild("ChallengeResult")
local NoticeEvent = remotes:WaitForChild("Notice")

------------------------------------------------------------
-- THE PLAYERS ON THE CARDS: built by the CardPlayer module
------------------------------------------------------------
local CardPlayer = require(ReplicatedStorage:WaitForChild("CardPlayer"))

-- The sticker book can hold hundreds of cards, so it sets this to a list and
-- builds each player only when their card scrolls into view.
local avatarQueue = nil
local function buildAvatar(viewport, entry)
	if avatarQueue then
		table.insert(avatarQueue, { view = viewport, entry = entry })
	else
		CardPlayer.mount(viewport, entry)
	end
end

local function buildAsSeen(scroll, waiting)
	task.spawn(function()
		task.wait() -- let the grid lay itself out first
		while scroll.Parent and #waiting > 0 do
			local top = scroll.AbsolutePosition.Y - 250
			local bottom = top + scroll.AbsoluteSize.Y + 500
			local built, i = 0, 1
			while i <= #waiting and built < 4 do
				local view = waiting[i].view
				local y = view.AbsolutePosition.Y
				if y + view.AbsoluteSize.Y > top and y < bottom then
					CardPlayer.mount(view, waiting[i].entry)
					table.remove(waiting, i)
					built += 1
				else
					i += 1
				end
			end
			task.wait(built == 0 and 0.1 or 0)
		end
	end)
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

-- Which logo is whose: the order they sit on the sheets, left to right and
-- top to bottom, 16 to a sheet. New clubs go on the end.
local CREST_ORDER = {
	"Not So Real Madrid", "Barcelonely", "Manchester Untied", "Liverpuddle",
	"Arsenull", "Chelsea Buns", "Spurz", "Bayern Munchies",
	"Paris Saint-Germaine", "Juventusk", "Ajacks", "Celtick",
	"Rangerz", "Manchester Kitty", "Newcastle Unitea", "Aston Vanilla",
	"Athletic-ish Madrid", "Inter Milamb", "AC Milan-Ese", "Nappoli",
	"Borussia Dortmunch", "Benficka", "Linfeeld", "Glentoe-Ran",
	"Crustaders", "Cliftonvillains", "FC Portly", "Sporting Lisbonk",
	"Bayer Leverkookin", "RB Leapzig", "Olympique Marshmallow", "AS Monocle",
	"AS Romer", "Atalantis", "PSV Eindhoovering", "Feyenoodle",
	"Galatasorry", "Fenerbatchy", "Villa-Real-Ish", "Real Bettis",
	"Brighton & Hove Albino", "Crystal Pal-Ace", "Nottingham Forgot", "Evertoffee",
	"Bournemouse", "Larne-ing Curve", "Coleraine-Coat", "Ballymeanies",
	"Portadoon", "Glenavoid", "Dungannon Swiftlets",
}
local CREST_SIZE = 256 -- each logo's square on the sheet, in pixels
local CREST_NUMBER = {}
for i, name in ipairs(CREST_ORDER) do
	CREST_NUMBER[name] = i
end
-- Dark logos that would vanish on the navy get a white backing
local CREST_ON_WHITE = { ["Spurz"] = true, ["Juventusk"] = true }

-- Put a club's logo over a badge, hiding the plain badge underneath.
-- Does nothing if that club's sheet isn't uploaded yet.
local function addCrest(badge, ring, clubName)
	local n = CREST_NUMBER[clubName]
	local sheet = n and CREST_SHEETS[math.floor((n - 1) / 16) + 1] or ""
	if not sheet or sheet == "" then
		return false
	end
	local cell = (n - 1) % 16
	local onWhite = CREST_ON_WHITE[clubName] == true
	badge.BackgroundColor3 = Color3.new(1, 1, 1)
	badge.BackgroundTransparency = onWhite and 0 or 1
	ring.Enabled = false
	local i = Instance.new("ImageLabel")
	i.Name = "Crest"
	i.BackgroundTransparency = 1
	i.Size = UDim2.fromScale(1, 1)
	i.Image = sheet
	i.ImageRectOffset = Vector2.new(cell % 4, math.floor(cell / 4)) * CREST_SIZE
	i.ImageRectSize = Vector2.new(CREST_SIZE, CREST_SIZE)
	i.ScaleType = Enum.ScaleType.Fit
	i.Parent = badge
	return true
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
	addCrest(badge, badgeRing, entry.club.name)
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
	if addCrest(badge, ring, entry.club.name) then
		-- logos have more detail than a plain badge, so give them more room
		badge.Size = UDim2.fromScale(0.13, 0.09)
		badge.Position = UDim2.fromScale(0.0475, 0.036)
	end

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
-- THE GAME SCREENS: Championship Manager style.
-- A manager window over the 3D world: a header, a menu down the
-- side, and screens. Close it to walk about, open it with MANAGER.
------------------------------------------------------------
local THEME = {
	bg = Color3.fromRGB(16, 22, 36),
	panel = Color3.fromRGB(28, 36, 56),
	panel2 = Color3.fromRGB(38, 48, 74),
	rowA = Color3.fromRGB(30, 38, 60),
	rowB = Color3.fromRGB(24, 31, 50),
	header = Color3.fromRGB(12, 44, 100),
	accent = Color3.fromRGB(255, 204, 0),
	text = Color3.fromRGB(232, 236, 245),
	dim = Color3.fromRGB(150, 160, 185),
	good = Color3.fromRGB(80, 200, 110),
	bad = Color3.fromRGB(220, 80, 80),
	draw = Color3.fromRGB(230, 170, 60),
	pitch = Color3.fromRGB(38, 118, 58),
	pitchLine = Color3.fromRGB(200, 235, 200),
}

local StarterGui = game:GetService("StarterGui")
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Dims the 3D world behind the manager window while it's open
local backdrop = Instance.new("ScreenGui")
backdrop.Name = "Backdrop"
backdrop.ResetOnSpawn = false
backdrop.IgnoreGuiInset = true
backdrop.DisplayOrder = 0
local bgFrame = Instance.new("Frame")
bgFrame.Size = UDim2.fromScale(1, 1)
bgFrame.BackgroundColor3 = Color3.new(0, 0, 0)
bgFrame.BackgroundTransparency = 0.45
bgFrame.BorderSizePixel = 0
bgFrame.Parent = backdrop
backdrop.Parent = playerGui

local gui = Instance.new("ScreenGui")
gui.Name = "StickerBook"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- On a computer or tablet everything is laid out on a 1280 x 660 board, scaled
-- to fit the screen. Shrunk onto a phone that's too small to read, so phones
-- get their own board: about 760 x 390, with bigger writing and buttons and
-- less on each screen. PHONE says which one is in use. relayout() picks it.
local DESK_W, DESK_H = 1280, 660
local PHONE_BELOW = 0.72 -- use the phone board if the big one would shrink below this
local PHONE = false
local APP_W, APP_H = DESK_W, DESK_H
local HEAD_H, SIDE_W = 60, 200
local CW, CH = APP_W - SIDE_W, APP_H - HEAD_H -- the size of the content area
local currentLayout = nil
playerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor -- phones sideways, like a telly

-- An invisible sheet over the part of the screen clear of notches and rounded corners
local safeGui = Instance.new("ScreenGui")
safeGui.Name = "SafeArea"
safeGui.ResetOnSpawn = false
safeGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
safeGui.DisplayOrder = -1
local safeArea = Instance.new("Frame")
safeArea.Size = UDim2.fromScale(1, 1)
safeArea.BackgroundTransparency = 1
safeArea.Parent = safeGui
safeGui.Parent = playerGui

local app = Instance.new("Frame")
app.Name = "App"
app.Size = UDim2.fromOffset(APP_W, APP_H)
app.AnchorPoint = Vector2.new(0.5, 0.5)
app.Position = UDim2.fromScale(0.5, 0.5)
app.BackgroundTransparency = 1
app.Parent = gui
local fit = Instance.new("UIScale")
fit.Parent = app

local function box(parent, x, y, w, h, color, name)
	local f = Instance.new("Frame")
	f.Name = name or "Box"
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color or THEME.panel
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

local function text(parent, s, x, y, w, h, size, color, font, align)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.Text = s
	t.TextSize = size or 16
	t.Font = font or Enum.Font.Gotham
	t.TextColor3 = color or THEME.text
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.TextWrapped = true
	t.Parent = parent
	return t
end

local function btn(parent, s, x, y, w, h, color, size, textColor)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundColor3 = color or THEME.panel2
	b.BorderSizePixel = 0
	b.Text = s
	b.TextSize = size or 16
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = textColor or THEME.text
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 4)
	return b
end

local function scroller(parent, x, y, w, h)
	local s = Instance.new("ScrollingFrame")
	s.Position = UDim2.fromOffset(x, y)
	s.Size = UDim2.fromOffset(w, h)
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new()
	s.ScrollBarThickness = 8
	s.Parent = parent
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = s
	return s
end

-- A piece of uploaded artwork, kept in proportion (nothing if it isn't set)
local function picture(parent, image, x, y, w, h, name)
	if image == "" then
		return nil
	end
	local i = Instance.new("ImageLabel")
	i.Name = name
	i.BackgroundTransparency = 1
	i.Position = UDim2.fromOffset(x, y)
	i.Size = UDim2.fromOffset(w, h)
	i.Image = image
	i.ScaleType = Enum.ScaleType.Fit
	i.Parent = parent
	return i
end

-- A club's logo, or its plain kit-colour badge if there isn't one yet
local function clubBadge(parent, club, x, y, size)
	local kit = club.kit or Data.MY_KIT
	local badge = box(parent, x, y, size, size, rgb(kit.shirt), "ClubBadge")
	corner(badge, 6)
	local ring = Instance.new("UIStroke")
	ring.Color = rgb(kit.trim)
	ring.Thickness = 2
	ring.Parent = badge
	addCrest(badge, ring, club.name)
	return badge
end

local function title(parent, s)
	if PHONE then
		return text(parent, s, 12, 4, CW - 24, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	end
	return text(parent, s, 24, 10, 900, 36, 26, THEME.accent, Enum.Font.GothamBlack)
end

local function starText(n)
	return string.rep("★", n) .. string.rep("☆", 5 - n)
end

local LINE_NAMES = { GK = "GK", DEF = "DEF", MID = "MID", FWD = "ST" }

------------------------------------------------------------
-- HEADER, MENU AND CONTENT AREA
------------------------------------------------------------
local header = box(app, 0, 0, APP_W, 60, THEME.header, "Header")
local clubLabel = text(header, string.upper(Data.MY_TEAM_NAME), 20, 0, 420, 60, 28, THEME.accent, Enum.Font.GothamBlack)
local statusLabel = text(header, "", 440, 0, 760, 60, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
local closeB = btn(header, "X", APP_W - 52, 10, 40, 40, THEME.bad, 20)
closeB.Name = "CloseManager"

local sidebar = box(app, 0, HEAD_H, SIDE_W, APP_H - HEAD_H, THEME.panel, "Menu")

-- The button that brings the manager window back when you're walking about
local openGui = Instance.new("ScreenGui")
openGui.Name = "ManagerButton"
openGui.ResetOnSpawn = false
openGui.DisplayOrder = 2
openGui.Parent = playerGui
local openB = Instance.new("TextButton")
openB.Name = "OpenManager"
openB.Size = UDim2.fromOffset(200, 54)
openB.AnchorPoint = Vector2.new(0.5, 1)
openB.Position = UDim2.new(0.5, 0, 1, -16)
openB.BackgroundColor3 = THEME.header
openB.Text = "MANAGER"
openB.TextSize = 22
openB.Font = Enum.Font.GothamBlack
openB.TextColor3 = THEME.accent
openB.Parent = openGui
corner(openB, 8)
local openStroke = Instance.new("UIStroke")
openStroke.Color = THEME.accent
openStroke.Thickness = 2
openStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- round the button, not the letters
openStroke.Parent = openB
local content = box(app, SIDE_W, HEAD_H, CW, CH, THEME.bg, "Content")
content.ClipsDescendants = true

-- All of this comes from the server
local packs = 0
local secondsToNext = 0
local collection = {} -- key -> { count = n, shiny = n }
local saving = true
local coins = 0
local packPrice = 100
local record = { played = 0, won = 0, drawn = 0, lost = 0 }
local team = nil -- { formation = "4-4-2", slots = { 11 sticker keys } }
local history = {}
local ground = { stands = 0, lights = 0, screen = 0, shop = 0 }
local upgrades = {}
local gateMoney = 0
local locked = false -- true while a pack or a match is playing out

local function collectedCount()
	local n = 0
	for _ in pairs(collection) do
		n += 1
	end
	return n
end

local function refreshHeader()
	local left = math.max(0, secondsToNext)
	if PHONE then
		statusLabel.Text = string.format("COINS %d   PACKS %d   NEXT %d:%02d%s", coins, packs, math.floor(left / 60), math.floor(left % 60),
			saving and "" or "   NOT SAVING!")
		return
	end
	statusLabel.Text = string.format("COINS  %d     PACKS  %d     FREE PACK IN  %d:%02d     P %d  W %d  D %d  L %d%s",
		coins, packs, math.floor(left / 60), math.floor(left % 60), record.played, record.won, record.drawn, record.lost,
		saving and "" or "     (NOT SAVING!)")
end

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
	history = state.history or history
	ground = state.ground or ground
	upgrades = state.upgrades or upgrades
	gateMoney = state.gateMoney or gateMoney
	if state.clubName then
		clubLabel.Text = string.upper(state.clubName)
	end
	refreshHeader()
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

local function inTeam(key)
	if not team then
		return nil
	end
	for i, k in ipairs(team.slots) do
		if k == key then
			return i
		end
	end
	return nil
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

local menuButtons = {}
local menuOrder = {}
local menuExtras = {} -- the logo and the line under the menu
local currentScreen = nil
local screens = {}

local function setWindowOpen(open)
	gui.Enabled = open
	backdrop.Enabled = open
	openGui.Enabled = not open
	-- no thumbstick or jump button behind the window on a phone
	GuiService.TouchControlsEnabled = not open
end

-- Work out the size of the board for this screen: is it a phone, how big
-- is the board, and how much is it scaled by?
local function measure()
	local vp = workspace.CurrentCamera.ViewportSize
	local desk = math.min((vp.X - 10) / DESK_W, (vp.Y - 70) / DESK_H)
	if desk >= PHONE_BELOW then
		return false, DESK_W, DESK_H, math.min(desk, 2)
	end
	local area = safeArea.AbsoluteSize
	local scale = math.clamp(math.min(area.X / 760, area.Y / 390), 0.3, 3)
	return true, math.floor(area.X / scale), math.floor(area.Y / scale), scale
end

-- The match gets the whole width, and so do opening packs on a phone
local function setWide(wide)
	sidebar.Visible = not wide
	closeB.Visible = not wide -- it does nothing during a match, and CONTINUE is the way out after
	local x = wide and 0 or SIDE_W
	CW, CH = APP_W - x, APP_H - HEAD_H
	content.Position = UDim2.fromOffset(x, HEAD_H)
	content.Size = UDim2.fromOffset(CW, CH)
end

-- Fit the board to the screen. Returns true if the current screen needs
-- drawing again because the layout changed.
local function relayout()
	local phone, w, h, scale = measure()
	local top = GuiService.TopbarInset
	local headH, headL, headR = 60, 20, w
	if phone then
		-- the header sits in the top bar, between Roblox's own buttons
		headH = math.max(44, math.ceil(GuiService:GetGuiInset().Y / scale))
		if top.Width > 0 then
			headL = math.max(10, math.ceil((top.Min.X - safeArea.AbsolutePosition.X) / scale) + 6)
			headR = math.min(w, math.floor((top.Max.X - safeArea.AbsolutePosition.X) / scale))
		end
	end
	local layout = table.concat({ tostring(phone), w, h, headH, headL, headR }, " ")
	if layout == currentLayout then
		fit.Scale = scale
		return false
	end
	if locked or currentScreen == "MATCH" or currentScreen == "OPENING" then
		-- don't pull a match or a pack out from under anyone: just make it fit
		local area = safeArea.AbsoluteSize
		fit.Scale = math.max(0.2, math.min(area.X / APP_W, area.Y / APP_H))
		return false
	end
	currentLayout = layout
	PHONE, APP_W, APP_H, HEAD_H = phone, w, h, headH
	SIDE_W = phone and 128 or 200
	fit.Scale = scale
	gui.ScreenInsets = phone and Enum.ScreenInsets.DeviceSafeInsets or Enum.ScreenInsets.CoreUISafeInsets
	app.Size = UDim2.fromOffset(w, h)

	header.Size = UDim2.fromOffset(w, headH)
	closeB.Size = UDim2.fromOffset(phone and 46 or 40, phone and 44 or 40)
	closeB.Position = UDim2.fromOffset(headR - (phone and 50 or 52), (headH - closeB.Size.Y.Offset) / 2)
	clubLabel.Position = UDim2.fromOffset(headL, 0)
	clubLabel.Size = UDim2.fromOffset(phone and 190 or 420, headH)
	clubLabel.TextSize = phone and 18 or 28
	local statusX = phone and headL + 196 or 440
	statusLabel.Position = UDim2.fromOffset(statusX, 0)
	statusLabel.Size = UDim2.fromOffset(phone and headR - 60 - statusX or 760, headH)
	refreshHeader()

	sidebar.Position = UDim2.fromOffset(0, headH)
	sidebar.Size = UDim2.fromOffset(SIDE_W, h - headH)
	local step = phone and (h - headH - 8) / #menuOrder or 56
	for i, b in ipairs(menuOrder) do
		b.Position = UDim2.fromOffset(phone and 6 or 12, (phone and 6 or 16) + (i - 1) * step)
		b.Size = UDim2.fromOffset(phone and SIDE_W - 12 or 176, phone and step - 4 or 46)
		b.TextSize = phone and 15 or 17
	end
	for _, extra in pairs(menuExtras) do
		extra.Visible = not phone
	end
	setWide(false)
	return true
end

local function show(name, ...)
	if currentScreen == "MATCH" or currentScreen == "OPENING" then
		currentScreen = nil -- finished with, so the layout is free to change
	end
	relayout()
	content:ClearAllChildren()
	currentScreen = name
	setWide(name == "MATCH" or (PHONE and name == "OPENING"))
	for n, b in pairs(menuButtons) do
		local active = n == name or (name == "TOUR" and n == "PLAY")
		b.BackgroundColor3 = active and THEME.accent or THEME.panel2
		b.TextColor3 = active and THEME.header or THEME.text
	end
	screens[name](...)
end

------------------------------------------------------------
-- CLUB: the overview
------------------------------------------------------------
screens.CLUB = function()
	title(content, "CLUB OVERVIEW")
	local iw = PHONE and math.floor(CW * 0.47) or 500
	local info = box(content, PHONE and 8 or 24, PHONE and 38 or 56, iw, PHONE and CH - 46 or 520, THEME.panel)
	local owned = ownedEntries()
	local lines = {
		{ "Manager", localPlayer.Name },
		{ "Formation", team and team.formation or "-" },
		{ "Squad", string.format("%d players", #owned) },
		{ "Stickers", string.format("%d / %d", collectedCount(), #ALL) },
		{ "Coins", tostring(coins) },
		{ "Packs to open", tostring(packs) },
		{ "Played", tostring(record.played) },
		{ "Won / Drawn / Lost", string.format("%d / %d / %d", record.won, record.drawn, record.lost) },
	}
	local rowStep = PHONE and math.floor((CH - 56) / #lines) or 52
	for i, l in ipairs(lines) do
		local y = (PHONE and 6 or 20) + (i - 1) * rowStep
		if PHONE then
			text(info, l[1], 12, y, iw - 24, rowStep, 15, THEME.dim, Enum.Font.GothamBold)
			text(info, l[2], iw / 2, y, iw / 2 - 12, rowStep, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		else
			text(info, l[1], 24, y, 220, 40, 18, THEME.dim, Enum.Font.GothamBold)
			text(info, l[2], 240, y, 240, 40, 20, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		end
	end

	local rx, rw, pad = 548, 508, PHONE and 12 or 20
	if PHONE then
		rx = iw + 16
		rw = CW - rx - 8
	end
	local groundPanel = box(content, rx, PHONE and 8 or 56, rw, PHONE and 120 or 220, THEME.panel)
	text(groundPanel, "YOUR GROUND", pad, PHONE and 4 or 10, 400, PHONE and 26 or 30, PHONE and 16 or 18, THEME.accent, Enum.Font.GothamBlack)
	local toGround
	if PHONE then
		text(groundPanel, string.format("Gate money: +%d coins every home match", gateMoney), pad, 30, rw - 24, 36, 15, THEME.good, Enum.Font.GothamBold)
		toGround = btn(groundPanel, "UPGRADE GROUND", pad, 70, rw - 24, 42, THEME.accent, 16, THEME.header)
	else
		local built = {}
		for _, u in ipairs(upgrades) do
			table.insert(built, string.format("%s %d/%d", u.name, u.level, u.max))
		end
		text(groundPanel, table.concat(built, "\n"), 20, 46, 300, 110, 15, THEME.text, Enum.Font.GothamBold)
		text(groundPanel, string.format("Gate money: +%d coins\nevery home match", gateMoney), 320, 46, 170, 60, 15, THEME.good, Enum.Font.GothamBold)
		toGround = btn(groundPanel, "UPGRADE GROUND", 20, 166, 200, 40, THEME.accent, 15, THEME.header)
	end
	toGround.MouseButton1Click:Connect(function()
		show("GROUND")
	end)

	local results = box(content, rx, PHONE and 136 or 292, rw, PHONE and CH - 144 or 284, THEME.panel)
	local rowH, badgeS = PHONE and 30 or 38, PHONE and 24 or 30
	local firstY = PHONE and 32 or 44
	text(results, "RECENT RESULTS", pad, PHONE and 4 or 10, 400, PHONE and 26 or 30, PHONE and 16 or 18, THEME.accent, Enum.Font.GothamBlack)
	if #history == 0 then
		text(results, "No matches yet. Pick an opponent in PLAY MATCH.", pad, firstY + 6, rw - pad * 2, 40, 16, THEME.dim)
	end
	for i, h in ipairs(history) do
		if i > 6 or firstY + i * rowH > results.Size.Y.Offset then
			break
		end
		local y = firstY + (i - 1) * rowH
		local res, col = "D", THEME.draw
		if h.scored > h.conceded then
			res, col = "W", THEME.good
		elseif h.scored < h.conceded then
			res, col = "L", THEME.bad
		end
		local badge = box(results, pad, y + (rowH - badgeS) / 2, badgeS, badgeS, col)
		corner(badge, 4)
		text(badge, res, 0, 0, badgeS, badgeS, PHONE and 16 or 18, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		local t = text(results, string.format("%d - %d   v %s", h.scored, h.conceded, h.opponent), pad + badgeS + 14, y, rw - pad * 2 - badgeS - 14, rowH, PHONE and 15 or 17, THEME.text, Enum.Font.GothamBold)
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end

end

------------------------------------------------------------
-- SQUAD: a sortable table, tap a player to see his sticker
------------------------------------------------------------
local squadSort = "ovr"
local COLUMNS = {
	{ title = "NAME", key = "name", w = 200 },
	{ title = "CLUB", key = "club", w = 170 },
	{ title = "POS", key = "pos", w = 50 },
	{ title = "ATT", key = "att", w = 50 },
	{ title = "DEF", key = "def", w = 50 },
	{ title = "PAS", key = "pas", w = 50 },
	{ title = "RAT", key = "ovr", w = 50 },
	{ title = "XI", key = "xi", w = 40 },
}
local POS_ORDER = { GK = 1, DEF = 2, MID = 3, FWD = 4 }

local function valueOf(e, key)
	local p = e.player
	if key == "name" then
		return p.name
	elseif key == "club" then
		return e.club.name
	elseif key == "pos" then
		return POS_ORDER[p.pos]
	elseif key == "xi" then
		return inTeam(e.key) and 1 or 0
	end
	if p.pos == "GK" and key ~= "ovr" then
		return -1
	end
	return p[key]
end

screens.SQUAD = function()
	title(content, PHONE and "SQUAD   tap a player for his sticker" or "SQUAD")
	local owned = ownedEntries()
	table.sort(owned, function(a, b)
		local va, vb = valueOf(a, squadSort), valueOf(b, squadSort)
		if va ~= vb then
			if type(va) == "string" then
				return va < vb
			end
			if squadSort == "pos" then
				return va < vb
			end
			return va > vb
		end
		return a.player.ovr > b.player.ovr
	end)
	local columns = COLUMNS
	local left, headY, headH, rowH = 24, 72, 30, 28
	if PHONE then
		left, headY, headH, rowH = 8, 36, 34, 40
		-- the same columns, with the names and clubs squeezed to fit
		local spare = CW - 24 - 290
		columns = {}
		for i, c in ipairs(COLUMNS) do
			columns[i] = { title = c.title, key = c.key, w = i == 1 and math.floor(spare * 0.55) or i == 2 and math.floor(spare * 0.45) or c.w }
		end
	else
		text(content, string.format("%d players. Tap a column to sort, tap a player to see his sticker.", #owned), 24, 44, 700, 24, 14, THEME.dim)
	end

	local tableW = 0
	for _, c in ipairs(columns) do
		tableW += c.w
	end
	local head = box(content, left, headY, tableW, headH, THEME.header)
	local x = 0
	for _, c in ipairs(columns) do
		local h = btn(head, c.title .. (squadSort == c.key and "▼" or ""), x, 0, c.w, headH, THEME.header, 14)
		h.TextXAlignment = Enum.TextXAlignment.Left
		h.MouseButton1Click:Connect(function()
			squadSort = c.key
			show("SQUAD")
		end)
		x += c.w
	end

	local preview
	if not PHONE then
		preview = box(content, 24 + tableW + 24, 72, CW - tableW - 72, 470, THEME.panel)
		text(preview, "Tap a player", 0, 200, CW - tableW - 72, 30, 16, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	end

	local list = scroller(content, left, headY + headH, tableW + 10, CH - headY - headH - (PHONE and 4 or 18))
	for i, e in ipairs(owned) do
		local p = e.player
		local r = Instance.new("TextButton")
		r.Size = UDim2.fromOffset(tableW, rowH)
		r.BackgroundColor3 = i % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.AutoButtonColor = true
		r.LayoutOrder = i
		r.Parent = list
		local isGK = p.pos == "GK"
		local values = {
			p.name, e.club.name, LINE_NAMES[p.pos],
			isGK and "-" or tostring(p.att), isGK and "-" or tostring(p.def), isGK and "-" or tostring(p.pas),
			tostring(p.ovr), inTeam(e.key) and "✓" or "",
		}
		local cx = 0
		for k, c in ipairs(columns) do
			local t = text(r, values[k], cx + 6, 0, c.w - 8, rowH, PHONE and 15 or 14, k == 1 and THEME.text or THEME.dim, k == 1 and Enum.Font.GothamBold or Enum.Font.Gotham)
			t.TextWrapped = false
			t.TextTruncate = Enum.TextTruncate.AtEnd
			cx += c.w
		end
		r.MouseButton1Click:Connect(function()
			local rec = collection[e.key]
			local card = makeCard(e, rec ~= nil and rec.shiny > 0)
			if PHONE then
				-- the sticker fills the screen; tap anywhere to put it away
				local over = btn(content, "", 0, 0, CW, CH, Color3.new(0, 0, 0))
				over.Name = "BigSticker"
				over.BackgroundTransparency = 0.3
				over.AutoButtonColor = false
				over.ZIndex = 10
				local ch = CH - 16
				local holder = box(over, (CW - ch * 0.69) / 2, 8, ch * 0.69, ch)
				holder.BackgroundTransparency = 1
				card.Parent = holder
				over.MouseButton1Click:Connect(function()
					over:Destroy()
				end)
				return
			end
			preview:ClearAllChildren()
			local holder = box(preview, 18, 10, 290, 435, THEME.panel)
			holder.BackgroundTransparency = 1
			card.Parent = holder
		end)
	end
end

------------------------------------------------------------
-- TACTICS: formation on a pitch, tap a player to swap him
------------------------------------------------------------
screens.TACTICS = function(pickSlot)
	if not team then
		return
	end
	local shape = Data.parseFormation(team.formation)

	-- formation picker (on a phone it takes the place of the title)
	local px, py, ph = 24, 56, 36
	if PHONE then
		px, py, ph = 8, 6, 40
	else
		title(content, "TACTICS")
	end
	local prev = btn(content, "◀", px, py, 44, ph)
	local formLabel = text(content, team.formation, px + 46, py, PHONE and 90 or 120, ph, 22, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local nextB = btn(content, "▶", px + (PHONE and 138 or 168), py, 44, ph)
	local auto = btn(content, PHONE and "AUTO" or "AUTO PICK", px + (PHONE and 192 or 228), py, PHONE and 90 or 140, ph, THEME.accent, 16, THEME.header)
	local function shift(step)
		local idx = 1
		for k, f in ipairs(Data.FORMATIONS) do
			if f == team.formation then
				idx = k
			end
		end
		idx = (idx - 1 + step) % #Data.FORMATIONS + 1
		setTeam(Data.FORMATIONS[idx], nil)
		show("TACTICS")
	end
	prev.MouseButton1Click:Connect(function()
		shift(-1)
	end)
	nextB.MouseButton1Click:Connect(function()
		shift(1)
	end)
	auto.MouseButton1Click:Connect(function()
		setTeam(team.formation, nil)
		show("TACTICS")
	end)

	-- the pitch, attacking upwards
	local PW, PH, dotS = 440, 470, 44
	if PHONE then
		PW, PH, dotS = math.floor(CW * 0.5), CH - 58, 36
	end
	local pitch = box(content, PHONE and 8 or 24, PHONE and 52 or 104, PW, PH, THEME.pitch, "Pitch")
	local areaY = PHONE and 44 or 70
	box(pitch, 0, PH / 2 - 1, PW, 2, THEME.pitchLine)
	box(pitch, PW / 2 - 70, PH - areaY, 140, 2, THEME.pitchLine)
	box(pitch, PW / 2 - 70, areaY - 2, 140, 2, THEME.pitchLine)
	local ROW_Y = { GK = PH - 52, DEF = PH - 150, MID = PH / 2 - 40, FWD = 70 }
	if PHONE then
		local step = (PH - 58) / 3
		ROW_Y = { FWD = 22, MID = 22 + step, DEF = 22 + step * 2, GK = 22 + step * 3 }
	end
	local counts = { GK = 1, DEF = shape.DEF, MID = shape.MID, FWD = shape.FWD }
	local seenInLine = { GK = 0, DEF = 0, MID = 0, FWD = 0 }
	for i, key in ipairs(team.slots) do
		local line = Data.lineFor(shape, i)
		seenInLine[line] += 1
		local e = Data.BY_KEY[key]
		local p = e.player
		local cx = PW * seenInLine[line] / (counts[line] + 1)
		local wrong = p.pos ~= line
		local dot = btn(pitch, tostring(p.ovr), cx - dotS / 2, ROW_Y[line] - dotS / 2, dotS, dotS,
			wrong and THEME.bad or (pickSlot == i and THEME.accent or rgb(Data.MY_KIT.shirt)), 15, THEME.header)
		dot:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5, 0)
		local surname = string.match(p.name, "(%S+)$") or p.name
		local nameT = text(pitch, surname, cx - 60, ROW_Y[line] + dotS / 2, 120, PHONE and 16 or 18, 13, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		outline(nameT)
		dot.MouseButton1Click:Connect(function()
			show("TACTICS", i)
		end)
	end

	-- right-hand side: the team sheet, or the list to pick from
	local sideW, sideH = CW - PW - 72, CH - 76
	if PHONE then
		sideW, sideH = CW - PW - 24, CH - 12
	end
	local side = box(content, PHONE and PW + 16 or PW + 48, PHONE and 6 or 56, sideW, sideH, THEME.panel)
	if not pickSlot then
		text(side, "TEAM SHEET", PHONE and 10 or 16, PHONE and 2 or 8, 300, PHONE and 26 or 30, PHONE and 16 or 18, THEME.accent, Enum.Font.GothamBlack)
		if not PHONE then
			text(side, "Tap a player on the pitch to change him.", 16, 36, 500, 22, 14, THEME.dim)
		end
		local rowH = PHONE and math.floor((sideH - 32) / 11) or 40
		for i, key in ipairs(team.slots) do
			local line = Data.lineFor(shape, i)
			local p = Data.BY_KEY[key].player
			local wrong = p.pos ~= line
			local y = (PHONE and 28 or 64) + (i - 1) * rowH
			if PHONE then
				text(side, LINE_NAMES[line], 10, y, 40, rowH, 14, THEME.dim, Enum.Font.GothamBold)
				local t = text(side, p.name, 50, y, sideW - 110, rowH, 15, wrong and THEME.bad or THEME.text, Enum.Font.GothamBold)
				t.TextWrapped = false
				t.TextTruncate = Enum.TextTruncate.AtEnd
				text(side, wrong and LINE_NAMES[p.pos] .. "!" or tostring(p.ovr), sideW - 60, y, 50, rowH, 15,
					wrong and THEME.bad or THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
			else
				text(side, LINE_NAMES[line], 16, y, 50, 36, 15, THEME.dim, Enum.Font.GothamBold)
				text(side, p.name, 70, y, 300, 36, 16, wrong and THEME.bad or THEME.text, Enum.Font.GothamBold)
				text(side, wrong and ("plays " .. LINE_NAMES[p.pos] .. "!") or tostring(p.ovr), 380, y, 150, 36, 15,
					wrong and THEME.bad or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
			end
		end
		return
	end

	local line = Data.lineFor(shape, pickSlot)
	text(side, "PICK A " .. (line == "FWD" and "STRIKER" or line == "MID" and "MIDFIELDER" or line == "DEF" and "DEFENDER" or "KEEPER"),
		PHONE and 8 or 16, 8, sideW - 100, 30, PHONE and 15 or 18, THEME.accent, Enum.Font.GothamBlack)
	local back = btn(side, "BACK", sideW - (PHONE and 84 or 96), PHONE and 4 or 8, PHONE and 78 or 80, PHONE and 40 or 30)
	back.MouseButton1Click:Connect(function()
		show("TACTICS")
	end)
	local choices = ownedEntries()
	table.sort(choices, function(a, b)
		local af, bf = a.player.pos == line, b.player.pos == line
		if af ~= bf then
			return af
		end
		return a.player.ovr > b.player.ovr
	end)
	local rowW, rowH = PHONE and sideW - 18 or CW - PW - 100, PHONE and 42 or 34
	local list = scroller(side, PHONE and 4 or 8, 48, rowW + 12, sideH - (PHONE and 52 or 60))
	for n, e in ipairs(choices) do
		local p = e.player
		local at = inTeam(e.key)
		local r = Instance.new("TextButton")
		r.Size = UDim2.fromOffset(rowW, rowH)
		r.BackgroundColor3 = n % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.LayoutOrder = n
		r.Parent = list
		local nameColor = p.pos == line and THEME.text or THEME.dim
		if PHONE then
			local t = text(r, p.name, 8, 0, rowW - 106, rowH, 15, nameColor, Enum.Font.GothamBold)
			t.TextWrapped = false
			t.TextTruncate = Enum.TextTruncate.AtEnd
			text(r, (at and "✓ " or "") .. LINE_NAMES[p.pos] .. "  " .. p.ovr, rowW - 98, 0, 90, rowH, 15, at and THEME.good or THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		else
			text(r, starText(e.stars), 8, 0, 80, 34, 13, THEME.accent)
			text(r, p.name, 92, 0, 220, 34, 15, nameColor, Enum.Font.GothamBold)
			text(r, LINE_NAMES[p.pos] .. "  " .. p.ovr .. (at and "   (in team)" or ""), 316, 0, 180, 34, 14, THEME.dim, Enum.Font.GothamBold)
		end
		r.MouseButton1Click:Connect(function()
			local slots = {}
			for j = 1, 11 do
				slots[j] = team.slots[j]
			end
			if at then
				slots[at] = slots[pickSlot] -- swap places
			end
			slots[pickSlot] = e.key
			setTeam(team.formation, slots)
			show("TACTICS")
		end)
	end
end

------------------------------------------------------------
-- PLAY MATCH: the fixture list
------------------------------------------------------------
-- Average of the club's best 11, so a big bench doesn't drag it down
local function clubRating(club)
	local ratings = {}
	for _, p in ipairs(club.squad) do
		table.insert(ratings, p.ovr)
	end
	table.sort(ratings, function(a, b)
		return a > b
	end)
	local n = math.min(11, #ratings)
	local total = 0
	for i = 1, n do
		total += ratings[i]
	end
	return total / math.max(n, 1)
end

local fixtureMessage = ""

-- TOUR GROUNDS: have a look round every club's stadium. Only the one you're
-- looking at is built, and only on your own screen.
local tourStop = 1
screens.TOUR = function(stop)
	tourStop = stop or tourStop
	local index = tourStop
	local preview = ReplicatedStorage:WaitForChild("GroundPreview")
	local builder = require(preview)
	local club = Data.CLUBS[index]
	title(content, string.upper(builder.VENUES[club.name][1]))
	local top, barH, gap = PHONE and 38 or 78, PHONE and 46 or 50, PHONE and 6 or 12
	local edge = PHONE and 8 or 24
	local barY = CH - barH - (PHONE and 6 or 14)

	local view = Instance.new("ViewportFrame")
	view.Name = "Stadium"
	view.Size = UDim2.fromOffset(CW - edge * 2, barY - top - gap)
	view.Position = UDim2.fromOffset(edge, top)
	view.BackgroundColor3 = Color3.fromRGB(152, 213, 250)
	view.BorderSizePixel = 0
	view.Ambient = Color3.fromRGB(171, 176, 186)
	view.LightColor = Color3.fromRGB(255, 244, 218)
	view.LightDirection = Vector3.new(-0.4, -1, -0.6)
	view.Parent = content
	corner(view, 6)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 41
	camera.Parent = view
	view.CurrentCamera = camera

	local ground = builder.visit(view, club, preview:GetAttribute("Rating" .. index) or clubRating(club))
	local fans = string.format("FANS  %d / %d", ground:GetAttribute("Attendance"), ground:GetAttribute("Capacity"))
	if PHONE then
		text(content, club.name .. "     " .. fans, CW - 412, 4, 400, 30, 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	else
		clubBadge(content, club, 24, 48, 24)
		text(content, club.name, 58, 46, 500, 28, 18, THEME.text, Enum.Font.GothamBold)
		text(content, fans, CW - 324, 46, 300, 28, 18, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end

	local angle = 0.44
	local function look()
		camera.CFrame = CFrame.lookAt(Vector3.new(200 * math.sin(angle), 159, 200 * math.cos(angle)), Vector3.new(0, -8, 0))
	end
	look()
	local function turn(by)
		return function()
			angle += by
			look()
		end
	end
	local function go(to)
		return function()
			show("TOUR", (to - 1) % #Data.CLUBS + 1)
		end
	end
	local buttons = {
		{ "Fixtures", PHONE and "BACK" or "FIXTURES", function() show("PLAY") end },
		{ "Previous", PHONE and "PREV" or "PREVIOUS", go(index - 1) },
		{ "Next", "NEXT", go(index + 1) },
		{ "TurnLeft", PHONE and "TURN <" or "< TURN LEFT", turn(-0.52) },
		{ "TurnRight", PHONE and "TURN >" or "TURN RIGHT >", turn(0.52) },
	}
	local countW = PHONE and 60 or 90
	local bw = math.floor((CW - edge * 2 - countW - gap * #buttons) / #buttons)
	local x = edge
	for _, b in ipairs(buttons) do
		local made = btn(content, b[2], x, barY, bw, barH, b[1] == "Next" and THEME.accent or THEME.panel2, 16, b[1] == "Next" and THEME.header or THEME.text)
		made.Name = b[1]
		made.Activated:Connect(b[3])
		x += bw + gap
		if b[1] == "Next" then
			text(content, index .. " / " .. #Data.CLUBS, x, barY, countW, barH, PHONE and 15 or 18, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			x += countW + gap
		end
	end
end

screens.PLAY = function()
	title(content, "PICK AN OPPONENT")
	local tour = btn(content, PHONE and "TOUR GROUNDS" or "TOUR ALL THE GROUNDS", PHONE and CW - 156 or 810, PHONE and 6 or 390,
		PHONE and 146 or CW - 834, PHONE and 46 or 54, THEME.accent, PHONE and 15 or 17, THEME.header)
	tour.Name = "TourGrounds"
	tour.Activated:Connect(function()
		if not locked then
			show("TOUR")
		end
	end)
	local hint = PHONE and string.format("Win +30 coins, draw +10, +5 a goal. A pack costs %d.", packPrice) or "Wee local clubs at the top, the giants at the bottom."
	local msg = text(content, fixtureMessage ~= "" and fixtureMessage or hint, PHONE and 12 or 24, PHONE and 34 or 44, PHONE and CW - 174 or 900, 24, 15,
		fixtureMessage ~= "" and THEME.draw or THEME.dim, Enum.Font.GothamBold)
	fixtureMessage = ""
	if not PHONE then
		local head = box(content, 24, 74, 760, 30, THEME.header)
		text(head, "CLUB", 10, 0, 300, 30, 14, THEME.text, Enum.Font.GothamBold)
		text(head, "FORMATION", 330, 0, 120, 30, 14, THEME.text, Enum.Font.GothamBold)
		text(head, "STRENGTH", 470, 0, 140, 30, 14, THEME.text, Enum.Font.GothamBold)
		text(head, "RATING", 640, 0, 100, 30, 14, THEME.text, Enum.Font.GothamBold)
	end
	local clubs = {}
	for _, c in ipairs(Data.CLUBS) do
		table.insert(clubs, { club = c, rating = clubRating(c) })
	end
	table.sort(clubs, function(a, b)
		return a.rating < b.rating
	end)
	local rowW, rowH = PHONE and CW - 20 or 760, PHONE and 46 or 34
	local list = PHONE and scroller(content, 8, 64, CW - 12, CH - 68) or scroller(content, 24, 104, 770, CH - 124)
	local starting = false
	for n, c in ipairs(clubs) do
		local r = Instance.new("TextButton")
		r.Name = "Fixture"
		r.Size = UDim2.fromOffset(rowW, rowH)
		r.BackgroundColor3 = n % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.LayoutOrder = n
		r.Parent = list
		local stars = starText(Data.starsFor(math.floor(c.rating + 0.5)))
		if PHONE then
			clubBadge(r, c.club, 8, 5, 36)
			text(r, c.club.name, 54, 0, rowW - 290, rowH, 17, THEME.text, Enum.Font.GothamBold)
			text(r, c.club.formation, rowW - 232, 0, 60, rowH, 14, THEME.dim)
			text(r, stars, rowW - 168, 0, 110, rowH, 18, THEME.accent)
			text(r, string.format("%.0f", c.rating), rowW - 52, 0, 40, rowH, 17, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		else
			clubBadge(r, c.club, 10, 4, 26)
			text(r, c.club.name, 48, 0, 272, 34, 16, THEME.text, Enum.Font.GothamBold)
			text(r, c.club.formation, 330, 0, 120, 34, 15, THEME.dim)
			text(r, stars, 470, 0, 140, 34, 15, THEME.accent)
			text(r, string.format("%.0f", c.rating), 640, 0, 100, 34, 15, THEME.dim)
		end
		r.MouseButton1Click:Connect(function()
			if starting or locked then
				return
			end
			starting = true
			local ok, result = pcall(function()
				return PlayMatchRemote:InvokeServer(c.club.name)
			end)
			starting = false
			if not ok or not result then
				msg.Text = "Couldn't start the match. Try again."
			elseif result.tooSoon then
				msg.Text = string.format("Your lads need a breather! Next match in %d seconds.", result.tooSoon)
				msg.TextColor3 = THEME.draw
			else
				show("MATCH", result)
			end
		end)
	end
	if PHONE then
		return -- the prize money is in the line at the top
	end
	local side = box(content, 810, 74, CW - 834, 300, THEME.panel)
	text(side, "PRIZE MONEY", 16, 8, 200, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	text(side, "10 coins for playing\n+30 for a win\n+10 for a draw\n+5 for every goal\n+" .. gateMoney .. " gate money\n\nA pack costs " .. packPrice .. " coins.\n\nOr walk up to another player's ground and challenge them!", 16, 44, CW - 866, 250, 16, THEME.text, Enum.Font.GothamBold)
end

------------------------------------------------------------
-- MATCH: scoreboard, clock, stats and live commentary
------------------------------------------------------------
-- How long things stay on screen, in seconds: a minute of football, a step of
-- the build-up, a save or a miss, and a goal celebration
local MATCH_SPEEDS = {
	NORMAL = { minute = 0.12, spell = 1.5, step = 1.4, result = 1.8, goal = 3.8 },
	FAST = { minute = 0.04, spell = 0.4, step = 0.45, result = 0.6, goal = 1.6 },
}

-- Sounds, all free ones from Pro Sound Effects in the Creator Store.
-- Set any of them to "" to switch it off.
local SOUNDS = {
	ourGoal = { "rbxassetid://9120975406", 0.8 },
	theirGoal = { "rbxassetid://9120974911", 0.4 },
	whistle = { "rbxassetid://9117261163", 0.35 },
	fullTime = { "rbxassetid://9117259669", 0.35 },
}
local soundPlayers = {}
do
	local speaker = Instance.new("AudioDeviceOutput")
	speaker.Name = "MatchSpeaker"
	speaker.Parent = SoundService
	for name, info in pairs(SOUNDS) do
		if info[1] ~= "" then
			local p = Instance.new("AudioPlayer")
			p.Name = "Match_" .. name
			p.Asset = info[1]
			p.Volume = info[2]
			local wire = Instance.new("Wire")
			wire.SourceInstance = p
			wire.TargetInstance = speaker
			wire.Parent = p
			p.Parent = SoundService
			soundPlayers[name] = p
		end
	end
end
local function playSound(name)
	local p = soundPlayers[name]
	if p then
		p.TimePosition = 0
		p:Play()
	end
end

-- Find the sticker that goes with a name in the commentary
local STICKER_BY_NAME = {}
for _, list in ipairs({ ALL, Data.STARTERS }) do
	for _, e in ipairs(list) do
		STICKER_BY_NAME[e.player.name] = e
	end
end
local function findSticker(name, side)
	if side == "home" and team then
		for _, key in ipairs(team.slots) do
			local e = Data.BY_KEY[key]
			if e and e.player.name == name then
				return e
			end
		end
	end
	return STICKER_BY_NAME[name]
end

local function surnameOf(name)
	return string.match(name, "(%S+)$") or name
end

local function confetti(parent, w, h, colors, count)
	for _ = 1, count do
		local x = math.random(0, w)
		local c = box(parent, x, -20 - math.random(0, 160), math.random(7, 13), math.random(9, 18), colors[math.random(#colors)], "Confetti")
		c.Rotation = math.random(0, 360)
		c.ZIndex = 5
		TweenService:Create(c, TweenInfo.new(1.8 + math.random() * 1.6, Enum.EasingStyle.Linear), {
			Position = UDim2.fromOffset(x + math.random(-90, 90), h + 30),
			Rotation = c.Rotation + math.random(-540, 540),
		}):Play()
	end
end

-- The big moment: flashes, confetti, huge words and the player's sticker.
-- o is { title, color, lines = { { text, size, color } }, entry, flash, party }
local function bigMoment(parent, w, h, o)
	local calm = GuiService.ReducedMotionEnabled -- the player has asked their device for less movement
	local f = box(parent, 0, 0, w, h, Color3.fromRGB(6, 10, 22), "BigMoment")
	f.ZIndex = 20
	f.ClipsDescendants = true
	f.BackgroundTransparency = 1
	TweenService:Create(f, TweenInfo.new(0.2), { BackgroundTransparency = 0.12 }):Play()

	local textW, x0 = w - 40, 20
	if o.entry then
		local cardH = math.min(h - 24, 400)
		local cardW = math.floor(cardH * 0.692)
		textW = math.min(PHONE and 430 or 660, w - cardW - 70)
		x0 = math.floor((w - cardW - 30 - textW) / 2)
		local holder = box(f, x0 + cardW / 2, h / 2, cardW, cardH, nil, "Scorer")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.BackgroundTransparency = 1
		holder.Rotation = calm and 0 or -14
		makeCard(o.entry, false).Parent = holder
		local pop = Instance.new("UIScale")
		pop.Scale = calm and 1 or 0.2
		pop.Parent = holder
		TweenService:Create(pop, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(holder, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = -3 }):Play()
		x0 += cardW + 30
	end

	local titleH = PHONE and 84 or 150
	local total = titleH
	for _, l in ipairs(o.lines) do
		total += math.floor(l[2] * 1.5)
	end
	local y = math.floor((h - total) / 2)
	local big = label(f, o.title, UDim2.fromOffset(textW, titleH), UDim2.fromOffset(x0 + textW / 2, y + titleH / 2), o.color)
	big.Name = "BigWords"
	big.AnchorPoint = Vector2.new(0.5, 0.5)
	big.ZIndex = 6
	outline(big, Color3.new(0, 0, 0))
	big.UIStroke.Thickness = PHONE and 3 or 5
	local bounce = Instance.new("UIScale")
	bounce.Scale = calm and 1 or 0.1
	bounce.Parent = big
	TweenService:Create(bounce, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	if o.party and not calm then
		task.delay(0.55, function()
			TweenService:Create(bounce, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), { Scale = 1.1 }):Play()
		end)
	end
	y += titleH
	for _, l in ipairs(o.lines) do
		local lh = math.floor(l[2] * 1.5)
		local t = text(f, l[1], x0, y, textW, lh, l[2], l[3] or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		t.TextWrapped = false
		t.TextScaled = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.ZIndex = 6
		y += lh
	end

	if o.party and not calm then
		confetti(f, w, h, o.party, PHONE and 45 or 80)
	end
	-- Two soft flashes, half a second each. Keep it under three a second:
	-- faster flashing can make some people ill.
	local flash = box(f, 0, 0, w, h, o.flash or o.color, "Flash")
	flash.ZIndex = 10
	flash.BackgroundTransparency = 1
	TweenService:Create(flash, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, calm and 0 or 1, true),
		{ BackgroundTransparency = calm and 0.8 or (o.party and 0.2 or 0.5) }):Play()
	return f
end

local function farApart(a, b)
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) > 0.55
end

screens.MATCH = function(result)
	locked = true
	local W, H = CW, CH
	local pad = PHONE and 8 or 24
	local gap = PHONE and 6 or 10

	local myClub = { name = "", kit = Data.MY_KIT }
	local theirClub = { name = "", kit = { shirt = { 215, 60, 60 }, trim = { 255, 255, 255 } } }
	for _, c in ipairs(Data.CLUBS) do
		if c.name == result.away and not result.challenge then
			theirClub = c
		end
	end
	local homeColor = rgb(myClub.kit.shirt)
	local awayColor = rgb((theirClub.kit or Data.MY_KIT).shirt)
	if not farApart(homeColor, awayColor) or not farApart(awayColor, THEME.pitch) then
		awayColor = Color3.fromRGB(240, 240, 240) -- change strip, so you can tell them apart
	end

	--------------------------------------------------------
	-- The scoreboard, with the scorers under each team
	--------------------------------------------------------
	local boardH = PHONE and 60 or 108
	local bw = W - pad * 2
	local board = box(content, pad, PHONE and 4 or 12, bw, boardH, THEME.header, "Scoreboard")
	corner(board, 6)
	local badgeS = PHONE and 44 or 76
	local mid = PHONE and 126 or 220
	local nameW = (bw - mid) / 2 - badgeS - 26
	local nameH = PHONE and 30 or 52
	clubBadge(board, myClub, 10, (boardH - badgeS) / 2, badgeS)
	clubBadge(board, theirClub, bw - badgeS - 10, (boardH - badgeS) / 2, badgeS)
	local homeX, awayX = badgeS + 20, (bw + mid) / 2 + 6
	local right, left = Enum.TextXAlignment.Right, Enum.TextXAlignment.Left
	local nameSize, scorerSize = PHONE and 17 or 28, PHONE and 12 or 16
	for _, t in ipairs({
		text(board, string.upper(result.home), homeX, 2, nameW, nameH, nameSize, THEME.text, Enum.Font.GothamBlack, right),
		text(board, string.upper(result.away), awayX, 2, nameW, nameH, nameSize, THEME.text, Enum.Font.GothamBlack, left),
	}) do
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local scorerT = {
		home = text(board, "", homeX, nameH, nameW, boardH - nameH - 4, scorerSize, THEME.accent, Enum.Font.GothamBold, right),
		away = text(board, "", awayX, nameH, nameW, boardH - nameH - 4, scorerSize, THEME.accent, Enum.Font.GothamBold, left),
	}
	for _, t in pairs(scorerT) do
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local scoreT = text(board, "0 - 0", bw / 2, PHONE and 20 or 36, mid, PHONE and 36 or 64, PHONE and 34 or 58, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	scoreT.Name = "Score"
	scoreT.AnchorPoint = Vector2.new(0.5, 0.5)
	local scorePop = Instance.new("UIScale")
	scorePop.Parent = scoreT
	local clockT = text(board, "KICK OFF", bw / 2 - mid / 2, PHONE and 38 or 72, mid, PHONE and 20 or 30, PHONE and 15 or 22, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	clockT.Name = "Clock"

	--------------------------------------------------------
	-- Where everything else goes
	--------------------------------------------------------
	local btnH = PHONE and 42 or 46
	local controlsY = H - btnH - (PHONE and 4 or 12)
	local capH = PHONE and 62 or 92
	local capY = controlsY - capH - gap
	local midY = board.Position.Y.Offset + boardH + gap
	local midH = capY - midY - gap
	local pitchW = math.floor(PHONE and W * 0.38 or 540)
	local spotW = PHONE and 118 or 230
	local spotX = pad + pitchW + gap
	local feedX = spotX + spotW + gap
	local feedW = W - feedX - pad

	--------------------------------------------------------
	-- The pitch: you attack to the right, they attack to the left
	--------------------------------------------------------
	local pitch = box(content, pad, midY, pitchW, midH, THEME.pitch, "Pitch")
	pitch.ClipsDescendants = true
	corner(pitch, 6)
	for i = 0, 7, 2 do
		box(pitch, pitchW * i / 8, 0, pitchW / 8, midH, Color3.fromRGB(44, 130, 66))
	end
	box(pitch, pitchW / 2 - 1, 0, 2, midH, THEME.pitchLine)
	local ringS = math.floor(midH * 0.36)
	local ring = box(pitch, (pitchW - ringS) / 2, (midH - ringS) / 2, ringS, ringS)
	ring.BackgroundTransparency = 1
	corner(ring, ringS)
	local ringLine = Instance.new("UIStroke")
	ringLine.Color = THEME.pitchLine
	ringLine.Thickness = 2
	ringLine.Parent = ring
	local boxW, boxH, goalH = math.floor(pitchW * 0.13), math.floor(midH * 0.56), math.floor(midH * 0.26)
	for _, far in ipairs({ false, true }) do
		local area = box(pitch, far and pitchW - boxW or 0, (midH - boxH) / 2, boxW, boxH)
		area.BackgroundTransparency = 1
		local line = ringLine:Clone()
		line.Parent = area
		box(pitch, far and pitchW - 7 or 0, (midH - goalH) / 2, 7, goalH, Color3.new(1, 1, 1), "Goal")
	end

	-- Where things are is kept as fractions of the pitch: x runs from 0 (your
	-- goal line) to 1 (theirs). Everyone moves a little every frame: they drift
	-- with the ball, make runs, and the nearest man goes to close it down.
	local dotS = PHONE and 13 or 22
	local LINE_X = { GK = 0.035, DEF = 0.2, MID = 0.35, FWD = 0.47 }
	local dots = { home = {}, away = {} } -- by name
	local everyone = {}
	for side, sheet in pairs({ home = result.homeXI or {}, away = result.awayXI or {} }) do
		local count, seen = {}, {}
		for _, p in ipairs(sheet) do
			count[p.line] = (count[p.line] or 0) + 1
		end
		for _, p in ipairs(sheet) do
			seen[p.line] = (seen[p.line] or 0) + 1
			local d = box(pitch, 0, 0, dotS, dotS, side == "home" and homeColor or awayColor, "Dot")
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.ZIndex = 3
			corner(d, dotS)
			local edge = Instance.new("UIStroke")
			edge.Color = Color3.fromRGB(15, 25, 60)
			edge.Thickness = 1.5
			edge.Parent = d
			local x, y = LINE_X[p.line], seen[p.line] / (count[p.line] + 1)
			x = side == "home" and x or 1 - x
			local man = { dot = d, edge = edge, name = p.name, side = side, line = p.line, homeX = x, homeY = y, x = x, y = y,
				seed = math.random() * 1000, pace = 2 + math.random() * 1.2 }
			dots[side][p.name] = man
			table.insert(everyone, man)
		end
	end
	local ballS = dotS * 0.7
	local ball = box(pitch, 0, 0, ballS, ballS, Color3.new(1, 1, 1), "Ball")
	ball.AnchorPoint = Vector2.new(0.5, 0.5)
	ball.ZIndex = 6
	corner(ball, dotS)
	local ballEdge = Instance.new("UIStroke")
	ballEdge.Thickness = 2
	ballEdge.Parent = ball
	local tagT = text(pitch, "", 0, 0, 160, PHONE and 16 or 24, PHONE and 13 or 18, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	tagT.ZIndex = 7
	tagT.AnchorPoint = Vector2.new(0.5, 0.5)
	outline(tagT, Color3.new(0, 0, 0))

	local ballX, ballY = 0.5, 0.5
	local carrier = nil      -- who has the ball
	local flight = nil       -- the ball on its way somewhere
	local owner = "home"     -- which side has it
	local scripted = true    -- true while a move from the commentary is being acted out
	local nextPass = 0
	local tempo = 1          -- FAST speeds everyone up
	local playTime = 0

	local function otherSide(side)
		return side == "home" and "away" or "home"
	end
	-- x for a side: 0 is their own goal line, 1 is the goal they're attacking
	local function upTo(side, fx)
		return side == "home" and fx or 1 - fx
	end
	local function give(man)
		carrier, flight, owner = man, nil, man.side
		nextPass = playTime + 0.35 + math.random() * 0.7
	end
	local function passTo(man, seconds, high)
		flight = { x = ballX, y = ballY, to = man, t = 0, len = seconds, high = high }
		carrier, owner = nil, man.side
	end
	local function shoot(side, fx, y, seconds, high)
		flight = { x = ballX, y = ballY, toX = upTo(side, fx), toY = y, t = 0, len = seconds, high = high }
		carrier = nil
	end
	-- Send a player to a spot (quick for a sprint). He stays on the job until letGo.
	local function runTo(man, fx, y, quick)
		if man then
			man.toX, man.toY, man.quick = upTo(man.side, fx), math.clamp(y, 0.05, 0.95), quick
		end
	end
	local function letGo()
		for _, man in ipairs(everyone) do
			man.toX, man.toY, man.quick = nil, nil, nil
		end
	end
	local function nearestTo(side, x, y, skip)
		local best, gap = nil, math.huge
		for _, man in ipairs(everyone) do
			if man.side == side and man ~= skip and man.line ~= "GK" then
				local d = (man.x - x) ^ 2 + ((man.y - y) * 0.5) ^ 2
				if d < gap then
					best, gap = man, d
				end
			end
		end
		return best
	end
	local function someoneFrom(side, skip)
		local list = {}
		for _, man in ipairs(everyone) do
			if man.side == side and man ~= skip and man.line ~= "GK" then
				table.insert(list, man)
			end
		end
		return list[math.random(1, math.max(1, #list))]
	end
	local function keeperFor(side)
		for _, man in pairs(dots[side]) do
			if man.line == "GK" then
				return man
			end
		end
		return nil
	end
	-- Everyone back to his own half with the ball in the middle
	local function lineUp()
		letGo()
		for _, man in ipairs(everyone) do
			man.toX, man.toY = man.homeX, man.homeY
		end
		carrier, flight, scripted = nil, nil, true
		ballX, ballY = 0.5, 0.5
	end
	local function playOn(side)
		letGo()
		scripted = false
		if not carrier or carrier.side ~= side then
			local man = nearestTo(side, ballX, ballY)
			if man then
				give(man)
			end
		end
	end

	local function movePlayers(dt)
		dt = math.min(dt, 0.05) * tempo
		playTime += dt
		if flight then
			flight.t += dt / flight.len
			local t = math.min(flight.t, 1)
			local toX, toY = flight.toX, flight.toY
			if flight.to then
				toX, toY = flight.to.x, flight.to.y
			end
			ballX = flight.x + (toX - flight.x) * t
			ballY = flight.y + (toY - flight.y) * t
			if t >= 1 then
				local man = flight.to
				flight = nil
				if man then
					give(man)
				end
			end
		elseif carrier then
			ballX = carrier.x + (carrier.side == "home" and 0.022 or -0.022)
			ballY = carrier.y + math.sin(playTime * 9) * 0.008
			if not scripted and playTime > nextPass then
				-- knock it about: mostly short, now and then a long one or a mistake
				local roll = math.random()
				if roll < 0.14 then
					local thief = nearestTo(otherSide(carrier.side), ballX, ballY)
					if thief then
						give(thief)
					end
				else
					local a, b = someoneFrom(carrier.side, carrier), someoneFrom(carrier.side, carrier)
					if a and b then
						local near = math.abs(a.x - ballX) + math.abs(a.y - ballY) < math.abs(b.x - ballX) + math.abs(b.y - ballY)
						local man = (near == (roll < 0.8)) and a or b
						local far = math.abs(man.x - ballX) > 0.25
						passTo(man, far and 0.6 or 0.35, far)
					end
				end
			end
		end

		local presser = carrier and nearestTo(otherSide(carrier.side), ballX, ballY)
		for _, man in ipairs(everyone) do
			local dir = man.side == "home" and 1 or -1
			local toX, toY = man.toX, man.toY
			local pace = man.quick and 5.5 or man.pace
			if not toX then
				local driftX = math.noise(man.seed, playTime * 0.45) * 0.1
				local driftY = math.noise(playTime * 0.45, man.seed) * 0.22
				if man.line == "GK" then
					toX = man.homeX + (ballX - man.homeX) * 0.05
					toY = 0.5 + (ballY - 0.5) * 0.35
				elseif man == carrier then
					toX = math.clamp(man.x + dir * 0.09, 0.1, 0.9)
					toY = man.y + driftY * 0.7
				elseif man == presser then
					toX, toY = ballX + dir * -0.03, ballY
				else
					local push = (ballX - 0.5) * 0.5 + (man.side == owner and dir * 0.07 or 0)
					toX = math.clamp(man.homeX + push + driftX, 0.07, 0.93)
					toY = man.homeY + (ballY - man.homeY) * 0.2 + driftY
				end
				toY = math.clamp(toY, 0.05, 0.95)
			end
			local k = 1 - math.exp(-pace * dt)
			man.x += (toX - man.x) * k
			man.y += (toY - man.y) * k
			man.dot.Position = UDim2.fromOffset(man.x * pitchW, man.y * midH)
			local key = man == carrier
			if key ~= man.lit then
				man.lit = key
				man.edge.Color = key and THEME.accent or Color3.fromRGB(15, 25, 60)
				man.edge.Thickness = key and 3 or 1.5
				man.dot.ZIndex = key and 5 or 3
			end
		end

		-- a high ball looks bigger at the top of its flight
		local lift = flight and flight.high and math.sin(math.min(flight.t, 1) * math.pi) * 0.7 or 0
		ball.Size = UDim2.fromOffset(ballS * (1 + lift), ballS * (1 + lift))
		ball.Position = UDim2.fromOffset(ballX * pitchW, ballY * midH)
		local words = carrier and surnameOf(carrier.name) or ""
		if tagT.Text ~= words then
			tagT.Text = words
		end
		if carrier then
			local half = 10 + #words * (PHONE and 5 or 6.5) -- keep long names on the pitch
			tagT.Position = UDim2.fromOffset(math.clamp(ballX * pitchW, half, pitchW - half), math.max(12, ballY * midH - dotS - 6))
		end
	end
	movePlayers(0)
	local moving
	moving = RunService.Heartbeat:Connect(function(dt)
		if pitch.Parent == nil then
			moving:Disconnect()
			return
		end
		movePlayers(dt)
	end)

	--------------------------------------------------------
	-- The spotlight: a picture of the player it's all about
	--------------------------------------------------------
	local spot = box(content, spotX, midY, spotW, midH, THEME.panel, "Spotlight")
	corner(spot, 6)
	local headH, nameBarH = PHONE and 22 or 38, PHONE and 24 or 42
	local spotHead = text(spot, "", 0, 0, spotW, headH, PHONE and 13 or 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local spotPic = box(spot, 4, headH, spotW - 8, midH - headH - nameBarH, THEME.panel2, "PlayerPicture")
	corner(spotPic, 4)
	local spotName = text(spot, "", 4, midH - nameBarH, spotW - 8, nameBarH, PHONE and 14 or 20, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	spotName.TextWrapped = false
	spotName.TextTruncate = Enum.TextTruncate.AtEnd
	local function spotlight(heading, name, side, color)
		spotHead.Text = heading
		spotHead.TextColor3 = color or THEME.accent
		spotName.Text = name and (PHONE and surnameOf(name) or name) or ""
		spotPic:ClearAllChildren()
		corner(spotPic, 4)
		spotPic.BackgroundColor3 = side and (side == "home" and homeColor or awayColor):Lerp(THEME.panel2, 0.45) or THEME.panel2
		local entry = name and findSticker(name, side)
		if entry then
			local view = Instance.new("ViewportFrame")
			view.BackgroundTransparency = 1
			view.Size = UDim2.fromScale(1, 1)
			view.Parent = spotPic
			CardPlayer.mount(view, entry)
		end
	end

	--------------------------------------------------------
	-- The big caption: what just happened, and why
	--------------------------------------------------------
	local cap = box(content, pad, capY, W - pad * 2, capH, THEME.panel, "Caption")
	corner(cap, 6)
	local capStripe = box(cap, 0, 0, PHONE and 6 or 10, capH, THEME.accent)
	local capMain = text(cap, "", PHONE and 16 or 26, 4, W - pad * 2 - 40, capH * 0.6, PHONE and 18 or 28, THEME.text, Enum.Font.GothamBlack)
	local capWhy = text(cap, "", PHONE and 16 or 26, capH * 0.62, W - pad * 2 - 40, capH * 0.32, PHONE and 14 or 18, THEME.dim, Enum.Font.GothamBold)
	local function caption(main, why, color, stripe)
		capMain.Text = main
		capMain.TextColor3 = color or THEME.text
		capWhy.Text = why or ""
		capStripe.BackgroundColor3 = stripe or THEME.accent
	end

	--------------------------------------------------------
	-- Key moments, newest at the top
	--------------------------------------------------------
	local feedBox = box(content, feedX, midY, feedW, midH, THEME.panel, "KeyMoments")
	corner(feedBox, 6)
	text(feedBox, "KEY MOMENTS", 10, 0, feedW - 20, headH, PHONE and 14 or 20, THEME.accent, Enum.Font.GothamBlack)
	local feed = scroller(feedBox, 8, headH, feedW - 12, midH - headH - 6)
	feed:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, PHONE and 3 or 5)
	local n = 0
	-- One big line each: the minute, what happened, and who. A stripe shows whose it was.
	local function say(when, what, who, color, side, goal)
		n += 1
		local rowW, rowH = feedW - 26, PHONE and 28 or 42
		local big = PHONE and 17 or 24
		local row = box(feed, 0, 0, rowW, rowH, goal and color or THEME.panel2, "Moment")
		row.LayoutOrder = -n
		corner(row, 4)
		local ink = goal and THEME.header or color
		if side then
			box(row, 0, 0, PHONE and 5 or 8, rowH, side == "home" and homeColor or awayColor)
		end
		local x = PHONE and 10 or 16
		local whenW, whatW = PHONE and 34 or 52, PHONE and 72 or 104
		if when ~= "" then
			text(row, when, x, 0, whenW, rowH, big, ink, Enum.Font.GothamBlack)
			x += whenW
		end
		if who then
			text(row, what, x, 0, whatW, rowH, big - (PHONE and 2 or 4), ink, Enum.Font.GothamBlack)
			x += whatW
		else
			who = what
		end
		local t = text(row, who, x, 0, rowW - x - 6, rowH, big, side and not goal and THEME.text or ink, Enum.Font.GothamBold)
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end

	--------------------------------------------------------
	-- Speed buttons and live stats along the bottom
	--------------------------------------------------------
	local speed = MATCH_SPEEDS.NORMAL
	local skipping = false
	local paused = false
	local controls = box(content, pad, controlsY, W - pad * 2, btnH, THEME.bg, "Controls")
	local normalW, skipW, goW = PHONE and 84 or 120, PHONE and 66 or 100, PHONE and 150 or 220
	local normalB = btn(controls, "NORMAL", 0, 0, normalW, btnH, THEME.accent, PHONE and 15 or 18, THEME.header)
	local fastB = btn(controls, "FAST", normalW + 8, 0, skipW, btnH, nil, PHONE and 15 or 18)
	local skipB = btn(controls, "SKIP", normalW + skipW + 16, 0, skipW, btnH, nil, PHONE and 15 or 18)
	normalB.Name, fastB.Name, skipB.Name = "Normal", "Fast", "Skip"
	local goB = btn(controls, "2ND HALF", W - pad * 2 - goW, 0, goW, btnH, THEME.accent, PHONE and 17 or 20, THEME.header)
	goB.Name = "Continue"
	goB.Visible = false
	local function setSpeed(which)
		speed = MATCH_SPEEDS[which]
		tempo = which == "FAST" and 2.6 or 1
		for name, b in pairs({ NORMAL = normalB, FAST = fastB }) do
			b.BackgroundColor3 = name == which and THEME.accent or THEME.panel2
			b.TextColor3 = name == which and THEME.header or THEME.text
		end
	end
	normalB.MouseButton1Click:Connect(function()
		setSpeed("NORMAL")
	end)
	fastB.MouseButton1Click:Connect(function()
		setSpeed("FAST")
	end)
	skipB.MouseButton1Click:Connect(function()
		skipping = true
		paused = false
	end)
	goB.MouseButton1Click:Connect(function()
		paused = false
	end)

	local statsX = normalW + skipW * 2 + 16 + (PHONE and 10 or 40)
	local statW = math.floor((W - pad * 2 - goW - 10 - statsX) / 3)
	local statRows = {}
	for i, stat in ipairs({ { "BALL", "POSSESSION" }, { "SHOTS", "SHOTS" }, { "ON TARGET", "ON TARGET" } }) do
		local x = statsX + (i - 1) * statW
		text(controls, PHONE and stat[1] or stat[2], x, 0, statW, btnH * 0.42, PHONE and 11 or 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		statRows[stat[2]] = text(controls, "0 - 0", x, btnH * 0.42, statW, btnH * 0.58, PHONE and 15 or 21, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	end

	local score = { home = 0, away = 0 }
	local scorers = { home = {}, away = {} }
	local st = { home = { shots = 0, onTarget = 0, attacks = 0 }, away = { shots = 0, onTarget = 0, attacks = 0 } }
	local function updateStats()
		local total = math.max(1, st.home.attacks + st.away.attacks)
		local hp = math.floor(100 * st.home.attacks / total + 0.5)
		statRows.POSSESSION.Text = total == 1 and st.home.attacks + st.away.attacks == 0 and "50% - 50%" or string.format("%d%% - %d%%", hp, 100 - hp)
		statRows.SHOTS.Text = st.home.shots .. " - " .. st.away.shots
		statRows["ON TARGET"].Text = st.home.onTarget .. " - " .. st.away.onTarget
	end
	-- "Vinny 12', 40'  Bob 77'"
	local function updateScorers(side)
		local order, mins = {}, {}
		for _, g in ipairs(scorers[side]) do
			if not mins[g.name] then
				mins[g.name] = {}
				table.insert(order, g.name)
			end
			table.insert(mins[g.name], g.minute .. "'")
		end
		local parts = {}
		for _, name in ipairs(order) do
			table.insert(parts, surnameOf(name) .. " " .. table.concat(mins[name], ", "))
		end
		scorerT[side].Text = table.concat(parts, "   ")
	end

	-- Hold the picture for a bit, so there's time to read it. FAST and SKIP cut it short.
	local function hold(kind, part)
		local waited = 0
		while not skipping and waited < speed[kind] * (part or 1) do
			waited += task.wait()
		end
	end

	-- group the events and possession spells by minute
	local byMinute, attacksByMinute = {}, {}
	for _, ev in ipairs(result.events) do
		byMinute[ev.minute] = byMinute[ev.minute] or {}
		table.insert(byMinute[ev.minute], ev)
	end
	for _, a in ipairs(result.attacks or {}) do
		attacksByMinute[a.minute] = attacksByMinute[a.minute] or {}
		table.insert(attacksByMinute[a.minute], a.side)
	end

	local clubNames = { home = result.home, away = result.away }
	local stripes = { home = homeColor, away = awayColor }
	local STEP_HEAD = { win = "WINS THE BALL", pass = "THE PASS", duel = "CHANCE!" }

	-- Different kinds of attack, so no two look the same. Each says where the ball
	-- is won, where the pass comes from, and where the shot is taken.
	local route, lastKind = nil, nil
	local function newRoute()
		local kinds = { "left wing", "right wing", "middle", "long shot", "counter", "cut back" }
		local kind
		repeat
			kind = kinds[math.random(#kinds)]
		until kind ~= lastKind
		lastKind = kind
		local r = math.random
		local wide = r() < 0.5 and 0.1 + r() * 0.08 or 0.82 + r() * 0.08
		if kind == "left wing" or kind == "right wing" then
			local y = kind == "left wing" and 0.08 + r() * 0.1 or 0.82 + r() * 0.1
			route = { winX = 0.35 + r() * 0.2, winY = 0.3 + r() * 0.4, passX = 0.76 + r() * 0.12, passY = y, shotX = 0.85 + r() * 0.05, shotY = 0.38 + r() * 0.24, high = true }
		elseif kind == "middle" then
			route = { winX = 0.4 + r() * 0.15, winY = 0.25 + r() * 0.5, passX = 0.58 + r() * 0.12, passY = 0.3 + r() * 0.4, shotX = 0.78 + r() * 0.08, shotY = 0.35 + r() * 0.3 }
		elseif kind == "long shot" then
			route = { winX = 0.45 + r() * 0.15, winY = 0.2 + r() * 0.6, passX = 0.56 + r() * 0.1, passY = 0.2 + r() * 0.6, shotX = 0.66 + r() * 0.07, shotY = 0.28 + r() * 0.44 }
		elseif kind == "counter" then
			route = { winX = 0.16 + r() * 0.12, winY = 0.2 + r() * 0.6, passX = 0.34 + r() * 0.12, passY = 0.2 + r() * 0.6, shotX = 0.76 + r() * 0.1, shotY = 0.3 + r() * 0.4, high = true }
		else -- cut back from the goal line
			route = { winX = 0.5 + r() * 0.12, winY = wide, passX = 0.93, passY = wide, shotX = 0.8 + r() * 0.06, shotY = 0.4 + r() * 0.2 }
		end
	end

	-- One step of the build-up. shooter is who it's heading for.
	local function actOut(ev, shooter)
		local side = ev.side
		local who, against = dots[side][ev.who or ""], dots[otherSide(side)][ev.against or ""]
		if not who then
			hold("step")
			return
		end
		scripted = true
		if ev.step == "win" then
			newRoute()
			letGo()
			if against then
				-- the other lot have it, until...
				if carrier ~= against then
					passTo(against, 0.3)
				end
				runTo(against, 1 - route.winX, route.winY)
				runTo(who, route.winX - 0.02, route.winY, true)
				hold("step", 0.45)
			end
			give(who)
			if against then
				against.toX = nil
			end
			runTo(who, route.winX + 0.07, route.winY + (math.random() - 0.5) * 0.2)
			runTo(shooter, route.shotX - 0.15, route.shotY)
			hold("step", 0.55)
		elseif ev.step == "duel" then
			if not route then
				newRoute()
			end
			local dodge = math.random() < 0.5 and -0.13 or 0.13
			if carrier ~= who then
				runTo(who, route.shotX - 0.03, route.shotY, true)
				passTo(who, 0.4, route.high)
			end
			runTo(against, 1 - route.shotX - 0.04, route.shotY, true)
			-- a couple of team-mates pile forward with him
			for _ = 1, 2 do
				local mate = someoneFrom(side, who)
				if mate and mate.line ~= "DEF" then
					runTo(mate, route.shotX + (math.random() - 0.6) * 0.12, 0.2 + math.random() * 0.6)
				end
			end
			hold("step", 0.5)
			runTo(who, route.shotX + 0.04, route.shotY + dodge, true) -- round the defender
			hold("step", 0.5)
		else -- the pass
			if not route or ev.fresh then
				newRoute()
				letGo()
			end
			-- sometimes it goes through somebody else on the way
			if math.random() < 0.45 then
				local mate = someoneFrom(side, who)
				if mate and mate ~= shooter then
					passTo(mate, 0.25)
					hold("step", 0.25)
				end
			end
			runTo(who, route.passX, route.passY, true)
			runTo(shooter, route.shotX - 0.05, route.shotY, true)
			passTo(who, 0.35)
			hold("step", 0.6)
			if shooter and shooter ~= who then
				passTo(shooter, 0.5, route.high)
			end
			hold("step", 0.35)
		end
	end

	-- What the shot looks like
	local function actShot(ev)
		local side = ev.side
		local keeper = keeperFor(otherSide(side))
		local corner_ = math.random() < 0.5 and -1 or 1
		local y
		scripted = true
		if ev.kind == "goal" then
			y = 0.5 + corner_ * (0.03 + math.random() * 0.07)
			runTo(keeper, 0.03, 0.5 - corner_ * 0.06, true) -- wrong way!
			shoot(side, 1, y, 0.28)
		elseif ev.kind == "save" then
			y = 0.5 + corner_ * math.random() * 0.1
			runTo(keeper, 0.045, y, true)
			shoot(side, 0.95, y, 0.32)
		elseif string.find(ev.text, "post") then
			shoot(side, 0.985, 0.5 + corner_ * 0.14, 0.3)
		else
			shoot(side, 1.02, 0.5 + corner_ * (0.2 + math.random() * 0.16), 0.4, true)
		end
	end

	-- Things to say when nobody gets a shot in
	local QUIET = {
		"%s knocks it about, but %s wins it back.",
		"%s looks for a pass. %s reads it.",
		"%s runs into traffic and %s nicks it.",
		"%s tries a long ball. %s heads it clear.",
		"%s takes one touch too many. %s pounces!",
		"%s is crowded out by %s.",
		"%s drives forward, but %s stands firm.",
		"%s overhits the cross. %s mops up.",
		"%s tries a cheeky flick. %s isn't fooled.",
		"%s wants a free kick after a bump from %s. Nothing given!",
	}
	local lastQuiet = 0
	local quietMan, quietRival = nil, nil

	local function showGoal(ev, minute)
		local mine = ev.side == "home"
		if not skipping then
			spotlight("GOAL!", ev.who, ev.side, mine and THEME.good or THEME.bad)
			caption(ev.text, ev.why, mine and THEME.good or THEME.bad, stripes[ev.side])
			actShot(ev)
			task.wait(0.55) -- see it hit the net first
			-- off to the corner flag, with the lads chasing him
			local hero = dots[ev.side][ev.who or ""]
			local flag = math.random() < 0.5 and 0.08 or 0.92
			runTo(hero, 0.95, flag, true)
			for _ = 1, 4 do
				local mate = someoneFrom(ev.side, hero)
				runTo(mate, 0.88 + math.random() * 0.06, flag + (flag < 0.5 and 1 or -1) * math.random() * 0.15, true)
			end
		end
		score[ev.side] += 1
		st[ev.side].shots += 1
		st[ev.side].onTarget += 1
		scoreT.Text = score.home .. " - " .. score.away
		if ev.who then
			table.insert(scorers[ev.side], { name = ev.who, minute = minute })
			updateScorers(ev.side)
		end
		updateStats()
		if skipping then
			return
		end
		scorePop.Scale = 1.5
		TweenService:Create(scorePop, TweenInfo.new(0.8, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		playSound(mine and "ourGoal" or "theirGoal")
		local f = bigMoment(content, W, controlsY - 4, {
			title = mine and "GOAL!" or "THEY SCORE",
			color = mine and THEME.accent or Color3.fromRGB(255, 120, 120),
			flash = mine and Color3.fromRGB(255, 240, 170) or THEME.bad,
			party = mine and { homeColor, rgb(myClub.kit.trim), Color3.new(1, 1, 1), THEME.good } or nil,
			entry = ev.who and findSticker(ev.who, ev.side),
			lines = {
				{ string.format("%s  %d'", ev.who or clubNames[ev.side], minute), PHONE and 22 or 36 },
				{ string.format("%s %d - %d %s", result.home, score.home, score.away, result.away), PHONE and 16 or 26, THEME.accent },
				{ ev.why or "", PHONE and 14 or 20, THEME.dim },
			},
		})
		hold("goal")
		f:Destroy()
		lineUp()
		route = nil
		hold("spell")
		playOn(otherSide(ev.side)) -- they kick off again
	end

	updateStats()
	local captain = result.homeXI and result.homeXI[#result.homeXI]
	spotlight("KICK OFF", captain and captain.name, "home")
	lineUp()
	caption(string.format("%s v %s. Here we go!", result.home, result.away), "Teal dots are yours. You attack to the right.", nil, homeColor)
	hold("result")
	for _, note in ipairs(result.notes) do
		caption(note, "How the teams line up", nil, THEME.accent)
		hold("result")
	end
	say("", "Kick off!", nil, THEME.accent)
	playSound("whistle")
	playOn("home")

	for minute = 1, 90 do
		clockT.Text = minute .. "'"
		for _, side in ipairs(attacksByMinute[minute] or {}) do
			st[side].attacks += 1
			if not byMinute[minute] and not skipping then
				-- a spell on the ball that comes to nothing
				playOn(side)
				route = nil
				-- somebody new each time, and not the same rival twice running
				local man = someoneFrom(side, quietMan)
				local rival = man and nearestTo(otherSide(side), man.x, man.y, quietRival)
				if man and rival then
					quietMan, quietRival = man, rival
					scripted = true
					if carrier ~= man then
						passTo(man, 0.3)
					end
					runTo(rival, 1 - (side == "home" and man.x or 1 - man.x) - 0.05, man.y, true)
					local pick
					repeat
						pick = math.random(#QUIET)
					until pick ~= lastQuiet
					lastQuiet = pick
					caption(string.format(QUIET[pick], man.name, rival.name), nil, THEME.dim, stripes[side])
					spotlight("ON THE BALL", man.name, side)
					hold("spell", 0.65)
					give(rival) -- and he loses it, just like the caption says
					letGo()
					scripted = false
				end
				hold("spell", 0.5)
			end
		end
		for i, ev in ipairs(byMinute[minute] or {}) do
			if ev.kind == "halftime" then
				say("", string.format("HALF TIME  %d - %d", score.home, score.away), nil, THEME.accent)
				if not skipping then
					playSound("whistle")
					clockT.Text = "HALF TIME"
					caption(string.format("Half time: %s %d - %d %s", result.home, score.home, score.away, result.away), "Press 2ND HALF when you're ready.")
					lineUp()
					paused = true
					goB.Visible = true
					while paused do
						task.wait(0.1)
					end
					goB.Visible = false
					playOn("away")
				end
			elseif ev.kind == "score" then
				-- the score line after a goal: the scoreboard shows it
				continue
			elseif ev.kind == "buildup" then
				if not skipping then
					-- who is this move heading for?
					local shooter
					for j = i, #byMinute[minute] do
						local later = byMinute[minute][j]
						if later.side == ev.side and later.kind ~= "buildup" then
							shooter = dots[ev.side][later.who or ""]
							break
						end
					end
					local before = byMinute[minute][i - 1]
					ev.fresh = not before or before.kind ~= "buildup"
					if ev.fresh then
						route = nil
					end
					spotlight(STEP_HEAD[ev.step] or "ON THE BALL", ev.who, ev.side)
					caption(ev.text, ev.why, nil, stripes[ev.side])
					actOut(ev, shooter)
				end
			elseif ev.kind == "goal" then
				showGoal(ev, minute)
				say(minute .. "'", "GOAL", ev.who or clubNames[ev.side], ev.side == "home" and THEME.good or THEME.bad, ev.side, true)
			else
				local saved = ev.kind == "save"
				st[ev.side].shots += 1
				if saved then
					st[ev.side].onTarget += 1
				end
				updateStats()
				say(minute .. "'", saved and "SAVED" or "MISSED", ev.who or clubNames[ev.side], THEME.draw, ev.side)
				if not skipping then
					-- a save is the keeper's moment, a miss is the shooter's
					local other = ev.side == "home" and "away" or "home"
					spotlight(saved and "SAVED!" or "MISSED!", saved and ev.against or ev.who, saved and other or ev.side, THEME.draw)
					caption(ev.text, ev.why, THEME.draw, stripes[ev.side])
					actShot(ev)
					hold("result")
					-- the keeper starts again
					local keeper = keeperFor(other)
					letGo()
					route = nil
					if keeper then
						give(keeper)
					end
					scripted = false
				end
			end
		end
		updateStats()
		if not skipping then
			task.wait(speed.minute)
		end
	end

	--------------------------------------------------------
	-- Full time
	--------------------------------------------------------
	score.home, score.away = result.homeGoals, result.awayGoals
	scoreT.Text = score.home .. " - " .. score.away
	clockT.Text = "FULL TIME"
	playSound("fullTime")
	local verdict, vcol = "A DRAW", THEME.draw
	if result.homeGoals > result.awayGoals then
		verdict, vcol = "YOU WON!", THEME.good
	elseif result.homeGoals < result.awayGoals then
		verdict, vcol = "YOU LOST", THEME.bad
	end
	local pay = string.format("+%d coins%s", result.coinsEarned,
		(result.gateMoney or 0) > 0 and string.format(" (including %d gate money)", result.gateMoney) or "")
	local final = string.format("%s %d - %d %s", result.home, result.homeGoals, result.awayGoals, result.away)
	say("", string.format("FULL TIME  %d - %d", score.home, score.away), nil, THEME.accent)
	lineUp()
	caption(final, pay, vcol, vcol)
	-- whoever scored the most gets his picture up at the end
	local star, starSide, most = nil, nil, 0
	for _, side in ipairs({ "home", "away" }) do
		local goals = {}
		for _, g in ipairs(scorers[side]) do
			goals[g.name] = (goals[g.name] or 0) + 1
			if goals[g.name] > most then
				star, starSide, most = g.name, side, goals[g.name]
			end
		end
	end
	spotlight(star and "TOP SCORER" or "FULL TIME", star, starSide)
	applyState(result.state)
	normalB.Visible = false
	fastB.Visible = false
	skipB.Visible = false
	goB.Text = "CONTINUE"
	goB.Visible = true
	locked = false
	goB.MouseButton1Click:Connect(function()
		show("CLUB")
	end)

	local won = result.homeGoals > result.awayGoals
	if won then
		playSound("ourGoal")
	end
	local f = bigMoment(content, W, controlsY - 4, {
		title = verdict,
		color = vcol,
		flash = won and Color3.fromRGB(255, 240, 170) or vcol,
		party = won and { homeColor, rgb(myClub.kit.trim), Color3.new(1, 1, 1), THEME.good } or nil,
		lines = {
			{ final, PHONE and 22 or 36 },
			{ pay, PHONE and 18 or 26, THEME.accent },
		},
	})
	-- then clear the way, so the stats and key moments can be read
	task.delay(5, function()
		f:Destroy()
	end)
end

------------------------------------------------------------
-- PACKS: open them here, the cards are the treat
------------------------------------------------------------
screens.PACKS = function()
	title(content, "PACKS")
	local panel
	if PHONE then
		local pw = math.floor(CW * 0.64)
		panel = box(content, 8, 38, pw, CH - 46, THEME.panel)
		picture(content, PACK_IMAGE, pw + 16, 8, CW - pw - 24, CH - 16, "PackArt")
	else
		panel = box(content, 24, 56, 500, 300, THEME.panel)
		picture(content, PACK_IMAGE, 620, 50, 350, 525, "PackArt")
	end
	local pw = panel.Size.X.Offset
	local bw = math.floor((pw - 60) / 2)
	text(panel, string.format("You have %d pack%s to open.", packs, packs == 1 and "" or "s"), 20, PHONE and 10 or 20, pw - 40, 40, PHONE and 20 or 22, THEME.text, Enum.Font.GothamBlack)
	text(panel, string.format("Coins: %d", coins), 20, PHONE and 48 or 64, pw - 40, 30, 18, THEME.dim, Enum.Font.GothamBold)
	local by = PHONE and 88 or 110
	local openB = btn(panel, "OPEN A PACK", 20, by, bw, 60, packs > 0 and THEME.accent or THEME.panel2, PHONE and 18 or 20, packs > 0 and THEME.header or THEME.dim)
	local buyB = btn(panel, "BUY A PACK\n" .. packPrice .. " coins", 40 + bw, by, bw, 60, coins >= packPrice and Color3.fromRGB(200, 80, 200) or THEME.panel2, 16,
		coins >= packPrice and THEME.text or THEME.dim)
	local msg = text(panel, "A free pack for every hour you play.", 20, by + 76, pw - 40, 50, 16, THEME.dim)
	openB.MouseButton1Click:Connect(function()
		if packs > 0 and not locked then
			show("OPENING")
		end
	end)
	buyB.MouseButton1Click:Connect(function()
		local ok, state = pcall(function()
			return BuyPackRemote:InvokeServer()
		end)
		if ok and state then
			applyState(state)
			show("PACKS")
		else
			msg.Text = "Not enough coins yet. Win some matches!"
			msg.TextColor3 = THEME.draw
		end
	end)
end

-- Shrink the back of the card to a thin line, then open out the front
local function flipOver(back, front)
	local shut = TweenService:Create(back, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromScale(0, 1) })
	shut:Play()
	shut.Completed:Wait()
	back:Destroy()
	front.Visible = true
	TweenService:Create(front, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) }):Play()
end

screens.OPENING = function()
	locked = true
	local ok, result = pcall(function()
		return OpenPackRemote:InvokeServer()
	end)
	if not ok or not result then
		locked = false
		show("PACKS")
		return
	end
	applyState(result.state)
	title(content, "PACK OPENED!")
	-- five cards in a row, as big as the screen allows
	local cardW = math.min(180, math.floor((CW - 80) / 5), math.floor((CH - 130) / 1.444))
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(CW, 300)
	row.Position = UDim2.fromOffset(0, PHONE and 42 or 90)
	row.Parent = content
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 14)
	layout.Parent = row
	local flips = {}
	for i, pulled in ipairs(result.cards) do
		local entry = Data.BY_KEY[pulled.key]
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(cardW, math.floor(cardW * 1.444))
		holder.LayoutOrder = i
		holder.Parent = row
		local card = makeCard(entry, pulled.shiny)
		card.Parent = holder
		local pop = Instance.new("UIScale")
		pop.Scale = 0
		pop.Parent = holder
		local tag
		if pulled.isNew then
			tag = label(holder, "NEW!", UDim2.fromOffset(70, 26), UDim2.new(0.5, -35, 1, 4), Color3.fromRGB(90, 255, 140))
			outline(tag)
		end
		if CARD_BACK_IMAGE ~= "" then
			-- dealt face down; the front waits behind it, closed up
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromScale(0.5, 0.5)
			card.Size = UDim2.fromScale(0, 1)
			card.Visible = false
			if tag then
				tag.Visible = false
			end
			local back = Instance.new("ImageLabel")
			back.Name = "CardBack"
			back.BackgroundTransparency = 1
			back.AnchorPoint = Vector2.new(0.5, 0.5)
			back.Position = UDim2.fromScale(0.5, 0.5)
			back.Size = UDim2.fromScale(1, 1)
			back.Image = CARD_BACK_IMAGE
			back.ScaleType = Enum.ScaleType.Stretch
			back.Parent = holder
			table.insert(flips, { back = back, card = card, tag = tag })
		end
		TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		task.wait(CARD_BACK_IMAGE ~= "" and 0.12 or REVEAL_DELAY)
	end
	if #flips > 0 then
		task.wait(0.5)
	end
	for _, f in ipairs(flips) do
		flipOver(f.back, f.card)
		if f.tag then
			f.tag.Visible = true
		end
		task.wait(REVEAL_DELAY)
	end
	locked = false
	local again = btn(content, packs > 0 and "OPEN ANOTHER" or "DONE", CW / 2 - 110, CH - (PHONE and 50 or 90), 220, PHONE and 44 or 50, THEME.accent, 18, THEME.header)
	again.MouseButton1Click:Connect(function()
		show(packs > 0 and "OPENING" or "PACKS")
	end)
end

------------------------------------------------------------
-- GROUND: upgrade your stadium with coins
------------------------------------------------------------
screens.GROUND = function()
	title(content, "YOUR GROUND")
	local closeHint = "Close this window and walk round your ground to see it."
	local msg
	-- how many turned up, which goes by how good your picked team is
	local folder = workspace:FindFirstChild("Grounds")
	local home = folder and folder:FindFirstChild("Ground_" .. localPlayer.UserId)
	local fans = home and string.format("%d / %d", home:GetAttribute("Attendance") or 0, home:GetAttribute("Capacity") or 0) or "-"
	if not PHONE then
		text(content, "FANS  " .. fans, CW - 324, 10, 300, 36, 19, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end
	if PHONE then
		msg = text(content, string.format("Fans: %s    Coins: %d    +%d a match", fans, coins, gateMoney), 150, 4, CW - 162, 30, 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	else
		text(content, string.format("Coins: %d     Gate money now: +%d coins every home match", coins, gateMoney), 24, 44, 900, 24, 15, THEME.dim, Enum.Font.GothamBold)
		msg = text(content, closeHint, 24, CH - 40, 900, 28, 15, THEME.dim, Enum.Font.GothamBold)
	end
	local list = PHONE and scroller(content, 8, 38, CW - 12, CH - 42) or content
	if PHONE then
		list:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
	end
	for i, u in ipairs(upgrades) do
		local w = PHONE and CW - 24 or CW - 48
		local panel = box(list, 24, 80 + (i - 1) * 118, w, PHONE and 92 or 106, THEME.panel, "Upgrade_" .. u.id)
		panel.LayoutOrder = i
		local x = PHONE and 12 or 20
		text(panel, string.upper(u.name), x, PHONE and 4 or 8, PHONE and w - 170 or 400, PHONE and 26 or 30, PHONE and 17 or 20, THEME.accent, Enum.Font.GothamBlack)
		-- level pips
		for k = 1, u.max do
			local pip = box(panel, x + (k - 1) * 30, PHONE and 34 or 44, 24, PHONE and 12 or 14, k <= u.level and THEME.good or THEME.panel2)
			corner(pip, 3)
		end
		if PHONE then
			text(panel, u.cost and "Next: " .. u.next or u.perk, x, 50, w - 170, 38, 14, THEME.text)
		else
			text(panel, u.perk, 20, 66, 560, 30, 14, THEME.dim)
		end
		local bx, by, bw, bh = w - 230, 28, 210, 50
		if PHONE then
			bx, by, bw, bh = w - 148, 20, 138, 52
		end
		if u.cost then
			if not PHONE then
				text(panel, "Next: " .. u.next, 440, 10, 380, 50, 16, THEME.text, Enum.Font.GothamBold)
			end
			local afford = coins >= u.cost
			local b = btn(panel, string.format(PHONE and "BUILD\n%d coins" or "BUILD  %d coins", u.cost), bx, by, bw, bh,
				afford and THEME.accent or THEME.panel2, 16, afford and THEME.header or THEME.dim)
			b.Name = "Build_" .. u.id
			b.MouseButton1Click:Connect(function()
				local ok, state = pcall(function()
					return BuyUpgradeRemote:InvokeServer(u.id)
				end)
				if ok and state then
					applyState(state)
					show("GROUND")
				else
					msg.Text = PHONE and "Not enough coins yet!" or "Not enough coins yet. Win some matches!"
					msg.TextColor3 = THEME.draw
				end
			end)
		else
			text(panel, "FULLY BUILT", bx, by, bw, bh, 18, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end
	end
end

------------------------------------------------------------
-- STICKER BOOK
------------------------------------------------------------
screens.BOOK = function()
	title(content, string.format("STICKER BOOK   %d / %d", collectedCount(), #ALL))
	if not PHONE then
		picture(content, BOOK_IMAGE, CW - 60, 3, 32, 46, "BookIcon")
	end
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromOffset(CW - 24, CH - (PHONE and 40 or 60))
	scroll.Position = UDim2.fromOffset(12, PHONE and 36 or 52)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 8
	scroll.Parent = content
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(144, 208)
	grid.CellPadding = UDim2.fromOffset(12, 30)
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll
	local order = 0
	local waiting = {}
	avatarQueue = waiting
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
	avatarQueue = nil
	buildAsSeen(scroll, waiting)
	if order == 0 then
		text(content, "No stickers yet. Go to PACKS and open one!", 24, 120, 600, 40, 18, THEME.dim, Enum.Font.GothamBold)
		picture(content, BOOK_IMAGE, 660, 70, 330, 495, "BookArt")
	end
end

------------------------------------------------------------
-- THE MENU
------------------------------------------------------------
local MENU = {
	{ "CLUB", "CLUB" },
	{ "SQUAD", "SQUAD" },
	{ "TACTICS", "TACTICS" },
	{ "PLAY MATCH", "PLAY" },
	{ "GROUND", "GROUND" },
	{ "PACKS", "PACKS" },
	{ "STICKER BOOK", "BOOK" },
}
for i, m in ipairs(MENU) do
	local b = btn(sidebar, m[1], 12, 16 + (i - 1) * 56, 176, 46, THEME.panel2, 17)
	b.Name = "Menu" .. m[2]
	menuButtons[m[2]] = b
	menuOrder[i] = b
	b.MouseButton1Click:Connect(function()
		if locked then
			return
		end
		show(m[2])
	end)
end
menuExtras.logo = picture(sidebar, LOGO_IMAGE, 27, 412, 146, 146, "Logo")
menuExtras.footer = text(sidebar, "Football Sticker Game", 12, DESK_H - 60 - 40, 176, 30, 12, THEME.dim, Enum.Font.Gotham, Enum.TextXAlignment.Center)

closeB.MouseButton1Click:Connect(function()
	if not locked then -- stay put while a pack or match is playing out
		setWindowOpen(false)
	end
end)

------------------------------------------------------------
-- NOTICES: little messages in the corner, even with the window shut
------------------------------------------------------------
local noticeGui = Instance.new("ScreenGui")
noticeGui.Name = "Notices"
noticeGui.ResetOnSpawn = false
noticeGui.DisplayOrder = 5
noticeGui.Parent = playerGui
local function notice(message)
	local f = Instance.new("Frame")
	f.Name = "Notice"
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -16, 0, 16)
	f.Size = UDim2.fromOffset(380, 90)
	f.BackgroundColor3 = THEME.header
	f.BorderSizePixel = 0
	f.Parent = noticeGui
	corner(f, 8)
	local t = text(f, message, 12, 6, 356, 78, 16, THEME.text, Enum.Font.GothamBold)
	t.Name = "NoticeText"
	task.delay(7, function()
		f:Destroy()
	end)
end
NoticeEvent.OnClientEvent:Connect(notice)

-- Walking up to your own sign opens the manager window
OpenManagerEvent.OnClientEvent:Connect(function()
	setWindowOpen(true)
	if not locked then
		show("CLUB")
	end
end)

-- You challenged someone's ground: watch the match
ChallengeResultEvent.OnClientEvent:Connect(function(result)
	if locked then
		notice(string.format("Challenge result: %s %d - %d %s", result.home, result.homeGoals, result.awayGoals, result.away))
		applyState(result.state)
		return
	end
	setWindowOpen(true)
	show("MATCH", result)
end)

-- On your own ground's sign show "Manage", on everyone else's "Challenge"
local function tidyPrompts()
	local folder = workspace:FindFirstChild("Grounds")
	if not folder then
		return
	end
	for _, model in ipairs(folder:GetChildren()) do
		local sign = model:FindFirstChild("ClubSign")
		if sign then
			local mine = model:GetAttribute("OwnerUserId") == localPlayer.UserId
			local challengeP = sign:FindFirstChild("ChallengePrompt")
			local manageP = sign:FindFirstChild("ManagePrompt")
			if challengeP then
				challengeP.Enabled = not mine
			end
			if manageP then
				manageP.Enabled = mine
			end
		end
	end
end
openB.MouseButton1Click:Connect(function()
	setWindowOpen(true)
end)
relayout()
setWindowOpen(true)

------------------------------------------------------------
-- STARTING UP: get your save from the server
------------------------------------------------------------
StateChanged.OnClientEvent:Connect(function(state)
	applyState(state)
end)
refreshHeader()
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
	show("CLUB")
end)

-- count down to the next free pack, and keep the board fitted to the screen
task.spawn(function()
	while true do
		task.wait(1)
		secondsToNext -= 1
		refreshHeader()
		if relayout() and currentScreen then
			show(currentScreen)
		end
		tidyPrompts()
	end
end)

------------------------------------------------------------
-- THE CROWD: one fan in five jumps up and down, in waves. Only done on your
-- own screen, and only near you, so it costs the server nothing.
------------------------------------------------------------
do
	local grounds = workspace:WaitForChild("Grounds")
	local CHEERERS = { CheerShirt = true, CheerHead = true, CheerCap = true }
	local resting = {} -- part -> where it sits when it's sitting down
	local function track(p)
		if CHEERERS[p.Name] then
			resting[p] = p.CFrame
		end
	end
	grounds.DescendantAdded:Connect(track)
	grounds.DescendantRemoving:Connect(function(p)
		resting[p] = nil
	end)
	for _, p in ipairs(grounds:GetDescendants()) do
		track(p)
	end
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.08 or not workspace.CurrentCamera or GuiService.ReducedMotionEnabled then
			return
		end
		elapsed = 0
		local eye = workspace.CurrentCamera.CFrame.Position
		local t = os.clock() * 5
		local parts, frames = {}, {}
		for p, rest in pairs(resting) do
			local pos = rest.Position
			if (pos - eye).Magnitude < 190 then
				local rise = math.max(0, math.sin(t + pos.X * 0.16 + pos.Z * 0.21)) ^ 4
				table.insert(parts, p)
				table.insert(frames, rest + Vector3.new(0, 0.65 * rise, 0))
			end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end
