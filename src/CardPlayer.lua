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
	local function printKit(x,y,width,height,angle)
		box("Pattern",body*at(x,y,.446,0,0,angle),width,height,.016,trim)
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
  for _,p in ipairs(a.crest) do
   local rgb=p[5]
   box("Club Crest",body*at(.39+((p[1]+p[3])/2/n-.5)*.38,.35+(.5-(p[2]+p[4])/2/n)*.38,.49),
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
			box("Sideburn",head*at(i*.666,-.39,.655),.15,.54,.08,b)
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
		box("Knee",hip*at(0,-.745,0),.661,.25,.69,s)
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
return Player
