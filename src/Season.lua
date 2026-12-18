-- ServerScriptService. No client-supplied scores or progress.
local Season={}
function Season.new()
	return {division=3,number=1,round=1,cup=1,tableRows={},trophies={},youth=0,news="Win promotion by finishing in the top two."}
end
local schedule={{2,3,6,4,5},{3,4,2,5,6},{4,5,3,6,2},{5,6,4,2,3},{6,2,5,3,4}}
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
function Season.fixture(s,mode,clubs)
	if mode=="league" and schedule[s.round] then return s.tableRows[schedule[s.round][1]].name end
	if mode=="cup" and s.cup<=3 then return clubs[1+(s.number*13+s.cup*7)%#clubs].name end
end
local function trophy(s,label)
	table.insert(s.trophies,1,"Season "..s.number.."  /  "..label)
	if #s.trophies>50 then table.remove(s.trophies) end
end
function Season.finish(s,mode,r,lookup,simulate)
	local x,y=r.homeGoals,r.awayGoals
	if mode=="cup" then
		if x==y then s.news="Cup draw. Replay the tie." return end
		if x<y then s.cup=4 s.news="Out of the cup. Try again next season." return end
		s.cup=s.cup+1
		if s.cup==4 then trophy(s,"FCG Cup") s.news="FCG Cup winners!" else s.news="Through to the next round!" end
		return
	end
	local f=schedule[s.round]
	local rows=s.tableRows
	for i=1,5,2 do
		local a,b=rows[i==1 and 1 or f[i-1]],rows[f[i]]
		if i>1 then
			local res=simulate(lookup(a.name),lookup(b.name))
			x,y=res.homeGoals,res.awayGoals
		end
		record(a,b,x,y)
		record(b,a,y,x)
	end
	s.round=s.round+1
	s.news="League table updated."
	if s.round==6 then
		for place,row in ipairs(Season.ranking(s)) do
			if row==rows[1] then
				if place==1 then trophy(s,"Division "..s.division.." champions") end
				s.nextDivision=math.clamp(s.division+(place<=2 and -1 or place==6 and 1 or 0),1,3)
				s.news="Finished #"..place..". Next season: Division "..s.nextDivision
			end
		end
	end
end
function Season.advance(s)
	if s.round~=6 or s.cup<=3 then return false end
	s.division=s.nextDivision
	s.number=s.number+1
	s.round,s.cup,s.tableRows=1,1,{}
	s.news="New season. Top two go up, last goes down."
	return true
end
function Season.daily(profile,action,day)
	local s=profile.season
	if not s.daily or s.daily.day~=day then s.daily={day=day,played=0,goals=0,opened=0} end
	local d=s.daily
	if action then
		if action=="pack" then d.opened=1 else d.played=math.min(2,d.played+1) d.goals=math.min(3,d.goals+action) end
		if not d.claimed and d.played>=2 and d.goals>=3 and d.opened>0 then
			d.claimed=true
			profile.packs=profile.packs+1
			profile.coins=profile.coins+25
			s.news="Daily challenge complete! +1 pack and 25 coins."
		end
	end
end
return Season
