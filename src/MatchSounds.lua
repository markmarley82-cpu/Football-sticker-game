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
	sub_announce = "rbxassetid://92724227993171",    -- the announcer's substitution, cut from the who-are-ya recording (CLIPS)
	-- 21 Dec 2026: a REAL metal whistle (Mark's Pixabay download, cut by tools/make_sounds_21dec.py). The made-up
	-- ones were 103277743860960 / 129076248919314 / 134902170960140 / 83349205285576.
	whistle_short = "rbxassetid://96366702563952",    -- one short blast: a booking, a penalty
	whistle_kickoff = "rbxassetid://112281143446357", -- one long blast: kick off (both halves)
	whistle_half = "rbxassetid://123510251982587",    -- two blasts: half time
	whistle_full = "rbxassetid://102342590174388",    -- three blasts: full time
	-- Mark's 21 Dec sounds (Pixabay, tools/make_sounds_21dec.py)
	-- GPT's "Campeones, olé olé" chant over a big crowd (PR #77, assets/audio/review/promotion-celebration, 9.3 s):
	-- once as the trophy party opens. "" until Mark imports it (the party then opens with crowd_final_roar).
	party_campeones = "rbxassetid://140336830116119", -- GPT PR #77, imported 21 Dec
	crowd_cheer2 = "rbxassetid://139057915577702",    -- a second goal roar (crowd-cheering): your goals take turns at random
	crowd_murmur = "rbxassetid://78439947851697",     -- a quiet crowd (football-crowd-3, 36 s loop): half time
	warmup = "rbxassetid://98264883228606",           -- the warm-up (entrainement-football, 40 s loop): team talk and coin toss
	kick = "rbxassetid://77358446163130",            -- kick.ogg: the ball struck (3D view)
	net = "rbxassetid://74353874561327",             -- net.ogg: the ball in the net (3D view)
	post = "rbxassetid://117664831701149",            -- post.ogg: off the post
	card = "rbxassetid://132369554460190",            -- card.ogg: the yellow/red card pop-up
	choice = "rbxassetid://118986974405722",          -- choice.ogg: a quick-choice card appears
	coin = "rbxassetid://105420899339980",            -- coin.ogg: the coin toss (flick ting, then it lands at COIN_LAND)
}

-- AUDIO CREDITS (CC BY needs credit): shown in the game from the CREDITS button on the Robux SHOP screen
-- (StickerBook screens.CREDITS). Keep in step with docs/AUDIO-SOURCES.md. { sound, title, recordist, licence, link }
MatchSounds.CREDITS = {
	{ "Trophy party crowd (under the Campeones chant)", "Football-match_Cheering_Large-crowd_Ambience", "Dan_AudioFile", "CC BY 4.0",
		"https://freesound.org/people/Dan_AudioFile/sounds/654085/" },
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
	.. "Other crowd sounds and the whistle: Pixabay (Pixabay Content Licence). Kicks and pack sounds: made for the game."
-- THE CROWD UNDER THE MATCH: one of these per match, picked at random (Mark's 21 Dec sounds added two)
MatchSounds.CROWD_LOOPS = {
	"rbxassetid://114667084710089", -- St. Pauli v Bochum terraces (45 s)
	"rbxassetid://87314384589531",  -- Lech Poznan fans singing (45 s)
	"rbxassetid://133845699804259", -- a Gaelic football crowd with roars (60 s)
}
MatchSounds.BIG_WIN = 3 -- a win by this many or more gets the big full-time roar (finals always do)

-- how loud each one plays (Roblox Sound.Volume, before VOLUME). The files are levelled by the generator.
MatchSounds.VOLUMES = {
	sub_announce = 0.8,
	crowd_loop = 0.5, crowd_cheer = 1, crowd_ooh = 0.7, crowd_groan = 0.7, crowd_applause = 0.7, crowd_chant = 0.6, away_chant = 0.6,
	crowd_miss = 0.7, crowd_final_roar = 0.9, crowd_cheer2 = 0.8, party_campeones = 0.9, crowd_murmur = 0.7, warmup = 0.45,
	whistle_short = 0.45, whistle_kickoff = 0.5, whistle_half = 0.5, whistle_full = 0.5,
	kick = 0.6, net = 0.6, post = 0.6, card = 0.55, choice = 0.45, coin = 0.5,
}
-- The piece of a long recording to play: from (seconds in), len (seconds), fade (seconds at the end).
-- Picked from a loudness map of each file (AudioAnalyzer, 19 Dec 2026), not by ear.
MatchSounds.CLIPS = { -- only a piece of a recording: from (seconds in), len (seconds), fade (seconds at the end)
	sub_announce = { from = 4.3, len = 10.4, fade = 0.4 }, -- the announcer in the middle of chant_who_are_ya.ogg
}
MatchSounds.VOLUME = 1 -- all match sounds (like PackShow.VOLUME; 0 = off; the game has no sound setting yet)
MatchSounds.CROWD = { flat = 0.45, ["3D"] = 1 } -- the crowd bed: x its volume in the flat and 3D views
MatchSounds.AWAY_CHEER = 0.35 -- their goal: the away end's cheer, this much of the full roar (under the groan)
-- CHANTS (Mark, 20 Dec: "im only hearing the same two chants over and over"): every chant picks the next song from
-- this list, never the same one twice running. "" = not uploaded yet (skipped). Sources: docs/AUDIO-SOURCES.md,
-- files in assets/audio/chants/.
MatchSounds.TUNES = {
	{ key = "saints", id = "rbxassetid://99139892594217", line = "OH WHEN THE %s GO MARCHING IN!" },
	{ key = "amarillo", id = "rbxassetid://114481144867186", line = "IS THIS THE WAY TO %s?" },
	{ key = "sweet_caroline", id = "rbxassetid://90098982221708", line = "SWEET %s! BA BA BAAA!" },
	{ key = "sailing", id = "rbxassetid://96790317075031", line = "WE ARE SAILING... %s!" },
	{ key = "blue_is_the_colour", id = "rbxassetid://110537409393680", line = "%s IS THE COLOUR!" },
	{ key = "hi_ho", id = "rbxassetid://118997525087631", line = "HI HO, %s!" },
	{ key = "pies", id = "rbxassetid://119871710763029", line = "WHO ATE ALL THE PIES? %s DID!" },
	{ key = "allez", id = "rbxassetid://140169624699800", line = "ALLEZ, ALLEZ, %s!" },
	{ key = "blaydon", id = "rbxassetid://134250398871760", line = "GANNIN' ALONG TO SEE %s!" },
	{ key = "blue_moon", id = "rbxassetid://99376619433378", line = "%s MOOOON!" },
	{ key = "bubbles", id = "rbxassetid://120711781692770", line = "FOREVER BLOWING BUBBLES FOR %s!" },
	{ key = "campeones", id = "rbxassetid://104495861804011", line = "CAMPEONES, %s! OLE OLE OLE!" },
	{ key = "cant_take", id = "rbxassetid://119430702521317", line = "CAN'T TAKE OUR EYES OFF %s!" },
	{ key = "athenry", id = "rbxassetid://137785789121609", line = "LOW LIE THE FIELDS OF %s!" },
	{ key = "glory", id = "rbxassetid://137991869084302", line = "GLORY GLORY, %s!" },
	{ key = "go_west", id = "rbxassetid://125817087317623", line = "GO WEST... GO %s!" },
	{ key = "hala", id = "rbxassetid://86637730370584", line = "HALA %s!" },
	{ key = "library", id = "rbxassetid://114412973811483", line = "IS THIS A LIBRARY? %s ARE LOUDER!" },
	{ key = "not_singing", id = "rbxassetid://131427790056432", line = "%s ARE SINGING LOUDER!" },
	{ key = "one_nil", id = "rbxassetid://70649093456014", line = "ONE-NIL TO THE %s!" },
	{ key = "que_sera", id = "rbxassetid://110037188525081", line = "WE'RE GOING TO WEMBLEY, %s!" },
	{ key = "seven_nation", id = "rbxassetid://77017128035461", line = "OH-OH-OH-OH-OH, %s!" },
	{ key = "stand_up", id = "rbxassetid://85097287561010", line = "STAND UP IF YOU LOVE %s!" },
	{ key = "we_love_you", id = "rbxassetid://96571570686933", line = "WE LOVE YOU %s, WE DO!" },
	-- skip: the recording has the stadium announcer reading out a substitution in the middle (Mark, 21 Dec: "the
	-- who are you chants have sub announcments in the middle trim them and use them for subs"): the chant jumps
	-- from 4.3 s to 14.7 s, and that middle bit is the sub_announce sound (CLIPS below)
	{ key = "who_are_ya", id = "rbxassetid://92724227993171", line = "WHO ARE YA? WE'RE %s!", skip = { 4.3, 14.7 } },
	{ key = "ynwa", id = "rbxassetid://116496111966004", line = "%s WILL NEVER WALK ALONE!" },
}
MatchSounds.CHANTS = {} -- the ids in TUNES order (nextChant's rotation)
for _, t in ipairs(MatchSounds.TUNES) do table.insert(MatchSounds.CHANTS, t.id) end
function MatchSounds.tuneById(id)
	for _, t in ipairs(MatchSounds.TUNES) do if t.id == id then return t end end
end
function MatchSounds.tuneByKey(key)
	for _, t in ipairs(MatchSounds.TUNES) do if t.key == key then return t end end
end
-- CLUB CHANTS: a club's tune and words (FootballData CLUB_CHANTS / Data.clubChant), nil if unknown.
-- Returns tune entry, lines (the club's own, or the tune's line with its name in capitals).
function MatchSounds.clubChant(name, Data)
	if not name or name == "" then return nil end
	if not Data then
		local ok, D = pcall(function() return require(game:GetService("ReplicatedStorage"):FindFirstChild("FootballData")) end)
		Data = ok and type(D) == "table" and D or nil
	end
	local keys = {}
	for _, t in ipairs(MatchSounds.TUNES) do table.insert(keys, t.key) end
	local key, lines
	if Data and Data.clubChant then key, lines = Data.clubChant(name, keys) end
	local t = MatchSounds.tuneByKey(key) or MatchSounds.TUNES[1]
	return t, lines or { string.format(t.line, string.upper(name)) }
end
MatchSounds.AWAY_CHANT_VOLUME = 0.75 -- their end is further off
MatchSounds.AWAY_CHANT_MINUTES = { [12] = true, [33] = true, [55] = true, [74] = true } -- their song now and then
MatchSounds.BANNER_TIME = 6 -- seconds the chant words stay up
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
			add(math.random() < 0.5 and "crowd_cheer2" or "crowd_cheer")
			if not fast then
				add("crowd_chant", 1, MatchSounds.CHANT_AFTER_GOAL)
			end
		else
			add("crowd_groan")
			add("crowd_cheer", MatchSounds.AWAY_CHEER, 0.1)
			if not fast then
				add("away_chant", MatchSounds.AWAY_CHANT_VOLUME, MatchSounds.CHANT_AFTER_GOAL)
			end
		end
	elseif moment == "save" or moment == "miss" then
		if info.post then
			add("post")
		end
		if not fast then
			-- a save or off the post = the "ooh"; a plain miss (wide, over) = the near-miss groan
			local key = (moment == "miss" and not info.post and not info.wood) and "crowd_miss" or "crowd_ooh"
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
	elseif moment == "sub" then
		-- the stadium announcer reads out a substitution (not on FAST: it's 10 s long)
		if not fast then
			add("sub_announce")
		end
	elseif moment == "choice" then
		add("choice")
	elseif moment == "chant" then
		add("crowd_chant")
	elseif moment == "awaychant" then
		add("away_chant", MatchSounds.AWAY_CHANT_VOLUME)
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

-- The chant words on the match screen: a navy strip near the top with who's singing, the words (a second line
-- swaps in half way) and their club's chant picture if there is one. Grows in and fades, no flashing.
function MatchSounds.banner(parent, lines, art, who, away, phone)
	local TS = game:GetService("TweenService")
	local old = parent:FindFirstChild("ChantBanner")
	if old then old:Destroy() end
	local h = phone and 62 or 86
	local f = Instance.new("Frame")
	f.Name = "ChantBanner"
	-- bottom-left corner of the pitch view: clear of the scoreboard, the minute and the pop-ups in the middle
	f.AnchorPoint = Vector2.new(0, 1)
	local x, y = 0.03, 0.7
	local view
	for _, d in ipairs(parent:GetDescendants()) do
		if d:IsA("ViewportFrame") and d.Visible and (not view or d.AbsoluteSize.X > view.AbsoluteSize.X) then view = d end
	end
	if view and parent.AbsoluteSize.Y > 0 and view.AbsoluteSize.X > parent.AbsoluteSize.X * 0.5 then
		y = (view.AbsolutePosition.Y + view.AbsoluteSize.Y - 8 - parent.AbsolutePosition.Y) / parent.AbsoluteSize.Y
		x = (view.AbsolutePosition.X + 10 - parent.AbsolutePosition.X) / parent.AbsoluteSize.X
	end
	-- phone: the commentary is a subtitle bar along the bottom of the pitch (21 Dec declutter), so sit above it
	f.Position = UDim2.new(x, 0, y, phone and -46 or 0)
	f.Size = UDim2.new(phone and 0.42 or 0.34, 0, 0, h)
	f.BackgroundColor3 = away and Color3.fromRGB(70, 20, 30) or Color3.fromRGB(14, 28, 64)
	f.BackgroundTransparency = 1
	f.ZIndex = 60
	f.Active = false
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke", f)
	stroke.Thickness = 3
	stroke.Color = away and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(255, 215, 60)
	stroke.Transparency = 1
	local left = 10
	if art then
		local img = Instance.new("ImageLabel")
		img.Name = "Art"
		img.BackgroundTransparency = 1
		img.Image = art
		img.ScaleType = Enum.ScaleType.Fit
		img.Size = UDim2.fromOffset(h - 10, h - 10)
		img.Position = UDim2.fromOffset(6, 5)
		img.ImageTransparency = 1
		img.ZIndex = 61
		img.Parent = f
		left = h + 2
	end
	local function label(name, y, hh, size, colour, text)
		local t = Instance.new("TextLabel")
		t.Name = name
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0, left, 0, y)
		t.Size = UDim2.new(1, -left - 10, 0, hh)
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextColor3 = colour
		t.TextTransparency = 1
		t.Text = text
		t.ZIndex = 61
		local c = Instance.new("UITextSizeConstraint", t)
		c.MaxTextSize = size
		t.Parent = f
		return t
	end
	local whoL = label("Who", 4, phone and 14 or 18, phone and 13 or 17, Color3.fromRGB(200, 210, 235), "♪ " .. string.upper(who or "") .. " ♪")
	local words = label("Words", phone and 18 or 24, h - (phone and 22 or 30), phone and 18 or 26, Color3.fromRGB(255, 225, 70), lines[1] or "")
	f.Parent = parent
	-- never over a pop-up the player has to press (choice card, shot, save, coin toss, half time): 21 Dec,
	-- the phone corner card had NEAR POST under the chant; the full-time card too (big test, 21 Dec)
	if task and task.spawn then
		task.spawn(function()
			while f.Parent do
				local busy = false
				for _, n in ipairs({ "YourChoice", "YourShot", "YourSave", "CoinToss", "HalfTime", "FullTimeCard" }) do
					local g = parent:FindFirstChild(n, true)
					if g and g:IsA("GuiObject") and g.Visible and g.AbsoluteSize.X > 0 then busy = true break end
				end
				f.Visible = not busy
				task.wait(0.2)
			end
		end)
	end
	local function fade(to, t)
		local info = TweenInfo.new(t or 0.4)
		TS:Create(f, info, { BackgroundTransparency = to == 0 and 0.12 or 1 }):Play()
		TS:Create(stroke, info, { Transparency = to }):Play()
		TS:Create(whoL, info, { TextTransparency = to }):Play()
		TS:Create(words, info, { TextTransparency = to }):Play()
		local img = f:FindFirstChild("Art")
		if img then TS:Create(img, info, { ImageTransparency = to }):Play() end
	end
	fade(0)
	local total = MatchSounds.BANNER_TIME or 6
	if lines[2] then
		task.delay(total / 2, function()
			if f.Parent then words.Text = lines[2] end
		end)
	end
	task.delay(total, function()
		if f.Parent then
			fade(1, 0.6)
			task.delay(0.7, function() if f.Parent then f:Destroy() end end)
		end
	end)
	return f
end

-- A player for one match screen: its sounds live in a Folder under parent (the match screen), so
-- they go when the screen is cleared. env = { tween = TweenService (optional), delay = task.delay (optional) }
function MatchSounds.new(parent, env)
	env = env or {}
	-- played = keys that really played (ids filled in), cued = every moment asked for (for the tests)
	local self = { played = {}, cued = {}, crowdMode = nil, stopped = false }
	local loops = MatchSounds.CROWD_LOOPS or {}
	self.loopId = #loops > 0 and loops[math.random(1, #loops)] or nil -- this match's crowd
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
		if key == "crowd_loop" and self.loopId then
			v = self.loopId
		elseif key == "crowd_chant" then
			v = MatchSounds.nextChant() or v
			if v == self.awayTune then v = MatchSounds.nextChant() or v end -- not their song from our end
		elseif key == "away_chant" then
			v = self.awayTune
		end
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
		if (key == "crowd_chant" or key == "away_chant") and folder and folder.Parent then
			-- one song at a time, either end
			for _, n in ipairs({ "crowd_chant", "away_chant" }) do
				local now = folder:FindFirstChild(n)
				if now and now.IsPlaying then
					return nil
				end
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
		local tune = (key == "crowd_chant" or key == "away_chant") and MatchSounds.tuneById(sid)
		if tune and tune.skip and env.delay then
			-- jump over the piece of the recording that isn't singing (a quick dip so the cut isn't a click)
			local a, b = tune.skip[1], tune.skip[2]
			local full = s.Volume
			env.delay(math.max(0, a - 0.08), function()
				if s.Parent then s.Volume = full * 0.3 end
			end)
			env.delay(a, function()
				if s.Parent and s.TimePosition < b then s.TimePosition = b end
				env.delay(0.08, function() if s.Parent then s.Volume = full end end)
			end)
		end
		table.insert(self.played, key)
		if key == "crowd_chant" or key == "away_chant" then
			-- the words flash up while they sing (self.board = the match screen)
			local away = key == "away_chant"
			local tune = MatchSounds.tuneById(sid)
			local lines = away and self.awayLines
				or (tune and self.home and { string.format(tune.line, string.upper(self.home)) })
			if lines and self.board then
				pcall(MatchSounds.banner, self.board, lines, away and self.awayArt or nil,
					away and ((self.away or "THEIR") .. " FANS") or "YOUR FANS", away, self.phone)
			end
		end
		if s.Ended then
			s.Ended:Connect(function()
				s:Destroy()
			end)
		end
		return s
	end
	-- who's playing: home = your club's name (its name goes in your fans' songs), away = their club (its own chant),
	-- board = where the chant words show. Call once the match screen knows them.
	function self.setClubs(home, away, board, phone, Data)
		self.home, self.away, self.board, self.phone = home, away, board, phone
		self.awayTune, self.awayLines, self.awayArt = nil, nil, nil
		if away then
			local t, lines = MatchSounds.clubChant(away, Data)
			if t then self.awayTune, self.awayLines = t.id, lines end
			local art = Data and Data.CHANT_ART and Data.CHANT_ART[away]
			if not art then
				local ok, D = pcall(function() return require(game:GetService("ReplicatedStorage"):FindFirstChild("FootballData")) end)
				art = ok and type(D) == "table" and D.CHANT_ART and D.CHANT_ART[away] or nil
			end
			self.awayArt = art
		end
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
	-- a second, quiet loop under it all: "warmup" (team talk, coin toss), "crowd_murmur" (half time), nil = fade out
	local bed
	function self.bed(key, fade)
		if bed and bed.Name == key then
			return
		end
		local old = bed
		bed = nil
		if old then
			if env.tween and env.delay then
				env.tween:Create(old, TweenInfo.new(fade or 1), { Volume = 0 }):Play()
				env.delay(fade or 1, function() old:Destroy() end)
			else
				old:Destroy()
			end
		end
		if not key or self.stopped then
			return
		end
		local sid = id(key)
		if not sid then
			return
		end
		local s = Instance.new("Sound")
		s.Name = key
		s.SoundId = sid
		s.Looped = true
		s.Volume = 0
		s.Parent = holder()
		s:Play()
		table.insert(self.played, key)
		local target = (MatchSounds.VOLUMES[key] or 0.5) * MatchSounds.VOLUME
		if env.tween then
			env.tween:Create(s, TweenInfo.new(1), { Volume = target }):Play()
		else
			s.Volume = target
		end
		bed = s
	end
	function self.stop()
		self.bed(nil, 0)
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
