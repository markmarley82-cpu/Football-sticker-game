-- HALL OF FAME (Mark, 20-21 Dec 2026: "Hall of fame for top goal scorer, best team, best etc with lights
-- and frame photos and a statue for the best player"; whole game; "make it in the arch stadium's grounds").
-- ModuleScript named exactly HallOfFame in ServerScriptService or ReplicatedStorage (StickerServer requires it).
--
-- What's counted (on each profile, profile.hall, saved): goals per player key (career, for your club),
-- clean sheets, games, wins, your strongest XI ever; plus the trophies already saved. Counted wherever a match
-- gives XP (StickerServer giveXP), so friendlies (no XP since 21 Dec) don't count here.
-- Six whole-game boards, each an OrderedDataStore "HallOfFame_v1" scoped by board id, key = UserId:
--   scorer     TOP GOALSCORER   most goals by one player for one club (the plaque names the player)
--   team       BEST TEAM        strongest starting XI ever picked
--   trophies   MOST TROPHIES    league/cup trophies + Server Cups + Champions Leagues
--   games      MOST GAMES       matches played
--   cleansheets CLEAN SHEETS    matches without conceding
--   wins       BEST PLAYER      most matches won: number 1 gets the STATUE (his Roblox avatar, in gold)
-- Names shown: Roblox usernames, club names (already filtered when they were set) and sticker names.
-- A small info DataStore ("HallOfFameInfo_v3", key "u<UserId>") keeps the club name and the top scorer's name.
--
-- The building (code-built, like WorldArt): a marble hall with gold trim beside League Arch, open at the front.
-- Each board has a spotlit gold frame with number 1's avatar photo and two small frames for 2 and 3, a title
-- banner and a plaque. The statue stands on a plinth in the middle. HallOfFame.AT sets where (the builder
-- checks it in Studio). The server reads the boards every HallOfFame.REFRESH seconds and redraws.
local HallOfFame = {}

HallOfFame.STORE = "HallOfFame_v3" -- fresh start (Mark 25 Dec 2026)
HallOfFame.INFO_STORE = "HallOfFameInfo_v3"
HallOfFame.REFRESH = 300 -- seconds between reads of the boards
HallOfFame.SUBMIT_GAP = 60 -- a player's boards are written at most once a minute
HallOfFame.AT = Vector3.new(897, 0, -154) -- north of League Arch's concourse (its edge is Z -123), facing it
HallOfFame.BOARDS = {
	{ id = "scorer", title = "TOP GOALSCORER", unit = "GOALS" },
	{ id = "team", title = "BEST TEAM", unit = "RATED" },
	{ id = "trophies", title = "MOST TROPHIES", unit = "TROPHIES" },
	{ id = "games", title = "MOST GAMES", unit = "GAMES" },
	{ id = "cleansheets", title = "CLEAN SHEETS", unit = "CLEAN SHEETS" },
	{ id = "wins", title = "BEST PLAYER", unit = "WINS", statue = true },
}

local ctx = { now = os.time }
local nameCache = {} -- userId -> name
local sent = setmetatable({}, { __mode = "k" }) -- profile -> { board id -> value written, at = time }
local cache -- { at, boards = { id -> { { id, value, name, club, scorer } } } }

function HallOfFame.init(c)
	for k, v in pairs(c) do ctx[k] = v end
end

-- a fresh profile.hall, or a saved one cleaned
function HallOfFame.clean(saved)
	-- PLAYER CAREERS (22 Dec): goals, games and trophies per player key, for your club. They stay if he's sold or swapped.
	local h = { goals = {}, apps = {}, honours = {}, cleanSheets = 0, bestTeam = 0, games = 0, wins = 0 }
	if type(saved) ~= "table" then return h end
	for _, field in ipairs({ "goals", "apps", "honours" }) do
		local n = 0
		for k, v in pairs(type(saved[field]) == "table" and saved[field] or {}) do
			local g = math.floor(tonumber(v) or 0)
			if type(k) == "string" and #k <= 60 and g > 0 and g < 1e6 and n < 2500 then -- more than every sticker in the game
				h[field][k] = g
				n += 1
			end
		end
	end
	h.cleanSheets = math.clamp(math.floor(tonumber(saved.cleanSheets) or 0), 0, 1e6)
	h.bestTeam = math.clamp(math.floor(tonumber(saved.bestTeam) or 0), 0, 99)
	h.games = math.clamp(math.floor(tonumber(saved.games) or 0), 0, 1e7)
	h.wins = math.clamp(math.floor(tonumber(saved.wins) or 0), 0, h.games)
	return h
end

-- after a real match: goals = { [sticker key] = goals this match }, scored, conceded, rating = the XI's strength
function HallOfFame.record(profile, goals, conceded, rating, scored, won) -- won = true: a level cup tie won on penalties
	profile.hall = profile.hall or HallOfFame.clean(nil)
	local h = profile.hall
	for key, n in pairs(goals or {}) do
		if type(key) == "string" and n > 0 then h.goals[key] = (h.goals[key] or 0) + n end
	end
	if conceded == 0 then h.cleanSheets += 1 end
	h.games = (h.games or 0) + 1
	if won or (tonumber(scored) or 0) > (tonumber(conceded) or 0) then h.wins = (h.wins or 0) + 1 end
	local r = math.floor(tonumber(rating) or 0)
	if r > h.bestTeam and r <= 99 then h.bestTeam = r end
end

-- one more on h[field] for every key in the list ("apps": they played; "honours": they won a trophy)
function HallOfFame.credit(profile, field, keys)
	profile.hall = profile.hall or HallOfFame.clean(nil)
	local list = profile.hall[field] or {}
	profile.hall[field] = list
	for _, key in ipairs(keys) do list[key] = (list[key] or 0) + 1 end
end
-- the same lad on a new card (a prospect grown, an academy lad trained): his career comes with him
function HallOfFame.move(profile, from, to)
	local h = profile.hall
	for _, field in ipairs(h and from ~= to and { "goals", "apps", "honours" } or {}) do
		local list = h[field]
		if list and list[from] then
			list[to] = (list[to] or 0) + list[from]
			list[from] = nil
		end
	end
end

-- a profile's six numbers, and the name of its top scorer
function HallOfFame.values(profile, Data)
	local h = profile.hall or HallOfFame.clean(nil)
	local best, bestKey = 0, nil
	for k, n in pairs(h.goals) do
		if n > best or (n == best and bestKey and k < bestKey) then best, bestKey = n, k end
	end
	local trophies = 0
	if profile.season and type(profile.season.trophies) == "table" then trophies += #profile.season.trophies end
	if type(profile.trophies) == "table" then
		trophies += (tonumber(profile.trophies.serverCups) or 0) + (tonumber(profile.trophies.championsLeagues) or 0)
	end
	local e = bestKey and Data and Data.BY_KEY[bestKey]
	return {
		scorer = best, team = h.bestTeam, trophies = trophies,
		games = h.games or 0, cleansheets = h.cleanSheets, wins = h.wins or 0,
	}, e and e.player.name or nil
end

local function call(what, fn)
	local ok, result = pcall(fn)
	if not ok and ctx.warn then ctx.warn("[HallOfFame] " .. what .. ": " .. tostring(result)) end
	return ok, result
end
local function ordered(id)
	local ok, s = call("store", function() return ctx.DataStoreService:GetOrderedDataStore(HallOfFame.STORE, id) end)
	return ok and s or nil
end

-- write a player's changed numbers (at most once a minute; force = leaving the game)
function HallOfFame.submit(userId, profile, Data, force)
	if not ctx.DataStoreService or type(userId) ~= "number" or userId <= 0 then return false end
	if profile.canSave == false then return false end -- his save didn't load: he's playing from nothing, and it would go over his real numbers
	local last = sent[profile]
	if not force and last and ctx.now() - last.at < HallOfFame.SUBMIT_GAP then return false end
	last = last or { values = {} }
	last.at = ctx.now()
	sent[profile] = last
	local values, scorer = HallOfFame.values(profile, Data)
	local wrote = 0
	for _, b in ipairs(HallOfFame.BOARDS) do
		local v = math.floor(values[b.id] or 0)
		if v > 0 and last.values[b.id] ~= v then
			local s = ordered(b.id)
			if s and call("write " .. b.id, function() s:SetAsync(tostring(userId), v) end) then
				last.values[b.id] = v
				wrote += 1
			end
		end
	end
	local info = { club = profile.clubName, scorer = scorer }
	if wrote > 0 and (last.club ~= info.club or last.scorer ~= info.scorer) then
		local ok, store = call("info store", function() return ctx.DataStoreService:GetDataStore(HallOfFame.INFO_STORE) end)
		if ok and store and call("write info", function() store:SetAsync("u" .. userId, info) end) then
			last.club, last.scorer = info.club, info.scorer
		end
	end
	return wrote > 0
end

local function cutText(s, most) -- at most this many bytes, never half a letter (half a letter can't be saved or sent)
	if type(s) ~= "string" or not utf8.len(s) then return "?" end
	if #s <= most then return s end
	while most > 0 and s:byte(most + 1) >= 0x80 and s:byte(most + 1) < 0xC0 do most -= 1 end
	return s:sub(1, most)
end
local function nameOf(id)
	if nameCache[id] then return nameCache[id] end
	local ok, name = call("name", function() return ctx.Players:GetNameFromUserIdAsync(id) end)
	if ok and type(name) == "string" then nameCache[id] = name return name end
	return "Player " .. id
end

-- the top three of every board (cached for REFRESH seconds; fresh = read again)
function HallOfFame.read(fresh)
	if not fresh and cache and ctx.now() - cache.at < HallOfFame.REFRESH then return cache.boards end
	if not ctx.DataStoreService then return nil end
	local boards, infos = {}, {}
	local okInfo, infoStore = call("info store", function() return ctx.DataStoreService:GetDataStore(HallOfFame.INFO_STORE) end)
	for _, b in ipairs(HallOfFame.BOARDS) do
		local s = ordered(b.id)
		local rows = {}
		local ok, page = false, nil
		if s then ok, page = call("read " .. b.id, function() return s:GetSortedAsync(false, 3):GetCurrentPage() end) end
		if ok and type(page) == "table" then
			for _, item in ipairs(page) do
				local id = tonumber(item.key)
				local value = math.floor(tonumber(item.value) or 0)
				if id and value > 0 then
					if infos[id] == nil then
						local got, info = false, nil
						if okInfo and infoStore then got, info = call("read info", function() return infoStore:GetAsync("u" .. id) end) end
						infos[id] = got and type(info) == "table" and info or false
					end
					local info = infos[id] or {}
					table.insert(rows, { id = id, value = value, name = nameOf(id),
						club = type(info.club) == "string" and cutText(info.club, 40) or nil,
						scorer = type(info.scorer) == "string" and cutText(info.scorer, 40) or nil })
				end
			end
		end
		boards[b.id] = rows
	end
	cache = { at = ctx.now(), boards = boards }
	return boards
end

-- the words on a board's plaque for one row
function HallOfFame.line(board, row, place)
	if not row then return place == 1 and "BE THE FIRST!" or "" end
	local what = board.id == "scorer" and row.scorer and string.format("%d GOALS (%s)", row.value, row.scorer)
		or string.format("%d %s", row.value, board.unit)
	return string.format("%d. %s%s  -  %s", place, row.name, row.club and ("  (" .. row.club .. ")") or "", what)
end

------------------------------------------------------------
-- THE BUILDING
------------------------------------------------------------
local GOLD, MARBLE, NAVY = Color3.fromRGB(212, 175, 55), Color3.fromRGB(236, 234, 228), Color3.fromRGB(20, 32, 70)
local W, D, H = 64, 40, 20 -- inside width, depth, wall height

local function part(parent, name, size, cf, colour, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function words(p, face, text, colour, name)
	local g = Instance.new("SurfaceGui")
	g.Name = name or "Words"
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.LightInfluence = 0
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = colour or GOLD
	t.Parent = g
	return t
end
-- GPT's Hall of Fame pictures (Data.ART hof-*): over the whole face; nil until uploaded, so the live words show instead
local function sign(p, art, scale)
	local ok, image = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData", 3)).art("hof-" .. art)
	end)
	if not ok or image == "" then return nil end
	local g = Instance.new("SurfaceGui")
	g.Name = "Art"
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.LightInfluence = 0
	g.ZOffset = -1 -- under the plaque's words
	g.Parent = p
	local i = Instance.new("ImageLabel")
	i.Name = "Picture"
	i.BackgroundTransparency = 1
	i.Size = UDim2.fromScale(1, 1)
	i.ScaleType = scale or Enum.ScaleType.Fit
	i.Image = image
	i.Parent = g
	return i
end
local function brass(p, t) -- the plaque's words stay live, inside the picture's screws
	if not sign(p, "plaque", Enum.ScaleType.Stretch) then return end
	t.Position, t.Size = UDim2.fromScale(0.1, 0.19), UDim2.fromScale(0.8, 0.62)
end
local function photo(p, face, name)
	local g = Instance.new("SurfaceGui")
	g.Name = name or "Photo"
	g.Face = face
	g.LightInfluence = 0.4
	g.Parent = p
	local i = Instance.new("ImageLabel")
	i.Name = "Picture"
	i.BackgroundColor3 = NAVY
	i.Size = UDim2.fromScale(1, 1)
	i.ScaleType = Enum.ScaleType.Crop
	i.Image = ""
	i.Parent = g
	local q = Instance.new("TextLabel")
	q.Name = "Empty"
	q.BackgroundTransparency = 1
	q.Size = UDim2.fromScale(1, 1)
	q.Text = "?"
	q.TextScaled = true
	q.Font = Enum.Font.GothamBlack
	q.TextColor3 = GOLD
	q.Parent = g
	return i
end
-- a gold picture frame facing `look` (a unit direction), centred at `at`, s studs square
local function frame(parent, name, at, look, s)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	local cf = CFrame.lookAt(at, at + look)
	part(m, "GoldFrame", Vector3.new(s + 0.8, s + 0.8, 0.3), cf, GOLD, Enum.Material.Foil)
	local canvas = part(m, "Canvas", Vector3.new(s, s, 0.2), cf * CFrame.new(0, 0, -0.1), NAVY)
	photo(canvas, Enum.NormalId.Front, "Photo")
	local edge = part(m, "FrameArt", Vector3.new(s * 1.3, s * 1.3, 0.05), cf * CFrame.new(0, 0, -0.26), GOLD)
	edge.Transparency = 1
	if not sign(edge, "frame", Enum.ScaleType.Stretch) then edge:Destroy() end
	return m
end
-- a spotlight in a little gold lamp, shining from `from` towards `to`
local function spot(parent, from, to, name)
	local lamp = part(parent, name or "Spotlight", Vector3.new(0.8, 0.5, 0.8), CFrame.lookAt(from, to), GOLD, Enum.Material.Neon)
	local l = Instance.new("SpotLight")
	l.Face = Enum.NormalId.Front
	l.Brightness = 4
	l.Range = 22
	l.Angle = 55
	l.Color = Color3.fromRGB(255, 236, 200)
	l.Parent = lamp
	return lamp
end

-- one board: title banner, big frame (1st), two small frames (2nd, 3rd), plaque; on a wall facing `look`
local function board(parent, b, at, look, side)
	local m = Instance.new("Model")
	m.Name = "Board_" .. b.id
	m.Parent = parent
	local right = side -- unit vector along the wall
	local up = Vector3.new(0, 1, 0)
	local banner = part(m, "Banner", Vector3.new(12, 1.6, 0.3), CFrame.lookAt(at + up * 16.2, at + up * 16.2 + look), NAVY)
	if not sign(banner, b.id) then words(banner, Enum.NormalId.Front, b.title, GOLD, "Title") end
	frame(m, "First", at + up * 10.6, look, 7)
	frame(m, "Second", at + up * 4.6 - right * 3.2, look, 3.4)
	frame(m, "Third", at + up * 4.6 + right * 3.2, look, 3.4)
	local plaque = part(m, "Plaque", Vector3.new(12, 2.4, 0.3), CFrame.lookAt(at + up * 1.9 + look * 0.6, at + up * 1.9 + look * 1.6), GOLD, Enum.Material.Foil)
	local t = words(plaque, Enum.NormalId.Front, "BE THE FIRST!", NAVY, "Plaque")
	brass(plaque, t)
	t.Font = Enum.Font.GothamBold
	spot(m, at + up * 18.6 + look * 5, at + up * 10.6, "Spotlight")
	return m
end

-- the hall, empty frames; HallOfFame.show fills it in
function HallOfFame.build(parent, at)
	at = at or HallOfFame.AT
	local m = Instance.new("Model")
	m.Name = "HallOfFame"
	local c = CFrame.new(at) -- local frame: the front (open side) faces +Z, towards League Arch
	local function P(name, size, x, y, z, colour, material)
		return part(m, name, size, c * CFrame.new(x, y, z), colour, material)
	end
	P("Floor", Vector3.new(W + 4, 1, D + 4), 0, 0.5, 0, MARBLE, Enum.Material.Marble)
	P("Carpet", Vector3.new(8, 0.05, D), 0, 1.03, 2, Color3.fromRGB(150, 20, 30), Enum.Material.Fabric)
	P("BackWall", Vector3.new(W + 4, H, 2), 0, H / 2 + 1, -D / 2 - 1, MARBLE, Enum.Material.Marble)
	P("LeftWall", Vector3.new(2, H, D + 4), -W / 2 - 1, H / 2 + 1, 0, MARBLE, Enum.Material.Marble)
	P("RightWall", Vector3.new(2, H, D + 4), W / 2 + 1, H / 2 + 1, 0, MARBLE, Enum.Material.Marble)
	P("Roof", Vector3.new(W + 6, 1, D + 6), 0, H + 1.5, 0, MARBLE, Enum.Material.Marble)
	P("GoldTrimBack", Vector3.new(W + 4, 0.6, 0.4), 0, H + 0.6, -D / 2 + 0.2, GOLD, Enum.Material.Foil)
	P("GoldTrimLeft", Vector3.new(0.4, 0.6, D), -W / 2 + 0.2, H + 0.6, 0, GOLD, Enum.Material.Foil)
	P("GoldTrimRight", Vector3.new(0.4, 0.6, D), W / 2 - 0.2, H + 0.6, 0, GOLD, Enum.Material.Foil)
	for _, x in ipairs({ -W / 2 + 2, -10, 10, W / 2 - 2 }) do
		P("Column", Vector3.new(2.4, H, 2.4), x, H / 2 + 1, D / 2, MARBLE, Enum.Material.Marble)
		P("ColumnCap", Vector3.new(3, 0.8, 3), x, H + 0.6, D / 2, GOLD, Enum.Material.Foil)
	end
	local lintel = P("Sign", Vector3.new(W + 4, 3.4, 1), 0, H - 1, D / 2 + 1, NAVY)
	local lp = c * Vector3.new(0, H - 1, D / 2 + 1)
	lintel.CFrame = CFrame.lookAt(lp, lp + c:VectorToWorldSpace(Vector3.new(0, 0, 1))) -- the lettered face looks out at the people walking in
	if not sign(lintel, "sign") then words(lintel, Enum.NormalId.Front, "HALL OF FAME", GOLD, "Sign") end
	-- a warm glow under the roof
	for _, x in ipairs({ -20, 0, 20 }) do
		local lamp = P("CeilingLamp", Vector3.new(2, 0.4, 2), x, H + 0.8, 0, Color3.fromRGB(255, 240, 210), Enum.Material.Neon)
		local l = Instance.new("PointLight")
		l.Brightness = 1.5
		l.Range = 30
		l.Color = Color3.fromRGB(255, 236, 200)
		l.Parent = lamp
	end
	-- the boards: three on the back wall, one on each side wall
	local back, front = c:VectorToWorldSpace(Vector3.new(0, 0, 1)), nil
	local along = c:VectorToWorldSpace(Vector3.new(1, 0, 0))
	local spots = {
		scorer = { c * Vector3.new(-20, 1, -D / 2 + 0.3), back, along },
		team = { c * Vector3.new(0, 1, -D / 2 + 0.3), back, along },
		trophies = { c * Vector3.new(20, 1, -D / 2 + 0.3), back, along },
		games = { c * Vector3.new(-W / 2 + 0.3, 1, -2), along, -back },
		cleansheets = { c * Vector3.new(W / 2 - 0.3, 1, -2), -along, back },
	}
	front = back
	for _, b in ipairs(HallOfFame.BOARDS) do
		local s = spots[b.id]
		if s then board(m, b, s[1], s[2], s[3]) end
	end
	-- the statue's plinth in the middle, and its plaque
	local plinth = P("StatuePlinth", Vector3.new(7, 3, 7), 0, 2.5, 4, MARBLE, Enum.Material.Marble)
	P("PlinthTrim", Vector3.new(7.4, 0.4, 7.4), 0, 4.1, 4, GOLD, Enum.Material.Foil)
	local sp = P("StatuePlaque", Vector3.new(6, 2, 0.3), 0, 2.4, 7.6, GOLD, Enum.Material.Foil)
	local pp = c * Vector3.new(0, 2.4, 7.6)
	sp.CFrame = CFrame.lookAt(pp, pp + back)
	local t = words(sp, Enum.NormalId.Front, "BEST PLAYER\nBE THE FIRST!", NAVY, "Plaque")
	brass(sp, t)
	t.Font = Enum.Font.GothamBold
	plinth:SetAttribute("Top", 4.3)
	spot(m, c * Vector3.new(-6, H - 1, 12), c * Vector3.new(0, 8, 4), "StatueLightLeft")
	spot(m, c * Vector3.new(6, H - 1, 12), c * Vector3.new(0, 8, 4), "StatueLightRight")
	m:SetAttribute("StatueAt", c * Vector3.new(0, 4.3, 4))
	m:SetAttribute("StatueFacing", front)
	m.Parent = parent
	return m
end

local function setPhoto(fr, row)
	local canvas = fr and fr:FindFirstChild("Canvas")
	local g = canvas and canvas:FindFirstChild("Photo")
	if not g then return end
	local pic, empty = g:FindFirstChild("Picture"), g:FindFirstChild("Empty")
	if pic then
		pic.Image = row and string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=420&h=420", row.id) or ""
	end
	if empty then empty.Visible = row == nil end
end

-- fill the hall in from HallOfFame.read(); makeStatue(userId) returns a gold statue model (or nil)
function HallOfFame.show(hall, boards, makeStatue)
	if not hall or not boards then return end
	for _, b in ipairs(HallOfFame.BOARDS) do
		local rows = boards[b.id] or {}
		local m = hall:FindFirstChild("Board_" .. b.id)
		if m then
			setPhoto(m:FindFirstChild("First"), rows[1])
			setPhoto(m:FindFirstChild("Second"), rows[2])
			setPhoto(m:FindFirstChild("Third"), rows[3])
			local plaque = m:FindFirstChild("Plaque")
			local g = plaque and plaque:FindFirstChild("Plaque")
			local t = g and g:FindFirstChild("Text")
			if t then
				local lines = {}
				for i = 1, 3 do
					local l = HallOfFame.line(b, rows[i], i)
					if l ~= "" then table.insert(lines, l) end
				end
				t.Text = table.concat(lines, "\n")
			end
		end
		if b.statue then
			local sp = hall:FindFirstChild("StatuePlaque")
			local g = sp and sp:FindFirstChild("Plaque")
			local t = g and g:FindFirstChild("Text")
			if t then
				t.Text = rows[1] and string.format("BEST PLAYER\n%s  -  %d WINS", rows[1].name, rows[1].value) or "BEST PLAYER\nBE THE FIRST!"
			end
			local top = rows[1] and rows[1].id
			if hall:GetAttribute("StatueOf") ~= top then
				local old = hall:FindFirstChild("Statue")
				if old then old:Destroy() end
				hall:SetAttribute("StatueOf", nil) -- (only once he's standing there: if Roblox doesn't answer, the next go tries again)
				if top and makeStatue then
					local statue = makeStatue(top)
					if statue then
						hall:SetAttribute("StatueOf", top)
						statue.Name = "Statue"
						local at, facing = hall:GetAttribute("StatueAt"), hall:GetAttribute("StatueFacing")
						-- (in the hall first: outside it his parts aren't joined up yet and he measures 30 studs, so he hung in the air with
						-- his head through the roof)
						statue.Parent = hall
						local _, size = statue:GetBoundingBox()
						if size.Y > 15 then statue:ScaleTo(statue:GetScale() * 15 / size.Y) end -- a very tall hat
						statue:PivotTo(CFrame.lookAt(at, at + facing))
						local middle, tall = statue:GetBoundingBox()
						statue:PivotTo(statue:GetPivot() + Vector3.new(0, at.Y + tall.Y / 2 - middle.Position.Y, 0)) -- feet on the plinth
					end
				end
			end
		end
	end
end

-- a gold statue of a Roblox player's avatar (server only: CreateHumanoidModelFromUserId yields)
function HallOfFame.statue(userId)
	local ok, model = call("statue", function() return ctx.Players:CreateHumanoidModelFromUserId(userId) end)
	if not ok or not model then return nil end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.Color = GOLD
			d.Material = Enum.Material.Foil
			if d:IsA("MeshPart") then d.TextureID = "" end
		elseif d:IsA("SpecialMesh") then
			d.TextureId = ""
		elseif d:IsA("BodyColors") or d:IsA("SurfaceAppearance") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("Decal") or d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	pcall(function() model:ScaleTo(2.2) end)
	return model
end

-- the server's loop: build once, then read and redraw every REFRESH seconds
function HallOfFame.start(parent)
	local hall = HallOfFame.build(parent)
	task.spawn(function()
		while hall.Parent do
			local ok, err = pcall(function() HallOfFame.show(hall, HallOfFame.read(true), HallOfFame.statue) end)
			if not ok and ctx.warn then ctx.warn("[HallOfFame] " .. tostring(err)) end
			task.wait(HallOfFame.REFRESH)
		end
	end)
	return hall
end

return HallOfFame
