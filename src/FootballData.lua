-- FootballData: every player, club and kit in the game.
-- This is a ModuleScript. It lives in ReplicatedStorage and MUST be
-- named FootballData so the other scripts can find it.

local Data = {}

------------------------------------------------------------
-- YOUR CLUB: name and kit colours (red, green, blue, 0 to 255)
-- pattern can be "plain", "sash", "band", "stripe", "stripes" or "hoops"
------------------------------------------------------------
Data.MY_TEAM_NAME = "My Team FC"
Data.MY_KIT = { shirt = {0,190,190}, trim = {255,214,0}, shorts = {20,30,80}, pattern = "sash" }

------------------------------------------------------------
-- PLAYER STATS (all 1 to 100):
--   Rating  = overall, and for a keeper it's his shot-stopping
--   ATT     = shooting and getting into chances
--   DEF     = tackling and marking
--   PAS     = passing and keeping the ball
-- Position is where they're best: GK, DEF, MID or FWD.
-- Play someone out of position and they play worse.
-- Leave ATT/DEF/PAS off and they're worked out from the
-- rating and position.
------------------------------------------------------------
local PROFILE = {
	GK = { att = 0.20, def = 0.40, pas = 0.50 },
	DEF = { att = 0.35, def = 1.00, pas = 0.65 },
	MID = { att = 0.75, def = 0.65, pas = 1.00 },
	FWD = { att = 1.00, def = 0.35, pas = 0.70 },
}

local function P(name, pos, rating, att, def, pas, look)
	local prof = PROFILE[pos]
	return {
		name = name,
		pos = pos,
		ovr = rating,
		look = look or "standard look",
		att = att or math.floor(rating * prof.att + 0.5),
		def = def or math.floor(rating * prof.def + 0.5),
		pas = pas or math.floor(rating * prof.pas + 0.5),
	}
end

-- YOUR SQUAD:  name, position, rating, ATT, DEF, PAS

local MY_SQUAD = {
	P("Barry Gloves", "GK", 74, 15, 30, 45),
	P("Big Tam Hedley", "DEF", 76, 30, 78, 50),
	P("Stevie Slidetackle", "DEF", 73, 20, 80, 45),
	P("Kevin Clearance", "DEF", 71, 25, 72, 50),
	P("The Wall", "DEF", 75, 15, 85, 40),
	P("Desmond Nutmeg", "MID", 77, 60, 50, 80),
	P("Wee Gerry Dribble", "MID", 78, 70, 40, 78),
	P("Paddy Passmaster", "MID", 76, 50, 55, 85),
	P("Lenny Longshot", "MID", 72, 72, 40, 65),
	P("Rocket Ronnie", "FWD", 80, 85, 25, 55),
	P("Hat-trick Harry", "FWD", 78, 82, 30, 60),
	P("Big Sammy Header", "FWD", 72, 74, 45, 50),
}

------------------------------------------------------------
-- OPPONENTS: parody clubs. Players are loosely based on each
-- club's current first team (December 2026), with daft names.
-- No real crests, kits or faces.
--
-- Stars have hand-set ATT/DEF/PAS. Anyone without them gets
-- stats worked out from rating and position.
--
-- LOOK is a rough avatar note for later (skin, hair, beard),
-- just enough to give a nod to the real player. Blank means
-- a standard look.
------------------------------------------------------------
local CLUBS = {
	{ name = "Not So Real Madrid", kit = { shirt = {245,245,245}, trim = {212,175,55}, shorts = {245,245,245}, pattern = "band" }, formation = "4-4-2", squad = {
		P("Tibo Cortwah", "GK", 89, nil, nil, nil, "light skin, short brown hair, stubble, very tall"),
		P("Fede Valverdish", "DEF", 84, 70, 78, 82, "light skin, short dark hair, beard"),
		P("Alvaro Carrierbag", "DEF", 80, nil, nil, nil, "light skin, short dark hair"),
		P("Toni Rudeager", "DEF", 83, 35, 86, 60, "dark skin, shaved head, beard"),
		P("Dean Housein", "DEF", 82, 35, 82, 72, "light skin, short dark hair, tall"),
		P("Bernardo Silvery", "MID", 85, 72, 60, 88, "light skin, short dark curly hair, beard"),
		P("Arda Guller", "MID", 84, 80, 40, 86, "light skin, swept dark hair, light beard"),
		P("Eddie Camavingo", "MID", 83, 62, 78, 82, "dark skin, short twists"),
		P("Jude Bellringham", "MID", 89, 86, 68, 85, "brown skin, short black hair, light beard"),
		P("Vinny Junior Junior", "FWD", 89, 90, 30, 78, "dark skin, short black twists"),
		P("Kylian Mbappay", "FWD", 92, 95, 30, 78, "dark skin, shaved head"),
	} },
	{ name = "Barcelonely", kit = { shirt = {0,77,152}, trim = {165,0,68}, shorts = {0,50,110}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Joan Garcialot", "GK", 85, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jules Countdee", "DEF", 85, 45, 85, 72, "dark skin, curly black hair"),
		P("Pau Cubarsee", "DEF", 84, 30, 84, 82, "light skin, short dark hair, young"),
		P("Eric Garlicia", "DEF", 80, 35, 79, 78, "light skin, short dark hair"),
		P("Joao Cancello", "DEF", 81, 68, 74, 82, "tan skin, short black hair, beard"),
		P("Gavvy", "MID", 83, 65, 72, 84, "light skin, longer dark hair"),
		P("Fermin Lopes", "MID", 82, 80, 55, 78, "light skin, short dark hair"),
		P("Rodri-Go-Go", "MID", 88, 66, 85, 92, "light skin, short brown hair, beard"),
		P("Karim Adeyummy", "FWD", 81, 82, 28, 64, "brown skin, dark curly hair"),
		P("Gabriel Jesters", "FWD", 80, 80, 40, 72, "brown skin, short black hair, light beard"),
		P("Anthony Gordonzola", "FWD", 83, 84, 40, 72, "light skin, short dark hair"),
	} },
	{ name = "Manchester Untied", kit = { shirt = {218,41,28}, trim = {25,25,25}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Senne Lammbchops", "GK", 80, nil, nil, nil, "light skin, short fair hair"),
		P("Diogo Dolly", "DEF", 79, 62, 76, 74, "light skin, dark hair, beard"),
		P("Luke Pshaw", "DEF", 77, 55, 76, 74, "light skin, short brown hair, stubble"),
		P("Leny Yo-Yo-Ro", "DEF", 80, 30, 81, 70, "dark skin, short black hair, young"),
		P("Harry McGuyver", "DEF", 78, 45, 79, 66, "light skin, short brown hair, beard"),
		P("Andrey Sandals", "MID", 76, nil, nil, nil, "tan skin, short dark hair"),
		P("Youri Tealemons", "MID", 79, 68, 62, 82, "light skin, light brown hair, beard"),
		P("Mason Mountain", "MID", 78, 74, 58, 78, "light skin, short brown hair"),
		P("Bruno Furnandes", "MID", 86, 84, 50, 91, "light skin, dark hair, stubble"),
		P("Bryan Mbeehive", "FWD", 84, 85, 35, 72, "dark skin, short black hair, beard"),
		P("Matheus Cuna-Matata", "FWD", 82, 82, 40, 76, "tan skin, short dark curly hair, beard"),
	} },
	{ name = "Liverpuddle", kit = { shirt = {200,16,46}, trim = {245,245,245}, shorts = {200,16,46}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Alisson Backer", "GK", 88, nil, nil, nil, "light skin, brown hair, full beard"),
		P("Joe Gnomez", "DEF", 79, 30, 80, 66, "dark skin, short black hair"),
		P("Milos Kerkfez", "DEF", 80, 62, 76, 74, "light skin, short dark hair"),
		P("Ronald Arrowjo", "DEF", 82, 35, 85, 62, "brown skin, short black hair, beard"),
		P("Jeremy Jackknife", "DEF", 79),
		P("Trey Nyomi", "MID", 76, 64, 58, 78, "dark skin, short black hair, young"),
		P("Victor Munchoz", "MID", 77),
		P("Dominik Sobbyslai", "MID", 85, 82, 62, 85, "light skin, slicked blond hair"),
		P("Florian Wurtz", "MID", 87, 84, 45, 90, "light skin, short brown hair"),
		P("Cody Gakpoo", "FWD", 84, 84, 35, 72, "dark skin, short black hair, tall"),
		P("Alex Ice-ak", "FWD", 88, 90, 30, 74, "dark skin, short black hair, light beard, tall"),
	} },
	{ name = "Arsenull", kit = { shirt = {239,1,7}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("David Raya-Ray", "GK", 87, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jurrien Timberrr", "DEF", 84, 55, 84, 76, "dark skin, short black hair"),
		P("Ezri Conker", "DEF", 82, 35, 83, 70, "dark skin, short black hair"),
		P("Big Gabi Magaloads", "DEF", 87, 50, 89, 66, "brown skin, short black hair, beard"),
		P("Ricky Cauliflori", "DEF", 82, 45, 82, 76, "light skin, long dark hair, beard"),
		P("Mikel Merinwo", "MID", 82, 74, 74, 78, "light skin, dark hair, beard"),
		P("Bruno Gimme-Raes", "MID", 86, 70, 80, 88, "tan skin, dark hair, beard"),
		P("Martin Odegood", "MID", 87, 80, 50, 92, "light skin, brown hair"),
		P("Noni Maddukey", "FWD", 82, 82, 30, 70, "dark skin, short black twists"),
		P("Chris Sole-Is", "FWD", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Kai Havefuns", "FWD", 84, 84, 45, 78, "light skin, brown hair, very tall"),
	} },
	{ name = "Chelsea Buns", kit = { shirt = {3,70,148}, trim = {245,245,245}, shorts = {3,70,148}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Emi Martineezy", "GK", 85, nil, nil, nil, "light skin, short dark hair, stubble"),
		P("Marco Palestrami", "DEF", 77),
		P("Pep Chavaroni", "DEF", 77),
		P("Josh Achoompong", "DEF", 77, 35, 78, 64, "dark skin, short black hair, young"),
		P("Levi Colwool", "DEF", 82, 35, 83, 78, "light skin, short light brown hair"),
		P("Moises Kayceedo", "MID", 87, 60, 90, 82, "brown skin, short black hair"),
		P("Romeo Lavvy", "MID", 80, 55, 80, 80, "dark skin, short black hair"),
		P("Cole Palmtree", "MID", 88, 88, 40, 92, "light skin, short brown hair, skinny"),
		P("Pedro Netto", "FWD", 82, 82, 35, 76, "light skin, dark hair, beard"),
		P("Morgan Rogerthat", "FWD", 82, 82, 40, 76, "brown skin, short dark hair"),
		P("Danny Wellbake", "FWD", 75, 76, 35, 64, "dark skin, shaved head, beard"),
	} },
	{ name = "Spurz", kit = { shirt = {245,245,245}, trim = {19,34,87}, shorts = {19,34,87}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Tony Kinksky", "GK", 77, nil, nil, nil, "light skin, short brown hair"),
		P("Pedro Porrage", "DEF", 81, 68, 74, 80, "light skin, dark hair, beard"),
		P("Jan Paul van Heckle", "DEF", 80, 35, 82, 70, "light skin, short brown hair"),
		P("Marcos Seneezy", "DEF", 78, 35, 79, 72, "light skin, longer dark hair, beard"),
		P("Andy Robber-Son", "DEF", 80, 62, 74, 82, "light skin, short brown hair, stubble"),
		P("Sandro Toenaili", "MID", 84, 66, 80, 85, "light skin, long dark hair, beard"),
		P("James Madsun", "MID", 80, 80, 40, 85, "light skin, short dark hair, beard"),
		P("Rodrigo Bentancurd", "MID", 79, 55, 78, 78, "light skin, long dark hair in a bun"),
		P("Mo Kuddles", "FWD", 81, 82, 35, 74, "dark skin, short black hair"),
		P("Dom Solankey", "FWD", 79, 80, 40, 68, "dark skin, short black hair, beard"),
		P("Omar Marmoose", "FWD", 82, 84, 30, 72, "tan skin, dark hair, beard"),
	} },
	{ name = "Bayern Munchies", kit = { shirt = {220,5,45}, trim = {245,245,245}, shorts = {220,5,45}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Sven Uhlright", "GK", 76, nil, nil, nil, "light skin, short brown hair"),
		P("Josip Stanislick", "DEF", 80, 50, 79, 74, "light skin, short dark hair"),
		P("Nathaniel Brownie", "DEF", 78),
		P("Kim Min-Jam", "DEF", 82, 35, 85, 66, "short black hair"),
		P("Jonathan Tahdah", "DEF", 84, 35, 86, 70, "dark skin, short black hair, beard, tall"),
		P("Tom Biscuit", "MID", 78, 66, 62, 80, "light skin, short hair, young"),
		P("Aleks Pavlova", "MID", 84, 62, 74, 88, "light skin, short dark hair"),
		P("Lenny Karl-Karl", "MID", 80, 80, 40, 78, "light skin, brown hair, young"),
		P("Michael Olisay", "FWD", 88, 88, 35, 86, "dark skin, short black hair"),
		P("Noah Codjo-Eh", "FWD", 74),
		P("Luis Dizzy", "FWD", 86, 87, 35, 76, "brown skin, curly black hair"),
	} },
	{ name = "Paris Saint-Germaine", kit = { shirt = {0,45,95}, trim = {218,41,28}, shorts = {0,45,95}, pattern = "stripe" }, formation = "4-3-3", squad = {
		P("Matvey Safe-Onov", "GK", 82, nil, nil, nil, "light skin, short hair, tall"),
		P("Achraf Hakeemee", "DEF", 87, 78, 80, 82, "tan skin, short black hair"),
		P("Lucas Hernandeez", "DEF", 80, 35, 81, 70, "light skin, short dark hair, beard"),
		P("Marquinhoops", "DEF", 83, 35, 84, 78, "tan skin, short dark hair, beard"),
		P("Willian Poncho", "DEF", 84, 30, 86, 70, "dark skin, short black hair"),
		P("Vitamina", "MID", 89, 70, 70, 93, "light skin, short dark hair, beard, small"),
		P("Warren Zaire-Memory", "MID", 82, 66, 78, 80, "dark skin, short black hair, young"),
		P("Dro Fernandough", "MID", 77, nil, nil, nil, "light skin, young"),
		P("Ferran Torrent", "FWD", 80, 81, 35, 72, "light skin, short dark hair"),
		P("Quentin Njam-Toe", "FWD", 74),
		P("Mika Gods", "FWD", 78),
	} },
	{ name = "Juventusk", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "3-5-2", squad = {
		P("Guglielmo Vicarrot", "GK", 83, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Pierre Kaloo-Loo", "DEF", 82, 40, 82, 72, "dark skin, short black hair"),
		P("Gleison Breeze", "DEF", 85, 35, 88, 64, "brown skin, short black hair, beard"),
		P("Jhon Lucumber", "DEF", 80, 30, 81, 70, "dark skin, short black hair"),
		P("Francisco Concession", "MID", 80, 80, 35, 76, "light skin, dark hair, small"),
		P("Zeki Chellick", "MID", 74, nil, nil, nil, "light skin, dark hair, beard"),
		P("Weston McKennut", "MID", 78, 70, 72, 74, "brown skin, dyed blond twists"),
		P("Andrea Cambiasco", "MID", 81, 66, 72, 82, "light skin, short dark hair"),
		P("Teun Koopmanners", "MID", 80, 76, 60, 82, "light skin, short blond hair"),
		P("Kerim Alajbanana", "FWD", 75, nil, nil, nil, "light skin, young"),
		P("Nick Woltemaid", "FWD", 80, 81, 40, 74, "light skin, short dark hair, very tall"),
	} },
	{ name = "Ajacks", kit = { shirt = {245,245,245}, trim = {210,18,46}, shorts = {245,245,245}, pattern = "stripe" }, formation = "4-3-3", squad = {
		P("Maarten Peas", "GK", 74, nil, nil, nil, "light skin"),
		P("Anton Gooey", "DEF", 73, nil, nil, nil, "light skin"),
		P("Aaron Bowlman", "DEF", 72, nil, nil, nil, "light skin"),
		P("Youri Bass", "DEF", 73, nil, nil, nil, "light skin"),
		P("Jorthy Rosie", "DEF", 70),
		P("Davy Klassic", "MID", 74, 72, 55, 76, "light skin, fair hair"),
		P("Sofyan Amrabbit", "MID", 77, 50, 80, 74, "tan skin, dark hair, beard"),
		P("Julian Brand-New", "MID", 78, 74, 45, 82, "light skin, brown hair, beard"),
		P("Rayane Bouncida", "FWD", 74),
		P("Tolu Arrowcod", "FWD", 75, 77, 40, 60, "dark skin, short black hair, very tall"),
		P("Oscar Gluck", "FWD", 76, 76, 30, 72, "light skin, dark hair, small"),
	} },
	{ name = "Celtick", kit = { shirt = {0,135,81}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "hoops" }, formation = "3-4-3", squad = {
		P("Villy Sinisalad", "GK", 70, nil, nil, nil, "light skin"),
		P("Cam Carter-Vicars", "DEF", 75, 30, 78, 64, "brown skin, short black hair, big lad"),
		P("Auston Trustee", "DEF", 71, nil, nil, nil, "light skin, short brown hair"),
		P("Liam Fishscales", "DEF", 72, nil, nil, nil, "light skin"),
		P("Colby Doughnut-Van", "MID", 68),
		P("Kieran Tierknee", "MID", 74, 55, 70, 74, "light skin, dark hair, beard"),
		P("Mika Bower", "MID", 71),
		P("Callum McGrigger", "MID", 76, 60, 66, 82, "light skin, short brown hair, beard"),
		P("Camilo Durian", "FWD", 70),
		P("Benji Nighgreen", "FWD", 74, 75, 35, 72, "light skin"),
		P("Luke McCow", "FWD", 72, 72, 40, 70, "light skin"),
	} },
	{ name = "Rangerz", kit = { shirt = {27,69,143}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Ivor Panda", "GK", 72),
		P("Dujon Shilling", "DEF", 70),
		P("Ollie Mak-a-Cuppa", "DEF", 69),
		P("Manny Fernando", "DEF", 71),
		P("James Pen-n-Rice", "DEF", 70),
		P("Dan Kneel", "MID", 70),
		P("Nico Rasher", "MID", 73, 55, 74, 72, "light skin"),
		P("Kim Mint-Sauce", "MID", 70),
		P("Djeidi Gaspama", "MID", 72),
		P("Ryan Nadir", "FWD", 71),
		P("Kevin Kelpie", "FWD", 69),
	} },
}


------------------------------------------------------------
-- STARS: worked out from rating
------------------------------------------------------------
function Data.starsFor(rating)
	if rating >= 86 then
		return 5
	elseif rating >= 80 then
		return 4
	elseif rating >= 75 then
		return 3
	elseif rating >= 70 then
		return 2
	end
	return 1
end

Data.P = P
Data.MY_SQUAD = MY_SQUAD
Data.CLUBS = CLUBS

------------------------------------------------------------
-- STICKERS: every collectable player, and how likely each is
-- to come out of a pack (bigger = more common, so 5-star
-- players are the hard ones to find)
------------------------------------------------------------
Data.CARD_LOOKS = {
	["Not So Real Madrid|Vinny Junior Junior"] = {face="grin", tape={255,255,255}},
	["Not So Real Madrid|Tibo Cortwah"] = {face="focus", captain=true},
}

Data.STAR_WEIGHTS = { [1] = 10, [2] = 8, [3] = 6, [4] = 3, [5] = 1.5 }

Data.ALL = {}
Data.BY_KEY = {}
for _, club in ipairs(CLUBS) do
	for _, p in ipairs(club.squad) do
		local stars = Data.starsFor(p.ovr)
		local e = {
			key = club.name .. "|" .. p.name,
			player = p,
			club = club,
			stars = stars,
			weight = Data.STAR_WEIGHTS[stars],
		}
		p.appearance = Data.CARD_LOOKS[e.key]
		table.insert(Data.ALL, e)
		Data.BY_KEY[e.key] = e
	end
end
table.sort(Data.ALL, function(a, b)
	if a.club.name ~= b.club.name then
		return a.club.name < b.club.name
	end
	return a.player.ovr > b.player.ovr
end)

local totalWeight = 0
for _, e in ipairs(Data.ALL) do
	totalWeight += e.weight
end

function Data.drawSticker()
	local roll = math.random() * totalWeight
	for _, e in ipairs(Data.ALL) do
		roll -= e.weight
		if roll <= 0 then
			return e
		end
	end
	return Data.ALL[#Data.ALL]
end

return Data
