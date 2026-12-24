-- ChatGPT's eight supporters (art/football-town-tv-supporters), as data so the stands can
-- build them from code. Each part: {role, size, offset from the top of the seat cushion,
-- colour, rot = rotation matrix if turned, mat}. Faces -Z (towards the pitch).
-- role KitPrimary / KitTrim take the club's colours, Skin and Hair vary per fan.
-- NEAR has the full pose (15-21 parts), FAR is the 3-part look for packed stands.
local Supporters={}
Supporters.NEAR={
	{name="Beanie & Scarf",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{199,135,89}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"KitPrimary",{1.24,0.38,1.09},{0,3.46,0},{88,173,218}},
		{"KitTrim",{1.33,0.14,1.17},{0,3.32,0},{34,52,81}},
		{"KitTrim",{1.32,0.2,0.86},{0,2.16,-0.16},{34,52,81}},
		{"KitPrimary",{0.28,0.88,0.15},{-0.38,1.7,-0.575},{88,173,218}},
		{"KitTrim",{0.29,0.125,0.17},{-0.38,1.27,-0.58},{34,52,81}},
		{"KitPrimary",{0.38,1.13,0.46},{-0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{-0.89,0.67,-0.16},{199,135,89}},
		{"KitPrimary",{0.38,1.13,0.46},{0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{0.89,0.67,-0.16},{199,135,89}},
	}},
	{name="Clapping Fan",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{235,177,135}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"Hair",{1.205,0.25,1.08},{0,3.455,0},{56,39,44}},
		{"Hair",{0.19,0.29,0.7},{-0.49,3.24,0.16},{56,39,44}},
		{"KitPrimary",{0.35,0.93,0.46},{-0.81,1.46,-0.3},{88,173,218}},
		{"Skin",{0.31,0.58,0.36},{-0.195,2.14,-0.69},{235,177,135}},
		{"KitPrimary",{0.35,0.93,0.46},{0.81,1.46,-0.3},{88,173,218}},
		{"Skin",{0.31,0.58,0.36},{0.195,2.14,-0.69},{235,177,135}},
	}},
	{name="Raised Scarf",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{138,83,58}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"Hair",{1.205,0.25,1.08},{0,3.455,0},{39,30,39}},
		{"Hair",{0.19,0.29,0.7},{-0.49,3.24,0.16},{39,30,39}},
		{"KitPrimary",{0.39,1.38,0.43},{-0.93,2.52,-0.1},{88,173,218}},
		{"Skin",{0.33,0.35,0.34},{-0.98,3.31,-0.17},{138,83,58}},
		{"KitPrimary",{0.39,1.38,0.43},{0.93,2.52,-0.1},{88,173,218}},
		{"Skin",{0.33,0.35,0.34},{0.98,3.31,-0.17},{138,83,58}},
		{"KitPrimary",{2.57,0.34,0.13},{0,3.81,-0.2},{88,173,218}},
		{"KitTrim",{0.2,0.33,0.05},{-0.9,3.81,-0.28},{34,52,81}},
		{"KitTrim",{0.2,0.33,0.05},{-0.45,3.81,-0.28},{34,52,81}},
		{"KitTrim",{0.2,0.33,0.05},{0,3.81,-0.28},{34,52,81}},
		{"KitTrim",{0.2,0.33,0.05},{0.45,3.81,-0.28},{34,52,81}},
		{"KitTrim",{0.2,0.33,0.05},{0.9,3.81,-0.28},{34,52,81}},
	}},
	{name="Flat Cap & Coat",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{185,121,80}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"Hair",{1.205,0.25,1.08},{0,3.455,0},{99,81,72}},
		{"Hair",{0.19,0.29,0.7},{-0.49,3.24,0.16},{99,81,72}},
		{"KitTrim",{1.21,0.14,0.38},{0,3.45,-0.57},{34,52,81}},
		{"KitTrim",{1.32,0.2,0.86},{0,2.16,-0.16},{34,52,81}},
		{"KitPrimary",{0.28,0.88,0.15},{-0.38,1.7,-0.575},{88,173,218}},
		{"KitTrim",{0.29,0.125,0.17},{-0.38,1.27,-0.58},{34,52,81}},
		{"KitPrimary",{0.38,1.13,0.46},{-0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{-0.89,0.67,-0.16},{185,121,80}},
		{"KitPrimary",{0.38,1.13,0.46},{0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{0.89,0.67,-0.16},{185,121,80}},
	}},
	{name="Knit Bobble Hat",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{109,64,46}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"KitPrimary",{1.24,0.38,1.09},{0,3.46,0},{88,173,218}},
		{"KitTrim",{1.33,0.14,1.17},{0,3.32,0},{34,52,81}},
		{"KitTrim",{0.3,0.24,0.3},{0,3.73,0},{34,52,81}},
		{"KitTrim",{1.32,0.2,0.86},{0,2.16,-0.16},{34,52,81}},
		{"KitPrimary",{0.28,0.88,0.15},{-0.38,1.7,-0.575},{88,173,218}},
		{"KitTrim",{0.29,0.125,0.17},{-0.38,1.27,-0.58},{34,52,81}},
		{"KitPrimary",{0.38,1.13,0.46},{-0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{-0.89,0.67,-0.16},{109,64,46}},
		{"KitPrimary",{0.38,1.13,0.46},{0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{0.89,0.67,-0.16},{109,64,46}},
	}},
	{name="Flag Waver",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{210,152,112}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"KitPrimary",{1.24,0.38,1.09},{0,3.46,0},{88,173,218}},
		{"KitTrim",{1.33,0.14,1.17},{0,3.32,0},{34,52,81}},
		{"KitPrimary",{0.38,1.13,0.46},{-0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{-0.89,0.67,-0.16},{210,152,112}},
		{"KitPrimary",{0.38,0.94,0.42},{0.93,2.11,-0.19},{88,173,218}},
		{"Skin",{0.34,0.35,0.31},{0.93,2.72,-0.24},{210,152,112}},
		{"Fixed",{0.078,2.07,0.078},{0.91,3.2,-0.4},{174,190,199}},
		{"KitPrimary",{1.34,0.77,0.08},{0.25,3.77,-0.411},{88,173,218}},
		{"KitTrim",{1.34,0.15,0.035},{0.25,3.52,-0.462},{34,52,81}},
	}},
	{name="Young Supporter",parts={
		{"KitPrimary",{1.52,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.06,1.09,1.05},{0,2.49,0},{171,112,83}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.57,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.57,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.25,-0.54},{88,51,55}},
		{"KitPrimary",{1.14,0.38,1.09},{0,3.1,0},{88,173,218}},
		{"KitTrim",{1.23,0.14,1.17},{0,2.96,0},{34,52,81}},
		{"KitTrim",{0.3,0.24,0.3},{0,3.37,0},{34,52,81}},
		{"KitTrim",{1.32,0.2,0.86},{0,2.16,-0.16},{34,52,81}},
		{"KitPrimary",{0.28,0.88,0.15},{-0.38,1.7,-0.575},{88,173,218}},
		{"KitTrim",{0.29,0.125,0.17},{-0.38,1.27,-0.58},{34,52,81}},
		{"KitPrimary",{0.38,1.13,0.46},{-0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{-0.89,0.67,-0.16},{171,112,83}},
		{"KitPrimary",{0.38,1.13,0.46},{0.92,1.27,-0.1},{88,173,218}},
		{"Skin",{0.31,0.3,0.36},{0.89,0.67,-0.16},{171,112,83}},
	}},
	{name="Folded Arms",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{227,168,126}},
		{"Fixed",{1.59,0.44,1.25},{0,0.22,-0.07},{52,68,89}},
		{"Fixed",{0.52,0.29,0.56},{-0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{-0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.52,0.29,0.56},{0.45,0.15,-0.7},{35,48,71}},
		{"Fixed",{0.095,0.095,0.03},{0.225,2.93,-0.535},{38,49,68}},
		{"Fixed",{0.26,0.067,0.045},{0,2.61,-0.54},{88,51,55}},
		{"Hair",{1.205,0.25,1.08},{0,3.455,0},{102,80,68}},
		{"Hair",{0.19,0.29,0.7},{-0.49,3.24,0.16},{102,80,68}},
		{"KitTrim",{1.32,0.2,0.86},{0,2.16,-0.16},{34,52,81}},
		{"KitPrimary",{0.28,0.88,0.15},{-0.38,1.7,-0.575},{88,173,218}},
		{"KitTrim",{0.29,0.125,0.17},{-0.38,1.27,-0.58},{34,52,81}},
		{"KitPrimary",{0.79,0.32,0.29},{-0.51,1.67,-0.55},{88,173,218}},
		{"KitPrimary",{0.79,0.32,0.29},{0.51,1.67,-0.55},{88,173,218}},
	}},
}
Supporters.FAR={
	{name="Beanie & Scarf",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{199,135,89}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{34,52,81}},
	}},
	{name="Clapping Fan",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{235,177,135}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{56,39,44}},
	}},
	{name="Raised Scarf",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{138,83,58}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{34,52,81}},
	}},
	{name="Flat Cap & Coat",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{185,121,80}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{99,81,72}},
	}},
	{name="Knit Bobble Hat",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{109,64,46}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{34,52,81}},
	}},
	{name="Flag Waver",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{210,152,112}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{34,52,81}},
	}},
	{name="Young Supporter",parts={
		{"KitPrimary",{1.52,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.06,1.09,1.05},{0,2.49,0},{171,112,83}},
		{"KitTrim",{1.19,0.26,1.06},{0,3.07,0},{34,52,81}},
	}},
	{name="Folded Arms",parts={
		{"KitPrimary",{1.7,1.5,1.06},{0,1.3,0},{88,173,218}},
		{"Skin",{1.16,1.09,1.05},{0,2.85,0},{227,168,126}},
		{"KitTrim",{1.29,0.26,1.06},{0,3.43,0},{102,80,68}},
	}},
}
-- ChatGPT's matchday-and-supporters stands (assets/matchday-supporters/stands, uploaded 19 Dec 2026).
-- Six 1024 x 1024 sheets; CLUB_ART[club] = { sheet, x, y } is the club's 256 x 256 cell. Add a PIECES offset
-- for ImageRectOffset and use its size for ImageRectSize. Your own club has no sheet.
Supporters.SHEETS={
	"rbxassetid://110800853683701",
	"rbxassetid://125328258417776",
	"rbxassetid://104135847585528",
	"rbxassetid://112125032113986",
	"rbxassetid://127813010719754",
	"rbxassetid://101511385029883",
}
Supporters.PIECES={flag={0,0,124,96},crowd={132,0,124,96},scarf={0,100,256,56},banner={0,160,256,96}}
Supporters.CLUB_ART={
	["Not So Real Madrid"]={1,0,0},
	["Barcelonely"]={1,256,0},
	["Manchester Untied"]={1,512,0},
	["Liverpuddle"]={1,768,0},
	["Arsenull"]={1,0,256},
	["Chelsea Buns"]={1,256,256},
	["Spurz"]={1,512,256},
	["Bayern Munchies"]={1,768,256},
	["Paris Saint-Germaine"]={1,0,512},
	["Juventusk"]={1,256,512},
	["Ajacks"]={1,512,512},
	["Celtick"]={1,768,512},
	["Rangerz"]={1,0,768},
	["Manchester Kitty"]={1,256,768},
	["Newcastle Unitea"]={1,512,768},
	["Aston Vanilla"]={1,768,768},
	["Athletic-ish Madrid"]={2,0,0},
	["Inter Milamb"]={2,256,0},
	["AC Milan-Ese"]={2,512,0},
	["Nappoli"]={2,768,0},
	["Borussia Dortmunch"]={2,0,256},
	["Benficka"]={2,256,256},
	["Linfeeld"]={2,512,256},
	["Glentoe-Ran"]={2,768,256},
	["Crustaders"]={2,0,512},
	["Cliftonvillains"]={2,256,512},
	["FC Portly"]={2,512,512},
	["Sporting Lisbonk"]={2,768,512},
	["Bayer Leverkookin"]={2,0,768},
	["RB Leapzig"]={2,256,768},
	["Olympique Marshmallow"]={2,512,768},
	["AS Monocle"]={2,768,768},
	["AS Romer"]={3,0,0},
	["Atalantis"]={3,256,0},
	["PSV Eindhoovering"]={3,512,0},
	["Feyenoodle"]={3,768,0},
	["Galatasorry"]={3,0,256},
	["Fenerbatchy"]={3,256,256},
	["Villa-Real-Ish"]={3,512,256},
	["Real Bettis"]={3,768,256},
	["Brighton & Hove Albino"]={3,0,512},
	["Crystal Pal-Ace"]={3,256,512},
	["Nottingham Forgot"]={3,512,512},
	["Evertoffee"]={3,768,512},
	["Bournemouse"]={3,0,768},
	["Larne-ing Curve"]={3,256,768},
	["Coleraine-Coat"]={3,512,768},
	["Ballymeanies"]={3,768,768},
	["Portadoon"]={4,0,0},
	["Glenavoid"]={4,256,0},
	["Dungannon Swiftlets"]={4,512,0},
	["Inter Miaowmi"]={4,768,0},
	["Al Gnasher"]={4,0,256},
	["Al Hilarious"]={4,256,256},
	["Al Itty-Bitty"]={4,512,256},
	["Al Ahoy-li"]={4,768,256},
	["Al Quesadilla"]={4,0,512},
	["Trabzonsprout"]={4,256,512},
	["Beshiktickles"]={4,512,512},
	["Los Angelfish FC"]={4,768,512},
	["Chicago Fire Engines"]={4,0,768},
	["Orlando Silly SC"]={4,256,768},
	["Vancouver Nightcaps"]={4,512,768},
	["Flamingo"]={4,768,768},
	["Santoast"]={5,0,0},
	["West Ham Sandwich"]={5,256,0},
	["Fullhamster"]={5,512,0},
	["Breadford"]={5,768,0},
	["Thunderland"]={5,0,256},
	["Leeks United"]={5,256,256},
	["Eintracht Frankfurters"]={5,512,256},
	["VfB Stuttgrrr"]={5,768,256},
	["Real Socks-iedad"]={5,0,512},
	["Athletic Bilbow"]={5,256,512},
	["Lazy-o"]={5,512,512},
	["Como Komodo"]={5,768,512},
	["Fiorentiny"]={5,0,768},
	["Olympique Lie-On"]={5,256,768},
	["Woolves"]={5,512,768},
	["Burntley"]={5,768,768},
	["Mouthampton"]={6,0,0},
	["Middlesbroth"]={6,256,0},
	["Birmingjam City"]={6,512,0},
	["Wrecksham"]={6,768,0},
	["Norwitch City"]={6,0,256},
	["Whatford"]={6,256,256},
	["Smoke City"]={6,512,256},
	["Queens Park Strangers"]={6,768,256},
	["Heart Of Midlotion"]={6,0,512},
	["Derby Countdown"]={6,256,512},
	["Bolt-On Wanderers"]={6,512,512},
	["Hibernation"]={6,768,512},
	["Aber-Dabber-Deen"]={6,0,768},
	["Sheffield Wet Wednesday"]={6,256,768},
	["Shamrock Roarers"]={6,512,768},
}
-- image, ImageRectOffset, ImageRectSize for a club's piece ("flag", "crowd", "scarf", "banner"); nil if none
function Supporters.artFor(club,piece)
	local a=Supporters.CLUB_ART[club]
	local p=Supporters.PIECES[piece or "flag"]
	if not a or not p then return nil end
	return Supporters.SHEETS[a[1]],Vector2.new(a[2]+p[1],a[3]+p[2]),Vector2.new(p[3],p[4])
end
-- Put a club's piece on a part face with a SurfaceGui ImageLabel (world parts only: SurfaceGuis don't
-- draw in a ViewportFrame). Returns the SurfaceGui, or nil if the club has no art.
function Supporters.paint(part,face,club,piece)
	local image,offset,size=Supporters.artFor(club,piece)
	if not image then return nil end
	local gui=Instance.new("SurfaceGui")
	gui.Name="SupporterArt"
	gui.Face=face or Enum.NormalId.Front
	gui.CanvasSize=Vector2.new(size.X,size.Y)
	gui.LightInfluence=0
	gui.MaxDistance=250
	local pic=Instance.new("ImageLabel")
	pic.Size=UDim2.fromScale(1,1)
	pic.BackgroundTransparency=1
	pic.Image=image
	pic.ImageRectOffset=offset
	pic.ImageRectSize=size
	pic.Parent=gui
	gui.Parent=part
	return gui
end
-- Each club's flag (124 x 96) and stand banner (256 x 96), cut from the six sheets above and uploaded one by
-- one (20 Dec 2026), because a ViewportFrame (the 3D match view) can't crop a sheet: they go on as Decals.
-- StadiumBuilder puts them on: away flag wavers and the away bay's front banner (info.awayClub), and at a
-- league club's own ground (tour), the home flags and banner (info.clubName). Your own club has none.
Supporters.FLAGS={
	["AC Milan-Ese"]=126574708696133,
	["AS Monocle"]=89578536335473,
	["AS Romer"]=92027353412191,
	["Aber-Dabber-Deen"]=134554372494563,
	["Ajacks"]=118381406803595,
	["Al Ahoy-li"]=113263407492310,
	["Al Gnasher"]=105551842697078,
	["Al Hilarious"]=92308035025822,
	["Al Itty-Bitty"]=93806192388353,
	["Al Quesadilla"]=86948003142114,
	["Arsenull"]=113333520387425,
	["Aston Vanilla"]=72832494874618,
	["Atalantis"]=122682517468346,
	["Athletic Bilbow"]=91927633709765,
	["Athletic-ish Madrid"]=112526591586935,
	["Ballymeanies"]=125799569584885,
	["Barcelonely"]=124747204268063,
	["Bayer Leverkookin"]=115332027640712,
	["Bayern Munchies"]=126770574783911,
	["Benficka"]=83296384832151,
	["Beshiktickles"]=129270975893954,
	["Birmingjam City"]=84373616262519,
	["Bolt-On Wanderers"]=126668155386759,
	["Borussia Dortmunch"]=113185121918449,
	["Bournemouse"]=130340067596584,
	["Breadford"]=121600267917905,
	["Brighton & Hove Albino"]=98008802078768,
	["Burntley"]=99084110456096,
	["Celtick"]=110744704050593,
	["Chelsea Buns"]=134669818801861,
	["Chicago Fire Engines"]=99196786110059,
	["Cliftonvillains"]=111247244136332,
	["Coleraine-Coat"]=84771751927736,
	["Como Komodo"]=79672689129838,
	["Crustaders"]=79069074012275,
	["Crystal Pal-Ace"]=136034118028546,
	["Derby Countdown"]=106630616035655,
	["Dungannon Swiftlets"]=127907754480380,
	["Eintracht Frankfurters"]=82692417370019,
	["Evertoffee"]=110423727831827,
	["FC Portly"]=136184008846296,
	["Fenerbatchy"]=111681256044681,
	["Feyenoodle"]=136677718824490,
	["Fiorentiny"]=94819866652427,
	["Flamingo"]=133058291559369,
	["Fullhamster"]=92523084866840,
	["Galatasorry"]=135958820979466,
	["Glenavoid"]=94398787206276,
	["Glentoe-Ran"]=99238134100263,
	["Heart Of Midlotion"]=95084501201769,
	["Hibernation"]=131394451685972,
	["Inter Miaowmi"]=120875292802924,
	["Inter Milamb"]=118506141126537,
	["Juventusk"]=81925570048608,
	["Larne-ing Curve"]=118462317767710,
	["Lazy-o"]=139957565578058,
	["Leeks United"]=77207923149636,
	["Linfeeld"]=130934088081195,
	["Liverpuddle"]=139995217378390,
	["Los Angelfish FC"]=134371169543272,
	["Manchester Kitty"]=104836499875915,
	["Manchester Untied"]=105050695142177,
	["Middlesbroth"]=87431370918310,
	["Mouthampton"]=124270762151310,
	["Nappoli"]=127712985191190,
	["Newcastle Unitea"]=76001577900253,
	["Norwitch City"]=100769470226463,
	["Not So Real Madrid"]=134614855426569,
	["Nottingham Forgot"]=137244978972518,
	["Olympique Lie-On"]=122357863190819,
	["Olympique Marshmallow"]=115803028199755,
	["Orlando Silly SC"]=119897476978410,
	["PSV Eindhoovering"]=98279298839868,
	["Paris Saint-Germaine"]=135424834697249,
	["Portadoon"]=106815076314021,
	["Queens Park Strangers"]=136413465955678,
	["RB Leapzig"]=132272942467142,
	["Rangerz"]=139764140833991,
	["Real Bettis"]=137648730042563,
	["Real Socks-iedad"]=75373444127640,
	["Santoast"]=75305521846934,
	["Shamrock Roarers"]=100506860608992,
	["Sheffield Wet Wednesday"]=106915098145384,
	["Smoke City"]=121955545395565,
	["Sporting Lisbonk"]=116912843561328,
	["Spurz"]=104729907713991,
	["Thunderland"]=110703789864875,
	["Trabzonsprout"]=107029348668784,
	["Vancouver Nightcaps"]=127442835508587,
	["VfB Stuttgrrr"]=73278218334537,
	["Villa-Real-Ish"]=86084938180290,
	["West Ham Sandwich"]=107264418340329,
	["Whatford"]=135545147490412,
	["Woolves"]=79489632807298,
	["Wrecksham"]=123965645989801,
}
Supporters.BANNERS={
	["AC Milan-Ese"]=75872115828186,
	["AS Monocle"]=117800272018776,
	["AS Romer"]=101170541442868,
	["Aber-Dabber-Deen"]=137940847061418,
	["Ajacks"]=116889452824908,
	["Al Ahoy-li"]=95880238631289,
	["Al Gnasher"]=74634839982196,
	["Al Hilarious"]=132035242951744,
	["Al Itty-Bitty"]=76754886931741,
	["Al Quesadilla"]=74812202003599,
	["Arsenull"]=122743567245633,
	["Aston Vanilla"]=129260571599968,
	["Atalantis"]=133153548437302,
	["Athletic Bilbow"]=90244461059500,
	["Athletic-ish Madrid"]=86811584203965,
	["Ballymeanies"]=80015835733879,
	["Barcelonely"]=136098452187897,
	["Bayer Leverkookin"]=72197525053868,
	["Bayern Munchies"]=71852955651914,
	["Benficka"]=78700775587448,
	["Beshiktickles"]=74822392936399,
	["Birmingjam City"]=140322436759266,
	["Bolt-On Wanderers"]=126684934969642,
	["Borussia Dortmunch"]=72407873009327,
	["Bournemouse"]=106856031253126,
	["Breadford"]=90431817941818,
	["Brighton & Hove Albino"]=110666286514020,
	["Burntley"]=113520113171486,
	["Celtick"]=108481296280399,
	["Chelsea Buns"]=96021544434385,
	["Chicago Fire Engines"]=103136794809457,
	["Cliftonvillains"]=112988391135761,
	["Coleraine-Coat"]=125550797041512,
	["Como Komodo"]=119650385829925,
	["Crustaders"]=101667809276703,
	["Crystal Pal-Ace"]=118870679442265,
	["Derby Countdown"]=113734483885460,
	["Dungannon Swiftlets"]=93898885338160,
	["Eintracht Frankfurters"]=82699240384473,
	["Evertoffee"]=127499655049544,
	["FC Portly"]=109129362170772,
	["Fenerbatchy"]=78957387403545,
	["Feyenoodle"]=77449149749084,
	["Fiorentiny"]=78693418622395,
	["Flamingo"]=81915659810751,
	["Fullhamster"]=82756015909966,
	["Galatasorry"]=135926262208569,
	["Glenavoid"]=104570236953232,
	["Glentoe-Ran"]=125565116439305,
	["Heart Of Midlotion"]=74486507511569,
	["Hibernation"]=135596157145900,
	["Inter Miaowmi"]=132610065364696,
	["Inter Milamb"]=123072224307989,
	["Juventusk"]=104861901430279,
	["Larne-ing Curve"]=129050762397786,
	["Lazy-o"]=106134921820596,
	["Leeks United"]=101741157709413,
	["Linfeeld"]=122425415543345,
	["Liverpuddle"]=109796129367109,
	["Los Angelfish FC"]=121129843067528,
	["Manchester Kitty"]=70903194223592,
	["Manchester Untied"]=124566308694637,
	["Middlesbroth"]=82500684331861,
	["Mouthampton"]=76986180434274,
	["Nappoli"]=133631382510455,
	["Newcastle Unitea"]=106384091580981,
	["Norwitch City"]=131053328111395,
	["Not So Real Madrid"]=113007815326515,
	["Nottingham Forgot"]=93473650901143,
	["Olympique Lie-On"]=107070059091580,
	["Olympique Marshmallow"]=87746517358530,
	["Orlando Silly SC"]=108625426816775,
	["PSV Eindhoovering"]=78278097569888,
	["Paris Saint-Germaine"]=100249841236899,
	["Portadoon"]=137979147667430,
	["Queens Park Strangers"]=121660663078204,
	["RB Leapzig"]=113981927856173,
	["Rangerz"]=97324613139824,
	["Real Bettis"]=124547306636160,
	["Real Socks-iedad"]=120148114280578,
	["Santoast"]=81351450130789,
	["Shamrock Roarers"]=104930633984917,
	["Sheffield Wet Wednesday"]=108338384150121,
	["Smoke City"]=108453272566494,
	["Sporting Lisbonk"]=78336502991809,
	["Spurz"]=97639760623079,
	["Thunderland"]=70872538266427,
	["Trabzonsprout"]=111948716334178,
	["Vancouver Nightcaps"]=137413426300742,
	["VfB Stuttgrrr"]=139069975547193,
	["Villa-Real-Ish"]=81179587582395,
	["West Ham Sandwich"]=120257770367526,
	["Whatford"]=74680848282431,
	["Woolves"]=72728771811795,
	["Wrecksham"]=88576511194285,
}
-- Eight made-up sponsors for the pitchside boards (assets/matchday-show/boards, 1024 x 256, uploaded 20 Dec). 22 Dec: these
-- replaced assets/parody-boards, whose logos copied real brands too closely for a public game. Don't put those back.
-- Three more to add at the end once uploaded (assets/fcg-tv, 1024 x 256): pie-another-day, var-from-home, shin-digs
-- crossbar-cola, top-bins, extra-thyme, knee-slide, nutmeg-sports, offside-airlines, clean-sheet, var-burgers
Supporters.BOARDS={101775052469389,100565739350715,127595008777380,89967269419095,123475622474626,92471723186442,120161163624826,112561152656746}
pcall(function()
	local D=require(game:GetService("ReplicatedStorage"):WaitForChild("FootballData",3))
	for _,k in ipairs({"board-pie","board-var","board-shin"}) do
		local id=tonumber(string.match(D.art(k),"%d+$"))
		if id then table.insert(Supporters.BOARDS,id) end
	end
end)
-- THE FANS MATCH THE PLAYERS (Mark 24 Dec: "All the fans and stuff aren't the same as the players anymore").
-- Supporters.rounded(shapes) = the same eight fans in the players' own sculpted shapes (shapes = PlayerShapes.PARTS), as
-- { NEAR, FAR }. A piece gets look = the shape ("ball" = Roblox's own sphere) and mesh = the shape's true size; its part size
-- stays small for hair and faces, so isDetail still takes them away far off. Never more pieces than the block fan, but a
-- far fan has one extra (his eyes, face = true: left out of the match view). Fans face -Z; the shapes face +Z.
Supporters.HAIR={["Clapping Fan"]="hair_short",["Raised Scarf"]="hair_curly",["Folded Arms"]="hair_slick"}
local roundCache
function Supporters.rounded(shapes)
	if roundCache then return roundCache end
	local function build(art,far)
		local head
		for _,d in ipairs(art.parts) do if d[1]=="Skin" and d[2][1]>1 then head=d end end
		local hy=head[3][2]
		local k=head[2][1]/1.16*.97 -- the wee lad's head is smaller
		local out,seen={},{}
		local function add(d,role,look,mesh,at,size,colour)
			table.insert(out,{role or d[1],size or d[2],at or d[3],colour or d[4],look=look,mesh=mesh})
		end
		local function onHead(d,role,look,grow,size,colour)
			local m=shapes[look]
			local g=k*(grow or 1)
			add(d,role,look,{m.s[1]*g,m.s[2]*g,m.s[3]*g},{-m.c[1]*k,hy+m.c[2]*k,-m.c[3]*k},size,colour)
			return out[#out]
		end
		local INK,TOP={12,12,16},{1.2,.9,1.1}
		local hat=art.name=="Beanie & Scarf" or art.name=="Knit Bobble Hat" or art.name=="Flag Waver" or art.name=="Young Supporter"
		for _,d in ipairs(art.parts) do
			local role,w,h,z,y=d[1],d[2][1],d[2][2],d[2][3],d[3][2]
			if h==1.5 then add(d,nil,"torso",{w,1.64,1.04})
			elseif d==head then onHead(d,nil,"head",nil,d[2])
			elseif far then -- his cap: a woolly hat in the club's colour, or his own hair
				onHead(d,(hat or art.name=="Flat Cap & Coat") and "KitTrim" or "Hair","hair_buzz",hat and 1.06 or 1.02,TOP)
				onHead(d,"Fixed","eyes",nil,{.8,.36,.07},INK).face=true
			elseif role=="Fixed" and w==.095 then -- two dots become his real eyes
				if not seen.eyes then seen.eyes=true onHead(d,nil,"eyes",nil,{.8,.36,.07},INK) end
			elseif role=="Fixed" and w==.26 then onHead(d,nil,"smirk",nil,{.54,.14,.07})
			elseif role=="Fixed" and w==1.59 then add(d,nil,"shorts",{1.62,.62,1.35})
			elseif role=="Fixed" and w==.52 then add(d,nil,"ball",{.56,.4,.8})
			elseif role=="Hair" then
				if not seen.hair then
					seen.hair=true
					local cap=art.name=="Flat Cap & Coat"
					onHead(d,cap and "KitTrim" or nil,cap and "hair_buzz" or Supporters.HAIR[art.name] or "hair_short",cap and 1.06 or 1,TOP)
				end
			elseif role=="KitPrimary" and h==.38 then onHead(d,nil,"hair_buzz",1.06,TOP) -- woolly hat
			elseif role=="KitTrim" and h==.14 and w>1.2 and z>1 then add(d,nil,"band",{1.68*k,.26,1.54*k},{0,hy+.4*k,0})
			elseif role=="KitTrim" and h==.14 then add(d,nil,"ball",{1.25*k,.16,.95},{0,hy+.36*k,-.62}) -- the peak of the flat cap
			elseif role=="KitTrim" and w<=.42 and h>=.2 and h<=.42 and y>hy+.5 and art.name~="Raised Scarf" then add(d,nil,"ball",{.5,.46,.5},{0,hy+.92*k,0}) -- bobble
			elseif role=="KitTrim" and w==1.32 and z==.86 then add(d,nil,"band",{1.42,.36,1.2},{0,hy-.72*k,-.02}) -- scarf
			elseif role=="KitPrimary" and w==.79 then add(d,nil,"ball",{.95,.44,.46}) -- folded arms
			elseif role=="KitPrimary" and w<.4 and h>.9 and z>.4 then add(d,nil,"sleeve",{.54,h*1.08,.62})
			elseif role=="Skin" then add(d,nil,"ball",{.42,math.max(.44,h*1.1),.44})
			else table.insert(out,d) end -- flags, scarves held up, scarf tails
		end
		return {name=art.name,parts=out}
	end
	roundCache={NEAR={},FAR={}}
	for i,art in ipairs(Supporters.NEAR) do roundCache.NEAR[i]=build(art,false) end
	for i,art in ipairs(Supporters.FAR) do roundCache.FAR[i]=build(art,true) end
	return roundCache
end
-- FAR-GROUND DETAIL (Mark 21 Dec, "optimised so everyone can play"): each player's own screen takes a far ground's
-- fans down to body and head (StickerBook's ground watcher). A fan's wee pieces (eyes, mouth, hands, scarves, caps,
-- hair, shoes) are the parts thinner than 1 stud across or high; the body, head and flag cloth stay.
function Supporters.isDetail(name,size)
	if name~="Supporter" and name~="Cap" and string.sub(name,1,5)~="Cheer" then return false end
	return size.X<1 or size.Y<1
end
return Supporters
