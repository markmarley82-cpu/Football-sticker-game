-- ModuleScript in ReplicatedStorage. Each entry keeps its existing save key.
local Player = {}
local skin = { light={248,195,151}, tan={211,143,86}, brown={158,88,46}, dark={97,53,36}, deep={67,38,30} }
local hair = { black={26,20,25}, dark={49,31,25}, brown={102,57,32}, lightbrown={151,98,65},
	blond={246,194,78}, fair={211,163,92}, ginger={186,69,23}, silver={190,198,211} }
local ink, white, pink = {17,19,36}, {255,255,251}, {248,89,99}
local function merge(target,source)
	for k,v in pairs(source or {}) do target[k]=v end
	return target
end
local function shade(c,f)
	return {math.min(255,c[1]*f),math.min(255,c[2]*f),math.min(255,c[3]*f)}
end
local function match(text,values,default)
	for _,pair in ipairs(values) do
		if text:find(pair[1],1,true) then return pair[2] end
	end
	return default
end
function Player.resolve(entry,custom)
	local p=entry.player
	local t=string.lower(p.look or "")
	local seed=0
	for i=1,#entry.key do seed=(seed*31+entry.key:byte(i))%65521 end
	local a={
		skin=match(t,{{"dark skin","dark"},{"brown skin","brown"},{"tan skin","tan"},{"light skin","light"}},"tan"),
		hair=match(t,{{"blond","blond"},{"bleached","blond"},{"fair","fair"},{"ginger","ginger"},{"light brown","lightbrown"},{"brown hair","brown"},{"black","black"}},"dark"),
		style=match(t,{{"shaved","shaved"},{"bald","bald"},{"bun","bun"},{"twists","twists"},{"afro","afro"},{"curly","curly"},{"long","long"},{"slicked","slick"},{"swept","swept"}},"short"),
		beard=match(t,{{"light beard","stubble"},{"stubble","stubble"},{"beard","full"}},"none"),
		build=match(t,{{"very tall","tall"},{"tall","tall"},{"big lad","broad"},{"small","small"},{"skinny","slim"}},"regular"),
		pose=({GK="save",DEF="run",MID="dribble",FWD="kick"})[p.pos] or "kick",
		face=({"grin","smile","focus"})[seed%3+1],
		boots=({ink,{245,75,37},{253,202,35},{30,208,184}})[math.floor(seed/3)%4+1],
		keeper=p.pos=="GK", side=seed%2==0 and 1 or -1,
	}
	merge(a,p.appearance)
	merge(a,custom)
	local kit=merge({},entry.club.kit)
	if a.keeper then merge(kit,entry.club.keeperKit or {shirt={61,218,105},trim={16,58,64},shorts={17,36,58},pattern="band"}) end
	a.kit=merge(kit,a.kit)
	return a
end

-- Geometry uses local joint frames. Camera looks down -Z, so positive Z comes forward.
local function geometry(a,part)
	local function at(x,y,z,rx,ry,rz)
		return CFrame.new(x,y,z)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
	end
	local function box(name,cf,w,h,d,c,round)
		part(name,cf,Vector3.new(w,h,d),c,round)
	end
	local function ball(cf)
		box("Ball",cf,1.23,1.23,1.23,white,true)
		for _,v in ipairs({{0,0},{0,68},{0,-68},{65,0},{-65,0},{40,46},{-40,-46}}) do
			box("Panel",cf*at(0,0,0,v[1],v[2])*at(0,0,.566,0,0,35),.286,.286,.113,ink)
		end
	end
	local function colour(v,palette) return type(v)=="table" and v or palette[v] end
	local s,h=colour(a.skin,skin) or skin.tan,colour(a.hair,hair) or hair.dark
	local k=a.kit
	local shirt,trim,shorts=k.shirt,k.trim,k.shorts
	local side=a.side
	local kick,save,run=a.pose=="kick",a.pose=="save",a.pose=="run"
	local lean=a.pose=="stand" and 0 or save and -28 or kick and 13 or -9
	local root=at(0,0,0,0,0,lean*side)
	local body=root*at(0,.76,0,a.pose=="stand" and 0 or 5,a.pose=="stand" and 0 or -13*side)
	local w=({broad=1.86,slim=1.4,small=1.48})[a.build] or 1.62
	local L=({tall=1.19,small=.89})[a.build] or 1.04
	box("Jersey",body,w,1.6,.88,shirt)
	-- no two pieces in the same plane (that flickers, Mark 20 Dec): each print a hair further out than the last,
	-- and a hair smaller than the shirt so its edges never sit on the shirt's own edges
	local prints=0
	local function printKit(x,y,width,height,angle)
		prints+=1
		box("Pattern",body*at(x,y,.446+prints*.004,0,0,angle),width*.99,height*.99,.016,trim)
	end
	if k.panels then
		for _,p in ipairs(k.panels) do printKit(p[1]*w,p[2]*1.6,p[3]*w,p[4]*1.6,p[5]) end
	elseif k.pattern=="sash" then printKit(0,0,1.84,.33,44)
	elseif k.pattern=="band" then printKit(0,0,w,.42)
	elseif k.pattern=="stripe" then printKit(0,0,.38,1.6)
	elseif k.pattern=="stripes" then for i=-1,1 do printKit(i*w*.34,0,w*.16,1.6) end
	elseif k.pattern=="hoops" then for i=-1,1 do printKit(0,i*.53,w,.24) end end
 if k.collar==2 then box("Collar",body*at(0,.708,.47),.45,.10,.035,trim)
 elseif k.collar==3 then box("Collar",body*at(0,.706,.47),.56,.17,.035,trim)
 else for _,i in ipairs({-1,1}) do
  box("Collar",body*at(i*.15,.68,.47,0,0,i*32),.39,.095,.035,trim)
 end end
 if a.crest then
  local n=a.crestSamples
  for ci,p in ipairs(a.crest) do
   local rgb=p[5]
   box("Club Crest",body*at(.39+((p[1]+p[3])/2/n-.5)*.38,.35+(.5-(p[2]+p[4])/2/n)*.38,.49+(ci%10)*.003),
    (p[3]-p[1])/n*.38,(p[4]-p[2])/n*.38,.02,{math.floor(rgb/65536),math.floor(rgb/256)%256,rgb%256})
  end
 else
  box("Badge",body*at(.45,.39,.47,0,0,45),.21,.21,.04,ink)
  box("BadgeInlay",body*at(.45,.39,.5,0,0,45),.13,.13,.025,trim)
 end
 if k.sponsor then
  local plate=body*at(0,-.12,.47)
  box("Sponsor",plate,.82,.23,.033,shorts)
  for _,r in ipairs(k.sponsorMark or {}) do
   box("Sponsor Logo",plate*at(r[1],r[2],.02),r[3],r[4],.01,white)
  end
 end
	local head=root*at(0,2.24,.08,-5,side*7,-side*lean*.55)
	box("Face",head,1.48,1.39,1.33,s)
	local darkHair=shade(h,.68)
	for _,i in ipairs({-1,1}) do
		local x=i*.303
		box("Eye",head*at(x,.02,.675),.135,.27,.048,ink)
		box("Glint",head*at(x-.021,.093,.706),.055,.063,.018,white)
		box("Brow",head*at(x,.232,.68,0,0,i*(a.face=="focus" and 19 or 10)),.29,.072,.05,darkHair)
		if a.beard~="none" then
			local b=a.beard=="stubble" and shade(s,.62) or darkHair
			box("Sideburn",head*at(i*.675,-.39,.655),.15,.54,.08,b) -- sits proud of the face side (was flush: flicker)
			box("Jaw",head*at(i*.32,-.62,.666),.69,.17,.08,b)
		end
	end
	if a.face=="grin" then
		box("Mouth",head*at(0,-.325,.686),.56,.26,.06,{72,22,32})
		box("Teeth",head*at(0,-.24,.725),.5,.081,.025,white)
		box("Tongue",head*at(.045,-.414,.726),.29,.077,.022,pink)
	else
		box("Smile",head*at(0,-.32,.687,0,0,a.face=="focus" and 0 or 7),.43,.074,.047,ink)
		if a.face=="smile" then box("Dimple",head*at(.236,-.25,.689,0,0,44),.15,.075,.045,ink) end
	end
	local style=a.style
	if style~="shaved" and style~="bald" then
		box("Crown",head*at(0,.641,-.04),1.59,.38,1.46,h)
		box("Nape",head*at(0,.19,-.598),1.55,style=="long" and 1.88 or .91,.38,darkHair)
		for _,i in ipairs({-1,1}) do
			local long=style=="long"
			box("Temple",head*at(i*.739,long and .01 or .37,-.04),.16,long and 1.42 or .49,1.19,h)
		end
		if style=="curly" or style=="twists" or style=="afro" then
			local size=style=="afro" and .52 or style=="twists" and .238 or .405
			for j=0,1 do for i=-2,2 do
				box("Lock",head*at(i*.343,.62+j*.31+.05*math.cos(i*3),.607-j*.49,15+i*8,i*13,i*24+j*23),
					size,style=="twists" and .54 or size,size+.13,shade(h,1+((i+j)%3)*.14))
			end end
		elseif style=="bun" then box("Bun",head*at(.21,1,-.5,12,15,28),.65,.55,.62,h)
		else
			for i=-1,1 do
				box("Fringe",head*at(i*.47,.693+i*.044,.42,style=="slick" and -30 or 9,0,style=="swept" and 26 or i*9),
					.54,style=="short" and .3 or .45,.68,shade(h,1.12+i*.12))
			end
		end
	end
	if a.headband then box("Headband",head*at(0,.407,0),1.685,.135,1.55,a.headband) end
	for _,i in ipairs({-1,1}) do
		local lead=i==side
		local arm=body*at(i*(w/2+.21),.47,0,lead and -19 or 25,0,i*(a.pose=="stand" and 7 or save and (lead and 147 or 112) or run and 32 or 63))
		box("Sleeve",arm*at(0,-.19,0),.64,.84,.76,k.sleeves or shirt)
		box("Cuff",arm*at(0,-.57,0),.65,.13,.77,trim)
		if a.captain and i==-1 then box("Captain",arm*at(0,-.32,0),.67,.19,.79,{255,197,14}) end
		local forearm=arm*at(0,-.61,0,run and -56 or -18)
		box("Arm",forearm*at(0,-.43,0),.56,.92,.64,a.keeper and shirt or s)
		if a.tape or a.keeper then box("Tape",forearm*at(0,-.74,0),.59,.18,.67,a.tape or trim) end
		if a.keeper then box("Glove",forearm*at(0,-1.08,0),.71,.62,.78,white) end
		local hip=root*at(i*.392,0,0,a.pose=="stand" and 0 or lead and (kick and -71 or -37) or 29,0,i*(a.pose=="stand" and 3 or save and 22 or (lead and 10 or 39)))
		box("Shorts",hip*at(0,-.3,0),.79,.78,.85,shorts)
		box("Knee",hip*at(0,-.745,0),.64,.25,.67,s) -- narrower than the sock: no flicker where they meet
		local calf=hip*at(0,-.84,0,a.pose=="stand" and 0 or lead and (kick and 6 or 29) or 53)
		box("Sock",calf*at(0,-L/2,0),.658,L,.71,k.socks or shirt)
		box("SockStripe",calf*at(0,-.19,0),.67,.135,.72,trim)
		local boot=calf*at(0,-L,.16,a.pose=="stand" and 0 or lead and -9 or 15)
		box("Boot",boot,.74,.45,1.12,a.boots)
		box("Sole",boot*at(0,-.22,0),.75,.092,1.13,ink)
		for _,x in ipairs({-.22,.22}) do
			box("Stud",boot*at(x,-.313,.32),.123,.11,.13,white)
		end
	end
	if a.ball~=false then
		if save then ball(at(side*2.53,1.54,.85))
		elseif kick then ball(at(side*1.47,-1.34,1.85))
		else ball(at(side*1.29,-1.63,1.12)) end
	end
end
Player.geometry=geometry

function Player.mount(viewport,entry,custom)
	local model=Instance.new("Model")
	model.Name="CardPlayer"
	local minX,minY,maxX,maxY=100,100,-100,-100
	local radial=0
	local distance=custom and custom.orbit and 11 or 8.6
	local appearance=Player.resolve(entry,custom)
	geometry(appearance,function(name,cf,size,c,round)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.Material=Enum.Material.SmoothPlastic
		if round then p.Shape=Enum.PartType.Ball end
		p.Size=size
		p.CFrame=cf
		p.Color=Color3.fromRGB(c[1],c[2],c[3])
		p.Parent=model
		for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
			local v=cf*Vector3.new(x*size.X/2,y*size.Y/2,z*size.Z/2)
			radial=math.max(radial,math.sqrt(v.X*v.X+v.Z*v.Z))
			local f=distance/(distance-v.Z)
			minX,maxX=math.min(minX,v.X*f),math.max(maxX,v.X*f)
			minY,maxY=math.min(minY,v.Y*f),math.max(maxY,v.Y*f)
		end end end
	end)
	local cam=Instance.new("Camera")
	local cx,cy=(minX+maxX)/2,(minY+maxY)/2
	if custom and custom.orbit then cx=0 end
	cam.CFrame=CFrame.new(cx,cy,distance)
	local function fit()
		local size=viewport.AbsoluteSize
		local ratio=size.Y>0 and size.X/size.Y or 1
		local span=math.max(maxY-minY,(maxX-minX)/math.max(.1,ratio))
		if custom and custom.orbit then span=math.max(span,2*radial*distance/(distance-radial)/math.max(.1,ratio)) end
		cam.FieldOfView=math.clamp(math.deg(2*math.atan(span*.566/distance)),1,120)
	end
	fit()
	viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(173,181,208)
	viewport.LightColor=Color3.fromRGB(255,242,215)
	viewport.LightDirection=Vector3.new(.5,-.8,-1)
	model.Parent=viewport
	return cam,CFrame.new(cx,cy,0).Position,distance
end
-- CELEBRATION ON A CARD (Mark, 19 Dec: "big screen pop up celebration clear view... use card graphics and
-- team kits"). The card's own 3D player does a celebration move (Celebrations.MOVES entry: four key poses on
-- the joints below, the same ones MatchDay uses in the 3D view) in the kit given in custom (today's strip).
-- Builds into `viewport`, plays for about `seconds` (or the move's own length), loops until opts.stop() says
-- so or the time is up, then leaves him standing. Looks only. Returns false if it couldn't build.
local CREST={Face=true,Eye=true,Glint=true,Brow=true,Sideburn=true,Jaw=true,Mouth=true,Teeth=true,
	Tongue=true,Smile=true,Dimple=true,Crown=true,Nape=true,Temple=true,Lock=true,Bun=true,Fringe=true,Headband=true}
local LIMB={Sleeve="arm",Cuff="arm",Captain="arm",Arm="fore",Tape="fore",Glove="fore",
	Shorts="hip",Knee="hip",Sock="calf",SockStripe="calf",Boot="calf",Sole="calf",Stud="calf"}
local REST={root={0,0,0},arms={{25,0,-7},{-19,0,7}},legs={{0,0,-3},{0,0,3}},elbows={-18,-18},knees={0,0},lift=0,t=0}
local function deg(x,y,z) return CFrame.Angles(math.rad(x),math.rad(y),math.rad(z)) end
local function joints(q,w)
	local root=deg(q.root[1],q.root[2],q.root[3])
	local body=root*CFrame.new(0,.76,0)
	local j={body=body,head=body*CFrame.new(0,1.48,.08)*deg(-5,7,0)}
	for k,i in ipairs({-1,1}) do
		local arm=body*CFrame.new(i*(w/2+.21),.47,0)*deg(q.arms[k][1],q.arms[k][2],q.arms[k][3])
		local hip=root*CFrame.new(i*.392,0,0)*deg(q.legs[k][1],q.legs[k][2],q.legs[k][3])
		j[k]={arm=arm,fore=arm*CFrame.new(0,-.61,0)*deg(q.elbows[k],0,0),hip=hip,calf=hip*CFrame.new(0,-.84,0)*deg(q.knees[k],0,0)}
	end
	return j
end
local function lowest(j,L)
	local y=math.huge
	local function pt(cf,x,py,z) y=math.min(y,(cf*Vector3.new(x,py,z)).Y) end
	for k=1,2 do
		pt(j[k].calf,0,-L-.37,-.4) pt(j[k].calf,0,-L-.37,.72) pt(j[k].calf,0,0,0) pt(j[k].fore,0,-1.2,0)
	end
	pt(j.head,0,.83,0) pt(j.head,0,-.7,0) pt(j.body,0,-.8,0) pt(j.body,0,.8,0)
	return y
end
local function num(v,d) return type(v)=="number" and v or d end
local function list(v,d)
	v=type(v)=="table" and v or {}
	local out={}
	for i=1,#d do out[i]=num(v[i],d[i]) end
	return out
end
local function tidy(p)
	p=type(p)=="table" and p or {}
	local arms=type(p.arms)=="table" and p.arms or {}
	local legs=type(p.legs)=="table" and p.legs or {}
	return {root=list(p.root,REST.root),arms={list(arms[1],REST.arms[1]),list(arms[2],REST.arms[2])},
		legs={list(legs[1],REST.legs[1]),list(legs[2],REST.legs[2])},elbows=list(p.elbows,REST.elbows),
		knees=list(p.knees,REST.knees),lift=num(p.lift,0),t=num(p.t,0)}
end
local function blend(a,b,u)
	local function mix(p,q) local out={} for i=1,#p do out[i]=p[i]+(q[i]-p[i])*u end return out end
	return {root=mix(a.root,b.root),arms={mix(a.arms[1],b.arms[1]),mix(a.arms[2],b.arms[2])},
		legs={mix(a.legs[1],b.legs[1]),mix(a.legs[2],b.legs[2])},elbows=mix(a.elbows,b.elbows),
		knees=mix(a.knees,b.knees),lift=a.lift+(b.lift-a.lift)*u}
end
local function smooth(u) return u*u*(3-2*u) end
function Player.celebrate(viewport,entry,custom,move,opts)
	opts=opts or {}
	if type(move)~="table" or type(move.poses)~="table" or #move.poses==0 then return false end
	local c={}
	for k,v in pairs(custom or {}) do c[k]=v end
	c.pose,c.ball,c.side="stand",false,1
	local okA,a=pcall(Player.resolve,entry,c)
	if not okA or type(a)~="table" then return false end
	local model=Instance.new("Model")
	model.Name="CelebratingPlayer"
	local parts={}
	local okG=pcall(geometry,a,function(name,cf,size,col,round)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.CastShadow=false
		p.Material=Enum.Material.SmoothPlastic
		if round then p.Shape=Enum.PartType.Ball end
		p.Size=size
		p.CFrame=cf
		p.Color=Color3.fromRGB(col[1],col[2],col[3])
		p.Parent=model
		table.insert(parts,{p,name,cf})
	end)
	if not okG or #parts==0 then model:Destroy() return false end
	local w,L=1.62,1.04
	for _,r in ipairs(parts) do
		if r[2]=="Jersey" then w=r[1].Size.X end
		if r[2]=="Sock" then L=r[1].Size.Y end
	end
	local rest=joints(REST,w)
	local limb=0
	for _,r in ipairs(parts) do
		if r[2]=="Sleeve" then limb=math.min(2,limb+1) end
		local group=CREST[r[2]] and "head" or (limb>0 and LIMB[r[2]]) or "body"
		r.limb=(group=="head" or group=="body") and 0 or limb
		r.group=group
		local from=r.limb==0 and rest[group] or rest[r.limb][group]
		r.rel=from:Inverse()*r[3]
	end
	local ground=lowest(rest,L)
	-- a patch of turf to stand on (opts.noTurf: none, e.g. the see-through goal pop-up over the match),
	-- and a camera wide enough for flips and slides
	local turf=Instance.new("Part")
	turf.Name="Turf"
	turf.Anchored=true
	turf.Size=Vector3.new(30,.2,30)
	turf.CFrame=CFrame.new(0,ground-.1,0)
	turf.Color=Color3.fromRGB(58,138,64)
	turf.Material=Enum.Material.SmoothPlastic
	turf.Transparency=opts.noTurf and 1 or 0
	turf.Parent=model
	local cam=Instance.new("Camera")
	cam.FieldOfView=40
	cam.CFrame=CFrame.lookAt(Vector3.new(0,ground+3.2,11),Vector3.new(0,ground+2.4,0))
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(173,181,208)
	viewport.LightColor=Color3.fromRGB(255,242,215)
	viewport.LightDirection=Vector3.new(.5,-.8,-1)
	model.Parent=viewport
	-- the timeline (as MatchDay: ease from standing into pose 1, then through the rest)
	local lastT=math.max(.3,tidy(move.poses[#move.poses]).t)
	local slow=move.finale and 1 or 1.6
	if opts.fast then slow=move.finale and .5 or .6/lastT end
	local into=opts.fast and .12 or .3
	local keys,times={tidy(REST)},{0}
	for _,p in ipairs(move.poses) do
		local q=tidy(p)
		table.insert(keys,q)
		table.insert(times,math.max(times[#times]+.05,into+q.t*slow))
	end
	local hold=opts.fast and .2 or .45
	local cycle=times[#times]+hold
	local function poseAt(s)
		for k=2,#keys do
			if s<times[k] then return blend(keys[k-1],keys[k],smooth((s-times[k-1])/(times[k]-times[k-1]))) end
		end
		return keys[#keys]
	end
	local function place(q)
		local j=joints(q,w)
		local here=CFrame.new(0,ground-lowest(j,L)+q.lift,0)
		for _,r in ipairs(parts) do
			local joint=r.limb==0 and j[r.group] or j[r.limb][r.group]
			r[1].CFrame=here*joint*r.rel
		end
	end
	local seconds=tonumber(opts.seconds) or cycle
	local start=os.clock()
	while viewport.Parent and not (opts.stop and opts.stop()) do
		local s=os.clock()-start
		if s>=seconds then break end
		local inCycle=s%cycle
		-- after the move, ease back to standing before it goes round again
		if inCycle>times[#times] then place(blend(keys[#keys],keys[1],smooth((inCycle-times[#times])/hold)))
		else place(poseAt(inCycle)) end
		game:GetService("RunService").RenderStepped:Wait()
	end
	if viewport.Parent then place(keys[#keys]) end
	return true
end
-- TROPHY PARTY (Mark, 21 Dec: "the guys lifting the cup, all of them on the pitch... all the players going nuts,
-- dancing about"). The whole team as their card selves in one viewport: the captain at the front lifts the cup
-- (cup = a part list like TrophyArt's: {name,{size},{x,y,z,r00..r22},{r,g,b},material,transparency,shape}), the
-- rest stand round him in two rows doing celebration moves (dances = Celebrations.MOVES entries), each a bit out
-- of step. team = { {entry=, custom=}, ... } (first = captain). opts: stop(), seconds, calm (Reduced Motion: they
-- hold one pose, nobody jumps). Looks only. Returns false if it couldn't build.
Player.LIFT={
	{root={0,0,0},arms={{-55,0,-14},{-55,0,14}},legs={{0,0,-4},{0,0,4}},elbows={-75,-75},knees={0,0},lift=0,t=0,name="Hold"},
	{root={-6,0,0},arms={{-168,0,-12},{-168,0,12}},legs={{0,0,-5},{0,0,5}},elbows={-12,-12},knees={0,0},lift=0,t=.9,name="Lift"},
	{root={-8,0,0},arms={{-170,0,-10},{-170,0,10}},legs={{-8,0,-6},{8,0,6}},elbows={-8,-8},knees={14,14},lift=.45,t=1.35,name="Jump"},
	{root={-6,0,0},arms={{-168,0,-12},{-168,0,12}},legs={{0,0,-5},{0,0,5}},elbows={-12,-12},knees={0,0},lift=0,t=1.8,name="Land"},
}
-- 21 Dec (Studio): spread about 1.85x wider so the back row shows between the front row, not bunched behind
Player.PARTY_SPOTS={{0,0},{-5,-2.4},{5,-2.4},{-10,-2.9},{10,-2.9},{-2.6,-5.2},{2.6,-5.2},{-7.6,-5.6},{7.6,-5.6},{-12.5,-6},{12.5,-6}}
function Player.party(viewport,team,cup,dances,opts)
	opts=opts or {}
	if type(team)~="table" or #team==0 then return false end
	local model=Instance.new("Model")
	model.Name="TrophyParty"
	local men={}
	for i,m in ipairs(team) do
		if i>#Player.PARTY_SPOTS then break end
		local c={}
		for k,v in pairs(m.custom or {}) do c[k]=v end
		c.pose,c.ball,c.side="stand",false,1
		local okA,a=pcall(Player.resolve,m.entry,c)
		if okA and type(a)=="table" then
			local parts={}
			local okG=pcall(geometry,a,function(name,cf,size,col,round)
				local p=Instance.new("Part")
				p.Name=name
				p.Anchored=true
				p.CanCollide=false
				p.CanQuery=false
				p.CanTouch=false
				p.CastShadow=false
				p.Material=Enum.Material.SmoothPlastic
				if round then p.Shape=Enum.PartType.Ball end
				p.Size=size
				p.CFrame=cf
				p.Color=Color3.fromRGB(col[1],col[2],col[3])
				p.Parent=model
				table.insert(parts,{p,name,cf})
			end)
			if okG and #parts>0 then
				local w,L=1.62,1.04
				for _,r in ipairs(parts) do
					if r[2]=="Jersey" then w=r[1].Size.X end
					if r[2]=="Sock" then L=r[1].Size.Y end
				end
				local rest=joints(REST,w)
				local limb=0
				for _,r in ipairs(parts) do
					if r[2]=="Sleeve" then limb=math.min(2,limb+1) end
					local group=CREST[r[2]] and "head" or (limb>0 and LIMB[r[2]]) or "body"
					r.limb=(group=="head" or group=="body") and 0 or limb
					r.group=group
					local from=r.limb==0 and rest[group] or rest[r.limb][group]
					r.rel=from:Inverse()*r[3]
				end
				local spot=Player.PARTY_SPOTS[#men+1]
				-- the captain lifts the cup; everyone else dances (a different move each, out of step)
				local poses=#men==0 and Player.LIFT or nil
				if not poses and type(dances)=="table" and #dances>0 then
					local mv=dances[(#men-1)%#dances+1]
					poses=type(mv)=="table" and type(mv.poses)=="table" and #mv.poses>0 and mv.poses or nil
				end
				poses=poses or Player.LIFT
				local keys,times={tidy(REST)},{0}
				local slow=#men==0 and 1 or 1.6
				for _,q0 in ipairs(poses) do
					local q=tidy(q0)
					table.insert(keys,q)
					table.insert(times,math.max(times[#times]+.05,.3+q.t*slow))
				end
				local hold=.45
				table.insert(men,{parts=parts,w=w,L=L,ground=lowest(rest,L),keys=keys,times=times,hold=hold,
					cycle=times[#times]+hold,phase=#men==0 and 0 or (#men*.37)%1,
					base=CFrame.new(spot[1],0,spot[2])*CFrame.Angles(0,#men==0 and 0 or -spot[1]*.04,0)})
			end
		end
	end
	if #men==0 then model:Destroy() return false end
	-- the cup: built once, carried over the captain's hands every frame
	local cupParts={}
	if type(cup)=="table" then
		for _,d in ipairs(cup) do
			local ok=pcall(function()
				local p=Instance.new("Part")
				p.Name=tostring(d[1])
				p.Anchored=true
				p.CanCollide=false
				p.CanQuery=false
				p.CanTouch=false
				p.CastShadow=false
				p.Size=Vector3.new(d[2][1],d[2][2],d[2][3])
				local t=d[3]
				p.Color=Color3.fromRGB(d[4][1],d[4][2],d[4][3])
				p.Material=Enum.Material.SmoothPlastic
				if string.sub(p.Name,1,4)=="Gold" then p.Material=Enum.Material.Metal p.Reflectance=.15 end
				p.Transparency=tonumber(d[6]) or 0
				if d[7]==0 then p.Shape=Enum.PartType.Ball elseif d[7]==2 then p.Shape=Enum.PartType.Cylinder end
				p.Parent=model
				table.insert(cupParts,{p,CFrame.new(t[1],t[2],t[3],t[4],t[5],t[6],t[7],t[8],t[9],t[10],t[11],t[12])})
			end)
			if not ok then break end
		end
	end
	-- turf for them all to stand on, and a wide camera with the captain big in the middle
	local ground=men[1].ground
	local turf=Instance.new("Part")
	turf.Name="Turf"
	turf.Anchored=true
	turf.Size=Vector3.new(40,.2,24)
	turf.CFrame=CFrame.new(0,ground-.1,-4)
	turf.Color=Color3.fromRGB(58,138,64)
	turf.Material=Enum.Material.SmoothPlastic
	turf.Transparency=opts.noTurf and 1 or 0
	turf.Parent=model
	-- opts.stadium = {shirt=Color3, trim=Color3}: Mark's play test 21 Dec ("no stadium in the background or fans
	-- cheering... the pitch is just a plain green"): a mown, lined pitch and a stand of fans (dot faces) behind the
	-- team, in the club's colours, a third of them bouncing. Built from plain parts inside the ViewportFrame.
	local fans={}
	if type(opts.stadium)=="table" then
		local function part(name,size,cf,col,mat)
			local p=Instance.new("Part")
			p.Name=name
			p.Anchored=true
			p.CanCollide=false
			p.CanQuery=false
			p.CanTouch=false
			p.CastShadow=false
			p.Material=mat or Enum.Material.SmoothPlastic
			p.Size=size
			p.CFrame=cf
			p.Color=col
			p.Parent=model
			return p
		end
		local g0=ground-.1
		turf.Transparency=1
		for k=-6,6 do -- stripes across the view, light and dark
			part("Stripe",Vector3.new(120,.2,4),CFrame.new(0,g0,-4+k*4),k%2==0 and Color3.fromRGB(64,150,70) or Color3.fromRGB(50,124,56))
		end
		local white=Color3.fromRGB(240,240,240)
		part("Line",Vector3.new(110,.22,.3),CFrame.new(0,g0+.02,-19),white)     -- touchline in front of the stand
		part("Line",Vector3.new(.3,.22,40),CFrame.new(0,g0+.02,1),white)          -- halfway line
		for k=0,31 do -- centre circle round the team
			local a=k/32*math.pi*2
			part("Line",Vector3.new(1.8,.22,.3),CFrame.new(math.cos(a)*9,g0+.02,-4+math.sin(a)*9)*CFrame.Angles(0,-a+math.pi/2,0),white)
		end
		part("Spot",Vector3.new(.6,.22,.6),CFrame.new(0,g0+.02,-4),white)
		local shirt=typeof(opts.stadium.shirt)=="Color3" and opts.stadium.shirt or Color3.fromRGB(0,150,140)
		local trim=typeof(opts.stadium.trim)=="Color3" and opts.stadium.trim or Color3.new(1,1,1)
		part("AdBoard",Vector3.new(110,1.4,.4),CFrame.new(0,g0+.7,-21),shirt,Enum.Material.Neon).Transparency=.25
		local skins={Color3.fromRGB(255,214,170),Color3.fromRGB(226,172,120),Color3.fromRGB(170,112,70),Color3.fromRGB(110,70,45)}
		local seed=7
		local function rnd() seed=(seed*16807)%2147483647 return seed/2147483647 end
		-- opts.lite (phones): 4 rows, a fan every 3 studs, faces on the front 2 rows only (about a third of the parts)
		local rows=(opts.calm or opts.lite) and 4 or 6
		for r=1,rows do
			local y,z=g0+r*1.7,-22-r*2.2
			part("Step",Vector3.new(110,1.7,2.2),CFrame.new(0,y-.85,z),Color3.fromRGB(70,76,92),Enum.Material.Concrete)
			for x=-40,40,opts.lite and 3 or 2 do
				local fx=x+(r%2)*1
				local col=rnd()<.6 and shirt or (rnd()<.5 and trim or Color3.fromRGB(40,50,80))
				local body=part("Fan",Vector3.new(1.3,1.5,.8),CFrame.new(fx,y+.75,z+.3),col)
				local head=part("FanHead",Vector3.new(.9,.9,.9),CFrame.new(fx,y+1.95,z+.3),skins[1+math.floor(rnd()*#skins)])
				local eyes={}
				if r<=(opts.lite and 2 or 3) then -- the dot faces (Mark: "just stick a couple of dots on their face")
					for e=-1,1,2 do
						table.insert(eyes,part("FanEye",Vector3.new(.14,.14,.05),CFrame.new(fx+e*.2,y+2.05,z+.3+.47),Color3.fromRGB(20,20,20)))
					end
				end
				if rnd()<.34 then
					table.insert(fans,{parts={body,head,eyes[1],eyes[2]},phase=rnd()*6})
				end
			end
		end
		part("Roof",Vector3.new(112,.6,16),CFrame.new(0,g0+rows*1.7+5,-22-rows*1.1)*CFrame.Angles(math.rad(-8),0,0),Color3.fromRGB(30,34,46))
		for x=-36,36,24 do
			part("Floodlight",Vector3.new(4,1.2,.4),CFrame.new(x,g0+rows*1.7+7,-20),Color3.fromRGB(255,248,220),Enum.Material.Neon)
		end
		for _,f in ipairs(fans) do
			f.base={}
			for k,p in pairs(f.parts) do f.base[k]=p.CFrame end
		end
	end
	local cam=Instance.new("Camera")
	cam.FieldOfView=tonumber(opts.fov) or 42
	cam.CFrame=CFrame.lookAt(Vector3.new(0,ground+4.8,18.5),Vector3.new(0,ground+3,-3))
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(190,190,215)
	viewport.LightColor=Color3.fromRGB(255,240,205)
	viewport.LightDirection=Vector3.new(.4,-.8,-1)
	model.Parent=viewport
	local function poseAt(m,s)
		if s>m.times[#m.times] then
			return blend(m.keys[#m.keys],m.keys[1],smooth(math.min(1,(s-m.times[#m.times])/m.hold)))
		end
		for k=2,#m.keys do
			if s<m.times[k] then return blend(m.keys[k-1],m.keys[k],smooth((s-m.times[k-1])/(m.times[k]-m.times[k-1]))) end
		end
		return m.keys[#m.keys]
	end
	local function place(m,q)
		local j=joints(q,m.w)
		local here=m.base*CFrame.new(0,m.ground-lowest(j,m.L)+q.lift,0)
		for _,r in ipairs(m.parts) do
			local joint=r.limb==0 and j[r.group] or j[r.limb][r.group]
			r[1].CFrame=here*joint*r.rel
		end
		return here,j
	end
	local function carryCup(here,j)
		if #cupParts==0 then return end
		-- between his two hands (the ends of the forearms), standing upright
		local a=(here*j[1].fore*CFrame.new(0,-1.1,0)).Position
		local b=(here*j[2].fore*CFrame.new(0,-1.1,0)).Position
		local at=CFrame.new((a+b)/2+Vector3.new(0,.5,0)) -- 21 Dec: held up clear of his head (it sat on it like a hat)
		for _,c in ipairs(cupParts) do c[1].CFrame=at*c[2] end
	end
	-- Reduced Motion: one held pose each (cup up, the rest in their move's second pose), no looping
	if opts.calm then
		for i,m in ipairs(men) do
			local here,j=place(m,m.keys[math.min(#m.keys,i==1 and 3 or 3)])
			if i==1 then carryCup(here,j) end
		end
		return true
	end
	local fansAt
	local seconds=tonumber(opts.seconds) or math.huge
	local start=os.clock()
	while viewport.Parent and not (opts.stop and opts.stop()) do
		local s=os.clock()-start
		if s>=seconds then break end
		for i,m in ipairs(men) do
			-- the captain: hold, lift, then jump with it over and over (from the "Lift" pose on)
			local t
			if i==1 then
				t=s<m.times[3] and s or m.times[3]+(s-m.times[3])%(m.times[#m.times]-m.times[3])
			else
				t=(s+m.phase*m.cycle)%m.cycle
			end
			local here,j=place(m,poseAt(m,t))
			if i==1 then carryCup(here,j) end
		end
		if not (opts.lite and fansAt and s-fansAt<1/15) then -- phones: 15 bounces a second is plenty
			fansAt=s
			for _,f in ipairs(fans) do -- a gentle bounce, out of step (no flashing)
				local up=CFrame.new(0,math.abs(math.sin(s*5+f.phase))*.45,0)
				for k,p in pairs(f.parts) do p.CFrame=up*f.base[k] end
			end
		end
		game:GetService("RunService").RenderStepped:Wait()
	end
	return true
end

return Player
