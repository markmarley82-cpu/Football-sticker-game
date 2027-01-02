-- LEAVE A MATCH AND YOU LOSE IT (Mark, 29 Dec): the real PlayerRemoving and BindToClose blocks, every kind of match left at every
-- stage: a loss for him with no coins or XP, a paid win for the other one, told once next time. An update to the game isn't leaving.
-- (Server Cup and Champions League ties: tests/servercup.lua.) Same mocks as tests/servercup.lua.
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
Enum=setmetatable({CloseReason={ServerEmpty='empty',DeveloperUpdate='update',Unknown='unknown'}},{__index=function()return {}end})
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
function store:SetAsync(k,v) self[k]=copy(v) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
local delayed={}
task={wait=function(n) return n or 0.03 end,delay=function(s,f) table.insert(delayed,{s=s,f=f}) end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end,GetOrderedDataStore=function() return {SetAsync=function() end,GetSortedAsync=function() return {GetCurrentPage=function() return {} end} end} end},
 ReplicatedStorage=storage,RunService={IsStudio=function() return false end}}
local closeFn game={GetService=function(_,k)return services[k] end,BindToClose=function(_,f) closeFn=f end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}

do local make=Instance.new Instance.new=function(...) local o=make(...) o.OnServerEvent={Connect=function() end} return o end end
-- a wee scheduler, so server calls can really wait for each other (seconds pass only when everyone's waiting)
local threads={}
local function spawn(f,...) local co=coroutine.create(f) table.insert(threads,{co=co,at=t}) local th=threads[#threads] th.args={...} return th end
task.wait=function(n) return coroutine.yield(n or 0.03) end
local function runAll(limit)
 local stop=t+(limit or 5000)
 while #threads>0 and t<stop do
  local nextAt=math.huge
  for i=#threads,1,-1 do
   local th=threads[i]
   if th.at<=t then
    local ok,n=coroutine.resume(th.co,table.unpack(th.args or {})) th.args=nil
    if not ok then error("thread: "..tostring(n)) end
    if coroutine.status(th.co)=="dead" then table.remove(threads,i) else th.at=t+(n or 0.03) end
   end
  end
  for _,th in ipairs(threads) do nextAt=math.min(nextAt,th.at) end
  if nextAt<math.huge then t=math.max(t+0.001,nextAt) end
 end
 return #threads==0
end
local warned={}
warn=function(m) table.insert(warned,tostring(m)) end


local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local block=assert(src:match('\n(%-%- COMPETITIONS:.-)Players%.PlayerAdded:Connect%(onJ'),"block found")
block=block:gsub("arch = archShow,","arch = archShow, noLoops = true,")
modules.DuelServer=dofile("DuelServer.lua")
modules.Missions=dofile("Missions.lua") modules.Achievements=dofile("Achievements.lua")
script.Parent.FindFirstChild=function(_,k) return k=="DuelServer" and k or nil end
players.GetPlayers=function() local l={} for _,p in pairs(people) do l[#l+1]=p end table.sort(l,function(x,y) return x.UserId<y.UserId end) return l end
local onLeave=assert(src:match('\n(Players%.PlayerRemoving:Connect%(function%(player%)\n\tlocal profile = profiles.-\nend%)\n)'),'the leaving block')
local onClose=assert(src:match('\n(game:BindToClose.-\nend%)\n)'),'the closing block')
local onTold=assert(src:match('\n(\t\tif profile%.leftNews then.-\n\t\tend\n)'),'the words on joining')
local onJoin=assert(src:match('\n(local function onJoin%(player%)\n.-\nend\n)'),'the joining block')
local api=assert(load(server.."\nTrade.server=nil Comp=dofile('Competitions.lua')\n"..block..'\nlocal function freePlot() end\nPlayers.PlayerRemoving={Connect=function(_,f) LEAVE=f end}\n'..onLeave..onClose..'\nlocal function told(player,profile)\n'..onTold..'end\nlocal function checkShop() end local function claimPlot() end local function watchKit() end local function readSkin() end\n'..onJoin..[[
return {joined=onJoin,pack=OpenPackRemote.OnServerInvoke,told=told,SESSION=SESSION,award=award,Season=Season,load=loadProfile,save=saveProfile,p=profiles,Duel=DuelHook,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,Comp=Comp,remotes=remotes,finish=fullTime,
 half=SecondHalfRemote.OnServerInvoke,play=PlayMatchRemote.OnServerInvoke,show=ChallengeResultEvent,notice=NoticeEvent}
]]))()
Enum.AnalyticsCustomFieldKeys={CustomField01={Name="f1"},CustomField02={Name="f2"}}
services.AnalyticsService={LogOnboardingFunnelStepEvent=function() end,LogCustomEvent=function() end} -- (Roblox's counter: the last test watches it)
local C,Duel=assert(api.Comp,"cups started: "..table.concat(warned," / ")),assert(api.Duel,"duels started")
task.spawn=spawn -- (League Arch's display runs on its own from here)
warned={}
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function find(name) for _,o in ipairs(api.remotes:GetChildren()) do if o.Name==name then return o end end end
local compFn,newsEv=find("Competition"),find("CompetitionNews")
local function ask(p,what) return compFn.OnServerInvoke(p,what) end


newsEv.FireClient=function() end
local notices,shown={},{}
api.notice.FireClient=function(_,p,m) notices[p.UserId]=notices[p.UserId] or {} table.insert(notices[p.UserId],m) end
api.show.FireClient=function(_,p,r) shown[p.UserId]=r end
Duel._event.FireClient=function() end
local E=modules.MatchEngine
local function join(id) local p={Name="P"..id,DisplayName="Coach"..id,UserId=id,Parent=true} people[id]=p local q=api.load(p) q.clubName=q.record.played>0 and q.clubName or "Club "..id api.p[p]=q api.told(p,q) C.joined(p,q) runAll(60) return p,q end
local function leave(...) for _,p in ipairs({...}) do people[p.UserId]=nil p.Parent=nil spawn(LEAVE,p) end if not runAll(200) then error("stuck leaving") end for _,p in ipairs({...}) do ok(api.p[p]==nil,"he's gone") end ok(api.SESSION.pending==0,"nothing left waiting") end
local function total(x) local n=0 for _,v in pairs(x or {}) do n+=v end return n end
local function snap(q) local s=q.stats return {coins=q.coins,xp=total(q.xp),me=q.me.xp,p=q.record.played,w=q.record.won,d=q.record.drawn,l=q.record.lost,goals=s.goals,celebs=q.celebs.goals,wins=s.wins,clean=s.cleanSheets,thr=s.thrashings,giant=s.giantKills} end
local function saved(id) for k,v in pairs(store) do if type(v)=="table" and tostring(k):find(tostring(id)) and v.record then return v end end end
local seen={} local function tick(k) seen[k]=(seen[k] or 0)+1 end
local ID=500
-- plays p's match on to where it's wanted (his picks are the numbers'), then puts the score there
local function play(p,q,stage,his,theirs)
 local r for _=1,200 do
  local m=q.live.m
  if stage=="ten" and m.minute>=10 and not m.pending or stage=="half" and m.minute==45 and not m.pending and not q.live.secondHalf or stage=="shot" and m.pending
   or stage=="extra" and m.minute>90 and not m.pens or stage=="pens" and m.pens and #m.pens.home+#m.pens.away>=2 and not m.pens.won then
   if stage~="extra" and stage~="pens" then m.sides[1].goals,m.sides[2].goals=his,theirs end return m end
  if stage=="extra" or stage=="pens" then if m.minute<=(stage=="pens" and 120 or 90) and not m.pens then m.sides[2].goals=m.sides[1].goals end end
  if m.pending then r=api.shot(p,m.pending.choice and {choice=E.pendingShot(m).options[1].key} or nil) elseif m.minute==45 and not q.live.secondHalf then r=api.half(p,{}) else r=api.on(p) end
  if not q.live then return nil end
 end
 return nil
end
local function been(q) q.record.played,q.record.drawn=1,1 end -- (not his very first match: that one doesn't count, see the end)
local SCORES={{0,0},{2,0},{1,1},{1,2},{0,4},{1,5},{3,3}}
print("leaving a match against the computer")
for _,kind in ipairs({"league","cup","friendly"}) do for _,stage in ipairs({"ten","half","shot","extra","pens"}) do if (stage~="extra" and stage~="pens") or kind=="cup" then for n,sc in ipairs(SCORES) do
 ID+=1 local p,q=join(ID) been(q) q.lastMatch=-1e9 q.stats.winStreak,q.stats.homeWinStreak=4,3 q.coins=500
 local m
 for _=1,40 do local r if kind=="friendly" then r=api.play(p,D.CLUBS[1+n].name) else r=api.play(p,nil,kind) end ok(r and r.events,"kick off") m=play(p,q,stage,sc[1],sc[2]) if m then break end q.lastMatch=-1e9 q.season=nil leave(p) ID+=1 p,q=join(ID) been(q) q.lastMatch=-1e9 q.stats.winStreak,q.stats.homeWinStreak=4,3 q.coins=500 end
 ok(m,"got to "..stage)
 local was=snap(q) local table1=q.season.tableRows and q.season.tableRows[1] local lp=table1 and {p=table1.played or table1.p}
 leave(p) tick(kind.." "..stage)
 ok(m.forfeit=="home" and not q.live,"given up")
 local now=snap(q) ok(now.p==was.p+1 and now.l==was.l+1 and now.w==was.w and now.d==was.d,"a loss, "..kind.." "..stage)
 ok(now.coins==was.coins and now.xp==was.xp and now.me==was.me and now.goals==was.goals and now.celebs==was.celebs,"no coins, no XP")
 if kind~="friendly" then ok(q.stats.winStreak==0,"the run's over") end
 local h=q.history[1]
 if stage=="pens" then ok(h.pens=="L" and h.scored==h.conceded,"lost on penalties") elseif stage~="extra" then ok(h.conceded-h.scored>=3 and (sc[2]-sc[1]>=3 and h.conceded==sc[2] and h.scored==sc[1] or sc[2]-sc[1]<3 and h.conceded==3 and h.scored==0),"the score: "..h.scored.."-"..h.conceded) end
 local sv=saved(ID) ok(sv and sv.record.lost==now.l and sv.leftNews and sv.lock==nil,"saved before he goes: "..tostring(sv and sv.leftNews))
 notices[ID]={} p,q=join(ID) local told=0 for _,x in ipairs(notices[ID]) do if x:find("You left your last match") then told+=1 ok(x:find(stage=="pens" and "on penalties" or "%d%-%d defeat"),x) end end ok(told==1 and q.record.lost==now.l,"told next time") q.dirty=true leave(p)
 notices[ID]={} p,q=join(ID) for _,x in ipairs(notices[ID]) do ok(not x:find("You left"),"only once") end ok(q.record.lost==now.l,"and only one loss") leave(p)
end end end end
print("the league table")
do ID+=1 local p,q=join(ID) been(q) q.lastMatch=-1e9 api.play(p,nil,"league") play(p,q,"half",3,0) leave(p) local row=q.season.tableRows[1] local s="" for k,v in pairs(row) do if type(v)~="table" then s..=" "..k.."="..tostring(v) end end print("  his row:"..s) end
print("a finished match keeps its result; the server closing isn't leaving; the last one out is")
do
 ID+=1 local p,q=join(ID) q.lastMatch=-1e9 api.play(p,nil,"league") for _=1,200 do if not q.live then break end local m=q.live.m if m.pending then api.shot(p,m.pending.choice and {choice=E.pendingShot(m).options[1].key} or nil) elseif m.minute==45 and not q.live.secondHalf then api.half(p,{}) else api.on(p) end end
 local was=snap(q) leave(p) local now=snap(q) ok(was.p==now.p and was.l==now.l and q.leftNews==nil,"it was over")
 for _,why in ipairs({"update","unknown","empty"}) do for _,first in ipairs({true,false}) do
  ID+=1 p,q=join(ID) been(q) q.lastMatch=-1e9 api.play(p,nil,"league") local m=play(p,q,"half",5,0) api.SESSION.closing=nil
  people[ID]=nil p.Parent=nil
  if first then spawn(closeFn,why) spawn(LEAVE,p) else spawn(LEAVE,p) spawn(function() task.wait(.3) closeFn(why) end) end
  ok(runAll(100),"closed") local sv=saved(ID)
  if why=="empty" then ok(m.forfeit=="home" and sv.record.lost==1 and sv.leftNews,"the last one out loses it") else ok(not m.forfeit and sv.record.played==2 and not sv.leftNews,"an update: played out") end
  ok(sv.lock==nil,"and the save's let go") api.p[p]=nil api.SESSION.closing=nil tick("closing "..why)
 end end
end
print("his very first match: leaving it doesn't count")
for _,stage in ipairs({"ten","half","shot"}) do for _,sc in ipairs(SCORES) do
 ID+=1 local p,q=join(ID) local was,line=snap(q),nil q.lastMatch=-1e9
 local r=api.play(p,"","next") ok(r.first and q.live.first,"his first match") local who=q.live.opponent.name local m=play(p,q,stage,sc[1],sc[2])
 if m then leave(p) tick("first "..stage)
  ok(not q.live and not m.forfeit,"gone, not given up") local now=snap(q) for k,x in pairs(was) do ok(now[k]==x,"nothing changed: "..k) end ok(#(q.history or {})==0,"not in his results")
  local sv=saved(ID) ok(sv and sv.record.played==0 and sv.lock==nil and sv.leftNews,"saved")
  notices[ID]={} p,q=join(ID) for _,x in ipairs(notices[ID]) do ok(not x:find("defeat"),"no defeat: "..x) if x:find("still waiting") then line=x end end ok(line,"told so")
  q.lastMatch=-1e9 r=api.play(p,"","next") ok(r.first and q.live.first and q.live.opponent.name==who,"the same match, first again") ok(q.live.m.moments,"with its early shot") leave(p)
  notices[ID]={} p,q=join(ID) ok(q.record.played==0,"and again") leave(p) end
end end
do -- the server closing for an update while he's in it: played out, as any other
 ID+=1 local p,q=join(ID) q.lastMatch=-1e9 api.play(p,"","next") local m=play(p,q,"half",2,0) api.SESSION.closing=true if m then leave(p) ok(q.record.played==1 and not q.leftNews,"an update: played out") end api.SESSION.closing=nil end
print("leaving a match against another player")
local function duel(stage,who,ga,gb)
 ID+=2 local a,pa=join(ID) local b,pb=join(ID+1) ID+=1 t+=200 pa.lastMatch,pb.lastMatch=-1e9,-1e9
 Duel.ask(a,b) Duel.answer(b,true) ok(pa.duel and pb.duel,"on") local DD=pa.duel local m=DD.m
 for _=1,100 do
  if stage=="ten" and m.minute>=10 or stage=="half" and m.minute==45 and not m.pending or stage=="shot" and m.pending then break end if DD.done then return duel(stage,who,ga,gb) end
  for _,p in ipairs({a,b}) do local g=E.pendingFor(m,p==a and "home" or "away") and m.pending or nil spawn(function() if g then api.shot(p,g.choice and {choice=E.pendingShot(m).options[1].key} or {col=1,row=1,power=.6,timing="good"}) elseif m.minute==45 then api.half(p,{}) else api.on(p) end end) end runAll(60)
 end
 if stage=="shot" and not m.pending then return duel(stage,who,ga,gb) end
 m.sides[1].goals,m.sides[2].goals=ga,gb
 return a,pa,b,pb,m
end
for _,stage in ipairs({"ten","half","shot"}) do for _,who in ipairs({"home","away"}) do for _,sc in ipairs(SCORES) do
 local a,pa,b,pb,m=duel(stage,who,sc[1],sc[2]) local L,pl,W,pw=a,pa,b,pb if who=="away" then L,pl,W,pw=b,pb,a,pa end
 pl.stats.winStreak=3 local was,wasW=snap(pl),snap(pw) notices[W.UserId]={} leave(L) tick("duel "..stage)
 local now,nowW=snap(pl),snap(pw)
 ok(m.forfeit==who and now.l==was.l+1 and now.p==was.p+1 and now.w==was.w and pl.stats.winStreak==0,"the one who left lost")
 ok(now.coins==was.coins and now.xp==was.xp and now.me==was.me and now.goals==was.goals,"and got nothing: "..now.coins-was.coins.." "..now.xp-was.xp)
 ok(nowW.w==wasW.w+1 and nowW.l==wasW.l and nowW.d==wasW.d and nowW.coins>wasW.coins and nowW.xp>wasW.xp and nowW.wins==wasW.wins+1,"the other one won, and was paid")
 ok(nowW.clean==wasW.clean and nowW.thr==wasW.thr and nowW.giant==wasW.giant,"but no clean sheet or thrashing for it")
 ok(nowW.goals-wasW.goals==m.scored[who=="home" and "away" or "home"],"only real goals count")
 local told for _,x in ipairs(notices[W.UserId]) do if x:find("left, so you win %d%-%d!") then told=x end end ok(told,"he's told")
 local da,db=pl.derbies[tostring(W.UserId)],pw.derbies[tostring(L.UserId)] ok(da.l==1 and da.w+da.d==0 and db.w==1 and db.l+db.d==0,"the derby record")
 local r spawn(function() r=api.on(W) or api.shot(W) or api.half(W,{}) end) runAll(60) ok(r and r.awarded and r.homeGoals-r.awayGoals>=3 and not r.pendingShot and not r.rematch and r.minute==90,"his screen has the win")
 local last=r.events[#r.events] ok(last.kind=="forfeit" and last.side=="home" and last.text:find("left the match"),"and why") ok(pw.duel==nil,"free again") leave(W)
end end end
do local a,pa,b,pb,m=duel("half","home",2,1) local w1,w2=snap(pa),snap(pb) leave(a,b) local n1,n2=snap(pa),snap(pb) ok(n1.p==w1.p+1 and n2.p==w2.p+1 and (n1.l-w1.l)+(n2.l-w2.l)==1 and (n1.w-w1.w)+(n2.w-w2.w)==1,"both leaving at once: one result, whoever went first lost") tick("both") 
 local a,pa,b,pb,m=duel("half","home",2,1) api.SESSION.closing=true leave(a,b) ok(not m.forfeit and not pa.leftNews and not pb.leftNews,"closing: played out") api.SESSION.closing=nil end
print("shootouts")
for n=1,40 do ID+=1 local p,q=join(ID) t+=5 q.solo.run,q.solo.best=6,6 Duel._pens.solo(p) local DD=q.duel ok(DD and DD.solo,"on") for _=1,n%5 do if q.duel then t+=2 api.shot(p,nil) end end
 if q.duel then local c,l=q.coins,q.solo.l leave(p) ok(q.solo.run==0 and q.solo.best==6 and q.solo.l==l+1 and q.coins==c and q.leftNews:find("shootout"),"the run's gone, the best stays") tick("solo") else leave(p) end end
print("the engine: any stage, either side, nothing breaks")
for n=1,1500 do local m=E.startMatch(D.CLUBS[1+n%20],D.CLUBS[21+n%20]) m.knockout=n%2==0 local stop=math.random(1,120) E.playTo(m,math.min(stop,90)) if E.lastMinute(m)>90 and stop>90 then E.playTo(m,stop) end if n%6==0 then m.sides[1].goals=m.sides[2].goals m.pens=nil E.playTo(m,90) if E.lastMinute(m)>90 then E.playTo(m,120) end for _=1,math.random(0,9) do if m.pens and not m.pens.won then E.takeShot(m,nil) end end end
 local side=n%3==0 and "away" or "home" local over=m.pens and m.pens.won or not m.pens and not m.pending and m.minute>=E.lastMinute(m) local b1,b2=m.sides[1].goals,m.sides[2].goals E.forfeit(m,side) E.finish(m) local r=E.result(m)
 if over then ok(not r.forfeit and r.homeGoals==b1 and r.awayGoals==b2,"already over") tick("over") else ok(r.forfeit==side and r.finished and not m.pending,"over now") local x,y=r.homeGoals,r.awayGoals if side=="away" then x,y=y,x end
  if r.pens then ok(x==y and r.pens.won==(side=="home" and "away" or "home") and E.shootoutWinner(r.pens.home,r.pens.away,E.KICKS)==r.pens.won and math.abs(#r.pens.home-#r.pens.away)<=1,"a proper shootout") tick("engine pens") else ok(y-x>=3,"by three") end
  for _,s in ipairs({"home","away"}) do for _,e in ipairs(r.played[s]) do ok(e.minutes>=0 and e.minutes<=stop+1 or m.pens~=nil,"minutes really played") end end
  E.forfeit(m,side=="home" and "away" or "home") ok(m.forfeit==side,"once") end end
for _,w in ipairs(warned) do ok(false,"no warnings: "..w) end
local s="" for _,k in ipairs((function() local l={} for k in pairs(seen) do l[#l+1]=k end table.sort(l) return l end)()) do s..=" "..k.."="..seen[k] end
for _,k in ipairs({"league ten","league half","league shot","cup extra","cup pens","friendly half","duel shot","solo","engine pens","closing empty","first ten","first half","first shot"}) do ok(seen[k],"it happened: "..k) end
-- WHERE NEW PLAYERS STOP: the five steps told to Roblox, once each and in order, by the real joining, pack and match code
do
 local sent={}
 services.AnalyticsService={LogOnboardingFunnelStepEvent=function(_,p,n,name) sent[p.UserId]=sent[p.UserId] or {} table.insert(sent[p.UserId],n) ok(name==api.SESSION.STEPS[n],"named") end}
 local function steps(id) return table.concat(sent[id] or {},",") end
 local function arrive(id) local p={Name="N"..id,DisplayName="New"..id,UserId=id,Parent=true} people[id]=p spawn(api.joined,p) runAll(200) return p,api.p[p] end
 local function finish(p,q) for _=1,300 do if not q.live then return end local m=q.live.m
  if m.pending then api.shot(p,nil) elseif m.minute==45 and not q.live.secondHalf then api.half(p,{}) else api.on(p) end end error("never finished") end
 local p,q=arrive(9001) ok(steps(9001)=="1","joined: "..steps(9001))
 leave(p) p,q=arrive(9001) ok(steps(9001)=="1","back again: joined isn't counted twice")
 ok(api.pack(p,"normal"),"a pack") ok(steps(9001)=="1,2","pack")
 ok(api.play(p,"","next").homeXI,"kick off") ok(steps(9001)=="1,2,3","kick off")
 leave(p) p,q=arrive(9001) ok(steps(9001)=="1,2,3" and q.record.played==0,"left it: it doesn't count, and isn't a finished match")
 t+=50 api.play(p,"","next") ok(steps(9001)=="1,2,3","the next try isn't his second match") finish(p,q) ok(steps(9001)=="1,2,3,4","finished: "..steps(9001))
 leave(p) p,q=arrive(9001) t+=50 api.play(p,"","next") ok(steps(9001)=="1,2,3,4,5","second match") finish(p,q)
 t+=50 api.pack(p,"normal") api.play(p,"","next") finish(p,q) leave(p) p,q=arrive(9001) ok(steps(9001)=="1,2,3,4,5" and q.steps==5,"nothing after that")
 -- a save from before this: never counted
 p,q=arrive(9002) leave(p) sent[9002]=nil local old=assert(saved(9002)) old.steps=nil
 p,q=arrive(9002) api.pack(p,"normal") t+=50 api.play(p,"","next") finish(p,q) ok(steps(9002)=="" and q.steps==5,"an old save isn't a new player: "..steps(9002))
 -- a save that didn't load: never counted. Roblox's counter failing: the game carries on
 local get=store.UpdateAsync local get2=store.GetAsync store.GetAsync=function() error("down") end store.UpdateAsync=function() error("down") end
 p,q=arrive(9003) store.UpdateAsync,store.GetAsync=get,get2 ok(q and not q.canSave and steps(9003)=="","a save that didn't load isn't a new player")
 services.AnalyticsService={LogOnboardingFunnelStepEvent=function() error("limit") end}
 p,q=arrive(9004) ok(api.pack(p,"normal") and api.play(p,"","next").homeXI,"Roblox's counter failing stops nothing") finish(p,q) ok(q.steps==4,"kept in the save")
 -- two new players' first match is against each other (as DuelServer starts and settles it)
 sent={} services.AnalyticsService={LogOnboardingFunnelStepEvent=function(_,p2,n) sent[p2.UserId]=sent[p2.UserId] or {} table.insert(sent[p2.UserId],n) end}
 local a,qa=arrive(9005) local b,qb=arrive(9006)
 local D=Duel.begin(a,b) ok(D and steps(9005)=="1,3" and steps(9006)=="1,3","both kicked off: "..steps(9005).." / "..steps(9006))
 leave(a) ok(steps(9005)=="1,3" and steps(9006)=="1,3,4","one left: only the other finished: "..steps(9005).." / "..steps(9006))
 -- when he left it: the seconds since kick off and what was on his screen. Only the first match, only his own leaving
 local logs,shots={},{}
 services.AnalyticsService={LogOnboardingFunnelStepEvent=function() end,LogCustomEvent=function(_,p2,name,value,f)
  table.insert(name=="First shot response" and shots or logs,{p2.UserId,name,value,f.f1,f.f2})
 end}
 p,q=arrive(9010) t+=50 api.play(p,"","next") t+=12 leave(p)
 ok(#logs==1 and logs[1][1]==9010 and logs[1][2]=="Left first match" and logs[1][3]>=12 and logs[1][3]<=14 and logs[1][4]=="Doing - His shot" and logs[1][5]=="Minute - 2","told once: "..tostring(logs[1] and table.concat(logs[1]," / ")))
 p,q=arrive(9010) t+=50 api.play(p,"","next") leave(p) ok(#logs==2,"the same first match again: told again")
 p,q=arrive(9010) t+=50 api.play(p,"","next") finish(p,q) t+=50 api.play(p,"","next") ok(q.live and not q.live.first,"his second") leave(p) ok(#logs==2 and q.record.lost>=1,"not in his second, and that one counts")
 p,q=arrive(9011) leave(p) ok(#logs==2,"not without a match") p,q=arrive(9012) t+=50 api.play(p,"","next") finish(p,q) leave(p) ok(#logs==2,"not when it's finished")
 p,q=arrive(9013) t+=50 api.play(p,"","next") api.SESSION.closing=true leave(p) api.SESSION.closing=nil ok(#logs==2,"not for an update to the game")
 runAll(100)
 ok(#shots==2 and shots[1][4]=="Automatic","one automatic response per finished first match")
 p,q=arrive(9015) t+=50 local first=api.play(p,"","next")
 ok(first.packAtFullTime and first.pendingShot and first.pendingShot.minute==2,"early shot and reward")
 t+=4 api.shot(p,{col=2,row=1,power=.5}) finish(p,q) runAll(100)
 ok(#shots==3 and shots[3][4]=="Aimed" and shots[3][3]==4,"one aimed response, with elapsed time")
 t+=50 ok(api.play(p,"","next").packAtFullTime,"second welcome pack still available") finish(p,q)
 t+=50 ok(not api.play(p,"","next").packAtFullTime,"no advertising a third reward") finish(p,q) leave(p)
 services.AnalyticsService.LogCustomEvent=function() error("limit") end
 p,q=arrive(9014) t+=50 api.play(p,"","next") leave(p) p,q=arrive(9014) ok(q.record.played==0 and q.record.lost==0,"Roblox's counter failing stops nothing")
 print("PASS where new players stop: five steps, once each")
end
print("PASS leave a match and you lose it: "..checks.." checks,"..s)
