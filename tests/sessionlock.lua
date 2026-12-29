-- SESSION LOCK: leave one server and join another straight away. Two copies of the real StickerServer
-- (different JobIds) share one in-memory store; joins go through the real onJoin.
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
local t=0
os.clock=function()return t end
local T=1797206400
os.time=function()return T+math.floor(t) end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k) if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
mt.__mul=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local function cf(x,y,z)if type(x)=='table' then return x end;return v(x,y,z)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
CFrame={new=cf,Angles=function()return v()end,lookAt=function(a)return a end}
Vector2={new=v}
UDim2={new=v,fromScale=v,fromOffset=v}
Enum=setmetatable({},{__index=function()return {}end})
local function new()
 return setmetatable({SetAttribute=function()end,GetAttribute=function()end,Destroy=function()end,WaitForChild=function(_,k)return k end,
  FireClient=function()end,Connect=function()end,GetChildren=function()return {} end},{__index=function(p,k)if k=="Position"then return rawget(p,"CFrame") end end})
end
Instance={new=new}
local D=dofile('FootballData.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=dofile('MatchEngine.lua'),ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local players={PlayerRemoving=new(),GetPlayerByUserId=function()end,GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
local data={}
local store={GetAsync=function(_,k)return copy(data[k]) end,
 UpdateAsync=function(_,k,fn) local n=fn(copy(data[k])) if n==nil then return nil end data[k]=copy(n) return copy(n) end}
local nonce=0
local onWait -- runs once, the first time a server waits: "meanwhile, the old server..."
task={wait=function(n) t+=n or 0.03 local f=onWait if f then onWait=nil f() end return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() nonce+=1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
modules[stadium]=dofile('StadiumBuilder.lua')
modules.GroundPreview=modules[stadium]
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function()end,GetAttribute=function()end}
local src=io.open('StickerServer.lua'):read('*a')
local head=src:match('^(.-)%-%- JOINING AND LEAVING')
local join=assert(src:match('\n(local function onJoin%(player%).-\nend)\n'),"onJoin found")
local function server(job)
 game={JobId=job,GetService=function(_,k)return services[k] end}
 return assert(load(head..'\nlocal function checkShop() end local function claimPlot() end local function watchKit() end local function claimStreak() end local function achieve() return 0 end local function readSkin() end\nComp=nil Trade={}\n'
  ..join..'\nreturn {join=onJoin,save=saveProfile,p=profiles}'))()
end
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function leave(s,pl) local p=s.p[pl] s.p[pl]=nil s.save(pl,p,true,true) end
local function kid(id) return {Name="Kid"..id,DisplayName="Kid"..id,UserId=id,Parent=true} end

for _,case in ipairs({{"a new player",false,10},{"an old save",true,10},{"after an autosave",true,40}}) do
 local name,old,stay=case[1],case[2],case[3]
 local id=100+checks
 if old then local s,k=server("seed"..id),kid(id) s.join(k) leave(s,k) t+=300 end
 local a,b,ka,kb=server("A"..id),server("B"..id),kid(id),kid(id)
 a.join(ka)
 t+=stay
 if stay>=30 then a.save(ka,a.p[ka],true) t+=5 end -- the 30 s autosave
 a.p[ka].coins=777 a.p[ka].dirty=true
 -- he's in the new server before the old one has done its leave-save
 local left=false
 local function go() if not left then left=true leave(a,ka) end end
 onWait=go
 b.join(kb)
 onWait=nil
 go()
 ok(b.p[kb].coins==777,name..": the new server has what he'd just earned (has "..tostring(b.p[kb].coins)..")")
 b.p[kb].coins=888
 ok(b.save(kb,b.p[kb],true)==true and b.p[kb].canSave,name..": the new session still saves")
 leave(b,kb)
 local c,kc=server("C"..id),kid(id)
 c.join(kc)
 ok(c.p[kc].coins==888,name..": and it's there next time")
 leave(c,kc)
end
do -- a save still on its way when he leaves: it goes in, but the save isn't locked again
 local s,k=server("late"),kid(900) s.join(k)
 local p=s.p[k] leave(s,k)
 ok(data["player_900"].lock==nil,"left: no lock")
 p.coins=4321 p.dirty=true
 ok(s.save(k,p,true)==true and data["player_900"].coins==4321 and data["player_900"].lock==nil,"a late save goes in and doesn't lock it")
end
do -- a rival with a very long name in another alphabet: never cut in the middle of a letter (that can't be saved)
 local long=string.rep("\227\129\130",20)
 data["player_900"].derbies={["5"]={w=1,name=long},["6"]={w=1,name="\227\129"}}
 local s,k=server("name"),kid(900) s.join(k)
 local d=s.p[k].derbies
 ok(utf8.len(d["5"].name)==13 and d["6"].name=="?","a long name is cut between letters")
end
print("PASS session lock: "..checks.." checks, quick server hop as a new player, an old save and after an autosave")
