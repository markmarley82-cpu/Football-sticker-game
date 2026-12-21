-- LOOKS SHOP rules shared by the server (LooksServer) and the screens (LooksShop).
-- ModuleScript named exactly `Looks` in ReplicatedStorage. No Roblox calls in here, so the
-- offline tests can check it. Prices and items are in FootballData (Data.LOOKS).
-- Looks only: nothing in here touches coins, packs, stats or the team.
--
-- A save's looks (profile.looks):
--   owned  = { [item key] = true }      bought (testers own everything, not saved)
--   pick   = { [slot] = item key }      what's in use (one per slot)
--   words  = { ads = "...", stand = "..." }  your own words, as typed (filtered when shown)
--   robuxGround = { stands = n, ... }   ground levels bought with Robux (no coin achievements)
local Looks = {}

local function count(t)
	local n = 0
	for _ in pairs(t) do n += 1 end
	return n
end

-- A tidy copy of a saved looks table: unknown items, bad picks and junk dropped.
function Looks.clean(saved, Data)
	local L = Data.LOOKS
	local out = { owned = {}, pick = {}, words = {}, robuxGround = {} }
	if type(saved) ~= "table" then return out end
	if type(saved.owned) == "table" then
		for key, yes in pairs(saved.owned) do
			local item = type(key) == "string" and L.BY_KEY[key]
			if yes == true and item and not item.bundle then out.owned[key] = true end
		end
	end
	if type(saved.pick) == "table" then
		for slot, key in pairs(saved.pick) do
			local item = type(key) == "string" and L.BY_KEY[key]
			if type(slot) == "string" and item and item.slot == slot then out.pick[slot] = key end
		end
	end
	if type(saved.words) == "table" then
		for _, field in ipairs({ "ads", "stand" }) do
			local w = saved.words[field]
			if type(w) == "string" and #w <= L.WORDS_MAX then out.words[field] = w end
		end
	end
	if type(saved.robuxGround) == "table" then
		for id, levels in pairs(L.upgrades) do
			local n = math.floor(tonumber(saved.robuxGround[id]) or 0)
			if n > 0 then out.robuxGround[id] = math.min(n, #levels) end
		end
	end
	return out
end

function Looks.owns(looks, key, tester)
	return tester == true or (looks and looks.owned[key] == true) or false
end

-- The keys in use now: picked AND owned (a pick you don't own is ignored).
-- trial = { key = item key } while trying something on (TRY), shown as if picked.
function Looks.active(looks, Data, tester, trial)
	local on = {}
	for slot, key in pairs(looks.pick) do
		local item = Data.LOOKS.BY_KEY[key]
		if item and not item.soon and item.slot == slot and Looks.owns(looks, key, tester) then on[slot] = item end
	end
	local t = trial and Data.LOOKS.BY_KEY[trial]
	if t and t.slot and not t.soon then on[t.slot] = t end
	return on
end

-- Can this be bought now? Returns ok, message. (Robux products only; passes and the
-- celebration go through the old SHOP.)
function Looks.canBuy(looks, key, Data)
	local item = Data.LOOKS.BY_KEY[key]
	if not item or item.pass or item.celebration then return false, "That isn't in the looks shop." end
	if item.soon then return false, item.name .. " is coming soon." end
	if item.bundle then
		local rest, missing = 0, 0
		for _, k in ipairs(item.items) do
			if not looks.owned[k] then
				rest += Data.LOOKS.BY_KEY[k].price
				missing += 1
			end
		end
		if missing == 0 then return false, "You already have everything in the " .. item.name .. "." end
		if rest <= item.price then
			return false, "You've got most of the " .. item.name .. " already: it's cheaper to buy the rest one by one."
		end
		return true, ""
	end
	if looks.owned[key] then return false, "You already have " .. item.name .. "." end
	return true, ""
end

-- Hand over an item or a bundle. Single goal effects switch on immediately. Bundles respect an existing selection.
-- Returns the keys that were new.
function Looks.grant(looks, key, Data)
	local item = Data.LOOKS.BY_KEY[key]
	local new = {}
	if not item then return new end
	for _, k in ipairs(item.bundle and item.items or { key }) do
		local x = Data.LOOKS.BY_KEY[k]
		if x and not x.bundle and not looks.owned[k] then
			looks.owned[k] = true
			table.insert(new, k)
			if x.slot and (not looks.pick[x.slot] or (not item.bundle and x.slot == "goalfx")) then looks.pick[x.slot] = k end
		end
	end
	return new
end

-- Use it, or stop using it (pressing USE on the one in use takes it off).
-- Returns ok, message.
function Looks.pick(looks, key, Data, tester)
	local item = Data.LOOKS.BY_KEY[key]
	if not item or not item.slot or item.soon then return false, "You can't use that." end
	if not Looks.owns(looks, key, tester) then return false, "Buy " .. item.name .. " first (or press TRY)." end
	if looks.pick[item.slot] == key then
		looks.pick[item.slot] = nil
		return true, item.name .. " taken off."
	end
	looks.pick[item.slot] = key
	return true, item.name .. " in use."
end

-- Your own words for ad boards or a stand: trimmed, 3-28 letters, no odd characters.
-- (Roblox's filter is still run on them before anyone sees them.)
function Looks.cleanWords(text, Data)
	if type(text) ~= "string" then return nil, "Type some words first." end
	text = text:gsub("%s+", " "):match("^%s*(.-)%s*$")
	if #text < Data.LOOKS.WORDS_MIN or #text > Data.LOOKS.WORDS_MAX then
		return nil, string.format("Use %d to %d letters.", Data.LOOKS.WORDS_MIN, Data.LOOKS.WORDS_MAX)
	end
	if text:find("[^%w %.'&%-!]") then return nil, "Letters, numbers, spaces and . ' & - ! only." end
	return text
end

-- Every Robux developer product the looks shop sells: id -> what it is.
-- { kind = "item", key } / { kind = "bundle", key } / { kind = "upgrade", id = "stands", level = 2 }
-- Products with id 0 (not made yet) are left out.
function Looks.products(Data)
	local out = {}
	for _, x in ipairs(Data.LOOKS.items) do
		if (tonumber(x.id) or 0) ~= 0 and not x.pass and not x.celebration then out[x.id] = { kind = "item", key = x.key } end
	end
	for _, x in ipairs(Data.LOOKS.bundles) do
		if (tonumber(x.id) or 0) ~= 0 then out[x.id] = { kind = "bundle", key = x.key } end
	end
	for id, levels in pairs(Data.LOOKS.upgrades) do
		for level, x in ipairs(levels) do
			if (tonumber(x.id) or 0) ~= 0 then out[x.id] = { kind = "upgrade", id = id, level = level } end
		end
	end
	return out
end

-- The next Robux level for one ground upgrade: { id, price, level } or nil (maxed / not sold)
function Looks.upgradeOffer(ground, id, Data, maxLevel)
	local levels = Data.LOOKS.upgrades[id]
	local level = (tonumber(ground and ground[id]) or 0) + 1
	if not levels or level > (maxLevel or #levels) or not levels[level] then return nil end
	return { id = levels[level].id, price = levels[level].price, level = level }
end

-- A Robux ground level: the next level up (whichever level the product was made for, so
-- nobody pays for a level they built with coins in the meantime). Returns the new level or nil.
function Looks.grantLevel(looks, ground, id, maxLevel)
	local level = tonumber(ground[id]) or 0
	if level >= maxLevel then return nil end
	ground[id] = level + 1
	looks.robuxGround[id] = math.min(maxLevel, (looks.robuxGround[id] or 0) + 1)
	return ground[id]
end

-- What the LOOKS SHOP screen needs.
function Looks.state(looks, Data, tester, extra)
	local owned = {}
	for k in pairs(looks.owned) do owned[k] = true end
	local pick = {}
	for slot, key in pairs(looks.pick) do pick[slot] = key end
	local s = {
		owned = owned,
		pick = pick,
		words = { ads = looks.words.ads, stand = looks.words.stand },
		tester = tester == true,
		ownedCount = count(owned),
	}
	for k, v in pairs(extra or {}) do s[k] = v end
	return s
end

return Looks
