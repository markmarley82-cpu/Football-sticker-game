math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__mul=function(a,b)a.angle=b return a end
local parts
Vector3={new=v};Color3={fromRGB=v,new=v};CFrame={new=function(p)return p end,Angles=function(_,a)return a end}
Vector2={new=v};UDim2={fromScale=v}
Enum=setmetatable({},{__index=function()return {}end})
Instance={new=function(kind)local p={SetAttribute=function(o,k,v)o[k]=v end,Destroy=function(o)o.dead=true end};if kind=='Part' then table.insert(parts,p) end;return p end}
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
for _,n in ipairs({'StickerBook','StickerServer'}) do assert(loadfile(''..n..'.lua'))end
parts={}
local m,fill=B.build({},v(),{stands=4,lights=2,screen=1,shop=2},{rating=55,clubName="FCG",ownerName="Mark",record={played=0,won=0,drawn=0,lost=0},kit=D.MY_KIT})
local n=0
for r=55,90 do fill(r);assert(m.Attendance>n); n=m.Attendance; if r==55 or r==75 or r==90 then print(r,n,m.Capacity);check('rating'..r)end end
fill(55)
local left=0
for _,p in ipairs(parts)do if not p.dead and (p.Name=="Fan" or p.Name=="CheerHead") then left=left+1 end end
assert(left==m.Attendance)
