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

-- CARD ARTWORK: upload the blank card frames (Window > Asset Manager >
-- Import), right-click each one > Copy Asset ID, and paste the
-- number in below, e.g. "rbxassetid://1234567890".
-- Leave them as "" to use the plain built-in card instead.
local CARD_IMAGE = ""
local RARE_IMAGE = ""
local LOGO_IMAGE = ""
local PACK_IMAGE = ""
local BOOK_IMAGE = ""
local BACK_IMAGE = ""
local CRESTS_A = ""
local CRESTS_B = ""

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

------------------------------------------------------------
local CardPlayer = require(ReplicatedStorage:WaitForChild("CardPlayer"))
local buildAvatar = CardPlayer.mount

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

-- Sheet coordinates stay attached to club names when the roster is reordered.
local crestIndex={
	["Not So Real Madrid"]=1,
	["Barcelonely"]=2,
	["Manchester Untied"]=3,
	["Liverpuddle"]=4,
	["Arsenull"]=5,
	["Chelsea Buns"]=6,
	["Spurz"]=7,
	["Bayern Munchies"]=8,
	["Paris Saint-Germaine"]=9,
	["Juventusk"]=10,
	["Ajacks"]=11,
	["Celtick"]=12,
	["Rangerz"]=13,
	["Manchester Kitty"]=14,
	["Newcastle Unitea"]=15,
	["Aston Vanilla"]=16,
	["Athletic-ish Madrid"]=17,
	["Inter Milamb"]=18,
	["AC Milan-Ese"]=19,
	["Nappoli"]=20,
	["Borussia Dortmunch"]=21,
	["Benficka"]=22,
	["Linfeeld"]=23,
	["Glentoe-Ran"]=24,
	["Crustaders"]=25,
	["Cliftonvillains"]=26,
}
local function crest(badge,club,ring)
	local n=crestIndex[club.name]
	local sheet=n and (n<=16 and CRESTS_A or CRESTS_B) or ""
	if sheet=="" then
		local initials=""
		for c in club.name:gmatch("%f[%a]%a") do initials=initials..c end
		outline(label(badge,initials:upper(),UDim2.fromScale(1,1),UDim2.new()))
		return
	end
	badge.BackgroundTransparency=1
	ring.Enabled=false
	local icon=Instance.new("ImageLabel")
	icon.BackgroundTransparency=1
	icon.Size=UDim2.fromScale(1,1)
	icon.ScaleType=Enum.ScaleType.Fit
	icon.Image=sheet
	local cell=(n-1)%16
	local x,y=cell%4+1,math.floor(cell/4)+1
	local xs=n<=16 and {11,259,512,766,1024} or {26,268,511,754,998}
	local ys=n<=16 and {10,263,511,760,1016} or {20,266,512,757,1008}
	icon.ImageRectOffset=Vector2.new(xs[x],ys[y])
	icon.ImageRectSize=Vector2.new(xs[x+1]-xs[x],ys[y+1]-ys[y])
	icon.Parent=badge
end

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
	crest(badge,entry.club,badgeRing)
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
	crest(badge,entry.club,ring)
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

-- Lobby and in-game shortcut
local lobby=Instance.new("Frame")
lobby.Name="FCGLeague"
lobby.Size=UDim2.fromScale(1,1)
lobby.BackgroundColor3=Color3.fromRGB(10,23,56)
lobby.Parent=gui
local gradient=Instance.new("UIGradient")
gradient.Color=ColorSequence.new(Color3.fromRGB(12,107,136),Color3.fromRGB(8,14,46))
lobby.BackgroundColor3=Color3.new(1,1,1)
gradient.Rotation=65
gradient.Parent=lobby
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromOffset(680,610)
panel.BackgroundTransparency=1
panel.Parent=lobby
local scale=Instance.new("UIScale")
scale.Parent=panel
local function resizeLobby()
	local sz=lobby.AbsoluteSize
	scale.Scale=math.max(.1,math.min(1.4,sz.X/710,sz.Y/636))
end
lobby:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeLobby)
resizeLobby()
local function art(parent,id,x,y,w,h)
	local img=Instance.new("ImageLabel")
	img.Image=id
	img.BackgroundTransparency=1
	img.ScaleType=Enum.ScaleType.Fit
	img.Position=UDim2.fromScale(x,y)
	img.Size=UDim2.fromScale(w,h)
	img.Parent=parent
	return img
end
local gold=Color3.fromRGB(255,186,18)
local teal=Color3.fromRGB(0,166,178)
if LOGO_IMAGE~="" then art(panel,LOGO_IMAGE,.25,0,.5,.39)
else
	outline(label(panel,"FCG",UDim2.fromOffset(520,144),UDim2.fromOffset(80,10)))
	outline(label(panel,"LEAGUE",UDim2.fromOffset(340,70),UDim2.fromOffset(170,150),gold))
end
local function tile(x,id,title,color,icon)
	local b=button(panel,"",UDim2.fromOffset(310,218),UDim2.fromOffset(x,250),color)
	if id~="" then art(b,id,.25,.045,.5,.68)
	else outline(label(b,icon,UDim2.fromScale(.84,.56),UDim2.fromScale(.08,.1))) end
	outline(label(b,title,UDim2.fromScale(.88,.18),UDim2.fromScale(.06,.76)))
	return b
end
local openBtn=tile(18,PACK_IMAGE,"OPEN PACK",gold,"★")
local bookBtn=tile(352,BOOK_IMAGE,"MY STICKERS",teal,"FCG")
local info=label(panel,"Loading squad...",UDim2.fromOffset(650,68),UDim2.fromOffset(15,478),Color3.new(1,1,1),Enum.Font.GothamBold)
local leave=button(panel,"RETURN TO GAME",UDim2.fromOffset(310,42),UDim2.fromOffset(185,562),Color3.fromRGB(34,67,116))
local shortcut=button(gui,"FCG LEAGUE",UDim2.fromOffset(164,42),UDim2.fromOffset(14,14),teal)
shortcut.Visible=false
leave.Activated:Connect(function() lobby.Visible=false shortcut.Visible=true end)
shortcut.Activated:Connect(function() shortcut.Visible=false lobby.Visible=true end)
local hud=lobby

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
local busy = false
local loaded=false

local function collectedCount()
	local n = 0
	for _ in pairs(collection) do
		n += 1
	end
	return n
end

local function refreshHud()
	if not loaded then return end
	local left = math.max(0, secondsToNext)
	info.Text = string.format("Stickers: %d / %d     Packs: %d\nFree pack in %d:%02d%s", collectedCount(), #ALL, packs, math.floor(left / 60), math.floor(left % 60), saving and "" or "\n(not saving!)")
	openBtn.BackgroundColor3 = packs > 0 and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(110, 110, 110)
end

------------------------------------------------------------
-- OPENING A PACK
------------------------------------------------------------
local function applyState(state)
	if not state then
		return
	end
	loaded=true
	packs = state.packs
	secondsToNext = state.secondsToNext
	collection = state.collection
	saving = state.saving
	refreshHud()
end

local function tween(obj,duration,props)
	local t=TweenService:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
	t:Play()
	return t
end
local function tear(o)
	local packet=Instance.new("Frame")
	packet.AnchorPoint=Vector2.new(.5,.5)
	packet.Position=UDim2.fromScale(.5,.54)
	packet.Size=UDim2.fromScale(.8,.52)
	packet.BackgroundTransparency=1
	packet.Parent=o
	local aspect=Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio=2/3
	aspect.Parent=packet
	local halves={}
	for i=1,2 do
		local half=Instance.new("Frame")
		half.Size=UDim2.fromScale(1,i==1 and .19 or .81)
		half.Position=UDim2.fromScale(0,i==1 and 0 or .19)
		half.BackgroundColor3=i==1 and gold or teal
		half.BackgroundTransparency=PACK_IMAGE=="" and 0 or 1
		half.Parent=packet
		if PACK_IMAGE~="" then
			local img=art(half,PACK_IMAGE,0,0,1,1)
			img.ScaleType=Enum.ScaleType.Stretch
			img.ImageRectOffset=Vector2.new(0,i==1 and 0 or 292)
			img.ImageRectSize=Vector2.new(1024,i==1 and 292 or 1244)
		elseif i==2 then outline(label(half,"FCG",UDim2.fromScale(.9,.4),UDim2.fromScale(.05,.25))) end
		halves[i]=half
	end
	task.wait(.3)
	tween(halves[1],.38,{Position=UDim2.fromScale(.85,-1),Rotation=32})
	tween(halves[2],.42,{Position=UDim2.fromScale(-.25,1.7),Rotation=-12}).Completed:Wait()
	packet:Destroy()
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
		info.Text="Pack unavailable. Try again."
		busy = false
		return
	end
	applyState(result.state)
	local cardCount = #result.cards

	local o = overlay()
	tear(o)
	local title = label(o, "PACK OPENED!", UDim2.new(1, 0, 0, 50), UDim2.fromOffset(0, TOP), Color3.fromRGB(255, 214, 0))
	outline(title)

	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 290)
	row.Position = UDim2.new(0, 0, 0.5, -145)
	row.Parent = o
	local layout = Instance.new("UIListLayout")
	layout.SortOrder=Enum.SortOrder.LayoutOrder
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 14)
	layout.Parent = row
	-- shrink to fit small screens
	local camera = workspace.CurrentCamera
	local fit = Instance.new("UIScale")
	fit.Scale = math.clamp(math.min((camera.ViewportSize.Y-260)/320,(camera.ViewportSize.X-40)/(cardCount*194)),.15,1)
	row.AnchorPoint=Vector2.new(.5,.5)
	row.Position=UDim2.fromScale(.5,.51)
	row.Size=UDim2.fromOffset(cardCount*194,290)
	fit.Parent = row

	for i, pulled in ipairs(result.cards) do
		local entry = Data.BY_KEY[pulled.key]
		local shiny = pulled.shiny
		local isNew = pulled.isNew

		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(180, 270)
		holder.LayoutOrder = i
		holder.Parent = row
		local back=art(holder,BACK_IMAGE,0,0,1,1)
		if BACK_IMAGE=="" then
			back.BackgroundTransparency=0
			back.BackgroundColor3=teal
			corner(back,12)
			outline(label(back,"FCG",UDim2.fromScale(.9,.3),UDim2.fromScale(.05,.35),gold))
		end
		back.AnchorPoint=Vector2.new(.5,.5)
		back.Position=UDim2.fromScale(.5,1.25)
		back.Rotation=15
		tween(back,.18,{Position=UDim2.fromScale(.5,.5),Rotation=0}).Completed:Wait()
		tween(back,.12,{Size=UDim2.fromScale(.01,1)}).Completed:Wait()
		back:Destroy()
		local card=makeCard(entry,shiny)
		card.AnchorPoint=Vector2.new(.5,.5)
		card.Position=UDim2.fromScale(.5,.5)
		card.Size=UDim2.fromScale(.01,1)
		card.Parent=holder
		tween(card,.16,{Size=UDim2.fromScale(1,1)}).Completed:Wait()
		if shiny then
			title.Text="RARE!  "..string.upper(entry.player.name)
			for j=1,10 do
				local angle=j*math.pi/5
				local star=label(holder,"★",UDim2.fromOffset(24,24),UDim2.fromScale(.45,.45),gold)
				star.ZIndex=5
				tween(star,.62,{Position=UDim2.fromScale(.45+.73*math.cos(angle),.45+.58*math.sin(angle)),TextTransparency=1,Rotation=120})
				game:GetService("Debris"):AddItem(star,.7)
			end
		end

		if isNew then
			local tag = label(holder, "NEW!", UDim2.fromOffset(70, 26), UDim2.new(0.5, -35, 1, 4), Color3.fromRGB(90, 255, 140))
			outline(tag)
		end
		task.wait(shiny and REVEAL_DELAY or .09)
	end

	local done = button(o, "DONE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -90), Color3.fromRGB(0, 170, 180))
	done.Activated:Connect(function()
		o:Destroy()
		hud.Visible = true
		busy = false
	end)
end

------------------------------------------------------------
-- THE STICKER BOOK
------------------------------------------------------------
local function openBook()
	if busy or not loaded then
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
	grid.CellSize = UDim2.fromOffset(144, 216)
	grid.CellPadding = UDim2.fromOffset(12, 30)
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local items={}
	local order = 0
	for _, entry in ipairs(ALL) do
		local rec = collection[entry.key]
		if rec then
			order += 1
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = order
			holder.Parent = scroll
			table.insert(items,{entry=entry,holder=holder,shiny=rec.shiny>0})
			if rec.count > 1 then
				local dup = label(holder, "x" .. rec.count, UDim2.fromOffset(60, 24), UDim2.new(0.5, -30, 1, 2), Color3.new(1, 1, 1))
				outline(dup)
			end
		end
	end
		local function visibleCards()
		if grid.AbsoluteContentSize.Y == 0 then return end
		local top=scroll.AbsolutePosition.Y
		local bottom=top+scroll.AbsoluteSize.Y
		for _,item in ipairs(items) do
			local y=item.holder.AbsolutePosition.Y
			if y+item.holder.AbsoluteSize.Y>=top-80 and y<=bottom+80 then
				if not item.card then
					item.card=makeCard(item.entry,item.shiny)
					item.card.Parent=item.holder
				end
			elseif item.card then
				item.card:Destroy()
				item.card=nil
			end
		end
	end
	local queued=false
	local function schedule()
		if queued then return end
		queued=true
		task.defer(function()
			queued=false
			if scroll.Parent then visibleCards() end
		end)
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(schedule)
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule)
	grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(schedule)
	schedule()

	if order == 0 then
		label(scroll, "No stickers yet. Open a pack!", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 40))
	end

	local close = button(o, "CLOSE", UDim2.fromOffset(200, 50), UDim2.new(0.5, -100, 1, -70), Color3.fromRGB(0, 170, 180))
	close.Activated:Connect(function()
		o:Destroy()
		hud.Visible = true
		busy = false
	end)
end

openBtn.Activated:Connect(function()
	task.spawn(openPack)
end)
bookBtn.Activated:Connect(openBook)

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
