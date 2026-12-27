-- LIKE REAL FOOTBALL (Mark, 25 Dec): 8000 league matches between clubs of about the same level, held up against the real numbers
-- (docs/FOOTBALL-MATCH-CALIBRATION.md in #89, Premier League to League Two). Change HOST / GAME / WHEN / EFFORT in MatchEngine, then look here.
math.randomseed(12)
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
Enum=setmetatable({},{__index=function()return {}end})
local D=dofile('FootballData.lua') local E=dofile('MatchEngine.lua')
local function ok(c,m) if not c then error("FAIL: "..m,2) end end
local clubs={}
for _,c in ipairs(D.CLUBS) do local l,t={},0 for _,p in ipairs(c.squad) do l[#l+1]=p.ovr or 0 end table.sort(l,function(a,b) return a>b end) for i=1,11 do t+=l[i] or 0 end clubs[#clubs+1]={c,t} end
table.sort(clubs,function(a,b) return a[2]>b[2] end)
local third=#clubs//3
local function season(N,host)
	local o={w=0,d=0,l=0,g=0,shots=0,on=0,seen=0,late=0,yel=0,red=0}
	for _=1,N do
		local k=math.random(0,2)*third
		local a,b=clubs[k+math.random(third)][1] repeat b=clubs[k+math.random(third)][1] until b~=a
		local m=E.startMatch(a,b,host) E.playTo(m,90)
		local H,A=m.sides[1],m.sides[2]
		o.g+=H.goals+A.goals o.shots+=H.shots+A.shots o.on+=H.onTarget+A.onTarget
		o[H.goals>A.goals and "w" or H.goals==A.goals and "d" or "l"]+=1
		local seen,on=0,0
		for _,e in ipairs(m.events) do
			if e.kind=="goal" or e.kind=="save" or e.kind=="miss" then seen+=1 if e.kind~="miss" then on+=1 end end
			if e.kind=="goal" and e.minute>75 then o.late+=1 end
			if e.kind=="card" then o[e.card=="yellow" and "yel" or "red"]+=1 end
		end
		o.seen+=seen
		local was={}
		for _,a2 in ipairs(m.attacks) do was[a2.minute..a2.side]=true end
		for _,f in ipairs(m.efforts) do ok(was[f.minute..f.side],"an effort comes from an attack (the screen counts them together)") if f.on then on+=1 end end
		ok(seen+#m.efforts==H.shots+A.shots and on==H.onTarget+A.onTarget,"every shot in the numbers is a chance you saw or an effort")
	end
	for key,n in pairs(o) do o[key]=key~="late" and n/N or n end o.late/=o.g*N
	return o
end
local r=season(8000,"home")
local function within(what,x,lo,hi) print(string.format("%-34s %.2f  (%.2f to %.2f)",what,x,lo,hi)) ok(x>=lo and x<=hi,what..": "..x) end
within("goals a match (real 2.6-2.9)",r.g,2.5,3.0)
within("shots a match (real 24-26)",r.shots,22,27)
within("on target (real 8-9)",r.on,7.5,10)
within("chances you see (keeps it short)",r.seen,9,12)
within("home wins (real 42-44%)",r.w*100,41,48)
within("draws (real 24-27%)",r.d*100,22.5,28)
within("away wins (real 30-32%)",r.l*100,27,34)
within("goals after 75' (real 22-26%)",r.late*100,19,26)
within("yellow cards (real 3.7)",r.yel,3.2,4)
within("red cards (real 0.12-0.15)",r.red,.08,.24)
local n=season(4000,nil)
ok(math.abs(n.w-n.l)<.035,"nobody's ground: no help for either side: "..n.w.." "..n.l)
local aw=season(4000,"away") ok(aw.l-aw.w>.08,"their ground: the lift is theirs: "..aw.l.." "..aw.w)
print("ALL REAL FOOTBALL CHECKS PASS")
