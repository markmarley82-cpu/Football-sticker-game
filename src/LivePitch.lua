-- LivePitch: LIVE MATCH ON YOUR REAL PITCH, the client half (branch live-pitch, JOBS.md job 4d).
-- ModuleScript named exactly `LivePitch`, in ReplicatedStorage. StickerBook starts it (LivePitch.start).
-- Missing = no live pitch; everything else runs. The server half is src/LivePitchServer.lua.
--
-- When someone near you plays a normal match, the server sends you the teams once and then the minute his
-- match screen is showing plus the new events (goals, saves, misses, subs, half time), a few times a second.
-- Your own device plays it out on the real pitch at his ground with MatchDay's own 3D play (MatchDay.start
-- with layout.world: the same smoothing, card men and shots as the match screen), in step with his screen.
-- Also on your device: "LIVE: <club> v <club> 1-0 34'" over the entrance and on his Big Screen, the crowd
-- (MatchSounds: the crowd bed, chants, cheers, whistles, kicks, as 3D Sounds at the ground) and confetti for
-- a goal. The player himself keeps his match screen, and gets WATCH ON PITCH: the camera goes up in the stand
-- and follows the ball, BACK TO MATCH (or his next shot / save / choice, or full time) brings the screen back.
-- Phones: plain men without kit prints or bench, the men moved at most PHONE_HZ times a second, one pitch.
-- Looks only: nothing here changes a match.
local LivePitch = {}

LivePitch.MAX_PITCHES = 2 -- computers: at most this many matches built at once (nearest first)
LivePitch.MAX_PITCHES_PHONE = 1 -- phones
LivePitch.PHONE_HZ = 20 -- phones: the men are moved at most this many times a second
LivePitch.CATCH_UP = 3 -- this many minutes behind his screen: shots are played quickly
LivePitch.SKIP_SHOTS = 8 -- this many behind (just walked in, or SKIP): no shots, straight to the minute
LivePitch.LINGER = 20 -- seconds the men stay out at full time
LivePitch.VOLUME = 0.8 -- the live pitch's sounds (x MatchSounds' own volumes)
LivePitch.SOUND_NEAR, LivePitch.SOUND_FAR = 30, 230 -- studs: full volume inside NEAR, silent past FAR
LivePitch.REPORT_GAP = 0.15 -- seconds between minute reports from your own match screen
LivePitch.SIGN_SPOT = Vector3.new(0, 23.5, 62) -- over the entrance gate, clear of the badge on its arch (pitch space; the gate is at Z 62)
-- the stand camera (WATCH ON PITCH): the same TV spot as the 3D match view, following the ball
LivePitch.CAMERA = { height = 22, back = 40, follow = 2.4 }
-- STAND (a ticket holder's other view): a seat in the main stand, over the front row's heads, turning to watch the ball
LivePitch.SEAT = { x = 0, height = 9.6, back = -40.8, follow = 3 }

------------------------------------------------------------
-- Plain helpers (no Roblox needed; tests/livepitch.lua checks them)
------------------------------------------------------------
-- where the pitch is: the plot centre, turned round for the south row (as StadiumBuilder's info.turn)
function LivePitch.worldFrame(origin, turned)
	local cf = CFrame.new(origin)
	if turned then cf = cf * CFrame.Angles(0, math.pi, 0) end
	return cf
end
-- the score after this minute (goals up to and including it)
function LivePitch.score(events, minute)
	local h, a = 0, 0
	for _, e in ipairs(events or {}) do
		if e.kind == "goal" and e.minute <= minute then
			if e.side == "home" then h += 1 elseif e.side == "away" then a += 1 end
		end
	end
	return h, a
end
-- the events of one minute, in order
function LivePitch.eventsAt(events, minute)
	local out = {}
	for _, e in ipairs(events or {}) do
		if e.minute == minute then table.insert(out, e) end
	end
	return out
end
-- "LIVE: A v B 1-0 34'" (HALF TIME at 45 once its whistle has gone; FULL TIME with the final score)
function LivePitch.signText(info, events, minute, ended, final, last) -- last: 120 for a cup tie with extra time
	last = last or 90
	local h, a = LivePitch.score(events, minute)
	if ended and minute >= last and final then h, a = final[1] or h, final[2] or a end
	local names = string.format("%s v %s %d-%d", string.upper(tostring(info.home or "")), string.upper(tostring(info.away or "")), h, a)
	if ended and minute >= last then return "FULL TIME: " .. names .. (final and final[3] and " (" .. final[3] .. " on penalties)" or "") end
	if minute == 45 then
		for _, e in ipairs(events or {}) do
			if e.kind == "halftime" then return "HALF TIME: " .. names end
		end
	end
	return string.format("LIVE: %s %d'", names, math.max(minute, 0))
end
-- what MatchDay.start needs, from the server's start packet
function LivePitch.result(info)
	local plain = { shirt = { 200, 200, 200 }, trim = { 40, 40, 40 }, shorts = { 40, 40, 40 }, pattern = "plain" }
	return { home = info.home or "HOME", away = info.away or "AWAY", weather = info.weather or "SUN",
		homeKit = info.homeKit or plain, awayKit = info.awayKit or plain,
		homeKeeperKit = info.homeKeeperKit, awayKeeperKit = info.awayKeeperKit,
		homeCrest = info.homeCrest, awayCrest = info.awayCrest, topScorers = info.topScorers,
		homeXI = info.homeXI or {}, awayXI = info.awayXI or {}, homeGoals = 0, awayGoals = 0 }
end
-- which matches get built: your own while you WATCH ON PITCH first, then the nearest, up to max
function LivePitch.pick(games, from, max, watchingId)
	local list = {}
	for id, g in pairs(games) do
		if not g.own or id == watchingId then
			table.insert(list, { id = id, d = id == watchingId and -1 or (g.origin - from).Magnitude })
		end
	end
	table.sort(list, function(x, y) return x.d < y.d end)
	local out = {}
	for i = 1, math.min(max, #list) do out[list[i].id] = true end
	return out
end

-- a ticket holder's view: where the camera is and what it looks at (pitch space), for the ball's place
function LivePitch.seatView(view, ball)
	if view == "STAND" then
		local S = LivePitch.SEAT
		return Vector3.new(S.x, S.height, S.back), Vector3.new(ball.X * 0.85, 1, ball.Z * 0.5), S.follow
	end
	local C = LivePitch.CAMERA
	return Vector3.new(ball.X * 0.72, C.height, C.back), Vector3.new(ball.X * 0.8, 0, ball.Z * 0.4), C.follow
end
-- the clock on a ticket holder's score box
function LivePitch.seatClock(minute, ended, hold, last) -- last: 120 for a cup tie with extra time
	if ended and minute >= (last or 90) then return "FT" end
	if hold == "half" then return "HALF TIME" end
	return math.max(minute, 0) .. "'" .. (hold == "choice" and "  CHOOSING..." or "")
end

------------------------------------------------------------
-- The client: opts = { playerGui, phone() -> bool, setWindowOpen(open), matchShowing() -> bool,
--   openGui (ScreenGui of the MANAGER button); for TICKETS: windowOpen() -> bool, canSit() -> bool (nothing else is on
--   his screen), seat(what) = tell the server "seatLeave" or "ticketBack" }. Returns { minute(n), watch(on) } or nil (no remote).
------------------------------------------------------------
function LivePitch.start(opts)
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local Debris = game:GetService("Debris")
	local me = Players.LocalPlayer
	local remotes = RS:WaitForChild("StickerRemotes", 15)
	local remote = remotes and remotes:WaitForChild("LivePitch", 15)
	if not remote then return nil end
	local okMD, MatchDay = pcall(function() return require(RS:WaitForChild("MatchDay", 10)) end)
	if not okMD or type(MatchDay) ~= "table" then return nil end
	local okS, Sounds = pcall(function()
		local m = RS:FindFirstChild("MatchSounds") or RS:WaitForChild("MatchSounds", 3)
		return m and require(m)
	end)
	if not okS or type(Sounds) ~= "table" or not Sounds.cues then Sounds = nil end
	local playerGui = opts.playerGui
	local function phone() return opts.phone and opts.phone() == true end
	local holder = Instance.new("Folder")
	holder.Name = "LivePitches" -- this device's own men, signs and speakers (nobody else sees them)
	holder.Parent = workspace

	local games = {} -- id (UserId) -> { info, events, minute, ended, final, stopAt, origin, W, own, build, sign }
	local watching = nil -- your own match's id while WATCH ON PITCH is on
	local handle = {}

	local function groundOf(id)
		local grounds = workspace:FindFirstChild("Grounds")
		return grounds and grounds:FindFirstChild("Ground_" .. id)
	end
	local function colour(t, fallback)
		return type(t) == "table" and Color3.fromRGB(t[1] or 0, t[2] or 0, t[3] or 0) or fallback
	end

	-- SOUNDS: MatchSounds' cues, played as 3D Sounds in a speaker over the pitch
	local function cue(b, moment, info)
		if not Sounds or not b.speaker then return end
		for _, c in ipairs(Sounds.cues(moment, info or {})) do
			local id = Sounds.SOUNDS[c[1]]
			if id and id ~= "" then
				task.delay(c[3] or 0, function()
					if not b.alive then return end
					local s = Instance.new("Sound")
					s.SoundId = id
					s.Volume = (Sounds.VOLUMES[c[1]] or 0.5) * (c[2] or 1) * (Sounds.VOLUME or 1) * LivePitch.VOLUME
					s.RollOffMode = Enum.RollOffMode.InverseTapered
					s.RollOffMinDistance, s.RollOffMaxDistance = LivePitch.SOUND_NEAR, LivePitch.SOUND_FAR
					s.Parent = b.speaker
					s:Play()
					Debris:AddItem(s, 25)
				end)
			end
		end
	end

	-- SIGNS: over the entrance, and over his Big Screen (if he has one)
	local function makeSign(g)
		local sign = {}
		local anchor = Instance.new("Part")
		anchor.Name = "LiveSignAnchor"
		anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(1, 1, 1)
		anchor.CFrame = g.W * CFrame.new(LivePitch.SIGN_SPOT)
		anchor.Parent = holder
		local bb = Instance.new("BillboardGui")
		bb.Name = "LiveSign_" .. g.id
		bb.Adornee = anchor
		bb.Size = UDim2.new(30, 0, 3.4, 0) -- studs: readable from the street
		bb.MaxDistance = 260
		bb.LightInfluence = 0
		bb.Parent = playerGui
		local bg = Instance.new("TextLabel")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(11, 25, 48)
		bg.BackgroundTransparency = 0.15
		bg.TextColor3 = Color3.fromRGB(255, 230, 121)
		bg.Font = Enum.Font.GothamBlack
		bg.TextScaled = true
		bg.Parent = bb
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.2, 0)
		c.Parent = bg
		local dot = Instance.new("Frame") -- the red LIVE dot (steady: no flashing)
		dot.Size = UDim2.fromScale(0.035, 0.35)
		dot.SizeConstraint = Enum.SizeConstraint.RelativeYY
		dot.Position = UDim2.fromScale(0.02, 0.325)
		dot.BackgroundColor3 = Color3.fromRGB(230, 50, 50)
		dot.Parent = bg
		local dc = Instance.new("UICorner")
		dc.CornerRadius = UDim.new(1, 0)
		dc.Parent = dot
		sign.anchor, sign.board, sign.text, sign.dot = anchor, bb, bg, dot
		-- the Big Screen: our own SurfaceGui on top of the server's (same face, nearer)
		local model = groundOf(g.ground or g.id)
		local screen = model and model:FindFirstChild("BigScreen")
		local theirs = screen and screen:FindFirstChildWhichIsA("SurfaceGui")
		do -- (made whether or not the screen is here yet: a phone only has the parts near you. hangScreen puts it up)
			local sg = Instance.new("SurfaceGui")
			sg.Name = "LiveScreen_" .. g.id
			sg.Adornee = screen
			sg.Face = theirs and theirs.Face or Enum.NormalId.Front
			sg.ZOffset = 2
			sg.LightInfluence = 0
			sg.MaxDistance = 300
			sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			sg.CanvasSize = Vector2.new(880, 480)
			sg.Parent = playerGui
			local back = Instance.new("Frame")
			back.Size = UDim2.fromScale(1, 1)
			back.BackgroundColor3 = Color3.fromRGB(8, 14, 30)
			back.Parent = sg
			local function label(y, h, size, col)
				local t = Instance.new("TextLabel")
				t.BackgroundTransparency = 1
				t.Position = UDim2.fromOffset(20, y)
				t.Size = UDim2.fromOffset(840, h)
				t.Font = Enum.Font.GothamBlack
				t.TextSize = size
				t.TextColor3 = col
				t.TextScaled = size == 0
				t.Parent = back
				return t
			end
			sign.live = label(14, 60, 46, Color3.fromRGB(230, 60, 60))
			sign.names = label(90, 110, 0, Color3.fromRGB(255, 255, 255))
			sign.score = label(210, 170, 150, Color3.fromRGB(255, 230, 121))
			sign.clock = label(390, 70, 56, Color3.fromRGB(255, 255, 255))
			sign.names.Text = string.upper(tostring(g.info.home or "")) .. "  v  " .. string.upper(tostring(g.info.away or ""))
			sign.screen = sg
		end
		g.sign = sign
	end
	-- the ground's Big Screen can come late on a phone, or go and come back as new parts (as the League TV did, 30 Dec)
	local function hangScreen(g)
		local sg = g.sign and g.sign.screen
		if not sg then return end
		local model = groundOf(g.ground or g.id)
		local screen = model and model:FindFirstChild("BigScreen")
		if not screen or sg.Adornee == screen then return end
		local theirs = screen:FindFirstChildWhichIsA("SurfaceGui")
		if theirs then sg.Face = theirs.Face end
		sg.Adornee = screen
	end
	local function drawSign(g, minute)
		local s = g.sign
		if not s then return end
		hangScreen(g)
		minute = minute or g.minute
		if s.goalUntil and os.clock() < s.goalUntil then return end -- "GOAL!" stays up a moment
		local words = LivePitch.signText(g.info, g.events, minute, g.ended, g.final, g.last)
		s.text.Text = "   " .. words
		s.dot.Visible = not (g.ended and minute >= (g.last or 90))
		if s.screen then
			local h, a = LivePitch.score(g.events, minute)
			if g.ended and minute >= (g.last or 90) and g.final then h, a = g.final[1] or h, g.final[2] or a end
			s.live.Text = (g.ended and minute >= (g.last or 90)) and "FULL TIME" or words:sub(1, 9) == "HALF TIME" and "HALF TIME" or "● LIVE"
			s.score.Text = h .. " - " .. a
			s.clock.Text = (g.ended and minute >= (g.last or 90)) and "" or (math.max(minute, 0) .. "'")
		end
	end
	local function dropSign(g)
		local s = g.sign
		if not s then return end
		for _, x in ipairs({ s.anchor, s.board, s.screen }) do
			if x then x:Destroy() end
		end
		g.sign = nil
	end

	-- a goal: GOAL! on the signs, confetti in the scorer's colours at that end, the crowd
	local function goal(g, b, e, fast)
		cue(b, "goal", { mine = e.side == "home", fast = fast })
		local s = g.sign
		if s then
			s.text.Text = "   GOAL!  " .. string.upper(tostring(e.who or e.shooter or ""))
			if s.live then s.live.Text = "GOAL!" end
			s.goalUntil = os.clock() + (fast and 1.5 or 4)
			task.delay(fast and 1.6 or 4.1, function() if g.sign == s then s.goalUntil = nil drawSign(g, b.shown) end end)
		end
		if fast or not b.folder then return end
		local d = e.side == "home" and 1 or -1
		local kit = e.side == "home" and g.info.homeKit or g.info.awayKit
		local p = Instance.new("Part")
		p.Name = "GoalConfetti"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.new(14, 1, 20)
		p.CFrame = g.W * CFrame.new(d * 48, 14, 0)
		p.Parent = b.folder
		local em = Instance.new("ParticleEmitter")
		em.Enabled = false
		em.Color = ColorSequence.new(colour(kit and kit.shirt, Color3.new(1, 1, 1)), colour(kit and kit.trim, Color3.fromRGB(255, 230, 121)))
		em.Size = NumberSequence.new(0.5)
		em.Lifetime = NumberRange.new(2.5, 4)
		em.Speed = NumberRange.new(6, 14)
		em.SpreadAngle = Vector2.new(60, 60)
		em.Acceleration = Vector3.new(0, -9, 0)
		em.Rotation = NumberRange.new(0, 360)
		em.RotSpeed = NumberRange.new(-200, 200)
		em.Parent = p
		em:Emit(phone() and 40 or 90)
		Debris:AddItem(p, 5)
	end

	-- BUILDING: the men on his pitch (MatchDay.start in world mode), the speaker and the driver
	local function teardown(g)
		local b = g.build
		if not b then return end
		g.build = nil
		b.alive = false
		if b.folder then b.folder:Destroy() end
	end
	local function drive(g, b)
		local scene = b.scene
		local start = g.ended and (g.last or 90) or g.minute
		if start <= 0 and not g.ended then
			cue(b, "kickoff")
			pcall(scene.enter)
		elseif scene.settle then
			pcall(scene.settle)
		end
		for _, e in ipairs(g.events) do
			if e.kind == "sub" and e.minute <= start then pcall(scene.sub, e.side, e.off, e.on) end
			if e.kind == "card" and e.minute <= start and scene.sendOff then pcall(scene.sendOff, e.side, e.who) end
		end
		b.shown = math.max(start, 0)
		drawSign(g, b.shown)
		pcall(scene.minute, math.max(b.shown, 1), nil, 0)
		while b.alive do
			local target = g.ended and (g.last or 90) or g.minute
			if b.shown < target then
				b.shown += 1
				local behind = target - b.shown
				local fast = behind >= LivePitch.CATCH_UP
				local side
				for _, e in ipairs(LivePitch.eventsAt(g.events, b.shown)) do
					if not b.alive then return end
					if e.kind == "goal" or e.kind == "save" or e.kind == "miss" then
						side = e.side
						if behind < LivePitch.SKIP_SHOTS and e.shooter then pcall(scene.shot, e, fast, false) end
						if e.kind == "goal" then
							goal(g, b, e, fast)
							local move = g.his and g.his[e.who or ""] or g.celeb -- (his own, if he's earned one)
							if e.side == "home" and move and not fast and scene.celebrate then
								pcall(scene.celebrate, e, move, false, 2.2)
							end
						else
							cue(b, e.kind, { post = e.post, fast = fast })
						end
					elseif e.kind == "sub" then
						pcall(scene.sub, e.side, e.off, e.on)
					elseif e.kind == "card" then -- (only reds are sent: he's off)
						if scene.sendOff then pcall(scene.sendOff, e.side, e.who) end
					elseif e.kind == "halftime" or e.kind == "extratime" or e.kind == "extrahalf" or e.kind == "pens" then
						cue(b, "halftime")
					end
				end
				if Sounds and Sounds.CHANT_MINUTES and Sounds.CHANT_MINUTES[b.shown] and not fast then cue(b, "chant") end
				if b.shown == 46 or b.shown == 91 or b.shown == 106 then cue(b, "kickoff") end
				drawSign(g, b.shown)
				if not b.alive then return end
				pcall(scene.minute, b.shown, side, fast and 0.03 or 0.1)
			elseif g.ended then
				-- full time: everyone stops, the whistle and the applause, then they go
				local h, a = LivePitch.score(g.events, g.last or 90)
				if g.final then h, a = g.final[1] or h, g.final[2] or a end
				b.result.homeGoals, b.result.awayGoals = h, a
				pcall(scene.finish, h .. " - " .. a)
				cue(b, "fulltime")
				cue(b, "applause", { at = 1.2 })
				if b.crowd then
					local crowd, loud = b.crowd, b.crowd.Volume
					task.spawn(function()
						for i = 9, 0, -1 do -- fades over 2.5 s
							task.wait(0.25)
							crowd.Volume = loud * i / 10
						end
					end)
				end
				drawSign(g, g.last or 90)
				task.wait(LivePitch.LINGER)
				g.done = true -- not built again (the server stops it a minute after full time)
				if g.build == b then teardown(g) end
				return
			else
				task.wait(0.1)
			end
		end
	end
	local function build(g)
		if g.build or g.done or (g.failedAt and os.clock() - g.failedAt < 30) then return end
		local folder = Instance.new("Folder") -- not in the workspace until everyone is in place
		folder.Name = "LivePitch_" .. g.id
		local b = { alive = true, folder = folder, result = LivePitch.result(g.info), shown = 0 }
		local small = phone()
		local okStart, scene = pcall(MatchDay.start, folder, b.result, {
			play = function(name)
				if name == "kick" or name == "net" or name == "post" then cue(b, name) end
			end,
		}, { world = g.W, phone = small, simple = small, hz = small and LivePitch.PHONE_HZ or nil })
		if not okStart or type(scene) ~= "table" then
			warn("[LivePitch] " .. tostring(scene))
			folder:Destroy()
			g.failedAt = os.clock()
			return
		end
		b.scene = scene
		local speaker = Instance.new("Part")
		speaker.Name = "LivePitchSpeaker"
		speaker.Anchored, speaker.CanCollide, speaker.CanQuery, speaker.CanTouch, speaker.Transparency = true, false, false, false, 1
		speaker.Size = Vector3.new(1, 1, 1)
		speaker.CFrame = g.W * CFrame.new(0, 10, 0)
		speaker.Parent = folder
		b.speaker = speaker
		if Sounds and Sounds.SOUNDS.crowd_loop and Sounds.SOUNDS.crowd_loop ~= "" and not g.ended then
			local crowd = Instance.new("Sound")
			crowd.Name = "Crowd"
			crowd.SoundId = Sounds.SOUNDS.crowd_loop
			crowd.Looped = true
			crowd.Volume = (Sounds.VOLUMES.crowd_loop or 0.5) * ((Sounds.CROWD and Sounds.CROWD["3D"]) or 1) * (Sounds.VOLUME or 1) * LivePitch.VOLUME
			crowd.RollOffMode = Enum.RollOffMode.InverseTapered
			crowd.RollOffMinDistance, crowd.RollOffMaxDistance = LivePitch.SOUND_NEAR, LivePitch.SOUND_FAR
			crowd.Parent = speaker
			crowd:Play()
			b.crowd = crowd
		end
		g.build = b
		task.spawn(function()
			local ok, err = pcall(drive, g, b)
			if not ok then warn("[LivePitch] " .. tostring(err)) end
		end)
		task.spawn(function() -- two frames for the men to reach their spots, then show them
			RunService.RenderStepped:Wait()
			RunService.RenderStepped:Wait()
			if b.alive then folder.Parent = holder end
		end)
	end
	local function refresh()
		local cam = workspace.CurrentCamera
		local from = cam and cam.CFrame.Position or Vector3.zero
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and not watching and not handle.seat then from = root.Position end
		local want = LivePitch.pick(games, from, phone() and LivePitch.MAX_PITCHES_PHONE or LivePitch.MAX_PITCHES, watching or handle.seat and handle.seat.id or nil)
		for id, g in pairs(games) do
			if want[id] then build(g) else teardown(g) end
		end
	end

	-- WATCH ON PITCH (your own match): the window hides, the camera goes up in the stand
	local controls = Instance.new("ScreenGui")
	controls.Name = "LivePitchControls"
	controls.ResetOnSpawn = false
	controls.DisplayOrder = 5
	controls.IgnoreGuiInset = true -- the buttons sit up in the top bar, clear of the match screen's scoreboard
	controls.Parent = playerGui
	local function button(name, words, colour3)
		local b = Instance.new("TextButton")
		b.Name = name
		-- top RIGHT (match-view job, Mark 19 Dec: "the score is hidden"): in the middle it sat right on the
		-- match screen's score, worst on a phone
		b.AnchorPoint = Vector2.new(1, 0)
		b.Position = UDim2.new(1, -10, 0, 6)
		b.BackgroundColor3 = colour3
		b.TextColor3 = Color3.fromRGB(11, 25, 48)
		b.Font = Enum.Font.GothamBlack
		b.Text = words
		b.Visible = false
		b.Parent = controls
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = b
		return b
	end
	local watchB = button("WatchOnPitch", "WATCH ON PITCH", Color3.fromRGB(255, 230, 121))
	local backB = button("BackToMatch", "BACK TO MATCH", Color3.fromRGB(255, 230, 121))
	-- the score while you watch from the stand (the match screen is hidden then): top middle
	local bug = Instance.new("TextLabel")
	bug.Name = "ScoreBug"
	bug.AnchorPoint = Vector2.new(0.5, 0)
	bug.Position = UDim2.new(0.5, 0, 0, 6)
	bug.AutomaticSize = Enum.AutomaticSize.X
	bug.BackgroundColor3 = Color3.fromRGB(11, 25, 48)
	bug.BackgroundTransparency = 0.1
	bug.TextColor3 = Color3.new(1, 1, 1)
	bug.Font = Enum.Font.GothamBlack
	bug.Visible = false
	bug.Parent = controls
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = bug
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
		pad.Parent = bug
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(255, 230, 121)
		st.Thickness = 2
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = bug
	end
	local camConn
	-- the match screen's own WATCH ON PITCH button asks this (the same rule as the old top-right button)
	function handle.canWatch()
		return handle.ready == true
	end
	function handle.watch(on)
		local g = games[me.UserId]
		if on and (watching or handle.seat or not g or g.ended) then return end
		if not on and not watching then return end
		local cam = workspace.CurrentCamera
		if on then
			watching = me.UserId
			opts.setWindowOpen(false)
			if opts.openGui then opts.openGui.Enabled = false end
			refresh()
			cam.CameraType = Enum.CameraType.Scriptable
			local C = LivePitch.CAMERA
			local okMD, MD = pcall(function() return require(RS:FindFirstChild("MatchDay")) end)
			local clock = okMD and type(MD) == "table" and MD.clock or os.clock -- the steady clock the men are drawn by
			local camAt = clock()
			camConn = RunService.RenderStepped:Connect(function()
				local dt = clock() - camAt
				camAt += dt
				local own = games[me.UserId]
				local b = own and own.build
				local bp = b and b.scene and b.scene.ball and b.scene.ball() or Vector3.zero
				local want = (own and own.W or CFrame.new()) * CFrame.lookAt(Vector3.new(bp.X * 0.72, C.height, C.back), Vector3.new(bp.X * 0.8, 0, bp.Z * 0.4))
				cam.CFrame = cam.CFrame:Lerp(want, 1 - math.exp(-C.follow * math.min(dt, 0.1)))
			end)
			local own = games[me.UserId]
			if own then
				local bp = Vector3.zero
				cam.CFrame = own.W * CFrame.lookAt(Vector3.new(0, LivePitch.CAMERA.height, LivePitch.CAMERA.back), bp)
			end
		else
			watching = nil
			if camConn then camConn:Disconnect() camConn = nil end
			cam.CameraType = Enum.CameraType.Custom
			opts.setWindowOpen(true)
			refresh()
		end
	end
	-- TICKETS: watching a match between two other players from its ground (Mark: "a TV view or a view from the stand").
	-- handle.seat = { id, view = "TV" / "STAND", cut = go straight to the new view }
	local leaveB = button("SeatLeave", "LEAVE", Color3.fromRGB(255, 230, 121))
	local standB = button("SeatStand", "STAND", Color3.fromRGB(255, 230, 121))
	local tvB = button("SeatTV", "TV", Color3.fromRGB(255, 230, 121))
	local function drawSeat()
		local s, small = handle.seat, phone()
		local right = 10
		for _, b in ipairs({ leaveB, standB, tvB }) do
			local w = small and 84 or 120
			b.Size = UDim2.fromOffset(w, 38)
			b.TextSize = small and 15 or 18
			b.Position = UDim2.new(1, -right, 0, 6)
			b.Visible = s ~= nil
			right += w + 8
		end
		if not s then return end
		-- the view he's got is gold, the other one plain
		tvB.BackgroundColor3 = s.view == "TV" and Color3.fromRGB(255, 230, 121) or Color3.fromRGB(205, 215, 230)
		standB.BackgroundColor3 = s.view == "STAND" and Color3.fromRGB(255, 230, 121) or Color3.fromRGB(205, 215, 230)
	end
	local function touchControls(on) -- no thumbstick while he's sat down (setWindowOpen puts it back)
		pcall(function() game:GetService("GuiService").TouchControlsEnabled = on end)
	end
	function handle.sit(id)
		local cam = workspace.CurrentCamera
		local s = handle.seat
		if id then
			if s or watching or not opts.windowOpen or not opts.canSit() then
				if not s and opts.seat then opts.seat("seatLeave") end
				return
			end
			s = { id = id, view = "TV", cut = true, window = opts.windowOpen() }
			handle.seat = s
			opts.setWindowOpen(false)
			if opts.openGui then opts.openGui.Enabled = false end
			touchControls(false)
			refresh()
			cam.CameraType = Enum.CameraType.Scriptable
			local clock = MatchDay.clock or os.clock -- the steady clock the men are drawn by
			local camAt = clock()
			s.conn = RunService.RenderStepped:Connect(function()
				local dt = clock() - camAt
				camAt += dt
				local g = games[s.id]
				if not g then return end
				local b = g.build
				local bp = b and b.scene and b.scene.ball and b.scene.ball() or Vector3.zero
				local from, at, follow = LivePitch.seatView(s.view, bp)
				local want = g.W * CFrame.lookAt(from, at)
				cam.CFrame = s.cut and want or cam.CFrame:Lerp(want, 1 - math.exp(-follow * math.min(dt, 0.1)))
				s.cut = false
			end)
		elseif s then
			handle.seat = nil
			s.conn:Disconnect()
			bug.Visible = false
			cam.CameraType = Enum.CameraType.Custom
			if not opts.windowOpen() then opts.setWindowOpen(s.window) end -- (open already: his own match has started)
			refresh()
		end
		drawSeat()
	end
	local function look(view)
		local s = handle.seat
		if s and s.view ~= view then
			s.view, s.cut = view, true
			drawSeat()
		end
	end
	tvB.Activated:Connect(function() look("TV") end)
	standB.Activated:Connect(function() look("STAND") end)
	leaveB.Activated:Connect(function()
		if not handle.seat then return end
		handle.sit(nil)
		opts.seat("seatLeave")
	end)

	watchB.Activated:Connect(function() handle.watch(true) end)
	backB.Activated:Connect(function() handle.watch(false) end)

	-- your own match screen's minute: to the server (so watchers are in step), and back from the stand
	-- when the screen needs you (your shot, your save, a choice) or at full time
	local lastSent, waiting, latest = 0, false, nil
	local function sendLatest()
		waiting = false
		lastSent = os.clock()
		remote:FireServer("minute", latest)
	end
	-- against = a match against another player: ticket holders are watching it (the server knows if nobody can)
	function handle.minute(n, against)
		n = tonumber(n)
		if not n then return end
		local g = games[me.UserId]
		if not g and not against then return end -- not a live match of yours (a cup final you're watching)
		latest = n
		if os.clock() - lastSent >= LivePitch.REPORT_GAP then
			sendLatest()
		elseif not waiting then
			waiting = true
			task.delay(LivePitch.REPORT_GAP, sendLatest)
		end
		if watching and g and ((g.stopAt and n >= g.stopAt) or n >= (g.last or 90)) then handle.watch(false) end
	end

	remote.OnClientEvent:Connect(function(p)
		if type(p) ~= "table" or type(p.id) ~= "number" then return end
		local g = games[p.id]
		if p.t == "start" then
			if g then teardown(g) dropSign(g) end
			g = { id = p.id, info = p.info or {}, events = p.events or {}, minute = tonumber(p.minute) or 0,
				ended = p.ended == true, final = p.final, stopAt = p.stopAt, celeb = p.celeb, his = p.his,
				origin = typeof(p.origin) == "Vector3" and p.origin or Vector3.zero, own = p.id == me.UserId,
				ground = tonumber(p.ground), hold = p.hold, last = tonumber(p.last) }
			g.W = LivePitch.worldFrame(g.origin, p.turn)
			games[p.id] = g
			if g.own then latest = nil end -- a new match of yours
			makeSign(g)
			drawSign(g)
			refresh()
			if p.ticket then handle.sit(p.id) end
		elseif p.t == "tick" or p.t == "end" then
			if not g then return end
			for _, e in ipairs(p.events or {}) do table.insert(g.events, e) end
			g.minute = math.max(g.minute, tonumber(p.minute) or 0)
			g.stopAt = p.stopAt
			g.last = tonumber(p.last) or g.last
			g.hold = p.hold
			if p.t == "end" then
				g.ended = true
				g.final = p.final or g.final
			end
			if not g.build then drawSign(g) end
		elseif p.t == "stop" then
			if not g then return end
			if watching == p.id then handle.watch(false) end
			if handle.seat and handle.seat.id == p.id then handle.sit(nil) end
			teardown(g)
			dropSign(g)
			games[p.id] = nil
		end
	end)

	-- once a second: which pitches to build (nearest), and the WATCH ON PITCH button
	task.spawn(function()
		while true do
			local ok, err = pcall(function()
				refresh()
				local g = games[me.UserId]
				local small = phone()
				for _, b in ipairs({ watchB, backB }) do
					b.Size = small and UDim2.fromOffset(150, 30) or UDim2.fromOffset(200, 38)
					b.TextSize = small and 14 or 18
				end
				-- not while his screen is stopped for his shot, save or a choice (it needs him there)
				local stopped = g ~= nil and g.stopAt ~= nil and latest ~= nil and latest >= g.stopAt
				-- Mark, 21 Dec: the top-right button moved into the match screen's controls (opts.watchInMenu):
				-- handle.canWatch() says when that one may show; this one stays hidden then
				-- (Mark, 24 Dec: pressed during the team talk it hid the talk, which ran out unseen: only once the match has kicked off)
				handle.ready = g ~= nil and latest ~= nil and not g.ended and not stopped and not watching
				watchB.Visible = handle.ready and opts.matchShowing() == true and not opts.watchInMenu
				backB.Visible = watching ~= nil
				-- score bug: what the stand shows (the pitch's own minute), else the server's
				bug.Visible = watching ~= nil and g ~= nil
				if bug.Visible then
					local m = g.build and g.build.shown or g.minute
					local h, a = LivePitch.score(g.events, m)
					if g.ended and m >= (g.last or 90) and g.final then h, a = g.final[1] or h, g.final[2] or a end
					bug.Text = string.format("%s  %d - %d  %s   %s", string.upper(tostring(g.info.home or "HOME")), h, a,
						string.upper(tostring(g.info.away or "AWAY")), m >= (g.last or 90) and g.ended and "FT" or (math.max(m, 0) .. "'"))
					bug.Size = small and UDim2.fromOffset(0, 30) or UDim2.fromOffset(0, 38)
					bug.Position = UDim2.new(0.5, 0, 0, small and 42 or 6) -- phone: a row under BACK TO MATCH
					bug.TextSize = small and 15 or 20
				end
				if watching and (not g or (g.ended and g.minute >= (g.last or 90))) then handle.watch(false) end
				local s = handle.seat
				local sg = s and games[s.id]
				if sg then
					drawSeat()
					local m = sg.build and sg.build.shown or sg.minute
					local h, a = LivePitch.score(sg.events, m)
					if sg.ended and m >= (sg.last or 90) and sg.final then h, a = sg.final[1] or h, sg.final[2] or a end
					bug.Visible = true
					bug.Text = string.format("%s  %d - %d  %s   %s", string.upper(tostring(sg.info.home or "HOME")), h, a,
						string.upper(tostring(sg.info.away or "AWAY")), LivePitch.seatClock(m, sg.ended, m >= sg.minute and sg.hold or nil, sg.last))
					bug.Size = small and UDim2.fromOffset(0, 30) or UDim2.fromOffset(0, 38)
					bug.TextSize = small and 15 or 20
					-- two long club names run under the TV button: then it's a row down
					local wide = bug.AbsoluteSize.X / 2 + 12 > controls.AbsoluteSize.X / 2 - 394
					bug.Position = UDim2.new(0.5, 0, 0, (small or wide) and 50 or 6)
					if opts.windowOpen() then -- he's opened something else, or his own match has started
						handle.sit(nil)
						opts.seat("seatLeave")
					elseif sg.failedAt and not sg.build and not sg.done then -- this device can't show it: his coins back
						handle.sit(nil)
						opts.seat("ticketBack")
						opts.seat("seatLeave")
					end
				end
			end)
			if not ok then warn("[LivePitch] " .. tostring(err)) end
			task.wait((watching or handle.seat) and 0.25 or 1)
		end
	end)
	return handle
end

return LivePitch
