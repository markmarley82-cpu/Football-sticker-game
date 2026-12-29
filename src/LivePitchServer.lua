-- LivePitchServer: the server half of LIVE MATCH ON YOUR REAL PITCH (branch live-pitch, JOBS.md job 4d).
-- ModuleScript named exactly `LivePitchServer`, in ServerScriptService next to StickerServer.
-- Missing = no live pitch; everything else runs. The client half is src/LivePitch.lua (ReplicatedStorage).
--
-- While someone plays a normal match (PLAY MATCH / a fixture: the interactive ones, always at his own ground),
-- this sends the match to the players near his ground so their own devices play it out on the real pitch:
--   "start" once (teams, kits, badges, weather, where the pitch is, the events so far),
--   "tick" when something changed, at most TICK a second (the minute the player's match screen is showing,
--          and any new events: goals, saves, misses, subs, half time),
--   "end" at full time (the final score), "stop" when a watcher walks away.
-- Nobody's device is sent positions: each one moves its own men with MatchDay's play (no server-moved parts).
-- The minute comes from the playing player's own screen (StickerBook reports it as it ticks), clamped to what
-- the server has already played, so the pitch is in step with his screen. A screen that never reports (an old
-- client) gets the server's own clock instead (FALLBACK_MINUTE seconds a minute).
-- Looks only: nothing here changes a match, coins or a save. Nothing a client sends reaches the match.
local LP = {}

LP.RANGE = 150 -- studs from the pitch centre: players nearer than this get the match (grounds are 220 apart)
LP.TICK = 0.3 -- seconds between updates to watchers (about 3 a second at most)
LP.REPORT_GAP = 0.12 -- the playing player's minute reports: at most one per this many seconds
LP.FALLBACK_MINUTE = 1.2 -- seconds a match minute, for a screen that never reports its minute
-- TICKETS: a player v player match (DuelServer) goes only to those with a ticket, wherever they stand
LP.DUEL_IDLE = 45 -- seconds without a new minute from a player's screen before the pitch stops waiting for it (a shot takes up to 32)
LP.DUEL_END = 6 -- seconds after both screens reach 90 before the final score is sent (the last shot is still being shown)
LP.DUEL_STAY = 25 -- seconds the ticket holders stay after full time
LP.KINDS = { goal = true, save = true, miss = true, sub = true, halftime = true, card = true, extratime = true, extrahalf = true, pens = true } -- (card: reds only)

-- only what the pitch needs from an event (no commentary)
function LP.slimEvent(e)
	if type(e) ~= "table" or not LP.KINDS[e.kind] or e.kind == "card" and e.card ~= "red" then return nil end
	return { kind = e.kind, minute = tonumber(e.minute) or 0, side = e.side, shooter = e.shooter, passer = e.passer,
		who = e.who, on = e.on, off = e.off,
		post = (e.kind == "save" or e.kind == "miss") and type(e.text) == "string" and e.text:find("post") ~= nil or nil }
end
function LP.slimEvents(list, from)
	local out = {}
	for i = from or 1, #(list or {}) do
		local e = LP.slimEvent(list[i])
		if e then table.insert(out, e) end
	end
	return out
end
local function slimXI(xi)
	local out = {}
	for i, p in ipairs(xi or {}) do
		out[i] = { name = p.name, line = p.line, look = p.look, shirtNumber = p.shirtNumber }
	end
	return out
end
-- the teams as the match screen's payload has them (kits, badges, the starting elevens)
function LP.slimInfo(out)
	return { home = out.home, away = out.away, weather = out.weather,
		homeKit = out.homeKit, awayKit = out.awayKit, homeKeeperKit = out.homeKeeperKit, awayKeeperKit = out.awayKeeperKit,
		homeCrest = out.homeCrest, awayCrest = type(out.awayCrest) == "table" and out.awayCrest or nil,
		topScorers = type(out.topScorers) == "table" and out.topScorers or nil, -- (their red trail)
		homeXI = slimXI(out.homeXI), awayXI = slimXI(out.awayXI) }
end

-- ctx = { Players, remotes (Folder), groundOf(player) -> origin Vector3, turned bool (nil = no ground),
--         celebOf(player) -> picked celebration key, now = os.clock (tests), every = function(secs, f) (tests) }
function LP.start(ctx)
	local Players = ctx.Players
	local now = ctx.now or os.clock
	local event = Instance.new("RemoteEvent")
	event.Name = "LivePitch"
	event.Parent = ctx.remotes
	local matches = {} -- player -> { live, info, events (all, slimmed), played, shown, reported, ended, watchers }

	local function rootOf(p)
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		return r and r.Position
	end
	local function near(p, m)
		if m.tickets then return m.tickets[p] == true end -- player v player: ticket holders only
		if p == m.player then return true end -- the player himself (WATCH ON PITCH), wherever he stands
		local at = rootOf(p)
		return at ~= nil and (at - m.origin).Magnitude <= LP.RANGE
	end
	local function startPacket(m)
		return { t = "start", id = m.id or m.player.UserId, ground = m.player.UserId, ticket = m.tickets ~= nil or nil, hold = m.hold, info = m.info, origin = m.origin, turn = m.turn, celeb = m.celeb, his = m.his,
			minute = m.shown, events = m.events, ended = m.ended, final = m.final, stopAt = m.stopAt, last = m.last }
	end
	local function send(m)
		for p, w in pairs(m.watchers) do
			if p.Parent ~= Players then m.watchers[p] = nil end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local w = m.watchers[p]
			if near(p, m) then
				if not w then
					m.watchers[p] = { events = #m.events, minute = m.shown, ended = m.ended, stopAt = m.stopAt, hold = m.hold }
					event:FireClient(p, startPacket(m))
				elseif w.events < #m.events or w.minute ~= m.shown or w.ended ~= m.ended or w.stopAt ~= m.stopAt or w.hold ~= m.hold then
					local fresh = {}
					for i = w.events + 1, #m.events do table.insert(fresh, m.events[i]) end
					w.events, w.minute, w.ended, w.stopAt, w.hold = #m.events, m.shown, m.ended, m.stopAt, m.hold
					event:FireClient(p, { t = m.ended and "end" or "tick", id = m.id or m.player.UserId, minute = m.shown,
						events = fresh, final = m.final, stopAt = m.stopAt, hold = m.hold, last = m.last })
				end
			elseif w then
				m.watchers[p] = nil
				event:FireClient(p, { t = "stop", id = m.id or m.player.UserId })
			end
		end
	end

	local hook = {}
	------------------------------------------------------------
	-- TICKETS (Mark: "watch other players' matches ... by buying a ticket"): a match between two players, for
	-- ticket holders only. DuelServer sells the tickets and hands over each part it plays; that is ahead of the
	-- players' screens, so it waits here in m.hidden, and an event is sent only once BOTH screens have gone past
	-- its minute. Choices, spots and dives are never handed on at all (slimEvent keeps only who and what).
	-- key = DuelServer's match table.
	------------------------------------------------------------
	local duels = {} -- key -> m (as in matches, plus tickets, hidden, reports, heard, over, wait)
	hook.duels = duels
	function hook.duelClose(key)
		local m = duels[key]
		if not m then return end
		duels[key] = nil
		for p in pairs(m.watchers) do
			if p.Parent == Players then event:FireClient(p, { t = "stop", id = m.id }) end
		end
	end
	-- out = the ground owner's first look at the match (he's "home" on his own pitch). true = it can be watched
	function hook.duelStart(key, owner, visitor, out)
		local origin, turned = ctx.groundOf(owner)
		if not origin or type(out) ~= "table" then return false end
		for other, d in pairs(duels) do
			d.reports[owner], d.reports[visitor] = nil, nil -- their screens have moved on
			if d.player == owner then hook.duelClose(other) end
		end
		local was = matches[owner] -- his last match, still on the pitch after full time
		if was then
			for p in pairs(was.watchers) do
				if p.Parent == Players then event:FireClient(p, { t = "stop", id = owner.UserId }) end
			end
			matches[owner] = nil
		end
		duels[key] = { id = -owner.UserId, player = owner, info = LP.slimInfo(out), origin = origin, turn = turned == true,
			celeb = ctx.celebOf and ctx.celebOf(owner) or nil, his = ctx.ownCelebsOf and ctx.ownCelebsOf(owner) or nil,
			events = {}, hidden = {}, raw = 0, played = 0, shown = 0, over = false, watchers = {}, tickets = {},
			reports = { [owner] = 0, [visitor] = 0 }, heard = { [owner] = now(), [visitor] = now() } }
		return true
	end
	-- what may be shown by now
	local function release(m)
		local t = now()
		local full = m.last or 90 -- (120 for a cup tie with extra time)
		local low, last = nil, 0
		for p, at in pairs(m.reports) do
			if p.Parent == Players and not (at < full and t - m.heard[p] > LP.DUEL_IDLE) then
				low = math.min(low or full, at)
				last = math.max(last, m.heard[p])
			end
		end
		local upTo
		if not low then
			upTo = m.over and m.shown + 1 or m.shown -- nobody's screen is left to wait for: once it's over, the rest a minute at a time
		elseif m.over and low >= full and t - last >= LP.DUEL_END then
			upTo = full
		else
			upTo = low - 1
		end
		m.shown = math.max(m.shown, upTo)
		while m.hidden[1] and m.hidden[1].minute <= m.shown do
			table.insert(m.events, table.remove(m.hidden, 1))
		end
		m.hold = not m.over and (low == nil or low >= m.played) and m.wait or nil
		if m.over and m.shown >= full and not m.ended then
			m.ended = true
			m.final = m.result
			m.endedAt = t
		end
	end
	-- after each part: every event so far (the owner's way round), the minute, why it's stopped ("choice", "half"
	-- or nil), and the final score { home, away } once it's all played
	function hook.duelStep(key, events, minute, wait, final, last)
		local m = duels[key]
		if not m or m.over then return end
		m.last = last
		for _, e in ipairs(LP.slimEvents(events, m.raw + 1)) do table.insert(m.hidden, e) end
		m.raw = #events
		minute = tonumber(minute) or m.played
		m.played = math.max(m.played, minute)
		m.wait = wait
		if final then
			m.over = true
			m.played = last or 90
			m.result = final
			for p in pairs(m.heard) do m.heard[p] = now() end
		end
	end
	-- a ticket holder takes his place: true if the match is there to be watched
	function hook.admit(key, player)
		local m = duels[key]
		if not m or m.ended or m.reports[player] or m.player.Parent ~= Players then return false end
		if ctx.stream then pcall(ctx.stream, player, m.origin) end -- (the ground may be a long way from him)
		m.tickets[player] = true
		send(m)
		return m.watchers[player] ~= nil
	end
	-- he's leaving his place, or his own match is starting
	function hook.leaveSeat(player)
		for _, m in pairs(duels) do
			if m.tickets[player] then
				m.tickets[player] = nil
				send(m)
			end
		end
	end
	local function duelReport(player, minute) -- true: it was about a match between two players
		if matches[player] and not matches[player].ended then return false end
		for _, m in pairs(duels) do
			local at = m.reports[player]
			if at then
				minute = math.clamp(math.floor(minute), 0, m.played)
				if minute > at then
					m.reports[player] = minute
					m.heard[player] = now()
				end
				return true
			end
		end
		return false
	end
	local function duelTick()
		local t = now()
		for key, m in pairs(duels) do
			if m.player.Parent ~= Players or (m.ended and t - m.endedAt > LP.DUEL_STAY) then
				hook.duelClose(key)
			else
				for p in pairs(m.tickets) do
					if p.Parent ~= Players then m.tickets[p] = nil end
				end
				release(m)
				send(m)
			end
		end
	end
	-- StickerServer's respond(): after every step of a normal match. out = the match screen's payload,
	-- final = full time (paid), live = profile.live (a new table = a new match)
	function hook.step(player, out, final, live)
		if type(out) ~= "table" then return end
		local m = matches[player]
		if not m or m.live ~= live then
			hook.leaveSeat(player) -- he was watching someone else's
			for key, d in pairs(duels) do
				d.reports[player] = nil -- (his screen has moved on from his last one against another player)
				if d.player == player then hook.duelClose(key) end -- ...and his pitch is needed
			end
			local origin, turned = ctx.groundOf(player)
			if not origin then return end
			m = { player = player, live = live, info = LP.slimInfo(out), origin = origin, turn = turned == true,
				celeb = ctx.celebOf and ctx.celebOf(player) or nil, his = ctx.ownCelebsOf and ctx.ownCelebsOf(player) or nil, events = {}, raw = 0, played = 0, shown = 0,
				reported = false, lastReport = 0, started = now(), watchers = {} }
			matches[player] = m
		end
		local events = out.events or {}
		for _, e in ipairs(LP.slimEvents(events, m.raw + 1)) do table.insert(m.events, e) end
		m.raw = #events
		m.played = math.max(m.played, tonumber(out.minute) or 0)
		local pending = type(out.pendingShot) == "table" and tonumber(out.pendingShot.minute) or nil
		m.stopAt = pending
		m.last = tonumber(out.last) -- 120: a cup tie in extra time
		if final then
			m.ended = true
			m.played = m.last or 90
			m.final = { tonumber(out.homeGoals) or 0, tonumber(out.awayGoals) or 0 }
			if type(out.cupPens) == "table" then -- "4-3", for the sign
				local n = {}
				for i, kicks in ipairs({ out.cupPens.mine, out.cupPens.theirs }) do
					n[i] = 0
					for _, k in ipairs(kicks) do if k then n[i] += 1 end end
				end
				m.final[3] = n[1] .. "-" .. n[2]
			end
			m.shown = math.max(m.shown, m.reported and m.shown or m.last or 90)
			m.endedAt = now()
		end
		send(m)
	end
	-- the playing player's screen: the minute it shows now (only ever forwards, never past what's played)
	function hook.report(player, minute)
		local m = matches[player]
		minute = tonumber(minute)
		if minute and minute == minute and duelReport(player, minute) then return end
		if not m or not minute or minute ~= minute then return end
		local t = now()
		if t - m.lastReport < LP.REPORT_GAP then return end
		m.lastReport = t
		m.reported = true
		minute = math.clamp(math.floor(minute), 0, m.ended and (m.last or 90) or m.played)
		if minute > m.shown then m.shown = minute end
	end
	-- every TICK: the clock for screens that don't report, watchers coming and going, finished matches
	function hook.tick()
		local t = now()
		for player, m in pairs(matches) do
			if player.Parent ~= Players or (m.ended and t - (m.endedAt or t) > 60) then
				-- he left (or full time a minute ago): stop everyone's pitch
				for p in pairs(m.watchers) do
					if p.Parent == Players then event:FireClient(p, { t = "stop", id = player.UserId }) end
				end
				matches[player] = nil
			else
				if ctx.liveOf and not m.ended and ctx.liveOf(player) ~= m.live then
					-- finished without a step (left at half time, a new match, the 240 s rule): full time as it stands
					m.ended = true
					m.played = m.last or 90
					m.endedAt = t
					m.final = ctx.finalOf and ctx.finalOf(player) or nil
				end
				if m.ended and m.shown < (m.last or 90) and (not m.reported or t - m.lastReport > 5) then
					m.shown = math.min(m.last or 90, m.shown + 3) -- his screen stopped reporting: the pitch catches up
				elseif not m.reported and m.shown < m.played and t - m.started >= (m.shown + 1) * LP.FALLBACK_MINUTE then
					m.shown += 1
				end
				send(m)
			end
		end
		duelTick()
	end
	event.OnServerEvent:Connect(function(player, kind, value)
		if kind == "minute" then hook.report(player, value) end
	end)
	if ctx.every then
		ctx.every(LP.TICK, hook.tick)
	else
		task.spawn(function()
			while true do
				task.wait(LP.TICK)
				local ok, err = pcall(hook.tick)
				if not ok then warn("[LivePitch] " .. tostring(err)) end
			end
		end)
	end
	hook.matches = matches
	return hook
end

return LP
