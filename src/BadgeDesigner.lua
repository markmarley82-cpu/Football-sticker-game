-- Shared crest renderer. Numeric design choices only, no external decals.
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
Badge.keys={"shape","badge","backdrop","edge","plate","field","motif","rim","symbol","detail","word","suffixId","year","lettering"}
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
	return table.concat(fields,",")
end
function Badge.decode(s)
	local t={}
	local i=0
	for n in string.gmatch(s,"%d+") do
		i=i+1
		if not Badge.keys[i] then return nil end
		t[Badge.keys[i]]=tonumber(n)
	end
	if i==#Badge.keys or i==10 then return t end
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
-- Subdivide the legacy icon grid by following matching orthogonal neighbours.
-- This softens diagonals while preserving the palette and the original emblem ID.
local function scale2(grid)
	local w,h=#grid[1],#grid
	local out={}
	local function p(x,y)
		local row=grid[y]
		return row and x>=1 and x<=w and row:sub(x,x) or "."
	end
	for y=1,h do
		local top,bottom={},{}
		for x=1,w do
			local a,b,c,d,e=p(x,y-1),p(x-1,y),p(x,y),p(x+1,y),p(x,y+1)
			if a~=e and b~=d then
				top[x]=(b==a and b or c)..(a==d and d or c)
				bottom[x]=(b==e and b or c)..(e==d and d or c)
			else
				top[x]=c..c
				bottom[x]=c..c
			end
		end
		out[#out+1]=table.concat(top)
		out[#out+1]=table.concat(bottom)
	end
	return out
end
local contoured={}
for id,grid in pairs(logos) do
	contoured[id]=scale2(scale2(grid))
end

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
}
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
local function sprite(t,x,y,smooth)
	if t.badge>=18 then return emblem(t,x,y) end
	if t.badge==7 then
		local r=math.sqrt(x*x+y*y)
		if r>13 then return end
		if r>11.8 then return ink end
		local angle=(math.atan2(y,x)+math.pi/2)%(2*math.pi/5)-math.pi/5
		local along,across=r*math.cos(angle),r*math.abs(math.sin(angle))
		if along<3.9 or along>9.2+across*.48 or across<.6 then return t.detail end
		return t.symbol
	end
	local art=smooth and contoured[t.badge] or logos[t.badge]
	if not art then return end
	local sub=smooth and 4 or 1
	local row=art[math.floor(y/2*sub+#art/2)+1]
	local col=math.floor(x/2*sub+6.5*sub)+1
	if not row or col<1 or col>13*sub then return end
	local v=row:sub(col,col)
	if v=="X" then return ink elseif v=="A" then return t.symbol elseif v=="B" then return t.detail elseif v=="W" then return white end
end
local bands={26,24,23,24.5,26.5,24}
local function classicPaint(t,x,y,smooth)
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
	local centre=sprite(t,u,v,smooth)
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
local function letterBand(root,t,size)
	if t.shape<13 or t.lettering==1 or size<96 then return end
	local word=string.upper(Badge.clubs[t.word])
	local suffix=string.upper(Badge.suffixes[t.suffixId])
	local name=t.lettering==3 and word:sub(1,1).." "..suffix:sub(1,1).." F C" or word.." "..suffix
	local year=t.lettering==4 and "F C" or tostring(t.year)
	local function brightness(c)
		return math.floor(c/65536)*.299+math.floor(c/256)%256*.587+(c%256)*.114
	end
	local colour=t.rim
	if math.abs(brightness(colour)-brightness(t.field))<85 then colour=brightness(t.field)<140 and white or ink end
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
		f.ZIndex=2
		f.Parent=root
	end
	if t.shape==14 or t.shape==15 then
		local aspect=t.shape==15 and .817 or 1
		local function arc(str,dir,sweep)
			local step=math.min(sweep/(#str-1),.26)
			for i=1,#str do
				local ch=str:sub(i,i)
				if ch~=" " then
					local a=(i-(#str+1)/2)*step
					local angle=math.deg(math.atan2(math.sin(a),aspect*math.cos(a)))
					local width=math.min(.077,step*.36*aspect)
					label(ch,.5+.389*aspect*math.sin(a),.5-dir*.389*math.cos(a),width,.084,dir*angle)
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
			dot.BackgroundColor3=Badge.colour(colour)
			dot.Parent=root
		end
	else
		label(name,.5,.18,.64,.103)
		label(year,.5,.827,.32,.098)
	end
end
local function paint(t,x,y,smooth)
	if t.shape>=13 then return classicPaint(t,x,y,smooth) end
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
	local colour=sprite(t,u*scale/logoScale,v*scale/logoScale,smooth)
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
-- A quarter-cell sampling filter, used only for 2D GUI mounts. A packed
-- sample includes RGB and coverage separately, so a crest remains transparent
-- around the silhouette on signs, kits, and screens of any background colour.
local FULL_RGB=16777216
local function softPixel(t,x,y,step)
	local q=step*.25
	local a,b,c,d=paint(t,x-q,y-q,true),paint(t,x+q,y-q,true),paint(t,x-q,y+q,true),paint(t,x+q,y+q,true)
	if a==b and a==c and a==d then return a and a+4*FULL_RGB end
	local rr,gg,bb,count=0,0,0,0
	local function add(col)
		if not col then return end
		count=count+1
		rr=rr+math.floor(col/65536)
		gg=gg+math.floor(col/256)%256
		bb=bb+col%256
	end
	add(a); add(b); add(c); add(d)
	if count==0 then return end
	return math.floor(rr/count+.5)*65536+math.floor(gg/count+.5)*256+math.floor(bb/count+.5)+count*FULL_RGB
end

-- Combine equal-colour runs horizontally and vertically before creating GUI objects.
local function rects(t,n,soft)
	local rects,prev={},{}
	local step=56/n
	for j=0,n-1 do
		local row={}
		local y=(j+.5)*step-28
		local start,last=0,nil
		for i=0,n do
			local c
			if i<n then
				-- Preserve the historical math and exact raw grid for 3D consumers.
				if soft then c=softPixel(t,(i+.5)*step-28,y,step)
				else c=paint(t,(i+.5)*56/n-28,(j+.5)*56/n-28) end
			end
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
function Badge.rects(t,n)
	return rects(t,n,false)
end

-- Bound work and reuse styles that appear in the editor, header and world.
-- Cache geometry only; never cache Instances or mutate shared design tables.
local smoothCache,smoothFIFO={},{}
local cacheLimit,frameLimit=24,1500
local function mountGeometry(t,n)
	local key=table.concat({n,t.shape,t.badge,t.backdrop,t.edge,t.plate,t.field,t.motif,t.rim,t.symbol,t.detail,t.lettering or 1},",")
	local saved=smoothCache[key]
	if saved then return saved[1],saved[2] end
	local runs=rects(t,n,true)
	while #runs>frameLimit and n>24 do
		n=math.max(24,math.floor(n*.82))
		runs=rects(t,n,true)
	end
	if #smoothFIFO>=cacheLimit then smoothCache[table.remove(smoothFIFO,1)]=nil end
	smoothFIFO[#smoothFIFO+1]=key
	smoothCache[key]={runs,n}
	return runs,n
end
function Badge.mount(parent,t,x,y,size,samples)
	local root=Instance.new("Frame")
	root.Name="ClubCrest"
	root.Position=UDim2.fromOffset(x,y)
	root.Size=UDim2.fromOffset(size,size)
	root.BackgroundTransparency=1
	local n=math.max(1,math.floor(math.min(samples or 104,104,size)))
	local render=t
	if size<96 and t.shape>=13 then
		render={}
		for k,v in pairs(t) do render[k]=v end
		render.lettering=1
	end
	-- Analytic heraldic symbols are already smooth at the existing large-preview
	-- sampling. Keep their higher-resolution path; the contour repair targets
	-- legacy sprite symbols and the small 2D marks that visibly stair-step.
	local keepDetail=t.shape>=13 and t.badge>=18 and size>=96
	local runs
	if keepDetail then
		n=samples or math.min(224,size)
		runs=Badge.rects(render,n)
	else
		runs,n=mountGeometry(render,n)
	end
	local function px(i) return math.floor(i*size/n+.5) end
	for _,r in ipairs(runs) do
		local f=Instance.new("Frame")
		f.BorderSizePixel=0
		f.BackgroundColor3=Badge.colour(keepDetail and r[5] or r[5]%FULL_RGB)
		f.BackgroundTransparency=keepDetail and 0 or 1-math.floor(r[5]/FULL_RGB)/4
		f.Position=UDim2.fromOffset(px(r[1]),px(r[2]))
		f.Size=UDim2.fromOffset(px(r[3])-px(r[1]),px(r[4])-px(r[2]))
		f.Parent=root
	end
	letterBand(root,t,size)
	root.Parent=parent
	return root
end
return Badge

