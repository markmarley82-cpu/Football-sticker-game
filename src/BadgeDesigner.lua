-- Shared custom crest renderer. Numeric design choices only, no external decals.
local Badge={}
Badge.shapes={"Round","Square","Diamond","Shield","Hexagon","Arch","Kite","Pennant","Octagon","Ticket","Medal","Tulip","Heater","Roundel","Oval","Heritage"}
Badge.fields={"Solid","Halves","Quarters","Stripes","Hoops","Sash","Cross","Chevrons","Checks","Rays","Bullseye","Peaks","Dots","Diamonds","Waves","Split"}
Badge.edges={"Classic","Double","Bold","Stitched","Light","Inlaid"}
Badge.plates={"Open","Disc","Diamond","Box","Burst","Ring"}
Badge.layers={"field","motif","rim","symbol","detail"}
Badge.names={"Base","Backdrop","Border","Logo","Accent"}
Badge.palette={0x0B132B,0x344057,0x707A8C,0xB0BFCE,0xF8FAFF,0xFFE4B0,0xDB9F57,0x854624,
	0x820C32,0xCF153A,0xFF4A48,0xFF7831,0xFFB900,0xFFE342,0xC9F641,0x61D646,
	0x075139,0x009963,0x00DF99,0x35F0D0,0x00AABA,0x72D6FF,0x1290EA,0x254DDA,
	0x142479,0x48209E,0x803BDF,0xBA99FF,0xE655ED,0xF62C89,0xFF9FB7,0x000000}
Badge.keys={"shape","badge","backdrop","edge","plate","field","motif","rim","symbol","detail","word","suffixId","year","lettering","laurel","ribbon","plaque"}
-- Shape, backdrop, edge, inset, then five palette indices.
local presets={
{4,4,2,1,24,25,13,12,10},
{1,10,1,2,10,9,5,13,11},
{5,8,4,1,13,14,1,13,1},
{8,6,5,1,8,10,5,6,12},
{9,9,2,1,20,21,1,13,11},
{3,2,1,1,27,26,28,14,11},
{1,4,3,2,17,18,5,5,1},
{7,15,6,1,25,24,22,5,10},
{11,10,1,1,10,9,13,13,12},
{6,12,2,1,17,18,6,13,12},
{2,5,2,1,22,23,5,10,9},
{10,3,1,1,27,26,6,6,12},
{12,16,1,1,25,24,20,14,13},
{9,4,2,1,1,2,10,5,7},
{5,14,2,2,25,26,13,12,10},
{4,15,1,1,19,18,5,13,12}}
function Badge.preset(t,i)
	local a=presets[i]
	t.badge=i
	t.shape,t.backdrop,t.edge,t.plate=a[1],a[2],a[3],a[4]
	for j,k in ipairs(Badge.layers) do t[k]=Badge.palette[a[4+j]] end
	return t
end
local ink,white=0x0A1021,0xFFFFFF
function Badge.colour(n)
	return Color3.fromRGB(math.floor(n/65536),math.floor(n/256)%256,n%256)
end
function Badge.key(t)
	local fields={}
	for i,k in ipairs(Badge.keys) do fields[i]=t[k] end
	return table.concat(fields,",")..(t.badgeText and "|"..t.badgeText or "") -- (your own words come last)
end
function Badge.decode(s)
	local t={}
	local numbers,words=string.match(s,"^([^|]*)|(.+)$")
	if numbers then s,t.badgeText=numbers,words end
	local i=0
	for n in string.gmatch(s,"%d+") do
		i=i+1
		if not Badge.keys[i] then return nil end
		t[Badge.keys[i]]=tonumber(n)
	end
	if i==#Badge.keys or i==14 or i==10 then return t end -- (14: before the laurels, ribbons and year plates)
end

-- Original mirrored sprites. Seven columns include the centre pixel.
-- A is the main colour, B the accent, X ink and W the white highlights.
local sprites={
"X...... XA....X XBA..XA XBAAXAA XAAAAAA .XAAAAA XWAXXAA XWWAXAA .XWWAAW ..XWWWW ...XWXX ....XWX .....XX",
"X.....X XA...XA XAAAAAA XAXXXAA XXWWWXX XWWXWWB XWWXWWB .XWWWXB .XAAAXA ..XAABA ..XBAAB ...XXXX",
"....X.. .....X. .XXX.X. XWWWXXX XWWXAAX .XXBAAA XAXBXAX XAXBXAX .XXBAAA ...XAAX ....XXX ......X",
".XXXXX. XBBBBBX XBXAAAB XBXBAAA XBXAXAA .XXAAAX ..XAABA ..XWWWW ...XWXW ...XWWX ....XAX .....XX",
".X..... .XA...X .XBAAXA .XBAAAA .XAAAAB XAXXAAB XWWXWAA XAAAAAW XWWWBWX .XWWWXW ..XWWWW ...XXXX",
"......X X....XA XA...XA XBA.XAA XBBXABA .XBAAXW .XAAXAA .XXBXAB ..X..XA ......X",
"....XXX ..XXBBB .XAABAA .XABAAA XBBBAAB XAABABB XAAABBB XAAABBB XAABAAB .XBAAAA .XBAAAA ..XXBBB ....XXX",
"......X .....XW ....XWB ....XAA ...XAAA ...XAXX ...XAXW ..XBAXX .XABAAA XABBAAA XAXXXXX XX..XBB ....XXA",
"......X .....XA ....XAB ...XAAB ..XAABA XXAAABA XAAAAAB .XABBAA ..XAAAA ...XAAB ...XABX ..XAXX. ..XX...",
"..XXXXX .XWWAAA .XWAAAA XXWAABB XBWAABA XBWAABA .XBAAAA ..XBAAA ...XXAA .....XA ....XBB ...XXXX",
".....XX ....XWA ....XAB .....XX ...XXAA ...XAAA ....XXA .X...XA XAX..XA XABXXAA .XAAAAB ..XXAAB ....XXX",
"....XX. ...XWAX ...XAAX .XX.XX. XWAX... XAAX.XX .XX.XAA ...XWAB ..XWAAA .XWAAAB .XAABBB ..XXXXX",
"......X .....XA ....XAW ..XXAAW .XAAAXW XABAXWW XBAAXWW .XXAAAW .....XX .....XB ....XBX ....XX.",
"....XXX ..XXWAA .XWAAAA XWAAAAB XWAAAAA XAXXXAA XAXXXBA XABBBAX .XAAAXX ..XXAAA ...XAXA ...XXXX",
".....X. .....XA ....XAA ....XAB .X..XAA .XAXAAA .XAAABA XBAABBA XABBBBW XABBBWW .XAABWW ..XABBB ...XXXX",
"....XXX ...XAAA ..XAABB .XAAAAA .XAXXAA .XWWXWB ..XAAAB ...XBAA XX..XAA XAXXAAA .XAAAAA ..XXXXX",
}
-- LOGOS 33 AND UP (Mark, 24 Dec: the badges were "very limited"): 33 = your initials, the others a picture character. The second
-- value is the drawn logo that stands in where only little squares can be used (flags, the tiny badge on a match shirt).
Badge.marks={[33]={"",9},[34]={"🐉",11},[35]={"🦅",2},[36]={"🐯",5},[37]={"🐻",1},[38]={"🐘",4},[39]={"🦍",14},[40]={"🐊",27},[41]={"🐍",13},[42]={"🦖",27},[43]={"🦄",30},[44]={"🐴",30},[45]={"🐼",5},[46]={"🐵",1},[47]={"🐸",16},[48]={"🐧",16},[49]={"🐙",14},[50]={"🐬",27},[51]={"🦀",3},[52]={"🦋",3},[53]={"🦜",2},[54]={"🤖",31},[55]={"👽",14},[56]={"👻",14},[57]={"🏴‍☠️",14},[58]={"🏆",10},[59]={"💎",9},[60]={"🌋",15},[61]={"🌈",9},[62]={"🍀",22},[63]={"❄️",9},[64]={"🍕",9},[65]={"🎮",7},[66]={"🥁",7},[67]={"⚔️",20}}
-- THE 108 CRESTS, LAURELS, RIBBONS AND YEAR PLATES (GPT's art/football-heraldry, 27 Dec; packed by tools/make_badge_sheets.py). White pictures,
-- so they take your colours. Badge.crests[i] = its place on the sheets, five to a row. The nine in Badge.crestOf took over from picture
-- characters; the rest are badges 68 and up, in this order. "" = not uploaded: not offered, and a saved one shows its drawn logo.
Badge.SHEETS={crests={"rbxassetid://126094760300794","rbxassetid://100679978176777","rbxassetid://72703717842696","rbxassetid://124320459293398","rbxassetid://103099902504914"},laurels="rbxassetid://82070354049787",ribbons="rbxassetid://87293854043429"}
Badge.crests={"Dragon","Eagle","Tiger","Bear","Elephant","Horse","Cup","Clover","Swords","Lion","Wolf","Stag","Bull","Fox","Boar","Ram","Hare","Lynx","Owl","Swan","Raven","Falcon","Heron","Rooster","Swallow","Peacock","Pelican","Anchor","Ship","Lighthouse","Salmon","Wave","Dolphin","Octopus","Seahorse","Wheel","Castle","Bridge","Windmill","Cathedral","Train","Gate","Peaks","Temple","Mill","Oak","Rose","Thistle","Fleur de Lis","Maple","Pine","Sunflower","Wheat","Acorn","Hammers","Anvil","Pit Wheel","Gear","Keys","Harp","Quill","Pickaxes","Torch","Cranes","City Hall","Liner","Cliffs","Round Tower","Clock","Museum","Knot","Basalt","Football","Boot","Gloves","Flag","Whistle","Floodlights","Winged Ball","Medal","Shirt","Crown","Knight","Compass","Sun","Crescent","Lightning","Longship","Horn","Bow","Fiddle","Drum","Lyre","Book","Lantern","Bell","Spinning Wheel","Thread","Jug","Goal","Flags","Grandstand","Laurel","Stopwatch","Running Shoe","Chevrons","Fireball","Cap"}
Badge.crestOf={[34]=1,[35]=2,[36]=3,[37]=4,[38]=5,[44]=6,[58]=7,[62]=8,[67]=9}
Badge.laurels={"None","Bay","Olive","Oak","Laurel","Clover","Wheat","Palm","Heart","Cut leaf","Berry","Fern","Sprig"}
Badge.ribbons={"None","Classic","Arch","Points","High arch","Sweep","Notch","Scroll","Cut ends","Sash","Steps","Flourish","Diamond"}
Badge.plaques={"None","Shield","Classic","Hexagon"}
for i,logo in ipairs({26,29,4,28,1,28,4,12,5,2,16,32,2,16,32,21,32,16,11,18,19,27,27,27,14,27,11,19,23,24,19,8,19,24,19,19,22,25,25,25,22,22,25,22,22,20,20,20,20,20,30,21,20,15,23,19,18,24,19,9,19,9,24,7,7,7,9,7,13,21,9,31,30,31,9,9,9,13,18,11,20,30,7,30,31,15,30,20,20,10,7,9,19,22,7,21,13,15,12}) do
	Badge.crestOf[67+i]=9+i
	Badge.marks[67+i]={"",logo}
end
Badge.idOf={}
for id,i in pairs(Badge.crestOf) do Badge.idOf[i]=id end
-- the sheet a crest is on (nil until it's uploaded) and its place there
function Badge.crestAt(id)
	local i=Badge.crestOf[id]
	local sheet=i and Badge.SHEETS.crests[math.floor((i-1)/25)+1]
	if not sheet or sheet=="" then return nil end
	return sheet,Vector2.new((i-1)%25%5*204,math.floor((i-1)%25/5)*204)
end
function Badge.initials(t)
	local words=t.badgeText or (Badge.clubs[t.word].." "..Badge.suffixes[t.suffixId])
	if not words:find(" ") then return string.upper(#words<=4 and words or words:sub(1,1)) end
	local s=""
	for w in words:gmatch("%w+") do if #s<3 then s..=w:sub(1,1) end end
	return string.upper(s)
end
local logos={}
for i,rows in ipairs(sprites) do
	local pixels={}
	for row in rows:gmatch("%S+") do
		assert(#row==7,"Invalid crest row "..i)
		pixels[#pixels+1]=row..row:sub(1,6):reverse()
	end
	logos[i]=pixels
end
-- Asymmetric emblems use the entire row.
local function full(id,rows)
	local pixels={}
	for row in rows:gmatch("%S+") do
		assert(#row==13)
		pixels[#pixels+1]=row
	end
	logos[id]=pixels
end
full(13,[[......XXXXXX.
.....XWAAAX..
....XWAAAX...
...XWAAAX....
..XWAAAX.....
.XWAAAAXXXXX.
XAAAAABBBBBBX
.XXXXXBBAAAX.
.....XBAAAX..
....XBAAAX...
...XBAAX.....
..XBAAX......
..XXX........]])
full(16,[[.....XXXXX...
....XAAAAAX..
...XAAAWXAX..
...XAAAAAAXX.
..XAAABXBBBBX
..XAAAAXXXXX.
.XXAAAX......
XBAAAAXXX....
XBBBAAAABX...
.XXBBBAAABX..
...XXXXXXX...
....XB.XB....
...XXX.XXX...]])
-- Approximations for the unchanged low-resolution Part crest path.
full(26,[[...XX.X.XX...
..XBBXAXBBX..
.XBBBAAABBBX.
XBXBAAWAABXBX
XBBAAXAXAABBX
XBBAXWAWXABBX
.XBAAWAWAABX.
.XBAWWXWWABX.
..XBAWWWABX..
..XBBAAABBX..
...XBBBBBX...
....XXXXX....]])
full(27,[[......X......
.....XAX.....
....XAAAX....
...XAAAAX....
.XXAAAAAX.X..
XWAAAAAAXXAX.
XAWAAAABBBAAX
XAAAAABBBXAAX
.XXABBBBB.X..
...XXXXX.....
....XAX......
.....X.......]])
full(28,[[X....X.X....X
XW..XBABX..WX
.XWXBAAABXWX.
..XXAAAAAXX..
..XAAAAAAAX..
.XAAAXAXAAAX.
.XBAAWWWAABX.
..XAABBBAAX..
...XBAWABX...
...XBAAABX...
....XBBBX....
.....XXX.....]])
full(29,[[X.....X.....X
XA...XAX...AX
XWA.XAAAX.AWX
.XAAAXAXAAAX.
.XAXAAAAAXAX.
..XWAXAXAWX..
..XWWAAAWWX..
...XWAXAWX...
...XWWXWWX...
....XWAWX....
.....XXX.....]])
full(30,[[X....X.X....X
XA..XAXAX..AX
.XAXBABABXAX.
.XABAABAABAX.
.XAAABABAAAX.
..XAAABAAAX..
..XBAABAABX..
..XBBBABBBX..
..XXXXXXXXX..]])
full(31,[[.XXXXXXXXXXX.
.XAAAAAAAAAX.
.XAABAAABAAX.
.XABBBBBBBAX.
.XABWAWAWBAX.
..XBWXAXWBX..
..XBWAWAWBX..
..XABBBBBAX..
...XAAAAAX...
....XAAAX....
.....XAX.....
......X......]])
full(32,[[.......XXX...
......XWAXX..
......XWXXAAX
......XAAAXX.
....XXXWAAX..
...XABWWAX...
..XABWWWX....
..XBWWAX.....
.XBWWX.......
XBAXX........
XXX.XAX......
X...XX.......]])
local function inside(id,x,y)
	local a,b=math.abs(x),math.abs(y)
	if a>1 or b>1 then return false end
	if id==1 then return a*a+b*b<=1 end
	if id==2 then return a+b<1.82 end
	if id==3 then return a+b<1.04 end
	if id==4 then return a*a+math.max(0,y+.08)^1.45*.89<1 end
	if id==5 then return a+b*.53<1 end
	if id==6 then return a*a+math.min(0,y)^2<1 end
	if id==7 then return b+a*.54<1 end
	if id==8 then return y<1-a*.49 end
	if id==9 then return a+b<1.43 end
	if id==10 then return a+b<1.85 and (1-a)^2+b*b>.065 end
	if id==11 then return a*a+b*b<(.9+.1*math.cos(12*math.atan2(y,x)))^2 end
	return y>-.99+.16*math.sin(3.14*a)^2 and y<1-a^1.45*.93 and a<.93-.07*math.cos(5*y)
end
local function design(id,x,y)
	local a,b=math.floor(x/7),math.floor(y/7)
	if id==1 then return false end
	if id==2 then return x>0 end
	if id==3 then return x*y>0 end
	if id==4 then return math.floor((x+4)/8)%2==0 end
	if id==5 then return math.floor((y+4)/8)%2==0 end
	if id==6 then return math.abs(x+y)<9 end
	if id==7 then return math.abs(x)<5 or math.abs(y)<5 end
	if id==8 then return math.floor((y+math.abs(x)*.58)/7)%2==0 end
	if id==9 then return (a+b)%2==0 end
	if id==10 then return math.sin(math.atan2(y,x)*8)>0 end
	if id==11 then return math.floor(math.sqrt(x*x+y*y)/5)%2==0 end
	if id==12 then return y>math.abs((x+7)%14-7)*1.4-8 end
	if id==13 then return (x%9-4.5)^2+(y%9-4.5)^2<5 end
	if id==14 then return math.abs(x%12-6)+math.abs(y%12-6)<6 end
	if id==15 then return math.floor((y+2.8*math.cos(x*.42))/6)%2==0 end
	return x+y>0
end
-- Classic badges use curved lettering on the roundel and oval, and a name
-- band on the two shields. The club words are curated rather than free text.
Badge.clubs={"Harbour","Eastvale","Forge","Northbank","Oakfield","Mariners","Riverside","Summit","Rosehill","Meadow","Westport","Bridge End"}
Badge.suffixes={"Athletic","United","Rovers","Town","City","Wanderers","Albion","Sporting"}
Badge.classics={
-- shape, emblem, background, club, suffix, year, base, motif, rim, symbol, accent
 {14,18,1,1,1,1892,0x112943,0x225B85,0xEEC36B,0xFFFAE9,0xE9AF45},
 {13,19,4,2,4,1908,0x901B33,0xBE2940,0xF4E3BB,0xFFFAE9,0xE6B465},
 {16,20,1,3,2,1924,0x152334,0x334254,0xCB874F,0xF5C88F,0xF8F0D5},
 {15,21,1,4,3,1887,0x153C3B,0x007767,0xF7EDCE,0xF7EDCE,0xCE993C},
 {13,22,2,5,7,1910,0x145133,0x0C3927,0xF5CE7A,0xF6EFCA,0xC38F4C},
 {16,18,5,6,5,1899,0x173862,0x225280,0xE3EBF4,0xFFFFF0,0xEDBE5D},
 {14,23,1,7,6,1932,0x12366A,0x4683BB,0xE8F2FF,0xF0FFFF,0x7ECBFF},
 {13,24,1,8,8,1962,0x411835,0x9B324F,0xF2DDB5,0xFAE4C6,0xE08157},
 {15,25,1,9,1,1879,0x80243C,0xB82C3F,0xEDC793,0xFFF1CE,0xE59C47},
 {14,22,1,10,4,1921,0x153D28,0x447247,0xC7A658,0xEACB70,0xFCF2D8},
 {16,21,2,11,3,1956,0x1F294C,0x344777,0xF2BB49,0xF3EBC7,0xF6B73E},
 {13,23,1,12,2,1903,0x152E40,0x5689B6,0x88D8E5,0xEAF5F2,0x62BDCF},
 -- Club presets: append only, do not renumber existing art or saves.
 {14,26,1,4,3,1908,0x142946,0x28577A,0xF4CA75,0xE9AB4A,0xFFF2C6},
 {13,27,6,2,4,1923,0x142B55,0x3285AC,0xC3EEFA,0xA1D1E5,0xF7FBFF},
 {16,28,4,3,2,1898,0x671B31,0xAB2637,0xF5C98D,0xF1AC88,0xFFEDD7},
 {15,29,1,8,6,1912,0x272645,0x45366F,0xF0C875,0xC3C0DB,0xF7EDCB},
 {13,30,5,5,7,1904,0x114732,0x377956,0xE4CD88,0xF0C76D,0xFAECC6},
 {14,31,1,7,5,1889,0x5A233D,0x234F6C,0xF4D4A4,0xB9DEEF,0xF6B453},
 {16,32,3,11,8,1956,0x182A3C,0x344250,0xECD7A4,0xC4CFDE,0x557D91},
}
Badge.firstClubPreset=13
function Badge.classic(t,i)
	local a=Badge.classics[i]
	t.shape,t.badge,t.backdrop,t.word,t.suffixId,t.year=a[1],a[2],a[3],a[4],a[5],a[6]
	t.field,t.motif,t.rim,t.symbol,t.detail=a[7],a[8],a[9],a[10],a[11]
	t.edge,t.plate,t.lettering=1,1,2
	return t
end

local function emblem(t,x,y)
	local id=t.badge
	local a=math.abs(x)
	local s,d=t.symbol,t.detail
	local f=t.field
	if id==18 then -- Tall ship with a pennant
		if y>9 then
			if a<11 and math.abs(y-11.5-1.0*math.cos(x*.75))<.78 then return s end
		elseif y>4 then
			if a<14-(y-4)*1.25 then return d end
		elseif a<.66 and y>=-15 then return d
		elseif x>0 and x<8 and y>=-15 and y<-11-x*.45 then return d
		elseif y<2.9 and y>-12 and x< -1.6 and a<2+(y+12)*.7 then return s
		elseif y<2.9 and y>-9 and x>1.65 and x<2+(y+9)*.87 then return s end
	elseif id==19 then -- Three towers, arrow slits and a vaulted gate
		if a>13 or y>11 then return end
		local u=a<5 and a or math.abs(a-9)
		local h=a<5 and -13 or -8
		if y<h or (y<h+2.6 and u>1 and u<3.1) then return end
		if a<3 and y>5-math.sqrt(9-a*a) then return f end
		if u<.95 and y>h+5 and y<h+9 then return d end
		if y<h+4 or y>9 then return d end
		if (a>4 and a<5.5) and y<0 then return f end
		return s
	elseif id==20 then -- Crossed forge hammers
		local u,v=(x+y)*.7071,(x-y)*.7071
		if (math.abs(u)<1.55 and math.abs(v)<16) or (math.abs(v)<1.55 and math.abs(u)<16) then return s end
		if (math.abs(u)<7 and v>10 and v<15) or (math.abs(v)<7 and u< -10 and u> -15) then return d end
	elseif id==21 then -- Winged leather football
		local r=math.sqrt(x*x+(y-1)^2)
		if r<7.8 then
			local z=math.atan2(y-1,x)
			if r>7 then return d end
			if r<2.6 or (r>5.15 and math.sin(z*5)>.14) or math.sin(z*5)<-.95 then return ink end
			return s
		end
		if a>6 and a<16 and y> -8+(16-a)*.35 and y<6-(a-6)*.83 and (y+a*.49)%3.6<2.65 then return s end
	elseif id==22 then -- Spreading oak
		if y>10 and y<11.6 and a<10 then return d end
		if y> -4 and y<10 and (a<1.15+math.max(0,y-6)*.78 or (a<7 and math.abs(y+a*.88-3)<.8)) then return d end
		if y> -4 and a<6 and math.abs(y+a*.88-1)<1 then return f end
		if (a-9)^2+(y+1.9)^2<19 or (a-6)^2+(y+6.6)^2<22 or x*x+(y+9)^2<27 or x*x+(y+4)^2<36 then return s end
	elseif id==23 then -- Arched bridge over water
		if a>13 then return end
		if y>5 then
			if y<11 and a<12 and (y-1+math.cos(x*.74))%4<1.7 then return d end
		elseif math.abs(a-10)<1.8 and y> -10 then return s
		elseif y> -3 and y<4 and y<4-math.sqrt(math.max(0,30-(a-6.7)^2)) then return s
		elseif math.abs(y+4)<.95 then return s
		elseif a<10 and math.abs(y+6+a*a*.035)<.72 then return d end
	elseif id==24 then -- Alpine peaks
		local ridge=math.min(math.abs(x+3)*1.38-10,math.abs(x-6)*1.5-5)
		if y>ridge and y<9 and a<15 then
			if y<ridge+3+math.cos(x*1.4) then return s end
			if y>ridge+5 then return d end
		end
		if (x-7)^2+(y+9)^2<11 then return d end
	elseif id==25 then -- Double heraldic rose
		local r=math.sqrt(x*x+y*y)
		local petals=math.sin(5*math.atan2(y,x))
		if r<3 then return d end
		if r<6.9-petals then return s end
		if r<8.4-petals then return f end
		if r<12.5+2*petals then return s end
	end
end
local function classicInside(id,x,y)
	local a=math.abs(x)
	if a>1 or math.abs(y)>1 then return false end
	if id==14 then return a*a+y*y<=1 end
	if id==15 then return (a/.817)^2+y*y<=1 end
	if id==13 then return a<=.87 and y<1-.67*(a/.87)^1.8 and y>=-1+.055*a end
	return a<.9-.05*math.cos(4*y) and y<1-.62*a^2 and y>=-1+.17*math.sin(2.4*a)
end
local sprite
function sprite(t,x,y)
	if t.badge>32 then
		local mark=Badge.marks[t.badge]
		return sprite({badge=mark and mark[2] or 9,symbol=t.symbol,detail=t.detail,field=t.field},x,y)
	end
	if t.badge>=18 and t.badge<=25 then return emblem(t,x,y) end
	if t.badge==7 then
		local r=math.sqrt(x*x+y*y)
		if r>13 then return end
		if r>11.8 then return ink end
		local angle=(math.atan2(y,x)+math.pi/2)%(2*math.pi/5)-math.pi/5
		local along,across=r*math.cos(angle),r*math.abs(math.sin(angle))
		if along<3.9 or along>9.2+across*.48 or across<.6 then return t.detail end
		return t.symbol
	end
	local art=logos[t.badge]
	if not art then return end
	local row=art[math.floor(y/2+#art/2)+1]
	local col=math.floor(x/2+6.5)+1
	if not row or col<1 or col>13 then return end
	local v=row:sub(col,col)
	if v=="X" then return ink elseif v=="A" then return t.symbol elseif v=="B" then return t.detail elseif v=="W" then return white end
end
local bands={26,24,23,24.5,26.5,24}
local function classicPaint(t,x,y,omitEmblem)
	local id=t.shape
	if not classicInside(id,x/28,y/28) then return end
	if not classicInside(id,x/27,y/27) then return ink end
	local band=bands[t.edge]
	if not classicInside(id,x/band,y/band) then
		if t.edge==2 and classicInside(id,x/25.7,y/25.7) and not classicInside(id,x/24.8,y/24.8) then return t.field end
		if t.edge==4 and math.cos(math.atan2(y,x)*32)<0 then return t.detail end
		if t.edge==6 and classicInside(id,x/25.5,y/25.5) then return t.detail end
		return t.rim
	end
	local ring=id==14 or id==15
	local labelled=t.lettering>1
	local u,v=x,y
	if ring and labelled then
		if not classicInside(id,x/18.7,y/18.7) then return t.field end
		if not classicInside(id,x/17.8,y/17.8) then return t.rim end
		if id==15 then u,v=x/.78,y/.90 end
	elseif labelled then
		if y< -12.5 or y>14 then return t.field end
		if y< -11.5 or y>13 then return t.rim end
		u,v=x/.80,(y-1)/.80
	else u,v=x/1.25,y/1.25 end
	local centre=not omitEmblem and sprite(t,u,v)
	if centre then return centre end
	if t.plate>1 then
		local radius=math.sqrt(u*u+v*v)
		if t.plate==3 then radius=.84*(math.abs(u)+math.abs(v))
		elseif t.plate==4 then radius=1.1*math.max(math.abs(u),math.abs(v))
		elseif t.plate==5 then radius=radius-1.25*math.cos(10*math.atan2(v,u)) end
		if radius>15 and radius<16.1 then return t.rim end
		if radius<=15 and t.plate~=6 then return ink end
	end
	return design(t.backdrop,x,y) and t.motif or t.field
end
-- Text is drawn by Roblox at the display resolution. At header size omit
-- the letters and use the larger central mark for legibility.
local function letterBand(root,t,size,z,nativeShell)
	local nativeShield=nativeShell and (t.shape==13 or t.shape==16)
	if t.lettering==1 or size<96 then return end
	if t.shape<13 then -- the plain shapes: your own words on a ribbon across the bottom
		if not t.badgeText then return end
		local band=Instance.new("Frame")
		band.Name="NameRibbon"
		band.AnchorPoint=Vector2.new(.5,.5)
		band.Position=UDim2.fromOffset(size*.5,size*.83)
		band.Size=UDim2.fromOffset(size*math.clamp(.3+#t.badgeText*.05,.45,.96),size*.15)
		band.BackgroundColor3=Badge.colour(t.rim)
		band.BorderSizePixel=0
		band.ZIndex=(z or 2)+1
		band.Parent=root
		local round=Instance.new("UICorner") round.CornerRadius=UDim.new(.3,0) round.Parent=band
		local edge=Instance.new("UIStroke") edge.Color=Badge.colour(ink) edge.Thickness=math.max(1,size*.012) edge.Parent=band
		local f=Instance.new("TextLabel")
		f.Name="Inscription"
		f.BackgroundTransparency=1
		f.Position=UDim2.fromScale(.05,.12)
		f.Size=UDim2.fromScale(.9,.76)
		f.Font=Enum.Font.GothamBlack
		f.TextScaled=true
		local c=t.rim
		f.TextColor3=Badge.colour(math.floor(c/65536)*.299+math.floor(c/256)%256*.587+(c%256)*.114<140 and white or ink)
		f.Text=string.upper(t.badgeText)
		f.ZIndex=(z or 2)+2
		f.Parent=band
		return
	end
	local word=string.upper(Badge.clubs[t.word])
	local suffix=string.upper(Badge.suffixes[t.suffixId])
	local name=t.badgeText and string.upper(t.badgeText) or t.lettering==3 and word:sub(1,1).." "..suffix:sub(1,1).." F C" or word.." "..suffix
	local year=t.lettering==4 and "F C" or tostring(t.year)
	local function brightness(c)
		return math.floor(c/65536)*.299+math.floor(c/256)%256*.587+(c%256)*.114
	end
	local colour=t.rim
	local behind=nativeShield and ink or t.field
	if math.abs(brightness(colour)-brightness(behind))<85 then colour=brightness(behind)<140 and white or ink end
	local function label(str,x,y,w,h,rot)
		local f=Instance.new("TextLabel")
		f.Name="Inscription"
		f.BackgroundTransparency=1
		f.AnchorPoint=Vector2.new(.5,.5)
		f.Position=UDim2.fromOffset(size*x,size*y)
		f.Size=UDim2.fromOffset(size*w,size*h)
		f.Font=Enum.Font.GothamBlack
		f.TextScaled=rot==nil
		if rot then f.TextSize=math.floor(size*math.min(w,h*.91)+.5) end
		f.TextColor3=Badge.colour(colour)
		f.Text=str
		f.Rotation=rot or 0
		f.ZIndex=z or 2
		f.Parent=root
	end
	if t.shape==14 or t.shape==15 then
		local aspect=t.shape==15 and .817 or 1
		local radius=nativeShell and .358 or .389
		local function arc(str,dir,sweep)
			local step=math.min(sweep/(#str-1),.26)
			for i=1,#str do
				local ch=str:sub(i,i)
				if ch~=" " then
					local a=(i-(#str+1)/2)*step
					local angle=math.deg(math.atan2(math.sin(a),aspect*math.cos(a)))
					local width=math.min(.077,step*.36*aspect)
					label(ch,.5+radius*aspect*math.sin(a),.5-dir*radius*math.cos(a),width,.084,dir*angle)
				end
			end
		end
		arc(name,1,2.7)
		arc(year,-1,.78)
		for _,sign in ipairs({-1,1}) do
			local dot=Instance.new("Frame")
			dot.Position=UDim2.fromOffset(size*(.5+sign*.338*aspect),size*.694)
			dot.AnchorPoint=Vector2.new(.5,.5)
			dot.Size=UDim2.fromOffset(size*.024,size*.024)
			dot.Rotation=45
			dot.BorderSizePixel=0
			if z then dot.ZIndex=z end
			dot.BackgroundColor3=Badge.colour(colour)
			dot.Parent=root
		end
	else
		if nativeShield then
			local function ribbon(y,w,h)
				local function stripe(dy,height,c)
					local band=Instance.new("Frame")
					band.Name="CrestInlay"
					band.BorderSizePixel=0
					band.AnchorPoint=Vector2.new(.5,.5)
					band.Position=UDim2.fromOffset(size*.5,size*(y+dy))
					band.Size=UDim2.fromOffset(size*w,size*height)
					band.BackgroundColor3=Badge.colour(c)
					band.ZIndex=(z or 11)-1
					band.Parent=root
				end
				stripe(0,h,ink)
				stripe(-h*.5,.007,t.rim)
				stripe(h*.5,.007,t.rim)
			end
			ribbon(.182,.66,.101)
			ribbon(.824,.34,.087)
		end
		label(name,.5,.18,.64,.103)
		label(year,.5,.827,.32,.098)
	end
end
local function paint(t,x,y,omitEmblem)
	if t.shape>=13 then return classicPaint(t,x,y,omitEmblem) end
	local shape=t.shape
	if not inside(shape,x/28,y/28) then return end
	if not inside(shape,x/26.5,y/26.5) then return ink end
	local w=({23,21,20,22,25,21})[t.edge]
	if not inside(shape,x/w,y/w) then
		if t.edge==2 and inside(shape,x/24,y/24) and not inside(shape,x/23,y/23) then return ink end
		if t.edge==4 and math.cos(24*math.atan2(y,x))<-.25 then return t.detail end
		if t.edge==6 and inside(shape,x/24,y/24) then return t.detail end
		return t.rim
	end
	if not inside(shape,x/(w-1),y/(w-1)) then return ink end
	local scale=shape==3 and .68 or shape==7 and .84 or 1
	local u,v=x/scale,(y+((shape==4 or shape==8 or shape==12) and 2 or 0))/scale
	local logoScale=shape==3 and .82 or shape==7 and .94 or 1
	if t.badge==6 or t.badge==3 then logoScale=logoScale*1.16 end
	local colour=not omitEmblem and sprite(t,u*scale/logoScale,v*scale/logoScale)
	if colour then return colour end
	if t.plate>1 then
		local radius=math.sqrt(u*u+v*v)
		if t.plate==3 then radius=(math.abs(u)+math.abs(v))*.8
		elseif t.plate==4 then radius=math.max(math.abs(u),math.abs(v))*1.12
		elseif t.plate==5 then radius=radius-2*math.cos(math.atan2(v,u)*10) end
		if radius<17 and radius>=15 then return t.rim end
		if radius<15 and t.plate~=6 then return ink end
	end
	return design(t.backdrop,x,y) and t.motif or t.field
end
-- Combine equal-colour runs horizontally and vertically before creating GUI objects.
local function paintRects(t,n,omitEmblem)
	local rects,prev={},{}
	for j=0,n-1 do
		local row={}
		local start,last=0,nil
		for i=0,n do
			local c
			if i<n then c=paint(t,(i+.5)*56/n-28,(j+.5)*56/n-28,omitEmblem) end
			if last~=c then
				if last then
					local r=prev[start]
					if r and r[3]==i and r[5]==last then r[4]=j+1
					else
						r={start,j,i,j+1,last}
						rects[#rects+1]=r
					end
					row[start]=r
				end
				start,last=i,c
			end
		end
		prev=row
	end
	return rects
end
-- Keep the established Part-based 3D crest and network payload unchanged.
function Badge.rects(t,n)
	return paintRects(t,n,false)
end
-- Native alpha atlases for the redrawn custom crests. Add these attributes
-- to this ModuleScript after uploading the approved white-alpha PNGs. They
-- are shared by client GUI and server-created SurfaceGui art; no EditableImage,
-- extra permissions or per-player asset IDs. With absent/unusable IDs, the
-- original artwork continues to render, including for all existing saves.
local atlasLetters={"A","B","C","D"}
-- Uploaded 19 Dec 2026 (docs/art/import-19dec-ids.csv, from assets/ui/custom-crest). Used when the
-- ModuleScript's attribute of the same name is empty, so the place file needs no hand-set attributes.
-- An attribute still wins (set one to swap a sheet without a code change).
local ATLAS_DEFAULTS={
	CrestBases="rbxassetid://117293314130704",
	CrestFieldsA="rbxassetid://135547848842835",
	CrestFieldsB="rbxassetid://91914652640407",
	CrestFieldsC="rbxassetid://82069420429111",
	CrestFieldsD="rbxassetid://85938091223663",
	CrestRimsA="rbxassetid://134976276383262",
	CrestRimsB="rbxassetid://113451857547459",
	CrestEmblemsA="rbxassetid://140620453043442",
	CrestEmblemsB="rbxassetid://108157353941997",
}
Badge.ATLAS_DEFAULTS=ATLAS_DEFAULTS
local function atlasId(name)
	local value=script and script:GetAttribute(name)
	if value==nil or value=="" or value==0 then value=ATLAS_DEFAULTS[name] end
	if type(value)=="number" and value>0 and value%1==0 then
		value=string.format("%.0f",value)
	end
	if type(value)~="string" then return end
	local number=value:match("^rbxassetid://([1-9]%d*)$") or value:match("^([1-9]%d*)$")
	if number then return "rbxassetid://"..number end
end
local function page(attr,index)
	return atlasId(attr..atlasLetters[math.floor(index/64)+1]),index%64
end
local function texture(root,id,slot,x,y,size,tint,z,name)
	local thumb=Instance.new("ImageLabel")
	thumb.Name=name
	thumb.BackgroundTransparency=1
	thumb.Position=UDim2.fromOffset(x,y)
	thumb.Size=UDim2.fromOffset(size,size)
	thumb.Image=id
	thumb.ImageColor3=Badge.colour(tint)
	thumb.ImageRectOffset=Vector2.new((slot%8)*128,math.floor(slot/8)*128)
	thumb.ImageRectSize=Vector2.new(128,128)
	thumb.ZIndex=z
	thumb.Parent=root
	return thumb
end
local function artPlan(t)
	local shape=t.shape-1
	local fields,fieldSlot=page("CrestFields",shape*16+t.backdrop-1)
	local rims,rimSlot=page("CrestRims",shape*6+t.edge-1)
	local bases=atlasId("CrestBases")
	local emblemsA=atlasId("CrestEmblemsA")
	local emblemsB=atlasId("CrestEmblemsB")
	-- V1 atlas IDs originally contained transparent tiles for badges 26–32.
	-- The default sheets above are the new ones (all 32 emblems), so revision 2 unless the attribute says otherwise.
	local revision=script and tonumber(script:GetAttribute("CrestEmblemsRevision"))
	if not revision then
		local setA=script and script:GetAttribute("CrestEmblemsA")
		revision=(setA==nil or setA=="" or setA==0) and 2 or 1
	end
	local emblem=(t.badge<=25 or revision>=2) and t.badge>=1 and t.badge<=32 and t.badge~=17 and emblemsA and emblemsB
	local shell=bases and rims and (t.backdrop==1 or fields)
	-- Don't replace the whole display with a shell-only badge if the emblem
	-- atlases aren't configured. An emblem-only install can use the old shell.
	if not emblem and t.badge~=17 and t.badge<=32 then return end
	if not shell and not emblem then return end
	return {shape=shape,bases=shell and bases or nil,fields=fields,fieldSlot=fieldSlot,rims=rims,rimSlot=rimSlot,
		emblemsA=emblem and emblemsA or nil,emblemsB=emblem and emblemsB or nil,emblemSlot=t.badge-1}
end
local function drawShell(root,t,size,art)
	local bases=art.bases
	texture(root,bases,art.shape+16,0,0,size,ink,1,"CrestOutline")
	texture(root,bases,art.shape,0,0,size,t.field,2,"CrestBase")
	local namedRoundel=(t.shape==14 or t.shape==15) and (t.lettering or 1)>1 and size>=96
	if namedRoundel then
		local d=math.floor(size*.615+.5)
		local at=math.floor((size-d)/2+.5)
		texture(root,bases,art.shape+16,at,at,d,t.rim,3,"CrestTitleRing")
		local inner=math.max(1,d-math.floor(size*.026+.5))
		local inside=math.floor((size-inner)/2+.5)
		texture(root,bases,art.shape,inside,inside,inner,t.motif,4,"CrestMiddle")
		if t.backdrop>1 then texture(root,art.fields,art.fieldSlot,inside,inside,inner,t.field,5,"CrestField") end
	elseif t.backdrop>1 then texture(root,art.fields,art.fieldSlot,0,0,size,t.motif,3,"CrestField") end
	texture(root,art.rims,art.rimSlot,0,0,size,t.rim,4,"CrestRim")
end
local function drawMark(root,t,size,art)
	local shape=t.shape
	local portion=.60
	local centreY=(shape==4 or shape==8 or shape==12) and .47 or .50
	if shape>=13 and (t.lettering or 1)>1 and size>=96 then
		portion=(shape==14 or shape==15) and .51 or .49
		centreY=(shape==13 or shape==16) and .51 or .50
	elseif shape==3 or shape==7 then
		portion=shape==3 and .48 or .44
	elseif shape==15 then
		portion=.51
	end
	local emblemSize=math.floor(size*portion+.5)
	if art.bases and t.plate>1 then
		local d=math.floor(size*math.min(.77,portion*1.29)+.5)
		local px=math.floor((size-d)/2+.5)
		local py=math.floor(size*centreY-d/2+.5)
		if t.plate~=6 then texture(root,art.bases,32+t.plate-1,px,py,d,ink,5,"CrestPlate") end
		texture(root,art.bases,38+t.plate-1,px,py,d,t.rim,6,"CrestPlateEdge")
	end
	local sheet,at=Badge.crestAt(t.badge)
	if sheet then
		-- your logo colour, unless it would vanish into what's behind it
		local tint=t.symbol
		local function apart(a,b) -- how different two colours are, 0 to about 765
			return math.abs(math.floor(a/65536)-math.floor(b/65536))+math.abs(math.floor(a/256)%256-math.floor(b/256)%256)+math.abs(a%256-b%256)
		end
		local function clear(c) return apart(c,t.field)>=110 and (t.backdrop==1 or apart(c,t.motif)>=60) end
		if not clear(tint) then
			local best=-1
			for _,c in ipairs({white,ink,t.rim}) do
				local score=t.backdrop==1 and apart(c,t.field) or math.min(apart(c,t.field),apart(c,t.motif))
				if score>best then best,tint=score,c end
			end
		end
		local d=math.floor(emblemSize*1.08+.5)
		local mark=texture(root,sheet,0,math.floor((size-d)/2+.5),math.floor(size*centreY-d/2+.5),d,tint,8,"CrestSymbol")
		mark.ImageRectOffset=at
		mark.ImageRectSize=Vector2.new(204,204)
	elseif t.badge>32 then
		local mark=Badge.marks[t.badge]
		local f=Instance.new("TextLabel")
		f.Name="CrestMark"
		f.BackgroundTransparency=1
		f.AnchorPoint=Vector2.new(.5,.5)
		f.Position=UDim2.fromOffset(size*.5,size*centreY)
		f.Size=t.badge==33 and UDim2.fromOffset(emblemSize*1.05,emblemSize*.9) or UDim2.fromOffset(emblemSize*.9,emblemSize*.72)
		f.Font=Enum.Font.GothamBlack
		f.TextScaled=true
		f.Text=t.badge==33 and Badge.initials(t) or mark and mark[1] or ""
		f.TextColor3=t.badge==33 and Badge.colour(t.symbol) or Color3.new(1,1,1)
		f.ZIndex=8
		f.Parent=root
		if t.badge~=33 then
			-- a round plate behind the picture: it shows up on any backdrop (Roblox won't draw text over 100 pixels, so it can't just be bigger)
			local d=Instance.new("Frame")
			d.Name="CrestPlate"
			d.AnchorPoint=Vector2.new(.5,.5)
			d.Position=f.Position
			d.Size=UDim2.fromOffset(emblemSize*.8,emblemSize*.8)
			d.BackgroundColor3=Color3.fromRGB(206,226,246)
			d.BorderSizePixel=0
			d.ZIndex=7
			d.Parent=root
			local round=Instance.new("UICorner") round.CornerRadius=UDim.new(.5,0) round.Parent=d
			local edge=Instance.new("UIStroke") edge.Color=Badge.colour(t.rim) edge.Thickness=math.max(1,size*.02) edge.Parent=d
		end
		if t.badge==33 then
			local edge=Instance.new("UIStroke") edge.Color=Badge.colour(ink) edge.Thickness=math.max(1,size*.018) edge.Parent=f
		end
	end
	if art.emblemsA then
		local x=math.floor((size-emblemSize)/2+.5)
		local y=math.floor(size*centreY-emblemSize/2+.5)
		local i=art.emblemSlot
		texture(root,art.emblemsA,i,x,y,emblemSize,ink,7,"CrestEmblemInk")
		texture(root,art.emblemsA,i+32,x,y,emblemSize,t.symbol,8,"CrestEmblemMain")
		texture(root,art.emblemsB,i,x,y,emblemSize,t.detail,9,"CrestEmblemAccent")
		texture(root,art.emblemsB,i+32,x,y,emblemSize,white,10,"CrestEmblemHighlight")
	end
end

-- LAURELS, A RIBBON WITH THE NAME, A YEAR PLATE: round the crest, which gets smaller to make room. Only from 96 across (the words can't be
-- read smaller than that): anywhere smaller shows the plain crest, full size. Drawn on GPT's 512 square.
local plainMount
local function decorated(parent,t,x,y,size,samples)
	local laurel=(t.laurel or 1)>1 and Badge.SHEETS.laurels~="" and t.laurel-1
	local banner=(t.ribbon or 1)>1 and Badge.SHEETS.ribbons~="" and t.ribbon-1
	local plaque=(t.plaque or 1)>1 and Badge.SHEETS.ribbons~="" and t.plaque-1
	if size<96 or not (laurel or banner or plaque) then return nil end
	local root=Instance.new("Frame")
	root.Name="ClubCrest"
	root.Position=UDim2.fromOffset(x,y)
	root.Size=UDim2.fromOffset(size,size)
	root.BackgroundTransparency=1
	local middle,k=256,1 -- (nothing under the crest: it all moves down and grows a bit)
	if not plaque then middle,k=banner and 235 or 225,banner and 1.04 or 1.1 end
	local u=size/512
	local function X(v) return math.floor((256+(v-256)*k)*u+.5) end
	local function Y(v) return math.floor((256+(v-middle)*k)*u+.5) end
	local function part(name,id,rx,ry,rw,rh,top,high,tint,z)
		local p=Instance.new("ImageLabel")
		p.Name=name
		p.BackgroundTransparency=1
		p.Position=UDim2.fromOffset(X(0),Y(top))
		p.Size=UDim2.fromOffset(X(512)-X(0),Y(top+high)-Y(top))
		p.Image=id
		p.ImageRectOffset=Vector2.new(rx,ry)
		p.ImageRectSize=Vector2.new(rw,rh)
		p.ImageColor3=tint
		p.ZIndex=z
		p.Parent=root
	end
	local c=t.rim
	local pale=math.floor(c/65536)*.299+math.floor(c/256)%256*.587+(c%256)*.114>=140
	local trim=Badge.colour(c)
	local function words(name,str,middleY,w,h,turn)
		local f=Instance.new("TextLabel")
		f.Name=name
		f.BackgroundTransparency=1
		f.AnchorPoint=Vector2.new(.5,.5)
		f.Position=UDim2.fromOffset(X(256),Y(middleY))
		f.Size=UDim2.fromOffset(math.floor(w*k*u),math.floor(h*k*u))
		f.Font=Enum.Font.GothamBlack
		f.TextWrapped=false
		f.TextScaled=true
		f.TextColor3=Badge.colour(pale and ink or white)
		f.Text=str
		f.Rotation=turn or 0
		f.ZIndex=14
		f.Parent=root
	end
	if laurel then
		local i=laurel-1
		part("CrestLaurel",Badge.SHEETS.laurels,i%4*256,math.floor(i/4)*200,256,200,20,400,trim,1)
	end
	local crest={}
	for key,v in pairs(t) do crest[key]=v end
	if banner then crest.lettering=1 end -- (the name's on the ribbon)
	plainMount(root,crest,X(98),Y(36),X(414)-X(98),samples).Name="CrestMiddle"
	local function strip(name,i,top,tint,z) part(name,Badge.SHEETS.ribbons,i%2*512,math.floor(i/2)*104,512,104,top,104,tint,z) end
	if banner then
		strip("CrestTails",12,333,trim:Lerp(Color3.new(0,0,0),.35),12)
		strip("CrestRibbon",banner-1,333,trim,13)
		words("RibbonName",string.upper(t.badgeText or Badge.clubs[t.word].." "..Badge.suffixes[t.suffixId]),banner==4 and 377 or banner==5 and 394 or 385,310,34,banner==9 and -4 or 0)
	end
	if plaque then
		strip("CrestPlaque",12+plaque,400,trim,13)
		words("PlaqueYear",tostring(t.year),446,96,28)
	end
	root.Parent=parent
	return root
end

function Badge.mount(parent,t,x,y,size,samples)
	return decorated(parent,t,x,y,size,samples) or plainMount(parent,t,x,y,size,samples)
end
-- the crest on its own: round signs (over the gate) have no room for ribbons
function Badge.plain(t)
	local p={}
	for k,v in pairs(t) do p[k]=v end
	p.laurel,p.ribbon,p.plaque=1,1,1
	return p
end
plainMount=function(parent,t,x,y,size,samples)
	local root=Instance.new("Frame")
	root.Name="ClubCrest"
	root.Position=UDim2.fromOffset(x,y)
	root.Size=UDim2.fromOffset(size,size)
	root.BackgroundTransparency=1
	local n=samples or math.min(t.shape>=13 and 224 or 56,size)
	local render=t
	if size<96 and t.shape>=13 then
		render={}
		for k,v in pairs(t) do render[k]=v end
		render.lettering=1
	end
	if render.badge>67 and not Badge.crestAt(render.badge) then -- saved, but its picture isn't there: the drawn logo nearest to it
		local logo=Badge.marks[render.badge] and Badge.marks[render.badge][2] or 1
		if render==t then
			render={}
			for k,v in pairs(t) do render[k]=v end
		end
		render.badge=logo
	end
	local art=artPlan(render)
	if art and art.bases then drawShell(root,render,size,art)
	else
		local function px(i) return math.floor(i*size/n+.5) end
		for _,r in ipairs(paintRects(render,n,art and art.emblemsA~=nil)) do
			local f=Instance.new("Frame")
			f.BorderSizePixel=0
			f.BackgroundColor3=Badge.colour(r[5])
			f.Position=UDim2.fromOffset(px(r[1]),px(r[2]))
			f.Size=UDim2.fromOffset(px(r[3])-px(r[1]),px(r[4])-px(r[2]))
			f.Parent=root
		end
	end
	if art then drawMark(root,render,size,art) end
	letterBand(root,t,size,art and 11 or nil,art and art.bases~=nil)
	root.Parent=parent
	return root
end
return Badge


