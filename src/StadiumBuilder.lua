-- Football Sticker Game: Stadium Builder
-- This is a ModuleScript. It goes in ServerScriptService and MUST be
-- named StadiumBuilder. StickerServer uses it to build each player's
-- ground from blocks, bigger and better as they buy upgrades.
--
-- Everything is built around the centre of the pitch (origin), with the
-- pitch running along X. Plots never rotate, so positions are simple sums.
-- Supporters come from the Supporters module (ReplicatedStorage), see FanArt below.

local Builder = {}

-- ChatGPT's supporters (a ModuleScript "Supporters" in ReplicatedStorage). If it isn't
-- there the stands fall back to the plain block fans, so a ground always builds.
local FanArt
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("Supporters") or storage:WaitForChild("Supporters", 3)
	if module then
		local ok, art = pcall(require, module)
		if ok then FanArt = art end
	end
end
-- The players' sculpted shapes, so the fans match them (CardPlayer; missing or not uploaded = GPT's block fans)
local Looks, RoundFans
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("CardPlayer")
	if module and FanArt and FanArt.rounded then
		local ok, art = pcall(require, module)
		local shapes = ok and type(art) == "table" and art.shapes and art.dressAs and art.shapes()
		if shapes then Looks, RoundFans = art, FanArt.rounded(shapes) end
	end
end

-- ChatGPT's dugouts and scoreboard casing (a ModuleScript "GroundArt" in ReplicatedStorage).
-- Without it the old benches and plain big screen are built instead.
local GroundArt
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("GroundArt") or storage:WaitForChild("GroundArt", 3)
	if module then
		local ok, art = pcall(require, module)
		if ok then GroundArt = art end
	end
end

-- GPT's trophy cabinet and the two trophies (a ModuleScript "TrophyArt" in ReplicatedStorage).
-- Without it the Honours room keeps its plain gold cups.
local TrophyArt
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("TrophyArt") or storage:WaitForChild("TrophyArt", 3)
	if module then
		local ok, art = pcall(require, module)
		if ok then TrophyArt = art end
	end
end

-- GPT's matchday streets (ModuleScript "MatchdayStreets" + its data "StreetArt" in ReplicatedStorage):
-- stalls, gates, flags and fans on the forecourt. Only for players' own grounds (info.streets), never
-- the 3D match view or the tour. Missing = no streets.
local Streets
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("MatchdayStreets")
	if module then
		local ok, m = pcall(require, module)
		if ok and type(m) == "table" then Streets = m end
	end
end

-- ChatGPT's world art (a ModuleScript "WorldArt" in ReplicatedStorage): its four parody
-- sponsors go on the pitchside ad boards. Without it the boards keep their old words.
local WorldArt
do
	local storage = game:GetService("ReplicatedStorage")
	local module = storage:FindFirstChild("WorldArt") or storage:WaitForChild("WorldArt", 3)
	if module then
		local ok, art = pcall(require, module)
		if ok then WorldArt = art end
	end
end

-- What can be upgraded, how far, and what each level costs
-- Coins OR Robux (Data.LOOKS.upgrades, one developer product a level). No gate money since
-- looks-shop (19 Dec 2026): a ground is pride and looks only.
Builder.UPGRADES = {
	-- (Mark, 24 Dec: "The better the stands, too, more money": earns, coins only, the same as the burger van below)
	{ id = "stands", name = "Stands", max = 4, costs = { 150, 300, 600, 1000 }, earns = { 5, 10, 20, 30 },
		about = { "A covered terrace down one side", "A second stand and practice pitch", "Goal stands, suites and trophy display", "Five rows with glowing roof edges" },
		perk = "More fans, more coins at every home game" },
	{ id = "lights", name = "Floodlights", max = 2, costs = { 200, 500 },
		about = { "Two floodlight towers", "Four floodlight towers" }, perk = "Big lights round the pitch" },
	{ id = "screen", name = "Big Screen", max = 1, costs = { 400 },
		about = { "Live match feed and last result" }, perk = "Your matches live on the big screen" },
	-- earns = coins a home league or cup game at each level (Mark, 24 Dec: "why would you build a burger van if you weren't
	-- going to make money from a burger van"). Built with coins only, never Robux (Data.LOOKS.coinsOnly).
	{ id = "shop", name = "Burger Van & Club Shop", max = 2, costs = { 150, 350 }, earns = { 10, 25 },
		about = { "Tea hut and burger van", "A club shop" }, perk = "Hungry fans spend coins at every home game" },
}

-- Club chant pictures for the big screen: one table, Data.CHANT_ART in FootballData (21 clubs).
-- TODO: nothing shows them yet (no per-club chant moment on the server's big screen).
Builder.CHANT_SCREENS = (function()
	local ok, D = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData", 3))
	end)
	return ok and type(D) == "table" and D.CHANT_ART or {}
end)()

-- blades of grass over the top of a part (Data.turf in FootballData), nothing until the pictures are uploaded
function Builder.turf(part, name, tile)
	pcall(function()
		require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData", 3)).turf(part, name, tile)
	end)
end
-- a picture's bare id from Data.ART (FootballData), nil until it's uploaded
function Builder.art(name)
	local ok, id = pcall(function()
		return tonumber(string.match(require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData", 3)).art(name), "%d+$"))
	end)
	return ok and id or nil
end

Builder.PITCH_LENGTH = 100
Builder.PITCH_WIDTH = 64
-- THE MATCH VIEW'S PITCH (Mark, 22 Dec: "the pitches need to be bigger"): the men and goals stay the same size, the pitch
-- round them grows and the stands, boards and forecourt move out with it. Only the 3D match window (info.big); the real
-- grounds in the town stay PITCH_LENGTH by PITCH_WIDTH (their plots and the street have no room).
-- 25 Dec (Mark: "all the players are all standing on top of each other... the pitch needs to be bigger"): twice the grass of 134 by 86.
-- Then he saw it beside a real-size one (320 by 208 for these men): "Compromise." Halfway.
Builder.MATCH_LENGTH = 250
Builder.MATCH_WIDTH = 162
Builder.MATCH_GOAL = 1.4 -- the match's goals: this much wider, higher and deeper (twice the goal mouth)
-- a goal's half width, height and depth (match = the big pitch's)
function Builder.goal(match)
	local k = match and Builder.MATCH_GOAL or 1
	return 6 * k, 6 * k, 3 * k
end

local WHITE = Color3.fromRGB(245, 245, 245)
local WOOD = Color3.fromRGB(120, 85, 55)
local CONCRETE = Color3.fromRGB(170, 170, 175)
local GRASS_A = { 70, 160, 70 } -- the two stripes (red, green, blue)
local GRASS_B = { 60, 145, 62 }

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

local font={
 A="010101111101101",B="110101110101110",C="011100100100011",D="110101101101110",
 E="111100110100111",F="111100110100100",G="011100101101011",H="101101111101101",
 I="111010010010111",J="001001001101010",K="101101110101101",L="100100100100111",
 M="101111111101101",N="101111111111101",O="010101101101010",P="110101110100100",
 Q="010101101111011",R="110101110101101",S="011100010001110",T="111010010010010",
 U="101101101101111",V="101101101101010",W="101101111111101",X="101101010101101",
 Y="101101010010010",Z="111001010100111",
}
function Builder.initials(name)
 local initials={}
 for word in string.upper(name or ""):gmatch("[A-Z]+") do
  if word~="FC" and word~="AFC" then initials[#initials+1]=word:sub(1,1) end
  if #initials==3 then break end
 end
 if #initials==0 then return "FCG" end
 return #initials==1 and initials[1].."FC" or table.concat(initials)
end
local function standLayout(s)
 local rows=s==4 and 5 or 3
 local stands={{-1,false,0,s==0 and 34 or 94,s==0 and 2 or rows,s>=1}}
 for _,side in ipairs({-1,1}) do
  if s>=2 then stands[#stands+1]={1,false,side*27,40,rows,s==4} end
  if s>=3 then stands[#stands+1]={side,true,0,58,rows,s==4} end
 end
 return stands
end
local function bayCount(len) return math.max(2,math.floor(len/14)) end
function Builder.capacity(level)
 local n=0
 for _,stand in ipairs(standLayout(level)) do n=n+stand[5]*bayCount(stand[4])*4 end
 return n
end
function Builder.expectedCrowd(capacity,rating)
 return math.max(1,math.floor(capacity*Builder.attendance(rating)+.5))
end

-- GPT's scoreboard face (1100 x 600 drawing, here at half size on a 550 x 300 screen).
-- Named labels the server fills in: Header, HomeWell/AwayWell (badges), HomeName,
-- AwayName, Phase, HomeScore, AwayScore and ScreenText (the commentary line).
-- The home well is the ground's own club; with no opponent the away well stays empty.
function Builder.scoreboardFace(sg, info)
	local k = .5
	local function label(name, x0, y0, x1, y1, size, colour)
		local t = Instance.new("TextLabel")
		t.Name = name
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(x0 * k, y0 * k)
		t.Size = UDim2.fromOffset((x1 - x0) * k, (y1 - y0) * k)
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = colour or Color3.new(1, 1, 1)
		t.TextScaled = true
		t.TextWrapped = true
		t.Text = ""
		t.ZIndex = 2
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = size
		cap.Parent = t
		t.Parent = sg
		return t
	end
	local face = Instance.new("ImageLabel")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.BackgroundColor3 = Color3.fromRGB(16, 34, 74)
	face.Image = GroundArt.SCOREBOARD_FACE
	face.Parent = sg
	local navy = Color3.fromRGB(14, 34, 70)
	label("Header", 80, 50, 1020, 100, 30, navy).Text = string.upper(info.clubName)
	label("Phase", 446, 160, 654, 205, 20, navy)
	label("HomeScore", 404, 232, 528, 382, 70, navy).Text = "-"
	label("AwayScore", 572, 232, 696, 382, 70, navy).Text = "-"
	label("HomeName", 60, 385, 336, 428, 18).Text = string.upper(info.clubName)
	label("AwayName", 764, 385, 1040, 428, 18)
	local words = label("ScreenText", 80, 480, 1020, 548, 22, Color3.fromRGB(255, 224, 85))
	words.Text = info.lastResult or "WELCOME!"
	local homeWell
	for _, side in ipairs({ { "HomeWell", 198 }, { "AwayWell", 902 } }) do
		local well = Instance.new("Frame")
		homeWell = homeWell or well
		well.Name = side[1]
		well.BackgroundTransparency = 1
		well.Position = UDim2.fromOffset((side[2] - 72) * k, (272 - 72) * k)
		well.Size = UDim2.fromOffset(144 * k, 144 * k)
		well.ZIndex = 2
		well.Parent = sg
	end
	-- the home badge: the real picture, drawn by each player's own game from the badge key
	-- (BadgeKey/BadgeSize, see StickerBook track); the old pixel squares only without a key
	if info.crest and not info.viewport then
		homeWell:SetAttribute("BadgeKey", info.crest)
		homeWell:SetAttribute("BadgeSize", 72)
	elseif info.crestRects then
		local well = homeWell
		for _, r in ipairs(info.crestRects) do
			local n = r[5]
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.fromRGB(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256)
			local n = info.crestSamples or 12
			f.Position = UDim2.fromScale(r[1] / n, r[2] / n)
			f.Size = UDim2.fromScale((r[3] - r[1]) / n, (r[4] - r[2]) / n)
			f.ZIndex = 3
			f.Parent = well
		end
	end
end

-- Between matches the screen shows this instead (Mark, 24 Dec: the board looked "terrible and off center", your badge alone
-- on the left): your badge, club name and last result down the middle. StickerServer swaps the two for a match.
function Builder.idleFace(screen, info, trim)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "IdleGui"
	sg.Face = Enum.NormalId.Right
	sg.PixelsPerStud = 25 -- 550 x 300
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local back = Instance.new("Frame")
	back.Name = "IdleBack"
	back.Size = UDim2.fromScale(1, 1)
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Color3.fromRGB(16, 34, 74)
	back.Parent = sg
	local crest = info.crest and not info.viewport
	if crest then
		local well = Instance.new("Frame")
		well.Name = "IdleWell"
		well.BackgroundTransparency = 1
		well.Position = UDim2.fromOffset(200, 18)
		well.Size = UDim2.fromOffset(150, 150)
		well.ZIndex = 2
		well:SetAttribute("BadgeKey", info.crest)
		well:SetAttribute("BadgeSize", 150)
		well.Parent = sg
	end
	local line = Instance.new("Frame")
	line.Name = "IdleLine"
	line.BorderSizePixel = 0
	line.BackgroundColor3 = trim
	line.Position = UDim2.fromOffset(215, crest and 228 or 170)
	line.Size = UDim2.fromOffset(120, 4)
	line.ZIndex = 2
	line.Parent = sg
	for _, r in ipairs({
		{ "IdleName", crest and 178 or 100, 44, 36, Color3.new(1, 1, 1), string.upper(info.clubName) },
		{ "IdleText", crest and 242 or 188, 34, 22, Color3.fromRGB(255, 224, 85), info.lastResult or "WELCOME!" },
	}) do
		local t = Instance.new("TextLabel")
		t.Name = r[1]
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(25, r[2])
		t.Size = UDim2.fromOffset(500, r[3])
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = r[5]
		t.TextScaled = true
		t.Text = r[6]
		t.ZIndex = 2
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = r[4]
		cap.Parent = t
		t.Parent = sg
	end
	sg.Parent = screen
end

-- Build a stadium. levels = { stands = 0..4, lights = 0..2, screen = 0..1, shop = 0..2 }
-- info = { clubName, ownerName, record = { played, won, drawn, lost }, lastResult = "..." , kit = { shirt, trim } }
-- Badge: info.crest = Badge.key (world: SurfaceGui badges drawn by the client), info.crestRects =
-- Badge.rects squares (flags, and the block fallback), info.crestSamples = their grid size (12 if
-- not said), info.viewport = true when built in a ViewportFrame (blocks, as SurfaceGuis don't draw).
-- Returns the Model.
function Builder.build(parent, origin, levels, info)
	local model = Instance.new("Model")
	model.Name = "Stadium"
	-- Straight to the pitch on a first match. Do not allocate the unseen walk-out,
	-- outdoor shops or owner prompts. Live town grounds always keep the full exterior.
	local straight = info.viewport and info.straight
	local L, W = Builder.PITCH_LENGTH, Builder.PITCH_WIDTH
	-- growX / growZ: how much further out each side is than on the town's pitch (0 there)
	local growX = info.big and (Builder.MATCH_LENGTH - L) / 2 or 0
	local growZ = info.big and (Builder.MATCH_WIDTH - W) / 2 or 0
	local pushing = true -- everything off the pitch is written for the town's size and moved out by that much
	local function out(v)
		if not pushing or growX + growZ == 0 then return v end
		local x, z = v.X, v.Z
		if math.abs(x) >= 50 then x += growX * math.sign(x) end
		if math.abs(z) >= 32 then z += growZ * math.sign(z) end
		return Vector3.new(x, v.Y, z)
	end
	local club = rgb(info.kit.shirt)
	local trim = rgb(info.kit.trim)

	-- (24 Dec, frame rate: wee bits and anything lying flat cast no shadow, as in TownArt. A ground with everything built cast 1354)
	local function shades(size) return size.Y > .2 and size.X * size.Y * size.Z > 6 end
	local function block(name, size, offset, color, material, transparency)
		local p = Instance.new("Part")
		p.CastShadow = name ~= "Pitch" and shades(size)
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = CFrame.new(origin + out(offset))
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Transparency = transparency or 0
		p.Parent = model
		return p
	end

	local V = Vector3.new
	local C = Color3.fromRGB
	local navy, steel, gold = C(19,37,61), C(71,96,117), C(255,195,38)
	local s = levels.stands or 0
	local variant = info.variant or 0
	local neon = Enum.Material.Neon
	local function piece(name,x,y,z,w,h,d,color,material)
		local p=block(name,V(w,h,d),V(x,y,z),color,material)
		p.CanCollide=false
		p.CanTouch=false
		p.CanQuery=false
		return p
	end
	-- THE GROUND'S BUILDING BLOCKS (24 Dec 2026, Mark: the stadium in the game must look better):
	-- a round post or wheel (axis "x", "y" or "z"), a ball, a bar between two points and a wedge.
	local BRICK, STONE, IRON = C(158,84,64), C(226,214,190), C(28,32,42)
	local brickwork = Enum.Material.Brick
	local function rod(name,x,y,z,across,long,axis,color,material)
		local p=piece(name,x,y,z,long,across,across,color,material)
		p.Shape=Enum.PartType.Cylinder
		if axis=="y" then p.CFrame=p.CFrame*CFrame.Angles(0,0,math.pi/2)
		elseif axis=="z" then p.CFrame=p.CFrame*CFrame.Angles(0,math.pi/2,0) end
		return p
	end
	local function ball(name,x,y,z,size,color,material)
		local p=piece(name,x,y,z,size,size,size,color,material)
		p.Shape=Enum.PartType.Ball
		return p
	end
	local function bar(name,a,b,w,h,color,material)
		a,b=out(a),out(b)
		local x,y,z=b.X-a.X,b.Y-a.Y,b.Z-a.Z
		local p=piece(name,0,0,0,w,h,math.sqrt(x*x+y*y+z*z),color,material)
		local mid=origin+V((a.X+b.X)/2,(a.Y+b.Y)/2,(a.Z+b.Z)/2)
		p.CFrame=CFrame.lookAt and CFrame.lookAt(mid,origin+b) or CFrame.new(mid)
		return p
	end
	local function wedge(name,x,y,z,w,h,d,yaw,color,material) -- its tall side is +Z before the turn
		local p=Instance.new("WedgePart")
		p.Name=name
		p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
		p.Size=V(w,h,d)
		p.CastShadow=shades(p.Size)
		p.CFrame=CFrame.new(origin+out(V(x,y,z)))*CFrame.Angles(0,yaw,0)
		p.Color=color
		p.Material=material or Enum.Material.SmoothPlastic
		p.Parent=model
		return p
	end
	-- ChatGPT's club flags, banners and parody boards (Supporters FLAGS / BANNERS / BOARDS) go on as Decals,
	-- which (unlike SurfaceGuis) also draw in the 3D match view's ViewportFrame. id nil/0 = nothing.
	local function decal(p,id,face)
		if not id or id==0 then return end
		local d=Instance.new("Decal")
		d.Name="ClubArt"
		d.Texture="rbxassetid://"..id
		d.Face=face or Enum.NormalId.Back
		d.Parent=p
		return d
	end
	local gear=FanArt and FanArt.FLAGS and FanArt or nil
	local awayFlag=gear and info.awayClub and gear.FLAGS[info.awayClub]
	local homeFlag=gear and not info.crestRects and info.clubName and gear.FLAGS[info.clubName]
	local function lettering(p,words,face,font)
		local gui=Instance.new("SurfaceGui")
		gui.Face=face or Enum.NormalId.Back
		gui.CanvasSize=Vector2.new(600,100)
		gui.Parent=p
		local t=Instance.new("TextLabel")
		t.Size=UDim2.fromScale(1,1)
		t.BackgroundTransparency=1
		t.TextColor3=WHITE
		t.Font=font or Enum.Font.GothamBlack
		t.TextScaled=true
		t.Text=words
		t.Parent=gui
		local stroke=Instance.new("UIStroke")
		stroke.Thickness=3
		stroke.Parent=t
	end
 local initials=Builder.initials(info.clubName)
 model:SetAttribute("GroundInitials",initials)
 model:SetAttribute("VenueName",info.venue or info.clubName)
 local function panelLettering(name,words,centerX,centerY,z,px,colour,back)
  local w=#words*4-1
  local dir=back and -1 or 1
  for i=1,#words do
   local glyph=font[words:sub(i,i)] or font.F
   for y=1,5 do
    local start
    for x=1,4 do
     if x<=3 and glyph:sub((y-1)*3+x,(y-1)*3+x)=="1" then start=start or x
     elseif start then
      local cx=(i-1)*4+(start+x-1)/2-(w+1)/2
      piece(name,centerX+dir*cx*px,centerY+(3-y)*px,z,(x-start)*px*.96,px*.96,.14,colour).CastShadow=false
      start=nil
     end
    end
   end
  end
 end
 -- Block crest from Badge.rects squares (info.crestSamples a side, 12 if not said). Only used
 -- where a SurfaceGui can't draw (a ViewportFrame: the 3D match view) or with no badge key.
 local function emblem(name,rects,x,y,z,size,back)
  if not rects then return end
  local dir=back and -1 or 1
  local n=info.crestSamples or 12
  local px=size/n
  for _,r in ipairs(rects) do
   local c=r[5]
   local col=C(math.floor(c/65536),math.floor(c/256)%256,c%256)
   local u,v,w,h=((r[1]+r[3])/2-n/2)*px,(n/2-(r[2]+r[4])/2)*px,(r[3]-r[1])*px,(r[4]-r[2])*px
   piece(name,x+dir*u,y+v,z,w,h,.12,col).CastShadow=false
  end
 end
 -- YOUR REAL BADGE in the world (branch crest-surfaces): a see-through carrier part with an
 -- empty SurfaceGui "BadgeGui" tagged with the badge key; each player's own game draws the
 -- same picture as the Club screen into it (StickerBook track -> BadgeDesigner.mount), so
 -- only the key replicates. Unlit (LightInfluence 0) so it reads day and night.
 -- face: the face the badge shows on.
 -- In a ViewportFrame (info.viewport) SurfaceGuis don't draw, so blocks instead; with no key
 -- at all the old block crest from info.crestRects is the fallback.
 local function badge(name,x,y,z,size,face,back)
  local key=not info.viewport and info.crest or nil
  if not key then return emblem(name,info.crestRects,x,y,z,size,back) end
  local p=piece(name,x,y,z,size,size,.05,navy)
  p.Transparency=1
  p.CastShadow=false
  local canvas=size>=8 and 280 or 160 -- about 25 / 50 pixels a stud: crisp, lettering shows
  local gui=Instance.new("SurfaceGui")
  gui.Name="BadgeGui"
  gui.Face=face
  gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
  gui.CanvasSize=Vector2.new(canvas,canvas)
  gui.LightInfluence=0
  gui.AlwaysOnTop=false
  gui.MaxDistance=300
  gui:SetAttribute("BadgeKey",key)
  gui:SetAttribute("BadgeSize",canvas)
  gui.Parent=p
  return p
 end
	-- Street edge, gate forecourt and turf apron
	block("Ground",V(180+2*growX,1,164+2*growZ),V(0,.5,0),C(100,160,83),Enum.Material.Grass)
	-- the blades go on see-through sheets that stop at the forecourt and the pavement: laid on the whole slab they showed through
	-- the road from a distance (a Texture is drawn a little nearer than it is, and the road is only a hair higher)
	if Builder.art("grass-long") then
		for _,s in ipairs({{0,-15,180+2*growX,134+2*growZ},{-71,59,38,14},{71,59,38,14}}) do
			local sheet=piece("GroundBlades",s[1],.985,s[2],s[3],.05,s[4],C(100,160,83),Enum.Material.SmoothPlastic)
			sheet.Transparency=1
			sheet.CastShadow=false
			Builder.turf(sheet,"grass-long",16)
		end
	end
	piece("Street",0,1,76,180+2*growX,.09,12,C(74,84,102),Enum.Material.Asphalt)
	if not straight then piece("Pavement",0,1,68,180+2*growX,.14,4,CONCRETE) end
	piece("Forecourt",0,1.02,59,104+2*growX,.12,14,C(196,186,170),Enum.Material.Pavement)
	-- (real grass in the pitch's own green: it was a flat bright strip behind the goals)
	Builder.turf(piece("Runoff",0,1.07,0,113+2*growX,.16,76+2*growZ,C(56,128,58),Enum.Material.Grass),"grass-short",12.5)
	if not straight then
		piece("EntrancePath",0,1.16,50,11,.1,32,C(182,130,108),Enum.Material.Cobblestone)
		for _,x in ipairs({-5.8,5.8}) do piece("PathEdge",x,1.2,50,.6,.14,32,STONE) end
		for x=-84,84,12 do piece("RoadPaint",x,1.07,76,6,.025,.3,WHITE) end
	end
	for _,x in ipairs({-81,-69,-54,54,69,81}) do
		for _,z in ipairs({63,-72}) do
			local h=5+(x+z+variant)%4
			local leaf=Enum.Material.SmoothPlastic
			rod("Trunk",x,3.4,z,1.3,5,"y",WOOD,Enum.Material.Wood)
			ball("Tree",x,4.6+h/2,z,6.6,C(62,142+(x%7)*4,68),leaf)
			ball("Tree",x+1.9,5.6+h/2,z+1.1,4.6,C(80,166,76),leaf)
			ball("Canopy",x-1.2,7+h/2,z-.6,4.8,C(108,190,88),leaf)
		end
	end
	for _,dir in ipairs({-1,1}) do
		-- Access lane through the south stand is always clear.
		for _,endZ in ipairs({-1,1}) do
			piece("CornerPole",dir*50,3.6,endZ*32,.15,4.5,.15,WHITE)
			piece("CornerFlag",dir*51,5.25,endZ*32,2,1.15,.12,club)
			piece("CornerFlagStripe",dir*51,5.0,endZ*32,2,.3,.14,trim)
		end
		-- Dugouts face the field.
		local x=dir*22
		if GroundArt then
			-- GPT's dugouts grow with the ground: bench, covered bench, club dugout
			local kind=s>=3 and "Club Dugout" or s==2 and "Covered Bench" or "Touchline Bench"
			local holder=Instance.new("Model")
			holder.Name="Dugout"
			holder.Parent=model
			GroundArt.place(GroundArt.DUGOUTS[kind],holder,CFrame.new(origin+V(x,1.2,35.4+growZ)),club,trim)
		else
			piece("Bench",x,2,35,12,.65,1.5,club)
			piece("BenchBack",x,3.4,36,12,4.5,.3,steel)
			piece("Visor",x,5.8,34.9,12.6,.38,3.1,trim)
			for _,edge in ipairs({-5.8,5.8}) do piece("EndPanel",x+edge,3.5,35,.3,4.4,2.6,navy) end
		end
	end
	-- Arriving coach. The client offsets these pieces along the street.
	if not straight and info.matchAway and Streets and Streets.coach then
		local colours={Away=rgb(info.matchAway),AwayTrim=info.matchAwayTrim and rgb(info.matchAwayTrim) or WHITE}
		for _,p in ipairs(Streets.coach("Arrival").parts) do
			local size,at=p[2],p[3]
			local q=piece("Coach",38+at[1],1+at[2],77+at[3],size[1],size[2],size[3],colours[p[1]:match("_(%a+)$")] or rgb(p[4]))
			if #at>=12 then q.CFrame=q.CFrame*CFrame.new(0,0,0,at[4],at[5],at[6],at[7],at[8],at[9],at[10],at[11],at[12]) end
			if p.shape then q.Shape=Enum.PartType[p.shape] end
			if p.flat then q.CastShadow=false end
		end
	elseif not straight and info.matchAway then
		local paint=rgb(info.matchAway)
		piece("Coach",38,4.7,77,22,5.8,6,paint)
		piece("Coach",38,7.7,77,22,.45,6,WHITE)
		for i=-1,1,2 do
			for j=0,5 do piece("Coach",29+j*3.55,5.8,77+i*3,3,2.35,.15,navy) end
			piece("Coach",38,3.6,77+i*3,22,.5,.2,WHITE)
			for _,x in ipairs({31,45}) do
				rod("Coach",x,2.35,77+3*i,2.8,.7,"z",IRON)
				rod("Coach",x,2.35,77+3.1*i,1.3,.7,"z",CONCRETE)
			end
			ball("Coach",27,3.3,77+i*2.1,.8,C(255,244,200))
		end
		piece("Coach",27,5.6,77,.2,2.5,5.5,navy)
	end
	-- THE GATEHOUSE: two brick towers with stone bands and club-coloured roofs, an arch between them with the
	-- ground's name, and iron gates standing open. The club sign hangs under the arch (further down).
	if not straight then
		local iron=Enum.Material.Metal
		for _,dir in ipairs({-1,1}) do
			local x=dir*9.1
			piece("GateFoot",x,1.8,60.6,3.4,1.6,3.4,STONE,Enum.Material.Limestone)
			piece("GatePier",x,7.2,60.6,2.9,9.4,2.9,BRICK,brickwork)
			for _,y in ipairs({5.2,8.6}) do piece("GateBand",x,y,60.6,3.05,.4,3.05,STONE) end
			piece("GateBand",x,12.1,60.6,3.5,.6,3.5,STONE)
			for i=0,2 do piece("GateRoof",x,12.75+i*.65,60.6,3.3-i*1,.66,3.3-i*1,club) end
			ball("GateCap",x,15.1,60.6,.9,trim)
			-- a lantern on the street side
			piece("Lantern",x,7,62.4,.9,1.3,.8,C(255,226,150),neon)
			for _,y in ipairs({6.25,7.75}) do piece("LanternCap",x,y,62.4,1.15,.22,1.05,IRON) end
			-- a club banner down the tower
			piece("GateBanner",x,10.35,62.12,2,3.1,.12,club)
			piece("GateBanner",x,10.35,62.2,.6,3.1,.08,trim)
			-- the gate itself, a big iron leaf standing half open (Mark, 24 Dec: "They don't look like gates"): it climbs to its hinge,
			-- with a solid panel in club colours at the bottom, gold spikes and a round boss in the middle
			local hx,hz,ex,ez=dir*7.4,60.6,dir*3.35,55
			local function on(k) return hx+(ex-hx)*k,hz+(ez-hz)*k end -- k: 0 = hinge, 1 = the free end
			local function top(k) return 7+3*(1-k)*(1-k) end
			local function rail(name,k1,y1,k2,y2,w,h,color,material)
				local x1,z1=on(k1) local x2,z2=on(k2)
				return bar(name,V(x1,y1,z1),V(x2,y2,z2),w,h,color,material)
			end
			rod("GateBar",hx,5.8,hz,.55,9.6,"y",IRON,iron)
			ball("GateTip",hx,10.8,hz,.9,gold)
			rod("GateBar",ex,4.2,ez,.42,6.2,"y",IRON,iron)
			rail("GateRail",0,1.5,1,1.5,.34,.34,IRON,iron)
			rail("GateRail",0,4.2,1,4.2,.34,.34,IRON,iron)
			rail("GatePanel",.02,2.85,.98,2.85,.16,2.4,club)
			rail("GatePanel",.02,2.85,.98,2.85,.24,.5,trim)
			for i=0,4 do rail("GateRail",i/5,top(i/5),(i+1)/5,top((i+1)/5),.34,.34,IRON,iron) end
			for i=1,7 do
				local k=i/8
				local gx,gz=on(k)
				rod("GateBar",gx,(4.2+top(k)+.7)/2,gz,.26,top(k)-3.5,"y",IRON,iron)
				if not info.lite then ball("GateTip",gx,top(k)+.85,gz,.5,gold) end
			end
			for _,b in ipairs({{.17,.4,trim},{.13,.56,navy}}) do rail("GateRoundel",.5-b[1],6,.5+b[1],6,b[2],b[1]*2*6.9,b[3]).Shape=Enum.PartType.Cylinder end
			rail("GateLatch",.95,4.9,1.02,4.9,.6,.8,gold)
			-- a tub of flowers in club colours
			local tx,tz=dir*6.1,63.6
			rod("FlowerTub",tx,1.75,tz,2.1,1.4,"y",C(126,84,54),Enum.Material.Wood)
			ball("FlowerLeaves",tx,2.6,tz,1.9,C(66,146,70),Enum.Material.Grass)
			for i=0,5 do
				local a=i/6*2*math.pi
				ball("Flower",tx+math.cos(a)*.68,3.05+(i%2)*.25,tz+math.sin(a)*.68,.6,i%3==0 and WHITE or i%3==1 and trim or club)
			end
		end
		-- the arch, from tower to tower: a slim curved band with the ground's name along it, a letter at a time, and the
		-- badge on top (Mark, 24 Dec: the flat name board was "big and crap looking"). Under it you see the ground.
		local R,half,middle=12.2,math.rad(41),3.19
		local function onArch(a,r) return math.sin(a)*(R+(r or 0)),middle+math.cos(a)*(R+(r or 0)) end
		local n=info.lite and 8 or 14
		for i=1,n do
			local a,b=half*(2*(i-1)/n-1)-.006,half*(2*i/n-1)+.006 -- (they overlap a hair: no slits)
			for _,k in ipairs({{"Arch",0,.6,1.55,navy},{"ArchTrim",.86,.8,.2,trim},{"ArchTrim",-.86,.8,.2,trim}}) do
				local x1,y1=onArch(a,k[2]) local x2,y2=onArch(b,k[2])
				bar(k[1],V(x1,y1,60.6),V(x2,y2,60.6),k[3],k[4],k[5])
			end
		end
		if info.venue and not info.viewport then
			local letters={}
			for _,c in utf8.codes(string.upper(info.venue)) do letters[#letters+1]=utf8.char(c) end
			local gap=math.min(1.12/R,half*1.8/math.max(1,#letters)) -- a long name closes up
			for i,c in ipairs(letters) do
				if c~=" " then
					local a=(i-(#letters+1)/2)*gap
					local x,y=onArch(a)
					local p=piece("GroundName",x,y,60.96,1.5,1.5,.06,navy)
					p.Transparency=1
					p.CastShadow=false
					p.CFrame=p.CFrame*CFrame.Angles(0,0,-a)
					local gui=Instance.new("SurfaceGui")
					gui.Face=Enum.NormalId.Back
					gui.CanvasSize=Vector2.new(100,100)
					gui.MaxDistance=250
					gui.Parent=p
					local t=Instance.new("TextLabel")
					t.Size=UDim2.fromScale(1,1)
					t.BackgroundTransparency=1
					t.TextColor3=WHITE
					t.Font=Enum.Font.GothamBold
					t.TextSize=math.min(74,74*gap*R/1.12+8)
					t.Text=c
					t.Parent=gui
				end
			end
		end
		rod("GateDisc",0,18.2,60.6,4.9,.5,"z",trim)
		rod("GateDisc",0,18.2,60.6,4.5,.66,"z",navy)
		if info.crest and not info.viewport then badge("GateCrest",0,18.2,61,4.4,Enum.NormalId.Back) end
		-- the wall along the front of the ground: low brick at first, railings on top once there are stands
		for _,dir in ipairs({-1,1}) do
			local z,tall=53.7,s>=2 and 2.6 or 1.9
			piece("WallReturn",dir*10,1+tall/2,56.4,.8,tall,5.4,BRICK,brickwork)
			piece("FrontWall",dir*47,1+tall/2,z,74,tall,.8,BRICK,brickwork)
			piece("WallCoping",dir*47,1.12+tall,z,74.3,.28,1.15,STONE)
			for i=0,6 do
				local x=dir*(10+i*12.2)
				piece("WallPier",x,1+(tall+.8)/2,z,1.5,tall+.8,1.5,BRICK,brickwork)
				piece("WallCap",x,1.95+tall,z,1.9,.35,1.9,STONE)
				if s>=2 then ball("WallBall",x,2.6+tall,z,1.05,i%2==0 and club or trim) end
			end
			if s>=2 then
				piece("WallRail",dir*47,3.1+tall,z,73,.18,.18,IRON,iron)
				if not info.lite and not info.viewport then
					for i=0,35 do if i%6~=0 then rod("WallBar",dir*(10+i*2.033),2.1+tall,z,.16,2.1,"y",IRON,iron) end end
				end
			end
			-- street lamps
			for _,x in ipairs({dir>0 and 31 or 26.5,50}) do
				rod("LampPost",dir*x,4.6,66.6,.34,7.2,"y",IRON,iron)
				piece("LampFoot",dir*x,1.4,66.6,.9,.7,.9,IRON)
				ball("LampGlobe",dir*x,8.7,66.6,1.35,C(255,236,186),neon)
				piece("LampHat",dir*x,9.4,66.6,1,.2,1,IRON)
			end
		end
	end
	-- An independent five-a-side practice pitch behind the main stand.
	if not straight and s>=2 then
		piece("Training",0,1.13,-66,44,.22,22,C(54,148,100))
		for _,i in ipairs({-1,1}) do
			piece("PracticeLine",0,1.27,-66+i*10,42,.05,.25,WHITE)
			piece("PracticeLine",i*21,1.27,-66,.25,.05,20,WHITE)
			piece("PracticeBar",i*21,4.3,-66,.3,.3,6,WHITE)
			for _,j in ipairs({-3,3}) do piece("PracticePost",i*21,2.75,-66+j,.25,3.1,.25,WHITE) end
		end
		piece("PracticeLine",0,1.27,-66,.25,.05,20,WHITE)
		for i=-2,2 do piece("Cone",i*4,1.8,-68+i%2*4,.8,1.15,.8,C(255,103,13)) end
	end

	-- pitch with mown stripes. 4-6 are the shop's Pitch Patterns: a fine grid of squares
	-- coloured by a pattern (diagonal bands, rings out from the centre spot, diamonds).
	pushing=false
	L,W=L+2*growX,W+2*growZ
	local stripes = growX>0 and 20 or 10
	local strips=info.pitch==2 and (growX>0 and 13 or 8) or 1
	local fancy=({[4]=function(x,z) return math.floor((x+z)/9)%2 end,
		[5]=function(x,z) return math.floor(math.sqrt(x*x+z*z)/7)%2 end,
		[6]=function(x,z) return math.floor((math.abs(x)+math.abs(z))/8)%2 end})[info.pitch]
	if fancy then stripes=0 end
	if fancy then
		local nx,nz=24,16
		for i=1,nx do
			for j=1,nz do
				local x,z=(i-.5)*L/nx-L/2,(j-.5)*W/nz-W/2
				block("Pitch",V(L/nx,.4,W/nz),V(x,1.2,z),fancy(x*100/L,z*64/W)==1 and C(98,186,86) or C(44,118,50),Enum.Material.Grass)
			end
		end
	end
	for i = 1, stripes do
		local x = -L / 2 + (i - 0.5) * L / stripes
		for j=1,strips do
			local z=(j-.5)*W/strips-W/2
			local cross=info.pitch==3
			local size=cross and V(L,.4,W/stripes) or V(L/stripes,.4,W/strips)
			-- soft wide stripes with a grain: each one is laid in patches a shade apart (looks only, so not on squares or bands)
			local at,colour=cross and V(0,1.2,(i-.5)*W/stripes-W/2) or V(x,1.2,z),(i+j)%2==1 and GRASS_A or GRASS_B
			local grain=strips==1 and (info.lite and 3 or 6) or 1
			for g=1,grain do
				local off=((g-.5)/grain-.5)
				local shade=grain==1 and 0 or ((i*7+g*5)%5-2)*1.3
				local tone=C(colour[1]+shade,colour[2]+shade,colour[3]+shade)
				if cross then block("Pitch",V(size.X/grain,size.Y,size.Z),at+V(off*size.X,0,0),tone,Enum.Material.Grass)
				else block("Pitch",V(size.X,size.Y,size.Z/grain),at+V(0,0,off*size.Z),tone,Enum.Material.Grass) end
			end
		end
	end

	-- the blades: one see-through sheet over the whole pitch, whatever the pattern (one more thing to draw, not one for every patch).
	-- Above the grass (1.4), under the lines (1.5) and the players' shadows
	if Builder.art("grass-short") then
		local sheet=piece("GrassBlades",0,1.41,0,L,.05,W,C(70,160,70),Enum.Material.SmoothPlastic)
		sheet.Transparency=1
		sheet.CastShadow=false
		Builder.turf(sheet,"grass-short",12.5)
	end

	-- white lines
	local function line(size, offset)
		return block("Line", size, offset + Vector3.new(0, 1.45, 0), WHITE)
	end
	local T=.36 -- thin, crisp lines (they were .6)
	line(Vector3.new(L, 0.1, T), Vector3.new(0, 0, -W / 2))
	line(Vector3.new(L, 0.1, T), Vector3.new(0, 0, W / 2))
	line(Vector3.new(T, 0.1, W), Vector3.new(-L / 2, 0, 0))
	line(Vector3.new(T, 0.1, W), Vector3.new(L / 2, 0, 0))
	line(Vector3.new(T, 0.1, W), Vector3.new(0, 0, 0))
	-- part of a ring: n pieces from angle a to b (0 = towards +z)
	local function arc(x,z,radius,a,b,n)
		for i=1,n do
			local at=a+(b-a)*(i-.5)/n
			local segment=line(Vector3.new(2*radius*math.sin((b-a)/n/2)+T*.4,.105,T),Vector3.new(x+math.sin(at)*radius,0,z+math.cos(at)*radius))
			segment.CFrame=segment.CFrame*CFrame.Angles(0,at,0)
		end
	end
	local ring,boxD,boxW=growX>0 and 22 or 9,growX>0 and 28 or 16,growX>0 and 74 or 30
	-- (the box and spot are as big as the penalty and free kick views allow: MatchDay's PEN and FREE go with them)
	local spotAt,dRing=growX>0 and 18.6 or 11,growX>0 and 16 or 9
	arc(0,0,ring,0,2*math.pi,growX>0 and 32 or 24) -- centre circle
	for _, side in ipairs({ -1, 1 }) do -- penalty boxes
		line(Vector3.new(T, 0.1, boxW), Vector3.new(side * (L / 2 - boxD), 0, 0))
		line(Vector3.new(boxD, 0.1, T), Vector3.new(side * (L / 2 - boxD / 2), 0, -boxW / 2))
		line(Vector3.new(boxD, 0.1, T), Vector3.new(side * (L / 2 - boxD / 2), 0, boxW / 2))
		-- the D: a ring round the penalty spot, only the part outside the box
		local half=math.acos((boxD-spotAt)/dRing)
		arc(side*(L/2-spotAt),0,dRing,-side*math.pi/2-half,-side*math.pi/2+half,growX>0 and 14 or 7)
		-- corner arcs
		for _,z in ipairs({-1,1}) do
			local mid=math.atan2(-side,-z)
			arc(side*L/2,z*W/2,2.2,mid-math.pi/4,mid+math.pi/4,3)
		end
	end

	-- GOALS (Mark, 25 Dec: "make sure the net size is doubled as well", "round off the goalpost", "sort out the net so that
	-- they'll look like squares"): round posts and bar, and a net of square holes. half, high, deep = the goal's size; hole =
	-- how far apart the strings are, the same across, up and back.
	do
		local half,high,deep=Builder.goal(growX>0)
		local hole=high/(growX>0 and 6 or 4)
		local across,up,back=math.floor(2*half/hole+.5),math.floor(high/hole+.5),math.floor(deep/hole+.5)
		local floorY,topY,cord=1.4,1.4+high,.06
		for _,side in ipairs({-1,1}) do
			local x=side*(L/2+.4)
			for _,z in ipairs({-half,half}) do
				rod("GoalPost",x,floorY+high/2,z,.55,high,"y",WHITE).CanCollide=true
				ball("GoalCorner",x,topY,z,.55,WHITE)
			end
			rod("Crossbar",x,topY,0,.55,2*half,"z",WHITE).CanCollide=true
			local rear,mid=x+side*deep,x+side*deep/2
			for i=0,across do
				piece("Mesh",rear,floorY+high/2,-half+i*hole,cord,high,cord,WHITE) -- up the back
				piece("Mesh",mid,topY,-half+i*hole,deep,cord,cord,WHITE) -- over the roof
			end
			for j=0,up do
				piece("Mesh",rear,floorY+j*hole,0,cord,cord,2*half,WHITE) -- across the back
				if j<up then for _,z in ipairs({-half,half}) do piece("Mesh",mid,floorY+j*hole,z,deep,cord,cord,WHITE) end end -- along the sides
			end
			for k=1,back-1 do
				piece("Mesh",x+side*k*hole,topY,0,cord,cord,2*half,WHITE)
				for _,z in ipairs({-half,half}) do piece("Mesh",x+side*k*hole,floorY+high/2,z,cord,high,cord,WHITE) end
			end
			piece("PenaltySpot",side*(L/2-spotAt),1.47,0,.8,.09,.8,WHITE)
			local sixD,sixW=growX>0 and 10 or 6,growX>0 and 18 or 9
			piece("SixYard",side*(L/2-sixD),1.46,0,.36,.08,2*sixW,WHITE)
			for _,z in ipairs({-sixW,sixW}) do piece("SixYard",side*(L/2-sixD/2),1.46,z,sixD,.08,.36,WHITE) end
		end
	end
	-- (no badge on the pitch: Mark, 24 Dec, "That's American football". Just the centre spot.)
	piece("CentreSpot",0,1.47,0,.8,.09,.8,WHITE)
	L,W=Builder.PITCH_LENGTH,Builder.PITCH_WIDTH -- (off the pitch again: moved out as it is built)
	local seats,capacity={},0
	local function terrace(side,ends,mid,len,rows,covered)
		local base=ends and 57+growX or 38+growZ
		local bays=bayCount(len) -- (counted before it grows: this many make the ground's capacity)
		capacity+=rows*bays*4
		local shown=bays -- (a grown stand shows more, so it looks as full as it did on the 134 x 86 pitch, when it grew by 1.34. Looks only)
		if growX+growZ>0 then
			local k=ends and 1+growZ/32 or 1+growX/50
			mid,len=mid*k,len*k
			local more=k/1.34
			if info.lite then more=(more+1)/2 end -- (a phone gets half of the extra people, and no seat backs: less to draw every frame)
			shown=math.max(bays,math.floor(bays*more+.5))
		end
		local function slab(name,u,y,r,w,h,d,color,material)
			local a,b=mid+u,side*(base+r)
			return piece(name,ends and b or a,y,ends and a or b,ends and d or w,h,ends and w or d,color,material)
		end
		local depth=rows*2.8
		local top=rows*1.65+8
		for row=1,rows do
			local y=1+row*1.65
			local r=(row-.5)*2.8
			local terraceBlock=slab("Terrace",0,1+(y-1)/2,r,len,y-1,2.8,s==0 and WOOD or steel)
			terraceBlock.CanCollide=true
			terraceBlock.CanQuery=true
			for j=1,shown do
				local u=(j-.5)*len/shown-len/2
				local accent=(row+j+variant)%3==0 or (row==rows and j%2==0)
				local color=s==0 and WOOD or (accent and trim or info.seats and rgb(info.seats) or club)
				local bench=slab("Seat",u,y+.25,r,len/shown-1.6,.5,1.85,color)
				local rest=not (shown>bays and info.lite) and slab("SeatBack",u,y+.9,r+1,len/shown-1.6,1.45,.28,color)
				if shown>bays then bench.CastShadow=false if rest then rest.CastShadow=false end end
				-- Seat order is stable. A better side keeps its supporters and adds more.
				for slot=1,4 do
					local x=u+(slot-2.5)*(len/shown-2)/4
					local id=#seats+1+(shown>bays and row*9 or 0) -- (shifted a bit each row, or the longer rows leave whole columns empty)
					local at=(j-1)*4+slot
					local extra=math.floor(at*bays/shown)==math.floor((at-1)*bays/shown) -- (one of the added ones: the light Far look, blocks behind the front two rows and on a phone, and he sits still)
					local skin=({C(147,86,52),C(240,176,113),C(97,55,36),C(211,139,88)})[1+(id+variant)%4]
					local shirt=({club,trim,club,info.seats and rgb(info.seats) or club,WHITE})[1+(id+variant)%5]
					local visitors=not ends and side<0 and (j-.5)/shown>(bays-1)/bays -- (the same end of the stand as before)
					if visitors then shirt=info.matchAway and rgb(info.matchAway) or C(233,80,48) end
					local function sit()
						local cheer=not extra and id%5==0
						if FanArt then
							-- Near (full pose) on the front two rows of the side stands, the light
							-- Far look everywhere else. Cheering poses are kept to one fan in five.
							-- The players' rounded shapes, but a phone's match view only has them on the front three rows (24 Dec: a
							-- full ground of round fans is about nine times the triangles; the parts are the same)
							local art=RoundFans and (not info.lite or row<=3) and (not extra or row<=2 and not info.lite) and RoundFans or FanArt
							-- info.lite (phones' 3D match view): the light Far look everywhere, ~3 parts a fan, not 15-21
							local set=(not ends and row<=2 and not info.lite and not extra) and art.NEAR or art.FAR
							local flag=visitors and slot==2 and j==shown
							local pick=flag and 6 or cheer and (id%2==0 and 3 or 6) or ({1,2,4,5,7,8})[1+(id*7+variant)%6]
							cheer=cheer or flag
							local primary,second=club,trim
							if visitors then primary,second=shirt,info.matchAwayTrim and rgb(info.matchAwayTrim) or WHITE
							elseif (id+variant)%4==3 then primary,second=trim,club end
							local hair=({C(39,27,28),C(92,58,34),C(176,110,52),C(222,190,120)})[1+(id*3)%4]
							-- face the pitch: side stands look along Z, end stands along X
							local yaw=ends and (side>0 and math.pi/2 or -math.pi/2) or (side<0 and math.pi or 0)
							local a,b=mid+x,side*(base+r)
							local seat=CFrame.new(origin+V(ends and b or a,y+.5,ends and a or b))*CFrame.Angles(0,yaw,0)
							local parts={}
							for _,d in ipairs(set[pick].parts) do
								if d.face and info.viewport then continue end -- (his eyes: too small to see in the match view)
								local role=d[1]
								local p=Instance.new("Part")
								p.Name=cheer and "Cheer"..role or "Supporter"
								p.Anchored=true
								p.CanCollide=false
								p.CanTouch=false
								p.CanQuery=false
								p.CastShadow=false
								p.Material=Enum.Material.SmoothPlastic
								p.TopSurface=Enum.SurfaceType.Smooth
								p.BottomSurface=Enum.SurfaceType.Smooth
								p.Size=V(d[2][1],d[2][2],d[2][3])
								if d.look and not (info.lite and d.look=="torso") then
									Looks.dressAs(p,d.look,d.mesh,true)
									-- (a phone turns these back into blocks: StickerBook's ground watcher; his eyes stay)
									if row>2 and not d.face and d.look~="ball" then p:SetAttribute("BackRow",true) end
								end
								-- dot faces (Mark's play test 21 Dec: "just stick a couple of dots on their face"): the near
								-- fans' wee eye cubes were 0.095 and navy, too small to see, so bigger and black; the far
								-- fans (3 parts) get a face picture on the front of the head (a Decal, no extra parts)
								local eye=role=="Fixed" and d[2][1]<.1 and d[2][2]<.1 and d[3][2]>2.5
								if eye then p.Size=V(.17,.17,.04) end
								if role=="Skin" and d[2][1]>1 and set==FanArt.FAR and not info.viewport then -- (too small to see in the match view)
									local face=Instance.new("Decal")
									face.Name="FanFace"
									face.Texture="rbxasset://textures/face.png"
									face.Face=Enum.NormalId.Front
									face.Parent=p
								end
								-- the flag (pole, cloth and stripe) is lifted clear of the head so it shows
								local flagBit=set[pick].name=="Flag Waver" and (((role=="KitPrimary" or role=="KitTrim") and d[2][3]<.1) or (role=="Fixed" and d[2][1]<.1 and d[2][2]>2))
								p.CFrame=seat*CFrame.new(d[3][1],d[3][2]+(flagBit and .75 or 0),d[3][3])
								p.Color=role=="KitPrimary" and primary or role=="KitTrim" and second
									or role=="Skin" and skin or role=="Hair" and hair or C(d[4][1],d[4][2],d[4][3])
								if eye then p.Color=C(12,12,16) end
								p:SetAttribute("Visitors",visitors)
								-- the cloth carries the club's own flag: the opponent's for the away bay, a league club's at its ground
								local clubFlag=visitors and awayFlag or (not visitors and homeFlag)
								if clubFlag and role=="KitPrimary" and d[2][3]<.1 then
									decal(p,clubFlag,Enum.NormalId.Front)
									decal(p,clubFlag,Enum.NormalId.Back)
								end
								p:SetAttribute("Seat",seat.Position) -- a cheering fan bobs as one, timed by his seat
								-- a home flag carries the club badge (the thin KitPrimary piece is the cloth)
								if role=="KitPrimary" and d[2][3]<.1 and not visitors and info.crestRects then
									-- both sides of the cloth (each face reads the right way round from its side)
									for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
										local gui=Instance.new("SurfaceGui")
										gui.Name="FlagCrest"
										gui.Face=face
										gui.CanvasSize=Vector2.new(134,77)
										gui.LightInfluence=1
										gui.MaxDistance=200
										for _,r in ipairs(info.crestRects) do
											local n=r[5]
											local f=Instance.new("Frame")
											f.BorderSizePixel=0
											f.BackgroundColor3=C(math.floor(n/65536),math.floor(n/256)%256,n%256)
											local k=52.8/(info.crestSamples or 12)
											f.Position=UDim2.fromOffset(41+r[1]*k,2+r[2]*k) -- above the stripe
											f.Size=UDim2.fromOffset((r[3]-r[1])*k,(r[4]-r[2])*k)
											f.Parent=gui
										end
										gui.Parent=p
									end
								end
								p.Parent=model
								parts[#parts+1]=p
							end
							return parts
						end
						local body=slab(cheer and "CheerShirt" or "Supporter",x,y+1.44,r,1.75,1.85,1.16,shirt)
						local head=slab(cheer and "CheerHead" or "Fan",x,y+2.94,r,1.27,1.27,1.27,skin)
						body.CastShadow=false
						head.CastShadow=false
						local cap=slab(cheer and "CheerCap" or "Cap",x,y+3.61,r,1.36,.28,1.45,id%3==0 and trim or navy)
						cap.CastShadow=false
						local parts={body,head,cap}
						if cheer then
							parts[4]=slab("Scarf",x,y+3.98,r,2.6,.38,.24,visitors and shirt or club)
						end
						if visitors and slot==2 then
							parts[#parts+1]=slab("AwayFlag",x,y+4.6,r,2.3,1.5,.14,shirt)
							decal(parts[#parts],awayFlag,Enum.NormalId.Front)
							decal(parts[#parts],awayFlag,Enum.NormalId.Back)
						end
						for _,obj in ipairs(parts) do obj:SetAttribute("Visitors",visitors) end
						return parts
					end
					seats[#seats+1]={rank=(id*137+variant*19)%997,sit=sit}
				end
			end
		end
		-- Stand banners hung over the front: the away club's in front of the away bay (main stand, last bay),
		-- a league club's own in the middle of the far stand at its ground.
		if gear and not ends then
			local id,u=nil,0
			if side<0 then id=info.awayClub and gear.BANNERS[info.awayClub] u=(bays-.5)*len/bays-len/2
			else id=not info.crestRects and info.clubName and gear.BANNERS[info.clubName] end
			if id then
				local w=math.min(len/bays-1.6,6.4)
				local b=slab("StandBanner",u,3.85+w*48/256,-.2,w,w*96/256,.1,navy) -- bottom just above the pitchside boards
				decal(b,id,side<0 and Enum.NormalId.Back or Enum.NormalId.Front)
			end
		end
		-- a final at League Arch: the lion held up over the crowd behind one goal (GPT's 2:1 mosaic)
		if ends and side>0 and info.clubName=="LEAGUE ARCH" then
			local lion=Builder.art("lion-tifo")
			if lion then
				local w=math.min(len*.62,34)
				decal(slab("LionTifo",0,5+w/4,depth*.35,w,w/2,.2,navy),lion,Enum.NormalId.Left)
			end
		end
  -- The central name band sits on the main stand's first row of seat backs.
  -- Physical letters are visible from the match camera as well as from the pitch.
  if not ends and side<0 then
   local z=side*(base+2.20)+.25
   local size=s==0 and .42 or .55
   piece("SeatNameBand",0,3.48,z,13.8,3.15,.46,navy)
   panelLettering("SeatInitial",initials,0,3.48,z+.295,size,WHITE)
   if s>=1 then
    piece("StandCrestPlate",-10,3.55,z,4.0,3.5,.46,navy)
    badge("StandCrest",-10,3.55,z+.27,3.12,Enum.NormalId.Back) -- Back = +Z, towards the pitch
    piece("StandCrestPlate",10,3.55,z,4.0,3.5,.46,navy)
    badge("StandCrest",10,3.55,z+.27,3.12,Enum.NormalId.Back)
   end
  end
		-- finished off: smooth sloping ends and a proper wall behind (brick below, club cladding above)
		if s>=1 then
			local yaw=ends and side*math.pi/2 or (side>0 and 0 or math.pi)
			for _,i in ipairs({-1,1}) do
				local a,b=mid+i*(len/2+.3),side*(base+depth/2)
				wedge("StandEnd",ends and b or a,1+rows*1.65/2+.3,ends and a or b,.6,rows*1.65+.6,depth,yaw,C(176,172,164))
			end
			local back=depth+((s>=3 and not ends and side<0) and 2.7 or .3)
			local wall=covered and top-1 or rows*1.65+3
			local low=math.min(5,wall*.5)
			slab("BackWall",0,1+low/2,back,len+1.2,low,.6,BRICK,brickwork)
			if not straight then slab("BackBand",0,1.15+low,back,len+1.4,.4,.8,STONE) end
			slab("BackClad",0,1+(low+wall)/2,back,len+1.2,wall-low,.5,club)
			if not straight and wall-low>4 then -- a row of windows, and a stripe in the second colour
				slab("BackStripe",0,wall-.6,back+.1,len+1.3,.7,.6,WHITE)
				local n=math.max(2,math.floor(len/6))
				for i=1,n do
					local u=(i-.5)*len/n-len/2
					slab("WindowFrame",u,1+low+(wall-low)*.45,back+.1,3.1,2.5,.6,WHITE)
					slab("Window",u,1+low+(wall-low)*.45,back+.16,2.6,2,.6,C(120,196,220),Enum.Material.Glass)
				end
			end
			for i=0,bays do slab("BackRib",(i/bays-.5)*(len+.6),1+wall/2,back+.15,.7,wall,.7,trim) end
		end
		if s>=3 and not ends and side<0 then
			slab("Suites",0,top-2.9,depth+1,len*.82,5,3,navy)
			for j=-3,3 do slab("SuiteGlass",j*10*len/94,top-2.9,depth-.56,9*math.max(1,len/94),3,.15,C(109,206,223)) end
		end
		if covered then
			for _,i in ipairs({-1,1}) do
				slab("Pillar",i*(len/2-1),top/2,depth-.4,.75,top,.75,navy)
			end
			local reach=depth*(.62+.1*(variant%3))
			-- masts behind the stand with ties down to the front of the roof
			if s>=3 then
				for _,i in ipairs(len>70 and {-1,-.34,.34,1} or {-1,1}) do
					local u=i*(len/2-3)
					local function at(y,r)
						local a,b=mid+u,side*(base+r)
						return V(ends and b or a,y,ends and a or b)
					end
					local behind=depth+(ends and .9 or side<0 and 3.2 or .9)
					bar("Mast",at(1,behind),at(top+7,behind),.7,.7,WHITE,Enum.Material.Metal)
					bar("MastTie",at(top+6.6,behind),at(top+.9,depth-reach),.24,.24,WHITE,Enum.Material.Metal)
					bar("MastTie",at(top+6.6,behind),at(top+.9,depth-reach*.45),.24,.24,WHITE,Enum.Material.Metal)
				end
			end
			local count=math.ceil(len/13)
			for i=1,count do
				local lift=variant%4==0 and 0 or ((i+variant)%3)*.45
				local y=top+lift
				local u=(i-.5)*len/count-len/2
				slab("Roof",u,y,depth-reach/2,len/count,.92,reach+2,i%3==0 and club or WHITE)
				slab("Rib",u,y+.54,depth-reach/2,.4,.18,reach+2,steel)
				slab("Eave",u,y-.35,depth-reach-1,len/count,1,.35,trim,s==4 and neon or nil)
				-- your own ground: GPT's cloth in your club colour, hung from the front of the roof like bunting (grey cloth, tinted)
				local cloth=not ends and info.crestRects and Builder.art(variant%2==0 and "drape-scallop" or "drape-stripe")
				if cloth then
					local w=len/count
					local b=slab("StandDrape",u,y-.8-w*.1,depth-reach-1,w,w*.2,.1,club)
					b.Transparency=1
					decal(b,cloth,side<0 and Enum.NormalId.Back or Enum.NormalId.Front).Color3=club:Lerp(WHITE,.25)
				end
			end
		end
	end
 for _,stand in ipairs(standLayout(s)) do terrace(table.unpack(stand)) end
 pushing=true
 for _,i in ipairs({-1,1}) do
		if s<3 then
			for y=2,3 do piece("Fence",i*58,y,0,.45,.38,64+2*growZ,WOOD) end
			pushing=false -- (these work out their own places on the bigger match pitch; pushed as well, they went out twice)
			for z=-32,32,8 do piece("FencePost",i*(58+growX),2.35,z*(1+growZ/32),.6,2.7,.6,WOOD) end
			pushing=true
		end
		pushing=false
		for j=1,3 do
			-- the two middle boards carry the club's own name in its colours
			local ad=piece(j==1 and "ClubBoard" or "Board",i*(j*15-7.5)*(1+growX/50),2.38,-35-growZ,14.8*(1+growX/50),2.5,.45,j==1 and club or navy) -- ClubBoard keeps its colours in the match
			-- the other four boards: every sponsor in turn (GPT's 8 made-up sponsors as Decals on a 4:1 panel, so
			-- they show in the 3D match view too, then WorldArt's 4), a different four at each ground
			local boards=gear and gear.BOARDS
			local k=((i<0 and 0 or 2)+j-2+variant*4)%((boards and #boards or 8)+4)+1
			if j>1 and boards and k<=#boards then
				for _,off in ipairs(growX>0 and {-12,0,12} or {0}) do -- (the match's boards are long: the picture three times, not stretched)
					local panel=piece("SponsorPanel",i*(j*15-7.5)*(1+growX/50)+off,2.38,-35-growZ+.255,10,2.5,.06,navy)
					decal(panel,boards[k],Enum.NormalId.Back)
				end
			elseif j>1 and WorldArt then
				WorldArt.adBoard(ad,k-(boards and #boards or 0))
			else
				lettering(ad,j==1 and string.upper(info.clubName or "FCG LEAGUE") or ({"","FCG LEAGUE","CHIP SHOT"})[j])
			end
		end
		pushing=true
		for j=1,2+s do
			local x=i*(8+j*6)
			local z=s>=4 and -56.5 or -55 -- (the biggest stand's back wall is at -55: they were inside it)
			piece("BannerPole",x,6,z,.2,10,.2,steel)
			piece("Pennant",x+1.65,10,z,3.3,2.2,.14,j%2==0 and trim or club)
   if j<=2 then piece("PennantStripe",x+1.65,9.7,z+(s>=4 and -.09 or .09),3.3,.45,.12,j%2==0 and club or trim) end
		end
	end

	-- floodlights
	local lights = levels.lights or 0
	local corners = {}
	if lights >= 1 then
		corners = { Vector3.new(-L / 2 - 10, 0, -W / 2 - 24), Vector3.new(L / 2 + 10, 0, W / 2 + 24) }
	end
	if lights >= 2 then
		table.insert(corners, Vector3.new(L / 2 + 10, 0, -W / 2 - 24))
		table.insert(corners, Vector3.new(-L / 2 - 10, 0, W / 2 + 24))
	end
	for _, c in ipairs(corners) do
		-- a lattice tower with six round lamps turned to the pitch
		for _,i in ipairs({-1,1}) do
			local leg=bar("FloodlightPole",V(c.X+i*1.7,1,c.Z),V(c.X+i*.7,39.5,c.Z),.55,.55,CONCRETE,Enum.Material.Metal)
			leg.CanCollide=true
		end
		piece("LightFoot",c.X,1.6,c.Z,5,1.2,2.4,CONCRETE)
		for i=0,info.lite and 2 or 5 do
			local step=info.lite and 12.6 or 6.3
			local function at(y,side) return V(c.X+side*(1.7-(y-1)/38.5),y,c.Z) end
			local y=1.6+i*step
			bar("LightBrace",at(y,i%2==0 and -1 or 1),at(math.min(y+step,39.4),i%2==0 and 1 or -1),.26,.26,CONCRETE,Enum.Material.Metal)
		end
		-- the head: turned to the middle of the pitch and tilted down at it (Mark: "they should point at the pitch")
		local top=out(V(c.X,42,c.Z))
		local head=CFrame.lookAt(origin+top,origin+V(0,1.4,0)) -- its front (-Z) is the lamp side
		local function on(p,x,y,z,round)
			p.CFrame=head*CFrame.new(x,y,z)*CFrame.Angles(0,round and math.pi/2 or 0,0)
			return p
		end
		on(piece("LampFrame",c.X,42,c.Z,9.4,6.2,.7,steel),0,0,0)
		for i=-1,1 do on(piece("LampStrut",c.X,42,c.Z,.4,6.6,.4,CONCRETE),i*3.6,0,.5) end
		on(piece("LampHood",c.X,42,c.Z,9.8,.35,2,club),0,3.3,-.6)
		for i=-1,1 do
			for _,j in ipairs({-1,1}) do
				on(rod("LampRim",c.X,42,c.Z,2.7,.5,"x",steel),i*3,j*1.45,-.5,true)
				local lamp=on(rod("FloodlightLamp",c.X,42,c.Z,2.2,.4,"x",Color3.fromRGB(255,250,220),neon),i*3,j*1.45,-.8,true)
				if i==0 and j==1 then
					local glow=Instance.new("PointLight")
					glow.Brightness=3
					glow.Range=60
					glow.Parent=lamp
				end
			end
		end
	end

	-- big screen behind the west goal, showing your last result
	if (levels.screen or 0) >= 1 then
		local x = -L / 2 - 24
		if GroundArt then
			-- GPT's colourful casing; the screen itself is the same BigScreen part
			local holder=Instance.new("Model")
			holder.Name="ScoreboardCasing"
			holder.Parent=model
			GroundArt.place(GroundArt.SCOREBOARD,holder,CFrame.new(origin+V(x-growX,24,0)),club,trim)
		else
			block("ScreenPost", Vector3.new(1.5, 18, 1.5), Vector3.new(x, 10, -8), CONCRETE, Enum.Material.Metal)
			block("ScreenPost", Vector3.new(1.5, 18, 1.5), Vector3.new(x, 10, 8), CONCRETE, Enum.Material.Metal)
			piece("ScreenTrim",x,30.4,0,1.3,.8,23,trim,neon)
		end
		local screen = block("BigScreen", Vector3.new(1, 12, 22), Vector3.new(x, 24, 0), Color3.fromRGB(15, 15, 20))
		local sg = Instance.new("SurfaceGui")
		sg.Name = "ScreenGui"
		sg.Face = Enum.NormalId.Right -- faces the pitch (+X)
		sg.PixelsPerStud = 25
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.Parent = screen
		if GroundArt then
			Builder.scoreboardFace(sg, info)
			sg.Enabled = false -- until a match is on
			Builder.idleFace(screen, info, trim)
		else
			local t = Instance.new("TextLabel")
			t.Name = "ScreenText"
			t.TextWrapped=true
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundColor3 = Color3.fromRGB(10, 20, 40)
			t.TextColor3 = Color3.fromRGB(255, 204, 0)
			t.Font = Enum.Font.GothamBlack
			t.TextScaled = true
			t.Text = string.upper(info.clubName) .. "\n" .. (info.lastResult or "WELCOME!")
			t.Parent = sg
		end
	end

	-- tea hut and club shop by the entrance
	local shop = not straight and levels.shop or 0
	if shop >= 1 then
		local hut = Vector3.new(L / 2 - 10, 0, W / 2 + 26)
		block("TeaHut", Vector3.new(10, 7, 8), hut + Vector3.new(0, 4.5, 0), Color3.fromRGB(230, 220, 190), Enum.Material.WoodPlanks)
		-- a pitched roof, a chimney and a striped awning
		for _,i in ipairs({-1,1}) do
			bar("TeaHutRoof",V(hut.X,11.1,hut.Z),V(hut.X+i*6.4,8,hut.Z),10.6,.5,C(172,56,44))
		end
		for _,i in ipairs({-1,1}) do
			local w=wedge("TeaGable",hut.X+i*2.5,9.4,hut.Z,7.9,2.7,5,-i*math.pi/2,C(230,220,190),Enum.Material.WoodPlanks)
			w.CanCollide=false
		end
		piece("Chimney",hut.X+3,11.2,hut.Z-2,1.3,3,1.3,BRICK,brickwork)
		piece("ChimneyPot",hut.X+3,12.9,hut.Z-2,.8,.6,.8,C(196,110,76))
		for i=0,6 do bar("TeaAwning",V(hut.X-4.2+i*1.4,6.1,hut.Z+4.1),V(hut.X-4.2+i*1.4,5.3,hut.Z+6),1.4,.16,i%2==0 and club or WHITE) end
	end
	if shop >= 2 then
		local store = Vector3.new(-L / 2 + 14, 0, W / 2 + 26)
		block("ClubShop", Vector3.new(16, 9, 10), store + Vector3.new(0, 5.5, 0), BRICK, brickwork)
		block("ClubShopRoof", Vector3.new(17, .7, 11), store + Vector3.new(0, 10.3, 0), STONE)
		piece("ShopFoot",store.X,1.6,store.Z,16.4,1.2,10.4,STONE)
		piece("ShopParapet",store.X,11.4,store.Z+4.9,10,1.6,.7,club)
		piece("ParapetCap",store.X,12.3,store.Z+4.9,10.4,.3,1,STONE)
		for i=0,9 do bar("ShopAwning",V(store.X-7.2+i*1.6,7.7,store.Z+5.1),V(store.X-7.2+i*1.6,6.7,store.Z+7.4),1.6,.18,i%2==0 and club or WHITE) end
		block("ClubShopDoor", Vector3.new(3, 6, 0.4), store + Vector3.new(0, 4, 5.2), Color3.fromRGB(60, 40, 30))
	end

		if shop>=1 then
		piece("ServingWindow",40,4.3,62.3,8,3,.3,navy)
		piece("Counter",40,3,62.7,9,.35,1.4,trim)
		lettering(piece("TeaBoard",40,7,62.6,10,2,.2,navy),"HALF TIME TEA")
		-- Burger van, awning and a giant bun on the roof.
		piece("Van",21,4,58,13,4.6,6,C(213,51,40))
		piece("Cab",15.5,4,58,4,4,5.9,gold)
		piece("Windshield",15.5,4.6,61.1,3,2,.18,navy)
		piece("Hatch",22,4.5,61.1,8,2.4,.2,navy)
		for _,x in ipairs({16,25}) do
			rod("Wheel",x,2.1,61,2.3,.7,"z",IRON)
			rod("Hub",x,2.1,61.3,1.1,.25,"z",WHITE)
		end
		piece("VanStripe",21,2.9,61.02,13,.5,.1,WHITE)
		piece("VanRoof",21,6.4,58,13.3,.3,6.3,WHITE)
		for _,z in ipairs({56,60}) do rod("Headlight",13.45,3.2,z,.8,.2,"x",C(255,240,190),neon) end
		for i=1,7 do piece("Awning",17+i*1.3,6,62,1.3,.45,2.4,i%2==0 and WHITE or gold) end
		for i,c in ipairs({{C(222,156,72),4.6},{C(104,60,38),4.9},{C(250,196,60),4.7},{C(92,190,76),5.2},{C(222,156,72),4.7}}) do
			rod("Burger",21,6.55+i*.5,58,c[2],i==1 and .7 or .45,"y",c[1])
		end
		local bun=piece("BurgerTop",21,9.2,58,4.6,2.6,4.6,C(232,168,82))
		local dome=Instance.new("SpecialMesh")
		dome.MeshType=Enum.MeshType.Sphere
		dome.Parent=bun
		for i=0,6 do ball("Seed",21+math.cos(i*2.4)*(.5+i*.16),10.3-i*.07,58+math.sin(i*2.4)*(.5+i*.16),.3,C(255,240,200)) end
		lettering(piece("Menu",22,3.2,61.3,8,1.3,.15,navy),"BURGER LEAGUE")
	end
	if shop==2 then
		lettering(piece("StoreSign",-36,8.7,63.5,14,1.6,.4,navy),"CLUB SHOP")
		for _,x in ipairs({-41,-31}) do
			piece("Display",x,4.4,63.2,5,4,.2,C(255,238,200),neon)
			piece("Replica",x,4.1,63.5,1.9,2.5,.3,club)
			piece("Sleeves",x,5,63.5,3.2,.8,.32,club)
			piece("Collar",x,5.25,63.6,.8,.35,.3,trim)
		end
	end
	if not straight and s>=3 then
		piece("Gallery",-20,4.6,59,10,7,6,BRICK,brickwork)
		piece("GalleryRoof",-20,8.3,59,10.8,.6,6.8,STONE)
		lettering(piece("Honours",-20,7,62.4,10,2,.3,club),"HONOURS")
		if TrophyArt then
			-- GPT's trophy cabinet in front of the Honours room, facing the street (+Z), with every trophy
			-- you've won on its shelves: Champions Leagues first, then Server Cups (9 slots; info.trophies).
			local SC = 0.33
			local base = CFrame.new(origin + V(-20, 1.05, 63.2 + growZ)) * CFrame.Angles(0, math.pi, 0)
			local mats = {}
			for _, m in ipairs(Enum.Material:GetEnumItems()) do mats[m.Value] = m end
			local function build(list, at, name, trimColour)
				local holder = Instance.new("Model")
				holder.Name = name
				for _, d in ipairs(list) do
					local p = Instance.new("Part")
					p.Name = d[1]
					p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
					p.Size = V(d[2][1], d[2][2], d[2][3]) * SC
					local c = d[3]
					p.CFrame = at * CFrame.new(c[1] * SC, c[2] * SC, c[3] * SC, c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12])
					p.Color = (trimColour and d[1]:sub(1, 5) == "Trim_") and trimColour or C(d[4][1], d[4][2], d[4][3])
					p.Material = mats[d[5]] or Enum.Material.SmoothPlastic
					p.Transparency = d[6]
					p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
					if d[7] == 0 then p.Shape = Enum.PartType.Ball elseif d[7] == 2 then p.Shape = Enum.PartType.Cylinder end
					p.Parent = holder
				end
				holder.Parent = model
				return holder
			end
			local cabinet = build(TrophyArt.cabinet, base, "TrophyCabinet", club)
			local won = info.trophies or {}
			local cls, cups = math.max(0, math.floor(tonumber(won.championsLeagues) or 0)), math.max(0, math.floor(tonumber(won.serverCups) or 0))
			model:SetAttribute("Trophies", cls + cups)
			local n = 0
			for k, count in ipairs({ cls, cups }) do
				for _ = 1, count do
					n += 1
					local slot = TrophyArt.slots[n]
					if not slot then break end
					-- -x: the cabinet is turned to face the street, so this fills each shelf left to right as you look at it
					build(k == 1 and TrophyArt.championsLeague or TrophyArt.serverCup, base * CFrame.new(-slot[1] * SC, slot[2] * SC, slot[3] * SC),
						k == 1 and "ChampionsLeagueTrophy" or "ServerCupTrophy").Parent = cabinet
				end
			end
		end
		for i=1,TrophyArt and 0 or s-1 do
			local x=-26+3*i
			piece("Plinth",x,2.3,62.6,2.2,2.5,1.6,steel)
			piece("Stem",x,4,62.6,.45,1.25,.5,gold)
			piece("Cup",x,5,62.6,1.8,1.5,1.5,gold,Enum.Material.Metal)
		end
	end

	if not straight then
	-- the club sign at the entrance, with the prompts to challenge or manage
	local signPos = Vector3.new(0, 0, W / 2 + 30)
	-- the club's own sign: a slim board hanging from the arch, so it doesn't hide the ground (it used to fill the whole gate)
	local board = block("ClubSign", Vector3.new(9.4, 1.9, 0.3), signPos + Vector3.new(0, 10.6, -1), navy)
	board.CanCollide = false
	for _,y in ipairs({9.6,11.6}) do piece("SignFrame",0,y,signPos.Z-1,9.7,.16,.5,trim) end
	for _,x in ipairs({-3.9,3.9}) do rod("SignHanger",x,12.7,signPos.Z-1.2,.14,2.3,"y",IRON,Enum.Material.Metal) end
 -- Front = -Z, the pitch side: reads the right way round from inside the ground
 if info.crest or info.crestRects then badge("EntranceCrest",0,18.2,signPos.Z-1.8,4.4,Enum.NormalId.Front,true)
 else panelLettering("EntranceInitial",initials,0,18.2,signPos.Z-1.8,.36,WHITE,true) end
	local sg = Instance.new("SurfaceGui")
	sg.Name = "SignGui"
	sg.Face = Enum.NormalId.Back -- faces away from the pitch (+Z), towards visitors
	sg.PixelsPerStud = 40
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.Parent = board
	local r = info.record
	for i,name in ipairs({"SignText","SignRecord"}) do
		local t = Instance.new("TextLabel")
		t.Name = name
		t.Position = UDim2.fromOffset(12,i==1 and 5 or 47)
		t.Size = UDim2.fromOffset(352,i==1 and 40 or 23)
		t.BackgroundTransparency = 1
		t.TextColor3 = i==1 and WHITE or C(190,200,216)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.Text = i==1 and string.upper(info.clubName) or string.format("Manager: %s   P%d  W%d  D%d  L%d",info.ownerName,r.played,r.won,r.drawn,r.lost)
		t.Parent = sg
	end

	local challenge = Instance.new("ProximityPrompt")
	challenge.Name = "ChallengePrompt"
	challenge.ActionText = "Challenge"
	challenge.ObjectText = info.clubName
	challenge.HoldDuration = 0.5
	challenge.MaxActivationDistance = 14
	challenge.RequiresLineOfSight = false
	challenge.Parent = board
	local manage = Instance.new("ProximityPrompt")
	manage.Name = "ManagePrompt"
	manage.ActionText = "Manage your club"
	manage.ObjectText = info.clubName
	manage.MaxActivationDistance = 14
	manage.RequiresLineOfSight = false
	manage.Enabled = false -- the owner's own game switches this on for them
	manage.Parent = board

	-- where the owner appears
	local spawnSpot = Instance.new("Part")
	spawnSpot.Name = "SpawnSpot"
	spawnSpot.Anchored = true
	spawnSpot.CanCollide = false
	spawnSpot.Transparency = 1
	spawnSpot.Size = Vector3.new(4, 1, 4)
	spawnSpot.CFrame = CFrame.new(origin + Vector3.new(0, 4, W / 2 + 38))
	spawnSpot.Parent = model
	end

	-- GPT's town: the south row of grounds is turned round to face the road (info.turn).
	-- Everything is built facing +Z first, then turned about the plot centre; fans who
	-- arrive later are turned as they sit down, and their Seat spot turns with them.
	-- GPT's matchday streets on the forecourt (built before the turn, so they turn with the ground)
	if Streets and info.streets then
		local ok, err = pcall(Streets.build, model, origin, levels, info, Builder.attendance(info.rating or 75))
		if not ok then warn("[StadiumBuilder] Matchday streets: " .. tostring(err)) end
	end
	local turn=info.turn and CFrame.new(origin)*CFrame.Angles(0,math.pi,0)*CFrame.new(-origin) or nil
	if turn then
		for _,p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then p.CFrame=turn*p.CFrame end
		end
		for _,s in ipairs(seats) do
			local sit=s.sit
			s.sit=function()
				local parts=sit()
				for _,p in ipairs(parts) do
					p.CFrame=turn*p.CFrame
					local spot=p:GetAttribute("Seat")
					if spot then p:SetAttribute("Seat",turn*spot) end
				end
				return parts
			end
		end
	end

	pushing=false
	table.sort(seats,function(a,b) return a.rank<b.rank end)
	local filled=0
	local function fill(rating)
		local crowd=Builder.expectedCrowd(capacity,rating) -- (the real number; the same share of the seats shown are taken)
		local target=math.floor(crowd*#seats/capacity+.5)
		for i=filled+1,target do seats[i].pair=seats[i].sit() end
		for i=filled,target+1,-1 do
			for _,part in ipairs(seats[i].pair) do part:Destroy() end
			seats[i].pair=nil
		end
		filled=target
		model:SetAttribute("Attendance",crowd)
		model:SetAttribute("Capacity",capacity)
	end
	fill(info.rating or 75)
	model.Parent = parent
	return model,fill
end

-- From a small loyal following to a sellout at 90 OVR.
function Builder.attendance(rating)
	return math.clamp(.14+(rating-55)*.86/35,.10,1)
end

Builder.VENUES = {
	["Not So Real Madrid"]={"Marzipan Palace", 3, 1},
	["Barcelonely"]={"Broken Heart Bowl", 4, 2},
	["Manchester Untied"]={"Loose Lace Lane", 3, 3},
	["Liverpuddle"]={"Splash Bank", 4, 4},
	["Arsenull"]={"The Blank", 3, 5},
	["Chelsea Buns"]={"Bakers Bridge", 4, 6},
	["Spurz"]={"Spur Street", 3, 7},
	["Bayern Munchies"]={"Pretzel Park", 4, 8},
	["Paris Saint-Germaine"]={"The Beret", 3, 9},
	["Juventusk"]={"Tusk Terrace", 4, 10},
	["Ajacks"]={"Jackpot Field", 3, 11},
	["Celtick"]={"Tick Park", 4, 12},
	["Rangerz"]={"Sleepy Hollow", 3, 13},
	["Manchester Kitty"]={"Kitten Quay", 4, 14},
	["Newcastle Unitea"]={"The Tea Garden", 3, 15},
	["Aston Vanilla"]={"Vanilla Villa", 4, 16},
	["Athletic-ish Madrid"]={"Bear Hill", 3, 17},
	["Inter Milamb"]={"Lamb Lane", 4, 18},
	["AC Milan-Ese"]={"The Cutlet", 3, 19},
	["Nappoli"]={"Pillow Park", 4, 20},
	["Borussia Dortmunch"]={"Cookie Crater", 3, 21},
	["Benficka"]={"Fork Valley", 4, 22},
	["Linfeeld"]={"Mill Meadow", 1, 23},
	["Glentoe-Ran"]={"The Boot Yard", 2, 24},
	["Crustaders"]={"Bread Street", 1, 25},
	["Cliftonvillains"]={"The Hideout", 2, 26},
	["FC Portly"]={"Dragon Roost", 3, 27},
	["Sporting Lisbonk"]={"The Bump", 4, 28},
	["Bayer Leverkookin"]={"The Skillet", 3, 29},
	["RB Leapzig"]={"Leapfrog Field", 4, 30},
	["Olympique Marshmallow"]={"Sugar Harbour", 3, 31},
	["AS Monocle"]={"Monocle Bay", 4, 32},
	["AS Romer"]={"The Long Road", 3, 33},
	["Atalantis"]={"Mermaid Cove", 4, 34},
	["PSV Eindhoovering"]={"Vacuum Valley", 3, 35},
	["Feyenoodle"]={"Noodle Nest", 4, 36},
	["Galatasorry"]={"Kitten Corner", 3, 37},
	["Fenerbatchy"]={"Biscuit Bank", 4, 38},
	["Villa-Real-Ish"]={"Submarine Station", 3, 39},
	["Real Bettis"]={"Lily Pad Lane", 4, 40},
	["Brighton & Hove Albino"]={"Gull Sands", 3, 41},
	["Crystal Pal-Ace"]={"Ace Avenue", 4, 42},
	["Nottingham Forgot"]={"Lost Woods", 3, 43},
	["Evertoffee"]={"Toffee Tower", 4, 44},
	["Bournemouse"]={"Mouse House", 3, 45},
	["Larne-ing Curve"]={"Pencil Pier", 2, 46},
	["Coleraine-Coat"]={"Raincoat Road", 1, 47},
	["Ballymeanies"]={"The Grumble", 2, 48},
	["Portadoon"]={"Downhill Yard", 1, 49},
	["Glenavoid"]={"Dodge Field", 2, 50},
	["Dungannon Swiftlets"]={"Swiftlet Park", 1, 51},
	["Inter Miaowmi"]={"The Cat Flap", 3, 52},
	["Al Gnasher"]={"Gnashing Gardens", 4, 53},
	["Al Hilarious"]={"The Giggle Dome", 4, 54},
	["Al Itty-Bitty"]={"Tiny Towers", 3, 55},
	["Al Ahoy-li"]={"Anchor Arena", 3, 56},
	["Al Quesadilla"]={"Cheese Melt Park", 3, 57},
	["Trabzonsprout"]={"Brussels Bowl", 3, 58},
	["Beshiktickles"]={"Feather Field", 4, 59},
	["Los Angelfish FC"]={"The Fishbowl", 3, 60},
	["Chicago Fire Engines"]={"Ladder Lane", 3, 61},
	["Orlando Silly SC"]={"Silly Saucer", 3, 62},
	["Vancouver Nightcaps"]={"Pyjama Park", 3, 63},
	["Flamingo"]={"Pink Lagoon", 4, 64},
	["Santoast"]={"Butter Beach", 3, 65},
	["West Ham Sandwich"]={"Crust Corner", 3, 66},
	["Fullhamster"]={"The Hamster Wheel", 3, 67},
	["Breadford"]={"Loaf Lane", 3, 68},
	["Thunderland"]={"Lightning Lodge", 4, 69},
	["Leeks United"]={"Allotment Road", 4, 70},
	["Eintracht Frankfurters"]={"Mustard Meadow", 4, 71},
	["VfB Stuttgrrr"]={"Growl Park", 3, 72},
	["Real Socks-iedad"]={"Laundry Lane", 3, 73},
	["Athletic Bilbow"]={"Ribbon Road", 4, 74},
	["Lazy-o"]={"Hammock Hill", 4, 75},
	["Como Komodo"]={"Lizard Lake", 3, 76},
	["Fiorentiny"]={"Petal Palace", 3, 77},
	["Olympique Lie-On"]={"Snooze Stadium", 4, 78},
	["Woolves"]={"Knitting Nest", 3, 79},
	["Burntley"]={"Bonfire Bank", 3, 80},
	["Mouthampton"]={"Saints Sandwich Shop", 3, 81},
	["Middlesbroth"]={"Soup Kitchen Park", 3, 82},
	["Birmingjam City"]={"Jam Jar Lane", 3, 83},
	["Wrecksham"]={"Shipwreck Ground", 3, 84},
	["Norwitch City"]={"Broomstick Road", 3, 85},
	["Whatford"]={"Wotsit Road", 3, 86},
	["Smoke City"]={"Chimney Pot Park", 2, 87},
	["Queens Park Strangers"]={"Loft-Us Lane", 2, 88},
	["Heart Of Midlotion"]={"Tyne Lotion Park", 2, 89},
	["Derby Countdown"]={"Ticking Clock Park", 2, 90},
	["Bolt-On Wanderers"]={"Nut And Bolt Arena", 2, 91},
	["Hibernation"]={"Duvet Dome", 2, 92},
	["Aber-Dabber-Deen"]={"Granite Giggle", 2, 93},
	["Sheffield Wet Wednesday"]={"Drizzle Park", 2, 94},
	["Shamrock Roarers"]={"Four-Leaf Field", 2, 95},
}

-- a computer club's ground: how big its stands, lights, screen and shop are (1-4)
function Builder.venueLevels(level)
	return {stands=level,lights=math.min(2,level),screen=level>=2 and 1 or 0,shop=math.min(2,level)}
end
-- AWAY GAMES (Mark, 25 Dec: "I've never seen a game at an away field"): the match view's ground for a league fixture
-- away to a computer club (StickerServer payload -> result.stadium)
function Builder.awayGround(club,rating)
	local v=Builder.VENUES[club.name]
	if not v then return nil end
	return {levels=Builder.venueLevels(v[2]),clubName=club.name,kit=club.kit,ownerName=v[1],venue=v[1],variant=v[3],rating=rating,
		record={played=0,won=0,drawn=0,lost=0},theirs=true}
end
function Builder.visit(parent,club,rating)
	local v=Builder.VENUES[club.name]
	local level=v[2]
	return Builder.build(parent,Vector3.new(),Builder.venueLevels(level),
		{rating=rating,clubName=club.name,kit=club.kit,ownerName=v[1],variant=v[3],record={played=0,won=0,drawn=0,lost=0}})
end
return Builder
