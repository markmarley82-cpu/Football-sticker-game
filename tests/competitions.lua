-- Competitions: server cups and the weekly Champions League, with in-memory Roblox and DataStore mocks.
-- Drives the real StickerServer (saving, matches) and src/Competitions.lua (no Studio, no real DataStores).
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.atan2=math.atan2 or math.atan
math.randomseed(9214)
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
Vector2={new=v}
local umt={}
local function udim2(xs,xo,ys,yo) return setmetatable({X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}},umt) end
function umt.__add(a,b) return udim2(a.X.Scale+b.X.Scale,a.X.Offset+b.X.Offset,a.Y.Scale+b.Y.Scale,a.Y.Offset+b.Y.Offset) end
UDim2={new=udim2,fromScale=function(x,y)return udim2(x,0,y,0)end,fromOffset=function(x,y)return udim2(0,x,0,y)end}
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
local S=dofile('Season.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=S,MatchEngine=E,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end;
function require(k)return assert(modules[k],tostring(k))end
local people={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end}
-- ===== competitions test (scratch, not in the repo) =====
local function copy(v)
 if type(v)~="table" then return v end
 local t={}
 for k,x in pairs(v) do t[k]=copy(x) end
 return t
end
local stores={}
local failGet, failUpdate=false,false
local function namedStore(name)
 if stores[name] then return stores[name] end
 local s={data={},name=name}
 function s:GetAsync(k) if failGet then error("simulated read failure") end return copy(self.data[k]) end
 function s:SetAsync(k,v) self.data[k]=copy(v) end
 function s:UpdateAsync(k,fn)
  if failUpdate then error("simulated write failure") end
  local nv=fn(copy(self.data[k]))
  if nv==nil then return nil end
  self.data[k]=copy(nv)
  return copy(nv)
 end
 stores[name]=s
 return s
end
local ordered={}
local function orderedStore(name,scope)
 local key=name.."/"..scope
 if ordered[key] then return ordered[key] end
 local s={data={}}
 function s:SetAsync(k,v) assert(type(v)=="number" and v%1==0,"ordered values must be whole numbers") self.data[k]=v end
 function s:GetSortedAsync(asc,n)
  local list={}
  for k,v in pairs(self.data) do table.insert(list,{key=k,value=v}) end
  table.sort(list,function(a,b) if a.value~=b.value then return a.value>b.value end return a.key<b.key end)
  while #list>n do table.remove(list) end
  return {GetCurrentPage=function() return list end}
 end
 ordered[key]=s
 return s
end
local people,order={},{}
local nonce=0
local T=1797206400+3600 -- Monday 14 Dec 2026, 01:00 UTC
os.time=function() return T end
local clock=0
os.clock=function() return clock end
task={wait=function(n) clock=clock+(n or 0.03) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
local warnings={}
warn=function(m) table.insert(warnings,tostring(m)) end
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end,
 GetPlayers=function() local l={} for _,id in ipairs(order) do if people[id] then table.insert(l,people[id]) end end return l end}
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local DSS={GetDataStore=function(_,name) return namedStore(name) end,GetOrderedDataStore=function(_,name,scope) return orderedStore(name,scope) end}
local services={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,DataStoreService=DSS,
 ReplicatedStorage=storage,RunService={IsStudio=function() return false end}}
game={GetService=function(_,k)return services[k] end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end,FindFirstChild=function() return nil end}}
local archLog={}
-- StickerServer's own setArch writes these workspace attributes (status last): log each call
workspace={SetAttribute=function(self,k,v) self["@"..k]=v
 if k=="ArchStatus" then table.insert(archLog,{self["@ArchTitle"],self["@ArchHome"],self["@ArchAway"],self["@ArchScore"],v}) end
end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local block=src:match('(%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-%-\n%-%- COMPETITIONS:.-)Players%.PlayerAdded:Connect%(onJoin%)')
assert(block,"competitions block not found")
block=block:gsub("arch = archShow,","arch = archShow, noLoops = true,")
local api=assert(load(server..'\nComp = dofile("Competitions.lua")\n'..block..'\nreturn {Comp=Comp,load=loadProfile,save=saveProfile,p=profiles,playAndPay=playAndPay,match=PlayMatchRemote.OnServerInvoke,fullTime=fullTime,act=ClubAction.OnServerInvoke,remotes=remotes,notice=NoticeEvent,state=StateChanged,teamFromSnapshot=teamFromSnapshot,snapshot=snapshot,challenge=challenge}'))()
local C=api.Comp
assert(C and C.start,"module not loaded")

local notices={}
api.notice.FireClient=function(_,p,msg) notices[p.UserId]=notices[p.UserId] or {} table.insert(notices[p.UserId],msg) end
local news={}
local function find(name) for _,o in ipairs(api.remotes:GetChildren()) do if o.Name==name then return o end end end
local compFn=assert(find("Competition"),"no Competition remote")
local newsEv=assert(find("CompetitionNews"),"no CompetitionNews remote")
local function ask(p,what) return compFn.OnServerInvoke(p,what) end
-- (your own cup ties played live: tests/servercup.lua. Here everyone presses PLAY IT FOR ME)
newsEv.FireClient=function(_,p,info) news[p.UserId]=news[p.UserId] or {} table.insert(news[p.UserId],info) if info.kind=="tie" then ask(p,"tieNo") end end
local checks=0
local function ok(cond,msg) assert(cond,msg) checks+=1 end

-- PURE HELPERS
local ties=C.bracket(8)
ok(#ties==7 and ties[1].size==4 and ties[5].size==2 and ties[7].size==1,"bracket 8")
ok(#C.bracket(4)==3 and C.bracket(4)[3].size==1,"bracket 4")
ok(C.dayOf(1797206400)==0 and C.dayOf(1797379200)==2 and C.dayOf(1797552000)==4 and C.dayOf(1797724800)==6,"days of the week")
ok(C.weekOf(1797811200)==C.weekOf(1797206400)+1 and C.weekOf(1797724800+86399)==C.weekOf(1797206400),"week boundaries (Monday 00:00 UTC)")
for _=1,2000 do local a,b=C.penalties() assert(a~=b) end checks+=1
local cl=C.cleanCL(nil)
local pts=0
for i=1,12 do pts+=C.countMatch(cl,T,2,1) end
ok(cl.points==30 and cl.today==10 and pts==30,"10 matches a day count")
C.countMatch(cl,T+86400,1,1) ok(cl.points==31 and cl.today==1,"next day counts again")
C.countMatch(cl,T+7*86400,1,0) ok(cl.points==3,"new week starts at 0")
local fres={} fres[1]={win="a"} fres[2]={win="a"} fres[3]={win="b"} fres[4]={win="a"} fres[5]={win="a"} fres[6]={win="b"} fres[7]={win="b"}
-- slots 1,3,6,7 won QFs; 1 beat 3 (t5 a); 6 beat 7? t6: sides 6? (t3 winner b=6, t4 winner a=7) win b -> 7; final t7 1 v 7 win b -> 7
ok(C.finishOf(ties,fres,2)=="QF" and C.finishOf(ties,fres,3)=="SF" and C.finishOf(ties,fres,1)=="F" and C.finishOf(ties,fres,7)=="W","how far each got")
print("PASS pure helpers")

-- PLAYERS
local function join(id)
 local p={Name="P"..id,DisplayName="Coach"..id,UserId=id,Parent=true}
 people[id]=p table.insert(order,id)
 api.p[p]=api.load(p)
 C.joined(p,api.p[p])
 return p
end
local function leave(p)
 C.leaving(p,api.p[p])
 api.save(p,api.p[p],true)
 api.p[p]=nil people[p.UserId]=nil p.Parent=nil
end
local p1,p2,p3=join(1),join(2),join(3)
for _,p in ipairs({p1,p2,p3}) do ok(api.p[p].trophies.serverCups==0 and api.p[p].cl.points==0,"new profile has trophies and cl") end

-- SERVER CUP: 3 players -> 4 team cup with one wee club
local r=ask(p1,"start")
ok(r.message:find("open"),"cup started: "..tostring(r.message))
ok(ask(p2,"start").message:find("already"),"only one cup at a time")
ok(news[2] and news[2][1].kind=="cup" and news[3],"everyone told")
local sawSignup=false for _,n in ipairs(news[2]) do if n.kind=="signup" then sawSignup=true end end ok(sawSignup,"signup notice with JOIN")
ok(ask(p2,"go").message:find("at least 2"),"only the starter can start early")
r=ask(p1,"go") ok(r.message:find("at least 2"),"needs 2 to start early")
ok(ask(p2,"join").message:find("in"),"p2 joins")
ok(ask(p2,"join").message:find("already"),"can't join twice")
ok(ask(p3,"join").message:find("in"),"p3 joins")
local view=ask(p1,"cup").cup
ok(view.humans==3 and view.isStarter and view.secs and view.secs>80,"view during sign-ups")
local coins={} for _,p in ipairs({p1,p2,p3}) do coins[p.UserId]=api.p[p].coins end
r=ask(p1,"go")
ok(r.message:find("draw"),"started early")
view=ask(p2,"cup").cup
ok(view.phase=="playing" and #view.bracket==2 and #view.bracket[1].ties==2,"4-team bracket")
local humansRound1=0
for _,t in ipairs(view.bracket[1].ties) do
 local clubs=0
 for _,side in ipairs({t.a,t.b}) do for _,c in ipairs(D.CLUBS) do if c.name==side then clubs+=1 end end end
 if clubs==0 then humansRound1+=1 end
 ok(clubs<=1,"wee club never meets another club in round 1 here")
end
-- p3 leaves mid-cup: his saved team still plays
leave(p3)
clock+=10 C.cupTick()
view=ask(p1,"cup").cup
ok(view.bracket[1].ties[1].score~="" and view.bracket[1].ties[2].score~="","semis played")
ok(view.status:find("Final at League Arch"),"final next: "..view.status)
clock+=20 C.cupTick()
ok(archLog[#archLog][5]=="NEXT FINAL" and archLog[#archLog][1]=="SERVER CUP FINAL","League Arch: NEXT FINAL")
local beforeFinal=#archLog
clock+=30 C.cupTick()
local live,full=0,nil
for i=beforeFinal+1,#archLog do if archLog[i][5]=="LIVE" then live+=1 end if archLog[i][5]=="FULL TIME" then full=archLog[i] end end
ok(live>=1 and full and full[4]~="","League Arch: LIVE then FULL TIME "..tostring(full and full[4]))
local w=ask(p2,"watch").match
ok(w and w.watch and w.events and #w.homeXI==11 and #w.awayXI==11 and w.minute==90 and w.stadium.clubName=="LEAGUE ARCH","final can be watched")
ok(w.winnerName and w.backTo=="CUPS" and w.coinsEarned==0 and not w.halfTime,"watch payload is read-only")
view=ask(p1,"cup").cup
ok(view.phase=="done" and view.status:find("won the Server Cup"),"cup done: "..view.status)
ok(view.bracket[2].ties[1].score~="","final shown after full time")
-- prizes: everyone 30, runner-up +100, winner +300 + pack + trophy
local champ=view.bracket[2].ties[1].win=="a" and view.bracket[2].ties[1].a or view.bracket[2].ties[1].b
local total=0
for _,p in ipairs({p1,p2}) do
 local got=api.p[p].coins-coins[p.UserId]
 ok(got==30 or got==130 or got==330,"cup prize "..got)
 if api.p[p].clubName==champ then ok(got==330 and api.p[p].trophies.serverCups==1,"winner's trophy") end
 ok(api.p[p].classicPacks==(api.p[p].clubName==champ and 1 or 0),"a CLASSIC PACK for the cup winner only")
 total+=got
end
local waiting=stores["Competitions_v4"].data["prize_3"]
ok(waiting and waiting.coins>=30,"left mid-cup: prize waits in the DataStore")
p3=join(3)
ok(api.p[p3].coins>=30 and not next(stores["Competitions_v4"].data["prize_3"]),"prize claimed on rejoin")
if api.p[p3].clubName==champ then ok(api.p[p3].trophies.serverCups==1 and api.p[p3].classicPacks==1,"trophy and CLASSIC PACK given on rejoin") end
-- straight after a cup: refused (CUP_GAP, so two accounts can't farm cup prizes); after the gap it opens
r=ask(p1,"start") ok(r.message:find("Next Server Cup in"),"no new cup straight after one")
clock+=C.CUP_GAP+1
-- a new one can start once the last is done and the gap is over; then 1 player only -> called off
r=ask(p1,"start") ok(r.message:find("open"),"new cup after one's done")
clock+=91 C.cupTick()
ok(notices[1][#notices[1]]:find("Not enough"),"cup with 1 player called off")
-- 5 players -> 8 team cup, played to the end by the clock alone
local p4,p5=join(4),join(5)
ask(p1,"start") for _,p in ipairs({p2,p3,p4,p5}) do ask(p,"join") end
clock+=91 C.cupTick()
view=ask(p1,"cup").cup
ok(#view.bracket==3 and #view.bracket[1].ties==4,"8-team bracket")
for _=1,400 do clock+=0.5 C.cupTick() end
view=ask(p1,"cup").cup
ok(view.phase=="done","8-team cup finished by the clock")
local trophies=0 for _,p in ipairs({p1,p2,p3,p4,p5}) do trophies+=api.p[p].trophies.serverCups end
-- CLASSIC PACK: one per player for his first Server Cup win of the week, never a second that week
for _,p in ipairs({p1,p2,p3,p4,p5}) do
 local pr=api.p[p]
 ok(pr.classicPacks==math.min(1,pr.trophies.serverCups),"classic packs "..pr.classicPacks.." for "..pr.trophies.serverCups.." cup wins this week")
end
do
 -- the weekly cap itself: two cup wins in one week = one CLASSIC PACK; a new week = another
 local pr=api.p[p1]
 local saved,savedWeek=pr.classicPacks,pr.cl.classicCup
 pr.cl.classicCup=-1 pr.classicPacks=0
 C._addPrize(pr,{coins=0,cupClassic=1}) C._addPrize(pr,{coins=0,cupClassic=1})
 ok(pr.classicPacks==1,"two cup wins in a week: one CLASSIC PACK ("..pr.classicPacks..")")
 pr.cl.classicCup-=1
 C._addPrize(pr,{coins=0,cupClassic=1})
 ok(pr.classicPacks==2,"next week's first cup win: another")
 C._addPrize(pr,{coins=0,classicPacks=1})
 ok(pr.classicPacks==3,"a Champions League CLASSIC PACK isn't capped by the cup rule")
 pr.classicPacks,pr.cl.classicCup=saved,savedWeek
 ok(C.cleanCL({classicCup=2900}).classicCup==2900 and C.cleanCL({classicCup="x"}).classicCup==-1,"cl.classicCup saved and cleaned")
end
print("PASS server cups ("..trophies.." trophies so far)")

-- SAVING trophies and cl
local w1=api.p[p1].trophies.serverCups
api.save(p1,api.p[p1],true)
local again=api.load(p1)
ok(again.trophies.serverCups==w1 and again.cl and again.cl.week==api.p[p1].cl.week,"trophies and points saved")
print("PASS save/load")

-- CHAMPIONS LEAGUE POINTS: season fixtures only (season-fixtures branch), 10 a day
local club=D.CLUBS[1]
local week0=C.weekOf(T)
local lines=0
for i=1,3 do -- friendlies (any club from PLAY MATCH): no points
 api.p[p1].lastMatch=-1e9
 local _,out=api.playAndPay(p1,api.p[p1],club,true)
 ok(out.clNews and out.clNews:find("FRIENDLY"),"a friendly says so: "..tostring(out.clNews))
end
ok(api.p[p1].cl.today==0 and api.p[p1].cl.points==0,"friendlies earn no Champions League points")
for i=1,12 do -- season fixtures: PLAY NEXT FIXTURE
 api.p[p1].lastMatch=-1e9
 clock+=1
 local first=api.match(p1,"","next")
 if first and first.noFixture then api.act(p1,"next") clock+=1 first=api.match(p1,"","next") end
 ok(first and first.events,"fixture "..i.." kicked off")
 local _,out=api.fullTime(p1,api.p[p1])
 if out.clNews then lines+=1 end
end
local c1=api.p[p1].cl
ok(c1.week==week0 and c1.today==10,"12 fixtures, 10 counted today: "..c1.today)
local before2=api.p[p2].cl.today
local before1=api.p[p1].cl.today
api.p[p2].lastMatch=-1e9
api.challenge(p2,p1)
ok(api.p[p2].cl.today==before2 and api.p[p1].cl.today==before1,"a challenge isn't a fixture: no points either side")
C.clTick()
local ord=ordered["CLPoints_v4/w"..week0]
ok(ord and ord.data["1"]==c1.points,"points in the OrderedDataStore for this week")
local snap=stores["CLTeams_v4"].data["u1"]
ok(snap and #snap.slots==11 and snap.name==api.p[p1].clubName and #snap.levels==11,"team snapshot saved")
local back=api.teamFromSnapshot(snap)
ok(back and #back.lineup==11 and back.kit and back.crest,"snapshot back into a team")
local cv=ask(p1,"cl").cl
ok(cv.points==c1.points and cv.rank and cv.table and #cv.table>=1 and cv.today==10 and cv.size==0,"CL screen: this week's table, no CL yet")
print("PASS weekly points")

-- EIGHT TEAMS WITH POINTS, then a new week
local ps={p1,p2,p3,p4,p5}
for id=6,9 do table.insert(ps,join(id)) end
for i,p in ipairs(ps) do
 local q=api.p[p]
 q.cl.week=week0 q.cl.points=100-i*5 q.clPointsDirty=true q.clSnapDirty=true q.clSnapAt=-1e9
end
C.clTick()
T=T+7*86400 -- next Monday
local week1=C.weekOf(T)
clock+=400 C.cupTick() -- the old cup's arch time runs out
C.clTick()
local draw=stores["Competitions_v4"].data["cl_"..week1]
ok(draw and draw.size==8 and #draw.seeds==8 and draw.seeds[1].id==1 and draw.seeds[8].id==8,"draw made from last week's top 8")
ok(draw.slots[1]==1 and draw.slots[2]==8 and draw.slots[3]==4 and draw.slots[4]==5,"seeded 1v8, 4v5...")
cv=ask(p1,"cl").cl
ok(cv.myTie and cv.myTie.open and cv.myTie.opponent==api.p[people[8]].clubName,"your tie: seed 1 v seed 8")
local coinsBefore={} for _,p in ipairs(ps) do coinsBefore[p.UserId]=api.p[p].coins end
local played=ask(p1,"clPlay") -- (seed 8 is on this server: he's asked, and presses PLAY IT FOR ME)
ok(played.message:find("Asking") and api.p[p1].live and api.p[p1].live.cupTie,"his tie kicks off: "..tostring(played.message))
ok(ask(people[8],"clPlay").message:find("playing this tie"),"nobody else can start it meanwhile")
local _,fin=api.fullTime(p1,api.p[p1])
ok(fin.backTo=="CL" and fin.competition:find("Champions League") and #fin.homeXI==11 and fin.home==api.p[p1].clubName,"tie played: "..tostring(fin.competition))
draw=stores["Competitions_v4"].data["cl_"..week1]
ok(draw.res.t1 and draw.res.t1.by=="play" and draw.res.t1.who==1,"result kept for both")
clock+=20
ok(ask(people[8],"clPlay").message,"the other side can't play it again")
ok(ask(p1,"clPlay").message,"no second go")
-- a failed save: nothing counts
clock+=20
failUpdate=true
local f=ask(people[4],"clPlay")
failUpdate=false
ok(f.message and f.message:find("Try again") and not api.p[people[4]].live,"failed save: "..tostring(f.message))
ok(not stores["Competitions_v4"].data["cl_"..week1].res.t2,"no result after a failed save")
-- seed 9 isn't in it
ok(ask(people[9],"clPlay").message:find("not in"),"not in it")
-- one seed leaves before the rest are simulated
local p7=people[7]
leave(p7)
-- Wednesday: quarter finals nobody played are simulated
T=T+2*86400
C.clTick()
draw=stores["Competitions_v4"].data["cl_"..week1]
ok(draw.res.t2 and draw.res.t3 and draw.res.t4 and draw.res.t2.by=="sim" and not draw.res.t7,"QFs simulated Wednesday")
-- Sunday: the rest
T=T+4*86400
C.clTick()
draw=stores["Competitions_v4"].data["cl_"..week1]
ok(draw.res.t5 and draw.res.t6 and draw.res.t7,"semis and final done by Sunday")
local ft=archLog[#archLog]
ok(ft[1]=="CHAMPIONS LEAGUE FINAL" and ft[5]=="FULL TIME" and ft[4]~="","League Arch shows the CL final: "..table.concat(ft," | "))
local cups=0
local prizeSeen={}
for _,p in ipairs(ps) do
 if api.p[p] and p.UserId<=8 then
  local got=api.p[p].coins-coinsBefore[p.UserId]
  prizeSeen[got]=(prizeSeen[got] or 0)+1
  ok(got==50 or got==100 or got==200 or got==500,"CL prize "..got.." for "..p.UserId)
  cups+=api.p[p].trophies.championsLeagues
 end
end
C.clTick()
local again2=0 for _,p in ipairs(ps) do if api.p[p] and p.UserId<=8 then again2+=api.p[p].coins-coinsBefore[p.UserId] end end
local first=0 for k,n in pairs(prizeSeen) do first+=k*n end
ok(again2==first,"prizes paid once")
p7=join(7)
ok(table.find(api.p[p7].cl.prized,week1),"seed who was away gets his prize on joining")
cups+=api.p[p7].trophies.championsLeagues
ok(cups==1,"one Champions League trophy")
local classicCL=0
for _,p in ipairs(ps) do
 local pr=api.p[p]
 if pr and p.UserId<=8 and pr.trophies.championsLeagues==1 then classicCL+=1 ok(pr.classicPacks>=1,"CL winner gets a CLASSIC PACK") end
end
if api.p[p7].trophies.championsLeagues==1 then classicCL+=1 ok(api.p[p7].classicPacks>=1,"CL winner gets a CLASSIC PACK, even if he was away") end -- (he rejoined: not in ps)
ok(classicCL==1,"one CL winner with a CLASSIC PACK")
local str="" for k,n in pairs(prizeSeen) do str..=k.."x"..n.." " end
print("PASS Champions League ("..str..")")

-- DataStore trouble: the screen still answers
failGet=true
local cv2=ask(p1,"cl")
failGet=false
ok(cv2 and cv2.cl,"screen survives a failed read")
-- Studio with API access off
local C2=dofile("Competitions.lua")
local rem=new()
C2.start({Data=D,Engine=E,Players=players,remotes=rem,profiles=api.p,isStudio=true,noLoops=true,arch=function() end,notice=function() end,pushState=function() end})
local fn2 for _,o in ipairs(rem:GetChildren()) do if o.Name=="Competition" then fn2=o end end
local off=fn2.OnServerInvoke(p1,"cl").cl
ok(off.off and off.off:find("Studio"),"Studio: not available message")
print("PASS failures and Studio")
-- a match that finishes while the last points (or team) are still being sent isn't marked as sent
do
 local p=join(9001)
 local q=api.p[p]
 local wk=C.weekOf(os.time())
 local st=orderedStore(C.POINTS_STORE,"w"..wk)
 local teams=namedStore(C.TEAMS_STORE)
 C.matchPlayed(p,q,2,0)
 local set,teamSet=st.SetAsync,teams.SetAsync
 local once,onceTeam=true,true
 st.SetAsync=function(self,k,v) set(self,k,v) if once and k=="9001" then once=false C.matchPlayed(p,q,3,0) end end
 teams.SetAsync=function(self,k,v) teamSet(self,k,v) if onceTeam and k=="u9001" then onceTeam=false q.clSnapDirty=true end end
 C.clTick()
 ok(q.clSnapDirty==true,"a team changed during the send is sent again")
 C.clTick()
 st.SetAsync,teams.SetAsync=set,teamSet
 ok(q.cl.points==2*C.CL_WIN and st.data["9001"]==q.cl.points,"points won during the send reach the table ("..tostring(st.data["9001"]).." of "..q.cl.points..")")
 -- and a send that fails is tried again
 C.matchPlayed(p,q,1,0)
 st.SetAsync=function() error("simulated write failure") end
 C.clTick()
 st.SetAsync=set
 ok(q.clPointsDirty==true,"a failed send stays waiting")
 C.clTick()
 ok(st.data["9001"]==3*C.CL_WIN,"and goes next time")
 -- a session whose save didn't load (canSave=false, he starts from nothing) never goes over his real points or team
 local real,team=st.data["9001"],teams.data["u9001"]
 q.canSave,q.cl.points,q.clSnapAt=false,0,nil
 C.matchPlayed(p,q,1,1) C.clTick()
 ok(q.cl.points==1 and st.data["9001"]==real and teams.data["u9001"]==team,"a save that didn't load: the table keeps his real points ("..tostring(st.data["9001"])..")")
 q.canSave=true
 leave(p)
 print("PASS points sent while matches finish")
end
print("ALL PASS: "..checks.." checks; warnings "..#warnings)
for _,w in ipairs(warnings) do if w:find("Competitions") then print("  warn: "..w) end end
