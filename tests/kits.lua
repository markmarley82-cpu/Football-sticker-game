-- KIT CHOICES (Mark, 27 Dec: "very few choices at the very start"): what a brand new club can pick, and that it all draws.
local D=dofile("FootballData.lua")
assert(#D.kitPalette==#D.kitColours,"a name for every colour")
-- the old numbers never move (saves hold them), and only the four star colours need the pass
assert(D.kitColours[1]=="Teal" and D.kitColours[12]=="Forest" and D.kitColours[17]=="Pink","colours keep their numbers")
local paid=0
for i,name in ipairs(D.kitColours) do
	local star=name:find("★",1,true)~=nil
	assert(star==not D.kitColourFree(i),name.." is free or it isn't")
	if star then paid=paid+1 end
end
assert(paid==4,"four shop colours: "..paid)
assert(#D.FREE_KIT_LIST==#D.kitPalette-4 and #D.FREE_KIT_LIST>=20,"plenty of free colours: "..#D.FREE_KIT_LIST)
assert(#D.KIT_COLOUR_LIST==#D.kitPalette,"the designer shows them all")
for i=1,#D.FREE_KIT_LIST do assert(D.KIT_COLOUR_LIST[i]==D.FREE_KIT_LIST[i] and D.kitColourFree(D.FREE_KIT_LIST[i]),"free ones first") end
-- no two free colours you couldn't tell apart
for i,a in ipairs(D.FREE_KIT_LIST) do for j=i+1,#D.FREE_KIT_LIST do
	local x,y=D.kitPalette[a],D.kitPalette[D.FREE_KIT_LIST[j]]
	local far=math.abs(x[1]-y[1])+math.abs(x[2]-y[2])+math.abs(x[3]-y[3])
	assert(far>=60,D.kitColours[a].." looks like "..D.kitColours[D.FREE_KIT_LIST[j]]..": "..far)
end end
-- every pattern is on a page once, eight to a page, and draws something on the shirt
local seen,n={},0
for _,group in ipairs(D.KIT_PATTERN_GROUPS) do
	assert(#group.list==8,group.name.." has eight")
	for _,id in ipairs(group.list) do
		assert(D.kitPatterns[id] and not seen[id],group.name.." "..id)
		seen[id]=true n=n+1
		local panels=D.strip({kits={home=D.style().kits.home}},"home") and D.kitPanels(D.kitPatterns[id])
		assert(D.kitPatterns[id]=="plain" or #panels>0,D.kitPatterns[id].." draws nothing")
	end
end
assert(n==#D.kitPatterns,"every pattern is on a page: "..n)
-- the ready-made kits: whole pages, free, all different, the pattern shows up, and they come back from a save as they were
assert(#D.STARTER_KITS%8==0 and #D.STARTER_KITS>=24,"pages of eight")
local kits={}
for i,k in ipairs(D.STARTER_KITS) do
	for c=1,3 do assert(D.kitPalette[k[c]] and D.kitColourFree(k[c]),"kit "..i.." is free") end
	assert(D.kitPatterns[k[4]] and k[1]~=k[2],"kit "..i)
	local key=table.concat(k," ")
	assert(not kits[key],"twice: "..key) kits[key]=true
	local s=D.style({kits={home={shirt=k[1],sleeves=k[1],socks=k[1],trim=k[2],shorts=k[3],pattern=k[4]}}}).kits.home
	assert(s.shirt==k[1] and s.trim==k[2] and s.shorts==k[3] and s.pattern==k[4],"kit "..i.." loads")
end
-- opponents' change shirts are the ones they always had
for a in ipairs(D.kitPalette) do
	local mine=D.style() mine.kits.home.shirt=a mine.kits.away.shirt=a
	for _,club in ipairs(D.CLUBS) do
		local ours,theirs=D.matchStrips(mine,club,true)
		assert(ours.shirt==D.kitPalette[a],"your own shirt never changes")
		local far=0 for q=1,3 do far=far+math.abs(ours.shirt[q]-theirs.shirt[q]) end
		assert(far>=135,club.name.." against "..D.kitColours[a]..": "..far)
	end
end
print("PASS kit choices: "..#D.FREE_KIT_LIST.." free colours, "..n.." patterns on "..#D.KIT_PATTERN_GROUPS.." pages, "..#D.STARTER_KITS.." ready-made kits")
