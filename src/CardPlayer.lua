-- ModuleScript in ReplicatedStorage. Each entry keeps its existing save key.
local Player = {}
local skin = { light={252,190,134}, tan={232,157,96}, brown={172,98,54}, dark={112,63,42}, deep={80,46,35} }
local hair = { black={26,20,25}, dark={49,31,25}, brown={112,62,34}, lightbrown={160,102,62},
	blond={246,194,78}, fair={211,163,92}, ginger={186,69,23}, silver={190,198,211} }
Player.SKIN,Player.HAIR=skin,hair -- (the phone's simpler match men use the same colours)
local ink, white, pink = {17,19,36}, {255,255,251}, {248,89,99}
Player.BODY_DEPTH=1.16 -- front to back (it was .88: a big head on a thin body from the side, Mark 23 Dec)
Player.HEAD_SIZE=1.13 -- the branding's heads are a bit bigger than the body
-- the shapes geometry asks for: true = a ball, "egg" = a ball stretched to the part's size, "post" = a round post (along
-- its X), "cap" = a soft rounded limb standing along its Y (Roblox's own head shape: built in, so it's there on every device)
function Player.shape(p,round,size)
	if round=="cap" then
		local m=Instance.new("SpecialMesh")
		m.MeshType=Enum.MeshType.Head
		local d=math.min(size.X,size.Z)
		m.Scale=Vector3.new(size.X/d,1,size.Z/d)
		m.Parent=p
	elseif round=="egg" then
		local m=Instance.new("SpecialMesh")
		m.MeshType=Enum.MeshType.Sphere
		m.Parent=p
	elseif round then p.Shape=round=="post" and Enum.PartType.Cylinder or Enum.PartType.Ball end
end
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
-- The rounded player's shapes, once every one is uploaded (else nil: block players).
local found,parts=false,nil
function Player.shapes()
	if not found then
		found=true
		local ok,list=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("PlayerShapes",5)) end)
		if ok and type(list)=="table" and list.ready() then parts=list.PARTS end
	end
	return parts
end
function Player.useShapes(list) found,parts=true,list end -- (tests: with or without them)
-- THE FOOTBALL (Mark, 27 Dec: "i got some football models into studio use the best suited"): the model "Football" from his
-- inventory, mesh and picture only. ballReady once it's here; till then (or if it never comes) the ball with the stuck-on panels.
Player.BALL={id="rbxassetid://433989406",tex="rbxassetid://433989409",s=1.968}
Player.ballReady=false
-- Fetches every shape as the game opens, so nobody is invisible while his pieces load.
function Player.preload()
	local list={}
	for _,m in pairs(Player.shapes() or {}) do
		local mesh=Instance.new("SpecialMesh")
		mesh.MeshType=Enum.MeshType.FileMesh mesh.MeshId=m.id
		table.insert(list,mesh)
	end
	if #list>0 then game:GetService("ContentProvider"):PreloadAsync(list) end
	pcall(function()
		local b=Instance.new("SpecialMesh")
		b.MeshType=Enum.MeshType.FileMesh b.MeshId=Player.BALL.id b.TextureId=Player.BALL.tex
		local come={}
		game:GetService("ContentProvider"):PreloadAsync({b},function(id,status)
			if status==Enum.AssetFetchStatus.Success then come[string.match(tostring(id),"%d+$") or id]=true end
		end)
		Player.ballReady=come[string.match(Player.BALL.id,"%d+$")]==true and come[string.match(Player.BALL.tex,"%d+$")]==true
		b:Destroy()
	end)
	for _,mesh in ipairs(list) do mesh:Destroy() end
	return #list
end
-- Gives a plain Part one of the shapes, stretched to size.
function Player.dress(p,shape,size)
	if shape=="football" then
		local b=Instance.new("SpecialMesh")
		b.MeshType=Enum.MeshType.FileMesh
		b.MeshId,b.TextureId=Player.BALL.id,Player.BALL.tex
		b.Scale=size/Player.BALL.s
		b.Parent=p
		return
	end
	local m=parts and parts[shape]
	if not m then return end
	local mesh=Instance.new("SpecialMesh")
	mesh.MeshType=Enum.MeshType.FileMesh
	mesh.MeshId=m.id
	mesh.Scale=Vector3.new(-size.X,size.Y,-size.Z) -- (the .glb import turned every shape back to front: both minus = half a turn)
	mesh.Parent=p
end
-- The same for people who aren't players (fans, stall holders): size = {x,y,z}; "ball" = a plain sphere (needs no upload);
-- back = he faces -Z.
function Player.dressAs(p,shape,size,back)
	if shape=="ball" then
		local mesh=Instance.new("SpecialMesh")
		mesh.MeshType=Enum.MeshType.Sphere
		mesh.Scale=Vector3.new(size[1]/p.Size.X,size[2]/p.Size.Y,size[3]/p.Size.Z)
		mesh.Parent=p
	else
		local s=back and -1 or 1
		Player.dress(p,shape,Vector3.new(size[1]*s,size[2],size[3]*s))
	end
end
function Player.resolve(entry,custom)
	local p=entry.player
	local t=string.lower(p.look or "")
	local seed=0
	local id=p.name or entry.key -- his name, so his face and boots are the same on his card and in the match
	for i=1,#id do seed=(seed*31+id:byte(i))%65521 end
	local a={
		skin=match(t,{{"dark skin","dark"},{"brown skin","brown"},{"tan skin","tan"},{"light skin","light"}},"tan"),
		hair=match(t,{{"blond","blond"},{"bleached","blond"},{"fair","fair"},{"ginger","ginger"},{"light brown","lightbrown"},{"brown hair","brown"},{"black","black"}},"dark"),
		style=match(t,{{"shaved","shaved"},{"bald","bald"},{"bun","bun"},{"twists","twists"},{"afro","afro"},{"curly","curly"},{"long","long"},{"slicked","slick"},{"swept","swept"}},"short"),
		beard=match(t,{{"light beard","stubble"},{"stubble","stubble"},{"beard","full"}},"none"),
		build=match(t,{{"very tall","tall"},{"tall","tall"},{"big lad","broad"},{"small","small"},{"skinny","slim"}},"regular"),
		pose=({GK="save",DEF="run",MID="dribble",FWD="kick"})[p.pos] or "kick",
		face=({"grin","smile","grin","focus"})[seed%4+1],
		key=math.floor(seed/5),
		boots=({ink,{245,75,37},{253,202,35},{30,208,184}})[math.floor(seed/3)%4+1],
		freckles=t:find("ginger",1,true)~=nil or (t:find("light skin",1,true)~=nil and seed%5==0),
		keeper=p.pos=="GK", side=seed%2==0 and 1 or -1,
	}
	merge(a,p.appearance)
	merge(a,custom)
	local kit=merge({},entry.club.kit)
	if a.keeper then merge(kit,entry.club.keeperKit or {shirt={61,218,105},trim={16,58,64},shorts={17,36,58},pattern="band"}) end
	a.kit=merge(kit,a.kit)
	if a.kit.boots then a.boots=a.kit.boots end -- your team: black, or the pair you bought (Data.strip)
	a.shapes=Player.shapes()
	return a
end

-- What the plain match man (phones) needs to look like his card: his own skin, hair, hair style, beard and face.
function Player.features(name,look)
	local a=Player.resolve({key=tostring(name),player={name=name,look=look or "",pos="MID"},club={kit={}}})
	local h=hair[a.hair] or hair.dark
	return {skin=skin[a.skin] or skin.tan,hair=h,lit=shade(h,1.2),dim=shade(h,.8),brow=shade(h,.62),style=a.style,beard=a.beard,face=a.face,side=a.key%2==0 and 1 or -1,shapes=a.shapes}
end

-- THE ROUNDED PLAYER, as the promo pictures (Mark, 23 Dec): the same joints and part names as the blocks below, so every pose, run and
-- celebration works on both. a.shapes = PlayerShapes.PARTS. part() gets two more values: the shape's name and size.
local function rounded(a,part)
	local M=a.shapes
	local function at(x,y,z,rx,ry,rz)
		return CFrame.new(x,y,z)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
	end
	local function box(name,cf,w,h,d,c,round) part(name,cf,Vector3.new(w,h,d),c,round) end
	-- size = the part's own size where the joints are measured from it (shirt, sock); the shape's true size goes along as well
	local function put(name,cf,shape,c,sx,sy,sz,size)
		local m=M[shape]
		sx,sy,sz=sx or 1,sy or 1,sz or 1
		local real=Vector3.new(m.s[1]*sx,m.s[2]*sy,m.s[3]*sz)
		part(name,cf*CFrame.new(m.c[1]*sx,m.c[2]*sy,m.c[3]*sz),size or real,c,nil,shape,real)
	end
	local function colour(v,palette) return type(v)=="table" and v or palette[v] end
	local s,h=colour(a.skin,skin) or skin.tan,colour(a.hair,hair) or hair.dark
	local k,side,plain=a.kit,a.side,a.match
	local shirt,trim,shorts=k.shirt,k.trim,k.shorts
	local kick,save,run,stand=a.pose=="kick",a.pose=="save",a.pose=="run",a.pose=="stand" or a.pose=="kit"
	local lean=stand and 0 or save and -28 or kick and 13 or -9
	local root=at(0,0,0,0,0,lean*side)
	local body=root*at(0,.76,0,stand and 0 or 5,stand and 0 or -13*side)
	local w=({broad=1.86,slim=1.4,small=1.48})[a.build] or 1.62
	local L=({tall=1.19,small=.89})[a.build] or 1.04
	local wide=w/1.62
	put("Jersey",body,"torso",shirt,wide,1,.965,Vector3.new(w,1.6,.88))
	local function printKit(x,y,width,height,angle)
		-- (his sides are rounded: nothing printed may stick out past the flat of his chest)
		-- (Mark, 24 Dec: "the pattern floats just in front of the kit": it lies on the cloth now, and stops where the waist goes round)
		local reach=(y-height/2<-.2 and .63 or .69)*wide
		if (angle or 0)==0 then
			local l,r=math.max(-reach,x-width/2),math.min(reach,x+width/2)
			local b,t=math.max(-.70,y-height/2),math.min(.70,y+height/2)
			if r-l<=.01 or t-b<=.01 then return end
			x,y,width,height=(l+r)/2,(b+t)/2,r-l,t-b
		else x,y,width,height=x*.88,y*.88,width*.84,height*.92 end
		box("Pattern",body*at(x,y,.440,0,0,angle),width,height,.02,trim)
	end
	for _,p in ipairs(k.panels or {}) do printKit(p[1]*w,p[2]*1.6,p[3]*w,p[4]*1.6,p[5]) end
	if not k.panels then
		if k.pattern=="sash" then printKit(0,0,1.84,.33,44)
		elseif k.pattern=="band" then printKit(0,0,w,.42)
		elseif k.pattern=="stripe" then printKit(0,0,.38,1.6)
		elseif k.pattern=="stripes" then for i=-1,1 do printKit(i*w*.34,0,w*.16,1.6) end
		elseif k.pattern=="hoops" then for i=-1,1 do printKit(0,i*.53,w,.24) end end
	end
	put("Collar",body,"collar",trim,wide)
	if a.crest then
		local n=a.crestSamples
		for ci,p in ipairs(a.crest) do
			local rgb=p[5]
			box("Club Crest",body*at(.39+((p[1]+p[3])/2/n-.5)*.38,.33+(.5-(p[2]+p[4])/2/n)*.38,.50+(ci%10)*.003),
				(p[3]-p[1])/n*.38,(p[4]-p[2])/n*.38,.02,{math.floor(rgb/65536),math.floor(rgb/256)%256,rgb%256})
		end
	else
		box("Badge",body*at(.42,.37,.48,0,0,45),.21,.21,.05,ink)
		box("BadgeInlay",body*at(.42,.37,.51,0,0,45),.13,.13,.025,trim)
	end
	if k.sponsor then
		local plate=body*at(0,-.12,.48)
		box("Sponsor",plate,.82,.23,.04,shorts)
		for _,r in ipairs(k.sponsorMark or {}) do box("Sponsor Logo",plate*at(r[1],r[2],.024),r[3],r[4],.01,white) end
	end
	local head=root*at(0,2.24,.08,-5,side*7,-side*lean*.55)
	put("Face",head,"head",s)
	put("Neck",body,"neck",shade(s,.94),wide)
	local cross=a.face~="smile"
	put("Eye",head,"eyes",ink)
	put("Glint",head,"glints",white)
	-- (seen in Studio: the brows and moustache sat half inside his head, so they come forward, and the brows are thicker)
	put("Brow",head*at(0,cross and -.10 or -.12,.085),cross and "brow_cross" or "brow_up",shade(h,.7),1,1.4)
	if a.beard~="none" then put("Jaw",head*at(0,0,a.beard=="full" and .055 or 0),a.beard=="full" and "beard" or "stubble",a.beard=="full" and shade(h,.8) or shade(s,.7)) end
	if a.face=="focus" then put("Smile",head,"smirk",{70,24,28})
	else
		put("Mouth",head,"mouth",{84,20,30})
		put("Teeth",head,"teeth",white)
		put("Tongue",head,"tongue",{226,62,62})
	end
	if a.style~="bald" then
		-- shaved = a buzz cut, close to the skin's own colour, as the promo
		put("Crown",head,a.style=="shaved" and "hair_buzz" or M["hair_"..tostring(a.style)] and "hair_"..a.style or "hair_short",
			a.style=="shaved" and shade(s,.5) or h)
	end
	if a.headband then put("Headband",head*at(0,.40,0),"band",a.headband,2.36,1.0,2.14) end
	for _,i in ipairs({-1,1}) do
		local lead=i==side
		local arm=body*at(i*(w/2+.21),.47,0,a.pose=="kit" and 0 or lead and -19 or 25,0,i*(a.pose=="kit" and 24 or stand and 7 or save and (lead and 147 or 112) or run and 32 or 63))
		put("Sleeve",arm*at(0,-.17,0),"sleeve",k.sleeves or shirt)
		put("Cuff",arm*at(0,-.57,0),"cuff",trim)
		if a.captain and i==-1 then put("Captain",arm*at(0,-.32,0),"cuff",{255,197,14},1.02,1.6,1.02) end
		local fore=arm*at(0,-.61,0,run and -56 or -18)
		put("Arm",fore*at(0,-.43,0),"arm",a.keeper and shirt or s)
		if a.tape then put("Tape",fore*at(0,-.42,0),"band",a.tape,.8,.9,.8) end
		if a.keeper then put("Glove",fore*at(0,-.83,0),"glove",white) put("Tape",fore*at(0,-.50,0),"band",trim,.86,1,.86) end
		local hip=root*at(i*.392,0,0,stand and 0 or lead and (kick and -71 or -37) or 29,0,i*(stand and 3 or save and 22 or (lead and 10 or 39)))
		put("Shorts",hip*at(0,-.3,0),"shorts",shorts)
		put("Knee",hip*at(0,-.70,0),"knee",s)
		local calf=hip*at(0,-.84,0,stand and 0 or lead and (kick and 6 or 29) or 53)
		put("Sock",calf*at(0,-L/2,0),"sock",k.socks or shirt,1,L/1.04,1,Vector3.new(.658,L,.71))
		put("SockStripe",calf*at(0,-.10,0),"band",trim)
		local foot=calf*at(0,-L,.16,stand and 0 or lead and -9 or 15)
		put("Boot",foot,"boot",a.boots)
		put("Sole",foot,"sole",plain and ink or shade(a.boots,.72))
	end
	if a.ball~=false then
		local c=save and at(side*2.53,1.54,.85) or kick and at(side*1.47,-1.34,1.85) or at(side*1.29,-1.63,1.12)
		if Player.ballReady then
			local size=Vector3.new(1.26,1.26,1.26)
			part("Ball",c*at(0,0,0,20,30),size,white,nil,"football",size)
		else
			box("Ball",c,1.23,1.23,1.23,white,true)
			for _,v in ipairs({{0,0},{0,68},{0,-68},{65,0},{-65,0},{40,46},{-40,-46}}) do
				box("Panel",c*at(0,0,0,v[1],v[2])*at(0,0,.566,0,0,35),.286,.286,.113,ink)
			end
		end
	end
end

-- Until every shape is uploaded: the same man in round and rounded pieces that are built into Roblox.
-- Geometry uses local joint frames. Camera looks down -Z, so positive Z comes forward.
local function geometry(a,part)
	if a.shapes then return rounded(a,part) end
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
	-- "kit" = just the strip, arms held out evenly (Player.kit)
	local still=a.pose=="stand" or a.pose=="kit"
	local lean=still and 0 or save and -28 or kick and 13 or -9
	local root=at(0,0,0,0,0,lean*side)
	local body=root*at(0,.76,0,still and 0 or 5,still and 0 or -13*side)
	local w=({broad=1.86,slim=1.4,small=1.48})[a.build] or 1.62
	local L=({tall=1.19,small=.89})[a.build] or 1.04
	-- the promo art's soft shirt: flat front and back for the prints, round down all four corners
	local SR,BD=.2,Player.BODY_DEPTH
	local F=BD/2-.44 -- how far the front of the shirt has come out: everything printed on it moves with it
	box("Jersey",body,w,1.6,BD-SR*2,shirt)
	box("Shirt",body,w-SR*2,1.598,BD,shirt)
	for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
		box("Shirt",body*at(x*(w/2-SR),0,z*(BD/2-SR),0,0,90),1.599,SR*2,SR*2,shirt,"post")
	end end
	for _,i in ipairs({-1,1}) do -- soft shoulders: the shirt runs down into the sleeve
		box("Shirt",body*at(i*(w/2+.02),.55,0,0,0,-i*20),.86,.56,.9,k.sleeves or shirt,"egg")
	end
	box("Waist",root*at(0,.02,0),1.4,.34,1,shorts)
	-- a neck, and the collar all the way round it
	box("Neck",body*at(0,.9,.02,0,0,90),.3,.8,.8,s,"post")
	box("Collar",body*at(0,.81,.02,0,0,90),.14,1.02,1.02,trim,"post")
	-- no two pieces in the same plane (that flickers, Mark 20 Dec): each print a hair further out than the last,
	-- and a hair smaller than the shirt so its edges never sit on the shirt's own edges
	local prints=0
	local function printKit(x,y,width,height,angle)
		prints+=1
		if angle==nil or angle%180==0 then -- a hoop or band that reaches the side goes round the corner
			local edge=w/2-SR
			local l,r=x-width/2,x+width/2
			local reach=w/2-.1
			if l>=-reach and r<=reach then edge=reach end -- stops short of the side: it stays flat
			for _,i in ipairs({-1,1}) do
				if (i<0 and l<-reach) or (i>0 and r>reach) then
					local h=math.min(y+height/2,.795)-math.max(y-height/2,-.795)
					local mid=(math.min(y+height/2,.795)+math.max(y-height/2,-.795))/2
					if h>0 then
						box("Pattern",body*at(i*edge,mid,BD/2-SR,0,0,90),h*.99,SR*2+.02+prints*.004,SR*2+.02+prints*.004,trim,"post")
						box("Pattern",body*at(i*(w/2),mid,0),.02+prints*.004,h*.985,BD-SR*2,trim) -- and along his side
					end
				end
			end
			l,r=math.max(l,-edge),math.min(r,edge)
			if r<=l then return end
			x,width=(l+r)/2,r-l
		end
		box("Pattern",body*at(x,y,F+.446+prints*.004,0,0,angle),width*.99,height*.99,.016,trim)
	end
	if k.panels then
		for _,p in ipairs(k.panels) do printKit(p[1]*w,p[2]*1.6,p[3]*w,p[4]*1.6,p[5]) end
	elseif k.pattern=="sash" then printKit(0,0,1.84,.33,44)
	elseif k.pattern=="band" then printKit(0,0,w,.42)
	elseif k.pattern=="stripe" then printKit(0,0,.38,1.6)
	elseif k.pattern=="stripes" then for i=-1,1 do printKit(i*w*.34,0,w*.16,1.6) end
	elseif k.pattern=="hoops" then for i=-1,1 do printKit(0,i*.53,w,.24) end end
 if k.collar==2 then box("Collar",body*at(0,.708,F+.47),.45,.10,.035,trim)
 elseif k.collar==3 then box("Collar",body*at(0,.706,F+.47),.56,.17,.035,trim)
 else for _,i in ipairs({-1,1}) do
  box("Collar",body*at(i*.15,.68,F+.47,0,0,i*32),.39,.095,.035,trim)
 end end
 if a.crest then
  local n=a.crestSamples
  for ci,p in ipairs(a.crest) do
   local rgb=p[5]
   box("Club Crest",body*at(.39+((p[1]+p[3])/2/n-.5)*.38,.35+(.5-(p[2]+p[4])/2/n)*.38,F+.49+(ci%10)*.003),
    (p[3]-p[1])/n*.38,(p[4]-p[2])/n*.38,.02,{math.floor(rgb/65536),math.floor(rgb/256)%256,rgb%256})
  end
 else
  box("Badge",body*at(.45,.39,F+.47,0,0,45),.21,.21,.04,ink)
  box("BadgeInlay",body*at(.45,.39,F+.5,0,0,45),.13,.13,.025,trim)
 end
 if k.sponsor then
  local plate=body*at(0,-.12,F+.47)
  box("Sponsor",plate,.82,.23,.033,shorts)
  for _,r in ipairs(k.sponsorMark or {}) do
   box("Sponsor Logo",plate*at(r[1],r[2],.02),r[3],r[4],.01,white)
  end
 end
	-- THE FACE OF THE BRAND (Mark, 23 Dec: "make the game characters look like the branding more"): the lads on the icon
	-- and posters. A bigger, rounded head, tall oval eyes, thick cheeky eyebrows, a nose, a huge laugh and chunky hair.
	-- a.lite (the 22 match men): fewer pieces, the same look from the TV camera.
	local head=root*at(0,2.32,.08,-5,side*7,-side*lean*.55)
	local H,lite=Player.HEAD_SIZE,a.lite or a.match
	-- pieces of the head, in the old head's measurements
	local function hat(x,y,z,rx,ry,rz) return head*at(x*H,y*H+.09,z*H,rx,ry,rz) end
	local function on(name,cf,sx,sy,sz,c,round) box(name,cf,sx*H,sy*H,sz*H,c,round) end
	local function egg(name,cf,sx,sy,sz,c) on(name,cf,sx,sy,sz,c,"egg") end
	local R=.23 -- how round the head's corners are
	-- a block with round corners, from `top` down to `bottom`; chin = its bottom edges are round too
	local function block(name,top,bottom,bw,bd,r,c,chin)
		local low=chin and bottom+r or bottom
		local mid,tall=(top+low)/2,top-low
		on(name,hat(0,mid,0),bw-r*2,tall,bd,c)
		name=name=="Face" and "Cheek" or name
		on(name,hat(0,mid,0),bw,tall-.005,bd-r*2,c)
		for _,x in ipairs({-1,1}) do for _,z in ipairs(lite and name=="Cheek" and {1} or {-1,1}) do
			on(name,hat(x*(bw/2-r),mid,z*(bd/2-r),0,0,90),tall-.003,r*2,r*2,c,"post")
		end end
		if not chin then return end
		on(name,hat(0,bottom+r/2,0),bw-r*2,r,bd-r*2,c)
		for _,i in ipairs({-1,1}) do
			on(name,hat(0,low,i*(bd/2-r)),bw-r*2,r*2,r*2,c,"post")
			on(name,hat(i*(bw/2-r),low,0,0,90),bd-r*2,r*2,r*2,c,"post")
			for _,z in ipairs({-1,1}) do on(name,hat(i*(bw/2-r),low,z*(bd/2-r)),r*2,r*2,r*2,c,true) end
		end
	end
	block("Face",.695,-.695,1.48,1.33,R,s,not lite)
	local darkHair=shade(h,.68)
	local face,style=a.face,a.style
	local bearded=a.beard=="full"
	for _,i in ipairs({-1,1}) do
		local x=i*.285
		egg("Eye",hat(x,face=="smile" and .06 or .03,.665),.2,.39,.1,ink)
		if not lite then
			egg("Glint",hat(x-.03,face=="smile" and .155 or .125,.712),.075,.12,.04,white)
			egg("Ear",hat(i*.755,-.04,-.02),.15,.33,.27,shade(s,.94))
		end
		on("Brow",hat(x+i*.015,face=="smile" and .345 or .315,.69,0,0,i*(face=="focus" and 24 or face=="smile" and -7 or 15)),.4,.125,.1,darkHair)
	end
	egg("Nose",hat(0,-.13,.68),.2,.15,.2,shade(s,.86))
	if a.freckles and not bearded and not lite then
		for _,i in ipairs({-1,1}) do for j,d in ipairs({{.33,-.21},{.42,-.27},{.47,-.18}}) do
			egg("Freckle",hat(i*d[1],d[2],.663),.055,.055,.03,shade(s,.7))
		end end
	end
	if a.beard~="none" then
		local b=bearded and darkHair or shade(s,.7)
		local out=bearded and .05 or .012
		block("Jaw",-.375,-.695-out,1.48+out*2,1.33+out*2,R+out,b,not lite)
		for _,i in ipairs({-1,1}) do
			on("Sideburn",hat(i*.735,-.26,.12),.04+out,.44,.3,b)
		end
		if bearded then on("Jaw",hat(0,-.215,.685),.66,.085,.09,b) end
	end
	-- the mouth: laughing, a big toothy grin, or gritted teeth
	if face=="grin" then
		on("Mouth",hat(0,-.335,.68),.66,.17,.11,{84,22,34})
		egg("Mouth",hat(0,-.415,.675),.655,.37,.13,{84,22,34})
		on("Teeth",hat(0,-.292,.7),.6,.1,.11,white)
		if not lite then egg("Tongue",hat(0,-.505,.71),.36,.14,.1,pink) end
	elseif face=="smile" then
		egg("Smile",hat(0,-.335,.655),.62,.4,.045,ink)
		egg("Teeth",hat(0,-.335,.662),.53,.31,.05,white)
		on("Cheek",hat(0,-.235,.6),.64,.2,.18,s) -- covers the top half: a wide smile
	else
		on("Mouth",hat(0,-.36,.675),.56,.18,.1,ink)
		on("Teeth",hat(0,-.36,.69),.49,.11,.1,white)
		if not lite then for _,x in ipairs({-.12,0,.12}) do on("Smile",hat(x,-.36,.696),.018,.112,.1,ink) end end
	end
	if style=="shaved" then
		-- a buzz cut: a thin cap that follows the round corners
		local buzz={(s[1]+darkHair[1]*2)/3,(s[2]+darkHair[2]*2)/3,(s[3]+darkHair[3]*2)/3}
		on("Crown",hat(0,.6,-.02),1.5-R*2,.3,1.33,buzz)
		on("Crown",hat(0,.6,-.02),1.5,.295,1.33-R*2,buzz)
		for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
			on("Crown",hat(x*(.75-R),.6,z*(.665-R)-.02,0,0,90),.297,R*2,R*2,buzz,"post")
		end end
		egg("Crown",hat(0,.73,-.02),1.4,.26,1.24,buzz)
		-- and down the sides and the back of his head, so it isn't a lid on a bare box
		on("Nape",hat(0,.2,-.05),1.5,.62,1.33-R*2,buzz)
		on("Nape",hat(0,.2,-.35),1.5-R*2,.617,.68,buzz)
		for _,i in ipairs({-1,1}) do on("Nape",hat(i*(.75-R),.2,-.69+R,0,0,90),.615,R*2,R*2,buzz,"post") end
	elseif style=="bald" then
		egg("Crown",hat(0,.67,0),1.4,.36,1.25,s)
	else
		-- cropped sides and back, then the hair itself in big chunks
		local low=style=="long" and -.68 or -.305 -- where it stops at the back
		on("Crown",hat(0,.6,.055),1.52,.36,.95,darkHair)
		on("Nape",hat(0,(.78+low)/2,-.54),1.48-R*2,.78-low,.37,darkHair)
		for _,i in ipairs({-1,1}) do -- round the back corners of his head
			on("Nape",hat(i*(.75-R),(.779+low)/2,-.68+R-.04,0,0,90),.779-low,R*2+.04,R*2+.04,darkHair,"post")
		end
		for _,i in ipairs({-1,1}) do
			on("Temple",hat(i*.735,style=="long" and .02 or .32,-.17),.13,style=="long" and 1.3 or .5,.86,darkHair)
		end
		if style=="curly" or style=="afro" then
			-- tight round curls in rows over the top and down the back
			local afro=style=="afro"
			local d=afro and .64 or .48
			local up,wide=afro and .2 or 0,afro and 1.16 or 1
			for row=0,(lite and 2 or 3) do
				local z=.52-row*(lite and .52 or .37)
				for i=-2,2 do
					local arch=math.cos(i*.55)
					on("Lock",hat(i*.35*wide,.66+up+arch*.36-(row==0 and .1 or 0),z),d,d,d,shade(h,.92+((i*3+row*5)%4)*.09),true)
				end
			end
			if not lite then for _,i in ipairs({-1,1}) do for j=0,2 do
				on("Lock",hat(i*(.74+up*.6),.42+up*.4,.28-j*.36),d*.86,d*.86,d*.86,shade(h,.9+j*.07),true)
			end end end
		elseif style=="twists" then
			-- short twists standing up and flopping over, lighter at the tips
			for row=0,(lite and 1 or 2) do for i=-2,2 do
				local lean2=i*20+(row%2==0 and 6 or -6)
				local cf=hat(i*.31,.9-math.abs(i)*.05,.42-row*.42,30-row*24,0,-lean2)
				egg("Lock",cf,.33,.76,.36,h)
				if not lite then egg("Lock",cf*at(0,.27*H,0),.27,.32,.3,shade(h,1.6)) end
			end end
		elseif style=="slick" then
			for i=-2,2 do egg("Fringe",hat(i*.29,.86-math.abs(i)*.05,-.02,-13,0,-i*5),.42,.46,1.44,shade(h,1+(i%2)*.16)) end
		elseif style=="bun" then
			for i=-1,1 do egg("Fringe",hat(i*.42,.76,.02,-9,0,-i*8),.64,.5,1.38,shade(h,1+(i%2)*.14)) end
			on("Bun",hat(0,1.26,-.3),.66,.66,.66,h,true)
			egg("Lock",hat(-.17,1.58,-.32,0,0,28),.17,.44,.2,shade(h,1.14))
			egg("Lock",hat(.15,1.58,-.32,0,0,-24),.17,.4,.2,h)
		else
			-- the messy mop off the icon: fat pointed chunks swept over the forehead, up on top and down the sides
			local way=style=="swept" and 1 or a.side
			for i=-2,2 do
				egg("Fringe",hat(i*.3,.72+(i%2)*.06,.52,20,0,way*(38+i*7)),.38,.72,.46,shade(h,1.02+((i+2)%3)*.13))
			end
			for i=-1,1 do
				egg("Fringe",hat(i*.42,1.0-math.abs(i)*.09,.16,-14,0,way*24-i*16),.5,.74,.66,shade(h,1.1-math.abs(i)*.08))
				egg("Fringe",hat(i*.44,.92-math.abs(i)*.08,-.36,-34,0,-i*22),.54,.66,.64,shade(h,.96+math.abs(i)*.08))
				egg("Lock",hat(i*.45,.5,-.7,8,0,-i*10),.52,.74,.26,shade(h,1.04-math.abs(i)*.08)) -- down the back
			end
			if not lite then
				egg("Lock",hat(way*.16,1.3,-.02,-18,0,way*48),.22,.56,.28,shade(h,1.2)) -- the bit that never lies flat
				for _,i in ipairs({-1,1}) do
					egg("Lock",hat(i*.76,.36,.3,0,0,i*12),.2,.56,.36,h)
					egg("Lock",hat(i*.77,.3,-.1,0,0,i*14),.2,.6,.4,shade(h,1.1))
				end
			end
			if style=="long" then for _,i in ipairs({-1,1}) do
				egg("Lock",hat(i*.77,-.18,.2,0,0,i*5),.24,1.15,.4,shade(h,1.1))
				egg("Lock",hat(i*.77,-.3,-.25,0,0,i*7),.26,1.2,.46,h)
			end end
		end
	end
	if a.headband then on("Headband",hat(0,.4,-.01),1.62,.15,1.42,a.headband) end
	for _,i in ipairs({-1,1}) do
		local lead=i==side
		local arm=body*at(i*(w/2+.21),.47,0,a.pose=="kit" and 0 or lead and -19 or 25,0,i*(a.pose=="kit" and 24 or a.pose=="stand" and 7 or save and (lead and 147 or 112) or run and 32 or 63))
		box("Sleeve",arm*at(0,-.17,0),.8,.92,.9,k.sleeves or shirt,"cap")
		box("Cuff",arm*at(0,-.54,0,0,0,90),.16,.83,.83,trim,"post")
		if a.captain and i==-1 then box("Captain",arm*at(0,-.32,0,0,0,90),.19,.92,.92,{255,197,14},"post") end
		local forearm=arm*at(0,-.61,0,run and -56 or -18)
		box("Arm",forearm*at(0,-.44,0),.66,1.06,.68,a.keeper and shirt or s,"cap")
		if not a.keeper and not lite then box("Hand",forearm*at(0,-.88,.02),.76,.58,.8,s,"cap") end -- a chunky fist
		if a.tape or a.keeper then box("Tape",forearm*at(0,-.58,0,0,0,90),.16,.71,.71,a.tape or trim,"post") end
		if a.keeper then box("Glove",forearm*at(0,-1.02,0),.8,.76,.8,white,"cap") end
		local hip=root*at(i*.392,0,0,still and 0 or lead and (kick and -71 or -37) or 29,0,i*(still and 3 or save and 22 or (lead and 10 or 39)))
		box("Shorts",hip*at(0,-.3,0,0,0,90),.78,.84,.84,shorts,"post")
		box("Knee",hip*at(0,-.74,0),.68,.56,.68,s,"cap") -- narrower than the sock: no flicker where they meet
		local calf=hip*at(0,-.84,0,still and 0 or lead and (kick and 6 or 29) or 53)
		box("Sock",calf*at(0,-L/2,0),.74,L,.74,k.socks or shirt,"cap")
		box("SockStripe",calf*at(0,-.15,0,0,0,90),.12,.75,.75,trim,"post")
		if not lite then box("SockStripe",calf*at(0,-.38,0,0,0,90),.12,.75,.75,trim,"post") end
		local boot=calf*at(0,-L,.16,still and 0 or lead and -9 or 15)
		box("Boot",boot,.8,.5,1.24,a.boots,"cap")
		box("Sole",boot*at(0,-.2,.02),.82,.14,1.26,a.boots==ink and white or ink,"cap")
		for _,x in ipairs({-.22,.22}) do
			box("Stud",boot*at(x,-.3,.2),.12,.1,.13,shade(ink,1.6))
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
	geometry(appearance,function(name,cf,size,c,round,shape,real)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.Material=Enum.Material.SmoothPlastic
		Player.shape(p,round,size)
		if shape then Player.dress(p,shape,real) end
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
	viewport.Ambient=Color3.fromRGB(132,136,152)
	viewport.LightColor=Color3.fromRGB(190,181,163)
	viewport.LightDirection=Vector3.new(.5,-.8,-1)
	model.Parent=viewport
	return cam,CFrame.new(cx,cy,0).Position,distance
end
-- JUST THE STRIP (Mark, 23 Dec, on the flat block shirts he had to pick from: "this is fucking terrible"): the shirt and
-- shorts the players wear, standing on their own, for the buttons you pick a kit with. Never moves, so eight are cheap.
local STRIP={Jersey=true,Shirt=true,Waist=true,Pattern=true,Collar=true,Sleeve=true,Cuff=true,Shorts=true}
function Player.kit(viewport,kit)
	local a=Player.resolve({key="Kit",player={pos="MID"},club={kit=kit}},{kit=kit,pose="kit",ball=false,side=1,lite=true})
	local model=Instance.new("Model")
	model.Name="Kit"
	local function add(name,cf,size,c,round,shape,real)
		if not STRIP[name] then return end
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.Material=Enum.Material.SmoothPlastic
		Player.shape(p,round,size)
		if shape then Player.dress(p,shape,real) end
		p.Size=size
		p.CFrame=cf
		p.Color=Color3.fromRGB(c[1],c[2],c[3])
		p.Parent=model
	end
	geometry(a,add)
	-- the hole for his neck
	if not a.shapes then add("Collar",CFrame.new(0,1.6,.02)*CFrame.Angles(0,0,math.rad(90)),Vector3.new(.1,.8,.8),shade(kit.shirt,.45),"post") end
	local cam=Instance.new("Camera")
	cam.CFrame=CFrame.lookAt(Vector3.new(-2.2,3.1,10),Vector3.new(0,.42,0))
	local function fit()
		local size=viewport.AbsoluteSize
		local ratio=size.Y>0 and size.X/size.Y or 1
		cam.FieldOfView=math.clamp(math.deg(2*math.atan(math.max(2.95,3.7/math.max(.1,ratio))/2/9.6)),1,120)
	end
	fit()
	viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(150,154,168)
	viewport.LightColor=Color3.fromRGB(215,206,188)
	viewport.LightDirection=Vector3.new(.5,-.8,-1)
	model.Parent=viewport
	return model
end
-- CELEBRATION ON A CARD (Mark, 19 Dec: "big screen pop up celebration clear view... use card graphics and
-- team kits"). The card's own 3D player does a celebration move (Celebrations.MOVES entry: four key poses on
-- the joints below, the same ones MatchDay uses in the 3D view) in the kit given in custom (today's strip).
-- Builds into `viewport`, plays for about `seconds` (or the move's own length), loops until opts.stop() says
-- so or the time is up, then leaves him standing. Looks only. Returns false if it couldn't build.
-- opts.still = n: no moving, he holds the move's pose n and the camera fits him (the CELEBRATIONS cards);
-- opts.turn = degrees he's turned from the camera; opts.shadow = a soft shadow under him; opts.fov, opts.aim = how wide and how high the camera looks.
local CREST={Face=true,Eye=true,Glint=true,Brow=true,Sideburn=true,Jaw=true,Mouth=true,Teeth=true,
	Tongue=true,Smile=true,Dimple=true,Crown=true,Nape=true,Temple=true,Lock=true,Bun=true,Fringe=true,Headband=true,
	Cheek=true,Ear=true,Nose=true,Freckle=true}
local LIMB={Sleeve="arm",Cuff="arm",Captain="arm",Arm="fore",Tape="fore",Glove="fore",Hand="fore",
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
	local okG=pcall(geometry,a,function(name,cf,size,col,round,shape,real)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.CanQuery=false
		p.CanTouch=false
		p.CastShadow=false
		p.Material=Enum.Material.SmoothPlastic
		Player.shape(p,round,size)
		if shape then Player.dress(p,shape,real) end
		p.Size=size
		p.CFrame=cf
		p.Color=Color3.fromRGB(col[1],col[2],col[3])
		p.Parent=model
		table.insert(parts,{p,name,cf})
	end)
	if not okG or #parts==0 then model:Destroy() return false end
	-- how he moves is Celebrations.motion's job (the pitch uses the same one)
	local lib=move.lib or select(2,pcall(function() return require(script.Parent:FindFirstChild("Celebrations")) end))
	if type(lib)~="table" or not lib.motion then model:Destroy() return false end
	local rig=lib.rig(parts,CREST,LIMB)
	local ground=rig.ground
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
	if opts.shadow then
		local s=Instance.new("Part")
		s.Name="Shadow"
		s.Anchored=true
		s.Shape=Enum.PartType.Cylinder
		s.Size=Vector3.new(.04,3.4,3.4)
		s.CFrame=CFrame.new(0,ground,0)*CFrame.Angles(0,0,math.pi/2)
		s.Color=Color3.fromRGB(10,14,28)
		s.Transparency=.55
		s.Parent=model
	end
	local cam=Instance.new("Camera")
	cam.FieldOfView=tonumber(opts.fov) or 40
	cam.CFrame=CFrame.lookAt(Vector3.new(0,ground+num(opts.aim,2.4)+.8,11),Vector3.new(0,ground+num(opts.aim,2.4),0))
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(132,136,152)
	viewport.LightColor=Color3.fromRGB(190,181,163)
	viewport.LightDirection=Vector3.new(.5,-.8,-1)
	model.Parent=viewport
	local calm=false
	pcall(function() calm=game:GetService("GuiService").ReducedMotionEnabled==true end)
	local motion=lib.motion(move,{fast=opts.fast,calm=calm,loop=true})
	local shadow=model:FindFirstChild("Shadow")
	local facing=CFrame.Angles(0,math.rad(num(opts.turn,0)),0)
	local roam=num(opts.roam,.45) -- how much of the move's travel fits in the picture
	local function place(q,near)
		local j,high=rig.place(q,near)
		local at=facing*CFrame.new(q.x*roam,0,q.z*roam)
		local here=CFrame.new(at.X,high,at.Z)*facing
		for _,r in ipairs(parts) do
			local joint=r.limb==0 and j[r.group] or j[r.limb][r.group]
			r[1].CFrame=here*joint*r.rel
		end
		if shadow then shadow.CFrame=CFrame.new(at.X,ground,at.Z)*CFrame.Angles(0,0,math.pi/2) end
	end
	if opts.still then
		place(motion.still(opts.still))
		local far=11
		local x1,x2,y1,y2=100,-100,ground-.15,-100
		for _,r in ipairs(parts) do
			local cf,h=r[1].CFrame,r[1].Size/2
			for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
				local v=cf*Vector3.new(x*h.X,y*h.Y,z*h.Z)
				local f=far/(far-v.Z)
				x1,x2,y1,y2=math.min(x1,v.X*f),math.max(x2,v.X*f),math.min(y1,v.Y*f),math.max(y2,v.Y*f)
			end end end
		end
		cam.CFrame=CFrame.new((x1+x2)/2,(y1+y2)/2,far)
		local size=viewport.AbsoluteSize
		local ratio=size.Y>0 and size.X/size.Y or 1
		cam.FieldOfView=math.clamp(math.deg(2*math.atan(math.max(4.2,y2-y1,(x2-x1)/ratio)*.54/far)),1,120)
		return true
	end
	local seconds=tonumber(opts.seconds) or motion.total
	local start=os.clock()
	while viewport.Parent and not (opts.stop and opts.stop()) do
		local s=os.clock()-start
		if s>=seconds then break end
		place(motion.at(s),{motion.at(math.max(0,s-.05)),motion.at(s+.05)})
		game:GetService("RunService").RenderStepped:Wait()
	end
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
			local okG=pcall(geometry,a,function(name,cf,size,col,round,shape,real)
				local p=Instance.new("Part")
				p.Name=name
				p.Anchored=true
				p.CanCollide=false
				p.CanQuery=false
				p.CanTouch=false
				p.CastShadow=false
				p.Material=Enum.Material.SmoothPlastic
				Player.shape(p,round,size)
				if shape then Player.dress(p,shape,real) end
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
				local poses,dance=#men==0 and Player.LIFT or nil,nil
				if not poses and type(dances)=="table" and #dances>0 then
					local mv=dances[(#men-1)%#dances+1]
					poses=type(mv)=="table" and type(mv.poses)=="table" and #mv.poses>0 and mv.poses or nil
					if poses and mv.lib and mv.lib.motion then dance={lib=mv.lib,play=mv.lib.motion(mv,{loop=true,calm=opts.calm})} end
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
				if dance then dance.rig=dance.lib.rig(parts,CREST,LIMB) end
				table.insert(men,{dance=dance,parts=parts,w=w,L=L,ground=lowest(rest,L),keys=keys,times=times,hold=hold,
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
		part("AdBoard",Vector3.new(110,1.4,.4),CFrame.new(0,g0+.7,-21),shirt:Lerp(Color3.new(0,0,0),.25))
		local hairs={Color3.fromRGB(40,28,24),Color3.fromRGB(92,56,32),Color3.fromRGB(214,170,84),Color3.fromRGB(176,72,36)}
		local function round(p) p.Shape=Enum.PartType.Cylinder return p end -- round heads like the players', not boxes
		local flat=CFrame.Angles(0,0,math.pi/2)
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
				local head=round(part("FanHead",Vector3.new(.9,1,1),CFrame.new(fx,y+1.95,z+.3)*flat,skins[1+math.floor(rnd()*#skins)]))
				local hair=round(part("FanHair",Vector3.new(.34,1.1,1.1),CFrame.new(fx,y+2.4,z+.22)*flat,rnd()<.2 and trim or hairs[1+math.floor(rnd()*#hairs)]))
				local eyes={}
				if r<=(opts.lite and 2 or 3) then -- the dot faces (Mark: "just stick a couple of dots on their face")
					for e=-1,1,2 do
						table.insert(eyes,part("FanEye",Vector3.new(.14,.14,.05),CFrame.new(fx+e*.2,y+2.02,z+.3+.47),Color3.fromRGB(20,20,20)))
					end
				end
				if rnd()<.34 then
					local up={body,head,hair,eyes[1],eyes[2]} -- the ones bouncing have their arms in the air
					if not opts.lite then
						for e=-1,1,2 do
							table.insert(up,part("FanArm",Vector3.new(.34,1.3,.4),CFrame.new(fx+e*.85,y+1.9,z+.3)*CFrame.Angles(0,0,-e*.35),col))
						end
					end
					table.insert(fans,{parts=up,phase=rnd()*6})
				end
			end
		end
		part("Roof",Vector3.new(112,.6,16),CFrame.new(0,g0+rows*1.7+5,-22-rows*1.1)*CFrame.Angles(math.rad(-8),0,0),shirt:Lerp(Color3.fromRGB(12,20,34),.72))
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
	-- (looking a bit over their heads, so the cup is clear of the words at the top)
	cam.CFrame=CFrame.lookAt(Vector3.new(0,ground+4.8,18.5),Vector3.new(0,ground+(type(opts.stadium)=="table" and (opts.lite and 5.6 or 4.4) or 3),-3))
	cam.Parent=viewport
	viewport.CurrentCamera=cam
	viewport.Ambient=Color3.fromRGB(145,146,164)
	viewport.LightColor=Color3.fromRGB(205,194,170)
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
	for _,m in ipairs(men) do -- a soft shadow under each man: without it they seemed to float
		local s=Instance.new("Part")
		s.Name="Shadow"
		s.Anchored=true
		s.CanCollide=false
		s.CastShadow=false
		s.Shape=Enum.PartType.Cylinder
		s.Size=Vector3.new(.04,3,3)
		s.Color=Color3.fromRGB(8,20,16)
		s.Material=Enum.Material.SmoothPlastic
		s.Transparency=.5
		s.CFrame=m.base*CFrame.new(0,ground+.05,0)*CFrame.Angles(0,0,math.pi/2)
		s.Parent=model
		m.shadow=s
	end
	local function place(m,q,s)
		local j,here
		if m.dance then -- the natural way to move (Celebrations.motion)
			local play=m.dance.play
			local p=s and play.at(s) or play.still(3)
			local high
			j,high=m.dance.rig.place(p,s and {play.at(math.max(0,s-.05)),play.at(s+.05)})
			here=m.base*CFrame.new(p.x*.4,high,p.z*.4)
			m.shadow.CFrame=m.base*CFrame.new(p.x*.4,ground+.05,p.z*.4)*CFrame.Angles(0,0,math.pi/2)
		else
			j=joints(q,m.w)
			here=m.base*CFrame.new(0,m.ground-lowest(j,m.L)+q.lift,0)
		end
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
			local here,j=place(m,m.dance and 0 or poseAt(m,t),s+m.phase*m.cycle)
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
