-- FeedbackServer: the FEEDBACK button's server side (ModuleScript in ServerScriptService, named exactly
-- "FeedbackServer"). StickerServer starts it with FeedbackServer.start(ctx); missing = no feedback.
-- Players send an IDEA, an I WANT... or a SOMETHING'S BROKEN note (3-300 letters). Nothing is paid for
-- sending, so it can't be farmed. One a minute and 20 a UTC day per player.
-- Saved RAW in the DataStore "Feedback_v1", key "inbox": { entries = { newest first, at most 300 } }.
-- Each entry is plain JSON (no Roblox types), so the builder can read it through Open Cloud:
-- { id, userId, name, club, kind, text, screen, level, version, t, done }.
-- Only the game's owner (game.CreatorId for a user-owned game, and Mark) can read the inbox in game,
-- and every text is put through Roblox's filter for the person reading it before it's shown.
local M = {}

M.STORE = "Feedback_v1"
M.KEY = "inbox"
M.KEEP = 300 -- newest entries kept in the store
M.PER_USER_KEEP = 10 -- newest notes kept per player, so one player (or a few) can't push everyone else's out
M.MIN, M.MAX = 3, 300 -- letters in a note, after trimming
M.GAP = 60 -- seconds between two sends by one player
M.PER_DAY = 20 -- sends a UTC day by one player
M.SHOW = 60 -- entries sent to the inbox screen at once
M.KINDS = { idea = true, want = true, bug = true }
M.OWNERS = { [8083398768] = true } -- Mark (game.CreatorId is added at start)
M.HIDDEN = "(couldn't show this one)"
M.MESSAGES = {
	thanks = "Thanks! Sent to the boss.",
	kind = "Pick IDEA, I WANT... or SOMETHING'S BROKEN first.",
	short = "Type a bit more (at least 3 letters).",
	long = "That's too long: 300 letters at most.",
	wait = "Thanks! One message a minute: try again in a moment.",
	day = "That's 20 messages today: thank you! Send more tomorrow.",
	studio = "Feedback can't be saved in Studio.",
	failed = "Couldn't send it just now. Please try again later.",
	busy = "Sending... one moment.",
	owner = "Only the boss can read the inbox.",
	read = "Couldn't open the inbox just now. Try again later.",
}

local function dayOf(t)
	return math.floor(t / 86400)
end

-- the note as it will be saved: no control characters, trimmed. Returns text or nil, reason.
function M.clean(text)
	if type(text) ~= "string" then return nil, "short" end
	text = text:gsub("\r\n", "\n"):gsub("[%z\1-\9\11-\31\127]", " ")
	text = text:match("^%s*(.-)%s*$") or ""
	local n = utf8.len(text)
	if not n then return nil, "short" end -- not proper text
	if n < M.MIN then return nil, "short" end
	if n > M.MAX then return nil, "long" end
	return text
end

local function cutText(s, most) -- at most this many bytes, never half a letter (half a letter can't be saved or sent)
	if type(s) ~= "string" or not utf8.len(s) then return "?" end
	if #s <= most then return s end
	while most > 0 and s:byte(most + 1) >= 0x80 and s:byte(most + 1) < 0xC0 do most -= 1 end
	return s:sub(1, most)
end

-- the screen name the client says it was on: letters, numbers and spaces only, short
function M.screenName(s)
	if type(s) ~= "string" then return "" end
	return (s:gsub("[^%w _]", "")):sub(1, 20)
end

-- ctx: Players, remotes (Folder), DataStoreService (or nil), TextService, HttpService, isStudio,
-- creatorId (game.CreatorId for a user-owned game, else 0), version (game.PlaceVersion),
-- info(player) -> { club, level } or nil, now() (os.time; tests swap it).
function M.start(ctx)
	local now = ctx.now or os.time
	local owners = table.clone(M.OWNERS)
	if type(ctx.creatorId) == "number" and ctx.creatorId > 0 then owners[ctx.creatorId] = true end

	local store
	if ctx.DataStoreService then
		local ok, s = pcall(function() return ctx.DataStoreService:GetDataStore(M.STORE) end)
		if ok then store = s end
	end

	local sent = {} -- userId -> { last = time of the last saved send, day, count }
	local busy = {} -- userId -> true while a send or read is going on
	local shown = {} -- entry id .. ":" .. viewer -> filtered text (a note never changes)

	local api = { owners = owners, sent = sent }

	function api.isOwner(player)
		return player ~= nil and owners[player.UserId] == true
	end

	local function failMessage()
		return ctx.isStudio and M.MESSAGES.studio or M.MESSAGES.failed
	end

	function api.send(player, req)
		local kind = type(req.kind) == "string" and req.kind or ""
		if not M.KINDS[kind] then return { ok = false, message = M.MESSAGES.kind } end
		local text, why = M.clean(req.text)
		if not text then return { ok = false, message = M.MESSAGES[why] } end
		local uid = player.UserId
		local t = now()
		local mine = sent[uid]
		if mine and mine.day ~= dayOf(t) then
			mine.day, mine.count = dayOf(t), 0
		end
		if mine and mine.count >= M.PER_DAY then return { ok = false, message = M.MESSAGES.day } end
		if mine and t - mine.last < M.GAP then return { ok = false, message = M.MESSAGES.wait } end
		if not store then return { ok = false, message = failMessage() } end
		if busy[uid] then return { ok = false, message = M.MESSAGES.busy } end

		local info = {}
		if ctx.info then
			local ok, got = pcall(ctx.info, player)
			if ok and type(got) == "table" then info = got end
		end
		local idOk, id = pcall(function() return ctx.HttpService:GenerateGUID(false) end)
		local entry = {
			id = idOk and tostring(id) or (tostring(uid) .. "-" .. tostring(t)),
			userId = uid,
			name = cutText(tostring(player.DisplayName or player.Name or ""), 40),
			club = type(info.club) == "string" and cutText(info.club, 40) or "",
			kind = kind,
			text = text,
			screen = M.screenName(req.screen),
			level = math.floor(tonumber(info.level) or 0),
			version = math.floor(tonumber(ctx.version) or 0),
			t = t,
			done = false,
		}
		local refused -- set inside the transform: this player hit the gap or the day cap on another server
		busy[uid] = true
		local ok = pcall(function()
			store:UpdateAsync(M.KEY, function(old)
				refused = nil -- UpdateAsync may run this more than once
				local list = type(old) == "table" and type(old.entries) == "table" and old.entries or {}
				local today = 0
				for _, e in ipairs(list) do
					if type(e) == "table" and e.userId == uid and type(e.t) == "number" then
						if t - e.t < M.GAP then refused = "wait" end
						if dayOf(e.t) == dayOf(t) then today += 1 end
					end
				end
				if today >= M.PER_DAY then refused = "day" end
				if refused then return nil end -- nil = leave the store as it is
				table.insert(list, 1, entry)
				-- no one player can fill the inbox: keep only their newest few (exploit fix, 20 Dec)
				local mineKept = 0
				for i = #list, 1, -1 do
					local e = list[i]
					if type(e) == "table" and e.userId == uid then mineKept += 1 end
				end
				for i = #list, 1, -1 do
					if mineKept <= M.PER_USER_KEEP then break end
					local e = list[i]
					if type(e) == "table" and e.userId == uid then table.remove(list, i); mineKept -= 1 end
				end
				while #list > M.KEEP do table.remove(list) end
				return { entries = list }
			end)
		end)
		busy[uid] = nil
		if not ok then return { ok = false, message = failMessage() } end -- the minute isn't used up
		if refused then return { ok = false, message = M.MESSAGES[refused] } end
		mine = sent[uid] or { day = dayOf(t), count = 0 }
		if mine.day ~= dayOf(t) then mine.day, mine.count = dayOf(t), 0 end
		mine.last = t
		mine.count += 1
		sent[uid] = mine
		return { ok = true, message = M.MESSAGES.thanks }
	end

	-- one note's text, filtered for the person reading it (Roblox's rule for showing one user's text to another)
	local function filtered(entry, viewer)
		local key = tostring(entry.id) .. ":" .. tostring(viewer)
		if shown[key] then return shown[key] end
		local ok, out = pcall(function()
			local result = ctx.TextService:FilterStringAsync(tostring(entry.text or ""), tonumber(entry.userId) or 0)
			return result:GetNonChatStringForUserAsync(viewer)
		end)
		if ok and type(out) == "string" then
			shown[key] = out
			return out
		end
		return M.HIDDEN
	end

	function api.inbox(player, req)
		if not api.isOwner(player) then return { ok = false, message = M.MESSAGES.owner } end
		if not store then return { ok = false, message = failMessage() } end
		local ok, data = pcall(function() return store:GetAsync(M.KEY) end)
		if not ok then return { ok = false, message = ctx.isStudio and M.MESSAGES.studio or M.MESSAGES.read } end
		local list = type(data) == "table" and type(data.entries) == "table" and data.entries or {}
		local showDone = req.showDone == true
		local out, open = {}, 0
		for _, e in ipairs(list) do
			if type(e) == "table" then
				if not e.done then open += 1 end
				if (showDone or not e.done) and #out < M.SHOW then
					table.insert(out, {
						id = tostring(e.id), kind = M.KINDS[e.kind] and e.kind or "idea",
						name = tostring(e.name or ""), club = tostring(e.club or ""),
						screen = tostring(e.screen or ""), level = tonumber(e.level) or 0,
						version = tonumber(e.version) or 0, t = tonumber(e.t) or 0, done = e.done == true,
						text = filtered(e, player.UserId),
					})
				end
			end
		end
		return { ok = true, entries = out, open = open, total = #list, showDone = showDone }
	end

	function api.done(player, req)
		if not api.isOwner(player) then return { ok = false, message = M.MESSAGES.owner } end
		if not store then return { ok = false, message = failMessage() } end
		local id = tostring(req.id or "")
		local flag = req.done ~= false
		local found = false
		local ok = pcall(function()
			store:UpdateAsync(M.KEY, function(old)
				found = false
				local list = type(old) == "table" and type(old.entries) == "table" and old.entries or nil
				if not list then return nil end
				for _, e in ipairs(list) do
					if type(e) == "table" and tostring(e.id) == id then
						e.done = flag
						found = true
					end
				end
				if not found then return nil end
				return { entries = list }
			end)
		end)
		if not ok then return { ok = false, message = failMessage() } end
		if not found then return { ok = false, message = "That one's gone (only the newest 300 are kept)." } end
		return { ok = true, message = flag and "Marked done." or "Back in the inbox." }
	end

	function api.invoke(player, req)
		if type(req) ~= "table" then return { ok = false, message = M.MESSAGES.failed } end
		local fn = (req.action == "send" and api.send) or (req.action == "inbox" and api.inbox) or (req.action == "done" and api.done)
		if not fn then return { ok = false, message = M.MESSAGES.failed } end
		local uid = player.UserId
		if req.action ~= "send" then
			if busy[uid] then return { ok = false, message = M.MESSAGES.busy } end
			busy[uid] = true
		end
		local ok, out = pcall(fn, player, req)
		if req.action ~= "send" then busy[uid] = nil end
		if not ok then
			warn("[Feedback] " .. tostring(out))
			return { ok = false, message = M.MESSAGES.failed }
		end
		return out
	end

	local remote = Instance.new("RemoteFunction")
	remote.Name = "Feedback"
	remote.OnServerInvoke = api.invoke
	remote.Parent = ctx.remotes
	api.remote = remote

	if ctx.Players and ctx.Players.PlayerRemoving then
		ctx.Players.PlayerRemoving:Connect(function(player)
			busy[player.UserId] = nil -- the send counts stay, so leaving and rejoining doesn't reset them
		end)
	end
	return api
end

return M
