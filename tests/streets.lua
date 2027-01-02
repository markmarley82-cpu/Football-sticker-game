-- GPT's matchday streets (MatchdayStreets + StreetArt): builds every forecourt, checks nothing sits in a
-- built upgrade or the gate lane, runs a match day, a parade and the client loops on Roblox stand-ins with
-- real CFrame maths. Run with tests/check.sh (needs the Luau CLI).
local checks = 0
local function ok(c, msg) checks += 1; if not c then error("FAIL: " .. tostring(msg), 2) end end

------------------------------------------------------------ Vector3 / CFrame with real maths
local V3 = {}
V3.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	if k == "Position" then return v end
	return rawget(V3, k)
end
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end
V3.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return vec(-a.X, -a.Y, -a.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then return vec(b.X * a, b.Y * a, b.Z * a) end
	return vec(a.X * b, a.Y * b, a.Z * b)
end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = vec }

local CF = {}
local function cf(p, r) return setmetatable({ p = p, r = r }, CF) end
local I = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mm(a, b)
	local o = {}
	for i = 0, 2 do for j = 0, 2 do
		o[i * 3 + j + 1] = a[i * 3 + 1] * b[j + 1] + a[i * 3 + 2] * b[3 + j + 1] + a[i * 3 + 3] * b[6 + j + 1]
	end end
	return o
end
local function mv(r, v) return vec(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
local function quatToR(x, y, z, w)
	local n = math.sqrt(x * x + y * y + z * z + w * w); x, y, z, w = x / n, y / n, z / n, w / n
	return { 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w),
		2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w),
		2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y) }
end
local function rToQuat(r)
	local t = r[1] + r[5] + r[9]
	local x, y, z, w
	if t > 0 then local s = math.sqrt(t + 1) * 2; w = s / 4; x = (r[8] - r[6]) / s; y = (r[3] - r[7]) / s; z = (r[4] - r[2]) / s
	elseif r[1] > r[5] and r[1] > r[9] then local s = math.sqrt(1 + r[1] - r[5] - r[9]) * 2; w = (r[8] - r[6]) / s; x = s / 4; y = (r[2] + r[4]) / s; z = (r[3] + r[7]) / s
	elseif r[5] > r[9] then local s = math.sqrt(1 + r[5] - r[1] - r[9]) * 2; w = (r[3] - r[7]) / s; x = (r[2] + r[4]) / s; y = s / 4; z = (r[6] + r[8]) / s
	else local s = math.sqrt(1 + r[9] - r[1] - r[5]) * 2; w = (r[4] - r[2]) / s; x = (r[3] + r[7]) / s; y = (r[6] + r[8]) / s; z = s / 4 end
	return x, y, z, w
end
CF.__index = function(c, k)
	if k == "Position" then return c.p end
	if k == "X" then return c.p.X elseif k == "Y" then return c.p.Y elseif k == "Z" then return c.p.Z end
	return rawget(CF, k)
end
CF.__mul = function(a, b)
	if getmetatable(b) == V3 then return a.p + mv(a.r, b) end
	return cf(a.p + mv(a.r, b.p), mm(a.r, b.r))
end
CF.__add = function(a, v) return cf(a.p + v, a.r) end
CF.__sub = function(a, v) return cf(a.p - v, a.r) end
CF.__eq = function(a, b) return a.p == b.p end
function CF.Lerp(a, b, t)
	local ax, ay, az, aw = rToQuat(a.r)
	local bx, by, bz, bw = rToQuat(b.r)
	if ax * bx + ay * by + az * bz + aw * bw < 0 then bx, by, bz, bw = -bx, -by, -bz, -bw end
	return cf(a.p + (b.p - a.p) * t, quatToR(ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t, aw + (bw - aw) * t))
end
function CF.Inverse(a)
	local r = a.r
	local rt = { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] }
	return cf(-mv(rt, a.p), rt)
end
CFrame = {
	new = function(x, y, z, ...)
		if x == nil then return cf(vec(), I) end
		if type(x) == "table" then return cf(x, I) end
		local n = select("#", ...)
		if n == 9 then return cf(vec(x, y, z), { ... }) end
		if n == 4 then return cf(vec(x, y, z), quatToR(...)) end
		return cf(vec(x, y, z), I)
	end,
	Angles = function(rx, ry, rz) -- Roblox order: X, then Y, then Z (R = Rx * Ry * Rz)
		local cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
		local X = { 1, 0, 0, 0, cx, -sx, 0, sx, cx }
		local Y = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
		local Z = { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }
		return cf(vec(), mm(mm(X, Y), Z))
	end,
}

------------------------------------------------------------ Instances
local Inst = {}
local function children(o) return rawget(o, "_kids") end
local function signal() local s = { fns = {} }; function s:Connect(f) table.insert(self.fns, f) end; function s:Fire(...) for _, f in ipairs(self.fns) do f(...) end end; return s end
Inst.__index = function(o, k)
	local m = rawget(Inst, k)
	if m then return m end
	if k == "DescendantAdded" or k == "DescendantRemoving" then
		local key = "_" .. k
		if not rawget(o, key) then rawset(o, key, signal()) end
		return rawget(o, key)
	end
	return rawget(o, "_props")[k]
end
Inst.__newindex = function(o, k, v)
	local props = rawget(o, "_props")
	if k == "Parent" then
		local old = props.Parent
		if old then
			local a = old
			while a do
				local sig = rawget(a, "_DescendantRemoving")
				if sig then sig:Fire(o) end
				a = a.Parent
			end
			local kids = children(old)
			for i, c in ipairs(kids) do if c == o then table.remove(kids, i) break end end
		end
		if v then table.insert(children(v), o) end
		props.Parent = v
		if v then
			local a = v
			while a do
				local sig = rawget(a, "_DescendantAdded")
				if sig then
					sig:Fire(o)
					for _, d in ipairs(Inst.GetDescendants(o)) do sig:Fire(d) end
				end
				a = a.Parent
			end
		end
		return
	end
	props[k] = v
end
function Inst.GetChildren(o) return table.clone(children(o)) end
function Inst.GetDescendants(o)
	local out = {}
	local function walk(x) for _, c in ipairs(children(x)) do out[#out + 1] = c; walk(c) end end
	walk(o)
	return out
end
function Inst.FindFirstChild(o, name) for _, c in ipairs(children(o)) do if c.Name == name then return c end end return nil end
function Inst.WaitForChild(o, name) return o:FindFirstChild(name) end
function Inst.IsA(o, cls) return o.ClassName == cls or (cls == "BasePart" and o.ClassName == "Part") end
function Inst.SetAttribute(o, k, v) rawget(o, "_attrs")[k] = v end
function Inst.GetAttribute(o, k) return rawget(o, "_attrs")[k] end
function Inst.Destroy(o) o.Parent = nil end
local allParts = {}
local function new(cls)
	local o = setmetatable({ _props = { ClassName = cls, Name = cls }, _kids = {}, _attrs = {} }, Inst)
	if cls == "Part" then table.insert(allParts, o) end
	return o
end
Instance = { new = new }

------------------------------------------------------------ the rest of Roblox
local function enumItems(names) local t = {}; for i, n in ipairs(names) do t[i] = { Name = n, Value = i - 1 } end; return t end
local normal = enumItems({ "Right", "Top", "Back", "Left", "Bottom", "Front" })
local fonts = enumItems({ "Legacy", "Arial", "ArialBold", "SourceSans", "SourceSansBold" })
Enum = setmetatable({
	NormalId = setmetatable({ GetEnumItems = function() return normal end }, { __index = function(_, k) for _, i in ipairs(normal) do if i.Name == k then return i end end end }),
	Font = setmetatable({ GetEnumItems = function() return fonts end }, { __index = function(_, k) return { Name = k } end }),
}, { __index = function(_, k) return setmetatable({}, { __index = function(_, n) return k .. "." .. n end }) end })
Color3 = { fromRGB = function(r, g, b) return { R = r, G = g, B = b } end }
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
UDim2 = { fromScale = function(x, y) return { x, y } end }
ColorSequence = { new = function(...) return { ... } end }
NumberSequence = { new = function(...) return { ... } end }
NumberRange = { new = function(...) return { ... } end }

local clock = 1000
local timers = {}
task = {
	delay = function(t, f) table.insert(timers, { at = clock + t, f = f }) end,
	spawn = function(f) f() end,
}
local function advance(to)
	while true do
		table.sort(timers, function(a, b) return a.at < b.at end)
		local t = timers[1]
		if not t or t.at > to then break end
		table.remove(timers, 1)
		clock = t.at
		t.f()
	end
	clock = to
end

local storage = new("Folder")
local streetArtModule = new("ModuleScript"); streetArtModule.Name = "StreetArt"; streetArtModule.Parent = storage
local heartbeat = signal()
local grounds = new("Folder"); grounds.Name = "Grounds"
local camera = { CFrame = CFrame.new(0, 20, 120) }
local moves = 0
workspace = {
	GetServerTimeNow = function() return clock end,
	CurrentCamera = camera,
	WaitForChild = function(_, n) return n == "Grounds" and grounds or nil end,
	BulkMoveTo = function(_, parts, cfs)
		ok(#parts == #cfs, "BulkMoveTo lists match")
		for i, p in ipairs(parts) do p.CFrame = cfs[i] end
		moves += #parts
	end,
}
local services = {
	ReplicatedStorage = storage,
	RunService = { Heartbeat = heartbeat },
	UserInputService = { TouchEnabled = false, KeyboardEnabled = true },
}
game = { GetService = function(_, n) return assert(services[n], n) end }
local loaded = {}
function require(m)
	local name = m.Name
	if not loaded[name] then loaded[name] = dofile(name .. ".lua") end
	return loaded[name]
end

local Art = dofile("StreetArt.lua")
local S = dofile("MatchdayStreets.lua")
ok(S.art() == loaded.StreetArt, "StreetArt loads through ReplicatedStorage")

------------------------------------------------------------ data
local kinds = 0
for name, m in pairs(Art.MODELS) do
	kinds += 1
	ok(#m.parts > 0, name)
	for _, p in ipairs(m.parts) do ok(p[2][1] > 0 and p[2][2] > 0 and p[2][3] > 0, name .. " part size") end
end
ok(kinds == 25, "25 models (got " .. kinds .. ")")
local tracks = 0
for name, t in pairs(Art.TRACKS) do
	tracks += 1
	ok(Art.MODELS[t.model], name .. " model")
	ok(#t.frames == 16, name .. " has 16 poses")
	local rests = S.rest(t.model)
	for _, r in ipairs(rests) do
		local key = table.find(t.own, r.path) and r.path or r.group
		ok(t.frames[1][key], name .. ": " .. r.path .. " has a transform")
	end
end
ok(tracks == 20, "20 loops")

------------------------------------------------------------ the people in the players' own shapes (24 Dec)
do
	local shapes = dofile("PlayerShapes.lua").PARTS
	local people = 0
	for name, m in pairs(Art.MODELS) do
		local r = S.rounded(name, m, shapes)
		if r ~= m.parts then
			people += 1
			local n = {}
			for _, p in ipairs(r) do
				if p.look then
					n[p.look] = (n[p.look] or 0) + 1
					ok(p.look == "ball" or shapes[p.look], name .. " " .. p.look)
				end
				for _, q in ipairs(m.parts) do -- arms and legs stay where the loops turn them
					if q[1] == p[1] and q.g == p.g and p.g:find("Arm") then ok(q[3] == p[3] and q[2] == p[2], name .. " " .. p[1]) end
				end
			end
			ok(n.torso == 1 and n.head == 1 and n.arm == 2 and n.sleeve == 4 and n.boot == 2, name .. " is whole")
			ok(n.eyes == 1, name .. " has eyes")
			ok(#r <= #m.parts, name .. " has no extra parts")
		end
	end
	ok(people == 12, "12 people (got " .. people .. ")")
end

------------------------------------------------------------ build every forecourt
local KIT = { shirt = { 200, 30, 40 }, trim = { 250, 250, 250 } }
-- the ground's own things the stalls must keep out of (StadiumBuilder coordinates, x1, x2, z1, z2)
local function blockers(levels)
	local b = {
		{ "gate lane", -7.2, 7.2, 52, 76 },
		{ "left gate pier", -8.8, -7.2, 61, 63 }, { "right gate pier", 7.2, 8.8, 61, 63 },
		{ "left gate wing", -22, -8, 61.5, 62.5 }, { "right gate wing", 8, 22, 61.5, 62.5 },
		{ "tree", -57, -51, 60, 66 }, { "tree", 51, 57, 60, 66 },
	}
	if (levels.shop or 0) >= 1 then
		table.insert(b, { "tea hut", 35, 45, 54, 62 })
		table.insert(b, { "burger van", 13.5, 27.5, 55, 61.3 })
		table.insert(b, { "tea counter", 35.5, 44.5, 62, 63.4 })
	end
	if (levels.shop or 0) >= 2 then
		table.insert(b, { "club shop", -44, -28, 53, 63.7 })
	end
	if (levels.stands or 0) >= 3 then
		table.insert(b, { "honours room", -25, -15, 56, 62.4 })
	end
	return b
end
local function footprint(model)
	-- world box of a model's parts (all axis-aligned at build: yaw 0 or 180)
	local x1, x2, z1, z2 = math.huge, -math.huge, math.huge, -math.huge
	for _, p in ipairs(model:GetChildren()) do
		if p.ClassName == "Part" and p.Name ~= "Anchor" then
			local c = p.CFrame.Position
			local hx, hz = p.Size.X / 2, p.Size.Z / 2
			x1, x2, z1, z2 = math.min(x1, c.X - hx), math.max(x2, c.X + hx), math.min(z1, c.Z - hz), math.max(z2, c.Z + hz)
		end
	end
	return x1, x2, z1, z2
end
local built = 0
local origin = vec(0, 0, 0)
for stands = 0, 4 do for shop = 0, 2 do for att = 0, 1, 0.5 do
	local levels = { stands = stands, shop = shop, lights = 0, screen = 0 }
	local ground = new("Model")
	local folder = S.build(ground, origin, levels, { kit = KIT, crest = "BADGEKEY" }, att)
	ok(folder and folder.Parent == ground, "built")
	local fans, queue, badges = 0, 0, 0
	for _, m in ipairs(folder:GetChildren()) do
		ok(m.Name:sub(1, 5) ~= "Cheer", "no model named Cheer...")
		local kind = m:GetAttribute("Kind")
		local x1, x2, z1, z2 = footprint(m)
		for _, b in ipairs(blockers(levels)) do
			local inLane = b[1] == "gate lane"
			local overlap = x1 < b[3] - 0.05 and x2 > b[2] + 0.05 and z1 < b[5] - 0.05 and z2 > b[4] + 0.05
			ok(not overlap, string.format("%s (%.1f..%.1f, %.1f..%.1f) is in the %s at stands %d shop %d", kind, x1, x2, z1, z2, b[1], stands, shop))
		end
		ok(x1 >= -90 and x2 <= 90 and z2 <= 76, kind .. " stays on the plot, off the road")
		local role = m:GetAttribute("Role")
		if role == "queue" then queue += 1 end
		if role == "loop" or role == "queue" then fans += 1 end
		for _, p in ipairs(m:GetDescendants()) do
			if p.Name == "BadgeGui" then badges += 1; ok(p:GetAttribute("BadgeKey") == "BADGEKEY", "badge key") end
			if p.ClassName == "Part" and p.Name ~= "Anchor" then
				ok(p.CanCollide == false and p.CanTouch == false and p.CanQuery == false and p.Anchored == true, "street parts don't get in the way")
				if p.Name:match("_Home$") then ok(p.Color.R == 200, "home colour on " .. p.Name) end
			end
		end
	end
	ok(queue == S.queueSize(att), "queue size by attendance")
	ok(queue >= S.QUEUE_MIN and queue <= S.QUEUE_MAX, "queue size in range")
	ok(fans >= 4 + S.QUEUE_MIN, "the characters are there")
	ok(badges > 0, "your badge on the flags / banners")
	built += 1
end end end
ok(S.queueSize(0) == S.QUEUE_MIN and S.queueSize(1) == S.QUEUE_MAX, "queue min/max")
print("forecourts built:", built)

------------------------------------------------------------ client loops + match day + parade
local function addGround(x, turned)
	local g = new("Model"); g.Name = "Ground"
	local o = vec(x, 0, 0)
	local folder = S.build(g, o, { stands = 2, shop = 0 }, { kit = KIT, crest = "K", turn = turned }, 0.6)
	if turned then -- what StadiumBuilder does after building: turn every part about the plot centre
		local turn = CFrame.new(o) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-o)
		for _, p in ipairs(g:GetDescendants()) do if p.ClassName == "Part" then p.CFrame = turn * p.CFrame end end
	end
	g.Parent = grounds
	return g, folder
end
local g1, f1 = addGround(0, false)
local g2, f2 = addGround(0, true) -- a south-row ground at the same spot, turned
S.startClient()
ok(#heartbeat.fns == 1, "client loop started")
local function step(seconds)
	local stop = clock + seconds
	while clock < stop do
		advance(math.min(stop, clock + 1 / 30))
		heartbeat.fns[1](1 / 30)
	end
end
step(1)
ok(moves > 0, "fans near the camera animate")
-- a character's loop moves him but keeps him on his spot
local jules
for _, m in ipairs(f1:GetChildren()) do if m:GetAttribute("Kind") == "Jules" then jules = m end end
local function snap(m) local t = {}; for _, p in ipairs(m:GetChildren()) do t[p] = p.CFrame.Position end; return t end
local a = snap(jules)
step(0.4)
local b = snap(jules)
local most = 0
for p, q in pairs(b) do most = math.max(most, (q - a[p]).Magnitude) end
ok(most > 0.05, "Jules moves (" .. most .. ")")
for p, q in pairs(b) do ok((q - jules.PrimaryPart.CFrame.Position).Magnitude < 6, "Jules stays on his spot") end
-- the freestyler's tricks (Mark: "the little man outside doing keep ups just stands still", "Make a few tricks"):
-- one whole routine sampled 30 times a second
do
	local rests = S.rest("Freestyler")
	local idx = {}
	for i, r in ipairs(rests) do idx[r.path] = i end
	local ball, boot, stand, head = idx["Ball/Ball_0_Fixed"], idx["LeftLeg/Boot_1_Fixed"], idx["RightLeg/Boot_1_Fixed"], idx["Head/Head_0_Fixed"]
	ok(ball and boot and stand and head, "freestyler's ball, boots and head found")
	local total, seen = 0, {}
	for _, k in ipairs(S.ROUTINE) do total += S.TRICKS[k].time; seen[k] = true end
	for k in pairs(S.TRICKS) do ok(seen[k], "trick " .. k .. " is in the routine") end
	ok(total > 6 and total < 20, "a routine of " .. string.format("%.1f", total) .. " s")
	local start = 1000 * total -- any whole number of routines: the routine starts again here
	local first = S.pose("Freestyler", CFrame.new(), "juggle", start)
	local last, worstJump, lowBoot, standMoved, highBall = nil, 0, math.huge, 0, -math.huge
	for k = 0, math.ceil(total * 30) do
		local cfs = S.pose("Freestyler", CFrame.new(), "juggle", start + k / 30)
		if last then
			for i in ipairs(cfs) do worstJump = math.max(worstJump, (cfs[i].Position - last[i].Position).Magnitude) end
		end
		last = cfs
		lowBoot = math.min(lowBoot, cfs[boot].Position.Y)
		highBall = math.max(highBall, cfs[ball].Position.Y)
		standMoved = math.max(standMoved, (cfs[stand].Position - first[stand].Position).Magnitude)
	end
	ok(worstJump < 0.75, "tricks: nothing jumps between frames (" .. string.format("%.2f", worstJump) .. " studs)")
	ok(lowBoot - 0.18 > 0, "tricks: the kicking boot never goes into the ground (" .. string.format("%.2f", lowBoot) .. ")")
	ok(standMoved < 0.1, "tricks: the standing foot stays put (" .. string.format("%.2f", standMoved) .. ")")
	ok(highBall > first[ball].Position.Y + 4, "tricks: the big flick goes high (" .. string.format("%.1f", highBall) .. ")")
	-- at every touch the ball is where that trick plays it: on the foot, on the thigh, on top of the head
	local at = start
	for n, k in ipairs(S.ROUTINE) do
		local cfs = S.pose("Freestyler", CFrame.new(), "juggle", at + 1e-4)
		local b = cfs[ball].Position
		if k == "feet" or k == "flick" then
			local g = b - cfs[boot].Position
			ok(math.abs(g.Y - 0.6) < 0.3 and math.abs(g.X) < 0.2 and math.abs(g.Z) < 0.4, "touch " .. n .. " (" .. k .. "): ball on his foot")
		elseif k == "head" then
			local g = b - cfs[head].Position
			ok(g.Y > 0.9 and g.Y < 1.3 and math.abs(g.X) < 0.3 and math.abs(g.Z) < 0.4, "touch " .. n .. ": ball on his head (" .. string.format("%.2f %.2f %.2f", g.X, g.Y, g.Z) .. ")")
		elseif k == "knee" then
			ok(b.Y > 1.8 and b.Y < 2.5 and b.Z > 0.2 and b.Z < 1.1, "touch " .. n .. ": ball on his knee (" .. string.format("%.2f %.2f", b.Y, b.Z) .. ")")
		end
		at += S.TRICKS[k].time
	end
	-- the same on every screen: the routine runs on the server's clock (Streets.plan gives loops `now`)
	local a1, a2 = S.trickAt(start + 3.3), S.trickAt(start + 3.3)
	ok(a1 == a2, "same trick for the same time")
end
-- smooth: no body part jumps far in one step
local lastPos = {}
local worst = 0
for _ = 1, 60 do
	step(1 / 30)
	for _, p in ipairs(jules:GetChildren()) do
		if p.ClassName == "Part" then
			local q = p.CFrame.Position
			if lastPos[p] then worst = math.max(worst, (q - lastPos[p]).Magnitude) end
			lastPos[p] = q
		end
	end
end
ok(worst < 1.5, "loops are smooth (worst step " .. worst .. ")")

-- match day at both grounds
local function queueFans(folder, side)
	local out = {}
	for _, m in ipairs(folder:GetDescendants()) do
		if m.ClassName == "Model" and m:GetAttribute("Role") == "queue" and m:GetAttribute("Side") == side then out[#out + 1] = m end
	end
	return out
end
local kickOff = clock
for _, g in ipairs({ g1, g2 }) do
	S.matchDay(g, { awayKit = { shirt = { 10, 20, 200 }, trim = { 255, 255, 0 } }, homeKit = KIT, seconds = 60, big = true, result = "win" })
end
step(1.2) -- the client picks up the new models
ok(f1:GetAttribute("Mode") == "arrive", "arrive")
local away = queueFans(f1, "away")
ok(#away == S.queueSize(0.6), "away queue")
for _, m in ipairs(away) do
	for _, p in ipairs(m:GetChildren()) do
		if p.Name:match("_Away$") then ok(p.Color.B == 200, "away fans in the away shirt") end
	end
end
local coach, team
for _, m in ipairs(f1:FindFirstChild("Today"):GetChildren()) do
	if m:GetAttribute("Kind") == "AwayCoach" then coach = m end
	if m:GetAttribute("Kind") == "TeamCoach" then team = m end
end
ok(coach and team, "away coach, and the team coach for a big match")
-- walkers head for the gate: a home queue fan's Z goes down over a second (unturned ground)
local walker = queueFans(f1, "home")[1]
local function z(m) return m.PrimaryPart.CFrame.Position.Z end
local function shown(m) return m.PrimaryPart.CFrame.Position.Y > -100 end
local zs = {}
for i = 1, 16 do step(0.25); zs[i] = shown(walker) and z(walker) or false end
local fell = 0
for i = 2, 16 do if zs[i] and zs[i - 1] and zs[i] < zs[i - 1] - 0.01 then fell += 1 end end
ok(fell >= 4, "fans walk towards the gate (unturned)")
for i = 1, 16 do if zs[i] then ok(zs[i] > S.GATE_Z - 0.5 and zs[i] < S.STREET_Z + 0.5, "walkers stay between the street and the gate") end end
-- on the turned ground the same fan walks the other way in world Z (the ground faces the other road)
local walker2 = queueFans(f2, "home")[1]
local z2s = {}
for i = 1, 16 do step(0.25); z2s[i] = shown(walker2) and z(walker2) or false end
local rose = 0
for i = 2, 16 do if z2s[i] and z2s[i - 1] and z2s[i] > z2s[i - 1] + 0.01 then rose += 1 end end
ok(rose >= 4, "fans walk towards the gate (turned ground)")
ok(math.abs(z(walker2)) < 80, "turned walkers stay on their plot")
-- the coach pulls in and stops at its stop
ok(coach.PrimaryPart.CFrame.Position.X - coach.PrimaryPart:GetAttribute("Home").Position.X < 1, "coach has pulled in after 5 s")
-- the match: forecourt quiet (queue hidden)
advance(clock + S.ARRIVE)
step(0.5)
ok(f1:GetAttribute("Mode") == "match", "match")
ok(not shown(walker), "queue fans are inside the ground during the match")
-- full time: a win, they cheer then walk out
advance(kickOff + 60 + 0.1)
step(0.5)
ok(f1:GetAttribute("Mode") == "leave" and f1:GetAttribute("Result") == "win", "leave after a win")
step(6)
ok(z(walker) > 60 and z(walker) < 80, "home fans out on the forecourt")
advance(clock + S.LEAVE + 1)
step(0.5)
ok(f1:GetAttribute("Mode") == "idle" and not f1:FindFirstChild("Today"), "back to idle, the visitors gone")
step(1.2)
ok(math.abs(z(walker) - walker.PrimaryPart:GetAttribute("Home").Position.Z) < 0.01, "home queue back in its spot")

-- a newer match while one is still on: the old timers don't end the new one
S.matchDay(g1, { awayKit = { shirt = { 1, 2, 3 } }, seconds = 60, result = "loss" })
advance(clock + 5)
S.matchDay(g1, { awayKit = { shirt = { 1, 2, 3 } }, seconds = 60, result = "draw" })
advance(clock + 58)
ok(f1:GetAttribute("Mode") ~= "leave", "an older match's full time doesn't end the newer one")
advance(clock + 5)
ok(f1:GetAttribute("Result") == "draw", "the newer match's result")
advance(clock + S.LEAVE + 1)

-- the cup parade: the bus drives start -> end, the deck rides with it, then it all goes
S.parade(g1, { kit = KIT, badge = "K" })
step(1.2)
local parade = f1:FindFirstChild("Parade")
ok(parade, "parade built")
local bus, cup, deckFan
for _, m in ipairs(parade:GetChildren()) do
	local k = m:GetAttribute("Kind")
	if k == "OpenTop" then bus = m elseif k == "Cup" then cup = m elseif k == "Paddy" then deckFan = m end
end
ok(bus and cup and deckFan, "bus, cup and deck fans")
local P = Art.PLACEMENT.cupWin
step(P.seconds + 0.5)
local busX = bus.PrimaryPart.CFrame.Position.X
ok(math.abs(busX - P.OpenTopEnd[1]) < 0.5, "bus at the end of the parade (" .. busX .. ")")
local gap = deckFan.PrimaryPart.CFrame.Position - bus.PrimaryPart.CFrame.Position
local want = vec(-9, 8.08, -0.76)
ok((gap - want).Magnitude < 0.05, "deck fans ride on the bus")
ok((cup.PrimaryPart.CFrame.Position - bus.PrimaryPart.CFrame.Position - vec(0.02, 9.48, 1.83)).Magnitude < 0.05, "the cup rides on the bus")
local cupPart = cup:GetChildren()[2]
ok(cupPart.Size.Y > 0 and cup:GetAttribute("Scale") == P.cupScale, "the cup is scaled up")
advance(clock + S.PARADE_HOLD + S.COACH_DRIVE + 1)
ok(not f1:FindFirstChild("Parade"), "parade cleared")

-- far away: nothing animates when idle
camera.CFrame = CFrame.new(5000, 20, 0)
step(1.2)
local before = moves
step(1)
ok(moves == before, "grounds far away are left alone")

print("streets:", checks, "checks")

-- Empty sites and high street. Exercise the real model builder, prompts, clocks and removal.
do
	os.clock=function() return clock end
	TweenInfo={new=function() return {} end}
	services.TweenService={Create=function(_,object,_,endState)
		return {Play=function() object.CFrame=endState.CFrame end}
	end}
	local create=Instance.new
	Instance.new=function(kind)
		local o=create(kind)
		if kind=="ProximityPrompt" then o.Triggered=signal() end
		return o
	end
	function Inst:FindFirstChildOfClass(cls)
		for _,v in ipairs(self:GetChildren()) do if v.ClassName==cls then return v end end
	end
	local oldIndex=Inst.__index
	Inst.__index=function(o,k)
		if k=="Position" and o.CFrame then return o.CFrame.Position end
		return oldIndex(o,k)
	end
	local town=dofile("TownArt.lua")
	local world=new("Model")
	local owners,origins,clears,notices={},{},{},{}
	for i=1,6 do origins[i]=vec((i-1)%3*220-220,0,i<=3 and -110 or 110) end
	owners[1]=true
	local sync=town.neighbourhoods(world,origins,owners,function(pl,msg) notices[pl]=msg end,
		function(origin) clears[origin]=(clears[origin] or 0)+1 end,
		function(pl,finish)
			if finish then notices[pl]=finish pl.laps=(pl.laps or 0)+1 end
			return pl.pending==true
		end)
	local function site(i) return world:FindFirstChild("Neighbourhood"..i) end
	for i=1,6 do sync(i) sync(i) end
	ok(not site(1) and not clears[origins[1]],"late startup respects the first manager")
	local count=0
	for i=2,6 do
		local model=assert(site(i))
		ok(clears[origins[i]]==1,"idempotent plot update")
		local n=0
		for _,v in ipairs(model:GetChildren()) do
			if v.Size then
				n+=1
				local pos=v.Position-origins[i]
				local extent=v.CFrame*vec(v.Size.X/2,0,v.Size.Z/2)-v.Position
				ok(math.abs(pos.X)+math.abs(extent.X)<90.01 and math.abs(pos.Z)+math.abs(extent.Z)<82.01,"within plot: "..v.Name)
				ok(v.Anchored and not v.CanTouch,"no free physics bodies")
			end
		end
		count+=n
		ok(n<=290,"part budget per block: "..n)
		ok(math.abs(math.abs(model:FindFirstChild("Stadium street").Position.Z)-34)<.01,"both sides meet stadium streets")
	end
	local function visitor(name)
		local ch=new("Model")
		local root=new("Part") root.Name="HumanoidRootPart" root.CFrame=CFrame.new() root.Parent=ch
		local h=new("Humanoid") h.Health=100 h.Parent=ch
		return {Character=ch,root=root,DisplayName=name,Parent=world}
	end
	local first,second=visitor("Blue"),visitor("Red")
	local function tap(p,part)
		p.root.CFrame=part.CFrame
		part:FindFirstChild("StreetActivity").Triggered:Fire(p)
	end
	local function lit(m)
		for _,v in ipairs(m:GetChildren()) do
			if v.Name=="Kick spot" and v:FindFirstChild("StreetActivity").Enabled then return v end
		end
	end
	local m=site(4)
	local mid=lit(m)
	mid:FindFirstChild("StreetActivity").Triggered:Fire(first)
	ok(lit(m)==mid,"cannot shoot from across town")
	tap(first,mid) ok(not lit(m),"locked during flight")
	advance(clock+.6)
	local nextPad=lit(m)
	ok(nextPad and nextPad~=mid,"target changes after kick")
	tap(second,nextPad) ok(lit(m)==nextPad,"another visitor cannot take over")
	for _=2,5 do tap(first,lit(m)) advance(clock+.6) end
	ok(notices[first]:find("Pitch best") and not notices[second],"result for scorer only")
	advance(clock+3) ok(lit(m)==mid,"back to centre")
	tap(first,mid) advance(clock+13) ok(lit(m)==mid,"abandoned run expires")
	tap(second,mid)
	for i=1,6 do owners[i]=true sync(i) ok(not site(i),"full server has no empty block") end
	advance(clock+14) ok(not notices[second],"no late score for vanished pitch")
	for i=1,6 do
		owners[i]=nil sync(i)
		ok(site(i)~=nil and site(i)~=m,"restored after departure")
		owners[i]=true sync(i)
	end
	local function stamp(pl,i) tap(pl,assert(world:FindFirstChild("Stamp "..i))) advance(clock+1.1) end
	notices[first]=nil -- clear the previous Five Shots result
	first.pending=true
	stamp(first,4) ok(not notices[first],"unclaimed prize reopens without starting a new lap")
	first.pending=nil
	stamp(first,2) stamp(first,2)
	ok(notices[first]:find("Already stamped 1/8"),"unique shops only")
	stamp(second,1)
	for i=1,8 do if i~=2 then stamp(first,i) end end
	ok(first.laps==1 and not second.laps,"only a full lap reaches the prize callback")
	ok(notices[first]:find("All 8 stamps") and notices[second]:find("1/8"),"independent laps on full server")
	advance(clock+4) stamp(first,8) ok(notices[first]:find("1/8"),"repeatable trail")
	for i=7,1,-1 do stamp(first,i) end
	ok(notices[first]:find("All 8 stamps! 7.7s") and notices[first]:find("Session best 7.7s"),"either direction, new personal best")
	advance(clock+4)
	for i=1,8 do stamp(first,i) advance(clock+1) end
	ok(notices[first]:find("Session best 7.7s"),"slower lap preserves personal best")
	local server=io.open("StickerServer.lua"):read("*a")
	local clear=assert(server:match("(local function clearSite%(origin%).-\n\tend)"))
	CFrame.lookAt=function(pos,dest) return CFrame.new(pos)*CFrame.Angles(0,dest.Z>pos.Z and math.pi or 0,0) end
	local inside,outside=visitor("Inside"),visitor("Outside")
	inside.root.CFrame=CFrame.new(origins[3])
	outside.root.CFrame=CFrame.new(origins[4])
	local moved
	function inside.Character:PivotTo(cf) moved=cf.Position end
	function outside.Character:PivotTo() moved="wrong site" end
	local move=assert(load("local Players=...\n"..clear.."\nreturn clearSite"))({GetPlayers=function() return {inside,outside} end})
	move(origins[3])
	ok(moved==vec(220,5,-21),"relocate only visitors inside a changing north site")
	inside.root.CFrame=CFrame.new(origins[6])
	move(origins[6])
	ok(moved==vec(220,5,21),"return south visitors to their street link")
	print("PASS neighbourhoods: "..count.." parts across five plots, two-player kicks, stamp trail and plot churn")
end

-- LEAGUE ARCH AND THE ROAD TO IT, FINISHED OFF (LeagueArchArt.finish, EastTownArt.finish): stands you can climb, a clear way in,
-- nothing on the grass or the road that stops anybody, and not too many parts
do
	V3.Lerp=function(a,b,t) return a+(b-a)*t end
	V3.__div=function(a,n) return a*(1/n) end
	CFrame.lookAt=function(from,to)
		local d=to-from local f=d*(1/d.Magnitude) local r=vec(-f.Z,0,f.X) r=r*(1/r.Magnitude)
		local u=vec(r.Y*f.Z-r.Z*f.Y,r.Z*f.X-r.X*f.Z,r.X*f.Y-r.Y*f.X)
		return cf(from,{r.X,u.X,-f.X,r.Y,u.Y,-f.Y,r.Z,u.Z,-f.Z})
	end
	UDim2.new=function(...) return {...} end
	Random={new=function(n) return {NextNumber=function() n=(n*16807)%2147483647 return n/2147483647 end} end}
	task.wait=function() end
	local World,East,Arch,Town=dofile("WorldArt.lua"),dofile("EastTownArt.lua"),dofile("LeagueArchArt.lua"),dofile("TownArt.lua")
	local where=CFrame.new(850,0,0)
	local arch=new("Model") for _,n in ipairs({{"Stadium",Arch.STADIUM},{"Walkout",Arch.WALKOUT},{"Dressing",Arch.DRESSING}}) do World.build(n[2],arch,n[1],where) end
	local extra=Arch.finish(arch,where,Town.kit)
	local function named(name) local l={} for _,o in ipairs(arch:GetDescendants()) do if o.Name==name then l[#l+1]=o end end return l end
	for _,n in ipairs({"FirstTier","SecondTier","ThirdTier","SeatTierEdge","ConcreteBowlBase","PlazaBollard"}) do ok(#named(n)==0,"the plain slabs are gone: "..n) end
	local steps=named("Stand step") ok(#steps==180 and #named("Stand seats")==180,"nine rows in twenty bays")
	for i=1,#steps,9 do for k=0,8 do
		local p=steps[i+k] local top=p.CFrame.Y+p.Size.Y/2
		ok(p.CanCollide and math.abs(p.CFrame.Y-p.Size.Y/2-1)<.01,"a step you can stand on, down to the ground")
		local below=k==0 and 1 or steps[i+k-1].CFrame.Y+steps[i+k-1].Size.Y/2 ok(top-below>0 and top-below<1.7,"low enough to walk up: "..top-below)
		if k==0 then for x=-50,50,5 do for z=-32,32,4 do -- the pitch is 100 by 64: measured from each step's own edges
			local l=p.CFrame:Inverse()*vec(850+x,p.CFrame.Y,z)
			ok(math.max(math.abs(l.X)-p.Size.X/2,math.abs(l.Z)-p.Size.Z/2)>4,"clear of the white lines")
		end end end
	end end
	local gates={} for _,g in ipairs(named("Gate sign")) do local t for _,d in ipairs(g:GetDescendants()) do if d.ClassName=="TextLabel" then t=d.Text end end ok(not gates[t],"one of each: "..t) gates[t]=true end
	for n=1,20 do ok(gates["GATE "..n],"gate "..n) end
	ok(extra:GetAttribute("Fans")>150 and extra:GetAttribute("Fans")<400,"a crowd, not a crush: "..extra:GetAttribute("Fans"))
	-- the way in, from the road to the centre circle, and the players' tunnel
	for _,o in ipairs(extra:GetDescendants()) do if (o.ClassName=="Part" or o.ClassName=="WedgePart") and o.CanCollide then
		local q,r,h=o.CFrame.Position,o.CFrame.r,o.Size
		local dx=(math.abs(r[1])*h.X+math.abs(r[2])*h.Y+math.abs(r[3])*h.Z)/2 local dz=(math.abs(r[7])*h.X+math.abs(r[8])*h.Y+math.abs(r[9])*h.Z)/2
		ok(math.abs(q.Z)-dz>5.5 or q.X+dx<735 or math.abs(q.X-850)-dx>100,"the way in is clear: "..o.Name)
	end end
	local count=0 for _,o in ipairs(arch:GetDescendants()) do if o.ClassName=="Part" or o.ClassName=="WedgePart" then count+=1 end end ok(count<1800,"parts at League Arch: "..count)
	-- the road
	local east=new("Model") World.build(East.EXTENSION,east,"Extension") World.build(East.SHOP_ROW,east,"ShopRow") World.build(East.EAST_SIGNS,east,"EastSigns")
	local homes=East.finish(east,Town.kit)
	for _,o in ipairs(homes:GetDescendants()) do if o.CanCollide then
		ok(math.abs(o.CFrame.Z)-o.Size.Z/2>13,"homes stay off the road and the pavement")
		ok(o.CFrame.X-o.Size.X/2>540 or o.CFrame.X+o.Size.X/2<522,"and off the turn-off")
		for _,s in ipairs(east:FindFirstChild("ShopRow"):GetDescendants()) do if s.CanCollide and s.Name=="Back and sides" then ok(math.abs(s.CFrame.X-o.CFrame.X)>(s.Size.X+o.Size.X)/2 or s.CFrame.Z*o.CFrame.Z<0,"and out of the shops") end end
	end end
	for _,o in ipairs(east:GetDescendants()) do if o.Name=="MainRoadExtension" then ok(o.Material=="Material.Asphalt","the same tarmac as the town") end end
	print("PASS League Arch and its road: "..count.." parts at the stadium, "..extra:GetAttribute("Fans").." supporters")
end
