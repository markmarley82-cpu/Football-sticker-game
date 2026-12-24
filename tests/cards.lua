-- Evaluate the same joint transforms as the card renderer without Studio.
local D=dofile('FootballData.lua')
local P=dofile('CardPlayer.lua')
P.useShapes(nil) -- the round men made of Roblox's own shapes first; the sculpted ones have their own check below
local C=dofile('ClubCrests.lua')
local mt={}
local function frame(x,y,z,m)
 return setmetatable({X=x,Y=y,Z=z,m=m or {1,0,0,0,1,0,0,0,1}},mt)
end
function mt.__mul(a,b)
 local l,r=a.m,b.m
 local out={}
 for i=0,6,3 do
  for j=1,3 do out[i+j]=l[i+1]*r[j]+l[i+2]*r[j+3]+l[i+3]*r[j+6] end
 end
 local function pos(i)return l[i]*b.X+l[i+1]*b.Y+l[i+2]*b.Z end
 return frame(a.X+pos(1),a.Y+pos(4),a.Z+pos(7),out)
end
local c,s=math.cos,math.sin
CFrame={new=frame,Angles=function(x,y,z)
 return frame(0,0,0,{1,0,0,0,c(x),-s(x),0,s(x),c(x)})*
  frame(0,0,0,{c(y),0,s(y),0,1,0,-s(y),0,c(y)})*
  frame(0,0,0,{c(z),-s(z),0,s(z),c(z),0,0,0,1})
end}
Vector3={new=frame}
local cells={}
for _,club in ipairs(D.CLUBS) do
 local xy=assert(C.cells[club.name],club.name)
 local id=table.concat(xy,'-')
 assert(not cells[id] and xy[2]%256==0 and xy[3]%256==0 and xy[2]<=768 and xy[3]<=768)
 cells[id]=true
end
local parts=0
for _,entry in ipairs(D.ALL) do
 local shape=P.resolve(entry)
 local names={}
 P.geometry(shape,function(name,f,size,rgb)
  assert(size.X>0 and size.Y>0 and size.Z>0)
  assert(f.Z<8 and rgb and rgb[1] and rgb[2] and rgb[3],entry.key)
  names[name]=(names[name] or 0)+1
  parts=parts+1
 end)
 assert(names.Face==1 and names.Eye==2 and names.Boot==2 and names.Ball==1)
 assert((names.Glove or 0)==(entry.player.pos=='GK' and 2 or 0))
end
-- THE ARTWORK'S LOOK (23 Dec): the men on the pitch stay light (at most 80 pieces each with a one-piece crest), every hair style
-- but bald and shaved has hair, and his face is always whole. The phone's plain man gets the same looks from Player.features.
do
 local TINY={Glint=true,Stud=true,Teeth=true,Tongue=true,Dimple=true,Sole=true}
 local most,sum,n=0,0,0
 for _,entry in ipairs(D.ALL) do
  local count,hairs,mouth,brows=0,0,0,0
  local shape=P.resolve(entry,{match=true,pose="stand",ball=false,crest={{0,0,1,1,0}},crestSamples=6})
  P.geometry(shape,function(name)
   if name=="Fringe" or name=="Lock" then hairs+=1 elseif name=="Mouth" or name=="Smile" then mouth+=1 elseif name=="Brow" then brows+=1 end
   if not TINY[name] and name~="Pattern" and name~="Sponsor Logo" then count+=1 end
  end)
  assert(mouth>=1 and brows==2,entry.key.." has a whole face")
  assert((hairs==0)==(shape.style=="bald" or shape.style=="shaved"),entry.key.." hair")
  most=math.max(most,count) sum+=count n+=1
  local f=P.features(entry.player.name,entry.player.look)
  assert(f.skin[1] and f.hair[1] and f.brow[1] and f.style==P.resolve(entry).style or entry.player.appearance,entry.key.." phone looks")
 end
 assert(most<=80,"match man too heavy: "..most)
 print("PASS artwork looks: a match man is "..string.format("%.0f",sum/n).." pieces, "..most.." at most (not counting kit prints)")
end
print('PASS card geometry',#D.ALL,parts,'crest cells',#D.CLUBS)

-- THE ROUNDED PLAYER: only once EVERY shape is uploaded; every name has his whole self made of shapes that exist
do
 local S=dofile('PlayerShapes.lua')
 local missing=0
 for name,m in pairs(S.PARTS) do if m.id=="" then missing+=1 end assert(#m.s==3 and #m.c==3 and m.s[1]>0 and m.s[2]>0 and m.s[3]>0,name) end
 assert(S.ready()==(missing==0),"ready only with every id")
 assert(P.resolve(D.ALL[1]).shapes==nil,"blocks until then")
 for name,m in pairs(S.PARTS) do m.id=name end
 assert(S.ready())
 P.useShapes(S.PARTS)
 local used,most={},0
 for i,entry in ipairs(D.ALL) do
  for _,custom in ipairs({{},{match=true,pose="stand",ball=false}}) do
   local names,count={},0
   local shape=P.resolve(entry,custom)
   P.geometry(shape,function(name,f,size,rgb,round,mesh,real)
    names[name]=(names[name] or 0)+1 count+=1
    assert(size.X>0 and size.Y>0 and size.Z>0 and rgb and rgb[1] and rgb[2] and rgb[3],entry.key)
    if mesh then assert(S.PARTS[mesh] and real.X>0,mesh) used[mesh]=true end
   end)
   assert(names.Face==1 and names.Brow==1 and names.Boot==2 and names.Arm==2 and names.Sock==2 and names.Jersey==1,entry.key)
   assert((names.Crown or 0)==(shape.style=="bald" and 0 or 1) and (names.Mouth or 0)+(names.Smile or 0)==1,entry.key)
   if custom.match then most=math.max(most,count-(names.Pattern or 0)-(names["Sponsor Logo"] or 0)) end
  end
 end
 for name in pairs(S.PARTS) do if not used[name] then print("never used: "..name) end end
 assert(most<=40,"too many pieces: "..most)
 P.useShapes(nil)
 print("PASS rounded player: every name in the book, "..most.." pieces at most in a match (blocks until all the shapes are uploaded; "..missing.." to go)")
end

-- TROPHY PARTY (21 Dec): the whole team in one viewport, the captain lifting the cup, the rest dancing.
-- Stand-ins for the bits of Roblox it uses; the cup must sit over the captain's head between his hands.
do
 mt.__add=function(a,b) return frame(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
 mt.__sub=function(a,b) return frame(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
 mt.__div=function(a,n) return frame(a.X/n,a.Y/n,a.Z/n) end
 local function inverse(f)
  local m=f.m
  local t={m[1],m[4],m[7],m[2],m[5],m[8],m[3],m[6],m[9]}
  local x=-(t[1]*f.X+t[2]*f.Y+t[3]*f.Z)
  local y=-(t[4]*f.X+t[5]*f.Y+t[6]*f.Z)
  local z=-(t[7]*f.X+t[8]*f.Y+t[9]*f.Z)
  return frame(x,y,z,t)
 end
 mt.__index=function(f,k) if k=="Position" then return frame(f.X,f.Y,f.Z) elseif k=="Inverse" then return inverse end end
 local newFrame=frame
 CFrame.new=function(x,y,z,...)
  if type(x)=="table" then return newFrame(x.X,x.Y,x.Z) end
  local r={...}
  if #r==9 then return newFrame(x,y,z,r) end
  return newFrame(x or 0,y or 0,z or 0)
 end
 CFrame.lookAt=function(p) return newFrame(p.X,p.Y,p.Z) end
 Color3={fromRGB=function(r,g,b) return {r,g,b} end}
 Enum={Material={SmoothPlastic=1,Metal=2},PartType={Ball=1,Cylinder=2},MeshType={Sphere=1,Head=2,FileMesh=3}}
 local made={}
 Instance={new=function(kind)
  local o={kind=kind,children={}}
  function o:Destroy() o.dead=true end
  function o:GetPropertyChangedSignal() return {Connect=function() end} end
  made[#made+1]=o
  return o
 end}
 local frames=0
 game={GetService=function() return {RenderStepped={Wait=function() frames+=1 end}} end}
 local view={Parent={},AbsoluteSize=frame(800,400,0)}
 local team={}
 for i=1,11 do team[i]={entry=D.ALL[i*7],custom={}} end
 local cup={{"Gold_Bowl",{2,1,2},{0,1,0,1,0,0,0,1,0,0,0,1},{255,208,74},272,0,1},{"Trim_Base",{2,.3,2},{0,.1,0,1,0,0,0,1,0,0,0,1},{21,58,92},272,0,1}}
 local Cel=dofile('Celebrations.lua')
 -- Reduced Motion: built and posed once, no frames waited
 assert(P.party(view,team,cup,Cel.MOVES,{calm=true})==true,"party builds")
 assert(frames==0,"calm: no animation")
 local model
 for _,o in ipairs(made) do if o.Name=="TrophyParty" then model=o end end
 assert(model and model.Parent==view and view.CurrentCamera,"the model and camera are in the viewport")
 local cupParts,heads,turf={},{},nil
 for _,o in ipairs(made) do
  if o.Parent==model then
   if o.Name=="Gold_Bowl" or o.Name=="Trim_Base" then cupParts[#cupParts+1]=o end
   if o.Name=="Face" then heads[#heads+1]=o end
   if o.Name=="Turf" then turf=o end
  end
 end
 assert(#heads==11,"11 men ("..#heads..")")
 assert(#cupParts==2 and turf,"the cup and the turf")
 local captainHead=heads[1].CFrame
 local bowl=cupParts[1].CFrame
 assert(bowl.Y>captainHead.Y+.5,"the cup is up over his head (cup "..string.format("%.2f",bowl.Y).." head "..string.format("%.2f",captainHead.Y)..")")
 assert(math.abs(bowl.X-captainHead.X)<1 and math.abs(bowl.Z-captainHead.Z)<1.5,"the cup is over the captain, not someone else")
 -- the rest stand behind him, spread out
 for i=2,#heads do assert(heads[i].CFrame.Z<captainHead.Z-1,"man "..i.." behind the captain") end
 -- moving: a few frames, then stop() ends it
 local n=0
 assert(P.party(view,team,cup,Cel.MOVES,{stop=function() n+=1 return n>4 end})==true,"party animates")
 assert(frames==4,"4 frames then stopped ("..frames..")")
 -- nobody / rubbish: false, never an error
 assert(P.party(view,{},cup,Cel.MOVES,{calm=true})==false and P.party(view,nil,cup,nil,{calm=true})==false,"no team = false")
 assert(P.party(view,{team[1]},nil,nil,{calm=true})==true,"no cup or dances still builds")
 print('PASS trophy party: 11 men, cup over the captain\'s head, the rest behind, calm and animated, empty team refused')
end
