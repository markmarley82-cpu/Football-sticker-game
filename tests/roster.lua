-- Roster checks: every club and sticker in FootballData hangs together.
-- Run by tests/check.sh. No Roblox needed (StadiumBuilder gets tiny stand-ins).
math.clamp=function(x,a,b)return math.min(b,math.max(a,x))end
local warnings={}
warn=function(m) table.insert(warnings,m) end
local D=dofile('FootballData.lua')
assert(#warnings==0,"FootballData warned: "..tostring(warnings[1]))
local C=dofile('ClubCrests.lua')
local S=dofile('Season.lua')
-- StadiumBuilder only needs ReplicatedStorage at load time
local storage={FindFirstChild=function() return nil end,WaitForChild=function() return nil end}
game={GetService=function() return storage end}
local function v(x,y,z) return {X=x,Y=y,Z=z} end
Vector3={new=v} Color3={fromRGB=v,new=v} Vector2={new=v} UDim2={fromScale=v,fromOffset=v}
CFrame={new=v,Angles=v}
Enum=setmetatable({},{__index=function() return {} end})
require=function() return nil end
local B=dofile('StadiumBuilder.lua')

local LINES={GK=true,DEF=true,MID=true,FWD=true}
local clubNames,players,keys={}, 0, {}
local playerClub={} -- player name -> club (a name at two clubs is the same man twice)
for _,club in ipairs(D.CLUBS) do
	assert(not clubNames[club.name],"two clubs called "..club.name)
	clubNames[club.name]=true
	assert(B.VENUES[club.name],"no VENUES line for "..club.name)
	local cell=C.cells[club.name]
	assert(cell,"no crest cell for "..club.name)
	assert(club.kit and club.kit.shirt and club.kit.trim and club.kit.shorts,"kit for "..club.name)
	assert(D.parseFormation(club.formation),"formation for "..club.name)
	assert(#club.squad>=11,club.name.." has fewer than 11 players")
	local lines={GK=0,DEF=0,MID=0,FWD=0}
	for _,p in ipairs(club.squad) do
		local key=club.name.."|"..p.name
		assert(not keys[key],"duplicate key "..key)
		keys[key]=true
		assert(not playerClub[p.name],p.name.." is at "..tostring(playerClub[p.name]).." and "..club.name)
		playerClub[p.name]=club.name
		assert(LINES[p.pos],key.." bad line "..tostring(p.pos))
		lines[p.pos]+=1
		for _,stat in ipairs({"ovr","att","def","pas"}) do
			local v=p[stat]
			assert(type(v)=="number" and v>=1 and v<=99 and v==math.floor(v),key.." "..stat.." = "..tostring(v))
		end
		assert(D.BY_KEY[key] and D.BY_KEY[key].player==p,"no sticker for "..key)
		assert(p.role,"no role for "..key)
		players+=1
	end
	assert(lines.GK>=1 and lines.DEF>=3 and lines.MID>=3 and lines.FWD>=1,club.name.." can't field a side")
	assert(D.gold[club.name],"no gold star for "..club.name)
	assert(#D.CLUB_KEYS[club.name]==#club.squad,"album page size for "..club.name)
end
-- crest cells: one club per cell, on a 4x4 sheet of 256 squares
local used={}
for name,cell in pairs(C.cells) do
	assert(clubNames[name],"crest cell for a club that isn't in the game: "..name)
	local id=table.concat(cell,"-")
	assert(not used[id],"two clubs on crest cell "..id)
	used[id]=true
	assert(cell[2]%256==0 and cell[3]%256==0 and cell[2]<=768 and cell[3]<=768)
end
-- the hand-written positions (WHERE in FootballData): each name is a real sticker, and he ends up in that role
do
	local n,at=0,{}
	for _,club in ipairs(D.CLUBS) do for _,p in ipairs(club.squad) do at[club.name.."|"..p.name]=p end end
	for key,role in pairs(D.ROLE_OVERRIDES) do
		if key:sub(1,3)~="MY|" then
			n+=1
			assert(at[key],"a position for a sticker that isn't in the game: "..key)
			assert(at[key].role==role,key.." should be a "..role..", is a "..tostring(at[key].role))
		end
	end
	assert(n>1300,"only "..n.." positions set")
	for key,role in pairs({["Bayern Munchies|Harry Kaneine"]="ST",["Paris Saint-Germaine|Achraf Hakeemee"]="RB",["Barcelonely|Lamine Yummyal"]="RW",["Liverpuddle|Virgil van Dyke"]="CB"}) do assert(at[key].role==role,key) end
end
for name in pairs(B.VENUES) do assert(clubNames[name],"VENUES line for a club that isn't in the game: "..name) end

-- pack odds add up and match the draw
local total=0
for _,row in ipairs(D.packOdds()) do total+=row.chance end
assert(math.abs(total-1)<1e-9,"pack odds add to "..total)
local base={}
for _,e in ipairs(D.ALL) do if not e.edition then base[e.key]=e end end
local want,got={}, {}
for _,row in ipairs(D.packOdds()) do want[row.name]=row.chance end
math.randomseed(7)
local N=200000
for i=1,N do
	local e=D.packDraw(3)
	local name=e.edition or (e.stars.." STAR PLAYER")
	if not e.edition then -- (27 Dec) the kinds that go by your team's level
		for _,row in ipairs(D.packOdds()) do if row.lo and e.player.ovr>=row.lo and e.player.ovr<=row.hi then name=row.name end end
	end
	assert(want[name],name.." drawn but not on the odds screen")
	assert(e.edition==nil or e.edition=="LEGEND" or e.edition=="TEAM OF THE WEEK","pack gave "..e.key)
	if not e.edition then assert(base[e.key]) end
	got[name]=(got[name] or 0)+1
end
for name,chance in pairs(want) do
	local seen=(got[name] or 0)/N
	assert(math.abs(seen-chance)<0.004,name.." drawn "..seen.." but odds say "..chance)
end

-- LEGENDARY PACK: legendOdds add up and match legendDraw card by card (200,000 cards),
-- every pack keeps the 4-star promise, and the swap happens as often as the screen says
local function kindOf(e)
	assert(e.edition==nil or e.edition=="LEGEND" or e.edition=="TEAM OF THE WEEK","legendary pack gave "..e.key)
	if not e.edition then assert(base[e.key],"not a pack card "..e.key) end
	return e.edition or (e.stars.." STAR PLAYER")
end
for _,week in ipairs({3,7}) do
	local rows=D.legendOdds(week)
	local lt=0
	for _,row in ipairs(rows) do lt+=row.chance assert(math.abs(row.plain+row.shiny-row.chance)<1e-12) end
	assert(math.abs(lt-1)<1e-9,"legend odds add to "..lt)
	local tt=0
	for _,row in ipairs(rows.top) do tt+=row.chance end
	assert(math.abs(tt-1)<1e-9,"swap odds add to "..tt)
	local lwant,lgot={},{}
	for _,row in ipairs(rows) do lwant[row.name]=row.chance end
	math.randomseed(11+week)
	for i=1,N do
		local e=D.legendDraw(week)
		local k=kindOf(e)
		assert(k=="LEGEND" or k=="TEAM OF THE WEEK" or e.stars>=3,"below 3 stars: "..e.key)
		lgot[k]=(lgot[k] or 0)+1
	end
	for name in pairs(lgot) do assert(lwant[name],"drawn but not on the odds screen: "..name) end
	local worst=0
	for name,chance in pairs(lwant) do
		local seen=(lgot[name] or 0)/N
		worst=math.max(worst,math.abs(seen-chance))
		assert(math.abs(seen-chance)<0.004,"legend "..name.." drawn "..seen.." but odds say "..chance)
	end
	-- whole packs: the promise and how often the last card is swapped
	local packsN,swaps,topGot=N/5,0,{}
	local twant={}
	for _,row in ipairs(rows.top) do twant[row.name]=row.chance end
	for i=1,packsN do
		local cards,swapped=D.legendPack(week,5)
		assert(#cards==5)
		local best=0
		for _,e in ipairs(cards) do kindOf(e) best=math.max(best,e.stars) end
		assert(best>=4,"pack without a 4-star or better")
		if swapped then
			swaps+=1
			local k=kindOf(cards[5])
			assert(twant[k],"swapped-in card isn't 4 or 5 star: "..k)
			topGot[k]=(topGot[k] or 0)+1
		end
	end
	assert(math.abs(swaps/packsN-rows.swap)<0.002,"swap rate "..swaps/packsN.." but odds say "..rows.swap)
	-- the swapped-in card on its own, many times
	local tg={}
	for i=1,N/2 do local k=kindOf(D.legendTopDraw()) assert(twant[k],"swap gave "..k) tg[k]=(tg[k] or 0)+1 end
	for name,chance in pairs(twant) do
		assert(math.abs((tg[name] or 0)/(N/2)-chance)<0.006,"swapped "..name.." "..(tg[name] or 0)/(N/2))
	end
	print(string.format("PASS legendary odds week %d: %d cards within %.4f, swap %.4f (odds %.4f) in %d packs",week,N,worst,swaps/packsN,rows.swap,packsN))
end
assert(D.LEGEND_SHINY_CHANCE==0.20)

-- season: three divisions, five different clubs each, for several seasons,
-- and every club turns up in some division sooner or later
local inSeason={}
for division=1,3 do
	for number=1,40 do
		local s=S.new()
		s.division,s.number=division,number
		S.setup(s,D.CLUBS,"Home")
		local seen={}
		for i=2,6 do
			local n=s.tableRows[i].name
			assert(clubNames[n] and not seen[n],"season table "..division.."/"..number)
			seen[n]=true
			inSeason[n]=true
		end
	end
end
for name in pairs(clubNames) do assert(inSeason[name],name.." never plays in a season") end

local count=0 for _ in pairs(clubNames) do count+=1 end
print("PASS roster",count,"clubs",players,"stickers",#D.ALL,"cards incl. specials")
