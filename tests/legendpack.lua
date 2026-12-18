-- LEGENDARY PACK on the real StickerServer with in-memory mocks (same stand-ins as tests/playermanager.lua):
-- coins only, blocked without randomOk, saved, opened with the 4-star promise, gold stars after.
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
return {load=loadProfile,save=saveProfile,p=profiles,pack=OpenPackRemote.OnServerInvoke,buy=BuyPackRemote.OnServerInvoke,state=stateFor}
]]))()
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local p={Name="Kid",DisplayName="Kid",UserId=31}
people[31]=p
api.p[p]=api.load(p)
local pr=api.p[p]
ok(pr.legendPacks==0,"new save: 0 legendary packs")
local s=api.state(pr)
ok(s.legendPacks==0 and s.legendPrice==3500,"state sends legendPacks and the price")
-- not allowed where paid random items are restricted (randomOk false by default)
pr.coins=5000
ok(api.buy(p,"legend")==nil and pr.coins==5000 and pr.legendPacks==0,"blocked without randomOk")
pr.randomOk=true
pr.coins=3499
ok(api.buy(p,"legend")==nil and pr.coins==3499 and pr.legendPacks==0,"3499 coins: refused")
ok(api.pack(p,"legend")==nil,"no legendary pack to open")
pr.coins=8000
local st=api.buy(p,"legend")
ok(st and pr.coins==4500 and pr.legendPacks==1 and st.legendPacks==1,"bought: 8000 -> 4500, 1 legendary pack")
ok(api.buy(p,"legend") and pr.coins==1000 and pr.legendPacks==2,"second: 1000 left")
ok(api.buy(p,"legend")==nil and pr.coins==1000,"third refused at 1000")
-- the normal pack button is untouched
local packs0=pr.packs
ok(api.buy(p) and pr.coins==850 and pr.packs==packs0+1 and pr.legendPacks==2,"normal BUY A PACK 150 coins")
-- saved and loaded
ok(api.save(p,pr)~=false,"saved")
local again=api.load(p)
ok(again.legendPacks==2 and again.coins==850,"legendPacks and coins come back after loading")
api.p[p]=again
pr=again
-- old save with no legendPacks field
store["player_31"].legendPacks=nil
ok(api.load(p).legendPacks==0,"old save: 0")
store["player_31"].legendPacks=-4
ok(api.load(p).legendPacks==0,"bad save: 0")
-- open: 5 cards, at least one 4-star+, normal packs not used
local before=pr.packs
local r=api.pack(p,"legend")
ok(r and #r.cards==5 and r.legend==true and pr.legendPacks==1 and pr.packs==before,"opened one legendary, normal packs untouched")
-- many packs: promise kept, cards land in the album, shiny about 1 in 5
local shiny,cards,stars=0,0,{}
for i=1,4000 do
	pr.legendPacks=1
	local before={}
	local res=api.pack(p,"legend")
	ok(res and #res.cards==5,"pack "..i)
	local best=0
	for _,c in ipairs(res.cards) do
		local e=D.BY_KEY[c.key]
		ok(e and not e.gold and not e.youth and not D.isMe(c.key),"pack card "..c.key)
		ok(pr.collection[c.key] and pr.collection[c.key].count>=1,"in the album")
		best=math.max(best,e.stars)
		cards+=1
		if c.shiny then shiny+=1 end
	end
	ok(best>=4,"4-star promise")
end
ok(math.abs(shiny/cards-0.20)<0.01,"shiny "..shiny/cards)
ok(pr.legendPacks==0 and api.pack(p,"legend")==nil,"none left: refused")
-- normal pack still opens normally, 'kind' rubbish = a normal pack
pr.packs=1
local n=api.pack(p,"rubbish")
ok(n and #n.cards==5 and not n.legend and pr.packs==0,"anything but 'legend' = a normal pack")
-- gold stars: a legendary pack that completes a page hands the gold star over
local club
for name,keys in pairs(D.CLUB_KEYS) do if D.gold[name] then club=name break end end
pr.collection={}
for _,k in ipairs(D.CLUB_KEYS[club]) do pr.collection[k]={count=1,shiny=0} end
pr.collection[D.CLUB_KEYS[club][1]]=nil
local missing=D.CLUB_KEYS[club][1]
local realPack=D.tierPack -- the server opens every pack level through Data.tierPack
D.tierPack=function() local e=D.BY_KEY[missing] return {e,e,e,e,e},false end
pr.legendPacks=1
local g=api.pack(p,"legend")
D.tierPack=realPack
ok(g and #g.gold>=1 and pr.collection[D.gold[club].key],"gold star after a legendary pack completes "..club)
print(string.format("PASS legendary pack server: %d checks, 4000 packs, shiny %.3f",checks,shiny/cards))
