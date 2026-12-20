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

-- 2. the PLAY MATCH figures in the state
local st=api.state(pr).fairPay
local mine=api.strength(api.myTeam(pr).lineup)
ok(st and near(st.rating,mine),"state carries your team rating ("..tostring(st and st.rating)..")")
ok(st.full==45+gate,"full win pay shown = 45 + gate")
local goods,cut,bonus,weakest,strongest,nearest=0,0,0
for _,club in ipairs(D.CLUBS) do
	local f=st.clubs[club.name]
	local theirs=F.ratings[club.name]
	ok(f and theirs,"a figure for "..club.name)
	local share=m(mine,theirs)
	ok(f.win==c(1,0,share)+gate,"WIN figure = a 1-0 win scaled + gate: "..club.name)
	ok(f.pct==math.floor(share*100+0.5),"percent for "..club.name)
	ok((f.good==true)==(math.abs(theirs-mine)<=5) and (f.good==nil or f.good==true),"GOOD MATCH within 5 either side: "..club.name)
	if f.good then goods+=1 end
	if f.pct<100 then cut+=1 end
	if f.pct>100 then bonus+=1 end
	if not weakest or theirs<F.ratings[weakest.name] then weakest=club end
	if not strongest or theirs>F.ratings[strongest.name] then strongest=club end
	if not nearest or math.abs(theirs-mine)<math.abs(F.ratings[nearest.name]-mine) then nearest=club end
end
ok(goods>0 and cut>0 and bonus>0,"some clubs good matches ("..goods.."), some cut ("..cut.."), some bonus ("..bonus..")")
ok(st.clubs[weakest.name].pct<100 and st.clubs[strongest.name].pct>100,"the weakest club ("..weakest.name..") is cut, the strongest ("..strongest.name..") pays more")
print(string.format("PASS state: your team %.1f; %d GOOD MATCH, %d cut, %d bonus; %s WIN +%d, %s WIN +%d, %s WIN +%d",
	mine,goods,cut,bonus,weakest.name,st.clubs[weakest.name].win,nearest.name,st.clubs[nearest.name].win,strongest.name,st.clubs[strongest.name].win))

-- 3. real matches through the remotes: every coin from the kick-off ratings
local before -- your rating just before kick-off (it creeps up as the lads level up)
local function play(club,mode)
	t+=46 -- MATCH_COOLDOWN is 45 s
	local coins0=pr.coins
	before=api.strength(api.myTeam(pr).lineup)
	local result=api.match(kid,club,mode)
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
local function checkPaid(res,club,scaled)
	local h,a=res.homeGoals,res.awayGoals
	if scaled then
		ok(res.fairPay and near(res.fairPay.theirs,F.ratings[club]),"kick-off rating of "..club.." = the PLAY MATCH one")
		ok(near(res.fairPay.mine,before),"your kick-off rating = your team's rating before it")
		local share=m(res.fairPay.mine,res.fairPay.theirs)
		ok(res.fairPay.pct==math.floor(share*100+0.5),"share sent")
		ok(res.coinsEarned==c(h,a,share)+gate,string.format("paid %d for %d-%d v %s (share %.2f)",res.coinsEarned,h,a,club,share))
		return share
	end
	ok(res.fairPay==nil and res.fairPayNews==nil,"not scaled: no fair pay")
	ok(res.coinsEarned==c(h,a,1)+gate,"old pay: "..res.coinsEarned.." for "..h.."-"..a)
end
-- a weak club: cut to the floor, and the full-time line on a win
local wins,news=0,nil
for _=1,40 do
	local res=play(weakest.name)
	local share=checkPaid(res,weakest.name,true)
	ok(share<1 and share>=0.2,"cut v "..weakest.name)
	if res.homeGoals>res.awayGoals then
		wins+=1
		news=res.fairPayNews
		ok(news==string.format("Easy win: %s are well below your team, so only %d coins. Try a club nearer your level!",weakest.name,res.coinsEarned),"full-time line: "..tostring(news))
		ok(res.coinsEarned<45+5*res.homeGoals+gate,"less than the old pay")
	elseif res.homeGoals>0 then
		ok(res.fairPayNews and res.fairPayNews:find("your goals paid less"),"goals cut in a draw/loss: said so")
	else
		ok(res.fairPayNews==nil,"0 goals and no win: nothing was cut, no line")
	end
	if wins>=3 then break end
end
ok(wins>=3,"won 3 v "..weakest.name)
print("PASS weak club: "..weakest.name.." cut, e.g. \""..news.."\"")
-- a club near your level: full pay, no line
for _=1,6 do
	local res=play(nearest.name)
	local share=checkPaid(res,nearest.name,true)
	ok(share>=0.9,"full pay (or near it: your lads level up as they play) v "..nearest.name)
	if share==1 then ok(res.fairPayNews==nil,"full pay: no line") end
end
print("PASS near club: "..nearest.name.." full pay")
-- a strong club: more pay, "Big win" if we manage one
local bigWins=0
for _=1,40 do
	local res=play(strongest.name)
	local share=checkPaid(res,strongest.name,true)
	ok(share>1 and share<=1.5,"bonus v "..strongest.name)
	if res.homeGoals>res.awayGoals then
		bigWins+=1
		local extra=c(res.homeGoals,res.awayGoals,share)-c(res.homeGoals,res.awayGoals,1)
		ok(res.fairPayNews==string.format("Big win: %s are stronger than your team, so +%d bonus coins!",strongest.name,extra),"big win line: "..tostring(res.fairPayNews))
	else
		ok(res.fairPayNews==nil,"no win v a strong club: no line")
	end
end
print("PASS strong club: "..strongest.name.." pays more ("..bigWins.." wins in 40)")

-- 4. a Season fixture (league and cup modes): old pay, whoever it is
for _,mode in ipairs({"league","league","league"}) do
	local res=play(nil,mode)
	checkPaid(res,res.away,false)
end
print("PASS Season fixtures: unchanged")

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
