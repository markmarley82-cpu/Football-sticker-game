-- FAIR PAY (Mark, 19 Dec: "the better your team is, the less coins you get for winning against lower teams"):
-- the real StickerServer with in-memory mocks (same stand-ins as tests/missions.lua and tests/derby.lua).
-- The pay table's edges, the 20% floor and the +50% cap; the PLAY MATCH figures in the state; real matches
-- through the remotes against a weak club, a club near your level and a strong one (every coin worked out from
-- the kick-off ratings), the full-time line; a Season fixture and a derby challenge paid as before.
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(1902)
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
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,fair=FAIR_PAY,state=stateFor,gate=gateMoney,strength=strength,myTeam=myTeamForMatch,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 challenge=challenge,grounds=groundModel,fills=fillSeats,result=ChallengeResultEvent,notice=NoticeEvent,Ach=Ach,Missions=Missions,Comp=Comp}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function near(a,b) return math.abs(a-b)<1e-9 end
local F=api.fair
ok(api.Ach==nil and api.Missions==nil and api.Comp==nil,"no Achievements / Missions / Competitions here, so every coin can be accounted for")

-- 1. the table: the numbers Mark agreed, in one place
ok(F.fullWithin==5 and F.cutPerPoint==0.06 and F.floor==0.20 and F.bonusPerPoint==0.03 and F.bonusCap==0.50 and F.goodMatch==5,"FAIR_PAY numbers")
local m=F.multiplier
ok(near(m(75,75),1),"same rating: full pay")
ok(near(m(75,70),1),"exactly 5 below: still full pay")
ok(near(m(75,72.5),1),"2.5 below: full pay")
ok(near(m(75,69),0.94),"6 below: one point beyond 5 = -6%")
ok(near(m(75,65),0.70),"10 below: -30%")
ok(near(m(75,75-5-40/3),0.20),"18.33 below: exactly the floor")
ok(near(m(75,55),0.20) and near(m(75,0),0.20) and near(m(99,1),0.20),"far below: never under 20%")
ok(m(75,69.99)<1 and m(75,69.99)>0.999,"just past 5 below: a hair under full pay")
ok(near(m(60,61),1.03),"1 above: +3%")
ok(near(m(60,70),1.30),"10 above: +30%")
ok(near(m(60,60+50/3),1.50),"16.67 above: exactly the cap")
ok(near(m(60,90),1.50) and near(m(1,99),1.50),"far above: never more than +50%")
ok(m(nil,70)==1 and m(70,nil)==1 and m(0/0,70)==1 and m(70,"x")==1,"bad numbers: full pay")
ok(near(m("75","65"),0.70),"numbers as strings still work")
-- whole coins: playing 10 (never scaled) + (win 30 + 5 a goal) x share, rounded; a draw keeps its +10
local c=F.coins
ok(c(0,0,1)==20 and c(1,0,1)==45 and c(2,1,1)==50 and c(0,1,1)==10 and c(3,3,1)==35,"full pay = the old pay")
ok(c(1,0,0.2)==17 and c(3,0,0.2)==19 and c(0,1,0.2)==10,"floor: 1-0 win 17, 3-0 win 19, a 0-1 loss still 10")
ok(c(2,2,0.2)==22,"draw at the floor: 10 + 2 (goals 10 x 20%) + the draw's 10")
ok(c(1,0,0.7)==10+math.floor(35*0.7+0.5),"70%: 1-0 win")
ok(c(1,0,1.5)==10+53 and c(4,0,1.5)==10+75,"cap: 1-0 win 63, 4-0 win 85")
local _,full=c(2,0,0.5)
ok(full==40,"second answer = the coins before scaling")
-- the win figure never goes up as the opponent gets weaker, never below the floor's, never above the cap's
local last=math.huge
for theirs=95,40,-0.25 do
	local w=c(1,0,m(75,theirs))
	ok(w<=last and w>=17 and w<=63,"win pay steps down smoothly ("..theirs..": "..w..")")
	last=w
end
print("PASS table: full within 5 below, -6% a point beyond, floor 20%, +3% a point above, cap +50%")

-- the player (a brand new club: the starting lads)
local kid={Name="Kid",DisplayName="Kid",UserId=41,Parent=true}
people[41]=kid
api.p[kid]=api.load(kid)
local pr=api.p[kid]
pr.ground.stands=2 -- would have been gate money: none since looks-shop (fair play rule), so 0 is added below
local gate=api.gate(pr)
ok(gate==0,"no gate money (looks-shop)")

-- 2. the PLAY MATCH figures in the state. Since 21 Dec (Mark: friendlies "gate only", "scaled by the popularity of
-- the 2 clubs") every club on PLAY MATCH is a friendly: the GATE column shows what it pays, win or lose.
local G=F.friendlyGate
ok(G(55,55)==5 and G(86,86)==30 and G(nil,nil)==5 and G(40,40)==5 and G(120,120)==30,"gate 5 (two wee clubs) to 30 (two giants)")
ok(G(70.5,70.5)==18 and G(86,55)==G(55,86) and G(86,55)==18,"halfway 18, either club's popularity counts the same")
for r=55,86,0.5 do ok(G(75,r+0.5)>=G(75,r),"a bigger club never pays a smaller gate ("..r..")") end
local st=api.state(pr).fairPay
local mine=api.strength(api.myTeam(pr).lineup)
ok(st and near(st.rating,mine),"state carries your team rating ("..tostring(st and st.rating)..")")
local goods,weakest,strongest,nearest=0
for _,club in ipairs(D.CLUBS) do
	local f=st.clubs[club.name]
	local theirs=F.ratings[club.name]
	ok(f and theirs,"a figure for "..club.name)
	ok(f.gate==G(mine,theirs),"GATE figure = the friendly gate: "..club.name)
	ok((f.good==true)==(math.abs(theirs-mine)<=5) and (f.good==nil or f.good==true),"GOOD MATCH within 5 either side: "..club.name)
	if f.good then goods+=1 end
	if not weakest or theirs<F.ratings[weakest.name] then weakest=club end
	if not strongest or theirs>F.ratings[strongest.name] then strongest=club end
	if not nearest or math.abs(theirs-mine)<math.abs(F.ratings[nearest.name]-mine) then nearest=club end
end
ok(goods>0,"some GOOD MATCH clubs ("..goods..")")
ok(st.clubs[strongest.name].gate>st.clubs[weakest.name].gate+8,"the biggest club draws a much bigger gate than the smallest")
print(string.format("PASS state: your team %.1f; %d GOOD MATCH; %s GATE +%d, %s GATE +%d, %s GATE +%d",
	mine,goods,weakest.name,st.clubs[weakest.name].gate,nearest.name,st.clubs[nearest.name].gate,strongest.name,st.clubs[strongest.name].gate))

-- 3. real matches through the remotes
local before -- your rating just before kick-off
local function play(club,mode)
	t+=46 -- MATCH_COOLDOWN is 45 s
	local coins0=pr.coins
	pr.injuries,pr.suspended={},{} -- nobody missing from the last one: this is about the pay
	before=api.strength(api.myTeam(pr).lineup)
	local result=api.match(kid,club,mode)
	if mode then t+=F.played end -- (played, not skipped)
	for _=1,200 do
		assert(result,"match failed to advance")
		if result.tooSoon then error("too soon") end
		if result.coinsEarned~=nil then break end
		local ps=result.pendingShot
		if ps then result=api.shot(kid,nil) -- no answer: the default call / the stats decide
		elseif result.halfTime then result=api.half(kid,{})
		else result=api.on(kid) end
	end
	assert(result.coinsEarned~=nil,"match never finished")
	ok(pr.coins==coins0+result.coinsEarned,"coins added = coinsEarned")
	return result
end
local function checkPaid(res,club,friendly)
	local h,a=res.homeGoals,res.awayGoals
	ok(res.fairPay==nil and res.fairPayNews==nil,"no fair-pay box or line")
	if friendly then
		local want=G(before,F.ratings[club])
		ok(res.friendly and res.coinsEarned==want and res.gateMoney==want,string.format("friendly v %s: gate %d only for %d-%d (got %d)",club,want,h,a,res.coinsEarned))
		ok(res.levelNews==nil and res.motmNews==nil,"friendly: no XP lines")
		return
	end
	ok(not res.friendly and res.coinsEarned==2*c(h,a,1)+gate+(res.stalls or 0),"fixture pay: "..res.coinsEarned.." for "..h.."-"..a)
end
local seen={}
for _,club in ipairs({weakest,nearest,strongest}) do
	local pays={}
	for _=1,6 do
		local res=play(club.name)
		checkPaid(res,club.name,true)
		pays[res.coinsEarned]=true
	end
	local n=0 for _ in pairs(pays) do n+=1 end
	ok(n==1,"the same gate every time v "..club.name..", whatever the score (friendlies give no XP, so your rating stays put)")
	seen[club]=next(pays)
end
ok(seen[weakest]<seen[nearest] or seen[weakest]==seen[nearest],"weak club's gate no bigger than a mid club's")
ok(seen[strongest]>seen[weakest],"biggest club pays the biggest gate")
print(string.format("PASS friendlies: gate only, %s %d, %s %d, %s %d",weakest.name,seen[weakest],nearest.name,seen[nearest],strongest.name,seen[strongest]))

-- 4. a Season fixture (league and cup modes): DOUBLE pay since 29 Dec, whoever it is; the gate and the ground as before
for _,mode in ipairs({"league","league","league"}) do
	local res=play(nil,mode)
	checkPaid(res,res.away,false)
end
print("PASS Season fixtures: double pay")

-- GOING UP PAYS: a league win is worth 60 more in Division 1 and 30 in Division 2; draws, defeats and cup games as before
do
	local wins={0,0,0}
	local kinds={}
	local skips
	for n=1,90 do
		local mode=modules.Season.nextFixture(pr.season,D.CLUBS)
		if not mode then break end
		local d=n%3+1
		pr.season.division=d
		t+=46
		local coins0=pr.coins
		local skip=n%4==0 -- every fourth is skipped: over inside a minute, the old pay
		local res=api.match(kid,"",mode)
		t+=skip and F.played-1 or F.played
		for _=1,200 do
			if res.coinsEarned~=nil then break end
			if res.pendingShot then res=api.shot(kid,nil) elseif res.halfTime then res=api.half(kid,{}) else res=api.on(kid) end
		end
		local h,a=res.homeGoals,res.awayGoals
		local extra=mode=="league" and h>a and (skip and {30,15,0} or {60,30,0})[d] or 0
		local base=(skip and 1 or 2)*F.coins(h,a,1,res.cupPens and res.cupPens.won)+(res.gateMoney or 0)+(res.stalls or 0)
		ok(res.coinsEarned==base+extra and pr.coins==coins0+res.coinsEarned,"Division "..d.." "..mode.." "..h.."-"..a..": "..res.coinsEarned.." for "..base.."+"..extra)
		ok((res.skippedPay==true)==skip,"the card says when it was skipped")
		skips=(skips or 0)+(skip and 1 or 0)
		ok((res.divisionBonus and res.divisionBonus.coins or 0)==extra and (extra==0 or res.divisionBonus.division==d),"the card says why")
		if extra>0 or (d==3 and h>a and mode=="league") then wins[d]+=1 end
		kinds[mode]=(kinds[mode] or 0)+1
	end
	ok(wins[1]>0 and wins[2]>0 and wins[3]>0 and (kinds.cup or 0)>0,"a win in every division, and cup games: "..table.concat(wins,",").." cup "..tostring(kinds.cup))
	ok(skips>=8,"plenty skipped: "..skips)
	print("PASS skipped matches: the old pay, "..skips.." of them")
	print("PASS going up pays: wins in Divisions 1, 2, 3: "..table.concat(wins,", ").."; "..kinds.league.." league and "..kinds.cup.." cup games")
end

-- 5. a derby (challenge between two players): unchanged, derby doubles as before
local bro={Name="Bro",DisplayName="Bro",UserId=42,Parent=true}
people[42]=bro
api.p[bro]=api.load(bro)
local pb=api.p[bro]
local stub={} stub.FindFirstChild=function(self,k) return stub end
local model={SetAttribute=function(self,k,x) self[k]=x end,GetAttribute=function(self,k) return self[k] end,
 FindFirstChild=function(_,k) if k=="BigScreen" then return nil end return stub end}
api.grounds[bro]=model
api.fills[bro]=function() end
local sent
api.result.FireClient=function(_,who,res) sent=res end
api.notice.FireClient=function() end
for _=1,10 do
	t+=46 -- MATCH_COOLDOWN is 45 s
	sent=nil
	local ca=pr.coins
	api.challenge(kid,bro)
	ok(sent,"challenge sent a result")
	local h,a=sent.homeGoals,sent.awayGoals
	ok(sent.fairPay==nil and sent.fairPayNews==nil,"derby: no fair pay")
	-- challenger: no gate money; a win doubled (at most 5 a day per pair, then normal pay)
	local want=h>a and (sent.derby and sent.derby.doubled and 2 or 1)*(40+5*h) or c(h,a,1)
	ok(pr.coins-ca==want and sent.coinsEarned==want,"derby pay as before: "..(pr.coins-ca).." for "..h.."-"..a)
end
print("PASS derby: challenges paid as before")
print("PASS fairpay: "..checks.." checks")
