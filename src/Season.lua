-- ServerScriptService. No client-supplied scores or progress.
-- The season: your division's league (6 clubs: you + 5) and the FCG Cup (3 rounds).
-- League: every club twice, home and away (Season.ROUNDS = 10 rounds). The cup rounds
-- sit between league rounds in the fixture list (Season.CUP_AFTER). Only these
-- fixtures count for the table and Champions League points; anything picked freely
-- from PLAY MATCH is a FRIENDLY (StickerServer decides which, never the client).
local Season={}
Season.VERSION=2
Season.ROUNDS=10
Season.CUP_AFTER={3,6,9} -- cup round k comes after league round CUP_AFTER[k]
Season.CUP_NAMES={"QUARTER-FINAL","SEMI-FINAL","FINAL"}
function Season.new()
	return {v=Season.VERSION,length=Season.ROUNDS,division=3,number=1,round=1,cup=1,tableRows={},trophies={},results={},cupResults={},youth=0,paid=0,
		news="Win promotion by finishing in the top two."}
end
-- the first half of the season (each club once); rows: 1 = you, 2-6 = the other five.
-- Round r: you v f[1], f[2] v f[3], f[4] v f[5]. The second half is the same rounds
-- again with home and away swapped. (Before Dec 2026 the season was only these 5.)
local first={{2,3,6,4,5},{3,4,2,5,6},{4,5,3,6,2},{5,6,4,2,3},{6,2,5,3,4}}
-- the three matches of a league round: { {home row, away row}, ... }; yours first
function Season.pairings(s,round)
	local length=s.length or Season.ROUNDS
	if round<1 or round>length then return nil end
	local f=first[(round-1)%#first+1]
	local list={{1,f[1]},{f[2],f[3]},{f[4],f[5]}}
	-- home one week, away the next (Mark, 25 Dec: "it should be week by week"; it was five at home, then five away).
	-- Five rounds a half, so the second game against each club is always at the other ground
	if round%2==0 then
		for _,p in ipairs(list) do p[1],p[2]=p[2],p[1] end
	end
	return list
end
local function record(a,b,x,y)
	a.played=a.played+1
	a.diff=a.diff+x-y
	a.points=a.points+(x>y and 3 or x==y and 1 or 0)
end
function Season.ranking(s)
	local list={}
	for i,row in ipairs(s.tableRows) do list[i]=row end
	table.sort(list,function(a,b)
		if a.points~=b.points then return a.points>b.points end
		if a.diff~=b.diff then return a.diff>b.diff end
		return a.name<b.name
	end)
	return list
end
function Season.setup(s,clubs,name)
	if #s.tableRows>0 then s.tableRows[1].name=name return end
	local sorted={}
	for i,c in ipairs(clubs) do
		local total=0
		for _,p in ipairs(c.squad) do total=total+p.ovr end
		sorted[i]={name=c.name,value=total/#c.squad}
	end
	table.sort(sorted,function(a,b)
		if a.value==b.value then return a.name<b.name end
		return a.value<b.value
	end)
	local function row(n) return {name=n,points=0,diff=0,played=0} end
	s.tableRows[1]=row(name)
	-- three divisions by strength, weakest in Division 3 (17 each with 51 clubs);
	-- any odd clubs left over go in Division 1, so nobody drops out
	local size=math.floor(#sorted/3)
	local count=s.division==1 and #sorted-2*size or size
	for j=1,5 do s.tableRows[j+1]=row(sorted[(3-s.division)*size+1+((s.number-1)*5+j-1)%count].name) end
end
local function cupOpponent(s,k,clubs)
	return clubs[1+(s.number*13+k*7)%#clubs].name
end
-- your next league or cup opponent: name, and for the league true if you're at home
function Season.fixture(s,mode,clubs)
	if mode=="league" then
		local p=Season.pairings(s,s.round)
		if p and s.tableRows[p[1][2]] then
			local you=p[1][1]==1
			return s.tableRows[you and p[1][2] or p[1][1]].name,you
		end
	end
	if mode=="cup" and s.cup<=3 then return cupOpponent(s,s.cup,clubs),true end
end
-- where the cup rounds go in the fixture list (an old 5-round season: after 2, 4, 5)
local function cupAfter(s)
	if (s.length or Season.ROUNDS)==Season.ROUNDS then return Season.CUP_AFTER end
	return {2,4,5}
end
-- The whole season as a list, in the order it's meant to be played:
-- { kind = "league"/"cup", round, name (opponent), home, label, done, out, gf, ga, next }
-- done = played (cup: decided), out = a cup round you never reach (knocked out).
-- Exactly one entry (the first not done or out) has next = true, unless the season is over.
function Season.fixtures(s,clubs)
	local list={}
	local after=cupAfter(s)
	local length=s.length or Season.ROUNDS
	local results,cupResults=s.results or {},s.cupResults or {}
	local function addCup(k)
		local r=cupResults[k]
		local out=s.cup==4 and s.cupOut~=nil and k>s.cupOut
		table.insert(list,{kind="cup",round=k,name=cupOpponent(s,k,clubs),home=true,label="FCG CUP "..Season.CUP_NAMES[k],
			done=s.cup>k and not out,out=out or nil,gf=r and r.gf,ga=r and r.ga,pf=r and r.pf,pa=r and r.pa})
	end
	for r=1,length do
		local p=Season.pairings(s,r)
		local you=p[1][1]==1
		local row=s.tableRows[you and p[1][2] or p[1][1]]
		local res=results[r]
		table.insert(list,{kind="league",round=r,name=row and row.name or "?",home=you,label="LEAGUE "..r.." / "..length,
			done=r<s.round,gf=res and res.gf,ga=res and res.ga})
		for k,a in ipairs(after) do if a==r then addCup(k) end end
	end
	for _,f in ipairs(list) do
		if not f.done and not f.out then f.next=true break end
	end
	return list
end
-- the fixture PLAY NEXT FIXTURE plays: mode ("league"/"cup"), opponent, home; nil when the season's done
function Season.nextFixture(s,clubs)
	for _,f in ipairs(Season.fixtures(s,clubs)) do
		if f.next then return f.kind,f.name,f.home,f end
	end
end
-- ONE CLEAR GOAL (Mark, 29 Dec: "Aye, write those three now"): the one thing you're playing for, in a few words, for the big match
-- card and the full-time card. Before a cup tie: how many wins lift the cup. Before a league game: going up (the title in
-- Division 1). "WIN n MORE" is only said when it's certain whatever the others do. nil = nothing left to play for in the league.
function Season.goal(s,clubs)
	local mode=Season.nextFixture(s,clubs)
	if not mode then return nil end
	if mode=="cup" then
		local n=4-s.cup
		return n==1 and "WIN THIS TO LIFT THE CUP!" or n.." WINS TO LIFT THE CUP"
	end
	local up=s.division>1 -- (Division 1: only the top one will do)
	local spots=up and 2 or 1
	local length=s.length or Season.ROUNDS
	local me=s.tableRows[1]
	if not me then return nil end
	if me.played==0 then return up and "FINISH TOP 2 TO GO UP" or "FINISH TOP TO WIN IT ALL" end
	local left=length-s.round+1
	local most,now={},{}
	for i=2,#s.tableRows do
		local r=s.tableRows[i]
		most[#most+1]=r.points+3*(length-r.played)
		now[#now+1]=r.points
	end
	table.sort(most,function(a,b) return a>b end)
	table.sort(now,function(a,b) return a>b end)
	local need=math.floor(((most[spots] or 0)-me.points)/3)+1 -- wins that put you past all but the ones allowed above you
	if need<=0 then return up and "YOU'RE GOING UP!" or "YOU'RE THE CHAMPIONS!" end
	if need<=left then
		if need==1 then return up and "WIN THIS AND YOU'RE UP!" or "WIN THIS FOR THE TITLE!" end
		return "WIN "..need..(up and " MORE AND YOU'RE UP!" or " MORE FOR THE TITLE!")
	end
	local place
	for i,r in ipairs(Season.ranking(s)) do if r==me then place=i end end
	if place<=spots then return up and (place==1 and "YOU'RE 1st: STAY IN THE TOP 2" or "YOU'RE 2nd: STAY IN THE TOP 2") or "YOU'RE TOP: STAY THERE!" end
	local gap=(now[spots] or 0)-me.points
	if me.points+3*left>=(now[spots] or 0) then
		if gap<=0 then return up and "LEVEL WITH 2nd: GET PAST THEM!" or "LEVEL AT THE TOP: GET PAST THEM!" end
		return gap..(gap==1 and " POINT" or " POINTS")..(up and " OFF GOING UP" or " OFF THE TOP")
	end
	if s.division<3 and place==#s.tableRows then return "DON'T FINISH LAST: STAY UP!" end
	return nil
end
-- ...then it's the album: the club page nearest to full. keys = Data.CLUB_KEYS, has(key) = he owns that sticker
function Season.pageGoal(keys,has)
	local name,least
	for club,list in pairs(keys) do
		local n=0
		for _,k in ipairs(list) do if not has(k) then n=n+1 end end
		if n>0 and (not least or n<least or n==least and club<name) then name,least=club,n end
	end
	return name and least..(least==1 and " STICKER" or " STICKERS").." TO FINISH "..string.upper(name) or nil
end
-- the line on the match screen for a fixture
function Season.label(s,mode,clubs)
	if mode=="cup" and s.cup<=3 then return "FCG CUP "..Season.CUP_NAMES[s.cup]..": a season fixture" end
	if mode=="league" then
		local name,home=Season.fixture(s,"league",clubs)
		if name then return string.format("LEAGUE FIXTURE %d of %d (%s): counts for the table",s.round,s.length or Season.ROUNDS,home and "HOME" or "AWAY") end
	end
	return nil
end
local function trophy(s,label)
	table.insert(s.trophies,1,"Season "..s.number.."  /  "..label)
	if #s.trophies>50 then table.remove(s.trophies) end
end
-- WHAT A SEASON PAYS (Mark, 24 Dec: "Division 3, you win Division 3, you get a silver pack and you move up"): champions by
-- division, or going up in second. field = where the server keeps that pack.
Season.REWARDS={[3]={field="silverPacks",name="SILVER PACK"},[2]={field="goldPacks",name="GOLD PACK"},
	[1]={field="legendPacks",name="LEGENDARY PACK"},promoted={field="packs",name="MATCHDAY PACK"}}
-- s.paid = the last season whose reward has been handed over. Saves from before this (no s.paid) are owed for every title
-- already won, and for a second place that's going up now: returns the list to pay, once.
function Season.owed(s)
	local list={}
	if s.paid then return list end
	local over=s.nextDivision~=nil
	local champion=false
	for _,t in ipairs(s.trophies) do
		local n,d=string.match(tostring(t),"^Season (%d+)  /  Division (%d) champions")
		local reward=d and Season.REWARDS[tonumber(d)]
		if reward then
			table.insert(list,{season=tonumber(n),division=tonumber(d),reward=reward})
			if over and tonumber(n)==s.number then champion=true end
		end
	end
	if over and not champion and s.nextDivision<s.division then
		table.insert(list,{season=s.number,division=s.division,reward=Season.REWARDS.promoted})
	end
	s.paid=over and s.number or s.number-1
	return list
end
-- which competition a fixture is, for the match screen: name and round, cup = true for the cup
function Season.contest(s,mode)
	if mode=="cup" and s.cup<=3 then return {name="FCG CUP",round=Season.CUP_NAMES[s.cup],cup=true} end
	if mode=="league" then return {name="DIVISION "..s.division,round="MATCH "..s.round.." OF "..(s.length or Season.ROUNDS)} end
end
-- THE OTHER MATCHES OF YOUR ROUND ("LATEST SCORES", Mark: "other matches' scores coming in at half time").
-- Played once, by the same simulate as ever, the first time they're needed: at your half time, or at full time if you
-- never stopped there. The server keeps the answer with the match (never in the season: that table goes to the screen)
-- and hands it to Season.finish, so what you saw at half time is what goes in the table.
-- games[k] = the round's match k+1: hg, ag = full time; hh, ha = the goals of those up to 45 minutes.
function Season.others(s,lookup,simulate)
	local p=Season.pairings(s,s.round)
	if not p or #s.tableRows~=6 then return nil end
	local out={number=s.number,round=s.round,games={}}
	for i=2,#p do
		local home,away=s.tableRows[p[i][1]].name,s.tableRows[p[i][2]].name
		local a,b=lookup(home),lookup(away)
		if not a or not b then return nil end
		local res=simulate(a,b)
		local g={home=home,away=away,hg=res.homeGoals,ag=res.awayGoals,hh=0,ha=0}
		for _,e in ipairs(res.events or {}) do
			if e.kind=="goal" and (e.minute or 90)<=45 then
				if e.side=="home" then g.hh=g.hh+1 elseif e.side=="away" then g.ha=g.ha+1 end
			end
		end
		g.hh,g.ha=math.min(g.hh,g.hg),math.min(g.ha,g.ag)
		out.games[i-1]=g
	end
	-- your rival: the club nearest you in the table before this round (the one above first), not today's opponent
	if s.round>1 then
		local ranked,you=Season.ranking(s),1
		for place,row in ipairs(ranked) do if row==s.tableRows[1] then you=place end end
		local today=s.tableRows[p[1][1]==1 and p[1][2] or p[1][1]]
		for _,step in ipairs({-1,1,-2,2}) do
			local row=ranked[you+step]
			if row and row~=today then out.rival=row.name break end
		end
	end
	return out
end
-- what the screen may see of them: the half-time scores, and the full-time ones only when your match is over
function Season.scores(others,final)
	if not others then return nil end
	local out={round=others.round,rival=others.rival,final=final or nil,games={}}
	for i,g in ipairs(others.games) do
		local h,a=g.hh,g.ha
		if final then h,a=g.hg,g.ag end
		out.games[i]={home=g.home,away=g.away,hg=h,ag=a}
	end
	return out
end
-- others = Season.others from this same round, if it has been played already (nil, or another round's: played here)
function Season.finish(s,mode,r,lookup,simulate,others)
	local x,y=r.homeGoals,r.awayGoals -- yours first, theirs second
	if mode=="cup" then
		if s.cup>3 then return end
		s.cupResults=s.cupResults or {}
		-- level after extra time: penalties (r.pens, MatchEngine CUP). pf-pa = the shootout. (No r.pens = an older kind of match: replay)
		local pf,pa
		if x==y and r.pens and r.pens.won then
			pf,pa=0,0
			for _,k in ipairs(r.pens.home) do if k then pf=pf+1 end end
			for _,k in ipairs(r.pens.away) do if k then pa=pa+1 end end
		end
		s.cupResults[s.cup]={gf=x,ga=y,pf=pf,pa=pa}
		if x==y and not pf then s.news="Cup draw. Replay the tie." return end
		if pf then x,y=pf,pa end
		if x<y then s.cupOut=s.cup s.cup=4 s.news="Out of the FCG Cup. Try again next season." return end
		s.cup=s.cup+1
		if s.cup==4 then
			trophy(s,"FCG Cup") s.news="FCG Cup winners!"
			-- TROPHY PARTY (Mark, 21 Dec): the match screen throws the big celebration for this
			return {kind="cup",season=s.number,division=s.division,title="CUP WINNERS!",line="FCG Cup winners, season "..s.number}
		end
		s.news="Through to the next round!"
		return
	end
	local length=s.length or Season.ROUNDS
	local p=Season.pairings(s,s.round)
	if not p then return end
	local rows=s.tableRows
	if others and (others.round~=s.round or others.number~=s.number) then others=nil end
	s.results=s.results or {}
	s.results[s.round]={gf=x,ga=y}
	for i,pair in ipairs(p) do
		local a,b=rows[pair[1]],rows[pair[2]]
		local hx,hy
		if i==1 then
			if pair[1]==1 then hx,hy=x,y else hx,hy=y,x end
		elseif others and others.games[i-1] then
			hx,hy=others.games[i-1].hg,others.games[i-1].ag
		else
			local res=simulate(lookup(a.name),lookup(b.name))
			hx,hy=res.homeGoals,res.awayGoals
		end
		record(a,b,hx,hy)
		record(b,a,hy,hx)
	end
	s.round=s.round+1
	s.news="League table updated."
	local party
	if s.round==length+1 then
		s.paid=s.number
		for place,row in ipairs(Season.ranking(s)) do
			if row==rows[1] then
				if place==1 then trophy(s,"Division "..s.division.." champions") end
				s.place=place
				s.nextDivision=math.clamp(s.division+(place<=2 and -1 or place==6 and 1 or 0),1,3)
				s.news="Finished #"..place..". Next season: Division "..s.nextDivision..(s.cup<=3 and ". Play your last cup games first." or "")
				-- TROPHY PARTY (Mark, 21 Dec: "if you win the league... or if you go up the league, you get a big
				-- celebration"): champions of any division, or promoted (2nd outside Division 1)
				local up=s.nextDivision<s.division
				if place==1 then
					party={kind="champions",season=s.number,division=s.division,promoted=up or nil,title="CHAMPIONS!",
						line="Division "..s.division.." champions"..(up and ": up to Division "..s.nextDivision.."!" or "!")}
				elseif up then
					party={kind="promoted",season=s.number,division=s.division,promoted=true,title="PROMOTED!",
						line="Finished 2nd: up to Division "..s.nextDivision.."!"}
				end
				if party then
					party.reward=place==1 and Season.REWARDS[s.division] or Season.REWARDS.promoted
					party.line=party.line.."  You win a "..party.reward.name.."!"
				end
			end
		end
	end
	return party
end
function Season.advance(s)
	if s.round~=(s.length or Season.ROUNDS)+1 or s.cup<=3 then return false end
	local from,place=s.division,s.place
	if not place then -- a save from before s.place: the trophy list knows if he won it
		for _,t in ipairs(s.trophies) do if t=="Season "..s.number.."  /  Division "..from.." champions" then place=1 end end
	end
	s.division=s.nextDivision or s.division
	s.last={number=s.number,division=from,place=place,to=s.division}
	s.number=s.number+1
	s.round,s.cup,s.tableRows=1,1,{}
	s.v,s.length,s.results,s.cupResults,s.cupOut,s.nextDivision,s.place=Season.VERSION,Season.ROUNDS,{},{},nil,nil,nil
	local how=place and (place==1 and "you won Division "..from or "finished "..(({"1st","2nd","3rd"})[place] or place.."th").." in Division "..from) or "finished"
	s.news="Season "..(s.number-1)..": "..how..". "..(s.division<from and "PROMOTED: welcome to Division "..s.division.."!"
		or s.division>from and "Down to Division "..s.division..": win it back!" or "Another go at Division "..s.division..".")
	return true
end
-- A season from a save, made safe. Old saves (before the home-and-away fixtures) had a
-- 5-round season: one still running carries on into the new second half (its first 5
-- rounds were exactly the new first half); one already finished stays 5 rounds long so
-- START NEXT SEASON works as before.
function Season.clean(saved)
	if type(saved)~="table" then return Season.new() end
	local s=saved
	local function int(v,lo,hi,d)
		v=tonumber(v)
		if not v or v~=v then return d end
		return math.clamp(math.floor(v),lo,hi)
	end
	if s.v~=Season.VERSION then
		s.length=(tonumber(s.round)==6 and s.nextDivision~=nil) and 5 or Season.ROUNDS
		s.v=Season.VERSION
	end
	s.length=(s.length==5) and 5 or Season.ROUNDS
	s.division=int(s.division,1,3,3)
	s.number=int(s.number,1,1e9,1)
	s.round=int(s.round,1,s.length+1,1)
	s.cup=int(s.cup,1,4,1)
	s.youth=int(s.youth,0,1e9,0)
	s.paid=tonumber(s.paid) and int(s.paid,0,1e9,0) or nil
	s.place=tonumber(s.place) and int(s.place,1,6,nil) or nil
	s.last=nil -- (only for the screen, straight after a season)
	if type(s.tableRows)~="table" then s.tableRows={} s.round=1 end
	if #s.tableRows>0 and #s.tableRows~=6 then s.tableRows={} s.round=1 end
	if type(s.trophies)~="table" then s.trophies={} end
	if type(s.news)~="string" then s.news="" end
	local function cleanResults(t,max)
		local out={}
		if type(t)=="table" then
			for i=1,max do
				local r=t[i]
				if type(r)=="table" and tonumber(r.gf) and tonumber(r.ga) then out[i]={gf=math.floor(tonumber(r.gf)),ga=math.floor(tonumber(r.ga)),
					pf=tonumber(r.pf) and tonumber(r.pa) and math.floor(tonumber(r.pf)) or nil,pa=tonumber(r.pf) and tonumber(r.pa) and math.floor(tonumber(r.pa)) or nil} end
			end
		end
		return out
	end
	s.results=cleanResults(s.results,s.length)
	s.cupResults=cleanResults(s.cupResults,3)
	s.cupOut=s.cup==4 and tonumber(s.cupOut) and int(s.cupOut,1,3,nil) or nil
	if s.round==s.length+1 then
		s.nextDivision=int(s.nextDivision,1,3,s.division)
	else
		s.nextDivision=nil
	end
	return s
end
function Season.daily(profile,action,day)
	local s=profile.season
	if not s.daily or s.daily.day~=day then s.daily={day=day,played=0,goals=0,opened=0} end
	local d=s.daily
	-- The old Daily Challenge (2 matches, 3 goals, a pack: +25 coins + a pack) was retired in Dec 2026:
	-- Daily Missions (Missions module) cover the same ground. Kept as a no-op so old calls are harmless.
end
return Season
