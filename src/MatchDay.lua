-- ReplicatedStorage. All goals and scorers come from MatchEngine.
local MatchDay={}
-- THE STEADY CLOCK (Mark, 24 Dec: "I want it to be smooth. Like silk."). The computer's own clock is read a little early
-- or late each frame, though the pictures come out evenly spaced, so men drawn by it lurched: 1 frame in 6 changed a
-- man's speed by over 2 studs a second. In this file os.clock() is one time for the whole frame, going up by an even step
-- (the average frame; twice that if a frame was missed) and eased gently towards the real time. When no frames are being
-- drawn (Studio's Edit mode, the tests) it is simply the real clock.
local os={clock=os.clock}
do
	local real=os.clock
	local now,beat,est=nil,nil,nil
	local last=0
	function os.clock()
		local r=real()
		last=math.max(last,(now and r-beat<.25) and now or r)
		return last
	end
	pcall(function()
		-- the very end of the frame before, so everything drawn in a frame sees the same time
		game:GetService("RunService").Heartbeat:Connect(function(dt)
			local r=real()
			if not now or r-beat>.25 or r-now>.12 or now-r>.12 then now=math.max(last,r) est=est or math.clamp(dt,1/240,1/20)
			else
				local k=math.clamp(math.floor(dt/est+.5),1,6)
				est=math.clamp(est+(dt/k-est)*.05,1/300,1/15)
				now+=math.max(k*est*.5,k*est+(r-now-est*.5)*.04)
			end
			beat=r
		end)
	end)
end
MatchDay.clock=os.clock -- (LivePitch's camera keeps the same time)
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
MatchDay.PHONE_VIEW_HZ=60 -- phones: the 3D match view's live play moves the men at most this often (computers: every frame)
MatchDay.PHONE_SLOW_HZ=30 -- ...and this often for the rest of the match on a phone that can't keep up (under 50 frames a second for a few seconds)
-- SMOOTH: how the drawn men follow the play, every frame, in one loop. follow = how fast the drawn man
-- catches up with where the live play puts him (per second; higher = tighter, lower = floatier); turn = how
-- fast he turns to face where he's going; gait = how fast his legs go from standing to running; snap = a jump bigger than this (studs) is a cut, not a run (new scene, replay);
-- stale = not drawn for this long (seconds) = put straight there; camera = how fast the TV camera eases.
MatchDay.SMOOTH={follow=14,turn=9,gait=7,snap=7,stale=.3,camera=5}
-- MOVE (branch feature/match-movement, 22 Dec): how the men run and how the ball goes from man to man. Looks only.
-- speeds in studs a second: walk, jog, run, sprint; accel / brake = how fast he picks up and loses speed (a turn at
-- pace comes out as a curve). GAIT = his stride at each speed: { speed, reach (how far in front his foot lands),
-- down (share of a stride each foot is on the grass), knee (most bend, degrees), high (how far the thigh lifts),
-- arm (swing), elbow (bend), lean, crouch, bob }. maxSteps = most strides a second.
-- hold = how long a man keeps the ball (seconds); pass = its speed on the grass; lob = in the air; reach = near enough to
-- take it; press = how close the nearest opponent gets; runners = how many of his side make runs. A foot on the grass stays put: the leg is worked out from where
-- the foot is, so nobody skates. shadow = how dark (0 none) and how wide the shadows are.
MatchDay.MOVE={walk=4,jog=8,run=12,sprint=16,accel=22,ease=42,brake=30,maxSteps=3,
	shadow=.45,manShadow=2.6,ballShadow=1.3,
	-- cut = the least time between camera cuts; attack / runner = how far up the pitch the ball is (0 halfway, 51 the goal)
	cut=3,attack=30,runner=6,
	-- leave = back to the TV camera once the ball is this near halfway (or has gone the other way), after at least cutBack seconds
	leave=20,cutBack=1.2,
	-- spin = the fastest he turns in open play (radians a second); twist = how far his shoulders turn as he runs (degrees);
	-- apart = team-mates off the ball leave each other this much room; clear = and the other side's men (bar the one marking him)
	-- lock = how far (studs) a foot may stay behind on the grass before it's dragged along
	spin=6.5,twist=9,apart=9,clear=6,lock=.6,
	-- side = how far a foot goes out in a sidestep, sideSteps = how many more strides a second he may take doing it; out = how far
	-- a keeper comes off his line while the ball is up the other end
	side=.28,sideSteps=1.5,out=3,
	-- room = nobody but the man on the ball stands nearer a keeper than this; mark = how far goal side a marker stands
	room=4.6,mark=3.4,
	-- ROUND THE BALL (Mark, 25 Dec: "stop them crowding round the ball"): only the man on it, the man it's going to and one opponent go near it.
	-- space = how far off everybody else keeps: his own side, the other side, a marker, the referee. jockey = how far off the one closing him
	-- down stands, until he goes in for it (goIn seconds before the ball is played, or a dive in)
	space={mate=12,opp=10,marker=7.5,ref=12},jockey=4.4,goIn=.35,
	-- winFrom = how near he has to be to go in and win it, winSecs = how long he has to get there
	winFrom=13,winSecs=1.1,
	hold={.8,2.1},pass={30,40},lob=24,reach=1.9,dribble=11,press=3,runners=3,
	-- match = the match's own pitch is far bigger than the town's, so there they run and pass as fast as real men would
	match={walk=4.5,jog=9,run=15,sprint=20,accel=27,brake=36,pass={36,50},lob=30,dribble=14,
		space={mate=15,opp=12.5,marker=9,ref=15},clear=8},
	GAIT={{0,.42,.62,28,4,10,-14,0,.02,.02},{4,.6,.6,42,10,20,-26,2,.05,.04},{8,.78,.36,70,24,32,-66,5,.09,.1},
		{12,.84,.28,92,36,42,-80,9,.11,.13},{16,.86,.22,106,46,52,-88,13,.13,.16},{20,.87,.19,112,52,56,-90,15,.14,.17}}}
-- TACKLES (Mark, 24 Dec: "need some different tackle types"). Only for show: who wins the ball, the fouls and the cards are
-- the match's. Which one you see comes from where they are, how fast he's going and the side he comes from (tackleFor).
-- secs = how long; quick / up = seconds to go in and to get up again; way = how far he goes with it (his speed runs out by
-- this part of it). legs = {thigh, knee} for the leg he goes in with, then the other; arms = {forward (-), out, elbow} each;
-- lean, roll = degrees (roll x the side he's on); down = he goes to ground: tilt back this far, hips this low.
MatchDay.TACKLES={
	block={secs=.62,quick=.13,up=.26,way=.45,legs={{30,10},{-20,44}},arms={{8,42,-24},{8,42,-24}},lean=12},
	poke={secs=.6,quick=.13,up=.28,way=.5,legs={{60,3},{-26,40}},arms={{26,52,-14},{-34,30,-20}},lean=8},
	intercept={secs=.56,quick=.14,up=.28,way=.7,legs={{44,6},{-16,26}},arms={{14,64,-10},{-14,58,-12}},lean=3,roll=5},
	shoulder={secs=.6,quick=.14,up=.3,way=1.2,arms={{-8,8,-72},{-8,8,-72}},lean=9,roll=13},
	slide={secs=1.05,quick=.17,up=.4,way=.62,legs={{20,2},{36,124}},arms={{42,34,-12},{-30,58,-20}},roll=16,down={56,1.02}},
	last={secs=1.25,quick=.16,up=.44,way=.68,legs={{16,0},{34,128}},arms={{-20,128,-8},{-20,128,-8}},roll=8,down={64,.96}},
	miss={secs=1.3,quick=.17,up=.5,way=.6,legs={{20,2},{36,124}},arms={{30,62,-26},{-40,80,-16}},roll=-10,down={52,1.05}},
	lunge={secs=.8,quick=.14,up=.42,way=.5,legs={{64,2},{-30,46}},arms={{-20,84,-10},{20,70,-14}},lean=18},
	-- the man who loses it: over the leg, or knocked off his stride
	hurdle={secs=.46,quick=.14,up=.24,way=1.2,legs={{52,78},{-6,58}},arms={{-24,56,-40},{18,50,-40}},lean=10,hop=.55},
	rocked={secs=.55,quick=.12,up=.34,way=1.2,arms={{-10,60,-22},{10,48,-30}},lean=6,roll=-15},
	-- fouls: a handful of shirt, two hands in the back
	-- a HEADER: up off both feet, back arched, then over the ball as he meets it (nod = seconds in when he does)
	header={secs=.8,quick=.28,up=.36,way=1.1,legs={{-14,66},{-4,40}},arms={{-26,54,-44},{-26,54,-44}},hop=1.5,nod=.32},
	tend={secs=2.6,quick=.3,up=.4,way=1,legs={{88,88},{-4,86}},arms={{-52,6,-24},{-40,4,-30}},lean=24}, -- the physio, down on one knee
	pull={secs=.8,quick=.16,up=.3,way=1,arms={{-84,4,-6},{10,30,-40}},lean=-4},
	push={secs=.66,quick=.12,up=.3,way=1,arms={{-86,-4,-4},{-86,-4,-4}},lean=15},
}
-- ALIVE (Mark, 25 Dec: "smoother movement like this"): what the rest of him does. look = how far his head turns to the ball and how
-- far down it goes for one at his feet (degrees), lookRate = how quickly; stand = standing about: how far his hips sink, sway from foot to
-- foot, one foot in front, and seconds for a whole sway; alert = how far on to his toes he goes with the ball near him (0-1, alertFrom studs);
-- lead = his shoulders go into a turn first; kick = arms (forward, out), shoulders and hips as he hits it, settle = how gently the leg
-- comes back; trap = his first touch: thigh and knee of the foot that kills it, seconds before it arrives and after.
-- HEADERS (Mark, 25 Dec: "a proper jump, the ball off his head, defenders heading it clear too"). high = how far up a ball at his
-- forehead is when he's jumped (studs over its height on the grass), out = how far in front of him, chance = how many long balls in
-- open play are met with the head, cross = and how many crosses that end in a shot, near = he has to be this close to where it comes down, far = how far a header goes
MatchDay.HEADER={high=5.1,out=1.25,chance=.4,cross=.6,near=3.2,before=.32,far=32}
MatchDay.ALIVE={look=62,down=17,lookRate=7,stand={sink=.075,sway=.085,front=.12,secs=5.2},alert=.42,alertFrom=15,
	lead=3.2,kick={arm=46,out=34,twist=17,sink=.07},settle=9,trap={thigh=34,knee=30,before=.26,after=.1}}
-- THE KEEPER'S HANDS (Mark, 27 Dec: the ball "jumps to his stomach instead of staying in his hands"): tuck = how quickly his arms bring
-- a caught ball in to his chest (the ball goes with his gloves, never by itself); gather, drop = how quickly one on the grass comes up
-- into them, and goes down to his boot; reach = how far up his arms go for it (degrees: 180 = straight up, but then it's hidden in his
-- head), tips = how far past his palms it is at full stretch (studs)
MatchDay.HANDS={tuck=7,gather=10,drop=16,reach=130,tips=.4}
-- A TOP SCORER'S TRAIL (Mark, 27 Dec: "a red line" at his feet): only for a man with 50 goals for you (StickerServer: ownCeleb.trail), running at
-- their goal with the ball. pieces = how many bits it's made of, gap = how long each is, wide, up = off the grass, secs = how long it takes to
-- fade, clear = how see-through it is at its strongest, speed = how fast he has to be going, from = how far up the pitch (0 = halfway)
MatchDay.TRAIL={pieces=16,gap=.9,wide=1,up=.2,secs=.8,clear=.2,speed=6,from=0,colour={222,44,52}}
-- MEN'S SHADOWS (Mark, 27 Dec: "just a round blob"): wide = across him, ends = how far it goes on past his feet and head, x, z = which way
-- and how far it falls for every stud of him (the match view's own light), world = how much of that on the real pitch, shrink = for every stud he jumps
MatchDay.SHADE={wide=1.7,ends=1.2,x=.34,z=-.52,world=.4,shrink=.08}
MatchDay.SPACE=2.8 -- live play: men keep this far apart (studs, centre to centre), so bodies never overlap
-- ROOM (Mark, 25 Dec: "like a corner... all the players are all standing on top of each other"): set = the least between any two men when a
-- corner or free kick is laid out (men in a wall: wall), play = when the ball's in the box and everybody's running
MatchDay.ROOM={set=3.7,wall=2.1,play=3.3}
MatchDay.LONG_BALL=1.2 -- seconds a keeper's long ball is in the air
-- OFFSIDE AND DIVES (scene.offside, scene.dive). beyond = how far past the last defender he is when it's played (studs: 8 is over 3 yards),
-- apart = how far off the nearest man is when he dives. The rest are seconds; fast = FAST takes this much of them.
MatchDay.OFFSIDE={beyond=8,run=.9,fly=.95,flag=1.7,back=1.5,fast=.5}
MatchDay.DIVE={apart=7,run=.9,drop=.45,roll=1.5,wave=1.4,fast=.5}
-- CELEB_CAM: the goal celebration close-up. height = camera height, fov = zoom, closest = nearest it comes
-- in when every side is blocked, recheck = seconds between checks that nothing has walked in the way,
-- glide = how fast it moves to a new clear spot.
MatchDay.CELEB_CAM={height=7,fov=34,closest=6,recheck=.25,glide=4}
-- Shared with offline trajectory tests.
-- x, z: how much bigger the pitch is than the town's 100 by 64 (added to each half; nil = that size)
function MatchDay.shot(e,x,z)
	x,z=x or 0,z or 0
	local d=e.side=="home" and 1 or -1
	local flank=e.minute%2==1 and 1 or -1
	local from=pose(d*(17+x),-flank*(11+z*.5))
	local boot=pose(d*(35+x),flank*7)
	local target=V(d*((e.kind=="save" and 47 or 52)+x),e.kind=="goal" and 4.8 or 3,flank*(e.kind=="miss" and 10 or e.kind=="goal" and 4.7 or 3.35))
	return from,boot,target,d
end
-- EVENING KICK OFF (Mark, 24 Dec: closer to the promo picture). Every 3D match is played under an evening sky, still bright
-- enough to see everybody. No floodlights at the ground: golden sunset. Floodlights bought: whiter light and a deeper sky.
-- sky = from the horizon up; the last one is also the background. dim = how dark it gets off the pitch (0-1).
MatchDay.EVENING={
	sunset={ambient={158,152,170},light={255,232,192},dim=.16,grass={1.42,1.5,1.12},ground={1.1,1.12,.85},land={78,122,60},haze={255,168,128},
		sky={{255,196,104},{255,152,92},{236,104,108},{170,76,128},{104,62,132},{58,50,112}}},
	floodlit={ambient={142,150,184},light={255,250,232},dim=.34,grass={1.25,1.5,1.2},ground={.72,.86,.82},land={48,92,62},haze={196,120,190},
		sky={{246,132,96},{206,88,122},{132,66,140},{74,52,124},{38,40,96},{22,28,70}}},
}
-- FRAME RATE (Mark: "make sure the changes don't mess with the frames and speed"): what's only worth drawing while the bus pulls in.
-- After that these are outside, behind a wall or too small to see from the pitch, so they're taken away for the rest of the match.
MatchDay.OUTSIDE={}
for name in ([[Coach RoadPaint Pavement EntrancePath PathEdge GateBar GateTip GateRail GateFoot GateBand Lantern LanternCap WallCap WallBall WallRail WallBar
	WallPier LampFoot LampHat LampPost LampGlobe EntranceInitial EntranceCrest GateDisc SignHanger GatePanel GateRoundel GateLatch GateBanner FlowerTub FlowerLeaves Flower Window WindowFrame BackBand BackStripe Cone PracticeLine PracticeBar PracticePost Training
	Burger BurgerTop Seed Awning Van VanStripe VanRoof Cab Headlight Hub Wheel Windshield Hatch Menu ServingWindow Counter TeaBoard TeaAwning TeaGable Chimney
	ChimneyPot ShopAwning ShopFoot ParapetCap Display Replica Sleeves Collar StoreSign Honours Plinth Stem Cup]]):gmatch("%S+") do MatchDay.OUTSIDE[name]=true end
-- The evening round the match view's own ground: the sky, the town behind, darker surroundings, greener grass and
-- people standing at the rail where there's no stand. Parts only (a ViewportFrame draws no lights, sky or SurfaceGuis), all still.
function MatchDay.dusk(stadium,evening,o)
	local lite=o.lite
	local function part(name,size,cf,c,neon,clear)
		local p=Instance.new("Part")
		p.Name=name
		p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
		p.Material=neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.Size=size p.CFrame=cf p.Color=c p.Transparency=clear or 0
		p.Parent=stadium
		return p
	end
	local rng=1
	local function random() rng=(rng*48271)%2147483647 return rng/2147483647 end -- (the same evening every time)
	-- what's there already
	local g,dim=evening.grass,1-evening.dim
	local terraces={}
	local OFF={Tree=true,Canopy=true,Trunk=true,Street=true,Pavement=true,Forecourt=true,Fence=true,FencePost=true,Training=true}
	for _,p in ipairs(stadium:GetChildren()) do
		local n=p.Name
		if n=="Pitch" or n=="Runoff" then
			local k=n=="Runoff" and (1+dim)/2 or 1
			if n=="Pitch" then -- a pool of light: brightest in the middle, going off towards the corners
				local at=p.CFrame.Position
				local d=(at.X/(50+o.GX))^2*.5+(at.Z/(32+o.GZ))^2*.5
				k=1.1-.2*math.min(1,d)
			end
			p.Color=Color3.new(math.min(1,p.Color.R*g[1]*k),math.min(1,p.Color.G*g[2]*k),math.min(1,p.Color.B*g[3]*k))
		elseif n=="Ground" then -- (Roblox's Grass draws about a third darker than its colour, so both greens are written brighter)
			local k=evening.ground
			p.Color=Color3.new(math.min(1,p.Color.R*k[1]),math.min(1,p.Color.G*k[2]),math.min(1,p.Color.B*k[3]))
		elseif n=="GroundBlades" then -- (they get darker with it, or the light ones stand out like specks)
			local k,blades=evening.ground,p:FindFirstChild("Grass")
			if blades then blades.Color3=Color3.new(k[1]*dim,math.min(1,k[2]*dim),k[3]*dim) end
		elseif OFF[n] then p.Color=Color3.new(p.Color.R*dim*.9,p.Color.G*dim*.86,math.min(1,p.Color.B*dim*1.12))
		elseif n=="SuiteGlass" then p.Color=C(255,214,132) p.Material=Enum.Material.Neon -- lights on in the boxes
		elseif n=="Terrace" then terraces[#terraces+1]=p
		elseif n=="FloodlightLamp" then p.Color=C(255,253,240) end
	end
	local sky=evening.sky
	local function skyAt(u) -- 0 = horizon, 1 = the top
		local x=math.clamp(u,0,1)*(#sky-1)
		local i=math.min(#sky-1,math.floor(x)+1)
		local a,b,f=sky[i],sky[i+1],x-(i-1)
		return Color3.fromRGB(a[1]+(b[1]-a[1])*f,a[2]+(b[2]-a[2])*f,a[3]+(b[3]-a[3])*f)
	end
	-- the land goes on to the horizon, then the sky in bands all round. Plain, not Neon: in a ViewportFrame Neon is pushed up to full
	-- brightness (132,66,140 came out 250,60,255: a hot pink sky), and plain comes out as the colour it's given, whichever way it faces
	-- OUT: the town and the sky stand clear of the whole ground, corners too (Mark, 25 Dec: "it's bleeding into the pitch")
	local OUT=math.max(0,(90+o.GX+82+o.GZ)/math.sqrt(2)+6-150)
	local FAR,sides,bands=280+OUT,8,lite and 4 or 8
	local up=FAR/280
	part("Land",V(FAR*2.2,1,FAR*2.2),CF(0,-.1,0),rgb(evening.land))
	local wide=2*FAR*math.tan(math.pi/sides)+4
	for b=1,bands do
		local low,high=-1+(b-1)*108*up/bands,-1+b*108*up/bands
		local c=skyAt((b-.5)/bands)
		for k=1,sides do
			local a=(k-1)*2*math.pi/sides
			part("Sky",V(wide,high-low+.4,1),CFrame.Angles(0,a,0)*CF(0,(low+high)/2,-FAR),c)
		end
	end
	-- the town at dusk: dark roofs against the glow, a few windows lit
	local dark=skyAt(.62)
	for k=1,sides do -- a low row of roofs all round, just past the ground, so there's no bare land in front of the town
		part("Town",V(2*(150+OUT)*math.tan(math.pi/sides)+3,10*up,3),CFrame.Angles(0,(k-1)*2*math.pi/sides,0)*CF(0,5*up-.5,-150-OUT),Color3.new(dark.R*.34,dark.G*.4,dark.B*.44))
	end
	for k=1,lite and 14 or 22 do
		local a=(k+random()*.6)*2*math.pi/(lite and 14 or 22)
		local w,h,far=(20+random()*24)*up,(15+random()*17)*up,190+OUT+random()*40
		local cf=CFrame.Angles(0,a,0)*CF(0,h/2,-far)
		part("Town",V(w,h,8),cf,Color3.new(dark.R*.42,dark.G*.42,dark.B*.5))
		for i=1,lite and k%2 or 1+k%2 do
			part("TownWindow",V(1.6,1.9,.3),cf*CF((i-2)*w*.27+random()*2,h*(.08+random()*.2),4.2),C(255,206,112),true)
		end
	end
	-- (no glow round the lamps: a see-through ball shows as a hard ring in a ViewportFrame. The lamps are Neon: bright enough)
	-- people at the rail wherever there's no stand: more of them the better your side (as the seats)
	local seats=stadium:GetAttribute("Capacity") or 0
	local full=seats>0 and (stadium:GetAttribute("Attendance") or 0)/seats or .5
	local club,trim=C(214,60,60),C(245,245,245)
	if o.kit then club=rgb(o.kit.shirt) trim=rgb(o.kit.trim) end
	local SKIN={C(147,86,52),C(240,176,113),C(97,55,36),C(211,139,88)}
	local HAIR={C(39,27,28),C(92,58,34),C(176,110,52),C(222,190,120)}
	local COAT={club,club,trim,C(44,52,84),C(84,60,96)}
	local n=0
	local function stand(x,z,yaw)
		for _,t in ipairs(terraces) do
			local d=t.CFrame.Position
			if math.abs(d.X-x)<t.Size.X/2+2.4 and math.abs(d.Z-z)<t.Size.Z/2+2.4 then return end
		end
		if random()>.38+full*.6 then return end
		n+=1
		local at=CF(x+(random()-.5)*.9,0,z+(random()-.5)*.9)*CFrame.Angles(0,yaw+(random()-.5)*.5,0)
		local cheer=not lite and n%6==0 -- (only these move, and none on a phone: every part moved costs)
		local h=.9+random()*.2
		local function bit(name,w,t,d,y,c,look,mesh,x,z) -- (look, mesh: the players' own shapes, as the fans in the seats)
			local p=part(cheer and "Cheer"..name or "Supporter",V(w,t,d),at*CF(x or 0,y*h,z or 0),c)
			p:SetAttribute("Seat",at.Position) p:SetAttribute("Visitors",false)
			if o.people and look then o.people.dressAs(p,look,mesh,true) end
		end
		local coat=COAT[1+math.floor(random()*5)]
		if o.people and not lite then -- a shirt and trousers (a phone keeps the one long coat)
			bit("Shirt",1.7,1.75,1.1,3.55,coat,"torso",{1.7,1.85,1.04})
			bit("Trousers",1.4,1.9,1,1.75,C(34,42,66),"shorts",{1.42,2.1,.95})
			for i=-1,1,2 do bit("Sleeve",.55,1.6,.6,3.5,coat,"arm",{.66,1.9,.78},i*1.08) end -- arms and eyes too: goals are celebrated right beside them
			bit("Eyes",.8,.36,.07,5.13,C(16,16,20),"eyes",{.8,.36,.07},0,-.64)
		else bit("Shirt",1.7,3.5,1.1,2.7,coat) end
		bit("Head",1.25,1.25,1.25,5.05,SKIN[1+math.floor(random()*4)],"head",{1.46,1.43,1.36})
		if not lite then
			local hair=HAIR[1+math.floor(random()*4)]
			if o.people then bit("Hair",1.35,.9,1.35,5.23,hair,"hair_buzz",{1.56,1.19,1.42}) else bit("Hair",1.35,.5,1.35,5.75,hair) end
		end
	end
	local gap=(lite and 4.6 or 3)*math.max(1,(50+o.GX)/67) -- (as many of them as before, further apart: each one costs)
	for x=-(50+o.GX),50+o.GX,gap do stand(x,-(37.6+o.GZ),math.pi) if not lite and n%2==0 then stand(x+1.3,-(40+o.GZ),math.pi) end end
	for _,side in ipairs({-1,1}) do
		for z=-(30+o.GZ),30+o.GZ,gap do stand(side*(60.4+o.GX),z,side*math.pi/2) if not lite and n%2==0 then stand(side*(62.8+o.GX),z+1.3,side*math.pi/2) end end
	end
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
	local evening
	view.Name=world and "LivePitchMatch" or "MatchDay"
	local cam=Instance.new("Camera")
	cam.FieldOfView=42
	if world then
		view.Parent=parent
	else
	view.Position=UDim2.fromOffset(layout[1],layout[2])
	view.Size=UDim2.fromOffset(layout[3],layout[4])
	local levels=(result.stadium or {}).levels or (result.state or {}).ground or {}
	evening=(levels.lights or 0)>0 and MatchDay.EVENING.floodlit or MatchDay.EVENING.sunset
	view.BackgroundColor3=rgb(evening.sky[#evening.sky])
	view.Ambient=rgb(evening.ambient)
	view.LightColor=rgb(evening.light)
	view.LightDirection=V(.34,-1,-.52)
	-- a soft glow along the top of the picture (the play camera looks down, so the sky itself is mostly out of shot)
	local haze=Instance.new("Frame")
	haze.Name="EveningGlow"
	haze.BackgroundColor3=rgb(evening.haze)
	haze.BorderSizePixel=0
	haze.ZIndex=view.ZIndex
	haze.Size=UDim2.fromScale(1,.42)
	local fade=Instance.new("UIGradient")
	fade.Rotation=90
	fade.Transparency=NumberSequence.new(.82,1)
	fade.Parent=haze
	haze.Parent=view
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
 -- GX, GZ: how much further out the goal line and the touchline are than on the town's pitch (50 and 32). KX, KZ: the same
 -- as a scale, for places in between. The real ground (WATCH ON PITCH) is still the town's size.
 local GX=not world and builder.MATCH_LENGTH and builder.MATCH_LENGTH/2-50 or 0
 local GZ=not world and builder.MATCH_WIDTH and builder.MATCH_WIDTH/2-32 or 0
 local KX,KZ=1+GX/50,1+GZ/32
 -- PEN, FREE: how far out penalties and free kicks are taken. SHAPE: the teams' shape on the big pitch: how much longer and wider
 -- than on the town's, and how much of the way it goes with the ball (they stay together near the ball, not spread to the edges)
 local PEN,FREE=GX>0 and 19 or 15,GX>0 and 48 or 24
 -- WALL: how far the wall stands off a free kick: 10 yards at this pitch's own scale (Mark, 25 Dec: "it isn't always 10 yards back"). It was 7 studs, about 3 yards.
 local WALL=GX>0 and 22 or 9
 -- BOX: how deep the penalty area is (StadiumBuilder draws it)
 local BOX=GX>0 and 28 or 16
 local SHAPE=GX>0 and {1.75,3,.62,.35} or {KX,KZ,.43,.23}
 -- the goal: from the middle to a post, the height of the bar, how deep the net is (the big pitch has bigger goals)
 local HALF,TOP,DEEP=6,7.4,3
 if GX>0 and builder.goal then HALF,TOP,DEEP=builder.goal(true) TOP+=1.4 end
 local CZ=math.min(GZ,11) -- the cameras stay as near as they were: a bigger pitch mustn't make smaller men
 if world then stadium=Instance.new("Model") else
 local s=result.state
 local v=result.stadium or {levels=s.ground,clubName=result.home,kit=result.homeKit,record=s.record,
  ownerName="FCG",rating=result.strength,seats=result.seats,pitch=s.style.pitch}
 local away=v.theirs==true -- AWAY GAME at a computer club: their ground, colours, badge and fans; ours are in the visitors' bay
 local design=not away and (v.crest and Badge.decode(v.crest) or result.homeCrest) or nil
 -- SurfaceGuis don't draw in a ViewportFrame, so the badge here is finer blocks (24 a side,
 -- no lettering, like the small GUI badges) rather than the world's SurfaceGui badge
 local fine=design and Data.style(design)
 if fine then fine.lettering=1 end
 stadium=builder.build(view,V(),v.levels,{clubName=v.clubName,kit=v.kit,record=v.record,ownerName=v.ownerName,
  rating=v.rating,seats=v.seats,pitch=v.pitch,venue=v.venue,crest=v.crest,variant=v.variant,viewport=true,big=true,lite=layout.phone==true,
  straight=result.first==true and not result.watch and not result.duel,
  crestRects=fine and Badge.rects(fine,24),crestSamples=24,
  awayClub=not result.challenge and not away and result.away or nil, -- their flags and banner in the away bay
  matchAway=((result.challenge or away) and result.homeKit or result.awayKit).shirt,
  matchAwayTrim=((result.challenge or away) and result.homeKit or result.awayKit).trim})
 end
	if evening then MatchDay.dusk(stadium,evening,{GX=GX,GZ=GZ,lite=layout.phone==true,people=cardOk and CardPlayer.dressAs and CardPlayer.shapes() and CardPlayer or nil,kit=result.stadium and result.stadium.kit or result.homeKit}) end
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
	banner.Parent=nil -- (not shown: the score bar sits right on top of it, on phones and computers)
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
		Tongue=true,Smile=true,Dimple=true,Crown=true,Nape=true,Temple=true,Lock=true,Bun=true,Fringe=true,Headband=true,
		Cheek=true,Ear=true,Nose=true,Freckle=true}
	local LIMB={Sleeve="arm",Cuff="arm",Captain="arm",Arm="fore",Hand="fore",Tape="fore",Glove="fore",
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
	local TINY={Glint=true,Stud=true,Tongue=true,Dimple=true,Sole=true}
	local function cardMan(a,kit,crest,shirtNumber)
		-- keeperKit too: for a keeper, kit IS his keeper kit (without it CardPlayer put every keeper in its green)
		local entry={key=a.name,player={name=a.name,look=a.look or "",pos="MID"},club={kit=kit,keeperKit=kit}}
		local ok,look=pcall(CardPlayer.resolve,entry,{pose="stand",ball=false,match=true,keeper=a.line=="GK",
			side=1,crest=crest,crestSamples=crest and 6 or nil})
		if not ok or type(look)~="table" then return nil end
		local made={}
		local okGeo=pcall(CardPlayer.geometry,look,function(name,cf,size,c,round,shape,real)
			if TINY[name] then return end
			local p=Instance.new("Part")
			p.Name=name
			p.Anchored=true
			p.CanCollide=false
			p.CanQuery=false
			p.CanTouch=false
			p.CastShadow=false
			p.Material=Enum.Material.SmoothPlastic
			CardPlayer.shape(p,round,size)
			if shape then CardPlayer.dress(p,shape,real) end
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
		local rig={root=root,w=w,L=1.04,parts={},body=seg("Body"),head=seg("Head"),arms={seg("Arm"),seg("Arm")},fores={seg("Forearm"),seg("Forearm")},
			legs={seg("Thigh"),seg("Thigh")},calves={seg("Calf"),seg("Calf")},boots={},bootAt={}}
		local limb=0
		for _,r in ipairs(made) do
			if r[2]=="Sleeve" then limb=math.min(2,limb+1) end
			local group=HEAD[r[2]] and "head" or (limb>0 and LIMB[r[2]]) or "body"
			local seat=({arm=rig.arms,fore=rig.fores,hip=rig.legs,calf=rig.calves})[group]
			r[1].Parent=seat and seat[limb] or group=="head" and rig.head or rig.body
			if r[2]=="Sock" then rig.L=r[1].Size.Y end
			if r[2]=="Boot" then rig.boots[limb]=r[1] r[1].Parent=root if look.shapes then rig.bootAt[limb]=(rest[limb].calf*CF(0,-rig.L,.16)):Inverse()*r[1].CFrame end end -- (his foot stays flat on the grass while the leg goes over it)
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
				p.CFrame=rest.body*CF(-r[1],r[2]+.05,look.shapes and -.452 or -CardPlayer.BODY_DEPTH/2-.012)
				p.Color=ink
				p.Parent=rig.body
				table.insert(rig.parts,p)
			end
		end
		-- each piece turns about its own joint
		rig.body.WorldPivot=rest.body
		rig.head.WorldPivot=rest.head
		for k=1,2 do
			rig.arms[k].WorldPivot=rest[k].arm
			rig.fores[k].WorldPivot=rest[k].fore
			rig.legs[k].WorldPivot=rest[k].hip
			rig.calves[k].WorldPivot=rest[k].calf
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
	-- SHADOWS: a flat dark disc under every man and the ball. Most of what makes them look planted on the grass.
	local MV=MatchDay.MOVE
	if GX>0 then local own=table.clone(MV) for k,v in pairs(MV.match) do own[k]=v end MV=own end
	local function shadow(size)
		if MV.shadow<=0 then return nil end
		local p=part("Shadow",.03,size,size,C(8,20,14))
		p.Shape=Enum.PartType.Cylinder
		p.CastShadow=false
		p.Transparency=1-MV.shadow
		return {part=p,size=size,k=1}
	end
	-- x, z = where he is; up = how far off the grass: the shadow stays down and shrinks a little
	-- a man's (o.long): one dark oval from his feet to where the light throws his head, so it goes with his stride, his lean, a fall
	-- or a dive. p = between his boots, head = where his head is (nil: he's standing up there)
	local function placeShadow(o,p,up,head)
		if not o then return end
		if o.long then
			local S=MatchDay.SHADE
			local lx,lz=S.x,S.z
			if world then lx,lz=lx*S.world,lz*S.world end
			local k=math.clamp(math.floor((1-up*S.shrink)*20+.5)/20,.45,1)
			local fy=head and math.max(0,p.Y-1.75) or up
			local hy=head and math.max(0,head.Y-1.5) or up+4.4
			local top=head or p
			local fx,fz=p.X+lx*fy,p.Z+lz*fy
			local hx,hz=top.X+lx*hy,top.Z+lz*hy
			local dx,dz=hx-fx,hz-fz
			local long=(math.min(math.sqrt(dx*dx+dz*dz),5.5)+S.ends)*k
			if k~=o.k or math.abs(long-(o.was or 0))>.1 then o.k,o.was=k,long o.part.Size=V(S.wide*k,.06,long) end -- (not for every wee bob of his head)
			local cf=CF((fx+hx)/2,1.525+(o.high or 0),(fz+hz)/2)*CFrame.Angles(0,math.atan2(dx,dz),0)
			o.part.CFrame=world and world*cf or cf
			return
		end
		local k=math.clamp(math.floor((1-up*.055)*20+.5)/20,.45,1)
		if k~=o.k then o.k=k o.part.Size=V(.03,o.size*k,o.size*k) end
		local cf=CF(p.X,1.525+(o.high or 0),p.Z)*CFrame.Angles(0,0,math.pi/2)
		o.part.CFrame=world and world*cf or cf
	end
	local function actor(name,shirt,shorts,look,start,base,side,line,kit,crest,shirtNumber)
		local a={name=name,p=start,base=base,kick=base,side=side,line=line,limbs={},look=look,kit=kit,crest=crest,shirtNumber=shirtNumber}
		a.phase,a.v=math.random(),V() -- where he is in his stride (0 to 1), and how fast he's going
		a.shadow=shadow(MV.manShadow)
		if a.shadow then -- (a ball stretched flat: an oval. The same one piece a man as the old disc)
			a.shadow.long=true
			a.shadow.part.Shape=Enum.PartType.Block
			local oval=Instance.new("SpecialMesh")
			oval.MeshType=Enum.MeshType.Sphere
			oval.Parent=a.shadow.part
		end
		if a.shadow then a.shadow.high=(#actors%8)*.004 end -- (two shadows that cross never share a plane: that flickers)
		-- (the referee too since 24 Dec: he was the only one still made the old way, so he ran differently. His arm goes up with a.signal)
		if cardMen and kit and line~="BENCH" then a.card=cardMan(a,kit,crest,shirtNumber) end
		if a.card then
			a.body=a.card.jersey
			tagKit(a)
			table.insert(actors,a)
			return a
		end
		local skin=C(247,185,126)
		if look:find("dark skin") then skin=C(108,60,41) elseif look:find("brown skin") then skin=C(164,94,48) end
		local hair=look:find("blond") and C(243,197,92) or look:find("ginger") and C(176,66,27) or C(39,27,28)
		-- ROUND ON PHONES TOO (Mark, 23 Dec: "round off the rest of the body not just the heads"): the same skin, hair and boots as
		-- his card, soft limbs, a rounded shirt, eyes and a mop of hair, in a dozen pieces more than the old blocks
		local boots=C(26,29,43)
		local lookOk,own=pcall(function() return CardPlayer.resolve({key=name,player={name=name,look=look,pos="MID"},club={kit={}}}) end)
		lookOk=lookOk and type(own)=="table" and CardPlayer.SKIN~=nil
		local sculpted=lookOk and own.shapes~=nil and kit~=nil and line~="BENCH" -- every sculpted shape is uploaded (PlayerShapes)
		if lookOk then
			local function tint(v,palette) v=type(v)=="table" and v or palette[v] return v and C(v[1],v[2],v[3]) end
			skin=tint(own.skin,CardPlayer.SKIN) or skin
			hair=tint(own.hair,CardPlayer.HAIR) or hair
			if line~="REF" and line~="BENCH" then boots=tint(own.boots,{}) or boots end
		end
		if kit and kit.boots then boots=rgb(kit.boots) end -- your team: black, or the pair you bought (Data.strip)
		local function soft(p,round) if lookOk and not sculpted then CardPlayer.shape(p,round,p.Size) end return p end
		a.body=part(name,1.76,1.78,lookOk and not sculpted and .8 or 1.04,shirt)
		a.head=soft(part("Head",1.4,1.36,1.34,skin),"cap")
		a.short=part("Shorts",1.73,.65,1.05,shorts)
		if not look:find("shaved") and not look:find("bald") then a.hair=part("Hair",1.43,look:find("curly") and .72 or .43,1.38,hair) soft(a.hair,"cap") end
		a.extra={} -- the pieces that go with his body and head: {part, where}
		if lookOk and not sculpted then
			local function add(p,cf,round) soft(p,round) table.insert(a.extra,{p,cf}) end
			add(part("Shirt",1.52,1.778,1.04,shirt),CF(0,2.8,0))
			for _,x in ipairs({-1,1}) do
				for _,z in ipairs({-1,1}) do
					add(part("Shirt",1.779,.24,.24,shirt),CF(x*.76,2.8,z*.4)*CFrame.Angles(0,0,math.rad(90)),"post")
				end
				add(part("Eye",.17,.34,.1,C(17,19,36)),CF(x*.25,4.34,-.65),"egg")
			end
			if a.hair then
				add(part("Nape",1.3,.75,.4,hair),CF(0,4.62,.5))
				for i=-1,1 do add(part("Fringe",.6,.62,.72,hair:Lerp(C(255,255,255),.07*(i+1))),CF(i*.42,5.08,-.4)*CFrame.Angles(math.rad(-16),0,math.rad(-i*14-16)),"egg") end
			end
		end
		for _,d in ipairs({-1,1}) do
			local bare=line=="BENCH" -- (long sleeves and trousers)
			a.limbs[d]={part("Sleeve",.66,.96,.8,kit and rgb(kit.sleeves or kit.shirt) or shirt),part("Sock",.66,.84,.76,kit and rgb(kit.socks or kit.shirt) or shirt),part("Boot",.72,.45,1.14,boots),
				part("Forearm",.6,.96,.66,bare and shirt or skin),part("Thigh",.76,.86,.84,shorts)}
			for _,p in ipairs(a.limbs[d]) do soft(p,"cap") end
		end
		if sculpted then
			local f=CardPlayer.features(name,look)
			-- the rounded player's head and hair (the shapes face +Z, he faces -Z), and soft edges on the rest of him
			a.turned=CFrame.Angles(0,math.pi,0)
			local function piece(n,shape,c,out,tall)
				out,tall=out or 0,tall or 1
				local m,k=f.shapes[shape],.92
				local size=V(m.s[1]*k,m.s[2]*k*tall,m.s[3]*k)
				local p=part(n,size.X,size.Y,size.Z,rgb(c))
				CardPlayer.dress(p,shape,size)
				table.insert(a.extra,{p,CF(0,4.34,0)*a.turned*CF(m.c[1]*k,m.c[2]*k,m.c[3]*k+out)})
			end
			local h=f.shapes.head
			CardPlayer.dress(a.head,"head",V(h.s[1]*.92,h.s[2]*.92,h.s[3]*.92))
			a.headAt=CF(0,4.34,0)*a.turned*CF(h.c[1]*.92,h.c[2]*.92,h.c[3]*.92)
			CardPlayer.dress(a.body,"torso",a.body.Size)
			piece("Eye","eyes",{17,19,36})
			piece("Brow",f.face=="smile" and "brow_up" or "brow_cross",f.brow,.08,1.4)
			if f.face=="focus" then piece("Mouth","smirk",{70,24,28}) else piece("Mouth","mouth",{84,20,30}) piece("Teeth","teeth",{255,255,251}) end
			if f.beard=="full" then piece("Beard","beard",f.dim,.05) end
			if a.hair then a.hair:Destroy() a.hair=nil end
			if f.style=="shaved" then piece("Lock","hair_buzz",{f.skin[1]*.5,f.skin[2]*.5,f.skin[3]*.5})
			elseif f.style~="bald" then piece("Lock",f.shapes["hair_"..f.style] and "hair_"..f.style or "hair_short",f.hair) end
			for _,l in pairs(a.limbs) do for i,shape in ipairs({"sleeve","sock","sleeve","sleeve","shorts"}) do CardPlayer.dress(l[i],shape,l[i].Size) end end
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
		hold(a.head,a.headAt or CF(0,4.3,0))
		if a.hair then hold(a.hair,CF(0,4.93,0)) end
		for _,l in ipairs(a.extra) do hold(l[1],l[2]) end
		for _,d in ipairs(a.decals or {}) do hold(d[1],CF(0,2.8,0)*d[2]) end
		rig.WorldPivot=CF()
		rig.Parent=view
		a.rig=rig
		table.insert(actors,a)
		return a
	end
 local function spread(p,line)
  if line=="GK" then return pose(p.X+(p.X>0 and GX or -GX),p.Z) end
  if line=="KO" then return pose(p.X,p.Z*math.min(KZ,1.9)) end
  return pose(p.X*SHAPE[1],p.Z*SHAPE[2])
 end
 local function team(xi,dir,kit,keeperKit,style)
  local totals,counts={},{}
  local crest=style and Badge.rects(style,6)
  local defaultKeeper={shirt={255,123,34},trim={26,34,54},shorts={26,34,54},pattern="plain"}
  for _,p in ipairs(xi) do totals[p.line]=(totals[p.line] or 0)+1 end
  for i,p in ipairs(xi) do
   counts[p.line]=(counts[p.line] or 0)+1
   local selected=p.line=="GK" and (keeperKit or defaultKeeper) or kit
   actor(p.name,rgb(selected.shirt),rgb(selected.shorts),p.look or "",pose(-dir*2,34+GZ+(i-1)*2.5),
    spread(field(dir,p.line,totals[p.line],counts[p.line]),p.line),dir,p.line,selected,crest,p.shirtNumber)
   actors[#actors].kick=spread(kickSpot(dir,p.line,totals[p.line],counts[p.line]),p.line=='FWD' and 'KO' or p.line)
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
	local REF_KIT={shirt={38,40,46},sleeves={38,40,46},trim={240,240,240},shorts={16,17,22},socks={16,17,22},boots={26,29,43},pattern="plain"}
	local ref=actor("Referee",C(38,40,46),C(16,17,22),refLook,pose(0,31+GZ),pose(-3,-9),0,"REF",REF_KIT) -- charcoal (GPT's ref look), so a yellow card shows
	for _,d in ipairs(simple and {} or {-1,1}) do
		for i=0,3 do
			local spot=pose(d*(16+i*3),(i==0 and 32 or 33.6)+GZ)
			local kit=d==1 and result.homeKit or result.awayKit
   local crest=d==1 and result.homeCrest or result.awayCrest
   if i==0 then actor("Manager",C(36,38,55),C(32,38,60),"",spot,spot,d,"BENCH")
   else actor("Sub",rgb(kit.shirt),rgb(kit.shorts),"",spot,spot,d,"BENCH",kit,crest and Badge.rects(crest,6)) end
		end
	end
	local ball=part("MatchBall",1.42,1.42,1.42,C(255,251,219))
	ball.Shape=Enum.PartType.Ball
	do
		-- the ball's spot is kept on the pitch (as everywhere below); on the real pitch (world) the part itself is put at
		-- world * spot. Its shadow goes with it wherever it's put.
		local real,here=ball,CF()
		local under=shadow(MV.ballShadow)
		if under then under.high=.036 end
		-- dark panels, so you can see it roll
		local panels={}
		if cardOk and CardPlayer.ballReady then CardPlayer.dress(real,"football",V(1.46,1.46,1.46)) -- (the real football: CardPlayer.BALL)
		else
			for _,v in ipairs({{0,0},{180,0},{63,0},{63,72},{63,144},{63,216},{63,288},{117,36},{117,108},{117,180},{117,252},{117,324}}) do
				local p=part("BallPanel",.42,.1,.42,C(24,28,40))
				p.CastShadow=false
				table.insert(panels,{p,CFrame.Angles(0,math.rad(v[2]),0)*CFrame.Angles(math.rad(v[1]),0,0)*CF(0,.655,0)*CFrame.Angles(0,math.rad(45),0)})
			end
		end
		ball=setmetatable({},{__index=function(_,k) if k=="CFrame" then return here end if k=="Position" then return here.Position end return real[k] end,
			__newindex=function(_,k,x)
				if k=="CFrame" then
					here=x
					if world then real.CFrame=world*x else real.CFrame=x end
					for _,b in ipairs(panels) do b[1].CFrame=real.CFrame*b[2] end
					if under then local p=x.Position placeShadow(under,p,math.max(0,p.Y-2.2)) end
				else real[k]=x end
			end})
	end
	-- busy > 0 while a scripted moment (walk-out, a shot, your save) is being acted out;
	-- the live TV play below waits for it to finish
	local busy=0
	local pos=pose(0,0) -- where the ball is
	local SM=MatchDay.SMOOTH
	local cut={view="TV",at=0}
	-- his shadow, from where his boots and his head have just been drawn
	function cut.shade(a,drawn)
		if not a.shadow then return end
		local c=a.card
		local one=c and c.boots[1] or not c and a.limbs[1] and a.limbs[1][3]
		local two=c and c.boots[2] or not c and a.limbs[-1] and a.limbs[-1][3]
		local head=(c and c.head.WorldPivot or a.head.CFrame).Position
		local feet=one and two and one.CFrame.Position:Lerp(two.CFrame.Position,.5) or world and world*drawn or drawn
		if world then head,feet=world:PointToObjectSpace(head),world:PointToObjectSpace(feet) end
		placeShadow(a.shadow,feet,math.max(0,drawn.Y-1.5),head)
	end
	-- THE KEEPER'S HANDS: where a ball held between his two gloves is, as he's drawn now (on the pitch, like everything here)
	function cut.hands(a)
		local l,r
		local tips=MatchDay.HANDS.tips*(a.stretch or 0)
		if a.card then l,r=a.card.fores[1].WorldPivot*V(0,-.85-tips,0),a.card.fores[2].WorldPivot*V(0,-.85-tips,0)
		else l,r=a.limbs[1][4].CFrame*V(0,-.4-tips,0),a.limbs[-1][4].CFrame*V(0,-.4-tips,0) end
		local p=l:Lerp(r,.5)
		return world and world:PointToObjectSpace(p) or p
	end
	-- a ball he's going to catch bends in to his gloves: u = 0 as it's hit, 1 as he has it
	function cut.take(a,u)
		if u>0 then ball.CFrame=CF(ball.Position:Lerp(cut.hands(a),math.min(1,u)^3)) end
	end
	-- his arms: how far they're holding it at his chest, and how far they're stretched out for it (a dive, or a.high = straight up). a.tuck
	-- goes from 0 to 1 once he has it, so they bring it in
	function cut.arms(a,dive)
		local tuck=math.clamp(a.tuck or 0,0,1)
		a.stretch=math.max(dive and math.min(1,math.abs(dive)*1.6) or 0,a.high or 0)*(1-tuck)
		return 1-(1-tuck)^3,a.stretch
	end
	-- A TOP SCORER'S TRAIL (MatchDay.TRAIL). result.topScorers = { [name] = true }, from the server. Trails don't draw in a ViewportFrame, so
	-- it's a few flat pieces laid behind his heels one after another; each comes up softly and fades away.
	cut.hot=type(result.topScorers)=="table" and next(result.topScorers)~=nil and result.topScorers or nil
	function cut.trail(a,t) -- a = the man running with the ball (or nil)
		if not cut.hot then return end
		local K,T=MatchDay.TRAIL,cut.ribbon
		if not (a and a.side==1 and a.shown and a.yaw and a.line~="GK" and cut.hot[a.name] and (a.speed or 0)>K.speed and a.shown.X>K.from and not a.fall and not a.act) then
			if T then T.man=nil end
			return
		end
		if not T then
			T={at=1,list={}}
			for i=1,K.pieces do
				local p=part("GoalTrail",K.wide,.04,K.gap,rgb(K.colour))
				p.CastShadow=false
				p.Transparency=1
				T.list[i]={part=p}
			end
			cut.ribbon=T
		end
		local heel=V(a.shown.X+math.sin(a.yaw)*.6,1.5+K.up,a.shown.Z+math.cos(a.yaw)*.6)
		local far=T.last and (heel-T.last).Magnitude or 99
		if T.man~=a or far>4 then T.man,T.last=a,heel return end
		if far<K.gap then return end
		local s=T.list[T.at]
		T.at=T.at%#T.list+1
		local cf=CFrame.lookAt(T.last:Lerp(heel,.5),heel)
		s.part.Size=V(K.wide,.04,far)
		s.part.CFrame=world and world*cf or cf
		s.t,s.man,s.at=t,a,heel
		T.last=heel
	end
	function cut.fade(t)
		local K=MatchDay.TRAIL
		for _,s in ipairs(cut.ribbon.list) do
			if s.t then
				local age=t-s.t
				if age>=K.secs or not s.man.shown or (s.man.shown-s.at).Magnitude>13 then s.t=nil s.part.Transparency=1 -- (13: the picture has cut and he's somewhere else)
				else s.part.Transparency=1-(1-K.clear)*math.clamp(age/.09,0,1)*(1-age/K.secs) end
			end
		end
	end
	-- INJURED (Mark, 25 Dec: "need to stand out more", 27 Dec: "make it tame"): a sticking plaster floats over his head and there's a
	-- bandage round his bad leg, until he's taken off. No blood, nothing bent the wrong way.
	function cut.mend(a)
		local m=a.mended
		if not a.hurt or a.line=="BENCH" then
			if m then for _,p in pairs(m) do p:Destroy() end a.mended,a.markFar,a.markSee=nil,nil,nil end
			return
		end
		if not m then
			m={wrap=part("Bandage",.84,.5,.88,C(250,250,246)),one=part("Plaster",2.1,.7,.16,C(245,176,112)),two=part("Plaster",2.1,.7,.16,C(238,164,100)),pad=part("Plaster",.72,.72,.3,C(255,246,228)),disc=part("Plaster",.1,2.5,2.5,C(224,44,52))}
			m.disc.Shape=Enum.PartType.Cylinder
			for _,p in pairs(m) do p.CastShadow=false end
			a.mended=m
		end
		local k=a.limpLeg or 2
		m.wrap.CFrame=a.card and a.card.calves[k].WorldPivot*CF(0,-.12,0) or a.limbs[k==1 and -1 or 1][2].CFrame*CF(0,.2,0)
		local eye=cam.CFrame.Position
		local far=math.clamp(math.floor((eye-a.shown).Magnitude/30*5+.5)/5,.8,1.5) -- (bigger from far off, so you can pick him out)
		if a.markFar~=far then
			a.markFar=far
			m.one.Size,m.two.Size,m.pad.Size,m.disc.Size=V(2.1*far,.7*far,.16),V(2.1*far,.7*far,.16),V(.72*far,.72*far,.3),V(.1,2.5*far,2.5*far)
		end
		-- (not while he's down, and not right in front of you: it mustn't hide the goal at your shot)
		local see=(a.fall or (eye-a.shown).Magnitude<15) and 1 or 0
		if a.markSee~=see then a.markSee=see for _,p in ipairs({m.one,m.two,m.pad,m.disc}) do p.Transparency=see end end
		local at=a.shown+V(0,5.3+1.1*far+.14*math.sin(os.clock()*2.2),0)
		local face=CF(at)*CFrame.Angles(0,math.atan2(-(eye.X-at.X),-(eye.Z-at.Z)),0) -- (always turned to you)
		m.one.CFrame=face*CFrame.Angles(0,0,math.rad(45))
		m.two.CFrame=face*CF(0,0,-.02)*CFrame.Angles(0,0,math.rad(-45))
		m.pad.CFrame=face*CF(0,0,-.03)*CFrame.Angles(0,0,math.rad(45))
		m.disc.CFrame=face*CF(0,0,.16)*CFrame.Angles(0,math.pi/2,0)
	end
	-- HURT (Mark, 25 Dec: fouled players "look happy": they should look hurt and roll about). His mouth turns down, his teeth go, his eyes screw up.
	function cut.face(a,hurt)
		hurt=hurt or false
		if (a.pained or false)==hurt and a.painedOn==(a.card or true) then return end
		if a.painedOn~=(a.card or true) then a.faceWas=nil if not hurt then a.pained,a.painedOn=false,a.card or true return end end
		a.pained,a.painedOn=hurt,a.card or true
		local list={}
		if a.card then
			local head=a.card.head
			for _,p in ipairs(head:GetChildren()) do table.insert(list,{p=p,get=function() return head.WorldPivot:Inverse()*p.CFrame end,set=function(cf) p.CFrame=head.WorldPivot*cf end}) end
		else for _,e in ipairs(a.extra or {}) do table.insert(list,{p=e[1],get=function() return e[2] end,set=function(cf) e[2]=cf end}) end end
		a.faceWas=a.faceWas or {}
		for _,e in ipairs(list) do
			local p,name=e.p,e.p.Name
			if name=="Teeth" or name=="Tongue" or name=="Glint" then p.Transparency=hurt and 1 or 0
			elseif name=="Mouth" or name=="Smile" or name=="Eye" then
				local mesh
				for _,m in ipairs(p:GetChildren()) do if m:IsA("SpecialMesh") then mesh=m end end
				if hurt then
					local was={e.get(),p.Size,mesh and mesh.Scale}
					a.faceWas[p]=was
					if name=="Eye" then
						if was[3] and mesh.MeshType==Enum.MeshType.FileMesh then mesh.Scale=V(was[3].X,was[3].Y*.34,was[3].Z) else p.Size=V(was[2].X,was[2].Y*.34,was[2].Z) end
					else e.set(was[1]*CFrame.Angles(0,0,math.pi)) end
				elseif a.faceWas[p] then
					local was=a.faceWas[p]
					e.set(was[1]) p.Size=was[2]
					if was[3] then mesh.Scale=was[3] end
				end
			end
		end
	end
	local function turnTo(from,to,u)
		local d=(to-from+math.pi)%(2*math.pi)-math.pi
		return from+d*u
	end
	-- HIS STRIDE. The leg is a thigh (T) and a shin (S) on a hip; the ankle is .225 above the sole. While a foot is on
	-- the grass its place is exact (it goes back under him as fast as he goes forward) and the knee is worked out from
	-- it; in the air the thigh comes through with the knee bent. Angles in degrees: thigh forward +, knee bent +.
	local ANKLE=.225
	local function gaitAt(speed)
		local G=MV.GAIT
		for i=2,#G do
			if speed<=G[i][1] or i==#G then
				local a,b=G[i-1],G[i]
				local u=math.clamp((speed-a[1])/(b[1]-a[1]),0,1)
				local o={} for k=1,#a do o[k]=a[k]+(b[k]-a[k])*u end
				return o
			end
		end
	end
	local function plant(x,up,h,T,S) -- hip h above the grass, ankle x in front of it and up off the grass
		-- a leg too short to reach: the heel comes up, the foot doesn't slide
		local down=math.min(h-ANKLE-up,math.sqrt(math.max(.01,((T+S)*.999)^2-x*x)))
		local d=math.clamp(math.sqrt(x*x+down*down),math.abs(T-S)+.05,(T+S)*.9995)
		local knee=math.pi-math.acos(math.clamp((T*T+S*S-d*d)/(2*T*S),-1,1))
		local thigh=math.atan2(x,down)+math.acos(math.clamp((T*T+d*d-S*S)/(2*T*d),-1,1))
		return math.deg(thigh),math.deg(knee)
	end
	-- how far he goes in one whole stride at this speed
	-- (a.sideways: -1 to 1, how much of his step goes across him and not forwards: short quick steps, feet never crossing)
	local function reachOf(a,g)
		local ahead=g[2]*math.max(a.gait or 0,.2)*(a.card and 1 or .76) -- (plain men have shorter legs)
		return ahead+(math.min(ahead,MV.side)-ahead)*math.abs(a.sideways or 0)
	end
	local function strideLength(a,g) return 2*reachOf(a,g)/g[3] end
	-- T, S: thigh and shin. Returns { hip = height, lean, legs = {{thigh, knee, foot}, ...}, arms = {{swing}, ...}, elbow }
	-- W = half the width of his hips
	local function strideOf(a,T,S,W)
		local g=gaitAt(a.speed or 0)
		local w=a.gait or 0 -- 0 standing, 1 moving
		local reach,down=w>.02 and reachOf(a,g) or 0,g[3]
		local stand=T+S+ANKLE-.012
		local across=a.sideways or 0
		local ahead=math.sqrt(math.max(0,1-across*across))
		local ready=a.ready or 0 -- a keeper on his toes: knees bent, feet apart
		local wide=1+.35*math.max(math.abs(across)*w,ready)
		local o={legs={},arms={},lean=g[8]*w*ahead+9*ready,elbow=-18+(g[7]+18)*w}
		local mid=a.phase-down/2
		local AL=MatchDay.ALIVE
		local idle=(1-w)*(a.idle or 0) -- standing about: soft knees, his weight going from one foot to the other
		local beat=os.clock()*2*math.pi/AL.stand.secs+(a.beat or 0)
		local sway=AL.stand.sway*idle*math.clamp(math.sin(beat)*1.5,-1,1)*(1-ready*.5)
		o.sway=sway
		o.idle=idle
		o.breath=math.sin(beat*1.7)*idle
		-- a limp: he drops on to the bad leg and gets off it quickly, and that knee hardly bends
		local limp=a.limpW or 0
		local bad=a.limpLeg or 2
		local onBad=limp>0 and w*limp*math.max(0,math.cos(2*math.pi*((a.phase+(bad==2 and .5 or 0))%1-down*.5))) or 0
		o.lean=o.lean+7*limp+8*(a.tired or 0)*w -- (tired men run bent over)
		o.hip=stand-.13*onBad-.05*(a.tired or 0)*w-.15*ready-idle*(AL.stand.sink+.012*o.breath)-AL.kick.sink*(a.kickW or 0)-w*(g[9]+g[10]*math.cos(4*math.pi*mid)*.5) -- lowest with a foot under him, highest between steps
		local feet=a.feet or {{dx=0,dz=0},{dx=0,dz=0}}
		a.feet=feet
		local now=os.clock()
		local dt=math.min(now-(a.feetAt or now),.1)
		a.feetAt=now
		local loose=a.fall or a.act and a.act.w>.1 or a.cutNow or not a.shown -- a cut, a dive or a fall: nothing to hold on to
		local sy,cy=math.sin(a.yaw or math.pi),math.cos(a.yaw or math.pi)
		for k=1,2 do
			local f=(a.phase+(k==2 and .5 or 0))%1
			local thigh,knee,foot
			-- THE FOOT ON THE GRASS STAYS WHERE IT LANDED, turning or slowing down as well: dx, dz = how far that is from where
			-- the stride alone would have it (dz sideways). In the air it goes back to nothing.
			local ft=feet[k]
			local grounded=f<down
			local along=grounded and reach*(1-2*f/down) or 0
			local fx=along*ahead
			local out=(k==1 and -W or W)
			local hx=out*wide+along*across
			if loose then ft.dx,ft.dz,ft.x=0,0,nil
			elseif grounded and ft.x then
				local ox,oz=ft.x-a.shown.X,ft.z-a.shown.Z
				ft.dx=math.clamp(-ox*sy-oz*cy-fx,-MV.lock,MV.lock)
				ft.dz=math.clamp(-ox*cy+oz*sy-hx,-MV.lock*.7,MV.lock*.7)
				if w<.25 then local e=math.exp(-5*dt) local to=(k==1 and 1 or -1)*AL.stand.front*idle ft.dx=to+(ft.dx-to)*e ft.dz*=e end -- come to a stop: he shuffles his feet back under him
			else local e=math.exp(-14*dt) ft.dx*=e ft.dz*=e end
			if grounded and not loose then
				local ax,az=fx+ft.dx,hx+ft.dz
				ft.x,ft.z=a.shown.X-sy*ax-cy*az,a.shown.Z-cy*ax+sy*az
			else ft.x=nil end
			if grounded then
				thigh,knee=plant(fx+ft.dx,0,o.hip,T,S)
				foot=0
			else
				local u=(f-down)/(1-down)
				local t0,k0=plant(-reach*ahead+ft.dx,0,o.hip,T,S)
				local t1,k1=plant(reach*ahead+ft.dx,0,o.hip,T,S)
				local e=u*u*(3-2*u)
				thigh=t0+(t1-t0)*e+w*g[5]*math.sin(math.pi*u^1.25)
				knee=k0+(k1-k0)*u+w*g[4]*math.sin(math.pi*u^.82)*(k==bad and 1-.5*limp or 1)*(1-.22*(a.tired or 0))
				hx+=reach*across*(2*e-1)
				foot=math.min(1,u*5,(1-u)*4) -- the boot goes with the shin in the air, flat to land
			end
			o.legs[k]={thigh,math.min(knee,136),foot*w,math.deg(math.asin(math.clamp((hx-out+ft.dz-sway)/(T+S),-.6,.6)))}
			o.arms[k]=g[6]*math.cos(2*math.pi*(f-down*.5+.12))*w*(.3+.7*ahead) -- against his own leg
		end
		-- the shoulders turn with the arms, and the body goes with a bend or a burst of speed (the feet don't)
		o.twist=MV.twist*w*ahead*math.min(1,(a.speed or 0)/8)*math.cos(2*math.pi*(a.phase-down*.5+.12))
		o.lean=o.lean+(a.push or 0)*w
		o.bank=(a.bank or 0)*w+sway*32+(bad==1 and -9 or 9)*onBad
		o.twist=o.twist+(a.lead or 0) -- his shoulders go into a turn first
		return o
	end
	-- the kicking leg (match man's d = 1 side = leg 1): swing > 0 forward. The knee is cocked on the way back, then snaps straight
	-- a.kickW: in quickly, out gently, so the leg settles back into his stride instead of snapping there
	local function kickLeg(a,o)
		local w,swing=a.kickW or 0,a.kickS or 0
		if w<=.01 then return end
		local l=o.legs[1]
		l[1]+=(math.deg(swing)-l[1])*w
		l[2]+=((swing<0 and 28+math.deg(-swing)*1.7 or 8+20*math.max(0,1-swing*4))-l[2])*w
		l[3]+=(1-l[3])*w
		o.lean=o.lean+10*(a.kickA or 0) -- he leans back to hit it, then over it
		o.twist=o.twist-MatchDay.ALIVE.kick.twist*(a.kickA or 0)
	end
	-- his first touch: the foot comes up to meet the ball and gives with it
	local function trapLeg(a,o)
		local w=a.trapW or 0
		if w<=.01 then return end
		local l,K=o.legs[a.trapLeg or 1],MatchDay.ALIVE.trap
		l[1]+=(K.thigh-l[1])*w l[2]+=(K.knee-l[2])*w l[3]+=(1-l[3])*w
		o.lean=o.lean+5*w
	end
	-- his arms: out for balance as he kicks or takes it down, a bit looser when he's standing about
	local function freeArm(a,o,k,rx,out,elbow)
		local K=MatchDay.ALIVE.kick
		local swing,tw=a.kickA or 0,a.trapA or 0
		rx=rx+(k==2 and -1 or 1)*K.arm*swing+3*o.breath*(k==2 and 1 or -1)
		out=out+K.out*math.max(math.min(1,swing*swing*2),tw*.7)+(5+2*o.breath)*o.idle
		elbow=elbow-14*o.idle-10*tw
		local L=a.limpW or 0
		if L>0 and k==(a.limpLeg or 2) then rx,out,elbow=rx+(-24-rx)*L*.9,out+(2-out)*L*.9,elbow+(-20-elbow)*L*.9 end -- his hand on the sore leg
		return rx,out,elbow
	end
	-- a card man's pieces on CardPlayer's joints
	-- tripped: one leg caught behind him, the knees bent as he lands
	local function tripLegs(a,o)
		if not a.fall then return end
		local u=math.min(1,a.fall)
		o.lean=o.lean*(1-u)
		for k,want in ipairs(a.fallBack and {{26,44},{50,76}} or {{-14,46},{12,24}}) do
			local l=o.legs[k]
			local v=math.sin(u*math.pi)*.6+u*.55
			l[1]+=(want[1]-l[1])*math.min(1,v) l[2]+=(want[2]-l[2])*math.min(1,v) l[3]=1
			local r=(a.rollW or 0)*u -- rolling about: the sore knee pulled up to his chest, the other half bent
			if r>0 then local hug=k==(a.limpLeg or 2) l[1]+=((hug and 96 or 34)-l[1])*r l[2]+=((hug and 112 or 58)-l[2])*r end
		end
	end
	-- a keeper's dive: he pushes off the leg nearer the grass and the other knee comes up (he used to go over stiff as a plank)
	local function diveLegs(o,dive)
		if not dive then return end
		local u=math.min(1,math.abs(dive)/1.39)
		for k,l in ipairs(o.legs) do
			local want=(k==1)==(dive>0) and {50,82} or {-10,16}
			l[1]+=(want[1]-l[1])*u l[2]+=(want[2]-l[2])*u l[3]+=(1-l[3])*u l[4]=(l[4] or 0)*(1-u)
		end
	end
	-- a tackle (a.act, MatchDay.TACKLES), over whatever his legs were doing. w = how far into it he is.
	local function tackleLegs(a,o,T,S,ankle)
		local act=a.act
		o.tilt=CF()
		if not act then return end
		local k,w=act.t,act.w
		if k.legs then
			for n=1,2 do
				local l,want=o.legs[n],k.legs[n]
				l[1]+=(want[1]-l[1])*w l[2]+=(want[2]-l[2])*w l[3]+=((not k.down and math.abs(want[1]-want[2])<35 and 0 or 1)-l[3])*w -- (flat on the grass, or it goes with his shin)
				if l[4] then l[4]*=1-w end
			end
			if not k.down then -- his hips come down until the lower foot is on the grass
				local low=0
				for n=1,2 do local l=o.legs[n] low=math.max(low,T*math.cos(math.rad(l[1]))+S*math.cos(math.rad(l[1]-l[2]))) end
				o.hip+=(low+ankle-o.hip+(k.hop or 0))*w
			end
		end
		o.lean+=((k.lean or 0)-(k.down and o.lean or 0))*w
		if k.nod then local u=math.clamp((act.s-k.nod+.14)/.18,0,1) o.lean+=(-17+42*u*u*(3-2*u))*w end -- arched back, then through it
		if k.down then
			o.hip+=(k.down[2]-o.hip)*w+.72*w*(1-w) -- (a wee lift half way, while his back leg tucks under him)
			o.twist*=1-w o.bank*=1-w
		end
		o.tilt=CFrame.Angles(math.rad(k.down and k.down[1] or 0)*w,0,math.rad(k.roll or 0)*w*(act.s1 or 1))
	end
	local function tackleArm(a,k,rx,out,elbow)
		local want=a.act.t.arms[k]
		local w=a.act.w
		return rx+(want[1]-rx)*w,out+(want[2]-out)*w,elbow+(want[3]-elbow)*w
	end
	local function poseCard(a,cf,celebrate,swing,dive)
		local c=a.card
		local o=strideOf(a,.84,c.L,.392)
		kickLeg(a,o)
		trapLeg(a,o)
		tripLegs(a,o)
		diveLegs(o,dive)
		tackleLegs(a,o,.84,c.L,.392)
		local w=a.gait or 0
		local holding,reachUp=cut.arms(a,dive)
		local here=cf*CF(-o.sway,o.hip,0)*o.tilt*CFrame.Angles(0,math.pi,0)
		local body=here*deg(o.lean,o.twist,o.bank)*CF(0,.76,0)
		c.body:PivotTo(body)
		local look=a.gaze or 0 -- his head goes its own way: at the ball, level while his body leans
		c.head:PivotTo(body*CF(0,1.48,.08)*deg(-5+(a.nod or 0)-o.lean*.5*(a.idle or 0),math.clamp(look-o.twist*(a.idle or 0),-70,70),-o.bank*.6*(a.idle or 0)))
		for k,i in ipairs({-1,1}) do
			local ra=REST.arms[k]
			local rx,rz=ra[1]*(1-w)+o.arms[k],ra[3]
			local elbow=o.elbow
			do local out rx,out,elbow=freeArm(a,o,k,rx,rz*i,elbow) rz=out*i end
			local ready=a.ready or 0 -- hands out in front, ready for it
			rx,rz,elbow=rx+(-26-rx)*ready,rz+(i*24-rz)*ready,elbow+(-46-elbow)*ready
			if a.signal and k==1 then -- the referee's arm straight up (a card, the whistle)
				rx,rz,elbow=rx*(1-a.signal),rz+(i*168-rz)*a.signal,elbow*(1-a.signal)
			elseif celebrate then rx,rz,elbow=0,i*150,-18
			elseif a.appeal and k==1 then rx,rz,elbow=-8,i*160,-10
			elseif a.fall then
				local u=math.sin(math.min(1,a.fall)*math.pi/2)
				if a.fallBack then rx,rz,elbow=rx+34*u,rz+i*48*u,elbow else rx,rz,elbow=rx-105*u,rz+i*14*u,elbow-34*u end
				local r=(a.rollW or 0)*u
				rx,rz,elbow=rx+(-58-rx)*r,rz+(i*-12-rz)*r,elbow+(-38-elbow)*r -- both hands round the sore shin
			end
			-- a keeper: both hands out to the ball, side by side with room for it between them, and in to his chest with it
			if holding>0 and not celebrate then rx,rz,elbow=rx+(-30-rx)*holding,rz+(i*-1-rz)*holding,elbow+(-62-elbow)*holding end
			if reachUp>0 then rx,rz,elbow=rx+(-MatchDay.HANDS.reach-rx)*reachUp,rz+(i*-1-rz)*reachUp,elbow+(-4-elbow)*reachUp end
			if a.act then
				local out
				rx,out,elbow=tackleArm(a,k,rx,rz*i,elbow)
				rz=out*i
			end
			if a.mood and (a.moodU or 0)>0 and reachUp==0 then
				local u=a.moodU
				local mx,mz,me=-122,i*-8,-108 -- hands on his head
				if a.mood=="cheer" then mx,mz,me=0,i*(146+8*math.sin(os.clock()*11+(a.phase or 0)*6)),-18 end
				rx,rz,elbow=rx+(mx-rx)*u,rz+(mz-rz)*u,elbow+(me-elbow)*u
			end
			local arm=body*CF(i*(c.w/2+.21),.47,0)*deg(rx,ra[2],rz)
			c.arms[k]:PivotTo(arm)
			c.fores[k]:PivotTo(arm*CF(0,-.61,0)*deg(elbow,0,0))
			local l=o.legs[k]
			local hip=here*CF(i*.392,0,0)*deg(-l[1],0,REST.legs[k][3]+(l[4] or 0))
			local calf=hip*CF(0,-.84,0)*deg(l[2],0,0)
			c.legs[k]:PivotTo(hip)
			c.calves[k]:PivotTo(calf)
			if c.boots[k] then c.boots[k].CFrame=calf*CF(0,-c.L,0)*deg((l[1]-l[2])*(1-l[3]),0,0)*CF(0,0,.16)*(c.bootAt[k] or CF()) end
		end
	end
	-- a plain man (phones, the referee, the bench): the same stride on his own blocks
	local function posePlain(a,cf,celebrate,swing,dive)
		local T,S=.72,.665
		local o=strideOf(a,T,S,.44)
		kickLeg(a,o)
		trapLeg(a,o)
		tripLegs(a,o)
		diveLegs(o,dive)
		tackleLegs(a,o,T,S,.44)
		local lean=CF(-o.sway,o.hip,0)*o.tilt*CFrame.Angles(math.rad(-o.lean),math.rad(o.twist),math.rad(-o.bank))*CF(0,-1.61,0)
		if a.rig and a.rig.PivotTo then
			a.rig:PivotTo(cf*lean)
		end
		local here=cf*CF(-o.sway,o.hip,0)*o.tilt*CFrame.Angles(0,math.pi,0)
		local body=here*deg(o.lean,o.twist,o.bank)
		local holding,reachUp=cut.arms(a,dive)
		for d,l in pairs(a.limbs) do
			local k=d==1 and 1 or 2
			local up=celebrate and 2.65 or a.signal and d==1 and 2.95*a.signal or a.appeal and d==1 and 2.8 or 0
			local fwd,bend=up>0 and 0 or a.fall and ((a.fallBack and .6 or -1.8)*(1-(a.rollW or 0))-1.05*(a.rollW or 0))*math.min(1,a.fall) or math.rad(o.arms[k]),up>0 and 0 or o.elbow
			if up==0 and not a.fall then
				local out
				fwd,out,bend=freeArm(a,o,k,math.deg(fwd),0,bend)
				fwd,up=math.rad(fwd),math.rad(out)
			end
			if (a.ready or 0)>0 and not celebrate and not dive and not a.signal and not a.appeal then fwd,up,bend=fwd+(-.45-fwd)*a.ready,up+(.42-up)*a.ready,bend+(-46-bend)*a.ready end
			if holding>0 and not celebrate then fwd,up,bend=fwd+(-.52-fwd)*holding,up*(1-holding),bend+(-62-bend)*holding end
			if reachUp>0 then fwd,up,bend=fwd+(-math.rad(MatchDay.HANDS.reach)-fwd)*reachUp,up*(1-reachUp),bend+(-4-bend)*reachUp end
			if a.mood and (a.moodU or 0)>0 and not dive and not celebrate then
				local u=a.moodU
				if a.mood=="cheer" then up,fwd,bend=(2.55+.14*math.sin(os.clock()*11+(a.phase or 0)*6))*u,fwd*(1-u),bend*(1-u)
				else fwd,bend=fwd+(-2.13-fwd)*u,bend+(-108-bend)*u end
			end
			if a.act then
				fwd,up,bend=tackleArm(a,k,math.deg(fwd),math.deg(up),bend)
				fwd,up=math.rad(fwd),math.rad(up)
			end
			local arm=body*CF(-d*1.12,1.87,0)*CFrame.Angles(fwd,0,-d*up)
			l[1].CFrame=arm*CF(0,-.4,0)
			l[4].CFrame=arm*CF(0,-.8,0)*deg(bend,0,0)*CF(0,-.4,0)
			local g=o.legs[k]
			local hip=here*CF(-d*.44,0,0)*deg(-g[1],0,g[4] or 0)
			local calf=hip*CF(0,-T,0)*deg(g[2],0,0)
			l[5].CFrame=hip*CF(0,-T/2,0)
			l[2].CFrame=calf*CF(0,-S/2+.04,0)
			l[3].CFrame=calf*CF(0,-S,0)*deg((g[1]-g[2])*(1-g[3]),0,0)*CF(0,0,.15)
		end
	end
	-- where a card in his raised hand goes
	local function inHand(a)
		if a.card then return (a.card.fores[1].WorldPivot*CF(0,-1.75,0)).Position end
		return (a.limbs[1][4].CFrame*CF(0,-1.15,0)).Position
	end
	-- Draw a man heading for p. SMOOTHING (MatchDay.SMOOTH): in live play the drawn man (a.shown) eases
	-- towards p every frame, so a change of plan (a new chaser, a new attack) never makes him jump; in a
	-- scripted moment (busy) he is drawn exactly at p, which is already a smooth path. Either way he turns
	-- smoothly, and his legs swing by the distance he covers (none standing still, full at a run), not by
	-- the clock, so nobody flickers between running and standing. t == 0, a long gap or a big jump = a cut:
	-- drawn there at once.
	local beats=0
	-- a number that follows another softly: no jolt at either end (critically damped)
	local function soft(a,k,v,want,rate,dt,snap)
		if snap then a[k],a[v]=want,0 return end
		local h=math.min(dt,.1)
		a[v]=((a[v] or 0)+(want-(a[k] or 0))*rate*rate*h)/(1+2*rate*h+rate*rate*h*h)
		a[k]=(a[k] or 0)+a[v]*h
	end
	local function move(a,p,t,celebrate,swing,dive,face)
		-- nobody but a keeper is ever inside a goal (Mark, 25 Dec: "there's my player in the net"): pushed for room, a man on his
		-- post could end up behind it. In front of the line he stays in front of it; behind it he goes round the side.
		if a.line~="GK" and a.line~="BENCH" and math.abs(p.X)>49+GX and math.abs(p.Z)<HALF+1.1 then
			local was=a.shown or p
			if math.abs(was.X)<=49.2+GX or math.abs(was.Z)<HALF then p=V((p.X>0 and 1 or -1)*(49+GX),p.Y,p.Z)
			else p=V(p.X,p.Y,(was.Z>0 and 1 or -1)*(HALF+1.1)) end
		end
		local now=os.clock()
		local dt=a.drawnAt and now-a.drawnAt or math.huge
		local shown=a.shown
		local snap=t==0 or not shown or dt>SM.stale or (p-shown).Magnitude>SM.snap
		local drawn=p
		if not snap and busy==0 then
			drawn=shown:Lerp(p,1-math.exp(-SM.follow*dt))
			a.slack=drawn-p
		elseif not snap and a.slack and not dive then
			-- live play has just handed over to a scripted moment: what's left of his lag melts away, he doesn't jump to his mark
			a.slack=a.slack*math.exp(-9*dt)
			if a.slack.Magnitude<.02 then a.slack=nil else drawn=p+V(a.slack.X,0,a.slack.Z) end
		else a.slack=nil
		end
		if not snap and busy>0 and not dive and a.line~="GK" then -- the scripted path starts a step away from him: he runs on to it, he isn't put on it
			local d=V(drawn.X-shown.X,0,drawn.Z-shown.Z)
			local most=MV.sprint*1.7*dt
			if d.Magnitude>most then
				drawn=V(shown.X,drawn.Y,shown.Z)+d.Unit*most
				a.slack=V(drawn.X-p.X,0,drawn.Z-p.Z)
			end
		end
		a.drawnAt=now
		local step=snap and 0 or (drawn-shown).Magnitude
		local speed=(not snap and dt>1e-4) and step/dt or 0
		local gait=a.gait or 0
		if not snap then
			gait+=(math.clamp((speed-.4)/1.8,0,1)-gait)*(1-math.exp(-SM.gait*2*dt))
			a.speed=(a.speed or 0)+(speed-(a.speed or 0))*(1-math.exp(-SM.gait*1.6*dt))
			-- one stride = the ground a stride covers, so his feet keep up with him (backwards when he backs off)
			local back=a.yaw and (drawn.X-shown.X)*-math.sin(a.yaw)+(drawn.Z-shown.Z)*-math.cos(a.yaw)<-.5*step
			a.gait=gait
			-- across him: sidesteps (yaw 0 = facing -Z, so his other hip is that way)
			if step>1e-4 and speed>.3 then
				local s1=((drawn.X-shown.X)*-math.cos(a.yaw or 0)+(drawn.Z-shown.Z)*math.sin(a.yaw or 0))/step
				s1=math.clamp(back and -s1 or s1,-1,1)
				a.sideways=(a.sideways or 0)+(s1-(a.sideways or 0))*(1-math.exp(-12*dt))
			end
			local go=math.min(step/strideLength(a,gaitAt(a.speed)),(MV.maxSteps+MV.sideSteps*math.abs(a.sideways or 0))*dt)
			a.phase=((a.phase or 0)+(back and -go or go))%1
		elseif t==0 then gait,a.speed=0,0 end
		if snap then a.sideways=0 end
		if dive then gait=0 end
		a.gait=gait
		if a.line=="GK" then -- on his toes when the ball is anywhere near his half
			local set=not dive and not a.hold and not a.fall and not celebrate and math.abs(pos.X-drawn.X)<45 and 1-math.clamp(((a.speed or 0)-3)/4,0,1) or 0 -- (up off his toes to run)
			a.ready=snap and set or (a.ready or 0)+(set-(a.ready or 0))*(1-math.exp(-7*dt))
			soft(a,"tuck","tuckV",a.hold and 1 or 0,MatchDay.HANDS.tuck,dt,snap)
		elseif a.line~="BENCH" and a.line~="REF" then -- the others too, a bit, when it's near them in open play
			local far=(pos-drawn).Magnitude
			local set=busy==0 and not a.fall and not celebrate and not a.kickAt
				and MatchDay.ALIVE.alert*(1-math.clamp(((a.speed or 0)-2)/3,0,1))*math.clamp((MatchDay.ALIVE.alertFrom-far)/4,0,1)*math.clamp((far-2)/2,0,1) or 0
			soft(a,"ready","readyV",set,6,dt,snap)
		end
		-- which way he faces: told (face), where he's going, or (standing about) the ball
		local want,rate=face,face and SM.turn*1.6 or SM.turn
		if not want then
			local v=snap and p-a.p or drawn-shown
			v=V(v.X,0,v.Z) -- a jump or a dive isn't a way to face
			-- live play: he turns to run once he's really moving, and looks at the ball again once he's nearly stopped
			local live2=not snap and busy==0
			if live2 then a.runs=(a.speed or 0)>(a.runs and 1.4 or 2.6) or nil end
			if live2 and a.heading then want=a.heading
			elseif live2 and a.runs and v.Magnitude>.4*dt or not live2 and v.Magnitude>(snap and .008 or .8*dt) then
				want=math.atan2(-v.X,-v.Z)
			elseif not snap and a.line~="BENCH" and not (live2 and a.runs) then
				local b=V(pos.X-drawn.X,0,pos.Z-drawn.Z)
				if b.Magnitude>2 then want,rate=math.atan2(-b.X,-b.Z),SM.turn*.4 end
			end
		end
		if want then
			if snap or not a.yaw then a.yaw,a.turning=want,0
			elseif busy==0 and not face then -- live play: he swings round, easing in and out (never a flick)
				local off=(want-a.yaw+math.pi)%(2*math.pi)-math.pi
				local go=math.clamp(off*rate,-MV.spin,MV.spin)
				a.turning=(a.turning or 0)+(go-(a.turning or 0))*(1-math.exp(-18*dt))
				a.yaw+=a.turning*dt
			else a.yaw,a.turning=turnTo(a.yaw,want,1-math.exp(-rate*dt)),0 end
		end
		if not want or dive or snap then a.turning=0 end
		-- he leans into a bend, and forward as he picks up speed (back as he brakes)
		if snap then a.bank,a.push=0,0 else
			local s1=a.speed or 0
			a.bank=(a.bank or 0)+(math.clamp((a.turning or 0)*s1*.35,-9,9)-(a.bank or 0))*(1-math.exp(-7*dt))
			a.push=(a.push or 0)+(math.clamp((speed-s1)*2.2,-7,7)-(a.push or 0))*(1-math.exp(-7*dt))
		end
		do -- ALIVE: his head, his kick and his first touch
			local AL=MatchDay.ALIVE
			if not a.beat then beats=beats+2.4 a.beat=beats end -- (no two of them in step)
			local free=not dive and not a.fall and not celebrate and not a.act
			local ease=snap and 1 or 1-math.exp(-AL.lookRate*dt)
			a.idle=(a.idle or 0)+((free and 1 or 0)-(a.idle or 0))*(snap and 1 or 1-math.exp(-10*dt))
			local look,nod=0,0
			if free and a.line~="BENCH" then
				local bx,bz=pos.X-drawn.X,pos.Z-drawn.Z
				local far=math.sqrt(bx*bx+bz*bz)
				if far>.4 then
					local off=(math.atan2(-bx,-bz)-(a.yaw or 0)+math.pi)%(2*math.pi)-math.pi
					if math.abs(off)<2.3 then look=math.clamp(math.deg(off),-AL.look,AL.look)*math.clamp((far-.4)/2,0,1) end -- (behind him: he looks where he's going)
				end
				nod=AL.down*math.clamp((7-far)/4,0,1)
				if far<3 and not a.kickAt and not swing then nod*=.55+.45*math.sin(now*2.6+a.beat) end -- on the ball: eyes down, then up for a pass
			end
			a.gaze=(a.gaze or 0)+(look-(a.gaze or 0))*ease
			a.nod=(a.nod or 0)+(nod-(a.nod or 0))*ease
			if swing then a.kickS=swing a.kickW=snap and 1 or (a.kickW or 0)+(1-(a.kickW or 0))*(1-math.exp(-34*dt))
			else
				a.kickW=(snap or dive) and 0 or (a.kickW or 0)*math.exp(-AL.settle*dt)
				a.kickS=(a.kickS or 0)*math.exp(-5*math.min(dt,.1))
			end
			-- his arms and shoulders follow the leg, softly in and softly out
			soft(a,"lead","leadV",free and math.clamp((a.turning or 0)*AL.lead,-15,15) or 0,14,dt,snap)
			soft(a,"kickA","kickV",a.kickS*a.kickW,18,dt,snap)
			local at=a.trapAt
			local on=at and free and not swing and now>at-AL.trap.before and now<at+AL.trap.after
			if at and now>at+AL.trap.after then a.trapAt=nil end
			if on and (a.trapW or 0)<.02 then a.trapLeg=(a.phase or 0)<.5 and 2 or 1 end -- the foot that isn't taking his weight
			a.trapW=snap and 0 or (a.trapW or 0)+((on and 1 or 0)-(a.trapW or 0))*(1-math.exp(-(on and 13 or 9)*dt))
			soft(a,"trapA","trapV",a.trapW,16,dt,snap)
		end
		local cf=CF(drawn)*CFrame.Angles(0,a.yaw or math.pi,0)
		if dive then
			-- Roll around the hips so the boots leave the turf and the hands lead.
			cf=cf*CF(0,1.62,0)*CFrame.Angles(0,0,dive)*CF(0,-1.62,0)
		end
		if t==0 then a.fall,a.appeal,a.mood,a.roll,a.rollW=nil,nil,nil,nil,nil end -- a cut: he's on his feet
		do -- hurt: his face, and a limp that comes on and wears off
			local sore=a.hurt or now<(a.limpTill or 0)
			a.limpW=snap and (sore and 1 or 0) or math.clamp((a.limpW or 0)+(sore and 1 or -1)*math.min(dt,.1)*1.5,0,1)
			if a.fall==nil then a.rollW=nil end
			cut.face(a,a.hurt==true or a.fall~=nil and now<(a.hurtTill or 0)+1 or now<(a.hurtTill or 0))
		end
		local act=a.act
		if act then -- a tackle has its own clock: a pause in the match doesn't jump him back to his feet
			act.s+=snap and act.t.secs or math.min(dt,.1)
			if act.s>=act.secs then a.act=nil
			else
				local w=math.min(1,act.s/act.t.quick,(act.secs-act.s)/act.t.up)
				act.w=w*w*(3-2*w)
			end
		end
		if a.mood then -- arms up, or hands on his head (a.moodTill = until when): up and down again smoothly
			a.moodU=math.clamp((a.moodU or 0)+(now<(a.moodTill or 0) and 1 or -1)*math.min(dt,.1)*4.5,0,1)
			if a.moodU<=0 and now>=(a.moodTill or 0) then a.mood=nil end
		else a.moodU=0 end
		if a.fall and not a.falling and not snap then -- getting up (whatever the play does next: a shot can follow a foul)
			a.fall=a.fall-dt/(speed>1 and .3 or .7)
			if a.fall<=0 then a.fall=nil end
		end
		if a.fall then -- brought down: over his toes and on to his front
			local u=math.min(1,a.fall)
			cf=cf*CF(0,.62*u,0)*CFrame.Angles(math.rad(a.fallBack and 84 or -87)*u,0,0)*CF(0,-1.1*u,0)*CFrame.Angles(0,math.rad(a.roll or 0)*u,0)
		end
		a.shown,a.cf,a.p=drawn,cf,p
		a.cutNow=snap or dive
		if snap then a.v=V() elseif busy>0 and dt>1e-4 then -- the live play carries on from the speed a scripted moment left him at
			local go=(drawn-shown)/dt
			a.v=V(go.X,0,go.Z)*math.min(1,MV.sprint/math.max(go.Magnitude,.01))
		end
		if world then cf=world*cf end -- LIVE PITCH: drawn on the real pitch
		-- the sticker-card version of him (your shot / your save) stands where he is, facing the same way
		if a.star then a.star:PivotTo(cf*CF(0,2.17,0)*CFrame.Angles(0,math.pi,0)) end
		if a.card then poseCard(a,cf,celebrate,swing,dive) else posePlain(a,cf,celebrate,swing,dive) end
		cut.shade(a,drawn)
		if (a.hurt or a.mended) and not world then cut.mend(a) end
	end
	local function frame(seconds,draw,stop)
		busy+=1
		local now=os.clock()
		repeat
			local f=math.min(1,(os.clock()-now)/seconds)
			draw(f,os.clock())
			if f>=1 or stop and stop() then break end
			game:GetService("RunService").RenderStepped:Wait()
		until not view.Parent
		busy-=1
	end
	-- THE NET (Mark, 25 Dec: "an effect that makes it look like the ball's hit the back of the net"): the back of it bulges into a
	-- pocket round the ball, deepest at the ball, then springs back while the ball drops to the grass. The strings are straight
	-- parts, so the ones near the ball are bent by borrowing strings from the other goal, far out of sight; they all go back after.
	-- goal = 1 or -1, p = where. (The real pitch has its own.)
	local net={deep=2.4,wide=4.2,held=.25,secs=1.9,back=50.4+GX+DEEP}
	-- how far out the pocket is, s seconds after the ball got there
	function net.give(s)
		if s<.13 then return net.deep*math.sin(math.max(0,s)/.13*math.pi/2) end
		local k=math.max(0,s-net.held) -- (the ball sits in it a moment)
		local g=math.exp(-2.8*k)*math.cos(k*8.5)
		return net.deep*(g<0 and g*.45 or g)
	end
	local function weight(y,z,p) -- 1 at the ball, 0 at the edge of the pocket and where the net is tied
		local r=((y-p.Y)^2+(z-p.Z)^2)/net.wide^2
		if r>=1 then return 0 end
		return (1-r)^2*math.clamp((y-1.4)/1.2,0,1)*math.clamp((TOP-y)/1.2,0,1)*math.clamp((HALF-math.abs(z))/1.2,0,1)
	end
	function net.hit(goal,p)
		net.rest()
		net.list,net.bent,net.at,net.goal={},{},os.clock(),goal
		local strings,spare={},{}
		for _,m in ipairs(stadium:GetDescendants()) do
			if m.Name=="Mesh" and m:IsA("BasePart") then
				local c,z=m.CFrame.Position,m.Size
				if c.X*goal<0 then table.insert(spare,m)
				elseif c.X*goal>net.back-.2 then
					local tall=z.Y>z.Z
					local off=tall and math.abs(c.Z-p.Z) or math.abs(c.Y-p.Y)
					if off<net.wide*.95 then table.insert(strings,{m=m,off=off,tall=tall,c=c,size=z}) end
				else -- the roof and sides only shiver
					local dy,dz=math.max(0,math.abs(c.Y-p.Y)-z.Y/2),math.max(0,math.abs(c.Z-p.Z)-z.Z/2)
					local far=math.sqrt(2.25+dy*dy+dz*dz)
					if far<4.5 then table.insert(net.list,{m,m.CFrame,z,goal*.35*(1-far/4.5)}) end
				end
			end
		end
		table.sort(strings,function(a,b) return a.off<b.off end)
		for _,s in ipairs(strings) do
			local mid,long=s.tall and s.c.Y or s.c.Z,s.tall and s.size.Y or s.size.Z
			local lo,hi,ball2=mid-long/2,mid+long/2,s.tall and p.Y or p.Z
			local reach=math.sqrt(net.wide^2-s.off^2)
			local nodes={lo}
			for k=-1,1,.5 do local u=ball2+k*reach if u>lo+.2 and u<hi-.2 then table.insert(nodes,u) end end
			table.insert(nodes,hi)
			if #nodes-2>#spare then break end
			for n=1,#nodes-1 do
				local m=n==1 and s.m or table.remove(spare)
				table.insert(net.list,{m,m.CFrame,m.Size})
				local a,b=nodes[n],nodes[n+1]
				table.insert(net.bent,{m=m,a=a,b=b,tall=s.tall,c=s.c,thick=s.size.X,
					wa=s.tall and weight(a,s.c.Z,p) or weight(s.c.Y,a,p),wb=s.tall and weight(b,s.c.Z,p) or weight(s.c.Y,b,p)})
			end
		end
		net.step()
	end
	function net.rest()
		for _,n in ipairs(net.list or {}) do n[1].Size=n[3] n[1].CFrame=n[2] end
		net.list,net.bent=nil,nil
	end
	function net.step()
		if not net.list then return end
		local s=os.clock()-net.at
		if s>net.secs then net.rest() return end
		local give=net.give(s)
		for _,n in ipairs(net.list) do if n[4] then n[1].CFrame=n[2]+V(n[4]*give,0,0) end end
		for _,b in ipairs(net.bent) do
			if not b.set or b.wa+b.wb>0 then
				b.set=true
				local xa,xb,long=net.goal*b.wa*give,net.goal*b.wb*give,b.b-b.a
				local len=math.sqrt((xb-xa)^2+long*long)
				b.m.Size=b.tall and V(b.thick,len,b.thick) or V(b.thick,b.thick,len)
				b.m.CFrame=b.tall and CF(b.c.X+(xa+xb)/2,(b.a+b.b)/2,b.c.Z)*CFrame.Angles(0,0,-math.atan2(xb-xa,long))
					or CF(b.c.X+(xa+xb)/2,b.c.Y,(b.a+b.b)/2)*CFrame.Angles(0,math.atan2(xb-xa,long),0)
			end
		end
	end
	-- the ball in the net: it goes into the pocket and stops, falls out of it, bounces once and rolls to a stop on the grass
	-- inside the goal. from = where it met the net, s = seconds since
	function net.fall(from,goal,s)
		local u=math.clamp((s-net.held)/.6,0,1)
		u=u*u*(3-2*u)
		local x=s<.13 and net.give(s) or net.deep+(-1.2-net.deep)*u
		local down,t=math.max(0,from.Y-2.2),math.max(0,s-net.held)
		local land=math.sqrt(down*2/38)
		local y=t<land and from.Y-19*t*t or 2.2+math.abs(math.sin((t-land)*8))*down*.2*math.exp(-4*(t-land))
		return CF(V(from.X+goal*x,y,from.Z))*CFrame.Angles(s*3,0,s*2)
	end
	local fansAt
	local function atmosphere(t,side)
		net.step()
		for i,p in ipairs(ads) do p.Color=Color3.fromHSV((t*.12+i/6)%1,.83,.93) end
		for i,p in ipairs(sky) do
			p.CFrame=CF((i*23+t*4)%108-54,36-(i*17+t*(result.weather=="RAIN" and 45 or 8))%34,i*19%65-32)
		end
		-- the fans move at most 15 times a second on a phone, 30 on a computer (each part moved costs, and nobody can tell)
		if fansAt and t-fansAt<(layout.phone==true and 1/15 or 1/31) and t>=fansAt then return end
		fansAt=t
		local visitorScored=side==((result.challenge or result.stadium and result.stadium.theirs) and 1 or -1)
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
	local TV_HEIGHT,TV_BACK,TV_FOV=25,45,40
	-- (Mark, 25 Dec: "the pitch didn't look twice the size": back and up, so more of it is in the picture. A phone less, so the men stay easy to see)
	if GZ>0 then if layout.phone==true then TV_HEIGHT,TV_BACK=34,66 else TV_HEIGHT,TV_BACK=40,80 end end
	local camClock=0
	-- ease = glide there (SMOOTH.camera) instead of cutting; the first call after a while still cuts
	-- THREE LIVE CAMERAS: TV (up on the touchline), ATTACK (behind the goal, looking back at the box) and RUNNER (low
	-- behind a man clean through). Clean cuts between them, never a swoop, always from the near touchline's side so left
	-- stays left. Reduced Motion and the real pitch: TV only.
	local okCalm,calmNow=pcall(function() return game:GetService("GuiService").ReducedMotionEnabled end)
	cut.calm=okCalm and calmNow==true
	cut.off=world~=nil or cut.calm
	-- the TV camera: closer in than it was (40), and closer still as the ball nears a goal
	function cut.zoom(p) return TV_FOV-2-5*math.clamp((math.abs(p.X)-12-GX)/24,0,1) end
	-- (25 Dec: on the big pitch it comes along with the ball from side to side too, so he's always about the same size)
	function cut.tv(p)
		if GZ<=0 then return CFrame.lookAt(V(p.X*.72,TV_HEIGHT,TV_BACK),V(p.X*.8,0,p.Z*.4)) end
		return CFrame.lookAt(V(p.X-math.clamp(p.X*.28,-19,19),TV_HEIGHT,math.min(TV_BACK+p.Z*.75,GZ+46)),V(p.X-math.clamp(p.X*.2,-13,13),0,p.Z*.8))
	end
	-- A CHANCE IS SEEN FROM CLOSE UP (Mark, 23 Dec: "keep working towards this"): LOW, behind the man about to hit it with the goal in
	-- front of him, or BOX, in tight on the penalty area from the touchline's side. A clean cut there about a second
	-- before he hits it, and it stays for what comes of it.
	-- up over everybody's heads (12), on the inside of him, so he's never in front of the goal
	function cut.behind(d,boot)
		local side=boot.Z>=0 and -1 or 1
		local back=V(d*(52+GX)-boot.X,0,side*2-boot.Z).Unit
		-- (a shot from a long way out: lower and further behind him, and zoomed in (chance), so he and the goal both show up)
		local far=math.clamp(((50+GX)-boot.X*d-20)/35,0,1)
		return V(boot.X-back.X*(18+8*far),12-3*far,boot.Z-back.Z*(18+8*far)+side*4),44-13*far
	end
	function cut.chance(low,d,boot,ball2,ease)
		local want,fov
		if low then
			cut.lens,fov=cut.behind(d,boot)
			want=CFrame.lookAt(cut.lens,V(d*(51+GX),1,0):Lerp(V(ball2.X,1,ball2.Z),.35))
		else
			cut.lens=V(d*(27+GX),14,29+CZ)
			want=CFrame.lookAt(cut.lens,V(d*(43+GX),1.5,0):Lerp(V(ball2.X,1.5,ball2.Z),.3))
			fov=40
		end
		local now=os.clock()
		if cut.view~="CHANCE" then cut.view,cut.at,cut.d,ease="CHANCE",now,d,nil cam.FieldOfView=fov end
		cam.CFrame=ease and cam.CFrame:Lerp(want,1-math.exp(-4*math.min(ease,.1))) or want
	end
	local function camera(p,close,ease)
		if cut.view~="TV" then cut.view,cut.at,ease="TV",os.clock(),false end
		local want
		if close then
			local x=GZ>0 and p.X-math.clamp(p.X*.22,-15,15) or p.X*.78
			want=CFrame.lookAt(V(x,21,34+CZ*.5+(GZ>0 and p.Z*.4 or 0)),V(x,1,p.Z*(GZ>0 and .8 or .54)))
		else
			-- the same TV angle as live play, so nothing jumps to a high wide shot
			want=cut.tv(p)
		end
		local now=os.clock()
		local dt=now-camClock
		camClock=now
		if ease and dt<.3 then cam.CFrame=cam.CFrame:Lerp(want,1-math.exp(-SM.camera*dt)) else cam.CFrame=want end
	end

	-- LIVE TV PLAY: between the big moments the players never freeze. The ball is always at somebody's feet
	-- (live.owner) or on its way to somebody (live.fly): he carries it, then finds a team-mate. Two or three of his
	-- side make runs, the nearest opponent closes him down, everyone else keeps his shape and watches.
	-- A TV camera high up on the touchline glides after it.
	local live={on=false,target=pose(0,0),side=nil,holdUntil=0,runs={},runsAt=0}
	-- nobody has it in his hands any more (a new scene)
	function cut.letGo()
		live.hands=0
		for _,a in ipairs(actors) do a.hold,a.high=nil,nil end
	end
	-- the kicking leg about the moment boot meets ball: u = -1 (leg back) .. 0 (contact) .. 1 (followed through)
	local function swingAt(u)
		if math.abs(u)>1 then return nil end
		return u<-.25 and -.58*math.sin((u+1)*math.pi/.75) or 1.08*math.sin((u+.25)*math.pi/1.25)
	end
	local STRIKE=.2 -- live play: seconds from starting the swing to the ball leaving his boot
	-- from p towards q, at most m studs
	local function toward(p,q,m)
		local v=V(q.X-p.X,0,q.Z-p.Z)
		local l=v.Magnitude
		if l<=m then return pose(q.X,q.Z) end
		return pose(p.X+v.X/l*m,p.Z+v.Z/l*m)
	end
	-- where he plants himself to hit a ball at b along u (a flat unit vector), and the way he faces
	local function standFor(b,u) return pose(b.X-u.X*1.3+u.Z*.44,b.Z-u.Z*1.3-u.X*.44),math.atan2(-u.X,-u.Z) end
	local function wayTo(p,q,d)
		local v=V(q.X-p.X,0,q.Z-p.Z)
		return v.Magnitude>.3 and v.Unit or V(d or 1,0,0)
	end
	local function onPitch(p,x,z) return pose(math.clamp(p.X,-(x or 44)-GX,(x or 44)+GX),math.clamp(p.Z,-(z or 27)-GZ,(z or 27)+GZ)) end
	local function plays(a) return a.line~="BENCH" and a.line~="REF" end
	local function flat(p) return V(p.X,0,p.Z).Magnitude end
	-- the man (side 1/-1, or nil for either) nearest to p; never a keeper unless there's nobody else
	local function nearestTo(p,side,skip)
		local best,bd
		for _,a in ipairs(actors) do
			if a.line~="BENCH" and a.line~="GK" and a.line~="REF" and a~=skip and (not side or a.side==side) then
				local d=flat(a.p-p)
				if not bd or d<bd then best,bd=a,d end
			end
		end
		return best,bd
	end
	-- start one: he faces towards `to` as far as he can without a flick round
	local function tackle(a,kind,to,other)
		if a.act or a.fall or a.line=="GK" or not a.yaw then return end
		local way=wayTo(a.p,to,a.side)
		local off=(math.atan2(-way.X,-way.Z)-a.yaw+math.pi)%(2*math.pi)-math.pi
		local yaw=a.yaw+math.clamp(off,-1.1,1.1)
		local s1=1
		if other then s1=(other.p-a.p):Dot(V(math.cos(yaw),0,-math.sin(yaw)))>0 and -1 or 1 end -- which side of him the other man is
		a.act={kind=kind,t=MatchDay.TACKLES[kind],secs=MatchDay.TACKLES[kind].secs,s=0,w=0,yaw=yaw,s1=s1,v=a.v.Magnitude,way=V(-math.sin(yaw),0,-math.cos(yaw))}
		a.kickAt=nil
		live.acts=(live.acts or 0)+1
		return a.act
	end
	-- which tackle: a's on his way to win it off b
	local function tackleFor(a,b)
		local pace=a.v.Magnitude
		local on=b.v.Magnitude>1 and b.v.Unit or V(-math.sin(b.yaw or 0),0,-math.cos(b.yaw or 0))
		local front=wayTo(b.p,a.p,a.side):Dot(on) -- 1 = he's in front of him, -1 = behind him
		local same=pace>1 and a.v.Unit:Dot(on) or 0
		if a.p.X*a.side<-(29+GX) and pace>5 then return "last" end -- near his own goal
		if same>.75 and math.abs(front)<.75 and pace>3.5 then return "shoulder" end -- shoulder to shoulder
		if pace>7.5 and front<.8 then return "slide" end
		if front>.45 then return "block" end
		return "poke"
	end
	local function hasIt(a,t,fly)
		local from=live.owner
		if from and from.side~=a.side and a.line~="GK" then -- won off him
			local kind=tackleFor(a,from)
			if tackle(a,kind,kind=="shoulder" and a.p+a.v or pos,from) and from.line~="GK" then
				local act=tackle(from,kind=="shoulder" and "rocked" or "hurdle",from.p+from.v)
				if act and kind=="shoulder" then act.s1=a.act.s1*-1 end
			end
		elseif fly and fly.kicker and fly.kicker.side~=a.side and fly.h==0 then tackle(a,"intercept",fly.from) -- the pass was never his
		end
		live.owner,live.fly=a,nil
		live.holdUntil=t+MV.hold[1]+math.random()*(MV.hold[2]-MV.hold[1])
		if a.line=="GK" then live.holdUntil=t+.9 end
		if a.act then live.holdUntil=math.max(live.holdUntil,t+a.act.secs+.1) end -- up on his feet first
	end
	-- the ball leaves for a man: to where he WILL be, and he goes to meet it
	-- a ball to be headed: it's still head high when it gets to `meet` (its own arc goes on past it if nobody gets there)
	function cut.high(fly,meet)
		fly.h=math.max(fly.h,8)
		local u=1-math.asin(math.min(1,MatchDay.HEADER.high/fly.h))/math.pi
		fly.headU,fly.meet=u,meet
		fly.secs=math.max(.6,fly.secs)/u -- (a short one is chipped up to him)
		fly.to=pose(fly.from.X+(meet.X-fly.from.X)/u,fly.from.Z+(meet.Z-fly.from.Z)/u)
	end
	-- who a header drops to: a header only goes MatchDay.HEADER.far, so the best placed man up the pitch inside that
	function cut.headTo(a)
		local far=MatchDay.HEADER.far
		local f=live.focus
		if f and f~=a and plays(f) and f.line~="GK" and flat(f.p-a.p)>5 and flat(f.p-a.p)<far+4 then return f end
		local best,bs
		for _,b in ipairs(actors) do
			if b~=a and plays(b) and b.side==a.side and b.line~="GK" then
				local d=flat(b.p-a.p)
				local v=(b.p.X-a.p.X)*a.side*.5-math.abs(d-18)*.3
				if d>6 and d<far and (not bs or v>bs) then best,bs=b,v end
			end
		end
		return best
	end
	-- up he goes (and the nearest man against him goes up with him)
	function cut.leap(a,ball2,alone)
		tackle(a,"header",ball2)
		if alone then return end
		local b,far=nearestTo(a.p,-a.side,a)
		if b and far<6 then tackle(b,"header",ball2) end
	end
	local function passTo(man,t,lob)
		local from=pos
		local far=flat(man.p-from)
		lob=lob or far>30
		local speed=lob and math.clamp(far/1.5,MV.lob,GX>0 and 62 or 52) or MV.pass[1]+(MV.pass[2]-MV.pass[1])*math.min(1,far/30)
		local to=man.p
		for _=1,2 do to=onPitch(man.p+man.v*(flat(to-from)/speed)*.8,46,29) end
		local kicker=live.owner
		if kicker and kicker~=man then
			local u=wayTo(from,to,kicker.side)
			kicker.kickAt,kicker.kickYaw=t,math.atan2(-u.X,-u.Z) -- he turns to where it's going and hits it that way
			if kicker.act then kicker.act.secs=math.min(kicker.act.secs,kicker.act.s+kicker.act.t.up) end -- (out of his tackle for it)
			if kicker.line=="GK" then sound("kick") end
		end
		live.fly={man=man,speed=speed,kicker=kicker~=man and kicker or nil,from=from,to=to,at=t+(kicker and STRIKE or 0),secs=math.max(.18,flat(to-from)/speed),h=lob and math.clamp(far*.24,4,9) or 0}
		-- some long ones are met in the air: always when the words say he heads it, never when they say he's on the ball
		local H=MatchDay.HEADER
		if lob and far>(live.heads==man and 7 or 16) and man.line~="GK" and not man.act and (live.heads==man or live.focus~=man and math.random()<H.chance) then cut.high(live.fly,to) end
		live.heads=nil
		live.owner,live.side=nil,man.side
		live.runsAt=0
	end
	-- his to win, and he's not far off: he goes in for it (a proper tackle) before anybody just cuts the pass out. true = he's on his way
	local function winning(a,t)
		if a.line=="GK" or a.act or a.fall or flat(a.p-pos)>MV.winFrom then return false end
		if live.winner~=a or t>live.winTill+.3 then live.winner,live.winTill=a,t+MV.winSecs end
		if t>=live.winTill then return false end
		live.presser,live.pressUntil=a,live.winTill
		return true
	end
	-- who he picks out: near enough, not closely marked, more often forwards and towards where this attack is going
	local function pickOut(o)
		local best,bs
		local keeper=o.line=="GK"
		for _,a in ipairs(actors) do
			if plays(a) and a.side==o.side and a~=o and a.line~="GK" then
				local d=flat(a.p-o.p)
				if d>8 and d<(keeper and 60+GX or 34+GX*.5) then
					local _,mark=nearestTo(a.p,-o.side)
					local on=(a.p.X-o.p.X)*o.side
					local v=on*(keeper and .3 or .32)+math.min(mark or 9,8)*1.1-math.abs(d-(GX>0 and 20 or 17))*(keeper and 0 or .3)
						-flat(a.p-live.target)*.22+math.random()*9
					if a==live.last then v-=6 end -- not straight back, most of the time
					if live.runs[a] then v+=3 end
					if not bs or v>bs then best,bs=a,v end
				end
			end
		end
		return best
	end
	-- a man on his way to goal: he picks up speed, brakes in time and turns in a curve. Returns where he is next.
	local function steer(a,goal,top,dt)
		local to=V(goal.X-a.p.X,0,goal.Z-a.p.Z)
		local d=to.Magnitude
		local pace=math.min(top,math.sqrt(2*MV.brake*.55*d))
		-- he turns towards it first and pushes off as he comes round (no running sideways); a step or two he just takes
		a.heading=nil
		if d>1.2 and a.yaw then
			a.heading=math.atan2(-to.X,-to.Z)
			local on=math.cos(a.heading-a.yaw)
			pace=pace*(on>.9 and 1 or .12+.88*math.clamp((on+.1),0,1)^1.5)
		end
		local want=d>.05 and to/d*pace or V()
		local change=want-a.v
		local most=(want.Magnitude<a.v.Magnitude and MV.brake or MV.accel)*dt
		if change.Magnitude>most then change=change.Unit*most end
		a.v+=change
		return a.p+a.v*dt
	end
	-- THE NAME of the man on the ball, over his head (not on the real pitch). A label placed from the camera:
	-- BillboardGuis don't draw in a ViewportFrame.
	local tag
	if not world then
		tag=Instance.new("TextLabel")
		tag.Name="OnTheBall"
		tag.AnchorPoint=Vector2.new(.5,1)
		tag.BackgroundColor3=C(11,25,48)
		tag.BorderSizePixel=0
		tag.TextColor3=C(255,255,255)
		tag.Font=Enum.Font.GothamBold
		tag.TextSize=layout.phone and 13 or 14
		tag.Size=UDim2.fromOffset(80,20)
		tag.Visible=false
		tag.Parent=view
		local round=Instance.new("UICorner")
		round.CornerRadius=UDim.new(0,6)
		round.Parent=tag
	end
	local tagMan,tagFade=nil,0
	local function nameTag(a,dt)
		if not tag then return end
		if a~=tagMan then -- fade out over the last man, then in over this one
			tagFade=math.max(0,tagFade-dt*6)
			if tagFade==0 then
				tagMan=a
				if a then
					local name=string.match(tostring(a.name),"(%S+)%s*$") or tostring(a.name)
					tag.Text=name
					tag.Size=UDim2.fromOffset(#name*(layout.phone and 8 or 9)+16,20)
				end
			end
		else tagFade=math.min(1,tagFade+dt*6) end
		local m=tagMan
		local p=m and m.shown and cam.CFrame:PointToObjectSpace(at(m.shown,0,6.3,0))
		if not p or p.Z>-2 or tagFade<=0 then tag.Visible=false return end
		local size=view.AbsoluteSize
		local half=math.tan(math.rad(cam.FieldOfView/2))*-p.Z*2
		local x,y=.5+p.X/half*(size.Y/math.max(size.X,1)),.5-p.Y/half
		tag.Visible=x>.04 and x<.96 and y>.1 and y<.97
		tag.Position=UDim2.fromScale(x,y)
		tag.BackgroundTransparency=1-tagFade*.7
		tag.TextTransparency=1-tagFade
	end
	-- the ball at a man's feet: a small touch ahead each stride, taken back up as he catches it
	local function atFeet(o,touch,dt)
		local yaw=o.yaw or 0
		local m=o.shown or o.p
		touch=touch or 1.25+.5*(o.gait or 0)*(1+math.sin((o.phase or 0)*4*math.pi))
		local to=pose(m.X-math.sin(yaw)*touch,m.Z-math.cos(yaw)*touch)-pos
		to=to*(1-math.exp(-15*dt))
		if to.Magnitude>42*dt then to=to.Unit*42*dt end -- (won off somebody a few studs away: it runs to him, it doesn't jump)
		pos+=to
	end
	local liveConn
	liveConn=game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not view.Parent then liveConn:Disconnect() return end
		local clockNow=os.clock() -- the steady clock's step, the same one the men are drawn by
		if live.tickAt and clockNow>live.tickAt then dt=clockNow-live.tickAt end
		live.tickAt=clockNow
		if cut.ribbon then cut.fade(clockNow) end -- (a top scorer's trail: it fades whatever else is going on)
		if tag and (busy>0 or not live.on or live.held or live.setUntil) and tag.Visible then tag.Visible=false tagMan,tagFade=nil,0 end
		-- live.held: the match screen is waiting for you (a quick choice, your shot or save): everyone stands still
		if busy>0 or not live.on or live.held or (not world and not view.Visible) then return end
		-- (21 Dec) WATCH ON PITCH hides the window, not the view: the world copy plays, so this one rests
		if not world then local sg=view:FindFirstAncestorOfClass("ScreenGui") if sg and not sg.Enabled then return end end
		if live.setUntil and os.clock()<live.setUntil then return end -- a corner / free kick is set up: hold it
		if live.settle then scene.settle() end
		if hz then -- LIVE PITCH on a phone: fewer updates a second
			live.acc=(live.acc or 0)+dt
			if not world then
				live.pace=(live.pace or 1/60)+(math.min(dt,.1)-(live.pace or 1/60))*(1-math.exp(-dt/2))
				if live.pace>1/50 then hz=math.min(hz,MatchDay.PHONE_SLOW_HZ) end
			end
			-- half a frame's grace: every 2nd frame is every 2nd frame, never 2, 3, 2, 3 (that stuttered: 24 a second, uneven)
			if live.acc<1/hz-dt*.5 then return end
			dt,live.acc=live.acc,0
		end
		dt=math.min(dt,.1)
		local t=os.clock()
		-- the man the commentary is talking about (scene.onBall) has the ball and carries it forward
		local f=live.focus
		if f and (t>live.focusUntil or f.line=="BENCH") then live.focus,live.against,f=nil,nil,nil end
		local o=live.owner
		if o and not plays(o) then live.owner,o=nil,nil end
		if live.fly and not plays(live.fly.man) then live.fly=nil end
		-- THE KEEPER'S LONG BALL (Mark, 21 Dec: "the keeper runs out of the box with the ball instead of a long ball"):
		-- a keeper on the ball holds it in his box a moment, then kicks it long to a team-mate up the pitch
		if f and (f.line=="GK" or live.hoof==f and o==f) and live.gkKickAt and t>=live.gkKickAt then
			live.gkKickAt=nil
			if live.hoof then live.hoof=nil sound("kick") end
			local far=live.gkReceiver
			if far and far.line~="BENCH" then
				live.owner=f
				live.focus,live.against,f=far,nil,far
				live.focusUntil=math.max(live.focusUntil,t+2)
				passTo(far,t,true)
				live.fly.secs=math.max(MatchDay.LONG_BALL,flat(live.fly.to-live.fly.from)/62) -- (the big pitch: further to go, no bullets)
				live.focusUntil=math.max(live.focusUntil,t+live.fly.secs+.8)
				live.target=pose(math.clamp(far.p.X+far.side*8,-40-GX,40+GX),far.p.Z)
			end
		end
		o=live.owner
		if f and o~=f and not (live.fly and live.fly.man==f) then
			-- the named man gets it: he takes it off the man on the ball if he's there, or it's played to him
			local fly=live.fly
			if flat(pos-f.p)<MV.press+.4 then hasIt(f,t)
			elseif fly and t<fly.at and fly.kicker and plays(fly.kicker) then -- he hasn't hit it yet: he picks this man out instead
				local by,at=fly.kicker,fly.at
				live.owner=by
				passTo(f,t,live.heads==f and flat(f.p-pos)>7 or nil)
				if live.fly.kicker then live.fly.at,by.kickAt=at,at-STRIKE end
			elseif fly or not o and not live.restart then
				-- THE BALL NEVER TURNS ROUND BY ITSELF (Mark, 25 Dec: "bounces off a player who isn't there"; "he passed it, ran at them anyway,
				-- then had the ball again"): it was sent off to the named man half way through somebody else's pass. Now that pass gets
				-- there (or the nearest man picks a loose one up), and he plays it on first time.
				live.focusUntil=math.max(live.focusUntil,(fly and fly.at+fly.secs or t)+1.2)
				if live.fly then live.fly.first=true end
			elseif live.heads==f or not (o and o.side~=f.side and winning(f,t)) then passTo(f,t,live.heads==f and flat(f.p-pos)>7 or nil) end
		elseif o and not f and live.side and o.side~=live.side then
			-- the other side's attack now: the nearest of them nicks it, or cuts out the pass
			local thief,d=nearestTo(pos,live.side,live.beaten and live.beaten.act and live.beaten or nil)
			if thief then if d<MV.press+.4 then hasIt(thief,t) elseif not winning(thief,t) then passTo(thief,t) end end
		elseif o and not f and t>=live.holdUntil then
			local mate=live.kickTo or pickOut(o)
			live.kickTo=nil
			if mate then live.last=o passTo(mate,t,o.line=="GK") else live.holdUntil=t+.4 end
		end
		o=live.owner
		-- the ball itself
		local lift,was=0,pos
		-- a keeper with the ball has it in his arms
		local held=o and o.line=="GK"
		-- (live.hands: 0 on the grass, 1 in live.keep's gloves. It comes up to them once it's got to him, and drops to his boot when he kicks it)
		local got=held and (live.keep==o and live.hands>.5 or flat(o.p-pos)<3.2)
		if got then live.keep=o elseif live.keep and flat(live.keep.p-pos)>5 then live.hands=0 end
		live.hands=(live.hands or 0)+((got and 1 or 0)-(live.hands or 0))*(1-math.exp(-(got and MatchDay.HANDS.gather or MatchDay.HANDS.drop)*dt))
		for _,a in ipairs(actors) do if a.line=="GK" then a.hold=held and a==o or nil end end
		local fly=live.fly
		local chaser
		if fly and fly.kicker and t<fly.at and plays(fly.kicker) then
			chaser=fly.man
			atFeet(fly.kicker,1.25,dt) -- still his until his boot meets it
			fly.from=pos
			fly.secs=math.max(fly.secs,flat(fly.to-pos)/fly.speed) -- (he's moved while he swung: the ball keeps its speed, it doesn't rush)
		elseif fly then
			chaser=fly.man
			if fly.h==0 and chaser.line~="GK" then chaser.trapAt=fly.at+fly.secs end
			local u=math.clamp((t-fly.at)/fly.secs,0,1)
			if fly.headU and not fly.up and u<fly.headU and (fly.headU-u)*fly.secs<=MatchDay.HEADER.before then
				fly.up=true
				if flat(chaser.p-fly.meet)<MatchDay.HEADER.near+2 then fly.leapt=true cut.leap(chaser,fly.from) end
			end
			local e=fly.h>0 and u or u*(1.16-.16*u) -- a ball on the grass slows a little
			local meet=chaser.shown or chaser.p
			if u>.6 and not fly.headU and flat(meet-fly.to)<3.4 then fly.to=fly.to:Lerp(pose(meet.X,meet.Z),1-math.exp(-4.5*dt)) end
			pos=fly.from:Lerp(fly.to,e)
			lift=math.sin(u*math.pi)*fly.h+(fly.h0 or 0)*(1-u)
			if fly.leapt and u>=fly.headU and flat(chaser.p-pos)<MatchDay.HEADER.near then
				-- off his head: away to a team-mate, further up the pitch if there is one
				live.owner,live.side=chaser,chaser.side
				-- (if the words have just named somebody it drops to him, on either side: a header often does)
				local mate=cut.headTo(chaser)
				live.owner=nil
				if live.focus==chaser then live.focus,live.against=nil,nil end
				sound("kick")
				live.headers=(live.headers or 0)+1
				if mate then
					local to=onPitch(mate.p+mate.v*.5,46,29)
					live.last=chaser
					live.fly={man=mate,speed=34,kicker=chaser,from=pos,to=to,at=t,secs=math.max(.45,flat(to-pos)/34),h=2.5,h0=lift}
				else live.fly=nil live.chase=chaser end
			elseif u>=1 then
				live.fly=nil
				if flat(chaser.p-pos)<MV.reach+1 then hasIt(chaser,t,fly) else live.chase=chaser end
			end
		elseif o then
			atFeet(o,held and .8,dt)
		elseif not live.restart then
			-- loose: whoever's nearest goes and gets it
			chaser=live.chase
			if not chaser or not plays(chaser) then chaser=nearestTo(pos,live.side) live.chase=chaser end
			if chaser and flat(chaser.p-pos)<MV.reach then live.chase=nil hasIt(chaser,t) end
		end
		-- live play never carries it over the line into the net: only a goal does that (and then it stays in there till the kick off:
		-- it used to be pulled back out on to the line)
		if not live.restart and math.abs(pos.Z)<HALF+1.5 then pos=V(math.clamp(pos.X,-47.6-GX,47.6+GX),pos.Y,pos.Z) end
		local rolled=V(pos.X-was.X,0,pos.Z-was.Z)
		live.roll=(live.roll or 0)+rolled.Magnitude/.71
		if rolled.Magnitude>.02 then live.rollTo=math.atan2(-rolled.X,-rolled.Z) end
		local inHands=live.keep and live.hands>.01 -- (then it's drawn once he has been, below)
		-- a ball in the air that nobody's passed any more (the words moved on, a header to nobody) falls: it doesn't snap to the grass
		-- (seen in Studio, 29 Dec: 8 studs in one frame). Not when it's just been put somewhere else.
		if not fly and not inHands and flat(ball.Position-pos)<4 then lift=math.max(lift,math.min(ball.Position.Y-2.2,12)-35*math.min(dt,.05)) end
		if not inHands then ball.CFrame=CF(at(pos,0,.7+lift,0))*CFrame.Angles(0,live.rollTo or 0,0)*CFrame.Angles(-live.roll%(2*math.pi),0,0) end
		local withIt=(o or chaser) and (o or chaser).side or live.side
		-- runs into space for the side on the ball, picked again every few seconds
		if t>=live.runsAt then
			live.runsAt=t+2.2+math.random()*1.4
			live.runs={}
			local list={}
			for _,a in ipairs(actors) do
				if withIt and plays(a) and a.side==withIt and a.line~="GK" and a~=o and a~=chaser then
					table.insert(list,{a,a.p.X*a.side+math.random()*30-flat(a.p-pos)*.4})
				end
			end
			table.sort(list,function(x,y) return x[2]>y[2] end)
			for i=1,math.min(MV.runners,#list) do
				local a=list[i][1]
				-- a man already deep doesn't stand on the keeper: he drops out for it, or spins away wide
				if a.p.X*a.side>30+GX then
					live.runs[a]=math.random()<.5 and onPitch(pose(a.side*(20+GX+math.random()*7),a.p.Z*.6+(math.random()-.5)*12),42)
						or onPitch(pose(a.side*(30+GX+math.random()*8),(a.p.Z>=0 and 1 or -1)*(12+math.random()*9)*KZ),42)
				else live.runs[a]=onPitch(pose(math.max(a.p.X*a.side,pos.X*a.side)*a.side+a.side*(6+math.random()*12),a.base.Z*.75+a.p.Z*.25+(math.random()-.5)*12),42) end -- (up his own side of the pitch, not all into the middle)
			end
		end
		-- the shape goes with where play is heading, not with every pass: the ball eased over a second or so
		live.eye=live.eye and live.eye:Lerp(pos,1-math.exp(-1.1*dt)) or pos
		live.lean=(live.lean or 0)+((withIt or 0)-(live.lean or 0))*(1-math.exp(-1.1*dt))
		-- MARKING: with the ball in their half the defenders take a man each and go with him; when it goes back out they
		-- let go and step up together (their shape follows the ball)
		if t>=(live.marksAt or 0) then
			live.marksAt=t+1.1
			live.marks={}
			if withIt and pos.X*withIt>8+GX*.15 then
				local taken={}
				for _,a in ipairs(actors) do
					if plays(a) and a.side==-withIt and a.line=="DEF" then
						local best,bs
						for _,b in ipairs(actors) do
							if plays(b) and b.side==withIt and b.line~="GK" and b~=o and not taken[b] and b.p.X*withIt>6 then
								local far=flat(b.p-a.p)-(a.marking==b and 5 or 0)
								if far<(GX>0 and 36 or 20) and (not bs or far<bs) then best,bs=b,far end
							end
						end
						a.marking=best
						if best then taken[best]=true live.marks[a]=best end
					end
				end
			end
		end
		-- the nearest opponent closes the man on the ball down (the same one for a moment, so two don't swap about)
		if withIt and (not live.presser or t>=live.pressUntil or live.presser.side==withIt or not plays(live.presser)) then
			live.presser,live.pressUntil=nearestTo(pos,-withIt,live.beaten and live.beaten.act and live.beaten or nil),t+1.2
		end
		local presser=live.winner and t<live.winTill and o and o.side~=live.winner.side and live.winner or f and live.against or withIt and live.presser or nil
		-- a free kick (or the kick off): till it's taken they back off, nobody closes the ball down. (29 Dec: one stood three studs from it,
		-- and the man coming to take it couldn't get by him for up to four seconds)
		if not o and not fly and live.kickUntil and t<live.kickUntil and presser and presser.side~=live.kickSide then presser=nil end
		-- now and then he dives in and misses: the man on the ball is past him, and somebody else has to come across
		live.missAt=live.missAt or t+2+math.random()*3
		if o and o.line~="GK" and not o.act and presser and plays(presser) and not presser.act and t>=live.missAt and o.v.Magnitude>4 and t<live.holdUntil then
			local d=flat(presser.p-o.p)
			if d<3.8 and (presser.p-o.p):Dot(o.v)>-1.5*o.v.Magnitude then
				local kind=presser.v.Magnitude>6 and "miss" or "lunge"
				if tackle(presser,kind,o.p-o.v.Unit*2.4,o) then
					live.missAt=t+6+math.random()*7
					live.beaten,live.presser=presser,nil
				end
			end
		end
		for i,a in ipairs(actors) do
			if a.line~="BENCH" then
				local goal,top
				if a==o and a.line=="GK" then
					-- a keeper with the ball stays in his box (the long ball is coming)
					goal,top=pose(a.base.X+a.side*2,a.p.Z*.6),MV.walk
				elseif a==o then
					-- on the ball: carry it towards their goal, inside when he runs out of pitch
					local x=a.p.X*a.side
					goal,top=pose(math.min(x+9,37+GX)*a.side,x>30+GX and a.p.Z*.3 or a.p.Z*.85),MV.dribble
				elseif a==chaser then
					goal,top=fly and (fly.meet and not (fly.up and not fly.leapt) and fly.meet-wayTo(fly.meet,fly.from,1)*MatchDay.HEADER.out or fly.to) or pose(pos.X,pos.Z),MV.sprint
					if not fly and not o then
						-- going for a loose ball with a man stood in the way: round him (29 Dec: he ran up against him and stood there for seconds)
						local to=V(goal.X-a.p.X,0,goal.Z-a.p.Z)
						local far=to.Magnitude
						if far>MV.reach then
							local u,near=to/far,nil
							for _,b in ipairs(actors) do
								if b~=a and b.line~="BENCH" and b.p then
									local r=V(b.p.X-a.p.X,0,b.p.Z-a.p.Z)
									local along=r:Dot(u)
									local off=u*along-r -- from him out to the way there
									if along>0 and along<math.min(far,6) and off.Magnitude<MatchDay.SPACE+.2 and (not near or along<near) then
										near=along
										goal=b.p+(off.Magnitude>.1 and off.Unit or V(-u.Z,0,u.X))*(MatchDay.SPACE+1)
									end
								end
							end
						end
					end
				elseif a==presser and a.line~="GK" then
					-- goal side of him, close enough to bother him
					local m=o and o.p or pos
					local near=(not o or live.winner==a and t<live.winTill or t>live.holdUntil-MV.goIn or t>=(live.missAt or 0)-.4) and MV.press or MV.jockey
					goal=pose(m.X-a.side*near,m.Z*.97)
					top=flat(goal-a.p)>5 and MV.sprint or MV.dribble
				elseif a.line=="GK" then
					-- on his line, a step across with the ball; if he's been drawn away he runs home
					-- (24 Dec: and a few steps off it while the ball is up the other end, so he's on the move like everybody else)
					goal=pose(a.base.X-a.side*MV.out*math.clamp((math.abs(pos.X-a.base.X)-28)/45,0,1),pos.Z*.18)
					local out=flat(goal-a.p)
					top=out>9 and MV.sprint or out>2.5 and MV.jog or MV.walk
				elseif a.line=="REF" then
					-- the referee follows play from about 9 studs across from the ball, never on it
					goal=pose(math.clamp(pos.X*.8-4,-40-GX,40+GX),math.clamp(pos.Z+(pos.Z>0 and -13 or 13),-26-GZ,26+GZ))
				elseif live.marks[a] and plays(live.marks[a]) then
					-- goal side of his man, a step towards the ball
					local m=live.marks[a]
					local to=V(-a.side*(51+GX)-m.p.X,0,-m.p.Z*.6)
					goal=m.p+to.Unit*MV.mark
					local dg=flat(goal-a.p)
					top=dg>5 and MV.sprint or dg>1.6 and MV.run or MV.jog
				elseif live.runs[a] then
					goal,top=live.runs[a],MV.sprint
				else
					-- hold the shape and shift with the ball; each man looks about and drifts in his own time
					if not a.driftAt or t>=a.driftAt then
						a.driftAt=t+5+math.random()*7
						a.drift=V((math.random()-.5)*5,0,(math.random()-.5)*5)
					end
					goal=onPitch(at(a.base,live.eye.X*SHAPE[3]+(1+3*live.lean*a.side)*a.side,0,live.eye.Z*SHAPE[4])+a.drift,46,29)
				end
				if plays(a) and a.line~="GK" and a~=o and a~=chaser and a~=presser and not live.marks[a] then
					-- room between team-mates
					for _,b in ipairs(actors) do
						if b~=a and plays(b) and b.p and live.marks[b]~=a then
							local room=b.side~=a.side and MV.clear or GX>0 and MV.apart*1.5 or MV.apart
							local off=V(goal.X-b.p.X,0,goal.Z-b.p.Z)
							local m=off.Magnitude
							if m<room and m>.1 then goal=goal+off/m*(room-m)*.6 end
						end
					end
				end
				if a.line~="GK" and a.line~="REF" and a~=o and a~=chaser and a~=presser then
					-- room for the keepers
					for _,b in ipairs(actors) do
						if b.line=="GK" then
							local off=V(goal.X-b.p.X,0,goal.Z-b.p.Z)
							if off.Magnitude<MV.room+.6 then
								off=off.Magnitude>.1 and off.Unit or V(b.side,0,0)
								if off.X*b.side<.35 then off=V(b.side*.7,0,off.Z>=0 and .7 or -.7).Unit end
								goal=pose(b.p.X+off.X*(MV.room+.6),b.p.Z+off.Z*(MV.room+.6))
							end
						end
					end
				end
				-- room round the ball: where it is, or where it's on its way to
				if a.line~="GK" and a~=o and a~=chaser and a~=presser and a~=f and not (fly and a==fly.kicker and t<fly.at+.4) then
					local hub=fly and fly.to or o and o.p or pos
					local K=MV.space
					local keep=a.line=="REF" and K.ref or live.marks[a] and K.marker or a.side==withIt and K.mate or K.opp
					local off=V(goal.X-hub.X,0,goal.Z-hub.Z)
					if off.Magnitude<keep then
						local mine=V(a.p.X-hub.X,0,a.p.Z-hub.Z) -- the way out is the side he's already on, never through the middle
						if mine.Magnitude<.5 then mine=V(a.base.X-hub.X,0,a.base.Z-hub.Z) end
						if mine.Magnitude<.5 then mine=V(-(a.side or 1),0,1) end
						local way=mine.Unit*.7+off/keep
						if way.Magnitude<.1 then way=mine end
						way=way.Unit
						local out=onPitch(pose(hub.X+way.X*keep,hub.Z+way.Z*keep),44,28)
						if flat(out-hub)<keep*.8 then -- the line's in the way: along it, towards his own half
							out=onPitch(pose(hub.X-(a.side or 1)*keep,hub.Z*.8),44,28)
						end
						goal=out
						if flat(a.p-hub)<keep-2 then a.moving=true top=top and math.max(top,MV.jog) end
					end
				end
				local kicking=a.kickAt and a.kickYaw and t<a.kickAt+STRIKE+.1
				if kicking then goal,top=at(a.p,-math.sin(a.kickYaw)*2,0,-math.cos(a.kickYaw)*2),MV.walk end -- a step into it
				local act=a.act
				if act and act.way and act.t.way<=1 then -- in a tackle: he goes with it until his speed runs out
					goal=a.p+act.way*6
					top=act.v*math.max(0,1-act.s/(act.secs*act.t.way))
				end
				if a.fall then -- brought down: he gets up before he does anything else
					goal,top=a.p,0
				end
				if not top then
					-- off the ball: stand and watch until he's out of place, then as fast as it needs
					local d=flat(goal-a.p)
					if d>3.4 then a.moving=true elseif d<.7 then a.moving=nil end
					if not a.moving then goal,top=a.p,0
					else top=math.clamp(d*1.3,MV.walk*.8,MV.run) end
				end
				top=top*(1-.34*(a.limpW or 0))*(1-.14*(a.tired or 0)) -- (sore or tired: he can't go as fast)
				local nextP=steer(a,goal,top,dt)
				-- he sees a man coming and eases round him: the nearer they are, the slower they may close (the push below is
				-- only for when that isn't enough)
				for _,b in ipairs(actors) do
					if b~=a and b.line~="BENCH" and b.p then
						local d=V(a.p.X-b.p.X,0,a.p.Z-b.p.Z)
						local m=d.Magnitude
						-- (24 Dec: he used to see him at 5.5 studs and lose up to 4 studs a second every frame: a sudden stop. Now he
						-- sees him from further off and slows no harder than legs can: MV.ease studs a second, every second)
						if m<9 and m>.05 then
							local away=d/m
							local bv=b.v or V()
							local over=-(a.v-bv):Dot(away)-math.sqrt(MV.ease*1.1*math.max(0,m-MatchDay.SPACE-.1))
							if over>0 then
								local side=V(-away.Z,0,away.X)
								local way=a.v:Dot(side)
								a.v+=away*math.min(over*.5,MV.ease*dt)+side*(way>=0 and 1 or -1)*math.min(over*.2,MV.ease*.4*dt)*math.min(1,a.v.Magnitude/6)
							end
						end
					end
				end
				if a.v.Magnitude>MV.sprint then a.v=a.v.Unit*MV.sprint end
				if a.heading and a.v.Magnitude>4 then -- going round somebody: he faces the way he's really going
					local h=math.atan2(-a.v.X,-a.v.Z)
					if math.cos(h-a.heading)>.3 then a.heading=h end
				end
				nextP=a.p+a.v*dt
				-- KEEP APART (Mark, 20 Dec: "player tearing"): quicker men ran into each other and two bodies drew
				-- through one another. Nobody steps inside another man's space (SPACE studs, centre to centre).
				for _,b in ipairs(actors) do
					if b~=a and b.line~="BENCH" and b.p then
						local d=V(nextP.X-b.p.X,0,nextP.Z-b.p.Z)
						local m=d.Magnitude
						local space=(b.line=="GK" and b.side==a.side and a~=o and a.line~="REF" and MV.room-.4) or MatchDay.SPACE
						if m<space then
							local away=m>.05 and d/m or V(a.side or 1,0,(i%2==0) and 1 or -1).Unit
							nextP=V(b.p.X,nextP.Y,b.p.Z)+away*(m>MatchDay.SPACE-.35 and math.min(space,m+6*dt) or MatchDay.SPACE-.35)
							-- he can't run through him: what's left of his speed goes round. (24 Dec: only what he's faster than
							-- the man in front: he used to lose ALL of it behind a man running the same way, and stop dead)
							local into=(a.v-(b.v or V())):Dot(away)
							if into<0 then a.v-=away*into end
						end
					end
				end
				local swing
				if a.kickAt then
					local u=(t-a.kickAt-STRIKE)/.19
					if u>1 then a.kickAt=nil else swing=swingAt(u) end
				end
				move(a,nextP,t,false,swing,nil,kicking and a.kickYaw or act and act.way and act.t.way<=1 and act.yaw or nil)
			end
		end
		if inHands then ball.CFrame=CF(at(pos,0,.7+lift,0):Lerp(cut.hands(live.keep),live.hands))*CFrame.Angles(0,live.rollTo or 0,0)*CFrame.Angles(-live.roll%(2*math.pi),0,0) end
		cut.trail(o,t)
		-- the TV camera: up on the touchline, gliding after the ball
		local d=withIt or 1
		local up=pos.X*d
		local man=o and (o.shown or o.p) or cut.view=="RUNNER" and pos or nil -- (he's lost it: the camera stays on the ball a moment, no quick cut)
		local function viewOf(name)
			if name=="ATTACK" then
				return CFrame.lookAt(V(cut.d*(62+GX),26+CZ*.3,25+CZ*1.5),V(cut.d*(39+GX),1.5,-1):Lerp(V(pos.X,1.5,pos.Z),.5)),40
			elseif name=="RUNNER" and man then
				return CFrame.lookAt(V(man.X-cut.d*13,9.5,man.Z+6),V(man.X+cut.d*9,1.5,math.min(man.Z*.8,man.Z+5.5))),48 -- (never turned to look back at the near side: left stays left)
			end
			if name=="KICK" then return cut.kick,44 end -- the kick off: low, behind the side taking it
			return cut.tv(pos),cut.zoom(pos)
		end
		local view3="TV"
		if not cut.off then
			view3=cut.view
			-- (never while a pass is on its way; a runner's camera has nobody to follow once he's let it go)
			if cut.view=="KICK" then if t-cut.at>=1.9 then view3="TV" end
			elseif cut.view=="CHANCE" then view3="TV" -- it's over: back up to the touchline
			elseif cut.view=="ATTACK" and pos.X*cut.d<MV.leave+GX and t-cut.at>=MV.cutBack then view3="TV" -- (even while a clearance is in the air)
			elseif not fly and o and t-cut.at>=MV.cut then
				local through=o.line~="GK" and up>MV.runner and up<MV.attack+GX+6 and (o.gait or 0)>.6
				if through then
					for _,a in ipairs(actors) do
						if a.side==-d and plays(a) and a.line~="GK" and a.p.X*d>up-1.5 and math.abs(a.p.Z-pos.Z)<13 then through=false break end
					end
				end
				local wantView=through and "RUNNER" or (up>MV.attack+GX or cut.view=="ATTACK" and pos.X*cut.d>=MV.leave+GX) and "ATTACK" or "TV"
				if wantView~=cut.view then
					local was=cut.d
					if wantView~="ATTACK" or cut.view~="ATTACK" then cut.d=d end
					-- nothing in front of the lens, or he stays on the camera he's on
					if wantView=="TV" or not live.clear or live.clear(viewOf(wantView).Position,V(pos.X,3,pos.Z),o) then view3=wantView else cut.d=was end
				end
			elseif cut.view=="RUNNER" and not o and t-cut.at>=MV.cut then view3="TV"
			end
		end
		local want,fov=viewOf(view3)
		if view3~=cut.view then
			cut.view,cut.at=view3,t
			cam.CFrame,cam.FieldOfView=want,fov
		else
			cam.FieldOfView=cam.FieldOfView+(fov-cam.FieldOfView)*(1-math.exp(-2*dt))
			cam.CFrame=cam.CFrame:Lerp(want,1-math.exp(-(view3=="RUNNER" and 6 or 2.4)*dt))
		end
		live.view=view3
		camClock=t
		nameTag(o or (chaser and fly and chaser) or nil,dt)
		atmosphere(t)
	end)
	-- KICK OFF AGAIN after a goal: a cut to both sides on their kick-off spots, the side that let it in on the ball.
	-- (On the real pitch nobody is moved: they run back.)
	local function restart(t)
		local side=live.restart
		live.restart,live.owner,live.fly,live.focus,live.against,live.chase=nil,nil,nil,nil,nil,nil
		live.settle=nil
		live.runs,live.runsAt={},t+1
		pos=pose(0,0)
		if not world then
			for _,a in ipairs(actors) do if a.line~="BENCH" then move(a,a.kick or a.base,0) end end
		end
		local first=nearestTo(pos,side)
		if first and not world then move(first,pose(-side*1.3,0),0) hasIt(first,t) end
		-- the big pitch's centre circle: the side without the ball waits outside it
		if GX>0 then
			for _,a in ipairs(actors) do
				if plays(a) and a.side~=side and a.p and flat(a.p)<23 then
					local way=flat(a.p)>4 and math.atan2(a.p.Z,a.p.X*side) or 0 -- 0 = straight back towards their own goal
					for k=0,9 do
						local turn=way+(k%2==0 and 1 or -1)*math.ceil(k/2)*.2
						local p=pose(side*math.max(1.5,math.cos(turn)*23),math.sin(turn)*23)
						local free=true
						for _,b in ipairs(actors) do if b~=a and b.line~="BENCH" and b.p and flat(b.p-p)<MatchDay.ROOM.set then free=false end end
						if free or k==9 then move(a,p,0) break end
					end
				end
			end
		end
		ball.CFrame=CF(at(pos,0,.7,0))
	end
	-- joining a match that's already going (WATCH ON PITCH): everyone straight to his place. They walked on from the
	-- line-up by the touchline, so the keepers were out of their goals for the first ten seconds
	-- idle (2D LITE back to 3D: the live play stands still while it's hidden): if a goal, card or free kick is being
	-- acted out, wait and do it when the live play carries on
	function scene.settle(idle)
		live.settle=idle and (busy>0 or not live.on or live.held or (live.setUntil and os.clock()<live.setUntil)) or nil
		if live.settle then return end
		for _,a in ipairs(actors) do if a.line~="BENCH" then move(a,a.base,0) end end
	end
	local shed=world and function() end or function() -- once a match
		for _,p in ipairs(stadium:GetChildren()) do if MatchDay.OUTSIDE[p.Name] then p:Destroy() end end
		coach={}
	end
	function scene.ready() -- straight to the kick off (a new player's first match): what the walk-out leaves behind, without the walk
		shed()
		for _,a in ipairs(actors) do if a.line~="BENCH" then move(a,a.kick or a.base,0) end end
		ball.CFrame=CF(0,2.2,0)
		camera(pose(0,0))
		banner.Text="LIVE"
	end
	function scene.enter()
		for _,a in ipairs(actors) do move(a,a.p,0) end
		ball.CFrame=CF(0,2.2,0)
		sound("announcement")
		frame(1.6,function(f,t)
			local x=48*(1-f)^2
			for _,c in ipairs(coach) do c[1].CFrame=c[2]+V(x,0,0) end
			cam.CFrame=CFrame.lookAt(V(17+x*.4,17,105+GZ),V(35+x*.65,6,73+GZ))
		end)
		shed()
		sound("chant")
		local starts={}
		for i,a in ipairs(actors) do starts[i]=a.p end
		frame(GX>0 and 4.8 or 3.6,function(f,t) -- (further to walk on the big pitch: nobody skates to his place)
			for i,a in ipairs(actors) do move(a,GX>0 and toward(starts[i],a.kick or a.base,MV.sprint*f*4.8) or starts[i]:Lerp(a.kick or a.base,f),t) end
			camera(pose(0,(22+GZ)*(1-f)))
			ball.CFrame=CF(0,2.2,0)
			atmosphere(t)
		end)
		for _,a in ipairs(actors) do if a.line=="GK" then move(a,a.kick or a.base,0) end end -- (the keepers have the furthest to go, out of the picture)
		sound("whistle")
		banner.Text="LIVE"
	end
	-- where to see the kick off from: behind the side taking it, wherever nobody stands between the camera and the ball (the PC saw
	-- the nearest man half over it, 23 Dec). The first place that's clear, or else the clearest.
	function cut.kickEye(d)
		local best,room
		for _,e in ipairs({{30,10,27},{24,11,32},{30,10,-27},{24,11,-32},{34,12,20},{34,12,-20},{16,12,36},{16,12,-36},{30,16,27},{30,16,-27}}) do
			local eye=V(-d*e[1],e[2],e[3])
			local len,clear=flat(eye),99
			for _,a in ipairs(actors) do
				if a.line~="BENCH" then
					local u=(a.p.X*eye.X+a.p.Z*eye.Z)/(len*len) -- how far along the line from the ball he is
					if u>0 and u<1 and .7+(eye.Y-.7)*u<6.2 then clear=math.min(clear,math.abs(a.p.X*eye.Z-a.p.Z*eye.X)/len-(u*len<4 and .5 or 1.6)) end -- (his legs, right by the ball; further off his arms too)
				end
			end
			if not room or clear>room then best,room=eye,clear end
			if clear>.6 then break end
		end
		return CFrame.lookAt(best,V(d*3,1.5,best.Z>0 and -2 or 2)),room
	end
	-- THE KICK OFF (Mark, 23 Dec: "start with kick off"): both sides on their spots, a low camera behind the side taking it, a
	-- breath, then he plays it back to a team-mate and the match is on
	function scene.kickOff(side)
		if world or busy>0 or live.held then return end
		local d=side=="away" and -1 or 1
		live.restart,live.settle,live.setUntil,live.gkKickAt=d,nil,nil,nil
		local t=os.clock()
		restart(t)
		live.on,live.side,live.kickSide,live.kickUntil=true,d,d,t+3
		live.runsAt=t+2.2
		live.eye,live.lean=pose(0,0),0
		local taker=live.owner
		if not taker then return end
		live.holdUntil=t+1
		-- back to a midfielder or a defender behind him
		local best,bs
		for _,a in ipairs(actors) do
			if plays(a) and a.side==d and a~=taker and a.line~="GK" and a.line~="FWD" and a.p.X*d<-3 then
				local far=math.abs(flat(a.p-taker.p)-15)
				if not bs or far<bs then best,bs=a,far end
			end
		end
		live.kickTo=best
		ball.CFrame=CF(at(pos,0,.7,0))
		if not cut.off then cut.kick=cut.kickEye(d) cut.view,cut.at,cut.d="KICK",t,d cam.CFrame,cam.FieldOfView=cut.kick,44 end
	end
	-- a minute of the match: point the live play at where this attack is going, and let it run
	-- TIRED LEGS (Mark, 25 Dec: tiredness "should show in how a man plays"): 0 fresh, 1 out on his feet. As the engine has it: from an hour
	-- on the pitch, sooner for a man who wasn't fit before kick off. A fresh sub is fresh.
	function cut.tire(minute)
		for _,a in ipairs(actors) do
			if plays(a) and a.line~="GK" then
				if a.freshAt==true then a.freshAt=minute end
				local fit
				for _,e in ipairs(type(result[a.side==1 and "homeXI" or "awayXI"])=="table" and result[a.side==1 and "homeXI" or "awayXI"] or {}) do
					if type(e)=="table" and (e.name or type(e.player)=="table" and e.player.name)==a.name then fit=tonumber(e.fit) end
				end
				a.tired=math.clamp((minute-(a.freshAt or 0)-55)/35*.8+math.max(0,75-(fit or 100))/60,0,1)
			end
		end
	end
	-- an injury the match reported (he plays on, "but not at his best"): from now on he limps, holding it, until he's taken off
	function scene.injured(side,name)
		for _,a in ipairs(actors) do
			if a.side==((side=="home" or side==1) and 1 or -1) and a.name==name and plays(a) then
				if not a.hurt then a.limpLeg=math.random(2) end
				a.hurt=true
				return true
			end
		end
		return false
	end
	-- THE INJURY itself, once: down he goes holding his leg, a mate waves, the referee stops it, the physio runs on with the bag, kneels, gives
	-- it a squirt of the cold spray and straps it up; then up he gets and limps on (scene.injured). FAST: a short one. stop() ends it early.
	function scene.injury(side,name,fast,stop)
		if not view.Parent then return false end
		local d=(side=="home" or side==1) and 1 or -1
		local man for _,a in ipairs(actors) do if a.side==d and a.name==name and plays(a) then man=a end end
		if not man or world then scene.injured(side,name) return false end
		local wasHeld=live.held
		live.held,live.on,live.setUntil=true,true,nil
		local spot=man.line=="GK" and pose(man.p.X,man.p.Z) or onPitch(man.p,50-BOX-8,24) -- (a keeper stays in his goal; anybody else never in a box: a man going down in there looks like a penalty)
		local pace=fast and .5 or 1
		local down,on,tend,off=.55*pace,1.5*pace,2.6*pace,1.5*pace -- goes down, physio runs on, sees to him, gets up
		local total=down+on+tend+off
		-- everybody else gives him room (and the camera a clear look); one mate comes over and waves for help
		local mate,near
		for _,a in ipairs(actors) do
			if a~=man and a.side==d and plays(a) and a.line~="GK" and (not near or flat(a.p-spot)<near) then mate,near=a,flat(a.p-spot) end
		end
		local plan={}
		for i,a in ipairs(actors) do
			if a~=man and a.line~="BENCH" then
				local p=pose(a.p.X,a.p.Z)
				if a==mate then p=at(spot,-d*6.5,0,-4)
				elseif a.line=="REF" then p=at(spot,d*5.5,0,-8.5)
				elseif a.line~="GK" then
					local x,z=p.X-spot.X,p.Z-spot.Z
					if math.sqrt(x*x+z*z)<13 or z>0 and z<26 and math.abs(x)<13 then
						local way=(i%2==0 and 1 or -1)
						p=at(spot,way*(14+i%4*3),0,-6-i%5*4)
					end
				end
				for _,q in ipairs(plan) do if flat(p-q.p)<3 then p=at(p,-d*3.2,0,-1) end end
				table.insert(plan,{a=a,p=a.line=="GK" and p or onPitch(p,48,30)})
			end
		end
		local phys=actor("Physio",C(24,150,136),C(32,38,60),"",at(spot,d*18,0,-2),at(spot,d*18,0,-2),d,"REF", -- (dressed like the referee's lot, so he's as round as everybody else)
			{shirt={24,150,136},trim={255,255,255},shorts={32,38,60},socks={32,38,60},sleeves={24,150,136}})
		local bag=part("PhysioBag",1.3,.85,.8,C(250,250,246))
		local pad=part("PhysioBag",.5,.5,.84,C(245,176,112))
		local puffs={}
		for i=1,3 do
			puffs[i]=part("ColdSpray",.6,.6,.6,C(232,248,255))
			puffs[i].Shape=Enum.PartType.Ball
			puffs[i].Transparency=1
			puffs[i].CastShadow=false
		end
		man.limpLeg=math.random(2)
		man.hurtTill=os.clock()+total+1
		local ahead=math.atan2(-d,0)
		local kneel=at(spot,d*1.6,0,-1.9)
		local toMan=math.atan2(-(spot.X-kneel.X),-(spot.Z-kneel.Z))
		local first,acted=true,false
		man.falling=true
		frame(total,function(f,t)
			local s=f*total
			if first then first=false t=0 end
			for _,q in ipairs(plan) do
				if t==0 then q.a.appeal=nil end
				local watch=q.a==mate or q.a.line=="REF"
				move(q.a,q.p,t,false,nil,nil,watch and math.atan2(-(spot.X-q.p.X),-(spot.Z-q.p.Z)) or nil)
				if t~=0 and q.a==mate then q.a.appeal=s>down and s<down+on end
				if t~=0 and q.a.line=="REF" then q.a.signal=math.clamp(math.min((s-.2)*4,(down+on-s)*4),0,1) end
			end
			-- down on to his back, knee hugged, rocking till the physio gets there
			local u=math.min(1,s/down)
			if s<=total-off then man.fall=math.max(.001,u*u*(3-2*u)) end
			man.fallBack=true
			local calm=math.clamp((s-down-on)/(.6*pace),0,1)
			man.rollW=math.clamp((s-down*.6)/(.4*pace),0,1)*(1-.75*calm)
			man.roll=16*math.sin(s*5)*man.rollW
			if s>total-off then man.falling=nil end -- (move gets him up)
			move(man,spot,t,false,nil,nil,ahead)
			-- the physio
			local r=math.clamp((s-down*.5)/(down*.5+on),0,1)
			local from=at(spot,d*18,0,-2)
			if s>total-off*.6 then phys.act=nil end
			if r>=1 and not acted then
				acted=true
				phys.act={kind="tend",t=MatchDay.TACKLES.tend,secs=tend,s=0,w=0,s1=1}
			end
			local back=math.clamp((s-total+off*.75)/(off*.5),0,1) -- (a step back to let him up)
			move(phys,from:Lerp(kneel,1-(1-r)^1.4)+V(d*2.2,0,-1.4)*(back*back*(3-2*back)),t,false,nil,nil,r>=1 and toMan or nil)
			local hand=r<1 and phys.cf*CF(1.3,1.5+.12*math.sin(s*12),0) or CF(at(kneel,d*1.9,.42,.8))
			bag.CFrame=hand
			pad.CFrame=hand*CFrame.Angles(0,0,math.rad(45))
			-- a squirt of the cold spray, then the bandage is on
			local z=(s-down-on-.5*pace)/(1.1*pace)
			for i,p in ipairs(puffs) do
				local k=z>0 and z<1 and (z*2.2+i/3)%1 or nil
				p.Transparency=k and .35+.6*k or 1
				local size=.35+(k or 0)*.9
				p.Size=V(size,size,size)
				p.CFrame=CF(at(spot,d*(.9+i*.35),1.2+(k or 0)*1.4,.2))
			end
			if z>=1 and not man.hurt then man.hurt=true end
			pos=at(spot,-d*4.2,0,-6)
			ball.CFrame=CF(at(pos,0,.7,0))
			cam.FieldOfView=40
			local look=at(spot,d*.6,1.5,0)
			cam.CFrame=CFrame.lookAt(at(spot,(cut.calm and 0 or (f-.5)*2.4)-1,9,17-(cut.calm and 0 or f*1.5)),look)
			atmosphere(os.clock())
		end,stop)
		man.falling=nil
		man.roll,man.rollW=nil,nil
		if stop and stop() then man.fall=nil end
		man.hurt=true
		if mate then mate.appeal=nil end
		if ref then ref.signal=nil end
		-- the physio's job is done: he goes with the cut back to the match
		for _,p in ipairs({bag,pad,puffs[1],puffs[2],puffs[3]}) do p:Destroy() end
		for i,a in ipairs(actors) do if a==phys then table.remove(actors,i) break end end
		if phys.card then phys.card.root:Destroy()
		else
			for _,p in ipairs({phys.body,phys.head,phys.short,phys.hair or phys.head}) do p:Destroy() end
			for _,l in ipairs(phys.extra or {}) do l[1]:Destroy() end
			for _,l in ipairs(phys.decals or {}) do l[1]:Destroy() end
			for _,l in pairs(phys.limbs) do for _,p in ipairs(l) do p:Destroy() end end
		end
		if phys.shadow then phys.shadow.part:Destroy() end
		live.fly,live.chase,live.focus,live.against=nil,nil,nil,nil
		camera(pos) cam.FieldOfView=cut.zoom(pos)
		live.held=wasHeld
		return true
	end
	function scene.minute(minute,side,duration)
		local dir=side=="home" and 1 or -1
		live.target=side and pose(dir*(GX>0 and 45+minute%16*2.8 or 12+minute%16),math.sin(minute)*(GZ>0 and 22 or 14)*KZ) or pose(pos.X*.89,math.cos(minute*.43)*12)
		live.side=side=="home" and 1 or side=="away" and -1 or nil
		cut.tire(minute)
		if live.kickUntil and os.clock()<live.kickUntil then live.side=live.kickSide end -- the side that kicked off keeps it for a moment
		live.on=true
		if live.restart and busy==0 then restart(os.clock()) end
		local untilT=os.clock()+duration
		while os.clock()<untilT and view.Parent do
			game:GetService("RunService").RenderStepped:Wait()
		end
	end
	-- the match screen is waiting for you (quick choice, your shot, your save): true = the live play
	-- stands still (men, ball, camera) until hold(false); scripted moments still play
	function scene.hold(on)
		-- a corner / free kick that was set up when the card came up is still set up when he's picked, however long he took
		-- (29 Dec: it ran out after 9 seconds, and the ball was never delivered)
		if on==true and not live.held then live.setKept=live.setUntil and os.clock()<live.setUntil and live.set or nil end
		if on~=true then
			if live.setKept and live.setKept==live.set and live.setUntil then live.setUntil=math.max(live.setUntil,os.clock()+9) end
			live.setKept=nil
		end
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
	-- nod = the words say he heads it: the ball comes to him in the air
	function scene.onBall(name,side,against,seconds,force,hoof,nod)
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
		live.gkKickAt,live.gkReceiver,live.hoof=nil,nil,nil
		live.heads=nod and man.line~="GK" and man or nil
		if man.line=="GK" or hoof then
			-- the keeper: a moment with it, then a long ball to one of his three furthest-forward team-mates
			-- (hoof = "just hoofs it up the pitch!": a defender does the same, as soon as he has it)
			local ahead={}
			for _,a in ipairs(actors) do
				if a.side==d and a~=man and a.line~="BENCH" and a.line~="GK" and a.line~="REF" then table.insert(ahead,a) end
			end
			table.sort(ahead,function(x,y) return x.p.X*d>y.p.X*d end)
			live.gkReceiver=ahead[math.random(math.min(3,#ahead))]
			live.gkKickAt=os.clock()+(man.line=="GK" and .8 or .15)
			live.hoof=man.line~="GK" and man or nil
			opp=nil
		end
		live.focus,live.against,live.side=man,opp,d
		live.focusUntil=os.clock()+math.clamp(seconds or 2.5,.8,5)
		live.target=pose(math.clamp(man.p.X+d*((man.line=="FWD" or man.line=="MID") and 20 or 8),-34-GX,34+GX),man.p.Z) -- attackers drive at goal
		live.on=true
	end
	-- CORNERS AND FREE KICKS (Mark, 20 Dec: "corners don't show up"): the ball on the corner spot / free kick spot,
	-- the taker over it, attackers and markers in the box (a wall for a free kick), keeper on his line, a camera on it.
	-- Stays set (live play holds) until the shot, the next named man (force) or about 9 s.
	local function faceTo(from,to) local dv=to-from return math.atan2(-dv.X,-dv.Z) end
	-- which way he's crowded, and how badly: away from everybody nearer than ROOM.play (where = where each man will be; nil = where he is)
	function cut.crowd(a,p,where)
		local push=V()
		for _,b in ipairs(actors) do
			if b~=a and b.line~="BENCH" and b.p then
				local q=where and where[b] or b.p
				local off=V(p.X-q.X,0,p.Z-q.Z)
				local m=off.Magnitude
				if m<MatchDay.ROOM.play then push+=(m>.05 and off/m or V(a.side or 1,0,1).Unit)*(MatchDay.ROOM.play-m) end
			end
		end
		return push
	end
	-- the ball's on its way in: the men who aren't after it step out of the way of the ones who are, and watch it
	function cut.makeRoom(busyMen,t,watch)
		local dt=math.min(t-(cut.roomAt or 0),.05)
		cut.roomAt=t
		for _,a in ipairs(actors) do
			if plays(a) and a.line~="GK" and not busyMen[a] and a.p then
				local push=cut.crowd(a,a.p)
				local p=push.Magnitude>.05 and toward(a.p,a.p+push,MV.run*dt) or a.p
				move(a,p,t,false,nil,nil,faceTo(p,watch))
			end
		end
	end
	-- header = the man it's meant for (if known): he's in the box already
	function scene.setPiece(kind,side,who,header)
		local d=side=="home" and 1 or -1
		local gx=50+GX
		for _,p in ipairs(stadium:GetDescendants()) do
			if p:IsA("BasePart") and p.Name=="Crossbar" and p.Position.X>0 then gx=p.Position.X break end
		end
		local taker
		for _,a in ipairs(actors) do if a.side==d and a.name==who and a.line~="BENCH" and a.line~="REF" then taker=a end end
		taker=taker or standIn(d)
		if not taker then return end
		cut.letGo()
		live.focus,live.against=nil,nil
		local goalC=V(d*gx,1.5,0)
		local ballP,camFrom,camAt,fov
		local att,def={},{}
		for _,a in ipairs(actors) do
			if a~=taker and a.line~="BENCH" and a.line~="REF" and a.line~="GK" then
				if a.side==d and a.name==header then table.insert(att,1,a) else table.insert(a.side==d and att or def,a) end
			end
		end
		local n=0
		-- everybody's place is worked out first, then they're given room (ROOM), then they're put there
		local put={}
		local function place(a,p,look,how) put[#put+1]={a=a,p=p,look=look,how=how} end
		local function rest(a)
			n+=1
			local p=pose(d*(gx-44+(n%4)*6),-19+(n%6)*7.5)
			-- never between the camera and the ball: a man right in front of the lens hid the lot
			if kind=="corner" then p=pose(p.X,math.abs(p.Z)*(ballP.Z>0 and 1 or -1))
			elseif math.abs(p.Z-ballP.Z)<16 then p=pose(p.X,ballP.Z+(p.Z>=ballP.Z and 1 or -1)*(16+n%3*4)) end
			-- 10 yards goes for all of them, not just the wall: one off to the side could be 9
			if kind~="corner" and a.side==-d then
				local least=math.sqrt(math.max(0,(WALL+3)^2-(p.X-ballP.X)^2))
				if math.abs(p.Z-ballP.Z)<least then p=pose(p.X,ballP.Z+(p.Z>=ballP.Z and 1 or -1)*least) end
			end
			place(a,p,goalC)
		end
		if kind=="corner" then
			local nz=math.random()<.5 and -1 or 1
			local cz=nz*(31.2+GZ)
			ballP=V(d*(gx-.8),1.5,cz)
			local box={}
			for k=1,math.min(5,#att) do
				-- all over the box: near post, far post, the spot, out wide, the edge
				local q=({{10,4.5},{7,-6},{14.5,-3},{9.5,12.5},{16.5,8}})[k]
				local p=pose(d*(gx-q[1]),nz*q[2]+(math.random()-.5)*1.2)
				box[k]=p
				place(att[k],p,ballP)
			end
			for k=1,#att do if k>5 then rest(att[k]) end end
			for k=1,#def do
				local p
				if box[k] then p=box[k]+V(d*2.7,0,(box[k].Z>0 and -1 or 1)*2.6)
				elseif k<=#box+2 then p=pose(d*(gx-1.6),(k%2==0 and 1 or -1)*(HALF-1.4))
				end
				if p then place(def[k],p,ballP) else rest(def[k]) end
			end
			place(taker,at(ballP,d*.6,0,cz>0 and 1.6 or -1.6),goalC,"taker")
			camFrom=V(d*(gx-30),25,-nz*27) camAt=V(d*(gx-9),1,nz*7) fov=42
		else
			ballP=V(d*(gx-FREE),1.5,live.foulZ or (math.random()-.5)*16)
			local toGoal=(goalC-ballP).Unit
			local side=Vector3.new(-toGoal.Z,0,toGoal.X)
			for k=1,#def do
				if k<=4 then
					place(def[k],ballP+toGoal*WALL+side*((k-2.5)*MatchDay.ROOM.wall),ballP,"wall")
				elseif k<=7 then
					place(def[k],pose(d*(gx-FREE+WALL+1.5),ballP.Z*.5+({-15,13,21})[k-4]*KZ),ballP) -- (level with the wall: nobody stands on the keeper)
				else rest(def[k]) end
			end
			for k=1,#att do
				if k<=4 then
					place(att[k],pose(d*(gx-FREE+WALL-2.5-(k%2)*2),ballP.Z*.5+({-19,-11,9.5,17})[k]*KZ),goalC) -- (onside)
				else rest(att[k]) end
			end
			place(taker,ballP-toGoal*1.8,goalC,"taker")
			camFrom=ballP-toGoal*17+V(0,8,0) camAt=goalC+V(0,2,0) fov=GX>0 and 27 or 36
		end
		for _,a in ipairs(actors) do
			if a.line=="GK" and a.side==-d then
				local p=pose(d*(gx-1.4),ballP.Z>0 and 1.2 or -1.2)
				place(a,p,ballP,"keeper")
			elseif a.line=="GK" and a.side==d then place(a,pose(-d*(gx-6),0),goalC,"keeper")
			elseif a.line=="REF" then place(a,kind=="corner" and pose(d*(gx-24),(ballP.Z>0 and 1 or -1)*21) or pose(d*(gx-20),-ballP.Z*.4+(ballP.Z>0 and -9 or 9)),ballP) end
		end
		for _=1,24 do
			local ok=true
			for i=1,#put do for j=i+1,#put do
				local a,b=put[i],put[j]
				if not (a.how and b.how) then
					local off=V(a.p.X-b.p.X,0,a.p.Z-b.p.Z)
					local m=off.Magnitude
					if m<MatchDay.ROOM.set then
						ok=false
						off=m>.05 and off/m or V(0,0,1)
						local more=MatchDay.ROOM.set-m+.02
						if not a.how then a.p=onPitch(a.p+off*(b.how and more or more/2),48.6,30) end
						if not b.how then b.p=onPitch(b.p-off*(a.how and more or more/2),48.6,30) end
					end
				end
			end end
			if ok then break end
		end
		for _,m in ipairs(put) do move(m.a,m.p,0,false,nil,nil,faceTo(m.p,m.look)) end
		pos=ballP
		ball.CFrame=CF(ballP+V(0,.7,0))
		cam.FieldOfView=fov
		cam.CFrame=CFrame.lookAt(camFrom,camAt)
		live.setUntil=os.clock()+9
		live.owner,live.fly,live.chase,live.restart=taker,nil,nil,nil
		live.on=true
		live.set={kind=kind,d=d,gx=gx,ballP=ballP,goalC=goalC,taker=taker}
	end
	-- YOUR CALL PLAYED OUT (Mark, 21 Dec: "after you select the selection does not play out on the pitch"): the set
	-- piece's delivery. NEAR / FAR = lofted to that post, CROSS = into the middle of the box, SHORT = a short pass to a
	-- team-mate. The man named on the call line runs onto it, then live play carries on from him. SHOOT is YOUR SHOT.
	-- clear = the defender who gets to it first, if it comes to nothing: returns true once he's headed it away
	function scene.deliver(call,side,who,fast,clear)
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
			target=s.kind=="corner" and pose(d*(gx-7),ballP.Z-near*14) or pose(ballP.X-d*3,math.clamp(ballP.Z+(ballP.Z>0 and -7 or 7),-26-GZ,26+GZ))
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
		if lob and clear then
			local taker=man
			for _,a in ipairs(actors) do if a.side==-d and a.name==clear and plays(a) and a.line~="GK" then man=a end end
			if man==taker then clear=nil end
		end
		local from=ballP
		local manFrom=man and man.p
		local meet=lob and target+wayTo(from,target,d)*MatchDay.HEADER.out or target-V(d*.8,0,0)
		-- long enough in the air for him to get there on his own legs
		local secs=math.max((fast and .7 or 1.15)*(lob and 1 or .7),flat(target-from)/(fast and 80 or 55)) -- (a long way in from the corner flag)
		if man then secs=math.clamp(flat(meet-manFrom)/(fast and 24 or MV.sprint+1),secs,3) end
		local hit=fast and .14 or .24 -- his boot meets the ball
		local u=wayTo(from,target,d)
		local stand,yaw=standFor(from,u)
		local takerFrom=s.taker and s.taker.p
		local struck=false
		-- it's still in the air when this ends, and he's on his way up: the shot (or live play, if there isn't one) takes it from there
		local sky,left=nil,0
		if lob and man then
			sky={man=man,speed=40,from=from,to=target,at=os.clock()+hit,secs=secs,h=GX>0 and 11 or 8,cross=true}
			cut.high(sky,target)
			left=.36
		end
		live.setUntil=os.clock()+hit+secs+2 -- live play keeps out of the way while it flies
		local whole=hit+secs-left
		frame(whole,function(f,t)
			local now=f*whole
			if not struck and now>=hit then struck=true sound("kick") end
			local go=math.clamp((now-hit)/(sky and sky.secs or secs),0,1)
			pos=from:Lerp(sky and sky.to or target,go)
			ball.CFrame=CF(at(pos,0,.7+(lob and math.sin(go*math.pi)*(sky and sky.h or GX>0 and 11 or 7) or 0),0))*(go>0 and CFrame.Angles(t*6,0,t*3) or CF(0,0,0))
			if s.taker then move(s.taker,takerFrom:Lerp(stand,math.min(1,now/hit)),t,false,swingAt((now-hit)/.19),nil,yaw) end
			if man then move(man,manFrom:Lerp(meet,math.min(1,now/(hit+secs))),t) end
			cut.makeRoom({[s.taker or 0]=true,[man or 0]=true},t,pos)
		end)
		live.set=nil
		live.setUntil=nil
		if man then
			live.focus,live.against,live.side=man,nil,man.side
			live.focusUntil=os.clock()+2
			if sky then
				local t=os.clock()
				sky.at=t-(whole-hit)
				live.owner,live.fly,live.chase=nil,sky,nil
				if clear then live.focus=nil return true end
			else hasIt(man,os.clock()) end
		end
	end
	-- onStrike (if given) is called as his boot meets the ball: the words "X shoots..." wait for it
	-- the big pitch: the play is so far from goal that a chance now would be a shot from half way. The match screen cuts nearer first
	-- (scene.cutTo, under its colours)
	function scene.far(side) return GX>0 and busy==0 and pos.X*(side=="home" and 1 or -1)<GX-25 end
	function scene.shot(e,fast,replay,onStrike)
		live.setUntil=nil
		local pass,boot,finish,d=MatchDay.shot(e,GX,GZ)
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
		local drop=math.clamp(ball.Position.Y-2.2,0,12) -- (out of a keeper's hands, or still in the air from the last pass: it comes down, it doesn't jump)
		cut.letGo()
		-- a keeper who isn't home when the chance starts is put there (never dragged across the pitch while they run)
		if flat(keeper.p-keeper.base)>9 then move(keeper,keeper.base,0) end
		for i,a in ipairs(actors) do initial[i]=a.shown or a.p end
		if replay and saved and saved.event==e then
			start,initial=saved.pos,saved.actors
			for i,a in ipairs(actors) do a.p=initial[i] end
		elseif e.kind=="goal" then saved={pos=start,actors=initial,event=e} end
		local flank=finish.Z>0 and 1 or -1
		local words=string.lower(tostring(e.text or ""))
		local offPost=e.kind=="miss" and string.find(words,"post",1,true)~=nil
		if e.kind=="goal" then finish=V(d*(net.back-.75),4.8*TOP/7.4,flank*4.7*HALF/6) -- into the back of the net
		elseif e.kind=="save" then finish=V(finish.X,finish.Y,flank*3.35*(1+HALF/6)/2) end
		if offPost then finish=V(d*(49.4+GX),3.6,flank*HALF) -- (the front of the post, never past it)
		elseif e.kind=="miss" and string.find(words,"over the bar",1,true) then finish=V(d*(54+GX),10.5,flank*3) end
		-- THE MOVE TAKES AS LONG AS IT TAKES (Mark, 22 Dec: "make sure the action moves with the animations properly"): it was
		-- always 1.16 s, so a man 40 studs away slid there far faster than his legs. Now the run, the pass and the shot each
		-- get their own time from how far they go, and he shoots from where he can get to.
		local from={}
		for i,a in ipairs(actors) do from[a]=initial[i] end
		local sp=from[scorer]
		local top=fast and 26 or MV.sprint+(GX>0 and 4 or 1)
		local carry=fast and 24 or MV.sprint+(GX>0 and 4 or 0) -- he bursts away with it
		-- a cross on its way to him (scene.deliver), or one that's about to come: he meets it with his head
		local cross=not replay and live.fly and live.fly.cross and live.fly.man==scorer and live.fly.headU and os.clock()<live.fly.at+live.fly.secs*live.fly.headU and live.fly or nil
		local headed=cross~=nil
		local solo=cross~=nil or live.owner==scorer or live.focus==scorer or live.fly and live.fly.man==scorer or flat(start-sp)<4
		if cross then boot=pose(cross.meet.X,cross.meet.Z)
		elseif sp.X*d>boot.X*d-2 then boot=toward(sp,pose(d*math.clamp(sp.X*d+2,40+GX,45.5+GX),sp.Z*.8),5) end -- already in there: a step towards goal and hit it, never back out
		-- never from further out than this, however long the run
		local least=flat(boot-sp)*math.clamp((23+GX-sp.X*d)/math.max(.1,(boot.X-sp.X)*d),0,1)
		local most=GX>0 and 2.9 or 4.6 -- seconds a run may take (the big pitch: further to go, but a match mustn't get longer: he hits it from further out)
		local hitPass,contact=0,0 -- when the pass is hit, when the shot is
		if cross then
			passer=nil
			contact=math.max(.12,cross.at+cross.secs*cross.headU-os.clock())
		elseif solo then
			passer=nil
			boot=toward(sp,boot,math.max(carry*1.7,math.min(least,carry*most)))
			contact=math.clamp(flat(boot-sp)/carry,.45,most)
		else
			if not passer or flat(from[passer]-start)>22 then passer=nearestTo(start,d,scorer) or passer end
			local pp=passer and from[passer] or start
			if pp.X*d>pass.X*d then pass=toward(pp,boot,3) else pass=toward(pp,pass,top*.7) end
			hitPass=math.clamp(math.max(flat(pass-pp)/(top*.9),flat(start-pp)/38),.35,1.5)
			local ideal,secs=boot,.5
			for _=1,3 do
				secs=math.clamp(flat(boot-pass)/(fast and 55 or GX>0 and 48 or 36),.3,1.5)
				boot=toward(sp,ideal,math.max((hitPass+secs)*top*.95,math.min(least,top*.95*(most-1.4+secs))))
			end
			hitPass=math.clamp(flat(boot-sp)/(top*.95)-secs,hitPass,most-1.4) -- (the passer holds it up for him)
			contact=hitPass+secs
		end
		-- A MISS NEVER GOES IN (Mark, 25 Dec: "the ball went straight into the net from a corner and it didn't count"): from the far
		-- side of the goal the line to a spot wide of one post ran right through the goal. Where it crosses the line decides it.
		if e.kind=="miss" and not offPost then
			local u=math.clamp((50+GX-boot.X*d)/(finish.X*d-boot.X*d),.3,1)
			if finish.Y>8 then finish=V(finish.X,math.max(finish.Y,2.2+(TOP-.8)/u),finish.Z) -- over the bar
			elseif (boot.Z+(finish.Z-boot.Z)*u)*flank<HALF+2.4 then finish=V(finish.X,finish.Y,boot.Z+((HALF+2.4)*flank-boot.Z)/u) end
		end
		local lob=flat(boot-pass)>30 and math.clamp(flat(boot-pass)*.14,3,7) or 0
		local H=MatchDay.HEADER
		-- a long cross to a man near goal, often as not (never when the words say how he kicks it)
		if not cross and not solo and passer and lob>0 and boot.X*d>50+GX-30 and scorer.line~="GK"
			and not string.find(words,"smash",1,true) and not string.find(words,"slots",1,true) and not string.find(words,"pokes",1,true) and not string.find(words,"scuffs",1,true)
			and not string.find(words,"blazes",1,true) and math.random()<H.cross then headed=true end
		local aim=wayTo(boot,finish,d)
		local kick,kickYaw=standFor(boot,aim)
		if headed then kick,kickYaw=pose(boot.X-aim.X*H.out,boot.Z-aim.Z*H.out),math.atan2(-aim.X,-aim.Z) live.headed=(live.headed or 0)+1 end
		local top0=headed and H.high or 0 -- how high the ball is as he meets it
		local feed=wayTo(pass,boot,d)
		local feedAt,feedYaw=standFor(pass,feed)
		local away=math.clamp(flat(finish-boot)/(fast and 75 or 48),.32,.85) -- the shot's own flight
		local whole=contact+away
		-- the ball with a man on his way to hit it: it comes to him, runs at his feet, and is on the spot when he strikes
		local function with(man,stand,spot,now,hit)
			local p=from[man]:Lerp(stand,math.min(1,now/hit))
			local feet=p+wayTo(from[man],stand,d)*1.6
			local gap=flat(start-from[man])
			local come=math.clamp(gap/38,.12,hit*.7)
			local u=math.min(1,now/come)
			local b=start:Lerp(feet,u):Lerp(spot,math.clamp((now-hit+.25)/.25,0,1))
			return b,gap>25 and math.sin(u*math.pi)*4 or 0
		end
		-- the nearest defender chases him
		local chase=nearestTo(sp,-d)
		-- WHO'S IN THE BOX: three more of his side run in on the other side of the goal from him, each with a man on him; nobody
		-- in the way of the shot or of the camera behind it
		local low=e.minute%2==1
		local spots={}
		local lens=cut.behind(d,boot)
		local clearOf=function(p) return p end
		if not cut.off then
			local bz=boot.Z>=0 and 1 or -1
			local taken={[scorer]=true,[chase or scorer]=true}
			if passer then taken[passer]=true end
			clearOf=function(p)
				for _,l in ipairs({{boot,finish},{lens,boot}}) do
					local lx,lz=l[2].X-l[1].X,l[2].Z-l[1].Z
					local u=math.clamp(((p.X-l[1].X)*lx+(p.Z-l[1].Z)*lz)/math.max(lx*lx+lz*lz,.01),0,1)
					local nx,nz=l[1].X+lx*u,l[1].Z+lz*u
					local ox,oz=p.X-nx,p.Z-nz
					local off=math.sqrt(ox*ox+oz*oz)
					if off<3.4 then p=pose(p.X,nz+(oz==0 and -bz or oz>0 and 1 or -1)*3.6) end
				end
				return p
			end
			local function pick(side,p)
				local best,bd
				for _,a in ipairs(actors) do
					if a.side==side and plays(a) and a.line~="GK" and not taken[a] then
						local far=flat(from[a]-p)
						if not bd or far<bd then best,bd=a,far end
					end
				end
				if best then taken[best]=true spots[best]=clearOf(p) end
				return best
			end
			for _,p in ipairs(GX>0 and {{44.5,-7},{39,-15},{31.5,-6}} or {{44.5,-5},{40,-11},{34,-3}}) do
				local q=pose(d*(p[1]+GX),p[2]*bz)
				pick(d,q) pick(-d,at(q,d*2.8,0,bz*2))
			end
		end
		local cutAt=math.max(0,contact-(fast and .5 or 1.05))
		local seenAt=os.clock()
		local function look()
			local t2=os.clock()
			local gone=t2-seenAt
			seenAt=t2
			cut.chance(low,d,boot,pos,gone)
		end
		-- everybody not in the thick of it slows down and watches (they used to stop dead)
		local function coast(skip)
			local dt=math.min(os.clock()-(cut.coastAt or 0),.05)
			cut.coastAt=os.clock()
			for _,a in ipairs(actors) do
				if a.line~="BENCH" and a.shown and not skip[a] then
					local v2=(a.v or V())*math.exp(-3.2*dt)
					local f2=math.min(1,8/math.max(v2.Magnitude,.01)*1.6)
					local push=a.line=="GK" and V() or cut.crowd(a,a.p)*5 -- room for each other as they pull up
					if push.Magnitude>MV.jog then push=push.Unit*MV.jog end
					move(a,V(a.p.X+(v2.X*f2+push.X)*dt,a.p.Y,a.p.Z+(v2.Z*f2+push.Z)*dt),os.clock())
				end
			end
		end
		-- after somebody who's moving himself: a step at a time from where he is, never faster than top speed
		local afterAt={}
		local function after(a,to,speed)
			local t2=os.clock()
			local dt=math.min(t2-(afterAt[a] or t2),.05)
			afterAt[a]=t2
			local here=a.p -- (not a.shown: that still has his lag in it, which would be added twice)
			local gap=flat(to-here)
			return toward(here,to,math.min(speed,gap*5)*dt)
		end
		local function feel(a,mood,secs) if a and a.shown then a.mood,a.moodTill=mood,os.clock()+secs end end
		local struck,passed,leapt=false,false,false
		-- nobody runs through anybody: each man off the ball goes round the others (aside = how far he's had to step off his line)
		local aside,plan,asideAt={},{},os.clock()
		frame(whole,function(f,t)
			local now=f*whole
			cut.coastAt=t
			if passer and not passed and now>=hitPass then passed=true sound("kick") end
			if not struck and now>=contact then struck=true sound("kick") if onStrike then pcall(onStrike,headed) end end
			if headed and not leapt and now>=contact-H.before then leapt=true cut.leap(scorer,cross and cross.from or pass) end
			local shot=math.clamp((now-contact)/away,0,1)
			local run=math.min(1,now/contact)
			local lift=0
			if now>=contact then pos=at(boot,0,.7+top0,0):Lerp(finish,shot)
			elseif cross then
				local u=math.clamp((t-cross.at)/cross.secs,0,1)
				pos,lift=cross.from:Lerp(cross.to,u),math.sin(u*math.pi)*cross.h
			elseif solo then pos,lift=with(scorer,kick,boot,now,contact)
			elseif now<hitPass and passer then pos,lift=with(passer,feedAt,pass,now,hitPass)
			else
				local u=math.clamp((now-hitPass)/(contact-hitPass),0,1)
				pos,lift=pass:Lerp(boot,u),math.sin(u*math.pi)*lob+top0*u
			end
			for i,a in ipairs(actors) do
				local target=initial[i]
				local swing,dive,face
				if a==scorer then
					target=now<contact and sp:Lerp(kick,run) or kick+aim*math.min(1.2,(now-contact)*4)
					swing=not headed and swingAt((now-contact)/.17) or nil
					if now>contact-.3 then face=kickYaw end
				elseif a==passer then
					target=now<hitPass and initial[i]:Lerp(feedAt,now/hitPass) or feedAt+feed*math.min(5,(now-hitPass)*5)
					swing=swingAt((now-hitPass)/.17)
					if now>hitPass-.3 then face=feedYaw end
				elseif a==keeper then
					-- (a way to go: he turns and runs there, then sets himself; a step or two he takes sideways)
					if now>contact*.6 or flat(initial[i]-pose(d*(47+GX),0))<3 then face=d*math.pi/2 end
					local leap=math.max(0,(shot-.12)/.88)
					local reach=math.sin(leap*math.pi/2)
					dive=d*flank*reach*1.39
					local ready=initial[i]:Lerp(pose(d*(47+GX),0),run)
					target=at(ready,0,.58*math.sin(leap*math.pi)-.48*leap,flank*reach*(e.kind=="save" and 1.3*(1+HALF/6)/2 or .72))
				elseif a==chase then
					target=after(a,sp:Lerp(kick,run)-wayTo(sp,kick,d)*(cut.off and 3.6 or 2.4)+V(0,0,cut.off and 0 or (boot.Z>=0 and 1 or -1)*2.6),MV.sprint) -- on the outside of him
				elseif a.line=="REF" then
					-- the referee keeps out of the move: off to the far side of it, never near the pass or the shot
					target=toward(initial[i],pose(d*(14+GX),flank*16),MV.run*now)
				elseif spots[a] then target=toward(initial[i],spots[a],top*.95*now)
				elseif a.line~="BENCH" and a.line~="GK" then target=toward(initial[i],clearOf(at(a.base,GX>0 and boot.X*SHAPE[3] or 19*d,0,boot.Z*.36)),MV.run*now) end
				plan[a]=target
				if a==scorer or a==passer or a.line=="GK" or a.line=="BENCH" then move(a,target,t,false,swing,dive,face) end
			end
			local gone=math.min(t-asideAt,.05)
			asideAt=t
			for a,off in pairs(aside) do if plan[a] then plan[a]+=off end end
			for _,a in ipairs(actors) do
				if a~=scorer and a~=passer and a.line~="GK" and a.line~="BENCH" then
					local step=toward(pose(0,0),cut.crowd(a,plan[a],plan),MV.sprint*gone)
					step=V(step.X,0,step.Z)
					plan[a]+=step
					if a~=chase then aside[a]=((aside[a] or V())+step) end -- (the chaser goes on from where he is)
					move(a,plan[a],t)
				end
			end
			ball.CFrame=CF(at(pos,0,(shot>0 or headed and now>=contact) and math.sin(shot*math.pi)*(offPost and .5 or 1.2) or .7+lift+(cross and 0 or drop*math.max(0,1-now/math.max(.2,drop*.03))),0))
			if e.kind=="save" then cut.take(keeper,shot) end
			cut.trail(solo and not cross and now<contact and scorer or nil,t)
			if not cut.off and not replay and now>=cutAt then look() else camera(pos,replay,not replay) end
			atmosphere(t)
		end)
		kick=scorer.p
		local landing=keeper.p
		local function recover(f,t)
			-- he gets up where he landed; the play walks him back to the middle after (he used to skid there on his side)
			move(keeper,landing:Lerp(pose(landing.X,landing.Z),f),t,false,nil,f<1 and d*flank*(1-f)*1.39 or nil,d*math.pi/2)
		end
		if (e.kind=="save" or e.kind=="miss") and string.find(e.text or "","post") then sound("post") end
		if e.kind=="save" then
			-- Mark's play test 21 Dec: "when the keeper saves, make him catch the ball": it goes into his arms in
			-- the first quarter and stays there, held to his chest, while he gets up (a moment longer, so it reads)
			-- (27 Dec: it's in his gloves from the moment they meet it (cut.take, above), and goes wherever they go)
			feel(scorer,"head",1.3)
			keeper.hold=true
			frame(fast and .25 or .95,function(f,t)
				recover(math.min(1,f*1.25),t)
				coast({[keeper]=true})
				if not cut.off then look() end
				pos=cut.hands(keeper)
				ball.CFrame=CF(pos)
				atmosphere(t,-d)
			end)
			live.hands,live.keep=1,keeper -- (and play goes on with it still there)
		elseif e.kind=="miss" then
			local out=pose(d*(45+GX),flank*4) -- off the post it comes back out
			feel(scorer,"head",1.5) feel(nearestTo(kick,d,scorer),"head",1.2)
			frame(fast and .25 or .95,function(f,t)
				recover(math.min(1,f*1.6),t)
				coast({[keeper]=true})
				if not cut.off then look() end
				if offPost then pos=finish:Lerp(out,f) ball.CFrame=CF(at(pos,0,.7*f+math.abs(math.sin(f*math.pi*1.5))*1.1,0))
				elseif cut.off and f>.4 then -- (no change of picture to hide it: it's thrown back to him from behind the goal)
					keeper.hold=true
					local u=(f-.4)/.6
					ball.CFrame=CF(at(finish:Lerp(cut.hands(keeper),u),0,math.sin(u*math.pi)*4,0))
				end
			end)
		elseif e.kind=="goal" then
			sound("net")
			net.hit(d,ball.Position)
			if not replay then sound("cheer") end
			-- HE'S OFF: towards the corner with his arms up, two of his mates after him; the ones who let it in have their
			-- hands on their heads, and the keeper gets up slowly
			local corner=kick.Z>=0 and 1 or -1
			local wheel=onPitch(pose(d*math.max(kick.X*d-4,36+GX),corner*(24+GZ)),44,26)
			local mates,busyMen={},{[keeper]=true,[scorer]=true}
			for n=1,2 do
				local best,bd
				for _,a in ipairs(actors) do
					if a.side==d and plays(a) and a.line~="GK" and not busyMen[a] and a.shown then
						local far=flat(a.shown-kick)
						if not bd or far<bd then best,bd=a,far end
					end
				end
				if best then busyMen[best]=true mates[n]={best,best.shown} feel(best,"cheer",1.6) end
			end
			local down=0
			for _,a in ipairs(actors) do
				if a.side==-d and plays(a) and a.line~="GK" and a.shown and flat(a.shown-kick)<24 and down<5 then down+=1 feel(a,"head",2.4-down*.15) end
			end
			feel(scorer,"cheer",1.6)
			local began,inNet=os.clock(),ball.Position
			frame(fast and .3 or 1.3,function(f,t)
				ball.CFrame=net.fall(inNet,d,os.clock()-began)
				recover(math.min(1,math.max(0,f*1.6-.6)),t)
				local gone=os.clock()-began
				local run=MV.run*math.max(0,gone-.35+.35*math.exp(-gone/.35)) -- (gets going, no jump off the mark)
				local way=wayTo(kick,wheel,d)
				local here=toward(kick,wheel,run)
				move(scorer,here,t,false,nil,nil,nil)
				for n,m in ipairs(mates) do
					local to=at(here,-way.X*3.4+(n==1 and 1 or -1)*way.Z*2.2,0,-way.Z*3.4-(n==1 and 1 or -1)*way.X*2.2)
					local p=after(m[1],to,MV.run*1.15)
					local push=cut.crowd(m[1],p) -- (he lets the scorer by, he doesn't run through him)
					move(m[1],toward(p,p+push,math.min(push.Magnitude*.3,.3)),t)
				end
				coast(busyMen)
				if cut.off then camera(kick,true,true) else cut.chance(low,d,low and boot or here,here,.016) end
				atmosphere(t,d)
			end)
		end
		-- who has it now: their keeper, or (a goal) the side that let it in kicks off
		live.focus,live.against,live.fly,live.chase=nil,nil,nil,nil
		if e.kind=="goal" then live.owner,live.restart=nil,-d
			pos=pose(d*(net.back-1.95),finish.Z) -- it lies in the net
		else
			hasIt(keeper,os.clock())
			live.side=-d
			if e.kind=="miss" and not offPost then -- the picture changes, and he has it in his arms (both at once: never a ball that hops)
				keeper.hold=true
				live.hands,live.keep=1,keeper
				pos=pose(keeper.p.X,keeper.p.Z)
				ball.CFrame=CF(cut.hands(keeper))
				if not cut.off and not replay then camera(pos) cam.FieldOfView=cut.zoom(pos) end
			end
		end
		live.on=true -- (your shot's clock ran out, so the stats took it: play goes on, nobody stands frozen till the next minute)
		banner.Text="LIVE"
	end
	-- YOUR SHOT: the shooter lines up in front of the goal you attack (home attacks +X)
	-- and the keeper waits on his line. Returns where the six spots in the goal are on
	-- the screen: spots[col][row] = Vector2 from 0 to 1 across and down the view.
	local shotSet,saveSet,backTo
	local SPOT_Z={-.65*HALF,0,.65*HALF} -- left, middle, right as the shooter sees it
	local SPOT_Y=HALF>6 and {3.1,6.9} or {2.8,5.9}
	local MID=TOP>8 and 4.2 or 3.3 -- where YOUR SHOT looks: the middle of the goal
	local DIVE=.8*6/HALF -- how far towards the ball's corner he dives: his arms do the rest -- low, high
	local function smooth(u) return u*u*(3-2*u) end
	local function goalX()
		for _,p in ipairs(stadium:GetDescendants()) do
			if p:IsA("BasePart") and p.Name=="Crossbar" and p.Position.X>0 then return p.Position.X end
		end
		return 50.9+GX
	end
	-- hide or show a player (the keeper, while you see through his eyes)
	local function showActor(a,on)
		if a.card then
			for _,p in ipairs(a.card.parts) do p.Transparency=on and 0 or 1 end
			return
		end
		local parts={a.body,a.head,a.short,a.hair}
		for _,l in ipairs(a.extra or {}) do table.insert(parts,l[1]) end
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
		CardPlayer.geometry(look,function(name,cf,size,c,round,shape,real)
			local p=Instance.new("Part")
			p.Name=name
			p.Anchored=true
			p.CanCollide=false
			p.Material=Enum.Material.SmoothPlastic
			CardPlayer.shape(p,round,size)
			if shape then CardPlayer.dress(p,shape,real) end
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
		for _,a in ipairs(dressed) do
			undress(a)
			if a.lent then
				a.card.root:Destroy()
				a.card,a.lent=nil,nil
				showActor(a,a.line~="BENCH" or a.sentOff~=true)
			end
		end
		dressed={}
	end
	-- YOUR SHOT / YOUR SAVE: he's his sticker-card self and he moves like one: the card men run, kick and dive on their own
	-- knees and elbows. A plain man (phones) is lent a card body until it's over. (Frozen poses used to slide about.)
	local function star(a)
		if a.card then showActor(a,true) return end
		if a.star or not cardOk then return end
		cut.face(a,false) -- (just fouled: his own face back first, or he'd look hurt for the rest of the match)
		local lent=cardMan(a,a.kit or {shirt={210,210,210},trim={40,40,40},shorts={40,40,40}},a.crest,a.shirtNumber)
		if not lent then dress(a,"stand") table.insert(dressed,a) return end
		showActor(a,false)
		a.card,a.lent=lent,true
		table.insert(dressed,a)
		if a.cf then poseCard(a,a.cf) end
	end
	-- SLOW MOTION as the ball flies: x = real time (0 to 1), gives how much of the move has gone. The run up and strike take
	-- the first `first` of the time and the first `upTo` of the move; the ball leaves fast, then hangs on its way in.
	local function hang(x,first,upTo)
		if x<first then return upTo*x/first end
		local u=(x-first)/(1-first)
		u=u<.35 and u*1.6 or .56+(u-.35)*.44/.65
		return upTo+(1-upTo)*u
	end
	-- the camera leans in after the ball (Reduced Motion: it stays put)
	-- up = how far the camera also climbs (a penalty: over the taker, who ends his run right in front of the lens),
	-- r = how far through that climb
	local function leanIn(from,look,fov,near,up)
		return function(u,r)
			if cut.calm or world then return end
			local e=u*u*(3-2*u)
			cam.FieldOfView=fov+(near-fov)*e
			cam.CFrame=CFrame.lookAt(from+V(0,(up or 0)*(r or 0),0),look:Lerp(ball.Position,.3*e))
		end
	end
	local PEN_RISE=5.6 -- studs: high enough to see the whole goal over the taker (Reduced Motion: up there from the start)
	function scene.lineUp(shooterName,penalty,freekick)
		live.on=false -- your shot has the camera now
		cut.letGo()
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
		local spot=V(gx-(penalty and PEN or 13.5+math.random()*2.5),1.5,zOff)
		local n=0
		local wall
		-- the camera looks from V(gx-34,8,4.2) at the goal (below): keep a clear lane along that line, so nobody
		-- stands between the camera and the goal (21 Dec phone test: a defender filled the view and hid the targets)
		-- the camera leans the ball's way, so the ball and your striker stay in the picture (it was fixed at z 4.2)
		local camZ=penalty and 3.2 or zOff*.55+1
		-- side: -1 = always step left (your striker), 1 = always right (their chasers, so they never land on him)
		local function clear(p,side,gap)
			if freekick or p.X<gx-34 or p.X>gx-2 then return p end
			local lineZ=camZ+(p.X-(gx-34))*((-.4-camZ)/34)
			gap=gap or 4.5
			if math.abs(p.Z-lineZ)>=gap then return p end
			if side==nil then side=p.Z>=lineZ and 1 or -1 end
			return V(p.X,p.Y,lineZ+side*gap)
		end
		if freekick then
			-- FREE KICK: FREE studs out (the setPiece spot), a wall of three WALL studs off the ball between it and the
			-- goal, attackers lurking on the edge of the box, everyone else back; the keeper on his line
			zOff=live.foulZ or (math.random()-.5)*10
			live.foulZ=nil
			spot=V(gx-FREE,1.5,zOff)
			local toGoal=(V(gx,1.5,0)-spot).Unit
			local across=Vector3.new(-toGoal.Z,0,toGoal.X)
			local inWall,lurk=0,0
			wall={}
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" and a.line~="REF" then
					n+=1
					if a.side==-1 and a.line~="GK" and inWall<3 then
						inWall+=1
						local p=spot+toGoal*WALL+across*((inWall-2)*(GX>0 and MatchDay.ROOM.wall or 1.7))
						table.insert(wall,p)
						move(a,p,0,false,nil,nil,math.pi/2) -- facing the ball
					elseif a.side==1 and a.line~="GK" and lurk<2 then
						lurk+=1
						move(a,pose(gx-FREE+WALL-2,zOff*.5+(lurk==1 and -17 or 17)),0,false,nil,nil,-math.pi/2)
					else
						local zSide=n%2==0 and 1 or -1
						move(a,pose(gx-FREE-22-(n%4)*4,zSide*(6+(n%4)*5)),0,false,nil,nil,-a.side*math.pi/2)
					end
				elseif a.line=="REF" then
					move(a,pose(gx-FREE-4,zOff>0 and -12 or 12),0,false,nil,nil,-math.pi/2)
				end
			end
		elseif penalty then
			-- everyone else out of the way, round the edge of the box
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" then
					n+=1
					local zSide=n%2==0 and 1 or -1
					move(a,GX>0 and pose(gx-30-(n%3)*3,zSide*(17+math.floor(n/2)*3.4)) or pose(gx-30+(n%5)*4,zSide*(15+(n%4)*2.5)),0,false,nil,nil,-a.side*math.pi/2)
				end
			end
		else
			local chasers,mates=0,0
			for _,a in ipairs(actors) do
				if a~=shooter and a~=keeper and a.line~="BENCH" then
					n+=1
					if a.side==-1 and a.line=="DEF" and chasers<2 then
						chasers+=1
						move(a,clear(at(spot,chasers==1 and -2.2 or -5,0,chasers==1 and 3.8 or 6.4),1,6),0,false,nil,nil,-math.pi/2) -- the far side of the ball from your striker (he's on the left), so they don't stand in front of him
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
		-- (a penalty: he walks up to it from further back, so there are two or three strides in his run)
		local walkTo=penalty and at(spot,-5.4,0,-2.6) or nil
		local walkFrom=penalty and at(spot,-10,0,-4.4) or nil
		move(shooter,walkFrom or freekick and at(spot,-3,0,-3.6) or clear(at(spot,-2.6,0,-2.2),-1),0,false,nil,nil,-math.pi/2)
		local keeperX=gx-((penalty or freekick) and 1 or 3.2)
		move(keeper,pose(keeperX,zOff*.25),0,false,nil,nil,math.pi/2)
		ball.CFrame=CF(spot+V(0,.7,0))
		if freekick then
			-- behind the ball and a bit up, so the goal shows over the wall
			cam.FieldOfView=GX>0 and 27 or 29
			cam.CFrame=CFrame.lookAt(spot+(GX>0 and V(-26,11.5,-zOff*.2) or V(-17,7.5,-zOff*.15)),V(gx,GX>0 and .5 or 2.6,0)) -- (far enough back for the ball to be in the picture: it was cut off at the bottom)
		else
			-- low behind the ball and zoomed in, so the goal fills the view (a penalty: lower still, right behind him)
			cam.FieldOfView=HALF>6 and 26 or 21
			cam.CFrame=CFrame.lookAt(V(gx-(penalty and PEN+19 or 34),penalty and (cut.calm and 5.6+PEN_RISE or 5.6) or 8,camZ),V(gx,MID,-.4))
		end
		banner.Visible=false
		star(shooter)
		star(keeper)
		shotSet={gx=gx,shooter=shooter,keeper=keeper,spot=spot,swaying=true,name=shooterName,freekick=freekick,penalty=penalty,walkTo=walkTo,wall=wall}
		-- the keeper bounces on his line while you choose
		task.spawn(function()
			local t0=os.clock()
			while shotSet and shotSet.swaying and view.Parent do
				local t=os.clock()-t0
				move(keeper,pose(keeperX,zOff*.25+math.sin(t*2.6)*1.1)+V(0,penalty and math.abs(math.sin(t*7))*.22 or 0,0),t,false,nil,nil,math.pi/2)
				if walkTo then move(shooter,walkFrom:Lerp(walkTo,smooth(math.min(1,t/1.3))),t,false,nil,nil,-math.pi/2) end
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
		return {spots=spots,topLeft=screen(V(gx,TOP,-HALF)),bottomRight=screen(V(gx,1.4,HALF))}
	end
	-- Stop waiting for a shot that won't come (skipped, or the match ended)
	function scene.endShot()
		if shotSet then shotSet.swaying=false end
		if saveSet then
			saveSet.swaying=false
			for _,g in ipairs(saveSet.gloves or {}) do g[1]:Destroy() end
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
		if shot.outcome=="miss" then target=V(gx+5,HALF>6 and 13.7 or 9.6,SPOT_Z[col]*1.2)
		elseif shot.outcome=="post" then
			target=col==2 and V(gx,TOP-.1,SPOT_Z[col]) or V(gx,SPOT_Y[row],(col==1 and -1 or 1)*(HALF-.2))
		elseif shot.outcome=="save" then target=V(gx-1.2,SPOT_Y[row],SPOT_Z[col]*.9)
		elseif shot.outcome=="wall" then
			-- charged down: into the middle of the wall at head height
			local wc=spot+(V(gx,1.5,0)-spot).Unit*(WALL-.4)
			target=V(wc.X,3.6,wc.Z)
		end
		-- a free kick goes up over the wall and bends back down (a shot from close in barely rises)
		local lift=set.freekick and shot.outcome~="wall" and (GX>0 and 7.5 or 5.5) or set.freekick and 1.5 or 1.2
		local bend=set.freekick and shot.outcome~="wall" and (spot.Z>0 and -2.2 or 2.2) or 0
		local keeperFrom=keeper.p
		local caught=shot.outcome=="save" and HALF>6 -- (in the big goal: he goes just far and high enough to have it at his chest)
		local diveZ=SPOT_Z[kc]*(caught and .43 or DIVE)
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
		local base=cam.CFrame.Position
		local chase=leanIn(base,V(gx,MID,-.4),cam.FieldOfView,cam.FieldOfView*.78,set.penalty and PEN_RISE or 0)
		frame(cut.calm and 1.05 or 1.45,function(x,t)
			local f=cut.calm and x or hang(x,.33,.45)
			if not struck and f>=.45 then struck=true sound("kick") end
			local run=math.min(1,f/.45)
			move(shooter,runFrom:Lerp(kickAt,run),t,false,strike(f,.45),nil,-math.pi/2)
			local fly=math.max(0,(f-.45)/.55)
			-- the ball rises then dips into its spot
			local b=ballFrom:Lerp(target,fly)+V(0,math.sin(fly*math.pi)*lift,math.sin(fly*math.pi)*bend)
			ball.CFrame=CF(b)
			chase(fly,smooth(math.min(1,f/.5)))
			-- the keeper guesses: he goes as the ball is struck
			local leap=math.max(0,(f-(set.penalty and .5 or .42))/(set.penalty and .44 or .5)) -- (a penalty: he goes a beat after the kick)
			local reach=math.sin(math.min(1,leap)*math.pi/2)
			local high=caught and row==2 and kc==col -- up where the ball is as it gets there; he comes down with it
			local up=high and (col==2 and 1.4 or 3.2) or row==2 and kc==col and 1.4 or set.penalty and .25 or .5
			if shot.outcome=="save" and diveSign==0 then if row==2 then keeper.high=reach elseif fly>.55 then keeper.hold=true end end -- (straight at him: hands up for it, or out in front)
			move(keeper,keeperFrom:Lerp(pose(gx-1.2,diveZ),reach)+V(0,(high and reach or math.sin(math.min(1,leap)*math.pi))*up,0),t,false,nil,
				diveSign~=0 and diveSign*reach*1.39 or nil,math.pi/2)
			if shot.outcome=="save" then cut.take(keeper,fly) end
			atmosphere(t)
		end)
		local landing,last=keeper.p,ball.Position
		if shot.outcome=="post" then sound("post") end
		if shot.outcome=="save" then
			-- he holds on to it (Mark 21 Dec: "make him catch the ball"), then gets up with it at his chest
			-- (27 Dec: it's in his gloves already, and goes wherever they go)
			local up=pose(gx-1.2,landing.Z)
			keeper.hold=true
			frame(.75,function(f,t)
				local g=math.min(1,f*1.6)
				move(keeper,landing:Lerp(up,g),t,false,nil,diveSign~=0 and diveSign*1.39*(1-g) or nil,math.pi/2)
				ball.CFrame=CF(cut.hands(keeper))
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
			frame(.12,function(f,t)
				ball.CFrame=CF(last:Lerp(V(net.back-.75,last.Y*.92,last.Z),f))
			end)
			net.hit(1,ball.Position)
			local inNet=ball.Position
			frame(1.3,function(f,t)
				ball.CFrame=net.fall(inNet,1,f*1.3)
				move(shooter,at(kickAt,0,math.abs(math.sin(f*math.pi*2))*1.8,0),t,true,nil,nil,math.pi)
				atmosphere(t,1)
			end)
			live.restart=-1 -- they kick off next (as after scene.shot)
		else
			frame(.5,function(f,t) ball.CFrame=CF(last:Lerp(last+V(6,-3,0),f)) atmosphere(t) end)
		end
		keeper.high=nil
		move(keeper,landing,0,false,nil,nil,math.pi/2)
		if shot.outcome=="save" then ball.CFrame=CF(cut.hands(keeper)) end
		backTo={what=shot.outcome,d=1,z=ball.Position.Z}
	end
	-- YOUR SAVE: you're the keeper, seeing their shooter through your own eyes (home
	-- defends -X). tell = 1..3: the side he's eyeing, as you see it. The dive is then
	-- shown from a TV camera at the side.
	function scene.lineUpSave(shooterName,tell,freekick)
		live.on=false -- your save has the camera now
		cut.letGo()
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
		local spot=V(-gx+(freekick and FREE or PEN),1.5,0)
		local n,wall=0,0
		for _,a in ipairs(actors) do
			if a~=shooter and a~=keeper and a.line~="BENCH" then
				n+=1
				local zSide=n%2==0 and 1 or -1
				if freekick and a.side==1 and wall<3 then -- your wall, covering one side: he and the ball stay in sight past the end of it
					wall+=1
					move(a,pose(spot.X-WALL,-1.7-(wall-1)*MatchDay.ROOM.wall),0,false,nil,nil,-math.pi/2)
				elseif freekick then move(a,pose(-gx+50+(n%4)*6,zSide*(12+math.floor(n/2)*4)),0,false,nil,nil,-a.side*math.pi/2) -- (well back and wide: him, the wall and the ball are all there is to see)
				else move(a,GX>0 and pose(-gx+30+(n%3)*3,zSide*(9+math.floor(n/2)*3.4)) or pose(-gx+28+(n%5)*4,zSide*(15+(n%4)*2.5)),0,false,nil,nil,-a.side*math.pi/2) end
			end
		end
		-- he stands off to one side and looks where he's going to put it
		local start=at(spot,3,0,1.6)
		move(shooter,start,0,false,nil,nil,math.pi/2+(SPOT_Z[tell or 2]>0 and .35 or SPOT_Z[tell or 2]<0 and -.35 or 0))
		move(keeper,pose(-gx+1,0),0,false,nil,nil,-math.pi/2)
		ball.CFrame=CF(spot+V(0,.7,0))
		showActor(keeper,false) -- you are him
		star(shooter)
		local near=freekick and GX>0 and 1.75 or 1 -- (a free kick's further out now: zoomed in on him, the gloves held as much further off so they look the same)
		cam.FieldOfView=near>1 and 30 or 50
		cam.CFrame=CFrame.lookAt(V(-gx+.8,5.3,0),V(-gx+16,near>1 and 4.3 or 2.8,0))
		banner.Visible=false
		-- YOUR GLOVES at the bottom of the view, in your keeper's own sleeves. They bob while you wait and go the way you dive.
		local gloves={}
		local gk=keeper.kit or {shirt={70,200,110},trim={250,250,250}}
		for _,side in ipairs({-1,1}) do
			local function piece(name,w,h,d,c,x,y,z)
				local p=part(name,w,h,d,C(c[1],c[2],c[3]))
				p.CastShadow=false
				table.insert(gloves,{p,side,CF(side*x,y,z)})
			end
			local white={245,247,250}
			piece("MyGlove",.36,.34,.17,white,0,0,0)
			for f=0,3 do piece("MyGlove",.075,.24,.13,white,-.135+f*.09,.27-math.abs(f-1.4)*.025,0) end
			piece("MyGlove",.1,.22,.13,white,-.235,.06,0)
			piece("MyGlove",.38,.1,.2,gk.trim or white,0,-.2,0)
			piece("MySleeve",.34,.6,.24,gk.sleeves or gk.shirt,.03,-.53,.04)
		end
		local lean=V()
		local function gloveStep(t,dt)
			local want=saveSet and saveSet.reach or V()
			lean=lean:Lerp(want,1-math.exp(-12*dt))
			for _,g in ipairs(gloves) do
				local bob=cut.calm and 0 or math.sin(t*5.2+g[2]*.7)*.025
				g[1].CFrame=cam.CFrame*CF(g[2]*(.92-math.abs(lean.X)*.35)+lean.X,-.72+bob+lean.Y,-2.5*near)*CFrame.Angles(-.25,0,-g[2]*.22-lean.X*.4)*g[3]
			end
		end
		saveSet={gx=gx,shooter=shooter,keeper=keeper,spot=spot,start=start,swaying=true,gloves=gloves,freekick=freekick}
		gloveStep(0,0)
		task.spawn(function()
			local t0=os.clock()
			local before=t0
			while saveSet and saveSet.swaying and view.Parent do
				local t=os.clock()-t0
				gloveStep(t,os.clock()-before)
				before=os.clock()
				move(keeper,pose(-gx+1,math.sin(t*2.6)*.9),t,false,nil,nil,-math.pi/2)
				atmosphere(os.clock())
				game:GetService("RunService").RenderStepped:Wait()
			end
		end)
		return {firstPerson=true}
	end
	-- the way you dive (col 1..3 as you see it, row 1 low / 2 high): your hands go first
	function scene.reach(col,row)
		if saveSet then saveSet.reach=V((col-2)*.62,row==2 and .5 or -.02,0) end
	end
	local function glovesOff(set)
		for _,g in ipairs(set and set.gloves or {}) do g[1]:Destroy() end
	end
	-- His run up to the ball, stopping just before he strikes it
	function scene.runUp(seconds)
		local set=saveSet
		if not set then return end
		local kickAt=at(set.spot,1.3,0,.5)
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
		glovesOff(set)
		local gx,shooter,keeper,spot=set.gx,set.shooter,set.keeper,set.spot
		local kickAt=set.kickAt or at(spot,1.3,0,.5)
		local col,row,kc=shot.col or 2,shot.row or 1,shot.keeperCol or 2
		local z=SPOT_Z[col]
		local target=V(-gx-.6,SPOT_Y[row],z)
		if shot.outcome=="save" then target=V(-gx+1.2,SPOT_Y[row],z*.85)
		elseif shot.outcome=="post" then target=V(-gx,SPOT_Y[row],(z>=0 and 1 or -1)*(HALF-.2))
		elseif shot.outcome=="miss" then target=V(-gx-4,SPOT_Y[row]*.8,(z>=0 and 1 or -1)*(HALF>6 and 13 or 9))
		elseif shot.outcome=="wall" then target=V(spot.X-WALL+.5,3.2,-2.4) end
		-- now watch it from the TV camera, out by the side of the box
		star(keeper)
		star(shooter)
		local eye,mid,fov=V(-gx+19,10,22),V(-gx+4,3,0),36
		if set.freekick then eye,mid,fov=GX>0 and V(-gx+40,17,40) or V(-gx+30,14,31),V(-gx+(GX>0 and 23 or 15),2,0),GX>0 and 54 or 46 end -- (from further out: him, the wall and the goal)
		cam.FieldOfView=fov
		cam.CFrame=CFrame.lookAt(eye,mid)
		local keeperFrom=keeper.p
		local caught=shot.outcome=="save" and HALF>6 -- (in the big goal: he goes just far and high enough to have it at his chest)
		local diveZ=SPOT_Z[kc]*(caught and .43 or DIVE)
		local diveSign=diveZ>0 and -1 or diveZ<0 and 1 or 0 -- he faces +X, so the roll is the other way
		local late=shot.timing=="late" and .18 or 0
		local ballFrom=spot+V(0,.7,0)
		local struck=false
		local chase=leanIn(eye,mid,fov,28)
		frame(cut.calm and .75 or set.freekick and 1.35 or 1.1,function(x,t)
			local f=cut.calm and x or hang(x,.14,.2)
			if not struck and f>=.2 then struck=true sound("kick") end
			local swing=f<.25 and 1.08*math.sin(f/.25*math.pi) or nil
			move(shooter,kickAt,t,false,swing,nil,math.pi/2)
			local fly=math.max(0,(f-.2)/.8)
			ball.CFrame=CF(ballFrom:Lerp(target,fly)+V(0,math.sin(fly*math.pi)*(set.freekick and shot.outcome~="wall" and 6 or .8),0))
			chase(fly)
			local leap=math.max(0,(f-.15-late)/.6)
			local reach=math.sin(math.min(1,leap)*math.pi/2)
			local high=caught and row==2 and kc==col
			local up=high and (col==2 and 1.4 or 3.2) or (shot.keeperRow or (kc==col and row) or 1)==2 and 1.4 or .5
			if shot.outcome=="save" and diveSign==0 then if row==2 then keeper.high=reach elseif fly>.55 then keeper.hold=true end end
			move(keeper,keeperFrom:Lerp(pose(-gx+1.2,diveZ),reach)+V(0,(high and reach or math.sin(math.min(1,leap)*math.pi))*up,0),t,false,nil,
				diveSign~=0 and diveSign*reach*1.39 or nil,-math.pi/2)
			if shot.outcome=="save" then cut.take(keeper,fly) end
			atmosphere(t)
		end)
		local landing,last=keeper.p,ball.Position
		if shot.outcome=="post" then sound("post") end
		if shot.outcome=="save" then
			-- caught! held to his chest while he gets up (Mark 21 Dec)
			-- (27 Dec: it's in his gloves already, and goes wherever they go)
			local up=pose(-gx+1.2,landing.Z)
			keeper.hold=true
			frame(.75,function(f,t)
				local g=math.min(1,f*1.6)
				move(keeper,landing:Lerp(up,g),t,false,nil,diveSign~=0 and diveSign*1.39*(1-g) or nil,-math.pi/2)
				ball.CFrame=CF(cut.hands(keeper))
				atmosphere(t,1)
			end)
			landing=keeper.p
		elseif shot.outcome=="post" or shot.outcome=="wall" then
			local away=shot.outcome=="wall" and spot+V(5,.7,-8) or V(-gx+9,2.2,last.Z+(last.Z>=0 and 7 or -7))
			frame(.6,function(f,t)
				ball.CFrame=CF(last:Lerp(away,f)+V(0,math.sin(f*math.pi)*2.2,0))
				atmosphere(t,1)
			end)
		elseif shot.outcome=="goal" then
			sound("net")
			sound("cheer")
			frame(.12,function(f,t) ball.CFrame=CF(last:Lerp(V(-net.back+.75,last.Y*.92,last.Z),f)) end)
			net.hit(-1,ball.Position)
			local inNet=ball.Position
			frame(1.1,function(f,t)
				ball.CFrame=net.fall(inNet,-1,f*1.1)
				move(shooter,at(kickAt,0,math.abs(math.sin(f*math.pi*2))*1.8,0),t,true,nil,nil,0)
				atmosphere(t,-1)
			end)
			live.restart=1 -- you kick off next
		else
			frame(.5,function(f,t) ball.CFrame=CF(last:Lerp(last+V(-6,-1,0),f)) atmosphere(t) end)
		end
		keeper.high=nil
		move(keeper,landing,0,false,nil,nil,-math.pi/2)
		if shot.outcome=="save" then ball.CFrame=CF(cut.hands(keeper)) end
		backTo={what=shot.outcome,d=-1,z=ball.Position.Z}
	end
	-- After your shot or save has been shown: back to the match camera
	-- a cut: everyone in his place for where the ball is, keepers in their goals
	local function allToPlaces()
		for _,a in ipairs(actors) do
			if a.line=="GK" then move(a,a.base,0)
			elseif plays(a) then move(a,onPitch(at(a.base,pos.X*SHAPE[3],0,pos.Z*SHAPE[4]),46,29),0) end
		end
		for _=1,5 do -- nobody on top of anybody
			for _,a in ipairs(actors) do
				local push=plays(a) and a.line~="GK" and cut.crowd(a,a.p)
				if push and push.Magnitude>.05 then move(a,onPitch(a.p+push*.7,46,29),0) end
			end
		end
		live.eye=pos
		live.runs,live.runsAt,live.marks,live.marksAt,live.presser={},0,{},0,nil
	end
	-- HIGHLIGHTS (Mark, 23 Dec: "edit the game like a highlight reel"): straight into the next bit of action, under the
	-- match screen's wipe: the side it belongs to is already breaking forward, everybody on the move
	function scene.cutTo(side)
		if world or busy>0 or live.held or shotSet or saveSet or (live.setUntil and os.clock()<live.setUntil) then return end
		undressAll()
		net.rest()
		local d=side=="home" and 1 or side=="away" and -1 or (math.random()<.5 and 1 or -1)
		live.restart,live.fly,live.chase,live.focus,live.against,live.settle,live.setUntil,live.gkKickAt=nil,nil,nil,nil,nil,nil,nil,nil
		live.kickUntil,live.kickTo=nil,nil
		live.owner=nil -- (a new move: nobody is being tackled for it)
		cut.letGo()
		if cut.ribbon then cut.fade(math.huge) end
		pos=pose(d*(9+GX*.8+math.random()*9),(math.random()-.5)*30)
		allToPlaces()
		local man=nearestTo(pos,d)
		if man then
			move(man,at(pos,-d*1.4,0,0),0)
			live.last=nil
			hasIt(man,os.clock())
		end
		for _,a in ipairs(actors) do
			if plays(a) and a.line~="GK" and a.shown then
				a.yaw=math.atan2(-d,0)
				local go=a==man and MV.dribble or a.side==d and MV.jog or MV.walk*1.4
				a.v,a.speed,a.gait,a.phase=V(d*go,0,0),go,1,math.random()
			end
		end
		live.side,live.on=d,true
		live.target=pose(d*(30+GX),pos.Z*.6)
		cut.view="TV"
		ball.CFrame=CF(at(pos,0,.7,0))
		camera(pos)
	end
	function scene.backToMatch()
		undressAll()
		net.rest()
		cut.letGo()
		if not backTo then return end
		-- IT GOES ON FROM WHAT HAPPENED (Mark, 28 Dec: "I'm concerned about continuity"): the ball was put down in midfield whatever
		-- came of it. A goal: it lies in the net till they kick off. Saved, or past the goal: their keeper has it. Off the post or the
		-- wall: a defender gets to it first.
		local was,d=backTo,backTo.d
		backTo=nil
		local keeper
		for _,a in ipairs(actors) do if a.side==-d and a.line=="GK" then keeper=a end end
		local goal,loose=was.what=="goal",was.what=="post" or was.what=="wall"
		if goal then pos=pose(d*(net.back-1.95),was.z)
		elseif loose or not keeper then pos=pose(d*(50+GX-(was.what=="wall" and BOX+6 or BOX*.6)),math.clamp(was.z,-20,20))
		else pos=pose(keeper.base.X,keeper.base.Z) end
		ball.CFrame=CF(at(pos,0,.7,0))
		live.owner,live.fly,live.chase,live.focus,live.against=nil,nil,nil,nil,nil
		cam.FieldOfView=TV_FOV
		banner.Visible=true
		-- a cut back to the play: everyone in his place for where the ball is. (They carried on from the line-up, so a keeper
		-- could be 100 studs from his goal: Mark, 23 Dec, "the keeper is getting way out of position")
		allToPlaces()
		if not goal then
			local t=os.clock()
			local has=not loose and keeper or nearestTo(pos,-d)
			if has then
				if has==keeper then
					keeper.hold=true
					move(keeper,keeper.base,0)
					live.hands,live.keep=1,keeper -- (in his arms already)
					ball.CFrame=CF(cut.hands(keeper))
				else move(has,at(pos,d*1.4,0,0),0) end
				hasIt(has,t)
				live.side,live.kickSide,live.kickUntil=-d,-d,t+3
			end
		end
		camera(pos)
		banner.Text="LIVE"
		live.on=true -- play goes on straight away (everyone stood frozen in rows until the next minute came)
	end
	-- GOAL CELEBRATIONS: after a goal the scorer, as his sticker-card self (his own kit,
	-- badge, face), does one of GPT's moves from Celebrations.MOVES. Each move has four key
	-- poses; the angles go on the same joints CardPlayer uses, so REST below must match
	-- CardPlayer's "stand" pose (side 1) exactly.
	local Celebrations
	-- (REST, HEAD, LIMB, deg and joints are up by the card men: MatchDay's 3D men use them too)
	-- (how he moves from pose to pose, his joints and keeping him on the turf: Celebrations.motion, shared with CardPlayer)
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
	live.clear=function(from,to,skip)
		local near={}
		for _,p in ipairs(solidList()) do
			if p.Name~="Pitch" and segDist(p.Position,from,to)<=p.Size.Magnitude/2 then table.insert(near,p) end
		end
		return clearTo(to,from,near,skip)>=.999
	end
	-- the camera spot: the touchline-side close-up if it can see him, else the first clear side (35, 70,
	-- 110 degrees either way, then the far side), else in closer on the side with the most room.
	-- Returns the spot, the flat way from him to it, and the parts near enough to matter.
	local function celebCam(spot,d,skip,near)
		local pref=V(spot.X-d*6,CC.height,math.min(spot.Z+15,32+GZ))
		local flat=V(pref.X-spot.X,0,pref.Z-spot.Z)
		local dist=math.max(flat.Magnitude,CC.closest+1)
		local dir=flat.Magnitude>.01 and flat.Unit or V(0,0,1)
		local chest,head=spot+V(0,2.9,0),spot+V(0,4.6,0)
		local choosing=not near
		if not near then
			near={}
			local reach=dist+4
			for _,p in ipairs(solidList()) do
				if (p.Position-spot).Magnitude-p.Size.Magnitude/2<reach then table.insert(near,p) end
			end
		end
		-- how many men stand between him and there (choosing the side, not on the rechecks: by then they've moved off)
		local function men(there,dv)
			local n=0
			for _,a in ipairs(actors) do
				if a~=skip and a.shown and a.line~="BENCH" then
					local off=V(a.shown.X-spot.X,0,a.shown.Z-spot.Z)
					local along=off:Dot(dv)
					if along>1 and along<dist+1 and (off-dv*along).Magnitude<2.2 then n+=1 end
				end
			end
			return n
		end
		local fewest,free,freeDir=math.huge,nil,nil
		local bestU,bestSpot,bestDir=-1,nil,dir
		for _,angle in ipairs({0,35,-35,70,-70,110,-110,180}) do
			local r=math.rad(angle)
			local dv=V(dir.X*math.cos(r)-dir.Z*math.sin(r),0,dir.X*math.sin(r)+dir.Z*math.cos(r))
			local there=V(spot.X,CC.height,spot.Z)+dv*dist
			local u=math.min(clearTo(chest,there,near,skip),clearTo(head,there,near,skip))
			if u>=.999 then
				local n=choosing and men(there,dv) or 0
				if n==0 then return there,dv,near end
				if n<fewest then fewest,free,freeDir=n,there,dv end
			end
			if u>bestU then bestU,bestSpot,bestDir=u,there,dv end
		end
		if free then return free,freeDir,near end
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
		local rig=Celebrations.rig(parts,HEAD,LIMB)
		local motion=Celebrations.motion(mv,{fast=fast,seconds=not fast and tonumber(seconds) or nil,calm=cut.calm})
		-- (THE GRAND FINALE's own clock: its sparks go with its poses)
		local slow,into=fast and .5 or 1,fast and .12 or .3
		local total=motion.total
		-- a few team-mates jog over to him
		local mates={}
		for _,a in ipairs(actors) do
			if a~=scorer and a.side==d and a.line~="BENCH" and a.line~="GK" then table.insert(mates,a) end
		end
		table.sort(mates,function(x,y) return (x.p-spot).Magnitude<(y.p-spot).Magnitude end)
		local right=V(toCam.Z,0,-toCam.X)
		local spots={spot-toCam*2.6+right*3.2,spot-toCam*2.6-right*3.2,spot-toCam*4.2}
		local runs={}
		for i=1,math.min(3,#mates) do
			-- (one coming from the camera's side runs round, not across the picture)
			local from=mates[i].shown or mates[i].p
			local off=V(from.X-spot.X,0,from.Z-spot.Z)
			local bend=off:Dot(toCam)>-1 and (i==1 and 1 or i==2 and -1 or off:Dot(right)>=0 and 1 or -1)*5 or 0
			runs[i]={mates[i],from,spots[i],right*bend}
		end
		-- everybody else gets out of the picture: a man (the referee, their defenders) standing between the scorer and
		-- the camera jogs off to the side
		local clear={}
		for _,a in ipairs(actors) do
			local his=a==scorer or a.line=="BENCH" or not a.shown
			for _,r in ipairs(runs) do his=his or r[1]==a end
			if not his then
				local off=V(a.shown.X-camPos.X,0,a.shown.Z-camPos.Z)
				local ahead,side=-off:Dot(toCam),off:Dot(right)
				local far=V(camPos.X-spot.X,0,camPos.Z-spot.Z).Magnitude
				if ahead>-2 and ahead<far+(a==ref and 3 or 1) and math.abs(side)<ahead*.8+4 then
					local to=a.shown+right*((side>=0 and 1 or -1)*(math.max(ahead,0)*.8+6)-side)+toCam*math.clamp(ahead,0,4)
					table.insert(clear,{a,a.shown,to,(to-a.shown).Magnitude*1.5/MV.run}) -- (smooth() is half as quick again in the middle)
				end
			end
		end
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
			local q=motion.at(s)
			local j,high=rig.place(q,{motion.at(math.max(0,s-.04)),motion.at(s+.04)})
			local here=base*CF(q.x,high,q.z)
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
				local c=smooth(math.min(1,s/math.min(.5,total*.35))) -- (quick: slower, and he was hidden behind men on the way in)
				cam.CFrame=camFrom:Lerp(CFrame.lookAt(camPos,focus),c)
				cam.FieldOfView=fovFrom+(CC.fov-fovFrom)*c
			end
			local jog=math.min(1,s/math.min(1.3,total*.7))
			-- his shadow goes with him as he slides or leaps
			local under=CF(spot)*CFrame.Angles(0,yaw+math.pi,0)*CF(q.x,0,q.z)
			placeShadow(scorer.shadow,under.Position,math.max(0,q.lift))
			for i,r in ipairs(runs) do
				local there=jog>=1
				local toHim=spot-r[1].p
				local face=there and toHim.Magnitude>.01 and math.atan2(-toHim.X,-toHim.Z) or nil
				-- there: arms up and waving, bouncing on the spot, each in his own time (standing still they looked like posts)
				if there then
					r[5]=r[5] or s
					r[1].mood,r[1].moodTill="cheer",os.clock()+.35
				end
				local hop=there and not cut.calm and math.abs(math.sin((s-r[5])*(6.2+i*.7)))*.55*math.min(1,(s-r[5])*3) or 0
				move(r[1],r[2]:Lerp(r[3],smooth(jog))+r[4]*math.sin(smooth(jog)*math.pi)+V(0,hop,0),t,false,nil,nil,face)
			end
			for _,r in ipairs(clear) do move(r[1],r[2]:Lerp(r[3],smooth(math.min(1,s/math.max(r[4],.1)))),t) end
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
			-- his right arm swings up over his head; the card is in his hand
			if not ref.cf then return end
			ref.signal=up
			move(ref,stand,0,false,nil,nil,faceRef)
			local here=base*ref.cf card.CFrame=here*CF((here:Inverse()*CF(inHand(ref))).Position) -- flat on to the camera
			card.Transparency=up>.35 and 0 or 1
		end
		-- THE FREE KICK FOR IT (Mark, 28 Dec: one moment didn't follow on from the last): the ball's on the spot while he's in the book,
		-- one of the side that was fouled walks up to it, and he plays it as soon as the card's away. (Nobody ever took one.)
		local fk=cut.foulAt
		cut.foulAt=nil
		if fk and os.clock()-fk.at>15 then fk=nil end
		local taker,kickFrom,walked
		if fk then
			-- (clear of the man who's down, and on the far side of him from the camera)
			-- (29 Dec: taken from where the ball rolled to. It was put back by the man who's down, and you saw it hop 13 studs)
			local rolled=flat(pos-fk.spot)
			if rolled>16 or flat(pos-mid)<5 or math.abs(pos.Z)>30+GZ then
				local far=camPos.Z>mid.Z and -5 or 5
				pos=at(fk.spot,-fk.d,0,math.abs(fk.spot.Z+far)<30+GZ and far or -far)
			end
			ball.CFrame=CF(at(pos,0,.7,0))
			live.owner,live.fly,live.chase,live.focus,live.against,live.kickTo=nil,nil,nil,nil,nil,nil
			taker=nearestTo(pos,fk.d,fk.man)
			if taker then kickFrom,walked=taker.shown or taker.p,os.clock() end
		end
		local function walkUp(t)
			if not taker then return end
			local now=os.clock()
			local step=MV.run*(fast and 1.4 or 1)*(now-walked)
			walked=now
			-- he never walks between the camera and the card (seen in Studio, 28 Dec: his back hid the referee): he goes round behind them
			-- (29 Dec: he stood and waited, 19 studs from the ball, till it was all over)
			local see=V(mid.X-camPos.X,0,mid.Z-camPos.Z)
			local away,far=see.Unit,see.Magnitude+3
			local function clear(p)
				local v=V(p.X-camPos.X,0,p.Z-camPos.Z)
				local deep=v:Dot(away)
				return world or deep<-1 or deep>far or (v-away*deep).Magnitude>math.max(deep,0)*.9+2
			end
			local goal=at(pos,-fk.d*1.4,0,.3)
			local to=toward(kickFrom,goal,step)
			if not clear(to) then
				local way=V(goal.X-kickFrom.X,0,goal.Z-kickFrom.Z)
				local across=way-away*way:Dot(away)
				to=across.Magnitude>.05 and at(kickFrom,across.Unit.X*step,0,across.Unit.Z*step) or kickFrom
				if not clear(to) then to=at(kickFrom,away.X*step,0,away.Z*step) end
				if not clear(to) and clear(kickFrom) then to=kickFrom end
			end
			kickFrom=to
			move(taker,kickFrom,t)
		end
		local jog=math.min(total*.3,.9)
		frame(jog,function(f,t)
			walkUp(t)
			move(ref,from:Lerp(stand,smooth(f)),t,false,nil,nil,f>.7 and faceRef or nil)
			move(man,spot,0,false,nil,nil,faceMan)
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		local up=fast and .2 or .35
		local swapAt=second and (total-jog)*.5 or nil
		frame(total-jog,function(f,t)
			walkUp(t)
			local s=f*(total-jog)
			arm(math.min(1,s/up))
			if swapAt and s>=swapAt then card.Color=C(226,38,38) end
			-- a booked man protests (arms out); a red: head down, still
			move(man,spot,0,not red and s>up and s<up+.8,nil,nil,faceMan)
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		card:Destroy()
		ref.signal=nil
		if red then
			-- off he goes towards the tunnel, then he's gone for the rest of the match
			local off=pose(spot.X,math.min(36+GZ,GZ>0 and spot.Z+24 or 99))
			frame(fast and .5 or 1,function(f,t)
				walkUp(t)
				move(man,spot:Lerp(off,f),t)
				cam.CFrame=CFrame.lookAt(camPos,look)
			end)
			showActor(man,false)
			if man.shadow then man.shadow.part.Transparency=1 end
			man.line="BENCH"
			man.sentOff=true
			cut.mend(man) -- (his plaster goes with him)
		end
		if live.over then live.held=wasHeld return end -- (SKIP while the card was up: it's full time, nobody plays on)
		move(ref,stand,0)
		-- back up to the match camera (a choice straight after a booking was seen from the close-up: you couldn't see the attack)
		if taker then
			-- (the picture cuts here: he's by the ball when it comes back, not still on his way round the referee: 29 Dec)
			local off=V(taker.p.X-pos.X,0,taker.p.Z-pos.Z)
			if not world and off.Magnitude>3.5 then
				local way=math.atan2(off.Z,off.X)
				for k=0,11 do
					local turn=way+(k%2==0 and 1 or -1)*math.ceil(k/2)*.5
					local p=at(pos,math.cos(turn)*3.5,0,math.sin(turn)*3.5)
					local free=true
					for _,b in ipairs(actors) do if b~=taker and b.line~="BENCH" and b.p and flat(b.p-p)<MatchDay.SPACE+.3 then free=false end end
					if free then move(taker,p,0) break end
				end
			end
			live.on,live.chase=true,taker
			live.side,live.kickSide,live.kickUntil=fk.d,fk.d,os.clock()+4
			live.eye=pos
		end
		if not world then camera(pos) cam.FieldOfView=cut.zoom(pos) end
		live.held=wasHeld
	end
	-- THE FOUL, once, as it happens (Mark, 22 Dec: "I like the penalty animation"). NOT a replay. The man fouled runs
	-- with the ball, the defender comes across, their legs meet, he goes down and slides, the ball rolls on; his two
	-- nearest mates put an arm up and the defender turns to the referee. foul = { side = the side fouled, who = the man
	-- fouled, by = the man who fouls him, spot = "penalty" / "freekick" / nil (where he is) }. stop() ends it early.
	-- He stays down through the whistle or the card, and gets up when play goes on.
	-- how = "trip" / "slide" (a late one) / "pull" (his shirt) / "push" (in the back); not said = any of them.
	function scene.foul(foul,fast,stop)
		if not view.Parent or type(foul)~="table" then return end
		local d=(foul.side=="home" or foul.side==1) and 1 or -1
		local man,by
		for _,a in ipairs(actors) do
			if plays(a) and a.side==d and foul.who and a.name==foul.who then man=a end
			if plays(a) and a.side==-d and foul.by and a.name==foul.by then by=a end
		end
		if not man or man.line=="GK" then man=standIn(d) end
		if not man then return end
		if not by or by.line=="GK" then by=nearestTo(man.p,-d) end
		if not by then return end
		local wasHeld=live.held
		live.held=true
		live.on=true
		live.setUntil=nil -- (a corner that was still set up is over: he'd have lain there till it ran out)
		local gx=goalX()
		local z=math.clamp(man.p.Z,-17-GZ,17+GZ)
		local spot
		if foul.spot=="penalty" then spot=pose(d*(gx-(GX>0 and 16 or 10.5)),z>=0 and 5 or -5)
		elseif foul.spot=="freekick" then z=math.clamp(z,-7,7) live.foulZ=z spot=pose(d*(gx-FREE),z)
		else
			-- NEVER IN A BOX (Mark, 28 Dec: "foul in box, no penalty"): the words only say he's booked for it, and it happened wherever
			-- the man was standing, a step from goal sometimes. Not in the shooting spots for a free kick either
			spot=pose(d*math.clamp(man.p.X*d,-(50+GX-BOX-14),50+GX-FREE-(GX>0 and 14 or 10)),z)
			cut.foulAt={spot=spot,d=d,man=man,at=os.clock()} -- (scene.booking gives the free kick)
		end
		local how=foul.how
		if how~="trip" and how~="slide" and how~="pull" and how~="push" then how=({"trip","slide","pull","push"})[math.random(4)] end
		live.foulHow=how
		local behind=how=="pull" or how=="push"
		local across=-1 -- he comes from the far side, so he never hides the man he fouls
		local run=fast and .45 or .85
		local trip=fast and .35 or .5
		local down=fast and .4 or 2.1
		local runFrom=at(spot,-d*run*11,0,0)
		local byFrom=at(spot,d*2,0,across*run*12.5)
		local byTo=at(spot,d*.9,0,across*2)
		local slideTo=at(spot,d*2.6,0,0)
		local ahead=math.atan2(-d,0) -- the way he's running
		local toMan=math.atan2(0,across) -- the defender faces him
		if behind then -- on his heels, a step to the far side
			byFrom,byTo,toMan=at(spot,-d*(run*12+2.5),0,across*1.4),at(spot,-d*1.75,0,across*.9),ahead
		elseif how=="slide" then byTo=at(spot,d*1.1,0,across*2.05) end
		-- everyone else: out of the way, still going the way play was going; his two nearest mates come over
		local others,mates={},{}
		for _,a in ipairs(actors) do
			if a~=man and a~=by and a.line~="BENCH" then
				if a.side==d and plays(a) and a.line~="GK" then table.insert(mates,a) end
				table.insert(others,a)
			end
		end
		table.sort(mates,function(x,y) return flat(x.p-spot)<flat(y.p-spot) end)
		local plan={}
		for i,a in ipairs(others) do
			local p=pose(a.p.X,a.p.Z)
			local go=V(a.line=="GK" and 0 or d*2.5,0,0)
			if a==mates[1] then p=at(spot,-d*12,0,-8) go=V(d*4.5,0,1.5)
			elseif a==mates[2] then p=at(spot,-d*17,0,-3) go=V(d*4.5,0,0)
			elseif a.line=="REF" then p=at(spot,-d*10,0,-15) go=V(d*4,0,4)
			elseif a.line~="GK" then
				-- clear of the two of them and of the camera (it looks from the TV side)
				local off=V(p.X-spot.X,0,p.Z-spot.Z)
				if off.Magnitude<11 or (math.abs(off.X+d*3)<8 and off.Z>0 and off.Z<20) then
					p=at(spot,d*(i%2==0 and foul.spot~="penalty" and 13+(i%3)*4 or -20-(i%3)*5),0,-4-(i%4)*5)
				end
			end
			for _,q in ipairs(plan) do -- nobody on top of anybody
				if flat(p-q.p)<3 then p=at(p,-d*3.2,0,-1) end
			end
			table.insert(plan,{a=a,p=onPitch(p,48,30),go=go})
		end
		if foul.spot=="penalty" then -- the keeper has come out a step
			for _,q in ipairs(plan) do if q.a.line=="GK" and q.a.side==-d then q.p=pose(d*(gx-1.5),spot.Z*.2) end end
		end
		local camAt=at(spot,-d*2,.8,0)
		local camPos=at(spot,-d*6,13,13)
		local first,acted=true,false
		local total=run+trip+down
		man.limpLeg=math.random(2)
		man.hurtTill,man.limpTill=os.clock()+total+5,os.clock()+total+7 -- (he feels it for a while)
		local function draw(s,t)
			if first then -- a cut: everyone in his place
				first=false
				t=0
			end
			local hit=s-run
			for _,q in ipairs(plan) do
				local u=math.min(1,s/(run+trip+.4))
				if t==0 then q.a.appeal=nil end
				local mate=q.a==mates[1] or q.a==mates[2]
				move(q.a,q.p+q.go*(1-(1-u)^2),t,false,nil,nil,(mate or q.a.line=="REF") and math.atan2(-(spot.X-q.p.X),-(spot.Z-q.p.Z)) or nil)
				if mate and hit>.25 then q.a.appeal=true end
			end
			-- the man on the ball, then down he goes with one small slide
			local p
			if hit<0 then p=runFrom:Lerp(spot,s/run)
			else
				local u=math.min(1,hit/(trip+.25))
				p=spot:Lerp(slideTo,1-(1-u)^2)
				local f=math.min(1,hit/trip)
				man.fallBack=how=="pull" or nil
				man.fall=math.max(.001,f*f*(3-2*f))
				-- then over on to his back, holding his shin and rocking in agony, and back over to get up (FAST: no time for it)
				local lie=hit-trip-.05
				if not fast and lie>0 then
					local over,left=math.min(1,lie/.45),math.min(1,math.max(0,total-s)/.4)
					local a1,a2=over*over*(3-2*over),left*left*(3-2*left)
					man.rollW=math.min(a1,a2)
					man.roll=(how=="pull" and 0 or 180*a1+180*(1-a2))+34*math.sin(math.max(0,lie-.3)*5.2)*man.rollW
				end
			end
			move(man,p,t,false,nil,nil,ahead)
			-- the defender: across him, his leg in, then he stops and turns to the referee
			local swing
			if how=="trip" then
				if hit>-.16 and hit<.3 then swing=math.sin(math.clamp((hit+.16)/.46,0,1)*math.pi)*.85 end
			elseif not acted and hit>(how=="pull" and -.3 or -.14) then
				acted=true
				local k=MatchDay.TACKLES[how]
				by.act={kind=how,t=k,secs=k.secs*(fast and .6 or 1),s=0,w=0,s1=1}
				by.kickAt=nil
			end
			move(by,byFrom:Lerp(byTo,math.min(1,s/run)),t,false,swing,nil,hit>(how=="slide" and .95 or .45) and math.atan2(d,0) or toMan)
			-- the ball rolls on and slows down
			local b
			if hit<0 then b=at(p,d*(1.5+.35*math.sin(s*14)),0,0)
			else local u=math.min(1,hit/1.3) b=at(spot,d*(1.5+7*(1-(1-u)^2)),0,-across*3.2*(1-(1-u)^2)) end
			pos=pose(math.clamp(b.X,-gx+1.2,gx-1.2),b.Z)
			ball.CFrame=CF(at(pos,0,.7,0))*CFrame.Angles(0,0,-d*(b.X-runFrom.X)*d/.71)
			-- close and above, going with him
			local with=cut.calm and V() or V((p.X-spot.X)*.55,0,0)
			cam.FieldOfView=42
			cam.CFrame=CFrame.lookAt(camPos+with,camAt+with)
			atmosphere(os.clock())
		end
		man.falling=true
		frame(total,function(f,t) draw(f*total,t) end,stop)
		man.falling=nil
		for _,q in ipairs(plan) do q.a.appeal=nil end
		if stop and stop() then man.fall=nil end
		man.roll,man.rollW=nil,nil
		live.fly,live.chase=nil,nil
		live.focus,live.against=nil,nil
		live.side=d
		live.owner,live.chase=nil,man -- play goes on with him: he gets up and goes to the ball (it doesn't slide in under him)
		live.held=wasHeld
	end
	-- OFFSIDE AND DIVES (Mark, 25 Dec: "flag up, whistle, free kick to the other side... only when the men on the pitch really look
	-- offside"; "some players go down with no contact"). Both start with a cut (under the match screen's colours), like scene.foul, and
	-- nobody jumps after that. e = the engine's event; stop() ends it early; given() = the moment it's called, for the words and the whistle.
	-- true = it was shown.
	function cut.named(d,name)
		for _,a in ipairs(actors) do
			if name and a.name==name and a.side==d and plays(a) and a.line~="GK" then return a end
		end
		return nil
	end
	-- p, or the nearest place across the pitch from it that's `gap` clear of every spot in the list
	function cut.freeSpot(p,taken,gap)
		local best=p
		for k=0,24 do
			best=at(p,0,0,(k%2==0 and 1 or -1)*math.ceil(k/2)*gap*.5)
			local hit=false
			for _,q in ipairs(taken) do if flat(best-q)<gap then hit=true break end end
			if not hit then break end
		end
		return best
	end
	function scene.offside(e,fast,stop,given)
		if not view.Parent or world or type(e)~="table" then return false end
		local K=MatchDay.OFFSIDE
		local d=(e.side=="home" or e.side==1) and 1 or -1
		local man=cut.named(d,e.who)
		if not man then return false end
		local kicker=cut.named(d,e.passer)
		if not kicker or kicker==man then kicker=nearestTo(man.p,d,man) end
		local z=-6-GZ*.35 -- over towards the linesman
		local last,near -- their last man: the defender who plays nearest to there
		for _,a in ipairs(actors) do
			if a.side==-d and a.line=="DEF" and (not near or math.abs(a.base.Z-z)<near) then last,near=a,math.abs(a.base.Z-z) end
		end
		last=last or nearestTo(man.p,-d)
		if not kicker or not last then return false end
		local wasHeld=live.held
		live.held,live.on,live.setUntil=true,true,nil
		local pace=fast and K.fast or 1
		local run,fly,flag,back=K.run*pace,K.fly*pace,K.flag*pace,K.back*pace
		local flagAt=run+fly
		local total=flagAt+flag+back
		local line=d*(18+GX)
		local spot=pose(line+d*K.beyond,z) -- where he is as it's played: the free kick's from there too
		local on=pose(spot.X+d*12*fly,z) -- he runs on after it
		local boot=pose(line-d*22,z+13)
		local meet=pose(on.X+d*1.4,z)
		local stand,kickYaw=standFor(boot,wayTo(boot,meet,d))
		local from=pose(stand.X-d*8*run,stand.Z)
		-- the linesman: made the first time, then kept far out of sight for the next one
		local lino=cut.lino
		if lino then table.insert(actors,lino)
		else
			lino=actor("Linesman",C(38,40,46),C(16,17,22),"short blond hair, light skin",pose(0,-33-GZ),pose(0,-33-GZ),0,"REF",REF_KIT)
			lino.flag={part("LineFlag",.16,2.6,.16,C(250,250,246)),part("LineFlag",1.7,.58,.1,C(255,214,40)),part("LineFlag",1.7,.58,.1,C(226,38,38))}
			cut.lino=lino
		end
		local function holdFlag(up) -- 0 = down by his side, 1 = straight up over his head
			local hand=CF(inHand(lino))*CFrame.Angles(0,0,math.rad(115*(1-up)))
			lino.flag[1].CFrame=hand*CF(0,.9,0)
			lino.flag[2].CFrame=hand*CF(.9,1.9,0)
			lino.flag[3].CFrame=hand*CF(.9,1.32,0)
		end
		-- the line across the pitch, level with the last defender, from the moment it's played (like on the TV)
		local mark=part("OffsideLine",.5,.06,2*(32+GZ),C(255,214,40))
		mark.CFrame=CF(line+d*1.1,1.57,0)
		mark.CastShadow=false
		mark.Transparency=1
		-- everybody else: all of theirs up level with the last man or in front of him, all his mates onside. So it's him, and only him
		local taken={from,from:Lerp(stand,.5),stand,spot,pose(line,z-5)}
		for i=0,8 do table.insert(taken,boot:Lerp(meet,i/8)) end
		local plan,second={},nil
		for i,a in ipairs(actors) do
			if a~=man and a~=kicker and a~=lino and a.line~="BENCH" then
				local p
				if a==last then p=pose(line,z-5)
				elseif a.line=="GK" then p=pose(a.side==d and a.base.X or d*(46+GX),a.side==d and 0 or z*.15)
				else
					local behind
					if a.line=="REF" then behind=15
					elseif a.side==-d then behind=a.line=="DEF" and 1.5+i%3 or a.line=="MID" and 17+i%4*2 or 48+i%3*5
					else behind=a.line=="FWD" and 6+i%3*2 or a.line=="MID" and 27+i%4*2 or 62+i%3*4 end
					p=cut.freeSpot(onPitch(pose(line-d*behind,a.line=="REF" and z-9 or a.base.Z),46,29),taken,3.8)
					table.insert(taken,p)
					if a.side==-d and a.line=="DEF" then second=second or a end
				end
				-- where he goes once it's given: his side keep off the free kick, the last man takes it
				local to=p
				if a==last then to=pose(spot.X+d*1.6,z)
				elseif a.side==d and a.line~="GK" and flat(p-spot)<22 then
					to=onPitch(spot+wayTo(spot,p,-d)*22,46,29)
				end
				table.insert(plan,{a=a,p=p,to=to})
			end
		end
		local manTo=pose(spot.X-d*14,z+17)
		local middle=pose(line+d*2,z)
		local corner=pose(line,-33-GZ)
		local first,called=true,false
		local function draw(s,t)
			if first then first=false t=0 end
			local w=math.max(0,s-flagAt) -- since the flag went up
			local go=MV.run*(fast and 1.6 or 1)*w
			for _,q in ipairs(plan) do
				local a=q.a
				if t==0 then a.appeal=nil end
				move(a,toward(q.p,q.to,a==last and go*.5 or go),t,false)
				if t~=0 and (a==last or a==second) then a.appeal=s>run+fly*.45 and s<flagAt+flag*.6 end
				if a==ref then ref.signal=math.clamp((s-flagAt-flag*.6)*5,0,1) end
			end
			-- the man: on the last defender's wrong side before it's played, and on after it
			local p
			if s<run then p=at(spot,-d*1.5*(1-s/run),0,0)
			elseif s<flagAt then p=spot:Lerp(on,(s-run)/fly)
			else
				p=toward(on,manTo,MV.run*(fast and 1.4 or 1)*math.max(0,w-flag*.35))
				if not called then man.mood,man.moodTill="head",os.clock()+flag*.8 end
			end
			move(man,p,t,false,nil,nil,s<run and math.atan2(-(boot.X-p.X),-(boot.Z-p.Z)) or nil)
			-- the pass
			local k=(s-run)/.19
			local kp=from:Lerp(stand,math.min(1,s/run))
			move(kicker,kp,t,false,k>-1 and k<1 and swingAt(k) or nil,nil,kickYaw)
			local b
			if s<run then b=kp+(boot-stand)
			elseif s<flagAt then b=boot:Lerp(meet,(s-run)/fly)
			else b=spot end -- (put back for the free kick while you're looking at the linesman)
			if s>=run and mark.Transparency>=1 then mark.Transparency=.2 sound("kick") end
			pos=pose(b.X,b.Z)
			ball.CFrame=CF(at(pos,0,.7,0))*CFrame.Angles(0,0,-(b.X-boot.X)/.71)
			-- the linesman keeps level with the last man, then up it goes
			lino.signal=math.clamp((s-flagAt+.12)/.25,0,1)
			move(lino,at(corner,-d*4*math.max(0,1-s/run),0,0),t,false,nil,nil,math.pi)
			holdFlag(lino.signal)
			if s>=flagAt and not called then
				called=true
				if given then given() end
			end
			-- from the side, level with the line; then the flag; then the free kick from the touchline
			if s<flagAt then
				cam.FieldOfView=44
				cam.CFrame=CFrame.lookAt(at(middle,cut.calm and 0 or d*(s/flagAt-.5)*3,15.5,34),at(middle,0,0,1))
			elseif s<flagAt+flag then
				cam.FieldOfView=40
				cam.CFrame=CFrame.lookAt(at(corner,-d*5,3.5,17),at(corner,0,4.3,0))
			else
				camera(pos)
				cam.FieldOfView=cut.zoom(pos)
			end
			atmosphere(os.clock())
		end
		frame(total,function(f,t) draw(f*total,t) end,stop)
		for _,q in ipairs(plan) do q.a.appeal=nil end
		if ref then ref.signal=nil end
		lino.signal=nil
		mark:Destroy()
		move(lino,pose(0,-900),0)
		holdFlag(0)
		for i,a in ipairs(actors) do if a==lino then table.remove(actors,i) break end end
		-- the free kick: he plays it straight away, and his side keep the ball for a moment (as at a kick off)
		local t=os.clock()
		live.owner,live.fly,live.chase,live.focus,live.against,live.kickTo=nil,nil,nil,nil,nil,nil
		live.presser,live.winner,live.runs,live.runsAt,live.marks,live.marksAt=nil,nil,{},0,{},0
		pos=pose(spot.X,spot.Z)
		live.eye,live.lean=pos,0
		live.side,live.kickSide,live.kickUntil=-d,-d,t+3
		hasIt(last,t)
		live.holdUntil=t+.15
		camera(pos)
		cam.FieldOfView=cut.zoom(pos)
		live.held=wasHeld
		return true
	end
	-- A DIVE: he runs into the box, throws his arms up and himself down with nobody near him, and rolls about. The referee waves it away
	-- (e.kind "dive"), or runs over for the yellow card that comes next (e.kind "card"; scene.booking). e.near = the defender nearest him.
	function scene.dive(e,fast,stop,given)
		if not view.Parent or world or type(e)~="table" then return false end
		local K=MatchDay.DIVE
		local d=(e.side=="home" or e.side==1) and 1 or -1
		local man=cut.named(d,e.who)
		local by=man and (cut.named(-d,e.near) or nearestTo(man.p,-d))
		if not by then return false end
		local wasHeld=live.held
		live.held,live.on,live.setUntil=true,true,nil
		local pace=fast and K.fast or 1
		local run,drop,roll,wave=K.run*pace,K.drop*pace,K.roll*pace,K.wave*pace
		local total=run+drop+roll+wave
		local spot=pose(d*(24+GX),math.clamp(man.p.Z,-14,14))
		local from,slideTo=pose(spot.X-d*11*run,spot.Z),pose(spot.X+d*3.2,spot.Z)
		local byTo=pose(spot.X+d*1.5,spot.Z-K.apart) -- on the far side of him, so you can see the grass between them
		local byFrom=pose(byTo.X-d*9*run,byTo.Z-1)
		local taken={byFrom,byFrom:Lerp(byTo,.5),byTo}
		for i=0,4 do table.insert(taken,from:Lerp(slideTo,i/4)) end
		local plan={}
		for i,a in ipairs(actors) do
			if a~=man and a~=by and a.line~="BENCH" then
				local p=pose(a.p.X,a.p.Z)
				local to
				if a.line=="GK" then p=pose(a.base.X,0)
				elseif a.line=="REF" then p,to=at(spot,-d*13,0,-11),at(spot,-d*5,0,-6)
				else
					local x,z=p.X-spot.X,p.Z-spot.Z
					if math.sqrt(x*x+z*z)<15 or math.abs(x+d*4)<13 and z>-12 and z<26 then p=at(spot,-d*(18+i%4*5),0,-10-i%5*4) end
					p=cut.freeSpot(onPitch(p,46,29),taken,3.8)
				end
				table.insert(taken,p)
				table.insert(plan,{a=a,p=p,to=to or p})
			end
		end
		local ahead=math.atan2(-d,0)
		man.limpLeg=math.random(2)
		man.hurtTill=os.clock()+run+drop+roll -- (he's putting it on: no limp after it)
		local first,called=true,false
		local function draw(s,t)
			if first then first=false t=0 end
			local hit=s-run
			for _,q in ipairs(plan) do
				if t==0 then q.a.appeal=nil end
				local isRef=q.a==ref
				local p=toward(q.p,q.to,MV.jog*(fast and 1.6 or 1)*math.max(0,hit))
				move(q.a,p,t,false,nil,nil,isRef and math.atan2(-(spot.X-p.X),-(spot.Z-p.Z)) or nil)
				if isRef then -- "no, no": his arm goes from side to side
					local w=math.clamp(math.min((s-total+wave)*5,(total-s)*5),0,1)
					ref.signal=e.kind~="card" and w>0 and w*(.52+.24*math.sin((s-total+wave)*9)) or nil
				end
			end
			local p
			if hit<0 then p=from:Lerp(spot,s/run)
			else
				local u=math.min(1,hit/drop)
				local over=1-(1-math.min(1,hit/(drop+.2)))^2
				p=spot:Lerp(slideTo,over)+V(0,math.sin(u*math.pi)*.8,0)
				if hit<drop*.5 then man.mood,man.moodTill="cheer",os.clock()+.12 end -- arms up as he goes
				if s<=total-.6*pace then man.fall=math.max(.001,u*u*(3-2*u)) else man.falling=nil end -- (move gets him up)
				local lie=hit-drop
				if lie>0 then -- over on to his back, holding his shin, and back again
					local a1,a2=math.min(1,lie/(.4*pace)),math.clamp((total-.7*pace-s)/(.4*pace),0,1)
					a1,a2=a1*a1*(3-2*a1),a2*a2*(3-2*a2)
					man.rollW=math.min(a1,a2)
					man.roll=180*a1+180*(1-a2)+30*math.sin(lie*5)*man.rollW
				end
			end
			move(man,p,t,false,nil,nil,ahead)
			-- the defender: never near him. He pulls up and tells the referee so
			move(by,byFrom:Lerp(byTo,math.min(1,s/(run+.2))),t,false,nil,nil,hit>.2 and math.atan2(-(spot.X-byTo.X),-(spot.Z-byTo.Z)) or nil)
			if t~=0 then by.appeal=hit>drop and s<total-.3*pace end
			local b
			if hit<0 then b=at(p,d*(1.5+.35*math.sin(s*14)),0,0)
			else local u=math.min(1,hit/1.3) b=at(spot,d*(1.5+7*(1-(1-u)^2)),0,-3.5*(1-(1-u)^2)) end
			pos=pose(b.X,b.Z)
			ball.CFrame=CF(at(pos,0,.7,0))*CFrame.Angles(0,0,-(b.X-from.X)/.71)
			if not called and hit>drop+.3*pace then
				called=true
				if given then given() end
			end
			local with=cut.calm and V() or V((p.X-spot.X)*.5,0,0)
			cam.FieldOfView=42
			cam.CFrame=CFrame.lookAt(at(spot,-d*5,13,16)+with,at(spot,-d*.5,.8,-2)+with)
			atmosphere(os.clock())
		end
		man.falling=true
		frame(total,function(f,t) draw(f*total,t) end,stop)
		man.falling=nil
		if stop and stop() then man.fall=nil end
		man.roll,man.rollW=nil,nil
		by.appeal=nil
		if ref then ref.signal=nil end
		-- play on (or their free kick, after the card): the defender goes and gets it
		live.owner,live.fly,live.focus,live.against,live.chase=nil,nil,nil,nil,by
		cut.foulAt=e.kind=="card" and {spot=spot,d=-d,man=man,at=os.clock()} or nil
		live.side,live.kickSide,live.kickUntil=-d,-d,os.clock()+(e.kind=="card" and 6 or 3)
		live.held=wasHeld
		return true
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
		-- nobody's head between the camera and him (it's a cut: they step aside; never on the real pitch)
		if not world then
			local line=V(at.X-camPos.X,0,at.Z-camPos.Z)
			local len=line.Magnitude
			local way=len>.1 and line/len or V(0,0,-1)
			local side=V(-way.Z,0,way.X)
			for _,a in ipairs(actors) do
				if a~=ref and a.line~="BENCH" and not a.fall and a.p then
					local rel=V(a.p.X-camPos.X,0,a.p.Z-camPos.Z)
					local on,off=rel:Dot(way),rel:Dot(side)
					local clear=on>len-2 and 3 or 2.2+math.max(0,on)*.42 -- (wider the further it sees)
					if on>-3 and on<len+1 and math.abs(off)<clear+1.5 then
						local yaw=a.yaw
						move(a,a.p+side*((off>=0 and 1 or -1)*(clear+1.5)-off),0,false,nil,nil,yaw)
					end
				end
			end
		end
		local up=fast and .15 or .25
		frame(total,function(f)
			local s2=f*total
			ref.signal=s2>total-up and math.max(0,(total-s2)/up) or math.min(1,s2/up)
			move(ref,at,0,false,nil,nil,face)
			cam.CFrame=CFrame.lookAt(camPos,look)
		end)
		ref.signal=nil
		move(ref,at,0)
		live.held=wasHeld
	end
	function scene.sub(side,off,on,look)
		local d=(side=="home" or side==1) and 1 or -1
		for _,a in ipairs(actors) do
			if a.side==d and a.name==off and a.line~="BENCH" then
				a.name=on
				a.hurt,a.hurtTill,a.limpTill,a.tired,a.freshAt=nil,nil,nil,0,true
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
	-- a red card shown while this view was off (2D LITE), or before it was built (result.reds3D: { side, name }): he's just gone
	function scene.sendOff(side,name)
		for _,a in ipairs(actors) do
			if a.side==(side=="home" and 1 or -1) and a.name==name and a.line~="BENCH" and a.line~="REF" then
				showActor(a,false)
				if a.shadow then a.shadow.part.Transparency=1 end
				a.line="BENCH"
				a.sentOff=true
				cut.mend(a)
				if live.owner==a then live.owner=nil end
				return true
			end
		end
		return false
	end
	-- subs made before this view was built (StickerBook keeps them in result.subs3D: { side, off, on, look })
	for _,s in ipairs(type(result.subs3D)=="table" and result.subs3D or {}) do
		pcall(scene.sub,s[1],s[2],s[3],s[4])
	end
	-- everyone in his place from the start (a view opened part way through a match has no walk out, and the benches
	-- were left standing on the centre spot)
	for _,a in ipairs(actors) do if not a.cf then move(a,a.p,0) end end
	for _,h in ipairs(type(result.hurt3D)=="table" and result.hurt3D or {}) do pcall(scene.injured,h[1],h[2]) end
	for _,r in ipairs(type(result.reds3D)=="table" and result.reds3D or {}) do pcall(scene.sendOff,r[1],r[2]) end
	-- where the ball is on the pitch (pitch space; LivePitch's stand camera follows it)
	function scene.ball() return pos end
	-- the next scene.minute puts both sides back on their kick off spots (the match screen covers that jump)
	function scene.restarting() return live.restart~=nil and busy==0 and not world end
	-- for the offline tests and films (tests/matchmovement.lua): the men and who has the ball
	scene._actors,scene._live,scene._move,scene._tackles=actors,live,move,MatchDay.TACKLES
	function scene.finish(score,won) -- won: 1 or -1 when the goals don't say who won (a cup tie on penalties)
		live.on,live.over=false,true -- full time: everyone stops where they are
		if tag then tag.Visible=false end
		banner.Text="FULL TIME   "..score
		sound("whistle")
		local winner=won or result.homeGoals==result.awayGoals and 0 or result.homeGoals>result.awayGoals and 1 or -1
		for _,a in ipairs(actors) do move(a,a.p,0,winner~=0 and a.side==winner and not a.hold) end
		atmosphere(os.clock(),winner~=0 and winner or nil)
		camera(pose(0,0))
	end
	return scene
end
return MatchDay
