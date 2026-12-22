-- HALF-TIME COACH (21 Dec 2026): MatchEngine.coach reads the match at half time and gives three
-- pitch zones (good / even / bad), their style for the second half, the style that beats it, and
-- 1-2 tips. These checks make sure what it says is TRUE in the engine: teams it calls stronger in
-- a zone really do better there in the second half, and following its style advice wins more.
math.randomseed(2112)
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
Enum=setmetatable({},{__index=function()return {}end})
local D=dofile('FootballData.lua')
local E=dofile('MatchEngine.lua')
local checks=0
local function ok(c,msg) checks=checks+1 if not c then error("FAIL "..msg,2) end end

local clubs={}
for _,c in ipairs(D.CLUBS) do clubs[#clubs+1]=c end
table.sort(clubs,function(a,b) return a.name<b.name end)
local function rating(c) local t,n=0,0 for _,p in ipairs(c.squad) do t=t+p.ovr n=n+1 end return t/n end
local byRating={} for _,c in ipairs(clubs) do byRating[#byRating+1]=c end
table.sort(byRating,function(a,b) return rating(a)>rating(b) end)
local best,worst=byRating[1],byRating[#byRating]

-- shape
local m=E.startMatch(best,worst) E.playTo(m,45)
local c=E.coach(m,"home",true)
ok(#c.zones==3 and c.zones[1].key=="DEF" and c.zones[2].key=="MID" and c.zones[3].key=="ATT","three zones in order")
for _,z in ipairs(c.zones) do ok(z.verdict=="good" or z.verdict=="even" or z.verdict=="bad","verdict word") ok(z.ratio>0,"ratio") end
ok(#c.tips>=1 and #c.tips<=2,"1-2 tips")
ok(E.COUNTER[c.them]==c.best,"best = the counter to their style")
local bad=0 for _,z in ipairs(c.zones) do if z.verdict=="bad" then bad=bad+1 end end
ok(bad==0,"the best club ("..best.name..") isn't losing a zone to the worst ("..worst.name..")")
local m2=E.startMatch(worst,best) E.playTo(m2,45)
local c2=E.coach(m2,"home",true)
local good=0 for _,z in ipairs(c2.zones) do if z.verdict=="good" then good=good+1 end end
ok(good==0,"the worst club isn't winning a zone against the best")
print(string.format("  %s v %s: %s %s %s | reverse %s %s %s",best.name,worst.name,c.zones[1].verdict,c.zones[2].verdict,c.zones[3].verdict,c2.zones[1].verdict,c2.zones[2].verdict,c2.zones[3].verdict))

-- their style next half (a computer club changes at half time)
local function at(goalsMe,goalsThem,theirStyle,myStyle)
 local mm=E.startMatch(clubs[5],clubs[9]) E.playTo(mm,45)
 mm.sides[1].goals,mm.sides[2].goals=goalsMe,goalsThem
 mm.sides[2].style=theirStyle mm.sides[1].style=myStyle or "NEUTRAL"
 mm.sides[1].xi[2].hurt=nil
 for _,e in ipairs(mm.sides[1].xi) do e.hurt=nil end
 return E.coach(mm,"home",true),mm
end
local k=at(2,0,"NEUTRAL") ok(k.them=="ATTACK" and k.why=="losing" and k.best=="DEFEND","they're losing -> ATTACK, best DEFEND")
ok(k.tips[1].kind=="style" and k.tips[1].text:find("ATTACKING") and k.tips[1].text:find("DEFEND beats ATTACK"),"style tip says it: "..k.tips[1].text)
k=at(0,2,"NEUTRAL") ok(k.them=="DEFEND" and k.why=="winning" and k.best=="NEUTRAL","they're 2 up -> DEFEND, best NEUTRAL")
k=at(0,1,"NEUTRAL") ok(k.them=="NEUTRAL" and not k.why and k.best=="ATTACK","1 up: no change predicted")
k=at(1,1,"DEFEND","NEUTRAL") ok(k.you=="NEUTRAL" and k.best=="NEUTRAL" and k.tips[1].keep,"already the counter: keep it")
k=at(1,1,"ATTACK","NEUTRAL") ok(k.tips[1].text:find("try DEFEND"),"not the counter: try it")
local mm=E.startMatch(clubs[5],clubs[9]) E.playTo(mm,45) mm.sides[1].goals,mm.sides[2].goals=3,0 mm.sides[2].style="NEUTRAL"
ok(E.coach(mm,"home",false).them=="NEUTRAL","another player's team: no change predicted")
-- hurt first
k,mm=at(1,1,"NEUTRAL") mm.sides[1].xi[4].hurt=true
k=E.coach(mm,"home",true)
ok(k.tips[1].kind=="hurt" and k.tips[1].slot==4 and k.tips[1].text:find(mm.sides[1].xi[4].player.name,1,true),"a hurt man is the first tip")
ok(#k.tips==2 and k.tips[2].kind=="style","then the style")
-- a sent-off man is never "hurt" or "tired"
mm.sides[1].xi[4].sentOff=true
k=E.coach(mm,"home",true) ok(k.tips[1].kind~="hurt","sent off: not a tip")
-- coach never changes the match
local before=mm.sides[1].r.attack
E.coach(mm,"away",true) ok(mm.sides[1].r.attack==before and mm.sides[2].style=="NEUTRAL","reading it changes nothing")

-- Is it TRUE? 3000 matches between random clubs, both teams NEUTRAL in the first half.
-- Zones: a "good" attack zone scores more in the second half than a "bad" one, etc.
-- Style: switching to the coach's best style wins the second half more often than the opposite pick.
local att={good={0,0},bad={0,0},even={0,0}}
local def={good={0,0},bad={0,0},even={0,0}}
local mid={good={0,0},bad={0,0},even={0,0}}
local follow,against={0,0},{0,0} -- {second-half goal difference total, matches}
local counts={good=0,even=0,bad=0}
for i=1,3000 do
 local h=clubs[math.random(#clubs)] local a=clubs[math.random(#clubs)]
 if h~=a then
  local mt2=E.startMatch(h,a)
  mt2.sides[1].style,mt2.sides[2].style="NEUTRAL","NEUTRAL"
  E.playTo(mt2,45)
  while mt2.pending do E.takeShot(mt2,nil) E.playTo(mt2,45) end
  local cc=E.coach(mt2,"home",true)
  for _,z in ipairs(cc.zones) do counts[z.verdict]=counts[z.verdict]+1 end
  local g1,g2=mt2.sides[1].goals,mt2.sides[2].goals
  local p1=mt2.sides[1].attacks local all1=#mt2.attacks
  local follows=math.random()<0.5
  local pick=follows and cc.best or (cc.best=="ATTACK" and "DEFEND" or cc.best=="DEFEND" and "NEUTRAL" or "ATTACK") -- the style their style beats
  E.setStyle(mt2,"home",pick)
  E.managerChanges(mt2,"away",nil)
  E.playTo(mt2,90)
  local gf,ga=mt2.sides[1].goals-g1,mt2.sides[2].goals-g2
  local poss=(mt2.sides[1].attacks-p1)/math.max(1,#mt2.attacks-all1)
  local z=cc.zones
  att[z[3].verdict][1]=att[z[3].verdict][1]+gf att[z[3].verdict][2]=att[z[3].verdict][2]+1
  def[z[1].verdict][1]=def[z[1].verdict][1]+ga def[z[1].verdict][2]=def[z[1].verdict][2]+1
  mid[z[2].verdict][1]=mid[z[2].verdict][1]+poss mid[z[2].verdict][2]=mid[z[2].verdict][2]+1
  local t=follows and follow or against
  t[1]=t[1]+(gf-ga) t[2]=t[2]+1
 end
end
local function avg(x) return x[2]>0 and x[1]/x[2] or 0 end
print(string.format("  zone verdicts over 3000 matches x3: good %d, even %d, bad %d",counts.good,counts.even,counts.bad))
print(string.format("  2nd-half goals FOR by ATTACK zone: good %.2f (%d), even %.2f (%d), bad %.2f (%d)",avg(att.good),att.good[2],avg(att.even),att.even[2],avg(att.bad),att.bad[2]))
print(string.format("  2nd-half goals AGAINST by DEFENCE zone: good %.2f (%d), even %.2f (%d), bad %.2f (%d)",avg(def.good),def.good[2],avg(def.even),def.even[2],avg(def.bad),def.bad[2]))
print(string.format("  2nd-half share of the ball by MIDFIELD zone: good %.2f, even %.2f, bad %.2f",avg(mid.good),avg(mid.even),avg(mid.bad)))
print(string.format("  2nd-half goal difference: followed the style tip %+.2f (%d), picked the style it beats %+.2f (%d)",avg(follow),follow[2],avg(against),against[2]))
ok(counts.good>300 and counts.bad>300 and counts.even>300,"all three verdicts turn up often")
ok(avg(att.good)>avg(att.even) and avg(att.even)>avg(att.bad),"good attack zone scores more than even, even more than bad")
ok(avg(def.good)<avg(def.even) and avg(def.even)<avg(def.bad),"good defence zone lets in fewer")
ok(avg(mid.good)>avg(mid.even) and avg(mid.even)>avg(mid.bad),"good midfield zone has more of the ball")
ok(avg(follow)>avg(against)+0.1,"following the style tip does better")
-- WHY YOU WON OR LOST (22 Dec): over 1500 whole matches what it says is true, short enough for the card, and every kind turns up
do
 local kinds,longest={},0
 for i=1,1500 do
  local h=clubs[math.random(#clubs)] local a=clubs[math.random(#clubs)]
  if h~=a then
   local q=E.startMatch(h,a) E.playTo(q,90)
   while q.pending or q.minute<90 do E.takeShot(q,nil) E.playTo(q,90) end
   local me,them=q.sides[1],q.sides[2]
   local ratings={home=rating(h),away=rating(a)}
   local before=me.goals*100+them.goals
   local y=E.why(q,"home",ratings)
   ok(before==me.goals*100+them.goals,"why changes nothing")
   ok(type(y.text)=="string" and #y.text>5,"why has words")
   longest=math.max(longest,#y.text,y.tip and #y.tip or 0)
   ok(#y.text<=52 and (not y.tip or #y.tip<=46),"short enough: "..y.text.." / "..tostring(y.tip))
   local won=me.goals>them.goals
   ok((y.tip==nil)==won,"a tip unless you won")
   local key=(won and "win " or "not ")..y.kind kinds[key]=(kinds[key] or 0)+1
   local ball=math.floor(100*me.attacks/(me.attacks+them.attacks)+0.5)
   local net=(me.styleMins or 0)-(them.styleMins or 0)
   if y.kind=="ball" then ok(won and ball>=56 or not won and ball<=44,"ball is true") ok(y.text:find((won and ball or 100-ball).."%%",1,false)~=nil,"the right share") end
   if y.kind=="style" then ok(won and net>=30 or not won and net<=-30,"style is true") end
   if y.kind=="red" then ok(((them.reds or 0)-(me.reds or 0)>0)==won,"red is true") end
   if y.kind=="rating" then ok((ratings.home>ratings.away)==won,"rating is true") end
   if y.kind=="position" then local w=0 for _,e in ipairs(me.xi) do if e.outOfPosition then w=w+1 end end ok(w>0,"position is true") end
   if y.kind=="saves" then ok(won and them.onTarget-them.goals>=3 or not won and me.onTarget-me.goals>=3,"saves are true") end
   -- the other side's reason comes from the same match, the other way round
   local z=E.why(q,"away",ratings) ok((z.tip==nil)==(them.goals>me.goals),"away side too")
  end
 end
 for _,k2 in ipairs({"win style","win ball","win rating","win saves","win red","not style","not ball","not rating","not saves","not red"}) do ok(kinds[k2],"seen: "..k2) end
 -- a jumbled, tired team is told so
 local q=E.startMatch(clubs[5],clubs[5]) E.playTo(q,90) while q.pending or q.minute<90 do E.takeShot(q,nil) E.playTo(q,90) end
 q.sides[1].goals,q.sides[2].goals=0,1 q.sides[1].styleMins,q.sides[2].styleMins=0,0 q.sides[1].reds,q.sides[2].reds=0,0
 q.sides[1].attacks,q.sides[2].attacks=20,20 q.sides[1].onTarget,q.sides[2].onTarget=1,1
 for n,e in ipairs(q.sides[1].xi) do e.outOfPosition=n>8 e.fit=100 end
 ok(E.why(q,"home",{home=70,away=70}).text=="3 men were out of position.","out of position")
 for n,e in ipairs(q.sides[1].xi) do e.outOfPosition=false e.fit=n>5 and 40 or 100 end
 ok(E.why(q,"home",{home=70,away=70}).kind=="tired","tired")
 local list={} for k2,n in pairs(kinds) do list[#list+1]=k2.."="..n end table.sort(list)
 print("PASS why you won or lost: true and short ("..longest.." letters at most): "..table.concat(list,", "))
end
print("PASS half-time coach: "..checks.." checks")
