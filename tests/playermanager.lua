-- Player-manager card ("ME|<UserId>"): the real StickerServer and FootballData with in-memory mocks.
-- Checks the ladder, the card, the YOUR PLAYER actions, matches/XP, packs/album/sell/swap/injuries,
-- save/load, old saves, Auto Pick, challenges, snapshots (cups / Champions League) and skin colour.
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
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,pack=OpenPackRemote.OnServerInvoke,
 match=PlayMatchRemote.OnServerInvoke,team=SetTeamRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,
 shot=TakeShotRemote.OnServerInvoke,challenge=challenge,myTeam=myTeamForMatch,injuries=updateInjuries,bans=updateSuspensions,cleanMe=cleanMe,state=stateFor,
 snapshot=snapshot,teamFromSnapshot=teamFromSnapshot,readSkin=readSkin,clean=cleanCollection,owns=owns,autoTeam=autoTeam,giveXP=giveXP}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function advance(p,result)
 for _=1,100 do
  assert(result,"match failed to advance")
  if result.tooSoon or result.coinsEarned~=nil then return result end
  if result.pendingShot then result=api.shot(p,nil)
  elseif result.halfTime then result=api.half(p,{})
  else result=api.on(p) end
 end
 error("match did not finish")
end
local function play(p,club) t+=100 return advance(p,api.match(p,club)) end
local function act(p,k,x) t+=1 return api.act(p,k,x) end
local function has(list,x) for _,y in ipairs(list) do if y==x then return true end end return false end

-- 1. the ladder
local L=D.ME_XP_LEVELS
ok(#L==30 and L[1]==0 and L[2]==25 and L[3]==55 and L[30]==2755,"ladder 0/25/55 ... 2755")
ok(D.meOverall(1)==75 and D.meOverall(30)==90 and D.meOverall(15)==82,"overall 75 -> 90")
for lv=2,30 do ok(D.meOverall(lv)>=D.meOverall(lv-1),"overall never falls "..lv) end
ok(D.meLevelOf(24)==1 and D.meLevelOf(25)==2 and D.meLevelOf(99999)==30,"meLevelOf")
local st=D.meEntry({id=7,name="Ann",role="ST",xp=0})
ok(st.player.att==75 and st.player.def==26 and st.player.pas==53 and st.player.pos=="FWD","striker stats shaped by position")
local cb=D.meEntry({id=7,name="Ann",role="CB",xp=L[30]})
ok(cb.player.ovr==90 and cb.player.def==90 and cb.player.att==31,string.format("top-level centre back %d %d %d %d %d",cb.level,cb.player.ovr,cb.player.att,cb.player.def,cb.player.pas))
local gk=D.meEntry({id=7,role="GK",skin={250,200,150},hair="ginger"})
ok(gk.player.pos=="GK" and gk.player.look:find("light skin") and gk.player.look:find("ginger"),"keeper look words")
ok(D.meEntry({id=7,role="XX",xp=-5,skin={"a"}}).player.role=="CM","bad info cleaned")
ok(D.isMe("ME|1") and not D.isMe("MY|Barry Gloves") and not D.isMe(nil),"isMe")
print("PASS ladder: LV 2 at 25 XP, LV 30 at 2755 XP, 75 -> 90 overall")

-- 2. never a sticker
for _,e in ipairs(D.ALL) do ok(not D.isMe(e.key),"not in ALL") end
for _,keys in pairs(D.CLUB_KEYS) do for _,k in ipairs(keys) do ok(not D.isMe(k),"not in album") end end
ok(next(api.clean({["ME|1"]={count=3,shiny=0},["MY|x"]={count=1,shiny=0}}))=="MY|x","cleanCollection drops ME keys")

-- 3. a new player
for i=1,2 do
 local p={Name="Test"..i,DisplayName="Kid"..i,UserId=i}
 people[i]=p
 api.p[p]=api.load(p)
end
local a,b=people[1],people[2]
local pa=api.p[a]
ok(pa.meKey=="ME|1" and D.BY_KEY["ME|1"] and D.BY_KEY["ME|1"].player.name=="Kid1","card made, named after DisplayName")
ok(D.BY_KEY["ME|1"].player.ovr==75 and not pa.me.picked and pa.me.always,"starts at 75, not picked, always on")
ok(has(pa.team.slots,"ME|1"),"always pick me: he's in the starting team")
local s=api.state(pa)
ok(s.me and s.me.id==1 and s.me.role=="CM" and s.me.changeIn==0 and s.me.picked==false,"state.me")
pa.packs=60
for _=1,60 do local r=api.pack(a) for _,c in ipairs(r.cards) do ok(not D.isMe(c.key),"never in a pack") end end
ok(not api.owns(pa,"ME|2") and api.owns(pa,"ME|1"),"only your own card")
local other=table.clone(pa.team.slots)
other[table.find(other,"ME|1")]="ME|2"
ok(api.team(a,pa.team.formation,other)==nil,"someone else's card refused in your team")
print("PASS new player: card, always in the team, never in packs/album, can't use another's")

-- 4. YOUR PLAYER actions
local r=act(a,"meRole","ST")
ok(r.applied and pa.me.role=="ST" and pa.me.picked and r.message:find("STRIKER"),"pick striker: "..r.message)
local shape=D.parseFormation(pa.team.formation)
ok(D.roleFor(shape,table.find(pa.team.slots,"ME|1"))=="ST","moved to a ST slot: "..r.message)
r=act(a,"meRole","GK")
ok(pa.me.role=="GK" and table.find(pa.team.slots,"ME|1")==1,"free change before first match; in goal: "..r.message)
local keepers=0
for i,k in ipairs(pa.team.slots) do if D.BY_KEY[k].player.pos=="GK" then keepers+=1 end end
ok(keepers==1,"only one keeper in the team")
r=act(a,"meRole","CM")
ok(pa.me.role=="CM" and D.roleFor(shape,table.find(pa.team.slots,"ME|1"))=="CM","back to CM: "..r.message)
ok(api.team(a,pa.team.formation,pa.team.slots)~=nil,"team still valid")
ok(not act(a,"meRole","ZZ").applied and not act(a,"meHair","purple").applied,"bad role/hair refused")
ok(act(a,"meHair","blond").applied and D.BY_KEY["ME|1"].player.look:find("blond"),"hair")
r=act(a,"meAlways",false)
ok(r.applied and pa.me.always==false,"always off")
local auto=api.autoTeam(pa,"4-4-2")
ok(not has(auto.slots,"ME|1"),"Auto Pick leaves out a 75 when always is off")
act(a,"meAlways",true)
auto=api.autoTeam(pa,"4-3-3")
ok(has(auto.slots,"ME|1") and D.roleFor(D.parseFormation("4-3-3"),table.find(auto.slots,"ME|1"))=="CM","Auto Pick always picks him, in his role")
ok(api.team(a,"4-4-2",nil) and has(pa.team.slots,"ME|1"),"AUTO PICK button")
print("PASS YOUR PLAYER: positions, keeper swap, hair, always pick me, Auto Pick")

-- 5. matches: XP on his own ladder
local goalsByMe,wins,named=0,0,0
local beforeXP=pa.me.xp
local res
local eligible=0 -- matches he could play: a red card bans him for the next ones (match choices)
for n=1,12 do
 local out=((pa.injuries and pa.injuries["ME|1"] or 0)>0) or ((pa.suspended and pa.suspended["ME|1"] or 0)>0)
 if not out then eligible+=1 end
 -- season fixtures (friendlies give no XP since 21 Dec); a season is 10-11 fixtures, so START NEXT SEASON when it's over
 if not modules.Season.nextFixture(pa.season,D.CLUBS) then t+=1 api.act(a,"next") end
 t+=100 res=advance(a,api.match(a,"","next"))
 for _,ev in ipairs(res.events) do if ev.kind=="goal" and ev.side=="home" and ev.who=="Kid1" then goalsByMe+=1 if ev.text:find("Kid1") then named+=1 end end end
 if res.homeGoals>res.awayGoals then wins+=1 end
end
ok(eligible>=10 and pa.me.matches==eligible,"every match he could play counted: "..pa.me.matches.." of "..eligible)
ok(pa.me.xp>=beforeXP+(eligible-1)*8,"XP from matches: "..pa.me.xp)
ok(pa.xp["ME|1"]==nil,"never on the sticker ladder")
ok(D.BY_KEY["ME|1"].level==D.meLevelOf(pa.me.xp) and D.BY_KEY["ME|1"].level>=4,"levelled up: LV "..D.BY_KEY["ME|1"].level)
ok(D.BY_KEY["ME|1"].player.ovr>75,"stats went up: "..D.BY_KEY["ME|1"].player.ovr)
local found=false
for _,x in ipairs(api.myTeam(pa).lineup) do if x.key=="ME|1" then found=x.player.ovr==D.BY_KEY["ME|1"].player.ovr end end
ok(found,"he plays at his level")
ok(api.state(pa).me.matches==eligible,"state shows matches")
print(string.format("PASS 12 matches (%d he could play): %d XP, LV %d, overall %d, %d goals by him, %d wins",eligible,pa.me.xp,D.BY_KEY["ME|1"].level,D.BY_KEY["ME|1"].player.ovr,goalsByMe,wins))

-- (a CM at LV 1 doesn't always score in 12 matches: if he didn't, keep playing engine matches till he does)
if goalsByMe==0 then
 for _=1,200 do
  local r=E.simulateMatch(api.myTeam(pa),D.CLUBS[#D.CLUBS])
  for _,ev in ipairs(r.events) do if ev.kind=="goal" and ev.side=="home" and ev.who=="Kid1" then goalsByMe+=1 if ev.text:find("Kid1") then named+=1 end end end
  if goalsByMe>0 then break end
 end
end
ok(goalsByMe>0 and named==goalsByMe,"commentary names him when he scores")

-- 6. position change: once a week after the first match
ok(act(a,"meRole","ST").applied,"one change after playing")
r=act(a,"meRole","LW")
ok(not r.applied and r.message:find("7 days"),"week wait: "..r.message)
T+=7*86400+1
ok(act(a,"meRole","LW").applied,"a week later")
-- banned after a red card: the change still goes through (it used to fail half way and use up the week)
T+=7*86400+1
pa.suspended={["ME|1"]=2}
r=act(a,"meRole","CB")
ok(r.applied and pa.me.role=="CB" and has(pa.team.slots,"ME|1"),"a new position while he's banned: "..tostring(r.message))
-- ...and he moves when the ban runs out, not before (29 Dec: he never did), also after leaving and coming back
ok(r.message:find("when you're back"),"he's told: "..r.message)
local function whereAmI() return D.roleFor(D.parseFormation(pa.team.formation),table.find(pa.team.slots,"ME|1")) end
local before=whereAmI()
ok(before~="CB" and pa.me.toPlace==true,"he keeps his place for now: "..before)
api.save(a,pa)
ok(api.cleanMe({role="CB",toPlace=true},a).toPlace==true and api.cleanMe({role="CB",toPlace="x"},a).toPlace==nil,"remembered in the save")
local none={cards={},injuries={}}
api.bans(pa,none,"home")
ok(whereAmI()==before,"one match left: not yet")
local news2=api.bans(pa,none,"home")
ok(whereAmI()=="CB" and pa.me.toPlace==nil and (news2[1] or ""):find("You're back"),"ban over, he's a CB: "..tostring(news2[1]))
ok(#api.bans(pa,none,"home")==0,"told once")
-- moved by hand while he's banned: he stays where he was put
T+=7*86400+1
pa.suspended={["ME|1"]=1}
act(a,"meRole","ST")
ok(pa.me.toPlace==true,"waiting again")
local hand=table.clone(pa.team.slots)
local i=table.find(hand,"ME|1") local j=i==5 and 6 or 5
T+=5
api.team(a,pa.team.formation,table.clone(hand),"ATTACK")
ok(pa.me.toPlace==true,"only the style changed: still waiting")
hand[i],hand[j]=hand[j],hand[i]
T+=5
api.team(a,pa.team.formation,hand)
ok(pa.me.toPlace==nil and table.find(pa.team.slots,"ME|1")==j,"moved by hand: forgotten")
api.bans(pa,none,"home")
ok(table.find(pa.team.slots,"ME|1")==j,"and he stays there")
pa.suspended={}
T+=7*86400+1
ok(act(a,"meRole","LW").applied and pa.me.toPlace==nil,"and back again")
T+=1
print("PASS position: free before the first match, then once a week")

-- 7. injuries, selling, swapping
local news=api.injuries(pa,{injuries={{side="home",key="ME|1",name="Kid1"}}},"home")
ok(not pa.injuries["ME|1"] and news[1]:find("knock"),"only a knock")
local coins=pa.coins
act(a,"sell","ME|1") act(a,"sellall")
ok(pa.collection["ME|1"]==nil and pa.coins>=coins,"never sold")
ok(act(a,"post","ME|1").mine==nil,"never swapped")
print("PASS injuries (knock only), never sold, never swapped")

-- 8. save / load, old saves
api.save(a,pa,true)
local back=api.load(a)
ok(back.me.xp==pa.me.xp and back.me.rating==pa.me.rating and back.me.rating>75 and back.me.role=="LW" and back.me.picked and back.me.always and back.me.hair=="blond" and back.me.matches==pa.me.matches,"saved and loaded")
ok(has(back.team.slots,"ME|1"),"saved team with him kept")
local saved=store["player_1"]
saved.me=nil
local slots=table.clone(saved.team.slots)
local mine=table.find(slots,"ME|1")
for _,e in ipairs(D.STARTERS) do if not has(slots,e.key) then slots[mine]=e.key break end end
saved.team.slots=slots
local old=api.load(a)
ok(old.me and old.me.xp==0 and old.me.rating==75 and not old.me.picked and D.BY_KEY["ME|1"],"old save: a new card")
ok(not has(old.team.slots,"ME|1") and #old.team.slots==11,"old save: hand-picked team kept as it was")
api.p[a]=old pa=old
r=act(a,"meRole","CB")
ok(has(pa.team.slots,"ME|1") and r.message:find("in for"),"first pick puts him in: "..r.message)
store["player_1"]={revision="x",me={role="CB",xp="lots",rating="best",matches=-3,picked="yes",always=0,hair=5,skin={300,-2,"x"}}}
local bad=api.load(a)
ok(bad.me.xp==0 and bad.me.rating==75 and bad.me.matches==0 and bad.me.picked==false and bad.me.always==true and bad.me.hair=="dark" and bad.me.skin==nil,"bad save values cleaned")
api.p[a]=api.load(a) pa=api.p[a]
print("PASS save/load, old save, bad save")

-- 9. challenges: the home side's player-manager earns too
local pb=api.p[b]
act(b,"meRole","ST")
local bx=pb.me.xp
t+=100
api.challenge(a,b)
ok(pb.me.xp>bx and pb.me.matches==1,"defending player-manager earned XP")

-- 10. snapshots (cups / Champions League): built even when he's not on the server
local snap=api.snapshot(b)
ok(snap.me and snap.me.id==2 and snap.me.xp==pb.me.xp,"snapshot carries his card")
local stored=copy(snap)
D.forgetMe(2)
local team=api.teamFromSnapshot(stored)
ok(team,"team from snapshot with him offline")
local him
for _,x in ipairs(team.lineup) do if x.key=="ME|2" then him=x end end
ok(him and him.player.name=="Kid2" and him.player.role=="ST","he plays in the snapshot team")
stored.me.id=1
ok(api.teamFromSnapshot(stored)==nil,"a snapshot can't borrow someone else's card")
api.p[b]=api.load(b)
print("PASS challenge XP, snapshots")

-- 11. skin colour from the Roblox avatar
headColour[1]={97,53,36}
ok(api.readSkin(a,pa) and pa.me.skin[1]==97 and D.BY_KEY["ME|1"].player.look:find("dark skin"),"skin from avatar")
ok(not api.readSkin(a,pa),"same skin: nothing to do")
headColour[1]=nil
ok(not api.readSkin(a,pa) and pa.me.skin[1]==97,"failed look-up keeps the last")
-- the card picture: CardPlayer draws his skin and hair colours, armband on
local CP=dofile('CardPlayer.lua')
local look=CP.resolve(D.BY_KEY["ME|1"])
local hairRGB
for _,h in ipairs(D.ME_HAIR) do if h.name==pa.me.hair then hairRGB=h.rgb end end
ok(look.skin[1]==97 and look.hair[1]==hairRGB[1] and look.hair[2]==hairRGB[2],"card look colours")
local face,armband
CP.geometry(look,function(name,_,_,c) if name=="Face" then face=c end if name=="Captain" then armband=true end end)
ok(face and face[1]==97 and armband,"face in his skin colour, captain's armband")
print("PASS skin colour, card picture")
-- 12. job 4f: positions next to each other are only 10% worse; Auto Pick puts a LM player-manager at LM
local fit=D.roleFit
ok(fit("LM","CM")==0.90 and fit("CM","LM")==0.90 and fit("RM","CM")==0.90,"LM at CM 10% worse")
ok(fit("LM","CB")==0.75 and fit("ST","CB")==0.75 and fit("CM","ST")==0.75,"another line 25% worse")
ok(fit("CB","LB")==0.90 and fit("RB","CB")==0.90 and fit("ST","RW")==0.90 and fit("LW","ST")==0.90,"CB at LB, ST at RW 10% worse")
ok(fit("LM","RM")==0.75 and fit("LB","RB")==0.75 and fit("LW","RW")==0.75,"the far side 25% worse")
ok(fit("GK","CB")==0.30 and fit("ST","GK")==0.30 and fit("GK","GK")==1 and fit("LM","LM")==1,"keeper swaps unchanged")
local ROLES={"GK","LB","CB","RB","LM","CM","RM","LW","ST","RW"}
for _,x in ipairs(ROLES) do for _,y in ipairs(ROLES) do
 ok(E.positionPenalty(x,y)==fit(x,y),"screens and matches agree "..x.." at "..y)
end end
local lmF=D.formationsWith("LM")
ok(has(lmF,"4-4-2") and has(lmF,"4-5-1") and not has(lmF,"4-3-3") and not has(lmF,"4-2-4"),"formations with a LM: "..table.concat(lmF," "))
local c={Name="Test9",DisplayName="Kid9",UserId=9}
people[9]=c
api.p[c]=api.load(c)
local pc=api.p[c]
pc.me.xp=D.ME_XP_LEVELS[15] -- (his rating stays 75 until he plays): better than the strikers at CM, not as good as Wee Gerry (78) at LM
r=act(c,"meRole","LM")
ok(r.applied and pc.me.role=="LM","picked LM: "..r.message)
for _,form in ipairs({"4-4-2","4-5-1","3-5-2","5-4-1"}) do
 for _,always in ipairs({true,false}) do
  pc.me.always=always
  local au=api.autoTeam(pc,form)
  local at=table.find(au.slots,"ME|9")
  ok(not always or at,"always pick me: in the team "..form)
  if at then ok(D.roleFor(D.parseFormation(form),at)=="LM",form.." Auto Pick puts him at LM (always "..tostring(always)..")") end
  local seen={}
  for _,k in ipairs(au.slots) do ok(not seen[k],"no one twice "..form) seen[k]=true end
  ok(#au.slots==11,"eleven "..form)
 end
end
pc.me.always=true
ok(api.team(c,"4-5-1",nil) and D.roleFor(D.parseFormation("4-5-1"),table.find(pc.team.slots,"ME|9"))=="LM","AUTO PICK button: LM in 4-5-1")
local au=api.autoTeam(pc,"4-3-3")
local at=table.find(au.slots,"ME|9")
ok(at and D.roleFor(D.parseFormation("4-3-3"),at)=="CM","no LM in 4-3-3: he plays CM, next to his own position")
print("PASS positions: 10% next door, 25% another line, Auto Pick puts the LM player-manager at LM")
-- 13. growing with the team (Mark, 27 Dec): 12 matches a season (a win every other one, a goal every
-- third) through the server's own giveXP. XP -> level -> rating; the card's stars and the match agree.
local function sim(id,label,seasons,buy)
 local who={Name="Sim"..id,DisplayName="Sim"..id,UserId=id}
 people[id]=who
 local pr=api.load(who)
 api.p[who]=pr
 local key=pr.meKey
 ok(has(pr.team.slots,key),label..": in the team")
 local function look() -- him, his team-mates' average and the best of them, as the match gets them
  local him,sum,best,n
  sum,best,n=0,0,0
  for _,x in ipairs(api.myTeam(pr).lineup) do
   if x.key==key then him=x.player.ovr else sum+=x.player.ovr n+=1 best=math.max(best,x.player.ovr) end
  end
  return him,sum/n,best
 end
 local function sign(want) -- the weakest team-mate goes, a sticker of about this rating comes in
  local names,low,at={}
  for i,x in ipairs(api.myTeam(pr).lineup) do
   names[x.player.name]=true
   if x.key~=key and (not low or x.player.ovr<low) then low,at=x.player.ovr,i end
  end
  local pick
  for _,e in ipairs(D.ALL) do
   if not names[e.player.name] and (not pick or math.abs(e.player.ovr-want)<math.abs(pick.player.ovr-want)) then pick=e end
  end
  if pick.player.ovr>low then pr.collection[pick.key]={count=1,shiny=0} pr.team.slots[at]=pick.key end
 end
 local rows={}
 local last=look()
 ok(last==75 and D.BY_KEY[key].stars==3,label..": starts at 75, 3 stars")
 for s=1,seasons do
  buy(s,sign)
  for m=1,12 do
   local played={}
   for _,k in ipairs(pr.team.slots) do played[#played+1]={key=k,minutes=90} end
   local events=m%3==0 and {{kind="goal",side="home",who=D.BY_KEY[key].player.name}} or {}
   api.giveXP(pr,{homeGoals=m%2,awayGoals=0,events=events,played={home=played}},"home")
   local him,average,best=look()
   ok(him>=last and him<=last+1,label..": never down, 1 at most after a match")
   ok(him<best,label..": never the best in the team")
   ok(him<=average+2.5,label..": never far above the team")
   local e=D.BY_KEY[key]
   ok(e.player.ovr==him and e.stars==D.starsFor(him) and pr.me.rating==him,label..": stars = match strength")
   last=him
  end
  local him,average,best=look()
  if s==1 or s==2 or s==3 or s%5==0 then
   rows[#rows+1]=string.format("S%d LV%d %d (%d*) team %.1f best %d",s,D.BY_KEY[key].level,him,D.BY_KEY[key].stars,average,best)
  end
 end
 print("GROWTH "..label..": "..table.concat(rows," | "))
 return look()
end
local him,average=sim(21,"starting lads only",20,function() end)
ok(math.abs(him-average)<=2.5,"in step with the starting lads")
him,average=sim(22,"two better stickers a season",20,function(s,sign) sign(math.min(88,75+s)) sign(math.min(88,75+s)) end)
ok(him>=average-4,"in step with a team that gets better")
him=sim(23,"ten stars from the start",20,function(s,sign) if s==1 then for _=1,10 do sign(86) end end end)
ok(him>=88,"catches up with a team of stars")
-- old saves: never below what the old ladder gave (55 to 90), at least the new start, then growing
for lv=1,30 do
 local was=55+math.floor((lv-1)*35/29+0.5)
 store["player_24"]={revision="x",me={role="ST",xp=L[lv],matches=5,picked=true}}
 local o=api.load({Name="Old",DisplayName="Old",UserId=24})
 ok(o.me.xp==L[lv] and o.me.rating==math.max(75,was) and D.BY_KEY["ME|24"].player.ovr==o.me.rating,"old save LV "..lv.." keeps level and rating")
 ok(D.meOverall(lv)>=was,"new ladder never below the old one, LV "..lv)
end
ok(D.meRating(99,1)==78 and D.meRating(-5,1)==75 and D.meRating("x",30)==90 and D.meRating(83,30)==83 and D.meRating(0/0,1)==75,"saved rating checked")
print("PASS growth: starts with the team, grows with it, never the best, old saves keep everything")
print("ALL PASS: "..checks.." checks")
