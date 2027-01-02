-- SESSION LOCK: leave one server and join another straight away. Two copies of the real StickerServer
-- (different JobIds) share one in-memory store; joins go through the real onJoin.
math.clamp=function(n,a,b)return math.min(b,math.max(a,n))end
local t=0
os.clock=function()return t end
local T=1797206400
os.time=function()return T+math.floor(t) end
local mt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,R=x or 0,G=y or 0,B=z or 0},mt)end
mt.__add=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__sub=function(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__index=function(a,k) if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
mt.__mul=function(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local function cf(x,y,z)if type(x)=='table' then return x end;return v(x,y,z)end
Vector3={new=v};Color3={fromRGB=v,new=v,fromHSV=function()return v(23,64,90) end}
CFrame={new=cf,Angles=function()return v()end,lookAt=function(a)return a end}
Vector2={new=v}
UDim2={new=v,fromScale=v,fromOffset=v}
Enum=setmetatable({},{__index=function()return {}end})
local function new()
 return setmetatable({SetAttribute=function()end,GetAttribute=function()end,Destroy=function()end,WaitForChild=function(_,k)return k end,
  FireClient=function()end,Connect=function()end,GetChildren=function()return {} end},{__index=function(p,k)if k=="Position"then return rawget(p,"CFrame") end end})
end
Instance={new=new}
local D=dofile('FootballData.lua')
local modules={BadgeDesigner=dofile("BadgeDesigner.lua"),FootballData=D,Season=dofile('Season.lua'),MatchEngine=dofile('MatchEngine.lua'),ClubCrests=dofile('ClubCrests.lua'),Supporters=dofile('Supporters.lua'),GroundArt=dofile('GroundArt.lua')}
local stadium=new();function stadium:Clone()return new()end
function require(k)return assert(modules[k],tostring(k))end
local players={PlayerRemoving=new(),GetPlayerByUserId=function()end,GetHumanoidDescriptionFromUserId=function() error("no avatar") end}
local function copy(x) if type(x)~="table" then return x end local o={} for k,y in pairs(x) do o[k]=copy(y) end return o end
local data={}
local store={GetAsync=function(_,k)return copy(data[k]) end,
 UpdateAsync=function(_,k,fn) local n=fn(copy(data[k])) if n==nil then return nil end data[k]=copy(n) return copy(n) end}
local nonce=0
local onWait -- runs once, the first time a server waits: "meanwhile, the old server..."
task={wait=function(n) t+=n or 0.03 local f=onWait if f then onWait=nil f() end return n or 0.03 end,delay=function() end,spawn=function(f,...) f(...) end}
warn=function() end
local storage=new()
function storage:FindFirstChild(k) return modules[k] and k or nil end
local services={HttpService={GenerateGUID=function() nonce+=1 return tostring(nonce) end},Players=players,
 DataStoreService={GetDataStore=function()return store end},ReplicatedStorage=storage}
game={GetService=function(_,k)return services[k] end}
modules[stadium]=dofile('StadiumBuilder.lua')
modules.GroundPreview=modules[stadium]
script={Parent={WaitForChild=function(_,k)if k=='StadiumBuilder'then return stadium end return k end}}
workspace={SetAttribute=function()end,GetAttribute=function()end}
local src=io.open('StickerServer.lua'):read('*a')
local head=src:match('^(.-)%-%- JOINING AND LEAVING')
local join=assert(src:match('\n(local function onJoin%(player%).-\nend)\n'),"onJoin found")
local function server(job)
 game={JobId=job,GetService=function(_,k)return services[k] end}
 return assert(load(head..'\nlocal function checkShop() end local function claimPlot() end local function watchKit() end local function claimStreak() end local function achieve() return 0 end local function readSkin() end\nComp=nil Trade={}\n'
  ..join..'\nreturn {join=onJoin,save=saveProfile,p=profiles,visit=SESSION.stampVisit,claim=ClubAction.OnServerInvoke,notice=NoticeEvent}'))()
end
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local function leave(s,pl) local p=s.p[pl] s.p[pl]=nil s.save(pl,p,true,true) end
local function kid(id) return {Name="Kid"..id,DisplayName="Kid"..id,UserId=id,Parent=true} end

for _,case in ipairs({{"a new player",false,10},{"an old save",true,10},{"after an autosave",true,40}}) do
 local name,old,stay=case[1],case[2],case[3]
 local id=100+checks
 if old then local s,k=server("seed"..id),kid(id) s.join(k) leave(s,k) t+=300 end
 local a,b,ka,kb=server("A"..id),server("B"..id),kid(id),kid(id)
 a.join(ka)
 t+=stay
 if stay>=30 then a.save(ka,a.p[ka],true) t+=5 end -- the 30 s autosave
 a.p[ka].coins=777 a.p[ka].dirty=true
 -- he's in the new server before the old one has done its leave-save
 local left=false
 local function go() if not left then left=true leave(a,ka) end end
 onWait=go
 b.join(kb)
 onWait=nil
 go()
 ok(b.p[kb].coins==777,name..": the new server has what he'd just earned (has "..tostring(b.p[kb].coins)..")")
 b.p[kb].coins=888
 ok(b.save(kb,b.p[kb],true)==true and b.p[kb].canSave,name..": the new session still saves")
 leave(b,kb)
 local c,kc=server("C"..id),kid(id)
 c.join(kc)
 ok(c.p[kc].coins==888,name..": and it's there next time")
 leave(c,kc)
end
do -- a save still on its way when he leaves: it goes in, but the save isn't locked again
 local s,k=server("late"),kid(900) s.join(k)
 local p=s.p[k] leave(s,k)
 ok(data["player_900"].lock==nil,"left: no lock")
 p.coins=4321 p.dirty=true
 ok(s.save(k,p,true)==true and data["player_900"].coins==4321 and data["player_900"].lock==nil,"a late save goes in and doesn't lock it")
end
do -- a rival with a very long name in another alphabet: never cut in the middle of a letter (that can't be saved)
 local long=string.rep("\227\129\130",20)
 data["player_900"].derbies={["5"]={w=1,name=long},["6"]={w=1,name="\227\129"}}
 local s,k=server("name"),kid(900) s.join(k)
 local d=s.p[k].derbies
 ok(utf8.len(d["5"].name)==13 and d["6"].name=="?","a long name is cut between letters")
end
-- A shop visit comes from TownArt on the server. The client can only submit a choice.
do
 task.defer=task.spawn
 local s,k=server("trail"),kid(970)
 s.join(k)
 local p=s.p[k]
 local coins,packs=p.coins,p.packs
 local day=math.floor(os.time()/86400)
 local function claim(choice,d)
  t+=1
  return s.claim(k,"stampPrize",{day=d or day,choice=choice,amount=99999})
 end
 ok(not claim("coins").applied and not s.visit(k),"no prize before completion")
 local offer
 function s.notice:FireClient(player,msg,info) offer=info end
 ok(s.visit(k,"All 8 stamps!") and offer.stampDay==day and offer.coins==100,"choice matches payout")
 ok(not claim("both").applied and p.stampReady==day,"invalid choice does not consume the prize")
 leave(s,k)
 s,k=server("return"),kid(970)
 s.join(k) p=s.p[k]
 ok(s.visit(k),"reopen unclaimed prize after rejoining")
 ok(claim("coins").applied and p.coins==coins+100 and p.packs==packs,"coin option only")
 ok(not claim("pack").applied and p.packs==packs,"second button pays nothing")
 ok(data.player_970.stampPaid==day and not data.player_970.stampReady and data.player_970.coins==coins+100,"balance and daily claim in same write")
 leave(s,k)
 s,k=server("another"),kid(970)
 s.join(k) p=s.p[k]
 s.visit(k,"Another lap")
 ok(not claim("pack").applied and p.coins==coins+100 and p.packs==packs,"no repeat payout after rejoin")
 t+=86400
 ok(not s.visit(k) and not claim("pack",day+1).applied,"new day needs another lap")
 s.visit(k,"All 8 stamps!")
 ok(not claim("coins",day).applied,"yesterday's card cannot claim today's prize")
 ok(claim("pack",day+1).applied and p.coins==coins+100 and p.packs==packs+1,"pack option only")
 ok(data.player_970.packs==packs+1 and data.player_970.stampPaid==day+1,"pack persisted")
 t+=86400 s.visit(k,"All 8 stamps!") t+=86400
 ok(not s.visit(k) and not claim("coins",day+3).applied,"unclaimed offer expires")
 s.visit(k,"All 8 stamps!")
 p.canSave=false
 ok(not claim("pack",day+3).applied and p.packs==packs+1,"no repeatable payouts while saving is off")
end


-- Run the client's actual two choice callbacks with a stand-in for the shared cup/duel card.
do
 local src=io.open("StickerBook.lua"):read("*a")
 local callback=assert(src:match("NoticeEvent%.OnClientEvent:Connect%((function%(message,offer%).-\nend)%)"))
 local ui,buttons,requests,notices,focus={},{},{},{},{}
 function ui.askCard(name,title,body,left,right,timeout,onLeft,onRight)
  ok(name=="StampPrize" and left=="100 COINS" and right=="1 MATCHDAY PACK","both reward labels")
  ui.card={FindFirstChild=function(_,id) return buttons[id] end}
  buttons.Yes={pick=onLeft} buttons.No={pick=onRight}
 end
 local remote={InvokeServer=function(_,action,value)
  table.insert(requests,{action=action,day=value.day,choice=value.choice})
  return {message="Claimed"}
 end}
 local device={GetService=function() return {GetLastInputType=function() return {Name="Gamepad1"} end} end}
local under={Name="Notice",Destroy=function(o) o.gone=true end}
 local show=assert(load("local screens,remotes,game,task,notice,GuiService,locked,noticeGui=... return "..callback))(
  {duel=ui},{ClubAction=remote},device,{defer=function(f) f() end},function(m) table.insert(notices,m) end,focus,false,{GetChildren=function() return {under} end})
 show("Hello")
 ok(notices[1]=="Hello" and not ui.card,"regular notices unchanged")
 local offer={stampDay=5,coins=100}
 show("All eight",offer)
 ok(under.gone,"no messages left under the card")
 ok(focus.SelectedObject==buttons.Yes and buttons.Yes.NextSelectionRight==buttons.No and buttons.No.NextSelectionLeft==buttons.Yes,"gamepad choice")
 show("All eight",offer)
 ok(#requests==0 and #notices==2,"busy card does not auto-claim")
 buttons.Yes.pick()
 ok(#requests==1 and requests[1].action=="stampPrize" and requests[1].day==5 and requests[1].choice=="coins","left requests coins")
 ui.card=nil
 show("All eight",offer)
 buttons.No.pick()
 ok(#requests==2 and requests[2].choice=="pack" and notices[#notices]=="Claimed","right requests pack")
end
-- The messages down the side (Mark, 2 Jan: too big for a phone): small, never on top of each other, and the stamp race keeps to one.
do
 local src=io.open("StickerBook.lua"):read("*a")
 local body=assert(src:match("\n(local function notice%(message%).-\nend)\n"))
 for _,phone in ipairs({true,false}) do
  local kids={} local gui={AbsoluteSize={X=phone and 844 or 1920,Y=phone and 390 or 1080},GetChildren=function() return table.clone(kids) end}
  local function frame(name) local o={at={}} function o:SetAttribute(k,v) self.at[k]=v end function o:GetAttribute(k) return self.at[k] end function o:Destroy() local i=table.find(kids,self) if i then table.remove(kids,i) end end
   o.Name=name return setmetatable(o,{__newindex=function(t,k,v) rawset(t,k,v) if k=="Parent" and v==gui then table.insert(kids,t) end end}) end
  local function text(f,m,x,y,w,h) f.words=m f.inside=x>=0 and y>=0 and x+w<=f.Size[1] and y+h<=f.Size[2] return frame("t") end
  local say=assert(load("local noticeGui,PHONE,Instance,Vector2,UDim2,THEME,Enum,corner,text,screens,task=... "..body.." return notice"))(gui,phone,{new=function() return frame("new") end},
   {new=function(...) return {...} end},{new=function(...) return {...} end,fromOffset=function(...) return {...} end},{},{Font={}},function() end,text,{noticeArt=function() end},{delay=function() end})
  local pressed={} local function btn(_,s,x,y,w,h) table.insert(pressed,{x,y,w,h}) return {GetChildren=function() return {} end,MouseButton1Click={Connect=function() end}} end
  local body2=assert(src:match("\n(local function actionNotice%(.-\nend)\n"))
  local ask=assert(load("local noticeGui,PHONE,Instance,Vector2,UDim2,THEME,Enum,corner,text,screens,task,btn=... "..body2.." return actionNotice"))(gui,phone,{new=function() return frame("new") end},
   {new=function(...) return {...} end},{new=function(...) return {...} end,fromOffset=function(...) return {...} end},{},{Font={}},function() end,text,{noticeArt=function() end},{delay=function() end},btn)
  local function clear() for i,a in ipairs(kids) do local y,h=a.Position[4],a.Size[2] ok(a.Name=="ActionNotice" or a.inside,"words inside it") ok(y>=0 and y+h<=gui.AbsoluteSize.Y,"on the screen")
   for j=i+1,#kids do local b=kids[j] ok(y+h<=b.Position[4] or b.Position[4]+b.Size[2]<=y,"not on top of each other") end end end
  say("One") say("Two") say("Three") clear() ok(#kids==3 and kids[1].Size[1]<=300 and kids[1].Size[1]*kids[1].Size[2]<380*90*.55,"about half the size")
  say("Town trail 1/8 • Next #2 SHOP") say("Town trail 2/8 • Next #3 SHOP") say("All 8 stamps! 9s") clear() ok(#kids==4 and kids[4].words:find("All 8"),"the race keeps to one message")
  table.clear(kids) ask("A server cup!","JOIN",function() end,20,"signup") local action=kids[1] ok(#kids==1 and action.Name=="ActionNotice" and (not phone or action.Size[1]*action.Size[2]<380*124*.6),"the one with buttons is smaller on a phone too")
  for i,b in ipairs(pressed) do ok(b[1]>=0 and b[1]+b[3]<=action.Size[1] and b[2]+b[4]<=action.Size[2] and b[4]>=38,"its buttons are on it, and big enough to press") end ok(#pressed==2 and pressed[1][1]+pressed[1][3]<pressed[2][1],"two, side by side")
  for i=1,12 do say("Message "..i) clear() end ok(#kids>=(phone and 4 or 10),"they go round the one with a button: "..#kids)
 end
end
-- Your own fans in the town change when your club's made or its kit changes; everybody else's stay as they are.
do
 local src=io.open("StickerBook.lua"):read("*a")
 local body=assert(src:match("(local worn\n.-\n\t\tend)\n\t\twhile true do"))
 local manager={} local function fan(yours) return {yours=yours,parts={{Color="old"},{Color="old"},false,{Color="old"}}} end
 local U={walkers={fan(true),fan(false)}} local L={BODY={{1,2,3,"shirt"},{1,2,3,"legs"},{1,2,3,"scarf"},{1,2,3,"scarf"}}}
 local dress=assert(load("local manager,Data,U,L,Color3=... "..body.." return dressFans"))(manager,{strip=function(k) return k end},U,L,{fromRGB=function(r,g,b) return r..","..g..","..b end})
 local mine,theirs=U.walkers[1].parts,U.walkers[2].parts
 dress() ok(mine[1].Color=="old","no club yet")
 manager.style={shirt={1,2,3},trim={4,5,6}} dress() ok(mine[1].Color=="1,2,3" and mine[2].Color=="old" and mine[4].Color=="4,5,6" and theirs[1].Color=="old","his fans, in his colours")
 manager.style={shirt={7,8,9},trim={4,5,6}} dress() ok(mine[1].Color=="7,8,9","a new kit")
end
-- Several achievements at once go on one card; missions, a season and WELCOME BACK keep their own.
do
 local src=io.open("StickerBook.lua"):read("*a")
 local body=assert(src:match("(function screens%.achTogether%(list%).-\n\tend)\n"))
 local screens={} assert(load("local screens,AchUI=... "..body))(screens,{mod={BY_ID={a={name="First Win"}}}})
 local q={{id="a",coins=10},{mission=true,name="m"},{id="b",name="Two",coins=5,packs=1},{season=true},{id="c",name="Three"}}
 local one=screens.achTogether(q) ok(one.many==3 and one.coins==15 and one.packs==1 and one.id=="a" and one.line=="First Win,  Two,  Three","one card for three: "..one.line)
 ok(#q==2 and screens.achTogether(q).mission and screens.achTogether(q).season and #q==0,"the others on their own, in order")
 q={{id="a",coins=10}} ok(screens.achTogether(q).id=="a" and #q==0,"one by itself is as it was")
 for i=1,8 do q[i]={name="N"..i,coins=1} end one=screens.achTogether(q) ok(one.coins==8 and one.line:find("N5  and 3 more"),"a lot of them: "..one.line)
end
print("PASS session lock and stamp rewards: "..checks.." checks")
