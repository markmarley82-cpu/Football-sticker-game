-- MATCH MOVEMENT (branch feature/match-movement): MatchDay's 3D play on real 3D maths (a proper CFrame, unlike
-- tests/runtime.lua's flat stand-in), so knees, feet, spacing and the ball can be measured. Looks only.
-- DUMP=true in front of the bundle prints every part, frame by frame (for a film; see tools/film_match.py).
local clock=0
local MAIN=coroutine.running()
os.clock=function() return clock end
math.randomseed(77)
------------------------------------------------------------ real vectors and frames
local VM={}
local function vec(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},VM) end
VM.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
VM.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
VM.__unm=function(a) return vec(-a.X,-a.Y,-a.Z) end
VM.__mul=function(a,b)
	if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) elseif type(b)=="number" then return vec(a.X*b,a.Y*b,a.Z*b) end
	return vec(a.X*b.X,a.Y*b.Y,a.Z*b.Z)
end
VM.__div=function(a,b) return vec(a.X/b,a.Y/b,a.Z/b) end
local VF={
	Lerp=function(a,b,t) return vec(a.X+(b.X-a.X)*t,a.Y+(b.Y-a.Y)*t,a.Z+(b.Z-a.Z)*t) end,
	Dot=function(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end,
	Cross=function(a,b) return vec(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end,
}
VM.__index=function(a,k)
	if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
	if k=="Unit" then return a/a.Magnitude end
	return VF[k]
end
local CM={}
local function frame(p,m) return setmetatable({p=p,m=m},CM) end -- m = 9 numbers, row by row
local ID={1,0,0,0,1,0,0,0,1}
local function turn(m,v) return vec(m[1]*v.X+m[2]*v.Y+m[3]*v.Z,m[4]*v.X+m[5]*v.Y+m[6]*v.Z,m[7]*v.X+m[8]*v.Y+m[9]*v.Z) end
local function mul(a,b)
	local o={}
	for r=0,2 do for c=1,3 do o[r*3+c]=a[r*3+1]*b[c]+a[r*3+2]*b[3+c]+a[r*3+3]*b[6+c] end end
	return o
end
local CFN={}
function CFN.Inverse(a)
	local m=a.m local t={m[1],m[4],m[7],m[2],m[5],m[8],m[3],m[6],m[9]}
	return frame(-turn(t,a.p),t)
end
function CFN.PointToWorldSpace(a,v) return a*v end
function CFN.PointToObjectSpace(a,v) return a:Inverse()*v end
function CFN.Lerp(a,b,t) -- good enough for the camera: blend the axes and square them up
	local m={} for i=1,9 do m[i]=a.m[i]+(b.m[i]-a.m[i])*t end
	local back=vec(m[3],m[6],m[9]).Unit
	local right=vec(m[2],m[5],m[8]):Cross(back).Unit
	local up=back:Cross(right)
	return frame(a.p:Lerp(b.p,t),{right.X,up.X,back.X,right.Y,up.Y,back.Y,right.Z,up.Z,back.Z})
end
CM.__index=function(a,k)
	if k=="Position" then return a.p elseif k=="X" or k=="Y" or k=="Z" then return a.p[k]
	elseif k=="LookVector" then return vec(-a.m[3],-a.m[6],-a.m[9])
	elseif k=="RightVector" then return vec(a.m[1],a.m[4],a.m[7])
	elseif k=="UpVector" then return vec(a.m[2],a.m[5],a.m[8]) end
	return CFN[k]
end
CM.__mul=function(a,b) if getmetatable(b)==VM then return a.p+turn(a.m,b) end return frame(a.p+turn(a.m,b.p),mul(a.m,b.m)) end
CM.__add=function(a,b) return frame(a.p+b,a.m) end
CM.__sub=function(a,b) return frame(a.p-b,a.m) end
Vector3={new=vec,zero=vec(),one=vec(1,1,1)}
Vector2={new=function(x,y) return vec(x,y) end}
local function rot(x,y,z)
	local a,b,c,d,e,f=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
	return mul(mul({1,0,0,0,a,-b,0,b,a},{c,0,d,0,1,0,-d,0,c}),{e,-f,0,f,e,0,0,0,1})
end
CFrame={new=function(x,y,z) if type(x)=="table" then return frame(x,ID) end return frame(vec(x,y,z),ID) end,
	Angles=function(x,y,z) return frame(vec(),rot(x or 0,y or 0,z or 0)) end,
	lookAt=function(from,to)
		local back=(from-to).Unit
		local right=vec(0,1,0):Cross(back) right=right.Magnitude>1e-6 and right.Unit or vec(1,0,0)
		local up=back:Cross(right)
		return frame(from,{right.X,up.X,back.X,right.Y,up.Y,back.Y,right.Z,up.Z,back.Z})
	end}
local colourM={__index={Lerp=function(a) return a end}}
local function colour(r,g,b) return setmetatable({R=r,G=g,B=b},colourM) end
Color3={fromRGB=function(r,g,b) return colour(r/255,g/255,b/255) end,new=colour,fromHSV=function(h) return colour(.2+.3*h,.3,.6) end}
local function ud(xs,xo,ys,yo) return {X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}} end
UDim2={new=ud,fromScale=function(x,y) return ud(x,0,y,0) end,fromOffset=function(x,y) return ud(0,x,0,y) end}
UDim={new=function(s,o) return {Scale=s,Offset=o} end}
NumberSequence={new=function() return {} end} ColorSequence={new=function() return {} end}
NumberRange={new=function() return {} end} Rect={new=function() return {} end}
local enums={}
Enum=setmetatable({},{__index=function(t,k)
	local e=setmetatable({},{__index=function(u,n) local v={Name=n} rawset(u,n,v) return v end}) rawset(t,k,e) return e
end})
------------------------------------------------------------ instances
local ids,partsMade=0,{}
local METHODS={}
function METHODS:SetAttribute(k,v) self.attrs[k]=v end
function METHODS:GetAttribute(k) return self.attrs[k] end
function METHODS:GetChildren() local o={} for _,c in ipairs(self.kids) do o[#o+1]=c end return o end
function METHODS:GetDescendants() local o={} local function go(n) for _,c in ipairs(n.kids) do o[#o+1]=c go(c) end end go(self) return o end
function METHODS:FindFirstChild(n) for _,c in ipairs(self.kids) do if c.Name==n then return c end end end
METHODS.WaitForChild=METHODS.FindFirstChild
function METHODS:FindFirstAncestorOfClass() return nil end
function METHODS:IsA(k) return k==self.ClassName or (k=="BasePart" and self.isPart) or (k=="GuiObject" and self.ClassName:find("Frame") ~= nil) end
function METHODS:Destroy() self.Parent=nil self.dead=true for _,c in ipairs(self:GetChildren()) do c:Destroy() end end
function METHODS:GetPropertyChangedSignal() return {Connect=function() return {Disconnect=function() end} end} end
function METHODS:Play() end
function METHODS:GetPivot() return self.CFrame or self.WorldPivot or CFrame.new() end
function METHODS:PivotTo(cf)
	if self.isPart then self.CFrame=cf return end
	local by=cf*(self.WorldPivot or CFrame.new()):Inverse()
	for _,p in ipairs(self:GetDescendants()) do
		if p.isPart then p.CFrame=by*p.CFrame elseif rawget(p.props,"WorldPivot") then p.WorldPivot=by*p.WorldPivot end
	end
	self.WorldPivot=cf
end
local IM={}
IM.__index=function(o,k)
	if METHODS[k] then return METHODS[k] end
	if k=="Position" and o.isPart then return o.props.CFrame.Position end
	return rawget(o,"props")[k]
end
IM.__newindex=function(o,k,v)
	if k=="Parent" then
		local old=o.props.Parent
		if old then local i=table.find(old.kids,o) if i then table.remove(old.kids,i) end end
		if v then table.insert(v.kids,o) end
	elseif k=="Position" and o.isPart then o.props.CFrame=CFrame.new(v) return end
	o.props[k]=v
end
local cams={}
local function new(kind)
	ids+=1
	local isPart=kind=="Part" or kind=="WedgePart" or kind=="MeshPart" or kind=="CornerWedgePart"
	local o={ClassName=kind,isPart=isPart,kids={},attrs={},id=ids,props={Name=kind}}
	if isPart then o.props.CFrame=CFrame.new() o.props.Size=vec(1,1,1) o.props.Transparency=0 partsMade[#partsMade+1]=o end
	if kind=="ViewportFrame" then o.props.AbsoluteSize=vec(716,316) o.props.Visible=true end
	setmetatable(o,IM)
	if kind=="Camera" then o.CFrame=CFrame.lookAt(vec(0,22,40),vec()) o.FieldOfView=42 cams[#cams+1]=o end
	return o
end
Instance={new=function(kind,parent) local o=new(kind) if parent then o.Parent=parent end return o end}
workspace=new("Workspace") local wc=new("Camera") wc.ViewportSize=vec(1280,720) workspace.CurrentCamera=wc
warn=function(...) print("WARN",...) end
local modules={FootballData=dofile("FootballData.lua"),BadgeDesigner=dofile("BadgeDesigner.lua"),CardPlayer=dofile("CardPlayer.lua"),
	Celebrations=dofile("Celebrations.lua")}
local storage=setmetatable({},{__index=function(_,k) return nil end})
function storage:WaitForChild(k) return modules[k] and k or nil end
storage.FindFirstChild=storage.WaitForChild
function require(k) return assert(modules[k],"no module "..tostring(k)) end
local loops,onFrame={},nil
local HZ=60
local function step(dt)
	clock+=dt
	for _,f in ipairs(table.clone(loops)) do f(dt) end
	if BREATHE then BREATHE() end -- (run inside Studio: lets it draw now and then)
	if RESUME then RESUME() end
	if onFrame then onFrame(dt) end
end
local services={ReplicatedStorage=storage,Debris={AddItem=function() end},GuiService={ReducedMotionEnabled=false},
	RunService={RenderStepped={Wait=function() if coroutine.running()~=MAIN then coroutine.yield() else step(1/HZ) end return 1/HZ end,Connect=function(_,f)
		table.insert(loops,f) return {Disconnect=function() local i=table.find(loops,f) if i then table.remove(loops,i) end end} end}}}
game={GetService=function(_,k) return services[k] or new(k) end}
-- a spawned loop runs beside the test: it stops at each frame's wait and carries on with the next frame
local side={}
local function resume(co) local fine,err=coroutine.resume(co) if not fine then error(err,0) end if coroutine.status(co)~="dead" then side[#side+1]=co end end
task={wait=function(n) return n end,spawn=function(f,...) local a=table.pack(...) resume(coroutine.create(function() f(table.unpack(a,1,a.n)) end)) end,delay=function() end}
function RESUME() local now=side side={} for _,co in ipairs(now) do resume(co) end end
script={Parent=storage,FindFirstChild=function() return nil end}
modules.GroundPreview=dofile("StadiumBuilder.lua")
local MD=dofile("MatchDay.lua")
-- ROUNDED=true: as if every shape of the rounded player were uploaded (id = its own name)
if ROUNDED then local list=dofile("PlayerShapes.lua").PARTS for n,m in pairs(list) do m.id=n end modules.CardPlayer.useShapes(list) end
local D=modules.FootballData
------------------------------------------------------------ two teams
local LINES={"GK","DEF","DEF","DEF","DEF","MID","MID","MID","MID","FWD","FWD"}
local LOOKS={"dark hair, tan skin","blond hair, light skin","black hair, dark skin, very tall","shaved, brown skin","ginger, light skin","curly dark hair, tan skin, small"}
local function eleven(tag) local o={} for i,l in ipairs(LINES) do o[i]={name=tag..i,line=l,look=LOOKS[i%#LOOKS+1],shirtNumber=i} end return o end
local function kit(s,t,h) return {shirt=s,trim=t,shorts=h,sleeves=s,socks=s,pattern="plain"} end
local function result() return {home="REDS",away="BLUES",weather="SUN",homeXI=eleven("Red"),awayXI=eleven("Blue"),
	homeKit=kit({214,40,48},{250,250,250},{250,250,250}),awayKit=kit({36,92,200},{255,225,90},{20,40,110}),
	homeKeeperKit=kit({255,190,40},{30,30,30},{30,30,30}),awayKeeperKit=kit({70,200,110},{20,40,40},{20,40,40}),
	homeGoals=0,awayGoals=0,strength=70,topScorers=HOT,stadium={levels={stands=LEVEL or 2,lights=LIGHTS},clubName="REDS",ownerName="Boss",kit={shirt={214,40,48},trim={250,250,250}},pitch=1,record={played=0,won=0,drawn=0,lost=0}}} end
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function start(phone)
	loops={} partsMade={}
	local parent=new("Frame")
	local scene=MD.start(parent,result(),{},{0,0,716,316,phone=phone})
	return scene,parent
end
------------------------------------------------------------ film (DUMP)
if DUMP then
	local scene=start(DUMP=="phone")
	local cam=cams[#cams]
	local last,n,acc={},0,0
	local function out()
		n+=1
		print("F "..n)
		local v=cam.Parent
		if v and v.Ambient then
			local function c(x) return string.format("%d %d %d",x.R*255,x.G*255,x.B*255) end
			print("L "..c(v.BackgroundColor3).." "..c(v.Ambient).." "..c(v.LightColor)..string.format(" %.3f %.3f %.3f",v.LightDirection.X,v.LightDirection.Y,v.LightDirection.Z))
			for _,k in ipairs(v.kids) do if k.Name=="EveningGlow" then print("H "..c(k.BackgroundColor3)) end end
		end
		local c,m=cam.CFrame,cam.CFrame.m
		if CLOSE then -- a close camera running beside one man
			local a=scene._actors and scene._actors[CLOSE] or nil
			local p=CLOSEAT and CLOSEAT(scene) or vec(0,1.5,0)
			local y=CLOSEYAW or 0
			local far,up=CLOSEFAR or 12,CLOSEUP or 2.6
			c=CFrame.lookAt(p+vec(math.cos(y)*far,up,-math.sin(y)*far),p+vec(0,2.2,0)) m=c.m
		end
		print(string.format("C %.3f %.3f %.3f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.2f",c.X,c.Y,c.Z,m[1],m[2],m[3],m[4],m[5],m[6],m[7],m[8],m[9],CLOSE and 34 or cam.FieldOfView))
		for _,p in ipairs(partsMade) do
			local gone=p.dead or not p.Parent or (p.Transparency or 0)>=1 and not (p.kids[1] and p.kids[1].StudsPerTileU)
			local s
			if gone then s="gone" else
				local q=p.CFrame local r=q.m
				local dark=p.Material and p.Material.Name=="Grass" and .68 or 1 -- (Roblox's Grass comes out this much darker: evening-rail.png, 24 Dec)
				s=string.format("%.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %d %d %d %.2f %s",q.X,q.Y,q.Z,r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9],
					p.Size.X,p.Size.Y,p.Size.Z,p.Color.R*255*dark,p.Color.G*255*dark,p.Color.B*255*dark,p.Transparency or 0,p.ClassName=="WedgePart" and "Wedge" or p.Shape and p.Shape.Name or "Block")
				if p.Material and p.Material.Name=="Neon" then s..=" neon" end local mesh=p.kids[1] if mesh and mesh.MeshId then s..=string.format(" %s %.3f %.3f %.3f",mesh.MeshId,math.abs(mesh.Scale.X),mesh.Scale.Y,math.abs(mesh.Scale.Z)) end -- (abs: a minus only undoes the .glb import's half turn)
			end
			local t=p.kids[1] if not gone and t and t.StudsPerTileU then s..=string.format(" grass %s %.3f %.3f %d_%d_%d",t.Texture:match("grass%-(%a+)") or "short",t.StudsPerTileU,t.StudsPerTileV,(t.Color3 and t.Color3.R or 1)*255,(t.Color3 and t.Color3.G or 1)*255,(t.Color3 and t.Color3.B or 1)*255) end
			if last[p]~=s then last[p]=s print("P "..p.id.." "..s) end
		end
	end
	onFrame=function(dt) acc+=dt if not HUSH and acc>=1/30-1e-6 then acc=0 out() end end
	FILM(scene,function() return partsMade end,clock)
	return
end
local function go(secs,each) for _=1,math.floor(secs*HZ+.5) do step(1/HZ) if each then each() end end end
local function boots(scene,a) -- both boots of a man, as parts
	local o={}
	if a.card then for k=1,2 do o[k]=a.card.boots[k] end else o[1],o[2]=a.limbs[1][3],a.limbs[-1][3] end
	return o
end
local function planted(a,k) -- is this foot in the "on the grass" part of his stride? (GAIT's third number)
	local G,s=MD.MOVE.GAIT,a.speed or 0
	local down=G[#G][3]
	for i=2,#G do if s<=G[i][1] then down=G[i-1][3]+(G[i][3]-G[i-1][3])*(s-G[i-1][1])/(G[i][1]-G[i-1][1]) break end end
	return (a.phase+(k==2 and .5 or 0))%1<down
end
local function dist(a,b) return math.sqrt((a.X-b.X)^2+(a.Z-b.Z)^2) end
-- THE KEEPER AND THE REFEREE MOVE LIKE THE PLAYERS (Mark, 24 Dec: "the keeper hasnt got the same movement as the rest of the players",
-- then "no sorry the referee, check the keeper too"): the referee has a player's body, and a keeper's feet stay put as he steps across
do
	local scene=start(false) scene.enter() scene.minute(1,"home",0) go(1)
	local ref,gks,men=nil,{},0
	for _,a in ipairs(scene._actors) do if a.line=="REF" then ref=a elseif a.line=="GK" then gks[#gks+1]=a end if a.line~="BENCH" and a.card then men+=1 end end
	ok(men==0 or ref.card,"the referee is made like the players")
	local function slips(who,least,secs,each) -- how much his planted feet slide, as a share of his speed; and how fast his legs go
		local prev,slide,n,across={},0,0,0
		go(secs,function() if each then each() end for _,a in ipairs(who) do
			local now={p=a.shown,f={}}
			local v=prev[a] and dist(a.shown,prev[a].p)*HZ or 0
			for k,bt in ipairs(boots(scene,a)) do
				now.f[k]={bt.CFrame.Position,planted(a,k)}
				local w=prev[a] and prev[a].f[k]
				if w and w[2] and now.f[k][2] and v>least and v<17 then slide+=dist(bt.CFrame.Position,w[1])*HZ/v n+=1 if math.abs(a.sideways or 0)>.6 then across+=1 end end
			end
			prev[a]=now
		end end)
		return slide/math.max(n,1),n,across
	end
	local frames,side=0,"home"
	local function play() frames+=1 if frames%(HZ*7)==0 then side=side=="home" and "away" or "home" scene.minute(1,side,0) end end
	local gs,gn,gx=slips(gks,1,30,play)
	print(string.format("keepers: planted boot slips %.0f%% (%d samples, %d sideways)",gs*100,gn,gx))
	ok(gn>200 and gx>60 and gs<.2,"a keeper's feet stay put, sideways too")
	local rs,rn=slips({ref},2,30,play)
	print(string.format("referee: planted boot slips %.0f%% (%d samples)",rs*100,rn))
	ok(rn>200 and rs<.15,"so do the referee's")
	-- the whistle and a card: his hand goes up over his head
	local function hand() return ref.card and (ref.card.fores[1].WorldPivot*CFrame.new(0,-.8,0)).Position.Y or ref.limbs[1][4].CFrame.Position.Y end
	local top,cardTop=0,0
	onFrame=function() top=math.max(top,hand()) end scene.whistle(false) onFrame=nil
	ok(top>6,"the whistle: his arm goes up, "..top) go(.3) ok(hand()<5,"and down again, "..hand())
	onFrame=function() for _,p in ipairs(partsMade) do if p.Name=="RefCard" and p.Parent and p.Transparency<.5 then cardTop=math.max(cardTop,p.Position.Y) end end end
	scene.booking({side="home",who="Red7",card="yellow",minute=3},false) onFrame=nil
	ok(cardTop>6.5 and cardTop<9.5,"the card is over his head: "..cardTop)
	-- a dive: one knee comes up, he isn't a plank
	local g=nil for _,a in ipairs(gks) do if a.side==-1 then g=a end end
	local most=0
	onFrame=function() local th=g.card and g.card.legs or nil if th and g.shown then local r=th[1].WorldPivot:Inverse()*th[2].WorldPivot most=math.max(most,math.deg(math.acos(math.clamp(r.UpVector.Y,-1,1)))) end end
	scene.shot({kind="save",side="home",shooter="Red10",who="Red10",against="Blue1",minute=3,step="end"},false,false) onFrame=nil
	ok(not g.card or most>35,"his legs dive too: "..most)
end
-- THE AFTER-CHRISTMAS LIST (Mark, 25 Dec): the ball never turns round by itself; the wall is 10 yards back; a fouled man looks hurt,
-- rolls about and limps; an injured man limps until he's taken off; tired legs are slower; a miss never goes in
do
	local scene=start(false) scene.enter() scene.minute(1,"home",0) go(1)
	local L=scene._live
	local names={} for _,a in ipairs(scene._actors) do if a.line~="BENCH" and a.line~="GK" and a.line~="REF" and a.name then names[#names+1]=a end end
	local alone,turns,last,lv=0,0,nil,nil
	for f=1,60*40 do
		if f%97==0 then local a=names[math.random(#names)] scene.onBall(a.name,a.side==1 and "home" or "away",nil,2.5) end
		step(1/60)
		local b=scene.ball()
		if last then
			local v=Vector3.new(b.X-last.X,0,b.Z-last.Z)*60
			if lv and (v-lv).Magnitude>22 then
				turns+=1
				local near=99 for _,a in ipairs(scene._actors) do if a.line~="BENCH" and a.shown then near=math.min(near,dist(a.shown,b)) end end
				if near>4.5 then alone+=1 end
			end
			lv=v
		end
		last=b
	end
	ok(turns>10 and alone==0,"the ball turned with nobody near it "..alone.." times of "..turns)
	-- the wall, both ways
	local function wall(side) local b=scene.ball() local list={} for _,a in ipairs(scene._actors) do if a.side==side and a.line~="GK" and a.line~="BENCH" then list[#list+1]=dist(a.shown,b) end end table.sort(list) return list end
	for n=1,30 do local s=n%2==0 and "home" or "away" -- (30: where they stand is partly luck)
		scene.setPiece("freekick",s,s=="home" and "Red10" or "Blue10")
		local w=wall(s=="home" and -1 or 1) ok(w[1]>20.5 and w[4]<25,"the wall is 10 yards back: "..w[1].." to "..w[4]) go(.1)
	end
	scene.cutTo("home") go(1)
	-- hurt: pained face, over on to his back, then a limp that wears off
	local man for _,a in ipairs(scene._actors) do if a.name=="Red9" then man=a end end
	local rolled,pained=0,false
	onFrame=function() if man.fall then rolled=math.max(rolled,man.roll or 0) pained=pained or man.pained end end
	scene.foul({side="home",who="Red9",by="Blue3",how="trip"},false) onFrame=nil
	ok(rolled>150 and pained,"he rolls over in pain: "..rolled)
	go(2.5) ok(not man.fall and (man.limpW or 0)>.5 and man.pained,"up, limping and still sore: "..tostring(man.fall).." "..tostring(man.limpW).." "..tostring(man.pained))
	go(9) ok((man.limpW or 0)==0 and not man.pained,"and it wears off")
	-- THE INJURY (Mark, 27 Dec: "make it tame"): down holding his leg, the physio comes, a bandage and a plaster over his head, then up he gets
	do
		local function has(name) local n=0 for _,p in ipairs(partsMade) do if p.Name==name and p.Parent and not p.dead then n+=1 end end return n end
		for _,c in ipairs({{"home","Red6",false},{"away","Blue6",true}}) do
			local a0 for _,a in ipairs(scene._actors) do if a.name==c[2] then a0=a end end
			local count,t0=#scene._actors,os.clock()
			local came,knelt,sank=99,false,0
			onFrame=function() for _,a in ipairs(scene._actors) do if a.name=="Physio" and a.shown then came=math.min(came,dist(a.shown,a0.shown)) knelt=knelt or a.act~=nil end end sank=math.max(sank,a0.fall or 0) end
			ok(scene.injury(c[1],c[2],c[3])==true,"the injury was shown") onFrame=nil
			local took=os.clock()-t0
			ok(took>(c[3] and 2.5 or 5) and took<(c[3] and 4 or 7),"it takes "..took.." seconds")
			ok(sank>.95 and came<4 and knelt,"down he goes and the physio sees to him: "..sank.." "..came)
			ok(#scene._actors==count,"the physio has gone again")
			ok(a0.hurt and a0.mended and not a0.fall,"up again, bandaged")
			go(1) ok((a0.limpW or 0)>.5,"and limping")
			local top=a0.mended.disc.CFrame.Position ok(top.Y>a0.shown.Y+5 and dist(top,a0.shown)<1,"the plaster floats over him")
			local m=a0.mended scene.sub(c[1],c[2],c[2].."b") go(.2) ok(a0.mended==nil,"the sub hasn't got it") a0.name=c[2]
		end
		local n=0 scene.injury("home","Red6",false,function() n+=1 return n>5 end) ok(n<9,"SKIP ends it") scene.sub("home","Red6","Red6b") go(.2)
		for _,a in ipairs(scene._actors) do if a.name=="Red6b" then a.name="Red6" end end
		ok(scene.injury("home","Nobody",false)==false,"nobody by that name")
		print("PASS the injury: physio, bandage, plaster, SKIP")
	end
	-- injured: a limp to the end, and slower; the sub is fine
	ok(scene.injured("away","Blue8")==true,"he's found")
	local hurt for _,a in ipairs(scene._actors) do if a.name=="Blue8" then hurt=a end end
	local fastest=0 go(15,function() fastest=math.max(fastest,hurt.v and hurt.v.Magnitude or 0) end)
	ok(hurt.limpW==1 and hurt.pained and fastest<14.5,"he limps on: "..fastest)
	scene.sub("away","Blue8","Blue88") go(2) ok(hurt.limpW==0 and not hurt.pained and not hurt.hurt,"the sub doesn't")
	scene.minute(89,"home",0) ok(man.tired>.6 and hurt.tired==0,"tired near the end, a fresh sub isn't")
	-- a header that misses never crosses the line between the posts
	for n=1,8 do
		local side=n%2==0 and "home" or "away" local d=n%2==0 and 1 or -1
		scene.setPiece("corner",side,side=="home" and "Red7" or "Blue7",side=="home" and "Red10" or "Blue10")
		local inside=false local before
		onFrame=function() for _,p in ipairs(partsMade) do if p.Name=="MatchBall" and p.Parent then local q=p.CFrame.Position
			if before and (before.X*d-125)*(q.X*d-125)<0 and math.abs(q.Z)<8.5 and q.Y<10 then inside=true end before=q end end end
		scene.shot({kind="miss",side=side,shooter=side=="home" and "Red10" or "Blue10",who=side=="home" and "Red10" or "Blue10",minute=n,step="end"},false,false)
		onFrame=nil ok(before and not inside,"a miss from a corner stayed out") go(.5)
	end
	-- THE BUG HUNT (29 Dec)
	do
		local function one(name) for _,a in ipairs(scene._actors) do if a.name==name and a.line~="BENCH" then return a end end end
		-- the keeper hurt: he stays in his goal
		local gk=one("Red1") local x0=gk.p.X local far=0
		onFrame=function() if gk.fall then far=math.max(far,math.abs(gk.p.X-x0)) end end
		ok(scene.injury("home","Red1",false)==true,"the keeper's hurt") onFrame=nil ok(far<3,"and he stays in his goal: "..far)
		-- a hurt man sent off takes his plaster with him
		scene.injury("away","Blue4",true) local red=one("Blue4") ok(red.mended~=nil,"a plaster")
		scene.booking({side="away",who="Blue4",card="red"},true) ok(red.sentOff and red.mended==nil,"sent off: no plaster left behind")
		-- the last whistle goes while a card is up: nobody plays on
		scene.finish("0 - 0",0) scene.booking({side="away",who="Blue3",card="yellow"},true) ok(L.on==false,"full time: play stays stopped after a card")
	end
	print(string.format("PASS after-Christmas list: ball turned alone %d of %d",alone,turns))
end
-- fitness from the server's sheet (name and fit beside each other) reaches the 3D men (29 Dec: it never did)
do
	local made=result() for _,e in ipairs(made.homeXI) do if e.name=="Red8" then e.fit=30 end end
	loops={} partsMade={}
	local scene=MD.start(new("Frame"),made,{},{0,0,716,316}) scene.enter() scene.minute(40,"home",0)
	local a,b for _,m in ipairs(scene._actors) do if m.name=="Red8" then a=m elseif m.name=="Red7" then b=m end end
	ok(a.tired>.3 and b.tired==0,"a man at 30% fitness is heavy before half time: "..a.tired)
end
-- HEADERS (Mark, 25 Dec): he jumps, the ball meets his head, and a defender heads it clear when that's what the words say
do
	local scene=start(false) scene.enter() scene.minute(1,"home",0) go(1)
	local L=scene._live
	local by={} for _,a in ipairs(scene._actors) do if a.name then by[a.name]=a end end
	local function headY(a) return a.card and a.card.head.WorldPivot.Position.Y or a.head.CFrame.Position.Y end
	local function matchBall() for _,p in ipairs(partsMade) do if p.Name=="MatchBall" and p.Parent then return p.CFrame.Position end end end
	for n=1,6 do
		local call=({"NEAR","FAR","CROSS"})[n%3+1]
		scene.minute(n,"home",0) go(.5)
		scene.setPiece(call=="CROSS" and "freekick" or "corner","home","Red7","Red10") go(.2)
		local was,stand=L.headed or 0,headY(by.Red10)
		local up,gap,struck=0,nil,false
		onFrame=function() up=math.max(up,headY(by.Red10)-stand) end
		scene.deliver(call,"home","Red10",false)
		scene.shot({kind=({"goal","save","miss"})[n%3+1],side="home",shooter="Red10",who="Red10",against="Blue1",passer="Red7",minute=n,text="Red10..."},false,false,function(headed)
			struck=headed local b=matchBall() local h=by.Red10.shown gap=math.max(math.abs(b.Y-headY(by.Red10)),dist(b,h)) end)
		onFrame=nil
		ok(L.headed==was+1 and struck==true,call..": headed at goal") ok(up>1,"he jumps: "..up) ok(gap<2.6,"off his head, not near it: "..gap)
		go(1)
	end
	-- he takes his time to pick (29 Dec: after 9 seconds the ball was never delivered). The card holds the match; 25 s is the longest
	for _,wait in ipairs({3,12,25}) do
		scene.minute(8,"home",0) go(.5) scene.setPiece("corner","home","Red7","Red10") scene.hold(true) go(wait) scene.hold(false) go(1)
		local b0=scene.ball() scene.deliver("FAR","home","Red10",false)
		ok(dist(scene.ball(),b0)>15,"delivered after "..wait.." s: "..dist(scene.ball(),b0)) go(3)
	end
	-- one that's been and gone isn't brought back by a later card
	scene.minute(8,"home",0) go(.5) scene.setPiece("corner","home","Red7","Red10") go(12) scene.hold(true) go(1) scene.hold(false)
	ok(not (L.setUntil and clock<L.setUntil),"an old corner stays over") go(1)
	-- a corner headed clear: the ball goes away from goal off the defender
	scene.minute(9,"home",0) go(.5) scene.setPiece("corner","home","Red7","Red10")
	local n0=L.headers or 0
	ok(scene.deliver("NEAR","home","Red10",false,"Blue3")==true,"he gets there first")
	go(.6) ok((L.headers or 0)==n0+1,"and heads it") go(1.2) ok(scene.ball().X<112,"away from goal: "..scene.ball().X)
	-- "heads it clear" in open play
	local got,tries=0,8
	for n=1,tries do
		scene.cutTo("home") go(.6)
		local n1=L.headers or 0 scene.onBall("Blue3","away",nil,3,false,nil,true) go(3) if (L.headers or 0)>n1 then got+=1 end
	end
	ok(got>=tries/2,"heads it clear when they say so: "..got.." of "..tries)
	print("PASS headers: "..got.." of "..tries.." cleared on cue")
end
-- KEEPERS STAY HOME (Mark, 23 Dec: "the keeper is getting way out of position and then sliding back super fast"): once play is
-- back after your shot or your save both are in their goals, and in a chance neither is ever dragged along
do
	local scene=start(false) scene.enter() scene.minute(1,"home",0) go(1)
	local gks={} for _,a in ipairs(scene._actors) do if a.line=="GK" then gks[#gks+1]=a end end
	local function home(what) for _,g in ipairs(gks) do ok(dist(g.shown,g.base)<9,what..": keeper "..math.floor(dist(g.shown,g.base)).." studs from home") end end
	local function chance(k,side,by,saver)
		local last,fastest={},0
		onFrame=function(dt) for _,g in ipairs(gks) do if last[g] then fastest=math.max(fastest,dist(g.shown,last[g])/dt) end last[g]=g.shown end end
		scene.shot({kind=k,side=side,shooter=by,who=by,against=saver,minute=3,step="end"},false,false)
		onFrame=nil ok(fastest<20,"a keeper is never dragged along: "..math.floor(fastest).." studs a second")
	end
	scene.lineUp("Red10",false,false) scene.kick({col=1,row=1,keeperCol=2,outcome="miss"}) scene.backToMatch() step(1/60) home("after your shot")
	chance("miss","away","Blue10","Red1") home("after a miss")
	scene.lineUpSave("Blue10",2) scene.runUp(1) scene.save({col=2,row=1,keeperCol=1,outcome="miss",timing="good"}) scene.backToMatch() step(1/60) home("after your save")
	chance("save","home","Red10","Blue1") go(2) home("after a save")
	-- your shot's clock runs out: the stats take it, and play goes on straight after (they stood frozen for two seconds)
	scene.lineUp("Red10",false,false) scene.endShot() chance("miss","home","Red10","Blue1")
	local was,moved={},0 for _,a in ipairs(scene._actors) do was[a]=a.shown end
	go(1) for a,p in pairs(was) do if a.line~="BENCH" and dist(a.shown,p)>1 then moved+=1 end end
	ok(moved>=6,"play goes on after a shot nobody took: "..moved.." men moving")
end
-- ONE MOMENT FOLLOWS ON FROM THE LAST (Mark, 28 Dec: "foul in box, no penalty"; "I'm concerned about continuity")
do
	local half=(modules.GroundPreview.MATCH_LENGTH or 100)/2
	local box,free=half>50 and 28 or 16,half>50 and 48 or 24
	for _,phone in ipairs({false,true}) do
		local scene=start(phone) scene.enter() scene.minute(1,"home",0) go(1)
		local by={} for _,a in ipairs(scene._actors) do if a.name then by[a.name]=a end end
		local l=scene._live
		-- fouls he's only booked for: never in a box, wherever the man was; then a free kick to the side that was fouled
		local worst=0
		for n,x in ipairs(phone and {half-6,-half+20} or {half-6,half-20,0,-half+6}) do for _,c in ipairs({{"home","Red9","Blue3",1},{"away","Blue9","Red3",-1}}) do
			scene.cutTo(c[1]) go(.3)
			local man=by[c[2]]
			scene._move(man,Vector3.new(x,man.p.Y,n*5-15),0)
			onFrame=function() local X=scene.ball().X worst=math.max(worst,math.abs(man.p.X)) end
			scene.foul({side=c[1],who=c[2],by=c[3]},n%2==0)
			onFrame=nil
			local b=scene.ball()
			ok(math.abs(b.X)<half-box,"the ball's not in a box either: "..math.floor(b.X)) ok(b.X*c[4]<half-free,"and no shot from the free kick: "..math.floor(b.X*c[4]))
			local spot=man.p
			scene.booking({side=c[1]=="home" and "away" or "home",who=c[3],card="yellow",against=c[2]},n%2==0,2.5)
			local k=scene.ball() ok(dist(k,spot)<9,"the free kick's where the foul was: "..math.floor(dist(k,spot)))
			local first go(2.5,function() first=first or l.owner end) -- (he jogs to where the ball rolled)
			ok(first and first.side==c[4] and first~=man,"one of his mates takes it: "..tostring(first and first.name))
		end end
		ok(worst<half-box-1,"no foul in a box without a penalty: "..math.floor(worst).." of "..half-box)
		-- your shot, your save: it goes on from what came of it
		for _,mine in ipairs({true,false}) do for _,out in ipairs({"save","miss","post","goal"}) do
			scene.cutTo(mine and "home" or "away") go(.3)
			local d=mine and 1 or -1
			if mine then scene.lineUp("Red10",false,false) scene.kick({col=1,row=1,keeperCol=out=="save" and 1 or 3,outcome=out})
			else scene.lineUpSave("Blue10",1) scene.runUp(1) scene.save({col=1,row=1,keeperCol=out=="save" and 1 or 3,outcome=out,timing="good"}) end
			scene.backToMatch()
			local b,what=scene.ball(),(mine and "your shot, " or "your save, ")..out
			ok(b.X*d>half-box-8,what..": play goes on at that end: "..math.floor(b.X*d))
			if out=="goal" then ok(scene.restarting() and not l.owner,what..": they kick off next") else
				ok(l.owner and l.owner.side==-d and (out=="post" or l.owner.line=="GK"),what..": the right man has it")
				go(1) ok(l.side==-d,what..": and his side keep it")
			end
			if out=="goal" then scene.minute(3,nil,0) go(.5) ok(math.abs(scene.ball().X)<12,"kick off") end
		end end
	end
	print("PASS one moment follows on from the last: no booked foul in a box, a free kick after it, play goes on from your shot and save")
end
-- "JUST HOOFS IT UP THE PITCH!": he really does: the ball leaves him, long and high, for a team-mate well up the pitch
do
	local scene=start(false) scene.enter() scene.minute(1,"home",0) go(1)
	for n=1,4 do
		scene.cutTo("away") go(.4)
		local l=scene._live
		scene.onBall("Red3","home",nil,3) go(1.5)
		local x=scene.ball().X
		scene.onBall("Red3","home",nil,3,false,true)
		local top,far=0,x
		go(3,function() if l.fly then top=math.max(top,l.fly.h) end far=math.max(far,scene.ball().X) end)
		ok(top>=4 and far-x>18,"hoofed: "..math.floor(top).." high, "..math.floor(far-x).." up the pitch")
	end
end
-- HIGHLIGHTS (scene.cutTo): the cut lands in the middle of an attack, whoever's it is, from any mess before it
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter() scene.minute(1,"home",0) go(1)
	for n=1,10 do
		local side=n%2==0 and "away" or "home"
		local d=side=="home" and 1 or -1
		if n==3 then scene.shot({kind="goal",side="home",shooter="Red10",who="Red10",against="Blue1",minute=3,step="end"},false,false) end
		if n==5 then scene.foul({side="home",who="Red9",by="Blue3"},false) end
		scene.cutTo(side)
		local o=scene._live.owner
		ok(o and o.side==d and dist(o.shown,scene.ball())<3,"their man has the ball at his feet")
		local x,moving=o.shown.X*d,0
		for _,a in ipairs(scene._actors) do
			if a.line=="GK" then ok(dist(a.shown,a.base)<1,"keepers in their goals") end
			ok(not a.fall and not a.hold,"nobody left over from the last bit")
			for _,b in ipairs(scene._actors) do if a~=b and a.line~="BENCH" and b.line~="BENCH" and a.line~="REF" and b.line~="REF" then ok(dist(a.shown,b.shown)>1.9,"nobody inside anybody") end end
		end
		go(.25) for _,a in ipairs(scene._actors) do if a.side==d and a.line~="GK" and a.line~="BENCH" and a.line~="REF" and (a.speed or 0)>2 then moving+=1 end end
		ok(moving>=6,"already on the move: "..moving) go(.75)
		ok(scene.ball().X*d>x-1,"and going forward")
	end
end
-- THE KICK OFF: the side whose it is has the ball on the spot, everyone in his own half, then it goes back to a team-mate
for _,side in ipairs({"home","away"}) do
	local d=side=="home" and 1 or -1
	local scene=start(false) scene.enter() scene.kickOff(side) scene.minute(1,side=="home" and "away" or "home",0)
	local l=scene._live local taker=l.owner
	ok(taker and taker.side==d and scene.ball().Magnitude<3,"on the centre spot")
	go(.1) ok(l.view=="KICK","the low camera")
	do -- nobody stands between that camera and the ball
		local c=cams[#cams].CFrame local e=vec(c.X,c.Y,c.Z) local len=math.sqrt(e.X*e.X+e.Z*e.Z)
		ok(e.X*d<0,"from behind the side taking it")
		for _,a in ipairs(scene._actors) do if a.line~="BENCH" then
			local q=a.shown or a.p local u=(q.X*e.X+q.Z*e.Z)/(len*len)
			if u>0 and u<1 and .7+(e.Y-.7)*u<6 then local off=math.abs(q.X*e.Z-q.Z*e.X)/len
				ok(off>(u*len<4 and .7 or 1.7),"a clear sight of the ball: "..a.name.." is "..off.." off the line") end
		end end
	end
	for _,a in ipairs(scene._actors) do if a.line~="BENCH" and a.line~="REF" then ok(a.shown.X*a.side<1.5,"in his own half: "..a.name) end end
	local kept,back=true,false
	go(2.6,function() if l.owner and l.owner.side~=d then kept=false end if l.owner and l.owner~=taker then back=true end end)
	ok(kept and back,"played back to a team-mate, and they keep it") ok(l.view~="KICK","then the match camera")
end
-- A CHANCE IS SEEN FROM CLOSE UP (Mark, 23 Dec: "keep working towards this"): by the time he hits it the camera is in close, his goal
-- and the ball are in the picture, he's not alone in the box, and what comes of it is played out: arms up, hands on heads
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter() scene.minute(1,"home",0) go(1)
	local seen,n,company,goalX=0,0,0,0
	for _,a in ipairs(scene._actors) do if a.line=="GK" then goalX=math.abs(a.base.X)+3 end end
	for m=1,10 do
		local side=m%4<2 and "home" or "away" local d=side=="home" and 1 or -1
		local us,them=side=="home" and "Red" or "Blue",side=="home" and "Blue" or "Red"
		local kind=({"goal","save","miss"})[m%3+1]
		scene.cutTo(side) go(1)
		local view,close,moods=nil,nil,{cheer=0,head=0}
		onFrame=function()
			local up,down=0,0
			for _,a in ipairs(scene._actors) do if a.mood and (a.moodU or 0)>.9 then if a.mood=="cheer" then up+=1 else down+=1 end end end
			moods.cheer,moods.head=math.max(moods.cheer,up),math.max(moods.head,down)
		end
		scene.shot({kind=kind,side=side,shooter=us.."10",who=us.."10",passer=us.."7",against=them.."1",minute=m,text="wide!",step="end"},false,false,function()
			local c=cams[#cams].CFrame
			local g=c:PointToObjectSpace(vec(goalX*d,2,0)) local b=c:PointToObjectSpace(scene.ball())
			n+=1 if g.Z<0 and math.abs(g.X/g.Z)<.85 and b.Z<0 and math.abs(b.X/b.Z)<.95 then seen+=1 end
			for _,a in ipairs(scene._actors) do if a.side==d and a.name~=us.."10" and a.line~="GK" and a.line~="BENCH" and a.p.X*d>25 then company+=1 end end
		end)
		onFrame=nil
		if kind=="goal" then ok(moods.cheer>=2 and moods.head>=2,"a goal: "..moods.cheer.." arms up, "..moods.head.." hands on heads")
		else ok(moods.head>=1,"he can't believe it: "..kind) end
		go(1.5) ok(scene._live.view~="CHANCE","and back to the match camera")
		for _,a in ipairs(scene._actors) do ok(not a.mood,"nobody plays on with his arms up") end
	end
	ok(seen==n and n==10,"his goal and the ball in the picture as he hits it: "..seen.." of "..n)
	ok(company>=15,"team-mates up with him: "..company.." in "..n)
end
-- A PHONE'S PICTURE IS EVEN: with frames that come a hair early or late, the men move on every frame; a phone that can't
-- keep up settles on every 2nd, never 2, 3, 2, 3 (that was a stutter, 23 Dec)
for _,fps in ipairs({60,42,30}) do
	local scene=start(true) scene.enter() scene.minute(1,"home",.01) go(1)
	local gaps,since,last,n,least,most={},0,{},0,99,0
	for f=1,fps*12 do
		step(1/fps*(1+(math.random()-.5)*.06)) since+=1
		local moved=false
		for i,a in ipairs(scene._actors) do if a.line~="BENCH" then if last[i] and (a.shown-last[i]).Magnitude>1e-5 then moved=true end last[i]=a.shown end end
		if moved then if f>fps*7 then least,most=math.min(least,since),math.max(most,since) end since=0 end
	end
	ok(least==most and most==1,fps.." frames a second: men move every "..least.." to "..most.." frames")
end
for _,phone in ipairs({false,true}) do
	local who=phone and "phone (plain men)" or "computer (card men)"
	local scene=start(phone)
	-- nobody left on the centre spot before the walk out
	local middle=0
	for _,p in ipairs(partsMade) do if p.Parent and p.Parent.Name=="MatchMan" and p.Position.Magnitude<5 then middle+=1 end end
	local actors,live=scene._actors,scene._live
	for _,a in ipairs(actors) do ok(a.cf,"everyone has a place from the start: "..tostring(a.name)) end
	scene.enter()
	scene.minute(1,"home",.01)
	go(2)
	local hz=60 -- (a phone that keeps up moves the men every frame too)
	local slide,slideN,low=0,0,99
	local close,fastest,balljump,outs,noone,men,frames,strays,changes=0,0,0,0,0,0,0,0,0 local lost=0
	local prev,prevBall,lastOwner,badKnee,bend={},nil,nil,0,0
	local views,cuts,lastView,lastCut,quickest={},0,"TV",-9,99
	local side,named,right,want,wantUntil="home",0,0,nil,0
	local names={"Red7","Red10","Blue6","Red3","Blue9","Red11","Blue2"}
	go(60,function()
		frames+=1
		if frames%(60*12)==0 then side=side=="home" and "away" or "home" scene.minute(1,side,0) end
		if frames%(60*8)==60 then -- the commentary names a man for 3 s
			named+=1
			local n=names[(named-1)%#names+1]
			want,wantUntil=n,clock+3
			scene.onBall(n,n:sub(1,3)=="Red" and "home" or "away",nil,3)
		end
		if want and clock>=wantUntil-.1 then
			if live.owner and live.owner.name==want then right+=1 end
			want=nil
		end
		if live.view~=lastView then
			cuts+=1 quickest=math.min(quickest,clock-lastCut+(lastView=="ATTACK" and MD.MOVE.cut-MD.MOVE.cutBack or 0)) lastView,lastCut=live.view,clock
		end
		views[live.view or "TV"]=(views[live.view or "TV"] or 0)+1
		if live.view~="TV" then ok(cams[#cams].CFrame.RightVector.X>0 or live.view=="RUNNER" and cams[#cams].CFrame.Position.Z>-28,"left stays left") end
		if frames%(60/hz)~=0 then return end
		local b=scene.ball()
		if prevBall then balljump=math.max(balljump,dist(b,prevBall)*hz) end
		prevBall=b
		if live.owner and live.owner~=lastOwner then changes+=1 lastOwner=live.owner end
		if not live.owner and not live.fly then noone+=1 if not live.chase then lost+=1 end end -- (a pass that missed its man: somebody runs for it)
		if math.abs(b.X)>126 or math.abs(b.Z)>82 then outs+=1 end
		for i,a in ipairs(actors) do
			if a.line~="BENCH" then
				local now={p=a.shown,f={}}
				local v=prev[a] and dist(a.shown,prev[a].p)*hz or 0
				fastest=math.max(fastest,v)
				if a.line=="GK" then strays=math.max(strays,math.abs(a.shown.X-a.base.X)) end
				for j=i+1,#actors do local c=actors[j] if c.line~="BENCH" and dist(a.shown,c.shown)<1.9 then close+=1 end end
				for k,bt in ipairs(boots(scene,a)) do
					local cf=bt.CFrame
					low=math.min(low,(cf*vec(0,-bt.Size.Y/2,0)).Y)
					now.f[k]={cf.Position,planted(a,k)}
					local w=prev[a] and prev[a].f[k]
					if w and w[2] and now.f[k][2] and v>3 then slide+=dist(cf.Position,w[1])*hz/v slideN+=1 end
					-- his knee bends back: the shin hangs behind the thigh's line, never in front of it
					local thigh=a.card and a.card.legs[k].WorldPivot or a.limbs[k==1 and 1 or -1][5].CFrame
					local shin=a.card and a.card.calves[k].WorldPivot or a.limbs[k==1 and 1 or -1][2].CFrame
					local down=thigh:Inverse()*(shin.Position-shin.UpVector)-thigh:Inverse()*shin.Position
					bend=math.max(bend,math.deg(math.atan2(-down.Z,-down.Y))) -- (the thigh's own front is +Z)
					if down.Z>.02 then badKnee+=1 end
				end
				prev[a]=now men+=1
			end
		end
	end)
	print(string.format("%s: planted boot slips %.0f%% of his speed (%d samples), lowest boot %.2f, most knee %.0f, wrong-way knees %d, fastest %.1f, ball fastest %.1f, too close %d of %d, loose ball %.1f%%, off the pitch %d, keeper strays %.1f, %d men had the ball, named man had it %d of %d, cuts %d (quickest %.1f s) TV %d ATTACK %d RUNNER %d",
		who,slide/math.max(slideN,1)*100,slideN,low,bend,badKnee,fastest,balljump,close,men,noone/frames*100,outs,strays,changes,right,named,cuts,quickest,views.TV or 0,views.ATTACK or 0,views.RUNNER or 0))
	ok(middle==0,"nobody standing on the centre spot before the walk out")
	ok(slideN>500 and slide/slideN<.13,"feet stay put on the grass")
	ok(badKnee==0 and bend>75 and bend<140,"knees bend, and the right way")
	ok(low>1.18,"no boots under the grass: "..low)
	ok(close==0,"nobody inside anybody else")
	ok(lost/frames<.02 and noone/frames<.06 and changes>15,"the ball always belongs to somebody, is on its way, or a man is running for it")
	ok(balljump<75 and outs==0,"the ball never jumps and stays on the pitch")
	ok(strays<6,"keepers stay home")
	ok(right==named,"the man the commentary names has the ball")
	ok(quickest>=2.99,"at least 3 s between cuts (1.2 s when the attack is over)")
end
-- a man clean through: the camera drops in behind him
do
	local scene=start(false) scene.enter() scene.minute(1,"home",.01) go(4)
	local seen
	go(4,function()
		for _,a in ipairs(scene._actors) do if a.side==-1 and a.line~="GK" and a.line~="BENCH" and a.p.X>-20 then scene._move(a,vec(-25,1.5,a.p.Z),0) end end
		local o=scene._live.owner
		if o and o.p.X<8 then scene._move(o,vec(9,1.5,0),0) end -- (halfway to the box)
		scene._live.holdUntil=clock+1
		if scene._live.view=="RUNNER" then seen=true ok(cams[#cams].CFrame:PointToObjectSpace(scene.ball()).Z<0,"the ball is in front of the runner's camera") end
	end)
	ok(seen,"RUNNER camera for a man clean through")
end
-- YOUR SHOT and YOUR SAVE: he moves on his own legs (no frozen poses), the net gives and settles, gloves come and go
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter() scene.minute(1,"home",.01) go(1)
	local function alive(name) local n=0 for _,p in ipairs(partsMade) do if p.Name==name and p.Parent and not p.dead then n+=1 end end return n end
	local me,gk
	for _,a in ipairs(scene._actors) do if a.name=="Red10" then me=a elseif a.name=="Red1" then gk=a end end
	local mesh={} for _,p in ipairs(partsMade) do if p.Name=="Mesh" then mesh[p]=p.CFrame.Position end end
	local function netOut() local m=0 for p,at in pairs(mesh) do m=math.max(m,(p.CFrame.Position-at).Magnitude) end return m end
	for _,out in ipairs({"goal","save","miss","post"}) do
		ok(scene.lineUp("Red10",false,false),"lines up") go(.5)
		ok(me.card and not me.star,"a moving body, not a frozen pose") ok(alive("Star")==0,"no frozen men")
		local bend,most=0,0
		onFrame=function() if me.card then
			local th,ca=me.card.legs[1].WorldPivot,me.card.calves[1].WorldPivot
			bend=math.max(bend,math.deg(math.acos(math.clamp(th.UpVector:Dot(ca.UpVector),-1,1)))) end most=math.max(most,netOut()) end
		local t0=clock
		scene.kick({col=3,row=2,keeperCol=1,outcome=out})
		onFrame=nil
		ok(bend>40,"his knee bends as he runs up and strikes it") ok(clock-t0<3.2,"over in 3 s")
		ok((most>.5)==(out=="goal"),"the net gives for a goal only")
		scene.backToMatch() go(1.6)
		ok(netOut()<.001,"the net is back as it was")
		ok((me.card~=nil)==not phone,"phones: the lent body goes back")
	end
	for _,out in ipairs({"save","goal","miss","post"}) do
		ok(scene.lineUpSave("Blue10",1),"lines up") ok(alive("MyGlove")==14,"your gloves") go(.4)
		scene.reach(3,2) scene.runUp(1)
		scene.save({col=3,row=2,keeperCol=3,outcome=out,timing="good"})
		ok(alive("MyGlove")+alive("MySleeve")==0,"gloves gone") ok((gk.hold==true)==(out=="save"),"he holds on to a save")
		scene.backToMatch() go(.5)
	end
	for _,out in ipairs({"save","goal","miss","post","wall"}) do -- a free kick to save (player v player)
		ok(scene.lineUpSave("Blue10",nil,true),"lines up a free kick") go(.4) scene.reach(1,1) scene.runUp(1)
		scene.save({col=1,row=1,keeperCol=1,keeperRow=1,outcome=out,timing="good"})
		ok(alive("MyGlove")+alive("MySleeve")==0,"gloves gone") ok((gk.hold==true)==(out=="save"),"free kick: he holds on to a save only")
		scene.backToMatch() go(.5)
	end
	scene.lineUpSave("Blue10",1) scene.endShot() ok(alive("MyGlove")==0,"gloves gone when it's skipped")
	scene.backToMatch() go(1)
end
-- TACKLES (24 Dec): each one on its own (nothing under the grass, up again after), then open play: every kind turns up,
-- a man who misses doesn't get the ball, and nobody is left lying about
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter()
	local a=scene._actors[10]
	for _,o in ipairs(scene._actors) do if o~=a then scene._move(o,o.p+Vector3.new(0,0,-60),0) end end
	for kind,T in pairs(scene._tackles) do for _,side in ipairs({1,-1}) do -- (leaning either way)
		local x=-5
		scene._move(a,Vector3.new(x,1.5,0),0)
		for _=1,20 do x+=.15 scene._move(a,Vector3.new(x,1.5,0),clock+1/HZ,false,nil,nil,-math.pi/2) go(1/HZ) end
		a.act={kind=kind,t=T,secs=T.secs,s=0,w=0,s1=side}
		local low,most,was,jump=99,0,nil,0
		for _=1,math.ceil(T.secs*HZ)+3 do
			x+=.05
			scene._move(a,Vector3.new(x,1.5,0),clock+1/HZ,false,nil,nil,-math.pi/2) go(1/HZ)
			most=math.max(most,a.act and a.act.w or 0)
			for _,b in ipairs(boots(scene,a)) do
				local q=b.CFrame.Position
				low=math.min(low,(b.CFrame*vec(0,-b.Size.Y/2,0)).Y)
				if was and was[b] then jump=math.max(jump,(q-was[b]).Magnitude*HZ) end
				was=was or {} was[b]=q
			end
		end
		ok(low>1.2,kind..": a boot under the grass "..low) ok(most>.98,kind.." is seen") ok(not a.act,kind.." is over")
		ok(jump<45,kind..": a boot jumps "..jump)
		end
	end
	scene=start(phone) scene.enter()
	local seen,last,down,left={},{},{},0
	onFrame=function()
		for _,m in ipairs(scene._actors) do
			if m.act and m.act~=last[m] then
				last[m]=m.act seen[m.act.kind]=(seen[m.act.kind] or 0)+1
				if m.act.kind=="miss" or m.act.kind=="lunge" then ok(scene._live.owner~=m,"he missed: it isn't his") end
				ok(m.line~="GK" and m.line~="REF" and m.line~="BENCH","only players tackle: "..m.line)
			end
			down[m]=m.act and (down[m] or 0)+1/HZ or 0
			ok(down[m]<1.7,"he gets up: "..tostring(m.act and m.act.kind))
		end
	end
	local kinds,words=0,{}
	for m=1,120 do -- 45 as a rule; longer only until eight kinds, a slide and an interception have turned up (Studio's random numbers fall differently)
		scene.minute(m,m%2==0 and "away" or "home",.01) go(4)
		kinds=0 for _ in pairs(seen) do kinds+=1 end
		if m>=45 and kinds>=8 and seen.intercept and seen.slide then break end -- (24 Dec: once 62 tackles without a slide, by chance)
	end
	onFrame=nil
	for k,n in pairs(seen) do words[#words+1]=k.." "..n end
	table.sort(words)
	ok(kinds>=8,"not enough kinds of tackle: "..table.concat(words,", "))
	ok(seen.intercept and seen.slide and (seen.miss or seen.lunge) and (seen.block or seen.poke),"the usual ones: "..table.concat(words,", "))
	print("PASS tackles ("..(phone and "phone" or "computer").."), 3 minutes of open play: "..table.concat(words,", "))
end
-- FOULS YOU CAN SEE: they meet, he goes down (once), stays down, gets up when play goes on
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter()
	for _,c in ipairs({{"home","Red10","Blue3","penalty"},{"away","Blue9","Red4",nil},{"home","Red9",nil,"freekick"},{"home","Nobody","Noone","penalty"},{"away","Blue1","Red1",nil}}) do
		for _,fast in ipairs({false,true}) do
			scene.minute(1,c[1],.01) go(1)
			local man,by,low,arms,falls,near,heads,was=nil,nil,99,0,0,99,0,false
			for _,a in ipairs(scene._actors) do if a.name==c[2] and a.line~="GK" then man=a elseif a.name==c[3] and a.line~="GK" then by=a end end
			onFrame=function()
				arms=0
				for _,a in ipairs(scene._actors) do
					if a.fall then man=man or a ok(a==man,"only the man fouled goes down") if not was then falls+=1 was=true end end
					if a.appeal then arms+=1 end
				end
				if man and by then near=math.min(near,dist(man.shown,by.shown)) end
				if man and man.fall then
					for _,b in ipairs(boots(scene,man)) do low=math.min(low,b.CFrame.Position.Y) end
				end
				local cam=cams[#cams] ok(cam.CFrame:PointToObjectSpace(scene.ball()).Z<0,"the ball is in front of the camera")
				for _,a in ipairs(scene._actors) do if a.line~="BENCH" and a.shown then heads=math.max(heads,20-dist(a.shown,cam.CFrame.Position)) end end
			end
			local t0=clock
			hows=(hows or 0)+1
			local how=({"trip","slide","pull","push"})[hows%4+1] -- (they come round differently for each foul)
			scene.foul({side=c[1],who=c[2],by=c[3],spot=c[4],how=how},fast)
			ok(scene._live.foulHow==how,"the foul it was told")
			onFrame=nil
			local took=clock-t0
			ok(took<(fast and 1.35 or 3.7) and took>.8,"over in time: "..took)
			ok(man and falls==1,"down once") ok(man.fall and man.fall>.99,"he stays down for the whistle") ok(arms==2,"two mates appeal")
			ok(low>1.2,"nobody goes under the grass: "..low)
			if by then ok(near<2.6 and near>1.6,"their legs meet, not their bodies: "..near) end
			local x=man.p.X*(c[1]=="home" and 1 or -1)
			if c[4]=="penalty" then ok(x>97 and x<122,"in the box: "..x) elseif c[4]=="freekick" then ok(x>74 and x<108,"in shooting range: "..x) end
			go(2) ok(not man.fall,"up again when play goes on")
			for _,a in ipairs(scene._actors) do ok(not a.appeal,"arms down again") end
		end
	end
	scene.minute(1,"home",.01) go(1)
	-- a shot straight after a foul: he's up on his feet for it, he doesn't take it lying down
	do
		local man for _,a in ipairs(scene._actors) do if a.name=="Red10" then man=a end end
		scene.foul({side="home",who="Red10",by="Blue3"},false) scene.booking({side="away",who="Blue3",card="yellow"},false,2)
		local flat,t1=0,clock onFrame=function() if man.fall and clock-t1>.4 then flat+=1 end end
		scene.shot({kind="goal",side="home",shooter="Red10",who="Red10",against="Blue1",minute=3,passer="Red7",step="end"},false,false)
		onFrame=nil ok(flat==0 and not man.fall,"up on his feet to shoot: "..flat) scene.minute(4,"home",.01) go(1)
	end
	-- a ball in the air when a chance starts, or when nobody's passing it any more, comes down: it never snaps to the grass (29 Dec)
	do
		local mb for _,p in ipairs(partsMade) do if p.Name=="MatchBall" and p.Parent then mb=p end end
		local function high() -- a long pass, stopped at its highest
			scene.minute(6,"home",.01) go(1.2)
			local l=scene._live local man for _,a in ipairs(scene._actors) do if a.name=="Red10" then man=a end end
			local from=scene.ball() local to=Vector3.new(from.X+(from.X>0 and -50 or 50),from.Y,from.Z*.5)
			l.owner,l.chase,l.focus,l.keep,l.hands=nil,nil,nil,nil,0
			l.fly={man=man,speed=50,from=from,to=to,at=clock,secs=1.2,h=9} go(.6)
			return mb.CFrame.Position.Y-2.2
		end
		for _,how in ipairs({"a chance","nobody's ball"}) do
			local up=high() ok(up>5,how..": it's up there: "..up)
			local last2,snap=mb.CFrame.Position.Y,0
			onFrame=function() local y=mb.CFrame.Position.Y snap=math.max(snap,last2-y) last2=y end
			if how=="a chance" then scene.shot({kind="save",side="home",shooter="Red9",who="Red9",against="Blue1",minute=6,step="end"},false,false)
			else scene._live.fly=nil go(1) ok(mb.CFrame.Position.Y<2.6 or scene._live.fly or scene._live.keep,how..": down on the grass") end
			onFrame=nil
			ok(snap<1.6,how..": it comes down, no snap: "..snap)
		end
		scene.minute(7,"home",.01) go(1)
	end
	-- the free kick after a booking (Mark, 28/29 Dec, continuity): it's taken from where the ball rolled to, nobody sees it hop, and one of the
	-- side that was fouled gets to it and plays it
	for n,how in ipairs({"trip","slide","pull","push"}) do for _,fast in ipairs({false,true}) do
		local side=n%2==0 and "home" or "away"
		local who,by=side=="home" and "Red10" or "Blue10",side=="home" and "Blue3" or "Red3"
		scene.minute(5,side,.01) go(1.5)
		scene.foul({side=side,who=who,by=by,how=how},fast)
		local b=scene.ball() local last2,hop=b,0
		onFrame=function() local q=scene.ball() hop=math.max(hop,math.sqrt((q.X-last2.X)^2+(q.Z-last2.Z)^2)) last2=q end
		scene.booking({side=side=="home" and "away" or "home",who=by,card="yellow",minute=5},fast)
		ok(hop<.5,how.." "..tostring(fast)..": the ball stays where it rolled to: "..hop)
		local t2,took=clock,nil
		local me=side=="home" and 1 or -1
		onFrame=function() if not took and scene._live.owner then took={clock-t2,scene._live.owner.side} end end
		go(5) onFrame=nil
		ok(took and took[2]==me and took[1]<3.2,how.." "..tostring(fast)..": their free kick, taken: "..tostring(took and took[1]).." s, side "..tostring(took and took[2]))
		print(string.format("  free kick after a booking (%s%s): picked up after %.1f s",how,fast and ", fast" or "",took[1]))
	end end
	local t0,n=clock,0
	scene.foul({side="home",who="Red10",by="Blue3",spot="penalty"},false,function() n+=1 return n>5 end)
	ok(clock-t0<.3,"SKIP ends it") go(1)
	-- the penalty: he walks up, keeper goes after the kick and stays down when he's beaten
	scene.lineUp("Red10",true,false)
	local me,gk for _,a in ipairs(scene._actors) do if a.name=="Red10" then me=a elseif a.name=="Blue1" then gk=a end end
	local x0=me.p.X go(1.5) ok(me.p.X-x0>4,"he walks up to it")
	local still=gk.p local kicked,moved
	local b0=scene.ball()
	t0=clock onFrame=function() if not moved and math.abs(gk.shown.Z-still.Z)>.8 then moved=clock-t0 end end
	scene.kick({col=3,row=1,keeperCol=1,outcome="goal"}) onFrame=nil
	ok(moved and moved>.6,"the keeper waits for the kick: "..tostring(moved))
	scene.backToMatch() go(1)
end
-- OFFSIDE AND DIVES YOU CAN SEE (Mark, 25 Dec: "only when the men on the pitch really look offside"; "no contact")
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter()
	local count=#scene._actors
	local by={} for _,a in ipairs(scene._actors) do if a.line~="BENCH" then by[a.name]=a end end
	local function out(a) return a.line~="BENCH" and a.line~="REF" and a.line~="GK" end
	local function flagTop() local y=0 for _,p in ipairs(partsMade) do if p.Name=="LineFlag" and p.Parent and math.abs(p.Position.X)<200 and math.abs(p.Position.Z)<200 then y=math.max(y,p.Position.Y) end end return y end
	local function marks() local n=0 for _,p in ipairs(partsMade) do if p.Name=="OffsideLine" and p.Parent and not p.dead and p.Transparency<.5 then n+=1 end end return n end
	for _,c in ipairs({{"home","Red10","Red7",1},{"away","Blue11","Blue6",-1},{"home","Red11","Nobody",1}}) do
		for _,fast in ipairs({false,true}) do
			scene.minute(1,c[1],.01) go(1)
			local man,d=by[c[2]],c[4]
			local played,called,top,shown,calls=nil,nil,0,0,0
			local was={}
			local t0=clock
			onFrame=function()
				local b=scene.ball()
				if not played and marks()>0 then -- the moment it's hit
					played=true
					for _,a in ipairs(scene._actors) do if out(a) and a~=man then
						if a.side==-d then ok(man.shown.X*d-a.shown.X*d>6,"past every defender: "..a.name.." "..(man.shown.X-a.shown.X)*d)
						else ok(a.shown.X*d<man.shown.X*d-9,"his mates are onside: "..a.name) end
					end end
					ok(man.shown.X*d>b.X*d+6 and man.shown.X*d>0,"in front of the ball, in their half")
				end
				shown=math.max(shown,marks()) top=math.max(top,flagTop())
				-- one cut at the start, then everybody runs: nobody jumps
				for _,a in ipairs(scene._actors) do if out(a) then
					if was[a] and clock-t0>.1 then ok(dist(a.shown,was[a])<1,"nobody jumps: "..a.name.." "..dist(a.shown,was[a])) end
					was[a]=a.shown
				end end
				local list={} for _,a in ipairs(scene._actors) do if out(a) then list[#list+1]=a end end
				if not called then for i=1,#list do for j=i+1,#list do ok(dist(list[i].shown,list[j].shown)>1.6,"nobody inside anybody: "..list[i].name.." "..list[j].name) end end end
			end
			ok(scene.offside({kind="offside",side=c[1],who=c[2],passer=c[3]},fast,nil,function() calls+=1 called=clock-t0 end)==true,"it was shown") onFrame=nil
			local took=clock-t0
			ok(took>(fast and 2 or 4) and took<(fast and 3 or 6),"it takes "..took)
			ok(played and calls==1 and called>took*.25 and called<took*.6,"called once, after it's played")
			ok(top>8 and shown==1 and marks()==0,"the flag goes up over his head, one line across the pitch, gone after: "..top)
			ok(#scene._actors==count,"the linesman has gone")
			local L=scene._live
			ok(L.owner and L.owner.side==-d and L.side==-d,"their free kick")
			for _,a in ipairs(scene._actors) do if out(a) and a.side==d then ok(dist(a.shown,scene.ball())>9,"his side keep off it: "..a.name.." "..dist(a.shown,scene.ball())) end end
			local taker,away=L.owner,false
			scene.minute(2,c[1],.01) -- (the minute's attack was the other side's: they don't nick it back)
			go(1.2,function() if L.owner~=taker then away=true end ok(not L.owner or L.owner.side==-d,"and they keep it for a moment") end)
			ok(away,"he plays it") go(1)
		end
	end
	local n=0 scene.offside({side="home",who="Red10",passer="Red7"},false,function() n+=1 return n>5 end)
	ok(n<9 and #scene._actors==count and marks()==0,"SKIP ends it") go(1)
	ok(scene.offside({side="home",who="Nobody"},false)==false,"nobody by that name")
	-- the dive: nobody anywhere near him, down he goes, waved away (or left for the card)
	for _,c in ipairs({{"home","Red9","Blue3",1,"dive"},{"away","Blue10","Red4",-1,"card"}}) do
		for _,fast in ipairs({false,true}) do
			scene.minute(3,c[1],.01) go(1)
			local man,ref=by[c[2]],by.Referee
			local close,low,calls,arm=99,0,0,0
			local t0=clock
			onFrame=function()
				if clock-t0<.1 then return end
				for _,a in ipairs(scene._actors) do if a~=man and a.line~="BENCH" and a.shown then close=math.min(close,dist(a.shown,man.shown)) end end
				low=math.max(low,man.fall or 0) arm=math.max(arm,ref.signal or 0)
			end
			ok(scene.dive({kind=c[5],side=c[1],who=c[2],near=c[3]},fast,nil,function() calls+=1 end)==true,"it was shown") onFrame=nil
			local took=clock-t0
			ok(took>(fast and 1.7 or 3.5) and took<(fast and 2.7 or 5),"it takes "..took)
			ok(close>5,"nobody touched him: "..close) ok(low>.95 and calls==1,"down he goes: "..low)
			ok((arm>.6)==(c[5]=="dive"),"waved away, unless the card's coming: "..arm)
			if c[5]=="card" then scene.booking({side=c[1],who=c[2],card="yellow",dive=true},fast,1) end
			go(2.5) ok(not man.fall and not man.hurt and (man.limpW or 0)<.05,"up again, nothing wrong with him")
			for _,a in ipairs(scene._actors) do ok(not a.appeal and not a.signal,"arms down again") end
		end
	end
	n=0 scene.dive({kind="dive",side="home",who="Red9",near="Blue3"},false,function() n+=1 return n>5 end) ok(n<9,"SKIP ends it") go(1)
	print("PASS offside and dives ("..(phone and "phone" or "computer")..")")
end
-- CHANCES, PASSES and DELIVERIES move at the speed his legs can go, and the ball leaves when a boot meets it
for _,phone in ipairs({false,true}) do
	local scene=start(phone)
	local SPRINT=(MD.MOVE.match or MD.MOVE).sprint -- (the big pitch has its own speeds)
	local prev,on,NOWM={},false,0
	local function watch(what)
		prev={} local w={men=0,ball=0,n=0,slow=0} local lastB,t0=nil,clock
		onFrame=function(dt)
			dt=dt or 1/HZ
			for _,a in ipairs(scene._actors) do
				if a.line~="BENCH" and a.line~="GK" and a.shown then
					if prev[a] then local v=dist(a.shown,prev[a])/dt w.men=math.max(w.men,v) w.n+=1 if v>SPRINT*1.25 then w.slow+=1 end if v>SPRINT*1.6 and (w.told or 0)<4 then w.told=(w.told or 0)+1 FASTS=(FASTS or '')..string.format(' [%s m%s %.1f at %.2f s, x %.0f z %.0f]',a.name,tostring(NOWM),v,clock-t0,a.shown.X,a.shown.Z) end end
					prev[a]=a.shown
				end
			end
			local b=scene.ball() if lastB then local v=dist(b,lastB)/dt w.ball=math.max(w.ball,v) if v>150 and #(FASTB or '')<200 then FASTB=(FASTB or '')..string.format(' [m%s %.0f at %.2f s, %.0f,%.0f,%.0f to %.0f,%.0f,%.0f]',tostring(NOWM),v,clock-t0,lastB.X,lastB.Y,lastB.Z,b.X,b.Y,b.Z) end end lastB=b
		end
		return w,function() onFrame=nil w.secs=clock-t0 return w end
	end
	local walk,stop=watch() scene.enter() stop()
	local worst,ball,fastMen,n,longest,sum,count=0,0,0,0,0,0,0
	local hits,hitAt=0,0
	local texts={miss={"X shoots... just wide!","X blazes it over the bar!","X hits the post!"},goal={"X scores!"},save={"saved!"}}
	for m=1,18 do
		local side=m%2==0 and "home" or "away"
		local us,them=side=="home" and "Red" or "Blue",side=="home" and "Blue" or "Red"
		NOWM=m
		scene.minute(m,m%5==0 and (side=="home" and "away" or "home") or side,.01) go(1+m%4)
		local kind=({"goal","save","miss"})[m%3+1]
		local who=us..({10,11,7,3})[m%4+1]
		if m%4<2 then scene.onBall(who,side,them.."3",2) go(m%3==0 and .3 or 1.6) end
		local w,done=watch()
		if scene.far(side) then scene.cutTo(side) end -- (as the match screen does)
		scene.shot({kind=kind,side=side,shooter=who,who=who,passer=us..({7,6,8})[m%3+1],against=them.."1",minute=m,text=texts[kind][m//3%#texts[kind]+1]},false,false,function() hits+=1 hitAt=clock end)
		ok(hits==m and clock-hitAt>.3 and clock-hitAt<2.5,"told once, as he hits it: "..hits.." of "..m..", "..clock-hitAt)
		done()
		worst,ball,fastMen,n,longest=math.max(worst,w.men),math.max(ball,w.ball),fastMen+w.slow,n+w.n,math.max(longest,w.secs)
		sum+=w.secs count+=1
	end
	local send=0
	for _,c in ipairs({"NEAR","FAR","SHORT","CROSS","SHORT"}) do
		scene.minute(50,"home",.01) go(1)
		scene.setPiece(c=="CROSS" and "freekick" or "corner","home","Red7","Red10")
		for _,a in ipairs(scene._actors) do if a.name=="Red10" then ok(a.shown.X>(c=="CROSS" and 90 or 97),c..": he's in the box, waiting for it: "..a.shown.X) end end
		local w,done=watch() scene.deliver(c,"home","Red10",false) done() send=math.max(send,w.men)
		if c~="SHORT" then
			-- the shot off it: he hits it where it reached him, straight away, and never comes back out for it (23 Dec)
			local red for _,a in ipairs(scene._actors) do if a.name=="Red10" then red=a end end
			local met,t0,hitAt,hitFrom=red.shown,clock,nil,nil
			scene.shot({kind="miss",side="home",shooter="Red10",who="Red10",passer="Red7",against="Blue1",minute=50,text="Red10 shoots... just wide!"},false,false,function() hitAt,hitFrom=clock,red.shown end)
			ok(hitAt-t0<.8,c..": hit as it arrives: "..(hitAt-t0)) ok(dist(met,hitFrom)<7.6 and hitFrom.X>met.X-2.5,c..": hit where it reached him, "..dist(met,hitFrom)) -- (a cross is still in the air here: he runs on to it for .36 s more, 20 a second at most)
		end
		go(.5)
	end
	-- passes in open play: he faces the way the ball goes as it leaves him
	local off,passes,last,lastAt=0,0,nil,nil
	scene.minute(60,"home",.01)
	go(40,function()
		local f=scene._live.fly
		if f and f~=last and f.kicker and clock>=f.at then
			last=f passes+=1
			local x,z=f.to.X-f.from.X,f.to.Z-f.from.Z
			local l=math.sqrt(x*x+z*z)
			if l>1 then local y=f.kicker.yaw off+=(-math.sin(y)*x-math.cos(y)*z)/l end
			ok(dist(f.from,f.kicker.shown)<3.4,"the ball leaves from his feet: "..dist(f.from,f.kicker.shown))
		end
	end)
	print(string.format("CHANCES %s: fastest man %.1f, over a sprint %d of %d, ball %.0f, longest %.1f s, average %.1f s; deliveries fastest %.1f; walk on %.1f; %d passes facing %.2f (1 = straight at it)",phone and "phone" or "computer",worst,fastMen,n,ball,longest,sum/count,send,walk.men,passes,off/math.max(passes,1)))
	ok(worst<SPRINT*1.75,"nobody slides in a chance: "..worst..(FASTS or "")) ok(fastMen/n<.02,"hardly ever over a sprint") ok(ball<150,"the ball flies, it doesn't jump: "..ball..(FASTB or ""))
	ok(longest<6.1,"a chance isn't dragged out: "..longest) ok(send<SPRINT*1.75,"nobody slides on to a corner: "..send) -- (5.6 until 23 Dec, when a goal got half a second more: he runs off, arms up)
	ok(passes>15 and off/passes>.85,"he faces his pass")
end
-- the box: nobody camps on the keeper, defenders take a man each, and the attack camera lets go in time
do
	local scene=start(false) scene.enter() scene.minute(1,"home",.01) go(2)
	local near,frames,marks,late,side,f=0,0,0,0,"home",0
	go(60,function()
		f+=1
		if f%(60*12)==0 then side=side=="home" and "away" or "home" scene.minute(1,side,0) end
		frames+=1
		for _,k in ipairs(scene._actors) do if k.line=="GK" then for _,a in ipairs(scene._actors) do
			if a~=k and a.line~="BENCH" and a~=scene._live.owner and dist(a.shown,k.shown)<4 then near+=1 end end end end
		for _ in pairs(scene._live.marks or {}) do marks+=1 end
		if scene._live.view=="ATTACK" and math.abs(scene.ball().X)<88 then late+=1 end
	end)
	print(string.format("the box: %.3f men within 4 of a keeper, %.1f men marked, attack camera on with the ball gone %.1f%%",near/frames,marks/frames,late/frames*100))
	ok(near/frames<.05,"room for the keepers") ok(marks/frames>.8,"defenders mark") ok(late/frames<.03,"the attack camera lets go")
end
-- Reduced Motion: the TV camera only
services.GuiService.ReducedMotionEnabled=true
do
	local scene=start(false) scene.enter() scene.minute(1,"home",.01)
	go(20,function() ok(scene._live.view=="TV" or scene._live.view==nil,"Reduced Motion: TV only") end)
end
-- THE EVENING: sky all round, lamps, people at the rail, never too dark
do
	local old,oldLights=LEVEL,LIGHTS
	local function look(phone,level,lights)
		LEVEL,LIGHTS=level,lights
		local scene=start(phone)
		local view=cams[#cams].Parent
		local n={} local terraces,rail={},{}
		for _,p in ipairs(partsMade) do if p.Parent then n[p.Name]=(n[p.Name] or 0)+1
			if p.Name=="Terrace" then terraces[#terraces+1]=p end
			if p:GetAttribute("Seat") and p.Name:find("Head") then rail[#rail+1]=p end end end
		return view,n,terraces,rail,scene
	end
	local function bright(c) return c.R*.3+c.G*.59+c.B*.11 end
	for _,phone in ipairs({false,true}) do
		local people={}
		for level=0,4 do
			for _,lights in ipairs({0,2}) do
				local v,n,terraces,rail=look(phone,level,lights)
				local at=(phone and "phone" or "computer").." stands "..level.." lights "..lights
				ok(bright(v.Ambient)>.52 and bright(v.LightColor)>.85,at..": too dark to see the players")
				ok((n.Sky or 0)>=32 and (n.Town or 0)>=16,at..": no sky or town")
				ok((n.FloodlightLamp or 0)>0==(lights>0),at..": lamps only when they've been bought")
				ok(not n.LampGlow,at..": glow balls show as hard rings")
				for _,p in ipairs(partsMade) do if p.Parent and (p.Name=="Sky" or p.Name=="Town") then ok(not(p.Material and p.Material.Name=="Neon"),at..": a Neon sky comes out hot pink") end end
				local extra=(n.Sky or 0)+(n.Town or 0)+(n.TownWindow or 0)
				ok(extra<=(phone and 70 or 145),at..": too many parts, "..extra)
				-- every floodlight head looks at the middle of the pitch, lamps on the pitch side of it
				for _,p in ipairs(partsMade) do if p.Parent and p.Name=="LampFrame" then
					local cf=p.CFrame local to=(vec(0,1.4,0)-cf.Position).Unit
					ok((cf*CFrame.new(0,0,-1)).Position:Dot(to)-cf.Position:Dot(to)>.999,at..": a floodlight isn't pointing at the pitch")
					local lit=0
					for _,l in ipairs(partsMade) do if l.Parent and l.Name=="FloodlightLamp" and (l.CFrame.Position-cf.Position).Magnitude<6 then
						lit+=1 ok((l.CFrame.Position-cf.Position):Dot(to)>.7,at..": a lamp is on the back of its frame") end end
					ok(lit==6,at..": six lamps a tower")
				end end
				local glow=v:FindFirstChild("EveningGlow")
				ok(glow and glow.ZIndex==v.ZIndex,at..": no glow along the top")
				for _,f in ipairs(rail) do
					local q=f.CFrame.Position
					ok(math.abs(q.X)>math.min(56,99) or math.abs(q.Z)>34,at..": somebody's standing on the pitch")
				end
				if lights==0 then people[level]=#rail end
			end
		end
		if not phone then print("people at the rail by stand level",people[0],people[1],people[2],people[3],people[4]) end
	end
	-- FRAME RATE (Mark: "make sure the changes don't mess with the frames and speed"): a limit on what's drawn and what's moved a frame.
	-- Over it? Take something else out, don't raise it.
	for _,c in ipairs({{true,0,0,1600,720},{true,4,2,3100,760},{false,0,0,2900,1620},{false,4,2,4650,1690}}) do -- (25 Dec: 1500, 2620, 2720 and 3600 before the bigger pitch's fuller stands, which Mark asked for: 60 frames a second in Studio with them. No higher)
		LEVEL,LIGHTS=c[2],c[3]
		local scene=start(c[1]) scene.enter()
		local drawn,moved=0,0
		for _,p in ipairs(partsMade) do if p.Parent then drawn+=1 ok(p.Name~="Coach" and p.Name~="Window","the bus and back windows go once it has pulled in") end end
		scene.minute(1,"home",.01) for _=1,30 do step(1/60) end
		local set=IM.__newindex
		IM.__newindex=function(o,k,v) if k=="CFrame" and o.isPart then moved+=1 end set(o,k,v) end
		for _=1,60 do step(1/60) end
		IM.__newindex=set
		local what=(c[1] and "phone" or "computer").." stands "..c[2]
		ok(drawn<=c[4],what..": too much to draw, "..drawn) ok(moved/60<=c[5],what..": too much moving, "..moved/60)
		print(what,"drawn "..drawn,"moved a frame "..math.floor(moved/60))
	end
	-- still: nothing of the evening moves once it's built
	local _,_,_,_,scene=look(false,0,2)
	local where={}
	for _,p in ipairs(partsMade) do if p.Name=="Sky" or p.Name=="Town" or p.Name=="LampGlow" then where[p]=p.CFrame end end
	scene.enter() scene.minute(1,"home",.01) for _=1,120 do step(1/60) end
	for p,cf in pairs(where) do ok(p.CFrame==cf and p.Parent,"the "..p.Name.." moved") end
	LEVEL,LIGHTS=old,oldLights
end
-- GOALS: once the camera has swung in, nobody stands between it and the scorer, and none of the other team is in the hug
do
	local worst=0
	for n,o in ipairs({{"home","Red9","aeroplane",true},{"away","Blue10","knee-slide",true},{"home","Red7","backflip",false}}) do
		local scene=start(o[4]) scene.noPip=true scene.enter()
		scene.minute(n+3,o[1],0) go(1) scene.cutTo(o[1]) go(1)
		scene.shot({kind="goal",side=o[1],shooter=o[2],who=o[2],against=o[1]=="home" and "Blue1" or "Red1",minute=n+3,step="end"},false,false)
		local him for _,a in ipairs(scene._actors) do if a.name==o[2] then him=a end end
		local cam,t,hidden,n2=cams[#cams],0,0,0
		onFrame=function(dt) t+=dt n2+=1
			local c,p=cam.CFrame.Position,him.shown
			local l=vec(p.X-c.X,0,p.Z-c.Z) local far=l.Magnitude l=l/far
			local hit=false
			for _,a in ipairs(scene._actors) do if a~=him and a.shown and a.line~="BENCH" then
				local off=vec(a.shown.X-c.X,0,a.shown.Z-c.Z) local ahead=off:Dot(l)
				if ahead>1 and ahead<far-1.2 and (off-l*ahead).Magnitude<1.1+ahead*.02 then hit=true end
				if t>1.2 and a.side~=him.side then ok((a.shown-p).Magnitude>=4,"one of the other team in the celebration: "..tostring(a.name)) end
			end end
			if hit then hidden+=1 ok(t<1.1,o[2]..": somebody in front of the scorer after "..t.." s") end
		end
		scene.celebrate({kind="goal",side=o[1],shooter=o[2],who=o[2]},o[3],false,2.6)
		onFrame=nil ok(n2>60,"the celebration ran") worst=math.max(worst,hidden)
	end
	ok(worst<=40,"the scorer is hidden too long: "..worst.." frames")
	print("PASS goals: scorer hidden "..worst.." frames at most")
end
-- ALIVE (Mark, 25 Dec: "smoother movement like this"): heads go to the ball, nobody stands like a post, first touches, and no jolts
do
	local scene=start(false) scene.enter() scene.minute(1,"home",.01) go(1)
	local seen,near,traps,kicks,still,bent=0,0,0,0,0,0
	local jolts,last,f={},{},0
	onFrame=function() f+=1
		local b=scene.ball()
		for i,a in ipairs(scene._actors) do local c=a.card
			if c and a.line~="BENCH" and a.shown and not a.act and not a.fall then
				local h=c.head.WorldPivot
				local to=vec(b.X-a.shown.X,0,b.Z-a.shown.Z)
				local v=h.LookVector*-1 -- (his face is on +Z)
				if to.Magnitude>6 then
					local body=vec(-math.sin(a.yaw),0,-math.cos(a.yaw))
					if body:Dot(to.Unit)>.55 then seen+=1 if vec(v.X,0,v.Z).Unit:Dot(to.Unit)>.8 then near+=1 end end
				end
				ok(math.abs(a.gaze or 0)<=70 and (h.Position-c.body.WorldPivot.Position).Magnitude<1.7,"his head's on his shoulders")
				if (a.trapA or 0)>.5 then traps+=1 end
				if math.abs(a.kickA or 0)>.4 then kicks+=1 end
				if (a.gait or 0)<.05 and (a.idle or 0)>.9 then still+=1 if h.Position.Y-a.shown.Y<c.L+.84+.225+.76+1.48-.04 then bent+=1 end end
				local q=c.fores[1].WorldPivot.Position-a.shown
				local l=last[i]
				if l and l.f==f-1 then local sp=(q-l.p)*60 if l.v then table.insert(jolts,(sp-l.v).Magnitude) end last[i]={p=q,v=sp,f=f} else last[i]={p=q,f=f} end
			end
		end
	end
	for m=2,5 do go(9) scene.minute(m,m%2==0 and "away" or "home",.01) end
	onFrame=nil
	table.sort(jolts)
	ok(seen>5000 and near/seen>.85,"they watch the ball: "..near.." of "..seen)
	ok(traps>10,"somebody takes a pass down with a foot up: "..traps) ok(kicks>10,"and hits one with his whole body: "..kicks)
	ok(still>50 and bent/still>.95,"soft knees standing about: "..bent.." of "..still)
	ok(jolts[#jolts*99//100]<4 and jolts[#jolts*999//1000]<10,"his hands don't jolt: "..jolts[#jolts*999//1000])
	print("PASS alive: "..math.floor(near/seen*100).."% watching the ball, "..traps.." frames of first touches, hands' worst jolts "..math.floor(jolts[#jolts*999//1000]*10)/10)
end
-- NO CROWDING (Mark, 25 Dec: "stop them crowding round the ball"): the man on it, one opponent, seldom a third; and no knots elsewhere
do
	local scene=start(false) scene.enter() scene.minute(1,"home",.01) go(4)
	local n,busy3,busy5,knots=0,0,0,0
	local f=0
	onFrame=function() f+=1 if f%6>0 then return end n+=1
		local b,near=scene.ball(),0
		local men={} for _,a in ipairs(scene._actors) do if a.line~="BENCH" and a.line~="GK" and a.shown then table.insert(men,a) end end
		for _,a in ipairs(men) do
			if a.line~="REF" and dist(a.shown,b)<6 then near+=1 end
			local k=0 for _,c in ipairs(men) do if c~=a and dist(a.shown,c.shown)<5 then k+=1 end end
			if k>=2 then knots+=1 end
		end
		if near>=3 then busy3+=1 end if near>=5 then busy5+=1 end
	end
	for m=2,8 do go(14) scene.minute(m,m%2==0 and "away" or "home",.01) end
	onFrame=nil
	ok(n>500 and busy3/n<.12,"three or more round the ball: "..busy3.." of "..n) ok(busy5/n<.02,"five round the ball: "..busy5)
	ok(knots/n<.5,"men standing in knots: "..knots/n)
	print("PASS no crowding: 3 or more round the ball "..math.floor(busy3/n*100).."% of the time, men in knots "..math.floor(knots/n*100)/100)
end
-- THE KEEPER'S HANDS (Mark, 27 Dec: "the dive reaches the ball, then it jumps to his stomach"): from the catch until he lets it go the ball is
-- within reach of both his hands, in a chance played out (and on into open play), at YOUR SHOT and at YOUR SAVE
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter() scene.minute(1,"home",0) go(1)
	local by={} for _,a in ipairs(scene._actors) do if a.name then by[a.name]=a end end
	local theBall for _,p in ipairs(partsMade) do if p.Name=="MatchBall" and p.Parent then theBall=p end end
	local function matchBall() return theBall.CFrame.Position end
	local function reach(a) -- the hand that's further from it
		local b,far=matchBall(),0
		for k=1,2 do
			local h=a.card and (a.card.fores[k].WorldPivot*CFrame.new(0,-.85,0)).Position or (a.limbs[k==1 and 1 or -1][4].CFrame*CFrame.new(0,-.4,0)).Position
			far=math.max(far,(b-h).Magnitude)
		end
		return far
	end
	local worst,fastest,held=0,0,0
	local got,last
	local function watch(gk,still) -- still() = he should have it now
		local b=matchBall()
		if not got and still() and reach(gk)<1.3 then got=true last=nil end
		if got and still() then
			held+=1 worst=math.max(worst,reach(gk))
			if last then fastest=math.max(fastest,(b-last).Magnitude) end
			last=b
		end
	end
	for n=1,6 do
		local side=n%2==0 and "home" or "away"
		local us,them=side=="home" and "Red" or "Blue",side=="home" and "Blue" or "Red"
		local gk=by[them.."1"]
		scene.cutTo(side) go(.5)
		got,held=nil,0
		onFrame=function() watch(gk,function() return gk.hold==true end) end
		scene.shot({kind="save",side=side,shooter=us.."10",who=us.."10",against=them.."1",passer=us.."7",minute=n,step="end"},false,false)
		ok(got and held>50,"he catches it: "..held.." frames")
		go(.5) ok(gk.hold and scene._live.owner==gk,"play goes on and he still has it")
		local t0=clock while gk.hold and clock-t0<6 do go(1/HZ) end
		onFrame=nil
		ok(not gk.hold,"then he lets it go") go(.7) ok(reach(gk)>3,"and it's away: "..reach(gk))
	end
	ok(worst<1.5 and fastest<1.2,"open play: the ball stays in his hands: "..worst.." away, "..fastest.." in a frame")
	local w1,f1=worst,fastest
	worst,fastest=0,0
	for col=1,3 do for row=1,2 do
		for _,mine in ipairs({true,false}) do
			local gk=by[mine and "Blue1" or "Red1"]
			got,held=nil,0
			local what=(mine and "your shot " or "your save ")..col.." "..row
			ok(mine and scene.lineUp("Red10",false,false) or not mine and scene.lineUpSave("Blue10",col),"lines up") go(.3)
			if not mine then scene.runUp(.6) end
			onFrame=function() watch(gk,function() return gk.hold==true end) end
			if mine then scene.kick({col=col,row=row,keeperCol=col,outcome="save"}) else scene.save({col=col,row=row,keeperCol=col,outcome="save",timing="good"}) end
			onFrame=nil
			ok(got and held>=40,what..": he catches it: "..held.." frames") ok(reach(gk)<1.5,what..": still has it at the end: "..reach(gk))
			scene.backToMatch() ok(gk.hold==true and scene._live.owner==gk,"back in the match he still has it") go(3) ok(scene._live.owner~=gk,"and play goes on") go(.2)
		end
	end end
	ok(worst<1.5 and fastest<1.2,"your shot and save: the ball stays in his hands: "..worst.." away, "..fastest.." in a frame")
	print(string.format("PASS keeper's hands (%s): ball %.2f from his hand at most in open play, %.2f at your shot or save; quickest %.2f, %.2f studs a frame",phone and "phone" or "computer",w1,worst,f1,fastest))
end
-- A TOP SCORER'S TRAIL: only the man with the goals, only going forward with the ball, a dozen pieces at most, no flashing, gone when he stops
for _,phone in ipairs({false,true}) do
	HOT={Red10=true}
	local scene=start(phone) HOT=nil scene.enter() scene.minute(1,"home",0) go(1)
	local him for _,a in ipairs(scene._actors) do if a.name=="Red10" then him=a end end
	local list,was,jump,seen,most,stray={},{},0,0,0,0
	local known,made,upTo={},nil,0 -- (looks only at parts made since the last time: this runs every frame)
	local function pieces()
		if made~=partsMade then known,made,upTo={},partsMade,0 end
		for i=upTo+1,#partsMade do if partsMade[i].Name=="GoalTrail" then known[#known+1]=partsMade[i] end end
		upTo=#partsMade
		return known
	end
	onFrame=function()
		local up=0
		for _,p in ipairs(pieces()) do
			local t=p.Transparency
			if t<.99 then up+=1 if dist(p.CFrame.Position,him.shown)>14 then stray+=1 end end
			if was[p] and dist(p.CFrame.Position,him.shown)<12 then jump=math.max(jump,math.abs(t-was[p])) end
			ok(t>=MD.TRAIL.clear-.001,"soft: "..t) was[p]=t
		end
		if up>0 then seen+=1 end most=math.max(most,up)
	end
	for n=1,6 do
		scene.cutTo("home") was={} go(.5) scene.onBall("Red10","home",nil,3) go(3)
		scene.shot({kind="miss",side="home",shooter="Red10",who="Red10",against="Blue1",minute=n,step="end"},false,false) go(1)
	end
	ok(seen>60 and most>=3,"his trail shows: "..seen.." frames, "..most.." pieces") ok(#pieces()<=16,"sixteen pieces: "..#pieces())
	ok(jump<.35,"it fades, it doesn't flash: "..jump) ok(stray==0,"it's at his feet: "..stray)
	him.name="Red10x" go(1) seen=0
	for n=1,3 do scene.cutTo("home") was={} scene.onBall("Red9","home",nil,3) go(3) end
	onFrame=nil ok(seen==0,"nobody else has one: "..seen)
	-- nobody with the goals: not one piece made
	local plain=start(phone) plain.enter() plain.cutTo("home") go(3) ok(#pieces()==0,"no top scorer, no pieces")
	print("PASS a top scorer's trail ("..(phone and "phone" or "computer").."): "..most.." pieces at most")
end
-- SHADOWS: one piece a man, longer than it's wide, lying away from the light, smaller when he jumps, along him when he's down
for _,phone in ipairs({false,true}) do
	local scene=start(phone) scene.enter() scene.cutTo("home") go(2)
	local n,men=0,0
	for _,p in ipairs(partsMade) do if p.Name=="Shadow" and p.Parent then n+=1 end end
	for _,a in ipairs(scene._actors) do men+=1
		local s=a.shadow.part
		if a.line~="BENCH" and not a.act and not a.fall then
			ok(s.Size.Z>s.Size.X*1.2 and s.Size.Z<8,"his shadow is a man's, not a blob: "..s.Size.X.." by "..s.Size.Z)
			local off=s.CFrame.Position-a.shown
			ok(off.X*MD.SHADE.x+off.Z*MD.SHADE.z>0 and dist(s.CFrame.Position,a.shown)<3.2,"away from the light, from his feet: "..tostring(a.name))
		end
	end
	ok(n==men+1,"one piece a man, and the ball's: "..n.." for "..men)
	local a=scene._actors[10] scene._move(a,a.p,0) local wide=a.shadow.part.Size.X
	scene._move(a,a.p+vec(0,3,0),0) ok(a.shadow.part.Size.X<wide*.9,"smaller as he jumps") ok(a.shadow.part.CFrame.Position.Y<1.7,"and it stays on the grass")
	print("PASS shadows ("..(phone and "phone" or "computer")..")")
end
print("ALL MATCH MOVEMENT CHECKS PASS: "..checks)
