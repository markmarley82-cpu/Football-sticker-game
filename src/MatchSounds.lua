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
	-- The crowd: real recordings from Pixabay's free sound effects (Mark, 19 Dec 2026: "i want it to have a real
	-- football feel"), cut and levelled by tools/make_crowd_from_pixabay.py (sources listed there), imported by Mark.
	-- Before: Pro Sound Effects (crowd_loop 9112779886, cheer 9120974125, ooh 9114013034, groan 9114010280,
	-- applause 9112766176, played as pieces) and before that our made-up ones (82483724878258, 118759277794954,
	-- 122571530851680, 116525438853861, 132463684200751).
	crowd_loop = "rbxassetid://114667084710089",     -- St. Pauli v Bochum terraces: singing, clapping, roars (45 s, loops)
	-- UK ground recordings (branch looks-crests, imported by Mark 19 Dec 2026; freesound.org, CC BY: credited in
	-- MatchSounds.CREDITS, shown from the CREDITS button). The Pixabay ids they replaced are kept as fallbacks below.
	crowd_cheer = "rbxassetid://117061136188916",    -- fcg_uk_goal: a UK ground's goal roar: your goal; theirs, quietly (was Pixabay 83444842497419)
	crowd_ooh = "rbxassetid://107351855816718",      -- fcg_uk_ooh: a UK crowd's "ooh": a save, off the post (was Pixabay 113585736144573)
	crowd_miss = "rbxassetid://127568510437194",     -- fcg_uk_miss: a UK crowd at a missed chance (wide / over the bar)
	crowd_final_roar = "rbxassetid://119930519264607", -- fcg_uk_final_roar: the big full-time roar: League Arch finals, big wins
	crowd_groan = "rbxassetid://117138520946837",    -- "awww" (3 s): they score
	crowd_applause = "rbxassetid://91046532519712",  -- applause and cheering (5.5 s): full time / Man of the Match
	-- fcg_chant_saints: a real UK crowd at St Mary's singing When the Saints (freesound, CC BY 3.0). Mark: the old
	-- Pixabay chant (118734098046450, St. Pauli fans) "sounds foreign".
	crowd_chant = "rbxassetid://99139892594217",     -- fans singing: after your goal, and now and then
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

-- AUDIO CREDITS (CC BY needs credit): shown in the game from the CREDITS button on the Robux SHOP screen
-- (StickerBook screens.CREDITS). Keep in step with docs/AUDIO-SOURCES.md. { sound, title, recordist, licence, link }
MatchSounds.CREDITS = {
	{ "Crowd chant", "Football Crowd - When The Saints - Southampton Vs Hull at Saint Mary's Stadium", "Quistard", "CC BY 3.0",
		"https://freesound.org/people/Quistard/sounds/237677/" },
	{ "Goal roar", "Football Crowd - Goal- Cheer - Southampton Vs Hull at Saint Mary's Stadium", "Quistard", "CC BY 3.0",
		"https://freesound.org/people/Quistard/sounds/237678/" },
	{ "Ooh", "Football Crowd - Near miss Ooh 3 - Southampton Vs Hull at Saint Mary's Stadium", "Quistard", "CC BY 3.0",
		"https://freesound.org/people/Quistard/sounds/237682/" },
	{ "Near miss", "Football-crowd-near-miss-from-freekick", "paulw2k", "CC BY 4.0",
		"https://freesound.org/people/paulw2k/sounds/196464/" },
	{ "Full-time roar", "Football-match_Cheering_Large-crowd_Ambience", "Dan_AudioFile", "CC BY 4.0",
		"https://freesound.org/people/Dan_AudioFile/sounds/654085/" },
}
MatchSounds.CREDITS_NOTE = "Recordings cut and levelled for the game. Licences: creativecommons.org/licenses/by/3.0 and /by/4.0. "
	.. "Other crowd sounds: Pixabay (Pixabay Content Licence). Whistles, kicks and pack sounds: made for the game."
MatchSounds.BIG_WIN = 3 -- a win by this many or more gets the big full-time roar (finals always do)

-- how loud each one plays (Roblox Sound.Volume, before VOLUME). The files are levelled by the generator.
MatchSounds.VOLUMES = {
	crowd_loop = 0.5, crowd_cheer = 1, crowd_ooh = 0.7, crowd_groan = 0.7, crowd_applause = 0.7, crowd_chant = 0.6,
	crowd_miss = 0.7, crowd_final_roar = 0.9,
	whistle_short = 0.45, whistle_kickoff = 0.5, whistle_half = 0.5, whistle_full = 0.5,
	kick = 0.6, net = 0.6, post = 0.6, card = 0.55, choice = 0.45, coin = 0.5,
}
-- The piece of a long recording to play: from (seconds in), len (seconds), fade (seconds at the end).
-- Picked from a loudness map of each file (AudioAnalyzer, 19 Dec 2026), not by ear.
MatchSounds.CLIPS = {} -- the crowd files are already cut to length (nothing to trim now)
MatchSounds.VOLUME = 1 -- all match sounds (like PackShow.VOLUME; 0 = off; the game has no sound setting yet)
MatchSounds.CROWD = { flat = 0.45, ["3D"] = 1 } -- the crowd bed: x its volume in the flat and 3D views
MatchSounds.AWAY_CHEER = 0.35 -- their goal: the away end's cheer, this much of the full roar (under the groan)
-- CHANTS (Mark, 20 Dec: "im only hearing the same two chants over and over"): every chant picks the next song from
-- this list, never the same one twice running. "" = not uploaded yet (skipped). Sources: docs/AUDIO-SOURCES.md,
-- files in assets/audio/chants/.
MatchSounds.CHANTS = {
	"rbxassetid://99139892594217", -- When the Saints (St Mary's)
	"rbxassetid://114481144867186", -- chant_amarillo.ogg (Scotland fans, Euro 2024)
	"rbxassetid://90098982221708", -- chant_sweet_caroline.ogg (Northern Ireland fans, Lyon, Euro 2016)
	"rbxassetid://96790317075031", -- chant_sailing.ogg (No One Likes Us / Sailing)
	"rbxassetid://110537409393680", -- chant_blue_is_the_colour.ogg
	"rbxassetid://118997525087631", -- chant_hi_ho_silver_lining.ogg
	"rbxassetid://119871710763029", -- chant_who_ate_all_the_pies.ogg
	"rbxassetid://140169624699800", -- chant_allez_allez_allez.ogg
	"rbxassetid://134250398871760", -- chant_blaydon_races.ogg
	"rbxassetid://99376619433378", -- chant_blue_moon.ogg
	"rbxassetid://120711781692770", -- chant_bubbles.ogg
	"rbxassetid://104495861804011", -- chant_campeones.ogg
	"rbxassetid://119430702521317", -- chant_cant_take_my_eyes.ogg
	"rbxassetid://137785789121609", -- chant_fields_of_athenry.ogg
	"rbxassetid://137991869084302", -- chant_glory_glory.ogg
	"rbxassetid://125817087317623", -- chant_go_west.ogg
	"rbxassetid://86637730370584", -- chant_hala_madrid.ogg
	"rbxassetid://114412973811483", -- chant_is_this_a_library.ogg
	"rbxassetid://131427790056432", -- chant_not_singing_anymore.ogg
	"rbxassetid://70649093456014", -- chant_one_nil.ogg
	"rbxassetid://110037188525081", -- chant_que_sera_sera.ogg
	"rbxassetid://77017128035461", -- chant_seven_nation_army.ogg
	"rbxassetid://85097287561010", -- chant_stand_up.ogg
	"rbxassetid://96571570686933", -- chant_we_love_you.ogg
	"rbxassetid://92724227993171", -- chant_who_are_ya.ogg
	"rbxassetid://116496111966004", -- chant_ynwa.ogg
}
MatchSounds.chantTurn = 0
function MatchSounds.nextChant()
	local ready = {}
	for _, v in ipairs(MatchSounds.CHANTS) do
		if type(v) == "string" and v ~= "" then table.insert(ready, v) end
	end
	if #ready == 0 then return nil end
	if #ready > 1 and MatchSounds.chantTurn == 0 then MatchSounds.chantTurn = math.random(0, #ready - 1) end
	MatchSounds.chantTurn += 1
	return ready[(MatchSounds.chantTurn - 1) % #ready + 1]
end
MatchSounds.CHANT_AFTER_GOAL = 4.5 -- your goal: the fans break into song this long after the roar
MatchSounds.CHANT_MINUTES = { [20] = true, [38] = true, [62] = true, [80] = true } -- a song now and then (level or winning)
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
			if not fast then
				add("crowd_chant", 1, MatchSounds.CHANT_AFTER_GOAL)
			end
		else
			add("crowd_groan")
			add("crowd_cheer", MatchSounds.AWAY_CHEER, 0.1)
		end
	elseif moment == "save" or moment == "miss" then
		if info.post then
			add("post")
		end
		if not fast then
			-- a save or off the post = the "ooh"; a plain miss (wide, over) = the near-miss groan
			local key = (moment == "miss" and not info.post) and "crowd_miss" or "crowd_ooh"
			add(key, 1, info.post and 0.15 or 0)
		end
	elseif moment == "whistle" then -- the ref stops play (a penalty)
		add("whistle_short")
	elseif moment == "booking" then
		add("whistle_short")
		add("card", 1, MatchSounds.CARD_AFTER)
	elseif moment == "coin" then
		-- the flick at once (the coin goes up), timed so the landing clink comes as the coin lands
		add("coin", 1, math.max(0, (info.spin or 0) - MatchSounds.COIN_LAND))
	elseif moment == "choice" then
		add("choice")
	elseif moment == "chant" then
		add("crowd_chant")
	elseif moment == "motm" or moment == "applause" then
		add("crowd_applause")
	elseif moment == "win" then
		-- info.big: a League Arch final (cup / CL watch view) or a win by BIG_WIN+ = the big roar
		if info.big then
			add("crowd_final_roar")
		else
			add("crowd_cheer", 0.8)
		end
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
		if key == "crowd_chant" then v = MatchSounds.nextChant() or v end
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
		if key == "crowd_chant" and folder and folder.Parent then
			-- one song at a time
			local now = folder:FindFirstChild("crowd_chant")
			if now and now.IsPlaying then
				return nil
			end
		end
		local s = Instance.new("Sound")
		s.Name = key
		s.SoundId = sid
		s.Volume = (MatchSounds.VOLUMES[key] or 0.5) * (vol or 1) * MatchSounds.VOLUME
		s.Parent = holder()
		local clip = MatchSounds.CLIPS[key]
		if clip then
			-- only a piece of a long recording: start part-way in, fade out, then it's gone
			s.TimePosition = clip.from or 0
			if env.delay then
				local fade = clip.fade or 0.5
				env.delay(math.max(0, (clip.len or 3) - fade), function()
					if s.Parent then
						if env.tween and fade > 0 then
							env.tween:Create(s, TweenInfo.new(fade), { Volume = 0 }):Play()
						end
						env.delay(fade, function()
							if s.Parent then s:Destroy() end
						end)
					end
				end)
			end
		end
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
