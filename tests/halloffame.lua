-- HALL OF FAME (src/HallOfFame.lua): counting, whole-game boards in (mock) OrderedDataStores, plaque words, the
-- building (frames, lights, plaques, statue) with Roblox stand-ins, and the real StickerServer counting and saving it.
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(77)
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end

------------------------------------------------------------
-- part 1: the module with Roblox stand-ins
------------------------------------------------------------
local vm={}
local function vec(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},vm) end
vm.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vm.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vm.__mul=function(a,b) if type(a)=="number" then a,b=b,a end return vec(a.X*b,a.Y*b,a.Z*b) end
vm.__unm=function(a) return vec(-a.X,-a.Y,-a.Z) end
local cm={}
local function cfr(p,look) return setmetatable({Position=p,look=look or vec(0,0,-1)},cm) end
cm.__add=function(a,b) return cfr(a.Position+b,a.look) end
cm.__mul=function(a,b)
 if getmetatable(b)==cm then return cfr(a.Position+b.Position,a.look) end
 return a.Position+b
end
cm.__index={VectorToWorldSpace=function(_,v) return v end}
Vector3={new=vec}
CFrame={new=function(x,y,z) if type(x)=="table" then return cfr(x) end return cfr(vec(x,y,z)) end,
 lookAt=function(at,target) return cfr(at,target-at) end}
Color3={fromRGB=function(r,g,b) return {r,g,b} end}
UDim2={fromScale=function(x,y) return {x,y} end}
Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,j) return k.."."..j end}) end})
local made={}
local CLASSES={Part="BasePart",MeshPart="BasePart"}
Instance={new=function(kind)
 local o={ClassName=kind,Name=kind,attrs={}}
 table.insert(made,o)
 function o:IsA(c) return c==kind or CLASSES[kind]==c end
 function o:SetAttribute(k,v) self.attrs[k]=v end
 function o:GetAttribute(k) return self.attrs[k] end
 function o:GetChildren() local l={} for _,x in ipairs(made) do if x.Parent==self and not x.dead then table.insert(l,x) end end return l end
 function o:FindFirstChild(n) for _,x in ipairs(made) do if x.Parent==self and x.Name==n and not x.dead then return x end end end
 function o:FindFirstChildOfClass(c) for _,x in ipairs(made) do if x.Parent==self and x.ClassName==c and not x.dead then return x end end end
 function o:GetDescendants() local l={} for _,x in ipairs(made) do local p=x.Parent while p do if p==self then if not x.dead then table.insert(l,x) end break end p=p.Parent end end return l end
 function o:Destroy() self.dead=true self.Parent=nil for _,x in ipairs(self:GetDescendants()) do x.dead=true end end
 -- (as Roblox does it: a loose model's parts aren't joined up yet, so it only measures right once it has a Parent)
 function o:GetBoundingBox() local k=(self.scale or 1)/2.2*(self.Parent and 1 or 3) local p=self.pivot and self.pivot.Position or vec(0,0,0) return cfr(vec(p.X,p.Y-.5,p.Z)),vec(4,(self.tall or 11)*k,2) end
 function o:GetScale() return self.scale or 1 end
 function o:GetPivot() return self.pivot or cfr(vec(0,0,0)) end
 function o:PivotTo(c) self.pivot=c end
 function o:ScaleTo(n) self.scale=n end
 return o
end}
local now=1000
local H=dofile('HallOfFame.lua')
local function orderedStores()
 local stores,named={},{}
 local writes=0
 local DSS={}
 function DSS:GetOrderedDataStore(name,scope)
  local k=name.."/"..scope
  if not stores[k] then
   local s={data={}}
   function s:SetAsync(key,v) assert(type(v)=="number" and v%1==0,"whole numbers only") writes+=1 self.data[key]=v end
   function s:GetSortedAsync(asc,n)
    local l={} for key,v in pairs(self.data) do table.insert(l,{key=key,value=v}) end
    table.sort(l,function(a,b) if a.value~=b.value then return a.value>b.value end return a.key<b.key end)
    while #l>n do table.remove(l) end
    return {GetCurrentPage=function() return l end}
   end
   stores[k]=s
  end
  return stores[k]
 end
 function DSS:GetDataStore(name)
  if not named[name] then
   local s={data={}}
   function s:SetAsync(k,v) writes+=1 self.data[k]=v end
   function s:GetAsync(k) return self.data[k] end
   named[name]=s
  end
  return named[name]
 end
 return DSS,stores,named,function() return writes end
end
local DSS,stores,named,writes=orderedStores()
local names={[11]="Markiepoo9009",[12]="Matthewpoo9009",[13]="JohnathonClothingFan",[14]="Fourth"}
local warned={}
H.init({DataStoreService=DSS,Players={GetNameFromUserIdAsync=function(_,id) return names[id] or error("no such user") end,
 CreateHumanoidModelFromUserId=function(_,id)
  local m=Instance.new("Model") m.Name="Avatar"..id
  for _,c in ipairs({"Part","MeshPart","Shirt","BodyColors","Decal"}) do local x=Instance.new(c) x.Parent=m x.Color={1,1,1} x.TextureID="tex" end
  local h=Instance.new("Humanoid") h.Parent=m
  return m
 end},warn=function(m) table.insert(warned,m) end,now=function() return now end})

-- clean: fresh and bad saves
local h=H.clean(nil)
ok(h.cleanSheets==0 and h.bestTeam==0 and next(h.goals)==nil,"fresh hall")
h=H.clean({goals={["A|b"]=5,["A|c"]=-2,[7]=3,["A|d"]="x",[string.rep("k",70)]=4},cleanSheets=-4,bestTeam=150})
ok(h.goals["A|b"]==5 and h.goals["A|c"]==nil and h.goals[7]==nil and h.goals["A|d"]==nil,"bad goal rows dropped")
ok(h.cleanSheets==0 and h.bestTeam==99 and h.games==0 and h.wins==0,"numbers clamped")
ok(H.clean({games=5,wins=9}).wins==5,"wins never more than games")
ok(H.clean("rubbish").cleanSheets==0,"rubbish save")

-- counting and values
local D=dofile('FootballData.lua')
local k1,k2=D.ALL[1].key,D.ALL[2].key
local prof={clubName="Mark's FC",record={played=0,won=0},season={trophies={"Season 1 / Division 3"}},trophies={serverCups=2,championsLeagues=1}}
H.record(prof,{[k1]=2},0,74.6,2)
H.record(prof,{[k1]=1,[k2]=2},3,71,3)
H.record(prof,{[k2]=2},0,80.2,2)
ok(prof.hall.goals[k1]==3 and prof.hall.goals[k2]==4 and prof.hall.cleanSheets==2 and prof.hall.bestTeam==80,"counted: goals, clean sheets, best XI")
local vals,scorer=H.values(prof,D)
ok(vals.scorer==4 and scorer==D.ALL[2].player.name,"top scorer is the best single player")
ok(vals.team==80 and vals.trophies==4 and vals.games==3 and vals.cleansheets==2 and vals.wins==2,"six numbers")

-- submit: only changed numbers, at most once a minute, info once
ok(H.submit(11,prof,D),"first submit writes")
local w1=writes()
ok(w1==7,"6 boards + info written: "..w1)
ok(stores["HallOfFame_v3/scorer"].data["11"]==4 and stores["HallOfFame_v3/wins"].data["11"]==2,"values in the ordered stores")
ok(named["HallOfFameInfo_v3"].data.u11.club=="Mark's FC" and named["HallOfFameInfo_v3"].data.u11.scorer==scorer,"info: club and scorer")
H.record(prof,{},2,70,3)
ok(not H.submit(11,prof,D),"not again within a minute")
now+=61
ok(H.submit(11,prof,D) and writes()-w1==2,"only games and wins written: "..(writes()-w1))
ok(not H.submit(0,prof,D) and not H.submit("11",prof,D),"bad ids refused")

-- three more managers; read the top three
local function manager(id,won,played,goals)
 local p={clubName="Club "..id}
 for i=1,played do H.record(p,i==1 and {[k1]=goals} or {},1,60+id,i<=won and 2 or 0) end
 H.submit(id,p,D,true)
end
manager(12,9,12,10) manager(13,5,6,1) manager(14,1,20,0)
local boards=H.read(true)
ok(#boards.wins==3 and boards.wins[1].id==12 and boards.wins[2].id==13 and boards.wins[3].id==11,"wins board top three in order")
ok(boards.wins[1].name=="Matthewpoo9009" and boards.wins[1].club=="Club 12","names and clubs")
ok(boards.games[1].id==14 and boards.games[1].value==20,"most games")
ok(boards.scorer[1].id==12 and boards.scorer[1].scorer==D.ALL[1].player.name,"top scorer board names the player")
ok(H.read()==boards,"cached")
ok(H.line(H.BOARDS[1],boards.scorer[1],1):find("10 GOALS %("),"plaque line: "..H.line(H.BOARDS[1],boards.scorer[1],1))
ok(H.line(H.BOARDS[6],nil,1)=="BE THE FIRST!" and H.line(H.BOARDS[6],nil,2)=="","empty places")

-- the building
local root=Instance.new("Folder")
local hall=H.build(root)
ok(hall.Parent==root and hall.Name=="HallOfFame","hall built")
local count,class={},{}
for _,x in ipairs(hall:GetDescendants()) do class[x.ClassName]=(class[x.ClassName] or 0)+1 count[x.Name]=(count[x.Name] or 0)+1 end
ok(count.First==5 and count.Second==5 and count.Third==5,"15 frames on 5 boards")
ok(class.SpotLight==7 and class.PointLight==3,"spotlights on every board and the statue, ceiling lights: "..tostring(class.SpotLight))
ok(count.Photo==15 and count.GoldFrame==15,"every frame has a photo and a gold edge")
for _,b in ipairs(H.BOARDS) do
 if not b.statue then ok(hall:FindFirstChild("Board_"..b.id),"board "..b.id) end
end
ok(hall:FindFirstChild("StatuePlinth") and hall:GetAttribute("StatueAt"),"statue plinth")
for _,x in ipairs(hall:GetDescendants()) do if x:IsA("BasePart") then ok(x.Anchored==true,"anchored "..x.Name) end end

-- fill it in
local statues=0
local function makeStatue(id) statues+=1 return H.statue(id) end
H.show(hall,boards,makeStatue)
local sb=hall:FindFirstChild("Board_scorer")
local pic=sb:FindFirstChild("First"):FindFirstChild("Canvas"):FindFirstChild("Photo"):FindFirstChild("Picture")
ok(pic.Image=="rbxthumb://type=AvatarHeadShot&id=12&w=420&h=420","number 1's avatar photo")
local plaque=sb:FindFirstChild("Plaque"):FindFirstChild("Plaque"):FindFirstChild("Text").Text
ok(plaque:find("1%. Matthewpoo9009") and plaque:find("\n2%. ") and plaque:find("\n3%. "),"plaque has three lines: "..plaque)
local statue=hall:FindFirstChild("Statue")
ok(statue and statues==1 and hall:GetAttribute("StatueOf")==12,"statue of the best player")
ok(statue.scale==2.2 and statue.pivot,"statue scaled and placed")
local function feet(s) local c,z=s:GetBoundingBox() return c.Position.Y-z.Y/2,c.Position.Y+z.Y/2 end
local low,high=feet(statue) ok(math.abs(low-hall:GetAttribute("StatueAt").Y)<.01 and high<21,"his feet are on the plinth and his head's under the roof: "..low.." "..high)
for _,x in ipairs(statue:GetDescendants()) do
 if x:IsA("BasePart") then ok(x.Anchored and x.Color==hall:FindFirstChild("PlinthTrim").Color and x.Material=="Material.Foil","gold, anchored") end
 ok(not (x.ClassName=="Shirt" or x.ClassName=="BodyColors" or x.ClassName=="Decal"),"clothes and colours off: "..x.ClassName)
 if x.ClassName=="MeshPart" then ok(x.TextureID=="","no texture") end
end
ok(hall:FindFirstChild("StatuePlaque"):FindFirstChild("Plaque"):FindFirstChild("Text").Text:find("Matthewpoo9009  %-  9 WINS"),"statue plaque")
H.show(hall,boards,makeStatue)
ok(statues==1,"same best player: statue kept")
-- a new number 1
manager(13,30,40,0)
H.show(hall,H.read(true),makeStatue)
ok(statues==2 and hall:GetAttribute("StatueOf")==13 and statue.dead,"new best player: new statue, old one gone")
-- Roblox didn't answer: no statue now, and it's tried again next time; a very tall hat still fits under the roof
hall:SetAttribute("StatueOf",99) H.show(hall,H.read(true),function() end)
ok(not hall:FindFirstChild("Statue") and hall:GetAttribute("StatueOf")==nil,"no answer: no statue yet")
H.show(hall,H.read(true),function(id) local s=H.statue(id) s.tall=30 return s end)
local l2,h2=feet(hall:FindFirstChild("Statue")) ok(math.abs(l2-hall:GetAttribute("StatueAt").Y)<.01 and h2<21,"tall hat: "..h2)
-- an empty hall
local empty=H.build(root)
H.show(empty,{},makeStatue)
local ep=empty:FindFirstChild("Board_team"):FindFirstChild("First"):FindFirstChild("Canvas"):FindFirstChild("Photo")
ok(ep:FindFirstChild("Picture").Image=="" and ep:FindFirstChild("Empty").Visible==true,"empty frame shows ?")
ok(empty:FindFirstChild("Board_team"):FindFirstChild("Plaque"):FindFirstChild("Plaque"):FindFirstChild("Text").Text=="BE THE FIRST!","empty plaque")
ok(not empty:FindFirstChild("Statue"),"no statue yet")
-- failures: a store that errors, a user with no name
local bad={GetOrderedDataStore=function() error("DataStore down") end,GetDataStore=function() error("DataStore down") end}
H.init({DataStoreService=bad})
local p15={} H.record(p15,{},0,60,1)
ok(not H.submit(15,p15,D,true) and #warned>0,"store down: nothing written, warned")
local rb=H.read(true)
ok(rb and #rb.wins==0,"store down: empty boards")
H.init({DataStoreService=DSS})
names[12]=nil
local rb2=H.read(true)
ok(rb2.games[1] and rb2.games[1].name,"a name that can't be looked up still shows something")
print("PASS hall of fame: counting, 6 boards top 3, plaques, building (15 frames, 7 spotlights), photos, gold statue, empty and failures")

------------------------------------------------------------
-- part 2: the real StickerServer counts, saves and sends
------------------------------------------------------------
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
local D2=dofile('FootballData.lua')
local H2=dofile('HallOfFame.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D2,Season=dofile('Season.lua'),MatchEngine=dofile('MatchEngine.lua'),
 ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua'),HallOfFame=H2}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local people={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end,
 GetHumanoidDescriptionFromUserId=function() error("no avatar") end,GetNameFromUserIdAsync=function(_,id) return "User"..id end}
local store={}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local DSS2,stores2,named2=orderedStores()
local nonce=0
task={wait=function(n) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function(_,name) if name=="HallOfFameInfo_v3" then return DSS2:GetDataStore(name) end return store end,
  GetOrderedDataStore=function(_,name,scope) return DSS2:GetOrderedDataStore(name,scope) end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end,
 FindFirstChild=function(_,k) return k=="HallOfFame" or nil end} -- the hall is "already built": no world loop in the test
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local api=assert(load(server..[[
return {load=loadProfile,save=saveProfile,p=profiles,match=PlayMatchRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,
 on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,giveXP=giveXP,hall=HALL,state=stateFor,act=ClubAction.OnServerInvoke}
]]))()
ok(api.hall==H2,"the server found the HallOfFame module")
local function player(id,name)
 local p={UserId=id,Name=name,DisplayName=name,Kick=function() end}
 people[id]=p
 return p
end
local pa=player(21,"Kid")
local prof2=api.load(pa)
api.p[pa]=prof2
ok(prof2.hall and prof2.hall.cleanSheets==0,"new profile has a hall")
-- a crafted full-time result through giveXP: two goals by one of our men, a clean sheet
local key=prof2.team.slots[10]
local nm=D2.BY_KEY[key].player.name
api.giveXP(prof2,{homeGoals=2,awayGoals=0,events={{kind="goal",side="home",who=nm},{kind="goal",side="home",who=nm}},
 played={home={{key=key,minutes=90}}}},"home")
ok(prof2.hall.goals[key]==2 and prof2.hall.cleanSheets==1 and prof2.hall.bestTeam>50,"counted through giveXP: "..tostring(prof2.hall.bestTeam))
ok(stores2["HallOfFame_v3/scorer"] and stores2["HallOfFame_v3/scorer"].data["21"]==2,"sent to the scorer board")
ok(named2["HallOfFameInfo_v3"].data.u21.scorer==nm,"scorer's name sent")
-- the away side of a challenge counts too
local pb=player(22,"Other")
local prof3=api.load(pb)
api.p[pb]=prof3
api.giveXP(prof3,{homeGoals=0,awayGoals=1,events={},played={away={}}},"away")
ok(prof3.hall.cleanSheets==1,"away clean sheet")
-- real matches to full time
local function play(club,mode)
 t+=100
 local res=api.match(pa,club,mode)
 for _=1,200 do
  assert(res,"match failed to advance")
  if res.tooSoon or res.coinsEarned~=nil then return res end
  if res.pendingShot then res=api.shot(pa,nil)
  elseif res.halfTime then res=api.half(pa,{})
  else res=api.on(pa) end
 end
 error("match did not finish")
end
-- friendlies give no XP (Mark, 21 Dec), so they don't count for the Hall of Fame either
local before={games=prof2.hall.games,xp=0}
for _,x in pairs(prof2.xp) do before.xp+=x end
for i=1,3 do play(D2.CLUBS[#D2.CLUBS-i].name) end
local xpNow=0 for _,x in pairs(prof2.xp) do xpNow+=x end
ok(prof2.record.played==3 and prof2.hall.games==before.games and xpNow==before.xp,"3 friendlies played: no XP, not in the Hall of Fame")
before.games=prof2.hall.games
-- season fixtures: XP and the Hall of Fame
local goalsBefore=0 for _,n in pairs(prof2.hall.goals) do goalsBefore+=n end
for i=1,3 do play(nil,"next") end
xpAfter=0 for _,x in pairs(prof2.xp) do xpAfter+=x end
ok(prof2.record.played==6,"3 fixtures played")
ok(xpAfter>before.xp,"fixtures give XP")
ok(prof2.hall.games==before.games+3,"fixtures counted in the hall")
local sum=0 for _,n in pairs(prof2.hall.goals) do sum+=n end
local goalsFor=0 for i=1,3 do goalsFor+=prof2.history[i].scored end
ok(sum==goalsBefore+goalsFor,"career goals counted from real fixtures: "..sum.." (scored "..goalsFor..")")
-- PLAYER CAREERS (22 Dec): games for everyone who played, trophies for the eleven that won it, moved when he grows
do
 local games=0 for _,n in pairs(prof2.hall.apps) do games+=n end
 ok(games>=33 and games<=34+3*5,"3 fixtures: 11 or more men each: "..games)
 for k in pairs(prof2.hall.apps) do ok(D2.BY_KEY[k]~=nil,"a real player") end
 local st=api.state(prof2) ok(st.careers.apps==prof2.hall.apps and st.careers.goals==prof2.hall.goals,"sent to the screen")
 -- play the season out until a title or cup comes: only those who played in it get a trophy
 local won,seen
 for _=1,400 do
  local n0=#prof2.season.trophies
  for k in pairs(prof2.collection) do prof2.xp[k]=500 end
  prof2.fitness={} prof2.injuries={} prof2.suspended={}
  local h0=0 for _,n in pairs(prof2.hall.honours) do h0+=n end
  local r=play(nil,"next")
  if r.noFixture then t+=1 api.act(pa,"next") else
   local h1=0 for _,n in pairs(prof2.hall.honours) do h1+=n end
   if #prof2.season.trophies>n0 then won=h1-h0 break end
   ok(h1==h0,"no trophy, no honour")
  end
 end
 ok(won and won>=11 and won<=14,"a trophy for each man who played: "..tostring(won))
 H2.move(prof2,key,"Test|Grown") ok(prof2.hall.goals[key]==nil and prof2.hall.goals["Test|Grown"]>=2,"career moves with him")
 H2.move(prof2,"Test|Grown",key)
end
-- save and load keep it
api.save(pa,prof2,true)
local back=api.load(pa)
ok(back.hall.cleanSheets==prof2.hall.cleanSheets and back.hall.goals[key]==prof2.hall.goals[key] and back.hall.bestTeam==prof2.hall.bestTeam,"saved and loaded")
for _,f in ipairs({"apps","honours"}) do for k,n in pairs(prof2.hall[f]) do ok(back.hall[f][k]==n,"saved "..f) end end
-- a bad saved hall is cleaned
store["player_21"].hall={goals={x=-3},apps={y="lots",z=2},honours=7,cleanSheets="lots",bestTeam=-1}
local cleaned=api.load(pa)
ok(cleaned.hall.cleanSheets==0 and cleaned.hall.goals.x==nil and cleaned.hall.apps.y==nil and cleaned.hall.apps.z==2 and next(cleaned.hall.honours)==nil and cleaned.hall.bestTeam==0,"bad saved hall cleaned")
print("PASS hall of fame in the server: counted in matches (both sides), sent to the boards, saved, loaded, bad saves")
-- a session whose save didn't load (canSave=false) never goes over his real numbers
do
 local st,now={},0
 local H2=dofile("HallOfFame.lua")
 H2.init({now=function() return now end,DataStoreService={GetDataStore=function() return {SetAsync=function() end} end,
  GetOrderedDataStore=function(_,_,id) return {SetAsync=function(_,k,v) st[id..k]=v end} end}})
 local real=H2.clean({games=100,wins=60,bestTeam=80})
 H2.submit(5,{hall=real,clubName="A",canSave=true},{BY_KEY={}},true)
 local fresh={hall=H2.clean(nil),clubName="A",canSave=false}
 H2.record(fresh,{},0,55,1) H2.submit(5,fresh,{BY_KEY={}},true)
 ok(st.wins5==60 and st.team5==80 and st.games5==100,"a save that didn't load leaves the boards alone: "..tostring(st.wins5))
end
print("ALL PASS: "..checks.." checks")
