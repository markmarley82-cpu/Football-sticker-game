-- FACE-TO-FACE TRADING (job 4c): TradeRules (like for like, three-for-one one step up, coin top-ups),
-- TradeServer with an in-memory ctx (requests, spam limit, block, setting, escrow, CONFIRM lock,
-- the swap, leaving mid-trade, crash and rejoin, ownership re-checks, timeouts), and the MARKET's
-- TRADE & SELL board refusing unlike swaps on the real StickerServer (same stand-ins as tests/market.lua).
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(4242)
local t=0
os.clock=function()return t end
local T=1797206400
os.time=function()return T end
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function has(s,word) return type(s)=="string" and s:find(word,1,true)~=nil end

local D=dofile('FootballData.lua')
local Rules=dofile('TradeRules.lua')

------------------------------------------------------------
-- RULES
------------------------------------------------------------
for s=1,5 do ok(Rules.PRICES[s]==D.MARKET_PRICES[s],"top-up price for "..s.."-star = market BUY price") end
ok(Rules.PRICES[6]==D.PACK_TIER.classic.price,"a LEGEND or CLASSIC = a CLASSIC PACK's price")
ok(Rules.tierOf(D.editions[1])==6,"LEGEND is the top tier")
ok(Rules.tierOf(D.weekly[1])==5,"TEAM OF THE WEEK counts as 5-star")
local firstGold
for _,g in pairs(D.gold) do firstGold=g break end
ok(Rules.tierOf(firstGold)==nil and Rules.tierOf(D.academy[1])==nil and Rules.tierOf(D.STARTERS[1])==nil,"gold, academy, starters never traded")
ok(Rules.tierOf(D.meEntry({id=31}))==nil and Rules.tierOf(nil)==nil,"your own card and rubbish never traded")
-- normal stickers by stars
local byStars={}
for _,e in ipairs(D.ALL) do
	if D.marketOk(e.key) then
		byStars[e.stars]=byStars[e.stars] or {}
		table.insert(byStars[e.stars],e.key)
		ok(Rules.tierOf(e)==e.stars,"a normal sticker's tier is its stars")
	end
end
for s=1,5 do ok(byStars[s] and #byStars[s]>=12,"enough "..s.."-star stickers for the tests") end
local function side(tiers,coins) return {tiers=tiers,coins=coins or 0} end
local r=Rules.check(side{4},side{4})
ok(r.ok and r.message==nil,"4-star for 4-star is fair")
r=Rules.check(side{6},side{6})
ok(r.ok,"LEGEND for LEGEND")
r=Rules.check(side{4},side{5})
ok(not r.ok and has(r.message,"NOT A FAIR SWAP"),"4-star for 5-star: NOT A FAIR SWAP ("..tostring(r.message)..")")
ok(has(r.message,"ADD 2 MORE 4-STARS") and r.needMine==2400,"short two 4-stars, or 2400 coins: "..r.message)
r=Rules.check(side{4,4,4},side{5})
ok(r.ok,"three 4-stars for a 5-star")
r=Rules.check(side{5},side{4,4,4})
ok(r.ok,"a 5-star for three 4-stars (other way round)")
r=Rules.check(side{4,4},side{5})
ok(not r.ok and has(r.message,"ADD 1 MORE 4-STAR") and r.needMine==1200,"two 4-stars: ADD 1 MORE 4-STAR or 1200 coins: "..tostring(r.message))
ok(has(r.message,"OR ADD 1200 COINS"),"the coins way shown: "..r.message)
ok(Rules.check(side({4,4},1200),side{5}).ok,"two 4-stars + 1200 coins for a 5-star (Mark's example)")
ok(not Rules.check(side({4,4},1000),side{5}).ok,"not enough coins")
ok(not Rules.check(side({4,4},1300),side{5}).ok,"overpaying refused too: the game fills in the exact amount")
ok(has(Rules.check(side({4,4},1300),side{5}).message,"COINS DON'T MATCH"),"says the coins don't match")
ok(not Rules.check(side({},6000),side{5}).ok,"coins only: each side needs a card")
ok(not Rules.check(side{},side{}).ok,"an empty table isn't a trade")
ok(Rules.check(side{},side{}).message=="PUT A CARD ON THE TABLE","empty: put a card on")
r=Rules.check(side{3,3,3,3,3,3,3,3,3},side{5})
ok(not r.ok,"one step up only: nine 3-stars are no 5-star")
r=Rules.check(side{3,3,3},side{4})
ok(r.ok,"three 3-stars for a 4-star")
ok(Rules.check(side{5,5,5},side{6}).ok,"three 5-stars for a LEGEND")
ok(not Rules.check(side{5},side{6}).ok,"one 5-star is no LEGEND")
ok(Rules.check(side{1},side{6,1}).needMine==6000,"a LEGEND in coins: 6000")
ok(Rules.check(side{5},side{6}).needMine==4000 and Rules.check(side{5,5},side{6}).needMine==2000,"each 5-star takes a third off")
ok(Rules.check(side({5},4000),side{6}).ok,"a 5-star + 4000 coins for a LEGEND")
r=Rules.check(side{1},side{2})
ok(not r.ok and r.needMine==150 and has(r.message,"ADD 2 MORE 1-STARS"),"a 1-star for a 2-star needs 2 more 1-stars or 150: "..tostring(r.message))
r=Rules.check(side{1},side{1,1})
ok(not r.ok and r.needMine==75,"a spare 1-star on their side: 75 coins or a 1-star")
r=Rules.check(side{5,1},side{4,4,4})
ok(r.message==nil and has(r.theirMessage,"THEY NEED TO") and r.needTheirs==75,"them short a 1-star: their message")
ok(Rules.check(side{5,1},side({4,4,4},75)).ok,"their 75 coins make it fair")
r=Rules.check(side{5},side{})
ok(not r.ok and r.theirMessage=="WAITING FOR THEM TO PUT A CARD ON","waiting for them")
ok(Rules.likeForLike(D.BY_KEY[byStars[4][1]],D.BY_KEY[byStars[4][2]]),"board: 4-star for 4-star")
ok(not Rules.likeForLike(D.BY_KEY[byStars[4][1]],D.BY_KEY[byStars[3][1]]),"board: 4-star for 3-star refused")
ok(not Rules.likeForLike(D.editions[1],D.BY_KEY[byStars[5][1]]),"board: LEGEND for 5-star refused")
ok(not Rules.likeForLike(nil,nil),"board: rubbish refused")
-- 3000 random tables: both points of view agree, and the coins the game asks for always make it fair
local fuzzFair=0
for _=1,3000 do
	local a,b={},{}
	for _=1,math.random(0,5) do table.insert(a,math.random(1,6)) end
	for _=1,math.random(0,5) do table.insert(b,math.random(1,6)) end
	local x=Rules.check(side(a),side(b))
	local y=Rules.check(side(b),side(a))
	ok(x.ok==y.ok and x.needMine==y.needTheirs and x.needTheirs==y.needMine,"both sides see the same table")
	ok(x.needMine>=0 and x.needTheirs>=0,"never negative coins")
	if #a>0 and #b>0 then
		local z=Rules.check(side(a,x.needMine),side(b,x.needTheirs))
		ok(z.ok,"the exact top-ups make it fair")
		if x.ok then fuzzFair+=1 ok(x.needMine==0 and x.needTheirs==0,"fair = no coins needed") end
	else
		ok(not x.ok,"no card on one side = never fair")
	end
end

------------------------------------------------------------
-- TRADESERVER with an in-memory ctx
------------------------------------------------------------
local vmt={}
local function vec(x,z) return setmetatable({X=x,Y=0,Z=z},vmt) end
vmt.__sub=function(a,b) return vec(a.X-b.X,a.Z-b.Z) end
vmt.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Z*a.Z) end end
task={wait=function(n) t+=(n or 0.03) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end

local people,profiles,events,saved,decisions,where={},{},{},{},{},{}
local saveOk,decisionOk,decisionCalls=true,true,0
local function person(id,name) local p={UserId=id,Name=name,DisplayName=name,Parent=true} people[id]=p events[id]={} return p end
local A,B,C,E=person(1,"Ally"),person(2,"Ben"),person(3,"Cal"),person(4,"Eve")
local Players={GetPlayerByUserId=function(_,id) return people[id] end}
local event={FireClient=function(_,pl,info) table.insert(events[pl.UserId],info) end}
local nonce=0
local ctx
local Trade
local function newCtx()
	return {Data=D,Rules=Rules,Players=Players,profiles=profiles,event=event,noLoops=true,saving=true,
		newId=function() nonce+=1 return "f2f_"..nonce end,
		position=function(pl) return where[pl] end,
		save=function(pl,p)
			if not saveOk then return false end
			saved[pl.UserId]={collection=copy(p.collection),coins=p.coins,f2f=copy(p.f2f)}
			p.dirty=false
			return true
		end,
		decision=function(id,proposed)
			decisionCalls+=1
			if not decisionOk then return false,"store down" end
			decisions[id]=decisions[id] or proposed
			return true,decisions[id]
		end,
		swapBlocked=function(q) return q.paid and not q.tradeOk end,SWAP_BLOCKED="blocked here",
		checkGold=function() return {} end,
		notice=function(pl,msg) table.insert(events[pl.UserId],{kind="notice",text=msg}) end,
		pushState=function() end,
	}
end
local function boot()
	Trade=dofile('TradeServer.lua')
	ctx=newCtx()
	Trade.start(ctx)
end
boot()
local function profile(pl,coins)
	local p={collection={},coins=coins or 0,canSave=true}
	profiles[pl]=p
	Trade.joined(pl,p)
	return p
end
local function act(pl,what,value) t+=1 return Trade.act(pl,what,value) end
local function last(pl,kind)
	local list=events[pl.UserId]
	for i=#list,1,-1 do if list[i].kind==kind then return list[i] end end
	return nil
end
local function cards(p,key) local rec=p.collection[key] return rec and rec.count or 0 end
-- every card and coin between the players, to prove nothing is made or lost
local function totals()
	local keys,coins={},0
	for _,p in pairs(profiles) do
		coins+=p.coins
		for k,rec in pairs(p.collection) do keys[k]=(keys[k] or 0)+rec.count end
		local h=p.f2f and p.f2f.held
		if h then
			coins+=h.give.coins
			for k,n in pairs(h.give.cards) do keys[k]=(keys[k] or 0)+n end
		end
	end
	return keys,coins
end
local function same(a,b) for k,n in pairs(a) do if (b[k] or 0)~=n then return false end end for k,n in pairs(b) do if (a[k] or 0)~=n then return false end end return true end

local k4,k4b,k5,k3=byStars[4][1],byStars[4][2],byStars[5][1],byStars[3][1]
local pa=profile(A,5000)
local pb=profile(B,1000)
local pc=profile(C,100)
local pe=profile(E,100)
pa.collection[k4]={count=3,shiny=0}
pa.collection[k4b]={count=2,shiny=1}
pa.collection[k3]={count=1,shiny=0}
pb.collection[k5]={count=2,shiny=0}
pc.collection[k3]={count=4,shiny=0}
where[A],where[B],where[C],where[E]=vec(0,0),vec(50,0),vec(0,5),vec(300,0)
ok(pa.f2f and #pa.f2f.log==0 and pa.f2f.off==false,"a new player gets an empty trading record")

-- what can go on the table
ok(Trade.givable(A,pa,k4)==2,"3 plain copies: 2 can go (you keep one)")
ok(Trade.givable(A,pa,k4b)==1,"2 copies, 1 shiny: 1 plain spare")
ok(Trade.givable(A,pa,k3)==0,"your only copy never goes")
ok(Trade.givable(A,pa,"ME|1")==0 and Trade.givable(A,pa,D.STARTERS[1].key)==0,"ME and starters never")
ctx.listed=function(pl) return pl==A and k4 or nil end
ok(Trade.givable(A,pa,k4)==1,"the spare listed on the MARKET board is kept")
ctx.listed=nil

-- requests: range, spam limit, answer
local res=act(A,"request",2)
ok(has(res.message,"Walk closer"),"too far away to ask: "..tostring(res.message))
where[B]=vec(5,0)
res=act(A,"request",2)
ok(has(res.message,"request sent"),"request sent: "..tostring(res.message))
local q=last(B,"request")
ok(q and q.from.id==1 and q.from.name=="Ally","Ben gets the request with ACCEPT / DECLINE / BLOCK")
res=act(A,"request",3)
ok(has(res.message,"Wait"),"one request every 10 s: "..tostring(res.message))
res=act(B,"answer",{id=99,yes=true})
ok(has(res.message,"gone"),"answering the wrong request does nothing")
res=act(B,"answer",{id=1,yes=true})
ok(res.view and Trade._trades[A] and Trade._trades[A]==Trade._trades[B],"accepted: the trade is open")
ok(last(A,"open") and last(B,"open"),"both windows open")
res=act(C,"request",1)
ok(has(res.message,"already trading"),"can't ask someone who's trading")

-- albums: your own and your partner's only
res=act(A,"album",2)
ok(res.album and #res.album==1 and res.album[1].key==k5 and res.album[1].spare==1,"Ally can look through Ben's album")
ok(act(A,"album",3).album==nil,"but not Cal's (not trading with him)")
ok(#act(A,"album",1).album==3,"her own")

-- the table
local before,beforeCoins=totals()
res=act(A,"put",{key=k4,n=3})
ok(has(res.message,"spare"),"can't put her last copy on")
res=act(A,"put",{key=k3,n=1})
ok(has(res.message,"spare"),"can't put an only copy on")
res=act(A,"put",{key=D.editions[1].key,n=1})
ok(has(res.message,"spare"),"can't put on a card she hasn't got")
res=act(A,"put",{key=k4,n=1.5})
ok(has(res.message,"can't go"),"whole numbers only")
res=act(A,"put",{key=k4,n=2})
ok(res.view and #res.view.mine.cards==1 and res.view.mine.cards[1].n==2,"two 4-stars on the table")
res=act(B,"put",{key=k5,n=1})
ok(res.view and not res.view.fair,"two 4-stars for a 5-star: not fair yet")
local av=Trade.view(Trade._trades[A],A)
ok(has(av.message,"ADD 1 MORE 4-STAR") and av.needCoins==1200,"Ally is told ADD 1 MORE 4-STAR or 1200 coins: "..tostring(av.message))
res=act(A,"ready",true)
ok(has(res.message,"NOT A FAIR SWAP") and not Trade._trades[A].sides[A].ready,"READY refused while it's not fair")
res=act(B,"coins",true)
ok(has(res.message,"No coins needed"),"Ben doesn't need a top-up")
res=act(A,"coins",true)
ok(res.view and res.view.mine.coins==1200 and res.view.fair,"USE COINS: the game fills in exactly 1200")
ok(pa.coins==5000,"coins aren't taken until both are READY")
res=act(A,"ready",true)
ok(Trade._trades[A].sides[A].ready and not Trade._trades[A].held,"Ally READY")
-- a change clears both READYs
res=act(B,"ready",true)
ok(Trade._trades[A].held,"both READY: HELD")
ok(cards(pa,k4)==1 and pa.coins==3800 and cards(pb,k5)==1,"escrow: cards and coins taken off both")
ok(pa.f2f.held and pa.f2f.held.give.cards[k4]==2 and pa.f2f.held.give.coins==1200 and pa.f2f.held.take.cards[k5]==1,"Ally's held lot")
ok(saved[1].f2f.held and saved[2].f2f.held and saved[1].f2f.held.id==saved[2].f2f.held.id,"escrow saved for both straight away")
ok(saved[1].collection[k4].count==1 and saved[1].coins==3800,"the save has the cards out")
local k2,k2c=totals()
ok(same(before,k2) and beforeCoins==k2c,"nothing made or lost by the escrow")
ok(last(A,"table").view.held and last(B,"table").view.held,"both see HELD")
res=act(A,"confirm")
ok(has(res.message,"unlocks"),"CONFIRM locked for 3 s: "..tostring(res.message))
-- a change while held: everything goes back, READYs cleared
res=act(B,"put",{key=k5,n=0})
ok(not Trade._trades[A].held and cards(pa,k4)==3 and pa.coins==5000 and cards(pb,k5)==2,"a change while HELD gives everything back")
ok(not Trade._trades[A].sides[A].ready and not Trade._trades[A].sides[B].ready,"both READY cleared")
ok(Trade._trades[A].sides[A].coins==0 and not Trade._trades[A].sides[A].useCoins,"the top-up is off again")
ok(pa.f2f.held==nil and pb.f2f.held==nil,"nothing held")
-- again, through to the swap
act(B,"put",{key=k5,n=1})
act(A,"coins",true)
act(A,"ready",true)
act(B,"ready",true)
ok(Trade._trades[A].held,"HELD again")
t+=3
act(A,"confirm")
ok(Trade._trades[A] and Trade._trades[A].sides[A].confirm,"Ally CONFIRMED, waiting for Ben")
res=act(B,"confirm")
ok(Trade._trades[A]==nil and Trade._trades[B]==nil,"both CONFIRMED: the trade is done")
ok(cards(pa,k5)==1 and cards(pa,k4)==1 and pa.coins==3800,"Ally got the 5-star, gave two 4-stars and 1200 coins")
ok(cards(pb,k5)==1 and cards(pb,k4)==2 and pb.coins==2200,"Ben got two 4-stars and 1200 coins")
ok(pa.f2f.held==nil and pb.f2f.held==nil and saved[1].f2f.held==nil and saved[2].f2f.held==nil,"nothing held, saved")
ok(saved[1].collection[k5].count==1 and saved[2].coins==2200,"the swap is saved")
local after,afterCoins=totals()
ok(same(before,after) and beforeCoins==afterCoins,"nothing made or lost by the swap")
local done=last(A,"closed")
ok(done and done.done and done.got.cards[k5]==1 and done.gave.cards[k4]==2 and done.gave.coins==1200,"Ally told YOU GOT / YOU GAVE")
ok(#pa.f2f.log==1 and pa.f2f.log[1].with=="Ben" and pa.f2f.log[1].got.cards[k5]==1 and pa.f2f.log[1].gave.coins==1200,"TRADE HISTORY for Ally")
ok(#pb.f2f.log==1 and pb.f2f.log[1].with=="Ally" and pb.f2f.log[1].got.coins==1200,"TRADE HISTORY for Ben")
res=act(A,"history")
ok(#res.log==1,"history action")
ok(decisions["f2f_"..nonce]=="commit","one decision written: commit")

-- a new trade between them (wait out the 10 s)
local function start(x,y)
	t+=11
	local r1=act(x,"request",y.UserId)
	ok(has(r1.message,"sent"),"request: "..tostring(r1.message))
	local r2=act(y,"answer",{id=x.UserId,yes=true})
	ok(r2.view~=nil,"accepted")
	return Trade._trades[x]
end
-- like for like, then LEAVING while held
pa.collection[k4]={count=3,shiny=0}
pb.collection[k4b]={count=3,shiny=0}
before,beforeCoins=totals()
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
ok(Trade._trades[A].held and cards(pa,k4)==2 and cards(pb,k4b)==2,"4-star for 4-star: HELD")
Trade.leaving(B,pb)
ok(Trade._trades[A]==nil and cards(pa,k4)==3 and cards(pb,k4b)==3,"Ben left mid-trade: both got their cards back")
ok(pa.f2f.held==nil and pb.f2f.held==nil,"nothing held after leaving")
ok(has(last(A,"closed").reason,"left"),"Ally told he left")
after,afterCoins=totals()
ok(same(before,after) and beforeCoins==afterCoins,"nothing lost when someone leaves")

-- CRASH while held: the saves have the held lots; rejoining gives them back
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
local heldId=pa.f2f.held.id
ok(saved[1].f2f.held.id==heldId and saved[2].f2f.held.id==heldId,"held lots saved")
local function crash()
	for pl in pairs(profiles) do profiles[pl]=nil end
	boot()
	local back={}
	for _,pl in ipairs({A,B,C,E}) do
		local s=saved[pl.UserId] or {collection={},coins=100}
		local p={collection=copy(s.collection),coins=s.coins,f2f=copy(s.f2f),canSave=true}
		profiles[pl]=p
		back[pl]=p
	end
	for _,pl in ipairs({A,B,C,E}) do Trade.joined(pl,back[pl]) end
	return back[A],back[B],back[C],back[E]
end
saved[3]={collection=copy(pc.collection),coins=pc.coins} saved[4]={collection=copy(pe.collection),coins=pe.coins}
pa,pb,pc,pe=crash()
ok(cards(pa,k4)==3 and cards(pb,k4b)==3,"crash mid-trade: held cards back on join")
ok(pa.f2f.held==nil and pb.f2f.held==nil and saved[1].f2f.held==nil,"held cleared and saved")
ok(decisions[heldId]=="cancel","the unfinished trade closed as cancelled")
ok(has(last(A,"notice").text,"didn't finish"),"told on join")
-- CRASH after the decision was COMMIT but before the saves: rejoining hands the swap over
before,beforeCoins=totals()
local a4,a4b,b4,b4b=cards(pa,k4),cards(pa,k4b),cards(pb,k4),cards(pb,k4b)
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
decisions[pa.f2f.held.id]="commit"
pa,pb,pc,pe=crash()
ok(cards(pa,k4)==a4-1 and cards(pa,k4b)==a4b+1 and cards(pb,k4b)==b4b-1 and cards(pb,k4)==b4+1,"crash after the decision: the swap is handed over on join")
ok(#pa.f2f.log>=1 and pa.f2f.log[1].got.cards[k4b]==1,"and it's in the history")
after,afterCoins=totals()
ok(same(before,after) and beforeCoins==afterCoins,"nothing made or lost across the crash")
-- the decision store down on join: held stays held (and saved) until it can be asked
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
decisionOk=false
pa,pb,pc,pe=crash()
ok(pa.f2f.held~=nil and cards(pa,k4)==a4-2,"store down: still held, not guessed")
decisionOk=true
ok(Trade.settle(A,pa) and Trade.settle(B,pb),"asked again later")
ok(cards(pa,k4)==a4-1 and cards(pb,k4b)==b4b-1 and pa.f2f.held==nil and pb.f2f.held==nil,"then given back")
pa.collection[k4]={count=2,shiny=0}
pb.collection[k4b]={count=2,shiny=0}
local a4bNow,b4Now=cards(pa,k4b),cards(pb,k4)

-- ownership re-check at READY: a card that's gone (sold) stops the escrow
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
pa.collection[k4].count=1 -- sold in the meantime
act(A,"ready",true)
act(B,"ready",true)
ok(not Trade._trades[A].held and cards(pa,k4)==1 and cards(pb,k4b)==2,"a card gone at READY: nothing held, nothing taken")
ok(has(last(B,"table").note,"isn't on the table"),"told why")
pa.collection[k4].count=2
-- re-check at the swap: the table and the held lots must still match, or nobody gets anything
act(A,"ready",true)
act(B,"ready",true)
ok(Trade._trades[A].held,"held")
t+=3
Trade._trades[A].sides[A].cards[k4]=2 -- something odd happened to the table
act(A,"confirm")
act(B,"confirm")
ok(Trade._trades[A]==nil and cards(pa,k4)==2 and cards(pb,k4b)==2 and cards(pa,k4b)==a4bNow and cards(pb,k4)==b4Now,"swap re-check failed: called off, both got their own back, nothing swapped")
-- decision store down at the swap: called off, everything back
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
t+=3
decisionOk=false
act(A,"confirm")
act(B,"confirm")
decisionOk=true
ok(Trade._trades[A]==nil and cards(pa,k4)==2 and cards(pb,k4b)==2,"no decision: called off, everything back")
-- a save failing at READY: called off, everything back
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
saveOk=false
act(A,"ready",true)
act(B,"ready",true)
saveOk=true
ok(Trade._trades[A]==nil and cards(pa,k4)==2 and cards(pb,k4b)==2 and pa.f2f.held==nil,"escrow not saved: called off, everything back")

-- the clock: 60 s with nothing happening
start(A,B)
act(A,"put",{key=k4,n=1})
act(B,"put",{key=k4b,n=1})
act(A,"ready",true)
act(B,"ready",true)
t+=Trade.TIMEOUT+1
Trade.tick()
ok(Trade._trades[A]==nil and cards(pa,k4)==2 and cards(pb,k4b)==2,"timed out while HELD: everything back")
ok(has(last(A,"closed").reason,"Nobody did anything for a while"),"told why it closed, with no clock talk")
-- walking away
start(A,B)
act(A,"put",{key=k4,n=1})
where[B]=vec(100,0)
Trade.tick()
ok(Trade._trades[A]==nil and has(last(B,"closed").reason,"walked away"),"walked away: called off")
where[B]=vec(5,0)
-- a match or a pack starting
start(A,B)
pb.live={}
Trade.tick()
ok(Trade._trades[A]==nil and has(last(A,"closed").reason,"match"),"a match started: called off")
t+=11
res=act(A,"request",2)
ok(has(res.message,"busy"),"can't ask someone in a match: "..tostring(res.message))
pb.live=nil
pa.opening=true
t+=11
res=act(A,"request",2)
ok(has(res.message,"match or while opening a pack"),"can't trade while opening a pack")
pa.opening=nil
-- cancel button
start(A,B)
act(A,"put",{key=k4,n=1})
res=act(B,"cancel")
ok(Trade._trades[A]==nil and has(last(A,"closed").reason,"called the trade off"),"CANCEL")
-- table limit
start(A,B)
pa.collection[k3]={count=20,shiny=0}
res=act(A,"put",{key=k3,n=Rules.TABLE_MAX+1})
ok(has(res.message,"full"),"8 cards a side at most")
act(A,"cancel")

-- BLOCK and the requests setting
t+=11
res=act(C,"request",2)
ok(has(res.message,"sent"),"Cal asks Ben")
res=act(B,"answer",{id=3,block=true})
ok(has(res.message,"blocked") and #pb.f2f.blocks==1,"Ben BLOCKs Cal")
ok(has(last(C,"notice").text,"no thanks"),"Cal just hears no thanks")
t+=11
res=act(C,"request",2)
ok(has(res.message,"isn't taking"),"blocked: Cal can't ask again")
res=act(B,"setting",{clearBlocks=true})
ok(#pb.f2f.blocks==0,"UNBLOCK ALL")
res=act(B,"setting",{off=true})
ok(pb.f2f.off and has(res.message,"OFF"),"trade requests OFF")
t+=11
res=act(A,"request",2)
ok(has(res.message,"isn't taking"),"requests off: refused")
act(B,"setting",{off=false})
-- decline
t+=11
act(A,"request",2)
res=act(B,"answer",{id=1,yes=false})
ok(has(res.message,"declined") and Trade._trades[A]==nil,"DECLINE")
-- old requests go
t+=11
act(A,"request",2)
t+=Trade.REQUEST_LIFE+1
Trade.tick()
ok(Trade._requests[B]==nil and last(B,"requestGone"),"an unanswered request goes after 20 s")
-- swapping blocked where paid trading isn't allowed
pb.paid,pb.tradeOk=true,false
t+=11
res=act(A,"request",2)
ok(has(res.message,"can't swap"),"Roblox rules: no swapping for that account")
pb.paid=false
-- a profile that couldn't load can't trade
pb.canSave=false
t+=11
ok(has(act(A,"request",2).message,"saved profile"),"no saved profile, no trading")
pb.canSave=true
-- spam: actions faster than the throttle
t+=11
start(A,B)
local r1=Trade.act(A,"put",{key=k4,n=1})
local r2=Trade.act(A,"put",{key=k4,n=0})
ok(has(r2.message,"Just a moment"),"actions too fast are ignored")
act(A,"cancel")

-- TRADE HISTORY keeps the last 20
pa.collection[k4]={count=40,shiny=0}
pb.collection[k4b]={count=40,shiny=0}
for i=1,22 do
	start(A,B)
	act(A,"put",{key=k4,n=1})
	act(B,"put",{key=k4b,n=1})
	act(A,"ready",true)
	act(B,"ready",true)
	t+=3
	act(A,"confirm")
	act(B,"confirm")
	ok(Trade._trades[A]==nil,"trade "..i.." done")
end
ok(#pa.f2f.log==Trade.LOG and #pb.f2f.log==Trade.LOG,"only the last 20 trades kept")

-- saves cleaned on load
local c=Trade.clean({off=true,blocks={5,"x",6.5,7},log={{t=1,with="Zed",withId=9,gave={cards={[k4]=1,bad=-2},coins=-5},got={cards={},coins=10}},"junk"},
	held={id="f2f_x",with="Zed",withId=9,give={cards={[k4]=2},coins=100},take={cards={[k5]=1}}}})
ok(c.off and #c.blocks==2 and #c.log==1 and c.log[1].gave.cards.bad==nil and c.log[1].gave.coins==0,"bad saved bits dropped")
ok(c.held and c.held.give.cards[k4]==2 and c.held.give.coins==100 and c.held.take.coins==0,"held lot kept")
ok(Trade.clean("rubbish").held==nil and #Trade.clean(nil).log==0,"rubbish = a fresh record")

------------------------------------------------------------
-- THE REAL STICKERSERVER: f2f is saved, and the MARKET board is like for like
------------------------------------------------------------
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
local E2=dofile('MatchEngine.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=E2,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua'),TradeRules=Rules}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local folk={}
local players2={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return folk[id] end,
 GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local store={}
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local guid=0
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() guid=guid+1 return tostring(guid) end},Players=players2,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
local Bld=dofile('StadiumBuilder.lua')
modules[stadium]=Bld
modules.GroundPreview=Bld
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke}
]]))()
local P1={Name="Kid",DisplayName="Kid",UserId=31}
local P2={Name="Pal",DisplayName="Pal",UserId=32}
folk[31],folk[32]=P1,P2
api.p[P1]=api.load(P1)
api.p[P2]=api.load(P2)
local s1,s2=api.p[P1],api.p[P2]
ok(s1.canSave and s2.canSave,"both loaded")
-- f2f goes in the save and comes back
s1.f2f={held={id="f2f_saved",with="Pal",withId=32,give={cards={[k4]=1},coins=0},take={cards={[k4b]=1},coins=0}},log={},blocks={32},off=true}
ok(api.save(P1,s1,true),"saved")
local again=api.load(P1)
ok(again.f2f and again.f2f.held and again.f2f.held.id=="f2f_saved" and again.f2f.off==true and again.f2f.blocks[1]==32,"trading record saved and loaded (held, blocks, setting)")
s1.f2f=nil
api.save(P1,s1,true)
-- MARKET board: like for like
s1.collection[k4]={count=2,shiny=0}
s2.collection[k3]={count=2,shiny=0}
s2.collection[byStars[4][3]]={count=2,shiny=0}
local function club(pl,name,value) t+=1 return api.act(pl,name,value) end
club(P1,"post",k4)
club(P2,"post",k3)
local out=club(P1,"request",{id=32,give=k4,take=k3})
ok(has(out.message,"NOT A FAIR SWAP"),"board: a 4-star for a 3-star refused: "..tostring(out.message))
club(P2,"post",byStars[4][3])
out=club(P1,"request",{id=32,give=k4,take=byStars[4][3]})
ok(out.message=="Request sent.","board: a 4-star for a 4-star goes: "..tostring(out.message))

print(string.format("PASS face-to-face trading: %d checks (%d random fair tables)",checks,fuzzFair))
