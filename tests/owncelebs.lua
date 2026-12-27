-- A PLAYER'S OWN CELEBRATION (10 goals for you and you pick one that's only his), on the real StickerServer with
-- in-memory mocks (same stand-ins as tests/missions.lua).
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(4411)
local t=0
os.clock=function()return t end
local T=1797206400
os.time=function()return T end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k) if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
local function cf(x,y,z)if type(x)=='table' then return x end;return v(x,y,z)end
mt.__mul=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
CFrame={new=cf,Angles=function()return v()end,lookAt=function(a)return a end}
Vector2={new=v}
local umt={}
local function udim2(xs,xo,ys,yo) return setmetatable({X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}},umt) end
UDim2={new=udim2,fromScale=function(x,y)return udim2(x,0,y,0)end,fromOffset=function(x,y)return udim2(0,x,0,y)end}
Enum=setmetatable({},{__index=function()return {}end})
local all={}
local function new()
 local o={SetAttribute=function(self,k,val)self[k]=val end,GetAttribute=function(self,k)return self[k]end,Destroy=function(o)o.dead=true end,WaitForChild=function(self,k)return k end,FireClient=function()end,Connect=function()end}
 all[#all+1]=o
 function o:GetChildren() local list={};for _,p in ipairs(all)do if p.Parent==self then list[#list+1]=p end end;return list end
 return setmetatable(o,{__index=function(p,k)if k=="Position"then return p.CFrame end end})
end
Instance={new=new}
local D=dofile('FootballData.lua')
local E=dofile('MatchEngine.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=E,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local people={}
local headColour={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end,
 GetHumanoidDescriptionFromUserId=function(_,id)
  if not headColour[id] then error("no avatar") end
  local c=headColour[id]
  return {HeadColor={R=c[1]/255,G=c[2]/255,B=c[3]/255}}
 end}
local store={}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
task={wait=function(n) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={FindFirstChild=function() return true end,SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
-- (no Achievements module here, so every coin can be accounted for; tests/achievements.lua covers that module)
modules.Missions=dofile('Missions.lua')
modules.Celebrations=dofile('Celebrations.lua')
modules.HallOfFame=dofile('HallOfFame.lua')
modules.HallOfFame.submit=function() end -- (no whole-game boards here)
local M=modules.Missions
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,pack=OpenPackRemote.OnServerInvoke,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 team=SetTeamRemote.OnServerInvoke,challenge=challenge,state=stateFor,ev=AchievementEvent,Missions=Missions,Ach=Ach}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
ok(api.Missions==M,"the server found the Missions module")
ok(api.Ach==nil,"no Achievements module in this test")
local fired={}
api.ev.FireClient=function(_,pl,info) table.insert(fired,{who=pl,info=info}) end

local C=modules.Celebrations
api.ev.FireClient=function() end
local kid={Name="Kid",DisplayName="Kid",UserId=31,Parent=true}
people[31]=kid
api.p[kid]=api.load(kid)
local pr=api.p[kid]
local function act(key,move) t+=5 return api.act(kid,"celebHis",{key=key,move=move}) end
local mine={}
for _,k in ipairs(pr.team.slots) do if D.BY_KEY[k].player.pos~="GK" then mine[#mine+1]=k end end
local a,b=mine[1],mine[2]

-- 1. ten goals, not nine; any move, unlocked or not; his alone
pr.hall=pr.hall or modules.HallOfFame.clean(nil)
pr.hall.goals[a]=9
local locked
for _,mv in ipairs(C.MOVES) do if not pr.celebs.owned[mv.key] then locked=mv.key break end end
ok(not act(a,locked).applied and next(pr.celebs.his)==nil,"9 goals: not yet")
pr.hall.goals[a],pr.hall.goals[b]=10,12
local owned0=0 for _ in pairs(pr.celebs.owned) do owned0+=1 end
ok(act(a,locked).applied and pr.celebs.his[a]==locked,"10 goals: any move, even one the team hasn't unlocked")
local n=0 for _ in pairs(pr.celebs.owned) do n+=1 end
ok(n==owned0 and pr.celebs.pick~=locked,"the team's own set and pick are as they were")
ok(not act(b,locked).applied and pr.celebs.his[b]==nil,"nobody else can have his")
ok(act(b,"fist-pump").applied,"but another one is fine")
ok(not act(b,C.FINALE.key).applied and pr.celebs.his[b]=="fist-pump","not the grand finale")
for _,bad in ipairs({5,"nope",{},true}) do ok(not act(b,bad).applied and pr.celebs.his[b]=="fist-pump","rubbish refused") end
t+=5 ok(not api.act(kid,"celebHis","x").applied,"rubbish refused") t+=5 ok(not api.act(kid,"celebHis",nil).applied,"nothing refused")
local notMine
for k,e in pairs(D.BY_KEY) do if not e.starter and not e.me and not pr.collection[k] then notMine=k break end end
pr.hall.goals[notMine]=50
ok(not act(notMine,"knee-slide").applied,"not your player")
ok(api.state(pr).celebs.his[a]==locked and api.state(pr).celebs.hisGoals==10,"the screen is told")
-- somebody sold: his move is free again, and isn't doubled if he comes back
pr.collection[notMine]={count=1,shiny=0}
ok(act(notMine,"knee-slide").applied,"yours now")
pr.collection[notMine]=nil
ok(api.state(pr).celebs.his[notMine]==nil,"sold: not listed")
ok(act(b,"knee-slide").applied and pr.celebs.his[notMine]==nil,"so another man can have it, for good")
ok(act(b,false).applied and pr.celebs.his[b]==nil,"back to the team's")

-- 2. kept in the save; bad saves cleaned; old saves fine
api.save(kid,pr,true)
ok(api.load(kid).celebs.his[a]==locked,"saved and loaded")
local saved=store["player_31"]
saved.celebs.his={[a]="no-such-move",[b]=C.FINALE.key,[5]="knee-slide",x=7}
ok(next(api.load(kid).celebs.his)==nil,"a bad save is cleaned")
saved.celebs.his=nil
ok(next(api.load(kid).celebs.his)==nil,"an old save has none")
print("PASS his own celebration: 10 goals, any move, only his, saved")

-- 3. real matches: the full-time line comes at his 10th goal, once, and never for a friendly
local function match(friendly)
	t+=46
	local r=api.match(kid,D.CLUBS[1].name)
	if pr.live then pr.live.friendly=friendly end
	for _=1,200 do
		if r.coinsEarned~=nil then return r end
		local ps=r.pendingShot
		if ps and ps.choice then r=api.shot(kid,nil)
		elseif ps and ps.defend then r=api.shot(kid,{col=2,row=1,timing="good"})
		elseif ps then r=api.shot(kid,{col=1,row=1,power=(ps.sweet[1]+ps.sweet[2])/2})
		elseif r.halfTime then r=api.half(kid,{})
		else r=api.on(kid) end
	end
	error("match never finished")
end
local lines,friendlies=0,0
for i=1,24 do
	local before={}
	for _,k in ipairs(mine) do pr.hall.goals[k]=9 end
	for k in pairs(pr.injuries or {}) do pr.injuries[k]=nil end
	local friendly=i%4==0
	local r=match(friendly or nil)
	local said=r.celebNews or ""
	local want=0
	for _,k in ipairs(mine) do
		if (pr.hall.goals[k] or 0)>=10 then
			want+=1
			ok(said:find(D.BY_KEY[k].player.name.." has 10 goals: pick his OWN celebration!",1,true),"told about "..D.BY_KEY[k].player.name..": "..said)
		end
	end
	if friendly then friendlies+=1 ok(want==0 and not said:find("OWN",1,true),"a friendly doesn't count") end
	ok(select(2,said:gsub("OWN celebration",""))==want,"one line each, nobody else: "..said)
	lines+=want
end
ok(lines>=5,"it came up in real matches ("..lines..")")
for _,k in ipairs(mine) do pr.hall.goals[k]=10 end
ok(not (match().celebNews or ""):find("OWN",1,true),"only the once")
print("PASS told at his 10th goal in "..lines.." cases, none from "..friendlies.." friendlies")

-- the red trail: 50 goals for the club, and he's still yours
pr.hall.goals[a]=49 pr.hall.goals[b]=0
ok(not (match(true).topScorers or {})[D.BY_KEY[a].player.name],"49 goals: no trail")
pr.hall.goals[a]=50 pr.hall.goals[notMine]=80
local hot=match(true).topScorers
ok(hot and hot[D.BY_KEY[a].player.name]==true and not hot[D.BY_KEY[b].player.name] and not hot[D.BY_KEY[notMine].player.name],"50 goals: his trail, nobody else's")
print("PASS a top scorer's trail: 50 goals, only yours")

-- 4. the match view picks his move, or the team's for everybody else
local book=io.open('StickerBook.lua'):read('*a')
local code=assert(book:match("(function screens%.celebOf.-\nend)\n"))
local nameA,nameB=D.BY_KEY[a].player.name,D.BY_KEY[b].player.name
local celebOf=assert(load("local screens,manager,Data=... "..code.." return screens.celebOf"))({},{celebs={pick="team",his={[a]="his"}}},D)
ok(celebOf(nameA,{{name=nameA,key=a}})=="his" and celebOf(nameA)=="his","he does his own")
ok(celebOf(nameB,{{name=nameB,key=b}})=="team","another man does the team's")
ok(celebOf(nameA,{{name=nameA,key="another-card"}})=="team","another card of the same man does the team's")
print("OWN CELEBRATIONS: all "..checks.." checks passed")
