-- Evaluate the same joint transforms as the card renderer without Studio.
local D=dofile('FootballData.lua')
local P=dofile('CardPlayer.lua')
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
print('PASS card geometry',#D.ALL,parts,'crest cells',#D.CLUBS)
