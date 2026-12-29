-- SERVER CUP TIES PLAYED LIVE (Competitions, StickerServer tieSolo / tieDuel, DuelServer): whole cups on a clock, with players who
-- play, say no, ignore the card, leave half way or put the phone down. Nobody's ever stuck, and every score and prize adds up.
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
function store:SetAsync(k,v) self[k]=copy(v) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
local delayed={}
task={wait=function(n) return n or 0.03 end,delay=function(s,f) table.insert(delayed,{s=s,f=f}) end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={AnalyticsService={LogOnboardingFunnelStepEvent=function() end},HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end,GetOrderedDataStore=function() return {SetAsync=function() end,GetSortedAsync=function() return {GetCurrentPage=function() return {} end} end} end},
 ReplicatedStorage=storage,RunService={IsStudio=function() return false end}}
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
local block=assert(src:match('\n(%-%- COMPETITIONS:.-)Players%.PlayerAdded:Connect%(onJ'),"block found")
block=block:gsub("arch = archShow,","arch = archShow, noLoops = true,")
modules.DuelServer=dofile("DuelServer.lua")
modules.Missions=nil -- (a great call in a cup tie counts for the daily mission: left out here, so the coins are the cup's own)
script.Parent.FindFirstChild=function(_,k) return k=="DuelServer" and k or nil end
players.GetPlayers=function() local l={} for _,p in pairs(people) do l[#l+1]=p end table.sort(l,function(x,y) return x.UserId<y.UserId end) return l end
local api=assert(load(server.."\nTrade.server=nil Comp=dofile('Competitions.lua')\n"..block..[[
return {load=loadProfile,save=saveProfile,p=profiles,Duel=DuelHook,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,Comp=Comp,remotes=remotes,finish=fullTime,
 half=SecondHalfRemote.OnServerInvoke,play=PlayMatchRemote.OnServerInvoke,show=ChallengeResultEvent,notice=NoticeEvent}
]]))()
local C,Duel=assert(api.Comp,"cups started: "..table.concat(warned," / ")),assert(api.Duel,"duels started")
task.spawn=spawn -- (League Arch's display runs on its own from here)
warned={}
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function find(name) for _,o in ipairs(api.remotes:GetChildren()) do if o.Name==name then return o end end end
local compFn,newsEv=find("Competition"),find("CompetitionNews")
local function ask(p,what) return compFn.OnServerInvoke(p,what) end

local kind={} -- UserId -> how he behaves
local notices,busy,lastOut,count={},{},{},{solo=0,duel=0,extra=0,pens=0,left=0,down=0,cups=0,party=0,held=0}
api.notice.FireClient=function(_,p,m) notices[p.UserId]=notices[p.UserId] or {} table.insert(notices[p.UserId],m) end
Duel._event.FireClient=function() end
local gaveUp={} -- UserId -> he left with his match still on (both leaving: only the first)
local function gone(p) -- as PlayerRemoving does it
 gaveUp[p.UserId]=api.p[p]~=nil and (api.p[p].live~=nil or api.p[p].duel~=nil) or nil
 people[p.UserId]=nil p.Parent=nil
 Duel.leaving(p)
 if api.p[p] and api.p[p].live then api.finish(p,api.p[p],true) end
 if api.p[p] then api.save(p,api.p[p],true,true) end api.p[p]=nil count.left+=1
end
-- his match screen: answers every stop, asks for the next part
api.show.FireClient=function(_,p,first)
 ok(not busy[p],"one match at a time") busy[p]=true
 local k=kind[p.UserId]
 ok(first.contest and first.contest.name=="SERVER CUP" and first.contest.cup and first.backTo=="CUPS","it says which cup")
 ok((first.duel~=nil)~=(first.cupTie==true),"against a player or the computer") count[first.duel and "duel" or "solo"]+=1
 ok(not first.derby and first.home==api.p[p].clubName,"he's the home side on his screen")
 spawn(function()
  local r,n=first,0
  while true do
   task.wait(k=="slow" and 9 or 3) n+=1 ok(n<140,"it ends")
   if k=="leaves" and r.minute>=30 then gone(p) return end
   if k=="down" and r.minute>=20 then count.down+=1 task.wait(1500) busy[p]=nil return end
   local q
   if r.pendingShot then local s=r.pendingShot
    if s.choice then q=api.shot(p,{choice=s.options[1].key}) elseif s.defend then q=api.shot(p,{col=math.random(3),row=math.random(2),timing="good"}) else q=api.shot(p,{col=math.random(3),row=math.random(2),power=.65}) end
   elseif r.halfTime then q=api.half(p,{}) else q=api.on(p) end
   if q==nil then break end -- (finished without him)
   r=q
   if r.coinsEarned then break end
  end
  if r.coinsEarned then
   lastOut[p.UserId]=r
   ok(r.coinsEarned==0 and not r.rematch and r.competition and r.contest.cup,"full time: "..tostring(r.competition))
   if r.extraTime then count.extra+=1 end if r.cupPens then count.pens+=1 ok((r.cupPens.won or false)~=(r.cupPens.lost or false) and r.homeGoals==r.awayGoals,"a shootout settles it") else ok(r.homeGoals~=r.awayGoals,"no draws") end
   local won=r.cupPens and r.cupPens.won==true or not r.cupPens and r.homeGoals>r.awayGoals
   ok((r.competition:find("through") or r.competition:find("WON"))~=nil==won,"and says so: "..r.competition)
   ok((r.trophyParty~=nil)==(won and r.contest.round=="FINAL"),"the party's for winning the final") if r.trophyParty then count.party+=1 end
  end
  busy[p]=nil
 end)
end
newsEv.FireClient=function(_,p,info)
 if info.kind~="tie" then return end
 ok(info.foe and info.round and not api.p[p].live and not api.p[p].duel,"asked when he's free") local k=kind[p.UserId]
 if k=="ignores" or k=="down" and busy[p] then return end
 spawn(function() task.wait(math.random()*20) while busy[p] do task.wait(1) end if people[p.UserId]==p and ask(p,"cup").cup.tieWaiting then ok(ask(p,"cup").cup.tieWaiting,"the CUPS screen has the button too") ask(p,k=="no" and "tieNo" or "tieYes") ok(not ask(p,"cup").cup.tieWaiting,"once") end end)
end
local function join(id) local p={Name="P"..id,DisplayName="Coach"..id,UserId=id,Parent=true} people[id]=p api.p[p]=api.load(p) api.p[p].clubName="Club "..id C.joined(p,api.p[p]) return p end
local KINDS={"plays","plays","plays","slow","no","ignores","leaves","down"}
local longest=0
for n=1,70 do
 t+=C.CUP_GAP+1 local squad,coins,cups,rec={},{},{},{}
 for i=1,2+n%4 do if not people[300+i] then join(300+i) end end runAll(30) -- (a prize that waited for him is in before the counting starts)
 for i=1,2+n%4 do
  local id=300+i local p=people[id] or join(id) squad[i]=p
  kind[id]=n<=24 and "plays" or KINDS[math.random(#KINDS)] busy[p]=nil lastOut[id]=nil notices[id]={}
  coins[id],cups[id],rec[id]=api.p[p].coins,api.p[p].trophies.serverCups,api.p[p].record.played
 end
 if n%5==0 then -- his own league match is still going when the first round starts: it waits for him
  local p=squad[1] kind[p.UserId]="plays" api.p[p].lastMatch=-1e9 local r=api.play(p,D.CLUBS[1].name) ok(r and r.events,"his own match") rec[p.UserId]+=1 count.held+=1
  spawn(function() local at=t while api.p[p] and api.p[p].live and t-at<130 do task.wait(2) end if api.p[p] and api.p[p].live then api.finish(p,api.p[p]) coins[p.UserId]=api.p[p].coins end end)
 end
 ok(ask(squad[1],"start").message:find("open"),"started") for i=2,#squad do ok(ask(squad[i],"join").message:find("in the"),"joined") end
 ok(ask(squad[1],"go").message:find("draw"),"drawn")
 local at,view=t,nil
 spawn(function() while true do C.cupTick() local any for _,p in ipairs(squad) do if people[p.UserId]==p then any=p end end
  view=any and ask(any,"cup").cup or view ok(type(view.status)=="string","a status") if view.phase=="done" or t-at>4000 or not any then break end task.wait(.5) end end)
 if not runAll(9000) then error("stuck: "..tostring(view.status)) end
 for _=1,8000 do C.cupTick() t+=.5 if #threads>0 then runAll(1) end if #threads==0 and _>7990 then break end end
 count.cups+=1
 local here for _,p in ipairs(squad) do if people[p.UserId]==p then here=p end end
 if here then
  view=ask(here,"cup").cup ok(view.phase=="done","over: "..view.status) longest=math.max(longest,t-at)
  local f=view.bracket[#view.bracket].ties[1] local champ=f.win=="a" and f.a or f.b
  for _,round in ipairs(view.bracket) do for _,x in ipairs(round.ties) do ok(x.win and x.score~="","every tie has a score") end end
  for _,p in ipairs(squad) do if gaveUp[p.UserId] and people[p.UserId]~=p then ok(champ~="Club "..p.UserId,"he left his tie: he's out") count.out=(count.out or 0)+1 end end
  for _,p in ipairs(squad) do local id=p.UserId
   if people[id]==p then local me=api.p[p]
    ok(me.live==nil and me.duel==nil,"free again") ok(me.record.played==rec[id],"a cup tie isn't on the match record")
    local got=me.coins-coins[id] ok(me.clubName==champ and got==330 or me.clubName~=champ and (got==30 or got==130),"prize: "..got.." "..kind[id])
    ok(me.trophies.serverCups-cups[id]==(me.clubName==champ and 1 or 0),"trophy")
    if lastOut[id] and lastOut[id].contest.round=="FINAL" then ok((lastOut[id].trophyParty~=nil)==(me.clubName==champ),"his screen and the cup agree") end
    if lastOut[id] then local r=lastOut[id] -- the last tie he played is in the draw with the same score
     local seen for _,round in ipairs(view.bracket) do for _,x in ipairs(round.ties) do if (x.a==me.clubName and x.b==r.away and x.score:find("^"..r.homeGoals.." %- "..r.awayGoals)) or (x.b==me.clubName and x.a==r.away and x.score:find("^"..r.awayGoals.." %- "..r.homeGoals)) then seen=true end end end
     ok(seen,"the bracket has the score he saw") end
   end
  end
  local w=ask(here,"watch").match ok(w and w.watch and w.winnerName==champ and not w.cupPens and w.pendingShot==nil,"the final can be watched afterwards")
  for _,e in ipairs(w.events) do ok(e.yours==nil,"all of it is shown") end
 end
end
print("cups done")
-- THE CHAMPIONS LEAGUE'S TIES, played live the same way. A draw of four is put in the store each week: 301 v 302, 303 v 304.
do
 local cl={played=0,both=0,left=0,again=0,other=0,saved=0,titles=0}
 local week=C.weekOf(os.time()) local T0=os.time() local addT=0
 os.time=function() return T0+addT end
 local screen=api.show.FireClient
 local asks,show={},nil
 newsEv.FireClient=function(_,p,info) if info.kind=="tie" and info.cup=="Champions League" then asks[p.UserId]=info
  local k=kind[p.UserId] if k~="ignores" then spawn(function() task.wait(3) if people[p.UserId]==p then ask(p,k=="no" and "tieNo" or "tieYes") end end) end end end
 api.show.FireClient=function(_,p,first)
  ok(not busy[p] and first.contest.name=="CHAMPIONS LEAGUE","the right cup") busy[p]=true if first.duel then cl.both+=1 end cl.played+=1
  spawn(function() local r=first
   while true do task.wait(2)
    if kind[p.UserId]=="leaves" and r.minute>=30 then gone(p) C.leaving(p,{}) cl.left+=1 busy[p]=nil return end
    local s,q=r.pendingShot if s then q=api.shot(p,s.choice and {choice=s.options[1].key} or s.defend and {col=math.random(3),row=1,timing="good"} or {col=math.random(3),row=1,power=.65}) elseif r.halfTime then q=api.half(p,{}) else q=api.on(p) end
    if q==nil then break end r=q if r.coinsEarned then break end end
   ok(r.coinsEarned==0 and r.backTo=="CL" and r.competition:find("^Champions League"),"full time: "..tostring(r.competition))
   ok((r.trophyParty~=nil)==(r.contest.round=="FINAL" and r.competition:find("CHAMPIONS!")~=nil),"the party's for the champions") lastOut[p.UserId]=r busy[p]=nil end)
 end
 local function draw() return store["cl_"..week] end
 for n=1,60 do
  week+=1 addT+=7*86400 t+=100
  local away=n%3==0 -- (every third week the other two aren't on this server)
  for id=301,304 do if not people[id] then join(id) end end runAll(60)
  local coins,titles={},{} for id=301,304 do local p=people[id] kind[id]=({"plays","plays","no","ignores","leaves"})[n<6 and 1 or math.random(5)] busy[p]=nil api.p[p].clPlayAt=nil coins[id]=api.p[p].coins titles[id]=api.p[p].trophies.championsLeagues lastOut[id]=nil end
  local seeds={} for i=1,4 do seeds[i]={id=300+i,name="Club "..(300+i),points=20-i} store["u"..(300+i)]=nil end
  for i=1,4 do C.leaving(people[300+i],api.p[people[300+i]]) local q=api.p[people[300+i]] q.clSnapDirty=true C.leaving(people[300+i],q) end
  store["cl_"..week]={week=week,size=4,seeds=seeds,slots={1,2,3,4},res={}} t+=31
  if away then for _,id in ipairs({302,304}) do gone(people[id]) end end
  local function press(id) local p=people[id] if not p or busy[p] or api.p[p].live or api.p[p].duel then return end t+=C.CL_PLAY_COOLDOWN+1 return ask(p,"clPlay") end
  for round=1,2 do
   local ids=round==1 and {301,303} or {} 
   if round==2 then for i=1,2 do local r=draw().res["t"..i] if not r then break end ids[i]=(r.win=="a") and 299+i*2 or 300+i*2 end if #ids<2 then break end if not people[ids[1]] then ids[1]=ids[2] end ids[2]=nil if not people[ids[1]] then break end end -- (neither finalist's here: the server plays it on Sunday)
   for _,id in ipairs(ids) do if people[id] then
    -- somebody on another server has it: told so, nothing starts
    local i=round==2 and 3 or id==301 and 1 or 2
    if n%7==0 then draw().claim=draw().claim or {} draw().claim["t"..i]={who=999,at=os.time()} t+=31 local r=press(id) ok(r.message:find("playing this tie") and not api.p[people[id]].live and ask(people[id],"cl").cl.myTie.playing,"taken: "..tostring(r.message)) draw().claim=nil t+=31 cl.other+=1
     draw().claim={["t"..i]={who=999,at=os.time()-C.CL_CLAIM-1}} end -- (and one whose server crashed doesn't block it)
    local r=press(id) ok(r and (r.started or r.message:find("Asking")),"on: "..tostring(r and r.message))
    -- the store fails for a wee while just as it ends: kept in the end
    if n%4==0 then local real=store.UpdateAsync local fails=0 spawn(function() while people[id] and (busy[people[id]] or fails==0 and api.p[people[id]].live) do task.wait(1) end end)
     local th=0 store.UpdateAsync=function(self,k,fn) if k=="cl_"..week and fails<2 and (function() local probe=fn(copy(self[k])) return probe and probe.res["t"..i] and not self[k].res["t"..i] end)() then fails+=1 error("simulated") end return real(self,k,fn) end
     if not runAll(4000) then error("stuck") end store.UpdateAsync=real ok(fails==2 or fails==0,"tried again") if fails==2 then cl.saved+=1 end
    elseif round==2 or id==303 or n%2==0 then if not runAll(4000) then error("stuck") end end
   end end
   if not runAll(4000) then error("stuck") end
   for _,id in ipairs(ids) do local i=round==2 and 3 or id==301 and 1 or 2
    local res=draw().res["t"..i] ok(res and res.by=="play" and res.who==id,"kept, whoever left: "..tostring(res and res.by))
    if kind[id]=="leaves" and not people[id] then local mineA=round==2 and id<=302 or round==1 and id%2==1 ok(not gaveUp[id] or (res.win=="a")~=mineA,"he left it, so he's out") local p=join(id) runAll(60) kind[id]="plays"
     if (res.win=="a")~=mineA or round==2 then local r=press(id) ok(r and r.message:find("no tie") and not api.p[p].live and #threads==0,"leaving doesn't get him another go: "..tostring(r and r.message)) cl.again+=1 end end
    local r=lastOut[id] if r and r.contest.round==(round==2 and "FINAL" or "SEMI FINAL") and people[id] and api.p[people[id]].clubName==r.home then local mineA=round==2 and id<=302 or round==1 and id%2==1 local g,h=mineA and res.ag or res.bg,mineA and res.bg or res.ag
     ok(r.homeGoals==g and r.awayGoals==h,"the score he saw is the one kept")
     ok((r.competition:find("through") or r.competition:find("CHAMPIONS!"))~=nil==((res.win=="a")==mineA),"and who won") end
   end
  end
  t+=31 for id=301,304 do if not people[id] then join(id) end end runAll(60) C.clTick() t+=100 C.clTick() runAll(60)
  local d=draw() if d.res.t3 then local won=0 for id=301,304 do local q=api.p[people[id]] if table.find(q.cl.prized,week) then won+=1 end end ok(won==4,"all four paid: "..won) end
 end
 -- one more Monday: a final nobody played was settled by the server. One trophy a week, whoever left, crashed or came back
 addT+=7*86400 t+=100 C.clTick() t+=100 C.clTick() runAll(60) for id=301,304 do cl.titles+=api.p[people[id]].trophies.championsLeagues end
 ok(cl.titles==60,"one trophy a week: "..cl.titles)
 -- TWO CARDS (29 Dec): a Champions League tie being asked about when a Server Cup round starts. One card at a time, and PLAY! starts
 -- the one he's looking at. Then a slow tie: the claim's kept up while it's played here, and let go once it isn't
 week+=1 -- (the extra Monday above)
 for go=1,2 do
  local cards,starts={},{} local realNews,realShow=newsEv.FireClient,api.show.FireClient
  newsEv.FireClient=function(_,p,info) if info.kind=="tie" then ok(not cards[p.UserId],"one card at a time") cards[p.UserId]=info.cup or "SERVER CUP" end end
  api.show.FireClient=function(_,p,r) starts[p.UserId]=r.contest.name end
  week+=1 addT+=7*86400 t+=1000
  for id=301,304 do if people[id] then gone(people[id]) end end for id=301,304 do join(id) end runAll(60)
  local seeds={} for i=1,4 do seeds[i]={id=300+i,name="Club "..(300+i),points=20-i} local q=api.p[people[300+i]] q.clPlayAt=nil q.clSnapDirty=true C.leaving(people[300+i],q) end
  store["cl_"..week]={week=week,size=4,seeds=seeds,slots={1,2,3,4},res={}} t+=31
  for _=1,3000 do C.cupTick() t+=.5 end
  ok(ask(people[301],"start").message:find("open"),"a cup") for id=302,304 do ask(people[id],"join") end ok(ask(people[301],"go").message:find("draw"),"drawn")
  if go==1 then t+=C.FIRST_ROUND_WAIT-2 ok(ask(people[301],"clPlay").message:find("Asking"),"302's asked") runAll(1)
   for _=1,8 do C.cupTick() t+=.5 end ok(cards[302]=="Champions League" and not cards[301] and cards[303]=="SERVER CUP","only the one card")
   ask(people[302],"tieYes") runAll(5) for _=1,8 do C.cupTick() t+=.5 end ok(starts[301]=="CHAMPIONS LEAGUE" and starts[302]=="CHAMPIONS LEAGUE","the one he said yes to") ok(not cards[301],"the cup waits for them")
   Duel.playOut(api.p[people[301]].duel) runAll(60) cards={} for _=1,8 do C.cupTick() t+=.5 end ok(cards[301]=="SERVER CUP" and cards[302]=="SERVER CUP","then the cup's card")
  else for _=1,30 do C.cupTick() t+=.5 end ok(cards[301]=="SERVER CUP" and cards[302]=="SERVER CUP","the cup's card first")
   ok(ask(people[301],"clPlay").message:find("Server Cup tie's ready"),"not both") t+=C.CL_PLAY_COOLDOWN+1
   ask(people[302],"tieYes") ask(people[301],"tieYes") C.cupTick() for id,n in pairs(starts) do ok(n=="SERVER CUP","the one he said yes to") end end
  for id=301,304 do if people[id] then gone(people[id]) end end runAll(200) for _=1,6000 do C.cupTick() t+=.5 end runAll(200)
  newsEv.FireClient,api.show.FireClient=realNews,realShow
 end
 do local realShow=api.show.FireClient api.show.FireClient=function() end
  week+=1 addT+=7*86400 t+=1000 for id=301,304 do join(id) end runAll(60)
  local seeds={} for i=1,4 do seeds[i]={id=300+i,name="Club "..(300+i),points=20-i} local q=api.p[people[300+i]] q.clPlayAt=nil q.clSnapDirty=true C.leaving(people[300+i],q) end
  store["cl_"..week]={week=week,size=4,seeds=seeds,slots={1,2,3,4},res={}} t+=31 gone(people[302])
  ok(ask(people[301],"clPlay").started,"on") runAll(5)
  for _=1,80 do addT+=60 t+=60 C.clTick() runAll(5) end -- 80 minutes of it
  local p2=join(302) runAll(60) local r=ask(p2,"clPlay") ok(not r.started and r.message:find("playing this tie"),"still his after 80 minutes: "..tostring(r.message))
  api.p[people[301]].live=nil for _=1,30 do addT+=60 t+=60 C.clTick() runAll(5) end t+=C.CL_PLAY_COOLDOWN+1 r=ask(p2,"clPlay") ok(r.started or r.message:find("Asking"),"a match that's vanished lets it go: "..tostring(r.message)) runAll(100)
  api.show.FireClient=realShow for id=301,304 do if people[id] then gone(people[id]) end end runAll(200) end
 local s="" for k,v in pairs(cl) do s..=" "..k.."="..v end
 ok(cl.played>60 and cl.both>8 and cl.left>4 and cl.again>4 and cl.other>5 and cl.saved>3 and cl.titles>30,"all of it happened:"..s)
 print("PASS Champions League ties played live:"..s)
 local real={} for _,w in ipairs(warned) do if not w:find("simulated") then real[#real+1]=w end end warned=real
end
for _,w in ipairs(warned) do ok(false,"no warnings: "..w) end
ok(count.solo>40 and count.duel>25 and count.extra>5 and count.pens>3 and count.left>3 and count.down>3 and count.party>10,"all of it happened")
local s="" for k,v in pairs(count) do s..=" "..k.."="..v end print("PASS server cup played live:"..s.." checks="..checks)
