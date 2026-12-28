-- ACHIEVEMENTS (src/Achievements.lua) on the real StickerServer with in-memory mocks (same stand-ins as tests/playermanager.lua):
-- the list, giant-killer thresholds, every achievement from a crafted result/profile, no double payouts,
-- retro-grant on old saves (one summary), save/load, real matches, packs/upgrades/market/kit, a challenge.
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
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local A=dofile('Achievements.lua')
modules.Achievements=A
modules.Crossbar=dofile('Crossbar.lua')
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,pack=OpenPackRemote.OnServerInvoke,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 upgrade=BuyUpgradeRemote.OnServerInvoke,challenge=challenge,state=stateFor,achieve=achieve,ev=AchievementEvent,ctx=achCtx,Ach=Ach}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
ok(api.Ach==A,"the server found the Achievements module")
local fired={}
api.ev.FireClient=function(_,pl,info) table.insert(fired,{who=pl,info=info}) end
local function count(list,id) local n=0 for _,f in ipairs(list) do if f.info.id==id then n+=1 end end return n end

-- 1. the list
local ids,cats,fun={},{},0
for _,c in ipairs(A.CATEGORIES) do cats[c.id]=true end
for _,a in ipairs(A.LIST) do
	ok(not ids[a.id],"unique id "..a.id) ids[a.id]=true
	ok(cats[a.cat] and A.TIERS[a.tier],"category and tier "..a.id)
	ok(type(a.name)=="string" and #a.name>0 and type(a.about)=="string" and #a.about>0 and type(a.icon)=="string","words "..a.id)
	ok(a.need>=1 and a.coins>=10 and a.coins<=300 and (a.packs or 0)<=1,"reward 10-300 coins, at most a pack "..a.id)
	if a.cat=="fun" then fun+=1 ok(a.coins<=50,"fun ones pay 10-50 "..a.id) else ok(a.coins>=25,"proper ones pay 25+ "..a.id) end
end
ok(#A.LIST>=45 and fun>=15,"about 30 proper + 15 fun: "..#A.LIST.." ("..fun.." fun)")
print("PASS list: "..#A.LIST.." achievements, "..fun.." just for fun")

-- 2. GIANT KILLER thresholds (rating gap at kick-off, a win needed)
ok(A.giantLevel(75,84.9)==0 and A.giantLevel(75,85)==1 and A.giantLevel(75,89.9)==1 and A.giantLevel(75,90)==2 and A.giantLevel(70,95)==2,"gaps: 9.9 none, 10 giant, 15 super")
ok(A.giantLevel(85,75)==0 and A.giantLevel(nil,80)==0,"weaker opponent or no rating: none")
local function result(home,away,events,extra)
	local r={homeGoals=home,awayGoals=away,events=events or {},homeXI={},awayXI={},played={home={},away={}}}
	for k,v in pairs(extra or {}) do r[k]=v end
	return r
end
local function goals(list) -- {side, minute, who, yours}
	local ev={} for _,g in ipairs(list) do table.insert(ev,{kind="goal",side=g[1],minute=g[2],who=g[3] or "X",yours=g[4]}) end return ev
end
local function fresh() return {stats=A.cleanStats(nil),achievements={},coins=0,packs=0,collection={},ground={},record={won=0},history={}} end
local f=fresh()
A.afterMatch(f,{r=result(0,1),mine=70,theirs=90})
ok(f.stats.giantKills==0,"a loss to a giant isn't a giant killed")
A.afterMatch(f,{r=result(1,1),mine=70,theirs=90})
ok(f.stats.giantKills==0,"nor a draw")
local line=A.afterMatch(f,{r=result(2,1),mine=74.6,theirs=85.9})
ok(f.stats.giantKills==1 and f.stats.superGiantKills==0 and line and line:find("rated 86"),"won with an 11.3 gap: GIANT KILLER only: "..tostring(line))
A.afterMatch(f,{r=result(1,0),mine=70.9,theirs=85.9})
ok(f.stats.giantKills==2 and f.stats.superGiantKills==1,"won with a 15.0 gap: SUPER too")
A.afterMatch(f,{r=result(0,1),side="away",mine=60,theirs=80})
ok(f.stats.giantKills==3,"the away side (defending a challenge) can kill a giant too")
print("PASS giant killer thresholds")

-- 3. every achievement from a crafted result or profile
local ctx=api.ctx
local triggered={}
local function earns(id,setup)
	local p=fresh()
	p.me={xp=0}
	setup(p)
	local got=A.check(p,ctx,1000)
	local found=false
	for _,a in ipairs(got) do if a.id==id then found=true end end
	ok(found and p.achievements[id]==1000,"earned "..id)
	triggered[id]=true
	return p
end
local function match(r,info) return function(p) info=info or {} info.r=r A.afterMatch(p,info) end end
earns("first-goal",match(result(1,2,goals({{"home",10}}))))
earns("hat-trick",match(result(3,0,goals({{"home",5,"Bob"},{"home",50,"Bob"},{"home",80,"Bob"}}))))
local p=fresh() A.afterMatch(p,{r=result(2,0,goals({{"home",5,"Bob"},{"home",50,"Tom"}}))}) A.afterMatch(p,{r=result(1,0,goals({{"home",5,"Bob"}}))})
ok(p.stats.hatTricks==0,"3 goals over two matches isn't a hat-trick")
earns("goals-100",function(p) p.stats.goals=99 A.afterMatch(p,{r=result(1,0)}) end)
earns("goals-500",function(p) p.celebs={goals=500} end)
earns("clean-sheet",match(result(0,0)))
earns("brick-wall",function(p) for i=1,10 do A.afterMatch(p,{r=result(1,0)}) end end)
local h=earns("fortress",function(p) for i=1,5 do A.afterMatch(p,{r=result(2,1),atHome=true}) A.afterMatch(p,{r=result(0,1),atHome=false}) end end)
ok(h.stats.bestHomeWinStreak==5 and h.stats.bestWinStreak==1,"away results don't break a home run")
p=fresh() for i=1,4 do A.afterMatch(p,{r=result(1,0),atHome=true}) end A.afterMatch(p,{r=result(1,1),atHome=true}) A.afterMatch(p,{r=result(1,0),atHome=true}) A.check(p,ctx)
ok(p.stats.bestHomeWinStreak==4 and p.stats.homeWinStreak==1 and not p.achievements.fortress,"a home draw breaks it")
earns("first-win",match(result(1,0)))
earns("on-a-roll",function(p) for i=1,5 do A.afterMatch(p,{r=result(1,0)}) end end)
p=fresh() for i=1,4 do A.afterMatch(p,{r=result(1,0)}) end A.afterMatch(p,{r=result(0,0)}) A.check(p,ctx)
ok(not p.achievements["on-a-roll"] and p.stats.winStreak==0,"4 wins and a draw: not yet")
earns("thrashing",match(result(6,1)))
p=fresh() A.afterMatch(p,{r=result(5,1)}) ok(p.stats.thrashings==0,"a 4-goal win isn't a thrashing")
earns("comeback",match(result(3,2,goals({{"away",10},{"away",20},{"home",30},{"home",60},{"home",88}}))))
p=fresh() A.afterMatch(p,{r=result(2,1,goals({{"away",10},{"home",30},{"home",60}}))}) ok(p.stats.comebacks==0,"1 down isn't a comeback")
earns("last-gasp",match(result(2,1,goals({{"home",10},{"away",30},{"home",86}}))))
p=fresh() A.afterMatch(p,{r=result(3,1,goals({{"home",10},{"away",30},{"home",40},{"home",89}}))}) ok(p.stats.lastGasps==0,"a late goal that wasn't the winner doesn't count")
earns("giant-killer",match(result(1,0),{mine=75,theirs=86}))
earns("super-giant-killer",match(result(1,0),{mine=70,theirs=86}))
earns("stickers-100",function(p) p.collection[D.ALL[1].key]={count=100,shiny=0} end)
earns("stickers-500",function(p) for i=1,250 do p.collection[D.ALL[i].key]={count=2,shiny=0} end end)
earns("stickers-1000",function(p) for i=1,1000 do p.collection[D.ALL[i].key]={count=1,shiny=0} end end)
p=fresh() p.stats.cards=1000 p.collection[D.ALL[1].key]={count=1,shiny=0} A.check(p,ctx) ok(p.achievements["stickers-1000"] and p.stats.cards==1000,"the most ever held counts (spares sold since)")
earns("first-shiny",function(p) p.collection[D.ALL[2].key]={count=1,shiny=1} end)
local g=next(D.gold)
p=fresh() p.collection[D.gold[g].key]={count=1,shiny=1} A.check(p,ctx)
ok(p.achievements["first-gold-star"] and not p.achievements["first-shiny"],"a gold star (comes shiny) isn't your first shiny")
earns("first-legend",function(p) p.collection[D.editions[1].key]={count=1,shiny=0} end)
earns("first-gold-star",function(p) p.collection[D.gold[g].key]={count=1,shiny=1} end)
earns("ground-upgrade",function(p) p.ground={stands=0,lights=1,screen=0,shop=0} end)
earns("max-stands",function(p) p.ground={stands=4,lights=0,screen=0,shop=0} end)
earns("kit-designer",function(p) local s=D.style() s.home=3 p.style=D.style(s) end)
p=fresh() p.style=D.style() A.check(p,ctx) ok(not p.achievements["kit-designer"],"the default kit isn't a design")
earns("club-name",function(p) p.nameText="Wee Rovers" end)
earns("server-cup",function(p) p.trophies={serverCups=1,championsLeagues=0} end)
earns("cl-final",function(p) p.stats.clFinals=1 end)
earns("cl-final",function(p) p.trophies={serverCups=0,championsLeagues=1} end)
earns("derby-win",match(result(2,0),{derby=true}))
earns("derby-10",function(p) p.derbies={["5"]={w=6},["9"]={w=4}} end)
p=fresh() p.derbies=nil A.check(p,ctx) ok(not p.achievements["derby-win"],"no derby record (other branch not merged): nothing, no error")
earns("player-lv5",function(p) p.xp={[D.ALL[3].key]=500} end)
earns("me-lv10",function(p) p.me={xp=D.ME_XP_LEVELS[10]} end)
p=fresh() p.me=nil A.check(p,ctx) ok(not p.achievements["me-lv10"],"no player-manager card: nothing, no error")
earns("shots-10",function(p) for i=1,10 do A.afterMatch(p,{r=result(1,0,goals({{"home",20,"Me",true}})),you=true}) end end)
p=fresh() A.afterMatch(p,{r=result(1,0,goals({{"home",20,"Me",true}})),you=false}) ok(p.stats.shotsScored==0,"no your-shot in that match: not counted")
earns("saves-10",function(p) for i=1,10 do A.afterMatch(p,{r=result(0,0,{{kind="save",side="away",minute=30,yours=true}}),you=true}) end end)
-- just for fun
earns("super-sub",match(result(1,0,goals({{"home",70,"Sub"}}),{homeXI={{player={name="Sub"},on=60},{player={name="Starter"},on=0}}})))
p=fresh() A.afterMatch(p,{r=result(1,0,goals({{"home",70,"Starter"}}),{homeXI={{player={name="Starter"},on=0}}})}) ok(p.stats.superSubs==0,"a starter's goal isn't a super sub")
earns("full-house",function(p) p.ground={} for _,u in ipairs(ctx.upgrades) do p.ground[u.id]=u.max end end)
p=fresh() p.ground={stands=4} A.check(p,ctx) ok(p.achievements["max-stands"] and not p.achievements["full-house"],"stands alone isn't a full house")
earns("bench-warmer",match(result(1,0,{},{played={home={{key="X|Y",minutes=90}}}}),{meKey="ME|1"}))
p=fresh() A.afterMatch(p,{r=result(1,0,{},{played={home={{key="ME|1",minutes=90}}}}),meKey="ME|1"}) ok(p.stats.benchWins==0,"he played: no bench warmer")
earns("butterfingers",match(result(2,5)))
earns("bore-draw",match(result(0,0)))
earns("goal-fest",match(result(5,3)))
earns("own-worst-enemy",match(result(0,5)))
p=fresh() A.afterMatch(p,{r=result(1,5)}) ok(p.stats.heavyDefeats==0 and p.stats.butterfingers==1,"1-5 is butterfingers, not own worst enemy")
earns("last-minute-larry",match(result(1,0,goals({{"home",90}}))))
earns("loyal-fan",function(p) p.streak={day=1,count=7} end)
earns("shopaholic",function(p) p.stats.marketBuys=10 end)
earns("pack-rat",function(p) for i=1,100 do A.packOpened(p,{"a","b","c","d","e"}) end end)
earns("snap",function(p) A.packOpened(p,{"a","b","a","c","a"}) end)
p=fresh() A.packOpened(p,{"a","a","b","b","c"}) ok(p.stats.snaps==0,"two pairs isn't snap")
earns("dressed-to-impress",function(p) p.stats.archInKit=1 end)
earns("what-a-save",function(p) A.shotTaken(p,{defend=true,outcome="save",row=2,col=1}) end)
p=fresh() A.shotTaken(p,{defend=true,outcome="save",row=1,col=1}) A.shotTaken(p,{defend=true,outcome="save",row=2,col=3,auto=true}) ok(p.stats.topSaves==0,"low save / stats-decided: no")
earns("cheeky-chip",function(p) A.shotTaken(p,{outcome="goal",row=2,col=2}) end)
earns("yellow-fever",match(result(1,1,{{kind="yellow",side="home"},{kind="yellow",side="home"},{kind="card",card="yellow",side="home"},{kind="yellow",side="away"}})))
earns("zero-to-hero",function(p) p.me={xp=D.ME_XP_LEVELS[30]} end)
for _,a in ipairs(A.LIST) do ok(triggered[a.id],"triggered by a test: "..a.id) end
print("PASS each of the "..#A.LIST.." achievements triggered ("..checks.." checks so far)")

-- 4. no double payouts
p=fresh() p.stats.goals=5 p.coins=0
local got=A.check(p,ctx)
local coinsAfter,packsAfter=p.coins,p.packs
ok(#got==1 and coinsAfter==25,"first goal pays 25 once")
for i=1,5 do ok(#A.check(p,ctx)==0,"nothing new") end
ok(p.coins==coinsAfter and p.packs==packsAfter,"never paid twice")
p=fresh() p.celebs={goals=600} A.check(p,ctx)
ok(p.coins==25+150+300 and p.packs==1,"goal ladder all at once: 475 coins and the Golden Boot pack")
print("PASS no double payouts")

-- 5. the server: retro-grant on an old save, a single summary
local kid={Name="Kid",DisplayName="Kid",UserId=31,Parent=true}
people[31]=kid
local coll={}
for i=1,60 do coll[D.ALL[i].key]={count=2,shiny=i==7 and 1 or 0} end
coll[D.editions[1].key]={count=1,shiny=0}
store["player_31"]={revision="r0",coins=100,packs=0,collection=coll,record={played=9,won=4,drawn=1,lost=4},
	history={{opponent="Linfeeld",scored=2,conceded=0},{opponent="Glenavoid",scored=6,conceded=0},{opponent="Crustaders",scored=0,conceded=1}},
	celebs={goals=23},ground={stands=1,lights=0,screen=0,shop=0},nameText="Wee Rovers",streak={day=0,count=0}}
local pr=api.load(kid)
ok(pr.achRetro==true and pr.stats.cleanSheets==2 and pr.stats.thrashings==1 and pr.stats.goals==23 and pr.stats.winStreak==2,"old save: counters seeded from history and celebrations")
api.p[kid]=pr
fired={}
local before=pr.coins
local n=api.achieve(kid,pr,pr.achRetro)
ok(#fired==1 and fired[1].info.summary and #fired[1].info.list==n,"one summary card, not "..n.." pop-ups")
for _,id in ipairs({"first-goal","clean-sheet","first-win","thrashing","stickers-100","first-shiny","first-legend","ground-upgrade","club-name"}) do ok(pr.achievements[id],"retro "..id) end
ok(not pr.achievements["brick-wall"] and not pr.achievements["max-stands"],"not what the save doesn't prove")
ok(pr.coins-before==fired[1].info.coins and fired[1].info.coins>0,"paid what the summary says: +"..fired[1].info.coins)
local retroCoins,retroN=fired[1].info.coins,n
pr.achRetro=nil
fired={}
ok(api.achieve(kid,pr)==0 and #fired==0,"nothing again")
ok(api.save(kid,pr,true),"saved")
local coinsSaved=pr.coins
local again=api.load(kid)
ok(not again.achRetro,"not an old save any more")
for id,at in pairs(pr.achievements) do ok(again.achievements[id]==at,"kept "..id) end
ok(again.stats.goals==23 and again.stats.cleanSheets==2,"stats kept")
ok(api.achieve(kid,again)==0 and again.coins==coinsSaved,"rejoin: no double payout")
local saved=copy(store["player_31"])
store["player_31"].achievements={["first-goal"]="soon",["made-up"]=5,["first-win"]=-1,[7]=3,["clean-sheet"]=1797206400}
store["player_31"].stats={goals="lots",wins=-4,cards=1e12,savesMade=3.7}
local bad=api.load(kid)
ok(bad.achievements["clean-sheet"]==1797206400 and not bad.achievements["first-goal"] and not bad.achievements["made-up"] and not bad.achievements["first-win"],"bad achievement entries dropped")
ok(bad.stats.goals==0 and bad.stats.wins==0 and bad.stats.cards==0 and bad.stats.savesMade==3,"bad stats cleaned")
store["player_31"]=saved
local newKid={Name="New",DisplayName="New",UserId=77,Parent=true}
people[77]=newKid
local np=api.load(newKid)
fired={}
ok(not np.achRetro and api.achieve(newKid,np,np.achRetro)==0 and #fired==0,"new player: nothing to grant")
print("PASS retro grant ("..retroN.." for +"..retroCoins.." coins in one card), save/load, bad saves")

-- 6. real matches through the server: counted at full time, pop-ups fired, state carries progress
api.p[kid]=api.load(kid)
pr=api.p[kid]
fired={}
local function advance(result)
 for _=1,100 do
  assert(result,"match failed to advance")
  if result.tooSoon or result.coinsEarned~=nil then return result end
  if result.pendingShot then result=api.shot(kid,result.pendingShot.defend and {col=1,row=2,timing="good"} or {col=2,row=2,power=0.5})
  elseif result.halfTime then result=api.half(kid,{})
  else result=api.on(kid) end
 end
 error("match never finished")
end
local played0,goals0=pr.record.played,pr.stats.goals
local scoredTotal=0
for i=1,15 do
	t+=46 -- MATCH_COOLDOWN is 45 s
	local first=api.match(kid,D.CLUBS[1 + i%#D.CLUBS].name)
	if pr.live then pr.live.friendly=nil end -- (friendlies count for nothing since 21 Dec: play these as fixtures)
	local out=advance(first)
	scoredTotal+=out.homeGoals
	ok(out.state.achievements and out.state.achievements.total==#A.LIST and out.state.achievements.have["goals-100"]==math.min(100,pr.stats.goals),"state carries progress")
end
ok(pr.record.played==played0+15 and pr.stats.goals==goals0+scoredTotal,"15 matches counted, goals "..scoredTotal)
-- a FRIENDLY (a club picked from PLAY MATCH) pays gate money only: no achievement counters, no missions (21 Dec)
do
	t+=46
	local goalsF,winsF,firedF=pr.stats.goals,pr.stats.wins,#fired
	local missF=pr.missions and table.concat((function() local x={} for k,v in pairs(pr.missions.progress or {}) do x[#x+1]=k.."="..tostring(v) end table.sort(x) return x end)(),",") or ""
	local out=advance(api.match(kid,D.CLUBS[1].name))
	local missF2=pr.missions and table.concat((function() local x={} for k,v in pairs(pr.missions.progress or {}) do x[#x+1]=k.."="..tostring(v) end table.sort(x) return x end)(),",") or ""
	ok(out.coinsEarned~=nil and pr.stats.goals==goalsF and pr.stats.wins==winsF and #fired==firedF,"friendly: no achievement counting or pop-ups")
	ok(missF==missF2,"friendly: no mission progress ("..missF.." / "..missF2..")")
	ok(pr.record.played==played0+16,"friendly still goes in the record")
end
ok(pr.stats.shotsScored+pr.stats.savesMade>0,"your shots/saves counted: scored "..pr.stats.shotsScored..", saves "..pr.stats.savesMade..", chips "..pr.stats.chips..", top saves "..pr.stats.topSaves)
local names={}
for _,f in ipairs(fired) do
	ok(not f.info.summary and A.BY_ID[f.info.id] and pr.achievements[f.info.id] and count(fired,f.info.id)==1,"one pop-up for an earned one: "..tostring(f.info.id))
	table.insert(names,f.info.id)
end
print("PASS 15 real matches: "..#fired.." pop-ups ("..table.concat(names,", ")..")")

-- 7. packs, upgrades, market, kit through the server
fired={}
pr.packs=3
local opened0=pr.stats.packsOpened
api.pack(kid) t+=1 api.pack(kid)
ok(pr.stats.packsOpened==opened0+2,"packs counted")
pr.coins=100000
pr.ground={stands=0,lights=0,screen=0,shop=0}
pr.achievements["ground-upgrade"]=nil
api.upgrade(kid,"stands")
ok(pr.achievements["ground-upgrade"] and count(fired,"ground-upgrade")==1,"first upgrade earned through BuyUpgrade")
for _=1,10 do api.upgrade(kid,"stands") api.upgrade(kid,"lights") api.upgrade(kid,"screen") api.upgrade(kid,"shop") end
ok(pr.achievements["max-stands"] and pr.achievements["full-house"],"stands maxed and FULL HOUSE")
local buys0=pr.stats.marketBuys
local r=api.act(kid,"market") t+=1
local item=r.market.items[#r.market.items]
api.act(kid,"marketBuy",{slot=item.slot,key=item.key}) t+=1
ok(pr.stats.marketBuys==buys0+1,"a market buy counted")
api.act(kid,"marketBuy",{slot=item.slot,key=item.key}) t+=1
ok(pr.stats.marketBuys==buys0+1,"a refused buy isn't counted")
pr.achievements["kit-designer"]=nil
local s=D.style(pr.style) s.home=(s.home % 4)+1 s.away=s.home+4
s.kits=nil
api.act(kid,"style",s) t+=6
ok(pr.achievements["kit-designer"],"kit design earned through ClubAction")
print("PASS packs, upgrades, market, kit through the server")

-- 8. a challenge: both sides counted, the defender as the away side, derbies
local other={Name="Rival",DisplayName="Rival",UserId=32,Parent=true}
people[32]=other
api.p[other]=api.load(other)
local op=api.p[other]
local w0,ow0=pr.stats.derbyWins,op.stats.derbyWins
local g0,og0=pr.stats.goals,op.stats.goals
t+=100
api.challenge(kid,other)
local hs,as=pr.history[1],op.history[1]
ok(pr.stats.goals==g0+hs.scored and op.stats.goals==og0+as.scored,"both sides' goals counted")
ok(pr.stats.derbyWins==w0+(hs.scored>hs.conceded and 1 or 0) and op.stats.derbyWins==ow0+(as.scored>as.conceded and 1 or 0),"derby wins for whoever won")
print("PASS challenge ("..hs.scored.."-"..hs.conceded..")")
-- 9. SOUND: OFF and the crossbar challenge's best are remembered
t+=5 local r=api.act(kid,"mute",true) ok(r.applied and r.message=="" and r.state.mute==true,"sound off") pr.cross.best=4 pr.cross.paid=25
t+=5 ok(api.save(kid,pr,true),"saved") local again=api.load(kid) ok(again.mute==true and again.cross.best==4 and again.cross.paid==25,"remembered")
t+=5 r=api.act(kid,"mute",false) ok(r.state.mute==nil,"and on again")
print("ACHIEVEMENTS: all "..checks.." checks passed")
