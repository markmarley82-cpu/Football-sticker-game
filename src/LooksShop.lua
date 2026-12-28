-- LOOKS SHOP screens and client looks. ModuleScript named exactly `LooksShop` in ReplicatedStorage.
-- StickerBook calls LooksShop.screen(ui, tab, message) for screens.LOOKS, LooksShop.frameCard to
-- put a card frame on a sticker, and LooksShop.startWorld() once (mascots at the grounds).
-- The server (LooksServer) decides everything; this only shows and asks. Looks only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
local MascotArt
do
	local m = ReplicatedStorage:FindFirstChild("MascotArt") or ReplicatedStorage:WaitForChild("MascotArt", 5)
	local ok, mod = pcall(function() return m and require(m) end)
	if ok and type(mod) == "table" then MascotArt = mod end
end

local LooksShop = {}
LooksShop.state = nil -- the server's last answer (looks = { owned, pick, words, tester, canSave, trying, featured })
LooksShop.tab = "STADIUM"
local L = Data.LOOKS

-- PREVIEW PICTURES (Mark, 19 Dec: "Every looks item needs a preview picture"): ChatGPT's 480 x 320 product
-- diagrams (art/looks-product-guide, round10/robux-dlc-previews_<key>; ids in docs/art/import-19dec-ids.csv),
-- one per Data.LOOKS key, shown big on every tile and on the FEATURED strip. Not Studio captures: check
-- them against the real look. item.preview in Data.LOOKS (if ever set) wins over this table.
-- GPT's 20 Dec shop pictures (PRs #59-#63, docs/art/import-20dec-c-ids.csv) replace 43 of these: stadium,
-- goals, frames, kits, mascots. Boots, hair and the other kits keep the earlier pictures.
LooksShop.PREVIEWS = {
	adBoards = "rbxassetid://100719323007653",
	arch = "rbxassetid://96632401244039",
	bootsCherry = "rbxassetid://94074320006348",
	bootsCitrus = "rbxassetid://102670515770281",
	bootsCobalt = "rbxassetid://79861593559449",
	bootsGlowAqua = "rbxassetid://99591629876201",
	bootsGlowLime = "rbxassetid://95615429791807",
	bootsOnyx = "rbxassetid://106977931032356",
	bootsOrchid = "rbxassetid://116123275026676",
	bootsPearl = "rbxassetid://116825950186357",
	bundleBoots = "rbxassetid://71992543449746",
	bundleFrames = "rbxassetid://75610330481823",
	bundleGoalParty = "rbxassetid://104310360618475",
	bundleMakeover = "rbxassetid://80758402240547",
	bundleMascots = "rbxassetid://81978604578460",
	bundleMatchday = "rbxassetid://91034039622861",
	colourLights = "rbxassetid://111938185375132",
	extraLights = "rbxassetid://113929422142118",
	finishMetallic = "rbxassetid://70809333402334",
	finishNeon = "rbxassetid://77928731027797",
	flags = "rbxassetid://111721040236727",
	flares = "rbxassetid://130343584105887",
	frameDiamond = "rbxassetid://75895162049428",
	frameFlaming = "rbxassetid://96406249376157",
	frameGold = "rbxassetid://136063251283894",
	frameIce = "rbxassetid://85764771814546",
	frameLightning = "rbxassetid://93420752337376",
	frameRainbow = "rbxassetid://117009351177530",
	goalCeleb = "rbxassetid://108409260688970",
	goalConfetti = "rbxassetid://140253482982358",
	goalFireworks = "rbxassetid://94262902975606",
	goalLightning = "rbxassetid://137191051620198",
	goalSmoke = "rbxassetid://102116092782610",
	hairBuns = "rbxassetid://83552411275971",
	hairCrew = "rbxassetid://86141756394152",
	hairMohawk = "rbxassetid://86326970797706",
	hairQuiff = "rbxassetid://112177883416532",
	kitFlash = "rbxassetid://80777813975194",
	kitGold = "rbxassetid://76143806359375",
	kitNeon = "rbxassetid://120804944921562",
	kitPitch = "rbxassetid://82056167878453",
	kitRetro = "rbxassetid://96887595201598",
	ledRoof = "rbxassetid://133639475418202",
	lightShow = "rbxassetid://123010326860625",
	mascotBadger = "rbxassetid://92178866223803",
	mascotBear = "rbxassetid://116745619796716",
	mascotBulldog = "rbxassetid://130003686579736",
	mascotFox = "rbxassetid://83013046200322",
	mascotSeagull = "rbxassetid://72168163907648",
	mascotSheep = "rbxassetid://72395125672936",
	mosaic = "rbxassetid://117213488093946",
	nameSign = "rbxassetid://78476258706097",
	paintChequers = "rbxassetid://95310521793783",
	paintClub = "rbxassetid://120136347124532",
	paintStripes = "rbxassetid://103631254249877",
	preFireworks = "rbxassetid://95781560856593",
	scarfWall = "rbxassetid://113693588132625",
	standName = "rbxassetid://102502412212850",
	statue = "rbxassetid://88727116758002",
	tifo = "rbxassetid://117055563495048",
	tunnel = "rbxassetid://116481086322006",
}
-- Round 9 shop icons (art/robux-looks icons/, 256 x 256): used for a tile only if it has no preview. Matched
-- from each item's art= path in Data.LOOKS (assets/robux-looks/icons/<name>.png = round9/icons_<name>).
LooksShop.ICONS = {
	["ad-board"] = "rbxassetid://126641704068903",
	["argyle"] = "rbxassetid://85604422559740",
	["banner"] = "rbxassetid://82214784789823",
	["bolt"] = "rbxassetid://136557143499200",
	["cassette"] = "rbxassetid://100237362001850",
	["cherry"] = "rbxassetid://132213492655364",
	["circuit"] = "rbxassetid://137514078590702",
	["citrus"] = "rbxassetid://91114729719143",
	["cobalt"] = "rbxassetid://113911969676023",
	["coils"] = "rbxassetid://102207582577541",
	["comet"] = "rbxassetid://112678804407522",
	["confetti"] = "rbxassetid://70471499120206",
	["crew"] = "rbxassetid://113138014518107",
	["diamond"] = "rbxassetid://98725590445499",
	["double-buns"] = "rbxassetid://129733826579167",
	["entrance-arch"] = "rbxassetid://112058357873726",
	["equaliser"] = "rbxassetid://138932649591473",
	["firework"] = "rbxassetid://133689318462229",
	["flag"] = "rbxassetid://103935314246552",
	["flaming"] = "rbxassetid://70460095081281",
	["flash-pack"] = "rbxassetid://115532102577377",
	["flat-top"] = "rbxassetid://77226009079345",
	["fringe"] = "rbxassetid://127613916450376",
	["glow-aqua"] = "rbxassetid://135443102916650",
	["glow-lime"] = "rbxassetid://83999314830964",
	["gold"] = "rbxassetid://110313466290996",
	["ice"] = "rbxassetid://113896385412185",
	["laser"] = "rbxassetid://133932765809438",
	["legend-plinth"] = "rbxassetid://126428511762926",
	["lightning"] = "rbxassetid://77290556607807",
	["liquid-silver"] = "rbxassetid://131969363965749",
	["long-bob"] = "rbxassetid://102191377943698",
	["mohawk"] = "rbxassetid://96358245528855",
	["neon-mint"] = "rbxassetid://123631256948996",
	["neon-pack"] = "rbxassetid://86380128530357",
	["neon-rose"] = "rbxassetid://126842424729082",
	["onyx"] = "rbxassetid://109027623370263",
	["orbit"] = "rbxassetid://98261444577240",
	["orchid"] = "rbxassetid://122461728333139",
	["pearl"] = "rbxassetid://119540147348545",
	["pixels"] = "rbxassetid://132325688059423",
	["prism"] = "rbxassetid://116750319248883",
	["pulse"] = "rbxassetid://125644472893620",
	["quiff"] = "rbxassetid://114924541674896",
	["rainbow"] = "rbxassetid://119101017217052",
	["rally"] = "rbxassetid://101516905429949",
	["retro-pack"] = "rbxassetid://95234024482705",
	["scarf"] = "rbxassetid://83044839949458",
	["shockwave"] = "rbxassetid://127709884207591",
	["smoke-flare"] = "rbxassetid://130733464264058",
	["smoke-puff"] = "rbxassetid://78537556544633",
	["solar-gold"] = "rbxassetid://132540433850943",
	["speedway"] = "rbxassetid://87216641882196",
	["sprint"] = "rbxassetid://113711390756318",
	["stand-chequers"] = "rbxassetid://110355253692666",
	["stand-metallic"] = "rbxassetid://71292817999279",
	["stand-neon"] = "rbxassetid://113521850191620",
	["stand-stripes"] = "rbxassetid://138154173191946",
	["sundial"] = "rbxassetid://85865377124365",
	["sunset"] = "rbxassetid://128729439065520",
	["terraces"] = "rbxassetid://131560879704248",
	["tifo"] = "rbxassetid://124259033578671",
	["twin-fangs"] = "rbxassetid://74293536370800",
}
-- Round 9 card frames: 512 x 768 runtime overlays, stretched edge to edge over a 2:3 sticker (frameCard).
LooksShop.FRAME_ART = {
	diamond = "rbxassetid://127020834297347",
	flaming = "rbxassetid://84524614090694",
	gold = "rbxassetid://113844272838821",
	ice = "rbxassetid://75145354971917",
	lightning = "rbxassetid://123949920981792",
	rainbow = "rbxassetid://125527603682610",
}

local function remote(name)
	local r = ReplicatedStorage:FindFirstChild("StickerRemotes")
	return r and r:FindFirstChild(name)
end

-- Ask the server (kind, value). Returns its answer, or nil.
function LooksShop.ask(kind, value)
	local fn = remote("LooksAction")
	if not fn then return nil end
	local ok, out = pcall(function() return fn:InvokeServer(kind, value) end)
	if ok and type(out) == "table" then
		LooksShop.state = out.looks
		return out
	end
	return nil
end

------------------------------------------------------------
-- CARD FRAMES: drawn in code (a coloured edge) until GPT's frames/ art is uploaded
-- (item.image in Data.LOOKS), then the picture goes over the card as well.
------------------------------------------------------------
local FRAME_LOOK = {
	gold = { { 255, 222, 90 }, { 196, 140, 20 } },
	flaming = { { 255, 210, 40 }, { 255, 60, 20 } },
	ice = { { 225, 250, 255 }, { 90, 170, 255 } },
	lightning = { { 255, 250, 130 }, { 130, 90, 255 } },
	diamond = { { 255, 255, 255 }, { 160, 210, 255 } },
	rainbow = { { 255, 70, 70 }, { 255, 210, 60 }, { 70, 220, 110 }, { 70, 150, 255 }, { 190, 90, 255 } },
}
local function frameItem(frame)
	for _, x in ipairs(L.items) do
		if x.frame == frame then return x end
	end
end

-- frame = "gold", "flaming"... ("" or nil = take it off). Not on your own player-manager card
-- (it has its own frame).
function LooksShop.frameCard(card, frame)
	for _, c in ipairs(card:GetChildren()) do
		if c.Name == "LooksFrame" or c.Name == "LooksFrameArt" then c:Destroy() end
	end
	local look = frame and FRAME_LOOK[frame]
	if not look or card:FindFirstChild("ManagerFrame") then return end
	local stroke = Instance.new("UIStroke")
	stroke.Name = "LooksFrame"
	stroke.Thickness = 5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Parent = card
	local keys = {}
	for i, c in ipairs(look) do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#look - 1), Color3.fromRGB(c[1], c[2], c[3]))
	end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(keys)
	g.Rotation = 45
	g.Parent = stroke
	local item = frameItem(frame)
	local image = (item and item.image and item.image ~= "" and item.image) or LooksShop.FRAME_ART[frame]
	if image then
		local art = Instance.new("ImageLabel")
		art.Name = "LooksFrameArt"
		art.BackgroundTransparency = 1
		art.Image = image
		art.ScaleType = Enum.ScaleType.Stretch
		art.Size = UDim2.fromScale(1, 1)
		art.ZIndex = 9
		art.Parent = card
	end
end

-- Your frame in use ("" = none): the server sets it on you, so it's right on every screen.
function LooksShop.myFrame(player)
	return (player or Players.LocalPlayer):GetAttribute("CardFrame") or ""
end

------------------------------------------------------------
-- MASCOTS: the server puts a LooksMascot marker in the ground; each player's own game builds
-- ChatGPT's mascot there and walks it up and down the forecourt, waving. Only near the camera.
------------------------------------------------------------
function LooksShop.startWorld()
	if not MascotArt or LooksShop.worldStarted then return end
	LooksShop.worldStarted = true
	local grounds = workspace:WaitForChild("Grounds")
	local holder = Instance.new("Folder")
	holder.Name = "LooksMascots"
	holder.Parent = workspace
	local live = {} -- marker -> { model, rig, kind, phase }
	local function add(spot)
		if not spot:IsA("BasePart") or spot.Name ~= "LooksMascot" or live[spot] then return end
		local kind = spot:GetAttribute("Kind")
		local model, rig = MascotArt.build(kind, holder, spot.CFrame * CFrame.new(0, 1.1, 52), spot:GetAttribute("Club") or Color3.new(0, 0.7, 0.7), spot:GetAttribute("Trim") or Color3.new(1, 1, 1))
		if model then live[spot] = { model = model, rig = rig, phase = math.random() * 50 } end
	end
	local function gone(spot)
		local m = live[spot]
		if m then
			m.model:Destroy()
			live[spot] = nil
		end
	end
	grounds.DescendantAdded:Connect(add)
	grounds.DescendantRemoving:Connect(gone)
	for _, d in ipairs(grounds:GetDescendants()) do add(d) end
	local acc = 0
	local UIS = game:GetService("UserInputService")
	local phone = UIS.TouchEnabled and not UIS.KeyboardEnabled -- phones: mascots stepped 15 times a second, not 30
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 1 / (phone and 15 or 30) then return end
		acc = 0
		local cam = workspace.CurrentCamera
		if not cam then return end
		local eye = cam.CFrame.Position
		local still = GuiService.ReducedMotionEnabled
		local parts, frames = {}, {}
		for spot, m in pairs(live) do
			if not spot.Parent then
				gone(spot)
			elseif (spot.Position - eye).Magnitude < 260 then
				local t = os.clock() + m.phase
				local s, c = math.sin(t * 0.12), math.cos(t * 0.12)
				local x = 36 * s
				local turn = math.abs(c) < 0.2 and math.pi or (c > 0 and -math.pi / 2 or math.pi / 2)
				local bob = still and 0 or math.abs(math.sin(t * 6)) * 0.15 * math.min(1, math.abs(c) * 4)
				local at = spot.CFrame * CFrame.new(x, 1.1 + bob, 52) * CFrame.Angles(0, turn, 0)
				local wave = still and 0 or (math.sin(t * 4) * 0.45 - 0.15)
				local p, f = MascotArt.pose(m.rig, at, wave)
				table.move(p, 1, #p, #parts + 1, parts)
				table.move(f, 1, #f, #frames + 1, frames)
			end
		end
		if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
	end)
end

------------------------------------------------------------
-- THE LOOKS SHOP SCREEN
------------------------------------------------------------
local function short(name)
	return (name:gsub(" MASCOT", ""):gsub(" FRAME", ""):gsub(" BOOTS", ""))
end

-- The preview picture for an item ("" / nil = none): item.preview, else ChatGPT's diagram for its key.
function LooksShop.previewOf(item)
	local p = item and (item.preview ~= "" and item.preview or LooksShop.PREVIEWS[item.key])
	if type(p) == "string" and p ~= "" then return p end
end
-- The small round 9 icon for an item: item.icon, else matched from its art= file name.
local function iconOf(item)
	if item.icon and item.icon ~= "" then return item.icon end
	local name = type(item.art) == "string" and item.art:match("^assets/robux%-looks/icons/(.+)%.png$")
	return name and LooksShop.ICONS[name]
end

-- A tile's picture: the preview (big), the uploaded icon, a mascot in 3D, a framed sample card, or a coloured block.
local function picture(ui, tile, item, x, y, w, h, kit)
	local preview = LooksShop.previewOf(item)
	if preview then
		local i = Instance.new("ImageLabel")
		i.Name = "Preview"
		i.BackgroundTransparency = 1
		i.Image = preview
		i.ScaleType = Enum.ScaleType.Fit
		i.Position, i.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		i.Parent = tile
		ui.corner(i, 6)
		return
	end
	local icon = iconOf(item)
	if icon then
		local i = Instance.new("ImageLabel")
		i.Name = "Icon"
		i.BackgroundTransparency = 1
		i.Image = icon
		i.ScaleType = Enum.ScaleType.Fit
		i.Position, i.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		i.Parent = tile
		return
	end
	if item.mascot and MascotArt then
		local vp = Instance.new("ViewportFrame")
		vp.Name = "MascotPreview"
		vp.BackgroundTransparency = 1
		vp.Position, vp.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		vp.Parent = tile
		local cam = Instance.new("Camera")
		cam.FieldOfView = 38
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 4, 12), Vector3.new(0, 3.4, 0))
		cam.Parent = vp
		vp.CurrentCamera = cam
		MascotArt.build(item.mascot, vp, CFrame.Angles(0, math.pi - 0.35, 0), kit.club, kit.trim)
		return
	end
	if item.frame and ui.sampleCard then
		local holder = ui.box(tile, x + math.floor((w - h * 2 / 3) / 2), y, math.floor(h * 2 / 3), h, Color3.new(0, 0, 0), "FramePreview")
		holder.BackgroundTransparency = 1
		local card = ui.sampleCard()
		if card then
			card.Parent = holder
			LooksShop.frameCard(card, item.frame)
		end
		return
	end
	local colour = item.boots and Color3.fromRGB(item.boots[1], item.boots[2], item.boots[3]) or kit.club
	local b = ui.box(tile, x + 6, y + 4, w - 12, h - 8, colour, "IconStandIn")
	ui.corner(b, 10)
	local t = ui.text(b, short(item.name), 4, 0, w - 20, h - 8, ui.PHONE and 13 or 17, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Parent = t
end

local function owned(item, st, ui)
	if item.pass then return ui.passes()[item.pass] == true end
	if item.celebration then return false end
	if item.bundle then
		for _, k in ipairs(item.items) do
			if not (st.tester or st.owned[k]) then return false end
		end
		return true
	end
	return st.tester or st.owned[item.key] == true
end

-- ui = { content, PHONE, CW, CH, THEME, box, text, btn, corner, title, show, sampleCard(),
--   kit() -> { club, trim }, passes() -> owned passes, shopBuy(key) -> message (old SHOP buy),
--   locked() -> true while busy }
function LooksShop.screen(ui, tab, message)
	tab = tab or LooksShop.tab
	LooksShop.tab = tab
	local T, PHONE, content = ui.THEME, ui.PHONE, ui.content
	ui.title(content, "LOOKS SHOP")
	local st = LooksShop.state
	if not st then
		local r = LooksShop.ask("state")
		st = r and r.looks
	end
	if not st then
		ui.text(content, "The looks shop isn't open just now. Try again in a moment.", 24, 70, ui.CW - 48, 40, 17, T.dim, Enum.Font.GothamBold)
		return
	end
	local kit = ui.kit()
	local pad = PHONE and 8 or 20
	local function redraw(msg, newTab) ui.show("LOOKS", newTab or tab, msg) end
	local function busy() return ui.locked() end

	-- BACK: the back rule, same size and place as every other screen (StickerBook screens.backButton)
	local backW = PHONE and 96 or 140
	local back = ui.btn(content, "BACK", ui.CW - backW - (PHONE and 8 or 16), PHONE and 3 or 8, backW, PHONE and 44 or 40, T.panel2, PHONE and 15 or 18)
	back.Name = "LooksBack"
	back.Activated:Connect(function() if not busy() then ui.back() end end)

	-- TABS
	local tabsY = PHONE and 50 or 56
	local tabW = math.floor((ui.CW - pad * 2 - 5 * 6) / #L.tabs)
	for i, name in ipairs(L.tabs) do
		local b = ui.btn(content, name, pad + (i - 1) * (tabW + 6), tabsY, tabW, PHONE and 44 or 38, name == tab and T.accent or T.panel2, PHONE and 12 or 16, name == tab and T.header or T.text)
		b.Name = "LooksTab_" .. name
		b.Activated:Connect(function() if not busy() then redraw(nil, name) end end)
	end

	-- FEATURED THIS WEEK (no countdown, no discount: it's just first)
	local featured = L.BY_KEY[st.featured or ""]
	local y = tabsY + (PHONE and 48 or 46)
	if featured then
		-- the strip is taller now: the featured item's preview picture on the left (3:2), words beside it
		local stripH = PHONE and 44 or 84
		local strip = ui.box(content, pad, y, ui.CW - pad * 2, stripH, T.panel, "Featured")
		ui.corner(strip, 6)
		local picW = 0
		local preview = LooksShop.previewOf(featured)
		if preview then
			local ph = stripH - 6
			picW = math.floor(ph * 3 / 2)
			local p = Instance.new("ImageLabel")
			p.Name = "FeaturedPreview"
			p.BackgroundTransparency = 1
			p.Image = preview
			p.ScaleType = Enum.ScaleType.Fit
			p.Position, p.Size = UDim2.fromOffset(3, 3), UDim2.fromOffset(picW, ph)
			p.Parent = strip
			ui.corner(p, 5)
			picW += 6
		end
		local textW = ui.CW - pad * 2 - (PHONE and 100 or 150) - picW
		local t = ui.text(strip, "★ FEATURED THIS WEEK: " .. featured.name, 8 + picW, PHONE and 2 or 6, textW, PHONE and 20 or 30, PHONE and 12 or 16, T.accent, Enum.Font.GothamBlack)
		t.TextTruncate = Enum.TextTruncate.AtEnd
		local a = ui.text(strip, featured.about, 8 + picW, PHONE and 22 or 38, textW, PHONE and 20 or 40, PHONE and 11 or 14, T.dim, Enum.Font.GothamBold)
		a.TextYAlignment = Enum.TextYAlignment.Top
		a.TextTruncate = Enum.TextTruncate.AtEnd
		local see = ui.btn(strip, "SEE IT", ui.CW - pad * 2 - (PHONE and 86 or 130), math.floor((stripH - (PHONE and 28 or 38)) / 2), PHONE and 80 or 120, PHONE and 28 or 38, T.accent, PHONE and 12 or 15, T.header)
		see.Name = "LooksFeatured"
		see.Activated:Connect(function()
			if not busy() then redraw(nil, featured.tab) end
		end)
		y += stripH + (PHONE and 4 or 8)
	end

	-- THE GRID
	local msgH = PHONE and 26 or 34
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "LooksGrid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Position = UDim2.fromOffset(pad, y)
	grid.Size = UDim2.fromOffset(ui.CW - pad * 2, ui.CH - y - msgH - 6)
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 8
	grid.Parent = content
	local cols = PHONE and 1 or 5
	local tileW = math.floor((ui.CW - pad * 2 - 14 - (cols - 1) * 10) / cols)
	-- the preview picture fills the top of the tile at 3:2 (ChatGPT's 480 x 320), so tiles are taller than before
	-- (were 150 / 214 with a 62 / 100 picture); the words and buttons under it keep their old room
	local picH = math.min(math.floor((tileW - 8) * 2 / 3), PHONE and 100 or 136)
	local tileH = picH + (PHONE and 12 or 114)
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(tileW, tileH)
	layout.CellPadding = UDim2.fromOffset(10, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	local list = {} -- this tab's items in table order, this week's featured one first
	if featured and featured.tab == tab then table.insert(list, featured) end
	for _, x in ipairs(tab == "BUNDLES" and L.bundles or L.items) do
		if x.tab == tab and x ~= featured then table.insert(list, x) end
	end

	local note -- the message line
	local words -- the words box, when open
	local function answer(r)
		if r and r.message and r.message ~= "" then redraw(r.message) end
	end
	for i, item in ipairs(list) do
		local tile = ui.box(grid, 0, 0, tileW, tileH, T.panel, "Look_" .. item.key)
		tile.LayoutOrder = i
		ui.corner(tile, 8)
		if item == featured then
			local s = Instance.new("UIStroke")
			s.Color, s.Thickness = T.accent, 3
			s.Parent = tile
		end
		picture(ui, tile, item, 4, 4, PHONE and 150 or tileW - 8, picH, kit)
		local nameY = PHONE and 6 or picH + 6
		local tx = PHONE and 162 or 6
		local tw = PHONE and tileW-362 or tileW-12
		local n = ui.text(tile, item.name, tx, nameY, tw, PHONE and 28 or 22, PHONE and 16 or 15, T.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		n.TextScaled = true
		local about = item.about
		if item.bundle then
			about = item.key == "bundleGoalParty" and "Three goal effects (choose one) plus a light show." or item.about
		end
		do
			local a = ui.text(tile, about, tx, nameY + (PHONE and 32 or 22), tw, PHONE and 70 or 40, 14, T.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			a.TextYAlignment = Enum.TextYAlignment.Top
			a.TextWrapped = true
		end
		local actions = PHONE and ui.box(tile,tileW-196,0,196,tileH,T.panel) or tile
		if PHONE then actions.BackgroundTransparency = 1 end
		local by = PHONE and 32 or tileH - 46
		local bh = PHONE and 48 or 40
		local have = owned(item, st, ui)
		local inUse = item.slot and (st.pick[item.slot] == item.key or st.trying == item.key)
		local function button(caption, name, x, w, colour, go)
			local b = ui.btn(actions, caption, x, by, w, bh, colour, PHONE and 12 or 15, colour == T.accent and T.header or T.text)
			b.Name = name .. "_" .. item.key
			b.Activated:Connect(function() if not busy() then go() end end)
			return b
		end
		local full, half = PHONE and 184 or tileW - 12, PHONE and 90 or math.floor((tileW - 16) / 2)
		if item.soon then
			ui.text(actions, "COMING SOON", 6, by, full, bh, PHONE and 12 or 15, T.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		elseif have and item.slot then
			local x = 6
			if item.words then
				button("WORDS", "LooksWords", 6, half, T.panel2, function() words(item) end)
				x = 10 + half
			end
			button(inUse and (item.goalfx and "REMOVE" or "IN USE ✓") or "USE", "LooksUse", x, item.words and half or full, inUse and T.good or T.accent, function()
				answer(LooksShop.ask("pick", item.key))
			end)
		elseif have then
			ui.text(actions, "OWNED", 6, by, full, bh, PHONE and 13 or 16, T.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		else
			local canTry = item.slot and not item.frame and not item.pass
			local x, w = 6, full
			if canTry then
				button(st.trying == item.key and "TRYING" or "TRY", "LooksTry", 6, half, T.panel2, function()
					answer(LooksShop.ask("try", item.key))
				end)
				x, w = 10 + half, half
			end
			local id = tonumber(item.id) or 0
			if item.pass or item.celebration then
				local pass
				for _, p in ipairs(Data.SHOP.passes) do
					if p.key == item.pass then pass = p end
				end
				local shopItem = pass or Data.SHOP.celebration
				if shopItem and (tonumber(shopItem.id) or 0) ~= 0 then
					local buy = button(st.tester and "FREE" or "CHECK", "LooksBuy", x, w, T.accent, function()
						local m = ui.shopBuy(item.pass or Data.SHOP.celebration.key)
						redraw(m)
					end)
					if not st.tester then ui.price(buy, shopItem, pass ~= nil) end
				end
			elseif id ~= 0 or st.tester then
				local buy = button(st.tester and "FREE" or "CHECK", "LooksBuy", x, w, T.accent, function()
					answer(LooksShop.ask("buy", item.key))
				end)
				if not st.tester then ui.price(buy, item, false) end
			else
				-- No live listing.
				ui.text(actions, "SOON", x, by, w, bh, PHONE and 13 or 16, T.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			end
		end
	end

	note = ui.text(content, message or (st.canSave == false and "Saving is off just now, so the shop is closed."
		or "Looks only: nothing here changes your team, packs or coins. Ask a grown-up before buying."),
		pad, ui.CH - msgH - 2, ui.CW - pad * 2, msgH, PHONE and 12 or 15, message and T.accent or T.dim, Enum.Font.GothamBold)
	note.Name = "LooksNote"

	-- YOUR OWN WORDS (ad boards / name a stand): typed here, filtered by Roblox on the server
	words = function(item)
		local old = content:FindFirstChild("LooksWordsPanel")
		if old then old:Destroy() end
		local w, h = math.min(ui.CW - pad * 2, 640), PHONE and 120 or 150
		local panel = ui.box(content, math.floor((ui.CW - w) / 2), math.floor((ui.CH - h) / 2), w, h, T.panel2, "LooksWordsPanel")
		panel.ZIndex = 20
		ui.corner(panel, 10)
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness = T.accent, 3
		s.Parent = panel
		local head = ui.text(panel, item.words == "ads" and "YOUR WORDS ON THE AD BOARDS" or "NAME YOUR STAND (e.g. The North Stand)", 12, 6, w - 24, 28, PHONE and 13 or 17, T.accent, Enum.Font.GothamBlack)
		head.ZIndex = 21
		local box = Instance.new("TextBox")
		box.Name = "LooksWordsBox"
		box.Position, box.Size = UDim2.fromOffset(12, PHONE and 38 or 44), UDim2.fromOffset(w - 24, PHONE and 32 or 42)
		box.Text = st.words and st.words[item.words] or ""
		box.PlaceholderText = string.format("%d to %d letters", L.WORDS_MIN, L.WORDS_MAX)
		box.ClearTextOnFocus = false
		box.TextSize = PHONE and 15 or 20
		box.Font = Enum.Font.GothamBold
		box.BackgroundColor3 = Color3.new(1, 1, 1)
		box.TextColor3 = Color3.new(0.1, 0.1, 0.15)
		box.ZIndex = 21
		box.Parent = panel
		ui.corner(box, 6)
		local save = ui.btn(panel, "SAVE", w - 12 - 150, h - (PHONE and 40 or 52), 150, PHONE and 32 or 42, T.accent, PHONE and 13 or 16, T.header)
		save.Name = "LooksWordsSave"
		save.ZIndex = 21
		local cancel = ui.btn(panel, "CANCEL", 12, h - (PHONE and 40 or 52), 130, PHONE and 32 or 42, T.panel, PHONE and 13 or 16)
		cancel.Name = "LooksWordsCancel"
		cancel.ZIndex = 21
		cancel.Activated:Connect(function() panel:Destroy() end)
		save.Activated:Connect(function()
			if busy() then return end
			answer(LooksShop.ask("words", { field = item.words, text = box.Text }) or { message = "Please retry in a moment." })
		end)
	end
end

-- The GROUND screen's second price for the next level of an upgrade: caption, buyable.
-- Not made on Roblox yet (id 0) = "SOON" and no button. nil = no next level.
function LooksShop.upgradeCaption(id, level)
	local levels = L.upgrades[id]
	local x = levels and levels[level + 1]
	if not x or L.coinsOnly[id] then return nil end
	if (tonumber(x.id) or 0) == 0 then return "SOON", false end
	return "CHECK", true, x
end

-- The ground is behind the match UI. Mirror its timed effects over either pitch.
function LooksShop.matchEffects(parent, x, y, w, h, club, goal, fireworks)
	local state = LooksShop.state
	local pick = state and state.pick or {}
	local fx = goal and pick.goalfx
	local smoke = goal and fx == "goalSmoke" or (not goal and pick.flares)
	local rockets = goal and fireworks or (not goal and pick.preFireworks)
	if not (fx or smoke or rockets or pick.lightShow) then return end
	local rng = Random.new()
	local calm = GuiService.ReducedMotionEnabled
	local tween = game:GetService("TweenService")
	local layer = Instance.new("Frame")
	layer.Name = "MatchdayEffects"
	layer.BackgroundTransparency = 1
	layer.ClipsDescendants = true
	layer.Position = UDim2.fromOffset(x,y)
	layer.Size = UDim2.fromOffset(w,h)
	layer.ZIndex = 8
	layer.Parent = parent
	game:GetService("Debris"):AddItem(layer, 2.2)
	local gold, white = Color3.fromRGB(255,211,74), Color3.new(1,1,1)
	local function draw(px,py,width,height,angle,color,alpha,dx,dy,duration,round)
		local p = Instance.new("Frame")
		p.AnchorPoint = Vector2.new(.5,.5)
		p.Position = UDim2.fromScale(px,py)
		p.Size = UDim2.fromOffset(width,height)
		p.BackgroundColor3 = color
		p.BackgroundTransparency = alpha
		p.BorderSizePixel = 0
		p.Rotation = angle
		p.ZIndex = 8
		if round then Instance.new("UICorner",p).CornerRadius = UDim.new(1,0) end
		p.Parent = layer
		local target = {BackgroundTransparency=1}
		if not calm then
			target.Position = UDim2.fromScale(px+dx,py+dy)
			if round then target.Size = UDim2.fromOffset(width*2,height*2) end
		end
		tween:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Linear),target):Play()
	end
	for _, edge in ipairs({.12,.88}) do
		if pick.lightShow then
			draw(edge,.3,w*.08,h*1.3,edge<.5 and -24 or 24,club:Lerp(white,.5),.68,(.5-edge)*.8,0,1.7)
		end
		if smoke then
			for i=1,9 do
				local size = h*rng:NextNumber(.09,.22)
				draw(edge+rng:NextNumber(-.08,.08),rng:NextNumber(.7,1),size,size,0,i%3==0 and white or club,.56,0,-.46,2,true)
			end
		end
		if rockets then
			for i=1,16 do
				local a = i*math.pi/8
				local dx,dy = math.cos(a)*.2*h/w, math.sin(a)*.2
				draw(edge+dx*.35,.27+dy*.35,3,h*.05,math.deg(a)-90,i%2==0 and gold or club,.05,dx,dy,1.5)
			end
		end
		if fx == "goalLightning" then
			local sign = edge<.5 and 1 or -1
			for i=1,5 do
				local a = (i%2==0 and 1 or -1)*sign*28
				draw(edge,.115*i,h*.024,h*.14,a,Color3.fromRGB(81,174,255),.24,0,0,1.3)
				draw(edge,.115*i,h*.009,h*.14,a,white,0,0,0,1)
			end
		end
	end
	if fx == "goalConfetti" then
		for i=1,42 do
			draw(rng:NextNumber(),rng:NextNumber(0,.48),5,11,rng:NextNumber(0,180),
				i%3==0 and gold or (i%2==0 and club or white),.04,rng:NextNumber(-.12,.12),.78,2)
		end
	end
end

return LooksShop
