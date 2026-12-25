-- LOOKS SHOP on the server: buying (Robux developer products, once per PurchaseId, only after
-- the save works), what's in use, TRY, your own words (filtered), the stadium makeover at your
-- ground, goal effects, kick-off shows, boots on your avatar and your card frame.
-- ModuleScript named exactly `LooksServer` in ServerScriptService. StickerServer starts it
-- with LooksServer.start(ctx) and asks LooksServer.receipt(receipt) first in ProcessReceipt.
-- LOOKS ONLY: nothing here touches coins, packs, stickers, stats, XP or the team. The one
-- thing that isn't a look is a ground level bought with Robux, which is looks only too now
-- that gate money is gone (and never counts for an achievement that pays coins).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local TextService = game:GetService("TextService")

local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
local Looks = require(ReplicatedStorage:WaitForChild("Looks"))
local World -- LooksWorld (missing = no makeover drawn; buying still works)
do
	local m = script.Parent and script.Parent:FindFirstChild("LooksWorld")
	local ok, mod = pcall(function() return m and require(m) end)
	if ok and type(mod) == "table" then World = mod end
end

local LooksServer = {}
local ctx -- from StickerServer: profiles, save, rebuild, isTester, notice, remotes, upgrades
local PRODUCTS = {}
local trials = {} -- player -> { key, token }
local last = {} -- player -> { try, pick, words } os.clock of the last one
local shown = {} -- player -> { ads, stand } words that passed Roblox's filter
local changed -- RemoteEvent LooksChanged: the screen redraws when something arrives

local TRY_GAP, PICK_GAP, WORDS_GAP = 8, 0.4, 60
local TRY_AGAIN = 600 -- seconds before the same look can be tried again (exploit fix, 20 Dec)

local function copy(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in pairs(t) do o[k] = copy(v) end
	return o
end

local function upgradeDef(id)
	for _, u in ipairs(ctx.upgrades) do
		if u.id == id then return u end
	end
end

-- The profile's looks, tidied once per session (saved as profile.looks).
function LooksServer.get(profile)
	if not profile.looksClean then
		profile.looks = Looks.clean(profile.looks, Data)
		profile.looksClean = true
	end
	return profile.looks
end

local function tester(player)
	return ctx.isTester(player) == true
end

local function stand(words)
	if not words then return nil end
	words = words:gsub("^[Tt][Hh][Ee] ", "")
	if not words:lower():find("stand") then words ..= " Stand" end
	return "The " .. words
end

local function legendName(profile)
	local best, name
	for key, rec in pairs(profile.collection or {}) do
		local e = Data.BY_KEY[key]
		if e and e.edition == "LEGEND" and type(rec) == "table" and (rec.count or 0) > 0 then
			local r = tonumber(e.player and e.player.rating) or 0
			if not best or r > best then best, name = r, e.player.name end
		end
	end
	return name
end

local function colours(profile)
	local kit = Data.strip(profile.style, "home")
	return Color3.fromRGB(kit.shirt[1], kit.shirt[2], kit.shirt[3]), Color3.fromRGB(kit.trim[1], kit.trim[2], kit.trim[3])
end

local function groundOf(player)
	local folder = workspace:FindFirstChild("Grounds")
	return folder and folder:FindFirstChild("Ground_" .. player.UserId)
end

local function info(player, profile)
	local club, trim = colours(profile)
	local w = shown[player] or {}
	local ok, key = pcall(function() return ctx.badgeKey(profile.style) end)
	return {
		club = club, trim = trim, clubName = profile.clubName, crest = ok and key or nil,
		ads = w.ads, stand = stand(w.stand), legend = legendName(profile), owner = player.DisplayName,
	}
end

local function active(player, profile)
	local t = trials[player]
	return Looks.active(LooksServer.get(profile), Data, tester(player), t and t.key)
end

-- Boots on your avatar: a shell over each foot, welded on (everyone sees them).
local function dressBoots(player, profile)
	local char = player.Character
	if not char then return end
	for _, d in ipairs(char:GetChildren()) do
		if d.Name == "LooksBoot" then d:Destroy() end
	end
	local item = active(player, profile).boots
	if not item or not item.boots then return end
	-- The toe points forward. Keep the stud tips at the original foot plane.
	for _, name in ipairs({ "LeftFoot", "RightFoot", "Left Leg", "Right Leg" }) do
		local foot = char:FindFirstChild(name)
		if foot and foot:IsA("BasePart") then
			local s = foot.Size
			local r6 = name:find(" ") ~= nil
			local height = r6 and .37*s.Y or math.max(s.Y*1.18, s.X*.72)
			local length = s.Z*1.48
			local frame = foot.CFrame * CFrame.new(0,(height-s.Y)/2,-.20*s.Z)
			Looks.boot(item, char, frame, Vector3.new(s.X*1.12,height,length), foot)
		end
	end
end

-- Put everything in use where it shows: the ground, your boots, your card frame, the commentary.
function LooksServer.apply(player)
	local profile = ctx.profiles[player]
	if not profile then return end
	local on = active(player, profile)
	player:SetAttribute("CardFrame", on.frame and on.frame.frame or "") -- the trade table reads this
	profile.standLine = (on.standName and shown[player] and shown[player].stand)
		and ("Kick off at " .. (profile.groundName or Data.venue(profile.style, profile.clubName)) .. ", and " .. stand(shown[player].stand) .. " is in full voice!") or nil
	local model = groundOf(player)
	if model and World then
		local ok, err = pcall(World.dress, model, on, info(player, profile))
		if not ok then warn("[Looks] " .. tostring(err)) end
	end
	pcall(dressBoots, player, profile)
	-- your whole team wears them too (Data.strip): black until you've bought a pair and put them on
	local boots = on.boots and on.boots.key or nil
	if profile.style and profile.style.boots ~= boots then
		profile.style.boots = boots
		profile.dirty = true
		if ctx.stateChanged then ctx.stateChanged(player, profile) end
	end
end

local function stateOf(player, profile, message)
	local looks = LooksServer.get(profile)
	local t = trials[player]
	return {
		message = message or "",
		looks = Looks.state(looks, Data, tester(player), {
			canSave = profile.canSave == true,
			trying = t and t.key or nil,
			robuxGround = copy(looks.robuxGround),
			featured = (Data.LOOKS.featured(math.floor(os.time() / 604800)) or {}).key,
			shown = copy(shown[player] or {}),
		}),
	}
end

local function tell(player, profile, message)
	if changed and player.Parent then changed:FireClient(player, stateOf(player, profile, message)) end
end

-- Roblox's filter for your own words. Anything it hides (#) or a filter that fails = not shown.
local function filter(player, text)
	local ok, result = pcall(function()
		local f = TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PublicChat)
		return f:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" and result == text and not result:find("#") then return result end
	return nil
end

-- A purchase handed over (or a tester's free one): show it straight away.
local function granted(player, profile, what, message)
	if what.kind == "upgrade" then
		ctx.rebuild(player) -- the new ground is dressed when it appears (watchGrounds)
		ctx.stateChanged(player, profile)
	else
		LooksServer.apply(player)
	end
	if ctx.notice then ctx.notice(player, message) end
	tell(player, profile, message)
end

------------------------------------------------------------
-- PROCESS RECEIPT: called first from StickerServer's ProcessReceipt. nil = not a looks product.
------------------------------------------------------------
function LooksServer.receipt(receipt)
	local what = PRODUCTS[receipt.ProductId]
	if not what then return nil end
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local p = player and ctx.profiles[player]
	if not p or not p.canSave then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox tries again next time they join
	end
	if table.find(p.receipts, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local looks = LooksServer.get(p)
	local before, groundBefore = copy(looks), copy(p.ground)
	local message
	if what.kind == "upgrade" then
		local u = upgradeDef(what.id)
		local level = u and Looks.grantLevel(looks, p.ground, what.id, u.max)
		message = level and string.format("Thanks! %s level %d built.", u.name, level)
			or string.format("Thanks! Your %s was already fully built.", u and u.name or "ground")
	else
		local item = Data.LOOKS.BY_KEY[what.key]
		Looks.grant(looks, what.key, Data)
		message = "Thanks! " .. item.name .. " is yours. Use it in the LOOKS SHOP."
		if item.goalfx and looks.pick.goalfx == item.key then
			message = item.name .. " equipped for your goals."
		elseif item.key == "bundleGoalParty" then
			message = "Goal Party unlocked! Select one goal effect at a time under GOALS."
		end
	end
	table.insert(p.receipts, receipt.PurchaseId)
	while #p.receipts > 50 do table.remove(p.receipts, 1) end
	p.dirty = true
	if ctx.save(player, p, true) then
		granted(player, p, what, message)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- not saved: take it back, and Roblox will try again later
	p.looks = before
	for k, v in pairs(groundBefore) do p.ground[k] = v end
	local at = table.find(p.receipts, receipt.PurchaseId)
	if at then table.remove(p.receipts, at) end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

------------------------------------------------------------
-- THE SCREEN'S REQUESTS (RemoteFunction LooksAction)
------------------------------------------------------------
-- Looks drawn on the stands (LooksWorld.dress): nothing to see on a ground with no stands yet.
local NEEDS_STANDS = { paint = true, finish = true, led = true, mosaic = true, standName = true, scarves = true, tifo = true }

local function tooSoon(player, kind, gap)
	last[player] = last[player] or {}
	local t = last[player][kind]
	if t and os.clock() - t < gap then return true end
	last[player][kind] = os.clock()
	return false
end

-- A free try of something at your ground (or on you) for TRY_SECONDS.
local function try(player, profile, item)
	local model = groundOf(player)
	local i = info(player, profile)
	local seconds = Data.LOOKS.TRY_SECONDS
	if World and model then
		if item.goalfx then pcall(World.goal, model, i, item.goalfx) end
		if item.key == "lightShow" then pcall(World.lightShow, model, i, 8) end
		if item.key == "preFireworks" then pcall(World.fireworks, model, i, 6) end
		if item.key == "flares" then pcall(World.flares, model, i, 12) end
		if item.key == "tifo" then pcall(World.tifo, model, i, seconds) end
	end
	local token = {}
	trials[player] = { key = item.key, token = token }
	LooksServer.apply(player)
	task.delay(seconds, function()
		local t = trials[player]
		if t and t.token == token then
			trials[player] = nil
			if ctx.profiles[player] then
				LooksServer.apply(player)
				tell(player, profile, "Your try of " .. item.name .. " is over.")
			end
		end
	end)
end

function LooksServer.action(player, kind, value)
	local p = ctx.profiles[player]
	if not p then return nil end
	local looks = LooksServer.get(p)
	local message = ""
	if kind == "state" then
		-- just the state
	elseif kind == "buy" and type(value) == "string" then
		local item = Data.LOOKS.BY_KEY[value]
		local ok, why = Looks.canBuy(looks, value, Data)
		if not ok then message = why
		elseif tester(player) then
			Looks.grant(looks, value, Data)
			p.dirty = true
			message = item.name .. " added. On the house!"
			LooksServer.apply(player)
		elseif (tonumber(item.id) or 0) == 0 then message = item.name .. " isn't in the shop yet."
		elseif not p.canSave then message = "Saving is off just now, so the shop is closed. Try again later."
		else
			MarketplaceService:PromptProductPurchase(player, item.id)
		end
	elseif kind == "upgrade" and type(value) == "string" then
		local u = upgradeDef(value)
		local offer = u and Looks.upgradeOffer(p.ground, value, Data, u.max)
		if not u then message = "That isn't an upgrade."
		elseif Data.LOOKS.coinsOnly[value] then message = "That one earns you coins, so it's built with coins only."
		elseif not offer then message = u.name .. " is fully built."
		elseif tester(player) then
			Looks.grantLevel(looks, p.ground, value, u.max)
			p.dirty = true
			message = u.name .. " built. On the house!"
			ctx.rebuild(player)
			ctx.stateChanged(player, p)
			tell(player, p, message) -- the GROUND screen redraws with the new level
		elseif (tonumber(offer.id) or 0) == 0 then message = "Building with Robux isn't in the shop yet. Build it with coins!"
		elseif not p.canSave then message = "Saving is off just now, so the shop is closed. Try again later."
		else
			MarketplaceService:PromptProductPurchase(player, offer.id)
		end
	elseif kind == "pick" and type(value) == "string" then
		if tooSoon(player, "pick", PICK_GAP) then message = "Wait a moment."
		else
			local ok, why = Looks.pick(looks, value, Data, tester(player))
			message = why
			local item = Data.LOOKS.BY_KEY[value]
			if ok and item and NEEDS_STANDS[item.slot] and looks.pick[item.slot] == value
				and ((p.ground and p.ground.stands) or 0) == 0 then
				-- these are drawn on the stands: on a ground with none they'd show nothing
				message = item.name .. " is on, but it goes on your stands: build STANDS (GROUND) to see it."
			end
			if ok then
				p.dirty = true
				LooksServer.apply(player)
			end
		end
	elseif kind == "try" and type(value) == "string" then
		local item = Data.LOOKS.BY_KEY[value]
		if not item or not item.slot or item.soon then message = "You can't try that one."
		elseif item.frame then message = "Look at the card above: that's " .. item.name .. "."
		elseif trials[player] then message = "One try at a time: wait for this one to finish."
		elseif last[player] and last[player]["try:" .. value] and os.clock() - last[player]["try:" .. value] < TRY_AGAIN then
			-- the same look again only after a while, so TRY can't be chained into owning it for free
			message = "You've tried " .. item.name .. " already. Try it again in a few minutes."
		elseif tooSoon(player, "try", TRY_GAP) then message = "One try at a time: wait a few seconds."
		else
			last[player]["try:" .. value] = os.clock()
			try(player, p, item)
			message = string.format("Trying %s for %d seconds. Close the window and look!", item.name, Data.LOOKS.TRY_SECONDS)
		end
	elseif kind == "words" and type(value) == "table" and (value.field == "ads" or value.field == "stand") then
		local need = value.field == "ads" and "adBoards" or "standName"
		local text, why = Looks.cleanWords(value.text, Data)
		if not Looks.owns(looks, need, tester(player)) then message = "Buy " .. Data.LOOKS.BY_KEY[need].name .. " first."
		elseif tooSoon(player, "words", WORDS_GAP) then message = "You can change your words once a minute."
		elseif not text then message = why
		else
			local ok = filter(player, text)
			if not ok then message = "Those words can't be used. Try something else."
			else
				looks.words[value.field] = text
				shown[player] = shown[player] or {}
				shown[player][value.field] = ok
				p.dirty = true
				message = "Words saved."
				LooksServer.apply(player)
			end
		end
	else
		message = "That didn't work."
	end
	return stateOf(player, p, message)
end

------------------------------------------------------------
-- MATCH DAY at the ground: the big screen starting a match (attribute Feed) and the owner's
-- goals (attribute OwnerGoals, set by StickerServer's broadcast).
------------------------------------------------------------
local function wire(model, player)
	if model:GetAttribute("LooksWired") then return end
	model:SetAttribute("LooksWired", true)
	model:GetAttributeChangedSignal("Feed"):Connect(function()
		local p = ctx.profiles[player]
		if not p or not World then return end
		local on, i = active(player, p), info(player, p)
		if on.lightShow then pcall(World.lightShow, model, i, 8) end
		if on.preFireworks then pcall(World.fireworks, model, i, 6) end
		if on.flares then pcall(World.flares, model, i, 12) end
		if on.tifo then pcall(World.tifo, model, i, 15) end
	end)
	model:GetAttributeChangedSignal("OwnerGoals"):Connect(function()
		local p = ctx.profiles[player]
		if not p or not World then return end
		local on, i = active(player, p), info(player, p)
		if on.goalfx and on.goalfx.goalfx then pcall(World.goal, model, i, on.goalfx.goalfx) end
		if on.lightShow then pcall(World.lightShow, model, i, 4) end
	end)
end

-- Every ground (and every rebuild of one) is dressed as it appears.
local function watchGrounds()
	local folder = workspace:WaitForChild("Grounds", 30)
	if not folder then return end
	local function seen(model)
		task.defer(function() -- StickerServer names it and sets OwnerUserId straight after building
			local id = model:GetAttribute("OwnerUserId")
			local player = id and Players:GetPlayerByUserId(id)
			if player and model.Parent then
				wire(model, player)
				LooksServer.apply(player)
			end
		end)
	end
	folder.ChildAdded:Connect(seen)
	for _, m in ipairs(folder:GetChildren()) do seen(m) end
end

local function joined(player)
	task.spawn(function()
		local waited = 0
		while player.Parent and not ctx.profiles[player] and waited < 60 do
			task.wait(0.5)
			waited += 0.5
		end
		local p = ctx.profiles[player]
		if not p then return end
		local looks = LooksServer.get(p)
		tell(player, p, "") -- The first client query may have preceded profile loading.
		-- your words are filtered again every time you join (Roblox's rules can change)
		shown[player] = {}
		for field, text in pairs(looks.words) do shown[player][field] = filter(player, text) end
		LooksServer.apply(player)
	end)
	player.CharacterAppearanceLoaded:Connect(function()
		local p = ctx.profiles[player]
		if p then pcall(dressBoots, player, p) end
	end)
	player.CharacterAdded:Connect(function()
		task.wait(1.5)
		local p = ctx.profiles[player]
		if p then pcall(dressBoots, player, p) end
	end)
end

-- ctx = { profiles, save(player, profile, always) -> true if saved, rebuild(player),
--   stateChanged(player, profile), notice(player, text), isTester(player), badgeKey(style),
--   upgrades (StadiumBuilder.UPGRADES), remotes (Folder) }
function LooksServer.start(c)
	ctx = c
	PRODUCTS = Looks.products(Data)
	if c.remotes then
		local fn = Instance.new("RemoteFunction")
		fn.Name = "LooksAction"
		fn.OnServerInvoke = function(player, kind, value)
			local ok, out = pcall(LooksServer.action, player, kind, value)
			if not ok then
				warn("[Looks] " .. tostring(out))
				return nil
			end
			return out
		end
		fn.Parent = c.remotes
		changed = Instance.new("RemoteEvent")
		changed.Name = "LooksChanged"
		changed.Parent = c.remotes
	end
	Players.PlayerAdded:Connect(joined)
	for _, player in ipairs(Players:GetPlayers()) do joined(player) end
	Players.PlayerRemoving:Connect(function(player)
		trials[player], last[player], shown[player] = nil, nil, nil
	end)
	task.spawn(watchGrounds)
	return LooksServer
end

-- for the offline tests
LooksServer._products = function() return PRODUCTS end
LooksServer._shown = shown

return LooksServer
