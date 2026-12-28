-- Offline checks against the client functions. Run through tests/bundle.py.
local src = io.open("StickerBook.lua"):read("*a")
local function section(a,b)
	local first = assert(src:find(a,1,true),a)
	local last = assert(src:find(b,first+1,true),b)
	return src:sub(first,last-1)
end
local layout = assert(load([[
return function(w,h,n,coins,held)
	local L
	local win, scale = {}, {}
	local sg = {AbsoluteSize={X=w,Y=h}}
	local F = {view={held=held,mine={cards=table.create(n,true),coins=coins},theirs={cards={},coins=0}}}
	local function isPhone() return true end
	local workspace, Vector2, UDim2 = {}, {new=function() return sg.AbsoluteSize end}, {fromOffset=function() end}
]] .. section("local function layout()", 'win = Instance.new("Frame")') .. [[
	layout()
	return L
end]]))()
for _,size in ipairs({{568,280},{667,320},{760,390},{844,390},{915,412},{740,480},{1024,600}}) do
	for n=0,8 do
		for _,coins in ipairs({0,500}) do
			for _,held in ipairs({true,false}) do
				local l=layout(size[1],size[2],n,coins,held)
				assert(l.cw>=35 and n*l.gap+4 <= (l.W-30)/2)
				assert(26+l.ch+17+(coins>0 and 20 or 0)<=l.panelH)
				assert(l.panelY+l.panelH<l.browseY and l.browseY+l.browseH<l.barY)
				assert(l.browseH >= (held and 68 or 96))
				assert(l.barY+l.barH <= l.H)
				if coins==0 and n<=4 then assert(l.cw>=59) end
			end
		end
	end
end

local resultArt = assert(load("return function(result) local kicks=result.cupPens or result.shootout\n" ..
	section("local won = not result.watch", "if won or (result.watch") ..
	section('local kind = result.watch and "draw"', 'local artW, artH') .. "return kind,won end"))()
for _,score in ipairs({{2,1,"win"},{1,1,"draw"},{1,2,"loss"}}) do
	local r={homeGoals=score[1],awayGoals=score[2]}
	assert(resultArt(r)==score[3])
	r.watch=true
	local art,won=resultArt(r)
	assert(art=="draw" and not won)
end
for _,mode in ipairs({"cupPens","shootout"}) do
	for _,won in ipairs({true,false}) do
		local r={homeGoals=1,awayGoals=1,[mode]={won=won}}
		assert(resultArt(r)==(won and "win" or "loss"))
	end
end

local inspect=assert(load([[
return function(mine,held,stale)
	local L={H=372,W=680}
	local body={Visible=true,Parent=true}
	local c={key="A",n=2}
	local v={held=held,mine={cards={c}}}
	local F={view=v,open=true}
	local win={FindFirstChild=function() return nil end}
	local GuiService, THEME={},{}
	local Enum={Font={}}
	local UDim2={fromOffset=function(x,y) return {x,y} end}
	local Instance={new=function() return {} end}
	local actions={}
	local function box() return {Parent=true,Destroy=function(self) self.Parent=nil end} end
	local function btn(_,name) return {Activated={Connect=function(_,f) actions[name]=f end}} end
	local function text() return {} end
	local function lotWords() return "" end
	local function makeCard() return {} end
	local function onTable() return 2 end
	local puts=0
	local function put(k,n) assert(k=="A" and n==1) puts+=1 end
]] .. section("local function inspectOffer(", "local function drawSide(") .. [[
	inspectOffer(body,v,mine,c,{}, {})
	assert(not body.Visible and puts==0)
	assert((actions["REMOVE ONE"]~=nil)==(mine and not held))
	if stale then F.view={} end
	local click=actions["REMOVE ONE"] or actions["BACK TO TRADE"]
	click()
	click()
	assert(puts==((mine and not held and not stale) and 1 or 0))
	assert(stale or body.Visible)
end]]))()
inspect(true,false,false)
inspect(true,false,true)
inspect(false,false,false)
inspect(true,true,false)
inspect(false,true,false)
print("PASS 252 trade layouts, 5 inspection flows and 10 result cases")

local window = assert(load("return function(result,S)\n" ..
	section("local pending = result.pendingShot\n			local mine = #S.mine", "local s = text(row, inOf(S.mine)") .. "return from end"))()
for first=1,2 do
	local S={mine={},theirs={},kicks=5}
	for round=1,12 do
		for turn=1,2 do
			local defend=turn~=first
			local offset=window({pendingShot={defend=defend}},S)
			assert(offset==math.max(0,round-5))
			table.insert(defend and S.theirs or S.mine,round%2==0)
		end
	end
	assert(window({},S)==7)
end
print("PASS shootout window for both kicking orders through 12 rounds")

local shopLayout = assert(load("return function(PHONE,CW,CH)\n" ..
	section("local gap, x0, top = PHONE and 8 or 22", "local r = PHONE and 10 or 16") ..
	"return w,h,picH,btnH end"))()
for _,board in ipairs({{760,290},{760,330},{844,330},{900,354}}) do
	local w,h,pic,button=shopLayout(true,board[1],board[2])
	assert(w>=170 and pic>=36 and h-pic-24-button-6>=42)
end
print("PASS phone shop description and image space on four boards")
