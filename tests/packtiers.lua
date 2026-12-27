-- PACK LEVELS (branch pack-tiers) on Data and the real StickerServer with in-memory mocks (same stand-ins as
-- tests/legendpack.lua): the four packs' odds match their draws, promises hold, prices, coins only, saves, randomOk.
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
return {load=loadProfile,save=saveProfile,p=profiles,pack=OpenPackRemote.OnServerInvoke,buy=BuyPackRemote.OnServerInvoke,state=stateFor,team=SetTeamRemote.OnServerInvoke,
 rate=function(p) local sh,xi=Data.parseFormation(p.team.formation),{} for i,k in ipairs(p.team.slots) do xi[i]={player=levelled(p,k,Data.BY_KEY[k].player),role=Data.roleFor(sh,i)} end return strength(xi) end}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end

-- PACK LEVELS (branch pack-tiers): MATCHDAY 150, SILVER 400, GOLD 1000, LEGENDARY 2500, CLASSIC 6000 (21 Dec), all coins only.
-- 1. the table
local T=D.PACK_TIERS
ok(#T==5,"five pack levels")
local want={{"normal",150,"packs","MATCHDAY PACK"},{"silver",400,"silverPacks","SILVER PACK"},{"gold",1000,"goldPacks","GOLD PACK"},{"legend",2500,"legendPacks","LEGENDARY PACK"},{"classic",6000,"classicPacks","CLASSIC PACK"}}
for i,w in ipairs(want) do
	ok(T[i].id==w[1] and T[i].price==w[2] and T[i].save==w[3] and T[i].name==w[4],"tier "..i.." "..w[1])
	ok(D.PACK_TIER[w[1]]==T[i] and D.packTier(w[1])==T[i],"lookup "..w[1])
	if i>1 then ok(T[i].price>T[i-1].price,"dearer than the last") end
end
ok(D.packTier(nil).id=="normal" and D.packTier("rubbish").id=="normal" and D.packTier(5).id=="normal","anything else = MATCHDAY")
ok(T[1].shiny==0.10 and T[2].shiny==0.12 and T[3].shiny==0.15 and T[4].shiny==0.20 and T[5].shiny==0.25,"shiny 10/12/15/20/25%")
ok(T[5].promiseKind=="CLASSIC" and #D.classics==40,"CLASSIC PACK: one of the 40 CLASSICs every pack")
ok(T[2].promise==3 and T[3].promise==4 and T[4].promise==4 and not T[1].promise,"promises")

-- 2. the Legendary Pack (12/22/33/18/15 since 22 Dec, was 5/15/15/30/35; swap 5-star 1 in 3, 4-star 2 in 3)
do
	local rows=D.tierOdds("legend",3)
	local old={LEGEND=0.12,["TEAM OF THE WEEK"]=0.22,["5 STAR PLAYER"]=0.33,["4 STAR PLAYER"]=0.18,["3 STAR PLAYER"]=0.15}
	ok(#rows==5,"legend 5 rows")
	for _,r in ipairs(rows) do ok(math.abs(r.chance-old[r.name])<1e-12,"legend "..r.name) ok(math.abs(r.shiny-r.chance*0.2)<1e-12,"legend shiny") end
	ok(math.abs(rows.top[1].chance-1/3)<1e-12 and rows.top[1].name=="5 STAR PLAYER" and math.abs(rows.top[2].chance-2/3)<1e-12,"legend swap 1/3 2/3")
	local l2=D.legendOdds(3)
	ok(l2.swap==rows.swap and #l2==5,"legendOdds = tierOdds('legend')")
	-- MATCHDAY = packOdds
	local a,b=D.tierOdds("normal",3),D.packOdds()
	ok(#a==#b,"matchday rows")
	for i=1,#a do ok(a[i].name==b[i].name and a[i].chance==b[i].chance and a[i].shiny==b[i].shiny,"matchday "..a[i].name) end
	ok(a[1].name=="LEGEND" and a[1].chance==0.005 and a[2].chance==0.02,"matchday LEGEND 0.5% TOTW 2%")
end

-- 3. every pack level: odds add to 100% and match 200,000 cards drawn; 40,000 whole packs keep the promise
local base={}
for _,e in ipairs(D.ALL) do if not e.edition then base[e.key]=e end end
local function kindOf(e,rows)
	ok(e.edition==nil or e.edition=="LEGEND" or e.edition=="TEAM OF THE WEEK" or e.edition=="CLASSIC","pack card "..e.key)
	if not e.edition then ok(base[e.key]~=nil,"not a pack card "..e.key) end
	-- (27 Dec) MATCHDAY and SILVER: the kinds that go by your team's level, by rating
	if rows and not e.edition then for _,r in ipairs(rows) do if r.lo and e.player.ovr>=r.lo and e.player.ovr<=r.hi then return r.name end end end
	return e.edition or (e.stars.." STAR PLAYER")
end
local N=200000
local summary={}
for _,tier in ipairs(T) do
	for _,week in ipairs({3,7}) do
		local rows=D.tierOdds(tier.id,week)
		local sum=0
		for _,r in ipairs(rows) do sum+=r.chance ok(math.abs(r.plain+r.shiny-r.chance)<1e-12,"plain+shiny") ok(math.abs(r.shiny-r.chance*tier.shiny)<1e-12,"shiny share") end
		ok(math.abs(sum-1)<1e-9,tier.id.." odds add to "..sum)
		local lwant,lgot={},{}
		for _,r in ipairs(rows) do lwant[r.name]=r.chance end
		math.randomseed(100+week+#tier.id)
		for i=1,N do
			local e=D.tierDraw(tier.id,week)
			local k=kindOf(e,rows)
			lgot[k]=(lgot[k] or 0)+1
		end
		for name in pairs(lgot) do ok(lwant[name]~=nil,tier.id.." drew "..name.." but it isn't on the odds screen") end
		local worst=0
		for name,chance in pairs(lwant) do
			local seen=(lgot[name] or 0)/N
			worst=math.max(worst,math.abs(seen-chance))
			ok(math.abs(seen-chance)<0.004,tier.id.." "..name.." drawn "..seen.." but odds say "..chance)
		end
		-- whole packs: the promise holds in every one, and the swap happens as often as the screen says
		local packsN,swaps,best=N/5,0,{}
		local twant={}
		if rows.top then
			local tt=0
			for _,r in ipairs(rows.top) do twant[r.name]=r.chance tt+=r.chance end
			ok(math.abs(tt-1)<1e-9,"swap odds add up")
		end
		for i=1,packsN do
			local cards,swapped=D.tierPack(tier.id,week,5)
			ok(#cards==5,"5 cards")
			local top=0
			for _,e in ipairs(cards) do kindOf(e) top=math.max(top,e.stars) end
			if tier.promise then ok(top>=tier.promise,tier.id.." pack without a "..tier.promise.."-star or better") end
			if tier.promiseKind then
				local has=false
				for _,e in ipairs(cards) do if e.edition==tier.promiseKind then has=true end end
				ok(has,tier.id.." pack without a "..tier.promiseKind)
			else
				for _,e in ipairs(cards) do ok(e.edition~="CLASSIC","CLASSICs only come from the CLASSIC PACK ("..tier.id..")") end
			end
			best[top]=(best[top] or 0)+1
			if swapped then
				ok(tier.promise~=nil,"only promise packs swap")
				swaps+=1
				ok(twant[kindOf(cards[5])]~=nil,"swapped-in card "..cards[5].key)
			end
		end
		if tier.promise then
			ok(math.abs(swaps/packsN-rows.swap)<0.003,tier.id.." swap rate "..swaps/packsN.." but odds say "..rows.swap)
			-- the swapped-in card on its own
			local tg={}
			for i=1,N/4 do local k=kindOf(D.tierTopDraw(tier.id)) ok(twant[k]~=nil,"swap gave "..k) tg[k]=(tg[k] or 0)+1 end
			for name,chance in pairs(twant) do ok(math.abs((tg[name] or 0)/(N/4)-chance)<0.006,tier.id.." swapped "..name) end
		end
		print(string.format("PASS %-6s week %d: %d cards within %.4f of the odds, %d packs, promise %s, swap %.4f (odds %.4f)",
			tier.id,week,N,worst,packsN,tier.promise and (tier.promise.."-star+ in every pack") or "none",swaps/packsN,rows.swap or 0))
	end
end

-- 4. the ladder: each level clearly better per card than the last (worked out from the odds, week 3 and 7)
for _,week in ipairs({3,7}) do
	local last
	for _,tier in ipairs(T) do
		local rows=D.tierOdds(tier.id,week)
		local stars,four,three,one=0,0,0,0
		local function addCard(chance,s) stars+=chance*s if s>=4 then four+=chance end if s>=3 then three+=chance end if s<=1 then one+=chance end end
		for _,r in ipairs(rows) do
			if r.name=="CLASSIC" then for _,e in ipairs(D.classics) do addCard(r.chance/#D.classics,e.stars) end
			elseif r.name=="LEGEND" then for _,e in ipairs(D.editions) do addCard(r.chance/#D.editions,e.stars) end
			elseif r.name=="TEAM OF THE WEEK" then for _,e in ipairs(D.featured(week)) do addCard(r.chance/11,e.stars) end
			elseif r.kind then
				for _,e in ipairs(D.ALL) do if not e.edition and e.player.ovr>=r.lo and e.player.ovr<=r.hi then addCard(r.each,e.stars) end end
			else addCard(r.chance,tonumber(r.name:match("^(%d)"))) end
		end
		if last then
			ok(stars>last.stars+0.25,tier.id.." average stars "..stars.." not clearly above "..last.stars)
			ok(four>last.four+0.08,tier.id.." 4-star+ "..four.." not clearly above "..last.four)
			ok(tier.shiny>last.shiny,"shinier")
		end
		summary[#summary+1]=string.format("  week %d %-6s %4d coins: avg %.2f stars a card, 4-star+ %.1f%%, 3-star+ %.1f%%, 1-star %.1f%%, shiny %d%%, coins a card %d",
			week,tier.id,tier.price,stars,four*100,three*100,one*100,tier.shiny*100,tier.price/5)
		last={stars=stars,four=four,shiny=tier.shiny}
	end
end
for _,line in ipairs(summary) do print(line) end
-- the Legendary stays the special one: most LEGENDs, Team of the Week, 5-stars and shinies
do
	local function chanceOf(id,name) for _,r in ipairs(D.tierOdds(id,3)) do if r.name==name then return r.chance end end return 0 end
	for _,name in ipairs({"LEGEND","TEAM OF THE WEEK","5 STAR PLAYER"}) do
		ok(chanceOf("legend",name)>chanceOf("gold",name) and chanceOf("gold",name)>chanceOf("silver",name),"legendary tops "..name)
	end
	ok(chanceOf("gold","2 STAR PLAYER")==0 and chanceOf("gold","1 STAR PLAYER")==0,"gold no 1-2 star players")
end

-- 5. the server: prices, coins only, randomOk, saves, opening
local p={Name="Kid",DisplayName="Kid",UserId=41}
people[41]=p
api.p[p]=api.load(p)
local pr=api.p[p]
ok(pr.silverPacks==0 and pr.goldPacks==0 and pr.legendPacks==0,"new save: none")
local s=api.state(pr)
ok(s.tiers.normal.price==150 and s.tiers.silver.price==400 and s.tiers.gold.price==1000 and s.tiers.legend.price==2500,"state sends the prices")
ok(s.packPrice==150 and s.legendPrice==2500 and s.silverPacks==0 and s.goldPacks==0,"old state fields kept")
-- blocked where paid random items aren't allowed (randomOk false by default)
pr.coins=10000
for _,id in ipairs({"silver","gold","legend"}) do
	ok(api.buy(p,id)==nil and pr.coins==10000 and pr[D.PACK_TIER[id].save]==0,id.." blocked without randomOk")
end
local n0=pr.packs
ok(api.buy(p)~=nil and pr.coins==9850 and pr.packs==n0+1,"MATCHDAY still sold (never blocked by randomOk, as before)")
pr.randomOk=true
-- not enough coins
pr.coins=399
ok(api.buy(p,"silver")==nil and pr.coins==399 and pr.silverPacks==0,"399: no silver")
pr.coins=999
ok(api.buy(p,"gold")==nil and pr.coins==999 and pr.goldPacks==0,"999: no gold")
ok(api.buy(p,"silver")~=nil and pr.coins==599 and pr.silverPacks==1,"silver 400: 999 -> 599")
-- the client can't send a price: anything extra is ignored, the server's price is used
pr.coins=1000
ok(api.buy(p,"gold",1)~=nil and pr.coins==0 and pr.goldPacks==1,"gold 1000: 1000 -> 0 (sent price ignored)")
pr.coins=2500
ok(api.buy(p,"legend")~=nil and pr.coins==0 and pr.legendPacks==1,"legendary 2500")
pr.coins=5999
ok(api.buy(p,"classic")==nil and pr.coins==5999 and pr.classicPacks==0,"5999: no classic")
pr.coins=6000
ok(api.buy(p,"classic")~=nil and pr.coins==0 and pr.classicPacks==1,"classic 6000")
ok(api.state(pr).tiers.classic.owned==1 and api.state(pr).tiers.classic.price==6000 and api.state(pr).classicPacks==1,"state: classic")
do
	local r=api.pack(p,"classic")
	ok(r and #r.cards==5 and r.tier=="classic" and pr.classicPacks==0,"classic opened")
	local has=false
	for _,c in ipairs(r.cards) do if D.BY_KEY[c.key].edition=="CLASSIC" then has=true ok(pr.collection[c.key],"the CLASSIC is in the collection") end end
	ok(has,"a CLASSIC in the opened pack")
	ok(api.pack(p,"classic")==nil,"no classic left: refused")
end
pr.classicPacks=1 -- one to save and load below
pr.coins=150 n0=pr.packs
ok(api.buy(p,"rubbish")~=nil and pr.coins==0 and pr.packs==n0+1,"rubbish kind = a MATCHDAY PACK at 150")
ok(api.buy(p,{})==nil and api.buy(p,"silver")==nil,"0 coins: nothing")
-- testers get every pack level free (Mark 19 Dec 21:20)
pr.tester=true pr.coins=0
ok(api.buy(p,"silver")~=nil and pr.coins==0 and pr.silverPacks==2,"tester: silver free")
ok(api.buy(p,"gold")~=nil and pr.coins==0 and pr.goldPacks==2,"tester: gold free")
ok(api.buy(p,"legend")~=nil and pr.coins==0,"tester: legendary free")
ok(api.buy(p)~=nil and pr.coins==0,"tester: matchday free")
pr.goldPacks=1 pr.legendPacks=1
pr.tester=nil
local st=api.state(pr)
ok(st.tiers.silver.owned==2 and st.tiers.gold.owned==1 and st.tiers.legend.owned==1 and st.silverPacks==2 and st.goldPacks==1,"state counts")
-- saved and loaded
ok(api.save(p,pr)~=false,"saved")
local again=api.load(p)
ok(again.silverPacks==2 and again.goldPacks==1 and again.legendPacks==1 and again.classicPacks==1 and again.packs==pr.packs,"counts come back after loading")
api.p[p]=again pr=again
store["player_41"].silverPacks=nil store["player_41"].goldPacks=nil
local old=api.load(p)
ok(old.silverPacks==0 and old.goldPacks==0 and old.legendPacks==1,"old save without them: 0")
store["player_41"].silverPacks=-2 store["player_41"].goldPacks="lots"
old=api.load(p)
ok(old.silverPacks==0 and old.goldPacks==0,"bad save: 0")
store["player_41"].classicPacks="lots"
ok(api.load(p).classicPacks==0,"bad save: 0 classic")
-- opening: each level only uses its own count; opening needs no randomOk
pr.randomOk=false
local counts=function() return pr.packs,pr.silverPacks,pr.goldPacks,pr.legendPacks end
local a1,a2,a3,a4=counts()
local r=api.pack(p,"silver")
ok(r and #r.cards==5 and r.tier=="silver" and not r.legend,"silver opened (without randomOk: allowed, already bought)")
local b1,b2,b3,b4=counts()
ok(b1==a1 and b2==a2-1 and b3==a3 and b4==a4,"only the silver count went down")
r=api.pack(p,"gold")
ok(r and r.tier=="gold" and pr.goldPacks==0 and pr.silverPacks==a2-1,"gold opened")
ok(api.pack(p,"gold")==nil,"no gold left: refused")
r=api.pack(p,"legend")
ok(r and r.tier=="legend" and r.legend==true and pr.legendPacks==0,"legendary opened")
pr.packs=1
r=api.pack(p)
ok(r and r.tier=="normal" and not r.legend and pr.packs==0,"matchday opened")
-- many packs through the server: promise, no gold/academy/ME cards, shiny rate
for _,id in ipairs({"silver","gold"}) do
	local tier=D.PACK_TIER[id]
	local shiny,cards=0,0
	for i=1,8000 do
		pr[tier.save]=1
		local res=api.pack(p,id)
		ok(res and #res.cards==5 and res.tier==id,id.." pack "..i)
		local top=0
		for _,c in ipairs(res.cards) do
			local e=D.BY_KEY[c.key]
			ok(e and not e.gold and not e.youth and not D.isMe(c.key),"pack card "..c.key)
			ok(pr.collection[c.key] and pr.collection[c.key].count>=1,"in the album")
			top=math.max(top,e.stars)
			cards+=1
			if c.shiny then shiny+=1 end
		end
		ok(top>=tier.promise,id.." promise through the server")
	end
	ok(math.abs(shiny/cards-tier.shiny)<0.008,id.." shiny "..shiny/cards)
	print(string.format("PASS server %s: 8000 packs, every one %d-star+, shiny %.3f (odds %.2f)",id,tier.promise,shiny/cards,tier.shiny))
end
-- VALUE FOR COINS (22 Dec): what 1000 coins buy, drawn for real. A dearer pack must be worth saving for.
do
	local last=0
	local fives={}
	for _,tier in ipairs(D.PACK_TIERS) do
		local top,five,n=0,0,30000
		for i=1,n do
			local cards
			cards=D.tierPack(tier.id,3,5,90) -- (a good team: when the cheap packs are at their best)
			for _,e in ipairs(cards) do
				if e.edition=="LEGEND" or e.edition=="CLASSIC" then top+=1 end
				if e.stars>=5 then five+=1 end
			end
		end
		top,five=top/n*1000/tier.price,five/n*1000/tier.price
		fives[tier.id]=five
		ok(top>last*0.95,tier.id.." LEGENDs/CLASSICs for 1000 coins "..top.." after "..last)
		last=top
		print(string.format("PASS value %s: 1000 coins = %.2f LEGENDs or CLASSICs, %.2f 5-stars or better",tier.id,top,five))
	end
	for _,id in ipairs({"silver","gold","legend"}) do ok(fives[id]>fives.normal,id.." beats MATCHDAY for 5-stars") end
end
-- selling every single card of a pack never pays for the pack (as if they were all spares)
for _,tier in ipairs(D.PACK_TIERS) do
	local got,sell=0,nil
	for i=1,1500 do
		pr[tier.save]=1
		local res=api.pack(p,tier.id~="normal" and tier.id or nil)
		sell=res.state.sellPrices
		for _,c in ipairs(res.cards) do got+=sell[D.BY_KEY[c.key].stars]*(c.shiny and 2 or 1) end
	end
	got/=1500
	ok(got<tier.price*0.6,tier.id.." resale "..got)
	print(string.format("PASS resale %s: %.0f coins of a %d pack",tier.id,got,tier.price))
end
-- WHO GETS INTO YOUR TEAM (22 Dec): what the pack says is true, and PUT HIM IN is a team the server takes
do
	local kid={Name="Fits",DisplayName="Fits",UserId=77} people[77]=kid
	local prof=api.load(kid) api.p[kid]=prof
	local offered,none,most=0,0,0
	for i=1,400 do
		prof.packs=1
		local old=api.rate(prof)
		local r=api.pack(kid)
		if r.fits then
			offered+=1 most=math.max(most,#r.fits.ins)
			local inPack,used={},{} for _,c in ipairs(r.cards) do inPack[c.key]=true end
			for n,x in ipairs(r.fits.ins) do
				ok(inPack[x.key] and table.find(r.fits.slots,x.key) and not table.find(prof.team.slots,x.key),"from this pack, and not in already")
				ok(table.find(prof.team.slots,x.out) and not table.find(r.fits.slots,x.out) and not used[x.out],"takes a man's place") used[x.out]=true
				ok(x.gain>=1 and (n==1 or x.gain<=r.fits.ins[n-1].gain),"best first")
			end
			ok(math.abs(r.fits.before-old)<0.06,"rating now "..r.fits.before.." "..old)
			ok(#r.fits.slots==11 and (not prof.me or not prof.me.always or not table.find(prof.team.slots,prof.meKey) or table.find(r.fits.slots,prof.meKey)),"you stay in")
			if i%2==0 or i<20 then
				ok(api.team(kid,r.fits.formation,r.fits.slots)~=nil,"the server takes the new team")
				ok(math.abs(api.rate(prof)-r.fits.after)<0.06 and r.fits.after>=r.fits.before,"and it's as good as it said")
			end
		else none+=1 end
	end
	ok(offered>20 and none>100,"offered "..offered.." of 400, nobody in "..none)
	print("PASS who gets into your team: offered after "..offered.." of 400 packs, up to "..most.." at once, ratings as promised")
end
-- YOUR TEAM'S LEVEL (27 Dec): at every level the odds add up, match the draws, nobody is impossible, and SILVER beats MATCHDAY
do
	local cardsOf={} for _,e in ipairs(D.ALL) do if not e.edition then cardsOf[#cardsOf+1]=e end end
	local lastMid=0
	for _,level in ipairs({1,50,60,66,70,74,76,78,79,81,85,99}) do
		local avg={}
		for _,id in ipairs({"normal","silver"}) do
			local rows=D.tierOdds(id,3,level)
			local sum,got,want,total,seen=0,{},{},0,{}
			for _,r in ipairs(rows) do sum+=r.chance want[r.name]=r.chance ok(r.count>0,id.." nobody in "..r.name) ok(math.abs(r.each*r.count-r.chance)<1e-12,"each") end
			ok(math.abs(sum-1)<1e-9,id.." at "..level.." adds to "..sum)
			ok(rows.level==level,"says your level")
			if id=="normal" then
				for _,e in ipairs(cardsOf) do
					local n=0
					for _,r in ipairs(rows) do if r.lo and e.player.ovr>=r.lo and e.player.ovr<=r.hi or r.name==e.stars.." STAR PLAYER" then n+=1 end end
					ok(n==1,"every sticker is in exactly one kind at "..level..": "..e.key)
				end
			end
			math.randomseed(level*7+#id)
			local swaps=0
			for i=1,8000 do
				local cards,swapped=D.tierPack(id,3,5,level)
				if swapped then swaps+=1 end
				for n,e in ipairs(cards) do
					total+=e.player.ovr
					if not (swapped and n==5) then local k=kindOf(e,rows) got[k]=(got[k] or 0)+1 seen[1]=(seen[1] or 0)+1 end
				end
			end
			if rows.swap then ok(math.abs(swaps/8000-rows.swap)<0.02,id.." at "..level.." swap "..(swaps/8000).." but odds say "..rows.swap) end
			if (rows.swap or 0)<0.001 then
				for k,n in pairs(got) do ok(want[k] and math.abs(n/seen[1]-want[k])<0.015,id.." at "..level..": "..k.." "..n/seen[1]) end
			end
			avg[id]=total/40000
		end
		ok(avg.silver>avg.normal+1,"SILVER is better at "..level..": "..avg.silver.." v "..avg.normal)
		ok(avg.normal>=lastMid-0.1,"MATCHDAY gets better as you do") lastMid=avg.normal
	end
	-- selling every card never pays for the pack, however good your team (each pack at its level's best)
	local sells=api.state(pr).sellPrices
	for _,id in ipairs({"normal","silver"}) do
		local tier,got=D.PACK_TIER[id],0
		for i=1,8000 do for _,e in ipairs(D.tierPack(id,3,5,99)) do got+=sells[e.stars]*(1+tier.shiny) end end
		got/=8000
		ok(got<tier.price*0.7,id.." resale for the best team "..got)
		print(string.format("PASS resale %s for a top team: %.0f coins of a %d pack",id,got,tier.price))
	end
	local a,b=D.tierOdds("gold",3,60),D.tierOdds("gold",3,90)
	for i=1,#a do ok(a[i].name==b[i].name and a[i].chance==b[i].chance,"GOLD is the same for everyone") end
	ok(D.tierOdds("normal",3,"x").level==74 and D.tierOdds("normal",3,0/0)~=nil,"rubbish level: a new team's")
	-- the server's number: your saved eleven, sent to the screen
	local kid={Name="Level",DisplayName="Level",UserId=78} people[78]=kid
	local prof=api.load(kid) api.p[kid]=prof
	local n=0 for _,k in ipairs(prof.team.slots) do n+=D.BY_KEY[k].player.ovr end
	ok(api.state(prof).packLevel==math.floor(n/11+0.5),"packLevel = the average of your eleven")
	local rows=D.tierOdds("normal",3,api.state(prof).packLevel)
	local near,cards=0,0
	for i=1,3000 do prof.packs=1 for _,c in ipairs(api.pack(kid).cards) do cards+=1 local e=D.BY_KEY[c.key]
		if not e.edition and kindOf(e,rows)==rows[5].name then near+=1 end end end
	ok(rows[5].kind=="NEAR" and math.abs(near/cards-rows[5].chance)<0.02,"the server draws with the odds it shows: "..near/cards)
	print(string.format("PASS packs by your team's level: a new club is %d, %s %.0f%% of cards",api.state(prof).packLevel,rows[5].name,near/cards*100))
end
print(string.format("PASS pack levels: %d checks",checks))
