-- FCG CUP TIES THAT ARE LEVEL (Mark, 28 Dec: "I forgot about extra time and penalty shootouts for cup games"): 120 minutes, then a
-- shootout (MatchEngine CUP), and what Season makes of it. Real clubs, real engine.
math.randomseed(2812)
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
Enum=setmetatable({},{__index=function()return {}end})
math.clamp=math.clamp or function(n,a,b)return math.min(b,math.max(a,n))end
local D=dofile('FootballData.lua') local E=dofile('MatchEngine.lua') local S=dofile('Season.lua')
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function count(l) local n=0 for _,k in ipairs(l) do if k then n+=1 end end return n end

-- 1. who has won, by hand
local Y,N=true,false
local W=function(h,a) return E.shootoutWinner(h,a,5) end
ok(W({},{})==nil and W({Y,Y,Y},{N,N})==nil,"3-0 after 3 and 2: they've three left")
ok(W({Y,Y,Y},{N,N,N})=="home","3-0 after three each: over")
ok(W({Y,Y,Y,Y,N},{Y,Y,Y,Y})==nil and W({Y,Y,Y,Y,N},{Y,Y,Y,Y,Y})=="away","the last kick wins it")
ok(W({Y,Y,Y,Y,Y,Y},{Y,Y,Y,Y,Y})==nil and W({Y,Y,Y,Y,Y,Y},{Y,Y,Y,Y,Y,N})=="home","sudden death waits for the other kick")

-- 2. whole ties, played by the stats and by a player who stops for everything
local function club() return D.CLUBS[math.random(#D.CLUBS)] end
local o={n=0,extra=0,pens=0,etGoals=0,etN=0,home=0,shots=0,saves=0,choices=0,kicks=0,inn=0,sudden=0,mine=0,mineIn=0,theirs=0,theirsIn=0}
local function tie(yours,knock)
	local a,b=club() repeat b=club() until b~=a
	local m=E.startMatch(a,b,"home")
	m.knockout=knock~=false or nil
	if yours then m.youShoot,m.youSave,m.youChoose="home","home","home" m.shotsLeft,m.savesLeft,m.choicesLeft=E.YOUR_SHOTS,E.YOUR_SAVES,E.CHOICES end
	local at120,steps
	if yours then
		steps=0
		while m.pending or m.minute<E.lastMinute(m) do
			steps+=1 ok(steps<400,"it ends")
			local p=E.pendingShot(m)
			if p then
				if m.minute>90 and not p.shootout then o[p.choice and "choices" or p.defend and "saves" or "shots"]+=1 end
				if p.shootout then
					if not at120 then at120={m.sides[1].goals,m.sides[2].goals,m.sides[1].shots,m.sides[2].shots,m.sides[1].onTarget,m.sides[2].onTarget,#m.events} end
					ok(p.penalty and p.minute==120 and not p.versus and not p.choice,"a penalty, at 120")
					ok(not E.result(m).finished and E.result(m).motm==nil,"not over in the middle of one")
					local P=m.pens local nh,na=#P.home,#P.away
					ok((p.defend==true)==(nh>na),"you shoot, then you save")
					ok(p.defend==nil or p.hint and p.hintRow,"a hint where he's looking")
					E.takeShot(m,p.defend and {col=p.hint,row=p.hintRow,timing="good"} or {col=math.random(3),row=1,power=(p.sweet[1]+p.sweet[2])/2})
					ok(#P.home+#P.away==nh+na+1,"one kick at a time")
					local good=m.lastShot.outcome=="goal"
					if p.defend then o.theirs+=1 o.theirsIn+=good and 1 or 0 else o.mine+=1 o.mineIn+=good and 1 or 0 end
				else E.takeShot(m,p.choice and {choice=p.options[1].key} or p.defend and {col=2,row=1,timing="good"} or {col=1,row=1,power=.7}) end
			else E.playTo(m,math.min(m.minute<45 and 45 or E.lastMinute(m),(m.minute//5+1)*5)) end
		end
	else E.finish(m) end
	local r=E.result(m)
	ok(r.finished and r.motm and not m.pending,"finished, with a man of the match")
	local goals={home=0,away=0} for _,e in ipairs(r.events) do if e.kind=="goal" then goals[e.side]+=1 ok(e.minute<=r.last,"in time") end end
	ok(goals.home==r.homeGoals and goals.away==r.awayGoals,"the score is the goals scored in play")
	local whistles={} for _,e in ipairs(r.events) do if e.kind=="extratime" or e.kind=="extrahalf" or e.kind=="pens" then whistles[#whistles+1]=e.kind..e.minute end end
	local level90=0 for _,e in ipairs(r.events) do if e.kind=="goal" and e.minute<=90 then level90+=e.side=="home" and 1 or -1 end end
	if knock==false then ok(#whistles==0 and r.last==90 and r.minute==90 and not r.pens,"any other match stops at 90, level or not") return r end
	o.n+=1
	ok((r.extra==true)==(level90==0),"extra time only when it's level after 90")
	if r.extra then
		o.extra+=1 o.etGoals+=r.homeGoals+r.awayGoals for _,e in ipairs(r.events) do if e.kind=="goal" and e.minute<=90 then o.etGoals-=1 end end
		ok(r.last==120 and r.minute==120 and whistles[1]=="extratime90" and whistles[2]=="extrahalf105","both whistles")
		ok((r.pens~=nil)==(r.homeGoals==r.awayGoals) and (whistles[3]=="pens120")==(r.pens~=nil),"penalties only when it's still level")
	else ok(#whistles==0 and r.minute==90 and not r.pens,"over at 90") end
	if r.pens then
		o.pens+=1
		local h,a=count(r.pens.home),count(r.pens.away)
		o.kicks+=#r.pens.home+#r.pens.away o.inn+=h+a if #r.pens.home>5 then o.sudden+=1 end if r.pens.won=="home" then o.home+=1 end
		ok(h~=a and r.pens.won==(h>a and "home" or "away"),"somebody has won")
		if at120 then
			local s=m.sides
			ok(at120[1]==s[1].goals and at120[2]==s[2].goals and at120[3]==s[1].shots and at120[4]==s[2].shots and at120[5]==s[1].onTarget and at120[6]==s[2].onTarget and at120[7]==#m.events,"the shootout isn't in the match's score, shots or events")
		end
	end
	return r
end
for _=1,1500 do tie(false) end
print(string.format("PASS %d ties: %d to extra time (%.0f%%), %.2f goals in it, %d to penalties, %.0f%% of kicks in, %d sudden death, home won %.0f%%",o.n,o.extra,100*o.extra/o.n,o.etGoals/o.extra,o.pens,100*o.inn/o.kicks,o.sudden,100*o.home/o.pens))
ok(o.etGoals/o.extra>.4 and o.etGoals/o.extra<1.5,"extra time has about a third of a match's goals")
ok(o.inn/o.kicks>.65 and o.inn/o.kicks<.85,"about three in four go in")
ok(o.home/o.pens>.38 and o.home/o.pens<.66,"a fair shootout")
for k in pairs(o) do o[k]=0 end
for _=1,1500 do tie(true) end
print(string.format("PASS played by hand: %d to extra time, %d to penalties; stops in extra time: %d shots %d saves %d choices; your kicks in %.0f%%, theirs %.0f%% (always diving where he looks); you won %.0f%%",o.extra,o.pens,o.shots,o.saves,o.choices,100*o.mineIn/o.mine,100*o.theirsIn/o.theirs,100*o.home/o.pens))
ok(o.mineIn/o.mine>.5 and o.mineIn/o.mine<.8 and o.theirsIn/o.theirs>.35 and o.theirsIn/o.theirs<.6 and o.home/o.pens>.55 and o.home/o.pens<.85,"playing it well wins more often than not, never a gift")
ok(o.shots>0 and o.saves>0 and o.choices>0,"extra time still stops for you")
for _=1,300 do tie(true,false) tie(false,false) end

-- 3. the season: through on penalties, out on penalties, the trophy, and a save there and back
local function lookup(n) for _,c in ipairs(D.CLUBS) do if c.name==n then return c end end end
local function pens(won) return {home={Y,Y,Y,Y,won},away={Y,Y,Y,Y,not won},won=won and "home" or "away"} end
local function fresh() local s=S.new() S.setup(s,D.CLUBS,"Home FC") return s end
local s=fresh()
S.finish(s,"cup",{homeGoals=1,awayGoals=1,pens=pens(true)},lookup,E.simulateMatch)
ok(s.cup==2 and s.cupResults[1].gf==1 and s.cupResults[1].ga==1 and s.cupResults[1].pf==5 and s.cupResults[1].pa==4,"through on penalties")
s=S.clean(s) ok(s.cupResults[1].pf==5 and s.cupResults[1].pa==4,"kept in the save")
S.finish(s,"cup",{homeGoals=2,awayGoals=0},lookup,E.simulateMatch) ok(s.cup==3 and s.cupResults[2].pf==nil,"a normal win has no penalties")
local party=S.finish(s,"cup",{homeGoals=0,awayGoals=0,pens=pens(true)},lookup,E.simulateMatch)
ok(party and party.kind=="cup" and s.trophies[1]:find("FCG Cup"),"the cup, won on penalties")
s=fresh() S.finish(s,"cup",{homeGoals=2,awayGoals=2,pens=pens(false)},lookup,E.simulateMatch)
ok(s.cup==4 and s.cupOut==1 and s.news:find("Out of the FCG Cup"),"out on penalties")
for _,f in ipairs(S.fixtures(s,D.CLUBS)) do if f.kind=="cup" and f.round==1 then ok(f.done==false or f.pf==4 and f.pa==5,"the list has the penalties") end end
print("ALL CUP CHECKS PASS: "..checks)
