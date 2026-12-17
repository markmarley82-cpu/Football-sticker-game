-- Shared pixel crest renderer. Numeric design choices only, no external decals.
local Badge={}
Badge.shapes={"Round","Square","Diamond","Shield","Hexagon","Arch","Kite","Pennant","Octagon","Ticket","Medal","Tulip"}
Badge.fields={"Solid","Halves","Quarters","Stripes","Hoops","Sash","Cross","Chevrons","Checks","Rays","Bullseye","Peaks","Dots","Diamonds","Waves","Split"}
Badge.edges={"Classic","Double","Bold","Stitched","Light","Inlaid"}
Badge.plates={"Open","Disc","Diamond","Box","Burst","Ring"}
Badge.layers={"field","motif","rim","symbol","detail"}
Badge.names={"Base","Backdrop","Border","Logo","Accent"}
Badge.palette={0x0B132B,0x344057,0x707A8C,0xB0BFCE,0xF8FAFF,0xFFE4B0,0xDB9F57,0x854624,
	0x820C32,0xCF153A,0xFF4A48,0xFF7831,0xFFB900,0xFFE342,0xC9F641,0x61D646,
	0x075139,0x009963,0x00DF99,0x35F0D0,0x00AABA,0x72D6FF,0x1290EA,0x254DDA,
	0x142479,0x48209E,0x803BDF,0xBA99FF,0xE655ED,0xF62C89,0xFF9FB7,0x000000}
Badge.keys={"shape","badge","backdrop","edge","plate","field","motif","rim","symbol","detail"}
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
	if i==#Badge.keys then return t end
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
local function sprite(t,x,y)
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
local function paint(t,x,y)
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
	local colour=sprite(t,u*scale/logoScale,v*scale/logoScale)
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
function Badge.rects(t,n)
	local rects,prev={},{}
	for j=0,n-1 do
		local row={}
		local start,last=0,nil
		for i=0,n do
			local c
			if i<n then c=paint(t,(i+.5)*56/n-28,(j+.5)*56/n-28) end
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
function Badge.mount(parent,t,x,y,size,samples)
	local root=Instance.new("Frame")
	root.Name="ClubCrest"
	root.Position=UDim2.fromOffset(x,y)
	root.Size=UDim2.fromOffset(size,size)
	root.BackgroundTransparency=1
	local n=samples or math.min(56,size)
	local function px(i) return math.floor(i*size/n+.5) end
	for _,r in ipairs(Badge.rects(t,n)) do
		local f=Instance.new("Frame")
		f.BorderSizePixel=0
		f.BackgroundColor3=Badge.colour(r[5])
		f.Position=UDim2.fromOffset(px(r[1]),px(r[2]))
		f.Size=UDim2.fromOffset(px(r[3])-px(r[1]),px(r[4])-px(r[2]))
		f.Parent=root
	end
	root.Parent=parent
	return root
end
return Badge
