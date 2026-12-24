-- THE MENUS IN YOUR CLUB'S COLOURS (Data.menuColours): every home shirt with every second colour must be readable.
local D=dofile("FootballData.lua")
local function contrast(a,b)
	local x,y=D.colourLight(a),D.colourLight(b)
	if x<y then x,y=y,x end
	return (x+.05)/(y+.05)
end
local TEXT,DIM,BAD,GOOD={232,236,245},{150,160,185},{220,80,80},{80,200,110}
local n,worst=0,{}
local function need(name,a,b,least,who)
	local c=contrast(a,b)
	n=n+1
	if not worst[name] or c<worst[name] then worst[name]=c end
	assert(c>=least,string.format("%s: %s only %.2f (%s on %s)",who,name,c,table.concat(a," "),table.concat(b," ")))
end
for i,shirt in ipairs(D.kitPalette) do
	for j,trim in ipairs(D.kitPalette) do
		local who=D.kitColours[i].." / "..D.kitColours[j]
		local m=D.menuColours(shirt,trim)
		local seen={}
		for name,c in pairs(m) do
			local k=table.concat(c," ")
			assert(not seen[k],who..": "..name.." is the same as "..tostring(seen[k]))
			seen[k]=name
			for q=1,3 do assert(c[q]%1==0 and c[q]>=0 and c[q]<=255,who) end
		end
		for _,s in ipairs({"bg","panel","panel2","rowA","rowB","header","tab"}) do
			need("words",TEXT,m[s],10,who.." "..s)
			need("small print",DIM,m[s],4.5,who.." "..s)
			need("headings",m.accent,m[s],4,who.." "..s)
			need("red",BAD,m[s],3,who.." "..s)
			need("green",GOOD,m[s],5,who.." "..s)
		end
		need("words on the main button",m.header,m.accent,4,who)
		need("words on the picked button",m.header,m.sel,3.6,who)
		need("words on FEEDBACK",TEXT,m.alt,4.5,who)
		local a,s=m.accent,m.sel
		assert(math.abs(a[1]-s[1])+math.abs(a[2]-s[2])+math.abs(a[3]-s[3])>=60,who..": the picked button looks like the others")
	end
end
local out={}
for name,c in pairs(worst) do out[#out+1]=string.format("%s %.1f",name,c) end
table.sort(out)
print("PASS menu colours: "..(#D.kitPalette*#D.kitPalette).." kits, "..n.." pairs readable. Least contrast: "..table.concat(out,", "))
