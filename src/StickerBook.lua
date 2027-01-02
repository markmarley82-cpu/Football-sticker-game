-- Football Sticker Game: the game screens (Championship Manager style),
-- sticker cards and packs
-- This is a LocalScript. It goes in StarterPlayer > StarterPlayerScripts.
-- It needs the FootballData module in ReplicatedStorage and the
-- StickerServer script in ServerScriptService (packs and saving
-- happen on the server, so nobody can cheat and nothing gets lost).

------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------
-- (Packs, odds and the free-pack timer are set in StickerServer.)
local REVEAL_DELAY = 0.45         -- seconds between cards flipping in

-- MATCH PACE: how long a match takes on screen, in seconds. Only what is shown and for
-- how long: the server decides the result, and nothing here changes it.
-- A NORMAL match is about 2 minutes from KICK OFF to FULL TIME (2:15 with the coin toss and quick choices), 2.5 in the 3D view
-- (celebrations); FAST about a minute (half of it your shots and saves).
-- "A bit longer": raise lineMin/lineMax and goal, or set quietEvery to 2.
-- "A bit shorter": lower them, or set quietEvery to 4 (or 0 for no quiet spells at all).
local MATCH_PACE = {
	NORMAL = {
		half = 45,          -- Mark (19 Dec 2026): a half lasts 45 real seconds. The match clock runs in real time and
		                    -- stops while the game waits for you (choices, your shot/save, goals, subs, half time)
		minute = 0.07,      -- (old: each minute's wait before the real-time clock; still the 3D view's shortest step)
		lineBase = 0.8,     -- a commentary line stays up 0.8 s + perLetter for each letter...
		perLetter = 0.02,
		lineMin = 1.6,      -- ...but never less than this (short lines)...
		lineMax = 2.4,      -- ...or more than this (long lines)
		quietEvery = 5,     -- show 1 in this many spells where nothing happens (0 = none; 3 before quick choices)
		goalSteps = 2,      -- build-up lines shown before a goal (the last ones: the pass, the run)
		yourSteps = 1,      -- before your shot or your save (it has its own big caption)
		bigChanceSteps = 1, -- before a big chance that's saved or missed (the engine's long moves)
		chanceSteps = 0,    -- before any other save or miss (the shot line says it all)
		goal = 2.6,         -- the GOAL card
		afterGoal = 0.6,    -- then a breath before they kick off again
		celebrate = 1.8,    -- your scorer's celebration in the 3D view (at most)
		halfTime = 10,      -- half time carries on by itself after this, unless you touch the panel
		coachRead = 6,      -- ...plus this when the HALF-TIME COACH picture is up (time to read it)
		choice = 14,        -- a quick choice (free kick, corner...): seconds to pick before the safe default
		                    -- (Mark 19 Dec: the match clock and the play stand still while the card is up)
		callHold = 0.75,    -- the line saying what you called stays this part of a normal line...
		endHold = 0.6,      -- ...and the line saying how it ended (a goal or a save has its own moment)
		card = 2.5,         -- a yellow card pop-up stays this long (a red x1.4 = 3.5 s; GPT's FCG-Red timing)
	},
	FAST = {
		half = 22.5,        -- FAST: half as long
		minute = 0.035,
		lineBase = 0.5, perLetter = 0.005, lineMin = 0.6, lineMax = 0.9,
		quietEvery = 0,
		goalSteps = 1, yourSteps = 1, bigChanceSteps = 0, chanceSteps = 0,
		goal = 1.3, afterGoal = 0.3,
		celebrate = 1,      -- the quick version (about a second)
		halfTime = 6,
		coachRead = 2,
		choice = 4,         -- quick choices pick the safe default after 4 s (the match stands still meanwhile)
		callHold = 0.75, endHold = 0.6,
		card = 1.25,
	},
	-- HIGHLIGHTS (Mark, 23 Dec: "edit the game like a highlight reel"): the match goes from one bit of action to the next
	skipQuiet = 2,  -- this many empty minutes in a row, or more, are cut with a quick wipe (0 = never cut, the whole 90 is played)
	skipLead = 1,   -- the play is back this many minutes before it happens, with the side it belongs to already on the attack
	kickOff = 5,    -- seconds of play from each kick off before the first cut (FAST: 3)
	wipe = { shut = 0.24, stay = 1.25, open = 0.26 }, -- seconds: the colours close, (all together) the minute runs on, they part again
	teamTalk = 16,  -- the team talk before kick off carries on by itself after this
	changes = 20,   -- the SUBS panel mid-match goes back to the match after this, if untouched
	shotPick = 20,  -- your shot: seconds to tap a spot in the goal before the stats take it for you
	shotPower = 12, -- your shot: then seconds to press SHOOT
	coinCall = 8,   -- coin toss: seconds to call HEADS or TAILS (then it's HEADS for you)
	coinSpin = 2,   -- the coin spinning in the air (FAST: half)
}
-- YOUR VERY FIRST MATCH (result.first; Mark 23 Dec, "plan the first five minutes"): no team talk, no coin toss, and a
-- bit shorter. Only how long things show: everything not listed is as NORMAL. From the second match on it's the usual.
-- 24 Dec play-through as a new player: the PLAY is shorter but the waits for YOU are longer (they were the shortest of all:
-- 6 s to read three free kick cards, 4 s of half time), and your shot waits twice as long.
MATCH_PACE.FIRSTFULL = table.clone(MATCH_PACE.NORMAL)
for k, v in pairs({ half = 28, halfTime = 20, coachRead = 5, quietEvery = 0, goalSteps = 1, choice = 25 }) do MATCH_PACE.FIRSTFULL[k] = v end
-- SHORT MATCH (Mark, 29 Dec: "Aye, write those three now"; the lads thought it was cool but wouldn't play on): the usual way to
-- play. Straight from one big moment to the next: your shots, saves and choices, every goal, red cards, your own injuries and
-- subs (mclock.small is the list of what's left out); only your own scorers celebrate, and the cuts are quicker. The rest still happens, and is in the numbers and Key Moments. No coin
-- toss. FULL = the match as it was. Nothing here changes a result.
MATCH_PACE.SHORT = table.clone(MATCH_PACE.NORMAL)
for k, v in pairs({ short = true, half = 30, goal = 2, afterGoal = 0.3, goalSteps = 1, kickOff = 2, wipeStay = 0.6, halfTime = 8, coachRead = 3,
	lineBase = 0.7, perLetter = 0.015, lineMin = 1.3, lineMax = 2 }) do MATCH_PACE.SHORT[k] = v end
-- 30 Dec: the first match had kept the old, slower timings, so it was the longest in the game (a stranger left half way through
-- it). It's as quick as SHORT now; only the wait for your answer stays long. (docs/FIRST-MATCH-PLAN.md, step A)
MATCH_PACE.FIRST = table.clone(MATCH_PACE.SHORT)
-- 31 Dec (step C): tiny = no stop at half time, and only your own moments and this many other goals are seen (mclock.small).
for k, v in pairs({ tiny = 2, half = 28, quietEvery = 0, choice = 25 }) do MATCH_PACE.FIRST[k] = v end

-- CARD ARTWORK: upload the blank card frames (Window > Asset Manager >
-- Import), right-click each one > Copy Asset ID, and paste the
-- number in below, e.g. "rbxassetid://1234567890".
-- Leave them as "" to use the plain built-in card instead.
local CARD_IMAGE = "rbxassetid://89851033322656"
local RARE_IMAGE = "rbxassetid://138945496974211"

-- OTHER ARTWORK (assets/ui), set the same way. Leave as "" to go without.
local LOGO_IMAGE = "rbxassetid://74708995998614"       -- FCG League logo, under the menu
-- GPT's approved art pack (ids: docs/art/roblox-asset-ids.md)
local HEADER_ART = {
	CLUB = "rbxassetid://139138321811159", SQUAD = "rbxassetid://138862912912675", TACTICS = "rbxassetid://75424257421412",
	PLAY = "rbxassetid://125432683765688", MATCH = "rbxassetid://92568449329675", TOUR = "rbxassetid://133380391303623",
	GROUND = "rbxassetid://81203756506587", PACKS = "rbxassetid://103997315750365", OPENING = "rbxassetid://112829394767229",
	BOOK = "rbxassetid://74257211614743", ALBUM = "rbxassetid://124312078681991", ALBUM_CLUB = "rbxassetid://97772345445500",
	SEASON = "rbxassetid://121626931737851", DESIGN = "rbxassetid://103418582191873", KITS = "rbxassetid://118656030415433",
	BADGES = "rbxassetid://97903561230948",
	-- GPT's round 10 sub-menu bars (960x128, same shape: icon at the right end; uploaded 19 Dec 2026)
	TRADES = "rbxassetid://79413009221383", MARKET = "rbxassetid://79413009221383", SHOP = "rbxassetid://94275605204027",
	ODDS = "rbxassetid://120306115211792", ACHIEVEMENTS = "rbxassetid://81905336763499", MISSIONS = "rbxassetid://98692150191574",
	YOURPLAYER = "rbxassetid://83985576149503", LOOKS = "rbxassetid://74676582257279",
	-- GPT's competition screens (assets/ui/competition-screens, uploaded 19 Dec 2026)
	CUPS = "rbxassetid://89395331912433", CL = "rbxassetid://101150560555122",
	-- not screens: the rest of GPT's cup and trophy pictures, kept here because StickerBook is near Luau's
	-- 200-local limit (no new top-level locals). title() only ever looks up screen names.
	_comp = {
		serverCupBar = "rbxassetid://107695706282667", -- SERVER CUP header bar (960x128, title at 39,35 575x65)
		arch = "rbxassetid://87187397025965", -- FINAL AT LEAGUE ARCH (1024x512)
		winner = "rbxassetid://98150069024472", -- CUP WINNERS card (1024x512): badge well 443,172 138x138; name 234,368 556x59
		cup = "rbxassetid://113137799981392", cupLocked = "rbxassetid://125536560157271", -- Server Cup trophy (512x512)
		cl = "rbxassetid://106630483109417", clLocked = "rbxassetid://101367604604591", -- Champions League trophy
		-- player level badges LV 1-5, bronze to diamond (assets/ui/player-levels, 128x128)
		levels = { "rbxassetid://93800919707589", "rbxassetid://83194843595578", "rbxassetid://95206589199407",
			"rbxassetid://90231458092513", "rbxassetid://100725603269443" },
	},
}
local PACK_ART = {
	-- FCG TV pictures (assets/fcg-tv, cut from GPT's PR #87 by tools/fit_gpt_art.py). "" until uploaded = everything as it was.
	-- own stage behind the LEGENDARY and CLASSIC packs (1080x600, with a step to stand on, so no pedestal):
	stages = { legend = "", classic = "" }, -- stage-legend.png, stage-classic.png
	sports = "", -- fcg-sports.png (457x380): on the colours at both kick offs
	papers = { final = "", howler = "" }, -- final-whistle.png (627x606), howler.png (625x638): after the full-time card
	stage = "rbxassetid://127257135579017", stageShiny = "rbxassetid://104588239240682",
	burst = "rbxassetid://136677449016914", burstShiny = "rbxassetid://113008089862823",
	pedestal = "rbxassetid://99620091493287",
	-- MATCHDAY wrapper + strip: GPT's round 10 teal pack with the FCG logo (was 73509995727883 / 130204121968994)
	wrapper = "rbxassetid://137256089982480", strip = "rbxassetid://75991949022268",
	-- GPT's Legendary Pack (assets/ui/pack-reveal/legendary): open wrapper (top 121 of 768 rows clear) + its seal strip
	legendWrapper = "rbxassetid://107885270939143", legendStrip = "rbxassetid://127910728337275",
	-- SILVER and GOLD PACK wrappers + tear strips (GPT Round 4, uploaded 19 Dec 2026; all carry the FCG logo).
	-- "" = the normal wrapper and strip tinted silver / gold instead.
	silverWrapper = "rbxassetid://106623115101352", silverStrip = "rbxassetid://138320757081195",
	classicWrapper = "rbxassetid://83681858781093", classicStrip = "rbxassetid://86047664218877", -- GPT Round 19 (21 Dec)
	goldWrapper = "rbxassetid://72278335715245", goldStrip = "rbxassetid://70532750555970",
}
local TILE_ART = { MATCH = "rbxassetid://114718944633445", PACKS = "rbxassetid://108257200187673", GROUND = "rbxassetid://79819899202414" }
local FULL_TIME_ART = {
	win = { desk = "rbxassetid://136667061975838", phone = "rbxassetid://73494309400896" },
	draw = { desk = "rbxassetid://137680126381594", phone = "rbxassetid://71970643520555" },
	loss = { desk = "rbxassetid://129919472783164", phone = "rbxassetid://104766641763320" },
}
-- GPT's room pictures (assets/ui/illustrated-scenes): decoration behind a screen only.
-- Each has a computer and a phone version; the dark middle is where the panels go.
local SCENE_ART = {
	club = { desk = "rbxassetid://125283855344684", phone = "rbxassetid://121054451870876" },
	tactics = { desk = "rbxassetid://102755003359162", phone = "rbxassetid://123861983475907" },
	ground = { desk = "rbxassetid://109188096091886", phone = "rbxassetid://111318320329241" },
	packs = { desk = "rbxassetid://115626608384016", phone = "rbxassetid://134639243864619" },
	fixture = { desk = "rbxassetid://126939034594978", phone = "rbxassetid://80762238261687" },
	kickoff = { desk = "rbxassetid://99791772840356", phone = "rbxassetid://111964282560153" },
	halftime = { desk = "rbxassetid://134424173073975", phone = "rbxassetid://83842176847242" },
	fulltime = { desk = "rbxassetid://130251389418264", phone = "rbxassetid://104395410176819" },
}
-- which menu screens get a room behind them (none behind the odds numbers, packs opening,
-- the sticker book or the designers)
local SCENE_FOR = { CLUB = "club", OVERVIEW = "club", SEASON = "club", TACTICS = "tactics", GROUND = "ground", TOUR = "ground", PACKS = "packs", SHOP = "packs" }
local PACK_IMAGE = "rbxassetid://123417567634732"      -- MATCHDAY pack on PACKS: GPT's round 10 teal pack with the FCG logo (was 88094457496130)
local LEGEND_PACK_IMAGE = "rbxassetid://105345774100506" -- GPT's sealed Legendary Pack (512x768), beside it on PACKS
-- sealed SILVER / GOLD packs (GPT Round 4, uploaded 19 Dec 2026). "" = the normal pack picture tinted silver / gold.
local SILVER_PACK_IMAGE = "rbxassetid://127128338857337"
local GOLD_PACK_IMAGE = "rbxassetid://139652041644763"
-- How each pack level looks on PACKS and when it's opened (odds, prices: Data.PACK_TIERS)
local TIER_LOOK = {
	normal = { art = PACK_IMAGE, colour = Color3.fromRGB(255, 204, 0) },
	silver = { art = SILVER_PACK_IMAGE ~= "" and SILVER_PACK_IMAGE or PACK_IMAGE, tint = SILVER_PACK_IMAGE == "" and Color3.fromRGB(200, 212, 232) or nil,
		colour = Color3.fromRGB(205, 216, 235), glow = { Color3.fromRGB(205, 216, 235), Color3.fromRGB(255, 255, 255) },
		wrapper = PACK_ART.silverWrapper, strip = PACK_ART.silverStrip },
	gold = { art = GOLD_PACK_IMAGE ~= "" and GOLD_PACK_IMAGE or PACK_IMAGE, tint = GOLD_PACK_IMAGE == "" and Color3.fromRGB(255, 200, 70) or nil,
		colour = Color3.fromRGB(255, 190, 50), glow = { Color3.fromRGB(255, 190, 50), Color3.fromRGB(255, 236, 150) },
		wrapper = PACK_ART.goldWrapper, strip = PACK_ART.goldStrip },
	legend = { art = LEGEND_PACK_IMAGE, colour = Color3.fromRGB(255, 205, 40), edge = Color3.fromRGB(150, 80, 220) },
	-- CLASSIC PACK (21 Dec): the Matchday picture tinted old-gold until GPT's art (Round 19) is uploaded:
	-- set CLASSIC art/wrapper/strip here and the tint goes
	classic = { art = "rbxassetid://92913585837277", colour = Color3.fromRGB(240, 222, 172),
		edge = Color3.fromRGB(150, 30, 45), glow = { Color3.fromRGB(240, 222, 172), Color3.fromRGB(180, 40, 55) },
		wrapper = PACK_ART.classicWrapper, strip = PACK_ART.classicStrip },
}
local BOOK_IMAGE = "rbxassetid://108974985117711"       -- sticker book, on the STICKER BOOK screen
local CARD_BACK_IMAGE = "rbxassetid://109347148470237"  -- back of a card, before it flips over

-- TEAM LOGOS: the crest sheets (CRESTS_A to G), uploaded whole.
-- ClubCrests knows where each club sits on them. "" = plain kit-colour badge.
local CREST_IMAGES = {
	A = "rbxassetid://123104366844157",
	B = "rbxassetid://99920539147708",
	C = "rbxassetid://128702642559409",
	D = "rbxassetid://94970912839835",
	E = "rbxassetid://91585372665200", -- GPT's sheets E and F (28 newer clubs), uploaded 19 Dec 2026
	F = "rbxassetid://94966715178773",
	G = "rbxassetid://134593633168454", -- GPT's sheet G (16 lower-league clubs, Round 6), uploaded 19 Dec 2026
}

-- Where things sit on the artwork, as fractions of the card
-- (x, y = top-left corner; w, h = width and height).
-- If the player or text lands in the wrong spot, nudge these.
local LAYOUT = {
	badge = { x = 0.056, y = 0.042, w = 0.112, h = 0.075 },
	club = { x = 0.19, y = 0.051, w = 0.74, h = 0.058 },
	picture = { x = 0.045, y = 0.13, w = 0.91, h = 0.57 },
	rare = { x = 0.716, y = 0.143, w = 0.222, h = 0.05 },
	position = { x = 0.06, y = 0.733, w = 0.23, h = 0.046 },
	stars = { x = 0.33, y = 0.727, w = 0.6, h = 0.058 },
	name = { x = 0.07, y = 0.808, w = 0.86, h = 0.058 },
	stats = { x = 0.06, y = 0.9, w = 0.88, h = 0.04 },
}
-- CARD TYPES (GPT's player card collection, PR #79, assets/art-integration/Import/07-Cards and 08-Finish; Mark 21 Dec:
-- "it has new card types, programme them in"). One base picture per card, picked by HEADER_ART._cards.pick: special
-- editions first (LEGEND, CLASSIC, TEAM OF THE WEEK, GOLD, PROSPECT, ACADEMY 1-4, your own player-manager card), else by
-- stars: 1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Elite. Shiny is a finish on top of any of them (the overlay), so a
-- shiny LEGEND still looks like a LEGEND. Same 2:3 shape and the same LAYOUT slots as the old frame (GPT's
-- 07-Card-layout.csv matches LAYOUT). "" = not uploaded yet: the old card / rare frame, as before.
HEADER_ART._cards = { -- ids imported by Mark 21 Dec
	Common = "rbxassetid://104882575558722", Uncommon = "rbxassetid://72330292886062", Rare = "rbxassetid://82087332406876",
	Epic = "rbxassetid://95999182424300", Elite = "rbxassetid://128198234337463", Legend = "rbxassetid://88685824437354",
	["Classic-Legend"] = "rbxassetid://97258100281344", ["Team-of-the-Week"] = "rbxassetid://126844699483052", Gold = "rbxassetid://81242116511496",
	Prospect = "rbxassetid://93489243869266", ["Academy-1"] = "rbxassetid://93834725623632", ["Academy-2"] = "rbxassetid://138513667848315",
	["Academy-3"] = "rbxassetid://131627401548635", ["Academy-4"] = "rbxassetid://108523130110063", ["Player-Manager"] = "rbxassetid://123946365729377",
	Shiny = "rbxassetid://106489164255638", ShinyOverlay = "rbxassetid://125452131287690",
}
-- CLUB HOME BACKGROUND (GPT Round 21, assets/ui/play-test-gaps/club-home-*; Mark 21 Dec evening: "add the club home
-- background"; the rest of Round 21 stays out). A dressing room with a trophy cabinet behind the Club screen, and its
-- -tint layer over it in your shirt colour. "" = not uploaded yet: the plain screen, as before.
HEADER_ART._clubHome = { desk = "", deskTint = "", phone = "", phoneTint = "" }
-- the design name for a card (a key of HEADER_ART._cards)
function HEADER_ART._cards.kind(entry)
	if entry.me then return "Player-Manager" end
	local ed = entry.edition
	if entry.gold or ed == "GOLD" then return "Gold" end
	if ed == "LEGEND" then return "Legend" end
	if ed == "CLASSIC" then return "Classic-Legend" end
	if ed == "TEAM OF THE WEEK" then return "Team-of-the-Week" end
	if ed == "PROSPECT" then return "Prospect" end
	if type(ed) == "string" and ed:sub(1, 8) == "ACADEMY " then
		local n = tonumber(ed:sub(9))
		if n and n >= 1 and n <= 4 then return "Academy-" .. n end
	end
	return ({ "Common", "Uncommon", "Rare", "Epic", "Elite" })[math.clamp(math.floor(tonumber(entry.stars) or 1), 1, 5)]
end
-- the base picture (and whether the shiny overlay goes on top); nil = the old frames
function HEADER_ART._cards.pick(entry, shiny)
	local art = HEADER_ART._cards
	local base = art[art.kind(entry)]
	if not base or base == "" then return nil end
	if shiny and art.ShinyOverlay == "" and art.Shiny ~= "" and art.kind(entry) == ({ "Common", "Uncommon", "Rare", "Epic", "Elite" })[math.clamp(math.floor(tonumber(entry.stars) or 1), 1, 5)] then
		return art.Shiny, false -- no overlay uploaded: a plain shiny card gets the full rainbow design
	end
	return base, shiny and art.ShinyOverlay ~= ""
end

------------------------------------------------------------
-- SERVICES AND DATA
------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

local MatchDay=require(ReplicatedStorage:WaitForChild("MatchDay"))
local soundIds={announcement="",whistle="",cheer="",chant=""}
local manager={}
local Data = require(ReplicatedStorage:WaitForChild("FootballData"))
-- the newest pictures (Data.ART in FootballData): "" = not uploaded, so everything below stays as it was
;(function()
	for screen, name in pairs({ HUB = "hdr-play", SCOUT = "hdr-scout", NEWCLUB = "hdr-newclub", CREDITS = "hdr-credits", FEEDBACK = "hdr-feedback" }) do
		if Data.art(name) ~= "" then HEADER_ART[screen] = Data.art(name) end
	end
	local H = HEADER_ART._clubHome
	H.desk, H.deskTint, H.phone, H.phoneTint = Data.art("home-desk"), Data.art("home-desk-tint"), Data.art("home-phone"), Data.art("home-phone-tint")
	PACK_ART.stages = { legend = Data.art("stage-legend"), classic = Data.art("stage-classic"), silver = Data.art("stage-silver"), gold = Data.art("stage-gold") }
	PACK_ART.sports = Data.art("fcg-sports")
	PACK_ART.papers = { final = Data.art("paper-final"), howler = Data.art("paper-howler") }
end)()
local localPlayer = Players.LocalPlayer
-- GPT's goal celebrations (ModuleScript in ReplicatedStorage). Missing = no CELEBRATIONS screen.
local Celebs
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Celebrations", 10)) end)
	if ok and type(m) == "table" and m.MOVES then Celebs = m end
end
if HEADER_ART.CLUB then
	HEADER_ART.OVERVIEW = HEADER_ART.CLUB
	HEADER_ART.ACHIEVEMENTS = HEADER_ART.ACHIEVEMENTS or HEADER_ART.CLUB -- GPT's own bar (round 10)
end
if Celebs and (tonumber(Celebs.HEADER_IMAGE) or 0) ~= 0 then
	HEADER_ART.CELEBS = "rbxassetid://" .. Celebs.HEADER_IMAGE -- GPT's header bar for the screen
end

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

local ALL = Data.ALL
local remotes = ReplicatedStorage:WaitForChild("StickerRemotes")
local OpenPackRemote = remotes:WaitForChild("OpenPack")
local GetStateRemote = remotes:WaitForChild("GetState")
local StateChanged = remotes:WaitForChild("StateChanged")
local SetTeamRemote = remotes:WaitForChild("SetTeam")
local PlayMatchRemote = remotes:WaitForChild("PlayMatch")
local SecondHalfRemote = remotes:WaitForChild("SecondHalf")
local TakeShotRemote = remotes:WaitForChild("TakeShot")
local PlayOnRemote = remotes:WaitForChild("PlayOn")
local BuyPackRemote = remotes:WaitForChild("BuyPack")
local BuyUpgradeRemote = remotes:WaitForChild("BuyUpgrade")
local OpenManagerEvent = remotes:WaitForChild("OpenManager")
local ChallengeResultEvent = remotes:WaitForChild("ChallengeResult")
local NoticeEvent = remotes:WaitForChild("Notice")
local StreakEvent = remotes:WaitForChild("Streak")

------------------------------------------------------------
local CardPlayer=require(ReplicatedStorage:WaitForChild("CardPlayer"))
task.spawn(function() pcall(CardPlayer.preload) end)
local Badge=require(ReplicatedStorage:WaitForChild("BadgeDesigner"))
local Crests=require(ReplicatedStorage:WaitForChild("ClubCrests"))
-- The sticker book can hold hundreds of cards, so it sets this to a list and
-- builds each player only when their card scrolls into view.
local avatarQueue = nil
-- Your own lads (the starters and academy) belong to your club, so they wear the kit and
-- badge you designed in Club Studio, not the old teal starter kit. So does anyone picked in your
-- team, on the team's screens (a copy of his entry with teamKit = true; the Sticker Book, packs and
-- market keep his own club's kit).
local function isOurs(entry)
	return entry and (entry.starter or entry.youth or entry.prospect or entry.teamKit) and true or false
end
local function ourStrip(entry)
	local style = Data.style(manager.style or {})
	local keeper = entry.player.pos == "GK"
	return Data.strip(style, keeper and "keeper" or "home"), keeper, style
end
-- Your starting lads play for your club, under its name
local function clubNameOf(entry)
	-- (teamKit = a sticker playing for you in a match: your kit, your badge and your club's name)
	if (entry.starter or entry.teamKit) and manager.clubName then return manager.clubName end
	return entry.club.name
end
local function buildAvatar(viewport, entry, options)
	if not (options and options.kit) and entry and entry.wearStrip then
		-- a match card: he wears today's strip for his side (screens.matchStrip), not his sticker's club kit
		local o = {}
		for k, v in pairs(options or {}) do o[k] = v end
		o.kit, o.keeper = entry.wearStrip, entry.player.pos == "GK"
		if entry.theirStyle or isOurs(entry) and manager.style then
			o.crest, o.crestSamples = Badge.rects(Data.style(entry.theirStyle or manager.style), 12), 12
		end
		options = o
	elseif not (options and options.kit) and isOurs(entry) and manager.style then
		local strip, keeper, style = ourStrip(entry)
		local o = {}
		for k, v in pairs(options or {}) do o[k] = v end
		o.kit, o.keeper, o.crest, o.crestSamples = strip, keeper, Badge.rects(style, 12), 12
		options = o
	end
	if avatarQueue then
		table.insert(avatarQueue, { view = viewport, entry = entry, options = options })
	else
		CardPlayer.mount(viewport, entry, options)
	end
end

-- The badge corner of a card: your own lads (starters, academy and your player-manager card)
-- carry the badge you designed, the same one as the header, ground and scoreboard; everyone
-- else their club's crest. Drawn in scale so it fits any card size. Returns true for yours.
local crestCache = {} -- Badge.key -> rects, so a page of your lads doesn't work them out again
local function cardCrest(badge, entry)
	if not entry.theirStyle and not (isOurs(entry) and manager.style) then
		Crests.mount(badge, entry.club, CREST_IMAGES)
		return false
	end
	local style = Data.style(entry.theirStyle or manager.style) -- (theirStyle = the other player's man in a challenge)
	local n = 24
	local k = Badge.key(style)
	local rects = crestCache[k]
	if not rects then
		rects = Badge.rects(style, n)
		crestCache[k] = rects
	end
	badge.BackgroundTransparency = 1
	local holder = Instance.new("Frame")
	holder.Name = "ClubCrest"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.Parent = badge
	for _, r in ipairs(rects) do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Badge.colour(r[5])
		f.Position = UDim2.fromScale(r[1] / n, r[2] / n)
		f.Size = UDim2.fromScale((r[3] - r[1]) / n, (r[4] - r[2]) / n)
		f.Parent = holder
	end
	return true
end

local function buildAsSeen(scroll, waiting)
	task.spawn(function()
		task.wait() -- let the grid lay itself out first
		while scroll.Parent and #waiting > 0 do
			local top = scroll.AbsolutePosition.Y - 250
			local bottom = top + scroll.AbsoluteSize.Y + 500
			local built, i = 0, 1
			while i <= #waiting and built < 4 do
				local view = waiting[i].view
				local y = view.AbsolutePosition.Y
				if y + view.AbsoluteSize.Y > top and y < bottom then
					CardPlayer.mount(view, waiting[i].entry, waiting[i].options)
					table.remove(waiting, i)
					built += 1
				else
					i += 1
				end
			end
			task.wait(built == 0 and 0.1 or 0)
		end
	end)
end


-- THE CARD
------------------------------------------------------------
local shinyGradients = {}

local function label(parent, text, size, pos, color, font)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = size
	t.Position = pos
	t.Text = text
	t.TextScaled = true
	t.Font = font or Enum.Font.GothamBlack
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.Parent = parent
	return t
end

local function outline(textLabel, color)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Color = color or Color3.fromRGB(15, 25, 60)
	s.Thickness = 1.5
	s.Parent = textLabel
end

local function corner(parent, px)
	local own = parent:FindFirstChild("CardCorner") -- a card-style panel (box) has its round corners already
	if own then return end
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

local POSITION_NAMES = { GK = "GK", DEF = "DEF", MID = "MID", FWD = "ST" }

local function makeBuiltCard(entry, shiny, size)
	local p = entry.player
	local kit = isOurs(entry) and manager.style and (ourStrip(entry)) or entry.club.kit or Data.MY_KIT
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = size or UDim2.fromScale(1, 1)
	card.BackgroundColor3 = shiny and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 170, 180)
	corner(card, 14)

	local border = Instance.new("UIStroke")
	border.Thickness = 4
	border.Color = shiny and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 214, 0)
	border.Parent = card
	if shiny then
		-- rainbow border and background that spin
		for _, target in ipairs({ border, card }) do
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 200)),
				ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 230, 80)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 255, 160)),
				ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 180, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 120, 255)),
			})
			g.Parent = target
			table.insert(shinyGradients, g)
		end
	end

	-- inner picture: sky to grass
	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -14)
	inner.Position = UDim2.fromOffset(7, 7)
	inner.BackgroundColor3 = Color3.new(1, 1, 1)
	inner.ClipsDescendants = true
	inner.Parent = card
	corner(inner, 10)
	local sky = Instance.new("UIGradient")
	sky.Rotation = 90
	sky.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 150, 240)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(150, 205, 255)),
		ColorSequenceKeypoint.new(0.56, Color3.fromRGB(60, 170, 60)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 120, 40)),
	})
	sky.Parent = inner

	-- club bar along the top with a badge in the kit colours
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 0.15)
	bar.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
	bar.Parent = inner
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromScale(0.16, 0.8)
	badge.Position = UDim2.fromScale(0.03, 0.1)
	badge.BackgroundColor3 = rgb(kit.shirt)
	badge.Parent = bar
	corner(badge, 6)
	local badgeRing = Instance.new("UIStroke")
	badgeRing.Color = rgb(kit.trim)
	badgeRing.Thickness = 2
	badgeRing.Parent = badge
	if cardCrest(badge, entry) then badgeRing.Thickness = 0 end
	local clubName = label(bar, string.upper(clubNameOf(entry)), UDim2.fromScale(0.76, 0.8), UDim2.fromScale(0.22, 0.1))
	clubName.TextXAlignment = Enum.TextXAlignment.Center

	if shiny then
		local rare = label(inner, "RARE", UDim2.fromScale(0.3, 0.08), UDim2.fromScale(0.67, 0.17), Color3.fromRGB(255, 220, 60))
		rare.ZIndex=5
		rare.BackgroundTransparency = 0
		rare.BackgroundColor3 = Color3.fromRGB(80, 30, 120)
		corner(rare, 6)
	end

	-- the player
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 0.56)
	view.Position = UDim2.fromScale(0, 0.15)
	view.Parent = inner
	buildAvatar(view, entry)

	-- position pill and stars
	local pill = label(inner, Data.roleOf(p), UDim2.fromScale(0.22, 0.08), UDim2.fromScale(0.04, 0.715))
	pill.BackgroundTransparency = 0
	pill.BackgroundColor3 = Color3.fromRGB(15, 25, 60)
	corner(pill, 8)
	local stars = label(inner, string.rep("★", entry.stars), UDim2.fromScale(0.68, 0.08), UDim2.fromScale(0.29, 0.715), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Center
	outline(stars)

	-- name banner
	local banner = Instance.new("Frame")
	banner.Size = UDim2.fromScale(0.94, 0.11)
	banner.Position = UDim2.fromScale(0.03, 0.8)
	banner.BackgroundColor3 = Color3.fromRGB(255, 214, 0)
	banner.Parent = inner
	corner(banner, 6)
	label(banner, string.upper(p.name), UDim2.new(1, -8, 0.9, 0), UDim2.new(0, 4, 0.05, 0), Color3.fromRGB(15, 25, 60))

	-- stats
	local statText
	if p.pos == "GK" then
		statText = string.format("SAVING %d", p.ovr)
	else
		statText = string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)
	end
	local statLabel = label(inner, statText, UDim2.fromScale(0.94, 0.07), UDim2.fromScale(0.03, 0.92), Color3.new(1, 1, 1), Enum.Font.GothamBold)
	outline(statLabel)

	return card
end

-- Card drawn on top of uploaded artwork
local shineGradients = {}

local function slot(parent, name)
	local l = LAYOUT[name]
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(l.w, l.h)
	f.Position = UDim2.fromScale(l.x, l.y)
	f.Parent = parent
	return f
end

local function makeImageCard(entry, shiny, size)
	local p = entry.player
	local kit = isOurs(entry) and manager.style and (ourStrip(entry)) or entry.club.kit or Data.MY_KIT
	local card = Instance.new("ImageLabel")
	card.Name = "Card"
	card.Size = size or UDim2.fromScale(1, 1)
	card.BackgroundTransparency = 1
	card.Image = shiny and RARE_IMAGE ~= "" and RARE_IMAGE or CARD_IMAGE
	card.ScaleType = Enum.ScaleType.Stretch
	-- CARD TYPES: GPT's design for this kind of card, once uploaded (see HEADER_ART._cards)
	local typeArt, overlay = HEADER_ART._cards.pick(entry, shiny)
	if typeArt then
		card.Image = typeArt
		card:SetAttribute("CardType", HEADER_ART._cards.kind(entry))
		if overlay then
			local foil = Instance.new("ImageLabel")
			foil.Name = "ShinyFoil"
			foil.BackgroundTransparency = 1
			foil.Image = HEADER_ART._cards.ShinyOverlay
			foil.ScaleType = Enum.ScaleType.Stretch
			foil.Size = UDim2.fromScale(1, 1)
			foil.ZIndex = 1 -- made first, so it sits over the base and under the player and the words
			foil.Parent = card
		end
	end

	local badge = slot(card, "badge")
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = rgb(kit.shirt)
	corner(badge, 6)
	local ring = Instance.new("UIStroke")
	ring.Color = rgb(kit.trim)
	ring.Thickness = 2
	ring.Parent = badge
	if cardCrest(badge, entry) then ring.Thickness = 0 end

	local clubName = label(slot(card, "club"), string.upper(clubNameOf(entry)), UDim2.fromScale(1, 1), UDim2.new())
	clubName.TextXAlignment = Enum.TextXAlignment.Center
	outline(clubName)

	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Parent = slot(card, "picture")
	buildAvatar(view, entry)

	label(slot(card, "position"), Data.roleOf(p), UDim2.fromScale(1, 1), UDim2.new())
	local stars = label(slot(card, "stars"), string.rep("★", entry.stars), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 214, 0))
	stars.TextXAlignment = Enum.TextXAlignment.Center
	outline(stars)
	label(slot(card, "name"), string.upper(p.name), UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(15, 25, 60))

	local statText = p.pos == "GK" and string.format("SAVING %d", p.ovr)
		or string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)
	local statLabel = label(slot(card, "stats"), statText, UDim2.fromScale(1, 1), UDim2.new(), Color3.new(1, 1, 1), Enum.Font.GothamBold)
	outline(statLabel)

	if shiny then
		local rare = label(slot(card, "rare"), typeArt and "SHINY" or "RARE", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(255, 220, 60))
		rare.ZIndex=5
		rare.BackgroundTransparency = 0
		rare.BackgroundColor3 = Color3.fromRGB(80, 30, 120)
		corner(rare, 6)
		-- a sweep of light across the card
		local shine = Instance.new("Frame")
		shine.Size = UDim2.fromScale(1, 1)
		shine.BackgroundColor3 = Color3.new(1, 1, 1)
		shine.BackgroundTransparency = 0.55
		shine.Parent = card
		corner(shine, 14)
		local g = Instance.new("UIGradient")
		g.Rotation = 30
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = shine
		table.insert(shineGradients, g)
	end
	return card
end

local function baseCard(entry, shiny, size)
	if CARD_IMAGE ~= "" then
		return makeImageCard(entry, shiny, size)
	end
	return makeBuiltCard(entry, shiny, size)
end

-- Player levels: sticker key -> XP, sent by the server (it alone hands XP out)
local cardXP = {}
local function levelOf(key)
	return Data.levelOf(cardXP[key] or 0)
end

local function makeCard(entry,shiny,size)
	local card=baseCard(entry,shiny,size)
	-- the FCG League logo stamped in the top corner of the picture, like a real sticker
	local logo=Instance.new("ImageLabel")
	logo.Name="FCGLogo"
	logo.BackgroundTransparency=1
	logo.Image=LOGO_IMAGE
	logo.ScaleType=Enum.ScaleType.Fit
	logo.AnchorPoint=Vector2.new(0,0)
	logo.Position=UDim2.fromScale(.06,.14)
	logo.Size=UDim2.fromScale(.2,.14)
	logo.ZIndex=6
	logo.Parent=card
	if entry.edition then
		local tag=label(card,entry.edition,UDim2.fromScale(.84,.085),UDim2.fromScale(.08,.59),Color3.fromRGB(255,226,96))
		tag.BackgroundTransparency=.08
		tag.BackgroundColor3=Color3.fromRGB(44,27,90)
		tag.ZIndex=6
		corner(tag,5)
		-- LEGEND autograph (PR #48, signatures/map.csv): made-up gold lettering, only for these nine
		local sig=entry.edition=="LEGEND" and entry.player and ({
			["Lionel Messy"]="75401724869327",["Cristiano Ronaldough"]="84594625154799",["Kylian Mbappay"]="98144398075286",
			["Erling Haalandslide"]="132582096962191",["Kev De Brownie"]="139369911528596",["Jude Bellringham"]="98954186759804",
			["Virgil van Dyke"]="128904273505132",["William Salibaba"]="96934803342139",["Tibo Cortwah"]="136273682570388",
		})[entry.player.name]
		if sig then
			local a=Instance.new("ImageLabel")
			a.Name="Autograph"
			a.BackgroundTransparency=1
			a.Image="rbxassetid://"..sig
			a.ScaleType=Enum.ScaleType.Fit
			a.Position=UDim2.fromScale(.1,.44)
			a.Size=UDim2.fromScale(.8,.15)
			a.Rotation=-6
			a.ZIndex=6
			a.Parent=card
		end
	end
	-- your own player-manager card: a gold-to-red frame and a PLAYER-MANAGER ribbon
	if entry.me and card:GetAttribute("CardType")=="Player-Manager" then
		-- GPT's PLAYER MANAGER design is the frame: just the ribbon
		local tag=label(card,"PLAYER-MANAGER",UDim2.fromScale(.84,.06),UDim2.fromScale(.08,.645),Color3.new(1,1,1))
		tag.Name="ManagerRibbon"
		tag.BackgroundTransparency=0
		tag.BackgroundColor3=Color3.fromRGB(200,30,40)
		tag.ZIndex=7
		corner(tag,6)
		outline(tag)
	elseif entry.me then
		corner(card,12)
		local frame=Instance.new("UIStroke")
		frame.Name="ManagerFrame"
		frame.Thickness=5
		frame.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		frame.Color=Color3.new(1,1,1)
		frame.Parent=card
		local g=Instance.new("UIGradient")
		g.Color=ColorSequence.new(Color3.fromRGB(255,214,0),Color3.fromRGB(255,70,40))
		g.Rotation=45
		g.Parent=frame
		table.insert(shinyGradients,g) -- it turns slowly, like the shiny ones
		local tag=label(card,"PLAYER-MANAGER",UDim2.fromScale(.84,.06),UDim2.fromScale(.08,.645),Color3.new(1,1,1))
		tag.Name="ManagerRibbon"
		tag.BackgroundTransparency=0
		tag.BackgroundColor3=Color3.fromRGB(200,30,40)
		tag.ZIndex=7
		corner(tag,6)
		outline(tag)
		local pad=Instance.new("UIPadding")
		pad.PaddingTop,pad.PaddingBottom=UDim.new(.1,0),UDim.new(.1,0)
		pad.Parent=tag
	end
	-- a bright LV ribbon once he's levelled up by playing matches for you
	-- (your own card always shows his level: LV 1 to 30)
	local level=entry.me and entry.level or levelOf(entry.key)
	local lvArt=not entry.me and HEADER_ART._comp.levels[level]
	if level>1 and lvArt then
		-- GPT's level badge (bronze 1 ... diamond 5) where the ribbon was; the words stay for screen readers
		local lv=Instance.new("ImageLabel")
		lv.Name="LevelRibbon"
		lv.BackgroundTransparency=1
		lv.Image=lvArt
		lv.SizeConstraint=Enum.SizeConstraint.RelativeXX
		lv.Size=UDim2.fromScale(.3,.3)
		lv.Position=UDim2.fromScale(.66,.17)
		lv.ZIndex=7
		lv:SetAttribute("Level",level)
		local words=Instance.new("TextLabel")
		words.Name="LevelWords"
		words.BackgroundTransparency=1
		words.TextTransparency=1
		words.Text="LV "..level
		words.Size=UDim2.fromScale(1,1)
		words.Parent=lv
		lv.Parent=card
	elseif level>1 or entry.me then
		local ribbon=label(card,"LV "..level,UDim2.fromScale(.24,.066),UDim2.fromScale(.7,.205),Color3.new(1,1,1))
		ribbon.Name="LevelRibbon"
		ribbon.BackgroundTransparency=0
		ribbon.BackgroundColor3=entry.me and Color3.fromRGB(120,50,200) or level>=Data.MAX_LEVEL and Color3.fromRGB(255,170,0) or Color3.fromRGB(255,95,60)
		ribbon.Rotation=-6
		ribbon.ZIndex=7
		corner(ribbon,6)
		outline(ribbon)
		local pad=Instance.new("UIPadding")
		pad.PaddingTop,pad.PaddingBottom=UDim.new(.12,0),UDim.new(.12,0)
		pad.Parent=ribbon
	end
	if Data.LOOKS and Data.LOOKS.decorate then Data.LOOKS.decorate(card,entry) end -- LOOKS SHOP card frame
	return card
end

-- "LV 3   120 XP (30 to LV 4)" for the squad details
-- (with "  ★ MOTM x3" on the end once he's been Man of the Match: manager.motm from state.motm)
local function levelLine(key)
	local n = manager.motm and manager.motm[key]
	if n and n > 0 then
		manager.motm, n = nil, manager.motm -- just the plain line first...
		local line = levelLine(key)
		manager.motm = n
		return string.format("%s   ★ MOTM x%d", line, n[key])
	end
	local me=Data.isMe(key) and Data.BY_KEY[key]
	if me then
		-- your own card: his long ladder, LV 1 to 30
		local need=Data.ME_XP_LEVELS[me.level+1]
		if not need then
			return string.format("LV %d/%d (TOP LEVEL)   %d XP", me.level, Data.ME_MAX_LEVEL, me.xp)
		end
		return string.format("LV %d/%d   %d XP (%d to LV %d)", me.level, Data.ME_MAX_LEVEL, me.xp, need-me.xp, me.level+1)
	end
	local xp=math.floor(cardXP[key] or 0)
	local level=levelOf(key)
	local nextNeed=Data.XP_LEVELS[level+1]
	if not nextNeed then
		return string.format("LV %d (TOP LEVEL)   %d XP", level, xp)
	end
	return string.format("LV %d   %d XP (%d to LV %d)", level, xp, nextNeed-xp, level+1)
end
-- spin the rainbows and sweep the shine
RunService.RenderStepped:Connect(function()
	local sweep = ((os.clock() * 0.6) % 2) - 1
	for i = #shineGradients, 1, -1 do
		local g = shineGradients[i]
		if g.Parent == nil then
			table.remove(shineGradients, i)
		else
			g.Offset = Vector2.new(sweep * 1.5, 0)
		end
	end
	local angle = (os.clock() * 90) % 360
	for i = #shinyGradients, 1, -1 do
		local g = shinyGradients[i]
		if g.Parent == nil then
			table.remove(shinyGradients, i)
		else
			g.Rotation = angle
		end
	end
end)

------------------------------------------------------------
-- THE GAME SCREENS: Championship Manager style.
-- A manager window over the 3D world: a header, a menu down the
-- side, and screens. Close it to walk about, open it with MANAGER.
------------------------------------------------------------
local THEME = {
	bg = Color3.fromRGB(16, 22, 36),
	panel = Color3.fromRGB(28, 36, 56),
	panel2 = Color3.fromRGB(38, 48, 74),
	rowA = Color3.fromRGB(30, 38, 60),
	rowB = Color3.fromRGB(24, 31, 50),
	header = Color3.fromRGB(12, 44, 100),
	accent = Color3.fromRGB(255, 204, 0),
	text = Color3.fromRGB(232, 236, 245),
	dim = Color3.fromRGB(150, 160, 185),
	good = Color3.fromRGB(80, 200, 110),
	bad = Color3.fromRGB(220, 80, 80),
	draw = Color3.fromRGB(230, 170, 60),
	pitch = Color3.fromRGB(38, 118, 58),
	pitchLine = Color3.fromRGB(200, 235, 200),
	tab = Color3.fromRGB(34, 48, 88), -- the smaller buttons under a menu group
	sel = Color3.fromRGB(64, 200, 190), -- the one you're on
	alt = Color3.fromRGB(32, 120, 110), -- FEEDBACK
}

local StarterGui = game:GetService("StarterGui")
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Dims the 3D world behind the manager window while it's open
local backdrop = Instance.new("ScreenGui")
backdrop.Name = "Backdrop"
backdrop.ResetOnSpawn = false
backdrop.IgnoreGuiInset = true
backdrop.DisplayOrder = 0
local bgFrame = Instance.new("Frame")
bgFrame.Size = UDim2.fromScale(1, 1)
bgFrame.BackgroundColor3 = Color3.new(0, 0, 0)
bgFrame.BackgroundTransparency = 0.45
bgFrame.BorderSizePixel = 0
bgFrame.Parent = backdrop
backdrop.Parent = playerGui

local gui = Instance.new("ScreenGui")
gui.Name = "StickerBook"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- On a computer or tablet everything is laid out on a 1280 x 660 board, scaled
-- to fit the screen. Shrunk onto a phone that's too small to read, so phones
-- get their own board: about 760 x 390, with bigger writing and buttons and
-- less on each screen. PHONE says which one is in use. relayout() picks it.
local DESK_W, DESK_H = 1280, 660
local PHONE_BELOW = 0.72 -- use the phone board if the big one would shrink below this
local PHONE = false
local APP_W, APP_H = DESK_W, DESK_H
local HEAD_H, SIDE_W = 60, 0 -- SIDE_W 0: no side menu any more (THE HAND OF CARDS, 24 Dec)
local CW, CH = APP_W - SIDE_W, APP_H - HEAD_H -- the size of the content area
local currentLayout = nil
playerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor -- phones sideways, like a telly

-- An invisible sheet over the part of the screen clear of notches and rounded corners
local safeGui = Instance.new("ScreenGui")
safeGui.Name = "SafeArea"
safeGui.ResetOnSpawn = false
safeGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
safeGui.DisplayOrder = -1
local safeArea = Instance.new("Frame")
safeArea.Size = UDim2.fromScale(1, 1)
safeArea.BackgroundTransparency = 1
safeArea.Parent = safeGui
safeGui.Parent = playerGui

local app = Instance.new("Frame")
app.Name = "App"
app.Size = UDim2.fromOffset(APP_W, APP_H)
app.AnchorPoint = Vector2.new(0.5, 0.5)
app.Position = UDim2.fromScale(0.5, 0.5)
app.BackgroundTransparency = 1
app.Parent = gui
local fit = Instance.new("UIScale")
fit.Parent = app
-- Words that shrink to fit (TextScaled + UITextSizeConstraint) are capped in SCREEN pixels, but the
-- board is blown up by `fit` on a big screen, so those words came out about two thirds of the size
-- meant (e.g. the Club facts at 10 px on a 1920 screen). Every cap on the board is scaled by
-- fit.Scale, and again whenever the scale changes (tidy-screens). No new top-level locals.
pcall(function() -- pcall: the offline test mocks have no DescendantAdded
	local function apply(c)
		if c:GetAttribute("BaseMax") == nil then
			c:SetAttribute("BaseMax", c.MaxTextSize)
			c:SetAttribute("BaseMin", c.MinTextSize)
		end
		local s = fit.Scale > 0 and fit.Scale or 1
		local most = math.clamp(math.floor(c:GetAttribute("BaseMax") * s + 0.5), 1, 100)
		c.MaxTextSize = most
		c.MinTextSize = math.clamp(math.floor(c:GetAttribute("BaseMin") * s + 0.5), 1, most)
	end
	app.DescendantAdded:Connect(function(d)
		if d:IsA("UITextSizeConstraint") then
			-- a moment later, so the screen has set its sizes first
			task.defer(function()
				if d.Parent then apply(d) end
			end)
		end
	end)
	fit:GetPropertyChangedSignal("Scale"):Connect(function()
		for _, d in ipairs(app:GetDescendants()) do
			if d:IsA("UITextSizeConstraint") and d:GetAttribute("BaseMax") ~= nil then apply(d) end
		end
	end)
end)

local function box(parent, x, y, w, h, color, name)
	local f = Instance.new("Frame")
	f.Name = name or "Box"
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color or THEME.panel
	f.BorderSizePixel = 0
	f.Parent = parent
	-- THE CARD LOOK (24 Dec): a big panel straight on a menu screen is a card like the ones on the home screen: round, with
	-- a thick white edge. Every menu gets it from here; the match, pack opening and small boxes stay as they are.
	if THEME.cards and (color == nil or color == THEME.panel) and w >= 150 and h >= 70 and parent.Name == "Content" then
		THEME.cardEdge(f)
	end
	return f
end
THEME.cardEdge = function(f, px, thick)
	local c = Instance.new("UICorner")
	c.Name = "CardCorner"
	c.CornerRadius = UDim.new(0, px or (PHONE and 10 or 16))
	c.Parent = f
	local e = Instance.new("UIStroke")
	e.Name = "CardEdge"
	e.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	e.Color = Color3.new(1, 1, 1)
	e.Thickness = thick or (PHONE and 2 or 4)
	e.Parent = f
end

local function text(parent, s, x, y, w, h, size, color, font, align)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.Text = s
	t.TextSize = size or 16
	t.Font = font or Enum.Font.Gotham
	t.TextColor3 = color or THEME.text
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.TextWrapped = true
	t.Parent = parent
	return t
end

-- The buttons' own look, drawn here (24 Dec: GPT's yellow / navy / teal button pictures can't take your club's colours):
-- rounded, a lighter edge, a soft shade down the button; a bit lighter under the mouse, darker when pressed.
-- Buttons in any other colour (kit colours, tackle pads...) stay plain.
local function skin(b)
	local art = Instance.new("ImageLabel")
	art.Name = "Skin"
	art.Position = UDim2.fromOffset(0, 0)
	art.Size = UDim2.fromScale(1, 1)
	art.BackgroundTransparency = 1
	art.BorderSizePixel = 0
	art.ZIndex = -5 -- under anything else put on the button
	corner(art, math.clamp(math.floor(b.Size.Y.Offset * 0.3), 5, 14))
	local edge = Instance.new("UIStroke")
	edge.Thickness = PHONE and 1.5 or 2
	edge.Parent = art
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	-- GPT's menu style (assets/menu-style, 28 Dec), drawn here so it takes your club's colours: a light band along the top, a darker
	-- lip along the bottom like a real button. The middle stays the button's own colour
	local function grey(at, v) return ColorSequenceKeypoint.new(at, Color3.fromRGB(v, v, v)) end
	shade.Color = ColorSequence.new({ grey(0, 255), grey(0.8, 244), grey(0.82, 202), grey(1, 194) })
	shade.Parent = art
	local shine = Instance.new("Frame")
	shine.Name = "Shine"
	shine.Position = UDim2.fromOffset(3, 3)
	shine.Size = UDim2.new(1, -6, 0.24, 0)
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = 0.91
	shine.BorderSizePixel = 0
	shine.Parent = art
	corner(shine, math.clamp(math.floor(b.Size.Y.Offset * 0.24), 3, 11))
	-- the line under the tab you're on
	local line = Instance.new("Frame")
	line.Name = "OnLine"
	line.AnchorPoint = Vector2.new(0.5, 1)
	line.Position = UDim2.new(0.5, 0, 1, PHONE and -3 or -4)
	line.Size = UDim2.new(0.86, 0, 0, PHONE and 2 or 3)
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BorderSizePixel = 0
	line.Visible = false
	line.Parent = art
	art.Parent = b
	-- the words sit on top of the picture; they copy the button's own text
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.ZIndex = -4
	label.Parent = b
	local function words()
		label.Text, label.TextColor3, label.TextSize, label.Font = b.Text, b.TextColor3, b.TextSize, b.Font
		label.TextScaled, label.TextWrapped, label.RichText = b.TextScaled, b.TextWrapped, b.RichText
		label.TextXAlignment, label.TextYAlignment, label.TextTruncate = b.TextXAlignment, b.TextYAlignment, b.TextTruncate
	end
	-- own: the screen styles this button itself (see-through etc.). Change events come
	-- a moment late, so compare with what the skin last set rather than using a flag.
	local expected, own = b.BackgroundTransparency, false
	local function look()
		if b:GetAttribute("NoSkin") then art.Visible = false return end -- a picture button (coin toss, next match): its screen looks after it, words too
		local c = b.BackgroundColor3
		local set = not own and (c == THEME.accent or c == THEME.panel2 or c == THEME.tab or c == THEME.sel or c == THEME.alt or c == THEME.bad or b:GetAttribute("CardTab") or b.Text ~= "" and c ~= THEME.header)
		art.Visible, label.Visible = set, set
		if own then return end
		expected = set and 1 or 0
		b.TextTransparency = expected
		b.BackgroundTransparency = expected
		if set then
			local state = b.GuiState
			local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
			if c == THEME.accent and b:GetAttribute("Nav") then c = THEME.sel end
			edge.Color = c:Lerp(white, b:GetAttribute("Lit") and 1 or 0.5)
			art.BackgroundTransparency = 0
			line.Visible = b:GetAttribute("Lit") == true
			art.BackgroundColor3 = state == Enum.GuiState.Press and c:Lerp(black, 0.2) or state == Enum.GuiState.Hover and c:Lerp(white, 0.12) or c
		end
	end
	for _, prop in ipairs({ "Text", "TextColor3", "TextSize", "Font", "TextScaled", "TextWrapped", "RichText", "TextXAlignment", "TextYAlignment", "TextTruncate" }) do
		b:GetPropertyChangedSignal(prop):Connect(words)
	end
	b:GetPropertyChangedSignal("BackgroundColor3"):Connect(look)
	b:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		if not own and b.BackgroundTransparency ~= expected then
			own = true -- someone else set it: leave this button plain
			b.TextTransparency = 0
			look()
		end
	end)
	b:GetPropertyChangedSignal("GuiState"):Connect(look)
	b:GetAttributeChangedSignal("Nav"):Connect(look)
	words()
	look()
end

local function btn(parent, s, x, y, w, h, color, size, textColor)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundColor3 = color or THEME.panel2
	b.BorderSizePixel = 0
	b.Text = s
	b.TextSize = size or 16
	b.Font = Enum.Font.GothamBold
	-- the yellow ones are the ones to press: chunky words, where they fit on the line
	if color == THEME.accent and TextService:GetTextSize(s, size or 16, Enum.Font.GothamBlack, Vector2.new(4000, 100)).X <= w - 14 then
		b.Font = Enum.Font.GothamBlack
	end
	b.TextColor3 = textColor or THEME.text
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, math.clamp(math.floor(h * 0.3), 4, 14))
	skin(b)
	return b
end

local function scroller(parent, x, y, w, h)
	local s = Instance.new("ScrollingFrame")
	s.Position = UDim2.fromOffset(x, y)
	s.Size = UDim2.fromOffset(w, h)
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new()
	s.ScrollBarThickness = 8
	s.Parent = parent
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = s
	return s
end

-- THE DULL SCREENS (Mark, 25 Dec: "Check for dull areas and polish em"): colour from what the game already knows, no new
-- pictures. One colour for each line of the team, a club's own colour behind its badge, and grass that looks mown.
THEME.line = { GK = Color3.fromRGB(226, 142, 32), DEF = Color3.fromRGB(38, 118, 200), MID = Color3.fromRGB(40, 150, 84), FWD = Color3.fromRGB(206, 58, 66) }
THEME.roleChip = function(parent, role, x, y, w, h, size)
	local chip = box(parent, x, y, w, h, THEME.line[Data.ROLE_LINE[role] or role] or THEME.tab, "PosChip")
	corner(chip, math.floor(h * 0.35))
	text(chip, role, 0, 0, w, h, size, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	return chip
end
-- a club's colour, always dark enough for white words on top. Clubs in white, grey or black use their second colour if
-- that's a brighter one (they'd all be the same grey card).
THEME.clubColour = function(club)
	local kit = club.kit or { shirt = { 90, 110, 140 } }
	local function vivid(t) return t and math.max(t[1], t[2], t[3]) - math.min(t[1], t[2], t[3]) or 0 end
	local c = rgb(vivid(kit.shirt) < 60 and vivid(kit.trim) >= 60 and kit.trim or kit.shirt)
	local light = c.R * 0.3 + c.G * 0.6 + c.B * 0.1
	return light > 0.42 and c:Lerp(Color3.new(0, 0, 0), 1 - 0.42 / light) or c
end
THEME.badgeByName = function(parent, name, x, y, size, style) -- style = another player's club, if the server sent it
	for _, c in ipairs(Data.CLUBS) do
		if c.name == name then
			local cell = box(parent, x, y, size, size, rgb(c.kit.shirt), "ClubBadge")
			Crests.mount(cell, c, CREST_IMAGES)
			return cell
		end
	end
	if name and name == manager.clubName and manager.style then -- your own club: the badge you made
		return Badge.mount(parent, Data.style(manager.style), x, y, size)
	end
	if type(style) == "table" then return Badge.mount(parent, Data.style(style), x, y, size) end
end
-- a scroller that lays its things out in rows (tiles w x h)
THEME.tiles = function(parent, x, y, w, h, tileW, tileH, gap)
	local s = scroller(parent, x, y, w, h)
	s:FindFirstChildOfClass("UIListLayout"):Destroy()
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.fromOffset(tileW, tileH)
	g.CellPadding = UDim2.fromOffset(gap, gap)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = s
	return s
end
-- a pitch from above: mown stripes and white lines (areaH = how deep the penalty areas are)
THEME.markPitch = function(pitch, w, h, areaH)
	local bands = 9 -- odd, so the round corners stay clean
	for i = 2, bands, 2 do
		local y0 = math.floor(h * (i - 1) / bands)
		box(pitch, 0, y0, w, math.floor(h * i / bands) - y0, Color3.new(1, 1, 1), "Mown").BackgroundTransparency = 0.92
	end
	local function ring(x, y, rw, rh, round)
		local f = box(pitch, x, y, rw, rh, THEME.pitchLine, "Marking")
		f.BackgroundTransparency = 1
		if round then corner(f, math.floor(rh / 2)) end
		local e = Instance.new("UIStroke")
		e.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		e.Color, e.Thickness, e.Transparency = THEME.pitchLine, 2, 0.35
		e.Parent = f
	end
	local m = PHONE and 6 or 10
	ring(m, m, w - m * 2, h - m * 2)
	box(pitch, m, math.floor(h / 2) - 1, w - m * 2, 2, THEME.pitchLine, "Halfway").BackgroundTransparency = 0.35
	local r = math.floor(h * 0.13)
	ring(math.floor(w / 2) - r, math.floor(h / 2) - r, r * 2, r * 2, true)
	local aw, six = math.floor(w * 0.44), math.floor(w * 0.2)
	for _, top in ipairs({ true, false }) do
		ring(math.floor((w - aw) / 2), top and m or h - m - areaH, aw, areaH)
		ring(math.floor((w - six) / 2), top and m or h - m - math.floor(areaH * 0.4), six, math.floor(areaH * 0.4))
	end
end

-- A piece of uploaded artwork, kept in proportion (nothing if it isn't set)
local function picture(parent, image, x, y, w, h, name)
	if image == "" then
		return nil
	end
	local i = Instance.new("ImageLabel")
	i.Name = name
	i.BackgroundTransparency = 1
	i.Position = UDim2.fromOffset(x, y)
	i.Size = UDim2.fromOffset(w, h)
	i.Image = image
	i.ScaleType = Enum.ScaleType.Fit
	i.Parent = parent
	return i
end

-- A club's logo, or its plain kit-colour badge if there isn't one yet
local function clubBadge(parent, club, x, y, size)
	local kit = club.kit or Data.MY_KIT
	local badge = box(parent, x, y, size, size, rgb(kit.shirt), "ClubBadge")
	Crests.mount(badge, club, CREST_IMAGES)
	return badge
end

local currentScreen = nil
-- a room picture filling parent (or the given area), behind everything else at that level
local function scenePlate(parent, key, z, x, y, w, h)
	local art = SCENE_ART[key]
	if not art then
		return nil
	end
	local i = Instance.new("ImageLabel")
	i.Name = "ScenePlate"
	i.BackgroundTransparency = 1
	i.Image = art[PHONE and "phone" or "desk"]
	i.ScaleType = Enum.ScaleType.Crop
	i.Active = false
	if w then
		i.Position, i.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	else
		i.Size = UDim2.fromScale(1, 1)
	end
	i.ZIndex = z or 0
	i.Parent = parent
	return i
end
-- A screen's title: a white-edged plate in the colour of its card on the home screen (YOUR TEAM blue, PACKS purple,
-- YOUR CLUB green, games orange), with that screen's own picture. (Until 24 Dec: GPT's header bars, every one a different
-- colour and shape; HEADER_ART still holds them.) The Name HeaderArt stays: pack opening finds it.
local function title(parent, s)
	local x, y, h, size = PHONE and 8 or 18, PHONE and 3 or 6, PHONE and 30 or 42, PHONE and 18 or 25
	if currentScreen and THEME.partColour then
		local colour = THEME.partColour(currentScreen)
		local sheet = THEME.act and THEME.act(currentScreen)
		local iconW = sheet and math.floor(h * 0.95) or 0
		local pad = math.floor(h * 0.4)
		local function widthFor(words)
			local textW = TextService:GetTextSize(words, size, Enum.Font.GothamBlack, Vector2.new(2000, h)).X
			return math.min(CW - x * 2, textW + pad * 2 + iconW + 6)
		end
		local w = widthFor(s)
		local bar = Instance.new("Frame")
		bar.Name = "HeaderArt"
		bar.BackgroundColor3 = colour
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromOffset(x, y)
		bar.Size = UDim2.fromOffset(w, h)
		bar.Rotation = PHONE and 0 or -1
		bar.Parent = parent
		THEME.cardEdge(bar, PHONE and 9 or 13, PHONE and 2 or 3)
		if sheet then
			local i = Instance.new("ImageLabel")
			i.Name = "TitlePicture"
			i.BackgroundTransparency = 1
			i.Image = sheet[1]
			i.ImageRectOffset, i.ImageRectSize = sheet[2], Vector2.new(128, 128)
			i.ScaleType = Enum.ScaleType.Fit
			i.Position = UDim2.fromOffset(math.floor(pad * 0.5), math.floor(h * 0.08))
			i.Size = UDim2.fromOffset(math.floor(h * 0.84), math.floor(h * 0.84))
			i.Parent = bar
		end
		local t = text(bar, s, pad + iconW, 0, w - pad * 2 - iconW + 4, h, size, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(10, 16, 40)
		stroke.Thickness = PHONE and 1.5 or 2
		stroke.Transparency = 0.3
		stroke.Parent = t
		-- some screens change their title as they go (opening a pack): the plate grows to fit
		t:GetPropertyChangedSignal("Text"):Connect(function()
			local nw = widthFor(t.Text)
			bar.Size = UDim2.fromOffset(nw, h)
			t.Size = UDim2.fromOffset(nw - pad * 2 - iconW + 4, h)
		end)
		return t
	end
	if PHONE then
		return text(parent, s, 12, 4, CW - 24, 30, 18, THEME.accent, Enum.Font.GothamBlack)
	end
	return text(parent, s, 24, 10, 900, 36, 26, THEME.accent, Enum.Font.GothamBlack)
end


local function starText(n)
	return string.rep("★", n) .. string.rep("☆", 5 - n)
end

local LINE_NAMES = { GK = "GK", DEF = "DEF", MID = "MID", FWD = "ST" }

------------------------------------------------------------
-- HEADER, MENU AND CONTENT AREA
------------------------------------------------------------
local header = box(app, 0, 0, APP_W, 60, THEME.header, "Header")
local clubMark,clubKey
local clubLabel = text(header, string.upper(Data.MY_TEAM_NAME), 68, 0, 365, 60, 28, THEME.accent, Enum.Font.GothamBlack)
clubLabel.TextTruncate = Enum.TextTruncate.AtEnd
local statusLabel = text(header, "", 440, 0, 760, 60, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
local closeB = btn(header, "X", APP_W - 52, 10, 40, 40, THEME.bad, 20)
closeB.Name = "CloseManager"

local sidebar = box(app, 0, 0, 800, HEAD_H, THEME.header, "Menu") -- HOME and this part's tabs, inside the header (screens.placeMenu)
sidebar.BackgroundTransparency = 1

-- The button that brings the manager window back when you're walking about
local openGui = Instance.new("ScreenGui")
openGui.Name = "ManagerButton"
openGui.ResetOnSpawn = false
openGui.DisplayOrder = 2
openGui.Parent = playerGui
local openB = Instance.new("TextButton")
openB.Name = "OpenManager"
openB.Size = UDim2.fromOffset(200, 54)
openB.AnchorPoint = Vector2.new(0.5, 1)
openB.Position = UDim2.new(0.5, 0, 1, -16)
openB.BackgroundColor3 = THEME.header
openB.Text = "MANAGER"
openB.TextSize = 22
openB.Font = Enum.Font.GothamBlack
openB.TextColor3 = THEME.accent
openB.Parent = openGui
corner(openB, 8)
local openStroke = Instance.new("UIStroke")
openStroke.Color = THEME.accent
openStroke.Thickness = 2
openStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- round the button, not the letters
openStroke.Parent = openB
local content = box(app, SIDE_W, HEAD_H, CW, CH, THEME.bg, "Content")
content.ClipsDescendants = true

-- YOUR CLUB'S COLOURS on the menus (Mark, 24 Dec), from your home kit. Screens read THEME as they're drawn (saving a kit
-- redraws yours); what stays up the whole time (header, side menu, MANAGER button) is recoloured here, part by part.
function THEME.wear(style)
	local kit = Data.strip(style, "home")
	local key = table.concat(kit.shirt, " ") .. "/" .. table.concat(kit.trim, " ")
	if key == THEME.worn then return end
	THEME.worn = key
	local new = {}
	for name, c in pairs(Data.menuColours(kit.shirt, kit.trim)) do
		local fresh = rgb(c)
		new[tostring(THEME[name])] = fresh
		THEME[name] = fresh
	end
	local function paint(o)
		for _, prop in ipairs(o:IsA("UIStroke") and { "Color" } or o:IsA("GuiObject") and { "BackgroundColor3", "TextColor3" } or {}) do
			if prop ~= "TextColor3" or o:IsA("TextLabel") or o:IsA("TextButton") then
				local c = new[tostring(o[prop])]
				if c then o[prop] = c end
			end
		end
	end
	for _, top in ipairs({ header, sidebar, openGui }) do
		paint(top)
		for _, o in ipairs(top:GetDescendants()) do
			-- (a drawn button colours its own Skin and Label: painting those too turned HOME the wrong colour)
			if o.Name ~= "Skin" and o.Name ~= "Label" and o.Parent.Name ~= "Skin" and not (clubMark and o:IsDescendantOf(clubMark)) then paint(o) end -- (your badge keeps its own colours)
		end
	end
	content.BackgroundColor3 = THEME.bg
end

-- All of this comes from the server
local packs = 0
local collection = {} -- key -> { count = n, shiny = n }
local saving = true
local coins = 0
local packPrice = 150
local legendPacks = 0 -- LEGENDARY PACKS bought with coins, not opened yet
local legendPrice = 2500
-- every pack level: packs bought and not opened yet, and its price (the server sends both)
local tierPacks = { normal = 0, silver = 0, gold = 0, legend = 0, classic = 0 }
local tierPrices = {}
for _, t in ipairs(Data.PACK_TIERS) do tierPrices[t.id] = t.price end
local record = { played = 0, won = 0, drawn = 0, lost = 0 }
local team = nil -- { formation = "4-4-2", slots = { 11 sticker keys } }
local history = {}
local ground = { stands = 0, lights = 0, screen = 0, shop = 0 }
local upgrades = {}
local gateMoney = 0
local locked = false -- true while a pack or a match is playing out
local injuries = {} -- sticker key -> matches still to miss (injured, or suspended: manager.suspended)
local streak = { day = 0, count = 0 } -- daily login streak
local fitness = {} -- sticker key -> fitness 0 to 100 (missing means fully fit)
local function fitOf(key)
	return math.floor(fitness[key] or 100)
end
local function fitColour(fit)
	return fit >= 80 and Color3.fromRGB(80, 200, 110) or fit >= 60 and Color3.fromRGB(230, 170, 60) or Color3.fromRGB(220, 80, 80)
end
local sellPrices = { 3, 6, 12, 30, 150 }

local function collectedCount()
	local n = 0
	for _ in pairs(collection) do
		n += 1
	end
	return n
end

-- Shrink the club name until it fits its space on one line (never below 11)
local function fitClubName()
	local full = PHONE and 18 or 28
	local room = clubLabel.Size.X.Offset
	local size = full
	while size > 11 and TextService:GetTextSize(clubLabel.Text, size, clubLabel.Font, Vector2.new(4000, 200)).X > room do
		size -= 1
	end
	clubLabel.TextSize = size
end
clubLabel:GetPropertyChangedSignal("Text"):Connect(fitClubName)

local function refreshHeader()
	local packs = 0 -- every kind of pack you have, like the PACKS card (it only counted the free ones)
	for _, n in pairs(tierPacks) do packs += n end
	-- (no clock for the next free pack: Mark, 24 Dec, "I don't like the timer. It makes me feel predatory.")
	if THEME.navOn then -- HOME and the tabs are in the header: just the coins and packs beside them
		statusLabel.TextSize = PHONE and 12 or 16
		statusLabel.Text = string.format(PHONE and "COINS %d\nPACKS %d" or "COINS  %d     PACKS  %d", coins, packs)
		return
	end
	if not PHONE then statusLabel.TextSize = 16 end
	if PHONE then
		-- one short line on a phone; the record is on the Club screen
		statusLabel.Text = string.format("COINS %d   PACKS %d%s",
			coins, packs, saving and "" or "   NOT SAVING!")
		-- it's lined up on the right, so when it's too long it runs over the club's name: shrink it to its own space
		local size, room = 14, statusLabel.Size.X.Offset
		while size > 9 and TextService:GetTextSize(statusLabel.Text, size, statusLabel.Font, Vector2.new(4000, 200)).X > room - 4 do
			size -= 1
		end
		statusLabel.TextSize = size
		return
	end
	statusLabel.Text = string.format("COINS  %d     PACKS  %d     P %d  W %d  D %d  L %d%s",
		coins, packs, record.played, record.won, record.drawn, record.lost,
		saving and "" or "     (NOT SAVING!)")
end

--------------------------------------------------------
-- The league-table TV in the world (ChatGPT's art). Each player sees their own
-- division on both faces; nobody else's names or badges. Positions from GPT's
-- league-tv-layout.json on a 1200 x 670 face.
--------------------------------------------------------
local LEAGUE_TV_FACE = "rbxassetid://116448951314121"
local tvFaces = { sides = { { "Display -Z", Enum.NormalId.Front }, { "Display +Z", Enum.NormalId.Back } } }
-- Put the faces on the TV that's in the world now. A phone only has the parts near you (30 Dec, Mark's own phone: a blank
-- screen), so the TV can come late, or go and come back as you walk about: looked at once a second (near the end of this script), never redrawn for it.
function tvFaces.hang()
	local tv = workspace:FindFirstChild("LeagueTableTV")
	for _, side in ipairs(tvFaces.sides) do
		local face, screen = tvFaces[side[1]], tv and tv:FindFirstChild(side[1])
		if face and screen and face.Adornee ~= screen then face.Adornee = screen end
	end
end
local function drawLeagueTV()
	local s = manager.season
	local rows = manager.ranking
	-- only when the table has changed (Mark 21 Dec, "make sure nothing is slowing the game down"): the state comes
	-- after every coin, pack and match, and this rebuilds both faces with six badges
	local sig = { tostring(s and s.division), tostring(s and s.number), tostring(manager.clubName), manager.style and Badge.key(Data.style(manager.style)) or "" }
	for i, r in ipairs(rows or {}) do
		if i > 6 then break end
		sig[#sig + 1] = table.concat({ tostring(r.name), tostring(r.played), tostring(r.diff), tostring(r.points) }, "|")
	end
	sig = table.concat(sig, ";")
	local live = tvFaces["Display -Z"]
	if sig == tvFaces.sig and live and live.Parent then return tvFaces.hang() end
	tvFaces.sig = sig
	for _, side in ipairs(tvFaces.sides) do
		do -- (drawn whether or not the TV is here yet: tvFaces.hang puts it up)
			local gui = tvFaces[side[1]]
			if not gui or not gui.Parent then
				gui = Instance.new("SurfaceGui")
				gui.Name = "LeagueTVFace"
				gui.ResetOnSpawn = false
				gui.Face = side[2]
				gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
				gui.CanvasSize = Vector2.new(1200, 670)
				gui.LightInfluence = 0
				gui.Brightness = 1.6 -- a lit screen, so it reads in daylight
				gui.MaxDistance = 260
				gui.Parent = localPlayer:WaitForChild("PlayerGui")
				tvFaces[side[1]] = gui
			end
			gui:ClearAllChildren()
			local face = Instance.new("ImageLabel")
			face.Name = "Face"
			face.Size = UDim2.fromScale(1, 1)
			face.BackgroundTransparency = 1
			face.Image = LEAGUE_TV_FACE
			face.Parent = gui
			local white = Color3.fromRGB(245, 248, 255)
			local logo = Instance.new("ImageLabel")
			logo.BackgroundTransparency = 1
			logo.Image = LOGO_IMAGE
			logo.ScaleType = Enum.ScaleType.Fit
			logo.Position = UDim2.fromOffset(30, 28)
			logo.Size = UDim2.fromOffset(86, 70)
			logo.Parent = face
			text(face, "LEAGUE TABLE", 149, 38, 500, 56, 48, white, Enum.Font.GothamBlack)
			local columns = Color3.fromRGB(150, 205, 220)
			text(face, "#", 34, 138, 60, 32, 22, columns, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			text(face, "CLUB", 172, 138, 300, 32, 22, columns, Enum.Font.GothamBlack)
			for _, c in ipairs({ { "P", 826 }, { "GD", 947 }, { "PTS", 1086 } }) do
				text(face, c[1], c[2] - 60, 138, 120, 32, 22, columns, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			end
			if not s or not rows or #rows == 0 then
				local wait = text(face, "WAITING FOR SEASON STANDINGS", 349, 283, 501, 149, 30, white, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				wait.BackgroundColor3 = Color3.fromRGB(19, 37, 61)
				wait.BackgroundTransparency = 0
				corner(wait, 14)
			else
				text(face, "DIVISION " .. s.division, 911, 30, 240, 38, 30, white, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				text(face, "SEASON " .. (s.number or 1), 911, 64, 240, 26, 20, columns, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
				local rowY = { 208, 277, 346, 415, 484, 553 }
				local ink = Color3.fromRGB(14, 22, 40)
				for i, r in ipairs(rows) do
					local cy = rowY[i]
					if not cy then break end
					local mine = r.name == manager.clubName
					if mine then
						local glow = box(face, 21, cy - 30, 1158, 60, Color3.fromRGB(0, 0, 0), "YourRow")
						glow.BackgroundTransparency = 1
						corner(glow, 8)
						local ring = Instance.new("UIStroke")
						ring.Color = Color3.fromRGB(64, 226, 205)
						ring.Thickness = 4
						ring.Parent = glow
						local tag = text(face, "YOUR CLUB", 652, cy - 14, 114, 28, 16, ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
						tag.BackgroundColor3 = Color3.fromRGB(64, 226, 205)
						tag.BackgroundTransparency = 0
						corner(tag, 8)
					end
					text(face, tostring(i), 34, cy - 22, 60, 44, 28, i <= 2 and ink or white, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					-- badge: your own design on your row, the club crest for everyone else
					if mine and manager.style then
						Badge.mount(face, Data.style(manager.style), 106, cy - 22, 44)
					else
						local club
						for _, c in ipairs(Data.CLUBS) do if c.name == r.name then club = c break end end
						clubBadge(face, club or { name = r.name, kit = { shirt = { 90, 110, 140 } } }, 106, cy - 22, 44)
					end
					local name = text(face, r.name, 172, cy - 22, mine and 461 or 590, 44, 28, white, Enum.Font.GothamBlack)
					name.TextWrapped = false
					name.TextTruncate = Enum.TextTruncate.AtEnd
					text(face, tostring(r.played or 0), 766, cy - 22, 120, 44, 28, white, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					local d = r.diff or 0
					text(face, (d > 0 and "+" or "") .. d, 887, cy - 22, 120, 44, 28,
						d > 0 and Color3.fromRGB(110, 230, 150) or d < 0 and Color3.fromRGB(255, 120, 120) or white,
						Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					text(face, tostring(r.points or 0), 1026, cy - 22, 120, 44, 30, Color3.fromRGB(255, 214, 90), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				end
				-- top two go up (not from division 1), bottom one goes down (not from division 3)
				local chips = {}
				if s.division > 1 then table.insert(chips, { "TOP TWO GO UP", 197, Color3.fromRGB(64, 226, 205) }) end
				if s.division < 3 then table.insert(chips, { "BOTTOM ONE GOES DOWN", 250, Color3.fromRGB(255, 120, 120) }) end
				local x = 26
				for _, c in ipairs(chips) do
					local chip = text(face, c[1], x, 613, c[2], 35, 17, ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					chip.BackgroundColor3 = c[3]
					chip.BackgroundTransparency = 0
					corner(chip, 10)
					x += c[2] + 17
				end
				text(face, "P PLAYED    GD GOAL DIFFERENCE    PTS POINTS", 640, 613, 534, 35, 17, columns, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
			end
		end
	end
	tvFaces.hang()
end

local meEntry -- your own player-manager card (Data.registerMe, from state.me)
local function applyState(state)
	if not state then
		return
	end
	state.designDraft, state.typedNames = manager.designDraft, manager.typedNames -- (EDIT CLUB's unsaved changes: only this screen has them)
	manager=state
	if type(state.clubName) == "string" then
		-- your starting lads' cards carry your club's CURRENT name everywhere (some screens read club.name directly)
		for _, e in ipairs(Data.STARTERS or {}) do e.club.name = state.clubName end
	end
	if state.me then
		meEntry = Data.registerMe(state.me) -- first, so team slots with you in them can find you
	end
	task.spawn(function()
		local ok, err = pcall(drawLeagueTV)
		if not ok then warn("[LeagueTV] " .. tostring(err)) end
	end)
	local style=Data.style(state.style)
	THEME.wear(style)
	local design=Badge.key(style)
	if design~=clubKey then
		if clubMark then clubMark:Destroy() end
		local size = header.Size.Y.Offset - 12
		clubMark=Badge.mount(header,style,clubLabel.Position.X.Offset - size - 8,6,size)
		if clubMark then clubMark.Visible=not THEME.navOn end
		clubKey=design
	end
	packs = state.packs
	collection = state.collection
	saving = state.saving
	coins = state.coins or coins
	packPrice = state.packPrice or packPrice
	legendPacks = state.legendPacks or 0
	legendPrice = state.legendPrice or legendPrice
	tierPacks.normal, tierPacks.legend = packs or 0, legendPacks
	tierPacks.silver, tierPacks.gold = state.silverPacks or 0, state.goldPacks or 0
	tierPacks.classic = state.classicPacks or 0
	tierPrices.normal, tierPrices.legend = packPrice, legendPrice
	for id, info in pairs(type(state.tiers) == "table" and state.tiers or {}) do
		if type(info) == "table" and tierPrices[id] then tierPrices[id] = tonumber(info.price) or tierPrices[id] end
	end
	record = state.record or record
	team = state.team or team
	history = state.history or history
	ground = state.ground or ground
	upgrades = state.upgrades or upgrades
	gateMoney = state.gateMoney or gateMoney
	-- red card bans and Man of the Match counts live in manager (no more top-level locals here)
	manager.suspended = state.suspended or {}
	manager.motm = state.motm or {}
	manager.careers = state.careers or {}
	injuries = table.clone(state.injuries or {})
	for key, left in pairs(manager.suspended) do
		injuries[key] = math.max(injuries[key] or 0, left) -- banned men can't be picked either
	end
	streak = state.streak or streak
	fitness = state.fitness or {}
	cardXP = state.xp or {}
	sellPrices = state.sellPrices or sellPrices
	if state.clubName then
		clubLabel.Text = string.upper(state.clubName)
	end
	-- YOUR TEAM'S STARS, small, under the club name (Mark, 20 Dec): from the rating the server already works out
	-- for your picked eleven (manager.fairPay.rating: levels and out-of-position men in, as match pay / GIANT KILLER)
	do
		local tag = header:FindFirstChild("TeamStars")
		if not tag then
			tag = text(header, "", 0, 0, 200, 16, PHONE and 11 or 14, THEME.accent, Enum.Font.GothamBlack)
			tag.Name = "TeamStars"
			tag.Visible = not THEME.navOn
			local pad = Instance.new("UIPadding") -- lifts the name a little to make room under it
			pad.Name = "StarRoom"
			pad.PaddingBottom = UDim.new(0, PHONE and 12 or 16)
			pad.Parent = clubLabel
			local function place()
				local h = clubLabel.Size.Y.Offset
				tag.Position = UDim2.fromOffset(clubLabel.Position.X.Offset, math.floor(h / 2 + (PHONE and 3 or 6)))
				tag.Size = UDim2.fromOffset(clubLabel.Size.X.Offset, PHONE and 13 or 16)
			end
			for _, prop in ipairs({ "Position", "Size" }) do
				clubLabel:GetPropertyChangedSignal(prop):Connect(place)
			end
			place()
		end
		local rating = type(manager.fairPay) == "table" and tonumber(manager.fairPay.rating)
		local n = rating and Data.starsFor(math.floor(rating + 0.5))
		tag.Text = n and starText(n) or ""
	end
	refreshHeader()
end

local function ownedEntries()
	local list = {}
	if meEntry then
		table.insert(list, meEntry) -- you
	end
	for _, e in ipairs(Data.STARTERS) do
		table.insert(list, e)
	end
	for _, e in ipairs(ALL) do
		local rec = collection[e.key]
		if rec and rec.count > 0 then
			table.insert(list, e)
		end
	end
	-- young prospects (SCOUT) aren't in ALL: they're only in your collection
	for k, rec in pairs(collection) do
		if rec.count > 0 and string.sub(k, 1, 9) == "PROSPECT|" and Data.BY_KEY[k] then
			table.insert(list, Data.BY_KEY[k])
		end
	end
	return list
end

local function inTeam(key)
	if not team then
		return nil
	end
	for i, k in ipairs(team.slots) do
		if k == key then
			return i
		end
	end
	return nil
end

local function setTeam(formation, slots, style)
	local ok, state = pcall(function()
		return SetTeamRemote:InvokeServer(formation, slots, style or (team and team.style))
	end)
	if ok and state then
		applyState(state)
		return true
	end
	return false
end

local screens = {}
-- PLAYER CAREERS (22 Dec): "24 GAMES  ·  12 GOALS  ·  1 TROPHY" for your club (season, cup and challenge matches; not friendlies)
function screens.careerLine(key)
	local c = manager.careers or {}
	local function n(field) return c[field] and c[field][key] or 0 end
	local apps, goals, won = n("apps"), n("goals"), n("honours")
	if apps + goals + won == 0 then return "NO GAMES FOR YOU YET" end
	local line = string.format("%d GAME%s  ·  %d GOAL%s", apps, apps == 1 and "" or "S", goals, goals == 1 and "" or "S")
	return won > 0 and string.format("%s  ·  %d TROPH%s", line, won, won == 1 and "Y" or "IES") or line
end
-- A PLAYER'S OWN CELEBRATION (Mark, 25 Dec): 10 goals for you and you pick one that's only his. Which move does this scorer do?
function screens.celebOf(name, xi)
	local c = manager.celebs or {}
	local found
	for key, move in pairs(c.his or {}) do
		local e = Data.BY_KEY[key]
		if e and e.player.name == name then found = found or move end
	end
	for _, m in ipairs(found and xi or {}) do -- (two cards of the same man: the one that's playing)
		if m.name == name and m.key then
			local own = c.his[m.key]
			return own or c.pick
		end
	end
	return found or c.pick
end
-- "OWN CELEBRATION  7/10 GOALS" / "PICK HIS CELEBRATION" / "HIS CELEBRATION: THE DAB", and how many goals he has
function screens.ownCelebWords(key)
	local c = manager.celebs or {}
	local need = c.hisGoals or 10
	local got = manager.careers and manager.careers.goals and manager.careers.goals[key] or 0
	local mv = Celebs and Celebs.BY_KEY[(c.his or {})[key] or ""]
	if got < need then return string.format("OWN CELEBRATION: %d/%d GOALS", got, need), got, false end
	return mv and "HIS CELEBRATION: " .. mv.name or "PICK HIS CELEBRATION!", got, true
end
-- MATCHDAY-AND-SUPPORTERS ART (branch supporters-art): Data.MATCHDAY_ART[folder][name] = image id.
-- screens.mdsArt(folder, name) gives the id ("" if missing). screens.btnIcon(b, folder, name) puts a small
-- picture left of a button's words (only when there's room; the words stay live, the Name and size don't
-- change). screens.mdsPic(parent, folder, name, x, y, w, h, nameOf) is a plain fitted picture.
-- Fields on screens, not new top-level locals (Luau local limit).
screens.mdsArt = function(folder, name)
	local art = Data.MATCHDAY_ART
	local group = art and art[folder]
	return group and group[name] or ""
end
-- a picture off one of the packed sheets (Data.SHEETS), or nil if the sheet isn't uploaded. cellOn puts one on a picture that's there.
screens.cellOn = function(i, name)
	local image, at, size = Data.cell(name)
	if not (image and i) then return false end
	i.Image, i.ImageRectOffset, i.ImageRectSize = image, at, size
	return true
end
-- a picture from Data.ART laid UNDER what's on its parent, or nil if it isn't uploaded (then the plain colours stay).
-- slice = the nine-slice middle, size = how much smaller its corners are drawn
screens.under = function(parent, key, x, y, w, h, slice, size)
	local i = picture(parent, Data.art(key), x, y, w, h, "Art_" .. key)
	if not i then return nil end
	i.ZIndex = 0
	i.ScaleType = Enum.ScaleType.Stretch
	if slice then i.ScaleType, i.SliceCenter, i.SliceScale = Enum.ScaleType.Slice, slice, size or 1 end
	return i
end
-- GPT's stadium behind the league table and the fixtures, with a navy wash so the words read
screens.leagueBack = function(name, x, y, w, h)
	local back = screens.under(content, PHONE and "league-stadium-phone" or "league-stadium-desktop", 0, 0, CW, CH)
	if back then
		back.ScaleType = Enum.ScaleType.Crop
		local wash = box(content, 0, 0, CW, CH, Color3.fromRGB(8, 14, 34), "LeagueWash")
		wash.BackgroundTransparency = 0.67
		wash.ZIndex = 0
	end
	local sheet = box(content, x, y, w, h, THEME.panel, name)
	if screens.under(sheet, "league-sheet", 0, 0, w, h, Rect.new(24, 24, 276, 196), PHONE and 0.6 or 1) then sheet.BackgroundTransparency = 1 end
	return sheet
end
screens.leagueRow = function(row, kind, w, h)
	local art = screens.under(row, "league-" .. kind, 0, 0, w, h, Rect.new(64, 16, 896, 48), h / 64)
	if art then row.BackgroundTransparency = 1 end
	return art
end
screens.cellPic = function(parent, name, x, y, w, h, nameOf)
	local image = Data.cell(name)
	local i = image and picture(parent, image, x, y, w, h, nameOf or "SheetPicture")
	screens.cellOn(i, name)
	return i
end
screens.mdsPic = function(parent, folder, name, x, y, w, h, nameOf)
	local image = screens.mdsArt(folder, name)
	if image == "" or not parent then
		return nil
	end
	local i = Instance.new("ImageLabel")
	i.Name = nameOf or "MatchdayArt"
	i.BackgroundTransparency = 1
	i.Position = UDim2.fromOffset(x, y)
	i.Size = UDim2.fromOffset(w, h)
	i.Image = image
	i.ScaleType = Enum.ScaleType.Fit
	i.Parent = parent
	return i
end
-- folder "act" = GPT's action sheet (128 px cells): name = one of these
screens.ACT = { SEASON = 0, PLAY = 1, CUPS = 2, TACTICS = 3, SQUAD = 4, PACKS = 5, BOOK = 6, MARKET = 7, GROUND = 8, DESIGN = 9, CELEBS = 10, SCOUT = 11,
	TOUR = 8, ALBUM = 6, SHOP = 5, ODDS = 5, TRADES = 7, -- (the nearest picture there is)
	close = 12, done = 13, block = 14, help = 15, feedback = 16, waiting = 17, incoming = 18, undo = 19 }
-- GPT's menu pictures (27 Dec, assets/ui/league-hand, packed by tools/pack_menu_icons.py: 8 across, 128 px cells), a picture for
-- every screen. Until the sheet is uploaded (Data.ART "menu-icons" = "") the action sheet's are used.
screens.MENU_ICONS = {}
for i, name in ipairs(string.split("CLUB,SQUAD,BOOK,GROUND,SHOP,TRADES,DESIGN,MARKET,SEASON,LEAGUETABLE,FIXTURELIST,SCOUT,TROPHIES,PLAY,ACHIEVEMENTS,MISSIONS,OVERVIEW,YOURPLAYER,TACTICS,TOUR,CUPS,CL,MATCH,PACKS,CREDITS,ODDS,OPENING,LOOKS,ALBUM,CELEBS,KITS,BADGES,WELCOME,NEWCLUB,HUB,FEEDBACK,HISTORY,SETTINGS", ",")) do screens.MENU_ICONS[name] = i - 1 end
screens.MENU_ICONS.MINIGAMES, screens.MENU_ICONS.MYCLUB = screens.MENU_ICONS.HUB, screens.MENU_ICONS.CLUB
screens.ACT.MINIGAMES, screens.ACT.MYCLUB = screens.ACT.PLAY, screens.ACT.GROUND
THEME.act = function(name)
	local own, new = screens.MENU_ICONS[name], Data.art("menu-icons")
	if own and new ~= "" then return { new, Vector2.new(own % 8 * 128, math.floor(own / 8) * 128) } end
	local cell, sheet = screens.ACT[name], Data.art("act-icons")
	return cell and sheet ~= "" and { sheet, Vector2.new(cell % 4 * 128, math.floor(cell / 4) * 128) } or nil
end
screens.btnIcon = function(b, folder, name)
	local cell = folder == "act" and THEME.act(name) or nil
	local image = folder == "act" and (cell and cell[1] or "") or screens.mdsArt(folder, name)
	if cell and b then -- (these are set again whenever the menu is laid out)
		local was, words0 = b:FindFirstChild("BtnIcon"), b:FindFirstChild("Label")
		if was then was:Destroy() end
		if words0 then words0.Position = UDim2.new() end
	end
	if image == "" or not b then
		return nil
	end
	local old = b:FindFirstChild("BtnIcon")
	if old then
		old:Destroy()
	end
	local w, h = b.Size.X.Offset, b.Size.Y.Offset
	local size = math.floor(math.min(h * 0.62, 28))
	local words = #b.Text * b.TextSize * 0.62
	if size < 12 or size + 4 + words > w - 8 then
		return nil -- no room: words only
	end
	local label = b:FindFirstChild("Label")
	local skinned = label and label.Visible
	local x0 = math.floor((w - (size + 4 + words)) / 2)
	if not skinned and x0 < 4 then
		return nil -- plain button text stays centred, so the picture must fit in the margin
	end
	if not skinned then
		x0 = math.max(4, math.floor((w - words) / 2) - size - 4)
	end
	local i = Instance.new("ImageLabel")
	i.Name = "BtnIcon"
	i.BackgroundTransparency = 1
	i.Image = image
	if cell then
		i.ImageRectOffset = cell[2]
		i.ImageRectSize = Vector2.new(128, 128)
	end
	i.ScaleType = Enum.ScaleType.Fit
	i.AnchorPoint = Vector2.new(0, 0.5)
	i.Position = UDim2.new(0, x0, 0.5, 0)
	i.Size = UDim2.fromOffset(size, size)
	i.Parent = b
	if skinned then -- the skin's words move right by half the picture, so the pair sits in the middle
		label.Position = UDim2.fromOffset(math.floor((size + 4) / 2), 0)
	end
	return i
end
-- THE BACK RULE (tidy-screens): every screen you reach from another screen has the same way back,
-- a navy BACK button in the top right corner of the content area, the same size everywhere.
-- name = the button's old Name, so the tutorial and tests still find it.
screens.backButton = function(parent, name, go)
	local tall = currentScreen=="CUPS" or currentScreen=="CL" or currentScreen=="ALBUM" or currentScreen=="SHOP"
	local w, h = PHONE and 96 or 140, PHONE and (tall and 44 or 30) or 40
	local b = btn(parent, "BACK", CW - w - (PHONE and 8 or 16), PHONE and 3 or 8, w, h, THEME.panel2, PHONE and 15 or 18)
	b.Name = name or "Back"
	-- (24 Dec) HOME at the top left goes to the same place as these, so one button is enough
	if name == "AchBack" or name == "MissionBack" or name == "YourPlayerBack" or name == "CupsBack" or name == "Fixtures" then b.Visible = false end
	if screens.takeBack and screens.takeBack(go) then b.Visible = false end -- (a phone: BACK is beside HOME)
	b.Activated:Connect(function()
		if not locked then go() end
	end)
	return b
end
-- one card in the hand: a white-edged sticker you can pick up (cx, cy = its middle)
screens.handCard = function(name, cx, cy, w, h, turn, colour, parent)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromOffset(cx, cy)
	b.Size = UDim2.fromOffset(w, h)
	b.Rotation = turn
	b.BorderSizePixel = 0
	b.BackgroundColor3 = colour
	b.Parent = parent or content
	corner(b, PHONE and 10 or 16)
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Color3.new(1, 1, 1)
	edge.Thickness = PHONE and 3 or 5
	edge.Parent = b
	local calm = GuiService.ReducedMotionEnabled
	local home0 = b.Position
	local function lift(up)
		local goal = { Position = up and home0 - UDim2.fromOffset(0, PHONE and 5 or 12) or home0, Rotation = up and turn * 0.4 or turn }
		if calm then b.Position, b.Rotation = goal.Position, goal.Rotation return end
		TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
	b.MouseEnter:Connect(function() lift(true) end)
	b.MouseLeave:Connect(function() lift(false) end)
	return b, home0
end
-- a hand card with a picture on top and its name on the plate under it. draw(card, w, h) fills the picture part.
screens.pictureCard = function(name, label, line, colour, cx, cy, w, h, turn, parent, go, draw)
	local b = screens.handCard(name, cx, cy, w, h, turn, colour, parent)
	local r = PHONE and 10 or 16
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 160))
	shade.Parent = b
	local plateH = math.floor(h * 0.32)
	local picH = h - plateH
	draw(b, w, picH)
	local plate = box(b, 0, picH, w, plateH, THEME.header, "Plate")
	corner(plate, r)
	box(plate, 0, 0, w, math.floor(plateH / 2), THEME.header, "Square").ZIndex = 0 -- only the bottom corners are round
	local function line1(s, y, lh, most, ink, font)
		local t = text(plate, s, 6, y, w - 12, lh, most, ink, font, Enum.TextXAlignment.Center)
		t.TextWrapped = false
		while most > 9 and TextService:GetTextSize(s, most, font, Vector2.new(9999, 9999)).X > w - 14 do most -= 1 end
		t.TextSize = most
		t.ZIndex = 2
	end
	line1(label, math.floor(plateH * 0.08), math.floor(plateH * 0.52), PHONE and 16 or 26, THEME.accent, Enum.Font.GothamBlack)
	line1(line, math.floor(plateH * 0.58), math.floor(plateH * 0.34), PHONE and 11 or 15, THEME.text, Enum.Font.GothamBold)
	b.Activated:Connect(function() if not locked then go() end end)
	return b
end
-- behind a screen: your club's own room (bright on the home screen, dimmed under a page of words)
screens.clubRoom = function(dim)
	pcall(function()
		local art = HEADER_ART._clubHome
		local pic, tint = PHONE and art.phone or art.desk, PHONE and art.phoneTint or art.deskTint
		if pic == "" then return end
		local plate = content:FindFirstChild("ScenePlate")
		if plate then plate:Destroy() end
		for i, id in ipairs({ pic, tint }) do
			if id ~= "" then
				local bg = Instance.new("ImageLabel")
				bg.Name = i == 1 and "ClubBackdrop" or "ClubBackdropTint"
				bg.BackgroundTransparency = 1
				bg.Image = id
				bg.ScaleType = Enum.ScaleType.Crop
				bg.Size = UDim2.fromScale(1, 1)
				bg.ZIndex = 0
				bg.ImageColor3 = i == 1 and dim or THEME.sel:Lerp(Color3.new(0, 0, 0), dim.R < 0.5 and 0.55 or 0.3)
				bg.Parent = content
			end
		end
	end)
end
local action
local startTutorial -- HOW TO PLAY: the first-time guided tour (set up further down)
local kitOrbit
local redrawKit

-- On a computer Roblox's chat box sits top left, over HOME, the club's name and a challenge card's PLAY! button, and its list of players
-- top right, over the X; both take the clicks (seen with two players, 25 Dec). So they're put away while the window or a challenge card
-- is up, and back when you're walking about.
function screens.chatBox()
	local want = not gui.Enabled and not (screens.duel and screens.duel.card)
	if screens.chatOn == want then return end
	screens.chatOn = want
	for _, what in ipairs({ Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList }) do
		pcall(function() StarterGui:SetCoreGuiEnabled(what, want) end)
	end
end
-- YOUR SHOT AND YOUR SAVE WORK THE SAME WAY (Mark, 25 Dec: "saving the penalty is confusing ... work both of them in the same style"):
-- 1. tap one of six rings; 2. tap when the marker is in the green. These are the pieces both use.
-- a ring you can see through with a picture in it (a football, or a diving keeper); gold = picked, or where he's looking
function screens.aimRing(parent, x, y, size, picture)
	local b = btn(parent, "", 0, 0, size, size, THEME.accent)
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(x, y)
	b.BackgroundColor3 = Color3.fromRGB(8, 40, 60)
	b.BackgroundTransparency = 0.72 -- a faint dark glass, so the teal shows on grass, net and white kits
	for _, c in ipairs(b:GetChildren()) do
		if c:IsA("ImageLabel") or c:IsA("TextLabel") then c.Visible = false end -- no button skin on a ring
	end
	b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5, 0)
	local line = PHONE and 2 or 3
	for _, look in ipairs({ { line * 3, 0.72 }, { line, 0 } }) do -- the glow, then the line
		local r = Instance.new("Frame")
		r.Name = "Ring"
		r.Active = false
		r.BackgroundTransparency = 1
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.fromScale(0.86, 0.86)
		r.ZIndex = b.ZIndex + 1
		r.Parent = b
		Instance.new("UICorner", r).CornerRadius = UDim.new(0.5, 0)
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(60, 245, 255)
		st.Thickness = look[1]
		st.Transparency = look[2]
		st.Parent = r
	end
	if picture == "dive" then
		local s = math.floor(size * 0.56)
		local pic = screens.mdsPic(b, "controls", "dive", math.floor((size - s) / 2), math.floor((size - s) / 2), s, s, "Picture")
		if pic then pic.ZIndex = b.ZIndex + 2 end
	else
		local t = text(b, "⚽", 0, 0, 0, 0, 20, Color3.new(1, 1, 1), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		t.Name = "Picture"
		t.Active = false
		t.TextScaled = true
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, 0.5)
		t.Size = UDim2.fromScale(0.58, 0.58)
		t.ZIndex = b.ZIndex + 2
	end
	return b
end
function screens.goldRing(b)
	b.BackgroundTransparency = 0.6
	for _, x in ipairs(b:GetDescendants()) do
		if x:IsA("UIStroke") and x.Parent.Name == "Ring" then x.Color = THEME.accent end
	end
end
-- the rings breathe gently until one is picked (Reduced Motion: still)
function screens.breathe(rings, stage, done)
	if GuiService.ReducedMotionEnabled then return end
	local scales = {}
	for i, b in ipairs(rings) do
		local sc = Instance.new("UIScale")
		sc.Parent = b
		scales[i] = sc
	end
	task.spawn(function()
		while stage.Parent and not done() do
			for i, sc in ipairs(scales) do sc.Scale = 1 + 0.06 * math.sin(os.clock() * 4 + i * 1.8) end
			RunService.RenderStepped:Wait()
		end
		for _, sc in ipairs(scales) do sc.Scale = 1 end
	end)
end
-- the line across the top that says what to do now
function screens.stepLine(stage, words, w, h)
	local t = text(stage, words, 0, 0, w, h, PHONE and 22 or 36, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	t.Name = "ShotStep"
	t.BackgroundColor3 = THEME.bg
	t.BackgroundTransparency = 0.25
	return t
end
-- step 1's side: only says where to look (the bar and the button are behind it)
function screens.tapSide(side, x, w, h, words, small)
	local f = box(side, 0, 0, side.Size.X.Offset, h, THEME.panel, "Step1")
	f.Active = true
	f.ZIndex = 20
	corner(f, 6)
	text(f, "◀", x, h * 0.5 - (PHONE and 74 or 116), w, PHONE and 60 or 90, PHONE and 52 or 84, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	text(f, words, x, h * 0.5 - (PHONE and 8 or 14), w, PHONE and 24 or 34, PHONE and 16 or 26, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	text(f, small, x, h * 0.5 + (PHONE and 18 or 24), w, PHONE and 36 or 52, PHONE and 12 or 18, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	return f
end
-- the bar (blue, green, red, with their words) and the big button under it. set(lo, hi) puts the green; move(v) the marker,
-- and the button goes green with it; hit(fn) = the button
function screens.timeBar(side, x, w, h, head, words, name)
	local R = {}
	local btnH, headH = PHONE and 62 or 84, PHONE and 18 or 26
	local barH, barW = h - btnH - headH - 16, PHONE and 70 or 112
	R.head = text(side, head, x, 4, w, headH, PHONE and 13 or 18, THEME.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local bar = box(side, x + (w - barW) / 2, headH + 4, barW, barH, Color3.fromRGB(46, 78, 160), "PowerBar")
	corner(bar, 6)
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.new(1, 1, 1)
	edge.Thickness = 2
	edge.Parent = bar
	local red = box(bar, 0, 0, barW, 0, Color3.fromRGB(196, 52, 52), "Hard")
	corner(red, 6)
	local green = box(bar, 0, 0, barW, 0, THEME.good, "Green")
	local labels = {}
	for i = 1, 3 do
		local t = text(bar, words[i], 0, 0, barW, 20, PHONE and 14 or 20, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		t.AnchorPoint = Vector2.new(0, 0.5)
		t.TextStrokeTransparency = 0.5
		t.ZIndex = green.ZIndex + 1
		labels[i] = t
	end
	local marker = box(bar, 0, 0, 0, 0, Color3.new(1, 1, 1), "Marker")
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Size = UDim2.new(1, 16, 0, PHONE and 7 or 10)
	marker.Position = UDim2.fromScale(0.5, 1)
	marker.ZIndex = green.ZIndex + 2
	corner(marker, 4)
	local dark = Instance.new("UIStroke")
	dark.Color = Color3.fromRGB(20, 24, 40)
	dark.Thickness = 2
	dark.Parent = marker
	local b = btn(side, "", x + 6, h - btnH - 6, w - 12, btnH, THEME.panel2, PHONE and 17 or 26, THEME.dim)
	b.Name = name
	R.button = b
	local lo, hi, was = 0, 1, nil
	function R.set(from, to)
		lo, hi = from, to
		green.Position, green.Size = UDim2.fromScale(0, 1 - hi), UDim2.fromScale(1, hi - lo)
		red.Size = UDim2.fromScale(1, 1 - hi)
		labels[1].Position = UDim2.fromScale(0, 1 - lo / 2)
		labels[2].Position = UDim2.fromScale(0, 1 - (hi + lo) / 2)
		labels[3].Position = UDim2.fromScale(0, (1 - hi) / 2)
	end
	function R.move(v)
		marker.Position = UDim2.fromScale(0.5, 1 - v)
		local now = v >= lo and v <= hi
		if now ~= was then
			was = now
			marker.BackgroundColor3 = now and THEME.accent or Color3.new(1, 1, 1)
			b.BackgroundColor3 = now and THEME.good or THEME.accent
		end
		return now
	end
	return R
end
-- step 2: a tap anywhere on the pitch counts as the big button too
function screens.tapAnywhere(area, w, h, fn)
	local a = btn(area, "", 0, 0, w, h, THEME.bg)
	a.Name = "TapAnywhere"
	a.BackgroundTransparency = 1
	a.AutoButtonColor = false
	a.ZIndex = 30
	for _, c in ipairs(a:GetChildren()) do
		if c:IsA("GuiObject") then c.Visible = false elseif c:IsA("UIStroke") then c.Enabled = false end
	end
	a.MouseButton1Click:Connect(fn)
end
local function setWindowOpen(open)
	gui.Enabled = open
	screens.chatBox()
	backdrop.Enabled = open
	openGui.Enabled = not open
	-- no thumbstick or jump button behind the window on a phone
	GuiService.TouchControlsEnabled = not open
end

-- Work out the size of the board for this screen: is it a phone, how big
-- is the board, and how much is it scaled by?
local function measure()
	local vp = workspace.CurrentCamera.ViewportSize
	local desk = math.min((vp.X - 10) / DESK_W, (vp.Y - 70) / DESK_H)
	if desk >= PHONE_BELOW then
		return false, DESK_W, DESK_H, math.min(desk, 2)
	end
	local area = safeArea.AbsoluteSize
	local scale = math.clamp(math.min(area.X / 760, area.Y / 390), 0.3, 3)
	return true, math.floor(area.X / scale), math.floor(area.Y / scale), scale
end

-- The match gets the whole width, and so do opening packs on a phone
-- full (Mark 21 Dec, the match: "the big banner at the top is too much"): no header bar either, the screen
-- starts at the very top (the match has its own TV score box on the pitch instead)
local function setWide(wide, full)
	screens.wide = wide
	sidebar.Visible = not wide and currentScreen ~= "CLUB"
	closeB.Visible = not wide -- it does nothing during a match, and CONTINUE is the way out after
	header.Visible = not full
	local x = wide and 0 or SIDE_W
	local y = full and 0 or HEAD_H
	CW, CH = APP_W - x, APP_H - y
	content.Position = UDim2.fromOffset(x, y)
	content.Size = UDim2.fromOffset(CW, CH)
end

-- Fit the board to the screen. Returns true if the current screen needs
-- drawing again because the layout changed.
local function relayout()
	local phone, w, h, scale = measure()
	local top = GuiService.TopbarInset
	local headH, headL, headR = 60, 20, w
	if phone then
		-- the header sits in the top bar, between Roblox's own buttons
		headH = math.max(44, math.ceil(GuiService:GetGuiInset().Y / scale))
		if top.Width > 0 then
			headL = math.max(10, math.ceil((top.Min.X - safeArea.AbsolutePosition.X) / scale) + 6)
			headR = math.min(w, math.floor((top.Max.X - safeArea.AbsolutePosition.X) / scale))
		end
	end
	local kitPixels = currentScreen == "KITS" and phone and math.ceil(44/math.max(scale,.01)) or 0
	local layout = table.concat({ tostring(phone), w, h, headH, headL, headR, kitPixels }, " ")
	if layout == currentLayout then
		fit.Scale = scale
		return false
	end
	if locked or currentScreen == "MATCH" or currentScreen == "OPENING" then
		-- don't pull a match or a pack out from under anyone: just make it fit
		local area = safeArea.AbsoluteSize
		fit.Scale = math.max(0.2, math.min(area.X / APP_W, area.Y / APP_H))
		return false
	end
	currentLayout = layout
	PHONE, APP_W, APP_H, HEAD_H = phone, w, h, headH
	fit.Scale = scale
	gui.ScreenInsets = phone and Enum.ScreenInsets.DeviceSafeInsets or Enum.ScreenInsets.CoreUISafeInsets
	app.Size = UDim2.fromOffset(w, h)

	header.Size = UDim2.fromOffset(w, headH)
	closeB.Size = UDim2.fromOffset(phone and 46 or 40, phone and 44 or 40)
	closeB.Position = UDim2.fromOffset(headR - (phone and 50 or 52), (headH - closeB.Size.Y.Offset) / 2)
	local markW = headH - 4 -- room for the club badge
	clubLabel.Position = UDim2.fromOffset(headL + markW, 0)
	clubLabel.Size = UDim2.fromOffset((phone and 250 or 420) - markW, headH)
	if clubMark then
		clubMark:Destroy()
		clubMark, clubKey = nil, nil
	end
	if manager.style then
		local size = headH - 12
		clubMark = Badge.mount(header, Data.style(manager.style), headL, 6, size)
		clubKey = Badge.key(Data.style(manager.style))
	end
	clubLabel.TextSize = phone and 18 or 28
	-- a long club name shrinks to fit on one line instead of breaking in two
	clubLabel.TextWrapped = false
	fitClubName()
	statusLabel.TextWrapped = not phone
	local statusX = phone and headL + 256 or 440
	statusLabel.Position = UDim2.fromOffset(statusX, 0)
	statusLabel.Size = UDim2.fromOffset(phone and headR - 60 - statusX or 760, headH)
	refreshHeader()

	screens.headL, screens.headR = headL, headR
	if screens.placeMenu then screens.placeMenu() end
	setWide(false)
	return true
end


function screens.pane(parent,name,x,y,w,h,width,height)
	local pane = Instance.new("ScrollingFrame")
	pane.Name = name
	pane.Position = UDim2.fromOffset(x,y)
	pane.Size = UDim2.fromOffset(w,h)
	pane.CanvasSize = UDim2.fromOffset(width,height)
	pane.BackgroundTransparency = 1
	pane.BorderSizePixel = 0
	pane.ScrollBarThickness = 6
	pane.Parent = parent
	return pane
end

local function show(name, ...)
	if name == "LOOKS" and currentScreen ~= "LOOKS" then
		screens.looksReturn = currentScreen or "GROUND"
		-- never back INTO a pack opening (showing it opens the next pack) or a finished match
		if currentScreen == "OPENING" or currentScreen == "MATCH" then
			screens.looksReturn = currentScreen == "OPENING" and "PACKS" or "CLUB"
			screens.lastArgs = nil
		end
	elseif name ~= "LOOKS" then
		screens.lastArgs = table.pack(...)
	end
	if currentScreen == "MATCH" or currentScreen == "OPENING" then
		currentScreen = nil -- finished with, so the layout is free to change
	end
	kitOrbit = nil
	redrawKit = nil
	relayout()
	content:ClearAllChildren()
	if SCENE_FOR[name] then
		-- dimmed, so writing that sits straight on the room stays easy to read
		local room = scenePlate(content, SCENE_FOR[name], 0)
		room.ImageColor3 = Color3.fromRGB(105, 110, 130)
	elseif not ({ MATCH = 1, OPENING = 1, NEWCLUB = 1, WELCOME = 1, CLUB = 1, KITS = PHONE and 1 or nil })[name] then
		local lit = name == "SEASON" or name == "PLAY" or name == "HUB" or name == "MINIGAMES" or name == "MYCLUB" -- a hand of cards: the room bright behind it, as at home
		screens.clubRoom(lit and Color3.fromRGB(150, 155, 170) or Color3.fromRGB(88, 93, 110)) -- no plain dark pages: your club is behind every menu
	end
	THEME.cards = not ({ MATCH = 1, OPENING = 1 })[name]
	screens.cameFrom = currentScreen
	currentScreen = name
	setWide(name == "MATCH" or name == "NEWCLUB" or name == "WELCOME" or (name == "OPENING" and manager.clubCreated == false) or (PHONE and name == "KITS"), name == "MATCH")
	if screens.newPage then screens.newPage() end
	if screens.placeMenu then screens.placeMenu() end -- HOME and the tabs along the top
	screens[name](...)
end

------------------------------------------------------------
-- ACHIEVEMENTS: badges for things done by playing (src/Achievements.lua has the list; the
-- server checks and pays). Reached from the Club screen. One table (AchUI) to keep locals down.
------------------------------------------------------------
-- All inside one function so it adds no locals to the main chunk (Luau's 200-local limit).
;(function()
local AchUI = {}
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Achievements", 10)) end)
	if ok and type(m) == "table" and m.LIST then AchUI.mod = m end
end
if not AchUI.mod then
	screens.ACHIEVEMENTS = function()
		title(content, "ACHIEVEMENTS")
		text(content, "Achievements aren't set up yet.", 24, 60, 600, 30, 16, THEME.dim)
	end
	return
end
AchUI.grey = Color3.fromRGB(70, 76, 92)
-- GPT's medal picture (Achievements.IMAGES[id]) when there is one: full colour when earned, dark grey and
-- faded while locked. Otherwise a round badge drawn in code: tier-coloured rim, category-coloured
-- middle, the icon letters on top. lit = earned (colour); otherwise greyed out.
function AchUI.badge(parent, a, x, y, size, lit)
	local mod = AchUI.mod
	local img = type(mod.IMAGES) == "table" and a.id and mod.IMAGES[a.id]
	if type(img) == "string" and img ~= "" then
		local pic = picture(parent, img, x, y, size, size, "AchBadge")
		if pic then
			pic:SetAttribute("Medal", a.id)
			if not lit then
				pic.ImageColor3 = Color3.fromRGB(105, 110, 125)
				pic.ImageTransparency = 0.35
			end
			return pic
		end
	end
	local tier = mod.TIERS[a.tier] or mod.TIERS.bronze
	local catColour = { 120, 120, 140 }
	for _, c in ipairs(mod.CATEGORIES) do
		if c.id == a.cat then catColour = c.colour end
	end
	local rim = box(parent, x, y, size, size, lit and rgb(tier.rim) or AchUI.grey, "AchBadge")
	corner(rim, size)
	local inset = math.max(3, math.floor(size * 0.11))
	local mid = box(rim, inset, inset, size - inset * 2, size - inset * 2, lit and rgb(catColour) or Color3.fromRGB(44, 50, 66), "Middle")
	corner(mid, size)
	local ring = Instance.new("UIStroke")
	ring.Color = lit and Color3.new(1, 1, 1) or Color3.fromRGB(90, 96, 112)
	ring.Thickness = math.max(1, math.floor(size / 32))
	ring.Transparency = 0.4
	ring.Parent = mid
	local w = size - inset * 2
	local t = text(mid, a.icon or "?", w * 0.12, w * 0.18, w * 0.76, w * 0.64, math.floor(w * 0.45), lit and Color3.new(1, 1, 1) or Color3.fromRGB(120, 126, 145), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	t.Name = "Icon"
	t.TextWrapped = false
	t.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = math.max(8, math.floor(w * 0.45))
	cap.Parent = t
	if lit then
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(10, 16, 40)
		st.Thickness = 1
		st.Transparency = 0.3
		st.Parent = t
	end
	return rim
end
function AchUI.reward(a)
	local s = string.format("+%d coins", a.coins or 0)
	if (a.packs or 0) > 0 then
		s = s .. string.format(" +%d pack%s", a.packs, a.packs == 1 and "" or "s")
	end
	return s
end

screens.ACHIEVEMENTS = function()
	title(content, "ACHIEVEMENTS")
	local mod = AchUI.mod
	if not mod then
		text(content, "Achievements aren't set up yet.", 24, 60, 600, 30, 16, THEME.dim)
		return
	end
	local st = manager.achievements or { earned = {}, have = {} }
	local earned, have = st.earned or {}, st.have or {}
	local got, coinsWon = 0, 0
	for _, a in ipairs(mod.LIST) do
		if earned[a.id] then
			got += 1
			coinsWon += a.coins or 0
		end
	end
	local pad = PHONE and 8 or 20
	local rowY = PHONE and 34 or 50
	local summary = text(content, string.format("%d / %d earned   ·   %d coins won", got, #mod.LIST, coinsWon), pad, rowY, CW - pad * 2, PHONE and 24 or 30, PHONE and 14 or 18, THEME.text, Enum.Font.GothamBold)
	summary.Name = "AchSummary"
	screens.backButton(content, "AchBack", function() show("CLUB") end)
	local top = rowY + (PHONE and 28 or 38)
	local sw, sh = CW - pad * 2, CH - top - (PHONE and 4 or 12)
	local list = Instance.new("ScrollingFrame")
	list.Name = "AchList"
	list.Position = UDim2.fromOffset(pad, top)
	list.Size = UDim2.fromOffset(sw, sh)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = PHONE and 6 or 8
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = content
	local cols = PHONE and 3 or 5
	local gap = PHONE and 6 or 10
	local tileW = math.floor((sw - (PHONE and 13 or 17) - gap * (cols - 1)) / cols) -- 3 in from the left, or the first one's edge is cut off
	local tileH = PHONE and 112 or 150
	local bs = PHONE and 44 or 62
	local y = 0
	for _, cat in ipairs(mod.CATEGORIES) do
		local inCat = {}
		for _, a in ipairs(mod.LIST) do
			if a.cat == cat.id then table.insert(inCat, a) end
		end
		if #inCat > 0 then
			local n = 0
			for _, a in ipairs(inCat) do
				if earned[a.id] then n += 1 end
			end
			local stripe = box(list, 0, y + 4, 6, PHONE and 20 or 24, rgb(cat.colour), "CatStripe")
			corner(stripe, 3)
			text(list, string.format("%s   %d/%d", cat.name, n, #inCat), 14, y, sw - 40, PHONE and 28 or 32, PHONE and 15 or 18, THEME.accent, Enum.Font.GothamBlack).Name = "CatHeading"
			y += PHONE and 30 or 38
			for i, a in ipairs(inCat) do
				local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
				local lit = earned[a.id] ~= nil
				local tile = box(list, 3 + col * (tileW + gap), y + row * (tileH + gap), tileW, tileH, lit and THEME.panel:Lerp(rgb(cat.colour), 0.38) or THEME.panel, "Ach_" .. a.id)
				corner(tile, 12)
				if lit then
					local edge = Instance.new("UIStroke")
					edge.Color = rgb((mod.TIERS[a.tier] or mod.TIERS.bronze).rim)
					edge.Thickness = 2
					edge.Transparency = 0.2
					edge.Parent = tile
				end
				AchUI.badge(tile, a, 6, 6, bs, lit)
				local nameT = text(tile, a.name, bs + 12, 4, tileW - bs - 16, bs + 4, PHONE and 12 or 15, lit and THEME.text or THEME.dim, Enum.Font.GothamBlack)
				nameT.Name = "AchName"
				local about = text(tile, a.about, 6, bs + 10, tileW - 12, tileH - bs - 38, PHONE and 10 or 12, lit and THEME.text or THEME.dim, Enum.Font.Gotham)
				about.TextYAlignment = Enum.TextYAlignment.Top
				about.Name = "AchAbout"
				local by = tileH - (PHONE and 22 or 26)
				local lineH, small = PHONE and 18 or 22, PHONE and 10 or 12
				local split = math.floor(tileW * (lit and 0.5 or 0.46)) -- the reward sits right of this (locked: number inside the bar)
				if lit then
					local when = tonumber(earned[a.id])
					local ok, date = pcall(os.date, "!%d %b %Y", when or 0)
					text(tile, "✓ " .. (ok and date or "EARNED"), 6, by, split - 6, lineH, small, THEME.good, Enum.Font.GothamBold).Name = "AchDate"
				else
					local now = math.min(a.need, tonumber(have[a.id]) or 0)
					-- the progress number sits inside the bar (tidy-screens): "58/500" no longer runs into the reward
					local barW, barH = split - 12, lineH - 4
					local bar = box(tile, 6, by + 2, barW, barH, THEME.panel2, "AchBar")
					corner(bar, 6)
					if now > 0 then
						local fill = box(bar, 0, 0, math.max(6, math.floor(barW * now / a.need)), barH, THEME.draw, "Fill")
						corner(fill, 6)
					end
					local pt = text(bar, string.format("%d/%d", now, a.need), 0, 0, barW, barH, small, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
					pt.Name = "AchProgress"
					pt.ZIndex = bar.ZIndex + 2
					pt.TextStrokeTransparency = 0.4
					pt.TextWrapped = false
					pt.TextScaled = true
					local cap = Instance.new("UITextSizeConstraint")
					cap.MaxTextSize = small
					cap.Parent = pt
				end
				local rw = text(tile, AchUI.reward(a), split, by, tileW - split - 6, lineH, small, lit and THEME.accent or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				rw.Name = "AchReward"
				rw.TextWrapped = false
				rw.TextScaled = true
				local rcap = Instance.new("UITextSizeConstraint")
				rcap.MaxTextSize = small
				rcap.Parent = rw
			end
			y += math.ceil(#inCat / cols) * (tileH + gap) + (PHONE and 4 or 8)
		end
	end
	list.CanvasSize = UDim2.fromOffset(0, y)
end

-- ACHIEVEMENT POP-UPS: a friendly card for each one earned, one at a time, soft (a gentle
-- grow-in, no flashing). They wait while a match, a pack opening, the full-time card, the
-- streak card or a HOW TO PLAY card is showing. An old save's first join gets one summary card instead.
-- Own ScreenGui with Sibling ZIndex, so nothing on the notice layer can sit on top of its buttons.
	local layer = Instance.new("ScreenGui")
	layer.Name = "AchievementPopups"
	layer.ResetOnSpawn = false
	layer.DisplayOrder = 6
	layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	layer.Parent = playerGui
	local queue, running = {}, false
	-- the next one to show. Several achievements waiting go on ONE card (a first match earns a few: one after another they sat over
	-- the home screen's cards for a quarter of a minute). Missions, a season and WELCOME BACK keep their own.
	function screens.achTogether(list)
		local first = table.remove(list, 1)
		local function plain(i) return not (i.mission or i.summary or i.season) end
		if not plain(first) then return first end
		local all = { first }
		for i = #list, 1, -1 do
			if plain(list[i]) then table.insert(all, 2, table.remove(list, i)) end
		end
		if #all == 1 then return first end
		local names, coins, packs = {}, 0, 0
		for i, a in ipairs(all) do
			local def = AchUI.mod and a.id and AchUI.mod.BY_ID[a.id]
			if i <= 5 then table.insert(names, a.name or def and def.name or "") end
			coins, packs = coins + (a.coins or 0), packs + (a.packs or 0)
		end
		return { id = first.id, tier = first.tier, many = #all, name = #all .. " in one go!", coins = coins, packs = packs,
			line = table.concat(names, ",  ") .. (#all > 5 and string.format("  and %d more", #all - 5) or "") }
	end
	local function free()
		-- NEWCLUB: the club setup (21 Dec: "What's in a Name" sat over the kit choices)
		if locked or currentScreen == "OPENING" or currentScreen == "NEWCLUB" or currentScreen == "WELCOME" then return false end
		if content:FindFirstChild("FullTimeCard", true) or content:FindFirstChild("Interview") then return false end
		if playerGui.FindFirstChild and playerGui:FindFirstChild("TrophyParty") then return false end
		local notes = playerGui:FindFirstChild("Notices")
		if notes and notes:FindFirstChild("StreakCard") then return false end
		if notes and notes:FindFirstChild("DuelAsk") then return false end -- another player's challenge: PLAY! or NOT NOW first
		-- the HOW TO PLAY card (21 Dec: pop-ups covered its words on a new player's first match)
		local tut = app:FindFirstChild("Tutorial")
		if tut and tut.Visible and gui.Enabled then return false end -- (window closed mid-tour: don't hold them all session)
		return true
	end
	-- a DAILY MISSION done (info.mission; info.bonus = all three): a green tick badge, same size and place
	local function missionCard(info)
		local W, H = 460, 132
		local f = Instance.new("Frame") -- bottom left, and taps go through it: it sat on the tabs and ate the taps (24 Dec)
		f.Name = "MissionPopup"
		f.AnchorPoint = Vector2.new(0, 1)
		f.Position = UDim2.new(0, 12, 1, -6)
		f.Size = UDim2.fromOffset(W, H)
		f.BackgroundColor3 = THEME.header
		f.BorderSizePixel = 0
		f.Parent = layer
		corner(f, 14)
		local ring = Instance.new("UIStroke")
		ring.Color = THEME.good
		ring.Thickness = 3
		ring.Parent = f
		local fit = Instance.new("UIScale")
		local cam = workspace.CurrentCamera
		local scale = PHONE and 0.48 or 0.78
		fit.Scale = GuiService.ReducedMotionEnabled and scale or scale * 0.85
		fit.Parent = f
		if not GuiService.ReducedMotionEnabled then
			TweenService:Create(fit, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = scale }):Play()
		end
		-- league art: the mission's own picture (or the bonus one) with a small tick for done;
		-- no Missions module / no picture = the old green tick badge
		local pic
		pcall(function()
			local mm = ReplicatedStorage:FindFirstChild("Missions")
			local mod = mm and require(mm)
			if mod and type(mod.imageFor) == "function" then
				pic = info.bonus and mod.imageFor("bonus") or mod.imageFor(info.id, info.name)
			end
		end)
		if pic then
			local img = Instance.new("ImageLabel")
			img.Name = "MissionBadge"
			img.BackgroundTransparency = 1
			img.Image = pic
			img.ScaleType = Enum.ScaleType.Fit
			img.Position = UDim2.fromOffset(14, 14)
			img.Size = UDim2.fromOffset(104, 104)
			img.Parent = f
			if not info.bonus then
				local tick = box(f, 88, 88, 34, 34, THEME.good, "MissionTick")
				corner(tick, 34)
				text(tick, "✓", 0, 0, 34, 34, 22, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			end
		else
			local b = box(f, 14, 14, 104, 104, info.bonus and THEME.accent or THEME.good, "MissionBadge")
			corner(b, 104)
			text(b, info.bonus and "★" or "✓", 0, 0, 104, 104, 64, info.bonus and THEME.header or Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end
		text(f, info.bonus and "ALL MISSIONS DONE!" or "MISSION COMPLETE!", 132, 10, W - 146, 20, 13, THEME.good, Enum.Font.GothamBlack).Name = "MissionHeading"
		local nameT = text(f, info.name or "", 132, 30, W - 146, 32, 24, THEME.text, Enum.Font.GothamBlack)
		nameT.Name = "MissionName"
		nameT.TextWrapped = false
		nameT.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 24
		cap.Parent = nameT
		local about = text(f, info.about or "", 132, 62, W - 146, 38, 13, THEME.dim, Enum.Font.GothamBold)
		about.TextYAlignment = Enum.TextYAlignment.Top
		about.Name = "MissionAbout"
		local reward = (info.packs or 0) > 0 and string.format("+%d Matchday pack%s", info.packs, info.packs == 1 and "" or "s")
			or string.format("+%d coins", info.coins or 0)
		text(f, reward, 132, 100, W - 146, 24, 17, THEME.accent, Enum.Font.GothamBlack).Name = "MissionReward"
		return f
	end
	-- a card: one achievement, or the summary (info.summary)
	local function card(info)
		if info.mission then return missionCard(info) end
		local mod = AchUI.mod
		local W, H = 460, info.summary and 230 or 132
		local f = Instance.new(info.summary and "TextButton" or "Frame") -- the summary closes with a tap; the small one lets taps through
		f.Name = info.summary and "AchievementSummary" or "AchievementPopup"
		if info.summary then
			f.Text = ""
			f.AutoButtonColor = false
		end
		f.AnchorPoint = info.summary and Vector2.new(0.5, 0) or Vector2.new(0, 1)
		f.Position = info.summary and UDim2.new(0.5, 0, 0, 64) or UDim2.new(0, 12, 1, -6)
		f.Size = UDim2.fromOffset(W, H)
		f.BackgroundColor3 = THEME.header
		f.BorderSizePixel = 0
		f.Parent = layer
		corner(f, 14)
		if info.season then f.AnchorPoint, f.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42) end
		local def = mod and info.id and mod.BY_ID[info.id]
		local tier = mod and mod.TIERS[(def and def.tier) or info.tier or "gold"]
		local ring = Instance.new("UIStroke")
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- (the summary is a button: without this its edge didn't show)
		ring.Color = tier and rgb(tier.rim) or THEME.accent
		ring.Thickness = 3
		ring.Parent = f
		local fit = Instance.new("UIScale")
		local cam = workspace.CurrentCamera
		local scale = cam and math.min(1, (cam.ViewportSize.X - 24) / W) or 1
		if not info.summary then scale = PHONE and 0.48 or 0.78 end
		fit.Scale = GuiService.ReducedMotionEnabled and scale or scale * 0.85
		fit.Parent = f
		if not GuiService.ReducedMotionEnabled then
			TweenService:Create(fit, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = scale }):Play()
		end
		if info.summary and info.season then -- a season finished before seasons paid out: the pack and the move up, late
			text(f, info.won and "SORRY IT'S LATE, GAFFER!" or "NEW SEASON!", 0, 10, W, 30, 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			local t = text(f, table.concat(info.lines or {}, "\n"), 16, 44, W - 32, 92, 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			t.Name = "SeasonLines"
			t.TextScaled = true
			local tc = Instance.new("UITextSizeConstraint")
			tc.MaxTextSize = 16
			tc.Parent = t
			if info.won then
				local r = text(f, "+1 " .. string.gsub(info.won, " %+ ", "  +1 "), 16, 142, W - 32, 28, 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				r.Name = "SeasonWon"
				r.TextScaled = true
				local rc = Instance.new("UITextSizeConstraint")
				rc.MaxTextSize = 20
				rc.Parent = r
			end
			local see = btn(f, info.won and "MY PACKS" or "THE TABLE", W / 2 - 170, H - 52, 160, 40, THEME.accent, 16, THEME.header)
			see.Name = "SeasonSee"
			local ok = btn(f, "GREAT!", W / 2 + 10, H - 52, 160, 40, THEME.panel2, 16)
			ok.Name = "SeasonOK"
			return f, see, ok
		end
		if info.summary then
			local list = info.list or {}
			text(f, "WELCOME BACK, GAFFER!", 0, 10, W, 30, 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			text(f, string.format("You've already earned %d achievement%s:", #list, #list == 1 and "" or "s"), 16, 42, W - 32, 22, 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			local names = {}
			for i, c in ipairs(list) do
				if i > 8 then
					table.insert(names, string.format("and %d more", #list - 8))
					break
				end
				table.insert(names, c.name)
			end
			local t = text(f, table.concat(names, ",  "), 16, 66, W - 32, 74, 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			t.TextYAlignment = Enum.TextYAlignment.Top
			text(f, AchUI.reward({ coins = info.coins, packs = info.packs }) .. "!", 0, 142, W, 28, 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Name = "AchSummaryReward"
			local see = btn(f, "SEE THEM", W / 2 - 170, H - 52, 160, 40, THEME.accent, 16, THEME.header)
			see.Name = "AchSee"
			local ok = btn(f, "GREAT!", W / 2 + 10, H - 52, 160, 40, THEME.panel2, 16)
			ok.Name = "AchOK"
			return f, see, ok
		end
		if def then AchUI.badge(f, def, 14, 14, 104, true) end
		text(f, info.many and "ACHIEVEMENTS UNLOCKED!" or "ACHIEVEMENT UNLOCKED!", 132, 10, W - 146, 20, 13, THEME.accent, Enum.Font.GothamBlack).Name = "AchHeading"
		local nameT = text(f, info.name or (def and def.name) or "", 132, 30, W - 146, 32, 24, THEME.text, Enum.Font.GothamBlack)
		nameT.Name = "AchName"
		nameT.TextWrapped = false
		nameT.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 24
		cap.Parent = nameT
		local about = text(f, info.line or info.about or "", 132, 62, W - 146, 38, 13, THEME.dim, Enum.Font.GothamBold)
		about.TextYAlignment = Enum.TextYAlignment.Top
		about.Name = "AchAbout"
		if info.many then -- (all their names fit)
			about.TextScaled = true
			local fitNames = Instance.new("UITextSizeConstraint")
			fitNames.MaxTextSize = 15
			fitNames.Parent = about
		end
		text(f, AchUI.reward(info), 132, 100, W - 146, 24, 17, THEME.accent, Enum.Font.GothamBlack).Name = "AchReward"
		return f
	end
	local function run()
		if running then return end
		running = true
		task.spawn(function()
			task.wait(1) -- let a match or pack opening that sent it take over the screen first
			while #queue > 0 do
				while not free() do task.wait(0.5) end
				local info = screens.achTogether(queue)
				local f, see, ok = card(info)
				local done = false
				local function close() done = true end
				if f:IsA("GuiButton") then f.MouseButton1Click:Connect(close) end
				if ok then ok.MouseButton1Click:Connect(close) end
				if see then
					see.MouseButton1Click:Connect(function()
						close()
						if not locked then
							setWindowOpen(true)
							show(info.season and (info.won and "PACKS" or "SEASON") or "ACHIEVEMENTS")
						end
					end)
				end
				-- a tutorial card, match or pack that comes up while this shows hides it (paused), and it
				-- comes back after: it used to sit over HOW TO PLAY card 1 on a brand-new save (21 Dec)
				local shown = 0
				local life = info.season and 40 or info.summary and 12 or info.many and 6 or #queue > 0 and 2.5 or 4.5 -- (quicker when there are more to come)
				while not done and shown < life and f.Parent do
					task.wait(0.1)
					local now = free()
					f.Visible = now
					if now then shown += 0.1 end
				end
				f:Destroy()
				task.wait(0.35) -- a breath between cards
			end
			running = false
			if (currentScreen == "CLUB" or currentScreen == "OVERVIEW" or currentScreen == "MISSIONS") and gui.Enabled and not locked then show(currentScreen) end -- the button's count
		end)
	end
	task.spawn(function()
		local ev = remotes:WaitForChild("Achievement", 30)
		if not ev or type(ev) == "string" then return end -- no server module (or a test stand-in)
		ev.OnClientEvent:Connect(function(info)
			if type(info) ~= "table" then return end
			table.insert(queue, info)
			run()
		end)
	end)
end)()

------------------------------------------------------------
-- DAILY MISSIONS: three small jobs a day (easy, medium, fun), done by playing. The server
-- picks, counts and pays (src/Missions.lua); this screen only shows manager.missions.
-- Reached from the Club screen. No clock on it: just "New missions tomorrow".
------------------------------------------------------------
-- All inside one function so it adds no locals to the main chunk (Luau's 200-local limit).
;(function()
HEADER_ART.MISSIONS = HEADER_ART.MISSIONS or HEADER_ART.CLUB -- GPT's own bar (round 10)
local colours = { easy = { 70, 180, 90 }, medium = { 60, 140, 230 }, fun = { 255, 110, 180 } }
local names = { easy = "EASY", medium = "MEDIUM", fun = "FUN" }
local missionMod -- the Missions module (for its pictures, Missions.imageFor)
do
	local ok, m = pcall(function() return require(ReplicatedStorage:WaitForChild("Missions", 10)) end)
	if ok and type(m) == "table" then missionMod = m end
	if ok and type(m) == "table" and m.TIERS then
		for _, t in ipairs(m.TIERS) do
			colours[t.id], names[t.id] = t.colour, t.name
		end
	end
end
-- words that shrink to fit their box (never under 11)
local function fit(parent, s, x, y, w, h, max, color, font, align)
	local t = text(parent, s, x, y, w, h, max, color, font, align)
	t.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = max
	limit.MinTextSize = 11
	limit.Parent = t
	return t
end
screens.MISSIONS = function()
	title(content, "DAILY MISSIONS")
	local st = manager.missions
	if not st or not st.list then
		text(content, "Missions aren't set up yet.", 24, 60, 600, 30, 16, THEME.dim)
		return
	end
	local done = 0
	for _, x in ipairs(st.list) do
		if x.done then done += 1 end
	end
	local pad = PHONE and 8 or 20
	local rowY = PHONE and 34 or 50
	local lineH = PHONE and 24 or 30
	local summary = fit(content, string.format("%d / %d done today   ·   New missions tomorrow", done, #st.list), pad, rowY,
		CW - pad * 2, lineH, PHONE and 14 or 18, THEME.text, Enum.Font.GothamBold)
	summary.Name = "MissionSummary"
	screens.backButton(content, "MissionBack", function() show("CLUB") end)
	local top = rowY + lineH + (PHONE and 4 or 10)
	local sw, sh = CW - pad * 2, CH - top - (PHONE and 4 or 12)
	local list = Instance.new("ScrollingFrame")
	list.Name = "MissionList"
	list.Position = UDim2.fromOffset(pad, top)
	list.Size = UDim2.fromOffset(sw, sh)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = PHONE and 6 or 8
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = content
	local w = sw - (PHONE and 10 or 14) -- room for the scroll bar
	local rowH, gap = PHONE and 64 or 100, PHONE and 6 or 12
	local tagW, tagH = PHONE and 62 or 96, PHONE and 20 or 28
	-- league art: each mission's picture down the left of its row (none = the old layout)
	local picOf = function(id, name)
		if missionMod and type(missionMod.imageFor) == "function" then return missionMod.imageFor(id, name) end
		return nil
	end
	local iconS = PHONE and 52 or 84
	local hasPics = picOf("bonus") ~= nil
	local shift = hasPics and iconS + (PHONE and 8 or 14) or 0
	local left = shift + tagW + (PHONE and 14 or 24)
	local rightW = PHONE and 120 or 190
	local midW = w - left - rightW - (PHONE and 8 or 16)
	local y = 0
	for i, x in ipairs(st.list) do
		local row = box(list, 0, y, w, rowH, x.done and Color3.fromRGB(30, 62, 52) or THEME.rowA, "Mission" .. i)
		corner(row, 14)
		if x.done then
			local edge = Instance.new("UIStroke")
			edge.Color = THEME.good
			edge.Thickness = 2
			edge.Parent = row
		end
		local pic = hasPics and picOf(x.id, x.name)
		if pic then
			local icon = Instance.new("ImageLabel")
			icon.Name = "MissionPicture"
			icon.BackgroundTransparency = 1
			icon.Image = pic
			icon.ScaleType = Enum.ScaleType.Fit
			icon.Position = UDim2.fromOffset(PHONE and 6 or 10, math.floor((rowH - iconS) / 2))
			icon.Size = UDim2.fromOffset(iconS, iconS)
			icon.Parent = row
		end
		local tag = box(row, shift + (PHONE and 6 or 12), PHONE and 6 or 12, tagW, tagH, rgb(colours[x.tier] or { 120, 120, 140 }), "Tier")
		corner(tag, 6)
		fit(tag, names[x.tier] or "", 2, 0, tagW - 4, tagH, PHONE and 12 or 16, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Name = "TierName"
		local nameT = fit(row, x.name or "", left, PHONE and 4 or 8, midW, PHONE and 22 or 32, PHONE and 16 or 22, THEME.text, Enum.Font.GothamBlack)
		nameT.Name, nameT.TextWrapped = "MissionName", false
		fit(row, x.about or "", left, PHONE and 26 or 40, midW, PHONE and 18 or 22, PHONE and 12 or 15, THEME.dim, Enum.Font.GothamBold).Name = "MissionAbout"
		-- the progress bar
		local need, have = math.max(1, x.need or 1), math.min(x.need or 1, x.have or 0)
		local barY = PHONE and 48 or 72
		local barH = PHONE and 10 or 14
		local bar = box(row, left, barY, midW, barH, THEME.rowB, "MissionBar")
		corner(bar, barH)
		if have > 0 then
			local fill = box(bar, 0, 0, math.max(barH, math.floor(midW * have / need)), barH, x.done and THEME.good or THEME.accent, "Fill")
			corner(fill, barH)
		end
		-- right: the reward, then "2/3" or ✓ DONE
		local rx = w - rightW - (PHONE and 6 or 12)
		fit(row, string.format("+%d coins", x.coins or 0), rx, PHONE and 6 or 12, rightW, PHONE and 22 or 30, PHONE and 15 or 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Right).Name = "MissionReward"
		local status = fit(row, x.done and "✓ DONE" or string.format("%d/%d", have, need), rx, PHONE and 34 or 56, rightW, PHONE and 22 or 30,
			PHONE and 15 or 20, x.done and THEME.good or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
		status.Name = "MissionCount"
		y += rowH + gap
	end
	-- the bonus for all three
	local bonusH = PHONE and 46 or 70
	local packsN = st.bonusPacks or 1
	local packWords = string.format("+%d Matchday pack%s", packsN, packsN == 1 and "" or "s")
	local brow = box(list, 0, y, w, bonusH, st.bonus and Color3.fromRGB(70, 60, 20) or THEME.rowB, "MissionBonus")
	corner(brow, 14)
	local bedge = Instance.new("UIStroke")
	bedge.Color = THEME.accent
	bedge.Thickness = st.bonus and 2 or 1
	bedge.Transparency = st.bonus and 0 or 0.5
	bedge.Parent = brow
	local bonusPic = hasPics and picOf("bonus")
	local bx = PHONE and 10 or 16
	if bonusPic then
		local bs = bonusH - (PHONE and 6 or 10)
		local icon = Instance.new("ImageLabel")
		icon.Name = "BonusPicture"
		icon.BackgroundTransparency = 1
		icon.Image = bonusPic
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Position = UDim2.fromOffset(PHONE and 6 or 10, math.floor((bonusH - bs) / 2))
		icon.Size = UDim2.fromOffset(bs, bs)
		icon.Parent = brow
		bx = (PHONE and 6 or 10) + bs + (PHONE and 8 or 12)
	end
	fit(brow, st.bonus and "★ BONUS EARNED: all three done!" or "★ BONUS: finish all three", bx, 0, midW + left - bx, bonusH,
		PHONE and 15 or 20, THEME.accent, Enum.Font.GothamBlack).Name = "BonusName"
	local rx = w - rightW - (PHONE and 6 or 12)
	fit(brow, st.bonus and ("✓ " .. packWords) or packWords, rx, 0, rightW, bonusH, PHONE and 14 or 18,
		st.bonus and THEME.good or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right).Name = "BonusReward"
	y += bonusH + gap
	fit(list, "Friendlies don't count. Each mission pays once. Missed one? No problem.", 0, y, w, PHONE and 18 or 24, PHONE and 12 or 15, THEME.dim, Enum.Font.Gotham).Name = "MissionNote"
	y += PHONE and 18 or 24
	list.CanvasSize = UDim2.fromOffset(0, y)
end
end)()

------------------------------------------------------------
-- CLUB: the overview (tidied Dec 2026: nothing runs off its panel or the screen)
-- Computer: left = your badge, name and key facts; centre = YOU, the player-manager
-- card + YOUR PLAYER; right = the three picture tiles with RECENT RESULTS under them.
-- HOW TO PLAY sits beside the title. Phone: the same pieces in a scrolling column:
-- facts + tiles first, then your card and the results below.
------------------------------------------------------------
screens.OVERVIEW = function()
	-- CLUB HOME BACKGROUND (HEADER_ART._clubHome): behind everything on this screen
	pcall(function()
		local art = HEADER_ART._clubHome
		local pic, tint = PHONE and art.phone or art.desk, PHONE and art.phoneTint or art.deskTint
		if pic == "" then return end
		local plate = content:FindFirstChild("ScenePlate")
		if plate then plate:Destroy() end -- the backdrop takes its place
		local st = Data.strip(manager.style, "home")
		for i, image in ipairs({ pic, tint }) do
			if image ~= "" then
				local bg = Instance.new("ImageLabel")
				bg.Name = i == 1 and "ClubBackdrop" or "ClubBackdropTint"
				bg.BackgroundTransparency = 1
				bg.Image = image
				bg.ScaleType = Enum.ScaleType.Crop
				bg.Size = UDim2.fromScale(1, 1)
				bg.ZIndex = 0 -- under the panels
				bg.ImageColor3 = Color3.fromRGB(105, 110, 130) -- dimmed like the scene picture it replaces, so words on it read
				if i == 2 then bg.ImageColor3 = (st and st.shirt and rgb(st.shirt) or THEME.accent):Lerp(Color3.new(0, 0, 0), 0.33) end
				bg.Parent = content
			end
		end
	end)
	-- a line of words that shrinks to fit its box (never bigger than max)
	local function fitText(parent, s, x, y, w, h, max, color, font, align)
		local t = text(parent, s, x, y, w, h, max, color, font, align)
		t.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = max
		limit.MinTextSize = 12
		limit.Parent = t
		return t
	end
	-- The key facts on the Club screen, in order: { label, value, name }.
	-- Squad, stickers and packs to open live on the MORE line under them (and on SQUAD,
	-- STICKER BOOK and PACKS). Up to 9 facts fit on every board.
	local function clubFacts()
		local trophies = manager.trophies or {}
		local facts = {
			{ "Manager", localPlayer.Name, "FactManager" },
			{ "Formation", team and team.formation or "-", "FactFormation" },
			-- played, won/drawn/lost and coins are in the bar along the top (five-menu: no repeats)
			{ "Login streak", (streak.count or 0) == 1 and "1 day" or string.format("%d days", streak.count or 0), "FactStreak" },
			{ "Trophies", string.format("%d / %d", trophies.serverCups or 0, trophies.championsLeagues or 0), "FactTrophies" },
			-- DERBY ROW: the derby record line goes here, as its own fact, e.g.
			-- { "Derby v " .. rivalName, string.format("%d-%d-%d", w, d, l), "DerbyRow" },
		}
		-- DERBY ROW: your record v the last player you played (the value shrinks to fit)
		local rival = manager.derby and manager.derby.rival
		if rival then
			table.insert(facts, { "Derby v " .. (rival.name or "?"), string.format("%d-%d-%d", rival.w or 0, rival.d or 0, rival.l or 0), "DerbyRow" })
		end
		return facts
	end
	title(content, "CLUB INFO")
	-- the guided tour, for anyone who wants to see it again: top right, beside the title.
	-- HOW TO PLAY, ACHIEVEMENTS and MISSIONS are navy (tidy-screens): the one yellow thing to press
	-- on this screen is PLAY NEXT FIXTURE.
	-- HOW TO PLAY is now ❓ HELP at the bottom of the side menu (five-menu)
	local howH = PHONE and 28 or 38
	-- ACHIEVEMENTS n/49: top right (branch achievements)
	local leftOfButtons = CW - (PHONE and 8 or 16) + (PHONE and 6 or 10) -- where the next button along must end (plus its gap)
	if manager.achievements and manager.achievements.total then
		local n = 0
		for _ in pairs(manager.achievements.earned or {}) do n += 1 end
		local achW = PHONE and 132 or 210
		local ach = btn(content, string.format(PHONE and "ACHIEVE %d/%d" or "ACHIEVEMENTS  %d/%d", n, manager.achievements.total),
			leftOfButtons - achW - (PHONE and 6 or 10), PHONE and 3 or 6, achW, howH, THEME.panel2, PHONE and 13 or 16, THEME.text)
		ach.Name = "AchievementsButton"
		ach.Activated:Connect(function()
			if not locked then show("ACHIEVEMENTS") end
		end)
		leftOfButtons = ach.Position.X.Offset
	end
	-- MISSIONS n/3: today's three daily missions (branch daily-missions), left of ACHIEVEMENTS
	if manager.missions and manager.missions.list then
		local n = 0
		for _, x in ipairs(manager.missions.list) do
			if x.done then n += 1 end
		end
		local misW = PHONE and 92 or 150
		local mis = btn(content, PHONE and "MISSIONS" or string.format("MISSIONS  %d/%d", n, #manager.missions.list),
			leftOfButtons - misW - (PHONE and 6 or 10), PHONE and 3 or 6, misW, howH, THEME.panel2, PHONE and 13 or 16, THEME.text)
		mis.Name = "MissionsButton"
		mis.Activated:Connect(function()
			if not locked then show("MISSIONS") end
		end)
	end

	-- YOUR CLUB: badge, name, the key facts, then a MORE line
	local function infoPanel(parent, x, y, w, h)
		local info = box(parent, x, y, w, h, THEME.panel, "ClubInfo")
		corner(info, 6)
		local b = PHONE and 40 or 56
		Badge.mount(info, Data.style(manager.style), 10, 8, b)
		local name = fitText(info, manager.clubName or clubLabel.Text, b + 20, 8, w - b - 30, b, PHONE and 17 or 22, THEME.accent, Enum.Font.GothamBlack)
		name.Name = "ClubName"
		local facts = clubFacts()
		-- EDIT CLUB (Mark, 23 Dec: "after the quick start there is no way to edit club badge name"): name, badge, kits, ground
		local editH = 40
		local top, moreH = b + 16, (PHONE and 32 or 30) + editH + 6
		local rowH = math.min(PHONE and 30 or 46, math.floor((h - top - moreH - 6) / math.max(1, #facts)))
		if PHONE and rowH < 30 then
			-- more facts than fit: the panel grows (the phone page scrolls)
			rowH = 30
			h = top + #facts * rowH + moreH + 6
			info.Size = UDim2.fromOffset(w, h)
		end
		local split = math.floor((w - 12) * 0.54)
		for i, f in ipairs(facts) do
			local row = box(info, 6, top + (i - 1) * rowH, w - 12, rowH - 2, i % 2 == 1 and THEME.rowA or THEME.rowB, f[3] or "Fact")
			corner(row, 4)
			local l = fitText(row, f[1], 8, 0, split - 12, rowH - 2, PHONE and 14 or 17, THEME.dim, Enum.Font.GothamBold)
			l.Name = "FactLabel" -- may go onto two lines (a long derby rival's name)
			local v = fitText(row, f[2], split, 0, w - 12 - split - 8, rowH - 2, PHONE and 15 or 20, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
			v.Name, v.TextWrapped = "FactValue", false
			if f[3] == "FactTrophies" then
				-- GPT's trophies: grey with a padlock until you've won one, then in colour with how many
				local art, tr = HEADER_ART._comp, manager.trophies or {}
				local ih = rowH - 2
				local cw = ih + (PHONE and 22 or 30)
				for k, t in ipairs({ { tr.championsLeagues or 0, art.cl, art.clLocked, "TrophyCL" }, { tr.serverCups or 0, art.cup, art.cupLocked, "TrophyCup" } }) do
					local x0 = w - 12 - 6 - k * cw
					local im = Instance.new("ImageLabel")
					im.Name = t[4]
					im.BackgroundTransparency = 1
					im.Image = t[1] > 0 and t[2] or t[3]
					im.Position = UDim2.fromOffset(x0, 0)
					im.Size = UDim2.fromOffset(ih, ih)
					im.Parent = row
					local n = text(row, "x" .. t[1], x0 + ih, 0, cw - ih, ih, PHONE and 13 or 16, t[1] > 0 and THEME.accent or THEME.dim, Enum.Font.GothamBlack)
					n.TextWrapped = false
				end
				v.Visible = false
				l.Size = UDim2.fromOffset(w - 12 - 2 * cw - 20, rowH - 2)
			end
		end
		-- Mark's play test 21 Dec: "the club home screen is very plain". The empty space under the facts now shows your
		-- badge big on a soft spotlight in your club colour (like a crest on the clubhouse wall), and the panel gets a
		-- strip of your colours along the top.
		pcall(function()
			local st = Data.strip(manager.style, "home")
			local shirt, trim = st and st.shirt and rgb(st.shirt) or THEME.accent, st and st.trim and rgb(st.trim) or Color3.new(1, 1, 1)
			local stripe = box(info, 18, 4, w - 36, 4, Color3.new(1, 1, 1), "ClubStripe")
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, shirt), ColorSequenceKeypoint.new(0.5, trim), ColorSequenceKeypoint.new(1, shirt) })
			g.Parent = stripe
			local freeTop = top + #facts * rowH + 6
			local freeH = h - moreH - 6 - freeTop
			local size = math.min(freeH - 10, w - 40, PHONE and 120 or 200)
			if size >= (PHONE and 40 or 70) then -- phone: the gap under four facts is small (21 Dec: no badge showed)
				local cx, cy = math.floor(w / 2), freeTop + math.floor(freeH / 2)
				local gw = math.min(size * 2, w - 8) -- (it ran out of the panel's sides)
				local glow = box(info, cx - math.floor(gw / 2), cy - math.floor(size * 0.6), gw, math.floor(size * 1.2), shirt, "BadgeGlow")
				glow.BackgroundTransparency = 0.55
				corner(glow, 14)
				local gg = Instance.new("UIGradient")
				gg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) })
				gg.Parent = glow
				Badge.mount(info, Data.style(manager.style), cx - math.floor(size / 2), cy - math.floor(size / 2), size)
			end
		end)
		local toOpen = 0 -- every kind of pack, like the bar at the top
		for _, n in pairs(tierPacks) do toOpen += n end
		local more = fitText(info, string.format("Squad %d  ·  Stickers %d/%d  ·  Packs %d", #ownedEntries(), collectedCount(), #ALL, toOpen),
			10, h - moreH - 2, w - 20, moreH - editH - 6, PHONE and 13 or 16, THEME.dim, Enum.Font.GothamBold)
		more.Name = "ClubMore"
		local edit = btn(info, PHONE and "EDIT CLUB" or "EDIT NAME, BADGE & KIT", 10, h - editH - 8, w - 20, editH, THEME.panel2, 16)
		edit.Name = "EditClub"
		edit.Activated:Connect(function()
			if not locked then show("DESIGN") end
		end)
		return info
	end

	-- YOU, the player-manager: your card with your level; tap it (or YOUR PLAYER) for YOUR PLAYER
	local function meCard(parent, x, y, w, h)
		local holder = btn(parent, "", x, y, w, h, THEME.panel)
		holder.Name = "YourPlayerCard"
		holder.BackgroundTransparency = 1
		holder.AutoButtonColor = false
		makeCard(meEntry, false).Parent = holder
		holder.MouseButton1Click:Connect(function()
			if not locked then show("YOURPLAYER") end
		end)
		return holder
	end
	local function xpBar(parent, x, y, w)
		local back = box(parent, x, y, w, 10, THEME.rowB, "XPBar")
		corner(back, 5)
		local lo, hi = Data.ME_XP_LEVELS[meEntry.level], Data.ME_XP_LEVELS[meEntry.level + 1]
		local fill = box(back, 0, 0, math.max(6, math.floor(w * (hi and math.clamp((meEntry.xp - lo) / (hi - lo), 0, 1) or 1))), 10, THEME.good, "XPFill")
		corner(fill, 5)
	end
	local function youPanel(parent, x, y, w, h)
		local you = box(parent, x, y, w, h, THEME.panel, "YouPanel")
		corner(you, 6)
		if PHONE then
			-- card on the left, your level beside it
			local ch = h - 16
			local cw = math.floor(ch * 0.69)
			meCard(you, 8, 8, cw, ch)
			local tx, tw = cw + 18, w - cw - 28
			fitText(you, "YOU  LV " .. meEntry.level, tx, 8, tw, 24, 16, THEME.accent, Enum.Font.GothamBlack).Name = "YourPlayerLevel"
			fitText(you, levelLine(meEntry.key), tx, 36, tw, 34, 13, THEME.text, Enum.Font.GothamBold)
			xpBar(you, tx, 76, tw)
			fitText(you, "Tap your card to pick your position.", tx, 94, tw, math.max(20, h - 102), 12, THEME.dim, Enum.Font.Gotham)
			return you
		end
		fitText(you, "YOU: PLAYER-MANAGER", 10, 8, w - 20, 24, 15, THEME.accent, Enum.Font.GothamBlack)
		-- everything under the heading, centred in the panel
		local cw = math.min(w - 40, 176)
		local chh = math.floor(cw / 0.69)
		local block = chh + 8 + 34 + 8 + 10 + 14 + 40
		local top = 40 + math.max(0, math.floor((h - 40 - 12 - block) / 2))
		meCard(you, math.floor((w - cw) / 2), top, cw, chh)
		local y2 = top + chh + 8
		fitText(you, levelLine(meEntry.key), 10, y2, w - 20, 34, 14, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Name = "YourPlayerLevel"
		xpBar(you, 20, y2 + 42, w - 40)
		local go = btn(you, "YOUR PLAYER", 20, y2 + 66, w - 40, 40, THEME.panel2, 16)
		go.Name = "YourPlayerButton"
		go.MouseButton1Click:Connect(function()
			if not locked then show("YOURPLAYER") end
		end)
		return you
	end

	-- GPT's three picture tiles: Play Match across the top, Packs and Your Ground below.
	-- The whole tile is the button; the words sit in the quiet left part of the picture.
	local function tile(parent, art, name, x, y, w, h, big, small, go)
		local b = Instance.new("ImageButton")
		b.Name = name
		b.BackgroundTransparency = 1
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(w, h)
		b.Image = art
		b.ScaleType = Enum.ScaleType.Stretch
		b.AutoButtonColor = false
		b.Parent = parent
		local bigT = fitText(b, big, math.floor(h * 0.12), math.floor(h * 0.1), math.floor(w * 0.48), math.floor(h * 0.36), PHONE and 26 or 40, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
		local outlineS = Instance.new("UIStroke")
		outlineS.Color = Color3.fromRGB(10, 16, 40)
		outlineS.Thickness = 2
		outlineS.Transparency = 0.2
		outlineS.Parent = bigT
		local smallT = fitText(b, small, math.floor(h * 0.12), math.floor(h * 0.5), math.floor(w * 0.55), math.floor(h * 0.38), PHONE and 14 or 19, Color3.fromRGB(235, 240, 255), Enum.Font.GothamBold)
		smallT.TextYAlignment = Enum.TextYAlignment.Top
		local grow = Instance.new("UIScale")
		grow.Parent = b
		b.MouseEnter:Connect(function()
			TweenService:Create(grow, TweenInfo.new(0.12), { Scale = 1.03 }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(grow, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		b.MouseButton1Click:Connect(go)
		return b
	end
	-- returns the height used
	local function tiles(parent, x, y, w)
		local matchH = math.floor(w * 420 / 1280)
		tile(parent, TILE_ART.MATCH, "TilePlay", x, y, w, matchH, "PLAY MATCH", "Pick an opponent.", function()
			show("PLAY")
		end)
		local halfW = math.floor((w - 8) / 2)
		local halfH = math.floor(halfW * 480 / 800)
		local row2 = y + matchH + 8
		tile(parent, TILE_ART.PACKS, "TilePacks", x, row2, halfW, halfH, "PACKS", packs > 0 and string.format("%d to open!", packs) or "Open one!", function()
			show("PACKS")
		end)
		tile(parent, TILE_ART.GROUND, "TileGround", x + w - halfW, row2, halfW, halfH, PHONE and "GROUND" or "YOUR GROUND",
			"Make it yours", function()
			show("GROUND")
		end)
		return matchH + 8 + halfH
	end

	-- RECENT RESULTS: a compact list, newest first, as many as fit (6 at most)
	local function resultsPanel(parent, x, y, w, h)
		local results = box(parent, x, y, w, h, THEME.panel, "RecentResults")
		corner(results, 6)
		local pad = PHONE and 8 or 14
		fitText(results, "RECENT RESULTS", pad, 6, w - pad * 2, PHONE and 22 or 26, PHONE and 15 or 18, THEME.accent, Enum.Font.GothamBlack)
		local firstY = PHONE and 32 or 38
		local rowH, badgeS = PHONE and 28 or 32, PHONE and 22 or 26
		if #history == 0 then
			fitText(results, "No matches yet. Press the yellow PLAY button to start.", pad, firstY, w - pad * 2, 36, PHONE and 14 or 16, THEME.dim, Enum.Font.Gotham)
		end
		local scoreW = PHONE and 52 or 64
		for i, m in ipairs(history) do
			local y2 = firstY + (i - 1) * rowH
			if i > 6 or y2 + rowH > h - 4 then
				break
			end
			local res, col = "D", THEME.draw
			if m.scored > m.conceded or m.pens == "W" then -- (pens: a cup tie settled on penalties)
				res, col = "W", THEME.good
			elseif m.scored < m.conceded or m.pens == "L" then
				res, col = "L", THEME.bad
			end
			local badge = box(results, pad, y2 + math.floor((rowH - badgeS) / 2), badgeS, badgeS, col, "Result")
			corner(badge, 4)
			text(badge, res, 0, 0, badgeS, badgeS, PHONE and 15 or 17, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			text(results, string.format("%d - %d", m.scored, m.conceded), pad + badgeS + 8, y2, scoreW, rowH, PHONE and 15 or 17, THEME.text, Enum.Font.GothamBold)
			local ox = pad + badgeS + 8 + scoreW
			if THEME.badgeByName(results, m.opponent, ox, y2 + math.floor((rowH - badgeS) / 2), badgeS) then ox += badgeS + 8 end
			local opp = fitText(results, "v " .. m.opponent, ox, y2, w - ox - pad, rowH, PHONE and 15 or 17, THEME.text, Enum.Font.GothamBold)
			opp.TextWrapped = false
		end
		-- YOUR GROUND as it is now (GPT's six grounds, by stand level; the sixth = everything built), in the room left under the list
		local y3 = firstY + math.max(1, math.min(6, #history)) * rowH + 6
		local lv, all = 0, #upgrades > 0
		for _, u in ipairs(upgrades) do
			if u.id == "stands" then lv = u.level or 0 end
			all = all and (u.level or 0) >= (u.max or 0)
		end
		local image = Data.art("ground-" .. (all and 6 or math.clamp(lv, 0, 4) + 1))
		if not PHONE and image ~= "" and h - y3 >= 90 then
			local g = Instance.new("ImageButton")
			g.Name = "GroundPicture"
			g.BackgroundTransparency = 1
			g.Image = image
			g.ScaleType = Enum.ScaleType.Crop
			g.AutoButtonColor = false
			g.Position = UDim2.fromOffset(pad, y3)
			g.Size = UDim2.fromOffset(w - pad * 2, math.min(h - y3 - 10, math.floor((w - pad * 2) * 0.44)))
			g.Parent = results
			corner(g, 6)
			g.Activated:Connect(function() if not locked then show("GROUND") end end)
			local tag = text(g, "YOUR GROUND", 0, 0, 130, 24, 14, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			tag.BackgroundTransparency, tag.BackgroundColor3 = 0.25, THEME.header
			corner(tag, 6)
		end
		return results
	end

	if not PHONE then
		local top, bottom = 56, CH - 16
		local infoW = meEntry and 300 or 548
		infoPanel(content, 16, top, infoW, bottom - top)
		if meEntry then
			youPanel(content, 332, top, 232, bottom - top)
		end
		local rx = 580
		local rw = CW - 16 - rx
		-- five-menu: no picture tiles (PACKS and GROUND are on the menu). The one big thing to
		-- press is PLAY NEXT FIXTURE, then your recent results under it.
		local bigH = 170
		screens.playNextFixture(content, rx, top, rw, bigH, 36)
		resultsPanel(content, rx, top + bigH + 12, rw, bottom - (top + bigH + 12))
		return
	end

	-- phone: one scrolling column. First what fits on the screen: your facts and the tiles.
	-- Scroll down for your card and the results.
	local top = 36
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ClubScroll"
	scroll.Position = UDim2.fromOffset(4, top)
	scroll.Size = UDim2.fromOffset(CW - 8, CH - top - 4)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = content
	local inner = CW - 8 - 10 -- room for the scroll bar
	local viewH = CH - top - 4
	local iw = math.floor(inner * 0.44)
	local rx, rw = iw + 8, inner - iw - 8
	local page = box(scroll, 0, 0, inner, viewH, THEME.panel, "ClubPage")
	page.BackgroundTransparency = 1
	local info = infoPanel(page, 0, 0, iw, viewH - 4)
	-- five-menu: no picture tiles (PACKS and GROUND are on the menu): PLAY NEXT FIXTURE big,
	-- your recent results under it; scroll down for your player card
	local bigH = 96
	screens.playNextFixture(page, rx, 0, rw, bigH, 22) -- SEASON FIXTURES: the one big yellow button
	resultsPanel(page, rx, bigH + 6, rw, viewH - 4 - bigH - 6)
	local y2 = math.max(viewH, info.Size.Y.Offset + 8)
	local below = 0
	if meEntry then
		below = 160
		youPanel(scroll, 0, y2, inner, below)
	end
	page.Size = UDim2.fromOffset(inner, y2)
	scroll.CanvasSize = UDim2.fromOffset(0, y2 + below + 6)
end

------------------------------------------------------------
-- YOUR PLAYER: you're the player-manager. Pick where you play (free until your first
-- match, then once a week), your hair colour, and whether AUTO PICK always picks you.
-- Your skin colour comes from your Roblox avatar. Level up only by playing.
------------------------------------------------------------
local ME_ROWS = { { "LW", "ST", "RW" }, { "LM", "CM", "RM" }, { "LB", "CB", "RB" }, { "GK" } } -- like a pitch, attack at the top
screens.YOURPLAYER = function(message)
	title(content, "YOUR PLAYER")
	if not meEntry or not manager.me then
		text(content, "Loading your player...", 24, 60, 400, 30, 16, THEME.dim)
		return
	end
	local me = manager.me
	if me.picked then
		-- the back rule (a brand new player must pick a position first, so no BACK until then)
		screens.backButton(content, "YourPlayerBack", function() show("CLUB") end)
	end
	local top = PHONE and 36 or 56
	local ch = CH - top - (PHONE and 6 or 20)
	local cardW = math.min(math.floor(ch * 0.69), PHONE and math.floor(CW * 0.34) or 300)
	local cardH = math.floor(cardW / 0.69)
	local left = box(content, PHONE and 6 or 24, top, cardW, cardH)
	left.BackgroundTransparency = 1
	makeCard(meEntry, false).Parent = left
	local px = (PHONE and 6 or 24) + cardW + (PHONE and 8 or 20)
	local pw = CW - px - (PHONE and 6 or 24)
	local panel = box(content, px, top, pw, ch, THEME.panel, "YourPlayerPanel")
	corner(panel, 8)
	local pad = PHONE and 8 or 16
	local y = PHONE and 4 or 10
	local function line(words, h, size, colour, font)
		local t = text(panel, words, pad, y, pw - pad * 2, h, size, colour or THEME.text, font or Enum.Font.GothamBold)
		y += h
		return t
	end
	line(me.picked and "You're the player-manager: you play for your own club!" or "You're the player-manager! Pick where you play:", PHONE and 22 or 30, PHONE and 14 or 18, THEME.accent, Enum.Font.GothamBlack)
	line(levelLine(meEntry.key), PHONE and 18 or 24, PHONE and 13 or 16, THEME.text).Name = "YourPlayerLevel"
	-- XP to the next level
	local back = box(panel, pad, y + 2, pw - pad * 2, PHONE and 8 or 12, THEME.rowB)
	corner(back, 6)
	local lo, hi = Data.ME_XP_LEVELS[meEntry.level], Data.ME_XP_LEVELS[meEntry.level + 1]
	local fill = box(back, 0, 0, math.max(6, (pw - pad * 2) * (hi and (meEntry.xp - lo) / (hi - lo) or 1)), PHONE and 8 or 12, THEME.good)
	corner(fill, 6)
	y += PHONE and 14 or 22
	-- positions, laid out like a pitch
	local wait = tonumber(me.changeIn) or 0
	local bh, gap = PHONE and 30 or 44, PHONE and 4 or 8
	local bw = math.floor((pw - pad * 2 - gap * 2) / 3)
	for _, row in ipairs(ME_ROWS) do
		for i, role in ipairs(row) do
			local x = #row == 1 and pad + bw + gap or pad + (i - 1) * (bw + gap)
			local on = me.picked and me.role == role
			local b = btn(panel, PHONE and role or (role .. "  " .. string.upper(Data.ROLE_NAMES[role])), x, y, bw, bh,
				on and THEME.accent or THEME.panel2, PHONE and 14 or 15, on and THEME.header or THEME.text)
			b.Name = "MeRole_" .. role
			local tag = box(b, 7, math.floor(bh * 0.24), 5, math.floor(bh * 0.52), THEME.line[Data.ROLE_LINE[role]], "LineTag")
			corner(tag, 3)
			b.MouseButton1Click:Connect(function()
				if locked then return end
				local reply = action("meRole", role)
				show("YOURPLAYER", reply and reply.message)
			end)
		end
		y += bh + gap
	end
	local rule
	if not me.picked or (me.matches or 0) == 0 then
		rule = "Change it as much as you like until your first match, then once a week."
	elseif wait > 0 then
		rule = string.format("Next change in %s.", wait >= 86400 and (math.ceil(wait / 86400) .. " days") or (math.ceil(wait / 3600) .. " hours"))
	else
		rule = "You can change position once a week. You can change now."
	end
	line(rule, PHONE and 16 or 22, PHONE and 12 or 14, THEME.dim, Enum.Font.Gotham)
	-- hair colour (looks only)
	local sw = PHONE and 24 or 30
	text(panel, "HAIR", pad, y, 50, sw, PHONE and 12 or 14, THEME.dim, Enum.Font.GothamBold)
	for i, h in ipairs(Data.ME_HAIR) do
		local b = btn(panel, "", pad + 52 + (i - 1) * (sw + 6), y, sw, sw, rgb(h.rgb))
		b.Name = "MeHair_" .. h.name
		b.AutoButtonColor = true
		if me.hair == h.name then
			local ring = Instance.new("UIStroke")
			ring.Color = THEME.accent
			ring.Thickness = 3
			ring.Parent = b
		end
		b.MouseButton1Click:Connect(function()
			if locked then return end
			local reply = action("meHair", h.name)
			show("YOURPLAYER", reply and reply.message)
		end)
	end
	y += sw + (PHONE and 4 or 10)
	-- bottom row: always pick me, and done
	local by = ch - (PHONE and 36 or 48)
	local half = math.floor((pw - pad * 2 - gap) / 2)
	local always = btn(panel, me.always and "ALWAYS PICK ME: ON" or "ALWAYS PICK ME: OFF", pad, by, half, PHONE and 32 or 40,
		me.always and THEME.good or THEME.panel2, PHONE and 13 or 15, me.always and THEME.header or THEME.text)
	always.Name = "MeAlways"
	always.MouseButton1Click:Connect(function()
		if locked then return end
		local reply = action("meAlways", not me.always)
		show("YOURPLAYER", reply and reply.message)
	end)
	local done = btn(panel, me.picked and "DONE" or "PICK A POSITION", pad + half + gap, by, half, PHONE and 32 or 40, THEME.accent, PHONE and 14 or 16, THEME.header)
	done.Name = "MeDone"
	done.MouseButton1Click:Connect(function()
		if not locked and manager.me and manager.me.picked then
			show("CLUB")
			-- brand new players get the guided tour once they've picked their position
			if startTutorial and not manager.tutorialDone and not ((manager.record and manager.record.played or 0) > 0) then
				startTutorial(true)
			end
		end
	end)
	if message and message ~= "" then
		local m = text(panel, message, pad, y, pw - pad * 2, math.max(16, by - y - 2), PHONE and 12 or 15, THEME.text, Enum.Font.GothamBold)
		m.Name = "MeMessage"
		m.TextYAlignment = Enum.TextYAlignment.Top
	elseif not PHONE then
		text(panel, "Your skin colour comes from your Roblox avatar. You earn XP in every match you play (more for goals and wins), up to LV 30.",
			pad, y, pw - pad * 2, math.max(16, by - y - 2), 14, THEME.dim).TextYAlignment = Enum.TextYAlignment.Top
	end
end

------------------------------------------------------------
-- SQUAD: a sortable table, tap a player to see his sticker
------------------------------------------------------------
local squadSort = "ovr"
local COLUMNS = {
	{ title = "NAME", key = "name", w = 236 },
	{ title = "CLUB", key = "club", w = 160 },
	{ title = "POS", key = "pos", w = 50 },
	{ title = "ATT", key = "att", w = 50 },
	{ title = "DEF", key = "def", w = 50 },
	{ title = "PAS", key = "pas", w = 50 },
	{ title = "RAT", key = "ovr", w = 50 },
	{ title = "FIT", key = "fit", w = 54 },
	{ title = "XI", key = "xi", w = 40 },
}
local POS_ORDER = { GK = 1, LB = 2, CB = 3, RB = 4, LM = 5, CM = 6, RM = 7, LW = 8, ST = 9, RW = 10 }

local function valueOf(e, key)
	local p = e.player
	if key == "name" then
		return p.name
	elseif key == "club" then
		return e.club.name
	elseif key == "pos" then
		return POS_ORDER[Data.roleOf(p)] or 11
	elseif key == "xi" then
		return inTeam(e.key) and 1 or 0
	elseif key == "fit" then
		return fitOf(e.key)
	end
	if p.pos == "GK" and key ~= "ovr" then
		return -1
	end
	return p[key]
end

-- On a phone a tapped player fills the screen: his sticker, or his kit and shirt number
local function phoneDetails(e)
	local p = e.player
	local over = btn(content, "", 0, 0, CW, CH, Color3.new(0, 0, 0))
	over.Name = "BigSticker"
	over.BackgroundTransparency = 0.25
	over.AutoButtonColor = false
	over.ZIndex = 10
	local ch = CH - 16
	local cardW = math.min(math.floor(ch * 0.69), math.floor(CW * 0.45))
	local left = box(over, 8, 8, cardW, ch)
	left.BackgroundTransparency = 1
	local rw = CW - cardW - 24
	local right = box(over, cardW + 16, 8, rw, ch, THEME.panel, "Details")
	corner(right, 8)
	local selected = inTeam(e.key)
	local showKit = selected ~= nil
	local function draw(message)
		left:ClearAllChildren()
		right:ClearAllChildren()
		text(right, p.name, 10, 4, rw - 20, 32, 19, THEME.text, Enum.Font.GothamBold)
		local close = btn(right, "CLOSE", 10, ch - 48, rw - 20, 40, THEME.panel2, 16)
		close.Name = "CloseDetails"
		close.Activated:Connect(function()
			over:Destroy()
		end)
		if not showKit then
			local rec = collection[e.key]
			local worn = e
			if inTeam(e.key) then worn = table.clone(e); worn.teamKit = true end -- in your team: your kit
			makeCard(worn, rec ~= nil and rec.shiny > 0).Parent = left
			local isGK = p.pos == "GK"
			text(right, string.format("%s   %s\n%s", Data.roleOf(p), e.club.name,
				isGK and ("RATING " .. p.ovr) or string.format("ATT %d   DEF %d   PAS %d", p.att, p.def, p.pas)), 10, 40, rw - 20, 60, 15, THEME.dim, Enum.Font.GothamBold)
			text(right, string.format("FIT %d%%%s", fitOf(e.key), injuries[e.key] and ((manager.suspended or {})[e.key] and "   SUSPENDED" or "   INJURED") or ""), 10, 104, rw - 20, 26, 15, injuries[e.key] and THEME.bad or fitColour(fitOf(e.key)), Enum.Font.GothamBold)
			text(right, levelLine(e.key), 10, 132, rw - 20, 26, 15, THEME.accent, Enum.Font.GothamBold)
			text(right, screens.careerLine(e.key), 10, 160, rw - 20, 26, 15, THEME.text, Enum.Font.GothamBold).Name = "CareerLine"
			screens.ownCelebButton(right, e.key, 10, 184, rw - 20, 30)
			if selected then
				btn(right, "SHOW CLUB KIT", 10, ch - 96, rw - 20, 40, THEME.panel2, 16).Activated:Connect(function()
					showKit = true
					draw()
				end)
			end
			return
		end
		local style = Data.style(manager.style)
		local shape = Data.parseFormation(team.formation)
		local keeper = Data.lineFor(shape, selected) == "GK"
		local strip = Data.strip(style, keeper and "keeper" or "home")
		local number = (manager.shirtNumbers or {})[selected] or selected
		local view = Instance.new("ViewportFrame")
		view.Name = "SquadKitPreview"
		view.Size = UDim2.fromScale(1, 1)
		view.BackgroundColor3 = THEME.panel
		view.Parent = left
		corner(view, 8)
		buildAvatar(view, e, { kit = strip, keeper = keeper, pose = "stand", ball = false, crest = Badge.rects(style, 12), crestSamples = 12 })
		-- (his numbers, which the list on a phone leaves out; his shirt number is in the box below)
		text(right, p.pos == "GK" and string.format("GK   RATING %d", p.ovr) or string.format("%s   ATT %d   DEF %d   PAS %d", Data.roleOf(p), p.att, p.def, p.pas),
			10, 38, rw - 20, 26, 15, THEME.accent, Enum.Font.GothamBold).Name = "HisNumbers"
		local input = Instance.new("TextBox")
		input.Name = "ShirtNumberInput"
		input.Size = UDim2.fromOffset(70, 42)
		input.Position = UDim2.fromOffset(10, 70)
		input.BackgroundColor3 = THEME.panel2
		input.TextColor3 = THEME.text
		input.TextSize = 20
		input.Text = tostring(number)
		input.ClearTextOnFocus = false
		input.Parent = right
		corner(input, 4)
		local save = btn(right, "SET NUMBER", 88, 70, rw - 98, 42, THEME.accent, 16, THEME.header)
		save.Name = "SaveShirtNumber"
		save.Activated:Connect(function()
			if not locked then
				local reply = action("shirtNumber", { key = e.key, number = tonumber(input.Text) })
				draw(reply.message)
			end
		end)
		text(right, message or "Choose 1 to 99.", 10, 116, rw - 20, 40, 14, THEME.dim)
		text(right, screens.careerLine(e.key), 10, 160, rw - 20, 26, 15, THEME.text, Enum.Font.GothamBold).Name = "CareerLine"
		screens.ownCelebButton(right, e.key, 10, 184, rw - 20, 30)
		local toggle = btn(right, "SHOW STICKER", 10, ch - 96, rw - 20, 40, THEME.panel2, 16)
		toggle.Name = "ShowOriginalSticker"
		toggle.Activated:Connect(function()
			showKit = false
			draw()
		end)
	end
	draw()
end

screens.SQUAD = function()
	if not PHONE then
		title(content, "SQUAD")
	end
	local owned = ownedEntries()
	table.sort(owned, function(a, b)
		if (a.me == true) ~= (b.me == true) then
			return a.me == true -- you always sit on the first row
		end
		local va, vb = valueOf(a, squadSort), valueOf(b, squadSort)
		if va ~= vb then
			if type(va) == "string" then
				return va < vb
			end
			if squadSort == "pos" then
				return va < vb
			end
			return va > vb
		end
		return a.player.ovr > b.player.ovr
	end)
	local columns = COLUMNS
	local left, headY, headH, rowH = 24, 60, 32, 42 -- rows like name tags, a gap between them (it was a spreadsheet)
	if PHONE then
		left, headY, headH, rowH = 8, 5, 36, 46
		-- only what you need to pick a team: tap a player for his club, his numbers and the rest
		columns = { { title = "NAME", key = "name", w = CW - 28 - 330 }, { title = "POSITION", key = "pos", w = 110 },
			{ title = "RATING", key = "ovr", w = 110 }, { title = "FITNESS", key = "fit", w = 110 } }
	else
		text(content, string.format("%d players. Tap a player to see him.", #owned), 230, 8, 620, 38, 17, THEME.text, Enum.Font.GothamBold)
	end

	local tableW = 0
	for _, c in ipairs(columns) do
		tableW += c.w
	end
	local head = box(content, left, headY, tableW, headH, THEME.header)
	corner(head, 10)
	local x = 0
	for _, c in ipairs(columns) do
		local h = btn(head, (c.key == "name" and "   " or "") .. c.title .. (squadSort == c.key and " ▼" or ""), x, 0, c.w, headH, THEME.header, 14)
		h.TextXAlignment = Enum.TextXAlignment.Left
		h.MouseButton1Click:Connect(function()
			squadSort = c.key
			show("SQUAD")
		end)
		x += c.w
	end

	local preview
	if not PHONE then
		preview = box(content, 24 + tableW + 24, 60, CW - tableW - 72, 470, THEME.panel, "SquadPreview")
		-- never an empty box: the first player (you) is shown until another is tapped (tidy-screens)
	end

	local list = scroller(content, left, headY + headH, tableW + 10, CH - headY - headH - (PHONE and 6 or 18))
	list.Position += UDim2.fromOffset(0, PHONE and 3 or 5)
	list:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, PHONE and 3 or 5)
	local LINE_COLOUR = THEME.line
	local lit -- the one shown on the right
	for i, e in ipairs(owned) do
		local p = e.player
		local r = Instance.new("TextButton")
		r.Size = UDim2.fromOffset(tableW, rowH)
		r.BackgroundColor3 = e.me and Color3.fromRGB(70, 40, 110) or i % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.AutoButtonColor = true
		r.LayoutOrder = i
		r.Parent = list
		corner(r, 11)
		local mine = inTeam(e.key)
		local chipX, chipW = 0, 0
		for _, c in ipairs(columns) do
			if c.key == "pos" then chipW = PHONE and 56 or c.w break end
			chipX += c.w
		end
		local chip = box(r, chipX - 3, math.floor(rowH * 0.17), chipW - 4, math.floor(rowH * 0.66), LINE_COLOUR[p.pos] or THEME.tab, "PosChip")
		corner(chip, 8)
		if mine then -- in your eleven: a yellow tag down the side
			local tag = box(r, 0, math.floor(rowH * 0.22), 5, math.floor(rowH * 0.56), THEME.accent, "InTeamTag")
			corner(tag, 3)
		end
		local isGK = p.pos == "GK"
		local values = {
			name = (injuries[e.key] and "✚ " or "") .. (e.me and "★ " or "") .. p.name .. (e.me and string.format(" (YOU, LV %d)", e.level) or ""), club = clubNameOf(e), pos = Data.roleOf(p),
			att = isGK and "-" or tostring(p.att), def = isGK and "-" or tostring(p.def), pas = isGK and "-" or tostring(p.pas),
			ovr = tostring(p.ovr), fit = fitOf(e.key) .. "%", xi = inTeam(e.key) and "✓" or "",
		}
		local cx = 0
		for _, c in ipairs(columns) do
			local k = c.key
			local name, big = k == "name", k == "ovr"
			local t = text(r, values[k], cx + (name and 12 or 6), 0, c.w - (name and 14 or 8), rowH, big and 19 or name and (PHONE and 16 or 17) or 15,
				(big or k == "xi") and THEME.accent or (name or k == "pos") and Color3.new(1, 1, 1) or THEME.text, (name or big or k == "xi") and Enum.Font.GothamBlack or Enum.Font.GothamBold)
			if k == "pos" then t.TextXAlignment = Enum.TextXAlignment.Center t.Position = UDim2.fromOffset(cx - 3, 0) t.Size = UDim2.fromOffset(chipW - 4, rowH) end
			t.TextWrapped = false
			t.TextTruncate = Enum.TextTruncate.AtEnd
			cx += c.w
		end
  r.Name="SquadPlayer_"..e.key
  local function open()
   if PHONE then
    phoneDetails(e)
    return
   end
   if lit then lit:Destroy() end
   lit=Instance.new("UIStroke")
   lit.Name="Picked"
   lit.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
   lit.Color=THEME.accent
   lit.Thickness=2
   lit.Parent=r
   local width=CW-tableW-72
   local function toggle(parent,name,label,run)
    local b=btn(parent,label,12,410,width-24,36,THEME.panel2,16)
    b.Name=name
    b.Activated:Connect(run)
   end
   local selected=inTeam(e.key)
   local function sticker()
    preview:ClearAllChildren()
    THEME.cardEdge(preview)
    local rec=collection[e.key]
    local holder=box(preview,18,8,width-36,selected and 349 or 389,THEME.panel)
    holder.BackgroundTransparency=1
    local worn=e
    if selected then worn=table.clone(e) worn.teamKit=true end -- in your team: your kit
    makeCard(worn,rec~=nil and rec.shiny>0).Parent=holder
    text(preview,screens.careerLine(e.key),12,selected and 359 or 407,width-24,22,14,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center).Name="CareerLine"
    text(preview,levelLine(e.key),12,selected and 381 or 431,width-24,24,14,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center).Name="LevelLine"
   end
   if not selected then sticker() return end
   local function clubKit(message)
    preview:ClearAllChildren()
    THEME.cardEdge(preview)
    local style=Data.style(manager.style)
    local shape=Data.parseFormation(team.formation)
    local keeper=Data.lineFor(shape,selected)=="GK"
    local strip=Data.strip(style,keeper and "keeper" or "home")
    text(preview,p.name,10,8,width-20,34,19,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
    local number=(manager.shirtNumbers or {})[selected] or selected
    text(preview,(keeper and "YOUR GOALKEEPER KIT" or "YOUR HOME KIT").."   /   #"..number,10,44,width-20,26,14,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
    local view=Instance.new("ViewportFrame")
    view.Name="SquadKitPreview"
    view.Size=UDim2.fromOffset(width-20,190) -- (he stands on top of the celebration button)
    view.Position=UDim2.fromOffset(10,74)
    text(preview,screens.careerLine(e.key),10,302,width-20,22,14,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center).Name="CareerLine"
    view.BackgroundTransparency=1
    view.Parent=preview
    buildAvatar(view,e,{kit=strip,keeper=keeper,pose="stand",ball=false,crest=Badge.rects(style,24),crestSamples=24})
    screens.ownCelebButton(preview,e.key,12,268,width-24,30)
    local input=Instance.new("TextBox")
    input.Name="ShirtNumberInput"
    input.Size=UDim2.fromOffset(64,36)
    input.Position=UDim2.fromOffset(12,332)
    input.BackgroundColor3=THEME.panel2
    input.TextColor3=THEME.text
    input.TextSize=18
    input.Text=tostring(number)
    input.ClearTextOnFocus=false
    input.Parent=preview
    corner(input,10)
    local save=btn(preview,"ASSIGN NUMBER",84,332,width-96,36,THEME.panel2,15)
    save.Name="SaveShirtNumber"
    save.Activated:Connect(function()
     if not locked then
      local value=tonumber(input.Text)
      local reply=action("shirtNumber",{key=e.key,number=value})
      clubKit(reply.message)
     end
    end)
    text(preview,message or "Choose 1–99.",12,373,width-24,33,13,THEME.dim)
    toggle(preview,"ShowOriginalSticker","VIEW ORIGINAL STICKER",function()
     sticker()
     toggle(preview,"ShowClubKit","BACK TO CLUB KIT",function() clubKit() end)
    end)
   end
   clubKit()
  end
  r.MouseButton1Click:Connect(open)
  if i == 1 and not PHONE then open() end
	end
end

------------------------------------------------------------
-- TACTICS: formation on a pitch, tap a player to swap him
------------------------------------------------------------
-- How strong the picked team is in each area, with out-of-position men cut by 25%
local JOBS = {
	DEF = { att = 0.10, pas = 0.25, def = 1.00 },
	MID = { att = 0.30, pas = 1.00, def = 0.30 },
	FWD = { att = 1.00, pas = 0.25, def = 0.10 },
}
local function teamRatings(slots, shape)
	local sum = { att = 0, pas = 0, def = 0 }
	local weight = { att = 0, pas = 0, def = 0 }
	local keeper = 0
	for i, key in ipairs(slots) do
		local p = Data.BY_KEY[key].player
		local role = Data.roleFor(shape, i)
		local k = Data.roleFit(Data.roleOf(p), role)
		if role == "GK" then
			keeper = p.pos == "GK" and p.ovr or p.ovr * k
		else
			local jobs = JOBS[Data.ROLE_LINE[role]]
			for stat, w in pairs(jobs) do
				sum[stat] += w * p[stat] * k
				weight[stat] += w
			end
		end
	end
	return {
		ATTACK = sum.att / math.max(1, weight.att),
		MIDFIELD = sum.pas / math.max(1, weight.pas),
		DEFENCE = sum.def / math.max(1, weight.def),
		KEEPER = keeper,
	}
end

local STYLE_COLOURS = { ATTACK = THEME.bad, NEUTRAL = THEME.draw, DEFEND = THEME.good }

screens.TACTICS = function(pickSlot)
	if not team then
		return
	end
	local shape = Data.parseFormation(team.formation)
	local style = Data.cleanStyle(team.style)

	-- formation picker (on a phone it takes the place of the title)
	local px, py, ph = 350, 6, 36 -- clear of the header bar
	if PHONE then
		px, py, ph = 8, 4, 38
	else
		title(content, "YOUR TEAM")
	end
	local prev = btn(content, "◀", px, py, PHONE and 44 or 40, ph)
	text(content, team.formation, px + (PHONE and 46 or 42), py, PHONE and 80 or 100, ph, 22, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local nextB = btn(content, "▶", px + (PHONE and 128 or 144), py, PHONE and 44 or 40, ph)
	local auto = btn(content, PHONE and "AUTO" or "AUTO PICK", px + (PHONE and 176 or 196), py, PHONE and 72 or 170, ph, THEME.accent, PHONE and 16 or 18, THEME.header)
	auto.Name = "AutoPick"
	local function shift(step)
		local idx = 1
		for k, f in ipairs(Data.FORMATIONS) do
			if f == team.formation then
				idx = k
			end
		end
		idx = (idx - 1 + step) % #Data.FORMATIONS + 1
		setTeam(Data.FORMATIONS[idx], nil)
		if currentScreen == "TACTICS" then show("TACTICS") end
	end
	prev.MouseButton1Click:Connect(function()
		shift(-1)
	end)
	nextB.MouseButton1Click:Connect(function()
		shift(1)
	end)
	auto.MouseButton1Click:Connect(function()
		setTeam(team.formation, nil)
		if currentScreen == "TACTICS" then show("TACTICS") end
	end)

	-- playing style: Attack beats Neutral, Neutral beats Defend, Defend beats Attack.
	-- Computer: on its own row under the title (tidy-screens: the top row was crowded).
	local sy, sh = PHONE and py or 51, PHONE and ph or 30
	if not PHONE then
		text(content, "STYLE", 24, sy, 60, sh, 16, THEME.accent, Enum.Font.GothamBlack)
	end
	for n, name in ipairs(Data.STYLES) do
		local on = name == style
		local b = btn(content, name, PHONE and 262 + (n - 1) * 122 or 86 + (n - 1) * 116, sy, PHONE and 116 or 110, sh, on and STYLE_COLOURS[name] or THEME.panel2, PHONE and 15 or 16, on and THEME.header or THEME.text)
		b.Name = "Style" .. name
		screens.btnIcon(b, "controls", string.lower(name))
		b.MouseButton1Click:Connect(function()
			setTeam(team.formation, team.slots, name)
			if currentScreen == "TACTICS" then show("TACTICS", pickSlot) end
		end)
	end
	if not PHONE then
		local about = text(content, Data.STYLE_ABOUT[style], 444, sy, CW - 24 - 444, sh, 15, STYLE_COLOURS[style], Enum.Font.GothamBold)
		about.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.MinTextSize = 15, 12
		cap.Parent = about
	end

	-- the pitch, attacking upwards, with a wee sticker card in every position
	local PW, PH, top = 520, 460, 86
	if PHONE then
		PW, PH, top = math.floor(CW * 0.6), CH - 50, 46
	end
	local RED = Color3.fromRGB(200, 40, 40) -- deeper than THEME.bad, so white writing on it is easy to read
	local TIRED = Color3.fromRGB(240, 140, 30)
	local NAVY = Color3.fromRGB(15, 25, 60)
	-- job 4f: the role next to his own in the same line (LM at CM, CB at LB...) is only 10% worse: amber, not red
	local AMBER = Color3.fromRGB(255, 176, 0)
	local NEAR = Data.NEIGHBOUR_ROLE or 0.9
	local function nearby(natural, role)
		return natural ~= role and Data.roleFit(natural, role) >= NEAR - 1e-6
	end
	local pitch = box(content, PHONE and 8 or 24, top, PW, PH, THEME.pitch, "Pitch")
	THEME.cardEdge(pitch)
	local areaY = PHONE and 44 or 70
	THEME.markPitch(pitch, PW, PH, areaY)
	-- the cards sit on their own clear layer over the pitch markings
	local layer = Instance.new("Frame")
	layer.Name = "Cards"
	layer.BackgroundTransparency = 1
	layer.Position = UDim2.fromOffset(0, 0)
	layer.Size = UDim2.fromOffset(PW, PH)
	layer.Parent = pitch
	local most = math.max(shape.DEF, shape.MID, shape.FWD)
	-- the real sticker card (makeCard, 2 wide by 3 high) as big as fits: four rows down the pitch,
	-- the widest row across it. A spot is the card plus a bit either side for the warning ribbon.
	local spotW = math.floor(PW / most) - (PHONE and 4 or 8)
	local cardH = math.floor((PH - 5 * (PHONE and 3 or 6)) / 4)
	local cardW = math.floor(cardH * 2 / 3)
	if cardW > spotW then
		cardW = spotW
		cardH = math.floor(cardW * 3 / 2)
	end
	local gap = (PH - 4 * cardH) / 5
	local ROW = { FWD = 0, MID = 1, DEF = 2, GK = 3 }
	local counts = { GK = 1, DEF = shape.DEF, MID = shape.MID, FWD = shape.FWD }
	local seenInLine = { GK = 0, DEF = 0, MID = 0, FWD = 0 }
	local wrongCount, hurtCount, tiredCount, keeperSwap, banCount, nearCount = 0, 0, 0, false, 0, 0

	-- a small label on a card: one line, shrinks to fit, never under 10
	local function cardText(parent, s, x, y, w, h, maxSize, colour, font, align, name, minSize)
		local t = text(parent, s, x, y, w, h, maxSize, colour, font or Enum.Font.GothamBlack, align or Enum.TextXAlignment.Center)
		t.Name = name or "CardText"
		t.TextWrapped = false
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.MinTextSize = maxSize, minSize or 10
		cap.Parent = t
		return t
	end

	-- one position: his real sticker card, what's wrong on top of it, and a clear button over the lot
	local function slotCard(i, key)
		local line = Data.lineFor(shape, i)
		local role = Data.roleFor(shape, i)
		seenInLine[line] += 1
		local e = Data.BY_KEY[key]
		local p = e.player
		local natural = Data.roleOf(p)
		local near = nearby(natural, role) -- a bit out of position (amber, -10%)
		local wrong = natural ~= role and not near -- properly out of position (red, -25% or a keeper swap)
		local hurt = injuries[key]
		local banned = hurt and (manager.suspended or {})[key] -- a red card ban sits in injuries too
		local fit = fitOf(key)
		local tired = fit < 60
		if near then
			nearCount += 1
		end
		if wrong then
			wrongCount += 1
			if natural == "GK" or role == "GK" then
				keeperSwap = true
			end
		end
		if banned then
			banCount += 1
		elseif hurt then
			hurtCount += 1
		end
		if tired then
			tiredCount += 1
		end
		local cx = PW / counts[line] * (seenInLine[line] - 0.5)
		local spot = Instance.new("Frame")
		spot.Name = "Spot" .. i
		spot.BackgroundTransparency = 1
		spot.Position = UDim2.fromOffset(math.floor(cx - spotW / 2), math.floor(gap + ROW[line] * (cardH + gap)))
		spot.Size = UDim2.fromOffset(spotW, cardH)
		spot.Parent = layer
		local cardX = math.floor((spotW - cardW) / 2)

		-- the card itself, the same one the Sticker Book shows (your own one for you, shiny if he is)
		local holder = Instance.new("Frame")
		holder.Name = "CardFrame"
		holder.BackgroundTransparency = 1
		holder.Position = UDim2.fromOffset(cardX, 0)
		holder.Size = UDim2.fromOffset(cardW, cardH)
		holder.ZIndex = 1
		holder.Parent = spot
		corner(holder, 8)
		local rec = collection[key]
		local worn = table.clone(e)
		worn.teamKit = true -- in your team: your kit and badge
		makeCard(worn, not e.me and rec ~= nil and rec.shiny > 0, UDim2.fromOffset(cardW, cardH)).Parent = holder
		local border = Instance.new("UIStroke")
		border.Name = "Border"
		border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		border.Thickness = (wrong or near or pickSlot == i) and 4 or 0
		border.Color = pickSlot == i and THEME.accent or near and AMBER or RED
		border.Parent = holder

		-- the warnings sit on their own layer over the card
		local over = Instance.new("Frame")
		over.Name = "Warnings"
		over.BackgroundTransparency = 1
		over.Size = UDim2.fromOffset(spotW, cardH)
		over.ZIndex = 2
		over.Parent = spot
		if hurt then
			local shade = box(over, cardX, 0, cardW, cardH, Color3.new(0, 0, 0), "HurtShade")
			shade.BackgroundTransparency = 0.45
			corner(shade, 8)
		end
		-- the position this spot wants, on every spot (red if he's well out of it, amber if it's the one
		-- next to his), with a navy outline so it reads on any card; his shirt number if there's room
		local rowH = PHONE and 15 or 18
		local pillW = PHONE and 24 or 30
		local pill = box(over, cardX, 0, pillW, rowH, wrong and RED or near and AMBER or THEME.accent, "RolePill")
		corner(pill, 4)
		local pillEdge = Instance.new("UIStroke")
		pillEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		pillEdge.Color, pillEdge.Thickness = NAVY, 1
		pillEdge.Parent = pill
		cardText(pill, role, 0, 0, pillW, rowH, PHONE and 11 or 13, wrong and THEME.text or NAVY, nil, nil, "Role")
		local numW = PHONE and 16 or 20
		if cardW - pillW >= numW + 4 then
			local numBack = box(over, cardX + cardW - numW, 0, numW, rowH, NAVY, "NumberBox")
			corner(numBack, 4)
			cardText(numBack, tostring((manager.shirtNumbers or {})[i] or i), 0, 0, numW, rowH, PHONE and 11 or 13, THEME.text, nil, nil, "ShirtNumber")
		end

		-- what's wrong, as a ribbon across the bottom of the card (a bit wider than it, so the words
		-- stay big enough): suspended, injured, then out of position, then tired
		local stripH = PHONE and 14 or 16
		local stripW = math.min(spotW, cardW + (PHONE and 22 or 20))
		local stripC, say, ink
		if banned then
			stripC, say, ink = Color3.fromRGB(20, 20, 24), PHONE and "BANNED" or "SUSPENDED", THEME.text
		elseif hurt then
			stripC, say, ink = Color3.new(1, 1, 1), "✚ INJURED", RED
		elseif wrong or near then
			local lose = math.floor((1 - Data.roleFit(natural, role)) * 100 + 0.5)
			stripC, say, ink = near and AMBER or RED, (PHONE and "⚠ " .. natural or "⚠ IS A " .. natural) .. " -" .. lose .. "%", near and NAVY or THEME.text
		elseif tired then
			stripC, say, ink = TIRED, "TIRED " .. fit .. "%", NAVY
		end
		-- his name, big enough to read, across the bottom of the card (the card's own name is tiny
		-- at this size and gets cut). A warning ribbon goes just above it. (tidy-screens)
		local nameH = PHONE and 14 or 17
		local surname = e.me and p.name or (p.name:match("(%S+)$") or p.name)
		-- (a long one gets a wider plate: a manager's own username can be 20 letters, and lost its end)
		local nameW = math.min(spotW, cardW + (PHONE and 22 or 20) + math.max(0, #surname - 10) * 6)
		local plate = box(over, math.floor((spotW - nameW) / 2), cardH - nameH, nameW, nameH, NAVY, "NamePlate")
		corner(plate, 3)
		cardText(plate, string.upper(surname), 2, 0, nameW - 4, nameH, PHONE and 12 or 14, THEME.text, nil, nil, "PlayerName", 8) -- (8: SLIDETACKLE lost its E on a phone)
		local bottom = cardH - nameH - 1
		if stripC then
			local sx = math.floor((spotW - stripW) / 2)
			local s = box(over, sx, bottom - stripH - 1, stripW, stripH, stripC, "Warning")
			corner(s, 3)
			local left = 1
			if banned then
				-- a wee picture (league art: suspended), so a ban looks different from an injury at a glance
				local icon = Instance.new("ImageLabel")
				icon.Name = "SuspendedIcon"
				icon.BackgroundTransparency = 1
				icon.Image = "rbxassetid://134719746398413"
				icon.ScaleType = Enum.ScaleType.Fit
				icon.Position = UDim2.fromOffset(1, 0)
				icon.Size = UDim2.fromOffset(stripH, stripH)
				icon.Parent = s
				left = stripH + 2
			end
			cardText(s, say, left, 0, stripW - 1 - left, stripH, PHONE and 11 or 12, ink, nil, nil, "WarningText")
			bottom = bottom - stripH - 1
		end
		-- legs left: a wee bar (orange when he's tired), and the number too on a computer
		if fit < 100 and not hurt then
			local track = box(over, cardX + 3, bottom - 5, cardW - 6, 4, NAVY, "FitBar")
			box(track, 0, 0, math.max(2, math.floor((cardW - 6) * fit / 100)), 4, tired and TIRED or fitColour(fit), "FitFill")
			if not PHONE and not stripC then
				local chip = box(over, cardX + cardW - 36, bottom - 5 - 16, 36, 15, tired and TIRED or fitColour(fit), "FitChip")
				corner(chip, 4)
				cardText(chip, fit .. "%", 0, 0, 36, 15, 12, NAVY, nil, nil, "Fit")
			end
		end

		-- the tap target: a clear button over the whole spot (tutorial and tests use the name)
		local tap = Instance.new("TextButton")
		tap.Name = "Slot" .. i
		tap.Text = ""
		tap.AutoButtonColor = false
		tap.BackgroundTransparency = 1
		tap.Position = UDim2.fromOffset(0, 0)
		tap.Size = UDim2.fromOffset(spotW, cardH)
		tap.ZIndex = 3
		tap.Parent = spot
		tap:SetAttribute("OutOfPosition", wrong)
		tap:SetAttribute("NearPosition", near)
		tap.MouseButton1Click:Connect(function()
			show("TACTICS", i)
		end)
	end
	for i, key in ipairs(team.slots) do
		slotCard(i, key)
	end

	-- right-hand side: the team sheet and strength, or the list to pick from
	local SW = PHONE and CW - PW - 24 or CW - PW - 72
	local side = box(content, PHONE and PW + 16 or PW + 48, top, SW, PH, THEME.panel)
	if not pickSlot then
		local penalty = keeperSwap and "25-70%" or "25%"
		local others = {}
		if banCount > 0 then
			table.insert(others, PHONE and string.format("%d suspended: a sub fills in", banCount) or string.format("%d suspended (red card ban: a sub will fill in)", banCount))
		end
		if hurtCount > 0 then
			table.insert(others, PHONE and string.format("✚ %d injured: a sub fills in", hurtCount) or string.format("✚ %d injured (a sub will fill in)", hurtCount))
		end
		if tiredCount > 0 then
			table.insert(others, PHONE and string.format("%d tired: AUTO rests %s", tiredCount, tiredCount == 1 and "him" or "them") or string.format("%d tired (rest %s: AUTO PICK will)", tiredCount, tiredCount == 1 and "him" or "them"))
		end
		-- your player-manager's own position: does this formation even have a slot for it? (job 4f)
		do
			if meEntry and manager.me and manager.me.picked and Data.formationsWith then
				local mine = Data.roleOf(meEntry.player)
				local has = {}
				for i = 1, 11 do
					has[Data.roleFor(shape, i)] = true
				end
				if not has[mine] then
					local try = Data.formationsWith(mine)
					table.insert(others, 1, string.format("Your formation has no %s%s", string.upper(Data.ROLE_NAMES[mine] or mine),
						#try > 0 and ": try " .. table.concat(try, " or ", 1, math.min(#try, PHONE and 2 or 3)) or ""))
				end
			end
		end
		if nearCount > 0 then
			table.insert(others, 1, PHONE and string.format("%d a bit out of position: -10%%", nearCount)
				or string.format("%d %s a bit out of position: 10%% worse", nearCount, nearCount == 1 and "player" or "players"))
		end
		local r = teamRatings(team.slots, shape)
		if PHONE then
			-- on a phone the cards are the team sheet: this side is the warning, a hint and the strength bars
			text(side, "YOUR TEAM", 10, 4, SW - 20, 24, 16, THEME.accent, Enum.Font.GothamBlack)
			local y = 32
			if wrongCount > 0 or #others > 0 then
				local lines = {}
				if wrongCount > 0 then
					table.insert(lines, string.format("⚠ %d out of position", wrongCount))
					table.insert(lines, (wrongCount == 1 and "He plays " or "They play ") .. penalty .. " worse.")
					table.insert(lines, "Tap AUTO or a red card.")
				end
				for _, s in ipairs(others) do
					table.insert(lines, s)
				end
				local bh = #lines * 16 + 8
				local banner = box(side, 6, y, SW - 12, bh, wrongCount > 0 and RED or nearCount > 0 and AMBER or TIRED, "WarningBanner")
				corner(banner, 6)
				local w = text(banner, table.concat(lines, "\n"), 8, 4, SW - 28, bh - 8, 13, wrongCount > 0 and THEME.text or NAVY, Enum.Font.GothamBold)
				w.TextWrapped = false
				w.TextScaled = true
				local wCap = Instance.new("UITextSizeConstraint")
				wCap.MaxTextSize, wCap.MinTextSize = 13, 10
				wCap.Parent = w
				w.Name = "TeamWarning"
				y += bh + 6
			end
			text(side, "Tap a card to change a player.", 10, y, SW - 20, 34, 13, THEME.dim, Enum.Font.Gotham)
			for n, name in ipairs({ "ATTACK", "MIDFIELD", "DEFENCE", "KEEPER" }) do
				local by = PH - 4 * 24 - 6 + (n - 1) * 24
				text(side, name, 10, by, 78, 22, 12, THEME.dim, Enum.Font.GothamBold)
				local back = box(side, 90, by + 6, SW - 136, 10, THEME.rowB)
				corner(back, 5)
				local value = math.clamp(r[name], 0, 100)
				local fill = box(back, 0, 0, math.max(4, (SW - 136) * value / 100), 10, value >= 75 and THEME.good or value >= 60 and THEME.draw or THEME.bad)
				corner(fill, 5)
				text(side, tostring(math.floor(value + 0.5)), SW - 42, by, 34, 22, 13, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
			end
			return
		end
		local rowH = 27
		text(side, "TEAM SHEET", 16, 6, 200, 28, 18, THEME.accent, Enum.Font.GothamBlack)
		text(side, "Tap a card to change a player.", 220, 6, SW - 236, 28, 14, THEME.dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)
		for i, key in ipairs(team.slots) do
			local role = Data.roleFor(shape, i)
			local p = Data.BY_KEY[key].player
			local near = nearby(Data.roleOf(p), role)
			local wrong = Data.roleOf(p) ~= role and not near
			local hurt = injuries[key]
			local y = 36 + (i - 1) * rowH
			if i % 2 == 1 then corner(box(side, 8, y, SW - 16, rowH - 1, THEME.rowA, "SheetRow"), 8) end
			local chip = THEME.roleChip(side, role, 14, y + 3, 40, rowH - 7, 13)
			if wrong or near then chip.BackgroundColor3 = wrong and RED or AMBER chip:FindFirstChildOfClass("TextLabel").TextColor3 = wrong and THEME.text or NAVY end
			local nameT = text(side, p.name, 64, y, SW - 270, rowH - 1, 15, (wrong or hurt) and THEME.bad or near and AMBER or THEME.text, Enum.Font.GothamBold)
			nameT.TextWrapped = false
			nameT.TextTruncate = Enum.TextTruncate.AtEnd
			local fit = fitOf(key)
			local note = fit < 100 and string.format("%d   FIT %d%%", p.ovr, fit) or tostring(p.ovr)
			if hurt then
				note = string.format("%s (%d)", (manager.suspended or {})[key] and "SUSPENDED" or "INJURED", hurt)
			elseif wrong or near then
				note = string.format("is a %s: -%d%%", Data.roleOf(p), math.floor((1 - Data.roleFit(Data.roleOf(p), role)) * 100 + 0.5))
			end
			text(side, note, SW - 196, y, 180, rowH - 1, 14, (wrong or hurt) and THEME.bad or near and AMBER or fit < 100 and fitColour(fit) or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		end
		-- strength bars
		local y0 = 36 + 11 * rowH + 8
		for n, name in ipairs({ "ATTACK", "MIDFIELD", "DEFENCE", "KEEPER" }) do
			local y = y0 + (n - 1) * 24
			text(side, name, 16, y, 100, 22, 13, THEME.dim, Enum.Font.GothamBold)
			local back = box(side, 120, y + 5, SW - 190, 12, THEME.rowB)
			corner(back, 6)
			local value = math.clamp(r[name], 0, 100)
			local fill = box(back, 0, 0, math.max(4, (SW - 190) * value / 100), 12, value >= 75 and THEME.good or value >= 60 and THEME.draw or THEME.bad)
			corner(fill, 6)
			text(side, tostring(math.floor(value + 0.5)), SW - 62, y, 46, 22, 14, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
		end
		-- the big warning under the pitch: never blocks anything, just says what's wrong and how to fix it
		if wrongCount > 0 or #others > 0 then
			local lines = {}
			if wrongCount > 0 then
				table.insert(lines, string.format("⚠ %d %s out of position: %s %s worse. Tap AUTO PICK or tap the red cards to fix.",
					wrongCount, wrongCount == 1 and "player" or "players", wrongCount == 1 and "he plays" or "they play", penalty))
			end
			if #others > 0 then
				table.insert(lines, table.concat(others, "     "))
			end
			local banner = box(content, 24, top + PH + 6, CW - 48, 42, wrongCount > 0 and RED or nearCount > 0 and AMBER or TIRED, "WarningBanner")
			corner(banner, 6)
			local w = text(banner, table.concat(lines, "\n"), 12, 2, CW - 72, 38, #lines > 1 and 14 or 16, wrongCount > 0 and THEME.text or NAVY, Enum.Font.GothamBold)
			w.TextWrapped = false
			w.TextScaled = true
			local wCap = Instance.new("UITextSizeConstraint")
			wCap.MaxTextSize, wCap.MinTextSize = #lines > 1 and 14 or 16, 11
			wCap.Parent = w
			w.Name = "TeamWarning"
		end
		return
	end

	local role = Data.roleFor(shape, pickSlot)
	text(side, PHONE and "PICK A " .. role or "PICK A " .. string.upper(Data.ROLE_NAMES[role]) .. " (" .. role .. ")", PHONE and 8 or 16, PHONE and 4 or 8, SW - (PHONE and 96 or 120), PHONE and 36 or 30, PHONE and 16 or 18, THEME.accent, Enum.Font.GothamBlack)
	local back = btn(side, "BACK", SW - (PHONE and 84 or 96), PHONE and 4 or 8, PHONE and 78 or 80, PHONE and 36 or 30)
	back.MouseButton1Click:Connect(function()
		show("TACTICS")
	end)
	local choices = ownedEntries()
	local function rank(e)
		if injuries[e.key] then
			return 3
		end
		if Data.roleOf(e.player) == role then
			return 0
		end
		return nearby(Data.roleOf(e.player), role) and 1 or 2
	end
	table.sort(choices, function(a, b)
		local ra, rb = rank(a), rank(b)
		if ra ~= rb then
			return ra < rb
		end
		return a.player.ovr > b.player.ovr
	end)
	local list = scroller(side, PHONE and 4 or 8, 44, SW - (PHONE and 8 or 16), PH - 52)
	local rowW = SW - (PHONE and 20 or 28)
	local order, lastGroup = 0, nil
	local GROUPS = {
		[0] = { "✓ PLAYS " .. role .. ": NO PENALTY", THEME.good, "GroupRight" },
		[1] = { PHONE and "≈ NEARBY: -10%" or "≈ PLAYS NEARBY: -10%", AMBER, "GroupNear" },
		[2] = { PHONE and "⚠ OTHERS: WORSE HERE" or "⚠ OTHER POSITIONS: PLAY WORSE HERE", THEME.bad, "GroupWrong" },
		[3] = { "✚ INJURED OR SUSPENDED", THEME.bad, "GroupInjured" },
	}
	for _, e in ipairs(choices) do
		local p = e.player
		local at = inTeam(e.key)
		local natural = Data.roleOf(p)
		local fits = natural == role
		local group = rank(e)
		local close = group == 1
		local g = GROUPS[group]
		if lastGroup ~= g[3] then
			lastGroup = g[3]
			order += 1
			local head = Instance.new("TextLabel")
			head.Name = g[3]
			head.BackgroundTransparency = 1
			head.Size = UDim2.fromOffset(rowW, PHONE and 22 or 26)
			head.Text = g[1]
			head.TextColor3 = g[2]
			head.Font = Enum.Font.GothamBlack
			head.TextSize = PHONE and 13 or 15
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.TextWrapped = false
			head.LayoutOrder = order
			head.Parent = list
		end
		order += 1
		local r = Instance.new("TextButton")
		local rh = PHONE and 46 or 34
		r.Name = fits and "PickRight" or close and "PickNear" or "PickWrong"
		r.Size = UDim2.fromOffset(rowW, rh)
		r.BackgroundColor3 = order % 2 == 0 and THEME.rowA or THEME.rowB
		r.BorderSizePixel = 0
		r.Text = ""
		r.LayoutOrder = order
		r.Parent = list
		if not fits and not injuries[e.key] then
			box(r, 0, 0, 4, rh, close and AMBER or RED, close and "NearMark" or "WrongMark") -- amber edge nearby, red edge wrong
		end
		if not PHONE then
			text(r, starText(e.stars), 8, 0, 66, 34, 13, THEME.accent)
		end
		local nameT = text(r, e.me and ("★ " .. p.name .. " (YOU)") or p.name, PHONE and 8 or 78, PHONE and 2 or 0, PHONE and rowW - 16 or 172, PHONE and 22 or 34, 15, fits and THEME.text or THEME.dim, Enum.Font.GothamBold)
		nameT.TextWrapped = false
		nameT.TextTruncate = Enum.TextTruncate.AtEnd
		local cut = math.floor((1 - Data.roleFit(natural, role)) * 100 + 0.5)
		local here = math.floor(p.ovr * Data.roleFit(natural, role) + 0.5)
		local note = injuries[e.key] and string.format("%s (%d)", (manager.suspended or {})[e.key] and "SUSPENDED" or "INJURED", injuries[e.key])
			or fits and string.format("✓ %s  %d", natural, p.ovr)
			or string.format("%s  %d → %d  -%d%%", natural, p.ovr, here, cut)
		if not injuries[e.key] and fitOf(e.key) < 100 then
			note = note .. string.format("  FIT %d%%", fitOf(e.key))
		end
		local noteT = text(r, note .. (at and "  IN TEAM" or ""), PHONE and 8 or 254, PHONE and 22 or 0, PHONE and rowW - 16 or rowW - 260, PHONE and 22 or 34, PHONE and 13 or 14, injuries[e.key] and THEME.bad or close and AMBER or not fits and THEME.bad or THEME.good, Enum.Font.GothamBold)
		noteT.TextWrapped = false
		noteT.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.MinTextSize = PHONE and 13 or 14, 10
		cap.Parent = noteT
		r.MouseButton1Click:Connect(function()
			local slots = {}
			for j = 1, 11 do
				slots[j] = team.slots[j]
			end
			if at then
				slots[at] = slots[pickSlot] -- swap places
			end
			slots[pickSlot] = e.key
			local here = currentScreen
			setTeam(team.formation, slots)
			if currentScreen == here then show("TACTICS") end -- (not if he's gone somewhere else meanwhile)
		end)
	end
end

------------------------------------------------------------
-- PLAY MATCH: the fixture list
------------------------------------------------------------
-- Average of the club's best 11, so a big bench doesn't drag it down
local function clubRating(club)
	local ratings = {}
	for _, p in ipairs(club.squad) do
		table.insert(ratings, p.ovr)
	end
	table.sort(ratings, function(a, b)
		return a > b
	end)
	local n = math.min(11, #ratings)
	local total = 0
	for i = 1, n do
		total += ratings[i]
	end
	return total / math.max(n, 1)
end

local fixtureMessage = ""

-- TOUR GROUNDS: have a look round every club's stadium. Only the one you're
-- looking at is built, and only on your own screen.
local tourStop = 1
screens.TOUR = function(stop)
	tourStop = stop or tourStop
	local index = tourStop
	local preview = ReplicatedStorage:WaitForChild("GroundPreview")
	local builder = require(preview)
	local club = Data.CLUBS[index]
	title(content, string.upper(builder.VENUES[club.name][1]))
	local top, barH, gap = PHONE and 38 or 78, PHONE and 46 or 50, PHONE and 6 or 12
	local edge = PHONE and 8 or 24
	local barY = CH - barH - (PHONE and 6 or 14)

	local view = Instance.new("ViewportFrame")
	view.Name = "Stadium"
	view.Size = UDim2.fromOffset(CW - edge * 2, barY - top - gap)
	view.Position = UDim2.fromOffset(edge, top)
	view.BackgroundColor3 = Color3.fromRGB(152, 213, 250)
	view.BorderSizePixel = 0
	view.Ambient = Color3.fromRGB(171, 176, 186)
	view.LightColor = Color3.fromRGB(255, 244, 218)
	view.LightDirection = Vector3.new(-0.4, -1, -0.6)
	view.Parent = content
	THEME.cardEdge(view)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 41
	camera.Parent = view
	view.CurrentCamera = camera

	local ground = builder.visit(view, club, preview:GetAttribute("Rating" .. index) or clubRating(club))
	local fans = string.format("FANS  %d / %d", ground:GetAttribute("Attendance"), ground:GetAttribute("Capacity"))
	-- BACK top right (the back rule); on a phone the club and fans sit left of it and shrink to fit
	screens.backButton(content, "Fixtures", function() show("PLAY") end)
	if PHONE then
		local who = text(content, club.name .. "     " .. fans, CW - 112 - 300, 4, 300, 30, 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		who.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.MinTextSize = 15, 11
		cap.Parent = who
	else
		clubBadge(content, club, 24, 50, 24)
		text(content, club.name, 58, 48, 500, 28, 18, THEME.text, Enum.Font.GothamBold)
		text(content, fans, CW - 324, 48, 300, 28, 18, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end

	local angle = 0.44
	local function look()
		camera.CFrame = CFrame.lookAt(Vector3.new(200 * math.sin(angle), 159, 200 * math.cos(angle)), Vector3.new(0, -8, 0))
	end
	look()
	local function turn(by)
		return function()
			angle += by
			look()
		end
	end
	local function go(to)
		return function()
			show("TOUR", (to - 1) % #Data.CLUBS + 1)
		end
	end
	local buttons = {
		{ "Previous", PHONE and "PREV" or "PREVIOUS", go(index - 1) },
		{ "Next", "NEXT", go(index + 1) },
		{ "TurnLeft", PHONE and "TURN <" or "< TURN LEFT", turn(-0.52) },
		{ "TurnRight", PHONE and "TURN >" or "TURN RIGHT >", turn(0.52) },
	}
	local countW = PHONE and 60 or 90
	local bw = math.floor((CW - edge * 2 - countW - gap * #buttons) / #buttons)
	local x = edge
	for _, b in ipairs(buttons) do
		local made = btn(content, b[2], x, barY, bw, barH, b[1] == "Next" and THEME.accent or THEME.panel2, 16, b[1] == "Next" and THEME.header or THEME.text)
		made.Name = b[1]
		made.Activated:Connect(b[3])
		x += bw + gap
		if b[1] == "Next" then
			text(content, index .. " / " .. #Data.CLUBS, x, barY, countW, barH, PHONE and 15 or 18, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			x += countW + gap
		end
	end
end

screens.PLAY = function()
	title(content, "PICK AN OPPONENT")
	-- TOUR and CUPS live on the PLAY hub now (Mark, 20 Dec: "the game tab is a bit confusing"), so this screen
	-- is just the friendly list
	local hint = "Just for fun: tap a club to play them."
	local msg = text(content, fixtureMessage ~= "" and fixtureMessage or hint, PHONE and 246 or 350, PHONE and 3 or 12, CW - (PHONE and 254 or 366), PHONE and 32 or 40, PHONE and 14 or 20,
		fixtureMessage ~= "" and THEME.draw or THEME.text, Enum.Font.GothamBold)
	fixtureMessage = ""
	-- FAIR PAY (the server's figures in manager.fairPay): what a 1-0 win pays v each club, GOOD MATCH near your level
	local fairPay = type(manager.fairPay) == "table" and type(manager.fairPay.clubs) == "table" and manager.fairPay.clubs or {}
	local function payLabel(row, club, x, y, w, h, size)
		local f = fairPay[club.name]
		if type(f) ~= "table" or not tonumber(f.gate) then
			return nil
		end
		-- friendlies pay the gate only (Mark, 21 Dec), bigger the bigger the two clubs: no XP
		local t = text(row, string.format("+%d COINS", f.gate), x, y, w, h, size, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		t.Name = f.good and "FairPayGood" or "FairPay"
		t.TextWrapped = false
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = size
		cap.Parent = t
		return t
	end
	local clubs = {}
	for _, c in ipairs(Data.CLUBS) do
		table.insert(clubs, { club = c, rating = clubRating(c) })
	end
	table.sort(clubs, function(a, b)
		return a.rating < b.rating
	end)
	-- EASY / EVEN / HARD (Mark, 26 Dec: the old style screens confuse the boys): how good they are next to your team
	local mineRating = type(manager.fairPay) == "table" and tonumber(manager.fairPay.rating) or 75
	local LEVELS = {
		{ key = "EASY", colour = Color3.fromRGB(40, 150, 84), clubs = {} },
		{ key = "EVEN", colour = Color3.fromRGB(232, 140, 24), clubs = {} },
		{ key = "HARD", colour = Color3.fromRGB(206, 44, 60), clubs = {} },
	}
	for _, c in ipairs(clubs) do
		local gapTo = c.rating - mineRating
		table.insert(LEVELS[gapTo < -4 and 1 or gapTo > 4 and 3 or 2].clubs, c)
	end
	local level
	for _, want in ipairs({ screens.friendlyLevel or "EVEN", "EVEN", "HARD", "EASY" }) do
		for _, l in ipairs(LEVELS) do if not level and l.key == want and #l.clubs > 0 then level = l end end
	end
	local pad, gap = PHONE and 10 or 24, PHONE and 10 or 20
	local tabY, tabH = PHONE and 46 or 74, PHONE and 36 or 54
	local tabW = math.floor((CW - pad * 2 - gap * 2) / 3)
	for n, l in ipairs(LEVELS) do
		local on = l == level
		local b = Instance.new("TextButton")
		b.Name = "Level" .. l.key
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = on and l.colour or l.colour:Lerp(Color3.fromRGB(10, 16, 36), 0.62)
		b.Text = l.key
		b.Font = Enum.Font.GothamBlack
		b.TextSize = PHONE and 20 or 30
		b.TextColor3 = Color3.new(1, 1, 1)
		b.TextTransparency = #l.clubs == 0 and 0.6 or 0
		b.Position = UDim2.fromOffset(pad + (n - 1) * (tabW + gap), tabY)
		b.Size = UDim2.fromOffset(tabW, tabH)
		b.Parent = content
		corner(b, PHONE and 10 or 16)
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Color = Color3.new(1, 1, 1)
		edge.Thickness = on and (PHONE and 3 or 5) or 1
		edge.Transparency = on and 0 or 0.6
		edge.Parent = b
		b.Activated:Connect(function()
			if locked or on or #l.clubs == 0 then return end
			screens.friendlyLevel = l.key
			show("PLAY")
			screens.deal(screens.friendlyHand)
		end)
	end
	-- a hand of five clubs at that level, fanned out like the home screen; the arrows deal the next five
	local HAND = 5
	local list = level and level.clubs or {}
	local pages = math.max(1, math.ceil(#list / HAND))
	screens.friendlyPage = screens.friendlyPage or {}
	local page = math.clamp(level and screens.friendlyPage[level.key] or 1, 1, pages)
	local first = math.max(0, math.min((page - 1) * HAND, #list - HAND)) -- the last hand is a full one too
	local arrowW = PHONE and 44 or 72
	local handTop = tabY + tabH + (PHONE and 12 or 24)
	local handH = CH - handTop - (PHONE and 26 or 44)
	local n = math.min(HAND, #list)
	local apart = PHONE and 8 or 16
	local cardW = math.floor((CW - (arrowW + (PHONE and 16 or 36)) * 2 - (HAND - 1) * apart) / HAND)
	local cardH = math.floor(math.min(handH - (PHONE and 12 or 26), cardW * 1.7))
	cardW = math.floor(math.min(cardW, cardH * 0.8))
	local midY = handTop + math.floor(handH / 2)
	local dealt = {}
	local starting = false
	if pages > 1 then
		for _, a in ipairs({ { "<", -1, "FriendlyLess" }, { ">", 1, "FriendlyMore" } }) do
			local b = btn(content, a[1], a[2] < 0 and (PHONE and 6 or 16) or CW - arrowW - (PHONE and 6 or 16), midY - math.floor(arrowW * 0.6), arrowW, math.floor(arrowW * 1.2), THEME.accent, PHONE and 26 or 42, THEME.header)
			b.Name = a[3]
			b.Activated:Connect(function()
				if locked or starting then return end
				screens.friendlyPage[level.key] = (page - 1 + a[2]) % pages + 1
				show("PLAY")
				screens.deal(screens.friendlyHand)
			end)
		end
		text(content, string.format("%d of %d", page, pages), 0, CH - (PHONE and 20 or 32), CW, PHONE and 16 or 24, PHONE and 13 or 18, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Name = "FriendlyPage"
	end
	for i = 1, n do
		local c = list[first + i]
		local at = i - (n + 1) / 2
		local r, home = screens.handCard("Fixture", math.floor(CW / 2 + at * (cardW + apart)), midY + math.floor(at * at * (PHONE and 2 or 4)) - (PHONE and 4 or 8), cardW, cardH, at * (PHONE and 2 or 3), THEME.clubColour(c.club))
		table.insert(dealt, { r, home })
		local plateH = math.floor(cardH * 0.34)
		local picH = cardH - plateH
		local plate = box(r, 0, picH, cardW, plateH, THEME.header, "Plate")
		corner(plate, PHONE and 10 or 16)
		box(plate, 0, 0, cardW, math.floor(plateH / 2), THEME.header, "Square")
		local bs = math.floor(math.min(cardW * 0.8, picH * 0.82))
		local glow = box(r, math.floor((cardW - bs) / 2) - 4, math.floor((picH - bs) / 2) - 4, bs + 8, bs + 8, Color3.new(1, 1, 1), "BadgeGlow")
		glow.BackgroundTransparency = 0.82
		corner(glow, math.floor(bs / 2) + 4)
		clubBadge(r, c.club, math.floor((cardW - bs) / 2), math.floor((picH - bs) / 2), bs)
		local name = text(plate, c.club.name, 5, math.floor(plateH * 0.06), cardW - 10, math.floor(plateH * 0.58), PHONE and 16 or 26, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		name.TextScaled = true -- a long name goes over two lines
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = PHONE and 16 or 26
		cap.Parent = name
		payLabel(plate, c.club, 5, math.floor(plateH * 0.67), cardW - 10, math.floor(plateH * 0.27), PHONE and 13 or 20)
		r.MouseButton1Click:Connect(function()
			if starting or locked then
				return
			end
			starting, locked = true, true -- (locked: he stays here till the match is ready)
			local ok, result = pcall(function()
				return PlayMatchRemote:InvokeServer(c.club.name)
			end)
			starting, locked = false, false
			if not ok or not result then
				msg.Text = "Couldn't start the match. Try again."
			elseif result.tooSoon then
				msg.Text = string.format("Your lads need a breather! Next match in %d seconds.", result.tooSoon)
				msg.TextColor3 = THEME.draw
			else
				show("MATCH", result)
			end
		end)
	end
	screens.friendlyHand = dealt
	screens.deal(dealt, "PLAY")
end

------------------------------------------------------------
-- CUPS: the server cup (players on this server) and a way to the Champions League.
-- Competition panels stack in a scrolling view on phones.
------------------------------------------------------------
local compRemote -- the server's "Competition" RemoteFunction (found at the bottom)
local latestCup -- the last server cup the server told us about
local function compAsk(what)
	if not compRemote then
		return nil
	end
	local ok, r = pcall(function()
		return compRemote:InvokeServer(what)
	end)
	return ok and r or nil
end

-- A knockout drawn as columns: one per round, each tie two names and the score
local function drawBracket(parent, x, y, w, h, rounds, trophy)
	local cols = #rounds
	if cols == 0 then return end
	-- Mirror the bracket artwork with live labels and connections for each draw size.
	local gap = 18
	local colW = math.floor((w - gap * (cols - 1)) / cols)
	local function center(k, count)
		return y + 28 + math.floor((h - 28) * (k - 0.5) / count)
	end
	for c, round in ipairs(rounds) do
		local cx = x + (c - 1) * (colW + gap)
		local m = #round.ties
		local ink = c == cols and THEME.accent or (m == 4 and Color3.fromRGB(62,235,211) or Color3.fromRGB(132,194,255))
		local bar = box(parent, cx, y, colW, 24, THEME.panel2, "RoundHeader")
		corner(bar, 6)
		local label = text(bar, round.name, 2, 0, colW - 4, 24, 14, ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		label.TextWrapped = false
		label.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 14
		limit.Parent = label
		if c < cols and m == 2 * #rounds[c+1].ties then
			local x0, half = cx + colW, gap / 2
			for i = 1, m / 2 do
				local first, last = center(2*i-1,m), center(2*i,m)
				box(parent,x0,first-1,half,2,ink,"Feeder")
				box(parent,x0,last-1,half,2,ink,"Feeder")
				box(parent,x0+half-1,first-1,2,last-first+2,ink,"Join")
				box(parent,x0+half,center(i,m/2)-1,half,2,ink,"Advance")
			end
		end
		for k, tie in ipairs(round.ties) do
			local cy = center(k,m) - 33
			local b = box(parent, cx, cy, colW, 66, tie.you and THEME.panel2 or THEME.rowA, "Tie")
			corner(b, 8)
			do
				local ring = Instance.new("UIStroke")
				ring.Color = tie.you and THEME.accent or ink:Lerp(THEME.panel, 0.45)
				ring.Thickness = tie.you and 2 or 1.5
				ring.Parent = b
			end
			for i, side in ipairs({ "a", "b" }) do
				local colour = tie.win == nil and THEME.text or tie.win == side and THEME.good or THEME.dim
				local ty = 2 + (i - 1) * 21
				local shift = colW >= 130 and THEME.badgeByName(b, tie[side], 7, ty + 2, 18, tie[side .. "Style"]) and 22 or 0
				local t = text(b, (tie.win == side and "✓ " or "") .. tie[side], 8 + shift, ty, colW - 16 - shift, 21, 14, colour, Enum.Font.GothamBold)
				t.TextWrapped = false
				t.TextTruncate = Enum.TextTruncate.AtEnd
			end
			text(b, tie.score ~= "" and tie.score or "to play", 8, 44, colW - 16, 20, 12, tie.score ~= "" and THEME.accent or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			if c == cols and m == 1 and tie.win and tie[tie.win] then
				-- the final is won: GPT's CUP WINNERS card under it (the trophy in the well, the winner's name)
				-- (or over it, whichever has the room; never bigger than the room, so the final's own box stays in view)
				local under, over = y + h - (cy + 74), cy - 8 - (y + 28)
				local cwH = math.floor(math.min(colW / 2, math.max(under, over)))
				local cwW = cwH * 2
				local top = under >= cwH and cy + 74 or cy - 8 - cwH
				local card = Instance.new("ImageLabel")
				card.Name = "CupWinners"
				card.BackgroundTransparency = 1
				local clCard = trophy == HEADER_ART._comp.cl and trophy ~= nil and Data.art("cl-winners") or "" -- (its trophy is in the picture)
				card.Image = clCard ~= "" and clCard or HEADER_ART._comp.winner
				card.Position = UDim2.fromOffset(cx + math.floor((colW - cwW) / 2), top)
				card.Size = UDim2.fromOffset(cwW, cwH)
				card.Parent = parent
				local s = cwW / 1024
				local cup = Instance.new("ImageLabel")
				cup.Name = "Trophy"
				cup.BackgroundTransparency = 1
				cup.Image = trophy or HEADER_ART._comp.cup
				cup.Position = UDim2.fromOffset(math.floor(443 * s), math.floor(172 * s))
				cup.Size = UDim2.fromOffset(math.floor(138 * s), math.floor(138 * s))
				cup.Visible = clCard == ""
				cup.Parent = card
				local nm = text(card, tie[tie.win], math.floor((clCard ~= "" and 164 or 234) * s), math.floor((clCard ~= "" and 345 or 368) * s), math.floor((clCard ~= "" and 696 or 556) * s), math.floor((clCard ~= "" and 75 or 59) * s), math.max(11, math.floor(34 * s)), Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				nm.Name = "WinnerName"
				nm.TextWrapped = false
				nm.TextTruncate = Enum.TextTruncate.AtEnd
			end
		end
	end
end

screens.CUPS = function(message)
	title(content, "CUPS")
	screens.backButton(content, "CupsBack", function() show("PLAY") end)
	local clB = btn(content, "CHAMPIONS LEAGUE", PHONE and CW-222 or CW-284, 5, PHONE and 214 or 260, PHONE and 44 or 40, THEME.panel2, 16)
	clB.Name = "ChampionsLeague"
	clB.Activated:Connect(function()
		if not locked then
			show("CL")
		end
	end)
	local v = latestCup
	if not v or message == nil then
		local r = compAsk("cup")
		if r and r.cup then
			v = r.cup
			latestCup = v
		end
	end
	if currentScreen ~= "CUPS" or not clB.Parent then
		return -- moved on (or drawn again) while we were asking
	end
	local body = PHONE and screens.pane(content,"ServerCupScroll",0,54,CW,CH-54,0,1068) or content
	local CW,CH = PHONE and CW+488 or CW, PHONE and 600 or CH
	local left = box(body, PHONE and math.floor((CW-488-440)/2) or 24, PHONE and 0 or 56, 440, CH - 76, THEME.panel, "ServerCup")
	corner(left, 8)
	do -- a bar in PLAY's colour, like the screen titles
		local bar = box(left, 10, 8, 420, 32, THEME.partColour and THEME.partColour("CUPS") or THEME.header, "ServerCupBar")
		corner(bar, 10)
		local t = text(bar, "SERVER CUP", 14, 0, 300, 34, 20, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
		t.TextWrapped = false
	end
	if not v then
		text(left, "Cups aren't available just now.", 16, 44, 408, 40, 16, THEME.dim, Enum.Font.GothamBold)
		return
	end
	local status = text(left, v.status or "Nobody has started a cup yet. Start one and everyone on the server can join!", 16, 40, 408, 48, 16, THEME.text, Enum.Font.GothamBold)
	text(left, message or "", 16, 88, 408, 40, 15, THEME.draw, Enum.Font.GothamBold) -- what just happened
	-- the seconds in the status count down here between the server's updates
	if v.secs and v.status then
		local base, started = v.status, os.clock()
		task.spawn(function()
			while status.Parent and currentScreen == "CUPS" do
				local secsLeft = math.max(0, math.ceil(v.secs - (os.clock() - started)))
				status.Text = (base:gsub("%d+ s", secsLeft .. " s", 1))
				task.wait(0.5)
			end
		end)
	end
	local function act(what)
		return function()
			if locked then
				return
			end
			local r = compAsk(what)
			if r and r.cup then
				latestCup = r.cup
			end
			if currentScreen ~= "CUPS" then return end -- (he's gone somewhere else while the server answered)
			show("CUPS", r and r.message or "Couldn't reach the server. Try again.")
		end
	end
	local bx = 16
	local function button(label, go, colour)
		local b = btn(left, label, bx, 132, 196, 44, colour or THEME.panel2, 15, colour == THEME.accent and THEME.header or THEME.text)
		b.Activated:Connect(go)
		bx += 212
		return b
	end
	if v.canStart and v.phase ~= "signup" then
		button("START A SERVER CUP", act("start"), THEME.accent).Name = "StartCup"
	end
	if v.phase == "signup" and not v.joined then
		button("JOIN", act("join"), THEME.accent).Name = "JoinCup"
	end
	if v.isStarter then
		local b = button((v.humans or 0) >= (v.minHumans or 2) and "START NOW" or "WAITING FOR 2+", act("go"))
		b.Name = "StartNow"
	end
	if v.tieWaiting then -- (the card's gone, or he pressed nothing yet)
		button("PLAY YOUR TIE", act("tieYes"), THEME.accent).Name = "PlayTie"
	end
	if v.canWatch and bx < 400 then
		button("WATCH FINAL", function()
			if locked then
				return
			end
			locked = true -- (pressed twice, it played two matches at once)
			local r = compAsk("watch")
			locked = false
			if r and r.match then
				show("MATCH", r.match)
			else
				show("CUPS", "There's no final to watch yet.")
			end
		end).Name = "WatchFinal"
	end
	text(left, string.format("PLAYERS IN (%d)", v.humans or 0), 16, 188, 408, 24, 15, THEME.accent, Enum.Font.GothamBlack)
	if #(v.entrants or {}) == 0 then
		text(left, "Nobody yet.", 16, 214, 408, 26, 15, THEME.dim, Enum.Font.GothamBold)
	end
	for i, e in ipairs(v.entrants or {}) do -- a tag each, two across (up to 8)
		if i > 8 then break end
		local tag = box(left, 16 + (i - 1) % 2 * 208, 216 + math.floor((i - 1) / 2) * 40, 200, 34, e.you and THEME.accent or THEME.panel2, "Entrant")
		corner(tag, 10)
		local t = text(tag, (e.you and "★ " or "") .. e.name, 10, 0, 180, 34, 15, e.you and THEME.header or THEME.text, Enum.Font.GothamBlack)
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local rules = text(left, v.rules or "", 16, CH - 76 - 140, 408, 130, 13, THEME.dim, Enum.Font.Gotham)
	rules.TextYAlignment = Enum.TextYAlignment.Bottom

	local right = box(body, PHONE and 4 or 480, PHONE and 534 or 56, CW - 504, CH - 76, THEME.panel, "Bracket")
	corner(right, 8)
	if v.bracket then
		drawBracket(right, 12, 10, CW - 528, CH - 96, v.bracket)
	else
		local rw = CW - 504
		local aw = math.min(rw - 48, 2 * (CH - 76 - 150))
		local arch = Instance.new("ImageLabel")
		arch.Name = "FinalAtLeagueArch"
		arch.BackgroundTransparency = 1
		arch.Image = HEADER_ART._comp.arch
		arch.Position = UDim2.fromOffset(math.floor((rw - aw) / 2), 16)
		arch.Size = UDim2.fromOffset(aw, math.floor(aw / 2))
		arch.Parent = right
		text(right, "The draw is made when sign-ups close: 2 to 8 players, filled to 4 or 8 with wee league clubs. The final is played at League Arch and everyone can watch.",
			24, 24 + math.floor(aw / 2), CW - 552, 100, 16, THEME.dim, Enum.Font.GothamBold)
	end
end

------------------------------------------------------------
-- CHAMPIONS LEAGUE: this week's points table (top 8 go in next week) and this
-- week's knockout. Computer board only (shrunk on a phone).
------------------------------------------------------------
screens.CL = function(message)
	title(content, "CHAMPIONS LEAGUE")
	screens.backButton(content, "CLBack", function() show("CUPS") end)
	local wait = text(content, "Loading the Champions League...", 24, 60, 600, 30, 16, THEME.dim, Enum.Font.GothamBold)
	local r = compAsk("cl")
	if currentScreen ~= "CL" or not wait.Parent then
		return
	end
	wait:Destroy()
	local v = r and r.cl
	if not v or v.off then
		box(content, 12, 54, CW - 24, 190, THEME.panel, "CLSheet")
		text(content, v and v.off or "The Champions League isn't available just now.", 24, 60, CW - 48, 60, 18, THEME.draw, Enum.Font.GothamBold)
		if v and v.rules then
			text(content, v.rules, 24, 130, CW - 48, 100, 15, THEME.dim, Enum.Font.Gotham)
		end
		return
	end
	-- left: this week's table
	local body = PHONE and screens.pane(content,"WeekTableScroll",0,54,CW,CH-54,0,1068) or content
	local CW,CH = PHONE and CW+488 or CW, PHONE and 600 or CH
	local left = box(body, PHONE and math.floor((CW-488-440)/2) or 24, PHONE and 0 or 56, 440, CH - 76, THEME.panel, "WeekTable")
	corner(left, 8)
	text(left, "THIS WEEK'S TABLE", 16, 6, 408, 28, 20, THEME.accent, Enum.Font.GothamBlack)
	text(left, "The top 8 play in next week's Champions League.", 16, 32, 408, 20, 13, THEME.dim, Enum.Font.GothamBold)
	local rows = v.table or {}
	for i, row in ipairs(rows) do
		local y = 56 + (i - 1) * 32
		local r2 = box(left, 12, y, 416, 30, row.you and THEME.header or i % 2 == 1 and THEME.rowA or THEME.rowB)
		corner(r2, 9)
		local c = row.you and THEME.accent or THEME.text
		if row.you then
			local e = Instance.new("UIStroke")
			e.Color, e.Thickness = THEME.accent, 2
			e.Parent = r2
		end
		local place = box(r2, 3, 3, 26, 24, row.rank == 1 and THEME.accent or row.rank <= 8 and THEME.good or THEME.tab, "PlaceChip")
		corner(place, 7)
		text(place, tostring(row.rank), 0, 0, 26, 24, 14, row.rank <= 8 and THEME.header or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		-- your own row always shows your badge and name as they are now (the table's copy can be a few minutes old)
		local rowStyle = row.you and manager.style or row.style
		if type(rowStyle) == "table" then
			pcall(function() Badge.mount(r2, Data.style(rowStyle), 34, 3, 24) end)
		end
		local n = text(r2, row.you and manager.clubName or row.name, 64, 0, 280, 30, 15, c, Enum.Font.GothamBold)
		n.TextWrapped = false
		n.TextTruncate = Enum.TextTruncate.AtEnd
		text(r2, row.points .. (row.points == 1 and " pt" or " pts"), 340, 0, 68, 30, 15, c, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end
	if #rows == 0 then
		text(left, v.table and "No points yet this week. Play a match!" or "Couldn't read the table just now.", 16, 60, 408, 30, 15, THEME.dim, Enum.Font.GothamBold)
	end
	box(left, 12, 56 + 8 * 32 + 2, 416, 2, THEME.accent) -- the top 8 line
	local mine = string.format("YOU: %d point%s%s", v.points or 0, v.points == 1 and "" or "s",
		v.rank and string.format(", %s of %d", v.rank == 1 and "top" or ("#" .. v.rank), v.ranked or v.rank) or "")
	text(left, mine, 16, 56 + 8 * 32 + 10, 408, 26, 17, THEME.accent, Enum.Font.GothamBlack)
	text(left, string.format("Matches counted today: %d of %d", v.today or 0, v.cap or 10), 16, 56 + 8 * 32 + 36, 408, 22, 14, THEME.text, Enum.Font.GothamBold)
	local rules = text(left, v.rules or "", 16, CH - 76 - 112, 408, 104, 12, THEME.dim, Enum.Font.Gotham)
	rules.TextYAlignment = Enum.TextYAlignment.Bottom

	-- right: this week's knockout, and your tie
	local right = box(body, PHONE and 4 or 480, PHONE and 534 or 56, CW - 504, CH - 76, THEME.panel, "Knockout")
	corner(right, 8)
	local rw = CW - 504
	local trophy = Instance.new("ImageLabel")
	trophy.Name = "ChampionsLeagueTrophy"
	trophy.BackgroundTransparency = 1
	trophy.Image = HEADER_ART._comp.cl
	trophy.ScaleType = Enum.ScaleType.Fit
	trophy.Position = UDim2.fromOffset(8, 4)
	trophy.Size = UDim2.fromOffset(50, 50)
	trophy.Parent = right
	text(right, "THIS WEEK'S CHAMPIONS LEAGUE", 64, 6, rw - 80, 28, 20, THEME.accent, Enum.Font.GothamBlack)
	if message then
		text(right, message, 64, 34, rw - 80, 22, 14, THEME.draw, Enum.Font.GothamBold)
	end
	if not v.size or v.size == 0 then
		text(right, v.size == 0 and "Not enough teams had points last week (it needs 4). Get playing: this week's top 8 go in next week!"
			or "Couldn't read this week's draw just now.", 16, 70, rw - 32, 80, 16, THEME.dim, Enum.Font.GothamBold)
		return
	end
	local top = 60
	if v.myTie then
		local round = string.lower(v.myTie.round):gsub("s$", "") -- (SEMI FINALS: his own one)
		local line = v.myTie.open and string.format("Your %s: v %s", round, v.myTie.opponent or "?")
			or string.format("Your %s: waiting to see who you play.", round)
		text(right, line, 16, top, rw - 220, 40, 16, THEME.text, Enum.Font.GothamBold)
		if v.myTie.open and v.myTie.playing then
			text(right, "They're playing it right now!", rw - 236, top, 220, 40, 15, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		elseif v.myTie.open then
			local play = btn(right, "PLAY TIE", rw - 196, top, 180, 40, THEME.accent, 17, THEME.header)
			play.Name = "PlayTie"
			play.Activated:Connect(function()
				if locked then
					return
				end
				locked = true
				play.Text = "GETTING READY..."
				local res = compAsk("clPlay")
				locked = false
				if not (res and res.started) then -- (started: the match comes by itself)
					show("CL", res and res.message or "Couldn't reach the server. Try again.")
				end
			end)
		end
		top += 48
	elseif v.finish then
		local said = { W = "You won it! Champions!", F = "You reached the final.", SF = "You reached the semi finals.", QF = "You reached the quarter finals." }
		text(right, said[v.finish] or "", 16, top, rw - 32, 30, 16, THEME.good, Enum.Font.GothamBold)
		top += 36
	end
	drawBracket(right, 12, top, rw - 24, CH - 76 - top - 12, v.bracket or {}, HEADER_ART._comp.cl)
end

------------------------------------------------------------
-- MATCH: scoreboard, clock, stats and live commentary
------------------------------------------------------------
-- How long things stay on screen: MATCH_PACE, at the top of this script

-- MATCH SOUNDS (branch match-sounds): ModuleScript MatchSounds in ReplicatedStorage (original sounds from
-- tools/make_match_sounds.py; ids "" until uploaded = silent). Looked up the first time a match starts
-- (false = not looked yet, nil = missing). One table, so no new top-level locals (Luau's 200 limit).
-- (The old Pro Sound Effects AudioPlayers that were here are gone: matches were silent with them.)
local MatchSnd = { mod = false }
function MatchSnd.player(parent)
	if MatchSnd.mod == false then
		local ok, m = pcall(function()
			return require(ReplicatedStorage:FindFirstChild("MatchSounds") or ReplicatedStorage:WaitForChild("MatchSounds", 3))
		end)
		MatchSnd.mod = ok and type(m) == "table" and m.new and m or nil
	end
	if MatchSnd.mod then
		local ok, p = pcall(MatchSnd.mod.new, parent, { tween = TweenService, delay = task.delay })
		if ok and p then
			return p
		end
	end
	-- no module: a stand-in that does nothing
	local quiet = { played = {}, cued = {} }
	function quiet.cue() return {} end
	function quiet.play() end
	function quiet.crowd() end
	function quiet.bed() end
	function quiet.stop() end
	return quiet
end

-- Find the sticker that goes with a name in the commentary
local STICKER_BY_NAME = {}
for _, list in ipairs({ ALL, Data.STARTERS }) do
	for _, e in ipairs(list) do
		STICKER_BY_NAME[e.player.name] = e
	end
end
local function findSticker(name, side)
	if side == "home" and meEntry and meEntry.player.name == name then
		return meEntry -- you scored (or made the save)!
	end
	if side == "home" and team then
		for _, key in ipairs(team.slots) do
			local e = Data.BY_KEY[key]
			if e and e.player.name == name then
				e = table.clone(e)
				e.teamKit = true -- he plays for you: your kit and badge
				return e
			end
		end
	end
	return STICKER_BY_NAME[name]
end

local function surnameOf(name)
	return string.match(name, "(%S+)$") or name
end

local function confetti(parent, w, h, colors, count)
	for _ = 1, count do
		local x = math.random(0, w)
		local c = box(parent, x, -20 - math.random(0, 160), math.random(7, 13), math.random(9, 18), colors[math.random(#colors)], "Confetti")
		c.Rotation = math.random(0, 360)
		c.ZIndex = 5
		TweenService:Create(c, TweenInfo.new(1.8 + math.random() * 1.6, Enum.EasingStyle.Linear), {
			Position = UDim2.fromOffset(x + math.random(-90, 90), h + 30),
			Rotation = c.Rotation + math.random(-540, 540),
		}):Play()
	end
end

-- The big moment: flashes, confetti, huge words and the player's sticker.
-- o is { title, color, lines = { { text, size, color } }, entry, flash, party }
local function bigMoment(parent, w, h, o)
	local calm = GuiService.ReducedMotionEnabled -- the player has asked their device for less movement
	local f = box(parent, 0, 0, w, h, Color3.fromRGB(6, 10, 22), "BigMoment")
	f.ZIndex = 20
	f.ClipsDescendants = true
	f.BackgroundTransparency = 1
	TweenService:Create(f, TweenInfo.new(0.2), { BackgroundTransparency = 0.12 }):Play()

	local textW, x0 = w - 40, 20
	if o.entry then
		local cardH = math.min(h - 24, 400)
		local cardW = math.floor(cardH * 0.692)
		textW = math.min(PHONE and 430 or 660, w - cardW - 70)
		x0 = math.floor((w - cardW - 30 - textW) / 2)
		local holder = box(f, x0 + cardW / 2, h / 2, cardW, cardH, nil, "Scorer")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.BackgroundTransparency = 1
		holder.Rotation = calm and 0 or -14
		makeCard(o.entry, false).Parent = holder
		local pop = Instance.new("UIScale")
		pop.Scale = calm and 1 or 0.2
		pop.Parent = holder
		TweenService:Create(pop, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(holder, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = -3 }):Play()
		x0 += cardW + 30
	end

	local titleH = PHONE and 84 or 150
	local total = titleH
	for _, l in ipairs(o.lines) do
		total += math.floor(l[2] * 1.5)
	end
	local y = math.floor((h - total) / 2)
	local big = label(f, o.title, UDim2.fromOffset(textW, titleH), UDim2.fromOffset(x0 + textW / 2, y + titleH / 2), o.color)
	big.Name = "BigWords"
	big.AnchorPoint = Vector2.new(0.5, 0.5)
	big.ZIndex = 6
	outline(big, Color3.new(0, 0, 0))
	big.UIStroke.Thickness = PHONE and 3 or 5
	local bounce = Instance.new("UIScale")
	bounce.Scale = calm and 1 or 0.1
	bounce.Parent = big
	TweenService:Create(bounce, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	if o.party and not calm then
		task.delay(0.55, function()
			TweenService:Create(bounce, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), { Scale = 1.1 }):Play()
		end)
	end
	y += titleH
	for _, l in ipairs(o.lines) do
		local lh = math.floor(l[2] * 1.5)
		local t = text(f, l[1], x0, y, textW, lh, l[2], l[3] or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		t.TextWrapped = false
		t.TextScaled = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.ZIndex = 6
		y += lh
	end

	if o.party and not calm then
		confetti(f, w, h, o.party, PHONE and 45 or 80)
	end
	-- Two soft flashes, half a second each. Keep it under three a second:
	-- faster flashing can make some people ill.
	local flash = box(f, 0, 0, w, h, o.flash or o.color, "Flash")
	flash.ZIndex = 10
	flash.BackgroundTransparency = 1
	TweenService:Create(flash, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, calm and 0 or 1, true),
		{ BackgroundTransparency = calm and 0.8 or (o.party and 0.2 or 0.5) }):Play()
	return f
end

local function farApart(a, b)
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) > 0.55
end

-- HALF-TIME COACH (Mark 21 Dec: "make sure there's a graphic involved with it so they learn
-- through seeing"). Draws the server's coach table (MatchEngine.coach): a pitch in three zones
-- (your DEFENCE v their attack, MIDFIELD, your ATTACK v their defence; green ✓ / amber = / red ✗),
-- the style triangle (ATTACK beats NEUTRAL beats DEFEND beats ATTACK) with THEM, YOU and BEST on
-- it, and 1-2 tips. Tapping a style on the triangle picks it (same as the HT style buttons).
-- Looks only. Returns the board; board:GetAttribute("TipsRight") = where the tips stop.
-- GPT ROUND 20 (assets/ui/half-time-coach, PR #76). PC: upload each PNG and put its number in here; "" = the drawn
-- stand-in stays (so nothing breaks before the upload). Every word stays live: the pictures have no words.
screens.COACH_ART = {
	marker = { good = 101266883893727, even = 111223864730847, bad = 133589312038634 }, -- marker-strong / -even / -weak
	zone = { DEF = 71289178125114, MID = 82000657193973, ATT = 78389276333015 },        -- zone-defence / -midfield / -attack
	style = { ATTACK = 79432192231764, NEUTRAL = 92898914345090, DEFEND = 75618073016759 }, -- style-attack / -neutral / -defend
	ring = { YOU = 135143554326875, THEM = 91485988794714, BEST = 97466191182811 },      -- ring-you / -them / -best
	beats = 102490135021033,                                                             -- beats.png (points right)
	chip = { tired = 107637497371421, position = 114187918290265, cover = 95374701827774, suspended = 72486923129256 },
	backdrop = { tactics = 137186811787119, approval = 75985704118461 },                -- uploaded 21 Dec (ids doc)
}
screens.coachPic = function(parent, id, x, y, w, h, z, name)
	if type(id) ~= "string" and type(id) ~= "number" then return nil end
	if tostring(id) == "" or tostring(id) == "0" then return nil end
	local i = Instance.new("ImageLabel")
	i.Name = name or "Art"
	i.BackgroundTransparency = 1
	i.Image = string.find(tostring(id), "rbxassetid", 1, true) and tostring(id) or ("rbxassetid://" .. tostring(id))
	i.ScaleType = Enum.ScaleType.Fit
	i.Position = UDim2.fromOffset(x, y)
	i.Size = UDim2.fromOffset(w, h)
	i.ZIndex = z or 1
	i.Active = false
	i.Parent = parent
	return i
end
-- your own player-manager standing on GPT's backdrop (Mark: "the real player-manager, not the cartoon coach").
-- The backdrop (512x768) is optional; without it he stands on his own. Returns the frame, or nil if he isn't known yet.
screens.managerStand = function(parent, x, y, w, h, z, which)
	if not meEntry then return nil end
	local holder = Instance.new("Frame")
	holder.Name = "PlayerManager"
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.fromOffset(x, y)
	holder.Size = UDim2.fromOffset(w, h)
	holder.ZIndex = z or 1
	holder.Parent = parent
	local A = screens.COACH_ART
	local bd = screens.coachPic(holder, A.backdrop[which or "approval"], 0, 0, w, h, (z or 1), "Backdrop")
	-- GPT: tactics backdrop = him at x 144 of 512 (board on the right); approval = centred. Feet at y 694 of 768.
	local k = math.min(w / 512, h / 768)
	local ox, oy = (w - 512 * k) / 2, (h - 768 * k) / 2
	local cx = which == "tactics" and bd and 144 or 256
	local vw, vh = math.floor(300 * k), math.floor(620 * k)
	local view = Instance.new("ViewportFrame")
	view.Name = "Manager"
	view.BackgroundTransparency = 1
	view.Position = UDim2.fromOffset(math.floor(ox + cx * k - vw / 2), math.floor(oy + 694 * k - vh))
	view.Size = UDim2.fromOffset(vw, vh)
	view.ZIndex = (z or 1) + 1
	view.Parent = holder
	pcall(buildAvatar, view, meEntry, { ball = false })
	return holder
end
screens.COACH_COLOURS = { good = Color3.fromRGB(70, 190, 100), even = Color3.fromRGB(235, 175, 55), bad = Color3.fromRGB(225, 75, 65) }
screens.coachArt = function(parent, id, x, y, w, h, name)
	local i = Instance.new("ImageLabel")
	i.Name = name or "Art"
	i.BackgroundTransparency = 1
	i.Image = "rbxassetid://" .. tostring(id)
	i.ScaleType = Enum.ScaleType.Fit
	i.Position = UDim2.fromOffset(x, y)
	i.Size = UDim2.fromOffset(w, h)
	i.ZIndex = parent.ZIndex + 1
	i.Parent = parent
	return i
end
screens.coachBoard = function(parent, coach, x, y, w, h, style, pick, rightGap)
	local C = screens.COACH_COLOURS
	local A, art = screens.COACH_ART, screens.coachArt
	local board = box(parent, x, y, w, h, THEME.panel, "CoachBoard")
	board.BackgroundTransparency = 1
	board.ZIndex = parent.ZIndex
	local big, small = PHONE and 15 or 17, PHONE and 12 or 14
	local tipsH = PHONE and 62 or 74
	local mh = h - tipsH - 6
	local pw = math.floor(w * 0.56)
	-- the pitch: your goal on the left, three zones
	text(board, "WHERE YOU'RE WINNING", 0, 0, pw, 20, small, THEME.accent, Enum.Font.GothamBlack)
	local ph = mh - 44
	local pitch = box(board, 0, 22, pw, ph, THEME.pitch, "CoachPitch")
	corner(pitch, 6)
	local function line(lx, ly, lw, lh)
		local l = box(pitch, lx, ly, lw, lh, THEME.pitchLine, "Line")
		l.BackgroundTransparency = 0.55
		return l
	end
	line(math.floor(pw / 2) - 1, 0, 2, ph)
	local bw = math.floor(pw / 3)
	local boxW, boxH = math.floor(bw * 0.3), math.floor(ph * 0.5)
	line(0, math.floor((ph - boxH) / 2), boxW, 2)
	line(0, math.floor((ph + boxH) / 2), boxW, 2)
	line(boxW, math.floor((ph - boxH) / 2), 2, boxH)
	line(pw - boxW, math.floor((ph - boxH) / 2), boxW, 2)
	line(pw - boxW, math.floor((ph + boxH) / 2), boxW, 2)
	line(pw - boxW - 2, math.floor((ph - boxH) / 2), 2, boxH)
	local WORD = { good = "STRONG", even = "EVEN", bad = "WEAK" }
	local SIGN = { good = "✓", even = "=", bad = "✗" }
	local NAME = { DEF = "YOUR DEFENCE", MID = "MIDFIELD", ATT = "YOUR ATTACK" }
	for i, z in ipairs(coach.zones or {}) do
		local c = C[z.verdict] or C.even
		local band = box(pitch, (i - 1) * bw, 0, i == 3 and pw - 2 * bw or bw, ph, c, "Zone" .. z.key)
		band.BackgroundTransparency = 0.5
		band:SetAttribute("Verdict", z.verdict)
		text(band, NAME[z.key] or z.label, 2, 4, band.Size.X.Offset - 4, 18, small, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		-- GPT's zone icon (gloves and wall / ball going round / boot and net) under the title
		local zi = math.floor(math.min(PHONE and 24 or 34, band.Size.X.Offset * 0.3, ph * 0.18))
		art(band, A.zone[z.key] or A.zone.MID, math.floor((band.Size.X.Offset - zi) / 2), 24, zi, zi, "ZoneIcon")
		-- GPT's shield: green tick STRONG / amber = EVEN / red cracked cross WEAK
		local d = math.floor(math.min(bw * 0.56, ph * 0.4))
		local dot = art(band, A.marker[z.verdict] or A.marker.even, math.floor((band.Size.X.Offset - d) / 2), math.floor((ph - d) / 2) + 6, d, d, "Sign")
		dot:SetAttribute("Mark", SIGN[z.verdict] or "=")
		local word = text(band, WORD[z.verdict] or "", 2, math.floor((ph + d) / 2) + 8, band.Size.X.Offset - 4, 20, big, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		word.Name = "Word"
		word.TextStrokeTransparency = 0.4
	end
	text(board, "◀ YOUR GOAL", 0, 22 + ph, math.floor(pw / 2), 20, small, THEME.dim, Enum.Font.GothamBold)
	text(board, "THEIR GOAL ▶", math.floor(pw / 2), 22 + ph, math.floor(pw / 2), 20, small, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	local stat = text(board, string.format("Ball %d%%   ·   Shots %d - %d", coach.possession or 50, coach.shots or 0, coach.theirShots or 0), 0, mh - 20, pw, 20, small, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	stat.Name = "CoachStats"
	-- the style triangle
	local tx, tw = pw + 12, w - pw - 12
	local head = coach.why == "losing" and "THEY'RE LOSING: THEY'LL ATTACK" or coach.why == "winning" and "THEY'RE 2 UP: THEY'LL DEFEND"
		or ("THEY PLAY " .. tostring(coach.them))
	local ht = text(board, head, tx, 0, tw, 20, small, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	ht.Name = "CoachHead"
	ht.TextScaled = true
	local sizeCap = Instance.new("UITextSizeConstraint")
	sizeCap.MaxTextSize = small
	sizeCap.Parent = ht
	local ty, th = 24, mh - 24
	local labH = PHONE and 26 or 32 -- the live words under each medallion
	local d = math.floor(math.min(tw * 0.3, (th - labH) * 0.42))
	local spots = {
		ATTACK = { tx + math.floor(tw / 2), ty + math.floor(d / 2) + 6 },
		NEUTRAL = { tx + tw - math.floor(d / 2) - 10, ty + th - math.floor(d / 2) - labH },
		DEFEND = { tx + math.floor(d / 2) + 10, ty + th - math.floor(d / 2) - labH },
	}
	-- arrows: each style points at the one it beats (GPT's gold arrow, turned along each edge)
	for from, to in pairs({ ATTACK = "NEUTRAL", NEUTRAL = "DEFEND", DEFEND = "ATTACK" }) do
		local a, b = spots[from], spots[to]
		local mx, my = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
		local aw = PHONE and 46 or 64
		local arrow = art(board, A.beats, math.floor(mx - aw / 2), math.floor(my - aw / 4), aw, math.floor(aw / 2), "Beats" .. from)
		arrow.Rotation = math.deg(math.atan2(b[2] - a[2], b[1] - a[1]))
		local nx, ny = -(b[2] - a[2]), b[1] - a[1] -- push "beats" off the line, outwards
		local len = math.max(1, math.sqrt(nx * nx + ny * ny))
		local cx, cy = tx + tw / 2, ty + th * 0.62
		local sx = ((mx - cx) * nx + (my - cy) * ny) >= 0 and 1 or -1
		local bw2 = text(board, "beats", math.floor(mx + sx * nx / len * (PHONE and 22 or 30) - 24), math.floor(my + sx * ny / len * (PHONE and 22 or 30) - 9), 48, 18, PHONE and 11 or 13, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		bw2.ZIndex = board.ZIndex + 9 -- over the rings
		bw2.TextStrokeTransparency = 0.4
	end
	for name, at in pairs(spots) do
		local tag = {}
		if name == style then table.insert(tag, "YOU") end
		if name == coach.them then table.insert(tag, "THEM") end
		if name == coach.best then table.insert(tag, "BEST ★") end
		local b = Instance.new("TextButton")
		b.Name = "Coach" .. name
		b.Position = UDim2.fromOffset(at[1] - math.floor(d / 2), at[2] - math.floor(d / 2))
		b.Size = UDim2.fromOffset(d, d)
		b.BackgroundTransparency = 1
		b.AutoButtonColor = false
		b.Text = ""
		b.ZIndex = board.ZIndex
		b.Parent = board
		-- GPT's medallion (sword / scales / shield), its rings for YOU (teal), THEM (red), BEST (gold, star):
		-- one inside the next when a style is two or three of them
		local small2 = ((name == style and 1 or 0) + (name == coach.them and 1 or 0) + (name == coach.best and 1 or 0)) > 1 and 0.86 or 1 -- two or three rings: all a bit smaller, clear of the words
		local md = math.floor(d * small2)
		local med = art(b, A.style[name] or A.style.NEUTRAL, math.floor((d - md) / 2), math.floor((d - md) / 2), md, md, "Medallion")
		med.ImageTransparency = #tag > 0 and 0 or 0.35
		local rings = {}
		if name == style then table.insert(rings, "YOU") end
		if name == coach.them then table.insert(rings, "THEM") end
		if name == coach.best then table.insert(rings, "BEST") end
		for k, r in ipairs(rings) do
			local rs = math.floor(md * (1.06 + 0.16 * k))
			local ring = art(b, A.ring[r], math.floor((d - rs) / 2), math.floor((d - rs) / 2), rs, rs, "Ring" .. r)
			ring.ZIndex = med.ZIndex + k
		end
		-- the label is 40 wider than the medallion: keep it inside the board at the edges (NEUTRAL sat 3 px out)
		local bx = at[1] - math.floor(d / 2)
		local lx = math.clamp(-20, -bx, w - bx - (d + 40))
		local words = text(b, name .. (#tag > 0 and ("\n" .. table.concat(tag, " · ")) or ""), lx, d + math.floor(d * 0.08) - 2, d + 40, labH, PHONE and 11 or 13,
			name == coach.best and THEME.accent or Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		words.Name = "Words"
		words.ZIndex = med.ZIndex + 4
		words.TextStrokeTransparency = 0.3
		words.TextWrapped = true
		b:SetAttribute("Tags", table.concat(tag, ","))
		b.MouseButton1Click:Connect(function()
			if pick then pick(name) end
		end)
	end
	-- tips along the bottom
	local tipW = w - (rightGap or 0)
	local rowH = math.floor((tipsH - 4) / 2)
	local ICON = { hurt = { "✚", THEME.bad }, style = { "★", THEME.accent }, zone = { "!", C.bad }, tired = { "!", THEME.draw }, position = { "!", THEME.bad } }
	for i, t in ipairs(coach.tips or {}) do
		local ico = ICON[t.kind] or ICON.zone
		local ry = mh + 6 + (i - 1) * (rowH + 4)
		local row = box(board, 0, ry, tipW, rowH, THEME.panel2, "Tip" .. i)
		corner(row, 6)
		local chip = box(row, 4, 4, rowH - 8, rowH - 8, ico[2], "Icon")
		corner(chip, rowH)
		text(chip, ico[1], 0, 0, rowH - 8, rowH - 8, PHONE and 14 or 16, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		local words = text(row, t.text or "", rowH + 2, 0, tipW - rowH - 8, rowH, PHONE and 13 or 15, THEME.text, Enum.Font.GothamBold)
		words.Name = "Words"
		words.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = PHONE and 13 or 15
		cap.MinTextSize = 10
		cap.Parent = words
	end
	board:SetAttribute("TipsTop", mh + 6)
	board:SetAttribute("TipsH", tipsH)
	return board
end

-- THE MATCH'S OWN PICTURES, fetched when the first match opens. They used to start loading only as they came up, so
-- the first quick choice, half-time wheel and BOOKED! of a visit were blank for a second or two (24 Dec, phone).
screens.CHOICE_ART = { SHOOT = 90268296980714, CROSS = 73832723922540, SHORT = 80723430506354, NEAR = 129171127720954,
	FAR = 72447166455689, RUN = 71456670392295, WIDE = 107510520573926, WAIT = 98703344582817, PLAYOUT = 76537631861954,
	HOOF = 85473770537529, ALLOUT = 118285098397936, CALM = 102566707522578, ATTACK = 75668639136149, TIGHT = 87925819517390 }
-- words = the headline, tint = the lower half of its letters, edge = the coloured side under them, burst = the glow behind the
-- card (one family of pictures, a colour each), colour / ink = the plate with the name on it
screens.POPUP_ART = (function()
	local navy, white = Color3.fromRGB(20, 24, 40), Color3.new(1, 1, 1)
	local function look(words, tone, more)
		local l = more or {}
		l.words = words
		for k, v in pairs(tone) do l[k] = v end
		return l
	end
	local gold = { tint = Color3.fromRGB(255, 226, 100), edge = Color3.fromRGB(255, 176, 0), colour = Color3.fromRGB(255, 214, 40), ink = navy, burst = "rbxassetid://86245872089053" }
	local red = { tint = Color3.fromRGB(255, 170, 170), edge = Color3.fromRGB(232, 28, 40), colour = Color3.fromRGB(205, 30, 34), ink = white, burst = "rbxassetid://106486199269621" }
	local blue = { tint = Color3.fromRGB(184, 226, 255), edge = Color3.fromRGB(30, 139, 255), colour = Color3.fromRGB(20, 92, 200), ink = white, burst = "rbxassetid://84234103942486" }
	local purple = { tint = Color3.fromRGB(226, 196, 255), edge = Color3.fromRGB(150, 70, 245), colour = Color3.fromRGB(118, 52, 214), ink = white, burst = "rbxassetid://94634080456109" }
	local mint = { tint = Color3.fromRGB(176, 255, 218), edge = Color3.fromRGB(16, 206, 128), colour = Color3.fromRGB(46, 224, 150), ink = navy,
		burst = Data.art("burst-mint") ~= "" and Data.art("burst-mint") or blue.burst }
	return {
		-- (the hands: league-art match/yellow.png and red.png, a clean matching pair; Mark 21 Dec: red-hand.png looked messy)
		yellow = look("BOOKED!", gold, { hand = "rbxassetid://140227431849068" }),
		red = look("SENT OFF!", red, { hand = "rbxassetid://106061610708270" }),
		injury = look("INJURED!", mint),
		sub = look("SUBSTITUTION", blue),
		penalty = look("PENALTY!", blue),
		freekick = look("FREE KICK!", blue), -- (Mark, 21 Dec play test: "There should be a notification")
		offside = look("OFFSIDE!", gold),
		halftime = look("HALF TIME", blue),
		fulltime = look("FULL TIME", gold),
		dive = look("NO FOUL!", gold),
		hattrick = look("HAT-TRICK!", gold),
		late = look("LATE WINNER!", purple),
		save = look("WHAT A SAVE!", blue),
		goal = look("GOAL!", gold),
		theirs = look("GOAL!", red),
		shootout = look("SHOOTOUT!", blue),
		sudden = look("SUDDEN DEATH!", purple),
		extra = look("EXTRA TIME!", gold),
		pens = look("PENALTIES!", blue),
	}
end)()
-- THE HEADLINE LETTERS (Mark, 27 Dec: the pop-ups weren't good looking, "it's the text": the pictures were plain slanted letters).
-- Live lettering, so it's sharp at any size and there's nothing to upload: white letters going to a tint, a navy edge and a
-- coloured side under them. (x, y) = its middle top. Returns the headline and a way to change it: set(look).
-- (turn wrapping off BEFORE TextScaled: the other way round switches the scaling off and the words come out tiny.)
screens.popHead = function(parent, look, x, y, w, h)
	h = math.min(h, 118) -- Roblox letters stop at 100
	local head = Instance.new("Frame")
	head.Name = "Headline"
	head.BackgroundTransparency = 1
	head.AnchorPoint = Vector2.new(0.5, 0)
	head.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
	head.Size = UDim2.fromOffset(math.floor(w), math.floor(h))
	head.Rotation = -2
	head.ZIndex = 34
	head.Parent = parent
	local thick, navy = math.max(2, h * 0.055), Color3.fromRGB(8, 20, 50)
	local set = {}
	for i, l in ipairs({
		{ name = "Base", down = h * 0.13, stroke = thick * 1.5, ink = navy, edge = navy },
		{ name = "Side", down = h * 0.09, stroke = thick * 0.75 },
		{ name = "Words", down = 0, stroke = thick, ink = Color3.new(1, 1, 1), edge = navy },
	}) do
		local t = Instance.new("TextLabel")
		t.Name = l.name
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(math.floor(thick * 2), math.floor(l.down + thick))
		t.Size = UDim2.new(1, -math.floor(thick * 4), 1, -math.floor(h * 0.13 + thick * 2.5))
		t.Font = Enum.Font.LuckiestGuy
		t.TextWrapped = false
		t.TextScaled = true
		t.TextColor3 = l.ink or navy
		t.ZIndex = 33 + i
		t.Parent = head
		local s = Instance.new("UIStroke")
		s.Color = l.edge or navy
		s.Thickness = l.stroke
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = t
		local g = nil
		if l.name == "Words" then
			g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Parent = t
		end
		table.insert(set, function(k)
			t.Text = (string.gsub(k.words, " ", "\u{00A0}")) -- (one line: scaled words would wrap at a space)
			if l.name == "Side" then t.TextColor3, s.Color = k.edge, k.edge end
			if g then g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(0.56, k.tint), ColorSequenceKeypoint.new(1, k.tint) }) end
		end)
	end
	local function change(k) for _, f in ipairs(set) do f(k) end end
	change(look)
	return head, change
end
-- the plate under every match headline: x = its middle, as wide as its words need up to w
screens.popPlate = function(parent, words, x, y, w, h, look)
	local plate = Instance.new("TextLabel")
	plate.Name = "Who"
	plate.AnchorPoint = Vector2.new(0.5, 0)
	plate.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
	plate.Size = UDim2.fromOffset(math.floor(math.min(w, (utf8.len(words) or #words) * h * 0.58 + 30)), h)
	plate.BackgroundColor3 = look.colour
	plate.TextColor3 = look.ink
	plate.Font = Enum.Font.GothamBlack
	plate.TextWrapped = false
	plate.TextScaled = true
	plate.Text = (string.upper(words):gsub("  V  ", "  v  "):gsub(" ", "\u{00A0}"))
	plate.ZIndex = 35
	plate.Parent = parent
	corner(plate, 8)
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Color3.fromRGB(20, 24, 40)
	edge.Thickness = PHONE and 2 or 3
	edge.Parent = plate
	local inside = Instance.new("UIPadding")
	inside.PaddingTop, inside.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
	inside.PaddingLeft, inside.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	inside.Parent = plate
	return plate
end
task.delay(8, function() screens.loadMatchArt() end) -- early, while they look round the menus
screens.loadMatchArt = function()
	if screens.matchArtAsked then return end
	screens.matchArtAsked = true
	task.spawn(function()
		local list, seen = {}, {}
		local function add(v)
			if type(v) == "table" then
				for _, x in pairs(v) do add(x) end
				return
			end
			local id = tostring(v):match("%d%d%d%d%d%d%d%d%d%d+$")
			if id and not seen[id] then
				seen[id] = true
				local i = Instance.new("ImageLabel")
				i.Image = "rbxassetid://" .. id
				table.insert(list, i)
			end
		end
		-- the coin toss comes first (its TOSS and COIN_ART)
		add({ 86329724695545, 106472330932109, 117512390811259, 71521188554178, 140640891218668, 76346759413019, 81849539852695, 85758443703513,
			128769471790461, 88120775484898, 98155482478412, Data.art("coin-toss-ref"), (Data.cell("ref-kickoff")) or "", (Data.cell("ev-goal")) or "" })
		for _, t in ipairs({ "CHOICE_ART", "COACH_ART", "POPUP_ART" }) do add(screens[t]) end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
		for _, i in ipairs(list) do i:Destroy() end
	end)
end
------------------------------------------------------------
-- LATEST SCORES / FULL TIME SCORES (Mark: "more like a TV broadcast, with other matches' scores coming in at half time"):
-- the other matches of your league round (result.scores, from the server) in a thin strip: a gold tag, then each match with its
-- badges. Two rows when it's narrow, side by side when it's wide. Your rival (the club next to you in the table) is in gold.
-- It slides up once and stays still. Looks only; no scores (friendlies, cups, challenges) = nothing. Returns the strip.
------------------------------------------------------------
screens.scoreStrip = function(parent, scores, x, y, w, h)
	if type(scores) ~= "table" or type(scores.games) ~= "table" or #scores.games == 0 then return nil end
	local strip = box(parent, x, y, w, h, THEME.header, "OtherScores")
	strip.ZIndex = 9
	corner(strip, 8)
	local edge = Instance.new("UIStroke")
	edge.Color = THEME.accent
	edge.Thickness = PHONE and 1.5 or 2
	edge.Transparency = 0.3
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = strip
	local function words(on, s, wx, wy, ww, wh, size, colour, font, align, name)
		local t = text(on, s, wx, wy, ww, wh, size, colour, font, align)
		t.Name = name
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = size
		cap.Parent = t
		return t
	end
	local mid = Enum.TextXAlignment.Center
	local tagW = PHONE and 118 or 170
	local tag = box(strip, 0, 0, tagW, h, THEME.accent, "Tag")
	corner(tag, 8)
	local place = tonumber(scores.place)
	local under = "WEEK " .. tostring(scores.round or "")
	if scores.final and place then under = "YOU'RE " .. (({ "1ST", "2ND", "3RD" })[place] or place .. "TH") end
	local topH = math.floor(h * 0.54)
	words(tag, scores.final and "FULL TIME SCORES" or "LATEST SCORES", 5, 2, tagW - 10, topH - 2, PHONE and 13 or 17, THEME.header, Enum.Font.GothamBlack, mid, "Head")
	words(tag, under, 5, topH, tagW - 10, h - topH - 2, PHONE and 12 or 15, THEME.header, Enum.Font.GothamBold, mid, "Under")
	local n = #scores.games
	local stacked = w < 700
	local cellW = math.floor((w - tagW - 8) / (stacked and 1 or n))
	local cellH = stacked and math.floor((h - 2) / n) or h - 2
	local size = PHONE and 13 or stacked and 15 or 17
	for i, g in ipairs(scores.games) do
		local cell = box(strip, tagW + 4 + (stacked and 0 or (i - 1) * cellW), 1 + (stacked and (i - 1) * cellH or 0), cellW, cellH, nil, "Game" .. i)
		cell.BackgroundTransparency = 1
		local chipW = cellW >= 380 and (PHONE and 46 or 58) or 0 -- room for the word RIVAL (kept free on every row, so the scores line up)
		local badge = math.min(cellH - 4, PHONE and 20 or 32)
		local scoreW = PHONE and 40 or 58
		local nameW = math.floor((cellW - chipW - scoreW - badge * 2 - 20) / 2)
		local by = math.floor((cellH - badge) / 2)
		local function side(name, nameX, badgeX, align, which)
			local club
			for _, c in ipairs(Data.CLUBS) do if c.name == name then club = c break end end
			local his = scores.rival ~= nil and name == scores.rival
			words(cell, tostring(name), nameX, 0, nameW, cellH, size, his and THEME.accent or THEME.text, his and Enum.Font.GothamBlack or Enum.Font.GothamBold, align, which)
			clubBadge(cell, club or { name = name, kit = { shirt = { 90, 110, 140 } } }, badgeX, by, badge)
		end
		local scoreX = nameW + badge + 8
		local awayX = scoreX + scoreW + 4
		side(g.home, 0, nameW + 4, Enum.TextXAlignment.Right, "Home")
		side(g.away, awayX + badge + 4, awayX, Enum.TextXAlignment.Left, "Away")
		local plate = box(cell, scoreX, 2, scoreW, cellH - 4, Color3.fromRGB(8, 16, 34), "Plate")
		corner(plate, 5)
		words(plate, string.format("%d - %d", g.hg or 0, g.ag or 0), 0, 0, scoreW, cellH - 4, PHONE and 15 or stacked and 17 or 21, THEME.text, Enum.Font.GothamBlack, mid, "Score")
		if chipW > 0 and scores.rival ~= nil and (g.home == scores.rival or g.away == scores.rival) then
			local chipH = math.min(cellH - 6, PHONE and 16 or 22)
			local chip = box(cell, cellW - chipW, math.floor((cellH - chipH) / 2), chipW - 4, chipH, THEME.accent, "Rival")
			corner(chip, 5)
			words(chip, "RIVAL", 2, 0, chipW - 8, chipH, PHONE and 11 or 14, THEME.header, Enum.Font.GothamBlack, mid, "RivalWord")
		end
	end
	if not GuiService.ReducedMotionEnabled then
		strip.Position = UDim2.fromOffset(x, y + 14)
		TweenService:Create(strip, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(x, y) }):Play()
	end
	return strip
end
-- "120 more for a SILVER PACK": the cheapest pack your coins don't reach yet (only ones sold where you live)
function screens.nextPack(state)
	if type(state) ~= "table" or type(state.tiers) ~= "table" then return nil end
	local sold = state.shop and state.shop.randomOk
	local can
	for _, tier in ipairs(Data.PACK_TIERS) do
		if tier.id == "normal" or sold then
			local price = state.tiers[tier.id] and tonumber(state.tiers[tier.id].price) or tier.price
			if price > (state.coins or 0) then
				return string.format("%d more for a %s", price - (state.coins or 0), tier.name)
			end
			can = tier
		end
	end
	return can and string.format("You can buy a %s!", can.name) or nil
end

screens.MATCH = function(result)
	screens.loadMatchArt()
	locked = true
	local W, H = CW, CH
	local pad = PHONE and 8 or 24
	local gap = PHONE and 6 or 10

	local myClub = { name = result.home, kit = result.homeKit or Data.MY_KIT }
	local theirClub = { name = result.away, kit = result.awayKit or { shirt = { 215, 60, 60 }, trim = { 255, 255, 255 } } }
	-- Mark, 21 Dec: "some old club kits are sneaking through on the player goal card". A sub or a kick-off cover
	-- man isn't in team.slots, and another manager's men (challenges, cups) are stickers from any club: dress the
	-- goal card's man in today's strip for his side (home = yours: your kit, badge and name)
	screens.matchStrip = function(entry, side)
		-- Mark 21 Dec: "keepers kits are inconsistent": every match card now wears exactly the strip the 3D men
		-- wear today (home/away kit, the keeper kit for a GK, colour clashes already sorted by the server),
		-- ours included (an away day = our away kit) and the away club's own players too
		if not entry or entry.wearStrip then return entry end
		local keeper = entry.player.pos == "GK"
		local strip = side == "home" and (keeper and result.homeKeeperKit or result.homeKit)
			or side == "away" and (keeper and result.awayKeeperKit or result.awayKit) or nil
		local e = entry
		if side == "home" and not result.watch and not isOurs(entry) then
			e = table.clone(entry)
			e.teamKit = true
		elseif side == "away" and result.challenge and type(result.awayCrest) == "table" then
			-- another player's man (his starting lads are in your game too, under your club's name): his club and badge
			e = table.clone(entry)
			e.starter, e.youth, e.prospect, e.teamKit = nil, nil, nil, nil
			e.club = table.clone(entry.club)
			e.club.name, e.theirStyle = result.away, result.awayCrest
		end
		if strip then
			if e == entry then e = table.clone(entry) end
			e.wearStrip = strip
		end
		return e
	end
	for _, c in ipairs(Data.CLUBS) do
		if c.name == result.away and not result.challenge then
			theirClub = { name = c.name, kit = result.awayKit or c.kit, club = c }
		end
	end
	local homeColor = rgb(myClub.kit.shirt)
	local awayColor = rgb(theirClub.kit.shirt)
	if not farApart(homeColor, awayColor) or not farApart(awayColor, THEME.pitch) then
		awayColor = Color3.fromRGB(240, 240, 240) -- change strip, so you can tell them apart
	end

	--------------------------------------------------------
	-- THE SCORE BOX (Mark, 21 Dec: "the big banner at the top is too much... put it on screen elements instead, like
	-- the clock and score and the team names"): no scoreboard row any more. A small TV-style box sits on the pitch,
	-- top left: badge, short name, score, short name, badge, then the clock. Phone and computer alike.
	--------------------------------------------------------
	local bug = {} -- the score box's sizes (a table: screens.MATCH is near Luau's local limit)
	bug.h = PHONE and 30 or 40
	bug.badge = PHONE and 22 or 30
	bug.code = PHONE and 46 or 66
	bug.score = PHONE and 58 or 84
	bug.clock = PHONE and 76 or 104
	bug.w = 6 + bug.badge + 4 + bug.code + bug.score + bug.code + 4 + bug.badge + 6 + bug.clock
	-- short TV names: one word = its first 3 letters (CELTICK = CEL); more = the first letter and the start of the
	-- last word (NOT SO REAL MADRID = NMA, DUNGANNON SWIFTLETS = DSW). FC / AFC / THE don't count.
	bug.short = function(name)
		local words = {}
		for w in string.gmatch(string.upper(tostring(name or "")), "[%a%d]+") do
			if w ~= "FC" and w ~= "AFC" and w ~= "CF" and w ~= "SC" and w ~= "THE" then table.insert(words, w) end
		end
		if #words == 0 then return "???" end
		if #words == 1 then return string.sub(words[1], 1, 3) end
		return string.sub(words[1], 1, 1) .. string.sub(words[#words], 1, 2)
	end
	bug.home, bug.away = bug.short(result.home), bug.short(result.away)
	if bug.home == bug.away then -- a derby of two similar names: their own first three letters
		bug.away = string.sub(string.gsub(string.upper(tostring(result.away or "")), "[^%a]", ""), 1, 3)
	end
	-- on a phone the top left is Roblox's own buttons: start where the header used to (headL), clear of them
	bug.ok, bug.left = pcall(function()
		local top = GuiService.TopbarInset -- the free part of the top bar (same sum as the header's headL)
		return top.Width > 0 and math.ceil((top.Min.X - safeArea.AbsolutePosition.X) / math.max(fit.Scale, .01)) + 6 or 0
	end)
	bug.x = PHONE and math.max(pad + 6, bug.ok and tonumber(bug.left) or 0) or pad + 8
	local board = box(content, bug.x, (PHONE and 4 or 12) + 6, bug.w, bug.h, THEME.header, "Scoreboard")
	board.BackgroundTransparency = 0.12
	board.ZIndex = 9
	corner(board, 8)
	do
		local st = Instance.new("UIStroke")
		st.Color = THEME.accent
		st.Thickness = PHONE and 1.5 or 2
		st.Transparency = 0.3
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = board
	end
	local function badgeFor(crest, club, x)
		if crest and type(crest) == "table" and not crest.name then
			Badge.mount(board, Data.style(crest), x, (bug.h - bug.badge) / 2, bug.badge)
		else
			clubBadge(board, club.club or club, x, (bug.h - bug.badge) / 2, bug.badge)
		end
	end
	badgeFor(result.homeCrest, myClub, 6)
	local nameSize = PHONE and 15 or 20
	local x = 6 + bug.badge + 4
	for _, t in ipairs({
		text(board, bug.home, x, 0, bug.code, bug.h, nameSize, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center),
		text(board, bug.away, x + bug.code + bug.score, 0, bug.code, bug.h, nameSize, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center),
	}) do
		t.Name = "ShortName"
		t.TextWrapped = false
		t.TextScaled = true
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = nameSize
		c.Parent = t
	end
	badgeFor(result.awayCrest, theirClub, x + bug.code * 2 + bug.score + 4)
	-- the score on a yellow plate in the middle
	local plate = box(board, x + bug.code, 3, bug.score, bug.h - 6, THEME.accent, "ScorePlate")
	corner(plate, 6)
	local scoreT = text(plate, "0 - 0", bug.score / 2, (bug.h - 6) / 2, bug.score, bug.h - 6, PHONE and 18 or 26, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	scoreT.Name = "Score"
	scoreT.AnchorPoint = Vector2.new(0.5, 0.5)
	local scorePop = Instance.new("UIScale")
	scorePop.Parent = scoreT
	-- the clock: its own darker end of the box
	local clockBox = box(board, bug.w - bug.clock, 0, bug.clock, bug.h, Color3.fromRGB(8, 16, 34), "ClockBox")
	corner(clockBox, 8)
	local clockT = text(clockBox, "KICK OFF", 4, 0, bug.clock - 8, bug.h, PHONE and 14 or 18, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	clockT.Name = "Clock"
	clockT.TextWrapped = false
	clockT.TextScaled = true
	do
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = PHONE and 14 or 18
		c.Parent = clockT
	end
	-- WHICH COMPETITION (Mark, 24 Dec: "Didn't know what cup final it was"): FCG CUP  ·  FINAL under the score box from the team
	-- talk to full time (gold for a cup, navy for the league)
	bug.contest = type(result.contest) == "table" and string.format("%s  ·  %s", tostring(result.contest.name), tostring(result.contest.round)) or nil
	bug.under = 0
	if bug.contest then
		local ch = PHONE and 18 or 26
		local strip = box(content, bug.x, board.Position.Y.Offset + bug.h + 4, bug.w, ch, result.contest.cup and THEME.accent or THEME.header, "Contest")
		strip.ZIndex = 9
		corner(strip, 6)
		local ct = text(strip, bug.contest, 6, 0, bug.w - 12, ch, PHONE and 13 or 17, result.contest.cup and THEME.header or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		ct.TextWrapped = false
		ct.TextScaled = true
		ct.ZIndex = 9
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = PHONE and 13 or 17
		c.Parent = ct
		bug.under = ch + 4
	end
	-- who scored (the old scoreboard listed them): kept, hidden; the key moments list has every goal
	local scorerT = {
		home = text(board, "", 0, 0, 1, 1, 12, THEME.accent, Enum.Font.GothamBold),
		away = text(board, "", 0, 0, 1, 1, 12, THEME.accent, Enum.Font.GothamBold),
	}
	scorerT.home.Visible, scorerT.away.Visible = false, false

	--------------------------------------------------------
	-- Where everything else goes
	--------------------------------------------------------
	local btnH = PHONE and math.max(46, math.ceil(44 / math.max(fit.Scale,.01))) or 46
	local controlsY = H - btnH - (PHONE and 4 or 12)
	local capH = PHONE and 30 or 66
	-- phone: the commentary sits ON the pitch like TV subtitles, so the pitch runs down to the buttons
	local capY = PHONE and controlsY or controlsY - capH - gap
	local midY = PHONE and 4 or 12 -- the pitch starts at the top: the score box sits on it
	local midH = capY - midY - gap
	local pitchW = math.floor(PHONE and (W - pad * 2) or 540)
	local spotW = PHONE and 118 or 230
	local spotX = pad + pitchW + gap
	local feedX = spotX + spotW + gap
	local feedW = PHONE and math.min(W - pad * 2, math.max(350, math.floor((W - pad * 2) * .61))) - 18 or W - feedX - pad
 -- the 3D view is a TV picture right across the middle (the caption underneath carries the commentary)
 local sceneW = PHONE and pitchW or W - pad * 2
 local phoneHud
 if PHONE then
  -- the pitch now starts at the very top: the drawer starts below Roblox's own top-bar buttons
  local dTop = math.max(0, HEAD_H - midY)
  local drawer = box(content, W-pad-feedW-18, midY + dTop, feedW+18, midH - dTop, THEME.header, "MatchDetailsDrawer")
  drawer.ClipsDescendants = true
  drawer.ZIndex = 10
  drawer.Visible = false
  corner(drawer, 10)
  phoneHud={drawer=drawer,open=false,blocked=false,finished=false,abandoned=false,subsAlert=false,h=midH-dTop}
 end

	--------------------------------------------------------
	-- The pitch: you attack to the right, they attack to the left
	--------------------------------------------------------
	local pitch = box(content, pad, midY, pitchW, midH, THEME.pitch, "Pitch")
	pitch.ClipsDescendants = true
	corner(pitch, 6)
	for i = 0, 7, 2 do
		box(pitch, pitchW * i / 8, 0, pitchW / 8, midH, Color3.fromRGB(44, 130, 66))
	end
	box(pitch, pitchW / 2 - 1, 0, 2, midH, THEME.pitchLine)
	local ringS = math.floor(midH * 0.36)
	local ring = box(pitch, (pitchW - ringS) / 2, (midH - ringS) / 2, ringS, ringS)
	ring.BackgroundTransparency = 1
	corner(ring, ringS)
	local ringLine = Instance.new("UIStroke")
	ringLine.Color = THEME.pitchLine
	ringLine.Thickness = 2
	ringLine.Parent = ring
	local boxW, boxH, goalH = math.floor(pitchW * 0.13), math.floor(midH * 0.56), math.floor(midH * 0.26)
	for _, far in ipairs({ false, true }) do
		local area = box(pitch, far and pitchW - boxW or 0, (midH - boxH) / 2, boxW, boxH)
		area.BackgroundTransparency = 1
		local line = ringLine:Clone()
		line.Parent = area
		box(pitch, far and pitchW - 7 or 0, (midH - goalH) / 2, 7, goalH, Color3.new(1, 1, 1), "Goal")
	end

	-- Where things are is kept as fractions of the pitch: x runs from 0 (your
	-- goal line) to 1 (theirs). Everyone moves a little every frame: they drift
	-- with the ball, make runs, and the nearest man goes to close it down.
	local dotS = PHONE and 13 or 22
	local LINE_X = { GK = 0.035, DEF = 0.2, MID = 0.35, FWD = 0.47 }
	local dots = { home = {}, away = {} } -- by name
	local everyone = {}
	for side, sheet in pairs({ home = result.homeXI or {}, away = result.awayXI or {} }) do
		local count, seen = {}, {}
		for _, p in ipairs(sheet) do
			count[p.line] = (count[p.line] or 0) + 1
		end
		for _, p in ipairs(sheet) do
			seen[p.line] = (seen[p.line] or 0) + 1
			local d = box(pitch, 0, 0, dotS, dotS, side == "home" and homeColor or awayColor, "Dot")
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.ZIndex = 3
			corner(d, dotS)
			local edge = Instance.new("UIStroke")
			edge.Color = Color3.fromRGB(15, 25, 60)
			edge.Thickness = 1.5
			edge.Parent = d
			local x, y = LINE_X[p.line], seen[p.line] / (count[p.line] + 1)
			x = side == "home" and x or 1 - x
			local man = { dot = d, edge = edge, name = p.name, side = side, line = p.line, homeX = x, homeY = y, x = x, y = y,
				seed = math.random() * 1000, pace = 2 + math.random() * 1.2 }
			dots[side][p.name] = man
			table.insert(everyone, man)
		end
	end
	local ballS = dotS * 0.7
	local ball = box(pitch, 0, 0, ballS, ballS, Color3.new(1, 1, 1), "Ball")
	ball.AnchorPoint = Vector2.new(0.5, 0.5)
	ball.ZIndex = 6
	corner(ball, dotS)
	local ballEdge = Instance.new("UIStroke")
	ballEdge.Thickness = 2
	ballEdge.Parent = ball
	local tagT = text(pitch, "", 0, 0, 160, PHONE and 16 or 24, PHONE and 13 or 18, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	tagT.ZIndex = 7
	tagT.AnchorPoint = Vector2.new(0.5, 0.5)
	outline(tagT, Color3.new(0, 0, 0))

	local ballX, ballY = 0.5, 0.5
	local carrier = nil      -- who has the ball
	local flight = nil       -- the ball on its way somewhere
	local owner = "home"     -- which side has it
	local scripted = true    -- true while a move from the commentary is being acted out
	local nextPass = 0
	local tempo = 1          -- FAST speeds everyone up
	local playTime = 0

	local function otherSide(side)
		return side == "home" and "away" or "home"
	end
	-- x for a side: 0 is their own goal line, 1 is the goal they're attacking
	local function upTo(side, fx)
		return side == "home" and fx or 1 - fx
	end
	local function give(man)
		carrier, flight, owner = man, nil, man.side
		nextPass = playTime + 0.35 + math.random() * 0.7
	end
	local function passTo(man, seconds, high)
		flight = { x = ballX, y = ballY, to = man, t = 0, len = seconds, high = high }
		carrier, owner = nil, man.side
	end
	local function shoot(side, fx, y, seconds, high)
		flight = { x = ballX, y = ballY, toX = upTo(side, fx), toY = y, t = 0, len = seconds, high = high }
		carrier = nil
	end
	-- Send a player to a spot (quick for a sprint). He stays on the job until letGo.
	local function runTo(man, fx, y, quick)
		if man then
			man.toX, man.toY, man.quick = upTo(man.side, fx), math.clamp(y, 0.05, 0.95), quick
		end
	end
	local function letGo()
		for _, man in ipairs(everyone) do
			man.toX, man.toY, man.quick = nil, nil, nil
		end
	end
	local function nearestTo(side, x, y, skip)
		local best, gap = nil, math.huge
		for _, man in ipairs(everyone) do
			if man.side == side and man ~= skip and man.line ~= "GK" then
				local d = (man.x - x) ^ 2 + ((man.y - y) * 0.5) ^ 2
				if d < gap then
					best, gap = man, d
				end
			end
		end
		return best
	end
	local function someoneFrom(side, skip)
		local list = {}
		for _, man in ipairs(everyone) do
			if man.side == side and man ~= skip and man.line ~= "GK" then
				table.insert(list, man)
			end
		end
		return list[math.random(1, math.max(1, #list))]
	end
	-- a red card: he's off, so nobody passes to him and no line names him (his dot was only hidden, and he played on)
	dots.sendOff = function(side, who)
		local man = dots[side][who]
		if not man then return end
		dots[side][who] = nil
		man.dot.Visible = false
		local at = table.find(everyone, man)
		if at then table.remove(everyone, at) end
		if carrier == man or flight and flight.to == man then
			local mate = nearestTo(side, ballX, ballY)
			carrier, flight = nil, nil
			if mate then give(mate) end
		end
	end
	local function keeperFor(side)
		for _, man in pairs(dots[side]) do
			if man.line == "GK" then
				return man
			end
		end
		return nil
	end
	-- Everyone back to his own half with the ball in the middle
	local function lineUp()
		letGo()
		for _, man in ipairs(everyone) do
			man.toX, man.toY = man.homeX, man.homeY
		end
		carrier, flight, scripted = nil, nil, true
		ballX, ballY = 0.5, 0.5
	end
	local function playOn(side)
		letGo()
		scripted = false
		if not carrier or carrier.side ~= side then
			local man = nearestTo(side, ballX, ballY)
			if man then
				give(man)
			end
		end
	end

	local function movePlayers(dt)
		if dots.frozen then
			return -- the match is waiting for you (a quick choice, your shot or save): everyone stands still
		end
		dt = math.min(dt, 0.05) * tempo
		playTime += dt
		if flight then
			flight.t += dt / flight.len
			local t = math.min(flight.t, 1)
			local toX, toY = flight.toX, flight.toY
			if flight.to then
				toX, toY = flight.to.x, flight.to.y
			end
			ballX = flight.x + (toX - flight.x) * t
			ballY = flight.y + (toY - flight.y) * t
			if t >= 1 then
				local man = flight.to
				flight = nil
				if man then
					give(man)
				end
			end
		elseif carrier then
			ballX = carrier.x + (carrier.side == "home" and 0.022 or -0.022)
			ballY = carrier.y + math.sin(playTime * 9) * 0.008
			if not scripted and playTime > nextPass then
				-- knock it about: mostly short, now and then a long one or a mistake
				local roll = math.random()
				if roll < 0.14 then
					local thief = nearestTo(otherSide(carrier.side), ballX, ballY)
					if thief then
						give(thief)
					end
				else
					local a, b = someoneFrom(carrier.side, carrier), someoneFrom(carrier.side, carrier)
					if a and b then
						local near = math.abs(a.x - ballX) + math.abs(a.y - ballY) < math.abs(b.x - ballX) + math.abs(b.y - ballY)
						local man = (near == (roll < 0.8)) and a or b
						local far = math.abs(man.x - ballX) > 0.25
						passTo(man, far and 0.6 or 0.35, far)
					end
				end
			end
		end

		local presser = carrier and nearestTo(otherSide(carrier.side), ballX, ballY)
		for _, man in ipairs(everyone) do
			local dir = man.side == "home" and 1 or -1
			local toX, toY = man.toX, man.toY
			local pace = man.quick and 5.5 or man.pace
			if not toX then
				local driftX = math.noise(man.seed, playTime * 0.45) * 0.1
				local driftY = math.noise(playTime * 0.45, man.seed) * 0.22
				if man.line == "GK" then
					toX = man.homeX + (ballX - man.homeX) * 0.05
					toY = 0.5 + (ballY - 0.5) * 0.35
				elseif man == carrier then
					toX = math.clamp(man.x + dir * 0.09, 0.1, 0.9)
					toY = man.y + driftY * 0.7
				elseif man == presser then
					toX, toY = ballX + dir * -0.03, ballY
				else
					local push = (ballX - 0.5) * 0.5 + (man.side == owner and dir * 0.07 or 0)
					toX = math.clamp(man.homeX + push + driftX, 0.07, 0.93)
					toY = man.homeY + (ballY - man.homeY) * 0.2 + driftY
				end
				toY = math.clamp(toY, 0.05, 0.95)
			end
			local k = 1 - math.exp(-pace * dt)
			man.x += (toX - man.x) * k
			man.y += (toY - man.y) * k
			man.dot.Position = UDim2.fromOffset(man.x * pitchW, man.y * midH)
			local key = man == carrier
			if key ~= man.lit then
				man.lit = key
				man.edge.Color = key and THEME.accent or Color3.fromRGB(15, 25, 60)
				man.edge.Thickness = key and 3 or 1.5
				man.dot.ZIndex = key and 5 or 3
			end
		end

		-- a high ball looks bigger at the top of its flight
		local lift = flight and flight.high and math.sin(math.min(flight.t, 1) * math.pi) * 0.7 or 0
		ball.Size = UDim2.fromOffset(ballS * (1 + lift), ballS * (1 + lift))
		ball.Position = UDim2.fromOffset(ballX * pitchW, ballY * midH)
		local words = carrier and surnameOf(carrier.name) or ""
		if tagT.Text ~= words then
			tagT.Text = words
		end
		if carrier then
			local half = 10 + #words * (PHONE and 5 or 6.5) -- keep long names on the pitch
			tagT.Position = UDim2.fromOffset(math.clamp(ballX * pitchW, half, pitchW - half), math.max(12, ballY * midH - dotS - 6))
		end
	end
	movePlayers(0)
	local moving
	moving = RunService.Heartbeat:Connect(function(dt)
		if pitch.Parent == nil then
			moving:Disconnect()
			return
		end
		-- (21 Dec, phones) the flat pitch is hidden under the 3D view, or the window is closed (WATCH ON PITCH):
		-- don't move 25 dots every frame for nobody; they catch up when it shows again
		local v3 = content:FindFirstChild("MatchDay")
		if not gui.Enabled or (v3 and v3.Visible) then return end
		movePlayers(dt)
	end)

	--------------------------------------------------------
	-- The spotlight: a picture of the player it's all about
	--------------------------------------------------------
	local spot = box(content, spotX, midY, spotW, midH, THEME.panel, "Spotlight")
	corner(spot, 6)
	spot.Visible = not PHONE
	local headH, nameBarH = PHONE and 22 or 38, PHONE and 24 or 42
	local spotHead = text(spot, "", 0, 0, spotW, headH, PHONE and 13 or 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	local spotPic = box(spot, 4, headH, spotW - 8, midH - headH - nameBarH, THEME.panel2, "PlayerPicture")
	corner(spotPic, 4)
	local spotName = text(spot, "", 4, midH - nameBarH, spotW - 8, nameBarH, PHONE and 14 or 20, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	spotName.TextWrapped = false
	spotName.TextTruncate = Enum.TextTruncate.AtEnd
	local function spotlight(heading, name, side, color)
		if PHONE then return end -- do not create hidden player viewports on a phone
		spotHead.Text = heading
		spotHead.TextColor3 = color or THEME.accent
		spotName.Text = name and (PHONE and surnameOf(name) or name) or ""
		spotPic:ClearAllChildren()
		corner(spotPic, 4)
		spotPic.BackgroundColor3 = side and (side == "home" and homeColor or awayColor):Lerp(THEME.panel2, 0.45) or THEME.panel2
		local entry = name and findSticker(name, side)
		if entry then
			local view = Instance.new("ViewportFrame")
			view.BackgroundTransparency = 1
			view.Size = UDim2.fromScale(1, 1)
			view.Parent = spotPic
			-- he wears today's strip for his side, not the kit on his sticker
			local keeper = entry.player.pos == "GK"
			local strip = side == "home" and (keeper and result.homeKeeperKit or result.homeKit)
				or side == "away" and (keeper and result.awayKeeperKit or result.awayKit) or nil
			local crest = side == "home" and type(result.homeCrest) == "table" and not result.homeCrest.name
				and Badge.rects(Data.style(result.homeCrest), 12) or nil
			if strip then
				CardPlayer.mount(view, entry, { kit = strip, keeper = keeper, crest = crest, crestSamples = crest and 12 or nil })
			else
				CardPlayer.mount(view, entry)
			end
		end
	end

	--------------------------------------------------------
	-- The big caption: what just happened, and why
	--------------------------------------------------------
	-- Mark, 21 Dec: "the running commentary could be a bit neater... show the team badge of the team who has the ball
	-- beside it... or separate it by colour". One tidy line with the badge of the team it's about and that team's
	-- colour (stripe and edge). Phone: ON the pitch at the bottom, like TV subtitles. Computer: its own strip as before.
	local capW = PHONE and pitchW - 12 or W - pad * 2
	local cap = box(content, PHONE and pad + 6 or pad, PHONE and midY + midH - capH - 6 or capY, capW, capH, THEME.panel, "Caption")
	if PHONE then
		cap.BackgroundColor3 = Color3.fromRGB(8, 16, 34)
		cap.BackgroundTransparency = 0.2
		cap.ZIndex = 8
	end
	corner(cap, PHONE and 8 or 6)
	local capEdge = Instance.new("UIStroke")
	capEdge.Thickness = PHONE and 1.5 or 2
	capEdge.Transparency = PHONE and 0.35 or 0
	capEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	capEdge.Color = PHONE and THEME.accent or Color3.new(1, 1, 1)
	capEdge.Parent = cap
	local capStripe = box(cap, 0, 0, PHONE and 6 or 10, capH, THEME.accent)
	corner(capStripe, 4)
	-- the two badges, one shown at a time (none for a neutral line)
	local capBadgeS = PHONE and capH - 8 or 44
	local capBadges = { home = Instance.new("Frame"), away = Instance.new("Frame") }
	for side, f in pairs(capBadges) do
		f.Name = side == "home" and "HomeBadge" or "AwayBadge"
		f.BackgroundTransparency = 1
		f.Size = UDim2.fromOffset(capBadgeS, capBadgeS)
		f.Position = UDim2.fromOffset(PHONE and 12 or 20, PHONE and 4 or 8)
		f.Visible = false
		f.Parent = cap
		local crest = side == "home" and result.homeCrest or result.awayCrest
		local club = side == "home" and myClub or theirClub
		pcall(function()
			if crest and type(crest) == "table" and not crest.name then
				Badge.mount(f, Data.style(crest), 0, 0, capBadgeS)
			else
				clubBadge(f, club.club or club, 0, 0, capBadgeS)
			end
		end)
	end
	local capTextX = (PHONE and 12 or 20) + capBadgeS + (PHONE and 8 or 12)
	local capMain = text(cap, "", capTextX, PHONE and 0 or 4, capW - capTextX - 12, PHONE and capH or capH * 0.6, PHONE and 16 or 28, THEME.text, Enum.Font.GothamBlack)
	capMain.Name = "CaptionText"
	capMain.TextWrapped = false
	-- shrinks to fit on one line instead of running over (never below 11 on a phone)
	capMain.TextScaled = true
	do
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = PHONE and 16 or 28
		c.MinTextSize = PHONE and 11 or 16
		c.Parent = capMain
	end
	capMain.TextTruncate = Enum.TextTruncate.AtEnd
	capMain.ClipsDescendants = true
	local capWhy = text(PHONE and phoneHud.drawer or cap, "", PHONE and 10 or capTextX,
  PHONE and phoneHud.h - 36 or capH * 0.62, PHONE and feedW - 2 or capW - capTextX - 12,
  PHONE and 34 or capH * 0.32, PHONE and 13 or 18, THEME.dim, Enum.Font.GothamBold)
	local function caption(main, why, color, stripe)
		capMain.Text = main
		capMain.TextColor3 = color or THEME.text
		capWhy.Text = why or ""
		capStripe.BackgroundColor3 = stripe or THEME.accent
		if PHONE then capEdge.Color = stripe or THEME.accent end -- (computer: a white card edge; the stripe and badge say whose line it is)
		-- whose line is it: the stripe is that team's colour (stripes[ev.side]), so show that team's badge
		local side = stripe ~= nil and (stripe == homeColor and "home" or stripe == awayColor and "away") or nil
		capBadges.home.Visible = side == "home"
		capBadges.away.Visible = side == "away"
	end

	--------------------------------------------------------
	-- Key moments, newest at the top
	--------------------------------------------------------
	local feedTop = PHONE and btnH + 51 or 0
 local feedH = PHONE and math.max(22, phoneHud.h - feedTop - 42) or midH
 local feedBox = box(PHONE and phoneHud.drawer or content, PHONE and 9 or feedX,
  PHONE and feedTop or midY, feedW, feedH, THEME.panel, "KeyMoments")
	corner(feedBox, 6)
	text(feedBox, "KEY MOMENTS", 10, 0, feedW - 20, headH, PHONE and 14 or 20, THEME.accent, Enum.Font.GothamBlack)
	local feed = scroller(feedBox, 8, headH, feedW - 12, math.max(12, feedH - headH - 6))
	feed:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, PHONE and 3 or 5)
	local n = 0
	-- One big line each: the minute, what happened, and who. A stripe shows whose it was.
	local function say(when, what, who, color, side, goal)
		n += 1
		local rowW, rowH = feedW - 26, PHONE and 28 or 42
		local big = PHONE and 17 or 24
		local row = box(feed, 0, 0, rowW, rowH, goal and color or THEME.panel2, "Moment")
		row.LayoutOrder = -n
		corner(row, 4)
		local ink = goal and THEME.header or color
		if side then
			box(row, 0, 0, PHONE and 5 or 8, rowH, side == "home" and homeColor or awayColor)
		end
		local x = PHONE and 10 or 16
		local whenW, whatW = PHONE and 34 or 52, PHONE and 72 or 104
		if when ~= "" then
			text(row, when, x, 0, whenW, rowH, big, ink, Enum.Font.GothamBlack)
			x += whenW
		end
		if who then
			text(row, what, x, 0, whatW, rowH, big - (PHONE and 2 or 4), ink, Enum.Font.GothamBlack)
			x += whatW
		else
			who = what
		end
		local t = text(row, who, x, 0, rowW - x - 6, rowH, big, side and not goal and THEME.text or ink, Enum.Font.GothamBold)
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
	end

	--------------------------------------------------------
	-- The 3D view (GPT's MatchDay): built the first time you ask for it
	--------------------------------------------------------
	-- 3D is the standard view (Mark 19 Dec); the flat pitch is the 2D LITE low-power choice, remembered
	-- per player (manager.matchView, saved on the server) once he picks it
	local want3D, scene, view3D = manager.matchView ~= "flat", nil, nil
	local skipping = false
	local function sync3D(intro)
		-- called between moments of the match, so the 3D players never get two orders at once
		if want3D and not scene then
			scene = MatchDay.start(content, result, soundIds, { pad, midY, sceneW, midH, phone = PHONE })
			view3D = content:FindFirstChild("MatchDay")
			if view3D then
				corner(view3D, 6)
				view3D.ZIndex = 4
			end
			if intro == "straight" and scene.ready then
				pcall(scene.ready) -- no walk-out: on their spots
			elseif intro and not skipping then
				scene.enter() -- the teams walk out
			elseif scene.settle then
				pcall(scene.settle) -- switched on part way through: everyone in his place, not on the walk-out line
			end
		end
		if view3D then
			view3D.Visible = want3D
		end
	end
	local function in3D()
		return scene ~= nil and want3D and not skipping
	end

	--------------------------------------------------------
	-- Speed buttons and live stats along the bottom
	--------------------------------------------------------
	local long = result.duel or result.watch or result.shootout or screens.fullMatches -- (two players must see the same; FULL is remembered till you leave)
	local speed = long and (result.first and MATCH_PACE.FIRSTFULL or MATCH_PACE.NORMAL) or result.first and MATCH_PACE.FIRST or MATCH_PACE.SHORT
	local paused = false
	-- MATCH SOUNDS (src/MatchSounds.lua): sounds.on(moment, info) plays a moment's cues with this match's
	-- speed (FAST = fewer) and SKIP (none); sounds.crowd("flat" / "3D" / nil) is the crowd bed. Its Folder
	-- sits in content, so leaving the screen stops everything. MatchDay's 3D shot calls soundIds.play.
	local sounds = MatchSnd.player(content)
	-- CLUB CHANTS: your fans sing your club's name, theirs sing their club's own song (not in challenges: no club song)
	if sounds.setClubs then
		pcall(sounds.setClubs, result.home, (not result.challenge) and result.away or nil, content, PHONE, Data)
	end
	function sounds.on(moment, info)
		info = info or {}
		info.skipping = skipping
		info.fast = speed == MATCH_PACE.FAST
		return sounds.cue(moment, info)
	end
	soundIds.play = MatchSnd.mod and function(name)
		if name == "kick" or name == "net" or name == "post" then
			sounds.on(name)
		end
	end or nil
	local controls = box(content, pad, controlsY, W - pad * 2, btnH, THEME.bg, "Controls")
	-- SHORT and FULL share the room NORMAL had, and a bit (normalW = the two of them)
	local normalW, skipW, goW = PHONE and 84 or 196, PHONE and 66 or 90, PHONE and 150 or 200
	local shortB = btn(controls, "SHORT", 0, 0, 104, btnH, long and THEME.panel2 or THEME.accent, PHONE and 12 or 18, long and THEME.text or THEME.header)
	shortB.Name = "Short"
	local normalB = btn(controls, "FULL", 112, 0, 84, btnH, long and THEME.accent or THEME.panel2, PHONE and 12 or 18, long and THEME.header or THEME.text)
	local fastB = btn(controls, "FAST", normalW + 8, 0, skipW, btnH, nil, PHONE and 12 or 18)
	local skipB = btn(controls, "SKIP", normalW + skipW + 16, 0, skipW, btnH, nil, PHONE and 12 or 18)
	normalB.Name, fastB.Name, skipB.Name = "Normal", "Fast", "Skip"
	if not PHONE then screens.btnIcon(shortB, "controls", "normal") end -- (seven in a row on a phone: words only)
	if not PHONE then screens.btnIcon(fastB, "controls", "fast") end
	if not PHONE then screens.btnIcon(skipB, "controls", "skip") end
	local viewW = PHONE and 66 or 120
	local function viewWords()
		-- in 3D the button offers the low-power flat view; in flat it offers 3D back
		return want3D and "2D LITE" or (PHONE and "3D" or "3D VIEW")
	end
	local viewB = btn(controls, viewWords(), normalW + skipW * 2 + 24, 0, viewW, btnH, nil, PHONE and 12 or 18)
	viewB.Name = "View3D"
	if not PHONE then screens.btnIcon(viewB, "controls", "view-3d") end
	-- NO VIEW BUTTONS BEFORE KICK OFF (Mark, 24 Dec: "hit 2D view or 3D view or on match view, the match kicks off before
	-- anything happens. You don't get to pick your team"): bug.live turns true at the kick off
	viewB.Visible = false
	-- SUBS: make changes at any time (they happen within a few minutes)
	local subsW = PHONE and 76 or 110
	local subsB = btn(controls, "SUBS", normalW + skipW * 2 + viewW + 32, 0, subsW, btnH, nil, PHONE and 12 or 18)
	subsB.Name = "Subs"
	if not PHONE then screens.btnIcon(subsB, "controls", "tactics") end
	if not PHONE then -- the same white edge as the cards on the home screen
		for _, b in ipairs({ shortB, normalB, fastB, skipB, viewB, subsB }) do
			local e = Instance.new("UIStroke")
			e.Name = "CardEdge"
			e.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			e.Color = Color3.new(1, 1, 1)
			e.Thickness = 2
			e.Parent = b
		end
	end
	-- WATCH ON PITCH (Mark, 21 Dec): was a yellow button in the top corner; now with the other controls (on a phone,
	-- in the MATCH CONTROLS drawer). Shown only when LivePitch says your match can be watched out on your pitch.
	-- computer: 120 wide "ON PITCH" so the BALL / SHOTS / ON TARGET numbers after it have room (21 Dec: the old
	-- 190-wide "WATCH ON PITCH" sat on top of the possession numbers)
	local pitchB = btn(controls, "ON PITCH", normalW + skipW * 2 + viewW + subsW + 40, 0,
		PHONE and 76 or 112, btnH, nil, PHONE and 11 or 18)
	pitchB.Name = "WatchOnPitch"
	pitchB.Visible = false
	bug.half = function(on) -- half time: back from the pitch, and no going out again till it's done (the panel ran out unseen)
		bug.halfTime = on
		if not on then return end
		pitchB.Visible = false
		local lp = screens.livePitch
		if lp and lp.watch then pcall(lp.watch, false) end
	end
	pitchB.Activated:Connect(function()
		local lp = screens.livePitch
		if lp and lp.watch and pitchB.Visible then
			if PHONE and phoneHud then phoneHud.open = false; phoneHud.refresh() end
			pcall(lp.watch, true)
		end
	end)
	task.spawn(function()
		while content.Parent and pitchB.Parent do
			local lp = screens.livePitch
			pitchB.Visible = lp ~= nil and type(lp.canWatch) == "function" and lp.canWatch() == true and currentScreen == "MATCH" and bug.live == true and not bug.halfTime
			task.wait(0.5)
		end
	end)
	local wantChanges = false
	local queued -- changes made, waiting to go to the server
	local warned = {} -- tired or hurt men we've already told you about
	subsB.MouseButton1Click:Connect(function()
		wantChanges = not result.watch
	end)
	if result.watch then
		-- watching someone else's match (the cup final): nothing to change, so no SUBS
		subsB.Visible = false
		subsB:GetPropertyChangedSignal("Visible"):Connect(function()
			if subsB.Visible then
				subsB.Visible = false
			end
		end)
	end
	local function subsAlert(on)
  if PHONE then phoneHud.subsAlert=on;phoneHud.refresh() end
		-- Mark, 21 Dec: "sub button is wrong when its red". A plain red colour has no button skin, so the skin and its
		-- words hid and the button's own centred text sat over the icon. (THEME.bad has the drawn button look now.)
		subsB.BackgroundColor3 = on and THEME.bad or THEME.panel2
		subsB.TextColor3 = on and Color3.new(1, 1, 1) or THEME.text
		subsB.Text = on and "SUBS!" or "SUBS"
	end
	local goB = btn(controls, "2ND HALF", W - pad * 2 - goW, 0, goW, btnH, THEME.accent, PHONE and 17 or 20, THEME.header)
	goB.Name = "Continue"
	goB.Visible = false
	-- Use the unused Continue slot. The server says whether a welcome pack is still owed.
	if result.packAtFullTime and not result.watch and not result.duel and not result.shootout then
		local w = goW - 4
		local card = box(controls, W - pad * 2 - w, 0, w, btnH, THEME.header, "FullTimePack")
		corner(card, 7)
		local t = text(card, "PACK AT FULL TIME", 3, 0, w - 6, btnH - 6, PHONE and 13 or 17,
			THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		t.TextWrapped = false
		local rail = box(card, 6, btnH - 7, w - 12, 4, THEME.panel2, "MatchLength")
		local bar = box(rail, 0, 0, 0, 4, THEME.accent, "Played")
		bug.packProgress = function(minute)
			card.Visible = not goB.Visible
			bar.Size = UDim2.fromScale(math.min(1, minute / (result.last or 90)), 1)
		end
		goB:GetPropertyChangedSignal("Visible"):Connect(function() card.Visible = not goB.Visible end)
		bug.packCard = card
	end
 if PHONE then
  local toggler=btn(controls,"MATCH CONTROLS",0,0,173,btnH,THEME.panel2,15)
  toggler.Name="MatchControls"
  phoneHud.toggle=toggler
  local keys={shortB,normalB,fastB,skipB,viewB,subsB,pitchB}
  local w=math.floor((feedW-gap*(#keys-1))/#keys)
  for i,b in ipairs(keys) do
   b.Parent=phoneHud.drawer
   b.Size=UDim2.fromOffset(w,btnH)
   b.Position=UDim2.fromOffset(9+(i-1)*(w+gap),6)
  end
  phoneHud.refresh=function()
   local blocked=phoneHud.blocked or (goB.Visible and not phoneHud.finished)
   if blocked or phoneHud.abandoned then phoneHud.open=false end
   phoneHud.drawer.Visible=phoneHud.open
   phoneHud.drawer.ZIndex=phoneHud.finished and 48 or 10 -- MATCH DETAILS: over the full-time card
   toggler.Visible=not blocked and not phoneHud.abandoned
   toggler.Text=phoneHud.open and "CLOSE CONTROLS" or phoneHud.finished and "MATCH DETAILS"
    or phoneHud.subsAlert and "CONTROLS  /  SUBS !" or "MATCH CONTROLS"
   local red=phoneHud.subsAlert and not phoneHud.finished
   toggler.BackgroundColor3=red and THEME.bad or THEME.panel2
   toggler.TextColor3=red and Color3.new(1,1,1) or THEME.text
  end
  phoneHud.setBlocked=function(on)
   phoneHud.blocked=on
   phoneHud.refresh()
  end
  toggler.Activated:Connect(function()
   if toggler.Visible then phoneHud.open=not phoneHud.open;phoneHud.refresh() end
  end)
  goB:GetPropertyChangedSignal("Visible"):Connect(phoneHud.refresh)
  phoneHud.refresh()
 end
	local function setSpeed(which)
		speed = result.first and (which == "SHORT" and MATCH_PACE.FIRST or which == "NORMAL" and MATCH_PACE.FIRSTFULL) or MATCH_PACE[which]
		tempo = which == "FAST" and 2.6 or 1
		for name, b in pairs({ SHORT = shortB, NORMAL = normalB, FAST = fastB }) do
			b.BackgroundColor3 = name == which and THEME.accent or THEME.panel2
			b.TextColor3 = name == which and THEME.header or THEME.text
		end
	end
	shortB.MouseButton1Click:Connect(function()
		if result.duel and screens.duel then
			screens.duel.notice("You're both watching this one, so you both see the full match.")
			return
		end
		screens.fullMatches = nil
		setSpeed("SHORT")
	end)
	normalB.MouseButton1Click:Connect(function()
		if not (result.duel or result.watch) then screens.fullMatches = true end
		setSpeed("NORMAL")
	end)
	fastB.MouseButton1Click:Connect(function()
		if result.duel and screens.duel then
			screens.duel.notice("You're both watching this one, so it stays at normal speed.")
			return
		end
		setSpeed("FAST")
	end)
	local function skipNow()
		skipping = true
		paused = false
		sounds.crowd(nil, 0.5) -- SKIP: no sounds
	end
	skipB.MouseButton1Click:Connect(function()
		-- a live match against another player (Mark, 22 Dec): only when you both agree
		if result.duel and screens.duel then screens.duel.fire("skip") else skipNow() end
	end)
	if screens.duel then
		screens.duel.skipNow = result.duel and skipNow or nil
		screens.duel.alone = result.duel and function()
			result.duel = nil
			if result.shootout then skipping = true end -- (you've won it: no more kicks)
		end or nil -- he left: SKIP is yours alone
	end
	goB.MouseButton1Click:Connect(function()
		paused = false
	end)
	local matchOver = false
	viewB.MouseButton1Click:Connect(function()
		if matchOver or not bug.live then
			return -- it's the replay button now
		end
		-- not in the middle of YOUR SHOT / YOUR SAVE: they play in the 3D view, and hiding it left the targets over
		-- the flat pitch with no goal (21 Dec). Press it after.
		if content:FindFirstChild("YourShot") or content:FindFirstChild("YourSave") then
			return
		end
		want3D = not want3D
		viewB.Text = viewWords()
		-- remember it for next time (saved on the server; not through action(), which a match mustn't wait on)
		manager.matchView = want3D and "3d" or "flat"
		task.spawn(function()
			pcall(function() remotes.ClubAction:InvokeServer("matchView", manager.matchView) end)
		end)
		if sounds.crowdMode and not skipping then
			sounds.crowd(want3D and "3D" or "flat")
		end
		if view3D then
			-- back from 2D LITE: they were left where they stood (rows round the box after a penalty)
			if want3D and scene and scene.settle then pcall(scene.settle, true) end
			view3D.Visible = want3D
		end
	end)
	-- wait for the big button, or carry on by itself after a while
	local function waitForGo(words, seconds)
		if skipping then
			return
		end
		goB.Text = words
		goB.Visible = true
		paused = true
		local started = os.clock()
		while paused and not skipping and os.clock() - started < seconds do
			task.wait(0.1)
		end
		paused = false
		goB.Visible = false
	end

	--------------------------------------------------------
	-- YOUR SHOT: the match stops at some of your chances. In the 3D stadium your
	-- man lines up in front of goal: tap a spot in the goal, then stop the power
	-- bar in the green. The server decides if it goes in; the 3D view acts it out.
	--------------------------------------------------------
	-- big words and result pictures land with a pop (Reduced Motion: they're just there)
	function MATCH_PACE.popIn(o, from)
		if GuiService.ReducedMotionEnabled then return end
		local sc = Instance.new("UIScale")
		sc.Scale = from or 1.7
		sc.Parent = o
		TweenService:Create(sc, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	local PICK_WAIT, POWER_WAIT = MATCH_PACE.shotPick * (result.first and 2 or 1), MATCH_PACE.shotPower * (result.first and 2 or 1) -- seconds before the stats take it for you
	local function yourShot(info, cuts) -- cuts: mclock, for the cover over each change of scene
		if skipping then
			return nil, nil
		end
		spotlight(info.penalty and "PENALTY!" or info.freekick and "FREE KICK!" or info.versus and "ONE AGAINST ONE!" or "YOUR SHOT!", info.who, "home", THEME.accent)
		caption(string.format(info.penalty and "%s steps up to take the penalty! Tap where you want to shoot."
			or info.freekick and "%s stands over the free kick! High clears the wall. Low is a risk!" or "%s is through on goal! Tap where you want to shoot.", info.who),
			info.versus and string.format("%s is choosing where to dive right now. Don't be obvious!", result.duel and result.duel.with or "He")
				or string.format("Attack %d against saving %d. Better shooters get a bigger green zone.", info.att or 0, info.gk or 0), THEME.accent, homeColor)
		-- the 3D stadium, made big for the shot
		local shut = cuts and cuts.enter(true)
		if not scene then
			scene = MatchDay.start(content, result, soundIds, { pad, midY, sceneW, midH, phone = PHONE })
			view3D = content:FindFirstChild("MatchDay")
			if view3D then
				corner(view3D, 6)
			end
		end
		if not view3D then
			if shut then task.spawn(cuts.part, shut) end
			return nil, nil
		end
  if PHONE then phoneHud.setBlocked(true) end
		local ow, oh = W - pad * 2, midH
		local sideW = PHONE and 104 or 190
		local viewW = ow - sideW - gap
		view3D.Position = UDim2.fromOffset(pad, midY)
		view3D.Size = UDim2.fromOffset(viewW, oh)
		view3D.ZIndex = 49
		view3D.Visible = true
		local function restoreView()
			view3D.Position = UDim2.fromOffset(pad, midY)
			view3D.Size = UDim2.fromOffset(sceneW, midH)
			view3D.ZIndex = 4
			view3D.Visible = want3D
   if PHONE then phoneHud.setBlocked(false) end
		end
		task.wait() -- let the view take its new size before working out where the goal is
		local goalOnScreen = scene.lineUp(info.who, info.penalty, info.freekick)
		if shut then task.spawn(cuts.part, shut) end
		if not goalOnScreen then
			restoreView()
			return nil, nil
		end

		local stage = box(content, pad, midY, ow, oh, THEME.bg, "YourShot")
		stage.BackgroundTransparency = 1
		stage.ZIndex = 50
		-- ONE THING AT A TIME (Mark, 25 Dec: "the penalty taking screen is confusing"): one line at the top says what to do now.
		-- 1 the goal with six balls, nothing else to press; 2 the balls go, and the power bar and SHOOT! come up.
		local titleH = PHONE and 34 or 54
		local title = screens.stepLine(stage, "1.  TAP WHERE TO SHOOT", viewW, titleH)
		if info.penalty then -- PENALTY!: the spot picture at the start of the title bar
			screens.mdsPic(stage, "penalty", "spot", 4, 0, titleH, titleH, "PenaltySpot")
		end
		-- six spots over the real goal
		local area = box(stage, 0, 0, viewW, oh, THEME.bg, "Goal")
		area.BackgroundTransparency = 1
		local tl, br = goalOnScreen.topLeft, goalOnScreen.bottomRight
		local spotW = math.max(28, (br.X - tl.X) * viewW / 3.3)
		local spotH = math.max(24, (br.Y - tl.Y) * oh / 2.4)
		local picked
		local pickedAt = 0
		local spots = {}
		-- THE AIMING SIGHTS (Mark, 23 Dec: "the shooting targets im not sure about"): the red bullseyes hid the keeper
		-- and the goal. Now the glowing teal sight off the Free Kicks poster: two thin rings and four ticks you can see
		-- straight through, breathing gently (no flashing; Reduced Motion: still). Once picked, the others go and yours
		-- turns gold. 25 Dec: a football in the ring, not a gun sight: "the ball goes here".
		local rings = {}
		local ts = math.floor(math.min(spotW, spotH) * 0.95)
		for col = 1, 3 do
			for row = 1, 2 do
				local at = goalOnScreen.spots[col][row]
				local b = screens.aimRing(area, at.X, at.Y, ts, "ball")
				b.Name = "Spot" .. col .. row
				table.insert(rings, b)
				spots[col .. row] = b
				b.MouseButton1Click:Connect(function()
					if not picked then
						picked = { col = col, row = row }
						pickedAt = os.clock()
					end
				end)
			end
		end
		screens.breathe(rings, stage, function() return picked end)

		local tag = text(area, "", 0, math.max(titleH + 2, tl.Y * oh - (PHONE and 30 or 44)), viewW, PHONE and 24 or 36,
			PHONE and 18 or 28, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		tag.Name = "PickTag"
		do
			local st = Instance.new("UIStroke")
			st.Color = Color3.fromRGB(20, 24, 40)
			st.Thickness = PHONE and 2 or 3
			st.Parent = tag
		end
		-- the power bar, and the SHOOT button under it
		local side = box(stage, viewW, 0, ow - viewW, oh, THEME.panel, "Side")
		corner(side, 6)
		local bar = screens.timeBar(side, gap, sideW, oh, "POWER", { "SOFT", "SHOOT!", "HARD" }, "Shoot")
		local lo, hi = info.sweet[1], info.sweet[2]
		bar.set(lo, hi)
		local shootB = bar.button
		shootB.Text = "PICK A SPOT"
		local shot = false
		local function shoot()
			-- a short pause after picking, so one tap can't do both
			if picked and os.clock() - pickedAt > 0.4 then
				shot = true
			end
		end
		shootB.MouseButton1Click:Connect(shoot)
		local step1 = screens.tapSide(side, gap, sideW, oh, "TAP A BALL", "High is harder")
		local function giveUp()
			scene.endShot()
			stage:Destroy()
			restoreView()
			return nil, nil
		end

		-- 1. pick a spot
		local started = os.clock()
		while not picked and not skipping and os.clock() - started < PICK_WAIT do
			task.wait(0.05)
		end
		if not picked then
			return giveUp()
		end
		for key, b in pairs(spots) do
			b.Active = false
			b.AutoButtonColor = false
			local mine = key == picked.col .. picked.row
			b.Visible = mine -- the others go: just your sight left, now gold
			if mine then screens.goldRing(b) end
		end
		title.Text = "2.  SHOOT IN THE GREEN!"
		step1:Destroy()
		screens.tapAnywhere(area, viewW, oh, shoot)
		if picked.row == 2 then
			bar.set(lo, hi - (info.highCut or 0)) -- high shots are harder to keep down
		end
		caption("Now press SHOOT when the bar is in the green!", picked.row == 2 and "Aiming high: the green is smaller. Too much power and it's over the bar."
			or "Too much power and it's over the bar. Too little and he'll save it.", THEME.accent, homeColor)
		shootB.Text = "SHOOT!"
		screens.btnIcon(shootB, "controls", "shoot")
		shootB.BackgroundColor3 = THEME.accent
		shootB.TextColor3 = THEME.header

		-- 2. stop the power bar: up and down, a bit under a second each way
		local power, t0 = 0, os.clock()
		started = os.clock()
		while not shot and not skipping and os.clock() - started < POWER_WAIT do
			local t = ((os.clock() - t0) / (result.first and 1.2 or 0.85)) % 2 -- your first match: slower
			power = t < 1 and t or 2 - t
			bar.move(power)
			RunService.RenderStepped:Wait()
		end
		shootB.Active = false
		shootB.AutoButtonColor = false
		if skipping then
			return giveUp()
		end
		picked.power = power
		do -- how you hit it (the keeper can still get to a good one, so it never says GOAL)
			local icon = shootB:FindFirstChild("BtnIcon") -- it sat on top of these longer words
			if icon then icon:Destroy() end
			local lab = shootB:FindFirstChild("Label")
			if lab then lab.Position = UDim2.new() end -- back to the middle (it had moved over for the picture)
			local top = hi - (picked.row == 2 and info.highCut or 0)
			local sweet = power >= lo and power <= top
			title.Text = sweet and "GREAT SHOT!" or power > top and "TOO HARD!" or "TOO SOFT!"
			shootB.Text = sweet and "SWEET!" or power > top and "TOO HARD!" or "TOO SOFT!"
			shootB.BackgroundColor3 = sweet and THEME.good or THEME.draw
			tag.Text = sweet and "WHAT A STRIKE!" or power > top and "HE'S LEANT BACK..." or "NOT MUCH ON IT..."
			tag.TextColor3 = sweet and THEME.good or THEME.draw
			MATCH_PACE.popIn(tag, 1.4)
			caption(string.format("%s hits it...", info.who or "He"), nil, THEME.accent, homeColor) -- ("Now press SHOOT" stayed up after the kick)
		end

		-- 3. once the server says what happened, the 3D view acts it out
		local acts = {}
		function acts.play(out, seen)
			area:Destroy()
			-- the result picture stays up long enough to see (Mark, 21 Dec: "only show for a fraction of a second")
			local hold = speed == MATCH_PACE.FAST and 1.3 or 2.2
			if out then
				scene.kick(out)
				if seen then seen() end
				local words = ({ goal = "GOAL!", save = "SAVED!", miss = "OVER THE BAR!", post = "OFF THE POST!", wall = "BLOCKED BY THE WALL!" })[out.outcome]
				-- PENALTY: goal / saved / miss picture (saved only when the server says save; miss and post = miss)
				local penArt = info.penalty and ({ goal = "goal", save = "saved", miss = "miss" })[out.outcome] -- a post gets the post burst only
				if penArt then
					local s = math.floor(oh * 0.28)
					screens.mdsPic(stage, "penalty", penArt, math.floor((viewW - s) / 2), math.floor(oh * 0.04) + titleH, s, s, "PenaltyResult")
					if out.outcome == "goal" then
						task.wait(hold)
					end
				end
				-- GPT's result bursts (art/match-decisions outcomes/, 768 x 256) in place of the big words
				local burstId = ({ miss = "80400115550500", post = "81779972206986" })[out.outcome]
				if burstId and not penArt then
					local bwide = math.floor(math.min(viewW * 0.7, PHONE and 420 or 640))
					local pic = Instance.new("ImageLabel")
					pic.Name = "ResultBurst"
					pic.BackgroundTransparency = 1
					pic.Image = "rbxassetid://" .. burstId
					pic.ScaleType = Enum.ScaleType.Fit
					pic.AnchorPoint = Vector2.new(0.5, 0.5)
					pic.Position = UDim2.fromOffset(math.floor(viewW / 2), math.floor(oh * 0.5))
					pic.Size = UDim2.fromOffset(bwide, math.floor(bwide / 3))
					pic.ZIndex = 20
					pic.Parent = stage
					MATCH_PACE.popIn(pic)
					task.wait(hold)
				elseif words and out.outcome ~= "goal" then
					local big = text(stage, words, viewW / 2, oh * 0.5, viewW, oh * 0.4, PHONE and 40 or 72, THEME.draw, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					big.AnchorPoint = Vector2.new(0.5, 0.5)
					big.TextStrokeTransparency = 0.2
					MATCH_PACE.popIn(big)
					task.wait(hold)
				end
			else
				scene.endShot()
			end
			local shut = cuts and cuts.enter(true) -- back to the match: under the colours too
			scene.backToMatch()
			stage:Destroy()
			restoreView()
			if shut then task.spawn(cuts.part, shut) end
		end
		function acts.close()
			scene.endShot()
			stage:Destroy()
			restoreView()
		end
		return picked, acts
	end

	-- YOUR SAVE: one of their chances, and you're the keeper. The hint says where
	-- he's looking (usually right). Dive to one of six spots (high or low, left,
	-- middle or right: the same as when you shoot) when it says NOW:
	-- too early and he sees you go, too late and you might not get there.
	local RUN_UP, NOW_AT, LATE_AT, DIVE_WAIT = 1.7, 1.0, 1.95, 2.6 -- seconds from the start of his run
	local SIDE_WORDS = { "LEFT", "MIDDLE", "RIGHT" }
	local function yourSave(info, cuts)
		if skipping then
			return nil, nil
		end
		local versus = info.versus == true -- one against one: he's picking his spot right now, so no hint and no timing
		local hint = SIDE_WORDS[info.hint or 2]
		local hintHeight = info.hintRow == 2 and "TOP" or "BOTTOM"
		spotlight("SAVE IT!", info.keeper, "home", THEME.accent)
		caption(string.format(info.penalty and "%s steps up! He's looking at your %s %s%s..." or "%s is through! He's looking at your %s %s%s...", info.who, hintHeight, hint, hint == "MIDDLE" and "" or " corner"),
			"Tap where to dive. Then tap DIVE! when the bar is in the green.", THEME.accent, homeColor)
		if versus then
			caption(string.format(info.penalty and "Penalty! %s v you, one against one!" or info.freekick and "Free kick! %s v you, one against one!" or "%s is through! One against one!", info.who),
				string.format("%s is choosing where to shoot right now. Guess where, and tap to dive!", result.duel and result.duel.with or "He"), THEME.accent, homeColor)
		end
		local shut = cuts and cuts.enter(true)
		if not scene then
			scene = MatchDay.start(content, result, soundIds, { pad, midY, sceneW, midH, phone = PHONE })
			view3D = content:FindFirstChild("MatchDay")
			if view3D then
				corner(view3D, 6)
			end
		end
		if not view3D then
			if shut then task.spawn(cuts.part, shut) end
			return nil, nil
		end
  if PHONE then phoneHud.setBlocked(true) end
		local ow, oh = W - pad * 2, midH
		local sideW = PHONE and 104 or 190
		local viewW = ow - sideW - gap
		view3D.Position = UDim2.fromOffset(pad, midY)
		view3D.Size = UDim2.fromOffset(viewW, oh)
		view3D.ZIndex = 49
		view3D.Visible = true
		local function restoreView()
			view3D.Position = UDim2.fromOffset(pad, midY)
			view3D.Size = UDim2.fromOffset(sceneW, midH)
			view3D.ZIndex = 4
			view3D.Visible = want3D
   if PHONE then phoneHud.setBlocked(false) end
		end
		task.wait()
		local goalOnScreen = scene.lineUpSave(info.who, info.hint, info.freekick)
		if shut then task.spawn(cuts.part, shut) end
		if not goalOnScreen then
			restoreView()
			return nil, nil
		end

		local stage = box(content, pad, midY, ow, oh, THEME.bg, "YourSave")
		stage.BackgroundTransparency = 1
		stage.ZIndex = 50
		local titleH = PHONE and 34 or 54
		local title = screens.stepLine(stage, "1.  TAP WHERE TO DIVE", viewW, titleH)
		-- six rings, you're looking out from your goal: top row high, bottom row low; left, middle, right, the same as when you
		-- shoot. The gold one is where he's looking (usually right).
		local area = box(stage, 0, 0, viewW, oh, THEME.bg, "Goal")
		area.BackgroundTransparency = 1
		local viewH = oh - titleH
		local size = math.floor(math.min(viewW / 3, viewH / 2) * (PHONE and 0.74 or 0.6))
		local dived, divedRow, divedAt
		local divers = {}
		for n = 1, 6 do
			local col, row = (n - 1) % 3 + 1, n <= 3 and 2 or 1
			local b = screens.aimRing(area, (col - 0.5) / 3, (titleH + viewH * (row == 2 and 0.27 or 0.74)) / oh, size, "dive")
			b.Name = "Dive" .. col .. (row == 2 and "High" or "Low")
			divers[n] = b
			if not versus and col == (info.hint or 2) and row == (info.hintRow == 2 and 2 or 1) then
				screens.goldRing(b)
				local look = text(b, "HE'S LOOKING HERE", -40, size - (PHONE and 6 or 8), size + 80, PHONE and 18 or 28, PHONE and 13 or 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				look.Name = "Hint"
				look.TextWrapped = false
				look.TextStrokeTransparency = 0
				look.TextStrokeColor3 = Color3.fromRGB(10, 16, 34)
				look.ZIndex = b.ZIndex + 3
			end
			b.MouseButton1Click:Connect(function()
				if dived then return end
				dived, divedRow = col, row
				for _, other in ipairs(divers) do
					other.Visible = other == b -- the others go: just yours left, gold
				end
				local look = b:FindFirstChild("Hint")
				if look then look:Destroy() end
				screens.goldRing(b)
			end)
		end
		screens.breathe(divers, stage, function() return dived end)
		-- the side: the same bar as your shot, but the marker is his run-up, going up once
		local side = box(stage, viewW, 0, ow - viewW, oh, THEME.panel, "Side")
		corner(side, 6)
		local bar = screens.timeBar(side, gap, sideW, oh, "HIS RUN-UP", { "WAIT", "DIVE!", "LATE" }, "DiveNow")
		bar.set(NOW_AT / DIVE_WAIT, LATE_AT / DIVE_WAIT)
		local cue = bar.button
		cue.Text = "TAP A RING"
		local step1 = screens.tapSide(side, gap, sideW, oh, versus and "GUESS!" or "TAP A RING", versus and "Where will he shoot?" or "Gold is where he's looking")
		local function giveUp()
			scene.endShot()
			stage:Destroy()
			restoreView()
			return nil, nil
		end
		local function pickOver() -- the time to pick is up: no ring can be tapped any more (his stats decide)
			step1:Destroy()
			cue.Text = ""
			if dived then return end
			title.Text = "TOO SLOW!"
			for _, b in ipairs(divers) do b.Visible = false end
		end
		local function verdict() -- how well you timed it
			local early, good = divedAt and divedAt < NOW_AT, divedAt and divedAt <= LATE_AT
			title.Text = not divedAt and "TOO LATE!" or early and "TOO EARLY!" or good and "GREAT TIMING!" or "A BIT LATE!"
			title.TextColor3 = not early and good and THEME.good or THEME.draw
		end

		if versus then
			-- pick any time; the run-up is shown once you've both picked
			local from = os.clock()
			while not dived and not skipping and os.clock() - from < PICK_WAIT do
				task.wait(0.05)
			end
			if skipping then
				return giveUp()
			end
			title.Text = "LOCKED IN!"
			pickOver()
			if dived then pcall(scene.reach, dived, divedRow) end
		else
		-- 1. he waits while you pick
		local from = os.clock()
		while not dived and not skipping and os.clock() - from < PICK_WAIT do
			task.wait(0.05)
		end
		if skipping then
			return giveUp()
		end
		-- 2. he runs up: DIVE! in the green
		local started
		pickOver()
		if dived then
			title.Text = "2.  DIVE IN THE GREEN!"
			caption("Now tap DIVE! when the bar is in the green!", "Too early and he'll see you go. Too late and it's past you.", THEME.accent, homeColor)
			cue.TextColor3 = THEME.header
			local function dive()
				if started and not divedAt and os.clock() - started > 0.15 then
					divedAt = os.clock() - started
					if scene and scene.reach then pcall(scene.reach, dived, divedRow) end -- your gloves go that way
				end
			end
			cue.MouseButton1Click:Connect(dive)
			screens.tapAnywhere(area, viewW, oh, dive)
			cue.Text = "WAIT..."
			bar.move(0)
			task.wait(0.7) -- a moment to find the button
		end
		started = os.clock()
		task.spawn(scene.runUp, RUN_UP)
		while not skipping do
			local t = os.clock() - started
			if t >= DIVE_WAIT or (divedAt and t >= RUN_UP) then
				break
			end
			if divedAt then -- (the marker stays where you stopped it)
				verdict()
				cue.Text = "DIVE!"
			elseif dived then
				cue.Text = bar.move(t / DIVE_WAIT) and "DIVE!" or t < NOW_AT and "WAIT..." or "QUICK!"
			end
			RunService.RenderStepped:Wait()
		end
		if skipping then
			return giveUp()
		end
		if dived then verdict() end
		end
		local aim
		if dived then
			aim = { col = dived, row = divedRow, timing = versus and "good" or not divedAt and "late" or divedAt < NOW_AT and "early" or divedAt <= LATE_AT and "good" or "late" }
		end

		local acts = {}
		function acts.play(out, seen)
			area:Destroy()
			if out then
				if versus then scene.runUp(1) end
				scene.save(out)
				if seen then seen() end
				local words = ({ save = "SAVED!", miss = "MISSED!", post = "OFF THE POST!", wall = "OFF THE WALL!" })[out.outcome]
				local burstId = ({ miss = "118187655615588", post = "81779972206986" })[out.outcome] -- GPT's result bursts
				if burstId then
					local bwide = math.floor(math.min(viewW * 0.7, PHONE and 420 or 640))
					local pic = Instance.new("ImageLabel")
					pic.Name = "ResultBurst"
					pic.BackgroundTransparency = 1
					pic.Image = "rbxassetid://" .. burstId
					pic.ScaleType = Enum.ScaleType.Fit
					pic.AnchorPoint = Vector2.new(0.5, 0.5)
					pic.Position = UDim2.fromOffset(math.floor(viewW / 2), math.floor(oh * 0.5))
					pic.Size = UDim2.fromOffset(bwide, math.floor(bwide / 3))
					pic.ZIndex = 20
					pic.Parent = stage
					MATCH_PACE.popIn(pic)
					task.wait(speed == MATCH_PACE.FAST and 1.3 or 2.2) -- long enough to see
				elseif words then
					local big = text(stage, words, viewW / 2, oh * 0.5, viewW, oh * 0.4, PHONE and 40 or 72, out.outcome == "save" and THEME.good or THEME.draw, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					big.AnchorPoint = Vector2.new(0.5, 0.5)
					big.TextStrokeTransparency = 0.2
					MATCH_PACE.popIn(big)
					task.wait(speed == MATCH_PACE.FAST and 1.3 or 2.2) -- long enough to see
				end
			else
				scene.endShot()
			end
			local shut = cuts and cuts.enter(true) -- back to the match: under the colours too
			scene.backToMatch()
			stage:Destroy()
			restoreView()
			if shut then task.spawn(cuts.part, shut) end
		end
		function acts.close()
			scene.endShot()
			stage:Destroy()
			restoreView()
		end
		-- not diving at all: the stats decide, but the 3D view still shows it
		return aim, acts
	end

 local statsX = PHONE and 9 or normalW + skipW * 2 + viewW + subsW + 40 + 112 + 8
 local statW = math.floor((PHONE and feedW or W - pad * 2 - goW - 10 - statsX) / 3)
 local statsY = PHONE and btnH+10 or 0
 local statRows = {}
 for i, stat in ipairs({ { "BALL", "POSSESSION" }, { "SHOTS", "SHOTS" }, { "ON TARGET", "ON TARGET" } }) do
  local x = statsX + (i - 1) * statW
  local parent = PHONE and phoneHud.drawer or controls
  text(parent, stat[1], x, statsY, statW, btnH * 0.42, PHONE and 11 or 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
  statRows[stat[2]]=text(parent, "0 - 0", x, statsY+btnH * 0.42, statW, btnH * 0.58, PHONE and 15 or 16, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
  statRows[stat[2]].TextWrapped=false -- ("50% - 50%" lost its second half when the FULL button took some of the room)
 end

	local score = { home = 0, away = 0 }
	local scorers = { home = {}, away = {} }
	local st = { home = { shots = 0, onTarget = 0, attacks = 0 }, away = { shots = 0, onTarget = 0, attacks = 0 } }
	local function updateStats()
		local total = math.max(1, st.home.attacks + st.away.attacks)
		local hp = math.floor(100 * st.home.attacks / total + 0.5)
		statRows.POSSESSION.Text = total == 1 and st.home.attacks + st.away.attacks == 0 and "50% - 50%" or string.format("%d%% - %d%%", hp, 100 - hp)
		statRows.SHOTS.Text = st.home.shots .. " - " .. st.away.shots
		statRows["ON TARGET"].Text = st.home.onTarget .. " - " .. st.away.onTarget
	end
	-- "Vinny 12', 40'  Bob 77'", then any cards: a yellow or red block and his name
	local cards = { home = {}, away = {} }
	local function safe(t)
		return (string.gsub(t, "[<>&\"']", { ["<"] = "&lt;", [">"] = "&gt;", ["&"] = "&amp;", ['"'] = "&quot;", ["'"] = "&apos;" }))
	end
	local function updateScorers(side)
		local order, mins = {}, {}
		for _, g in ipairs(scorers[side]) do
			if not mins[g.name] then
				mins[g.name] = {}
				table.insert(order, g.name)
			end
			table.insert(mins[g.name], g.minute .. "'")
		end
		local parts = {}
		for _, name in ipairs(order) do
			table.insert(parts, safe(surnameOf(name) .. " " .. table.concat(mins[name], ", ")))
		end
		for _, c in ipairs(cards[side]) do
			table.insert(parts, string.format('<font color="%s">■</font> %s', c.red and "#E8413C" or "#FFD23C", safe(surnameOf(c.name))))
		end
		scorerT[side].RichText = true
		scorerT[side].Text = table.concat(parts, "   ")
	end

	--------------------------------------------------------
	-- COIN TOSS (just for fun, before kick off): call HEADS or TAILS, the coin
	-- spins, and whoever wins the toss kicks off. It never changes the match.
	--------------------------------------------------------
	local function coinToss()
		if skipping then
			return "home"
		end
		local quick = speed == MATCH_PACE.FAST and 0.5 or 1
		local calm = GuiService.ReducedMotionEnabled
		-- the whole screen, the same margin all round, and everything on it dead centre (Mark, 25 Dec: "the graphics should be
		-- centered in the middle of the screen"). It goes behind the computer's bottom buttons, so SKIP still works.
		-- (27 Dec, Mark again: "graphics in the middle of the screen") the COIN itself is the middle now, not the group with its buttons.
		-- A phone with a notch stretches a panel that fills the screen but not the picture on it (black bars at the sides), so there
		-- the picture sits in a frame, the same margin all round, on a plain sheet that covers everything.
		local edge = PHONE and 8 or 4
		local sheet = PHONE and box(content, 0, 0, W, H, Color3.fromRGB(10, 16, 36), "CoinTossSheet") or nil
		if sheet then sheet.ZIndex = 29 end
		local areaW, areaH = W - edge * 2, H - edge * 2
		local f = box(content, edge, edge, areaW, areaH, THEME.bg, "CoinToss")
		local controlsZ, controlsClear = controls.ZIndex, controls.BackgroundTransparency
		if not PHONE then controls.ZIndex, controls.BackgroundTransparency = 31, 1 end
		f.ZIndex = 30
		f.BackgroundTransparency = 0.04
		corner(f, 10)
		-- a proper match-day panel (Mark, 21 Dec: "the coin toss select screen needs a proper graphic"): a gold edge,
		-- a deep navy fade with a spotlight behind the coin, and the real coin faces on the coin and on both buttons
		local fEdge = Instance.new("UIStroke")
		fEdge.Color = THEME.accent
		fEdge.Thickness = PHONE and 2 or 3
		fEdge.Parent = f
		local fGrad = Instance.new("UIGradient")
		fGrad.Color = ColorSequence.new(Color3.fromRGB(40, 62, 120), Color3.fromRGB(10, 16, 36))
		fGrad.Rotation = 90
		fGrad.Parent = f
		local titleH = PHONE and 30 or 50
		-- the coin dead centre; the title above it, the question and the buttons below
		local bw2, bh2 = PHONE and 160 or 240, PHONE and 48 or 64
		local askGap, askH = PHONE and 6 or 12, PHONE and 28 or 42
		local belowH = askH + bh2 -- the question and the buttons
		local room = math.floor(areaH / 2) - (PHONE and 0 or H - controlsY) -- (a computer has the speed buttons along the bottom)
		local coinS = math.max(PHONE and 60 or 90, math.min(PHONE and 150 or 210, 2 * (room - askGap - belowH - 10)))
		coinS = math.floor(math.min(coinS, 2 * (areaH / 2 - titleH - 12)))
		local coinY = math.floor((areaH - coinS) / 2)
		local groupY = math.max(2, coinY - titleH - (PHONE and 10 or 18)) -- the title
		local tossTitle = text(f, "COIN TOSS", 0, groupY, areaW, titleH, PHONE and 20 or 34, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		tossTitle.ZIndex = f.ZIndex + 3
		tossTitle.TextStrokeTransparency = 0.3
		local holder = box(f, (areaW - coinS) / 2, coinY, coinS, coinS, nil, "CoinHolder")
		holder.BackgroundTransparency = 1
		local coin = box(holder, coinS / 2, coinS / 2, coinS, coinS, Color3.fromRGB(240, 190, 60), "Coin")
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		corner(coin, coinS)
		local rim = Instance.new("UIStroke")
		rim.Color = Color3.fromRGB(150, 105, 20)
		rim.Thickness = PHONE and 3 or 5
		rim.Parent = coin
		local face = text(coin, "?", 0, 0, coinS, coinS, math.floor(coinS * 0.42), Color3.fromRGB(110, 70, 10), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		face.Size = UDim2.fromScale(1, 1)
		-- GPT's coin (art/match-decisions coin/): FCG = heads, ball = tails. The plain "?" coin until the call.
		local COIN_ART = { H = "rbxassetid://88120775484898", T = "rbxassetid://98155482478412" }
		-- GPT's coin toss set (assets/ui/coin-toss, uploaded 21 Dec 2026). Words stay live.
		local TOSS = { circle = 86329724695545, title = 106472330932109, mystery = 117512390811259, heads = 71521188554178,
			tails = 140640891218668, spin = 76346759413019, landing = 81849539852695, won = 85758443703513, lost = 128769471790461 }
		local function tossPic(parent, id, name, z)
			local i = Instance.new("ImageLabel")
			i.Name = name
			i.BackgroundTransparency = 1
			i.Image = "rbxassetid://" .. id
			i.ScaleType = Enum.ScaleType.Fit
			i.ZIndex = z or parent.ZIndex
			i.Parent = parent
			return i
		end
		local circleArt = tossPic(f, TOSS.circle, "CentreCircle", 0) -- Sibling layering: under everything on the panel
		circleArt.ScaleType = Enum.ScaleType.Crop
		circleArt.Size = UDim2.fromScale(1, 1)
		circleArt.ImageTransparency = 0.15
		local ribbonW = math.floor(math.min(areaW * 0.8, titleH * 6.25))
		local ribbon = tossPic(f, TOSS.title, "TitleRibbon", f.ZIndex + 1)
		ribbon.Size = UDim2.fromOffset(ribbonW, math.floor(ribbonW * 128 / 800))
		ribbon.Position = UDim2.fromOffset(math.floor((areaW - ribbonW) / 2), groupY + math.floor((titleH - ribbonW * 128 / 800) / 2))
		local rays = tossPic(holder, TOSS.landing, "LandingRays", coin.ZIndex - 1)
		rays.AnchorPoint = Vector2.new(0.5, 0.5)
		rays.Position = UDim2.fromOffset(coinS / 2, coinS / 2)
		rays.Size = UDim2.fromOffset(coinS * 1.5, coinS * 1.5)
		rays.Visible = false
		local faceArt = Instance.new("ImageLabel")
		faceArt.Name = "FaceArt"
		faceArt.BackgroundTransparency = 1
		faceArt.ScaleType = Enum.ScaleType.Stretch
		faceArt.Size = UDim2.fromScale(1, 1)
		faceArt.Visible = false
		faceArt.ZIndex = face.ZIndex + 1
		faceArt.Parent = coin
		local function showFace(letter)
			face.Text = letter
			faceArt.Image = COIN_ART[letter]
			faceArt.Visible = true
			face.Visible = false
			coin.BackgroundTransparency = 1
			rim.Enabled = false
		end
		-- GPT's mystery coin until the call (the real faces after)
		-- (or the FCG logo with the referee blowing his whistle, once it's uploaded: Data.ART "coin-toss-ref")
		faceArt.Image = Data.art("coin-toss-ref") ~= "" and Data.art("coin-toss-ref") or "rbxassetid://" .. TOSS.mystery
		faceArt.Visible = true
		face.Visible = false
		coin.BackgroundTransparency = 1
		rim.Enabled = false
		local askY = coinY + coinS + askGap
		local ask = text(f, "Call it! Heads or tails?", 0, askY, areaW, PHONE and 24 or 34, PHONE and 16 or 24, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		ask.Name = "Ask"
		local call
		local buttons = {}
		for n, word in ipairs({ "HEADS", "TAILS" }) do
			local b = btn(f, word, areaW / 2 + (n == 1 and -bw2 - 10 or 10), askY + askH, bw2, bh2, THEME.accent, PHONE and 20 or 28, THEME.header)
			b.Name = "Call" .. word
			-- the coin face on the button, the word beside it
			local iconS = bh2 - (PHONE and 10 or 14)
			local bLabel = b:FindFirstChild("Label")
			local bPad = Instance.new("UIPadding")
			bPad.PaddingLeft = UDim.new(0, iconS + (PHONE and 8 or 12))
			bPad.Parent = bLabel or b -- the skin's words (a child), or the button's own words
			local icon = Instance.new("ImageLabel")
			icon.Name = "CoinFace"
			icon.BackgroundTransparency = 1
			icon.Image = COIN_ART[n == 1 and "H" or "T"]
			icon.ScaleType = Enum.ScaleType.Fit
			icon.Size = UDim2.fromOffset(iconS, iconS)
			icon.Position = UDim2.fromOffset(bLabel and (PHONE and 5 or 7) or -iconS - (PHONE and 3 or 5), math.floor((bh2 - iconS) / 2))
			icon.ZIndex = b.ZIndex + 2
			icon.Parent = b
			local plate = tossPic(b, n == 1 and TOSS.heads or TOSS.tails, "CallPlate", b.ZIndex + 1)
			plate.Size = UDim2.fromScale(1, 1)
			plate.ScaleType = Enum.ScaleType.Stretch
			icon.Visible = false -- the plate has the coin on it
			-- (until the plate's picture arrives on a slow phone it stays a plain yellow button: the words were dark on black)
			local function dress() b:SetAttribute("NoSkin", true) local sk = b:FindFirstChild("Skin") if sk then sk.Visible = false end end
			if plate.IsLoaded == false then
				task.spawn(function()
					while b.Parent and not plate.IsLoaded do task.wait(0.05) end
					if b.Parent then dress() end
				end)
			else
				dress()
				b.BackgroundTransparency = 1
			end
			bPad.PaddingLeft = UDim.new(0.22, 0) -- word centred at 61% of the width
			if bLabel then bLabel.ZIndex = b.ZIndex + 3 end
			b.MouseButton1Click:Connect(function()
				call = call or word
			end)
			buttons[n] = b
		end
		if PHONE then phoneHud.setBlocked(true) end
		local started = os.clock()
		while not call and not skipping and os.clock() - started < MATCH_PACE.coinCall * quick do
			task.wait(0.05)
		end
		call = call or "HEADS"
		for _, b in ipairs(buttons) do
			b.Visible = false
		end
		ask.Text = "You called " .. call .. "..."
		-- up it goes, turning over and over, slowing as it lands (no flashing)
		local landed = math.random() < 0.5 and "HEADS" or "TAILS"
		local turns = landed == "HEADS" and 8 or 9 -- half turns: even ends heads up
		local spin = MATCH_PACE.coinSpin * quick
		sounds.on("coin", { spin = calm and 0 or spin }) -- the flick; it lands as the coin lands
		local t0 = os.clock()
		while not calm and not skipping and os.clock() - t0 < spin do
			local t = (os.clock() - t0) / spin
			local angle = (1 - (1 - t) ^ 2) * turns * math.pi
			local frame = math.floor(angle * 12 / math.pi + 0.5) % 24
			faceArt.Image = "rbxassetid://" .. TOSS.spin
			faceArt.ImageRectSize = Vector2.new(200, 200)
			faceArt.ImageRectOffset = Vector2.new(200 * (frame % 5), 200 * math.floor(frame / 5))
			ribbon.Visible, tossTitle.Visible = false, false
			coin.Position = UDim2.fromOffset(coinS / 2, coinS / 2 - math.sin(t * math.pi) * coinS * 0.35)
			RunService.RenderStepped:Wait()
		end
		coin.Size = UDim2.fromOffset(coinS, coinS)
		coin.Position = UDim2.fromOffset(coinS / 2, coinS / 2)
		faceArt.ImageRectSize, faceArt.ImageRectOffset = Vector2.zero, Vector2.zero
		showFace(landed == "HEADS" and "H" or "T")
		ribbon.Visible, tossTitle.Visible = true, true
		rays.Visible = true
		local won = call == landed
		local plateW = math.floor(math.min(areaW * 0.9, PHONE and 420 or 640))
		local plateH = math.floor(plateW * 104 / 768)
		local resPlate = tossPic(f, won and TOSS.won or TOSS.lost, "ResultPlate", 1) -- over the picture, under the words
		resPlate.Size = UDim2.fromOffset(plateW, plateH)
		-- where the question and the buttons were: clear of the coin
		local plateY = askY + math.floor((belowH - plateH) / 2)
		resPlate.Position = UDim2.fromOffset(math.floor((areaW - plateW) / 2), plateY)
		ask.Position = UDim2.fromOffset(0, plateY + math.floor((plateH - ask.Size.Y.Offset) / 2))
		ask.ZIndex = f.ZIndex + 8
		ask.TextStrokeTransparency = 0.3
		ask.Text = string.format("IT'S %s!   %s", landed, won and "YOU KICK OFF!" or "THEY KICK OFF") -- short: it sits on GPT's plate
		ask.TextColor3 = won and THEME.good or THEME.text
		local waited = 0
		while not skipping and waited < 1.4 * quick do
			waited += task.wait()
		end
		f:Destroy()
		if sheet then sheet:Destroy() end
		controls.ZIndex, controls.BackgroundTransparency = controlsZ, controlsClear
		if PHONE then phoneHud.setBlocked(false) end
		return won and "home" or "away"
	end

	--------------------------------------------------------
	-- QUICK CHOICE: one of your team's moments (free kick, corner, counter...).
	-- Two or three big buttons with the numbers that help you pick; no pick in
	-- MATCH_PACE.choice seconds = the safe default (the last button). The server
	-- works out what happens: this only says which button you pressed.
	--------------------------------------------------------
	local function yourChoice(info)
		if skipping or not info.options then
			return nil
		end
		local secs = speed.choice or 6
		local options = info.options
		-- THE SAME CARDS AS THE HOME SCREEN (Mark, 24 Dec: "this needs the new menu update"): two or three sticker cards held out over
		-- the bottom of the pitch, a picture of the move on each. No box round them: the corner / free kick shows behind.
		local n = #options
		local kw, kh = PHONE and 132 or 214, PHONE and 146 or 250
		local apart = PHONE and 14 or 26
		local cw = math.min(W - pad * 2, n * kw + (n - 1) * apart + (PHONE and 40 or 90))
		local headH, subH = PHONE and 28 or 52, PHONE and 18 or 26
		local ch = headH + subH + kh + (PHONE and 22 or 40)
		local card = box(content, math.floor((W - cw) / 2), midY + math.max(0, midH - ch), cw, ch, THEME.panel, "YourChoice")
		card.BackgroundTransparency = 1
		card.ZIndex = 50
		local function lined(t, thick)
			local o = Instance.new("UIStroke")
			o.Color = Color3.fromRGB(8, 14, 30)
			o.Thickness = thick
			o.Parent = t
			return t
		end
		lined(text(card, info.title or "YOUR CALL!", 0, 0, cw, headH, PHONE and 26 or 46, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center), PHONE and 3 or 5)
		if info.choice == "corner" then screens.cellPic(card, "ev-corner", 0, PHONE and -12 or -20, headH + subH + (PHONE and 8 or 14), headH + subH + (PHONE and 8 or 14), "CornerPicture") end
		local defaultLabel = options[#options].label
		for _, o in ipairs(options) do
			if o.key == info.default then
				defaultLabel = o.label
			end
		end
		local sub = lined(text(card, string.format("Pick a card!  No pick = %s", defaultLabel), 0, headH, cw, subH,
			PHONE and 13 or 19, Color3.new(1, 1, 1), Enum.Font.GothamBold, Enum.TextXAlignment.Center), 2)
		sub.Name = "Sub"
		local picked
		local buttons = {}
		-- GPT's quick-choice diagrams (art/match-decisions, choices/<key>.png): the picture on each card
		local CHOICE_ART = screens.CHOICE_ART
		local COLOURS = { Color3.fromRGB(24, 130, 170), Color3.fromRGB(232, 120, 34), Color3.fromRGB(40, 150, 84) }
		for i, o in ipairs(options) do
			local at = i - (n + 1) / 2 -- where in the hand: -1, 0, 1
			local b = screens.handCard("Choice" .. o.key, math.floor(cw / 2 + at * (kw + apart)),
				headH + subH + math.floor(kh / 2) + (PHONE and 6 or 12) + math.floor(math.abs(at) * (PHONE and 4 or 10)), kw, kh, at * (PHONE and 3 or 4), COLOURS[i] or COLOURS[1], card)
			local plateH = PHONE and 62 or 96
			local picH = kh - plateH
			local art = CHOICE_ART[o.key]
			if art then
				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.BackgroundTransparency = 1
				icon.Image = "rbxassetid://" .. art
				icon.ScaleType = Enum.ScaleType.Fit
				icon.AnchorPoint = Vector2.new(0.5, 0.5)
				icon.Position = UDim2.fromOffset(math.floor(kw / 2), math.floor(picH / 2))
				icon.Size = UDim2.fromOffset(picH - (PHONE and 10 or 20), picH - (PHONE and 10 or 20))
				icon.ZIndex = 2
				icon.Parent = b
			end
			local plate = box(b, 0, picH, kw, plateH, THEME.header, "Plate")
			corner(plate, PHONE and 10 or 16)
			box(plate, 0, 0, kw, math.floor(plateH / 2), THEME.header, "Square").ZIndex = 0 -- only the bottom corners are round
			local big = text(plate, o.label, 5, PHONE and 3 or 6, kw - 10, PHONE and 24 or 36, PHONE and 17 or 27, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			big.Name = "Label"
			big.ZIndex = 2
			big.TextScaled = true
			local fitT = Instance.new("UITextSizeConstraint")
			fitT.MaxTextSize = PHONE and 17 or 27
			fitT.Parent = big
			local hint = text(plate, o.hint or "", 5, PHONE and 28 or 43, kw - 10, plateH - (PHONE and 31 or 48), PHONE and 11 or 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			hint.Name = "Hint"
			hint.ZIndex = 2
			hint.TextYAlignment = Enum.TextYAlignment.Top
			b.Activated:Connect(function()
				picked = picked or o.key
			end)
			buttons[o.key] = b
		end
		sounds.on("choice")
		if PHONE then phoneHud.setBlocked(true) cap.Visible = false end -- (the cards sit where the commentary line is)
		local started = os.clock()
		while not picked and not skipping and os.clock() - started < secs do
			task.wait(0.05)
		end
		if picked and buttons[picked] then
			for key, b in pairs(buttons) do -- the one you picked stays up; the others go
				b.Active = false
				b.Visible = key == picked
			end
			task.wait(0.35)
		end
		card:Destroy()
		if PHONE then phoneHud.setBlocked(false) cap.Visible = true end
		return picked and { choice = picked } or nil
	end

	-- THE MATCH POP-UPS, ONE SET (Mark, 25 Dec: "look at them again as one set"). Every kind is laid out the same: the
	-- headline drops in at the top, clear of the score box, with the names on a coloured plate under it; the sticker card
	-- (or the hand with the card) sits on a glow of the same colour. 3D: that's in the bottom right corner, so what's
	-- happening on the pitch can still be seen. Flat view: it fills the pitch. The looks are in screens.POPUP_ART.
	-- ev.kind:
	--   "card"    BOOKED! / SENT OFF!: the hand with the card; flat view: his sticker and the referee too (in 3D he's on the
	--             pitch). A second yellow turns red. A red dims his sticker.
	--   "injury"  INJURED!: his card, wobbling (limping).
	--   "sub"     SUBSTITUTION: OFF (dimmed) and ON; ev.more = the other changes made at the same time, listed under the plate.
	--   "penalty" the taker and their keeper.  "freekick" "hattrick" "late" "save" "offside" "dive": one card.
	--   "halftime" "fulltime": the referee and the score, no card.
	-- GPT's referees (28 Dec, Data.SHEETS): the flat view's card, offside, half and full time are his picture; he stands beside the
	-- sticker for a free kick, a penalty and a sub. Until the sheet is uploaded it's all as it was.
	-- Tap it to close. Reduced Motion: nothing moves.
	local function cardPopup(ev, secs)
		local calm = GuiService.ReducedMotionEnabled
		local kind = ev.kind or "card"
		local red, second = ev.card == "red", ev.second == true
		local ART = screens.POPUP_ART
		local look = kind == "card" and ((red and not second) and ART.red or ART.yellow) or ART[kind] or ART.yellow
		local live = in3D()
		local other = ev.side == "home" and "away" or "home"
		local pop = Instance.new("Frame")
		pop.Name = kind == "card" and "CardPopup" or "MomentPopup"
		pop:SetAttribute("Kind", kind)
		pop.BackgroundTransparency = 1
		pop.Position = UDim2.fromOffset(pad, midY)
		pop.Size = UDim2.fromOffset(live and sceneW or pitchW, midH)
		pop.ClipsDescendants = true
		pop.ZIndex = 49 -- over the pitch (Sibling layering), under a quick-choice card (50)
		pop.Parent = content
		local full = pop.Size.X.Offset
		local closed = false
		local function part(name, x, y, w, h) -- the two bits that can be tapped; the pitch between them can't
			local b = Instance.new("TextButton")
			b.Name = name
			b.Text = ""
			b.AutoButtonColor = false
			b.BackgroundTransparency = 1
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromOffset(math.floor(x + w / 2), math.floor(y + h / 2))
			b.Size = UDim2.fromOffset(math.floor(w), math.floor(h))
			b.ZIndex = 30
			b.Parent = pop
			b.Activated:Connect(function() closed = true end)
			return b
		end
		local function img(on, name, image, x, y, w, h, z)
			local i = Instance.new("ImageLabel")
			i.Name = name
			i.BackgroundTransparency = 1
			i.Image = image
			i.ScaleType = Enum.ScaleType.Fit
			i.AnchorPoint = Vector2.new(0.5, 0.5)
			i.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
			i.Size = UDim2.fromOffset(math.floor(w), math.floor(h))
			i.ZIndex = z
			i.Parent = on
			return i
		end
		-- THE TOP: headline and name plate, right of the score box (flat view on a computer: under it, the pitch is narrow)
		local left, top = bug.x + bug.w + 8 - pad, 8
		if full - left < 200 or not (PHONE or live) then left, top = 6, bug.h + (bug.contest and 34 or 0) + 12 end
		local room = full - left - 6
		local headH = math.min(118, math.floor(midH * (PHONE and 0.22 or 0.24)))
		local plateH = PHONE and 26 or 36
		local lines = {}
		for _, s in ipairs(ev.more or {}) do table.insert(lines, string.format("OFF %s  ▶  ON %s", s.off or "?", s.on or "?")) end
		local lineH = PHONE and 18 or 24
		local topH = headH + 3 + plateH + (#lines > 0 and #lines * lineH + 10 or 0)
		local banner = part("Top", left, top, room, topH)
		banner.ZIndex = 45 -- over the card's glow
		local _, reword = screens.popHead(banner, look, room / 2, 0, room, headH)
		local who = ev.player or ev.who or ""
		if kind == "sub" then who = string.format("%s  ▶  %s", ev.off or "?", ev.on or "?") end
		if kind == "penalty" and ev.keeper then who = string.format("%s  v  %s", ev.who or "?", ev.keeper) end
		local plate = screens.popPlate(banner, who, room / 2, headH + 3, room - 8, plateH, look)
		plate.Visible = who ~= ""
		if #lines > 0 then
			local list = text(banner, table.concat(lines, "\n"), 0, 0, math.min(room - 8, PHONE and 380 or 520), #lines * lineH + 6, PHONE and 13 or 17, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			list.Name = "MoreSubs"
			list.AnchorPoint = Vector2.new(0.5, 0)
			list.Position = UDim2.fromOffset(math.floor(room / 2), headH + plateH + 7)
			list.BackgroundColor3 = THEME.header
			list.BackgroundTransparency = 0.1
			list.ZIndex = 34
			corner(list, 8)
		end
		-- THE CARD, on its glow
		local two = kind == "sub" or kind == "penalty" and ev.keeper ~= nil
		local pair = two or kind == "card" and not live
		local low = PHONE and capH + 12 or 4 -- (a phone's commentary line lies along the bottom of the pitch)
		local g = math.floor(math.min(midH - top - topH - low - 6, midH * (live and (PHONE and 0.52 or 0.5) or 0.68)))
		local cw = math.floor(g * 0.9 * 0.692)
		local gw = pair and cw * 2 + math.floor(g * 0.3) or math.floor(g * 1.1)
		local stage = part("Stage", live and full - gw - 4 or math.clamp(left + (room - gw) / 2, 0, math.max(0, full - gw)), midH - g - low, gw, g)
		local burst = img(stage, "Burst", look.burst, gw / 2, g / 2, g * (pair and 1.8 or 1.45), g * (pair and 1.8 or 1.45), 30)
		local function cardAt(name, side, x, tag, tagColour)
			local ch = math.floor(cw / 0.692)
			local holder = Instance.new("Frame")
			holder.Name = "Card"
			holder.BackgroundTransparency = 1
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Position = UDim2.fromOffset(math.floor(x), math.floor(g / 2))
			holder.Size = UDim2.fromOffset(cw, ch)
			holder.ZIndex = 32
			holder.Parent = stage
			local entry = name and name ~= "" and screens.matchStrip(findSticker(name, side), side)
			local okCard, card = false, nil
			if entry then okCard, card = pcall(makeCard, entry, false, UDim2.fromOffset(cw, ch)) end
			if okCard and card then card.Parent = holder end
			local shade = Instance.new("Frame")
			shade.Name = "Shade"
			shade.Size = UDim2.fromScale(1, 1)
			shade.BackgroundColor3 = Color3.new(0, 0, 0)
			shade.BackgroundTransparency = 1
			shade.BorderSizePixel = 0
			shade.ZIndex = 40
			shade.Parent = holder
			corner(shade, 6)
			if tag then
				local t = screens.popPlate(holder, tag, cw / 2, ch - math.floor(plateH * 0.8), cw, math.floor(plateH * 0.8), { colour = tagColour, ink = Color3.new(1, 1, 1) })
				t.Name = "Tag"
				t.ZIndex = 41
			end
			return holder, shade
		end
		local holder, shade, hand, puff, refView
		local handAt = UDim2.fromOffset(math.floor(gw / 2), math.floor(g / 2))
		local a, b = math.floor(gw / 2 - cw / 2 - g * 0.06), math.floor(gw / 2 + cw / 2 + g * 0.06)
		if kind == "sub" then
			holder, shade = cardAt(ev.off, ev.side, a, "OFF", THEME.bad)
			cardAt(ev.on, ev.side, b, "ON", Color3.fromRGB(22, 140, 74))
		elseif two then
			holder, shade = cardAt(ev.who, ev.side, a)
			cardAt(ev.keeper, other, b)
		elseif kind == "card" then
			local hs = math.floor(g * 0.95)
			if not live and Data.cell("ref-yellow") then
				holder, shade = cardAt(ev.who, ev.side, a)
				hs = math.floor(g * 0.98)
				handAt = UDim2.fromOffset(b, math.floor(g / 2))
			elseif not live then
				holder, shade = cardAt(ev.who, ev.side, a)
				-- the referee (GPT's Round 10 preview: black kit, white trim, dark brown hair, tan skin), raising the card
				refView = Instance.new("ViewportFrame")
				refView.Name = "Referee"
				refView.BackgroundTransparency = 1
				refView.AnchorPoint = Vector2.new(0.5, 0.5)
				refView.Position = UDim2.fromOffset(b, math.floor(g * 0.52))
				refView.Size = UDim2.fromOffset(math.floor(g * 0.66), math.floor(g * 0.96))
				refView.ZIndex = 33
				refView.Parent = stage
				hs = math.floor(g * 0.36)
				handAt = UDim2.fromOffset(math.floor(b + g * 0.2), math.floor(g * 0.2))
			end
			hand = img(stage, "Hand", look.hand, handAt.X.Offset, handAt.Y.Offset, hs, hs, 34)
			if not live then screens.cellOn(hand, (red and not second) and "ref-red" or "ref-yellow") end
		elseif (kind == "offside" or kind == "halftime" or kind == "fulltime") and Data.cell("ref-" .. kind) then
			screens.cellOn(img(stage, "RefereePicture", "", gw / 2, g / 2, g, g, 32), "ref-" .. kind)
		elseif kind == "offside" and Data.art("offside") ~= "" then
			img(stage, "OffsidePicture", Data.art("offside"), gw / 2, g / 2, g, g, 32)
		else
			holder, shade = cardAt(who, ev.side, gw / 2)
		end
		-- (and GPT's match events, #94: the physio by an injury, the referee waving a dive away, the keeper by your save)
		local helper = (kind == "sub" or kind == "penalty" or kind == "freekick") and "ref-" .. kind
			or (kind == "injury" or kind == "dive" or kind == "save") and "ev-" .. kind
		local beside = helper and Data.cell(helper)
			and screens.cellOn(img(stage, "RefereePicture", "", math.floor(g * (pair and -0.06 or kind == "freekick" and 0.1 or -0.04)), math.floor(g * 0.7), g * 0.6, g * 0.6, 42), helper)
		if not beside and (kind == "card" or kind == "penalty" or kind == "freekick") then
			puff = img(stage, "Whistle", "rbxassetid://129841313220438", math.floor(g * 0.2), math.floor(g * 0.2), g * 0.38, g * 0.38, 42)
			puff.ImageTransparency = 1
		end
		local scale = Instance.new("UIScale")
		scale.Scale = calm and 1 or 0.55
		scale.Parent = stage
		local k = math.clamp((secs or 2.5) / 3.5, 0.3, 1.2) -- GPT's times are for a 3.5 s red
		local function tween(o, t, props, style)
			if calm then for key, v in pairs(props) do o[key] = v end return end
			TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
		end
		local rest = banner.Position
		if not calm then
			burst.ImageTransparency = 1
			banner.Position = rest + UDim2.fromOffset(0, -(topH + top + 10))
			if hand then
				hand.Position = handAt + UDim2.fromOffset(0, math.floor(g * 0.3))
				hand.ImageTransparency = 1
			end
		end
		task.spawn(function()
			local t0 = os.clock()
			local function at(t) -- wait until t (GPT's seconds, scaled) after the start
				local wait = t * k - (os.clock() - t0)
				if wait > 0 then task.wait(wait) end
				return pop.Parent ~= nil and not closed
			end
			tween(banner, 0.4 * k, { Position = rest }, Enum.EasingStyle.Back)
			tween(scale, 0.41 * k, { Scale = 1 }, Enum.EasingStyle.Back)
			task.spawn(function()
				while pop.Parent and not calm do
					burst.Rotation = (burst.Rotation + 0.25) % 360
					if kind == "injury" and holder then holder.Rotation = math.sin(os.clock() * 3) * 4 end -- a slow limp, no flashing
					RunService.RenderStepped:Wait()
				end
			end)
			if not at(0.09) then return end
			tween(burst, 0.3 * k, { ImageTransparency = 0.05 })
			if kind == "sub" then
				if not at(0.6) then return end
				tween(shade, 0.5 * k, { BackgroundTransparency = 0.5 })
				return
			end
			if refView then
				-- he raises his arm from 0.39 to 0.89 (GPT's timing) and keeps it up
				local rv = refView
				task.spawn(function()
					local ref = { key = "REF|ref", player = { name = "REF", pos = "MID", look = "dark brown hair, tan skin, short" },
						club = { kit = { shirt = { 38, 40, 46 }, trim = { 240, 240, 240 }, shorts = { 16, 17, 22 } } } }
					local raise = { poses = {
						{ root = { 0, 0, 0 }, arms = { { 25, 0, -7 }, { -19, 0, 7 } }, legs = { { 0, 0, -3 }, { 0, 0, 3 } }, elbows = { -18, -18 }, knees = { 0, 0 }, lift = 0, t = 0.25 * k },
						{ root = { 0, 0, 0 }, arms = { { 25, 0, -7 }, { -170, 0, 12 } }, legs = { { 0, 0, -3 }, { 0, 0, 3 } }, elbows = { -18, -8 }, knees = { 0, 0 }, lift = 0, t = 0.56 * k },
					} }
					local okR, err = pcall(CardPlayer.celebrate, rv, ref, nil, raise,
						{ fast = calm, seconds = calm and 0.01 or 0.3 + 0.9 * k * 1.6, noTurf = true })
					if not okR then warn("[CardPopup referee] " .. tostring(err)) end
				end)
			end
			if hand then
				if refView and not at(0.39) then return end
				tween(hand, 0.5 * k, { Position = handAt, ImageTransparency = 0 }, Enum.EasingStyle.Back)
			end
			if puff then
				if not at(0.74) then return end
				puff.ImageTransparency = 0
				if not at(1.3) then return end
				tween(puff, 0.2, { ImageTransparency = 1 })
			end
			if kind ~= "card" then return end
			if second then -- the second yellow becomes a red
				if not at(1.6) then return end
				burst.Image = ART.red.burst
				if live or not screens.cellOn(hand, "ref-red") then hand.Image = ART.red.hand end
				reword(ART.red)
				plate.BackgroundColor3, plate.TextColor3 = ART.red.colour, ART.red.ink
				hand.Position = handAt + UDim2.fromOffset(0, math.floor(g * 0.06))
				tween(hand, 0.3 * k, { Position = handAt }, Enum.EasingStyle.Back)
			end
			if red and shade then
				if not at(2.3) then return end
				tween(shade, 0.6 * k, { BackgroundTransparency = 0.5 })
				tween(holder, 0.8 * k, { Rotation = -4 })
			end
		end)
		return pop, function() return closed end
	end

	-- How long a commentary line needs on screen: longer lines stay up longer (MATCH_PACE).
	-- The smaller "why" line under it counts for half.
	local lineSecs = 1.6 -- the line on screen now
	-- THE MATCH CLOCK (MATCH_PACE.half): counts match minutes in real time, speed.half seconds a half, from kick off.
	-- While mclock.stops > 0 (a choice, your shot or save, a goal, the SUBS panel, half time) it stands still.
	-- Minute n is shown once the clock reaches n; a long line takes time from the minutes after it.
	local mclock = { at = 0, stops = 0, conn = nil }
	function mclock.start()
		if mclock.conn then return end
		mclock.conn = game:GetService("RunService").Heartbeat:Connect(function(dt)
			if not content.Parent then
				mclock.conn:Disconnect()
				return
			end
			if mclock.stops <= 0 and not skipping then
				mclock.at += dt * 45 / (speed.half or 45)
			end
		end)
	end
	function mclock.stop() mclock.stops += 1 end
	-- the kick off of each half is seen (MATCH_PACE.kickOff seconds) before the first cut
	function mclock.kickOff(side)
		mclock.seen = os.clock() + (speed == MATCH_PACE.FAST and 0.6 or 1) * (speed.kickOff or MATCH_PACE.kickOff)
		if skipping or not (in3D() and scene and scene.kickOff) then return end
		local ok, err = pcall(scene.kickOff, side)
		if not ok then warn("[KickOff] " .. tostring(err)) end
	end
	function mclock.go() mclock.stops = math.max(0, mclock.stops - 1) end
	-- ask the server for more of the match. Against another player it answers when you're both ready (or he's made his
	-- shot, save or choice): after a moment the players stand still and the caption says who you're waiting for.
	function mclock.ask(remote, value)
		if not result.duel then return remote:InvokeServer(value) end
		local waiting, held = true, false
		mclock.stop()
		task.spawn(function()
			task.wait(0.8)
			if not waiting or not content.Parent or skipping or not result.duel then return end
			held = true
			dots.frozen = held
			if scene and scene.hold then pcall(scene.hold, true) end
			caption(result.duel.waiting or string.format("Waiting for %s...", result.duel.with), "The match goes on when you're both ready.", THEME.accent)
		end)
		local ok, out = pcall(function() return remote:InvokeServer(value) end)
		waiting = false
		if held then
			dots.frozen = false
			if scene and scene.hold then pcall(scene.hold, false) end
		end
		mclock.go()
		if not ok then error(out, 0) end
		return out
	end
	-- the referee for a moment at half time and full time (needs his picture; not on SKIP)
	function mclock.whistle(kind)
		if skipping or not content.Parent or not Data.cell("ref-" .. kind) then return end
		local pop, wasClosed = cardPopup({ kind = kind, side = "home", who = string.format("%s  %d - %d  %s", result.home, score.home, score.away, result.away) }, 1.5)
		local t0 = os.clock()
		while os.clock() - t0 < (speed == MATCH_PACE.FAST and 0.9 or 1.5) and not wasClosed() and not skipping and content.Parent do task.wait(0.05) end
		pop:Destroy()
	end
	-- GPT's match events (#94): a small picture in the bottom corner of the pitch, on that team's side, for a moment ("goal", "save",
	-- "miss", "tactic"). It holds nothing up and can't be tapped; under the cuts, over the play. Needs the sheet; not on SKIP.
	function mclock.sticker(name, side)
		if skipping or not content.Parent or not Data.cell("ev-" .. name) then return end
		if mclock.event then mclock.event:Destroy() end
		local calm, live = GuiService.ReducedMotionEnabled, in3D()
		local s = math.floor(math.min(midH * (PHONE and 0.34 or 0.3), 190))
		local w = live and sceneW or pitchW
		local x, y = side == "home" and pad + 8 or pad + w - s - 8, midY + midH - s - (PHONE and capH + 14 or 8)
		local i = screens.cellPic(content, "ev-" .. name, x, y, s, s, "EventPicture")
		i.ZIndex = 5
		mclock.event = i
		if not calm then
			i.Position = UDim2.fromOffset(x, y + math.floor(s * 0.4))
			i.ImageTransparency = 1
			TweenService:Create(i, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(x, y), ImageTransparency = 0 }):Play()
		end
		task.delay(speed == MATCH_PACE.FAST and 1.1 or 2, function()
			if mclock.event == i then mclock.event = nil end
			i:Destroy()
		end)
	end
	local function readTime(words, why)
		local letters = #(words or "") + #(why or "") / 2
		return math.clamp(speed.lineBase + speed.perLetter * letters, speed.lineMin, speed.lineMax)
	end
	-- Hold the picture for a bit, so there's time to read it. FAST and SKIP cut it short.
	-- kind "line" = the line on screen now (lineSecs), or a MATCH_PACE name (goal, afterGoal).
	local function hold(kind, part)
		local waited = 0
		while not skipping and waited < (kind == "line" and lineSecs or speed[kind]) * (part or 1) do
			waited += task.wait()
		end
	end
	-- Wait until the line shown at shownAt has been up long enough (time spent on the
	-- 3D shot counts: the caption is up while it plays)
	local function holdSince(shownAt)
		while not skipping and os.clock() - shownAt < lineSecs do
			task.wait()
		end
	end

	-- group the events and possession spells by minute
	local byMinute, attacksByMinute = {}, {}
	for _, ev in ipairs(result.events) do
		byMinute[ev.minute] = byMinute[ev.minute] or {}
		table.insert(byMinute[ev.minute], ev)
	end
	for _, a in ipairs(result.attacks or {}) do
		attacksByMinute[a.minute] = attacksByMinute[a.minute] or {}
		table.insert(attacksByMinute[a.minute], a.side)
	end

	local function regroup(r)
		r.subs3D = dots.subs3D -- subs so far, for a 3D view built later (swapDot)
		r.reds3D = dots.reds3D -- and the men sent off
		r.hurt3D = dots.hurt3D -- and the injured (they limp)
		byMinute, attacksByMinute = {}, {}
		for _, ev in ipairs(r.events) do
			byMinute[ev.minute] = byMinute[ev.minute] or {}
			table.insert(byMinute[ev.minute], ev)
		end
		for _, a in ipairs(r.attacks or {}) do
			attacksByMinute[a.minute] = attacksByMinute[a.minute] or {}
			table.insert(attacksByMinute[a.minute], a.side)
		end
	end
	local function swapDot(side, off, on)
		local man = off and dots[side][off]
		if man and on then
			dots[side][off] = nil
			dots[side][on] = man
			man.name = on
		end
		-- the 3D men too (MatchDay scene.sub), now and for a 3D view built later (MatchDay.start reads
		-- result.subs3D; regroup carries the list onto each new result from the server)
		if off and on then
			local entry = findSticker(on, side)
			local look = entry and entry.player and entry.player.look or nil
			dots.subs3D = dots.subs3D or {}
			table.insert(dots.subs3D, { side, off, on, look })
			result.subs3D = dots.subs3D
			if scene and scene.sub then
				pcall(scene.sub, side, off, on, look)
			end
		end
	end

	local clubNames = { home = result.home, away = result.away }
	local stripes = { home = homeColor, away = awayColor }
	local STEP_HEAD = { win = "WINS THE BALL", pass = "THE PASS", duel = "CHANCE!" }

	-- Different kinds of attack, so no two look the same. Each says where the ball
	-- is won, where the pass comes from, and where the shot is taken.
	local route, lastKind = nil, nil
	local function newRoute()
		local kinds = { "left wing", "right wing", "middle", "long shot", "counter", "cut back" }
		local kind
		repeat
			kind = kinds[math.random(#kinds)]
		until kind ~= lastKind
		lastKind = kind
		local r = math.random
		local wide = r() < 0.5 and 0.1 + r() * 0.08 or 0.82 + r() * 0.08
		if kind == "left wing" or kind == "right wing" then
			local y = kind == "left wing" and 0.08 + r() * 0.1 or 0.82 + r() * 0.1
			route = { winX = 0.35 + r() * 0.2, winY = 0.3 + r() * 0.4, passX = 0.76 + r() * 0.12, passY = y, shotX = 0.85 + r() * 0.05, shotY = 0.38 + r() * 0.24, high = true }
		elseif kind == "middle" then
			route = { winX = 0.4 + r() * 0.15, winY = 0.25 + r() * 0.5, passX = 0.58 + r() * 0.12, passY = 0.3 + r() * 0.4, shotX = 0.78 + r() * 0.08, shotY = 0.35 + r() * 0.3 }
		elseif kind == "long shot" then
			route = { winX = 0.45 + r() * 0.15, winY = 0.2 + r() * 0.6, passX = 0.56 + r() * 0.1, passY = 0.2 + r() * 0.6, shotX = 0.66 + r() * 0.07, shotY = 0.28 + r() * 0.44 }
		elseif kind == "counter" then
			route = { winX = 0.16 + r() * 0.12, winY = 0.2 + r() * 0.6, passX = 0.34 + r() * 0.12, passY = 0.2 + r() * 0.6, shotX = 0.76 + r() * 0.1, shotY = 0.3 + r() * 0.4, high = true }
		else -- cut back from the goal line
			route = { winX = 0.5 + r() * 0.12, winY = wide, passX = 0.93, passY = wide, shotX = 0.8 + r() * 0.06, shotY = 0.4 + r() * 0.2 }
		end
	end

	-- One step of the build-up. shooter is who it's heading for.
	local function actOut(ev, shooter)
		local side = ev.side
		local who, against = dots[side][ev.who or ""], dots[otherSide(side)][ev.against or ""]
		if not who then
			hold("line")
			return
		end
		scripted = true
		if ev.step == "win" then
			newRoute()
			letGo()
			if against then
				-- the other lot have it, until...
				if carrier ~= against then
					passTo(against, 0.3)
				end
				runTo(against, 1 - route.winX, route.winY)
				runTo(who, route.winX - 0.02, route.winY, true)
				hold("line", 0.45)
			end
			give(who)
			if against then
				against.toX = nil
			end
			runTo(who, route.winX + 0.07, route.winY + (math.random() - 0.5) * 0.2)
			runTo(shooter, route.shotX - 0.15, route.shotY)
			hold("line", 0.55)
		elseif ev.step == "duel" then
			if not route then
				newRoute()
			end
			local dodge = math.random() < 0.5 and -0.13 or 0.13
			if carrier ~= who then
				runTo(who, route.shotX - 0.03, route.shotY, true)
				passTo(who, 0.4, route.high)
			end
			runTo(against, 1 - route.shotX - 0.04, route.shotY, true)
			-- a couple of team-mates pile forward with him
			for _ = 1, 2 do
				local mate = someoneFrom(side, who)
				if mate and mate.line ~= "DEF" then
					runTo(mate, route.shotX + (math.random() - 0.6) * 0.12, 0.2 + math.random() * 0.6)
				end
			end
			hold("line", 0.5)
			runTo(who, route.shotX + 0.04, route.shotY + dodge, true) -- round the defender
			hold("line", 0.5)
		else -- the pass
			if not route or ev.fresh then
				newRoute()
				letGo()
			end
			-- sometimes it goes through somebody else on the way
			if math.random() < 0.45 then
				local mate = someoneFrom(side, who)
				if mate and mate ~= shooter then
					passTo(mate, 0.25)
					hold("line", 0.25)
				end
			end
			runTo(who, route.passX, route.passY, true)
			runTo(shooter, route.shotX - 0.05, route.shotY, true)
			passTo(who, 0.35)
			hold("line", 0.6)
			if shooter and shooter ~= who then
				passTo(shooter, 0.5, route.high)
			end
			hold("line", 0.35)
		end
	end

	-- What the shot looks like
	-- COMMENTARY MATCHES THE PLAY (Mark, 20 Dec: "the game play doesn't match the commentary"): while the shot is
	-- being played out only "X shoots..." shows; the result ("...saved by Y!") comes after the ball gets there.
	MATCH_PACE.leadLine = function(ev, headed)
		if headed and ev.who then return ev.who .. " gets his head to it..." end
		if MATCH_PACE.crossed(ev) then return ev.who .. " gets on the end of it..." end
		local t = tostring(ev.text or "")
		local cut = string.find(t, "...", 1, true)
		if cut and cut > 3 then return string.sub(t, 1, cut + 2) end
		return (ev.who and (ev.who .. " shoots...")) or "A shot..."
	end
	-- the shot straight off your corner or free kick cross
	MATCH_PACE.crossed = function(ev)
		return ev ~= nil and ev.step == nil and ev.who ~= nil and in3D() and not ev.yours
			and (ev.call == "NEAR" or ev.call == "FAR" or ev.call == "CROSS")
	end
	-- before he hits it (Mark, 22 Dec: "make sure the action moves with the animations"); never says how it ends
	MATCH_PACE.runLine = function(ev)
		return ev.who and ("Here comes " .. ev.who .. "...") or "Here they come..."
	end
	local function actShot(ev)
		local side = ev.side
		local keeper = keeperFor(otherSide(side))
		local corner_ = math.random() < 0.5 and -1 or 1
		local y
		scripted = true
		if ev.kind == "goal" then
			y = 0.5 + corner_ * (0.03 + math.random() * 0.07)
			runTo(keeper, 0.03, 0.5 - corner_ * 0.06, true) -- wrong way!
			shoot(side, 1, y, 0.28)
		elseif ev.kind == "save" then
			y = 0.5 + corner_ * math.random() * 0.1
			runTo(keeper, 0.045, y, true)
			shoot(side, 0.95, y, 0.32)
		elseif string.find(ev.text, "post") then
			shoot(side, 0.985, 0.5 + corner_ * 0.14, 0.3)
		else
			shoot(side, 1.02, 0.5 + corner_ * (0.2 + math.random() * 0.16), 0.4, true)
		end
	end

	-- Things to say when nobody gets a shot in
	local QUIET = {
		"%s knocks it about, but %s wins it back.",
		"%s looks for a pass. %s reads it.",
		"%s runs into traffic and %s nicks it.",
		"%s tries a long ball. %s heads it clear.",
		"%s takes one touch too many. %s pounces!",
		"%s is crowded out by %s.",
		"%s drives forward, but %s stands firm.",
		"%s overhits the cross. %s mops up.",
		"%s tries a cheeky flick. %s isn't fooled.",
		"%s wants a free kick after a bump from %s. Nothing given!",
	}
	local lastQuiet = 0
	local quietMan, quietRival = nil, nil

	local function matchEffects(goal)
		if skipping or result.watch or not Data.LOOKS.matchEffects then return end
		local passes = manager.shop and manager.shop.passes
		local ok, err = pcall(Data.LOOKS.matchEffects, content, pad, midY, in3D() and sceneW or pitchW,
			midH, homeColor, goal, passes and passes.fireworks)
		if not ok then warn("[Match effects] " .. tostring(err)) end
	end
	local function showGoal(ev, minute)
		local mine = ev.side == "home"
		if not skipping then
			if not in3D() and not ev.yours then
				spotlight("SHOT!", ev.who, ev.side)
				caption(MATCH_PACE.leadLine(ev), nil, nil, stripes[ev.side])
			end
			actShot(ev)
			task.wait(0.55) -- see it hit the net first
			if mine then matchEffects(true) end
			spotlight("GOAL!", ev.who, ev.side, mine and THEME.good or THEME.bad)
			caption(ev.text, ev.why, mine and THEME.good or THEME.bad, stripes[ev.side])
			if mine and in3D() then mclock.sticker("goal", "home") end -- (the flat view has the goal card)
			-- off to the corner flag, with the lads chasing him
			local hero = dots[ev.side][ev.who or ""]
			local flag = math.random() < 0.5 and 0.08 or 0.92
			runTo(hero, 0.95, flag, true)
			for _ = 1, 4 do
				local mate = someoneFrom(ev.side, hero)
				runTo(mate, 0.88 + math.random() * 0.06, flag + (flag < 0.5 and 1 or -1) * math.random() * 0.15, true)
			end
		end
		score[ev.side] += 1
		st[ev.side].shots += 1
		st[ev.side].onTarget += 1
		scoreT.Text = score.home .. " - " .. score.away
		if ev.who then
			table.insert(scorers[ev.side], { name = ev.who, minute = minute })
			updateScorers(ev.side)
		end
		updateStats()
		if skipping then
			return
		end
		scorePop.Scale = 1.5
		TweenService:Create(scorePop, TweenInfo.new(0.8, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		sounds.on("goal", { mine = mine }) -- the home end roars; theirs: a groan and the away end's smaller cheer
		-- FLAT VIEW GOAL CARD (branch match-view): the 3D view has the scorer's celebration; the flat pitch
		-- gets his sticker card, GOAL! and the score at the side, away from the end where the dots celebrate.
		-- Soft: it slides in and out (just appears and goes with Reduced Motion), no flashing; gone after
		-- 2.5 s (FAST 1.2 s) or a tap. SKIP: never shown (or cut at once).
		if not in3D() and not ev.celebPopped then
			(function()
				local calm = GuiService.ReducedMotionEnabled
				local h = math.floor(midH * 0.86)
				-- GPT's round 7 goal frame (420x560: card window 70,32 280x420; score bar 60,472 300x58) and GOAL! burst
				local art = mine and { "rbxassetid://81467814879963", "rbxassetid://90953534502430" } or { "rbxassetid://70810883263398", "rbxassetid://127889412841660" }
				local w = math.floor(h * 0.75)
				local left = ev.side == "home" -- you attack right, so your lads celebrate on the right
				local y = math.floor((midH - h) / 2)
				local to = UDim2.fromOffset(left and 10 or pitchW - w - 10, y)
				local from = UDim2.fromOffset(left and -w - 12 or pitchW + 12, y)
				local panel = Instance.new("TextButton")
				panel.Name = "FlatGoalCard"
				panel.Text = ""
				panel.AutoButtonColor = false
				panel.BackgroundTransparency = 1
				panel.BorderSizePixel = 0
				panel.Size = UDim2.fromOffset(w, h)
				panel.Position = calm and to or from
				panel.ZIndex = 8
				panel.Parent = pitch
				local frame = picture(panel, art[1], 0, 0, w, h, "GoalFrame")
				frame.ScaleType = Enum.ScaleType.Stretch
				frame.ZIndex = 8
				local winW, winH = w * 280 / 420, h * 420 / 560
				local cardW = math.floor(math.min(winW, winH * 0.692))
				local cardH = math.floor(cardW / 0.692)
				local top = math.floor(h * 32 / 560 + (winH - cardH) / 2)
				local entry = ev.who and screens.matchStrip(findSticker(ev.who, ev.side), ev.side)
				local burst = picture(panel, art[2], math.floor(w * 0.02), math.floor(h * 0.66 - w * 0.24), math.floor(w * 0.96), math.floor(w * 0.48), "GoalBurst")
				burst.ZIndex = 10
				if entry then
					local holder = box(panel, math.floor((w - cardW) / 2), top, cardW, cardH, nil, "Scorer")
					holder.BackgroundTransparency = 1
					holder.ZIndex = 9
					local okCard, card = pcall(makeCard, entry, false, UDim2.fromOffset(cardW, cardH))
					if okCard and card then
						card.Parent = holder
					end
				end
				local ty = math.floor(h * 474 / 560) -- in the frame's score bar (the burst says GOAL!)
				local room = math.floor(h * 54 / 560)
				local rows = {
					{ "GOAL!", 0.46, ev.side == "home" and THEME.accent or Color3.fromRGB(255, 120, 120), PHONE and 24 or 40 },
					{ string.format("%s  %d'", ev.who or clubNames[ev.side], minute), 0.27, THEME.text, PHONE and 12 or 18 },
					{ string.format("%d - %d", score.home, score.away), 0.27, THEME.accent, PHONE and 14 or 22 },
				}
				rows[1][2], rows[2][2], rows[3][2] = 0, 0.5, 0.5
				for i, r in ipairs(rows) do
					local rh = math.floor(room * r[2])
					if rh < 1 then continue end
					local t = text(panel, r[1], math.floor(w * 66 / 420), ty, math.floor(w * 288 / 420), rh, r[4], r[3], Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					t.Name = i == 1 and "GoalWords" or i == 2 and "GoalScorer" or "GoalScore"
					t.TextWrapped = false
					t.TextScaled = true
					t.ZIndex = 9
					local cap = Instance.new("UITextSizeConstraint")
					cap.MaxTextSize = r[4]
					cap.MinTextSize = 8
					cap.Parent = t
					ty += rh
				end
				local done = false
				panel.Activated:Connect(function()
					done = true
				end)
				if not calm then
					TweenService:Create(panel, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = to }):Play()
				end
				local secs = speed == MATCH_PACE.FAST and 1.2 or 2.5
				local shownAt = os.clock()
				while not done and not skipping and content.Parent and os.clock() - shownAt < secs do
					task.wait()
				end
				if not calm and not skipping and content.Parent then
					TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = from }):Play()
					task.wait(0.25)
				end
				panel:Destroy()
			end)()
		end
		local f = bigMoment(content, W, controlsY - 4, {
			title = mine and "GOAL!" or "THEY SCORE",
			color = mine and THEME.accent or Color3.fromRGB(255, 120, 120),
			flash = mine and Color3.fromRGB(255, 240, 170) or THEME.bad,
			party = mine and { homeColor, rgb(myClub.kit.trim), Color3.new(1, 1, 1), THEME.good } or nil,
			entry = ev.who and screens.matchStrip(findSticker(ev.who, ev.side), ev.side),
			lines = {
				{ string.format("%s  %d'", ev.who or clubNames[ev.side], minute), PHONE and 22 or 36 },
				{ string.format("%s %d - %d %s", result.home, score.home, score.away, result.away), PHONE and 16 or 26, THEME.accent },
				{ ev.why or "", PHONE and 14 or 20, THEME.dim },
			},
		})
		hold("goal")
		f:Destroy()
		lineUp()
		route = nil
		hold("afterGoal")
		playOn(otherSide(ev.side)) -- they kick off again
	end

	-- HALF TIME (GPT's): change your style and bring on up to three fresh subs.
	-- It covers everything between the scoreboard and the buttons.
	-- Half time, or the SUBS button: change style and make subs. Changes already
	-- waiting (queued) start the list. midMatch: back to the match when you're done.
	local function teamTalk(midMatch)
		local changes = { style = (queued and queued.style) or (result.styles and result.styles.home) or "NEUTRAL", subs = {} }
		for _, sub in ipairs(queued and queued.subs or {}) do
			table.insert(changes.subs, sub)
		end
		queued = nil
		local subsLeft = (result.maxSubs or 3) - (result.subsUsed or 0)
		local touched = false
		local offSlot -- the player you've picked to come off
		local PW, PH = W - pad * 2, controlsY - gap - midY
		local px, py = pad, midY
		-- GPT's half-time dressing room round the panel: half time only, and not on
		-- phones (the subs lists need all the room there)
		local room
		if not midMatch and not PHONE then
			room = scenePlate(content, "halftime", 8, pad, midY, PW, PH)
			corner(room, 10)
			local ix, iy = math.floor(PW * 0.08), math.floor(PH * 0.06)
			px, py, PW, PH = px + ix, py + iy, PW - ix * 2, PH - iy * 2
		end
		-- LATEST SCORES: under the panel on a computer, beside 2ND HALF on a phone (that row is empty at half time)
		local latest = not midMatch and result.scores or nil
		if latest and not PHONE then PH = PH - 50 end
		local panel = box(content, px, py, PW, PH, THEME.panel, "HalfTime")
		panel.ZIndex = 9
		corner(panel, 10)
		if room then
			-- the panel's own title has the score; the scoreboard would show half behind it
			local strip = content:FindFirstChild("Contest")
			board.Visible = false
			if strip then strip.Visible = false end
			panel.Destroying:Connect(function()
				room:Destroy()
				board.Visible = true
				if strip then strip.Visible = true end
			end)
		end
		if latest then
			local okS, made = pcall(function()
				if PHONE then return screens.scoreStrip(goB.Parent, latest, 0, 0, goB.Position.X.Offset - 8, goB.Size.Y.Offset) end
				return screens.scoreStrip(content, latest, px, py + PH + 6, PW, 44)
			end)
			if not okS then warn("[Scores] " .. tostring(made)) end
			latest = okS and made or nil
		end
		local rowH, size = PHONE and 34 or 27, PHONE and 15 or 14
		-- HALF-TIME COACH: half time opens on the coach's picture; MAKE SUBS → for the lists
		local view = (not midMatch and result.coach and screens.coachBoard) and "coach" or "subs"
		local draw
		local function coachView()
			local gap2 = PHONE and 132 or 160
			local board = screens.coachBoard(panel, result.coach, 8, 44, PW - 16, PH - 52, changes.style, function(name)
				touched = true
				changes.style = name
				draw()
			end, gap2 + 6)
			local top, tH = board:GetAttribute("TipsTop"), board:GetAttribute("TipsH")
			local go = btn(panel, "MAKE SUBS →", PW - 8 - gap2, 44 + top, gap2, tH, THEME.panel2, PHONE and 14 or 16)
			go.Name = "HTSubs"
			go.MouseButton1Click:Connect(function()
				touched = true
				view = "subs"
				draw()
			end)
		end
		draw = function()
			panel:ClearAllChildren()
			-- the subs board picture as the panel's header (the score stays live words beside it)
			local hx = PHONE and math.max(10, bug.x - px) or 10 -- clear of Roblox's own buttons on a phone
			local styleW = PHONE and 112 or 120
			local head = text(panel, string.format(midMatch and "CHANGES   %d - %d" or "HALF TIME   %d - %d", score.home, score.away), screens.mdsPic(panel, "subs", "board", hx, 3, PHONE and 30 or 34, PHONE and 30 or 34, "SubsBoard") and hx + (PHONE and 36 or 42) or hx + 6, 4, PHONE and PW - 3 * (styleW + 8) - 8 - hx - 36 or 360, PHONE and 32 or 34, PHONE and 20 or 26, THEME.accent, Enum.Font.GothamBlack)
			if PHONE then
				head.TextWrapped, head.TextScaled = false, true
				local cap = Instance.new("UITextSizeConstraint")
				cap.MaxTextSize = 20
				cap.Parent = head
			end
			for n, name in ipairs(Data.STYLES) do
				local on = name == changes.style
				local b = btn(panel, name, PW - 3 * (styleW + 8) - 4 + (n - 1) * (styleW + 8), 4, styleW, PHONE and 34 or 34, on and STYLE_COLOURS[name] or THEME.panel2, 15, on and THEME.header or THEME.text)
				b.Name = "HT" .. name
				screens.btnIcon(b, "controls", string.lower(name))
				b.MouseButton1Click:Connect(function()
					touched = true
					changes.style = name
					draw()
				end)
			end
			if view == "coach" then
				coachView()
				return
			end
			if not midMatch and result.coach and screens.coachBoard then
				local back = btn(panel, "← COACH", PW - 112, 40, 100, 24, THEME.panel2, 13)
				back.Name = "HTCoach"
				back.MouseButton1Click:Connect(function()
					touched = true
					view = "coach"
					draw()
				end)
			end
			-- your team: tap a man to take him off
			local left = #changes.subs < subsLeft
			text(panel, left and (offSlot and "Now pick who comes on →" or string.format("Tap a player to take him off (%d subs left)", subsLeft - #changes.subs)) or "No subs left",
				PHONE and 12 or hx + 6, 40, PHONE and PW / 2 - 20 or PW / 2 - hx, 24, size, THEME.dim, Enum.Font.GothamBold)
			local coming = {}
			for _, sub in ipairs(changes.subs) do
				coming[sub.slot] = sub
			end
			local mine = scroller(panel, 8, 66, PW / 2 - 12, PH - 72)
			mine.Name = "Team"
			for i, x in ipairs(result.homeXI or {}) do
				local row = btn(mine, "", 0, 0, PW / 2 - 26, rowH, offSlot == i and THEME.accent or (i % 2 == 0 and THEME.rowA or THEME.rowB), 14)
				row.Name = "Off" .. i
				row.LayoutOrder = i
				local swap = coming[i]
				local fit = x.energy or x.fit or 100
				text(row, x.role or "", 8, 0, 40, rowH, size, THEME.accent, Enum.Font.GothamBlack)
				local who = text(row, swap and ("↑ " .. swap.name .. "   ↓ " .. x.name) or ((x.hurt and "✚ " or "") .. x.name .. (x.card == "yellow" and "  ■" or "")), 50, 0, PW / 2 - 180, rowH, size,
					swap and THEME.good or (x.hurt or x.card == "red") and THEME.bad or THEME.text, Enum.Font.GothamBold)
				who.TextWrapped = false
				who.TextTruncate = Enum.TextTruncate.AtEnd
				if x.card == "yellow" and not swap then -- the booked mark in yellow (it came out white)
					who.RichText = true
					who.Text = (x.hurt and "✚ " or "") .. x.name:gsub("&", "&amp;"):gsub("<", "&lt;") .. '  <font color="#FFD23C">■</font>'
				end
				if swap then
					text(row, "UNDO", PW / 2 - 136, 0, 104, rowH, 13, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
				elseif x.card == "red" then
					text(row, "SENT OFF", PW / 2 - 136, 0, 104, rowH, 13, THEME.bad, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				else
					text(row, x.hurt and "INJURED" or ((x.energy and "LEGS " or "FIT ") .. fit .. "%"), PW / 2 - 136, 0, 104, rowH, 13, x.hurt and THEME.bad or fitColour(fit), Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				end
				row.MouseButton1Click:Connect(function()
					if swap then -- changed your mind (or tapped the wrong man): tap him again and the sub is off
						for k, sub in ipairs(changes.subs) do
							if sub == swap then table.remove(changes.subs, k) break end
						end
						touched, offSlot = true, nil
						draw()
						return
					end
					if not left or x.card == "red" then return end -- nobody can replace a man sent off
					touched = true
					offSlot = (offSlot ~= i) and i or nil
					draw()
				end)
			end
			-- the bench: tap to bring him on
			local wanted = offSlot and result.homeXI[offSlot].role
			text(panel, wanted and ("SUBS: best " .. wanted .. "s first") or "SUBS", PW / 2 + 6, 40, PW / 2 - 20, 24, size, THEME.dim, Enum.Font.GothamBold)
			local used = {}
			for _, sub in ipairs(changes.subs) do
				used[sub.key] = true
			end
			local bench = {}
			for _, b in ipairs(result.bench or {}) do
				if not used[b.key] then
					table.insert(bench, b)
				end
			end
			table.sort(bench, function(a, b)
				local fa, fb = a.role == wanted, b.role == wanted
				if fa ~= fb then
					return fa
				end
				return a.ovr * (0.82 + 0.18 * math.min(1, a.fit / 60)) > b.ovr * (0.82 + 0.18 * math.min(1, b.fit / 60))
			end)
			local list = scroller(panel, PW / 2 + 6, 66, PW / 2 - 18, PH - 72)
			list.Name = "Bench"
			for n, b in ipairs(bench) do
				local r = btn(list, "", 0, 0, PW / 2 - 32, rowH, n % 2 == 0 and THEME.rowA or THEME.rowB, 14)
				r.Name = "On" .. n
				r.LayoutOrder = n
				text(r, b.role, 8, 0, 40, rowH, size, b.role == wanted and THEME.good or THEME.accent, Enum.Font.GothamBlack)
				local who = text(r, b.name, 50, 0, PW / 2 - 210, rowH, size, THEME.text, Enum.Font.GothamBold)
				who.TextWrapped = false
				who.TextTruncate = Enum.TextTruncate.AtEnd
				text(r, string.format("%d   FIT %d%%", b.ovr, b.fit), PW / 2 - 170, 0, 130, rowH, 13, fitColour(b.fit), Enum.Font.GothamBold, Enum.TextXAlignment.Right)
				r.MouseButton1Click:Connect(function()
					if not offSlot then
						return
					end
					touched = true
					table.insert(changes.subs, { slot = offSlot, key = b.key, name = b.name })
					offSlot = nil
					draw()
				end)
			end
			if #bench == 0 then
				text(panel, "No fit players on the bench. Collect more stickers!", PW / 2 + 6, 80, PW / 2 - 20, 40, size, THEME.dim, Enum.Font.GothamBold)
			end
		end
		draw()
		goB.Text = midMatch and "BACK TO MATCH" or "2ND HALF"
		goB.Visible = true
		subsB.Visible = false
		paused = true
		local started = os.clock()
		-- carries on by itself if nobody touches anything; once you start changing things it waits for you
		local limit = midMatch and MATCH_PACE.changes or (speed.halfTime + (result.coach and speed.coachRead or 0))
		while paused and not skipping and (touched or os.clock() - started < limit) do
			task.wait(0.1)
		end
		paused = false
		goB.Visible = false
		subsB.Visible = true
		panel:Destroy()
		if latest then latest:Destroy() end
		local send = { style = changes.style, subs = {} }
		for _, sub in ipairs(changes.subs) do
			table.insert(send.subs, { slot = sub.slot, key = sub.key, name = sub.name })
		end
		return send
	end

	-- Tell you once about each tired or hurt man, and light up SUBS
	local function checkLegs(minute)
		if speed.tiny or skipping or minute > (result.last or 90) - 5 or (result.minute or 0) > (result.last or 90) - 5 or (result.subsUsed or 0) >= (result.maxSubs or 3) then
			return
		end
		local waiting = {}
		for _, sub in ipairs(queued and queued.subs or {}) do
			waiting[sub.slot] = true
		end
		-- the worst one only (hurt first, then the most tired), and no more than three a match
		if (warned.count or 0) >= 3 then
			return
		end
		local worst
		for slot, x in ipairs(result.homeXI or {}) do
			local tired = x.energy and x.energy < 85
			if (x.hurt or tired) and not waiting[slot] and not warned[x.name] then
				local score = (x.hurt and -100 or 0) + (x.energy or 100)
				if not worst or score < worst.score then
					worst = { x = x, score = score }
				end
			end
		end
		if worst then
			local x = worst.x
			warned[x.name] = true
			warned.count = (warned.count or 0) + 1
			say(minute .. "'", x.hurt and "HURT" or "TIRED", x.name, x.hurt and THEME.bad or THEME.draw, "home")
			caption(x.hurt and (x.name .. " is hurt. Bring someone on?") or (x.name .. (minute < 45 and " is still tired from his last match. Sub him?" or " is running out of legs. Sub him?")),
				"Press SUBS to make a change.", THEME.draw, stripes.home)
			subsAlert(true)
		end
	end

	updateStats()
	local captain = result.homeXI and result.homeXI[#result.homeXI]
	spotlight("KICK OFF", captain and captain.name, "home")
	lineUp()
	local styles = result.styles or {}
	local awayAt = result.stadium and result.stadium.theirs and result.stadium.venue
	caption(result.derby and result.derby.title or awayAt and string.format("AWAY at %s, home of %s!", awayAt, result.away) or string.format("%s v %s. Here we go!", result.home, result.away),
		string.format(result.watch and "%s %s against %s %s." or "You play %s %s, they play %s %s. You attack to the right.", result.homeFormation or "",
			-- the same words as the team talk panel (21 Dec: it said PASSING above and NEUTRAL here)
			({ ATTACK = "ATTACKING", NEUTRAL = "PASSING", DEFEND = "DEFENDING" })[styles.home] or styles.home or "", result.awayFormation or "",
			({ ATTACK = "ATTACKING", NEUTRAL = "PASSING", DEFEND = "DEFENDING" })[styles.away] or styles.away or ""), nil, homeColor)
	if result.matchLabel and not result.derby then -- SEASON FIXTURES: a fixture, or a FRIENDLY (the server says which)
		say("", result.matchLabel, nil, result.friendly and THEME.dim or THEME.accent)
	end
	if result.derby then -- DERBY: two players on this server (every challenge)
		clockT.Text = "DERBY DAY"
		say("", string.format("It's derby day! %s v %s, bragging rights in the house and double coins for the winner!", result.home, result.away), nil, THEME.accent)
	end
	-- the warm-up sound under the team talk and coin toss (Mark's 21 Dec sounds); off at kick off
	if not skipping and sounds.bed then sounds.bed("warmup") end
	-- TEAM TALK: the tactics battle, before kick off
	local notes = result.notes or {}
	if (#notes > 0 or (result.styles and result.styles.away and not result.watch)) and not skipping and not result.first and not result.shootout then
		-- GPT's tunnel round the team talk: the talk sits in the tunnel's dark middle
		local areaW, areaH = W - pad * 2, capY - gap - midY
		local tunnel = scenePlate(content, "kickoff", 8, pad, midY, areaW, areaH)
		corner(tunnel, 10)
		if result.derby and Data.art("derby-tunnel") ~= "" then tunnel.Image = Data.art("derby-tunnel") end
		local insetX, insetY = math.floor(areaW * (PHONE and 0.1 or 0.17)), math.floor(areaH * (PHONE and 0.06 or 0.1))
		-- the talk starts under the scoreboard (phone 21 Dec: TEAM TALK sat over the score box)
		local talkY = midY + insetY
		if board and board.Parent then talkY = math.max(talkY, board.Position.Y.Offset + board.Size.Y.Offset + bug.under + 4) end
		local talkH = midY + areaH - insetY - talkY
		local talk = box(content, pad + insetX, talkY, areaW - insetX * 2, talkH, THEME.panel, "TeamTalk")
		talk.ZIndex = 9
		talk.BackgroundTransparency = 0.08
		corner(talk, 10)
		local tw = areaW - insetX * 2
		text(talk, bug.contest and result.contest.cup and bug.contest or "TEAM TALK", 0, 6, tw, PHONE and 30 or 40, PHONE and 22 or 30, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		local shown = {}
		for i = 1, math.min(PHONE and 4 or 5, #notes) do
			table.insert(shown, "• " .. notes[i])
		end
		-- the COUNTER THEM strip (below) takes the bottom of the talk, so the notes stop above it and shrink to fit
		-- (21 Dec: six notes ran under the strip on the computer)
		local body = text(talk, table.concat(shown, "\n"), 24, PHONE and 38 or 52, tw - 48, talkH - (PHONE and 44 or 60) - (PHONE and 72 or 100), PHONE and 15 or 20, THEME.text, Enum.Font.GothamBold)
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextScaled = true
		local fit = Instance.new("UITextSizeConstraint")
		fit.MaxTextSize = PHONE and 15 or 20
		fit.Parent = body
		-- COUNTER THEM (Mark, 20 Dec: "make it as easy to play for the kids as possible... if they're defensive,
		-- you get the option to counteract it"): a strip along the bottom of the talk, THEM v YOU (formation and
		-- style), and one big button that sets the style that beats theirs (rock, paper, scissors: ATTACK beats
		-- NEUTRAL, NEUTRAL beats DEFEND, DEFEND beats ATTACK). It goes to the server with the next few minutes
		-- (queued, as the SUBS button does); the server applies it like any style change.
		;(function()
			local styles = result.styles or {}
			local theirs, mine = styles.away, (queued and queued.style) or styles.home or "NEUTRAL"
			if result.watch or (theirs ~= "ATTACK" and theirs ~= "NEUTRAL" and theirs ~= "DEFEND") then return end
			local BEATEN_BY = { DEFEND = "NEUTRAL", NEUTRAL = "ATTACK", ATTACK = "DEFEND" }
			local ICON = { ATTACK = "⚔", NEUTRAL = "⚖", DEFEND = "🛡" }
			local SAY = { ATTACK = "ATTACKING", NEUTRAL = "PASSING", DEFEND = "DEFENDING" }
			local WHY = {
				NEUTRAL = "Patient passing picks a defence apart!",
				ATTACK = "Attack them and pin them back!",
				DEFEND = "Sit deep and hit them on the counter!",
			}
			local counter = BEATEN_BY[theirs]
			local th = talk.Size.Y.Offset
			local stripH = PHONE and 64 or 92
			local strip = box(talk, 10, th - stripH - 8, tw - 20, stripH, THEME.panel2, "CounterStrip")
			strip.ZIndex = 10
			corner(strip, 10)
			local half = math.floor((tw - 20) * 0.5)
			-- GPT's Round 13 team talk art: style icons in a red (theirs) / green (yours) ring, and the VS badge
			local STYLE_ART = { ATTACK = 126483527836433, NEUTRAL = 86095808423157, DEFEND = 80357269412692 }
			local function pic(parent, id, x, y, w, h, z, name)
				local i = Instance.new("ImageLabel")
				i.Name = name
				i.BackgroundTransparency = 1
				i.Image = "rbxassetid://" .. id
				i.ScaleType = Enum.ScaleType.Fit
				i.Position = UDim2.fromOffset(x, y)
				i.Size = UDim2.fromOffset(w, h)
				i.ZIndex = z
				i.Parent = parent
				return i
			end
			local iconS = stripH - 12
			local vsS = PHONE and 30 or 44
			local sideW = math.floor((half - vsS) / 2)
			local function side(x, label, formation, style, ring)
				local icon = pic(strip, STYLE_ART[style] or STYLE_ART.NEUTRAL, x + 2, 6, iconS, iconS, 11, label .. "Style")
				pic(icon, ring, 0, 0, iconS, iconS, 12, "Ring").Size = UDim2.fromScale(1, 1)
				local t = text(strip, string.format("%s  %s\n%s", label, formation or "", SAY[style] or style),
					x + iconS + 6, 4, sideW - iconS - 8, stripH - 8, PHONE and 12 or 17, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				t.ZIndex = 11
				t.TextScaled = true
				local fitS = Instance.new("UITextSizeConstraint")
				fitS.MaxTextSize = PHONE and 13 or 18
				fitS.Parent = t
				return t, icon
			end
			side(4, "THEM", result.awayFormation, theirs, 88408012985444)
			pic(strip, 98085352204425, 4 + sideW, math.floor((stripH - vsS) / 2), vsS, vsS, 11, "VsBadge")
			local mineT, mineIcon = side(4 + sideW + vsS, "YOU", result.homeFormation, mine, 81143166656499)
			local bx = half + 6
			local go = btn(strip, "", bx, 6, tw - 20 - bx - 6, stripH - 12, THEME.good, PHONE and 14 or 19, THEME.header)
			go.Name = "CounterThem"
			go.ZIndex = 11
			-- wrap and shrink to fit (the long "TAP TO PLAY" line ran off the button on a computer)
			go.TextWrapped = true
			go.TextScaled = true
			for _, t in ipairs({ go, go:FindFirstChild("Label") }) do
				local fitG = Instance.new("UITextSizeConstraint")
				fitG.MaxTextSize = PHONE and 14 or 19
				fitG.Parent = t
			end
			-- the button's own picture (Mark, 20 Dec: "one of the buttons is just text"): the counter style's
			-- icon on its left, the words beside it
			local goIconS = stripH - 24
			local goLabel = go:FindFirstChild("Label")
			local goPad = Instance.new("UIPadding")
			goPad.PaddingLeft = UDim.new(0, goIconS + 12)
			goPad.PaddingRight = UDim.new(0, 6)
			-- on the button itself: its own words (shown when the skin is off) AND the skin's Label (a child,
			-- so inside the padding) both start right of the icon. The icon sits back in the padding.
			goPad.Parent = go
			local goIcon = pic(go, STYLE_ART[counter] or STYLE_ART.NEUTRAL, -(goIconS + 6), 6, goIconS, goIconS, 12, "CounterIcon")
			local function refresh()
				mineT.Text = string.format("YOU  %s\n%s", result.homeFormation or "", SAY[mine] or mine)
				mineIcon.Image = "rbxassetid://" .. (STYLE_ART[mine] or STYLE_ART.NEUTRAL)
				if mine == counter then
					go.Text = "✓ YOU'LL BEAT THEIR " .. SAY[theirs] .. "!\n" .. WHY[counter]
					go.BackgroundColor3 = THEME.panel
					go.TextColor3 = THEME.good
				else
					go.Text = string.format("THEY'RE %s! TAP TO PLAY %s", SAY[theirs], SAY[counter])
					go.BackgroundColor3 = THEME.good
					go.TextColor3 = THEME.header
				end
			end
			refresh()
			go.Activated:Connect(function()
				if mine == counter then return end
				mine = counter
				queued = queued or { subs = {} }
				queued.style = counter
				queued.subs = queued.subs or {}
				refresh()
				-- GPT's counter burst: still, no flashing; fades after a moment
				local bw3 = math.floor(math.min(tw * 0.6, PHONE and 300 or 460))
				local cb = pic(talk, 110542829016979, math.floor((tw - bw3) / 2), math.max(0, th - stripH - 8 - math.floor(bw3 / 2)), bw3, math.floor(bw3 / 2), 13, "CounterBurst")
				task.delay(1.2, function()
					if cb.Parent then TweenService:Create(cb, TweenInfo.new(0.4), { ImageTransparency = 1 }):Play() end
					task.wait(0.45)
					cb:Destroy()
				end)
			end)
			-- PICTURES, NOT WORDS (Mark, 21 Dec: "still too much text on the team talk screen replace with images"):
			-- the notes are no longer listed. Each tactics tip with a GPT picture becomes a tile (picture + a few
			-- words; "you" = your club's tip, "them" = theirs), and your team's problems become small chips
			-- (tired legs with a fitness bar, out of position, injury/ban cover). Nothing to show = the coach.
			body.Visible = false
			local TIPS = {
				{ "overrun them", 100153187092443, 96608072761425, "YOU OUTNUMBER THEIR DEFENCE", "THEY OUTNUMBER YOUR DEFENCE" },
				{ "lone striker", 96493903945239, 125064301137268, "YOUR STRIKER IS OUTNUMBERED", "THEIR STRIKER IS OUTNUMBERED" },
				{ "packing the midfield", 79754224729754, 77421153098807, "YOU BOSS THE MIDFIELD", "THEY BOSS THE MIDFIELD" },
				{ "back five should soak", 75331294350227, 86202259977285, "YOUR BACK FIVE IS SOLID", "THEIR BACK FIVE IS SOLID" },
				{ "front two can pin back", 102587577984392, 98760601991871, "PIN BACK THEIR WING-BACKS", "THEY PIN BACK YOUR WING-BACKS" },
				{ "left wing has acres of space", 122490509824648, 86978319811114, "SPACE DOWN YOUR LEFT WING", "SPACE DOWN THEIR LEFT WING" },
				{ "right wing has acres of space", 81497795977458, 89930679024173, "SPACE DOWN YOUR RIGHT WING", "SPACE DOWN THEIR RIGHT WING" },
			}
			local function ours(n)
				return result.home ~= nil and string.sub(n, 1, #result.home) == result.home
			end
			local tiles, tired, lowFit, wrong, cover = {}, 0, 100, 0, 0
			for _, n in ipairs(notes) do
				local matched = false
				for _, t in ipairs(TIPS) do
					if not matched and string.find(n, t[1], 1, true) then
						matched = true
						local mineTip = ours(n)
						if mineTip or (result.away and string.sub(n, 1, #result.away) == result.away) then
							table.insert(tiles, { id = mineTip and t[2] or t[3], say = mineTip and t[4] or t[5], good = mineTip })
						end
					end
				end
				if not matched and ours(n) then
					if string.find(n, "are tired", 1, true) then
						local c = string.match(n, "%+ (%d+) more")
						tired += 2 + (tonumber(c) or 0)
						lowFit = math.min(lowFit, tonumber(string.match(n, "down to (%d+)%%")) or 100)
					elseif string.find(n, "is tired", 1, true) then
						tired += 1
						lowFit = math.min(lowFit, tonumber(string.match(n, "%((%d+)%% fit%)")) or 100)
					elseif string.find(n, "out of position", 1, true) then
						wrong += 1
					elseif string.find(n, "is injured, so", 1, true) or string.find(n, "is suspended, so", 1, true) then
						cover += 1
					end
				end
			end
			local maxTiles = PHONE and 2 or 3
			while #tiles > maxTiles do table.remove(tiles) end
			local chips = {}
			local CA = screens.COACH_ART and screens.COACH_ART.chip or {}
			for _, n in ipairs(notes) do -- SCOUTED: their danger man has a marker (MatchEngine.mark)
				local man = string.match(n, "^SCOUTED! .+ is marking their danger man, (.+)%.$")
				if man then table.insert(chips, { text = "MARKED: " .. string.upper(man), col = Color3.fromRGB(22, 140, 74), icon = string.match(Data.art("scout"), "%d+$") }) end
			end
			if wrong > 0 then table.insert(chips, { text = wrong .. " OUT OF POSITION", col = THEME.bad or Color3.fromRGB(200, 60, 60), icon = CA.position }) end
			if tired > 0 then table.insert(chips, { text = tired .. " TIRED", col = Color3.fromRGB(235, 140, 40), fit = lowFit, icon = CA.tired }) end
			if cover > 0 then table.insert(chips, { text = cover .. " OUT: COVERED", col = Color3.fromRGB(90, 110, 150), icon = CA.cover }) end
			local areaY, areaB = PHONE and 40 or 52, th - stripH - (PHONE and 12 or 16)
			local chipH = #chips > 0 and (PHONE and 26 or 34) or 0
			local tileB = areaB - (chipH > 0 and chipH + 8 or 0)
			local tileH = tileB - areaY
			if #tiles == 0 then
				-- nothing tactical to say: the coach, big and friendly
				local cw = math.floor(math.min(tw * 0.4, tileH * 0.75))
				-- Mark (21 Dec, GPT Round 20): YOUR player-manager in the dressing room by the tactics board, not a
				-- stock coach. GPT's backdrop (512x768) with him standing on its mark (x 144, feet 694); board alone
				-- until his card is loaded
				local ch = tileH
				cw = math.floor(math.min(tw * 0.5, ch * 512 / 768))
				ch = math.floor(cw * 768 / 512)
				if cw > 40 then
					local bx = math.floor((tw - cw) / 2)
					local back = pic(talk, screens.COACH_ART and screens.COACH_ART.backdrop.tactics or 81175865963891, bx, areaY, cw, ch, 10, "Coach")
					if meEntry and screens.COACH_ART then
						local view = Instance.new("ViewportFrame")
						view.Name = "Manager"
						view.BackgroundTransparency = 1
						local vh = math.floor(ch * 0.62)
						local vw = math.floor(vh * 0.62)
						view.Size = UDim2.fromOffset(vw, vh)
						view.Position = UDim2.fromOffset(bx + math.floor(cw * 144 / 512 - vw / 2), areaY + math.floor(ch * 694 / 768) - vh)
						view.ZIndex = 11
						view.Parent = talk
						buildAvatar(view, meEntry, { pose = "stand", ball = false })
					end
					-- both shapes on GPT's little boards, either side of him
					local SHAPE = { ["3-3-4"] = 94664815880570, ["3-4-3"] = 75301784680375, ["3-5-2"] = 123405708613112, ["4-2-4"] = 138179244573442, ["4-3-3"] = 121112181176320,
						["4-4-2"] = 111621165082391, ["4-5-1"] = 116293483264057, ["5-3-2"] = 95285671360854, ["5-4-1"] = 101855621282243 }
					local capH = PHONE and 18 or 28
					local room = math.floor((tw - cw) / 2)
					local fs = math.min(room - 20, ch - capH)
					for i, f in ipairs({ { "YOU  ", result.homeFormation, THEME.good }, { "THEM  ", result.awayFormation, THEME.accent } }) do
						if SHAPE[f[2]] and fs >= 60 then
							local x = i == 1 and math.floor((room - fs) / 2) or tw - room + math.floor((room - fs) / 2)
							pic(talk, SHAPE[f[2]], x, areaY + capH, fs, fs, 10, "FormationBoard" .. i)
							text(talk, f[1] .. f[2], x - 8, areaY, fs + 16, capH, PHONE and 13 or 20, f[3], Enum.Font.GothamBlack, Enum.TextXAlignment.Center).ZIndex = 10
						end
					end
				end
			else
				local capH = PHONE and 22 or 30
				local gapT = PHONE and 8 or 14
				local tw3 = math.floor(math.min((tw - 32 - gapT * (#tiles - 1)) / #tiles, (tileH - capH) * 1.5))
				local x0 = math.floor((tw - (tw3 * #tiles + gapT * (#tiles - 1))) / 2)
				for i, t in ipairs(tiles) do
					local x = x0 + (i - 1) * (tw3 + gapT)
					local ph = math.min(tileH - capH, math.floor(tw3 / 1.5))
					local y = areaY + math.floor((tileH - capH - ph) / 2)
					pic(talk, t.id, x, y, tw3, ph, 10, "TipPicture" .. i)
					local cap = text(talk, t.say, x, y + ph + 2, tw3, capH, PHONE and 12 or 17, t.good and THEME.good or THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					cap.Name = "TipWords" .. i
					cap.ZIndex = 10
					cap.TextScaled = true
					local fc = Instance.new("UITextSizeConstraint")
					fc.MaxTextSize = PHONE and 13 or 18
					fc.Parent = cap
				end
			end
			if #chips > 0 then
				local cw2 = math.floor(math.min(PHONE and 170 or 250, (tw - 32 - 10 * (#chips - 1)) / #chips))
				local cx = math.floor((tw - (cw2 * #chips + 10 * (#chips - 1))) / 2)
				for i, c in ipairs(chips) do
					local chip = box(talk, cx + (i - 1) * (cw2 + 10), areaB - chipH, cw2, chipH, c.col, "TalkChip" .. i)
					chip.ZIndex = 10
					corner(chip, 8)
					local iw = c.icon and chipH or 0 -- GPT's chip picture on the left (21 Dec)
					if c.icon then
						local ic = screens.coachArt(chip, c.icon, 4, 1, chipH - 2, chipH - 2, "ChipIcon")
						ic.ZIndex = 11
					end
					local words = text(chip, c.text, 8 + iw, 0, cw2 - 16 - iw - (c.fit and 54 or 0), chipH, PHONE and 12 or 16, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
					words.ZIndex = 11
					words.TextScaled = true
					local fc = Instance.new("UITextSizeConstraint")
					fc.MaxTextSize = PHONE and 13 or 17
					fc.Parent = words
					if c.fit then
						-- a wee fitness bar: how fit the most tired man is
						local bar = box(chip, cw2 - 58, math.floor(chipH / 2) - 5, 48, 10, Color3.fromRGB(40, 30, 20), "FitBar")
						bar.ZIndex = 11
						corner(bar, 4)
						local fill = box(bar, 0, 0, math.max(4, math.floor(48 * c.fit / 100)), 10, Color3.new(1, 1, 1), "Fill")
						fill.ZIndex = 12
						corner(fill, 4)
					end
				end
			end
		end)()
		waitForGo("KICK OFF", MATCH_PACE.teamTalk)
		talk:Destroy()
		if tunnel then
			tunnel:Destroy()
		end
	end
	-- the coin toss: normal matches only (not challenges, cups or someone else's match)
	local kickOffSide = "home"
	if result.interactive and not result.watch and not result.challenge and not result.first then
		if speed.short then kickOffSide = math.random(2) == 1 and "home" or "away" else kickOffSide = coinToss() end
	end
	matchEffects(false)
	bug.live = true
	viewB.Visible = true
	sync3D(speed.tiny and "straight" or not result.shootout) -- (your first match: no 6 seconds of walking out, straight to it. 31 Dec: 4 in 10 new players were gone inside a minute)
	say("", result.shootout and "Penalty shootout!" or result.first and "Kick off! Your shot is next." or "Kick off!", nil, THEME.accent)
	if sounds.bed then sounds.bed(nil) end
	if not skipping then
		sounds.crowd(in3D() and "3D" or "flat")
	end
	sounds.on("kickoff")
	playOn(kickOffSide) -- (the kick off itself: just before the clock starts, once the cuts below are made)

	local abandoned, lastGoal = false, nil
	-- SKIPPING THE QUIET SPELLS (MATCH_PACE.skipQuiet). mclock.ahead: the next minute with something in it, and whose it is;
	-- as far as the server has played if there's nothing yet (then known = false, and the wipe stays up while it asks for more).
	-- YOUR FIRST MATCH (tiny): your own goals and the first tiny others are seen; any more are a line with the score
	function mclock.moreGoals(ev)
		if not speed.tiny or ev.kind ~= "goal" or ev.yours then return false end
		local n = 0
		for _, e in ipairs(result.events or {}) do
			if e == ev then break end
			if e.kind == "goal" and not e.yours then n += 1 end
		end
		return n >= speed.tiny
	end
	-- SHORT MATCH: is this one left out? (list = the minute's events, i = which one)
	function mclock.small(list, i)
		local ev = list[i]
		if not speed.short or skipping or abandoned or result.duel or ev.yours then return false end
		local kind = ev.kind
		if speed.tiny and (kind == "halftime" or kind == "card" or kind == "injury" or kind == "sub") then return true end
		if mclock.moreGoals(ev) then return true end
		if kind == "offside" or kind == "dive" or kind == "tactic" then return true end
		if kind == "card" then return ev.card ~= "red" end
		if kind == "injury" or kind == "sub" then return ev.side ~= "home" end
		if kind ~= "save" and kind ~= "miss" and kind ~= "buildup" then return false end
		for _, e in ipairs(list) do if e.kind == "choice" then return false end end -- what came of your call
		if kind ~= "buildup" then return true end
		for j = i + 1, #list do -- the way to a goal, or to your shot or save, is seen
			local e = list[j]
			if e.side == ev.side and e.kind ~= "buildup" then return not e.yours and (e.kind ~= "goal" or mclock.moreGoals(e)) end
		end
		local p = result.pendingShot
		return not (p and p.minute == ev.minute and ev.side == (p.defend and "away" or "home"))
	end
	function mclock.firstBig(k)
		for i, ev in ipairs(byMinute[k] or {}) do if not mclock.small(byMinute[k], i) then return ev end end
	end
	function mclock.ahead(minute)
		local p, last = result.pendingShot, math.min(result.minute or 90, result.last or 90)
		for k = minute + 1, last do
			local ev = mclock.firstBig(k)
			if ev then
				local kind, other = ev.kind, ev.side == "home" and "away" or "home"
				-- whose attack it is: a booking comes from the other side's, so does being put under pressure; a sub is nobody's
				return k, true, (kind == "buildup" or kind == "goal" or kind == "save" or kind == "miss" or kind == "offside" or kind == "dive" or ev.dive) and ev.side
					or kind == "choice" and (ev.call == "pressure" and other or ev.side) or kind == "card" and ev.against and other or nil
			end
			if p and p.minute == k then return k, true, p.defend and "away" or "home" end
		end
		return last, last >= (result.last or 90) or last == 45 and result.halfTime ~= nil and not speed.tiny, nil
	end
	-- The wipe: your colour from the left and theirs from the right meet over the play, with both badges, the minute
	-- running on and the score. No flash. Reduced Motion: it fades.
	-- EVERY JUMP IS UNDER IT (Mark, 23 Dec: "the cuts are not correct transitions"): cover WAITS until the colours have met, so
	-- whatever moves next can't be seen moving; then mclock.part opens them. big: over your shot / your save, the whole width.
	-- No minute = just the colours and badges, for a quick change of scene.
	function mclock.cover(minute, big, now) -- now: over another one that's already shut, so no closing
		-- (never straight after the last one opened: that looked like it closed twice)
		while not now and not skipping and content.Parent and os.clock() - (mclock.opened or 0) < 0.9 do task.wait() end
		local w, h, calm = big and W - pad * 2 or in3D() and sceneW or pitchW, midH, GuiService.ReducedMotionEnabled
		local c = { calm = calm, at = os.clock(), minute = minute, sides = {} }
		local f = Instance.new("CanvasGroup")
		f.Name = "QuietWipe"
		f.BackgroundTransparency = 1
		f.Size = UDim2.fromOffset(w, h)
		f.Position = UDim2.fromOffset(pad, midY)
		f.ClipsDescendants = true
		f.ZIndex = big and 60 or 6 -- over the play, under the caption (big: over your shot, which is at 50)
		f.GroupTransparency = calm and not now and 1 or 0
		f.Parent = content
		c.frame = f
		for i, col in ipairs({ homeColor, awayColor }) do
			local half = box(f, i == 1 and 0 or math.floor(w / 2), 0, math.ceil(w / 2), h, col:Lerp(THEME.header, 0.25), i == 1 and "WipeHome" or "WipeAway")
			half.ZIndex = 6
			local size = math.floor(math.min(h * 0.4, w * 0.16))
			local holder = box(half, math.floor(w / 4 - size / 2 + (i == 1 and -1 or 1) * w * 0.06), math.floor((h - size) / 2), size, size, col, "WipeBadge")
			holder.BackgroundTransparency = 1
			local crest, club = i == 1 and result.homeCrest or result.awayCrest, i == 1 and myClub or theirClub
			pcall(function()
				if crest and type(crest) == "table" and not crest.name then
					Badge.mount(holder, Data.style(crest), 0, 0, size)
				else
					clubBadge(holder, club.club or club, 0, 0, size)
				end
			end)
			local home = UDim2.fromOffset(i == 1 and 0 or math.floor(w / 2), 0)
			local away = UDim2.fromOffset(i == 1 and -math.ceil(w / 2) or w, 0)
			-- a bright edge where the two meet
			local edge = box(half, i == 1 and math.ceil(w / 2) - 4 or 0, 0, 4, h, THEME.accent, "WipeEdge")
			edge.ZIndex = 7
			c.sides[i] = { half, home, away }
			if not calm and not now then
				half.Position = away
				TweenService:Create(half, TweenInfo.new(MATCH_PACE.wipe.shut, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = home }):Play()
			end
		end
		if now and not minute then return c end
		if calm and not now then TweenService:Create(f, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play() end
		if minute then mclock.wipe = c end
		local shut = now and -1 or calm and 0.25 or MATCH_PACE.wipe.shut
		while not skipping and content.Parent and os.clock() - c.at < shut + 0.04 do task.wait() end
		if not minute then return c end
		-- the minute and the score, once the colours have met
		local plateW, plateH = PHONE and 120 or 190, PHONE and 70 or 112
		local mid = box(f, math.floor((w - plateW) / 2), math.floor((h - plateH) / 2), plateW, plateH, THEME.header, "WipePlate")
		mid.ZIndex = 7
		corner(mid, 10)
		c.clock = text(mid, minute .. "'", 0, PHONE and 4 or 8, plateW, math.floor(plateH * 0.52), PHONE and 30 or 48, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		c.clock.Name = "WipeMinute"
		local sc = text(mid, score.home .. " - " .. score.away, 0, math.floor(plateH * 0.56), plateW, math.floor(plateH * 0.36), PHONE and 18 or 28, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		sc.Name = "WipeScore"
		c.clock.ZIndex, sc.ZIndex = 8, 8
		return c
	end
	-- the colours part again. Two frames first, so the new picture is drawn before anybody sees it.
	function mclock.part(c)
		if not c then return end
		mclock.opened = os.clock() -- (from now, not from two frames on: a new chance got in between and they closed again at once)
		if not skipping and content.Parent then task.wait() task.wait() end
		if not skipping and content.Parent then
			local open = c.calm and 0.25 or MATCH_PACE.wipe.open
			mclock.opened = os.clock()
			local plate = c.frame:FindFirstChild("WipePlate")
			if c.calm then
				TweenService:Create(c.frame, TweenInfo.new(open), { GroupTransparency = 1 }):Play()
			else
				if plate then plate.Visible = false end
				for _, x in ipairs(c.sides) do
					TweenService:Create(x[1], TweenInfo.new(open, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = x[3] }):Play()
				end
			end
			local t0 = os.clock()
			while not skipping and content.Parent and os.clock() - t0 < open do task.wait() end
		end
		c.frame:Destroy()
	end
	-- the minute on the plate runs on to this one, up long enough to read
	function mclock.run(c, minute)
		while not skipping and content.Parent and os.clock() - c.at < (speed.wipeStay or MATCH_PACE.wipe.stay) do
			local u = math.clamp((os.clock() - c.at) / ((speed.wipeStay or MATCH_PACE.wipe.stay) - 0.08), 0, 1)
			c.clock.Text = math.floor(c.minute + (minute - c.minute) * u + 0.5) .. "'"
			task.wait()
		end
		c.clock.Text = minute .. "'"
	end
	-- shut: the one that's already up over a quiet spell (one cut, not two in a row), or a new one
	function mclock.enter(big)
		local c = mclock.wipe
		if not c then return mclock.cover(nil, big) end
		mclock.wipe = nil
		mclock.run(c, mclock.due or c.minute)
		if not big then return c end
		local wide = mclock.cover(nil, true, true)
		c.frame:Destroy()
		return wide
	end
	-- what comes next has a scene of its own (a foul, a corner or free kick, your shot or save): the cut goes straight to it
	function mclock.opens(k)
		if not in3D() then return false end
		local p, ev = result.pendingShot, mclock.firstBig(k)
		if ev then
			return ev.kind == "card" and (ev.against ~= nil or ev.dive == true) or ev.kind == "offside" or ev.kind == "dive"
				or ev.kind == "choice" and ev.step == "setup" and (ev.call == "corner" or ev.call == "freekick" or ev.call == "penalty")
		end
		return p ~= nil and p.minute == k and not p.choice
	end
	-- a change of scene: shut, do it, open (the opening doesn't hold anything up)
	-- minute: a restart in this minute. If the next one has a scene of its own, the colours stay shut for it (true)
	-- sports: a half is starting, so the FCG SPORTS badge is up on the colours for a second
	function mclock.near(side) -- a chance from too far out on the big pitch is picked up nearer goal
		if not skipping and in3D() and scene and scene.far and scene.far(side) then
			mclock.sweep(function() scene.cutTo(side) end)
		end
	end
	function mclock.sweep(fn, minute, sports)
		if skipping or not in3D() then return fn() end
		local c = mclock.enter()
		local crowdPic = sports == "crowd" and Data.art("comedy-" .. math.random(6)) or ""
		if crowdPic ~= "" then -- back from half time: a look at the terraces first
			local plate = c.frame:FindFirstChild("WipePlate")
			if plate then plate:Destroy() end
			local fw, fh = c.frame.Size.X.Offset, c.frame.Size.Y.Offset
			local pw = math.floor(math.min(fw * 0.8, fh * 0.86 * 764 / 337))
			local ph = math.floor(pw * 337 / 764)
			local pic = picture(c.frame, crowdPic, math.floor((fw - pw) / 2), math.floor((fh - ph) / 2), pw, ph, "WipePlate")
			pic.ZIndex = 9
			corner(pic, 10)
			local t0 = os.clock()
			while not skipping and content.Parent and os.clock() - t0 < ((speed == MATCH_PACE.FAST or speed.wipeStay) and 0.8 or 2) do task.wait() end
		elseif sports and PACK_ART.sports ~= "" then
			local plate = c.frame:FindFirstChild("WipePlate")
			if plate then plate:Destroy() end
			local fw, fh = c.frame.Size.X.Offset, c.frame.Size.Y.Offset
			local h = math.floor(math.min(fh * 0.72, fw * 0.36 * 380 / 457)) -- between the two clubs' badges
			local pic = picture(c.frame, PACK_ART.sports, math.floor((fw - h * 457 / 380) / 2), math.floor((fh - h) / 2), math.floor(h * 457 / 380), h, "WipePlate")
			pic.ZIndex = 9
			local t0 = os.clock()
			while not skipping and content.Parent and os.clock() - t0 < ((speed == MATCH_PACE.FAST or speed.wipeStay) and 0.6 or 1.1) do task.wait() end
		end
		local ok, err = pcall(fn)
		if not ok then warn("[Sweep] " .. tostring(err)) end
		if minute and not skipping and content.Parent and not result.duel and mclock.opens(minute + 1) then
			task.wait() -- (everyone has moved before one cover is swapped for the other)
			mclock.cover(minute, nil, true)
			mclock.due = minute + 1
			c.frame:Destroy()
			return true
		end
		if minute then -- the restart is seen before the next cut
			mclock.at = math.min(mclock.at, minute)
			mclock.seen = math.max(mclock.seen or 0, os.clock() + ((speed == MATCH_PACE.FAST or speed.wipeStay) and 1 or 2))
		end
		task.spawn(mclock.part, c)
	end
	-- The next bit is ready: the minute runs on to it, the caption hands over, and the two colours part again
	-- THE FOUL, seen once in 3D before the whistle and the pop-up (scene.foul); the clock stops for it. SKIP ends it.
	function mclock.foul(foul)
		-- the foul you see is the one in the words
		local said = tostring(foul.text or "")
		foul.how = said:find("hauls down") and "pull" or said:find("late on") and "slide" or said:find("trips") and "trip" or said:find("clatters") and "push" or nil
		if not (in3D() and scene and scene.foul) then return end
		mclock.stop()
		-- (the last line stayed up under it: "Nothing given!" while a man was being brought down)
		if foul.who and foul.by then
			caption(string.format("%s goes in on %s...", foul.by, foul.who), nil, nil, stripes[foul.side == "home" and "away" or "home"])
		elseif foul.who then
			caption(foul.who .. " goes down...", nil, nil, stripes[foul.side])
		end
		local c = mclock.enter() -- they're put where it happens: under the colours
		task.spawn(mclock.part, c)
		local ok, err = pcall(scene.foul, foul, speed == MATCH_PACE.FAST, function() return skipping or not content.Parent end)
		if not ok then warn("[Foul3D] " .. tostring(err)) end
		mclock.go()
	end
	-- AN INJURY, seen once in 3D before its card (MatchDay scene.injury): the physio comes on. SKIP ends it.
	function mclock.injury(ev)
		if not (in3D() and scene and scene.injury) then return false end
		mclock.stop()
		caption(ev.text, nil, THEME.bad, stripes[ev.side])
		local c = mclock.enter()
		task.spawn(mclock.part, c)
		local ok, err = pcall(scene.injury, ev.side, ev.player, speed == MATCH_PACE.FAST, function() return skipping or not content.Parent end)
		if not ok then warn("[Injury3D] " .. tostring(err)) end
		mclock.go()
		return ok
	end
	-- OFFSIDE AND DIVES (the engine's STOPS), acted out in 3D by scene.offside / scene.dive. given = what to say the moment it's called.
	-- false = it couldn't be shown (the flat view): the words do it.
	function mclock.acted(name, ev, given)
		if skipping or not (in3D() and scene and scene[name]) then return false end
		local c = mclock.enter()
		task.spawn(mclock.part, c)
		local ok, shown = pcall(scene[name], ev, speed == MATCH_PACE.FAST, function() return skipping or not content.Parent end, given)
		if not ok then warn("[Stop3D] " .. tostring(shown)) end
		mclock.seen = math.max(mclock.seen or 0, os.clock() + ((speed == MATCH_PACE.FAST or speed.wipeStay) and 1 or 2)) -- the restart is seen before the next cut
		return ok and shown == true
	end
	function mclock.offside(ev, minute)
		say(minute .. "'", "OFFSIDE", ev.who or clubNames[ev.side], THEME.draw, ev.side)
		if skipping then return end
		mclock.stop()
		local shownAt, pop
		local function given()
			if shownAt or skipping then return end
			shownAt = os.clock()
			lineSecs = readTime(ev.text, ev.why)
			sounds.on("whistle")
			spotlight("OFFSIDE!", ev.who, ev.side, THEME.draw)
			caption(ev.text, ev.why, THEME.draw, stripes[ev.side])
			pop = cardPopup({ kind = "offside", side = ev.side, who = ev.who }, lineSecs)
		end
		local words = string.format("%s looks for %s...", ev.passer or "He", ev.who or "a pass")
		lineSecs = readTime(words)
		caption(words, nil, nil, stripes[ev.side])
		if not mclock.acted("offside", ev, given) and not skipping and not shownAt then
			-- the flat view: he's away up the pitch, past them all, as it's played to him
			local from, to = dots[ev.side][ev.passer or ""], dots[ev.side][ev.who or ""]
			scripted = true
			if from and to then
				if carrier ~= from then passTo(from, 0.2) end
				runTo(to, 0.9, to.y, true)
				hold("line", 0.5)
				passTo(to, 0.35)
			end
			hold("line", 0.4)
		end
		given()
		-- their free kick
		local keeper = keeperFor(otherSide(ev.side))
		letGo()
		route = nil
		if keeper then give(keeper) end
		scripted = false
		if shownAt then holdSince(shownAt) end
		if pop then pop:Destroy() end
		mclock.go()
	end
	-- booked = the yellow card comes next (its own moment), so the last word is left to that
	function mclock.dive(ev, minute, booked)
		if not booked then say(minute .. "'", "NO FOUL", ev.who or clubNames[ev.side], THEME.draw, ev.side) end
		if skipping then return end
		mclock.stop()
		local shownAt, pop
		local function given()
			if shownAt or skipping then return end
			shownAt = os.clock()
			if booked then
				caption("But nobody touched him!", nil, THEME.draw, stripes[ev.side])
			else
				lineSecs = readTime(ev.text, ev.why)
				spotlight("NO FOUL!", ev.who, ev.side, THEME.draw)
				caption(ev.text, ev.why, THEME.draw, stripes[ev.side])
				pop = cardPopup({ kind = "dive", side = ev.side, who = ev.who }, lineSecs)
			end
		end
		local words = string.format("%s goes down...", ev.who or "He")
		lineSecs = readTime(words)
		caption(words, nil, nil, stripes[ev.side])
		if not mclock.acted("dive", ev, given) then hold("line", 0.6) end
		if not booked then
			given()
			if shownAt then holdSince(shownAt) end
			if pop then pop:Destroy() end
		end
		mclock.go()
	end
	function mclock.uncover(minute, side)
		local c = mclock.wipe
		mclock.wipe = nil
		if not c then return end
		if not skipping and not abandoned and content.Parent then -- (cut off by the server: that message stays up)
			local names = { home = clubNames.home, away = clubNames.away }
			-- (whose it is, never what comes of it)
			local lines = side and {
				"Here come %s...",
				"%s break forward...",
				"%s are on the attack...",
				"Now %s have a chance to go forward...",
				"%s win it back and away they go...",
			} or { "On we go..." }
			mclock.reel = (mclock.reel or 0) + 1
			caption(string.format(lines[mclock.reel % #lines + 1], side and names[side] or ""), nil, nil, side and stripes[side] or nil)
			mclock.run(c, minute)
			-- under the colours, last thing before they open: everyone is put where this bit of action starts, already moving
			if in3D() and scene and scene.cutTo then
				local ok, err = pcall(scene.cutTo, side)
				if not ok then warn("[Highlights] " .. tostring(err)) end
			end
			if in3D() and scene and scene.minute then pcall(scene.minute, minute, side, 0.03) end
		end
		mclock.part(c)
	end
	-- After each minute: true = go straight on to the next one (under the wipe)
	function mclock.quiet(minute)
		local most = MATCH_PACE.skipQuiet
		if skipping or abandoned or most <= 0 or minute >= (result.last or 90) - 2 or wantChanges
			or result.duel then -- two players in one match: both screens must stay together
			if mclock.wipe then mclock.uncover(minute) end
			return false
		end
		local at, known, side = mclock.ahead(minute)
		local back = known and at - MATCH_PACE.skipLead or at -- (nothing known yet: up to where the server is, then look again)
		if mclock.wipe then
			if minute < back or not known then
				mclock.at = math.max(mclock.at, minute + 1)
				return true
			end
			if minute < at and mclock.opens(at) then
				mclock.due = at -- (still up after that minute = nothing took it: it opens below)
				mclock.at = math.max(mclock.at, minute)
				return true
			end
			mclock.uncover(minute, side)
			mclock.at = minute - 1 -- the minute it comes back on is played
			return false
		end
		if back - minute >= most and os.clock() >= (mclock.seen or 0) then
			mclock.cover(minute)
			mclock.at = math.max(mclock.at, minute + 1)
			return true
		end
		return false
	end

	-- big letters and a plate over the play (or over the two clubs' colours, if they're shut) for a couple of seconds
	function mclock.headline(kind, words)
		if skipping then return end
		local f = box(content, pad, midY, W - pad * 2, midH, THEME.bg, "ShootoutHead")
		f.BackgroundTransparency = 1
		f.ZIndex = 70
		local h, fw = math.floor(math.min(midH * 0.3, 110)), W - pad * 2
		local head = screens.popHead(f, screens.POPUP_ART[kind], fw / 2, midH / 2 - h, math.min(fw - 20, h * 6), h)
		MATCH_PACE.popIn(head, 1.4)
		local above = math.floor(math.min(midH / 2 - h * 1.5 - 4, 110)) -- GPT's ball over the letters, if there's room
		if above >= 36 then screens.cellPic(f, kind == "sudden" and "mm-sudden" or (kind == "shootout" or kind == "pens") and "mm-shootout" or "", math.floor((fw - above) / 2), 2, above, above, "HeadlinePicture") end
		screens.popPlate(f, words, fw / 2, kind == "extra" and midH / 2 + 10 or math.floor(midH * 0.71), fw - 40, PHONE and 30 or 44, screens.POPUP_ART[kind])
		local t0 = os.clock()
		while not skipping and content.Parent and os.clock() - t0 < 2.2 do task.wait(0.05) end
		f:Destroy()
	end
	-- EXTRA TIME in an FCG Cup tie (MatchEngine CUP): the whistle at 90, 105 and 120. A kick off after the first two; after the
	-- last one the shootout is waiting (result.cupPens, mclock.pens).
	function mclock.extra(kind, minute)
		mclock.stop()
		mclock.at = minute
		sounds.on("halftime")
		say("", ({ extratime = "EXTRA TIME", extrahalf = "HALF TIME IN EXTRA TIME", pens = "PENALTIES" })[kind] .. string.format("  %d - %d", score.home, score.away), nil, THEME.accent)
		if not skipping then
			if in3D() and scene and scene.whistle then
				local ok, err = pcall(scene.whistle, speed == MATCH_PACE.FAST)
				if not ok then warn("[Whistle] " .. tostring(err)) end
			end
			local level = string.format("%s %d - %d %s", result.home, score.home, score.away, result.away)
			if kind == "extratime" then
				caption(level .. ". Extra time!", "Two halves of 15 minutes. Still level after that? Penalties!", THEME.accent)
				mclock.headline("extra", "Two halves of 15 minutes")
			elseif kind == "extrahalf" then
				caption(level, "15 minutes left.", THEME.accent)
				waitForGo("PLAY ON", 2)
			else
				caption(level .. " after extra time.", "It's penalties!", THEME.accent)
			end
		end
		mclock.go()
		if kind ~= "pens" and not skipping then
			sounds.on("kickoff")
			local side = kind == "extratime" and kickOffSide or kickOffSide == "home" and "away" or "home"
			mclock.sweep(function() playOn(side) mclock.kickOff(side) end, minute)
		end
	end

	-- PENALTY SHOOTOUT (Mark, 28 Dec; the rules are DuelServer's Pens): kick after kick, YOUR SHOT and YOUR SAVE turn about, with
	-- both rows of kicks where the match buttons were. The two clubs' colours stay shut between kicks, so it's one cut, not two.
	function mclock.pens()
		for _, b in ipairs({ shortB, normalB, fastB, skipB, viewB, subsB }) do b.Visible = false end
		bug.live = false
		if PHONE then
			phoneHud.abandoned = true -- (no MATCH CONTROLS)
			phoneHud.refresh()
		end
		for _, o in ipairs(controls:GetChildren()) do if o:IsA("TextLabel") then o.Visible = false end end -- (BALL / SHOTS / ON TARGET)
		clockT.Text = "PENS"
		caption(string.format("%s v %s, on penalties!", result.home, result.away), "Five kicks each. You shoot, then you save.", THEME.accent, homeColor)
		-- the kicks: between two players (result.shootout), or a cup tie's (result.cupPens: the match's own score stays as it was)
		local function kicksOf() return result.shootout or result.cupPens end
		local saved = { {}, {} } -- indexed by shooting side and absolute kick number
		local function inOf(kicks) local n = 0 for _, k in ipairs(kicks) do if k then n += 1 end end return n end
		local row = box(controls, 0, 0, W - pad * 2, btnH, THEME.header, "ShootoutRow")
		row.ZIndex = 20
		corner(row, 10)
		local function draw()
			row:ClearAllChildren()
			corner(row, 10)
			local S = kicksOf()
			local rw, scoreW = W - pad * 2, PHONE and 84 or 130
			local ds, dg = PHONE and 24 or 32, PHONE and 5 or 8
			local dotsW = S.kicks * (ds + dg)
			local nameW = math.floor((rw - scoreW) / 2 - dotsW - (PHONE and 34 or 40))
			-- Keep the pending kick visible, whichever team shoots first.
			local pending = result.pendingShot
			local mine = #S.mine + (pending and not pending.defend and 1 or 0)
			local theirs = #S.theirs + (pending and pending.defend and 1 or 0)
			local from = math.max(0, math.max(mine, theirs) - S.kicks)
			local s = text(row, inOf(S.mine) .. " - " .. inOf(S.theirs), (rw - scoreW) / 2, 0, scoreW, btnH, PHONE and 24 or 32, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			s.Name = "PensScore"
			s.ZIndex = 21
			for i, kicks in ipairs({ S.mine, S.theirs }) do
				local n = text(row, string.upper(i == 1 and result.home or result.away), i == 1 and 12 or rw - nameW - 12, 0, nameW, btnH, PHONE and 14 or 20, Color3.new(1, 1, 1), Enum.Font.GothamBlack,
					i == 1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right)
				n.Name = i == 1 and "PensHome" or "PensAway"
				n.TextWrapped = false -- (before TextScaled: see screens.popHead)
				n.TextScaled = true
				local cap = Instance.new("UITextSizeConstraint")
				cap.MaxTextSize = PHONE and 14 or 20
				cap.Parent = n
				n.ZIndex = 21
				local x0 = i == 1 and (rw - scoreW) / 2 - dotsW or (rw + scoreW) / 2 + dg
				for k = 1, S.kicks do
					local got = kicks[from + k]
					local d = box(row, x0 + (k - 1) * (ds + dg), (btnH - ds) / 2, ds, ds, got == true and THEME.good or got == false and THEME.bad or THEME.panel2, (i == 1 and "Mine" or "Theirs") .. k)
					d.ZIndex = 21
					corner(d, ds)
					local edge = Instance.new("UIStroke")
					local now = result.pendingShot and from + k == #kicks + 1 and (i == 1) == not result.pendingShot.defend
					edge.Color, edge.Thickness = now and THEME.accent or THEME.dim, now and 3 or 1
					edge.Parent = d
					if got ~= nil then -- (a tick or a cross as well as the colour)
						local isSave = not got and saved[i][from + k]
						local gloves = isSave and screens.mdsPic(d, "penalty", "saved", 1, 1, ds - 2, ds - 2, "SavedKick")
						if gloves then
							gloves.ZIndex = 22
						else
							local mark = text(d, got and "✓" or (isSave and "S" or "X"), 0, 0, ds, ds, PHONE and 15 or 20, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
							mark.ZIndex = 22
						end
					end
				end
			end
			score.home, score.away = result.homeGoals, result.awayGoals
			scoreT.Text = score.home .. " - " .. score.away
		end
		local held, between = nil, false
		local cuts = {
			enter = function(big)
				local c = held or mclock.enter(big)
				held = nil
				return c
			end,
			part = function(c)
				if between and result.pendingShot and not skipping then held = c else mclock.part(c) end
			end,
		}
		local function headline(kind, words)
			if skipping then return end
			held = held or mclock.enter(true)
			mclock.headline(kind, words)
		end
		dots.frozen = true
		if scene and scene.hold then pcall(scene.hold, true) end
		draw()
		headline(result.shootout and "shootout" or "pens", string.format("%s  V  %s", result.home, result.away))
		while content.Parent and result.pendingShot do
			local p = result.pendingShot
			local aim, stage
			if p.defend then aim, stage = yourSave(p, cuts) else aim, stage = yourShot(p, cuts) end
			if p.versus and not skipping then
				caption(string.format("Locked in! Waiting for %s...", result.duel and result.duel.with or "the other player"), "Then you'll both see it.", THEME.accent)
			end
			local ok, rest = pcall(function() return TakeShotRemote:InvokeServer(aim) end)
			if not (ok and rest) then
				if stage then stage.close() end
				caption("The shootout was finished without you.", "Check your coins on the CLUB screen.", THEME.bad, THEME.bad)
				abandoned = true
				break
			end
			result = rest
			local out = result.lastShot
			local function seen()
				if out and out.outcome == "save" then
					local S = kicksOf()
					local kicks = p.defend and S.theirs or S.mine
					if kicks[#kicks] == false then saved[p.defend and 2 or 1][#kicks] = true end
				end
				draw()
				if out then
					caption(string.format(({ goal = "GOAL! %s scores!", save = "SAVED! %s is denied!", post = "OFF THE POST! So close from %s!" })[out.outcome] or "MISSED! %s puts it past the goal!", p.who or "He"),
						result.pendingShot and (result.pendingShot.defend and "Your turn in goal next." or "Your turn to shoot next.") or nil, THEME.accent, p.defend and stripes.away or stripes.home)
				end
			end
			between = true
			if stage then
				stage.play(out, seen)
			elseif out and not skipping then -- (you never picked: he took it by himself)
				seen()
				local t0 = os.clock()
				while not skipping and content.Parent and os.clock() - t0 < 2 do task.wait(0.05) end
			end
			between = false
			local S = kicksOf()
			if result.pendingShot and #S.mine == #S.theirs and #S.mine == S.kicks then headline("sudden", "Level after " .. S.kicks .. "! One kick each until somebody wins") end
		end
		if held then mclock.part(held) end
		if not abandoned then draw() end
		dots.frozen = false
		if scene and scene.hold then pcall(scene.hold, false) end
		row:Destroy()
		if result.shootout then
			skipping = false
		else -- a cup tie: its numbers and MATCH DETAILS are back for full time
			for _, o in ipairs(controls:GetChildren()) do if o:IsA("TextLabel") then o.Visible = true end end
			if PHONE and not abandoned then
				phoneHud.abandoned = false
				phoneHud.refresh()
			end
		end
	end

	local quietSkip = 0 -- quiet spells still to leave out before the next one is shown
	if result.shootout then
		mclock.pens()
	elseif not result.first and PACK_ART.sports ~= "" and not skipping then
		mclock.sweep(function() mclock.kickOff(kickOffSide) end, 0, true)
	else
		mclock.kickOff(kickOffSide)
	end
	if result.derby and Data.art("derby-strip") ~= "" and not skipping then -- the TV strip: both names, for a few seconds
		local sw = math.floor(math.min((in3D() and sceneW or pitchW) * 0.8, 760))
		local sh = math.floor(sw * 168 / 1024)
		local strip = picture(content, Data.art("derby-strip"), pad + math.floor(((in3D() and sceneW or pitchW) - sw) / 2), midY + midH - sh - 10, sw, sh, "DerbyStrip")
		strip.ZIndex = 8
		for i, name in ipairs({ result.home, result.away }) do
			local t = text(strip, string.upper(name), math.floor(sw * (i == 1 and 0.08 or 0.55)), math.floor(sh * 0.2), math.floor(sw * 0.36), math.floor(sh * 0.6), 24, Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			t.ZIndex, t.TextScaled = 9, true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = PHONE and 18 or 30
			cap.Parent = t
			local edge = Instance.new("UIStroke")
			edge.Thickness, edge.Color = 2, Color3.fromRGB(10, 16, 40)
			edge.Parent = t
		end
		task.delay(5, function() strip:Destroy() end)
	end
	mclock.start()
	for minute = 1, result.shootout and 0 or 120 do
		if abandoned or minute > (result.last or 90) then -- (120: a cup tie that was level after 90)
			break
		end
		clockT.Text = minute .. "'"
		if bug.packProgress then bug.packProgress(minute) end
		if screens.livePitch then pcall(screens.livePitch.minute, minute, result.challenge == true) end -- LIVE PITCH: watchers stay in step
		if wantChanges then
			if mclock.wipe then mclock.uncover(minute) end
			wantChanges = false
			local late = (result.last or 90) - 5
			local tooLate = (result.minute or 0) > late or (result.pendingShot and (result.pendingShot.minute or 0) >= late)
			if tooLate and not skipping then -- the server has already played to the end: a sub now could never come on
				subsAlert(false)
				caption("Too late for changes now!", "The final whistle is nearly here.", THEME.dim, stripes.home)
			elseif not skipping then
				mclock.stop() -- the SUBS panel: the clock waits
				queued = teamTalk(true)
				mclock.go()
				subsAlert(false)
				if #queued.subs > 0 then
					local names = {}
					for _, sub in ipairs(queued.subs) do
						table.insert(names, sub.name)
					end
					caption("Changes made: " .. table.concat(names, ", ") .. " will come on in the next few minutes.", nil, THEME.good, stripes.home)
				end
			end
		end
		checkLegs(minute)
		for _, side in ipairs(attacksByMinute[minute] or {}) do
			st[side].attacks += 1
			for _, e in ipairs(result.efforts or {}) do -- (a shot from miles out: in the numbers, not worth stopping for)
				if e.minute == minute and e.side == side then
					st[side].shots += 1
					if e.on then st[side].onTarget += 1 end
				end
			end
			-- a spell on the ball that comes to nothing: only one in quietEvery gets a line
			local showIt = false
			if not byMinute[minute] and not skipping and not mclock.wipe then
				playOn(side)
				route = nil
				if speed.quietEvery > 0 and quietSkip <= 0 and (MATCH_PACE.skipQuiet <= 0 or result.duel) then -- (highlights have no filler)
					showIt, quietSkip = true, speed.quietEvery - 1
				else
					quietSkip -= 1
				end
			end
			if showIt then
				-- somebody new each time, and not the same rival twice running
				local man = someoneFrom(side, quietMan)
				local rival = man and nearestTo(otherSide(side), man.x, man.y, quietRival)
				if man and rival then
					quietMan, quietRival = man, rival
					scripted = true
					if carrier ~= man then
						passTo(man, 0.3)
					end
					runTo(rival, 1 - (side == "home" and man.x or 1 - man.x) - 0.05, man.y, true)
					local pick
					repeat
						pick = math.random(#QUIET)
					until pick ~= lastQuiet
					lastQuiet = pick
					local said = string.format(QUIET[pick], man.name, rival.name)
					caption(said, nil, THEME.dim, stripes[side])
					spotlight("ON THE BALL", man.name, side)
					lineSecs = readTime(said)
					if in3D() and scene and scene.onBall then pcall(scene.onBall, man.name, side, rival.name, lineSecs * 0.6) end
					hold("line", 0.6)
					if in3D() and scene and scene.onBall then pcall(scene.onBall, rival.name, otherSide(side), nil, lineSecs * 0.5, nil, nil, string.find(said, "heads it", 1, true) ~= nil) end
					give(rival) -- and he loses it, just like the caption says
					letGo()
					scripted = false
					hold("line", 0.4)
				end
			end
		end
		-- the list is read afresh each time: half time and your shots bring more of the match
		local i, shotsHere, steppedHere, smalls = 0, 0, false, 0
		while true do
			i += 1
			local ev = (byMinute[minute] or {})[i]
			if not ev then
				local p = result.pendingShot
				if not p and not steppedHere and result.minute == minute and not result.halfTime
					and (minute < (result.last or 90) or (result.duel and result.duel.waiting)) then -- (his last-minute shot: wait for it)
					-- the server has played this far: ask for the next few minutes (and send your changes)
					steppedHere = true
					i -= 1
					local send = queued
					queued = nil
					local ok, rest = pcall(function()
						return mclock.ask(PlayOnRemote, send)
					end)
					if ok and rest then
						result = rest
						regroup(result)
						continue
					end
					caption("The match was finished without you.", "Check your results on the CLUB screen.", THEME.bad, THEME.bad)
					abandoned = true
				elseif p and p.shootout and p.minute == minute then -- (sent from 115 on: not until the 120 minutes have been seen)
					if mclock.wipe then mclock.uncover(minute) end
					mclock.stop()
					mclock.pens()
					mclock.go()
				elseif p and p.minute == minute and (shotsHere == 0 or (p.freekick and shotsHere == 1)) then
					-- (a free kick you chose to SHOOT is a second stop in the same minute: the shot itself)
					shotsHere += 1
					i -= 1
					local aim, stage
					mclock.stop() -- the game waits for you: so does the clock
					-- ...and so does the play: the flat dots and the 3D men stand still until you pick (Mark, 19 Dec)
					dots.frozen = true
					if scene and scene.hold then pcall(scene.hold, true) end
					if p.choice then
						if mclock.wipe then mclock.uncover(minute, "home") end
						aim = yourChoice(p) -- a quick choice: just the button you pressed (or nil)
					elseif p.defend then
						aim, stage = yourSave(p, mclock)
					else
						aim, stage = yourShot(p, mclock)
					end
					if p.versus and not skipping then
						caption(string.format("Locked in! Waiting for %s...", result.duel and result.duel.with or "the other player"), "Then you'll both see it.", THEME.accent)
					end
					local ok, rest = pcall(function()
						return TakeShotRemote:InvokeServer(aim)
					end)
					if ok and rest then
						result = rest
						regroup(result)
						if stage then
							-- a save you didn't dive for is still shown, as the stats decided it
							stage.play((aim or p.defend) and result.lastShot)
						end
						dots.frozen = false
						if scene and scene.hold then pcall(scene.hold, false) end
						mclock.go()
						continue
					end
					dots.frozen = false
					if scene and scene.hold then pcall(scene.hold, false) end
					mclock.go()
					if stage then
						stage.close()
					end
					caption("The match was finished without you.", "Check your results on the CLUB screen.", THEME.bad, THEME.bad)
					abandoned = true
				end
				break
			end
			-- SHORT MATCH: left out. It's gone through as SKIP does (the numbers, Key Moments, the scoreboard), all in one go
			local leftOut = mclock.small(byMinute[minute], i)
			if leftOut then
				skipping = true
				smalls += 1
			end
			-- a sub or a tactic straight after half time, with the colours still shut for the next minute's scene (3.9 s of it was
			-- played behind them): open on the kick off first. The same for anything else that isn't what they're shut for.
			if leftOut then -- (the colours stay as they are)
			elseif mclock.wipe and i - smalls > 1 then
				local c = mclock.wipe
				mclock.wipe = nil
				mclock.part(c)
			elseif mclock.wipe and not mclock.opens(minute) then
				mclock.uncover(minute, ev.side)
			end
			if ev.kind == "halftime" then
				mclock.stop() -- half time: the clock waits for the second half
				mclock.at = 45 -- (long lines had run it on to 57: the second half's first minutes flew by, no kick off seen)
				say("", string.format("HALF TIME  %d - %d", score.home, score.away), nil, THEME.accent)
				sounds.on("halftime")
				if not skipping then bug.half(true) end
				if not skipping and sounds.bed then
					-- half time: the singing dies down to a murmur, back up for the second half
					sounds.crowd(nil)
					sounds.bed("crowd_murmur", 2.5)
				end
				if not skipping and in3D() and scene and scene.whistle then
					local ok, err = pcall(scene.whistle, speed == MATCH_PACE.FAST)
					if not ok then warn("[Whistle] " .. tostring(err)) end
				end
				if not skipping then
					clockT.Text = "HALF TIME"
					caption(string.format("Half time: %s %d - %d %s", result.home, score.home, score.away, result.away),
						result.halfTime and "Change your style or make subs, then press 2ND HALF." or "Press 2ND HALF when you're ready.")
					lineUp()
					mclock.whistle("halftime")
				end
				if result.halfTime then
					-- your team talk, then the server plays the second half
					local changes = skipping and (queued or {}) or teamTalk(false)
					queued = nil
					subsAlert(false)
					local ok, rest = pcall(function()
						return mclock.ask(SecondHalfRemote, changes)
					end)
					if ok and rest then
						result = rest
						regroup(result)
					else
						caption("The match was finished without you.", "Check your results on the CLUB screen.", THEME.bad, THEME.bad)
						abandoned = true
						mclock.go()
						break
					end
				else
					waitForGo("2ND HALF", speed.halfTime)
				end
				mclock.go()
				bug.half(false)
				sync3D()
				if sounds.bed then sounds.bed(nil) end
				if not skipping then
					sounds.crowd(in3D() and "3D" or "flat")
					sounds.on("kickoff")
					mclock.sweep(function()
						playOn(kickOffSide == "home" and "away" or "home") -- the side that didn't start the match
						mclock.kickOff(kickOffSide == "home" and "away" or "home")
					end, minute, "crowd")
				end
			elseif ev.kind == "extratime" or ev.kind == "extrahalf" or ev.kind == "pens" then
				mclock.extra(ev.kind, minute)
			elseif ev.kind == "score" then
				-- the score line after a goal: the scoreboard shows it
				continue
			elseif ev.kind == "choice" then
				-- a quick choice: what's on (setup), what you called (call), how it ended (end)
				local CHOICE_HEADS = { freekick = "FREE KICK", corner = "CORNER", counter = "COUNTER", pressure = "PRESSURE",
					allout = "LATE ON", tenmen = "10 MEN", penalty = "PENALTY" }
				local CALL_LABELS = { SHOOT = "Shoot!", CROSS = "Cross", SHORT = "Short", NEAR = "Near post", FAR = "Far post", RUN = "Run at them",
					WIDE = "Pass wide", WAIT = "Wait for support", PLAYOUT = "Play it out", HOOF = "Hoof it", ALLOUT = "All out attack!",
					CALM = "Keep calm", ATTACK = "Attack!", TIGHT = "Keep it tight" }
				if ev.step == "call" then
					say(minute .. "'", "CALL", CALL_LABELS[ev.call] or ev.call or "", THEME.accent, ev.side)
				elseif ev.step == "setup" and CHOICE_HEADS[ev.call] then
					say(minute .. "'", CHOICE_HEADS[ev.call], ev.who or clubNames[ev.side], THEME.accent, ev.side)
				end
				if not skipping and ev.step == "setup" and (ev.call == "freekick" or ev.call == "penalty") then
					-- WHISTLE AT OTHER STOPS: the foul. The ref blows up in 3D (penalty: its pop-up has the whistle sound)
					mclock.foul({ side = ev.side, who = ev.fouled or ev.who, by = ev.by, spot = ev.call, text = ev.text })
					if ev.call == "freekick" and not skipping then sounds.on("whistle") end
					if not skipping and in3D() and scene and scene.whistle then
						local ok, err = pcall(scene.whistle, speed == MATCH_PACE.FAST)
						if not ok then warn("[Whistle] " .. tostring(err)) end
					end
				end
				if not skipping and ev.step == "setup" and (ev.call == "penalty" or ev.call == "freekick") then
					-- CARD-STYLE POP-UPS (JOBS): PENALTY! with the taker's card and their keeper's, the whistle.
					-- FREE KICK: "FOUL!  FREE KICK" with the taker's card, before the choice card (Mark's play test, 21 Dec)
					local stop = result.pendingShot
					local secs = ev.call == "freekick" and math.min(speed.card or 2.5, 2) or speed.card or 2.5
					mclock.stop()
					local pop, wasClosed = cardPopup({ kind = ev.call, side = ev.side, who = ev.who or (stop and stop.who), keeper = stop and stop.keeper }, secs)
					if ev.call == "penalty" then sounds.on("whistle") end
					local t0 = os.clock()
					while os.clock() - t0 < secs and not wasClosed() and not skipping and content.Parent do
						task.wait(0.05)
					end
					pop:Destroy()
					mclock.go()
				end
				-- 3D: corners and free kicks are set up on the pitch; other lines give the named man the ball
				if not skipping and in3D() and scene then
					if ev.step == "setup" and (ev.call == "corner" or ev.call == "freekick") and scene.setPiece then
						mclock.stop()
						mclock.sweep(function() scene.setPiece(ev.call, ev.side, ev.who, ev.header) end)
						mclock.go()
					elseif ev.step == "call" and scene.deliver and (ev.call == "NEAR" or ev.call == "FAR" or ev.call == "CROSS" or ev.call == "SHORT") then
						-- your call played out: the corner / free kick is delivered where you picked. The words first, so they're
						-- up while the ball is in the air and he can hit it as it arrives
						if ev.who then spotlight("YOUR CALL", ev.who, ev.side) end
						caption(ev.text, nil, THEME.accent, stripes[ev.side])
						-- (ev.who is the man taking it: it goes to the man who has the shot off it)
						local shot = byMinute[minute][i + 1]
						local to = MATCH_PACE.crossed(shot) and shot.who or ev.who
						-- a cross that comes to nothing: the man in the next line heads it clear, there and then
						local clear = shot and shot.step == "end" and shot.who and ev.call ~= "SHORT" and shot.who or nil
						local ok, err = pcall(scene.deliver, ev.call, ev.side, to, speed == MATCH_PACE.FAST, clear)
						if not ok then warn("[Deliver] " .. tostring(err)) elseif clear then shot.cleared = err end
					elseif ev.who and scene.onBall and not ev.cleared then
						pcall(scene.onBall, ev.who, ev.side, nil, 3, ev.step == "end", ev.step == "call" and ev.call == "HOOF")
					end
				end
				if not skipping and not (ev.step == "call" and MATCH_PACE.crossed(byMinute[minute][i + 1])) then
					if ev.who then
						spotlight(ev.step == "setup" and (CHOICE_HEADS[ev.call] or "YOUR CALL") or ev.step == "call" and (ev.side == "away" and "THEIR CALL" or "YOUR CALL") or "ON THE BALL", ev.who, ev.side)
					end
					caption(ev.text, nil, ev.step == "call" and THEME.accent or nil, stripes[ev.side])
					lineSecs = readTime(ev.text)
					-- the setup line stays up under the choice card, so no wait for it here
					local stop = result.pendingShot
					local cardNext = ev.step == "setup" and stop and stop.minute == minute and byMinute[minute][i + 1] == nil
					if not cardNext then
						hold("line", ev.step == "end" and speed.endHold or ev.step == "call" and speed.callHold or 1)
					end
				end
			elseif ev.kind == "card" then
				-- a booking: a yellow (or red) card pops up; a man sent off leaves the pitch
				local red = ev.card == "red"
				local cardColour = red and THEME.bad or Color3.fromRGB(255, 210, 60)
				say(minute .. "'", red and "RED" or "BOOKED", ev.who or clubNames[ev.side], cardColour, ev.side)
				table.insert(cards[ev.side], { name = ev.who or "", red = red })
				updateScorers(ev.side)
				if ev.dive then mclock.dive(ev, minute, true) end -- booked for diving: the dive, then the card
				if not skipping and ev.against then -- the foul he's booked for, then the card
					mclock.foul({ side = ev.side == "home" and "away" or "home", who = ev.against, by = ev.who, text = ev.text })
				end
				if red then dots.sendOff(ev.side, ev.who or "") end
				if not skipping then
					spotlight(red and "SENT OFF!" or "BOOKED!", ev.who, ev.side, cardColour)
					caption(ev.text, ev.why, cardColour, stripes[ev.side])
					-- the pop-up (both views) and, in 3D, the ref on the pitch behind it: play and the clock stop
					local secs = (speed.card or 2.5) * (red and 1.4 or 1)
					mclock.stop()
					-- in 3D the ref on the pitch shows the card (Mark 20 Dec: "the game version is better"): nothing over him, the
					-- headline at the top and the hand with the card in the corner
					local pop, wasClosed = cardPopup(ev, secs)
					sounds.on("booking")
					if ev.card == "red" and ev.who then
						-- the 3D view takes him off in scene.booking; if that isn't showing now (2D LITE), tell it
						dots.reds3D = dots.reds3D or {}
						table.insert(dots.reds3D, { ev.side, ev.who })
						result.reds3D = dots.reds3D
						if scene and scene.sendOff and not in3D() then pcall(scene.sendOff, ev.side, ev.who) end
					end
					local acted = true
					if in3D() and scene and scene.booking then
						acted = false
						task.spawn(function()
							local okB, err = pcall(scene.booking, ev, speed == MATCH_PACE.FAST, secs)
							if not okB then warn("[Booking3D] " .. tostring(err)) end
							acted = true
						end)
					end
					local t0 = os.clock()
					while os.clock() - t0 < math.max(secs, readTime(ev.text, ev.why)) and not wasClosed() and not skipping and content.Parent do
						task.wait(0.05)
					end
					if pop then pop:Destroy() end
					while not acted and not skipping and os.clock() - t0 < secs + 2 do task.wait(0.05) end
					if in3D() then mclock.seen = math.max(mclock.seen or 0, os.clock() + ((speed == MATCH_PACE.FAST or speed.wipeStay) and 1 or 2)) end -- the free kick is seen before the next cut
					mclock.go()
				end
			elseif ev.kind == "offside" then
				mclock.offside(ev, minute)
			elseif ev.kind == "dive" then
				mclock.dive(ev, minute)
			elseif ev.kind == "injury" or ev.kind == "sub" or ev.kind == "tactic" then
				local hurt = ev.kind == "injury"
				if hurt and ev.player then -- he limps from now on (MatchDay scene.injured), in a 3D view built later too
					dots.hurt3D = dots.hurt3D or {}
					table.insert(dots.hurt3D, { ev.side, ev.player })
					result.hurt3D = dots.hurt3D
					if not skipping then mclock.injury(ev) end
					if scene and scene.injured then pcall(scene.injured, ev.side, ev.player) end
				end
				if ev.kind == "sub" then
					swapDot(ev.side, ev.off, ev.on)
				end
				local whose = ev.side == "home" and THEME.text or THEME.dim
				say(minute .. "'", hurt and "HURT" or ev.kind == "sub" and "SUB" or "TACTICS", ev.player or ev.on or clubNames[ev.side], hurt and THEME.bad or THEME.accent, ev.side)
				if not skipping then
					local why = hurt and "He'll play on, but not at his best." or nil
					caption(ev.text, why, hurt and THEME.bad or whose, stripes[ev.side])
					if ev.kind == "tactic" then mclock.sticker("tactic", ev.side) end
					lineSecs = readTime(ev.text, why)
					if (hurt or ev.kind == "sub") and not ev.popped then
						-- CARD-STYLE POP-UPS (JOBS): INJURED! / SUBSTITUTION as sticker cards. Subs made together
						-- (half time) share one card: the rest are listed under the first pair. Theirs are shorter.
						local show = { kind = ev.kind, side = ev.side, player = ev.player, on = ev.on, off = ev.off }
						if ev.kind == "sub" then
							show.more = {}
							local list = byMinute[minute] or {}
							for j = i + 1, #list do
								local e2 = list[j]
								if e2.kind == "sub" and e2.side == ev.side then
									e2.popped = true
									table.insert(show.more, { off = e2.off, on = e2.on })
								elseif e2.kind ~= "tactic" then
									break
								end
							end
						end
						local mine = ev.side == "home"
						if ev.kind == "sub" then sounds.on("sub") end -- the stadium announcer (Mark 21 Dec)
						local secs = (speed.card or 2.5) * ((ev.kind == "sub" and not mine) and 0.6 or 1)
						mclock.stop()
						local pop, wasClosed = cardPopup(show, secs)
						local t0 = os.clock()
						while os.clock() - t0 < math.max(secs, lineSecs) and not wasClosed() and not skipping and content.Parent do
							task.wait(0.05)
						end
						pop:Destroy()
						mclock.go()
					elseif hurt or ev.kind == "sub" then
						spotlight(hurt and "INJURED!" or "ON HE COMES", ev.player or ev.on, ev.side, hurt and THEME.bad or THEME.good)
						hold("line", 0.5)
					else
						hold("line")
					end
				end
			elseif ev.kind == "forfeit" then -- the other one's left: it's over
				say(minute .. "'", "MATCH OVER", clubNames[ev.side], THEME.accent, ev.side)
				if not skipping then
					caption(ev.text, nil, THEME.accent, stripes[ev.side])
					lineSecs = readTime(ev.text)
					hold("line")
				end
			elseif ev.kind == "buildup" then
				-- Only the last few lines of a move are shown (MATCH_PACE): goalSteps before a goal,
				-- yourSteps before your shot or save, bigChanceSteps before the engine's long moves
				-- that come to nothing, chanceSteps before the rest. The ones left out change nothing.
				local list = byMinute[minute]
				local first, last = i, i
				while first > 1 and list[first - 1].kind == "buildup" and list[first - 1].side == ev.side do
					first -= 1
				end
				while list[last + 1] and list[last + 1].kind == "buildup" and list[last + 1].side == ev.side do
					last += 1
				end
				local runN, k, after = last - first + 1, i - first + 1, list[last + 1]
				local pending = result.pendingShot
				local yoursNext = not after and pending and pending.minute == minute and ev.side == (pending.defend and "away" or "home")
				local allowed = (yoursNext or (after and after.yours)) and speed.yourSteps
					or (after and after.kind == "goal") and speed.goalSteps
					or runN >= 3 and speed.bigChanceSteps or speed.chanceSteps
				local firstShown = math.max(1, runN - allowed + 1)
				if not skipping and k >= firstShown then
					-- who is this move heading for?
					local shooter
					for j = i, #byMinute[minute] do
						local later = byMinute[minute][j]
						if later.side == ev.side and later.kind ~= "buildup" then
							shooter = dots[ev.side][later.who or ""]
							break
						end
					end
					local waiting = result.pendingShot
					if not shooter and waiting and waiting.minute == minute and ev.side == (waiting.defend and "away" or "home") then
						shooter = dots[ev.side][waiting.who]
					end
					ev.fresh = k == firstShown
					if ev.fresh then
						route = nil
					end
					spotlight(STEP_HEAD[ev.step] or "ON THE BALL", ev.who, ev.side)
					caption(ev.text, ev.why, nil, stripes[ev.side])
					lineSecs = readTime(ev.text, ev.why)
					-- 3D: the man named in the line has the ball (Mark, 20 Dec: "no connection to the actual game")
					if in3D() and scene and scene.onBall then pcall(scene.onBall, ev.who, ev.side, ev.against, lineSecs) end
					actOut(ev, shooter)
				end
			elseif ev.kind == "goal" then
				mclock.stop() -- the goal and the celebration don't eat the half
				lastGoal = ev
				if in3D() and not ev.yours then
					mclock.near(ev.side)
					if not MATCH_PACE.crossed(ev) then caption(MATCH_PACE.runLine(ev), nil, nil, stripes[ev.side]) end
					scene.shot(ev, speed == MATCH_PACE.FAST, false, function(headed)
						if not skipping then caption(MATCH_PACE.leadLine(ev, headed), nil, nil, stripes[ev.side]) end
					end)
					-- no replay any more (Mark, 19 Dec: "they just look like you scored 2 goals")
				end
				-- CELEBRATION POP-UP (Mark, 19 Dec: "the big screen pop up celebration clear view... use card graphics
				-- and team kits"): our goal = the scorer's own sticker card, big in the middle, and the 3D player on it
				-- does your picked celebration in today's kit (CardPlayer.celebrate). Both views; tap to close.
				-- NORMAL about 3.2 s, FAST 1.6 s, SKIP never. In 3D the stadium celebration plays behind it (its wee
				-- side window is off). Looks only.
				-- the goal first (shot, net, GOAL!, score), THEN the celebration (Mark, 20 Dec: "the celebration shows up
				-- before the goal is scored")
				-- THEIR GOAL CELEBRATES TOO (Mark, 21 Dec: "computer team too"): their scorer does a move picked at
				-- random (the same man always does the same one), in their kit. Ours = your picked move.
				if Celebs and ev.side == "away" and not ev.celebKey and not speed.short then -- (SHORT: only yours)
					local moves = {}
					for _, m in ipairs(Celebs.MOVES or {}) do if not m.finale then table.insert(moves, m.key) end end
					if #moves > 0 then
						local h = 0
						for i = 1, #(ev.who or "") do h = (h * 31 + string.byte(ev.who, i)) % 1000003 end
						ev.celebKey = moves[h % #moves + 1]
					end
				end
				if ev.side == "home" then ev.celebKey = screens.celebOf(ev.who, result.homeXI) end
				if not skipping and not result.watch and Celebs and CardPlayer.celebrate and ev.who and ev.celebKey and findSticker(ev.who, ev.side) then
					ev.celebPopped = true -- the celebration card comes next, so no flat GOAL card as well
				end
				showGoal(ev, minute)
				local popDone = true
				if not skipping and not result.watch and Celebs and CardPlayer.celebrate and ev.celebKey then
					(function()
						local pick = ev.celebKey
						local mv
						for _, m in ipairs(Celebs.MOVES or {}) do if m.key == pick then mv = m end end
						if not mv and Celebs.FINALE and Celebs.FINALE.key == pick then mv = Celebs.FINALE end
						local entry = ev.who and findSticker(ev.who, ev.side)
						if not (mv and entry) then return end
						local fast = speed == MATCH_PACE.FAST
						local secs = fast and 1.6 or 3.2
						if mv.finale then secs = fast and 2.4 or 4.4 end
						local calm = GuiService.ReducedMotionEnabled
						-- Mark, 20 Dec: "make the celebration more prominent, remove the card frame, just keep the
						-- player and celebration as big as will allow and use the goal graphic". No panel and no
						-- sticker card: GPT's GOAL! burst across the top, the scorer celebrating as big as the room
						-- between the scoreboard and the buttons allows, his name and the move under him.
						-- 3D (Mark's play test, 21 Dec: "the celebration plays out on the pitch, but it gets covered by the
						-- 3D animation that pops up for the goal... they're both doing exactly the same thing"): the scorer
						-- already celebrates on the pitch (scene.celebrate below), so here only a GOAL! banner at the top
						-- with his name and the move, no second scorer over the middle. Flat view: the big pop-up as before.
						local banner = in3D() and scene and scene.celebrate and true or false
						local top = 4
						local popH = math.max(120, controlsY - top - 4)
						local aside = nil
						local bw = math.max(120, W - 8)
						local burstH = math.floor(math.min(popH * 0.3, bw / 2))
						local tagH = math.max(18, math.floor(popH * (PHONE and 0.11 or 0.09)))
						if banner then
							burstH = PHONE and 84 or 136
							tagH = PHONE and 24 or 30
							popH = burstH + tagH + 12
						elseif not PHONE then
							-- 2D on a computer: over the flat pitch only (Mark, 25 Dec: "the 2D view seems to mess stuff up": he stood on
							-- top of the scorer's picture beside the pitch, and his name lay over the buttons)
							top = 18 + bug.h + 8 + (bug.contest and 34 or 0)
							popH = midY + midH - top - 6
							bw = pitchW - 12
							burstH = math.floor(math.min(popH * 0.3, bw / 2))
						elseif W - (bug.x + bug.w) - 16 > 200 then
							-- 2D on a phone: right of the score box and above the words, like the other pop-ups (it lay over both)
							aside = bug.x + bug.w + 8
							popH = cap.Position.Y.Offset - top - 6
							bw = W - aside - 8
							burstH = math.floor(math.min(popH * 0.3, bw / 2))
						end
						local viewY = banner and burstH + 6 or math.floor(burstH * 0.7) -- tucked up under the burst (only sky up there)
						local viewH = banner and 0 or popH - viewY - tagH - 6
						local viewW = math.min(bw, math.floor(viewH * 1.25))
						local pop = Instance.new("TextButton")
						pop.Name = banner and "GoalBanner" or "CelebrationPopup"
						pop.Text = ""
						pop.AutoButtonColor = false
						pop.BackgroundTransparency = 1
						pop.Size = UDim2.fromOffset(bw, popH)
						pop.AnchorPoint = Vector2.new(0.5, 0)
						-- (right of the score box, so the new score and who it's against can be read)
						local clear = bug.x + bug.w + 8
						if aside then
							pop.Position = UDim2.fromOffset(aside + math.floor(bw / 2), top)
						elseif banner and W - clear > 200 then
							bw = W - clear - 8
							pop.Size = UDim2.fromOffset(bw, popH)
							pop.Position = UDim2.fromOffset(clear + math.floor(bw / 2), top)
						else
							pop.Position = UDim2.fromOffset(banner and math.floor(W / 2) or PHONE and math.floor(W / 2) or pad + math.floor(pitchW / 2), top)
						end
						pop.ZIndex = 49 -- over the pitch, dots and names (Sibling layering); under a quick-choice card (50)
						pop.Parent = content
						local scale = Instance.new("UIScale")
						scale.Scale = calm and 1 or 0.6
						scale.Parent = pop
						-- the player: his own see-through 3D window (no card round him)
						local view = Instance.new("ViewportFrame")
						view.Name = "Celebrating"
						view.BackgroundTransparency = 1
						view.AnchorPoint = Vector2.new(0.5, 0)
						view.Position = UDim2.new(0.5, 0, 0, viewY)
						view.Size = UDim2.fromOffset(viewW, viewH)
						view.ZIndex = 31
						view.Visible = not banner
						view.Parent = pop
						-- GOAL! over the top of his window, in the same letters as the other pop-ups, gently pulsing
						local burst = screens.popHead(pop, screens.POPUP_ART[ev.side == "home" and "goal" or "theirs"], bw / 2, (banner or aside) and 6 or 0, math.min(bw, burstH * 3.4), burstH) -- (6 down: its top was cut off on a phone)
						burst.Name = "Burst"
						local beat = Instance.new("UIScale")
						beat.Parent = burst
						local keeper = entry.player.pos == "GK"
						local ours = ev.side == "home"
						local strip = ours and (keeper and result.homeKeeperKit or result.homeKit)
							or (keeper and result.awayKeeperKit or result.awayKit)
						local theirCrest = ours and result.homeCrest or result.awayCrest
						local crest = type(theirCrest) == "table" and not theirCrest.name
							and Badge.rects(Data.style(theirCrest), 12) or nil
						-- under him: the scorer's name and the move, on the same plate as the other match pop-ups
						local words = screens.popPlate(pop, (ev.who or "") .. "  ★ " .. tostring(mv.name or "") .. ((banner or PHONE) and " ★" or ""),
							bw / 2, viewY + viewH + 2, bw - 10, tagH, screens.POPUP_ART[ours and "goal" or "theirs"])
						words.Name = "GoalWords"
						words.ZIndex = 32
						local closed = false
						pop.Activated:Connect(function() closed = true end)
						if scene then scene.noPip = true end
						popDone = false
						if not calm then
							TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
						end
						task.spawn(function()
							task.spawn(function()
								local t0 = os.clock()
								while pop.Parent and not calm do
									beat.Scale = 1 + 0.05 * math.sin((os.clock() - t0) * 7)
									RunService.RenderStepped:Wait()
								end
							end)
							if banner then
								-- up while the pitch celebration plays (it sets ev.celebDone), at most a few seconds more
								local t0 = os.clock()
								while not (ev.celebDone or closed or skipping or not content.Parent) and os.clock() - t0 < secs + 3 do
									task.wait(0.05)
								end
							else
								local okC, err = pcall(CardPlayer.celebrate, view, entry,
									{ kit = strip, keeper = keeper, crest = crest, crestSamples = crest and 12 or nil }, mv,
									{ fast = fast, seconds = secs, noTurf = true, stop = function() return closed or skipping or not content.Parent end })
								if not okC then warn("[CelebrationPopup] " .. tostring(err)) end
							end
							if not calm and pop.Parent and not skipping then
								TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 }):Play()
								task.wait(0.2)
							end
							pop:Destroy()
							popDone = true
						end)
						ev.celebPopped = true
					end)()
				end
				-- our goal (your shot too): the scorer does your picked celebration. Looks only.
				-- Not when skipping (in3D is false then); FAST gets the quick version.
				if in3D() and scene.celebrate and not result.watch then
					local pick = ev.celebKey
					if pick then
						local ok, err = pcall(scene.celebrate, ev, pick, speed == MATCH_PACE.FAST, speed.celebrate)
						if not ok then warn("[Celebrate] " .. tostring(err)) end
					end
				end
				ev.celebDone = true -- the GOAL! banner (3D) comes down with it
				while not popDone and content.Parent do task.wait() end
				-- HAT-TRICK! (PR #48): your scorer's third goal of the match
				if ev.side == "home" and ev.who and not skipping and not result.watch then
					local goals = 0
					for _, sc in ipairs(scorers.home) do if sc.name == ev.who then goals += 1 end end
					if goals == 3 then
						local secs = speed.card or 2.5
						local pop, wasClosed = cardPopup({ kind = "hattrick", side = "home", who = ev.who }, secs)
						local t0 = os.clock()
						while os.clock() - t0 < secs and not wasClosed() and not skipping and content.Parent do task.wait(0.05) end
						pop:Destroy()
					end
				end
				say(minute .. "'", "GOAL", ev.who or clubNames[ev.side], ev.side == "home" and THEME.good or THEME.bad, ev.side, true)
				mclock.go()
			else
				local saved = ev.kind == "save"
				st[ev.side].shots += 1
				if saved then
					st[ev.side].onTarget += 1
				end
				updateStats()
				say(minute .. "'", saved and "SAVED" or "MISSED", ev.who or clubNames[ev.side], THEME.draw, ev.side)
				if not skipping then
					-- a save is the keeper's moment, a miss is the shooter's
					local other = ev.side == "home" and "away" or "home"
					if not ev.yours then mclock.near(ev.side) end
					-- first the shot ("X shoots..."), then the result once it's been played out
					spotlight("SHOT!", ev.who, ev.side)
					-- (3D: he's still on his way to it, so "shoots..." waits until he hits it)
					if not MATCH_PACE.crossed(ev) then
						caption((in3D() and not ev.yours) and MATCH_PACE.runLine(ev) or MATCH_PACE.leadLine(ev), nil, nil, stripes[ev.side])
					end
					lineSecs = readTime(ev.text, ev.why)
					-- sounds: ooh (not on FAST) and a clang off the post; in 3D after the shot (MatchDay does
					-- the kick and the post), flat as the dot's shot arrives. Your shot/save's 3D did its own post.
					local show3D = in3D() and not ev.yours
					if not show3D then
						sounds.on(saved and "save" or "miss", { post = not ev.yours and string.find(ev.text or "", "post") ~= nil, wood = string.find(ev.text or "", "post") ~= nil, at = 0.3 })
					end
					actShot(ev)
					if show3D then
						scene.shot(ev, speed == MATCH_PACE.FAST, false, function(headed)
							if not skipping then caption(MATCH_PACE.leadLine(ev, headed), nil, nil, stripes[ev.side]) end
						end)
						sounds.on(saved and "save" or "miss", { wood = string.find(ev.text or "", "post") ~= nil }) -- (the 3D view plays the post itself; the crowd's "ooh" goes with it)
					else
						task.wait(speed == MATCH_PACE.FAST and 0.3 or 0.45) -- the dot's shot gets there
					end
					spotlight(saved and "SAVED!" or "MISSED!", saved and ev.against or ev.who, saved and other or ev.side, THEME.draw)
					caption(ev.text, ev.why, THEME.draw, stripes[ev.side])
					if not (saved and ev.yours and ev.side == "away") then mclock.sticker(saved and "save" or "miss", saved and other or ev.side) end -- (WHAT A SAVE! has its own)
					local shownAt = os.clock()
					-- 3D: after a save the keeper has it
					if saved and in3D() and scene and scene.onBall and ev.against then pcall(scene.onBall, ev.against, other, nil, 2.5) end
					holdSince(shownAt) -- the result gets its own reading time
					-- WHAT A SAVE! (PR #48): only when YOU made the save (YOUR SAVE), the keeper's card
					if saved and ev.yours and ev.side == "away" and ev.against and not result.watch then
						local secs = (speed.card or 2.5) * 0.8
						mclock.stop()
						local pop, wasClosed = cardPopup({ kind = "save", side = "home", who = ev.against }, secs)
						local t0 = os.clock()
						while os.clock() - t0 < secs and not wasClosed() and not skipping and content.Parent do task.wait(0.05) end
						pop:Destroy()
						mclock.go()
					end
					-- the keeper starts again
					local keeper = keeperFor(other)
					letGo()
					route = nil
					if keeper then
						give(keeper)
					end
					scripted = false
				end
			end
			if leftOut then skipping = false end
			if leftOut and ev.kind == "goal" then caption(string.format("%s scores! %d - %d", ev.who or clubNames[ev.side], score.home, score.away), nil, nil, stripes[ev.side]) end
		end
		updateStats()
		sync3D()
		if not skipping and sounds.crowdMode then
			sounds.crowd(in3D() and "3D" or "flat")
			-- the home end breaks into song now and then, while they're level or winning
			local chantAt = MatchSnd.mod and MatchSnd.mod.CHANT_MINUTES
			-- (level or winning: yours; losing, or their minutes: their end sings their club's song)
			local awayAt = MatchSnd.mod and MatchSnd.mod.AWAY_CHANT_MINUTES or {}
			if chantAt and speed ~= MATCH_PACE.FAST and not result.watch then
				if chantAt[minute] and score.home >= score.away then
					sounds.on("chant")
				elseif chantAt[minute] or awayAt[minute] then
					sounds.on("awaychant")
				end
			end
		end
		-- wait for the match clock to reach the next minute (none if a long line has already used the time)
		local perMinute = (speed.half or 45) / 45
		if mclock.quiet(minute) then continue end -- a quiet spell: straight on to the next bit of commentary
		if in3D() and scene.restarting and scene.restarting() then
			-- after a goal: everyone back on his kick off spot, under the colours
			mclock.stop()
			local shut = mclock.sweep(function() scene.minute(minute, (attacksByMinute[minute] or {})[1], 0.03) end, minute)
			mclock.go()
			if shut then
				mclock.at = math.max(mclock.at, minute)
				continue
			end
		end
		if in3D() then
			scene.minute(minute, (attacksByMinute[minute] or {})[1], math.clamp((minute - mclock.at) * perMinute, 0.03, perMinute))
		end
		while not skipping and not abandoned and mclock.at < minute and content.Parent do
			task.wait()
		end
	end
	if bug.packCard then bug.packCard:Destroy() end
	if mclock.conn then mclock.conn:Disconnect() end
	if mclock.wipe then mclock.wipe.frame:Destroy() end

	if abandoned then
		sounds.crowd(nil)
  if PHONE then phoneHud.abandoned=true;phoneHud.refresh() end
		shortB.Visible, normalB.Visible, fastB.Visible, skipB.Visible, viewB.Visible, subsB.Visible = false, false, false, false, false, false
		goB.Text = "CONTINUE"
		goB.Visible = true
		locked = false
		goB.MouseButton1Click:Connect(function()
			show("CLUB")
		end)
		return
	end

	--------------------------------------------------------
	-- Full time
	--------------------------------------------------------
	-- Give the result UI its own Luau register budget.
	local function finishMatch()
		score.home, score.away = result.homeGoals, result.awayGoals
		scoreT.Text = score.home .. " - " .. score.away
		clockT.Text = result.shootout and "PENS" or "FULL TIME"
		sounds.crowd(nil) -- the crowd fades (MatchSounds.CROWD_FADE)
		sounds.on("fulltime")
		local kicks = result.shootout or result.cupPens -- (the last kick has said it: no whistle and no FULL TIME after a shootout)
		if not skipping and not kicks and in3D() and scene and scene.whistle then
			local ok, err = pcall(scene.whistle, speed == MATCH_PACE.FAST)
			if not ok then warn("[Whistle] " .. tostring(err)) end
		end
		if not kicks then
			if not skipping then caption("That's full time!", "", THEME.accent) end
			mclock.whistle("fulltime")
		end
		-- LATE WINNER! (PR #48): you won, and the match's last goal was yours at 85'+ and put you ahead
		if not skipping and not result.watch and (result.homeGoals or 0) > (result.awayGoals or 0) then
			local last, before = nil, { home = 0, away = 0 }
			for _, e in ipairs(result.events or {}) do if e.kind == "goal" then last = e end end
			for _, e in ipairs(result.events or {}) do if e.kind == "goal" and e ~= last then before[e.side] = (before[e.side] or 0) + 1 end end
			if last and last.side == "home" and (last.minute or 0) >= (result.last or 90) - 5 and before.home == before.away then
				local secs = speed.card or 2.5
				local pop, wasClosed = cardPopup({ kind = "late", side = "home", who = last.who }, secs)
				local t0 = os.clock()
				while os.clock() - t0 < secs and not wasClosed() and content.Parent do task.wait(0.05) end
				pop:Destroy()
			end
		end
		-- applause for the Man of the Match (or just for the match) as the whistle ends
		sounds.on(result.motm and result.motm.name and "motm" or "applause", { at = 1.2 })
		local verdict, vcol = "A DRAW", THEME.draw
		if result.watch then
			-- someone else's match: say who won (a cup final can go to penalties)
			verdict, vcol = result.winnerName and (string.upper(result.winnerName) .. " WIN!") or "FULL TIME", THEME.accent
		elseif result.shootout then
			verdict, vcol = result.shootout.won and "YOU WON!" or "YOU LOST", result.shootout.won and THEME.good or THEME.bad
		elseif result.cupPens then
			verdict, vcol = result.cupPens.won and "YOU WON!" or "YOU LOST", result.cupPens.won and THEME.good or THEME.bad
		elseif result.homeGoals > result.awayGoals then
			verdict, vcol = result.derby and "DERBY WINNER!" or manager.record and result.state and (result.state.record or {}).won == 1 and "YOUR FIRST WIN!" or "YOU WON!", THEME.good
		elseif result.homeGoals < result.awayGoals then
			verdict, vcol = "YOU LOST", THEME.bad
		end
		-- cup matches pay their prizes separately, so no coins line
		local bonus = type(result.divisionBonus) == "table" and result.divisionBonus or nil -- a league win in Division 1 or 2
		local pay = (result.coinsEarned or 0) > 0 and string.format("+%d coins%s", result.coinsEarned,
			result.friendly and " gate money"
				or bonus and string.format(" (%d Division %d win bonus%s)", bonus.coins, bonus.division, result.stalls and string.format(", %d ground", result.stalls) or "")
				or result.stalls and string.format(" (%d from your ground)", result.stalls)
				or (result.gateMoney or 0) > 0 and string.format(" (including %d gate money)", result.gateMoney) or "") or ""
		local news = {}
		for _, s in ipairs(result.injuryNews or {}) do
			table.insert(news, "✚ " .. s)
		end
		if result.levelNews then
			table.insert(news, "▲ " .. result.levelNews)
		end
		if result.celebNews then
			table.insert(news, "★ " .. result.celebNews)
		end
		if result.clNews then
			table.insert(news, "◆ " .. result.clNews)
		end
		if result.fairPayNews then
			table.insert(news, "● " .. result.fairPayNews) -- FAIR PAY: "Easy win: X are well below your team..."
		end
		if result.derbyNews then
			table.insert(news, "★ " .. result.derbyNews)
		end
		if result.derby and result.derby.record then
			local d = result.derby.record
			table.insert(news, string.format("Derby record v %s: %d-%d-%d", result.derby.rival or "?", d.w, d.d, d.l))
		end
		if result.motmNews then
			table.insert(news, "★ " .. result.motmNews)
		end
		for _, s in ipairs(result.missionNews or {}) do
			table.insert(news, "✓ " .. s) -- "Mission done: Win a match +75 coins"
		end
		if result.competition then
			table.insert(news, result.competition)
		end
		-- WHY YOU WON OR LOST: on the full-time card, and kept in Key Moments
		local why = not result.watch and type(result.why) == "table" and result.why.text and result.why or nil
		if result.awarded and not result.watch then why = { text = string.format("%s left the match, so the win's yours!", result.away) } end
		if result.pensRecord then -- a shootout: how the two of you stand
			local d = result.pensRecord
			why = { text = string.format("Shootouts so far: You %d, %s %d", d.w, d.rival or "them", d.l) }
		end
		if result.soloRecord then -- ...against the computer: wins in a row, and the best run so far
			local d = result.soloRecord
			why = { text = d.new and string.format("%d wins in a row: your best ever! The next team is better.", d.run)
				or d.run > 0 and string.format("%s in a row. Your best is %d. The next team is better.", d.run == 1 and "1 win" or d.run .. " wins", d.best)
				or d.w == 0 and "Unlucky! Try again: see which corner he looks at, and dive there."
				or string.format("Won %d, lost %d. Your best run is %d in a row.", d.w, d.l, d.best) }
		end
		local pensLine -- "4-3 on penalties": a cup tie's shootout
		if result.cupPens then
			local n = {}
			for i, kicks in ipairs({ result.cupPens.mine, result.cupPens.theirs }) do
				n[i] = 0
				for _, k in ipairs(kicks) do if k then n[i] += 1 end end
			end
			pensLine = string.format("%d-%d on penalties", n[1], n[2])
			why = { text = (result.cupPens.won and "You won " or "You lost ") .. pensLine .. "!" }
		end
		if result.pensNews then table.insert(news, "★ " .. result.pensNews) end
		if why then
			table.insert(news, why.text .. (why.tip and "  NEXT TIME: " .. why.tip or ""))
		end
		local final = string.format("%s %d - %d %s", result.home, result.homeGoals, result.awayGoals, result.away)
		if pensLine then final = final .. " (" .. pensLine .. ")" elseif result.extraTime then final = final .. " (after extra time)" end
		say("", string.format("%s  %d - %d", result.shootout and "PENALTIES" or "FULL TIME", score.home, score.away), nil, THEME.accent)
		lineUp()
		caption(final, #news > 0 and pay .. "   " .. table.concat(news, "   ") or pay, vcol, vcol)
		for _, s in ipairs(news) do
			say("", s, nil, THEME.draw)
		end
		if scene then
			-- (who won, from the newest result: the 3D view only knows the one it was started with)
			local pens = result.cupPens or result.shootout
			scene.finish(scoreT.Text, pens and (pens.won and 1 or -1) or math.sign(result.homeGoals - result.awayGoals))
		end
		-- whoever scored the most gets his picture up at the end
		local star, starSide, most = nil, nil, 0
		for _, side in ipairs({ "home", "away" }) do
			local goals = {}
			for _, g in ipairs(scorers[side]) do
				goals[g.name] = (goals[g.name] or 0) + 1
				if goals[g.name] > most then
					star, starSide, most = g.name, side, goals[g.name]
				end
			end
		end
		spotlight(star and "TOP SCORER" or "FULL TIME", star, starSide)
		-- MAN OF THE MATCH (the server picks him): his card, a gold star, over the pitch
		local motmPanel
		local motm = result.motm
		if motm and motm.name then
			-- (his line in Key Moments comes from the news below: "Man of the Match: X! +5 XP")
			spotlight("★ MAN OF THE MATCH", motm.name, motm.side, THEME.accent)
			local pw = PHONE and 150 or 250
			motmPanel = btn(content, "", pad + 6, midY + 6, pw, midH - 12, THEME.header, 14)
			motmPanel.Name = "ManOfTheMatch"
			motmPanel.ZIndex = 46
			motmPanel.AutoButtonColor = false
			local ring = Instance.new("UIStroke")
			ring.Color = THEME.accent
			ring.Thickness = PHONE and 2 or 3
			ring.Parent = motmPanel
			local headT = text(motmPanel, "MAN OF THE MATCH", 4, 2, pw - 8, PHONE and 20 or 34, PHONE and 13 or 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			headT.TextWrapped = false
			local nameH = PHONE and 34 or 52
			local top = PHONE and 22 or 38
			local room = midH - 12 - top - nameH
			-- league art: the award frame (640 x 960) behind the real card; the card fits the frame's
			-- central 500 x 730 area, centred at (320, 480) = the middle of the picture
			-- 20 Dec: GPT's art/match-decisions award (star, laurels and MAN OF THE MATCH ribbon built in) sits OVER the
			-- card; the card fills its opening at x 124, y 194, 392 x 566 of 640 x 960. No separate star or title.
			local MOTM_FRAME, MOTM_AWARD = "rbxassetid://85766680874984", ""
			headT.Visible = false
			top, room = 4, midH - 12 - 4 - nameH
			local cardH, cardW, motmCardDY
			if MOTM_FRAME ~= "" then
				local frameH = math.min(room, math.floor((pw - 8) * 1.5))
				local frameW = math.floor(frameH / 1.5)
				local frameImg = Instance.new("ImageLabel")
				frameImg.Name = "MotmFrame"
				frameImg.BackgroundTransparency = 1
				frameImg.Image = MOTM_FRAME
				frameImg.ScaleType = Enum.ScaleType.Stretch
				frameImg.Position = UDim2.fromOffset(math.floor((pw - frameW) / 2), top + math.floor((room - frameH) / 2))
				frameImg.Size = UDim2.fromOffset(frameW, frameH)
				frameImg.ZIndex = 3
				frameImg.Parent = motmPanel
				local areaW, areaH = frameW * 392 / 640, frameH * 566 / 960
				cardH = math.floor(math.min(areaH, areaW / 0.692))
				-- centre of the opening: (320, 477) of 960, a touch above the picture's middle
				motmCardDY = math.floor(frameH * (477 - 480) / 960)
			else
				cardH = math.min(room, math.floor((pw - 16) / 0.692))
			end
			cardW = math.floor(cardH * 0.692)
			local holder = box(motmPanel, (pw - cardW) / 2, top + (room - cardH) / 2 + (motmCardDY or 0), cardW, cardH, nil, "Card")
			holder.BackgroundTransparency = 1
			holder.ZIndex = 2
			local entry = screens.matchStrip(findSticker(motm.name, motm.side), motm.side)
			if entry then
				makeCard(entry, false).Parent = holder
			end
			if MOTM_AWARD ~= "" then
				local aw = PHONE and 40 or 64
				local award = Instance.new("ImageLabel")
				award.Name = "MotmAward"
				award.BackgroundTransparency = 1
				award.Image = MOTM_AWARD
				award.ScaleType = Enum.ScaleType.Fit
				award.Position = UDim2.fromOffset(pw - aw - 2, top - 6)
				award.Size = UDim2.fromOffset(aw, aw)
				award.ZIndex = 3
				award.Parent = motmPanel
			elseif MOTM_FRAME == "" then
				local starT = text(motmPanel, "★", pw - (PHONE and 34 or 54), top - 4, PHONE and 30 or 48, PHONE and 30 or 48, PHONE and 28 or 44, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				outline(starT, Color3.fromRGB(110, 70, 10))
			end
			local nm = text(motmPanel, motm.name .. (motm.side == "home" and "" or "  (" .. (result.away or "") .. ")"), 4, midH - 12 - nameH, pw - 8, nameH, PHONE and 13 or 20, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			nm.TextTruncate = Enum.TextTruncate.AtEnd
			motmPanel.MouseButton1Click:Connect(function()
				motmPanel.Visible = false -- tap to see the pitch again
			end)
		end
		applyState(result.state)
		shortB.Visible = false
		normalB.Visible = false
		fastB.Visible = false
		skipB.Visible = false
		subsB.Visible = false
		matchOver = true
	 if PHONE then
	  phoneHud.finished=true
	  phoneHud.open=false
	  phoneHud.refresh()
	 end
		-- no REPLAY GOAL button any more (Mark, 19 Dec: goal replays "just look like you scored 2 goals")
		viewB.Visible = false
		-- a new player's first matches each bring a free pack: straight to it, then on to the next match
		local reward = result.welcomePack and not result.watch and (packs or 0) > 0
		goB.Text = reward and (PHONE and "OPEN PACK!" or "OPEN YOUR PACK") or "CONTINUE"
		goB.Visible = true
		if result.scores and not result.watch then
			-- FULL TIME SCORES: in the button row, where NORMAL / FAST / SKIP were (a phone: between MATCH DETAILS and CONTINUE)
			local okS, bad = pcall(function()
				local sx = PHONE and 181 or 0
				screens.scoreStrip(goB.Parent, result.scores, sx, 0, PHONE and goB.Position.X.Offset - 8 - sx or 574, goB.Size.Y.Offset)
			end)
			if not okS then warn("[Scores] " .. tostring(bad)) end
		end
		locked = false
		if result.first then screens.mark("first match over") end
		goB.MouseButton1Click:Connect(function()
			if reward then
				screens.packNext = result.first and "FIXTURE" or "CLUB"
				show("OPENING")
				return
			end
			show(PHONE and result.solo and "MINIGAMES" or result.backTo or (result.competition and "SEASON" or "CLUB")) -- (a phone: back to the card he came from)
		end)

		if (result.rematch or result.solo) and screens.duel and not result.watch then
			screens.duel.rematch(goB, result.rematch, result.solo and (result.shootout.won and "NEXT TEAM" or "TRY AGAIN"))
		end
		-- Spectators get the neutral plate even if the home team won.
		local won = not result.watch and ((kicks and kicks.won == true) or (not kicks and result.homeGoals > result.awayGoals))
		if won or (result.watch and result.winnerName) then
			-- a League Arch final (watch view) or a big win = the big UK full-time roar (MatchSounds.BIG_WIN)
			sounds.on("win", { at = 1.0, big = result.watch or (result.homeGoals - result.awayGoals >= ((MatchSnd.mod and MatchSnd.mod.BIG_WIN) or 3)) })
		end
		local f = bigMoment(content, W, controlsY - 4, {
			title = "",
			color = vcol,
			flash = won and Color3.fromRGB(255, 240, 170) or vcol,
			party = won and { homeColor, rgb(myClub.kit.trim), Color3.new(1, 1, 1), THEME.good } or nil,
			lines = {},
		})
		-- GPT's full-time card: both badges, the score, the verdict and your coins
		do
			local kind = result.watch and "draw" or won and "win" or (not kicks and result.homeGoals == result.awayGoals) and "draw" or "loss"
			local artW, artH = PHONE and 736 or 1080, PHONE and 420 or 440
			-- Mark's play test, 21 Dec: the Man of the Match panel covered the result and only a tiny line and green
			-- words were left. Now the card stays up (badges and score, big in the middle) and Man of the Match stands
			-- BESIDE it on the right, never over it; the commentary bar under it is hidden while it's up.
			local motmRoom = motmPanel and motmPanel.Size.X.Offset + (PHONE and 10 or 24) or 0
			local areaW, areaH = W - motmRoom, controlsY - 4
			local scale = math.min((areaW - (PHONE and 12 or 60)) / artW, (areaH - (PHONE and 8 or 40)) / artH)
			local pw, ph = math.floor(artW * scale), math.floor(artH * scale)
			local card = Instance.new("ImageLabel")
			card.Name = "FullTimeCard"
			card.BackgroundTransparency = 1
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromOffset(areaW / 2, areaH / 2)
			card.Size = UDim2.fromOffset(pw, ph)
			card.Image = FULL_TIME_ART[kind][PHONE and "phone" or "desk"]
			card.ZIndex = 7
			card.Parent = f
			scenePlate(f, "fulltime", 5) -- GPT's stadium at night behind the card
			local pop = Instance.new("UIScale")
			pop.Scale = GuiService.ReducedMotionEnabled and 1 or 0.6
			pop.Parent = card
			TweenService:Create(pop, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			local function words(s, cx, cy, w, h, size, colour, name)
				local t = text(card, s, cx * pw - w * pw / 2, cy * ph - h * ph / 2, w * pw, h * ph, math.floor(size * ph), colour or Color3.new(1, 1, 1), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				t.Name = name
				t.TextWrapped = false
				t.TextScaled = true
				local cap = Instance.new("UITextSizeConstraint")
				cap.MaxTextSize = math.max(10, math.floor(size * ph))
				cap.Parent = t
				t.ZIndex = 8
				return t
			end
			local ink = Color3.fromRGB(20, 28, 60)
			words((result.shootout or result.cupPens) and "PENALTIES" or result.extraTime and "AFTER EXTRA TIME" or "FULL TIME", 0.5, 0.118, 0.2, 0.06, 0.05, ink, "FTLabel")
			if bug.contest and result.contest.cup then
				local cn = words(bug.contest, 0.5, 0.197, 0.4, 0.05, 0.05, THEME.accent, "Contest")
				local cs = Instance.new("UIStroke")
				cs.Color = Color3.fromRGB(10, 16, 40)
				cs.Thickness = PHONE and 1.5 or 2.5
				cs.Parent = cn
			end
			local v = words(verdict, 0.5, 0.263, 0.34, 0.13, 0.12, Color3.new(1, 1, 1), "Verdict")
			local vs = Instance.new("UIStroke")
			vs.Color = Color3.fromRGB(10, 16, 40)
			vs.Thickness = PHONE and 2 or 3
			vs.Parent = v
			words(string.format("%d-%d", result.homeGoals, result.awayGoals), 0.5, 0.526, 0.2, 0.2, 0.19, ink, "Score")
			words(string.upper(result.home), 0.1845, 0.682, 0.27, 0.07, 0.05, Color3.new(1, 1, 1), "HomeName")
			words(string.upper(result.away), 0.8155, 0.682, 0.27, 0.07, 0.05, Color3.new(1, 1, 1), "AwayName")
			local tip = why and why.tip and not result.fairPayNews and why.tip or nil
			-- HOW FAR TO YOUR NEXT PACK (29 Dec): the cheapest one you can't buy yet. Just a number: no timer, nothing to press.
			-- ONE CLEAR GOAL: after a league or cup match, what you're playing for now has the second line (the pack goes up beside the coins)
			local goal = result.competition and not result.watch and not result.newSeason and not tip and not result.fairPayNews and type(result.state) == "table" and result.state.goal or nil
			if goal then words("★ " .. goal, 0.5, 0.902, 0.44, 0.055, PHONE and 0.042 or 0.036, Color3.new(1, 1, 1), "SeasonGoal") end
			local nextPack = pay ~= "" and not result.watch and (result.skippedPay and "Skipped: play it for DOUBLE!" or screens.nextPack(result.state)) or nil
			local aim = tip and result.competition and not result.watch and not result.newSeason and not result.skippedPay and type(result.state) == "table" and result.state.goal or nil
			if aim and pay ~= "" then
				pay, nextPack = string.format("+%d coins.  ★ %s", result.coinsEarned, aim), nil -- (after a draw or defeat the tip has the second line)
			elseif nextPack and (tip or goal or result.fairPayNews) then
				pay, nextPack = string.format("+%d coins.  %s", result.coinsEarned, nextPack), nil -- (the tip has the second line)
			elseif nextPack then
				words(nextPack, 0.5, 0.902, 0.44, 0.055, PHONE and 0.042 or 0.036, Color3.new(1, 1, 1), "NextPack")
			end
			words(pay, 0.5, (result.fairPayNews or tip or goal or nextPack) and 0.842 or 0.868, 0.48, (result.fairPayNews or tip or goal or nextPack) and 0.045 or 0.06, 0.045, THEME.accent, "Coins")
			if why then
				-- the reason, between the two club names; what to try next time, inside the coins box
				local w = words(why.text, 0.5, 0.752, 0.325, 0.1, PHONE and 0.044 or 0.04, Color3.new(1, 1, 1), "Why")
				w.TextWrapped = true
				if tip then words("NEXT TIME: " .. tip, 0.5, 0.902, 0.44, 0.055, PHONE and 0.042 or 0.036, Color3.new(1, 1, 1), "WhyTip") end
			end
			if result.fairPayNews then
				-- FAIR PAY: why the coins were cut (or the bonus for beating a stronger club), inside the coins box under the coins
				local fp = words(result.fairPayNews, 0.5, 0.902, 0.44, 0.06, 0.026, Color3.new(1, 1, 1), "FairPay")
				fp.TextWrapped = true
			end
			local logo = Instance.new("ImageLabel")
			logo.Name = "Logo"
			logo.BackgroundTransparency = 1
			logo.Size = UDim2.fromOffset(ph * 0.17, ph * 0.17)
			logo.AnchorPoint = Vector2.new(0.5, 0.5)
			logo.Position = UDim2.fromOffset(0.055 * pw + ph * 0.03, 0.06 * ph + ph * 0.06)
			logo.Image = LOGO_IMAGE
			logo.ScaleType = Enum.ScaleType.Fit
			logo.ZIndex = 8
			logo.Parent = card
			if won and kicks then -- won on penalties: the golden ball in the other top corner
				local gold = screens.cellPic(card, "mm-result", 0, 0, ph * 0.17, ph * 0.17, "PenaltyResult")
				if gold then
					gold.AnchorPoint = Vector2.new(0.5, 0.5)
					gold.Position = UDim2.fromOffset(0.945 * pw - ph * 0.03, 0.06 * ph + ph * 0.06)
					gold.ZIndex = 8
				end
			end
			-- the two badges, in the round wells
			local crestS = math.floor(ph * 0.3)
			local function well(crest, club, cx, name)
				local holder = Instance.new("Frame")
				holder.Name = name
				holder.BackgroundTransparency = 1
				holder.Size = UDim2.fromOffset(crestS, crestS)
				holder.Position = UDim2.fromOffset(cx * pw - crestS / 2, 0.462 * ph - crestS / 2)
				holder.ZIndex = 8
				holder.Parent = card
				if crest and type(crest) == "table" and not crest.name then
					Badge.mount(holder, Data.style(crest), 0, 0, crestS)
				else
					clubBadge(holder, club.club or club, 0, 0, crestS)
				end
				for _, d in ipairs(holder:GetDescendants()) do
					if d:IsA("GuiObject") then
						d.ZIndex = 9
					end
				end
			end
			well(result.homeCrest, myClub, 0.1845, "HomeCrest")
			well(result.awayCrest, theirClub, 0.8155, "AwayCrest")
		end
		-- TROPHY PARTY: the league won, promotion or the FCG Cup: the big celebration a few seconds after full time
		-- (or as soon as the full-time card is tapped away / CONTINUE is pressed)
		if result.trophyParty and not result.watch then
			local partied = false
			local function party()
				if partied then return end
				partied = true
				pcall(screens.trophyParty, result)
			end
			f.Destroying:Connect(party)
			task.delay(6, function() if content.Parent then party() end end)
		end
		-- the MAN OF THE MATCH panel stands beside the full-time card (right-hand side), a second after it
		if motmPanel then
			motmPanel.Visible = false
			motmPanel.Position = UDim2.fromOffset(W - pad - 6 - motmPanel.Size.X.Offset, motmPanel.Position.Y.Offset)
			-- 22 Dec: it came up before its frame and card pictures had downloaded (the name was dark on navy, unreadable).
			-- Fetch them first; if they still aren't here after 6 s it shows anyway.
			local loaded = false
			task.spawn(function()
				pcall(function() game:GetService("ContentProvider"):PreloadAsync({ motmPanel }) end)
				loaded = true
			end)
			task.delay(1, function()
				local t0 = os.clock()
				while not loaded and os.clock() - t0 < 5 and motmPanel.Parent do task.wait(0.1) end
				if motmPanel.Parent then motmPanel.Visible = true end
			end)
		end
		-- the commentary bar (a tiny final line and the news) hides while the card is up; Key Moments has the news
		local capBar = content:FindFirstChild("Caption")
		if capBar then
			capBar.Visible = false
			f.Destroying:Connect(function()
				if capBar.Parent then capBar.Visible = not content:FindFirstChild("Interview") end -- (and stays away for the QUICK CHAT)
			end)
		end
		-- then clear the way, so the stats and key moments can be read (or tap it away)
		local tapAway = Instance.new("TextButton")
		tapAway.Name = "TapAway"
		tapAway.BackgroundTransparency = 1
		tapAway.Text = ""
		tapAway.Size = UDim2.fromScale(1, 1)
		tapAway.ZIndex = 11
		tapAway.Parent = f
		-- THE PAPERS: tomorrow's back page is under the card (screens.paper); a tap on it and the stats are there
		local paper
		if not result.watch and not result.shootout then
			local roomW, roomH = W - (motmPanel and motmPanel.Size.X.Offset + pad or 0), controlsY - (PHONE and 4 or 8)
			local function crestOf(parent, side, size)
				local crest, club = side == "home" and result.homeCrest or result.awayCrest, side == "home" and myClub or theirClub
				if crest and type(crest) == "table" and not crest.name then
					Badge.mount(parent, Data.style(crest), 0, 0, size)
				else
					clubBadge(parent, club.club or club, 0, 0, size)
				end
			end
			local function printPaper()
				local okP, made = pcall(screens.paper, content, result, scorers, roomW, roomH, crestOf)
				if okP then paper = made else warn("[Paper] " .. tostring(made)) end
			end
			printPaper()
			-- QUICK CHAT (screens.chat): now and then a question or two first, then the paper with your answers in it
			bug.chat = function()
				if not screens.chat.due(result, skipping, reward) then return false end
				local okC, err = pcall(screens.chat.show, content, result, scorers, roomW, roomH, crestOf, function(said)
					if capBar and capBar.Parent then capBar.Visible = true end
					if #said > 0 then
						result.interview = said
						paper:Destroy()
						printPaper()
					end
					if paper and paper.Parent then paper.Visible = true end
				end)
				if not okC then
					warn("[Chat] " .. tostring(err))
					local half = content:FindFirstChild("Interview")
					if half then half:Destroy() end
					return false
				end
				if capBar and capBar.Parent then capBar.Visible = false end
				return true
			end
		end
		tapAway.MouseButton1Click:Connect(function()
			if not f.Parent then return end -- a double tap
			f:Destroy()
			if paper and paper.Parent and not bug.chat() then paper.Visible = true end
		end)
		-- (it used to go by itself after 6 s; now it stays until it's tapped away or CONTINUE is pressed)
	end
	finishMatch()
end

------------------------------------------------------------
-- QUICK CHAT (Mark: "A very short interview after the match, a couple of questions, reported in the newspaper"). A tap on the
-- full-time card brings a question or two about what really happened, three answers each to tap (never typed: chat rules), then
-- the paper below prints them. Looks only: nothing goes to the server, nothing is saved, no result changes. NO THANKS ends it,
-- CONTINUE works all along. Always after a derby, a cup final or a trophy, else about one match in three; never after SKIP.
------------------------------------------------------------
screens.chat = {
	every = 3, -- an ordinary match gets a chat one time in this many
	n = 1, -- ordinary matches since the last one (starts at 1: the first comes after your second match)
	late = 85, -- a goal from this minute on is a late one
	big = 3, -- won or lost by this many is a big one
	guard = 0.35, -- a double tap doesn't answer the next question too (seconds)
	-- the question, then the cheeky, the kind and the serious answer. Answers: 34 letters at most (they go in the paper)
	ASK = {
		champions = { "You're the champions! How does it feel?", "I'm sleeping with the trophy!", "I'm so proud of my team", "We worked hard for this" },
		promoted = { "You're going up! Are you ready?", "Watch out, here we come!", "Our fans deserve it", "The hard work starts now" },
		cup = { "You won the cup! What now?", "I'm eating cereal out of it!", "A big hug for the whole team", "We earned every bit of it" },
		finalLost = { "So close in the final. How are you?", "I only came for the pies anyway", "I'm still proud of my team", "We'll be back next time" },
		finalDraw = { "Still level! Ready to go again?", "I'm guarding the cup till then!", "Well played to both teams", "We'll be ready for the replay" },
		derbyWin = { "You won the derby! What a day!", "Our lads ate all their beans!", "They were great rivals", "We wanted it more" },
		derbyDraw = { "All square in the derby! Happy?", "Half the bragging each!", "What a great game that was", "We want to win the next one" },
		derbyLost = { "They won the derby. How are you?", "My dog ate our tactics!", "Well done to our rivals", "We'll be ready next time" },
		lateWin = { "A winner at %d minutes! Were you worried?", "Never! Well... a wee bit", "Our fans roared it in", "We never gave up" },
		lateDraw = { "Level at %d minutes! How?", "Magic beans at half time!", "The team kept believing", "We never stopped working" },
		pensWin = { "Through on penalties! How are the nerves?", "I couldn't look!", "Never in doubt. Honest!", "We've practised those every day" },
		pensLost = { "Out on penalties. That's a tough one.", "I'm proud of every one of them", "Penalties are so hard!", "We'll practise. Lots" },
		lateLost = { "They scored so late. What happened?", "We were thinking about our tea!", "Well played to them", "We switched off. We'll learn" },
		bigWin = { "%d goals! What's the secret?", "Banana sandwiches!", "The whole team was super", "Lots of hard training" },
		bigLost = { "That was a tough one. What now?", "Can we have smaller goals?", "My team never stopped trying", "We train hard and come back" },
		noGoals = { "No goals today! Where were they?", "The goals went on holiday!", "Both keepers were brilliant", "We need to shoot more" },
		win = { "You won! What did you tell the team?", "Kick it in the big net!", "I told them I believe in them", "Stick to the plan" },
		draw = { "It's a draw. Are you happy?", "I wanted a win AND a pie!", "Both teams played well", "We can do even better" },
		lost = { "Not your day. What's next?", "Hide the score from my granny!", "I'll cheer my team up", "Work hard and try again" },
		-- the second question: somebody's big moment
		me = { "You scored yourself! Tell us about it!", "I meant it. Honest!", "The team made it for me", "I practise that every day" },
		hatTrick = { "%s got a hat-trick! Wow!", "He wants three dinners now!", "He's a superstar", "He earned it with hard work" },
		red = { "%s was sent off. What did he say?", "He said the ball did it!", "He's sorry. We all slip up", "We have to keep calm" },
		hurt = { "%s got hurt. How is he?", "He wants ice cream. Lots of it!", "He's brave. Get well soon!", "He'll rest until he's ready" },
		star = { "%s was the star man! Why so good?", "Extra gravy on his chips!", "He helps everyone", "He listens and works hard" },
	},
}
function screens.chat.isBig(result)
	return result.derby ~= nil or type(result.trophyParty) == "table" or type(result.contest) == "table" and result.contest.cup == true and result.contest.round == "FINAL"
end
-- is it time for one? (asked once a match, when the full-time card is tapped away). newPack: a new player's free pack is waiting
function screens.chat.due(result, skipped, newPack)
	local chat = screens.chat
	if skipped or result.watch or result.first then return false end
	if chat.isBig(result) then
		chat.n = 0
		return true
	end
	if newPack then return false end
	chat.n += 1
	if chat.n < chat.every then return false end
	chat.n = 0
	return true
end
-- one question about the result (it makes the headline) and, if there was one, one about somebody's big moment. home = yours
function screens.chat.questions(result, scorers, me)
	local chat, list = screens.chat, {}
	local h, a = result.homeGoals or 0, result.awayGoals or 0
	local function ask(key, about)
		local q = chat.ASK[key]
		table.insert(list, { key = key, q = about and string.format(q[1], about) or q[1], answers = { q[2], q[3], q[4] } })
	end
	local last, red, hurt
	for _, e in ipairs(result.events or {}) do
		if e.kind == "goal" then
			last = e
		elseif e.kind == "card" and e.card == "red" and e.side == "home" and e.who and e.who ~= me then
			red = e.who
		elseif e.kind == "injury" and e.side == "home" and e.player and e.player ~= me then
			hurt = e.player
		end
	end
	-- a late goal that settled it
	local late
	if last and (last.minute or 0) >= chat.late then
		late = last.side == "home" and (h - a == 1 and "lateWin" or h == a and "lateDraw") or last.side == "away" and a - h == 1 and "lateLost" or nil
	end
	local party = type(result.trophyParty) == "table" and result.trophyParty or nil
	local final = type(result.contest) == "table" and result.contest.cup and result.contest.round == "FINAL"
	if party then
		ask(party.kind == "cup" and "cup" or party.kind == "promoted" and "promoted" or "champions")
	elseif result.cupPens then -- (the goals are level, but somebody won)
		ask(result.cupPens.won and "pensWin" or "pensLost")
		late = nil
	elseif final and h <= a then
		ask(h == a and "finalDraw" or "finalLost")
	elseif result.derby then
		ask(h > a and "derbyWin" or h == a and "derbyDraw" or "derbyLost")
	elseif late then
		ask(late, late ~= "lateLost" and last.minute or nil)
		late = nil
	elseif h - a >= chat.big then
		ask("bigWin", h)
	elseif a - h >= chat.big then
		ask("bigLost")
	elseif h + a == 0 then
		ask("noGoals")
	else
		ask(h > a and "win" or h == a and "draw" or "lost")
	end
	local count, mine, three = {}, false, nil
	for _, g in ipairs(scorers and scorers.home or {}) do
		count[g.name] = (count[g.name] or 0) + 1
		if g.name == me then mine = true elseif count[g.name] == 3 then three = g.name end
	end
	local star = result.motm and result.motm.side == "home" and result.motm.name ~= me and result.motm.name or nil
	if mine then
		ask("me")
	elseif three then
		ask("hatTrick", three)
	elseif late then
		ask(late, late ~= "lateLost" and last.minute or nil)
	elseif red then
		ask("red", red)
	elseif hurt then
		ask("hurt", hurt)
	elseif star then
		ask("star", star)
	end
	return list
end
-- a round face for an answer: 1 cheeky (a wink and his tongue out), 2 kind (a smile), 3 serious
function screens.chat.face(parent, tone, x, y, s)
	local ink = Color3.fromRGB(30, 30, 44)
	local face = box(parent, x, y, s, s, tone == 1 and Color3.fromRGB(255, 204, 0) or tone == 2 and Color3.fromRGB(120, 220, 140) or Color3.fromRGB(140, 200, 255), "Face")
	corner(face, math.floor(s / 2))
	face.ZIndex = 3
	local e = math.max(3, math.floor(s * 0.14))
	corner(box(face, s * 0.26, s * 0.3, e, e, ink, "Eye"), e)
	corner(box(face, s * 0.6, tone == 1 and s * 0.36 or s * 0.3, e, tone == 1 and math.max(2, math.floor(e / 2)) or e, ink, "Eye"), e)
	if tone == 1 then corner(box(face, s * 0.46, s * 0.66, s * 0.2, s * 0.22, Color3.fromRGB(230, 70, 90), "Tongue"), math.floor(s * 0.08)) end
	corner(box(face, s * (tone == 3 and 0.32 or 0.26), s * 0.62, s * (tone == 3 and 0.36 or 0.48), math.max(2, math.floor(s * 0.08)), ink, "Mouth"), 2)
	if tone ~= 3 then -- the ends turn up
		box(face, s * 0.24, s * 0.55, math.max(2, math.floor(s * 0.08)), s * 0.1, ink, "Mouth")
		box(face, s * 0.7, s * 0.55, math.max(2, math.floor(s * 0.08)), s * 0.1, ink, "Mouth")
	end
	return face
end
-- in the paper's place, beside the Man of the Match. done(said): the answers he tapped, in order (none if he said NO THANKS)
function screens.chat.show(parent, result, scorers, roomW, roomH, crest, done)
	local asks = screens.chat.questions(result, scorers, meEntry and meEntry.player and meEntry.player.name or nil)
	local w, h = math.floor(math.min(roomW - 16, PHONE and 520 or 760)), math.floor(math.min(roomH - 8, PHONE and 290 or 440))
	local gap, headH, askH = PHONE and 7 or 12, PHONE and 40 or 64, PHONE and 46 or 78
	local panel = box(parent, math.floor((roomW - w) / 2), math.floor((roomH - h) / 2), w, h, THEME.bg, "Interview")
	panel.ZIndex = 44 -- where the paper goes: over the pitch and its score box, under the Man of the Match
	panel.Active = true
	THEME.cardEdge(panel)
	local wall = screens.under(panel, PHONE and "interview-phone" or "interview-desk", 0, 0, w, h) -- the interview wall, dimmed so the questions read
	if wall then
		wall.ScaleType = Enum.ScaleType.Crop
		wall.ImageColor3 = Color3.fromRGB(130, 130, 150)
		corner(wall, PHONE and 9 or 13)
	end
	-- the microphone, whose chat it is, and the way out
	local mic = PHONE and 24 or 38
	corner(box(panel, gap + 4 + mic * 0.3, gap + mic * 0.5, mic * 0.4, mic * 0.75, Color3.fromRGB(70, 76, 96), "Mic"), 3)
	corner(box(panel, gap + 4, gap - 2, mic, mic * 0.8, Color3.fromRGB(200, 206, 220), "Mic"), math.floor(mic * 0.4))
	local noW = PHONE and 118 or 180
	local title = text(panel, "QUICK CHAT", gap * 2 + mic + 4, gap, w - noW - mic - gap * 4 - 4, headH - gap, PHONE and 19 or 32, THEME.accent, Enum.Font.GothamBlack)
	title.Name = "ChatTitle"
	title.TextWrapped = false
	local no = btn(panel, "NO THANKS", w - noW - gap, gap, noW, headH - gap, nil, PHONE and 15 or 22)
	no.Name = "ChatNo"
	local badge = askH - (PHONE and 6 or 10)
	local hold = Instance.new("Frame")
	hold.Name = "ChatBadge"
	hold.BackgroundTransparency = 1
	hold.Size = UDim2.fromOffset(badge, badge)
	hold.Position = UDim2.fromOffset(gap, headH + gap)
	hold.Parent = panel
	if crest then pcall(crest, hold, "home", badge) end
	local ask = text(panel, "", gap * 2 + badge, headH + gap, w - gap * 3 - badge, badge, PHONE and 19 or 30, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
	ask.Name = "ChatAsk"
	ask.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = PHONE and 19 or 30
	cap.Parent = ask
	local said, buttons, at, shown, over = {}, {}, 0, 0, false
	local function finish()
		if over then return end
		over = true
		panel:Destroy()
		done(said)
	end
	local top = headH + askH + gap
	local bh = math.floor((h - top - gap * 3) / 3)
	local function nextOne()
		for _, b in ipairs(buttons) do b:Destroy() end
		buttons = {}
		at += 1
		local q = asks[at]
		if not q then
			finish()
			return
		end
		shown = os.clock()
		ask.Text = q.q
		for i, words in ipairs(q.answers) do
			local b = btn(panel, words, gap, top + (i - 1) * (bh + gap), w - gap * 2, bh, nil, PHONE and 17 or 26)
			b.Name = "Answer" .. i
			local s = math.floor(bh * 0.72)
			screens.chat.face(b, i, math.floor(bh * 0.2), math.floor((bh - s) / 2), s)
			b.MouseButton1Click:Connect(function()
				if over or asks[at] ~= q or os.clock() - shown < screens.chat.guard then return end
				table.insert(said, words)
				nextOne()
			end)
			table.insert(buttons, b)
		end
	end
	no.MouseButton1Click:Connect(finish)
	nextOne()
	return panel
end

------------------------------------------------------------
-- THE PAPERS (GPT's PR #87, Mark 23 Dec): your match on a back page. Only what really happened: the score, who scored and when,
-- the man of the match. THE HOWLER has the daft ones (a hammering, a 0-0, a goal feast), THE FINAL WHISTLE the rest.
-- One tap closes it, CONTINUE works all along. No picture uploaded (PACK_ART.papers) = no paper.
------------------------------------------------------------
-- which paper and what it says, from the home side's point of view (that's you)
function screens.headline(result, scorers)
	local us, them, h, a = string.upper(result.home or "?"), string.upper(result.away or "?"), result.homeGoals or 0, result.awayGoals or 0
	local function pick(list) return list[(h * 7 + a * 3 + #us + #them) % #list + 1] end -- the same match always reads the same
	local count, last = {}, nil
	for _, g in ipairs(scorers and scorers.home or {}) do
		count[g.name] = (count[g.name] or 0) + 1
		if count[g.name] == 3 then last = g.name end
	end
	if result.cupPens then
		return "final", result.cupPens.won and pick({ us .. " WIN IT ON PENALTIES!", "SPOT ON! " .. us .. " HOLD THEIR NERVE", "PENALTY HEROES! " .. us .. " KNOCK OUT " .. them })
			or pick({ "PENALTY HEARTBREAK FOR " .. us, "SO CLOSE! " .. us .. " OUT ON PENALTIES" })
	end
	if h + a == 0 then return "howler", pick({ "NO GOALS. NICE PIES THOUGH", "0-0! WAKE US UP WHEN IT'S OVER", "GOALS WANTED! APPLY WITHIN" }) end
	if h - a >= 4 then return "howler", pick({ us .. " RUN RIOT!", h .. " GOALS! " .. us .. " CAN'T STOP SCORING", "SOMEBODY STOP " .. us .. "!" }) end
	if a - h >= 3 then return "howler", pick({ "OOPS! ONE TO FORGET FOR " .. us, "WHO LEFT THE GATE OPEN, " .. us .. "?", "DEFENDERS WANTED AT " .. us }) end
	if last and h > a then return "final", "HAT-TRICK HERO " .. string.upper(last) end
	if h + a >= 7 then return "howler", (h + a) .. " GOALS! WHAT A MATCH!" end
	if h > a and a == 0 then return "final", pick({ us .. " SHUT UP SHOP", "CLEAN SHEET JOY FOR " .. us }) end
	if h > a then return "final", pick({ us .. " GET THE JOB DONE", us .. " EDGE PAST " .. them, "WINNERS! " .. us .. " SEE OFF " .. them }) end
	if h == a then return "final", pick({ "HONOURS EVEN", "NOTHING BETWEEN THEM", us .. " AND " .. them .. " SHARE IT" }) end
	return "final", pick({ us .. " BEATEN BUT NOT BROKEN", them .. " TAKE IT, " .. us .. " GO AGAIN", "SO CLOSE FOR " .. us })
end
-- roomW, roomH: the space it can have (beside the Man of the Match); crest(parent, side, size) draws a club's badge
function screens.paper(parent, result, scorers, roomW, roomH, crest)
	local kind, head = screens.headline(result, scorers)
	-- the QUICK CHAT (result.interview): your first answer is the headline, your second is printed under the scorers
	local said = type(result.interview) == "table" and result.interview or {}
	if said[1] then head = '"' .. string.upper(said[1]) .. '" SAYS THE BOSS' end
	local image = PACK_ART.papers[kind]
	if not image or image == "" then return nil end
	local final = kind == "final"
	local iw, ih = final and 627 or 625, final and 606 or 638
	local k = math.min((roomH - 8) / ih, (roomW - 16) / iw)
	local paper = Instance.new("ImageButton")
	paper.Name = "Paper"
	paper.AutoButtonColor = false
	paper.BackgroundTransparency = 1
	paper.Image = image
	paper.Size = UDim2.fromOffset(math.floor(iw * k), math.floor(ih * k))
	paper.Position = UDim2.fromOffset(math.floor((roomW - iw * k) / 2), math.floor((roomH - ih * k) / 2))
	paper.ZIndex = 44 -- over the pitch and its score box, under the Man of the Match
	paper.Visible = false
	-- words in a box measured on the picture
	local ink = Color3.fromRGB(24, 26, 38)
	local function words(s, x, y, w, h, size, name, colour)
		local t = text(paper, s, math.floor(x * k), math.floor(y * k), math.floor(w * k), math.floor(h * k), math.max(8, math.floor(size * k)), colour or ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		t.Name = name
		t.TextWrapped = true
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = math.max(8, math.floor(size * k))
		cap.Parent = t
		t.ZIndex = 45
		return t
	end
	local x, w, y = final and 138 or 92, final and 350 or 446, final and 312 or 306
	words(head, final and 130 or 76, final and 156 or 156, final and 362 or 474, final and 128 or 112, 56, "PaperHead", not final and Color3.fromRGB(176, 12, 24) or nil)
	-- the score between the two badges
	local size = math.floor(92 * k)
	for i, side in ipairs({ "home", "away" }) do
		local hold = Instance.new("Frame")
		hold.Name = "PaperBadge"
		hold.BackgroundTransparency = 1
		hold.Size = UDim2.fromOffset(size, size)
		hold.Position = UDim2.fromOffset(math.floor((i == 1 and x or x + w - 92) * k), math.floor(y * k))
		hold.ZIndex = 45
		hold.Parent = paper
		if crest then pcall(crest, hold, side, size) end
		for _, d in ipairs(hold:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 45 + math.max(0, d.ZIndex % 5) end end
	end
	words(string.format("%d-%d", result.homeGoals or 0, result.awayGoals or 0), x + 98, y + 4, w - 196, 84, 78, "PaperScore")
	-- who scored: each man once, with his minutes
	local lines = {}
	for _, side in ipairs({ "home", "away" }) do
		local order, mins = {}, {}
		for _, g in ipairs(scorers and scorers[side] or {}) do
			if not mins[g.name] then mins[g.name] = {} table.insert(order, g.name) end
			table.insert(mins[g.name], g.minute .. "'")
		end
		for i, n in ipairs(order) do order[i] = n .. " " .. table.concat(mins[n], " ") end
		if #order > 0 then table.insert(lines, string.upper(result[side] or "") .. ": " .. table.concat(order, ", ")) end
	end
	words(#lines > 0 and table.concat(lines, "\n") or "Both keepers went home happy.", final and x or 134, y + 98, final and w or 362, final and (said[2] and 78 or 92) or 68, 21, "PaperGoals")
	if said[2] then
		-- in the star man's place (his card stands beside the paper)
		words('"' .. said[2] .. '"', final and x or 186, y + (final and 178 or 170), final and w or 300, 42, 24, "PaperQuote", Color3.fromRGB(20, 60, 130))
	elseif result.motm and result.motm.name then words("STAR MAN: " .. result.motm.name, final and x or 236, y + (final and 194 or 170), final and w or 186, final and 26 or 44, 20, "PaperStar", Color3.fromRGB(150, 84, 6)) end
	words("TAP TO CLOSE", final and x or 236, y + (final and 222 or 216), final and w or 186, 20, 14, "PaperTap", Color3.fromRGB(110, 100, 90))
	paper.MouseButton1Click:Connect(function() paper:Destroy() end)
	paper.Parent = parent
	task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({ paper }) end) end)
	return paper
end

------------------------------------------------------------
-- TROPHY PARTY (Mark, 21 Dec: "if you win the league... or go up the league, you get a big celebration...
-- the guys lifting the cup... on the pitch. Confetti, flowers, crowds cheering... all the players going nuts,
-- dancing about"). After the full-time card of the match that wins the league, goes up or wins the FCG Cup
-- (result.trophyParty from Season.finish). Its own ScreenGui over everything: your eleven as their card selves
-- in today's kit (CardPlayer.party: the captain lifts the cup, the rest dance), the title, confetti and flowers
-- falling, the crowd cheering. CONTINUE (or about 30 s) closes it. Reduced Motion: everything holds still.
-- GPT art (docs/art/GPT-ART-JOBS.md, TROPHY PARTY round): the ids below are 0 until uploaded, and the code
-- draws its own stand-ins (navy-to-gold sky, lettered title, coloured paper and round flowers). Looks only.
------------------------------------------------------------
screens.TROPHY_PARTY_ART = {
	-- GPT Round 18, uploaded 21 Dec 2026 (ids in docs/art/roblox-asset-ids.md)
	backdrop = { desk = 126804867902112, phone = 97448859604183 }, -- night stadium (no players: ours go on top)
	champions = 80983152081737, promoted = 127192719034978, cup = 132652445497428, -- title lettering, see-through
	petals = { 89842081772491, 130536555296136, 121487274647539 },  -- pink, yellow, rose flower heads
	confetti = 83220225490797,                                      -- one paper strip, white (tinted in code)
	-- GPT's fx sheets (fireworks, streamers, burst, halo, shine; ids in docs/art/roblox-asset-ids.md) were tried 21 Dec
	-- and taken out: Mark didn't like them.
}
screens.trophyParty = function(result, done)
	local party = type(result) == "table" and result.trophyParty
	if type(party) ~= "table" then
		if done then done() end
		return
	end
	local ART = screens.TROPHY_PARTY_ART
	local function img(id) return (tonumber(id) or 0) > 0 and ("rbxassetid://" .. tostring(id)) or nil end
	local calm = GuiService.ReducedMotionEnabled
	local old = playerGui.FindFirstChild and playerGui:FindFirstChild("TrophyParty")
	if old then old:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "TrophyParty"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 8
	gui.ScreenInsets = Enum.ScreenInsets.None -- right to the edges of a phone with a notch
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	local closed = false
	local function close()
		if closed then return end
		closed = true
		gui:Destroy()
		if done then done() end
	end
	-- the sky: GPT's stadium at night, or navy fading to gold
	local sky = Instance.new("ImageLabel")
	sky.Name = "Backdrop"
	sky.Size = UDim2.fromScale(1, 1)
	sky.BackgroundColor3 = Color3.fromRGB(12, 22, 52)
	sky.BorderSizePixel = 0
	sky.ScaleType = Enum.ScaleType.Crop
	sky.Active = true -- 21 Dec: taps on the party went through to the screen underneath (e.g. PLAY NEXT FIXTURE)
	sky.Image = img(ART.backdrop[PHONE and "phone" or "desk"]) or ""
	sky.Parent = gui
	if sky.Image == "" then
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.fromRGB(10, 18, 46), Color3.fromRGB(120, 86, 20))
		g.Parent = sky
	end
	-- the team on the pitch
	local view = Instance.new("ViewportFrame")
	view.Name = "Team"
	view.BackgroundTransparency = 1
	-- Mark's play test 21 Dec: no stadium or fans behind them and a plain green pitch. The view now fills the screen:
	-- a striped, lined pitch and a stand of bouncing fans in your colours (CardPlayer.party opts.stadium), with a wider
	-- camera so the team is the same size as before.
	view.AnchorPoint = Vector2.new(0.5, 0.5)
	view.Position = UDim2.fromScale(0.5, 0.5)
	view.Size = UDim2.fromScale(1, 1)
	view.ZIndex = 2
	view.Active = true
	view.Parent = gui
	-- the title and who won what
	local kind = party.kind == "cup" and "cup" or party.kind == "promoted" and "promoted" or "champions"
	local titleArt = img(ART[kind])
	local title
	if titleArt then
		title = Instance.new("ImageLabel")
		title.Image = titleArt
		title.ScaleType = Enum.ScaleType.Fit
		title.BackgroundTransparency = 1
	else
		title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.Text = tostring(party.title or "CHAMPIONS!")
		title.TextColor3 = THEME.accent
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(60, 30, 0)
		st.Thickness = PHONE and 3 or 5
		st.Parent = title
	end
	title.Name = "Title"
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.fromScale(0.5, 0.03)
	title.Size = UDim2.fromScale(0.7, PHONE and 0.17 or 0.15)
	title.ZIndex = 5
	title.Parent = gui
	local line = Instance.new("TextLabel")
	line.Name = "Line"
	line.BackgroundColor3 = THEME.header
	line.BackgroundTransparency = 0.1
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.Position = UDim2.fromScale(0.5, PHONE and 0.205 or 0.19)
	line.Size = UDim2.fromScale(PHONE and 0.8 or 0.6, PHONE and 0.08 or 0.065)
	line.Font = Enum.Font.GothamBold
	line.TextScaled = true
	line.TextColor3 = Color3.new(1, 1, 1)
	line.Text = string.upper(tostring(result.home or "")) .. ":  " .. (tostring(party.line or ""):gsub("%s+You win", "\nYou win")) -- the prize on its own line
	line.ZIndex = 5
	line.Parent = gui
	THEME.cardEdge(line, PHONE and 9 or 14, PHONE and 2 or 3)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 3), UDim.new(0, 3)
	pad.Parent = line
	local go = Instance.new("TextButton")
	go.Name = "PartyContinue"
	go.AnchorPoint = Vector2.new(0.5, 1)
	go.Position = UDim2.fromScale(0.5, 0.97)
	go.Size = UDim2.fromOffset(PHONE and 180 or 240, PHONE and 40 or 52)
	go.BackgroundColor3 = THEME.accent
	go.Font = Enum.Font.GothamBlack
	go.TextScaled = true
	go.TextColor3 = THEME.header
	go.Text = "CONTINUE"
	go.ZIndex = 9
	go.Parent = gui
	-- the word sits inside the button (21 Dec: it ran out of the yellow at full size)
	local goPad = Instance.new("UIPadding")
	goPad.PaddingLeft, goPad.PaddingRight = UDim.new(0, 18), UDim.new(0, 18)
	goPad.PaddingTop, goPad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	goPad.Parent = go
	local goMax = Instance.new("UITextSizeConstraint")
	goMax.MaxTextSize = PHONE and 22 or 30
	goMax.Parent = go
	THEME.cardEdge(go, PHONE and 10 or 14, PHONE and 2 or 3)
	go.Activated:Connect(close)
	-- confetti in the club's colours and gold, and flowers thrown from the stands
	local kit = type(result.homeKit) == "table" and result.homeKit or {}
	local function col(v, d)
		if typeof(v) == "Color3" then return v end
		if type(v) == "table" and #v >= 3 then return Color3.fromRGB(v[1], v[2], v[3]) end
		return d
	end
	local colours = { col(kit.shirt, THEME.accent), col(kit.trim, Color3.new(1, 1, 1)), THEME.accent, Color3.new(1, 1, 1),
		Color3.fromRGB(255, 208, 74) }
	local flowerCols = { Color3.fromRGB(255, 110, 150), Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 220, 80), Color3.new(1, 1, 1) }
	local bits = {}
	local function rnd(a, b) a, b = a or 0, b or 1 return a + math.random() * (b - a) end
	local count = calm and 40 or (PHONE and 70 or 110)
	for i = 1, count do
		local flower = i % 4 == 0
		local b
		local petal = flower and img(ART.petals[(i // 4) % 3 + 1])
		if petal or (not flower and img(ART.confetti)) then
			b = Instance.new("ImageLabel")
			b.BackgroundTransparency = 1
			b.Image = petal or img(ART.confetti)
			if not petal then b.ImageColor3 = colours[i % #colours + 1] end
		else
			b = Instance.new("Frame")
			b.BorderSizePixel = 0
			b.BackgroundColor3 = flower and flowerCols[i % #flowerCols + 1] or colours[i % #colours + 1]
			if flower then
				-- (Mark: "flowers aren't there": they were plain round dots among the confetti.) Five round petals
				-- round a yellow middle, on a see-through frame, so they read as flowers.
				b.BackgroundTransparency = 1
				for k = 0, 4 do
					local a = k / 5 * math.pi * 2
					local pet = Instance.new("Frame")
					pet.Name = "Petal"
					pet.BorderSizePixel = 0
					pet.BackgroundColor3 = flowerCols[i % #flowerCols + 1]
					pet.AnchorPoint = Vector2.new(0.5, 0.5)
					pet.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.28, 0.5 + math.sin(a) * 0.28)
					pet.Size = UDim2.fromScale(0.48, 0.48)
					pet.ZIndex = 3
					pet.Parent = b
					corner(pet, 99)
					local edge = Instance.new("UIStroke")
					edge.Color = Color3.fromRGB(150, 40, 70)
					edge.Thickness = 1
					edge.Transparency = 0.4
					edge.Parent = pet
				end
				local middle = Instance.new("Frame")
				middle.BorderSizePixel = 0
				middle.BackgroundColor3 = Color3.fromRGB(255, 200, 40)
				middle.AnchorPoint = Vector2.new(0.5, 0.5)
				middle.Position = UDim2.fromScale(0.5, 0.5)
				middle.Size = UDim2.fromScale(0.38, 0.38)
				middle.ZIndex = 4
				middle.Parent = b
				corner(middle, 99)
			end
		end
		b.Name = flower and "Flower" or "Confetti"
		local s = flower and (PHONE and math.random(20, 28) or math.random(28, 40)) or math.random(6, 11)
		b.Size = UDim2.fromOffset(s, flower and s or s * 1.8)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.ZIndex = 3
		b.Parent = gui
		local bit = { b = b, x = rnd(), y = calm and rnd() or -rnd() * 1.2,
			speed = rnd(0.08, 0.16) * (flower and 0.7 or 1), sway = rnd(0.01, 0.03),
			spin = rnd(-180, 180), phase = rnd(0, 6) }
		b.Position = UDim2.fromScale(bit.x, bit.y)
		b.Rotation = rnd(0, 360)
		table.insert(bits, bit)
	end
	if not calm then
		task.spawn(function()
			local last = os.clock()
			while gui.Parent do
				local now = os.clock()
				local dt = math.min(0.1, now - last)
				last = now
				for _, bit in ipairs(bits) do
					bit.y = bit.y + bit.speed * dt
					if bit.y > 1.08 then bit.y = -0.08 bit.x = rnd() end
					bit.b.Position = UDim2.fromScale(bit.x + math.sin(now * 2 + bit.phase) * bit.sway, bit.y)
					bit.b.Rotation = bit.b.Rotation + bit.spin * dt
				end
				-- the title breathes gently (no flashing)
				title.Rotation = math.sin(now * 1.6) * 2
				RunService.RenderStepped:Wait()
			end
		end)
	end
	-- the crowd (Mark 21 Dec: "use the big roar and the chant"): the big full-time roar (as League Arch finals), applause
	-- under it, then the fans singing (the next song in the chant rotation; one at a time, a new one as each ends)
	task.spawn(function()
		local okS, snd = pcall(MatchSnd.player, gui)
		if not okS or not snd then return end
		-- GPT's "Campeones, olé olé" (PR #77, Mark: "go ahead") once as it opens, then the fans sing on;
		-- until it's uploaded (id "") the big roar and applause as before
		-- the match's own songs and crowd stop first, so two chants never clash (big test, 21 Dec)
		pcall(function() -- (a failure here mustn't stop the party's own sounds)
			for _, s in ipairs(playerGui:GetDescendants()) do
				if s:IsA("Sound") and s.IsPlaying and not s:IsDescendantOf(gui) then pcall(function() s:Stop() end) end
			end
		end)
		local okP, camp = pcall(snd.play, "party_campeones")
		if okP and camp then
			task.wait(9.3)
		else
			pcall(snd.play, "crowd_final_roar")
			task.wait(1.4)
			if gui.Parent then pcall(snd.play, "crowd_applause") end
			task.wait(1.8)
		end
		local song
		while gui.Parent do
			-- a new song only once the last one has finished (asking early would skip songs in the rotation)
			if not (song and song.Parent and song.IsPlaying) then
				local okC, sung = pcall(snd.play, "crowd_chant", 1)
				song = okC and sung or nil
			end
			task.wait(1.5)
		end
	end)
	-- your eleven, captain first: you (the player-manager) if you played, else the best player
	local team = {}
	local xi = type(result.homeXI) == "table" and result.homeXI or {}
	local crest = type(result.homeCrest) == "table" and not result.homeCrest.name
		and Badge.rects(Data.style(result.homeCrest), 12) or nil
	local captainAt
	for i, x in ipairs(xi) do
		if meEntry and x.name == meEntry.player.name then captainAt = i end
	end
	if not captainAt then
		local best = -1
		for i, x in ipairs(xi) do
			if (tonumber(x.ovr) or 0) > best and x.line ~= "GK" then best, captainAt = tonumber(x.ovr) or 0, i end
		end
	end
	local order = {}
	if captainAt then table.insert(order, xi[captainAt]) end
	for i, x in ipairs(xi) do if i ~= captainAt then table.insert(order, x) end end
	for _, x in ipairs(order) do
		local entry = type(x) == "table" and x.name and findSticker(x.name, "home")
		if entry then
			local keeper = entry.player.pos == "GK"
			table.insert(team, { entry = entry, custom = { kit = keeper and result.homeKeeperKit or result.homeKit, keeper = keeper,
				crest = crest, crestSamples = crest and 12 or nil } })
		end
	end
	local dances = {}
	for _, key in ipairs({ "robot-dance", "star-jump", "air-guitar", "disco-point", "raise-the-roof", "fist-pump",
		"penguin-waddle", "heel-click", "muscle-flex", "dab" }) do
		for _, m in ipairs(Celebs and Celebs.MOVES or {}) do
			if m.key == key then table.insert(dances, m) end
		end
	end
	local cup
	pcall(function()
		local mod = ReplicatedStorage:FindFirstChild("TrophyArt")
		local art = mod and require(mod)
		cup = type(art) == "table" and (art.leagueTitle or art.serverCup) or nil
	end)
	task.spawn(function()
		local ok, err = pcall(CardPlayer.party, view, team, cup, dances,
			{ calm = calm, stop = function() return closed or not gui.Parent end,
				stadium = { shirt = colours[1], trim = colours[2] }, fov = 60, lite = PHONE })
		if not ok then warn("[TrophyParty] " .. tostring(err)) end
	end)
	task.delay(30, close)
	return gui
end

------------------------------------------------------------
-- PACKS: open them here, the cards are the treat
------------------------------------------------------------
screens.PACKS = function()
	title(content, "PACKS")
	-- One card a pack level, cheapest to dearest (Data.PACK_TIERS), all on one screen (24 Dec, Mark: "look at pack choosing").
	-- One big button each: OPEN (yellow) if you've got one, BUY (green) if you haven't. All bought with COINS only.
	-- MATCHDAY is the old normal pack (free every hour, streak packs). The others aren't sold where Roblox's paid
	-- random item rules say no (coins can be bought with Robux); opening one you already own is still allowed.
	-- The odds are one tap away on every pack.
	local x0 = PHONE and 8 or 24
	local topY, topH, topW = PHONE and 3 or 8, PHONE and 44 or 42, PHONE and 88 or 150
	local oddsB = btn(content, "ALL ODDS", CW - x0 - topW, topY, topW, topH, THEME.panel2, PHONE and 13 or 17)
	oddsB.Name = "OddsButton"
	oddsB.Visible = not PHONE -- (a phone has a ? on every pack)
	local shopX = PHONE and CW - x0 - topW or CW - x0 - topW * 2 - 12
	local shopB = btn(content, "SHOP", shopX, topY, topW, topH, THEME.panel2, PHONE and 13 or 17)
	shopB.Name = "ShopButton"
	shopB.MouseButton1Click:Connect(function() if not locked then show("SHOP") end end)
	oddsB.MouseButton1Click:Connect(function() if not locked then show("ODDS", "PACKS") end end)
	local noteX = PHONE and 134 or 200
	local msg = text(content, "You get free packs just for playing.", noteX, topY, shopX - noteX - 10, topH, PHONE and 13 or 17, THEME.text, Enum.Font.GothamBold)
	msg.Name = "PackNote"
	msg.TextWrapped = true
	local canSell = manager and manager.shop and manager.shop.randomOk
	local BACKS = { normal = Color3.fromRGB(24, 104, 150), silver = Color3.fromRGB(66, 84, 124), gold = Color3.fromRGB(150, 88, 16),
		legend = Color3.fromRGB(104, 48, 170), classic = Color3.fromRGB(122, 30, 44) }
	local gap, pad = PHONE and 6 or 16, PHONE and 5 or 12
	local y0 = topY + topH + (PHONE and 7 or 14)
	local cols = #Data.PACK_TIERS
	local colH = CH - y0 - (PHONE and 6 or 14)
	local colW = math.floor((CW - x0 * 2 - gap * (cols - 1)) / cols)
	local inner = colW - pad * 2
	local mainH, lowH, between = PHONE and 44 or 54, PHONE and 44 or 44, PHONE and 4 or 8
	local nameH, aboutH = PHONE and 17 or 32, PHONE and 14 or 40
	local lowY = colH - pad - lowH
	local mainY = PHONE and colH - pad - mainH or lowY - between - mainH -- (a phone: one button on each pack)
	local aboutY = mainY - (PHONE and 3 or 6) - aboutH
	local nameY = aboutY - nameH
	local picH = nameY - (PHONE and 2 or 6)
	local oldNames = { normal = { "PackArt", "BuyPack", "OpenPack", "PackOdds" }, legend = { "LegendPackArt", "BuyLegend", "OpenLegend", "LegendOdds" } }
	for i, tier in ipairs(Data.PACK_TIERS) do
		local look = TIER_LOOK[tier.id] or TIER_LOOK.normal
		local id = tier.id
		local proper = tier.short:sub(1, 1) .. tier.short:sub(2):lower()
		local names = oldNames[id] or { proper .. "PackArt", "Buy" .. proper, "Open" .. proper, proper .. "Odds" }
		local owned = tierPacks[id] or 0
		local price = tierPrices[id] or tier.price
		local col = box(content, x0 + (i - 1) * (colW + gap), y0, colW, colH, THEME.panel, "Pack_" .. id)
		if not col:FindFirstChild("CardEdge") then THEME.cardEdge(col) end
		local r = PHONE and 10 or 16
		local back = box(col, 0, 0, colW, picH, BACKS[id] or BACKS.normal, "Picture")
		corner(back, r)
		box(back, 0, picH - r, colW, r, BACKS[id] or BACKS.normal, "Square") -- only the top corners are round
		local m = PHONE and 5 or 14
		local art = picture(back, look.art, m, m, colW - m * 2, picH - m * 2, names[1])
		if art then
			art.ZIndex = 2
			if look.tint then art.ImageColor3 = look.tint end
		end
		local function openIt()
			if (tierPacks[id] or 0) > 0 and not locked then
				show("OPENING", id ~= "normal" and id or nil)
			end
		end
		local function seeOdds() if not locked then show("ODDS", "PACKS", id) end end
		-- the pack itself can be tapped: opens it, or shows what could be inside
		local tap = Instance.new("TextButton")
		tap.Name = "Tap_" .. id
		tap.BackgroundTransparency = 1
		tap.Text = ""
		tap.Size = UDim2.fromScale(1, 1)
		tap.ZIndex = 4
		tap.Parent = back
		tap.MouseButton1Click:Connect(function() if (tierPacks[id] or 0) > 0 then openIt() else seeOdds() end end)
		if owned > 0 then
			local bw, bh = PHONE and 38 or 62, PHONE and 24 or 36
			local badge = box(back, colW - bw - (PHONE and 5 or 10), PHONE and 5 or 10, bw, bh, THEME.accent, "PackCount")
			THEME.cardEdge(badge, bh / 2, PHONE and 2 or 3)
			badge.ZIndex = 3
			text(badge, "x" .. owned, 0, 0, bw, bh, PHONE and 15 or 22, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).ZIndex = 3
		end
		text(col, PHONE and tier.short or tier.name, 4, nameY, colW - 8, nameH, PHONE and 14 or 20, look.colour, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Name = "PackName"
		local low = 5
		for _, k in ipairs(tier.kinds or {}) do if type(k[1]) == "number" then low = math.min(low, k[1]) end end
		-- the dearer packs are about the LEGENDs: say how likely, straight from the odds
		local legends, all = 0, 0
		for _, k in ipairs(tier.kinds or {}) do all += k[2] if k[1] == "LEGEND" then legends += k[2] end end
		local legendPct = all > 0 and string.format("%g%%", math.floor(legends / all * 1000 + 0.5) / 10) or ""
		local about = id == "legend" and (PHONE and ("LEGEND: " .. legendPct .. " a card") or ("One " .. tier.promise .. "★+ every pack. " .. legendPct .. " of cards are LEGENDS."))
			or PHONE and (tier.promiseKind and ("One " .. tier.promiseKind .. " in it") or tier.aboutPhone or tier.promise and string.format("One %d★+ in it", tier.promise))
			or tier.about or string.format("%d★ and up. One %d★+ every pack.", low, tier.promise)
		text(col, about, pad, aboutY, inner, aboutH, PHONE and 12 or 15, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Name = "PackAbout"
		local half = math.floor((inner - between) / 2)
		local sold = id == "normal" or canSell
		if owned > 0 then
			local open = btn(col, "OPEN", pad, mainY, inner, mainH, THEME.accent, PHONE and 17 or 24, THEME.header)
			open.Name = names[3]
			open.MouseButton1Click:Connect(openIt)
		end
		if sold and not (PHONE and owned > 0) then
			local afford = coins >= price
			local small = owned > 0
			local words = price == 0 and "FREE" or small and ("BUY\n" .. price) or PHONE and ("BUY " .. price) or ("BUY  " .. price .. " coins")
			local buy = btn(col, words, pad, small and lowY or mainY, small and half or inner, small and lowH or mainH,
				(small or not afford) and THEME.panel2 or THEME.good, small and (PHONE and 12 or 14) or (PHONE and 15 or 18),
				afford and (small and THEME.text or THEME.header) or THEME.dim)
			if not small then buy.Font = Enum.Font.GothamBlack end
			buy.Name = names[2]
			buy.MouseButton1Click:Connect(function()
				if locked then return end
				locked = true -- (a second tap while the server answers bought two)
				local ok, state = pcall(function()
					return BuyPackRemote:InvokeServer(id ~= "normal" and id or nil)
				end)
				locked = false
				if ok and state then
					applyState(state)
					show("PACKS")
				else
					msg.Text = string.format("A %s is %d coins. Win some matches!", (tier.name:lower():gsub("^%l", string.upper)), price)
					msg.TextColor3 = THEME.draw
				end
			end)
		elseif owned == 0 then
			text(col, "Not sold where you live", pad, mainY, inner, mainH, PHONE and 11 or 15, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Name = "NotSold"
		end
		local shared = owned > 0 and sold
		local odds = PHONE and btn(back, "?", 2, 2, 44, 44, THEME.panel2, 20, THEME.text)
			or btn(col, "ODDS", shared and pad + inner - half or pad, lowY, shared and half or inner, lowH, THEME.panel2, 16)
		if PHONE then odds.ZIndex = 5 end -- (over the tap on the pack)
		odds.Name = names[4]
		odds.MouseButton1Click:Connect(seeOdds)
	end
	if not canSell then
		msg.Text = "Silver, Gold, Legendary and Classic packs aren't sold where you live."
	end
end

------------------------------------------------------------
-- ROBUX SHOP. Buying is done by Roblox's own purchase box; the server hands over what was
-- bought. Packs and coins show the odds first, and are hidden where the law says no.
------------------------------------------------------------
local MarketplaceService = game:GetService("MarketplaceService")
-- Share concurrent requests only. A new visit asks for the current player price.
local pendingPrices = {}
local function bindPrice(button, item, isPass, prefix)
	local kind = isPass and Enum.InfoType.GamePass or Enum.InfoType.Product
	local key = tostring(kind) .. "/" .. tostring(item.id)
	local waiting = pendingPrices[key]
	local function update(price)
		if button.Parent then button.Text = (prefix or "") .. (price and ("R$ " .. price) or "CHECK") end
	end
	-- 21 Dec: a good answer is kept 5 minutes (LOOKS redraws on every tap), and a failed look-up shows the code's price, not CHECK
	pendingPrices._got = pendingPrices._got or {}
	local got = pendingPrices._got[key]
	if got and os.clock() - got.at < 300 then update(got.price) return end
	update(nil)
	if waiting then table.insert(waiting, update) return end
	waiting = {update}
	pendingPrices[key] = waiting
	task.defer(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfoAsync(item.id, kind) end)
		local price = ok and type(info) == "table" and tonumber(info.PriceInRobux)
		if price then pendingPrices._got[key] = { price = price, at = os.clock() } else price = tonumber(item.price) end
		pendingPrices[key] = nil
		for _, write in ipairs(waiting) do write(price) end
	end)
end

-- SHOP (24 Dec): four cards in a row like the home screen: the LOOKS SHOP and the three extras. Coins and packs are won by
-- playing and never sold for Robux, so there's nothing here about them but one line.
screens.SHOP = function(message)
	title(content, "SHOP")
	local shop = manager and manager.shop or {}
	local gap, x0, top = PHONE and 8 or 22, PHONE and 10 or 26, PHONE and 56 or 72 -- (a phone: clear of BACK)
	local foot = PHONE and 38 or 48 -- the two buttons along the bottom
	local noteH = PHONE and 20 or 30
	local h = CH - top - foot - noteH - (PHONE and 14 or 34)
	local w = math.floor((CW - x0 * 2 - gap * 3) / 4)
	local picH = math.floor(h * (PHONE and 0.38 or 0.46))
	if PHONE then picH = math.min(picH, math.max(36, h - 120)) end
	local btnH = PHONE and 38 or 50
	local r = PHONE and 10 or 16
	local function card(i, name, label, about, colour, pic, rect)
		local x = x0 + (i - 1) * (w + gap)
		local c = box(content, x, top, w, h, THEME.panel, name)
		if not c:FindFirstChild("CardEdge") then THEME.cardEdge(c) end
		local p = box(c, 0, 0, w, picH, colour, "Picture")
		corner(p, r)
		box(p, 0, picH - r, w, r, colour, "Square") -- only the top corners are round
		local s = math.floor(math.min(picH - 12, w - 20))
		local i2 = picture(p, pic, math.floor((w - s) / 2), math.floor((picH - s) / 2), s, s, "ShopIcon")
		if i2 then
			i2.ZIndex = 3
			if rect then i2.ImageRectOffset, i2.ImageRectSize = rect, Vector2.new(128, 128) else corner(i2, r) end
		end
		local nameH = PHONE and 22 or 36
		local size = PHONE and 15 or 21
		while size > 10 and TextService:GetTextSize(label, size, Enum.Font.GothamBlack, Vector2.new(9999, 100)).X > w - 14 do size -= 1 end
		text(c, label, 6, picH + (PHONE and 2 or 8), w - 12, nameH, size, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).TextWrapped = false
		local aboutY = picH + nameH + (PHONE and 2 or 10)
		local a = text(c, about, 8, aboutY, w - 16, h - aboutY - btnH - (PHONE and 6 or 16), PHONE and 14 or 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		a.TextWrapped = true
		if PHONE then
			a.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = 14
			cap.Parent = a
		end
		return c
	end
	local pad = PHONE and 6 or 12
	local sheet = THEME.act("LOOKS")
	local looks = card(1, "ShopLooks", "LOOKS SHOP", "Paint, lights, mascots and card frames.", Color3.fromRGB(120, 60, 190), sheet and sheet[1] or "", sheet and sheet[2])
	local open = btn(looks, "OPEN", pad, h - btnH - pad, w - pad * 2, btnH, THEME.accent, PHONE and 15 or 20, THEME.header)
	open.Name = "OpenLooksShop"
	open.MouseButton1Click:Connect(function() if not locked and screens.LOOKS then show("LOOKS") end end)
	-- GPT's round 7 shop icons (256x256, uploaded 19 Dec 2026)
	local ICONS = { goldKit = "rbxassetid://110418538185713", pitch = "rbxassetid://88889970030123", fireworks = "rbxassetid://102199671798990" }
	local HUES = { Color3.fromRGB(215, 110, 30), Color3.fromRGB(40, 150, 90), Color3.fromRGB(24, 130, 170) }
	for i, pass in ipairs(Data.SHOP.passes) do
		local c = card(i + 1, "Shop_" .. pass.key, pass.name, pass.about, HUES[(i - 1) % #HUES + 1], ICONS[pass.key] or "")
		if shop.passes and shop.passes[pass.key] then
			text(c, "✓ YOURS", pad, h - btnH - pad, w - pad * 2, btnH, PHONE and 15 or 20, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		elseif shop.canSave == false and not shop.tester then
			text(c, "CLOSED", pad, h - btnH - pad, w - pad * 2, btnH, PHONE and 15 or 20, THEME.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		else
			local b = btn(c, shop.tester and "FREE" or "CHECK", pad, h - btnH - pad, w - pad * 2, btnH, THEME.accent, PHONE and 15 or 20, THEME.header)
			b.Name = "Buy_" .. pass.key
			if not shop.tester then bindPrice(b, pass, true) end
			b.MouseButton1Click:Connect(function()
				if locked then return end
				local res = action("buy", pass.key)
				if res and res.message ~= "" then show("SHOP", res.message) end
			end)
		end
	end
	local y = top + h + (PHONE and 6 or 12)
	local note = message or (shop.canSave == false and "Saving is off just now, so the shop is closed.")
		or "Coins and packs are won by playing, never bought with Robux. Ask a grown-up before buying."
	text(content, note, x0, y, CW - x0 * 2, noteH, PHONE and 12 or 17, message and THEME.accent or THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	y += noteH + (PHONE and 2 or 8)
	local half = math.floor((CW - x0 * 2 - gap) / 2)
	local odds = btn(content, PHONE and "PACK ODDS" or "PACK ODDS: see every card's chance", x0, y, half, foot, THEME.panel2, PHONE and 16 or 17)
	odds.Name = "OddsButton"
	odds.MouseButton1Click:Connect(function() if not locked then show("ODDS", "SHOP") end end)
	-- AUDIO CREDITS (CC BY crowd recordings)
	local credits = btn(content, "CREDITS", x0 + half + gap, y, half, foot, THEME.panel2, PHONE and 16 or 17)
	credits.Name = "CreditsButton"
	credits.MouseButton1Click:Connect(function() if not locked and screens.CREDITS then show("CREDITS", "SHOP") end end)
	screens.backButton(content, "ShopBack", function() show("PACKS") end)
end

-- Every kind of card and its chance, as Roblox's rules want: percentages that add up to 100,
-- shown before anything that leads to a pack is bought.
local function percent(x)
	local pct = x * 100
	if pct >= 1 then return string.format("%.4f%%", pct) end
	local places = 4 - math.floor(math.log10(pct))
	return string.format("%." .. places .. "f%%", pct)
end
-- "1 in 10" for 0.10, "12%" for 0.12; of = true gives "12% of" (to go before "cards")
local function shinyWords(p, of)
	local n = 1 / p
	if math.abs(n - math.floor(n + 0.5)) < 1e-6 then return "1 in " .. math.floor(n + 0.5) end
	return string.format("%d%%", math.floor(p * 100 + 0.5)) .. (of and " of" or "")
end
-- CREDITS (branch looks-crests): the AUDIO CREDITS list (MatchSounds.CREDITS: the CC BY crowd recordings need
-- crediting), a scrolling text panel with BACK top right. Reached from SHOP's CREDITS button.
-- Inside its own function: no new locals in the main chunk (Luau's 200-local limit).
;(function()
	screens.CREDITS = function(back)
		title(content, "CREDITS")
		screens.backButton(content, "CreditsBack", function() show(back or "SHOP") end)
		local x0, top = PHONE and 8 or 24, PHONE and 38 or 60
		local w, h = CW - x0 * 2, CH - top - (PHONE and 8 or 16)
		local mod = ReplicatedStorage:FindFirstChild("MatchSounds")
		local ok, ms = pcall(function() return mod and require(mod) end)
		local list = ok and type(ms) == "table" and ms.CREDITS or {}
		local lines = { "AUDIO CREDITS", "" }
		for _, c in ipairs(list) do
			table.insert(lines, string.format("%s: \"%s\" by %s (%s)", c[1], c[2], c[3], c[4]))
			table.insert(lines, "    " .. c[5])
			table.insert(lines, "")
		end
		if #list == 0 then
			table.insert(lines, "The sound list isn't loaded just now.")
		end
		if ok and type(ms) == "table" and ms.CREDITS_NOTE then
			table.insert(lines, ms.CREDITS_NOTE)
		end
		local sc = Instance.new("ScrollingFrame")
		sc.Name = "CreditsScroll"
		sc.Position = UDim2.fromOffset(x0, top)
		sc.Size = UDim2.fromOffset(w, h)
		sc.BackgroundColor3 = THEME.panel
		sc.BorderSizePixel = 0
		sc.ScrollBarThickness = PHONE and 6 or 8
		sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sc.CanvasSize = UDim2.new()
		sc.Parent = content
		corner(sc, 8)
		local t = text(sc, table.concat(lines, "\n"), 12, 10, w - 30, 0, PHONE and 13 or 16, THEME.text, Enum.Font.GothamBold)
		t.Name = "CreditsText"
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.AutomaticSize = Enum.AutomaticSize.Y
	end
end)()

screens.ODDS = function(back, which)
	-- which = a pack level id (nil = MATCHDAY). Tabs along the bottom: MATCHDAY / SILVER / GOLD / LEGENDARY.
	local tier = Data.packTier(which)
	title(content, tier.name .. " ODDS")
	local x0, top = PHONE and 8 or 24, PHONE and 36 or 58
	local w = CW - x0 * 2
	local size = PHONE and 12 or 16
	local week = math.floor(os.time() / 604800) -- the server's Team of the Week uses the same clock
	local rows = Data.tierOdds(tier.id, week, manager and manager.packLevel) -- (packLevel: MATCHDAY and SILVER go by your team)
	local price = tier.price -- the real price (a tester's 0 isn't shown here)
	local introWords = PHONE and string.format("%s, %d coins (coins only): 5 cards, each drawn on its own; %s cards come out SHINY.%s",
			tier.name, price, shinyWords(tier.shiny, true), rows.promiseKind and " At least one CLASSIC (below)." or rows.promise and string.format(" At least one %d-star+ (below).", rows.promise) or "")
		or string.format("%s: %d coins (coins only%s). 5 cards, each drawn on its own with these chances, then %s cards come out SHINY.%s",
			tier.name, price, tier.id == "normal" and "; free ones just for playing" or "", shinyWords(tier.shiny, true),
			rows.promiseKind and " At least one card is a CLASSIC (see below)." or rows.promise and string.format(" At least one card is %d-star or better (see below).", rows.promise) or "")
	if rows.level then
		introWords ..= string.format(" It goes by your team (%d now), up to %d.", rows.level, rows.upTo)
	end
	local intro = text(content, introWords, x0, top, w, PHONE and 30 or 44, size, THEME.text, Enum.Font.GothamBold)
	intro.Name = "OddsIntro"
	intro.TextWrapped = true
	local cols = {{"KIND OF CARD", 0, .30}, {"CARDS", .30, .12}, {"PLAIN", .42, .18}, {"SHINY", .60, .18}, {"EACH CARD", .78, .22}}
	local buttonH = PHONE and 34 or 44
	local promiseH, notesH = rows.promise and (PHONE and 32 or 48) or 0, PHONE and 44 or 60
	local headY = top + (PHONE and 32 or 50)
	-- rows shrink if a long table would run into the buttons
	local room = CH - (PHONE and 6 or 12) - buttonH - 4 - notesH - promiseH - 4 - headY
	local rowH = math.min(PHONE and 24 or 38, math.floor(room / (#rows + 1)))
	local y = headY
	for _, c in ipairs(cols) do
		text(content, c[1], x0 + c[2] * w, y, c[3] * w, rowH, size, THEME.accent, Enum.Font.GothamBlack, c[2] > 0 and Enum.TextXAlignment.Center or nil)
	end
	local total = 0
	for i, r in ipairs(rows) do
		y += rowH
		local panel = box(content, x0, y, w, rowH - 2, i % 2 == 1 and THEME.rowA or THEME.rowB, "OddsRow")
		corner(panel, PHONE and 6 or 10)
		local cells = {r.name, tostring(r.count), percent(r.plain), percent(r.shiny), percent(r.each)}
		for j, c in ipairs(cols) do
			text(panel, cells[j], c[2] * w + (j == 1 and 8 or 0), 0, c[3] * w - (j == 1 and 8 or 0), rowH - 2, size, j == 1 and THEME.text or THEME.dim, Enum.Font.GothamBold, j > 1 and Enum.TextXAlignment.Center or nil)
		end
		total += r.plain + r.shiny
	end
	y += rowH + 4
	if rows.promiseKind == "CLASSIC" then
		local promiseWords = PHONE and string.format("CLASSIC PROMISE: no CLASSIC in the 5 (%s of packs)? The last card is swapped for one of the %d CLASSICs.",
				percent(rows.swap), #Data.classics)
			or string.format("CLASSIC PROMISE: if none of the 5 cards is a CLASSIC (%s of packs), the last card is swapped for one of the %d CLASSICs (each as likely), plain or %s SHINY.",
				percent(rows.swap), #Data.classics, shinyWords(tier.shiny))
		local promise = text(content, promiseWords,
			x0, y, w, promiseH - 2, PHONE and 11 or 15, (TIER_LOOK[tier.id] or TIER_LOOK.normal).colour, Enum.Font.GothamBold)
		promise.Name = "OddsPromise"
		promise.TextWrapped = true
		y += promiseH
	elseif rows.promise then
		-- the promise, told honestly: when it happens and what the swapped-in card can be
		local parts = {}
		for _, t in ipairs(rows.top) do table.insert(parts, string.format("a %s (%s)", t.name, percent(t.chance))) end
		local promiseWords = PHONE and string.format("%d-STAR PROMISE: no %d-star+ card in the 5 (%s of packs this week)? The last card is swapped for %s.",
				rows.promise, rows.promise, percent(rows.swap), table.concat(parts, " or "))
			or string.format("%d-STAR PROMISE: if none of the 5 cards is %d-star or better (%s of packs this week), the last card is swapped for %s, plain or %s SHINY.",
				rows.promise, rows.promise, percent(rows.swap), table.concat(parts, " or "), shinyWords(tier.shiny))
		local promise = text(content, promiseWords,
			x0, y, w, promiseH - 2, PHONE and 11 or 15, (TIER_LOOK[tier.id] or TIER_LOOK.normal).colour, Enum.Font.GothamBold)
		promise.Name = "OddsPromise"
		promise.TextWrapped = true
		y += promiseH
	end
	local notes = text(content, string.format("PLAIN and SHINY together: %s. EACH CARD = the chance of one named card of that kind (plain or shiny). Team of the Week is 11 players that change every week. Probabilities are rounded; the total of the numbers shown may not be exactly 100%%.", percent(total)),
		x0, y, w, notesH, PHONE and 11 or 14, THEME.dim, Enum.Font.GothamBold)
	notes.TextWrapped = true
	local by = CH - (PHONE and 6 or 12) - buttonH
	screens.backButton(content, "OddsBack", function() show(back == "SHOP" and "SHOP" or "PACKS") end)
	-- every pack's odds, one tap away
	local gap = PHONE and 6 or 10
	local tabW = math.floor((w - gap * (#Data.PACK_TIERS - 1)) / #Data.PACK_TIERS)
	for i, t in ipairs(Data.PACK_TIERS) do
		local here = t.id == tier.id
		local tab = btn(content, t.short, x0 + (i - 1) * (tabW + gap), by, tabW, buttonH, here and THEME.accent or THEME.panel2, PHONE and 12 or 17,
			here and THEME.header or (TIER_LOOK[t.id] or TIER_LOOK.normal).colour)
		tab.Name = "OddsTab_" .. t.id
		tab.MouseButton1Click:Connect(function() if not locked and not here then show("ODDS", back, t.id ~= "normal" and t.id or nil) end end)
	end
end

-- Shrink the back of the card to a thin line, then open out the front
local function foil(parent,x,y,w,h)
	local wrap=box(parent,x,y,w,h,Color3.new(1,1,1))
	local radius=Instance.new("UICorner")
	radius.CornerRadius=UDim.new(12/w,0)
	radius.Parent=wrap
	local grad=Instance.new("UIGradient")
	grad.Rotation=38
	grad.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(22,35,94)),
		ColorSequenceKeypoint.new(.42,Color3.fromRGB(0,166,190)),
		ColorSequenceKeypoint.new(.5,Color3.fromRGB(140,251,236)),
		ColorSequenceKeypoint.new(.58,Color3.fromRGB(0,166,190)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(22,35,94)),
	})
	grad.Parent=wrap
	wrap.ClipsDescendants=true
	-- the proper FCG League logo in the middle of the back (plain lettering if it isn't uploaded)
	if LOGO_IMAGE~="" then
		local logo=Instance.new("ImageLabel")
		logo.Name="BackLogo"
		logo.BackgroundTransparency=1
		logo.Image=LOGO_IMAGE
		logo.ScaleType=Enum.ScaleType.Fit
		logo.AnchorPoint=Vector2.new(.5,.5)
		logo.Position=UDim2.fromScale(.5,.5)
		logo.Size=UDim2.fromScale(.86,.62)
		logo.Parent=wrap
	else
		local band=box(wrap,0,0,0,0,THEME.header)
		band.Position=UDim2.fromScale(0,.31)
		band.Size=UDim2.fromScale(1,.38)
		local function line(value,top,height,color,font)
			local t=text(band,value,0,0,w,h,16,color,font,Enum.TextXAlignment.Center)
			t.Position=UDim2.fromScale(0,top)
			t.Size=UDim2.fromScale(1,height)
			t.TextWrapped=false
			t.TextScaled=true
		end
		line("FCG",0,.59,THEME.accent,Enum.Font.GothamBlack)
		line("L E A G U E",.6,.34,THEME.text,Enum.Font.GothamBold)
	end
	-- The world billboard and the flat flip both resize this frame.
	for _,offset in ipairs({9,h-14}) do
		local stripe=box(wrap,0,0,0,0,THEME.accent)
		stripe.Position=UDim2.fromScale(6/w,offset/h)
		stripe.Size=UDim2.fromScale(1-12/w,5/h)
	end
	return wrap
end
local function animate(obj,duration,props)
	local t=TweenService:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
	t:Play()
	return t
end
-- the pack stage is 1080 wide, but a new player's first pack has no side menu, so the screen is wider: the stage goes in
-- the middle and its backdrop fills the whole width (two-player check, 23 Dec: it stopped short of the right edge)
function screens.fillStage(stage,pic)
	local scale=PHONE and math.min(0.72,(CW-16)/(1080*0.95)) or 1 -- the stage's own UIScale on a phone
	stage.Position=UDim2.fromOffset((CW-1080*scale)/2,stage.Position.Y.Offset)
	pic.ScaleType=Enum.ScaleType.Crop
	pic.Position=UDim2.fromOffset(0,stage.Position.Y.Offset)
	pic.Size=UDim2.fromOffset(CW,600*scale)
	pic.Parent=content
end
-- kind: a pack level id ("silver", "gold", "legend"); true = "legend"; nil/false = MATCHDAY
local function revealPack(cards,kind)
	local tier=Data.packTier(kind==true and "legend" or kind)
	local legend=tier.id=="legend"
	local look=TIER_LOOK[tier.id] or TIER_LOOK.normal
	local packName=tier.name
	local heading=title(content,packName)
	-- everything happens on a 1080 x 600 stage, shrunk to fit a phone
	local SW=1080
	local stage=box(content,0,0,SW,600)
	stage.Name="PackStage"
	stage.BackgroundTransparency=1
	if PHONE then
		local s=Instance.new("UIScale")
		s.Scale=math.min(0.72,(CW-16)/(SW*0.95))
		s.Parent=stage
		stage.Position=UDim2.fromOffset((CW-SW*s.Scale)/2,-50)
	end
	local calm=GuiService.ReducedMotionEnabled
	-- the pack sounds (PackShow.SOUNDS / PackShow.playLocal), flat on the screen; silent without PackShow or ids
	local okShow,Show=pcall(function() return require(ReplicatedStorage:FindFirstChild("PackShow")) end)
	if not okShow or type(Show)~="table" or not Show.playLocal then Show=nil end
	local function cue(name,speed,louder)
		if Show then pcall(Show.playLocal,name,speed,louder) end
	end
	local tear=Show and Show.LOOK[tier.id] and Show.LOOK[tier.id].tear or {1,1}
	-- GPT's stage: spotlights and a floor, teal until a shiny card turns, then violet
	local function art(image,x,y,w,h,name)
		local i=Instance.new("ImageLabel")
		i.Name=name
		i.BackgroundTransparency=1
		i.Position=UDim2.fromOffset(x,y)
		i.Size=UDim2.fromOffset(w,h)
		i.Image=image
		i.Parent=stage
		return i
	end
	-- layers: backdrop -3, pedestal -2, colour effects -1, cards and words on top
	stage.ClipsDescendants=true
	local ownStage=PACK_ART.stages[tier.id] or ""
	local backdrop=art(ownStage~="" and ownStage or PACK_ART.stage,0,0,SW,600,"Backdrop")
	backdrop.ZIndex=-3
	local violet=art(ownStage~="" and ownStage or PACK_ART.stageShiny,0,0,SW,600,"BackdropShiny")
	violet.ImageTransparency=1
	violet.ZIndex=-3
	screens.fillStage(stage,backdrop) screens.fillStage(stage,violet)
	if ownStage=="" then art(PACK_ART.pedestal,(SW-780)/2,382,780,120,"Pedestal").ZIndex=-2 end
	-- Colour effects by grade, all behind the card (it's drawn after them):
	-- 1 new: a soft teal glow / 2 shiny: violet beams and burst, the stage turns violet /
	-- 3 special edition: gold beams, burst, star explosion, a shake /
	-- 4 LEGEND: rainbow beams, one gold flash, a big star explosion, the stage shakes.
	local GRADE={
		[1]={colours={Color3.fromRGB(80,230,200)},beams=0,stars=0},
		[2]={colours={Color3.fromRGB(190,110,255),Color3.fromRGB(240,180,255)},beams=10,stars=12,burst=PACK_ART.burstShiny},
		[3]={colours={Color3.fromRGB(255,205,40),Color3.fromRGB(255,240,160)},beams=14,stars=20,burst=PACK_ART.burst,shake=6},
		[4]={colours={Color3.fromRGB(255,80,80),Color3.fromRGB(255,170,40),Color3.fromRGB(255,235,60),Color3.fromRGB(80,230,120),
			Color3.fromRGB(70,170,255),Color3.fromRGB(190,110,255)},beams=18,stars=40,burst=PACK_ART.burst,shake=12,flash=true},
		-- the SILVER / GOLD PACK's own glow behind the sealed pack (no shake, no flash)
		silver={colours=TIER_LOOK.silver.glow,beams=12,stars=0},
		gold={colours=TIER_LOOK.gold.glow,beams=12,stars=0,burst=PACK_ART.burst},
	}
	local function gradeShow(grade,cx,cy,shiny)
		local g=GRADE[grade]
		if not g then return end
		local first=g.colours[1]
		-- the glow: a soft ring of colour that swells behind the card
		local glow=Instance.new("ImageLabel")
		glow.Name="Glow"
		glow.BackgroundTransparency=1
		glow.Image=PACK_ART.burst
		glow.ImageColor3=first
		glow.AnchorPoint=Vector2.new(.5,.5)
		glow.Position=UDim2.fromOffset(cx,cy)
		glow.Size=UDim2.fromOffset(grade==1 and 300 or 380,grade==1 and 300 or 380)
		glow.ImageTransparency=grade==1 and .35 or .15
		glow.ZIndex=-1
		glow.Parent=stage
		local gs=Instance.new("UIScale")
		gs.Scale=calm and 1 or .3
		gs.Parent=glow
		animate(gs,.35,{Scale=1})
		task.delay(grade==1 and .8 or 1.6,function()
			if glow.Parent then animate(glow,.4,{ImageTransparency=1}) end
		end)
		game:GetService("Debris"):AddItem(glow,2.2)
		if g.burst then
			local burst=Instance.new("ImageLabel")
			burst.Name="Burst"
			burst.BackgroundTransparency=1
			burst.Image=shiny and PACK_ART.burstShiny or g.burst
			burst.AnchorPoint=Vector2.new(.5,.5)
			burst.Position=UDim2.fromOffset(cx,cy)
			burst.Size=UDim2.fromOffset(360,360)
			burst.ZIndex=-1
			burst.Parent=stage
			if not calm then animate(burst,1.6,{Rotation=40}) end
			task.delay(1.4,function()
				if burst.Parent then animate(burst,.4,{ImageTransparency=1}) end
			end)
			game:GetService("Debris"):AddItem(burst,2)
		end
		-- light beams fanning out from behind the card, slowly turning
		if g.beams>0 then
			local fan=Instance.new("Frame")
			fan.Name="Beams"
			fan.BackgroundTransparency=1
			fan.AnchorPoint=Vector2.new(.5,.5)
			fan.Position=UDim2.fromOffset(cx,cy)
			fan.Size=UDim2.fromOffset(2,2)
			fan.ZIndex=-1
			fan.Parent=stage
			local long=grade==4 and 900 or 640
			for b=1,g.beams do
				-- a see-through arm turned about the card's middle; the beam is its top half
				local arm=Instance.new("Frame")
				arm.BackgroundTransparency=1
				arm.AnchorPoint=Vector2.new(.5,.5)
				arm.Position=UDim2.fromScale(.5,.5)
				arm.Size=UDim2.fromOffset(grade==4 and 30 or 22,long)
				arm.Rotation=360*b/g.beams
				arm.ZIndex=-1
				arm.Parent=fan
				local beam=Instance.new("Frame")
				beam.BorderSizePixel=0
				beam.BackgroundColor3=g.colours[(b-1)%#g.colours+1]
				beam.Size=UDim2.fromScale(1,.5)
				beam.BackgroundTransparency=1
				beam.ZIndex=-1
				local fade=Instance.new("UIGradient")
				fade.Rotation=90 -- faint at the tip, bright near the card
				fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.6,.45),NumberSequenceKeypoint.new(1,.15)})
				fade.Parent=beam
				beam.Parent=arm
				animate(beam,.3,{BackgroundTransparency=0})
				task.delay(1.5,function()
					if beam.Parent then animate(beam,.5,{BackgroundTransparency=1}) end
				end)
			end
			if not calm then
				TweenService:Create(fan,TweenInfo.new(2.1,Enum.EasingStyle.Linear),{Rotation=grade==4 and 120 or 60}):Play()
			end
			game:GetService("Debris"):AddItem(fan,2.2)
		end
		if shiny then
			animate(violet,.35,{ImageTransparency=0})
		end
		-- one soft flash of gold for a legend (never more: flashing can make some people ill)
		if g.flash then
			local f=box(stage,0,0,SW,600,Color3.fromRGB(255,225,120),"LegendFlash")
			f.BackgroundTransparency=1
			f.ZIndex=20
			TweenService:Create(f,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,true),{BackgroundTransparency=calm and .85 or .45}):Play()
			game:GetService("Debris"):AddItem(f,.7)
		end
		-- the explosion: stars flying out
		for k=1,g.stars do
			local angle=math.pi*2*k/g.stars+math.random()*.3
			local dist=(grade==4 and 320 or 200)*(0.6+math.random()*.5)
			local star=text(stage,math.random()<.5 and "✦" or "★",cx-17,cy-17,34,34,grade==4 and 30 or 24,g.colours[(k-1)%#g.colours+1],Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
			star.ZIndex=12
			local stroke=Instance.new("UIStroke")
			stroke.Thickness=1.5
			stroke.Color=Color3.fromRGB(30,20,50)
			stroke.Parent=star
			animate(star,calm and .3 or .7,{Position=UDim2.fromOffset(cx-17+dist*math.cos(angle),cy-17+dist*math.sin(angle)),TextTransparency=1,Rotation=calm and 0 or 160})
			animate(stroke,calm and .3 or .7,{Transparency=1})
			game:GetService("Debris"):AddItem(star,.8)
		end
		-- and a shake
		if g.shake and not calm then
			task.spawn(function()
				local home=stage.Position
				for k=1,6 do
					local d=g.shake*(1-k/7)
					local m=math.max(1,math.floor(d))
					stage.Position=home+UDim2.fromOffset(math.random(-m,m),math.random(-m,m))
					task.wait(.04)
				end
				stage.Position=home
			end)
		end
	end
	local bar=heading.Parent
	if bar and bar.Name=="HeaderArt" then
		bar.ZIndex=5 -- the header stays on top of the stage
		heading.ZIndex=6
	end
	-- the wind-up: the pack lifts and shakes, then the strip tears off the top
	-- a LEGENDARY pack uses GPT's own legendary wrapper and seal (same size, place and tween,
	-- white tint); a normal pack is unchanged. SILVER / GOLD use their own art once it's uploaded,
	-- until then the normal wrapper and strip tinted silver / gold.
	local ownWrapper=(look.wrapper~=nil and look.wrapper~="") and look.wrapper or nil
	local wrapper=art(legend and PACK_ART.legendWrapper or ownWrapper or PACK_ART.wrapper,SW/2-116,150,232,348,"Wrapper")
	local strip=art(legend and PACK_ART.legendStrip or (look.strip~="" and look.strip) or PACK_ART.strip,SW/2-116,150,232,55,"TearStrip")
	if look.tint and not ownWrapper then
		wrapper.ImageColor3=look.tint
		strip.ImageColor3=look.tint
	end
	if tier.id=="silver" or tier.id=="gold" or tier.id=="classic" then
		-- SILVER / GOLD / CLASSIC: a matching glow behind the pack and a label under the pedestal
		local label=text(stage,"★  "..tier.name.."  ★",SW/2-220,512,440,44,34,look.colour,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		label.Name="TierLabel"
		label.ZIndex=12
		local edge=Instance.new("UIStroke")
		edge.Thickness=2
		edge.Color=tier.id=="gold" and Color3.fromRGB(60,35,0) or tier.id=="classic" and Color3.fromRGB(90,15,25) or Color3.fromRGB(30,36,60)
		edge.Parent=label
		gradeShow(tier.id,SW/2,324,false)
	end
	if legend then
		-- LEGENDARY: gold beams behind it and a LEGENDARY label
		local label=text(stage,"★  LEGENDARY  ★",SW/2-200,512,400,44,34,Color3.fromRGB(255,205,40),Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		label.Name="LegendLabel"
		label.ZIndex=12
		local edge=Instance.new("UIStroke")
		edge.Thickness=2
		edge.Color=Color3.fromRGB(60,35,0)
		edge.Parent=label
		gradeShow(3,SW/2,324,false)
	end
	cue("pack_shake",tear[1],tear[2])
	if not calm then
		animate(wrapper,.22,{Position=UDim2.fromOffset(SW/2-116,112)})
		animate(strip,.22,{Position=UDim2.fromOffset(SW/2-116,112)}).Completed:Wait()
		for k=1,4 do
			local r=(k%2==0) and -4 or 4
			animate(wrapper,.06,{Rotation=r})
			animate(strip,.06,{Rotation=r}).Completed:Wait()
		end
		animate(wrapper,.05,{Rotation=0})
		animate(strip,.05,{Rotation=0}).Completed:Wait()
	else
		wrapper.Position=UDim2.fromOffset(SW/2-116,112)
		strip.Position=UDim2.fromOffset(SW/2-116,112)
		task.wait(.25)
	end
	cue("pack_tear",tear[1],tear[2])
	animate(strip,.32,{Position=UDim2.fromOffset(SW/2+175,10),Rotation=calm and 0 or 35,ImageTransparency=.2})
	task.wait(.12)
	animate(wrapper,.35,{Position=UDim2.fromOffset(SW/2-116,625),Rotation=calm and 0 or -14}).Completed:Wait()
	strip:Destroy()
	wrapper:Destroy()
	-- effects grade (same as PackShow.grade): 4 LEGEND, 3 special edition or 5-star, 2 shiny, 1 new, 0 duplicate
	local function priority(pull)
		local e=Data.BY_KEY[pull.key]
		return (e.edition=="LEGEND" or e.edition=="CLASSIC") and 4 or (e.edition or (e.stars or 0)>=5) and 3 or pull.shiny and 2 or pull.isNew and 1 or 0
	end
	-- card level, lowest to highest (same as PackShow.level): 1 a 1-star duplicate, 2 a 2-star or NEW 1-star,
	-- 3 a 3-star, 4 a 4-star or shiny, 5 a 5-star / Team of the Week, 6 a LEGEND. Picks the order and the sound.
	local function level(pull)
		if Show then return Show.level(pull,Data.BY_KEY[pull.key]) end
		local g,stars=priority(pull),Data.BY_KEY[pull.key].stars or 1
		return g==4 and 6 or g==3 and 5 or (pull.shiny or stars>=4) and 4 or stars>=3 and 3 or (stars>=2 or pull.isNew) and 2 or 1
	end
	-- lowest first, the best saved for last (same order as PackShow.order and the in-world end screen)
	for i,pull in ipairs(cards) do pull.index=i end
	table.sort(cards,function(a,b)
		local x,y=level(a),level(b)
		if x~=y then return x<y end
		x,y=priority(a),priority(b)
		if x~=y then return x<y end
		x,y=Data.BY_KEY[a.key].stars or 0,Data.BY_KEY[b.key].stars or 0
		if x~=y then return x<y end
		if (a.shiny==true)~=(b.shiny==true) then return b.shiny==true end
		return a.index<b.index
	end)
	local back={}
	local function left(i) return (SW-204*#cards)/2+10+204*(i-1) end
	for i=1,#cards do
		back[i]=foil(stage,SW/2-92,132,184,276)
		animate(back[i],.24,{Position=UDim2.fromOffset(left(i),132)})
	end
	task.wait(.26)
	local fresh,rare=0,0
	for i,pull in ipairs(cards) do
		local e=Data.BY_KEY[pull.key]
		local x=left(i)
		local special=priority(pull)>=2
		heading.Text=e.edition or (pull.shiny and "SHINY STICKER" or packName)
		local roll=i==#cards and i>1 and level(pull)>=4 -- the best card's last: a drum roll while its back waits
		if roll then cue("drumroll") end
		if special then
			local halo=Instance.new("UIStroke")
			halo.Thickness=4
			halo.Color=THEME.accent
			halo.Parent=back[i]
			animate(back[i],.18,{Position=UDim2.fromOffset(x,104)})
			task.wait(.25)
		end
		if roll then task.wait((Show and Show.DRUMROLL_WAIT or .7)-(special and .25 or 0)) end
		animate(back[i],.13,{Position=UDim2.fromOffset(x+92,132),Size=UDim2.fromOffset(0,276)}).Completed:Wait()
		back[i]:Destroy()
		gradeShow(priority(pull),x+92,270,pull.shiny)
		cue(Show and Show.CUES[level(pull)] or "")
		if pull.shiny then cue("shiny_sparkle") end
		local card=makeCard(e,pull.shiny,UDim2.fromOffset(184,276))
		card.AnchorPoint=Vector2.new(.5,.5)
		card.Position=UDim2.fromOffset(x+92,270)
		card.Parent=stage
		local scale=Instance.new("UIScale")
		scale.Scale=.06
		scale.Parent=card
		animate(scale,.19,{Scale=special and 1.1 or 1})
		if special then
			task.wait(priority(pull)>=4 and .6 or .28) -- let the big ones be enjoyed
			animate(scale,.14,{Scale=1})
		end
		if pull.isNew then fresh=fresh+1 end
		if pull.shiny then rare=rare+1 end
		local tag=pull.isNew and "NEW" or "DUPLICATE"
		-- the label sits on a dark tag so it reads on the bright pedestal
		local words=(pull.shiny and "SHINY  /  " or "")..tag
		local tagW=pull.shiny and 150 or 112
		local pill=box(stage,x+92-tagW/2,424,tagW,28,Color3.fromRGB(16,22,52),"Tag")
		corner(pill,14)
		local ring=Instance.new("UIStroke")
		ring.Color=pull.shiny and Color3.fromRGB(190,110,255) or pull.isNew and THEME.good or THEME.dim
		ring.Thickness=2
		ring.Parent=pill
		text(pill,words,0,0,tagW,28,15,pull.shiny and THEME.accent or pull.isNew and THEME.good or THEME.dim,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		task.wait(REVEAL_DELAY-.13)
	end
	heading.Text=string.format((tier.id~="normal" and tier.short.." " or "").."PACK OPENED     %d NEW     %d DUPLICATES     %d SHINY",fresh,#cards-fresh,rare)
end
-- the pack's and the cards' pictures, before they're shown (24 Dec: a new player's first card came up as words floating in the
-- air, its picture still on the way). Waits for them, but never more than 2.5 seconds. No cards = just start loading them all.
function screens.readyCards(cards,kind)
	local list,seen={},{}
	local function add(id)
		if type(id)~="string" or id=="" or seen[id] then return end
		seen[id]=true
		local i=Instance.new("ImageLabel")
		i.Image=id
		table.insert(list,i)
	end
	local look=TIER_LOOK[kind or "normal"] or TIER_LOOK.normal
	if cards then
		for _,pull in ipairs(cards) do
			local e=Data.BY_KEY[pull.key]
			if e then add((HEADER_ART._cards.pick(e,pull.shiny))) end
			if pull.shiny then add(HEADER_ART._cards.ShinyOverlay) end
		end
		add(kind=="legend" and PACK_ART.legendWrapper or look.wrapper or PACK_ART.wrapper)
		add(kind=="legend" and PACK_ART.legendStrip or look.strip or PACK_ART.strip)
	else
		add(look.art) add(PACK_ART.wrapper) add(PACK_ART.strip)
		for _,n in ipairs({"Common","Uncommon","Rare","Epic","Elite","ShinyOverlay"}) do add(HEADER_ART._cards[n]) end
		for _,id in pairs(CREST_IMAGES) do add(id) end
		add(PACK_ART.stage)
	end
	add(CARD_BACK_IMAGE) add(LOGO_IMAGE) add(PACK_ART.burst)
	local done=false
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
		done=true
		for _,i in ipairs(list) do i:Destroy() end
	end)
	if not cards then return end
	local started=os.clock()
	while not done and os.clock()-started<2.5 do task.wait(.05) end
end
screens.OPENING = function(kind)
	locked=true
	-- where to after it: a new player's first pack leads to making the club, one won in the first matches to the next match
	local nextUp=manager.clubCreated==false and "NEWCLUB" or screens.packNext
	screens.packNext=nil
	local tier=Data.packTier(kind)
	-- IN-WORLD PACK OPENING (screens.worldPack, src/PackShow.lua): over your player's head when he's
	-- standing about in the world; otherwise (or if it goes wrong) the OPENING stage as before
	local world=screens.worldPack
	local inWorld=world~=nil and world.ok()
	local ok,result=pcall(function() return OpenPackRemote:InvokeServer(tier.id~="normal" and tier.id or nil,inWorld or nil) end)
	if not ok or not result then
		locked=false
		show(nextUp=="FIXTURE" and "CLUB" or nextUp or "PACKS")
		return
	end
	applyState(result.state)
	if nextUp=="NEWCLUB" then screens.mark("first pack open") end
	screens.readyCards(result.cards,tier.id)
	local shown,err=false,nil
	if inWorld then
		shown,err=pcall(world.play,result.cards,tier.id)
		if shown then
			shown,err=pcall(world.summary,result.cards,tier.id)
		end
		if not shown then
			warn("In-world pack opening failed, using the screen",err)
			content:ClearAllChildren()
		end
	end
	if not shown then
		shown,err=pcall(revealPack,result.cards,tier.id)
	end
	locked=false
	if not shown then
		warn("Pack display failed",err)
		show(nextUp=="FIXTURE" and "CLUB" or nextUp or "BOOK")
		return
	end
	for n, line in ipairs(result.gold or {}) do
		local banner = box(content, 60, 60 + (n - 1) * 70, CW - 120, 60, Color3.fromRGB(120, 92, 10), "GoldBanner")
		corner(banner, 8)
		text(banner, "★ " .. line, 16, 0, CW - 152, 60, 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	end
	-- WHO GETS INTO YOUR TEAM: the server worked out where the new cards help (result.fits); one tap puts them in
	;(function()
		local fits = result.fits
		local top = type(fits) == "table" and fits.ins and fits.ins[1]
		local e = top and Data.BY_KEY[top.key]
		if not e then return end
		local w, h = PHONE and CW - 16 or 860, PHONE and 50 or 52
		local x, y = math.floor((CW - w) / 2), CH - (PHONE and 54 or 90) - h - (PHONE and 4 or 6)
		if PHONE then
			-- a phone has no room under the cards: they shrink a little to make it
			local stage = content:FindFirstChild("PackStage")
			local s = stage and stage:FindFirstChildOfClass("UIScale")
			if s then
				s.Scale = math.min(s.Scale, (y - 4 - 42) / 320) -- cards and tags are 132 to 452 down the stage
				stage.Position = UDim2.fromOffset((CW - 1080 * s.Scale) / 2, 42 - 132 * s.Scale)
			end
		end
		local bar = box(content, x, y, w, h, THEME.panel, "IntoTeam")
		bar.ZIndex = 4
		local bw = PHONE and 124 or 160
		local n = #fits.ins
		local out = Data.BY_KEY[top.out]
		local function line(words)
			bar:ClearAllChildren()
			local ring = Instance.new("UIStroke")
			ring.Color = THEME.good
			ring.Thickness = 2
			ring.Parent = bar
			corner(bar, 8)
			local t = text(bar, words, 12, 0, w - bw - 28, h, PHONE and 14 or 18, THEME.text, Enum.Font.GothamBold)
			t.Name = "IntoTeamText"
			t.TextWrapped = false
			t.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = PHONE and 14 or 18
			cap.Parent = t
		end
		-- a wee gain can round to the same number: then just say who gets in
		local rating = fits.after > fits.before and string.format("TEAM %.1f › %.1f", fits.before, fits.after) or ""
		line(n == 1 and string.format("%s gets in your team at %s for %s: +%d!   %s", e.player.name, top.role, out and out.player.name or "?", top.gain, rating)
			or string.format("%d of these get in your team! Best: %s at %s, +%d.   %s", n, e.player.name, top.role, top.gain, rating))
		local put = btn(bar, n == 1 and "PUT HIM IN" or "PUT THEM IN", w - bw - 4, 3, bw, h - 6, THEME.good, PHONE and 14 or 17, THEME.header)
		put.Name = "PutInTeam"
		put.ZIndex = 5
		put.Activated:Connect(function()
			if locked then return end
			-- Wait for the server's XI before Next Match can request kick-off.
			locked = true
			local done = setTeam(fits.formation, fits.slots)
			locked = false
			if not bar.Parent then return end
			line(done and string.format("✓ IN YOUR TEAM!   %s   %s", e.player.name, rating) or "Your team has changed. Pick him in TACTICS.")
		end)
	end)()
	if nextUp=="FIXTURE" then
		-- Match two can start from the pack itself. Keep a route to the club for tactics.
		local gap, w, side = 10, PHONE and 234 or 304, PHONE and 126 or 164
		local x,y,h = math.floor((CW-w-side-gap)/2),CH-(PHONE and 54 or 90),PHONE and 50 or 60
		local home = btn(content,"MY CLUB",x,y,side,h,THEME.panel2,PHONE and 16 or 20)
		home.Name = "PackClub"
		home.Activated:Connect(function() if not locked then show("CLUB") end end)
		local play = btn(content,"PLAY NEXT MATCH  ›",x+side+gap,y,w,h,THEME.accent,PHONE and 17 or 21,THEME.header)
		play.Name = "PackNext"
		play.Activated:Connect(function()
			if locked or not play.Parent then return end
			screens.startNextFixture(function(seconds)
				-- Respect the normal server cooldown even if someone skipped match one.
				if not play.Parent then return end
				play.Text = string.format("READY IN %ds", seconds)
				task.delay(seconds,function() if play.Parent then play.Text="PLAY NEXT MATCH  ›" end end)
			end)
		end)
		return
	end
	if nextUp then -- one way on (no selling, trading or menus on a new player yet)
		local on = btn(content, nextUp == "NEWCLUB" and "NEXT: YOUR CLUB  ›" or "MY CLUB  ›", CW / 2 - 140, CH - (PHONE and 54 or 90), 280, PHONE and 50 or 60,
			THEME.accent, PHONE and 18 or 22, THEME.header)
		on.Name = "PackNext"
		on.Activated:Connect(function()
			if not locked then show(nextUp) end
		end)
		return
	end
	local left = tierPacks[tier.id] or 0
	local selling = false -- SELL DUPLICATES is working through them
	local again = btn(content, left > 0 and "OPEN ANOTHER" or "DONE", CW / 2 - 110, CH - (PHONE and 54 or 90), 220, 50, THEME.accent, 18, THEME.header)
	again.Name = "OpenAnother"
	again.MouseButton1Click:Connect(function()
		if locked or selling then return end
		if left > 0 then show("OPENING", kind) else show("PACKS") end
	end)
	-- with packs left there was only OPEN ANOTHER, so you had to open every pack to get out (21 Dec): DONE too
	if left > 0 then
		local done = btn(content, "DONE", CW - (PHONE and 112 or 150), PHONE and 6 or 10, PHONE and 100 or 130, PHONE and 36 or 44, THEME.panel2, PHONE and 16 or 18)
		done.Name = "PackDone"
		done.ZIndex = 5
		done.MouseButton1Click:Connect(function()
			if not locked and not selling then show("PACKS") end
		end)
	end
	-- DUPLICATES (Mark, 20 Dec: "duplicate cards should be tradeable or sellable"): right here after the pack, SELL
	-- the plain duplicates this pack gave you (one "sell" each, the server's usual rules: it always keeps one, shiny
	-- and gold cards stay) or TRADE them (the Market's TRADE & SELL tab). Nothing new on the server.
	;(function()
		local dupes, worth = {}, 0
		for _, pull in ipairs(result.cards or {}) do
			local e = Data.BY_KEY[pull.key]
			if e and not pull.isNew and not pull.shiny then
				table.insert(dupes, pull.key)
				worth += sellPrices[e.stars or 1] or 2
			end
		end
		if #dupes == 0 then return end
		local bw = PHONE and 190 or 220
		local by = CH - (PHONE and 54 or 90)
		local sellB = btn(content, string.format("SELL %d DUPLICATE%s  +%d", #dupes, #dupes == 1 and "" or "S", worth),
			CW / 2 - 110 - 12 - bw, by, bw, 50, THEME.panel2, PHONE and 14 or 16)
		sellB.Name = "SellDuplicates"
		sellB.TextWrapped = true
		screens.btnIcon(sellB, "market", "sell")
		local tradeB = btn(content, "TRADE THEM", CW / 2 + 110 + 12, by, bw, 50, THEME.panel2, PHONE and 14 or 16)
		tradeB.Name = "TradeDuplicates"
		screens.btnIcon(tradeB, "market", "spares")
		tradeB.Activated:Connect(function()
			if not locked and not selling then show("MARKET", "TRADE") end
		end)
		local busy = false
		sellB.Activated:Connect(function()
			if locked or busy then return end
			busy, selling = true, true
			sellB.Text = "SELLING..."
			local sold, got = 0, 0
			for i, key in ipairs(dupes) do
				if i > 1 then task.wait(0.3) end -- the server takes one request a quarter of a second
				if not sellB.Parent then break end
				-- the server's answer says what it paid ("Sold 1 spare sticker for 4 coins."); the coins
				-- shown in the header update a moment later, so they can't be used to tell
				local r = action("sell", key)
				local paid = r and type(r.message) == "string" and tonumber(r.message:match("^Sold %d+ spare stickers? for (%d+) coins"))
				if paid then
					sold += 1
					got += paid
				end
			end
			selling = false
			if not sellB.Parent then return end
			sellB.Text = sold > 0 and string.format("SOLD %d  +%d COINS", sold, got) or "KEPT (NOTHING TO SELL)"
			sellB.AutoButtonColor = false
		end)
	end)()
end

------------------------------------------------------------
-- LIVE MATCH ON YOUR REAL PITCH (branch live-pitch). ModuleScript LivePitch in ReplicatedStorage plays the
-- matches being played near you out on the real pitch, and gives your own match WATCH ON PITCH. Missing
-- module (or the server's LivePitchServer) = nothing happens. screens.livePitch = { minute(n), watch(on) }:
-- the match screen tells it each minute it shows. All in one function: no new top-level locals (Luau's 200 limit).
------------------------------------------------------------
;(function()
	task.spawn(function()
		local mod = ReplicatedStorage:WaitForChild("LivePitch", 10)
		local ok, LP = pcall(function() return mod and require(mod) end)
		if not ok or type(LP) ~= "table" or not LP.start then return end
		local okStart, h = pcall(LP.start, { playerGui = playerGui, phone = function() return PHONE end,
			setWindowOpen = setWindowOpen, openGui = openGui, watchInMenu = true,
			matchShowing = function() return currentScreen == "MATCH" and gui.Enabled end,
			-- TICKETS (screens.duel): watching two other players
			windowOpen = function() return gui.Enabled end, canSit = function() return not locked end,
			seat = function(what) if screens.duel then screens.duel.fire(what) end end })
		if okStart and type(h) == "table" then
			screens.livePitch = h
		elseif not okStart then
			warn("[LivePitch] " .. tostring(h))
		end
	end)
end)()

------------------------------------------------------------
-- IN-WORLD PACK OPENING (branch world-pack-opening). ModuleScript PackShow in ReplicatedStorage does the 3D
-- show; this block hands it the real card faces (makeCard) and hides the window while it plays. Missing
-- module = the OPENING stage as before. All in one function: no new top-level locals (Luau's 200 limit).
-- screens.worldPack = { ok(), play(cards, tierId), summary(cards, tierId) } (used by screens.OPENING).
------------------------------------------------------------
;(function()
local okMod, Show = pcall(function() return require(ReplicatedStorage:WaitForChild("PackShow", 10)) end)
if not okMod or type(Show) ~= "table" or not Show.play then return end
local W = {}
-- the pack's own art, as the OPENING stage uses it
local function packArt(tierId)
	local look = TIER_LOOK[tierId] or TIER_LOOK.normal
	if tierId == "legend" then return PACK_ART.legendWrapper, PACK_ART.legendStrip, nil end
	local own = (look.wrapper ~= nil and look.wrapper ~= "") and look.wrapper or nil
	return own or PACK_ART.wrapper, (look.strip ~= nil and look.strip ~= "") and look.strip or PACK_ART.strip, (not own) and look.tint or nil
end
local function face(pull, entry)
	if not entry then return nil end
	local ok, card = pcall(makeCard, entry, pull.shiny, UDim2.fromScale(1, 1))
	return ok and card or nil
end
local function back()
	local ok, f = pcall(foil, nil, 0, 0, 184, 276)
	return ok and f or nil
end
local function options(root, tierId, cards, own, who)
	local wrapper, strip, tint = packArt(tierId)
	return { root = root, tier = tierId, cards = cards, byKey = Data.BY_KEY, makeFace = face, makeBack = back,
		packImage = wrapper, stripImage = strip, tint = tint, burstImage = PACK_ART.burst,
		calm = GuiService.ReducedMotionEnabled, own = own, camera = own and workspace.CurrentCamera or nil,
		phone = PHONE, who = who, guiParent = playerGui }
end
-- in the world, with the camera free (not a kit/stadium view)
function W.ok()
	return Show.canPlay(localPlayer, workspace.CurrentCamera, kitOrbit ~= nil or not gui.Enabled)
end
-- your own pack: the window hides, the show plays at your player, then the window comes back
function W.play(cards, tierId)
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then error("no character") end
	setWindowOpen(false)
	openGui.Enabled = false
	GuiService.TouchControlsEnabled = false
	local handle, controls
	local ok, err = pcall(function()
		handle = Show.play(options(root, tierId, cards, true, nil))
		controls = Show.controls(playerGui, handle, (Show.LOOK[tierId] or Show.LOOK.normal).name, PHONE)
		handle.wait(40)
	end)
	if controls then controls:Destroy() end
	if handle and not handle.finished then handle.skip() handle.wait(2) end
	setWindowOpen(true)
	if not ok then error(err) end
end
-- after the show: the same end picture as the OPENING stage (the cards in a row, NEW / SHINY tags, totals)
function W.summary(cards, tierId)
	local tier = Data.packTier(tierId)
	local ordered = Show.order(cards, Data.BY_KEY)
	local fresh, rare = 0, 0
	for _, pull in ipairs(ordered) do
		if pull.isNew then fresh += 1 end
		if pull.shiny then rare += 1 end
	end
	local heading = title(content, string.format((tier.id ~= "normal" and tier.short .. " " or "") .. "PACK OPENED     %d NEW     %d DUPLICATES     %d SHINY", fresh, #ordered - fresh, rare))
	local SW = 1080
	local stage = box(content, 0, 0, SW, 600)
	stage.Name = "PackStage"
	stage.BackgroundTransparency = 1
	stage.ClipsDescendants = true
	if PHONE then
		local s = Instance.new("UIScale")
		s.Scale = math.min(0.72, (CW - 16) / (SW * 0.95))
		s.Parent = stage
		stage.Position = UDim2.fromOffset((CW - SW * s.Scale) / 2, -50)
	end
	local own = PACK_ART.stages[tier.id] or ""
	for _, a in ipairs({ { own ~= "" and own or PACK_ART.stage, 0, 0, SW, 600, "Backdrop", -3 }, own == "" and { PACK_ART.pedestal, (SW - 780) / 2, 382, 780, 120, "Pedestal", -2 } or nil }) do
		local i = Instance.new("ImageLabel")
		i.Name = a[6]
		i.BackgroundTransparency = 1
		i.Image = a[1]
		i.Position = UDim2.fromOffset(a[2], a[3])
		i.Size = UDim2.fromOffset(a[4], a[5])
		i.ZIndex = a[7]
		i.Parent = stage
		if a[6] == "Backdrop" then screens.fillStage(stage, i) end
	end
	local bar = heading.Parent
	if bar and bar.Name == "HeaderArt" then
		bar.ZIndex = 5
		heading.ZIndex = 6
	end
	for i, pull in ipairs(ordered) do
		local e = Data.BY_KEY[pull.key]
		local x = (SW - 204 * #ordered) / 2 + 10 + 204 * (i - 1)
		if e then
			local card = makeCard(e, pull.shiny, UDim2.fromOffset(184, 276))
			card.AnchorPoint = Vector2.new(.5, .5)
			card.Position = UDim2.fromOffset(x + 92, 270)
			card.Parent = stage
		end
		local tagW = pull.shiny and 150 or 112
		local pill = box(stage, x + 92 - tagW / 2, 424, tagW, 28, Color3.fromRGB(16, 22, 52), "Tag")
		corner(pill, 14)
		local ring = Instance.new("UIStroke")
		ring.Color = pull.shiny and Color3.fromRGB(190, 110, 255) or pull.isNew and THEME.good or THEME.dim
		ring.Thickness = 2
		ring.Parent = pill
		text(pill, Show.tag(pull), 0, 0, tagW, 28, 15, pull.shiny and THEME.accent or pull.isNew and THEME.good or THEME.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	end
	-- GPT's sticker gull (assets/ui/sticker-gull, "Hoard"): a pack with nothing new
	if #ordered > 0 and fresh == 0 then
		local gi = Instance.new("ImageLabel") gi.Name = "StickerGull" gi.BackgroundTransparency = 1
		gi.Image = "rbxassetid://86684260999886" gi.ImageRectSize = Vector2.new(512, 512) gi.ImageRectOffset = Vector2.new(512, 512)
		gi.ScaleType = Enum.ScaleType.Fit
		gi.Position = UDim2.fromOffset(SW - 150, 452) gi.Size = UDim2.fromOffset(140, 140) gi.ZIndex = 4 gi.Parent = stage
	end
end
screens.worldPack = W
-- someone else nearby opened one: play it over his head (no camera, no buttons; at most Show.MAX_OTHERS at once)
local others = 0
task.spawn(function()
	local ev = remotes:WaitForChild("PackShow", 30)
	if not ev then return end
	ev.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" or type(info.cards) ~= "table" or #info.cards > 10 then return end
		if info.userId == localPlayer.UserId or others >= Show.MAX_OTHERS then return end
		local who = Players:GetPlayerByUserId(info.userId)
		local char = who and who.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		if not root or not cam or (cam.CFrame.Position - root.Position).Magnitude > Show.RANGE + 30 then return end
		others += 1
		local ok, handle = pcall(Show.play, options(root, Data.packTier(info.tier).id, info.cards, false, tostring(info.name or who.DisplayName)))
		task.spawn(function()
			if ok and handle then pcall(handle.wait, 40) end
			others -= 1
		end)
	end)
end)
end)()

------------------------------------------------------------
-- GROUND: upgrade your stadium with coins
------------------------------------------------------------
screens.GROUND = function()
	-- four picture cards in a row like PACKS and SHOP (24 Dec, Mark: "look for simillar problems"): on a phone the
	-- pictures were tiny and the last one was off the bottom. Green = BUILD with coins; Robux is the small button.
	title(content, "YOUR GROUND")
	-- how many turned up, which goes by how good your picked team is
	local folder = workspace:FindFirstChild("Grounds")
	local home = folder and folder:FindFirstChild("Ground_" .. localPlayer.UserId)
	local fans = home and string.format("%d / %d", home:GetAttribute("Attendance") or 0, home:GetAttribute("Capacity") or 0) or "-"
	local x0 = PHONE and 8 or 24
	local topY, topH, looksW = PHONE and 3 or 8, PHONE and 44 or 42, PHONE and 118 or 190
	-- LOOKS SHOP: paint, lights, signs, mascots... (screens.LOOKS, src/LooksShop.lua)
	local looksB = btn(content, "LOOKS SHOP", CW - x0 - looksW, topY, looksW, topH, THEME.panel2, PHONE and 13 or 17)
	looksB.Name = "OpenLooksShop"
	looksB.Activated:Connect(function() if not locked and screens.LOOKS then show("LOOKS") end end)
	local noteX = PHONE and 212 or 300
	local msg = text(content, "Fans: " .. fans .. (PHONE and "" or ".  Close this window and walk round to see your ground."), noteX, topY,
		CW - x0 - looksW - 10 - noteX, topH, PHONE and 14 or 17, THEME.text, Enum.Font.GothamBold)
	msg.TextWrapped = true
	local looksMod = ReplicatedStorage:FindFirstChild("LooksShop")
	local LS = looksMod and select(2, pcall(require, looksMod))
	if type(LS) ~= "table" then LS = nil end
	-- GPT's round 10 previews of each level (512x384, see-through background; uploaded 19 Dec 2026)
	local preview = {
		stands = { "rbxassetid://133386426578849", "rbxassetid://87908446446323", "rbxassetid://126775656650621", "rbxassetid://81523020644628" },
		lights = { "rbxassetid://100084480288388", "rbxassetid://136936510083625" },
		screen = { "rbxassetid://131936070103999" },
		shop = { "rbxassetid://85754823014380", "rbxassetid://71728044049980" },
	}
	local BACKS = { stands = Color3.fromRGB(24, 104, 150), lights = Color3.fromRGB(52, 62, 120), screen = Color3.fromRGB(104, 48, 170), shop = Color3.fromRGB(190, 96, 28) }
	local gap, pad, r = PHONE and 6 or 18, PHONE and 5 or 12, PHONE and 10 or 16
	local y0 = topY + topH + (PHONE and 7 or 14)
	local n = math.max(1, #upgrades)
	local colH = CH - y0 - (PHONE and 6 or 14)
	local colW = math.floor((CW - x0 * 2 - gap * (n - 1)) / n)
	local inner = colW - pad * 2
	local mainH, lowH = PHONE and 44 or 54, PHONE and 38 or 44
	local nameH, pipH, saysH = PHONE and 19 or 32, PHONE and 8 or 14, PHONE and 30 or 66
	local lowY = colH - pad - lowH
	local mainY = lowY - (PHONE and 4 or 8) - mainH
	local saysY = mainY - (PHONE and 3 or 8) - saysH
	local pipY = saysY - pipH - (PHONE and 3 or 8)
	local nameY = pipY - nameH - (PHONE and 1 or 4)
	local picH = nameY - (PHONE and 2 or 8)
	for i, u in ipairs(upgrades) do
		local panel = box(content, x0 + (i - 1) * (colW + gap), y0, colW, colH, THEME.panel, "Upgrade_" .. u.id)
		if not panel:FindFirstChild("CardEdge") then THEME.cardEdge(panel) end
		local colour = BACKS[u.id] or BACKS.stands
		local well = box(panel, 0, 0, colW, picH, colour, "UpgradePreview")
		corner(well, r)
		box(well, 0, picH - r, colW, r, colour, "Square") -- only the top corners are round
		-- a picture of the NEXT level (the top level once it's fully built)
		local pics = preview[u.id]
		local lv = u.cost and (u.level or 0) + 1 or (u.level or u.max)
		local pic = pics and pics[math.clamp(lv, 1, #pics)]
		if pic then
			local m = PHONE and 5 or 12
			picture(well, pic, m, m, colW - m * 2, picH - m * 2, "Picture").ZIndex = 2
		end
		local tw, th = PHONE and 48 or 76, PHONE and 18 or 28
		local tag = text(well, u.cost and "NEXT" or "BUILT", colW - tw - (PHONE and 5 or 10), PHONE and 5 or 10, tw, th, PHONE and 11 or 16, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		tag.Name = "PreviewTag"
		tag.BackgroundTransparency = 0
		tag.BackgroundColor3 = u.cost and THEME.accent or THEME.good
		tag.ZIndex = 3
		corner(tag, th / 2)
		local label, size = string.upper(u.name), PHONE and 15 or 21
		while size > 9 and TextService:GetTextSize(label, size, Enum.Font.GothamBlack, Vector2.new(9999, 100)).X > colW - 12 do size -= 1 end
		text(panel, label, 4, nameY, colW - 8, nameH, size, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).TextWrapped = false
		-- how many levels there are, and how many you've built
		local pipW, pipGap = PHONE and 24 or 34, PHONE and 5 or 8
		local pipX = math.floor((colW - u.max * pipW - (u.max - 1) * pipGap) / 2)
		for k = 1, u.max do
			local pip = box(panel, pipX + (k - 1) * (pipW + pipGap), pipY, pipW, pipH, k <= u.level and THEME.good or THEME.panel2, "Pip")
			corner(pip, math.floor(pipH / 2))
		end
		-- the stands, burger van and club shop earn (Mark, 24 Dec): what the next level will take, or what it takes now
		local earns
		if u.nextEarns and u.nextEarns > (u.earns or 0) then
			earns = string.format("Earns %d coins a home game", u.nextEarns)
		elseif (u.earns or 0) > 0 then
			earns = string.format("Earns %d coins a home game", u.earns)
		end
		local robux, buyable, offer = nil, false, nil -- the same level for Robux (Data.LOOKS.upgrades)
		if LS and u.cost then
			robux, buyable, offer = LS.upgradeCaption(u.id, u.level)
			if robux and LS.state and LS.state.tester then robux, buyable = "FREE (TESTER)", true end
		end
		local says = u.cost and u.next or u.perk or ""
		if u.cost and u.nextCapacity then says ..= ", room for " .. u.nextCapacity end
		if robux and earns then says ..= ". " .. earns end
		local st = text(panel, says, pad, saysY, inner, saysH, PHONE and 12 or 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		st.TextWrapped = true
		if robux then
			if buyable then
				local rb = btn(panel, "or " .. robux, pad, lowY, inner, lowH, THEME.panel2, PHONE and 12 or 15)
				rb.Name = "BuildRobux_" .. u.id
				if offer and robux == "CHECK" then bindPrice(rb, offer, false, "or ") end
				rb.Activated:Connect(function()
					if locked then return end
					local res = LS.ask("upgrade", u.id)
					msg.Text = res and res.message ~= "" and res.message or "Roblox's purchase box is open. Ask a grown-up first!"
					msg.TextColor3 = THEME.accent
				end)
			else
				text(panel, "or " .. robux, pad, lowY, inner, lowH, PHONE and 12 or 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Name = "RobuxPrice_" .. u.id
			end
		elseif earns then
			local e = text(panel, earns, pad, lowY, inner, lowH, PHONE and 12 or 16, THEME.good, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			e.Name = "Earns_" .. u.id
			e.TextWrapped = true
		elseif u.earns == 0 and (u.level or 0) > 0 then
			text(panel, "Levels bought with Robux don't earn coins.", pad, lowY, inner, lowH, PHONE and 11 or 14, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center).TextWrapped = true
		end
		if u.cost then
			local afford = coins >= u.cost
			local b = btn(panel, string.format("BUILD  %d coins", u.cost), pad, mainY, inner, mainH,
				afford and THEME.good or THEME.panel2, PHONE and 14 or 19, afford and THEME.header or THEME.dim)
			b.Font = Enum.Font.GothamBlack
			b.Name = "Build_" .. u.id
			b.MouseButton1Click:Connect(function()
				if locked then return end
				locked = true -- (a second tap while the server's building bought the next level too)
				local ok, state = pcall(function()
					return BuyUpgradeRemote:InvokeServer(u.id)
				end)
				locked = false
				if ok and state then
					applyState(state)
					show("GROUND")
				else
					msg.Text = "Not enough coins yet. Win some matches!"
					msg.TextColor3 = THEME.draw
				end
			end)
		else
			text(panel, "FULLY BUILT", pad, mainY, inner, mainH, PHONE and 16 or 20, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end
	end
end

------------------------------------------------------------
-- LOOKS SHOP (src/LooksShop.lua, src/LooksServer.lua): Robux buys looks only. Tabs STADIUM,
-- KITS, CARDS, PLAYER, GOALS, BUNDLES; TRY before buying; your card frame in the album;
-- mascots walking round the grounds. In its own function: no new top-level locals.
------------------------------------------------------------
;(function()
local module = ReplicatedStorage:WaitForChild("LooksShop", 10)
local ok, LS = pcall(function() return module and require(module) end)
if not ok or type(LS) ~= "table" then
	warn("[Looks] No LooksShop module: the looks shop is off. " .. tostring(LS))
	return
end
local function ui()
	return {
		content = content, PHONE = PHONE, CW = CW, CH = CH, THEME = THEME,
		box = box, text = text, btn = btn, corner = corner, title = title, show = show,
		locked = function() return locked end,
		kit = function()
			local k = Data.strip(Data.style(manager.style), "home")
			return { club = rgb(k.shirt), trim = rgb(k.trim) }
		end,
		price = bindPrice,
		passes = function() return manager.shop and manager.shop.passes or {} end,
		shopBuy = function(key)
			local r = action("buy", key) -- the old SHOP's passes and celebration
			return r and r.message or ""
		end,
		sampleCard = function() -- one of your own stickers, to show a frame on
			local pick
			for _, e in ipairs(ALL) do
				if collection[e.key] then pick = e break end
			end
			return makeCard(pick or ALL[1], false, UDim2.fromScale(1, 1))
		end,
	}
end
Data.LOOKS.matchEffects = LS.matchEffects
screens.LOOKS = function(tab, message)
	local context = ui()
	context.back = function()
		local args = screens.lastArgs or table.pack()
		show(screens.looksReturn or "GROUND",table.unpack(args,1,args.n))
	end
	LS.screen(context, tab, message)
end
-- your card frame round your own stickers in the sticker book and album (makeCard calls this)
Data.LOOKS.decorate = function(card, entry)
	if entry and not entry.me and (currentScreen == "BOOK" or currentScreen == "ALBUM") and collection[entry.key] then
		local frame = LS.myFrame()
		if frame ~= "" then LS.frameCard(card, frame) end
	end
end
-- the server tells us when something's bought, tried or put on: redraw if it's showing
local changed = remotes:WaitForChild("LooksChanged", 10)
if changed then
	changed.OnClientEvent:Connect(function(out)
		if type(out) ~= "table" then return end
		LS.state = out.looks or LS.state
		if locked or not gui.Enabled then return end
		if currentScreen == "LOOKS" then
			show("LOOKS", nil, out.message ~= "" and out.message or nil)
		elseif currentScreen == "GROUND" then
			show("GROUND")
		end
	end)
end
task.spawn(LS.startWorld)
-- what you own, early, so GROUND's Robux buttons know (testers: FREE)
task.spawn(function()
	if remotes:WaitForChild("LooksAction", 15) then LS.ask("state") end
end)
end)()

------------------------------------------------------------
-- STICKER BOOK
------------------------------------------------------------
screens.BOOK = function(page,featured)
	page=page or 1
	local entries={}
	for _,entry in ipairs(featured and Data.featured(math.floor(os.time()/604800)) or ALL) do
		if featured or collection[entry.key] then table.insert(entries,entry) end
	end
	local pages=math.max(1,math.ceil(#entries/12))
	page=math.clamp(page,1,pages)
	local heading=featured and "TEAM OF THE WEEK" or string.format("STICKERS  %d / %d",#entries,#ALL)
	-- where the buttons along the top go: { x, width } on a computer, then on a phone
	local at=PHONE and {week={8,128},album={140,80},sell={224,130},prev={358,40},page={400,66},next={468,40}}
		or {week={420,170},album={596,100},sell={702,150},prev={858,44},page={906,96},next={1008,44}}
	local barY,barH=PHONE and 4 or 8,PHONE and 34 or 36
	if PHONE then
		text(content,featured and "THIS WEEK" or string.format("%d / %d",#entries,#ALL),514,barY,CW-522,barH,15,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Right)
	else
		title(content,heading) -- the header bar has the book icon on it
	end
	local function jump(caption,x,w,dest,weekly)
		local b=btn(content,caption,x,barY,w,barH,THEME.panel2,PHONE and 14 or 15)
		b.Activated:Connect(function() show("BOOK",dest,weekly) end)
		return b
	end
	jump(featured and "MY STICKERS" or (PHONE and "THIS WEEK" or "TEAM OF THE WEEK"),at.week[1],at.week[2],1,not featured)
	local albumB=btn(content,"ALBUM",at.album[1],barY,at.album[2],barH,THEME.accent,15,THEME.header)
	albumB.Name="OpenAlbum"
	albumB.Activated:Connect(function() show("ALBUM") end)
	-- sell spare copies (you always keep one) for coins
	local sellNote
	local function sell(kind,key)
		if locked then return end
		locked=true
		local ok,response=pcall(function() return remotes.ClubAction:InvokeServer(kind,key) end)
		locked=false
		if ok and response then
			applyState(response.state)
			if currentScreen~="BOOK" then return end
			show("BOOK",page,featured)
			if response.message then sellNote=text(content,response.message,24,CH-24,CW-48,22,15,THEME.draw,Enum.Font.GothamBold) sellNote.Name="SellNote" sellNote.ZIndex=3 end
		end
	end
	if not featured then
		local sellAll=btn(content,PHONE and "SELL SPARES" or "SELL ALL SPARES",at.sell[1],barY,at.sell[2],barH,THEME.panel2,PHONE and 14 or 15)
		sellAll.Name="SellAll"
		screens.btnIcon(sellAll,"market","spares")
		sellAll.Activated:Connect(function() sell("sellall") end)
	end
	if pages>1 then
		jump("◀",at.prev[1],at.prev[2],(page-2)%pages+1)
		text(content,page.." / "..pages,at.page[1],barY,at.page[2],barH,17,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		jump("▶",at.next[1],at.next[2],page%pages+1)
	end
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromOffset(CW - 24, CH - (PHONE and 46 or 60))
	scroll.Position = UDim2.fromOffset(12, PHONE and 42 or 52)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 8
	scroll.Parent = content
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(144, 208)
	grid.CellPadding = UDim2.fromOffset(12, PHONE and 52 or 30)
	if PHONE then local bottom=Instance.new("UIPadding") bottom.PaddingBottom=UDim.new(0,52) bottom.Parent=scroll end
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll
	local order = 0
	local waiting = {}
	avatarQueue = waiting
	for i=(page-1)*12+1,math.min(page*12,#entries) do
		local entry=entries[i]
		local rec = collection[entry.key] or {count=0,shiny=0}
		if featured or rec.count>0 then
			order += 1
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = order
			holder.Parent = scroll
			local card = makeCard(entry, rec.shiny > 0)
			card.Parent = holder
			if featured then
				local dup = label(holder, rec.count==0 and "NOT OWNED" or "x" .. rec.count, UDim2.fromOffset(120, 24), UDim2.new(0.5, -60, 1, 2), Color3.new(1, 1, 1))
				outline(dup)
			elseif rec.count > 1 and not entry.youth and not entry.gold then
				local worth=(sellPrices[entry.stars] or 2)*((rec.count<=rec.shiny) and 2 or 1)
				local sb=btn(holder,string.format("x%d   SELL 1  +%d",rec.count,worth),2,210,140,PHONE and 44 or 24,THEME.panel2,13)
				sb.Name="Sell"
				local key=entry.key
				sb.Activated:Connect(function() sell("sell",key) end)
			end
		end
	end
	avatarQueue = nil
	buildAsSeen(scroll, waiting)
	if order == 0 then
		text(content, "No stickers yet. Open a pack to get your first five!", 24, 120, PHONE and CW - 48 or 600, 40, 18, THEME.text, Enum.Font.GothamBold)
		local go = btn(content, "OPEN A PACK", 24, 170, PHONE and 200 or 260, PHONE and 50 or 58, THEME.accent, PHONE and 18 or 22, THEME.header)
		go.Name = "BookOpenPack"
		go.Activated:Connect(function() if not locked then show("PACKS") end end)
		-- five empty places waiting for them, held like a hand of cards (the album's own missing-sticker pictures)
		local w=PHONE and 88 or 118
		local h=math.floor(w*1.444)
		local step=math.floor(w*.72)
		local x0=PHONE and math.max(220,CW-step*4-w-24) or 40
		local y0=PHONE and math.floor((CH-h)/2)+34 or 268
		for i,id in ipairs({"72683332958837","129503616753204","121129370487614","121129370487614","80584440104335"}) do
			local slot=box(content,x0+(i-1)*step,y0+math.abs(i-3)*(PHONE and 7 or 10),w,h,nil,"WaitingSlot")
			slot.BackgroundTransparency=1
			slot.Rotation=(i-3)*6
			slot.ZIndex=i+1
			for _,pic in ipairs({"127722079399616",id}) do
				local im=Instance.new("ImageLabel")
				im.BackgroundTransparency=1
				im.Image="rbxassetid://"..pic
				im.Size=UDim2.fromScale(1,1)
				im.Parent=slot
			end
		end
		if not PHONE then
			picture(content, BOOK_IMAGE, 660, 70, 330, 495, "BookArt")
		end
	end
end

------------------------------------------------------------
-- ALBUM: a page for every club. Fill a page to win its gold star.
------------------------------------------------------------
local function pageProgress(club)
	local keys=Data.CLUB_KEYS[club.name] or {}
	local have=0
	for _,k in ipairs(keys) do
		local rec=collection[k]
		if rec and rec.count>0 then have += 1 end
	end
	return have,#keys
end

screens.ALBUM=function(index)
	if not index then
		title(content,"ALBUM")
		text(content,"Fill a club's page to win its GOLD STAR player. You can't get him from packs!",PHONE and 240 or 344,8,PHONE and CW-354 or CW-344-210,36,15,THEME.dim,Enum.Font.GothamBold)
		screens.backButton(content,"AlbumBack",function() show("BOOK") end)
		local scroll=Instance.new("ScrollingFrame")
		scroll.Size=UDim2.fromOffset(CW-24,CH-60)
		scroll.Position=UDim2.fromOffset(12,52)
		scroll.BackgroundTransparency=1
		scroll.BorderSizePixel=0
		scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
		scroll.CanvasSize=UDim2.new()
		scroll.ScrollBarThickness=8
		scroll.Parent=content
		local room=Instance.new("UIPadding") -- the coloured edges aren't cut off
		room.PaddingLeft,room.PaddingTop,room.PaddingBottom=UDim.new(0,2),UDim.new(0,3),UDim.new(0,6)
		room.Parent=scroll
		local grid=Instance.new("UIGridLayout")
		-- as many as fill the width (it was four with a big gap on the right)
		local across=PHONE and 3 or 4
		local tileW=math.floor((CW-24-14-(across-1)*10)/across)
		grid.CellSize=UDim2.fromOffset(tileW,62)
		grid.CellPadding=UDim2.fromOffset(10,10)
		grid.SortOrder=Enum.SortOrder.LayoutOrder
		grid.Parent=scroll
		for n,club in ipairs(Data.CLUBS) do
			local have,total=pageProgress(club)
			local done=have>=total and total>0
			local tile=Instance.new("TextButton")
			tile.Name="Page"..n
			tile.Text=""
			tile.LayoutOrder=n
			local colour=THEME.clubColour(club) -- every page in its club's colour
			tile.BackgroundColor3=done and Color3.fromRGB(120,92,10) or THEME.panel:Lerp(colour,.45)
			tile.BorderSizePixel=0
			tile.Parent=scroll
			corner(tile,12)
			local edge=Instance.new("UIStroke")
			edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			edge.Color=done and THEME.accent or colour:Lerp(Color3.new(1,1,1),.35)
			edge.Thickness=2
			edge.Parent=tile
			corner(box(tile,0,0,58,62,done and THEME.accent or colour,"ClubColour"),12)
			local crestBox=box(tile,6,8,46,46,rgb(club.kit.shirt))
			corner(crestBox,10)
			Crests.mount(crestBox,club,CREST_IMAGES)
			local inner=tileW-60-12
			text(tile,club.name,66,2,inner-6,28,PHONE and 14 or 17,Color3.new(1,1,1),Enum.Font.GothamBlack)
			text(tile,done and "★ GOLD STAR WON" or string.format("%d / %d",have,total),66,27,inner-6,20,14,(done or have>0) and THEME.accent or THEME.text,Enum.Font.GothamBold)
			local barBack=box(tile,66,49,inner-6,7,THEME.rowB)
			corner(barBack,3)
			if have>0 then corner(box(barBack,0,0,math.max(7,math.floor((inner-6)*have/math.max(1,total))),7,done and THEME.accent or THEME.good),3) end
			tile.Activated:Connect(function() show("ALBUM",n) end)
		end
		return
	end
	local club=Data.CLUBS[index]
	local have,total=pageProgress(club)
	local gold=Data.gold[club.name]
	local won=gold and collection[gold.key] and collection[gold.key].count>0
	if PHONE then text(content,club.name,8,4,CW-344,42,16,THEME.text,Enum.Font.GothamBlack) else title(content,string.upper(club.name)) end
	btn(content,"◀",PHONE and CW-326 or 560,PHONE and 3 or 8,50,PHONE and 44 or 36,THEME.panel2,15).Activated:Connect(function() show("ALBUM",(index-2)%#Data.CLUBS+1) end)
	text(content,string.format("%d / %d",have,total),PHONE and CW-274 or 612,PHONE and 3 or 8,110,PHONE and 44 or 36,18,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	btn(content,"▶",PHONE and CW-162 or 724,PHONE and 3 or 8,50,PHONE and 44 or 36,THEME.panel2,15).Activated:Connect(function() show("ALBUM",index%#Data.CLUBS+1) end)
	screens.backButton(content,"AlbumPageBack",function() show("ALBUM") end)
	-- the gold star prize on the left
	local prizeParent=PHONE and screens.pane(content,"PrizeScroll",12,52,208,CH-60,0,536) or content
	local prize=box(prizeParent,PHONE and 0 or 12,PHONE and 0 or 62,200,PHONE and 536 or CH-74,won and Color3.fromRGB(120,92,10) or THEME.panel,"GoldPrize")
	corner(prize,8)
	text(prize,won and "GOLD STAR WON!" or "GOLD STAR PRIZE",0,6,200,28,17,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
	if gold then
		if won then
			local holder=box(prize,28,40,144,208)
			holder.BackgroundTransparency=1
			local card=makeCard(gold,true)
			card.Parent=holder
		else
			local lockBox=box(prize,28,40,144,208,THEME.rowB)
			corner(lockBox,8)
			text(lockBox,"?",0,40,144,90,80,THEME.dim,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		end
		text(prize,string.format("%s\n%s  %d",gold.player.name,Data.roleOf(gold.player),gold.player.ovr),8,256,184,50,15,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		text(prize,won and "He's in your squad. Pick him on TACTICS!" or string.format("Collect all %d stickers on this page to win him. %d to go!",total,total-have),10,310,180,120,14,THEME.dim,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	end
	if total>0 and have>=total then -- CLUB COMPLETE stamp (PR #48, collection/complete)
		local stamp=Instance.new("ImageLabel")
		stamp.Name="ClubComplete"
		stamp.BackgroundTransparency=1
		stamp.Image="rbxassetid://121846812674699"
		stamp.ScaleType=Enum.ScaleType.Fit
		stamp.Size=UDim2.fromOffset(184,69)
		stamp.Position=UDim2.new(0,8,1,-80)
		stamp.Rotation=-4
		stamp.ZIndex=prize.ZIndex+3
		stamp.Parent=prize
	end
	-- the page: stickers you have, and empty spaces for the ones you don't
	local scroll=Instance.new("ScrollingFrame")
	scroll.Size=UDim2.fromOffset(CW-236,CH-60)
	scroll.Position=UDim2.fromOffset(224,52)
	scroll.BackgroundTransparency=1
	scroll.BorderSizePixel=0
	scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
	scroll.CanvasSize=UDim2.new()
	scroll.ScrollBarThickness=8
	scroll.Parent=content
	local grid=Instance.new("UIGridLayout")
	grid.CellSize=UDim2.fromOffset(144,208)
	-- spread across the whole page
	local room=CW-236-16
	local across=math.max(2,math.floor((room+12)/156))
	grid.CellPadding=UDim2.fromOffset(math.floor((room-across*144)/(across-1)),PHONE and 16 or 24)
	grid.SortOrder=Enum.SortOrder.LayoutOrder
	grid.Parent=scroll
	for n,k in ipairs(Data.CLUB_KEYS[club.name] or {}) do
		local entry=Data.BY_KEY[k]
		local rec=collection[k]
		local holder=Instance.new("Frame")
		holder.BackgroundTransparency=1
		holder.LayoutOrder=n
		holder.Parent=scroll
		if rec and rec.count>0 then
			local card=makeCard(entry,rec.shiny>0)
			card.Parent=holder
		else
			-- GPT's missing-slot art (art/sticker-book-missing-slots): a base and a silhouette for his position group,
			-- then the live slot number, name, position and stars in GPT's boxes (144x208 reference)
			local empty=box(holder,0,0,144,208,nil,"EmptySlot")
			empty.BackgroundTransparency=1
			local role=Data.roleOf(entry.player)
			local group=role=="GK" and "72683332958837" or (role=="LB" or role=="CB" or role=="RB") and "129503616753204"
				or (role=="LM" or role=="CM" or role=="RM") and "121129370487614" or "80584440104335"
			for i,id in ipairs({"127722079399616",group}) do
				local im=Instance.new("ImageLabel")
				im.Name=i==1 and "SlotBase" or "Silhouette"
				im.BackgroundTransparency=1
				im.Image="rbxassetid://"..id
				im.Size=UDim2.fromScale(1,1)
				im.Parent=empty
			end
			local num=text(empty,tostring(n),12,17,26,14,13,THEME.text,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
			num.ZIndex=empty.ZIndex+2
			local nm=text(empty,entry.player.name,11,135,122,42,15,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
			nm.ZIndex=empty.ZIndex+2
			nm.TextWrapped=true
			for word in entry.player.name:gmatch("%S+") do -- a long name gets smaller, not cut off
				while nm.TextSize>9 and TextService:GetTextSize(word,nm.TextSize,nm.Font,Vector2.new(9999,99)).X>118 do nm.TextSize-=1 end
			end
			nm.TextTruncate=Enum.TextTruncate.AtEnd
			local rs=text(empty,role.."  "..string.rep("★",entry.stars),14,183,116,15,12,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
			rs.ZIndex=empty.ZIndex+2
		end
	end
end

------------------------------------------------------------
-- THE MENU
------------------------------------------------------------
action=function(name,value)
	if locked then return end
	locked=true
	local ok,response=pcall(function() return remotes.ClubAction:InvokeServer(name,value) end)
	locked=false
	if ok and response then
		applyState(response.state)
		return response
	end
	return {message="Please retry in a moment.",board={}}
end
local function heading(x,y,w,s)
	-- black outline so a heading stays readable over the room picture (tidy-screens)
	local t=text(content,s,x,y,w,28,18,THEME.accent,Enum.Font.GothamBlack)
	outline(t,Color3.fromRGB(10,16,40))
	return t
end
-- a league row's place: green = going up, red = going down (the rules in Season.lua), gold = top of Division 1
screens.placeChip=function(panel,i,h,size)
	local division=manager.season and manager.season.division or 3
	local up,down=division>1 and i<=2,division<3 and i==6
	local gold=division==1 and i==1
	local chip=box(panel,3,3,h-4,h-6,gold and THEME.accent or up and THEME.good or down and THEME.bad or THEME.tab,"PlaceChip")
	corner(chip,7)
	local plate=screens.under(chip,"league-rank"..(up and "-up" or down and "-down" or ""),0,0,h-4,h-6)
	if plate then chip.BackgroundTransparency=1 end
	-- (the picture's arrow is over the number going up, under it going down)
	text(chip,tostring(i),0,plate and math.floor((h-6)*(up and .06 or down and -.06 or 0)) or 0,h-4,h-6,size,plate and gold and THEME.accent or (gold or up) and THEME.header or Color3.new(1,1,1),Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
end
screens.placeWords=function()
	local division=manager.season and manager.season.division or 3
	return division==1 and "Last goes down" or division==3 and "Top 2 go up" or "Top 2 up, last down"
end
local function option(caption,x,y,w,click)
	local b=btn(content,caption,x,y,w,40,THEME.panel2,16)
	b.Activated:Connect(function() if not locked then click() end end)
	return b
end
local function playRound(mode)
	locked=true
	local ok,r=pcall(function() return PlayMatchRemote:InvokeServer("",mode) end)
	locked=false
	if ok and r and r.events then show("MATCH",r)
	else show("SEASON",ok and r and r.tooSoon and ("Ready in "..r.tooSoon.." seconds.") or ok and r and r.noFixture and "Season finished: START NEXT SEASON." or "Fixture unavailable.") end
end
-- SEASON FIXTURES (branch season-fixtures). Kept on the screens table (no new top-level locals).
-- screens.fixtureList: the season's fixtures from the server (manager.fixtures), next one highlighted.
screens.fixtureList=function(parent,x,y,w,h,rowH,size)
	local list=scroller(parent,x,y,w,h)
	list.Name="Fixtures"
	list:FindFirstChildOfClass("UIListLayout").Padding=UDim.new(0,3)
	local nextAt
	for i,f in ipairs(manager.fixtures or {}) do
		local row=box(list,0,0,w-12,rowH,f.next and THEME.accent or (i%2==1 and THEME.rowA or THEME.rowB),f.next and "NextFixture" or "FixtureRow")
		row.LayoutOrder=i
		corner(row,8)
		screens.leagueRow(row,f.next and "row-next" or i%2==1 and "row" or "row-alt",w-12,rowH)
		if f.next then nextAt=i end
		local c=f.next and THEME.header or (f.done or f.out) and THEME.dim or THEME.text
		local tag=f.kind=="cup" and ("CUP "..(({"QF","SEMI","FINAL"})[f.round] or "")) or "GAME "..f.round
		local tagW=PHONE and 74 or 108
		text(row,tag,8,0,tagW,rowH,size-2,c,Enum.Font.GothamBold)
		local bs=rowH-(PHONE and 6 or 8)
		local club
		for _,k in ipairs(Data.CLUBS) do if k.name==f.name then club=k break end end
		clubBadge(row,club or {name=tostring(f.name),kit={shirt={90,110,140}}},tagW+8,math.floor((rowH-bs)/2),bs)
		local nameX=tagW+bs+16
		local name=text(row,tostring(f.name)..((f.kind=="cup" or f.gf and not f.next) and "" or f.home and "  (home)" or "  (away)"),nameX,0,w-12-nameX-96,rowH,size,c,Enum.Font.GothamBold)
		name.TextWrapped=false
		name.TextTruncate=Enum.TextTruncate.AtEnd
		local res=""
		local pens=f.pf and f.pa and f.pf~=f.pa -- a cup tie that went to penalties
		local how=pens and (f.pf>f.pa and "W" or "L") or f.gf and f.ga and (f.gf>f.ga and "W" or f.gf==f.ga and "D" or "L")
		if how then res=f.gf.."-"..f.ga..(pens and " p" or "") end
		if f.next then res=f.gf and "REPLAY" or "NEXT" elseif f.out then res="OUT" end
		if how and not f.next and not f.out then -- won, drawn or lost, in the same colours as the home screen's last five
			local chip=box(row,w-12-rowH-2,3,rowH-3,rowH-6,how=="W" and THEME.good or how=="D" and THEME.draw or THEME.bad,"ResultChip")
			corner(chip,6)
			if screens.under(chip,how=="W" and "league-win" or how=="D" and "league-draw" or "league-loss",0,0,rowH-3,rowH-6) then chip.BackgroundTransparency=1 end
			text(chip,how,0,0,rowH-3,rowH-6,size-1,how=="L" and Color3.new(1,1,1) or THEME.header,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
			text(row,res,w-12-92,0,86-rowH-2,rowH,size,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Right)
		else
			text(row,res,w-12-92,0,76,rowH,size,c,Enum.Font.GothamBold,Enum.TextXAlignment.Right)
		end
	end
	if nextAt then
		task.defer(function() if list.Parent then list.CanvasPosition=Vector2.new(0,math.max(0,(nextAt-2)*(rowH+3))) end end)
	end
	return list
end
-- screens.playNextFixture: the big PLAY NEXT FIXTURE button (Club home and SEASON). The server picks
-- the opponent ("next"); after the last fixture it says START NEXT SEASON.
-- kick off your next league match (or start the next season). tooSoon(secs) = the lads need a breather first
screens.startNextFixture=function(tooSoon)
	if locked then return end
	local nextF
	for _,f in ipairs(manager.fixtures or {}) do if f.next then nextF=f break end end
	if manager.fixtures~=nil and not nextF then
		if manager.season and manager.season.cup and manager.season.cup>3 then action("next") end
		show("SEASON")
		return
	end
	locked=true
	local ok,r=pcall(function() return PlayMatchRemote:InvokeServer("","next") end)
	locked=false
	if ok and r and r.events then show("MATCH",r)
	elseif ok and r and r.tooSoon then tooSoon(r.tooSoon)
	else show("SEASON",ok and r and r.noFixture and "Season finished: START NEXT SEASON." or "Fixture unavailable.") end
end
screens.playNextFixture=function(parent,x,y,w,h,size)
	local nextF
	for _,f in ipairs(manager.fixtures or {}) do if f.next then nextF=f break end end
	local function esc(t) return (tostring(t):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")) end
	local small=math.max(11,size-4)
	local over=manager.fixtures~=nil and not nextF -- every fixture played (nil = an older server: just ask it)
	local caption=not nextF and not over and "PLAY NEXT FIXTURE" or nextF and string.format('PLAY NEXT FIXTURE\n<font size="%d">%s %s (%s)  ·  %s</font>',small,nextF.home and "v" or "at",esc(nextF.name),
		nextF.home and "HOME" or "AWAY",esc(nextF.label or "")) or string.format('SEASON FINISHED\n<font size="%d">START NEXT SEASON</font>',small)
	-- GPT's NEXT FIXTURE art (PR 51, art/next-fixture-team-colours): a neutral frame with the gold PLAY plate, two grey
	-- layers tinted in each side's kit colour, both badges (yours: your current design; theirs: the club crest),
	-- names, the round and PLAY. Four layouts in GPT's reference sizes (layout.json), scaled to the button.
	-- No fixture yet / season over: the plain yellow button as before. One click target (the button itself).
	local art
	-- Mark's play test 21 Dec: SEASON FINISHED was a plain yellow button. Now it uses the same NEXT FIXTURE frame,
	-- both halves in YOUR colours, your badge on the left, the FCG League logo on the right, "SEASON n FINISHED"
	-- and the gold plate says START SEASON n+1.
	if nextF or over then
		local NF={
			club_desktop={ref={484,170},img="86275049603553",home="134023603739658",away="91624261213277",hb={62,25,102,102},ab={320,25,102,102},act={172,104,140,32}},
			club_phone={ref={335,96},img="120933632515235",home="105542641991336",away="134927511303977",hb={19,24,41,41},ab={275,24,41,41},act={97,40,141,28}},
			season_desktop={ref={530,50},img="106192417372117",home="91369956149781",away="138163171697196",hb={7,7,36,36},ab={48,7,36,36},act={372,6,151,38}},
			season_phone={ref={353,40},img="103628360486312",home="91213413848145",away="89525978985868",hb={5,6,28,28},ab={37,6,28,28},act={237,4,112,32}},
		}
		local kind=h>=140 and "club_desktop" or h>=80 and "club_phone" or h>=46 and "season_desktop" or "season_phone"
		art={kind=kind,L=NF[kind]}
	end
	local b=btn(parent,art and "" or caption,x,y,w,h,THEME.accent,size,THEME.header)
	b.Name="PlayNextFixture"
	b.RichText=true
	b.TextWrapped=true
	local actionLabel
	if art then
		local L=art.L
		local k=math.min(w/L.ref[1],h/L.ref[2]) -- keep the art's own shape (no stretching), centred in the button
		local sx,sy,sq=k,k,k
		b:SetAttribute("NoSkin",true) -- (nor when the mouse goes over it)
		b.BackgroundTransparency=1
		for _,c in ipairs(b:GetChildren()) do if c:IsA("GuiObject") then c.Visible=false end end -- no button skin under the art
		local holder=Instance.new("Frame")
		holder.Name="NFArt"
		holder.BackgroundTransparency=1
		holder.Size=UDim2.fromOffset(math.floor(L.ref[1]*k),math.floor(L.ref[2]*k))
		holder.Position=UDim2.fromOffset(math.floor((w-L.ref[1]*k)/2),math.floor((h-L.ref[2]*k)/2))
		holder.Parent=b
		if h>=80 then THEME.cardEdge(holder,math.floor(8*k)) end
		local function img(name,id,colour)
			local i=Instance.new("ImageLabel")
			i.Name=name
			i.BackgroundTransparency=1
			i.Image="rbxassetid://"..id
			i.ScaleType=Enum.ScaleType.Stretch
			i.Size=UDim2.fromScale(1,1)
			if colour then i.ImageColor3=colour end
			i.Parent=holder
			return i
		end
		local function lift(c) -- a kit so dark its trim would vanish: lift it a little towards white
			local v=(c.R*0.3+c.G*0.59+c.B*0.11)
			return v<0.16 and c:Lerp(Color3.new(1,1,1),0.28) or c
		end
		local opp
		for _,k in ipairs(Data.CLUBS) do if nextF and k.name==nextF.name then opp=k break end end
		local mineCol=Color3.fromRGB(0,150,140)
		if manager.style then
			local ok,st=pcall(Data.strip,manager.style,"home")
			if ok and st and st.shirt then mineCol=rgb(st.shirt) end
		end
		local oppCol=opp and opp.kit and opp.kit.shirt and rgb(opp.kit.shirt) or Color3.fromRGB(90,110,140)
		local homeIsMe=not nextF or nextF.home~=false
		if over then oppCol=mineCol end
		local homeCol,awayCol=homeIsMe and mineCol or oppCol,homeIsMe and oppCol or mineCol
		img("NFFrame",L.img)
		img("NFHomeTint",L.home,lift(homeCol))
		img("NFAwayTint",L.away,lift(awayCol))
		local function badgeAt(box,mine)
			local s2=math.floor(box[3]*sq)
			local bx=math.floor(box[1]*sx+(box[3]*sx-s2)/2)
			local by=math.floor(box[2]*sy+(box[4]*sy-s2)/2)
			local ok=pcall(function()
				if over and not mine then
					local logo=Instance.new("ImageLabel")
					logo.Name="NFLogo"
					logo.BackgroundTransparency=1
					logo.Image=LOGO_IMAGE
					logo.ScaleType=Enum.ScaleType.Fit
					logo.Position=UDim2.fromOffset(bx,by)
					logo.Size=UDim2.fromOffset(s2,s2)
					logo.Parent=holder
				elseif mine and manager.style then
					Badge.mount(holder,Data.style(manager.style),bx,by,s2)
				else
					clubBadge(holder,opp or {name=tostring(nextF and nextF.name or "?"),kit={shirt={90,110,140}}},bx,by,s2)
				end
			end)
			return ok
		end
		badgeAt(L.hb,homeIsMe)
		badgeAt(L.ab,not homeIsMe)
		local myName=manager.clubName or "You"
		local oppName=nextF and tostring(nextF.name) or "FCG LEAGUE"
		local homeName,awayName=homeIsMe and myName or oppName,homeIsMe and oppName or myName
		local function words(str,rx,ry,rw,rh,colour,font,max,align)
			local t=text(holder,str,math.floor(rx*sx),math.floor(ry*sy),math.floor(rw*sx),math.floor(rh*sy),max,colour,font or Enum.Font.GothamBlack,align or Enum.TextXAlignment.Center)
			t.TextWrapped=false
			local bw2,bh2=math.floor(rw*sx),math.floor(rh*sy)
			local fs=math.max(6,math.min(max,bh2))
			while fs>6 and TextService:GetTextSize(str,fs,t.Font,Vector2.new(9999,9999)).X>bw2 do fs-=1 end
			t.TextScaled=false
			t.TextSize=fs
			t:SetAttribute("NFSize",fs) -- fitted to its box once (the board's own text fitter leaves it alone)
			t.ZIndex=b.ZIndex+3
			return t
		end
		local A=L.act
		local round=tostring(nextF and nextF.label or "")
		local sn=tonumber(manager.season and manager.season.number) or 1
		if over then
			local done,go=string.format("SEASON %d FINISHED",sn),string.format("START SEASON %d  ›",sn+1)
			if art.kind=="club_desktop" then
				words("WELL PLAYED!",A[1],6,A[3],18,Color3.fromRGB(120,230,220),Enum.Font.GothamBold,18)
				words(done,A[1]+4,28,A[3]-8,30,Color3.new(1,1,1),nil,26)
				words("★",A[1],62,A[3],26,THEME.accent,nil,24)
				words(myName,30,128,166,22,Color3.new(1,1,1),nil,20)
				words("FCG LEAGUE",288,128,166,22,Color3.new(1,1,1),nil,20)
				actionLabel=words(go,A[1]+14,A[2]+6,A[3]-28,A[4]-12,THEME.header,nil,24)
			elseif art.kind=="club_phone" then
				words(done,A[1],6,A[3],13,Color3.fromRGB(120,230,220),Enum.Font.GothamBold,12)
				words("★",A[1],20,A[3],16,THEME.accent,nil,14)
				words(myName,2,67,76,14,Color3.new(1,1,1),nil,12)
				words("FCG LEAGUE",257,67,76,14,Color3.new(1,1,1),nil,12)
				actionLabel=words(go,A[1]+6,A[2]+3,A[3]-12,A[4]-8,THEME.header,nil,16)
			else
				local x0=L.ab[1]+L.ab[3]+8
				local ref=L.ref[2]
				words(done,x0,ref*0.12,A[1]-x0-8,ref*0.44,Color3.new(1,1,1),nil,art.kind=="season_desktop" and 17 or 13)
				words("Well played! A new season awaits",x0,ref*0.56,A[1]-x0-8,ref*0.3,THEME.dim,Enum.Font.GothamBold,art.kind=="season_desktop" and 12 or 10)
				actionLabel=words(go,A[1]+6,A[2]+4,A[3]-12,A[4]-10,THEME.header,nil,art.kind=="season_desktop" and 17 or 13)
			end
		elseif art.kind=="club_desktop" then
			words(round,A[1],1,A[3],14,Color3.fromRGB(120,230,220),Enum.Font.GothamBold,14)
			words("NEXT FIXTURE",A[1]+8,28,A[3]-16,30,Color3.new(1,1,1),nil,30)
			words("VS",A[1],62,A[3],26,THEME.accent,nil,24)
			words(homeName,30,137,166,17,Color3.new(1,1,1),nil,20)
			words("HOME",30,154,166,12,THEME.dim,Enum.Font.GothamBold,11)
			words(awayName,288,137,166,17,Color3.new(1,1,1),nil,20)
			words("AWAY",288,154,166,12,THEME.dim,Enum.Font.GothamBold,11)
			actionLabel=words("PLAY MATCH  ›",A[1]+14,A[2]+6,A[3]-28,A[4]-12,THEME.header,nil,24)
		elseif art.kind=="club_phone" then
			words(round,A[1],6,A[3],13,Color3.fromRGB(120,230,220),Enum.Font.GothamBold,12)
			words("VS",A[1],20,A[3],16,THEME.accent,nil,14)
			words(homeName,2,67,76,14,Color3.new(1,1,1),nil,12)
			words("HOME",2,81,76,10,THEME.dim,Enum.Font.GothamBold,9)
			words(awayName,257,67,76,14,Color3.new(1,1,1),nil,12)
			words("AWAY",257,81,76,10,THEME.dim,Enum.Font.GothamBold,9)
			actionLabel=words("PLAY NEXT FIXTURE  ›",A[1]+6,A[2]+3,A[3]-12,A[4]-8,THEME.header,nil,16)
		else
			local x0=L.ab[1]+L.ab[3]+8
			local tw=A[1]-x0-8
			local ref=L.ref[2]
			words(homeName.."  v  "..awayName,x0,ref*0.12,tw,ref*0.44,Color3.new(1,1,1),nil,art.kind=="season_desktop" and 17 or 13)
			words((homeIsMe and "HOME" or "AWAY").."  ·  "..round,x0,ref*0.56,tw,ref*0.3,THEME.dim,Enum.Font.GothamBold,art.kind=="season_desktop" and 12 or 10)
			actionLabel=words("PLAY NEXT FIXTURE  ›",A[1]+6,A[2]+4,A[3]-12,A[4]-10,THEME.header,nil,art.kind=="season_desktop" and 17 or 13)
		end
		for _,d in ipairs(b:GetDescendants()) do
			if d:IsA("GuiObject") and d.Visible then
				d.Active=false
				if d.ZIndex<=b.ZIndex then d.ZIndex=b.ZIndex+1 end
			end
		end
	end
	b.Activated:Connect(function()
		screens.startNextFixture(function(secs)
			if actionLabel then actionLabel.Text=string.format("BREATHER: %ds",secs)
			else b.Text=string.format('YOUR LADS NEED A BREATHER\n<font size="%d">Next match in %d seconds</font>',small,secs) end
		end)
	end)
	return b
end
-- screens.CHANT_ART: league art big-screen pictures for club chants, by club name (keep captions live).
-- TODO: no hook yet: show it on the big screen while that club's chant plays (with the other chant
-- pictures: Woolves, Glentoe-Ran, Manchester Kitty, wired on another branch).
screens.CHANT_ART=Data.CHANT_ART or {} -- one table for all 21 chant pictures (FootballData)
-- screens.seasonEndArt: league art once the league season is over (s.nextDivision set):
-- first place = the champions cup (even in Division 1), going up = promotion shirt, going
-- down = relegation shirt, anything else = nothing. Draws it at x,y (size square); nil if none.
screens.seasonEndArt=function(parent,s,x,y,size)
	if not s or not s.nextDivision then return nil end
	local place
	for i,row in ipairs(manager.ranking or {}) do if row.name==manager.clubName then place=i break end end
	local id=place==1 and "rbxassetid://103268027766702"
		or s.nextDivision<s.division and "rbxassetid://133617293831167"
		or s.nextDivision>s.division and "rbxassetid://103323924465596" or Data.art("season-complete")
	if id=="" then return nil end
	local pic=Instance.new("ImageLabel")
	pic.Name="SeasonEndPicture"
	pic.BackgroundTransparency=1
	pic.Image=id
	pic.ScaleType=Enum.ScaleType.Fit
	pic.Position=UDim2.fromOffset(x,y)
	pic.Size=UDim2.fromOffset(size,size)
	pic.Parent=parent
	return pic
end
-- GPT's trophy cabinet behind the museum's list: its glass shelves, dimmed so the words read
screens.cabinet=function(x,y,w,h)
	if Data.art("cabinet")=="" then return end
	local case=box(content,x-4,y,w+4,h,Color3.new(0,0,0),"TrophyCabinet")
	case.ClipsDescendants=true
	corner(case,6)
	local pic=Instance.new("ImageLabel")
	pic.Name="CabinetPicture"
	pic.BackgroundTransparency=1
	pic.Image=Data.art("cabinet")
	pic.ImageColor3=Color3.fromRGB(120,120,130)
	pic.ImageRectOffset,pic.ImageRectSize=Vector2.new(70,120),Vector2.new(483,390) -- the shelves
	pic.ScaleType=Enum.ScaleType.Crop
	pic.Size=UDim2.fromScale(1,1)
	pic.Parent=case
end
-- the league table: place, badge, name, played, goal difference, points
screens.leagueTable=function(parent,x,y,w,rowH)
	local size=math.min(PHONE and 16 or 21,math.floor(rowH*.58))
	local colW=PHONE and 40 or 58
	local heads={"P","GD","PTS"}
	local first=w-#heads*colW-6
	for j,name in ipairs(heads) do
		text(parent,name,x+first+(j-1)*colW,y,colW,20,PHONE and 12 or 16,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	end
	text(parent,screens.placeWords(),x+8,y,first-12,20,PHONE and 12 or 16,THEME.text,Enum.Font.GothamBold)
	for i,row in ipairs(manager.ranking or {}) do
		local you=row.name==manager.clubName
		local panel=box(parent,x,y+22+(i-1)*rowH,w,rowH-3,you and THEME.header or i%2==1 and THEME.rowA or THEME.rowB,"LeagueRow")
		corner(panel,PHONE and 7 or 10)
		local c=you and THEME.accent or THEME.text
		if not screens.leagueRow(panel,you and "row-club" or i%2==1 and "row" or "row-alt",w,rowH-3) and you then -- (the picture has its own gold edge)
			local e=Instance.new("UIStroke")
			e.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			e.Color,e.Thickness=THEME.accent,2
			e.Parent=panel
		end
		local h=rowH-3
		screens.placeChip(panel,i,h,size-1)
		local bs=h-(PHONE and 4 or 8)
		if you and manager.style then
			Badge.mount(panel,Data.style(manager.style),h+4,math.floor((h-bs)/2),bs)
		else
			local club
			for _,k in ipairs(Data.CLUBS) do if k.name==row.name then club=k break end end
			clubBadge(panel,club or {name=row.name,kit={shirt={90,110,140}}},h+4,math.floor((h-bs)/2),bs)
		end
		local nameX=h+bs+12
		local name=text(panel,row.name,nameX,0,first-nameX-4,h,size,c,Enum.Font.GothamBold)
		name.TextWrapped=false
		name.TextTruncate=Enum.TextTruncate.AtEnd
		name.TextScaled=true -- a long name shrinks to fit
		local cap=Instance.new("UITextSizeConstraint")
		cap.MaxTextSize,cap.MinTextSize=size,PHONE and 11 or 14
		cap.Parent=name
		for j,n in ipairs({row.played,row.diff,row.points}) do
			local gd=j==2
			text(panel,gd and n>0 and "+"..n or tostring(n),first+(j-1)*colW,0,colW,h,size,c,j==#heads and Enum.Font.GothamBlack or Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		end
	end
end
-- LEAGUE (Mark, 26 Dec: "make it like the rest of the artwork ... the fanned out cards"): dealt like the home screen. Your next
-- match in the middle; TABLE, FIXTURES, TROPHIES and SCOUT round it. Missions are on the home screen; training the academy lads is
-- in SCOUT > YOUNG PROSPECTS.
screens.SEASON=function(message)
	local s=manager.season
	if not s then title(content,"Loading season") return end
	title(content,"DIVISION "..s.division)
	-- only real news ("League table updated." after every match isn't)
	local news=message or (s.news~="League table updated." and s.news) or ""
	if news~="" then
		local n=text(content,news,PHONE and 210 or 320,PHONE and 4 or 12,CW-(PHONE and 218 or 340),PHONE and 32 or 40,PHONE and 13 or 17,THEME.accent,Enum.Font.GothamBold)
		n.Name="LeagueNews"
	end
	-- the same hand as the home screen
	local hand=screens.hand(PHONE and 46 or 74,"SEASON")
	local place
	for i,row in ipairs(manager.ranking or {}) do if row.name==manager.clubName then place=i break end end
	local function picture(b,id,w,h)
		local pic=Instance.new("ImageLabel")
		pic.Name="CardPicture"
		pic.BackgroundTransparency=1
		pic.Image=id
		pic.ScaleType=Enum.ScaleType.Fit
		pic.Position,pic.Size=UDim2.fromOffset(6,6),UDim2.fromOffset(w-12,h-10)
		pic.Parent=b
	end
	local function named(n)
		for _,k in ipairs(Data.CLUBS) do if k.name==n then return k end end
	end
	hand.side("TableCard",1,Color3.fromRGB(40,150,90),"TABLE","Who's top?",nil,function() show("LEAGUETABLE") end,function(b,w,h)
		local bs=math.floor(math.min(w*.72,h*.56))
		if manager.style then Badge.mount(b,Data.style(manager.style),math.floor((w-bs)/2),math.floor(h*.06),bs) end
		if place then
			local t=text(b,place..(({"ST","ND","RD"})[place] or "TH"),4,math.floor(h*.64),w-8,math.floor(h*.32),PHONE and 34 or 58,Color3.new(1,1,1),Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
			t.Name="YourPlace"
			t.TextWrapped=false
		end
	end)
	local left={}
	for _,f in ipairs(manager.fixtures or {}) do if not f.done and not f.out then table.insert(left,f) end end
	hand.side("FixturesCard",2,Color3.fromRGB(24,130,170),"FIXTURES",#left==0 and "All played" or #left==1 and "1 to play" or #left.." to play",nil,function() show("FIXTURELIST") end,function(b,w,h)
		-- the next three clubs you play, one in front of the other
		local bs=math.floor(math.min(w*.56,h*.46))
		for i=math.min(3,#left),1,-1 do
			local club=named(left[i].name)
			if club then clubBadge(b,club,math.floor(({.04,.4,.12})[i]*w),math.floor(({.03,.28,.52})[i]*h),bs) end
		end
	end)
	hand.side("TrophiesCard",4,Color3.fromRGB(215,110,30),"TROPHIES",#s.trophies==0 and "Win your first!" or #s.trophies.." won",nil,function() screens.trophiesFrom=true show("TROPHIES") end,function(b,w,h)
		picture(b,Data.art("hub-cups")~="" and Data.art("hub-cups") or HEADER_ART._comp and HEADER_ART._comp.cup or "",w,h)
	end)
	hand.side("ScoutCard",5,Color3.fromRGB(120,60,190),"SCOUT","How to beat them",nil,function() screens.scoutTab="OPPONENT" show("SCOUT") end,function(b,w,h)
		if Data.art("scout")~="" then picture(b,Data.art("scout"),w,h) return end
		local club=left[1] and named(left[1].name)
		local bs=math.floor(math.min(w*.8,h*.8))
		if club then clubBadge(b,club,math.floor((w-bs)/2),math.floor((h-bs)/2),bs) end
	end)
	hand.match()
	hand.deal()
end
-- every match of the season, and the table with all its numbers: a screen each
screens.FIXTURELIST=function()
	title(content,"FIXTURES")
	screens.backButton(content,"LeagueBack",function() show("SEASON") end)
	local top,inner=PHONE and 44 or 72,PHONE and 8 or 16
	local h,w=CH-top-(PHONE and 6 or 18),math.min(CW-(PHONE and 16 or 40),PHONE and 620 or 900)
	local x=math.floor((CW-w)/2)
	screens.leagueBack("FixtureSheet",x,top,w,h)
	screens.fixtureList(content,x+inner,top+inner,w-inner*2+8,h-inner*2,PHONE and 38 or 56,PHONE and 16 or 22)
end
screens.LEAGUETABLE=function()
	title(content,"DIVISION "..tostring(manager.season and manager.season.division or ""))
	screens.backButton(content,"LeagueBack",function() show("SEASON") end)
	local top,inner=PHONE and 44 or 72,PHONE and 8 or 16
	local h,w=CH-top-(PHONE and 6 or 18),math.min(CW-(PHONE and 16 or 40),PHONE and 620 or 900)
	local x=math.floor((CW-w)/2)
	screens.leagueBack("LeagueSheet",x,top,w,h)
	local rows=math.max(1,#(manager.ranking or {}))
	screens.leagueTable(content,x+inner,top+inner,w-inner*2,math.min(PHONE and 48 or 76,math.floor((h-inner*2-22)/rows)))
end
-- what you've won
-- GPT's trophy room: three empty shelves, and your own trophies stood on them, the newest first (its README gives each shelf's
-- place). false = the picture isn't uploaded, or there's nothing to stand on it: the list as before
screens.trophyShelves=function(won,x,y,w,h)
	local size=PHONE and Vector2.new(760,390) or Vector2.new(1280,660)
	local cup=HEADER_ART._comp and HEADER_ART._comp.cup or ""
	if #won==0 or cup=="" then return false end
	local k=math.min(w/size.X,h/size.Y)
	local rw,rh=math.floor(size.X*k),math.floor(size.Y*k)
	local room=picture(content,Data.art(PHONE and "trophy-room-phone" or "trophy-room-desk"),x+math.floor((w-rw)/2),y,rw,rh,"TrophyShelf")
	if not room then return false end
	corner(room,PHONE and 6 or 10)
	local shelves=PHONE and {{41,111},{133,197},{217,281}} or {{70,187},{225,333},{368,476}}
	local left,right,lip=PHONE and 40 or 68,PHONE and 720 or 1212,PHONE and 20 or 32
	local each=(right-left)/5
	for i=1,math.min(15,#won) do
		local shelf=shelves[math.floor((i-1)/5)+1]
		local cx,tall=left+each*((i-1)%5+.5),shelf[2]-shelf[1]
		picture(room,cup,math.floor((cx-tall/2)*k),math.floor((shelf[1]+(PHONE and 4 or 8))*k),math.floor(tall*k),math.floor(tall*k),"Trophy"..i) -- (its picture has a bit of air under the cup: down on to the glass)
		local words=tostring(won[i]):gsub("%s*/%s*",": "):gsub("Season ","S"):gsub("Division ","Div ")
		local line=text(room,words,math.floor((cx-each/2)*k)+2,math.floor(shelf[2]*k),math.floor(each*k)-4,math.floor(lip*k),PHONE and 12 or 17,THEME.accent,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		line.TextWrapped=false
		line.TextScaled=true
		local cap=Instance.new("UITextSizeConstraint") cap.MaxTextSize=PHONE and 12 or 17 cap.Parent=line
	end
	if #won>15 then text(room,"and "..(#won-15).." more!",0,rh-math.floor(60*k),rw,math.floor(40*k),PHONE and 14 or 22,Color3.new(1,1,1),Enum.Font.GothamBlack,Enum.TextXAlignment.Center) end
	return true
end
screens.TROPHIES=function()
	title(content,"TROPHIES")
	if screens.trophiesFrom then screens.trophiesFrom=nil screens.backButton(content,"LeagueBack",function() show("SEASON") end) end -- (from the LEAGUE cards, not from CLUB)
	local s=manager.season
	if not s then return end
	local top,pad=PHONE and 44 or 72,PHONE and 10 or 24
	local h=CH-top-(PHONE and 8 or 20)
	local size=math.min(h,PHONE and 200 or 380)
	local art=screens.seasonEndArt(content,s,CW-pad-size,top,size)
	local w=CW-pad*2-(art and size+pad or 0)
	if screens.trophyShelves(s.trophies,pad,top,w,h) then return end
	screens.cabinet(pad,top,w,h)
	local rowH=PHONE and 34 or 50
	local shelf=scroller(content,pad+(PHONE and 8 or 20),top+(PHONE and 8 or 18),w-(PHONE and 16 or 40),h-(PHONE and 16 or 36))
	shelf.Name="TrophyShelf"
	if #s.trophies==0 then
		text(shelf,"Nothing yet. Win your division or the FCG Cup!",0,0,w-60,rowH,PHONE and 16 or 24,THEME.text,Enum.Font.GothamBold)
		screens.cellPic(shelf,"mm-no-trophy",0,0,PHONE and 150 or 260,PHONE and 150 or 260,"NoTrophyPicture")
	end
	for i,t in ipairs(s.trophies) do
		local line=text(shelf,"★   "..t,0,0,w-60,rowH,PHONE and 17 or 26,THEME.accent,Enum.Font.GothamBold)
		line.LayoutOrder=-i -- the newest at the top
	end
end
-- CLUB STUDIO, in four sections on a grid (all the buttons the same size):
-- YOUR CLUB (name, rename, badge), KITS (design kits, wear kit), GROUND (stadium,
-- ending, pitch, seats) and EXTRAS (goal celebrations); your badge, ground name and
-- APPLY DESIGN on the right. A phone gets the same sections in a scrolling list.
-- your goal celebration, done by your own man (a card's picture)
screens.myCelebCard=function(b,pw,ph,t)
	if not Celebs then return end
	local mine=Celebs.BY_KEY[(manager.celebs or {}).pick or ""] or Celebs.MOVES[1]
	local view=Instance.new("ViewportFrame")
	view.Name="CelebrationPicture"
	view.BackgroundTransparency=1
	view.Size=UDim2.fromOffset(pw,ph)
	view.Parent=b
	local man=meEntry or ownedEntries()[1]
	if man then task.spawn(function() pcall(CardPlayer.celebrate,view,man,{kit=Data.strip(t or Data.style(manager.style),"home")},mine,{still=3,noTurf=true,turn=20}) end) end
end
screens.DESIGN=function(t,msg)
	-- a badge or ground you changed but didn't apply is still here when you come back (manager.designDraft), and what
	-- you typed in a name box stays while the screen redraws or a name is turned down (manager.typedNames)
	if not t then manager.typedNames=nil end
	t=t or manager.designDraft or Data.style(manager.style)
	if manager.style then t.boots,t.badgeText=manager.style.boots,manager.style.badgeText end -- (saved by themselves, never by APPLY)
	local typed=manager.typedNames or {}
	manager.typedNames=typed
	local function same(a,b)
		for k,v in pairs(a) do
			if type(v)=="table" then
				if type(b[k])~="table" or not same(v,b[k]) then return false end
			elseif b[k]~=v then return false end
		end
		return true
	end
	local unsaved=not same(Data.style(t),Data.style(manager.style))
	manager.designDraft=unsaved and t or nil
	-- a line of words that shrinks to fit its box (never bigger than max)
	local function fitText(parent,s,x,y,w,h,max,color,font,align)
		local tl=text(parent,s,x,y,w,h,max,color,font,align)
		tl.TextScaled=true
		local limit=Instance.new("UITextSizeConstraint")
		limit.MaxTextSize=max
		limit.MinTextSize=11
		limit.Parent=tl
		return tl
	end
	if screens.cameFrom~="DESIGN" and screens.cameFrom~=nil then screens.designPage=nil end -- (a phone: always the cards first)
	title(content,PHONE and ({NAMES="NAMES",LOOK="GROUND LOOK"})[screens.designPage] or "EDIT YOUR CLUB")
	local BW,BH,STEP=PHONE and 0 or 328,40,PHONE and 46 or 48 -- button width (phone: set below), height, row step
	local HEAD=PHONE and 30 or 34 -- a section's title
	local function opt(parent,caption,x,y,w,click)
		-- long words shrink to fit on one line (the skin's label copies the size)
		local size=PHONE and 15 or 16
		while size>11 and TextService:GetTextSize(caption,size,Enum.Font.GothamBold,Vector2.new(4000,100)).X>w-16 do
			size-=1
		end
		local b=btn(parent,caption,x,y,w,BH,THEME.panel2,size)
		b.TextWrapped=false
		b.Activated:Connect(function() if not locked then click() end end)
		return b
	end
	local function yellow(b) b.BackgroundColor3=THEME.accent b.TextColor3=THEME.header return b end
	-- a navy section with its title; rows of buttons go inside it
	local function section(parent,name,caption,x,y,w,rows,hint)
		local h=HEAD+rows*STEP+8
		local s=box(parent,x,y,w,h,THEME.panel,name)
		if not s:FindFirstChild("CardEdge") then THEME.cardEdge(s) end
		local head=fitText(s,caption,14,5,hint and math.floor(w*0.45) or w-24,HEAD-6,PHONE and 15 or 17,THEME.accent,Enum.Font.GothamBlack)
		head.TextWrapped=false
		if hint then
			local hl=fitText(s,hint,math.floor(w*0.45)+12,4,w-math.floor(w*0.45)-24,HEAD-6,13,THEME.dim,Enum.Font.Gotham,Enum.TextXAlignment.Right)
			hl.TextWrapped=false
		end
		return s,h
	end
	local function row(i) return HEAD+(i-1)*STEP end
	local function cycle(parent,k,labelText,x,y,w,choices)
		local b=opt(parent,labelText.."   /   "..(choices and choices[t[k]] or "COLOUR"),x,y,w,function()
			t[k]=t[k]%Data.options[k]+1
			show("DESIGN",t)
		end)
		if not choices then
			-- a colour: a swatch on a navy button (a whole red button looked like an error; tidy-screens)
			local chip=box(b,w-BH,6,BH-12,BH-12,rgb(Data.colours[t[k]]),"ColourChip")
			corner(chip,4)
			local ring=Instance.new("UIStroke")
			ring.Color=THEME.text
			ring.Thickness=1.5
			ring.Parent=chip
		end
		return b
	end

	-- the sections, each drawn into its own panel; w = the section's width
	local function yourClub(parent,x,y,w)
		local s,h=section(parent,"YourClubSection","NAMES",x,y,w,3)
		local bw=w-24
		local renameW=PHONE and 96 or 104
		-- your club's name: Roblox's filter checks it on the server, one try a minute
		local nameBox=Instance.new("TextBox")
		nameBox.Name="ClubNameInput"
		nameBox.Position=UDim2.fromOffset(12,row(1))
		nameBox.Size=UDim2.fromOffset(bw-renameW-8,BH)
		nameBox.BackgroundColor3=THEME.panel2
		nameBox.TextColor3=THEME.text
		nameBox.PlaceholderText="Type a club name"
		nameBox.PlaceholderColor3=THEME.dim
		nameBox.Font=Enum.Font.GothamBold
		nameBox.TextSize=PHONE and 15 or 16
		nameBox.ClearTextOnFocus=false
		nameBox.TextTruncate=Enum.TextTruncate.AtEnd
		nameBox.Text=typed.club or manager.clubName or ""
		nameBox.Parent=s
		corner(nameBox,12)
		local edge=Instance.new("UIStroke")
		edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		edge.Color=THEME.accent
		edge.Thickness=1.5
		edge.Parent=nameBox
		nameBox:GetPropertyChangedSignal("Text"):Connect(function()
			if #nameBox.Text>24 then nameBox.Text=nameBox.Text:sub(1,24) end
			typed.club=nameBox.Text
		end)
		local rename=(opt(s,"RENAME",12+bw-renameW,row(1),renameW,function()
			-- (the same name again would use up the one try a minute)
			if nameBox.Text==manager.clubName then show("DESIGN",t,"That's your club's name already. Type a new one first.") return end
			local r=action("clubName",nameBox.Text)
			if r.applied then typed.club=nil end
			show("DESIGN",t,r.message)
		end))
		rename.Name="RenameClub"
		-- wear your home kit on your avatar while walking about (the server dresses you)
		local wearing=manager.wearKit~=false
		local wear=opt(s,wearing and "YOU WEAR THE KIT   /   ON" or "YOU WEAR THE KIT   /   OFF",12,row(3),w-24,function()
			local r=action("wearKit",not wearing)
			show("DESIGN",t,r.message)
		end)
		wear.Name="WearKit"
		if wearing then wear.BackgroundColor3=THEME.good wear.TextColor3=THEME.header end
		-- Mark 21 Dec: type your own ground name (Roblox's filter checks it on the server, one try a minute).
		-- Empty + NAME IT = back to the picked name below. The two pickers share the second row.
		local nameW=PHONE and 96 or 104
		local gBox=Instance.new("TextBox")
		gBox.Name="GroundNameInput"
		gBox.Position=UDim2.fromOffset(12,row(2))
		gBox.Size=UDim2.fromOffset(bw-nameW-8,BH)
		gBox.BackgroundColor3=THEME.panel2
		gBox.TextColor3=THEME.text
		gBox.PlaceholderText="Type a ground name"
		gBox.PlaceholderColor3=THEME.dim
		gBox.Font=Enum.Font.GothamBold
		gBox.TextSize=PHONE and 15 or 16
		gBox.ClearTextOnFocus=false
		gBox.TextTruncate=Enum.TextTruncate.AtEnd
		gBox.Text=typed.ground or manager.groundName or ""
		gBox.Parent=s
		corner(gBox,12)
		local gEdge=Instance.new("UIStroke")
		gEdge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		gEdge.Color=THEME.accent
		gEdge.Thickness=1.5
		gEdge.Parent=gBox
		gBox:GetPropertyChangedSignal("Text"):Connect(function()
			if #gBox.Text>24 then gBox.Text=gBox.Text:sub(1,24) end
			typed.ground=gBox.Text
		end)
		local nameIt=opt(s,"NAME IT",12+bw-nameW,row(2),nameW,function()
			if gBox.Text==(manager.groundName or "") then
				show("DESIGN",t,manager.groundName and "That's your ground's name already. Type a new one first." or "Type a ground name first.")
				return
			end
			local r=action("groundName",gBox.Text)
			if r.applied then typed.ground=nil end
			show("DESIGN",t,r.message)
		end)
		nameIt.Name="RenameGround"
		return h
	end
	local function ground(parent,x,y,w)
		local s,h=section(parent,"GroundSection","YOUR GROUND",x,y,w,3)
		local bw=w-24
		local half=math.floor((bw-8)/2)
		cycle(s,"place","NAME",12,row(1),half,{"YOUR CLUB",table.unpack(Data.places,2)})
		cycle(s,"suffix","END",12+half+8,row(1),bw-half-8,Data.ends)
		cycle(s,"pitch","PITCH",12,row(2),bw,{"BANDS","CHECKS","CROSSWISE","★ DIAGONAL","★ RINGS","★ DIAMONDS"})
		cycle(s,"seats","SEATS",12,row(3),bw)
		return h
	end
	-- the three big things as picture cards, like the home screen: BADGE, KITS, CELEBRATIONS
	local function cards(parent,x,y,w,h)
		local gap=PHONE and 10 or 24
		local cw=math.floor((w-gap*2-(PHONE and 8 or 16))/3)
		local cy=y+math.floor(h/2)
		local function at(i) return x+(PHONE and 4 or 8)+math.floor(cw/2)+(i-1)*(cw+gap) end
		screens.pictureCard("DesignBadge","BADGE","Draw your own",Color3.fromRGB(24,130,170),at(1),cy,cw,h,PHONE and -1 or -2,parent,function() show("BADGES",t) end,function(b,pw,ph)
			local size=math.floor(math.min(pw,ph)*0.86)
			Badge.mount(b,t,math.floor((pw-size)/2),math.floor((ph-size)/2),size)
		end)
		screens.pictureCard("DesignKits","KITS","Home, away, keeper",Color3.fromRGB(120,60,190),at(2),cy,cw,h,0,parent,function() show("KITS",t) end,function(b,pw,ph)
			local view=Instance.new("ViewportFrame")
			view.Name="KitPicture"
			view.BackgroundTransparency=1
			view.Size=UDim2.fromOffset(pw,ph)
			view.Parent=b
			local man=meEntry or ownedEntries()[1]
			if man then buildAvatar(view,man,{kit=Data.strip(t,"home"),pose="stand",ball=false,crest=Badge.rects(t,24),crestSamples=24}) end
		end)
		if Celebs then
			screens.pictureCard("Celebrations","CELEBRATIONS","When you score",Color3.fromRGB(215,110,30),at(3),cy,cw,h,PHONE and 1 or 2,parent,function() show("CELEBS") end,function(b,pw,ph) screens.myCelebCard(b,pw,ph,t) end)
		end
	end
	-- your badge as it stands, the ground's name, and APPLY DESIGN
	local function preview(parent,x,y,w,h)
		local p=box(parent,x,y,w,h,THEME.panel,"PreviewSection")
		if not p:FindFirstChild("CardEdge") then THEME.cardEdge(p) end
		local size=math.min(w-40,h-HEAD-24-8-BH-24)
		Badge.mount(p,t,math.floor((w-size)/2),HEAD,size)
		local head=fitText(p,"HOW IT LOOKS",14,5,w-28,HEAD-6,PHONE and 15 or 17,THEME.accent,Enum.Font.GothamBlack)
		head.TextWrapped=false
		local venue=fitText(p,manager.groundName or Data.venue(t,manager.clubName),12,HEAD+size+4,w-24,24,PHONE and 15 or 17,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
		venue.Name="VenueName"
		venue.TextWrapped=false
		yellow(opt(p,"APPLY DESIGN",12,h-BH-12,w-24,function()
			local r=action("style",t)
			show("DESIGN",t,r.message)
		end)).Name="ApplyDesign"
	end
	local note=msg or unsaved and "Not saved yet: press APPLY DESIGN to keep your changes." or "Change the ground, then press APPLY DESIGN."

	if not PHONE then
		-- the picture cards along the top, NAMES and YOUR GROUND under them, and how it looks on the right
		local gap,top=18,64
		local left=870
		local cardsH=CH-top-HEAD-3*STEP-8-22-62
		cards(content,16,top,left,cardsH)
		local y1=top+cardsH+22
		local colW=math.floor((left-gap)/2)
		local yEnd=y1+yourClub(content,16,y1,colW)
		local gEnd=y1+ground(content,16+colW+gap,y1,colW)
		local px=16+left+gap+4
		preview(content,px,top,CW-18-px,math.max(yEnd,gEnd)-top)
		local m=fitText(content,note,16,math.max(yEnd,gEnd)+12,CW-32,40,17,THEME.accent,Enum.Font.GothamBold)
		m.Name="StudioMessage"
		return
	end

	-- phone (29 Dec): four cards, BADGE / KITS / NAMES / GROUND LOOK. The last two open their own page of big buttons (BACK in the
	-- header comes back here). The message is always in the same place, and APPLY DESIGN is there when there's something to keep.
	local page=screens.designPage
	local applyW=unsaved and 150 or 0
	local noteX=page=="NAMES" and 130 or 224
	local say=msg or unsaved and "Not saved yet: press APPLY DESIGN." or page=="LOOK" and "Tap one to change it." or page=="NAMES" and "Type a name, then press the button." or ""
	local m=text(content,say,noteX,1,CW-noteX-16-applyW,44,14,THEME.accent,Enum.Font.GothamBold)
	m.Name="StudioMessage"
	m.TextWrapped=true
	if unsaved then
		local apply=btn(content,"APPLY DESIGN",CW-8-applyW,1,applyW,44,THEME.accent,15,THEME.header)
		apply.Name="ApplyDesign"
		apply.Activated:Connect(function()
			if locked then return end
			local r=action("style",t)
			show("DESIGN",t,r.message)
		end)
	end
	if page then
		BH,STEP,HEAD=48,56,30
		if page=="NAMES" then yourClub(content,8,54,CW-16) else ground(content,8,54,CW-16) end
		return
	end
	local gap,h=14,math.min(CH-48-22,280)
	local cw=math.floor(math.min(h*.72,(CW-40-gap*3)/4))
	local cy=48+math.floor(h/2)
	local function at(i) return math.floor(CW/2+(i-2.5)*(cw+gap)) end
	local function open(which) return function() screens.designPage=which show("DESIGN",t) end end
	screens.pictureCard("DesignBadge","BADGE","Draw your own",Color3.fromRGB(24,130,170),at(1),cy+6,cw,h,-2,content,function() show("BADGES",t) end,function(b,pw,ph)
		local size=math.floor(math.min(pw,ph)*.86)
		Badge.mount(b,t,math.floor((pw-size)/2),math.floor((ph-size)/2),size)
	end)
	screens.pictureCard("DesignKits","KITS","Home, away, keeper",Color3.fromRGB(120,60,190),at(2),cy,cw,h,-1,content,function() show("KITS",t) end,function(b,pw,ph)
		local view=Instance.new("ViewportFrame")
		view.Name="KitPicture"
		view.BackgroundTransparency=1
		view.Size=UDim2.fromOffset(pw,ph)
		view.Parent=b
		local man=meEntry or ownedEntries()[1]
		if man then buildAvatar(view,man,{kit=Data.strip(t,"home"),pose="stand",ball=false,crest=Badge.rects(t,24),crestSamples=24}) end
	end)
	screens.pictureCard("DesignNames","NAMES","Club and ground",Color3.fromRGB(215,110,30),at(3),cy,cw,h,1,content,open("NAMES"),function(b,pw,ph)
		fitText(b,manager.clubName or "",8,math.floor(ph*.12),pw-16,math.floor(ph*.4),19,Color3.new(1,1,1),Enum.Font.GothamBlack,Enum.TextXAlignment.Center).Name="ClubNameOnCard"
		fitText(b,manager.groundName or Data.venue(t,manager.clubName),8,math.floor(ph*.54),pw-16,math.floor(ph*.36),14,Color3.new(1,1,1),Enum.Font.GothamBold,Enum.TextXAlignment.Center).Name="VenueName"
	end)
	screens.pictureCard("DesignGround","GROUND LOOK","Pitch and seats",Color3.fromRGB(40,150,90),at(4),cy+6,cw,h,2,content,open("LOOK"),function(b,pw,ph)
		local g=picture(b,Data.art("ground-3"),0,0,pw,ph,"GroundPicture")
		if g then g.ScaleType=Enum.ScaleType.Crop corner(g,10) end
	end)
end
-- GOAL CELEBRATIONS: all 36 cards. Owned = tap to pick (the picked one says IN USE).
-- Locked = greyed with a padlock; the next one shows how many goals to go, and any locked
-- one can be bought with Robux as a fast forward (looks only). Testers get it free.
local celebScroll = 0 -- keep the scroll place when the screen redraws
local function padlock(parent, cx, cy, size)
	local shackle = Instance.new("Frame")
	shackle.Name = "Shackle"
	shackle.BackgroundTransparency = 1
	shackle.Size = UDim2.fromOffset(size * 0.6, size * 0.6)
	shackle.Position = UDim2.fromOffset(cx - size * 0.3, cy - size * 0.55)
	shackle.ZIndex = 4
	shackle.Parent = parent
	corner(shackle, size)
	local ring = Instance.new("UIStroke")
	ring.Thickness = math.max(2, size * 0.12)
	ring.Color = Color3.fromRGB(235, 238, 245)
	ring.Parent = shackle
	local body = box(parent, cx - size * 0.45, cy - size * 0.2, size * 0.9, size * 0.7, Color3.fromRGB(235, 238, 245), "Padlock")
	body.ZIndex = 5
	corner(body, 3)
	local hole = box(body, size * 0.4, size * 0.2, size * 0.1, size * 0.25, THEME.bg, "Keyhole")
	hole.ZIndex = 6
end
-- THE CELEBRATION CARDS SHOW THE REAL PLAYERS (Mark, 24 Dec: "the player graphics need updated on those celebration cards"):
-- GPT's pictures had the old block man, so now it's you (your player-manager, else your first man) in your own kit, holding the
-- move. The one IN USE keeps doing it; on a computer so does the one the mouse is on. Drawn only near the screen.
-- turn = which way he faces, pose = which of the move's poses shows it best (3 unless it says).
screens.CELEB_VIEW = {
	["knee-slide"] = { turn = 50 }, backflip = { turn = 62 }, ["belly-flop"] = { turn = 55, pose = 2 }, ["take-a-bow"] = { turn = 50 },
	["forward-roll"] = { turn = 62, pose = 3 }, ["high-kick"] = { turn = 48 }, ["take-a-seat"] = { turn = 48 }, moonwalk = { turn = 38 },
	["one-knee-point"] = { turn = 40 }, archer = { turn = 0 }, ["spin-and-point"] = { turn = 0 }, cartwheel = { turn = 0, pose = 2 },
	["grand-finale"] = { turn = 0, pose = 7 },
}
screens.celebMan = function()
	local entry = meEntry
	if not entry then
		for _, e in ipairs(Data.STARTERS) do if e.player.pos ~= "GK" then entry = e break end end
	end
	if not entry then return nil end
	local strip, _, style = ourStrip(entry)
	return entry, { kit = strip, keeper = false, crest = Badge.rects(style, 12), crestSamples = 12 }
end
-- one picture: the coloured backing now, the man when asked (draw(true) = he does the move, draw(false) = he holds it)
screens.celebPicture = function(pic, mv, owned, hue)
	local top = owned and Color3.fromHSV(hue, 0.5, 0.95) or Color3.fromRGB(78, 86, 106)
	local bottom = owned and Color3.fromHSV(hue, 0.75, 0.5) or Color3.fromRGB(38, 44, 60)
	pic.BackgroundColor3 = Color3.new(1, 1, 1)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(top, bottom)
	shade.Parent = pic
	local glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.fromScale(1.05, 1.05)
	glow.SizeConstraint = Enum.SizeConstraint.RelativeYY
	glow.BackgroundColor3 = Color3.new(1, 1, 1)
	glow.BackgroundTransparency = owned and 0.72 or 0.9
	glow.BorderSizePixel = 0
	glow.Parent = pic
	corner(glow, 200)
	local view = Instance.new("ViewportFrame")
	view.Name = "Man"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.ZIndex = 2
	if not owned then view.ImageColor3 = Color3.fromRGB(150, 158, 180) end
	view.Parent = pic
	local look = screens.CELEB_VIEW[mv.key] or {}
	local turn = look.turn or 18
	local go = 0
	return function(live)
		go += 1
		local mine = go
		view:ClearAllChildren()
		if live == nil then return end
		local entry, custom = screens.celebMan()
		if not entry then return end
		if live then
			task.spawn(function()
				local ok, err = pcall(CardPlayer.celebrate, view, entry, custom, mv, { noTurf = true, shadow = true, turn = turn * 0.6, fov = 44, aim = 3.2, seconds = 1e6,
					stop = function() return go ~= mine or not view:IsDescendantOf(game) end })
				if not ok then warn("[Celebrations] " .. tostring(err)) end
			end)
		else
			local ok, err = pcall(CardPlayer.celebrate, view, entry, custom, mv, { noTurf = true, shadow = true, turn = turn, still = look.pose or 3 })
			if not ok then warn("[Celebrations] " .. tostring(err)) end
		end
	end
end
function screens.ownCelebButton(parent, key, x, y, w, h)
	if not Celebs then return end
	local words, _, ready = screens.ownCelebWords(key)
	local b = btn(parent, words, x, y, w, h, ready and THEME.accent or THEME.panel2, PHONE and 12 or 14, ready and THEME.header or THEME.text)
	b.Name = "OwnCelebration"
	b.Activated:Connect(function()
		if not locked then show("CELEBS", nil, ready and key or "LIST") end
	end)
end
-- who's scored for you, how near he is to his own one, and a button to pick it: CELEBRATIONS > PLAYERS' OWN
function screens.celebList(message)
	title(content, "PLAYERS' OWN")
	local c = manager.celebs or {}
	local x0 = PHONE and 8 or 24
	local need = c.hisGoals or 10
	local infoT = text(content, message or string.format("%d goals in the season, a cup or a challenge and he gets a celebration nobody else can use.", need), x0, PHONE and 33 or 50, CW - x0 * 2, PHONE and 30 or 32,
		PHONE and 12 or 16, message and THEME.accent or THEME.text, Enum.Font.GothamBold)
	infoT.TextWrapped = true
	screens.backButton(content, "BackToCelebs", function() show("CELEBS") end)
	local list = {}
	for _, e in ipairs(ownedEntries()) do
		local words, got, ready = screens.ownCelebWords(e.key)
		if got > 0 then table.insert(list, { e = e, words = words, got = got, ready = ready, new = ready and not (c.his or {})[e.key] }) end
	end
	table.sort(list, function(a, b)
		if a.new ~= b.new then return a.new end -- the ones waiting for you to pick come first
		if a.got ~= b.got then return a.got > b.got end
		return a.e.key < b.e.key
	end)
	local top = PHONE and 66 or 88
	if #list == 0 then
		text(content, "Nobody has scored in one of those yet. Get playing!", x0, top + 20, CW - x0 * 2, 40, PHONE and 16 or 22, THEME.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		return
	end
	local w, h, gap = CW - x0 * 2, PHONE and 44 or 54, PHONE and 5 or 8
	local rows = Instance.new("ScrollingFrame")
	rows.Name = "OwnCelebList"
	rows.Position = UDim2.fromOffset(x0, top)
	rows.Size = UDim2.fromOffset(w, CH - top - (PHONE and 6 or 16))
	rows.BackgroundTransparency = 1
	rows.BorderSizePixel = 0
	rows.ScrollBarThickness = PHONE and 6 or 8
	rows.ScrollingDirection = Enum.ScrollingDirection.Y
	rows.CanvasSize = UDim2.fromOffset(0, math.min(#list, 60) * (h + gap))
	rows.Parent = content
	local rowW = w - 12
	local bw = PHONE and 190 or 330
	local nameW = PHONE and 170 or 300
	for i = 1, math.min(#list, 60) do
		local q = list[i]
		local r = box(rows, 0, (i - 1) * (h + gap), rowW, h, THEME.panel, "OwnCeleb_" .. q.e.key)
		corner(r, 10)
		local n = text(r, q.e.player.name, 12, 0, nameW - 12, h, PHONE and 14 or 20, THEME.text, Enum.Font.GothamBlack)
		n.TextWrapped = false
		n.TextTruncate = Enum.TextTruncate.AtEnd
		-- a bar filling up to his 10 goals
		local bx, by = nameW + 10, math.floor(h / 2) - (PHONE and 7 or 9)
		local barW, barH = rowW - nameW - bw - 30, PHONE and 14 or 18
		local bar = box(r, bx, by, barW, barH, THEME.header, "Bar")
		corner(bar, 7)
		local full = math.min(1, q.got / need)
		corner(box(bar, 0, 0, math.max(barH, math.floor(barW * full)), barH, q.ready and THEME.good or THEME.accent, "Fill"), 7)
		text(bar, string.format("%d GOAL%s", q.got, q.got == 1 and "" or "S"), 0, 0, barW, barH, PHONE and 11 or 14, full >= 0.6 and THEME.header or THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center) -- (dark once the bar is behind it)
		if q.ready then
			local b = btn(r, q.new and "PICK HIS CELEBRATION!" or (q.words:gsub("^HIS CELEBRATION: ", "")) .. "  (CHANGE)", rowW - bw - 6, 5, bw, h - 10, q.new and THEME.accent or THEME.panel2, PHONE and 12 or 16, q.new and THEME.header or THEME.text)
			b.Name = "PickOwn"
			b.Activated:Connect(function() if not locked then show("CELEBS", nil, q.e.key) end end)
		else
			text(r, string.format("%d more to go", need - q.got), rowW - bw - 6, 0, bw, h, PHONE and 13 or 16, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		end
	end
end
-- him = "LIST" (PLAYERS' OWN) or a sticker key: the same cards, but you're picking the one that's only his
screens.CELEBS=function(message, him)
	if Celebs and him == "LIST" then return screens.celebList(message) end
	local man = him and Data.BY_KEY[him]
	title(content, man and "HIS CELEBRATION" or "GOAL CELEBRATIONS")
	if not Celebs then
		text(content, "Celebrations aren't set up yet.", 24, 60, 600, 30, 16, THEME.dim)
		return
	end
	local c = manager.celebs or { owned = {}, goals = 0, every = 5, toNext = 5 }
	local his = c.his or {}
	local takenBy = {} -- move -> whose it is
	for key, move in pairs(his) do if key ~= him and Data.BY_KEY[key] then takenBy[move] = Data.BY_KEY[key].player.name end end
	local item = Data.SHOP.celebration
	local canBuy = not man and item and (c.free or item.id ~= 0) -- id 0: the product isn't made yet
	local priceText = canBuy and (c.free and "FREE" or "CHECK") -- asked once for all cards
	local x0, gap = PHONE and 8 or 24, PHONE and 6 or 12
	-- the next one you'll unlock by scoring, and how many you have
	local nextKey, have = nil, 0
	for _, mv in ipairs(Celebs.MOVES) do
		if c.owned[mv.key] then have += 1 elseif not nextKey then nextKey = mv.key end
	end
	local nextMove = nextKey and Celebs.BY_KEY[nextKey]
	local info = string.format("%d / %d unlocked.  Every %d goals your team scores unlocks a new one.", have, #Celebs.MOVES, c.every or 5)
	if nextMove then
		info ..= string.format("  Next: %s in %d goal%s.", nextMove.name, c.toNext or 5, c.toNext == 1 and "" or "s")
	end
	if man then info = string.format("Pick any one for %s. It's only his, and he does it every time he scores.", man.player.name) end
	local infoT = text(content, message or info, x0, PHONE and 33 or 50, CW - x0 * 2, PHONE and 30 or 32, PHONE and 12 or 16, message and THEME.accent or THEME.text, Enum.Font.GothamBold)
	infoT.TextWrapped = true
	local backH = PHONE and 22 or 30 -- the note line along the bottom
	screens.backButton(content, "BackToStudio", function() if man then show("CELEBS", nil, "LIST") else show(PHONE and "MYCLUB" or "DESIGN") end end)
	do -- beside BACK: the players' own ones, or (picking his) back to the team's
		local waiting = 0
		for key, goals in pairs(manager.careers and manager.careers.goals or {}) do
			if goals >= (c.hisGoals or 10) and not his[key] and Data.BY_KEY[key] and not man then
				for _, e in ipairs(ownedEntries()) do if e.key == key then waiting += 1 break end end
			end
		end
		if not man or his[him] then
			local w = PHONE and 128 or 220
			local b = btn(content, man and "USE THE TEAM'S" or waiting > 0 and string.format("PLAYERS' OWN (%d)", waiting) or "PLAYERS' OWN", CW - w - (PHONE and 110 or 168), PHONE and 3 or 8, w, PHONE and 30 or 40,
				waiting > 0 and THEME.accent or THEME.panel2, PHONE and 12 or 16, waiting > 0 and THEME.header or THEME.text)
			b.Name = "PlayersOwn"
			b.Activated:Connect(function()
				if locked then return end
				if not man then show("CELEBS", nil, "LIST") return end
				local r = action("celebHis", { key = him, move = false })
				show("CELEBS", r and r.message ~= "" and r.message or nil, "LIST")
			end)
		end
	end
	text(content, man and "Grey ones belong to somebody else." or "Your scorer does the one IN USE after a goal, unless he has his own.", x0, CH - backH - (PHONE and 4 or 10), CW - x0 * 2, backH, PHONE and 13 or 16, THEME.dim, Enum.Font.GothamBold)

	-- the grid of cards
	local top = PHONE and 66 or 88
	local gridW, gridH = CW - x0 * 2, CH - top - backH - (PHONE and 10 or 20)
	local minW = PHONE and 112 or 160
	local cols = math.max(3, math.floor((gridW - 10 + gap) / (minW + gap)))
	local cardW = math.floor((gridW - 10 - gap * (cols - 1)) / cols)
	local picH = PHONE and 66 or 112
	local nameH, rowH = PHONE and 18 or 24, PHONE and 26 or 32
	local cardH = picH + nameH + rowH + (PHONE and 10 or 14)
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "CelebGrid"
	grid.Position = UDim2.fromOffset(x0, top)
	grid.Size = UDim2.fromOffset(gridW, gridH)
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = PHONE and 6 or 8
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.CanvasSize = UDim2.fromOffset(0, math.ceil((#Celebs.MOVES + (Celebs.FINALE and 1 or 0)) / cols) * (cardH + gap))
	grid.Parent = content
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(cardW, cardH)
	layout.CellPadding = UDim2.fromOffset(gap, gap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	grid.CanvasPosition = Vector2.new(0, celebScroll)
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function() celebScroll = grid.CanvasPosition.Y end)

	local function buy(key)
		local r = action("celebWant", key)
		if not (r and r.applied) then show("CELEBS", r and r.message ~= "" and r.message or nil) return end
		task.wait(0.3) -- the server takes one action a quarter of a second
		r = action("buy", item.key)
		show("CELEBS", r and r.message ~= "" and r.message or "Finish buying in Roblox's own box.")
	end
	local pictures = {} -- { draw, row, live, built } a card
	-- the 36 moves, then THE GRAND FINALE (own all 36 to get it; never sold)
	local cards = table.clone(Celebs.MOVES)
	if Celebs.FINALE then table.insert(cards, Celebs.FINALE) end
	for i, mv in ipairs(cards) do
		local owned, inUse = c.owned[mv.key] == true, c.pick == mv.key
		if man then owned, inUse = not mv.finale and not takenBy[mv.key], his[him] == mv.key end
		local card = Instance.new("TextButton")
		card.Name = "Celeb_" .. mv.key
		card.LayoutOrder = i
		card.Text = ""
		card.AutoButtonColor = owned and not inUse
		card.BackgroundColor3 = inUse and THEME.header or THEME.panel
		card.BorderSizePixel = 0
		card.Parent = grid
		corner(card, 8)
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Thickness = inUse and 3 or 1
		edge.Color = inUse and THEME.accent or (owned and THEME.dim or THEME.panel2)
		edge.Parent = card
		-- the picture: the real player doing the move
		local pad = PHONE and 4 or 6
		local pic = box(card, pad, pad, cardW - pad * 2, picH, Color3.fromHSV((i * 0.137) % 1, 0.55, 0.8), "Picture")
		pic.ClipsDescendants = true
		corner(pic, 6)
		local calm = GuiService.ReducedMotionEnabled
		local shot = { draw = screens.celebPicture(pic, mv, owned, (i * 0.137) % 1), row = math.floor((i - 1) / cols), live = inUse and not calm }
		pictures[i] = shot
		if owned and not inUse and not calm and not PHONE then
			card.MouseEnter:Connect(function() if shot.built then shot.draw(true) end end)
			card.MouseLeave:Connect(function() if shot.built then shot.draw(false) end end)
		end
		if not owned then -- the padlock in the corner, so you can see what you're playing for
			padlock(pic, cardW - pad * 2 - (PHONE and 13 or 18), PHONE and 15 or 20, PHONE and 16 or 22)
		end
		local nameT = text(card, mv.name, pad, pad + picH + 2, cardW - pad * 2, nameH, PHONE and 12 or 15, owned and THEME.text or THEME.dim, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		nameT.TextWrapped = false
		nameT.TextTruncate = Enum.TextTruncate.AtEnd
		local rowY = pad + picH + nameH + (PHONE and 3 or 4)
		local rowW = cardW - pad * 2
		local small = PHONE and 11 or 14
		if inUse then
			local tag = text(card, "IN USE", pad, rowY, rowW, rowH, small + 1, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			tag.BackgroundTransparency = 0
			tag.BackgroundColor3 = THEME.accent
			corner(tag, 5)
		elseif owned then
			text(card, "TAP TO PICK", pad, rowY, rowW, rowH, small, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			card.Activated:Connect(function()
				if locked then return end
				local r = man and action("celebHis", { key = him, move = mv.key }) or not man and action("celebPick", mv.key)
				local said = r and r.message ~= "" and r.message or nil
				if man and r and r.applied then show("CELEBS", said, "LIST") else show("CELEBS", said, him) end
			end)
		else
			local buyW = canBuy and not mv.finale and (PHONE and 48 or 62) or 0
			local words = man and (mv.finale and "THE WHOLE TEAM'S" or string.upper(takenBy[mv.key] or "") .. "'S") or mv.finale and string.format("COLLECT ALL %d", #Celebs.MOVES) or mv.key == nextKey and string.format("%d more goal%s", c.toNext or 5, c.toNext == 1 and "" or "s") or "LOCKED"
			local w = text(card, words, pad, rowY, rowW - buyW - 2, rowH, small, not man and mv.key == nextKey and THEME.accent or THEME.dim, Enum.Font.GothamBold, buyW > 0 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center)
			w.TextScaled = true -- shrinks to fit beside the buy button
			local most = Instance.new("UITextSizeConstraint")
			most.MaxTextSize = small
			most.Parent = w
			if buyW > 0 then
				-- (navy: a wall of yellow Robux buttons looked like that's what you're meant to press; goals unlock them free)
				local b = btn(card, priceText, pad + rowW - buyW, rowY, buyW, rowH, THEME.panel2, small, THEME.text)
				if not c.free then bindPrice(b, item, false) end
				b.Name = "Buy_" .. mv.key
				b.Activated:Connect(function() if not locked then buy(mv.key) end end)
			end
		end
	end
	-- the men are made a few at a time, the ones on the screen first, and put away again when they're well off it
	task.spawn(function()
		while grid:IsDescendantOf(game) do
			local y = grid.CanvasPosition.Y
			local made = 0
			for _, shot in ipairs(pictures) do
				local at = shot.row * (cardH + gap)
				local off = math.max(y - (at + cardH), at - (y + gridH))
				if not shot.built and off < cardH * 0.5 and made < 2 then
					shot.built = true
					made += 1
					shot.draw(shot.live)
				elseif shot.built and off > cardH * 2.5 then
					shot.built = false
					shot.draw(nil)
				end
			end
			if made > 0 then RunService.RenderStepped:Wait() else task.wait(0.1) end
		end
	end)
end
-- KIT CHOICES, PICTURES FIRST (27 Dec, Mark: "very few choices at the very start"): big colour swatches, and every pattern as the
-- real strip in 3D, eight to a page. MAKE MY OWN KIT (a new club) and the Kit Designer (phone and computer) all use these.
-- kitGrid: columns, width, height so that n things fill w x h as big as they can (too many for a thumb: the rows run on and it scrolls)
screens.kitGrid=function(n,w,h,gap,most)
 local thumb=PHONE and math.min(60,math.max(44,math.ceil(44/math.max(fit.Scale,.01)))) or 44
 local best,cols=0,1
 for c=1,n do
  local rows=math.ceil(n/c)
  local side=math.min((w-gap*(c-1))/c,(h-gap*(rows-1))/rows)
  if side>best then best,cols=side,c end
 end
 if best<math.max(44,thumb*.85) then
  cols=math.max(1,math.floor((w+gap)/(thumb+gap)))
  return cols,math.floor((w-gap*(cols-1))/cols),thumb
 end
 local rows=math.ceil(n/cols)
 return cols,math.min(most,math.floor((w-gap*(cols-1))/cols)),math.min(most,math.floor((h-gap*(rows-1))/rows))
end
screens.kitCell=function(parent,name,x,y,w,h,colour,on,pick)
 local b=Instance.new("TextButton")
 b.Name=name
 b.Text=""
 b.AutoButtonColor=true
 b.BorderSizePixel=0
 b.BackgroundColor3=colour
 b.Position=UDim2.fromOffset(x,y)
 b.Size=UDim2.fromOffset(w,h)
 b.Parent=parent
 corner(b,8)
 if on then -- the picked one: a white ring
  local ring=Instance.new("UIStroke")
  ring.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  ring.Color=Color3.new(1,1,1)
  ring.Thickness=PHONE and 3 or 4
  ring.Parent=b
 end
 b.Activated:Connect(function() if not locked then pick() end end)
 return b
end
-- colours: list = numbers in Data.kitPalette. Gives back how tall it came out
screens.kitSwatches=function(parent,x,y,w,h,list,picked,pick)
 local gap=PHONE and 6 or 8
 local cols,cw,ch=screens.kitGrid(#list,w,h,gap,PHONE and 72 or 96)
 for i,id in ipairs(list) do
  local c=Data.kitPalette[id]
  local b=screens.kitCell(parent,"KitColour_"..id,x+((i-1)%cols)*(cw+gap),y+math.floor((i-1)/cols)*(ch+gap),cw,ch,rgb(c),id==picked,function() pick(id) end)
  b.Text=id==picked and "✓" or Data.kitColourFree(id) and "" or "★"
  b.Font=Enum.Font.GothamBlack
  b.TextSize=PHONE and 22 or 30
  b.TextColor3=c[1]*.299+c[2]*.587+c[3]*.114>145 and Color3.fromRGB(16,24,48) or Color3.new(1,1,1)
 end
 return math.ceil(#list/cols)*(ch+gap)-gap
end
-- which page a pattern is on, and the words for a page
screens.kitPatternPage=function(pattern)
 for page,group in ipairs(Data.KIT_PATTERN_GROUPS) do
  for _,id in ipairs(group.list) do if id==pattern then return page end end
 end
 return 1
end
screens.kitPatternWords=function(k,page)
 if k.shirt==k.trim then return "Change the TRIM colour to see the pattern" end
 return string.format("%s   %d / %d",string.upper(Data.KIT_PATTERN_GROUPS[page].name),page,#Data.KIT_PATTERN_GROUPS)
end
-- one page of patterns on this kit, in its own colours, with a big arrow at each side (they go round and round)
screens.kitPatterns=function(parent,x,y,w,h,k,slot,page,pick,turn)
 local groups=Data.KIT_PATTERN_GROUPS
 local gap=PHONE and 6 or 10
 local arrowW=PHONE and math.min(60,math.max(44,math.ceil(44/math.max(fit.Scale,.01)))) or 52
 for _,dir in ipairs({-1,1}) do
  local b=btn(parent,dir<0 and "<" or ">",dir<0 and x or x+w-arrowW,y,arrowW,h,THEME.panel2,PHONE and 24 or 32)
  b.Name=dir<0 and "KitPatternsBack" or "KitPatternsNext"
  b.Activated:Connect(function() if not locked then turn((page-1+dir)%#groups+1) end end)
 end
 local gx,gw=x+arrowW+gap,w-(arrowW+gap)*2
 local cw,ch=math.floor((gw-gap*3)/4),math.floor((h-gap)/2)
 for i,id in ipairs(groups[page].list) do
  local kit=table.clone(k)
  kit.pattern,kit.sponsor=id,1
  local b=screens.kitCell(parent,"KitPatternChoice_"..id,gx+((i-1)%4)*(cw+gap),y+math.floor((i-1)/4)*(ch+gap),cw,ch,
   Color3.fromRGB(84,98,134),id==k.pattern,function() pick(id) end)
  local view=Instance.new("ViewportFrame")
  view.Name="KitView"
  view.Active=false
  view.BackgroundTransparency=1
  view.Position=UDim2.fromOffset(2,2)
  view.Size=UDim2.new(1,-4,1,-4)
  view.ZIndex=b.ZIndex+1
  view.Parent=b
  CardPlayer.kit(view,Data.strip({kits={[slot]=kit}},slot))
 end
end
-- a strip of the colour it's set to, along the bottom of a SHIRT / TRIM / SHORTS... button
screens.kitTabColour=function(b,colour)
 local w,h=b.Size.X.Offset,b.Size.Y.Offset
 local chip=box(b,8,h-9,w-16,5,rgb(Data.kitPalette[colour]),"Colour")
 chip.ZIndex=2
 corner(chip,2)
end
screens.KITS=function(original,slot,draft,message,screenState)
 original=original or Data.style(manager.style)
 local t=draft or Data.style(original)
 -- (computer: HOME and the tabs are still there, so a kit he left part way is kept till he saves it or presses BACK WITHOUT SAVING)
 if not draft and not PHONE and screens.kitDraft then
  t.kits=screens.kitDraft
  message=message or "The kits you were making are still here. Press SAVE ALL THREE KITS to keep them."
 end
 slot=slot or "home"
 local k=t.kits[slot]
 redrawKit=function() show("KITS",original,slot,t,message,screenState) end
 local function mountKitPreview(x,y,w,h)
  local board=box(content,x,y,w,h,THEME.panel,"KitPreviewBay")
  corner(board,10)
  board.ClipsDescendants=true
  -- GPT's dressing room (assets/ui/KIT_STUDIO_BG.jpg, uploaded Dec 2026); an attribute can override it
  local dressingRoom=script:GetAttribute("KitStudioImage") or "rbxassetid://104309081151528"
  local room
  if typeof(dressingRoom)=="string" and dressingRoom:match("^rbxassetid://[1-9]%d*$") then
   room=picture(board,dressingRoom,0,0,w,h,"KitStudioBackdrop")
   room.ScaleType=Enum.ScaleType.Crop
   local round=Instance.new("UICorner")
   round.CornerRadius=UDim.new(0,PHONE and 10 or 16)
   round.Parent=room
  end
  local view=Instance.new("ViewportFrame")
  view.Name="KitPreview"
  view.Size=UDim2.fromOffset(w,room and math.floor(h*.84) or h)
  view.BackgroundTransparency=1
  view.BorderSizePixel=0
  view.ZIndex=(room and room.ZIndex or board.ZIndex)+1
  view.Parent=board
  local selected=Data.strip(t,slot)
  local crestSamples=14
  local cam,focus,distance=CardPlayer.mount(view,
   {key="Kit Preview",player={pos=slot=="keeper" and "GK" or "MID",look="brown hair"},
    club={kit=selected,keeperKit=selected}},
   {kit=selected,pose="stand",ball=false,orbit=true,crest=Badge.rects(t,crestSamples),crestSamples=crestSamples})
  if not GuiService.ReducedMotionEnabled then
   kitOrbit={camera=cam,focus=focus,distance=distance,start=os.clock()}
  end
  return selected
 end

 local function isKitDirty()
  for _,key in ipairs(Data.kitSlots) do
   local before,after=original.kits[key],t.kits[key]
   for field,value in pairs(after) do
    if before[field]~=value then return true end
   end
  end
  return false
 end
 if PHONE then
  screenState=screenState or {panel="overview",channel="shirt"}
  local state=screenState
  state.panel,state.channel=state.panel or "overview",state.channel or "shirt"
  if state.panel=="pattern" then state.page=math.clamp(state.page or screens.kitPatternPage(k.pattern),1,#Data.KIT_PATTERN_GROUPS) end
  local channels={"shirt","trim","shorts","socks","sleeves"}
  local labels={shirt="Shirt",trim="Trim",shorts="Shorts",socks="Socks",sleeves="Sleeves"}
  local display={home="HOME",away="AWAY",keeper="KEEPER"}
  local pane
  local function redraw(nextSlot,panel,channel,keepScroll)
   state.panel=panel or state.panel
   state.channel=channel or state.channel
   state.scroll=keepScroll and pane and pane.CanvasPosition.Y or 0
   show("KITS",original,nextSlot or slot,t,nil,state)
  end
  local tap=math.max(48,math.ceil(44/math.max(fit.Scale,.01)))
  local gap=6
  local inset=10
  local footerY=CH-tap-inset
  local tabY=36 -- (clear of the title plate)
  local bodyY=tabY+tap+8
  local bodyH=math.max(36,footerY-bodyY-28)
  local previewW=math.floor((CW-2*inset-gap)*(state.panel=="overview" and .41 or .3)) -- (choosing: more room for the choices)
  local settingsX=inset+previewW+gap
  local settingsW=CW-settingsX-inset
  local tabW=math.floor((CW-2*inset-2*gap)/3)
  local function tapButton(parent,caption,x,y,w,callback,bg,ink)
   local b=btn(parent,caption,x,y,w,tap,bg or THEME.panel2,16,ink or THEME.text)
   b.TextWrapped=false
   b.TextTruncate=Enum.TextTruncate.AtEnd
   b.Activated:Connect(function() if not locked then callback() end end)
   return b
  end
  title(content,"KIT DESIGNER")
  for i,key in ipairs(Data.kitSlots) do
   local selected=key==slot
   tapButton(content,display[key],inset+(i-1)*(tabW+gap),tabY,tabW,function()
    redraw(key,"overview","shirt",false)
   end, selected and THEME.accent or nil,selected and THEME.header or nil)
  end
  mountKitPreview(inset,bodyY,previewW,bodyH)

  local detail=state.panel~="overview"
  local footerW=math.min(math.floor((CW-inset*2-gap)/2),math.max(175,tap*3))
  tapButton(content,detail and "BACK TO KIT" or "BACK",inset,footerY,footerW,function()
   if detail then redraw(slot,"overview",nil,false)
   elseif isKitDirty() then redraw(slot,"discard",nil,false)
   else show("DESIGN",original) end
  end)
  tapButton(content,"SAVE ALL KITS",CW-inset-footerW,footerY,footerW,function()
   local response=action("kitStyle",t)
   if response.applied then
    manager.designDraft=nil
    show("KITS",Data.style(manager.style),slot,nil,response.message,state)
   else
    state.scroll=pane and pane.CanvasPosition.Y or 0
    show("KITS",original,slot,t,response.message,state)
   end
  end,THEME.accent,THEME.header)

  local say=message or state.panel=="colour" and labels[state.channel]..": "..Data.kitColours[k[state.channel]]
   or state.panel=="pattern" and screens.kitPatternWords(k,state.page)
  if say then
   local resultLabel=text(content,say,settingsX,footerY-24,settingsW,24,15,THEME.text,Enum.Font.GothamBold)
   resultLabel.TextWrapped=false
   resultLabel.TextTruncate=Enum.TextTruncate.AtEnd
  end

  pane=Instance.new("ScrollingFrame")
  pane.Name="PhoneKitChoices"
  pane.Position=UDim2.fromOffset(settingsX-2,bodyY-2) -- (2 px of air: the buttons' edges were cut off)
  pane.Size=UDim2.fromOffset(settingsW+2,bodyH+2)
  local air=Instance.new("UIPadding")
  air.PaddingLeft,air.PaddingTop=UDim.new(0,2),UDim.new(0,2)
  air.Parent=pane
  pane.BackgroundTransparency=1
  pane.BorderSizePixel=0
  pane.ScrollBarThickness=5
  pane.ScrollingDirection=Enum.ScrollingDirection.Y
  pane.Parent=content
  local listW=settingsW-8
  local y=0
  local function row(caption,fn)
   local b=tapButton(pane,caption,0,y,listW,fn)
   y+=tap+gap
   return b
  end
  if state.panel=="overview" then
   local half=math.floor((listW-gap)/2)
   for i,part in ipairs({{"colour","COLOURS"},{"pattern","PATTERN"},{"collar","COLLAR"},{"sponsor","SPONSOR"}}) do
    local b=tapButton(pane,part[2],((i-1)%2)*(half+gap),math.floor((i-1)/2)*(tap+gap),half,function()
     state.page=nil
     redraw(slot,part[1],"shirt",false)
    end)
    b.Name="Kit_"..part[1]
   end
   y=2*(tap+gap)
  elseif state.panel=="colour" then
   local tabWide=math.floor((listW-(#channels-1)*gap)/#channels)
   for i,key in ipairs(channels) do
    local selected=state.channel==key
    local b=tapButton(pane,labels[key],(i-1)*(tabWide+gap),0,tabWide,function()
     redraw(slot,"colour",key,true)
    end,selected and THEME.accent or nil,selected and THEME.header or nil)
    b.TextSize=14
    b.Name="Kit_"..key
    screens.kitTabColour(b,k[key])
   end
   y=tap+gap+4
   local key=state.channel
   y+=screens.kitSwatches(pane,4,y,listW-8,bodyH-y-4,Data.KIT_COLOUR_LIST,k[key],function(id)
    k[key]=id
    redraw(slot,"colour",key,true)
   end)+4+gap
  elseif state.panel=="pattern" then
   local tall=math.max(94,bodyH-8)
   screens.kitPatterns(pane,4,4,listW-8,tall,k,slot,state.page,function(id)
    k.pattern=id
    redraw(slot,"pattern",nil,true)
   end,function(page)
    state.page=page
    redraw(slot,"pattern",nil,false)
   end)
   y=tall+8+gap
  elseif state.panel=="collar" or state.panel=="sponsor" then
   local key=state.panel
   local values=key=="collar" and Data.kitCollars or Data.kitSponsors
   for i,value in ipairs(values) do
    local choice=i
    local b=row((k[key]==i and "✓  " or "")..value,function()
     k[key]=choice
     redraw(slot,key,nil,true)
    end)
    if k[key]==i then b.BackgroundColor3=THEME.accent b.TextColor3=THEME.header end
   end
  elseif state.panel=="discard" then
   text(pane,"Discard unsaved kit changes?",0,0,listW,38,17,THEME.text,Enum.Font.GothamBold)
   y=41
   row("KEEP EDITING",function() redraw(slot,"overview",nil,false) end)
   row("DISCARD CHANGES",function() show("DESIGN",original) end)
  end
  pane.CanvasSize=UDim2.fromOffset(0,math.max(0,y-gap))
  local requested=state.scroll or 0
  pane.CanvasPosition=Vector2.new(0,math.min(requested,math.max(0,y-gap-bodyH)))
  return
 end
 title(content,"KIT DESIGNER")
 screens.kitDraft=isKitDirty() and t.kits or nil
 -- three kits along the top, then one button for each part of the kit; the choices for that part are pictures underneath
 local state=screenState or {}
 state.part=state.part or "shirt"
 screenState=state -- (so a redraw by itself comes back to the same part)
 local function redraw() show("KITS",original,slot,t,nil,state) end
 for i,key in ipairs(Data.kitSlots) do
  local b=option(({home="HOME",away="AWAY",keeper="GOALKEEPER"})[key],24+(i-1)*200,70,192,function()
   state.page=nil
   show("KITS",original,key,t,nil,state)
  end)
  if slot==key then b.BackgroundColor3=THEME.accent b.TextColor3=THEME.header end
 end
 local words
 for i,part in ipairs({{"shirt","Shirt"},{"trim","Trim"},{"shorts","Shorts"},{"socks","Socks"},{"sleeves","Sleeves"},{"pattern","Pattern"},{"collar","Collar"},{"sponsor","Sponsor"}}) do
  local key=part[1]
  local b=option(string.upper(part[2]),24+((i-1)%4)*150,118+math.floor((i-1)/4)*46,142,function()
   state.part,state.page=key,nil
   redraw()
  end)
  b.Name="Kit_"..key
  if i<=5 then screens.kitTabColour(b,k[key]) end
  if key==state.part then
   words=part[2]
   b.BackgroundColor3=THEME.accent
   b.TextColor3=THEME.header
  end
 end
 if state.part=="pattern" then
  local page=math.clamp(state.page or screens.kitPatternPage(k.pattern),1,#Data.KIT_PATTERN_GROUPS)
  heading(24,212,593,screens.kitPatternWords(k,page))
  screens.kitPatterns(content,24,246,593,228,k,slot,page,function(id) k.pattern=id redraw() end,function(to) state.page=to redraw() end)
 elseif state.part=="collar" or state.part=="sponsor" then
  heading(24,212,593,words)
  for i,value in ipairs(state.part=="collar" and Data.kitCollars or Data.kitSponsors) do
   local b=option(value,24+((i-1)%3)*200,250+math.floor((i-1)/3)*50,192,function() k[state.part]=i redraw() end)
   b.Name="KitChoice_"..i
   if k[state.part]==i then b.BackgroundColor3=THEME.accent b.TextColor3=THEME.header end
  end
 else
  heading(24,212,593,words..": "..Data.kitColours[k[state.part]])
  screens.kitSwatches(content,24,246,593,228,Data.KIT_COLOUR_LIST,k[state.part],function(id) k[state.part]=id redraw() end)
 end
 local selected=mountKitPreview(650,70,406,374)
 text(content,string.upper(Data.kitPatterns[k.pattern])..(selected.sponsor and "  /  "..string.upper(selected.sponsor) or ""),656,447,394,35,15,THEME.dim)
 option("BACK WITHOUT SAVING",24,484,280,function() screens.kitDraft=nil show("DESIGN",original) end)
 local save=option("SAVE ALL THREE KITS",330,484,287,function()
  local r=action("kitStyle",t)
  if r.applied then manager.designDraft,screens.kitDraft=nil,nil show("KITS",Data.style(manager.style),slot,nil,r.message,state)
  else show("KITS",original,slot,t,r.message,state) end
 end)
 save.BackgroundColor3=THEME.accent
 save.TextColor3=THEME.header
 text(content,message or "Each kit has its own colours and pattern.",24,538,1018,34,16,THEME.text)
end
-- YOUR BADGE (Mark, 29 Dec: "the badge and brand screen is fucking confusing" -> "Aye"). It had 13 tabs and six more buttons,
-- and APPLY / KEEP DRAFT / CANCEL to choose between. Now: five pages (READY-MADE, PICTURE, SHAPE, COLOURS, WORDS), one SAVE BADGE
-- that really saves (the badge only: a pitch you're trying out in EDIT YOUR CLUB isn't touched), and BACK, which asks first if
-- there's something to lose. Every picture, shape and word it ever had is still here; a saved badge looks the same.
-- What you've changed is kept in screens.badgeDraft until you save it or say no, so HOME or a redraw never loses it.
screens.BADGES=function(original)
	local saved=Data.style(manager.style)
	local function badgeOf(to,from) -- the badge's own settings, nothing else of the club's
		for _,k in ipairs(Badge.keys) do to[k]=from[k] end
		to.badgeText=from.badgeText
		return to
	end
	local t=badgeOf(Data.style(saved),Data.style(screens.badgeDraft or original or saved))
	if original or not screens.badgePage then screens.badgePage,screens.badgeGroup="READY",1 end
	local crestsIn=Badge.crestAt(68)~=nil -- (nothing new is offered until its pictures are uploaded)
	local history,choices={},{}
	local preview,refresh,tabs
	local PX,PW=PHONE and 136 or 369,PHONE and CW-144 or CW-393 -- the choices: where they start, how wide
	local ROW=PHONE and 38 or 44

	-- the badge as it is now, with SAVE right under it
	local panel=PHONE and box(content,4,4,124,124,THEME.panel,"BadgeMini") or box(content,24,64,324,324,THEME.panel,"BadgeMini")
	corner(panel,14)
	if not PHONE then title(content,"YOUR BADGE") end
	local status=text(content,"",PHONE and 4 or 24,PHONE and 130 or 396,PHONE and 124 or 324,PHONE and 40 or 56,PHONE and 11 or 16,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	status.Name="BadgeMessage"
	status.TextWrapped=true
	local function changed() return Badge.key(t)~=Badge.key(saved) end
	local function say(words) status.Text=words or changed() and "Not saved yet" or "Tap one to try it" end
	local function button(parent,words,x,y,w,h,click,size)
		local b=btn(parent,words,x,y,w,h,THEME.panel2,size or 15)
		b.Activated:Connect(function() if not locked then click() end end)
		return b
	end
	local function highlight(b,on)
		b.BackgroundColor3=on and THEME.accent or THEME.panel2
		b.TextColor3=on and THEME.header or THEME.text
	end
	local function remember()
		history[#history+1]=Data.style(t)
		if #history>40 then table.remove(history,1) end
	end
	local function set(k,v,reuse)
		if t[k]==v then return end
		remember()
		t[k]=v
		refresh(reuse)
	end

	-- SAVE: your words first (Roblox's filter looks at them on the server), then the badge. The server likes a few seconds
	-- between two saves: it waits those out by itself, so one press is always enough.
	local busy=false
	local function ask(what,value)
		for _=1,3 do
			local r=action(what,value)
			if r and r.applied then return true end
			local wait_=r and tonumber(r.message:match("again in (%d+) second"))
			if r and not wait_ and not r.message:find("Please retry") then return false,r.message end -- (too quick for the server: ask again)
			if wait_ and wait_>12 then return false,r.message end
			say("Saving...")
			task.wait(wait_ or .35)
		end
		return false,"Couldn't save it. Try again."
	end
	local function save()
		if busy then return end
		if not changed() then show("DESIGN",manager.designDraft or Data.style(manager.style),"That's your badge already.") return end
		busy=true
		say("Saving...")
		local good,why=true,nil
		if t.badgeText~=saved.badgeText then
			good,why=ask("badgeText",t.badgeText or "")
			if good then
				t.badgeText=Data.style(manager.style).badgeText -- (as the filter left them)
				saved.badgeText=t.badgeText
				task.wait(.35) -- (the server takes one request every quarter of a second)
			end
		end
		if good then good,why=ask("style",badgeOf(Data.style(manager.style),t)) end
		busy=false
		if good then
			screens.badgeDraft=nil
			if manager.designDraft then badgeOf(manager.designDraft,t) end
			if currentScreen=="BADGES" then show("DESIGN",manager.designDraft or Data.style(manager.style),"Badge saved!") end
		elseif status.Parent then say(why) end
	end
	local function leave(message)
		screens.badgeDraft=nil
		if manager.designDraft then badgeOf(manager.designDraft,Data.style(manager.style)) end
		show("DESIGN",manager.designDraft or Data.style(manager.style),message)
	end
	-- BACK: straight out if nothing's changed, else it asks
	local asking
	screens.backButton(content,"BadgeBack",function()
		if asking or busy then return end
		if not changed() then leave() return end
		asking=btn(content,"",0,0,CW,CH,Color3.new(0,0,0))
		asking.Name="BadgeAsk"
		asking.BackgroundTransparency=.35
		asking.AutoButtonColor=false
		asking.ZIndex=10
		local w,h=PHONE and 440 or 520,PHONE and 190 or 220
		local card=box(asking,math.floor((CW-w)/2),math.floor((CH-h)/2),w,h,THEME.panel,"BadgeAskCard")
		corner(card,16)
		text(card,"Save your badge?",16,14,w-32,44,PHONE and 22 or 28,THEME.text,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
		local function away() asking:Destroy() asking=nil end
		local yes=button(card,"SAVE BADGE",16,68,w-32,50,function() away() save() end,19)
		yes.Name="BadgeAskSave"
		highlight(yes,true)
		button(card,"DON'T SAVE",16,128,math.floor((w-40)/2),46,function() leave("Your badge is as it was.") end,15).Name="BadgeAskNo"
		button(card,"KEEP DRAWING",24+math.floor((w-40)/2),128,math.floor((w-40)/2),46,away,15).Name="BadgeAskStay"
	end)

	-- the choices: a row of kinds (when a page has more than one), then what there is to tap
	local groupRow=box(content,PX,PHONE and 48 or 122,PW,ROW,THEME.bg,"BadgeKinds")
	groupRow.BackgroundTransparency=1
	local pane=screens.pane(content,"BadgeChoices",PX,0,PW,10,0,10)
	local W=PW-(PHONE and 10 or 14)
	local function tall(h) pane.CanvasSize=UDim2.fromOffset(0,h+6) end
	local function shrink(label,max)
		label.TextWrapped=false
		label.TextScaled=true
		local limit=Instance.new("UITextSizeConstraint")
		limit.MaxTextSize,limit.MinTextSize=max,8
		limit.Parent=label
	end
	-- a grid of things to tap. list = { {name=, draw=function(button,size), pick=, on=function() } }
	local function grid(list,size)
		local gap=6
		local cols=math.max(3,math.floor((W+gap)/(size+28+gap)))
		local w=math.floor((W-gap*(cols-1))/cols)
		local h=size+(PHONE and 26 or 32)
		for i,x in ipairs(list) do
			local b=button(pane,"",2+(i-1)%cols*(w+gap),2+math.floor((i-1)/cols)*(h+gap),w,h,x.pick) -- (2: room for its edge)
			b.Name=x.id
			highlight(b,x.on())
			x.draw(b,math.floor((w-size)/2),5,size)
			local label=text(b,string.upper(x.name),3,size+6,w-6,PHONE and 17 or 21,PHONE and 11 or 13,b.TextColor3,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
			shrink(label,PHONE and 11 or 13)
			choices[#choices+1]={button=b,label=label,on=x.on}
		end
		tall(math.ceil(#list/cols)*(h+gap))
	end
	-- a whole badge as the picture, drawn like yours with one thing changed
	local function badgeTile(id,name,change,on,pick,samples)
		return {id=id,name=name,on=on,pick=pick,draw=function(b,x,y,size)
			Badge.mount(b,change(Data.style(t)),x,y,size,samples or 28)
		end}
	end
	local function ready(kind)
		local list={}
		if kind=="CARTOON" then
			for i=1,16 do
				local key=Badge.key(Badge.preset(Data.style(t),i))
				list[i]=badgeTile("Ready_preset"..i,Data.mascots[i],function(s) return Badge.preset(s,i) end,function() return Badge.key(t)==key end,
					function() remember() Badge.preset(t,i) refresh(true) end)
			end
		else
			for i=kind=="CLASSIC" and 1 or Badge.firstClubPreset,kind=="CLASSIC" and Badge.firstClubPreset-1 or #Badge.classics do
				local a=Badge.classics[i]
				local key=Badge.key(Badge.classic(Data.style(t),i) or t)
				list[#list+1]=badgeTile("Ready_classic"..i,Badge.clubs[a[4]]..(kind=="CLUBS" and " "..Badge.suffixes[a[5]] or ""),function(s) Badge.classic(s,i) return s end,
					function() return Badge.key(t)==key end,function() remember() Badge.classic(t,i) refresh(true) end,44)
			end
		end
		grid(list,PHONE and 70 or 104)
	end
	-- the pictures: GPT's crests by kind, the symbols, and the first drawn ones
	local PAGES=crestsIn and {"ANIMALS","PLACES","FOOTBALL","KNIGHTS","SYMBOLS","CARTOON"} or {"SYMBOLS","CARTOON"}
	local function pictures(kind)
		local list={}
		local function add(id,name,draw) list[#list+1]={id="Picture_"..id,name=name,draw=draw,on=function() return t.badge==id end,pick=function() set("badge",id,true) end} end
		local function sheetArt(id) return function(b,x,y,size)
			local sheet,at=Badge.crestAt(id)
			local art=Instance.new("ImageLabel")
			art.Name="Art"
			art.BackgroundTransparency=1
			art.Position=UDim2.fromOffset(x,y)
			art.Size=UDim2.fromOffset(size,size)
			art.Image=sheet
			art.ImageRectOffset=at
			art.ImageRectSize=Vector2.new(204,204)
			art.ImageColor3=THEME.text
			art.Parent=b
			return art
		end end
		local page=crestsIn and table.find(PAGES,kind)
		if page and page<=4 then
			for i=1,27 do
				local n=(page-1)*27+i
				local id=Badge.idOf[n]
				if id and Badge.crestAt(id) then add(id,Badge.crests[n],sheetArt(id)) end
			end
		elseif kind=="SYMBOLS" then
			for id=33,67 do
				if not (crestsIn and Badge.crestAt(id)) then -- (the ones that got a proper picture are with the crests)
					add(id,Data.mascots[id],Badge.crestAt(id) and sheetArt(id) or function(b,x,y,size)
						text(b,id==33 and Badge.initials(t) or Badge.marks[id][1],0,y,b.Size.X.Offset,size,math.floor(size*(id==33 and .5 or .72)),id==33 and Badge.colour(t.symbol) or Color3.new(1,1,1),Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
					end)
				end
			end
		else
			for id=1,32 do
				if id~=17 then add(id,Data.mascots[id],function(b,x,y,size)
					local s=Data.style(t)
					s.badge,s.shape,s.plate,s.backdrop=id,1,1,1
					Badge.mount(b,s,x,y,size,id>=18 and 44 or 28)
				end) end
			end
		end
		grid(list,PHONE and 50 or 72)
	end
	local function shapes(kind)
		local k=({SHAPE="shape",PATTERN="backdrop",EDGE="edge",MIDDLE="plate"})[kind]
		local list={}
		for i,name in ipairs(({shape=Badge.shapes,backdrop=Badge.fields,edge=Badge.edges,plate=Badge.plates})[k]) do
			list[i]=badgeTile("Shape_"..k..i,name,function(s)
				if k=="shape" or k=="backdrop" then s.badge,s.plate=17,1 end
				if k=="backdrop" then s.shape,s.edge=2,5 end
				s.laurel,s.ribbon,s.plaque=1,1,1
				s[k]=i
				return s
			end,function() return t[k]==i end,function() set(k,i,true) end)
		end
		grid(list,PHONE and 64 or 92)
	end
	local PARTS={"MAIN","PATTERN","EDGE","PICTURE","DETAIL"} -- what Badge.layers colour, in order
	local function colours(layer)
		local key=Badge.layers[layer]
		local gap=6
		local w,h=math.floor((W-gap*7)/8),PHONE and 42 or 58
		for i,n in ipairs(Badge.palette) do
			local b=button(pane,"",(i-1)%8*(w+gap),math.floor((i-1)/8)*(h+gap),w,h,function() set(key,n) end)
			b.Name="Colour_"..i
			b.BackgroundColor3=Badge.colour(n)
			if t[key]==n then
				local stroke=Instance.new("UIStroke")
				stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
				stroke.Thickness=4
				stroke.Color=THEME.text
				stroke.Parent=b
			end
		end
		local y=4*(h+gap)+6
		local half=math.floor((W-8)/2)
		highlight(button(pane,"MATCH MY KIT",0,y,half,ROW+4,function()
			remember()
			local kit,away=Data.strip(saved,"home"),Data.strip(saved,"away")
			local function n(c) return c[1]*65536+c[2]*256+c[3] end
			t.field,t.rim,t.motif=n(kit.shirt),n(kit.trim),n(away.shirt)
			refresh()
		end),true)
		button(pane,"SWAP MAIN AND PATTERN",half+8,y,half,ROW+4,function()
			remember()
			t.field,t.motif=t.motif,t.field
			refresh()
		end,PHONE and 12 or 15)
		y+=ROW+14
		-- any colour at all, for whoever knows its number
		text(pane,"COLOUR NUMBER",4,y,half-4,ROW,PHONE and 12 or 14,THEME.dim,Enum.Font.GothamBold)
		local input=Instance.new("TextBox")
		input.Name="BadgeHex"
		input.Size=UDim2.fromOffset(half-108,ROW)
		input.Position=UDim2.fromOffset(half+8,y)
		input.Font=Enum.Font.GothamBold
		input.TextSize=PHONE and 14 or 18
		input.TextColor3=THEME.text
		input.BackgroundColor3=THEME.panel
		input.Text=string.format("#%06X",t[key])
		input.ClearTextOnFocus=false
		input.Parent=pane
		corner(input,8)
		local function useHex()
			local hex=input.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
			if not hex then say("Six letters or numbers, like #FFAD32") return end
			set(key,tonumber(hex,16))
		end
		input.FocusLost:Connect(function(enter) if enter and not locked then useHex() end end)
		button(pane,"USE",half+8+half-100,y,100,ROW,useHex).Name="UseHex"
		tall(y+ROW)
	end
	-- WORDS: every line does one thing; the ones that would show nothing on a plain shape bring what they need with them
	local function words()
		local y,step=0,ROW+(PHONE and 6 or 8)
		local nameW=PHONE and 128 or 190
		local function label(s) text(pane,s,4,y,nameW-8,ROW,PHONE and 13 or 16,THEME.text,Enum.Font.GothamBold) end
		local function needsRoom() if t.shape<13 and t.ribbon==1 and not t.badgeText then t.shape=14 end end
		local function picker(titleText,key,values,needs)
			label(titleText)
			local function cycle(by)
				remember()
				t[key]=(t[key]-1+by)%#values+1
				if needs then needs() end
				refresh()
			end
			button(pane,"‹",nameW,y,56,ROW,function() cycle(-1) end,22).Name="Back_"..key
			local b=button(pane,string.upper(values[t[key]]),nameW+62,y,W-nameW-124,ROW,function() cycle(1) end)
			b.Name="Pick_"..key
			button(pane,"›",W-56,y,56,ROW,function() cycle(1) end,22).Name="Next_"..key
			y+=step
		end
		-- YOUR OWN WORDS (Mark, 24 Dec: "it doesn't take custom text"): SAVE sends them through Roblox's filter; till then only you see them
		label("YOUR WORDS")
		local own=Instance.new("TextBox")
		own.Name="BadgeWords"
		own.Size=UDim2.fromOffset(W-nameW-(t.badgeText and 106 or 0),ROW)
		own.Position=UDim2.fromOffset(nameW,y)
		own.Font=Enum.Font.GothamBold
		own.TextSize=PHONE and 15 or 18
		own.TextColor3=THEME.text
		own.BackgroundColor3=THEME.panel
		own.PlaceholderText="Type your own here"
		own.PlaceholderColor3=THEME.dim
		own.Text=t.badgeText or ""
		own.ClearTextOnFocus=false
		own.Parent=pane
		corner(own,8)
		own:GetPropertyChangedSignal("Text"):Connect(function() if #own.Text>16 then own.Text=own.Text:sub(1,16) end end)
		own.FocusLost:Connect(function()
			if own.Text==(t.badgeText or "") then return end
			local clean=Data.badgeWords(own.Text)
			if not clean and own.Text:match("%S") then say("Letters, numbers and . ' & - only, please") return end
			remember()
			t.badgeText=clean
			if clean and t.lettering==1 then t.lettering=2 end
			-- (not while the tap that ended the typing is still being dealt with: the button it was on would be gone)
			task.defer(function() if own.Parent and screens.badgePage=="WORDS" then refresh() else say() end end)
			screens.badgeDraft=t
		end)
		if t.badgeText then
			button(pane,"CLEAR",W-100,y,100,ROW,function() remember() t.badgeText=nil refresh() end).Name="ClearWords"
		end
		y+=step
		if not t.badgeText then
			picker("OR PICK A NAME","word",Badge.clubs,needsRoom)
			picker("AND AN ENDING","suffixId",Badge.suffixes,needsRoom)
		end
		picker("IT SAYS","lettering",{"Nothing","Name and year","Initials and year","Name and FC"},function() if t.lettering>1 then needsRoom() end end)
		label("YEAR")
		local yw=math.floor((W-nameW-90-24)/4)
		for i,by in ipairs({-10,-1,1,10}) do
			button(pane,(by>0 and "+" or "")..by,nameW+(i-1)*(yw+6)+(i>2 and 96-6+6 or 0),y,yw,ROW,function()
				remember()
				t.year=math.clamp(t.year+by,1850,2026)
				if t.shape<13 and t.plaque==1 then t.plaque=2 end -- (a plain shape shows it on a plate)
				refresh()
			end).Name="Year"..by
		end
		text(pane,tostring(t.year),nameW+2*(yw+6),y,90,ROW,PHONE and 18 or 24,THEME.accent,Enum.Font.GothamBlack,Enum.TextXAlignment.Center).Name="BadgeYear"
		y+=step
		picker("RIBBON","ribbon",Badge.ribbons)
		picker("LEAVES","laurel",Badge.laurels)
		picker("YEAR PLATE","plaque",Badge.plaques)
		tall(y)
	end

	local PAGE={
		{"READY","READY-MADE",{"CLASSIC","CLUBS","CARTOON"},function(i,name) ready(name) end},
		{"PICTURE","PICTURE",PAGES,function(i,name) pictures(name) end},
		{"SHAPE","SHAPE",{"SHAPE","PATTERN","EDGE","MIDDLE"},function(i,name) shapes(name) end},
		{"COLOURS","COLOURS",PARTS,function(i) colours(i) end},
		{"WORDS","WORDS",{},words},
	}
	refresh=function(reuse)
		screens.badgeDraft=changed() and t or nil
		say()
		if preview then preview:Destroy() end
		preview=PHONE and Badge.mount(panel,t,6,6,112) or Badge.mount(panel,t,22,22,280)
		if reuse then -- the same choices, another one lit
			for _,c in ipairs(choices) do
				highlight(c.button,c.on())
				c.label.TextColor3=c.button.TextColor3
			end
			return
		end
		choices={}
		pane:ClearAllChildren()
		groupRow:ClearAllChildren()
		local page
		for i,p in ipairs(PAGE) do
			highlight(tabs[i],p[1]==screens.badgePage)
			if p[1]==screens.badgePage then page=p end
		end
		local kinds,extra=page[3],page[1]=="PICTURE" and 1 or 0
		local n=#kinds+extra
		local gw=n>0 and math.floor((PW-6*(n-1))/n) or 0
		for i,name in ipairs(kinds) do
			local b=button(groupRow,name,(i-1)*(gw+6),0,gw,ROW,function()
				screens.badgeGroup=i
				pane.CanvasPosition=Vector2.zero
				refresh()
			end,PHONE and (n>5 and 11 or 13) or 15)
			b.Name="BadgeKind_"..name
			highlight(b,i==screens.badgeGroup)
			if page[1]=="COLOURS" then corner(box(b,8,ROW-9,gw-16,5,Badge.colour(t[Badge.layers[i]]),"Now"),2) end
		end
		if extra==1 then
			local none=button(groupRow,"NO PICTURE",(n-1)*(gw+6),0,gw,ROW,function() set("badge",17) end,PHONE and 11 or 15)
			none.Name="NoPicture"
			highlight(none,t.badge==17)
		end
		groupRow.Visible=n>0
		local top=(PHONE and 48 or 122)+(n>0 and ROW+6 or 0)
		pane.Position=UDim2.fromOffset(PX,top)
		pane.Size=UDim2.fromOffset(PW,CH-top-(PHONE and 4 or 14))
		page[4](screens.badgeGroup,kinds[screens.badgeGroup])
	end
	tabs={}
	local tw=math.floor((PW-6*4)/5)
	for i,p in ipairs(PAGE) do
		tabs[i]=button(content,p[2],PX+(i-1)*(tw+6),PHONE and 4 or 64,tw,PHONE and 40 or 50,function()
			if screens.badgePage==p[1] then return end
			screens.badgePage,screens.badgeGroup=p[1],1
			pane.CanvasPosition=Vector2.zero
			refresh()
		end,PHONE and 14 or 18)
		tabs[i].Name="BadgeTab_"..p[1]
	end
	local go=button(content,"SAVE BADGE",PHONE and 4 or 24,PHONE and 172 or 458,PHONE and 124 or 324,PHONE and 50 or 62,save,PHONE and 16 or 24)
	go.Name="SaveBadge"
	highlight(go,true)
	local sy=PHONE and 230 or 532
	button(content,"SHUFFLE",PHONE and 4 or 24,sy,PHONE and 59 or 158,PHONE and 40 or 48,function()
		remember()
		for _,key in ipairs({"shape","backdrop","edge","plate","badge"}) do t[key]=math.random(key=="badge" and not crestsIn and 67 or Data.options[key]) end
		local palette=table.clone(Badge.palette)
		for _,key in ipairs(Badge.layers) do t[key]=table.remove(palette,math.random(#palette)) end
		refresh()
	end,PHONE and 10 or 15).Name="ShuffleBadge"
	button(content,"UNDO",PHONE and 69 or 190,sy,PHONE and 59 or 158,PHONE and 40 or 48,function()
		if #history==0 then say("Nothing to undo") return end
		t=table.remove(history)
		refresh()
	end,PHONE and 12 or 15).Name="UndoBadge"
	refresh()
end

------------------------------------------------------------
-- A NEW PLAYER'S FIRST FIVE MINUTES (Mark 23 Dec: "build it with the pack first"):
-- 1 WELCOME: one big pack to open. 2 OPENING: who gets in the team, NEXT. 3 NEWCLUB: the club on one screen (name filled in,
-- eight kits, PLAY). 4 the first league match, straight to kick off and shorter (MATCH_PACE.FIRST; result.first).
-- 5 a free pack after each of the first two matches (the server's welcomePacks), then NEXT MATCH.
-- The name and the kit are saved with the usual ClubActions ("clubName", "kitStyle": same rules and filter as Club Studio) when
-- PLAY is pressed, then "clubSetup" "done" (profile.clubCreated). Badge, ground, other kits: CLUB STUDIO, any time. The side
-- menu is hidden while it's up (show: setWide).
-- What's been picked is kept in wiz, so a redraw (show("NEWCLUB")) never loses it.
------------------------------------------------------------
;(function() -- its own function: the main chunk is near Luau's 200-local limit
	local NAME_OK = "[^%w %.'&%-]" -- the letters the server allows in a club name (cleanName)
	local wiz -- { step (1 = the quick screen, 3 = MAKE MY OWN KIT), draft, nameText, message, busy, finish }
	local lastStyleSave = -math.huge -- the server allows one design change every 5 seconds

	local function trim(s)
		return (s:gsub("%s+", " "):match("^%s*(.-)%s*$"))
	end
	-- a few names to tap, made from your Roblox name and your stadium's place
	local function ideas(draft)
		local who = trim(((localPlayer and localPlayer.DisplayName) or ""):gsub(NAME_OK, ""))
		if #who < 3 then who = "Dynamo" end
		local place = Data.places[draft.place] or Data.places[1]
		local function join(a, b)
			return trim(a:sub(1, 24 - #b - 1)) .. " " .. b
		end
		local list, seen = {}, {}
		for _, n in ipairs({ join(who, "Rovers"), place .. " Athletic", join(who, "United"), place .. " Wanderers" }) do
			local clash = false
			for _, c in ipairs(Data.CLUBS) do
				if c.name:lower() == n:lower() then clash = true end
			end
			if not clash and not seen[n] and #n >= 3 and #n <= 24 then
				seen[n] = true
				table.insert(list, n)
			end
		end
		return list
	end
	local function same(a, b)
		if type(a) ~= "table" or type(b) ~= "table" then return a == b end
		for k, v in pairs(a) do if not same(v, b[k]) then return false end end
		for k in pairs(b) do if a[k] == nil then return false end end
		return true
	end
	-- the home kit you pick can't share a shirt with the away or keeper kit (server rule), so
	-- those quietly move to another colour; they can be changed in CLUB STUDIO later
	local function fixClashes(t)
		local kits = t.kits
		local function recolour(kit, avoid)
			for _, c in ipairs({ 5, 6, 9, 4, 7, 2, 3, 10, 1, 8, 11, 12 }) do
				local free = true
				for _, a in ipairs(avoid) do if a == c then free = false end end
				if free then
					kit.shirt, kit.sleeves, kit.socks = c, c, c
					return
				end
			end
		end
		if kits.away.shirt == kits.home.shirt then recolour(kits.away, { kits.home.shirt }) end
		if kits.keeper.shirt == kits.home.shirt or kits.keeper.shirt == kits.away.shirt then
			recolour(kits.keeper, { kits.home.shirt, kits.away.shirt })
		end
	end

	-- after the last step: pick your position (YOUR PLAYER), then the tutorial, as before
	local function carryOn()
		wiz = nil
		if manager.me and not manager.me.picked then
			-- QUICKER START (Mark 21 Dec, "streamline it"): no YOUR PLAYER screen for a new club; you start up front
			-- (ST) and the YOUR PLAYER button on the Club screen changes it (free: changedAt starts at 0)
			task.wait(0.3) -- the server takes one request at a time
			local okR, r = pcall(action, "meRole", "ST")
			if not (okR and r and r.applied) then
				task.wait(0.5)
				pcall(action, "meRole", "ST")
			end
		end
		-- FIRST FIVE MINUTES (Mark 23 Dec): straight into the first league match
		if manager.clubCreated and not ((manager.record and manager.record.played or 0) > 0) then
			for try = 1, 2 do
				local okM, m = pcall(function() return PlayMatchRemote:InvokeServer("", "next") end)
				if okM and m and m.events then
					screens.mark("first kick off")
					show("MATCH", m)
					return
				end
				if try == 1 then task.wait(0.5) end
			end
		end
		show("CLUB") -- (couldn't kick off: the tour points the way)
		if startTutorial and not manager.tutorialDone and not ((manager.record and manager.record.played or 0) > 0) then
			startTutorial(true)
		end
	end
	local function ask(name, value)
		local r = action(name, value)
		if r == nil or (r.message == "Please retry in a moment." and r.state == nil) then
			task.wait(0.4) -- the server takes one request at a time (a quarter of a second apart)
			r = action(name, value)
		end
		return r or { message = "Please try again in a moment." }
	end
	-- save the design (badge, kit or ground) if it changed; false (with a message) if refused
	local function saveDesign(kind)
		if same(Data.style(wiz.draft), Data.style(manager.style)) then return true end
		-- the server's gap is 5 s, but only 1.5 s while the club is being made (StickerServer)
		local wait = lastStyleSave + (manager.clubCreated and 5.2 or 1.7) - os.clock()
		if wait > 0 then task.wait(wait) end
		local r = ask(kind, Data.style(wiz.draft))
		if not r.applied and type(r.message) == "string" and r.message:find("Wait a moment") then
			task.wait(manager.clubCreated and 5.2 or 1.7)
			r = ask(kind, Data.style(wiz.draft))
		end
		if r.applied then
			lastStyleSave = os.clock()
			wiz.draft = Data.style(manager.style)
			return true
		end
		wiz.message = r.message or "That didn't save. Try again."
		return false
	end

	-- how long a new player's start takes, in the output (F9): read it in a play test
	local markFrom
	function screens.mark(what, start)
		if start then
			markFrom = os.clock()
			local ok, sinceJoin = pcall(function() return time() end)
			print(string.format("[First five] %s (%.0f s after the game started loading)", what, ok and sinceJoin or 0))
		elseif markFrom then
			print(string.format("[First five] %s: %.0f s", what, os.clock() - markFrom))
		end
	end
	-- a new player's first screen: the free pack, or the club if that's been opened already
	function screens.firstScreen(state)
		return (state.packs or 0) > 0 and (tonumber(state.clubStep) or 1) <= 1 and "WELCOME" or "NEWCLUB"
	end
	-- WELCOME, BOSS! One big pack and one button.
	screens.WELCOME = function()
		local th, bh = PHONE and 40 or 70, PHONE and 56 or 78
		local bw = math.min(CW - 32, PHONE and 380 or 560)
		text(content, "WELCOME, BOSS!", 0, PHONE and 4 or 18, CW, th, PHONE and 30 or 52, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Name = "WelcomeTitle"
		text(content, "Your first players are in here.", 0, (PHONE and 4 or 18) + th, CW, PHONE and 24 or 36, PHONE and 17 or 26, THEME.text, Enum.Font.GothamBold,
			Enum.TextXAlignment.Center).Name = "WelcomeLine"
		local by = CH - bh - (PHONE and 10 or 30)
		local top = (PHONE and 4 or 18) + th + (PHONE and 26 or 42)
		local function open()
			if locked then return end
			show("OPENING")
			-- (leaving now and coming back goes on with the club)
		end
		local art = picture(content, TIER_LOOK.normal.art, 24, top, CW - 48, by - top - 8, "WelcomePack")
		if art and not GuiService.ReducedMotionEnabled then -- it breathes, slowly
			local sc = Instance.new("UIScale")
			sc.Parent = art
			art.AnchorPoint = Vector2.new(0.5, 0.5) -- from its middle (it slid right and down over the button)
			art.Position = UDim2.fromOffset(math.floor(CW / 2), top + math.floor((by - top - 8) / 2))
			TweenService:Create(sc, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.05 }):Play()
		end
		if not PHONE and Data.art("club-ready") ~= "" then -- the gates are open: beside the pack
			local cw = math.floor(math.min(CW * 0.32, (by - top) * 4 / 3))
			picture(content, Data.art("club-ready"), 24, by - 16 - math.floor(cw * 0.75), cw, math.floor(cw * 0.75), "WelcomePicture")
		end
		local tap = Instance.new("TextButton") -- the pack itself opens it too
		tap.Name = "WelcomeTap"
		tap.BackgroundTransparency = 1
		tap.Text = ""
		tap.Position = UDim2.fromOffset(math.floor(CW * 0.25), top)
		tap.Size = UDim2.fromOffset(math.floor(CW * 0.5), by - top - 8)
		tap.ZIndex = 5
		tap.Parent = content
		tap.Activated:Connect(open)
		local go = btn(content, "OPEN YOUR FIRST PACK", math.floor((CW - bw) / 2), by, bw, bh, THEME.accent, PHONE and 22 or 32, THEME.header)
		go.Name = "OpenPack"
		go.Activated:Connect(open)
	end

	-- YOUR CLUB on one screen: the name filled in, ready-made kits eight at a time (Data.STARTER_KITS), PLAY. MAKE MY OWN KIT has every
	-- free colour and every pattern; the badge and the ground stay as they start (MY CLUB changes everything, any time).
	local function wears(home, k)
		return home.shirt == k[1] and home.trim == k[2] and home.shorts == k[3] and home.pattern == k[4]
	end
	-- GPT's dressing room behind the player (the Kit Designer's picture)
	local function dressingRoom(parent, w, h)
		parent.ClipsDescendants = true
		local room = picture(parent, "rbxassetid://104309081151528", 0, 0, w, h, "WizardRoom")
		if room then
			room.ScaleType = Enum.ScaleType.Crop
			corner(room, 10)
		end
	end
	local function quickClub()
		local w, t = wiz, wiz.draft
		local pad, gap = PHONE and 8 or 24, PHONE and 6 or 14
		local tap = PHONE and math.min(60, math.max(44, math.ceil(44 / math.max(fit.Scale, 0.01)))) or 64
		title(content, "YOUR CLUB")
		local ask1 = text(content, w.message or "Name it, pick a kit, play! Change anything later: EDIT CLUB.", pad, PHONE and 30 or 52, CW - pad * 2, PHONE and 24 or 36, PHONE and 16 or 26,
			w.message and THEME.accent or THEME.text, Enum.Font.GothamBold)
		ask1.Name = "WizardMessage"
		if not PHONE and Data.art("name-club") ~= "" then
			picture(content, Data.art("name-club"), CW - 140, 4, 120, 90, "NameClubPicture")
			ask1.Size = UDim2.fromOffset(CW - pad * 2 - 130, 36)
		end
		local y0 = PHONE and 58 or 98
		local footY = CH - tap - (PHONE and 6 or 18)
		local bodyH = footY - gap - y0
		local pw = PHONE and math.floor(CW * 0.3) or 400
		local preview = box(content, pad, y0, pw, bodyH, THEME.panel, "WizardPreview")
		corner(preview, 10)
		dressingRoom(preview, pw, bodyH)
		local view = Instance.new("ViewportFrame")
		view.Name = "WizardKit"
		view.ZIndex = preview.ZIndex + 2
		view.Size = UDim2.fromOffset(pw, bodyH)
		view.BackgroundTransparency = 1
		view.Parent = preview
		local strip = Data.strip(t, "home")
		local cam, focus, distance = CardPlayer.mount(view, meEntry or { key = "Kit Preview", player = { pos = "MID", look = "brown hair" }, club = { kit = strip } },
			{ kit = strip, keeper = false, pose = "stand", ball = false, orbit = true, crest = Badge.rects(t, 14), crestSamples = 14 })
		if cam and not GuiService.ReducedMotionEnabled then
			kitOrbit = { camera = cam, focus = focus, distance = distance, start = os.clock(), sway = true }
		end
		local x = pad + pw + gap
		local rw = CW - x - pad
		local ideaW = PHONE and 118 or 190
		local nameBox = Instance.new("TextBox")
		nameBox.Name = "WizardNameInput"
		nameBox.Position = UDim2.fromOffset(x, y0)
		nameBox.Size = UDim2.fromOffset(rw - ideaW - gap, tap)
		nameBox.BackgroundColor3 = THEME.panel2
		nameBox.TextColor3 = THEME.text
		nameBox.PlaceholderText = "Type your club's name"
		nameBox.PlaceholderColor3 = THEME.dim
		nameBox.Font = Enum.Font.GothamBold
		nameBox.TextSize = PHONE and 18 or 26
		nameBox.ClearTextOnFocus = false
		nameBox.TextTruncate = Enum.TextTruncate.AtEnd
		nameBox.Text = w.nameText or manager.clubName or ""
		nameBox.Parent = content
		corner(nameBox, 6)
		local inset = Instance.new("UIPadding") -- the name stands clear of the edge
		inset.PaddingLeft, inset.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
		inset.Parent = nameBox
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Color = THEME.accent
		edge.Thickness = 2
		edge.Parent = nameBox
		nameBox:GetPropertyChangedSignal("Text"):Connect(function()
			if #nameBox.Text > 24 then nameBox.Text = nameBox.Text:sub(1, 24) end
			w.nameText = nameBox.Text
		end)
		local another = btn(content, "NEW IDEA", x + rw - ideaW, y0, ideaW, tap, THEME.panel2, PHONE and 15 or 20)
		another.Name = "WizardIdea"
		another.Activated:Connect(function()
			if locked or w.busy then return end
			local list = ideas(t)
			w.idea = (w.idea or 0) % #list + 1
			w.nameText = list[w.idea]
			nameBox.Text = list[w.idea]
		end)
		-- the kits: a wee shirt each, in two rows (one row if a phone is too short)
		local ky = y0 + tap + gap
		local room = bodyH - tap - gap
		local rows = (room - gap) / 2 >= 44 and 2 or 1
		local cols = 8 / rows
		local pages = math.ceil(#Data.STARTER_KITS / 8)
		local page = math.clamp(w.kitPage or 1, 1, pages)
		local kw, kh = math.floor((rw - gap * (cols - 1)) / cols), math.floor((room - gap * (rows - 1)) / rows)
		for i = 1, 8 do
			local k = Data.STARTER_KITS[(page - 1) * 8 + i]
			local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
			local on = wears(t.kits.home, k)
			local b = Instance.new("TextButton")
			b.Name = "KitPick" .. i
			b.Text = ""
			b.AutoButtonColor = true
			b.BorderSizePixel = 0
			b.BackgroundColor3 = Color3.fromRGB(84, 98, 134) -- (light enough for navy shorts)
			b.Position = UDim2.fromOffset(x + col * (kw + gap), ky + row * (kh + gap))
			b.Size = UDim2.fromOffset(kw, kh)
			b.Parent = content
			corner(b, 8)
			-- the real strip, in 3D (a picture only: it never takes the tap)
			local wear = { kits = { home = { shirt = k[1], sleeves = k[1], socks = k[1], trim = k[2], shorts = k[3], pattern = k[4],
				collar = t.kits.home.collar, sponsor = 1 } } }
			local strip3 = Instance.new("ViewportFrame")
			strip3.Name = "KitView"
			strip3.Active = false
			strip3.BackgroundTransparency = 1
			strip3.Position = UDim2.fromOffset(2, 2)
			strip3.Size = UDim2.new(1, -4, 1, -4)
			strip3.ZIndex = b.ZIndex + 1
			strip3.Parent = b
			CardPlayer.kit(strip3, Data.strip(wear, "home"))
			if on then
				local ring = Instance.new("UIStroke")
				ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				ring.Color = THEME.accent
				ring.Thickness = PHONE and 3 or 5
				ring.Parent = b
			end
			b.Activated:Connect(function()
				if locked or w.busy then return end
				local h = t.kits.home
				h.shirt, h.sleeves, h.socks, h.trim, h.shorts, h.pattern = k[1], k[1], k[1], k[2], k[3], k[4]
				w.message = nil
				show("NEWCLUB")
			end)
		end
		-- along the bottom: your own kit, the next eight ready-made ones (small), PLAY (big)
		local moreW = PHONE and 170 or 300
		local more = btn(content, "MAKE MY OWN KIT", pad, footY, moreW, tap, THEME.panel2, PHONE and 14 or 20)
		more.Name = "WizardMore"
		more.Activated:Connect(function()
			if locked or w.busy then return end
			w.message = nil
			w.step = 3
			show("NEWCLUB")
		end)
		local kitsW = PHONE and 130 or 220
		local nextKits = btn(content, "MORE KITS  >", pad + moreW + gap, footY, kitsW, tap, THEME.panel2, PHONE and 14 or 20)
		nextKits.Name = "WizardKits"
		nextKits.Activated:Connect(function()
			if locked or w.busy then return end
			w.kitPage = page % pages + 1 -- (round again after the last)
			w.message = nil
			show("NEWCLUB")
		end)
		local play = btn(content, "PLAY!", pad + moreW + kitsW + gap * 2, footY, CW - pad * 2 - moreW - kitsW - gap * 2, tap, THEME.accent, PHONE and 24 or 34, THEME.header)
		play.Name = "WizardNext"
		play.Activated:Connect(function()
			if locked or w.busy then return end
			w.busy = true
			play.Text = "OUT YOU GO, LADS..."
			local ok, err = pcall(w.finish)
			w.busy = false
			if not ok then
				warn("[CreateClub] " .. tostring(err))
				if currentScreen == "NEWCLUB" then
					w.message = "That didn't work. Try again."
					show("NEWCLUB")
				end
			end
		end)
	end
	-- PLAY: the name, the kit, done, then kick off. Refused = back on the screen, saying why.
	local function finishClub()
		local w = wiz
		local typed = trim(w.nameText or manager.clubName or "")
		if typed == "" then typed = manager.clubName end -- nothing typed: the name you started with
		if typed ~= manager.clubName then
			local r = ask("clubName", typed)
			if not r.applied then
				w.message = r.message
				w.step = 1
				show("NEWCLUB")
				return
			end
			task.wait(0.3) -- the server takes one request at a time
		end
		w.nameText = nil
		fixClashes(w.draft)
		if not saveDesign("kitStyle") then show("NEWCLUB") return end
		task.wait(0.3)
		local r = ask("clubSetup", "done")
		if not r.applied then
			w.message = r.message or "That didn't save. Try again."
			show("NEWCLUB")
			return
		end
		carryOn()
	end

	screens.NEWCLUB = function()
		if not wiz then
			wiz = { step = 1, draft = Data.style(manager.style), finish = finishClub }
		end
		if wiz.step == 1 then quickClub() return end -- the one-screen club; the rest below is MAKE MY OWN KIT
		local w, t = wiz, wiz.draft
		local pad = PHONE and 8 or 24
		local gap = PHONE and 6 or 12
		local tap = PHONE and math.min(64, math.max(44, math.ceil(44 / math.max(fit.Scale, 0.01)))) or 54

		title(content, "YOUR CLUB")
		local headY = PHONE and 36 or 58
		local question = text(content, w.message or "", pad, headY, CW - pad * 2, PHONE and 26 or 38, PHONE and 18 or 28, w.message and THEME.accent or THEME.text, Enum.Font.GothamBlack)
		question.Name = "WizardQuestion"

		local bodyY = headY + (PHONE and 30 or 46)
		local footY = CH - tap - (PHONE and 6 or 18)
		local bodyH = footY - gap - bodyY

		-- the buttons along the bottom
		local function footButton(caption, x, bw, name, go, bg, ink)
			local b = btn(content, caption, x, footY, bw, tap, bg or THEME.panel2, PHONE and 16 or 20, ink or THEME.text)
			b.Name = name
			b.Activated:Connect(function()
				if locked or w.busy then return end
				w.busy = true
				local ok, err = pcall(go)
				w.busy = false
				if not ok then
					warn("[CreateClub] " .. tostring(err))
				end
			end)
			return b
		end
		local nextW = PHONE and 190 or 280
		local sideW = PHONE and 130 or 200
		footButton("BACK", pad, sideW, "WizardBack", function()
			w.message = nil
			w.step = 1 -- (the kit picked here is kept)
			show("NEWCLUB")
		end)
		footButton("PLAY!", CW - pad - nextW, nextW, "WizardNext", finishClub, THEME.accent, THEME.header)

		-- left: a live preview; right: the choices
		local previewW = PHONE and math.floor(CW * 0.3) or 430
		local preview = box(content, pad, bodyY, previewW, bodyH, THEME.panel, "WizardPreview")
		corner(preview, 10)
		local cx = pad + previewW + gap
		local cw = CW - cx - pad
		local pane = Instance.new("ScrollingFrame")
		pane.Name = "WizardChoices"
		pane.Position = UDim2.fromOffset(cx, bodyY + tap + gap)
		pane.Size = UDim2.fromOffset(cw, bodyH - tap - gap)
		pane.BackgroundTransparency = 1
		pane.BorderSizePixel = 0
		pane.ScrollBarThickness = 6
		pane.ScrollingDirection = Enum.ScrollingDirection.Y
		pane.Parent = content
		local listW = cw - 10
		local y = 0

		local function kitView(parent, x, yy, vw, vh)
			local view = Instance.new("ViewportFrame")
			view.Name = "WizardKit"
			view.Position = UDim2.fromOffset(x, yy)
			view.Size = UDim2.fromOffset(vw, vh)
			view.BackgroundTransparency = 1
			view.Parent = parent
			local strip = Data.strip(t, "home")
			local who = meEntry or { key = "Kit Preview", player = { pos = "MID", look = "brown hair" }, club = { kit = strip } }
			local cam, focus, distance = CardPlayer.mount(view, who,
				{ kit = strip, keeper = false, pose = "stand", ball = false, orbit = true, crest = Badge.rects(t, 14), crestSamples = 14 })
			if cam and not GuiService.ReducedMotionEnabled then
				kitOrbit = { camera = cam, focus = focus, distance = distance, start = os.clock(), sway = true }
			end
			return view
		end
		-- MAKE MY OWN KIT (27 Dec): a button for each part of the kit, its colours as big swatches, the patterns as pictures
		dressingRoom(preview, previewW, bodyH)
		kitView(preview, 0, 0, previewW, bodyH)
		local k = t.kits.home
		local part = w.part or "shirt"
		local parts = { { "WizardShirt", "SHIRT", "shirt" }, { "WizardTrim", "TRIM", "trim" }, { "WizardShorts", "SHORTS", "shorts" },
			{ "WizardSleeves", "SLEEVES", "sleeves" }, { "WizardSocks", "SOCKS", "socks" }, { "WizardPattern", "PATTERN", "pattern" } }
		local tabW = math.floor((cw - gap * (#parts - 1)) / #parts)
		for i, p in ipairs(parts) do
			local on = p[3] == part
			local b = btn(content, p[2], cx + (i - 1) * (tabW + gap), bodyY, tabW, tap, on and THEME.accent or THEME.panel2, PHONE and 13 or 18, on and THEME.header or THEME.text)
			b.Name = p[1]
			if p[3] ~= "pattern" then screens.kitTabColour(b, k[p[3]]) end
			b.Activated:Connect(function()
				if locked or w.busy then return end
				w.part, w.page, w.scroll, w.message = p[3], nil, nil, nil
				show("NEWCLUB")
			end)
		end
		local paneH = bodyH - tap - gap
		if part == "pattern" then
			local page = math.clamp(w.page or screens.kitPatternPage(k.pattern), 1, #Data.KIT_PATTERN_GROUPS)
			if not w.message then question.Text = screens.kitPatternWords(k, page) end
			local tall = math.max(94, paneH - 8)
			screens.kitPatterns(pane, 4, 4, listW - 4, tall, k, "home", page, function(id)
				if w.busy then return end
				k.pattern, w.message = id, nil
				show("NEWCLUB")
			end, function(to)
				if w.busy then return end
				w.page, w.message = to, nil
				show("NEWCLUB")
			end)
			y = tall + 8
		else
			if not w.message then question.Text = "Pick a colour: " .. Data.kitColours[k[part]] end
			y = 8 + screens.kitSwatches(pane, 4, 4, listW - 4, paneH - 8, Data.FREE_KIT_LIST, k[part], function(id)
				if w.busy then return end
				local was = k[part]
				k[part], w.message, w.scroll = id, nil, pane.CanvasPosition.Y
				if part == "shirt" then -- sleeves and socks go with the shirt until you give them their own colour
					if k.sleeves == was then k.sleeves = id end
					if k.socks == was then k.socks = id end
				end
				show("NEWCLUB")
			end)
		end
		pane.CanvasSize = UDim2.fromOffset(0, y)
		pane.CanvasPosition = Vector2.new(0, w.scroll or 0) -- (a small phone: stay where you were in the colours)
	end
end)()

------------------------------------------------------------
-- HOW TO PLAY: a short guided tour for first-timers (branch tutorial).
-- Speech cards with NEXT and SKIP TUTORIAL; a bouncing arrow and a glow point at
-- the real button, found by name on the screen that's showing and placed from its
-- AbsolutePosition, so it works on the computer board and the phone board alike.
-- The tour sits in app (ZIndexBehavior Sibling) above the header, menu and screens;
-- only the card takes taps, so the real buttons under the arrow still work.
-- A step whose screen or button isn't there is skipped. Hidden during a match or
-- while a pack opens, and picks up again after. Finished or skipped = saved
-- (ClubAction "tutorialDone"), so it only comes up by itself once.
------------------------------------------------------------
startTutorial = (function()
	local INK = Color3.fromRGB(16, 30, 78) -- navy writing on the bright card
	local GLOW = Color3.fromRGB(255, 226, 60)
	local running, offered = false, false
	local layer, card, arrow, conn
	local glows = {}
	local stepIndex, pressed, doneShown = 0, false, false
	local showStep -- below

	local function free()
		return not locked and currentScreen ~= "MATCH" and currentScreen ~= "OPENING"
	end
	local function goTo(name)
		if name and free() and currentScreen ~= name then
			show(name)
		end
	end
	local function named(root, name, check)
		if not root then
			return nil
		end
		for _, d in ipairs(root:GetDescendants()) do
			if d.Name == name and (not check or check(d)) then
				return d
			end
		end
		return nil
	end

	-- Fast to the fun (Mark, 20 Dec: "as appealing to play as possible"): the club is already made
	-- in CREATE YOUR CLUB, so the tour goes straight to a pack and a match, and the rest comes after.
	-- art = the league picture for that card (01-08 drawn for the old order, so each keeps its own).
	local ART = {
		"rbxassetid://108607103869841", "rbxassetid://82165597032001", "rbxassetid://113955000951986",
		"rbxassetid://107288977162473", "rbxassetid://71788029825293", "rbxassetid://137008138374435",
		"rbxassetid://93437122508167", "rbxassetid://71556030620358",
	}
	local STEPS = {
		{
			screen = "PACKS",
			art = ART[2],
			title = "WELCOME, BOSS!",
			body = function()
				return packs > 0 and "Open your free pack!" or "You get free packs just for playing."
			end,
			targets = function()
				return { packs > 0 and named(content, "OpenPack") or nil }
			end,
			press = "OPENING",
			doneTitle = "BRILLIANT!",
			doneBody = "Now play your first league match!",
		},
		{
			-- 22 Dec: the first match is the next LEAGUE fixture (it was the top friendly, which pays gate money only and
			-- no XP, points or missions). A new club's first one is at home to one of the weakest clubs.
			screen = "CLUB",
			art = ART[4],
			title = "YOUR FIRST LEAGUE MATCH",
			body = "Tap here to kick off! Win to climb the table.",
			targets = function()
				for _, f in ipairs(manager.fixtures or {}) do
					if f.next then return { named(content, "PlayNextFixture") } end
				end
				return {} -- season over (HELP pressed later on): that button would start a new season, so skip this card
			end,
			needed = true,
			press = "MATCH",
		},
		{
			screen = "CLUB",
			art = ART[5],
			title = "COINS AND LEVELS",
			body = "League matches earn coins and XP. Coins buy packs!",
			targets = function()
				return { statusLabel }
			end,
		},
		-- (QUICKER START, Mark 21 Dec: the YOUR TEAM, MY CLUB and CUPS cards are gone; those screens explain themselves)
		{
			screen = "CLUB",
			art = ART[8],
			title = "HAVE FUN!",
			body = "That's it! ❓ HELP shows this again.",
			targets = function()
				return { named(content, "HowToPlay") }
			end,
			last = true,
		},
	}

	-- where a button is on the board (board units, so the phone's bigger scale is undone)
	local function rectOf(o)
		local s = fit.Scale > 0 and fit.Scale or 1
		local origin = layer.AbsolutePosition
		local x, y = (o.AbsolutePosition.X - origin.X) / s, (o.AbsolutePosition.Y - origin.Y) / s
		local w, h = o.AbsoluteSize.X / s, o.AbsoluteSize.Y / s
		-- a long right-aligned line (the coins in the header): just the words
		if o:IsA("TextLabel") and o.TextXAlignment == Enum.TextXAlignment.Right then
			local tw = math.min(w, o.TextBounds.X / s + 16)
			x, w = x + w - tw, tw
		end
		return x, y, w, h
	end
	local function onShow(o)
		if not o or not o.Parent or not o:IsDescendantOf(app) or o.AbsoluteSize.X < 1 then
			return false
		end
		local p = o
		while p and p ~= app do
			if p:IsA("GuiObject") and not p.Visible then
				return false
			end
			p = p.Parent
		end
		return true
	end
	local cache, cachedAt, cachedStep = {}, 0, nil
	local function liveTargets(step, fresh)
		-- looked up twice a second, not every frame (the Play Match list is long)
		if not fresh and cachedStep == step and os.clock() - cachedAt < 0.5 then
			local good = true
			for _, o in ipairs(cache) do
				if not onShow(o) then
					good = false
				end
			end
			if good then
				return cache
			end
		end
		local list = {}
		cache, cachedAt, cachedStep = list, os.clock(), step
		if step and step.targets and not doneShown then
			local ok, found = pcall(step.targets)
			if ok and type(found) == "table" then
				for i = 1, 4 do
					if onShow(found[i]) then
						table.insert(list, found[i])
					end
				end
			end
		end
		return list
	end

	local function finish()
		running = false
		if conn then
			conn:Disconnect()
			conn = nil
		end
		if layer then
			layer:Destroy()
			layer, card, arrow = nil, nil, nil
		end
		glows = {}
		if not manager.tutorialDone then
			manager.tutorialDone = true
			task.spawn(function()
				for _ = 1, 3 do
					local ok, r = pcall(function()
						return remotes.ClubAction:InvokeServer("tutorialDone", true)
					end)
					if ok and r then
						return
					end
					task.wait(1)
				end
			end)
		end
	end

	-- the speech card: bright, the FCG logo, big writing, NEXT and SKIP TUTORIAL
	local function makeCard(heading, words, last)
		if card then
			card:Destroy()
		end
		local W, H = PHONE and math.min(APP_W - 16, 560) or 640, PHONE and 150 or 224
		card = Instance.new("Frame")
		card.Name = "TutorialCard"
		card.Size = UDim2.fromOffset(W, H)
		card.BackgroundColor3 = Color3.fromRGB(255, 214, 40)
		card.BorderSizePixel = 0
		card.Active = true -- taps on the card stay on the card
		card.ZIndex = 3
		card.Parent = layer
		corner(card, PHONE and 14 or 18)
		local shade = Instance.new("UIGradient")
		shade.Color = ColorSequence.new(Color3.fromRGB(255, 240, 130), Color3.fromRGB(255, 176, 30))
		shade.Rotation = 90
		shade.Parent = card
		local rim = Instance.new("UIStroke")
		rim.Color = INK
		rim.Thickness = PHONE and 3 or 4
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Parent = card
		local logoS = PHONE and 58 or 92
		local left = 12
		-- league art: this card's own picture (01-08, one per speech card) where the logo was;
		-- the words, highlights and buttons stay live
		local stepArt = STEPS[stepIndex] and STEPS[stepIndex].art
		if stepArt then
			logoS = PHONE and 62 or 110
			local pic = Instance.new("ImageLabel")
			pic.Name = "TutorialPicture"
			pic.BackgroundTransparency = 1
			pic.Image = stepArt
			pic.ScaleType = Enum.ScaleType.Fit
			pic.Position = UDim2.fromOffset(8, 8)
			pic.Size = UDim2.fromOffset(logoS, logoS)
			pic.Parent = card
			left = logoS + 18
		elseif LOGO_IMAGE ~= "" then
			local logo = Instance.new("ImageLabel")
			logo.Name = "TutorialLogo"
			logo.BackgroundTransparency = 1
			logo.Image = LOGO_IMAGE
			logo.ScaleType = Enum.ScaleType.Fit
			logo.Position = UDim2.fromOffset(10, 10)
			logo.Size = UDim2.fromOffset(logoS, logoS)
			logo.Parent = card
			left = logoS + 22
		end
		local count = text(card, doneShown and "✓" or string.format("%d / %d", stepIndex, #STEPS), -- the BRILLIANT! card: a tick, not 1 / 4 again
			 W - 84, 6, 72, 24, PHONE and 13 or 15, INK, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		count.Name = "TutorialCount"
		local titleH = PHONE and 30 or 44
		local head = text(card, heading, left, PHONE and 4 or 8, W - left - 90, titleH, PHONE and 22 or 32, INK, Enum.Font.GothamBlack)
		head.Name = "TutorialTitle"
		head.TextWrapped = false
		local bh = PHONE and 38 or 50
		local bodyY = (PHONE and 4 or 8) + titleH
		local body = text(card, words, left, bodyY, W - left - 14, H - bodyY - bh - (PHONE and 12 or 18), PHONE and 16 or 21, INK, Enum.Font.GothamBold)
		body.Name = "TutorialText"
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextScaled = true -- long lines shrink a little rather than spill
		local sizer = Instance.new("UITextSizeConstraint")
		sizer.MaxTextSize = PHONE and 16 or 21
		sizer.MinTextSize = 11
		sizer.Parent = body
		local by = H - bh - (PHONE and 6 or 12)
		local nextB = btn(card, last and "LET'S PLAY!" or "NEXT ▶", W - (PHONE and 150 or 200) - 12, by, PHONE and 150 or 200, bh,
			Color3.fromRGB(34, 160, 72), PHONE and 18 or 22, Color3.new(1, 1, 1))
		nextB.Name = "TutorialNext"
		nextB.Font = Enum.Font.GothamBlack
		local nextRim = Instance.new("UIStroke")
		nextRim.Color = INK
		nextRim.Thickness = 2
		nextRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		nextRim.Parent = nextB
		nextB.Activated:Connect(function()
			if last then
				finish()
			else
				showStep(stepIndex + 1)
			end
		end)
		if not last then
			local skipB = btn(card, "SKIP TUTORIAL", 12, by, PHONE and 150 or 190, bh, THEME.panel2, PHONE and 14 or 16)
			skipB.Name = "TutorialSkip"
			skipB.Activated:Connect(finish)
		end
		-- a small pop as it arrives (not with reduced motion)
		if not GuiService.ReducedMotionEnabled then
			local pop = Instance.new("UIScale")
			pop.Scale = 0.9
			pop.Parent = card
			TweenService:Create(pop, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
	end

	local function glowFor(i)
		local g = glows[i]
		if not g then
			g = Instance.new("Frame")
			g.Name = "TutorialGlow"
			g.BackgroundTransparency = 1
			g.Active = false
			g.ZIndex = 1
			g.Parent = layer
			corner(g, 10)
			local ring = Instance.new("UIStroke")
			ring.Color = GLOW
			ring.Thickness = 4
			ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ring.Parent = g
			glows[i] = g
		end
		return g
	end

	-- every frame: follow the buttons (screens redraw, the board resizes), bob the arrow,
	-- and keep out of the way of a match or a pack opening
	local function tick()
		if not running or not layer then
			return
		end
		local step = STEPS[stepIndex]
		if step and step.press and currentScreen == step.press then
			pressed = true -- they really pressed it: open a pack, kick off
		end
		local busy = not free()
		layer.Visible = not busy
		if busy then
			return
		end
		if pressed then
			pressed = false
			if step.doneTitle then
				doneShown = true
				cachedStep = nil
				makeCard(step.doneTitle, step.doneBody, false)
			else
				showStep(stepIndex + 1)
				return
			end
		end
		if not card then
			return
		end
		local calm = GuiService.ReducedMotionEnabled
		local t = os.clock()
		local list = liveTargets(step)
		local W, H = card.Size.X.Offset, card.Size.Y.Offset
		local areaX = sidebar.Visible and SIDE_W or 0
		local cardX = math.floor(areaX + (APP_W - areaX - W) / 2)
		local topY, lowY = HEAD_H + 6, APP_H - H - 8
		local cardY = math.floor((APP_H - H) / 2)
		local first = list[1]
		local fx, fy, fw, fh
		if first then
			fx, fy, fw, fh = rectOf(first)
			-- the card goes above or below, whichever covers less of the button
			local function cover(y)
				return math.max(0, math.min(y + H, fy + fh) - math.max(y, fy))
			end
			local a, b = cover(topY), cover(lowY)
			cardY = (a < b or (a == b and fy + fh / 2 > APP_H / 2)) and topY or lowY
		end
		card.Position = UDim2.fromOffset(cardX, cardY)
		-- a soft glow round each button: a slow pulse, steady with reduced motion
		for i = 1, 4 do
			local o = list[i]
			local g = (o or glows[i]) and glowFor(i)
			if g then
				g.Visible = o ~= nil
				if o then
					local x, y, w, h = rectOf(o)
					g.Position = UDim2.fromOffset(x - 5, y - 5)
					g.Size = UDim2.fromOffset(w + 10, h + 10)
					local ring = g:FindFirstChildOfClass("UIStroke")
					if ring then
						ring.Transparency = calm and 0 or 0.15 + 0.3 * (0.5 + 0.5 * math.sin(t * 3))
					end
				end
			end
		end
		-- the arrow points at the first one, bobbing gently (about once a second)
		arrow.Visible = first ~= nil
		if first then
			local bob = calm and 0 or math.abs(math.sin(t * 3)) * 10
			local S = PHONE and 44 or 60
			local cx, cy = fx + fw / 2, fy + fh / 2
			-- a list row under the header (not the coins line in it, and not a side-menu button: those get the arrow
			-- on their right, below; 21 Dec: HELP had the arrow sitting on its word)
			local inSide = sidebar.Visible and fx + fw <= SIDE_W + 2
			-- a big panel (PLAY's next fixture) counts as a row too: from the left, and bigger (22 Dec: the small arrow
			-- under it sat on the yellow tile below and was easy to miss)
			local big = not PHONE and fh > S * 2 and fy > HEAD_H and not inSide
			if big and fx - 96 >= areaX then S = 90 else big = false end
			local row = big or fw > fh * 3 and fy > HEAD_H and not inSide
			if row and fx - S - 6 >= areaX then
				-- a wide row (the PLAY list): point at it from the left, so the arrow can't sit on the next row
				arrow.Text = "▶"
				arrow.Position = UDim2.fromOffset(fx - S - 4 - bob, cy - S / 2)
			elseif row then
				-- no room on the left (phone): inside the row, in the gap after the club's name, pointing at it
				arrow.Text = "◀"
				arrow.Position = UDim2.fromOffset(fx + fw * 0.36 + bob, cy - S / 2)
			elseif sidebar.Visible and fx + fw <= SIDE_W + 2 then
				arrow.Text = "◀"
				arrow.Position = UDim2.fromOffset(fx + fw + 4 + bob, cy - S / 2)
			elseif cardY > fy and fy + fh + S + 4 <= cardY then
				arrow.Text = "▲" -- card below: the arrow sits between them
				arrow.Position = UDim2.fromOffset(cx - S / 2, fy + fh + 2 + bob)
			elseif cardY <= fy and cardY + H > fy and fx - S - 14 >= areaX then
				arrow.Text = "▶" -- the speech card covers the top of a tall button (phones): point at the part that shows
				arrow.Position = UDim2.fromOffset(fx - S - 4 - bob, (math.min(cardY + H, fy + fh) + fy + fh) / 2 - S / 2)
			elseif fy - S - 4 >= 0 then
				arrow.Text = "▼"
				arrow.Position = UDim2.fromOffset(cx - S / 2, fy - S - 2 - bob)
			else
				arrow.Text = "▲"
				arrow.Position = UDim2.fromOffset(cx - S / 2, fy + fh + 2 + bob)
			end
			arrow.Size = UDim2.fromOffset(S, S)
			arrow.TextSize = S
		end
	end

	showStep = function(i)
		local step = STEPS[i]
		if not step then
			finish()
			return
		end
		stepIndex, pressed, doneShown = i, false, false
		goTo(step.screen)
		-- never stuck: no screen or no button for this step = on to the next one
		if step.needed and (currentScreen ~= step.screen or #liveTargets(step, true) == 0) then
			showStep(i + 1)
			return
		end
		local words = type(step.body) == "function" and step.body() or step.body
		makeCard(step.title, words, step.last)
		tick()
	end

	local function begin(auto)
		if running then
			return
		end
		running = true
		setWindowOpen(true)
		layer = Instance.new("Frame")
		layer.Name = "Tutorial"
		layer.Size = UDim2.fromScale(1, 1)
		layer.BackgroundTransparency = 1
		layer.Active = false
		layer.ZIndex = 100 -- over the header, menu and screens (app's children stack by ZIndex)
		layer.Parent = app
		arrow = text(layer, "▼", 0, 0, 60, 60, 60, GLOW, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		arrow.Name = "TutorialArrow"
		arrow.ZIndex = 2
		arrow.Visible = false
		local edge = Instance.new("UIStroke")
		edge.Color = INK
		edge.Thickness = 3
		edge.Parent = arrow
		conn = RunService.RenderStepped:Connect(tick)
		-- (by itself, with the first pack opened before the club was made: on to the first match)
		showStep(auto and packs <= 0 and 2 or 1)
	end

	-- auto = true: the first time in, once the daily streak card and any match are out of the way
	return function(auto)
		if running then
			return
		end
		if not auto then
			begin()
			return
		end
		if offered then
			return
		end
		offered = true
		task.spawn(function()
			task.wait(2)
			while true do
				local notes = playerGui:FindFirstChild("Notices")
				if free() and not (notes and notes:FindFirstChild("StreakCard")) then
					break
				end
				task.wait(0.5)
			end
			task.wait(0.5)
			if not manager.tutorialDone and not running then
				begin(true)
			end
		end)
	end
end)()

------------------------------------------------------------
-- MARKET: one place with two tabs.
--  BUY: your own transfer list, 12 players for coins at a fixed price each (Data.MARKET_PRICES),
--       a new list every 6 hours (UTC). Coins only: no Robux anywhere in here.
--  TRADE & SELL: the old TRADES screen (swap a spare with another manager on the server) plus
--       selling spares for coins (same server code as the sticker book's SELL buttons).
-- The server checks everything (ClubAction "market", "marketBuy", "marketRefresh", "post",
-- "request", "accept", "cancel", "sell", "sellall"); every answer carries the list again.
------------------------------------------------------------
local marketTab = "BUY"
-- NEW SIGNING (GPT's matchday show card, 1024 x 576): his card and name for 3 seconds after you buy him; a tap clears it
screens.newSigning = function(e)
	local k = math.min((CW - 40) / 1024, (CH - 30) / 576, 0.85)
	local b = Instance.new("ImageButton")
	b.Name = "NewSigning"
	b.AutoButtonColor = false
	b.BackgroundColor3 = THEME.header
	b.Image = "rbxassetid://140451347857230"
	b.Size = UDim2.fromOffset(math.floor(1024 * k), math.floor(576 * k))
	b.Position = UDim2.fromOffset(math.floor((CW - 1024 * k) / 2), math.floor((CH - 576 * k) / 2))
	b.ZIndex = 40
	b.Parent = content
	corner(b, 8)
	local card = makeCard(e, false, UDim2.fromOffset(math.floor(290 * k), math.floor(435 * k)))
	card.Position = UDim2.fromOffset(math.floor(44 * k), math.floor(70 * k))
	card.ZIndex = 41
	card.Parent = b
	local t = text(b, string.upper(e.player.name), math.floor(390 * k), math.floor(380 * k), math.floor(555 * k), math.floor(68 * k), 40, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	t.ZIndex, t.TextScaled = 41, true
	b.Activated:Connect(function() b:Destroy() end)
	task.delay(3, function() b:Destroy() end)
end
screens.MARKET = function(tab, response)
	marketTab = (tab == "TRADE" or tab == "BUY") and tab or marketTab
	if screens.placeMenu then screens.placeMenu() end -- (MARKET or SELL lit along the top)
	local r = response or action("market")
	local buying = marketTab == "BUY"
	title(content, PHONE and "MARKET" or "TRANSFER MARKET")
	-- the two tabs, top right
	local tabY, tabH = PHONE and 3 or 8, PHONE and not buying and 44 or PHONE and 30 or 36
	local function tabButton(caption, which, x, w)
		local on = marketTab == which
		local b = btn(content, caption, x, tabY, w, tabH, on and THEME.accent or THEME.panel2, PHONE and not buying and 16 or PHONE and 13 or 16, on and THEME.header or THEME.text)
		b.Name = "MarketTab" .. which
		b.Activated:Connect(function()
			if not locked and not on then show("MARKET", which, r) end
		end)
	end
	tabButton("BUY", "BUY", CW - (PHONE and 250 or 400), PHONE and 100 or 184)
	tabButton("TRADE & SELL", "TRADE", CW - (PHONE and 144 or 206), PHONE and 138 or 186)
	local message = r.message ~= nil and r.message ~= "" and r.message or nil

	if buying then
		local m = r.market
		local y0, rowH = PHONE and 38 or 52, PHONE and 28 or 36
		if not m then
			text(content, message or "The market isn't open just now. Try again in a moment.", PHONE and 8 or 24, y0, CW - 48, 40, PHONE and 14 or 17, THEME.dim, Enum.Font.GothamBold)
			return
		end
		-- the next list just turns up when it's due (no clock on the screen: Mark, 24 Dec, "I don't like the timer")
		local due = os.clock() + m.secondsLeft
		local clock = text(content, "PLAYERS FOR SALE", PHONE and 8 or 24, y0, PHONE and 220 or 360, rowH, PHONE and 14 or 17, THEME.accent, Enum.Font.GothamBold)
		clock.Name = "MarketTitle"
		local function tick()
			if clock.Parent == nil or currentScreen ~= "MARKET" or marketTab ~= "BUY" then return end
			local left = due - os.clock()
			if left <= 0 then
				if not locked then show("MARKET", "BUY") end
				return
			end
			task.delay(math.min(20, left + 0.5), tick)
		end
		tick()
		local refreshW = PHONE and 206 or 300
		local refresh = btn(content, m.canRefresh and ("REFRESH NOW  " .. m.refreshPrice .. " COINS") or "REFRESHED THIS TIME",
			CW - refreshW - (PHONE and 8 or 24), y0, refreshW, rowH, m.canRefresh and THEME.panel2 or THEME.rowB, PHONE and 13 or 15,
			m.canRefresh and THEME.text or THEME.dim)
		refresh.Name = "MarketRefresh"
		screens.btnIcon(refresh, "market", "refresh")
		refresh.Activated:Connect(function()
			if not locked and m.canRefresh then show("MARKET", "BUY", action("marketRefresh")) end
		end)
		local y1 = y0 + rowH + (PHONE and 2 or 4)
		local note = text(content, message or "Buy players for coins. Each one can be bought once a list. NEW = not in your book yet.",
			PHONE and 8 or 24, y1, CW - (PHONE and 16 or 48), PHONE and 20 or 26, PHONE and 12 or 15, message and THEME.draw or THEME.dim, Enum.Font.GothamBold)
		note.Name = "MarketNote"
		local y2 = y1 + (PHONE and 22 or 30)
		local gx = PHONE and 4 or 12
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "MarketList"
		scroll.Position = UDim2.fromOffset(gx, y2)
		scroll.Size = UDim2.fromOffset(CW - gx * 2, CH - y2 - 4)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.new()
		scroll.ScrollBarThickness = 8
		scroll.Parent = content
		local L = PHONE and { w = 112, h = 206, cw = 80, ch = 116, name = 16, club = 14, price = 16, buy = 26, s1 = 12, s2 = 11, s3 = 13 }
			or { w = 164, h = 262, cw = 112, ch = 162, name = 18, club = 16, price = 20, buy = 30, s1 = 14, s2 = 13, s3 = 15 }
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(L.w, L.h)
		grid.CellPadding = UDim2.fromOffset(PHONE and 6 or 10, PHONE and 8 or 12)
		grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll
		local waiting = {}
		avatarQueue = waiting
		for i, item in ipairs(m.items) do
			local e = Data.BY_KEY[item.key]
			if e then
				local holder = Instance.new("Frame")
				holder.Name = "MarketItem" .. i
				holder.BackgroundTransparency = 1
				holder.Size = UDim2.fromOffset(L.w, L.h) -- the grid sizes it too
				holder.LayoutOrder = i
				holder.Parent = scroll
				local card = makeCard(e, false, UDim2.fromOffset(L.cw, L.ch))
				card.Position = UDim2.fromOffset((L.w - L.cw) / 2, 0)
				card.Parent = holder
				local isNew = not item.owned and collection[item.key] == nil
				-- on the picture (at the top it hid the club's name)
				local tag = label(holder, isNew and "NEW" or "OWNED", UDim2.fromOffset(PHONE and 40 or 50, PHONE and 16 or 20),
					UDim2.fromOffset(math.floor((L.w + L.cw) / 2) - (PHONE and 34 or 42), math.floor(L.ch * 0.6)), isNew and THEME.header or THEME.text)
				tag.Name = "MarketBadge"
				tag.BackgroundTransparency = 0
				tag.BackgroundColor3 = isNew and Color3.fromRGB(60, 220, 200) or THEME.panel2
				tag.ZIndex = 9
				tag.Rotation = -4
				THEME.cardEdge(tag, 6, PHONE and 1 or 2)
				local y = L.ch + 2
				local nameT = text(holder, e.player.name, 0, y, L.w, L.name, L.s1, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
				nameT.TextWrapped = false
				nameT.TextTruncate = Enum.TextTruncate.AtEnd
				y += L.name
				local clubT = text(holder, e.club.name, 0, y, L.w, L.club, L.s2, THEME.text, Enum.Font.Gotham, Enum.TextXAlignment.Center)
				clubT.TextWrapped = false
				clubT.TextTruncate = Enum.TextTruncate.AtEnd
				y += L.club
				text(holder, string.rep("★", item.stars) .. "   " .. item.price .. " coins", 0, y, L.w, L.price, L.s3, THEME.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
				local afford = coins >= item.price
				local buy = btn(holder, item.sold and "SOLD" or ("BUY  " .. item.price), PHONE and 4 or 8, L.h - L.buy - 2, L.w - (PHONE and 8 or 16), L.buy,
					item.sold and THEME.rowB or (afford and THEME.accent or THEME.panel2), PHONE and 13 or 15,
					item.sold and THEME.dim or (afford and THEME.header or THEME.text))
				buy.Name = "MarketBuy"
				if not item.sold then
					screens.btnIcon(buy, "market", "sign")
				end
				if not item.sold then
					local slot, key = item.slot, item.key
					buy.Activated:Connect(function()
						if locked then return end
						local r = action("marketBuy", { slot = slot, key = key })
						show("MARKET", "BUY", r)
						if r and r.applied then screens.newSigning(e) end
					end)
				end
			end
		end
		avatarQueue = nil
		buildAsSeen(scroll, waiting)
		return
	end

	-- TRADE & SELL: swap a spare with someone on this server, or sell spares for coins
	r.board = r.board or {}
	local x0 = PHONE and 8 or 24
	local y0 = PHONE and 49 or 52
	local note = text(content, message or "Swap or sell your spares. You always keep one.",
		x0, y0, CW - x0 * 2, PHONE and 32 or 28, PHONE and 15 or 17, message and THEME.draw or THEME.accent, Enum.Font.GothamBold)
	note.Name = "MarketNote"
	local y1 = y0 + (PHONE and 34 or 36)
	local bh = PHONE and 46 or 40
	local function option2(caption, x, w, click, name)
		local b = btn(content, caption, x, y1, w, bh, THEME.panel2, PHONE and 15 or 16)
		b.Name = name
		b.Activated:Connect(function() if not locked then click() end end)
		return b
	end
	option2("REFRESH", x0, PHONE and 96 or 150, function() show("MARKET", "TRADE", action("list")) end, "TradeRefresh")
	option2("WITHDRAW", x0 + (PHONE and 100 or 160), PHONE and 104 or 150, function() show("MARKET", "TRADE", action("cancel")) end, "TradeWithdraw")
	screens.btnIcon(option2(PHONE and "SELL ALL" or "SELL ALL SPARES", x0 + (PHONE and 208 or 320), PHONE and 110 or 200, function() show("MARKET", "TRADE", action("sellall")) end, "SellAll"), "market", "spares")
	local function desc(k)
		local e = Data.BY_KEY[k]
		return e.player.name .. "  /  " .. (e.edition or e.club.name)
	end
	local offerX = x0 + (PHONE and 322 or 532)
	local offering = text(content, r.mine and ("Offering " .. desc(r.mine)) or "Press OFFER on a spare to swap it.", offerX, y1, CW - offerX - x0, bh,
		15, THEME.text, Enum.Font.GothamBold)
	offering.Name = "TradeOffering"
	-- league art beside it: success only after the server says "Trade complete." (the swap is done),
	-- review when someone's asked to swap with you, offer while you have a spare on the board
	local incoming = false
	for _, o in ipairs(r.board) do if o.incoming then incoming = true end end
	local tradeArt = (message and message:sub(1, 15) == "Trade complete.") and "rbxassetid://97011945576575"
		or (incoming and r.mine) and "rbxassetid://125850699843080"
		or r.mine and "rbxassetid://110068659393975" or nil
	if tradeArt then
		local pic = Instance.new("ImageLabel")
		pic.Name = "TradePicture"
		pic.BackgroundTransparency = 1
		pic.Image = tradeArt
		pic.ScaleType = Enum.ScaleType.Fit
		pic.Position = UDim2.fromOffset(offerX, y1)
		pic.Size = UDim2.fromOffset(bh, bh)
		pic.Parent = content
		offering.Position = UDim2.fromOffset(offerX + bh + 6, y1)
		offering.Size = UDim2.fromOffset(CW - offerX - x0 - bh - 6, bh)
	end
	local y2 = y1 + bh + (PHONE and 4 or 8)
	local leftW = PHONE and math.floor((CW - x0 * 3) * 0.58) or (CW - x0 * 3 - 470)
	local rightX = x0 * 2 + leftW
	local rightW = CW - rightX - x0
	text(content, "YOUR SPARES", x0, y2, leftW, PHONE and 25 or 28, PHONE and 16 or 17, THEME.accent, Enum.Font.GothamBold)
	text(content, PHONE and "MANAGERS HERE" or "MANAGERS IN THIS SERVER", rightX, y2, rightW, PHONE and 25 or 28, PHONE and 16 or 17, THEME.accent, Enum.Font.GothamBold)
	local y3 = y2 + (PHONE and 26 or 32)
	local left = scroller(content, x0, y3, leftW, CH - y3 - 4)
	left.Name = "SpareList"
	local right = scroller(content, rightX, y3, rightW, CH - y3 - 4)
	right.Name = "OfferBoard"
	local rowW, rowH = leftW - 12, PHONE and 62 or 44
	local offerW, sellW = PHONE and 82 or 130, PHONE and 92 or 150
	local n = 0
	for _, e in ipairs(ALL) do
		local rec = collection[e.key]
		if rec and rec.count > 1 and not e.youth and not e.gold then
			n += 1
			local k = e.key
			local row = box(left, 0, 0, rowW, rowH, n % 2 == 1 and THEME.rowA or THEME.rowB, "Spare")
			corner(row, 10)
			row.LayoutOrder = n
			if PHONE then
				local width = rowW - offerW - sellW - 16 - 40
				if e.club then clubBadge(row, e.club, 5, 13, 34) end
				local name = text(row, e.player.name .. "  ×" .. rec.count, 46, 2, width, 30, 17, THEME.text, Enum.Font.GothamBold)
				name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
				local club = text(row, e.edition or e.club.name, 46, 32, width, 26, 15, THEME.dim, Enum.Font.GothamBold)
				club.TextWrapped, club.TextTruncate = false, Enum.TextTruncate.AtEnd
			else
				THEME.roleChip(row, Data.roleOf(e.player), 6, 10, 38, rowH - 20, 13)
				if e.club then clubBadge(row, e.club, 52, 7, rowH - 14) end
				text(row, desc(k) .. "  x" .. rec.count, 90, 0, rowW - offerW - sellW - 100, rowH, 14, THEME.text, Enum.Font.GothamBold)
			end
			-- only a plain spare can be swapped (shiny cards stay yours); the listed one is kept when selling
			if rec.count > rec.shiny then
				local mine = r.mine == k
				local offer = btn(row, mine and "OFFERED" or "OFFER", rowW - offerW - sellW - 6, 3, offerW, rowH - 6, mine and THEME.accent or THEME.panel2,
					PHONE and 15 or 14, mine and THEME.header or THEME.text)
				offer.Name = "Offer"
				offer.Activated:Connect(function() if not locked and not mine then show("MARKET", "TRADE", action("post", k)) end end)
			end
			local worth = (sellPrices[e.stars] or 2) * ((rec.count <= rec.shiny) and 2 or 1)
			local sb = btn(row, (PHONE and "SELL +" or "SELL 1  +") .. worth, rowW - sellW - 2, 3, sellW, rowH - 6, THEME.panel2, PHONE and 15 or 14)
			sb.Name = "Sell"
			screens.btnIcon(sb, "market", "sell")
			sb.Activated:Connect(function() if not locked then show("MARKET", "TRADE", action("sell", k)) end end)
		end
	end
	-- YOUNG PROSPECTS (SCOUT): one of a kind, so your only copy can be offered (not while he's in your team);
	-- selling one is on the SCOUT screen (his price grows with him)
	;(function()
		local list = {}
		for k, rec in pairs(collection) do
			local e = rec.count > 0 and string.sub(k, 1, 9) == "PROSPECT|" and Data.BY_KEY[k]
			if e and e.prospect and not (team and table.find(team.slots, k)) then table.insert(list, e) end
		end
		table.sort(list, function(a, b) return a.player.ovr > b.player.ovr end)
		for _, e in ipairs(list) do
			n += 1
			local k = e.key
			local row = box(left, 0, 0, rowW, rowH, n % 2 == 1 and THEME.rowA or THEME.rowB, "SpareProspect")
			row.LayoutOrder = n
			if PHONE then
				local width = rowW - offerW - sellW - 16
				local name = text(row, e.player.name, 6, 2, width, 30, 17, THEME.text, Enum.Font.GothamBold)
				name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
				text(row, string.format("PROSPECT %d  POT %d", e.player.ovr, e.prospect.potential), 6, 32, width, 26, 14, THEME.dim, Enum.Font.GothamBold)
			else
				text(row, string.format("%s  (PROSPECT %d, POT %d)", desc(k), e.player.ovr, e.prospect.potential), 6, 0, rowW - offerW - sellW - 16, rowH,
				14, THEME.text, Enum.Font.GothamBold)
			end
			local mine = r.mine == k
			local offer = btn(row, mine and "OFFERED" or "OFFER", rowW - offerW - sellW - 6, 3, offerW, rowH - 6, mine and THEME.accent or THEME.panel2,
				PHONE and 15 or 14, mine and THEME.header or THEME.text)
			offer.Name = "Offer"
			offer.Activated:Connect(function() if not locked and not mine then show("MARKET", "TRADE", action("post", k)) end end)
			local sb = btn(row, (PHONE and "SELL +" or "SELL  +") .. (Data.prospectValue and Data.prospectValue(e) or 0), rowW - sellW - 2, 3, sellW, rowH - 6, THEME.panel2,
				PHONE and 15 or 14)
			sb.Name = "SellProspect"
			screens.btnIcon(sb, "market", "sell")
			sb.Activated:Connect(function() if not locked then show("MARKET", "TRADE", action("sellProspect", k)) end end)
		end
	end)()
	if n == 0 then text(left, "No spares yet. Open packs or buy players to get some!", 0, 0, leftW - 16, 44, PHONE and 13 or 16, THEME.dim) screens.cellPic(left, "mm-no-spares", 0, 0, PHONE and 96 or 140, PHONE and 96 or 140, "NoSparesPicture") end
	if #r.board == 0 then
		text(right, "No offers yet. Press REFRESH later.", 0, 0, rightW - 16, 44, PHONE and 14 or 17, THEME.dim, Enum.Font.GothamBold)
		-- GPT's sticker gull ("Quiet stall") under the hint, if there's room
		local gs = math.floor(math.min(PHONE and 96 or 140, rightW - 16))
		if gs >= 80 then
			local gi = Instance.new("ImageLabel") gi.Name = "StickerGull" gi.BackgroundTransparency = 1
			gi.Image = "rbxassetid://86684260999886" gi.ImageRectSize = Vector2.new(512, 512) gi.ImageRectOffset = Vector2.new(512, 0)
			gi.ScaleType = Enum.ScaleType.Fit
			gi.Position = UDim2.fromOffset(math.floor((rightW - 16 - gs) / 2), 50) gi.Size = UDim2.fromOffset(gs, gs) gi.Parent = right
			screens.cellOn(gi, "mm-no-offers")
		end
	end
	for i, o in ipairs(r.board) do
		local caption = (o.incoming and "ACCEPT" or "REQUEST") .. "   " .. o.name .. (PHONE and "\n" or "   /   ") .. desc(o.key)
		local b = btn(right, caption, 0, 0, rightW - 12, PHONE and 76 or 50, o.incoming and THEME.good or THEME.panel2, PHONE and 16 or 14)
		b.Name = "Board" .. i
		b.TextWrapped = true
		b.LayoutOrder = i
		b.Activated:Connect(function()
			if not r.mine then screens.notice("Press OFFER on one of your spares first, then you can swap.") return end
			if not locked then
				show("MARKET", "TRADE", action(o.incoming and "accept" or "request", { id = o.id, give = r.mine, take = o.key }))
			end
		end)
	end
end

-- The old TRADES screen lives on the MARKET's TRADE & SELL tab now
screens.TRADES=function(response)
	show("MARKET", "TRADE", response)
end

------------------------------------------------------------
-- PLAY HUB (Mark, 20 Dec: "it's cluttered, the game tab is a bit confusing" -> "go ahead with the play hub"):
-- what PLAY opens. One big PLAY NEXT MATCH (your next league fixture, GPT's next-fixture art via
-- screens.playNextFixture), and three picture cards under it: FRIENDLY, CUPS & CHAMPIONS LEAGUE, TOUR THE GROUNDS.
-- The PLAY menu's tabs are LEAGUE / FRIENDLY / CUPS; TOUR is only here. One function: no new top-level locals.
------------------------------------------------------------
;(function()
	local deck
	-- the games that aren't matches: the shootout, the crossbar and the walk round the grounds
	local function tourCard()
		return { name = "TourGrounds", label = "TOUR", sub = "See every ground", go = "TOUR", colour = Color3.fromRGB(120, 70, 190),
			pic = Data.art("hub-tour") ~= "" and Data.art("hub-tour") or "rbxassetid://81523020644628" }
	end
	local function smallGames()
		local list = {}
		-- PENALTY SHOOTOUT against the computer (Mark, 28 Dec): something to play on your own, straight away
		if screens.duel then
			table.insert(list, { name = "SoloShootout", label = "SHOOTOUT", sub = "Beat the computer", colour = Color3.fromRGB(190, 48, 84),
				pic = screens.mdsArt("controls", "shoot"), run = function() screens.duel.solo() end })
		end
		-- CROSSBAR CHALLENGE (Mark, 28 Dec: "make it a mini game on the map"): takes you to it, past West Park
		if screens.crossbar then
			table.insert(list, { name = "CrossbarCard", label = "CROSSBAR", sub = "Hit the bar", colour = Color3.fromRGB(226, 160, 30),
				pic = Data.art("hub-crossbar") ~= "" and Data.art("hub-crossbar") or Data.art("hub-friendly"), run = function() screens.crossbar.play() end })
		end
		return list
	end
	screens.HUB = function()
		title(content, "GAME MODES")
		-- sticker cards, like the home screen (your next match is the big card there)
		local CARDS = {
			{ name = "League", label = "LEAGUE", sub = "Table and fixtures", go = "SEASON", pic = LOGO_IMAGE, colour = Color3.fromRGB(24, 130, 170) },
			{ name = "Friendly", label = "FRIENDLY", sub = "Play any club", go = "PLAY", colour = Color3.fromRGB(40, 150, 84),
				pic = Data.art("hub-friendly") ~= "" and Data.art("hub-friendly") or screens.mdsArt("controls", "shoot") },
			{ name = "Cups", label = "CUPS", sub = "Play your mates", go = "CUPS", colour = Color3.fromRGB(232, 120, 34),
				pic = Data.art("hub-cups") ~= "" and Data.art("hub-cups") or HEADER_ART._comp and HEADER_ART._comp.cup or "" },
		}
		if PHONE then -- fewer cards: the small games share one
			table.insert(CARDS, { name = "MiniGames", label = "MINI GAMES", sub = "Quick fun", go = "MINIGAMES", colour = Color3.fromRGB(190, 48, 84),
				pic = screens.mdsArt("controls", "shoot"), cell = "mm-shootout" })
		else
			for i, c in ipairs(smallGames()) do table.insert(CARDS, 2 + i, c) end
			table.insert(CARDS, tourCard())
		end
		-- INVITE MATES: Roblox's own invite window
		do
			local w = PHONE and 130 or 200
			local b = btn(content, "INVITE MATES", CW - w - (PHONE and 8 or 18), PHONE and 1 or 8, w, PHONE and 44 or 46, THEME.good, PHONE and 14 or 18, THEME.header)
			b.Name = "InviteMates"
			b.Activated:Connect(function() if not locked then screens.invite() end end)
		end
		-- two other players are playing each other: a ticket to watch them
		if screens.duel and #screens.duel.matches > 0 then
			table.insert(CARDS, { name = "WatchMatch", label = "WATCH", sub = string.format("Ticket: %d coins", screens.duel.price), colour = Color3.fromRGB(200, 60, 70),
				pic = Data.art("notice-kickoff"), run = function() screens.duel.offer(1) end })
		end
		deck(CARDS)
	end
	-- (a phone only: the computer has these on MORE GAMES)
	screens.MINIGAMES = function()
		title(content, "MINI GAMES")
		local CARDS = smallGames()
		table.insert(CARDS, tourCard())
		deck(CARDS)
	end
	-- YOUR CLUB on a phone: four cards in place of six tabs
	screens.MYCLUB = function()
		title(content, "YOUR CLUB")
		local x = CW - 8
		for _, d in ipairs({ { "ClubInfo", "CLUB INFO", 108, function() show("OVERVIEW") end },
			{ "ClubScout", "SCOUT", 90, function() screens.scoutTab = "PROSPECTS" show("SCOUT") end } }) do
			x -= d[3]
			local b = btn(content, d[2], x, 1, d[3], 44, THEME.panel2, 14, THEME.text)
			b.Name = d[1]
			b.Activated:Connect(function() if not locked then d[4]() end end)
			x -= 6
		end
		local lv, all = 0, #upgrades > 0
		for _, u in ipairs(upgrades) do
			if u.id == "stands" then lv = u.level or 0 end
			all = all and (u.level or 0) >= (u.max or 0)
		end
		local won = manager.season and #manager.season.trophies or 0
		deck({
			{ name = "ClubGround", label = "GROUND", sub = "Make it bigger", go = "GROUND", colour = Color3.fromRGB(40, 150, 90), fill = true,
				pic = Data.art("ground-" .. (all and 6 or math.clamp(lv, 0, 4) + 1)) },
			{ name = "ClubDesign", label = "EDIT CLUB", sub = "Badge, kits, names", go = "DESIGN", colour = Color3.fromRGB(24, 130, 170), draw = function(b, w, h)
				local size = math.floor(math.min(w, h) * 0.84)
				if manager.style then Badge.mount(b, Data.style(manager.style), math.floor((w - size) / 2), math.floor((h - size) / 2), size) end
			end },
			{ name = "ClubCelebs", label = "CELEBRATIONS", sub = "When you score", go = "CELEBS", colour = Color3.fromRGB(215, 110, 30), draw = screens.myCelebCard },
			{ name = "ClubTrophies", label = "TROPHIES", sub = won == 0 and "Win your first!" or won .. " won", go = "TROPHIES", colour = Color3.fromRGB(120, 60, 190),
				pic = Data.art("hub-cups") ~= "" and Data.art("hub-cups") or HEADER_ART._comp and HEADER_ART._comp.cup or "" },
			-- (Mark, 30 Dec: "The looks shop is well hidden": it was only in EXTRAS and on GROUND)
			screens.LOOKS and { name = "ClubLooks", label = "LOOKS SHOP", sub = Data.LOOKS.ALL_SOON and "Coming soon" or "Paint, lights", go = "LOOKS", colour = Color3.fromRGB(200, 50, 110), draw = function(b, w, h)
				local sheet = THEME.act("LOOKS")
				if not sheet then return end
				local size = math.floor(math.min(w, h) * 0.8)
				local p = Instance.new("ImageLabel")
				p.Name = "CardPicture"
				p.BackgroundTransparency = 1
				p.Image, p.ImageRectOffset, p.ImageRectSize = sheet[1], sheet[2], Vector2.new(128, 128)
				p.Position = UDim2.fromOffset(math.floor((w - size) / 2), math.floor((h - size) / 2))
				p.Size = UDim2.fromOffset(size, size)
				p.ZIndex = 2
				p.Parent = b
			end } or nil,
		})
	end
	-- a row of cards across the screen, each with its picture, name and one line
	deck = function(CARDS)
		local n = #CARDS
		local top = PHONE and 48 or 76
		local cardH = math.floor(math.min(CH - top - (PHONE and 22 or 50), PHONE and 280 or 420))
		local apart = PHONE and 14 or 26
		local cardW = math.floor(math.min(cardH * 0.66, (CW - (PHONE and 40 or 90) - (n - 1) * apart) / n))
		local cy = top + math.floor(cardH / 2)
		for i, c in ipairs(CARDS) do
			local at = i - (n + 1) / 2
			local b = screens.handCard(c.name, math.floor(CW / 2 + at * (cardW + apart)), cy + math.floor(math.abs(at) * (PHONE and 4 or 9)), cardW, cardH, at * (PHONE and 1.5 or 2), c.colour)
			local plateH = math.floor(cardH * 0.28)
			local picH = cardH - plateH
			local plate = box(b, 0, picH, cardW, plateH, THEME.header, "Plate")
			corner(plate, PHONE and 10 or 16)
			box(plate, 0, 0, cardW, math.floor(plateH / 2), THEME.header, "Square").ZIndex = 0 -- only the bottom corners are round
			if c.pic and c.pic ~= "" then
				local p = Instance.new("ImageLabel")
				p.Name = "CardPicture"
				p.BackgroundTransparency = 1
				p.Image = c.pic
				if c.name == "SoloShootout" then screens.cellOn(p, "mm-shootout") end
				if c.name == "WatchMatch" then screens.cellOn(p, "ref-kickoff") end
				if c.cell then screens.cellOn(p, c.cell) end
				p.ScaleType = c.fill and Enum.ScaleType.Crop or Enum.ScaleType.Fit
				p.AnchorPoint = Vector2.new(0.5, 0.5)
				p.Position = UDim2.fromOffset(math.floor(cardW / 2), math.floor(picH / 2))
				p.Size = UDim2.fromOffset(math.floor(cardW * 0.88), math.floor(picH * 0.88))
				p.ZIndex = 2
				p.Parent = b
				if c.fill then
					p.Size = UDim2.fromOffset(cardW, picH)
					corner(p, PHONE and 10 or 16)
				end
			elseif c.draw then
				c.draw(b, cardW, picH)
			end
			-- one line, as big as fits (five cards are narrow: CELEBRATIONS ran off the edge)
			local big = PHONE and 20 or 34
			local wide = TextService:GetTextSize(c.label, big, Enum.Font.GothamBlack, Vector2.new(4000, 100)).X
			local words = text(plate, c.label, 4, math.floor(plateH * 0.12), cardW - 8, math.floor(plateH * 0.44), math.min(big, math.floor(big * (cardW - 14) / math.max(1, wide))), THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			words.ZIndex = 2
			words.TextWrapped = false
			text(plate, c.sub, 4, math.floor(plateH * 0.58), cardW - 8, math.floor(plateH * 0.32), PHONE and 11 or 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center).ZIndex = 2
			b.Activated:Connect(function()
				if locked then return end
				if c.run then c.run() else show(c.go) end
			end)
		end
	end
end)()

------------------------------------------------------------
-- SCOUT (Mark, 20 Dec: "a scout needs added under club" -> "Both"): a tab in MY CLUB with two pages.
--   NEXT OPPONENT: your next league opponent from Data.CLUBS - formation, style (GPT's style icons),
--     how strong they are next to your XI, their danger men, and one button that sets the style that
--     beats theirs (the same rock, paper, scissors as the team talk's COUNTER button).
--     The report costs coins (Mark: "make it cost coins to scout the opposite team"): manager.scout.price,
--     paid once per fixture with action("scout"); manager.scout.seen = paid for this one.
--   YOUNG PROSPECTS (Mark: the scout "gives you young prospects that have potential"): SEND THE SCOUT
--     (action("scoutProspect"), manager.scout.prospectPrice coins) finds a lad from Data.PROSPECTS you
--     haven't got. Your prospects are listed with their rating now, their POTENTIAL and how far to the
--     next growth (the server swaps in his next card as his XP passes Data.PROSPECT_GROW).
-- One function: no new top-level locals.
------------------------------------------------------------
;(function()
	local STYLE_ART = { ATTACK = 126483527836433, NEUTRAL = 86095808423157, DEFEND = 80357269412692 }
	local BEATEN_BY = { DEFEND = "NEUTRAL", NEUTRAL = "ATTACK", ATTACK = "DEFEND" }
	local SAY = { ATTACK = "ATTACKING", NEUTRAL = "PASSING", DEFEND = "DEFENDING" }
	screens.scoutTab = screens.scoutTab or "OPPONENT"

	local function pic(parent, id, x, y, s, name)
		local i = Instance.new("ImageLabel")
		i.Name = name or "Picture"
		i.BackgroundTransparency = 1
		i.Image = "rbxassetid://" .. tostring(id)
		i.ScaleType = Enum.ScaleType.Fit
		i.Position = UDim2.fromOffset(x, y)
		i.Size = UDim2.fromOffset(s, s)
		i.Parent = parent
		return i
	end
	local function scaled(t, max)
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = max
		cap.Parent = t
		return t
	end
	-- average of the best eleven ratings in a list of ovr numbers
	local function best11(list)
		table.sort(list, function(a, b) return a > b end)
		local total, n = 0, math.min(11, #list)
		for i = 1, n do total += list[i] end
		return n > 0 and math.floor(total / n + 0.5) or 0
	end
	local function myStarters()
		local out = {}
		for _, key in ipairs(team and team.slots or {}) do
			local e = Data.BY_KEY[key]
			if e and e.player then table.insert(out, e) end
		end
		return out
	end
	local function scroller(y)
		local s = Instance.new("ScrollingFrame")
		s.Name = "ScoutList"
		s.Position = UDim2.fromOffset(PHONE and 4 or 12, y)
		s.Size = UDim2.fromOffset(CW - (PHONE and 8 or 24), CH - y - 4)
		s.BackgroundTransparency = 1
		s.BorderSizePixel = 0
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
		s.CanvasSize = UDim2.new()
		s.ScrollBarThickness = 8
		s.Parent = content
		return s
	end

	local function opponentPage(y0)
		local nextF
		for _, f in ipairs(manager.fixtures or {}) do if f.next then nextF = f break end end
		local club
		if nextF then
			for _, c in ipairs(Data.CLUBS) do if c.name == nextF.name then club = c break end end
		end
		local pad = PHONE and 8 or 24
		if not club then
			text(content, nextF and "No scout report on this one. Good luck, boss!" or "No league match to scout just now. Start the next season to get a new fixture list!",
				pad, y0 + 10, CW - pad * 2, 60, PHONE and 15 or 18, THEME.dim, Enum.Font.GothamBold).TextWrapped = true
			return
		end
		local sc = manager.scout or {}
		if not sc.seen then
			-- not scouted yet: who it is, and one button to pay the scout
			local k0 = club.kit and club.kit.shirt
			text(content, string.format("NEXT: %s %s", nextF.home and "v" or "at", string.upper(club.name)), pad, y0 + 6, CW - pad * 2, PHONE and 30 or 40,
				PHONE and 20 or 28, k0 and Color3.fromRGB(k0[1], k0[2], k0[3]):Lerp(Color3.new(1, 1, 1), math.max(0, 0.75 - (k0[1] * 0.3 + k0[2] * 0.6 + k0[3] * 0.1) / 255)) or THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Name = "ScoutClub"
			for _, bx in ipairs(PHONE and { pad, CW - pad - 38 } or { math.floor(CW / 2) - 400, math.floor(CW / 2) + 340 }) do
				clubBadge(content, club, bx, y0 + (PHONE and 2 or 4), PHONE and 38 or 60)
			end
			text(content, "Send your scout to watch them: your best defender then marks their danger man all match, so he's not at his best. You'll see how they play and how to beat them too.",
				pad, y0 + (PHONE and 40 or 54), CW - pad * 2, PHONE and 40 or 50, PHONE and 13 or 17, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			local price = tonumber(sc.price) or 25
			local bw = math.min(CW - pad * 2, PHONE and 320 or 460)
			local pay = btn(content, price > 0 and string.format("SCOUT THEM  %d COINS", price) or "SCOUT THEM  FREE", math.floor((CW - bw) / 2),
				y0 + (PHONE and 88 or 118), bw, PHONE and 46 or 60, coins >= price and THEME.accent or THEME.panel2, PHONE and 17 or 22,
				coins >= price and THEME.header or THEME.text)
			pay.Name = "ScoutPay"
			local under = y0 + (PHONE and 172 or 218) -- (a refusal is written above this)
			local size = math.min(CH - under - 4, PHONE and 180 or 320)
			if Data.art("scout") ~= "" and size >= 80 then
				picture(content, Data.art("scout"), math.floor((CW - size) / 2), CH - size - 2, size, size, "ScoutPicture")
			end
			screens.btnIcon(pay, "market", "coins")
			pay.Activated:Connect(function()
				if locked then return end
				local r = action("scout")
				if r and r.scout and r.scout.seen then show("SCOUT") return end
				show("SCOUT")
				-- only a refusal is shown here: once the report is in, the page above already shows it
				if r and r.message and r.message ~= "" and not (manager.scout and manager.scout.seen) then
					text(content, r.message, pad, y0 + (PHONE and 140 or 186), CW - pad * 2, 30, PHONE and 14 or 17, THEME.bad, Enum.Font.GothamBold,
						Enum.TextXAlignment.Center).Name = "ScoutMessage"
				end
			end)
			return
		end
		local s = scroller(y0)
		local W = s.Size.X.Offset - 12
		local y = 0
		-- who
		local k = club.kit and club.kit.shirt
		local who = text(s, string.format("%s %s", nextF.home and "v" or "at", string.upper(club.name)), 0, y, W, PHONE and 30 or 40,
			PHONE and 22 or 30, k and Color3.fromRGB(k[1], k[2], k[3]) or THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		who.Name = "ScoutClub"
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.5
		stroke.Color = Color3.new(0, 0, 0)
		stroke.Parent = who
		y += PHONE and 30 or 42
		text(s, string.format("%s  ·  %s", nextF.home and "HOME" or "AWAY", nextF.label or "LEAGUE"), 0, y, W, 18, PHONE and 12 or 14, THEME.dim,
			Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		y += PHONE and 22 or 28
		-- three facts: FORMATION / STYLE / STRENGTH
		local theirStyle = club.style or "NEUTRAL"
		local ratings = {}
		for _, p in ipairs(club.squad) do table.insert(ratings, p.ovr) end
		local theirs = best11(ratings)
		local mine = {}
		for _, e in ipairs(myStarters()) do table.insert(mine, e.player.ovr) end
		local yours = best11(mine)
		local gap = PHONE and 6 or 12
		local fw = math.floor((W - gap * 2) / 3)
		local fh = PHONE and 84 or 120
		local facts = {
			{ name = "ScoutFormation", head = "FORMATION", big = club.formation or "4-4-2" },
			{ name = "ScoutStyle", head = "THEY PLAY", big = SAY[theirStyle] or theirStyle, icon = STYLE_ART[theirStyle] },
			{ name = "ScoutStrength", head = "STRENGTH", big = string.format("%d v %d", theirs, yours),
				sub = theirs > yours + 2 and "THEY'RE STRONGER" or (yours > theirs + 2 and "YOU'RE STRONGER" or "EVEN MATCH"),
				ink = theirs > yours + 2 and THEME.bad or (yours > theirs + 2 and THEME.good or THEME.draw) },
		}
		for i, f in ipairs(facts) do
			local p = box(s, (i - 1) * (fw + gap), y, fw, fh, THEME.panel2, f.name)
			corner(p, 10)
			text(p, f.head, 4, 4, fw - 8, 16, PHONE and 11 or 13, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			local bigY = 22
			if f.icon then
				local is = PHONE and 34 or 52
				pic(p, f.icon, math.floor((fw - is) / 2), 20, is, "StyleIcon")
				bigY = 20 + is
			end
			scaled(text(p, f.big, 4, bigY, fw - 8, f.icon and (PHONE and 22 or 30) or (PHONE and 36 or 52), PHONE and 22 or 32, f.ink or THEME.text,
				Enum.Font.GothamBlack, Enum.TextXAlignment.Center), PHONE and 22 or 32)
			if f.sub then
				scaled(text(p, f.sub, 4, fh - (PHONE and 22 or 30), fw - 8, PHONE and 18 or 24, 14, f.ink, Enum.Font.GothamBold, Enum.TextXAlignment.Center), PHONE and 13 or 16)
			end
		end
		y += fh + gap
		-- the counter: one big button
		local counter = BEATEN_BY[theirStyle] or "NEUTRAL"
		local current = team and team.style or "NEUTRAL"
		local ch = PHONE and 44 or 58
		local already = current == counter
		local cb = btn(s, already and string.format("✓ YOU'RE PLAYING %s - PERFECT!", SAY[counter])
			or string.format("THEY'RE %s! TAP TO PLAY %s", SAY[theirStyle], SAY[counter]),
			0, y, W, ch, already and THEME.good or THEME.accent, PHONE and 15 or 20, THEME.header)
		cb.Name = "ScoutCounter"
		cb.TextWrapped = true
		screens.btnIcon(cb, "controls", string.lower(counter))
		if not already then
			cb.Activated:Connect(function()
				if locked or not team then return end
				setTeam(team.formation, team.slots, counter)
				if currentScreen == "SCOUT" then show("SCOUT") end
			end)
		end
		y += ch + gap
		-- danger men: their best four
		text(s, "DANGER MEN", 0, y, W, 20, PHONE and 13 or 16, THEME.accent, Enum.Font.GothamBlack)
		y += 22
		if sc.man then -- the one your best defender will mark (MatchEngine.mark)
			local mk = scaled(text(s, string.format("%s WILL BE MARKED ALL MATCH: HE WON'T BE AT HIS BEST!", string.upper(sc.man)), 0, y, W, PHONE and 18 or 24,
				PHONE and 14 or 18, THEME.good, Enum.Font.GothamBlack), PHONE and 14 or 18)
			mk.Name = "ScoutMarked"
			y += PHONE and 22 or 30
		end
		local squad = {}
		for _, p in ipairs(club.squad) do table.insert(squad, p) end
		table.sort(squad, function(a, b)
			if (a.name == sc.man) ~= (b.name == sc.man) then return a.name == sc.man end -- the marked man first
			return a.ovr > b.ovr
		end)
		local n = math.min(4, #squad)
		local cw = math.floor((W - gap * (n - 1)) / math.max(1, n))
		local cardW = math.min(cw - 8, PHONE and 70 or 110)
		local cardH = math.floor(cardW * 1.45)
		for i = 1, n do
			local p = squad[i]
			local e = Data.BY_KEY[club.name .. "|" .. p.name]
			local x = (i - 1) * (cw + gap)
			if e then
				local card = makeCard(e, false, UDim2.fromOffset(cardW, cardH))
				card.Position = UDim2.fromOffset(x + math.floor((cw - cardW) / 2), y)
				card.Parent = s
			end
			scaled(text(s, string.format("%s  %s %d", string.upper(p.name), p.pos, p.ovr), x, y + cardH + 2, cw, 18, 13, THEME.text,
				Enum.Font.GothamBold, Enum.TextXAlignment.Center), PHONE and 12 or 14)
		end
		y += cardH + 26
		-- and play it
		local playW = math.min(W, PHONE and 336 or 530)
		if screens.playNextFixture then
			screens.playNextFixture(s, math.floor((W - playW) / 2), y, playW, PHONE and 40 or 50, PHONE and 15 or 18)
		end
		y += (PHONE and 40 or 50) + 8
		local tail = Instance.new("Frame") -- keeps the bottom inside the canvas
		tail.BackgroundTransparency = 1
		tail.Size = UDim2.fromOffset(1, 1)
		tail.Position = UDim2.fromOffset(0, y)
		tail.Parent = s
	end

	local function prospectsPage(y0, message)
		local pad = PHONE and 6 or 24
		local sc = manager.scout or {}
		local price = tonumber(sc.prospectPrice) or 75
		-- yours: every prospect card in your collection, best first
		local mine = {}
		for k, rec in pairs(collection) do
			local e = rec.count > 0 and string.sub(k, 1, 9) == "PROSPECT|" and Data.BY_KEY[k]
			if e and e.prospect then table.insert(mine, e) end
		end
		table.sort(mine, function(a, b)
			if a.player.ovr ~= b.player.ovr then return a.player.ovr > b.player.ovr end
			return a.key < b.key
		end)
		local left = 12 - #mine -- the server's PROSPECT_MAX
		-- your three academy lads are trained here too (it was on the LEAGUE screen)
		local youth = manager.season and Data.academy[(manager.season.youth or 0) + 1]
		local bw = math.min(youth and math.floor((CW - pad * 2 - 12) / 2) or CW - pad * 2, PHONE and 340 or 520)
		local bx = math.floor((CW - bw * (youth and 2 or 1) - (youth and 12 or 0)) / 2)
		if youth then
			local tb = btn(content, string.format("TRAIN %s TO %d  30 COINS", string.upper(youth.player.name), youth.player.ovr), bx + bw + 12, y0, bw, PHONE and 40 or 52,
				coins >= 30 and THEME.good or THEME.panel2, PHONE and 13 or 18, coins >= 30 and THEME.header or THEME.text)
			tb.Name = "AcademyTrain"
			tb.TextWrapped = true
			tb.Activated:Connect(function()
				if locked then return end
				local r = action("train")
				show("SCOUT", r and r.message)
			end)
		end
		local send = btn(content, left <= 0 and "ACADEMY FULL: SELL OR SWAP ONE"
			or (price > 0 and string.format("SEND THE SCOUT  %d COINS", price) or "SEND THE SCOUT  FREE"),
			bx, y0, bw, PHONE and 40 or 52, (left > 0 and coins >= price) and THEME.accent or THEME.panel2, PHONE and 16 or 20,
			(left > 0 and coins >= price) and THEME.header or THEME.text)
		send.Name = "ScoutSend"
		screens.btnIcon(send, "market", "coins")
		send.Activated:Connect(function()
			if locked or left <= 0 then return end
			local r = action("scoutProspect")
			show("SCOUT", r and r.message)
		end)
		local y1 = y0 + (PHONE and 44 or 58)
		local note = text(content, message or "Your scout finds a young lad with POTENTIAL. Play him and he grows - and the better he gets, the more he's worth!",
			pad, y1, CW - pad * 2, PHONE and 20 or 26, PHONE and 12 or 15, message and THEME.good or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		note.Name = "ScoutNote"
		local s = scroller(y1 + (PHONE and 22 or 30))
		if #mine == 0 then
			local ps = PHONE and 110 or 220
			if Data.art("prospect") ~= "" then picture(s, Data.art("prospect"), math.floor((s.Size.X.Offset - 12 - ps) / 2), 44, ps, ps, "ProspectPicture") end
			text(s, "No prospects yet. Send the scout!", 0, 10, s.Size.X.Offset - 12, 30, PHONE and 15 or 18, THEME.text, Enum.Font.GothamBold,
				Enum.TextXAlignment.Center)
			return
		end
		local L = PHONE and { w = 104, h = 196, cw = 80, ch = 116 } or { w = 150, h = 262, cw = 112, ch = 162 }
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(L.w, L.h)
		grid.CellPadding = UDim2.fromOffset(PHONE and 6 or 10, PHONE and 8 or 12)
		grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = s
		local inTeamNow = {}
		for _, k in ipairs(team and team.slots or {}) do inTeamNow[k] = true end
		for i, e in ipairs(mine) do
			local pr = e.prospect
			local holder = Instance.new("Frame")
			holder.Name = "Prospect" .. i
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = i
			holder.Parent = s
			local card = makeCard(e, false, UDim2.fromOffset(L.cw, L.ch))
			card.Position = UDim2.fromOffset((L.w - L.cw) / 2, 0)
			card.Parent = holder
			local y = L.ch + 2
			scaled(text(holder, string.upper(e.player.name), 0, y, L.w, PHONE and 14 or 18, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center), PHONE and 12 or 15)
			y += PHONE and 14 or 18
			local pot = scaled(text(holder, string.format("%s %d  ›  POTENTIAL %d", e.player.pos, e.player.ovr, pr.potential), 0, y, L.w, PHONE and 14 or 18, 14,
				THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center), PHONE and 11 or 14)
			pot.Name = "ProspectPotential"
			y += PHONE and 16 or 20
			-- how far to the next growth: a bar and about how many matches
			local stage = pr.stage or 4
			local grow = Data.PROSPECT_GROW or {}
			local barW = L.w - 8
			if stage < 4 and grow[stage + 1] then
				local xp = manager.xp and manager.xp[e.key] or 0
				local from, to = grow[stage], grow[stage + 1]
				local f = math.clamp((xp - from) / math.max(1, to - from), 0, 1)
				local bar = box(holder, 4, y, barW, PHONE and 6 or 8, THEME.panel2, "GrowBar")
				corner(bar, 3)
				local fill = box(bar, 0, 0, math.max(2, math.floor(barW * f)), PHONE and 6 or 8, THEME.good, "GrowFill")
				corner(fill, 3)
				if Data.art("growth-track") ~= "" and Data.art("growth-fill") ~= "" then -- GPT's bar: the fill is the whole length, clipped
					local bh = PHONE and 8 or 11
					bar.Size, bar.BackgroundTransparency = UDim2.fromOffset(barW, bh), 1
					fill.Size, fill.BackgroundTransparency, fill.ClipsDescendants, fill.Visible = UDim2.fromOffset(math.floor(barW * f), bh), 1, true, f > 0
					for _, p in ipairs({ { bar, "growth-track", 0 }, { fill, "growth-fill", 1 } }) do
						local g = Instance.new("ImageLabel")
						g.Name = "GrowArt"
						g.BackgroundTransparency = 1
						g.Image = Data.art(p[2])
						g.ScaleType = Enum.ScaleType.Slice
						g.SliceCenter = Rect.new(25, 12, 487, 36)
						g.SliceScale = bh / 48
						g.Size = UDim2.fromOffset(barW, bh)
						g.ZIndex = p[3]
						g.Parent = p[1]
					end
					fill.ZIndex = 2
				end
				y += PHONE and 8 or 10
				local games = math.max(1, math.ceil((to - xp) / (Data.XP_PER_MATCH or 10)))
				scaled(text(holder, inTeamNow[e.key] and string.format("GROWS IN ~%d MATCH%s", games, games == 1 and "" or "ES")
					or "PICK HIM TO GROW", 0, y, L.w, PHONE and 12 or 16, 12, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center), PHONE and 10 or 13)
			else
				scaled(text(holder, "★ REACHED HIS POTENTIAL!", 0, y, L.w, PHONE and 14 or 18, 13, THEME.good, Enum.Font.GothamBlack,
					Enum.TextXAlignment.Center), PHONE and 11 or 14)
			end
			-- sell him: worth more the better he is (Data.prospectValue, the server's price)
			local worth = Data.prospectValue and Data.prospectValue(e) or 0
			local sb = btn(holder, inTeamNow[e.key] and "IN YOUR TEAM" or ("SELL  +" .. worth), 2, L.h - (PHONE and 24 or 30), L.w - 4, PHONE and 22 or 28,
				THEME.panel2, PHONE and 11 or 13, inTeamNow[e.key] and THEME.dim or THEME.text)
			sb.Name = "ProspectSell"
			if not inTeamNow[e.key] then
				screens.btnIcon(sb, "market", "sell")
				local key = e.key
				sb.Activated:Connect(function()
					if locked then return end
					local r = action("sellProspect", key)
					show("SCOUT", r and r.message)
				end)
			end
		end
	end

	screens.SCOUT = function(message)
		title(content, "SCOUT")
		local tabY, tabH = PHONE and 3 or 8, PHONE and 44 or 36
		local function tabButton(caption, which, x, w)
			local on = screens.scoutTab == which
			local b = btn(content, caption, x, tabY, w, tabH, on and THEME.accent or THEME.panel2, PHONE and 13 or 16, on and THEME.header or THEME.text)
			b.Name = "ScoutTab" .. which
			b.Activated:Connect(function()
				if locked or on then return end
				screens.scoutTab = which
				show("SCOUT")
			end)
		end
		tabButton(PHONE and "NEXT GAME" or "NEXT OPPONENT", "OPPONENT", CW - (PHONE and 250 or 420), PHONE and 112 or 200)
		tabButton(PHONE and "PROSPECTS" or "YOUNG PROSPECTS", "PROSPECTS", CW - (PHONE and 132 or 212), PHONE and 124 or 188)
		local y0 = PHONE and 51 or 62
		-- everything sits on one white-edged sheet
		box(content, PHONE and 4 or 14, y0 - (PHONE and 1 or 4), CW - (PHONE and 8 or 28), CH - y0 - (PHONE and 3 or 8), THEME.panel, "ScoutSheet").BackgroundTransparency = 0.08
		if screens.scoutTab == "PROSPECTS" then prospectsPage(y0, message) else opponentPage(y0) end
	end
end)()

------------------------------------------------------------
-- THE HAND OF CARDS (Mark, 24 Dec: "they all have a menu down the left hand side with buttons ... make it look
-- unique ... easier to understand"): no side menu. HOME is a hand of five big cards over your club: your next match
-- in the middle (tap it to play), YOUR TEAM, PACKS, YOUR CLUB and MORE GAMES round it. Everywhere else there's a
-- HOME button at the top left with that part's own tabs beside it, inside the header.
-- One function: no new top-level locals.
------------------------------------------------------------
;(function()
	local GROUPS = {
		{ key = "HOME", tabs = {}, also = { CLUB = 1, ACHIEVEMENTS = 1, MISSIONS = 1, FEEDBACK = 1 } },
		{ key = "PLAY", tabs = { { "LEAGUE", "SEASON" }, { "FRIENDLY", "PLAY" }, { "CUPS", "CUPS" }, { "TOUR", "TOUR" } },
			also = { CL = "CUPS", HUB = 1, MINIGAMES = 1, FIXTURELIST = "SEASON", LEAGUETABLE = "SEASON" } },
		{ key = "TEAM", tabs = { { "PICK TEAM", "TACTICS", "PICK" }, { "SQUAD", "SQUAD" }, { "YOUR PLAYER", "YOURPLAYER", "YOU" } }, also = {} },
		{ key = "CARDS", tabs = { { "PACKS", "PACKS" }, { "STICKER BOOK", "BOOK", "BOOK" }, { "MARKET", "MARKET" }, { "SELL", "SELL" } },
			also = { ODDS = "PACKS", SHOP = "PACKS", OPENING = "PACKS", ALBUM = "BOOK", TRADES = "MARKET" } },
		{ key = "MYCLUB", tabs = { { "GROUND", "GROUND" }, { "EDIT CLUB", "DESIGN", "EDIT" }, { "CELEBRATIONS", "CELEBS", "CELEBS" }, { "SCOUT", "SCOUT" }, { "TROPHY ROOM", "TROPHIES", "TROPHIES" }, { "CLUB INFO", "OVERVIEW", "INFO" } },
			also = { BADGES = "DESIGN", KITS = "DESIGN", MYCLUB = 1, LOOKS = "GROUND" } },
	}
	local tabs = {} -- [screen] = tab button
	local home = btn(sidebar, "HOME", 0, 0, 120, 44, THEME.accent, 18, THEME.header)
	home.Name = "MenuCLUB"
	home.Activated:Connect(function()
		if not locked and currentScreen ~= "CLUB" then show("CLUB") end
	end)
	-- SIMPLER MENUS ON A PHONE (Mark, 29 Dec: "a bit complicated in the menus still" -> "Go ahead"): where picture cards already
	-- do the job (GAME MODES, YOUR CLUB) there are no tabs, only HOME and BACK. This says where BACK goes from each screen;
	-- for a screen that isn't here it does what the screen's own BACK button would (screens.backButton hands it over).
	local BACK_TO = { SEASON = "HUB", PLAY = "HUB", CUPS = "HUB", MINIGAMES = "HUB", TOUR = "MINIGAMES", CL = "CUPS", FIXTURELIST = "SEASON", LEAGUETABLE = "SEASON",
		GROUND = "MYCLUB", DESIGN = "MYCLUB", SCOUT = "MYCLUB", TROPHIES = "MYCLUB", OVERVIEW = "MYCLUB" }
	local backTo, backFor, ownBack
	local back = btn(sidebar, "BACK", 0, 0, 100, 44, THEME.panel2, 14, THEME.text)
	back.Name = "MenuBACK"
	back.Visible = false
	back.Activated:Connect(function()
		if locked then return end
		if currentScreen == "DESIGN" and screens.designPage then -- from NAMES or GROUND LOOK to EDIT YOUR CLUB's cards
			screens.designPage = nil
			show("DESIGN")
			return
		end
		if backTo then show(backTo) elseif ownBack then ownBack() end
	end)
	local cardsPart = false -- in GAME MODES or YOUR CLUB on a phone
	screens.newPage = function() ownBack = nil end
	screens.takeBack = function(go)
		if not (cardsPart and sidebar.Visible) then return false end
		ownBack = go
		back.Visible = true
		return true
	end
	for _, g in ipairs(GROUPS) do
		for _, t in ipairs(g.tabs) do
			local b = btn(sidebar, t[1], 0, 0, 140, 44, THEME.tab, 15, THEME.text)
			b.Name = "Tab" .. t[2]
			b:SetAttribute("CardTab", true) -- its colours are the cards', not one of THEME's
			b.TextWrapped = true
			b.Visible = false
			tabs[t[2]] = b
			b.Activated:Connect(function()
				if locked then return end
				-- SELL (Mark, 30 Dec: "I can't find where to sell cards"): the market's TRADE & SELL side, one tap from PACKS
				if t[2] == "SELL" or t[2] == "MARKET" then
					local side = t[2] == "SELL" and "TRADE" or "BUY"
					if currentScreen ~= "MARKET" or marketTab ~= side then show("MARKET", side) end
				elseif currentScreen ~= t[2] then
					show(t[2])
				end
			end)
		end
	end
	-- each part's colour: its card on the home screen, its lit tab and its screens' titles
	local COLOURS = { PLAY = Color3.fromRGB(215, 110, 30), TEAM = Color3.fromRGB(24, 130, 170), CARDS = Color3.fromRGB(120, 60, 190), MYCLUB = Color3.fromRGB(40, 150, 90) }
	-- which part of the game a screen belongs to, and which tab is lit
	local function where(name)
		for _, g in ipairs(GROUPS) do
			for _, t in ipairs(g.tabs) do
				if t[2] == name then return g, name end
			end
			local a = g.also[name]
			if a then return g, type(a) == "string" and a or nil end
		end
		return GROUPS[1], nil
	end
	THEME.partColour = function(name) return COLOURS[where(name).key] or COLOURS.MYCLUB end
	-- your badge and name along the top open EDIT CLUB (they're there on the home screen)
	local headEdit = Instance.new("TextButton")
	headEdit.Name = "HeaderEditClub"
	headEdit.BackgroundTransparency = 1
	headEdit.Text = ""
	headEdit.Position = UDim2.fromOffset(-60, 0)
	headEdit.Size = UDim2.new(1, 60, 1, 0)
	headEdit.Parent = clubLabel
	headEdit.Activated:Connect(function()
		if not locked and manager.clubCreated and currentScreen == "CLUB" then show("DESIGN") end -- (home only: on a phone it sat over the kit designer and lost the kit)
	end)

	-- lay out the header: your badge and name on the home screen, HOME and the tabs everywhere else
	screens.placeMenu = function()
		local headL, headR = screens.headL or 20, screens.headR or APP_W
		local on = not screens.wide and currentScreen ~= nil and currentScreen ~= "CLUB"
		THEME.navOn = on
		sidebar.Visible = on
		clubLabel.Visible = not on
		if clubMark then clubMark.Visible = not on end
		local stars = header:FindFirstChild("TeamStars")
		if stars then stars.Visible = not on end
		statusLabel.TextWrapped = on or not PHONE
		if not on then
			local x = PHONE and headL + 256 or 440
			statusLabel.Position = UDim2.fromOffset(x, 0)
			statusLabel.Size = UDim2.fromOffset(PHONE and headR - 60 - x or 760, HEAD_H)
			refreshHeader()
			return
		end
		local g, lit = where(currentScreen)
		if lit == "MARKET" and marketTab == "TRADE" then lit = "SELL" end
		local x0 = PHONE and headL or 14
		local statusW = PHONE and 84 or 280
		local right = headR - (PHONE and 54 or 62) - statusW
		statusLabel.Position = UDim2.fromOffset(right + 4, 0)
		statusLabel.Size = UDim2.fromOffset(statusW - 8, HEAD_H)
		sidebar.Position = UDim2.fromOffset(x0, 0)
		sidebar.Size = UDim2.fromOffset(right - x0, HEAD_H)
		local h = PHONE and math.min(HEAD_H, 46) or 44
		local y = math.floor((HEAD_H - h) / 2)
		local gap = PHONE and 4 or 8
		local homeW = PHONE and 72 or 130
		home.Position, home.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(homeW, h)
		home.Text, home.TextSize = "‹ HOME", PHONE and 14 or 19
		home.BackgroundColor3, home.TextColor3 = THEME.accent, THEME.header
		for _, b in pairs(tabs) do b.Visible = false end
		back.Visible = false
		cardsPart = PHONE and (g.key == "PLAY" or g.key == "MYCLUB")
		if cardsPart then
			if backFor ~= currentScreen then -- (a redraw of the same screen keeps its way back)
				backFor, backTo = currentScreen, BACK_TO[currentScreen]
				if screens.cameFrom == "SEASON" and (currentScreen == "SCOUT" or currentScreen == "TROPHIES") then backTo = "SEASON" end
			end
			home.Size = UDim2.fromOffset(104, h)
			back.Position, back.Size = UDim2.fromOffset(110, y), UDim2.fromOffset(104, h)
			back.Visible = (backTo or ownBack) ~= nil
			refreshHeader()
			return
		end
		backFor = nil
		local n = #g.tabs
		local w = n > 0 and math.min(PHONE and 104 or 158, math.floor((right - x0 - homeW - (PHONE and 4 or 14)) / n) - gap) or 0
		local pics = 0
		for i, t in ipairs(g.tabs) do
			local b = tabs[t[2]]
			b.Visible = true
			b.Position = UDim2.fromOffset(homeW + (PHONE and 8 or 22) + (i - 1) * (w + gap), y)
			b.Size = UDim2.fromOffset(w, h)
			b.Text = PHONE and t[3] or t[1]
			b.TextSize = PHONE and 12 or 15
			local sel = t[2] == lit
			b:SetAttribute("Lit", sel or nil)
			b.BackgroundColor3 = sel and COLOURS[g.key] or THEME.tab
			b.TextColor3 = sel and Color3.new(1, 1, 1) or THEME.text
			b.Font = sel and Enum.Font.GothamBlack or Enum.Font.GothamBold
			if not PHONE then
				if screens.btnIcon(b, t[2] == "SELL" and "market" or "act", t[2] == "SELL" and "spares" or t[2]) then pics += 1 end
			else
				local was, words = b:FindFirstChild("BtnIcon"), b:FindFirstChild("Label")
				if was then was:Destroy() end
				if words then words.Position = UDim2.new() end
			end
		end
		if pics > 0 and pics < n then -- a picture on every tab in the row, or on none of them
			for _, t in ipairs(g.tabs) do
				local was, words = tabs[t[2]]:FindFirstChild("BtnIcon"), tabs[t[2]]:FindFirstChild("Label")
				if was then was:Destroy() end
				if words then words.Position = UDim2.new() end
			end
		end
		refreshHeader()
	end

	-- words that shrink to fit one line
	local function fitted(parent, s, x, y, w, h, max, colour, font, align)
		local t = text(parent, s, x, y, w, h, max, colour, font or Enum.Font.GothamBlack, align or Enum.TextXAlignment.Center)
		t.TextWrapped = false
		local size = max
		while size > 9 and TextService:GetTextSize(s, size, t.Font, Vector2.new(9999, 9999)).X > w - 4 do size -= 1 end
		t.TextSize = size
		return t
	end
	local function outline(t, colour, thick)
		local o = Instance.new("UIStroke")
		o.Color = colour or Color3.new(0, 0, 0)
		o.Thickness = thick or 2
		o.Transparency = 0.25
		o.Parent = t
		return t
	end
	local function image(parent, id, x, y, w, h, fill)
		if not id or id == "" then return nil end
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency = 1
		i.Image = id
		i.ScaleType = fill and Enum.ScaleType.Crop or Enum.ScaleType.Fit
		i.Position, i.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		i.Parent = parent
		return i
	end
	local handCard = screens.handCard -- one card in the hand (set up by the BACK RULE, near the top)

	-- the big match card in the middle of the home screen, and on LEAGUE (cx, cy = its middle)
	screens.matchCard = function(cx, cy, bigW, bigH)
		-- THE BIG ONE: your next match. Your colours on one side, theirs on the other; the whole card kicks off
		local nextF
		for _, f in ipairs(manager.fixtures or {}) do if f.next then nextF = f break end end
		local over = manager.fixtures ~= nil and not nextF
		local opp
		for _, k in ipairs(Data.CLUBS) do if nextF and k.name == nextF.name then opp = k break end end
		local mine = Color3.fromRGB(0, 150, 140)
		pcall(function() mine = rgb(Data.strip(manager.style, "home").shirt) end)
		local theirs = opp and opp.kit and opp.kit.shirt and rgb(opp.kit.shirt) or over and mine or Color3.fromRGB(90, 110, 140)
		local big, bigAt = handCard("PlayNextFixture", cx, cy, bigW, bigH, 0, Color3.new(1, 1, 1))
		big.ZIndex = 3
		local atHome = not nextF or nextF.home ~= false
		local a, z = mine:Lerp(Color3.new(0, 0, 0), 0.25), theirs:Lerp(Color3.new(0, 0, 0), 0.25)
		if not atHome then a, z = z, a end
		local halves = Instance.new("UIGradient")
		halves.Rotation = 20
		halves.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.497, a), ColorSequenceKeypoint.new(0.503, z), ColorSequenceKeypoint.new(1, z) })
		halves.Parent = big
		screens.under(big, "league-head-to-head", 0, 0, bigW, bigH)
		local ring = big:FindFirstChildOfClass("UIStroke")
		if ring then ring.Color = Color3.fromRGB(255, 205, 40) end
		local U = bigH / 480 -- the big card is drawn 480 high
		local function u(n) return math.floor(n * U) end
		local head = box(big, 0, u(20), bigW, u(62), Color3.fromRGB(10, 16, 36), "Heading")
		head.BackgroundTransparency = 0.15
		fitted(head, over and "SEASON FINISHED" or "YOUR NEXT MATCH", 6, u(4), bigW - 12, u(34), PHONE and 18 or 30, Color3.new(1, 1, 1))
		fitted(head, over and "Well played, boss!" or string.format("%s  ·  %s", atHome and "AT HOME" or "AWAY", tostring(nextF and nextF.label or "LEAGUE")), 6, u(37), bigW - 12, u(22), PHONE and 11 or 16, Color3.fromRGB(255, 214, 70), Enum.Font.GothamBold)
		local bs = math.floor(math.min(bigW * 0.38, u(150)))
		local by = u(112)
		local lx, rx = math.floor(bigW * 0.26 - bs / 2), math.floor(bigW * 0.74 - bs / 2)
		pcall(function() Badge.mount(big, Data.style(manager.style), atHome and lx or rx, by, bs) end)
		if over then
			image(big, LOGO_IMAGE, rx, by, bs, bs)
		else
			pcall(function() clubBadge(big, opp or { name = tostring(nextF and nextF.name or "?"), kit = { shirt = { 90, 110, 140 } } }, atHome and rx or lx, by, bs) end)
		end
		local my, their = tostring(manager.clubName or "You"), nextF and tostring(nextF.name) or "FCG LEAGUE"
		local nameY = by + bs + u(8)
		local names = box(big, 0, nameY, bigW, u(40), Color3.fromRGB(10, 16, 36), "Names")
		names.BackgroundTransparency = 0.3
		fitted(names, atHome and my or their, 5, 0, math.floor(bigW / 2) - 24, u(40), PHONE and 13 or 19, Color3.new(1, 1, 1))
		fitted(names, atHome and their or my, math.floor(bigW / 2) + 19, 0, math.floor(bigW / 2) - 24, u(40), PHONE and 13 or 19, Color3.new(1, 1, 1))
		fitted(names, "V", math.floor(bigW / 2) - 18, 0, 36, u(40), PHONE and 15 or 24, Color3.fromRGB(255, 214, 70))
		-- ONE CLEAR GOAL (Mark, 29 Dec): what you're playing for, right over PLAY
		local goalH = not over and manager.goal and u(44) or 0
		if goalH > 0 then
			local plate = box(big, u(20), nameY + u(40) + u(12), bigW - u(40), goalH, Color3.fromRGB(10, 16, 36), "SeasonGoal")
			plate.BackgroundTransparency = 0.1
			corner(plate, PHONE and 7 or 10)
			fitted(plate, "★ " .. manager.goal, 4, 0, bigW - u(40) - 8, goalH, PHONE and 14 or 20, Color3.fromRGB(255, 214, 70)).Name = "GoalWords"
			goalH += u(4)
		end
		local playY = nameY + u(40) + u(20) + goalH
		local playH = bigH - playY - u(24)
		local play = box(big, u(20), playY, bigW - u(40), playH, Color3.fromRGB(255, 205, 40), "PlayPlate")
		corner(play, PHONE and 10 or 16)
		local gloss = Instance.new("UIGradient")
		gloss.Rotation = 90
		gloss.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(255, 180, 120))
		gloss.Parent = play
		if screens.under(play, "league-play", 0, 0, bigW - u(40), playH) then play.BackgroundTransparency = 1 end
		local word = fitted(play, over and "NEXT SEASON" or "PLAY", 6, 0, bigW - u(40) - 12, playH, over and (PHONE and 22 or 36) or (PHONE and 40 or 72), Color3.fromRGB(16, 24, 52))
		word.Name = "PlayWord"
		big.Activated:Connect(function()
			screens.startNextFixture(function(secs)
				word.TextSize = PHONE and 18 or 28
				word.Text = string.format("BREATHER: %ds", secs)
			end)
		end)
		return big, bigAt
	end

	-- A HAND OF FIVE CARDS (home and LEAGUE): the next match big in the middle, two picture cards each side.
	-- side(name, 1 / 2 / 4 / 5, colour, label, line, bubble, go, draw), then match(), then deal()
	screens.hand = function(areaTop, screen)
		local areaH = CH - areaTop - (PHONE and 8 or 18)
		local bigH = areaH
		local bigW = math.floor(math.min(bigH * 0.8, CW * 0.31))
		local cx, cy = math.floor(CW / 2), areaTop + math.floor(areaH / 2)
		local room = math.floor((CW - bigW) / 2) -- each side of the big one
		local sideW = math.floor((room - (PHONE and 26 or 60)) / 2)
		local sideH = math.floor(math.min(areaH * (PHONE and 0.84 or 0.76), sideW * 1.62))
		local x1 = math.floor(bigW / 2 + (PHONE and 9 or 18) + sideW / 2)
		local x2 = x1 + sideW + (PHONE and 7 or 16)
		local drop = PHONE and 4 or 10
		local dealt = {}

		-- a side card: a picture, a big name, what's there, and a red bubble when something's waiting
		local function side(name, order, colour, label, line, bubble, go, draw)
			local left = order <= 2
			local off = (order == 1 or order == 5) and x2 or x1
			local far = order == 1 or order == 5
			local turn = (left and -1 or 1) * (far and (PHONE and 4 or 6) or (PHONE and 2 or 3))
			local b, at = handCard(name, cx + (left and -off or off), cy + drop + (far and (PHONE and 6 or 18) or 0), sideW, sideH, turn, colour)
			local plateH = math.floor(sideH * 0.3)
			local picH = sideH - plateH
			local shade = Instance.new("UIGradient")
			shade.Rotation = 90
			shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 160))
			shade.Parent = b
			draw(b, sideW, picH)
			local plate = box(b, 0, picH, sideW, plateH, THEME.header, "Plate")
			corner(plate, PHONE and 10 or 16)
			local square = box(plate, 0, 0, sideW, math.floor(plateH / 2), THEME.header, "Square") -- only the bottom corners are round
			square.ZIndex = 0
			fitted(plate, label, 4, math.floor(plateH * 0.08), sideW - 8, math.floor(plateH * 0.5), PHONE and 18 or 30, THEME.accent).ZIndex = 2
			fitted(plate, line, 4, math.floor(plateH * 0.56), sideW - 8, math.floor(plateH * 0.34), PHONE and 11 or 16, THEME.text, Enum.Font.GothamBold).ZIndex = 2
			if bubble then
				local bw, bh = math.floor(sideW * 0.82), PHONE and 22 or 34
				local t = box(b, math.floor((sideW - bw) / 2), -math.floor(bh / 2), bw, bh, Color3.fromRGB(214, 40, 57), "Waiting")
				corner(t, bh)
				t.ZIndex = 6
				fitted(t, bubble, 4, 0, bw - 8, bh, PHONE and 12 or 18, Color3.new(1, 1, 1)).ZIndex = 7
			end
			b.Activated:Connect(function() if not locked then go() end end)
			table.insert(dealt, { b, at })
			return b
		end
		local function match()
			local big, bigAt = screens.matchCard(cx, cy, bigW, bigH)
			table.insert(dealt, 3, { big, bigAt })
			for _, d in ipairs(big:GetDescendants()) do
				if d:IsA("GuiObject") then d.Active = false end
			end
		end
		return { side = side, match = match, deal = function() screens.deal(dealt, screen) end }
	end
	-- the cards come up onto the table when you arrive (not when the screen just redraws). cards = { { card, its place }, ... }
	screens.deal = function(cards, screen)
		if screens.cameFrom == screen or GuiService.ReducedMotionEnabled then return end
		for i, d in ipairs(cards) do
			d[1].Position = UDim2.fromOffset(math.floor(CW / 2), CH + d[1].Size.Y.Offset)
			TweenService:Create(d[1], TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.06), { Position = d[2] }):Play()
		end
	end

	screens.CLUB = function()
		screens.clubRoom(Color3.fromRGB(150, 155, 170)) -- behind the hand: your club's picture

		-- along the top: how you're doing (left), the small things (right)
		local topY, topH = PHONE and 4 or 12, 44
		local small = {}
		local function little(name, words, w, colour, ink, go)
			table.insert(small, { name, words, w, colour, ink, go })
		end
		-- EXTRAS (GPT's #91, Mark 27 Dec: "Aye"): medals, looks and feedback wait behind one button and come up where the form strip is.
		-- MISSIONS stays out, so nobody forgets it's there.
		local extras, toggleExtras = {}, nil
		local function extra(name, words, w, colour, ink, go)
			table.insert(extras, { name, words, w, colour, ink, go })
		end
		if manager.missions and manager.missions.list then
			local n = 0
			for _, x in ipairs(manager.missions.list) do if x.done then n += 1 end end
			little("MissionsButton", string.format("MISSIONS %d/%d", n, #manager.missions.list), PHONE and 96 or 166, THEME.panel2, THEME.text, function() show("MISSIONS") end)
		end
		if manager.achievements and manager.achievements.total then
			local n = 0
			for _ in pairs(manager.achievements.earned or {}) do n += 1 end
			extra("AchievementsButton", string.format("MEDALS %d/%d", n, manager.achievements.total), PHONE and 96 or 150, THEME.panel2, THEME.text, function() show("ACHIEVEMENTS") end)
		end
		if screens.LOOKS then
			extra("MenuLooksShop", PHONE and "SHOP" or "LOOKS SHOP", PHONE and 60 or 130, THEME.panel2, THEME.text, function() show("LOOKS") end)
		end
		extra("FeedbackButton", PHONE and "IDEAS" or "FEEDBACK", PHONE and 60 or 130, THEME.alt, THEME.text, function() screens.openFeedback() end)
		extra("SoundButton", screens.sound and screens.sound.off and "SOUND: OFF" or "SOUND: ON", PHONE and 60 or 130, THEME.panel2, THEME.text, function() if screens.sound then screens.sound.set(not screens.sound.off, true) end end)
		little("HomeExtras", "EXTRAS", PHONE and 76 or 120, THEME.panel2, THEME.text, function() toggleExtras() end)
		little("HowToPlay", "HELP", PHONE and 56 or 100, THEME.accent, THEME.header, function() if startTutorial then startTutorial() end end)
		local gap = PHONE and 5 or 8
		local x = CW - (PHONE and 8 or 16)
		local function place1(d, bx, w)
			local b = btn(content, d[2], bx, topY, w, topH, d[4], PHONE and 12 or 15, d[5])
			b.Name = d[1]
			b.TextWrapped = true
			local pic = ({ MissionsButton = "MISSIONS", AchievementsButton = "ACHIEVEMENTS", MenuLooksShop = "LOOKS", FeedbackButton = "FEEDBACK" })[d[1]]
			if pic then screens.btnIcon(b, "act", pic) end
			b.Activated:Connect(function() if not locked then d[6]() end end)
			return b
		end
		local toggle
		for i = #small, 1, -1 do
			local d = small[i]
			x -= d[3]
			local b = place1(d, x, d[3])
			if d[1] == "HomeExtras" then toggle = b end
			x -= gap
		end
		local place
		for i, row in ipairs(manager.ranking or {}) do if row.name == manager.clubName then place = i break end end
		local pad = PHONE and 8 or 16
		local strip = box(content, pad, topY, math.max(60, math.min(x - pad - 4, PHONE and 340 or 520)), topH, THEME.header, "HowYoureDoing")
		local each = math.min(PHONE and 130 or 190, math.floor((x - pad - gap * (#extras - 1)) / #extras))
		for i, d in ipairs(extras) do
			extras[i] = place1(d, pad + (i - 1) * (each + gap), each)
			extras[i].Visible = false
		end
		local open = false
		toggleExtras = function()
			open = not open
			strip.Visible = not open
			for _, b in ipairs(extras) do b.Visible = open end
			toggle.Text = open and "CLOSE" or "EXTRAS"
		end
		strip.BackgroundTransparency = 0.15
		corner(strip, 8)
		local s = manager.season
		local ending = place and ({ "st", "nd", "rd" })[place] or "th"
		local placeText = place and s and string.format("%d%s IN DIVISION %s", place, ending, tostring(s.division or "")) or "READY TO PLAY"
		local dots = math.min(5, #history)
		local dot = PHONE and 16 or 26
		local dotsW = dots * (dot + 4) + 6
		local tw = strip.Size.X.Offset - 16 - dotsW
		if tw < 110 then dots, dotsW, tw = 0, 0, strip.Size.X.Offset - 16 end
		-- Keep the league place and show one achievable daily objective where the player lands.
		local daily = manager.missions
		local tip
		if daily and daily.list then
			for _,m in ipairs(daily.list) do
				if not m.done and m.name and m.need and m.coins then
					tip = string.format("%s  %d/%d  +%d coins", m.name, m.have or 0, m.need, m.coins)
					break
				end
			end
			if daily.bonus then tip = "New missions tomorrow" end
		end
		if tw < 185 then tip = nil end
		fitted(strip, placeText, 8, 0, tw, tip and 23 or topH, PHONE and 14 or 20, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Left).Name = "LeaguePlace"
		if tip then
			local t = fitted(strip,tip,8,22,tw,20,PHONE and 12 or 15,THEME.text,Enum.Font.GothamBold,Enum.TextXAlignment.Left)
			t.Name = "NextMission"
			t.TextTruncate = Enum.TextTruncate.AtEnd
		end
		for i = 1, dots do -- your last few results, newest on the right
			local m = history[dots - i + 1]
			local r = m.pens or m.scored > m.conceded and "W" or m.scored < m.conceded and "L" or "D"
			local b = box(strip, strip.Size.X.Offset - dotsW + (i - 1) * (dot + 4), math.floor((topH - dot) / 2), dot, dot, r == "W" and THEME.good or r == "L" and THEME.bad or THEME.draw, "Form")
			corner(b, 5)
			if screens.under(b, r == "W" and "league-win" or r == "L" and "league-loss" or "league-draw", 0, 0, dot, dot) then b.BackgroundTransparency = 1 end
			text(b, r, 0, 0, dot, dot, PHONE and 11 or 16, Color3.fromRGB(14, 20, 38), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		end

		-- the hand
		local hand = screens.hand(topY + topH + (PHONE and 8 or 16), "CLUB")
		local side = hand.side

		-- YOUR TEAM: the best man in your eleven, on his own card
		local best
		for _, k in ipairs(team and team.slots or {}) do
			local e = Data.BY_KEY[k]
			if e and e.player and (not best or (e.player.ovr or 0) > (best.player.ovr or 0)) then best = e end
		end
		best = best or meEntry
		local hurt = 0
		for _, k in ipairs(team and team.slots or {}) do if (injuries[k] or 0) > 0 then hurt += 1 end end
		side("MenuTEAM", 1, COLOURS.TEAM, "YOUR TEAM", "Pick who plays", hurt > 0 and hurt .. " CAN'T PLAY" or nil, function() show("TACTICS") end, function(b, w, h)
			if not best then return end
			local ch = math.floor(h * 0.92)
			local cw = math.floor(ch * 2 / 3)
			if cw > w - 14 then cw = w - 14 ch = math.floor(cw * 1.5) end
			local rec = collection[best.key]
			local c = makeCard(best, rec and (rec.shiny or 0) > 0 or false, UDim2.fromOffset(cw, ch))
			c.Position = UDim2.fromOffset(math.floor((w - cw) / 2), math.floor((h - ch) / 2) + 2)
			c.Parent = b
		end)
		-- PACKS
		local waiting = 0
		for _, n in pairs(tierPacks) do waiting += n end
		side("MenuCARDS", 2, COLOURS.CARDS, "PACKS", "Open, buy, sell", waiting > 0 and waiting .. " TO OPEN!" or nil, function() show("PACKS") end, function(b, w, h)
			local burst = image(b, PACK_ART.burstShiny, -math.floor(w * 0.1), 0, math.floor(w * 1.2), h)
			if burst then burst.ImageTransparency = 0.45 end
			image(b, PACK_ART.wrapper, 6, 6, w - 12, h - 10)
		end)
		-- YOUR CLUB: your ground as it is now, your badge over it
		local lv, all = 0, #upgrades > 0
		for _, u in ipairs(upgrades) do
			if u.id == "stands" then lv = u.level or 0 end
			all = all and (u.level or 0) >= (u.max or 0)
		end
		side("MenuMYCLUB", 4, COLOURS.MYCLUB, "YOUR CLUB", "Ground, kit, badge", nil, function() show(PHONE and "MYCLUB" or "GROUND") end, function(b, w, h)
			local g = image(b, Data.art("ground-" .. (all and 6 or math.clamp(lv, 0, 4) + 1)), 0, 0, w, h, true)
			if g then corner(g, PHONE and 10 or 16) end
			local size = math.floor(math.min(w, h) * 0.56)
			Badge.mount(b, Data.style(manager.style), math.floor((w - size) / 2), math.floor((h - size) / 2), size)
		end)
		-- GAME MODES (it was MORE GAMES: Mark, 29 Dec, "seems like I'm advertising different games")
		side("MenuPLAY", 5, COLOURS.PLAY, "GAME MODES", "League, cups, friendlies", nil, function() show("HUB") end, function(b, w, h)
			image(b, Data.art("hub-cups"), 6, 6, w - 12, h - 10)
		end)

		hand.match() -- THE BIG ONE: your next match
		hand.deal()
	end
end)()

------------------------------------------------------------
-- FEEDBACK (branch feedback): a button at the bottom of the side menu for everyone. Ideas, wants and
-- bug reports go to the server (src/FeedbackServer.lua, DataStore Feedback_v1). The game's owner also
-- gets an INBOX on the FEEDBACK screen. One function, so no new locals in the main chunk.
------------------------------------------------------------
;(function()
	local F = { view = "form", kind = nil, draft = "", msg = nil, good = false, showDone = false, back = "CLUB", token = 0 }
	local KINDS = {
		{ "idea", "💡 IDEA", "FeedbackIdea", Color3.fromRGB(255, 204, 0) },
		{ "want", "🙏 I WANT...", "FeedbackWant", Color3.fromRGB(90, 170, 255) },
		{ "bug", "🐞 SOMETHING'S BROKEN", "FeedbackBug", Color3.fromRGB(230, 90, 90) },
	}
	local TAGS = { idea = "IDEA", want = "I WANT", bug = "BROKEN" }
	local function isOwner()
		return localPlayer.UserId == 8083398768 or (game.CreatorType == Enum.CreatorType.User and localPlayer.UserId == game.CreatorId)
	end
	local function remote()
		if not F.remote then F.remote = remotes:WaitForChild("Feedback", 5) end
		return F.remote
	end
	local function ask(req)
		local r = remote()
		if not r then return { ok = false, message = "Feedback isn't switched on yet." } end
		local ok, out = pcall(function() return r:InvokeServer(req) end)
		if ok and type(out) == "table" then return out end
		return { ok = false, message = "Couldn't reach the server. Try again later." }
	end

	-- opened by the FEEDBACK button on the home screen
	screens.openFeedback = function()
		if locked then return end
		if currentScreen ~= "FEEDBACK" then F.back = currentScreen end
		F.view = "form"
		show("FEEDBACK")
	end

	local function goBack()
		local to = F.back
		if not to or to == "FEEDBACK" or to == "MATCH" or to == "OPENING" or to == "NEWCLUB" or to == "WELCOME" or not screens[to] then to = "CLUB" end
		if not pcall(show, to) then show("CLUB") end
	end

	local function form()
		title(content, "FEEDBACK")
		screens.backButton(content, "FeedbackBack", goBack)
		local m = PHONE and 12 or 24
		if isOwner() then
			local w, h = PHONE and 96 or 140, PHONE and 30 or 40
			local inbox = btn(content, "INBOX", CW - w * 2 - (PHONE and 16 or 32), PHONE and 3 or 8, w, h, THEME.accent, PHONE and 15 or 18, THEME.header)
			inbox.Name = "FeedbackInbox"
			inbox.Activated:Connect(function()
				if locked then return end
				F.view, F.msg = "inbox", nil
				show("FEEDBACK")
			end)
		end
		text(content, "Tell us what you think!", m, PHONE and 36 or 58, CW - m * 2, PHONE and 22 or 36, PHONE and 17 or 26, THEME.accent, Enum.Font.GothamBlack)
		local by, bh, gap = PHONE and 62 or 104, PHONE and 38 or 60, PHONE and 8 or 12
		local bw = math.floor((CW - m * 2 - gap * 2) / 3)
		for i, k in ipairs(KINDS) do
			local on = F.kind == k[1]
			local b = btn(content, k[2], m + (i - 1) * (bw + gap), by, bw, bh, on and k[4] or THEME.panel2, PHONE and 13 or 20, on and THEME.header or THEME.text)
			b.Name = k[3]
			b.TextWrapped = true
			b.Activated:Connect(function()
				if locked then return end
				F.kind, F.msg = k[1], nil
				show("FEEDBACK")
			end)
		end
		local boxY, boxH = by + bh + (PHONE and 6 or 14), PHONE and 110 or 220
		local input = Instance.new("TextBox")
		input.Name = "FeedbackBox"
		input.Position = UDim2.fromOffset(m, boxY)
		input.Size = UDim2.fromOffset(CW - m * 2, boxH)
		input.BackgroundColor3 = THEME.panel2
		input.TextColor3 = THEME.text
		input.PlaceholderText = F.kind and "Type it here..." or "Pick one above, then type it here..."
		input.PlaceholderColor3 = THEME.dim
		input.Font = Enum.Font.GothamBold
		input.TextSize = PHONE and 15 or 20
		input.MultiLine = true
		input.TextWrapped = true
		input.ClearTextOnFocus = false
		input.TextXAlignment = Enum.TextXAlignment.Left
		input.TextYAlignment = Enum.TextYAlignment.Top
		input.Text = F.draft
		input.Parent = content
		corner(input, 6)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 6)
		pad.Parent = input
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Color = THEME.accent
		edge.Thickness = 1.5
		edge.Parent = input
		local rowY = boxY + boxH + 4
		local counter = text(content, "", CW - m - 90, rowY, 90, PHONE and 18 or 24, PHONE and 12 or 16, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		counter.Name = "FeedbackCount"
		text(content, "Don't put your real name, address or passwords in here.", m, rowY, CW - m * 2 - 100, PHONE and 18 or 24, PHONE and 12 or 16, THEME.dim)
		local function count()
			local s = input.Text
			local n = utf8.len(s) or #s
			if n > 300 then
				local cut = utf8.offset(s, 301)
				input.Text = cut and s:sub(1, cut - 1) or s:sub(1, 300)
				return
			end
			F.draft = s
			counter.Text = n .. " / 300"
			counter.TextColor3 = n >= 280 and THEME.draw or THEME.dim
		end
		input:GetPropertyChangedSignal("Text"):Connect(count)
		count()
		local sy = rowY + (PHONE and 22 or 34)
		local sw, sh = PHONE and 140 or 260, PHONE and 40 or 60
		local status = text(content, F.msg or "", m + sw + 16, sy, CW - m * 2 - sw - 16, sh, PHONE and 14 or 20, F.good and THEME.good or THEME.text, Enum.Font.GothamBold)
		status.Name = "FeedbackStatus"
		local send = btn(content, "SEND", m, sy, sw, sh, THEME.accent, PHONE and 18 or 24, THEME.header)
		send.Name = "FeedbackSend"
		send.Activated:Connect(function()
			if locked or F.sending then return end
			if not F.kind then
				status.Text, status.TextColor3 = "Pick IDEA, I WANT... or SOMETHING'S BROKEN first.", THEME.draw
				return
			end
			F.sending = true
			status.Text, status.TextColor3 = "Sending...", THEME.dim
			local r = ask({ action = "send", kind = F.kind, text = input.Text, screen = F.back or "" })
			F.sending = false
			F.msg, F.good = r.message or "", r.ok == true
			if r.ok then F.draft, F.kind = "", nil end
			if currentScreen == "FEEDBACK" and F.view == "form" then show("FEEDBACK") end
		end)
	end

	local function inbox()
		title(content, "FEEDBACK INBOX")
		screens.backButton(content, "FeedbackBack", function()
			F.view, F.msg = "form", nil
			show("FEEDBACK")
		end)
		local m = PHONE and 8 or 16
		local w, h = PHONE and 110 or 160, PHONE and 30 or 40
		local toggle = btn(content, F.showDone and "HIDE DONE" or "SHOW DONE", CW - (PHONE and 96 or 140) - w - (PHONE and 16 or 32), PHONE and 3 or 8, w, h, THEME.panel2, PHONE and 14 or 17)
		toggle.Name = "FeedbackShowDone"
		toggle.Activated:Connect(function()
			if locked then return end
			F.showDone = not F.showDone
			show("FEEDBACK")
		end)
		local top = PHONE and 38 or 56
		local status = text(content, F.msg or "Loading...", m, top, CW - m * 2, PHONE and 20 or 26, PHONE and 13 or 17, THEME.dim, Enum.Font.GothamBold)
		status.Name = "FeedbackStatus"
		local list = scroller(content, m, top + (PHONE and 24 or 32), CW - m * 2, CH - top - (PHONE and 28 or 40))
		list.Name = "FeedbackList"
		F.token += 1
		local token = F.token
		task.spawn(function()
			local r = ask({ action = "inbox", showDone = F.showDone })
			if token ~= F.token or currentScreen ~= "FEEDBACK" or not list.Parent then return end
			if not r.ok then
				status.Text = r.message or "Couldn't open the inbox."
				return
			end
			status.Text = string.format("%d not done · %d kept%s", r.open or 0, r.total or 0, F.msg and ("   " .. F.msg) or "")
			if #(r.entries or {}) == 0 then
				text(list, F.showDone and "Nothing here yet." or "All done! Nothing new.", 0, 0, CW - m * 2 - 12, 40, PHONE and 14 or 18, THEME.dim)
				return
			end
			local rowW = CW - m * 2 - 12
			local doneW = PHONE and 80 or 110
			local size = PHONE and 13 or 16
			for i, e in ipairs(r.entries) do
				local words = TextService:GetTextSize(e.text or "", size, Enum.Font.Gotham, Vector2.new(rowW - doneW - 24, 2000)).Y
				local rowH = math.max(PHONE and 56 or 70, (PHONE and 24 or 30) + words + 10)
				local row = box(list, 0, 0, rowW, rowH, i % 2 == 0 and THEME.rowB or THEME.rowA, "FeedbackRow")
				row.LayoutOrder = i
				local colour = (e.kind == "bug" and KINDS[3][4]) or (e.kind == "want" and KINDS[2][4]) or KINDS[1][4]
				local tag = text(row, TAGS[e.kind] or "IDEA", 8, 4, PHONE and 62 or 80, PHONE and 18 or 22, PHONE and 11 or 13, THEME.header, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
				tag.BackgroundTransparency = 0
				tag.BackgroundColor3 = colour
				corner(tag, 4)
				local when = (tonumber(e.t) or 0) > 0 and os.date("%d %b %H:%M", e.t) or ""
				local about = string.format("%s · %s · LV %d · %s · %s · v%d", e.name or "", e.club ~= "" and e.club or "-", e.level or 0, when, e.screen ~= "" and e.screen or "-", e.version or 0)
				local line = text(row, about, (PHONE and 62 or 80) + 16, 4, rowW - doneW - (PHONE and 62 or 80) - 32, PHONE and 18 or 22, PHONE and 11 or 14, THEME.dim, Enum.Font.GothamBold)
				line.TextWrapped = false
				line.TextTruncate = Enum.TextTruncate.AtEnd
				local body = text(row, e.text or "", 8, PHONE and 24 or 30, rowW - doneW - 24, words + 4, size, e.done and THEME.dim or THEME.text)
				body.TextYAlignment = Enum.TextYAlignment.Top
				local d = btn(row, e.done and "UNDO" or "DONE", rowW - doneW - 8, 8, doneW, PHONE and 30 or 40, e.done and THEME.panel2 or THEME.good, PHONE and 13 or 16, e.done and THEME.text or THEME.header)
				d.Name = "FeedbackDone"
				screens.btnIcon(d, "act", e.done and "undo" or "done")
				d.Activated:Connect(function()
					if locked or F.sending then return end
					F.sending = true
					local res = ask({ action = "done", id = e.id, done = not e.done })
					F.sending = false
					F.msg = res.message
					if currentScreen == "FEEDBACK" and F.view == "inbox" then show("FEEDBACK") end
				end)
			end
		end)
	end

	screens.FEEDBACK = function()
		if F.view == "inbox" and isOwner() then inbox() else form() end
	end
end)()

closeB.MouseButton1Click:Connect(function()
	if not locked then -- stay put while a pack or match is playing out
		setWindowOpen(false)
	end
end)

------------------------------------------------------------
-- NOTICES: little messages in the corner, even with the window shut
------------------------------------------------------------
local noticeGui = Instance.new("ScreenGui")
noticeGui.Name = "Notices"
noticeGui.ResetOnSpawn = false
noticeGui.DisplayOrder = 5
noticeGui.Parent = playerGui
-- GPT's notice pictures (Data.ART notice-<kind>): on the left of the words, by what the words are about
screens.noticeArt = function(f, words, kind, x, y, size, wide)
	local m = string.lower(words.Text)
	local function has(...)
		for _, w in ipairs({ ... }) do if string.find(m, w, 1, true) then return true end end
		return false
	end
	kind = kind or has("trade", "swap") and "trade" or has("final") and "final" or has("cup is", "sign-up", "sign up") and "signup"
		or has("coins", "pack", "prize", "won ", "trophy", "gold star") and "prize" or has("challenge", "derby", "match") and "kickoff" or "news"
	local image = Data.art("notice-" .. kind)
	if image == "" then return end
	local p = picture(f, image, x, y, size, size, "NoticePicture")
	if kind == "kickoff" then screens.cellOn(p, "ref-kickoff") end
	if p then p.ZIndex = 2 end
	words.Position = UDim2.fromOffset(x + size + 10, words.Position.Y.Offset)
	words.Size = UDim2.fromOffset((wide or 380) - 12 - x - size - 10, words.Size.Y.Offset)
	words.TextScaled = true
	if wide then return end -- (a small one has set its own size of letters)
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 16
	cap.Parent = words
end
-- Small on a phone, so it doesn't sit over the town (Mark, 2 Jan): 250 by 46 there, 300 by 60 on a computer. The stamp race says
-- something at every post: its new message takes the place of the last one.
local function notice(message)
	local w, h = PHONE and 250 or 300, PHONE and 46 or 60
	local trail = string.match(message, "%d/8 ") ~= nil or string.find(message, "All 8 stamps", 1, true) ~= nil
	-- the first free place down the side: two that came together used to land on top of each other, hiding the first
	local used, oldest, top, low = {}, nil, 0, 0
	for _, n in ipairs(noticeGui:GetChildren()) do
		if n.Name == "Notice" then
			if trail and n:GetAttribute("Trail") then
				n:Destroy()
			else
				used[n:GetAttribute("Place") or 0] = true
				if n:GetAttribute("Place") == 0 then oldest = n end
			end
		elseif n.Name == "ActionNotice" then
			top, low = n:GetAttribute("Top") or 116, n:GetAttribute("Foot") or 240
		end
	end
	local step = h + 6
	if low > 0 then
		for k = 0, 9 do
			if 16 + k * step + h > top and 16 + k * step < low then used[k] = true end
		end
	end
	local place, places = 0, math.max(1, math.floor((noticeGui.AbsoluteSize.Y - 16) / step))
	while used[place] and place < places do place += 1 end
	if place >= places then
		place = 0
		if oldest then oldest:Destroy() end
	end
	local f = Instance.new("Frame")
	f.Name = "Notice"
	f:SetAttribute("Place", place)
	if trail then f:SetAttribute("Trail", true) end
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -16, 0, 16 + place * step)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = THEME.header
	f.BorderSizePixel = 0
	f.Parent = noticeGui
	corner(f, 8)
	local t = text(f, message, 10, 4, w - 20, h - 8, PHONE and 13 or 15, THEME.text, Enum.Font.GothamBold)
	t.Name = "NoticeText"
	t.TextWrapped = true
	t.TextScaled = true -- (long ones get smaller, never cut off)
	local most = Instance.new("UITextSizeConstraint")
	most.MaxTextSize = PHONE and 13 or 15
	most.Parent = t
	screens.noticeArt(f, t, nil, 6, 5, h - 10, w)
	task.delay(7, function()
		f:Destroy()
	end)
end
-- Use the same two-button card as a cup tie. Timeout never chooses a reward.
-- Any numbered post can show the same unclaimed offer again today.
NoticeEvent.OnClientEvent:Connect(function(message,offer)
	if type(offer)~="table" or not offer.stampDay then notice(message) return end
	local u=screens.duel
	if locked or not u or not u.askCard or u.card then
		notice("Prize ready! Visit any stamp post today to choose.")
		return
	end
	local function pick(choice)
		task.defer(function()
			local ok,result=pcall(function()
				return remotes.ClubAction:InvokeServer("stampPrize",{day=offer.stampDay,choice=choice})
			end)
			notice(ok and result and result.message or "Visit a stamp post to check your prize.")
		end)
	end
	for _,n in ipairs(noticeGui:GetChildren()) do if n.Name=="Notice" then n:Destroy() end end -- (nothing under the card)
	u.askCard("StampPrize","PICK YOUR DAILY PRIZE",message.."\nChoose one!",
		offer.coins.." COINS","1 MATCHDAY PACK",45,function() pick("coins") end,function() pick("pack") end)
	local card=u.card
	if card then
		local coins,pack=card:FindFirstChild("Yes"),card:FindFirstChild("No")
		if coins and pack then
			coins.NextSelectionRight,pack.NextSelectionLeft=pack,coins
			local input=game:GetService("UserInputService"):GetLastInputType()
			if input.Name:match("^Gamepad") then GuiService.SelectedObject=coins end
		end
	end
end)


-- A notice with a button (JOIN a server cup, WATCH the final), a bit lower than the others
local function actionNotice(message, label, go, seconds, kind)
	local w, h, top = PHONE and 290 or 380, PHONE and 96 or 124, PHONE and 68 or 116
	local f = Instance.new("Frame")
	f.Name = "ActionNotice"
	f:SetAttribute("Kind", kind)
	f:SetAttribute("Top", top) -- (the plain messages keep clear of it)
	f:SetAttribute("Foot", top + h)
	f.Active = true -- a near miss on its buttons doesn't press what's behind
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -16, 0, top)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = THEME.header
	f.BorderSizePixel = 0
	f.Parent = noticeGui
	corner(f, 8)
	local ring = Instance.new("UIStroke")
	ring.Color = THEME.accent
	ring.Thickness = 2
	ring.Parent = f
	local words = text(f, message, 10, 5, w - 20, PHONE and 44 or 62, PHONE and 13 or 16, THEME.text, Enum.Font.GothamBold)
	words.TextScaled = true
	local most = Instance.new("UITextSizeConstraint")
	most.MaxTextSize = PHONE and 13 or 16
	most.Parent = words
	screens.noticeArt(f, words, kind, 8, 6, PHONE and 42 or 60, w)
	local bw, bh = math.floor((w - 32) / 2), PHONE and 38 or 42
	local b = btn(f, label, 12, h - bh - 8, bw, bh, THEME.accent, PHONE and 15 or 17, THEME.header)
	b.Name = "NoticeButton"
	local x = btn(f, "LATER", 20 + bw, h - bh - 8, bw, bh, THEME.panel2, PHONE and 14 or 15)
	-- the notice layer stacks by ZIndex across the whole screen, so lift the buttons' skins above the frame
	for _, button in ipairs({ b, x }) do
		for _, part in ipairs(button:GetChildren()) do
			if part:IsA("GuiObject") then
				part.ZIndex = part.Name == "Label" and 3 or 2
			end
		end
	end
	local gone = false
	local function close()
		if not gone then
			gone = true
			f:Destroy()
		end
	end
	b.MouseButton1Click:Connect(function()
		close()
		go()
	end)
	x.MouseButton1Click:Connect(close)
	task.delay(seconds or 20, close)
end

-- COMPETITIONS: news from the server cup (sign-ups, results, the final). Found here so a
-- missing Competitions module on the server just means no cups.
task.spawn(function()
	compRemote = remotes:WaitForChild("Competition", 60)
	local news = remotes:WaitForChild("CompetitionNews", 60)
	if not news then
		return
	end
	local function watchFinal()
		if locked then
			notice("Finish what you're doing first, then press WATCH FINAL on the CUPS screen.")
			return
		end
		locked = true
		local r = compAsk("watch")
		locked = false
		if r and r.match then
			setWindowOpen(true)
			show("MATCH", r.match)
		end
	end
	news.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		if info.kind == "cup" then
			latestCup = info.cup
			if info.cup and (info.cup.joined or info.cup.phase ~= "signup") then -- he's in, or it's too late: JOIN goes
				for _, n in ipairs(noticeGui:GetChildren()) do
					if n.Name == "ActionNotice" and n:GetAttribute("Kind") == "signup" then n:Destroy() end
				end
			end
			if currentScreen == "CUPS" and not locked and gui.Enabled then
				show("CUPS")
			end
		elseif info.kind == "signup" then
			actionNotice(string.format("%s started a SERVER CUP! Join with your saved team. Sign-ups close in %d s.", info.by or "Someone", info.seconds or 90),
				"JOIN", function()
					local r = compAsk("join")
					notice(r and r.message or "Couldn't join. Try the CUPS screen.")
				end, info.seconds or 90, "signup")
		elseif info.kind == "tie" then
			-- your own cup tie: play it, or let your team get on with it (no answer = the same as NO)
			screens.duel.askCard("CupTie", "YOUR CUP TIE!", string.format("%s %s against %s. Do you want to play it?", info.cup or "Server Cup", info.round or "tie", info.foe or "?"),
				"PLAY!", "PLAY IT FOR ME", info.seconds, function()
					if locked then notice("Finish what you're doing first, then press PLAY!") return false end
					task.spawn(function()
						local r = compAsk("tieYes")
						if r and r.message and r.message ~= "Kick off!" then notice(r.message) end
					end)
				end, function() task.spawn(compAsk, "tieNo") end)
		elseif info.kind == "finalSoon" then
			notice(string.format("Server Cup final at League Arch in %d s: %s v %s!", info.seconds or 30, info.home or "?", info.away or "?"))
		elseif info.kind == "final" then
			actionNotice(string.format("The Server Cup final is kicking off at League Arch: %s v %s!", info.home or "?", info.away or "?"), "WATCH", watchFinal, 45, "final")
		end
	end)
end)

------------------------------------------------------------
-- FACE-TO-FACE TRADING (job 4c). Server: TradeServer (ServerScriptService), rules: TradeRules
-- (ReplicatedStorage, the same code the server uses). A TRADE prompt over every other player (made
-- on your own screen), a request card with ACCEPT / DECLINE / BLOCK, and the trade window: both
-- tables, your spares and their album, READY / CONFIRM, HELD while the referee has it, YOU GIVE /
-- YOU GET, and the cards flying across at the end. TRADE HISTORY and the requests ON/OFF setting
-- are on MARKET > TRADE & SELL. Missing module or remotes = none of this, everything else runs.
-- All in one function: StickerBook's main chunk is at Luau's 200-local limit.
------------------------------------------------------------
;(function()
local F = { gui = nil, view = nil, tab = "MINE", albums = {}, got = 0, open = false }
task.spawn(function()
	local okR, Rules = pcall(function() return require(ReplicatedStorage:WaitForChild("TradeRules", 60)) end)
	local fn = remotes:WaitForChild("FaceTrade", 60)
	local ev = remotes:WaitForChild("FaceTradeEvent", 60)
	if not okR or type(Rules) ~= "table" or not fn or not ev then
		return
	end
	local okS, Show = pcall(function() return require(ReplicatedStorage:FindFirstChild("PackShow")) end)
	local function sound(name)
		if okS and type(Show) == "table" and Show.playLocal then pcall(Show.playLocal, name) end
	end
	local function ask(what, value)
		local ok, r = pcall(function() return fn:InvokeServer(what, value) end)
		return ok and type(r) == "table" and r or { message = "Please try again in a moment." }
	end
	local TIER_COLOUR = { [1] = Color3.fromRGB(150, 160, 185), [2] = Color3.fromRGB(120, 200, 140), [3] = Color3.fromRGB(80, 170, 255),
		[4] = Color3.fromRGB(190, 120, 255), [5] = Color3.fromRGB(255, 204, 0), [6] = Color3.fromRGB(255, 120, 60) }
	local function tierWords(tier)
		return Rules.NAMES[tier] or "?"
	end
	-- "Lionel Messy ★★★★★ 5-STAR, plain, LV 1" (a traded copy is always a plain spare: its XP stays on the one you keep)
	local function cardWords(key, long)
		local e = Data.BY_KEY[key]
		if not e then return key end
		local tier = Rules.tierOf(e)
		if not long then return e.player.name .. "  " .. string.rep("★", e.stars) end
		return string.format("%s (%s)  %s  %s, plain, LV 1", e.player.name, e.edition or e.club.name, string.rep("★", e.stars), tierWords(tier))
	end
	local function lotWords(cards, coinsIn, long)
		local parts = {}
		for _, c in ipairs(cards or {}) do
			table.insert(parts, (c.n > 1 and (c.n .. " x ") or "") .. cardWords(c.key, long))
		end
		if (coinsIn or 0) > 0 then table.insert(parts, coinsIn .. " coins") end
		return #parts > 0 and table.concat(parts, long and "\n" or ",  ") or "nothing"
	end
	local function lift(button)
		for _, part in ipairs(button:GetChildren()) do
			if part:IsA("GuiObject") then part.ZIndex = part.Name == "Label" and 3 or 2 end
		end
	end
	local function isPhone()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return math.min((vp.X - 10) / 1280, (vp.Y - 70) / 660) < 0.72
	end

	------------------------------------------------------------
	-- THE REQUEST CARD: ACCEPT / DECLINE / BLOCK
	------------------------------------------------------------
	local requestCard
	local function dropRequest()
		if requestCard then requestCard:Destroy() requestCard = nil end
	end
	local function showRequest(from, seconds)
		dropRequest()
		local f = Instance.new("Frame")
		f.Name = "TradeRequest"
		f.Active = true
		f.AnchorPoint = isPhone() and Vector2.new(.5,.5) or Vector2.new(1, 0)
		f.Position = isPhone() and UDim2.fromScale(.5,.5) or UDim2.new(1, -16, 0, 250)
		f.Size = UDim2.fromOffset(380, 132)
		f.BackgroundColor3 = THEME.header
		f.BorderSizePixel = 0
		f.Parent = noticeGui
		if isPhone() then
			local fitRequest = Instance.new("UIScale")
			fitRequest.Scale = math.clamp(math.min((noticeGui.AbsoluteSize.X - 12)/380, (noticeGui.AbsoluteSize.Y - 12)/132), .3, 1.15)
			fitRequest.Parent = f
		end
		corner(f, 8)
		local ring = Instance.new("UIStroke")
		ring.Color = THEME.good
		ring.Thickness = 2
		ring.Parent = f
		requestCard = f
		-- league art: the trade offer picture beside the words
		local offerPic = Instance.new("ImageLabel")
		offerPic.Name = "TradeOfferPicture"
		offerPic.BackgroundTransparency = 1
		offerPic.Image = "rbxassetid://110068659393975"
		offerPic.ScaleType = Enum.ScaleType.Fit
		offerPic.Position = UDim2.fromOffset(10, 6)
		offerPic.Size = UDim2.fromOffset(64, 64)
		offerPic.Parent = f
		text(f, (from.name or "Someone") .. " wants to TRADE cards with you!", 82, 6, 286, 64, 17, THEME.text, Enum.Font.GothamBold)
		local function answer(yes, block)
			if requestCard ~= f then return end
			if yes and locked then notice("Finish what you're doing first, then press ACCEPT.") return end
			dropRequest()
			local r = ask("answer", { id = from.id, yes = yes, block = block })
			if r.message then notice(r.message) end
		end
		local a = btn(f, "ACCEPT", 12, 78, 120, 42, THEME.accent, 17, THEME.header)
		a.Name = "TradeAccept"
		local d = btn(f, "DECLINE", 138, 78, 120, 42, THEME.panel2, 15)
		d.Name = "TradeDecline"
		local b = btn(f, "BLOCK", 264, 78, 104, 42, THEME.bad, 15)
		b.Name = "TradeBlock"
		screens.btnIcon(a, "act", "done")
		screens.btnIcon(b, "act", "block")
		for _, x in ipairs({ a, d, b }) do lift(x) end
		a.MouseButton1Click:Connect(function() answer(true) end)
		d.MouseButton1Click:Connect(function() answer(false) end)
		b.MouseButton1Click:Connect(function() answer(false, true) end)
		task.delay(seconds or 20, function() if requestCard == f then dropRequest() end end)
	end

	------------------------------------------------------------
	-- THE TRADE WINDOW
	------------------------------------------------------------
	local sg = Instance.new("ScreenGui")
	sg.Name = "FaceTradeGui"
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 8
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Enabled = false
	sg.Parent = playerGui
	local L -- sizes for this board (computer or phone)
	local win, scale
	local timerBar, lockButton
	local function layout()
		local phone = isPhone()
		L = phone and { head = 50, title = 19, msg = 28, msgSize = 15, panelY = 82, panelH = 134,
			cw = 46, ch = 69, gap = 50, browseY = 220, tile = 16, barH = 48, btn = 17, small = 15 }
			or { W = 1000, H = 590, head = 48, title = 22, msg = 28, msgSize = 15, panelY = 84, panelH = 220, cw = 52, ch = 78, gap = 58,
				browseY = 310, browseH = 214, tileW = 150, tileH = 56, tile = 13, barY = 532, barH = 48, btn = 17, small = 13 }
		L.phone = phone
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		if phone then
			-- Size against the inset GUI, leaving room for both offers and the fixed bottom actions.
			local area = sg.AbsoluteSize
			if area.X <= 12 or area.Y <= 12 then area = vp end
			local zoom = math.min((area.X-12)/680, (area.Y-12)/372, 1.25)
			scale.Scale = zoom
			L.W, L.H = math.max(680,math.floor((area.X-12)/zoom)), math.max(372,math.floor((area.Y-12)/zoom))
			L.barY = L.H - L.barH - 4
			-- Use the unused coin line and extra height without shrinking the album controls.
			local count = math.max(1, #F.view.mine.cards, #F.view.theirs.cards)
			local coins = F.view.mine.coins > 0 or F.view.theirs.coins > 0
			local reserve = 26 + 17 + 2 + (coins and 20 or 0)
			local maxPanel = math.min(220, L.barY - L.panelY - 8 - (F.view.held and 68 or 96))
			L.cw = math.min(math.floor((maxPanel - reserve) / 1.5), math.floor(((L.W - 30) / 2 - 12) / count) - 4)
			L.gap, L.ch = L.cw + 4, math.floor(1.5 * L.cw)
			L.panelH = math.max(134, reserve + L.ch)
			L.browseY = L.panelY + L.panelH + 4
			L.browseH = L.barY - L.browseY - 4
			local cols = math.max(2, math.floor((L.W-158)/174))
			L.tileW = math.floor((L.W-158-6*(cols-1))/cols)
			L.tileH = math.max(45,math.floor((L.browseH-6)/2))
		else
			scale.Scale = math.clamp(math.min((vp.X-16)/L.W, (vp.Y-60)/L.H), 0.3, 1.6)
		end
		win.Size = UDim2.fromOffset(L.W, L.H)
	end
	win = Instance.new("Frame")
	win.Name = "TradeWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.BackgroundColor3 = THEME.bg
	win.BorderSizePixel = 0
	win.Parent = sg
	corner(win, 10)
	local edge = Instance.new("UIStroke")
	edge.Color = THEME.accent
	edge.Thickness = 3
	edge.Parent = win
	scale = Instance.new("UIScale")
	scale.Parent = win

	local function myId() return localPlayer.UserId end
	local function onTable(side, key)
		for _, c in ipairs(side and side.cards or {}) do if c.key == key then return c.n end end
		return 0
	end
	local function fetchAlbums()
		local v = F.view
		if not v then return end
		local mine = ask("album", myId())
		local theirs = ask("album", v.with.id)
		F.albums[myId()] = mine.album or {}
		F.albums[v.with.id] = theirs.album or {}
	end

	local redraw
	local function put(key, n)
		local r = ask("put", { key = key, n = n })
		if r.view then F.view = r.view end
		if r.message then notice(r.message) end
		redraw()
	end
	local function confirmRare(v, go)
		local rare = {}
		for _, c in ipairs(v.mine.cards) do
			if (c.tier or 0) >= Rules.RARE then table.insert(rare, cardWords(c.key)) end
		end
		if #rare == 0 then go() return end
		if win:FindFirstChild("AreYouSure") then win.AreYouSure:Destroy() end
		local f = box(win, L.W / 2 - 230, L.H / 2 - 110, 460, 220, THEME.header, "AreYouSure")
		f.ZIndex = 20
		corner(f, 10)
		local ring = Instance.new("UIStroke")
		ring.Color = THEME.bad
		ring.Thickness = 3
		ring.Parent = f
		text(f, "ARE YOU SURE?", 0, 8, 460, 36, 24, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		local warning = text(f, "You're giving away " .. table.concat(rare, ", ") .. ". Rare cards are hard to get back!", 16, 46, 428, 104, 16, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		if L.phone then
			local list = scroller(f, 16, 46, 428, 104)
			warning.Size = UDim2.fromOffset(416, 1)
			warning.AutomaticSize = Enum.AutomaticSize.Y
			warning.Parent = list
		end
		local yes = btn(f, "YES, CONFIRM", 16, 160, 210, 46, THEME.accent, 17, THEME.header)
		yes.Name = "SureYes"
		local no = btn(f, "NO, WAIT", 234, 160, 210, 46, THEME.panel2, 17)
		no.Name = "SureNo"
		yes.MouseButton1Click:Connect(function() f:Destroy() go() end)
		no.MouseButton1Click:Connect(function() f:Destroy() end)
	end

	local function inspectOffer(body, v, mine, c, entry, source)
		if F.view ~= v or not F.open or not body.Visible or win:FindFirstChild("AreYouSure") then return end
		local preview = box(win, 0, 0, L.W, L.H, THEME.bg, "TradeInspect")
		preview.ZIndex = 19
		preview.Active = true
		local height = math.min(444, L.H - 32)
		local width = math.floor(height / 1.5)
		local x = math.floor((L.W - width - 352) / 2)
		local y = math.floor((L.H - height) / 2)
		local card = makeCard(entry, false, UDim2.fromOffset(width, height))
		card.Position = UDim2.fromOffset(x, y)
		card.Parent = preview
		local left, top = x + width + 24, math.floor(L.H / 2) - 144
		text(preview, mine and "YOU GIVE" or "YOU GET", left, top, 328, 32, 22, THEME.accent, Enum.Font.GothamBlack)
		local detail = text(preview, lotWords({c}, 0, true), left, top + 36, 328, 116, 19, THEME.text, Enum.Font.GothamBold)
		detail.TextWrapped = true
		detail.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 19
		cap.Parent = detail
		local back = btn(preview, "BACK TO TRADE", left, top + 228, 328, 48, THEME.accent, 18, THEME.header)
		back.Name = "BackToTrade"
		local selected = GuiService.SelectedObject == source
		local function close()
			if not preview.Parent then return false end
			preview:Destroy()
			if not body.Parent or F.view ~= v or not F.open then return false end
			body.Visible = true
			if selected then GuiService.SelectedObject = source end
			return true
		end
		back.Activated:Connect(close)
		if mine and not v.held then
			local remove = btn(preview, "REMOVE ONE", left, top + 166, 328, 48, THEME.panel2, 18)
			remove.Name = "RemoveOne"
			remove.Activated:Connect(function()
				if close() and not v.held and onTable(v.mine, c.key) == c.n then put(c.key, c.n - 1) end
			end)
		end
		body.Visible = false
		if selected then GuiService.SelectedObject = back end
	end

	local function drawSide(parent, side, mine, x, w, v)
		-- (GPT's trade desk: your side blue, theirs gold)
		local panel = box(parent, x, L.panelY, w, L.panelH, mine and Color3.fromRGB(14, 62, 134) or Color3.fromRGB(98, 70, 8), mine and "YouGive" or "YouGet")
		corner(panel, 8)
		local rim = Instance.new("UIStroke")
		rim.Color = mine and Color3.fromRGB(46, 142, 246) or Color3.fromRGB(255, 200, 30)
		rim.Thickness = L.phone and 2 or 3
		rim.Parent = panel
		local heading = mine and "YOU GIVE" or ("YOU GET (" .. string.upper(v.with.name) .. ")")
		local tH = L.phone and 22 or 28
		local tray = screens.cellPic(panel, mine and "trade-give" or "trade-get", 8, 2, tH + 10, tH, "Tray") and tH + 16 or 0
		local h = text(panel, heading, 8 + tray, 2, w - 150 - tray, tH, L.phone and 16 or 17, THEME.accent, Enum.Font.GothamBlack)
		h.TextTruncate = Enum.TextTruncate.AtEnd
		h.TextWrapped = false
		local state = side.confirm and "✓ CONFIRMED" or side.ready and "✓ READY" or "not ready"
		text(panel, state, w - 146, 2, 140, tH, L.phone and 14 or 15, (side.ready or side.confirm) and THEME.good or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		local y = tH + 4
		for i, c in ipairs(side.cards) do
			local e = Data.BY_KEY[c.key]
			if e then
				local card = makeCard(e, false, UDim2.fromOffset(L.cw, L.ch))
				card.Name = "TableCard" .. i
				card.Position = UDim2.fromOffset(8 + (i - 1) * L.gap, y)
				card.Parent = panel
				if c.n > 1 then
					local tag = text(panel, "x" .. c.n, 8 + (i - 1) * L.gap, y + L.ch - (L.phone and 17 or 18), L.cw, L.phone and 17 or 18, 15, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
					tag.ZIndex = 12
				end
				text(panel, L.phone and (c.tier == 6 and "LEG" or tostring(c.tier) .. "★") or tierWords(c.tier), 8 + (i - 1) * L.gap - 3, y + L.ch, L.cw + 6, L.phone and 17 or 16, L.phone and 14 or L.small - 2, TIER_COLOUR[c.tier] or THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
				local tap = Instance.new("TextButton")
				tap.Name = "Inspect" .. i
				tap.BackgroundTransparency = 1
				tap.Text = ""
				tap.Size = UDim2.fromOffset(L.cw, L.ch)
				tap.Position = card.Position
				tap.ZIndex = 15
				tap.Parent = panel
				tap.Activated:Connect(function() inspectOffer(parent, v, mine, c, e, tap) end)
			end
		end
		-- an empty place for the next card
		if not v.held and #side.cards < 8 and 8 + #side.cards * L.gap + L.cw <= w then
			local slot = #side.cards > 0 and screens.cellPic(panel, "trade-slot", 8 + #side.cards * L.gap, y, L.cw, L.ch, "EmptySlot")
			if slot then slot.ImageTransparency = 0.25 end
		end
		if #side.cards == 0 then
			text(panel, mine and "Tap your spares below to put them on the table." or "Nothing yet.", 8, y, w - 16, L.ch, L.phone and 16 or 15, THEME.dim, Enum.Font.GothamBold)
		end
		local cy = y + L.ch + (L.phone and 17 or 18)
		local coinH = math.min(L.panelH - cy - 2, 44)
		local pile = side.coins > 0 and screens.cellPic(panel, "trade-coins", 8, cy + math.floor((L.panelH - cy - 2 - coinH) / 2), coinH, coinH, "CoinPile") and coinH + 6 or 0
		text(panel, side.coins > 0 and ("+ " .. side.coins .. " COINS") or "", 8 + pile, cy, w - 16 - pile, L.panelH - cy - 2, 17, THEME.accent, Enum.Font.GothamBlack)
		if (side.ready or side.confirm) and not v.held and not L.phone then
			screens.cellPic(panel, "trade-ready", mine and w - 150 or w - 98, L.panelH - 92, 88, 88, "ReadyStamp")
		end
		if v.held and not L.phone then
			local stamp = text(panel, "HELD", 0, 0, w, L.panelH, L.phone and 40 or 64, THEME.good, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
			stamp.Name = "Held"
			stamp.TextTransparency = 0.35
			stamp.Rotation = -8
			stamp.ZIndex = 14
			text(panel, "safe with the referee", 0, L.panelH - (L.phone and 16 or 22), w, L.phone and 14 or 20, L.small, THEME.good, Enum.Font.GothamBold, Enum.TextXAlignment.Center).ZIndex = 14
		end
		return panel
	end

	local function drawBrowse(body, v)
		local y = L.browseY
		local tabH = L.phone and math.floor((L.browseH-4)/2) or 30
		if v.held then
			-- Keep every line accessible even for eight different stickers per side.
			if L.phone then
				local half = (L.W-30)/2
				local function review(side, x, name)
					local list = scroller(body, x, y, half, L.browseH)
					list.Name = name
					local detail = text(list, lotWords(side.cards, side.coins, true), 0, 0, half-12, 1,
						16, THEME.text, Enum.Font.GothamBold)
					detail.AutomaticSize = Enum.AutomaticSize.Y
					detail.TextYAlignment = Enum.TextYAlignment.Top
				end
				review(v.mine, 10, "SummaryGive")
				review(v.theirs, 20+half, "SummaryGet")
				return
			end
			local half = (L.W - 30) / 2
			local give = box(body, 10, y, half, L.browseH, THEME.rowA, "SummaryGive")
			corner(give, 8)
			text(give, "YOU GIVE", 8, 2, half - 16, tabH, L.phone and 14 or 19, THEME.bad, Enum.Font.GothamBlack)
			text(give, lotWords(v.mine.cards, v.mine.coins, true), 8, tabH + 2, half - 16, L.browseH - tabH - 6, L.tile, THEME.text, Enum.Font.GothamBold).TextYAlignment = Enum.TextYAlignment.Top
			local get = box(body, 20 + half, y, half, L.browseH, THEME.rowA, "SummaryGet")
			corner(get, 8)
			text(get, "YOU GET", 8, 2, half - 16, tabH, L.phone and 14 or 19, THEME.good, Enum.Font.GothamBlack)
			text(get, lotWords(v.theirs.cards, v.theirs.coins, true), 8, tabH + 2, half - 16, L.browseH - tabH - 6, L.tile, THEME.text, Enum.Font.GothamBold).TextYAlignment = Enum.TextYAlignment.Top
			return
		end
		local function tab(caption, which, x, w)
			local on = F.tab == which
			local b = btn(body, caption, x, y + (L.phone and which == "THEIRS" and tabH+4 or 0), w, tabH, on and THEME.accent or THEME.panel2, 15, on and THEME.header or THEME.text)
			b.Name = "TradeTab" .. which
			b.MouseButton1Click:Connect(function() if F.tab ~= which then F.tab = which redraw() end end)
		end
		tab("YOUR SPARES", "MINE", 10, L.phone and 124 or 190)
		tab(L.phone and "THEIR ALBUM" or string.upper(v.with.name) .. "'S ALBUM", "THEIRS", L.phone and 10 or 208, L.phone and 124 or 300)
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "TradeAlbum"
		if L.phone then
			scroll.Position = UDim2.fromOffset(140, y)
			scroll.Size = UDim2.fromOffset(L.W-150, L.browseH)
		else
			scroll.Position = UDim2.fromOffset(10, y + tabH + 4)
			scroll.Size = UDim2.fromOffset(L.W - 20, L.browseH - tabH - 4)
		end
		scroll.BackgroundColor3 = THEME.rowB
		scroll.BorderSizePixel = 0
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.new()
		scroll.ScrollBarThickness = 8
		scroll.Parent = body
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(L.tileW, L.tileH)
		grid.CellPadding = UDim2.fromOffset(6, 6)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll
		local mine = F.tab == "MINE"
		local list = F.albums[mine and myId() or v.with.id] or {}
		local shown = 0
		for i, item in ipairs(list) do
			local e = Data.BY_KEY[item.key]
			local free = item.spare - (mine and onTable(v.mine, item.key) or onTable(v.theirs, item.key))
			if e and (not mine or item.spare > 0) then
				shown += 1
				local tile = Instance.new("TextButton")
				tile.Name = "AlbumTile"
				tile.LayoutOrder = i
				tile.AutoButtonColor = mine and free > 0
				tile.Text = ""
				tile.BackgroundColor3 = (mine and free <= 0) and THEME.rowA or THEME.panel2
				tile.BorderSizePixel = 0
				tile.Parent = scroll
				corner(tile, 6)
				local bar = box(tile, 0, 0, 5, L.tileH, TIER_COLOUR[item.tier] or THEME.dim, "Tier")
				bar.ZIndex = 2
				local n = text(tile, e.player.name, 9, 1, L.tileW - 12, L.tileH / 2, L.tile, THEME.text, Enum.Font.GothamBold)
				n.TextWrapped = false
				n.TextTruncate = Enum.TextTruncate.AtEnd
				local extra = mine and (free > 0 and (free .. " spare to trade") or "none left") or
					(item.spare > 0 and ("x" .. item.count .. "  " .. item.spare .. " spare") or ("x" .. item.count))
				if L.phone and mine then extra = free > 0 and (free .. " spare") or "none left" end
				text(tile, (item.tier and tierWords(item.tier) or "can't trade") .. "  " .. extra, 9, L.tileH / 2, L.tileW - 12, L.tileH / 2 - 1, L.small - 1,
					TIER_COLOUR[item.tier] or THEME.dim, Enum.Font.Gotham)
				if mine and free > 0 then
					local key, now = item.key, onTable(v.mine, item.key)
					tile.MouseButton1Click:Connect(function() put(key, now + 1) end)
				end
			end
		end
		if shown == 0 then
			grid.CellSize = UDim2.fromOffset(L.W-160, L.phone and L.browseH-2 or 44) -- (one wide line, not squashed into a card's space)
			text(scroll, mine and "No spares to trade. You always keep one of each, and shiny cards stay yours." or "Nothing to show yet.",
				8, 4, L.W - 40, 40, L.small + 1, THEME.dim, Enum.Font.GothamBold)
		end
	end

	redraw = function()
		local v = F.view
		if not v or not F.open then return end
		layout()
		local old = win:FindFirstChild("Body")
		local preview = win:FindFirstChild("TradeInspect")
		if preview then preview:Destroy() end
		local previous = old and old:FindFirstChild("TradeAlbum") -- (the list stays where he'd scrolled to)
		local offset = previous and previous:GetAttribute("Tab") == F.tab and previous.CanvasPosition
		if old then old:Destroy() end
		local sure = win:FindFirstChild("AreYouSure")
		if sure and (not v.held or v.mine.confirm) then sure:Destroy() end -- the swap changed: ask again
		local body = box(win, 0, 0, L.W, L.H, THEME.bg, "Body")
		body.BackgroundTransparency = 1
		-- header: who, the clock, CANCEL
		local head = box(body, 0, 0, L.W, L.head, THEME.header, "TradeHead")
		corner(head, 10)
		text(head, "TRADE WITH " .. string.upper(v.with.name), 14, 0, L.W - 360, L.head, L.title, THEME.accent, Enum.Font.GothamBlack).TextTruncate = Enum.TextTruncate.AtEnd
		-- (just a bar, no numbers: Mark, 27 Dec. It fills up again whenever somebody does something; empty = the trade closes)
		local barH = L.phone and 8 or 10
		local track = box(head, L.W - (Data.cell("trade-cancel") and not L.phone and 330 or 290), math.floor((L.head - barH) / 2), 124, barH, THEME.panel2, "TradeTime")
		corner(track, 5)
		timerBar = box(track, 0, 0, 124, barH, THEME.dim, "Left")
		corner(timerBar, 5)
		timerBar.Size = UDim2.fromScale(math.clamp((F.deadlineView == v and F.endsAt - os.clock() or v.timeLeft or 60) / 60, 0, 1), 1)
		local cancel = btn(head, "CANCEL", L.W - (L.phone and 118 or 150), 4, L.phone and 110 or 140, L.phone and 44 or L.head - 8, THEME.bad, L.btn)
		cancel.Name = "TradeCancel"
		if not L.phone then screens.cellPic(head, "trade-cancel", L.W - 190, 7, L.head - 14, L.head - 14, "CancelPicture") end
		cancel.MouseButton1Click:Connect(function() ask("cancel") end)
		-- what's missing (or that it's fair)
		local msg = v.message or v.theirMessage
		-- league art: while both sides are HELD, the review picture (check both offers) by the message
		local reviewW = 0
		if v.held then
			reviewW = L.msg + 6
			local rev = Instance.new("ImageLabel")
			rev.Name = "TradeReviewPicture"
			rev.BackgroundTransparency = 1
			rev.Image = "rbxassetid://125850699843080"
			rev.ScaleType = Enum.ScaleType.Fit
			rev.Position = UDim2.fromOffset(10, L.head + 2)
			rev.Size = UDim2.fromOffset(L.msg, L.msg)
			rev.Parent = body
			screens.cellOn(rev, "trade-referee")
		end
		local m = text(body, msg or (v.held and "Both sides HELD. Check YOU GIVE / YOU GET, then CONFIRM." or "FAIR SWAP! Both press READY."),
			10 + reviewW, L.head + 2, L.W - 20 - reviewW, L.msg, L.msgSize, msg and THEME.bad or THEME.good, Enum.Font.GothamBlack)
		m.Name = "TradeMessage"
		local half = (L.W - 30) / 2
		drawSide(body, v.mine, true, 10, half, v)
		drawSide(body, v.theirs, false, 20 + half, half, v)
		-- between the two: the swap arrows, or the referee while he's holding both sides (a phone has no room under its cards)
		if not L.phone then
			local s = 88
			local mid = screens.cellPic(body, v.held and "trade-referee" or "trade-swap", math.floor((L.W - s) / 2), L.panelY + L.panelH - s - 2, s, s, "DeskMiddle")
			if mid then mid.ZIndex = 16 end
		end
		drawBrowse(body, v)
		local album = not v.held and body:FindFirstChild("TradeAlbum")
		if album then
			album:SetAttribute("Tab", F.tab)
			if offset then
				task.defer(function() if album.Parent then album.CanvasPosition = offset end end)
			end
		end
		-- the bottom row: USE COINS, READY, CONFIRM
		local bw = L.phone and 170 or 230
		if (v.needCoins or 0) > 0 and not v.held then
			local on = v.mine.useCoins
			local c = btn(body, on and ("COINS IN: " .. v.mine.coins) or ("USE COINS: " .. v.needCoins), 10, L.barY, bw + 30, L.barH,
				on and THEME.accent or THEME.panel2, L.btn, on and THEME.header or THEME.text)
			c.Name = "TradeCoins"
			c.MouseButton1Click:Connect(function()
				local r = ask("coins", not on)
				if r.view then F.view = r.view end
				if r.message then notice(r.message) end
				redraw()
			end)
		end
		local readyOn = v.mine.ready or v.held
		local ready = btn(body, readyOn and "NOT READY" or "READY", L.W - 2 * bw - 20, L.barY, bw, L.barH,
			(v.fair or readyOn) and THEME.accent or THEME.rowB, L.btn, (v.fair or readyOn) and THEME.header or THEME.dim)
		ready.Name = "TradeReady"
		ready.MouseButton1Click:Connect(function()
			if not readyOn and not v.fair then notice(v.message or v.theirMessage or "NOT A FAIR SWAP") return end
			local r = ask("ready", not readyOn)
			if r.view then F.view = r.view end
			if r.message then notice(r.message) end
			redraw()
		end)
		local confirm = btn(body, v.mine.confirm and "WAITING..." or "CONFIRM", L.W - bw - 10, L.barY, bw, L.barH,
			v.held and not v.mine.confirm and THEME.good or THEME.rowB, L.btn, v.held and THEME.text or THEME.dim)
		confirm.Name = "TradeConfirm"
		lockButton = v.held and not v.mine.confirm and confirm or nil
		if F.deadlineView ~= v then
			F.deadlineView = v
			F.lockUntil = os.clock() + (v.lock or 0)
			F.endsAt = os.clock() + (v.timeLeft or 60)
		end
		confirm.MouseButton1Click:Connect(function()
			if not v.held or v.mine.confirm then return end
			if os.clock() < F.lockUntil then notice("CONFIRM unlocks in a moment: check the table first.") return end
			confirmRare(v, function()
				local r = ask("confirm")
				if r.view then F.view = r.view redraw() end
				if r.message and r.message ~= "Done." then notice(r.message) end
			end)
		end)
	end

	-- the time bar and the 3-second CONFIRM lock, counted on this screen
	task.spawn(function()
		while true do
			task.wait(0.25)
			if F.open and F.view then
				if timerBar and timerBar.Parent then
					timerBar.Size = UDim2.fromScale(math.clamp(((F.endsAt or 0) - os.clock()) / 60, 0, 1), 1)
				end
				if lockButton and lockButton.Parent then
					local left = (F.lockUntil or 0) - os.clock()
					lockButton.Text = left > 0 and string.format("CONFIRM (%d)", math.ceil(left)) or "CONFIRM"
				end
			end
		end
	end)

	local function openWindow(view)
		F.view, F.open, F.tab = view, true, "MINE"
		F.trades = (F.trades or 0) + 1
		for _, name in ipairs({ "TradeDone", "TradeSuccessPicture" }) do -- (the last one's TRADE DONE)
			local old = win:FindFirstChild(name)
			if old then old:Destroy() end
		end
		sg.Enabled = true
		F.albums = {}
		redraw()
		task.spawn(function()
			fetchAlbums()
			redraw()
		end)
	end
	local function closeWindow()
		F.open, F.view = false, nil
		sg.Enabled = false
		F.deadlineView = nil
		for _, name in ipairs({ "Body", "AreYouSure", "TradeInspect" }) do
			local old = win:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
	sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if F.open and L and (L.phone or isPhone()) then redraw() end
	end)
	-- TRADE DONE: the cards fly across, a sound, then the window goes
	local function flyAcross(info)
		local preview = win:FindFirstChild("TradeInspect")
		if preview then preview:Destroy() end
		local body = win:FindFirstChild("Body")
		if body then body.Visible = true end
		local give, get = body and body:FindFirstChild("YouGive"), body and body:FindFirstChild("YouGet")
		sound("reveal_4")
		if give and get and not GuiService.ReducedMotionEnabled then
			local shift = get.Position.X.Offset - give.Position.X.Offset
			for _, pair in ipairs({ { give, shift }, { get, -shift } }) do
				for _, card in ipairs(pair[1]:GetChildren()) do
					if card.Name:sub(1, 9) == "TableCard" then
						card.ZIndex = 18
						TweenService:Create(card, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{ Position = card.Position + UDim2.fromOffset(pair[2], 0), Rotation = pair[2] > 0 and 12 or -12 }):Play()
					end
				end
			end
		end
		local banner = text(win, "TRADE DONE!", 0, L.H / 2 - 40, L.W, 80, L.phone and 40 or 60, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		banner.Name = "TradeDone"
		banner.ZIndex = 30
		local stroke = Instance.new("UIStroke")
		stroke.Color = THEME.header
		stroke.Thickness = 3
		stroke.Parent = banner
		-- league art: the handshake, only here (the server has confirmed the swap: "closed" with done)
		local ps = L.phone and 90 or 140
		local shake = Instance.new("ImageLabel")
		shake.Name = "TradeSuccessPicture"
		shake.BackgroundTransparency = 1
		shake.Image = "rbxassetid://97011945576575"
		shake.ScaleType = Enum.ScaleType.Fit
		shake.Position = UDim2.fromOffset(math.floor((L.W - ps) / 2), math.max(0, L.H / 2 - 40 - ps))
		shake.Size = UDim2.fromOffset(ps, ps)
		shake.ZIndex = 30
		shake.Parent = win
		screens.cellOn(shake, "trade-complete")
		local this = F.trades
		task.delay(2.2, function()
			if banner.Parent then banner:Destroy() end
			if shake.Parent then shake:Destroy() end
			if F.trades == this then closeWindow() end -- (not a new trade he's started since)
		end)
	end

	ev.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then return end
		if info.kind == "request" and info.from then
			showRequest(info.from, info.seconds)
		elseif info.kind == "requestGone" then
			dropRequest()
		elseif info.kind == "open" and info.view then
			dropRequest()
			openWindow(info.view)
		elseif info.kind == "table" and info.view then
			if not F.open then openWindow(info.view) return end
			F.view = info.view
			if info.note and info.note ~= "" then notice(info.note) end
			redraw()
		elseif info.kind == "closed" then
			if info.done then
				local gotWords, gaveWords = {}, {}
				for key, n in pairs(info.got and info.got.cards or {}) do table.insert(gotWords, (n > 1 and n .. " x " or "") .. cardWords(key)) end
				for key, n in pairs(info.gave and info.gave.cards or {}) do table.insert(gaveWords, (n > 1 and n .. " x " or "") .. cardWords(key)) end
				if info.got and info.got.coins > 0 then table.insert(gotWords, info.got.coins .. " coins") end
				if info.gave and info.gave.coins > 0 then table.insert(gaveWords, info.gave.coins .. " coins") end
				notice("TRADE DONE! You got " .. table.concat(gotWords, ", ") .. ". You gave " .. table.concat(gaveWords, ", ") .. ".")
				for _, line in ipairs(info.news or {}) do notice(line) end
				if F.open then flyAcross(info) end
			else
				closeWindow()
				if info.reason then notice(info.reason) end
			end
		end
	end)
	-- a trade already going (the screen was reloaded)
	task.spawn(function()
		local r = ask("status")
		if r.view then openWindow(r.view) end
	end)

	------------------------------------------------------------
	-- THE TRADE PROMPT over every other player (made on this screen only)
	------------------------------------------------------------
	local function promptFor(other, character)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not root or root:FindFirstChild("TradePrompt") then return end
		local p = Instance.new("ProximityPrompt")
		p.Name = "TradePrompt"
		p.ActionText = "TRADE"
		p.ObjectText = other.DisplayName
		p.KeyboardKeyCode = Enum.KeyCode.T
		-- Mark 21 Dec: "I kept doing it by mistake by just running near a player". Now on purpose only: HOLD for
		-- 1.5 s (the ring fills), close up (7 studs), and the prompt only shows while you're standing still.
		p.HoldDuration = 1.5
		p.MaxActivationDistance = 7
		p.RequiresLineOfSight = false -- (the unseen spot you start on at your gate was in the way)
		p.Parent = root
		F.tradePrompts = F.tradePrompts or {} -- (never a weak table: it forgets a prompt that is still there, and it stayed off for good)
		F.tradePrompts[p] = true
		if screens.duel then -- PENALTY SHOOTOUT (Mark, 28 Dec): over the TRADE one, and on purpose only, the same way
			local k = Instance.new("ProximityPrompt")
			k.Name = "ShootoutPrompt"
			k.ActionText = "PENALTY SHOOTOUT"
			k.ObjectText = other.DisplayName
			k.KeyboardKeyCode = Enum.KeyCode.P
			k.GamepadKeyCode = Enum.KeyCode.ButtonY
			k.UIOffset = Vector2.new(0, 84) -- (up is plus)
			k.HoldDuration = 1
			k.MaxActivationDistance = 7
			k.RequiresLineOfSight = false
			k.Parent = root
			F.tradePrompts[k] = true
			k.Triggered:Connect(function()
				if locked or F.open then notice("Finish what you're doing first!") return end
				screens.duel.fire("shootout", other.UserId)
			end)
		end
		if not F.stillWatch then
			F.stillWatch = true
			task.spawn(function() -- one loop for all prompts: off while you're moving, back on a moment after you stop
				local stillSince = os.clock()
				while true do
					task.wait(0.2)
					local me = localPlayer.Character
					local hrp = me and me:FindFirstChild("HumanoidRootPart")
					local moving = hrp and hrp.AssemblyLinearVelocity.Magnitude > 2
					if moving then stillSince = os.clock() end
					local on = not moving and os.clock() - stillSince >= 0.6
					for prompt in pairs(F.tradePrompts) do
						if prompt.Parent then prompt.Enabled = on else F.tradePrompts[prompt] = nil end
					end
				end
			end)
		end
		p.Triggered:Connect(function()
			if F.open then notice("Finish this trade first.") return end
			local r = ask("request", other.UserId)
			if r.message then notice(r.message) end
		end)
	end
	local function watch(other)
		if other == localPlayer then return end
		other.CharacterAdded:Connect(function(c) promptFor(other, c) end)
		if other.Character then task.spawn(promptFor, other, other.Character) end
	end
	Players.PlayerAdded:Connect(watch)
	for _, other in ipairs(Players:GetPlayers()) do watch(other) end

	------------------------------------------------------------
	-- MARKET > TRADE & SELL: TRADE HISTORY (the last 20 trades) and the requests ON/OFF setting
	------------------------------------------------------------
	local function historyPanel()
		local r = ask("history")
		if currentScreen ~= "MARKET" or content:FindFirstChild("TradeHistoryPanel") then return end -- (he's gone, or it's open already)
		local f = box(content, 0, 0, CW, CH, THEME.header, "TradeHistoryPanel") -- the whole content area, so BACK sits where it always does
		f.ZIndex = 40
		corner(f, 10)
		local w = f.Size.X.Offset
		text(f, "TRADE HISTORY", 14, 4, w - 200, PHONE and 30 or 40, PHONE and 18 or 24, THEME.accent, Enum.Font.GothamBlack).ZIndex = 41
		local close = screens.backButton(f, "HistoryBack", function() f:Destroy() end)
		close.ZIndex = 41
		local y = PHONE and 38 or 50
		local toggle = btn(f, "TRADE REQUESTS: " .. (r.off and "OFF" or "ON"), 14, y, PHONE and 220 or 300, PHONE and 44 or 38,
			r.off and THEME.panel2 or THEME.accent, PHONE and 13 or 16, r.off and THEME.text or THEME.header)
		toggle.Name = "TradeRequestsToggle"
		toggle.ZIndex = 41
		toggle.MouseButton1Click:Connect(function()
			local s = ask("setting", { off = not r.off })
			notice(s.message or "")
			f:Destroy()
			historyPanel()
		end)
		if (r.blocks or 0) > 0 then
			local unblock = btn(f, "UNBLOCK ALL (" .. r.blocks .. ")", (PHONE and 240 or 330), y, PHONE and 180 or 240, PHONE and 44 or 38, THEME.panel2, PHONE and 13 or 16)
			unblock.Name = "TradeUnblock"
			unblock.ZIndex = 41
			unblock.MouseButton1Click:Connect(function()
				ask("setting", { clearBlocks = true })
				f:Destroy()
				historyPanel()
			end)
		end
		y += PHONE and 50 or 48
		local list = scroller(f, 10, y, w - 20, f.Size.Y.Offset - y - 8)
		list.Name = "HistoryList"
		list.ZIndex = 41
		local log = r.log or {}
		if #log == 0 then
			text(list, "No trades yet. Walk up to another player and press TRADE.", 4, 0, w - 40, 40, PHONE and 13 or 16, THEME.dim, Enum.Font.GothamBold).ZIndex = 42
			local book = screens.cellPic(list, "mm-history", 0, 0, PHONE and 96 or 160, PHONE and 96 or 160, "NoTradesPicture")
			if book then book.ZIndex = 42 end
		end
		local function lot(l)
			local parts = {}
			for key, n in pairs(l and l.cards or {}) do table.insert(parts, (n > 1 and n .. " x " or "") .. cardWords(key)) end
			if l and (l.coins or 0) > 0 then table.insert(parts, l.coins .. " coins") end
			return #parts > 0 and table.concat(parts, ", ") or "nothing"
		end
		for i, e in ipairs(log) do
			local row = box(list, 0, 0, w - 34, PHONE and 78 or 66, i % 2 == 1 and THEME.rowA or THEME.rowB, "HistoryRow")
			row.LayoutOrder = i
			row.ZIndex = 42
			local when = os.date("!%d %b %H:%M", e.t or 0)
			local a = text(row, when .. "   with " .. tostring(e.with), 8, 2, w - 50, PHONE and 24 or 22, PHONE and 15 or 15, THEME.accent, Enum.Font.GothamBold)
			a.ZIndex = 43
			local b = text(row, "GAVE: " .. lot(e.gave), 8, PHONE and 27 or 24, w - 50, PHONE and 24 or 20, PHONE and 15 or 14, THEME.text, Enum.Font.Gotham)
			b.ZIndex = 43
			b.TextTruncate = Enum.TextTruncate.AtEnd
			local c = text(row, "GOT: " .. lot(e.got), 8, PHONE and 52 or 44, w - 50, PHONE and 24 or 20, PHONE and 15 or 14, THEME.text, Enum.Font.Gotham)
			c.ZIndex = 43
			c.TextTruncate = Enum.TextTruncate.AtEnd
		end
	end
	local market = screens.MARKET
	screens.MARKET = function(...)
		market(...)
		if marketTab ~= "TRADE" or currentScreen ~= "MARKET" then return end
		local b
		if PHONE then
			-- Keep the entire message line free for offer details.
			b = btn(content, "HISTORY", CW - 368, 3, 110, 44, THEME.panel2, 15)
		else
			b = btn(content, "TRADE HISTORY", CW - 400 - 196, 8, 188, 36, THEME.panel2, 15)
		end
		b.Name = "TradeHistory"
		b.MouseButton1Click:Connect(function()
			if not locked and not content:FindFirstChild("TradeHistoryPanel") then historyPanel() end
		end)
	end
end)
end)()

-- DAILY STREAK: a big card in the middle of the screen the first time you're on each day
StreakEvent.OnClientEvent:Connect(function(info)
	if type(info) ~= "table" then
		return
	end
	-- QUICKER START (Mark 21 Dec): a brand-new player's very first day skips the card (the coins are still given);
	-- it shows from day 2. Waits up to 10 s for the save to say whether the club is made yet.
	if (info.count or 1) <= 1 then
		local waited = 0
		while manager.clubCreated == nil and waited < 10 do
			waited += task.wait(0.25)
		end
		if manager.clubCreated == false then
			return
		end
	end
	-- a new day can start mid-match (after midnight): wait until the match or pack is over,
	-- so the card never covers a choice, a shot or a pack
	while currentScreen == "MATCH" or currentScreen == "OPENING" do
		task.wait(1)
	end
	local W, H = 620, 330
	-- the screen behind is dimmed and doesn't take taps until the card has gone (24 Dec: a tap on the card pressed PLAY under it)
	local shade = Instance.new("Frame")
	shade.Name = "StreakShade"
	shade.Position = UDim2.fromOffset(-200, -200)
	shade.Size = UDim2.new(1, 400, 1, 400)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.5
	shade.BorderSizePixel = 0
	shade.Active = true
	shade.Parent = noticeGui
	local card = Instance.new("Frame")
	card.Active = true
	card.Destroying:Connect(function() shade:Destroy() end)
	card.Name = "StreakCard"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(W, H)
	card.BackgroundColor3 = THEME.header
	card.BorderSizePixel = 0
	card.Parent = noticeGui
	corner(card, 14)
	local ring = Instance.new("UIStroke")
	ring.Color = THEME.accent
	ring.Thickness = 4
	ring.Parent = card
	-- the FCG League logo, faded into the background of the card
	if LOGO_IMAGE ~= "" then
		local logo = Instance.new("ImageLabel")
		logo.Name = "StreakLogo"
		logo.BackgroundTransparency = 1
		logo.Image = LOGO_IMAGE
		logo.ImageTransparency = 0.8
		logo.ScaleType = Enum.ScaleType.Fit
		logo.AnchorPoint = Vector2.new(0.5, 0.5)
		logo.Position = UDim2.fromScale(0.5, 0.5)
		logo.Size = UDim2.fromOffset(300, 300)
		logo.Parent = card
	end
	local fit = Instance.new("UIScale") -- shrink to fit a phone
	fit.Scale = 1
	fit.Parent = card
	local cam = workspace.CurrentCamera
	if cam then
		local v = cam.ViewportSize
		fit.Scale = math.min(1, (v.X - 24) / W, (v.Y - 24) / H)
	end
	local count = info.count or 1
	text(card, count == 1 and "DAILY STREAK STARTED!" or string.format("%d DAY STREAK!", count), 0, 14, W, 44, 34, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	text(card, "Play a few days in a row and the reward gets bigger.", 20, 58, W - 40, 24, 15, THEME.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	-- the week: done days ticked, today lit up, the big day 7 at the end
	local rewards = info.rewards or {}
	local n = math.max(1, #rewards)
	local gap, bw = 8, math.floor((W - 40 - 8 * (n - 1)) / n)
	for d = 1, n do
		local r = rewards[d] or {}
		local today, done = d == info.slot, d < (info.slot or 1)
		local b = box(card, 20 + (d - 1) * (bw + gap), 96, bw, 120, today and THEME.accent or done and THEME.good or THEME.panel2, "Day" .. d)
		corner(b, 8)
		local ink = today and THEME.header or THEME.text
		text(b, "DAY " .. d, 0, 6, bw, 22, 14, ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		text(b, done and "✓" or tostring(r.coins or 0), 0, 32, bw, 40, done and 30 or 24, ink, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		text(b, done and "" or ((r.packs or 0) > 0 and string.format("coins\n+%d pack%s", r.packs, r.packs == 1 and "" or "s") or "coins"), 0, 72, bw, 42, 13, ink, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	end
	local got = string.format("+%d coins", info.coins or 0)
	if (info.packs or 0) > 0 then
		got = got .. string.format(" and %d free pack%s", info.packs, info.packs == 1 and "" or "s")
	end
	-- league art: today's day picture (day 1-7; decorative coins, the numbers stay live text)
	local DAY_ART = {
		"rbxassetid://126982041416982", "rbxassetid://126210060995547", "rbxassetid://125961074344221",
		"rbxassetid://91037342693656", "rbxassetid://74484438361447", "rbxassetid://86889824623159",
		"rbxassetid://75873273170403",
	}
	local dayPic = DAY_ART[info.slot or 0]
	if dayPic then
		local pic = Instance.new("ImageLabel")
		pic.Name = "StreakDayPicture"
		pic.BackgroundTransparency = 1
		pic.Image = dayPic
		pic.ScaleType = Enum.ScaleType.Fit
		pic.Position = UDim2.fromOffset(20, 222)
		pic.Size = UDim2.fromOffset(100, 100)
		pic.Parent = card
	end
	local todayLine = text(card, "TODAY: " .. got .. "!", dayPic and 128 or 0, 226, dayPic and W - 256 or W, 36, 24, THEME.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	todayLine.Name = "StreakToday"
	todayLine.TextScaled = true
	local todayMax = Instance.new("UITextSizeConstraint")
	todayMax.MaxTextSize = 24
	todayMax.Parent = todayLine
	local ok = btn(card, "AWESOME!", W / 2 - 100, H - 62, 200, 46, THEME.accent, 20, THEME.header)
	ok.Name = "StreakOK"
	-- the notice layer stacks by ZIndex across the whole screen, so lift the button's skin above the card
	for _, part in ipairs(ok:GetChildren()) do
		if part:IsA("GuiObject") then
			part.ZIndex = part.Name == "Label" and 3 or 2
		end
	end
	local closed = false
	local function close()
		if not closed then
			closed = true
			card:Destroy()
		end
	end
	ok.MouseButton1Click:Connect(close)
	task.delay(15, close)
end)

-- Walking up to your own sign opens the manager window
OpenManagerEvent.OnClientEvent:Connect(function()
	setWindowOpen(true)
	if not locked and currentScreen ~= "NEWCLUB" and currentScreen ~= "WELCOME" then -- don't lose the CREATE YOUR CLUB wizard
		show("CLUB")
	end
end)

------------------------------------------------------------
-- SOUND ON / OFF (EXTRAS, Mark 28 Dec): everything you hear, on your own screen only. While it's off every Sound goes through one
-- group turned down to nothing (new ones as they're made); on = nothing's touched, so it costs nothing. The server remembers it.
------------------------------------------------------------
;(function()
	local M = { off = false }
	screens.sound = M
	local group, watching
	local function hush(o)
		if o:IsA("Sound") and o.SoundGroup == nil then o.SoundGroup = group end
	end
	function M.set(off, save)
		off = off == true
		if off ~= M.off then
			M.off = off
			local places = { workspace, game:GetService("SoundService"), playerGui }
			if off and not group then
				group = Instance.new("SoundGroup")
				group.Name = "Mute"
				group.Parent = game:GetService("SoundService")
			end
			if group then group.Volume = off and 0 or 1 end
			for _, c in ipairs(watching or {}) do c:Disconnect() end
			watching = nil
			if off then
				watching = {}
				for _, place in ipairs(places) do
					table.insert(watching, place.DescendantAdded:Connect(hush))
					for _, o in ipairs(place:GetDescendants()) do hush(o) end
				end
			end
		end
		if save then
			local b = content:FindFirstChild("SoundButton")
			if b then b.Text = off and "SOUND: OFF" or "SOUND: ON" end
			task.spawn(function()
				for _ = 1, 5 do -- (the server's sometimes in the middle of saving)
					local ok, r = pcall(function() return remotes.ClubAction:InvokeServer("mute", off) end)
					if ok and r and r.applied ~= false and r.message == "" or M.off ~= off then return end
					task.wait(1)
				end
			end)
		end
	end
	-- INVITE MATES: Roblox's own window (it won't open for everybody: some accounts can't send invites)
	function screens.invite()
		local ok, can = pcall(function()
			local Social = game:GetService("SocialService")
			if not Social:CanSendGameInviteAsync(localPlayer) then return false end
			Social:PromptGameInvite(localPlayer)
			return true
		end)
		if not (ok and can) then notice("Roblox can't send invites from this account just now.") end
	end
end)()

------------------------------------------------------------
-- TOWN LIFE (src/TownLife.lua, ModuleScript in ReplicatedStorage; missing = nobody walking about and no FIVE SHOTS)
------------------------------------------------------------
;(function()
	task.spawn(function()
		local function other(name)
			local okM, m = pcall(function() return require(ReplicatedStorage:FindFirstChild(name) or ReplicatedStorage:WaitForChild(name, 10)) end)
			return okM and type(m) == "table" and m or nil
		end
		local L, town = other("TownLife"), other("TownArt")
		if not L or not L.client or not town or not town.kit then return end
		local ball = other("CardPlayer")
		local layer = Instance.new("ScreenGui")
		layer.Name = "FiveShotsScreen"
		layer.ResetOnSpawn = false
		layer.DisplayOrder = 4
		layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		layer.Parent = playerGui
		local okC, U = pcall(L.client, { remotes = remotes, player = localPlayer, gui = layer, kit = town.kit, phone = function() return PHONE end,
			text = text, btn = btn, box = box, corner = corner, theme = THEME, sounds = other("MatchSounds"),
			dress = ball and function(part)
				if ball.ballReady then ball.dress(part, "football", part.Size) end
			end or nil,
			club = function()
				local k = manager.style and Data.strip(manager.style, "home")
				if not k then return manager.clubName or "lads" end
				return manager.clubName or "lads", Color3.fromRGB(k.shirt[1], k.shirt[2], k.shirt[3]), Color3.fromRGB(k.trim[1], k.trim[2], k.trim[3])
			end,
			windowOpen = function() return gui.Enabled end, setWindowOpen = setWindowOpen,
			touch = function(on)
				GuiService.TouchControlsEnabled = on
				openGui.Enabled = on and not gui.Enabled
			end })
		if not okC then warn("[TownLife] " .. tostring(U)) return end
		screens.townLife = U
		-- your own fans wear your colours: when your club's known, and again when you make it or change the kit
		local worn
		local function dressFans()
			local k = manager.style and Data.strip(manager.style, "home")
			if not k then return end
			local key = table.concat(k.shirt, ",") .. "/" .. table.concat(k.trim, ",")
			if key == worn then return end
			worn = key
			for _, w in ipairs(U.walkers or {}) do
				for i, b in ipairs(w.yours and L.BODY or {}) do
					local c = b[4] == "shirt" and k.shirt or b[4] == "scarf" and k.trim
					if c and w.parts[i] then w.parts[i].Color = Color3.fromRGB(c[1], c[2], c[3]) end
				end
			end
		end
		while true do
			dressFans()
			task.wait(3)
		end
	end)
end)()

------------------------------------------------------------
-- CROSSBAR CHALLENGE and the kick-about pitch (src/Crossbar.lua, ModuleScript in ReplicatedStorage; missing = no card, nothing
-- there). screens.crossbar.play() = the MORE GAMES card.
------------------------------------------------------------
;(function()
	task.spawn(function()
		local mod = ReplicatedStorage:FindFirstChild("Crossbar") or ReplicatedStorage:WaitForChild("Crossbar", 10)
		local ok, C = pcall(function() return mod and require(mod) end)
		if not ok or type(C) ~= "table" or not C.client then return end
		local function other(name)
			local okM, m = pcall(function() return require(ReplicatedStorage:FindFirstChild(name)) end)
			return okM and type(m) == "table" and m or nil
		end
		local CardMan = other("CardPlayer")
		-- (its own layer: on the notices' one a button's skin goes behind the card it's on)
		local layer = Instance.new("ScreenGui")
		layer.Name = "CrossbarScreen"
		layer.ResetOnSpawn = false
		layer.DisplayOrder = 4
		layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		layer.Parent = playerGui
		local okC, U = pcall(C.client, { remotes = remotes, player = localPlayer, gui = layer, phone = function() return PHONE end,
			text = text, btn = btn, box = box, corner = corner, theme = THEME, sounds = other("MatchSounds"),
			dress = CardMan and function(part)
				if CardMan.ballReady then CardMan.dress(part, "football", part.Size) end
			end or nil,
			windowOpen = function() return gui.Enabled end, setWindowOpen = setWindowOpen,
			touch = function(on)
				GuiService.TouchControlsEnabled = on
				openGui.Enabled = on and not gui.Enabled -- (MANAGER would sit under his feet)
			end,
			back = function() if not locked then setWindowOpen(true) show(PHONE and "MINIGAMES" or "HUB") end end })
		if okC and U then
			screens.crossbar = U
			if (currentScreen == "HUB" or currentScreen == "MINIGAMES") and gui.Enabled and not locked then show(currentScreen) end
		elseif not okC then
			warn("[Crossbar] " .. tostring(U))
		end
	end)
end)()

------------------------------------------------------------
-- PLAYER V PLAYER, LIVE (src/DuelServer.lua; Mark, 22 Dec): the challenge card (PLAY / NOT NOW), and SKIP, which only
-- happens when both players agree. The match itself is screens.MATCH. All on screens.duel: no new locals here.
------------------------------------------------------------
;(function()
	local U = { card = nil }
	screens.duel = U
	U.notice = notice
	function U.fire(what, value)
		if U.event then U.event:FireServer(what, value) end
	end
	local function drop()
		if U.card then U.card:Destroy() U.card = nil end
		screens.chatBox()
	end
	-- a card in the middle of the screen: words and two buttons; goes by itself after secs
	local function card(name, head, words, yes, no, secs, onYes, onNo)
		drop()
		local f = Instance.new("Frame")
		f.Name = name
		f.Active = true
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.new(0.5, 0, 0, 12)
		f.Size = UDim2.fromOffset(440, 148)
		f.BackgroundColor3 = THEME.header
		f.BorderSizePixel = 0
		f.ZIndex = 60
		f.Parent = noticeGui
		local fit = Instance.new("UIScale")
		local area = noticeGui.AbsoluteSize
		fit.Scale = area.X > 0 and math.clamp(math.min((area.X - 12) / 440, (area.Y - 12) / 148), 0.4, 1) or 1
		fit.Parent = f
		corner(f, 10)
		local ring = Instance.new("UIStroke")
		ring.Color = THEME.accent
		ring.Thickness = 3
		ring.Parent = f
		text(f, head, 10, 6, 420, 32, 22, THEME.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).ZIndex = 61
		text(f, words, 14, 38, 412, 48, 17, THEME.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center).ZIndex = 61
		local y = btn(f, yes, 14, 92, 202, 46, THEME.accent, 18, THEME.header)
		y.Name = "Yes"
		local n = btn(f, no, 224, 92, 202, 46, THEME.panel2, 17)
		n.Name = "No"
		for _, b in ipairs({ y, n }) do
			b.ZIndex = 61
			for _, part in ipairs(b:GetChildren()) do
				if part:IsA("GuiObject") then part.ZIndex = part.Name == "Label" and 63 or 62 end
			end
		end
		U.card = f
		screens.chatBox()
		y.Activated:Connect(function() if U.card == f and onYes() ~= false then drop() end end)
		n.Activated:Connect(function() if U.card == f then drop() if onNo then onNo() end end end)
		task.delay(secs or 20, function() if U.card == f then drop() end end)
	end
	U.askCard = card -- (the Server Cup asks with it too)
	-- TICKETS (Mark: "watch other players' matches when two players play each other, by buying a ticket"): U.matches = what's on
	-- in this server, { id, home, away }. A card says so once (not on top of anything else, and not for a while after NOT NOW);
	-- the WATCH card on MORE GAMES is there as long as a match is on. The watching itself is LivePitch's (handle.sit).
	U.matches, U.price = {}, 5
	U.QUIET = 300 -- seconds without a card after NOT NOW
	function U.offer(i)
		local m = U.matches[i]
		if not m then -- over since the card was drawn
			if currentScreen == "HUB" and not locked then show("HUB") end
			return
		end
		local more = U.matches[i + 1] ~= nil
		card("TicketOffer", "MATCH ON NOW!", string.format("%s v %s. Watch it at the ground?", m.home or "", m.away or ""),
			string.format("TICKET: %d COINS", U.price), more and "NEXT MATCH" or "NOT NOW", 20, function()
				if locked then notice("Finish what you're doing first!") return false end
				if not (screens.livePitch and screens.livePitch.sit) then notice("Matches can't be shown just now.") return end
				U.fire("ticket", m.id) -- (the server checks his coins, and says so if he's already got a ticket)
			end, function()
				if more then U.offer(i + 1) else U.quietUntil = os.clock() + U.QUIET end
			end)
	end
	function U.setMatches(info)
		local had = #U.matches > 0
		U.matches = type(info.list) == "table" and info.list or {}
		U.price = tonumber(info.price) or U.price
		if had ~= (#U.matches > 0) and currentScreen == "HUB" and gui.Enabled and not locked then show("HUB") end
		if #U.matches == 0 and U.card and U.card.Name == "TicketOffer" then drop() end
		if not info.new or locked or U.card or (record.played or 0) == 0 or os.clock() < (U.quietUntil or 0)
			or currentScreen == "NEWCLUB" or currentScreen == "WELCOME" or (screens.livePitch and screens.livePitch.seat) then return end
		for i, m in ipairs(U.matches) do
			if m.id == info.new then U.offer(i) end
		end
	end
	-- a shootout against the computer (MORE GAMES): the server picks the club and the match screen opens
	function U.solo()
		if locked or os.clock() - (U.soloAt or -10) < 1.5 then return end
		U.soloAt = os.clock()
		U.fire("solo")
	end
	-- the messages showing now have been answered: take them off
	function U.quiet()
		for _, f in ipairs(noticeGui:GetChildren()) do
			if f.Name == "Notice" then f:Destroy() end
		end
		if U.card and U.card.Name == "DuelAsk" then drop() end
	end
	-- REMATCH, beside CONTINUE (a computer: at the left, clear of the match's numbers) after any match or shootout against another player. He's asked; if he's pressed it too, it starts.
	-- solo = its words after a shootout against the computer: nobody to ask, the next one starts at once
	function U.rematch(beside, info, solo)
		local w = PHONE and 138 or 200
		local b = btn(beside.Parent, solo or "REMATCH", PHONE and beside.Position.X.Offset - w - 8 or 0, 0, w, beside.Size.Y.Offset, THEME.good, PHONE and 17 or 20, THEME.header)
		b.Name = "Rematch"
		local bh = beside.Size.Y.Offset
		local pic = not PHONE and screens.cellPic(b, "mm-rematch", 6, 4, bh - 8, bh - 8, "RematchPicture") -- (no room on a phone)
		if pic then pic.ZIndex = 5 end
		local asked
		b.MouseButton1Click:Connect(function()
			if asked or locked then return end
			if solo then
				asked = true
				U.fire("solo")
				task.delay(3, function() asked = nil end) -- (it didn't start: press it again)
				return
			end
			b.Text = "ASKING..."
			screens.cellOn(pic, "mm-wait")
			local mine = {}
			asked = mine
			U.againNo = function() -- (he said no, or it couldn't be asked: press it again when you like)
				if asked ~= mine then return end
				asked = nil
				if b.Parent then
					b.Text = "REMATCH"
					screens.cellOn(pic, "mm-rematch")
				end
			end
			U.fire("again")
			task.delay(21, U.againNo)
		end)
		return b
	end
	task.spawn(function()
		local ev = remotes:WaitForChild("Duel", 60)
		if not ev then return end
		U.event = ev
		ev.OnClientEvent:Connect(function(info)
			if type(info) ~= "table" then return end
			if info.t == "ask" and U.card and U.card.Name == "CupTie" then
				U.fire("answer", false) -- (his cup tie comes first)
			elseif info.t == "ask" then
				card("DuelAsk", info.again and "REMATCH?" or info.pens and "PENALTY SHOOTOUT!" or "DERBY CHALLENGE!",
					string.format(info.again and "%s (%s) wants to play you again!" or info.pens and "%s (%s) wants a shootout. Five kicks each!" or "%s (%s) wants to play you. You both make the choices!", info.name or "Someone", info.club or ""),
					"PLAY!", "NOT NOW", info.seconds, function()
						if locked then notice("Finish what you're doing first, then press PLAY!") return false end
						U.fire("answer", true)
					end, function() U.fire("answer", false) end)
				local again = info.again and U.card and screens.cellPic(U.card, "mm-rematch", 392, 4, 40, 40, "RematchPicture")
				if again then again.ZIndex = 61 end
			elseif info.t == "matches" then
				U.setMatches(info)
			elseif info.t == "askGone" then
				drop()
			elseif info.t == "againNo" then
				if U.againNo then U.againNo() end
			elseif info.t == "skip" then
				if info.go then
					drop()
					U.quiet() -- "You want to skip. Waiting for..." is answered
					if U.skipNow then U.skipNow() end
				elseif info.theirs and not info.mine then
					card("DuelSkip", "SKIP TO THE END?", (info.name or "The other player") .. " wants to skip the rest. It only happens if you both agree.",
						"YES, SKIP", "KEEP PLAYING", info.seconds, function() U.fire("skip") end)
				elseif info.mine then
					notice("You want to skip. Waiting for " .. (info.name or "the other player") .. " to agree. Press SKIP again to change your mind.")
				else
					drop()
				end
			elseif info.t == "left" then
				drop()
				if U.alone then U.alone() end
			end
		end)
		ev:FireServer("matches") -- any on already when he joined
	end)
end)()

-- You challenged someone's ground: watch the match
ChallengeResultEvent.OnClientEvent:Connect(function(result)
	if locked and (result.duel or result.cupTie) then
		-- a live match is starting and something's still on this screen (a pack, a final): a few seconds to finish it
		local waited = 0
		while locked and waited < 15 do waited += task.wait(0.25) end
		if locked then notice("Your match started, but your screen was busy. It's being played without you.") return end
	end
	if locked then
		notice(string.format("%s result: %s %d - %d %s", result.derby and "Derby" or "Challenge", result.home, result.homeGoals, result.awayGoals, result.away))
		if result.derbyNews then
			notice(result.derbyNews)
		end
		if result.levelNews then
			notice(result.levelNews)
		end
		if result.celebNews then
			notice(result.celebNews)
		end
		applyState(result.state)
		return
	end
	if result.duel and screens.duel then screens.duel.quiet() end -- "Challenge sent..." has been answered: off the Team Talk
	setWindowOpen(true)
	show("MATCH", result)
end)

-- On your own ground's sign show "Manage", on everyone else's "Challenge"
local promptClub = {} -- challenge prompt -> the club name the server gave it (not weak: Roblox forgets instances in a weak table)
local function tidyPrompts()
	local folder = workspace:FindFirstChild("Grounds")
	if not folder then
		return
	end
	for _, model in ipairs(folder:GetChildren()) do
		local sign = model:FindFirstChild("ClubSign")
		if sign then
			local mine = model:GetAttribute("OwnerUserId") == localPlayer.UserId
			local challengeP = sign:FindFirstChild("ChallengePrompt")
			local manageP = sign:FindFirstChild("ManagePrompt")
			if challengeP then
				challengeP.Enabled = not mine
				-- DERBY: every challenge is v another player on this server; show your record v him
				local owner = Players:GetPlayerByUserId(model:GetAttribute("OwnerUserId") or 0)
				if not mine and owner then
					promptClub[challengeP] = promptClub[challengeP] or challengeP.ObjectText
					local records = manager.derby and manager.derby.records or {}
					local d = records[tostring(owner.UserId)] or { w = 0, d = 0, l = 0 }
					challengeP.ActionText = "DERBY: Challenge " .. promptClub[challengeP]
					challengeP.ObjectText = string.format("Your derby record v %s: %d-%d-%d", owner.DisplayName, d.w, d.d, d.l)
				end
			end
			if manageP then
				manageP.Enabled = mine
			end
		end
	end
end
openB.MouseButton1Click:Connect(function()
	setWindowOpen(true)
end)
setWindowOpen(true)

------------------------------------------------------------
-- STARTING UP: get your save from the server
------------------------------------------------------------
StateChanged.OnClientEvent:Connect(function(state)
	applyState(state)
	-- a celebration bought with Robux arrives here: show it unlocked
	if not locked and gui.Enabled then
		if currentScreen == "CELEBS" and screens.lastArgs and screens.lastArgs[2] then return end -- (picking one for a player)
		if currentScreen == "CELEBS" or currentScreen == "SHOP" or currentScreen == "LOOKS" then show(currentScreen) end
	end
end)
refreshHeader()
task.spawn(function()
	-- the server may still be loading your save, so keep asking
	-- (it was an empty dark window meanwhile, HOME sitting over the club's name: this covers it until the first screen's up)
	local hello = Instance.new("TextLabel")
	hello.Name = "StartingUp"
	hello.Size = UDim2.fromScale(1, 1)
	hello.BackgroundColor3 = THEME.bg
	hello.BorderSizePixel = 0
	hello.Text = "Opening the gates..."
	hello.TextColor3 = THEME.text
	hello.Font = Enum.Font.GothamBold
	hello.TextSize = PHONE and 22 or 34
	hello.ZIndex = 90
	hello.Active = true
	hello.Parent = app
	screens.readyCards()
	local state
	repeat
		local ok, result = pcall(function()
			return GetStateRemote:InvokeServer()
		end)
		state = ok and result or nil
		if not state then
			task.wait(1)
		end
	until state
	applyState(state)
	if screens.sound then screens.sound.set(state and state.mute) end -- SOUND: OFF, as he left it last time
	task.delay(0.1, function() hello:Destroy() end) -- (whatever happens below, it goes)
	-- first time (or an old save): pick your player-manager's position first; the guided
	-- tour then starts when they press DONE (see screens.YOURPLAYER)
	local function maybeTutorial()
		if startTutorial and not state.tutorialDone and not ((state.record and state.record.played or 0) > 0) then
			startTutorial(true)
		end
	end
	if not state.clubCreated then
		-- CREATE YOUR CLUB first (name, badge, kit, stadium); its last step goes on to YOUR PLAYER
		-- and the tutorial, as below (see screens.NEWCLUB)
		screens.mark("ready to play", true)
		show(screens.firstScreen(state))
	elseif state.me and not state.me.picked then
		show("YOURPLAYER")
	else
		show("CLUB")
		maybeTutorial()
	end
end)

-- count down to the next free pack, and keep the board fitted to the screen
task.spawn(function()
	while true do
		task.wait(1)
		refreshHeader()
		if relayout() and currentScreen then
			if currentScreen == "KITS" and redrawKit then redrawKit() else show(currentScreen) end
		end
		tidyPrompts()
	end
end)


-- Cheer locally in short waves near the camera. Stop tracking removed parts.
local crowd={}
local groundOf={} -- (not weak: it would forget them; emptied when a part goes)
local function track(p)
	-- Your real badge on the stands, over the gate and on the scoreboard (branch crest-surfaces):
	-- the ground only sends the badge key; draw the same picture as the Club screen here.
	-- Classic (lettered) badges at 112 squares a side, the others at 56, as the screens do.
	local key=p:GetAttribute("BadgeKey")
	if key then
		if not p:FindFirstChild("ClubCrest") then
			local style=Badge.decode(key)
			if style then
				style=Data.style(style)
				local size=p:GetAttribute("BadgeSize") or 100
				if size<200 then style=Badge.plain(style) end -- (laurels and ribbons only on the big ones: the one over the gate is a round sign)
				pcall(Badge.mount,p,style,0,0,size,math.min(size,style.shape>=13 and 112 or 56))
			end
		end
		return
	end
	if p.Name=="Scarf" or p.Name=="AwayFlag" or p.Name:sub(1,5)=="Cheer" then -- a cheering fan moves as one
		crowd[p]={p.CFrame,p:GetAttribute("Seat") or p.Position} -- seat read once, not every update
		local g=p
		while g.Parent and g.Parent.Name~="Grounds" do g=g.Parent end
		groundOf[p]=g.Parent and g or nil -- DERBY: that ground's "Derby" attribute makes him cheer harder
	end
end
local grounds=workspace:WaitForChild("Grounds")
grounds.DescendantAdded:Connect(track)
grounds.DescendantRemoving:Connect(function(p) crowd[p]=nil groundOf[p]=nil end)
for _,p in ipairs(grounds:GetDescendants()) do track(p) end
task.spawn(function() while true do task.wait(1) pcall(tvFaces.hang) end end) -- THE LEAGUE TV: its faces on whatever TV is in the world now
-- FAR-GROUND DETAIL (Mark 21 Dec, "just needs to be optimised so everyone can play"): on this screen only, a ground
-- far from the camera keeps its fans' bodies and heads; their wee pieces (eyes, hands, scarves, caps: Supporters.isDetail)
-- are taken out of the world until you come back near. A full ground goes from about 2970 parts to 1500. Phones and
-- low graphics settings switch nearer. The server's grounds aren't touched, so nobody else is affected.
task.spawn(function()
	local mod=ReplicatedStorage:FindFirstChild("Supporters") or ReplicatedStorage:WaitForChild("Supporters",10)
	local ok,S=pcall(require,mod)
	if not (mod and ok and type(S)=="table" and S.isDetail) then return end
	local function reach() -- from the ground's centre; fans within the cheering reach always keep everything
		local low=PHONE
		pcall(function()
			local q=UserSettings():GetService("UserGameSettings").SavedQualityLevel
			if q~=Enum.SavedQualitySetting.Automatic and q.Value<=3 then low=true end
		end)
		return low and 200 or 280
	end
	local state={} -- ground -> { far, dirty, centre, hidden = {part -> parent} }
	local function watch(g)
		if state[g] or not g:IsA("Model") then return end
		local st={far=false,dirty=false,hidden={},fans=true}
		state[g]=st
		g.ChildAdded:Connect(function() st.dirty,st.fans=true,true end)
		g.Destroying:Connect(function() state[g]=nil end)
	end
	for _,g in ipairs(grounds:GetChildren()) do watch(g) end
	grounds.ChildAdded:Connect(function(g) task.wait(1) watch(g) end)
	while true do
		task.wait(1)
		local cam=workspace.CurrentCamera
		if cam then
			local eye=cam.CFrame.Position
			local FAR=reach()
			for g,st in pairs(state) do
				if not st.centre then local okB,box=pcall(g.GetBoundingBox,g) st.centre=okB and box.Position or nil end
				local d=st.centre and (st.centre-eye).Magnitude or 0
				local far=d>(st.far and FAR-20 or FAR) -- a little give, so standing on the line doesn't flip it
				-- PHONES: the front two rows keep the rounded shapes, the rest are blocks with eyes (a full ground: about 726,000
				-- triangles before, 354,000 with one round row, 24 Dec; which rows: BackRow in StadiumBuilder). Gone for good on this screen; new fans get the same.
				if PHONE and st.fans then
					st.fans=false
					local n=0
					for _,p in ipairs(g:GetChildren()) do
						if p:GetAttribute("BackRow") then
							local mesh=p:FindFirstChildOfClass("SpecialMesh")
							if mesh then mesh:Destroy() n=n+1 if n%400==0 then task.wait() end end
						end
					end
				end
				if far and (not st.far or st.dirty) then
					st.far,st.dirty=true,false
					local n=0
					for _,p in ipairs(g:GetChildren()) do
						if p:IsA("BasePart") and S.isDetail(p.Name,p.Size) then
							st.hidden[p]=g
							local r=crowd[p] if r then p.CFrame=r[1] end -- back to rest first, or he comes back higher each time
							p.Parent=nil
							n=n+1
							if n%400==0 then task.wait() end -- spread a big ground over a few frames
						elseif p:IsA("BasePart") and p:GetAttribute("Seat") then -- (24 Dec) from there his rounded body and head may as well be blocks
							local mesh=p:FindFirstChildOfClass("SpecialMesh")
							if mesh then st.hidden[mesh]=p mesh.Parent=nil n=n+1 if n%400==0 then task.wait() end end
						end
					end
				elseif not far and st.far then
					st.far,st.dirty=false,false
					local n=0
					for p,parent in pairs(st.hidden) do
						pcall(function() p.Parent=parent end) -- (a fan the server has since removed stays gone)
						n=n+1
						if n%400==0 then task.wait() end
					end
					table.clear(st.hidden)
				end
			end
		end
	end
end)
-- GPT's matchday streets: the fans' loops, walking in and out, coaches and the cup parade, on this
-- screen only (MatchdayStreets.startClient; missing module = the forecourt just stands still)
task.spawn(function()
	local m=ReplicatedStorage:FindFirstChild("MatchdayStreets") or ReplicatedStorage:WaitForChild("MatchdayStreets",10)
	if not m then return end
	local ok,S=pcall(require,m)
	if ok and type(S)=="table" and S.startClient then
		local ok2,err=pcall(S.startClient)
		if not ok2 then warn("[Streets] "..tostring(err)) end
	end
end)
local elapsed=0
RunService.RenderStepped:Connect(function()
 local o=kitOrbit
 if not o or not gui.Enabled then return end
 local a=(os.clock()-o.start)*.85
 if o.sway then a=math.sin(a)*.62 end -- facing you, turning a little each way (never side on)
 local d=o.distance
 o.camera.CFrame=CFrame.lookAt(o.focus+Vector3.new(math.sin(a)*d,d*.035,math.cos(a)*d),o.focus)
end)
-- PERFORMANCE (Mark 21 Dec, "phone is getting a bit choppy... in game"): the seat is read once when the fan
-- arrives; phones step it less often and only near the camera; nothing moves while the manager window covers
-- the world (it can't be seen), and the lists are reused instead of made new every step.
local crowdParts,crowdFrames,derbyOf={},{},{}
RunService.Heartbeat:Connect(function(dt)
	elapsed=elapsed+dt
	if elapsed<(PHONE and .14 or .08) or not workspace.CurrentCamera or GuiService.ReducedMotionEnabled then return end
	elapsed=0
	if gui.Enabled then return end
	local eye=workspace.CurrentCamera.CFrame.Position
	local t=os.clock()*5
	local parts,frames=crowdParts,crowdFrames
	table.clear(parts)
	table.clear(frames)
	table.clear(derbyOf)
	local reach=PHONE and 130 or 190
	for p,r in pairs(crowd) do
		local rest,pos=r[1],r[2] -- one timing per fan, so he moves as one
		if (pos-eye).Magnitude<reach then
			local g=groundOf[p]
			local derby=false
			if g then
				derby=derbyOf[g]
				if derby==nil then derby=g:GetAttribute("Derby")==true derbyOf[g]=derby end
			end
			-- a derby: up more often and higher (same slow wave, so no flashing)
			local rise=math.max(0,math.sin(t+pos.X*.16+pos.Z*.21))^(derby and 2 or 4)
			table.insert(parts,p)
			table.insert(frames,rest+Vector3.new(0,(derby and 1.1 or .65)*rise,0))
		end
	end
	workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
end)
