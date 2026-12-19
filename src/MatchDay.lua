-- ReplicatedStorage. All goals and scorers come from MatchEngine.
local MatchDay={}
local V,C,CF=Vector3.new,Color3.fromRGB,CFrame.new
local function rgb(a) return C(a[1],a[2],a[3]) end
local function pose(x,z) return V(x,1.5,z) end
local function at(p,dx,dy,dz) return p+V(dx,dy,dz) end
local function field(x,line,n,i)
	return pose(x*({GK=-46,DEF=-28,MID=-9,FWD=11})[line],(i-(n+1)/2)*48/(n+1))
end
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
function MatchDay.start(parent,result,soundIds,layout)
	local view=Instance.new("ViewportFrame")
	view.Name="MatchDay"
	layout=layout or {340,120,716,316}
	view.Position=UDim2.fromOffset(layout[1],layout[2])
	view.Size=UDim2.fromOffset(layout[3],layout[4])
	local dark=result.weather=="NIGHT"
	view.BackgroundColor3=dark and C(14,23,53) or C(147,199,226)
	view.Ambient=dark and C(108,125,175) or C(174,186,190)
	view.LightColor=dark and C(197,220,255) or C(255,237,210)
	view.LightDirection=V(.25,-1,-.35)
	view.Parent=parent
	local cam=Instance.new("Camera")
	cam.FieldOfView=42
	cam.Parent=view
	view.CurrentCamera=cam
	local scene={}
	local function part(name,w,h,d,col)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true
		p.CanCollide=false
		p.Material=Enum.Material.SmoothPlastic
		p.Size=V(w,h,d)
		p.Color=col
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
 local builder=require(storage:WaitForChild("GroundPreview"))
 local Data=require(storage:WaitForChild("FootballData"))
 local Badge=require(storage:WaitForChild("BadgeDesigner"))
 local cardOk,CardPlayer=pcall(function() return require(storage:WaitForChild("CardPlayer",5)) end)
 local s=result.state
 local v=result.stadium or {levels=s.ground,clubName=result.home,kit=result.homeKit,record=s.record,
  ownerName="FCG",rating=result.strength,seats=result.seats,pitch=s.style.pitch}
 local design=v.crest and Badge.decode(v.crest) or result.homeCrest
 -- SurfaceGuis don't draw in a ViewportFrame, so the badge here is finer blocks (24 a side,
 -- no lettering, like the small GUI badges) rather than the world's SurfaceGui badge
 local fine=design and Data.style(design)
 if fine then fine.lettering=1 end
 local stadium=builder.build(view,V(),v.levels,{clubName=v.clubName,kit=v.kit,record=v.record,ownerName=v.ownerName,
  rating=v.rating,seats=v.seats,pitch=v.pitch,venue=v.venue,crest=v.crest,viewport=true,
  crestRects=fine and Badge.rects(fine,24),crestSamples=24,
  matchAway=(result.challenge and result.homeKit or result.awayKit).shirt,
  matchAwayTrim=(result.challenge and result.homeKit or result.awayKit).trim})
	local fans,coach,ads={},{},{}
	for _,p in ipairs(stadium:GetChildren()) do
		if p.Name=="Coach" then table.insert(coach,{p,p.CFrame}) end
		if p.Name=="Board" then table.insert(ads,p) end
		if p.Name:sub(1,5)=="Cheer" or p.Name=="AwayFlag" or p.Name=="Scarf" then
			table.insert(fans,{p,p.CFrame,p:GetAttribute("Visitors")})
		end
	end
	local banner=Instance.new("TextLabel")
	banner.Size=UDim2.fromOffset(300,22)
	banner.BackgroundColor3=C(11,25,48)
	banner.BackgroundTransparency=.24
	banner.TextColor3=C(255,230,121)
	banner.Font=Enum.Font.GothamBold
	banner.TextSize=14
	banner.Parent=view
	banner.Text=result.weather.."   /   TEAM WALKOUT"
	local sky={}
	if result.weather=="RAIN" or result.weather=="SNOW" then
		local rain=result.weather=="RAIN"
		for i=1,90 do
			local p=part("Weather",.12,rain and 1.65 or .2,.15,C(235,249,255))
			p.Transparency=rain and .5 or .1
			sky[i]=p
		end
	end
		local actors={}
	local function actor(name,shirt,shorts,look,start,base,side,line,kit,crest,shirtNumber)
		local skin=C(247,185,126)
		if look:find("dark skin") then skin=C(108,60,41) elseif look:find("brown skin") then skin=C(164,94,48) end
		local hair=look:find("blond") and C(243,197,92) or look:find("ginger") and C(176,66,27) or C(39,27,28)
		local a={name=name,p=start,base=base,side=side,line=line,body=part(name,1.76,1.78,1.04,shirt),
			head=part("Head",1.32,1.3,1.3,skin),short=part("Shorts",1.73,.65,1.05,shorts),limbs={},
			look=look,kit=kit,crest=crest}
		if not look:find("shaved") then a.hair=part("Hair",1.43,look:find("curly") and .72 or .43,1.38,hair) end
		for _,d in ipairs({-1,1}) do
			a.limbs[d]={part("Sleeve",.55,1.65,.74,kit and rgb(kit.sleeves or kit.shirt) or shirt),part("Sock",.65,1.34,.8,kit and rgb(kit.socks or kit.shirt) or shirt),part("Boot",.68,.45,1.12,C(26,29,43))}
		end
  if kit then
   a.decals={}
   a.body:SetAttribute("KitSide",side)
   a.body:SetAttribute("KitRole",line)
   if shirtNumber then a.body:SetAttribute("ShirtNumber",shirtNumber) end
   local function decal(name,x,y,w,h,angle,col,z)
    table.insert(a.decals,{part(name,w,h,.018,col),CF(x,y,z or -.535)*CFrame.Angles(0,0,math.rad(angle or 0))})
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
  end
 end
 team(result.homeXI,1,result.homeKit,result.homeKeeperKit,result.homeCrest)
 team(result.awayXI,-1,result.awayKit,result.awayKeeperKit,result.awayCrest)
	local ref=actor("Referee",C(255,247,30),C(15,17,30),"",pose(0,31),pose(-3,-9),0,"REF")
	for _,d in ipairs({-1,1}) do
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
	local function move(a,p,t,celebrate,swing,dive,face)
		local v=p-a.p
		local stride=v.Magnitude>.008 and math.sin(t*14)*.68 or 0
		if v.Magnitude>.008 then a.yaw=math.atan2(-v.X,-v.Z) end
		if face then a.yaw=face end
		local cf=CF(p)*CFrame.Angles(0,a.yaw or math.pi,0)
		if dive then
			-- Roll around the hips so the boots leave the turf and the hands lead.
			cf=cf*CF(0,1.62,0)*CFrame.Angles(0,0,dive)*CF(0,-1.62,0)
		end
		a.body.CFrame=cf*CF(0,2.8,0)
		a.cf=cf
		-- the sticker-card version of him (your shot / your save) stands where he is, facing the same way
		if a.star then a.star:PivotTo(cf*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)) end
  for _,decal in ipairs(a.decals or {}) do decal[1].CFrame=a.body.CFrame*decal[2] end
		a.short.CFrame=cf*CF(0,1.72,0)
		a.head.CFrame=cf*CF(0,4.3,0)
		if a.hair then a.hair.CFrame=cf*CF(0,4.93,0) end
		for d,l in pairs(a.limbs) do
			l[1].CFrame=cf*CF(d*1.12,3.48,0)*CFrame.Angles(-d*stride,0,celebrate and d*2.65 or dive and d*math.abs(dive)*2.02 or 0)*CF(0,-.68,0)
			local leg=cf*CF(.44*d,1.61,0)*CFrame.Angles(swing and d==1 and swing or stride*d,0,0)
			l[2].CFrame=leg*CF(0,-.61,0)
			l[3].CFrame=leg*CF(0,-1.36,-.15)
		end
		a.p=p
	end
	-- busy > 0 while a scripted moment (walk-out, a shot, your save) is being acted out;
	-- the live TV play below waits for it to finish
	local busy=0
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
	local function atmosphere(t,side)
		for i,p in ipairs(ads) do p.Color=Color3.fromHSV((t*.12+i/6)%1,.83,.93) end
		for i,p in ipairs(sky) do
			p.CFrame=CF((i*23+t*4)%108-54,36-(i*17+t*(result.weather=="RAIN" and 45 or 8))%34,i*19%65-32)
		end
		for _,f in ipairs(fans) do
			local visitorScored=side==(result.challenge and 1 or -1)
			local happy=side and ((f[3]==true)==visitorScored)
			local seat=f[1]:GetAttribute("Seat") or f[2].Position
			local wave=math.max(0,math.sin(t*9+seat.X))*(happy and 1.6 or side and 0 or .32)
			local cf=f[2]+V(0,wave,0)
			if f[1].Name=="AwayFlag" or f[1].Name=="Scarf" then
				cf=cf*CFrame.Angles(0,math.sin(t*7)*.32,math.cos(t*6)*.15)
			end
			f[1].CFrame=cf
		end
	end
	local TV_HEIGHT,TV_BACK,TV_FOV=22,40,40
	local function camera(p,close)
		if close then
			local x=p.X*.78
			cam.CFrame=CFrame.lookAt(V(x,21,34),V(x,1,p.Z*.54))
		else
			-- the same TV angle as live play, so nothing jumps to a high wide shot
			cam.CFrame=CFrame.lookAt(V(p.X*.72,TV_HEIGHT,TV_BACK),V(p.X*.8,0,p.Z*.4))
		end
	end
	local pos=pose(0,0)

	-- LIVE TV PLAY: between the big moments the players never freeze. Every frame they
	-- ease towards where the play is, the nearest man chases the ball, the ball is
	-- knocked about near where the attack is heading, and a TV camera high up on the
	-- touchline glides after it.
	local live={on=false,target=pose(0,0),side=nil,ballGoal=pose(0,0),next=0}
	local liveConn
	liveConn=game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not view.Parent then liveConn:Disconnect() return end
		if busy>0 or not live.on or not view.Visible then return end
		dt=math.min(dt,.1)
		local t=os.clock()
		-- the ball: a new short pass or dribble every second or so, around the attack
		if t>=live.next then
			live.next=t+.7+math.random()*.9
			live.ballGoal=at(live.target,(math.random()-.5)*16,0,(math.random()-.5)*20)
			live.ballGoal=pose(math.clamp(live.ballGoal.X,-44,44),math.clamp(live.ballGoal.Z,-26,26))
		end
		pos=pos:Lerp(live.ballGoal,1-math.exp(-2.2*dt))
		ball.CFrame=CF(at(pos,0,.7,0))*CFrame.Angles(t*5,0,t*3)
		-- the chaser: whoever on the side with the ball is nearest to it
		local chaser,best
		for _,a in ipairs(actors) do
			if a.line~="BENCH" and a.line~="GK" and (not live.side or a.side==live.side) then
				local d=(a.p-pos).Magnitude
				if not best or d<best then chaser,best=a,d end
			end
		end
		for i,a in ipairs(actors) do
			if a.line~="BENCH" then
				local goal
				if a==chaser then
					goal=at(pos,-a.side*1.4,0,.6)
				elseif a.line=="GK" then
					goal=pose(a.base.X,pos.Z*.18)
				else
					-- hold the shape, shift with the ball, and never stand still
					goal=at(a.base,pos.X*.43+math.sin(t*.8+i)*1.6,0,pos.Z*.23+math.cos(t*.7+i*1.7)*1.6)
				end
				local speed=a==chaser and 3.2 or 1.4
				move(a,a.p:Lerp(goal,1-math.exp(-speed*dt)),t)
			end
		end
		-- the TV camera: up on the touchline, gliding after the ball
		local want=CFrame.lookAt(V(pos.X*.72,TV_HEIGHT,TV_BACK),V(pos.X*.8,0,pos.Z*.4))
		cam.FieldOfView=cam.FieldOfView+(TV_FOV-cam.FieldOfView)*(1-math.exp(-2*dt))
		cam.CFrame=cam.CFrame:Lerp(want,1-math.exp(-2.4*dt))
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
			for i,a in ipairs(actors) do move(a,starts[i]:Lerp(a.base,f),t) end
			camera(pose(0,22*(1-f)))
			ball.CFrame=CF(0,2.2,0)
			atmosphere(t)
		end)
		sound("whistle")
		banner.Text=result.weather.."   /   LIVE"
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
	local saved
	function scene.shot(e,fast,replay)
		local pass,boot,finish,d=MatchDay.shot(e)
		local scorer,passer,keeper
		for _,a in ipairs(actors) do
			if a.side==d and a.name==e.shooter then scorer=a end
			if a.side==d and a.name==e.passer then passer=a end
			if a.side==-d and a.line=="GK" then keeper=a end
		end
		if not scorer or not keeper then return end
		banner.Text=(replay and "REPLAY    " or "")..e.minute.."'   "..e.shooter
		local start,initial=pos,{}
		for i,a in ipairs(actors) do initial[i]=a.p end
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
					target=at(ready,0,.58*math.sin(leap*math.pi)-.48*leap,flank*reach*(e.kind=="save" and .35 or .72))
				elseif a.line~="BENCH" and a.line~="GK" then target=initial[i]:Lerp(at(a.base,19*d,0,boot.Z*.36),f) end
				move(a,target,t,false,swing,dive,face)
			end
			ball.CFrame=CF(at(pos,0,shot>0 and math.sin(shot*math.pi)*2 or .7,0))
			camera(pos,replay)
			atmosphere(t)
		end)
		local landing=keeper.p
		local function recover(f,t)
			move(keeper,landing:Lerp(pose(d*47,0),f),t,false,nil,d*flank*(1-f)*1.39,d*math.pi/2)
		end
		if (e.kind=="save" or e.kind=="miss") and string.find(e.text or "","post") then sound("post") end
		if e.kind=="save" then
			frame(fast and .12 or .48,function(f,t)
				recover(f,t)
				pos=finish:Lerp(at(keeper.p,-d,2.6,0),f)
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
				camera(kick,true)
				atmosphere(t,d)
			end)
		end
		banner.Text=result.weather.."   /   LIVE"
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
		local parts={a.body,a.head,a.short,a.hair}
		for _,l in pairs(a.limbs) do for _,p in ipairs(l) do table.insert(parts,p) end end
		for _,d in ipairs(a.decals or {}) do table.insert(parts,d[1]) end
		for _,p in ipairs(parts) do p.Transparency=on and 0 or 1 end
	end
	-- Your shot and your save: swap the plain match man for his sticker-card self (face,
	-- hair, beard, kit) in a pose: stand, run, kick or save. side 1/-1 = which way he leans.
	-- keep (optional): a list that gets {part, name, cf} for every part, for posing him later.
	local function dress(a,poseName,side,keep)
		if not cardOk or not a then return end
		if a.star and a.starPose==poseName and a.starSide==side then return end
		if a.star then a.star:Destroy() end
		local kit=a.kit or {shirt={210,210,210},trim={40,40,40},shorts={40,40,40}}
		local entry={key=a.name,player={name=a.name,look=a.look or "",pos="MID"},club={kit=kit}}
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
		if a.cf then model:PivotTo(a.cf*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)) end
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
	function scene.lineUp(shooterName)
		live.on=false -- your shot has the camera now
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
		local spot=V(gx-15,1.5,0)
		-- everyone else out of the way, round the edge of the box
		local n=0
		for _,a in ipairs(actors) do
			if a~=shooter and a~=keeper and a.line~="BENCH" then
				n+=1
				local zSide=n%2==0 and 1 or -1
				move(a,pose(gx-30+(n%5)*4,zSide*(15+(n%4)*2.5)),0,false,nil,nil,-a.side*math.pi/2)
			end
		end
		-- the shooter stands off to the left so he doesn't hide the goal
		move(shooter,at(spot,-2.6,0,-2.2),0,false,nil,nil,-math.pi/2)
		move(keeper,pose(gx-1,0),0,false,nil,nil,math.pi/2)
		ball.CFrame=CF(spot+V(0,.7,0))
		-- low behind the ball and zoomed in, so the goal fills the view
		cam.FieldOfView=21
		cam.CFrame=CFrame.lookAt(V(gx-34,8,4.2),V(gx,3.3,-.4))
		banner.Visible=false
		star(shooter,"stand")
		star(keeper,"stand")
		shotSet={gx=gx,shooter=shooter,keeper=keeper,spot=spot,swaying=true}
		-- the keeper bounces on his line while you choose
		task.spawn(function()
			local t0=os.clock()
			while shotSet and shotSet.swaying and view.Parent do
				local t=os.clock()-t0
				move(keeper,pose(gx-1,math.sin(t*2.6)*1.1),t,false,nil,nil,math.pi/2)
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
		local col,row,kc=shot.col or 2,shot.row or 1,shot.keeperCol or 2
		local target=V(gx+.6,SPOT_Y[row],SPOT_Z[col])
		if shot.outcome=="miss" then target=V(gx+5,9.6,SPOT_Z[col]*1.2)
		elseif shot.outcome=="post" then
			target=col==2 and V(gx,7.3,SPOT_Z[col]) or V(gx,SPOT_Y[row],col==1 and -5.8 or 5.8)
		elseif shot.outcome=="save" then target=V(gx-1.2,SPOT_Y[row],SPOT_Z[col]*.9) end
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
			local b=ballFrom:Lerp(target,fly)+V(0,math.sin(fly*math.pi)*1.2,0)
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
		if shot.outcome=="save" or shot.outcome=="post" then
			-- and away it bounces
			local away=V(gx-9,1.5+.7,last.Z+(last.Z>=0 and 7 or -7))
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
		if shot.outcome=="save" or shot.outcome=="post" then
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
		banner.Text=result.weather.."   /   LIVE"
	end
	-- GOAL CELEBRATIONS: after a goal the scorer, as his sticker-card self (his own kit,
	-- badge, face), does one of GPT's moves from Celebrations.MOVES. Each move has four key
	-- poses; the angles go on the same joints CardPlayer uses, so REST below must match
	-- CardPlayer's "stand" pose (side 1) exactly.
	local Celebrations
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
		if not scorer then return end
		-- where he is, and a close TV camera on him from the touchline side
		local spot=pose(scorer.p.X,scorer.p.Z)
		local camPos=V(spot.X-d*6,7,math.min(spot.Z+15,32))
		local look=spot+V(0,2.2,0)
		local toCam=V(camPos.X-spot.X,0,camPos.Z-spot.Z)
		toCam=toCam.Magnitude>.01 and toCam.Unit or V(0,0,1)
		local yaw=math.atan2(-toCam.X,-toCam.Z)
		move(scorer,spot,0,false,nil,nil,yaw)
		-- dress him and sort his parts onto CardPlayer's joints
		local parts={}
		undress(scorer,false)
		dress(scorer,"stand",1,parts)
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
		for i=1,math.min(3,#mates) do runs[i]={mates[i],mates[i].p,spots[i]} end
		local base=CF(spot)*CFrame.Angles(0,yaw,0)*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)
		local camFrom,fovFrom=cam.CFrame,cam.FieldOfView
		local camTo=CFrame.lookAt(camPos,look)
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
				b[1].CFrame=CF(spot+off)*CFrame.Angles(u*6,u*4,0)
				b[1].Transparency=(u<=0 or u>=1) and 1 or .1+.9*u*u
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
			local c=smooth(math.min(1,f/.35))
			cam.CFrame=camFrom:Lerp(camTo,c)
			cam.FieldOfView=fovFrom+(34-fovFrom)*c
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
		undress(scorer)
		banner.Text=result.weather.."   /   LIVE"
	end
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
