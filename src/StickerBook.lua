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
local CARD_IMAGE = ""
local RARE_IMAGE = ""
local CREST_IMAGES={A="",B="",C="",D=""}

-- Where things sit on the artwork, as fractions of the card
-- (x, y = top-left corner; w, h = width and height).
-- If the player or text lands in the wrong spot, nudge these.
local LAYOUT = {
	badge = { x = 0.056, y = 0.042, w = 0.112, h = 0.075 },
	club = { x = 0.19, y = 0.051, w = 0.74, h = 0.058 },
	picture = { x = 0.045, y = 0.13, w = 0.91, h = 0.57 },
	rare = { x = 0.716, y = 0.143, w = 0.222, h = 0.05 },
	position = { x = 0.06, y = 0.733, w = 0.23, h = 0.046 },
	stars = { x = 0.33, y = 0.727, w = 0.6, h = 0.058 },
	name = { x = 0.07, y = 0.808, w = 0.86, h = 0.058 },
	stats = { x = 0.06, y = 0.9, w = 0.88, h = 0.04 },
}

------------------------------------------------------------
-- SERVICES AND DATA
------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local MatchDay=require(ReplicatedStorage:WaitForChild("MatchDay"))
local soundIds={announcement="",whistle="",cheer="",chant=""}
local manager={}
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
local SecondHalfRemote = remotes:WaitForChild("SecondHalf")
local BuyPackRemote = remotes:WaitForChild("BuyPack")
local BuyUpgradeRemote = remotes:WaitForChild("BuyUpgrade")
local OpenManagerEvent = remotes:WaitForChild("OpenManager")
local ChallengeResultEvent = remotes:WaitForChild("ChallengeResult")
local NoticeEvent = remotes:WaitForChild("Notice")

------------------------------------------------------------
local CardPlayer=require(ReplicatedStorage:WaitForChild("CardPlayer"))
local Crests=require(ReplicatedStorage:WaitForChild("ClubCrests"))
local buildAvatar=CardPlayer.mount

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
	Crests.mount(badge,entry.club,CREST_IMAGES)
	local clubName = label(bar, string.upper(entry.club.name), UDim2.fromScale(0.76, 0.8), UDim2.fromScale(0.22, 0.1))
	clubName.TextXAlignment = Enum.TextXAlignment.Center

	if shiny then
		local rare = label(inner, "RARE", UDim2.fromScale(0.3, 0.08), UDim2.fromScale(0.67, 0.17), Color3.fromRGB(255, 220, 60))
		rare.ZIndex=5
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
	local pill = label(inner, Data.roleOf(p), UDim2.fromScale(0.22, 0.08), UDim2.fromScale(0.04, 0.715))
	pill.BackgroundTransparency = 0
	pill.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
	corner(pill, 8)
	local stars = label(inner, string.rep("★", entry.stars), UDim2.fromScale(0.68, 0.08), UDim2.fromScale(0.29, 0.715), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Center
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
	Crests.mount(badge,entry.club,CREST_IMAGES)

	local clubName = label(slot(card, "club"), string.upper(entry.club.name), UDim2.fromScale(1, 1), UDim2.new())
	clubName.TextXAlignment = Enum.TextXAlignment.Center
	outline(clubName)

	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Parent = slot(card, "picture")
	buildAvatar(view, entry)

	label(slot(card, "position"), Data.roleOf(p), UDim2.fromScale(1, 1), UDim2.new())
	local stars = label(slot(card, "stars"), string.rep("★", entry.stars), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Center
	outline(stars)
	label(slot(card, "name"), string.upper(p.name), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(15, 25, 60))

	local statText = p.pos == "GK" and string.format("SAVING %d", p.ovr)
		or string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)
	local statLabel = label(slot(card, "stats"), statText, UDim2.fromScale(1, 1), UDim2.new(), Color3.new(1, 1, 1), Enum.Font.GothamBold)
	outline(statLabel)

	if shiny then
		local rare = label(slot(card, "rare"), "RARE", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 220, 60))
		rare.ZIndex=5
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

local function baseCard(entry, shiny, size)
	if CARD_IMAGE ~= "" then
		return makeImageCard(entry, shiny, size)
	end
	return makeBuiltCard(entry, shiny, size)
end

local function makeCard(entry,shiny,size)
	local card=baseCard(entry,shiny,size)
	if entry.edition then
		local tag=label(card,entry.edition,UDim2.fromScale(.84,.085),UDim2.fromScale(.08,.59),Color3.fromRGB(255,226,96))
		tag.BackgroundTransparency=.08
		tag.BackgroundColor3=Color3.fromRGB(44,27,90)
		tag.ZIndex=6
		corner(tag,5)
	end
	return card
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

-- Everything is laid out on a 1280 x 660 board, scaled to fit the screen
local APP_W, APP_H = 1280, 660
local app = Instance.new("Frame")
app.Name = "App"
app.Size = UDim2.fromOffset(APP_W, APP_H)
app.AnchorPoint = Vector2.new(0.5, 0.5)
app.Position = UDim2.fromScale(0.5, 0.5)
app.BackgroundTransparency = 1
app.Parent = gui
local fit = Instance.new("UIScale")
fit.Parent = app
local function refit()
	local vp = workspace.CurrentCamera.ViewportSize
	fit.Scale = math.clamp(math.min((vp.X - 10) / APP_W, (vp.Y - 70) / APP_H), 0.3, 2)
end
refit()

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

local function title(parent, s)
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
local Badge=require(ReplicatedStorage:WaitForChild("BadgeDesigner"))
local clubMark,clubKey
local clubLabel = text(header, string.upper(Data.MY_TEAM_NAME), 68, 0, 365, 60, 28, THEME.accent, Enum.Font.GothamBlack)
local statusLabel = text(header, "", 440, 0, 760, 60, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
local closeB = btn(header, "✕", APP_W - 52, 10, 40, 40, THEME.bad, 20)
closeB.Name = "CloseManager"

local sidebar = box(app, 0, 60, 200, APP_H - 60, THEME.panel, "Menu")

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
openStroke.Parent = openB
local content = box(app, 200, 60, APP_W - 200, APP_H - 60, THEME.bg, "Content")
content.ClipsDescendants = true
local CW, CH = APP_W - 200, APP_H - 60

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
local injuries = {} -- sticker key -> matches still to miss
local fitness = {} -- sticker key -> fitness 0 to 100 (missing means fully fit)
local function fitOf(key)
	return math.floor(fitness[key] or 100)
end
local function fitColour(fit)
	return fit >= 80 and Color3.fromRGB(80, 200, 110) or fit >= 60 and Color3.fromRGB(230, 170, 60) or Color3.fromRGB(220, 80, 80)
end
local sellPrices = { 2, 4, 7, 12, 20 }

local function collectedCount()
	local n = 0
	for _ in pairs(collection) do
		n += 1
	end
	return n
end

local function refreshHeader()
	local left = math.max(0, secondsToNext)
	statusLabel.Text = string.format("COINS  %d     PACKS  %d     FREE PACK IN  %d:%02d     P %d  W %d  D %d  L %d%s",
		coins, packs, math.floor(left / 60), math.floor(left % 60), record.played, record.won, record.drawn, record.lost,
		saving and "" or "     (NOT SAVING!)")
end

local function applyState(state)
	if not state then
		return
	end
	manager=state
	local style=Data.style(state.style)
	local design=Badge.key(style)
	if design~=clubKey then
		if clubMark then clubMark:Destroy() end
		clubMark=Badge.mount(header,style,10,6,48)
		clubKey=design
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
	injuries = state.injuries or {}
	fitness = state.fitness or {}
	sellPrices = state.sellPrices or sellPrices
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

local function setTeam(formation, slots, style)
	local ok, state = pcall(function()
		return SetTeamRemote:InvokeServer(formation, slots, style or (team and team.style))
	end)
	if ok and state then
		applyState(state)
		return true
	end
	return false
end

local menuButtons = {}
local currentScreen = nil
local screens = {}
local action
local kitOrbit

local function setWindowOpen(open)
	gui.Enabled = open
	backdrop.Enabled = open
	openGui.Enabled = not open
end

local function show(name, ...)
	kitOrbit=nil
	content:ClearAllChildren()
	currentScreen = name
	for n, b in pairs(menuButtons) do
		local active = n == name or (n=="DESIGN" and (name=="BADGES" or name=="KITS")) or (n=="BOOK" and name=="ALBUM")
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
	local info = box(content, 24, 56, 500, 520, THEME.panel)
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
	for i, l in ipairs(lines) do
		local y = 20 + (i - 1) * 52
		text(info, l[1], 24, y, 220, 40, 18, THEME.dim, Enum.Font.GothamBold)
		text(info, l[2], 240, y, 240, 40, 20, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end

	local groundPanel = box(content, 548, 56, 508, 220, THEME.panel)
	text(groundPanel, "YOUR GROUND", 20, 10, 400, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	local built = {}
	for _, u in ipairs(upgrades) do
		table.insert(built, string.format("%s %d/%d", u.name, u.level, u.max))
	end
	text(groundPanel, table.concat(built, "\n"), 20, 46, 300, 110, 15, THEME.text, Enum.Font.GothamBold)
	text(groundPanel, string.format("Gate money: +%d coins\nevery home match", gateMoney), 320, 46, 170, 60, 15, THEME.good, Enum.Font.GothamBold)
	local toGround = btn(groundPanel, "UPGRADE GROUND", 20, 166, 200, 40, THEME.accent, 15, THEME.header)
	toGround.MouseButton1Click:Connect(function()
		show("GROUND")
	end)

	local results = box(content, 548, 292, 508, 284, THEME.panel)
	text(results, "RECENT RESULTS", 20, 10, 400, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	if #history == 0 then
		text(results, "No matches yet. Pick an opponent in PLAY MATCH.", 20, 50, 470, 40, 16, THEME.dim)
	end
	for i, h in ipairs(history) do
		if i > 6 then
			break
		end
		local y = 44 + (i - 1) * 38
		local res, col = "D", THEME.draw
		if h.scored > h.conceded then
			res, col = "W", THEME.good
		elseif h.scored < h.conceded then
			res, col = "L", THEME.bad
		end
		local badge = box(results, 20, y + 4, 30, 30, col)
		corner(badge, 4)
		text(badge, res, 0, 0, 30, 30, 18, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		text(results, string.format("%d - %d   v %s", h.scored, h.conceded, h.opponent), 64, y, 420, 38, 17, THEME.text, Enum.Font.GothamBold)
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
	{ title = "FIT", key = "fit", w = 54 },
	{ title = "XI", key = "xi", w = 40 },
}
local POS_ORDER = { GK = 1, LB = 2, CB = 3, RB = 4, LM = 5, CM = 6, RM = 7, LW = 8, ST = 9, RW = 10 }

local function valueOf(e, key)
	local p = e.player
	if key == "name" then
		return p.name
	elseif key == "club" then
		return e.club.name
	elseif key == "pos" then
		return POS_ORDER[Data.roleOf(p)] or 11
	elseif key == "xi" then
		return inTeam(e.key) and 1 or 0
	elseif key == "fit" then
		return fitOf(e.key)
	end
	if p.pos == "GK" and key ~= "ovr" then
		return -1
	end
	return p[key]
end

screens.SQUAD = function()
	title(content, "SQUAD")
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
	text(content, string.format("%d players. Tap a column to sort, tap a player to see his kit or sticker.  ✚ = injured", #owned), 24, 44, 800, 24, 14, THEME.dim)

	local tableW = 0
	for _, c in ipairs(COLUMNS) do
		tableW += c.w
	end
	local head = box(content, 24, 72, tableW, 30, THEME.header)
	local x = 0
	for _, c in ipairs(COLUMNS) do
		local h = btn(head, c.title .. (squadSort == c.key and " ▼" or ""), x, 0, c.w, 30, THEME.header, 14)
		h.TextXAlignment = Enum.TextXAlignment.Left
		h.MouseButton1Click:Connect(function()
			squadSort = c.key
			show("SQUAD")
		end)
		x += c.w
	end

	local preview = box(content, 24 + tableW + 24, 72, CW - tableW - 72, 470, THEME.panel)
	text(preview, "Tap a player", 0, 200, CW - tableW - 72, 30, 16, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)

	local list = scroller(content, 24, 102, tableW + 10, CH - 120)
	for i, e in ipairs(owned) do
		local p = e.player
		local r = Instance.new("TextButton")
		r.Size = UDim2.fromOffset(tableW, 28)
		r.BackgroundColor3 = i % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.AutoButtonColor = true
		r.LayoutOrder = i
		r.Parent = list
		local isGK = p.pos == "GK"
		local values = {
			(injuries[e.key] and "✚ " or "") .. p.name, e.club.name, Data.roleOf(p),
			isGK and "-" or tostring(p.att), isGK and "-" or tostring(p.def), isGK and "-" or tostring(p.pas),
			tostring(p.ovr), fitOf(e.key) .. "%", inTeam(e.key) and "✓" or "",
		}
		local cx = 0
		for k, c in ipairs(COLUMNS) do
			local t = text(r, values[k], cx + 6, 0, c.w - 8, 28, 14, k == 1 and THEME.text or THEME.dim, k == 1 and Enum.Font.GothamBold or Enum.Font.Gotham)
			t.TextWrapped = false
			cx += c.w
		end
  r.Name="SquadPlayer_"..e.key
  r.MouseButton1Click:Connect(function()
   local width=CW-tableW-72
   local function toggle(parent,name,label,run)
    local b=btn(parent,label,12,410,width-24,36,THEME.panel2,16)
    b.Name=name
    b.Activated:Connect(run)
   end
   local selected=inTeam(e.key)
   local function sticker()
    preview:ClearAllChildren()
    local rec=collection[e.key]
    local holder=box(preview,18,8,width-36,selected and 395 or 435,THEME.panel)
    holder.BackgroundTransparency=1
    makeCard(e,rec~=nil and rec.shiny>0).Parent=holder
   end
   if not selected then sticker() return end
   local function clubKit(message)
    preview:ClearAllChildren()
    local style=Data.style(manager.style)
    local shape=Data.parseFormation(team.formation)
    local keeper=Data.lineFor(shape,selected)=="GK"
    local strip=Data.strip(style,keeper and "keeper" or "home")
    text(preview,p.name,10,8,width-20,34,19,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
    local number=(manager.shirtNumbers or {})[selected] or selected
    text(preview,(keeper and "YOUR GOALKEEPER KIT" or "YOUR HOME KIT").."   /   #"..number,10,44,width-20,26,14,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
    local view=Instance.new("ViewportFrame")
    view.Name="SquadKitPreview"
    view.Size=UDim2.fromOffset(width-20,238)
    view.Position=UDim2.fromOffset(10,78)
    view.BackgroundTransparency=1
    view.Parent=preview
    buildAvatar(view,e,{kit=strip,keeper=keeper,pose="stand",ball=false,crest=Badge.rects(style,12),crestSamples=12})
    local input=Instance.new("TextBox")
    input.Name="ShirtNumberInput"
    input.Size=UDim2.fromOffset(64,36)
    input.Position=UDim2.fromOffset(12,332)
    input.BackgroundColor3=THEME.panel2
    input.TextColor3=THEME.text
    input.TextSize=18
    input.Text=tostring(number)
    input.ClearTextOnFocus=false
    input.Parent=preview
    local save=btn(preview,"ASSIGN NUMBER",84,332,width-96,36,THEME.panel2,15)
    save.Name="SaveShirtNumber"
    save.Activated:Connect(function()
     if not locked then
      local value=tonumber(input.Text)
      local reply=action("shirtNumber",{key=e.key,number=value})
      clubKit(reply.message)
     end
    end)
    text(preview,message or "Choose 1–99.",12,373,width-24,33,13,THEME.dim)
    toggle(preview,"ShowOriginalSticker","VIEW ORIGINAL STICKER",function()
     sticker()
     toggle(preview,"ShowClubKit","BACK TO CLUB KIT",function() clubKit() end)
    end)
   end
   clubKit()
  end)
	end
end

------------------------------------------------------------
-- TACTICS: formation on a pitch, tap a player to swap him
------------------------------------------------------------
-- How strong the picked team is in each area, with out-of-position men cut by 25%
local JOBS = {
	DEF = { att = 0.10, pas = 0.25, def = 1.00 },
	MID = { att = 0.30, pas = 1.00, def = 0.30 },
	FWD = { att = 1.00, pas = 0.25, def = 0.10 },
}
local function teamRatings(slots, shape)
	local sum = { att = 0, pas = 0, def = 0 }
	local weight = { att = 0, pas = 0, def = 0 }
	local keeper = 0
	for i, key in ipairs(slots) do
		local p = Data.BY_KEY[key].player
		local role = Data.roleFor(shape, i)
		local k = Data.roleFit(Data.roleOf(p), role)
		if role == "GK" then
			keeper = p.pos == "GK" and p.ovr or p.ovr * k
		else
			local jobs = JOBS[Data.ROLE_LINE[role]]
			for stat, w in pairs(jobs) do
				sum[stat] += w * p[stat] * k
				weight[stat] += w
			end
		end
	end
	return {
		ATTACK = sum.att / math.max(1, weight.att),
		MIDFIELD = sum.pas / math.max(1, weight.pas),
		DEFENCE = sum.def / math.max(1, weight.def),
		KEEPER = keeper,
	}
end

local STYLE_COLOURS = { ATTACK = THEME.bad, NEUTRAL = THEME.draw, DEFEND = THEME.good }

screens.TACTICS = function(pickSlot)
	if not team then
		return
	end
	title(content, "TACTICS")
	local shape = Data.parseFormation(team.formation)
	local style = Data.cleanStyle(team.style)

	-- formation picker
	local prev = btn(content, "◀", 180, 10, 40, 36)
	text(content, team.formation, 222, 10, 100, 36, 22, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local nextB = btn(content, "▶", 324, 10, 40, 36)
	local auto = btn(content, "AUTO PICK", 376, 10, 130, 36, THEME.accent, 16, THEME.header)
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

	-- playing style: Attack beats Neutral, Neutral beats Defend, Defend beats Attack
	text(content, "STYLE", 530, 10, 70, 36, 15, THEME.dim, Enum.Font.GothamBold)
	for n, name in ipairs(Data.STYLES) do
		local on = name == style
		local b = btn(content, name, 596 + (n - 1) * 130, 10, 122, 36, on and STYLE_COLOURS[name] or THEME.panel2, 16, on and THEME.header or THEME.text)
		b.Name = "Style" .. name
		b.MouseButton1Click:Connect(function()
			setTeam(team.formation, team.slots, name)
			show("TACTICS", pickSlot)
		end)
	end
	text(content, Data.STYLE_ABOUT[style], 24, 50, CW - 48, 22, 15, STYLE_COLOURS[style], Enum.Font.GothamBold)

	-- the pitch, attacking upwards
	local PW, PH = 440, 500
	local pitch = box(content, 24, 80, PW, PH, THEME.pitch, "Pitch")
	box(pitch, 0, PH / 2 - 1, PW, 2, THEME.pitchLine)
	box(pitch, PW / 2 - 70, PH - 70, 140, 2, THEME.pitchLine)
	box(pitch, PW / 2 - 70, 68, 140, 2, THEME.pitchLine)
	local ROW_Y = { GK = PH - 48, DEF = PH - 160, MID = PH / 2 - 30, FWD = 84 }
	local counts = { GK = 1, DEF = shape.DEF, MID = shape.MID, FWD = shape.FWD }
	local seenInLine = { GK = 0, DEF = 0, MID = 0, FWD = 0 }
	local wrongCount, hurtCount, tiredCount = 0, 0, 0
	local design=Data.style(manager.style)
	local homeStrip,keeperStrip=Data.strip(design,"home"),Data.strip(design,"keeper")
	for i, key in ipairs(team.slots) do
		local line = Data.lineFor(shape, i)
		local role = Data.roleFor(shape, i)
		seenInLine[line] += 1
		local e = Data.BY_KEY[key]
		local p = e.player
		local cx = PW * seenInLine[line] / (counts[line] + 1)
		local wrong = Data.roleOf(p) ~= role
		local hurt = injuries[key]
		if wrong then
			wrongCount += 1
		end
		if hurt then
			hurtCount += 1
		end
		if fitOf(key) < 60 then
			tiredCount += 1
		end
		local roleT = text(pitch, role, cx - 30, ROW_Y[line] - 42, 60, 18, 14, wrong and THEME.bad or THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		outline(roleT)
		local dot = btn(pitch, tostring((manager.shirtNumbers or {})[i] or i), cx - 22, ROW_Y[line] - 22, 44, 44,
			rgb(line=="GK" and keeperStrip.shirt or homeStrip.shirt), 15, THEME.header)
		local c=line=="GK" and keeperStrip.shirt or homeStrip.shirt
  dot.TextColor3=c[1]*.299+c[2]*.587+c[3]*.114>145 and THEME.header or THEME.text
  dot.Name = "Slot" .. i
		corner(dot, 22)
		if pickSlot == i then
			local ring = Instance.new("UIStroke")
			ring.Color = THEME.accent
			ring.Thickness = 3
			ring.Parent = dot
		end
		local surname = string.match(p.name, "(%S+)$") or p.name
		local nameT = text(pitch, (hurt and "✚ " or "") .. surname, cx - 60, ROW_Y[line] + 22, 120, 18, 13, hurt and THEME.bad or THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		outline(nameT)
		dot.MouseButton1Click:Connect(function()
			show("TACTICS", i)
		end)
	end

	-- right-hand side: the team sheet and strength, or the list to pick from
	local SW = CW - PW - 72
	local side = box(content, PW + 48, 80, SW, PH, THEME.panel)
	if not pickSlot then
		text(side, "TEAM SHEET", 16, 6, 300, 28, 18, THEME.accent, Enum.Font.GothamBlack)
		text(side, "Tap a player on the pitch to change him.", 220, 6, SW - 236, 28, 14, THEME.dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)
		for i, key in ipairs(team.slots) do
			local role = Data.roleFor(shape, i)
			local p = Data.BY_KEY[key].player
			local wrong = Data.roleOf(p) ~= role
			local hurt = injuries[key]
			local y = 36 + (i - 1) * 27
			text(side, role, 16, y, 44, 26, 15, wrong and THEME.bad or THEME.accent, Enum.Font.GothamBlack)
			text(side, p.name, 64, y, 300, 26, 15, (wrong or hurt) and THEME.bad or THEME.text, Enum.Font.GothamBold)
			local fit = fitOf(key)
			local note = fit < 100 and string.format("%d   FIT %d%%", p.ovr, fit) or tostring(p.ovr)
			if hurt then
				note = string.format("INJURED (%d)", hurt)
			elseif wrong then
				note = "is a " .. Data.roleOf(p) .. ": -25%"
			end
			text(side, note, SW - 196, y, 180, 26, 14, (wrong or hurt) and THEME.bad or fit < 100 and fitColour(fit) or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		end
		-- strength bars
		local r = teamRatings(team.slots, shape)
		local y0 = 36 + 11 * 27 + 8
		for n, name in ipairs({ "ATTACK", "MIDFIELD", "DEFENCE", "KEEPER" }) do
			local y = y0 + (n - 1) * 24
			text(side, name, 16, y, 100, 22, 13, THEME.dim, Enum.Font.GothamBold)
			local back = box(side, 120, y + 5, SW - 190, 12, THEME.rowB)
			corner(back, 6)
			local value = math.clamp(r[name], 0, 100)
			local fill = box(back, 0, 0, math.max(4, (SW - 190) * value / 100), 12, value >= 75 and THEME.good or value >= 60 and THEME.draw or THEME.bad)
			corner(fill, 6)
			text(side, tostring(math.floor(value + 0.5)), SW - 62, y, 46, 22, 14, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
		end
		if wrongCount > 0 or hurtCount > 0 or tiredCount > 0 then
			local warnings = {}
			if wrongCount > 0 then
				table.insert(warnings, string.format("%d out of position (25%% worse)", wrongCount))
			end
			if hurtCount > 0 then
				table.insert(warnings, string.format("%d injured (a sub will fill in)", hurtCount))
			end
			if tiredCount > 0 then
				table.insert(warnings, string.format("%d tired (rest them, AUTO PICK will)", tiredCount))
			end
			local w = text(content, "⚠ " .. table.concat(warnings, "   "), 24, CH - 22, CW - 48, 20, 14, THEME.bad, Enum.Font.GothamBold)
			w.Name = "TeamWarning"
		end
		return
	end

	local role = Data.roleFor(shape, pickSlot)
	text(side, "PICK A " .. string.upper(Data.ROLE_NAMES[role]) .. " (" .. role .. ")", 16, 8, SW - 120, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	local back = btn(side, "BACK", SW - 96, 8, 80, 30)
	back.MouseButton1Click:Connect(function()
		show("TACTICS")
	end)
	local choices = ownedEntries()
	local function rank(e)
		if injuries[e.key] then
			return 3
		end
		if Data.roleOf(e.player) == role then
			return 0
		end
		return Data.ROLE_LINE[Data.roleOf(e.player)] == Data.ROLE_LINE[role] and 1 or 2
	end
	table.sort(choices, function(a, b)
		local ra, rb = rank(a), rank(b)
		if ra ~= rb then
			return ra < rb
		end
		return a.player.ovr > b.player.ovr
	end)
	local list = scroller(side, 8, 44, SW - 16, PH - 52)
	for n, e in ipairs(choices) do
		local p = e.player
		local at = inTeam(e.key)
		local fits = Data.roleOf(p) == role
		local r = Instance.new("TextButton")
		r.Size = UDim2.fromOffset(SW - 28, 34)
		r.BackgroundColor3 = n % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.LayoutOrder = n
		r.Parent = list
		text(r, starText(e.stars), 8, 0, 80, 34, 13, THEME.accent)
		text(r, p.name, 92, 0, 210, 34, 15, fits and THEME.text or THEME.dim, Enum.Font.GothamBold)
		local here = math.floor(p.ovr * Data.roleFit(Data.roleOf(p), role) + 0.5)
		local note = injuries[e.key] and string.format("INJURED (%d)", injuries[e.key])
			or fits and string.format("%s  %d", Data.roleOf(p), p.ovr)
			or string.format("%s  %d → %d here", Data.roleOf(p), p.ovr, here)
		if not injuries[e.key] and fitOf(e.key) < 100 then
			note = note .. string.format("  FIT %d%%", fitOf(e.key))
		end
		text(r, note .. (at and "  (in team)" or ""), 300, 0, SW - 320, 34, 14, injuries[e.key] and THEME.bad or fits and THEME.good or THEME.dim, Enum.Font.GothamBold)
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

-- Only the selected destination is built. No extra server plots.
screens.TOUR = function(index)
	local builder=require(ReplicatedStorage:WaitForChild("GroundPreview"))
	local club=Data.CLUBS[index]
	local venue=builder.VENUES[club.name]
	title(content,club.name.."   /   "..venue[1])
	local view=Instance.new("ViewportFrame")
	view.Size=UDim2.fromOffset(CW-48,CH-124)
	view.Position=UDim2.fromOffset(24,52)
	view.BackgroundColor3=Color3.fromRGB(152,213,250)
	view.Ambient=Color3.fromRGB(171,176,186)
	view.LightColor=Color3.fromRGB(255,244,218)
	view.LightDirection=Vector3.new(-.4,-1,-.6)
	view.Parent=content
	local camera=Instance.new("Camera")
	camera.FieldOfView=38
	camera.Parent=view
	view.CurrentCamera=camera
	local rating=ReplicatedStorage.GroundPreview:GetAttribute("Rating"..index) or clubRating(club)
	local ground=builder.visit(view,club,rating)
	text(content,string.format("FANS   %d / %d",ground:GetAttribute("Attendance"),ground:GetAttribute("Capacity")),CW-260,4,238,40,17,THEME.accent)
	local a=.44
	local function orbit()
		camera.CFrame=CFrame.lookAt(Vector3.new(200*math.sin(a),159,200*math.cos(a)),Vector3.new(0,4,0))
	end
	orbit()
	local y=CH-58
	local function control(caption,x,w,action)
		btn(content,caption,x,y,w,42,THEME.panel2,16).Activated:Connect(action)
	end
	control("FIXTURES",24,152,function() show("PLAY") end)
	control("PREVIOUS",209,145,function() show("TOUR",(index-2)%#Data.CLUBS+1) end)
	control("NEXT",366,116,function() show("TOUR",index%#Data.CLUBS+1) end)
	text(content,index.." / "..#Data.CLUBS,505,y,110,42,18,THEME.accent)
	control("ROTATE LEFT",CW-396,180,function() a=a-.52 orbit() end)
	control("ROTATE RIGHT",CW-204,180,function() a=a+.52 orbit() end)
end

screens.PLAY = function()
	btn(content,"TOUR GROUNDS",810,390,CW-834,48,THEME.accent,17,THEME.header).Activated:Connect(function() show("TOUR",1) end)
	title(content, "PICK AN OPPONENT")
	local msg = text(content, fixtureMessage ~= "" and fixtureMessage or "Wee local clubs at the top, the giants at the bottom.", 24, 44, 900, 24, 15,
		fixtureMessage ~= "" and THEME.draw or THEME.dim, Enum.Font.GothamBold)
	fixtureMessage = ""
	local head = box(content, 24, 74, 760, 30, THEME.header)
	text(head, "CLUB", 10, 0, 300, 30, 14, THEME.text, Enum.Font.GothamBold)
	text(head, "TACTICS", 330, 0, 140, 30, 14, THEME.text, Enum.Font.GothamBold)
	text(head, "STRENGTH", 470, 0, 140, 30, 14, THEME.text, Enum.Font.GothamBold)
	text(head, "RATING", 640, 0, 100, 30, 14, THEME.text, Enum.Font.GothamBold)
	local clubs = {}
	for _, c in ipairs(Data.CLUBS) do
		table.insert(clubs, { club = c, rating = clubRating(c) })
	end
	table.sort(clubs, function(a, b)
		return a.rating < b.rating
	end)
	local list = scroller(content, 24, 104, 770, CH - 124)
	local starting = false
	for n, c in ipairs(clubs) do
		local r = Instance.new("TextButton")
		r.Name = "Fixture"
		r.Size = UDim2.fromOffset(760, 34)
		r.BackgroundColor3 = n % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.LayoutOrder = n
		r.Parent = list
		local crestBox=box(r,6,2,30,30,rgb(c.club.kit.shirt))
		Crests.mount(crestBox,c.club,CREST_IMAGES)
		text(r, c.club.name, 44, 0, 280, 34, 16, THEME.text, Enum.Font.GothamBold)
		text(r, c.club.formation .. "  " .. (c.club.style or "NEUTRAL"), 330, 0, 140, 34, 15, STYLE_COLOURS[c.club.style or "NEUTRAL"], Enum.Font.GothamBold)
		text(r, starText(Data.starsFor(math.floor(c.rating + 0.5))), 470, 0, 140, 34, 15, THEME.accent)
		text(r, string.format("%.0f", c.rating), 640, 0, 100, 34, 15, THEME.dim)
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
	local side = box(content, 810, 74, CW - 834, 300, THEME.panel)
	text(side, "YOUR TACTICS", 16, 8, 200, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	local myStyle = Data.cleanStyle(team and team.style)
	text(side, (team and team.formation or "4-4-2") .. "  " .. myStyle, 16, 38, CW - 866, 26, 18, STYLE_COLOURS[myStyle], Enum.Font.GothamBlack)
	text(side, "ATTACK beats NEUTRAL\nNEUTRAL beats DEFEND\nDEFEND beats ATTACK\n\nCheck their style and pick yours on the TACTICS screen.\n\nWin +30, draw +10, +5 a goal, +" .. gateMoney .. " gate money. A pack is " .. packPrice .. " coins.", 16, 70, CW - 866, 224, 15, THEME.text, Enum.Font.GothamBold)
end

------------------------------------------------------------
-- MATCH: scoreboard, clock, stats and live commentary
------------------------------------------------------------
local MATCH_SPEEDS = { NORMAL = 0.18, FAST = 0.05 } -- seconds per minute of football
-- How long each line of commentary stays up, so the kids can read it
local READ_TIME = { NORMAL = 2.4, FAST = 1.1 }
local BIG_READ_TIME = { NORMAL = 3.4, FAST = 1.6 } -- goals, injuries, half time
local BREAK_WAIT = 15 -- half time and the team talk carry on by themselves after this

screens.MATCH = function(result)
	locked = true
	-- scoreboard along the top
	local board = box(content, 24, 8, CW - 48, 84, THEME.header, "Scoreboard")
	corner(board, 6)
	text(board, string.upper(result.home), 20, 6, 380, 48, 24, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
	local scoreT = text(board, "0 - 0", (CW - 48) / 2 - 80, 2, 160, 56, 44, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	scoreT.Name = "Score"
	text(board, string.upper(result.away), CW - 48 - 400, 6, 380, 48, 24, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
	local clockT = text(board, "KICK OFF", (CW - 48) / 2 - 100, 54, 200, 26, 18, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	local styles = result.styles or {}
	text(board, string.format("%s  %s", result.homeFormation or "", styles.home or ""), 20, 54, 380, 26, 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	text(board, string.format("%s  %s", result.awayFormation or "", styles.away or ""), CW - 48 - 400, 54, 380, 26, 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Left)

	-- the 3D match in the middle, nice and big
	local VX, VY, VW, VH = 24, 100, CW - 48, CH - 100 - 92
	local scene = MatchDay.start(content, result, soundIds, { VX, VY, VW, VH })

	-- the commentary: one line at a time, big and bold, across the middle
	local band = box(content, VX, VY + VH / 2 - 52, VW, 104, Color3.fromRGB(8, 14, 30), "Commentary")
	band.BackgroundTransparency = 0.2
	band.Visible = false
	local line = text(band, "", 24, 4, VW - 48, 96, 34, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	line.Name = "CommentaryLine"
	local lineStroke = Instance.new("UIStroke")
	lineStroke.Color = Color3.fromRGB(0, 0, 0)
	lineStroke.Thickness = 2
	lineStroke.Parent = line

	-- small stats strip along the bottom
	local statsT = text(content, "", 24, CH - 90, CW - 48, 26, 15, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	statsT.Name = "MatchStats"

	local speedName = "NORMAL"
	local skipping = false
	local paused = false
	local controls = box(content, 24, CH - 60, CW - 48, 52, THEME.bg)
	local normalB = btn(controls, "NORMAL", 0, 6, 120, 40)
	local fastB = btn(controls, "FAST", 130, 6, 120, 40)
	local skipB = btn(controls, "SKIP TO END", 260, 6, 160, 40)
	local goB = btn(controls, "SECOND HALF", CW - 48 - 220, 6, 220, 40, THEME.accent, 16, THEME.header)
	goB.Name = "MatchGo"
	goB.Visible = false
	normalB.MouseButton1Click:Connect(function()
		speedName = "NORMAL"
	end)
	fastB.MouseButton1Click:Connect(function()
		speedName = "FAST"
	end)
	skipB.MouseButton1Click:Connect(function()
		skipping = true
		paused = false
	end)
	goB.MouseButton1Click:Connect(function()
		paused = false
	end)

	-- show a line and keep it up long enough to read
	local shownUntil = 0
	local function say(s, color, big)
		if skipping then
			return
		end
		while os.clock() < shownUntil and not skipping do
			task.wait(0.05)
		end
		band.Visible = true
		line.Text = s
		line.TextColor3 = color or THEME.text
		line.TextSize = big and 40 or 32
		local hold = (big and BIG_READ_TIME or READ_TIME)[speedName]
		shownUntil = os.clock() + hold
	end
	local function waitForGo(caption)
		if skipping then
			return
		end
		goB.Text = caption
		goB.Visible = true
		paused = true
		local started = os.clock()
		while paused and os.clock() - started < BREAK_WAIT do
			task.wait(0.1)
		end
		paused = false
		goB.Visible = false
	end

	local score = { home = 0, away = 0 }
	local st = { home = { shots = 0, onTarget = 0, attacks = 0 }, away = { shots = 0, onTarget = 0, attacks = 0 } }
	local function updateStats()
		local total = math.max(1, st.home.attacks + st.away.attacks)
		local hp = math.floor(100 * st.home.attacks / total + 0.5)
		statsT.Text = string.format("POSSESSION  %d%% - %d%%        SHOTS  %d - %d        ON TARGET  %d - %d",
			hp, 100 - hp, st.home.shots, st.away.shots, st.home.onTarget, st.away.onTarget)
	end
	updateStats()

	-- group the events and possession spells by minute
	local function group(r)
		local events, spells = {}, {}
		for _, ev in ipairs(r.events) do
			events[ev.minute] = events[ev.minute] or {}
			table.insert(events[ev.minute], ev)
		end
		for _, a in ipairs(r.attacks or {}) do
			spells[a.minute] = spells[a.minute] or {}
			table.insert(spells[a.minute], a.side)
		end
		return events, spells
	end
	local byMinute, attacksByMinute = group(result)
	local abandoned = false

	-- HALF TIME: change your style and bring on up to three fresh subs
	local function halfTimeTalk()
		local changes = { style = result.styles and result.styles.home or "NEUTRAL", subs = {} }
		local subsLeft = (result.maxSubs or 3) - (result.subsUsed or 0)
		local touched = false
		local offSlot -- the player you've picked to come off
		local panel = box(content, VX + 12, VY + 6, VW - 24, VH - 12, THEME.panel, "HalfTime")
		corner(panel, 10)
		local function draw()
			panel:ClearAllChildren()
			local PW, PH = VW - 24, VH - 12
			text(panel, string.format("HALF TIME   %d - %d", score.home, score.away), 16, 6, 400, 34, 26, THEME.accent, Enum.Font.GothamBlack)
			-- style
			for n, name in ipairs(Data.STYLES) do
				local on = name == changes.style
				local b = btn(panel, name, PW - 3 * 128 - 12 + (n - 1) * 128, 6, 120, 34, on and STYLE_COLOURS[name] or THEME.panel2, 15, on and THEME.header or THEME.text)
				b.Name = "HT" .. name
				b.MouseButton1Click:Connect(function()
					touched = true
					changes.style = name
					draw()
				end)
			end
			-- your team: tap a man to take him off
			local left = #changes.subs < subsLeft
			text(panel, left and (offSlot and "Now pick who comes on →" or string.format("Tap a player to take him off (%d subs left)", subsLeft - #changes.subs)) or "No subs left",
				16, 42, PW / 2, 24, 15, THEME.dim, Enum.Font.GothamBold)
			local coming = {}
			for _, sub in ipairs(changes.subs) do
				coming[sub.slot] = sub
			end
			for i, x in ipairs(result.homeXI or {}) do
				local y = 68 + (i - 1) * 27
				local row = btn(panel, "", 12, y, PW / 2 - 18, 25, offSlot == i and THEME.accent or (i % 2 == 0 and THEME.rowA or THEME.rowB), 14)
				row.Name = "Off" .. i
				local swap = coming[i]
				local fit = x.fit or 100
				text(row, x.role or "", 8, 0, 40, 25, 14, THEME.accent, Enum.Font.GothamBlack)
				text(row, swap and ("↑ " .. swap.name .. "   ↓ " .. x.name) or ((x.hurt and "✚ " or "") .. x.name), 50, 0, PW / 2 - 170, 25, 14,
					swap and THEME.good or x.hurt and THEME.bad or THEME.text, Enum.Font.GothamBold)
				if not swap then
					text(row, x.hurt and "INJURED" or ("FIT " .. fit .. "%"), PW / 2 - 130, 0, 104, 25, 13, x.hurt and THEME.bad or fitColour(fit), Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				end
				row.MouseButton1Click:Connect(function()
					if swap or not left then
						return
					end
					touched = true
					offSlot = (offSlot ~= i) and i or nil
					draw()
				end)
			end
			-- the bench: tap to bring him on
			local wanted = offSlot and result.homeXI[offSlot].role
			text(panel, wanted and ("SUBS: best " .. wanted .. "s first") or "SUBS", PW / 2 + 6, 42, PW / 2 - 20, 24, 15, THEME.dim, Enum.Font.GothamBold)
			local used = {}
			for _, sub in ipairs(changes.subs) do
				used[sub.key] = true
			end
			local bench = {}
			for _, b in ipairs(result.bench or {}) do
				if not used[b.key] then
					table.insert(bench, b)
				end
			end
			table.sort(bench, function(a, b)
				local fa, fb = a.role == wanted, b.role == wanted
				if fa ~= fb then
					return fa
				end
				return a.ovr * (0.82 + 0.18 * math.min(1, a.fit / 60)) > b.ovr * (0.82 + 0.18 * math.min(1, b.fit / 60))
			end)
			local list = scroller(panel, PW / 2 + 6, 68, PW / 2 - 18, PH - 124)
			for n, b in ipairs(bench) do
				local r = btn(list, "", 0, 0, PW / 2 - 32, 25, n % 2 == 0 and THEME.rowA or THEME.rowB, 14)
				r.Name = "On" .. n
				r.LayoutOrder = n
				r.Size = UDim2.fromOffset(PW / 2 - 32, 25)
				text(r, b.role, 8, 0, 40, 25, 14, b.role == wanted and THEME.good or THEME.accent, Enum.Font.GothamBlack)
				text(r, b.name, 50, 0, PW / 2 - 210, 25, 14, THEME.text, Enum.Font.GothamBold)
				text(r, string.format("%d   FIT %d%%", b.ovr, b.fit), PW / 2 - 170, 0, 130, 25, 13, fitColour(b.fit), Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				r.MouseButton1Click:Connect(function()
					if not offSlot then
						return
					end
					touched = true
					table.insert(changes.subs, { slot = offSlot, key = b.key, name = b.name })
					offSlot = nil
					draw()
				end)
			end
			if #bench == 0 then
				text(panel, "No fit players on the bench. Collect more stickers!", PW / 2 + 6, 80, PW / 2 - 20, 40, 14, THEME.dim, Enum.Font.GothamBold)
			end
		end
		draw()
		goB.Text = "SECOND HALF"
		goB.Visible = true
		paused = true
		local started = os.clock()
		-- carries on by itself if nobody touches anything; once you start changing things it waits for you
		while paused and not skipping and (touched or os.clock() - started < BREAK_WAIT * 2) do
			task.wait(0.1)
		end
		paused = false
		goB.Visible = false
		panel:Destroy()
		local send = { style = changes.style, subs = {} }
		for _, sub in ipairs(changes.subs) do
			table.insert(send.subs, { slot = sub.slot, key = sub.key })
		end
		return send
	end

	-- TEAM TALK: the tactics battle, before kick off
	local notes = result.notes or {}
	if #notes > 0 then
		local talk = box(content, VX + 60, VY + 16, VW - 120, VH - 32, THEME.panel, "TeamTalk")
		talk.BackgroundTransparency = 0.05
		corner(talk, 10)
		text(talk, "TEAM TALK", 0, 8, VW - 120, 40, 30, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		local shown = {}
		for i = 1, math.min(6, #notes) do
			table.insert(shown, "• " .. notes[i])
		end
		text(talk, table.concat(shown, "\n"), 30, 56, VW - 180, VH - 100, 20, THEME.text, Enum.Font.GothamBold)
		waitForGo("KICK OFF")
		talk:Destroy()
	end

	scene.enter()
	local lastGoal
	say("The teams are out. KICK OFF!", THEME.accent, true)
	for minute = 1, 90 do
		if abandoned then
			break
		end
		clockT.Text = minute .. "'"
		for _, side in ipairs(attacksByMinute[minute] or {}) do
			st[side].attacks += 1
		end
		for _, ev in ipairs(byMinute[minute] or {}) do
			if ev.kind == "halftime" then
				say(string.format("HALF TIME   %d - %d", score.home, score.away), THEME.accent, true)
				if result.halfTime then
					-- your team talk: change style, make subs, then the server plays the second half
					local changes = skipping and {} or halfTimeTalk()
					local ok, rest = pcall(function()
						return SecondHalfRemote:InvokeServer(changes)
					end)
					if ok and rest then
						result = rest
						byMinute, attacksByMinute = group(result)
					else
						say("The match was finished without you. Check your results!", THEME.bad, true)
						abandoned = true
						break
					end
				else
					waitForGo("SECOND HALF")
				end
				say("The second half is under way!", THEME.accent, false)
			elseif ev.kind == "score" then
				-- the score line after a goal: the scoreboard shows it
			elseif ev.kind == "injury" then
				say(minute .. "'   " .. ev.text, THEME.draw, true)
			else
				local side = ev.side
				if not skipping and (ev.kind == "goal" or ev.kind == "save" or ev.kind == "miss") then
					scene.shot(ev, speedName == "FAST", false)
				end
				if ev.kind == "goal" then
					lastGoal = ev
					score[side] += 1
					st[side].shots += 1
					st[side].onTarget += 1
					scoreT.Text = score.home .. " - " .. score.away
				elseif ev.kind == "save" then
					st[side].shots += 1
					st[side].onTarget += 1
				elseif ev.kind == "miss" then
					st[side].shots += 1
				end
				local color = ev.kind == "goal" and (side == "home" and THEME.good or THEME.bad)
					or (ev.kind == "sub" or ev.kind == "tactic") and THEME.accent or THEME.text
				say(minute .. "'   " .. ev.text, color, ev.kind == "goal")
			end
		end
		updateStats()
		if not skipping then
			scene.minute(minute, (attacksByMinute[minute] or {})[1], MATCH_SPEEDS[speedName])
		end
	end

	-- full time
	skipping = false
	if abandoned then
		normalB.Visible, fastB.Visible, skipB.Visible = false, false, false
		goB.Text = "CONTINUE"
		goB.Visible = true
		locked = false
		goB.MouseButton1Click:Connect(function()
			show("CLUB")
		end)
		return
	end
	score.home, score.away = result.homeGoals, result.awayGoals
	scoreT.Text = score.home .. " - " .. score.away
	clockT.Text = "FULL TIME"
	scene.finish(scoreT.Text)
	local verdict, vcol = "A DRAW", THEME.draw
	if result.homeGoals > result.awayGoals then
		verdict, vcol = "YOU WON!", THEME.good
	elseif result.homeGoals < result.awayGoals then
		verdict, vcol = "YOU LOST", THEME.bad
	end
	shownUntil = 0
	say(string.format("FULL TIME!  %s   +%d COINS", verdict, result.coinsEarned), vcol, true)
	local after = {}
	for _, s in ipairs(result.injuryNews or {}) do
		table.insert(after, "✚ " .. s)
	end
	if result.competition then
		table.insert(after, result.competition)
	end
	if (result.gateMoney or 0) > 0 then
		table.insert(after, string.format("(%d of that was gate money)", result.gateMoney))
	end
	if #after > 0 then
		local extra = text(content, table.concat(after, "   "), 24, CH - 90, CW - 48, 26, 15, THEME.draw, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		extra.Name = "AfterMatch"
		statsT.Visible = false
	end
	applyState(result.state)
	normalB.Visible = false
	fastB.Visible = false
	skipB.Visible = false
	if lastGoal then
		local replay = btn(controls, "REPLAY GOAL", 0, 6, 185, 40)
		replay.Activated:Connect(function()
			if locked then
				return
			end
			locked = true
			band.Visible = false
			scene.shot(lastGoal, false, true)
			scene.finish(scoreT.Text)
			locked = false
		end)
	end
	goB.Text = "CONTINUE"
	goB.Visible = true
	paused = true
	locked = false
	goB.MouseButton1Click:Connect(function()
		if not locked then
			show(result.competition and "SEASON" or "CLUB")
		end
	end)
end

------------------------------------------------------------
-- PACKS: open them here, the cards are the treat
------------------------------------------------------------
screens.PACKS = function()
	title(content, "PACKS")
	local panel = box(content, 24, 56, 500, 300, THEME.panel)
	text(panel, string.format("You have %d pack%s to open.", packs, packs == 1 and "" or "s"), 20, 20, 460, 40, 22, THEME.text, Enum.Font.GothamBlack)
	text(panel, string.format("Coins: %d", coins), 20, 64, 460, 30, 18, THEME.dim, Enum.Font.GothamBold)
	local openB = btn(panel, "OPEN A PACK", 20, 110, 220, 56, packs > 0 and THEME.accent or THEME.panel2, 20, packs > 0 and THEME.header or THEME.dim)
	local buyB = btn(panel, "BUY A PACK\n" .. packPrice .. " coins", 260, 110, 220, 56, coins >= packPrice and Color3.fromRGB(200, 80, 200) or THEME.panel2, 16,
		coins >= packPrice and THEME.text or THEME.dim)
	local msg = text(panel, "A free pack for every hour you play.", 20, 190, 460, 60, 16, THEME.dim)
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

-- The server has already awarded the five stickers. Only presentation order changes.
local function foil(parent,x,y,w,h)
	local wrap=box(parent,x,y,w,h,Color3.new(1,1,1))
	corner(wrap,12)
	local grad=Instance.new("UIGradient")
	grad.Rotation=38
	grad.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(22,35,94)),
		ColorSequenceKeypoint.new(.42,Color3.fromRGB(0,166,190)),
		ColorSequenceKeypoint.new(.5,Color3.fromRGB(140,251,236)),
		ColorSequenceKeypoint.new(.58,Color3.fromRGB(0,166,190)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(22,35,94)),
	})
	grad.Parent=wrap
	wrap.ClipsDescendants=true
	local band=box(wrap,0,h*.31,w,h*.38,THEME.header)
	text(band,"FCG",0,0,w,h*.23,math.floor(w*.3),THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	text(band,"L E A G U E",0,h*.22,w,h*.12,math.floor(w*.09),THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	for _,offset in ipairs({9,h-14}) do box(wrap,6,offset,w-12,5,THEME.accent) end
	return wrap
end
local function animate(obj,duration,props)
	local t=TweenService:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
	t:Play()
	return t
end
local function revealPack(cards)
	local heading=title(content,"MATCHDAY PACK")
	local wrapper=foil(content,CW/2-108,128,216,324)
	local seam=box(content,CW/2-108,97,216,35,THEME.accent)
	corner(seam,7)
	text(seam,"◆   ◆   ◆   ◆   ◆",0,0,216,35,16,THEME.header,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	task.wait(.25)
	animate(seam,.32,{Position=UDim2.fromOffset(CW/2+175,26),Rotation=35})
	animate(wrapper,.35,{Position=UDim2.fromOffset(CW/2-108,625),Rotation=-14}).Completed:Wait()
	seam:Destroy()
	wrapper:Destroy()
	local function priority(pull)
		local e=Data.BY_KEY[pull.key]
		return e.edition=="LEGEND" and 4 or e.edition and 3 or pull.shiny and 2 or pull.isNew and 1 or 0
	end
	for i,pull in ipairs(cards) do pull.index=i end
	table.sort(cards,function(a,b)
		local x,y=priority(a),priority(b)
		return x<y or (x==y and a.index<b.index)
	end)
	local back={}
	local function left(i) return (CW-204*#cards)/2+10+204*(i-1) end
	for i=1,#cards do
		back[i]=foil(content,CW/2-92,132,184,276)
		animate(back[i],.24,{Position=UDim2.fromOffset(left(i),132)})
	end
	task.wait(.26)
	local fresh,rare=0,0
	for i,pull in ipairs(cards) do
		local e=Data.BY_KEY[pull.key]
		local x=left(i)
		local special=priority(pull)>=2
		heading.Text=e.edition or (pull.shiny and "SHINY STICKER" or "MATCHDAY PACK")
		if special then
			local halo=Instance.new("UIStroke")
			halo.Thickness=4
			halo.Color=THEME.accent
			halo.Parent=back[i]
			animate(back[i],.18,{Position=UDim2.fromOffset(x,104)})
			task.wait(.25)
		end
		animate(back[i],.13,{Position=UDim2.fromOffset(x+92,132),Size=UDim2.fromOffset(0,276)}).Completed:Wait()
		back[i]:Destroy()
		local card=makeCard(e,pull.shiny,UDim2.fromOffset(184,276))
		card.AnchorPoint=Vector2.new(.5,.5)
		card.Position=UDim2.fromOffset(x+92,270)
		card.Parent=content
		local scale=Instance.new("UIScale")
		scale.Scale=.06
		scale.Parent=card
		animate(scale,.19,{Scale=special and 1.1 or 1})
		if special then
			for j=1,12 do
				local angle=math.pi*j/6
				local star=text(content,"✦",x+75,248,34,34,26,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
				star.ZIndex=12
				animate(star,.53,{Position=UDim2.fromOffset(x+75+125*math.cos(angle),248+182*math.sin(angle)),TextTransparency=1,Rotation=105})
				game:GetService("Debris"):AddItem(star,.6)
			end
			task.wait(.28)
			animate(scale,.14,{Scale=1})
		end
		if pull.isNew then fresh=fresh+1 end
		if pull.shiny then rare=rare+1 end
		local tag=pull.isNew and "NEW" or "DUPLICATE"
		text(content,(pull.shiny and "SHINY  /  " or "")..tag,x,425,184,28,16,pull.shiny and THEME.accent or pull.isNew and THEME.good or THEME.dim,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		task.wait(REVEAL_DELAY-.13)
	end
	heading.Text=string.format("PACK OPENED     %d NEW     %d DUPLICATES     %d SHINY",fresh,#cards-fresh,rare)
end
screens.OPENING = function()
	locked=true
	local ok,result=pcall(function() return OpenPackRemote:InvokeServer() end)
	if not ok or not result then
		locked=false
		show("PACKS")
		return
	end
	applyState(result.state)
	local shown,err=pcall(revealPack,result.cards)
	locked=false
	if not shown then
		warn("Pack display failed",err)
		show("BOOK")
		return
	end
	for n, line in ipairs(result.gold or {}) do
		local banner = box(content, 60, 60 + (n - 1) * 70, CW - 120, 60, Color3.fromRGB(120, 92, 10), "GoldBanner")
		corner(banner, 8)
		text(banner, "★ " .. line, 16, 0, CW - 152, 60, 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	end
	local again = btn(content, packs > 0 and "OPEN ANOTHER" or "DONE", CW / 2 - 110, CH - 90, 220, 50, THEME.accent, 18, THEME.header)
	again.MouseButton1Click:Connect(function()
		show(packs > 0 and "OPENING" or "PACKS")
	end)
end

------------------------------------------------------------
-- GROUND: upgrade your stadium with coins
------------------------------------------------------------
screens.GROUND = function()
	title(content, "YOUR GROUND")
	local folder=workspace:FindFirstChild("Grounds")
	local home=folder and folder:FindFirstChild("Ground_"..localPlayer.UserId)
	if home then
		text(content,string.format("FANS   %d / %d",home:GetAttribute("Attendance") or 0,home:GetAttribute("Capacity") or 0),CW-260,10,230,36,19,THEME.accent,Enum.Font.GothamBold)
	end
	text(content, string.format("Coins: %d     Gate money now: +%d coins every home match", coins, gateMoney), 24, 44, 900, 24, 15, THEME.dim, Enum.Font.GothamBold)
	local msg = text(content, "Close this window and walk round your ground to see it.", 24, CH - 40, 900, 28, 15, THEME.dim, Enum.Font.GothamBold)
	for i, u in ipairs(upgrades) do
		local y = 80 + (i - 1) * 118
		local panel = box(content, 24, y, CW - 48, 106, THEME.panel, "Upgrade_" .. u.id)
		text(panel, string.upper(u.name), 20, 8, 400, 30, 20, THEME.accent, Enum.Font.GothamBlack)
		-- level pips
		for k = 1, u.max do
			local pip = box(panel, 20 + (k - 1) * 30, 44, 24, 14, k <= u.level and THEME.good or THEME.panel2)
			corner(pip, 3)
		end
		text(panel, u.perk, 20, 66, 560, 30, 14, THEME.dim)
		if u.cost then
			local details="Next: "..u.next
   if u.nextCapacity then details=details.."  •  "..u.nextCapacity.." capacity" end
   text(panel,details,440,10,330,55,16,THEME.text,Enum.Font.GothamBold)
			local afford = coins >= u.cost
			local b = btn(panel, string.format("BUILD  %d coins", u.cost), CW - 48 - 230, 28, 210, 50,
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
					msg.Text = "Not enough coins yet. Win some matches!"
					msg.TextColor3 = THEME.draw
				end
			end)
		else
			text(panel, "FULLY BUILT", CW - 48 - 230, 28, 210, 50, 18, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end
	end
end

------------------------------------------------------------
-- STICKER BOOK
------------------------------------------------------------
screens.BOOK = function(page,featured)
	page=page or 1
	local entries={}
	for _,entry in ipairs(featured and Data.featured(math.floor(os.time()/604800)) or ALL) do
		if featured or collection[entry.key] then table.insert(entries,entry) end
	end
	local pages=math.max(1,math.ceil(#entries/12))
	page=math.clamp(page,1,pages)
	title(content,featured and "TEAM OF THE WEEK" or string.format("STICKERS  %d / %d",#entries,#ALL))
	local function jump(caption,x,w,dest,weekly)
		local b=btn(content,caption,x,8,w,36,THEME.panel2,15)
		b.Activated:Connect(function() show("BOOK",dest,weekly) end)
		return b
	end
	jump(featured and "MY STICKERS" or "TEAM OF THE WEEK",330,190,1,not featured)
	local albumB=btn(content,"ALBUM",526,8,110,36,THEME.accent,15,THEME.header)
	albumB.Name="OpenAlbum"
	albumB.Activated:Connect(function() show("ALBUM") end)
	-- sell spare copies (you always keep one) for coins
	local sellNote
	local function sell(kind,key)
		if locked then return end
		locked=true
		local ok,response=pcall(function() return remotes.ClubAction:InvokeServer(kind,key) end)
		locked=false
		if ok and response then
			applyState(response.state)
			show("BOOK",page,featured)
			if response.message then sellNote=text(content,response.message,24,CH-24,CW-48,22,15,THEME.draw,Enum.Font.GothamBold) sellNote.Name="SellNote" end
		end
	end
	if not featured then
		local sellAll=btn(content,"SELL ALL SPARES",642,8,180,36,THEME.panel2,15)
		sellAll.Name="SellAll"
		sellAll.Activated:Connect(function() sell("sellall") end)
	end
	if pages>1 then
		jump("◀",830,50,(page-2)%pages+1)
		text(content,page.." / "..pages,882,8,110,36,17,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		jump("▶",996,50,page%pages+1)
	end
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromOffset(CW - 24, CH - 60)
	scroll.Position = UDim2.fromOffset(12, 52)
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
	for i=(page-1)*12+1,math.min(page*12,#entries) do
		local entry=entries[i]
		local rec = collection[entry.key] or {count=0,shiny=0}
		if featured or rec.count>0 then
			order += 1
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = order
			holder.Parent = scroll
			local card = makeCard(entry, rec.shiny > 0)
			card.Parent = holder
			if featured then
				local dup = label(holder, rec.count==0 and "NOT OWNED" or "x" .. rec.count, UDim2.fromOffset(120, 24), UDim2.new(0.5, -60, 1, 2), Color3.new(1, 1, 1))
				outline(dup)
			elseif rec.count > 1 and not entry.youth and not entry.gold then
				local worth=(sellPrices[entry.stars] or 2)*((rec.count<=rec.shiny) and 2 or 1)
				local sb=btn(holder,string.format("x%d   SELL 1  +%d",rec.count,worth),2,210,140,24,THEME.panel2,13)
				sb.Name="Sell"
				local key=entry.key
				sb.Activated:Connect(function() sell("sell",key) end)
			end
		end
	end
	if order == 0 then
		text(content, "No stickers yet. Go to PACKS and open one!", 24, 120, 600, 40, 18, THEME.dim, Enum.Font.GothamBold)
	end
end

------------------------------------------------------------
-- ALBUM: a page for every club. Fill a page to win its gold star.
------------------------------------------------------------
local function pageProgress(club)
	local keys=Data.CLUB_KEYS[club.name] or {}
	local have=0
	for _,k in ipairs(keys) do
		local rec=collection[k]
		if rec and rec.count>0 then have += 1 end
	end
	return have,#keys
end

screens.ALBUM=function(index)
	if not index then
		title(content,"ALBUM")
		text(content,"Fill a club's page to win its GOLD STAR player. You can't get him from packs!",150,8,700,36,15,THEME.dim,Enum.Font.GothamBold)
		btn(content,"MY STICKERS",CW-190,8,166,36,THEME.panel2,15).Activated:Connect(function() show("BOOK") end)
		local scroll=Instance.new("ScrollingFrame")
		scroll.Size=UDim2.fromOffset(CW-24,CH-60)
		scroll.Position=UDim2.fromOffset(12,52)
		scroll.BackgroundTransparency=1
		scroll.BorderSizePixel=0
		scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
		scroll.CanvasSize=UDim2.new()
		scroll.ScrollBarThickness=8
		scroll.Parent=content
		local grid=Instance.new("UIGridLayout")
		grid.CellSize=UDim2.fromOffset(250,62)
		grid.CellPadding=UDim2.fromOffset(10,10)
		grid.SortOrder=Enum.SortOrder.LayoutOrder
		grid.Parent=scroll
		for n,club in ipairs(Data.CLUBS) do
			local have,total=pageProgress(club)
			local done=have>=total and total>0
			local tile=Instance.new("TextButton")
			tile.Name="Page"..n
			tile.Text=""
			tile.LayoutOrder=n
			tile.BackgroundColor3=done and Color3.fromRGB(120,92,10) or THEME.panel
			tile.BorderSizePixel=0
			tile.Parent=scroll
			corner(tile,6)
			local crestBox=box(tile,8,11,40,40,rgb(club.kit.shirt))
			Crests.mount(crestBox,club,CREST_IMAGES)
			text(tile,club.name,56,4,190,30,15,THEME.text,Enum.Font.GothamBold)
			text(tile,done and "★ GOLD STAR WON" or string.format("%d / %d",have,total),56,32,190,24,14,done and THEME.accent or THEME.dim,Enum.Font.GothamBold)
			local barBack=box(tile,56,54,186,4,THEME.rowB)
			box(barBack,0,0,math.max(1,186*have/math.max(1,total)),4,done and THEME.accent or THEME.good)
			tile.Activated:Connect(function() show("ALBUM",n) end)
		end
		return
	end
	local club=Data.CLUBS[index]
	local have,total=pageProgress(club)
	local gold=Data.gold[club.name]
	local won=gold and collection[gold.key] and collection[gold.key].count>0
	title(content,string.upper(club.name))
	btn(content,"◀",560,8,50,36,THEME.panel2,15).Activated:Connect(function() show("ALBUM",(index-2)%#Data.CLUBS+1) end)
	text(content,string.format("%d / %d",have,total),612,8,110,36,18,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	btn(content,"▶",724,8,50,36,THEME.panel2,15).Activated:Connect(function() show("ALBUM",index%#Data.CLUBS+1) end)
	btn(content,"ALL PAGES",CW-170,8,146,36,THEME.panel2,15).Activated:Connect(function() show("ALBUM") end)
	-- the gold star prize on the left
	local prize=box(content,12,52,200,CH-64,won and Color3.fromRGB(120,92,10) or THEME.panel,"GoldPrize")
	corner(prize,8)
	text(prize,won and "GOLD STAR WON!" or "GOLD STAR PRIZE",0,6,200,28,17,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	if gold then
		if won then
			local holder=box(prize,28,40,144,208)
			holder.BackgroundTransparency=1
			local card=makeCard(gold,true)
			card.Parent=holder
		else
			local lockBox=box(prize,28,40,144,208,THEME.rowB)
			corner(lockBox,8)
			text(lockBox,"?",0,40,144,90,80,THEME.dim,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		end
		text(prize,string.format("%s\n%s  %d",gold.player.name,Data.roleOf(gold.player),gold.player.ovr),8,256,184,50,15,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		text(prize,won and "He's in your squad. Pick him on TACTICS!" or string.format("Collect all %d stickers on this page to win him. %d to go!",total,total-have),10,310,180,120,14,THEME.dim,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	end
	-- the page: stickers you have, and empty spaces for the ones you don't
	local scroll=Instance.new("ScrollingFrame")
	scroll.Size=UDim2.fromOffset(CW-236,CH-60)
	scroll.Position=UDim2.fromOffset(224,52)
	scroll.BackgroundTransparency=1
	scroll.BorderSizePixel=0
	scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
	scroll.CanvasSize=UDim2.new()
	scroll.ScrollBarThickness=8
	scroll.Parent=content
	local grid=Instance.new("UIGridLayout")
	grid.CellSize=UDim2.fromOffset(144,208)
	grid.CellPadding=UDim2.fromOffset(12,30)
	grid.SortOrder=Enum.SortOrder.LayoutOrder
	grid.Parent=scroll
	for n,k in ipairs(Data.CLUB_KEYS[club.name] or {}) do
		local entry=Data.BY_KEY[k]
		local rec=collection[k]
		local holder=Instance.new("Frame")
		holder.BackgroundTransparency=1
		holder.LayoutOrder=n
		holder.Parent=scroll
		if rec and rec.count>0 then
			local card=makeCard(entry,rec.shiny>0)
			card.Parent=holder
		else
			local empty=box(holder,0,0,144,208,THEME.rowB,"EmptySlot")
			corner(empty,8)
			local stroke=Instance.new("UIStroke")
			stroke.Color=THEME.panel2
			stroke.Thickness=2
			stroke.Parent=empty
			text(empty,tostring(n),0,30,144,70,54,THEME.panel2,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
			text(empty,entry.player.name,6,120,132,44,14,THEME.dim,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
			text(empty,Data.roleOf(entry.player).."  "..string.rep("★",entry.stars),6,164,132,24,13,THEME.dim,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		end
	end
end

------------------------------------------------------------
-- THE MENU
------------------------------------------------------------
action=function(name,value)
	if locked then return end
	locked=true
	local ok,response=pcall(function() return remotes.ClubAction:InvokeServer(name,value) end)
	locked=false
	if ok and response then
		applyState(response.state)
		return response
	end
	return {message="Please retry in a moment.",board={}}
end
local function heading(x,y,w,s)
	return text(content,s,x,y,w,28,17,THEME.accent,Enum.Font.GothamBold)
end
local function option(caption,x,y,w,click)
	local b=btn(content,caption,x,y,w,40,THEME.panel2,16)
	b.Activated:Connect(function() if not locked then click() end end)
	return b
end
local function playRound(mode)
	locked=true
	local ok,r=pcall(function() return PlayMatchRemote:InvokeServer("",mode) end)
	locked=false
	if ok and r and r.events then show("MATCH",r)
	else show("SEASON",ok and r and r.tooSoon and ("Ready in "..r.tooSoon.." seconds.") or "Fixture unavailable.") end
end
screens.SEASON=function(message)
	local s=manager.season
	if not s then title(content,"Loading season") return end
	title(content,"SEASON "..s.number.."    /    DIVISION "..s.division)
	heading(24,53,1020,message or s.news)
	heading(24,99,540,"LEAGUE                         P           GD          PTS")
	for i,row in ipairs(manager.ranking) do
		local panel=box(content,24,130+(i-1)*39,530,37,i%2==1 and THEME.rowA or THEME.rowB)
		local c=row.name==manager.clubName and THEME.accent or THEME.text
		text(panel,i.."    "..row.name,12,0,278,37,16,c,Enum.Font.GothamBold)
		for j,n in ipairs({row.played,row.diff,row.points}) do text(panel,tostring(n),210+86*j,0,58,37,16,c) end
	end
	if manager.league then option("LEAGUE   /   "..manager.league,24,380,530,function() playRound("league") end) end
	if manager.cup then
		option(({"QUARTER-FINAL","SEMI-FINAL","FINAL"})[s.cup].."   /   "..manager.cup,24,430,530,function() playRound("cup") end)
	elseif not manager.league then option("START NEXT SEASON",24,430,530,function() action("next") show("SEASON") end) end
	heading(580,99,450,"DAILY CHALLENGE   /   25 COINS + PACK")
	local d=s.daily
	text(content,d.claimed and "Reward collected" or string.format("Matches %d/2     Goals %d/3     Pack %d/1",d.played,d.goals,d.opened),580,135,466,32,17,THEME.text)
	heading(580,194,450,"ACADEMY")
	local nextCard=Data.academy[s.youth+1]
	if nextCard then
		option("TRAIN "..nextCard.player.name.."  →  "..nextCard.player.ovr.."   /   30 COINS",580,230,470,function()
			local r=action("train") show("SEASON",r.message)
		end)
	else heading(580,230,420,"All three graduates fully trained") end
	heading(580,296,440,"TROPHY MUSEUM")
	local shelf=scroller(content,580,337,468,224)
	if #s.trophies==0 then text(shelf,"Win a division or the FCG Cup.",0,0,440,35,16,THEME.dim) end
	for i,t in ipairs(s.trophies) do text(shelf,"★   "..t,0,0,440,34,17,THEME.accent).LayoutOrder=i end
	text(content,"Top two go up. Last goes down. Finish both competitions to advance.",24,488,515,68,15,THEME.dim)
end
screens.DESIGN=function(t,msg)
	t=t or Data.style(manager.style)
	title(content,"CLUB STUDIO")
	local function cycle(k,labelText,x,y,choices)
		local b=option(labelText.."   /   "..(choices and choices[t[k]] or t[k]),x,y,304,function()
			t[k]=t[k]%Data.options[k]+1
			show("DESIGN",t)
		end)
		if not choices then
			b.BackgroundColor3=rgb(Data.colours[t[k]])
			outline(b)
		end
	end
 local kits=option("DESIGN TEAM KITS",24,76,304,function() show("KITS",t) end)
 kits.BackgroundColor3=THEME.accent
 kits.TextColor3=THEME.header
 text(content,"Home, away and goalkeeper",28,123,298,32,15,THEME.dim)
 cycle("seats","SEATS",24,250)
	local edit=option("DESIGN CLUB BADGE",356,76,304,function() show("BADGES",t) end)
	edit.BackgroundColor3=THEME.accent
	edit.TextColor3=THEME.header
	heading(356,136,304,"GROUND")
	cycle("place","STADIUM",356,192,Data.places)
	cycle("suffix","ENDING",356,250,Data.ends)
	cycle("pitch","PITCH",356,308,{"BANDS","CHECKS","CROSSWISE"})
	Badge.mount(content,t,764,73,218)
	heading(755,310,300,Data.venue(t))
	option("APPLY DESIGN",24,398,304,function()
		local r=action("style",t)
		show("DESIGN",t,r.message)
	end)
	heading(24,460,1000,msg or "Design your kits, badge and ground here.")
end
screens.KITS=function(original,slot,draft,message)
 local t=draft or Data.style(original or manager.style)
 slot=slot or "home"
 local k=t.kits[slot]
 title(content,"KIT DESIGNER")
 for i,key in ipairs(Data.kitSlots) do
  local b=option(({home="HOME",away="AWAY",keeper="GOALKEEPER"})[key],24+(i-1)*184,70,174,function() show("KITS",original,key,t) end)
  if slot==key then b.BackgroundColor3=THEME.accent b.TextColor3=THEME.header end
 end
 local function picker(key,label,values,x,y,colour)
  heading(x,y,275,label)
  option("<",x,y+28,64,function()
   k[key]=(k[key]-2)%#values+1
   show("KITS",original,slot,t)
  end)
  local current=option(string.upper(values[k[key]]),x+70,y+28,165,function()
   k[key]=k[key]%#values+1
   show("KITS",original,slot,t)
  end)
  current.Name="Kit_"..key
  if colour then
   local swatch=Data.kitPalette[k[key]]
   current.BackgroundColor3=rgb(swatch)
   current.TextColor3=swatch[1]*.299+swatch[2]*.587+swatch[3]*.114>145 and THEME.header or THEME.text
  end
  option(">",x+241,y+28,45,function()
   k[key]=k[key]%#values+1
   show("KITS",original,slot,t)
  end)
 end
 picker("shirt","Shirt",Data.kitColours,24,130,true)
 picker("trim","Trim",Data.kitColours,24,214,true)
 picker("shorts","Shorts",Data.kitColours,24,298,true)
 picker("socks","Socks",Data.kitColours,24,382,true)
 picker("sleeves","Sleeves",Data.kitColours,329,130,true)
 picker("pattern","Pattern",Data.kitPatterns,329,214)
 picker("collar","Collar",Data.kitCollars,329,298)
 picker("sponsor","Sponsor",Data.kitSponsors,329,382)
 local view=Instance.new("ViewportFrame")
 view.Name="KitPreview"
 view.Position=UDim2.fromOffset(650,70)
 view.Size=UDim2.fromOffset(406,374)
 view.BackgroundColor3=THEME.panel
 view.BorderSizePixel=0
 view.Parent=content
 local selected=Data.strip(t,slot)
 local crestSamples=14
 local cam,focus,distance=CardPlayer.mount(view,
  {key="Kit Preview",player={pos=slot=="keeper" and "GK" or "MID",look="brown hair"},
   club={kit=selected,keeperKit=selected}},
  {kit=selected,pose="stand",ball=false,orbit=true,crest=Badge.rects(t,crestSamples),crestSamples=crestSamples})
 kitOrbit={camera=cam,focus=focus,distance=distance,start=os.clock()}
 text(content,selected.sponsor and ("SHIRT SPONSOR: "..string.upper(selected.sponsor)) or "CLUB CREST ON CHEST",656,447,394,35,15,THEME.dim)
 option("BACK WITHOUT SAVING",24,484,280,function() show("DESIGN",original) end)
 local save=option("SAVE ALL THREE KITS",330,484,287,function()
  local r=action("kitStyle",t)
  if r.applied then show("KITS",Data.style(manager.style),slot,nil,r.message)
  else show("KITS",original,slot,t,r.message) end
 end)
 save.BackgroundColor3=THEME.accent
 save.TextColor3=THEME.header
 text(content,message or "Each kit has its own colours and pattern.",24,538,1018,34,16,THEME.text)
end
-- The badge draft stays local until Apply. Cancel preserves unsaved kit choices.
screens.BADGES=function(original)
	local t=Data.style(original)
	local history={}
	local layer=1
	local tab=7
	local choices={}
	local preview
	local panel=box(content,24,64,324,391,THEME.panel)
	corner(panel,14)
	title(content,"BADGE STUDIO")
	local status=text(content,"Choose a shape, backdrop, logo, finish and colours.",24,548,1020,35,17,THEME.dim)
	local caption=text(panel,"",10,303,304,36,19,THEME.text,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	local swatches={}
	for i=1,5 do
		swatches[i]=box(panel,34+(i-1)*53,353,44,15,THEME.text)
		corner(swatches[i],5)
	end
	local tabs={}
	local options=box(content,369,122,687,337,THEME.bg)
	local refresh
	local function button(parent,labelText,x,y,w,h,click)
		local b=btn(parent,labelText,x,y,w,h,THEME.panel2,16)
		b.Activated:Connect(function() if not locked then click() end end)
		return b
	end
	local function highlight(b,on)
		b.BackgroundColor3=on and THEME.accent or THEME.panel2
		b.TextColor3=on and THEME.header or THEME.text
	end
	local function remember()
		history[#history+1]=Data.style(t)
		if #history>40 then table.remove(history,1) end
	end
	local function set(k,v)
		if t[k]==v then return end
		remember()
		t[k]=v
		local sameGrid=(tab==1 and k=="shape") or (tab==2 and k=="backdrop") or ((tab==3 or tab==8) and k=="badge")
		refresh(sameGrid)
	end
	local function tile(k,id,name,x,y,w)
		local example=Data.style(t)
		local b=button(options,"",x,y,w,77,function()
			if k=="classic" then
				remember()
				Badge.classic(t,id)
				refresh(true)
			elseif k=="template" then
				remember()
				Badge.preset(t,id)
				refresh(true)
			else
				set(k,id)
			end
		end)
		if k=="shape" or k=="backdrop" then
			example.badge=17
			example.plate=1
			if k=="backdrop" then example.shape=2 example.edge=5 end
		elseif k=="badge" then
			example.shape=1
			example.plate=1
			example.backdrop=1
		end
		if k=="template" or k=="classic" then
			if k=="classic" then Badge.classic(example,id) else Badge.preset(example,id) end
			highlight(b,Badge.key(example)==Badge.key(t))
		else
			example[k]=id
			highlight(b,t[k]==id)
		end
		Badge.mount(b,example,6,10,56,(k=="classic" or id>=18) and 44 or 28)
		local labelText=text(b,string.upper(name),66,0,w-69,77,14,b.TextColor3,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		choices[#choices+1]={button=b,label=labelText,key=k,value=id,signature=Badge.key(example)}
	end
	local function colours()
		local key=Badge.layers[layer]
		for i,k in ipairs(Badge.layers) do
			local b=button(options,Badge.names[i],(i-1)*138,0,130,44,function() layer=i refresh() end)
			highlight(b,i==layer)
			corner(box(b,8,36,114,5,Badge.colour(t[k])),2)
		end
		for i,n in ipairs(Badge.palette) do
			local b=button(options,"",2+(i-1)%8*86,58+math.floor((i-1)/8)*52,78,45,function() set(key,n) end)
			b.BackgroundColor3=Badge.colour(n)
			if t[key]==n then
				local stroke=Instance.new("UIStroke")
				stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
				stroke.Thickness=3
				stroke.Color=THEME.text
				stroke.Parent=b
			end
		end
		local input=Instance.new("TextBox")
		input.Size=UDim2.fromOffset(171,47)
		input.Position=UDim2.fromOffset(0,277)
		input.Font=Enum.Font.GothamBold
		input.TextSize=19
		input.TextColor3=THEME.text
		input.BackgroundColor3=THEME.panel
		input.Text=string.format("#%06X",t[key])
		input.ClearTextOnFocus=false
		input.Parent=options
		corner(input,8)
		local function useHex()
			local hex=input.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
			if not hex then status.Text="Enter six colour digits, for example #FFAD32." return end
			set(key,tonumber(hex,16))
		end
		input.FocusLost:Connect(function(enter) if enter and not locked then useHex() end end)
		button(options,"USE HEX",180,277,145,47,useHex)
		button(options,"MATCH MY KIT",336,277,166,47,function()
			remember()
			local kit=Data.strip(t,"home")
   t.field=kit.shirt[1]*65536+kit.shirt[2]*256+kit.shirt[3]
   t.rim=kit.trim[1]*65536+kit.trim[2]*256+kit.trim[3]
			local away=Data.strip(t,"away").shirt
			t.motif=away[1]*65536+away[2]*256+away[3]
			refresh()
		end)
		button(options,"SWAP BASES",513,277,168,47,function()
			remember()
			t.field,t.motif=t.motif,t.field
			refresh()
		end)
	end
	local function inscriptions()
		local function picker(titleText,key,values,y)
			text(options,titleText,4,y,155,52,16,THEME.dim,Enum.Font.GothamBold)
			local function cycle(step) set(key,(t[key]-1+step)%#values+1) end
			button(options,"<",163,y,60,52,function() cycle(-1) end)
			button(options,string.upper(values[t[key]]),232,y,381,52,function() cycle(1) end)
			button(options,">",621,y,60,52,function() cycle(1) end)
		end
		picker("PLACE","word",Badge.clubs,0)
		picker("CLUB TYPE","suffixId",Badge.suffixes,64)
		picker("LETTERING","lettering",{"None","Name and year","Initials and year","Name and FC"},128)
		text(options,"FOUNDED",4,192,152,52,16,THEME.dim,Enum.Font.GothamBold)
		for i,step in ipairs({-10,-1,1,10}) do
			local x=({163,251,514,602})[i]
			button(options,(step>0 and "+" or "")..step,x,192,79,52,function()
				set("year",math.clamp(t.year+step,1850,2026))
			end)
		end
		text(options,tostring(t.year),334,192,176,52,24,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		for i=13,16 do
			local b=button(options,string.upper(Badge.shapes[i]),(i-13)*172,267,165,50,function() set("shape",i) end)
			highlight(b,t.shape==i)
		end
	end
	refresh=function(reuse)
		status.Text="Apply saves the whole club design. Keep Draft returns to the kit and stadium controls."
		if preview then preview:Destroy() end
		preview=Badge.mount(panel,t,22,14,280)
		caption.Text=string.upper(Badge.shapes[t.shape].."  /  "..Data.mascots[t.badge])
		for i,k in ipairs(Badge.layers) do swatches[i].BackgroundColor3=Badge.colour(t[k]) end
		for i,b in ipairs(tabs) do highlight(b,i==tab) end
		if reuse then
			for _,choice in ipairs(choices) do
				local active=(choice.key=="template" or choice.key=="classic") and Badge.key(t)==choice.signature or t[choice.key]==choice.value
				highlight(choice.button,active)
				choice.label.TextColor3=choice.button.TextColor3
			end
			return
		end
		choices={}
		options:ClearAllChildren()
		if tab==7 then
			for i,a in ipairs(Badge.classics) do
				tile("classic",i,Badge.clubs[a[4]],(i-1)%3*230,math.floor((i-1)/3)*84,222)
			end
			return
		end
		if tab==8 then
			for i=18,25 do
				tile("badge",i,Data.mascots[i],(i-18)%2*344,math.floor((i-18)/2)*84,335)
			end
			return
		end
		if tab==9 then inscriptions() return end
		if tab==6 then
			for i=1,16 do tile("template",i,Data.mascots[i],(i-1)%4*172,math.floor((i-1)/4)*84,165) end
			return
		end
		if tab==5 then colours() return end
		if tab==4 then
			for j,list in ipairs({Badge.edges,Badge.plates}) do
				for i,name in ipairs(list) do
					local idx=i-1+(j-1)*6
					tile(j==1 and "edge" or "plate",i,(j==1 and "Rim " or "Inset ")..name,idx%3*230,math.floor(idx/3)*84,222)
				end
			end
			return
		end
		local k=({"shape","backdrop","badge"})[tab]
		local list=({Badge.shapes,Badge.fields,Data.mascots})[tab]
		for i,name in ipairs(list) do
			if i<=16 then tile(k,i,name,(i-1)%4*172,math.floor((i-1)/4)*84,165) end
		end
	end
	for i,name in ipairs({"SHAPE","BACKDROP","LOGO","FINISH","COLOURS","PRESETS"}) do
		tabs[i]=button(content,name,369+(i-1)*115,64,108,46,function() tab=i refresh() end)
	end
	for i,name in ipairs({"CLASSIC","EMBLEMS","LETTERING"}) do
		tabs[6+i]=button(content,name,369+(i-1)*230,9,222,43,function()
			tab=6+i
			if tab==9 and t.shape<13 then
				remember()
				t.shape=14
			end
			refresh()
		end)
	end
	button(content,"SHUFFLE",24,480,154,48,function()
		remember()
		for _,key in ipairs({"shape","backdrop","edge","plate","badge"}) do t[key]=math.random(Data.options[key]) end
		local palette={}
		for i,n in ipairs(Badge.palette) do palette[i]=n end
		for _,key in ipairs(Badge.layers) do t[key]=table.remove(palette,math.random(#palette)) end
		refresh()
	end)
	button(content,"UNDO",190,480,158,48,function()
		if #history==0 then status.Text="No earlier changes in this edit." return end
		t=table.remove(history)
		refresh()
	end)
	button(content,"NO LOGO",369,480,144,48,function() set("badge",17) end)
	button(content,"CANCEL",523,480,138,48,function() show("DESIGN",original) end)
	button(content,"KEEP DRAFT",671,480,167,48,function() show("DESIGN",t) end)
	local apply=button(content,"APPLY DESIGN",849,480,202,48,function()
		local r=action("style",t)
		if r.applied then show("DESIGN",t,r.message) else status.Text=r.message end
	end)
	highlight(apply,true)
	refresh()
end

screens.TRADES=function(response)
	local r=response or action("list")
	title(content,"TRADE DUPLICATES")
	heading(24,50,1000,r.message~="" and r.message or "Only spare standard copies. You keep your last copy and all shiny cards.")
	option("REFRESH",24,96,160,function() show("TRADES") end)
	option("WITHDRAW",195,96,164,function() show("TRADES",action("cancel")) end)
	local function desc(k)
		local e=Data.BY_KEY[k]
		return e.player.name.."  /  "..(e.edition or e.club.name)
	end
	heading(385,102,666,r.mine and "Offering "..desc(r.mine) or "Select one sticker to offer.")
	heading(24,148,430,"YOUR SPARES")
	heading(486,148,560,"MANAGERS IN THIS SERVER")
	local left=scroller(content,24,188,440,380)
	local right=scroller(content,486,188,570,380)
	local n=0
	for _,e in ipairs(ALL) do
		local rec=collection[e.key]
		if rec and rec.count>1 and rec.count>rec.shiny and not e.youth then
			n=n+1
			local k=e.key
			btn(left,desc(k),0,0,424,40,THEME.panel2,14).Activated:Connect(function() show("TRADES",action("post",k)) end)
		end
	end
	if n==0 then text(left,"No spare standard cards yet.",0,0,400,32,16,THEME.dim) end
	if #r.board==0 then text(right,"No other offers yet. Refresh after a friend lists one.",0,0,540,44,16,THEME.dim) end
	for _,o in ipairs(r.board) do
		local caption=(o.incoming and "ACCEPT" or "REQUEST").."   "..o.name.."   /   "..desc(o.key)
		btn(right,caption,0,0,548,50,o.incoming and THEME.good or THEME.panel2,14).Activated:Connect(function()
			if r.mine and not locked then
				show("TRADES",action(o.incoming and "accept" or "request",{id=o.id,give=r.mine,take=o.key}))
			end
		end)
	end
end

local MENU = {
	{ "CLUB", "CLUB" },
	{ "SQUAD", "SQUAD" },
	{ "TACTICS", "TACTICS" },
	{ "PLAY MATCH", "PLAY" },
	{ "GROUND", "GROUND" },
	{ "PACKS", "PACKS" },
	{ "STICKER BOOK", "BOOK" },
	{"SEASON","SEASON"},{"CLUB STUDIO","DESIGN"},{"TRADES","TRADES"},
}
for i, m in ipairs(MENU) do
	local b = btn(sidebar, m[1], 12, 10 + (i - 1) * 54, 176, 46, THEME.panel2, 17)
	b.Name = "Menu" .. m[2]
	menuButtons[m[2]] = b
	b.MouseButton1Click:Connect(function()
		if locked then
			return
		end
		show(m[2])
	end)
end
text(sidebar, "FCG League", 12, APP_H - 60 - 40, 176, 30, 12, THEME.dim, Enum.Font.Gotham, Enum.TextXAlignment.Center)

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
		refit()
		tidyPrompts()
	end
end)


-- Cheer locally in short waves near the camera. Stop tracking removed parts.
local crowd={}
local function track(p)
	-- Construct the sign locally so the server only replicates ten numbers.
	if p.Name=="SignGui" and p:IsA("SurfaceGui") then
		local design=p:GetAttribute("CrestDesign")
		if design and not p:FindFirstChild("ClubCrest") then
			local style=Badge.decode(design)
			if style then Badge.mount(p,Data.style(style),8,9,132) end
		end
		return
	end
	if p.Name=="Scarf" or p.Name=="AwayFlag" or p.Name=="CheerShirt" or p.Name=="CheerHead" or p.Name=="CheerCap" then
		crowd[p]=p.CFrame
	end
end
local grounds=workspace:WaitForChild("Grounds")
grounds.DescendantAdded:Connect(track)
grounds.DescendantRemoving:Connect(function(p) crowd[p]=nil end)
for _,p in ipairs(grounds:GetDescendants()) do track(p) end
local elapsed=0
RunService.RenderStepped:Connect(function()
 local o=kitOrbit
 if not o or not gui.Enabled then return end
 local a=(os.clock()-o.start)*.85
 local d=o.distance
 o.camera.CFrame=CFrame.lookAt(o.focus+Vector3.new(math.sin(a)*d,d*.035,math.cos(a)*d),o.focus)
end)
RunService.Heartbeat:Connect(function(dt)
	elapsed=elapsed+dt
	if elapsed<.08 or not workspace.CurrentCamera then return end
	elapsed=0
	local eye=workspace.CurrentCamera.CFrame.Position
	local t=os.clock()*5
	for p,rest in pairs(crowd) do
		local pos=rest.Position
		if (pos-eye).Magnitude<190 then
			local rise=math.max(0,math.sin(t+pos.X*.16+pos.Z*.21))^4
			p.CFrame=rest+Vector3.new(0,.65*rise,0)
		end
	end
end)
