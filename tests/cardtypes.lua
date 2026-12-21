-- GPT's player card designs (PR #79): every kind of card gets the right base picture (HEADER_ART._cards in
-- StickerBook), shiny keeps the edition's design, and "" ids leave the old frames.
math.clamp=math.clamp or function(n,a,b)return math.min(b,math.max(a,n))end
local D=dofile("FootballData.lua")
local src=io.open("StickerBook.lua"):read("*a")
local a=src:find("HEADER_ART._cards = {",1,true)
local b=src:find("local BOOK_IMAGE",a,true) or src:find("------------------------------------------------------------\n-- SERVICES",a,true)
assert(a and b,"card types block")
local block=src:sub(a,b-1)
local HEADER_ART={}
local chunk=assert(load("local HEADER_ART=...\n"..block))
chunk(HEADER_ART)
local art=HEADER_ART._cards
local checks=0
local function ok(c,m) assert(c,m) checks+=1 end
-- all 17 designs uploaded (Mark imported them 21 Dec)
local count=0
for k,v in pairs(art) do if type(v)=="string" then ok(v:match("^rbxassetid://%d+$"),"id for "..k) count+=1 end end
ok(count==17,"17 designs, got "..count)
-- with nothing uploaded: nil everywhere (old frames)
for k,v in pairs(art) do if type(v)=="string" then art[k]="" end end
for _,e in ipairs(D.ALL) do ok(art.pick(e,false)==nil and art.pick(e,true)==nil,"old frames "..e.key) end
-- fill every design with its own name
for k,v in pairs(art) do if v=="" then art[k]="id:"..k end end
local seen={}
local function want(e,kind)
 ok(art.kind(e)==kind,(e.key or "?").." is "..tostring(art.kind(e)).." not "..kind)
 local base,foil=art.pick(e,false)
 ok(base=="id:"..kind and not foil,"plain "..kind)
 base,foil=art.pick(e,true)
 ok(base=="id:"..kind and foil==true,"shiny "..kind.." keeps its design with the foil")
 seen[kind]=true
end
local names={"Common","Uncommon","Rare","Epic","Elite"}
for _,e in ipairs(D.ALL) do
 if not e.edition then want(e,names[e.stars]) end
end
for _,e in ipairs(D.editions) do want(e,"Legend") end
for _,e in ipairs(D.classics) do want(e,"Classic-Legend") end
for _,e in ipairs(D.weekly) do want(e,"Team-of-the-Week") end
for _,e in pairs(D.gold) do want(e,"Gold") end
for _,e in ipairs(D.academy) do want(e,"Academy-"..e.edition:sub(-1)) end
for stage=1,4 do
 local p=D.prospect(12345)
 local e=D.prospectEntry(D.prospectKey(p.seed,stage))
 want(e,"Prospect")
end
local me=D.registerMe({id=99,name="Gaffer",role="ST",xp=0,club="Test FC"})
want(me,"Player-Manager")
for _,e in ipairs(D.STARTERS) do ok(names[e.stars] and art.kind(e)==names[e.stars],"starter by stars") end
for _,k in ipairs({"Common","Uncommon","Rare","Epic","Elite","Legend","Classic-Legend","Team-of-the-Week","Gold","Prospect","Academy-1","Academy-2","Academy-3","Academy-4","Player-Manager"}) do
 ok(seen[k],"seen "..k)
end
-- no overlay uploaded: a plain shiny card gets the full rainbow design, a special edition keeps its own
art.ShinyOverlay=""
local plain=D.ALL[1]
local base,foil=art.pick(plain,true)
ok(base=="id:Shiny" and not foil,"rainbow shiny")
base,foil=art.pick(D.editions[1],true)
ok(base=="id:Legend" and not foil,"shiny legend stays a legend")
-- the layout GPT gave (682 x 1023) matches the game's slots
local L={badge={38,43,76,77},club={130,52,505,59},picture={31,133,621,583},rare={488,146,151,51},position={41,750,157,47},stars={225,744,409,59},name={48,827,587,59},stats={41,921,600,41}}
local layout=assert(load(src:match("(local LAYOUT = %b{})").."\nreturn LAYOUT"))()
for k,r in pairs(L) do
 local l=layout[k]
 ok(math.abs(l.x*682-r[1])<=2 and math.abs(l.y*1023-r[2])<=2 and math.abs(l.w*682-r[3])<=2 and math.abs(l.h*1023-r[4])<=2,"layout "..k)
end
print("PASS card types: "..checks.." checks")
