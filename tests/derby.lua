-- DERBY MATCHES: the real StickerServer and FootballData with in-memory mocks (same harness as
-- playermanager.lua). Every challenge between two players is a derby: the winner's match coins
-- are doubled (the defender gets double a normal win instead of +15), at most 5 times a UTC day
-- per pair, a draw pays as normal, records per pair are saved, the host crowd fills right up.
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(2412)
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
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end,
 GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local store={}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
local delayed={}
task={wait=function(n) return n or 0.03 end,delay=function(s,f) table.insert(delayed,{s=s,f=f}) end,spawn=function(f,...) f(...) end}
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
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,challenge=challenge,state=stateFor,myTeam=myTeamForMatch,
 strength=strength,fills=fillSeats,grounds=groundModel,result=ChallengeResultEvent,notice=NoticeEvent,feedSeconds=feedSeconds,
 cleanDerbies=cleanDerbies}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end

-- two brothers on the same server
for i=1,2 do
 local p={Name="Bro"..i,DisplayName="Bro"..i,UserId=100+i}
 people[100+i]=p
 api.p[p]=api.load(p)
end
local a,b=people[101],people[102]
local pa,pb=api.p[a],api.p[b]
local sent,notices
api.result.FireClient=function(_,who,res) assert(who==a,"result to the challenger") sent=res end
api.notice.FireClient=function(_,who,msg) notices[who]=notices[who] or {} table.insert(notices[who],msg) end
-- the host ground: a mock fill and model, so the derby crowd can be watched
local fills={}
-- (sign text is set on a stub; no big screen, so the crowd timer can't lean on broadcast)
local stub={} stub.FindFirstChild=function(self,k) return stub end
local model={SetAttribute=function(self,k,x) self[k]=x end,GetAttribute=function(self,k) return self[k] end,
 FindFirstChild=function(_,k) if k=="BigScreen" then return nil end return stub end}
api.grounds[b]=model
api.fills[b]=function(rating) table.insert(fills,rating) end

local function day() return math.floor(T/86400) end
local function challenge()
 t+=100
 sent,notices,fills,delayed=nil,{},{},{}
 local ca,cb=pa.coins,pb.coins
 api.challenge(a,b)
 assert(sent,"challenge sent a result")
 return sent,pa.coins-ca,pb.coins-cb
end
local function winCoins(g) return 10+30+5*g end

-- 1. Pay: challenger win doubled, defender win doubled (not +15), draw normal; 5 doubles a day per pair
local seen={challenger=0,defender=0,draw=0}
local doubledToday=0
local today=day()
local cappedSeen={challenger=false,defender=false}
local runs=0
while (seen.challenger<3 or seen.defender<3 or seen.draw<2 or not cappedSeen.challenger or not cappedSeen.defender) and runs<400 do
 runs+=1
 -- swap teams a bit so both sides win sometimes: the defender's lads get rested by alternating days
 if doubledToday>=5 and cappedSeen.challenger and cappedSeen.defender then
  T+=86400 doubledToday=0 cappedSeen={challenger=false,defender=false}
 end
 if day()~=today then today=day() doubledToday=0 end
 local before={w=pa.derbies["102"] and pa.derbies["102"].w or 0}
 local res,dA,dB=challenge()
 local h,w=res.homeGoals,res.awayGoals
 ok(res.derby and res.derby.title==("DERBY DAY: "..pa.clubName.." v "..pb.clubName),"derby title: "..tostring(res.derby and res.derby.title))
 ok(res.challenge,"still a challenge")
 if h>w then
  seen.challenger+=1
  if doubledToday<5 then
   ok(dA==2*winCoins(h) and res.coinsEarned==dA,string.format("challenger derby win doubled: %d for %d goals",dA,h))
   ok(res.derby.doubled and res.derby.won and res.derbyNews:find("DERBY WINNER"),"challenger told DERBY WINNER")
   doubledToday+=1
  else
   ok(dA==winCoins(h) and res.coinsEarned==dA,"capped: challenger normal pay "..dA)
   ok(not res.derby.doubled and res.derby.capped and res.derbyNews:find("used up for today") and res.derbyNews:find("Bro2"),"capped notice: "..tostring(res.derbyNews))
   cappedSeen.challenger=true
  end
  ok(dB==0,"defender lost: nothing")
 elseif w>h then
  seen.defender+=1
  ok(dA==10+5*h and res.coinsEarned==dA,"challenger lost: normal pay")
  local said=table.concat(notices[b] or {},"|")
  if doubledToday<5 then
   ok(dB==2*winCoins(w),string.format("defender derby win: double a normal win (%d for %d goals), not +15",dB,w))
   ok(said:find("DERBY WINNER! Double coins") and said:find("DERBY DAY!"),"defender notice: "..said)
   doubledToday+=1
  else
   ok(dB==15,"capped: defender back to the normal +15, got "..dB)
   ok(said:find("used up for today") and said:find("Bro1"),"defender capped notice: "..said)
   cappedSeen.defender=true
  end
 else
  seen.draw+=1
  ok(dA==20+5*h and res.coinsEarned==dA,"draw: challenger normal pay "..dA)
  ok(dB==15,"draw: defender normal +15")
  ok(res.derbyNews==nil and not res.derby.doubled,"draw: no derby news")
 end
 -- both saves agree on today's count
 local da,db=pa.derbies["102"],pb.derbies["101"]
 ok(da.doubles==db.doubles and da.day==db.day,"pair count agrees")
 ok(da.doubles==doubledToday or da.day~=day(),"doubles counted: "..da.doubles.." v "..doubledToday)
 ok(da.doubles<=5,"never more than 5 a day")
 -- crowd: full for the derby, then back to normal when the big screen is done
 ok(fills[1]==100 and model.Derby==true,"host crowd full and Derby on")
 ok(#delayed==1 and delayed[1].s==api.feedSeconds({events=res.events},true),"crowd back after the feed: "..tostring(delayed[1] and delayed[1].s))
 delayed[1].f()
 ok(fills[2]==api.strength(api.myTeam(pb).lineup) and model.Derby==nil,"crowd back to normal")
 -- the record
 ok(da.w==db.l and da.l==db.w and da.d==db.d,"records mirror")
 ok(res.derby.record.w==da.w and res.derby.record.d==da.d and res.derby.record.l==da.l,"record in the result")
 ok(res.state.coins==pa.coins,"state carries the derby coins")
end
ok(seen.challenger>=3 and seen.defender>=3 and seen.draw>=2 and cappedSeen.challenger and cappedSeen.defender,
 string.format("all outcomes seen in %d derbies: %d/%d/%d",runs,seen.challenger,seen.defender,seen.draw))
print(string.format("PASS pay: %d derbies (%d challenger wins, %d defender wins, %d draws), doubles capped at 5 a day both ways",
 runs,seen.challenger,seen.defender,seen.draw))

-- 2. a newer derby keeps the crowd full: the older one's timer leaves it alone
t+=100 fills,delayed={},{}
api.challenge(a,b)
local first=delayed[1]
t+=100 delayed={}
api.challenge(a,b)
local nfills=#fills
first.f()
ok(#fills==nfills and model.Derby==true,"an older derby's timer doesn't empty a newer derby's crowd")
delayed[1].f()
ok(model.Derby==nil,"the newer one's timer does")
print("PASS crowd: full during the derby, normal after, overlapping derbies")

-- 3. the record: saved, loaded, in the state (Club screen line and prompt)
local da=pa.derbies["102"]
local s=api.state(pa)
ok(s.derby.rival and s.derby.rival.name=="Bro2" and s.derby.rival.w==da.w and s.derby.rival.l==da.l,"Club screen rival")
ok(s.derby.records["102"].d==da.d,"prompt records")
ok(pa.lastRival=="102" and pb.lastRival=="101","last rival both ways")
pa.canSave,pb.canSave=true,true
api.save(a,pa,true) api.save(b,pb,true)
local back=api.load(a)
ok(back.derbies["102"].w==da.w and back.derbies["102"].d==da.d and back.derbies["102"].l==da.l and back.derbies["102"].doubles==da.doubles
 and back.derbies["102"].name=="Bro2" and back.lastRival=="102","saved and loaded")
-- the daily count survives a rejoin: still capped today
api.p[a]=back pa=back
local function untilWin()
 for _=1,200 do local res,dA=challenge() if res.homeGoals>res.awayGoals then return res,dA end end
 error("no win")
end
-- fill today's 5, then rejoin, then a win still pays normal
T+=86400
local n=0
while n<5 do
 local res=challenge()
 if res.homeGoals~=res.awayGoals then n+=1 end
end
ok(pa.derbies["102"].doubles==5,"5 used")
api.save(a,pa,true)
api.p[a]=api.load(a) pa=api.p[a]
local res,dA=untilWin()
ok(dA==winCoins(res.homeGoals) and res.derby.capped,"still capped after rejoining")
T+=86400
res,dA=untilWin()
ok(dA==2*winCoins(res.homeGoals),"a new day: double again")
-- bad saves
local d,last=api.cleanDerbies({["102"]={w=-3,d="x",l=2.7,name=5},bad={w=1},[7]={w=1},["9"]="no"},"999")
ok(d["102"].w==0 and d["102"].d==0 and d["102"].l==2 and d["102"].name=="?" and d.bad==nil and d[7]==nil and d["9"]==nil and last==nil,"bad save cleaned")
local old=store["player_101"] old.derbies=nil old.lastRival=nil
local o=api.load(a)
ok(next(o.derbies)==nil and o.lastRival==nil and api.state(o).derby.rival==nil,"old save: no derbies, no Club line")
print("PASS record: saved, loaded, Club screen and prompt state, cap survives a rejoin, new day, bad/old saves")
print("PASS derby: "..checks.." checks")
