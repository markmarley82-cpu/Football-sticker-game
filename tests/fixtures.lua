-- SEASON FIXTURES (branch season-fixtures): only season fixtures (league + cup) count for the table and
-- Champions League points; matches picked from PLAY MATCH are FRIENDLIES. Real Season.lua, real StickerServer and
-- the real Competitions points code, with the in-memory mocks from tests/missions.lua.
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
local api=assert(load(server..[[
Comp = dofile("Competitions.lua")
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 fullTime=fullTime,challenge=challenge,state=stateFor,Comp=Comp,fair=FAIR_PAY}
]]))()
local S=modules.Season
local C=api.Comp
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
ok(C and C.matchPlayed,"Competitions loaded")
local map={} for _,c in ipairs(D.CLUBS) do map[c.name]=c end
local function lookup(n) return assert(map[n],n) end

-- 1. the fixture list: each club twice, home and away; every club plays once a round
local s=S.new()
S.setup(s,D.CLUBS,"Home FC")
ok(s.length==10 and S.ROUNDS==10 and s.v==S.VERSION,"a new season is 10 league rounds")
local list=S.fixtures(s,D.CLUBS)
ok(#list==13,"10 league fixtures + 3 cup rounds = 13 ("..#list..")")
local kinds={}
for i,f in ipairs(list) do kinds[i]=f.kind=="cup" and "C" or "L" end
ok(table.concat(kinds)=="LLLCLLLCLLLCL","cup rounds after league rounds 3, 6 and 9: "..table.concat(kinds))
local seenHome,seenAway,count={}, {}, {}
for _,f in ipairs(list) do
	if f.kind=="league" then
		count[f.name]=(count[f.name] or 0)+1
		if f.home then seenHome[f.name]=true else seenAway[f.name]=true end
		ok(f.home==(f.round%2==1),"home one week, away the next (round "..f.round..")")
	end
end
local n=0
for name,c in pairs(count) do
	n+=1
	ok(c==2 and seenHome[name] and seenAway[name],"twice, home and away: "..name)
	ok(name~="Home FC","you never play yourself")
end
ok(n==5,"five opponents")
local ordered={}
for r=1,10 do
	local p=S.pairings(s,r)
	local rows={}
	for _,pair in ipairs(p) do
		for _,x in ipairs(pair) do ok(not rows[x],"row "..x.." once in round "..r) rows[x]=true end
		local key=pair[1].."-"..pair[2]
		ok(not ordered[key],"home v away "..key.." only once") ordered[key]=true
	end
	ok(p[1][1]==1 or p[1][2]==1,"your match first in round "..r)
end
local orderedN=0 for _ in pairs(ordered) do orderedN+=1 end
ok(orderedN==30,"all 30 home-and-away pairings of 6 clubs")
ok(list[1].next and not list[2].next,"the first fixture is next")
local mode,name,home=S.nextFixture(s,D.CLUBS)
ok(mode=="league" and name==S.fixture(s,"league",D.CLUBS) and home==true,"next fixture = league round 1 at home")
print("PASS fixture list: each club twice home and away, 30 pairings, cup after rounds 3/6/9")

-- 2. playing it through in order: league, cup draw = replay, cup win, cup loss = later rounds OUT
local order={}
local parties={}
local function playNext(gf,ga)
	local m,opp=S.nextFixture(s,D.CLUBS)
	ok(m,"a next fixture")
	ok(opp==S.fixture(s,m,D.CLUBS),"next fixture's opponent = the season's "..m.." fixture")
	table.insert(order,m)
	local party=S.finish(s,m,{homeGoals=gf,awayGoals=ga},lookup,E.simulateMatch)
	table.insert(parties,party or false)
	return m,party
end
for _=1,3 do playNext(2,0) end
ok(S.nextFixture(s,D.CLUBS)=="cup","after league round 3: the cup quarter-final")
playNext(1,1)
local m2,_,_,f2=S.nextFixture(s,D.CLUBS)
ok(m2=="cup" and f2.gf==1 and f2.ga==1 and s.cup==1,"a cup draw: replay the tie (still next)")
playNext(3,1) -- through
ok(s.cup==2,"through to the semi")
for _=1,3 do playNext(1,1) end
ok(S.nextFixture(s,D.CLUBS)=="cup","after league round 6: the semi-final")
playNext(0,2) -- knocked out
ok(s.cup==4 and s.cupOut==2,"out in the semi")
list=S.fixtures(s,D.CLUBS)
local finalEntry
for _,f in ipairs(list) do if f.kind=="cup" and f.round==3 then finalEntry=f end end
ok(finalEntry.out and not finalEntry.done and not finalEntry.next,"the final shows OUT, never next")
while S.nextFixture(s,D.CLUBS) do playNext(0,1) end
ok(table.concat(order,","):gsub("league","L"):gsub("cup","C")=="L,L,L,C,C,L,L,L,C,L,L,L,L","played in fixture order: "..table.concat(order,","))
for _,row in ipairs(s.tableRows) do ok(row.played==10,row.name.." played 10") end
local mine=s.tableRows[1]
ok(mine.points==3*3+3*1 and s.results[1].gf==2 and s.results[10].ga==1,"your results kept per round ("..mine.points.." pts)")
ok(s.round==11 and s.nextDivision,"season over, next division set ("..tostring(s.nextDivision)..")")
ok(S.fixture(s,"league",D.CLUBS)==nil and S.fixture(s,"cup",D.CLUBS)==nil,"no league or cup fixture left")
ok(S.advance(s) and s.round==1 and s.cup==1 and #s.tableRows==0 and next(s.results)==nil and s.cupOut==nil and s.length==10,"START NEXT SEASON resets the fixtures")
S.setup(s,D.CLUBS,"Home FC")
ok(S.nextFixture(s,D.CLUBS)=="league","a new season starts with league round 1")
-- promotion / relegation as before: win everything = up; lose everything = down
local function wholeSeason(gf,ga) while S.nextFixture(s,D.CLUBS) do playNext(gf,ga) end ok(S.advance(s),"advance") S.setup(s,D.CLUBS,"Home FC") end
local d0=s.division
wholeSeason(5,0) ok(s.division==math.max(1,d0-1),"champions go up ("..d0.." -> "..s.division..")")
d0=s.division
wholeSeason(0,5) ok(s.division==math.min(3,d0+1),"bottom goes down ("..d0.." -> "..s.division..")")
-- TROPHY PARTY (21 Dec): Season.finish says when to celebrate: league champions (any division), promoted (2nd outside
-- Division 1), FCG Cup winners; nothing for any other result, a relegation or a mid-table finish
local function seasonParties(gf,ga,div,cupToo)
	parties={}
	s.division=div S.setup(s,D.CLUBS,"Home FC")
	while S.nextFixture(s,D.CLUBS) do
		local m=S.nextFixture(s,D.CLUBS)
		if m=="cup" and not cupToo then playNext(0,1) else playNext(gf,ga) end
	end
	local got={}
	for _,p in ipairs(parties) do if p then table.insert(got,p) end end
	ok(S.advance(s),"advance")
	return got
end
for div=1,3 do
	local got=seasonParties(5,0,div,true)
	ok(#got==2,"win everything in Division "..div..": two parties (cup + league), got "..#got)
	ok(got[1].kind=="cup" and got[1].title=="CUP WINNERS!","the cup final win throws the cup party")
	ok(got[2].kind=="champions" and got[2].title=="CHAMPIONS!" and got[2].division==div,"the last league match throws the champions party")
	ok((div>1)==(got[2].promoted==true),"champions of Division "..div..(div>1 and " go up" or " stay top").." ("..got[2].line..")")
	ok(#got[2].line>0 and #got[1].line>0,"each has a line to show")
	local lost=seasonParties(0,5,div,false)
	ok(#lost==0,"lose everything in Division "..div..": no party")
end
-- 2nd place outside Division 1 = PROMOTED!: play the season, then put us 2nd before the last round
do
	s.division=2 S.setup(s,D.CLUBS,"Home FC")
	parties={}
	local length=s.length or S.ROUNDS
	while s.round<length do
		local m=S.nextFixture(s,D.CLUBS)
		if not m then break end
		playNext(m=="cup" and 0 or 1,m=="cup" and 1 or 0)
	end
	-- a rival so far ahead we can only finish 2nd, and everyone else far behind
	for i,row in ipairs(s.tableRows) do if i>1 then row.points=i==2 and 999 or -999 end end
	local party
	while S.nextFixture(s,D.CLUBS) do
		local m,p=playNext(1,0)
		party=party or p
	end
	ok(party and party.kind=="promoted" and party.title=="PROMOTED!" and party.promoted and s.nextDivision==1,
		"2nd in Division 2 = PROMOTED! ("..tostring(party and party.line)..")")
end
print("PASS playing order, cup replay/out, 10 played each, promotion and relegation, trophy parties")

-- 3. old saves and bad saves (Season.clean)
local old={division=3,number=2,round=3,cup=2,youth=1,trophies={"x"},news="hi",tableRows={}}
for j=1,6 do old.tableRows[j]={name=j==1 and "Home FC" or s.tableRows[j].name,points=0,diff=0,played=2} end
local oldSched={{2,3,6,4,5},{3,4,2,5,6},{4,5,3,6,2},{5,6,4,2,3},{6,2,5,3,4}} -- the 5-round season before Dec 2026
local c=S.clean(old)
ok(c.length==10 and c.v==S.VERSION and c.round==3,"an old season half way carries on: 10 rounds, still round 3")
ok(S.fixture(c,"league",D.CLUBS)==c.tableRows[oldSched[3][1]].name,"round 3 is the same opponent as the old schedule")
for r=1,5 do local p,h,a=S.pairings(c,r),1,2 if r%2==0 then h,a=2,1 end -- (even rounds: the same pairs, home and away swapped)
	ok(p[1][a]==oldSched[r][1] and p[2][h]==oldSched[r][2] and p[3][a]==oldSched[r][5],"first half = the old schedule's pairs, round "..r) end
local oldDone={division=2,number=4,round=6,cup=4,youth=0,trophies={},nextDivision=1,tableRows={}}
for j=1,6 do oldDone.tableRows[j]={name="C"..j,points=0,diff=0,played=5} end
c=S.clean(oldDone)
ok(c.length==5 and c.round==6 and S.nextFixture(c,D.CLUBS)==nil,"an old finished season stays finished (5 rounds)")
ok(#S.fixtures(c,D.CLUBS)==8,"its list: 5 league + 3 cup")
ok(S.advance(c) and c.division==1 and c.length==10 and c.number==5,"and START NEXT SEASON goes up into a 10-round season")
c=S.clean(nil) ok(c.round==1 and c.length==10,"no season = a new one")
c=S.clean({division="x",number=-4,round=99,cup=0/0,tableRows={{name="a"}},results={"bad",{gf=1,ga="2"}},cupOut=7,v=S.VERSION,length=3})
ok(c.division==3 and c.number==1 and c.length==10 and c.round==1 and c.cup==1 and #c.tableRows==0,"rubbish cleaned")
ok(c.results[1]==nil and c.results[2].gf==1 and c.results[2].ga==2 and c.cupOut==nil,"results cleaned")
-- a save from before seasons paid: every title won is owed its pack, once (Mark's: won Division 3, lost the cup final, season over)
local mark={division=3,number=1,round=11,cup=4,cupOut=3,length=10,v=S.VERSION,youth=0,nextDivision=2,trophies={"Season 1  /  Division 3 champions"},tableRows={}}
for j=1,6 do mark.tableRows[j]={name="C"..j,points=0,diff=0,played=10} end
c=S.clean(mark)
local owed=S.owed(c)
ok(#owed==1 and owed[1].reward.field=="silverPacks" and #S.owed(c)==0,"the missed Division 3 title pays one Silver Pack, once")
ok(S.advance(c) and c.division==2 and c.number==2 and #S.owed(S.clean(c))==0,"and he goes up to Division 2")
ok(c.news:find("you won Division 3",1,true) and c.news:find("PROMOTED",1,true),"an old save's news says he won it: "..c.news)
mark.trophies,mark.paid,mark.round,mark.cup,mark.number,mark.division,mark.nextDivision={},nil,11,4,1,3,2
owed=S.owed(S.clean(mark))
ok(#owed==1 and owed[1].reward.field=="packs","second place going up is owed a Matchday Pack")
ok(#S.owed(S.new())==0,"a new season owes nothing")
ok(S.contest({cup=3},"cup").round=="FINAL" and S.contest({cup=3},"cup").name=="FCG CUP","the cup final says which cup")
print("PASS old saves (half way and finished), bad saves")

-- 4. the server: friendlies, fixtures, the daily cap
local kid={Name="Kid",DisplayName="Kid",UserId=41,Parent=true}
people[41]=kid
api.p[kid]=api.load(kid)
local pr=api.p[kid]
ok(pr.cl and pr.cl.points==0,"a new player has Champions League points")
local function finish(first)
	ok(first and first.events,"kicked off")
	local _,out=api.fullTime(kid,pr)
	return first,out
end
local function friendly(club)
	t+=46 -- MATCH_COOLDOWN is 45 s
	return finish(api.match(kid,club))
end
local st=api.state(pr)
ok(st.fixtures and #st.fixtures==13 and st.fixtures[1].next,"state carries the fixture list, next marked")
local round0,coins0,played0=pr.season.round,pr.coins,pr.record.played
local weak=pr.season.tableRows[2].name
local function xpSum() local n=pr.me and pr.me.xp or 0 for _,x in pairs(pr.xp or {}) do n+=x end return n end
local xp0=xpSum()
local gates={}
for i=1,4 do
	pr.injuries,pr.suspended,pr.fitness={},{},{} -- the same eleven every time (a man banned or hurt in the last one makes the team, and so the gate, a bit smaller)
	local first,out=friendly(weak)
	ok(first.friendly and first.matchLabel=="FRIENDLY - no XP or league points, gate money only","the match screen says FRIENDLY")
	ok(out.clNews=="FRIENDLY: gate money only (bigger clubs, bigger crowd), no XP or Champions League points.","full time says so")
	-- Mark 21 Dec: "gate only", "scaled by the popularity of the 2 clubs": win, draw or lose, the gate is all you get
	ok(out.competition==nil and out.friendly and out.coinsEarned==out.gateMoney and out.gateMoney>=5 and out.gateMoney<=30,
		"gate money only ("..out.coinsEarned.." coins, gate "..tostring(out.gateMoney)..")")
	ok(out.levelNews==nil and out.motmNews==nil,"no level or Man of the Match XP lines")
	table.insert(gates,out.gateMoney)
end
ok(pr.cl.points==0 and pr.cl.today==0,"4 friendlies v a division club: 0 Champions League points")
ok(pr.season.round==round0 and pr.season.tableRows[1].played==0,"and nothing on the table")
ok(pr.coins>coins0 and pr.record.played==played0+4,"friendlies pay the gate and count as played")
ok(gates[1]==gates[2] and gates[2]==gates[3] and gates[3]==gates[4],"same clubs, same gate, whatever the score: "..table.concat(gates,","))
ok(xpSum()==xp0,"friendlies give no XP (stickers or player-manager): "..xp0.." -> "..xpSum())
-- a bigger club draws a bigger crowd
local R=api.fair.ratings
local big,small=D.CLUBS[1],D.CLUBS[1]
for _,c in ipairs(D.CLUBS) do
	if R[c.name] and R[c.name]>R[big.name] then big=c end
	if R[c.name] and R[c.name]<R[small.name] then small=c end
end
local G=api.fair.friendlyGate
ok(G(55,55)==5 and G(86,86)==30 and G(nil,nil)==5 and G(120,120)==30 and G(70.5,70.5)==18,"gate 5 (two wee clubs) to 30 (two giants)")
local _,outBig=friendly(big.name)
local _,outSmall=friendly(small.name)
ok(outBig.gateMoney>outSmall.gateMoney+8,string.format("%s pays more gate than %s: %d v %d",big.name,small.name,outBig.gateMoney,outSmall.gateMoney))
-- a fixture can't be faked: the server picks the opponent
t+=46 -- MATCH_COOLDOWN is 45 s
local want=S.fixture(pr.season,"league",D.CLUBS)
local first=api.match(kid,"Not So Real Madrid","league")
ok(first and first.away==want and not first.friendly and first.matchLabel:find("LEAGUE FIXTURE 1 of 10"),"a league fixture is the season's opponent, whatever the client sends: "..tostring(first and first.matchLabel))
local _,out=api.fullTime(kid,pr)
ok(pr.season.round==round0+1 and out.competition and pr.cl.today==1,"the fixture counted: table + 1 of today's 10")
t+=46 -- MATCH_COOLDOWN is 45 s
ok(api.match(kid,"Not So Real Madrid","friendlyButCounts")==nil,"an unknown mode is refused")
ok(api.match(kid,"Made Up FC")==nil,"an unknown club is refused")
-- PLAY NEXT FIXTURE until the cap: 10 a day count, the rest don't
local capLine=false
for i=2,13 do
	t+=46 -- MATCH_COOLDOWN is 45 s
	local mode=S.nextFixture(pr.season,D.CLUBS)
	if not mode then api.act(kid,"next") t+=1 mode=S.nextFixture(pr.season,D.CLUBS) end
	local f,o=finish(api.match(kid,"","next"))
	ok(not f.friendly and f.matchLabel and f.matchLabel~="","fixture "..i.." labelled: "..tostring(f.matchLabel))
	if i<=10 then
		ok(pr.cl.today==i,"fixture "..i.." counted ("..pr.cl.today..")")
	else
		ok(pr.cl.today==10 and o.clNews and o.clNews:find("10 fixtures a day count"),"fixture "..i.." over the cap: "..tostring(o.clNews))
		capLine=true
	end
end
ok(capLine,"the cap line was shown")
local capPoints=pr.cl.points
ok(capPoints<=30,"at most 30 points a day ("..capPoints..")")
-- friendlies after the cap: still nothing
friendly(D.CLUBS[1].name)
ok(pr.cl.points==capPoints and pr.cl.today==10,"a friendly after the cap: nothing")
-- next day: fixtures count again, friendlies still don't
T+=86400
friendly(D.CLUBS[1].name)
ok(pr.cl.today==0 or pr.cl.day~=math.floor(T/86400),"a friendly on a new day doesn't start the count")
t+=46 -- MATCH_COOLDOWN is 45 s
local mode=S.nextFixture(pr.season,D.CLUBS)
if not mode then api.act(kid,"next") t+=1 end
finish(api.match(kid,"","next"))
ok(pr.cl.today==1 and pr.cl.day==math.floor(T/86400),"a new day: fixtures count again")
-- PLAY NEXT FIXTURE when the season's over: noFixture, then START NEXT SEASON
-- (and the server hands Season.finish's TROPHY PARTY to the match screen as trophyParty, exactly as given)
do
	local real=S.finish
	local said,handed=0,0
	S.finish=function(...) local p=real(...) S.lastParty=p return p end
	-- (24 Dec: the season rolls into the next by itself, and pays its pack)
	local n0,silver0=pr.season.number,(pr.packs or 0)+(pr.silverPacks or 0)+(pr.goldPacks or 0)+(pr.legendPacks or 0)
	local due=0
	while pr.season.number==n0 do
		t+=46
		S.lastParty="none"
		local _,o=finish(api.match(kid,"","next"))
		ok(S.lastParty~="none","the fixture went through Season.finish")
		ok(o.trophyParty==S.lastParty or (o.trophyParty==nil and S.lastParty==nil),"full time carries Season.finish's party")
		if S.lastParty then said+=1 if S.lastParty.reward then due+=1 end end
		if o.trophyParty then handed+=1 end
	end
	S.finish=real
	ok(said==handed,"every party handed over ("..said..")")
	ok((pr.packs or 0)+(pr.silverPacks or 0)+(pr.goldPacks or 0)+(pr.legendPacks or 0)>=silver0+due,"the season's pack paid ("..due..")")
	ok(pr.season.last and pr.season.last.number==n0 and pr.season.division==pr.season.last.to,"straight on to the next season")
end
t+=46 -- MATCH_COOLDOWN is 45 s
ok(pr.season.round==1 and S.nextFixture(pr.season,D.CLUBS)=="league","START NEXT SEASON gives new fixtures")
-- a challenge isn't a fixture
local other={Name="Bro",DisplayName="Bro",UserId=42,Parent=true}
people[42]=other
api.p[other]=api.load(other)
local today0,ot0=pr.cl.today,api.p[other].cl.today
t+=46 -- MATCH_COOLDOWN is 45 s
pr.lastMatch=-1e9
api.challenge(kid,other)
ok(pr.cl.today==today0 and api.p[other].cl.today==ot0,"a challenge earns no Champions League points either side")
print("PASS friendlies 0 points, fixtures picked by the server, 10 a day cap, a new day, season over, challenges")

-- 5. save and load: the season, its results and the points
t+=46 -- MATCH_COOLDOWN is 45 s
finish(api.match(kid,"","next"))
local before={round=pr.season.round,res=pr.season.results[1],points=pr.cl.points,today=pr.cl.today}
api.save(kid,pr,true)
local back=api.load(kid)
ok(back.season.round==before.round and back.season.results[1].gf==before.res.gf and back.season.length==10,"season and results saved")
ok(back.cl.points==before.points and back.cl.today==before.today,"points and today's count saved")
local bf=api.state(back).fixtures
ok(bf and bf[1].done and bf[2].next,"the fixture list after rejoining: round 1 done, round 2 next")
-- an old save (5-round season, no version) through the real load
local function findSaved(tbl,depth)
	if depth>3 or type(tbl)~="table" then return nil end
	if type(tbl.season)=="table" and tbl.collection then return tbl end
	for _,x in pairs(tbl) do local f=findSaved(x,depth+1) if f then return f end end
end
local rec
for k,x in pairs(store) do if type(k)=="string" and k:find("41") and type(x)=="table" then rec=rec or findSaved(x,1) end end
ok(rec,"found the saved profile in the store")
rec.season={division=3,number=1,round=4,cup=1,youth=0,trophies={},news="",tableRows={}}
for j=1,6 do rec.season.tableRows[j]={name=j==1 and "Kid FC" or back.season.tableRows[j].name,points=3,diff=1,played=3} end
local oldLoad=api.load(kid)
ok(oldLoad.season.length==10 and oldLoad.season.round==4 and oldLoad.season.v==S.VERSION,"an old save loads into a 10-round season at round 4")
local of=api.state(oldLoad).fixtures
ok(#of==13 and of[1].done and of[3].done and of[4].kind=="cup" and of[4].next,"old save: rounds 1-3 done, the cup quarter-final next")
rec.season="rubbish"
ok(api.load(kid).season.round==1,"a rubbish season = a new one")
print("PASS save/load, old 5-round saves, bad saves")

-- 6. LATEST SCORES / FULL TIME SCORES: the round's other matches at half time and full time are the ones in the table
do
	local function rowsOf(season) local o={} for _,r in ipairs(season.tableRows) do o[r.name]={p=r.points,d=r.diff,n=r.played} end return o end
	local function agrees(before,after,games,what)
		ok(#games==2,what..": two other matches")
		for _,g in ipairs(games) do
			local a,b=before[g.home],before[g.away]
			local a2,b2=after[g.home],after[g.away]
			local pa=g.hg>g.ag and 3 or g.hg==g.ag and 1 or 0
			local pb=g.ag>g.hg and 3 or g.hg==g.ag and 1 or 0
			ok(a2.d-a.d==g.hg-g.ag and b2.d-b.d==g.ag-g.hg,what..": goal difference agrees")
			ok(a2.p-a.p==pa and b2.p-b.p==pb and a2.n==a.n+1 and b2.n==b.n+1,what..": points agree")
		end
	end
	-- the season on its own: a whole season with the others played beforehand
	local z=S.new() S.setup(z,D.CLUBS,"Home FC")
	ok(S.scores(nil)==nil and S.scores(nil,true)==nil,"no other matches, no scores")
	while z.round<=z.length do
		local before=rowsOf(z)
		local others=S.others(z,lookup,E.simulateMatch)
		local now=rowsOf(z)
		for name,r in pairs(before) do ok(now[name].p==r.p and now[name].n==r.n,"looking doesn't touch the table") end
		local opp=S.fixture(z,"league",D.CLUBS)
		ok((others.rival~=nil)==(z.round>1) and others.rival~=opp and others.rival~="Home FC","a rival from week 2, never today's opponent")
		local half,full=S.scores(others),S.scores(others,true)
		ok(not half.final and full.final,"half time isn't final")
		for i,g in ipairs(half.games) do
			local f=full.games[i]
			ok(g.home==f.home and g.away==f.away and g.hg<=f.hg and g.ag<=f.ag and g.hg>=0 and g.ag>=0,"half-time score never more than full time")
			for k in pairs(g) do ok(k=="home" or k=="away" or k=="hg" or k=="ag","half time gives nothing else away: "..k) end
		end
		S.finish(z,"league",{homeGoals=1,awayGoals=1},lookup,function() error("played twice") end,others)
		agrees(before,rowsOf(z),full.games,"season")
		if z.round<=z.length then -- last week's scores can't be used again
			local played=0
			S.finish(copy(z),"league",{homeGoals=0,awayGoals=0},lookup,function(a,b) played+=1 return E.simulateMatch(a,b) end,others)
			ok(played==2,"another round's scores are ignored")
		end
	end
	ok(S.others(z,lookup,E.simulateMatch)==nil,"season over: none")
	-- through the real server, stop by stop
	local lad={Name="Lad",DisplayName="Lad",UserId=43,Parent=true}
	people[43]=lad
	api.p[lad]=api.load(lad)
	local lp=api.p[lad]
	local function play(club,mode)
		t+=46 -- MATCH_COOLDOWN is 45 s
		local out,half=api.match(lad,club,mode),nil
		local steps=0
		while out and (out.minute<(out.last or 90) or out.pendingShot) do
			steps+=1
			ok(steps<500,"the match ends")
			if out.halfTime then
				half=out
				out=api.half(lad,{})
			else
				ok(out.scores==nil,"no scores before half time or in the second half")
				if out.pendingShot then out=api.shot(lad,nil) else out=api.on(lad) end
			end
		end
		ok(out and half and lp.live==nil,"played through")
		return half,out
	end
	for week=1,3 do
		local before=rowsOf(lp.season)
		local half,full=play("","next")
		ok(half.scores and not half.scores.final and half.scores.round==week,"half time has the scores, week "..week)
		ok(full.scores and full.scores.final and full.scores.round==week,"full time has them too")
		for i,g in ipairs(half.scores.games) do
			local f=full.scores.games[i]
			ok(g.home==f.home and g.away==f.away and g.hg<=f.hg and g.ag<=f.ag,"the same matches, never fewer goals")
		end
		ok(half.state.season.others==nil,"the season sent to the screen doesn't hold the results")
		agrees(before,rowsOf(lp.season),full.scores.games,"server")
		ok(S.ranking(lp.season)[full.scores.place]==lp.season.tableRows[1],"your place is the table's")
	end
	ok(S.nextFixture(lp.season,D.CLUBS)=="cup","now a cup tie")
	local half,full=play("","next")
	ok(half.scores==nil and full.scores==nil,"a cup tie shows no other scores")
	half,full=play(weak)
	ok(half.scores==nil and full.scores==nil,"a friendly shows no other scores")
	-- left at half time: finished with the same results
	while S.nextFixture(lp.season,D.CLUBS)=="cup" do play("","next") end
	t+=46
	local before,out=rowsOf(lp.season),api.match(lad,"","next")
	while not out.halfTime do if out.pendingShot then out=api.shot(lad,nil) else out=api.on(lad) end end
	local kept=S.scores(lp.live.others,true)
	local _,done=api.fullTime(lad,lp)
	for i,g in ipairs(kept.games) do ok(done.scores.games[i].hg==g.hg and done.scores.games[i].ag==g.ag,"left at half time: the same results") end
	agrees(before,rowsOf(lp.season),kept.games,"left at half time")
end
print("PASS other matches' scores: half time <= full time = the league table; none for cups and friendlies")
print(string.format("ALL PASS fixtures (%d checks)",checks))

-- 9. A LEVEL CUP TIE through the real server (Mark, 28 Dec): 120 minutes, penalties, and what it pays. Forced level by hand.
do
	local real=E.playTo
	local force=true
	E.playTo=function(m,last)
		local w=E.lastMinute(m)
		if force and m.knockout and m.minute<w and last>=w and not m.pending then
			real(m,w-1)
			if m.pending then return end
			m.sides[2].goals=m.sides[1].goals
		end
		return real(m,last)
	end
	local seen={won=0,lost=0,left=0}
	for n=1,40 do
		t+=1000
		local lad={Name="Cup"..n,DisplayName="Cup"..n,UserId=5000+n,Parent=true}
		people[lad.UserId]=lad
		api.p[lad]=api.load(lad)
		local p=api.p[lad]
		local out=api.match(lad,"","cup")
		ok(out and out.contest.cup,"a cup tie")
		local coins,extra,kicks,left=p.coins,false,0,n%8==0
		for step=1,500 do
			if not p.live then break end
			if out.halfTime then out=api.half(lad,{})
			elseif out.pendingShot then
				if out.pendingShot.shootout then
					kicks+=1
					ok(out.last==120 and out.minute==120 and out.homeGoals==out.awayGoals and out.cupPens and #out.cupPens.mine+#out.cupPens.theirs==kicks-1 and not out.cupPens.won and not out.cupPens.lost,"the screen has every kick so far")
					if left and kicks==3 then local _,o=api.fullTime(lad,p) out=o seen.left+=1 break end -- he walks away in the middle
				end
				out=api.shot(lad,out.pendingShot.defend and {col=1,row=1,timing="good"} or not out.pendingShot.choice and {col=1,row=1,power=.65} or nil)
			else
				if out.minute>90 then extra=true end
				out=api.on(lad)
			end
		end
		ok(p.live==nil and out.state,"finished and paid")
		if out.cupPens then
			local P=out.cupPens
			ok(extra or left,"after extra time") ok(P.won~=P.lost and (P.won or P.lost),"one winner")
			ok(p.record.played==1 and p.record.won==(P.won and 1 or 0) and p.record.lost==(P.won and 0 or 1) and p.record.drawn==0,"a win or a defeat, never a draw")
			ok(p.season.cup==(P.won and 2 or 4) and p.season.cupResults[1].pf~=p.season.cupResults[1].pa,"the cup goes on, or it's over: no replay")
			ok(p.history[1].scored==out.homeGoals and p.history[1].conceded==out.awayGoals and out.homeGoals==out.awayGoals and p.history[1].pens==(P.won and "W" or "L"),"the score is the match's")
			ok(p.hall==nil or p.hall.wins==(P.won and 1 or 0),"the Hall of Fame counts it too")
			ok(p.coins-coins==out.coinsEarned,"the coins on the card are the coins he got")
			seen[P.won and "won" or "lost"]+=1
		end
	end
	E.playTo=real
	ok(seen.won>3 and seen.lost>3 and seen.left>0,"both seen: "..seen.won.." "..seen.lost.." "..seen.left)
	print("PASS level cup ties on the server: "..seen.won.." won and "..seen.lost.." lost on penalties, "..seen.left.." walked away from")
end

-- ONE CLEAR GOAL (Season.goal, 29 Dec): 400 whole seasons with made-up scores. Whatever it promises must come true, and it's always short
do
	local S=dofile('Season.lua')
	local seen,n={},0
	local function res(a,b) return {homeGoals=a,awayGoals=b} end
	local function look(name) return name end
	for game=1,400 do
		local s=S.new() s.division=game%3+1
		S.setup(s,D.CLUBS,"Us")
		local lean=math.random(0,4) -- some of us win a lot, some hardly ever
		local sure,near=nil,nil
		for _=1,20 do
			local mode,_,home=S.nextFixture(s,D.CLUBS)
			if not mode then break end
			local g=S.goal(s,D.CLUBS)
			ok(g==nil or #g<=32,"short enough: "..tostring(g))
			if g then seen[g:gsub("%d+","n")]=true n+=1 end
			if g=="YOU'RE GOING UP!" or g=="YOU'RE THE CHAMPIONS!" then sure=g end
			if sure and mode=="league" then ok(g==sure,"once it's certain it stays certain: "..tostring(g)) end
			local x,y=math.random(0,lean),math.random(0,4-lean)
			if mode=="cup" and x==y then x+=1 end
			local before,div=g,s.division
			local party=S.finish(s,mode,res(x,y),look,function() return res(math.random(0,3),math.random(0,3)) end)
			if mode=="cup" then
				if before=="WIN THIS TO LIFT THE CUP!" then ok((party~=nil)==(x>y),"the cup's lifted if he wins it") end
			else
				if x>y and before=="WIN THIS AND YOU'RE UP!" then near="up" elseif x>y and before=="WIN THIS FOR THE TITLE!" then near="title" end
				if s.nextDivision then
					if sure=="YOU'RE GOING UP!" or near=="up" then ok(s.place<=2 and s.nextDivision==div-1,"promised up: finished "..s.place) end
					if sure=="YOU'RE THE CHAMPIONS!" or near=="title" then ok(s.place==1,"promised the title: finished "..s.place) end
				end
			end
		end
	end
	for _,g in ipairs({"FINISH TOP n TO GO UP","FINISH TOP TO WIN IT ALL","WIN THIS AND YOU'RE UP!","WIN n MORE AND YOU'RE UP!","WIN THIS FOR THE TITLE!","n POINTS OFF GOING UP","YOU'RE GOING UP!","n WINS TO LIFT THE CUP","DON'T FINISH LAST: STAY UP!"}) do ok(seen[g],"seen: "..g) end
	local own={a=true,b=true,c=true}
	ok(S.pageGoal({Zed={"a","x"},Abc={"b","y","z"},Full={"c"}},function(k) return own[k] end)=="1 STICKER TO FINISH ZED","the page nearest to full, never a full one")
	ok(S.pageGoal({Full={"c"}},function(k) return own[k] end)==nil,"nothing left to collect")
	local kinds=0 for _ in pairs(seen) do kinds+=1 end
	print("PASS one clear goal: "..n.." goals in 400 seasons, "..kinds.." kinds, every promise kept")
end
