math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
math.atan2=math.atan2 or math.atan
math.randomseed(9214)
local t=0
os.clock=function()return t end
local setmetatable,rawget,sqrt,sin,cos=setmetatable,rawget,math.sqrt,math.sin,math.cos -- (asked for millions of times: as locals they're quicker)
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k)
 if k=='Magnitude' then return sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end
 if k=='Lerp' then return function(o,b,f)local r=v(o.X*(1-f)+f*b.X,o.Y*(1-f)+f*b.Y,o.Z*(1-f)+f*b.Z);r.target=b.target or o.target;return r end end -- a smoothed camera keeps looking at something
 if k=='Position' then return a end
 if k=='Unit' then return a/a.Magnitude end
 if k=='Dot' then return function(o,b)return o.X*b.X+o.Y*b.Y+o.Z*b.Z end end
 if k=='PointToObjectSpace' then return function(o,b)return b-o end end
 if k=='Inverse' then return function(o)return v(-o.X,-o.Y,-o.Z) end end -- (near enough: only a hurt face asks for it here)
end
local function cf(x,y,z)if type(x)=='table' then return x end;return v(x,y,z)end
mt.__div=function(a,n)return v(a.X/n,a.Y/n,a.Z/n)end
mt.__mul=function(a,b)
 if type(b)=='number' then return v(a.X*b,a.Y*b,a.Z*b) end
 local f,g=rawget(a,"yaw") or 0,rawget(a,"tilt") or 0
 local cf,sf,cg,sg=cos(f),sin(f),cos(g),sin(g)
 local bx,by,bz=b.X,b.Y,b.Z
 local y=by*cg-bz*sg
 local z=bz*cg+by*sg
 local c=v(a.X+cf*bx+sf*z,a.Y+y,a.Z+cf*z-sf*bx)
 c.yaw=f+(b.yaw or 0);c.tilt=g+(b.tilt or 0);return c
end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
CFrame={new=cf,Angles=function(x,y,z)local a=v();a.yaw=y;a.tilt=x;return a end,lookAt=function(a,b)a.target=b;return a end}
Vector2={new=v}
local umt={}
local function udim2(xs,xo,ys,yo) return setmetatable({X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}},umt) end
function umt.__add(a,b) return udim2(a.X.Scale+b.X.Scale,a.X.Offset+b.X.Offset,a.Y.Scale+b.Y.Scale,a.Y.Offset+b.Y.Offset) end
UDim2={new=udim2,fromScale=function(x,y)return udim2(x,0,y,0)end,fromOffset=function(x,y)return udim2(0,x,0,y)end}
UDim={new=function(s,o) return {Scale=s,Offset=o} end}
Enum=setmetatable({},{__index=function()return {}end})
local all,parts,cam={},{}
local function new(kind)
 local o={GetDescendants=function()return {} end,SetAttribute=function(self,k,val)self[k]=val end,GetAttribute=function(self,k)return self[k]end,Destroy=function(o)o.dead=true end,WaitForChild=function(self,k)return k end,FireClient=function()end,Connect=function()end}
 o.PivotTo=function(self,cf) self.CFrame=cf end
 o.GetPivot=function(self) return self.CFrame or v() end
 all[#all+1]=o
 function o:GetChildren() local list={};for _,p in ipairs(all)do if p.Parent==self then list[#list+1]=p end end;return list end
 function o:FindFirstChild(name) for _,p in ipairs(all)do if p.Parent==self and p.Name==name then return p end end end -- (a button asks if it has its round corners)
 if kind=="Camera" then cam=o end
 if kind=="Part" then parts[#parts+1]=o end
 return setmetatable(o,{__index=function(p,k)if k=="Position"then return p.CFrame end end})
end
Instance={new=new}
local D=dofile('FootballData.lua')
local E=dofile('MatchEngine.lua')
local S=dofile('Season.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=S,MatchEngine=E,ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end;
function require(k)return assert(modules[k],tostring(k))end
local people={}
local players={PlayerRemoving=new(),GetPlayerByUserId=function(_,id)return people[id] end}
local store={}
local function copy(v)
 if type(v)~="table" then return v end
 local t={}
 for k,x in pairs(v) do t[k]=copy(x) end
 return t
end
local nonce=0
local http={GenerateGUID=function() nonce=nonce+1 return tostring(nonce) end}
local fail
task={wait=function(n) return n or 0.03 end,delay=function() end,defer=function() end,spawn=function(f,...) f(...) end}
warn=function() end
function store:GetAsync(k)return copy(self[k]) end
function store:UpdateAsync(k,fn)
 if fail==k then error("simulated write failure") end
 local nextValue=fn(copy(self[k]))
 if nextValue==nil then return nil end
 self[k]=copy(nextValue)
 if fail=="ack" and k:match("^trade_") then error("lost confirmation") end
 return copy(nextValue)
end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService=http,Players=players,DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
local B=dofile('StadiumBuilder.lua')
modules[stadium]=B
modules.GroundPreview=B
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end,FindFirstChild=function() return nil end},GetAttribute=function() return nil end}
workspace={SetAttribute=function(self,k,v) self["@"..k]=v end,GetAttribute=function(self,k) return self["@"..k] end} -- StickerServer sets the League Arch attributes
local server=io.open('StickerServer.lua'):read('*a'):match('^(.-)%-%- JOINING AND LEAVING')
-- live matches between two players (src/DuelServer.lua), started as the real server does
modules.DuelServer=dofile('DuelServer.lua')
script.Parent.FindFirstChild=function(_,k) return k=="DuelServer" and k or nil end
do local make=Instance.new Instance.new=function(...) local o=make(...) if o.OnServerEvent==nil then o.OnServerEvent={Connect=function() end} end return o end end
server=server..'\n'..assert(io.open('StickerServer.lua'):read('*a'):match('(%-%- PLAYER V PLAYER, LIVE.-\nend%)%(%))'),"duel block found")
local api=assert(load(server..'\nreturn {load=loadProfile,save=saveProfile,p=profiles,act=ClubAction.OnServerInvoke,pack=OpenPackRemote.OnServerInvoke,state=GetStateRemote.OnServerInvoke,text=function(x) TextService=x end,match=PlayMatchRemote.OnServerInvoke,team=SetTeamRemote.OnServerInvoke,half=SecondHalfRemote.OnServerInvoke,on=PlayOnRemote.OnServerInvoke,shot=TakeShotRemote.OnServerInvoke,playAndPay=playAndPay,myTeam=myTeamForMatch,buy=BuyUpgradeRemote.OnServerInvoke,challenge=challenge,challengeEvent=ChallengeResultEvent,Duel=DuelHook}'))()
-- a whole match: first half, then the second half with no changes
local function advance(p,result,stopAtHalf,changes)
 for _=1,100 do
  assert(result,"match failed to advance")
  if result.tooSoon or result.coinsEarned~=nil or (stopAtHalf and result.halfTime) then return result end
  if result.pendingShot then result=api.shot(p,nil)
  elseif result.halfTime then result=api.half(p,changes or {})
  else result=api.on(p) end
 end
 error("match did not reach the expected stop")
end
local function play(p,club,mode,changes)
 local first=api.match(p,club,mode)
 return first and advance(p,first,false,changes)
end
local function toHalf(p,club)
 return advance(p,api.match(p,club),true)
end
for i=1,2 do
 local p={Name="Test"..i,DisplayName="Coach"..i,UserId=i}
 people[i]=p;api.p[p]=api.load(p)
end
local a,b=people[1],people[2]
local function act(p,k,v)t=t+1;return api.act(p,k,v)end
local x,y=D.ALL[1].key,D.ALL[2].key
api.p[a].collection[x]={count=2,shiny=1}
api.p[b].collection[y]={count=2,shiny=0}
assert(act(a,'post',x).mine==x);assert(act(b,'post',y).mine==y)
local req={id=2,give=x,take=y}
local accept={id=1,give=y,take=x}
act(b,'accept',accept);assert(not api.p[b].collection[x])
act(a,'request',req);act(b,'accept',accept);act(b,'accept',accept)
assert(api.p[a].collection[x].count==1 and api.p[a].collection[x].shiny==1 and api.p[b].collection[x].count==1)
assert(not act(a,'post',x).mine)
-- Restart before either autosave. Repeated recovery must not duplicate the reward.
for i=1,2 do
 local aa,bb=api.load(a),api.load(b)
 assert(aa.collection[x].count==1 and aa.collection[y].count==1)
 assert(bb.collection[y].count==1 and bb.collection[x].count==1)
end
local function attempt(failure)
 api.p[a].collection[x].count=2
 api.p[b].collection[y].count=2
 api.save(a,api.p[a],true)
 api.save(b,api.p[b],true)
 act(a,'post',x);act(b,'post',y);act(a,'request',req)
 fail=failure
 local r=act(b,'accept',accept)
 fail=nil
 api.p[a],api.p[b]=api.load(a),api.load(b)
 return r
end
assert(attempt("player_1").message:find("cancelled"))
assert(api.p[a].collection[x].count==2 and api.p[b].collection[y].count==2)
assert(attempt("ack").message:find("pending"))
assert(api.p[a].collection[x].count==1 and api.p[b].collection[y].count==1)
assert(api.p[a].collection[y].count==2 and api.p[b].collection[x].count==2)
print("PASS interrupted preparation, lost confirmation, repeated recovery")

api.p[a].coins=500
for j=1,12 do act(a,'train') end
assert(api.p[a].season.youth==12)
assert(api.team(a,"4-4-2",nil))
assert(#api.pack(a).cards==5)
local result
for i=1,5 do t=t+100;result=play(a,'','league');assert(result.events)end
assert(api.p[a].season.round==6)
api.save(a,api.p[a],true)
local restored=api.load(a)
assert(restored.season.round==6 and restored.season.youth==12)
for key,rec in pairs(api.p[a].collection) do
 assert(restored.collection[key].count==rec.count and restored.collection[key].shiny==rec.shiny)
end
print("PASS trade, forged acceptance rejected, replay rejected, academy, team, pack, season, mock save")
NumberSequence=Vector2 -- (the evening glow's gradient)
local md=dofile('MatchDay.lua')
local goal
for i=1,60 do
 t=t+100;result=play(a,D.CLUBS[2].name)
 for _,e in ipairs(result.events) do if e.kind=='goal' and e.side=='home' and e.passer~=e.shooter then goal=e;break end end
 if goal then break end
end
assert(goal)
local frame=0
local stepped={} -- MatchDay's live-play loop (RenderStepped:Connect) runs on every frame too
local function emit()
 t=t+1/20
 frame=frame+1
 for _,f in ipairs(table.clone(stepped)) do f(1/20) end
 assert(cam.CFrame and cam.CFrame.target)
end
services.RunService={RenderStepped={Wait=emit,Connect=function(_,f)
 table.insert(stepped,f)
 return {Disconnect=function() table.remove(stepped,table.find(stepped,f) or #stepped+1) end}
end}}
for _,weather in ipairs({'SUN','RAIN','SNOW','NIGHT'})do
 parts={};all={}
 result.state.ground={stands=3,shop=2,lights=2,screen=1}
 if result.stadium then result.stadium.levels=result.state.ground end
 result.weather=weather
 local live=md.start(new(),result,{})
 live.enter()
 live.minute(1,'home',.6)
 live.shot(goal,false,false)
 live.shot(goal,false,true)
 live.finish('1-0')
 for _,e in ipairs(result.events)do if e.kind=='save' or e.kind=='miss' then live.shot(e,true,false)end end
end
print('PASS weather playback, replay',frame,goal.shooter,goal.minute)

-- Run the client pack animation with synchronous tweens, both with and without IDs.
modules.MatchDay=md
FOULS={}
do local start0=md.start md.start=function(...) local sc=start0(...) if type(sc)=="table" and sc.foul then local f0=sc.foul sc.foul=function(foul,...) FOULS[foul.spot or "booking"]=(FOULS[foul.spot or "booking"] or 0)+1 if not (foul.who and (foul.by or foul.spot=="freekick")) then FOULS.noname=(FOULS.noname or 0)+1 end return f0(foul,...) end end return sc end end
local warn0=warn
warn=function(...) if tostring((...)):find("Foul3D",1,true) or tostring((...)):find("Stop3D",1,true) then FOULS.broke=tostring((...)) end return warn0(...) end
modules.CardPlayer=dofile('CardPlayer.lua')
modules.ClubCrests=dofile('ClubCrests.lua')
services.Players.LocalPlayer=new()
services.GuiService={ReducedMotionEnabled=false}
services.SoundService=new()
services.TextService={GetTextSize=function()return v(75,16)end}
local playerGui=new()
function services.Players.LocalPlayer:WaitForChild(k) assert(k=="PlayerGui");return playerGui end
services.RunService.RenderStepped.Connect=function() end
services.TweenService={Create=function(_,obj,_,props)
 return {Play=function()for k,v in pairs(props) do obj[k]=v end end,Completed={Wait=function()end}}
end}
services.Debris={AddItem=function()end}
local remotes=new()
function storage:WaitForChild(k) if k=="StickerRemotes" then return remotes end return k end
workspace.CurrentCamera={ViewportSize=v(1280,720)}
UDim,TweenInfo,ColorSequence,ColorSequenceKeypoint,NumberSequence,NumberSequenceKeypoint=Vector2,Vector2,Vector2,Vector2,Vector2,Vector2
Rect=Vector2
Instance.new=function(kind)
 local o=new(kind)
 o.AbsoluteSize=v(1280,720);o.AbsolutePosition=v()
 o.GetPropertyChangedSignal=function()return {Connect=function()end} end
 o.GetAttributeChangedSignal=function()return {Connect=function()end} end
 return o
end
local src=io.open('StickerBook.lua'):read('*a'):match('^(.-)screens%.OPENING = function')
local reveal,images=assert(load(src..[[
return revealPack,function(enabled)
 CARD_IMAGE=enabled and "normal" or ""
 RARE_IMAGE=enabled and "rare" or ""
 for k in pairs(CREST_IMAGES) do CREST_IMAGES[k]=enabled and "test" or "" end
 -- the old frames (the new card types have their own test, tests/cardtypes.lua)
 for k,v in pairs(HEADER_ART._cards) do if type(v)=="string" then HEADER_ART._cards[k]="" end end
end]]))()
for i=1,2 do
 images(i==2)
 local before=#all
 local batch={{key=D.editions[1].key},{key=D.ALL[1].key,isNew=true},{key=D.weekly[1].key},{key=D.ALL[3].key,shiny=true},{key=D.ALL[2].key}}
 reveal(batch)
 -- lowest level first, LEGEND last (Mark, 19 Dec): the shiny 4-star (level 4), then the 5-stars and Team of
 -- the Week (level 5) in the server's order, then the LEGEND (level 6)
 assert(batch[1].key==D.ALL[3].key and batch[1].shiny and batch[5].key==D.editions[1].key)
 assert(batch[2].key==D.ALL[1].key and batch[3].key==D.weekly[1].key and batch[4].key==D.ALL[2].key)
 local normal,rare,crest=0,0,0
 for j=before+1,#all do
  local img=all[j].Image
  if img=="normal" then normal+=1 elseif img=="rare" then rare+=1 elseif img=="test" then crest+=1 end
 end
 assert(normal==(i==2 and 4 or 0) and rare==(i==2 and 1 or 0) and crest==(i==2 and 5 or 0), -- 5: LEGENDs are club stars with a crest now (team-kits)
  string.format("normal=%d rare=%d crest=%d",normal,rare,crest))
end
print("PASS both five-card reveals, five crest crops, lowest level first, Legend last")

-- Render the stadium sign from the same packed style used by the server.
local design=modules.BadgeDesigner.preset(D.style(),9)
local packed=modules.BadgeDesigner.key(design)
all,parts={},{}
B.build(new(),v(),{stands=1,shop=0,lights=0,screen=0},{
 clubName="Test Club",ownerName="Test Manager",kit=D.MY_KIT,
 record={played=0,won=0,drawn=0,lost=0},venue="Belfast Park",crest=packed,
})
local sign
for _,o in ipairs(all) do if o.Name=="BadgeGui" and o.Parent.Name=="GateCrest" then sign=o end end
assert(sign and sign.BadgeKey==packed)
function sign:IsA(kind) return kind=="SurfaceGui" end
function sign:FindFirstChild(name)
 for _,o in ipairs(all) do if o.Parent==self and o.Name==name then return o end end
end
local trackSrc=io.open("StickerBook.lua"):read("*a"):match("(local function track%(p%).-)local grounds=workspace")
local track=assert(load("local Badge,Data=...\n"..trackSrc.."return track"))(modules.BadgeDesigner,D)
track(sign)
local mark=assert(sign:FindFirstChild("ClubCrest"))
local words={} for _,o in ipairs(all) do if o.Parent and o.Parent.Name=="SignGui" then words[o.Name]=o.Text end end
assert(words.SignText=="TEST CLUB" and words.SignRecord=="Manager: Test Manager   P0  W0  D0  L0")
local before=#all
track(sign)
assert(#all==before)
print("PASS stadium crest and separate sign text, duplicate mount prevented")

-- Exercise the actual editor callbacks against the mock server.
local badge=modules.BadgeDesigner
local nodes={}
local halfPanel
-- Who is inside what, and who has which name, kept up to date as they are set: looking through every node there has
-- ever been took most of this test's time. Both hand back exactly what a look through `nodes` would, oldest first.
-- (Parent and Name live in _parent and _name, so that every change comes past here.)
local kidsOf,namedAs
do
 local kids,names={},{}
 local function put(index,key,o)
  if key==nil or rawget(o,"swept") then return end
  local list=index[key]
  if not list then index[key]={o} return end
  local last=list[#list]
  if last==o then return end
  if last.at>o.at then -- an older one moved in: back in the order they were made
   if table.find(list,o) then return end
   local i=#list while i>1 and list[i-1].at>o.at do i-=1 end
   table.insert(list,i,o)
  else list[#list+1]=o end
 end
 local function get(index,field,key) -- (without the ones that have moved out or been renamed since)
  local list,stale=index[key],false
  if not list then return {} end
  for _,o in ipairs(list) do if rawget(o,field)~=key then stale=true break end end
  if stale then
   local left={} for _,o in ipairs(list) do if rawget(o,field)==key then left[#left+1]=o end end
   index[key]=left list=left
  end
  return list -- (the list itself: only to be looked at)
 end
 function kidsOf(o) return get(kids,"_parent",o) end
 function namedAs(name) return get(names,"_name",name) end
 function PLACE(o,key,value)
  if key=="Parent" then rawset(o,"_parent",value) put(kids,value,o) else rawset(o,"_name",value) put(names,value,o) end
 end
 function FORGET() -- the swept ones aren't in `nodes` any more
  for _,index in ipairs({kids,names}) do
   for key,list in pairs(index) do
    local left={} for _,o in ipairs(list) do if not rawget(o,"swept") then left[#left+1]=o end end
    index[key]=#left>0 and left or nil
   end
  end
 end
end
local function connect() return {Connect=function(self,cb) self.cb=cb end} end
services.RunService.Heartbeat=connect()
Enum.TextXAlignment={Center="center"}
Instance.new=function(kind)
 local o={kind=kind,ZIndex=1,Activated=connect(),FocusLost=connect(),MouseButton1Click=connect(),MouseEnter=connect(),MouseLeave=connect(),AbsoluteSize=v(1280,720),AbsolutePosition=v()}
 if kind=="AudioPlayer" then o.Play=function()end;o.Stop=function()end end
 function o:GetPropertyChangedSignal() return connect() end
 function o:GetAttributeChangedSignal() return connect() end
 function o:FindFirstChild(name) for _,n in ipairs(kidsOf(self)) do if n.Name==name and not n.dead then return n end end end
 function o:FindFirstChildOfClass(class) for _,n in ipairs(kidsOf(self)) do if n.kind==class and not n.dead then return n end end end
 function o:GetChildren() local list={} for _,n in ipairs(kidsOf(self)) do if not n.dead then list[#list+1]=n end end return list end
 function o:SetAttribute(k,val) rawset(self,"@"..k,val) end
 function o:GetAttribute(k) return rawget(self,"@"..k) end
 function o:IsDescendantOf(q) local p=self.Parent while p do if p==q then return true end p=p.Parent end return false end
 function o:IsA(class) return class==kind or (class=="GuiObject" and (kind=="Frame" or kind=="ImageLabel" or kind=="TextLabel" or kind=="TextButton")) end
 function o:GetDescendants() local list={}
  local function inside(q) for _,n in ipairs(kidsOf(q)) do if not n.dead then list[#list+1]=n end inside(n) end end
  inside(self) table.sort(list,function(a,b) return a.at<b.at end) return list end
 setmetatable(o,{__newindex=function(self,key,value) if key=="Parent" or key=="Name" then PLACE(self,key,value) else rawset(self,key,value) end if key=="Name" and value=="HalfTime" then halfPanel=self end end,__index=function(self,key) if key=="Parent" then return rawget(self,"_parent") elseif key=="Name" then return rawget(self,"_name") elseif key~="UIStroke" then return nil end; for _,n in ipairs(kidsOf(self)) do if (n.Name or n.kind)==key and not n.dead then return n end end end})
 o.Destroying=connect()
 function o:Destroy() self.dead=true if self.Destroying.cb then self.Destroying.cb() end end
 function o:ClearAllChildren()
  for _,child in ipairs(kidsOf(self)) do child.dead=true end
 end
 o.at=#nodes+1
 nodes[#nodes+1]=o
 return o
end
-- Screens that are gone keep only their name, words and picture (some checks count them later): kept whole, they filled
-- Studio's 3 GB and the test stopped half way with "not enough memory"
do local due=40000
 function SWEEP(list,alive)
  if #list<due then return end
  due=#list+40000
  for i,o in ipairs(list) do
   if not rawget(o,"stub") and not alive(o) then list[i]={stub=true,dead=true,Name=o.Name,kind=o.kind,Image=o.Image,Text=o.Text} o.swept=true end
  end
  FORGET()
 end
end
local function alive(o)
 while o do
  if o.dead then return false end
  o=o.Parent
 end
 return true
end
local function find(label)
 for i=#nodes,1,-1 do
  local o=nodes[i]
  if o.Text==label and alive(o) then return o end
 end
 error('Missing editor control '..label)
end
local function press(label)
 local b=find(label)
 if b.kind=="TextLabel" then b=b.Parent end
 assert(b.Activated.cb,label)()
end
local function pressName(name) local list=namedAs(name) for i=#list,1,-1 do local o=list[i] if alive(o) then return assert(o.Activated.cb,name)() end end error("Missing button "..name) end -- a picture card
remotes.ClubAction={InvokeServer=function(_,k,value) return act(a,k,value) end}
-- the scout's counter button calls SetTeam: let the client find the mocked remotes
remotes.WaitForChild=function(self,k) return rawget(self,k) or k end
remotes.SetTeam={InvokeServer=function(_,f,sl,st) return api.team(a,f,sl,st) end}
local whole=io.open("StickerBook.lua"):read("*a")
local scriptSrc=whole:match("^(.-)screens%.TRADES=function")
local scoutSrc=whole:sub(whole:find("-- SCOUT (Mark",1,true),select(2,whole:find("\nend)()",whole:find("-- THE HAND OF CARDS (Mark",1,true),true)))
assert(scoutSrc)
local show,content,SCOUTENV=assert(load(scriptSrc.."\n"..scoutSrc.."\n return show,content,function() return manager,collection,team,action end"))()
local original=D.style()
show("BADGES",original)
local function letter(name) for _,o in ipairs(namedAs(name)) do if alive(o) then return o end end end
local waited=task.wait
task.wait=function(n) t=t+(n or .03) return n end -- (SAVE waits out the server's few seconds by itself)
press("CARTOON") press("FOX")
press("SHAPE") press("HEXAGON")
press("PATTERN") press("WAVES")
press("EDGE") press("DOUBLE")
press("MIDDLE") press("DISC")
press("PICTURE") press("CARTOON") press("DUCK")
press("COLOURS") press("PICTURE") -- (the last one alive with that name: the picture's colour)
pressName("BadgeKind_PICTURE")
letter("BadgeHex").Text="#41ACFE"
pressName("UseHex")
press("SHUFFLE")
press("UNDO")
press("SAVE BADGE")
local resultStyle=api.p[a].style
assert(resultStyle.symbol==0x41ACFE and resultStyle.badge==16 and resultStyle.shape==5 and resultStyle.backdrop==15,"the badge is saved")
assert(resultStyle.edge==2 and resultStyle.plate==2 and original.badge==1)
api.save(a,api.p[a],true)
assert(badge.key(resultStyle)==badge.key(api.load(a).style))
pressName("DesignBadge")
press("PICTURE") press("NO PICTURE")
pressName("BadgeBack")
assert(letter("BadgeAsk"),"BACK asks when there's something to lose")
pressName("BadgeAskStay")
assert(not letter("BadgeAsk") and letter("SaveBadge") and letter("BadgeMessage").Text=="Not saved yet","carry on drawing")
pressName("BadgeBack") pressName("BadgeAskNo")
assert(letter("StudioMessage") and api.p[a].style.badge==16,"DON'T SAVE: as it was")
-- the badge screen (29 Dec): nothing taken out, one SAVE, nothing lost
do
 pressName("DesignBadge")
 pressName("BadgeBack") assert(letter("StudioMessage"),"nothing changed: BACK goes straight out")
 pressName("DesignBadge")
 local seen,taps={},0
 local function look(prefix) for _,o in ipairs(nodes) do if o.kind=="TextButton" and alive(o) and type(o.Name)=="string" and o.Name:find(prefix) then seen[o.Name]=true end end end
 for _,g in ipairs({"CLASSIC","CLUBS","CARTOON"}) do pressName("BadgeKind_"..g) look("^Ready_") end
 pressName("BadgeTab_PICTURE")
 for _,o in ipairs({"ANIMALS","PLACES","FOOTBALL","KNIGHTS","SYMBOLS","CARTOON"}) do if letter("BadgeKind_"..o) then pressName("BadgeKind_"..o) look("^Picture_") end end
 pressName("BadgeTab_SHAPE")
 for _,g in ipairs({"SHAPE","PATTERN","EDGE","MIDDLE"}) do pressName("BadgeKind_"..g) look("^Shape_") end
 for i=1,16 do assert(seen["Ready_preset"..i],"preset "..i) end
 for i=1,#badge.classics do assert(seen["Ready_classic"..i],"classic "..i) end
 for i=1,#D.mascots do assert(i==17 or seen["Picture_"..i],"picture "..i.." "..D.mascots[i]) end
 for k,n in pairs({shape=16,backdrop=16,edge=6,plate=6}) do for i=1,n do assert(seen["Shape_"..k..i],k.." "..i) end end
 -- HOME in the middle of it: still there when you come back; an unsaved ground isn't saved with it
 pressName("BadgeTab_PICTURE") pressName("NoPicture")
 show("CLUB") show("DESIGN")
 local pitch=api.p[a].style.pitch
 for _,o in ipairs(nodes) do if alive(o) and type(o.Text)=="string" and o.Text:find("^PITCH") then press(o.Text) break end end
 pressName("DesignBadge")
 assert(letter("BadgeMessage").Text=="Not saved yet","kept: "..letter("BadgeMessage").Text)
 -- your own words go through the server's filter with the same one press, even straight after another save
 pressName("BadgeTab_WORDS")
 local own=letter("BadgeWords")
 own.Text="Marley Boys" own.FocusLost.cb(false)
 act(a,"style",api.p[a].style)
 pressName("SaveBadge")
 assert(letter("BadgeMessage").Text:find("didn't allow") and api.p[a].style.badge==16,"the filter said no: he's told, and can try again")
 api.text({FilterStringAsync=function(_,s2) return {GetNonChatStringForBroadcastAsync=function() return s2 end} end})
 pressName("SaveBadge")
 local st=api.p[a].style
 assert(st.badge==17 and st.badgeText=="Marley Boys" and st.pitch==pitch,"saved, the pitch wasn't")
 assert(letter("StudioMessage").Text:find("Badge saved"),"says so: "..letter("StudioMessage").Text)
 for _,o in ipairs(nodes) do if alive(o) and type(o.Text)=="string" and o.Text:find("^PITCH") then for _=1,5 do press((function() for _,x in ipairs(nodes) do if alive(x) and type(x.Text)=="string" and x.Text:find("^PITCH") then return x.Text end end end)()) end break end end
 -- and put back
 pressName("DesignBadge") pressName("BadgeTab_WORDS") pressName("ClearWords")
 pressName("BadgeTab_PICTURE") pressName("BadgeKind_CARTOON") pressName("Picture_16") pressName("SaveBadge")
 assert(api.p[a].style.badge==16 and api.p[a].style.badgeText==nil,"words cleared")
 show("DESIGN",D.style(api.p[a].style)) t=t+8
 api.text(nil) -- (the filter as it was, for the tests after)
 print("PASS badge screen: every design it had is there, one SAVE, BACK asks, HOME loses nothing")
end
-- HOME'S EXTRAS (27 Dec): medals, looks and feedback wait behind one button in the form strip's place; MISSIONS never hides
do
 local function one(name) local list=namedAs(name) for i=#list,1,-1 do local o=list[i] if alive(o) then return o end end end
 show("CLUB")
 local feedback,strip=assert(one("FeedbackButton")),assert(one("HowYoureDoing"))
 assert(one("HomeExtras").Text=="EXTRAS" and feedback.Visible==false and strip.Visible~=false,"closed to start")
 pressName("HomeExtras")
 assert(one("HomeExtras").Text=="CLOSE" and feedback.Visible==true and strip.Visible==false,"open: the buttons, not the form")
 if one("MissionsButton") then assert(one("MissionsButton").Visible~=false,"missions stays") end
 local right=feedback.Position.X.Offset+feedback.Size.X.Offset
 assert(right<=(one("MissionsButton") or one("HomeExtras")).Position.X.Offset,"nothing on top of anything")
 pressName("HomeExtras")
 assert(one("HomeExtras").Text=="EXTRAS" and feedback.Visible==false and strip.Visible==true,"and closed again")
 local mgr=SCOUTENV()
 local was=mgr.missions
 mgr.missions={list={{name="Play 2 matches",need=2,have=1,coins=40}}}
 show("CLUB")
 assert(one("LeaguePlace") and one("NextMission").Text=="Play 2 matches  1/2  +40 coins","one next action alongside the league place")
 mgr.missions.list[1].done=true mgr.missions.bonus=true
 show("CLUB")
 assert(one("NextMission").Text=="New missions tomorrow","daily set complete")
 mgr.missions=was
 print("PASS home extras and mission progress")
end
-- EDIT YOUR CLUB keeps what you've typed and changed (24 Dec)
do
 local function box(name) for _,o in ipairs(namedAs(name)) do if alive(o) then return o end end end
 local function type_(name,words) local b=assert(box(name),name) b.Text=words for _,c in pairs(b.changed or {}) do pcall(c) end return b end
 local function note() return box("StudioMessage").Text end
 show("DESIGN")
 local first=note()
 assert(first:find("Change the ground"),"nothing changed: "..first)
 local was=api.p[a].style.pitch
 local b0=0 for _,o in ipairs(nodes) do if alive(o) and type(o.Text)=="string" and o.Text:find("^PITCH") then press(o.Text) b0+=1 break end end
 assert(b0==1 and note():find("Not saved yet"),"says it isn't saved: "..note())
 show("DESIGN") -- away and back
 assert(note():find("Not saved yet"),"the change is still there")
 -- the same name again doesn't use the minute up
 local nt=api.p[a].nameTime
 press("RENAME") assert(note():find("already") and api.p[a].nameTime==nt,"same name: "..note())
 press("NAME IT") assert(note():find("Type a ground name") and not api.p[a].groundTime,"no ground name: "..note())
 t=t+8 press("APPLY DESIGN")
 assert(api.p[a].style.pitch==was%6+1 and note():find("Design applied"),"applied: "..note())
 show("DESIGN") assert(note():find("Change the ground"),"nothing left to save: "..note())
 -- straight away again: says how long
 local r=act(a,"style",api.p[a].style)
 t=t+1 r=act(a,"style",api.p[a].style)
 assert(not r.applied and r.message:find("Wait a moment") and r.message:find("%d seconds"),"wait: "..tostring(r.message))
 -- a star pitch you're only trying out doesn't stop your kits being saved
 local passes=api.p[a].passes
 api.p[a].passes={}
 t=t+8
 local before=api.p[a].style.pitch
 api.p[a].style.pitch=2
 local try=D.style(api.p[a].style) try.pitch=5
 r=act(a,"style",try) assert(not r.applied,"no star pitch without the pass")
 t=t+1 r=act(a,"kitStyle",try) assert(r.applied and api.p[a].style.pitch==2,"kits saved, the pitch isn't: "..tostring(r.message))
 api.p[a].passes=passes
 api.p[a].style.pitch=before
 t=t+8
 print("PASS EDIT YOUR CLUB: changes kept and said, same name costs nothing, star pitch doesn't block kits")
end
print("PASS editor buttons, preset, hex colour, undo, apply, mock reload and cancel")

-- Confirm the classic selector, letter and date controls reach the saved style.
t=t+10
pressName("DesignBadge")
pressName("Ready_classic1")
press("PICTURE") press("CARTOON") press("CASTLE")
press("WORDS")
pressName("Next_word") pressName("Back_word") pressName("Next_word") -- EASTVALE
pressName("Next_suffixId") pressName("Back_suffixId") pressName("Next_suffixId") -- UNITED
pressName("Next_lettering") -- INITIALS AND YEAR
press("+10") press("-1")
press("SHAPE") press("OVAL")
press("SAVE BADGE")
local classic=api.p[a].style
assert(classic.badge==19 and classic.year==1901 and classic.shape==15)
assert(classic.word==2 and classic.suffixId==2 and classic.lettering==3)
api.save(a,api.p[a],true)
assert(badge.key(api.load(a).style)==badge.key(classic))
local function inscriptions(size)
 local start=#nodes
 badge.mount(content,classic,0,0,size)
 local str=""
 for i=start+1,#nodes do
  local o=nodes[i]
  if o.Name=="Inscription" then str=str..o.Text end
 end
 return str
end
assert(inscriptions(48)=="")
assert(inscriptions(132)=="EUFC1901")
classic.lettering=2
assert(inscriptions(280)=="EASTVALEUNITED1901")
print("PASS classic selection, emblem, lettering, year, mock reload, header and sign scales")
do
 local function named(n) local list=namedAs(n) for i=#list,1,-1 do local o=list[i] if alive(o) then return o end end end
 local P=api.p[a]
 P.tester=false
 P.coins=200
 t=t+10
 t=t+10 assert(api.act(a,"market"))
 local manager,_,_,clientAction=SCOUTENV()
 clientAction("market") -- fresh state on the client
 manager=SCOUTENV()
 assert(manager.scout and manager.scout.price==25 and manager.scout.seen==false, "scout state")
 show("SCOUT")
 -- not scouted yet: who it is and the pay button, no report
 assert(named("ScoutPay") and named("ScoutFormation")==nil)
 assert(named("ScoutPay").Text:find("25 COINS"))
 t=t+10 assert(named("ScoutPay").Activated.cb)()
 assert(P.coins==175, "paid "..P.coins)
 assert(select(1,SCOUTENV()).scout.man and named("ScoutMarked").Text:find(select(1,SCOUTENV()).scout.man:upper(),1,true),"the marked man is named")
 for _,n in ipairs({"ScoutClub","ScoutFormation","ScoutStyle","ScoutStrength","ScoutCounter","PlayNextFixture"}) do assert(named(n),n) end
 -- LEAGUE: the big match card, the table, and the FIXTURES and TROPHIES cards with a way back
 local function count(n) local c=0 for _,o in ipairs(namedAs(n)) do if alive(o) then c=c+1 end end return c end
 show("SEASON")
 assert(named("PlayNextFixture") and named("PlayWord").Text=="PLAY" and named("ScoutCard"),"league screen")
 named("TableCard").Activated.cb()
 assert(count("LeagueRow")==#manager.ranking,"table screen")
 named("LeagueBack").Activated.cb()
 named("FixturesCard").Activated.cb()
 assert(count("FixtureRow")+count("NextFixture")==#manager.fixtures,"fixtures screen")
 named("LeagueBack").Activated.cb()
 assert(named("TrophiesCard"),"back to the league") named("TrophiesCard").Activated.cb()
 assert(named("TrophyShelf"),"trophies screen") named("LeagueBack").Activated.cb()
 assert(named("PlayNextFixture"),"back to the league again")
 -- FRIENDLY: every club is under EASY, EVEN or HARD, once
 show("PLAY")
 local clubs,seen=0,{}
 for _,l in ipairs({"EASY","EVEN","HARD"}) do
  named("Level"..l).Activated.cb()
  local pages=named("FriendlyPage") and tonumber(named("FriendlyPage").Text:match("of (%d+)")) or 1
  for _=1,pages do
   assert(count("Fixture")>=1 and count("Fixture")<=5,"five to a hand")
   for _,o in ipairs(nodes) do if o.kind=="TextLabel" and alive(o) and o.Parent.Name=="Plate" and D.CLUBS then
    for _,c in ipairs(D.CLUBS) do if c.name==o.Text and not seen[c.name] then seen[c.name]=l clubs=clubs+1 end end end end
   if pages>1 then named("FriendlyMore").Activated.cb() end
  end
 end
 assert(clubs==#D.CLUBS,"friendly clubs "..clubs.." of "..#D.CLUBS)
 print("PASS league, fixtures, trophies and friendly screens")
 show("SCOUT")
 -- scouted once per fixture: asking again is free
 t=t+10 assert(api.act(a,"scout").applied==true and P.coins==175)
 if named("ScoutCounter").Text:find("TAP") then
  t=t+10 assert(named("ScoutCounter").Activated.cb)()
  assert(select(3,SCOUTENV()).style~=nil)
 end
 -- YOUNG PROSPECTS: send the scout (75), he finds a generated lad; sell him back
 t=t+10 assert(named("ScoutTabPROSPECTS").Activated.cb)()
 assert(named("ScoutSend").Text:find("75 COINS"))
 t=t+10 assert(named("ScoutSend").Activated.cb)()
 assert(P.coins==100, "prospect paid "..P.coins)
 local key
 for k,rec in pairs(P.collection) do if k:sub(1,9)=="PROSPECT|" and rec.count>0 then key=k end end
 assert(key and key:match("|1$"), "no prospect")
 local e=D.BY_KEY[key]
 assert(e and e.prospect and e.player.ovr>=56 and e.player.ovr<=67 and e.prospect.potential>e.player.ovr and e.player.name:find(" "))
 assert(named("Prospect1") and named("ProspectPotential").Text:find("POTENTIAL "..e.prospect.potential), named("ProspectPotential") and named("ProspectPotential").Text)
 assert(named("ScoutNote").Text:find(e.player.name), named("ScoutNote").Text)
 local worth=D.prospectValue(e)
 assert(named("ProspectSell").Text:find("+"..worth))
 t=t+10 assert(named("ProspectSell").Activated.cb)()
 assert(P.coins==100+worth and (P.collection[key]==nil), "sold "..P.coins)
 -- the same seed is the same lad everywhere; a grown stage is rated nearer his potential
 local seed=e.prospect.seed
 local e4=D.BY_KEY[D.prospectKey(seed,4)]
 assert(e4.player.name==e.player.name and e4.player.ovr==e4.prospect.potential and D.prospectValue(e4)>worth)
 assert(D.BY_KEY["PROSPECT|0|1"]==nil and D.BY_KEY["PROSPECT|12|9"]==nil and D.BY_KEY["PROSPECT|012|1"]==nil)
 -- a prospect in your team can't be offered or sold; out of it he can be swapped (your only copy)
 local k1=D.prospectKey(seed,1)
 P.collection[k1]={count=1,shiny=0}
 t=t+10 assert(api.act(a,"post",k1).mine==k1)
 t=t+10 assert(api.act(a,"cancel"))
 local slots=table.clone(P.team.slots)
 slots[11]=k1
 t=t+10 if api.team(a,P.team.formation,slots,P.team.style) then
  t=t+10 assert(api.act(a,"sellProspect",k1).message:find("in your team"))
  t=t+10 assert(api.act(a,"post",k1).mine~=k1)
 end
 print("PASS scout: report costs 25 once per fixture, counter button, prospect found for 75, shown with potential, sold for his worth, swappable")
end

-- Positions, playing styles, injuries, gold stars, selling spares and the new screens.
do
 for _,c in ipairs(D.CLUBS) do for _,pl in ipairs(c.squad) do assert(D.ROLE_LINE[pl.role]==pl.pos,pl.name) end end
 for _,f in ipairs(D.FORMATIONS) do
  local shape=D.parseFormation(f)
  local roles=E.formationRoles(shape)
  assert(#roles==11)
  for i=1,11 do assert(D.roleFor(shape,i)==roles[i],f..i) end
 end
 assert(D.roleFit("LB","LB")==1 and D.roleFit("LB","RB")==0.75 and D.roleFit("ST","CB")==0.75 and D.roleFit("GK","ST")<0.5)
 local pickedRight=0
 for _,c in ipairs(D.CLUBS) do
  for _,e in ipairs(E.pickXI(c.squad,c.formation)) do if not e.outOfPosition then pickedRight=pickedRight+1 end end
 end
 assert(pickedRight==11*#D.CLUBS,pickedRight) -- every club can field its own formation in position
 for i=1,2000 do local e=D.packDraw(i) assert(not e.gold) end

 -- style is saved with the team
 local me=api.p[a]
 assert(api.team(a,"4-3-3",nil,"DEFEND"))
 assert(me.team.style=="DEFEND" and me.team.formation=="4-3-3")
 assert(api.team(a,"4-3-3",me.team.slots,"ATTACK") and me.team.style=="ATTACK")
 assert(api.team(a,"4-3-3",me.team.slots,"NONSENSE") and me.team.style=="NEUTRAL")
 api.team(a,"4-4-2",nil,"DEFEND")

 -- an injured man in the saved team is covered, counts down and is saved
 local hurtKey
 for _,k in ipairs(me.team.slots) do if not D.BY_KEY[k].starter then hurtKey=k break end end
 if not hurtKey then
  local e=D.ALL[5]
  me.collection[e.key]={count=1,shiny=0}
  local slots={}
  for i=1,11 do slots[i]=me.team.slots[i] end
  slots[11]=e.key
  assert(api.team(a,"4-4-2",slots))
  hurtKey=e.key
 end
 me.injuries[hurtKey]=2
 t=t+100
 local r=play(a,D.CLUBS[3].name)
 local covered=false
 for _,n in ipairs(r.notes) do if n:find("is injured, so") then covered=true end end
 assert(covered,"injured player was not covered")
 for _,x in ipairs(r.homeXI) do assert(x.name~=D.BY_KEY[hurtKey].player.name) end
 assert(me.injuries[hurtKey]==1)
 api.save(a,me,true)
 assert(api.load(a).injuries[hurtKey]==1)
 t=t+100
 play(a,D.CLUBS[3].name)
 assert(me.injuries[hurtKey]==nil)
 -- injuries really happen, but rarely
 local hurt,games=0,0
 for i=1,400 do
  local res=E.simulateMatch(D.CLUBS[1],D.CLUBS[2])
  games=games+2
  for _,h in ipairs(res.injuries) do hurt=hurt+1 assert(h.minute>=5 and h.minute<=88) end
 end
 assert(hurt>games*0.04 and hurt<games*0.2,hurt)

 -- stamina: the XI get tired, resting men recover, and time heals
 me.injuries={} me.fitness={}
 api.team(a,"4-4-2",nil,"ATTACK")
 local xiKey=me.team.slots[6]
 t=t+100;play(a,D.CLUBS[3].name)
 local tiredFit=me.fitness[xiKey]
 assert(tiredFit and tiredFit<=70 and tiredFit>=65,tostring(tiredFit)) -- 25 x 1.2 for attacking = 30 off
 me.fitnessTime=os.time()-600 -- ten minutes later
 local st=api.match(a,'') -- nonsense club: nothing happens, but nothing breaks
 assert(st==nil)
 -- auto pick now rests the tired man if someone fresher is about
 assert(api.team(a,"4-4-2",nil,"NEUTRAL"))
 local healed=me.fitness[xiKey] or 100
 assert(healed>=tiredFit+29,healed) -- 3 a minute for ten minutes
 -- a match left at half time is finished when you start another
 t=t+100
 local h1=toHalf(a,D.CLUBS[3].name)
 assert(h1.halfTime)
 local before=me.record.played
 t=t+100
 local h2=toHalf(a,D.CLUBS[4].name)
 assert(me.record.played==before+1 and h2.halfTime)
 -- forged half-time changes are ignored: not owned, injured, already playing, a fourth sub
 local notMine=nil
 for _,e in ipairs(D.ALL) do if not me.collection[e.key] and not e.edition then notMine=e.key break end end
 local playing=h2.homeXI[2].key
 local hurtSub=h2.bench[1] and h2.bench[1].key
 me.injuries[hurtSub]=1
 local okSubs={}
 for n=2,5 do if h2.bench[n] then okSubs[#okSubs+1]={slot=11-n,key=h2.bench[n].key} end end
 local subs={{slot=3,key=notMine},{slot=4,key=hurtSub},{slot=5,key=playing},{slot=0,key=h2.bench[2].key}}
 for _,x in ipairs(okSubs) do subs[#subs+1]=x end
 local full=api.half(a,{style="DEFEND",subs=subs})
 assert(full.subsUsed==0,full.subsUsed) -- only the first three entries are looked at, and all three are bad
 full=nil
 me.injuries={}
 t=t+100
 local h3=toHalf(a,D.CLUBS[3].name)
 -- this match's own bench: since red cards (match-choices) a banned man can sit one out and be back in the eleven
 okSubs={}
 for n=2,5 do if h3.bench[n] then okSubs[#okSubs+1]={slot=11-n,key=h3.bench[n].key} end end
 local h3full=api.half(a,{subs=okSubs})
 assert(h3full.subsUsed==math.min(3,#okSubs),h3full.subsUsed)
 assert(api.half(a,{})==nil) -- already started the second half
 print("PASS stamina drain "..(100-tiredFit).." for an attacking 90, back to "..math.floor(healed).." after 10 minutes, half-time finish on next kick-off, forged subs refused, "..h3full.subsUsed.." real subs made")

 -- complete a page: gold star arrives once
 local club=D.CLUBS[7]
 for _,k in ipairs(D.CLUB_KEYS[club.name]) do me.collection[k]=me.collection[k] or {count=1,shiny=0} end
 me.packs=me.packs+2
 local opened=api.pack(a)
 assert(#opened.gold>=1 and me.collection[D.gold[club.name].key].count==1)
 assert(#api.pack(a).gold==0)

 -- sell spares: always keep one, plain copies go first, the listed swap is kept
 local k=D.CLUB_KEYS[club.name][1]
 me.collection[k]={count=3,shiny=1}
 local before=me.coins
 t=t+1;local res=api.act(a,'sell',k)
 assert(me.collection[k].count==2 and me.collection[k].shiny==1 and me.coins>before,res.message)
 t=t+1;api.act(a,'sell',k)
 assert(me.collection[k].count==1 and me.collection[k].shiny==1)
 local coins=me.coins
 t=t+1;assert(api.act(a,'sell',k).message:find("No spares"))
 assert(me.coins==coins)
 t=t+1;api.act(a,'sell',D.gold[club.name].key);assert(me.collection[D.gold[club.name].key].count==1)
 me.collection[k].count=2
 t=t+1;api.act(a,'post',k)
 t=t+1;api.act(a,'sellall')
 assert(me.collection[k].count==2) -- listed for a swap
 t=t+1;api.act(a,'cancel')
 for key,rec in pairs(me.collection) do if key~=k then assert(rec.count<=1 or D.BY_KEY[key].youth,key) end end
 print("PASS roles in all "..#D.CLUBS.." clubs, styles saved, injury cover and countdown, "..hurt.." injuries in "..games.." team-matches, gold star once, selling keeps one")
end

-- The new screens, driven through their buttons
local lastHalf
do
 local mocks={
  SetTeam={InvokeServer=function(_,f,sl,st) return api.team(a,f,sl,st) end},
  PlayOn={InvokeServer=function(_,changes) return api.on(a,changes) end},
  TakeShot={InvokeServer=function(_,aim) return api.shot(a,aim) end},
  SecondHalf={InvokeServer=function(_,changes) lastHalf=api.half(a,changes) return lastHalf end},
 }
 function remotes:WaitForChild(k) return mocks[k] or k end
 local base=Instance.new
 Instance.new=function(kind)
  local o=base(kind)
  o.AbsoluteSize=v(1280,720);o.AbsolutePosition=v()
  o.GetPropertyChangedSignal=function() return {Connect=function() end} end
  o.GetAttributeChangedSignal=function() return {Connect=function() end} end
  o.ZIndex=1 -- Roblox's default
  o.Rotation=0
  o.PivotTo=function(self,cf) self.CFrame=cf end
  o.GetPivot=function(self) return self.CFrame or v() end
  o.GetChildren=function(self) return table.clone(kidsOf(self)) end
  o.SetAttribute=function(self,k2,val) self[k2]=val end
  o.GetAttribute=function(self,k2) return self[k2] end
  o.Clone=function(self) return Instance.new(kind) end
  o.FindFirstChild=function(_,k) return k=="MatchDay" and duelView or nil end
  o.FindFirstChildOfClass=function(self,class) for _,n in ipairs(kidsOf(self)) do if n.kind==class and not n.dead then return n end end end
  return o
 end
 -- the match clock runs on Heartbeat (mclock in screens.MATCH): every wait steps the beats on by that long
 local beats={}
 services.RunService.Heartbeat={Connect=function(_,f)
  table.insert(beats,f)
  return {Disconnect=function() local i=table.find(beats,f) if i then table.remove(beats,i) end end}
 end}
 -- task.spawn: a real little scheduler. Spawned loops (the card-style pop-ups' spinning bursts, etc.) pause at
 -- each wait and carry on when the main thread's clock gets there, instead of running for ever on the spot.
 local threads={} -- { co, wake }
 local current={} -- co -> the time it waits for
 local spawned={} -- the threads made by task.spawn (only they pause; the test's own thread steps the clock)
 local function inSpawned() return spawned[coroutine.running()]==true end
 local function pause(n)
  local co=coroutine.running()
  current[co]=t+(n or 0)
  coroutine.yield()
 end
 task.spawn=function(f,...)
  local args=table.pack(...)
  local co=coroutine.create(function() f(table.unpack(args,1,args.n)) end)
  spawned[co]=true
  local ok,err=coroutine.resume(co)
  if not ok then error(err,0) end
  if coroutine.status(co)~="dead" then table.insert(threads,{co=co,wake=current[co] or t}) end
  return co
 end
 local function step(n)
  t=t+n;assert(t<100000,"mock match clock exceeded") SWEEP(nodes,alive) if BREATHE then BREATHE() end -- (inside Studio: lets it draw, or it stops the test)
  for _,f in ipairs(table.clone(beats)) do f(n) end
  -- wake the paused threads whose time has come (they set current[co] again when they next wait)
  local list=threads
  threads={}
  for _,th in ipairs(list) do
   if th.wake<=t then
    current[th.co]=nil
    local ok,err=coroutine.resume(th.co)
    if not ok then error(err,0) end
    if coroutine.status(th.co)~="dead" then table.insert(threads,{co=th.co,wake=current[th.co] or t}) end
   else
    table.insert(threads,th)
   end
  end
 end
 task.wait=function(n) n=n or 0.03
  if inSpawned() then pause(n) return n end
  step(n)
  return n end
 task.delay=function() end
 services.RunService.RenderStepped.Wait=function()
  if inSpawned() then pause(1/20) return 1/20 end
  step(1/20)
 end
 -- with the part for matches against another player (screens.duel): SENT = what it tells the server, ASKED = the server's message to it
 local duelSrc=assert(whole:match("(;%(function%(%)\n\tlocal U = { card = nil }.-\nend%)%(%))"),"screens.duel")
 duelSrc=duelSrc.."\n"..assert(whole:match("(;%(function%(%)\n\tlocal deck\n.-\nend%)%(%))"),"screens.HUB") -- MORE GAMES
 local SENT,ASKED={},nil
 mocks.Duel={FireServer=function(_,what,v) table.insert(SENT,{what,v}) end,OnClientEvent={Connect=function(_,f) ASKED=f end}}
 local show2,applyState2,screens2=assert(load(scriptSrc.."\nlocal noticeGui=Instance.new('ScreenGui') local function notice() end screens.chatBox=screens.chatBox or function() end\n"..duelSrc.."\n return show,applyState,screens"))()
 local function named(name)
  local list=namedAs(name) for i=#list,1,-1 do local o=list[i] if alive(o) then return o end end
 end
 local me=api.p[a]
 me.injuries={} me.fitness={}
 applyState2(api.team(a,"4-4-2",nil,"NEUTRAL"))
 show2("TACTICS")
 named("StyleATTACK").MouseButton1Click.cb()
 assert(me.team.style=="ATTACK")
 assert(not named("TeamWarning"))
 named("Slot2").MouseButton1Click.cb()
 find("PICK A LEFT BACK (LB)")
 -- put the keeper up front: the screen warns about it
 local slots={}
 for i=1,11 do slots[i]=me.team.slots[i] end
 slots[1],slots[11]=slots[11],slots[1]
 me.injuries[slots[5]]=1
 applyState2(api.team(a,"4-4-2",slots))
 show2("TACTICS")
 local w=assert(named("TeamWarning"),"no warning").Text
 assert(w:find("out of position") and w:find("injured"),w)
 me.injuries={}
 applyState2(api.team(a,"4-4-2",nil))

 show2("ALBUM")
 assert(named("Page7"))
 show2("ALBUM",7)
 find("GOLD STAR WON!")
 show2("ALBUM",1)
 assert(named("EmptySlot"))

 local k=D.CLUB_KEYS[D.CLUBS[7].name][2]
 me.collection[k]={count=4,shiny=0}
 t=t+1;applyState2(api.act(a,'cancel').state)
 show2("BOOK")
 local before=me.coins
 find("SELL ALL SPARES")
 local sellAll=assert(named("SellAll")) -- button skins: the words are a Label inside the button, so press the button
 t=t+1;sellAll.Activated.cb()
 assert(me.collection[k].count==1 and me.coins>before)
 assert(named("SellNote").Text:find("Sold"))
 -- LOOKS SHOP's BACK never goes back into a pack opening (showing OPENING opens the next pack)
 do
  local oldO,oldL,opened=screens2.OPENING,screens2.LOOKS,0
  screens2.OPENING=function() opened+=1 end
  screens2.LOOKS=function() end
  show2("OPENING","silver") show2("LOOKS") show2("LOOKS","STADIUM")
  assert(opened==1 and screens2.looksReturn=="PACKS" and screens2.lastArgs==nil,"looks back from a pack: "..tostring(screens2.looksReturn))
  show2("ALBUM",7) show2("LOOKS")
  assert(screens2.looksReturn=="ALBUM" and screens2.lastArgs[1]==7,"looks back to the same album page")
  screens2.OPENING,screens2.LOOKS=oldO,oldL
 end

 -- WATCH FINAL pressed twice while the server's thinking plays one match, not two (29 Dec)
 do
  t=t+100
  local asked,shown=0,0
  local r={}
  local comp={InvokeServer=function(_,what) if what=="watch" then asked+=1 task.wait(.3) return {match=r} end return {cup={phase="done",canWatch=true,canStart=true}} end}
  local showW,stW,scrW,setW=assert(load(scriptSrc.."\nlocal noticeGui=Instance.new('ScreenGui') local function notice() end screens.chatBox=screens.chatBox or function() end\n return show,applyState,screens,function(c) compRemote=c end"))()
  stW(api.state(a)) setW(comp)
  scrW.MATCH=function() shown+=1 end
  showW("CUPS")
  local b=assert(named("WatchFinal"),"WATCH FINAL")
  task.spawn(function() b.Activated.cb() end) task.wait(.1) b.Activated.cb() task.wait(1)
  assert(asked==1 and shown==1,"one final: asked "..asked..", shown "..shown)
  print("PASS WATCH FINAL pressed twice plays it once")
 end
 -- watch a whole match on the new screen with nobody pressing anything
 t=t+100
 local result=api.match(a,D.CLUBS[3].name)
 local started=t
 show2("MATCH",result)
 local took=t-started
 local final=named("Clock").Text
 assert(final:find("FULL TIME"),final)
 local h=me.history[1]
 assert(named("Score").Text==h.scored.."-"..h.conceded)
 assert(named("Continue").Text=="CONTINUE")
 -- Mark 21 Dec: no banners in a match. The header bar is hidden, the score box sits on the pitch's top left
 local header,board,pitch=named("Header"),named("Scoreboard"),nil
 for i=#nodes,1,-1 do local o=nodes[i] if o.Name=="Pitch" and o.kind=="Frame" and alive(o) then pitch=o break end end
 assert(header and header.Visible==false,"header hidden in a match")
 local bx,by=board.Position.X.Offset,board.Position.Y.Offset
 local px,py=pitch.Position.X.Offset,pitch.Position.Y.Offset
 assert(bx>=px and by>=py and bx+board.Size.X.Offset<=px+pitch.Size.X.Offset and by+board.Size.Y.Offset<=py+pitch.Size.Y.Offset*0.3,
  "score box on the pitch, top left")
 assert(board.ZIndex>pitch.ZIndex,"score box drawn over the pitch")
 local names={} for i=#nodes,1,-1 do local o=nodes[i] if o.Name=="ShortName" and alive(o) then table.insert(names,o.Text) end end
 assert(#names==2 and #names[1]<=3 and #names[2]<=3 and names[1]~=names[2],"short TV names: "..table.concat(names,","))
 -- commentary: one badge at most, shown for a team's line
 local hb,ab=named("HomeBadge"),named("AwayBadge")
 assert(hb and ab and not (hb.Visible and ab.Visible),"one commentary badge at a time")
 -- A LIVE MATCH AGAINST ANOTHER PLAYER on the real match screen, as the ground's owner and as the visitor. The other
 -- player is played by the wait itself: whenever this screen has to wait for him, he catches up and answers.
 do
  local Duel=assert(api.Duel,"DuelServer started")
  local ctx=Duel._ctx
  local realWait,realShow=ctx.wait,ctx.show
  -- a stand-in 3D view with a goal in it, so the real targets and dive buttons come up; it notes what it's asked to show
  local showed={kick={},save={}}
  local realStart=modules.MatchDay.start
  modules.MatchDay.start=function()
   local at={topLeft={X=.2,Y=.2},bottomRight={X=.8,Y=.8},spots={}}
   for c=1,3 do at.spots[c]={{X=c/4,Y=.7},{X=c/4,Y=.3}} end
   return setmetatable({lineUp=function() return at end,lineUpSave=function() return {firstPerson=true} end,
    kick=function(o) table.insert(showed.kick,o) end,save=function(o) table.insert(showed.save,o) end},{__index=function() return function() end end})
  end
  duelView=Instance.new("ViewportFrame")
  local spots,dives,shots,pressed,pressedShoot=0,0,0,nil,0
  -- SHOOT is pressed when the power bar is about right (two thirds up)
  local frames=services.RunService.RenderStepped
  local stillFrames=frames.Wait
  local barFor,barAt=nil,0
  frames.Wait=function()
   if not inSpawned() and pressed and barFor~=pressed then
    local shoot=named("Shoot")
    local marker=named("Marker")
    if shoot and alive(shoot) and shoot.Text=="SHOOT!" and marker and marker.Visible~=false then
     barAt+=1
     if barAt==11 then barFor,barAt=pressed,0 pressedShoot+=1 shoot.MouseButton1Click.cb() end
    end
   end
   return stillFrames()
  end
  local played=0
  for n=1,10 do -- three, and on until he's had a dive and a shot (the matches are random)
   if n>3 and dives>0 and shots>0 then break end
   played=n
   t=t+200
   local first
   ctx.show=function(who,out) if who==a then first=out end end
   if n%2==0 then Duel.ask(b,a) Duel.answer(a,true) else Duel.ask(a,b) Duel.answer(b,true) end
   assert(first and first.duel and first.home==me.clubName,"the live match starts on this screen")
   ctx.wait=function(s)
    t=t+(s or .1)
    local D=me.duel
    if not D then return end
    local him=D.home.player==b and D.home or D.away
    if him.calling then return end
    if him.stop and him.stop==D.m.pending then spots+=1 local p=D.m.pending api.shot(b,(p.defend or p.versus and p.def.side==him.side) and {col=1,row=1,timing="good"} or D.m.pending.choice and {choice=D.m.pending.default} or {col=2,row=2,power=.7})
    else api.on(b) end
   end
   local before=me.record.played
   -- this player presses the real buttons: a dive, a target, then SHOOT
   local plain=task.wait
   task.wait=function(s)
    local d=me.duel
    local mine=d and (d.home.player==a and d.home or d.away)
    local stop=mine and mine.stop
    if inSpawned() or not stop or stop.choice or stop==pressed then return plain(s) end
    local dive,spot,shoot=named("Dive1Low"),named("Spot31"),named("Shoot")
    local stage=named("YourSave") or named("YourShot")
    if dive and alive(dive) and named("DiveNow") and named("DiveNow").Text=="TAP A RING" then dives+=1 pressed=stop dive.MouseButton1Click.cb() end
    if spot and alive(spot) and shoot and alive(shoot) then
     if shoot.Text~="SHOOT!" then shots+=1 pressed=stop spot.MouseButton1Click.cb() end
    end
    return plain(s)
   end
   show2("MATCH",first)
   task.wait=plain
   local h=me.history[1]
   assert(named("Clock").Text:find("FULL TIME"),"live match reached full time: "..named("Clock").Text)
   assert(named("Score").Text==h.scored.."-"..h.conceded,"the score on screen is the server's: "..named("Score").Text.." v "..h.scored.."-"..h.conceded)
   assert(me.record.played==before+1 and me.duel==nil and api.p[b].duel==nil,"played once, both free")
   assert(named("Continue").Text=="CONTINUE","the full-time screen")
   assert(named("Rematch") and named("Rematch").Position.X.Offset+named("Rematch").Size.X.Offset<named("Continue").Position.X.Offset,"REMATCH beside CONTINUE")
   -- A PENALTY SHOOTOUT on the same screen, pressing the same buttons: every kick is acted out, then the winner's card
   if n<=2 then
    t=t+200 pressed=nil
    local d0,s0,k0,v0=dives,shots,#showed.kick,#showed.save
    if n==1 then Duel.ask(a,b,{pens=true}) Duel.answer(b,true) else Duel.ask(b,a,{pens=true}) Duel.answer(a,true) end
    assert(first.shootout and first.pendingShot,"a shootout starts on this screen")
    local heads,rows={},0
    task.wait=function(s)
     local h=named("ShootoutHead") if h and alive(h) then local w=named("Words") heads[w and w.Text or "?"]=true end
     local r=named("ShootoutRow") if r and alive(r) then rows+=1 assert(not named("Fast").Visible and not named("Skip").Visible,"no match buttons") end
     local d=me.duel
     local stop=d and (d.home.player==a and d.home or d.away).stop
     if inSpawned() or not stop or stop==pressed then return plain(s) end
     local dive,spot,shoot=named("Dive1Low"),named("Spot31"),named("Shoot")
     if dive and alive(dive) and named("DiveNow").Text=="TAP A RING" then dives+=1 pressed=stop dive.MouseButton1Click.cb()
     elseif spot and alive(spot) and shoot and alive(shoot) and shoot.Text~="SHOOT!" then shots+=1 pressed=stop spot.MouseButton1Click.cb() end
     return plain(s)
    end
    show2("MATCH",first)
    task.wait=plain
    local kicks=(dives-d0)+(shots-s0)
    assert(kicks>=6 and #showed.kick-k0==shots-s0 and #showed.save-v0==dives-d0,"every kick picked and shown: "..kicks)
    assert(rows>0 and next(heads),"the row of kicks and the headline") local hs={} for x in pairs(heads) do hs[#hs+1]=x end
    local v=named("Verdict").Text
    assert((v=="YOU WON!" or v=="YOU LOST") and named("FTLabel").Text=="PENALTIES" and named("Clock").Text=="PENS","the card: "..v)
    assert(named("Why").Text:find("Shootouts so far: You %d+, .+ %d+") and named("Coins").Text:find("coins"),"the record and the coins: "..named("Why").Text)
    assert(not named("ShootoutRow") and named("Rematch") and named("Continue").Text=="CONTINUE" and me.duel==nil,"over, with a REMATCH")
    assert(me.record.played==before+1,"not a match")
    -- REMATCH: asks once; the other one's question comes up as a card, NOT NOW says so
    local n0=#SENT local rb=named("Rematch") rb.MouseButton1Click.cb() rb.MouseButton1Click.cb()
    assert(#SENT==n0+1 and SENT[#SENT][1]=="again","REMATCH asks the server, once")
    ASKED({t="ask",name="Bro",club="Bro FC",seconds=20,pens=true,again=true}) assert(named("DuelAsk"),"the question") find("Bro (Bro FC) wants to play you again!")
    local no=named("No") no.Activated.cb() assert(SENT[#SENT][1]=="answer" and SENT[#SENT][2]==false,"NOT NOW")
    ASKED({t="ask",name="Bro",club="Bro FC",seconds=20,pens=true}) find("Bro (Bro FC) wants a shootout. Five kicks each!") named("Yes").Activated.cb() assert(SENT[#SENT][2]==true,"PLAY!")
    print("PASS shootout on the real match screen: "..(shots-s0).." shots, "..(dives-d0).." dives, "..named("Score").Text.." "..v.." ("..table.concat(hs,", ")..") "..named("Why").Text)
    -- AGAINST THE COMPUTER, from MORE GAMES: the same screen, no waiting; then NEXT TEAM / TRY AGAIN starts another
    if n==1 then
     show2("HUB") t+=5 local n1=#SENT named("SoloShootout").Activated.cb() named("SoloShootout").Activated.cb() assert(#SENT==n1+1 and SENT[#SENT][1]=="solo","the card asks the server, once")
     t+=5 first=nil Duel._pens.solo(a) assert(first and first.solo and first.pendingShot,"it starts")
     local d1,s1,k1,v1,last=dives,shots,#showed.kick,#showed.save,nil
     task.wait=function(s)
      local p=me.duel and me.duel.m.pending
      if inSpawned() or not p or p==last then return plain(s) end
      local cap=named("CaptionText") assert(not (cap and tostring(cap.Text):find("Waiting for")),"nobody to wait for")
      local dive,spot,shoot=named("Dive1Low"),named("Spot31"),named("Shoot")
      if dive and alive(dive) and named("DiveNow").Text=="TAP A RING" then dives+=1 last=p dive.MouseButton1Click.cb()
      elseif spot and alive(spot) and shoot and alive(shoot) and shoot.Text~="SHOOT!" then shots+=1 last=p spot.MouseButton1Click.cb() end
      return plain(s)
     end
     show2("MATCH",first) task.wait=plain
     local v=named("Verdict").Text assert((v=="YOU WON!" or v=="YOU LOST") and named("FTLabel").Text=="PENALTIES" and me.duel==nil and me.record.played==before+1,"over, and not a match: "..v)
     assert(dives>d1 and shots>s1 and #showed.kick+#showed.save-k1-v1>=6,"every kick picked and shown")
     assert((named("Why").Text:find("in a row") or named("Why").Text:find("^Unlucky")) and named("Coins").Text:find("coins"),"the run and the coins: "..named("Why").Text)
     local rb=named("Rematch") assert(rb.Text==(v=="YOU WON!" and "NEXT TEAM" or "TRY AGAIN") and rb.Position.X.Offset+rb.Size.X.Offset<named("Continue").Position.X.Offset,"the next one, beside CONTINUE: "..rb.Text)
     n1=#SENT rb.MouseButton1Click.cb() rb.MouseButton1Click.cb() assert(#SENT==n1+1 and SENT[#SENT][1]=="solo","it asks once")
     print("PASS shootout against the computer on the real match screen: "..(shots-s1).." shots, "..(dives-d1).." dives, "..named("Score").Text.." "..v.." "..named("Why").Text)
    end
    -- THE OTHER ONE SHUTS HIS GAME (29 Dec): half way, or while this one's lining up his shot. It's his win, and the screen says why
    for _,when in ipairs({"minute","stop"}) do
     t=t+200 pressed=nil first=nil Duel.begin(a,b) local D=me.duel local at,ftl
     local before,score=me.record.won
     task.wait=function(s)
      local d=me.duel local stop=d and (d.home.player==a and d.home or d.away).stop
      if d and not at and (when=="minute" and d.m.minute>=25 or when=="stop" and stop and not stop.choice) then at=d.m.minute Duel.leaving(b) end
      return plain(s)
     end
     show2("MATCH",first) task.wait=plain
     if at then
      local m=D.m assert(m.forfeit and me.duel==nil and me.record.won==before+1,"the win's his: "..when)
      local h=me.history[1] assert(named("Verdict").Text:find("WON") or named("Verdict").Text:find("WINNER") or named("Verdict").Text:find("WIN!"),named("Verdict").Text)
      assert(named("Score").Text==h.scored.."-"..h.conceded and h.scored-h.conceded>=3,"the score: "..named("Score").Text)
      assert(named("Why").Text:find("left the match") and not named("Rematch") and named("Continue").Text=="CONTINUE","and why: "..named("Why").Text)
      print("PASS the other player left ("..when.." "..at.."): "..named("Verdict").Text.." "..named("Score").Text.." "..named("Why").Text)
     else print("(nobody left: no stop came up)") end
    end
    before=me.record.played-1 -- (counted below)
    -- A SERVER CUP TIE between the two of them, level all the way: extra time, then the shootout, one shooting and the other diving
    do
     t=t+200 pressed=nil first=nil
     local realPlay=E.playTo
     E.playTo=function(m,to) local w=E.lastMinute(m)
      if m.knockout and m.minute<w and to>=w and not m.pending then realPlay(m,w-1) if m.pending then return end m.sides[2].goals=m.sides[1].goals end return realPlay(m,to) end
     local cup={contest={name="SERVER CUP",round="FINAL",cup=true},settle=function(D) local w=D.m.pens and D.m.pens.won local function x(side) return {coinsEarned=0,competition=w==side and "YOU'VE WON THE SERVER CUP!" or "Runners-up",trophyParty=w==side and {kind="cup",title="CUP WINNERS!",line="Server Cup winners"} or nil} end return {home=x("home"),away=x("away")} end}
     if n==1 then Duel.begin(a,b,nil,cup) else Duel.begin(b,a,nil,cup) end
     assert(first and first.duel and first.contest.cup and not first.derby and first.home==me.clubName,"the cup tie starts on this screen")
     local d1,s1,k1,v1,rows,clocks=dives,shots,#showed.kick,#showed.save,0,{}
     task.wait=function(s)
      local c=named("Clock") if c then clocks[c.Text]=true end
      local r=named("ShootoutRow") if r and alive(r) then rows+=1 end
      local d=me.duel local stop=d and (d.home.player==a and d.home or d.away).stop
      if inSpawned() or not stop or stop==pressed or stop.choice then return plain(s) end
      local was=pressed
      local dive,spot,shoot=named("Dive1Low"),named("Spot31"),named("Shoot")
      if dive and alive(dive) and named("DiveNow").Text=="TAP A RING" then dives+=1 pressed=stop dive.MouseButton1Click.cb()
      elseif spot and alive(spot) and shoot and alive(shoot) and shoot.Text~="SHOOT!" then shots+=1 pressed=stop spot.MouseButton1Click.cb() end
      if pressed~=was and stop.shootout then assert(r and alive(r),"every kick is on the shootout's own screen, the first dive too") end
      return plain(s)
     end
     show2("MATCH",first) task.wait=plain E.playTo=realPlay
     local v=named("Verdict").Text
     assert((v=="YOU WON!" or v=="YOU LOST") and named("FTLabel").Text=="PENALTIES" and rows>0 and me.duel==nil and me.record.played==before+1,"to penalties, and over: "..v.." "..named("FTLabel").Text)
     assert(clocks["91'"] or clocks["95'"] or clocks["119'"] or clocks["120'"],"extra time on the clock")
     assert(dives>d1 and shots>s1 and #showed.kick+#showed.save-k1-v1>=6,"both ends of it")
     assert(named("Why").Text:find(v=="YOU WON!" and "You won" or "You lost") and not named("Rematch") and named("Continue").Text=="CONTINUE","the card: "..named("Why").Text)
     print("PASS cup tie against another player on the real match screen: "..named("Score").Text.." "..v.." "..named("Why").Text)
     -- the card that asks him, and what it sends
     local newsSrc=assert(whole:match("\n\tnews%.OnClientEvent:Connect%((function%(info%).-\n\tend)%)\nend%)"),"the cups' news")
     local asked,said,busyNow={},{},false
     local tell=assert(load("local screens,compAsk,notice,isLocked=... local locked=setmetatable({},{}) return "..newsSrc:gsub("if locked then","if isLocked() then")))(screens2,function(w) asked[#asked+1]=w return {message="You're ready! Waiting for Bro..."} end,function(m) said[#said+1]=m end,function() return busyNow end)
     tell({kind="tie",round="semi final",foe="Bro FC",seconds=45}) find("Server Cup semi final against Bro FC. Do you want to play it?")
     busyNow=true named("Yes").Activated.cb() assert(#asked==0 and said[1]:find("Finish what") and named("CupTie"),"busy: the card stays") busyNow=false
     local n2=#SENT ASKED({t="ask",name="Bro",club="Bro FC",seconds=20}) assert(named("CupTie") and #SENT==n2+1 and SENT[#SENT][2]==false,"a challenge doesn't take the card away")
     named("Yes").Activated.cb() assert(asked[1]=="tieYes" and not named("CupTie") and said[2]:find("Waiting"),"PLAY!")
     tell({kind="tie",round="final",foe="Bro FC",seconds=45}) named("No").Activated.cb() assert(asked[2]=="tieNo","PLAY IT FOR ME")
    end
   end
  end
  ctx.wait,ctx.show=realWait,realShow
  frames.Wait=stillFrames
  modules.MatchDay.start=realStart duelView=nil
  print("PASS live match against another player: "..played.." on the real match screen (as owner and as visitor), score right each time; he pressed "..dives.." dives and "..shots.." targets (SHOOT "..pressedShoot.." times), the other player made "..spots.." picks")
  assert(dives>0 and shots>0 and pressedShoot>0,"the real dive and target buttons were used")
  for _,o in ipairs(showed.save) do assert(o.outcome and o.keeperCol and o.col,"every dive is acted out") end
  local own=0 for _,o in ipairs(showed.save) do if o.keeperCol==1 and o.keeperRow==1 then own+=1 end end
  assert(own>=dives and #showed.kick>=pressedShoot,"your dive is shown where you dived (low left), your shots are shown")
 end
 -- A LEVEL FCG CUP TIE on the real match screen (Mark, 28 Dec): extra time, then the shootout, played with the same buttons
 do
  local real,showed=E.playTo,{kick=0,save=0}
  E.playTo=function(m,last)
   local w=E.lastMinute(m)
   if m.knockout and m.minute<w and last>=w and not m.pending then real(m,w-1) if m.pending then return end m.sides[2].goals=m.sides[1].goals end
   return real(m,last)
  end
  local realStart=modules.MatchDay.start
  modules.MatchDay.start=function()
   local at={topLeft={X=.2,Y=.2},bottomRight={X=.8,Y=.8},spots={}}
   for c=1,3 do at.spots[c]={{X=c/4,Y=.7},{X=c/4,Y=.3}} end
   return setmetatable({lineUp=function() return at end,lineUpSave=function() return {firstPerson=true} end,
    kick=function() showed.kick+=1 end,save=function() showed.save+=1 end},{__index=function() return function() end end})
  end
  duelView=Instance.new("ViewportFrame")
  local done=0
  -- GPT's match events (#94) switched on for these: the goal / save / miss picture comes up in its corner, and only ever one at a time
  local Fd,events=modules.FootballData,{} local sheet=Fd.SHEETS[3] assert(sheet.names[1]=="ev-injury") local wasId=sheet.id sheet.id="rbxassetid://77"
  local makeNode=Instance.new
  Instance.new=function(kind) local o=makeNode(kind)
   if kind=="ImageLabel" then local up=0 for _,p in ipairs(namedAs("EventPicture")) do if not p.dead and p.Parent and alive(p) then up+=1 end end assert(up<=1,"one event picture at a time: "..up) end
   return o end
  for n=1,6 do
   t=t+1000
   me.season.cup,me.season.cupOut=1,nil
   local out=api.match(a,"","cup") assert(out and out.contest,"a cup tie")
   local heads,rows,clocks,last,k0,s0={},0,{},nil,nil,nil
   local plain=task.wait
   task.wait=function(s)
    local h=named("ShootoutHead") if h and alive(h) then local w=named("Words") heads[w and w.Text or "?"]=true end
    local c=named("Clock") if c then clocks[c.Text]=true end
    local r=named("ShootoutRow")
    if r and alive(r) then
     rows+=1 k0,s0=k0 or showed.kick,s0 or showed.save
     if rows==1 then local told for _,o in ipairs(nodes) do if type(o.Text)=="string" and o.Text:find("^PENALTIES  %d") and alive(o) then told=true end end assert(told,"no shootout until the 120 minutes have been seen") end
     local p=me.live and me.live.m.pending
     if not inSpawned() and p and p~=last then
      local dive,spot,shoot=named("Dive1Low"),named("Spot31"),named("Shoot")
      if dive and alive(dive) and named("DiveNow").Text=="TAP A RING" then last=p dive.MouseButton1Click.cb()
      elseif spot and alive(spot) and shoot and alive(shoot) and shoot.Text~="SHOOT!" then last=p spot.MouseButton1Click.cb() end
     end
    end
    return plain(s)
   end
   show2("MATCH",out)
   task.wait=plain
   assert(me.live==nil,"played to the end")
   for _,p in ipairs(namedAs("EventPicture")) do if p.ImageRectOffset and p.Image=="rbxassetid://77" then -- (not one left over from a match before)
    local name=sheet.names[p.ImageRectOffset.Y/341*3+p.ImageRectOffset.X/341+1] assert(p.Image=="rbxassetid://77" and name,"a cell of the sheet") events[name]=true end end
   if rows>0 then
    done+=1
    local h=me.history[1]
    assert(clocks["91'"] or clocks["95'"] or clocks["100'"] or clocks["119'"] or clocks["120'"],"the clock goes past 90")
    assert(named("Score").Text==h.scored.."-"..h.conceded and h.scored==h.conceded,"the match's score stays level")
    assert(named("FTLabel").Text=="PENALTIES" and named("Why").Text:find("on penalties!"),"the card says so: "..named("Why").Text)
    local won=me.season.cup==2
    assert(named("Verdict").Text==(won and "YOU WON!" or "YOU LOST"),"and who won")
    assert(not named("ShootoutRow") and named("Continue").Text=="CONTINUE","over")
    local r=me.season.cupResults[1]
    assert(named("Why").Text:find(r.pf.."-"..r.pa),"the same shootout as the season has")
    assert(showed.kick+showed.save-k0-s0>=5,"the kicks are acted out")
    local hs={} for x in pairs(heads) do hs[#hs+1]=x end
    print("PASS cup tie on the real match screen: "..named("Score").Text.." "..named("Verdict").Text.." "..named("Why").Text.." ("..table.concat(hs,", ")..")")
    if done==2 then break end
   end
  end
  assert(done>0,"a cup shootout seen")
  Instance.new=makeNode sheet.id=wasId
  local list={} for k in pairs(events) do list[#list+1]=k end table.sort(list)
  assert(events["ev-goal"] and events["ev-save"] and events["ev-miss"],"goal, save and miss pictures: "..table.concat(list,", "))
  print("PASS match event pictures: "..table.concat(list,", "))
  E.playTo=real modules.MatchDay.start=realStart duelView=nil
  me.season.cup,me.season.cupOut=1,nil
 end
 print("PASS match screen: no header, score box ("..table.concat(names," v ")..") on the pitch, commentary badge")
 -- TROPHY PARTY: its own ScreenGui over everything, the title, the line, confetti and flowers, the team viewport, CONTINUE
 local partyResult={home="Test FC",homeKit=result.homeKit,homeKeeperKit=result.homeKeeperKit,homeCrest=result.homeCrest,
  homeXI=result.homeXI,trophyParty={kind="champions",title="CHAMPIONS!",line="Division 2 champions: up to Division 1!",promoted=true}}
 local closedParty=false
 local pg=screens2.trophyParty(partyResult,function() closedParty=true end)
 assert(pg and pg.Name=="TrophyParty" and pg.Parent and pg.DisplayOrder>6,"the party has its own ScreenGui on top")
 local function inParty(n) for i=#nodes,1,-1 do local o=nodes[i] if o.Name==n and (n~="Line" or type(o.Text)=="string") and alive(o) then local q=o while q and q~=pg do q=q.Parent end if q==pg then return o end end end end
 local tl,ln,tv,btn=inParty("Title"),inParty("Line"),inParty("Team"),inParty("PartyContinue")
 -- GPT's CHAMPIONS! lettering (Round 18, wired 21 Dec) is a picture; the drawn stand-in is text
 assert(tl and (tl.Text=="CHAMPIONS!" or (tl.kind=="ImageLabel" and tostring(tl.Image or "")~="")),"title CHAMPIONS!")
 assert(ln and ln.Text:find("TEST FC") and ln.Text:find("Division 1"),"the line: "..tostring(ln and ln.Text))
 assert(tv and tv.kind=="ViewportFrame","the team viewport")
 local conf,flow=0,0
 for _,o in ipairs(nodes) do if alive(o) and o.Parent==pg then if o.Name=="Confetti" then conf+=1 elseif o.Name=="Flower" then flow+=1 end end end
 assert(conf>=30 and flow>=5,"confetti "..conf.." and flowers "..flow)
 assert(screens2.trophyParty({homeXI={}},function() end)==nil,"no trophyParty = no party")
 btn.Activated.cb()
 assert(closedParty and not alive(pg) or pg.dead,"CONTINUE closes it")
 print("PASS trophy party: title, line, "..conf.." confetti, "..flow.." flowers, team view, CONTINUE closes it")
 -- WHY YOU WON OR LOST on the full-time card: inside the card, clear of the names, score and coins
 local card=named("FullTimeCard")
 if card then
  local why=assert(named("Why"),"the reason is on the card")
  assert(why.Text==(card and why.Text) and #why.Text>5)
  local function rect(o) return o.Position.X.Offset,o.Position.Y.Offset,o.Position.X.Offset+o.Size.X.Offset,o.Position.Y.Offset+o.Size.Y.Offset end
  local parts={"Why","WhyTip","NextPack","Coins","Score","HomeName","AwayName"}
  for i,n1 in ipairs(parts) do local p1=named(n1) if p1 then
   local x1,y1,x2,y2=rect(p1) assert(x1>=0 and y1>=0 and x2<=card.Size.X.Offset and y2<=card.Size.Y.Offset,n1.." inside the card")
   for j=i+1,#parts do local p2=named(parts[j]) if p2 then local a1,b1,a2,b2=rect(p2)
    assert(x2<=a1+1 or a2<=x1+1 or y2<=b1+1 or b2<=y1+1,n1.." over "..parts[j]) end end end end
  assert(named("NextPack") or named("Coins").Text:find("more for a %u+ PACK") or named("Coins").Text:find("You can buy a"),"how far to the next pack: "..named("Coins").Text)
  local np=screens2.nextPack
  local function st(c,sold) return {coins=c,shop={randomOk=sold},tiers={normal={price=150}}} end
  assert(np(st(0,true))=="150 more for a MATCHDAY PACK" and np(st(150,true))=="250 more for a SILVER PACK" and np(st(5999,true))=="1 more for a CLASSIC PACK"
   and np(st(6000,true))=="You can buy a CLASSIC PACK!" and np(st(900,false))=="You can buy a MATCHDAY PACK!" and np(nil)==nil,"next pack words")
  print("PASS next pack: "..tostring(named("NextPack") and named("NextPack").Text or named("Coins").Text))
  print("PASS full-time card: "..why.Text.." / "..tostring(named("WhyTip") and named("WhyTip").Text))
 end
 -- WHO GETS INTO YOUR TEAM bar after a pack (cut out of screens.OPENING), computer and phones; the button puts him in
 do
  local block=assert(io.open("StickerBook.lua"):read("*a"):match("(%-%- WHO GETS INTO YOUR TEAM: the server worked.-\n\tend%)%(%))"),"the bar's code")
  local into=assert(load(scriptSrc.."\nlocal function draw(result) local _=0 "..block.." end return function(phone,w,h,result,st) PHONE=phone CW,CH=w,h applyState(st) draw(result) return content end"))()
  local own=me.team.slots[10]
  local new for _,e2 in ipairs(D.ALL) do if D.roleOf(e2.player)==D.roleFor(D.parseFormation(me.team.formation),10) and not me.collection[e2.key] then new=e2.key break end end
  me.collection[new]={count=1,shiny=0}
  local sl=table.clone(me.team.slots) sl[10]=new
  local fits={ins={{key=new,out=own,role="ST",gain=9}},slots=sl,formation=me.team.formation,before=78.2,after=79}
  for _,bd in ipairs({{false,1080,600},{true,760,330},{true,844,330},{true,900,354}}) do
   into(bd[1],bd[2],bd[3],{fits=fits},api.team(a,me.team.formation,table.clone(me.team.slots)))
   local bar,put,words=named("IntoTeam"),named("PutInTeam"),named("IntoTeamText")
   assert(bar and put and words and words.Text:find("+9",1,true) and words.Text:find("78.2 › 79.0",1,true),"the bar says who and how much")
   assert(bar.Position.X.Offset>=0 and bar.Position.X.Offset+bar.Size.X.Offset<=bd[2],"bar inside")
   assert(bar.Position.Y.Offset+bar.Size.Y.Offset<=bd[3]-(bd[1] and 54 or 90),"above the buttons")
   if not bd[1] then assert(bar.Position.Y.Offset>=452,"under the cards' tags: "..bar.Position.Y.Offset) end
   assert(put.Position.X.Offset>=words.Position.X.Offset+words.Size.X.Offset and put.Position.X.Offset+put.Size.X.Offset<=bar.Size.X.Offset,"button beside the words")
  end
  named("PutInTeam").Activated.cb()
  assert(me.team.slots[10]==new and named("IntoTeamText").Text:find("IN YOUR TEAM"),"PUT HIM IN puts him in")
  print("PASS who gets in: bar on the computer and 3 phone boards, PUT HIM IN changes the team")
 end
 -- his CAREER line in the squad details, clear of the level line under it
 do
  local hall=me.hall
  me.hall={goals={},apps={},honours={}}
  for k in pairs(me.collection) do me.hall.goals[k]=1 me.hall.apps[k]=24 me.hall.honours[k]=2 end
  for _,k in ipairs(me.team.slots) do me.hall.goals[k]=1 me.hall.apps[k]=24 me.hall.honours[k]=2 end
  applyState2(api.team(a,me.team.formation,table.clone(me.team.slots)))
  assert(screens2.careerLine(me.team.slots[3])=="24 GAMES  ·  1 GOAL  ·  2 TROPHIES",screens2.careerLine(me.team.slots[3]))
  assert(screens2.careerLine("nobody")=="NO GAMES FOR YOU YET")
  show2("SQUAD")
  if named("SquadKitPreview") then -- a man in your team opens on his kit: the line is there too, between the kit and the number
   local c0,vw,inp=assert(named("CareerLine"),"career line on the kit view"),named("SquadKitPreview"),named("ShirtNumberInput")
   assert(vw.Position.Y.Offset+vw.Size.Y.Offset<=c0.Position.Y.Offset and c0.Position.Y.Offset+c0.Size.Y.Offset<=inp.Position.Y.Offset,"clear of the kit and the number box")
  else error("the first man should be in the team: kit view") end
  local toggle=named("ShowOriginalSticker") if toggle then toggle.Activated.cb() end
  local cl,ll=assert(named("CareerLine"),"career line"),named("LevelLine")
  assert(cl.Position.Y.Offset+cl.Size.Y.Offset<=ll.Position.Y.Offset,"career line above the level line")
  me.hall=hall
  applyState2(api.team(a,me.team.formation,table.clone(me.team.slots)))
  print("PASS player careers: "..cl.Text.." in the squad details")
 end
 -- THE FCG TV PICTURES (PR #87). The game's own ids are "" until they're uploaded, so here they're made up
 local function dressed(src)
  for name,id in pairs({["stage-legend"]=901,["stage-classic"]=902,["fcg-sports"]=903,["paper-final"]=904,["paper-howler"]=905,["stage-silver"]=906,["stage-gold"]=907}) do
   local call='Data.art("'..name..'")'
   local at,to=src:find(call,1,true)
   assert(at,"the script asks for "..name)
   src=src:sub(1,at-1)..'"rbxassetid://'..id..'"'..src:sub(to+1)
  end
  return src
 end
 do
  local scr=assert(load(dressed(scriptSrc):gsub('remotes:WaitForChild%("PackShow", 30%)',"nil").."\nreturn screens,PACK_ART")) -- (nobody else opening packs here)
  modules.PackShow={LOOK={},play=function() end,order=function(c) return c end,tag=function() return "NEW" end} -- (enough of it for the picture after an opening)
  local tv,art=scr()
  modules.PackShow=nil
  local function goals(list) local o={} for _,g in ipairs(list) do table.insert(o,{name=g[1],minute=g[2]}) end return o end
  local big="Wolverhampton Wanderers Reserves"
  local seen,n={final=0,howler=0},0
  for h=0,9 do for g=0,9 do
   local home,away={},{}
   for i=1,h do table.insert(home,{i%3==0 and "Trent Alexander-Armband" or "Virgil Van Dyke-Scunthorpe",i*9}) end
   for i=1,g do table.insert(away,{"Pierre-Emerick Auberginemang",i*8+1}) end
   local res={home=big,away="Borussia Munchin Gladbach",homeGoals=h,awayGoals=g,motm={name="Trent Alexander-Armband",side="home"}}
   local sc={home=goals(home),away=goals(away)}
   local kind,head=tv.headline(res,sc) local _,again=tv.headline(res,sc)
   assert(head==again and #head>4,"a headline, the same each time") seen[kind]+=1
   if h>g then assert(not head:find("BEATEN") and not head:find("OOPS"),"a win reads like one: "..head) end
   if h<g then assert(not head:find("WINNERS") and not head:find("RIOT") and not head:find("HERO"),"a defeat isn't a win: "..head) end
   assert(not head:find("(%d+) GOALS! WHAT") or head:find("^"..(h+g).." GOALS"),"the right number of goals")
   for _,room in ipairs({{820,560},{560,300},{640,330}}) do
    local crests=0
    local pp=assert(tv.paper(content,res,sc,room[1],room[2],function() crests+=1 end),"a paper")
    n+=1
    assert(pp.Image==(art.papers[kind]) and not pp.Visible and crests==2,"the right paper, two badges, out of sight at first")
    local pw,ph=pp.Size.X.Offset,pp.Size.Y.Offset
    assert(pp.Position.X.Offset>=0 and pp.Position.Y.Offset>=0 and pp.Position.X.Offset+pw<=room[1] and pp.Position.Y.Offset+ph<=room[2],"in its place")
    local rects={}
    for i=#nodes,1,-1 do local o=nodes[i] if o==pp then break end
     if o.Parent==pp and tostring(o.Name):find("^Paper") then
      local x,y,w,hh=o.Position.X.Offset,o.Position.Y.Offset,o.Size.X.Offset,o.Size.Y.Offset
      assert(x>=0 and y>=0 and x+w<=pw and y+hh<=ph,o.Name.." on the paper")
      for _,q in ipairs(rects) do assert(x+w<=q[1]+1 or q[3]<=x+1 or y+hh<=q[2]+1 or q[4]<=y+1,o.Name.." over "..q[5]) end
      table.insert(rects,{x,y,x+w,y+hh,o.Name})
     end end
    assert(#rects==7,"headline, badges, score, scorers, star man, how to close it: "..#rects)
    pp.MouseButton1Click.cb() assert(not alive(pp),"a tap closes it")
   end
  end end
  assert(seen.final>30 and seen.howler>30,"both papers get a go")
  -- QUICK CHAT (screens.chat): when, what it asks, that it fits, and that the paper prints the answers
  do
   local chat=tv.chat
   local function clash(top) -- everything straight on a panel: inside it, and nothing over anything else
    local rects={}
    for i=#nodes,1,-1 do local o=nodes[i] if o==top then break end
     if o.Parent==top and o.Position and o.Size and o.kind~="UIStroke" and o.kind~="UICorner" and o.Name~="Mic" and not tostring(o.Name):find("^Art_") and alive(o) then -- (Art_ = the picture behind it all)
      local x,y,w,hh=o.Position.X.Offset,o.Position.Y.Offset,o.Size.X.Offset,o.Size.Y.Offset
      assert(x>=0 and y>=0 and x+w<=top.Size.X.Offset+1 and y+hh<=top.Size.Y.Offset+1,tostring(o.Name).." on "..top.Name)
      for _,q in ipairs(rects) do assert(x+w<=q[1]+1 or q[3]<=x+1 or y+hh<=q[2]+1 or q[4]<=y+1,tostring(o.Name).." over "..tostring(q[5])) end
      table.insert(rects,{x,y,x+w,y+hh,o.Name})
     end end
    return #rects
   end
   for key,q in pairs(chat.ASK) do assert(#q==4,key) for i=2,4 do assert(#q[i]<=34,"too long for the paper: "..q[i]) end end
   local plain,derby={homeGoals=1,awayGoals=0},{homeGoals=1,awayGoals=0,derby={}}
   local got=0 chat.n=0 for _=1,12 do if chat.due(plain,false,false) then got+=1 end end
   assert(got==4,"one ordinary match in three: "..got)
   for _=1,3 do assert(chat.due(derby,false,false),"always after a derby") end
   assert(chat.due({contest={cup=true,round="FINAL"}},false,true) and chat.due({trophyParty={kind="cup"}},false,false),"and a final, and a trophy")
   chat.n=99 assert(not chat.due(derby,true,false) and not chat.due({first=true},false,false) and not chat.due({watch=true,derby={}},false,false) and not chat.due(plain,false,true),"never after SKIP, your first match, somebody else's, or with a free pack waiting")
   local function g(side,minute,who) return {kind="goal",side=side,minute=minute,who=who} end
   local function keys(res,sc,me) local o={} for _,q in ipairs(chat.questions(res,sc or {home={},away={}},me)) do table.insert(o,q.key) end return table.concat(o," ") end
   local function is(want,res,sc,me) local k=keys(res,sc,me) assert(k==want,"asked "..k..", not "..want) end
   local redCard,knock={kind="card",card="red",side="home",who="Bob"},{kind="injury",side="home",player="Ted"}
   is("win",{homeGoals=2,awayGoals=1}) is("draw",{homeGoals=1,awayGoals=1}) is("lost",{homeGoals=1,awayGoals=2}) is("noGoals",{homeGoals=0,awayGoals=0})
   is("bigWin",{homeGoals=4,awayGoals=1}) is("bigLost",{homeGoals=0,awayGoals=3})
   is("lateWin",{homeGoals=1,awayGoals=0,events={g("home",88)}}) is("lateDraw",{homeGoals=1,awayGoals=1,events={g("away",3),g("home",90)}}) is("lateLost",{homeGoals=0,awayGoals=1,events={g("away",86)}})
   is("win",{homeGoals=2,awayGoals=0,events={g("home",10),g("home",88)}}) -- it settled nothing
   is("derbyWin lateWin",{homeGoals=1,awayGoals=0,derby={},events={g("home",88)}}) is("derbyDraw",{homeGoals=1,awayGoals=1,derby={}}) is("derbyLost",{homeGoals=0,awayGoals=1,derby={}})
   is("pensLost",{homeGoals=1,awayGoals=1,cupPens={lost=true},contest={cup=true,round="FINAL"}}) is("pensWin",{homeGoals=0,awayGoals=0,cupPens={won=true},contest={cup=true,round="SEMI FINAL"}})
   is("cup",{homeGoals=2,awayGoals=1,trophyParty={kind="cup"},contest={cup=true,round="FINAL"}}) is("promoted",{homeGoals=0,awayGoals=1,trophyParty={kind="promoted"}}) is("champions",{homeGoals=1,awayGoals=0,trophyParty={kind="champions"}})
   is("finalLost",{homeGoals=0,awayGoals=1,contest={cup=true,round="FINAL"}}) is("finalDraw",{homeGoals=1,awayGoals=1,contest={cup=true,round="FINAL"}})
   is("win red",{homeGoals=2,awayGoals=1,events={redCard,knock}}) is("win hurt",{homeGoals=2,awayGoals=1,events={knock}}) is("win star",{homeGoals=2,awayGoals=1,motm={side="home",name="Al"}})
   is("win",{homeGoals=2,awayGoals=1,motm={side="away",name="Al"},events={{kind="card",card="red",side="away",who="Al"},{kind="card",card="yellow",side="home",who="Bob"}}})
   is("bigWin hatTrick",{homeGoals=3,awayGoals=0},{home={{name="Al"},{name="Al"},{name="Al"}},away={}}) is("win me",{homeGoals=1,awayGoals=0},{home={{name="Mark"}},away={}},"Mark")
   -- every pair of answers, on both papers, on a computer and on a phone
   for _,res in ipairs({{homeGoals=2,awayGoals=1},{homeGoals=4,awayGoals=3},{homeGoals=0,awayGoals=5}}) do
    res.home,res.away,res.motm="Wolverhampton Wanderers Reserves","Borussia Munchin Gladbach",{name="Trent Alexander-Armband",side="home"}
    local sc={home={},away={}}
    for i=1,res.homeGoals do table.insert(sc.home,{name="Virgil Van Dyke-Scunthorpe "..i,minute=i*9}) end
    for i=1,res.awayGoals do table.insert(sc.away,{name="Pierre-Emerick Auberginemang",minute=i*9}) end
    for _,room in ipairs({{820,560},{560,300},{640,330}}) do for pick=1,3 do
     local said
     local up=chat.show(content,res,sc,room[1],room[2],function() end,function(s) said=s end)
     assert(up.Position.X.Offset>=0 and up.Position.Y.Offset>=0 and up.Position.X.Offset+up.Size.X.Offset<=room[1] and up.Position.Y.Offset+up.Size.Y.Offset<=room[2],"the chat is in its place")
     local function answer(n) for i=#nodes,1,-1 do local o=nodes[i] if o.Name=="Answer"..n and o.Parent==up and alive(o) then return o end end end
     assert(clash(up)==7,"title, no thanks, badge, question, three answers") assert(answer(1).Size.Y.Offset>=30,"big enough to tap")
     local first=answer(pick) first.MouseButton1Click.cb() assert(alive(first),"a double tap answers nothing")
     t+=1 local one=first.Text first.MouseButton1Click.cb() assert(not alive(first) and not said,"on to the second question")
     t+=1 local two=answer(pick).Text answer(pick).MouseButton1Click.cb()
     assert(not alive(up) and said and #said==2 and said[1]==one and said[2]==two,"both answers, in order")
     res.interview=said
     local pp=assert(tv.paper(content,res,sc,room[1],room[2],function() end))
     assert(clash(pp)==7,"headline, badges, score, scorers, your words, how to close it")
     local head,quote for i=#nodes,1,-1 do local o=nodes[i] if o==pp then break end if o.Parent==pp then if o.Name=="PaperHead" then head=o.Text elseif o.Name=="PaperQuote" then quote=o.Text end end end
     assert(head=='"'..one:upper()..'" SAYS THE BOSS' and quote=='"'..two..'"',"your words in the paper: "..tostring(head).." / "..tostring(quote))
     res.interview=nil pp:Destroy()
    end end
    local said local up=chat.show(content,res,sc,560,300,nil,function(s) said=s end)
    for i=#nodes,1,-1 do local o=nodes[i] if o.Name=="ChatNo" and o.Parent==up then o.MouseButton1Click.cb() break end end
    assert(not alive(up) and said and #said==0,"NO THANKS: one tap and it's gone")
   end
   print("PASS quick chat: when, the right questions, fits a phone, your words in the paper, no thanks")
  end
  local saved=art.papers art.papers={final="",howler=""}
  assert(tv.paper(content,{homeGoals=1,awayGoals=0},{home={},away={}},800,500)==nil,"no picture, no paper") art.papers=saved
  -- the pack's own stage (the picture after an opening in the world)
  for _,q in ipairs({{"legend",901},{"classic",902},{"silver",906},{"gold",907},{"normal"}}) do
   local from=#nodes tv.worldPack.summary({},q[1])
   local back,ped for i=from+1,#nodes do if nodes[i].Name=="Backdrop" then back=nodes[i] elseif nodes[i].Name=="Pedestal" then ped=nodes[i] end end
   assert(back and (q[2] and back.Image==art.stages[q[1]] or not q[2] and back.Image==art.stage),"the stage of "..q[1])
   assert((ped==nil)==(q[2]~=nil),"the pedestal only on the plain stage: "..q[1])
  end
  print("PASS FCG TV: "..n.." papers ("..seen.final.." Final Whistle, "..seen.howler.." Howler scores), pack stages")
 end
 -- SKIPPING THE QUIET SPELLS (MATCH_PACE.skipQuiet): whole matches with and without it. the wipe always goes
 -- away again, is never up for long, and the score comes out right (the length is printed: chance decides each match)
 do
  local before=#nodes
  local played={shot={},save={}}
  -- NO JUMP IS SEEN (Mark, 23 Dec: "the cuts are not correct transitions"): four men or more moving 4 studs or more in one
  -- frame is a jump, and the colours must have met over it by then
  local SEEN,JUMPS={},0
  local TWICE,lastUp,twice=0,{},{}
  local from46,FLEW=nil,0
  local function watch(src,n)
   local secs,wipes,longest,up,shut=0,0,0,nil,0
   local man,was,born=nil,{},{}
   local make,opened,btns=Instance.new,{},{}
   local first=#nodes
   Instance.new=function(kind) local o=make(kind)
    -- (the mock finds nothing by name: let the match screen find its 3D view, or your shot never opens)
    o.FindFirstChild=function(self,n) if n=="MatchDay" then local list=namedAs(n) for i=#list,1,-1 do local w=list[i] if w.at<=first then break end if w.kind=="ViewportFrame" and w.Parent==self and not w.dead then return w end end end end
    if kind=="CanvasGroup" then table.insert(opened,o) born[o]=t elseif kind=="TextButton" or kind=="TextLabel" then table.insert(btns,o) end return o end
   local start=modules.MatchDay.start
   modules.MatchDay.start=function(...) man=start(...) was={}
    for k,f in pairs(man) do if type(f)=="function" and k~="ball" and k~="restarting" and k:sub(1,1)~="_" then man[k]=function(...) LAST=(LAST or ""):sub(-60).." >"..k return f(...) end end end -- (what was going on, for the message below)
    return man end
   local show3,_,scr3=assert(load(src.."\nreturn show,applyState,screens"))() CHAT=scr3.chat
   -- somebody playing YOUR SHOT and YOUR SAVE: picks a spot, shoots when the marker is gold, dives in the green
   local wait2,frames2=0,0
   local function on(name) for i=#btns,math.max(1,#btns-400),-1 do local o=btns[i] if o.Name==name and alive(o) then return o end end end
   local beat=services.RunService.Heartbeat:Connect(function(dt)
    frames2+=1
    if frames2%3==0 then
     local shootNow=on("Shoot")
     if shootNow and shootNow.Text=="SHOOT!" and shootNow.Active~=false then
      wait2+=dt*3
      if wait2>.5 then shootNow.MouseButton1Click.cb() end
     elseif shootNow and shootNow.Text=="PICK A SPOT" then wait2=0 on("Spot31").MouseButton1Click.cb()
     elseif shootNow and (shootNow.Text=="SWEET!" or shootNow.Text=="TOO HARD!" or shootNow.Text=="TOO SOFT!") then played.shot[shootNow]=true end
     local cue=on("DiveNow") -- 1. a ring, 2. DIVE! while it's in the green
     if cue and cue.Text=="TAP A RING" then on("Dive1High").MouseButton1Click.cb() end
     if cue and cue.Text=="DIVE!" and cue.MouseButton1Click.cb then cue.MouseButton1Click.cb() end
     local small=cue and on("ShotStep")
     if small and small.Text=="GREAT TIMING!" then played.save[small]=true end
    end
    local n4,far=0,0
    for i,a in ipairs(man and man._actors or {}) do
     if a.line~="BENCH" and a.line~="REF" then
      local q=was[i] local d2=q and math.sqrt((a.p.X-q.X)^2+(a.p.Z-q.Z)^2) or 0
      if d2>=4 then n4+=1 far=math.max(far,d2) end
      was[i]={X=a.p.X,Z=a.p.Z}
     end
    end
    local over=false
    for i=#opened,math.max(1,#opened-6),-1 do local o=opened[i] if o.Name=="QuietWipe" and alive(o) and t-born[o]>=.24 then over=true end end
    if n4>=4 then
     JUMPS+=1
     if not over then table.insert(SEEN,string.format("%s | %d men, up to %d studs | %s",tostring(named("Clock") and named("Clock").Text),n4,far,tostring(LAST))) end
    end
    local ck=man and named("Clock") local mn=ck and tonumber((ck.Text:match("^(%d+)'$")))
    if mn==46 and from46==nil then from46=t elseif mn and mn>=49 and from46 then
     if t-from46<1 then FLEW+=1 print("FLEW by after half time: 46' to "..mn.."' in "..string.format("%.2f",t-from46).." s") end from46=false
    elseif mn and mn<46 then from46=nil end
    local w=opened[#opened]
    -- never shut twice in a row: no second one closing while the last is opening, or less than half a second after it has
    for i=#opened,math.max(1,#opened-6),-1 do local o=opened[i]
     if o.Name=="QuietWipe" and alive(o) then
      local old=o~=w and w.Name=="QuietWipe" and alive(w) or o==w and w~=up and up and lastUp[up] and t-lastUp[up]>.1 and t-lastUp[up]<.5
      if old and not twice[w] then twice[w]=true TWICE+=1 print("TWICE "..tostring(named("Clock") and named("Clock").Text).." "..tostring(LAST)) end
      lastUp[o]=t
     end
    end
    if w and w.Name=="QuietWipe" and alive(w) then if w~=up then wipes+=1 up=w shut=0 end shut+=dt longest=math.max(longest,shut) end
   end)
   for m=1,n do
    t=t+100
    local r=api.match(a,D.CLUBS[3+m%5].name)
    local from=t show3("MATCH",r) secs+=t-from
    assert(named("Clock").Text:find("FULL TIME"),"full time")
    assert(named("Score").Text==me.history[1].scored.."-"..me.history[1].conceded,"the right score")
    for _,o in ipairs(opened) do if o.Name=="QuietWipe" then assert(not alive(o),"the wipe is gone at full time") end end
   end
   beat.Disconnect() Instance.new=make modules.MatchDay.start=start
   return secs/n,wipes/n,longest
  end
  local n=4
  local plainSrc,BADGES=scriptSrc,0
  local tvSrc=dressed(scriptSrc)
  local _,sportsId=assert(load(tvSrc.."\nreturn 0,PACK_ART.sports"))()
  -- (counted where they're skipped: the number of wipes goes up and down with the fouls and shots of each match)
  local QUIET_SKIPS={}
  do local k scriptSrc,k=tvSrc:gsub("if mclock%.quiet%(minute%) then continue end","if mclock.quiet(minute) then QUIETS=(QUIETS or 0)+1 continue end",1) assert(k==1) end
  local off=(plainSrc:gsub("skipQuiet = 2,","skipQuiet = 0,",1)) assert(off~=plainSrc) -- (and the pictures as they are in the game)
  off=(off:gsub("if mclock%.quiet%(minute%) then continue end","if mclock.quiet(minute) then QUIETS=(QUIETS or 0)+1 continue end",1))
  local crowdPics={} for i=1,6 do local id=D.art("comedy-"..i) if id~="" then crowdPics[id]=true end end -- (half time shows one of these once they're uploaded)
  local from=#nodes
  QUIETS=0 local s1,w1,l1=watch(scriptSrc,n) QUIET_SKIPS.on=QUIETS
  for i=from+1,#nodes do if nodes[i].Name=="WipePlate" and (nodes[i].Image==sportsId or crowdPics[nodes[i].Image]) then BADGES+=1 end end
  assert(BADGES==2*n,"FCG SPORTS (or the terraces, after half time) at both kick offs of every match: "..BADGES)
  do -- the last match: a tap on the full-time card brings up the paper, another one takes it away
   local pp=assert(named("Paper"),"the paper is there") assert(not pp.Visible,"behind the card")
   CHAT.n=CHAT.every -- a quick chat is due: it comes first, then the paper with the answer in it
   named("TapAway").MouseButton1Click.cb()
   local up=assert(named("Interview"),"the quick chat") assert(not pp.Visible,"the paper waits for it")
   assert(named("Continue").Visible~=false,"CONTINUE works all along")
   t+=1 local said=named("Answer1").Text named("Answer1").MouseButton1Click.cb()
   if alive(up) then named("ChatNo").MouseButton1Click.cb() end
   assert(not alive(up) and not alive(pp),"the chat is over, the old paper is gone")
   pp=assert(named("Paper"),"the new paper") assert(pp.Visible and named("PaperHead").Text:find(said:upper(),1,true),"your answer is the headline")
   local h,g=me.history[1].scored,me.history[1].conceded
   assert(named("PaperScore").Text==h.."-"..g,"the score of this match")
   print("PASS paper after a real match: "..named("PaperHead").Text.." / "..named("PaperGoals").Text)
   pp.MouseButton1Click.cb() assert(not alive(pp),"gone")
  end
  -- (the screen starts on SHORT; FULL is the match as it was)
  local fullSrc,k0=scriptSrc:gsub("result%.shootout or screens%.fullMatches","true",1) assert(k0==1)
  off=(off:gsub("result%.shootout or screens%.fullMatches","true",1))
  local sF=watch(fullSrc,n)
  -- SHORT MATCH: what's left out goes by in no time at all (nothing waits while it's marked as skipped), and plenty is
  do
   local k1,k2 LEFTOUT={n=0}
   local short short,k1=scriptSrc:gsub("(skipping = true%s+smalls %+= 1)","%1 LEFTOUT.n+=1 LEFTOUT.at=os.clock()",1)
   short,k2=short:gsub("if leftOut then skipping = false end","if leftOut then skipping = false assert(LEFTOUT.at==os.clock(),'a left out moment held the match up') end",1)
   assert(k1==1 and k2==1)
   local sS=watch(short,n)
   assert(LEFTOUT.n>=3*n,"left out: "..LEFTOUT.n)
   assert((s1+sS)/2<sF,"SHORT is shorter than FULL: "..(s1+sS)/2 .." v "..sF)
   print(string.format("PASS short match: %.0f s on average, FULL %.0f s (from the team talk to CONTINUE, your shots and saves taken); %.1f moments left out a match",(s1+sS)/2,sF,LEFTOUT.n/n))
  end
  QUIETS=0 local s0,w0=watch(off,n) QUIET_SKIPS.off=QUIETS
  for i=1,math.min(#SEEN,25) do print("SEEN "..SEEN[i]) end
  print("jumps "..JUMPS..", seen "..#SEEN)
  print(string.format("PASS quiet spells: 4 matches with it averaged %.0f s, 4 others without it %.0f s (chance decides each one), %.1f wipes a match, longest on screen %.1f s",s1,s0,w1,l1))
  local shots2,saves2=0,0 for _ in pairs(played.shot) do shots2+=1 end for _ in pairs(played.save) do saves2+=1 end
  print("PASS played by hand: "..shots2.." of your shots, "..saves2.." of your saves, from the first tap to the result")
  print("PASS fouls seen in 3D: "..(FOULS.booking or 0).." for bookings, "..(FOULS.freekick or 0).." for free kicks, "..(FOULS.penalty or 0).." for penalties")
  assert((FOULS.booking or 0)>=1 and not FOULS.broke and not FOULS.noname,"fouls play without a fault: "..tostring(FOULS.broke))
  assert(shots2>=1 and saves2>=1,"your shot and your save played")
  assert(QUIET_SKIPS.off==0 and QUIET_SKIPS.on>=4*n,"quiet minutes skipped: "..QUIET_SKIPS.on..", switched off "..QUIET_SKIPS.off) assert(l1<3,"never up for long: "..l1)
  assert(JUMPS>=40 and #SEEN==0,"every jump is under the colours")
  assert(TWICE==0,"the colours never close twice in a row: "..TWICE)
  assert(FLEW==0,"the second half's first minutes are played, not flown through: "..FLEW)
  -- the server stops answering while the wipe is up: the last thing said is that the match was finished without you
  do
   SAID={} local src,k=scriptSrc:gsub("(local function caption%(([%w_]+)[^\n]*%)\n)","%1\t\ttable.insert(SAID, %2)\n",1) assert(k==1)
   local make,real,wipe,cut=Instance.new,mocks.PlayOn.InvokeServer,nil,false
   Instance.new=function(kind) local o=make(kind) if kind=="CanvasGroup" then wipe=o end return o end
   mocks.PlayOn.InvokeServer=function(...) if wipe and wipe.Name=="QuietWipe" and alive(wipe) then cut=true return nil end return real(...) end
   local show4=assert(load(src.."\nreturn show"))()
   for m=1,15 do
    if cut then break end
    t=t+100 SAID={} show4("MATCH",api.match(a,D.CLUBS[3+m%5].name))
   end
   Instance.new=make mocks.PlayOn.InvokeServer=real
   local left=t while alive(wipe) and t-left<1 do task.wait() end -- (one that was already opening finishes by itself)
   print(string.format("the wipe went %.2f s after the match was cut off",t-left))
   assert(cut,"cut off under the wipe") assert(tostring(SAID[#SAID]):find("finished without you"),"last said: "..tostring(SAID[#SAID])) assert(not alive(wipe),"no wipe left up")
   print("PASS cut off in a quiet spell: the message stays, the wipe goes")
  end
  for i=before+1,#nodes do if not nodes[i].dead then nodes[i]:Destroy() end end -- (these screens are done with)
 end
 -- A NEW PLAYER'S FIRST FIVE MINUTES (Mark 23 Dec): the real start-up on a brand-new save, every button pressed: pack, club,
 -- first match, the pack for it, the next match, the last free pack. Times are the screen's own waits; the taps are guessed.
 do
  local before=#nodes
  local TAP=3 -- seconds a child takes to look and tap (a guess: only a real play test knows)
  local lengths,wins={},0
  -- (the screens as far as NOTICES, then the real start-up)
  local startSrc=assert(whole:match("^(.-)\n%-%- NOTICES: little messages"))
  for game=1,6 do
   local fresh={Name="New"..game,DisplayName="New"..game,UserId=900+game}
   people[900+game]=fresh api.p[fresh]=api.load(fresh)
   local np=api.p[fresh]
   assert(np.packs==1 and np.welcomePacks==2 and np.clubCreated==false,"one pack now, two to come")
   local realMocks=table.clone(mocks)
   mocks.SetTeam={InvokeServer=function(_,f,sl,st) return api.team(fresh,f,sl,st) end}
   mocks.PlayOn={InvokeServer=function(_,c) return api.on(fresh,c) end}
   mocks.TakeShot={InvokeServer=function(_,aim) return api.shot(fresh,aim) end}
   mocks.SecondHalf={InvokeServer=function(_,c) return api.half(fresh,c) end}
   local realAct,realTeam=remotes.ClubAction,remotes.SetTeam
   remotes.ClubAction={InvokeServer=function(_,k,val) return api.act(fresh,k,val) end} remotes.SetTeam=mocks.SetTeam
   mocks.OpenPack={InvokeServer=function(_,k,w) return api.pack(fresh,k,w) end}
   mocks.PlayMatch={InvokeServer=function(_,c,m) return api.match(fresh,c,m) end}
   mocks.GetState={InvokeServer=function() return api.state(fresh) end}
   local began=t
   local show5,cur=assert(load(startSrc..assert(whole:match("(\nrefreshHeader%(%)\ntask%.spawn%(function%(%)\n\t%-%- the server may still be loading.-)\n%-%- count down to the next free pack"))
    .."\nreturn show,function() return currentScreen,locked end"))()
   for _=1,40 do if cur()=="WELCOME" then break end task.wait(.1) end
   assert(cur()=="WELCOME","a new player starts on the pack: "..tostring(cur()))
   task.wait(TAP) named(game%2==0 and "WelcomeTap" or "OpenPack").Activated.cb()
   assert(cur()=="OPENING" and np.packs==0,"the pack is open")
   local packAt=t-began
   assert(not named("OpenAnother") and not named("PackDone") and not named("SellDuplicates"),"one way on")
   local ov=np.team local put=named("PutInTeam")
   if put then task.wait(TAP) put.Activated.cb() assert(named("IntoTeamText").Text:find("IN YOUR TEAM"),"in the team") end
   task.wait(TAP) named("PackNext").Activated.cb()
   assert(cur()=="NEWCLUB","then the club")
   assert(named("WizardNameInput").Text==np.clubName,"the name is filled in")
   if game==1 then named("WizardKits").Activated.cb() end -- the next eight ready-made kits
   task.wait(TAP) named("KitPick"..(game+2)).Activated.cb()
   if game==2 then -- the full kit page and back: nothing lost
    named("WizardIdea").Activated.cb() local typed=named("WizardNameInput").Text
    named("WizardMore").Activated.cb() named("WizardTrim").Activated.cb() named("KitColour_17").Activated.cb()
    assert(not named("KitColour_13"),"a new club is never shown a shop colour")
    named("WizardPattern").Activated.cb() named("KitPatternsNext").Activated.cb() named("WizardBack").Activated.cb()
    assert(named("WizardNameInput").Text==typed and typed~=np.clubName,"the name is kept: "..typed)
   end
   -- the first match, with your shots and saves left to the clock (the slowest way)
   local kicked,first
   local real=mocks.PlayMatch.InvokeServer
   -- straight to it (31 Dec): no walk-out, the outside of the ground gone as after one, everybody on the pitch
   local start0,ways=modules.MatchDay.start,{}
   local function outside(a1,b1) local n=0 for i=a1,b1 do local o=nodes[i] if not o.dead and modules.MatchDay.OUTSIDE[o.Name] and o.Parent and o.Parent.Name=="Stadium" and not o.Parent.dead then n+=1 end end return n end -- (this ground's own pieces)
   modules.MatchDay.start=function(...) local a1=#nodes+1 local man=start0(...) local b1=#nodes
    local ready,enter=assert(man.ready),man.enter
    assert(named("FullTimePack") and named("Played"),"pack progress present before kick off")
    man.enter=function(...) table.insert(ways,"enter") return enter(...) end
    man.ready=function(...) local t0,had=t,outside(a1,b1) ready(...) -- (it's called in a pcall: written down here, looked at below)
     local lost=0
     for _,a2 in ipairs(man._actors or {}) do if a2.line~="BENCH" and a2.line~="REF" and a2.kick and (a2.p-a2.kick).Magnitude>=1 then lost+=1 end end
     table.insert(ways,string.format("ready, waited %d, outside pieces %s, off their spots %d",t-t0,had==0 and "skipped" or had.." then "..outside(a1,b1),lost)) end
    return man end
   mocks.PlayMatch.InvokeServer=function(self,...) local r=real(self,...) kicked=t first=first or r return r end
   task.wait(TAP) named("WizardNext").Activated.cb()
   if game==2 then -- Roblox turns the name down: said on the screen, the name still there, and no minute's wait for the next try
    assert(not kicked and cur()=="NEWCLUB" and named("WizardMessage").Text:find("didn't allow"),"why it was refused")
    api.text({FilterStringAsync=function(_,s2) return {GetNonChatStringForBroadcastAsync=function() return s2 end} end})
    task.wait(TAP) named("WizardNext").Activated.cb()
   end
   assert(np.clubCreated and np.me.picked and np.me.role=="ST","the club is made, you're up front: "..tostring(np.clubCreated).." "..tostring(np.me.role).." "..tostring(named("WizardMessage") and named("WizardMessage").Text))
   if game==1 then assert(np.style.kits.home.shirt==D.STARTER_KITS[11][1] and np.style.kits.home.pattern==D.STARTER_KITS[11][4],"a kit from the second page") end
   if game==2 then assert(np.style.kits.home.shirt==4 and np.style.kits.home.trim==17,"his own trim colour: "..np.style.kits.home.trim) end
   if game==2 then assert(np.nameText==np.clubName and np.clubName~="New2 FC","your own name: "..np.clubName) end
   assert(kicked and first.first and first.matchLabel and not first.friendly,"straight into the first league match")
   modules.MatchDay.start=start0 assert(table.concat(ways," ")=="ready, waited 0, outside pieces skipped, off their spots 0","straight to the kick off: "..table.concat(ways," "))
   assert(not named("FullTimePack"),"progress cleared for full time")
   assert(np.record.played==1 and named("Clock").Text:find("FULL TIME"),"played to the end")
   assert(not named("TeamTalk") and not named("CoinToss"),"no team talk, no toss")
   table.insert(lengths,{pack=packAt,kick=kicked-began,match=t-kicked})
   if np.record.won==1 then wins+=1 end
   assert(np.packs==1 and np.welcomePacks==1 and named("Continue").Text=="OPEN YOUR PACK","a pack for the first match")
   named("Continue").MouseButton1Click.cb()
   assert(cur()=="OPENING" and np.packs==0 and named("PackClub") and named("PackNext"))
   local improve=named("PutInTeam")
   if improve then
    improve.Activated.cb()
    assert(named("IntoTeamText").Text:find("IN YOUR TEAM"),"apply upgrades before the second match")
   end
   -- Try both exits. A direct request uses the normal fixture and cooldown, never a friendly.
   local r2
   mocks.PlayMatch.InvokeServer=function(self,...) r2=real(self,...) return r2 end
   if game%2==0 then
    named("PackClub").Activated.cb()
    assert(cur()=="CLUB" and named("PlayNextFixture"),"optional club management")
    t+=50 named("PlayNextFixture").Activated.cb()
   else
    np.lastMatch=t
    named("PackNext").Activated.cb()
    assert(cur()=="OPENING" and r2.tooSoon and not np.live,"cooldown preserves the reward screen")
    t+=50 named("PackNext").Activated.cb()
   end
   assert(r2 and r2.events and not r2.first and not r2.friendly and r2.packAtFullTime,"normal next fixture with last welcome pack")
   assert(np.record.played==2 and np.packs==1 and np.welcomePacks==0 and named("Continue").Text=="OPEN YOUR PACK","and the last one")
   api.save(fresh,np,true) local back=api.load(fresh)
   assert(back.packs==1 and back.welcomePacks==0 and back.clubCreated,"remembered after leaving")
   named("Continue").MouseButton1Click.cb()
   t=t+30 api.match(fresh,nil,"next") for _=1,60 do local q=api.p[fresh].live if not q then break end if q.m.pending then api.shot(fresh,nil) elseif q.m.minute==45 and not q.secondHalf then api.half(fresh,{}) else api.on(fresh) end end
   assert(np.record.played==3 and np.packs==0,"no more after that: "..np.record.played.." "..np.packs)
   for k in pairs(mocks) do mocks[k]=nil end for k,v2 in pairs(realMocks) do mocks[k]=v2 end remotes.ClubAction,remotes.SetTeam=realAct,realTeam
  end
  local pk,ko,ma,long=0,0,0,0 for _,l in ipairs(lengths) do pk+=l.pack/#lengths ko+=l.kick/#lengths ma+=l.match/#lengths long=math.max(long,l.kick+l.match) end
  print(string.format("PASS first five minutes: pack opened and seen at %.0f s, kick off %.0f s, first match %.0f s (longest full time %.0f s), won %d of 6 (every tap guessed at %d s, nobody shooting)",pk,ko,ma,long,wins,TAP))
  for i=before+1,#nodes do if not nodes[i].dead then nodes[i]:Destroy() end end
  -- the two new screens on the computer and three phone boards: everything inside, nothing on top of anything else
  local draw=assert(load(startSrc.."\nreturn function(phone,w,h,which,st,scale) manager.clubCreated=true content:ClearAllChildren() applyState(st) PHONE=phone fit.Scale=scale CW,CH=w,h currentScreen=which screens[which]() return content end"))()
  for _,bd in ipairs({{false,1280,610,1},{true,760,330,.75},{true,844,330,.85},{true,900,354,1}}) do
   for _,which in ipairs({"WELCOME","NEWCLUB"}) do
    local from=#nodes draw(bd[1],bd[2],bd[3],which,api.state(a),bd[4])
    local rects={}
    local want=which=="WELCOME" and {WelcomeTitle=1,WelcomeLine=1,WelcomeTap=1,OpenPack=1} or {WizardMessage=1,WizardPreview=1,WizardNameInput=1,WizardIdea=1,WizardMore=1,WizardKits=1,WizardNext=1}
    for i=1,8 do if which=="NEWCLUB" then want["KitPick"..i]=1 end end
    for i=from+1,#nodes do local o=nodes[i] if want[o.Name] and not o.dead then
     want[o.Name]=nil
     local x,y,w,h=o.Position.X.Offset,o.Position.Y.Offset,o.Size.X.Offset,o.Size.Y.Offset
     assert(x>=0 and y>=0 and x+w<=bd[2] and y+h<=bd[3],o.Name.." inside "..bd[2].."x"..bd[3])
     if o.kind=="TextButton" or o.kind=="TextBox" then assert(w>=44 and h>=44,o.Name.." big enough for a thumb: "..w.."x"..h) end
     for _,q in ipairs(rects) do assert(x+w<=q[1] or q[3]<=x or y+h<=q[2] or q[4]<=y,o.Name.." over "..q[5].." at "..bd[2].."x"..bd[3]) end
     table.insert(rects,{x,y,x+w,y+h,o.Name})
    end end
    assert(next(want)==nil,which.." has its "..tostring(next(want)))
   end
  end
  print("PASS first screens: WELCOME and YOUR CLUB fit the computer and three phone boards, every button a thumb can hit")
  for i=before+1,#nodes do if not nodes[i].dead then nodes[i]:Destroy() end end
 end
 -- PACKS: five pack levels in a row now (CLASSIC PACK, 21 Dec), each column inside the screen, none overlapping
 show2("PACKS")
 local cols={}
 for _,id in ipairs({"normal","silver","gold","legend","classic"}) do
  local c=named("Pack_"..id)
  assert(c,"column "..id)
  table.insert(cols,c)
 end
 for i,c in ipairs(cols) do
  local x,w=c.Position.X.Offset,c.Size.X.Offset
  assert(x>=0 and x+w<=1280 and w>=120,"column "..i.." inside ("..x.."+"..w..")")
  if i>1 then assert(x>=cols[i-1].Position.X.Offset+cols[i-1].Size.X.Offset,"columns "..(i-1).." and "..i.." overlap") end
 end
 assert(named("BuyClassic") or named("NotSold"),"classic BUY (or not sold)")
 assert((named("OpenClassic") or named("BuyClassic") or named("NotSold")) and named("ClassicOdds"),"classic OPEN (only if you have one) or BUY, and ODDS")
 local about
 for i=#nodes,1,-1 do local o=nodes[i] if o.Name=="PackAbout" and alive(o) and o.Text:find("CLASSIC") then about=o end end
 assert(about,"the classic column says what's in it")
 show2("ODDS","PACKS","classic")
 local pro=named("OddsPromise")
 assert(pro and pro.Text:find("CLASSIC PROMISE") and pro.Text:find("40"),"classic odds promise: "..tostring(pro and pro.Text))
 -- (27 Dec) MATCHDAY and SILVER go by your team: the screen says so, with the level the server sent
 for _,id in ipairs({"normal","silver"}) do
  show2("ODDS","PACKS",id)
  local intro,near,rowsShown=named("OddsIntro"),nil,D.tierOdds(id,0,api.state(a).packLevel)
  for i=#nodes,1,-1 do local o=nodes[i] if not near and alive(o) and type(o.Text)=="string" and o.Text:find("NEAR YOUR TEAM",1,true) then near=o.Text end end
  local want for _,r in ipairs(rowsShown) do if r.kind=="NEAR" then want=r.name end end
  assert(intro.Text:find("your team ("..api.state(a).packLevel.." now)",1,true),id.." odds say your team's level: "..intro.Text)
  assert(near==want,id.." odds are yours: "..tostring(near).." / "..tostring(want))
 end
 print("PASS PACKS: five columns side by side, CLASSIC PACK buttons, classic odds promise")
 print("PASS tactics style + pick + warnings, album pages + gold, sell all spares, full match screen ("..final..", about "..math.floor(took).." seconds at NORMAL speed with nobody pressing)")

 -- HALF-TIME COACH: the picture comes first (pitch zones, style triangle, tips), inside the panel,
 -- nothing overlapping; tapping the BEST style picks it; MAKE SUBS -> the lists, <- COACH back
 local function coachCheck(label,panel,result)
  local c=result.coach
  assert(c and #c.zones==3 and #c.tips>=1,"the server sent a coach table")
  local board=named("CoachBoard")
  assert(board and board.Parent==panel,label..": coach board on the half-time panel")
  local W,H=panel.Size.X.Offset,panel.Size.Y.Offset
  local function abs(o) local x,y=0,0 while o and o~=panel do x=x+o.Position.X.Offset y=y+o.Position.Y.Offset o=o.Parent end return x,y end
  local n=0
  for _,o in ipairs(panel:GetDescendants()) do
   if o.Position and o.Size and o.Size.X then
    local x,y=abs(o)
    n=n+1
    assert(x>=-0.5 and y>=-0.5 and x+o.Size.X.Offset<=W+0.5 and y+o.Size.Y.Offset<=H+0.5,label..": "..tostring(o.Name or o.kind).." inside the panel ("..x..","..y.." "..o.Size.X.Offset.."x"..o.Size.Y.Offset.." in "..W.."x"..H..")")
   end
  end
  local parts={"CoachPitch","CoachATTACK","CoachNEUTRAL","CoachDEFEND","Tip1","HTSubs","CoachHead","HTATTACK","HTNEUTRAL","HTDEFEND"}
  if #c.tips>1 then parts[#parts+1]="Tip2" end
  local boxes={}
  for _,name in ipairs(parts) do
   local o=assert(named(name),label..": "..name)
   local x,y=abs(o)
   boxes[#boxes+1]={name,x,y,x+o.Size.X.Offset,y+o.Size.Y.Offset}
  end
  for i=1,#boxes do for j=i+1,#boxes do
   local A,B=boxes[i],boxes[j]
   assert(A[4]<=B[2] or B[4]<=A[2] or A[5]<=B[3] or B[5]<=A[3],label..": "..A[1].." and "..B[1].." overlap")
  end end
  for i,key in ipairs({"DEF","MID","ATT"}) do
   local z=assert(named("Zone"..key),label..": zone "..key)
   assert(z:GetAttribute("Verdict")==c.zones[i].verdict,label..": zone "..key.." colour = the server's verdict")
  end
  assert(named("CoachSTYLE") == nil)
  local bestB=named("Coach"..c.best)
  assert(bestB:GetAttribute("Tags"):find("BEST"),label..": BEST on "..c.best)
  assert(named("Coach"..c.them):GetAttribute("Tags"):find("THEM"),label..": THEM on "..c.them)
  bestB.MouseButton1Click.cb()
  assert(named("Coach"..c.best):GetAttribute("Tags"):find("YOU"),label..": tapping BEST makes it YOU")
  assert(named("HT"..c.best).BackgroundColor3~=nil)
  named("HTSubs").MouseButton1Click.cb()
  assert(named("Off11"),label..": MAKE SUBS shows the team") assert(named("HTCoach"),label..": <- COACH button") assert(not named("CoachBoard"),label..": coach board gone")
  named("HTCoach").MouseButton1Click.cb()
  assert(named("CoachBoard") and not named("Off11"),label..": COACH goes back")
  named("HTSubs").MouseButton1Click.cb()
  return n
 end

 -- half time: press DEFEND, take off the number 11 and bring on the first sub, then SECOND HALF
 me.fitness={}
 t=t+100
 local first=toHalf(a,D.CLUBS[3].name)
 assert(first.halfTime and #first.bench>0 and first.maxSubs==3)
 halfPanel=nil
 local acted=false
 local plainWait=task.wait
 local coachN
 task.wait=function(n)
  if halfPanel and not acted then
   acted=true
   coachN=coachCheck("computer",halfPanel,first)
   named("HTDEFEND").MouseButton1Click.cb()
   named("Off11").MouseButton1Click.cb()
   local on=named("On1")
   on.MouseButton1Click.cb()
   named("Continue").MouseButton1Click.cb()
  end
  return plainWait(n)
 end
 local playedBefore=me.record.played
 show2("MATCH",first)
 task.wait=plainWait
 assert(acted and me.record.played==playedBefore+1)
 local sawSub,sawStyle=nil,nil
 for _,ev in ipairs(lastHalf.events) do
  if ev.kind=="sub" and ev.side=="home" then sawSub=ev.text end
  if ev.kind=="tactic" and ev.side=="home" then sawStyle=ev.text end
 end
 assert(sawSub and sawStyle and lastHalf.styles.home=="DEFEND" and lastHalf.subsUsed==1,"no sub/style")
 -- the sub's legs got used, the man he replaced only played half
 print("PASS half-time talk from the panel: '"..sawStyle.."' / '"..sawSub.."'")
 print("PASS half-time coach on the computer board: "..coachN.." pieces inside the panel, zones, BEST/THEM/YOU, MAKE SUBS and back. Tip: "..first.coach.tips[1].text)
 -- and on a phone board (844 x 390 screen)
 workspace.CurrentCamera.ViewportSize=v(844,390)
 services.GuiService.TopbarInset={Width=0,Min=v(),Max=v()}
 services.GuiService.GetGuiInset=function() return v(0,36) end
 local showPhone=assert(load(scriptSrc.."\n return show"))()
 me.fitness={}
 t=t+100
 local second=toHalf(a,D.CLUBS[4].name)
 assert(second.halfTime and second.coach)
 halfPanel=nil
 acted=false
 task.wait=function(n)
  if halfPanel and not acted then
   acted=true
   coachN=coachCheck("phone",halfPanel,second)
   named("Continue").MouseButton1Click.cb()
  end
  return plainWait(n)
 end
 showPhone("MATCH",second)
 task.wait=plainWait
 workspace.CurrentCamera.ViewportSize=v(1280,720)
 assert(acted,"phone half time reached")
 print("PASS half-time coach on a phone board: "..coachN.." pieces inside the panel ("..halfPanel.Size.X.Offset.."x"..halfPanel.Size.Y.Offset..")")
 -- SIMPLER MENUS ON A PHONE (Mark, 29 Dec): four cards, no tabs, HOME and BACK in the header; every page's BACK goes where it should
 do
  workspace.CurrentCamera.ViewportSize=v(844,390)
  local from=#nodes+1
  local go,scr,where,setState=assert(load(whole:sub(1,assert(whole:find("\ncloseB.MouseButton1Click",1,true))).."\n return show,screens,function() return currentScreen end,applyState"))()
  scr.TOUR=function() end -- (it needs real grounds in the world)
  local st=act(a,"cancel").state st.clubCreated=true setState(st)
  local function has(n) -- (only this book's own buttons)
   for i=#nodes,from,-1 do local o=nodes[i] if o.Name==n and alive(o) and o.Visible~=false then return o end end
  end
  local function press(n) assert(has(n),"no "..n.." on "..tostring(where())) has(n).Activated.cb() end
  local function at(n) assert(where()==n,"on "..tostring(where())..", not "..n) end
  local function noTabs() for _,n in ipairs({"SEASON","PLAY","CUPS","TOUR","GROUND","DESIGN","CELEBS","SCOUT","TROPHIES","OVERVIEW"}) do assert(not has("Tab"..n),"tab "..n.." on "..where()) end end
  go("CLUB") press("MenuPLAY") at("HUB") noTabs() assert(not has("MenuBACK"),"GAME MODES: HOME is enough")
  for _,n in ipairs({"League","Friendly","Cups","MiniGames"}) do assert(has(n),n) end
  assert(not has("SoloShootout") and not has("TourGrounds"),"the small games are inside MINI GAMES")
  press("League") at("SEASON") noTabs()
  press("TableCard") at("LEAGUETABLE") assert(not has("LeagueBack"),"one BACK") press("MenuBACK") at("SEASON")
  press("FixturesCard") press("MenuBACK") at("SEASON")
  press("ScoutCard") at("SCOUT") press("ScoutTabPROSPECTS") press("MenuBACK") at("SEASON") -- (a redraw keeps the way back)
  press("TrophiesCard") press("MenuBACK") at("SEASON") press("MenuBACK") at("HUB")
  press("Friendly") at("PLAY") press("MenuBACK") at("HUB")
  press("MiniGames") at("MINIGAMES") press("TourGrounds") at("TOUR") press("MenuBACK") at("MINIGAMES") press("MenuBACK") at("HUB")
  go("CLUB") press("MenuMYCLUB") at("MYCLUB") noTabs()
  press("ClubTrophies") at("TROPHIES") press("MenuBACK") at("MYCLUB")
  press("ClubScout") at("SCOUT") press("MenuBACK") at("MYCLUB")
  press("ClubInfo") at("OVERVIEW") press("MenuBACK") at("MYCLUB")
  if has("ClubCelebs") then press("ClubCelebs") at("CELEBS") if has("MenuBACK") then assert(not has("BackToStudio"),"one BACK") press("MenuBACK") at("MYCLUB") end end
  go("MYCLUB") press("ClubDesign") at("DESIGN") assert(not has("ApplyDesign"),"nothing to keep yet")
  press("DesignNames") assert(has("RenameClub") and has("RenameGround") and has("WearKit"),"NAMES page") press("MenuBACK") at("DESIGN") assert(has("DesignBadge"),"back to the cards")
  press("DesignGround") local g=assert(has("GroundSection"),"GROUND LOOK page") local changed
  for _,o in ipairs(nodes) do if alive(o) and o.kind=="TextButton" and o.Parent==g and tostring(o.Text):find("PITCH",1,true) then changed=true o.Activated.cb() break end end
  assert(changed and has("GroundSection") and has("ApplyDesign"),"a change keeps you on the page, with APPLY DESIGN there")
  press("MenuBACK") at("DESIGN") assert(has("DesignBadge") and has("ApplyDesign"),"the change isn't lost") press("MenuBACK") at("MYCLUB")
  go("PACKS") assert(has("PackOdds") and has("SilverOdds") and has("ClassicOdds"),"every pack's odds are one tap away") assert(not has("OddsButton"),"no ALL ODDS")
  for _,k in ipairs({{"OpenPack","BuyPack"},{"OpenSilver","BuySilver"},{"OpenGold","BuyGold"},{"OpenLegend","BuyLegend"},{"OpenClassic","BuyClassic"}}) do
   assert(not (has(k[1]) and has(k[2])),"one button on a pack: "..k[1])
  end
  has("SilverOdds").MouseButton1Click.cb() at("ODDS")
  -- SELL and the LOOKS SHOP are easy to find (Mark, 30 Dec)
  go("CLUB") press("MenuCARDS") at("PACKS") press("TabSELL") at("MARKET") assert(has("SellAll"),"SELL opens the spares") assert(has("TabSELL"):GetAttribute("Lit") and not has("TabMARKET"):GetAttribute("Lit"),"SELL lit")
  press("TabMARKET") at("MARKET") assert(not has("SellAll") and has("TabMARKET"):GetAttribute("Lit") and not has("TabSELL"):GetAttribute("Lit"),"MARKET is for buying")
  press("TabSELL") assert(has("SellAll"),"and back to SELL")
  local realLooks=scr.LOOKS scr.LOOKS=function() end go("MYCLUB") press("ClubLooks") at("LOOKS") scr.LOOKS=realLooks
  go("SQUAD")
  go("TOUR") -- (the empty stand-in: nothing of this book's is left for the checks after this one to find)
  workspace.CurrentCamera.ViewportSize=v(1280,720)
  print("PASS phone menus: every card and every BACK pressed, nothing lost")
 end
end

-- Exercise the real Kit Designer callbacks, datastore load and match assembly.
do
 local state=D.style({home=3,away=8,pattern=3,trim=2})
 assert(state.kits.home.shirt==3 and state.kits.away.shirt==8 and state.kits.away.pattern==3)
 local dirty=D.style({kits={home={shirt=math.huge, shorts=0,socks="red",pattern=3.5},away=false,
  keeper={collar=999,sponsor=5,shirt=0/0}}})
 assert(dirty.kits.home.shirt==1 and dirty.kits.home.shorts==6 and dirty.kits.home.socks==1
  and dirty.kits.home.pattern==2 and dirty.kits.keeper.shirt==9 and dirty.kits.keeper.collar==1 and dirty.kits.keeper.sponsor==5)
 local function findAlive(name)
  for _,obj in ipairs(namedAs(name)) do if alive(obj) then return obj end end
 end
 t=t+8
 local start=D.style({home=1,away=5,crest=1})
 show("DESIGN",start)
 pressName("DesignKits")
 local view=assert(findAlive("KitPreview"))
 assert(view.CurrentCamera and findAlive("Club Crest"))
 local function tap(name) assert(findAlive(name),name).Activated.cb() end
 for i=1,#D.kitPalette do assert(findAlive("KitColour_"..i),"a swatch for every colour: "..i) end
 tap("Kit_shirt") tap("KitColour_2") -- home: scarlet
 tap("Kit_pattern") -- pictures of the patterns, eight to a page
 local seen=0
 for _=1,#D.KIT_PATTERN_GROUPS do -- all the way round with the arrow
  for i=1,#D.kitPatterns do if findAlive("KitPatternChoice_"..i) then seen=seen+1 end end
  tap("KitPatternsNext")
 end
 assert(seen==#D.kitPatterns,"every pattern can be picked: "..seen)
 tap("KitPatternChoice_3") -- home: hoops
 press("AWAY")
 tap("Kit_shirt") tap("KitColour_6") -- away: midnight
 press("GOALKEEPER")
 tap("Kit_shirt") tap("KitColour_10") -- goalkeeper: sky blue
 tap("Kit_collar") tap("KitChoice_2") -- goalkeeper: round collar
 tap("Kit_sponsor") tap("KitChoice_2") -- goalkeeper: Pie Time
 assert(findAlive("Sponsor Logo"))
 press("SAVE ALL THREE KITS")
 find("Kits saved.")
 local loaded=api.load(a)
 api.p[a]=loaded
 local styles=loaded.style
 assert(styles.kits.home.shirt==2 and styles.kits.home.pattern==3)
 assert(styles.kits.away.shirt==6 and styles.kits.away.pattern==2)
 assert(styles.kits.keeper.shirt==10 and styles.kits.keeper.collar==2 and styles.kits.keeper.sponsor==2)
 assert(loaded.collection and loaded.team and loaded.ground)
 local invalid=D.style(styles)
 invalid.kits.away.shirt=invalid.kits.home.shirt
 assert(not act(a,"kitStyle",invalid).applied)
 local restored=api.p[a].style
 assert(restored.kits.home.shirt==2 and restored.kits.away.shirt==6)
 -- the server: every free colour saves without the pass, the four star ones still need it
 local hadPasses=api.p[a].passes
 api.p[a].passes={}
 for i=1,#D.kitPalette do
  local try=D.style(restored) try.kits.home.trim=i
  t=t+8 local r=act(a,"kitStyle",try)
  assert((r.applied and true or false)==(i<13 or i>16),D.kitColours[i]..": "..tostring(r.message))
  if r.applied then assert(api.p[a].style.kits.home.trim==i,"saved: "..D.kitColours[i]) end
 end
 api.p[a].passes=hadPasses
 t=t+8 assert(act(a,"kitStyle",restored).applied)
 t=t+8

 -- Move a real collected outfielder into the starting XI through the server,
 -- then use the same squad callbacks the client uses.
 local recruit
 for _,key in ipairs(D.CLUB_KEYS[D.CLUBS[1].name]) do
  if D.BY_KEY[key].player.pos=="DEF" then recruit=key break end
 end
 assert(recruit and D.BY_KEY[recruit].club.name~=loaded.clubName)
 loaded.collection[recruit]={count=1,shiny=0}
 local slots={}
 for i,key in ipairs(loaded.team.slots) do slots[i]=key end
 slots[2]=recruit
 local lineupState=assert(api.team(a,loaded.team.formation,slots))
 local squadShow,squadState=assert(load(scriptSrc.."\n return show,applyState"))()
 squadState(lineupState)
 squadShow("SQUAD")
 assert(findAlive("SquadPlayer_"..recruit)).MouseButton1Click.cb()
 local function expectJersey(c,target)
  local preview -- the newest one: earlier screens (the match screens) can leave their own cards about
  for i=#nodes,1,-1 do local o=nodes[i] if o.Name==(target or "SquadKitPreview") and alive(o) then preview=o break end end
  assert(preview)
  local function within(obj)
   while obj do if obj==preview then return true end obj=obj.Parent end
  end
  for _,model in ipairs(nodes) do if model.Name=="CardPlayer" and within(model) then
   for _,part in ipairs(nodes) do if part.Parent==model and part.Name=="Jersey" then
    assert(part.Color.R==c[1] and part.Color.G==c[2] and part.Color.B==c[3],string.format("jersey %s,%s,%s want %s,%s,%s",tostring(part.Color.R),tostring(part.Color.G),tostring(part.Color.B),c[1],c[2],c[3]))
    return
   end end
  end end
  error("Missing squad jersey")
 end
 expectJersey(D.kitPalette[2])
 assert(findAlive("ShowOriginalSticker")).Activated.cb()
 expectJersey(D.kitPalette[2],"Card") -- team-kits (Mark, 19 Dec): a man in your eleven wears your kit on his sticker here too
 assert(findAlive("ShowClubKit")).Activated.cb()
 expectJersey(D.kitPalette[2])
 assert(findAlive("ShirtNumberInput")).Text="27"
 t=t+1
 assert(findAlive("SaveShirtNumber")).Activated.cb()
 find("Shirt number saved.")
 local reload=api.load(a)
 assert(reload.team.slots[2]==recruit and reload.shirtNumbers[recruit]==27)
 api.p[a]=reload
 assert(not act(a,"shirtNumber",{key=slots[1],number=27}).applied)
 assert(not act(a,"shirtNumber",{key=slots[1],number=100}).applied)
 assert(act(a,"shirtNumber",{key=slots[1],number=1}).applied)
 squadState(assert(api.team(a,reload.team.formation,slots)))
 squadShow("SQUAD")
 assert(findAlive("SquadPlayer_"..slots[1])).MouseButton1Click.cb()
 expectJersey(D.kitPalette[10])
 assert(#D.shirtNumberRects(27)>0 and #D.shirtNumberRects(101)==0)
 for _,club in ipairs(D.CLUBS) do
  local _,other,_,otherKeeper=D.matchStrips(styles,club,true)
  assert(other.shirt and otherKeeper.shirt and other.pattern==club.kit.pattern)
 end
 local alt={shirt={255,255,255},shorts={22,33,44},trim={3,7,9},pattern="hoops"}
 local _,chosen=D.matchStrips(styles,{kit=D.strip(styles,"home"),awayKit=alt},true)
 assert(chosen==alt)

 t=t+100
 local home=assert(api.match(a,D.CLUBS[5].name))
 local defender=api.myTeam(api.p[b])
 local _,away=api.playAndPay(a,api.p[a],defender,false)
 local function same(a,b) return a[1]==b[1] and a[2]==b[2] and a[3]==b[3] end
 assert(same(home.homeKit.shirt,D.kitPalette[2]) and same(away.homeKit.shirt,D.kitPalette[6]))
 assert(same(home.homeKeeperKit.shirt,D.kitPalette[10]) and same(away.homeKeeperKit.shirt,D.kitPalette[10]))
 assert(away.awayKeeperKit and away.awayCrest and home.homeCrest)
 local previous=Instance.new
 Instance.new=new
 for _,match in ipairs({home,away}) do
  local first=#parts
  local parent=new()
  local scene=md.start(parent,match,{})
  scene.enter()
  local found={starters=0,bench=0,recruit=0,number=0}
  local bySide={{},{}}
  for i=first+1,#parts do
   local part=parts[i]
   if part.KitSide and part.ShirtNumber then
    local side=part.KitSide==1 and 1 or 2
    local keeper=part.KitRole=="GK"
    local expected=side==1 and (keeper and match.homeKeeperKit or match.homeKit)
     or (keeper and match.awayKeeperKit or match.awayKit)
    assert(same({part.Color.R,part.Color.G,part.Color.B},expected.shirt))
    assert(not bySide[side][part.ShirtNumber])
    bySide[side][part.ShirtNumber]=true
    found.starters=found.starters+1
    -- card men (MatchDay.CARD_MEN) call the shirt part "Jersey", so find the recruit by the number he was given
    if side==1 and match==home and part.ShirtNumber==27 then found.recruit=found.recruit+1 end
   elseif part.KitRole=="BENCH" then
    local kit=part.KitSide==1 and match.homeKit or match.awayKit
    assert(same({part.Color.R,part.Color.G,part.Color.B},kit.shirt))
    found.bench=found.bench+1
   end
   if part.Name=="Shirt Number" then found.number=found.number+1 assert(part.CFrame) end
  end
  assert(found.starters==22 and found.recruit==(match==home and 1 or 0) and found.bench==6 and found.number>22)

 end
 Instance.new=previous
 print("PASS Kit Designer and Squad callbacks, 3/3 kits reloaded, 51 opponent kit choices, 44 starter shirts and unique numbers across 2 matches, 12 subs, original sticker unchanged")
end

do
 local visitor,host=api.p[a],api.p[b]
 local start=host.ground.stands
 host.coins=10000
 local oldCoins=host.coins
 local capacities={}
 for level=start+1,4 do
  local state=assert(api.buy(b,"stands"))
  assert(state.ground.stands==level and state.groundCapacity==B.capacity(level))
  assert(host.coins<oldCoins)
  oldCoins=host.coins
  capacities[#capacities+1]=state.groundCapacity
  if level<4 then assert(state.upgrades[1].nextCapacity==B.capacity(level+1)) end
 end
 host.style=D.style({place=5,suffix=2,home=7,away=4,trim=5})
 visitor.ground.stands=0
 local home
 function api.challengeEvent:FireClient(who,result) assert(who==a) home=result end
 t=t+100
 api.challenge(a,b)
 assert(home and home.challenge and home.stadium.levels.stands==4 and home.state.ground.stands==0)
 assert(home.stadium.clubName==host.clubName and home.stadium.venue=="Meadow Road")
 local make=Instance.new
 Instance.new=new
 local begin=#all
 local scene=md.start(new(),home,{})
 scene.enter()
 local stadium=nil
 for i=begin+1,#all do if all[i].Name=="Stadium" then stadium=all[i] end end
 Instance.new=make
 assert(stadium and stadium.Capacity==B.capacity(4) and stadium.VenueName=="Meadow Road")
 print("PASS upgrade purchase and native challenge callback in mock; match uses host venue and capacity, not the visitor's ground")
end
