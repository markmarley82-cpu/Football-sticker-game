--!nocheck
-- (The player list is too big for Studio's type checker, so it is switched off for this file. It doesn't change how the game runs.)
-- FootballData: every player, club and kit in the game.
-- This is a ModuleScript. It lives in ReplicatedStorage and MUST be
-- named FootballData so the other scripts can find it.

local Data = {}

------------------------------------------------------------
-- YOUR CLUB: name and kit colours (red, green, blue, 0 to 255)
-- pattern can be "plain", "sash", "band", "stripe", "stripes" or "hoops"
------------------------------------------------------------
Data.MY_TEAM_NAME = "My Team FC"
-- YOUR TEAM'S BOOTS (Mark, 24 Dec: "all black until you buy them"): everyone in your team wears black boots, or the
-- coloured pair you've bought in the looks shop and put on. Clubs from the league keep the boots on their stickers.
Data.BLACK_BOOTS = {26,29,43}
Data.MY_KIT = { shirt = {0,190,190}, trim = {255,214,0}, shorts = {20,30,80}, pattern = "sash", boots = Data.BLACK_BOOTS }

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
-- The wee local clubs at the end have completely made-up players.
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
		P("Fede Valverdish", "DEF", 87, 70, 78, 82, "light skin, short dark hair, beard"),
		P("Alvaro Carrierbag", "DEF", 82, nil, nil, nil, "light skin, short dark hair"),
		P("Toni Rudeager", "DEF", 85, 35, 86, 60, "dark skin, shaved head, beard"),
		P("Dean Housein", "DEF", 84, 35, 82, 72, "light skin, short dark hair, tall"),
		P("Bernardo Silvery", "MID", 85, 72, 60, 88, "light skin, short dark curly hair, beard"),
		P("Arda Guller", "MID", 84, 80, 40, 86, "light skin, swept dark hair, light beard"),
		P("Eddie Camavingo", "MID", 83, 62, 78, 82, "dark skin, short twists"),
		P("Jude Bellringham", "MID", 89, 86, 68, 85, "brown skin, short black hair, light beard"),
		P("Vinny Junior Junior", "FWD", 89, 90, 30, 78, "dark skin, short black twists"),
		P("Kylian Mbappay", "FWD", 92, 95, 30, 78, "dark skin, shaved head"),
	} },
	{ name = "Barcelonely", kit = { shirt = {0,77,152}, trim = {165,0,68}, shorts = {0,50,110}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Joan Garcialot", "GK", 85, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jules Countdee", "DEF", 88, 45, 85, 72, "dark skin, curly black hair"),
		P("Pau Cubarsee", "DEF", 87, 30, 84, 82, "light skin, short dark hair, young"),
		P("Eric Garlicia", "DEF", 82, 35, 79, 78, "light skin, short dark hair"),
		P("Joao Cancello", "DEF", 83, 68, 74, 82, "tan skin, short black hair, beard"),
		P("Gavvy", "MID", 83, 65, 72, 84, "light skin, longer dark hair"),
		P("Fermin Lopes", "MID", 82, 80, 55, 78, "light skin, short dark hair"),
		P("Rodri-Go-Go", "MID", 88, 66, 85, 92, "light skin, short brown hair, beard"),
		P("Karim Adeyummy", "FWD", 81, 82, 28, 64, "brown skin, dark curly hair"),
		P("Gabriel Jesters", "FWD", 80, 80, 40, 72, "brown skin, short black hair, light beard"),
		P("Anthony Gordonzola", "FWD", 83, 84, 40, 72, "light skin, short dark hair"),
	} },
	{ name = "Manchester Untied", kit = { shirt = {218,41,28}, trim = {25,25,25}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Senne Lammbchops", "GK", 80, nil, nil, nil, "light skin, short fair hair"),
		P("Diogo Dolly", "DEF", 79, 62, 76, 74, "light skin, dark hair, beard"),
		P("Luke Pshaw", "DEF", 77, 55, 76, 74, "light skin, short brown hair, stubble"),
		P("Leny Yo-Yo-Ro", "DEF", 82, 30, 81, 70, "dark skin, short black hair, young"),
		P("Harry McGuyver", "DEF", 78, 45, 79, 66, "light skin, short brown hair, beard"),
		P("Andrey Sandals", "MID", 76, nil, nil, nil, "tan skin, short dark hair"),
		P("Youri Tealemons", "MID", 82, 71, 65, 85, "light skin, light brown hair, beard"),
		P("Mason Mountain", "MID", 78, 74, 58, 78, "light skin, short brown hair"),
		P("Bruno Furnandes", "MID", 86, 84, 50, 91, "light skin, dark hair, stubble"),
		P("Bryan Mbeehive", "FWD", 84, 85, 35, 72, "dark skin, short black hair, beard"),
		P("Matheus Cuna-Matata", "FWD", 82, 82, 40, 76, "tan skin, short dark curly hair, beard"),
	} },
	{ name = "Liverpuddle", kit = { shirt = {200,16,46}, trim = {245,245,245}, shorts = {200,16,46}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Alisson Backer", "GK", 88, nil, nil, nil, "light skin, brown hair, full beard"),
		P("Joe Gnomez", "DEF", 79, 30, 80, 66, "dark skin, short black hair"),
		P("Milos Kerkfez", "DEF", 82, 62, 76, 74, "light skin, short dark hair"),
		P("Ronald Arrowjo", "DEF", 84, 35, 85, 62, "brown skin, short black hair, beard"),
		P("Jeremy Jackknife", "DEF", 79),
		P("Trey Nyomi", "MID", 70, 58, 52, 72, "dark skin, short black hair, young"),
		P("Victor Munchoz", "MID", 77),
		P("Dominik Sobbyslai", "MID", 85, 82, 62, 85, "light skin, slicked blond hair"),
		P("Florian Wurtz", "MID", 87, 84, 45, 90, "light skin, short brown hair"),
		P("Cody Gakpoo", "FWD", 84, 84, 35, 72, "dark skin, short black hair, tall"),
		P("Alex Ice-ak", "FWD", 88, 90, 30, 74, "dark skin, short black hair, light beard, tall"),
	} },
	{ name = "Arsenull", kit = { shirt = {239,1,7}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("David Raya-Ray", "GK", 87, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jurrien Timberrr", "DEF", 87, 55, 84, 76, "dark skin, short black hair"),
		P("Ezri Conker", "DEF", 84, 35, 83, 70, "dark skin, short black hair"),
		P("Big Gabi Magaloads", "DEF", 90, 50, 89, 66, "brown skin, short black hair, beard"),
		P("Ricky Cauliflori", "DEF", 84, 45, 82, 76, "light skin, long dark hair, beard"),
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
		P("Levi Colwool", "DEF", 84, 35, 83, 78, "light skin, short light brown hair"),
		P("Moises Kayceedo", "MID", 87, 60, 90, 82, "brown skin, short black hair"),
		P("Romeo Lavvy", "MID", 80, 55, 80, 80, "dark skin, short black hair"),
		P("Cole Palmtree", "MID", 88, 88, 40, 92, "light skin, short brown hair, skinny"),
		P("Pedro Netto", "FWD", 82, 82, 35, 76, "light skin, dark hair, beard"),
		P("Morgan Rogerthat", "FWD", 82, 82, 40, 76, "brown skin, short dark hair"),
		P("Danny Wellbake", "FWD", 77, 78, 37, 66, "dark skin, shaved head, beard"),
	} },
	{ name = "Spurz", kit = { shirt = {245,245,245}, trim = {19,34,87}, shorts = {19,34,87}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Tony Kinksky", "GK", 77, nil, nil, nil, "light skin, short brown hair"),
		P("Pedro Porrage", "DEF", 83, 68, 74, 80, "light skin, dark hair, beard"),
		P("Jan Paul van Heckle", "DEF", 82, 35, 82, 70, "light skin, short brown hair"),
		P("Marcos Seneezy", "DEF", 78, 35, 79, 72, "light skin, longer dark hair, beard"),
		P("Andy Robber-Son", "DEF", 82, 62, 74, 82, "light skin, short brown hair, stubble"),
		P("Sandro Toenaili", "MID", 84, 66, 80, 85, "light skin, long dark hair, beard"),
		P("James Madsun", "MID", 80, 80, 40, 85, "light skin, short dark hair, beard"),
		P("Rodrigo Bentancurd", "MID", 79, 55, 78, 78, "light skin, long dark hair in a bun"),
		P("Mo Kuddles", "FWD", 81, 82, 35, 74, "dark skin, short black hair"),
		P("Dom Solankey", "FWD", 79, 80, 40, 68, "dark skin, short black hair, beard"),
		P("Omar Marmoose", "FWD", 82, 84, 30, 72, "tan skin, dark hair, beard"),
	} },
	{ name = "Bayern Munchies", kit = { shirt = {220,5,45}, trim = {245,245,245}, shorts = {220,5,45}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Sven Uhlright", "GK", 76, nil, nil, nil, "light skin, short brown hair"),
		P("Josip Stanislick", "DEF", 82, 50, 79, 74, "light skin, short dark hair"),
		P("Nathaniel Brownie", "DEF", 78),
		P("Kim Min-Jam", "DEF", 84, 35, 85, 66, "short black hair"),
		P("Jonathan Tahdah", "DEF", 87, 35, 86, 70, "dark skin, short black hair, beard, tall"),
		P("Tom Biscuit", "MID", 78, 66, 62, 80, "light skin, short hair, young"),
		P("Aleks Pavlova", "MID", 84, 62, 74, 88, "light skin, short dark hair"),
		P("Lenny Karl-Karl", "MID", 80, 80, 40, 78, "light skin, brown hair, young"),
		P("Michael Olisay", "FWD", 88, 88, 35, 86, "dark skin, short black hair"),
		P("Noah Codjo-Eh", "FWD", 74),
		P("Luis Dizzy", "FWD", 86, 87, 35, 76, "brown skin, curly black hair"),
	} },
	{ name = "Paris Saint-Germaine", kit = { shirt = {0,45,95}, trim = {218,41,28}, shorts = {0,45,95}, pattern = "stripe" }, formation = "4-3-3", squad = {
		P("Matvey Safe-Onov", "GK", 82, nil, nil, nil, "light skin, short hair, tall"),
		P("Achraf Hakeemee", "DEF", 90, 78, 80, 82, "tan skin, short black hair"),
		P("Lucas Hernandeez", "DEF", 82, 35, 81, 70, "light skin, short dark hair, beard"),
		P("Marquinhoops", "DEF", 85, 35, 84, 78, "tan skin, short dark hair, beard"),
		P("Willian Poncho", "DEF", 87, 30, 86, 70, "dark skin, short black hair"),
		P("Vitamina", "MID", 89, 70, 70, 93, "light skin, short dark hair, beard, small"),
		P("Warren Zaire-Memory", "MID", 82, 66, 78, 80, "dark skin, short black hair, young"),
		P("Dro Fernandough", "MID", 77, nil, nil, nil, "light skin, young"),
		P("Ferran Torrent", "FWD", 80, 81, 35, 72, "light skin, short dark hair"),
		P("Quentin Njam-Toe", "FWD", 74),
		P("Mika Gods", "FWD", 78),
	} },
	{ name = "Juventusk", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "3-5-2", squad = {
		P("Guglielmo Vicarrot", "GK", 83, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Pierre Kaloo-Loo", "DEF", 84, 40, 82, 72, "dark skin, short black hair"),
		P("Gleison Breeze", "DEF", 88, 35, 88, 64, "brown skin, short black hair, beard"),
		P("Jhon Lucumber", "DEF", 79, 27, 78, 67, "dark skin, short black hair"),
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
		P("Luke McCow", "MID", 72, 72, 40, 70, "light skin"),
	} },
	{ name = "Rangerz", kit = { shirt = {27,69,143}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Ivor Panda", "GK", 72),
		P("Dujon Shilling", "DEF", 70),
		P("Ollie Mak-a-Cuppa", "DEF", 69),
		P("Manny Fernando", "DEF", 71),
		P("James Pen-n-Rice", "DEF", 70),
		P("Dan Kneel", "MID", 70),
		P("Nico Rasher", "MID", 76, 58, 77, 75, "light skin"),
		P("Kim Mint-Sauce", "MID", 70),
		P("Djeidi Gaspama", "MID", 72),
		P("Ryan Nadir", "FWD", 71),
		P("Kevin Kelpie", "FWD", 69),
	} },
	{ name = "Manchester Kitty", kit = { shirt = {108,171,221}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Gigi Donnarumbler", "GK", 88, nil, nil, nil, "light skin, short dark hair, beard, very tall"),
		P("Abdu Khusanoff", "DEF", 78, nil, nil, nil, "tan skin, short dark hair"),
		P("Josko Gvardiolly", "DEF", 89, 45, 87, 76, "light skin, short dark hair, beard"),
		P("Ruben Dice", "DEF", 89, 35, 88, 72, "light skin, short dark hair, beard"),
		P("Marc Gueh-Hey", "DEF", 87, 35, 85, 72, "dark skin, short black hair"),
		P("Ayyoub Bounce-Addi", "MID", 77),
		P("Enzo Furnace", "MID", 85, 70, 72, 87, "light skin, short dark hair"),
		P("Elliot Anderthon", "MID", 82, 70, 70, 84, "light skin, short brown hair"),
		P("Antoine Semenyeah", "FWD", 84, 85, 35, 72, "dark skin, short black hair"),
		P("Jeremy Dokuu", "FWD", 84, 85, 25, 74, "dark skin, short black hair"),
		P("Erling Haalandslide", "FWD", 92, 96, 30, 68, "light skin, long blond hair in a bun, very tall"),
	} },
	{ name = "Newcastle Unitea", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Lukas Hornet-Chek", "GK", 74),
		P("Amar Dedicated", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Lewis Hallway", "DEF", 79, 62, 75, 76, "light skin, short brown hair"),
		P("Malick Thiaw-Some", "DEF", 83, 35, 83, 68, "dark skin, short black hair, tall"),
		P("Dan Burnt", "DEF", 78, 35, 80, 62, "light skin, short brown hair, beard, very tall"),
		P("Lewis Smiley", "MID", 78, 62, 66, 80, "light skin, short brown hair, young"),
		P("Joe Willrock", "MID", 77, 70, 65, 74, "dark skin, short black hair, beard"),
		P("Sean Stew-Er", "MID", 74),
		P("Jacob Murphish", "FWD", 79, 79, 38, 74, "light skin, short brown hair, beard"),
		P("Harvey Barnyard", "FWD", 80, 81, 35, 72, "light skin, short brown hair"),
		P("Will Osulalala", "FWD", 76, 77, 35, 60, "dark skin, short black hair, tall"),
	} },
	{ name = "Aston Vanilla", kit = { shirt = {103,14,54}, trim = {149,191,229}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Zion Sushi-Ki", "GK", 80, nil, nil, nil, "brown skin, short black hair, tall"),
		P("Matty Cashback", "DEF", 79, 60, 76, 72, "light skin, short brown hair, beard"),
		P("Victor Lindeloaf", "DEF", 79, 30, 80, 74, "light skin, short brown hair"),
		P("Pau Towers", "DEF", 84, 35, 82, 80, "light skin, short dark hair"),
		P("Ian Mattress", "DEF", 79, 64, 72, 78, "light skin, short dark hair"),
		P("Boubacar Camera", "MID", 82, 55, 83, 80, "dark skin, short black hair"),
		P("Joao Gnomes", "MID", 80, 58, 80, 76, "brown skin, short black hair"),
		P("John McGrin", "MID", 81, 74, 68, 78, "light skin, short brown hair, beard"),
		P("Johan Manzambini", "MID", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Alyssun", "FWD", 73),
		P("Nico Jacksnack", "FWD", 80, 81, 35, 66, "dark skin, short black hair, tall"),
	} },
	{ name = "Athletic-ish Madrid", kit = { shirt = {203,53,36}, trim = {245,245,245}, shorts = {30,50,110}, pattern = "stripes" }, formation = "4-4-2", squad = {
		P("Jan Oblog", "GK", 88, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Marcos Lorry", "DEF", 84, 72, 75, 78, "light skin, short dark hair, beard"),
		P("Alex Grim-Aldo", "DEF", 85, 72, 74, 84, "light skin, short dark hair, beard"),
		P("Cuti Roamero", "DEF", 85, 37, 84, 65, "light skin, long dark hair, beard"),
		P("David Hanko-Panko", "DEF", 83, 40, 82, 72, "light skin, short dark hair"),
		P("Johnny Cardboard-O", "MID", 80, 55, 80, 78, "brown skin, short black hair"),
		P("Giuliano Simmer-Own", "MID", 79, 76, 60, 72, "light skin, short dark hair"),
		P("Cokey", "MID", 80, 60, 70, 86, "light skin, short brown hair, beard"),
		P("Pablo Burritos", "MID", 82, 68, 74, 84, "light skin, short dark hair, beard"),
		P("Jonathan Daveed", "FWD", 83, 85, 35, 72, "dark skin, short black hair"),
		P("Lee Kang-Grin", "FWD", 81, 80, 35, 84, "short black hair"),
	} },
	{ name = "Inter Milamb", kit = { shirt = {0,104,168}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "5-3-2", squad = {
		P("Pep Martini", "GK", 80, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Benji Pavement", "DEF", 85, 45, 84, 74, "light skin, long curly brown hair"),
		P("John Stonewall", "DEF", 84, 40, 83, 82, "light skin, short brown hair, tall"),
		P("Manny Akanjee", "DEF", 85, 35, 85, 76, "dark skin, short black hair"),
		P("Andy Dee-Oof", "MID", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Nico Barrel-A", "MID", 86, 74, 76, 86, "light skin, short dark hair, beard, small"),
		P("Aleks Stanko", "MID", 76),
		P("Petar Sooch", "MID", 78, nil, nil, nil, "light skin"),
		P("Fede Dimarkers", "MID", 84, 72, 72, 86, "light skin, short dark hair, beard"),
		P("Pio Espresso", "FWD", 77, 78, 30, 66, "light skin, short dark hair, young"),
		P("Lautaro Martinizzle", "FWD", 88, 90, 40, 74, "light skin, short dark hair, beard"),
	} },
	{ name = "AC Milan-Ese", kit = { shirt = {220,20,30}, trim = {25,25,25}, shorts = {245,245,245}, pattern = "stripes" }, formation = "3-4-3", squad = {
		P("Mike Main-Gun", "GK", 87, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Mario Gilla", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Koni De Summer", "DEF", 79, nil, nil, nil, "brown skin, short black hair"),
		P("Strah Pavlovski", "DEF", 82, 35, 82, 62, "light skin, short dark hair, tall"),
		P("Fik Tomorrow-I", "DEF", 81, 40, 82, 70, "dark skin, short black hair"),
		P("Yunus Moo-Sah", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Omari Hutch", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Luka Mod-Trick", "MID", 84, 72, 60, 90, "light skin, long fair hair, small"),
		P("Christian Puddlesic", "FWD", 84, 84, 35, 80, "light skin, short brown hair"),
		P("Diego More-Eira", "FWD", 76),
		P("Goncalo Ramen", "FWD", 80, 82, 35, 64, "light skin, short dark hair"),
	} },
	{ name = "Nappoli", kit = { shirt = {18,160,215}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Vanja Mill-In-A-Bit", "GK", 81, nil, nil, nil, "light skin, very tall"),
		P("Gio Di Lorry", "DEF", 84, 55, 80, 78, "light skin, short dark hair, beard"),
		P("Amir Ramen-I", "DEF", 84, 35, 84, 70, "light skin, short dark hair, beard"),
		P("Sam Bucket-Ma", "DEF", 82, 35, 81, 70, "light skin, short brown hair"),
		P("Mati Oliver-Twist", "DEF", 82, 55, 78, 72, "light skin, short dark hair, beard"),
		P("Kev De Brownie", "MID", 88, 82, 45, 94, "light skin, ginger hair"),
		P("Billy Gilmore-Please", "MID", 80, 55, 72, 86, "light skin, short brown hair, small"),
		P("Scott McTomato", "MID", 86, 84, 72, 80, "light skin, short brown hair, beard, tall"),
		P("Giovaney", "FWD", 76),
		P("Rasmus Hoyland", "FWD", 82, 84, 35, 62, "light skin, blond hair, tall"),
		P("Noa Long", "FWD", 80, 80, 30, 76, "light skin, short dark hair"),
	} },
	{ name = "Borussia Dortmunch", kit = { shirt = {253,225,0}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "band" }, formation = "3-5-2", squad = {
		P("Alex Mayo", "GK", 74, nil, nil, nil, "light skin"),
		P("Joane Gadget", "DEF", 71, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Waldo Anton", "DEF", 82, 35, 81, 68, "light skin, short dark hair"),
		P("Nico Snotterbeck", "DEF", 87, 45, 85, 76, "light skin, short brown hair, tall"),
		P("Max Byre", "MID", 78, nil, nil, nil, "light skin"),
		P("Julian Ryebread", "MID", 79, 58, 74, 76, "light skin, fair hair"),
		P("Jobe Bellringham", "MID", 80, 72, 66, 80, "brown skin, short black hair, young"),
		P("Joey Veerwolf", "MID", 80, 62, 60, 86, "light skin, short brown hair"),
		P("Felix Mecha", "MID", 80, 70, 68, 80, "dark skin, short black hair"),
		P("Serhou Grassy", "FWD", 86, 88, 35, 66, "dark skin, short black hair, beard"),
		P("Fabio Salsa", "FWD", 76),
	} },
	{ name = "Benficka", kit = { shirt = {230,30,40}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Tolly Tru-Bin", "GK", 83, nil, nil, nil, "light skin, very tall"),
		P("Alex Bah-Humbug", "DEF", 77, nil, nil, nil, "brown skin, short black hair"),
		P("Sammy Dahl-Ing", "DEF", 77, nil, nil, nil, "light skin"),
		P("Alessandro Circus", "DEF", 76, nil, nil, nil, "light skin"),
		P("Clem Lengthy", "DEF", 79, 35, 80, 74, "light skin, short dark hair"),
		P("Joao Pal-Inha", "MID", 84, 50, 88, 76, "light skin, short dark hair, beard, tall"),
		P("Fred Oars-Ness", "MID", 81, 64, 72, 82, "light skin, short fair hair"),
		P("Claudio Echo-Very", "MID", 79, 76, 35, 82, "light skin, short dark hair, young"),
		P("Andreas Shell-Der-Up", "FWD", 78, nil, nil, nil, "light skin, fair hair"),
		P("Gianluca Presto", "FWD", 76, nil, nil, nil, "light skin, small"),
		P("Vangelis Pav-Lid", "FWD", 84, 85, 35, 70, "light skin, short dark hair, beard"),
	} },
	-- Wee local clubs: the underdogs. Their players are completely made up.
	{ name = "Linfeeld", kit = { shirt = {0,55,140}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Andy Safehands", "GK", 66),
		P("Big Rab Block", "DEF", 65),
		P("Kenny Clatter", "DEF", 63),
		P("Barry Boots", "DEF", 64),
		P("Sammy Slide", "DEF", 62),
		P("Wee Tommy Tidy", "MID", 66),
		P("Davy Dinker", "MID", 64),
		P("Ricky Runaround", "MID", 63),
		P("Paddy Pinger", "MID", 65),
		P("Johnny Poacher", "FWD", 68),
		P("Big Lenny Lump", "FWD", 66),
	} },
	{ name = "Glentoe-Ran", kit = { shirt = {0,120,60}, trim = {200,16,46}, shorts = {25,25,25}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Stevie Stopper", "GK", 64),
		P("Gary Gatepost", "DEF", 63),
		P("Mickey Muddy", "DEF", 61),
		P("Ronnie Rough", "DEF", 62),
		P("Alan Overlap", "DEF", 60),
		P("Chris Chipper", "MID", 64),
		P("Sean Scrapper", "MID", 62),
		P("Kyle Keepball", "MID", 63),
		P("Danny Darter", "FWD", 65),
		P("Big Joe Bundle", "FWD", 63),
		P("Robbie Rabona", "FWD", 64),
	} },
	{ name = "Crustaders", kit = { shirt = {200,16,46}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-4-2", squad = {
		P("Colin Catchit", "GK", 63),
		P("Billy Brick", "DEF", 64),
		P("Jamie Jumper", "DEF", 61),
		P("Philip Firm", "DEF", 62),
		P("Conor Cross", "DEF", 60),
		P("Mark Motor", "MID", 64),
		P("Gavin Grafter", "MID", 62),
		P("Liam Lofter", "MID", 61),
		P("Aaron Anywhere", "MID", 63),
		P("Jordan Jinks", "FWD", 66),
		P("Shay Shooter", "FWD", 63),
	} },
	{ name = "Cliftonvillains", kit = { shirt = {200,16,46}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Ciaran Clutch", "GK", 62),
		P("Declan Dig", "DEF", 61),
		P("Eamon Elbow", "DEF", 60),
		P("Niall Nudge", "DEF", 59),
		P("Ryan Rush", "DEF", 60),
		P("Brian Breeze", "MID", 63),
		P("Kevin Clever", "MID", 62),
		P("Joe Juggler", "MID", 61),
		P("Fionn Flick", "FWD", 64),
		P("Big Pat Powerhouse", "FWD", 62),
		P("Odhran Overhead", "FWD", 65),
	} },
}


------------------------------------------------------------
-- MORE PLAYERS for the clubs above: the rest of each first-team
-- squad (December 2026), so every club has a proper bench.
-- The club name must match the name above exactly.
-- The match picks each club's best XI for its formation.
------------------------------------------------------------
local MORE_PLAYERS = {
	["Not So Real Madrid"] = {
		P("Andriy Loonin", "GK", 80, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Eder Militwo", "DEF", 85, nil, nil, nil, "brown skin, short black hair"),
		P("Trent Alexander-Arnoldo", "DEF", 88, 72, 74, 91, "brown skin, short black hair"),
		P("Ibrahima Konotay", "DEF", 87, nil, nil, nil, "dark skin, short black hair, very tall"),
		P("Marc Cucurellaargh", "DEF", 84, nil, nil, nil, "light skin, long curly dark hair"),
		P("Denzel Dumbfries", "DEF", 83, 66, 76, 70, "dark skin, short black hair, tall"),
		P("Raul Ascension", "DEF", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Aurelien Choo-Choo-Ameni", "MID", 85, 60, 86, 82, "dark skin, shaved head, tall"),
		P("Brahim Diaz-zle", "MID", 80, 76, 40, 80, "tan skin, short dark hair, small"),
		P("Rodrygoes", "FWD", 85, 86, 35, 78, "brown skin, short black hair"),
		P("Endrick Endless", "FWD", 80, 82, 30, 62, "brown skin, short black hair, young"),
	},
	["Barcelonely"] = {
		P("Wojciech Chesney", "GK", 80, nil, nil, nil, "light skin, short dark hair"),
		P("Alejandro Bald-Eh", "DEF", 84, 66, 76, 76, "dark skin, short black hair"),
		P("Andreas Christmasen", "DEF", 79, nil, nil, nil, "light skin, short fair hair"),
		P("Gerard Martian", "DEF", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Xavi Espartacus", "DEF", 70, nil, nil, nil, "light skin, young"),
		P("Pedri-Gree", "MID", 89, 76, 60, 93, "light skin, dark wavy hair"),
		P("Frenkie de Jongle", "MID", 85, 66, 70, 90, "light skin, long brown hair in a bun"),
		P("Marc Bernoodle", "MID", 78, nil, nil, nil, "light skin, short dark hair, young"),
		P("Dani Olmolly", "FWD", 84, 82, 40, 84, "light skin, short dark hair"),
		P("Lamine Yummyal", "FWD", 91, 92, 30, 88, "brown skin, short black curly hair, young"),
		P("Raphinhaha", "FWD", 88, 89, 40, 80, "tan skin, dark hair, beard"),
		P("Roony Barghjelly", "FWD", 77, nil, nil, nil, "light skin, dark hair, young"),
	},
	["Manchester Untied"] = {
		P("Noussair Mazraweee", "DEF", 78, nil, nil, nil, "tan skin, short dark hair, beard"),
		P("Matthijs de Lightbulb", "DEF", 82, 35, 82, 66, "light skin, short brown hair, big lad"),
		P("Lisandro Marteenez", "DEF", 83, 35, 83, 72, "light skin, long dark hair, small"),
		P("Patrick Dork-Goo", "DEF", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Ayden Heavenly", "DEF", 74, nil, nil, nil, "dark skin, short black hair, young"),
		P("Carlos Bale-Baa", "MID", 81, 58, 80, 76, "dark skin, short black hair"),
		P("Manuel Ugartea", "MID", 78, 50, 80, 72, "light skin, dark hair, beard"),
		P("Kobbie Mainooo", "MID", 80, 66, 68, 82, "dark skin, short black hair, young"),
		P("Marcus Rashfjord", "FWD", 82, 83, 30, 74, "dark skin, short black hair, beard"),
		P("Amad Dial-O", "FWD", 81, 80, 40, 78, "dark skin, short black hair, small"),
		P("Benjamin Sesh-Ko", "FWD", 82, 84, 35, 64, "light skin, short brown hair, very tall"),
		P("Joshua Zirkzeebra", "FWD", 76, nil, nil, nil, "light skin, dark hair in a bun, tall"),
	},
	["Liverpuddle"] = {
		P("Giorgi Mamar-Dash-Villy", "GK", 84, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("Virgil van Dyke", "DEF", 89, 45, 88, 76, "dark skin, short black hair, beard, very tall"),
		P("Jeremie Frimpong-Pong", "DEF", 84, 76, 68, 76, "dark skin, short black hair, small"),
		P("Conor Bradbury", "DEF", 77, nil, nil, nil, "light skin, short brown hair"),
		P("Kostas Tsimikiss", "DEF", 76, nil, nil, nil, "light skin, dark hair, beard"),
		P("Giovanni Leonio", "DEF", 76, nil, nil, nil, "light skin, short dark hair, young"),
		P("Alexis Mac Alistair", "MID", 86, 74, 72, 88, "light skin, long curly brown hair, beard"),
		P("Ryan Gravyboat", "MID", 85, 66, 76, 88, "dark skin, short black hair, very tall"),
		P("Hugo Ekitickle", "FWD", 84, 85, 35, 72, "dark skin, short black hair, tall"),
		P("Bradley Barcoala", "FWD", 84, 84, 35, 76, "dark skin, short black hair"),
		P("Rio Ngumoola", "FWD", 75, nil, nil, nil, "dark skin, short black hair, young"),
	},
	["Arsenull"] = {
		P("Kepa Arrizabalagoo", "GK", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("William Salibaba", "DEF", 91, 40, 90, 76, "dark skin, short black hair, tall"),
		P("Ben Whitewash", "DEF", 82, 58, 78, 74, "light skin, short brown hair, beard"),
		P("Piero Hinca-Pie", "DEF", 84, 50, 82, 74, "brown skin, short black hair"),
		P("Cristhian Mosquito", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Declan Rice Pudding", "MID", 88, 70, 86, 86, "light skin, short brown hair, tall"),
		P("Martin Zubimenu", "MID", 85, 62, 82, 86, "light skin, short dark hair"),
		P("Eberechi Easy", "MID", 84, 82, 40, 84, "dark skin, short black hair"),
		P("Myles Lewis-Skelly-Telly", "MID", 78, nil, nil, nil, "dark skin, short black hair, young"),
		P("Bukayo Snacka", "FWD", 89, 88, 45, 86, "dark skin, short black hair"),
		P("Viktor Gyokerrrs", "FWD", 85, 87, 35, 66, "light skin, short fair hair, beard, big lad"),
		P("Christos Tzoliss", "FWD", 78, nil, nil, nil, "light skin, short dark hair"),
	},
	["Chelsea Buns"] = {
		P("Robert Sanchezzz", "GK", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Reece Jams", "DEF", 87, 70, 80, 82, "dark skin, short black hair, beard"),
		P("Wesley Fofanana", "DEF", 82, nil, nil, nil, "dark skin, short black hair"),
		P("Malo Gusty", "DEF", 82, 62, 76, 74, "dark skin, short black hair"),
		P("Benoit Badiashield", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Jorrel Hatto", "DEF", 78, nil, nil, nil, "dark skin, short black hair, young"),
		P("Jordan Hendersnooze", "MID", 77, 55, 72, 80, "light skin, short brown hair, beard"),
		P("Estevao Estevowow", "FWD", 84, 85, 30, 78, "brown skin, short black hair, young"),
		P("Joao Pedrooo", "FWD", 84, 84, 40, 78, "brown skin, short black hair"),
		P("Liam Delapse", "FWD", 80, 82, 40, 60, "dark skin, short black hair, big lad"),
		P("Jamie Kittens", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Marc Gweeoo", "FWD", 74, nil, nil, nil, "light skin, short dark hair"),
	},
	["Spurz"] = {
		P("Martin Dubrav-Car", "GK", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Micky van de Vroom", "DEF", 84, 37, 82, 67, "light skin, short brown hair"),
		P("Kevin Danzo", "DEF", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Destiny Udogee", "DEF", 82, 66, 74, 74, "dark skin, short black hair"),
		P("Ben Davies-Gravy", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Xavi Simmons", "MID", 86, 84, 45, 86, "brown skin, short curly black hair"),
		P("Conor Gallaghurr", "MID", 80, 66, 74, 78, "light skin, short brown hair"),
		P("Lucas Bergvalley", "MID", 80, 66, 66, 82, "light skin, blond hair, young"),
		P("Archie Grayvy", "MID", 78, nil, nil, nil, "light skin, short brown hair, young"),
		P("Mohammed Kudos", "MID", 84, 84, 45, 78, "dark skin, short black hair"),
		P("Dejan Kulusevskeee", "MID", 82, 78, 50, 80, "light skin, short dark hair"),
		P("Pape Sarrnie", "MID", 80, nil, nil, nil, "dark skin, short black hair"),
		P("Richarlisong", "FWD", 78, nil, nil, nil, "brown skin, bleached hair"),
		P("Mathys Tellytubby", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Wilson Oddbod", "FWD", 76, nil, nil, nil, "dark skin, short black hair"),
	},
	["Bayern Munchies"] = {
		P("Manuel Noyer", "GK", 84, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Dayot Upamecanoe", "DEF", 87, 40, 86, 70, "dark skin, short black hair, big lad"),
		P("Alphonso Daffies", "DEF", 85, 72, 76, 76, "dark skin, short black hair"),
		P("Hiroki Itowel", "DEF", 78, nil, nil, nil, "short black hair"),
		P("Sacha Boo-Ey", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Joshua Kimmichiwawa", "MID", 88, 70, 80, 93, "light skin, short brown hair"),
		P("Jamal Musi-Ala", "MID", 89, 88, 40, 88, "brown skin, short black curly hair"),
		P("Konrad Lime-Er", "MID", 80, nil, nil, nil, "light skin, short dark hair"),
		P("Harry Kaneine", "FWD", 91, 94, 40, 84, "light skin, short brown hair, tall"),
		P("Serge Gnabbery", "FWD", 80, 80, 35, 74, "dark skin, short black hair, beard"),
	},
	["Paris Saint-Germaine"] = {
		P("Lucas Chevalierrr", "GK", 82, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Nuno Mendeeze", "DEF", 91, 78, 82, 82, "brown skin, short black hair"),
		P("Illia Zabaarny", "DEF", 84, nil, nil, nil, "light skin, short fair hair"),
		P("Lucas Beraldoh", "DEF", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Lucas Dig-Neigh", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Joao Neevees", "MID", 87, 72, 78, 90, "light skin, dark wavy hair, small"),
		P("Fabian Ruiz-otto", "MID", 83, 70, 68, 88, "light skin, dark hair, beard"),
		P("Senny Mayoolu", "MID", 79, nil, nil, nil, "dark skin, short black hair, young"),
		P("Maghnes Aklioosh", "MID", 80, nil, nil, nil, "light skin, short dark hair"),
		P("Ousmane Dembelly", "FWD", 90, 91, 35, 84, "dark skin, short black hair"),
		P("Khvicha Kvaratskelly", "FWD", 88, 88, 35, 82, "light skin, long dark curly hair"),
		P("Desire Doo-Wey", "FWD", 85, 86, 35, 78, "dark skin, short black hair, young"),
		P("Ibrahim Mbye-Bye", "FWD", 74, nil, nil, nil, "dark skin, short black hair, young"),
	},
	["Juventusk"] = {
		P("Mattia Pear-In", "GK", 74, nil, nil, nil, "light skin, short dark hair"),
		P("Federico Gatty", "DEF", 82, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Lloyd Kelly-Belly", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Juan Cabaal", "DEF", 75, nil, nil, nil, "brown skin, short dark hair"),
		P("Manuel Locatello", "MID", 81, 58, 74, 84, "light skin, short dark hair, beard"),
		P("Khephren Thuram-Bam", "MID", 81, 66, 74, 78, "dark skin, short black hair, tall"),
		P("Douglas Luiza", "MID", 79, nil, nil, nil, "brown skin, short dark hair"),
		P("Kenan Yildizzy", "FWD", 86, 87, 35, 82, "light skin, dark hair, young"),
		P("Edon Zhegrovy", "FWD", 82, 82, 30, 78, "light skin, short dark hair, beard"),
		P("Randal Kolo Mooani", "FWD", 81, 82, 40, 70, "dark skin, short black hair, tall"),
		P("Nicolas Gonzo", "FWD", 79, nil, nil, nil, "light skin, long dark hair"),
	},
	["Ajacks"] = {
		P("Marc-Andre ter Stegosaurus", "GK", 82, nil, nil, nil, "light skin, fair hair, beard"),
		P("Ko Itakurly", "DEF", 76, nil, nil, nil, "short black hair"),
		P("Josip Sootalo", "DEF", 77, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Daley Blindfold", "DEF", 74, nil, nil, nil, "light skin, short fair hair"),
		P("Owen Wijndaal", "DEF", 73),
		P("Yves Bissoomba", "MID", 77, 50, 78, 72, "dark skin, short black hair"),
		P("Youri Regeer-Cheer", "MID", 73),
		P("Kasper Dolberger", "FWD", 74, nil, nil, nil, "light skin, fair hair"),
		P("Steven Berghuice", "FWD", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Marcos Leonardough", "FWD", 74, nil, nil, nil, "light skin, short dark hair"),
		P("Viktor Tsygankoff", "FWD", 75),
	},
	["Celtick"] = {
		P("Sam Johnstonne", "GK", 71, nil, nil, nil, "light skin, short brown hair"),
		P("Alistair Johnstone-Wall", "DEF", 75),
		P("Anthony Ralstone", "DEF", 68),
		P("Reo Hatatea", "MID", 74, nil, nil, nil, "short black hair"),
		P("Arne Engels-Bangles", "MID", 74, nil, nil, nil, "light skin, fair hair"),
		P("Paulo Bernardough", "MID", 72),
		P("Alex Oxlade-Chamberpot", "MID", 71, nil, nil, nil, "dark skin, short black hair, beard"),
		P("James Forrest-Gump", "MID", 69, nil, nil, nil, "light skin, short brown hair, small"),
		P("Jota-Rota", "FWD", 75, nil, nil, nil, "light skin, dark hair"),
		P("Yang Hyun-Jumpy", "FWD", 70, nil, nil, nil, "short black hair"),
		P("Kasper Hogg", "FWD", 70),
	},
	["Rangerz"] = {
		P("Liam Kelly-Jelly", "GK", 68),
		P("John Sooty", "DEF", 71, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Ross McCrory-Story", "DEF", 69),
		P("Connor Barronet", "MID", 69),
		P("Nedim Bajrammy", "MID", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Thelo Aasgarden", "MID", 70),
		P("Lawrence Shankletons", "FWD", 74, nil, nil, nil, "light skin, short brown hair"),
		P("Youssef Chermity", "FWD", 71, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Kim Min-Sue", "FWD", 68, nil, nil, nil, "short black hair"),
		P("Bojan Miovskeeee", "FWD", 70, nil, nil, nil, "light skin, short dark hair, beard"),
	},
	["Manchester Kitty"] = {
		P("Geronimo Rully", "GK", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Rayan Ait-Nooree", "DEF", 84, 66, 76, 78, "tan skin, short dark hair"),
		P("Nico O'Really", "DEF", 83, 60, 78, 78, "light skin, short brown hair, tall"),
		P("Rico Louis", "DEF", 82, 60, 74, 82, "light skin, short dark hair, small"),
		P("Vitor Raise", "DEF", 77, nil, nil, nil, "brown skin, short black hair, young"),
		P("Mateo Kovacic-Kovacic", "MID", 82, 64, 70, 88, "light skin, short dark hair, beard"),
		P("Rayan Cherkee", "MID", 85, 84, 35, 88, "brown skin, short black curly hair"),
		P("Nico Gonzaleez", "MID", 80, 55, 80, 80, "light skin, short dark hair, tall"),
		P("Phil Fodder", "MID", 86, 86, 45, 88, "light skin, short blond hair, small"),
		P("Matheus Nunez-Bunez", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
	},
	["Newcastle Unitea"] = {
		P("Nick Popecorn", "GK", 82, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Tino Livramentoast", "DEF", 83, 66, 76, 76, "dark skin, short black hair"),
		P("Sven Botmanmouse", "DEF", 82, 35, 82, 70, "light skin, blond hair, very tall"),
		P("Fabian Schaar-Car", "DEF", 77, nil, nil, nil, "light skin, long dark hair"),
		P("Joelinton-Ton", "MID", 81, 70, 76, 74, "brown skin, short black hair, beard, big lad"),
		P("Jacob Ramseysey", "MID", 78, nil, nil, nil, "light skin, short brown hair"),
		P("Anthony Elongo", "FWD", 80, 80, 35, 74, "dark skin, short black hair"),
		P("Yoane Whizza", "FWD", 81, 83, 30, 68, "dark skin, short black hair, beard"),
	},
	["Aston Vanilla"] = {
		P("Marco Bizzy", "GK", 72),
		P("Taylor Harwood-Belly", "DEF", 78, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Tyrone Mangoes", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Aaron Wan-Bissaker", "DEF", 79, 50, 82, 68, "dark skin, short black hair"),
		P("Amadou Onana-Banana", "MID", 81, 58, 82, 74, "dark skin, short black hair, very tall"),
		P("Leon Goretzkup", "MID", 80, 70, 70, 80, "light skin, short dark hair, beard"),
		P("Emi Buendidyeah", "MID", 78, nil, nil, nil, "light skin, short dark hair, small"),
		P("Ross Barkleaf", "MID", 75, nil, nil, nil, "light skin, short brown hair"),
		P("Lamare Bogardener", "MID", 74),
		P("Ollie Watkinsons", "FWD", 84, 86, 35, 70, "dark skin, short black hair"),
		P("Alejandro Garnachos", "FWD", 81, 82, 35, 74, "light skin, long dark hair, beard"),
		P("Tammy Abrahamburger", "FWD", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Leon Bailey-Wailey", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
	},
	["Athletic-ish Madrid"] = {
		P("Juan Moosso", "GK", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Jose Maria Gimenezzz", "DEF", 82, 35, 82, 66, "light skin, short dark hair"),
		P("Robin Le Normandy", "DEF", 79, nil, nil, nil, "light skin, short brown hair"),
		P("Marc Pubilly", "DEF", 77),
		P("Matteo Ruggeri-Rugrat", "DEF", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Koke-Cola", "MID", 79, 60, 72, 84, "light skin, short dark hair, beard"),
		P("Alex Bayena", "MID", 82, 80, 45, 84, "light skin, short dark hair"),
		P("Morten Hjulmanly", "MID", 81, 55, 82, 80, "light skin, short fair hair"),
		P("Thomas Lemarz", "MID", 74),
		P("Julian Alvarezzz", "FWD", 87, 88, 45, 80, "light skin, short dark hair"),
		P("Alexander Sorloth-Sloth", "FWD", 81, 83, 35, 60, "light skin, long blond hair in a bun, very tall"),
		P("Ademola Lookyman", "FWD", 83, 84, 35, 76, "dark skin, short black hair"),
	},
	["Inter Milamb"] = {
		P("Ivan Provedellie", "GK", 80, nil, nil, nil, "light skin, short dark hair"),
		P("Alessandro Bastoneee", "DEF", 89, 55, 86, 84, "light skin, short dark hair, tall"),
		P("Yann Bisseckles", "DEF", 82, nil, nil, nil, "dark skin, short black hair, very tall"),
		P("Carlos Augusto-Gusto", "DEF", 78, nil, nil, nil, "brown skin, short black hair"),
		P("Djed Spencer", "DEF", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Hakan Calhanoglue", "MID", 84, 74, 66, 90, "light skin, short dark hair, beard"),
		P("Henrikh Mkhitarianne", "MID", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Piotr Zielinski-Ski", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Curtis Jonesy", "MID", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Marcus Thurambo", "FWD", 84, 85, 40, 76, "dark skin, short black hair, very tall"),
		P("Ange-Yoan Bonnie", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
	},
	["AC Milan-Ese"] = {
		P("Pervis Estupinyan", "DEF", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Matteo Gabba-Gabba", "DEF", 76),
		P("Davide Bartesaggy", "DEF", 76, nil, nil, nil, "light skin, young"),
		P("Ruben Loftus-Cheeky", "MID", 79, nil, nil, nil, "dark skin, short black hair, big lad"),
		P("Adrien Rabbit-O", "MID", 83, 70, 76, 82, "light skin, long dark hair"),
		P("Samuele Rickety", "MID", 78, nil, nil, nil, "light skin, short dark hair, young"),
		P("Ardon Jashari-Safari", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Rafael Leeyao", "FWD", 86, 87, 30, 78, "dark skin, short black hair"),
		P("Christopher Nkunkee", "FWD", 80, 81, 35, 76, "dark skin, short black hair"),
		P("Santiago Gimme-Nez", "FWD", 80, 82, 35, 68, "light skin, long dark hair"),
		P("Alexis Shakers", "FWD", 78, nil, nil, nil, "light skin, short brown hair"),
		P("Samuel Chukwueasy", "FWD", 75, nil, nil, nil, "dark skin, short black hair"),
	},
	["Nappoli"] = {
		P("Alex Merry", "GK", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Alessandro Good-Morning", "DEF", 83, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Leonardo Spinachola", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Rafa Marina", "DEF", 76),
		P("Stanislav Lobsterka", "MID", 83, 55, 74, 90, "light skin, short dark hair, beard, small"),
		P("Frank Anguissauce", "MID", 81, 64, 80, 76, "dark skin, short black hair, tall"),
		P("Jens Cajoost", "MID", 75),
		P("David Neresy", "FWD", 80, 80, 30, 78, "brown skin, short black hair"),
		P("Matteo Politanoodle", "FWD", 78, nil, nil, nil, "light skin, short dark hair, small"),
		P("Lorenzo Lucky", "FWD", 76, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("Cyril Ngonga", "FWD", 74, nil, nil, nil, "dark skin, short black hair"),
	},
	["Borussia Dortmunch"] = {
		P("Gregor Kobble", "GK", 85, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Ramy Bensebainee", "DEF", 77, nil, nil, nil, "tan skin, short dark hair, beard"),
		P("Daniel Svenssen", "DEF", 76, nil, nil, nil, "light skin, short fair hair"),
		P("Marcel Sabitzerz", "MID", 79, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Emre Cannon", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Carney Chukwuemekaboom", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Ethan Nwanerri", "MID", 81, 80, 40, 80, "dark skin, short black hair, young"),
		P("Maximilian Beer-Ear", "FWD", 80, 81, 35, 66, "light skin, short brown hair"),
		P("Samuele Inacio-Ratio", "FWD", 74, nil, nil, nil, "light skin, young"),
	},
	["Benficka"] = {
		P("Samuel Soars", "GK", 72),
		P("Tomas Araujoke", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Joshua Wynder-Windy", "DEF", 69, nil, nil, nil, "dark skin, short black hair, young"),
		P("Richard Rios-Rios", "MID", 81, 66, 76, 80, "brown skin, short black hair, beard"),
		P("Enzo Barrenechea-Chair", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Leandro Barrelo", "MID", 77),
		P("Heorhiy Sudakoff", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Dodi Lukebakery", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Bruma-Puma", "FWD", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Franjo Ivanovitch", "FWD", 77),
		P("Jakub Kaminski-Ski", "FWD", 76, nil, nil, nil, "light skin, short fair hair"),
	},
	["Linfeeld"] = {
		P("Gordy Gloveless", "GK", 60),
		P("Stuart Sturdy", "DEF", 61),
		P("Ally Anchor", "MID", 62),
		P("Gareth Gallop", "FWD", 63),
	},
	["Glentoe-Ran"] = {
		P("Barney Bucket", "GK", 59),
		P("Tony Tackle", "DEF", 60),
		P("Neil Nippy", "MID", 61),
		P("Craig Crossbar", "FWD", 62),
	},
	["Crustaders"] = {
		P("Pete Palms", "GK", 58),
		P("Owen Offside", "DEF", 59),
		P("Ricky Rondo", "MID", 60),
		P("Dale Daisycutter", "FWD", 62),
	},
	["Cliftonvillains"] = {
		P("Rory Reflex", "GK", 58),
		P("Gerry Grit", "DEF", 59),
		P("Mattie Midfield", "MID", 60),
		P("Kieran Kickit", "FWD", 61),
	},
}

------------------------------------------------------------
-- MORE STARS (Dec 2026): summer 2026 signings for clubs above
-- who weren't in yet. Same rules as MORE_PLAYERS. (A second table
-- so the club names above don't clash with MORE_PLAYERS' ones.)
------------------------------------------------------------
local MORE_STARS = {
	["Spurz"] = {
		P("Mateus Fern-Handies", "MID", 81, 76, 62, 80, "light skin, short dark hair, young"),
		P("Savinho-Savoury", "FWD", 82, 82, 30, 78, "brown skin, short black hair, young, small"),
		P("Tosin Toastin", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Mykhailo Mud-Rick", "FWD", 76, nil, nil, nil, "light skin, short dark hair"),
	},
	["Chelsea Buns"] = {
		P("Maxence La-Croissant", "DEF", 83, 35, 82, 70, "dark skin, short black hair, tall"),
	},
	["Not So Real Madrid"] = {
		P("Yan Diomandy-Candy", "FWD", 82, 83, 35, 76, "dark skin, short black hair, young"),
		P("Carlos Espi-Ice", "FWD", 74, nil, nil, nil, "light skin, short dark hair, young, tall"),
	},
	["Manchester Kitty"] = {
		P("Allan Eel-Ias", "MID", 76, nil, nil, nil, "brown skin, short black hair, young"),
		P("Jeremy Mango-a", "FWD", 70, nil, nil, nil, "dark skin, short black hair, young, small"),
	},
	["Newcastle Unitea"] = {
		P("Matias Fernandez-Pardon", "FWD", 77, nil, nil, nil, "light skin, short dark hair, young"),
	},
	["Bayern Munchies"] = {
		P("Ismael Sigh-Bari", "MID", 80, 78, 55, 78, "tan skin, short dark hair, beard"),
	},
	["Sporting Lisbonk"] = {
		P("Nestory Irun-Kunda", "FWD", 74, nil, nil, nil, "dark skin, short black hair, young, small"),
	},
}

------------------------------------------------------------
-- NEW CLUBS: more parody clubs from around Europe, plus more
-- wee local underdogs (completely made-up players).
------------------------------------------------------------
local NEW_CLUBS = {
	{ name = "FC Portly", kit = { shirt = {0,80,170}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Diogo Coasta", "GK", 83, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jakub Kiwi-Or", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Jan Bednarmarket", "DEF", 78, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Martim Fern-Gully", "DEF", 78, nil, nil, nil, "light skin, short dark hair, young"),
		P("Chris Smallsling", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Zaidu Sanoozy", "DEF", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Francisco Mourer", "DEF", 75),
		P("Alan Varella", "MID", 80, 58, 78, 80, "light skin, short dark hair"),
		P("Victor Froholdtt", "MID", 78, nil, nil, nil, "light skin, fair hair, young"),
		P("Gabri Veigan", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Stephen Eustaquiet", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Rodrigo Mora-More", "MID", 80, 78, 35, 82, "light skin, short dark hair, young, small"),
		P("Pepe-Pepper", "FWD", 79, nil, nil, nil, "brown skin, short black hair"),
		P("Samu Aghehowow", "FWD", 82, 84, 40, 64, "dark skin, short black hair, big lad"),
		P("William Gombs", "FWD", 77, nil, nil, nil, "brown skin, short black hair"),
		P("Deniz Gully", "FWD", 76, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Borja Sainzbury", "FWD", 77, nil, nil, nil, "light skin, dark hair, beard"),
	} },
	{ name = "Sporting Lisbonk", kit = { shirt = {0,128,87}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "hoops" }, formation = "3-4-3", squad = {
		P("Rui Silver", "GK", 81, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Goncalo Inacrio", "DEF", 84, 40, 83, 76, "light skin, short dark hair"),
		P("Zeno De-Bass", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Eduardo Quaresmile", "DEF", 77),
		P("Ivan Fresh-Neda", "DEF", 76, nil, nil, nil, "light skin, short dark hair"),
		P("Nuno Santos-Claus", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Maximiliano Araujolly", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Pedro Goncalves-Gonks", "MID", 81, 78, 45, 82, "light skin, short dark hair, beard, small"),
		P("Geny Catamoo", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Giorgi Kochorashvili-Willy", "MID", 77),
		P("Daniel Braganza", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Joao Simoes-Shoes", "MID", 73, nil, nil, nil, "light skin, young"),
		P("Luis Suarez-Sauce", "FWD", 83, 85, 35, 68, "brown skin, short black hair, beard"),
		P("Fotis Ioannidiss", "FWD", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Luis Guilherme-Wilhelm", "FWD", 75, nil, nil, nil, "brown skin, young"),
	} },
	{ name = "Bayer Leverkookin", kit = { shirt = {225,0,25}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "sash" }, formation = "3-4-3", squad = {
		P("Mark Flekkin", "GK", 78, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Edmond Tapsobaa", "DEF", 83, 35, 83, 70, "dark skin, short black hair"),
		P("Jarell Quanshah", "DEF", 79, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Loic Bad-Eh", "DEF", 79, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Lucas Vazquezzz", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Arthur-Martha", "DEF", 76, nil, nil, nil, "brown skin, short black hair"),
		P("Robert Andrichy", "MID", 80, 58, 80, 76, "light skin, shaved head, beard"),
		P("Aleix Garcia-Gravy", "MID", 81, 60, 70, 86, "light skin, short dark hair, beard"),
		P("Malik Tillmann-Tillman", "MID", 82, 80, 50, 80, "light skin, short dark hair"),
		P("Ibrahim Mazza", "MID", 79, nil, nil, nil, "dark skin, short black hair, young"),
		P("Jonas Hoffmann-Hoff", "MID", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Patrik Schickken", "FWD", 81, 83, 35, 68, "light skin, short brown hair, tall"),
		P("Martin Terrierr", "FWD", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Christian Kofany", "FWD", 78, nil, nil, nil, "dark skin, short black hair, young"),
		P("Nathan Telly", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Eliesse Ben Seghiraffe", "FWD", 76, nil, nil, nil, "light skin, short dark hair"),
	} },
	{ name = "RB Leapzig", kit = { shirt = {245,245,245}, trim = {200,16,46}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Maarten Vandevoord", "GK", 79, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Castello Lookeba", "DEF", 83, 40, 82, 74, "dark skin, short black hair"),
		P("Willi Orbanana", "DEF", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("David Rauml", "DEF", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ridle Baku-Baku", "DEF", 77, nil, nil, nil, "brown skin, short black hair"),
		P("El Chadaille Bitshi-Baba", "DEF", 75, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Nicolas Seiweld", "MID", 78),
		P("Christoph Baumgardener", "MID", 79, nil, nil, nil, "light skin, short brown hair"),
		P("Assan Ouedraogo-Go", "MID", 80, 74, 60, 78, "dark skin, short black hair, young, tall"),
		P("Arthur Vermeer-Ear", "MID", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Antonio Nooosa", "MID", 80, 80, 35, 74, "dark skin, short black hair, young"),
		P("Johan Bakayokay", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Conrad Harder-Better", "FWD", 78, nil, nil, nil, "light skin, fair hair, young"),
		P("Tidiam Gomiss", "FWD", 74),
	} },
	{ name = "Olympique Marshmallow", kit = { shirt = {245,245,245}, trim = {0,160,220}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Jeffrey de Langer", "GK", 74, nil, nil, nil, "light skin, short fair hair"),
		P("Leonardo Balerdy", "DEF", 82, 35, 82, 70, "light skin, short dark hair, beard"),
		P("Nayef Aguardd", "DEF", 79, nil, nil, nil, "tan skin, short dark hair, beard"),
		P("CJ Egan-Riley-Smiley", "DEF", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Emerson Palmtop", "DEF", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Derek Cornelious", "DEF", 74, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Pierre-Emile Hojbjerg-Burger", "MID", 81, 60, 80, 80, "light skin, short fair hair"),
		P("Geoffrey Kondogbiya", "MID", 77, nil, nil, nil, "dark skin, short black hair, big lad"),
		P("Angel Gomeezy", "MID", 79, nil, nil, nil, "dark skin, short black hair, small"),
		P("Amine Hareet", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Amine Gouirish", "FWD", 80, 81, 35, 74, "light skin, short dark hair, beard"),
		P("Igor Paixaow", "FWD", 79, nil, nil, nil, "brown skin, short black hair"),
		P("Timothy Wee-Ah", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Neal Maupayday", "FWD", 74, nil, nil, nil, "light skin, short dark hair, beard"),
	} },
	{ name = "AS Monocle", kit = { shirt = {225,20,40}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "sash" }, formation = "5-3-2", squad = {
		P("Lukas Hradecky-Wacky", "GK", 80, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Vanderzoom", "DEF", 82, 66, 74, 74, "brown skin, short black hair"),
		P("Thilo Kehrful", "DEF", 77, nil, nil, nil, "light skin, short brown hair"),
		P("Mohammed Salisoup", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Eric Dire", "DEF", 76, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Jordan Teezy", "DEF", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Denis Zakaria-Pakaria", "MID", 80, 58, 80, 76, "dark skin, short black hair"),
		P("Lamine Camaro", "MID", 79, nil, nil, nil, "dark skin, short black hair, young"),
		P("Aleksandr Golovinegar", "MID", 79, nil, nil, nil, "light skin, short fair hair"),
		P("Takumi Minamino-Dino", "MID", 78, nil, nil, nil, "short black hair"),
		P("Mamadou Coolibaly", "MID", 76),
		P("Folarin Baloon", "FWD", 80, 82, 30, 68, "dark skin, short black hair"),
		P("Mika Bierroth", "FWD", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Ansu Fatigue", "FWD", 76, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "AS Romer", kit = { shirt = {140,20,40}, trim = {245,170,0}, shorts = {245,245,245}, pattern = "plain" }, formation = "5-3-2", squad = {
		P("Mile Svillar", "GK", 83, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Evan N'Dickka", "DEF", 82, 35, 82, 68, "dark skin, short black hair, tall"),
		P("Gianluca Mancheeni", "DEF", 82, 40, 82, 66, "light skin, short dark hair, beard"),
		P("Mario Hermosaurus", "DEF", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nahuel Molinaa", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Wesleydale", "DEF", 77, nil, nil, nil, "dark skin, short black hair, young"),
		P("Angelinyo", "DEF", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Bryan Cristantay", "MID", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Manu Koneee", "MID", 82, 64, 80, 80, "dark skin, short black hair"),
		P("Lorenzo Pellegrinio", "MID", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Neil El Aynaoui-Ow-Wee", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Niccolo Pisillly", "MID", 75),
		P("Paulo Dyballa", "FWD", 82, 83, 30, 84, "light skin, short dark hair, beard, small"),
		P("Matias Soul-Eh", "FWD", 80, 80, 35, 78, "light skin, short dark hair"),
		P("Donyell Malentine", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Atalantis", kit = { shirt = {0,85,165}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "3-5-2", squad = {
		P("Marco Carnesecky", "GK", 81, nil, nil, nil, "light skin, short dark hair"),
		P("Isak Hee-En", "DEF", 83, 35, 83, 68, "dark skin, short black hair, tall"),
		P("Odilon Kossoonu", "DEF", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Giorgio Scalvinny", "DEF", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Raoul Bellanovaaa", "DEF", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Davide Zappacoaster", "DEF", 74),
		P("Sead Kolasinachos", "DEF", 74, nil, nil, nil, "light skin, dark hair, beard"),
		P("Ederson-Not-The-Keeper", "MID", 82, 66, 80, 80, "brown skin, short black hair"),
		P("Marten de Roonie", "MID", 79, nil, nil, nil, "light skin, short fair hair"),
		P("Franck Kessiey", "MID", 79, nil, nil, nil, "dark skin, short black hair, big lad"),
		P("Mario Pasalic-Garlic", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nicola Zalewsky", "MID", 77),
		P("Charles De Kettle-Air", "FWD", 82, 82, 40, 80, "light skin, short brown hair, very tall"),
		P("Gianluca Scamaccaroni", "FWD", 79, nil, nil, nil, "light skin, long dark hair, very tall"),
		P("Nikola Krstovic-Crispy", "FWD", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Giacomo Raspberrydori", "FWD", 79, nil, nil, nil, "light skin, short dark hair, small"),
	} },
	{ name = "PSV Eindhoovering", kit = { shirt = {225,20,40}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Matej Kovarr", "GK", 76, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Nick Oily", "GK", 74),
		P("Ryan Flamingo-Bingo", "DEF", 78, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Sergino Desst", "DEF", 77, nil, nil, nil, "brown skin, short black hair"),
		P("Yarek Gassy-Rowski", "DEF", 76, nil, nil, nil, "light skin, young"),
		P("Armando Obispoon", "DEF", 74),
		P("Mauro Juniorette", "DEF", 78, nil, nil, nil, "brown skin, short black hair"),
		P("Jerdy Schouten-Shouter", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Guus Tilly", "MID", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Paul Wanner-Wanna", "MID", 78, nil, nil, nil, "light skin, young"),
		P("Joel van den Burger", "MID", 68),
		P("Ivan Perisicle", "FWD", 79, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Ricardo Pepper", "FWD", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Couhaib Driooech", "FWD", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Ruben van Bummel", "FWD", 76, nil, nil, nil, "light skin, fair hair"),
		P("Dennis Mango", "FWD", 76, nil, nil, nil, "light skin, short dark hair"),
	} },
	{ name = "Feyenoodle", kit = { shirt = {225,20,40}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Tjark Ernstt", "GK", 74),
		P("Thomas Beelines", "DEF", 75),
		P("Jordan Lotombola", "DEF", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Gijs Smallville", "DEF", 74, nil, nil, nil, "light skin, fair hair"),
		P("Jeremiah St Justin", "DEF", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Anel Ahmedhodzicks", "DEF", 74),
		P("Mats Deal", "DEF", 73),
		P("Jakub Modder", "MID", 76, nil, nil, nil, "light skin, short dark hair"),
		P("Luciano Valentine", "MID", 75, nil, nil, nil, "light skin, young"),
		P("Oussama Targhalleen", "MID", 74),
		P("Luka Ivanusec-Gusset", "MID", 73),
		P("Ayase Ueda-Weeda", "FWD", 78, nil, nil, nil, "short black hair"),
		P("Anis Hadj Moose-Ah", "FWD", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Reiss Nelsony", "FWD", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Casper Tengsteady", "FWD", 73, nil, nil, nil, "light skin, fair hair, tall"),
		P("Shaqueel van Pursey", "FWD", 70, nil, nil, nil, "brown skin, young"),
	} },
	{ name = "Galatasorry", kit = { shirt = {170,20,40}, trim = {255,180,0}, shorts = {170,20,40}, pattern = "sash" }, formation = "4-3-3", squad = {
		P("Ugurcan Cackler", "GK", 82, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Davinson Sanchezz", "DEF", 82, 35, 82, 64, "dark skin, short black hair, tall"),
		P("Wilfried Singoo", "DEF", 78, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Abdulkerim Bardakchi", "DEF", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ismail Jakobbs", "DEF", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Victor Nelsonn", "DEF", 76, nil, nil, nil, "light skin, fair hair"),
		P("Kaan Ayhanna", "DEF", 75),
		P("Ilkay Gundogone", "MID", 83, 72, 66, 88, "light skin, short dark hair, beard"),
		P("Lucas Torreirra", "MID", 79, nil, nil, nil, "light skin, long dark hair, small"),
		P("Gabriel Sarah", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Mario Lemonade-Ina", "MID", 77, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Victor Osimhenhouse", "FWD", 86, 89, 35, 64, "dark skin, short dyed blond hair"),
		P("Leroy Sanay", "FWD", 82, 83, 30, 78, "dark skin, short black hair, beard"),
		P("Baris Alper Yilmazing", "FWD", 80, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Yunus Akgoon", "FWD", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Roland Sallaiy", "FWD", 77, nil, nil, nil, "light skin, short dark hair"),
	} },
	{ name = "Fenerbatchy", kit = { shirt = {255,210,0}, trim = {0,30,100}, shorts = {0,30,100}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Ederson Moreso", "GK", 84, nil, nil, nil, "brown skin, short dark hair, beard"),
		P("Dominik Livakovicked", "GK", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Milan Skriniarrr", "DEF", 83, 35, 83, 68, "light skin, short dark hair, beard, tall"),
		P("Nathan Achay", "DEF", 79, nil, nil, nil, "brown skin, short black hair"),
		P("Nelson Semedough", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Archie Brownson", "DEF", 76, nil, nil, nil, "light skin, short brown hair"),
		P("Jayden Oosterwoldy", "DEF", 76, nil, nil, nil, "brown skin, short dark hair, tall"),
		P("Caglar Soyuncoo", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("N'Golo Can-Tay", "MID", 82, 55, 86, 78, "dark skin, short black hair, small"),
		P("Matteo Guendouzzy", "MID", 80, nil, nil, nil, "light skin, long curly dark hair"),
		P("Marco Asensiol", "MID", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Ismail Yuksekk", "MID", 75),
		P("Irfan Can Kahvey", "MID", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Romelu Lukakookoo", "FWD", 80, 82, 35, 66, "dark skin, short black hair, big lad"),
		P("Kerem Akturkoglue", "FWD", 78, nil, nil, nil, "light skin, short dark hair, small"),
		P("Vedat Muriqui", "FWD", 76, nil, nil, nil, "light skin, short dark hair, beard, very tall"),
		P("Dorgeles Nenny", "FWD", 75, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Villa-Real-Ish", kit = { shirt = {255,230,0}, trim = {0,60,140}, shorts = {255,230,0}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Luiz Junior-Senior", "GK", 77, nil, nil, nil, "brown skin, short black hair"),
		P("Peter Gulasky", "GK", 79, nil, nil, nil, "light skin, bald, tall"),
		P("Renato Vegan", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Juan Foythful", "DEF", 77, nil, nil, nil, "light skin, long dark hair"),
		P("Santiago Mourinyo", "DEF", 76),
		P("Logan Coastie", "DEF", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Sergi Cardonut", "DEF", 76),
		P("Alex Freeman-Freebie", "DEF", 74, nil, nil, nil, "dark skin, young"),
		P("Pape Gueye-Guy", "MID", 79, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Santi Comesanya", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Alberto Moleero", "MID", 81, 78, 40, 82, "light skin, short dark hair, small"),
		P("Nathan Saleeba", "MID", 74),
		P("Ayoze Perezzz", "FWD", 80, 81, 35, 74, "light skin, short dark hair, beard"),
		P("Gerard Morenough", "FWD", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Georges Mikautadzzz", "FWD", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Nico Pepey", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Tajon Buchanana", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Real Bettis", kit = { shirt = {0,150,80}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Alvaro Valless", "GK", 76),
		P("Hector Bellarin", "DEF", 76, nil, nil, nil, "light skin, long dark hair, beard"),
		P("Diego Llorentoast", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Natan-Natan", "DEF", 77, nil, nil, nil, "brown skin, short black hair"),
		P("Marc Bar-Tra-La", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Junior Firpoo", "DEF", 74, nil, nil, nil, "brown skin, short black hair"),
		P("Valentin Gomes-Away", "DEF", 75),
		P("Isco-Disco", "MID", 81, 74, 40, 88, "light skin, dark hair, beard"),
		P("Giovani Lo Cello", "MID", 79, nil, nil, nil, "light skin, long dark hair, beard"),
		P("Dani Ceballoons", "MID", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Marc Rocka", "MID", 76),
		P("Pablo Fornalls", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Antony-Pony", "FWD", 79, nil, nil, nil, "brown skin, short black hair, small"),
		P("Cucho Hernandough", "FWD", 78, nil, nil, nil, "brown skin, short black hair"),
		P("Abde Ezzalzooly", "FWD", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Troy Parrot", "FWD", 76, nil, nil, nil, "light skin, short brown hair, tall"),
	} },
	{ name = "Brighton & Hove Albino", kit = { shirt = {0,90,170}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "5-4-1", squad = {
		P("Bart Verbrookgen", "GK", 80, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Lewis Dunkin", "DEF", 77, nil, nil, nil, "light skin, short brown hair, beard, big lad"),
		P("Luka Vuskovicked", "DEF", 79, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Ferdi Kadioglue", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Pascal Struik-It", "DEF", 75, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Olivier Bosscaglia", "DEF", 76),
		P("Maxim De Cooper", "DEF", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Pascal Grossly", "MID", 76, nil, nil, nil, "light skin, short fair hair"),
		P("Jack Hinshellwood", "MID", 77, nil, nil, nil, "light skin, short brown hair, young"),
		P("Kaoru Mitomayo", "MID", 80, 80, 35, 76, "short black hair"),
		P("Mats Wieffer-Waffle", "MID", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Matt O'Rileyley", "MID", 78, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Yasin Ayarrrr", "MID", 76),
		P("Georginio Rotter", "FWD", 79, nil, nil, nil, "brown skin, short black curly hair"),
		P("Yankuba Mint-Eh", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Evan Fergusoon", "FWD", 75, nil, nil, nil, "light skin, short brown hair"),
	} },
	{ name = "Crystal Pal-Ace", kit = { shirt = {27,69,160}, trim = {200,16,46}, shorts = {27,69,160}, pattern = "stripes" }, formation = "5-3-2", squad = {
		P("Dean Hendersun", "GK", 79, nil, nil, nil, "light skin, short brown hair"),
		P("Walter Benitezzz", "GK", 75),
		P("Chris Richardz", "DEF", 78, nil, nil, nil, "brown skin, short dark hair"),
		P("Axel Disassy", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Jaydee Canvas", "DEF", 77, nil, nil, nil, "dark skin, short black hair, young"),
		P("Tyrick Mitchelin", "DEF", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Daniel Munyoz", "DEF", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Ben Chillwell", "DEF", 74, nil, nil, nil, "light skin, short brown hair"),
		P("Adam Wharfton", "MID", 81, 62, 74, 86, "light skin, short brown hair"),
		P("Quinten Timbers", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Daichi Kamadamada", "MID", 77, nil, nil, nil, "short black hair"),
		P("Yeremy Pinot", "MID", 78, nil, nil, nil, "light skin, short dark hair, small"),
		P("Will Hughes-Bughes", "MID", 74),
		P("Jean-Philippe Mattetta", "FWD", 81, 83, 40, 64, "dark skin, short black hair, beard, big lad"),
		P("Ismaila Sarrdine", "FWD", 79, nil, nil, nil, "dark skin, short black hair"),
		P("Jorgen Strand Larsenal", "FWD", 79, nil, nil, nil, "light skin, fair hair, beard, tall"),
		P("Eddie Nketiahh", "FWD", 74, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Nottingham Forgot", kit = { shirt = {225,20,40}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Matz Seals", "GK", 79, nil, nil, nil, "light skin, short dark hair, tall"),
		P("John Victorious", "GK", 74, nil, nil, nil, "brown skin, short black hair"),
		P("Murillo-Grillo", "DEF", 83, 40, 83, 72, "brown skin, short black hair"),
		P("Nikola Milenkovic-Kovich", "DEF", 82, 35, 83, 62, "light skin, short dark hair, beard, very tall"),
		P("Neco Williamsburg", "DEF", 78, nil, nil, nil, "light skin, short brown hair"),
		P("Ola Ainaa", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Ousmane Diomandey", "DEF", 79, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Morato-Potato", "DEF", 75, nil, nil, nil, "brown skin, short black hair, tall"),
		P("Morgan Gibbs-White-Light", "MID", 82, 80, 50, 82, "light skin, short brown hair"),
		P("Ibrahim Sangarry", "MID", 78, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Xaver Schlagger", "MID", 78, nil, nil, nil, "light skin, short brown hair"),
		P("Nicolas Dominguezzz", "MID", 77, nil, nil, nil, "light skin, short dark hair"),
		P("James McAtee-Hee", "MID", 77, nil, nil, nil, "light skin, short brown hair"),
		P("Ryan Yatesy", "MID", 75, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Chris Woodpecker", "FWD", 79, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Callum Hudson-Oddly", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Igor J-Bus", "FWD", 78, nil, nil, nil, "brown skin, short black hair"),
		P("Dan Ndoyey", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Arnaud Kalimuendough", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Evertoffee", kit = { shirt = {0,50,160}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Jordan Pickforkd", "GK", 82, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Mark Travelers", "GK", 72),
		P("Jarrad Branthwaitey", "DEF", 83, 35, 83, 66, "light skin, short brown hair, very tall"),
		P("James Tarkowskeee", "DEF", 79, 35, 82, 60, "light skin, shaved head, beard"),
		P("Vitaliy Mykolenkoko", "DEF", 76, nil, nil, nil, "light skin, short fair hair"),
		P("Nathan Patterbum", "DEF", 75, nil, nil, nil, "light skin, short brown hair"),
		P("Jake O'Brine", "DEF", 75, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Michael Keano", "DEF", 73, nil, nil, nil, "light skin, short brown hair"),
		P("Jack Grealishious", "MID", 81, 78, 40, 84, "light skin, slicked back brown hair, beard"),
		P("Kiernan Dewy-Hall", "MID", 79, nil, nil, nil, "light skin, short brown hair"),
		P("James Garnish", "MID", 78, nil, nil, nil, "light skin, short brown hair"),
		P("Christian Norgaardian", "MID", 76, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Carlos Alcarazz", "MID", 76, nil, nil, nil, "light skin, short dark hair"),
		P("Tim Iroegbunammy", "MID", 74),
		P("Iliman Ndiyay", "FWD", 80, 80, 35, 78, "dark skin, short black hair"),
		P("Brennan Johnsong", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Beto-Gecko", "FWD", 76, nil, nil, nil, "dark skin, short black hair, very tall"),
		P("Thierno Barrie", "FWD", 75, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Tyler Dibbling", "FWD", 75, nil, nil, nil, "light skin, short brown hair, young"),
	} },
	{ name = "Bournemouse", kit = { shirt = {200,16,46}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Michele Di Gregory", "GK", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Djordje Petrovich", "GK", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Fraser Frosty", "GK", 72, nil, nil, nil, "light skin, very tall"),
		P("Adrien Truffle", "DEF", 79, nil, nil, nil, "light skin, short dark hair"),
		P("Antonio Silvertop", "DEF", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("James Hilly", "DEF", 76, nil, nil, nil, "light skin, short brown hair"),
		P("Bafode Diakitey", "DEF", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Julio Solar", "DEF", 71),
		P("Adam Smithers", "DEF", 72, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Marcus Tavernnier", "MID", 79, nil, nil, nil, "light skin, short brown hair"),
		P("Alex Scot-Free", "MID", 78, nil, nil, nil, "light skin, short fair hair, young"),
		P("Tyler Addams", "MID", 78, nil, nil, nil, "brown skin, short black hair"),
		P("Lewis Cookies", "MID", 77, nil, nil, nil, "light skin, short brown hair, small"),
		P("David Brookes-Crooks", "MID", 76, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Ryan Christieee", "MID", 76, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Evanilsong", "FWD", 80, 81, 35, 68, "brown skin, short black hair"),
		P("Justin Kluiverted", "FWD", 79, nil, nil, nil, "brown skin, short black hair"),
		P("Amine Addly", "FWD", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ben Gannon-Dook", "FWD", 75, nil, nil, nil, "light skin, short brown hair, young"),
		P("Rayan-Rayon", "FWD", 76, nil, nil, nil, "brown skin, short black hair, young"),
	} },

	-- More wee local clubs: the underdogs. Completely made-up players.
	{ name = "Larne-ing Curve", kit = { shirt = {200,16,46}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-4-2", squad = {
		P("Harry Handful", "GK", 62),
		P("Ross Rocksolid", "DEF", 61),
		P("Jack Jockey", "DEF", 60),
		P("Callum Clean", "DEF", 61),
		P("Lee Lunge", "DEF", 59),
		P("Matty Metronome", "MID", 62),
		P("Dan Driveby", "MID", 60),
		P("Wee Sean Swivel", "MID", 61),
		P("Adam Assist", "MID", 60),
		P("Jordy Jetpack", "FWD", 63),
		P("Big Ian Inswinger", "FWD", 61),
		P("Corey Clincher", "FWD", 59),
	} },
	{ name = "Coleraine-Coat", kit = { shirt = {0,90,170}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Willie Wallop", "GK", 61),
		P("Scott Steady", "DEF", 60),
		P("Graham Gristle", "DEF", 59),
		P("Lewis Leggy", "DEF", 60),
		P("Ben Backheel", "DEF", 58),
		P("Ruairi Runner", "MID", 61),
		P("Nathan Nutmegger", "MID", 60),
		P("Jamie Jinkster", "MID", 59),
		P("Eoin Express", "FWD", 62),
		P("Big Stevie Stretch", "FWD", 60),
		P("Ollie Outswinger", "FWD", 61),
	} },
	{ name = "Ballymeanies", kit = { shirt = {110,180,230}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "plain" }, formation = "5-3-2", squad = {
		P("Gary Grabbit", "GK", 60),
		P("Dougie Dig-In", "DEF", 59),
		P("Kyle Kerfuffle", "DEF", 58),
		P("Martin Muck", "DEF", 59),
		P("Rab Rumble", "DEF", 57),
		P("Andy Overlap-Again", "DEF", 58),
		P("Robbie Recycle", "MID", 59),
		P("Chris Chaser", "MID", 58),
		P("Wee Davy Dazzle", "MID", 60),
		P("Gavin Goalhanger", "FWD", 61),
		P("Big Bobby Bobbles", "FWD", 59),
	} },
	{ name = "Portadoon", kit = { shirt = {245,245,245}, trim = {200,16,46}, shorts = {200,16,46}, pattern = "sash" }, formation = "4-4-2", squad = {
		P("Ken Keepie-Uppie", "GK", 59),
		P("Billy Bulwark", "DEF", 58),
		P("Tommy Toe-Poke", "DEF", 57),
		P("Barry Bounce", "DEF", 58),
		P("Ross Rash-Tackle", "DEF", 56),
		P("Michael Mazy", "MID", 59),
		P("Johnny Jog-On", "MID", 57),
		P("Paul Pass-Back", "MID", 58),
		P("Aaron Afterburner", "MID", 57),
		P("Stephen Scuffer", "FWD", 60),
		P("Big Norm Nod", "FWD", 58),
	} },
	{ name = "Glenavoid", kit = { shirt = {0,60,150}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "3-5-2", squad = {
		P("Phil Flapper", "GK", 57),
		P("Damien Dawdle", "DEF", 57),
		P("Sammy Shinpad", "DEF", 56),
		P("Ricky Rebound", "DEF", 57),
		P("Joe Jumpshot", "MID", 58),
		P("Owen Ohnoh", "MID", 56),
		P("Kev Kerplunk", "MID", 57),
		P("Liam Long-Ball", "MID", 58),
		P("Dylan Dropkick", "MID", 56),
		P("Pete Prodder", "FWD", 59),
		P("Big Col Clatterbang", "FWD", 58),
	} },
	{ name = "Dungannon Swiftlets", kit = { shirt = {0,100,200}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "hoops" }, formation = "4-3-3", squad = {
		P("Terry Tumbles", "GK", 56),
		P("Ryan Rusty", "DEF", 55),
		P("Josh Juddery", "DEF", 56),
		P("Conal Cramp", "DEF", 55),
		P("Ally Airshot", "DEF", 54),
		P("Fergus Fumble", "MID", 56),
		P("Cormac Corner", "MID", 55),
		P("Jake Jelly-Legs", "MID", 56),
		P("Luke Lucky-Bounce", "FWD", 58),
		P("Big Darren Dink", "FWD", 56),
		P("Shane Shinner", "FWD", 57),
	} },
	------------------------------------------------------------
	-- MORE STARS (Dec 2026): the big names playing outside the
	-- clubs above (Saudi Pro League, Turkey, MLS, Brazil) and more
	-- clubs from England, Spain, Germany, Italy and France.
	-- Squads from the real Dec 2026 first teams, daft names.
	------------------------------------------------------------
	{ name = "Inter Miaowmi", kit = { shirt = {247,181,205}, trim = {25,25,25}, shorts = {247,181,205}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Dayne St. Claws", "GK", 72, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Rocco Rios-Nova", "GK", 66, nil, nil, nil, "light skin, short dark hair, young"),
		P("Sergio Reggie-Lion", "DEF", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Maximiliano Falcon", "DEF", 71, nil, nil, nil, "light skin, long dark hair, beard"),
		P("Gonzalo Lu-Jam", "DEF", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Ian Frayed", "DEF", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Case-Me-Row", "MID", 78, 60, 80, 80, "brown skin, short black hair, beard"),
		P("Rodrigo De Pole", "MID", 80, 70, 72, 84, "light skin, dark hair, beard"),
		P("Telasco Seagull-via", "MID", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Yannick Bright-Spark", "MID", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Matias Galaxy-a", "MID", 69, nil, nil, nil, "light skin, short dark hair, young"),
		P("Lionel Messy", "FWD", 87, 86, 30, 93, "light skin, short brown hair, full beard, small"),
		P("Luis Swarez", "FWD", 77, 80, 35, 74, "light skin, short dark hair, stubble"),
		P("German Butter-Ame", "FWD", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Tadeo All-Endy", "FWD", 72, nil, nil, nil, "light skin, longer dark hair"),
		P("Mateo Silver-Etti", "FWD", 68, nil, nil, nil, "light skin, short dark hair, young"),
	} },
	{ name = "Al Gnasher", kit = { shirt = {255,221,0}, trim = {0,50,140}, shorts = {0,50,140}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Bento Box", "GK", 79, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Nawaf Al-Aquadi", "GK", 72, nil, nil, nil, "brown skin, short black hair"),
		P("Inigo Martinezzz", "DEF", 79, 40, 80, 76, "light skin, short dark hair, beard"),
		P("Mohamed Simma-Down", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Sultan Al-Grannam", "DEF", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Nawaf Bush-All", "DEF", 72, nil, nil, nil, "brown skin, short black hair"),
		P("Abdulelah Al-Amaze", "DEF", 71, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Samu Coaster", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Abdullah Al-Kaboom", "MID", 72, nil, nil, nil, "brown skin, short black hair"),
		P("Ali Al-Hasty", "MID", 68, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Ayman Ya-Hiya", "MID", 71, nil, nil, nil, "brown skin, short black hair, young"),
		P("Sami Al-Ninja", "MID", 64, nil, nil, nil, "brown skin, short black hair"),
		P("Cristiano Ronaldough", "FWD", 84, 88, 30, 75, "tan skin, short dark slicked hair, tall"),
		P("Sadio Many", "FWD", 81, 82, 40, 76, "dark skin, shaved head, beard, small"),
		P("Joao Felix-the-Cat", "FWD", 80, 80, 35, 82, "light skin, short dark hair, young"),
		P("Kingsley Coma-On", "FWD", 79, 80, 35, 76, "dark skin, short black hair, beard"),
		P("Abdullah Al-Handstand", "FWD", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Haroune Ka-Mara", "FWD", 70, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Al Hilarious", kit = { shirt = {0,70,170}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Yassine Boing-Ou", "GK", 83, nil, nil, nil, "brown skin, short black hair, beard, tall"),
		P("Mohammed Al-Always", "GK", 72, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Kalidou Cool-ibaly", "DEF", 82, 30, 84, 66, "dark skin, shaved head, beard, very tall"),
		P("Theo Hernan-Dazzle", "DEF", 85, 76, 76, 80, "light skin, short dark hair, beard, tall"),
		P("Yusuf Ak-Chick-Chick", "DEF", 69, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Hassan Al-Tambourine", "DEF", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Ali La-Jammy", "DEF", 72, nil, nil, nil, "brown skin, short black hair"),
		P("Hamad Al-Yammy", "DEF", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Ruben Nevers", "MID", 82, 66, 76, 88, "light skin, short dark hair, beard"),
		P("Sergej Milky-Savic", "MID", 82, 78, 70, 82, "light skin, swept dark hair, very tall"),
		P("Mohamed Can-Know", "MID", 73, nil, nil, nil, "brown skin, short black hair, beard, tall"),
		P("Nasser Al-Dossy", "MID", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Saimon Boo-Abre", "MID", 69, nil, nil, nil, "dark skin, short black hair, young"),
		P("Gabriel Marty-Jelly", "FWD", 82, 83, 40, 78, "light skin, curly dark hair, beard"),
		P("Crysencio Summerfun", "FWD", 80, 81, 35, 75, "dark skin, short black hair, small"),
		P("Salem Al-Dazzler", "FWD", 78, 77, 35, 78, "brown skin, short black hair, beard"),
		P("Kader Mighty", "FWD", 72, nil, nil, nil, "dark skin, short black hair, young"),
		P("Nawaf Al-Haba-Shy", "FWD", 65, nil, nil, nil, "brown skin, short black hair, young"),
	} },
	{ name = "Al Itty-Bitty", kit = { shirt = {255,214,0}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Predrag Ratchet-ovic", "GK", 79, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("Jan-Carlo Simmick", "DEF", 72, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Saad Al-Moose-a", "DEF", 67, nil, nil, nil, "brown skin, short black hair"),
		P("Hassan Ka-Dash", "DEF", 72, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Ahmed Shar-A-Hilly", "DEF", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Ahmed Al-Jelly-Dan", "DEF", 61, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Danilo Pear-Era", "DEF", 79, 53, 81, 77, "brown skin, short black hair, beard, tall"),
		P("Houssem Ah-Wow", "MID", 77, 70, 55, 80, "light skin, short dark hair, beard"),
		P("Gini Wijnall-Done", "MID", 76, 70, 62, 78, "dark skin, short black hair, beard"),
		P("Dion Loopy", "MID", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Mahamadou Dum-Bee-A", "MID", 73, nil, nil, nil, "dark skin, short black hair, young"),
		P("Marwan Al-Safari", "MID", 70, nil, nil, nil, "brown skin, short black hair, young"),
		P("Roger Fern-Andes", "FWD", 75, nil, nil, nil, "brown skin, short black hair, young"),
		P("Steven Berg-Win", "FWD", 77, 78, 35, 74, "light brown skin, short black hair"),
		P("Youssef En-Nessie", "FWD", 79, 81, 40, 66, "tan skin, short black hair, beard, tall"),
		P("Saleh Al-Cheery", "FWD", 72, nil, nil, nil, "brown skin, short black hair, beard"),
		P("George Ilen-I-Kena", "FWD", 71, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Al Ahoy-li", kit = { shirt = {0,130,70}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-2-4", squad = {
		P("Edouard Mendy-Bendy", "GK", 80, nil, nil, nil, "dark skin, shaved head, beard, very tall"),
		P("Abdulrahman Al-Sun-Bee", "GK", 64, nil, nil, nil, "brown skin, short black hair"),
		P("Roger I-Bannez", "DEF", 78, nil, nil, nil, "brown skin, short dark curly hair, beard"),
		P("Merih Demi-Rail", "DEF", 78, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Zakaria How-Sawi", "DEF", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Ali Maj-Rashy", "DEF", 70, nil, nil, nil, "brown skin, short black hair"),
		P("Abubacarr Kin-Tea", "DEF", 70, nil, nil, nil, "dark skin, short black hair, young"),
		P("Ibrahima Dee-Aby", "MID", 74, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Valentin Tango-Ana", "MID", 75, nil, nil, nil, "dark skin, short black hair, young"),
		P("Eduard Spurts-Yan", "MID", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ziyad Al-Johnny", "MID", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Matheus Gon-Salvage", "MID", 72, nil, nil, nil, "light brown skin, short dark hair, young"),
		P("Francisco Trinket", "FWD", 79, 79, 35, 80, "light skin, short dark hair, beard"),
		P("Galen-Oh-No", "FWD", 79, 80, 35, 74, "brown skin, short black hair, beard"),
		P("Ivan Tonic", "FWD", 80, 84, 40, 70, "dark skin, short black hair, beard, tall"),
		P("Firas Al-Bury-Can", "FWD", 73, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Abdullah Radish", "FWD", 64, nil, nil, nil, "brown skin, short black hair, young"),
	} },
	{ name = "Al Quesadilla", kit = { shirt = {250,200,20}, trim = {200,16,46}, shorts = {200,16,46}, pattern = "sash" }, formation = "4-4-2", squad = {
		P("Koen Castles", "GK", 79, nil, nil, nil, "light skin, short fair hair, very tall"),
		P("Nacho Cheese", "DEF", 77, 35, 80, 70, "light skin, short dark hair, beard"),
		P("Gaston Al-Vary", "DEF", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Yasser Al-Shiny", "DEF", 68, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Mohammed Abu Al-Shimmy", "DEF", 70, nil, nil, nil, "brown skin, short black hair"),
		P("Ali Badra Dee-A-Bat", "DEF", 70, nil, nil, nil, "dark skin, short black hair, young"),
		P("Tijjani Rainders", "MID", 84, 78, 62, 86, "light brown skin, short black curly hair"),
		P("Julian Wiggle", "MID", 75, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Nahitan Nandy", "MID", 75, nil, nil, nil, "light skin, long dark hair, beard"),
		P("Musab Al-Jewel", "MID", 74, nil, nil, nil, "brown skin, short black hair, young"),
		P("Christopher Bonsu Baa-Baa", "MID", 72, nil, nil, nil, "dark skin, short black hair, young"),
		P("Turki Al-Hammer", "MID", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Julian Keen-Ones", "FWD", 84, 87, 40, 72, "tan skin, short dark hair, beard"),
		P("Mateo Retty-Spaghetti", "FWD", 82, 85, 35, 68, "light skin, short dark hair, beard, tall"),
		P("Mahamadou San-Gary", "FWD", 72, nil, nil, nil, "dark skin, short black hair"),
		P("Abdullah Al-Sail-Em", "FWD", 69, nil, nil, nil, "brown skin, short black hair"),
	} },
	{ name = "Trabzonsprout", kit = { shirt = {120,20,50}, trim = {100,170,220}, shorts = {120,20,50}, pattern = "stripe" }, formation = "3-5-2", squad = {
		P("Andre O-Nanny", "GK", 80, nil, nil, nil, "dark skin, shaved head, tall"),
		P("Onuralp Cave-Can", "GK", 65, nil, nil, nil, "light skin, short dark hair, young"),
		P("Stefan Savvy", "DEF", 76, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Chibuike Nwhy-Woo", "DEF", 73, nil, nil, nil, "dark skin, short black hair, young, tall"),
		P("Wagner Pinata", "DEF", 72, nil, nil, nil, "dark skin, short black hair"),
		P("Cenk Oz-Car", "DEF", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Fab-inho", "MID", 77, 50, 80, 78, "brown skin, short black hair, beard, tall"),
		P("Ruslan Malinov-Sky-High", "MID", 76, 74, 50, 78, "light skin, short fair hair, beard"),
		P("Okay Yokay", "MID", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ernest Moochy", "MID", 74, nil, nil, nil, "light skin, short dark hair, young"),
		P("Benjamin Boo-Shoo", "MID", 73, nil, nil, nil, "tan skin, short black hair"),
		P("Batista Mendy-Mend", "MID", 73, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Ozan Toucan", "MID", 71, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Mo Salad", "FWD", 86, 87, 40, 82, "brown skin, big curly black hair, full beard"),
		P("Paul On-A-Shoe", "FWD", 76, 78, 40, 60, "dark skin, short black hair, very tall"),
		P("Franculino-Bambino", "FWD", 72, nil, nil, nil, "dark skin, short black hair, young"),
		P("Umut Neigh-Ear", "FWD", 70, nil, nil, nil, "light skin, short dark hair, beard"),
	} },
	{ name = "Beshiktickles", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Alexander Noodle", "GK", 79, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Emmanuel Agba-Doo", "DEF", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Tiago Jalopy", "DEF", 75, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Amir Mur-Willow", "DEF", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Ridvan Yil-Mazes", "DEF", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Taylan Bull-Ut", "DEF", 70, nil, nil, nil, "light skin, short dark hair, young"),
		P("Orkun Cocoa-Choo", "MID", 81, 72, 62, 85, "light skin, short dark hair, beard"),
		P("Wilfred Nditty", "MID", 76, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Salih Oz-Can", "MID", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Fabio Mirretty", "MID", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Junior Ola-Titan", "MID", 73, nil, nil, nil, "dark skin, short black hair, young"),
		P("Vaclav Cherry", "MID", 74, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Leandro Toss-It", "FWD", 81, 81, 35, 80, "light skin, short dark hair, beard"),
		P("Dusan Vlaho-Wow", "FWD", 82, 85, 35, 70, "light skin, long dark hair, beard, very tall"),
		P("Milot Radish-Ica", "FWD", 74, nil, nil, nil, "light skin, short dark hair"),
		P("Oh Hyeon-Goal", "FWD", 73, nil, nil, nil, "short black hair, tall"),
		P("Semih Kilic-Choy", "FWD", 72, nil, nil, nil, "light skin, short dark hair, young"),
	} },
	{ name = "Los Angelfish FC", kit = { shirt = {25,25,25}, trim = {200,160,80}, shorts = {25,25,25}, pattern = "sash" }, formation = "4-3-3", squad = {
		P("Hugo Lollies", "GK", 76, nil, nil, nil, "light skin, short dark hair, stubble"),
		P("Thomas Hassle", "GK", 63, nil, nil, nil, "light skin, short dark hair"),
		P("Aaron Longer", "DEF", 72, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Ryan Porridge-Us", "DEF", 70, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Eddie Se-Cure-A", "DEF", 70, nil, nil, nil, "brown skin, short black hair"),
		P("Sergi Palen-See-Ya", "DEF", 70, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Ryan Hollering-Head", "DEF", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Nkosi Ta-Fairy", "DEF", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Timothy Till-Man", "MID", 73, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Mark Del-Gadget", "MID", 70, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Mathieu Shine-Air", "MID", 70, nil, nil, nil, "light skin, short brown hair"),
		P("Son Heung-Mint", "FWD", 82, 84, 35, 80, "short black hair"),
		P("Denis Boing-Anga", "FWD", 78, 81, 30, 70, "dark skin, short black hair, beard"),
		P("Jeremy Ebo-Bounce", "FWD", 69, nil, nil, nil, "dark skin, short black hair, beard"),
		P("David Martinez-Breeze", "FWD", 71, nil, nil, nil, "brown skin, short black hair, young"),
		P("Jacob Shuffle-Burg", "FWD", 69, nil, nil, nil, "light skin, short brown hair"),
	} },
	{ name = "Chicago Fire Engines", kit = { shirt = {200,16,46}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-4-2", squad = {
		P("Chris Bready", "GK", 71, nil, nil, nil, "light skin, short brown hair, young"),
		P("Jack Elli-Oops", "DEF", 70, nil, nil, nil, "light skin, short dark hair, beard, very tall"),
		P("Leonardo Bar-Rosy", "DEF", 69, nil, nil, nil, "light skin, short dark hair"),
		P("Andrew Gut-Feeling", "DEF", 70, nil, nil, nil, "light skin, short brown hair"),
		P("Andreas Hunch-Olsen", "DEF", 71, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Mbekezeli Mbo-Crazy", "DEF", 68, nil, nil, nil, "dark skin, short black hair, young"),
		P("Anton Sale-Tros", "MID", 71, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Andre Franco-Phone", "MID", 72, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Robin Lodd-Ga", "MID", 70, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Mauricio Pineapple-da", "MID", 69, nil, nil, nil, "light skin, short dark hair"),
		P("Anzor Mek-Vabby", "MID", 69, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Robert Lewan-goal-ski", "FWD", 83, 87, 35, 76, "light skin, short brown hair, tall"),
		P("Philip Zinker-Bagel", "FWD", 74, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Jonathan Bam-Bam", "FWD", 73, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Johan Gomes-Home", "FWD", 67, nil, nil, nil, "light skin, short dark hair, young"),
	} },
	{ name = "Orlando Silly SC", kit = { shirt = {98,37,153}, trim = {245,245,245}, shorts = {98,37,153}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Maxime Crepe-O", "GK", 71, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Javier O-Terro", "GK", 61, nil, nil, nil, "light skin, short dark hair, young"),
		P("Robin Jam-Sson", "DEF", 71, nil, nil, nil, "light skin, long fair hair, beard"),
		P("David Break-A-Low", "DEF", 70, nil, nil, nil, "light skin, short brown hair"),
		P("Adrian Marine", "DEF", 69, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Griffin Dorsey-Horsey", "DEF", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Luis Ottawa-vio", "MID", 66, nil, nil, nil, "brown skin, short black hair"),
		P("Braian O-Jeda-Knight", "MID", 69, nil, nil, nil, "light skin, short dark hair"),
		P("Martin O-Jelly", "MID", 76, 74, 40, 80, "light skin, short dark hair, beard"),
		P("Wilder Cart-Again-A", "MID", 69, nil, nil, nil, "light brown skin, short black hair"),
		P("Eduard A-Two-Esta", "MID", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Antoine Greasemann", "FWD", 81, 82, 45, 85, "light skin, short fair hair, small"),
		P("Marco Pasta-lic", "FWD", 72, nil, nil, nil, "light skin, short dark hair, young"),
		P("Ivan Angle-O", "FWD", 71, nil, nil, nil, "brown skin, short black hair"),
		P("Tyrese Spicy", "FWD", 70, nil, nil, nil, "dark skin, short black hair, young"),
		P("Tiago-Go", "FWD", 67, nil, nil, nil, "light brown skin, short dark hair, young"),
	} },
	{ name = "Vancouver Nightcaps", kit = { shirt = {0,40,90}, trim = {150,190,230}, shorts = {0,40,90}, pattern = "hoops" }, formation = "3-4-3", squad = {
		P("Yohei Taco-Oka", "GK", 72, nil, nil, nil, "short black hair, tall"),
		P("Mathias La-Border", "DEF", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Ranko Vessel-Inovic", "DEF", 71, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Tristan Black-Mon", "DEF", 70, nil, nil, nil, "dark skin, short black hair"),
		P("Sam Adeku-Bee", "DEF", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Edier O-Camping", "DEF", 68, nil, nil, nil, "brown skin, short black hair, young"),
		P("Ralph Prism-O", "MID", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Andres Cubes", "MID", 71, nil, nil, nil, "light skin, short dark hair, small"),
		P("Ryan Gold", "MID", 74, 72, 40, 78, "light skin, short brown hair, beard, small"),
		P("Oliver La-Razz", "MID", 69, nil, nil, nil, "light skin, short dark hair"),
		P("Jeevan Bad-Wall", "MID", 68, nil, nil, nil, "brown skin, short black hair, young"),
		P("Thomas Muddler", "FWD", 78, 77, 45, 82, "light skin, short brown hair, tall, skinny"),
		P("Brian White-Out", "FWD", 71, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Emmanuel Sabby", "FWD", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Cheikh Sab-Ally", "FWD", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Yadaly Diaby-Baby", "FWD", 67, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Flamingo", kit = { shirt = {200,16,46}, trim = {25,25,25}, shorts = {245,245,245}, pattern = "hoops" }, formation = "4-3-3", squad = {
		P("Agustin Rossi-Bossy", "GK", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Guillermo Va-Rella", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Leo Or-Tease", "DEF", 76, nil, nil, nil, "brown skin, short black hair"),
		P("Leo Pear-Tree", "DEF", 76, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Ayrton Lucas-Cookies", "DEF", 73, nil, nil, nil, "brown skin, short black hair"),
		P("Danilo Daniloaf", "DEF", 76, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Alex Sandro-Castle", "DEF", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Emerson Royal Icing", "DEF", 73, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Erick Pull-Gar", "MID", 75, nil, nil, nil, "light skin, long dark hair, beard"),
		P("Jorginho-Ho-Ho", "MID", 77, 55, 70, 86, "light skin, short dark hair, beard"),
		P("Saul Nigh-Guez", "MID", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Lucas Packet-A", "MID", 80, 76, 60, 82, "light brown skin, short dark hair"),
		P("Giorgian de Arrasca-Eater", "MID", 80, 78, 40, 86, "light skin, long dark hair, beard"),
		P("Nicolas de la Cruise", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jorge Car-Rascal", "MID", 75, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Pedro Pedalo", "FWD", 79, 81, 35, 70, "brown skin, short dark hair, beard, tall"),
		P("Bruno Hen-Rickey", "FWD", 76, 77, 35, 70, "dark skin, short black hair, beard"),
		P("Samuel Lino-leum", "FWD", 75, nil, nil, nil, "brown skin, short black hair"),
		P("Gonzalo Plate-A", "FWD", 74, nil, nil, nil, "brown skin, short black hair"),
	} },
	{ name = "Santoast", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Gabriel Brazen", "GK", 73, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Lucas Very-Simmo", "DEF", 72, nil, nil, nil, "brown skin, short black hair, tall"),
		P("Luan Pears", "DEF", 70, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Igor Vinny-Seeus", "DEF", 69, nil, nil, nil, "brown skin, short black hair"),
		P("Vinicius Lira-Liar", "DEF", 67, nil, nil, nil, "brown skin, short black hair, young"),
		P("Arthur Mellow", "MID", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Willian Arrow", "MID", 71, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Joao Schmidty", "MID", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Gabriel Men-Eeno", "MID", 70, nil, nil, nil, "light brown skin, short dark hair"),
		P("Benjamin Roll-Heiser", "MID", 72, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Thaciano-Piano", "MID", 69, nil, nil, nil, "brown skin, short black hair"),
		P("Neymarmalade", "FWD", 81, 82, 30, 88, "light brown skin, short bleached hair, beard"),
		P("Gabigoal", "FWD", 74, 76, 30, 66, "light brown skin, short dark hair, beard"),
		P("Rony Macaroni", "FWD", 71, nil, nil, nil, "brown skin, short black hair, small"),
		P("Alvaro Barreal-Deal", "FWD", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Robinho Mini", "FWD", 68, nil, nil, nil, "brown skin, short black hair, young"),
	} },
	{ name = "West Ham Sandwich", kit = { shirt = {122,38,58}, trim = {27,177,231}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Mads Hermit-Sen", "GK", 77, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Alphonse Are-Ola", "GK", 75, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Kyle Walkie-Talkie", "DEF", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Jean-Clair To-Dibble", "DEF", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Konstantinos Mavro-Panda", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Max Chillman", "DEF", 76, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Tomas Sew-Check", "MID", 75, nil, nil, nil, "light skin, short fair hair, beard, tall"),
		P("Edson Al-Fairy-ez", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("James Ward-Prowl", "MID", 75, 70, 58, 80, "light skin, short brown hair"),
		P("Freddie Pots-n-Pans", "MID", 72, nil, nil, nil, "light skin, short brown hair, young"),
		P("Soungoutou Mega-Saw", "MID", 72, nil, nil, nil, "dark skin, short black hair, young"),
		P("Mohamadou Can-Tea", "MID", 66, nil, nil, nil, "dark skin, short black hair, young"),
		P("Jarrod Bowl-en", "FWD", 81, 82, 40, 78, "light skin, short brown hair, beard"),
		P("Taty Castle-Llanos", "FWD", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Niclas Full-Mug", "FWD", 75, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Pablo Pablolo", "FWD", 70, nil, nil, nil, "brown skin, short black hair, young"),
	} },
	{ name = "Fullhamster", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Bernd Lean-O", "GK", 80, nil, nil, nil, "light skin, short dark hair, stubble, tall"),
		P("Kenny Tea-Tay", "DEF", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Calvin Bass-Ey", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Joachim Anders-Hen", "DEF", 78, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Antonee Robin-Son", "DEF", 78, 62, 76, 74, "brown skin, short black hair"),
		P("Timothy Cast-Again", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jorge Quencha", "DEF", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Harrison Read-a-Book", "MID", 73, nil, nil, nil, "light skin, short brown hair"),
		P("Sander Bergie", "MID", 77, nil, nil, nil, "light skin, short fair hair, very tall"),
		P("Alex I-Wobbly", "MID", 78, 72, 55, 80, "dark skin, short black hair, beard"),
		P("Emile Smith-Row-Row", "MID", 77, 74, 45, 80, "brown skin, short black hair"),
		P("Tom Cairn-Knee", "MID", 72, nil, nil, nil, "light skin, long brown hair, beard"),
		P("Hugo Lars-Song", "MID", 75, nil, nil, nil, "light skin, long fair hair, young"),
		P("Shea Charles-ton", "MID", 72, nil, nil, nil, "light skin, short brown hair, young"),
		P("Oscar Bobble", "FWD", 77, nil, nil, nil, "light skin, short dark hair, young"),
		P("Rodrigo Moon-Eez", "FWD", 75, nil, nil, nil, "light brown skin, short dark hair"),
		P("Kevin Kevin", "FWD", 73, nil, nil, nil, "brown skin, short black hair, young, small"),
		P("Ryan Sesse-Gone", "FWD", 72, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Breadford", kit = { shirt = {227,6,19}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripe" }, formation = "4-3-3", squad = {
		P("Caoimhin Cellar", "GK", 80, nil, nil, nil, "light skin, short ginger hair"),
		P("Aaron Hiccupy", "DEF", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Rico Hen-Ree", "DEF", 73, nil, nil, nil, "dark skin, short black hair, small"),
		P("Sepp van den Iceberg", "DEF", 76, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Nathan Collie-Dog", "DEF", 78, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Kristoffer A-Jar", "DEF", 74, nil, nil, nil, "light skin, short fair hair, very tall"),
		P("Michael Kayo-Day", "DEF", 78, nil, nil, nil, "dark skin, short black hair, young"),
		P("El Hadji Malick Di-Oof", "DEF", 74, nil, nil, nil, "dark skin, short black hair, young"),
		P("Yehor Yarmo-Luck", "MID", 74, nil, nil, nil, "light skin, short brown hair, young"),
		P("Mathias Gents-Sen", "MID", 76, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Vitaly Jan-Belt", "MID", 73, nil, nil, nil, "light skin, short fair hair, beard"),
		P("Mikkel Dams-Guard", "MID", 77, 72, 45, 80, "light skin, short fair hair"),
		P("Fabio Car-Valley", "MID", 74, nil, nil, nil, "light skin, short dark hair, small"),
		P("Antoni Mi-Lambo", "MID", 73, nil, nil, nil, "dark skin, short black hair, young"),
		P("Kevin Shade-y", "FWD", 76, nil, nil, nil, "brown skin, short dark hair"),
		P("Dango Water-Ra", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Igor Thi-Argo", "FWD", 80, 82, 40, 68, "light brown skin, short dark hair, beard, tall"),
		P("Callum Will-Sun", "FWD", 74, nil, nil, nil, "dark skin, short black hair, beard"),
	} },
	{ name = "Thunderland", kit = { shirt = {235,23,43}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Robin Roofs", "GK", 77, nil, nil, nil, "light skin, short fair hair, very tall"),
		P("Daniel Ballad", "DEF", 75, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Omar Alder-Tree", "DEF", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nordi Moo-Kiele", "DEF", 78, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Trai Humm", "DEF", 73, nil, nil, nil, "light skin, short brown hair"),
		P("Reinildo-Rain", "DEF", 77, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Thomas Moon-Yay", "DEF", 75, nil, nil, nil, "dark skin, short black hair, beard, tall"),
		P("Granit Shaka-Laka", "MID", 81, 66, 74, 86, "light skin, short dark hair, beard"),
		P("Noah Safari-Ki", "MID", 77, nil, nil, nil, "dark skin, short black hair, young"),
		P("Habib Dee-Arra", "MID", 75, nil, nil, nil, "dark skin, short black hair, young"),
		P("Enzo Le Fairy", "MID", 76, nil, nil, nil, "light skin, short dark hair, small"),
		P("Chris Riggle", "MID", 74, nil, nil, nil, "light skin, short brown hair, young"),
		P("Luke O'Onion", "DEF", 70, nil, nil, nil, "light skin, short brown hair"),
		P("Chemsdine Tall-Bee", "FWD", 75, nil, nil, nil, "tan skin, short dark hair, young"),
		P("Brian Brobbly", "FWD", 76, 79, 40, 62, "dark skin, short black hair, tall"),
		P("Wilson Is-A-Door", "FWD", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Romaine Mumble", "FWD", 72, nil, nil, nil, "dark skin, short black hair, young"),
		P("Malick Fo-Fun-A", "FWD", 78, 79, 35, 74, "dark skin, short black hair, young, small"),
	} },
	{ name = "Leeks United", kit = { shirt = {245,245,245}, trim = {255,205,0}, shorts = {245,245,245}, pattern = "plain" }, formation = "5-3-2", squad = {
		P("James Traffic-Cone", "GK", 78, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Jayden Boggle", "DEF", 74, nil, nil, nil, "brown skin, short black hair"),
		P("Gabriel Good-Munchson", "DEF", 74, nil, nil, nil, "light skin, short fair hair"),
		P("Joe Rodeo", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jaka Bi-Jolly", "DEF", 76, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("James Just-In-Time", "DEF", 73, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Nico Elve-Dee", "DEF", 73, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Ethan Am-Paddle", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Sean Long-Stuff", "MID", 73, nil, nil, nil, "light skin, short fair hair"),
		P("Ao Tan-Acre", "MID", 75, nil, nil, nil, "short black hair"),
		P("Anton Stash", "MID", 75, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Ilia Gruel", "MID", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Brenden Air-On-Son", "MID", 74, nil, nil, nil, "light skin, short brown hair"),
		P("Daniel James-Jam", "MID", 74, nil, nil, nil, "light skin, short brown hair, small"),
		P("Harry Wilson-Whistle", "MID", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Dominic Calvert-Lemon", "FWD", 77, 79, 40, 66, "light skin, short dark hair, beard, tall"),
		P("Noah Okay-For", "FWD", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Lukas N-Mechanic", "FWD", 72, nil, nil, nil, "brown skin, short black hair, beard"),
	} },
	{ name = "Eintracht Frankfurters", kit = { shirt = {25,25,25}, trim = {225,0,25}, shorts = {25,25,25}, pattern = "band" }, formation = "3-4-3", squad = {
		P("Noah A-Tuba-Lu", "GK", 78, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Robin Cook", "DEF", 78, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Lilian Brass-Ear", "DEF", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Otavio Octopus", "DEF", 66, nil, nil, nil, "light brown skin, short dark hair"),
		P("Elias Boom", "DEF", 72, nil, nil, nil, "light skin, short brown hair, young"),
		P("Keita Ko-Sushi", "DEF", 72, nil, nil, nil, "short black hair"),
		P("Nnamdi Collie-Flower", "DEF", 74, nil, nil, nil, "dark skin, short black hair, young"),
		P("Oscar Holiday-Lund", "MID", 74, nil, nil, nil, "light skin, short fair hair, young"),
		P("Fares Chai-Bee", "MID", 77, nil, nil, nil, "tan skin, short dark hair, beard"),
		P("Raphael On-Yeti-Ka", "MID", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Mario Gotcha", "MID", 75, 72, 45, 82, "light skin, short dark hair"),
		P("Ritsu Do-Ann", "MID", 78, 76, 50, 78, "short black hair, small"),
		P("Jonathan Bur-Kart", "FWD", 79, 82, 40, 66, "light skin, short dark hair, beard"),
		P("Ansgar Knock-Off", "FWD", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Can Uzoom", "FWD", 77, nil, nil, nil, "light skin, short dark hair, young"),
		P("Younes Ebb-Tide", "FWD", 73, nil, nil, nil, "tan skin, short dark hair, young"),
		P("Ayoube A-Mime-Ouni", "FWD", 71, nil, nil, nil, "tan skin, short dark hair, young"),
	} },
	{ name = "VfB Stuttgrrr", kit = { shirt = {245,245,245}, trim = {225,0,25}, shorts = {245,245,245}, pattern = "band" }, formation = "4-2-4", squad = {
		P("Fabian Bread-Low", "GK", 74, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Ameen Al-Duckhill", "DEF", 74, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Ramon Hen-Tricks", "DEF", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Max Middle-Stadium", "DEF", 80, nil, nil, nil, "light skin, short brown hair"),
		P("Jeff Sha-Bot", "DEF", 76, nil, nil, nil, "light skin, short brown hair, very tall"),
		P("Finn Jelly-Tsch", "DEF", 76, nil, nil, nil, "light skin, short fair hair, young, tall"),
		P("Dan-Axel Zaga-Doo", "DEF", 74, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Leonidas Stair-Geo", "DEF", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Angelo Stiller-Chiller", "MID", 80, 62, 72, 85, "light skin, short dark hair"),
		P("Atakan Kara-Zoom", "MID", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nikolas Nar-Tea", "MID", 73, nil, nil, nil, "dark skin, short black hair"),
		P("Bilal El Canoe-ss", "MID", 78, 74, 45, 82, "tan skin, short dark hair, young"),
		P("Chris Fury-Ich", "MID", 76, nil, nil, nil, "light skin, short dark hair, small"),
		P("Jamie Levelling", "FWD", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Deniz Un-Dove", "FWD", 81, 83, 40, 74, "light skin, short dark hair, beard"),
		P("Ermedin Demi-Robot", "FWD", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Tiago Tomato", "FWD", 73, nil, nil, nil, "brown skin, short black hair"),
	} },
	{ name = "Real Socks-iedad", kit = { shirt = {0,80,160}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Alex Re-Mirror", "GK", 80, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Unai Mar-Rarrow", "GK", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Jon Aram-Burrow", "DEF", 75, nil, nil, nil, "light brown skin, short dark hair"),
		P("Igor Zubel-Dee", "DEF", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Jon Martin-Marching", "DEF", 74, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Aihen Moon-Yoz", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Alvaro Odrio-Cola", "DEF", 72, nil, nil, nil, "light skin, short dark hair"),
		P("Benat Turret-Entes", "MID", 75, nil, nil, nil, "light skin, short dark hair, young"),
		P("Carlos Sole-Lair", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Luka Sue-Chick", "MID", 77, nil, nil, nil, "light skin, short dark hair, young"),
		P("Jon Gorro-Cat-Egg", "MID", 73, nil, nil, nil, "light skin, short dark hair, young"),
		P("Yangel Hair-Era", "MID", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Sergio Go-Mez", "MID", 75, nil, nil, nil, "light skin, short dark hair, small"),
		P("Take Kubo-Cube", "FWD", 81, 80, 40, 84, "short black hair, small"),
		P("Mikel Oyster-Zabal", "FWD", 81, 82, 45, 80, "light skin, short dark hair, beard"),
		P("Ander Barren-Teacher", "FWD", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Orri Oscars-Son", "FWD", 75, nil, nil, nil, "light skin, short fair hair, young, tall"),
		P("Goncalo Gweedes", "FWD", 75, nil, nil, nil, "light skin, short dark hair, beard"),
	} },
	{ name = "Athletic Bilbow", kit = { shirt = {227,6,19}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Unai Simon-Says", "GK", 83, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Alex Pad-Illa", "GK", 71, nil, nil, nil, "light skin, short dark hair, young"),
		P("Dani Vivid", "DEF", 79, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Aymeric La-Porter", "DEF", 79, 35, 81, 76, "light skin, short dark hair, beard, tall"),
		P("Yeray Hooray", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Aitor Pa-Raydes", "DEF", 74, nil, nil, nil, "light skin, short dark hair"),
		P("Yuri Berry-Cheesy", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Benat Pra-Dough", "MID", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Inigo Gala-Rita", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Mikel Jaure-Gizzard", "MID", 75, nil, nil, nil, "light skin, short dark hair, young"),
		P("Oihan Sun-Set", "MID", 80, 78, 45, 82, "light skin, short dark hair, beard, tall"),
		P("Alejandro Lego", "MID", 72, nil, nil, nil, "light skin, short dark hair, young"),
		P("Alex Bear-En-Guer", "FWD", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nico Willy-Wonka", "FWD", 85, 84, 35, 82, "dark skin, short black hair, young"),
		P("Inaki Will-I-Ams", "FWD", 79, 80, 40, 70, "dark skin, short black hair, beard, tall"),
		P("Gorka Guru-Zeta", "FWD", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Maroan Sandy", "FWD", 72, nil, nil, nil, "tan skin, short dark hair, beard, tall"),
	} },
	{ name = "Lazy-o", kit = { shirt = {135,206,235}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Christos Mandarin", "GK", 79, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Adam Marooshy", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Luca Pellegrinny", "DEF", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Danilho Doo-Key", "DEF", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Nuno Ta-Vary", "DEF", 75, nil, nil, nil, "dark skin, short black hair"),
		P("Oliver Prov-Guard", "DEF", 73, nil, nil, nil, "light skin, short fair hair, young, tall"),
		P("Diogo Light", "DEF", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Nicolo Rove-Ella", "MID", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Davide Fratty", "MID", 79, 76, 60, 78, "light skin, short dark hair, beard"),
		P("Kenneth Tailor", "MID", 76, nil, nil, nil, "light skin, short dark hair"),
		P("Fisayo Dele-Bash", "MID", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Reda Bella-Hyena", "MID", 72, nil, nil, nil, "tan skin, short dark hair, young"),
		P("Danilo Cat-Aldi", "MID", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Mattia Zac-Cagney", "FWD", 79, 79, 40, 78, "light skin, short dark hair, beard"),
		P("Gustav Ice-Axe-Sen", "FWD", 75, nil, nil, nil, "light skin, short fair hair"),
		P("Albert Gud-Moonson", "FWD", 78, 78, 40, 78, "light skin, short fair hair"),
		P("Andrea Pina-Mountie", "FWD", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Tijjani Nose-Lin", "FWD", 73, nil, nil, nil, "dark skin, short black hair"),
		P("Matteo Cancel-Leery", "FWD", 72, nil, nil, nil, "light skin, short dark hair"),
	} },
	{ name = "Como Komodo", kit = { shirt = {0,70,150}, trim = {245,245,245}, shorts = {0,70,150}, pattern = "plain" }, formation = "4-2-4", squad = {
		P("Jean Boo-Tez", "GK", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Mauro Vigor-Rito", "GK", 68, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Alex Valley", "DEF", 75, nil, nil, nil, "light skin, short dark hair"),
		P("Jacobo Ram-On", "DEF", 76, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Marc-Oliver Kempfire", "DEF", 73, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Ivan Small-Chick", "DEF", 74, nil, nil, nil, "light skin, short dark hair"),
		P("Trevoh Chalo-Bah", "DEF", 79, 40, 80, 72, "dark skin, short black hair, tall"),
		P("Yan Coat-O", "DEF", 75, nil, nil, nil, "brown skin, short black hair"),
		P("Maximo Pe-Roney", "MID", 78, nil, nil, nil, "light skin, short dark hair"),
		P("Maxence Cake-Ret", "MID", 77, nil, nil, nil, "light skin, short dark hair, small"),
		P("Lucas Da Kooner", "MID", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nico Pizzazz", "MID", 85, 84, 40, 88, "light skin, short dark hair, young, tall"),
		P("Martin Batter-Inna", "MID", 78, nil, nil, nil, "light skin, short brown hair, young"),
		P("Moise Keen-Bean", "FWD", 82, 84, 35, 70, "dark skin, short black hair, tall"),
		P("Anastasios Dove-Ikas", "FWD", 76, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Assane Dee-Ow", "FWD", 76, nil, nil, nil, "dark skin, short black hair, young"),
		P("Jayden Add-Eye", "FWD", 73, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Fiorentiny", kit = { shirt = {100,40,140}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("David De Gear", "GK", 82, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Luca Lazzy-Rini", "GK", 67, nil, nil, nil, "light skin, short dark hair"),
		P("Dodo-Bird", "DEF", 77, nil, nil, nil, "brown skin, short black hair, small"),
		P("Marin Pong-Ratchet", "DEF", 76, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Luca Rainy-Eri", "DEF", 75, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Radu Dragoon", "DEF", 74, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("Fabiano Paris-Eee", "DEF", 74, nil, nil, nil, "light skin, short dark hair, young"),
		P("Alex Him-Enez", "DEF", 76, nil, nil, nil, "light skin, short dark hair, young"),
		P("Rolando Mandra-Gorilla", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Nicolo Fajita-Oli", "MID", 77, nil, nil, nil, "light skin, short dark hair"),
		P("Arthur Atta-Boy", "MID", 75, nil, nil, nil, "dark skin, short black hair, young"),
		P("Cher Nd-Hour", "MID", 74, nil, nil, nil, "dark skin, short black hair, young"),
		P("Marco Bresh-Ianini", "MID", 73, nil, nil, nil, "light skin, short dark hair"),
		P("Franco Mast-A-Tuna", "FWD", 79, 78, 35, 82, "light skin, short dark hair, young"),
		P("Mateo Pelle-Greeno", "FWD", 73, nil, nil, nil, "light skin, short dark hair, young, tall"),
		P("Alieu N-Gee", "FWD", 72, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Olympique Lie-On", kit = { shirt = {245,245,245}, trim = {0,60,150}, shorts = {245,245,245}, pattern = "sash" }, formation = "4-3-3", squad = {
		P("Dominik Griffin", "GK", 78, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Nicolas Tagliatelle", "DEF", 76, nil, nil, nil, "light skin, longer dark hair, beard"),
		P("Moussa Nia-Karate", "DEF", 77, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Duje Ca-Letter-Car", "DEF", 74, nil, nil, nil, "light skin, short dark hair, beard, tall"),
		P("Clinton Mat-Ah", "DEF", 74, nil, nil, nil, "dark skin, short black hair"),
		P("Abner-Cadabra", "DEF", 74, nil, nil, nil, "brown skin, short black hair"),
		P("Ruben Clue-Vert", "DEF", 73, nil, nil, nil, "brown skin, short black hair, young"),
		P("Ainsley Mainland-Miles", "DEF", 72, nil, nil, nil, "dark skin, short black hair"),
		P("Corentin Toll-Lizzo", "MID", 77, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Tanner Tess-Man", "MID", 76, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Tyler More-Ton", "MID", 76, nil, nil, nil, "light skin, short brown hair, young"),
		P("Pavel Sulk", "MID", 79, 78, 45, 80, "light skin, short dark hair"),
		P("Khalis Merry", "MID", 73, nil, nil, nil, "tan skin, short dark hair, young"),
		P("Mads Bid-Strap", "MID", 72, nil, nil, nil, "light skin, short fair hair, young"),
		P("Ernest New-Arma", "FWD", 76, nil, nil, nil, "dark skin, short black hair"),
		P("Lois Open-Door", "FWD", 80, 82, 35, 72, "dark skin, short black hair, small"),
		P("Julien Duran-Ville", "FWD", 73, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Woolves", kit = { shirt = {253,185,19}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "plain" }, formation = "3-4-3", squad = {
		P("Jose Saa-Saa", "GK", 78, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Kieran Tripper", "DEF", 77, 62, 74, 80, "light skin, short brown hair, beard"),
		P("Yerson Mos-Kayra", "DEF", 74, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Toti Tooty", "DEF", 74, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Ladislav Cray-Chee", "DEF", 74, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Hugo Buen-Oh", "DEF", 72, nil, nil, nil, "light skin, short dark hair, young"),
		P("Jackson Cha-Cha-Wah", "DEF", 72, nil, nil, nil, "dark skin, short black hair"),
		P("Marshall Money-Tsi", "MID", 74, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Andre Andre-Ah", "MID", 75, nil, nil, nil, "brown skin, short black hair, young"),
		P("Tommy Doily", "MID", 72, nil, nil, nil, "light skin, short brown hair"),
		P("Jean-Ricner Bell-Guard", "MID", 74, nil, nil, nil, "dark skin, short black hair, small"),
		P("Fer Lop-Ears", "MID", 73, nil, nil, nil, "light skin, short dark hair, young"),
		P("Raul Him-Menez", "FWD", 76, 78, 40, 70, "light skin, long dark hair, beard, tall"),
		P("Adam Arm-Strong-Arm", "FWD", 73, nil, nil, nil, "light skin, short brown hair"),
		P("Bertrand Tra-Oreo", "FWD", 72, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Rodrigo Go-Mess", "FWD", 73, nil, nil, nil, "light skin, short dark hair, young"),
	} },
}

------------------------------------------------------------
-- LOWER-LEAGUE CLUBS (Dec 2026): the 2026-27 Championship and
-- League One, Scotland and the League of Ireland, rated between
-- the wee local clubs (56-65) and the big leagues (71+), so
-- beginners have a ladder of opponents. Players loosely based on
-- each club's current squad (Wikipedia, Nov-Dec 2026).
------------------------------------------------------------
local LOWER_CLUBS = {
	{ name = "Burntley", kit = { shirt = {108,29,69}, trim = {153,214,234}, shorts = {245,245,245}, pattern = "band" }, formation = "4-3-3", squad = {
		P("Max Wise", "GK", 72, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Gregoire Cold-Air", "GK", 72, nil, nil, nil, "light skin, short dark hair, young"),
		P("Hjalmar Eggdal", "DEF", 70, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Max Alley-Cat", "DEF", 69, nil, nil, nil, "brown skin, short black hair, young"),
		P("Connor Robots", "DEF", 69, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Lucas Pliers", "DEF", 71, nil, nil, nil, "brown skin, short dark hair, young"),
		P("Oliver Sunny", "DEF", 68, nil, nil, nil, "light skin, short fair hair"),
		P("Josh Cullender", "MID", 74, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Hanni-Ball Mejbreeze", "MID", 71, 68, 60, 74, "brown skin, curly black hair"),
		P("Aaron Ram-Sheep", "MID", 70, 66, 52, 76, "light skin, short brown hair, beard"),
		P("Josh Lorry-Ant", "MID", 68, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Jamie Party", "FWD", 73, 78, 30, 62, "light skin, short brown hair, stubble"),
		P("Zeki Am-Donut", "FWD", 72, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Armando Brolly", "FWD", 71, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Largie Ramen-Zani", "FWD", 71, nil, nil, nil, "dark skin, short black hair, small"),
		P("Jacob Brown Larson", "FWD", 69, nil, nil, nil, "light skin, short brown hair"),
		P("Jaydon Bun-Ell", "FWD", 69, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Mouthampton", kit = { shirt = {215,25,32}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripes" }, formation = "5-4-1", squad = {
		P("Aaron Ramsdaily", "GK", 73, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Daniel Pretzel", "GK", 72, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Jack Steppingstones", "DEF", 69, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Ryan Planning", "DEF", 69, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Nathan Woodpecker", "DEF", 69, nil, nil, nil, "light skin, short brown hair, young"),
		P("Mads Roar-Slev", "DEF", 68, nil, nil, nil, "light skin, short fair hair"),
		P("Welly-Ington", "DEF", 68, nil, nil, nil, "brown skin, short black hair"),
		P("James Breeze", "DEF", 70, nil, nil, nil, "light skin, short brown hair"),
		P("Finn Azzzz", "MID", 72, 72, 45, 76, "light skin, short dark hair"),
		P("Flynn Downstairs", "MID", 71, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Tom Fellas", "MID", 70, nil, nil, nil, "light skin, short brown hair, young"),
		P("Caspar The-Jander", "MID", 69, nil, nil, nil, "light skin, short fair hair, young"),
		P("Kuryu Matsu-Key", "MID", 68, nil, nil, nil, "light skin, short black hair, young"),
		P("Cyle Laughin'", "FWD", 70, nil, nil, nil, "brown skin, short black hair, beard"),
		P("Samuel Eddy-Dozy", "FWD", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Divin Mum-Bama", "FWD", 68, nil, nil, nil, "dark skin, short black hair, young"),
		P("Lewis Bobbin", "FWD", 68, nil, nil, nil, "light skin, short brown hair"),
	} },
	{ name = "Middlesbroth", kit = { shirt = {225,30,40}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "4-5-1", squad = {
		P("Radek Vitamin", "GK", 70, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Sol Brine", "GK", 66, nil, nil, nil, "light skin, short brown hair, young"),
		P("Adilson Ma-Landa", "DEF", 70, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Alfie Groans", "DEF", 69, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Callum Brit-Tin", "DEF", 69, nil, nil, nil, "light skin, short brown hair"),
		P("Max Arf-Arf-Sten", "DEF", 72, nil, nil, nil, "light skin, short fair hair"),
		P("Luke Ailing", "DEF", 68, nil, nil, nil, "light skin, short brown hair, beard"),
		P("George Edmund-Sunday", "DEF", 68, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Riley McGreedy", "MID", 71, 70, 50, 74, "light skin, short brown hair"),
		P("Aidan Morris-Dancer", "MID", 71, nil, nil, nil, "light skin, short brown hair"),
		P("Jeremy Salami-Ento", "MID", 70, nil, nil, nil, "light skin, short dark hair"),
		P("Sebastian Bear-Halter", "MID", 73, nil, nil, nil, "light skin, short brown hair, young"),
		P("Rokas Puck-Stars", "MID", 69, nil, nil, nil, "light skin, short brown hair, young"),
		P("Connor Baron-Von", "MID", 68, nil, nil, nil, "light skin, short brown hair, young"),
		P("Tommy Conveyor", "FWD", 71, 74, 30, 62, "light skin, short brown hair"),
		P("David Strudel", "FWD", 70, nil, nil, nil, "light skin, short dark hair, very tall"),
		P("Will Lamb-Shear", "FWD", 69, nil, nil, nil, "light skin, short fair hair, young"),
	} },
	{ name = "Birmingjam City", kit = { shirt = {0,70,170}, trim = {245,245,245}, shorts = {0,70,170}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("James Beetle", "GK", 70, nil, nil, nil, "light skin, short brown hair, young, tall"),
		P("Ryan All-Shop", "GK", 66, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Christoph Clarinet", "DEF", 70, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Phil New-Man", "DEF", 68, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Ethan Lairdy", "DEF", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Alex Coach-Train", "DEF", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Bright Sunny-Samuel", "DEF", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Lee Bucket-Anan", "DEF", 67, nil, nil, nil, "light skin, short brown hair"),
		P("Demarai Grey-Day", "MID", 71, 72, 40, 70, "dark skin, short black hair"),
		P("Paik Seung-Hop", "MID", 70, nil, nil, nil, "light skin, short black hair"),
		P("Tomoki Iwater", "MID", 70, nil, nil, nil, "light skin, short black hair"),
		P("Carlos Vice-Tent", "MID", 73, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Marc Leopard", "MID", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Patrick Rowboats", "MID", 68, nil, nil, nil, "light skin, short brown hair, small"),
		P("Jay Sandfield", "FWD", 71, 74, 30, 64, "light skin, short brown hair, young"),
		P("Marvin Duck-Shh", "FWD", 70, nil, nil, nil, "light skin, short dark hair, beard"),
		P("August Prickly", "FWD", 69, nil, nil, nil, "light skin, short fair hair, tall"),
	} },
	{ name = "Wrecksham", kit = { shirt = {220,20,40}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "3-5-2", squad = {
		P("Arthur Okon-Kwok", "GK", 69, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Danny Wardrobe", "GK", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Callum Doyle-Oil", "DEF", 70, nil, nil, nil, "light skin, short brown hair, young"),
		P("Conor Cuddly", "DEF", 69, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Dominic Hi-Yam", "DEF", 68, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Liberato Cactus", "DEF", 68, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Max Clue-Worth", "DEF", 67, nil, nil, nil, "light skin, short brown hair, young"),
		P("Josh Windmill", "MID", 69, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Lewis O'Brain", "MID", 69, nil, nil, nil, "light skin, short brown hair, small"),
		P("Ryan Barnyard", "MID", 68, nil, nil, nil, "light skin, short brown hair, young"),
		P("George Tommy-Son", "MID", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Ben Sheep", "MID", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Oliver Wrathbone", "MID", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Matty Jams", "MID", 67, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Kieffer Moor-Moor", "FWD", 70, 72, 40, 58, "light skin, short brown hair, beard, very tall"),
		P("Sam Smithereens", "FWD", 69, nil, nil, nil, "light skin, short brown hair"),
		P("Nathan Broad-Bed", "FWD", 69, nil, nil, nil, "light skin, short brown hair"),
	} },
	{ name = "Norwitch City", kit = { shirt = {255,226,0}, trim = {0,150,70}, shorts = {0,150,70}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Vladan Cover-Vitch", "GK", 69, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Vicente Rays", "GK", 64, nil, nil, nil, "light skin, short dark hair, young"),
		P("Jose Cord-Over", "DEF", 69, nil, nil, nil, "brown skin, short black hair, tall"),
		P("Jack Spacey", "DEF", 68, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Harry Starling", "DEF", 68, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Ruairi McCornfield", "DEF", 67, nil, nil, nil, "light skin, short brown hair, young"),
		P("Kellen Fishfinger", "DEF", 67, nil, nil, nil, "light skin, short brown hair, young"),
		P("Kenny McClean-Socks", "MID", 68, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Anis Ben Slime-Ane", "MID", 68, nil, nil, nil, "light skin, short dark hair"),
		P("Mirko Tropic", "MID", 68, nil, nil, nil, "light skin, short dark hair"),
		P("Pelle Mattress", "MID", 68, nil, nil, nil, "light skin, short fair hair, young"),
		P("Jacob Right-Left", "MID", 67, nil, nil, nil, "light skin, short brown hair, young"),
		P("Ante Crunch", "FWD", 70, 72, 35, 66, "light skin, short dark hair, young"),
		P("Mathias Twistgarden", "FWD", 70, nil, nil, nil, "light skin, short fair hair"),
		P("Anthony Moose-Arba", "FWD", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Andre Brook-Babble", "FWD", 67, nil, nil, nil, "dark skin, short black hair, young"),
	} },
	{ name = "Whatford", kit = { shirt = {251,238,35}, trim = {237,33,39}, shorts = {25,25,25}, pattern = "plain" }, formation = "5-3-2", squad = {
		P("Federico Ravioli-A", "GK", 68, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Daniel Backman", "GK", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Mattie Paddock", "DEF", 68, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Kevin Kebab", "DEF", 68, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Jeremy Nga-Kiwi", "DEF", 67, nil, nil, nil, "dark skin, short black hair"),
		P("Krepin Diet-Ta", "DEF", 67, nil, nil, nil, "dark skin, short black hair, beard"),
		P("Marc Bowla", "DEF", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Edoardo Bovver", "MID", 70, 66, 58, 72, "light skin, short dark hair"),
		P("Othmane Ma-Mamma", "MID", 69, nil, nil, nil, "brown skin, short black hair, young"),
		P("Hector Kipper-Annoy", "MID", 68, nil, nil, nil, "light skin, short dark hair"),
		P("Martin Pay-Zero", "MID", 68, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Edo Kay-Ember", "MID", 67, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Stephy Mavi-Diddy", "FWD", 69, nil, nil, nil, "dark skin, short black hair"),
		P("Michail Ant-Tonio", "FWD", 68, nil, nil, nil, "dark skin, shaved head, beard"),
		P("Luca Cherry-Garden", "FWD", 68, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Myron Boa-Doo", "FWD", 67, nil, nil, nil, "dark skin, short black hair"),
		P("Rocco Water", "FWD", 67, nil, nil, nil, "light skin, short dark hair, young"),
	} },
	{ name = "Smoke City", kit = { shirt = {224,58,62}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "stripes" }, formation = "4-5-1", squad = {
		P("Viktor Joe-Hanson", "GK", 69, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Josh Griffins", "GK", 64, nil, nil, nil, "light skin, short brown hair"),
		P("Ben Will-Not", "DEF", 67, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Aaron Cress-Well", "DEF", 67, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Junior Champ-A-Dew", "DEF", 67, nil, nil, nil, "dark skin, short black hair, young"),
		P("Ben Gibbon", "DEF", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Eric Bow-Cat", "DEF", 66, nil, nil, nil, "dark skin, short black hair"),
		P("Bae Jun-Hoho", "MID", 70, 68, 45, 74, "light skin, short black hair, young"),
		P("Jack McGlimmer", "MID", 68, nil, nil, nil, "light skin, short brown hair, young"),
		P("Million Man-Hoof", "MID", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Ben Pear-Son", "MID", 67, nil, nil, nil, "light skin, shaved head, beard"),
		P("Tomas Rigor", "MID", 67, nil, nil, nil, "light skin, short dark hair"),
		P("Svante Jingle-Son", "MID", 67, nil, nil, nil, "light skin, short fair hair"),
		P("Robert Boze-Nick", "FWD", 68, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Sam Gallop-Gher", "FWD", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Lamine Kiss-Ay", "FWD", 66, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Queens Park Strangers", kit = { shirt = {0,80,170}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "hoops" }, formation = "3-5-2", squad = {
		P("Pierce Chuckles", "GK", 68, nil, nil, nil, "light skin, short brown hair, young, tall"),
		P("Calum Warden", "GK", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Jimmy Dunnit", "DEF", 68, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Tariq Lamp-Tea", "DEF", 68, nil, nil, nil, "dark skin, short black hair, small"),
		P("Ronnie Edwardrobe", "DEF", 67, nil, nil, nil, "dark skin, short black hair, young"),
		P("Jake Clarke-Salt-Shaker", "DEF", 67, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Kealey Adam's-Son", "DEF", 66, nil, nil, nil, "light skin, short brown hair, young"),
		P("Liam Morris-Mint", "DEF", 65, nil, nil, nil, "light skin, short brown hair"),
		P("Ilias Armchair", "MID", 70, 70, 40, 74, "brown skin, short dark hair, small"),
		P("Glen Camera", "MID", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Nicolas Madness", "MID", 70, nil, nil, nil, "light skin, short fair hair"),
		P("Koki Sight-Oh", "MID", 67, nil, nil, nil, "light skin, short black hair"),
		P("Harvey Veil", "MID", 66, nil, nil, nil, "light skin, short brown hair, young"),
		P("Richard Cone", "FWD", 68, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Kwame Poke-You", "FWD", 67, nil, nil, nil, "dark skin, short black hair"),
		P("Paul Smithy", "FWD", 66, nil, nil, nil, "light skin, short brown hair, small"),
		P("Rumarn Barrel", "FWD", 66, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Heart Of Midlotion", kit = { shirt = {128,0,32}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-4-2", squad = {
		P("Zander Clock", "GK", 67, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Beau Reuse", "GK", 65, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Craig Hallkettle", "DEF", 72, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Stephen King-Sleepy", "DEF", 66, nil, nil, nil, "light skin, shaved head, beard"),
		P("Christian Borscht-Grevink", "DEF", 66, nil, nil, nil, "light skin, short fair hair"),
		P("Harry Mill-Ink", "DEF", 71, nil, nil, nil, "light skin, short brown hair, young"),
		P("Stuart Find-It", "DEF", 72, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Blair Spittle", "MID", 67, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Tomas Bent-Magnet", "MID", 67, nil, nil, nil, "light skin, short fair hair"),
		P("Yan Dandy", "MID", 67, nil, nil, nil, "brown skin, short black hair"),
		P("Calvin Mill-Er", "MID", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Sander Kart-Tum", "MID", 66, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Claudio Bragger", "FWD", 73, 76, 34, 64, "light skin, short dark hair, beard"),
		P("Pierre Laundry Kabore", "FWD", 68, nil, nil, nil, "dark skin, short black hair"),
		P("Elton Ka-Bang-Oo", "FWD", 67, nil, nil, nil, "dark skin, short black hair"),
		P("James Wilt-Son", "FWD", 65, nil, nil, nil, "light skin, short brown hair"),
	} },
	{ name = "Derby Countdown", kit = { shirt = {245,245,245}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "plain" }, formation = "3-5-2", squad = {
		P("Jacob Wide-Ell Zetterstorm", "GK", 68, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Josh Vicars", "GK", 63, nil, nil, nil, "light skin, short brown hair"),
		P("Matt Clerk", "DEF", 70, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Dion Sandcastle", "DEF", 66, nil, nil, nil, "dark skin, short black hair"),
		P("Sondre Long-Gas", "DEF", 66, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Craig Foresight", "DEF", 65, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Ryan Nyam-Bee", "DEF", 65, nil, nil, nil, "dark skin, short black hair"),
		P("Sammie Smudge-Ics", "MID", 68, 68, 40, 66, "light skin, short brown hair, small"),
		P("Lewis Travel-Bus", "MID", 69, nil, nil, nil, "light skin, short brown hair"),
		P("Bobby Clarky", "MID", 66, nil, nil, nil, "light skin, short brown hair, young"),
		P("Kenzo Gold-Mine", "MID", 66, nil, nil, nil, "brown skin, short black hair"),
		P("Joe Award", "MID", 65, nil, nil, nil, "light skin, short brown hair"),
		P("Carlton Morris-Minor", "FWD", 71, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Patrick Agye-Mango", "FWD", 67, nil, nil, nil, "dark skin, short black hair, young"),
		P("Rhian Brew-Tea", "FWD", 66, nil, nil, nil, "dark skin, short black hair"),
		P("Lars-Jorgen Salve-Sun", "FWD", 65, nil, nil, nil, "light skin, short fair hair, tall"),
	} },
	{ name = "Bolt-On Wanderers", kit = { shirt = {245,245,245}, trim = {20,30,90}, shorts = {20,30,90}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Gavin Bazooka", "GK", 67, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Nathan Broomstick", "GK", 60, nil, nil, nil, "light skin, short brown hair"),
		P("Eoin Toll-Bridge", "DEF", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Akin Fame-Woo", "DEF", 65, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Lewis Burnt", "DEF", 65, nil, nil, nil, "light skin, short brown hair, young"),
		P("Chris Fourino", "DEF", 64, nil, nil, nil, "dark skin, short black hair"),
		P("Gaizka Lazer-Zabal", "DEF", 71, nil, nil, nil, "light skin, short dark hair"),
		P("Samuel Ice-Ling Junior", "MID", 67, nil, nil, nil, "dark skin, short black hair"),
		P("Josh Sheen", "MID", 66, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Xavier Simple-Simon", "MID", 66, nil, nil, nil, "dark skin, short black hair, young"),
		P("Ruben Rodri-Goose", "MID", 66, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Atsuki It-Oh", "MID", 68, nil, nil, nil, "light skin, short black hair"),
		P("Ethan Ha-Ha-Hon", "MID", 64, nil, nil, nil, "dark skin, short black hair"),
		P("Kyliane Ding-Dong", "FWD", 67, nil, nil, nil, "dark skin, short black hair, young"),
		P("Ryan Hardy-Har", "FWD", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Thierry Gale-Force", "FWD", 66, nil, nil, nil, "dark skin, short black hair"),
		P("Sam Dolby", "FWD", 65, nil, nil, nil, "light skin, short brown hair, tall"),
	} },
	{ name = "Hibernation", kit = { shirt = {0,120,60}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "band" }, formation = "3-4-3", squad = {
		P("Raphael Sail-Inger", "GK", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Jordan Blacksmith", "GK", 62, nil, nil, nil, "light skin, short brown hair"),
		P("Grant Handlebar", "DEF", 66, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Rocky Bushy-Ree", "DEF", 66, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Jack Ire-Dale", "DEF", 65, nil, nil, nil, "light skin, short brown hair"),
		P("Marko Ivy-Zitch", "DEF", 65, nil, nil, nil, "light skin, short dark hair, tall"),
		P("Jordan Obi-Tea", "DEF", 64, nil, nil, nil, "dark skin, short black hair"),
		P("Josh Mulligatawny", "MID", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Jamie McGrass", "MID", 69, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Joe New-Well", "MID", 65, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Miguel Chai-Wow", "MID", 65, nil, nil, nil, "dark skin, short black hair"),
		P("Nicky Catkin", "MID", 64, nil, nil, nil, "light skin, short brown hair"),
		P("Martin Boil-Egg", "FWD", 67, 70, 30, 62, "light skin, short brown hair, beard, small"),
		P("Thibault Kiddie", "FWD", 66, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Rabbit Matondo", "FWD", 66, nil, nil, nil, "dark skin, short black hair, small"),
		P("Nathan Low-Down", "FWD", 65, nil, nil, nil, "light skin, short brown hair, tall"),
	} },
	{ name = "Aber-Dabber-Deen", kit = { shirt = {210,20,30}, trim = {245,245,245}, shorts = {210,20,30}, pattern = "plain" }, formation = "3-5-2", squad = {
		P("Marius Mullet", "GK", 70, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Daniel Kline-Line", "GK", 62, nil, nil, nil, "light skin, short fair hair"),
		P("Mats Know-Ester", "DEF", 66, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Nicky Dev-Lime", "DEF", 65, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Kristers Toe-Bears", "DEF", 64, nil, nil, nil, "light skin, short fair hair, tall"),
		P("Gavin Jolly", "DEF", 64, nil, nil, nil, "light skin, short brown hair, young"),
		P("Jack Mill-Pond", "DEF", 63, nil, nil, nil, "light skin, short brown hair, young"),
		P("Stuart Leg-Strong", "MID", 67, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Connor Groan-An", "MID", 65, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Ante Pal-Of-Versa", "MID", 65, nil, nil, nil, "light skin, short dark hair"),
		P("Brad Lions", "MID", 64, nil, nil, nil, "light skin, short brown hair"),
		P("Hicham Ma-Who", "MID", 64, nil, nil, nil, "brown skin, short black hair"),
		P("Kevin Nice-Bet", "FWD", 68, 70, 30, 60, "light skin, short brown hair, beard"),
		P("Ayoub Moo-Loo-Ah", "FWD", 65, nil, nil, nil, "brown skin, short black hair"),
		P("Toyosi Oh-Lucy-Anya", "FWD", 64, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "Sheffield Wet Wednesday", kit = { shirt = {0,70,170}, trim = {245,245,245}, shorts = {25,25,25}, pattern = "stripes" }, formation = "4-4-2", squad = {
		P("Joe Lumpy", "GK", 66, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Connal True-Man", "GK", 62, nil, nil, nil, "light skin, short brown hair"),
		P("Liam Super-Cooper", "DEF", 66, nil, nil, nil, "light skin, short brown hair, beard, tall"),
		P("Di'Shon Saint-Bernard", "DEF", 65, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Liam Palm-Tree", "DEF", 64, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Max Low-Tide", "DEF", 64, nil, nil, nil, "light skin, short brown hair"),
		P("Yan Celery", "DEF", 68, nil, nil, nil, "brown skin, short black hair"),
		P("Barry Banana", "MID", 68, 62, 50, 76, "light skin, short brown hair, beard, small"),
		P("Callum Splattery", "MID", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Billy Mitch-Bell", "MID", 68, nil, nil, nil, "light skin, short brown hair"),
		P("Sean Fuse-Wire", "MID", 64, nil, nil, nil, "dark skin, short black hair, young"),
		P("Ali Al-Hummus", "FWD", 67, 70, 30, 58, "brown skin, short black hair, beard"),
		P("Jamal Low-Battery", "FWD", 65, nil, nil, nil, "dark skin, short black hair"),
		P("Louie Berry", "FWD", 65, nil, nil, nil, "light skin, short brown hair, young"),
		P("Will Grain-Silo", "FWD", 63, nil, nil, nil, "light skin, short brown hair, young"),
	} },
	{ name = "Shamrock Roarers", kit = { shirt = {0,140,70}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "hoops" }, formation = "3-5-2", squad = {
		P("Ed McGinger", "GK", 66, nil, nil, nil, "light skin, ginger hair, beard, tall"),
		P("Lee Steady", "GK", 60, nil, nil, nil, "light skin, short brown hair"),
		P("Lee Grace-Face", "DEF", 65, nil, nil, nil, "light skin, short brown hair, tall"),
		P("Pico Slopes", "DEF", 68, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Daniel Clearly", "DEF", 64, nil, nil, nil, "light skin, short brown hair"),
		P("Enda Steamers", "DEF", 63, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Jack Burn", "MID", 67, 64, 45, 74, "light skin, short brown hair, small"),
		P("Dylan Watts-Up", "MID", 66, nil, nil, nil, "light skin, short brown hair"),
		P("Danny Mandarin", "MID", 66, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Matt Healthy", "MID", 65, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Gary O'Kneel", "MID", 65, nil, nil, nil, "light skin, short brown hair"),
		P("Danny Giant", "MID", 64, nil, nil, nil, "light skin, short brown hair, small"),
		P("Graham Burp", "FWD", 66, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Aaron Greenbean", "FWD", 65, nil, nil, nil, "light skin, shaved head, beard"),
		P("Rory Gaffer-Knee", "FWD", 64, nil, nil, nil, "light skin, short brown hair, tall"),
	} },
}

-- Put the new clubs in, then add the extra players to each club.
for _, club in ipairs(NEW_CLUBS) do
	table.insert(CLUBS, club)
end
for _, club in ipairs(LOWER_CLUBS) do
	table.insert(CLUBS, club)
end
do
	local byName = {}
	for _, club in ipairs(CLUBS) do
		byName[club.name] = club
	end
	for _, extra in ipairs({ MORE_PLAYERS, MORE_STARS }) do
		for clubName, players in pairs(extra) do
			local club = byName[clubName]
			if club then
				for _, p in ipairs(players) do
					table.insert(club.squad, p)
				end
			else
				warn("FootballData: MORE_PLAYERS has a club that doesn't exist: " .. clubName)
			end
		end
	end
end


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


------------------------------------------------------------
-- DETAILED POSITIONS (ROLES)
-- Every player has a line (GK, DEF, MID, FWD) and a role:
--   GK
--   LB  CB  RB       (defence: left back, centre back, right back)
--   LM  CM  RM       (midfield: left, centre, right)
--   LW  ST  RW       (attack: left wing, striker, right wing)
-- Play a man in any other role and his stats drop by 25%.
-- A keeper outfield (or an outfielder in goal) is far worse.
--
-- Roles are worked out from each club's squad: the more attacking
-- defenders become full backs, the more attacking midfielders go
-- wide, the best passers up front become wingers. To set a role
-- by hand, put it in ROLE_OVERRIDES: ["Club|Player"] = "LB".
------------------------------------------------------------
Data.ROLES = { "GK", "LB", "CB", "RB", "LM", "CM", "RM", "LW", "ST", "RW" }
Data.ROLE_LINE = { GK = "GK", LB = "DEF", CB = "DEF", RB = "DEF", LM = "MID", CM = "MID", RM = "MID", LW = "FWD", ST = "FWD", RW = "FWD" }
Data.ROLE_NAMES = {
	GK = "Goalkeeper", LB = "Left Back", CB = "Centre Back", RB = "Right Back",
	LM = "Left Midfield", CM = "Centre Midfield", RM = "Right Midfield",
	LW = "Left Wing", ST = "Striker", RW = "Right Wing",
}
Data.DEFAULT_ROLE = { GK = "GK", DEF = "CB", MID = "CM", FWD = "ST" }
Data.OUT_OF_POSITION = 0.75 -- 25% worse in a role that isn't next to his own (another line, or the far side)
Data.NEIGHBOUR_ROLE = 0.90 -- 10% worse in the role next to his own in the same line (LM<->CM<->RM, LB<->CB<->RB, LW<->ST<->RW)
-- Roles next to each other in the same line. MatchEngine has the same table: change one, change the other.
Data.NEIGHBOURS = {
	LB = { CB = true }, CB = { LB = true, RB = true }, RB = { CB = true },
	LM = { CM = true }, CM = { LM = true, RM = true }, RM = { CM = true },
	LW = { ST = true }, ST = { LW = true, RW = true }, RW = { ST = true },
}
Data.KEEPER_SWAP = 0.30 -- a keeper outfield, or an outfielder in goal

local ROLE_OVERRIDES = {
	["MY|Big Tam Hedley"] = "CB",
	["MY|Stevie Slidetackle"] = "LB",
	["MY|Kevin Clearance"] = "RB",
	["MY|The Wall"] = "CB",
	["MY|Desmond Nutmeg"] = "CM",
	["MY|Wee Gerry Dribble"] = "LM",
	["MY|Paddy Passmaster"] = "CM",
	["MY|Lenny Longshot"] = "RM",
	["MY|Rocket Ronnie"] = "ST",
	["MY|Hat-trick Harry"] = "ST",
	["MY|Big Sammy Header"] = "ST",
}

-- WHERE HE REALLY PLAYS (Mark, 25 Dec: "put them in"): every known player's role, checked against a published list of real positions
-- (it was a guess from his stats: Harry Kaneine was a right winger). If he plays in two places he gets the one his club is short of.
-- Nine men fill a gap their club has nobody for: Loftus-Cheeky, Hoffmann-Hoff, Egan-Riley-Smiley, Salisoup, Teezy, Malinov-Sky-High, Chillman, Pablolo, O'Brain.
-- Names must match his sticker exactly and the role must suit his line, or tests/roster.lua says so.
do
	local WHERE = {
		["Not So Real Madrid"] = { LB = "Alvaro Carrierbag|Marc Cucurellaargh", CB = "Toni Rudeager|Dean Housein|Eder Militwo|Ibrahima Konotay|Raul Ascension", RB = "Fede Valverdish|Trent Alexander-Arnoldo|Denzel Dumbfries", LM = "Jude Bellringham", CM = "Bernardo Silvery|Eddie Camavingo|Aurelien Choo-Choo-Ameni", RM = "Arda Guller|Brahim Diaz-zle", LW = "Vinny Junior Junior|Rodrygoes", ST = "Kylian Mbappay|Endrick Endless|Carlos Espi-Ice", RW = "Yan Diomandy-Candy" },
		["Barcelonely"] = { LB = "Joao Cancello|Alejandro Bald-Eh", CB = "Pau Cubarsee|Eric Garlicia|Andreas Christmasen|Gerard Martian", RB = "Jules Countdee|Xavi Espartacus", CM = "Gavvy|Fermin Lopes|Rodri-Go-Go|Pedri-Gree|Frenkie de Jongle|Marc Bernoodle", LW = "Anthony Gordonzola|Dani Olmolly|Raphinhaha", ST = "Gabriel Jesters", RW = "Karim Adeyummy|Lamine Yummyal|Roony Barghjelly" },
		["Manchester Untied"] = { LB = "Luke Pshaw|Patrick Dork-Goo", CB = "Leny Yo-Yo-Ro|Harry McGuyver|Matthijs de Lightbulb|Lisandro Marteenez|Ayden Heavenly", RB = "Diogo Dolly|Noussair Mazraweee", CM = "Andrey Sandals|Youri Tealemons|Mason Mountain|Bruno Furnandes|Carlos Bale-Baa|Manuel Ugartea|Kobbie Mainooo", LW = "Matheus Cuna-Matata|Marcus Rashfjord", ST = "Benjamin Sesh-Ko|Joshua Zirkzeebra", RW = "Bryan Mbeehive|Amad Dial-O" },
		["Liverpuddle"] = { LB = "Milos Kerkfez|Kostas Tsimikiss", CB = "Joe Gnomez|Ronald Arrowjo|Jeremy Jackknife|Virgil van Dyke|Giovanni Leonio", RB = "Jeremie Frimpong-Pong|Conor Bradbury", LM = "Victor Munchoz", CM = "Trey Nyomi|Dominik Sobbyslai|Florian Wurtz|Alexis Mac Alistair|Ryan Gravyboat", LW = "Cody Gakpoo|Rio Ngumoola", ST = "Alex Ice-ak|Hugo Ekitickle", RW = "Bradley Barcoala" },
		["Arsenull"] = { LB = "Ricky Cauliflori|Piero Hinca-Pie", CB = "Ezri Conker|Big Gabi Magaloads|William Salibaba|Cristhian Mosquito", RB = "Jurrien Timberrr|Ben Whitewash", CM = "Mikel Merinwo|Bruno Gimme-Raes|Martin Odegood|Declan Rice Pudding|Martin Zubimenu|Eberechi Easy|Myles Lewis-Skelly-Telly", LW = "Christos Tzoliss", ST = "Chris Sole-Is|Kai Havefuns|Viktor Gyokerrrs", RW = "Noni Maddukey|Bukayo Snacka" },
		["Chelsea Buns"] = { LB = "Pep Chavaroni|Jorrel Hatto", CB = "Josh Achoompong|Levi Colwool|Wesley Fofanana|Benoit Badiashield|Maxence La-Croissant", RB = "Marco Palestrami|Reece Jams|Malo Gusty", CM = "Moises Kayceedo|Romeo Lavvy|Cole Palmtree|Jordan Hendersnooze", LW = "Morgan Rogerthat|Jamie Kittens", ST = "Danny Wellbake|Joao Pedrooo|Liam Delapse|Marc Gweeoo", RW = "Pedro Netto|Estevao Estevowow" },
		["Spurz"] = { LB = "Andy Robber-Son|Destiny Udogee", CB = "Jan Paul van Heckle|Marcos Seneezy|Micky van de Vroom|Kevin Danzo|Ben Davies-Gravy|Tosin Toastin", RB = "Pedro Porrage", CM = "Sandro Toenaili|James Madsun|Rodrigo Bentancurd|Xavi Simmons|Conor Gallaghurr|Lucas Bergvalley|Archie Grayvy|Dejan Kulusevskeee|Pape Sarrnie|Mateus Fern-Handies", RM = "Mohammed Kudos", LW = "Omar Marmoose|Mathys Tellytubby|Wilson Oddbod", ST = "Dom Solankey|Richarlisong|Mykhailo Mud-Rick", RW = "Mo Kuddles|Savinho-Savoury" },
		["Bayern Munchies"] = { LB = "Nathaniel Brownie|Alphonso Daffies", CB = "Kim Min-Jam|Jonathan Tahdah|Dayot Upamecanoe|Hiroki Itowel", RB = "Josip Stanislick|Sacha Boo-Ey", CM = "Tom Biscuit|Aleks Pavlova|Joshua Kimmichiwawa|Jamal Musi-Ala|Konrad Lime-Er|Ismael Sigh-Bari", RM = "Lenny Karl-Karl", LW = "Luis Dizzy|Serge Gnabbery", ST = "Noah Codjo-Eh|Harry Kaneine", RW = "Michael Olisay" },
		["Paris Saint-Germaine"] = { LB = "Nuno Mendeeze|Lucas Dig-Neigh", CB = "Lucas Hernandeez|Marquinhoops|Willian Poncho|Illia Zabaarny|Lucas Beraldoh", RB = "Achraf Hakeemee", CM = "Vitamina|Warren Zaire-Memory|Dro Fernandough|Joao Neevees|Fabian Ruiz-otto|Senny Mayoolu|Maghnes Aklioosh", LW = "Quentin Njam-Toe|Mika Gods|Khvicha Kvaratskelly", ST = "Ferran Torrent|Ousmane Dembelly", RW = "Desire Doo-Wey|Ibrahim Mbye-Bye" },
		["Juventusk"] = { LB = "Juan Cabaal", CB = "Pierre Kaloo-Loo|Gleison Breeze|Jhon Lucumber|Federico Gatty|Lloyd Kelly-Belly", LM = "Andrea Cambiasco", CM = "Francisco Concession|Weston McKennut|Teun Koopmanners|Manuel Locatello|Khephren Thuram-Bam|Douglas Luiza", RM = "Zeki Chellick", LW = "Kerim Alajbanana|Kenan Yildizzy|Nicolas Gonzo", ST = "Nick Woltemaid|Randal Kolo Mooani", RW = "Edon Zhegrovy" },
		["Ajacks"] = { LB = "Jorthy Rosie|Owen Wijndaal", CB = "Aaron Bowlman|Youri Bass|Ko Itakurly|Josip Sootalo|Daley Blindfold", RB = "Anton Gooey", CM = "Davy Klassic|Sofyan Amrabbit|Julian Brand-New|Yves Bissoomba|Youri Regeer-Cheer", LW = "Oscar Gluck", ST = "Tolu Arrowcod|Kasper Dolberger|Marcos Leonardough", RW = "Rayane Bouncida|Steven Berghuice|Viktor Tsygankoff" },
		["Celtick"] = { CB = "Cam Carter-Vicars|Auston Trustee|Liam Fishscales", RB = "Alistair Johnstone-Wall|Anthony Ralstone", LM = "Kieran Tierknee", CM = "Mika Bower|Callum McGrigger|Luke McCow|Reo Hatatea|Arne Engels-Bangles|Paulo Bernardough|Alex Oxlade-Chamberpot", RM = "Colby Doughnut-Van|James Forrest-Gump", LW = "Camilo Durian|Jota-Rota", ST = "Kasper Hogg", RW = "Benji Nighgreen|Yang Hyun-Jumpy" },
		["Rangerz"] = { LB = "James Pen-n-Rice", CB = "Dujon Shilling|Manny Fernando|John Sooty", RB = "Ollie Mak-a-Cuppa|Ross McCrory-Story", LM = "Djeidi Gaspama", CM = "Dan Kneel|Nico Rasher|Connor Barronet|Nedim Bajrammy|Thelo Aasgarden", RM = "Kim Mint-Sauce", LW = "Kim Min-Sue", ST = "Ryan Nadir|Kevin Kelpie|Lawrence Shankletons|Youssef Chermity|Bojan Miovskeeee" },
		["Manchester Kitty"] = { LB = "Rayan Ait-Nooree|Nico O'Really", CB = "Abdu Khusanoff|Josko Gvardiolly|Ruben Dice|Marc Gueh-Hey|Vitor Raise", RB = "Rico Louis", CM = "Ayyoub Bounce-Addi|Enzo Furnace|Elliot Anderthon|Mateo Kovacic-Kovacic|Nico Gonzaleez|Phil Fodder|Matheus Nunez-Bunez|Allan Eel-Ias", RM = "Rayan Cherkee", LW = "Jeremy Dokuu|Jeremy Mango-a", ST = "Erling Haalandslide", RW = "Antoine Semenyeah" },
		["Newcastle Unitea"] = { LB = "Lewis Hallway", CB = "Malick Thiaw-Some|Dan Burnt|Sven Botmanmouse|Fabian Schaar-Car", RB = "Amar Dedicated|Tino Livramentoast", CM = "Lewis Smiley|Joe Willrock|Sean Stew-Er|Joelinton-Ton|Jacob Ramseysey", LW = "Harvey Barnyard", ST = "Will Osulalala|Yoane Whizza|Matias Fernandez-Pardon", RW = "Jacob Murphish|Anthony Elongo" },
		["Aston Vanilla"] = { LB = "Ian Mattress", CB = "Victor Lindeloaf|Pau Towers|Taylor Harwood-Belly|Tyrone Mangoes", RB = "Matty Cashback|Aaron Wan-Bissaker", LM = "Emi Buendidyeah", CM = "Boubacar Camera|Joao Gnomes|Johan Manzambini|Amadou Onana-Banana|Leon Goretzkup|Ross Barkleaf|Lamare Bogardener", RM = "John McGrin", LW = "Nico Jacksnack|Alejandro Garnachos", ST = "Ollie Watkinsons|Tammy Abrahamburger", RW = "Alyssun|Leon Bailey-Wailey" },
		["Athletic-ish Madrid"] = { LB = "Alex Grim-Aldo|Matteo Ruggeri-Rugrat", CB = "Cuti Roamero|David Hanko-Panko|Jose Maria Gimenezzz|Robin Le Normandy|Marc Pubilly", RB = "Marcos Lorry", LM = "Alex Bayena", CM = "Johnny Cardboard-O|Cokey|Pablo Burritos|Koke-Cola|Morten Hjulmanly|Thomas Lemarz", RM = "Giuliano Simmer-Own", ST = "Jonathan Daveed|Julian Alvarezzz|Alexander Sorloth-Sloth|Ademola Lookyman", RW = "Lee Kang-Grin" },
		["Inter Milamb"] = { LB = "Carlos Augusto-Gusto", CB = "Benji Pavement|John Stonewall|Manny Akanjee|Alessandro Bastoneee|Yann Bisseckles", RB = "Djed Spencer", LM = "Fede Dimarkers", CM = "Andy Dee-Oof|Nico Barrel-A|Aleks Stanko|Petar Sooch|Hakan Calhanoglue|Henrikh Mkhitarianne|Piotr Zielinski-Ski|Curtis Jonesy", ST = "Pio Espresso|Lautaro Martinizzle|Marcus Thurambo|Ange-Yoan Bonnie" },
		["AC Milan-Ese"] = { LB = "Pervis Estupinyan|Davide Bartesaggy", CB = "Mario Gilla|Koni De Summer|Strah Pavlovski|Fik Tomorrow-I|Matteo Gabba-Gabba", LM = "Omari Hutch", CM = "Yunus Moo-Sah|Luka Mod-Trick|Adrien Rabbit-O|Samuele Rickety|Ardon Jashari-Safari", RM = "Ruben Loftus-Cheeky", LW = "Rafael Leeyao", ST = "Goncalo Ramen|Christopher Nkunkee|Santiago Gimme-Nez", RW = "Christian Puddlesic|Diego More-Eira|Alexis Shakers|Samuel Chukwueasy" },
		["Nappoli"] = { LB = "Mati Oliver-Twist|Leonardo Spinachola", CB = "Amir Ramen-I|Sam Bucket-Ma|Alessandro Good-Morning|Rafa Marina", RB = "Gio Di Lorry", CM = "Kev De Brownie|Billy Gilmore-Please|Scott McTomato|Stanislav Lobsterka|Frank Anguissauce|Jens Cajoost", LW = "Noa Long|David Neresy", ST = "Giovaney|Rasmus Hoyland|Lorenzo Lucky", RW = "Matteo Politanoodle|Cyril Ngonga" },
		["Borussia Dortmunch"] = { LB = "Daniel Svenssen", CB = "Joane Gadget|Waldo Anton|Nico Snotterbeck|Ramy Bensebainee", LM = "Ethan Nwanerri", CM = "Jobe Bellringham|Joey Veerwolf|Felix Mecha|Marcel Sabitzerz|Emre Cannon|Carney Chukwuemekaboom", RM = "Max Byre|Julian Ryebread", ST = "Serhou Grassy|Fabio Salsa|Maximilian Beer-Ear|Samuele Inacio-Ratio" },
		["Benficka"] = { LB = "Sammy Dahl-Ing", CB = "Alessandro Circus|Clem Lengthy|Tomas Araujoke|Joshua Wynder-Windy", RB = "Alex Bah-Humbug", CM = "Joao Pal-Inha|Fred Oars-Ness|Claudio Echo-Very|Richard Rios-Rios|Enzo Barrenechea-Chair|Leandro Barrelo|Heorhiy Sudakoff", LW = "Andreas Shell-Der-Up|Bruma-Puma|Jakub Kaminski-Ski", ST = "Vangelis Pav-Lid", RW = "Gianluca Presto|Dodi Lukebakery|Franjo Ivanovitch" },
		["FC Portly"] = { LB = "Chris Smallsling|Zaidu Sanoozy|Francisco Mourer", CB = "Jakub Kiwi-Or|Jan Bednarmarket", RB = "Martim Fern-Gully", LM = "Rodrigo Mora-More", CM = "Alan Varella|Victor Froholdtt|Gabri Veigan|Stephen Eustaquiet", LW = "Borja Sainzbury", ST = "Samu Aghehowow|Deniz Gully", RW = "Pepe-Pepper|William Gombs" },
		["Sporting Lisbonk"] = { LB = "Nuno Santos-Claus", CB = "Goncalo Inacrio|Zeno De-Bass|Eduardo Quaresmile", RB = "Ivan Fresh-Neda", LM = "Maximiliano Araujolly|Pedro Goncalves-Gonks", CM = "Giorgi Kochorashvili-Willy|Daniel Braganza|Joao Simoes-Shoes", RM = "Geny Catamoo", LW = "Luis Guilherme-Wilhelm", ST = "Luis Suarez-Sauce|Fotis Ioannidiss", RW = "Nestory Irun-Kunda" },
		["Bayer Leverkookin"] = { CB = "Edmond Tapsobaa|Jarell Quanshah|Loic Bad-Eh", RB = "Lucas Vazquezzz|Arthur-Martha", LM = "Malik Tillmann-Tillman", CM = "Robert Andrichy|Aleix Garcia-Gravy|Ibrahim Mazza", RM = "Jonas Hoffmann-Hoff", LW = "Martin Terrierr|Eliesse Ben Seghiraffe", ST = "Patrik Schickken|Christian Kofany", RW = "Nathan Telly" },
		["RB Leapzig"] = { LB = "David Rauml", CB = "Castello Lookeba|Willi Orbanana|El Chadaille Bitshi-Baba", RB = "Ridle Baku-Baku", LM = "Antonio Nooosa", CM = "Nicolas Seiweld|Christoph Baumgardener|Assan Ouedraogo-Go|Arthur Vermeer-Ear", LW = "Tidiam Gomiss", ST = "Conrad Harder-Better", RW = "Johan Bakayokay" },
		["Olympique Marshmallow"] = { LB = "Emerson Palmtop", CB = "Leonardo Balerdy|Nayef Aguardd|Derek Cornelious", RB = "CJ Egan-Riley-Smiley", LM = "Amine Hareet", CM = "Pierre-Emile Hojbjerg-Burger|Geoffrey Kondogbiya|Angel Gomeezy", LW = "Igor Paixaow", ST = "Amine Gouirish|Neal Maupayday", RW = "Timothy Wee-Ah" },
		["AS Monocle"] = { LB = "Mohammed Salisoup", CB = "Thilo Kehrful|Eric Dire|Jordan Teezy", RB = "Vanderzoom", LM = "Takumi Minamino-Dino", CM = "Denis Zakaria-Pakaria|Lamine Camaro|Aleksandr Golovinegar|Mamadou Coolibaly", LW = "Ansu Fatigue", ST = "Folarin Baloon|Mika Bierroth" },
		["AS Romer"] = { LB = "Wesleydale|Angelinyo", CB = "Evan N'Dickka|Gianluca Mancheeni|Mario Hermosaurus", RB = "Nahuel Molinaa", CM = "Bryan Cristantay|Manu Koneee|Lorenzo Pellegrinio|Neil El Aynaoui-Ow-Wee|Niccolo Pisillly", ST = "Paulo Dyballa|Matias Soul-Eh|Donyell Malentine" },
		["Atalantis"] = { CB = "Isak Hee-En|Odilon Kossoonu|Giorgio Scalvinny|Sead Kolasinachos", RB = "Raoul Bellanovaaa|Davide Zappacoaster", LM = "Nicola Zalewsky", CM = "Ederson-Not-The-Keeper|Marten de Roonie|Mario Pasalic-Garlic", RM = "Franck Kessiey", ST = "Charles De Kettle-Air|Gianluca Scamaccaroni|Nikola Krstovic-Crispy|Giacomo Raspberrydori" },
		["PSV Eindhoovering"] = { LB = "Mauro Juniorette", CB = "Ryan Flamingo-Bingo|Yarek Gassy-Rowski|Armando Obispoon", RB = "Sergino Desst", CM = "Jerdy Schouten-Shouter|Guus Tilly|Paul Wanner-Wanna|Joel van den Burger", LW = "Ivan Perisicle|Couhaib Driooech|Ruben van Bummel", ST = "Ricardo Pepper", RW = "Dennis Mango" },
		["Feyenoodle"] = { LB = "Gijs Smallville", CB = "Thomas Beelines|Jeremiah St Justin|Anel Ahmedhodzicks", RB = "Jordan Lotombola|Mats Deal", CM = "Jakub Modder|Luciano Valentine|Oussama Targhalleen|Luka Ivanusec-Gusset", LW = "Reiss Nelsony", ST = "Ayase Ueda-Weeda|Casper Tengsteady|Shaqueel van Pursey", RW = "Anis Hadj Moose-Ah" },
		["Galatasorry"] = { LB = "Ismail Jakobbs", CB = "Davinson Sanchezz|Abdulkerim Bardakchi|Victor Nelsonn|Kaan Ayhanna", RB = "Wilfried Singoo", CM = "Ilkay Gundogone|Lucas Torreirra|Gabriel Sarah|Mario Lemonade-Ina", LW = "Baris Alper Yilmazing", ST = "Victor Osimhenhouse", RW = "Leroy Sanay|Yunus Akgoon|Roland Sallaiy" },
		["Fenerbatchy"] = { LB = "Archie Brownson", CB = "Milan Skriniarrr|Nathan Achay|Jayden Oosterwoldy|Caglar Soyuncoo", RB = "Nelson Semedough", CM = "N'Golo Can-Tay|Matteo Guendouzzy|Marco Asensiol|Ismail Yuksekk", RM = "Irfan Can Kahvey", LW = "Kerem Akturkoglue", ST = "Romelu Lukakookoo|Vedat Muriqui", RW = "Dorgeles Nenny" },
		["Villa-Real-Ish"] = { LB = "Sergi Cardonut", CB = "Renato Vegan|Juan Foythful|Logan Coastie", RB = "Santiago Mourinyo|Alex Freeman-Freebie", LM = "Alberto Moleero", CM = "Pape Gueye-Guy|Santi Comesanya", RM = "Nathan Saleeba", ST = "Ayoze Perezzz|Gerard Morenough|Georges Mikautadzzz", RW = "Nico Pepey|Tajon Buchanana" },
		["Real Bettis"] = { LB = "Junior Firpoo", CB = "Diego Llorentoast|Natan-Natan|Marc Bar-Tra-La|Valentin Gomes-Away", RB = "Hector Bellarin", CM = "Isco-Disco|Giovani Lo Cello|Dani Ceballoons|Marc Rocka|Pablo Fornalls", LW = "Abde Ezzalzooly", ST = "Cucho Hernandough|Troy Parrot", RW = "Antony-Pony" },
		["Brighton & Hove Albino"] = { LB = "Maxim De Cooper", CB = "Lewis Dunkin|Luka Vuskovicked|Pascal Struik-It|Olivier Bosscaglia", RB = "Ferdi Kadioglue", LM = "Kaoru Mitomayo", CM = "Pascal Grossly|Jack Hinshellwood|Matt O'Rileyley|Yasin Ayarrrr", RM = "Mats Wieffer-Waffle", ST = "Georginio Rotter|Evan Fergusoon", RW = "Yankuba Mint-Eh" },
		["Crystal Pal-Ace"] = { LB = "Tyrick Mitchelin|Ben Chillwell", CB = "Chris Richardz|Axel Disassy|Jaydee Canvas", RB = "Daniel Munyoz", LM = "Yeremy Pinot", CM = "Adam Wharfton|Quinten Timbers|Daichi Kamadamada|Will Hughes-Bughes", ST = "Jean-Philippe Mattetta|Jorgen Strand Larsenal|Eddie Nketiahh", RW = "Ismaila Sarrdine" },
		["Nottingham Forgot"] = { LB = "Neco Williamsburg", CB = "Murillo-Grillo|Nikola Milenkovic-Kovich|Ousmane Diomandey|Morato-Potato", RB = "Ola Ainaa", LM = "Nicolas Dominguezzz", CM = "Morgan Gibbs-White-Light|Ibrahim Sangarry|Xaver Schlagger|Ryan Yatesy", RM = "James McAtee-Hee", LW = "Callum Hudson-Oddly|Dan Ndoyey", ST = "Chris Woodpecker|Igor J-Bus|Arnaud Kalimuendough" },
		["Evertoffee"] = { LB = "Vitaliy Mykolenkoko", CB = "Jarrad Branthwaitey|James Tarkowskeee|Michael Keano", RB = "Nathan Patterbum|Jake O'Brine", LM = "Jack Grealishious", CM = "Kiernan Dewy-Hall|James Garnish|Christian Norgaardian|Carlos Alcarazz|Tim Iroegbunammy", LW = "Iliman Ndiyay", ST = "Beto-Gecko|Thierno Barrie", RW = "Brennan Johnsong|Tyler Dibbling" },
		["Bournemouse"] = { LB = "Adrien Truffle|Julio Solar", CB = "Antonio Silvertop|James Hilly|Bafode Diakitey", RB = "Adam Smithers", LM = "Marcus Tavernnier", CM = "Alex Scot-Free|Tyler Addams|Lewis Cookies|Ryan Christieee", RM = "David Brookes-Crooks", LW = "Justin Kluiverted|Amine Addly", ST = "Evanilsong", RW = "Ben Gannon-Dook|Rayan-Rayon" },
		["Inter Miaowmi"] = { LB = "Sergio Reggie-Lion", CB = "Maximiliano Falcon|Gonzalo Lu-Jam", RB = "Ian Frayed", CM = "Case-Me-Row|Rodrigo De Pole|Telasco Seagull-via|Yannick Bright-Spark|Matias Galaxy-a", LW = "German Butter-Ame", ST = "Lionel Messy|Luis Swarez", RW = "Tadeo All-Endy|Mateo Silver-Etti" },
		["Al Gnasher"] = { LB = "Nawaf Bush-All", CB = "Inigo Martinezzz|Mohamed Simma-Down|Abdulelah Al-Amaze", RB = "Sultan Al-Grannam", CM = "Samu Coaster|Abdullah Al-Kaboom|Ali Al-Hasty|Sami Al-Ninja", RM = "Ayman Ya-Hiya", LW = "Sadio Many", ST = "Cristiano Ronaldough|Joao Felix-the-Cat|Abdullah Al-Handstand|Haroune Ka-Mara", RW = "Kingsley Coma-On" },
		["Al Hilarious"] = { LB = "Theo Hernan-Dazzle", CB = "Kalidou Cool-ibaly|Yusuf Ak-Chick-Chick|Hassan Al-Tambourine|Ali La-Jammy", RB = "Hamad Al-Yammy", LM = "Saimon Boo-Abre", CM = "Ruben Nevers|Sergej Milky-Savic|Mohamed Can-Know|Nasser Al-Dossy", LW = "Gabriel Marty-Jelly|Salem Al-Dazzler|Nawaf Al-Haba-Shy", ST = "Kader Mighty", RW = "Crysencio Summerfun" },
		["Al Itty-Bitty"] = { LB = "Hassan Ka-Dash", CB = "Jan-Carlo Simmick|Saad Al-Moose-a|Ahmed Shar-A-Hilly|Danilo Pear-Era", RB = "Ahmed Al-Jelly-Dan", LM = "Marwan Al-Safari", CM = "Houssem Ah-Wow|Gini Wijnall-Done|Dion Loopy|Mahamadou Dum-Bee-A", LW = "Steven Berg-Win", ST = "Youssef En-Nessie|Saleh Al-Cheery|George Ilen-I-Kena", RW = "Roger Fern-Andes" },
		["Al Ahoy-li"] = { LB = "Zakaria How-Sawi", CB = "Roger I-Bannez|Merih Demi-Rail|Abubacarr Kin-Tea", RB = "Ali Maj-Rashy", LM = "Matheus Gon-Salvage", CM = "Ibrahima Dee-Aby|Valentin Tango-Ana|Eduard Spurts-Yan|Ziyad Al-Johnny", LW = "Galen-Oh-No", ST = "Ivan Tonic|Firas Al-Bury-Can|Abdullah Radish", RW = "Francisco Trinket" },
		["Al Quesadilla"] = { LB = "Yasser Al-Shiny|Ali Badra Dee-A-Bat", CB = "Nacho Cheese|Gaston Al-Vary", RB = "Mohammed Abu Al-Shimmy", LM = "Christopher Bonsu Baa-Baa|Turki Al-Hammer", CM = "Tijjani Rainders|Julian Wiggle|Musab Al-Jewel", RM = "Nahitan Nandy", ST = "Julian Keen-Ones|Mateo Retty-Spaghetti|Mahamadou San-Gary|Abdullah Al-Sail-Em" },
		["Trabzonsprout"] = { CB = "Stefan Savvy|Chibuike Nwhy-Woo|Cenk Oz-Car", RB = "Wagner Pinata", LM = "Ernest Moochy", CM = "Fab-inho|Okay Yokay|Benjamin Boo-Shoo|Batista Mendy-Mend|Ozan Toucan", RM = "Ruslan Malinov-Sky-High", ST = "Paul On-A-Shoe|Franculino-Bambino|Umut Neigh-Ear", RW = "Mo Salad" },
		["Beshiktickles"] = { LB = "Ridvan Yil-Mazes", CB = "Emmanuel Agba-Doo|Tiago Jalopy", RB = "Amir Mur-Willow|Taylan Bull-Ut", LM = "Junior Ola-Titan", CM = "Orkun Cocoa-Choo|Wilfred Nditty|Salih Oz-Can|Fabio Mirretty", RM = "Vaclav Cherry", LW = "Leandro Toss-It", ST = "Dusan Vlaho-Wow|Oh Hyeon-Goal|Semih Kilic-Choy", RW = "Milot Radish-Ica" },
		["Los Angelfish FC"] = { LB = "Ryan Hollering-Head", CB = "Aaron Longer|Ryan Porridge-Us|Eddie Se-Cure-A|Nkosi Ta-Fairy", RB = "Sergi Palen-See-Ya", CM = "Timothy Till-Man|Mark Del-Gadget|Mathieu Shine-Air", LW = "Denis Boing-Anga", ST = "Son Heung-Mint|Jeremy Ebo-Bounce", RW = "David Martinez-Breeze|Jacob Shuffle-Burg" },
		["Chicago Fire Engines"] = { LB = "Andrew Gut-Feeling", CB = "Jack Elli-Oops|Andreas Hunch-Olsen|Mbekezeli Mbo-Crazy", RB = "Leonardo Bar-Rosy", LM = "Anzor Mek-Vabby", CM = "Anton Sale-Tros|Robin Lodd-Ga|Mauricio Pineapple-da", RM = "Andre Franco-Phone", LW = "Jonathan Bam-Bam", ST = "Robert Lewan-goal-ski|Johan Gomes-Home", RW = "Philip Zinker-Bagel" },
		["Orlando Silly SC"] = { LB = "Adrian Marine", CB = "Robin Jam-Sson|David Break-A-Low", RB = "Griffin Dorsey-Horsey", CM = "Luis Ottawa-vio|Braian O-Jeda-Knight|Martin O-Jelly|Wilder Cart-Again-A|Eduard A-Two-Esta", LW = "Ivan Angle-O|Tyrese Spicy|Tiago-Go", ST = "Antoine Greasemann", RW = "Marco Pasta-lic" },
		["Vancouver Nightcaps"] = { LB = "Sam Adeku-Bee", CB = "Mathias La-Border|Ranko Vessel-Inovic|Tristan Black-Mon", RB = "Edier O-Camping", LM = "Ryan Gold", CM = "Ralph Prism-O|Andres Cubes|Oliver La-Razz", RM = "Jeevan Bad-Wall", LW = "Yadaly Diaby-Baby", ST = "Thomas Muddler|Brian White-Out|Cheikh Sab-Ally", RW = "Emmanuel Sabby" },
		["West Ham Sandwich"] = { LB = "Max Chillman", CB = "Jean-Clair To-Dibble|Konstantinos Mavro-Panda", RB = "Kyle Walkie-Talkie", CM = "Tomas Sew-Check|Edson Al-Fairy-ez|James Ward-Prowl|Freddie Pots-n-Pans|Soungoutou Mega-Saw|Mohamadou Can-Tea", LW = "Pablo Pablolo", ST = "Taty Castle-Llanos|Niclas Full-Mug", RW = "Jarrod Bowl-en" },
		["Fullhamster"] = { LB = "Antonee Robin-Son", CB = "Calvin Bass-Ey|Joachim Anders-Hen|Jorge Quencha", RB = "Kenny Tea-Tay|Timothy Cast-Again", LM = "Alex I-Wobbly", CM = "Harrison Read-a-Book|Sander Bergie|Emile Smith-Row-Row|Tom Cairn-Knee|Hugo Lars-Song|Shea Charles-ton", LW = "Kevin Kevin|Ryan Sesse-Gone", ST = "Rodrigo Moon-Eez", RW = "Oscar Bobble" },
		["Breadford"] = { LB = "Rico Hen-Ree|El Hadji Malick Di-Oof", CB = "Sepp van den Iceberg|Nathan Collie-Dog|Kristoffer A-Jar", RB = "Aaron Hiccupy|Michael Kayo-Day", CM = "Yehor Yarmo-Luck|Mathias Gents-Sen|Vitaly Jan-Belt|Mikkel Dams-Guard|Fabio Car-Valley|Antoni Mi-Lambo", LW = "Kevin Shade-y", ST = "Igor Thi-Argo|Callum Will-Sun", RW = "Dango Water-Ra" },
		["Thunderland"] = { LB = "Reinildo-Rain", CB = "Daniel Ballad|Omar Alder-Tree|Luke O'Onion", RB = "Nordi Moo-Kiele|Trai Humm|Thomas Moon-Yay", CM = "Granit Shaka-Laka|Noah Safari-Ki|Habib Dee-Arra|Enzo Le Fairy|Chris Riggle", LW = "Romaine Mumble|Malick Fo-Fun-A", ST = "Brian Brobbly|Wilson Is-A-Door", RW = "Chemsdine Tall-Bee" },
		["Leeks United"] = { LB = "Gabriel Good-Munchson", CB = "Joe Rodeo|Jaka Bi-Jolly|Nico Elve-Dee", RB = "Jayden Boggle|James Just-In-Time", CM = "Ethan Am-Paddle|Sean Long-Stuff|Ao Tan-Acre|Anton Stash|Ilia Gruel", RM = "Brenden Air-On-Son|Daniel James-Jam|Harry Wilson-Whistle", LW = "Noah Okay-For", ST = "Dominic Calvert-Lemon|Lukas N-Mechanic" },
		["Eintracht Frankfurters"] = { LB = "Keita Ko-Sushi", CB = "Robin Cook|Lilian Brass-Ear|Otavio Octopus|Nnamdi Collie-Flower", RB = "Elias Boom", LM = "Fares Chai-Bee", CM = "Oscar Holiday-Lund|Raphael On-Yeti-Ka|Mario Gotcha", RM = "Ritsu Do-Ann", LW = "Ansgar Knock-Off", ST = "Jonathan Bur-Kart|Can Uzoom|Younes Ebb-Tide", RW = "Ayoube A-Mime-Ouni" },
		["VfB Stuttgrrr"] = { LB = "Max Middle-Stadium", CB = "Ameen Al-Duckhill|Ramon Hen-Tricks|Jeff Sha-Bot|Finn Jelly-Tsch|Dan-Axel Zaga-Doo", RB = "Leonidas Stair-Geo", LM = "Chris Fury-Ich", CM = "Angelo Stiller-Chiller|Atakan Kara-Zoom|Nikolas Nar-Tea|Bilal El Canoe-ss", LW = "Tiago Tomato", ST = "Deniz Un-Dove|Ermedin Demi-Robot", RW = "Jamie Levelling" },
		["Real Socks-iedad"] = { LB = "Aihen Moon-Yoz", CB = "Igor Zubel-Dee|Jon Martin-Marching", RB = "Jon Aram-Burrow|Alvaro Odrio-Cola", LM = "Sergio Go-Mez", CM = "Benat Turret-Entes|Carlos Sole-Lair|Luka Sue-Chick|Jon Gorro-Cat-Egg|Yangel Hair-Era", LW = "Ander Barren-Teacher|Goncalo Gweedes", ST = "Mikel Oyster-Zabal|Orri Oscars-Son", RW = "Take Kubo-Cube" },
		["Athletic Bilbow"] = { LB = "Yuri Berry-Cheesy", CB = "Aymeric La-Porter|Yeray Hooray|Aitor Pa-Raydes", RB = "Dani Vivid", CM = "Benat Pra-Dough|Inigo Gala-Rita|Mikel Jaure-Gizzard|Oihan Sun-Set|Alejandro Lego", LW = "Nico Willy-Wonka", ST = "Gorka Guru-Zeta|Maroan Sandy", RW = "Alex Bear-En-Guer|Inaki Will-I-Ams" },
		["Lazy-o"] = { LB = "Luca Pellegrinny|Nuno Ta-Vary|Diogo Light", CB = "Danilho Doo-Key|Oliver Prov-Guard", RB = "Adam Marooshy", CM = "Nicolo Rove-Ella|Davide Fratty|Kenneth Tailor|Fisayo Dele-Bash|Reda Bella-Hyena|Danilo Cat-Aldi", LW = "Mattia Zac-Cagney", ST = "Albert Gud-Moonson|Andrea Pina-Mountie|Tijjani Nose-Lin", RW = "Gustav Ice-Axe-Sen|Matteo Cancel-Leery" },
		["Como Komodo"] = { LB = "Alex Valley", CB = "Jacobo Ram-On|Marc-Oliver Kempfire|Trevoh Chalo-Bah", RB = "Ivan Small-Chick|Yan Coat-O", CM = "Maximo Pe-Roney|Maxence Cake-Ret|Lucas Da Kooner|Nico Pizzazz|Martin Batter-Inna", LW = "Assane Dee-Ow", ST = "Moise Keen-Bean|Anastasios Dove-Ikas", RW = "Jayden Add-Eye" },
		["Fiorentiny"] = { LB = "Fabiano Paris-Eee", CB = "Marin Pong-Ratchet|Luca Rainy-Eri|Radu Dragoon", RB = "Dodo-Bird|Alex Him-Enez", CM = "Rolando Mandra-Gorilla|Nicolo Fajita-Oli|Arthur Atta-Boy|Cher Nd-Hour|Marco Bresh-Ianini", LW = "Alieu N-Gee", ST = "Mateo Pelle-Greeno", RW = "Franco Mast-A-Tuna" },
		["Olympique Lie-On"] = { LB = "Nicolas Tagliatelle|Abner-Cadabra", CB = "Moussa Nia-Karate|Duje Ca-Letter-Car|Clinton Mat-Ah|Ruben Clue-Vert", RB = "Ainsley Mainland-Miles", CM = "Corentin Toll-Lizzo|Tanner Tess-Man|Tyler More-Ton|Pavel Sulk|Khalis Merry|Mads Bid-Strap", LW = "Julien Duran-Ville", ST = "Lois Open-Door", RW = "Ernest New-Arma" },
		["Woolves"] = { LB = "Hugo Buen-Oh", CB = "Yerson Mos-Kayra|Toti Tooty|Ladislav Cray-Chee", RB = "Kieran Tripper|Jackson Cha-Cha-Wah", LM = "Jean-Ricner Bell-Guard", CM = "Marshall Money-Tsi|Andre Andre-Ah|Tommy Doily", RM = "Fer Lop-Ears", LW = "Bertrand Tra-Oreo", ST = "Raul Him-Menez|Adam Arm-Strong-Arm", RW = "Rodrigo Go-Mess" },
		["Burntley"] = { LB = "Lucas Pliers", CB = "Hjalmar Eggdal|Max Alley-Cat", RB = "Connor Robots|Oliver Sunny", CM = "Josh Cullender|Hanni-Ball Mejbreeze|Aaron Ram-Sheep|Josh Lorry-Ant", LW = "Largie Ramen-Zani|Jacob Brown Larson|Jaydon Bun-Ell", ST = "Zeki Am-Donut|Armando Brolly", RW = "Jamie Party" },
		["Mouthampton"] = { LB = "Ryan Planning|Welly-Ington", CB = "Jack Steppingstones|Nathan Woodpecker|James Breeze", RB = "Mads Roar-Slev", LM = "Finn Azzzz", CM = "Flynn Downstairs|Caspar The-Jander|Kuryu Matsu-Key", RM = "Tom Fellas", LW = "Samuel Eddy-Dozy|Lewis Bobbin", ST = "Cyle Laughin'|Divin Mum-Bama" },
		["Middlesbroth"] = { LB = "Max Arf-Arf-Sten", CB = "Adilson Ma-Landa|Alfie Groans|Luke Ailing|George Edmund-Sunday", RB = "Callum Brit-Tin", LM = "Jeremy Salami-Ento", CM = "Aidan Morris-Dancer|Sebastian Bear-Halter|Rokas Puck-Stars|Connor Baron-Von", RM = "Riley McGreedy", ST = "Tommy Conveyor|David Strudel|Will Lamb-Shear" },
		["Birmingjam City"] = { LB = "Alex Coach-Train|Lee Bucket-Anan", CB = "Christoph Clarinet|Phil New-Man", RB = "Ethan Lairdy|Bright Sunny-Samuel", LM = "Demarai Grey-Day", CM = "Paik Seung-Hop|Tomoki Iwater|Marc Leopard", RM = "Carlos Vice-Tent|Patrick Rowboats", ST = "Jay Sandfield|Marvin Duck-Shh|August Prickly" },
		["Wrecksham"] = { LB = "Liberato Cactus", CB = "Callum Doyle-Oil|Conor Cuddly|Dominic Hi-Yam|Max Clue-Worth", LM = "Lewis O'Brain", CM = "Josh Windmill|George Tommy-Son|Ben Sheep|Oliver Wrathbone|Matty Jams", RM = "Ryan Barnyard", LW = "Nathan Broad-Bed", ST = "Kieffer Moor-Moor|Sam Smithereens" },
		["Norwitch City"] = { LB = "Kellen Fishfinger", CB = "Jose Cord-Over|Harry Starling|Ruairi McCornfield", RB = "Jack Spacey", CM = "Kenny McClean-Socks|Anis Ben Slime-Ane|Mirko Tropic|Pelle Mattress|Jacob Right-Left", LW = "Anthony Moose-Arba", ST = "Ante Crunch|Mathias Twistgarden", RW = "Andre Brook-Babble" },
		["Whatford"] = { LB = "Marc Bowla", CB = "Mattie Paddock|Kevin Kebab|Krepin Diet-Ta", RB = "Jeremy Nga-Kiwi", CM = "Edoardo Bovver|Hector Kipper-Annoy|Martin Pay-Zero|Edo Kay-Ember", RM = "Othmane Ma-Mamma", LW = "Rocco Water", ST = "Stephy Mavi-Diddy|Michail Ant-Tonio|Luca Cherry-Garden|Myron Boa-Doo" },
		["Smoke City"] = { LB = "Aaron Cress-Well|Eric Bow-Cat", CB = "Ben Will-Not|Ben Gibbon", RB = "Junior Champ-A-Dew", LM = "Bae Jun-Hoho", CM = "Ben Pear-Son|Tomas Rigor|Svante Jingle-Son", RM = "Jack McGlimmer|Million Man-Hoof", ST = "Robert Boze-Nick|Sam Gallop-Gher|Lamine Kiss-Ay" },
		["Queens Park Strangers"] = { CB = "Jimmy Dunnit|Ronnie Edwardrobe|Jake Clarke-Salt-Shaker|Liam Morris-Mint", RB = "Tariq Lamp-Tea|Kealey Adam's-Son", LM = "Koki Sight-Oh", CM = "Ilias Armchair|Glen Camera|Nicolas Madness", RM = "Harvey Veil", LW = "Paul Smithy", ST = "Richard Cone|Rumarn Barrel", RW = "Kwame Poke-You" },
		["Heart Of Midlotion"] = { LB = "Stephen King-Sleepy|Harry Mill-Ink", CB = "Craig Hallkettle|Stuart Find-It", RB = "Christian Borscht-Grevink", LM = "Blair Spittle|Calvin Mill-Er", CM = "Yan Dandy|Sander Kart-Tum", RM = "Tomas Bent-Magnet", ST = "Claudio Bragger|Pierre Laundry Kabore|Elton Ka-Bang-Oo|James Wilt-Son" },
		["Derby Countdown"] = { LB = "Craig Foresight", CB = "Matt Clerk|Dion Sandcastle|Sondre Long-Gas", RB = "Ryan Nyam-Bee", LM = "Sammie Smudge-Ics", CM = "Lewis Travel-Bus|Bobby Clarky|Kenzo Gold-Mine", RM = "Joe Award", ST = "Carlton Morris-Minor|Patrick Agye-Mango|Rhian Brew-Tea|Lars-Jorgen Salve-Sun" },
		["Bolt-On Wanderers"] = { LB = "Akin Fame-Woo", CB = "Eoin Toll-Bridge|Lewis Burnt|Chris Fourino", RB = "Gaizka Lazer-Zabal", LM = "Samuel Ice-Ling Junior", CM = "Josh Sheen|Xavier Simple-Simon|Ruben Rodri-Goose|Atsuki It-Oh|Ethan Ha-Ha-Hon", LW = "Thierry Gale-Force", ST = "Ryan Hardy-Har|Sam Dolby", RW = "Kyliane Ding-Dong" },
		["Hibernation"] = { LB = "Jordan Obi-Tea", CB = "Grant Handlebar|Rocky Bushy-Ree|Jack Ire-Dale|Marko Ivy-Zitch", LM = "Nicky Catkin", CM = "Jamie McGrass|Joe New-Well|Miguel Chai-Wow", RM = "Josh Mulligatawny", LW = "Rabbit Matondo", ST = "Thibault Kiddie|Nathan Low-Down", RW = "Martin Boil-Egg" },
		["Aber-Dabber-Deen"] = { CB = "Mats Know-Ester|Kristers Toe-Bears|Gavin Jolly|Jack Mill-Pond", RB = "Nicky Dev-Lime", LM = "Hicham Ma-Who", CM = "Stuart Leg-Strong|Connor Groan-An|Ante Pal-Of-Versa", RM = "Brad Lions", ST = "Kevin Nice-Bet|Ayoub Moo-Loo-Ah|Toyosi Oh-Lucy-Anya" },
		["Sheffield Wet Wednesday"] = { LB = "Max Low-Tide", CB = "Liam Super-Cooper|Di'Shon Saint-Bernard|Liam Palm-Tree", RB = "Yan Celery", LM = "Callum Splattery", CM = "Barry Banana|Billy Mitch-Bell", RM = "Sean Fuse-Wire", LW = "Louie Berry", ST = "Ali Al-Hummus|Jamal Low-Battery|Will Grain-Silo" },
		["Shamrock Roarers"] = { CB = "Lee Grace-Face|Pico Slopes|Daniel Clearly|Enda Steamers", LM = "Danny Mandarin", CM = "Jack Burn|Dylan Watts-Up|Matt Healthy|Gary O'Kneel", RM = "Danny Giant", ST = "Graham Burp|Aaron Greenbean|Rory Gaffer-Knee" },
	}
	for club, roles in pairs(WHERE) do
		for role, names in pairs(roles) do
			for name in string.gmatch(names, "[^|]+") do
				ROLE_OVERRIDES[club .. "|" .. name] = role
			end
		end
	end
end
Data.ROLE_OVERRIDES = ROLE_OVERRIDES -- (tests/roster.lua reads it)

function Data.parseFormation(text)
	local nums = {}
	for n in string.gmatch(tostring(text), "%d+") do
		table.insert(nums, tonumber(n))
	end
	if #nums < 3 then
		return nil
	end
	local def, fwd, mid = nums[1], nums[#nums], 0
	for i = 2, #nums - 1 do
		mid += nums[i]
	end
	if def + mid + fwd ~= 10 then
		return nil
	end
	return { DEF = def, MID = mid, FWD = fwd }
end

-- Which role each slot of a formation is, left to right in each line
local LINE_ROLES = {
	DEF = { [3] = { "CB", "CB", "CB" }, [4] = { "LB", "CB", "CB", "RB" }, [5] = { "LB", "CB", "CB", "CB", "RB" } },
	MID = { [2] = { "CM", "CM" }, [3] = { "CM", "CM", "CM" }, [4] = { "LM", "CM", "CM", "RM" }, [5] = { "LM", "CM", "CM", "CM", "RM" } },
	FWD = { [1] = { "ST" }, [2] = { "ST", "ST" }, [3] = { "LW", "ST", "RW" }, [4] = { "LW", "ST", "ST", "RW" } },
}
function Data.lineRoles(line, n)
	local t = LINE_ROLES[line] and LINE_ROLES[line][n]
	if t then
		return t
	end
	t = {}
	for i = 1, n do
		t[i] = Data.DEFAULT_ROLE[line]
	end
	return t
end

-- How well a player in role `natural` plays in role `playing` (1 = perfect)
function Data.roleFit(natural, playing)
	if natural == playing then
		return 1
	end
	if natural == "GK" or playing == "GK" then
		return Data.KEEPER_SWAP
	end
	if Data.NEIGHBOURS[natural] and Data.NEIGHBOURS[natural][playing] then
		return Data.NEIGHBOUR_ROLE
	end
	return Data.OUT_OF_POSITION
end

-- Formations (Data.FORMATIONS) with a slot for `role`, e.g. LM -> { "4-4-2", "4-5-1", ... }
function Data.formationsWith(role)
	local out = {}
	for _, f in ipairs(Data.FORMATIONS or {}) do
		local shape = Data.parseFormation(f)
		if shape then
			for i = 1, 11 do
				if Data.roleFor(shape, i) == role then
					table.insert(out, f)
					break
				end
			end
		end
	end
	return out
end

-- Share a squad's players out between the roles in each line
local flip = 0 -- swaps which side gets the odd wide man, club by club
local function giveRoles(squad, prefix, formation)
	flip = 1 - flip
	local byLine = { GK = {}, DEF = {}, MID = {}, FWD = {} }
	for i, p in ipairs(squad) do
		local fixed = ROLE_OVERRIDES[prefix .. "|" .. p.name]
		if fixed and Data.ROLE_LINE[fixed] == p.pos then
			p.role = fixed
		elseif p.pos == "GK" then
			p.role = "GK"
		else
			table.insert(byLine[p.pos], { p = p, i = i })
		end
	end
	-- how many wide and central men this club's formation uses in each line
	local shape = Data.parseFormation(formation) or { DEF = 4, MID = 4, FWD = 2 }
	local function wideFor(line, list, wideRole)
		local roles = Data.lineRoles(line, shape[line])
		local wideNeed = 0
		for _, r in ipairs(roles) do
			if r ~= wideRole then
				wideNeed += 1
			end
		end
		local centreNeed = #roles - wideNeed
		local n = #list
		local wide = math.floor(n * wideNeed / math.max(1, #roles) + 0.5)
		wide = math.min(wide, n - math.min(n, centreNeed))
		return math.max(wide, math.min(wideNeed, n - math.min(n, centreNeed)))
	end
	local function share(list, flair, wideCount, left, right, middle)
		table.sort(list, function(a, b)
			local fa, fb = flair(a.p), flair(b.p)
			if fa ~= fb then
				return fa > fb
			end
			return a.i < b.i
		end)
		for n, x in ipairs(list) do
			if n <= wideCount then
				x.p.role = ((n + flip) % 2 == 1) and left or right
			else
				x.p.role = middle
			end
		end
	end
	local d, m, f = byLine.DEF, byLine.MID, byLine.FWD
	-- defenders: the more attacking ones play full back
	share(d, function(p) return p.att + p.pas - 2 * p.def end, wideFor("DEF", d, "CB"), "LB", "RB", "CB")
	-- midfielders: the more attacking ones play wide
	share(m, function(p) return p.att - p.def end, wideFor("MID", m, "CM"), "LM", "RM", "CM")
	-- forwards: the better passers play on the wing
	share(f, function(p) return p.pas - p.att end, wideFor("FWD", f, "ST"), "LW", "RW", "ST")
end

-- A LOOK OF HIS OWN (23 Dec): everybody without a description above was the same dark-haired lad, so half a match
-- looked like one man copied. Made-up players (your lads and the wee local clubs) get any mix; for a nod to a real
-- player only the haircut changes. Worked out from his name, so he always looks the same, on every screen.
do
	local WEE = { ["Linfeeld"] = true, ["Glentoe-Ran"] = true, ["Crustaders"] = true, ["Cliftonvillains"] = true,
		["Larne-ing Curve"] = true, ["Coleraine-Coat"] = true, ["Ballymeanies"] = true, ["Portadoon"] = true,
		["Glenavoid"] = true, ["Dungannon Swiftlets"] = true }
	local SKINS = { "light skin", "tan skin", "light skin", "brown skin", "dark skin" }
	local CUTS = { "short", "swept", "curly", "short", "slicked", "shaved", "short", "long", "swept" }
	local TINTS = { "brown hair", "dark hair", "blond hair", "black hair", "light brown hair", "ginger hair" }
	local BEARDS = { "", "", ", stubble", "", ", beard" }
	local NOD_CUTS = { "short", "swept", "slicked", "curly", "short" }
	local NOD_TINTS = { "dark hair", "brown hair", "black hair" }
	local function dressUp(squad, madeUp)
		for _, p in ipairs(squad) do
			if p.look == "standard look" then
				local h = 7
				for i = 1, #p.name do h = (h * 33 + p.name:byte(i)) % 1000003 end
				local function pick(list, n) return list[math.floor(h / n) % #list + 1] end
				if madeUp then
					local skin = pick(SKINS, 1)
					local pale = skin == "light skin"
					p.look = skin .. ", " .. pick(CUTS, 5) .. " " .. (pale and pick(TINTS, 47) or pick(NOD_TINTS, 47)) .. pick(BEARDS, 311)
				else
					p.look = "tan skin, " .. pick(NOD_CUTS, 5) .. " " .. pick(NOD_TINTS, 47)
				end
			end
		end
	end
	dressUp(MY_SQUAD, true)
	for _, club in ipairs(CLUBS) do dressUp(club.squad, WEE[club.name] == true) end
end

giveRoles(MY_SQUAD, "MY", "4-4-2")
for _, club in ipairs(CLUBS) do
	giveRoles(club.squad, club.name, club.formation)
end

------------------------------------------------------------
-- PLAYING STYLE: Attack, Neutral or Defend
-- Attack beats Neutral (they get pinned back),
-- Neutral beats Defend (patient passing picks the lock),
-- Defend beats Attack (hit them on the counter).
------------------------------------------------------------
Data.STYLES = { "ATTACK", "NEUTRAL", "DEFEND" }
Data.STYLE_ABOUT = {
	ATTACK = "Bombs forward. More goals, but leaves gaps at the back. Beats NEUTRAL teams.",
	NEUTRAL = "Keeps it tidy and patient. Picks the lock against DEFEND teams.",
	DEFEND = "Sits deep and hits them on the counter. Beats ATTACK teams.",
}
function Data.cleanStyle(s)
	return (s == "ATTACK" or s == "DEFEND") and s or "NEUTRAL"
end

Data.P = P
Data.MY_SQUAD = MY_SQUAD
Data.CLUBS = CLUBS

------------------------------------------------------------
-- STICKERS: every collectable player, and how likely each is
-- to come out of a pack (bigger = more common, so 5-star
-- players are the hard ones to find)
------------------------------------------------------------
-- Extra touches for a player's card, on top of his description. See the README.
Data.CARD_LOOKS = {
	["Not So Real Madrid|Vinny Junior Junior"] = { face = "grin", tape = { 255, 255, 255 } },
	["Not So Real Madrid|Tibo Cortwah"] = { face = "focus", captain = true },
}

Data.STAR_WEIGHTS = { [1] = 10, [2] = 8, [3] = 6, [4] = 3, [5] = 1.5 }

-- Lower-league stickers come up less often in packs (this times their normal weight), so 261
-- mostly 1-star lads don't swamp the packs: 1 = as often as anyone else of their stars.
Data.LOWER_LEAGUE_WEIGHT = 0.35
Data.ALL = {}
Data.BY_KEY = {}
local isLower = {}
for _, club in ipairs(LOWER_CLUBS) do isLower[club] = true end
for _, club in ipairs(CLUBS) do
	for _, p in ipairs(club.squad) do
		local stars = Data.starsFor(p.ovr)
		local e = {
			key = club.name .. "|" .. p.name,
			player = p,
			club = club,
			stars = stars,
			weight = Data.STAR_WEIGHTS[stars] * (isLower[club] and Data.LOWER_LEAGUE_WEIGHT or 1),
		}
		p.appearance = Data.CARD_LOOKS[e.key]
		if Data.BY_KEY[e.key] then
			warn("FootballData: two players with the same name at " .. club.name .. ": " .. p.name)
		end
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

-- Each club's playing style: giants attack, wee clubs sit in.
-- Set style = "ATTACK" / "NEUTRAL" / "DEFEND" on a club to choose it by hand.
Data.CLUB_KEYS = {} -- club name -> its normal sticker keys, for completing a page
for _, e in ipairs(Data.ALL) do
	Data.CLUB_KEYS[e.club.name] = Data.CLUB_KEYS[e.club.name] or {}
	table.insert(Data.CLUB_KEYS[e.club.name], e.key)
end
for _, club in ipairs(CLUBS) do
	if not club.style then
		local r = {}
		for _, p in ipairs(club.squad) do
			table.insert(r, p.ovr)
		end
		table.sort(r, function(a, b) return a > b end)
		local total, n = 0, math.min(11, #r)
		for i = 1, n do
			total += r[i]
		end
		local avg = total / math.max(1, n)
		club.style = avg >= 82 and "ATTACK" or (avg < 70 and "DEFEND" or "NEUTRAL")
	end
end

local totalWeight = 0
for _, e in ipairs(Data.ALL) do
	totalWeight += e.weight
end

------------------------------------------------------------
-- YOUR STARTING LADS: always yours, never in packs
------------------------------------------------------------
Data.STARTERS = {}
for _, p in ipairs(MY_SQUAD) do
	local e = {
		key = "MY|" .. p.name,
		player = p,
		club = { name = Data.MY_TEAM_NAME, kit = Data.MY_KIT },
		stars = Data.starsFor(p.ovr),
		starter = true,
	}
	table.insert(Data.STARTERS, e)
	Data.BY_KEY[e.key] = e
end

------------------------------------------------------------
-- FORMATIONS: a team sheet is 11 slots in order:
-- keeper, then defenders, then midfielders, then forwards
------------------------------------------------------------
Data.FORMATIONS = { "4-4-2", "4-3-3", "4-5-1", "3-5-2", "3-4-3", "5-3-2", "5-4-1", "3-3-4", "4-2-4" }


-- Which line slot number i (1 to 11) is in
function Data.lineFor(shape, i)
	if i == 1 then
		return "GK"
	elseif i <= 1 + shape.DEF then
		return "DEF"
	elseif i <= 1 + shape.DEF + shape.MID then
		return "MID"
	end
	return "FWD"
end

-- Which role slot number i (1 to 11) is in, e.g. slot 2 of a 4-4-2 is LB
function Data.roleFor(shape, i)
	local line = Data.lineFor(shape, i)
	if line == "GK" then
		return "GK"
	end
	local first = (line == "DEF") and 2 or (line == "MID") and 2 + shape.DEF or 2 + shape.DEF + shape.MID
	return Data.lineRoles(line, shape[line])[i - first + 1]
end

-- A player's role (older or special stickers fall back to their line)
function Data.roleOf(p)
	return p.role or Data.DEFAULT_ROLE[p.pos] or "CM"
end

local baseCount=#Data.ALL
function Data.drawSticker()
	local roll = math.random() * totalWeight
	for i=1,baseCount do
		local e=Data.ALL[i]
		roll -= e.weight
		if roll <= 0 then
			return e
		end
	end
	return Data.ALL[baseCount]
end

-- Edition cards have permanent keys. The weekly selection rotates without deleting older pulls.
Data.editions={}
Data.academy={}
local function special(name,pos,rating,edition,look,source,role)
	local club=source or {name=edition,kit=Data.MY_KIT}
	local p=P(name,pos,rating,nil,nil,nil,look)
	p.role=role or Data.DEFAULT_ROLE[pos]
	local e={key=edition.."|"..club.name.."|"..name,player=p,club=club,edition=edition,stars=Data.starsFor(rating)}
	Data.BY_KEY[e.key]=e
	table.insert(Data.ALL,e)
	return e
end
-- The first four LEGENDs were made-up lads. Mark (19 Dec 2026): only the big parody stars are LEGENDs.
-- The made-up four stay as cards (anyone who already has one keeps it) but never come out of packs.
for _,r in ipairs({{"Leo Longrange","FWD",94},{"Mick Midfield","MID",93},{"Sandy Safehands","GK",92},{"Rocky Block","DEF",93}}) do
	special(r[1],r[2],r[3],"LEGEND","brown skin, curly black hair")
end
-- LEGEND cards: a boosted edition of a real star's sticker, in his own club's kit and badge.
-- Key "LEGEND|<club>|<name>": never rename these (same rule as stickers). A name that isn't in
-- the game any more is just left out.
local LEGENDS={
	{"Lionel Messy",96},{"Cristiano Ronaldough",95},{"Kylian Mbappay",96},{"Erling Haalandslide",96},
	{"Kev De Brownie",94},{"Jude Bellringham",94},{"Virgil van Dyke",93},{"William Salibaba",93},
	{"Tibo Cortwah",93},
}
for _,r in ipairs(LEGENDS) do
	for i=1,baseCount do
		local b=Data.ALL[i]
		if b.player.name==r[1] then
			table.insert(Data.editions,special(b.player.name,b.player.pos,r[2],"LEGEND",b.player.look,b.club,b.player.role))
			break
		end
	end
end
-- CLASSIC PACK cards (James's idea, Mark 21 Dec: "a new pack above legendary, and it's all time greats, like a
-- classic player pack", 40 of them "ranging across all the positions... goalkeepers and stuff included", pun names,
-- "at least 4 to 5 stars"). Mark's own: George Worst, Peter Schumacher, Thierry Hond, Zidane (his headbutt) and
-- Klinsmann (his dive). Made-up parody legends in a retro CLASSICS kit, never in normal packs: only the CLASSIC
-- PACK (Data.PACK_TIERS) gives them. Key "CLASSIC|CLASSICS|<name>": never rename these.
Data.CLASSIC_CLUB={name="CLASSICS",kit={shirt={240,232,205},trim={128,22,34},shorts={28,28,32},pattern="band"},
	formation="4-4-2",style="ATTACK"}
local CLASSICS={
	-- keepers
	{"Peter Schumacher","GK",92,"light skin, short fair hair"},
	{"Lev Yawnshin","GK",93,"light skin, short dark hair"},
	{"Gordon Banksy","GK",91,"light skin, short brown hair"},
	{"Dino Scoff","GK",90,"light skin, short dark hair"},
	{"Iker Casi-yes","GK",89,"light skin, short dark hair"},
	-- defenders
	{"Franz Backenbauer","DEF",95,"light skin, short brown hair","CB"},
	{"Paolo Mal-dinner","DEF",95,"light skin, long dark hair","LB"},
	{"Bobby More","DEF",93,"light skin, short fair hair","CB"},
	{"Fabio Canna-vroom","DEF",91,"light skin, short dark hair","CB"},
	{"Ca-flu","DEF",90,"dark skin, shaved head","RB"},
	{"Roberto Carlorry","DEF",90,"brown skin, shaved head","LB"},
	{"Carles Pu-yo-yo","DEF",89,"light skin, long curly brown hair","CB"},
	{"Lilian Thrum","DEF",88,"dark skin, shaved head","RB"},
	{"Jaap Stamp","DEF",85,"light skin, shaved head","CB"},
	{"Paul McGraph","DEF",85,"dark skin, short black hair","CB"},
	-- midfielders
	{"Zinedine Zi-DONK","MID",96,"light skin, shaved head","CM"}, -- the headbutt (Mark: "work that in somehow")
	{"Johan Cruise-off","MID",96,"light skin, long brown hair","CM"},
	{"Ronald-dino","MID",94,"brown skin, long curly dark hair","CM"},
	{"Bobby Chartoon","MID",93,"light skin, short fair hair","CM"},
	{"Lothar Mattress","MID",92,"light skin, short fair hair","CM"},
	{"Andres Inny-ester","MID",92,"light skin, short brown hair","CM"},
	{"Andrea Pearl-o","MID",91,"light skin, long dark hair","CM"},
	{"Luka Mod-trick","MID",91,"light skin, long brown hair","CM"},
	{"Ryan Giggles","MID",90,"light skin, short dark hair","LM"},
	{"Steven Ger-hard","MID",90,"light skin, short brown hair","CM"},
	{"Roy Keeno","MID",86,"light skin, short dark hair","CM"},
	{"Jay-Jay Okey-cokey","MID",85,"dark skin, short black hair","CM"},
	-- forwards
	{"Pele-brate","FWD",98,"dark skin, short black hair","ST"},
	{"Diego Mara-donut","FWD",98,"light brown skin, long curly dark hair","ST"},
	{"George Worst","FWD",94,"light skin, long dark hair","RW"},
	{"Thierry Hond","FWD",94,"dark skin, shaved head","ST"},
	{"Euse-beano","FWD",94,"dark skin, short black hair","ST"},
	{"Marco van Bathtub","FWD",94,"light skin, short brown hair","ST"},
	{"Ferenc Pushcart","FWD",94,"light skin, short dark hair","ST"},
	{"Gerd Mullet","FWD",93,"light skin, long dark hair","ST"},
	{"Roberto Baggy-o","FWD",93,"light skin, long dark hair in a bun","ST"},
	{"Jurgen Klinsdive","FWD",90,"light skin, short blond hair","ST"}, -- the dive
	{"Didier Drog-bah","FWD",90,"dark skin, shaved head","ST"},
	{"Kenny Dog-lish","FWD",86,"light skin, short ginger hair","ST"},
	{"Gary Crisp-ker","FWD",85,"light skin, short dark hair","ST"},
}
Data.classics={}
for _,r in ipairs(CLASSICS) do
	local e=special(r[1],r[2],r[3],"CLASSIC",r[4],Data.CLASSIC_CLUB,r[5])
	e.classic=true
	table.insert(Data.classics,e)
end
Data.weekly={}
-- Lower-league clubs (65-71) aren't in the rotation: their best lads would be 2-3 star Team of the
-- Week cards and drag down the Legendary/Gold packs (tests/packtiers.lua). Leaving them out also keeps
-- every week's eleven exactly as it was before they came in. To put them in, drop the "if" below.
local weeklyOrder={}
do
	local lower={}
	for _,c in ipairs(LOWER_CLUBS) do lower[c]=true end
	for _,c in ipairs(CLUBS) do if not lower[c] then table.insert(weeklyOrder,c) end end
end
for _,c in ipairs(weeklyOrder) do
	local best=c.squad[1]
	for _,p in ipairs(c.squad) do if p.ovr>best.ovr then best=p end end
	table.insert(Data.weekly,special(best.name,best.pos,math.min(99,best.ovr+4),"TEAM OF THE WEEK",best.look,c,best.role))
end
-- GOLD STARS: fill a club's whole page and you're given a gold version
-- of their best player. Never in packs. Key: "GOLD|Club|Player".
Data.GOLD_BONUS = 6
Data.gold = {} -- club name -> gold sticker entry
for _,c in ipairs(CLUBS) do
	local best=c.squad[1]
	for _,p in ipairs(c.squad) do if p.ovr>best.ovr then best=p end end
	local e=special(best.name,best.pos,math.min(99,best.ovr+Data.GOLD_BONUS),"GOLD",best.look,c,best.role)
	e.gold=true
	Data.gold[c.name]=e
end
for _,v in ipairs({{"Finn Flash","FWD","light skin, ginger hair"},{"Ari Ace","MID","dark skin, twists"},{"Max Wall","DEF","tan skin, short brown hair"}}) do
	for step=1,4 do
		local e=special(v[1],v[2],72+step*4,"ACADEMY "..step,v[3])
		e.youth=true
		table.insert(Data.academy,e)
	end
end
-- YOUNG PROSPECTS (Mark, 20 Dec: the scout "gives you young prospects that have potential"; "maybe
-- work on a random name generator for prospects"; "the better they are the more they are worth").
-- The SCOUT screen sends your scout out (coins) and he finds a brand-new lad: the server rolls a
-- seed and everything about him comes from it (name, position, look, rating now, POTENTIAL), so the
-- client and server agree with nothing stored but his key. Key "PROSPECT|<seed>|<stage>", stage 1-4:
-- he starts low and grows to his potential by playing for you (the server swaps in the next stage's
-- key when his XP passes Data.PROSPECT_GROW). Never in Data.ALL (no packs, no album): Data.BY_KEY
-- makes his entry when it's asked for one. He can be sold or swapped (worth more as he grows).
Data.PROSPECT_GROW={0,50,150,300} -- XP for stage 1..4 (about 0, 5, 15, 30 full matches)
Data.PROSPECT_KIT_CLUB={name="YOUNG PROSPECT",kit=Data.MY_KIT}
local PROSPECT_FIRST={"Alfie","Archie","Ben","Callum","Charlie","Danny","Dylan","Eddie","Ethan","Finn","Freddie","George","Harry",
	"Isaac","Jack","Jamie","Jayden","Joe","Kai","Kofi","Leo","Liam","Louis","Luca","Max","Mason","Noah","Ollie","Oscar","Reece",
	"Rhys","Ruben","Sami","Sonny","Theo","Tom","Tyler","Zach","Ziggy","Yusuf","Mateo","Ezra","Rory","Nico","Arlo"}
local PROSPECT_LAST={"Swift","Hart","Banks","Rocket","Marsh","Steel","Quick","Volley","Shields","Hooper","Archer","Turner",
	"Dribbleton","Boots","Sprint","Curler","Nutmeg","Header","Lightfoot","Strong","Rivers","Stone","Brook","Fields","Wilde",
	"Sharp","Dash","Blaze","Frost","Storm","Kicks","Fox","Hawk","Bolt","Crossfield","Topcorner","Goodhands","Longpass","Wing","Spinner"}
local PROSPECT_SKIN={"light skin","tan skin","light brown skin","brown skin","dark skin"}
local PROSPECT_HAIR={"short blond hair","short brown hair","curly black hair","ginger hair","spiky brown hair","twists","buzz cut","long brown hair","high top"}
-- a number from the seed, the same everywhere (no math.random: client and server must agree)
local function roll(seed,n,size)
	local x=(seed*7919+n*104729)%1000003
	x=(x*x+n*31+seed)%1000003
	return x%size+1
end
-- everything about prospect <seed> (1-999999); nil for a bad seed
function Data.prospect(seed)
	seed=tonumber(seed)
	if not seed or seed%1~=0 or seed<1 or seed>999999 then return nil end
	local p=roll(seed,1,10)
	local pos=p==1 and "GK" or (p<=4 and "DEF" or (p<=7 and "MID" or "FWD"))
	local start=55+roll(seed,2,12) -- 56-67
	local potential=math.min(92,start+15+roll(seed,3,14)) -- 16-29 more
	return {seed=seed,pos=pos,start=start,potential=potential,
		name=PROSPECT_FIRST[roll(seed,4,#PROSPECT_FIRST)].." "..PROSPECT_LAST[roll(seed,5,#PROSPECT_LAST)],
		look=PROSPECT_SKIN[roll(seed,6,#PROSPECT_SKIN)]..", "..PROSPECT_HAIR[roll(seed,7,#PROSPECT_HAIR)]}
end
function Data.prospectKey(seed,stage) return string.format("PROSPECT|%d|%d",seed,stage) end
function Data.prospectRating(pr,stage) return math.floor(pr.start+(pr.potential-pr.start)*(stage-1)/3+0.5) end
-- which stage his XP has earned
function Data.prospectStage(xp)
	local stage=1
	for i,need in ipairs(Data.PROSPECT_GROW) do if (tonumber(xp) or 0)>=need then stage=i end end
	return stage
end
-- his card entry (made once, then kept in BY_KEY)
function Data.prospectEntry(key)
	if type(key)~="string" or #key>24 then return nil end
	local seed,stage=key:match("^PROSPECT|(%d+)|(%d)$")
	stage=tonumber(stage)
	local pr=Data.prospect(seed)
	if not pr or not stage or stage<1 or stage>4 or Data.prospectKey(pr.seed,stage)~=key then return nil end
	local rating=Data.prospectRating(pr,stage)
	local pl=P(pr.name,pr.pos,rating,nil,nil,nil,pr.look)
	pl.role=Data.DEFAULT_ROLE[pr.pos]
	return {key=key,player=pl,club=Data.PROSPECT_KIT_CLUB,edition="PROSPECT",stars=Data.starsFor(rating),
		prospect={seed=pr.seed,stage=stage,start=pr.start,potential=pr.potential}}
end
-- what he sells for: the better he is now, and the higher his potential, the more he's worth
function Data.prospectValue(e)
	local pr=e and e.prospect
	if not pr then return 0 end
	-- a fresh one (stage 1) is always worth less than the scout's 75 coins (no scout-and-sell profit):
	-- at most 10+36+22 = 68; grown to his potential he's worth up to 143 (a low-potential lad less)
	return 10+math.max(0,e.player.ovr-55)*3+math.max(0,pr.potential-70)
end
-- (21 Dec) at most 3000 kept: made-up prospect keys sent by a cheat client can't fill the server's memory
-- (any key past that is still worked out, just not kept)
local prospectsKept=0
setmetatable(Data.BY_KEY,{__index=function(t,k)
	local e=Data.prospectEntry(k)
	if e and prospectsKept<3000 then rawset(t,k,e) prospectsKept+=1 end
	return e
end})

------------------------------------------------------------
-- PLAYER LEVELS: every match a sticker plays for you earns it XP.
-- A full 90 minutes = 10 XP (subs by minutes on the pitch), +2 for each
-- goal he scores, +2 if you win. Only the server hands out XP and saves it;
-- these numbers are here so the screens can show levels too.
------------------------------------------------------------
Data.XP_PER_MATCH = 10
Data.XP_PER_GOAL = 2
Data.XP_FOR_A_WIN = 2
Data.XP_LEVELS = { 0, 50, 150, 300, 500 } -- XP for LV 1 to 5 (about 0, 5, 15, 30, 50 full matches)
Data.MAX_LEVEL = #Data.XP_LEVELS
Data.LEVEL_BOOST = 1 -- each level after LV 1 adds this to ATT, DEF and PAS (a keeper's rating)
function Data.levelOf(xp)
	local level = 1
	for i, need in ipairs(Data.XP_LEVELS) do
		if (tonumber(xp) or 0) >= need then
			level = i
		end
	end
	return level
end

------------------------------------------------------------
-- PLAYER-MANAGER: every manager has his own card, himself (his Roblox display name).
-- Key "ME|<UserId>". Made in code, never in Data.ALL, so he's never in packs, the
-- album, gold stars, selling or swaps. He plays for your club and has his own long
-- ladder: LV 1 = 75 overall (level with your starting lads) up to LV 30 = 90, earned only by
-- playing (same XP rules as stickers: minutes, goals, wins). Stats are shaped by his position.
-- His rating (saved, me.rating) is his stars AND his match strength. It never goes down; it goes up
-- by 1 at most after a match, quietly, and stays in step with the team (Data.meGrow).
------------------------------------------------------------
Data.ME_PREFIX = "ME|"
Data.ME_START = 75 -- overall at LV 1: the starting eleven's average (3 stars, like the team)
Data.ME_OLD_START = 55 -- ...and before 27 Dec: an old save never starts below what it had earned
Data.ME_TOP = 90 -- overall at the top level
Data.ME_HELP = 3 -- team-mates better than him: he can be this much above his ladder
Data.ME_AHEAD = 2 -- he grows no further than this above his team-mates' average...
Data.ME_BEHIND_BEST = 1 -- ...and always stays this much behind the best of them
Data.ME_MAX_LEVEL = 30
Data.ME_XP_LEVELS = {} -- total XP for LV 1 to 30: each step 5 more than the last (25, 30, 35 ...)
do
	local total = 0
	for n = 1, Data.ME_MAX_LEVEL do
		if n > 1 then
			total += 25 + 5 * (n - 2)
		end
		Data.ME_XP_LEVELS[n] = total
	end
end
Data.ME_ROLE_WAIT = 7 * 86400 -- after your first match, change position once a week
-- hair colours you can pick (CardPlayer's names, and a word its look reader knows)
Data.ME_HAIR = {
	{ name = "black", rgb = {26,20,25}, word = "black hair" },
	{ name = "dark", rgb = {49,31,25}, word = "dark hair" },
	{ name = "brown", rgb = {102,57,32}, word = "brown hair" },
	{ name = "lightbrown", rgb = {151,98,65}, word = "light brown hair" },
	{ name = "blond", rgb = {246,194,78}, word = "blond hair" },
	{ name = "fair", rgb = {211,163,92}, word = "fair hair" },
	{ name = "ginger", rgb = {186,69,23}, word = "ginger hair" },
	{ name = "silver", rgb = {190,198,211}, word = "dark hair" },
}
local ME_SKIN_WORDS = { -- nearest of these names the skin for the 3D match man
	{ "light skin", {248,195,151} }, { "tan skin", {211,143,86} }, { "brown skin", {158,88,46} }, { "dark skin", {97,53,36} },
}
function Data.isMe(key)
	return type(key) == "string" and key:sub(1, 3) == Data.ME_PREFIX
end
function Data.meLevelOf(xp)
	local level = 1
	for i, need in ipairs(Data.ME_XP_LEVELS) do
		if (tonumber(xp) or 0) >= need then
			level = i
		end
	end
	return level
end
-- his ladder: what his level is worth (start = Data.ME_OLD_START for the ladder before 27 Dec)
function Data.meOverall(level, start)
	start = start or Data.ME_START
	local steps = math.clamp(math.floor(tonumber(level) or 1), 1, Data.ME_MAX_LEVEL) - 1
	return start + math.floor(steps * (Data.ME_TOP - start) / (Data.ME_MAX_LEVEL - 1) + 0.5)
end
-- his rating, checked. None yet (an old save or an old cup team): what he had, but at least the new start.
function Data.meRating(rating, level)
	if type(rating) ~= "number" or rating ~= rating then
		return math.max(Data.ME_START, Data.meOverall(level, Data.ME_OLD_START))
	end
	return math.floor(math.clamp(rating, Data.ME_START, math.min(Data.ME_TOP, Data.meOverall(level) + Data.ME_HELP)))
end
-- his rating after a match with these team-mates (a list of their ratings): the same, or 1 more
function Data.meGrow(rating, level, mates)
	if #mates == 0 then return rating end
	local total, best = 0, 0
	for _, r in ipairs(mates) do
		total += r
		best = math.max(best, r)
	end
	local average = math.floor(total / #mates + 0.5)
	local ladder = Data.meOverall(level)
	local target = math.max(ladder, math.min(average, ladder + Data.ME_HELP)) -- good team-mates bring him on
	target = math.min(target, average + Data.ME_AHEAD, best - Data.ME_BEHIND_BEST, Data.ME_TOP)
	return target > rating and rating + 1 or rating
end
local function cleanRGB(t)
	if type(t) ~= "table" then return nil end
	local out = {}
	for i = 1, 3 do
		local n = tonumber(t[i])
		if not n or n ~= n then return nil end
		out[i] = math.clamp(math.floor(n), 0, 255)
	end
	return out
end
Data.cleanRGB = cleanRGB
-- info = { id, name, role, xp, rating, skin = {r,g,b}, hair = "blond", club }
-- Same on the server and the screen, so both see the same man.
function Data.meEntry(info)
	info = type(info) == "table" and info or {}
	local id = math.floor(tonumber(info.id) or 0)
	local role = Data.ROLE_LINE[info.role] and info.role or "CM"
	local xp = math.clamp(math.floor(tonumber(info.xp) or 0), 0, Data.ME_XP_LEVELS[Data.ME_MAX_LEVEL])
	local level = Data.meLevelOf(xp)
	local ovr = Data.meRating(info.rating, level)
	local skin = cleanRGB(info.skin) or { 211, 143, 86 }
	-- a plain white or grey Roblox head made a chalk-white player (Mark, 23 Dec): those get the nearest natural tone.
	-- A head with a real colour (any skin, or a daft green one) stays exactly as it is.
	local hi, lo = math.max(skin[1], skin[2], skin[3]), math.min(skin[1], skin[2], skin[3])
	if hi - lo < 25 then
		skin = table.clone(ME_SKIN_WORDS[hi > 170 and 1 or hi > 120 and 2 or hi > 80 and 3 or 4][2])
	end
	local hair = Data.ME_HAIR[2]
	for _, h in ipairs(Data.ME_HAIR) do
		if h.name == info.hair then hair = h end
	end
	local skinWord, best = "tan skin", math.huge
	for _, s in ipairs(ME_SKIN_WORDS) do
		local d = (s[2][1] - skin[1]) ^ 2 + (s[2][2] - skin[2]) ^ 2 + (s[2][3] - skin[3]) ^ 2
		if d < best then skinWord, best = s[1], d end
	end
	local name = type(info.name) == "string" and info.name ~= "" and info.name:sub(1, 30) or "You"
	local p = P(name, Data.ROLE_LINE[role], ovr, nil, nil, nil, skinWord .. ", short " .. hair.word)
	p.role = role
	p.appearance = { skin = skin, hair = hair.rgb, face = "grin", captain = true } -- the gaffer wears the armband
	return {
		key = Data.ME_PREFIX .. id,
		player = p,
		club = { name = type(info.club) == "string" and info.club or Data.MY_TEAM_NAME, kit = Data.MY_KIT },
		stars = Data.starsFor(ovr),
		starter = true, -- always yours, plays for your club, only takes knocks
		me = true,
		userId = id,
		level = level,
		xp = xp,
	}
end
-- Put (or refresh) a manager's card in BY_KEY so team slots can find it. Never in ALL.
function Data.registerMe(info)
	local e = Data.meEntry(info)
	Data.BY_KEY[e.key] = e
	return e
end
function Data.forgetMe(userId)
	Data.BY_KEY[Data.ME_PREFIX .. math.floor(tonumber(userId) or 0)] = nil
end

function Data.featured(week)
	local set={}
	for i=0,10 do set[i+1]=Data.weekly[1+(week*11+i)%#Data.weekly] end
	return set
end
-- PACK LEVELS: five packs, all bought with COINS ONLY (never Robux), cheapest to dearest.
-- One table to tune: Data.PACK_TIERS. Each pack is 5 cards, each card drawn on its own:
--   kinds   = what a card can be, with weights out of 1000 ("LEGEND", "TEAM OF THE WEEK", a star level,
--             or "STAR" / "UP" / "NEAR" / "LOWER": players picked by YOUR TEAM'S LEVEL, see below)
--   shiny   = the chance each card comes out SHINY
--   promise = the PROMISE: if none of the 5 cards has this many stars or more, the last card is
--             swapped for one drawn from top (weights) instead
--   save    = the field in the player's save that counts packs bought and not opened yet
--   price   = coins (the server takes them; it reads this table too)
-- Free hourly, streak, mission and welcome packs are the MATCHDAY PACK (id "normal").
-- YOUR TEAM'S LEVEL (Mark, 27 Dec: "basic packs give small step-ups on your team, not players far out of its class.
-- Always some chance of a decent player, and a better chance in the dearer packs"). MATCHDAY and SILVER have lift and
-- upTo: the pack's own level is your team's (the average of the eleven, sent as packLevel by the server) + lift, never
-- above upTo. NEAR = players within 3 of it, UP = up to 8 better (never a 5-star), STAR = everyone better still,
-- LOWER = everyone under it; all of a kind as likely as each other. upTo keeps the cheap packs cheap: past it,
-- better men come from the dearer packs (it also stops selling a pack's cards ever paying for the pack). GOLD and
-- dearer are the same for everyone.
-- Data.tierOdds must match Data.tierDraw/tierPack: both read the same table, so change the table only.
-- Why these numbers (22 Dec, measured by playing whole careers through the real server: about 1000 coins an hour, so
-- SILVER ~25 min, GOLD ~1 hour, LEGENDARY ~2.5 hours, CLASSIC ~6 hours). Before, a dearer pack was worse value than
-- the same coins in MATCHDAY PACKS, for LEGENDs and 5-stars alike. Now each has its job: MATCHDAY = most cards, fills
-- the album; dearer = more stars for the same coins, builds the team. Each step up gives at least as many LEGENDs and
-- CLASSICs for the same coins, and every bought pack up to the LEGENDARY beats MATCHDAY for 5-stars (tests/packtiers.lua).
-- (Team of the Week is each week's 11 best-of-club players: some weeks a few are from wee clubs and
-- have fewer stars, so "no 1-star players" means the player cards, not Team of the Week.)
-- tests/packtiers.lua checks each level is clearly better a card than the one before.
Data.SHINY_CHANCE=0.10 -- 1 in 10 cards comes out RARE and shiny (MATCHDAY PACK)
Data.LEGEND_SHINY_CHANCE=0.20
-- the Legendary Pack's numbers out of 100 (kept from the legendary-pack branch)
Data.LEGEND_TIERS={{"LEGEND",12},{"TEAM OF THE WEEK",22},{5,33},{4,18},{3,15}} -- out of 100
Data.LEGEND_TOP={{5,1},{4,2}} -- the swapped-in card: 5-star 1 in 3, 4-star 2 in 3
local legendKinds={}
for i,t in ipairs(Data.LEGEND_TIERS) do legendKinds[i]={t[1],t[2]*10} end
Data.PACK_TIERS={
	{id="normal",name="MATCHDAY PACK",short="MATCHDAY",price=150,save="packs",shiny=Data.SHINY_CHANCE,lift=0,upTo=78,
		kinds={{"LEGEND",5},{"TEAM OF THE WEEK",20},{"STAR",15},{"UP",110},{"NEAR",600},{"LOWER",250}},
		about="Free for playing. Small step ups for your team.",aboutPhone="Small step ups"},
	{id="silver",name="SILVER PACK",short="SILVER",price=400,save="silverPacks",shiny=0.12,lift=2,upTo=80,about="Bigger step ups. One 3★+ every pack.",
		kinds={{"LEGEND",14},{"TEAM OF THE WEEK",40},{"STAR",85},{"UP",250},{"NEAR",611}},
		promise=3,top={{4,1},{3,4}}}, -- swapped-in card: 4-star 1 in 5, 3-star 4 in 5
	{id="gold",name="GOLD PACK",short="GOLD",price=1000,save="goldPacks",shiny=0.15,
		kinds={{"LEGEND",36},{"TEAM OF THE WEEK",120},{5,200},{4,320},{3,324}},
		promise=4,top={{5,1},{4,3}}}, -- swapped-in card: 5-star 1 in 4, 4-star 3 in 4
	{id="legend",name="LEGENDARY PACK",short="LEGENDARY",price=2500,save="legendPacks",shiny=Data.LEGEND_SHINY_CHANCE,
		kinds=legendKinds,promise=4,top=Data.LEGEND_TOP},
	-- CLASSIC PACK (James's idea, 21 Dec): above the Legendary, the only way to get the 40 all-time greats
	-- (Data.classics). Coins only. A CLASSIC is 1 card in 4, and every pack has at least one (promiseKind: if none
	-- of the 5 is a CLASSIC, the last card is swapped for one). Everything else is 4-star or better.
	-- 6000 coins (Mark, 21 Dec: "like 8,000 coins per pack", then at the play test "balance it out a bit more"
	-- -> 6000: the ladder is now about x2.5 a step, 150 / 400 / 1000 / 2500 / 6000) = about 6-12 hours. Also a prize:
	-- Champions League winners and a first Server Cup win of the week (Competitions.lua).
	{id="classic",name="CLASSIC PACK",short="CLASSIC",price=6000,save="classicPacks",shiny=0.25,
		kinds={{"CLASSIC",400},{"LEGEND",150},{"TEAM OF THE WEEK",150},{5,250},{4,50}},
		promise=4,promiseKind="CLASSIC",about="All-time greats. One CLASSIC every pack."},
}
Data.PACK_TIER={}
for i,t in ipairs(Data.PACK_TIERS) do t.order=i Data.PACK_TIER[t.id]=t end
-- anything that isn't a known pack id is a MATCHDAY PACK (the old normal pack)
function Data.packTier(id)
	return Data.PACK_TIER[id] or Data.PACK_TIER.normal
end

-- the players for STAR / UP / NEAR / LOWER, by rating
Data.PACK_START_LEVEL=74 -- a brand new team (used when nobody says whose pack it is)
Data.PACK_NEAR=3 -- NEAR = this many either side of the pack's level
Data.PACK_UP=8 -- UP = better than NEAR, up to this many over the pack's level
Data.PACK_LOWEST=60 -- the pack's level never goes under this (so there's always somebody LOWER)
local byRating,between={},{}
for i=1,baseCount do
	local e=Data.ALL[i]
	byRating[e.player.ovr]=byRating[e.player.ovr] or {}
	table.insert(byRating[e.player.ovr],e)
end
-- a level kind for one team: its players, and the lowest and highest rating in it
local function levelCards(tier,kind,level)
	level=tonumber(level) or Data.PACK_START_LEVEL
	if level~=level then level=Data.PACK_START_LEVEL end
	local mid=math.clamp(math.floor(level+0.5)+tier.lift,Data.PACK_LOWEST,tier.upTo)
	local lo,hi=mid-Data.PACK_NEAR,mid+Data.PACK_NEAR
	local top=math.min(mid+Data.PACK_UP,85) -- (86 = a 5-star)
	if kind=="STAR" then lo,hi=top+1,99 elseif kind=="UP" then lo,hi=hi+1,top elseif kind=="LOWER" then lo,hi=1,lo-1 end
	local id=lo*100+hi
	local list=between[id]
	if not list then
		list={}
		for r=lo,hi do for _,e in ipairs(byRating[r] or {}) do table.insert(list,e) end end
		between[id]=list
	end
	return list,lo,hi
end
local LEVEL_KINDS={STAR=true,UP=true,NEAR=true,LOWER=true}
local tierCards,tierWeight={},{}
for i=1,baseCount do
	local e=Data.ALL[i]
	tierCards[e.stars]=tierCards[e.stars] or {}
	table.insert(tierCards[e.stars],e)
	tierWeight[e.stars]=(tierWeight[e.stars] or 0)+e.weight
end
local function fromStars(s)
	local list=tierCards[s]
	local roll=math.random()*tierWeight[s]
	for _,e in ipairs(list) do
		roll-=e.weight
		if roll<=0 then return e end
	end
	return list[#list]
end
local function totalOf(list)
	local total=0
	for _,t in ipairs(list) do total+=t[2] end
	return total
end
-- one card of a pack (before its promise)
-- (level = your team's, for the packs that go by it)
function Data.tierDraw(id,week,level)
	local tier=Data.packTier(id)
	local roll=math.random(totalOf(tier.kinds))
	for _,t in ipairs(tier.kinds) do
		roll-=t[2]
		if roll<=0 then
			if t[1]=="LEGEND" then return Data.editions[math.random(#Data.editions)] end
			if t[1]=="CLASSIC" then return Data.classics[math.random(#Data.classics)] end
			if t[1]=="TEAM OF THE WEEK" then return Data.featured(week)[math.random(11)] end
			if LEVEL_KINDS[t[1]] then
				local list=levelCards(tier,t[1],level)
				return list[math.random(#list)]
			end
			return fromStars(t[1])
		end
	end
	return fromStars(tier.kinds[#tier.kinds][1])
end
-- the card swapped in when a pack misses its promise
function Data.tierTopDraw(id)
	local tier=Data.packTier(id)
	if tier.promiseKind=="CLASSIC" then return Data.classics[math.random(#Data.classics)] end
	local top=tier.top or Data.LEGEND_TOP
	local roll=math.random(totalOf(top))
	for _,t in ipairs(top) do
		roll-=t[2]
		if roll<=0 then return fromStars(t[1]) end
	end
	return fromStars(top[#top][1])
end
-- a whole pack: the entries, and whether the last one was swapped in to keep the promise
function Data.tierPack(id,week,size,level)
	local tier=Data.packTier(id)
	local cards,best={},0
	for i=1,size or 5 do
		cards[i]=Data.tierDraw(tier.id,week,level)
		best=math.max(best,cards[i].stars)
	end
	if tier.promiseKind then
		for _,e in ipairs(cards) do if e.edition==tier.promiseKind then return cards,false end end
		cards[#cards]=Data.tierTopDraw(tier.id)
		return cards,true
	end
	if tier.promise and best<tier.promise then
		cards[#cards]=Data.tierTopDraw(tier.id)
		return cards,true
	end
	return cards,false
end
-- Rows for the ODDS screen, one card at a time. Packs with a promise also get rows.top (the
-- swapped-in card's kinds), rows.swap (this week's chance a pack needs the swap; Team of the Week
-- stars change weekly) and rows.promise (the stars promised). Packs that go by your team's level: pass the
-- packLevel the server sent, so these are the chances the server really uses for you (rows.level = that level).
function Data.tierOdds(id,week,level)
	local tier=Data.packTier(id)
	local rows={}
	local shiny=tier.shiny
	local function row(name,chance,count)
		return {name=name,count=count,chance=chance,plain=chance*(1-shiny),shiny=chance*shiny,each=chance/count}
	end
	local total=totalOf(tier.kinds)
	local low=0 -- chance one card is below the promise
	local promise=tier.promise or 0
	for _,t in ipairs(tier.kinds) do
		local chance=t[2]/total
		if t[1]=="CLASSIC" then
			table.insert(rows,row("CLASSIC",chance,#Data.classics))
			for _,e in ipairs(Data.classics) do if e.stars<promise then low+=chance/#Data.classics end end
		elseif t[1]=="LEGEND" then
			table.insert(rows,row("LEGEND",chance,#Data.editions))
			for _,e in ipairs(Data.editions) do if e.stars<promise then low+=chance/#Data.editions end end
		elseif t[1]=="TEAM OF THE WEEK" then
			table.insert(rows,row("TEAM OF THE WEEK",chance,11))
			for _,e in ipairs(Data.featured(week or 0)) do if e.stars<promise then low+=chance/11 end end
		elseif LEVEL_KINDS[t[1]] then
			local list,lo,hi=levelCards(tier,t[1],level)
			local r=row(t[1]=="NEAR" and string.format("NEAR YOUR TEAM (%d-%d)",lo,hi) or t[1]=="UP" and string.format("STEP UP (%d-%d)",lo,hi)
				or t[1]=="STAR" and string.format("STAR (%d or more)",lo) or string.format("LOWER (%d or less)",hi),chance,#list)
			r.kind,r.lo,r.hi=t[1],lo,hi
			table.insert(rows,r)
			for _,e in ipairs(list) do if e.stars<promise then low+=chance/#list end end
			rows.level=math.floor((tonumber(level) or Data.PACK_START_LEVEL)+0.5)
			rows.upTo=tier.upTo-tier.lift
		else
			table.insert(rows,row(t[1].." STAR PLAYER",chance,#tierCards[t[1]]))
			if t[1]<promise then low+=chance end
		end
	end
	if tier.promiseKind=="CLASSIC" then
		-- the promise is a CLASSIC, not a star level: the swap happens when none of the 5 is one
		local pc=0
		for _,t in ipairs(tier.kinds) do if t[1]=="CLASSIC" then pc=t[2]/total end end
		rows.top={row("CLASSIC",1,#Data.classics)}
		rows.swap=(1-pc)^5
		rows.promise=tier.promise
		rows.promiseKind="CLASSIC"
	elseif tier.promise then
		local top=tier.top
		local tt=totalOf(top)
		rows.top={}
		for _,t in ipairs(top) do table.insert(rows.top,row(t[1].." STAR PLAYER",t[2]/tt,#tierCards[t[1]])) end
		rows.swap=low^5
		rows.promise=tier.promise
	end
	return rows
end
-- one MATCHDAY card, and its odds
function Data.packDraw(week,level) return Data.tierDraw("normal",week,level) end
function Data.packOdds(level) return Data.tierOdds("normal",nil,level) end
-- the Legendary Pack under its old names (the legendary-pack branch's code and tests use them)
function Data.legendDraw(week) return Data.tierDraw("legend",week) end
function Data.legendTopDraw() return Data.tierTopDraw("legend") end
function Data.legendPack(week,size) return Data.tierPack("legend",week,size) end
function Data.legendOdds(week) return Data.tierOdds("legend",week) end

------------------------------------------------------------
-- PLAYER MARKET (transfer list): 12 normal player stickers to buy for COINS, each at a fixed
-- price by stars. Not random (you see the card and the price before you pay) and coins only.
-- Each player gets their own list, new every MARKET_PERIOD seconds (UTC), the same list for that
-- player all through the period (seeded by user id + period + refreshes). Only normal stickers
-- (Data.ALL[1..baseCount]): never LEGEND, TEAM OF THE WEEK, GOLD, academy, starters or ME cards.
------------------------------------------------------------
Data.MARKET_PERIOD=6*3600 -- a new list every 6 hours (00:00, 06:00, 12:00, 18:00 UTC)
-- PRICES in coins, by stars. Balanced against what you earn (Mark, 18 Dec: earnings are higher
-- than he thought, then "stretch the play time a little"): a win pays about 50-75 coins (10 for
-- playing + 30 for the win + 5 a goal; gate money is gone since looks-shop), about 15 matches an hour, so roughly
-- 500-1000 coins an hour. A pack (150) is about 10-15 minutes of playing.
-- 1-star 75, 2-star 150 (a pack's price), 3-star 400, 4-star 1200 (about 1.5 hours),
-- 5-star 6000 (about 6-12 hours: a rare player costs more than a 3500-coin Legendary Pack).
-- Selling spares pays far less (StickerServer SELL_PRICES 3-150), so buy-to-sell never pays.
Data.MARKET_PRICES={[1]=75,[2]=150,[3]=400,[4]=1200,[5]=6000}
Data.MARKET_REFRESH_PRICE=150 -- REFRESH NOW: a new list straight away...
Data.MARKET_REFRESHES=1 -- ...at most this many times a period
Data.MARKET_FIVE_STAR=0.25 -- about 1 list in 4 has a 5-star (in place of one 4-star)
-- the 12 slots by stars: 6 x 1-2 star, 4 x 3-star, 2 x 4-star
Data.MARKET_SLOTS={{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{3},{3},{3},{3},{4},{4}}
Data.MARKET_NEW_SLOTS={[1]=true,[2]=true,[3]=true,[7]=true} -- these look for a card you don't own yet
function Data.marketPeriod(t)
	return math.floor((t or os.time())/Data.MARKET_PERIOD)
end
-- can this sticker ever be on the market?
function Data.marketOk(key)
	local e=type(key)=="string" and Data.BY_KEY[key]
	return e and not e.edition and not e.starter and not e.me and not e.youth and not e.gold
		and Data.MARKET_PRICES[e.stars]~=nil and true or false
end
local marketPools={}
for i=1,baseCount do
	local e=Data.ALL[i]
	marketPools[e.stars]=marketPools[e.stars] or {}
	table.insert(marketPools[e.stars],e)
end
-- a small random number maker of our own (Park-Miller), so a seed always gives the same list
-- on every server, whatever math.random has been doing
local function marketRandom(seed)
	local x=seed%2147483646+1
	return function(n)
		x=x*48271%2147483647
		return x%n+1
	end
end
-- The list: 12 entries { key, stars, price }, best first. owned(key) (optional) lets the
-- NEW slots look for cards you haven't got; the server saves the list, so buying doesn't change it.
function Data.marketList(userId,period,refreshes,owned)
	local id=math.floor(math.abs(tonumber(userId) or 0))
	local seed=(id%1000003)*7919+(math.floor(tonumber(period) or 0)%1000003)*104729+(math.floor(tonumber(refreshes) or 0))*15485863
	local rand=marketRandom(seed)
	for _=1,6 do rand(2) end
	local five=rand(1000)<=Data.MARKET_FIVE_STAR*1000
	local list,used={},{}
	for i,stars in ipairs(Data.MARKET_SLOTS) do
		if five and i==#Data.MARKET_SLOTS then stars={5} end
		local size=0
		for _,s in ipairs(stars) do size+=#(marketPools[s] or {}) end
		local pick
		for _=1,60 do
			local n=rand(size)
			local e
			for _,s in ipairs(stars) do
				local pool=marketPools[s] or {}
				if n<=#pool then e=pool[n] break end
				n-=#pool
			end
			if e and not used[e.key] then
				pick=pick or e -- anything will do if nothing new turns up
				if not (Data.MARKET_NEW_SLOTS[i] and owned and owned(e.key)) then pick=e break end
			end
		end
		if pick then
			used[pick.key]=true
			table.insert(list,{key=pick.key,stars=pick.stars,price=Data.MARKET_PRICES[pick.stars]})
		end
	end
	table.sort(list,function(a,b)
		if a.stars~=b.stars then return a.stars>b.stars end
		return a.key<b.key
	end)
	return list
end

-- ROBUX SHOP. Made on Mark's game in Dec 2026. Roblox holds the real prices; the price here
-- is only shown if Roblox can't be asked. random = it leads to packs (Roblox's paid random
-- item rules: odds shown first, and blocked where the law says so).
Data.SHOP={
	products={
		-- Packs are coins only now (Mark, 18 Dec 2026): retired = not sold. Kept so a purchase
		-- already under way is still handed over.
		{key="pack1",id=3747419413,name="1 STICKER PACK",packs=1,price=25,random=true,retired=true},
		{key="pack5",id=3747419455,name="5 STICKER PACKS",packs=5,price=99,random=true,retired=true},
		-- Coins are earned by playing, never bought (Mark, 19 Dec 2026: Robux = looks only). Retired
		-- the same way, ids kept so a purchase already under way is still handed over.
		{key="coins500",id=3747419457,name="500 COINS",coins=500,price=99,random=true,retired=true},
		{key="coins1200",id=3747419463,name="1,200 COINS",coins=1200,price=199,random=true,retired=true},
	},
	passes={
		{key="goldKit",id=2132726323,name="GOLD KIT COLOURS",price=75,about="Gold, silver, black and hot pink for your kits."},
		{key="pitch",id=2128812533,name="PITCH PATTERNS",price=75,about="Diagonal, rings and diamond mowing on your pitch."},
		{key="fireworks",id=2130446511,name="GOAL FIREWORKS",price=99,about="Fireworks over your ground when you score at home."},
	},
	-- Goal celebrations: a fast forward for one you'd otherwise unlock by scoring goals.
	-- Looks only. Shown on the CELEBRATIONS screen, not in the SHOP list.
	-- TODO: Mark/Claude make this developer product and put its id here (0 = no buy button).
	celebration={key="celeb",id=3747466966,name="UNLOCK A CELEBRATION",price=49},
}
-- LOOKS SHOP (Mark, 19 Dec 2026: "Robux = looks only"). Everything here is looks only: nothing
-- in it ever changes a stat, a pack or coins. ONE PRICE TABLE: change a price here AND on the
-- Creator Dashboard (Roblox holds the real price; this one is shown if Roblox can't be asked).
-- id = the developer product id (0 = not made yet: shown, no BUY button). icon = the uploaded
-- shop picture ("" = a coloured tile with the name). art = the picture in the repo to upload.
-- soon = not built yet: shown as COMING SOON and never sold, whatever the id says.
-- slot = what it's worn as: one item per slot is in use at a time (pick it in the LOOKS SHOP).
-- words = it carries your own words ("ads" or "stand"), filtered by Roblox before anyone sees them.
-- Mark keeps the keys forever (they're saved); add new items at the end of a tab.
Data.LOOKS={
	tabs={"STADIUM","KITS","CARDS","PLAYER","GOALS","BUNDLES"},
	items={
		-- STADIUM MAKEOVER: everyone at your ground sees it
		{key="paintClub",tab="STADIUM",slot="paint",name="CLUB COLOUR PAINT",price=49,id=3747985139,icon="",art="assets/robux-looks/icons/stand-metallic.png",about="Stands in your club colour, roofs in your second colour."},
		{key="paintStripes",tab="STADIUM",slot="paint",name="STRIPED STANDS",price=75,id=3747985242,icon="",art="assets/robux-looks/icons/stand-stripes.png",about="Every row of the stands striped in your two colours."},
		{key="paintChequers",tab="STADIUM",slot="paint",name="CHEQUERED STANDS",price=75,id=3747985247,icon="",art="assets/robux-looks/icons/stand-chequers.png",about="Seats and roofs in a big chequerboard."},
		{key="finishMetallic",tab="STADIUM",slot="finish",name="METALLIC FINISH",price=99,id=3747985255,icon="",art="assets/robux-looks/icons/liquid-silver.png",about="Shiny metal stands, roofs and pillars."},
		{key="finishNeon",tab="STADIUM",slot="finish",name="NEON FINISH",price=99,id=3747985337,icon="",art="assets/robux-looks/icons/stand-neon.png",about="Glowing pillars, roof edges and name band."},
		{key="mosaic",tab="STADIUM",slot="mosaic",name="SEAT MOSAIC",price=99,id=3747985341,icon="",art="assets/robux-looks/icons/terraces.png",about="Your badge picked out in the seats of the main stand."},
		{key="adBoards",tab="STADIUM",slot="ads",words="ads",name="YOUR OWN AD BOARDS",price=75,id=3747985344,icon="",art="assets/robux-looks/icons/ad-board.png",about="Your own words on the boards round the pitch."},
		{key="nameSign",tab="STADIUM",slot="sign",name="BIG NAME SIGN",price=49,id=3747985427,icon="",art="assets/robux-looks/icons/banner.png",about="Your club's name in lights over the entrance."},
		{key="flags",tab="STADIUM",slot="flags",name="FLAGS & BANNERS",price=49,id=3747985429,icon="",art="assets/robux-looks/icons/flag.png",about="Flags on the roofs and banners on the stands."},
		{key="extraLights",tab="STADIUM",slot="towers",name="EXTRA FLOODLIGHTS",price=75,id=3747985435,icon="",art="assets/ui/match-shop/floodlights.png",about="Two more floodlight towers. Looks the business."},
		{key="colourLights",tab="STADIUM",slot="lightColour",name="COLOURED FLOODLIGHTS",price=99,id=3747985512,icon="",art="assets/robux-looks/icons/laser.png",about="Floodlights that shine in your club colours."},
		{key="lightShow",tab="STADIUM",slot="lightShow",name="KICK-OFF LIGHT SHOW",price=125,id=3747985517,icon="",art="assets/robux-looks/icons/pulse.png",about="Lights sweep the stands at kick-off and after your goals."},
		{key="ledRoof",tab="STADIUM",slot="led",name="LED ROOF STRIP",price=49,id=3747985524,icon="",art="assets/robux-looks/icons/circuit.png",about="A glowing strip in your colours round the roofs."},
		{key="preFireworks",tab="STADIUM",slot="preFireworks",name="PRE-MATCH FIREWORKS",price=99,id=3747985590,icon="",art="assets/robux-looks/icons/firework.png",about="Fireworks over the roof as the teams come out."},
		{key="flares",tab="STADIUM",slot="flares",name="SMOKE FLARES",price=75,id=3747985593,icon="",art="assets/robux-looks/icons/smoke-flare.png",about="Smoke in your club colours in your end at kick-off."},
		{key="tifo",tab="STADIUM",slot="tifo",name="TIFO",price=125,id=3747985596,icon="",art="assets/robux-looks/icons/tifo.png",about="A giant flag with your badge over the main stand."},
		{key="statue",tab="STADIUM",slot="statue",name="LEGEND STATUE",price=150,id=3747985663,icon="",art="assets/robux-looks/icons/legend-plinth.png",about="A gold statue of your best LEGEND outside the ground."},
		{key="arch",tab="STADIUM",slot="arch",name="ENTRANCE ARCH",price=99,id=3747985669,icon="",art="assets/robux-looks/icons/entrance-arch.png",about="A grand arch over the way in, with your club's name."},
		{key="standName",tab="STADIUM",slot="standName",words="stand",name="NAME A STAND",price=99,id=3747985676,icon="",art="assets/robux-looks/icons/banner.png",about="Your words on the main stand, and in the match commentary."},
		{key="scarfWall",tab="STADIUM",slot="scarves",name="SCARF WALL",price=49,id=0,icon="",art="assets/robux-looks/icons/scarf.png",about="A wall of scarves in your colours.",soon=true},
		{key="tunnel",tab="STADIUM",slot="tunnel",name="SMOKE-CANNON TUNNEL",price=99,id=0,icon="",art="assets/robux-looks/icons/smoke-puff.png",about="The teams come out through a tunnel with smoke cannons.",soon=true},
		-- MASCOTS: ChatGPT's six (art/club-mascots-collection), in your club colours, waving at your ground
		{key="mascotBear",tab="STADIUM",slot="mascot",mascot="bear",name="BEAR MASCOT",price=99,id=3747985747,icon="",art="assets/ui/match-shop/bear.png",about="Wanders round your ground waving at everyone."},
		{key="mascotSeagull",tab="STADIUM",slot="mascot",mascot="seagull",name="SEAGULL MASCOT",price=99,id=3747985749,icon="",art="assets/ui/match-shop/seagull.png",about="Wanders round your ground waving (one eye on the chips)."},
		{key="mascotBulldog",tab="STADIUM",slot="mascot",mascot="bulldog",name="BULLDOG MASCOT",price=99,id=3747985753,icon="",art="assets/ui/match-shop/bulldog.png",about="Wanders round your ground waving at everyone."},
		{key="mascotSheep",tab="STADIUM",slot="mascot",mascot="sheep",name="SHEEP MASCOT",price=99,id=3747985824,icon="",art="assets/ui/match-shop/sheep.png",about="Wanders round your ground waving at everyone."},
		{key="mascotBadger",tab="STADIUM",slot="mascot",mascot="badger",name="BADGER MASCOT",price=99,id=3747985827,icon="",art="assets/ui/match-shop/badger.png",about="Wanders round your ground waving at everyone."},
		{key="mascotFox",tab="STADIUM",slot="mascot",mascot="fox",name="FOX MASCOT",price=99,id=3747985835,icon="",art="assets/ui/match-shop/fox.png",about="Wanders round your ground waving at everyone."},
		-- KITS: the Kit Studio stays free; these are extras (the two passes are the old SHOP passes)
		{key="kitGold",tab="KITS",pass="goldKit",name="GOLD KIT COLOURS",price=75,icon="",art="assets/ui/match-shop/gold-kit-colours.png",about="Gold, silver, black and hot pink for your kits."},
		{key="kitPitch",tab="KITS",pass="pitch",name="PITCH PATTERNS",price=75,icon="",art="assets/ui/match-shop/pitch-patterns.png",about="Diagonal, rings and diamond mowing on your pitch."},
		{key="kitFlash",tab="KITS",name="FLASH KIT PACK",price=99,id=0,icon="",art="assets/robux-looks/icons/flash-pack.png",about="Six flash chest patterns for the Kit Studio.",soon=true},
		{key="kitNeon",tab="KITS",name="NEON KIT PACK",price=99,id=0,icon="",art="assets/robux-looks/icons/neon-pack.png",about="Six neon patterns and glowing colours.",soon=true},
		{key="kitRetro",tab="KITS",name="RETRO KIT PACK",price=99,id=0,icon="",art="assets/robux-looks/icons/retro-pack.png",about="Six retro designs with old-school collars.",soon=true},
		-- CARDS: a frame round every sticker in your album, and on the trade table
		{key="frameGold",tab="CARDS",slot="frame",frame="gold",name="GOLD FRAME",price=49,id=3747985931,icon="",art="assets/robux-looks/icons/gold.png",image="",about="A gold border round your stickers."},
		{key="frameFlaming",tab="CARDS",slot="frame",frame="flaming",name="FLAMING FRAME",price=75,id=3747985939,icon="",art="assets/robux-looks/icons/flaming.png",image="",about="Your stickers on fire (not really)."},
		{key="frameIce",tab="CARDS",slot="frame",frame="ice",name="ICE FRAME",price=75,id=3747985947,icon="",art="assets/robux-looks/icons/ice.png",image="",about="Frosty borders round your stickers."},
		{key="frameLightning",tab="CARDS",slot="frame",frame="lightning",name="LIGHTNING FRAME",price=75,id=3747986038,icon="",art="assets/robux-looks/icons/lightning.png",image="",about="Crackling lightning round your stickers."},
		{key="frameDiamond",tab="CARDS",slot="frame",frame="diamond",name="DIAMOND FRAME",price=99,id=3747986043,icon="",art="assets/robux-looks/icons/diamond.png",image="",about="Sparkling diamond borders."},
		{key="frameRainbow",tab="CARDS",slot="frame",frame="rainbow",name="RAINBOW FRAME",price=99,id=3747986048,icon="",art="assets/robux-looks/icons/rainbow.png",image="",about="Every colour of the rainbow, turning slowly."},
		-- PLAYER: your own avatar walking about the world
		{key="bootsCherry",tab="PLAYER",slot="boots",boots={220,30,60},name="CHERRY BOOTS",price=25,id=3747986130,icon="rbxassetid://94074320006348",art="assets/robux-looks/icons/cherry.png",about="Bright red boots for walking about."},
		{key="bootsCitrus",tab="PLAYER",slot="boots",boots={255,200,40},name="CITRUS BOOTS",price=25,id=3747986136,icon="rbxassetid://102670515770281",art="assets/robux-looks/icons/citrus.png",about="Lemon-yellow boots."},
		{key="bootsCobalt",tab="PLAYER",slot="boots",boots={40,80,220},name="COBALT BOOTS",price=25,id=3747986145,icon="rbxassetid://79861593559449",art="assets/robux-looks/icons/cobalt.png",about="Deep blue boots."},
		{key="bootsOnyx",tab="PLAYER",slot="boots",boots={25,25,30},name="ONYX BOOTS",price=25,id=3747986222,icon="rbxassetid://106977931032356",art="assets/robux-looks/icons/onyx.png",about="Classic black boots."},
		{key="bootsOrchid",tab="PLAYER",slot="boots",boots={190,90,220},name="ORCHID BOOTS",price=25,id=3747986225,icon="rbxassetid://116123275026676",art="assets/robux-looks/icons/orchid.png",about="Purple boots."},
		{key="bootsPearl",tab="PLAYER",slot="boots",boots={240,240,235},name="PEARL BOOTS",price=25,id=3747986231,icon="rbxassetid://116825950186357",art="assets/robux-looks/icons/pearl.png",about="Pearly white boots."},
		{key="bootsGlowAqua",tab="PLAYER",slot="boots",boots={60,240,230},glow=true,name="GLOW AQUA BOOTS",price=49,id=3747986315,icon="rbxassetid://99591629876201",art="assets/robux-looks/icons/glow-aqua.png",about="Boots that glow aqua in the dark."},
		{key="bootsGlowLime",tab="PLAYER",slot="boots",boots={150,255,60},glow=true,name="GLOW LIME BOOTS",price=49,id=3747986322,icon="rbxassetid://95615429791807",art="assets/robux-looks/icons/glow-lime.png",about="Boots that glow lime in the dark."},
		{key="hairCrew",tab="PLAYER",slot="hair",name="CREW CUT",price=49,id=0,icon="",art="assets/robux-looks/icons/crew.png",about="A neat crew cut.",soon=true},
		{key="hairQuiff",tab="PLAYER",slot="hair",name="QUIFF",price=49,id=0,icon="",art="assets/robux-looks/icons/quiff.png",about="A big quiff.",soon=true},
		{key="hairMohawk",tab="PLAYER",slot="hair",name="MOHAWK",price=49,id=0,icon="",art="assets/robux-looks/icons/mohawk.png",about="A mohawk in your club colour.",soon=true},
		{key="hairBuns",tab="PLAYER",slot="hair",name="DOUBLE BUNS",price=49,id=0,icon="",art="assets/robux-looks/icons/double-buns.png",about="Two buns on top.",soon=true},
		-- GOALS: when you score at home, everyone at your ground sees it
		{key="goalSmoke",tab="GOALS",slot="goalfx",goalfx="smoke",name="GOAL SMOKE",price=49,id=3747986330,icon="",art="assets/robux-looks/icons/smoke-puff.png",about="Clouds of smoke in your colours when you score."},
		{key="goalLightning",tab="GOALS",slot="goalfx",goalfx="lightning",name="GOAL LIGHTNING",price=75,id=3747986409,icon="",art="assets/robux-looks/icons/bolt.png",about="Lightning bolts over the goal when you score."},
		{key="goalConfetti",tab="GOALS",slot="goalfx",goalfx="confetti",name="GOAL CONFETTI",price=49,id=3747986413,icon="",art="assets/robux-looks/icons/confetti.png",about="Confetti everywhere when you score."},
		{key="goalFireworks",tab="GOALS",pass="fireworks",name="GOAL FIREWORKS",price=99,icon="",art="assets/ui/match-shop/goal-fireworks.png",about="Fireworks over your ground when you score at home."},
		{key="goalCeleb",tab="GOALS",celebration=true,name="UNLOCK A CELEBRATION",price=49,icon="",art="assets/ui/match-shop/celebration-bundle.png",about="A goal celebration now, instead of waiting to unlock it."},
	},
	-- Bundles: cheaper than buying the items one by one. Refused if you already own so much of
	-- one that buying the rest separately would cost less.
	bundles={
		{key="bundleMatchday",name="MATCHDAY BUNDLE",price=199,id=3747986417,icon="",art="assets/ui/match-shop/floodlights.png",items={"colourLights","preFireworks","flares"},about="Coloured floodlights, pre-match fireworks and smoke flares."},
		{key="bundleMakeover",name="STADIUM MAKEOVER",price=249,id=3747986517,icon="",art="assets/ui/match-shop/stands.png",items={"paintStripes","finishMetallic","ledRoof","flags","nameSign"},about="Striped stands, metal finish, LED roof, flags and a name sign."},
		{key="bundleGoalParty",name="GOAL PARTY",price=225,id=3747986522,icon="",art="assets/robux-looks/icons/confetti.png",items={"goalSmoke","goalLightning","goalConfetti","lightShow"},about="All three goal effects and the light show."},
		{key="bundleFrames",name="FRAME COLLECTION",price=349,id=3747986525,icon="",art="assets/robux-looks/icons/rainbow.png",items={"frameGold","frameFlaming","frameIce","frameLightning","frameDiamond","frameRainbow"},about="All six card frames."},
		{key="bundleBoots",name="BOOT ROOM",price=199,id=3747986594,icon="rbxassetid://99591629876201",art="assets/robux-looks/icons/glow-aqua.png",items={"bootsCherry","bootsCitrus","bootsCobalt","bootsOnyx","bootsOrchid","bootsPearl","bootsGlowAqua","bootsGlowLime"},about="All eight pairs of boots."},
		{key="bundleMascots",name="MASCOT SQUAD",price=399,id=3747986600,icon="",art="assets/mascots/FCG-Mascot-Collection.jpg",items={"mascotBear","mascotSeagull","mascotBulldog","mascotSheep","mascotBadger","mascotFox"},about="All six mascots. Swap who's out on matchday."},
	},
	-- STADIUM UPGRADES for Robux (Mark): each level can be built with coins OR Robux. One developer
	-- product per level. Gate money is gone, so a ground is pride and looks only. A level bought with
	-- Robux never counts for an achievement that pays coins (Achievements: profile.looks.robuxGround).
	upgrades={
		stands={{id=3747986603,price=49},{id=3747986671,price=75},{id=3747986675,price=99},{id=3747986680,price=149}},
		lights={{id=3747986749,price=49},{id=3747986751,price=99}},
		screen={{id=3747986753,price=75}},
		shop={{id=3747986820,price=49},{id=3747986825,price=75}},
	},
	-- never sold for Robux, because they earn coins (their products above stay listed so a receipt already on its way still counts)
	coinsOnly={shop=true,stands=true},
	TRY_SECONDS=45, -- TRY: see it at your ground (or on you) this long before buying
	WORDS_MIN=3,WORDS_MAX=28, -- your own words on ad boards / a stand
	-- Filled in by the client (StickerBook / LooksShop): draws your card frame on a sticker.
	decorate=nil,
}
Data.LOOKS.BY_KEY={}
for _,x in ipairs(Data.LOOKS.items) do Data.LOOKS.BY_KEY[x.key]=x end
for _,x in ipairs(Data.LOOKS.bundles) do x.tab="BUNDLES" x.bundle=true Data.LOOKS.BY_KEY[x.key]=x end
-- ALL_SOON (Mark, 22 Dec 2026: "disable the looks shop let it open but just mark eveything as coming soon"):
-- every look shows COMING SOON, can't be bought, tried or used, and nothing is put on grounds or boots.
-- Owned looks stay in the save. Set to false to switch the shop back on.
Data.LOOKS.ALL_SOON=true
if Data.LOOKS.ALL_SOON then
	for _,x in pairs(Data.LOOKS.BY_KEY) do x.soon=true end
end
-- The FEATURED item this week (weeks since 1970, UTC): every sellable item takes a turn, in order.
-- No discount and no countdown: it's just first in the shop.
function Data.LOOKS.featured(week)
	local list={}
	for _,x in ipairs(Data.LOOKS.items) do
		if not x.soon and not x.pass and not x.celebration then table.insert(list,x) end
	end
	if #list==0 then return nil end
	return list[(math.floor(week)%#list)+1]
end

Data.FREE_KIT_COLOURS=12 -- the first 12 are free; 13 to 16 (★) need the Gold Kit Colours pass; everything added after them is free too
Data.PASS_KIT_COLOURS={[13]=true,[14]=true,[15]=true,[16]=true}
function Data.kitColourFree(i) return not Data.PASS_KIT_COLOURS[i] end
Data.FREE_PITCHES=3 -- pitch patterns after this need the Pitch Patterns pass
Data.colours={{0,190,190},{240,55,56},{31,86,210},{255,197,0},{240,245,250},{26,34,54},{0,142,65},{143,69,208}}
Data.mascots={"Fox","Owl","Bee","Ram","Cat","Bat","Football","Rocket","Star","Cup","Anchor","Paw","Bolt","Skull","Flame","Duck","None","Ship","Castle","Hammers","Wings","Oak","Bridge","Peaks","Rose","Lion","Shark","Bull","Wolf","Crown","Shield Ball","Magpie",
 -- 33 = your own initials, the rest are pictures (Badge.marks); add new ones to the end, never renumber
 "Initials","Dragon","Eagle","Tiger","Bear","Elephant","Gorilla","Crocodile","Snake","Dinosaur","Unicorn","Horse","Panda","Monkey","Frog","Penguin","Octopus","Dolphin","Crab","Butterfly","Parrot","Robot","Alien","Ghost","Pirates","Trophy","Diamond","Volcano","Rainbow","Shamrock","Snowflake","Pizza","Gamepad","Drum","Swords",
 -- 68 and up: GPT's crests (Badge.crests from the tenth on, same order)
 "Lion","Wolf","Stag","Bull","Fox","Boar","Ram","Hare","Lynx","Owl","Swan","Raven","Falcon","Heron","Rooster","Swallow","Peacock","Pelican","Anchor","Ship","Lighthouse","Salmon","Wave","Dolphin","Octopus","Seahorse","Wheel","Castle","Bridge","Windmill","Cathedral","Train","Gate","Peaks","Temple","Mill","Oak","Rose","Thistle","Fleur de Lis","Maple","Pine","Sunflower","Wheat","Acorn","Hammers","Anvil","Pit Wheel","Gear","Keys","Harp","Quill","Pickaxes","Torch","Cranes","City Hall","Liner","Cliffs","Round Tower","Clock","Museum","Knot","Basalt","Football","Boot","Gloves","Flag","Whistle","Floodlights","Winged Ball","Medal","Shirt","Crown","Knight","Compass","Sun","Crescent","Lightning","Longship","Horn","Bow","Fiddle","Drum","Lyre","Book","Lantern","Bell","Spinning Wheel","Thread","Jug","Goal","Flags","Grandstand","Laurel","Stopwatch","Running Shoe","Chevrons","Fireball","Cap"}
Data.places={"Harbour","Orchard","Riverside","Lantern","Meadow","Summit","Willow","Belfast"}
Data.ends={"Park","Road","Arena","Ground","Field"}
Data.patterns={"stripes","sash","hoops","plain"}
Data.options={home=8,away=8,trim=8,seats=8,badge=#Data.mascots,place=8,suffix=5,pitch=6,pattern=4,shape=16,backdrop=16,edge=6,plate=6,word=12,suffixId=8,lettering=4,laurel=13,ribbon=13,plaque=4}
Data.kitSlots={"home","away","keeper"}
Data.kitColours={"Teal","Scarlet","Royal blue","Gold","Ice white","Midnight","Grass green","Violet","Tangerine","Sky blue","Claret","Forest","★ Real gold","★ Silver","★ Black","★ Hot pink"}
Data.kitPalette={table.unpack(Data.colours)}
for _,c in ipairs({{255,123,34},{101,193,249},{113,31,51},{16,79,61}}) do table.insert(Data.kitPalette,c) end
-- Gold Kit Colours pass (shop): gold, silver, black, hot pink
for _,c in ipairs({{212,175,55},{196,202,212},{20,20,24},{255,64,160}}) do table.insert(Data.kitPalette,c) end
-- MORE FREE COLOURS (27 Dec, Mark: "very few choices at the very start"). Saves hold the number: only ever add to the end
for _,c in ipairs({{"Pink",{255,170,200}},{"Lime",{170,225,50}},{"Mint",{150,235,200}},{"Lavender",{190,165,240}},
 {"Brown",{150,98,56}},{"Cream",{250,232,190}},{"Stone grey",{130,138,150}},{"Plum",{92,32,110}}}) do
 table.insert(Data.kitColours,c[1]) table.insert(Data.kitPalette,c[2])
end
-- the order they're shown in: free ones first (new clubs see only these), the ★ ones last
Data.FREE_KIT_LIST,Data.KIT_COLOUR_LIST={},{}
for i in ipairs(Data.kitPalette) do
 if Data.kitColourFree(i) then table.insert(Data.FREE_KIT_LIST,i) table.insert(Data.KIT_COLOUR_LIST,i) end
end
for i in ipairs(Data.kitPalette) do if not Data.kitColourFree(i) then table.insert(Data.KIT_COLOUR_LIST,i) end end
-- the ready-made kits a new club picks from, eight to a page: { shirt, 2nd colour, shorts, pattern }. Free colours only, no real club's strip
Data.STARTER_KITS={
 {2,4,6,1},{3,9,3,2},{1,6,6,3},{4,6,6,8},{8,4,8,9},{9,6,9,5},{12,4,12,7},{10,11,11,14},
 {17,6,6,9},{18,24,24,12},{5,1,1,24},{6,9,6,17},{19,24,24,3},{20,6,20,10},{22,21,21,7},{8,19,8,41},
 {11,22,11,20},{3,18,3,27},{9,5,3,39},{23,4,6,13},{2,6,2,35},{10,24,24,38},{4,3,3,57},{24,17,24,66},
}
-- Saved pattern slots are stable; add new designs to the end.
Data.kitPatterns={"stripes","sash","hoops","plain","checks","retro","pinstripes","halves","chevron","double sash","shoulder yoke","side panels","rail stripe","quarters","diamond","pitch cross","lightning","lower block","staircase","bib","twin stripe","ladder","corner checks","diamond trio","sail","fine hoops","pixel hem","centre box","wing bars","zigzag hem","barcode","tapers","corner flags","goalposts","checker spine","pockets","centre blade","wide sash","crown stripes","diagonal ladder","chequer band","chevron twins","split band","high pocket","offset third","side fade","stepped sash","narrow diamond","split chevron","match sash","offset cross","bar stacks","touchline rails","three crests","parade belt","keeper shield","four diamonds","floodlights","wing stripe","centre dots","split bib","chest vee","racing blocks","pinstripe panels","twin hoops","sunrise","arrow ribbons","denim vent","broken trellis","club ladder","corner sweep","stepped hoop"}
-- the patterns in pages of eight, so you flick through pictures of shirts and never a list of words (every pattern once: tests/kits.lua)
Data.KIT_PATTERN_GROUPS={
 {name="Classics",list={4,1,3,2,8,14,5,7}},
 {name="Stripes",list={21,13,39,31,64,53,45,37}},
 {name="Hoops",list={26,65,6,55,41,43,72,32}},
 {name="Sashes",list={10,38,50,47,40,25,67,19}},
 {name="Zigzags",list={9,42,49,62,30,17,29,66}},
 {name="Diamonds",list={15,24,57,48,60,54,69,23}},
 {name="Sides",list={11,12,46,59,20,61,68,63}},
 {name="Blocks",list={18,27,28,35,36,44,52,71}},
 {name="Fun ones",list={16,22,33,34,51,56,58,70}},
}
Data.kitCollars={"V-neck","Round","Contrast"}
Data.kitSponsors={"None","Pie Time","Boot & Co.","Shin Drop","The Dugout"}
local sponsorLogos={
 [2]={"..###..",".#####.","###.###","#.###.#","#######"},
 [3]={"#......","#......","####...","######.","#######"},
 [4]={"...##..","...##..","..####.",".######",".######"},
 [5]={"..###..",".#...#.","#######","#.#.#.#","#######"},
}
function Data.kitSponsorMark(n)
 local rects={}
 for y,row in ipairs(sponsorLogos[n] or {}) do
  local start
  for x=1,8 do
   if row:sub(x,x)=="#" then start=start or x
   elseif start then
    rects[#rects+1]={(start+x-9)/2*.073,(3-y)*.041,(x-start)*.073,.041}
    start=nil
   end
  end
 end
 return rects
end
local kitLimits={shirt=#Data.kitPalette,trim=#Data.kitPalette,shorts=#Data.kitPalette,socks=#Data.kitPalette,
 sleeves=#Data.kitPalette,pattern=#Data.kitPatterns,collar=#Data.kitCollars,sponsor=#Data.kitSponsors}
local function cleanKit(raw,base)
 local kit={}
 for k,max in pairs(kitLimits) do
  local v=type(raw)=="table" and raw[k]
  kit[k]=type(v)=="number" and v%1==0 and v>=1 and v<=max and v or base[k]
 end
 return kit
end
-- Normalized chest decals, shared by the rotating preview and moving match actors.
local kitExtraPanels={
 ["rail stripe"]={{0,0,0.228,0.94},{-0.17,0,0.036,0.94},{0.17,0,0.036,0.94}},
 ["quarters"]={{-0.245,0.245,0.486,0.486},{0.245,-0.245,0.486,0.486}},
 ["diamond"]={{0,0.035,0.43,0.43,45}},
 ["pitch cross"]={{0,0,0.92,0.135},{0,0.257,0.142,0.38},{0,-0.257,0.142,0.38}},
 ["lightning"]={{-0.165,0.21,0.425,0.08,-40},{-0.091,0.025,0.21,0.08,39},{0.027,-0.188,0.5,0.08,-40}},
 ["lower block"]={{0,-0.245,0.97,0.31},{0,-0.445,0.97,0.045}},
 ["staircase"]={{-0.365,-0.35,0.238,0.27},{-0.121,-0.3,0.25,0.37},{0.122,-0.24,0.25,0.49},{0.365,-0.18,0.238,0.61}},
 ["bib"]={{0,0.215,0.63,0.335},{0,0.035,0.38,0.055}},
 ["twin stripe"]={{-0.22,0,0.24,0.96},{0.22,0,0.24,0.96}},
 ["ladder"]={{-0.3,0,0.085,0.92},{0.045,0.29,0.61,0.067},{0.045,0.1,0.61,0.067},{0.045,-0.09,0.61,0.067},{0.045,-0.28,0.61,0.067}},
 ["corner checks"]={{0.215,0.35,0.125,0.125},{0.34,0.225,0.125,0.125},{-0.215,-0.225,0.125,0.125},{-0.34,-0.35,0.125,0.125}},
 ["diamond trio"]={{-0.246,0.12,0.199,0.199,45},{0,0.12,0.2,0.2,45},{0.246,0.12,0.199,0.199,45}},
 ["sail"]={{0.153,-0.103,0.545,0.275,-28}},
 ["fine hoops"]={{0,-0.36,0.96,0.055},{0,-0.18,0.96,0.055},{0,0,0.96,0.055},{0,0.18,0.96,0.055},{0,0.36,0.96,0.055}},
 ["pixel hem"]={{0,-0.398,0.96,0.18},{-0.348,-0.272,0.112,0.075},{-0.174,-0.242,0.112,0.135},{0,-0.213,0.112,0.19},{0.174,-0.242,0.112,0.135},{0.348,-0.272,0.112,0.075}},
 ["centre box"]={{0,0.214,0.5,0.065},{0,-0.214,0.5,0.065},{-0.216,0,0.067,0.37},{0.216,0,0.067,0.37}},
 ["wing bars"]={{-0.308,0.258,0.237,0.082,-30},{0.308,0.258,0.237,0.082,30},{-0.32,0.102,0.205,0.066,-30},{0.32,0.102,0.205,0.066,30}},
 ["zigzag hem"]={{-0.253,-0.233,0.255,0.075,31},{-0.042,-0.233,0.255,0.075,-31},{0.169,-0.233,0.255,0.075,31}},
 ["barcode"]={{-0.343,0.027,0.046,0.39},{-0.253,0.027,0.074,0.39},{-0.141,0.027,0.102,0.39},{0,0.027,0.12,0.39},{0.141,0.027,0.102,0.39},{0.253,0.027,0.074,0.39},{0.343,0.027,0.046,0.39}},
 ["tapers"]={{0,0.267,0.84,0.086},{0,0.106,0.62,0.086},{0,-0.055,0.4,0.086},{0,-0.216,0.18,0.086}},
 ["corner flags"]={{-0.35,0.375,0.25,0.073},{-0.438,0.253,0.075,0.171},{0.35,0.375,0.25,0.073},{0.438,0.253,0.075,0.171},{-0.35,-0.375,0.25,0.073},{-0.438,-0.253,0.075,0.171},{0.35,-0.375,0.25,0.073},{0.438,-0.253,0.075,0.171}},
 ["goalposts"]={{-0.282,-0.024,0.09,0.82},{0.282,-0.024,0.09,0.82},{0,0.25,0.476,0.09}},
 ["checker spine"]={{-0.103,0.3,0.204,0.191},{0.103,0.1,0.204,0.191},{-0.103,-0.1,0.204,0.191},{0.103,-0.3,0.204,0.191}},
 ["pockets"]={{-0.315,-0.17,0.27,0.23},{0.315,-0.17,0.27,0.23}},
 ["centre blade"]={{0,.29,.095,.38},{0,-.02,.16,.24},{0,-.313,.254,.34}},
 ["wide sash"]={{0,0,.82,.19,30}},
 ["crown stripes"]={{-.29,.33,.094,.31},{-.145,.265,.094,.44},{0,.18,.094,.61},{.145,.265,.094,.44},{.29,.33,.094,.31}},
 ["diagonal ladder"]={{-.06,.27,.567,.054,25},{0,.084,.64,.057,25},{.06,-.102,.67,.057,25},{.074,-.29,.516,.051,25}},
 ["chequer band"]={{-.375,.082,.25,.16},{.125,.082,.25,.16},{-.125,-.082,.25,.16},{.375,-.082,.25,.16}},
 ["chevron twins"]={{-.198,.285,.435,.055,-23},{.198,.285,.435,.055,23},{-.198,.085,.435,.055,-23},{.198,.085,.435,.055,23}},
 ["split band"]={{-.242,.145,.48,.21},{.242,-.145,.48,.21}},
 ["high pocket"]={{-.302,.232,.27,.227},{-.302,.08,.178,.054}},
 ["offset third"]={{.326,0,.316,.97},{-.28,0,.051,.97}},
 ["side fade"]={{-.377,0,.223,.2},{-.413,.195,.151,.19},{-.413,-.195,.151,.19},{-.452,.381,.073,.18},{-.452,-.381,.073,.18},{.421,0,.133,.97}},
 ["stepped sash"]={{-.334,.276,.205,.2},{-.168,.138,.205,.2},{0,0,.205,.2},{.168,-.138,.205,.2},{.334,-.276,.205,.2}},
 ["narrow diamond"]={{0,.01,.24,.24,45},{0,.277,.15,.15,45},{0,-.255,.15,.15,45}},
 ["split chevron"]={{-.245,.215,.39,.115,-30},{.245,-.105,.39,.115,30}},
 ["match sash"]={{0,.07,.8,.048,-29},{.085,-.082,.79,.15,-29}},
 ["offset cross"]={{.19,0,.108,.91},{-.174,.225,.61,.09},{.365,.225,.225,.09}},
 ["bar stacks"]={{-.235,.243,.42,.103},{-.235,.098,.42,.103},{-.235,-.047,.42,.103},{.235,-.098,.42,.103},{.235,-.243,.42,.103},{.235,-.388,.42,.103}},
 ["touchline rails"]={{-.42,.03,.06,.87},{.42,.03,.06,.87},{0,-.42,.9,.054},{-.318,-.09,.08,.56},{.318,-.09,.08,.56}},
 ["three crests"]={{-.345,.227,.12,.12,45},{0,.227,.2,.2,45},{.345,.227,.12,.12,45},{-.19,.222,.13,.031},{.19,.222,.13,.031}},
 ["parade belt"]={{0,.036,.95,.16},{0,.165,.95,.026},{0,-.093,.95,.026},{0,-.205,.21,.09}},
 ["keeper shield"]={{0,.27,.35,.16},{0,.12,.45,.14},{0,-.05,.36,.19},{0,-.21,.23,.13}},
 ["four diamonds"]={{-.183,.194,.235,.235,45},{.183,.194,.235,.235,45},{-.183,-.181,.235,.235,45},{.183,-.181,.235,.235,45}},
 ["floodlights"]={{-.3,.294,.105,.285,-23},{0,.315,.1,.31},{.3,.294,.105,.285,23},{-.332,-.227,.1,.22,22},{.332,-.227,.1,.22,-22}},
 ["wing stripe"]={{-.318,.077,.184,.528,13},{.318,.077,.184,.528,-13}},
 ["centre dots"]={{0,.331,.115,.115,45},{0,.151,.067,.067,45},{0,-.016,.115,.115,45},{0,-.18,.067,.067,45},{0,-.348,.115,.115,45}},
 ["split bib"]={{-.188,.277,.34,.36},{.188,.235,.34,.258}},
 ["chest vee"]={{-.183,.207,.401,.043,-35},{.183,.207,.401,.043,35},{-.147,.089,.319,.045,-35},{.147,.089,.319,.045,35},{0,-.052,.073,.073,45}},
 ["racing blocks"]={{-.37,.27,.169,.351},{-.219,-.054,.112,.887},{-.367,-.377,.17,.207},{.402,.301,.102,.321},{.402,-.297,.102,.333}},
 ["pinstripe panels"]={{-.3,.01,.038,.96},{-.177,.01,.038,.96},{.177,.01,.038,.96},{.3,.01,.038,.96},{0,.252,.13,.46}},
 ["twin hoops"]={{0,.194,.96,.173},{0,-.194,.96,.173},{0,.35,.42,.048},{0,-.35,.42,.048}},
 ["sunrise"]={{0,.247,.19,.11},{0,.137,.39,.111},{0,.026,.54,.111},{0,-.085,.76,.111}},
 ["arrow ribbons"]={{-.235,.172,.35,.08,-26},{.087,.158,.35,.08,26},{-.071,-.139,.35,.08,-26},{.25,-.153,.35,.08,26}},
 ["denim vent"]={{-.345,0,.244,.94},{-.154,.335,.118,.271},{-.154,-.341,.118,.26},{.359,.002,.224,.48}},
 ["broken trellis"]={{-.226,.24,.31,.064,36},{.226,.24,.31,.064,-36},{-.226,-.24,.31,.064,-36},{.226,-.24,.31,.064,36},{0,0,.155,.155,45}},
 ["club ladder"]={{0,.02,.081,.94},{0,.318,.66,.041},{0,.162,.52,.041},{0,.005,.38,.041},{0,-.151,.52,.041},{0,-.308,.66,.041}},
 ["corner sweep"]={{-.31,-.222,.28,.42},{-.118,-.31,.104,.229},{.31,.222,.28,.42},{.118,.31,.104,.229}},
 ["stepped hoop"]={{-.356,.121,.241,.17},{-.128,.046,.218,.17},{.101,-.029,.218,.17},{.343,-.104,.256,.17},{0,-.33,.96,.045}},
}
function Data.kitPanels(pattern)
 local panels={}
 local function add(x,y,w,h,r) table.insert(panels,{x,y,w,h,r or 0}) end
 if pattern=="stripes" then for i=-1,1 do add(i*.32,0,.14,1) end
 elseif pattern=="sash" then add(0,0,1.11,.16,41)
 elseif pattern=="hoops" then for i=-1,1 do add(0,i*.31,1,.15) end
 elseif pattern=="checks" then
  for y=0,3 do for x=0,3 do if (x+y)%2==0 then add((x-1.5)/4,(y-1.5)/4,.25,.25) end end end
 elseif pattern=="retro" then add(0,.12,1,.24) add(0,-.08,1,.07)
 elseif pattern=="pinstripes" then
  for i=-2,2 do add(i*.185,0,.035,.94) end
 elseif pattern=="halves" then add(-.249,0,.49,.98)
 elseif pattern=="chevron" then
  add(-.207,.19,.49,.085,-27) add(.207,.19,.49,.085,27)
 elseif pattern=="double sash" then
  add(-.075,.115,.77,.083,30) add(.075,-.115,.77,.083,30)
 elseif pattern=="shoulder yoke" then
  add(-.329,.382,.322,.176) add(.329,.382,.322,.176) add(0,.308,.336,.06)
 elseif pattern=="side panels" then
  add(-.414,0,.158,.94) add(.414,0,.158,.94)
 elseif pattern=="stripe" then add(0,0,.21,1)
 elseif pattern=="band" then add(0,0,1,.24)
 else
  for _,p in ipairs(kitExtraPanels[pattern] or {}) do add(p[1],p[2],p[3],p[4],p[5]) end
 end
 return panels
end
-- your own words on the badge, tidied (nil = not allowed): up to 16 letters, numbers, spaces and . ' & -
function Data.badgeWords(text)
	if type(text)~="string" then return nil end
	text=text:gsub("%s+"," "):match("^%s*(.-)%s*$")
	if #text<1 or #text>16 or text:find("[^%w %.'&%-]") then return nil end
	return text
end
function Data.style(raw)
	local t={home=1,away=5,trim=4,seats=1,badge=1,place=1,suffix=1,pitch=1,pattern=2,shape=1,backdrop=4,edge=1,plate=1,word=1,suffixId=1,lettering=2,laurel=1,ribbon=1,plaque=1,year=1892}
	for k,max in pairs(Data.options) do
		local n=type(raw)=="table" and raw[k]
		if type(n)=="number" and n%1==0 and n>=1 and n<=max then t[k]=n end
	end
	local function kitColour(index)
		local col=Data.colours[index]
		return col[1]*65536+col[2]*256+col[3]
	end
	local year=type(raw)=="table" and raw.year
	if type(year)=="number" and year%1==0 and year>=1850 and year<=2026 then t.year=year end
	-- Preserve the home and trim colours of badges from older profiles.
	local defaults={field=kitColour(t.home),motif=0x10305C,rim=kitColour(t.trim),symbol=0xFF9F27,detail=0xEC4149}
	for k,fallback in pairs(defaults) do
		local n=type(raw)=="table" and raw[k]
		t[k]=type(n)=="number" and n%1==0 and n>=0 and n<=0xFFFFFF and n or fallback
	end
 local kits=type(raw)=="table" and type(raw.kits)=="table" and raw.kits or {}
 t.kits={}
 for _,slot in ipairs(Data.kitSlots) do
  local keeper=slot=="keeper"
  local c=keeper and 9 or t[slot]
  t.kits[slot]=cleanKit(kits[slot],{shirt=c,trim=keeper and 6 or t.trim,shorts=6,socks=c,sleeves=c,
   pattern=keeper and 4 or t.pattern,collar=1,sponsor=1})
 end
 t.badgeText=type(raw)=="table" and Data.badgeWords(raw.badgeText) or nil
 -- the boots you've bought and put on (their key in the looks shop): only the server's word counts (LooksServer.apply)
 local boots=type(raw)=="table" and type(raw.boots)=="string" and Data.LOOKS.BY_KEY[raw.boots]
 if boots and boots.boots and not boots.soon then t.boots=boots.key end
 return t
end
function Data.strip(t,slot)
 if type(slot)~="string" then slot=slot and "away" or "home" end
 if not t.kits then t=Data.style(t) end
 local k=t.kits[slot] or t.kits.home
 local pattern=Data.kitPatterns[k.pattern]
 local boots=t.boots and Data.LOOKS.BY_KEY[t.boots]
 return {boots=boots and boots.boots and not boots.soon and boots.boots or Data.BLACK_BOOTS,shirt=Data.kitPalette[k.shirt],trim=Data.kitPalette[k.trim],shorts=Data.kitPalette[k.shorts],
  socks=Data.kitPalette[k.socks],sleeves=Data.kitPalette[k.sleeves],pattern=pattern,
  panels=Data.kitPanels(pattern),collar=k.collar,sponsor=k.sponsor>1 and Data.kitSponsors[k.sponsor] or nil,
  sponsorMark=Data.kitSponsorMark(k.sponsor)}
end
-- THE MENUS IN YOUR CLUB'S COLOURS (Mark, 24 Dec): your home shirt and second colour. The darker one makes the panels,
-- the brighter one the main buttons and headings. How dark or bright each part is stays as it always was (measured the
-- way eyes see it), so writing reads the same on every kit. Returns { name = {r,g,b} }.
Data.MENU_LIGHT={bg=.009,rowB=.0133,panel=.0185,rowA=.0205,header=.0275,panel2=.032,tab=.029,alt=.12}
function Data.colourLight(c)
 local function l(x) x=x/255 return x<=.03928 and x/12.92 or ((x+.055)/1.055)^2.4 end
 return .2126*l(c[1])+.7152*l(c[2])+.0722*l(c[3])
end
function Data.menuColours(shirt,trim)
 local light=Data.colourLight
 local function mix(c,to,u) return {c[1]+(to[1]-c[1])*u,c[2]+(to[2]-c[2])*u,c[3]+(to[3]-c[3])*u} end
 local function apart(a,b) return math.abs(a[1]-b[1])+math.abs(a[2]-b[2])+math.abs(a[3]-b[3]) end
 -- the same colour, made exactly this light: darker = towards black; lighter = as bright as it goes, then towards white
 local function at(c,want)
  local top=math.max(c[1],c[2],c[3],1)
  local full={c[1]*255/top,c[2]*255/top,c[3]*255/top}
  local from,to={0,0,0},full
  if light(full)<want then from,to=full,{255,255,255} end
  local lo,hi=0,1
  for _=1,18 do
   local mid=(lo+hi)/2
   if light(mix(from,to,mid))<want then lo=mid else hi=mid end
  end
  return mix(from,to,hi)
 end
 local WHITE={246,247,250}
 local base,accent=shirt,trim
 if light(shirt)>light(trim) then base,accent=trim,shirt end
 if light(accent)<.28 then accent=at(accent,.28) end
 -- one colour twice, or a red/green that would look like the game's "wrong" and "good" colours: white does the shouting
 local r,g,b=accent[1],accent[2],accent[3]
 local alarm=(r>g*1.7 and r>b*1.7 and g<110 and light(accent)<.36) or (g>r*1.45 and g>b*1.45)
 if apart(shirt,trim)<70 or alarm then
  base=alarm and shirt or base -- your shirt's colour, never the second one's (24 Dec: blue shirts with orange got a brown menu)
  accent=WHITE
 end
 -- a hint of the colour is enough in the dark parts: a pure red or yellow glares
 local grey=(base[1]+base[2]+base[3])/3
 local soft=mix(base,{grey,grey,grey},.1)
 local out={accent=accent,sel=light(base)<.3 and at(base,.3) or light(base)>.6 and at(base,.6) or base}
 for k,want in pairs(Data.MENU_LIGHT) do out[k]=at(soft,want) end
 -- the picked button must never look like an ordinary one
 if apart(out.sel,out.accent)<100 then out.sel=accent==WHITE and at(base,.35) or WHITE end
 -- whole numbers, no two the same (the buttons are told apart by their colour)
 local used={}
 for _,k in ipairs({"accent","bg","panel","panel2","rowA","rowB","header","tab","alt","sel"}) do
  local c=out[k]
  local n={math.clamp(math.floor(c[1]+.5),0,255),math.clamp(math.floor(c[2]+.5),0,255),math.clamp(math.floor(c[3]+.5),0,255)}
  while used[table.concat(n," ")] do n[3]=n[3]<255 and n[3]+1 or 0 end
  used[table.concat(n," ")]=true
  out[k]=n
 end
 return out
end
-- Choose a match variant without ever mutating a club template or saved design.
local function shirtDistance(a,b)
 return math.abs(a[1]-b[1])+math.abs(a[2]-b[2])+math.abs(a[3]-b[3])
end
local function minContrast(shirt,others)
 local score=765
 for _,other in ipairs(others) do score=math.min(score,shirtDistance(shirt,other)) end
 return score
end
local function withContrast(kit,alternates,otherShirts)
 if minContrast(kit.shirt,otherShirts)>=135 then return kit end
 for _,alt in ipairs(alternates) do
  if minContrast(alt.shirt,otherShirts)>=135 then return alt end
 end
 local picked,score=kit.shirt,-1
 for i=1,16 do -- (the change shirts opponents have always had; the colours added on 27 Dec are for your own kits)
  local c=Data.kitPalette[i]
  local v=minContrast(c,otherShirts)
  if v>score then picked,score=c,v end
 end
 local copy={}
 for k,v in pairs(kit) do copy[k]=v end
 copy.shirt,copy.sleeves,copy.socks=picked,picked,picked
 if shirtDistance(picked,copy.trim)<135 then
  copy.trim=picked[1]+picked[2]+picked[3]>382 and {26,34,54} or {240,245,250}
 end
 return copy
end
function Data.matchStrips(style,opponent,atHome)
 local ours=Data.strip(style,atHome and "home" or "away")
 local keeper=Data.strip(style,"keeper")
 -- opponent.visiting = another player's team in a live match at your ground: they come in their away strip
 local first,second=opponent.kit or Data.MY_KIT,opponent.awayKit
 if opponent.visiting and second then first,second=second,first end
 local theirs=withContrast(first,{second},{ours.shirt})
 local defaultKeeper=Data.strip(Data.style(),"keeper")
 local otherKeeper=withContrast(opponent.keeperKit or defaultKeeper,{},
  {ours.shirt,theirs.shirt,keeper.shirt})
 return ours,theirs,keeper,otherKeeper
end
function Data.validShirtNumber(n)
 return type(n)=="number" and n%1==0 and n>=1 and n<=99
end
function Data.lineupNumbers(keys,assigned)
 local result,used={},{}
 for i,key in ipairs(keys) do
  local n=assigned[key]
  if Data.validShirtNumber(n) and not used[n] then result[i],used[n]=n,true end
 end
 local nextFree=1
 for i in ipairs(keys) do
  if not result[i] then
   while used[nextFree] do nextFree=nextFree+1 end
   local n=used[i] and nextFree or i
   result[i],used[n]=n,true
  end
 end
 return result
end
local digits={
 ["0"]={"###","#.#","#.#","#.#","###"},["1"]={".#.","##.",".#.",".#.","###"},
 ["2"]={"###","..#","###","#..","###"},["3"]={"###","..#","###","..#","###"},
 ["4"]={"#.#","#.#","###","..#","..#"},["5"]={"###","#..","###","..#","###"},
 ["6"]={"###","#..","###","#.#","###"},["7"]={"###","..#","..#",".#.",".#."},
 ["8"]={"###","#.#","###","#.#","###"},["9"]={"###","#.#","###","..#","###"},
}
function Data.shirtNumberRects(n)
 local out={}
 if not Data.validShirtNumber(n) then return out end
 local str=tostring(n)
 local width=#str*4-1
 local used={}
 for i=1,#str do
  for y,row in ipairs(digits[str:sub(i,i)]) do
   for x=1,3 do if row:sub(x,x)=="#" then used[(i-1)*4+x+y*10]=true end end
  end
 end
 local unit=.118
 for y=1,5 do for x=1,width do
  if used[x+y*10] then
   local w,h=1,1
   while used[x+w+y*10] and x+w<=width do w=w+1 end
   local extend=true
   while y+h<=5 and extend do
    for dx=0,w-1 do if not used[x+dx+(y+h)*10] then extend=false break end end
    if extend then h=h+1 end
   end
   for dy=0,h-1 do for dx=0,w-1 do used[x+dx+(y+dy)*10]=nil end end
   out[#out+1]={(x+(w-1)/2-(width+1)/2)*unit,(3-y-(h-1)/2)*unit,w*unit,h*unit}
  end
 end end
 return out
end
-- YOUR GROUND'S NAME until you type one (Mark, 25 Dec: "the naming convention for the park and stuff is still very confusing": every
-- new club's ground was HARBOUR PARK): the first choice is now your club's own name, "Marley Rovers Park"
function Data.venue(t,club)
	if t.place==1 and type(club)=="string" and club~="" then
		local short=club:gsub("%s+[Ff]%.?[Cc]%.?$","")
		return (short~="" and short or club).." "..Data.ends[t.suffix]
	end
	return Data.places[t.place].." "..Data.ends[t.suffix]
end

-- Club chant pictures for the big screen, by club name: 5 from earlier rounds (Woolves, Glentoe-Ran, Manchester
-- Kitty, Liverpuddle, Manchester Untied) + 16 from matchday-and-supporters. One table for everything:
-- StadiumBuilder.CHANT_SCREENS and StickerBook screens.CHANT_ART point here. Keep captions/sound separate.
Data.CHANT_ART = {
	["Woolves"] = "rbxassetid://114467540166058",
	["Glentoe-Ran"] = "rbxassetid://80547273154720",
	["Manchester Kitty"] = "rbxassetid://78022651008489",
	["Liverpuddle"] = "rbxassetid://124237693296868",
	["Manchester Untied"] = "rbxassetid://133009055276138",
	["Arsenull"] = "rbxassetid://133189442361925",
	["Aston Vanilla"] = "rbxassetid://98096179466906",
	["Barcelonely"] = "rbxassetid://105515176300401",
	["Bayern Munchies"] = "rbxassetid://90388857792918",
	["Borussia Dortmunch"] = "rbxassetid://122359261036286",
	["Celtick"] = "rbxassetid://107746537072837",
	["Chelsea Buns"] = "rbxassetid://106019216138487",
	["Cliftonvillains"] = "rbxassetid://112303773059036",
	["Crustaders"] = "rbxassetid://131085727773422",
	["Juventusk"] = "rbxassetid://75599167257960",
	["Linfeeld"] = "rbxassetid://108910753951068",
	["Newcastle Unitea"] = "rbxassetid://91725120243798",
	["Not So Real Madrid"] = "rbxassetid://116616248084120",
	["Rangerz"] = "rbxassetid://131869768067923",
	["Spurz"] = "rbxassetid://109174871984067",
	["West Ham Sandwich"] = "rbxassetid://140011363451233",
	-- GPT's Round 11 (74 more clubs), imported 20 Dec 2026 (docs/art/import-20dec-b-ids.csv)
	["Paris Saint-Germaine"] = "rbxassetid://136659632313346",
	["Ajacks"] = "rbxassetid://115849898847457",
	["Athletic-ish Madrid"] = "rbxassetid://138780527153573",
	["Inter Milamb"] = "rbxassetid://110835150877581",
	["AC Milan-Ese"] = "rbxassetid://139920249038211",
	["Nappoli"] = "rbxassetid://132127047157809",
	["FC Portly"] = "rbxassetid://116261684438645",
	["Sporting Lisbonk"] = "rbxassetid://111109952612907",
	["Bayer Leverkookin"] = "rbxassetid://107813065120851",
	["RB Leapzig"] = "rbxassetid://129219279921117",
	["Olympique Marshmallow"] = "rbxassetid://84996410010697",
	["AS Monocle"] = "rbxassetid://101758057405320",
	["AS Romer"] = "rbxassetid://128956078542363",
	["Atalantis"] = "rbxassetid://114074169666961",
	["PSV Eindhoovering"] = "rbxassetid://140324704969892",
	["Feyenoodle"] = "rbxassetid://104124524872030",
	["Galatasorry"] = "rbxassetid://81446480815993",
	["Fenerbatchy"] = "rbxassetid://71821226293799",
	["Villa-Real-Ish"] = "rbxassetid://73584423479286",
	["Real Bettis"] = "rbxassetid://74895094118661",
	["Brighton & Hove Albino"] = "rbxassetid://132018587066069",
	["Crystal Pal-Ace"] = "rbxassetid://91981660934746",
	["Nottingham Forgot"] = "rbxassetid://92615868957645",
	["Evertoffee"] = "rbxassetid://130632745096440",
	["Bournemouse"] = "rbxassetid://130252208259342",
	["Larne-ing Curve"] = "rbxassetid://82281486888587",
	["Coleraine-Coat"] = "rbxassetid://90673509471654",
	["Ballymeanies"] = "rbxassetid://73699284869588",
	["Portadoon"] = "rbxassetid://104694164019062",
	["Glenavoid"] = "rbxassetid://90639543662493",
	["Dungannon Swiftlets"] = "rbxassetid://109726527220717",
	["Inter Miaowmi"] = "rbxassetid://114984160485742",
	["Al Gnasher"] = "rbxassetid://78369324141520",
	["Al Hilarious"] = "rbxassetid://103500337664162",
	["Al Itty-Bitty"] = "rbxassetid://108701946855215",
	["Al Ahoy-li"] = "rbxassetid://92116759561038",
	["Al Quesadilla"] = "rbxassetid://110818698826688",
	["Trabzonsprout"] = "rbxassetid://83079826171874",
	["Beshiktickles"] = "rbxassetid://89693419679425",
	["Los Angelfish FC"] = "rbxassetid://114838486758875",
	["Chicago Fire Engines"] = "rbxassetid://138418180250952",
	["Orlando Silly SC"] = "rbxassetid://98742279701530",
	["Vancouver Nightcaps"] = "rbxassetid://92136893377195",
	["Flamingo"] = "rbxassetid://90259268530652",
	["Santoast"] = "rbxassetid://75310525567580",
	["Fullhamster"] = "rbxassetid://123646215528353",
	["Breadford"] = "rbxassetid://102016748857529",
	["Thunderland"] = "rbxassetid://129018122052490",
	["Leeks United"] = "rbxassetid://139437816079695",
	["Eintracht Frankfurters"] = "rbxassetid://134072888298352",
	["VfB Stuttgrrr"] = "rbxassetid://128939675388110",
	["Real Socks-iedad"] = "rbxassetid://76719683962813",
	["Athletic Bilbow"] = "rbxassetid://96266179512253",
	["Lazy-o"] = "rbxassetid://85513378717408",
	["Como Komodo"] = "rbxassetid://131461503084687",
	["Fiorentiny"] = "rbxassetid://139497420450030",
	["Olympique Lie-On"] = "rbxassetid://140707026203136",
	["Burntley"] = "rbxassetid://92908701364214",
	["Mouthampton"] = "rbxassetid://127037399756575",
	["Middlesbroth"] = "rbxassetid://78781275156830",
	["Birmingjam City"] = "rbxassetid://79269746730286",
	["Wrecksham"] = "rbxassetid://71052156112592",
	["Norwitch City"] = "rbxassetid://75199770032964",
	["Whatford"] = "rbxassetid://91312855363597",
	["Smoke City"] = "rbxassetid://130634611021333",
	["Queens Park Strangers"] = "rbxassetid://134445092835433",
	["Heart Of Midlotion"] = "rbxassetid://134707748194906",
	["Derby Countdown"] = "rbxassetid://80366951243273",
	["Bolt-On Wanderers"] = "rbxassetid://117642919044190",
	["Hibernation"] = "rbxassetid://131206751050804",
	["Aber-Dabber-Deen"] = "rbxassetid://100995362507299",
	["Sheffield Wet Wednesday"] = "rbxassetid://114384461212793",
	["Shamrock Roarers"] = "rbxassetid://79425926606566",
}
-- CLUB CHANTS (Mark, 19-20 Dec): when you play a club, its fans sing its own song (MatchSounds.TUNES key) and the
-- words flash up on the match screen: a pun, never the real words. Clubs not listed get a tune by turn
-- (Data.clubChant) and the tune's own line with their name in it. Kid-friendly, local clubs kept neutral.
Data.CLUB_CHANTS = {
	["West Ham Sandwich"] = { tune = "bubbles", lines = { "I'M FOREVER BLOWING SANDWICHES!", "WEST HAM SANDWICH!" } },
	["Liverpuddle"] = { tune = "ynwa", lines = { "YOU'LL NEVER PADDLE ALONE!" } },
	["Manchester Untied"] = { tune = "glory", lines = { "GLORY GLORY, MAN UNTIED!", "TIE YOUR LACES, MAN UNTIED!" } },
	["Woolves"] = { tune = "hi_ho", lines = { "HI HO, WOOLVERHAMPTON!", "SHEEP IN WOLVES' CLOTHING!" } },
	["Chelsea Buns"] = { tune = "blue_is_the_colour", lines = { "BLUE IS THE COLOUR, BUNS ARE THE GAME!" } },
	["Celtick"] = { tune = "athenry", lines = { "THE FIELDS OF ATHEN-TICK!" } },
	["Arsenull"] = { tune = "one_nil", lines = { "NIL-NIL TO THE ARSENULL!" } },
	["Cliftonvillains"] = { tune = "sailing", lines = { "WE ARE THE VILLAINS, WE ARE THE VILLAINS!", "NO ONE LIKES US, WE DON'T CARE!" } },
	["Crustaders"] = { tune = "pies", lines = { "CRUSTADERS ATE ALL THE PIES!" } },
	["Glentoe-Ran"] = { tune = "saints", lines = { "OH WHEN THE TOES GO MARCHING IN!" } },
	["Not So Real Madrid"] = { tune = "hala", lines = { "HALA MADRID... ISH!" } },
	["Barcelonely"] = { tune = "campeones", lines = { "CAMPEONES... ALL BY MYSELF!", "BARCELONELY!" } },
	["Manchester Kitty"] = { tune = "blue_moon", lines = { "BLUE MOOOON... MEOW!" } },
	["Spurz"] = { tune = "saints", lines = { "OH WHEN THE SPURZ GO JINGLING IN!" } },
	["Newcastle Unitea"] = { tune = "blaydon", lines = { "HOWAY THE TEAS!", "PUT THE KETTLE ON!" } },
	["Aston Vanilla"] = { tune = "allez", lines = { "ONE SCOOP, TWO SCOOPS, ASTON VANILLA!" } },
	["Bayern Munchies"] = { tune = "seven_nation", lines = { "OH-OH-OH... SNACK OF THE SOUTH!" } },
	["Juventusk"] = { tune = "que_sera", lines = { "JUVEN-TUSK!", "ELEPHANTS NEVER FORGET!" } },
	["Linfeeld"] = { tune = "go_west", lines = { "CAN YOU FEEL IT? LINFEELD!" } },
	["Rangerz"] = { tune = "amarillo", lines = { "RANGERZ! RANGERZ!", "HOME ON THE RANGE!" } },
	["Mouthampton"] = { tune = "saints", lines = { "OH WHEN THE MOUTHS GO MARCHING IN!" } },
	["Sheffield Wet Wednesday"] = { tune = "cant_take", lines = { "CAN'T TAKE MY EYES OFF THE RAIN!" } },
	["Inter Miaowmi"] = { tune = "sweet_caroline", lines = { "SWEET MIAOW-LINE! MEOW MEOW MEOW!" } },
	["Wrecksham"] = { tune = "we_love_you", lines = { "WE LOVE YOU WRECKSHAM, WE DO!", "EVEN WHEN WE'RE WRECKED!" } },
	["Borussia Dortmunch"] = { tune = "who_are_ya", lines = { "WHO ATE YA? DORTMUNCH!" } },
	["Leeks United"] = { tune = "stand_up", lines = { "STAND UP IF YOU LOVE LEEKS!" } },
}
-- The tune and words for any club: its own entry, or the next tune in turn (clubs in list order, so neighbours
-- in a division mostly differ) with the tune's line (MatchSounds.TUNES) filled in by the caller.
function Data.clubChant(name, tuneKeys)
	local own = Data.CLUB_CHANTS[name]
	if own then return own.tune, own.lines end
	if not tuneKeys or #tuneKeys == 0 then return nil end
	for i, c in ipairs(Data.CLUBS or {}) do
		if c.name == name then return tuneKeys[(i - 1) % #tuneKeys + 1], nil end
	end
	local h = 0
	for i = 1, #(name or "") do h = (h * 31 + string.byte(name, i)) % 100003 end
	return tuneKeys[h % #tuneKeys + 1], nil
end
-- Matchday-and-supporters pictures (controls, roles, health, subs, penalty, derby, market), by folder then name.
Data.MATCHDAY_ART = {
	controls = {
		["attack"] = "rbxassetid://75561926927790",
		["defend"] = "rbxassetid://83308376648246",
		["dive"] = "rbxassetid://85939475238038",
		["fast"] = "rbxassetid://116996725890684",
		["high-left"] = "rbxassetid://133990929384332",
		["high-middle"] = "rbxassetid://118897744946265",
		["high-right"] = "rbxassetid://97858656366555",
		["low-left"] = "rbxassetid://87538398364516",
		["low-middle"] = "rbxassetid://109564555032083",
		["low-right"] = "rbxassetid://107823677251907",
		["neutral"] = "rbxassetid://140316233338153",
		["normal"] = "rbxassetid://102120027179716",
		["shoot"] = "rbxassetid://76546261712220",
		["skip"] = "rbxassetid://112823456820092",
		["tactics"] = "rbxassetid://86810299949058",
		["view-3d"] = "rbxassetid://79924953017487",
	},
	derby = {
		["clubs"] = "rbxassetid://73493068528487",
		["day"] = "rbxassetid://118792905679949",
		["versus"] = "rbxassetid://103088565686117",
	},
	health = {
		["bag"] = "rbxassetid://133563457659118",
		["exhausted"] = "rbxassetid://99098223587590",
		["fresh"] = "rbxassetid://109734893705776",
		["injury"] = "rbxassetid://92442675040383",
		["recovered"] = "rbxassetid://84609759470962",
		["tired"] = "rbxassetid://78558210767503",
	},
	market = {
		["refresh"] = "rbxassetid://131129283529417",
		["sell"] = "rbxassetid://131926703075927",
		["sign"] = "rbxassetid://115183675213923",
		["spares"] = "rbxassetid://112532931058261",
	},
	penalty = {
		["goal"] = "rbxassetid://81708292569395",
		["miss"] = "rbxassetid://125806046258905",
		["saved"] = "rbxassetid://104767262931711",
		["spot"] = "rbxassetid://99569724692786",
	},
	roles = {
		["CB"] = "rbxassetid://103432124207760",
		["CM"] = "rbxassetid://102028691089164",
		["GK"] = "rbxassetid://74826611237537",
		["LB"] = "rbxassetid://100747026142264",
		["LM"] = "rbxassetid://105063352013927",
		["LW"] = "rbxassetid://104502150938248",
		["RB"] = "rbxassetid://132326528955475",
		["RM"] = "rbxassetid://129861918666412",
		["RW"] = "rbxassetid://138203922593899",
		["ST"] = "rbxassetid://114879961407039",
		["wrong"] = "rbxassetid://106567921121387",
	},
	subs = {
		["board"] = "rbxassetid://71998452956031",
		["off"] = "rbxassetid://85022047696623",
		["on"] = "rbxassetid://118147249487837",
	},
}
-- ART STILL TO UPLOAD (Mark, 23 Dec 2026: "Add the artwork"): one list for the screens and the 3D world. The names are the
-- files tools/prepare_art_upload.py makes (art_<name>.png). "" = not uploaded yet: that place looks as it did before.
Data.ART = {
	["offside"] = "rbxassetid://102093080803225", -- the linesman with his flag up (offside.png, to come): on screen while an offside is given; empty = nothing shows
	-- GPT's league pictures (28 Dec, assets/league-broadcast): the table, the fixtures and the big match card
	["league-stadium-desktop"] = "rbxassetid://86399681762744", ["league-stadium-phone"] = "rbxassetid://73951332830966", ["league-sheet"] = "rbxassetid://108144365281610", ["league-row"] = "rbxassetid://101132408610593", ["league-row-alt"] = "rbxassetid://76689435450403",
	["league-row-club"] = "rbxassetid://101338437102865", ["league-row-next"] = "rbxassetid://137288405965602", ["league-rank"] = "rbxassetid://94824446587131", ["league-rank-up"] = "rbxassetid://91016135439030", ["league-rank-down"] = "rbxassetid://72854334184358",
	["league-win"] = "rbxassetid://121661646882799", ["league-draw"] = "rbxassetid://121943924049206", ["league-loss"] = "rbxassetid://85619630592896", ["league-head-to-head"] = "rbxassetid://75309747434527", ["league-play"] = "rbxassetid://102742179281870",
	-- and assets/after-christmas: the wall behind the QUICK CHAT, and the shelves in TROPHIES
	["interview-desk"] = "rbxassetid://124985802425357", ["interview-phone"] = "rbxassetid://117220667431629", ["trophy-room-desk"] = "rbxassetid://72439874774305", ["trophy-room-phone"] = "rbxassetid://131421632063147",
	["act-icons"] = "rbxassetid://99852847523275",
	["board-pie"] = "rbxassetid://133931027983431",
	["board-shin"] = "rbxassetid://131269948751299",
	["board-var"] = "rbxassetid://77779945601552",
	["cabinet"] = "rbxassetid://130650067195251",
	["chant-benficka"] = "rbxassetid://121726720035151",
	["cl-winners"] = "rbxassetid://122787838981101",
	["club-ready"] = "rbxassetid://82017255563891",
	["coin-toss-ref"] = "rbxassetid://76509140529498", -- the FCG logo with the referee blowing his whistle (GPT round 22, ref-logo.png): the mystery coin shows till then
	["comedy-1"] = "rbxassetid://130807438767326",
	["comedy-2"] = "rbxassetid://133950780413159",
	["comedy-3"] = "rbxassetid://101410911371754",
	["comedy-4"] = "rbxassetid://122536905430490",
	["comedy-5"] = "rbxassetid://110988936203759",
	["comedy-6"] = "rbxassetid://135486737770522",
	["derby-strip"] = "rbxassetid://74855914309880",
	["derby-tunnel"] = "rbxassetid://125020404471996",
	["drape-scallop"] = "rbxassetid://94762625986645",
	["drape-stripe"] = "rbxassetid://76497301988008",
	["fcg-sports"] = "rbxassetid://139914819766411",
	["ground-1"] = "rbxassetid://139777147151571",
	["ground-2"] = "rbxassetid://133371862980689",
	["ground-3"] = "rbxassetid://137949039216845",
	["ground-4"] = "rbxassetid://97481237050728",
	["ground-5"] = "rbxassetid://97697601227983",
	["ground-6"] = "rbxassetid://136143185325132",
	["growth-fill"] = "rbxassetid://114717064495637",
	["growth-track"] = "rbxassetid://101341423644494",
	["hdr-credits"] = "rbxassetid://118027286976133",
	["hdr-feedback"] = "rbxassetid://106780342636158",
	["hdr-newclub"] = "rbxassetid://136578049500255",
	["hdr-play"] = "rbxassetid://88521850182492",
	["hdr-scout"] = "rbxassetid://82835418753681",
	["hof-cleansheets"] = "rbxassetid://107634465688746",
	["hof-frame"] = "rbxassetid://102999121940421",
	["hof-games"] = "rbxassetid://73149040745480",
	["hof-plaque"] = "rbxassetid://71508143693701",
	["hof-scorer"] = "rbxassetid://124557878798015",
	["hof-sign"] = "rbxassetid://88963559874334",
	["hof-team"] = "rbxassetid://80387418952841",
	["hof-trophies"] = "rbxassetid://93543657093388",
	["hof-wins"] = "rbxassetid://90060569113929",
	["home-desk"] = "rbxassetid://82712215031062",
	["home-desk-tint"] = "rbxassetid://93275920575141",
	["home-phone"] = "rbxassetid://90456600953274",
	["home-phone-tint"] = "rbxassetid://72251122958684",
	["hub-crossbar"] = "rbxassetid://86313205847606",
	["hub-cups"] = "rbxassetid://87713683785255",
	["hub-friendly"] = "rbxassetid://84600788371087",
	["hub-tour"] = "rbxassetid://140704180833379",
	["lion-tifo"] = "rbxassetid://134744077936445",
	["name-club"] = "rbxassetid://120868577447723",
	["notice-final"] = "rbxassetid://88368226100623",
	["notice-kickoff"] = "rbxassetid://123606594695680",
	["notice-news"] = "rbxassetid://117007333555018",
	["notice-prize"] = "rbxassetid://88551869072947",
	["notice-signup"] = "rbxassetid://106144119518878",
	["notice-trade"] = "rbxassetid://131274273181553",
	["paper-final"] = "rbxassetid://124252389701313",
	["grass-long"] = "rbxassetid://91930960920117", -- assets/grass/. Lawns and round the grounds
	["grass-short"] = "rbxassetid://104779968073430", -- the pitches
	["burst-mint"] = "rbxassetid://107542278941972", -- the glow behind INJURED! (assets/league-extras/moments/mint.png); empty = the blue one
	["grass-tufts"] = "rbxassetid://108167506666031", -- round the foot of the town's trees
	["menu-icons"] = "rbxassetid://83839390802507", -- assets/ui/league-hand-sheet/menu-icons.png
	["paper-howler"] = "rbxassetid://93203057800944",
	["prospect"] = "rbxassetid://95017563293619",
	["scout"] = "rbxassetid://92214346507400",
	["season-complete"] = "rbxassetid://117789442579402",
	["skin-green-1"] = "rbxassetid://87012161308154",
	["skin-green-2"] = "rbxassetid://137479376448838",
	["skin-green-3"] = "rbxassetid://103264672229353",
	["skin-mint-1"] = "rbxassetid://103082720020170",
	["skin-mint-2"] = "rbxassetid://79183568236472",
	["skin-mint-3"] = "rbxassetid://128397773856520",
	["skin-navy-1"] = "rbxassetid://116515281478938",
	["skin-navy-2"] = "rbxassetid://105720857304546",
	["skin-navy-3"] = "rbxassetid://122332135348819",
	["skin-petrol-1"] = "rbxassetid://80173397765169",
	["skin-petrol-2"] = "rbxassetid://91767147592892",
	["skin-petrol-3"] = "rbxassetid://113026001718939",
	["skin-red-1"] = "rbxassetid://107957046263046",
	["skin-red-2"] = "rbxassetid://97158715610207",
	["skin-red-3"] = "rbxassetid://90742468959433",
	["skin-slate-1"] = "rbxassetid://119024664732304",
	["skin-slate-2"] = "rbxassetid://74313474184317",
	["skin-slate-3"] = "rbxassetid://115599395802519",
	["stage-classic"] = "rbxassetid://110484649498668",
	["stage-gold"] = "rbxassetid://130512762907324",
	["stage-legend"] = "rbxassetid://78895911755209",
	["stage-silver"] = "rbxassetid://91112579440713",
}
-- PICTURES PACKED ON ONE SHEET (28 Dec, GPT's referees and trade desk; tools/make_trade_ref_sheets.py makes them from the same order).
-- id "" = not uploaded: Data.cell gives nil and the screens stay as they were.
Data.SHEETS = {
	{ id = "rbxassetid://81630713395341", cols = 4, w = 256, h = 341, names = { "ref-kickoff", "ref-freekick", "ref-penalty", "ref-offside", "ref-yellow", "ref-red",
		"ref-sub", "ref-halftime", "ref-fulltime" } }, -- assets/ui/badge-sheets/referees.png
	{ id = "rbxassetid://86803193367081", cols = 3, w = 341, h = 341, names = { "trade-give", "trade-get", "trade-swap", "trade-referee", "trade-ready", "trade-coins",
		"trade-slot", "trade-cancel", "trade-complete" } }, -- assets/ui/badge-sheets/trade-desk.png
	{ id = "rbxassetid://124440270544689", cols = 3, w = 341, h = 341, names = { "ev-injury", "ev-corner", "ev-dive", "ev-tactic", "ev-goal", "ev-save", "ev-miss" } }, -- assets/ui/badge-sheets/match-events.png
	{ id = "rbxassetid://119158478442788", cols = 4, w = 256, h = 256, names = { "mm-shootout", "mm-sudden", "mm-result", "mm-rematch", "-", "mm-wait", "mm-history", "-", "mm-no-spares",
		"mm-no-offers", "mm-no-trophy", "mm-coins" } }, -- assets/match-and-market/icons.png ("-" = an empty place)
}
-- a picture on a sheet: its image, where it starts and its size (pixels), or nil
function Data.cell(name)
	for _, sheet in ipairs(Data.SHEETS) do
		local at = sheet.id ~= "" and table.find(sheet.names, name)
		if at then
			return sheet.id, Vector2.new((at - 1) % sheet.cols * sheet.w, math.floor((at - 1) / sheet.cols) * sheet.h), Vector2.new(sheet.w, sheet.h)
		end
	end
	return nil
end
-- the picture for a name, "" if it isn't uploaded
function Data.art(name)
	local id = tostring(Data.ART[name] or "")
	if id == "" or id == "0" then return "" end
	return id:match("^%d+$") and "rbxassetid://" .. id or id
end
-- GRASS THAT LOOKS LIKE GRASS (Mark's after-Christmas list): see-through blades over the top of a part, so its own colour still shows
-- (stripes, pitch patterns, the evening). name = "grass-short" or "grass-long", tile = about how many studs one picture covers. Always a whole
-- number of pictures along each side, so parts laid side by side join up. nil (nothing made) until the picture's uploaded.
-- faces = other sides than the top ("grass-tufts" stands up: { "Front", "Back" }).
function Data.turf(part, name, tile, faces)
	local id = Data.art(name)
	if id == "" then return nil end
	local size, last = part.Size, nil
	for _, face in ipairs(faces or { "Top" }) do
		local t = Instance.new("Texture")
		t.Name = "Grass"
		t.Texture = id
		t.Face = Enum.NormalId[face]
		t.StudsPerTileU = size.X / math.max(1, math.floor(size.X / tile + .5))
		t.StudsPerTileV = faces and size.Y or size.Z / math.max(1, math.floor(size.Z / tile + .5))
		t.Parent = part
		last = t
	end
	return last
end
if Data.art("chant-benficka") ~= "" then Data.CHANT_ART["Benficka"] = Data.art("chant-benficka") end
return Data
