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
		local id=soundIds[name]
		if not id or id=="" then return end
		local o=Instance.new("Sound")
		o.SoundId=id
		o.Volume=.45
		o.Parent=parent
		o:Play()
		game:GetService("Debris"):AddItem(o,15)
	end
	local builder=require(game:GetService("ReplicatedStorage"):WaitForChild("GroundPreview"))
	local s=result.state
	local stadium=builder.build(view,V(),s.ground,{clubName=result.home,kit=result.homeKit,record=s.record,ownerName="FCG",rating=result.strength,
		seats=result.seats,pitch=s.style.pitch,matchAway=result.awayKit.shirt})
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
	local home,away=rgb(result.homeKit.shirt),rgb(result.awayKit.shirt)
	if math.abs(home.R-away.R)+math.abs(home.G-away.G)+math.abs(home.B-away.B)<.55 then
		away=home.R+home.B+home.G>1.5 and C(34,24,78) or C(255,229,61)
	end
	local actors={}
	local function actor(name,shirt,shorts,look,start,base,side,line)
		local skin=C(247,185,126)
		if look:find("dark skin") then skin=C(108,60,41) elseif look:find("brown skin") then skin=C(164,94,48) end
		local hair=look:find("blond") and C(243,197,92) or look:find("ginger") and C(176,66,27) or C(39,27,28)
		local a={name=name,p=start,base=base,side=side,line=line,body=part(name,1.76,1.78,1.04,shirt),
			head=part("Head",1.32,1.3,1.3,skin),short=part("Shorts",1.73,.65,1.05,shorts),limbs={}}
		if not look:find("shaved") then a.hair=part("Hair",1.43,look:find("curly") and .72 or .43,1.38,hair) end
		for _,d in ipairs({-1,1}) do
			a.limbs[d]={part("Sleeve",.55,1.65,.74,shirt),part("Sock",.65,1.34,.8,shirt),part("Boot",.68,.45,1.12,C(26,29,43))}
		end
		table.insert(actors,a)
		return a
	end
	local function team(xi,dir,color,kit)
		local totals,counts={},{}
		for _,p in ipairs(xi) do totals[p.line]=(totals[p.line] or 0)+1 end
		for i,p in ipairs(xi) do
			counts[p.line]=(counts[p.line] or 0)+1
			local a=actor(p.name,p.line=="GK" and C(255,123,34) or color,rgb(kit.shorts),p.look or "",pose(-dir*2,34+(i-1)*2.5),field(dir,p.line,totals[p.line],counts[p.line]),dir,p.line)
			if p.line~="GK" and kit.pattern~="plain" then a.pattern=kit.pattern a.stripe=part("Kit",.37,1.7,.06,rgb(kit.trim)) end
		end
	end
	team(result.homeXI,1,home,result.homeKit)
	team(result.awayXI,-1,away,result.awayKit)
	local ref=actor("Referee",C(255,247,30),C(15,17,30),"",pose(0,31),pose(-3,-9),0,"REF")
	for _,d in ipairs({-1,1}) do
		for i=0,3 do
			local spot=pose(d*(16+i*3),i==0 and 32 or 33.6)
			actor(i==0 and "Manager" or "Sub",i==0 and C(36,38,55) or d==1 and home or away,C(32,38,60),"",spot,spot,d,"BENCH")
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
		if a.stripe then
			local angle=a.pattern=="sash" and .77 or (a.pattern=="band" or a.pattern=="hoops") and math.pi/2 or 0
			a.stripe.CFrame=a.body.CFrame*CF(0,0,-.55)*CFrame.Angles(0,0,angle)
		end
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
	local function frame(seconds,draw)
		local now=os.clock()
		repeat
			local f=math.min(1,(os.clock()-now)/seconds)
			draw(f,os.clock())
			if f>=1 then break end
			game:GetService("RunService").RenderStepped:Wait()
		until not view.Parent
	end
	local function atmosphere(t,side)
		for i,p in ipairs(ads) do p.Color=Color3.fromHSV((t*.12+i/6)%1,.83,.93) end
		for i,p in ipairs(sky) do
			p.CFrame=CF((i*23+t*4)%108-54,36-(i*17+t*(result.weather=="RAIN" and 45 or 8))%34,i*19%65-32)
		end
		for _,f in ipairs(fans) do
			local happy=side and ((side==1)~=(f[3]))
			local wave=math.max(0,math.sin(t*9+f[2].Position.X))*(happy and 1.6 or side and 0 or .32)
			local cf=f[2]+V(0,wave,0)
			if f[1].Name=="AwayFlag" or f[1].Name=="Scarf" then
				cf=cf*CFrame.Angles(0,math.sin(t*7)*.32,math.cos(t*6)*.15)
			end
			f[1].CFrame=cf
		end
	end
	local function camera(p,close)
		local x=p.X*(close and .78 or .42)
		cam.CFrame=CFrame.lookAt(V(x,close and 21 or 51,close and 34 or 68),V(x,1,p.Z*.54))
	end
	local pos=pose(0,0)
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
	function scene.minute(minute,side,duration)
		local start=pos
		local dir=side=="home" and 1 or -1
		local target=side and pose(dir*(12+minute%16),math.sin(minute)*14) or pose(pos.X*.89,math.cos(minute*.43)*12)
		local starts={}
		for i,a in ipairs(actors) do starts[i]=a.p end
		frame(duration,function(f,t)
			pos=start:Lerp(target,f)
			for i,a in ipairs(actors) do
				if a.line~="BENCH" then
					local goal=a.line=="GK" and pose(a.base.X,pos.Z*.18) or at(a.base,pos.X*.43,0,pos.Z*.23)
					move(a,starts[i]:Lerp(goal,f*.36),t)
				end
			end
			camera(pos)
			ball.CFrame=CF(at(pos,0,.7,0))
			atmosphere(t)
		end)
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
		frame(fast and .34 or replay and 1.65 or 1.16,function(f,t)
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
	function scene.finish(score)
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
