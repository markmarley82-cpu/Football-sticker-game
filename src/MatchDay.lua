-- ReplicatedStorage. All goals and scorers come from MatchEngine.
local MatchDay={}
local V,C,CF=Vector3.new,Color3.fromRGB,CFrame.new
local function rgb(a) return C(a[1],a[2],a[3]) end
local function pose(x,z) return V(x,1.5,z) end
local function at(p,dx,dy,dz) return p+V(dx,dy,dz) end
local function field(x,line,n,i)
	return pose(x*({GK=-46,DEF=-28,MID=-9,FWD=11})[line],(i-(n+1)/2)*48/(n+1))
end
-- KICK OFF spots (Mark, 20 Dec: "your two forward players start in the opposite team's half at kick-offs"):
-- the same shape as field, but the forwards wait just inside their own half, either side of the centre
-- circle. field above stays their shape in open play (up near the other half).
local function kickSpot(x,line,n,i)
	local z=(i-(n+1)/2)*48/(n+1)
	if line=="FWD" then
		if n==1 then z=0 end
		return pose(x*-1.6,z)
	end
	return field(x,line,n,i)
end
-- 3D MATCH MEN: numbers to tune (branch match-view)
-- CARD_MEN: the match men are their sticker-card selves (CardPlayer.geometry: kit, badge, skin, hair, face)
-- instead of plain blocks. true = always, false = never (plain men, cheapest), "auto" = plain on phones
-- (StickerBook passes layout.phone; without it, a screen under 500 points high counts as a phone).
MatchDay.CARD_MEN="auto"
MatchDay.PHONE_VIEW_HZ=30 -- phones: the 3D match view's live play moves the men at most this often (computers: every frame)
-- SMOOTH: how the drawn men follow the play, every frame, in one loop. follow = how fast the drawn man
-- catches up with where the live play puts him (per second; higher = tighter, lower = floatier); turn = how
-- fast he turns to face where he's going; gait = how fast his legs go from standing to running; walk = the
-- speed (studs a second) of a full stride; stride = leg swing per stud covered; maxStep = fastest leg swing
-- (radians a second); snap = a jump bigger than this (studs) is a cut, not a run (new scene, replay);
-- stale = not drawn for this long (seconds) = put straight there; camera = how fast the TV camera eases.
MatchDay.SMOOTH={follow=14,turn=9,gait=7,walk=5,stride=2.4,maxStep=15,snap=7,stale=.3,camera=5}
MatchDay.SPACE=2.4 -- live play: men keep this far apart (studs, centre to centre), so bodies never overlap
MatchDay.LONG_BALL=1.2 -- seconds a keeper's long ball is in the air
-- CELEB_CAM: the goal celebration close-up. height = camera height, fov = zoom, closest = nearest it comes
-- in when every side is blocked, recheck = seconds between checks that nothing has walked in the way,
-- glide = how fast it moves to a new clear spot.
MatchDay.CELEB_CAM={height=7,fov=34,closest=6,recheck=.25,glide=4}
-- Shared with offline trajectory tests.
function MatchDay.shot(e)
	local d=e.side=="home" and 1 or -1
	local flank=e.minute%2==1 and 1 or -1
	local from=pose(d*17,-flank*11)
	local boot=pose(d*35,flank*7)
	local target=V(d*(e.kind=="save" and 47 or 52),e.kind=="goal" and 4.8 or 3,flank*(e.kind=="miss" and 10 or e.kind=="goal" and 4.7 or 3.35))
	return from,boot,target,d
end
-- layout is optional: { x, y, w, h } in pixels inside parent
-- LIVE PITCH (branch live-pitch, src/LivePitch.lua): layout.world = a CFrame (the real ground's pitch centre,
-- turned like the ground) plays the same match on the real pitch in the workspace instead of a ViewportFrame:
-- parent is then a Folder in the workspace, no stadium/fans/weather/banner are built (the real ground has them),
-- the camera is a spare one nobody looks through, and every man and the ball is drawn at world * (his spot).
-- layout.simple = plain men without kit prints or bench (phones); layout.hz = the live play moves the men at
-- most this many times a second (phones). Everything else (the play, the smoothing, shots) is the same code.
function MatchDay.start(parent,result,soundIds,layout)
	layout=layout or {340,120,716,316}
	local world=layout.world or nil
	local simple=world and layout.simple==true
	-- PERFORMANCE (Mark 21 Dec: "phone is getting a bit choppy"): on a phone the 3D match view's live play also
	-- moves the men at most MatchDay.PHONE_VIEW_HZ times a second (a ViewportFrame redraws everything when anything moves)
	local hz=world and tonumber(layout.hz) or (not world and layout.phone==true and MatchDay.PHONE_VIEW_HZ) or nil
	local view=Instance.new(world and "Folder" or "ViewportFrame")
	view.Name=world and "LivePitchMatch" or "MatchDay"
	local cam=Instance.new("Camera")
	cam.FieldOfView=42
	if world then
		view.Parent=parent
	else
	view.Position=UDim2.fromOffset(layout[1],layout[2])
	view.Size=UDim2.fromOffset(layout[3],layout[4])
	local dark=result.weather=="NIGHT"
	view.BackgroundColor3=dark and C(14,23,53) or C(147,199,226)
	view.Ambient=dark and C(108,125,175) or C(174,186,190)
	view.LightColor=dark and C(197,220,255) or C(255,237,210)
	view.LightDirection=V(.25,-1,-.35)
	view.Parent=parent
	cam.Parent=view
	view.CurrentCamera=cam
	end
	local scene={}
	local function part(name,w,h,d,col)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.Material=Enum.Material.SmoothPlastic
		p.Size=V(w,h,d)
		p.Color=col
		if world then p.CanQuery=false p.CanTouch=false p.CastShadow=false end
		p.Parent=view
		return p
	end
	local function sound(name)
		-- MATCH SOUNDS: StickerBook passes soundIds.play (MatchSounds); it plays kick / net / post and
		-- ignores the rest (it does the whistles and crowd itself)
		if type(soundIds.play)=="function" then pcall(soundIds.play,name) return end
		local id=soundIds[name]
		if not id or id=="" then return end
		local o=Instance.new("Sound")
		o.SoundId=id
		o.Volume=.45
		o.Parent=parent
		o:Play()
		game:GetService("Debris"):AddItem(o,15)
	end
	local storage=game:GetService("ReplicatedStorage")
 local builder=not world and require(storage:WaitForChild("GroundPreview"))
 local Data=require(storage:WaitForChild("FootballData"))
 local Badge=require(storage:WaitForChild("BadgeDesigner"))
 local cardOk,CardPlayer=pcall(function() return require(storage:WaitForChild("CardPlayer",5)) end)
 cardOk=cardOk and type(CardPlayer)=="table"
 -- card men (MatchDay.CARD_MEN): on unless switched off, or "auto" on a phone
 local cardMen=MatchDay.CARD_MEN
 if cardMen=="auto" then
  local phone=layout.phone
  if phone==nil then
   local okSize,small=pcall(function()
    local size=workspace.CurrentCamera.ViewportSize
    return math.min(size.X,size.Y)<500
   end)
   phone=okSize and small==true
  end
  cardMen=not phone
 end
 cardMen=cardMen==true and cardOk
 local stadium
 if world then stadium=Instance.new("Model") else
 local s=result.state
 local v=result.stadium or {levels=s.ground,clubName=result.home,kit=result.homeKit,record=s.record,
  ownerName="FCG",rating=result.strength,seats=result.seats,pitch=s.style.pitch}
 local design=v.crest and Badge.decode(v.crest) or result.homeCrest
 -- SurfaceGuis don't draw in a ViewportFrame, so the badge here is finer blocks (24 a side,
 -- no lettering, like the small GUI badges) rather than the world's SurfaceGui badge
 local fine=design and Data.style(design)
 if fine then fine.lettering=1 end
 stadium=builder.build(view,V(),v.levels,{clubName=v.clubName,kit=v.kit,record=v.record,ownerName=v.ownerName,
  rating=v.rating,seats=v.seats,pitch=v.pitch,venue=v.venue,crest=v.crest,viewport=true,lite=layout.phone==true,
  crestRects=fine and Badge.rects(fine,24),crestSamples=24,
  awayClub=not result.challenge and result.away or nil, -- their flags and banner in the away bay
  matchAway=(result.challenge and result.homeKit or result.awayKit).shirt,
  matchAwayTrim=(result.challenge and result.homeKit or result.awayKit).trim})
 end
	local fans,coach,ads={},{},{}
	for _,p in ipairs(stadium:GetChildren()) do
		if p.Name=="Coach" then table.insert(coach,{p,p.CFrame}) end
		if p.Name=="Board" then table.insert(ads,p) end
		if p.Name:sub(1,5)=="Cheer" or p.Name=="AwayFlag" or p.Name=="Scarf" then
			table.insert(fans,{p,p.CFrame,p:GetAttribute("Visitors"),p:GetAttribute("Seat") or p.Position,
				p.Name=="AwayFlag" or p.Name=="Scarf"}) -- seat read once here, not every frame
		end
	end
	local banner=Instance.new("TextLabel")
	banner.Size=UDim2.fromOffset(300,22)
	banner.BackgroundColor3=C(11,25,48)
	banner.BackgroundTransparency=.24
	banner.TextColor3=C(255,230,121)
	banner.Font=Enum.Font.GothamBold
	banner.TextSize=14
	banner.Parent=not world and view or nil
	banner.Text="TEAM WALKOUT"
	local sky={}
	if false then -- Mark: no weather (no rain or snow drawn)
		local rain=result.weather=="RAIN"
		for i=1,90 do
			local p=part("Weather",.12,rain and 1.65 or .2,.15,C(235,249,255))
			p.Transparency=rain and .5 or .1
			sky[i]=p
		end
	end
	local REST={root={0,0,0},arms={{25,0,-7},{-19,0,7}},legs={{0,0,-3},{0,0,3}},
		elbows={-18,-18},knees={0,0},lift=0,t=0}
	local HEAD={Face=true,Eye=true,Glint=true,Brow=true,Sideburn=true,Jaw=true,Mouth=true,Teeth=true,
		Tongue=true,Smile=true,Dimple=true,Crown=true,Nape=true,Temple=true,Lock=true,Bun=true,Fringe=true,Headband=true}
	local LIMB={Sleeve="arm",Cuff="arm",Captain="arm",Arm="fore",Tape="fore",Glove="fore",
		Shorts="hip",Knee="hip",Sock="calf",SockStripe="calf",Boot="calf",Sole="calf",Stud="calf"}
	local function deg(x,y,z) return CFrame.Angles(math.rad(x),math.rad(y),math.rad(z)) end
	-- the joint frames for a pose, in the card's own space (w = shirt width)
	local function joints(q,w)
		local root=deg(q.root[1],q.root[2],q.root[3])
		local body=root*CF(0,.76,0)
		local j={body=body,head=body*CF(0,1.48,.08)*deg(-5,7,0)}
		for k,i in ipairs({-1,1}) do
			local arm=body*CF(i*(w/2+.21),.47,0)*deg(q.arms[k][1],q.arms[k][2],q.arms[k][3])
			local hip=root*CF(i*.392,0,0)*deg(q.legs[k][1],q.legs[k][2],q.legs[k][3])
			j[k]={arm=arm,fore=arm*CF(0,-.61,0)*deg(q.elbows[k],0,0),hip=hip,calf=hip*CF(0,-.84,0)*deg(q.knees[k],0,0)}
		end
		return j
	end
	-- CARD MEN: the sticker-card self (CardPlayer.geometry: kit, badge, skin, hair, face) as five rigid
	-- pieces on CardPlayer's joints (body and head, two arms, two legs), so his run is 5 PivotTos a frame.
	-- The tiniest bits (eye glints, studs, teeth...) are left off: they can't be seen from the TV camera.
	local TINY={Glint=true,Stud=true,Teeth=true,Tongue=true,Dimple=true,Sole=true}
	local function cardMan(a,kit,crest,shirtNumber)
		-- keeperKit too: for a keeper, kit IS his keeper kit (without it CardPlayer put every keeper in its green)
		local entry={key=a.name,player={name=a.name,look=a.look or "",pos="MID"},club={kit=kit,keeperKit=kit}}
		local ok,look=pcall(CardPlayer.resolve,entry,{pose="stand",ball=false,keeper=a.line=="GK",
			side=1,crest=crest,crestSamples=crest and 6 or nil})
		if not ok or type(look)~="table" then return nil end
		local made={}
		local okGeo=pcall(CardPlayer.geometry,look,function(name,cf,size,c,round)
			if TINY[name] then return end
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
			p.Color=Color3.fromRGB(c[1],c[2],c[3])
			table.insert(made,{p,name})
		end)
		if not okGeo or #made==0 then
			for _,r in ipairs(made) do r[1]:Destroy() end
			return nil
		end
		local w=1.62
		for _,r in ipairs(made) do if r[2]=="Jersey" then w=r[1].Size.X end end
		local rest=joints(REST,w)
		local root=Instance.new("Model")
		root.Name="CardMan"
		local function seg(name)
			local m=Instance.new("Model")
			m.Name=name
			m.Parent=root
			return m
		end
		local rig={root=root,w=w,parts={},body=seg("Body"),arms={seg("Arm"),seg("Arm")},legs={seg("Leg"),seg("Leg")}}
		local limb=0
		for _,r in ipairs(made) do
			if r[2]=="Sleeve" then limb=math.min(2,limb+1) end
			local group=HEAD[r[2]] and "head" or (limb>0 and LIMB[r[2]]) or "body"
			r[1].Parent=(group=="arm" or group=="fore") and rig.arms[limb] or (group=="hip" or group=="calf") and rig.legs[limb] or rig.body
			table.insert(rig.parts,r[1])
			if r[2]=="Jersey" then rig.jersey=r[1] end
		end
		-- his number on the back of the shirt (the card faces +Z, so the back is -Z and reads mirrored)
		if shirtNumber and Data.shirtNumberRects then
			local c=kit.shirt
			local ink=c[1]*.299+c[2]*.587+c[3]*.114>140 and C(16,25,40) or C(250,250,243)
			for _,r in ipairs(Data.shirtNumberRects(shirtNumber)) do
				local p=Instance.new("Part")
				p.Name="Shirt Number"
				p.Anchored=true
				p.CanCollide=false
				p.CastShadow=false
				p.Material=Enum.Material.SmoothPlastic
				p.Size=V(r[3],r[4],.018)
				p.CFrame=rest.body*CF(-r[1],r[2]+.05,-.452)
				p.Color=ink
				p.Parent=rig.body
				table.insert(rig.parts,p)
			end
		end
		-- each piece turns about its own joint
		rig.body.WorldPivot=rest.body
		for k=1,2 do
			rig.arms[k].WorldPivot=rest[k].arm
			rig.legs[k].WorldPivot=rest[k].hip
		end
		root.Parent=view
		return rig
	end
	local function tagKit(a)
		if not a.kit or not a.body then return end
		a.body:SetAttribute("KitSide",a.side)
		a.body:SetAttribute("KitRole",a.line)
		if a.shirtNumber then a.body:SetAttribute("ShirtNumber",a.shirtNumber) end
	end
	local actors={}
	local function actor(name,shirt,shorts,look,start,base,side,line,kit,crest,shirtNumber)
		local a={name=name,p=start,base=base,kick=base,side=side,line=line,limbs={},look=look,kit=kit,crest=crest,shirtNumber=shirtNumber}
		-- the ref stays a plain block man (21 Dec): a card-man ref has no arm parts, so his yellow/red card and whistle arm never showed
		if cardMen and kit and line~="BENCH" and line~="REF" then a.card=cardMan(a,kit,crest,shirtNumber) end
		if a.card then
			a.body=a.card.jersey
			tagKit(a)
			table.insert(actors,a)
			return a
		end
		local skin=C(247,185,126)
		if look:find("dark skin") then skin=C(108,60,41) elseif look:find("brown skin") then skin=C(164,94,48) end
		local hair=look:find("blond") and C(243,197,92) or look:find("ginger") and C(176,66,27) or C(39,27,28)
		a.body=part(name,1.76,1.78,1.04,shirt)
		a.head=part("Head",1.32,1.3,1.3,skin)
		a.short=part("Shorts",1.73,.65,1.05,shorts)
		if not look:find("shaved") then a.hair=part("Hair",1.43,look:find("curly") and .72 or .43,1.38,hair) end
		for _,d in ipairs({-1,1}) do
			a.limbs[d]={part("Sleeve",.55,1.65,.74,kit and rgb(kit.sleeves or kit.shirt) or shirt),part("Sock",.65,1.34,.8,kit and rgb(kit.socks or kit.shirt) or shirt),part("Boot",.68,.45,1.12,C(26,29,43))}
		end
  if kit and not simple then
   a.decals={}
   tagKit(a)
   local function decal(name,x,y,w,h,angle,col,z)
    -- each piece a hair further out than the last, so two overlapping pieces never sit in the same plane (that flickers)
    table.insert(a.decals,{part(name,w,h,.018,col),CF(x,y,(z or -.535)-#a.decals*.004)*CFrame.Angles(0,0,math.rad(angle or 0))})
   end
   local trim=rgb(kit.trim)
   -- Match bodies show the -Z face; card previews show +Z. Keep the new
   -- asymmetrical prints visually aligned with the designer without changing legacy kits.
   local hand = (kit.pattern=="halves" or kit.pattern=="double sash" or kit.pattern=="quarters" or kit.pattern=="lightning" or kit.pattern=="staircase" or kit.pattern=="ladder" or kit.pattern=="corner checks" or kit.pattern=="sail" or kit.pattern=="zigzag hem" or kit.pattern=="checker spine" or kit.pattern=="wide sash" or kit.pattern=="diagonal ladder" or kit.pattern=="chequer band" or kit.pattern=="split band" or kit.pattern=="high pocket" or kit.pattern=="offset third" or kit.pattern=="side fade" or kit.pattern=="stepped sash" or kit.pattern=="split chevron" or kit.pattern=="match sash" or kit.pattern=="offset cross" or kit.pattern=="bar stacks" or kit.pattern=="split bib" or kit.pattern=="racing blocks" or kit.pattern=="arrow ribbons" or kit.pattern=="denim vent" or kit.pattern=="corner sweep" or kit.pattern=="stepped hoop") and -1 or 1
   for _,p in ipairs(kit.panels or Data.kitPanels(kit.pattern)) do
    decal("Kit Pattern",hand*p[1]*1.76,p[2]*1.78,p[3]*1.76,p[4]*1.78,hand*p[5],trim,-.534)
   end
   if kit.collar==2 then decal("Kit Collar",0,.76,.45,.10,0,trim,-.55)
   elseif kit.collar==3 then decal("Kit Collar",0,.76,.56,.17,0,trim,-.55)
   elseif kit.collar==1 then
    for _,d in ipairs({-1,1}) do decal("Kit Collar",d*.15,.735,.39,.095,-d*32,trim,-.55) end
   end
   if crest then for _,p in ipairs(crest) do
    decal("Kit Crest",-.42+(.5-(p[1]+p[3])/12)*.40,.37+(.5-(p[2]+p[4])/12)*.40,
     (p[3]-p[1])/6*.4,(p[4]-p[2])/6*.4,0,Badge.colour(p[5]),-.55)
   end end
   if shirtNumber then
    local c=kit.shirt
    local ink=c[1]*.299+c[2]*.587+c[3]*.114>140 and C(16,25,40) or C(250,250,243)
    for _,r in ipairs(Data.shirtNumberRects(shirtNumber)) do
     decal("Shirt Number",r[1],r[2]+.05,r[3],r[4],0,ink,.535)
    end
   end
   if kit.sponsor then
    decal("Kit Sponsor",0,-.12,.82,.23,0,rgb(kit.shorts),-.55)
    for _,r in ipairs(kit.sponsorMark or {}) do
     decal("Kit Sponsor Logo",-r[1],r[2]-.12,r[3],r[4],0,C(255,255,248),-.57)
    end
   end
  end
		-- body, shorts, head, hair and kit prints never move against each other: one Model, one PivotTo a frame
		local rig=Instance.new("Model")
		rig.Name="MatchMan"
		local function hold(p,cf) p.CFrame=cf p.Parent=rig end
		hold(a.body,CF(0,2.8,0))
		hold(a.short,CF(0,1.72,0))
		hold(a.head,CF(0,4.3,0))
		if a.hair then hold(a.hair,CF(0,4.93,0)) end
		for _,d in ipairs(a.decals or {}) do hold(d[1],CF(0,2.8,0)*d[2]) end
		rig.WorldPivot=CF()
		rig.Parent=view
		a.rig=rig
		table.insert(actors,a)
		return a
	end
 local function team(xi,dir,kit,keeperKit,style)
  local totals,counts={},{}
  local crest=style and Badge.rects(style,6)
  local defaultKeeper={shirt={255,123,34},trim={26,34,54},shorts={26,34,54},pattern="plain"}
  for _,p in ipairs(xi) do totals[p.line]=(totals[p.line] or 0)+1 end
  for i,p in ipairs(xi) do
   counts[p.line]=(counts[p.line] or 0)+1
   local selected=p.line=="GK" and (keeperKit or defaultKeeper) or kit
   actor(p.name,rgb(selected.shirt),rgb(selected.shorts),p.look or "",pose(-dir*2,34+(i-1)*2.5),
    field(dir,p.line,totals[p.line],counts[p.line]),dir,p.line,selected,crest,p.shirtNumber)
   actors[#actors].kick=kickSpot(dir,p.line,totals[p.line],counts[p.line])
  end
 end
 team(result.homeXI,1,result.homeKit,result.homeKeeperKit,result.homeCrest)
 team(result.awayXI,-1,result.awayKit,result.awayKeeperKit,result.awayCrest)
	-- THE REF (Mark, 21 Dec: "the ref is just plain blocks... just use a random player face"): a card man like the
	-- players (face, hair, skin), in charcoal with white trim, his look borrowed from one of today's players at random
	local refLook=""
	do
		local looks={}
		for _,list in ipairs({result.homeXI or {},result.awayXI or {}}) do
			for _,p in ipairs(list) do if type(p.look)=="string" and p.look~="" then table.insert(looks,p.look) end end
		end
		refLook=#looks>0 and looks[math.random(#looks)] or "dark brown hair, tan skin, short"
	end
	local REF_KIT={shirt={38,40,46},sleeves={38,40,46},trim={240,240,240},shorts={16,17,22},socks={16,17,22},pattern="plain"}
	local ref=actor("Referee",C(38,40,46),C(16,17,22),refLook,pose(0,31),pose(-3,-9),0,"REF",REF_KIT) -- charcoal (GPT's ref look), so a yellow card shows
	for _,d in ipairs(simple and {} or {-1,1}) do
		for i=0,3 do
			local spot=pose(d*(16+i*3),i==0 and 32 or 33.6)
			local kit=d==1 and result.homeKit or result.awayKit
   local crest=d==1 and result.homeCrest or result.awayCrest
   if i==0 then actor("Manager",C(36,38,55),C(32,38,60),"",spot,spot,d,"BENCH")
   else actor("Sub",rgb(kit.shirt),rgb(kit.shorts),"",spot,spot,d,"BENCH",kit,crest and Badge.rects(crest,6)) end
		end
	end
	local ball=part("MatchBall",1.42,1.42,1.42,C(255,251,219))
	ball.Shape=Enum.PartType.Ball
	if world then
		-- the ball's spot is kept on the pitch (as everywhere below); the part itself is put at world * spot
		local real,here=ball,CF()
		ball=setmetatable({},{__index=function(_,k) if k=="CFrame" then return here end return real[k] end,
			__newindex=function(_,k,x) if k=="CFrame" then here=x real.CFrame=world*x else real[k]=x end end})
	end
	-- busy > 0 while a scripted moment (walk-out, a shot, your save) is being acted out;
	-- the live TV play below waits for it to finish
	local busy=0
	local pos=pose(0,0) -- where the ball is
	local SM=MatchDay.SMOOTH
	local function turnTo(from,to,u)
		local d=(to-from+math.pi)%(2*math.pi)-math.pi
		return from+d*u
	end
	-- a card man's pieces on CardPlayer's joints: legs and arms swing with his stride, arms up to celebrate,
	-- the kicking leg (match man's d = 1 side = the card's first leg) follows swing
	local function poseCard(a,cf,stride,celebrate,swing)
		local c=a.card
		local arms,legs={},{}
		local s=math.deg(stride)
		for k=1,2 do
			local ra,rl=REST.arms[k],REST.legs[k]
			local sk=k==1 and s or -s
			legs[k]={rl[1]+sk*.8,rl[2],rl[3]}
			arms[k]=celebrate and {0,0,(k==1 and -1 or 1)*150} or {ra[1]-sk*.7,ra[2],ra[3]}
		end
		if swing then legs[1][1]=-math.deg(swing) end
		local j=joints({root=REST.root,arms=arms,legs=legs,elbows=REST.elbows,knees=REST.knees},c.w)
		local here=cf*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)
		c.body:PivotTo(here*j.body)
		for k=1,2 do
			c.arms[k]:PivotTo(here*j[k].arm)
			c.legs[k]:PivotTo(here*j[k].hip)
		end
	end
	-- Draw a man heading for p. SMOOTHING (MatchDay.SMOOTH): in live play the drawn man (a.shown) eases
	-- towards p every frame, so a change of plan (a new chaser, a new attack) never makes him jump; in a
	-- scripted moment (busy) he is drawn exactly at p, which is already a smooth path. Either way he turns
	-- smoothly, and his legs swing by the distance he covers (none standing still, full at a run), not by
	-- the clock, so nobody flickers between running and standing. t == 0, a long gap or a big jump = a cut:
	-- drawn there at once.
	local function move(a,p,t,celebrate,swing,dive,face)
		local now=os.clock()
		local dt=a.drawnAt and now-a.drawnAt or math.huge
		local shown=a.shown
		local snap=t==0 or not shown or dt>SM.stale or (p-shown).Magnitude>SM.snap
		local drawn=p
		if not snap and busy==0 then
			drawn=shown:Lerp(p,1-math.exp(-SM.follow*dt))
		end
		a.drawnAt=now
		local step=snap and 0 or (drawn-shown).Magnitude
		local speed=(not snap and dt>1e-4) and step/dt or 0
		local gait=a.gait or 0
		if not snap then gait+=(math.clamp(speed/SM.walk,0,1)-gait)*(1-math.exp(-SM.gait*dt)) end
		a.gait=gait
		a.phase=(a.phase or 0)+(snap and 0 or math.min(step*SM.stride,SM.maxStep*dt))
		local stride=math.sin(a.phase)*.68*gait
		-- which way he faces: told (face), where he's going, or (standing about) the ball
		local want,rate=face,face and SM.turn*1.6 or SM.turn
		if not want then
			local v=snap and p-a.p or drawn-shown
			v=V(v.X,0,v.Z) -- a jump or a dive isn't a way to face
			if v.Magnitude>(snap and .008 or .8*dt) then
				want=math.atan2(-v.X,-v.Z)
			elseif not snap and a.line~="BENCH" then
				local b=V(pos.X-drawn.X,0,pos.Z-drawn.Z)
				if b.Magnitude>2 then want,rate=math.atan2(-b.X,-b.Z),SM.turn*.4 end
			end
		end
		if want then
			if snap or not a.yaw then a.yaw=want else a.yaw=turnTo(a.yaw,want,1-math.exp(-rate*dt)) end
		end
		local cf=CF(drawn)*CFrame.Angles(0,a.yaw or math.pi,0)
		if dive then
			-- Roll around the hips so the boots leave the turf and the hands lead.
			cf=cf*CF(0,1.62,0)*CFrame.Angles(0,0,dive)*CF(0,-1.62,0)
		end
		a.shown,a.cf,a.p=drawn,cf,p
		if world then cf=world*cf end -- LIVE PITCH: drawn on the real pitch
		-- the sticker-card version of him (your shot / your save) stands where he is, facing the same way
		if a.star then a.star:PivotTo(cf*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)) end
		if a.card then poseCard(a,cf,stride,celebrate,swing) return end
		if a.rig and a.rig.PivotTo then
			a.rig:PivotTo(cf)
		else
			a.body.CFrame=cf*CF(0,2.8,0)
			for _,decal in ipairs(a.decals or {}) do decal[1].CFrame=a.body.CFrame*decal[2] end
			a.short.CFrame=cf*CF(0,1.72,0)
			a.head.CFrame=cf*CF(0,4.3,0)
			if a.hair then a.hair.CFrame=cf*CF(0,4.93,0) end
		end
		for d,l in pairs(a.limbs) do
			l[1].CFrame=cf*CF(d*1.12,3.48,0)*CFrame.Angles(-d*stride,0,celebrate and d*2.65 or dive and d*math.abs(dive)*2.02 or 0)*CF(0,-.68,0)
			local leg=cf*CF(.44*d,1.61,0)*CFrame.Angles(swing and d==1 and swing or stride*d,0,0)
			l[2].CFrame=leg*CF(0,-.61,0)
			l[3].CFrame=leg*CF(0,-1.36,-.15)
		end
	end
	local function frame(seconds,draw)
		busy+=1
		local now=os.clock()
		repeat
			local f=math.min(1,(os.clock()-now)/seconds)
			draw(f,os.clock())
			if f>=1 then break end
			game:GetService("RunService").RenderStepped:Wait()
		until not view.Parent
		busy-=1
	end
	local fansAt
	local function atmosphere(t,side)
		for i,p in ipairs(ads) do p.Color=Color3.fromHSV((t*.12+i/6)%1,.83,.93) end
		for i,p in ipairs(sky) do
			p.CFrame=CF((i*23+t*4)%108-54,36-(i*17+t*(result.weather=="RAIN" and 45 or 8))%34,i*19%65-32)
		end
		-- phones: the fans move at most 15 times a second (each move makes the view redraw)
		if layout.phone==true and fansAt and t-fansAt<1/15 and t>=fansAt then return end
		fansAt=t
		local visitorScored=side==(result.challenge and 1 or -1)
		for _,f in ipairs(fans) do
			local happy=side and ((f[3]==true)==visitorScored)
			local wave=math.max(0,math.sin(t*9+f[4].X))*(happy and 1.6 or side and 0 or .32)
			local cf=f[2]+V(0,wave,0)
			if f[5] then
				cf=cf*CFrame.Angles(0,math.sin(t*7)*.32,math.cos(t*6)*.15)
			end
			f[1].CFrame=cf
		end
	end
	local TV_HEIGHT,TV_BACK,TV_FOV=22,40,40
	local camClock=0
	-- ease = glide there (SMOOTH.camera) instead of cutting; the first call after a while still cuts
	local function camera(p,close,ease)
		local want
		if close then
			local x=p.X*.78
			want=CFrame.lookAt(V(x,21,34),V(x,1,p.Z*.54))
		else
			-- the same TV angle as live play, so nothing jumps to a high wide shot
			want=CFrame.lookAt(V(p.X*.72,TV_HEIGHT,TV_BACK),V(p.X*.8,0,p.Z*.4))
		end
		local now=os.clock()
		local dt=now-camClock
		camClock=now
		if ease and dt<.3 then cam.CFrame=cam.CFrame:Lerp(want,1-math.exp(-SM.camera*dt)) else cam.CFrame=want end
	end

	-- LIVE TV PLAY: between the big moments the players never freeze. Every frame they
	-- ease towards where the play is, the nearest man chases the ball, the ball is
	-- knocked about near where the attack is heading, and a TV camera high up on the
	-- touchline glides after it.
	local live={on=false,target=pose(0,0),side=nil,ballGoal=pose(0,0),next=0}
	local liveConn
	liveConn=game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not view.Parent then liveConn:Disconnect() return end
		-- live.held: the match screen is waiting for you (a quick choice, your shot or save): everyone stands still
		if busy>0 or not live.on or live.held or (not world and not view.Visible) then return end
		-- (21 Dec) WATCH ON PITCH hides the window, not the view: the world copy plays, so this one rests
		if not world then local sg=view:FindFirstAncestorOfClass("ScreenGui") if sg and not sg.Enabled then return end end
		if live.setUntil and os.clock()<live.setUntil then return end -- a corner / free kick is set up: hold it
		if hz then -- LIVE PITCH on a phone: fewer updates a second
			live.acc=(live.acc or 0)+dt
			if live.acc<1/hz then return end
			dt,live.acc=live.acc,0
		end
		dt=math.min(dt,.1)
		local t=os.clock()
		-- the man the commentary is talking about (scene.onBall) has the ball and carries it forward
		local f=live.focus
		if f and (t>live.focusUntil or f.line=="BENCH") then live.focus,live.against,f=nil,nil,nil end
		-- THE KEEPER'S LONG BALL (Mark, 21 Dec: "the keeper runs out of the box with the ball instead of a long ball"):
		-- a keeper on the ball holds it in his box a moment, then kicks it long to a team-mate up the pitch
		if f and f.line=="GK" and live.gkKickAt and t>=live.gkKickAt then
			live.gkKickAt=nil
			local r=live.gkReceiver
			if r and r.line~="BENCH" then
				live.focus,live.against,f=r,nil,r
				live.focusUntil=math.max(live.focusUntil,t+2)
				live.lobFrom=t
				live.target=pose(math.clamp(r.p.X+r.side*8,-40,40),r.p.Z)
				sound("kick")
			end
		end
		if f then
			live.ballGoal=at(f.p,f.side*1.4,0,-.6)
			live.next=t+.5
		end
		-- the ball: a new short pass or dribble every second or so, around the attack
		if t>=live.next then
			live.next=t+.7+math.random()*.9
			live.ballGoal=at(live.target,(math.random()-.5)*16,0,(math.random()-.5)*20)
			live.ballGoal=pose(math.clamp(live.ballGoal.X,-44,44),math.clamp(live.ballGoal.Z,-26,26))
		end
		local lift=0
		if live.lobFrom then
			local u=(t-live.lobFrom)/MatchDay.LONG_BALL
			if u>=1 then live.lobFrom=nil else lift=math.sin(u*math.pi)*9 end
		end
		pos=pos:Lerp(live.ballGoal,1-math.exp((live.lobFrom and -2.8 or f and -7 or -3.6)*dt))
		ball.CFrame=CF(at(pos,0,.7+lift,0))*CFrame.Angles(t*5,0,t*3)
		-- the chaser: whoever on the side with the ball is nearest to it (never the referee: he never touches it)
		local chaser,best=f,f and 0 or nil
		if not f then for _,a in ipairs(actors) do
			if a.line~="BENCH" and a.line~="GK" and a.line~="REF" and (not live.side or a.side==live.side) then
				local d=(a.p-pos).Magnitude
				if not best or d<best then chaser,best=a,d end
			end
		end end
		for i,a in ipairs(actors) do
			if a.line~="BENCH" then
				local goal
				if a==f and a.line=="GK" then
					-- a keeper with the ball stays in his box (the long ball is coming)
					goal=pose(a.base.X+a.side*2,a.p.Z*.6)
				elseif a==f then
					-- on the ball: carry it towards their goal
					goal=pose(math.clamp(a.p.X+a.side*9,-40,40),a.p.Z*.85)
				elseif a==live.against and f then
					-- the man named against him closes him down
					goal=at(f.p,f.side*3,0,0)
				elseif a==chaser then
					goal=at(pos,-a.side*1.4,0,.6)
				elseif a.line=="GK" then
					goal=pose(a.base.X,pos.Z*.18)
				elseif a.line=="REF" then
					-- the referee follows play from about 9 studs across from the ball, never on it
					goal=pose(math.clamp(pos.X*.8-4,-40,40),math.clamp(pos.Z+(pos.Z>0 and -9 or 9),-26,26))
				else
					-- hold the shape, shift with the ball, and never stand still
					goal=at(a.base,pos.X*.43+math.sin(t*.8+i)*1.6,0,pos.Z*.23+math.cos(t*.7+i*1.7)*1.6)
				end
				-- quicker men (Mark, 20 Dec: "it's the movement" that's slow): was 1.1 / 2.6 / 3.2 / 1.4
				local speed=a==f and 1.7 or a==live.against and 4 or a==chaser and 5 or 2.6
				local nextP=a.p:Lerp(goal,1-math.exp(-speed*dt))
				-- KEEP APART (Mark, 20 Dec: "player tearing"): quicker men ran into each other and two bodies drew
				-- through one another. Nobody steps inside another man's space (SPACE studs, centre to centre).
				for _,b in ipairs(actors) do
					if b~=a and b.line~="BENCH" and b.p then
						local d=V(nextP.X-b.p.X,0,nextP.Z-b.p.Z)
						local m=d.Magnitude
						if m<MatchDay.SPACE then
							local away=m>.05 and d/m or V(a.side or 1,0,(i%2==0) and 1 or -1).Unit
							nextP=V(b.p.X,nextP.Y,b.p.Z)+away*MatchDay.SPACE
						end
					end
				end
				move(a,nextP,t)
			end
		end
		-- the TV camera: up on the touchline, gliding after the ball
		local want=CFrame.lookAt(V(pos.X*.72,TV_HEIGHT,TV_BACK),V(pos.X*.8,0,pos.Z*.4))
		cam.FieldOfView=cam.FieldOfView+(TV_FOV-cam.FieldOfView)*(1-math.exp(-2*dt))
		cam.CFrame=cam.CFrame:Lerp(want,1-math.exp(-2.4*dt))
		camClock=t
		atmosphere(t)
	end)
	function scene.enter()
		for _,a in ipairs(actors) do move(a,a.p,0) end
		ball.CFrame=CF(0,2.2,0)
		sound("announcement")
		frame(1.6,function(f,t)
			local x=48*(1-f)^2
			for _,c in ipairs(coach) do c[1].CFrame=c[2]+V(x,0,0) end
			cam.CFrame=CFrame.lookAt(V(17+x*.4,17,105),V(35+x*.65,6,73))
		end)
		sound("chant")
		local starts={}
		for i,a in ipairs(actors) do starts[i]=a.p end
		frame(2.3,function(f,t)
			for i,a in ipairs(actors) do move(a,starts[i]:Lerp(a.kick or a.base,f),t) end
			camera(pose(0,22*(1-f)))
			ball.CFrame=CF(0,2.2,0)
			atmosphere(t)
		end)
		sound("whistle")
		banner.Text="LIVE"
	end
	-- a minute of the match: point the live play at where this attack is going, and let it run
	function scene.minute(minute,side,duration)
		local dir=side=="home" and 1 or -1
		live.target=side and pose(dir*(12+minute%16),math.sin(minute)*14) or pose(pos.X*.89,math.cos(minute*.43)*12)
		live.side=side=="home" and 1 or side=="away" and -1 or nil
		live.on=true
		local untilT=os.clock()+duration
		while os.clock()<untilT and view.Parent do
			game:GetService("RunService").RenderStepped:Wait()
		end
	end
	-- the match screen is waiting for you (quick choice, your shot, your save): true = the live play
	-- stands still (men, ball, camera) until hold(false); scripted moments still play
	function scene.hold(on)
		live.held=on==true or nil
	end
	local saved
	-- the last man shown shooting, so his celebration finds him even if his name isn't on a 3D man
	local lastShooter
	-- someone to act it out when the name isn't on a 3D man: his side's outfield man nearest the ball
	local function standIn(d)
		local best,bd
		for _,a in ipairs(actors) do
			if a.side==d and a.line~="BENCH" and a.line~="GK" then
				local dist=((a.shown or a.p)-pos).Magnitude
				if not bd or dist<bd then best,bd=a,dist end
			end
		end
		return best
	end
	-- the commentary says who has the ball (e.g. "X knocks it about, but Y wins it back"): the 3D play follows it.
	-- side "home"/"away"; against = the man taking him on; seconds = how long he keeps it
	function scene.onBall(name,side,against,seconds,force)
		if live.setUntil and os.clock()<live.setUntil then
			if not force then return end
			live.setUntil=nil
		end
		local d=side=="home" and 1 or -1
		local man,opp
		for _,a in ipairs(actors) do
			if a.line~="BENCH" and a.line~="REF" then
				if a.side==d and a.name==name then man=a end
				if a.side==-d and against and a.name==against then opp=a end
			end
		end
		man=man or standIn(d)
		if not man then return end
		live.gkKickAt,live.gkReceiver=nil,nil
		if man.line=="GK" then
			-- the keeper: a moment with it, then a long ball to one of his three furthest-forward team-mates
			local ahead={}
			for _,a in ipairs(actors) do
				if a.side==d and a.line~="BENCH" and a.line~="GK" and a.line~="REF" then table.insert(ahead,a) end
			end
			table.sort(ahead,function(x,y) return x.p.X*d>y.p.X*d end)
			live.gkReceiver=ahead[math.random(math.min(3,#ahead))]
			live.gkKickAt=os.clock()+.8
			opp=nil
		end
		live.focus,live.against,live.side=man,opp,d
		live.focusUntil=os.clock()+math.clamp(seconds or 2.5,.8,5)
		live.target=pose(math.clamp(man.p.X+d*8,-40,40),man.p.Z)
		live.on=true
	end
	-- CORNERS AND FREE KICKS (Mark, 20 Dec: "corners don't show up"): the ball on the corner spot / free kick spot,
	-- the taker over it, attackers and markers in the box (a wall for a free kick), keeper on his line, a camera on it.
	-- Stays set (live play holds) until the shot, the next named man (force) or about 9 s.
	local function faceTo(from,to) local dv=to-from return math.atan2(-dv.X,-dv.Z) end
	function scene.setPiece(kind,side,who)
		local d=side=="home" and 1 or -1
		local gx=50
		for _,p in ipairs(stadium:GetDescendants()) do
			if p:IsA("BasePart") and p.Name=="Crossbar" and p.Position.X>0 then gx=p.Position.X break end
		end
		local taker
		for _,a in ipairs(actors) do if a.side==d and a.name==who and a.line~="BENCH" and a.line~="REF" then taker=a end end
		taker=taker or standIn(d)
		if not taker then return end
		live.focus,live.against=nil,nil
		local goalC=V(d*gx,1.5,0)
		local ballP,camFrom,camAt,fov
		local att,def={},{}
		for _,a in ipairs(actors) do
			if a~=taker and a.line~="BENCH" and a.line~="REF" and a.line~="GK" then
				table.insert(a.side==d and att or def,a)
			end
		end
		local n=0
		local function rest(a)
			n+=1
			local p=pose(d*(6+(n%4)*5),-16+(n%6)*6.5)
			move(a,p,0,false,nil,nil,faceTo(p,goalC))
		end
		if kind=="corner" then
			local cz=(math.random()<.5 and -1 or 1)*31.2
			ballP=V(d*(gx-.8),1.5,cz)
			local box={}
			for k=1,math.min(5,#att) do
				local p=pose(d*(gx-5-(k%3)*3.2),-8+(k-1)*4+(math.random()-.5)*1.5)
				box[k]=p
				move(att[k],p,0,false,nil,nil,faceTo(p,ballP))
			end
			for k=1,#att do if k>5 then rest(att[k]) end end
			for k=1,#def do
				local p
				if box[k] then p=box[k]+V(d*1.1,0,(box[k].Z>0 and -1 or 1)*.9)
				elseif k<=#box+2 then p=pose(d*(gx-1.6),(k%2==0 and 1 or -1)*4.6)
				end
				if p then move(def[k],p,0,false,nil,nil,faceTo(p,ballP)) else rest(def[k]) end
			end
			move(taker,at(ballP,d*.6,0,cz>0 and 1.6 or -1.6),0,false,nil,nil,faceTo(ballP,goalC))
			camFrom=V(d*(gx-30),19,-cz*.85) camAt=V(d*(gx-7),1,cz*.3) fov=42
		else
			ballP=V(d*(gx-22),1.5,(math.random()-.5)*16)
			local toGoal=(goalC-ballP).Unit
			local side=Vector3.new(-toGoal.Z,0,toGoal.X)
			for k=1,#def do
				if k<=4 then
					local p=ballP+toGoal*7+side*((k-2.5)*1.7)
					move(def[k],p,0,false,nil,nil,faceTo(p,ballP))
				elseif k<=7 then
					local p=pose(d*(gx-9),-6+(k-5)*6)
					move(def[k],p,0,false,nil,nil,faceTo(p,ballP))
				else rest(def[k]) end
			end
			for k=1,#att do
				if k<=4 then
					local p=pose(d*(gx-10-(k%2)*3),-9+(k-1)*6)
					move(att[k],p,0,false,nil,nil,faceTo(p,goalC))
				else rest(att[k]) end
			end
			move(taker,ballP-toGoal*1.8,0,false,nil,nil,faceTo(ballP,goalC))
			camFrom=ballP-toGoal*17+V(0,8,0) camAt=goalC+V(0,2,0) fov=36
		end
		for _,a in ipairs(actors) do
			if a.line=="GK" and a.side==-d then
				local p=pose(d*(gx-1.4),ballP.Z>0 and 1.2 or -1.2)
				move(a,p,0,false,nil,nil,faceTo(p,ballP))
			elseif a.line=="GK" and a.side==d then
				local p=pose(-d*(gx-6),0) move(a,p,0,false,nil,nil,faceTo(p,goalC))
			elseif a.line=="REF" then
				local p=pose(d*(gx-20),-ballP.Z*.4) move(a,p,0,false,nil,nil,faceTo(p,ballP))
			end
		end
		pos=ballP
		ball.CFrame=CF(ballP+V(0,.7,0))
		cam.FieldOfView=fov
		cam.CFrame=CFrame.lookAt(camFrom,camAt)
		live.setUntil=os.clock()+9
		live.on=true
		live.set={kind=kind,d=d,gx=gx,ballP=ballP,goalC=goalC,taker=taker}
	end
	-- YOUR CALL PLAYED OUT (Mark, 21 Dec: "after you select the selection does not play out on the pitch"): the set
	-- piece's delivery. NEAR / FAR = lofted to that post, CROSS = into the middle of the box, SHORT = a short pass to a
	-- team-mate. The man named on the call line runs onto it, then live play carries on from him. SHOOT is YOUR SHOT.
	function scene.deliver(call,side,who,fast)
		local s=live.set
		local d=side=="home" and 1 or -1
		if not s or s.d~=d or not (live.setUntil and os.clock()<live.setUntil) then return end
		local gx,ballP=s.gx,s.ballP
		local near=ballP.Z>=0 and 1 or -1
		local target
		if call=="NEAR" then target=pose(d*(gx-4.5),near*3.2)
		elseif call=="FAR" then target=pose(d*(gx-5.5),-near*4.5)
		elseif call=="CROSS" then target=pose(d*(gx-8),(math.random()-.5)*6)
		elseif call=="SHORT" then
			target=s.kind=="corner" and pose(d*(gx-7),ballP.Z*.72) or pose(ballP.X-d*3,math.clamp(ballP.Z+(ballP.Z>0 and -7 or 7),-26,26))
		else return end
		local man,best
		for _,a in ipairs(actors) do
			if a.side==d and a.line~="BENCH" and a.line~="REF" and a.line~="GK" and a~=s.taker then
				if who and a.name==who then man=a best=-1 end
				local dd=(a.p-target).Magnitude
				if best~=-1 and (not best or dd<best) then man,best=a,dd end
			end
		end
		local lob=call~="SHORT"
		local secs=(fast and .7 or 1.15)*(lob and 1 or .7)
		local from=ballP
		local manFrom=man and man.p
		sound("kick")
		live.setUntil=os.clock()+secs+2 -- live play keeps out of the way while it flies
		frame(secs,function(f,t)
			local u=f*f*(3-2*f)
			pos=from:Lerp(target,u)
			ball.CFrame=CF(at(pos,0,.7+(lob and math.sin(u*math.pi)*7 or 0),0))*CFrame.Angles(t*6,0,t*3)
			if s.taker then move(s.taker,s.taker.p,t,false,f<.25 and 1.08*math.sin(f/.25*math.pi) or nil) end
			if man then move(man,manFrom:Lerp(target-V(d*.8,0,0),math.min(1,f*1.2)),t) end
		end)
		live.set=nil
		live.setUntil=nil
		if man then
			live.focus,live.against,live.side=man,nil,d
			live.focusUntil=os.clock()+2
		end
	end
	function scene.shot(e,fast,replay)
		live.setUntil=nil
		local pass,boot,finish,d=MatchDay.shot(e)
		local scorer,passer,keeper
		for _,a in ipairs(actors) do
			if a.side==d and a.name==e.shooter and a.line~="BENCH" then scorer=a end
			if a.side==d and a.name==e.passer and a.line~="BENCH" then passer=a end
			if a.side==-d and a.line=="GK" then keeper=a end
		end
		if not scorer then scorer=standIn(d) end
		if passer==scorer then passer=nil end
		if not scorer or not keeper then return end
		lastShooter={name=e.shooter,a=scorer,side=d}
		banner.Text=(replay and "REPLAY    " or "")..e.minute.."'   "..tostring(e.shooter or "")
		local start,initial=pos,{}
		for i,a in ipairs(actors) do initial[i]=a.shown or a.p end
		if replay and saved and saved.event==e then
			start,initial=saved.pos,saved.actors
			for i,a in ipairs(actors) do a.p=initial[i] end
		elseif e.kind=="goal" then saved={pos=start,actors=initial,event=e} end
		local kick=at(boot,-d*1.3,0,-d*.44)
		local flank=finish.Z>0 and 1 or -1
		local function strike(f,contact)
			local u=(f-contact)/.12
			if math.abs(u)>1 then return nil end
			return u<-.25 and -.58*math.sin((u+1)*math.pi/.75) or 1.08*math.sin((u+.25)*math.pi/1.25)
		end
		local struck=false
		frame(fast and .34 or replay and 1.65 or 1.16,function(f,t)
			if not struck and f>=.62 then struck=true sound("kick") end
			local shot=math.max(0,(f-.62)/.38)
			local run=math.min(1,f/.62)
			if f<.32 then pos=start:Lerp(pass,f/.32)
			elseif f<.62 then pos=pass:Lerp(boot,(f-.32)/.3)
			else pos=at(boot,0,.7,0):Lerp(finish,shot) end
			for i,a in ipairs(actors) do
				local target=initial[i]
				local swing,dive,face
				if a==scorer then
					target=initial[i]:Lerp(kick,math.min(1,run*1.12))
					swing=strike(f,.62)
					if run>.85 then face=-d*math.pi/2 end
				elseif a==passer then
					target=initial[i]:Lerp(at(pass,-d,0,-d*.44),math.min(1,f/.29))
					swing=strike(f,.32)
					if f>.27 then face=-d*math.pi/2 end
				elseif a==keeper then
					face=d*math.pi/2
					local leap=math.max(0,(shot-.12)/.88)
					local reach=math.sin(leap*math.pi/2)
					dive=d*flank*reach*1.39
					local ready=initial[i]:Lerp(pose(d*47,0),run)
					target=at(ready,0,.58*math.sin(leap*math.pi)-.48*leap,flank*reach*(e.kind=="save" and 1.3 or .72))
				elseif a.line=="REF" then
					-- the referee keeps out of the move: off to the far side of it, never near the pass or the shot
					target=initial[i]:Lerp(pose(d*14,flank*16),f)
				elseif a.line~="BENCH" and a.line~="GK" then target=initial[i]:Lerp(at(a.base,19*d,0,boot.Z*.36),f) end
				move(a,target,t,false,swing,dive,face)
			end
			ball.CFrame=CF(at(pos,0,shot>0 and math.sin(shot*math.pi)*2 or .7,0))
			camera(pos,replay,not replay)
			atmosphere(t)
		end)
		local landing=keeper.p
		local function recover(f,t)
			move(keeper,landing:Lerp(pose(d*47,0),f),t,false,nil,d*flank*(1-f)*1.39,d*math.pi/2)
		end
		if (e.kind=="save" or e.kind=="miss") and string.find(e.text or "","post") then sound("post") end
		if e.kind=="save" then
			-- Mark's play test 21 Dec: "when the keeper saves, make him catch the ball": it goes into his arms in
			-- the first quarter and stays there, held to his chest, while he gets up (a moment longer, so it reads)
			frame(fast and .2 or .8,function(f,t)
				recover(math.min(1,f*1.25),t)
				local hands=at(keeper.p,-d*.75,1.9,0)
				pos=f<.25 and finish:Lerp(hands,f/.25) or hands
				ball.CFrame=CF(pos)
				atmosphere(t,-d)
			end)
		elseif e.kind=="miss" then
			frame(fast and .1 or .3,recover)
		elseif e.kind=="goal" then
			sound("net")
			if not replay then sound("cheer") end
			frame(fast and .18 or .82,function(f,t)
				recover(f,t)
				local spin=e.minute%3==0 and f*math.pi*2 or 0
				local runOut=e.minute%3==1 and 6*f or 0
				move(scorer,at(kick,0,math.abs(math.sin(f*math.pi*2))*1.8,runOut),t,true,nil,nil,math.pi+spin)
				camera(kick,true,true)
				atmosphere(t,d)
			end)
		end
		banner.Text="LIVE"
	end
	-- YOUR SHOT: the shooter lines up in front of the goal you attack (home attacks +X)
	-- and the keeper waits on his line. Returns where the six spots in the goal are on
	-- the screen: spots[col][row] = Vector2 from 0 to 1 across and down the view.
	local shotSet,saveSet,backTo
	local SPOT_Z={-3.9,0,3.9} -- left, middle, right as the shooter sees it
	local SPOT_Y={2.8,5.9} -- low, high
	local function goalX()
		for _,p in ipairs(stadium:GetDescendants()) do
			if p:IsA("BasePart") and p.Name=="Crossbar" and p.Position.X>0 then return p.Position.X end
		end
		return 50.9
	end
	-- hide or show a player (the keeper, while you see through his eyes)
	local function showActor(a,on)
		if a.card then
			for _,p in ipairs(a.card.parts) do p.Transparency=on and 0 or 1 end
			return
		end
		local parts={a.body,a.head,a.short,a.hair}
		for _,l in pairs(a.limbs) do for _,p in ipairs(l) do table.insert(parts,p) end end
		for _,d in ipairs(a.decals or {}) do table.insert(parts,d[1]) end
		for _,p in ipairs(parts) do p.Transparency=on and 0 or 1 end
	end
	-- Your shot and your save: swap the plain match man for his sticker-card self (face,
	-- hair, beard, kit) in a pose: stand, run, kick or save. side 1/-1 = which way he leans.
	-- keep (optional): a list that gets {part, name, cf} for every part, for posing him later.
	-- as (optional) = { name, look }: dress him as someone else (a stand-in for a scorer with no 3D man)
	local function dress(a,poseName,side,keep,as)
		if not cardOk or not a then return end
		if a.star and a.starPose==poseName and a.starSide==side then return end
		if a.star then a.star:Destroy() end
		local kit=a.kit or {shirt={210,210,210},trim={40,40,40},shorts={40,40,40}}
		local who=as and as.name or a.name
		local entry={key=tostring(who),player={name=tostring(who),look=as and as.look or a.look or "",pos="MID"},club={kit=kit,keeperKit=kit}} -- keeper: his own keeper kit, not CardPlayer's green (Mark 21 Dec: "keepers kits are inconsistent")
		local ok,look=pcall(CardPlayer.resolve,entry,{pose=poseName,ball=false,keeper=a.line=="GK",
			side=side or 1,crest=a.crest,crestSamples=a.crest and 6 or nil})
		if not ok then return end
		local model=Instance.new("Model")
		model.Name="Star"
		CardPlayer.geometry(look,function(name,cf,size,c,round)
			local p=Instance.new("Part")
			p.Name=name
			p.Anchored=true
			p.CanCollide=false
			p.Material=Enum.Material.SmoothPlastic
			if round then p.Shape=Enum.PartType.Ball end
			p.Size=size
			p.CFrame=cf
			p.Color=Color3.fromRGB(c[1],c[2],c[3])
			p.Parent=model
			if keep then table.insert(keep,{p,name,cf}) end
		end)
		model.WorldPivot=CFrame.new()
		model.Parent=view
		a.star,a.starPose,a.starSide=model,poseName,side
		showActor(a,false)
		if a.cf then model:PivotTo((world and world*a.cf or a.cf)*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)) end
	end
	local function undress(a,show)
		if not a or not a.star then return end
		a.star:Destroy()
		a.star=nil
		if show~=false then showActor(a,true) end
	end
	local dressed={}
	local function undressAll()
		for _,a in ipairs(dressed) do undress(a) end
		dressed={}
	end
	local function star(a,poseName,side)
		if not a.star then table.insert(dressed,a) end
		dress(a,poseName,side)
	end
	function scene.lineUp(shooterName,penalty,freekick)
		live.on=false -- your shot has the camera now
		live.setUntil=nil
		local gx=goalX()
		local shooter,keeper
		for _,a in ipairs(actors) do
			if a.side==1 and a.name==shooterName then shooter=a end
			if a.side==-1 and a.line=="GK" then keeper=a end
		end
		if not shooter then
			for _,a in ipairs(actors) do if a.side==1 and a.line=="FWD" then shooter=a break end end
		end
		if not shooter or not keeper then return nil end
		-- a penalty is on the spot; THROUGH ON GOAL (Mark, 20 Dec: "always looks like a penalty") is a run in from
		-- an angle with defenders chasing a stride or two behind and the keeper off his line
		local zOff=penalty and 0 or (math.random()<.5 and -1 or 1)*(2.5+math.random()*3.5)
		local spot=V(gx-(penalty and 15 or 13.5+math.random()*2.5),1.5,zOff)
		local n=0
		local wall
		-- the camera looks from V(gx-34,8,4.2) at the goal (below): keep a clear lane along that line, so nobody
		-- stands between the camera and the goal (21 Dec phone test: a defender filled the view and hid the targets)
		-- the camera leans the ball's way, so the ball and your striker stay in the picture (it was fixed at z 4.2)
		local camZ=penalty and 4.2 or zOff*.55+1
		-- side: -1 = always step left (your striker), 1 = always right (their chasers, so they never land on him)
		local function clear(p,side)
			if freekick or p.X<gx-34 or p.X>gx-2 then return p end
			local lineZ=camZ+(p.X-(gx-34))*((-.4-camZ)/34)
			local gap=4.5
			if math.abs(p.Z-lineZ)>=gap then return p end
			if side==nil then side=p.Z>=lineZ and 1 or -1 end
			return V(p.X,p.Y,lineZ+side*gap)
		end
		if freekick then
			-- FREE KICK: 22 studs out (the setPiece spot), a wall of four 7 studs off the ball between it and the
			-- goal, attackers lurking on the edge of the box, everyone else back; the keeper on his line
			zOff=(math.random()-.5)*10
			spot=V(gx-22,1.5,zOff)
			local toGoal=(V(gx,1.5,0)-spot).Unit
			local across=Vector3.new(-toGoal.Z,0,toGoal.X)
			local inWall,lurk=0,0
			wall={}
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" and a.line~="REF" then
					n+=1
					if a.side==-1 and a.line~="GK" and inWall<4 then
						inWall+=1
						local p=spot+toGoal*7+across*((inWall-2.5)*1.7)
						table.insert(wall,p)
						move(a,p,0,false,nil,nil,math.pi/2) -- facing the ball
					elseif a.side==1 and a.line~="GK" and lurk<3 then
						lurk+=1
						move(a,pose(gx-10-(lurk%2)*2.5,(lurk-2)*7),0,false,nil,nil,-math.pi/2)
					else
						local zSide=n%2==0 and 1 or -1
						move(a,pose(gx-36-(n%5)*4,zSide*(6+(n%4)*5)),0,false,nil,nil,-a.side*math.pi/2)
					end
				elseif a.line=="REF" then
					move(a,pose(gx-26,zOff>0 and -12 or 12),0,false,nil,nil,-math.pi/2)
				end
			end
		elseif penalty then
			-- everyone else out of the way, round the edge of the box
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" then
					n+=1
					local zSide=n%2==0 and 1 or -1
					move(a,pose(gx-30+(n%5)*4,zSide*(15+(n%4)*2.5)),0,false,nil,nil,-a.side*math.pi/2)
				end
			end
		else
			local chasers,mates=0,0
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" then
					n+=1
					if a.side==-1 and a.line=="DEF" and chasers<2 then
						chasers+=1
						move(a,clear(at(spot,chasers==1 and -2.2 or -5,0,chasers==1 and 3.8 or 6.4),1),0,false,nil,nil,-math.pi/2) -- the far side of the ball from your striker (he's on the left), so they don't stand in front of him
					elseif a.side==1 and a.line~="GK" and mates<2 then
						mates+=1
						move(a,clear(at(spot,-10-mates*4,0,mates==1 and -8 or 9)),0,false,nil,nil,-math.pi/2)
					else
						local zSide=n%2==0 and 1 or -1
						move(a,clear(pose(gx-36-(n%5)*4,zSide*(4+(n%4)*5))),0,false,nil,nil,-math.pi/2)
					end
				end
			end
		end
		-- the shooter stands off to the left so he doesn't hide the goal
		move(shooter,clear(at(spot,-2.6,0,-2.2),-1),0,false,nil,nil,-math.pi/2)
		local keeperX=gx-((penalty or freekick) and 1 or 3.2)
		move(keeper,pose(keeperX,zOff*.25),0,false,nil,nil,math.pi/2)
		ball.CFrame=CF(spot+V(0,.7,0))
		if freekick then
			-- behind the ball and a bit up, so the goal shows over the wall
			cam.FieldOfView=30
			cam.CFrame=CFrame.lookAt(spot+V(-14,7.5,-zOff*.15),V(gx,3.6,0))
		else
			-- low behind the ball and zoomed in, so the goal fills the view
			cam.FieldOfView=21
			cam.CFrame=CFrame.lookAt(V(gx-34,8,camZ),V(gx,3.3,-.4))
		end
		banner.Visible=false
		star(shooter,"stand")
		star(keeper,"stand")
		shotSet={gx=gx,shooter=shooter,keeper=keeper,spot=spot,swaying=true,name=shooterName,freekick=freekick,wall=wall}
		-- the keeper bounces on his line while you choose
		task.spawn(function()
			local t0=os.clock()
			while shotSet and shotSet.swaying and view.Parent do
				local t=os.clock()-t0
				move(keeper,pose(keeperX,zOff*.25+math.sin(t*2.6)*1.1),t,false,nil,nil,math.pi/2)
				atmosphere(os.clock())
				game:GetService("RunService").RenderStepped:Wait()
			end
		end)
		-- where each spot lands on the screen
		local size=view.AbsoluteSize
		local aspect=size.Y>0 and size.X/size.Y or 16/9
		local tanY=math.tan(math.rad(cam.FieldOfView)/2)
		local function screen(w)
			local p=cam.CFrame:PointToObjectSpace(w)
			return Vector2.new(.5+(p.X/-p.Z)/(2*tanY*aspect),.5-(p.Y/-p.Z)/(2*tanY))
		end
		local spots={}
		for col=1,3 do
			spots[col]={}
			for row=1,2 do spots[col][row]=screen(V(gx,SPOT_Y[row],SPOT_Z[col])) end
		end
		return {spots=spots,topLeft=screen(V(gx,7.4,-6)),bottomRight=screen(V(gx,1.4,6))}
	end
	-- Stop waiting for a shot that won't come (skipped, or the match ended)
	function scene.endShot()
		if shotSet then shotSet.swaying=false end
		if saveSet then
			saveSet.swaying=false
			showActor(saveSet.keeper,true)
		end
		shotSet,saveSet=nil,nil
		undressAll()
		cam.FieldOfView=42
		banner.Visible=true
	end
	-- Act out the shot the server judged: shot = { col, row, keeperCol, outcome } where
	-- outcome is "goal", "save", "miss" (over the bar) or "post"
	function scene.kick(shot)
		local set=shotSet
		if not set then return end
		set.swaying=false
		shotSet=nil
		local gx,shooter,keeper,spot=set.gx,set.shooter,set.keeper,set.spot
		lastShooter={name=set.name,a=shooter,side=1}
		local col,row,kc=shot.col or 2,shot.row or 1,shot.keeperCol or 2
		local target=V(gx+.6,SPOT_Y[row],SPOT_Z[col])
		if shot.outcome=="miss" then target=V(gx+5,9.6,SPOT_Z[col]*1.2)
		elseif shot.outcome=="post" then
			target=col==2 and V(gx,7.3,SPOT_Z[col]) or V(gx,SPOT_Y[row],col==1 and -5.8 or 5.8)
		elseif shot.outcome=="save" then target=V(gx-1.2,SPOT_Y[row],SPOT_Z[col]*.9)
		elseif shot.outcome=="wall" then
			-- charged down: into the middle of the wall at head height
			local wc=spot+(V(gx,1.5,0)-spot).Unit*6.6
			target=V(wc.X,3.6,wc.Z)
		end
		-- a free kick goes up over the wall and bends back down (a shot from close in barely rises)
		local lift=set.freekick and shot.outcome~="wall" and 5.5 or set.freekick and 1.5 or 1.2
		local bend=set.freekick and shot.outcome~="wall" and (spot.Z>0 and -2.2 or 2.2) or 0
		local keeperFrom=keeper.p
		local diveZ=SPOT_Z[kc]*.8
		local diveSign=diveZ>0 and 1 or diveZ<0 and -1 or 0
		local runFrom=shooter.p
		local kickAt=at(spot,-1.3,0,-.5)
		local function strike(f,contact)
			local u=(f-contact)/.12
			if math.abs(u)>1 then return nil end
			return u<-.25 and -.58*math.sin((u+1)*math.pi/.75) or 1.08*math.sin((u+.25)*math.pi/1.25)
		end
		local ballFrom=spot+V(0,.7,0)
		local struck=false
		frame(1.05,function(f,t)
			if not struck and f>=.45 then struck=true sound("kick") end
			local run=math.min(1,f/.45)
			star(shooter,f<.4 and "run" or "kick")
			move(shooter,runFrom:Lerp(kickAt,run),t,false,strike(f,.45),nil,-math.pi/2)
			local fly=math.max(0,(f-.45)/.55)
			-- the ball rises then dips into its spot
			local b=ballFrom:Lerp(target,fly)+V(0,math.sin(fly*math.pi)*lift,math.sin(fly*math.pi)*bend)
			ball.CFrame=CF(b)
			-- the keeper guesses: he goes as the ball is struck
			local leap=math.max(0,(f-.42)/.5)
			if leap>0 and diveSign~=0 then star(keeper,"save",-diveSign) end
			local reach=math.sin(math.min(1,leap)*math.pi/2)
			local up=row==2 and kc==col and 1.4 or .5
			move(keeper,keeperFrom:Lerp(pose(gx-1.2,diveZ),reach)+V(0,math.sin(math.min(1,leap)*math.pi)*up,0),t,false,nil,
				diveSign~=0 and diveSign*reach*1.39 or nil,math.pi/2)
			atmosphere(t)
		end)
		local landing,last=keeper.p,ball.Position
		if shot.outcome=="post" then sound("post") end
		if shot.outcome=="save" then
			-- he holds on to it (Mark 21 Dec: "make him catch the ball"), then gets up with it at his chest
			local up=pose(gx-1.2,landing.Z)
			frame(.75,function(f,t)
				local g=math.min(1,f*1.6)
				if g>.6 then star(keeper,"stand") end
				move(keeper,landing:Lerp(up,g),t,false,nil,diveSign~=0 and diveSign*1.39*(1-g) or nil,math.pi/2)
				local hands=keeper.p+V(-.75,1.9,0)
				ball.CFrame=CF(f<.2 and last:Lerp(hands,f/.2) or hands)
				atmosphere(t,-1)
			end)
			landing=keeper.p
		elseif shot.outcome=="post" or shot.outcome=="wall" then
			-- and away it bounces (off the wall: back towards the taker)
			local away=shot.outcome=="wall" and spot+V(-6,.7,(math.random()-.5)*10) or V(gx-9,1.5+.7,last.Z+(last.Z>=0 and 7 or -7))
			frame(.55,function(f,t)
				ball.CFrame=CF(last:Lerp(away,f)+V(0,math.sin(f*math.pi)*2.2,0))
				atmosphere(t,-1)
			end)
		elseif shot.outcome=="goal" then
			sound("net")
			sound("cheer")
			frame(.25,function(f,t)
				ball.CFrame=CF(last:Lerp(V(gx+2.6,last.Y*.6,last.Z),f))
			end)
			frame(1.1,function(f,t)
				move(shooter,at(kickAt,0,math.abs(math.sin(f*math.pi*2))*1.8,0),t,true,nil,nil,math.pi)
				atmosphere(t,1)
			end)
		else
			frame(.5,function(f,t) ball.CFrame=CF(last:Lerp(last+V(6,-3,0),f)) atmosphere(t) end)
		end
		move(keeper,landing,0,false,nil,nil,math.pi/2)
		backTo=pose(gx*.3,0)
	end
	-- YOUR SAVE: you're the keeper, seeing their shooter through your own eyes (home
	-- defends -X). tell = 1..3: the side he's eyeing, as you see it. The dive is then
	-- shown from a TV camera at the side.
	function scene.lineUpSave(shooterName,tell)
		live.on=false -- your save has the camera now
		local gx=goalX()
		local shooter,keeper
		for _,a in ipairs(actors) do
			if a.side==-1 and a.name==shooterName then shooter=a end
			if a.side==1 and a.line=="GK" then keeper=a end
		end
		if not shooter then
			for _,a in ipairs(actors) do if a.side==-1 and a.line=="FWD" then shooter=a break end end
		end
		if not shooter or not keeper then return nil end
		local spot=V(-gx+15,1.5,0)
		local n=0
		for _,a in ipairs(actors) do
			if a~=shooter and a~=keeper and a.line~="BENCH" then
				n+=1
				local zSide=n%2==0 and 1 or -1
				move(a,pose(-gx+28+(n%5)*4,zSide*(15+(n%4)*2.5)),0,false,nil,nil,-a.side*math.pi/2)
			end
		end
		-- he stands off to one side and looks where he's going to put it
		local start=at(spot,3,0,1.6)
		move(shooter,start,0,false,nil,nil,math.pi/2+(SPOT_Z[tell or 2]>0 and .35 or SPOT_Z[tell or 2]<0 and -.35 or 0))
		move(keeper,pose(-gx+1,0),0,false,nil,nil,-math.pi/2)
		ball.CFrame=CF(spot+V(0,.7,0))
		showActor(keeper,false) -- you are him
		star(shooter,"stand")
		cam.FieldOfView=50
		cam.CFrame=CFrame.lookAt(V(-gx+.8,5.3,0),V(-gx+16,2.8,0))
		banner.Visible=false
		saveSet={gx=gx,shooter=shooter,keeper=keeper,spot=spot,start=start,swaying=true}
		task.spawn(function()
			local t0=os.clock()
			while saveSet and saveSet.swaying and view.Parent do
				local t=os.clock()-t0
				move(keeper,pose(-gx+1,math.sin(t*2.6)*.9),t,false,nil,nil,-math.pi/2)
				atmosphere(os.clock())
				game:GetService("RunService").RenderStepped:Wait()
			end
		end)
		return {firstPerson=true}
	end
	-- His run up to the ball, stopping just before he strikes it
	function scene.runUp(seconds)
		local set=saveSet
		if not set then return end
		local kickAt=at(set.spot,1.3,0,.5)
		star(set.shooter,"run")
		frame(seconds,function(f,t)
			move(set.shooter,set.start:Lerp(kickAt,f),t,false,f>.8 and -.5*(f-.8)/.2 or nil,nil,math.pi/2)
			atmosphere(t)
		end)
		set.kickAt=kickAt
	end
	-- Act out the save the server judged: shot = { col (where the ball goes), row,
	-- keeperCol (where you dived), timing, outcome = goal / save / miss / post }
	function scene.save(shot)
		local set=saveSet
		if not set then return end
		set.swaying=false
		saveSet=nil
		local gx,shooter,keeper,spot=set.gx,set.shooter,set.keeper,set.spot
		local kickAt=set.kickAt or at(spot,1.3,0,.5)
		local col,row,kc=shot.col or 2,shot.row or 1,shot.keeperCol or 2
		local z=SPOT_Z[col]
		local target=V(-gx-.6,SPOT_Y[row],z)
		if shot.outcome=="save" then target=V(-gx+1.2,SPOT_Y[row],z*.85)
		elseif shot.outcome=="post" then target=V(-gx,SPOT_Y[row],z>=0 and 5.8 or -5.8)
		elseif shot.outcome=="miss" then target=V(-gx-4,SPOT_Y[row]*.8,z>=0 and 9 or -9) end
		-- now watch it from the TV camera, out by the side of the box
		star(keeper,"stand")
		star(shooter,"kick")
		cam.FieldOfView=36
		cam.CFrame=CFrame.lookAt(V(-gx+19,10,22),V(-gx+4,3,0))
		local keeperFrom=keeper.p
		local diveZ=SPOT_Z[kc]*.8
		local diveSign=diveZ>0 and -1 or diveZ<0 and 1 or 0 -- he faces +X, so the roll is the other way
		local late=shot.timing=="late" and .18 or 0
		local ballFrom=spot+V(0,.7,0)
		local struck=false
		frame(.75,function(f,t)
			if not struck and f>=.2 then struck=true sound("kick") end
			local swing=f<.25 and 1.08*math.sin(f/.25*math.pi) or nil
			move(shooter,kickAt,t,false,swing,nil,math.pi/2)
			local fly=math.max(0,(f-.2)/.8)
			ball.CFrame=CF(ballFrom:Lerp(target,fly)+V(0,math.sin(fly*math.pi)*.8,0))
			local leap=math.max(0,(f-.15-late)/.6)
			if leap>0 and diveSign~=0 then star(keeper,"save",-diveSign) end
			local reach=math.sin(math.min(1,leap)*math.pi/2)
			local up=(shot.keeperRow or (kc==col and row) or 1)==2 and 1.4 or .5
			move(keeper,keeperFrom:Lerp(pose(-gx+1.2,diveZ),reach)+V(0,math.sin(math.min(1,leap)*math.pi)*up,0),t,false,nil,
				diveSign~=0 and diveSign*reach*1.39 or nil,-math.pi/2)
			atmosphere(t)
		end)
		local landing,last=keeper.p,ball.Position
		if shot.outcome=="post" then sound("post") end
		if shot.outcome=="save" then
			-- caught! held to his chest while he gets up (Mark 21 Dec)
			local up=pose(-gx+1.2,landing.Z)
			frame(.75,function(f,t)
				local g=math.min(1,f*1.6)
				if g>.6 then star(keeper,"stand") end
				move(keeper,landing:Lerp(up,g),t,false,nil,diveSign~=0 and diveSign*1.39*(1-g) or nil,-math.pi/2)
				local hands=keeper.p+V(.75,1.9,0)
				ball.CFrame=CF(f<.2 and last:Lerp(hands,f/.2) or hands)
				atmosphere(t,1)
			end)
			landing=keeper.p
		elseif shot.outcome=="post" then
			local away=V(-gx+9,2.2,last.Z+(last.Z>=0 and 7 or -7))
			frame(.6,function(f,t)
				ball.CFrame=CF(last:Lerp(away,f)+V(0,math.sin(f*math.pi)*2.2,0))
				atmosphere(t,1)
			end)
		elseif shot.outcome=="goal" then
			sound("net")
			sound("cheer")
			frame(.25,function(f,t) ball.CFrame=CF(last:Lerp(V(-gx-2.6,last.Y*.6,last.Z),f)) end)
			frame(1,function(f,t)
				move(shooter,at(kickAt,0,math.abs(math.sin(f*math.pi*2))*1.8,0),t,true,nil,nil,0)
				atmosphere(t,-1)
			end)
		else
			frame(.5,function(f,t) ball.CFrame=CF(last:Lerp(last+V(-6,-1,0),f)) atmosphere(t) end)
		end
		move(keeper,landing,0,false,nil,nil,-math.pi/2)
		backTo=pose(-gx*.3,0)
	end
	-- After your shot or save has been shown: back to the match camera
	function scene.backToMatch()
		undressAll()
		if not backTo then return end
		pos=backTo
		backTo=nil
		ball.CFrame=CF(at(pos,0,.7,0))
		live.ballGoal=pos
		cam.FieldOfView=TV_FOV
		banner.Visible=true
		camera(pos)
		banner.Text="LIVE"
	end
	-- GOAL CELEBRATIONS: after a goal the scorer, as his sticker-card self (his own kit,
	-- badge, face), does one of GPT's moves from Celebrations.MOVES. Each move has four key
	-- poses; the angles go on the same joints CardPlayer uses, so REST below must match
	-- CardPlayer's "stand" pose (side 1) exactly.
	local Celebrations
	-- (REST, HEAD, LIMB, deg and joints are up by the card men: MatchDay's 3D men use them too)
	-- lowest point of boots, knees, hands, head and body, so we can keep him on the turf
	local function lowest(j,L)
		local y=math.huge
		local function pt(cf,x,py,z) y=math.min(y,(cf*V(x,py,z)).Y) end
		for k=1,2 do
			pt(j[k].calf,0,-L-.37,-.4)
			pt(j[k].calf,0,-L-.37,.72)
			pt(j[k].calf,0,0,0)
			pt(j[k].fore,0,-1.2,0)
		end
		pt(j.head,0,.83,0)
		pt(j.head,0,-.7,0)
		pt(j.body,0,-.8,0)
		pt(j.body,0,.8,0)
		return y
	end
	-- tidy one key pose from the data, filling anything missing from REST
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
		local function mix(p,q)
			local out={}
			for i=1,#p do out[i]=p[i]+(q[i]-p[i])*u end
			return out
		end
		return {root=mix(a.root,b.root),arms={mix(a.arms[1],b.arms[1]),mix(a.arms[2],b.arms[2])},
			legs={mix(a.legs[1],b.legs[1]),mix(a.legs[2],b.legs[2])},elbows=mix(a.elbows,b.elbows),
			knees=mix(a.knees,b.knees),lift=a.lift+(b.lift-a.lift)*u}
	end
	local function smooth(u) return u*u*(3-2*u) end
	-- CELEBRATION CAMERA (like PackShow.view): the ViewportFrame has no raycasts, so the line from the camera
	-- to the scorer is checked by hand against the stadium's solid parts (see-through and tiny ones don't
	-- count; listed once) and the other men (as they're drawn).
	local CC=MatchDay.CELEB_CAM
	local solids
	local function solidList()
		if solids then return solids end
		solids={}
		for _,p in ipairs(stadium:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency<.5 and math.max(p.Size.X,p.Size.Y,p.Size.Z)>=.8 then
				table.insert(solids,p)
			end
		end
		return solids
	end
	-- where along from -> to (0..1) the segment enters part p; nil = it doesn't, or from is inside p
	local function boxHit(p,from,to)
		local cf,size=p.CFrame,p.Size
		local a,b=cf:PointToObjectSpace(from),cf:PointToObjectSpace(to)
		local hx,hy,hz=size.X/2,size.Y/2,size.Z/2
		if math.abs(a.X)<=hx and math.abs(a.Y)<=hy and math.abs(a.Z)<=hz then return nil end
		local t0,t1=0,1
		for _,ax in ipairs({{a.X,b.X,hx},{a.Y,b.Y,hy},{a.Z,b.Z,hz}}) do
			local s,dd,h=ax[1],ax[2]-ax[1],ax[3]
			if math.abs(dd)<1e-6 then
				if s<-h or s>h then return nil end
			else
				local u1,u2=(-h-s)/dd,(h-s)/dd
				if u1>u2 then u1,u2=u2,u1 end
				if u1>t0 then t0=u1 end
				if u2<t1 then t1=u2 end
				if t0>t1 then return nil end
			end
		end
		return t0
	end
	-- distance from point c to the segment from -> to, and how far along it (0..1) the nearest point is
	local function segDist(c,from,to)
		local dv=to-from
		local l2=dv:Dot(dv)
		local u=l2>0 and math.clamp((c-from):Dot(dv)/l2,0,1) or 0
		return (from+dv*u-c).Magnitude,u
	end
	-- how much of the way (0..1) from the scorer to the camera is clear
	local function clearTo(from,to,near,skip)
		local best=1
		for _,p in ipairs(near) do
			if p.Parent and segDist(p.Position,from,to)<=p.Size.Magnitude/2 then
				local u=boxHit(p,from,to)
				if u and u<best then best=u end
			end
		end
		for _,a in ipairs(actors) do
			if a~=skip and a.shown then
				for _,h in ipairs({1,2.8,4.4}) do
					local dist,u=segDist(a.shown+V(0,h,0),from,to)
					if dist<.9 and u<best then best=u end
				end
			end
		end
		return best
	end
	-- the camera spot: the touchline-side close-up if it can see him, else the first clear side (35, 70,
	-- 110 degrees either way, then the far side), else in closer on the side with the most room.
	-- Returns the spot, the flat way from him to it, and the parts near enough to matter.
	local function celebCam(spot,d,skip,near)
		local pref=V(spot.X-d*6,CC.height,math.min(spot.Z+15,32))
		local flat=V(pref.X-spot.X,0,pref.Z-spot.Z)
		local dist=math.max(flat.Magnitude,CC.closest+1)
		local dir=flat.Magnitude>.01 and flat.Unit or V(0,0,1)
		local chest,head=spot+V(0,2.9,0),spot+V(0,4.6,0)
		if not near then
			near={}
			local reach=dist+4
			for _,p in ipairs(solidList()) do
				if (p.Position-spot).Magnitude-p.Size.Magnitude/2<reach then table.insert(near,p) end
			end
		end
		local bestU,bestSpot,bestDir=-1,nil,dir
		for _,angle in ipairs({0,35,-35,70,-70,110,-110,180}) do
			local r=math.rad(angle)
			local dv=V(dir.X*math.cos(r)-dir.Z*math.sin(r),0,dir.X*math.sin(r)+dir.Z*math.cos(r))
			local there=V(spot.X,CC.height,spot.Z)+dv*dist
			local u=math.min(clearTo(chest,there,near,skip),clearTo(head,there,near,skip))
			if u>=.999 then return there,dv,near end
			if u>bestU then bestU,bestSpot,bestDir=u,there,dv end
		end
		-- boxed in: come in closer (not nearer than CC.closest), stopping 1.5 studs short of what's in the way
		local want=(bestSpot-chest).Magnitude
		local u=math.max(CC.closest/want,bestU-1.5/want)
		return chest+(bestSpot-chest)*math.min(1,u),bestDir,near
	end
	-- e = the goal event (side, shooter or who), key = which move, fast = about a second,
	-- seconds = at most this long (StickerBook's MATCH_PACE), else about 2-2.5 s
	function scene.celebrate(e,key,fast,seconds)
		if not view.Parent or type(e)~="table" or not cardOk then return end
		if Celebrations==nil then
			local mod=storage:FindFirstChild("Celebrations")
			local ok,got=pcall(function() return mod and require(mod) end)
			Celebrations=ok and type(got)=="table" and got or false
		end
		if not Celebrations then return end
		local mv
		for _,m in ipairs(Celebrations.MOVES or {}) do if m.key==key then mv=m end end
		if not mv and Celebrations.FINALE and Celebrations.FINALE.key==key then mv=Celebrations.FINALE end
		if not mv or type(mv.poses)~="table" or #mv.poses==0 then return end
		local d=(e.side=="home" or e.side==1) and 1 or -1
		local name=e.shooter or e.who
		local scorer
		for _,a in ipairs(actors) do
			if a.side==d and a.name==name and a.line~="BENCH" then scorer=a end
		end
		-- not on a 3D man (a sub the view didn't hear about): whoever was just shown scoring, else a stand-in,
		-- dressed with the scorer's name
		if not scorer and lastShooter and lastShooter.side==d and (lastShooter.name==name or not name) then scorer=lastShooter.a end
		if not scorer then scorer=standIn(d) end
		if not scorer then return end
		local as=(name and scorer.name~=name) and {name=name,look=type(e.look)=="string" and e.look or ""} or nil
		-- where he is, and a close TV camera on him from a side where nothing is in the way
		local spot=pose(scorer.p.X,scorer.p.Z)
		local camPos,toCam,near=celebCam(spot,d,scorer)
		local camGoal=camPos
		local yaw=math.atan2(-toCam.X,-toCam.Z)
		move(scorer,spot,0,false,nil,nil,yaw)
		-- dress him and sort his parts onto CardPlayer's joints
		local parts={}
		undress(scorer,false)
		dress(scorer,"stand",1,parts,as)
		if not scorer.star or #parts==0 then
			undress(scorer)
			showActor(scorer,true)
			return
		end
		local w,L=1.62,1.04
		for _,r in ipairs(parts) do
			if r[2]=="Jersey" then w=r[1].Size.X end
			if r[2]=="Sock" then L=r[1].Size.Y end
		end
		local rest=joints(REST,w)
		local limb=0
		for _,r in ipairs(parts) do
			if r[2]=="Sleeve" then limb=math.min(2,limb+1) end
			local group=HEAD[r[2]] and "head" or (limb>0 and LIMB[r[2]]) or "body"
			r.limb=(group=="head" or group=="body") and 0 or limb
			r.group=group
			local from=r.limb==0 and rest[group] or rest[r.limb][group]
			r.rel=from:Inverse()*r[3]
		end
		local ground=lowest(rest,L)
		-- the timeline: ease from standing into pose 1, through the rest, then hold
		local lastT=math.max(.3,tidy(mv.poses[#mv.poses]).t)
		local slow=fast and .6/lastT or 1.6
		if not fast and tonumber(seconds) then slow=math.min(slow,math.max(.5,(seconds-.7)/lastT)) end
		-- THE GRAND FINALE: its t are real seconds on one 3.8 s clock, played as drawn (FAST: twice as quick,
		-- sparks too); the match screen's usual cap doesn't shorten it
		if mv.finale then slow=fast and .5 or 1 end
		local into=fast and .12 or .3
		local keys,times={tidy(REST)},{0}
		for _,p in ipairs(mv.poses) do
			local q=tidy(p)
			table.insert(keys,q)
			table.insert(times,math.max(times[#times]+.05,into+q.t*slow))
		end
		local total=times[#times]+(fast and .25 or .4)
		local function poseAt(s)
			for k=2,#keys do
				if s<times[k] then
					return blend(keys[k-1],keys[k],smooth((s-times[k-1])/(times[k]-times[k-1])))
				end
			end
			return keys[#keys]
		end
		-- a few team-mates jog over to him
		local mates={}
		for _,a in ipairs(actors) do
			if a~=scorer and a.side==d and a.line~="BENCH" and a.line~="GK" then table.insert(mates,a) end
		end
		table.sort(mates,function(x,y) return (x.p-spot).Magnitude<(y.p-spot).Magnitude end)
		local right=V(toCam.Z,0,-toCam.X)
		local spots={spot-toCam*2.6+right*3.2,spot-toCam*2.6-right*3.2,spot-toCam*4.2}
		local runs={}
		for i=1,math.min(3,#mates) do runs[i]={mates[i],mates[i].shown or mates[i].p,spots[i]} end
		local base=CF(spot)*CFrame.Angles(0,yaw,0)*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)
		if world then base=world*base end
		local camFrom,fovFrom=cam.CFrame,cam.FieldOfView
		local checked,lastS=0,0
		banner.Text=tostring(mv.name or "")
		-- THE GRAND FINALE's sparks (GPT's effect cues, as glowing parts: particles don't show in this view):
		-- a cyan and pink ring out from his boots as he lands (1.34 s), then a gold burst behind him with the
		-- fist punch (1.62 s); all gone before play carries on
		local fx={}
		if mv.finale then
			local function spark(name,w,h,d,col)
				local p=part(name,w,h,d,col)
				p.Material=Enum.Material.Neon
				p.Transparency=1
				p.CastShadow=false
				table.insert(fx,p)
				return p
			end
			fx.rings={spark("FinaleRing",.25,1,1,C(80,240,230)),spark("FinaleRing",.25,1,1,C(255,110,200))}
			for _,r in ipairs(fx.rings) do r.Shape=Enum.PartType.Cylinder end
			fx.bits={}
			for i=1,18 do
				local a=(i/18)*math.pi*2
				table.insert(fx.bits,{spark("FinaleSpark",.35,.35,.35,i%3==0 and C(255,250,210) or C(255,200,60)),V(math.cos(a),.6+math.sin(a)*.9,0),.8+(i%4)*.25})
			end
		end
		local function finaleFx(s,here)
			if not mv.finale then return end
			local land,punch=into+1.34*slow,into+1.62*slow
			local foot=(here*CF(0,-2.1,0)).Position
			for k,r in ipairs(fx.rings) do
				local u=math.clamp((s-land-(k-1)*.08*slow)/(.5*slow),0,1)
				local size=1+u*(k==1 and 9 or 7)
				r.Size=V(.2,size,size)
				r.CFrame=CF(foot)*CFrame.Angles(0,0,math.pi/2)
				r.Transparency=(u<=0 or u>=1) and 1 or .2+.8*u
			end
			local u=math.clamp((s-punch)/(1.3*slow),0,1)
			for _,b in ipairs(fx.bits) do
				local dir=b[2]
				-- behind him (away from the camera), fanning up and out, then falling and fading
				local off=(right*dir.X+V(0,dir.Y,0))*(u*4.5*b[3])-toCam*1.2+V(0,2.6-u*u*1.5,0)
				b[1].CFrame=(world or CF())*CF(spot+off)*CFrame.Angles(u*6,u*4,0)
				b[1].Transparency=(u<=0 or u>=1) and 1 or .1+.9*u*u
			end
		end
		-- PICTURE-IN-PICTURE (Mark, 19 Dec: "pop up in their own wee close-up window"): the close-up plays in
		-- a small window at the side of the match view, with its own camera, a copy of the scorer and of the
		-- stadium near him. The main camera stays on the match (the TV angle). Appears and goes without any
		-- sliding or flashing. Not on the live pitch (world mode: no window there). Anything going wrong =
		-- no window, and the old close-up on the main camera.
		local pipBox,pipCam,pipParts
		if not world and not scene.noPip then -- noPip: the match screen shows its own big card pop-up instead
			local okPip=pcall(function()
				local vw,vh=view.Size.X.Offset,view.Size.Y.Offset
				if vw<80 or vh<60 then error("view too small") end
				local w=math.floor(vw*.36)
				local h=math.floor(math.min(w*.75,vh*.62))
				pipBox=Instance.new("Frame")
				pipBox.Name="CelebrationPiP"
				pipBox.Size=UDim2.fromOffset(w+6,h+6)
				pipBox.Position=view.Position+UDim2.fromOffset(vw-w-14,8)
				pipBox.BackgroundColor3=C(255,230,121)
				pipBox.BorderSizePixel=0
				pipBox.ZIndex=view.ZIndex+2
				local round=Instance.new("UICorner")
				round.CornerRadius=UDim.new(0,6)
				round.Parent=pipBox
				local pip=Instance.new("ViewportFrame")
				pip.Name="CloseUp"
				pip.Position=UDim2.fromOffset(3,3)
				pip.Size=UDim2.fromOffset(w,h)
				pip.BackgroundColor3=view.BackgroundColor3
				pip.Ambient=view.Ambient
				pip.LightColor=view.LightColor
				pip.LightDirection=view.LightDirection
				pip.ZIndex=pipBox.ZIndex+1
				pip.Parent=pipBox
				pipCam=Instance.new("Camera")
				pipCam.FieldOfView=CC.fov
				pipCam.CFrame=CFrame.lookAt(camPos,spot+V(0,3,0))
				pipCam.Parent=pip
				pip.CurrentCamera=pipCam
				local tag=Instance.new("TextLabel")
				tag.Name="MoveName"
				tag.BackgroundColor3=C(11,25,48)
				tag.BackgroundTransparency=.24
				tag.BorderSizePixel=0
				tag.Size=UDim2.new(1,0,0,math.max(16,math.floor(h*.13)))
				tag.Position=UDim2.new(0,0,1,-math.max(16,math.floor(h*.13)))
				tag.TextColor3=C(255,230,121)
				tag.Font=Enum.Font.GothamBold
				tag.TextScaled=true
				tag.Text=tostring(mv.name or "")
				tag.ZIndex=pip.ZIndex+1
				tag.Parent=pip
				-- the turf (just under the pitch's own top, 1.4) and the stands near him, as they are now
				local turf=Instance.new("Part")
				turf.Anchored=true
				turf.Size=V(90,.2,90)
				turf.CFrame=CF(spot.X,1.28,spot.Z)
				turf.Color=C(52,128,58)
				turf.Material=Enum.Material.Grass
				turf.Parent=pip
				for _,p in ipairs(near or {}) do
					local copy=p:Clone()
					if copy then copy.Parent=pip end
				end
				-- the scorer (his sticker-card self) and the finale's sparks: copied, then moved with him every frame
				pipParts={}
				for _,r in ipairs(parts) do
					local copy=r[1]:Clone()
					if copy then copy.Parent=pip table.insert(pipParts,{r[1],copy}) end
				end
				for _,p in ipairs(fx) do
					local copy=p:Clone()
					if copy then copy.Parent=pip table.insert(pipParts,{p,copy,true}) end
				end
				pipBox.Parent=view.Parent
			end)
			if not okPip then
				if pipBox then pipBox:Destroy() end
				pipBox,pipCam,pipParts=nil,nil,nil
			end
		end
		frame(total,function(f,t)
			local s=f*total
			local q=poseAt(s)
			local j=joints(q,w)
			local lift=ground-lowest(j,L)+q.lift
			local here=base*CF(0,lift,0)
			for _,r in ipairs(parts) do
				local joint=r.limb==0 and j[r.group] or j[r.limb][r.group]
				r[1].CFrame=here*joint*r.rel
			end
			finaleFx(s,here)
			-- the camera aims at him where he is now (jumping, sliding, on his knees); every CELEB_CAM.recheck
			-- seconds it checks nothing has come between, and if something has it glides to a clear side
			local focus=(here*j.body).Position+V(0,.4,0)
			if s-checked>=CC.recheck then
				checked=s
				if clearTo(focus,camGoal,near,scorer)<.999 then camGoal=celebCam(spot,d,scorer,near) end
			end
			camPos=camPos:Lerp(camGoal,1-math.exp(-CC.glide*math.max(0,s-lastS)))
			lastS=s
			if pipBox then
				-- the close-up in its own window; the main camera stays on the match (TV angle on him)
				for _,m in ipairs(pipParts) do
					m[2].CFrame=m[1].CFrame
					if m[3] then m[2].Size=m[1].Size m[2].Transparency=m[1].Transparency end
				end
				pipCam.CFrame=CFrame.lookAt(camPos,focus)
				camera(spot,false,true)
				cam.FieldOfView=cam.FieldOfView+(TV_FOV-cam.FieldOfView)*.1
			else
				local c=smooth(math.min(1,f/.35))
				cam.CFrame=camFrom:Lerp(CFrame.lookAt(camPos,focus),c)
				cam.FieldOfView=fovFrom+(CC.fov-fovFrom)*c
			end
			local jog=math.min(1,f/.7)
			for _,r in ipairs(runs) do
				local there=jog>=1
				local toHim=spot-r[1].p
				local face=there and toHim.Magnitude>.01 and math.atan2(-toHim.X,-toHim.Z) or nil
				move(r[1],r[2]:Lerp(r[3],smooth(jog)),t,there,nil,nil,face)
			end
			atmosphere(t,d)
		end)
		for _,p in ipairs(fx) do p:Destroy() end
		if pipBox then pipBox:Destroy() end
		undress(scorer)
		banner.Text="LIVE"
	end
	-- A substitution: the man coming off becomes the man coming on (his name, and for card men his look),
	-- so shots and celebrations find him. side = "home"/"away"; look = his look words (optional).
	-- A BOOKING (JOBS: REF, WHISTLE AND CARD ANIMATIONS): play stops; the referee jogs to the man, turns to him and
	-- raises his arm with the YELLOW or RED card high over his head; a close TV camera from a clear side (the
	-- celebration camera). A second yellow: the yellow, then the red. A RED: the man walks off towards the tunnel side
	-- and is gone from the 3D pitch for the rest of the match. seconds = how long (StickerBook's MATCH_PACE.card).
	-- Looks only.
	function scene.booking(e,fast,seconds)
		if not view.Parent or type(e)~="table" or not ref then return end
		local d=(e.side=="home" or e.side==1) and 1 or -1
		local man
		for _,a in ipairs(actors) do
			if a.side==d and a.name==e.who and a.line~="BENCH" and a.line~="REF" then man=a end
		end
		man=man or standIn(d)
		if not man then return end
		local red,second=e.card=="red",e.second==true
		local total=tonumber(seconds) or (red and 3.5 or 2.5)*(fast and .5 or 1)
		local wasHeld=live.held
		live.held=true
		local spot=pose(man.p.X,man.p.Z)
		local from=ref.shown or ref.p
		local gap=V(from.X-spot.X,0,from.Z-spot.Z)
		local stand=spot+(gap.Magnitude>.5 and gap.Unit or V(1,0,0))*3.4
		local mid=(spot+stand)/2
		local camPos=celebCam(mid,d,man)
		local look=mid+V(0,3.4,0)
		local faceMan=math.atan2(-(stand.X-spot.X),-(stand.Z-spot.Z))
		local faceRef=math.atan2(-(spot.X-stand.X),-(spot.Z-stand.Z))
		local card=Instance.new("Part")
		card.Name="RefCard"
		card.Anchored=true
		card.CanCollide=false
		card.CastShadow=false
		card.Material=Enum.Material.Neon -- bright and steady (no flashing), readable from the TV camera
		card.Size=V(1.9,2.6,.12) -- bigger (Mark 21 Dec: "hard to make out")
		card.Color=(red and not second) and C(226,38,38) or C(255,214,40)
		card.Transparency=1
		card.Parent=view
		local base=world or CF()
		local function arm(up)
			-- his right arm swings up over his head; the card sits in his hand
			local l=ref.limbs and ref.limbs[1]
			if not l or not ref.cf then return end
			local shoulder=base*ref.cf*CF(1.12,3.48,0)*CFrame.Angles(0,0,2.95*up)
			l[1].CFrame=shoulder*CF(0,-.68,0)
			card.CFrame=shoulder*CF(0,-2.8,0)*CFrame.Angles(0,0,-2.95*up)
			card.Transparency=up>.35 and 0 or 1
		end
		local jog=math.min(total*.3,.9)
		frame(jog,function(f)
			move(ref,from:Lerp(stand,smooth(f)),0,false,nil,nil,f>.7 and faceRef or nil)
			move(man,spot,0,false,nil,nil,faceMan)
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		local up=fast and .2 or .35
		local swapAt=second and (total-jog)*.5 or nil
		frame(total-jog,function(f)
			local s=f*(total-jog)
			move(ref,stand,0,false,nil,nil,faceRef)
			arm(math.min(1,s/up))
			if swapAt and s>=swapAt then card.Color=C(226,38,38) end
			-- a booked man protests (arms out); a red: head down, still
			move(man,spot,0,not red and s>up and s<up+.8,nil,nil,faceMan)
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		card:Destroy()
		if red then
			-- off he goes towards the tunnel, then he's gone for the rest of the match
			local off=pose(spot.X,36)
			frame(fast and .5 or 1,function(f)
				move(man,spot:Lerp(off,f),0)
				cam.CFrame=CFrame.lookAt(camPos,look)
			end)
			showActor(man,false)
			man.line="BENCH"
			man.sentOff=true
		end
		move(ref,stand,0)
		live.held=wasHeld
	end
	-- WHISTLE AT OTHER STOPS (JOBS, 20 Dec): play stops, the ref turns to the TV camera with his arm straight up
	-- (the whistle), then back to live play. Fouls before a free kick / penalty, half time, full time.
	-- Bookings have their own (scene.booking). Looks only; the screen plays the whistle sound.
	function scene.whistle(fast,seconds)
		if not view.Parent or not ref then return end
		local total=tonumber(seconds) or (fast and .7 or 1.4)
		local wasHeld=live.held
		live.held=true
		local at=ref.shown or ref.p
		local camPos=celebCam(at,(at.X>=0) and 1 or -1,ref)
		local look=at+V(0,3.6,0)
		local face=math.atan2(-(camPos.X-at.X),-(camPos.Z-at.Z))
		local base=world or CF()
		local up=fast and .15 or .25
		frame(total,function(f)
			local s2=f*total
			move(ref,at,0,false,nil,nil,face)
			local l=ref.limbs and ref.limbs[1]
			if l and ref.cf then
				local u=math.min(1,s2/up)
				if s2>total-up then u=math.max(0,(total-s2)/up) end
				l[1].CFrame=base*ref.cf*CF(1.12,3.48,0)*CFrame.Angles(0,0,2.95*u)*CF(0,-.68,0)
			end
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		move(ref,at,0)
		live.held=wasHeld
	end
	function scene.sub(side,off,on,look)
		local d=(side=="home" or side==1) and 1 or -1
		for _,a in ipairs(actors) do
			if a.side==d and a.name==off and a.line~="BENCH" then
				a.name=on
				a.look=type(look)=="string" and look or ""
				if a.card then
					local fresh=cardMan(a,a.kit,a.crest,a.shirtNumber)
					if fresh then
						a.card.root:Destroy()
						a.card=fresh
						a.body=fresh.jersey
						tagKit(a)
						if a.star then showActor(a,false) end
					end
				end
				if a.cf then move(a,a.p,0) end
				return true
			end
		end
		return false
	end
	-- subs made before this view was built (StickerBook keeps them in result.subs3D: { side, off, on, look })
	for _,s in ipairs(type(result.subs3D)=="table" and result.subs3D or {}) do
		pcall(scene.sub,s[1],s[2],s[3],s[4])
	end
	-- where the ball is on the pitch (pitch space; LivePitch's stand camera follows it)
	function scene.ball() return pos end
	function scene.finish(score)
		live.on=false -- full time: everyone stops where they are
		live.ballGoal=pos
		banner.Text="FULL TIME   "..score
		sound("whistle")
		local winner=result.homeGoals==result.awayGoals and 0 or result.homeGoals>result.awayGoals and 1 or -1
		for _,a in ipairs(actors) do move(a,a.p,0,winner~=0 and a.side==winner) end
		atmosphere(os.clock(),winner~=0 and winner or nil)
		camera(pose(0,0))
	end
	return scene
end
return MatchDay
