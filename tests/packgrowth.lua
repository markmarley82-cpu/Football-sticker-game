-- PACKS BY YOUR TEAM'S LEVEL, whole careers (Mark, 27 Dec: "You must be able to become the best without spending any
-- money"): kids who never pay play real season fixtures through the real server, open what they earn and buy, and put
-- the good ones in. Same stand-ins as tests/packtiers.lua. No missions, streak, market or stalls: the hard way.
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
return {load=loadProfile,p=profiles,pack=OpenPackRemote.OnServerInvoke,buy=BuyPackRemote.OnServerInvoke,team=SetTeamRemote.OnServerInvoke,strength=strength,myTeam=myTeamForMatch,fair=FAIR_PAY,
 match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local strongest=0
for _,r in pairs(api.fair.ratings) do strongest=math.max(strongest,r) end

-- 1. no dead ends: at any level every pack can hold somebody better than your team, and a dearer pack is always better for
-- 5-stars and the specials (from the odds the screen shows)
local STARS={}
for _,e in ipairs(D.ALL) do if not e.edition then STARS[e.player.ovr]=STARS[e.player.ovr] or 0 STARS[e.player.ovr]+=1 end end
for level=60,92 do
	local last=0
	for _,tier in ipairs(D.PACK_TIERS) do
		local better,great=0,0 -- a card better than your team; a 5-star, LEGEND, TEAM OF THE WEEK or CLASSIC
		for _,r in ipairs(D.tierOdds(tier.id,3,level)) do
			if r.lo then
				for ovr=r.lo,r.hi do
					local chance=(STARS[ovr] or 0)*r.each
					if ovr>level then better+=chance end
					if ovr>=86 then great+=chance end
				end
			elseif r.name=="LEGEND" or r.name=="CLASSIC" or r.name=="TEAM OF THE WEEK" then
				better+=r.chance great+=r.chance
			elseif r.name=="5 STAR PLAYER" then better+=r.chance great+=r.chance end
		end
		ok(better>=0.025,tier.id.." can still help a team of "..level)
		local pack=1-(1-great)^5
		ok(great>last*1.2,tier.id.." has a better chance of a great player than the cheaper pack at "..level..": "..great.." v "..last)
		if level==74 or level==86 then print(string.format("team %d, %s: a great player in %.0f%% of packs",level,tier.id,pack*100)) end
		last=great
	end
end
print("PASS no dead ends: every pack can help at every level, and a dearer pack always has the better chance")

-- 2. careers. sold=false: a country where only the MATCHDAY PACK is sold
local realPrint=print
local function career(seed,matches,sold)
	math.randomseed(seed)
	local kid={Name="Kid",DisplayName="Kid",UserId=900+seed,Parent=true} people[kid.UserId]=kid
	print=function() end
	api.p[kid]=api.load(kid)
	print=realPrint
	local pr=api.p[kid] pr.randomOk=sold
	local out={at={},packs=0,division=3,champion=false}
	local function rating() -- the best eleven he owns, everyone fit
		local f,i,s=pr.fitness,pr.injuries,pr.suspended pr.fitness,pr.injuries,pr.suspended={},{},{}
		api.team(kid,"4-4-2")
		local r=api.strength(api.myTeam(pr).lineup)
		pr.fitness,pr.injuries,pr.suspended=f,i,s
		return r
	end
	local function openAll()
		for _,tier in ipairs(D.PACK_TIERS) do
			while pr[tier.save]>0 do
				local r=api.pack(kid,tier.id)
				out.packs+=1
				if r.fits then api.team(kid,r.fits.formation,r.fits.slots) end
			end
		end
	end
	openAll()
	local now=rating()
	out.at[0]=now
	for n=1,matches do
		t+=240 T+=240 -- about 15 matches an hour
		if n%15==0 then pr.packs+=1 end -- the free pack for every hour played
		api.team(kid,"4-4-2")
		local res=api.match(kid,"","next")
		for _=1,200 do
			if res.coinsEarned~=nil then break end
			if res.pendingShot then res=api.shot(kid,nil) elseif res.halfTime then res=api.half(kid,{}) else res=api.on(kid) end
		end
		ok(res.coinsEarned~=nil,"the match finished")
		openAll()
		now=rating()
		-- cheap packs while they help, then save up for the dearer ones
		local id=(not sold or now<79) and "normal" or now<82 and "silver" or "gold"
		while api.buy(kid,id) do openAll() now=rating() end
		if n%50==0 then out.at[n]=now end
		out.last=n
		out.division=math.min(out.division,pr.season.division)
		for _,x in ipairs(pr.season.trophies) do if string.find(x,"Division 1 champions",1,true) then out.champion=true end end
		if now>=strongest then out.best,out.at[n]=n,now break end -- there: stop (keeps the test quick)
	end
	ok(next(pr.paid or {})==nil,"never paid")
	return out
end
for _,sold in ipairs({true,false}) do
	local r=career(sold and 1 or 3,300,sold)
	local steps={}
	for n=0,r.last do if r.at[n] then steps[#steps+1]=string.format("%d: %.1f",n,r.at[n]) end end
	print(string.format("%s, team after so many matches: %s; %d packs, Division %d%s",sold and "a kid" or "a kid with only MATCHDAY PACKS",
		table.concat(steps,", "),r.packs,r.division,r.champion and ", champions of Division 1" or ""))
	ok(r.at[0]<78,"starts as a wee club") -- (76 until your own player started at 75, 27 Dec)
	ok(r.best~=nil,"as good as the strongest club in the game within 300 matches")
	ok(r.best>=30,"but not straight away: "..r.best)
	ok((r.at[50] or 99)>r.at[0]+4,"clearly better after 50 matches")
	for n=50,r.last,50 do ok(not r.at[n] or r.at[n]>=r.at[n-50]-0.5,"never slides back ("..n..")") end
	ok(r.division<=2,"went up a division")
end
print(string.format("PASS pack growth: %d checks",checks))
