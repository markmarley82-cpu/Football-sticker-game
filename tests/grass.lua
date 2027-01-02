-- GRASS THAT LOOKS LIKE GRASS (Data.turf, StadiumBuilder, TownArt, WorldArt): nothing until the pictures are in, then blades that join up,
-- one sheet over a pitch whatever its pattern, under the lines, and no part that stops anybody.
local checks=0 local function ok(v,why) checks+=1 if not v then error("FAIL: "..why,2) end end
local VM VM={__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) elseif k=="Unit" then return Vector3.new(a.X/a.Magnitude,a.Y/a.Magnitude,a.Z/a.Magnitude) elseif k=="Dot" then return function(p,q) return p.X*q.X+p.Y*q.Y+p.Z*q.Z end end end,
 __add=function(a,b) return Vector3.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end,__sub=function(a,b) return Vector3.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end,__unm=function(a) return Vector3.new(-a.X,-a.Y,-a.Z) end,
 __mul=function(a,b) if type(a)=="number" then a,b=b,a end if type(b)=="number" then return Vector3.new(a.X*b,a.Y*b,a.Z*b) end return Vector3.new(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end,__div=function(a,b) return Vector3.new(a.X/b,a.Y/b,a.Z/b) end}
Vector3={new=function(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},VM) end} Vector3.zero=Vector3.new()
local CM CM={__index=function(a,k) if k=="X" or k=="Y" or k=="Z" then return a.Position[k] elseif k=="Inverse" then return function() return a end elseif k:find("Vector") then return Vector3.new(0,0,-1) end end,
 __mul=function(a,b) return getmetatable(b)==CM and CFrame.new(a.Position+b.Position) or a.Position+b end,__add=function(a,b) return CFrame.new(a.Position+b) end}
CFrame={new=function(x,y,z) return setmetatable({Position=type(x)=="table" and x or Vector3.new(x,y,z)},CM) end,Angles=function() return CFrame.new() end,lookAt=function(p) return CFrame.new(p) end}
local function plain(...) return {...} end
Color3={new=function(r,g,b) return {R=r,G=g,B=b,Lerp=function(s) return s end} end} Color3.fromRGB=function(r,g,b) return Color3.new(r/255,g/255,b/255) end Color3.fromHex=function() return Color3.new(1,1,1) end
NumberSequence={new=plain} NumberRange={new=plain} PhysicalProperties={new=plain} Vector2={new=plain} UDim2={new=plain,fromScale=plain,fromOffset=plain} UDim={new=plain}
Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,n) return k.."."..n end}) end})
task={wait=function() end,spawn=function(f,...) f(...) end,delay=function() end,defer=function() end} warn=print
local made={}
local IM={} IM.__index=function(o,k)
 if k=="GetChildren" or k=="GetDescendants" then return function() return o.kids end elseif k=="FindFirstChild" then return function(_,n) for _,c in ipairs(o.kids) do if c.Name==n then return c end end end
 elseif k=="IsA" then return function(_,n) return o.ClassName==n end elseif k=="Destroy" then return function() o.dead=true end
 elseif k=="SetAttribute" or k=="GetAttribute" or k=="PivotTo" then return function() end elseif k=="GetPivot" then return function() return CFrame.new() end end end
IM.__newindex=function(o,k,v) rawset(o,k,v) if k=="Parent" and v then table.insert(v.kids,o) end end
Instance={new=function(c) local o=setmetatable({ClassName=c,Name=c,kids={}},IM) table.insert(made,o) return o end}
workspace=Instance.new("Workspace")
local D=dofile("FootballData.lua")
local modules={FootballData=D}
local RS={WaitForChild=function(_,n) return n end,FindFirstChild=function(_,n) return modules[n] and n end}
game={GetService=function(_,n) return n=="ReplicatedStorage" and RS or setmetatable({},{__index=function() return function() end end}) end}
script={Parent=RS} require=function(n) return assert(modules[n],"no module "..tostring(n)) end
local SB,Town,World,East,Arch=dofile("StadiumBuilder.lua"),dofile("TownArt.lua"),dofile("WorldArt.lua"),dofile("EastTownArt.lua"),dofile("LeagueArchArt.lua")
local function grass() local list={} for _,o in ipairs(made) do if o.ClassName=="Texture" and o.Name=="Grass" then table.insert(list,o) end end return list end
local function on(name) local n,first=0,nil for _,o in ipairs(made) do if o.Name==name and not o.dead and o.ClassName~="Texture" then n+=1 first=first or o end end return n,first end
local function all()
 made={} Town.build(workspace) World.build(East.EXTENSION,workspace,"East") for _,a in pairs(Arch) do if type(a)=="table" and a.PARTS then World.build(a,workspace,"Arch") end end
end
local function pitch(n,big) made={} local good,why=pcall(SB.build,workspace,Vector3.new(),{stands=1},{rating=70,clubName="Test",kit={shirt={200,30,30},trim={255,255,255}},pitch=n,big=big,record={played=0,won=0,drawn=0,lost=0},ownerName="Test"}) return good,why end
-- not uploaded: exactly as it was
for _,k in ipairs({"short","long","tufts"}) do D.ART["grass-"..k]="" end
all() ok(#grass()==0 and on("Tree tufts")==0,"no pictures yet: no blades, no invisible tufts left about")
pitch(1) ok(on("Pitch")>0 and #grass()==0 and on("GrassBlades")==0,"no pictures yet: the pitch as before")
-- uploaded
for i,k in ipairs({"short","long","tufts"}) do D.ART["grass-"..k]="rbxassetid://10"..i end
all()
ok(#grass()>=11+74*2-60,"lawns and trees have blades, "..#grass())
local n,tuft=on("Tree tufts") ok(n==2*#Town.TREES,"two tufts a tree") ok(tuft.Transparency==1 and tuft.CanCollide==false,"only the blades show, and nobody trips on them") ok(#tuft.kids==2,"seen from both sides")
for _,name in ipairs({"EastTownUnderlay","GrassApron","MownPitch"}) do local _,p=on(name) ok(p and p.Material=="Material.Grass" and #p.kids==1,name.." is grass, not flat plastic") end
for style=1,6 do for _,big in ipairs({false,true}) do
 pitch(style,big)
 local count,sheet=on("GrassBlades") ok(count==1,"pattern "..style..": one sheet, whatever the pattern")
 ok(sheet.Transparency==1 and sheet.CanCollide==false and sheet.CanQuery==false and not sheet.CastShadow,"only the blades show")
 local _,p=on("Pitch") ok(#p.kids==0,"and none on each patch")
 local _,slab=on("Ground") ok(#slab.kids==0,"no blades under the road: they showed through it from a distance")
 local out,first=on("GroundBlades") ok(out==3 and first.Transparency==1 and first.CanCollide==false,"three sheets round the ground")
 for _,o in ipairs(made) do if o.Name=="GroundBlades" then for _,r in ipairs({"Street","Pavement","Forecourt"}) do local _,q=on(r)
  local dx=(o.Size.X+q.Size.X)/2-math.abs(o.CFrame.X-q.CFrame.X) local dz=(o.Size.Z+q.Size.Z)/2-math.abs(o.CFrame.Z-q.CFrame.Z)
  ok(dx<=.001 or dz<=.001,r.." has no blades under it") end end end
 local top=sheet.CFrame.Y+sheet.Size.Y/2 local _,line=on("Line")
 ok(top>p.CFrame.Y+p.Size.Y/2 and top<line.CFrame.Y+line.Size.Y/2,"over the grass, under the lines")
end end
for _,t in ipairs(grass()) do local s=t.Parent.Size
 local a,b=s.X/t.StudsPerTileU,s.Z/t.StudsPerTileV ok(math.abs(a-math.floor(a+.5))<1e-6 and math.abs(b-math.floor(b+.5))<1e-6,"whole pictures, so it joins up") end
print("PASS grass: "..checks.." checks")
