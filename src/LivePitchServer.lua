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
LP.KINDS = { goal = true, save = true, miss = true, sub = true, halftime = true }

-- only what the pitch needs from an event (no commentary)
function LP.slimEvent(e)
	if type(e) ~= "table" or not LP.KINDS[e.kind] then return nil end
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
		if p == m.player then return true end -- the player himself (WATCH ON PITCH), wherever he stands
		local at = rootOf(p)
		return at ~= nil and (at - m.origin).Magnitude <= LP.RANGE
	end
	local function startPacket(m)
		return { t = "start", id = m.player.UserId, info = m.info, origin = m.origin, turn = m.turn, celeb = m.celeb, his = m.his,
			minute = m.shown, events = m.events, ended = m.ended, final = m.final, stopAt = m.stopAt }
	end
	local function send(m)
		for p, w in pairs(m.watchers) do
			if p.Parent ~= Players then m.watchers[p] = nil end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local w = m.watchers[p]
			if near(p, m) then
				if not w then
					m.watchers[p] = { events = #m.events, minute = m.shown, ended = m.ended, stopAt = m.stopAt }
					event:FireClient(p, startPacket(m))
				elseif w.events < #m.events or w.minute ~= m.shown or w.ended ~= m.ended or w.stopAt ~= m.stopAt then
					local fresh = {}
					for i = w.events + 1, #m.events do table.insert(fresh, m.events[i]) end
					w.events, w.minute, w.ended, w.stopAt = #m.events, m.shown, m.ended, m.stopAt
					event:FireClient(p, { t = m.ended and "end" or "tick", id = m.player.UserId, minute = m.shown,
						events = fresh, final = m.final, stopAt = m.stopAt })
				end
			elseif w then
				m.watchers[p] = nil
				event:FireClient(p, { t = "stop", id = m.player.UserId })
			end
		end
	end

	local hook = {}
	-- StickerServer's respond(): after every step of a normal match. out = the match screen's payload,
	-- final = full time (paid), live = profile.live (a new table = a new match)
	function hook.step(player, out, final, live)
		if type(out) ~= "table" then return end
		local m = matches[player]
		if not m or m.live ~= live then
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
		if final then
			m.ended = true
			m.played = 90
			m.final = { tonumber(out.homeGoals) or 0, tonumber(out.awayGoals) or 0 }
			m.shown = math.max(m.shown, m.reported and m.shown or 90)
			m.endedAt = now()
		end
		send(m)
	end
	-- the playing player's screen: the minute it shows now (only ever forwards, never past what's played)
	function hook.report(player, minute)
		local m = matches[player]
		minute = tonumber(minute)
		if not m or not minute or minute ~= minute then return end
		local t = now()
		if t - m.lastReport < LP.REPORT_GAP then return end
		m.lastReport = t
		m.reported = true
		minute = math.clamp(math.floor(minute), 0, m.ended and 90 or m.played)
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
					m.played = 90
					m.endedAt = t
					m.final = ctx.finalOf and ctx.finalOf(player) or nil
				end
				if m.ended and m.shown < 90 and (not m.reported or t - m.lastReport > 5) then
					m.shown = math.min(90, m.shown + 3) -- his screen stopped reporting: the pitch catches up
				elseif not m.reported and m.shown < m.played and t - m.started >= (m.shown + 1) * LP.FALLBACK_MINUTE then
					m.shown += 1
				end
				send(m)
			end
		end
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
