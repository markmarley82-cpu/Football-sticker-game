local D=dofile('FootballData.lua')
local E=dofile('MatchEngine.lua')
local S=dofile('Season.lua')
math.clamp=function(x,a,b)return math.min(b,math.max(a,x))end
local map={}
for _,c in ipairs(D.CLUBS) do map[c.name]=c end
local function lookup(n)return assert(map[n])end
local p={season=S.new(),packs=0,coins=0}
local s=p.season
local matches,goals,shots=0,0,0
for i=1,6 do
 S.setup(s,D.CLUBS,'Home')
 local used={}
 for j=1,5 do
  local n=S.fixture(s,'league',D.CLUBS);assert(not used[n]);used[n]=true
  local res=E.simulateMatch(D.CLUBS[1],lookup(n))
  local g=0
  for _,ev in ipairs(res.events) do if ev.kind=='goal' or ev.kind=='miss' or ev.kind=='save' then
   assert(ev.shooter and ev.passer)
   shots=shots+1
   if ev.kind=='goal' then g=g+1 end
  end end
  assert(g==res.homeGoals+res.awayGoals);goals=goals+g;matches=matches+1
  S.finish(s,'league',{homeGoals=i<=3 and 10 or 0,awayGoals=i<=3 and 0 or 10},lookup,E.simulateMatch)
 end
 for _,row in ipairs(s.tableRows) do assert(row.played==5) end
 assert(not S.advance(s))
 S.finish(s,'cup',{homeGoals=1,awayGoals=1});assert(s.cup==1)
 for j=1,3 do assert(lookup(S.fixture(s,'cup',D.CLUBS)));S.finish(s,'cup',{homeGoals=2,awayGoals=0})end
 assert(S.advance(s))
 if i==2 then assert(s.division==1)end
end
assert(s.division==3)
S.daily(p,'pack',123)
for i=1,5 do S.daily(p,2,123) end
assert(not s.daily.claimed) -- the old Daily Challenge is retired (Daily Missions replace it): it never pays
local n={}
for _,e in ipairs(D.ALL) do assert(D.BY_KEY[e.key]==e and not n[e.key]);n[e.key]=true end
for i=1,10000 do local e=D.packDraw(i%51);assert(n[e.key] and not e.youth) end
print('Total',#D.ALL,'seasons',s.number-1,'goals',goals,'matches',matches,'shots',shots)
