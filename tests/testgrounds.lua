math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__mul=function(a,b)
 if type(b)=="number" then local c=v(a.X,a.Y,a.Z);c.angle=b;return c end
 local c=math.cos(a.angle or 0)
 local d=math.sin(a.angle or 0)
 return v(a.X+b.X*c+b.Z*d,a.Y+b.Y,a.Z-b.X*d+b.Z*c)
end
mt.__index=function(a,k) if k=="Position" then return a end end
local parts
Vector3={new=v};Color3={fromRGB=v,new=v};CFrame={new=function(p,y,z)return type(p)=="table" and p or v(p,y,z) end,Angles=function(_,a)return a end}
Vector2={new=v};UDim2={fromScale=v,fromOffset=v}
Enum=setmetatable({},{__index=function()return {}end})
Instance={new=function(kind)local p={SetAttribute=function(o,k,v)o[k]=v end,Destroy=function(o)o.dead=true end};if kind=='Part' then table.insert(parts,p) end;return p end}
local function findArt(_, name)
 return ({Supporters="Supporters",GroundArt="GroundArt"})[name]
end
local storage={FindFirstChild=findArt,WaitForChild=findArt}
game={GetService=function(_,name) assert(name=="ReplicatedStorage");return storage end}
local modules={Supporters=dofile("Supporters.lua"),GroundArt=dofile("GroundArt.lua")}
function require(name) return assert(modules[name],name) end
local B=dofile('StadiumBuilder.lua')
local D=dofile('FootballData.lua')
local max=0
local function check(path,levels)
 local seen={}
 for _,p in ipairs(parts) do
 local a,c,s=p.CFrame,p.Color,p.Size
 seen[p.Name]=true
 assert(s.X>0 and s.Y>0 and s.Z>0)
 assert(math.abs(a.X)+s.X/2<=90.01 and math.abs(a.Z)+s.Z/2<=82.01,p.Name)
 if p.CanCollide~=false and a.Y+s.Y/2>1.6 and a.Y-s.Y/2<5.9 and a.Z+s.Z/2>=32 and a.Z-s.Z/2<76 then assert(math.abs(a.X)-s.X/2>3,p.Name)end
 end
 assert(seen.ClubSign and seen.SpawnSpot)
 if levels then
 assert((seen.BigScreen or false)==(levels.screen>0))
 assert((seen.ClubShop or false)==(levels.shop==2))
 assert((seen.FloodlightPole or false)==(levels.lights>0))
 end
 max=math.max(max,#parts)
end
local count=0
for s=0,4 do for l=0,2 do for sc=0,1 do for sh=0,2 do
 parts={}
 local lv={stands=s,lights=l,screen=sc,shop=sh}
 B.build({},v(),lv,{clubName="FCG",ownerName="Mark",record={played=0,won=0,drawn=0,lost=0},kit=D.MY_KIT})
 local draw=l==math.min(2,s) and sc==(s>=2 and 1 or 0) and sh==math.min(2,s)
 check(draw and 'stage'..s,lv)
 count=count+1
end end end end
local E=dofile("MatchEngine.lua")
local function rate(c)local xi=E.pickXI(c.squad,E.parseFormation(c.formation));local sum=0;assert(#xi==11);for _,a in ipairs(xi)do sum=sum+a.player.ovr*E.positionPenalty(a.player.pos,a.line)end;return sum/11 end
local names={}
for i,c in ipairs(D.CLUBS)do parts={} B.visit({},c,rate(c));local name=B.VENUES[c.name][1];assert(not names[name]);names[name]=true;check('club'..i)end
print(count,#D.CLUBS,max)
parts={}
local m,fill=B.build({},v(),{stands=4,lights=2,screen=1,shop=2},{rating=55,clubName="FCG",ownerName="Mark",record={played=0,won=0,drawn=0,lost=0},kit=D.MY_KIT})
local function countSupporters()
 local seats={}
 local count=0
 for _,p in ipairs(parts) do
  if not p.dead then
   if p.Seat then
    local k=string.format("%.5f,%.5f,%.5f",p.Seat.X,p.Seat.Y,p.Seat.Z)
    if not seats[k] then seats[k]=true;count=count+1 end
   elseif p.Name=="Fan" or p.Name=="CheerHead" then count=count+1 end
  end
 end
 return count
end
local n=0
for r=55,90 do fill(r);assert(m.Attendance>n); n=m.Attendance; if r==55 or r==75 or r==90 then print(r,n,m.Capacity);check('rating'..r)end end
fill(55)
assert(countSupporters()==m.Attendance)

local Badge=dofile("BadgeDesigner.lua")
local crest=Badge.rects(D.style(),12)
local lastCrowd,lastCapacity=0,0
local capacity,attendance={},{}
for level=0,4 do
 parts={}
 local identity={clubName="Harbour Athletic",ownerName="Mark",venue="Harbour Park",kit=D.MY_KIT,
  record={played=0,won=0,drawn=0,lost=0},rating=75,crestRects=crest}
 local built=B.build({},v(),{stands=level},identity)
 assert(built.GroundInitials=="HA" and built.VenueName=="Harbour Park")
 assert(built.Capacity==B.capacity(level) and built.Capacity>lastCapacity)
 assert(built.Attendance==B.expectedCrowd(built.Capacity,75) and built.Attendance>lastCrowd)
 local found={}
 for _,part in ipairs(parts) do
  found[part.Name]=(found[part.Name] or 0)+1
  if part.Name=="SeatInitial" or part.Name=="EntranceCrest" then assert(part.CanCollide==false and part.CastShadow==false) end
 end
 assert(found.SeatInitial and found.EntranceCrest==#crest)
 assert((found.StandCrest or 0)==(level>0 and 2*#crest or 0))
 assert(countSupporters()==built.Attendance)
 lastCapacity,lastCrowd=built.Capacity,built.Attendance
 capacity[#capacity+1]=lastCapacity
 attendance[#attendance+1]=lastCrowd
 check("identity"..level)
end
print("PASS initials and entrance at 5/5 levels; capacity "..table.concat(capacity,"/")..
 "; crowd at rating 75 "..table.concat(attendance,"/"))
