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
local prices = {} -- product id -> Robux price Roblox told us
local L = Data.LOOKS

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
	if item and item.image and item.image ~= "" then
		local art = Instance.new("ImageLabel")
		art.Name = "LooksFrameArt"
		art.BackgroundTransparency = 1
		art.Image = item.image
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
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 1 / 30 then return end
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
local function priceOf(item)
	local id = tonumber(item.id) or 0
	if id == 0 then return item.price end
	if prices[id] then return prices[id] end
	prices[id] = item.price
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(id, Enum.InfoType.Product) end)
		local p = ok and type(info) == "table" and tonumber(info.PriceInRobux)
		if p then prices[id] = p end
	end)
	return item.price
end

local function short(name)
	return (name:gsub(" MASCOT", ""):gsub(" FRAME", ""):gsub(" BOOTS", ""))
end

-- A tile's picture: the uploaded icon, a mascot in 3D, a framed sample card, or a coloured block.
local function picture(ui, tile, item, x, y, w, h, kit)
	if item.icon and item.icon ~= "" then
		local i = Instance.new("ImageLabel")
		i.Name = "Icon"
		i.BackgroundTransparency = 1
		i.Image = item.icon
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
	local back = ui.btn(content, "BACK", ui.CW - backW - (PHONE and 8 or 16), PHONE and 3 or 8, backW, PHONE and 30 or 40, T.panel2, PHONE and 15 or 18)
	back.Name = "LooksBack"
	back.Activated:Connect(function() if not busy() then ui.show("GROUND") end end)

	-- TABS
	local tabsY = PHONE and 38 or 56
	local tabW = math.floor((ui.CW - pad * 2 - 5 * 6) / #L.tabs)
	for i, name in ipairs(L.tabs) do
		local b = ui.btn(content, name, pad + (i - 1) * (tabW + 6), tabsY, tabW, PHONE and 30 or 38, name == tab and T.accent or T.panel2, PHONE and 12 or 16, name == tab and T.header or T.text)
		b.Name = "LooksTab_" .. name
		b.Activated:Connect(function() if not busy() then redraw(nil, name) end end)
	end

	-- FEATURED THIS WEEK (no countdown, no discount: it's just first)
	local featured = L.BY_KEY[st.featured or ""]
	local y = tabsY + (PHONE and 36 or 46)
	if featured then
		local strip = ui.box(content, pad, y, ui.CW - pad * 2, PHONE and 30 or 40, T.panel, "Featured")
		ui.corner(strip, 6)
		local t = ui.text(strip, "★ FEATURED THIS WEEK: " .. featured.name .. "  " .. (PHONE and "" or "· " .. featured.about), 10, 0, ui.CW - pad * 2 - (PHONE and 100 or 150), PHONE and 30 or 40, PHONE and 12 or 16, T.accent, Enum.Font.GothamBlack)
		t.TextTruncate = Enum.TextTruncate.AtEnd
		local see = ui.btn(strip, "SEE IT", ui.CW - pad * 2 - (PHONE and 86 or 130), 3, PHONE and 80 or 120, PHONE and 24 or 34, T.accent, PHONE and 12 or 15, T.header)
		see.Name = "LooksFeatured"
		see.Activated:Connect(function()
			if not busy() then redraw(nil, featured.tab) end
		end)
		y += PHONE and 34 or 48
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
	local cols = PHONE and 3 or 5
	local tileW = math.floor((ui.CW - pad * 2 - 14 - (cols - 1) * 10) / cols)
	local tileH = PHONE and 150 or 214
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
	local picH = PHONE and 62 or 100
	for i, item in ipairs(list) do
		local tile = ui.box(grid, 0, 0, tileW, tileH, T.panel, "Look_" .. item.key)
		tile.LayoutOrder = i
		ui.corner(tile, 8)
		if item == featured then
			local s = Instance.new("UIStroke")
			s.Color, s.Thickness = T.accent, 3
			s.Parent = tile
		end
		picture(ui, tile, item, 4, 4, tileW - 8, picH, kit)
		local nameY = picH + 6
		local n = ui.text(tile, item.name, 6, nameY, tileW - 12, PHONE and 18 or 22, PHONE and 12 or 15, T.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		n.TextScaled = true
		local about = item.about
		if item.bundle then
			local sum = 0
			for _, k in ipairs(item.items) do sum += L.BY_KEY[k].price end
			about = string.format("%d looks. Worth R$ %d, save R$ %d.", #item.items, sum, sum - item.price)
		end
		if not PHONE then
			local a = ui.text(tile, about, 6, nameY + 22, tileW - 12, 40, 14, T.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			a.TextYAlignment = Enum.TextYAlignment.Top
		end
		local by = tileH - (PHONE and 34 or 46)
		local bh = PHONE and 30 or 40
		local have = owned(item, st, ui)
		local inUse = item.slot and (st.pick[item.slot] == item.key or st.trying == item.key)
		local function button(caption, name, x, w, colour, go)
			local b = ui.btn(tile, caption, x, by, w, bh, colour, PHONE and 12 or 15, colour == T.accent and T.header or T.text)
			b.Name = name .. "_" .. item.key
			b.Activated:Connect(function() if not busy() then go() end end)
			return b
		end
		local full, half = tileW - 12, math.floor((tileW - 16) / 2)
		if item.soon then
			ui.text(tile, "COMING SOON", 6, by, full, bh, PHONE and 12 or 15, T.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		elseif have and item.slot then
			local x = 6
			if item.words then
				button("WORDS", "LooksWords", 6, half, T.panel2, function() words(item) end)
				x = 10 + half
			end
			button(inUse and "IN USE ✓" or "USE", "LooksUse", x, item.words and half or full, inUse and T.good or T.accent, function()
				answer(LooksShop.ask("pick", item.key))
			end)
		elseif have then
			ui.text(tile, "OWNED", 6, by, full, bh, PHONE and 13 or 16, T.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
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
					button("R$ " .. shopItem.price, "LooksBuy", x, w, T.accent, function()
						local m = ui.shopBuy(item.pass or Data.SHOP.celebration.key)
						redraw(m)
					end)
				end
			elseif id ~= 0 or st.tester then
				button(st.tester and "FREE" or ("R$ " .. priceOf(item)), "LooksBuy", x, w, T.accent, function()
					answer(LooksShop.ask("buy", item.key))
				end)
			else
				-- not made on Roblox yet: the price shows, no BUY button
				ui.text(tile, "R$ " .. item.price, x, by, w, bh, PHONE and 13 or 16, T.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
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
		local head = ui.text(panel, item.words == "ads" and "YOUR WORDS ON THE AD BOARDS" or "NAME YOUR STAND (e.g. The Mark Lindsay Stand)", 12, 6, w - 24, 28, PHONE and 13 or 17, T.accent, Enum.Font.GothamBlack)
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
-- Not made on Roblox yet (id 0) = "R$ 49 SOON" and no button. nil = no next level.
function LooksShop.upgradeCaption(id, level)
	local levels = L.upgrades[id]
	local x = levels and levels[level + 1]
	if not x then return nil end
	if (tonumber(x.id) or 0) == 0 then return "R$ " .. x.price .. " SOON", false end
	return "R$ " .. priceOf(x), true
end

return LooksShop
