-- LOOKS SHOP (branch looks-shop): Robux buys looks only. On the real StickerServer and the real
-- LooksServer with in-memory mocks (same stand-ins as tests/achievements.lua):
-- the price table, the retired coin bundles still handing over an in-flight receipt exactly once,
-- no gate money, looks receipts once per PurchaseId and only after the save works, Robux ground
-- levels (and no coin achievements for them), refusals (not made yet, owned, coming soon, passes,
-- bundles not worth it, words), testers free, and nothing in the looks shop touching coins, packs,
-- stickers, XP, stats or the team.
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
local GRANTED,NOT_YET="PurchaseGranted","NotProcessedYet"
Enum=setmetatable({ProductPurchaseDecision={PurchaseGranted=GRANTED,NotProcessedYet=NOT_YET}},{__index=function()return {}end})
local all={}
local function new()
 local o={SetAttribute=function(self,k,val)self[k]=val end,GetAttribute=function(self,k)return self[k]end,Destroy=function(o)o.dead=true end,WaitForChild=function(self,k)return k end,FireClient=function()end,Connect=function()end}
 all[#all+1]=o
 function o:GetChildren() local list={};for _,p in ipairs(all)do if p.Parent==self then list[#list+1]=p end end;return list end
 return setmetatable(o,{__index=function(p,k)if k=="Position"then return p.CFrame end end})
end
Instance={new=new}
-- BETA (Mark, 22 Dec): Data.LOOKS.ALL_SOON shuts the whole shop. First: shut means shut. Then the rest of this suite
-- runs with it open, so the shop still works the day it's switched back on.
local dataSource=io.open('FootballData.lua'):read('*a')
do
	local shut=dofile('FootballData.lua')
	if shut.LOOKS.ALL_SOON then
		local LK=dofile('Looks.lua') local n=0
		for key,x in pairs(shut.LOOKS.BY_KEY) do
			n+=1
			assert(x.soon and LK.canBuy(LK.clean(nil,shut),key,shut)==false,"shut: "..key)
			if x.slot then
				local mine=LK.clean({owned={[key]=true},pick={[x.slot]=key}},shut)
				assert(next(LK.active(mine,shut,true,key))==nil,"shut, so not shown: "..key)
			end
		end
		assert(shut.LOOKS.featured(2900)==nil,"nothing featured while shut")
		print("PASS shop shut for the beta: "..n.." looks can't be bought, tried or shown")
	end
end
local openSource,swaps=dataSource:gsub("Data%.LOOKS%.ALL_SOON=true","Data.LOOKS.ALL_SOON=false")
assert(swaps<=1,"one ALL_SOON switch")
local D=assert(load(openSource,"@FootballData.lua"))()
local E=dofile('MatchEngine.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=E,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local people={}
local players={PlayerRemoving=new(),PlayerAdded=new(),GetPlayers=function() return {} end,GetPlayerByUserId=function(_,id)return people[id] end,
 GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local store={}
local storeDown=false
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) if storeDown then return nil end local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
task={wait=function(n) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end,defer=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local prompts={}
local market={PromptProductPurchase=function(_,pl,id) table.insert(prompts,{who=pl,id=id}) end,
 PromptGamePassPurchase=function(_,pl,id) table.insert(prompts,{who=pl,pass=id}) end,PromptGamePassPurchaseFinished=new()}
local filterCalls=0
local textService={FilterStringAsync=function(_,text)
 filterCalls+=1
 return {GetNonChatStringForBroadcastAsync=function() return (text:lower():find("rude") and string.rep("#",#text)) or text end}
end}
local services={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage,MarketplaceService=market,TextService=textService}
game={GetService=function(_,k)return services[k] end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
-- no LooksServer next to the server in part 1 (the coin receipts are StickerServer's own)
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end,FindFirstChild=function() return nil end}}
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end,
 FindFirstChild=function() return nil end,WaitForChild=function() return nil end}
local src=(io.open('StickerServer.lua'):read('*a'):gsub('local TESTERS_ON = false','local TESTERS_ON = true')) -- (testers are off for the beta)
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local shopFrom=src:find('-- ROBUX SHOP: Roblox calls ProcessReceipt',1,true)
local shopTo=src:find('-- COMPETITIONS: server cups',1,true)
assert(shopFrom and shopTo,"found the ROBUX SHOP section")
local A=dofile('Achievements.lua')
modules.Achievements=A
local api=assert(load(server..src:sub(shopFrom,shopTo-1)..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,state=stateFor,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,
 upgrade=BuyUpgradeRemote.OnServerInvoke,receipt=MarketplaceService.ProcessReceipt,ctx=achCtx,isTester=isTester}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end

-- 1. THE PRICE TABLE (Data.LOOKS) and the old SHOP
local L=D.LOOKS
local tabs={} for _,x in ipairs(L.tabs) do tabs[x]=true end
local keys={}
local NOT_LOOKS={"coins","packs","legendPacks","silverPacks","goldPacks","stats","xp","boost","att","def","pas","rating","edge","stars"}
for _,x in ipairs(L.items) do
	ok(not keys[x.key],"unique key "..x.key) keys[x.key]=true
	ok(tabs[x.tab] and x.tab~="BUNDLES","item in a real tab: "..x.key)
	ok(x.price>=25 and x.price<=150,"most items 25-150 R$: "..x.key.." "..x.price)
	ok(type(x.name)=="string" and type(x.about)=="string" and type(x.icon)=="string","words and an icon slot: "..x.key)
	for _,f in ipairs(NOT_LOOKS) do ok(x[f]==nil,"looks only, no "..f..": "..x.key) end
	ok(x.pass or x.celebration or tonumber(x.id),"a product id (0 = not made yet): "..x.key)
	if x.words then ok(x.slot and (x.words=="ads" or x.words=="stand"),"words items have a slot: "..x.key) end
	if x.pass then
		local found=false for _,p in ipairs(D.SHOP.passes) do if p.key==x.pass then found=true end end
		ok(found,"pass item points at a real pass: "..x.key)
	end
end
for _,b in ipairs(L.bundles) do
	ok(not keys[b.key],"unique key "..b.key) keys[b.key]=true
	ok(b.price>=199 and b.price<=400,"bundles 199-400 R$: "..b.key)
	local sum=0
	for _,k in ipairs(b.items) do ok(L.BY_KEY[k] and not L.BY_KEY[k].soon and not L.BY_KEY[k].pass,"bundle item sold on its own: "..k) sum+=L.BY_KEY[k].price end
	ok(sum>b.price,"a bundle is cheaper than its parts: "..b.key.." "..b.price.." < "..sum)
	for _,f in ipairs(NOT_LOOKS) do ok(b[f]==nil,"looks only, no "..f..": "..b.key) end
end
for _,u in ipairs(B.UPGRADES) do
	ok(L.upgrades[u.id] and #L.upgrades[u.id]==u.max,"one Robux product per level of "..u.id)
	for _,x in ipairs(L.upgrades[u.id]) do ok(x.price>=25 and x.price<=150,"upgrade level 25-150 R$") end
end
local MascotArt=dofile('MascotArt.lua')
local mascots=0
for _,x in ipairs(L.items) do if x.mascot then mascots+=1 ok(MascotArt.MODELS[x.mascot],"mascot model for "..x.key) end end
ok(mascots==6 and #MascotArt.ORDER==6,"six mascots")
for kind,m in pairs(MascotArt.MODELS) do
	local arm=0 for _,p in ipairs(m.parts) do if p.arm then arm+=1 end end
	ok(#m.parts>=30 and arm>=2 and #m.shoulder==3,"mascot "..kind.." has parts and a waving arm")
end
-- the weekly FEATURED item: everything sellable takes a turn, never a COMING SOON one
local seen,sellable={},0
for _,x in ipairs(L.items) do if not x.soon and not x.pass and not x.celebration then sellable+=1 end end
for week=2900,2900+sellable-1 do
	local f=L.featured(week)
	ok(f and not f.soon and not f.pass and not f.celebration and not seen[f.key],"featured week "..week)
	seen[f.key]=true
	ok(L.featured(week).key==f.key,"same item all week")
end
-- the old SHOP: nothing left that sells coins or packs for Robux
for _,x in ipairs(D.SHOP.products) do
	if x.coins or x.packs then ok(x.retired==true,"retired: "..x.key) end
end
local ids={} for _,x in ipairs(D.SHOP.products) do ids[x.key]=x.id end
ok(ids.coins500==3747419457 and ids.coins1200==3747419463,"coin product ids kept for in-flight receipts")
print("PASS price table: "..#L.items.." items, "..#L.bundles.." bundles, "..sellable.." featured in turn, coin bundles retired")

-- 2. RETIRED COIN BUNDLES: not sold, but an in-flight receipt is still handed over, once
local kid={Name="Kid",DisplayName="Kid",UserId=31,Parent=true,SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
people[31]=kid
api.p[kid]=api.load(kid)
local pr=api.p[kid]
ok(pr.canSave,"saving on in the mock")
for _,key in ipairs({"coins500","coins1200","pack1","pack5"}) do
	t+=1
	local r=api.act(kid,"buy",key)
	ok(r and r.message=="That isn't in the shop." and #prompts==0,"not sold any more: "..key)
end
pr.coins=100
local r1={PlayerId=31,ProductId=3747419457,PurchaseId="coins-r1"}
ok(api.receipt(r1)==GRANTED and pr.coins==600,"in-flight 500 COINS handed over")
ok(store["player_31"].coins==600 and table.find(store["player_31"].receipts,"coins-r1"),"saved with its receipt")
ok(api.receipt(r1)==GRANTED and pr.coins==600,"Roblox asking again: granted, not paid twice")
ok(api.receipt({PlayerId=31,ProductId=3747419463,PurchaseId="coins-r2"})==GRANTED and pr.coins==1800,"in-flight 1,200 COINS handed over once")
storeDown=true
ok(api.receipt({PlayerId=31,ProductId=3747419457,PurchaseId="coins-r3"})==NOT_YET and pr.coins==1800 and not table.find(pr.receipts,"coins-r3"),"save failed: taken back, Roblox retries")
storeDown=false
pr.canSave=true
ok(api.receipt({PlayerId=31,ProductId=3747419457,PurchaseId="coins-r3"})==GRANTED and pr.coins==2300,"retried once saving works")
ok(api.receipt({PlayerId=99,ProductId=3747419457,PurchaseId="coins-r4"})==NOT_YET,"player not here: not yet")
print("PASS retired coin bundles: refused in the shop, in-flight receipts granted exactly once")

-- 3. NO GATE MONEY: a fully built ground pays nothing extra at home
pr.ground={stands=4,lights=2,screen=1,shop=2}
ok(api.state(pr).gateMoney==0,"state says no gate money")
local function advance(result)
 for _=1,100 do
  assert(result,"match failed to advance")
  if result.tooSoon or result.coinsEarned~=nil then return result end
  if result.pendingShot then result=api.shot(kid,result.pendingShot.defend and {col=1,row=2,timing="good"} or {col=2,row=2,power=0.5})
  elseif result.halfTime then result=api.half(kid,{})
  else result=api.on(kid) end
 end
 error("match never finished")
end
for i=1,3 do
	t+=46 -- MATCH_COOLDOWN is 45 s
	local before=pr.coins
	local out=advance(api.match(kid,"","next")) -- league fixtures
	ok((out.gateMoney or 0)==0,"no gate money at full time")
	ok(pr.coins-before>=out.coinsEarned,"match coins paid as usual (achievements/missions may add more)")
end
-- friendlies pay a gate (Mark, 21 Dec) from the two clubs' popularity only: a fully built ground pays no more
local club=D.CLUBS[#D.CLUBS].name
t+=46
pr.injuries,pr.suspended,pr.fitness={},{},{} -- (the same eleven both times)
local built=advance(api.match(kid,club))
local saved={} for k,v in pairs(pr.ground) do saved[k]=v if type(v)=="number" then pr.ground[k]=0 end end
t+=46
pr.injuries,pr.suspended,pr.fitness={},{},{}
local bare=advance(api.match(kid,club))
for k,v in pairs(saved) do pr.ground[k]=v end
ok(built.friendly and built.gateMoney>=5 and built.gateMoney==bare.gateMoney and built.coinsEarned==built.gateMoney,
	"friendly gate the same on a built ground and a bare one ("..built.gateMoney.." v "..bare.gateMoney..")")
print("PASS no gate money from upgrades: 3 league fixtures on a fully built ground, a friendly's gate the same built or bare")

-- 3b. THE BURGER VAN AND CLUB SHOP (Mark, 24 Dec): coins at home league and cup games only, built with coins only
do
	local S=modules.Season
	local LK=dofile('Looks.lua')
	ok(LK.upgradeOffer({shop=0},"shop",D,2)==nil and LK.upgradeOffer({stands=0},"stands",D,4)==nil and LK.upgradeOffer({lights=0},"lights",D,2)~=nil,"the shop and stands earn, so never sold for Robux; the lights still are")
	local homes,aways,want,seats=0,0,{[0]=0,10,25},{[0]=0,5,10,20,30}
	for n=1,14 do
		local level=n%3
		pr.ground.shop,pr.ground.stands=level,n%5
		local mode=S.nextFixture(pr.season,D.CLUBS)
		if not mode then break end
		local home=select(2,S.fixture(pr.season,mode,D.CLUBS))==true
		t+=46
		local before=pr.coins
		local out=advance(api.match(kid,"","next"))
		local pays=home and want[level]+seats[n%5] or 0
		ok((out.stalls or 0)==pays,"level "..level..(home and " at home" or " away").." pays "..pays..", got "..tostring(out.stalls))
		ok(out.coinsEarned>=10+pays and pr.coins-before>=out.coinsEarned,"and it's in the coins")
		if home then homes+=1 else aways+=1 end
	end
	ok(homes>=2 and aways>=2,"saw home and away games")
	pr.ground.shop,pr.ground.stands=2,4
	t+=46
	ok(advance(api.match(kid,D.CLUBS[#D.CLUBS].name)).stalls==nil,"a friendly pays nothing from the stalls")
	local function shopRow() for _,u in ipairs(api.state(pr).upgrades) do if u.id=="shop" then return u end end end
	ok(shopRow().earns==25 and shopRow().nextEarns==nil,"the ground screen says 25 at the top")
	pr.ground.shop=0
	ok(shopRow().earns==0 and shopRow().nextEarns==10,"and 10 for the first level")
	local looks=pr.looks
	pr.looks={robuxGround={shop=1}} pr.ground.shop=1
	ok(shopRow().earns==0,"a level paid for with Robux before the change earns nothing")
	pr.looks=looks pr.ground.shop=2
	print("PASS burger van and club shop: "..homes.." home games paid, "..aways.." away games didn't")
end

-- 4. THE LOOKS SHOP SERVER (src/LooksServer.lua) with mock products
local Looks=dofile('Looks.lua')
modules.Looks=Looks
L.BY_KEY.frameGold.id=9001
L.BY_KEY.bundleFrames.id=9002
L.BY_KEY.mascotFox.id=9003
L.upgrades.stands[1].id=9101
L.upgrades.stands[2].id=9102
L.upgrades.stands[4].id=9104
script={Parent={FindFirstChild=function() return nil end}} -- no LooksWorld in the mock: nothing is drawn
local LS=dofile('LooksServer.lua')
local rebuilt,notices=0,{}
local tester={Name="Boy",DisplayName="Boy",UserId=4898169271,Parent=true,SetAttribute=kid.SetAttribute,GetAttribute=kid.GetAttribute}
people[tester.UserId]=tester
api.p[tester]=api.load(tester)
LS.start({profiles=api.p,save=api.save,rebuild=function() rebuilt+=1 end,stateChanged=function() end,
	notice=function(_,m) table.insert(notices,m) end,isTester=api.isTester,badgeKey=function() return "key" end,
	upgrades=B.UPGRADES,remotes=new()})
ok(api.isTester(tester) and not api.isTester(kid),"the mock tester is one of Mark's boys")
local products=LS._products()
ok(products[9001] and products[9001].kind=="item" and products[9002].kind=="bundle" and products[9101].kind=="upgrade" and products[9101].level==1,"products from the table")
ok(not products[0] and not products[3747419457],"id 0 isn't a product; coins aren't looks")
-- Mark has made the real products now, so count every id in the table (item, bundle, upgrade level) and check
-- each one is a product and nothing else is
local want=0
for _,x in ipairs(L.items) do if (tonumber(x.id) or 0)~=0 and not x.pass and not x.celebration then want+=1 ok(products[x.id],"product: "..x.key) end end
for _,x in ipairs(L.bundles) do if (tonumber(x.id) or 0)~=0 then want+=1 ok(products[x.id],"product: "..x.key) end end
for id,levels in pairs(L.upgrades) do for level,x in ipairs(levels) do if (tonumber(x.id) or 0)~=0 then want+=1 ok(products[x.id],"product: "..id.." "..level) end end end
local n=0 for _ in pairs(products) do n+=1 end
ok(n==want and n>=6,"only the products with ids: "..n.." of "..want)
-- what must never change
pr.ground={stands=0,lights=0,screen=0,shop=0}
pr.coins,pr.packs,pr.legendPacks=777,4,1
pr.achievements["ground-upgrade"]=nil -- earned in part 3 on the fully built ground: part 5 checks Robux levels never earn it
local function snapshot(p)
	return copy({coins=p.coins,packs=p.packs,legendPacks=p.legendPacks,silverPacks=p.silverPacks,goldPacks=p.goldPacks,
		collection=p.collection,xp=p.xp,stats=p.stats,team=p.team,record=p.record,achievements=p.achievements,fitness=p.fitness,me=p.me})
end
local function same(a,b)
	if type(a)~=type(b) then return false end
	if type(a)~="table" then return a==b end
	for k,x in pairs(a) do if not same(x,b[k]) then return false end end
	for k in pairs(b) do if a[k]==nil then return false end end
	return true
end
local untouched=snapshot(pr)
-- receipts
ok(LS.receipt({PlayerId=31,ProductId=3747419457,PurchaseId="x"})==nil,"not a looks product: StickerServer handles it")
ok(LS.receipt({PlayerId=31,ProductId=9001,PurchaseId="L1"})==GRANTED,"GOLD FRAME granted")
local looks=LS.get(pr)
ok(looks.owned.frameGold and looks.pick.frame=="frameGold" and kid["@CardFrame"]=="gold","owned, in use, frame on the player for the trade table")
ok(table.find(store["player_31"].receipts,"L1") and store["player_31"].looks.owned.frameGold,"saved with the receipt and the look")
ok(LS.receipt({PlayerId=31,ProductId=9001,PurchaseId="L1"})==GRANTED,"asked again: granted")
local count=0 for _,id in ipairs(pr.receipts) do if id=="L1" then count+=1 end end
ok(count==1,"the receipt is kept once")
ok(LS.receipt({PlayerId=31,ProductId=9002,PurchaseId="L2"})==GRANTED,"FRAME COLLECTION granted")
for _,k in ipairs(L.BY_KEY.bundleFrames.items) do ok(looks.owned[k],"bundle gave "..k) end
ok(looks.pick.frame=="frameGold","a bundle doesn't swap what you picked")
storeDown=true
ok(LS.receipt({PlayerId=31,ProductId=9003,PurchaseId="L3"})==NOT_YET,"save failed: not yet")
storeDown=false
pr.canSave=true
looks=LS.get(pr)
ok(not looks.owned.mascotFox and not looks.pick.mascot and not table.find(pr.receipts,"L3"),"save failed: the fox was taken back")
ok(LS.receipt({PlayerId=31,ProductId=9003,PurchaseId="L3"})==GRANTED and LS.get(pr).owned.mascotFox and LS.get(pr).pick.mascot=="mascotFox","retried: the fox is yours")
pr.canSave=false
ok(LS.receipt({PlayerId=31,ProductId=9001,PurchaseId="L4"})==NOT_YET,"saving off: never granted")
pr.canSave=true
ok(LS.receipt({PlayerId=55,ProductId=9001,PurchaseId="L5"})==NOT_YET,"player not here: not yet")
ok(same(untouched,snapshot(pr)),"looks receipts never touch coins, packs, stickers, XP, stats or the team")
print("PASS looks receipts: once per PurchaseId, only after the save works, taken back when it fails")

-- 5. GROUND LEVELS FOR ROBUX: the next level up, and no coin achievements for them
local rebuilt0=rebuilt
ok(LS.receipt({PlayerId=31,ProductId=9101,PurchaseId="U1"})==GRANTED and pr.ground.stands==1 and LS.get(pr).robuxGround.stands==1,"Robux stands level 1")
ok(rebuilt==rebuilt0+1,"ground rebuilt")
ok(same(untouched,snapshot(pr)),"a Robux level doesn't touch coins or anything else")
local prog=A.progress(pr,api.ctx)
ok(prog.upgrades==0 and prog.stands==0,"a Robux level doesn't count for Builder / Sold Out")
ok(not pr.achievements["ground-upgrade"],"no Builder coins for a Robux level")
pr.coins=5000
local coins0=pr.coins
ok(api.upgrade(kid,"stands") and pr.ground.stands==2 and pr.coins>=coins0-B.UPGRADES[1].costs[2],"the next level with coins as before")
ok(pr.achievements["ground-upgrade"] and A.progress(pr,api.ctx).upgrades==1,"the coin level counts")
ok(LS.receipt({PlayerId=31,ProductId=9102,PurchaseId="U2"})==GRANTED and pr.ground.stands==3 and LS.get(pr).robuxGround.stands==2,"a product made for level 2 gives the next level (3), so nobody pays for a level they built with coins")
pr.ground.stands=4
ok(LS.receipt({PlayerId=31,ProductId=9104,PurchaseId="U3"})==GRANTED and pr.ground.stands==4,"already fully built: granted, still 4")
ok(LS.get(pr).robuxGround.stands==2,"nothing granted when it's fully built")
ok(A.progress(pr,api.ctx).stands==0,"Sold Out isn't earned through Robux levels (4 built, 2 of them Robux)")
local saved=api.load(kid)
ok(type(saved.looks)=="table" and saved.looks.robuxGround.stands==2 and saved.ground.stands==4,"Robux levels saved and loaded")
local clean=Looks.clean({owned={frameGold=true,nope=true,bundleFrames=true},pick={frame="mascotFox",mascot="mascotFox"},words={ads=string.rep("x",80),stand="Our Stand"},robuxGround={stands=99,junk=3}},D)
ok(clean.owned.frameGold and not clean.owned.nope and not clean.owned.bundleFrames,"clean: unknown items and bundles dropped")
ok(clean.pick.frame==nil and clean.pick.mascot=="mascotFox","clean: a pick in the wrong slot dropped")
ok(clean.words.ads==nil and clean.words.stand=="Our Stand" and clean.robuxGround.stands==4 and clean.robuxGround.junk==nil,"clean: long words, silly levels and junk")
ok(next(Looks.clean("rubbish",D).owned)==nil,"clean: a bad save is empty")
print("PASS Robux ground levels: next level up, saved, never count for coin achievements")

-- 6. REFUSALS from the screen (LooksAction)
untouched=snapshot(pr)
local function act(who,kind,value) t+=1 return LS.action(who,kind,value) end
prompts={}
local r=act(kid,"buy","frameIce")
ok(r.message:find("already have"),"bundle gave it: already have: "..r.message)
local smokeId=L.BY_KEY.goalSmoke.id
L.BY_KEY.goalSmoke.id=0 -- every item has a real product now: blank one to check id 0 is refused
r=act(kid,"buy","goalSmoke")
L.BY_KEY.goalSmoke.id=smokeId
ok(r.message:find("isn't in the shop yet") and #prompts==0,"id 0: no purchase box: "..r.message)
r=act(kid,"buy","scarfWall")
ok(r.message:find("coming soon") and #prompts==0,"COMING SOON is never sold")
r=act(kid,"buy","kitGold")
ok(r.message:find("isn't in the looks shop") and #prompts==0,"passes are bought in the old SHOP")
r=act(kid,"buy","nonsense")
ok(#prompts==0 and r.message~="","made-up key refused")
r=act(kid,"buy","bundleFrames")
ok(r.message:find("already have everything") and #prompts==0,"bundle you own refused")
for _,k in ipairs({"bootsCherry","bootsCitrus","bootsCobalt","bootsOnyx","bootsOrchid","bootsPearl"}) do LS.get(pr).owned[k]=true end
r=act(kid,"buy","bundleBoots")
ok(r.message:find("cheaper to buy the rest") and #prompts==0,"bundle not worth it any more refused: "..r.message)
-- YOUR TEAM'S BOOTS: black until you've bought a pair and put them on; then the whole team wears them (24 Dec)
do
	local function same(c,want) return c and c[1]==want[1] and c[2]==want[2] and c[3]==want[3] end
	local black=D.BLACK_BOOTS
	for _,slot in ipairs({"home","away","keeper"}) do ok(same(D.strip(D.style(),slot).boots,black),"black to start: "..slot) end
	ok(same(D.MY_KIT.boots,black),"black on the first kit")
	ok(same(D.strip(D.style({boots="bootsNonsense"}),"home").boots,black) and same(D.strip(D.style({boots="goalSmoke"}),"home").boots,black)
		and same(D.strip(D.style({boots={1,2,3}}),"home").boots,black),"made-up boots stay black")
	local before=LS.get(pr).pick.boots
	LS.get(pr).pick.boots="bootsCherry" LS.apply(kid)
	for _,slot in ipairs({"home","away","keeper"}) do ok(same(D.strip(D.style(pr.style),slot).boots,L.BY_KEY.bootsCherry.boots),"the pair he bought: "..slot) end
	LS.get(pr).pick.boots="bootsGlowLime" LS.get(pr).owned.bootsGlowLime=nil LS.apply(kid)
	ok(same(D.strip(pr.style,"home").boots,black),"not his: black")
	LS.get(pr).pick.boots="bootsCherry" LS.apply(kid)
	L.BY_KEY.bootsCherry.soon=true
	ok(same(D.strip(pr.style,"home").boots,black),"shop shut: black")
	L.BY_KEY.bootsCherry.soon=nil
	LS.get(pr).pick.boots=before LS.apply(kid)
	ok(same(D.strip(pr.style,"home").boots,black),"taken off: black again")
end
L.BY_KEY.mascotBear.id=9005
r=act(kid,"buy","mascotBear")
ok(#prompts==1 and prompts[1].id==9005 and prompts[1].who==kid and r.message=="","Roblox's purchase box for a real product")
pr.canSave=false
r=act(kid,"buy","mascotBear")
ok(#prompts==1 and r.message:find("Saving is off"),"saving off: shop closed")
pr.canSave=true
-- upgrades for Robux
pr.ground.lights=0
local lightsId=L.upgrades.lights[1].id
L.upgrades.lights[1].id=0 -- the real levels are made now: blank one to check an unmade level says build with coins
r=act(kid,"upgrade","lights")
L.upgrades.lights[1].id=lightsId
ok(r.message:find("Build it with coins") and #prompts==1,"Robux level not made yet: build with coins")
pr.ground.lights=2
r=act(kid,"upgrade","lights")
ok(r.message:find("fully built"),"maxed: nothing to buy")
r=act(kid,"upgrade","stands")
ok(r.message:find("coins only") and #prompts==1,"the stands earn coins, so no Robux")
pr.ground.lights=0
r=act(kid,"upgrade","lights")
ok(#prompts==2 and prompts[2].id==lightsId,"the purchase box for the next level")
r=act(kid,"upgrade","rubbish")
ok(r.message:find("isn't an upgrade"),"made-up upgrade refused")
-- picking
r=act(kid,"pick","tifo")
ok(r.message:find("first") and not LS.get(pr).pick.tifo,"can't use what you haven't bought")
r=act(kid,"pick","frameIce")
ok(LS.get(pr).pick.frame=="frameIce" and kid["@CardFrame"]=="ice","swap frame")
t+=1
r=act(kid,"pick","frameIce")
ok(LS.get(pr).pick.frame==nil and kid["@CardFrame"]=="","press again: frame off")
r=act(kid,"pick","hairCrew")
ok(r.message:find("can't use"),"COMING SOON can't be used")
-- trying
r=act(kid,"try","tifo")
ok(r.message:find("Trying TIFO") and r.looks.trying=="tifo","TRY: 45 seconds of a tifo")
r=act(kid,"try","flares")
ok(r.message:find("One try at a time"),"one try at a time")
t+=10
r=act(kid,"try","frameRainbow")
ok(r.message:find("card above"),"frames are tried on the shop's card")
-- your own words
r=act(kid,"words",{field="ads",text="Up The Kids"})
ok(r.message:find("Buy YOUR OWN AD BOARDS first"),"words need the item")
local boy=api.p[tester]
local boyBefore=snapshot(boy)
r=act(tester,"buy","adBoards")
ok(r.message:find("On the house") and LS.get(boy).owned.adBoards and #prompts==2,"testers: free, no purchase box")
r=act(tester,"buy","standName")
r=act(tester,"words",{field="ads",text="x"})
ok(r.message:find("3 to 28"),"too short")
t+=61
r=act(tester,"words",{field="ads",text="Hi <script>"})
ok(r.message:find("only"),"odd characters refused")
t+=61
local f0=filterCalls
r=act(tester,"words",{field="ads",text="A rude word"})
ok(filterCalls==f0+1 and r.message:find("can't be used") and LS.get(boy).words.ads==nil,"Roblox's filter hid it: refused")
t+=61
r=act(tester,"words",{field="ads",text="Up The Boys"})
ok(r.message=="Words saved." and LS.get(boy).words.ads=="Up The Boys" and LS._shown[tester].ads=="Up The Boys","filtered words saved")
r=act(tester,"words",{field="stand",text="Mark Lindsay"})
ok(r.message:find("once a minute"),"once a minute")
t+=61
r=act(tester,"words",{field="stand",text="Mark Lindsay"})
ok(LS.get(boy).pick.standName=="standName","a new look goes straight into use")
ok(boy.standLine and boy.standLine:find("The Mark Lindsay Stand is in full voice"),"NAME A STAND in the kick-off commentary: "..tostring(boy.standLine))
ok(same(boyBefore,snapshot(boy)),"a tester's free looks touch nothing else")
ok(same(untouched,snapshot(pr)),"no LooksAction touched coins, packs, stickers, XP, stats or the team")
r=act(kid,"state")
ok(r.looks and r.looks.owned.frameGold and r.looks.featured and L.BY_KEY[r.looks.featured],"state for the screen")
print("PASS LooksAction refusals, picking, TRY, words and testers")

-- PREVIEW PICTURES (branch looks-crests): every item and bundle has its own preview in LooksShop.PREVIEWS,
-- every card frame its round 9 overlay in FRAME_ART, and the tile and FEATURED strip draw it (source checks:
-- LooksShop.lua is a client module and isn't loaded here)
do
	local shop=io.open('LooksShop.lua'):read('*a')
	local function tableIn(name)
		local body=assert(shop:match(name.." = {(.-)\n}"),name.." table")
		local t,n={},0
		for k,id in body:gmatch('\n\t%[?"?([%w%-]+)"?%]? = "rbxassetid://(%d+)"') do t[k]=id n+=1 end
		return t,n
	end
	local previews,np=tableIn("LooksShop.PREVIEWS")
	local seen={}
	for _,list in ipairs({L.items,L.bundles}) do
		for _,x in ipairs(list) do
			ok(previews[x.key],"a preview picture for "..x.key)
			ok(not seen[previews[x.key]],"its own preview: "..x.key) seen[previews[x.key]]=true
		end
	end
	ok(np==#L.items+#L.bundles,"one preview per item: "..np)
	local frames=tableIn("LooksShop.FRAME_ART")
	for _,x in ipairs(L.items) do
		if x.frame then ok(frames[x.frame],"frame overlay for "..x.frame) end
	end
	ok(shop:find("local preview = LooksShop.previewOf(item)",1,true) and shop:find('i.Name = "Preview"',1,true),"tiles draw the preview first")
	ok(shop:find("LooksShop.previewOf(featured)",1,true) and shop:find('"FeaturedPreview"',1,true),"the FEATURED strip shows it")
	ok(shop:find('"LooksTry"',1,true) and shop:find('"LooksBuy"',1,true),"TRY and BUY still there")
	print("PASS previews: "..np.." items and bundles, "..#L.tabs.." tabs, frame overlays")
end

print(string.format("looksshop: %d checks passed", checks))
