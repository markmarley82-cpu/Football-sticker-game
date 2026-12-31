-- Quick choices, coin toss, cards and Man of the Match (branch match-choices): the real MatchEngine,
-- StickerServer and FootballData with in-memory mocks. 500-match simulations (no choices / default /
-- smart / poor chooser), timeouts, no back-to-back stops, bad picks from the client, red card bans, MOTM.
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
-- readSkin sits just above JOINING AND LEAVING, so it's in `server` already; the snapshot helpers are further down
local snaps=assert(src:match('(%-%- your saved team as it takes the field now.-)%-%- league clubs, weakest first'),"snapshot block")
local api=assert(load(server..snaps..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,
 shot=TakeShotRemote.OnServerInvoke,challenge=challenge,myTeam=myTeamForMatch,injuries=updateInjuries,
 suspensions=updateSuspensions,giveXP=giveXP,state=stateFor,fullTime=fullTime,autoTeam=autoTeam,
 RED_CARD_BAN=RED_CARD_BAN,MOTM_XP=MOTM_XP}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end

------------------------------------------------------------
-- 1. 500-match simulations: no choices / default chooser / smart chooser / poor chooser.
-- Match i uses the same two clubs and the same random start in every run.
------------------------------------------------------------
local N=500
local function sim(chooser, interactive, seed)
 local st={hg=0,ag=0,w=0,d=0,l=0,stops=0,choices=0,shots=0,saves=0,pens=0,b2b=0,yel=0,red=0,straight=0,redMatches=0,kinds={},motmHome=0,calls=0}
 for i=1,N do
  math.randomseed(seed*100003+i)
  local a=D.CLUBS[math.random(#D.CLUBS)] local b=D.CLUBS[math.random(#D.CLUBS)]
  local m=E.startMatch(a,b)
  if interactive then
   m.youShoot="home" m.shotsLeft=E.YOUR_SHOTS m.youSave="home" m.savesLeft=E.YOUR_SAVES
   if chooser then m.youChoose="home" m.choicesLeft=E.CHOICES end
  end
  local last,second,guard=-99,false,0
  while true do
   guard+=1 assert(guard<500,"match stuck")
   local p=m.pending
   if p then
    st.stops+=1
    -- a free kick SHOOT goes straight into YOUR SHOT the same minute: one moment, not two stops back to back
    if p.minute-last<5 and not p.freekick then st.b2b+=1 end
    last=p.minute
    if p.choice then
     st.choices+=1 st.kinds[p.choice]=(st.kinds[p.choice] or 0)+1
     local view=E.pendingShot(m)
     ok(view.choice==p.choice and #view.options>=2 and view.default==p.default,"choice view")
     for _,o in ipairs(view.options) do ok(o.q==nil and type(o.label)=="string","no answers sent to the screen") end
     E.takeShot(m,chooser(m))
    else
     if p.penalty then st.pens+=1 elseif p.defend then st.saves+=1 else st.shots+=1 end
     E.takeShot(m,nil)
    end
    ok(m.pending~=p,"stop resolved")
   end
   if m.minute>=90 and not m.pending then break end
   if not m.pending then
    local stop=math.min(second and 90 or 45,(math.floor(m.minute/5)+1)*5)
    if m.minute==45 then second=true stop=50 end
    E.playTo(m,stop)
   end
  end
  local r=E.result(m)
  st.hg+=r.homeGoals st.ag+=r.awayGoals
  if r.homeGoals>r.awayGoals then st.w+=1 elseif r.homeGoals==r.awayGoals then st.d+=1 else st.l+=1 end
  local reds=0
  for _,c in ipairs(r.cards) do if c.card=="yellow" then st.yel+=1 else st.red+=1 reds+=1 end end
  for _,ev in ipairs(r.events) do
   if ev.kind=="card" and ev.card=="red" and not ev.second then st.straight+=1 end
   if ev.kind=="choice" and ev.step=="call" then st.calls+=1 end
  end
  if reds>0 then st.redMatches+=1 end
  -- a man sent off plays no more part
  local off={}
  for _,c in ipairs(r.cards) do if c.card=="red" then off[c.side.."|"..c.name]=c.minute end end
  for _,ev in ipairs(r.events) do
   if (ev.kind=="goal" or ev.kind=="save" or ev.kind=="miss") and ev.who then
    local at=off[ev.side.."|"..ev.who]
    ok(not at or ev.minute<=at,"a man sent off can't shoot: "..ev.who)
   end
  end
  ok(r.motm and r.motm.name and (r.motm.side=="home" or r.motm.side=="away"),"a man of the match")
  if r.motm.side=="home" then st.motmHome+=1 end
 end
 return st
end
local function default(m) return nil end
local function smart(m)
 local c=m.pending
 local me,them=m.sides[1],m.sides[2]
 if c.choice=="allout" then return {choice="ALLOUT"} end
 if c.choice=="tenmen" then return {choice=me.goals>them.goals and "TIGHT" or "ATTACK"} end
 local best,bq=nil,0
 for k,q in pairs(c.q) do if q>bq then best,bq=k,q end end
 return {choice=best or c.default}
end
local function poor(m)
 local c=m.pending
 local worst,wq=nil,1
 for k,q in pairs(c.q) do if q<wq then worst,wq=k,q end end
 return {choice=worst}
end
local function pct(x) return 100*x/N end
local function line(name,s)
 local k={} for n,v in pairs(s.kinds) do table.insert(k,string.format("%s %.2f",n,v/N)) end table.sort(k)
 print(string.format("  %-10s goals %.2f - %.2f  W %.1f%% D %.1f%% L %.1f%%  stops %.2f a match (choices %.2f, your shots %.2f, saves %.2f, penalties %.2f)",
  name,s.hg/N,s.ag/N,pct(s.w),pct(s.d),pct(s.l),s.stops/N,s.choices/N,s.shots/N,s.saves/N,s.pens/N))
 print(string.format("  %-10s cards: %.2f yellows, %.3f reds (%.3f straight) a match, a red in %.1f%% of matches; MOTM yours %.1f%%",
  "",s.yel/N,s.red/N,s.straight/N,pct(s.redMatches),pct(s.motmHome)))
 if #k>0 then print("  "..string.rep(" ",11).."choices a match: "..table.concat(k,", ")) end
end
local SEED=11
local before=sim(nil,true,SEED)  -- your shots and saves only (as on main)
local dflt=sim(default,true,SEED) -- choices, nobody pressing (or the timer running out)
local best=sim(smart,true,SEED)  -- the best call every time
local worst=sim(poor,true,SEED)  -- the worst call every time
local auto=sim(nil,false,SEED)   -- challenges, cups, CL: no stops at all
print(string.format("Simulations, %d matches each (random clubs, you at home):",N))
line("no choices",before) line("default",dflt) line("smart",best) line("poor",worst) line("automatic",auto)
ok(dflt.choices/N>=3.5 and dflt.choices/N<=6,"4-6 choices a match: "..dflt.choices/N)
ok(dflt.b2b==0 and best.b2b==0 and worst.b2b==0,"never two stops back to back")
ok(math.abs(dflt.hg-before.hg)/N<0.25 and math.abs(dflt.ag-before.ag)/N<0.25,"default chooser: goal rates close to before")
ok(best.w-dflt.w>=N*0.02 and best.w-dflt.w<=N*0.15,string.format("smart wins more, but not loads more: %.1f v %.1f",pct(best.w),pct(dflt.w)))
ok(worst.w<=dflt.w+N*0.02,"a poor call never helps")
ok(dflt.yel/N>=2 and dflt.yel/N<=4,"2-4 yellows a match: "..dflt.yel/N)
ok(dflt.straight/N>=0.03 and dflt.straight/N<=0.15,"a straight red about 1 match in 12: "..dflt.straight/N)
ok(auto.choices==0 and auto.stops==0,"no stops in automatic matches")
ok(dflt.calls==dflt.choices and best.calls==best.choices,"every choice gets a call line: "..dflt.calls.." "..dflt.choices)
print("PASS simulations")

------------------------------------------------------------
-- 2. the engine: kinds, defaults, invalid picks, timeouts, nudges, sent off
------------------------------------------------------------
math.randomseed(99)
local function newMatch()
 local m=E.startMatch(D.CLUBS[1],D.CLUBS[2])
 m.youShoot="home" m.shotsLeft=E.YOUR_SHOTS m.youSave="home" m.savesLeft=E.YOUR_SAVES m.youChoose="home" m.choicesLeft=E.CHOICES
 return m
end
local seenKinds,invalidOk,timeoutOk,picks={},0,0,0
local flags=0
local junk={{choice="HACK"},{choice=5},"SHOOT",{choice="GOAL"},{}}
for n=1,300 do
 local guard2=0
 local m=newMatch()
 local k=0
 while m.minute<90 or m.pending do
  local p=m.pending
  guard2=(guard2 or 0)+1 if guard2>2000 then error("stuck at "..m.minute.." "..tostring(p and (p.choice or "shot"))) end
  if p and p.choice then
   k+=1
   seenKinds[p.choice]=true
   local before=#m.events
   if (n+k)%3==0 then
    -- the screen sends rubbish: the safe default is played
    E.takeShot(m,junk[(n+k)%5+1])
    local call
    for i=before+1,#m.events do if m.events[i].step=="call" then call=m.events[i].call end end
    ok(call==p.default,"invalid pick = default ("..tostring(call)..")")
    invalidOk+=1
   elseif (n+k)%3==1 then
    -- nobody answers: the next playTo plays the default (the timeout)
    E.playTo(m,math.min(90,m.minute+5))
    local call
    for i=before+1,#m.events do if m.events[i].step=="call" then call=m.events[i].call break end end
    ok(call==p.default,"timeout = default")
    timeoutOk+=1
   else
    local keys={} for key in pairs(p.q) do table.insert(keys,key) end table.sort(keys)
    local pick=keys[(n+k)%#keys+1]
    E.takeShot(m,{choice=pick})
    ok(p.picked==pick,"picked "..pick)
    picks+=1
    if pick=="ALLOUT" then ok(m.sides[1].nudge and m.sides[1].nudge.attack>1,"all out attack pushes for a while") end
   end
  elseif p then
   E.takeShot(m,nil)
  else
   E.playTo(m,math.min(90,(math.floor(m.minute/5)+1)*5))
  end
 end
 -- an offside or a dive never shares its minute with a choice, your shot or your save (or anything else)
 local at={}
 for _,ev in ipairs(m.events) do at[ev.minute]=(at[ev.minute] or 0)+1 end
 for _,ev in ipairs(m.events) do if ev.kind=="offside" or ev.kind=="dive" or ev.dive then flags+=1 ok(at[ev.minute]==1,"on its own: "..ev.kind.." "..ev.minute) end end
end
ok(flags>100,"offsides and dives in matches with choices too: "..flags)
for _,kind in ipairs({"freekick","corner","counter","pressure","allout","tenmen"}) do ok(seenKinds[kind],"seen a "..kind) end
ok(invalidOk>10 and timeoutOk>10 and picks>10,"invalid, timeout and real picks tried")
-- a man sent off can't be replaced, and his minutes stop
local m=newMatch()
m.youChoose=nil
E.playTo(m,10)
if m.pending then E.takeShot(m,nil) end
local victim=m.sides[1].xi[3]
victim.sentOff,victim.offAt=true,m.minute
m.sides[1].reds=1
m.dirty=true
ok(not E.substitute(m,"home",3,D.CLUBS[1].squad[#D.CLUBS[1].squad],nil,100),"no sub for a man sent off")
E.playTo(m,20)
if m.pending then E.takeShot(m,nil) end
local r=E.result(m)
ok(r.played.home[3].minutes==victim.offAt,"his minutes stop when he's sent off")
ok(E.MOTM_POINTS.goal==3 and E.MOTM_POINTS.assist==2 and E.MOTM_POINTS.red<0,"MOTM points")
print(string.format("PASS engine: every kind seen, %d invalid picks and %d timeouts played the default, %d real picks, no sub for a man sent off",invalidOk,timeoutOk,picks))

------------------------------------------------------------
-- 3. the server: PlayMatch / TakeShot with choices, rubbish from the client, the 240 s finish,
-- red card bans (2 matches) and Man of the Match XP, saved and loaded
------------------------------------------------------------
local p1={Name="Kid",DisplayName="Kid",UserId=1}
people[1]=p1
api.p[p1]=api.load(p1)
local pa=api.p[p1]
local function play(club, pickFn)
 t+=100
 local res=api.match(p1,club)
 local choices,interactive=0,res and res.interactive
 for _=1,200 do
  assert(res,"match failed to advance")
  if res.tooSoon or res.coinsEarned~=nil then return res,choices,interactive end
  if res.pendingShot and res.pendingShot.choice then
   choices+=1
   res=api.shot(p1,pickFn(res.pendingShot))
  elseif res.pendingShot then res=api.shot(p1,nil)
  elseif res.halfTime then res=api.half(p1,{})
  else res=api.on(p1) end
 end
 error("match did not finish")
end
local total,bad,calls=0,0,0
for n=1,8 do
 local res,c,inter=play(D.CLUBS[n].name,function(ps)
  ok(ps.options and ps.title and ps.default,"choice payload")
  for _,o in ipairs(ps.options) do ok(o.q==nil,"no answers in the payload") end
  if n%2==0 then bad+=1 return ({ "SHOOT", {choice="X"}, {choice={}}, {choice=ps.options[1].key.."!"} })[n%4+1] end
  return {choice=ps.options[1].key}
 end)
 total+=c
 ok(inter==true,"normal match is interactive (coin toss, choices)")
 ok(res.motm and res.motm.name,"full time has a Man of the Match")
 for _,ev in ipairs(res.events) do if ev.kind=="choice" and ev.step=="call" then calls+=1 end end
end
ok(total>=16 and calls>=total-4,"choices over 8 matches: "..total)
-- half-time subs, then the second half (bookings come after the re-rate, so a man just on has his stats)
for n=1,6 do
 t+=100
 local res=api.match(p1,D.CLUBS[20+n].name)
 for _=1,100 do
  if res.halfTime then break end
  if res.pendingShot then res=api.shot(p1,nil) else res=api.on(p1) end
 end
 ok(res.halfTime and #res.bench>0,"half time with a bench")
 local subs={}
 for i=1,math.min(3,#res.bench) do subs[i]={slot=8+i,key=res.bench[i].key} end
 res=api.half(p1,{style="ATTACK",subs=subs})
 ok(res,"second half after three subs")
 for _=1,100 do
  if res.coinsEarned~=nil then break end
  if res.pendingShot then res=api.shot(p1,nil) else res=api.on(p1) end
  ok(res,"plays on after subs")
 end
 ok(res.coinsEarned~=nil,"finished after half-time subs")
end
ok(bad>0,"rubbish sent")
print(string.format("PASS server: %d choices in 8 matches, %d bad picks played safe",total,bad))
-- left on a choice: the 240 s finish plays it out with the default
t+=100
local res=api.match(p1,D.CLUBS[9].name)
for _=1,60 do
 if res.pendingShot and res.pendingShot.choice then break end
 if res.pendingShot then res=api.shot(p1,nil) elseif res.halfTime then res=api.half(p1,{}) else res=api.on(p1) end
 if res.coinsEarned~=nil then break end
end
ok(res.pendingShot and res.pendingShot.choice,"stopped on a choice")
local played=pa.record.played
local fine,_,out=pcall(api.fullTime,p1,pa)
ok(fine and out and out.coinsEarned and pa.record.played==played+1 and pa.live==nil,"left on a choice: finished for you")
-- challenges play straight through: nothing waiting, no choices
local p2={Name="Pal",DisplayName="Pal",UserId=2}
people[2]=p2
api.p[p2]=api.load(p2)
t+=100
api.challenge(p1,p2)
ok(pa.live==nil,"challenge left nothing waiting")

-- red card ban: 2 of your matches; Auto Pick and kick-off cover skip him; then he's back
local key=pa.team.slots[2]
local name=D.BY_KEY[key].player.name
local news=api.suspensions(pa,{cards={{side="home",card="red",key=key,name=name,minute=60}}},"home")
ok(pa.suspended[key]==api.RED_CARD_BAN and api.RED_CARD_BAN==2 and news[1]:find("suspended"),"red card = banned for 2")
local team=api.myTeam(pa)
local plays=false
for _,x in ipairs(team.lineup) do if x.key==key then plays=true end end
ok(not plays,"suspended man covered at kick off")
local said=false for _,l in ipairs(team.cover) do if l:find("suspended") then said=true end end
ok(said,"cover line says suspended")
ok(api.state(pa).suspended[key]==2,"state sends the ban")
local auto=api.autoTeam(pa,"4-4-2")
ok(not table.find(auto.slots,key),"Auto Pick leaves him out")
api.suspensions(pa,{cards={}},"home")
ok(pa.suspended[key]==1,"one match served")
api.save(p1,pa,true)
ok(api.load(p1).suspended[key]==1,"ban saved and loaded")
api.suspensions(pa,{cards={}},"home")
ok(pa.suspended[key]==nil,"two matches served: back")
-- the player-manager can be banned too
api.suspensions(pa,{cards={{side="home",card="red",key="ME|1",name="Kid",minute=70}}},"home")
ok(pa.suspended["ME|1"]==2,"player-manager banned")
api.save(p1,pa,true)
ok(api.load(p1).suspended["ME|1"]==2,"his ban saved")
local covered=true
for _,x in ipairs(api.myTeam(pa).lineup) do if x.key=="ME|1" then covered=false end end
ok(covered,"banned player-manager sits out")
pa.suspended["ME|1"]=nil
-- their reds don't ban your men
api.suspensions(pa,{cards={{side="away",card="red",key=key,name=name}}},"home")
ok(pa.suspended[key]==nil,"opponent's red: no ban for you")
-- a real match counts the ban down
pa.suspended[key]=2
play(D.CLUBS[10].name,function() return nil end)
ok(pa.suspended[key]==1,"a match played counts the ban down")
pa.suspended[key]=nil
-- bad saves cleaned
api.save(p1,pa,true)
store["player_1"].suspended={[key]="9",["Nope|x"]=2,[5]=1}
store["player_1"].motm={[key]=-3,["ME|1"]="4"}
local cleaned=api.load(p1)
ok(cleaned.suspended[key]==2 and cleaned.suspended["Nope|x"]==nil,"bad bans cleaned")
ok(cleaned.motm[key]==nil and cleaned.motm["ME|1"]==4,"bad MOTM counts cleaned")

-- Man of the Match: +5 XP and one on his count, only if he's yours
local skey=pa.team.slots[5]
local sname=D.BY_KEY[skey].player.name
local xp0=pa.xp[skey] or 0
local m0=pa.motm[skey] or 0
local _,mline=api.giveXP(pa,{homeGoals=1,awayGoals=0,events={},played={home={{key=skey,minutes=90}}},motm={side="home",name=sname,key=skey}},"home")
ok((pa.xp[skey] or 0)-xp0==D.XP_PER_MATCH+D.XP_FOR_A_WIN+api.MOTM_XP,"MOTM +5 XP: "..tostring((pa.xp[skey] or 0)-xp0))
ok(pa.motm[skey]==m0+1 and mline and mline:find("Man of the Match"),"MOTM counted and told")
local _,mline2=api.giveXP(pa,{homeGoals=0,awayGoals=1,events={},played={home={{key=skey,minutes=90}}},motm={side="away",name=sname,key=skey}},"home")
ok(mline2==nil and pa.motm[skey]==m0+1,"their man of the match: nothing for you")
local mx=pa.me.xp
api.giveXP(pa,{homeGoals=0,awayGoals=0,events={},played={home={{key="ME|1",minutes=90}}},motm={side="home",name="Kid",key="ME|1"}},"home")
ok(pa.me.xp-mx==D.XP_PER_MATCH+api.MOTM_XP and pa.motm["ME|1"]>=1,"player-manager MOTM on his own ladder")
api.save(p1,pa,true)
ok(api.load(p1).motm[skey]==m0+1,"MOTM count saved")
ok(api.state(pa).motm[skey]==m0+1,"state sends MOTM counts")
print("PASS bans (2 matches), Man of the Match XP and counts, save/load, bad saves")

-- YOUNG PROSPECTS (SCOUT): a prospect in your team grows to his next card as his XP passes
-- Data.PROSPECT_GROW (same lad, XP comes with him, the younger card goes); saved and loaded
local pk=D.prospectKey(4242,1)
local pe=D.BY_KEY[pk]
ok(pe and pe.prospect and pe.prospect.stage==1,"prospect entry from its key")
pa.collection[pk]={count=1,shiny=0}
pa.team.slots[6]=pk
pa.xp[pk]=D.PROSPECT_GROW[2]-5
-- everything else kept by his card comes too (21 Dec): growing isn't a way out of a ban or an injury
pa.suspended[pk],pa.injuries[pk],pa.shirtNumbers[pk],pa.motm[pk],pa.fitness[pk]=2,1,77,3,40
local gline=api.giveXP(pa,{homeGoals=0,awayGoals=0,events={},played={home={{key=pk,minutes=90}}}},"home")
local pk2=D.prospectKey(4242,2)
ok(pa.team.slots[6]==pk2 and pa.collection[pk]==nil and pa.collection[pk2] and pa.collection[pk2].count==1,"prospect grew to stage 2 in the team")
ok((pa.xp[pk2] or 0)>=D.PROSPECT_GROW[2] and pa.xp[pk]==nil,"his XP came with him")
for _,x in ipairs({{"suspended",2},{"injuries",1},{"shirtNumbers",77},{"motm",3},{"fitness",40}}) do
 ok(pa[x[1]][pk2]==x[2] and pa[x[1]][pk]==nil,"his "..x[1].." came with him ("..tostring(pa[x[1]][pk2])..")")
end
ok(gline and gline:find("has grown") and D.BY_KEY[pk2].player.ovr>pe.player.ovr,"told he's grown: "..tostring(gline))
api.save(p1,pa,true)
local back=api.load(p1)
ok(back.collection[pk2] and back.collection[pk2].count==1 and back.team.slots[6]==pk2,"grown prospect saved and loaded")
ok(api.state(pa).scout and api.state(pa).scout.price>=0,"state sends the scout prices")
print("PASS young prospect grows in the team, XP carried, saved and loaded")
-- YOUR FIRST MATCH (31 Dec, docs/FIRST-MATCH-PLAN.md): a shot at 2', a save at 32', a shot at 74', nothing else to answer and
-- nothing before the first of them; it counts as played after 20 s; the second match is the usual one
do
 local function newLad(id) local p={UserId=id,Name="F"..id,DisplayName="F"..id} local q=api.load(p) api.p[p]=q q.lastMatch=-1e9 return p,q end
 local function through(p,q,aim) local seen,out={},nil
  for _=1,200 do local l=q.live if not l then break end local x=l.m.pending
   if x then seen[#seen+1]=(x.choice or x.defend and "save" or "shot")..x.minute out=api.shot(p,aim and aim(x)) elseif l.m.minute==45 and not l.secondHalf then out=api.half(p,{}) else out=api.on(p) end end
  return table.concat(seen," "),out end
 local won,goals,chances=0,0,0
 for i=1,150 do
  math.randomseed(i*31) local p,q=newLad(700000+i)
  local r=api.match(p,nil,"next") ok(r.first and r.pendingShot and r.pendingShot.minute==2 and not r.pendingShot.defend and not r.pendingShot.choice,"your shot first")
  for _,e in ipairs(r.events) do ok(e.minute==2 or e.kind=="card" or e.kind=="injury" or e.minute==0,"nothing before it: "..e.kind.." "..e.minute) end
  local said,out=through(p,q,i%2==0 and function(x) return x.defend and {col=2,row=1,timing="good"} or {col=1,row=1,power=0.7} end)
  ok(said=="shot2 save32 shot74","these three and no more: "..said)
  local yours,n=0,0 for _,e in ipairs(out.events) do if e.yours then yours+=1 end if e.kind=="goal" then n+=1 end end
  ok(yours==(i%2==0 and 3 or 1) and n==out.homeGoals+out.awayGoals,"the ones you took (and any save) are yours, and the score adds up: "..yours)
  if out.homeGoals>out.awayGoals then won+=1 end goals+=n
  if i<=20 then q.lastMatch=-1e9 local r2=api.match(p,nil,"next") ok(not r2.first and q.live.m.moments==nil and q.live.m.choicesLeft and q.live.m.shotsLeft>=2,"the second match is the usual one") through(p,q) end
 end
 ok(won>120 and won<150,"most first matches are won, not all of them: "..won.." of 150")
 -- left to the stats half way (skipped, or the player's gone): nobody waits for the rest of them
 local p,q=newLad(799001) api.match(p,nil,"next") api.fullTime(p,q) ok(not q.live and q.record.played==1,"played out")
 print("PASS first match: a shot, a save and a shot, "..won.." of 150 won, "..string.format("%.1f",goals/150).." goals a match")
end
print("ALL PASS: "..checks.." checks")
