-- ReplicatedStorage. Pixel origins from assets/ui/crest-map.csv.
local cells={
	["Not So Real Madrid"]={"A",0,0},
	["Barcelonely"]={"A",256,0},
	["Manchester Untied"]={"A",512,0},
	["Liverpuddle"]={"A",768,0},
	["Arsenull"]={"A",0,256},
	["Chelsea Buns"]={"A",256,256},
	["Spurz"]={"A",512,256},
	["Bayern Munchies"]={"A",768,256},
	["Paris Saint-Germaine"]={"A",0,512},
	["Juventusk"]={"A",256,512},
	["Ajacks"]={"A",512,512},
	["Celtick"]={"A",768,512},
	["Rangerz"]={"A",0,768},
	["Manchester Kitty"]={"A",256,768},
	["Newcastle Unitea"]={"A",512,768},
	["Aston Vanilla"]={"A",768,768},
	["Athletic-ish Madrid"]={"B",0,0},
	["Inter Milamb"]={"B",256,0},
	["AC Milan-Ese"]={"B",512,0},
	["Nappoli"]={"B",768,0},
	["Borussia Dortmunch"]={"B",0,256},
	["Benficka"]={"B",256,256},
	["Linfeeld"]={"B",512,256},
	["Glentoe-Ran"]={"B",768,256},
	["Crustaders"]={"B",0,512},
	["Cliftonvillains"]={"B",256,512},
	["FC Portly"]={"B",512,512},
	["Sporting Lisbonk"]={"B",768,512},
	["Bayer Leverkookin"]={"B",0,768},
	["RB Leapzig"]={"B",256,768},
	["Olympique Marshmallow"]={"B",512,768},
	["AS Monocle"]={"B",768,768},
	["AS Romer"]={"C",0,0},
	["Atalantis"]={"C",256,0},
	["PSV Eindhoovering"]={"C",512,0},
	["Feyenoodle"]={"C",768,0},
	["Galatasorry"]={"C",0,256},
	["Fenerbatchy"]={"C",256,256},
	["Villa-Real-Ish"]={"C",512,256},
	["Real Bettis"]={"C",768,256},
	["Brighton & Hove Albino"]={"C",0,512},
	["Crystal Pal-Ace"]={"C",256,512},
	["Nottingham Forgot"]={"C",512,512},
	["Evertoffee"]={"C",768,512},
	["Bournemouse"]={"C",0,768},
	["Larne-ing Curve"]={"C",256,768},
	["Coleraine-Coat"]={"C",512,768},
	["Ballymeanies"]={"C",768,768},
	["Portadoon"]={"D",0,0},
	["Glenavoid"]={"D",256,0},
	["Dungannon Swiftlets"]={"D",512,0},
	-- More stars (Dec 2026): sheets E and F are drawn (GPT, art/new-club-crests-e-f; same cells).
	-- They show the shirt-coloured badge until CRESTS_E / CRESTS_F are uploaded and their ids set.
	["Inter Miaowmi"]={"E",0,0},
	["Al Gnasher"]={"E",256,0},
	["Al Hilarious"]={"E",512,0},
	["Al Itty-Bitty"]={"E",768,0},
	["Al Ahoy-li"]={"E",0,256},
	["Al Quesadilla"]={"E",256,256},
	["Trabzonsprout"]={"E",512,256},
	["Beshiktickles"]={"E",768,256},
	["Los Angelfish FC"]={"E",0,512},
	["Chicago Fire Engines"]={"E",256,512},
	["Orlando Silly SC"]={"E",512,512},
	["Vancouver Nightcaps"]={"E",768,512},
	["Flamingo"]={"E",0,768},
	["Santoast"]={"E",256,768},
	["West Ham Sandwich"]={"E",512,768},
	["Fullhamster"]={"E",768,768},
	["Breadford"]={"F",0,0},
	["Thunderland"]={"F",256,0},
	["Leeks United"]={"F",512,0},
	["Eintracht Frankfurters"]={"F",768,0},
	["VfB Stuttgrrr"]={"F",0,256},
	["Real Socks-iedad"]={"F",256,256},
	["Athletic Bilbow"]={"F",512,256},
	["Lazy-o"]={"F",768,256},
	["Como Komodo"]={"F",0,512},
	["Fiorentiny"]={"F",256,512},
	["Olympique Lie-On"]={"F",512,512},
	["Woolves"]={"F",768,512},
	-- Lower-league clubs (Dec 2026): sheet G isn't drawn yet either, so shirt-coloured badges for now.
	["Burntley"]={"G",0,0},
	["Mouthampton"]={"G",256,0},
	["Middlesbroth"]={"G",512,0},
	["Birmingjam City"]={"G",768,0},
	["Wrecksham"]={"G",0,256},
	["Norwitch City"]={"G",256,256},
	["Whatford"]={"G",512,256},
	["Smoke City"]={"G",768,256},
	["Queens Park Strangers"]={"G",0,512},
	["Heart Of Midlotion"]={"G",256,512},
	["Derby Countdown"]={"G",512,512},
	["Bolt-On Wanderers"]={"G",768,512},
	["Hibernation"]={"G",0,768},
	["Aber-Dabber-Deen"]={"G",256,768},
	["Sheffield Wet Wednesday"]={"G",512,768},
	["Shamrock Roarers"]={"G",768,768},
}
local Crests={cells=cells}
function Crests.mount(parent,club,images)
	local cell=cells[club.name]
	local source=cell and images[cell[1]]
	if source and source~="" then
		local icon=Instance.new("ImageLabel")
		icon.Size=UDim2.fromScale(1,1)
		icon.BackgroundTransparency=1
		icon.Image=source
		icon.ImageRectOffset=Vector2.new(cell[2],cell[3])
		icon.ImageRectSize=Vector2.new(256,256)
		icon.ScaleType=Enum.ScaleType.Fit
		icon.Parent=parent
		-- dark badges would vanish on the navy, so they get a white backing
		local onWhite=club.name=="Spurz" or club.name=="Juventusk"
		parent.BackgroundColor3=Color3.new(1,1,1)
		parent.BackgroundTransparency=onWhite and 0 or 1
		return
	end
	-- Shirt-coloured fallback while the uploaded sheet ID is unset.
	local k=club.kit
	local function band(x,y,w,h,col)
		local p=Instance.new("Frame")
		p.Position=UDim2.fromScale(x,y)
		p.Size=UDim2.fromScale(w,h)
		p.BorderSizePixel=0
		p.BackgroundColor3=Color3.fromRGB(col[1],col[2],col[3])
		p.Parent=parent
	end
	band(.1,.1,.8,.8,k.shirt)
	band(.21,.1,.15,.8,k.trim)
	band(.64,.1,.15,.8,k.trim)
	band(.1,.42,.8,.16,k.trim)
end
return Crests
