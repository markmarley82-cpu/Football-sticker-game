-- MatchSounds: the match screen's sounds (branch match-sounds).
-- ModuleScript named exactly `MatchSounds`, in ReplicatedStorage. Used by StickerBook (client) and,
-- through StickerBook's hook, by MatchDay's 3D view (kick, net, post).
--
-- The sounds are original, made by tools/make_match_sounds.py (synthesised, no samples) into
-- assets/audio/match/. IDS TO FILL AFTER UPLOAD: every id below is "" until the .ogg files are
-- uploaded (Creator Hub > Audio); a "" id is skipped silently, the rest still play.
-- Looks (sounds) only: nothing here changes a match.
local MatchSounds = {}

MatchSounds.SOUNDS = {
	crowd_loop = "rbxassetid://82483724878258",      -- crowd_loop.ogg: the crowd bed under the match (loops)
	crowd_cheer = "rbxassetid://118759277794954",     -- crowd_cheer.ogg: a goal (big for yours, small away-end cheer for theirs)
	crowd_ooh = "rbxassetid://122571530851680",       -- crowd_ooh.ogg: a save, a near miss, off the post
	crowd_groan = "rbxassetid://116525438853861",     -- crowd_groan.ogg: they score
	crowd_applause = "rbxassetid://132463684200751",  -- crowd_applause.ogg: full time / Man of the Match
	whistle_short = "rbxassetid://103277743860960",   -- whistle_short.ogg: a booking
	whistle_kickoff = "rbxassetid://129076248919314", -- whistle_kickoff.ogg: kick off (both halves)
	whistle_half = "rbxassetid://134902170960140",    -- whistle_half.ogg: half time (two blasts)
	whistle_full = "rbxassetid://83349205285576",    -- whistle_full.ogg: full time (three blasts)
	kick = "rbxassetid://77358446163130",            -- kick.ogg: the ball struck (3D view)
	net = "rbxassetid://74353874561327",             -- net.ogg: the ball in the net (3D view)
	post = "rbxassetid://98479314067062",            -- post.ogg: off the post
	card = "rbxassetid://132369554460190",            -- card.ogg: the yellow/red card pop-up
	choice = "rbxassetid://118986974405722",          -- choice.ogg: a quick-choice card appears
	coin = "rbxassetid://105420899339980",            -- coin.ogg: the coin toss (flick ting, then it lands at COIN_LAND)
}

-- how loud each one plays (Roblox Sound.Volume, before VOLUME). The files are levelled by the generator.
MatchSounds.VOLUMES = {
	crowd_loop = 0.5, crowd_cheer = 0.8, crowd_ooh = 0.6, crowd_groan = 0.55, crowd_applause = 0.6,
	whistle_short = 0.45, whistle_kickoff = 0.5, whistle_half = 0.5, whistle_full = 0.5,
	kick = 0.6, net = 0.6, post = 0.6, card = 0.55, choice = 0.45, coin = 0.5,
}
MatchSounds.VOLUME = 1 -- all match sounds (like PackShow.VOLUME; 0 = off; the game has no sound setting yet)
MatchSounds.CROWD = { flat = 0.45, ["3D"] = 1 } -- the crowd bed: x its volume in the flat and 3D views
MatchSounds.AWAY_CHEER = 0.35 -- their goal: the away end's cheer, this much of the full roar (under the groan)
MatchSounds.CROWD_FADE = 2.5  -- seconds the crowd fades at full time
MatchSounds.COIN_LAND = 0.85  -- seconds into coin.ogg where the coin lands
MatchSounds.CARD_AFTER = 0.25 -- the card sting comes this long after the booking whistle

-- What each moment plays: a list of { key, volume x, delay seconds }. info:
--   mine (goal: the home side scored), fast (FAST speed), skipping (SKIP: nothing), post (off the post),
--   spin (coin: seconds the coin spins), at (seconds to wait before all of them)
-- FAST plays fewer: no crowd ooh. SKIP plays nothing.
function MatchSounds.cues(moment, info)
	info = info or {}
	if info.skipping then
		return {}
	end
	local fast = info.fast
	local list = {}
	local function add(key, vol, delay)
		table.insert(list, { key, vol or 1, (delay or 0) + (info.at or 0) })
	end
	if moment == "kickoff" then
		add("whistle_kickoff")
	elseif moment == "halftime" then
		add("whistle_half")
	elseif moment == "fulltime" then
		add("whistle_full")
	elseif moment == "goal" then
		if info.mine then
			add("crowd_cheer")
		else
			add("crowd_groan")
			add("crowd_cheer", MatchSounds.AWAY_CHEER, 0.1)
		end
	elseif moment == "save" or moment == "miss" then
		if info.post then
			add("post")
		end
		if not fast then
			add("crowd_ooh", 1, info.post and 0.15 or 0)
		end
	elseif moment == "booking" then
		add("whistle_short")
		add("card", 1, MatchSounds.CARD_AFTER)
	elseif moment == "coin" then
		-- the flick at once (the coin goes up), timed so the landing clink comes as the coin lands
		add("coin", 1, math.max(0, (info.spin or 0) - MatchSounds.COIN_LAND))
	elseif moment == "choice" then
		add("choice")
	elseif moment == "motm" or moment == "applause" then
		add("crowd_applause")
	elseif moment == "win" then
		add("crowd_cheer", 0.8)
	elseif moment == "kick" or moment == "net" or moment == "post" then
		add(moment) -- from the 3D view
	end
	return list
end

-- A player for one match screen: its sounds live in a Folder under parent (the match screen), so
-- they go when the screen is cleared. env = { tween = TweenService (optional), delay = task.delay (optional) }
function MatchSounds.new(parent, env)
	env = env or {}
	-- played = keys that really played (ids filled in), cued = every moment asked for (for the tests)
	local self = { played = {}, cued = {}, crowdMode = nil, stopped = false }
	local folder
	local function holder()
		if not folder or folder.Parent == nil then
			folder = Instance.new("Folder")
			folder.Name = "MatchSounds"
			folder.Parent = parent
		end
		return folder
	end
	local function id(key)
		local v = MatchSounds.SOUNDS[key]
		if type(v) ~= "string" or v == "" or (MatchSounds.VOLUME or 0) <= 0 then
			return nil
		end
		return v
	end
	-- play one sound now; returns the Sound (nil = skipped: no id, or the master volume is 0)
	function self.play(key, vol)
		local sid = id(key)
		if not sid then
			return nil
		end
		local s = Instance.new("Sound")
		s.Name = key
		s.SoundId = sid
		s.Volume = (MatchSounds.VOLUMES[key] or 0.5) * (vol or 1) * MatchSounds.VOLUME
		s.Parent = holder()
		s:Play()
		table.insert(self.played, key)
		if s.Ended then
			s.Ended:Connect(function()
				s:Destroy()
			end)
		end
		return s
	end
	-- play a moment's cues (see MatchSounds.cues)
	function self.cue(moment, info)
		local list = MatchSounds.cues(moment, info)
		table.insert(self.cued, moment)
		if self.stopped then
			return list
		end
		for _, c in ipairs(list) do
			if c[3] > 0 and env.delay then
				env.delay(c[3], function()
					if not self.stopped and (folder == nil or folder.Parent ~= nil) then
						self.play(c[1], c[2])
					end
				end)
			else
				self.play(c[1], c[2])
			end
		end
		return list
	end
	-- the crowd bed: mode "flat" or "3D" (louder), nil = fade it out (full time, SKIP)
	local loop
	function self.crowd(mode, fade)
		if mode == self.crowdMode or (mode and self.stopped) then
			return
		end
		self.crowdMode = mode
		local target = mode and (MatchSounds.CROWD[mode] or 1) * (MatchSounds.VOLUMES.crowd_loop or 0.5) * MatchSounds.VOLUME or 0
		if mode and not loop then
			local sid = id("crowd_loop")
			if not sid then
				return
			end
			loop = Instance.new("Sound")
			loop.Name = "crowd_loop"
			loop.SoundId = sid
			loop.Looped = true
			loop.Volume = 0
			loop.Parent = holder()
			loop:Play()
			table.insert(self.played, "crowd_loop")
		end
		if not loop then
			return
		end
		local secs = fade or (mode and 1 or MatchSounds.CROWD_FADE)
		local sound = loop
		if env.tween and secs > 0 then
			env.tween:Create(sound, TweenInfo.new(secs), { Volume = target }):Play()
		else
			sound.Volume = target
		end
		if not mode then
			loop = nil
			if env.delay and secs > 0 then
				env.delay(secs, function()
					sound:Stop()
					sound:Destroy()
				end)
			else
				sound:Stop()
				sound:Destroy()
			end
		end
	end
	function self.stop()
		self.crowd(nil, 0)
		self.stopped = true
		if folder then
			folder:Destroy()
			folder = nil
		end
	end
	return self
end

return MatchSounds
