-- IN-WORLD PACK OPENING (branch world-pack-opening).
-- Part 1: src/PackShow.lua with small Roblox stand-ins: order/grades, timing, fallback rule, the show builds
--         a card face for every card (best last), cleans every 3D bit up, gives the camera back, SKIP / speed up,
--         stops if the player's character goes.
-- Part 2: the real StickerServer: OpenPack(kind, true) sends the same cards to players within range only.
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.randomseed(77)

------------------------------------------------------------
-- PART 1: the PackShow module
------------------------------------------------------------
local vmt={}
local function v(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},vmt) end
vmt.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vmt.__sub=function(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vmt.__mul=function(a,b) if type(b)=="number" then return v(a.X*b,a.Y*b,a.Z*b) end return v(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
vmt.__index=function(a,k)
	if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
	if k=="Unit" then local m=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) return v(a.X/m,a.Y/m,a.Z/m) end
end
Vector3={new=v}
local cmt={}
local function cf(p) return setmetatable({Position=p or v(),LookVector=v(0,0,-1)},cmt) end
cmt.__mul=function(a,b) if getmetatable(b)==cmt then return cf(a.Position+b.Position) end return a.Position+b end
CFrame={new=function(x,y,z) if type(x)=="table" then return cf(x) end return cf(v(x,y,z)) end,
	lookAt=function(a) return cf(a) end,Angles=function() return cf(v()) end}
Color3={fromRGB=function(r,g,b) return {r,g,b} end,new=function(r,g,b) return {r,g,b} end}
local function pass(...) return {...} end
Vector2={new=pass}; UDim2={fromScale=pass,new=pass,fromOffset=pass}; UDim={new=pass}
NumberRange={new=pass}; NumberSequence={new=pass}; NumberSequenceKeypoint={new=pass}
ColorSequence={new=pass}; ColorSequenceKeypoint={new=pass}; TweenInfo={new=pass}
Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,n) return k.."."..n end}) end})
local made={}       -- every Instance made
local function newInst(class)
	local o={ClassName=class,children={},attrs={},dead=false}
	function o:Destroy()
		if self.dead then return end
		self.dead=true
		for _,c in ipairs(table.clone(self.children)) do c:Destroy() end
		self.Parent=nil
	end
	function o:GetChildren() local l={} for _,c in ipairs(self.children) do if not c.dead then l[#l+1]=c end end return l end
	function o:SetAttribute(k,x) self.attrs[k]=x end
	function o:GetAttribute(k) return self.attrs[k] end
	function o:Emit(n) self.emitted=(self.emitted or 0)+n end
	function o:Play() end
	o.MouseButton1Click={Connect=function(_,f) o.click=f end}
	made[#made+1]=o
	return setmetatable(o,{__newindex=function(t,k,val)
		if k=="Parent" then
			local old=rawget(t,"_parent")
			if old then for i,c in ipairs(old.children) do if c==t then table.remove(old.children,i) break end end end
			rawset(t,"_parent",val)
			if val and val.children then table.insert(val.children,t) end
			return
		end
		rawset(t,k,val)
	end,__index=function(t,k) if k=="Parent" then return rawget(t,"_parent") end end})
end
Instance={new=newInst}
local tweens=0
local stepFns={}
local clock=0
os.clock=function() return clock end
local services={
	TweenService={Create=function(_,obj,_,props) tweens+=1 return {Play=function() for k,x in pairs(props) do obj[k]=x end end} end},
	RunService={RenderStepped={Connect=function(_,f)
		local c={on=true} c.Disconnect=function() c.on=false end
		stepFns[#stepFns+1]={f=f,c=c}
		return c end}},
}
game={GetService=function(_,k) return services[k] end}
workspace=newInst("Workspace")
local camera={CameraType=Enum.CameraType.Custom,CFrame=cf(v(0,10,20)),CameraSubject="humanoid"}
workspace.CurrentCamera=camera
local showTime=0 -- seconds of show waited (task.wait)
local hook -- runs on each wait (to press SKIP etc. part way)
local spawned={}
task={wait=function(n) n=n or 0.03 showTime+=n clock+=n
		for _,s in ipairs(stepFns) do if s.c.on then s.f(n) end end
		if hook then hook() end
		return n end,
	delay=function() end,spawn=function(f) spawned[#spawned+1]=f end}
warn=function(...) print("warn",...) end
local function pump() while #spawned>0 do table.remove(spawned,1)() end end

local D=dofile('FootballData.lua')
local S=dofile('PackShow.lua')

-- grades and order
local legendKey,totwKey,fiveKey,plainKey,plainKey2
for _,e in ipairs(D.ALL) do
	if e.edition=="LEGEND" and not legendKey then legendKey=e.key end
	if e.edition and e.edition~="LEGEND" and not totwKey then totwKey=e.key end
	if not e.edition and e.stars==5 and not fiveKey then fiveKey=e.key end
	if not e.edition and e.stars<=2 then if not plainKey then plainKey=e.key elseif not plainKey2 then plainKey2=e.key end end
end
-- (LEGEND / TEAM OF THE WEEK cards may be made in code rather than in ALL)
if not legendKey or not totwKey then
	for k,e in pairs(D.BY_KEY) do
		if e.edition=="LEGEND" and not legendKey then legendKey=k end
		if e.edition and e.edition~="LEGEND" and not totwKey then totwKey=k end
	end
end
ok(legendKey and totwKey and fiveKey and plainKey and plainKey2,"found test cards")
local B=D.BY_KEY
ok(S.grade({key=legendKey},B[legendKey])==4,"LEGEND = 4")
ok(S.grade({key=totwKey},B[totwKey])==3,"Team of the Week = 3")
ok(S.grade({key=fiveKey},B[fiveKey])==3,"5-star = 3")
ok(S.grade({key=plainKey,shiny=true},B[plainKey])==2,"shiny = 2")
ok(S.grade({key=plainKey,isNew=true},B[plainKey])==1,"new = 1")
ok(S.grade({key=plainKey},B[plainKey])==0,"duplicate = 0")
local pack={{key=legendKey,isNew=true},{key=plainKey,isNew=true},{key=fiveKey},{key=plainKey2,shiny=true},{key=plainKey}}
local ord=S.order(pack,B)
ok(#ord==5 and ord[1].key==plainKey and not ord[1].isNew and ord[2].key==plainKey and ord[2].isNew
	and ord[3].key==plainKey2 and ord[4].key==fiveKey and ord[5].key==legendKey,"order: worst first, LEGEND last")
ok(pack[1].key==legendKey,"order leaves the server's list alone")
ok(S.tag({shiny=true,isNew=true})=="SHINY  /  NEW" and S.tag({})=="DUPLICATE","tags as the screen")
ok(S.headline(ord[5],B[legendKey])=="LEGEND!" and S.headline(ord[4],B[fiveKey])=="5 STAR!" and S.headline(ord[1],B[plainKey])==nil,"headlines")
-- timing: 5 cards in about 6-10 s; tapping makes it quicker
local plain5={} for i=1,5 do plain5[i]={key=plainKey,isNew=i%2==0} end
local d1,d2=S.duration(S.order(plain5,B)),S.duration(ord)
ok(d1>=6 and d1<=10,"plain pack "..d1.." s")
ok(d2>=6 and d2<=10,"pack with a LEGEND "..d2.." s")
ok(S.duration(ord,false,true)<d2/2,"tap to speed up")
-- fallback rule
local root=newInst("Part") root.Position=v(10,3,10) root.CFrame=cf(v(10,3,10))
local hum={Health=100}
local char={Parent=workspace,FindFirstChild=function(_,n) return n=="HumanoidRootPart" and root or nil end,
	FindFirstChildOfClass=function(_,n) return n=="Humanoid" and hum or nil end}
root.Parent=workspace
local me={Character=char}
ok(S.canPlay(me,camera,false)==true,"in the world: plays")
ok(S.canPlay({Character=nil},camera,false)==false,"no character: the screen")
ok(S.canPlay(me,camera,true)==false,"busy (match / other view): the screen")
hum.Health=0 ok(S.canPlay(me,camera,false)==false,"dead: the screen") hum.Health=100
camera.CameraType=Enum.CameraType.Scriptable ok(S.canPlay(me,camera,false)==false,"camera taken: the screen") camera.CameraType=Enum.CameraType.Custom
local noRoot={Character={Parent=workspace,FindFirstChild=function() return nil end,FindFirstChildOfClass=function() return hum end}}
ok(S.canPlay(noRoot,camera,false)==false,"no root part: the screen")
-- nearby
local near=S.nearby(v(0,0,0),{{player="a",pos=v(99,0,0)},{player="b",pos=v(101,0,0)},{player="c"}})
ok(#near==1 and near[1]=="a","nearby: only within 100 studs")

-- the show itself
local function run(cards,tier,opts)
	made,stepFns,showTime,hook={},{},0,nil
	local faces={}
	local o={root=root,tier=tier,cards=cards,byKey=B,calm=opts.calm,own=opts.own,camera=opts.own and camera or nil,
		packImage="rbxassetid://1",stripImage="rbxassetid://2",burstImage="rbxassetid://3",who=opts.who,
		makeFace=function(pull,entry) faces[#faces+1]=pull ok(entry==B[pull.key],"face gets the card's entry") return newInst("Frame") end,
		makeBack=function() return newInst("Frame") end,parent=workspace}
	local h=S.play(o)
	if opts.hook then hook=function() opts.hook(h,faces) end end
	pump()
	return h,faces
end
local legendParticles=0
local function allClean()
	for _,o in ipairs(made) do
		if o.ClassName~="Frame" or o.Parent~=nil then
			-- everything the show made sits under its folder, so it must all be gone
			if not o.dead then return false,o.ClassName..(o.Name and (" "..tostring(o.Name)) or "") end
		end
	end
	for _,s in ipairs(stepFns) do if s.c.on then return false,"frame hook" end end
	return true
end
for _,tier in ipairs({"normal","silver","gold","legend"}) do
	local h,faces=run(pack,tier,{own=true})
	ok(h.finished,tier..": finished")
	ok(#faces==5,tier..": a card face for all 5 cards")
	for i=1,5 do ok(faces[i].key==ord[i].key and faces[i].shiny==ord[i].shiny and faces[i].isNew==ord[i].isNew,tier..": card "..i.." in order") end
	local clean,what=allClean()
	ok(clean,tier..": everything cleaned up ("..tostring(what)..")")
	ok(h.folder.dead,tier..": folder gone")
	ok(camera.CameraType==Enum.CameraType.Custom,tier..": camera given back")
	ok(showTime>=6 and showTime<=10.5,tier..": took "..showTime.." s")
	local emitted,beams,rings,lights=0,0,0,0
	for _,o in ipairs(made) do
		if o.ClassName=="ParticleEmitter" then emitted+=(o.emitted or 0) end
		if o.Name=="Beam" then beams+=1 end
		if o.Name=="Pulse" then rings+=1 end
		if o.ClassName=="PointLight" then lights+=1 end
	end
	if tier=="legend" then legendParticles=emitted end
	ok(emitted>=150 and beams>=16 and rings>=5 and lights==1,tier..": effects ("..emitted.." particles, "..beams.." beams, "..rings.." rings)")
end
-- the effects get bigger with the card: a plain pack has far fewer
do
	local dupes={} for i=1,5 do dupes[i]={key=plainKey} end
	run(dupes,"normal",{own=true})
	local emitted,beams=0,0
	for _,o in ipairs(made) do
		if o.ClassName=="ParticleEmitter" then emitted+=(o.emitted or 0) end
		if o.Name=="Beam" then beams+=1 end
	end
	ok(emitted<=40 and beams==0,"5 duplicates in a MATCHDAY pack: small show ("..emitted..", "..beams..")")
	ok(showTime<=7.5,"5 duplicates: quick ("..showTime.." s)")
end
-- Reduced Motion: fewer particles, still every card
do
	local h,faces=run(pack,"legend",{own=true,calm=true})
	local emitted=0
	for _,o in ipairs(made) do if o.ClassName=="ParticleEmitter" then emitted+=(o.emitted or 0) end end
	ok(h.finished and #faces==5 and emitted<=legendParticles/2,"calm: 5 cards, "..emitted.." particles (full show "..legendParticles..")")
end
-- someone else's show: no camera, a name over the pack
do
	camera.CFrame=cf(v(1,2,3))
	local h,faces=run(pack,"gold",{own=false,who="Kid"})
	local who
	for _,o in ipairs(made) do if o.ClassName=="TextLabel" and type(o.Text)=="string" and o.Text:find("Kid is opening a GOLD PACK") then who=o end end
	ok(h.finished and #faces==5 and who,"other player's show: 5 cards and his name")
	ok(camera.CameraType==Enum.CameraType.Custom and camera.CFrame.Position.X==1,"other player's show leaves your camera alone")
	ok(allClean(),"other player's show cleaned up")
end
-- tap to speed up after the first card
do
	local h=run(pack,"legend",{own=true,hook=function(h,faces) if #faces>=1 then h.faster() end end})
	ok(h.finished and showTime<5,"tap after card 1: done in "..showTime.." s")
	ok(allClean(),"sped up: cleaned up")
end
-- SKIP on card 2: straight to the end
do
	local h,faces=run(pack,"silver",{own=true,hook=function(h,faces) if #faces>=2 then h.skip() end end})
	ok(h.finished and #faces==2 and showTime<4,"SKIP: ends at once ("..#faces.." cards, "..showTime.." s)")
	ok(allClean() and camera.CameraType==Enum.CameraType.Custom,"SKIP: cleaned up, camera back")
end
-- the player's character goes (reset / left) mid-show
do
	local h,faces=run(pack,"gold",{own=false,hook=function(h,faces) if #faces>=2 then root.Parent=nil end end})
	ok(h.finished and #faces<=3 and allClean(),"character gone: show stops and cleans up ("..#faces.." cards)")
	root.Parent=workspace
end
-- controls: tap = faster, SKIP = skip
do
	local fast,skip=false,false
	local sg=S.controls(newInst("PlayerGui"),{faster=function() fast=true end,skip=function() skip=true end},"GOLD PACK",true)
	local tap,sk
	for _,o in ipairs(made) do if o.Name=="PackShowTap" then tap=o end if o.Name=="PackShowSkip" then sk=o end end
	tap.click() sk.click()
	ok(fast and skip and sg.Name=="PackShowControls","tap and SKIP buttons work")
end
print("part 1 (PackShow) checks so far: "..checks)

------------------------------------------------------------
-- PART 2: the real StickerServer sends the show to nearby players
------------------------------------------------------------
local T=1797206400
os.time=function() return T end
local mt={}
local function v2(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v2(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v2(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k) if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
local function cf2(x,y,z)if type(x)=='table' then return x end;return v2(x,y,z)end
mt.__mul=function(a,b)return v2(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
Vector3={new=v2};Color3={fromRGB=v2,new=v2,fromHSV=function()return v2(23,64,90) end}
CFrame={new=cf2,Angles=function()return v2()end,lookAt=function(a)return a end}
Vector2={new=v2}
local umt={}
local function udim2(xs,xo,ys,yo) return setmetatable({X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}},umt) end
UDim2={new=udim2,fromScale=function(x,y)return udim2(x,0,y,0)end,fromOffset=function(x,y)return udim2(0,x,0,y)end}
Enum=setmetatable({},{__index=function()return {}end})
local all={}
local fired={} -- remote name -> list of { to, payload }
local function new()
 local o={SetAttribute=function(self,k,val)self[k]=val end,GetAttribute=function(self,k)return self[k]end,Destroy=function(o)o.dead=true end,WaitForChild=function(self,k)return k end,Connect=function()end}
 o.FireClient=function(self,to,payload) local n=tostring(self.Name) fired[n]=fired[n] or {} table.insert(fired[n],{to=to,payload=payload}) end
 all[#all+1]=o
 function o:GetChildren() local list={};for _,p in ipairs(all)do if p.Parent==self then list[#list+1]=p end end;return list end
 return setmetatable(o,{__index=function(p,k)if k=="Position"then return p.CFrame end end})
end
Instance={new=new}
local E=dofile('MatchEngine.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=E,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local people={}
local online={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end,
 GetPlayers=function() return online end,
 GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local store={}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn) local n=fn(copy(self[k])) if n==nil then return nil end self[k]=copy(n) return copy(n) end
local nonce=0
task={wait=function(n) return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services2={HttpService={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services2[k] end}
local Bld=dofile('StadiumBuilder.lua')
modules[stadium]=Bld
modules.GroundPreview=Bld
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function(self,k,x) self["@"..k]=x end,GetAttribute=function(self,k) return self["@"..k] end}
local src=io.open('StickerServer.lua'):read('*a')
local server=src:match('^(.-)%-%- JOINING AND LEAVING')
local api=assert(load(server..[[
return {load=loadProfile,p=profiles,pack=OpenPackRemote.OnServerInvoke,buy=BuyPackRemote.OnServerInvoke}
]]))()
local function body(x,y,z)
	local r={Position=v2(x,y,z)}
	return {FindFirstChild=function(_,n) return n=="HumanoidRootPart" and r or nil end,root=r}
end
local opener={Name="Opener",DisplayName="Opener",UserId=41,Character=body(0,3,0)}
local nearA={Name="A",DisplayName="A",UserId=42,Character=body(60,3,40)}     -- 72 studs
local nearB={Name="B",DisplayName="B",UserId=43,Character=body(0,3,-99)}     -- 99 studs
local far={Name="Far",DisplayName="Far",UserId=44,Character=body(150,3,0)}  -- 150 studs
local ghost={Name="Ghost",DisplayName="Ghost",UserId=45,Character=nil}     -- not spawned
online={opener,nearA,nearB,far,ghost}
for _,p in ipairs(online) do people[p.UserId]=p api.p[p]=api.load(p) end
local pr=api.p[opener]
local function shows() return fired.PackShow or {} end
-- the old call (the screen opening): nobody is sent anything
pr.packs=3
local r=api.pack(opener,nil)
ok(r and #r.cards==5 and pr.packs==2 and #shows()==0,"screen opening: no show sent")
-- in the world: the two near players, nobody else, the same cards
r=api.pack(opener,nil,true)
ok(r and #r.cards==5 and pr.packs==1,"in-world opening: pack opened as normal")
local to={}
for _,s in ipairs(shows()) do to[s.to.Name]=s.payload end
ok(#shows()==2 and to.A and to.B and not to.Far and not to.Ghost and not to.Opener,"sent to the 2 players within 100 studs only")
for name,pl in pairs(to) do
	ok(pl.userId==41 and pl.name=="Opener" and pl.tier=="normal" and #pl.cards==5,name..": who and which pack")
	for i,c in ipairs(r.cards) do
		ok(pl.cards[i].key==c.key and pl.cards[i].shiny==c.shiny and pl.cards[i].isNew==c.isNew,name..": card "..i.." is the real one")
	end
end
-- a Gold pack: tier id goes too
fired={}
pr.goldPacks=1
r=api.pack(opener,"gold",true)
ok(r and r.tier=="gold" and #shows()==2 and shows()[1].payload.tier=="gold","gold pack: tier sent")
-- the opener has no character: the pack still opens, nothing is sent
fired={}
opener.Character=nil
pr.packs=1
r=api.pack(opener,nil,true)
ok(r and #r.cards==5 and pr.packs==0 and #shows()==0,"no character: opened, nothing sent")
-- rubbish in the flag = the screen
fired={}
opener.Character=body(0,3,0)
pr.packs=1
r=api.pack(opener,nil,"yes")
ok(r and #shows()==0,"only true asks for the show")
-- presentation only: 2000 in-world packs, same cards as ever (shiny about 1 in 10, every card a real sticker)
local shiny,cards=0,0
for i=1,2000 do
	fired={}
	pr.packs=1
	local res=api.pack(opener,nil,true)
	ok(res and #res.cards==5 and #shows()==2,"pack "..i)
	for _,c in ipairs(res.cards) do cards+=1 if c.shiny then shiny+=1 end ok(D.BY_KEY[c.key],"real card") end
end
ok(math.abs(shiny/cards-0.10)<0.012,"shiny "..shiny/cards)
ok(pr.packs==0 and api.pack(opener,nil,true)==nil and #shows()==2,"no packs left: refused, nothing new sent")
print("packshow: all "..checks.." checks passed")
