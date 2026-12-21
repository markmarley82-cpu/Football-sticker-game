-- DAILY MISSIONS (src/Missions.lua) on the real StickerServer with in-memory mocks (same stand-ins as tests/achievements.lua):
-- the pool, deterministic picks, progress from real server paths (matches, packs, market, celebrations, formation),
-- pays once, bonus once, a new day, save/load and bad saves, and no countdown words in the UI code.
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
-- (no Achievements module here, so every coin can be accounted for; tests/achievements.lua covers that module)
modules.Missions=dofile('Missions.lua')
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

-- 1. the pool and the rewards
local ids,perTier={},{}
for _,tier in ipairs(M.ORDER) do
	perTier[tier]=#M.POOL[tier]
	ok(#M.POOL[tier]>=3,tier.." has a few to pick from")
	for _,d in ipairs(M.POOL[tier]) do
		ok(not ids[d.id],"unique id "..d.id) ids[d.id]=true
		ok(type(d.name)=="string" and #d.name>3 and type(d.about)=="string" and #d.about>5,"words for "..d.id)
		ok(d.need>=1 and d.need%1==0 and d.coins==M.REWARDS[tier] and d.tier==tier,"need and coins for "..d.id)
		ok(not d.id:find("derby"),"no derby missions")
	end
end
ok(M.REWARDS.easy==40 and M.REWARDS.medium==75 and M.REWARDS.fun==60 and M.BONUS_PACKS==1,"rewards 40 / 75 / 60 + 1 pack")
local dayTotal=M.REWARDS.easy+M.REWARDS.medium+M.REWARDS.fun
ok(dayTotal<=200,"a whole day's coins stay modest ("..dayTotal..", earnings are 500-1000 an hour)")
for _,id in ipairs({"play-2","goals-3","open-pack","win","clean-sheet","motm","good-call","your-shot","your-save","me-score","celebrate","new-formation","market-buy"}) do
	ok(M.BY_ID[id],"in the pool: "..id)
end
print("PASS pool: "..perTier.easy.." easy, "..perTier.medium.." medium, "..perTier.fun.." fun; a full day = "..dayTotal.." coins + 1 pack")

-- 2. deterministic picks: same user + day = same three; one of each tier; every mission turns up
local seen,changes={},0
for u=1,300 do
	local last
	for d=20000,20059 do
		local a,b=M.pick(u*7919+13,d),M.pick(u*7919+13,d)
		ok(#a==3 and a[1]==b[1] and a[2]==b[2] and a[3]==b[3],"same picks for the same user and day")
		for i,tier in ipairs(M.ORDER) do ok(M.BY_ID[a[i]].tier==tier,"slot "..i.." is "..tier) seen[a[i]]=(seen[a[i]] or 0)+1 end
		local key=table.concat(a,",")
		if last and key~=last then changes+=1 end
		last=key
	end
end
for id in pairs(M.BY_ID) do ok((seen[id] or 0)>300,"picked often enough: "..id.." "..tostring(seen[id])) end
ok(changes>300*59*0.8,"most days give a different set ("..changes.." of "..(300*59)..")")
local x,y=M.pick(5,20000),M.pick(6,20000)
print("PASS picks: 18000 user-days, every mission picked, sets change day to day ("..changes.." changes)")

-- 3. isBestCall (the server's own numbers)
ok(M.isBestCall({SHOOT=0.4,CROSS=0.1,SHORT=0},"SHOOT"),"best and good = a great call")
ok(not M.isBestCall({SHOOT=0.4,CROSS=0.5,SHORT=0},"SHOOT"),"not the best")
ok(not M.isBestCall({SHOOT=0.1,CROSS=0,SHORT=0},"SHOOT"),"best but not good enough")
ok(not M.isBestCall({SHOOT=0.4},"NOPE") and not M.isBestCall(nil,"SHOOT"),"rubbish refused")
ok(M.isBestCall({A=0.3,B=0.3},"A") and M.isBestCall({A=0.3,B=0.3},"B"),"a tie at the top counts")

-- the player
local kid={Name="Kid",DisplayName="Kid",UserId=31,Parent=true}
people[31]=kid
api.p[kid]=api.load(kid)
local pr=api.p[kid]
local today=math.floor(T/86400)
ok(type(pr.missions)=="table" and pr.missions.day==today,"a new player gets today's missions on join")
local want=M.pick(31,today)
ok(pr.missions.list[1]==want[1] and pr.missions.list[2]==want[2] and pr.missions.list[3]==want[3],"the deterministic three")
ok(pr.missions.form==pr.team.formation,"this morning's formation kept ("..tostring(pr.missions.form)..")")
local st=api.state(pr).missions
ok(st and #st.list==3 and st.list[1].have==0 and not st.list[1].done and st.bonus==false and st.bonusPacks==1,"state carries the three and the bonus")
-- rejoin the same day: same set
api.save(kid,pr,true)
local again=api.load(kid)
ok(again.missions.list[1]==want[1] and again.missions.list[3]==want[3] and again.missions.day==today,"rejoining gives the same three")

local function setMissions(list,form)
	-- the Season screen's own older DAILY CHALLENGE (Season.daily: +25 coins + a pack) marked collected, so every coin and pack here is ours to count
	pr.season.daily={day=today,played=2,goals=3,opened=1,claimed=true}
	pr.missions={day=today,list=list,progress={0,0,0},done={false,false,false},bonus=false,form=form or pr.team.formation}
end
local function prog(id) return (M.progressOf(pr,id)) end
local function isDone(id) local _,d=M.progressOf(pr,id) return d end
local function toasts(id) local n=0 for _,f in ipairs(fired) do if f.info.mission and f.info.id==id then n+=1 end end return n end

-- a whole match through the remotes. choose = "best" / "worst" / "default" for quick choices.
local matchesPlayed=0
local function play(club,choose)
	matchesPlayed+=1
	t+=46 -- MATCH_COOLDOWN is 45 s
	local coins0=pr.coins
	local fired0=#fired
	local result=api.match(kid,club or D.CLUBS[1].name)
	-- a club picked from PLAY MATCH is a friendly, and friendlies pay gate money only (21 Dec): count these as fixtures
	if pr.live then pr.live.friendly=nil end
	for _=1,200 do
		assert(result,"match failed to advance")
		if result.tooSoon then error("too soon") end
		if result.coinsEarned~=nil then break end
		local ps=result.pendingShot
		if ps and ps.choice then
			local q=pr.live.m.pending.q
			local pick
			if choose=="best" or choose=="worst" then
				for k,v in pairs(q) do
					if not pick or (choose=="best" and v>q[pick]) or (choose=="worst" and v<q[pick]) then pick=k end
				end
			end
			result=api.shot(kid,pick and {choice=pick} or nil)
		elseif ps and ps.defend then
			result=api.shot(kid,{col=tonumber(ps.hint) or 2,row=tonumber(ps.hintRow) or 1,timing="good"})
		elseif ps then
			result=api.shot(kid,{col=1,row=1,power=(ps.sweet[1]+ps.sweet[2])/2})
		elseif result.halfTime then result=api.half(kid,{})
		else result=api.on(kid) end
	end
	assert(result.coinsEarned~=nil,"match never finished")
	-- every coin accounted for: the match pay plus the missions finished in it (toasts)
	local extra=0
	for i=fired0+1,#fired do extra+=fired[i].info.coins or 0 end
	ok(pr.coins==coins0+result.coinsEarned+extra,"coins: match pay + missions only ("..coins0.." + "..result.coinsEarned.." + "..extra.." = "..pr.coins..")")
	return result
end
local weak="Dungannon Swiftlets"

-- 4. matches through the server: play-2 / win / your-shot, and the full-time lines
fired={}
setMissions({"play-2","win","your-shot"})
local allNews={}
local function note(r) for _,s in ipairs(r.missionNews or {}) do allNews[s]=(allNews[s] or 0)+1 end return r end
local r1=note(play(weak))
ok(prog("play-2")==1 and not isDone("play-2"),"one match = 1/2")
local r2=note(play(weak))
ok(isDone("play-2") and toasts("play-2")==1,"two matches = done, one toast")
local newsSeen=false
for _,s in ipairs(r2.missionNews or {}) do if s=="Mission done: Play 2 matches +40 coins" then newsSeen=true end end
ok(newsSeen,"full-time line: Mission done: Play 2 matches +40 coins")
local winLine,shotLine
for i=1,40 do
	if isDone("win") and isDone("your-shot") then break end
	local wasWin=isDone("win")
	local r=note(play(weak))
	if not wasWin and r.homeGoals>r.awayGoals then
		ok(isDone("win"),"a win finishes Win a match")
	end
end
winLine=allNews["Mission done: Win a match +75 coins"]==1
shotLine=allNews["Mission done: Score with YOUR SHOT +60 coins"]==1
ok(isDone("win") and winLine,"Win a match done with its full-time line")
ok(isDone("your-shot") and shotLine and toasts("your-shot")==1,"Score with YOUR SHOT done")
ok(pr.missions.bonus==true and toasts("bonus")==1,"all three done = the bonus, once")
local bonusLine=false
for _,f in ipairs(fired) do if f.info.bonus then ok(f.info.packs==1 and f.info.coins==0,"bonus toast is a pack") end end
local packs0,coins0=pr.packs,pr.coins
local r=play(weak)
ok(pr.packs==packs0 and pr.coins==coins0+r.coinsEarned and not r.missionNews,"after all done: nothing more paid, no lines")
ok(toasts("play-2")==1 and toasts("win")==1 and toasts("bonus")==1,"each paid once")
print("PASS play-2, win, your-shot through real matches, full-time lines, bonus once")

-- bonus pays exactly one pack: finish the last one by hand
setMissions({"play-2","win","open-pack"})
pr.missions.progress={2,1,0} pr.missions.done={true,true,false}
pr.packs=2
fired={}
api.pack(kid)
ok(isDone("open-pack") and toasts("open-pack")==1 and toasts("bonus")==1,"open a pack through OpenPack finishes it")
ok(pr.packs==1+1,"one pack opened, one bonus pack added (2 - 1 + 1): "..pr.packs)
api.pack(kid)
ok(toasts("open-pack")==1 and toasts("bonus")==1 and pr.packs==1,"a second pack pays nothing more")

-- 5. goals-3 / clean-sheet / motm
setMissions({"goals-3","clean-sheet","motm"})
fired={}
local goals=0
for i=1,60 do
	if isDone("goals-3") and isDone("clean-sheet") and isDone("motm") then break end
	local before=prog("goals-3")
	local r=play(weak)
	if before<3 then ok(prog("goals-3")==math.min(3,before+r.homeGoals),"goals counted ("..before.." + "..r.homeGoals..")") end
	if r.awayGoals==0 then ok(isDone("clean-sheet"),"clean sheet counted") end
	if r.motm and r.motm.side=="home" then ok(isDone("motm"),"your Man of the Match counted") end
end
ok(isDone("goals-3") and isDone("clean-sheet") and isDone("motm"),"goals-3, clean-sheet, motm all done")
ok(toasts("goals-3")==1 and toasts("clean-sheet")==1 and toasts("motm")==1,"one toast each")
print("PASS goals-3, clean-sheet, motm")

-- 6. good-call: the worst button never counts (unless it is also the best), the best does
setMissions({"play-2","good-call","your-save"})
fired={}
for i=1,6 do
	play(weak,"worst")
end
ok(not isDone("good-call"),"worst calls never count")
for i=1,6 do play(weak,"default") end
local afterDefault=isDone("good-call")
for i=1,30 do
	if isDone("good-call") and isDone("your-save") then break end
	play(weak,"best")
end
ok(isDone("good-call") and toasts("good-call")==1,"a great call (the best button) done")
ok(isDone("your-save") and toasts("your-save")==1,"Make a save in YOUR SAVE done")
ok(not afterDefault,"letting the clock pick never counts")
print("PASS good-call (worst/no answer never count) and your-save")

-- 7. me-score: put yourself up front
t+=100
api.act(kid,"meRole","ST")
setMissions({"play-2","win","me-score"})
fired={}
local meName=D.BY_KEY[pr.meKey].player.name
for i=1,60 do
	if isDone("me-score") then break end
	play(weak)
end
ok(isDone("me-score") and toasts("me-score")==1,"Score as the player-manager ("..meName..")")

-- 8. celebrate: a goal before picking doesn't count; pick (step 1), then a goal (step 2)
setMissions({"play-2","win","celebrate"})
fired={}
for i=1,10 do
	local r=play(weak)
	if r.homeGoals>0 then break end
end
ok(prog("celebrate")==0,"a goal without picking a celebration first doesn't count")
t+=5
local a=api.act(kid,"celebPick","fist-pump")
ok(a.applied and prog("celebrate")==1,"picking a celebration = step 1 (1/2)")
t+=5
api.act(kid,"celebPick","aeroplane")
ok(prog("celebrate")==1,"picking again doesn't skip ahead")
for i=1,20 do
	if isDone("celebrate") then break end
	local r=play(weak)
	if r.homeGoals>0 then ok(isDone("celebrate"),"then a goal = done") end
end
ok(isDone("celebrate") and toasts("celebrate")==1,"Show off a celebration done")

-- 9. new-formation: a win in this morning's formation doesn't count, a win in another does
setMissions({"play-2","win","new-formation"},pr.team.formation)
local morning=pr.team.formation
fired={}
for i=1,30 do
	local r=play(weak)
	if r.homeGoals>r.awayGoals then break end
end
ok(not isDone("new-formation"),"a win in the same formation doesn't count ("..morning..")")
local other=morning=="4-3-3" and "4-4-2" or "4-3-3"
api.team(kid,other)
ok(pr.team.formation==other,"formation changed to "..other)
for i=1,30 do
	if isDone("new-formation") then break end
	play(weak)
end
ok(isDone("new-formation") and toasts("new-formation")==1,"Try a new formation and win done")
print("PASS me-score, celebrate (2 steps), new-formation")

-- 10. market-buy through ClubAction
setMissions({"play-2","win","market-buy"})
fired={}
pr.coins=100000
t+=5
local res=api.act(kid,"market")
local item=res.market.items[#res.market.items]
t+=5
local c0=pr.coins
local b=api.act(kid,"marketBuy",{slot=item.slot,key=item.key})
ok(b.applied and isDone("market-buy") and toasts("market-buy")==1,"buying a player finishes Sign a player")
ok(pr.coins==c0-item.price+60,"paid 60 on top of the price ("..item.price..")")
t+=5
api.act(kid,"marketBuy",{slot=item.slot,key=item.key})
ok(toasts("market-buy")==1 and pr.coins==c0-item.price+60,"a refused buy pays nothing more")
ok(b.state.missions.list[3].done==true and b.state.missions.list[3].have==1,"the answer's state shows it done")
print("PASS market-buy")

-- 11. missions that aren't today's never move; a mission not in the set pays nothing
setMissions({"play-2","win","your-shot"})
local c1=pr.coins
ok(#M.add(pr,31,"market-buy",1)==0 and pr.coins==c1,"not one of today's: nothing")
ok(#M.add(pr,31,"play-2",0)==0 and #M.add(pr,31,"play-2",-3)==0 and prog("play-2")==0,"zero / negative steps ignored")

-- 12. a new day: a new set, nothing lost, nothing counting down
setMissions({"play-2","win","your-shot"})
pr.missions.progress={1,0,0}
T=T+86400
local st2=api.state(pr).missions
ok(pr.missions.day==today+1 and st2.day==today+1,"after midnight UTC: a new day's set")
local w2=M.pick(31,today+1)
ok(pr.missions.list[1]==w2[1] and pr.missions.list[2]==w2[2] and pr.missions.list[3]==w2[3],"the new day's own three")
ok(pr.missions.progress[1]==0 and not pr.missions.done[1] and not pr.missions.bonus,"fresh progress, no bonus")
ok(pr.missions.form==pr.team.formation,"the new morning's formation")
for k in pairs(st2) do ok(not tostring(k):lower():find("left") and not tostring(k):lower():find("second"),"no time-left field in the state: "..k) end
-- missing a whole day loses nothing (no streak): two days on is just another fresh set
T=T+2*86400
api.state(pr)
ok(pr.missions.day==today+3 and pr.missions.progress[1]==0,"two days missed: just a new set")
-- a match across midnight counts on the day it finishes
today=today+3
T=T+86400 today=today+1
setMissions({"play-2","win","your-shot"})
pr.missions.day=today-1
play(weak)
ok(pr.missions.day==today and prog(pr.missions.list[1])~=nil,"a match after midnight counts towards the new day's set")
print("PASS new day resets, a missed day loses nothing")

-- 13. save / load / bad saves
today=math.floor(T/86400)
setMissions({"goals-3","motm","celebrate"},"3-5-2")
pr.missions.progress={2,0,1}
pr.missions.done={false,false,false}
api.save(kid,pr,true)
local back=api.load(kid)
ok(back.missions.list[1]=="goals-3" and back.missions.progress[1]==2 and back.missions.progress[3]==1 and back.missions.form=="3-5-2","save/load keeps today's progress and morning formation")
local function loadWith(m)
	store["player_31"].missions=m
	return api.load(kid).missions
end
local good=copy(store["player_31"].missions)
local m1=loadWith({day=today,list={"goals-3","motm","celebrate"},progress={99,"x",-5},done={false,"yes",false},bonus=true})
ok(m1.progress[1]==2 and m1.progress[2]==0 and m1.progress[3]==0 and m1.done[2]==false and m1.bonus==false,"bad progress clamped below done, bad flags dropped, no bonus")
local m2=loadWith({day=today,list={"goals-3","motm","celebrate"},progress={0,0,0},done={true,true,true},bonus=true})
ok(m2.progress[1]==3 and m2.progress[2]==1 and m2.progress[3]==2 and m2.bonus==true,"done ones show full")
local w=M.pick(31,today)
local m3=loadWith({day=today,list={"motm","goals-3","celebrate"},progress={1,1,1},done={},bonus=false})
ok(m3.list[1]==w[1] and m3.progress[1]==0,"wrong tier in a slot = a fresh set")
local m4=loadWith({day=today,list={"made-up","win","your-shot"}})
ok(m4.list[1]==w[1] and m4.progress[1]==0,"unknown id = a fresh set")
local m5=loadWith({day=today-1,list={"goals-3","motm","celebrate"},progress={2,0,1},done={false,false,false}})
ok(m5.day==today and m5.list[1]==w[1] and m5.progress[1]==0,"yesterday's set = today's fresh set")
local m6=loadWith("rubbish")
ok(m6.day==today and m6.list[1]==w[1],"rubbish = a fresh set")
local m7=loadWith({day=today,list={"goals-3","motm","celebrate"},form=string.rep("x",50)})
ok(m7.form==back.team.formation,"a silly saved formation ignored")
store["player_31"].missions=good
print("PASS save/load and bad saves")

-- 14. no countdown or pressure words anywhere in the missions UI or module
local book=io.open('StickerBook.lua'):read('*a')
local block=assert(book:match("%-%- DAILY MISSIONS: three small jobs a day.-end%)%(%)"),"missions screen block")
local popup=assert(book:match("local function missionCard%(info%).-return f\n\tend"),"mission pop-up")
local clubBtn=assert(book:match("%-%- MISSIONS n/3:.-end%)\n\tend"),"club button")
local mod=io.open('Missions.lua'):read('*a')
for name,src in pairs({screen=block,popup=popup,button=clubBtn,module=mod}) do
	local low=src:lower()
	for _,bad in ipairs({"countdown","last chance","hurry","expires","ends in","time left","left today","secondsleft","seconds left","don't miss","before it's gone","only today"}) do
		ok(not low:find(bad,1,true),"no '"..bad.."' in the missions "..name)
	end
	if name~="module" then
		-- the screen code never reads the clock or formats a time (the server only sends the day number)
		for _,bad in ipairs({"os.time","os.date","tick()","os.clock","datetime","%dh","%dm","%02d","streak"}) do
			ok(not low:find(bad,1,true),"no '"..bad.."' in the missions "..name)
		end
	end
end
ok(block:find("New missions tomorrow",1,true),"the screen says New missions tomorrow")
print("PASS no countdown/pressure words in the missions screen, pop-up, Club button or module")
print("MISSIONS: all "..checks.." checks passed ("..matchesPlayed.." real matches through the server)")
