-- MATCHDAY STREETS (GPT's art/matchday-streets, PR #49; Mark 20 Dec: "Get the matchday streets wired in").
-- ModuleScript named exactly MatchdayStreets in ReplicatedStorage, next to StreetArt (the part lists and
-- loops, made by tools/make_street_art.py). Missing either = no streets, everything else runs.
-- Looks only: nothing here reads or changes a match, coins or a save.
--
-- SERVER
--   Streets.build(ground, origin, levels, info, attendance)  from StadiumBuilder.build (before the south-row
--     turn, so it turns with the ground): food carts, club shop stall, selfie stand, flags, banners, home and
--     away turnstile gates, a home queue (more fans as attendance goes up) and four "characters" (Jules the
--     superfan, Rocket the fox mascot, the freestyler, a selfie fan), all in your kit, with your badge on the
--     flags, banners, selfie stand and coaches. Tea Hut / Club Shop upgrades and the Honours room (stands 3+)
--     keep their ground: the stalls in their way aren't built (GPT's README).
--   Streets.matchDay(ground, opts)  when a match plays at the ground (StickerServer broadcast): the visitors'
--     queue and coach in their colours, the team coach for big matches; fans walk in, the forecourt is quiet
--     while the match is on, then they walk out (cheering after a win).
--   Streets.parade(ground)  a new Server Cup / Champions League trophy: the open-top bus drives along the
--     street with the cup and cheering fans on the deck, and confetti (soft, no flashing).
-- CLIENT
--   Streets.startClient()  from StickerBook: plays GPT's 16-pose loops on each player's own screen, only for
--     grounds within RANGE of the camera (PHONE_RANGE on phones). The server never moves a street part after
--     building it, so this costs the server nothing.

local Streets = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Numbers to tune
Streets.RANGE = 160 -- studs from the camera: grounds further away are left still
Streets.PHONE_RANGE = 110
Streets.FPS = 30 -- how often the loops are stepped
Streets.PHONE_FPS = 15 -- phones (Mark 21 Dec: "phone is getting a bit choppy")
Streets.FAR_STEP = 0.5 -- seconds between updates of a far ground's matchday street (it isn't animated out there)
Streets.QUEUE_MIN, Streets.QUEUE_MAX = 2, 6 -- fans in each queue (by attendance)
Streets.WALK_SPEED = 4.6 -- studs a second
Streets.ARRIVE = 20 -- seconds of fans walking in when a match starts at the ground
Streets.LEAVE = 16 -- seconds of fans walking out after it
Streets.COACH_DRIVE = 5 -- seconds for a coach to pull in or away
Streets.PARADE_HOLD = 8 -- seconds the bus waits at the end of the parade before it goes
-- GPT had the turnstiles at X +-13, Z 59: inside the ground's front wall (GateWing, X 8-22 at Z 62), so they
-- go in front of it instead, and the queues one row further out (GPT's rows were 63.45 / 65.6 / 67.75).
Streets.GATE_X = 11.5 -- clear of the gate piers (X +-8), and also clear of the burger van (Tea Hut) and the Honours room (stands 3+)
Streets.GATE_AT_Z = 63.4 -- the turnstiles, against the wall's street side
Streets.QUEUE_Z = { 65.6, 67.75, 69.9 }
Streets.GATE_Z = 64.4 -- where walkers go in / come out
Streets.STREET_Z = 74 -- where walkers start / finish (pavement 66-70, road 70-82)

-- THE COACHES (Mark 24 Dec: "The bus needs fixed too"): one proper rounded coach for the away fans, the team, the open-top
-- parade and the one that pulls in before a match ("Arrival", StadiumBuilder). It replaces GPT's square ones, in the same
-- format: nose to -X, wheels on y 0, 22 x 6 studs, the open top's deck still at 8.04. flat = too small to cast a shadow.
Streets.COACHES = { AwayCoach = "AWAY FANS", TeamCoach = "TEAM", OpenTop = "CUP WINNERS" }
function Streets.coach(kind)
	local arrival, open = kind == "Arrival", kind == "OpenTop"
	local away = arrival or kind == "AwayCoach"
	local MAIN, TRIM = away and "Away" or "Home", away and "AwayTrim" or "Trim"
	local club, trim = away and { 242, 63, 73 } or { 6, 192, 189 }, away and { 255, 242, 203 } or { 255, 205, 35 }
	local NAVY, GLASS, BLACK, WHITE = { 19, 35, 67 }, { 26, 44, 74 }, { 21, 23, 42 }, { 246, 246, 240 }
	local parts, signs = {}, {}
	local function add(name, suffix, size, at, color, flat, shape)
		table.insert(parts, { name .. "_" .. #parts .. "_" .. suffix, size, at, color, g = "body", shape = shape, flat = flat })
		return #parts
	end
	local function box(suffix, x, y, z, w, h, d, color) return add("Part", suffix, { w, h, d }, { x, y, z }, color, true) end
	-- a round disc facing out of the side (axis z) or out of the end (axis x)
	local function disc(suffix, axis, x, y, z, across, thick, color)
		return add("Disc", suffix, { thick, across, across }, axis == "z" and { x, y, z, 0, 0, 1, 0, 1, 0, -1, 0, 0 } or { x, y, z }, color, true, "Cylinder")
	end
	-- a stripe leaning along the side
	local function slant(suffix, x, y, z, w, h, d, lean, color)
		local c, s = math.cos(lean), math.sin(lean)
		return add("Stripe", suffix, { w, h, d }, { x, y, z, c, -s, 0, s, c, 0, 0, 0, 1 }, color, true)
	end
	-- one layer of the coach, its corners rounded
	local function layer(suffix, y1, y2, long, wide, r, color, hollow)
		local y, h = (y1 + y2) / 2, y2 - y1
		if hollow then -- the open deck's sides
			for _, s in ipairs({ -1, 1 }) do
				add("Body", suffix, { long - 2 * r, h, hollow }, { 0, y, s * (wide - hollow) / 2 }, color)
				add("Body", suffix, { hollow, h, wide - 2 * r }, { s * (long - hollow) / 2, y, 0 }, color)
			end
		else
			add("Body", suffix, { long - 2 * r, h, wide }, { 0, y, 0 }, color)
			add("Body", suffix, { long, h, wide - 2 * r }, { 0, y, 0 }, color)
		end
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			add("Corner", suffix, { h, 2 * r, 2 * r }, { sx * (long / 2 - r), y, sz * (wide / 2 - r), 0, -1, 0, 1, 0, 0, 0, 0, 1 }, color, false, "Cylinder")
		end end
	end
	layer("Fixed", 0.7, 1.5, 21.5, 5.6, 1, NAVY)
	layer(MAIN, 1.5, 4.4, 22, 6, 1.1, club)
	layer(TRIM, 4.4, 4.62, 22.08, 6.08, 1.12, trim)
	layer("Fixed", 4.62, 7.1, 21.7, 5.8, 1.05, GLASS)
	if open then
		layer(MAIN, 7.1, 7.8, 22, 6, 1.1, club)
		layer("Fixed", 7.8, 8.04, 21.7, 5.7, 1, WHITE)
		layer(MAIN, 7.8, 9.36, 22, 6, 1.1, club, 0.2)
		layer(TRIM, 9.36, 9.55, 22.14, 6.14, 1.15, trim, 0.3)
	else
		layer(MAIN, 7.1, 7.5, 22, 6, 1.1, club)
		layer("Fixed", 7.5, 7.82, 21.5, 5.5, 1, WHITE)
		layer("Fixed", 7.82, 8.04, 20.5, 4.5, 0.9, WHITE)
		add("Body", "Fixed", { 5.4, 0.5, 2.8 }, { 3.6, 8.25, 0 }, { 214, 220, 226 })
		for i = -2, 2 do box("Fixed", 3.6 + i * 0.9, 8.52, 0, 0.3, 0.06, 2.2, { 120, 132, 148 }) end
		box("Fixed", -5, 8.1, 0, 1.6, 0.25, 1.6, { 214, 220, 226 })
	end
	local SKIN = { { 236, 188, 150 }, { 161, 91, 54 }, { 206, 150, 108 } }
	local HAIR = { { 92, 56, 34 }, { 28, 24, 28 }, { 214, 160, 70 } }
	for _, s in ipairs({ 1, -1 }) do
		local near = not arrival or s == 1 -- (the side nobody sees before a match goes without its details)
		for _, x in ipairs({ -7, 6.2 }) do
			disc("Fixed", "z", x, 1.25, s * 2.75, 3.1, 0.58, BLACK)
			disc("Fixed", "z", x, 1.2, s * 2.86, 2.4, 0.52, { 40, 42, 52 })
			disc("Metal", "z", x, 1.2, s * 2.9, 1.5, 0.52, { 196, 206, 218 })
			disc(TRIM, "z", x, 1.2, s * 2.93, 0.62, 0.52, trim)
		end
		if near then
			for i = 0, 6 do box("Fixed", -7.5 + i * 2.6, 5.86, s * 2.9, 0.16, 2.48, 0.1, NAVY) end
			for i, seat in ipairs({ 0, 1, 3 }) do -- the passengers, looking out
				local x = -6.2 + (s == 1 and seat or seat + 1) * 2.6
				local z = s * 2.9
				disc(MAIN, "z", x, 4.45, z, 1.8, 0.08, club)
				disc("Fixed", "z", x, 5.92, z, 1.24, 0.06, HAIR[i])
				local skin = SKIN[(i + (s == 1 and 0 or 1)) % 3 + 1]
				disc("Fixed", "z", x, 5.72, z, 1.1, 0.1, skin)
				for _, e in ipairs({ -0.2, 0.2 }) do disc("Fixed", "z", x + e, 5.78, z, 0.17, 0.14, BLACK) end
				disc("Fixed", "z", x, 5.53, z, 0.46, 0.12, { 120, 52, 44 }) -- a smile
				disc("Fixed", "z", x, 5.62, z, 0.46, 0.14, skin)
			end
			for _, x in ipairs({ -8.6, 4.6 }) do slant("Fixed", x, 5.86, s * 2.89, 0.26, 2, 0.1, -0.35, { 96, 132, 172 }) end
			for k = 0, 4 do -- a scarf out of the window
				box(k % 2 == 0 and TRIM or "Fixed", 6.2 + k * 0.32, 3.95, s * 3.02, 0.32, 1.3, 0.12, k % 2 == 0 and trim or NAVY)
			end
			for k = 0, 1 do slant(TRIM, 8.5 + k * 0.75, 2.95, s * 2.99, 0.42, 2.5, 0.08, -0.35, trim) end
			if arrival then
				for k = 0, 4 do slant(k % 2 == 0 and TRIM or "Fixed", -3.6 + k * 1.5, 2.95, s * 2.99, 0.35 + k * 0.16, 2.35, 0.08, -0.35, k % 2 == 0 and trim or WHITE) end
			else
				local sign = add("Sign", "Fixed", { 7, 1.4, 0.12 }, s == 1 and { -1.6, 3, 3.02 } or { -1.6, 3, -3.02, -1, 0, 0, 0, 1, 0, 0, 0, -1 }, NAVY, true)
				table.insert(signs, { part = sign, face = 2, canvas = { 640, 128 }, text = Streets.COACHES[kind], font = 4, ink = { 255, 255, 255 } })
				disc(TRIM, "z", 3.1, 3, s * 2.98, 1.9, 0.1, trim)
				add("ClubBadge", TRIM, { 1.3, 1.3, 0.1 }, { 3.1, 3, s * 3 }, trim, true)
			end
		end
		-- the driver's mirrors, like ears
		add("Mirror", MAIN, { 1, 0.18, 0.18 }, { -11.2, 7.2, s * 2.5 }, club, true)
		add("Mirror", MAIN, { 0.42, 1.35, 0.75 }, { -11.7, 6.65, s * 2.6 }, club, true)
		-- head and tail lights
		disc("Fixed", "x", -10.99, 2.55, s * 1.4, 1.06, 0.1, BLACK)
		disc("Fixed", "x", -11.02, 2.55, s * 1.4, 0.8, 0.1, { 255, 246, 206 })
		disc("Fixed", "x", -11, 1.85, s * 1.62, 0.34, 0.1, { 255, 170, 50 })
		if not arrival then
			box("Fixed", 11, 3.1, s * 1.55, 0.1, 1.1, 0.42, { 226, 48, 56 })
			box("Fixed", 11, 2.15, s * 1.55, 0.1, 0.4, 0.42, { 255, 170, 50 })
		end
	end
	-- the door, on the pavement side
	box("Fixed", -9.2, 4.2, -2.99, 1.3, 5.2, 0.12, GLASS)
	box(TRIM, -9.2, 4.2, -3.03, 0.1, 5.2, 0.1, trim)
	-- the front: a deep windscreen, the driver, a grille, wipers and where it's going
	box("Fixed", -11.02, 4.15, 0, 0.12, 1.1, 3.8, GLASS)
	disc("Fixed", "x", -10.85, 4.75, 1.15, 1.5, 0.1, WHITE)
	disc("Fixed", "x", -10.85, 5.75, 1.15, 1.05, 0.12, SKIN[3])
	box("Fixed", -10.86, 6.22, 1.15, 0.16, 0.34, 1.1, NAVY)
	for _, e in ipairs({ -0.2, 0.2 }) do disc("Fixed", "x", -10.87, 5.72, 1.15 + e, 0.17, 0.14, BLACK) end
	for _, z in ipairs({ -1.1, 0.5 }) do
		local c, s = math.cos(0.9), math.sin(0.9)
		add("Wiper", "Fixed", { 0.08, 1.7, 0.09 }, { -11.1, 4.2, z, 1, 0, 0, 0, c, -s, 0, s, c }, BLACK, true)
	end
	local board = add("Sign", "Fixed", { 0.14, 0.62, 3.7 }, { -10.88, 6.72, 0 }, BLACK, true)
	if arrival then -- (no lettering in the match view's picture: a lit board)
		for i, w in ipairs({ 0.7, 0.4, 0.9 }) do box("Fixed", -10.94, 6.72, -2 + i, 0.08, 0.24, w, { 255, 190, 70 }) end
	else
		table.insert(signs, { part = board, face = 3, canvas = { 512, 86 }, text = Streets.COACHES[kind], font = 4, ink = { 255, 200, 80 } })
	end
	for i = 0, 2 do box("Fixed", -11, 2.35 + i * 0.26, 0, 0.1, 0.13, 1.3, NAVY) end
	box("Metal", -10.9, 1.4, 0, 0.36, 0.32, 3.9, { 196, 206, 218 })
	box("Fixed", -11.02, 1.85, 0, 0.1, 0.36, 1.2, { 250, 250, 244 })
	if not arrival then
		box("Fixed", 11.02, 1.85, 0, 0.1, 0.36, 1.2, { 255, 214, 60 })
		for i = 0, 3 do box("Fixed", 11, 2.6 + i * 0.28, 0, 0.1, 0.13, 1.9, NAVY) end
	end
	if open then
		local top = add("Sign", "Fixed", { 11, 1.14, 0.12 }, { 0, 8.6, 3.02 }, NAVY, true)
		table.insert(signs, { part = top, face = 2, canvas = { 640, 128 }, text = "CHAMPIONS", font = 4, ink = { 255, 255, 255 } })
	end
	return { parts = parts, signs = signs }
end

local Looks -- CardPlayer, once the sculpted shapes are there
local Art -- StreetArt, loaded on first use
local function art()
	if Art == nil then
		local m = ReplicatedStorage:FindFirstChild("StreetArt")
		local ok, a = false, nil
		if m then ok, a = pcall(require, m) end
		Art = ok and type(a) == "table" and a or false
		if Art then for kind in pairs(Streets.COACHES) do
			local c = Streets.coach(kind)
			if Art.MODELS[kind] then Art.MODELS[kind].parts, Art.MODELS[kind].signs = c.parts, c.signs end
		end end
		-- everyone on the street in the players' own shapes (server and client alike: the loops go by part number)
		local cards = ReplicatedStorage:FindFirstChild("CardPlayer")
		if Art and cards then
			local ok2, c = pcall(require, cards)
			local shapes = ok2 and type(c) == "table" and c.dressAs and c.shapes and c.shapes()
			if shapes then
				Looks = c
				for kind, m in pairs(Art.MODELS) do m.parts = Streets.rounded(kind, m, shapes) end
			end
		end
	end
	return Art or nil
end
Streets.art = art

-- THE STREET PEOPLE MATCH THE PLAYERS (Mark 24 Dec: "All the fans and stuff aren't the same as the players anymore").
-- GPT's block people re-dressed in PlayerShapes: a part gets look = the shape ("ball" = a sphere) and mesh = its true size.
-- Arms and legs keep their part size and place, so every loop turns about the same joints. Pieces the sculpted head
-- already has (ears, second eye, corners of the mouth, extra hair) are left out. Carts, coaches and flags are untouched.
Streets.HAIR = { Home = "hair_short", Away = "hair_swept", Cheer = "hair_curly", Disappointed = "hair_slick", Freestyler = "hair_twists", Selfie = "hair_long", Nia = "hair_slick" }
function Streets.rounded(kind, m, shapes)
	local head
	for _, p in ipairs(m.parts) do if p[1]:sub(1, 5) == "Head_" and p.g == "Head" then head = p end end
	if not head or #m.signs > 0 then return m.parts end
	local s = head[2][1] / 1.31 -- the kids are smaller
	local k = s * 0.97
	local hat
	for _, p in ipairs(m.parts) do if p.g == "Head" and p[2][1] / s > 1.5 and p[2][2] / s > 0.2 then hat = true end end
	local out, eyes = {}, false
	local function add(p, look, mesh, at)
		local n = table.clone(p)
		n.look = look
		n.mesh = { mesh[1] * s, mesh[2] * s, mesh[3] * s }
		if at then n[3] = at end
		table.insert(out, n)
	end
	local function onHead(p, look, grow)
		local a, g = shapes[look], 0.97 * (grow or 1)
		add(p, look, { a.s[1] * g, a.s[2] * g, a.s[3] * g }, { a.c[1] * k, head[3][2] + a.c[2] * k, a.c[3] * k })
	end
	local function out_(p, dz) -- a flat piece on his face comes forward: the sculpted head is deeper
		local n = table.clone(p)
		n[3] = table.clone(p[3])
		n[3][3] += dz * s
		return n
	end
	for _, p in ipairs(m.parts) do
		local name, w, h, z = p[1], p[2][1] / s, p[2][2] / s, p[2][3] / s
		local function is(a, b) return math.abs(w - a) < 0.012 and math.abs(h - b) < 0.012 end
		local limb = p.g and p.g:match("^%a+")
		if limb == "Torso" then
			if name:sub(1, 11) == "KitPrimary_" then add(p, "torso", { 1.62, 1.62, 0.93 })
			elseif is(0.55, 0.22) then add(p, "collar", { 0.87, 0.44, 0.32 }, { 0, p[3][2] - 0.05 * s, 0.34 * s })
			elseif is(1.5, 0.14) then -- (no hem: it poked through the rounded shirt)
			elseif is(1.42, 0.25) then add(p, "shorts", { 1.46, 0.5, 0.92 })
			else table.insert(out, out_(p, 0.02)) end
		elseif limb == "Head" then
			if p == head then onHead(p, "head")
			elseif is(1.38, 0.29) then if not hat then onHead(p, Streets.HAIR[kind] or "hair_short") end
			elseif is(0.4, 0.44) or is(0.84, 0.23) or is(0.16, 0.27) or is(0.08, 0.12) then -- (his own head has these)
			elseif is(0.103, 0.19) then if not eyes then eyes = true onHead(p, "eyes") end
			elseif is(0.4, 0.1) then onHead(p, "smirk")
			elseif w > 1.5 and h > 0.2 then onHead(p, "hair_buzz", 1.07) -- hat
			elseif w > 1.5 then add(p, "ball", { 1.3, 0.16, 1.05 }, { 0, head[3][2] + 0.42 * k, 0.66 * s }) -- its peak
			elseif is(0.29, 0.45) then add(p, "ball", { 0.42, 0.62, 0.62 }, { p[3][1], p[3][2] - 0.08 * s, p[3][3] }) -- Jules's daft hat
			elseif is(0.48, 0.539) then add(p, "ball", { 0.58, 0.58, 0.58 }) -- Nia's bunches
			elseif kind == "Rocket" then
				if is(0.41, 0.53) then add(p, "ball", { 0.52, 0.95, 0.4 })
				elseif is(0.21, 0.31) then add(p, "ball", { 0.28, 0.55, 0.14 }, { p[3][1], p[3][2], 0.17 })
				elseif is(0.6, 0.47) then add(p, "ball", { 0.74, 0.58, 0.66 })
				elseif is(0.31, 0.22) then add(p, "ball", { 0.34, 0.27, 0.27 }, { 0, p[3][2] + 0.06, 0.97 })
				else add(p, "ball", { 0.24, 0.7, 0.16 }, { 0, p[3][2] + 0.05, 0.64 }) end
			elseif is(0.51, 0.4) then add(p, "ball", { 0.54, 0.46, 0.14 }, { p[3][1], p[3][2], 0.7 }) -- Paddy's glasses
			elseif is(0.39, 0.28) then add(p, "ball", { 0.4, 0.33, 0.1 }, { p[3][1], p[3][2], 0.745 })
			elseif is(0.66, 0.14) then add(p, "ball", { 0.72, 0.2, 0.2 }, { 0, p[3][2] - 0.03, 0.7 }) -- moustache
			else table.insert(out, out_(p, 0.1)) end
		elseif limb == "LeftLeg" or limb == "RightLeg" then
			if name:sub(1, 4) == "Leg_" then add(p, "sleeve", { 0.72, 1.32, 0.76 })
			elseif name:sub(1, 5) == "Boot_" then add(p, "boot", { 0.72, 0.46, 1.1 })
			elseif is(0.68, 0.1) then add(p, "sole", { 0.72, 0.18, 1.1 })
			else table.insert(out, p) end
		elseif name:sub(1, 6) == "Arm_0_" then add(p, "sleeve", { 0.62, 0.88, 0.7 })
		elseif name:sub(1, 6) == "Arm_1_" then add(p, "cuff", { 0.62, 0.16, 0.7 })
		elseif name:sub(1, 6) == "Arm_2_" then add(p, "arm", { 0.56, 1.02, 0.68 })
		else table.insert(out, p) end
	end
	return out
end

local V = Vector3.new
local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end
local function enumByValue(enum, v, default)
	for _, item in ipairs(enum:GetEnumItems()) do
		if item.Value == v then return item end
	end
	return default
end

-- The rest CFrame of a part, from its model's ground anchor
local restCache = {}
local function rest(kind)
	if restCache[kind] then return restCache[kind] end
	local m = art().MODELS[kind]
	local out = {}
	for i, p in ipairs(m.parts) do
		local c = p[3]
		local cf = #c >= 12 and CFrame.new(c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12]) or CFrame.new(c[1], c[2], c[3])
		out[i] = { path = (p.g and p.g ~= "" and (p.g .. "/") or "") .. p[1], group = (p.g or ""):match("^[^/]*") or "", cf = cf,
			size = V(p[2][1], p[2][2], p[2][3]) }
	end
	restCache[kind] = out
	return out
end
Streets.rest = rest

local SURFACE = { Metal = Enum.Material.Metal, Glass = Enum.Material.Glass }

-- Build one of GPT's models at cf (the ground anchor: feet on the ground, facing +Z).
-- colours = { Home, Trim, Away, AwayTrim } Color3s (missing = GPT's own colours).
-- opts: badgeKey (your badge on the big ClubBadge parts), scale, fan = true (no shadows), attrs = {...}
-- docs/art/import-20dec-ids.csv. Caption stays readable if the image is unavailable.
local stallIcons = {
	BurgerCart = "rbxassetid://124183641255857",
	ChipCart = "rbxassetid://121367413251521",
	ClubShop = "rbxassetid://81457513007611",
	HotDogCart = "rbxassetid://81474794212328",
}

function Streets.place(kind, parent, cf, colours, opts)
	local A = art()
	local m = A and A.MODELS[kind]
	if not m then return nil end
	opts = opts or {}
	local scale = opts.scale or 1
	local model = Instance.new("Model")
	model.Name = "Street_" .. kind -- never "Cheer...": StickerBook's crowd code looks at names starting Cheer
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Scale", scale)
	for k, v in pairs(opts.attrs or {}) do model:SetAttribute(k, v) end
	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"
	anchor.Size = V(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = true, false, false, false
	anchor.CFrame = cf
	anchor.Parent = model
	model.PrimaryPart = anchor
	local rests = rest(kind)
	local parts = {}
	for i, p in ipairs(m.parts) do
		local part = Instance.new("Part")
		part.Name = rests[i].path
		local size = p[2]
		part.Size = V(size[1] * scale, size[2] * scale, size[3] * scale)
		local r = rests[i].cf
		part.CFrame = cf * (scale == 1 and r or (r - r.Position + r.Position * scale))
		local suffix = p[1]:match("_([%a]+)$") or "Fixed"
		part.Color = colours and colours[suffix] or rgb(p[4])
		part.Material = SURFACE[suffix] or Enum.Material.SmoothPlastic
		if suffix == "Glass" then part.Transparency = 0.35 end
		if p.shape == "Ball" then part.Shape = Enum.PartType.Ball
		elseif p.shape == "Cylinder" then part.Shape = Enum.PartType.Cylinder end
		if p.look then Looks.dressAs(part, p.look, { p.mesh[1] * scale, p.mesh[2] * scale, p.mesh[3] * scale }) end
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		if opts.fan or p.flat then part.CastShadow = false end
		part.Parent = model
		parts[i] = part
		-- your badge (drawn on each player's screen by StickerBook from the key, like the ground's crests)
		if opts.badgeKey and p[1]:sub(1, 9) == "ClubBadge" and size[1] >= 0.9 and size[2] >= 0.9 then
			local z = r.Position.Z
			-- one face only (each badge is a few hundred little frames): the street side (+Z, Back) for flags and
			-- banners, the outward side for the coaches' badges
			local faces = { z < -0.3 and Enum.NormalId.Front or Enum.NormalId.Back }
			for _, face in ipairs(faces) do
				local gui = Instance.new("SurfaceGui")
				gui.Name = "BadgeGui"
				gui.Face = face
				gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
				gui.CanvasSize = Vector2.new(160, 160)
				gui.LightInfluence = 0
				gui.MaxDistance = 300
				gui:SetAttribute("BadgeKey", opts.badgeKey)
				gui:SetAttribute("BadgeSize", 160)
				gui.Parent = part
			end
		end
	end
	for _, s in ipairs(m.signs) do
		local part = parts[s.part]
		if part then
			local gui = Instance.new("SurfaceGui")
			gui.Name = "Lettering"
			gui.Face = enumByValue(Enum.NormalId, s.face, Enum.NormalId.Back)
			gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			gui.CanvasSize = Vector2.new(s.canvas[1], s.canvas[2])
			gui.MaxDistance = 130
			local t = Instance.new("TextLabel")
			t.Name = "Caption"
			t.BackgroundTransparency = 1
			t.Position = UDim2.fromScale(0.04, 0.05)
			t.Size = UDim2.fromScale(0.92, 0.9)
			t.TextScaled = true
			t.Font = enumByValue(Enum.Font, s.font, Enum.Font.GothamBlack)
			t.TextColor3 = rgb(s.ink)
			t.Text = s.text
			if stallIcons[kind] then
				local icon = Instance.new("ImageLabel")
				icon.Name = "StallIcon"
				icon.BackgroundTransparency = 1
				icon.ScaleType = Enum.ScaleType.Fit
				icon.Image = stallIcons[kind]
				icon.Position = UDim2.fromScale(0.02, 0.05)
				icon.Size = UDim2.fromScale(0.18, 0.9)
				icon.Parent = gui
				t.Position = UDim2.fromScale(0.22, 0.05)
				t.Size = UDim2.fromScale(0.76, 0.9)
				t.TextWrapped = true -- (false switches TextScaled off: the stall names were tiny)
			end
			t.Parent = gui
			gui.Parent = part
		end
	end
	model.Parent = parent
	return model
end

local function kitColours(kit, away)
	if not kit or not kit.shirt then return nil end
	local shirt, trim = rgb(kit.shirt), rgb(kit.trim or kit.shirt)
	if away then return { Away = shirt, AwayTrim = trim, Home = shirt, Trim = trim } end
	return { Home = shirt, Trim = trim }
end
Streets.kitColours = kitColours

-- ground coordinates (StadiumBuilder's: gate at Z 62, street at Z 76) -> world, for things built after the
-- ground (match day, parade) on a turned (south row) ground
local function frame(folder)
	local origin = folder:GetAttribute("Origin") or V()
	local turned = folder:GetAttribute("Turned") == true
	local turn = turned and CFrame.new(origin) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-origin) or CFrame.new()
	return function(x, y, z, yaw)
		return turn * CFrame.new(origin + V(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	end
end

local QUEUE_LOOKS = { "Paddy", "Home", "Nia", "Finn", "Home", "Paddy" }
local QUEUE_WALK = { Paddy = "paddy-walk", Nia = "nia-walk", Finn = "finn-walk", Home = "walk", Away = "away-walk", Jules = "jules-walk", Rocket = "rocket-walk" }
local QUEUE_CHEER = { Paddy = "paddy-cheer", Nia = "nia-cheer", Finn = "finn-cheer", Home = "home-cheer", Away = "away-cheer", Jules = "jules-cheer", Rocket = "rocket-cheer" }
Streets.QUEUE_WALK, Streets.QUEUE_CHEER = QUEUE_WALK, QUEUE_CHEER

-- queue spots: two abreast, three rows behind the turnstiles
local function queueSpot(i, side)
	local row = math.floor((i - 1) / 2) + 1
	local col = (i - 1) % 2 == 0 and -0.9 or 0.9
	return (side == "away" and Streets.GATE_X or -Streets.GATE_X) + col, Streets.QUEUE_Z[math.min(row, #Streets.QUEUE_Z)]
end

local function queue(folder, at, side, n, colours, looks)
	for i = 1, n do
		local look = looks[(i - 1) % #looks + 1]
		local x, z = queueSpot(i, side)
		Streets.place(look, folder, at(x, 1.08, z, 180), colours, { fan = true,
			attrs = { Role = "queue", Side = side, Slot = i, Walk = QUEUE_WALK[look], Cheer = QUEUE_CHEER[look] } })
	end
end

function Streets.queueSize(attendance)
	local a = math.clamp(tonumber(attendance) or 0.3, 0, 1)
	return math.clamp(math.floor(Streets.QUEUE_MIN + (Streets.QUEUE_MAX - Streets.QUEUE_MIN) * a + 0.5), Streets.QUEUE_MIN, Streets.QUEUE_MAX)
end

-- What to leave out so the stalls don't sit inside a built upgrade (GPT's README "Staging")
function Streets.skip(kind, x, levels)
	local shop, stands = levels.shop or 0, levels.stands or 0
	if shop >= 1 and x > 0 and (kind == "ClubShop" or kind == "SelfieStand" or kind == "Banner") then return true end -- tea hut + burger van
	if shop >= 2 and x < -20 and (kind == "BurgerCart" or kind == "HotDogCart" or kind == "ChipCart" or kind == "Vendor") then return true end -- club shop
	if stands >= 3 and x < 0 and ((kind == "ChipCart" or kind == "Vendor") and x > -30 or kind == "Banner") then return true end -- Honours room
	return false
end

------------------------------------------------------------
-- SERVER: build the forecourt (called from StadiumBuilder.build, before the turn)
------------------------------------------------------------
function Streets.build(ground, origin, levels, info, attendance)
	local A = art()
	if not A then return nil end
	local folder = Instance.new("Model")
	folder.Name = "MatchdayStreets"
	folder:SetAttribute("Origin", origin)
	folder:SetAttribute("Turned", info.turn == true)
	folder:SetAttribute("Mode", "idle")
	folder:SetAttribute("Attendance", attendance or 0.3)
	folder.Parent = ground
	local at = function(x, y, z, yaw) return CFrame.new(origin + V(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0) end
	local colours = kitColours(info.kit)
	local badgeKey = info.crest
	for _, f in ipairs(A.PLACEMENT.forecourt) do
		local kind, x, y, z = f[1], f[2], f[3], f[4]
		if kind == "HomeGate" then x, z = -Streets.GATE_X, Streets.GATE_AT_Z elseif kind == "AwayGate" then x, z = Streets.GATE_X, Streets.GATE_AT_Z end
		if not Streets.skip(kind, x, levels) then
			local isFan = kind == "Vendor"
			Streets.place(kind, folder, at(x, y, z), colours, { badgeKey = badgeKey, fan = isFan,
				attrs = isFan and { Role = "still" } or nil })
		end
	end
	-- the characters: each plays its own loop all the time (only on screens near enough)
	local shop = levels.shop or 0
	local selfieAt = shop >= 1 and { 28, 65.5, 0 } or { 44, 59.8, 0 } -- in front of the selfie stand while it's there
	for _, c in ipairs({
		{ "Jules", "superfan", 19, 65.5, 0 },
		{ "Rocket", "mascot", -19, 65.8, 0 },
		{ "Freestyler", "juggle", -31, 65.2, 0 },
		{ "Selfie", "selfie", selfieAt[1], selfieAt[2], selfieAt[3] },
	}) do
		Streets.place(c[1], folder, at(c[3], 1.08, c[4], c[5]), colours, { fan = true, attrs = { Role = "loop", Track = c[2] } })
	end
	-- the home queue at the turnstiles: more of them with a bigger crowd
	queue(folder, at, "home", Streets.queueSize(attendance), colours, QUEUE_LOOKS)
	return folder
end

------------------------------------------------------------
-- SERVER: match day and the cup parade
------------------------------------------------------------
local function streetsOf(ground)
	return ground and ground:FindFirstChild("MatchdayStreets")
end

-- opts = { awayKit = {shirt, trim}, seconds = how long the big screen plays it, big = cup/derby (team coach) }
-- then Streets.fullTime(ground, result) with "win" / "draw" / "loss" for the home side.
function Streets.matchDay(ground, opts)
	local folder = streetsOf(ground)
	if not folder or not art() then return end
	local old = folder:FindFirstChild("Today")
	if old then old:Destroy() end
	local today = Instance.new("Folder")
	today.Name = "Today"
	today.Parent = folder
	local at = frame(folder)
	local away = kitColours(opts.awayKit, true)
	queue(today, at, "away", Streets.queueSize(folder:GetAttribute("Attendance")), away, { "Away" })
	local P = art().PLACEMENT
	for _, c in ipairs(P.coachStops) do
		if c[1] == "AwayCoach" or (c[1] == "TeamCoach" and opts.big) then
			Streets.place(c[1], today, at(c[2], c[3], c[4]), c[1] == "AwayCoach" and away or kitColours(opts.homeKit),
				{ badgeKey = c[1] == "TeamCoach" and opts.homeBadge or nil, attrs = { Role = "coach" } })
		end
	end
	local token = (folder:GetAttribute("Day") or 0) + 1
	folder:SetAttribute("Day", token)
	folder:SetAttribute("Result", nil)
	folder:SetAttribute("Mode", "arrive")
	folder:SetAttribute("Since", workspace:GetServerTimeNow())
	task.delay(Streets.ARRIVE, function()
		if folder.Parent and folder:GetAttribute("Day") == token and folder:GetAttribute("Mode") == "arrive" then
			folder:SetAttribute("Mode", "match")
			folder:SetAttribute("Since", workspace:GetServerTimeNow())
		end
	end)
	-- the big screen's own timing (feedSeconds): full time then
	task.delay(math.max(Streets.ARRIVE + 2, opts.seconds or 60), function()
		if folder.Parent and folder:GetAttribute("Day") == token then
			Streets.fullTime(folder, opts.result)
		end
	end)
end

function Streets.fullTime(folder, result)
	if not folder or not folder.Parent then return end
	local token = folder:GetAttribute("Day")
	folder:SetAttribute("Result", result or "draw")
	folder:SetAttribute("Mode", "leave")
	folder:SetAttribute("Since", workspace:GetServerTimeNow())
	task.delay(Streets.LEAVE, function()
		if folder.Parent and folder:GetAttribute("Day") == token and folder:GetAttribute("Mode") == "leave" then
			folder:SetAttribute("Mode", "idle")
			folder:SetAttribute("Since", workspace:GetServerTimeNow())
			local today = folder:FindFirstChild("Today")
			if today then today:Destroy() end
		end
	end)
end

function Streets.parade(ground, opts)
	local folder = streetsOf(ground)
	local A = art()
	if not folder or not A then return end
	local old = folder:FindFirstChild("Parade")
	if old then old:Destroy() end
	local parade = Instance.new("Folder")
	parade.Name = "Parade"
	parade.Parent = folder
	opts = opts or {}
	local at = frame(folder)
	local P = A.PLACEMENT.cupWin
	local colours = kitColours(opts.kit) or nil
	local s = P.OpenTopStart
	local bus = Streets.place("OpenTop", parade, at(s[1], s[2], s[3]), colours, { badgeKey = opts.badge, attrs = { Role = "bus" } })
	if not bus then return end
	-- the deck: fans and the cup ride on the bus (the client moves them with it)
	for i, d in ipairs(P.deckLocal) do
		local kind = d[1]
		local deckCF = bus.PrimaryPart.CFrame * CFrame.new(d[2], d[3], d[4])
		local scale = kind == "Cup" and P.cupScale or 1
		Streets.place(kind, parade, deckCF, colours, { fan = kind ~= "Cup", scale = scale, attrs = { Role = "deck",
			Deck = Vector3.new(d[2], d[3], d[4]), Track = QUEUE_CHEER[kind] or (kind == "Cheer" and "cheer") or nil } })
	end
	-- confetti over the bus in your colours: drifting pieces, no flashing
	local puff = Instance.new("Part")
	puff.Name = "Confetti"
	puff.Size = V(18, 0.2, 6)
	puff.Transparency = 1
	puff.Anchored, puff.CanCollide, puff.CanTouch, puff.CanQuery = true, false, false, false
	puff.CFrame = bus.PrimaryPart.CFrame * CFrame.new(0, 16, 0)
	puff.Parent = parade
	local e = Instance.new("ParticleEmitter")
	local c1 = colours and colours.Home or Color3.fromRGB(255, 214, 60)
	local c2 = colours and colours.Trim or Color3.fromRGB(255, 255, 255)
	e.Color = ColorSequence.new(c1, c2)
	e.Size = NumberSequence.new(0.35)
	e.Lifetime = NumberRange.new(3, 4.5)
	e.Rate = 45
	e.Speed = NumberRange.new(1, 3)
	e.SpreadAngle = Vector2.new(60, 60)
	e.Acceleration = V(0, -3, 0)
	e.Drag = 1.5
	e.RotSpeed = NumberRange.new(-120, 120)
	e.Rotation = NumberRange.new(0, 360)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Parent = puff
	local token = (folder:GetAttribute("ParadeDay") or 0) + 1
	folder:SetAttribute("ParadeDay", token)
	folder:SetAttribute("ParadeSince", workspace:GetServerTimeNow())
	task.delay((P.seconds or 5) + Streets.PARADE_HOLD + Streets.COACH_DRIVE, function()
		if parade.Parent and folder:GetAttribute("ParadeDay") == token then parade:Destroy() end
	end)
	task.delay((P.seconds or 5) + Streets.PARADE_HOLD, function() e.Enabled = false end)
end

------------------------------------------------------------
-- CLIENT: the loops
------------------------------------------------------------
local trackCache = {}
local function track(name)
	if trackCache[name] ~= nil then return trackCache[name] end
	local t = art().TRACKS[name]
	if not t then
		trackCache[name] = false
		return false
	end
	local own = {}
	for _, p in ipairs(t.own or {}) do own[p] = true end
	local frames = {}
	for i, f in ipairs(t.frames) do
		local cfs = {}
		for key, v in pairs(f) do cfs[key] = CFrame.new(v[1], v[2], v[3], v[4], v[5], v[6], v[7]) end
		frames[i] = cfs
	end
	local out = { duration = t.duration, frames = frames, own = own, still = t.still == true }
	trackCache[name] = out
	return out
end
Streets.track = track

-- Hips and shoulders: the middle of the top of each limb group, at rest (for the movement added in code)
local pivotCache = {}
local function pivots(kind)
	if pivotCache[kind] then return pivotCache[kind] end
	local box = {}
	for _, r in ipairs(rest(kind)) do
		local p, h = r.cf.Position, r.size * 0.5
		local b = box[r.group]
		if not b then
			b = { x1 = math.huge, x2 = -math.huge, z1 = math.huge, z2 = -math.huge, top = -math.huge }
			box[r.group] = b
		end
		b.x1, b.x2 = math.min(b.x1, p.X - h.X), math.max(b.x2, p.X + h.X)
		b.z1, b.z2 = math.min(b.z1, p.Z - h.Z), math.max(b.z2, p.Z + h.Z)
		b.top = math.max(b.top, p.Y + h.Y)
	end
	local out = {}
	for g, b in pairs(box) do out[g] = V((b.x1 + b.x2) / 2, b.top - 0.15, (b.z1 + b.z2) / 2) end
	pivotCache[kind] = out
	return out
end

-- GPT's first motion.json has the same pose 16 times in every loop (StreetArt still = true), so the
-- movement is added here: walkers swing legs and arms and bob, cheering fans bounce with their arms
-- waving, the freestyler kicks, the rest sway gently. All slow and smooth (no flashing or shaking).
-- Returns the whole body's extra CFrame and a function giving each limb group's extra turn.
local TAU = math.pi * 2
-- THE FREESTYLER'S TRICKS (Mark, 20 Dec: "the little man outside doing keep ups just stands still", then "Make a
-- few tricks"). A routine of touches on the server's clock, so everyone near the ground sees the same trick. Each
-- touch: the ball leaves that trick's contact point, goes up `height` studs and lands on the NEXT touch's contact
-- point `time` seconds later. Angles in radians on top of GPT's pose (left foot up under the ball):
-- legTouch / legAway = his left leg as the ball is struck / while it's up (+ = down, - = higher),
-- head = his head tipped back (-), arms = arms out for balance, up = arms raised watching a big flick.
-- ball = the contact point, from where GPT's pose has the ball (on the left foot).
Streets.TRICKS = {
	feet = { time = 0.78, height = 1.6, ball = Vector3.new(0, 0, 0), legTouch = 0, legAway = 0.35, head = 0, arms = 0.15 },
	knee = { time = 0.7, height = 1.2, ball = Vector3.new(0, 0.85, -0.5), legTouch = -0.6, legAway = -0.15, head = 0.1, arms = 0.3 },
	head = { time = 0.72, height = 1.0, ball = Vector3.new(-0.39, 3.68, -0.97), legTouch = 0.5, legAway = 0.5, head = -0.3, arms = 0.65 },
	flick = { time = 1.5, height = 4.5, ball = Vector3.new(0, 0, 0), legTouch = 0, legAway = 0.45, head = -0.4, arms = 0.4, up = true },
}
Streets.ROUTINE = { "feet", "feet", "feet", "feet", "knee", "knee", "knee", "feet", "head", "head", "head", "feet", "flick" }
Streets.JUGGLE_HIP = Vector3.new(0.37, 1.48, 0) -- the Freestyler's left hip (his model's own coordinates)
Streets.JUGGLE_NECK = Vector3.new(0, 3.12, 0) -- where his head turns
Streets.JUGGLE_BALL = Vector3.new(0.39, 1.22, 1.07) -- the ball's middle in GPT's pose: it spins about itself
-- Where the routine is at time t: this touch's trick, the next touch's trick, and how far through (0-1)
function Streets.trickAt(t)
	local R, T = Streets.ROUTINE, Streets.TRICKS
	local total = 0
	for _, k in ipairs(R) do total += T[k].time end
	local x = t % total
	for i, k in ipairs(R) do
		local d = T[k].time
		if x < d then return k, R[i % #R + 1], x / d end
		x -= d
	end
	return R[1], R[2], 0
end
Streets.CODE_TRACKS = { juggle = true } -- moved by code only (GPT's frames, still or not, aren't used)
function Streets.motion(trackName, t, duration)
	local phase = (t / duration) % 1 * TAU
	local swing = math.sin(phase)
	local name = trackName or ""
	if name:find("walk") then
		return CFrame.new(0, 0.12 * math.abs(math.cos(phase)), 0), function(g)
			if g == "LeftLeg" then return 0.5 * swing elseif g == "RightLeg" then return -0.5 * swing
			elseif g == "LeftArm" then return -0.4 * swing elseif g == "RightArm" then return 0.4 * swing end
			return nil
		end
	elseif name:find("cheer") or name == "superfan" then
		return CFrame.new(0, 0.3 * math.abs(math.sin(phase)), 0), function(g)
			if g == "LeftArm" then return nil, 0.25 * swing elseif g == "RightArm" then return nil, -0.25 * swing end
			return nil
		end
	elseif name == "juggle" then
		local T = Streets.TRICKS
		local nowK, nextK, u = Streets.trickAt(t)
		local cur, nxt = T[nowK], T[nextK]
		local foot = math.max(0, math.cos(u * TAU)) ^ 3 -- 1 as the ball is struck (start and end of a touch)
		local w = u * u * (3 - 2 * u) -- smooth hand-over to the next trick's posture
		local function mix(key) return cur[key] + (nxt[key] - cur[key]) * w end
		local touchLeg = u < 0.5 and cur.legTouch or nxt.legTouch
		local leg = cur.legAway + (touchLeg - cur.legAway) * foot
		-- the ball: from this contact point to the next, up `height` on the way
		local ball = cur.ball + (nxt.ball - cur.ball) * u + Vector3.new(0, cur.height * 4 * u * (1 - u), 0)
		local up = (cur.up and (1 - w) or 0) + (nxt.up and w or 0) -- arms raised watching the big flick
		local arms = mix("arms") + 1.2 * up
		return CFrame.new(0, 0.05 * foot, 0), function(g)
			if g == "LeftLeg" then return leg, nil, nil, Streets.JUGGLE_HIP
			elseif g == "Ball" then return -u * TAU, nil, ball, Streets.JUGGLE_BALL
			elseif g == "Head" then return mix("head"), nil, nil, Streets.JUGGLE_NECK
			elseif g == "LeftArm" then return nil, arms + 0.1 * swing
			elseif g == "RightArm" then return nil, -arms - 0.1 * swing end
			return nil
		end
	elseif name == "mascot" then
		return CFrame.new(0, 0.1 * math.abs(swing), 0) * CFrame.Angles(0, 0.12 * math.sin(phase * 0.5), 0), function(g)
			if g == "RightArm" then return nil, -0.45 * math.abs(swing) end -- waving
			return nil
		end
	end
	-- selfie, defeat and anything else: a gentle sway
	return CFrame.new(0, 0.04 * math.abs(swing), 0) * CFrame.Angles(0, 0.06 * math.sin(phase * 0.5), 0), function() return nil end
end

-- One model's parts and target CFrames at time t (seconds into the loop), from base (its anchor in the
-- world, plus any walk offset). No track = its rest pose.
function Streets.pose(kind, base, trackName, t, scale)
	local rests = rest(kind)
	local tr = trackName and track(trackName) or nil
	local out = {}
	local a, b, f
	if tr then
		local n = #tr.frames
		local x = (t / tr.duration) % 1 * n
		local i = math.floor(x)
		f = x - i
		a, b = tr.frames[i + 1], tr.frames[(i + 1) % n + 1]
	end
	scale = scale or 1
	local body, limb, piv
	if tr and Streets.CODE_TRACKS[trackName] then a, b, f = tr.frames[1], tr.frames[1], 0 end -- code only
	if tr and (tr.still or Streets.CODE_TRACKS[trackName]) then
		body, limb = Streets.motion(trackName, t, tr.duration)
		piv = pivots(kind)
		base = base * body
	end
	local turns = {}
	for i, r in ipairs(rests) do
		local cf = r.cf
		if scale ~= 1 then cf = cf - cf.Position + cf.Position * scale end
		if a then
			local key = tr.own[r.path] and r.path or r.group
			local ta, tb = a[key], b[key]
			if ta and tb then cf = ta:Lerp(tb, f) * cf end
			if limb then
				local g = r.group
				local turn = turns[g]
				if turn == nil then
					-- pitch / roll turn the group about its hip or shoulder (or the pivot given), lift raises it
					local pitch, roll, lift, at = limb(g)
					turn = false
					if (pitch or roll or lift) and (at or piv[g]) and a[g] then
						local pv = a[g] * (at or piv[g]) -- where the static pose puts that joint
						turn = CFrame.new(pv) * CFrame.Angles(pitch or 0, 0, roll or 0) * CFrame.new(-pv)
						if lift then turn = CFrame.new(type(lift) == "number" and Vector3.new(0, lift, 0) or lift) * turn end
					end
					turns[g] = turn
				end
				if turn then cf = turn * cf end
			end
		end
		out[i] = base * cf
	end
	return out
end

local HIDE = CFrame.new(0, -500, 0)
local function ease(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Where a model should be now, and what it plays. Returns base CFrame (nil = leave it), track, time.
function Streets.plan(model, folder, now)
	local anchor = model.PrimaryPart
	if not anchor then return nil end
	local home = anchor:GetAttribute("Home")
	if not home then
		home = anchor.CFrame
		anchor:SetAttribute("Home", home)
	end
	local role = model:GetAttribute("Role")
	local mode = folder:GetAttribute("Mode") or "idle"
	local since = now - (folder:GetAttribute("Since") or now)
	if role == "loop" then
		return home, model:GetAttribute("Track"), now
	elseif role == "queue" then
		local slot = model:GetAttribute("Slot") or 1
		-- distances along the fan's own forward (+Z local: he faces the gate)
		local _, zq = queueSpot(slot, model:GetAttribute("Side"))
		local back, ahead = Streets.STREET_Z - zq, zq - Streets.GATE_Z
		local length = back + ahead
		if mode == "arrive" then
			-- a steady stream: each fan walks street -> gate, then comes round again, staggered by slot
			local period = length / Streets.WALK_SPEED + 1.5
			local t = since + slot * 1.37
			local p = (t % period) / (length / Streets.WALK_SPEED)
			if p > 1 or since > Streets.ARRIVE - 1 and p > 0.95 then return HIDE, nil, 0 end
			return home * CFrame.new(0, 0, -back + p * length), model:GetAttribute("Walk"), t
		elseif mode == "match" then
			return HIDE, nil, 0
		elseif mode == "leave" then
			local won = folder:GetAttribute("Result") == "win" and model:GetAttribute("Side") == "home"
			local start = 1 + slot * 0.6
			local tleave = since - start
			if tleave < 0 then return HIDE, nil, 0 end
			if won and tleave < 4 then
				return home * CFrame.Angles(0, math.pi, 0), model:GetAttribute("Cheer"), tleave
			end
			if won then tleave -= 4 end
			local d = tleave * Streets.WALK_SPEED * (folder:GetAttribute("Result") == "loss" and 0.75 or 1)
			if d > length + 2 then return HIDE, nil, 0 end
			-- out of the gate and away up the street, facing it
			return home * CFrame.new(0, 0, ahead - d) * CFrame.Angles(0, math.pi, 0), model:GetAttribute("Walk"), tleave
		end
		if model:GetAttribute("Side") == "away" then return HIDE, nil, 0 end
		return home, nil, 0
	elseif role == "coach" then
		-- vehicles drive along their own -X: in from +X, away to -X
		local drive = Streets.COACH_DRIVE
		if mode == "arrive" then
			return home * CFrame.new(90 * (1 - ease(since / drive)), 0, 0), nil, 0
		elseif mode == "leave" then
			local t = since - 6
			if t <= 0 then return home, nil, 0 end
			if t > drive then return HIDE, nil, 0 end
			return home * CFrame.new(-90 * ease(t / drive) ^ 1.6, 0, 0), nil, 0
		end
		return home, nil, 0
	elseif role == "bus" or role == "deck" then
		local P = art().PLACEMENT.cupWin
		local ps = now - (folder:GetAttribute("ParadeSince") or now)
		local s0, s1 = P.OpenTopStart, P.OpenTopEnd
		local dx = s1[1] - s0[1]
		local x
		if ps < P.seconds then
			x = dx * ease(ps / P.seconds)
		elseif ps < P.seconds + Streets.PARADE_HOLD then
			x = dx
		else
			x = dx - 90 * ease((ps - P.seconds - Streets.PARADE_HOLD) / Streets.COACH_DRIVE)
		end
		-- the bus's home is its start; the deck's home is its spot on the bus at the start, turned the same
		-- way, so both move the same distance along their own X
		return home * CFrame.new(x, 0, 0), model:GetAttribute("Track"), ps
	end
	return nil
end

function Streets.startClient()
	if Streets.started or not art() then return end
	Streets.started = true
	local UserInputService = game:GetService("UserInputService")
	local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local range = phone and Streets.PHONE_RANGE or Streets.RANGE
	local grounds = workspace:WaitForChild("Grounds", 30)
	if not grounds then return end
	-- folder -> list of { model, parts (in rest order) }, rebuilt when its models change
	local streets = {}
	local function refresh(folder)
		local list = {}
		for _, model in ipairs(folder:GetDescendants()) do
			local role = model:IsA("Model") and model:GetAttribute("Role")
			if role and role ~= "still" and model.PrimaryPart then
				local byName = {}
				for _, c in ipairs(model:GetChildren()) do
					if c:IsA("BasePart") then byName[c.Name] = c end
				end
				local parts = {}
				for i, r in ipairs(rest(model:GetAttribute("Kind"))) do parts[i] = byName[r.path] or false end
				list[#list + 1] = { model = model, parts = parts }
			end
		end
		streets[folder] = list
	end
	local dirty = {}
	local function add(d)
		if d.Name == "MatchdayStreets" and d:IsA("Model") then
			dirty[d] = true
			d.DescendantAdded:Connect(function(x) if x:IsA("Model") then dirty[d] = true end end)
			d.DescendantRemoving:Connect(function(x) if x:IsA("Model") then dirty[d] = true end end)
		end
	end
	grounds.DescendantAdded:Connect(add)
	for _, d in ipairs(grounds:GetDescendants()) do add(d) end
	local acc, settle = 0, 0
	local parts, cfs, farAt = {}, {}, {}
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		settle += dt
		if acc < 1 / (phone and Streets.PHONE_FPS or Streets.FPS) then return end
		acc = 0
		if settle > 0.5 then -- new or changed street models: pick them up (after their parts have arrived)
			settle = 0
			for folder in pairs(dirty) do
				dirty[folder] = nil
				if folder.Parent then refresh(folder) else streets[folder] = nil end
			end
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local eye = cam.CFrame.Position
		local now = workspace:GetServerTimeNow()
		table.clear(parts)
		table.clear(cfs)
		for folder, list in pairs(streets) do
			if not folder.Parent then
				streets[folder] = nil
			else
				local origin = folder:GetAttribute("Origin")
				local near = origin ~= nil and (origin - eye).Magnitude < range
				-- far away and nothing happening: leave it as the server built it. Far away on a matchday: put
				-- everyone in place twice a second, not every step (Mark 21 Dec: "make sure nothing is slowing the game down")
				local farStep = not near and (farAt[folder] or 0) <= os.clock()
				if farStep then farAt[folder] = os.clock() + Streets.FAR_STEP end
				if near or (farStep and (folder:GetAttribute("Mode") ~= "idle" or folder:FindFirstChild("Parade"))) then
					for _, e in ipairs(list) do
						local model = e.model
						if model.Parent then
							local ok, base, trackName, t = pcall(Streets.plan, model, folder, now)
							if ok and base then
								if not near then trackName = nil end -- far away: put it in place, don't animate
								local ok2, cframes = pcall(Streets.pose, model:GetAttribute("Kind"), base, trackName, t or 0, model:GetAttribute("Scale"))
								if ok2 then
									for i, part in ipairs(e.parts) do
										if part and part.Parent then
											parts[#parts + 1] = part
											cfs[#cfs + 1] = cframes[i]
										end
									end
									parts[#parts + 1] = model.PrimaryPart
									cfs[#cfs + 1] = base
								end
							end
						end
					end
				end
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return Streets
