-- FEEDBACK button: src/FeedbackServer.lua with in-memory DataStore, TextService and Roblox mocks.
local checks = 0
local function ok(cond, msg) assert(cond, msg) checks += 1 end
Instance = { new = function(kind) return { ClassName = kind } end }
warn = function() end
local function copy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = copy(x) end
	return t
end
local function makeStore()
	local s = { data = {}, failUpdate = false, failGet = false }
	function s:GetAsync(k) if self.failGet then error("read failed") end return copy(self.data[k]) end
	function s:UpdateAsync(k, fn)
		if self.failUpdate then error("write failed") end
		local nv = fn(copy(self.data[k]))
		if nv ~= nil then self.data[k] = copy(nv) end
		return nv
	end
	return s
end
local filterFails = false
local TextService = { FilterStringAsync = function(_, text, from)
	if filterFails then error("filter down") end
	return { GetNonChatStringForUserAsync = function(_, viewer) return "[" .. tostring(viewer) .. "]" .. text end }
end }
local guid = 0
local HttpService = { GenerateGUID = function() guid += 1 return "id-" .. guid end }
local T = 1797206400 + 3600
local function start(opts)
	local M = dofile("FeedbackServer.lua")
	local store = makeStore()
	local remotes = {}
	local api = M.start({
		Players = nil, remotes = remotes, TextService = TextService, HttpService = HttpService,
		DataStoreService = (not opts.noStore) and { GetDataStore = function(_, name) assert(name == "Feedback_v1") return store end } or nil,
		isStudio = opts.studio == true, creatorId = opts.creator or 0, version = 107,
		info = function(p) return { club = p.club, level = 4 } end,
		now = function() return T end,
	})
	return M, api, store
end
local kid = { UserId = 111, DisplayName = "Kiddo", Name = "kiddo", club = "Kiddo FC" }
local kid2 = { UserId = 222, DisplayName = "Bro", Name = "bro", club = "Bro United" }
local mark = { UserId = 8083398768, DisplayName = "Mark", Name = "mark", club = "Mark FC" }
local creator = { UserId = 999, DisplayName = "Owner", Name = "owner", club = "Own FC" }

local M, api, store = start({ creator = 999 })
ok(api.remote and api.remote.Name == "Feedback" and api.remote.ClassName == "RemoteFunction", "remote made")
local function send(p, kind, text, screen) return api.invoke(p, { action = "send", kind = kind, text = text, screen = screen }) end
-- kinds
ok(not send(kid, "moan", "hello there").ok, "unknown kind refused")
ok(not send(kid, nil, "hello there").ok, "no kind refused")
ok(not api.invoke(kid, "junk").ok and not api.invoke(kid, { action = "hack" }).ok, "rubbish refused")
-- lengths
ok(send(kid, "idea", "  hi  ").message == M.MESSAGES.short, "2 letters refused")
ok(send(kid, "idea", string.rep("a", 301)).message == M.MESSAGES.long, "301 refused")
ok(store.data.inbox == nil, "nothing saved yet")
local r = send(kid, "idea", "   More goals please!  ", "MARKET!!")
ok(r.ok and r.message == "Thanks! Sent to the boss.", "sent")
local e = store.data.inbox.entries[1]
ok(e.text == "More goals please!" and e.kind == "idea" and e.userId == 111 and e.name == "Kiddo" and e.club == "Kiddo FC", "entry raw text and who")
ok(e.screen == "MARKET" and e.level == 4 and e.version == 107 and e.t == T and e.done == false and e.id == "id-1", "entry extras")
for k, v in pairs(e) do ok(type(v) == "string" or type(v) == "number" or type(v) == "boolean", "plain JSON field " .. k) end
-- rate limit
ok(send(kid, "want", "another one").message == M.MESSAGES.wait, "60 s wait")
T += 59
ok(not send(kid, "want", "another one").ok, "59 s still waiting")
ok(send(kid2, "bug", "the ball is square").ok, "other player not blocked")
T += 1
ok(send(kid, "want", string.rep("é", 300)).ok, "60 s later, 300 letters ok (utf8)")
-- failed save doesn't use up the minute
T += 61
store.failUpdate = true
ok(send(kid, "bug", "it broke").message == M.MESSAGES.failed, "failed save message")
store.failUpdate = false
ok(send(kid, "bug", "it broke").ok, "retry straight after a failure is fine")
-- day cap: 20 a UTC day
for i = 4, 20 do T += 61 ok(send(kid, "idea", "idea number " .. i).ok, "send " .. i) end
T += 61
ok(send(kid, "idea", "number 21").message == M.MESSAGES.day, "21st refused")
T = (math.floor(T / 86400) + 1) * 86400 + 5
ok(send(kid, "idea", "new day").ok, "new UTC day ok")
-- day cap from the store (another server): fresh module, same store
local M2 = dofile("FeedbackServer.lua")
local api2 = M2.start({ remotes = {}, TextService = TextService, HttpService = HttpService,
	DataStoreService = { GetDataStore = function() return store end }, now = function() return T + 61 end })
ok(api2.invoke(kid, { action = "send", kind = "idea", text = "hop servers" }).ok, "2nd of the day on another server ok")
-- newest 300 kept
for i = 1, 320 do
	T += 1
	ok(send({ UserId = 5000 + i, DisplayName = "P" .. i }, "idea", "note " .. i).ok, "many players")
end
local list = store.data.inbox.entries
ok(#list == 300 and list[1].text == "note 320" and list[300].text == "note 21", "newest 300 kept, newest first")
-- inbox: owner only
ok(not api.invoke(kid, { action = "inbox" }).ok, "kid can't read inbox")
ok(not api.invoke(kid, { action = "done", id = list[1].id }).ok, "kid can't mark done")
local ib = api.invoke(mark, { action = "inbox" })
ok(ib.ok and #ib.entries == M.SHOW and ib.open == 300 and ib.total == 300, "Mark reads the inbox")
ok(ib.entries[1].text == "[8083398768]note 320", "text filtered for the viewer")
ok(api.invoke(creator, { action = "inbox" }).ok, "game creator reads it")
-- done flag
local id = ib.entries[1].id
ok(api.invoke(mark, { action = "done", id = id }).ok, "marked done")
ok(store.data.inbox.entries[1].done == true, "done saved")
ib = api.invoke(mark, { action = "inbox" })
ok(ib.entries[1].id ~= id and ib.open == 299, "done hidden by default")
ib = api.invoke(mark, { action = "inbox", showDone = true })
ok(ib.entries[1].id == id and ib.entries[1].done == true, "SHOW DONE shows it")
ok(api.invoke(mark, { action = "done", id = id, done = false }).ok and store.data.inbox.entries[1].done == false, "undo")
ok(not api.invoke(mark, { action = "done", id = "nope" }).ok, "unknown id")
-- filter failure
filterFails = true
local _, apiF, storeF = start({})
apiF.invoke(kid, { action = "send", kind = "bug", text = "filter me" })
ib = apiF.invoke(mark, { action = "inbox" })
ok(ib.ok and ib.entries[1].text == "(couldn't show this one)", "failed filter hidden")
filterFails = false
-- read failure
storeF.failGet = true
ok(not apiF.invoke(mark, { action = "inbox" }).ok, "read failure")
-- Studio without API access
local MS, apiS = start({ studio = true, noStore = true })
ok(apiS.invoke(kid, { action = "send", kind = "idea", text = "studio test" }).message == "Feedback can't be saved in Studio.", "Studio message (no store)")
local _, apiS2, storeS2 = start({ studio = true })
storeS2.failUpdate = true
ok(apiS2.invoke(kid, { action = "send", kind = "idea", text = "studio test" }).message == "Feedback can't be saved in Studio.", "Studio message (store fails)")
-- nothing paid: the module never touches coins or profiles
local src = io.open("FeedbackServer.lua"):read("*a")
ok(not src:find("coins") and not src:find("profiles"), "no rewards for sending")
print("feedback: " .. checks .. " checks passed")
