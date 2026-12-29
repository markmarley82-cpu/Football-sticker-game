-- PLAYER V PLAYER, LIVE (src/DuelServer.lua) on the real StickerServer: two pretend match screens, each with StickerBook's own
-- loop and its own speed, share one match (same mocks as tests/derby.lua, plus a wee scheduler).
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
local services={AnalyticsService={LogOnboardingFunnelStepEvent=function() end},HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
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
local block=assert(src:match('(%-%- PLAYER V PLAYER, LIVE.-\nend%)%(%))\n\nPlayers%.PlayerAdded'),"duel block found")
modules.DuelServer=dofile("DuelServer.lua")
modules.Missions=dofile("Missions.lua")
script.Parent.FindFirstChild=function(_,k) return k=="DuelServer" and k or nil end
local api=assert(load(server.."\nTrade.server=nil\n"..block..[[
return {load=loadProfile,p=profiles,Duel=DuelHook,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 half=SecondHalfRemote.OnServerInvoke,play=PlayMatchRemote.OnServerInvoke,show=ChallengeResultEvent,notice=NoticeEvent}
]]))()
local Duel=assert(api.Duel,"DuelServer started: "..table.concat(warned," / "))
warned={}
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
for i=1,3 do
 local p={Name="Bro"..i,DisplayName="Bro"..i,UserId=200+i,Parent=true}
 people[200+i]=p
 api.p[p]=api.load(p)
end
local a,b,c3=people[201],people[202],people[203]
local pa,pb=api.p[a],api.p[b]
local shown,notices,skips={},{},{}
api.show.FireClient=function(_,who,res) shown[who]=res end
api.notice.FireClient=function(_,who,msg) notices[who]=notices[who] or {} table.insert(notices[who],msg) end
Duel._event.FireClient=function(_,who,info) if info.t=="skip" then skips[who]=info elseif info.t=="ask" or info.t=="againNo" then shown[who]=info end end

-- THE SCREEN: the same loop as StickerBook's screens.MATCH (minute by minute, the list read afresh, where it asks for more)
-- opt.pace = seconds a line, opt.pick = answers its stops, opt.away = never answers after that minute
local function screen(who,opt)
 local S={events=0,stops={shot=0,save=0,choice=0},waited=0,who=who}
 S.thread=spawn(function()
  local result=shown[who]
  local skipping=false
  local function call(f,x) local at=t local out=f(who,x) S.waited+=t-at return out end
  for minute=1,120 do -- (120: a cup tie with extra time)
   if S.abandoned or S.left or minute>(result.last or 90) then break end
   if opt.report then opt.report(who,minute) end
   if opt.leave==minute then S.left=true Duel.leaving(who) api.p[who]=nil break end
   if opt.gone==minute then S.left=true break end -- closed the app without Roblox noticing
   if opt.skip==minute then Duel.skip(who) end
   if skips[who] and skips[who].go then skipping=true end
   if skips[who] and skips[who].theirs and not skips[who].mine and opt.agree then Duel.skip(who) if skips[who].go then skipping=true end end
   if not skipping then task.wait(1) end
   local i,shotsHere,stepped=0,0,false
   while true do
    i+=1
    local n,ev=0,nil
    for _,e in ipairs(result.events) do if e.minute==minute then n+=1 if n==i then ev=e break end end end
    if not ev then
     local p=result.pendingShot
     local waitsHere=result.minute==minute and not result.halfTime and (minute<(result.last or 90) or (result.duel and result.duel.waiting))
     if not p and not stepped and waitsHere then
      stepped=true i-=1
      local rest=call(api.on,opt.changes and opt.changes(result))
      if rest then result=rest continue end
      S.abandoned=true
     elseif p and p.minute==minute and (shotsHere==0 or p.shootout or (p.freekick and shotsHere==1)) then
      shotsHere+=1 i-=1
      local kind=p.choice and "choice" or p.defend and "save" or "shot"
      S.stops[kind]+=1
      if not skipping then task.wait(opt.think or 4) end
      local aim
      if not skipping and not opt.noAnswer then
       if p.choice then
        ok(p.side=="home","your choice is always 'home' on your screen")
        aim={choice=p.options[math.random(#p.options)].key}
       elseif p.defend then aim={col=math.random(3),row=math.random(2),timing="good"}
        if p.versus then ok(p.hint==nil and p.hintRow==nil,"no hint in one against one") aim.col=opt.dive and opt.dive(who) or aim.col end
       else aim={col=math.random(3),row=math.random(2),power=0.65} end
       if p.versus then S.versus=(S.versus or 0)+1 S.last=aim end
      end
      local rest=call(api.shot,aim)
      if rest then result=rest
       if not p.choice and not (result.duelDone and result.lastShot==nil) then ok(result.lastShot~=nil,"the shot's result came back") -- (both skipped while he was lining it up: nothing to act out, his screen copes)
       if p.versus and aim and not result.duelDone then ok(p.defend and result.lastShot.keeperCol==aim.col or not p.defend and result.lastShot.col==aim.col,"his own pick, his own way round") end ok(opt.loose or (result.lastShot.defend==true)==(p.defend==true),"...and it's his own shot") end
       continue
      end
      S.abandoned=true
     end
     break
    end
    S.events+=1
    if ev.yours then ok((ev.kind=="save" or ev.kind=="goal" or ev.kind=="miss"),"yours is a shot") end
    if ev.kind=="halftime" and result.halfTime then
     S.half=true
     if not skipping then task.wait(opt.talk or 5) end
     local rest=call(api.half,opt.halfChanges and opt.halfChanges(result) or {})
     if rest then result=rest else S.abandoned=true break end
    end
    if not skipping then task.wait(opt.pace or 0.5) end
   end
  end
  S.result=result S.ended=t
 end)
 return S
end
local function match(oa,ob)
 t+=100 shown,notices,skips={},{},{}
 Duel.ask(a,b)
 ok(shown[b] and shown[b].t=="ask" and shown[b].id==201,"the owner is asked first: "..table.concat(notices[a] or {},"|"))
 ok(shown[a]==nil and pa.duel==nil,"nothing starts without a yes")
 Duel.answer(b,true)
 ok(shown[a] and shown[a].duel and shown[b].duel and pa.duel and pa.duel==pb.duel,"both get the match: "..table.concat(notices[a] or {},"|"))
 ok(shown[a].home==pa.clubName and shown[b].home==pb.clubName and shown[a].away==pb.clubName and shown[b].away==pa.clubName,"each sees himself as home")
 local at=t
 local A,B=screen(a,oa or {}),screen(b,ob or {})
 ok(runAll(4000),"the match ends, nobody's stuck")
 ok(pa.duel==nil and pb.duel==nil,"both free again")
 return A,B,t-at
end
local function mirrored(A,B)
 local x,y=A.result,B.result
 ok(not A.abandoned and not B.abandoned,"neither screen was dropped")
 ok(x.minute==90 and y.minute==90 and x.duelDone and y.duelDone,"both have full time")
 ok(x.homeGoals==y.awayGoals and x.awayGoals==y.homeGoals,"same score, turned round")
 ok(#x.events==#y.events and A.events==#x.events and B.events==#y.events,string.format("every event shown once on both screens (%d, %d of %d)",A.events,B.events,#x.events))
 local ga,gb,both=0,0,0
 for i,e in ipairs(x.events) do
  local f=y.events[i]
  ok(e.kind==f.kind and e.minute==f.minute and (e.side==nil and f.side==nil or e.side~=f.side),"events turned round")
  if e.yours and f.yours then both+=1 end
  if e.kind=="goal" then if e.side=="home" then ga+=1 else gb+=1 end end
 end
 ok(ga==x.homeGoals and gb==x.awayGoals,"goals match the score")
 ok(x.homeXI[1].name==y.awayXI[1].name and x.stats.home.shots==y.stats.away.shots,"teams and stats turned round")
 ok(x.motm and y.motm and x.motm.name==y.motm.name and x.motm.side~=y.motm.side,"man of the match, right side each")
 -- 23 Dec: the same strips on both screens (the visitor was in white on his own and blue on the other)
 for _,k in ipairs({"Kit","KeeperKit"}) do
  ok(table.concat(x["home"..k].shirt,",")==table.concat(y["away"..k].shirt,",")
   and table.concat(x["away"..k].shirt,",")==table.concat(y["home"..k].shirt,","),"same "..k.." on both screens")
 end
 -- 22 Dec: each gets his own reason, a tip unless he won, and careers count for both teams
 ok(x.why and y.why and x.why.text and y.why.text,"both are told why")
 ok((x.why.tip==nil)==(x.homeGoals>x.awayGoals) and (y.why.tip==nil)==(y.homeGoals>y.awayGoals),"a tip unless he won")
end

-- 1. a hundred matches: everyone at his own speed
local tot={A={shot=0,save=0,choice=0},B={shot=0,save=0,choice=0}} local mins,waits=0,0
for n=1,100 do
 local ca,cb,ra,rb=pa.coins,pb.coins,pa.record.played,pb.record.played
 local A,B,secs=match({pace=0.3+math.random()*2,think=1+math.random()*14},{pace=0.3+math.random()*2,think=1+math.random()*14,talk=math.random(1,20)})
 mirrored(A,B)
 ok(A.half and B.half,"both get a half-time talk")
 ok(pa.record.played==ra+1 and pb.record.played==rb+1,"one match on each record")
 ok(pa.coins-ca>=A.result.coinsEarned and pb.coins-cb>=B.result.coinsEarned,"paid what the screens say")
 for k in pairs(tot.A) do tot.A[k]+=A.stops[k] tot.B[k]+=B.stops[k] end
 mins+=secs waits+=(A.waited+B.waited)/2
end
for _,s in ipairs({"A","B"}) do for k,v in pairs(tot[s]) do ok(v>30,s.." gets "..k.."s: "..v) end end
ok(#warned==0,"no warnings: "..tostring(warned[1]))
print(string.format("PASS 100 live matches: stops a match, challenger %.1f shots %.1f saves %.1f choices; owner %.1f / %.1f / %.1f; %.0f s waiting for each other",
 tot.A.shot/100,tot.A.save/100,tot.A.choice/100,tot.B.shot/100,tot.B.save/100,tot.B.choice/100,waits/100))

-- 2. SKIP: one asking does nothing; both = straight to full time
local A,B=match({skip=20},{})
mirrored(A,B) ok(A.half and B.half,"one pressing SKIP changes nothing")
ok(skips[b].theirs and not skips[b].go and skips[b].name=="Bro1","the other one is asked")
local A,B,secs=match({skip=20},{agree=true})
mirrored(A,B) ok(skips[a].go and skips[b].go and not A.half,"both agreed: skipped to full time") ok(secs<90,"quick: "..secs)
A,B=match({skip=20},{skip=70,noAnswer=true}) mirrored(A,B) ok(A.half and not skips[b].go,"an old ask runs out (20 s)")
print("PASS skip: only when both agree, runs out, both get full time")

-- 3. phone down: the match goes on without him, slowly at first
local A,B,secs=match({loose=true},{gone=10})
ok(A.result.minute==90 and not A.abandoned and A.events==#A.result.events,"the other one still gets a whole match") ok(secs<1200,"and isn't stuck for ever: "..secs)
print(string.format("PASS phone put down at 10': match still finished (%d s)",secs))

-- 4. leaving: finished as it stands, both paid, the other watches on
local rb,ra=pb.record.played,pa.record.played
local A,B=match({leave=30},{})
ok(B.result.duelDone and B.events==#B.result.events and not B.abandoned,"the other one watches the rest")
ok(pb.record.played==rb+1 and pa.record.played==ra+1,"it counts for both, the leaver too")
ok(table.concat(notices[b],"|"):find("Bro1 left"),"told why")
api.p[a]=pa
print("PASS leaving mid-match")

-- 5. subs and style go to the right team, both sides
local function sub(r) if (r.subsUsed or 0)==0 then return {style="ATTACK",subs=r.bench and #r.bench>0 and {{slot=9,key=r.bench[1].key}} or {}} end end -- (a squad can have nobody spare: the style still goes)
local A,B=match({changes=sub},{halfChanges=sub})
mirrored(A,B)
ok(A.result.styles.home=="ATTACK" and B.result.styles.home=="ATTACK","styles on the right side")
print("PASS changes for each side (subs used "..A.result.subsUsed.." / "..B.result.subsUsed..")")

-- 6. who can start one
t+=100 notices={} shown={}
Duel.ask(a,b) Duel.answer(b,false) ok(pa.duel==nil and notices[a][2]:find("can't play"),"NOT NOW") 
-- nobody answers: the challenger is told, once; an answer (or a newer challenge) means no such message
do
 local later={}
 Duel._ctx.later=function(n,f) table.insert(later,{n=n,f=f}) end
 t+=100 notices={} Duel.ask(a,b) t+=21 later[1].f()
 ok(later[1].n>=20 and #notices[a]==2 and notices[a][2]:find("No answer from"),"no answer: "..tostring(notices[a][2]))
 t+=100 notices={} Duel.ask(a,b) Duel.answer(b,false) t+=21 later[2].f()
 ok(#notices[a]==2 and notices[a][2]:find("can't play"),"answered: only that is said")
 Duel._ctx.later=nil notices={}
end
t+=100 Duel.ask(a,b) t+=30 Duel.answer(b,true) ok(pa.duel==nil,"too late to say yes")
t+=100 Duel.ask(a,a) ok(pa.duel==nil,"not yourself") 
t+=100 Duel.ask(a,b) Duel.answer(b,true) ok(pa.duel~=nil,"started") notices={}
Duel.ask(c3,b) ok(notices[c3][1]:find("playing a match"),"a third player is told he's busy: "..notices[c3][1])
ok(api.play(a,"Linfeeld")==nil,"no other match in the middle of it")
-- answers that aren't his: nothing to answer, rubbish, someone with no match
ok(api.on(c3,nil)==nil and api.shot(c3,{col=1,row=1,power=.5})==nil and api.half(c3,{})==nil,"no match, no answer")
Duel.leaving(b)
ok(pa.duel==nil,"over")
ok(#warned==0,"no warnings: "..tostring(warned[1]))

-- 7. ONE AGAINST ONE on the engine: same spot is nearly always saved, the wrong side nearly always in, left and right
-- turned round between the two screens; one who doesn't pick
local En=modules.MatchEngine
local function stop(aim,dive)
 local goals,n=0,0
 while n<400 do
  local c=D.CLUBS[3]
  local m=En.startMatch(c,c)
  local function b() return {shotsLeft=3,savesLeft=3,choicesLeft=5} end
  m.duel={home=b(),away=b()}
  while m.minute<90 or m.pending do
   local p=m.pending
   if p and p.versus then
    ok(En.pendingFor(m,"home") and En.pendingFor(m,"away"),"both are waited for")
    ok(En.pendingShot(m,p.def.side).defend and not En.pendingShot(m,p.att.side).defend,"one shoots, one dives")
    En.takeShot(m,aim,dive)
    local s,k=m.lastShot,m.lastSave
    ok(s.outcome==k.outcome and s.col==4-k.col and s.keeperCol==4-k.keeperCol and k.defend and not s.defend,"the same shot from both ends")
    if aim then ok(s.col==aim.col and s.row==aim.row,"the shooter sees his own spot") end
    if dive then ok(k.keeperCol==dive.col,"the keeper sees his own dive") end
    n+=1 if s.outcome=="goal" then goals+=1 end
   elseif p then En.takeShot(m,nil) else En.playTo(m,90) end
  end
 end
 return goals/n
end
local L={col=1,row=1,power=.62}
local spot,wrong,half=stop(L,{col=3,row=1}),stop(L,{col=1,row=1}),stop(L,{col=3,row=2})
ok(spot<.2 and half>.3 and half<.7 and wrong>.75,string.format("same spot %.2f, wrong height %.2f, wrong side %.2f",spot,half,wrong))
local noDive,noShot,none=stop(L,nil),stop(nil,{col=2,row=1}),stop(nil,nil)
ok(noDive>.2 and noDive<.9 and noShot>.1 and noShot<.9 and none>.1 and none<.9,"nobody's stuck when one doesn't pick")
print(string.format("PASS one against one: goals when he dives to the same spot %.0f%%, right side wrong height %.0f%%, wrong side %.0f%%; no dive %.0f%%, no shot %.0f%%",spot*100,half*100,wrong*100,noDive*100,noShot*100))
-- 8. FREE KICKS (Mark, 25 Dec: "no choice on save with free kicks", "hard to miss the wall"): both pick, aim counts, and
-- against the computer the shot is still only the shooter's
local function freekicks(duel,aim,dive)
 local n,o=0,{goal=0,wall=0}
 while n<1200 do
  local m=En.startMatch(D.CLUBS[math.random(#D.CLUBS)],D.CLUBS[math.random(#D.CLUBS)])
  if duel then m.duel={home={shotsLeft=3,savesLeft=3,choicesLeft=5},away={shotsLeft=3,savesLeft=3,choicesLeft=5}} else m.youShoot,m.youSave,m.youChoose="home","home","home" m.shotsLeft,m.savesLeft,m.choicesLeft=3,3,5 end
  while m.minute<90 or m.pending do
   local p=m.pending
   if p and p.choice then En.takeShot(m,p.choice=="freekick" and {choice="SHOOT"} or nil)
   elseif p and p.freekick then
    ok((p.versus==true)==duel and En.pendingFor(m,p.att.side) and (En.pendingFor(m,p.def.side) and true or false)==duel,"two players: the keeper is asked too; the computer: only you")
    if duel then local k=En.pendingShot(m,p.def.side) ok(k.defend and k.versus and k.freekick and not k.hint,"he dives at a free kick, no hint") end
    local before=(m.home.goals or 0)+(m.away.goals or 0)
    En.takeShot(m,aim,duel and dive or nil)
    local s,k=m.lastShot,m.lastSave
    if duel then ok(k and k.outcome==s.outcome and k.freekick and k.col==4-s.col,"the same free kick from both ends") if dive then ok(k.keeperCol==dive.col,"his own dive: "..s.outcome) end if aim then ok(s.col==aim.col and s.row==aim.row,"his own spot") end end
    n+=1 o[s.outcome]=(o[s.outcome] or 0)+1
   elseif p then En.takeShot(m,nil) else En.playTo(m,90) end
  end
 end
 return o.goal/n,o.wall/n
end
local function aimed(row,power) return {col=1,row=row,power=power or .6} end
local gHigh,wHigh=freekicks(false,aimed(2)) local gLow,wLow=freekicks(false,aimed(1)) local gWeak,wWeak=freekicks(false,aimed(1,.2)) local gNone,wNone=freekicks(false,nil)
ok(wHigh<.12 and wLow>wHigh and wLow<.35 and wWeak>wLow,string.format("the wall: high %.2f, low %.2f, weak %.2f",wHigh,wLow,wWeak))
for _,two in ipairs({false,true}) do local gHard,wHard=freekicks(two,aimed(1,.99),two and {col=1,row=2} or nil) ok(gHard==0 and wHard==0,"too hard: over the bar, not into the wall and not in") end
ok(math.abs(gHigh-gNone)<.06 and math.abs(gLow-gNone)<.06,string.format("no more goals against the computer than before: %.2f %.2f %.2f",gHigh,gLow,gNone))
local gSame=freekicks(true,aimed(2),{col=3,row=2}) local gOther,wDuel=freekicks(true,aimed(2),{col=1,row=2}) freekicks(true,nil,{col=1,row=2}) freekicks(true,aimed(1),nil) freekicks(true,nil,nil)
ok(gSame<.2 and gOther>.45 and wDuel<.12,string.format("the dive counts: right spot %.2f, wrong side %.2f",gSame,gOther))
print(string.format("PASS free kicks: wall high %.0f%%, low %.0f%%, weak %.0f%%, nobody aiming %.0f%%; goals v computer %.0f%% / %.0f%% (left alone %.0f%%); two players: right dive %.0f%%, wrong side %.0f%%",wHigh*100,wLow*100,wWeak*100,wNone*100,gHigh*100,gLow*100,gNone*100,gSame*100,gOther*100))
-- 9. TICKETS: the third player watches, on the real LivePitchServer
do
 local P3=api.p[c3]
 ok(Duel._ctx.pitch==nil and next(P3)~=nil,"no LivePitchServer so far: no tickets")
 players.GetPlayers=function() return {a,b,c3} end
 for _,p in ipairs({a,b,c3}) do p.Parent=players end
 local packets,lists,at={},{},{}
 local make=Instance.new
 Instance.new=function() return {FireClient=function(_,who,x) table.insert(packets,{to=who,x=x})
   ok(who==c3,"only the ticket holder is sent the match")
   -- never anything before BOTH screens have gone past it
   local lo=math.min(at[a] or 0,at[b] or 0)
   for _,e in ipairs(x.events or {}) do ok(at.free or e.minute<lo or lo==90 and not at.cup or lo==120 or lo>=90 and x.final,"event at "..e.minute.." sent with the screens at "..lo) end
   ok(at.free or not x.final or lo>=90,"no final score before both screens have full time")
   local function secrets(v,deep) if type(v)~="table" or deep>5 then return end for k,y in pairs(v) do
    ok(k~="pendingShot" and k~="lastShot" and k~="col" and k~="keeperCol" and k~="aim" and k~="options" and k~="hint" and k~="stopAt" and k~="text" and k~="bench","secret sent: "..tostring(k)) secrets(y,deep+1) end end
   secrets(x.events,0) ok(x.stopAt==nil and (x.info==nil or x.info.notes==nil),"nor where it stops")
  end,OnServerEvent={Connect=function() end}} end
 local L=dofile("LivePitchServer.lua")
 local home=true
 local hook=L.start({Players=players,remotes={},now=function() return t end,every=function() end,
  groundOf=function(p) if home and p==b then return v(0,0,0),false end end})
 Instance.new=make
 Duel._ctx.pitch,Duel._ctx.everyone=hook,function() return players:GetPlayers() end
 Duel._event.FireClient=function(_,who,info) if info.t=="matches" then lists[who]=info elseif info.t=="skip" then skips[who]=info elseif info.t=="ask" or info.t=="againNo" then shown[who]=info end end
 local function report(who,minute) at[who]=minute hook.report(who,minute) end
 local function last(p) local n=notices[p] return n and n[#n] or "" end
 local function sent(kind) local n,x=0,nil for _,q in ipairs(packets) do if q.x.t==kind then n+=1 x=q.x end end return n,x end
 local function go() t+=100 packets,lists,shown,notices,skips,at={},{},{},{},{},{} Duel.ask(a,b) Duel.answer(b,true) ok(pa.duel,"started: "..last(a)) return lists[c3] and lists[c3].list[1] and lists[c3].list[1].id end
 local function buy(p,id) t+=1 Duel.ticket(p,id) end
 local function finishUp(oa,ob)
  oa.report,ob.report=report,report
  local A,B=screen(a,oa),screen(b,ob)
  spawn(function() while next(hook.duels) do hook.tick() task.wait(L.TICK) end end)
  ok(runAll(6000),"it ends") return A,B
 end
 -- no match on: nothing to buy
 P3.coins=12 notices={} buy(c3,1) ok(P3.coins==12 and last(c3):find("is over"),"no match, no coins taken")
 for _,x in ipairs({"1",{},0/0,-1,true}) do buy(c3,x) end buy(c3,nil) ok(P3.coins==12,"rubbish: nothing")
 -- a whole match
 for n=1,12 do
  P3.coins=12
  local id=go()
  ok(lists[c3].new==id and lists[c3].list[1].home==pb.clubName and lists[c3].list[1].away==pa.clubName and lists[c3].price==Duel.TICKET,"the others are told")
  ok(lists[a].new==nil and lists[b].new==nil,"the two players aren't asked")
  buy(a,id) ok(last(a):find("Finish your match") and sent("start")==0,"not your own match")
  local cb=pb.coins
  buy(c3,id) ok(P3.coins==12-Duel.TICKET and sent("start")==1,"paid once, he's in: "..last(c3))
  buy(c3,id) ok(P3.coins==12-Duel.TICKET and sent("start")==2,"twice: no more coins")
  hook.leaveSeat(c3) local n1=#packets hook.tick() ok(#packets==n1 and sent("stop")==2,"LEAVE: nothing more is sent")
  Duel.ticket(c3,id) ok(sent("start")==2,"presses are rate limited") buy(c3,id) ok(P3.coins==12-Duel.TICKET and sent("start")==3,"back in on the same ticket")
  ok(pb.coins==cb,"the club's paid at full time")
  packets={}
  local A,B=finishUp({pace=.3+math.random()*2,think=1+math.random()*14},{pace=.3+math.random()*2,think=1+math.random()*14})
  mirrored(A,B)
  local _,e=sent("end") ok(e and e.final[1]==B.result.homeGoals and e.final[2]==B.result.awayGoals and e.minute==90,"the fan sees the final score")
  local g=0 for _,q in ipairs(packets) do for _,x in ipairs(q.x.events or {}) do if x.kind=="goal" then g+=1 end end end
  ok(g==B.result.homeGoals+B.result.awayGoals,"and every goal once")
  ok(sent("stop")==1 and #lists[c3].list==0,"then it's put away")
  ok((B.result.derbyNews or ""):find("1 fan bought a ticket: %+5 coins") and not (A.result.derbyNews or ""):find("ticket"),"gate money to the home club: "..tostring(B.result.derbyNews))
  buy(c3,id) ok(P3.coins==12-Duel.TICKET and last(c3):find("is over"),"too late: no coins taken")
 end
 -- a poor player; one with a match of his own
 local id=go() P3.coins=Duel.TICKET-1 buy(c3,id) ok(P3.coins==Duel.TICKET-1 and sent("start")==0 and last(c3):find("earn some"),"not enough coins")
 P3.coins=20 P3.live={} buy(c3,id) ok(P3.coins==20 and last(c3):find("Finish your match"),"his own match first") P3.live=nil
 P3.opening=true buy(c3,id) ok(P3.coins==20,"his pack first") P3.opening=nil
 -- his screen can't show it: his coins back, once, and no second go
 buy(c3,id) ok(P3.coins==15,"in") Duel.ticketBack(c3) ok(P3.coins==20 and sent("stop")==1,"coins back") Duel.ticketBack(c3) ok(P3.coins==20,"only once")
 buy(c3,id) ok(P3.coins==20 and sent("start")==1,"no second go")
 -- the challenger leaves: the fan sees the rest
 local A,B=finishUp({leave=30},{}) ok(B.result.duelDone and pa.duel==nil,"finished without him") api.p[a]=pa
 id=go() P3.coins=20 buy(c3,id) packets={} at.free=true -- (he's gone, so only the other screen counts)
 A,B=finishUp({leave=30},{}) api.p[a]=pa
 local _,e=sent("end") ok(P3.coins==15 and e and e.final[1]==B.result.homeGoals,"the challenger left: the fan sees it out")
 -- the owner leaves: his ground's gone, coins back
 id=go() P3.coins=20 buy(c3,id) ok(P3.coins==15,"in") local cb=pb.coins Duel.leaving(b)
 ok(P3.coins==20 and sent("stop")==1 and next(hook.duels)==nil and last(c3):find("home team left"),"the owner left: coins back") ok(pa.duel==nil and #lists[c3].list==0,"and it's off the list")
 -- it can't start after he's paid
 id=go() P3.coins=20 local admit=hook.admit hook.admit=function() error("broken") end buy(c3,id) hook.admit=admit
 ok(P3.coins==20 and last(c3):find("coins back"),"can't start: coins back") Duel.leaving(b)
 -- no ground: no tickets
 home=false go() ok(lists[c3]==nil and next(hook.duels)==nil and pa.duel,"no ground: just the match") Duel.leaving(b)
 -- a fan can't touch the match
 home=true id=go() P3.coins=20 buy(c3,id) local D9=pa.duel local v9,m9=D9.v,D9.m.minute
 ok(api.on(c3,nil)==nil and api.shot(c3,{col=1,row=1,power=.5})==nil,"a fan has no buttons") Duel.skip(c3) hook.report(c3,90) hook.tick()
 ok(D9.v==v9 and D9.m.minute==m9 and D9.home.skipAt==nil and select(2,sent("start")).minute==0,"nothing he sends moves it")
 hook.step(c3,{events={},minute=5},false,{}) ok(sent("stop")==1 and pa.duel==D9,"his own match starts: he's out of his seat")
 Duel.leaving(b)
 -- a SERVER CUP tie between them (Competitions): the fan sees all 120 minutes when there's extra time, and never early
 Duel._ctx.pitch=hook local extra,pens=0,0
 for n=1,40 do
  t+=100 packets,lists,shown,notices,skips,at={},{},{},{},{},{} at.cup=true P3.coins=50 home=true
  local D=Duel.begin(a,b,nil,{contest={name="SERVER CUP",round="FINAL",cup=true},settle=function() return {home={coinsEarned=0},away={coinsEarned=0}} end})
  buy(c3,lists[c3].list[1].id) ok(sent("start")==1,"he's in")
  local A,B=finishUp({pace=.3,think=2},{pace=.6,think=3}) local x,y=A.result,B.result
  ok(x.homeGoals==y.awayGoals and x.contest and x.rematch==nil and x.last==y.last,"both have it")
  local _,e=sent("end") ok(e and e.final[1]==y.homeGoals and e.final[2]==y.awayGoals and e.minute==x.last,"the fan sees it to the end: "..tostring(e and e.minute))
  if x.last==120 then extra+=1 end
  if x.cupPens then pens+=1 ok(x.cupPens.won==y.cupPens.lost and x.cupPens.won~=y.cupPens.won and table.concat(x.cupPens.mine and {#x.cupPens.mine} or {})==tostring(#y.cupPens.theirs) and x.homeGoals==x.awayGoals,"the same shootout, turned round") else ok(x.homeGoals~=x.awayGoals,"somebody won") end
 end
 ok(extra>3 and pens>1,"extra time and penalties seen: "..extra.." "..pens)
 for _,w in ipairs(warned) do ok(false,"no warnings: "..w) end
 print("PASS cup ties between two players: 40 played, "..extra.." to extra time, "..pens.." to penalties, watched by a fan")
 print("PASS tickets: paid once, seen only after both screens, gate money, coins back, nothing secret")
end
-- 10. PENALTY SHOOTOUT: walk up, ask, five each turn about, sudden death; no match on the record; coins capped; REMATCH
do
 local W=Duel._pens.winner
 local function k(x) local o={} for ch in x:gmatch(".") do o[#o+1]=ch=="g" end return o end
 for _,q in ipairs({{"ggg","xx"},{"ggg","xxx","home"},{"gggx","xxg"},{"ggggg","ggggx","home"},{"ggggg","gggg"},{"ggggg","ggggg"},{"gggggx","ggggg"},{"gggggx","gggggg","away"},{"gggggg","gggggg"},{"gggg","xgx","home"},{"xxx","gg"},{"xxx","ggg","away"},{"",""}}) do
  ok(W(k(q[1]),k(q[2]))==q[3],"winner of "..q[1].." v "..q[2]..": "..tostring(W(k(q[1]),k(q[2])))) end
 Duel._ctx.pitch=nil
 local function shooter(who,opt)
  local S={kicks=0,dives=0}
  spawn(function()
   local r=shown[who]
   while r and r.pendingShot do
    local p=r.pendingShot
    ok(p.versus and p.penalty and p.hint==nil and #r.events==0 and r.shootout.kicks==5,"a penalty, one against one, no hint")
    ok((#r.shootout.mine==#r.shootout.theirs)==(p.defend~=true)==S.first or S.first==nil,"turn about")
    if S.first==nil then S.first=not p.defend end
    task.wait(1+math.random()*6)
    if opt.leave and S.kicks+S.dives>=opt.leave then S.left=true Duel.leaving(who) api.p[who]=nil return end
    local aim if not opt.idle then aim=p.defend and {col=math.random(3),row=math.random(2),timing="good"} or {col=math.random(3),row=math.random(2),power=.62} end
    if p.defend then S.dives+=1 else S.kicks+=1 end
    r=api.shot(who,aim)
    if r and not (r.shootout and r.shootout.left) then ok(r.lastShot and (r.lastShot.defend==true)==(p.defend==true),"his own end of it")
     local list=p.defend and r.shootout.theirs or r.shootout.mine ok(list[#list]==(r.lastShot.outcome=="goal"),"the row says what happened") end
    if not opt.idle then task.wait(5) end
   end
   S.result=r
  end)
  return S
 end
 local function start(again)
  shown,notices,skips={},{},{}
  if again then Duel.again(a) else Duel.shootout(a,b.UserId) end
  ok(shown[b] and shown[b].t=="ask" and shown[b].pens and (shown[b].again==true)==(again==true),"he's asked: "..table.concat(notices[a] or {},"|"))
  Duel.answer(b,true) ok(shown[a].shootout and shown[b].shootout and pa.duel,"started")
 end
 Duel._ctx.near=function() return true end
 Duel._ctx.find=function(id) return people[id] end
 pa,pb=api.p[a],api.p[b]
 T+=86400*3 -- (a new day for the coins)
 local rec,xp,fit=pa.record.played+pb.record.played,#pa.history,pa.lastMatch
 local sudden,firsts=0,{}
 for n=1,60 do
  t+=100 T+=n==31 and 86400 or 0
  local ca,cb=pa.coins,pb.coins
  start(n%2==0)
  local A,B=shooter(a,{}),shooter(b,{})
  ok(runAll(900),"it ends")
  local x,y=A.result,B.result
  ok(A.first~=B.first,"one shoots, one dives") firsts[n]=A.first
  ok(x.duelDone and y.duelDone and x.shootout.won==(y.shootout.lost) and x.shootout.won~=y.shootout.won,"one winner")
  ok(x.homeGoals==y.awayGoals and x.awayGoals==y.homeGoals and (x.homeGoals>x.awayGoals)==(x.shootout.won==true),"the score says so too")
  local g=0 for _,q in ipairs(x.shootout.mine) do if q then g+=1 end end ok(g==x.homeGoals,"the row adds up")
  if #x.shootout.mine>5 then sudden+=1 end
  local paid=(n-1)%30<5
  ok(pa.coins-ca==(paid and (x.shootout.won and 20 or 10) or 0) and x.coinsEarned==pa.coins-ca,"coins: "..n.." "..(pa.coins-ca)) ok(pb.coins-cb==y.coinsEarned,"his too")
  ok((x.pensNews==nil)==paid and x.rematch and x.rematch.pens and x.rematch.name=="Bro2","told about it, and a rematch")
  ok(x.pensRecord.w==y.pensRecord.l and x.pensRecord.l==y.pensRecord.w and x.pensRecord.w+x.pensRecord.l==n,"shootout record")
  ok(pa.duel==nil and pb.duel==nil,"both free")
 end
 ok(firsts[1] and not firsts[2],"the other one shoots first in the rematch")
 ok(sudden>5,"sudden death happens: "..sudden)
 ok(pa.record.played+pb.record.played==rec and #pa.history==xp and pa.lastMatch==fit,"it isn't a match")
 -- the record is saved and read back
 local d=pa.derbies[tostring(b.UserId)] ok(d.pw+d.pl==60,"kept")
 -- both put their phones down: it still ends
 t+=100 start() local A,B=shooter(a,{idle=true}),shooter(b,{idle=true}) ok(runAll(900) and A.result.duelDone,"nobody picking: it still ends")
 -- one leaves: the other wins, whatever the score
 for _,n in ipairs({0,1,4}) do
  t+=100 start() local cb,ca=pb.coins,pa.coins A,B=shooter(a,{leave=n}),shooter(b,{}) ok(runAll(900),"it ends")
  if A.left then ok(B.result.shootout.won and B.result.shootout.left and B.result.lastShot==nil and B.result.rematch==nil and pa.duel==nil and pb.duel==nil,"he left: the other one wins")
   ok(table.concat(notices[b],"|"):find("you win the shootout"),"told") ok(pa.coins==ca,"nothing for leaving") end
  api.p[a]=pa
  t+=100 notices={} Duel.again(b) ok(not A.left or notices[b][1]:find("has gone"),"no rematch with somebody who left") 
  Duel.answer(a,false) t+=100
 end
 -- asking: far away, himself, rubbish, nobody there; NOT NOW holds for a minute
 t+=100 notices,shown={},{}
 Duel._ctx.near=function() return false end Duel.shootout(a,b.UserId) ok(not shown[b],"too far away")
 Duel._ctx.near=function() return true end
 for _,x in ipairs({a.UserId,0/0,-1,"202",{}}) do Duel.shootout(a,x) end Duel.shootout(a,nil) ok(next(shown)==nil,"rubbish: nobody's asked")
 Duel.shootout(a,b.UserId) ok(shown[b],"asked") Duel.answer(b,false) shown={} t+=15 Duel.shootout(a,b.UserId) ok(not shown[b] and notices[a][#notices[a]]:find("said not now"),"not again straight away: "..notices[a][#notices[a]])
 t+=60 Duel.shootout(a,b.UserId) ok(shown[b],"a minute later is fine") Duel.answer(b,false)
 -- REMATCH: a match again, at the other one's ground; both pressing it starts it, with nothing to answer
 t+=100 match({},{}) t+=100 shown,notices={},{}
 Duel.again(a) ok(shown[b].again and not shown[b].pens and not pa.duel,"he's asked") Duel.again(b) ok(pa.duel and pa.duel.home.player==b and pa.duel.away.player==a and not pa.duel.pens,"both pressed: on, at the other ground")
 local A,B=screen(a,{}),screen(b,{}) ok(runAll(4000),"played") mirrored(A,B) ok(A.result.rematch and A.result.rematch.name=="Bro2","and again")
 shown={} Duel.again(a) ok(shown[b] and shown[b].again and not (shown[a] and shown[a].t=="againNo"),"asked: the button waits")
 Duel.answer(b,false) ok(shown[a] and shown[a].t=="againNo","he said no: the button's ready again")
 shown={} Duel.again(a) ok(shown[a] and shown[a].t=="againNo" and not shown[b],"refused: the button's ready again")
 t+=400 notices={} Duel.again(a) ok(notices[a][1]:find("has gone"),"too late")
 for _,w in ipairs(warned) do ok(false,"no warnings: "..w) end
 print("PASS shootouts: 60 played, "..sudden.." to sudden death, turn about, coins capped, record kept, leaving, NOT NOW, rematch both ways")
end
-- 11. A SHOOTOUT AGAINST THE COMPUTER: nobody else needed; coins capped, a better club after every win, nothing on the match record
do
 local pa=api.p[a] local solo=function() t+=2 shown[a]=nil Duel._pens.solo(a) return shown[a] end
 local function play(clever)
  local r=solo() ok(r and r.solo and r.backTo=="HUB" and r.shootout and r.pendingShot and not r.duel and pa.duel and pa.duel.solo,"it starts at once")
  local n=0
  while r.pendingShot do
   local p=r.pendingShot n+=1 ok(n<60,"it ends")
   ok(not p.versus and (p.defend==true)==(#r.shootout.mine>#r.shootout.theirs) and #r.events==0 and r.cupPens==nil,"you shoot, then you save")
   local aim
   if clever==nil then aim=nil
   elseif p.defend then aim={col=clever and p.hint or math.random(3),row=clever and p.hintRow or math.random(2),timing="good"}
   else aim={col=math.random(3),row=math.random(2),power=clever and (p.sweet[1]+p.sweet[2])/2 or math.random()} end
   r=api.shot(a,aim) ok(r and r.lastShot,"the kick's shown") local list=p.defend and r.shootout.theirs or r.shootout.mine ok(list[#list]==(r.lastShot.outcome=="goal"),"the row says what happened")
  end
  ok(r.shootout.won~=r.shootout.lost and (r.homeGoals>r.awayGoals)==(r.shootout.won==true) and pa.duel==nil and pa.live==nil,"one winner, and he's free")
  return r
 end
 local played,hist,last=pa.record.played,#pa.history,pa.lastMatch
 for name,clever in pairs({clever=true,wild=false}) do
  local won,kicks,foes,before=0,0,{},nil
  for n=1,300 do
   if n%6==1 then T+=86400 end
   local coins,run,best=pa.coins,pa.solo.run,pa.solo.best
   local r=play(clever) local W=r.shootout.won==true
   won+=W and 1 or 0 kicks+=#r.shootout.mine+#r.shootout.theirs
   ok(pa.coins-coins==(n%6==0 and 0 or W and 20 or 10) and r.coinsEarned==pa.coins-coins and (r.pensNews~=nil)==(n%6==0),"coins: 5 a day")
   ok(pa.solo.run==(W and run+1 or 0) and pa.solo.best==math.max(best,pa.solo.run) and r.soloRecord.run==pa.solo.run,"the run")
   ok(r.away~=before,"never the same club twice running") before=r.away
   local k=math.min(run,10) foes[k]=foes[k] or {0,0} foes[k][1]+=1 for _,e in ipairs(r.awayXI) do foes[k][2]+=e.ovr or e.player and e.player.ovr or 0 end
  end
  local s="" for k=0,10 do if foes[k] then s..=string.format(" %d:%.0f",k,foes[k][2]/foes[k][1]/11) end end
  print(string.format("  solo shootouts, %s: won %.0f%%, %.1f kicks, best run %d, their level after so many wins:%s",name,won/3,kicks/300,pa.solo.best,s))
  if name=="clever" then ok(won/3>60 and won/3<96,"reading the clues pays, but it's no walkover: "..won/3) else ok(won/3>20 and won/3<60,"just guessing: "..won/3) end
 end
 play(nil) -- (never picks: the stats take every kick)
 ok(pa.record.played==played and #pa.history==hist and pa.lastMatch==last,"it isn't a match")
 -- pressed twice, in a match, a pack open, rubbish, leaving, a screen that went wrong
 local r=solo() local D=pa.duel ok(r and D,"on") ok(solo()==nil and pa.duel==D,"not two at once")
 ok(api.on(a,nil)==nil and pa.duel==D,"PLAY ON does nothing") Duel.skip(a) ok(pa.duel==D,"nor does SKIP") api.shot(a,{col=9,row="x",power=0/0}) ok(pa.duel==D or pa.duel==nil,"rubbish is no pick")
 pa.duel=D local coins=pa.coins Duel.leaving(a) ok(pa.duel==nil and pa.coins==coins,"left: nothing paid, nothing stuck")
 local later=Duel._ctx.later local jobs={} Duel._ctx.later=function(s,f) jobs[#jobs+1]=f end
 solo() ok(pa.duel,"on") t+=100 jobs[#jobs]() ok(pa.duel,"still on") t+=100 jobs[#jobs]() ok(pa.duel==nil,"a dead screen doesn't lock him out") Duel._ctx.later=later
 pa.opening=true ok(solo()==nil and pa.duel==nil,"pack first") pa.opening=nil pa.live={} ok(solo()==nil and pa.duel==nil,"match first") pa.live=nil
 for _,w in ipairs(warned) do ok(false,"no warnings: "..w) end
 print("PASS shootouts against the computer")
end
print("PASS duel: "..checks.." checks")
