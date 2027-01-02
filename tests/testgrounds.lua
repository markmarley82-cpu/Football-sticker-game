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
Vector3={new=v};Color3={fromRGB=v,new=v};CFrame={new=function(p,y,z)return type(p)=="table" and p or v(p,y,z) end,Angles=function(_,a)return a end,lookAt=function(a) return a end}
Vector2={new=v};UDim2={fromScale=v,fromOffset=v}
Enum=setmetatable({},{__index=function()return {}end})
local guis={}
Instance={new=function(kind)local p={SetAttribute=function(o,k,v)o[k]=v end,Destroy=function(o)o.dead=true end};if kind=='Part' then table.insert(parts,p) end;if kind=='SurfaceGui' or kind=='Frame' then table.insert(guis,p) end;return p end}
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
 assert(seen.ClubSign and seen.SpawnSpot and seen.Arch and seen.GateDisc)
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

-- crest-surfaces: with a badge key both stand crests and the back of the entrance
-- sign each get ONE see-through part carrying a SurfaceGui "BadgeGui" tagged with that key (the client
-- draws the real badge into it); no 12x12 block crest on those big surfaces. The scoreboard's home
-- well is tagged too. In a ViewportFrame (viewport = true) they're finer blocks instead.
local style=Badge.classic(D.style(),1)
local key=Badge.key(style)
local surfaces=0
for level=0,4 do
 parts={} guis={}
 local built=B.build({},v(),{stands=level,screen=level>=2 and 1 or 0},{clubName="Harbour Athletic",ownerName="Mark",
  kit=D.MY_KIT,record={played=0,won=0,drawn=0,lost=0},rating=75,crest=key,crestRects=Badge.rects(style,12)})
 local found={}
 for _,part in ipairs(parts) do found[part.Name]=(found[part.Name] or 0)+1 end
 assert(not found.CentreCrest and found.CentreSpot==1 and found.EntranceCrest==1 and found.GateCrest==1,"no badge on the pitch, one each side over the gate")
 assert((found.StandCrest or 0)==(level>0 and 2 or 0),"two stand carriers")
 local onPart={}
 for _,g in ipairs(guis) do
  if g.Name=="BadgeGui" then
   local part=g.Parent
   assert(g.BadgeKey==key and g.BadgeSize>=160 and g.LightInfluence==0 and g.AlwaysOnTop==false)
   assert(part.Transparency==1 and part.CanCollide==false)
   assert(Badge.decode(g.BadgeKey).badge==style.badge and Badge.decode(g.BadgeKey).shape==style.shape)
   onPart[part.Name]=(onPart[part.Name] or 0)+1
   surfaces=surfaces+1
  end
 end
 assert(not onPart.CentreCrest and onPart.EntranceCrest==1 and (onPart.StandCrest or 0)==(level>0 and 2 or 0))
 for _,part in ipairs(parts) do
  if part.Name=="EntranceCrest" then assert(part.Size.X==4.4 and part.Size.Y==4.4) end
 end
 local wells=0
 for _,g in ipairs(guis) do if g.Name=="HomeWell" and g.BadgeKey==key and g.BadgeSize==72 then wells=wells+1 end end
 assert(wells==(level>=2 and 1 or 0),"scoreboard home well tagged")
 local idle=0
 for _,g in ipairs(guis) do if g.Name=="IdleWell" and g.BadgeKey==key and g.BadgeSize==150 then idle=idle+1 end end
 assert(idle==(level>=2 and 1 or 0),"your badge in the middle of the big screen between matches")
end
-- in a ViewportFrame: blocks from finer squares (24 a side), no BadgeGui
local fine=D.style(style) fine.lettering=1
local rects=Badge.rects(fine,24)
parts={} guis={}
B.build({},v(),{stands=2,screen=1},{clubName="Harbour Athletic",ownerName="Mark",kit=D.MY_KIT,
 record={played=0,won=0,drawn=0,lost=0},rating=75,crest=key,viewport=true,crestRects=rects,crestSamples=24})
local found={}
for _,part in ipairs(parts) do found[part.Name]=(found[part.Name] or 0)+1 end
for _,g in ipairs(guis) do assert(g.Name~="BadgeGui") end
assert(not found.CentreCrest and found.CentreSpot==1 and found.EntranceCrest==#rects and found.StandCrest==2*#rects)
print("PASS badge surfaces: "..surfaces.." BadgeGuis over 5 levels with key "..key.."; viewport "..#rects.." blocks a crest")

-- Count construction, including pieces that scene.ready would immediately destroy.
do
 local function preview(level,straight)
  parts={} guis={}
  local st=B.build({},v(),B.venueLevels(level),
   {clubName="Harbour Athletic",ownerName="Mark",kit=D.MY_KIT,record={played=0,won=0,drawn=0,lost=0},
   rating=75,crest=key,viewport=true,big=true,lite=true,straight=straight,crestRects=rects,crestSamples=24,matchAway=D.MY_KIT.shirt})
  local c={}
  for _,part in ipairs(parts) do c[part.Name]=(c[part.Name] or 0)+1 end
  return #parts,c,st
 end
 for level=0,4 do
  local all,a,built=preview(level,false)
  local lean,b,fast=preview(level,true)
  assert(lean<all and a.Coach and a.EntranceCrest and not b.Coach and not b.EntranceCrest and not b.SpawnSpot,"unseen parts skipped")
  assert(built.Capacity==fast.Capacity and built.Attendance==fast.Attendance,"same attendance")
  assert(b.GoalPost==4 and b.CentreSpot==1 and b.Pitch==a.Pitch and b.StandCrest==a.StandCrest,"pitch and crests")
  print(string.format("PASS phone ground %d: %d to %d parts, %d fewer",level,all,lean,all-lean))
 end
end
-- the fans in the players' own shapes (24 Dec): every fan has a rounded body, head and face, and no more pieces than the block one
do
 local S,P=modules.Supporters,dofile("PlayerShapes.lua")
 local R=S.rounded(P.PARTS)
 assert(P.ready() and #R.NEAR==#S.NEAR and #R.FAR==#S.FAR)
 for _,set in ipairs({"NEAR","FAR"}) do for i,a in ipairs(R[set]) do
  local n={}
  for _,d in ipairs(a.parts) do
   if d.look then
    n[d.look]=(n[d.look] or 0)+1
    assert(d.look=="ball" or P.PARTS[d.look],d.look)
    for j=1,3 do assert(d.mesh[j]>0 and d[2][j]>0) end
    if d.look=="torso" or d.look=="head" then assert(not S.isDetail("Supporter",{X=d[2][1],Y=d[2][2]}),a.name) else assert(S.isDetail("Supporter",{X=d[2][1],Y=d[2][2]}) or d.look=="shorts",a.name.." "..d.look) end
   end
  end
  assert(n.torso==1 and n.head==1 and n.eyes==1,a.name)
  assert(#a.parts<=#S[set][i].parts+(set=="FAR" and 1 or 0),a.name)
 end end
 print("PASS rounded fans: 8 near, 8 far")
end

-- far-ground detail (each player's screen keeps only fans' bodies and heads at a far ground)
do
 local S=modules.Supporters
 parts={}
 local mm,ff=B.build({},v(),{stands=4,lights=2,screen=1,shop=2},{rating=90,clubName="FCG",ownerName="Mark",record={played=0,won=0,drawn=0,lost=0},kit=D.MY_KIT})
 ff(90)
 local total,fans,detail,heads=0,0,0,0
 for _,p in ipairs(parts) do if not p.dead then
  total=total+1
  local n=p.Name
  if n=="Supporter" or n=="Fan" or n=="Cap" or n:sub(1,5)=="Cheer" then fans=fans+1 end
  if S.isDetail(n,p.Size) then detail=detail+1
   assert(n~="Fan" and n~="CheerHead")
  end
 end end
 -- FRAME RATE: wee bits cast no shadow (the live game's full ground cast about 660, 1354 before this limit). Over? Turn some off, don't raise it
 local shade=0
 for _,p in ipairs(parts) do if not p.dead and p.CFrame and p.Size and p.CastShadow~=false then shade=shade+1 end end
 assert(shade<=560,"too many shadows: "..shade)
 print("PASS shadows at a full ground: "..shade)
 -- every fan keeps at least two parts (body and head)
 assert(fans-detail>=2*mm.Attendance, (fans-detail).." "..mm.Attendance)
 assert(detail>fans/2)
 assert(not S.isDetail("Terrace",v(.5,.5,.5)) and not S.isDetail("Seat",v(.2,.2,.2)))
 print(("PASS far-ground detail: full ground %d parts, %d fan parts, %d hidden far away -> %d (%d fans)"):format(total,fans,detail,total-detail,mm.Attendance))
end
