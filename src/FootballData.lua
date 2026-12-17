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
	{ name = "Manchester Kitty", kit = { shirt = {108,171,221}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Gigi Donnarumbler", "GK", 88, nil, nil, nil, "light skin, short dark hair, beard, very tall"),
		P("Abdu Khusanoff", "DEF", 78, nil, nil, nil, "tan skin, short dark hair"),
		P("Josko Gvardiolly", "DEF", 86, 45, 87, 76, "light skin, short dark hair, beard"),
		P("Ruben Dice", "DEF", 86, 35, 88, 72, "light skin, short dark hair, beard"),
		P("Marc Gueh-Hey", "DEF", 84, 35, 85, 72, "dark skin, short black hair"),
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
		P("Malick Thiaw-Some", "DEF", 81, 35, 83, 68, "dark skin, short black hair, tall"),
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
		P("Pau Towers", "DEF", 82, 35, 82, 80, "light skin, short dark hair"),
		P("Ian Mattress", "DEF", 79, 64, 72, 78, "light skin, short dark hair"),
		P("Boubacar Camera", "MID", 82, 55, 83, 80, "dark skin, short black hair"),
		P("Joao Gnomes", "MID", 80, 58, 80, 76, "brown skin, short black hair"),
		P("John McGrin", "MID", 81, 74, 68, 78, "light skin, short brown hair, beard"),
		P("Johan Manzambini", "FWD", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Alyssun", "FWD", 76),
		P("Nico Jacksnack", "FWD", 80, 81, 35, 66, "dark skin, short black hair, tall"),
	} },
	{ name = "Athletic-ish Madrid", kit = { shirt = {203,53,36}, trim = {245,245,245}, shorts = {30,50,110}, pattern = "stripes" }, formation = "4-4-2", squad = {
		P("Jan Oblog", "GK", 88, nil, nil, nil, "light skin, short brown hair, beard"),
		P("Marcos Lorry", "DEF", 82, 72, 75, 78, "light skin, short dark hair, beard"),
		P("Alex Grim-Aldo", "DEF", 83, 72, 74, 84, "light skin, short dark hair, beard"),
		P("Cuti Roamero", "DEF", 85, 40, 87, 68, "light skin, long dark hair, beard"),
		P("David Hanko-Panko", "DEF", 81, 40, 82, 72, "light skin, short dark hair"),
		P("Johnny Cardboard-O", "MID", 80, 55, 80, 78, "brown skin, short black hair"),
		P("Giuliano Simmer-Own", "MID", 79, 76, 60, 72, "light skin, short dark hair"),
		P("Cokey", "MID", 80, 60, 70, 86, "light skin, short brown hair, beard"),
		P("Pablo Burritos", "MID", 82, 68, 74, 84, "light skin, short dark hair, beard"),
		P("Jonathan Daveed", "FWD", 83, 85, 35, 72, "dark skin, short black hair"),
		P("Lee Kang-Grin", "FWD", 81, 80, 35, 84, "short black hair"),
	} },
	{ name = "Inter Milamb", kit = { shirt = {0,104,168}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "stripes" }, formation = "3-5-2", squad = {
		P("Pep Martini", "GK", 80, nil, nil, nil, "light skin, short dark hair, beard"),
		P("Benji Pavement", "DEF", 83, 45, 84, 74, "light skin, long curly brown hair"),
		P("John Stonewall", "DEF", 82, 40, 83, 82, "light skin, short brown hair, tall"),
		P("Manny Akanjee", "DEF", 83, 35, 85, 76, "dark skin, short black hair"),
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
		P("Strah Pavlovski", "DEF", 80, 35, 82, 62, "light skin, short dark hair, tall"),
		P("Fik Tomorrow-I", "MID", 81, 40, 82, 70, "dark skin, short black hair"),
		P("Yunus Moo-Sah", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Omari Hutch", "MID", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Luka Mod-Trick", "MID", 84, 72, 60, 90, "light skin, long fair hair, small"),
		P("Christian Puddlesic", "FWD", 84, 84, 35, 80, "light skin, short brown hair"),
		P("Diego More-Eira", "FWD", 76),
		P("Goncalo Ramen", "FWD", 80, 82, 35, 64, "light skin, short dark hair"),
	} },
	{ name = "Nappoli", kit = { shirt = {18,160,215}, trim = {245,245,245}, shorts = {245,245,245}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Vanja Mill-In-A-Bit", "GK", 81, nil, nil, nil, "light skin, very tall"),
		P("Gio Di Lorry", "DEF", 82, 55, 80, 78, "light skin, short dark hair, beard"),
		P("Amir Ramen-I", "DEF", 82, 35, 84, 70, "light skin, short dark hair, beard"),
		P("Sam Bucket-Ma", "DEF", 80, 35, 81, 70, "light skin, short brown hair"),
		P("Mati Oliver-Twist", "DEF", 80, 55, 78, 72, "light skin, short dark hair, beard"),
		P("Kev De Brownie", "MID", 88, 82, 45, 94, "light skin, ginger hair"),
		P("Billy Gilmore-Please", "MID", 80, 55, 72, 86, "light skin, short brown hair, small"),
		P("Scott McTomato", "MID", 86, 84, 72, 80, "light skin, short brown hair, beard, tall"),
		P("Giovaney", "FWD", 76),
		P("Rasmus Hoyland", "FWD", 82, 84, 35, 62, "light skin, blond hair, tall"),
		P("Noa Long", "FWD", 80, 80, 30, 76, "light skin, short dark hair"),
	} },
	{ name = "Borussia Dortmunch", kit = { shirt = {253,225,0}, trim = {25,25,25}, shorts = {25,25,25}, pattern = "band" }, formation = "3-5-2", squad = {
		P("Alex Mayo", "GK", 74, nil, nil, nil, "light skin"),
		P("Joane Gadget", "DEF", 76, nil, nil, nil, "dark skin, short black hair, tall"),
		P("Waldo Anton", "DEF", 80, 35, 81, 68, "light skin, short dark hair"),
		P("Nico Snotterbeck", "DEF", 84, 45, 85, 76, "light skin, short brown hair, tall"),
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
	{ name = "AS Aroma", kit = { shirt = {134,23,45}, trim = {255,163,30}, shorts = {245,245,230}, pattern = "band" }, formation = "4-4-2", squad = {
		P("Pierluigi Goallini", "GK", 79, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Nahuel Moleena", "DEF", 81, nil, nil, nil, "tan skin, swept dark hair"),
		P("Mario Hairmoso", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Leo Ballerdi", "DEF", 82, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Wesley Francakes", "DEF", 82, nil, nil, nil, "brown skin, curly black hair"),
		P("Martin de Spoon", "MID", 80, nil, nil, nil, "light skin, brown hair, beard"),
		P("Lorenzo Pellegravy", "MID", 84, nil, nil, nil, "light skin, swept dark hair"),
		P("Nico Fusilli", "MID", 77, nil, nil, nil, "light skin, short black hair"),
		P("Roddy Moreish", "MID", 82, nil, nil, nil, "tan skin, curly black hair"),
		P("Donyell Melon", "FWD", 86, nil, nil, nil, "dark skin, short black hair"),
		P("Santi Custard", "FWD", 80, nil, nil, nil, "tan skin, short black hair"),
	} },
	{ name = "Lazy-O", kit = { shirt = {129,199,232}, trim = {255,255,255}, shorts = {255,255,255}, pattern = "plain" }, formation = "4-3-3", squad = {
		P("Chris Mandazzz", "GK", 80, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Ollie Postguard", "DEF", 77, nil, nil, nil, "light skin, short fair hair"),
		P("Romano Musselini", "DEF", 75, nil, nil, nil, "light skin, swept dark hair"),
		P("Nuno Tiredres", "DEF", 81, nil, nil, nil, "dark skin, short dark hair, tall, stubble"),
		P("Dan Dozy", "DEF", 79, nil, nil, nil, "brown skin, short dark hair, tall, stubble"),
		P("Kenny Tailor", "MID", 82, nil, nil, nil, "light skin, short black hair"),
		P("Dave Frappesi", "MID", 83, nil, nil, nil, "light skin, brown hair, beard"),
		P("Reda Bedahyane", "MID", 77, nil, nil, nil, "tan skin, curly black hair"),
		P("Matt Zucchini", "FWD", 85, nil, nil, nil, "light skin, swept dark hair"),
		P("Tijjani Snoozlin", "FWD", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Gus Iceksen", "FWD", 81, nil, nil, nil, "light skin, short fair hair"),
	} },
	{ name = "Olympic Marshmallow", kit = { shirt = {250,250,250}, trim = {0,161,220}, shorts = {245,245,245}, pattern = "stripe" }, formation = "4-3-3", squad = {
		P("Jeff de Long", "GK", 77, nil, nil, nil, "light skin, short fair hair"),
		P("CJ Eggan-Riley", "DEF", 78, nil, nil, nil, "dark skin, short black hair"),
		P("Nayef Aguard", "DEF", 82, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Ulisses Garlic", "DEF", 76, nil, nil, nil, "brown skin, curly black hair"),
		P("Kelyann Beehive", "DEF", 72, nil, nil, nil, "tan skin, short black hair"),
		P("Angel Gnomes", "MID", 81, nil, nil, nil, "dark skin, curly black hair"),
		P("Himad A-Belly", "MID", 78, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Pierre Iceberg", "MID", 84, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Igor Passionfruit", "FWD", 83, nil, nil, nil, "brown skin, short dark hair, tall, stubble"),
		P("Amine Gooey", "FWD", 84, nil, nil, nil, "tan skin, curly black hair"),
		P("Key Lime Abdallah", "FWD", 74, nil, nil, nil, "dark skin, short black hair"),
	} },
	{ name = "AS Monocle", kit = { shirt = {232,29,60}, trim = {255,255,255}, shorts = {245,245,245}, pattern = "sash" }, formation = "4-4-2", squad = {
		P("Lucas Hardcheck", "GK", 81, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Vanderzoom", "DEF", 82, nil, nil, nil, "brown skin, short black hair"),
		P("Eric Dryer", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Mo Salute", "DEF", 80, nil, nil, nil, "dark skin, short dark hair, tall, stubble"),
		P("Flavio Nacho", "DEF", 76, nil, nil, nil, "tan skin, short black hair"),
		P("Denis Zakattack", "MID", 84, nil, nil, nil, "dark skin, short dark hair, tall, stubble"),
		P("Lamine Camera", "MID", 83, nil, nil, nil, "dark skin, short black hair"),
		P("Alex Goalovin", "MID", 83, nil, nil, nil, "light skin, brown hair, beard"),
		P("Takumi Minimini", "MID", 81, nil, nil, nil, "light skin, short black hair"),
		P("Folarin Balloon", "FWD", 85, nil, nil, nil, "dark skin, curly black hair"),
		P("Matthis Abseil", "FWD", 79, nil, nil, nil, "tan skin, brown hair, beard"),
	} },
	{ name = "FC Door-to", kit = { shirt = {25,74,190}, trim = {255,255,255}, shorts = {28,70,165}, pattern = "stripes" }, formation = "4-3-3", squad = {
		P("Diogo Costalot", "GK", 87, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Alberto Coaster", "DEF", 80, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Jan Bedrock", "DEF", 79, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Jakub Kiwi", "DEF", 82, nil, nil, nil, "light skin, short black hair"),
		P("Zaidu Zoomusi", "DEF", 77, nil, nil, nil, "dark skin, short black hair"),
		P("Pablo Rosary", "MID", 80, nil, nil, nil, "brown skin, short dark hair, tall, stubble"),
		P("Victor Frosthold", "MID", 81, nil, nil, nil, "light skin, short fair hair"),
		P("Gabriel Vegas", "MID", 84, nil, nil, nil, "light skin, curly black hair"),
		P("Will Gnomes", "FWD", 79, nil, nil, nil, "brown skin, curly black hair"),
		P("Samu Slamu", "FWD", 86, nil, nil, nil, "dark skin, short dark hair, tall, stubble"),
		P("Pepe Pepper", "FWD", 82, nil, nil, nil, "tan skin, short black hair"),
	} },
	{ name = "Spooning Lisbon", kit = { shirt = {0,133,78}, trim = {255,255,255}, shorts = {24,30,34}, pattern = "hoops" }, formation = "4-3-3", squad = {
		P("Rui Silverware", "GK", 83, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Ivan Freshsoda", "DEF", 79, nil, nil, nil, "light skin, short black hair"),
		P("Zeno Da Best", "DEF", 82, nil, nil, nil, "light skin, short fair hair"),
		P("Goncalo Nacho", "DEF", 85, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Maxi A-Rojo", "DEF", 82, nil, nil, nil, "tan skin, short black hair"),
		P("Sergi Altimeter", "MID", 78, nil, nil, nil, "light skin, short dark hair, tall, stubble"),
		P("Issa Doubleya", "MID", 77, nil, nil, nil, "dark skin, short dark hair, tall, stubble"),
		P("Roddy Saladbar", "MID", 81, nil, nil, nil, "light skin, curly black hair"),
		P("Geny Catapult", "FWD", 83, nil, nil, nil, "dark skin, curly black hair"),
		P("Luis Souprez", "FWD", 86, nil, nil, nil, "tan skin, brown hair, beard"),
		P("Flavio Gone-Zales", "FWD", 74, nil, nil, nil, "brown skin, short black hair"),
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
