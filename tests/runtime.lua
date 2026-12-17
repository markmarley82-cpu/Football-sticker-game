math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.atan2=math.atan2 or math.atan
local t=0
os.clock=function()return t end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k)
 if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end
 if k=='Lerp' then return function(o,b,f)return v(o.X*(1-f)+f*b.X,o.Y*(1-f)+f*b.Y,o.Z*(1-f)+f*b.Z)end end
 if k=='Position' then return a end
end
local function cf(x,y,z)if type(x)=='table' then return x end;return v(x,y,z)end
mt.__mul=function(a,b)
 local f,g=a.yaw or 0,a.tilt or 0
 local y=b.Y*math.cos(g)-b.Z*math.sin(g)
 local z=b.Z*math.cos(g)+b.Y*math.sin(g)
 local c=v(a.X+math.cos(f)*b.X+math.sin(f)*z,a.Y+y,a.Z+math.cos(f)*z-math.sin(f)*b.X)
 c.yaw=f+(b.yaw or 0);c.tilt=g+(b.tilt or 0);return c
end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
CFrame={new=cf,Angles=function(x,y,z)local a=v();a.yaw=y;a.tilt=x;return a end,lookAt=function(a,b)a.target=b;return a end}
Vector2={new=v};UDim2={fromScale=v,fromOffset=v}
Enum=setmetatable({},{__index=function()return {}end})
local all,parts,cam={},{}
local function new(kind)
 local o={SetAttribute=function(self,k,val)self[k]=val end,GetAttribute=function(self,k)return self[k]end,Destroy=function(o)o.dead=true end,WaitForChild=function(self,k)return k end,FireClient=function()end,Connect=function()end}
 all[#all+1]=o
 function o:GetChildren() local list={};for _,p in ipairs(all)do if p.Parent==self then list[#list+1]=p end end;return list end
 if kind=="Camera" then cam=o end
 if kind=="Part" then parts[#parts+1]=o end
 return setmetatable(o,{__index=function(p,k)if k=="Position"then return p.CFrame end end})
end
Instance={new=new}
local D=dofile('FootballData.lua')
local E=dofile('MatchEngine.lua')
local B=dofile('StadiumBuilder.lua')
local S=dofile('Season.lua')
local modules={FootballData=D,Season=S,MatchEngine=E,GroundPreview=B}
local stadium=new();function stadium:Clone()return new()end;modules[stadium]=B
function require(k)return assert(modules[k],tostring(k))end
local people={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end}
local store={}
function store:GetAsync(k)return self[k] end
function store:SetAsync(k,val)self[k]=val end
local storage=new()
local services={Players=players,DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={}
local server=io.open('StickerServer.lua'):read('*a'):match('^(.-)%-%- JOINING AND LEAVING')
local api=assert(load(server..'\nreturn {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,pack=OpenPackRemote.OnServerInvoke,match=PlayMatchRemote.OnServerInvoke,team=SetTeamRemote.OnServerInvoke}'))()
for i=1,2 do
 local p={Name="Test"..i,DisplayName="Coach"..i,UserId=i}
 people[i]=p;api.p[p]=api.load(p)
end
local a,b=people[1],people[2]
local function act(p,k,v)t=t+1;return api.act(p,k,v)end
local x,y=D.ALL[1].key,D.ALL[2].key
api.p[a].collection[x]={count=2,shiny=1}
api.p[b].collection[y]={count=2,shiny=0}
assert(act(a,'post',x).mine==x);assert(act(b,'post',y).mine==y)
local req={id=2,give=x,take=y}
local accept={id=1,give=y,take=x}
act(b,'accept',accept);assert(not api.p[b].collection[x])
act(a,'request',req);act(b,'accept',accept);act(b,'accept',accept)
assert(api.p[a].collection[x].count==1 and api.p[a].collection[x].shiny==1 and api.p[b].collection[x].count==1)
assert(not act(a,'post',x).mine)
api.p[a].coins=500
for j=1,12 do act(a,'train') end
assert(api.p[a].season.youth==12)
assert(api.team(a,"4-4-2",nil))
assert(#api.pack(a).cards==5)
local result
for i=1,5 do t=t+100;result=api.match(a,'','league');assert(result.events)end
assert(api.p[a].season.round==6)
api.save(a,api.p[a],true)
local restored=api.load(a)
assert(restored.season.round==6 and restored.season.youth==12)
for key,rec in pairs(api.p[a].collection) do
 assert(restored.collection[key].count==rec.count and restored.collection[key].shiny==rec.shiny)
end
print("PASS trade, forged acceptance rejected, replay rejected, academy, team, pack, season, mock save")
local md=dofile('MatchDay.lua')
local goal
for i=1,60 do
 t=t+100;result=api.match(a,D.CLUBS[2].name)
 for _,e in ipairs(result.events) do if e.kind=='goal' and e.side=='home' and e.passer~=e.shooter then goal=e;break end end
 if goal then break end
end
assert(goal)
local frame=0
local function emit()
 t=t+1/20
 frame=frame+1
 assert(cam.CFrame and cam.CFrame.target)
end
services.RunService={RenderStepped={Wait=emit}}
for _,weather in ipairs({'SUN','RAIN','SNOW','NIGHT'})do
 parts={};all={}
 result.state.ground={stands=3,shop=2,lights=2,screen=1}
 result.weather=weather
 local live=md.start(new(),result,{})
 live.enter()
 live.minute(1,'home',.6)
 live.shot(goal,false,false)
 live.shot(goal,false,true)
 live.finish('1-0')
 for _,e in ipairs(result.events)do if e.kind=='save' or e.kind=='miss' then live.shot(e,true,false)end end
end
print('PASS weather playback, replay',frame,goal.shooter,goal.minute)
