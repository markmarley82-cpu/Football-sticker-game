-- PLAYER MARKET on the real StickerServer with in-memory mocks (same stand-ins as tests/legendpack.lua).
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
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,state=stateFor,team=SetTeamRemote.OnServerInvoke}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local p={Name="Kid",DisplayName="Kid",UserId=31}
people[31]=p
api.p[p]=api.load(p)
local pr=api.p[p]
local function act(name,value) t+=1 return api.act(p,name,value) end
-- prices (Mark: ~500-1000 coins an hour; a pack ~10-15 min, a 4-star ~1.5 hours, a 5-star ~6-12 hours)
local want={[1]=75,[2]=150,[3]=400,[4]=1200,[5]=6000}
for s=1,5 do ok(D.MARKET_PRICES[s]==want[s],"price "..s.."-star") end
ok(D.MARKET_REFRESH_PRICE==150 and D.MARKET_PERIOD==21600,"refresh 150, 6 hours")
local st=api.state(pr)
ok(st.legendPrice==2500 and st.packPrice==150,"legendary pack 2500, pack 150")
-- what can be listed: normal stickers only
ok(not D.marketOk(D.editions[1].key) and not D.marketOk(D.weekly[1].key),"never LEGEND or TEAM OF THE WEEK")
ok(not D.marketOk(D.academy[1].key) and not D.marketOk(D.STARTERS[1].key),"never academy or starters")
for _,g in pairs(D.gold) do ok(not D.marketOk(g.key),"never gold "..g.key) end
ok(not D.marketOk("ME|31") and not D.marketOk("nonsense") and not D.marketOk(nil),"never ME or rubbish")
-- the list: determinism, mix, and how often a 5-star turns up
local function same(a,b) if #a~=#b then return false end for i=1,#a do if a[i].key~=b[i].key then return false end end return true end
local fives,differ=0,0
local P=D.marketPeriod(T)
for period=P,P+399 do
	local l=D.marketList(31,period,0)
	ok(#l==12,"12 cards")
	ok(same(l,D.marketList(31,period,0)),"same list for the same player and period")
	if not same(l,D.marketList(31,period+1,0)) then differ+=1 end
	local n,seen={},{}
	for _,x in ipairs(l) do
		ok(D.marketOk(x.key) and not seen[x.key],"good, no repeats")
		seen[x.key]=true
		ok(x.price==D.MARKET_PRICES[x.stars],"price matches stars")
		n[x.stars]=(n[x.stars] or 0)+1
	end
	ok((n[1] or 0)+(n[2] or 0)==6 and n[3]==4 and (n[4] or 0)+(n[5] or 0)==2 and (n[5] or 0)<=1,"mix 6/4/2")
	if n[5] then fives+=1 end
end
ok(differ==400,"a new list every period")
ok(fives>=70 and fives<=130,"5-star about 1 list in 4: "..fives.."/400")
ok(not same(D.marketList(31,P,0),D.marketList(32,P,0)),"another player gets another list")
ok(not same(D.marketList(31,P,0),D.marketList(31,P,1)),"a refresh gives another list")
-- NEW: some slots look for cards you don't own
local some=D.marketList(31,P,0,function() return false end)
local own={} for i=1,8 do own[some[i].key]=true end
local l2=D.marketList(31,P,0,function(k) return own[k]==true end)
local newOnes=0 for _,x in ipairs(l2) do if not own[x.key] then newOnes+=1 end end
ok(newOnes>=4,"at least 4 cards you don't own: "..newOnes)
ok(#D.marketList(31,P,0,function() return true end)==12,"still 12 when you own everything")
-- the server: the market comes back with every ClubAction answer
pr.collection={}
pr.coins=0
local r=act("market")
ok(r.market and #r.market.items==12,"12 for sale")
ok(r.market.secondsLeft>0 and r.market.secondsLeft<=21600 and r.market.canRefresh and r.market.refreshPrice==150,"countdown and refresh")
local first=r.market.items
local cheap=first[#first] -- best first, so the last is the cheapest
for _,x in ipairs(first) do ok(not x.sold and not x.owned,"nothing sold or owned yet") end
-- coins
r=act("marketBuy",{slot=cheap.slot,key=cheap.key})
ok(not r.applied and pr.coins==0 and not pr.collection[cheap.key],"no coins: refused")
pr.coins=cheap.price+5
r=act("marketBuy",{slot=cheap.slot,key=cheap.key})
ok(r.applied and pr.coins==5 and pr.collection[cheap.key].count==1 and pr.collection[cheap.key].shiny==0,"bought, plain, coins taken")
ok(r.message:find("Signed"),"message: "..r.message)
ok(r.market.items[#r.market.items].sold and r.market.items[#r.market.items].owned,"SOLD and OWNED after")
-- can't buy twice
pr.coins=10000
r=act("marketBuy",{slot=cheap.slot,key=cheap.key})
ok(not r.applied and pr.coins==10000 and pr.collection[cheap.key].count==1,"can't buy twice")
-- can't buy what's not listed, or fake a key/slot
local notListed
for i=1,200 do local k=D.ALL[i].key local listed=false for _,x in ipairs(first) do if x.key==k then listed=true end end if not listed then notListed=k break end end
for _,bad in ipairs({{slot=1,key=notListed},{slot=1,key=D.editions[1].key},{slot=99,key=first[1].key},{slot=1},{key=first[1].key},"x",42,{slot=1.5,key=first[1].key}}) do
	r=act("marketBuy",bad)
	ok(not r.applied and pr.coins==10000,"refused a made-up buy")
end
ok(not pr.collection[notListed] and not pr.collection[D.editions[1].key],"nothing made up added")
-- price comes from the server, not the client
r=act("marketBuy",{slot=first[1].slot,key=first[1].key,price=1})
ok(r.applied and pr.coins==10000-first[1].price,"server price used ("..first[1].price..")")
-- saved and loaded: the same list, sold stays sold
ok(api.save(p,pr)~=false,"saved")
local again=api.load(p)
ok(again.market and again.market.period==P and #again.market.bought==2,"market comes back with 2 bought")
api.p[p]=again pr=again
r=act("market")
for i,x in ipairs(r.market.items) do ok(x.key==first[i].key,"same list after rejoin") end
ok(r.market.items[1].sold and r.market.items[12].sold,"still SOLD after rejoin")
-- old and bad saves
local good=store["player_31"].market
store["player_31"].market=nil
ok(api.load(p).market==nil,"old save: no market yet")
store["player_31"].market={period=P,keys={"nonsense"},bought={1}}
ok(api.load(p).market==nil,"bad keys: a fresh list")
store["player_31"].market={period=P-1,keys={first[1].key},bought={}}
ok(api.load(p).market==nil,"old period: a fresh list")
store["player_31"].market={period=P,keys={first[1].key,first[2].key},bought={1,1,"x",7},refreshes=9}
local m=api.load(p).market
ok(m and #m.bought==1 and m.refreshes==1,"bad bought/refreshes cleaned")
store["player_31"].market=good
-- refresh: 150 coins, once a period
pr.coins=149
r=act("marketRefresh")
ok(not r.applied and pr.coins==149,"refresh needs 150")
pr.coins=200
r=act("marketRefresh")
ok(r.applied and pr.coins==50 and not r.market.canRefresh,"refresh: 200 -> 50")
ok(not same(r.market.items,first),"a new list")
for _,x in ipairs(r.market.items) do ok(not x.sold,"nothing sold on the new list") end
r=act("marketRefresh")
ok(not r.applied and pr.coins==50,"only once a period")
-- the next period: a new list by itself, refresh allowed again
T+=21600
r=act("market")
ok(r.market.canRefresh and pr.market.period==P+1 and pr.market.refreshes==0,"next period: new list, refresh allowed")
-- gold star after buying the last card of a club
local target=r.market.items[1]
local club=D.BY_KEY[target.key].club.name
pr.collection={}
for _,k in ipairs(D.CLUB_KEYS[club]) do if k~=target.key then pr.collection[k]={count=1,shiny=0} end end
pr.coins=10000
r=act("marketBuy",{slot=target.slot,key=target.key})
ok(r.applied and pr.collection[D.gold[club].key] and r.message:find("GOLD STAR"),"gold star after the last card of "..club..": "..r.message)
-- testers pay like anyone
pr.tester=true
pr.coins=0
local t2=r.market.items[2]
r=act("marketBuy",{slot=t2.slot,key=t2.key})
ok(not r.applied and pr.coins==0,"testers get nothing free")
-- selling still works beside it, and ME cards never go anywhere
pr.collection[target.key].count=3
r=act("sell",target.key)
ok(pr.collection[target.key].count==2 and pr.coins>0,"sell a spare")
r=act("sell","ME|31")
ok(not pr.collection["ME|31"],"ME card never sold")
-- THE SWAP BOARD (GPT's bug report, 29 Dec): a listed card is never sold, and an offer that stops being good leaves the board
do
	local lads={}
	for i,name in ipairs({"Ann","Bob","Cat"}) do
		local l={Name=name,DisplayName=name,UserId=100+i}
		people[l.UserId]=l
		api.p[l]=api.load(l)
		api.p[l].canSave=true
		lads[i]=l
	end
	local A,B,C=lads[1],lads[2],lads[3]
	local function go(who,what,value) t+=1 local r=api.act(who,what,value) ok(r,"answered "..what) return r end
	local function onBoard(who,owner) for _,x in ipairs(go(who,"market").board) do if x.id==owner.UserId then return x end end end
	local fives={}
	for _,e in ipairs(D.ALL) do if e.stars==5 and #fives<3 then fives[#fives+1]=e.key end end
	local function give(who,key,count,shiny) api.p[who].collection={[key]={count=count,shiny=shiny}} end
	-- 1, 2 and 3 plain copies, 0 to 3 shiny ones on top, SELL 1 (pressed lots) and SELL ALL
	for plain=1,3 do for shiny=0,3 do for _,how in ipairs({"sell","sellall"}) do
		for _,l in ipairs(lads) do go(l,"cancel") end
		give(A,fives[1],plain+shiny,shiny) give(B,fives[2],2,0) give(C,fives[3],2,0)
		local what=plain.." plain, "..shiny.." shiny, "..how
		local mine=go(A,"post",fives[1]).mine
		ok((mine==fives[1])==(plain+shiny>1),what..": listed if there's a spare")
		if mine then
			go(B,"post",fives[2]) go(C,"post",fives[3])
			go(A,"request",{id=B.UserId,give=fives[1],take=fives[2]})
			for _=1,6 do go(A,how,fives[1]) end
			local rec=api.p[A].collection[fives[1]]
			ok(rec.count-rec.shiny>=1 and rec.count>=2,what..": the listed plain copy is still there")
			local r=go(B,"accept",{id=A.UserId,give=fives[2],take=fives[1]})
			ok(api.p[B].collection[fives[1]] and api.p[A].collection[fives[2]],what..": the swap goes through: "..r.message)
		end
	end end end
	-- not listed: SELL ALL still leaves just one
	for _,l in ipairs(lads) do go(l,"cancel") end
	give(A,fives[1],4,1) go(A,"sellall")
	ok(api.p[A].collection[fives[1]].count==1,"not listed: sells down to one")
	-- a prospect put in the team comes off the board, and doesn't block whoever he was offered to
	local pk=D.prospectKey(4242,1)
	for auto=1,2 do
		local pa=api.p[A]
		pa.collection={[pk]={count=1,shiny=0}}
		local was=pa.team.slots[11]
		ok(go(A,"post",pk).mine==pk and onBoard(B,A),"prospect listed")
		local same
		for _,e in ipairs(D.ALL) do if e.stars==D.BY_KEY[pk].stars and not same then same=e.key end end
		give(B,same,2,0)
		go(B,"post",same)
		go(A,"request",{id=B.UserId,give=pk,take=same})
		if auto==1 then
			local slots=table.clone(pa.team.slots)
			slots[11]=pk
			ok(api.team(A,pa.team.formation,slots,pa.team.style),"he's picked")
		else -- (AUTO PICK, or anything else that changes the team)
			pa.team.slots[11]=pk
		end
		ok(table.find(pa.team.slots,pk),"he's in the team")
		ok(not onBoard(B,A),"off the board for the others")
		ok(go(A,"market").mine==nil,"off the board for him")
		-- B can be asked by somebody else straight away
		local ck
		for _,e in ipairs(D.ALL) do if e.stars==D.BY_KEY[pk].stars and e.key~=same then ck=e.key break end end
		give(C,ck,2,0)
		go(C,"post",ck)
		local r=go(C,"request",{id=B.UserId,give=ck,take=same})
		ok(r.message=="Request sent.","B can be asked again: "..r.message)
		pa.team.slots[11]=was
		ok(go(A,"post",pk).mine==pk and onBoard(B,A),"out of the team: he can be listed again")
		for _,l in ipairs(lads) do go(l,"cancel") end
	end
	-- "1 second", not "1 seconds"
	api.p[A].nameTime=t+1.9
	local words=go(A,"clubName","Some Town").message
	ok(words:find("in 1 second%.$"),"one second: "..words)
	print("PASS the swap board: a listed card is never sold, a picked prospect comes off, nobody is left blocked")
end
print(string.format("PASS player market: %d checks, 400 lists, 5-star in %d",checks,fives))
