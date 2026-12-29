-- CROSSBAR CHALLENGE and the kick-about pitch (src/Crossbar.lua): where it stands, the kick, whole goes on the server's own code
-- (four at once, leaving, coins, bad messages), the ball in West Park, and each screen's side of it. Run with tests/check.sh.
math.clamp=math.clamp or function(n,a,b) return math.min(b,math.max(a,n)) end
math.randomseed(28)
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..tostring(m),2) end end
------------------------------------------------------------ Roblox stand-ins
local now=100 os.clock=function() return now end
local VT={} VT.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) end end
local function V(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},VT) end
VT.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end VT.__sub=function(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
VT.__mul=function(a,b) return type(b)=="number" and V(a.X*b,a.Y*b,a.Z*b) or a end
Vector3={new=V} Vector2={new=function(x,y) return {X=x,Y=y} end}
local CT={} CT.__index=function(a,k) if k=="Position" then return a.p end end CT.__mul=function(a,b) return a end
local function cf(x,y,z) return setmetatable({p=type(x)=="table" and x or V(x,y,z)},CT) end
CFrame={new=cf,Angles=function() return cf() end,lookAt=function(a,b) local c=cf(a) c.to=b return c end}
Color3={fromRGB=function(r,g,b) return {r,g,b} end,new=function(r,g,b) return {r,g,b} end}
UDim2={fromScale=function(x,y) return {X={Scale=x,Offset=0},Y={Scale=y,Offset=0}} end,fromOffset=function(x,y) return {X={Scale=0,Offset=x},Y={Scale=0,Offset=y}} end}
PhysicalProperties={new=function() return {} end}
Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,n) return k.."."..n end}) end})
local function signal() local s={fns={}} function s:Connect(f) table.insert(self.fns,f) return {Disconnect=function() for i,g in ipairs(s.fns) do if g==f then table.remove(s.fns,i) end end end} end
 function s:Fire(...) for _,f in ipairs(table.clone(self.fns)) do f(...) end end return s end
local I={} local made={}
local function new(class,name) local o=setmetatable({ClassName=class,Name=name or class,kids={},sig={}},I) made[#made+1]=o return o end
I.__index=function(o,k) if I[k] then return I[k] end if k=="Position" and rawget(o,"CFrame") then return o.CFrame.p end
 if k=="Triggered" or k=="Activated" or k=="MouseButton1Down" or k=="OnServerEvent" or k=="OnClientEvent" then local s=signal() rawset(o,k,s) return s end end
I.__newindex=function(o,k,v) if k=="Parent" then rawset(o,"par",v) if v and v.kids then table.insert(v.kids,o) end else rawset(o,k,v) end end
function I:FindFirstChild(n) for _,c in ipairs(self.kids) do if c.Name==n and not c.dead then return c end end end
I.WaitForChild=I.FindFirstChild
function I:FindFirstChildOfClass(n) for _,c in ipairs(self.kids) do if c.ClassName==n then return c end end end
function I:Destroy() rawset(self,"dead",true) for _,c in ipairs(self.kids) do c:Destroy() end end
function I:SetNetworkOwner() end function I:Play() rawset(self,"played",true) end
function I:PivotTo(c) self:FindFirstChild("HumanoidRootPart").CFrame=c end
function I:RequestStreamAroundAsync() end
Instance={new=function(c) return new(c) end}
workspace=new("Workspace") workspace.CurrentCamera={CFrame=cf(),CameraType="Custom"}
-- time: real coroutines, woken in order
local waiting={}
local function resume(co,...) local good,why=coroutine.resume(co,...) if not good then error(why,0) end end
task={wait=function(n) table.insert(waiting,{at=now+math.max(n or 0,1/60),co=coroutine.running()}) coroutine.yield() return n end,
 spawn=function(f,...) local co=type(f)=="thread" and f or coroutine.create(f) resume(co,...) return co end,
 delay=function(n,f) table.insert(waiting,{at=now+n,co=coroutine.create(f)}) end}
local beat,render=signal(),signal()
local function run(secs) local stop=now+secs while now<stop do now+=1/60
  for i=#waiting,1,-1 do local w=waiting[i] if w.at<=now then table.remove(waiting,i) resume(w.co) end end
  beat:Fire(1/60) render:Fire(1/60) end end
beat.Wait=function() table.insert(waiting,{at=now+1/60,co=coroutine.running()}) coroutine.yield() end
local C=dofile("Crossbar.lua")
local A=C.AT

------------------------------------------------------------ 1. the kick
for line=1,#C.LINES do
 ok(C.result(line,C.LINE_AT)=="bar","stopped dead on the gold line hits it, line "..line)
 local g=C.gold(line) ok(C.LINE_AT+g<1 and C.LINE_AT-g>0,"the gold's on the meter")
 for i=0,1000 do local p=i/1000 local what=C.result(line,p) local inside=math.abs(p-C.LINE_AT)<g-1e-6
  if inside then ok(what=="bar","in the gold = the bar") elseif math.abs(p-C.LINE_AT)>g+1e-6 then ok(what==(p>C.LINE_AT and "over" or "under"),"out of it = over or under") end end
 if line>1 then ok(C.gold(line)<C.gold(line-1) and C.SWEEP[line]<C.SWEEP[line-1],"further back is harder") end
 local lo,hi=1,0 for i=0,400 do local m=C.marker(line,i/60) lo,hi=math.min(lo,m),math.max(hi,m) ok(m>=0 and m<=1,"on the meter") end ok(lo<.03 and hi>.97,"all of it")
 -- the flight does what the words say
 for i=0,200 do local p=i/200 for lane=1,4 do local x=(i%11-5)/5*C.HALF*.6
  local list,secs=C.flight({lane=lane,line=line,p=p,x=x}) local at=list[math.floor(secs*60+.5)+1]
  ok(math.abs(list[1][1]-C.LANES[lane])<1e-6 and math.abs(list[1][3]+C.LINES[line])<1e-6 and math.abs(list[1][2]-C.BALL)<1e-6,"off his own spot")
  ok(math.abs(at[3])<1e-6 and math.abs(at[2]-C.height(line,p))<1e-6 and math.abs(at[1]-x)<1e-6,"at the goal at the right height")
  local last,what=list[#list],C.result(line,p)
  for _,q in ipairs(list) do ok(q[2]>=C.BALL-1e-6 and q[1]==q[1],"never under the grass") if what=="bar" then ok(q[3]<=1e-6,"off the bar, not through it") elseif what=="under" then ok(q[3]<=3.2+1e-6,"stays in the net") end end
  if what=="bar" then ok(last[3]<-2,"and comes back out") elseif what=="over" then ok(last[3]>4.2,"away over") end
  if what=="under" then for _,q in ipairs(list) do ok(q[2]<C.HEIGHT+1.5 or q[3]<-1,"goes in under the bar") end end
 end end
end
-- how hard: somebody whose taps are out by `slack` seconds (a wee one about .075, an average child .055, somebody good .03)
local function gauss() return math.sqrt(-2*math.log(1-math.random()))*math.cos(2*math.pi*math.random()) end
local avg={} for _,slack in ipairs({.075,.055,.03}) do local sum,all=0,0 for _=1,4000 do local line,hits=1,0 for _=1,C.BALLS do
  if C.result(line,C.marker(line,C.SWEEP[line]*(2+C.LINE_AT)+gauss()*slack))=="bar" then hits+=1 line=math.min(5,line+1) end end sum+=hits if hits==5 then all+=1 end end avg[#avg+1]=sum/4000 avg[#avg+1]=all/40 end
print(string.format("hits out of 5: wee one %.1f (all five %d%%), average %.1f (%d%%), good %.1f (%d%%)",table.unpack(avg)))
ok(avg[1]>2 and avg[5]<4.95 and avg[6]>20 and avg[2]<25,"everybody hits some, all five is something")

------------------------------------------------------------ 2. where it stands: on the grass, off everybody's ground, and on top of nothing
local remotes=new("Folder") local people={}
local gone=signal()
local Players={GetPlayers=function() return people end,PlayerRemoving=gone,GetPlayerByUserId=function(_,id) for _,p in ipairs(people) do if p.UserId==id then return p end end end}
local input=signal()
game={GetService=function(_,k) return ({RunService={Heartbeat=beat,PreSimulation=beat,RenderStepped=render},UserInputService={InputBegan=input,GetFocusedTextBox=function() return typing end},Players=Players})[k] end}
local profiles,notes,pushed,busy={},{},{},{}
local ctx={Players=Players,remotes=remotes,profiles=profiles,day=function() return day0 end,busy=function(p) return busy[p]==true end,
 push=function(p) pushed[p]=(pushed[p] or 0)+1 end,notice=function(p,w) notes[p]=w end}
day0=1
local sent={} -- player -> list of messages
local realNew=Instance.new
Instance.new=function(c) local o=realNew(c) if c=="RemoteEvent" then
  o.FireClient=function(_,p,what,info) sent[p]=sent[p] or {} table.insert(sent[p],{what,info}) if p.screen then p.screen(what,info) end end
  o.FireAllClients=function(_,what,info) for _,p in ipairs(people) do o:FireClient(p,what,info) end end end return o end
local srv=C.server(ctx) local ev=srv.event
local mine={} for _,p in ipairs(made) do if p.ClassName=="Part" then mine[#mine+1]=p end end
ok(#mine<110,"not many parts: "..#mine)
local T=dofile("TownArt.lua")
local function apart(a,b,gap) for _,k in ipairs({"X","Z"}) do if math.abs(a.CFrame.p[k]-b[k])>=(a.Size[k]+b["s"..k])/2-(gap or 0) then return true end end
 return math.abs(a.CFrame.p.Y-b.Y)>=(a.Size.Y+b.sY)/2 end
local floor={["South lawns"]=true,["West park base"]=true,["Square and spine base"]=true}
for _,p in ipairs(mine) do local at,s=p.CFrame.p,p.Size
 ok(at.X-s.X/2>-399 and at.X+s.X/2<-309 or p.Name=="CrossbarWay" or p.Name=="BoardPost" or p.Name=="KickaboutBoard","west of everybody's ground: "..p.Name.." "..at.X)
 ok(at.Z+s.Z/2<270 and at.Z-s.Z/2>12,"on the grass, off the road: "..p.Name)
 for _,d in ipairs(T.PARTS) do if not floor[d[1]] then local c=d[3] local big=#c>3 and math.max(d[2][1],d[2][3])
  ok(apart(p,{X=c[1],Y=c[2],Z=c[3],sX=big or d[2][1],sY=d[2][2],sZ=big or d[2][3]}),p.Name.." is in the way of "..d[1]) end end
 for _,t in ipairs(T.TREES) do local h=t[4] local w=math.clamp(h*.95,5.6,9.5)
  ok(apart(p,{X=t[1],Y=t[2]+h/2,Z=t[3],sX=1.7,sY=h,sZ=1.7}) and apart(p,{X=t[1],Y=t[2]+h+w*.18,Z=t[3],sX=w*1.4,sY=w,sZ=w*1.2}),p.Name.." is in a tree") end end
-- (the grounds: six plots, the nearest one's middle at -220; the town's drawn with nothing of theirs past -310)

------------------------------------------------------------ 3. whole goes, through the messages a screen sends
local function join(id) local ch=new("Model","Char") local h=new("Humanoid") h.Health=100 h.Parent=ch local r=new("Part","HumanoidRootPart") r.CFrame=cf(0,3,0) r.AssemblyLinearVelocity=V() r.Parent=ch
 local p=setmetatable({UserId=id,Character=ch,root=r,hum=h},{__index={RequestStreamAroundAsync=function() end}}) people[#people+1]=p profiles[p]={coins=0,cross=C.clean(nil),clubName="Club "..id} return p end
local function leave(p) gone:Fire(p) table.remove(people,table.find(people,p)) profiles[p]=nil end
local function say(p,...) ev.OnServerEvent:Fire(p,...) end
local function last(p) local l=sent[p] return l and l[#l] and l[#l][1],l and l[#l] and l[#l][2] end
local function count(p,what) local n=0 for _,m in ipairs(sent[p] or {}) do if m[1]==what then n+=1 end end return n end
local a,b,c,d,e=join(1),join(2),join(3),join(4),join(5)
say(a,"kick",.6) ok(not sent[a],"no go, no kick")
say(a,"go") local what,info=last(a) ok(what=="ball" and info.first and info.line==1 and info.ball==1 and a.root.Anchored,"he's on his spot")
ok(math.abs(a.root.CFrame.p.Z-(A.Z-C.LINES[1]-2.6))<.01,"behind the ball")
say(a,"kick",.6) run(.1) ok(count(a,"kick")==0,"not before the ball's down")
run(1) for _,bad in ipairs({"x",0/0,{},false}) do say(a,"kick",bad) end say(a,"kick") ok(count(a,"kick")==0,"rubbish does nothing")
for ball=1,5 do say(a,"kick",C.LINE_AT) say(a,"kick",C.LINE_AT) ok(count(a,"kick")==ball and count(b,"kick")==ball,"one kick a ball, and everybody sees it")
 say(a,"again") say(a,"go") run(3.2) if ball<5 then what,info=last(a) ok(what=="ball" and info.ball==ball+1 and info.line==ball+1 and info.hits==ball,"a hit = a line further back") end end
what,info=last(a) ok(what=="done" and info.hits==5 and info.new and info.coins==35 and profiles[a].coins==35 and profiles[a].cross.best==5 and pushed[a]==1,"all five: 35 coins")
ok(srv.built.board[2].Text=="Club 1   5 / 5","on the board: "..srv.built.board[2].Text)
say(a,"again") what,info=last(a) ok(what=="ball" and info.first and info.line==1 and info.hits==0,"another go")
for _=1,5 do run(1) say(a,"kick",1e9) run(3) end what,info=last(a) ok(info.hits==0 and info.coins==0 and not info.new and info.best==5,"a bad go pays nothing and takes nothing away")
for n=1,3 do say(a,"again") for _=1,5 do run(1) say(a,"kick",C.LINE_AT) run(3) end end
ok(profiles[a].coins==C.COINS_DAY and select(2,last(a)).full and select(2,last(a)).coins==0,"so many coins a day: "..profiles[a].coins)
day0=2 say(a,"again") for _=1,5 do run(1) say(a,"kick",C.LINE_AT) run(3) end ok(profiles[a].coins==C.COINS_DAY+35,"and more tomorrow")
-- four at once, the fifth's told, and gets the first one free
say(a,"off") ok(not a.root.Anchored and a.root.CFrame.p.X==0 and last(a)=="off","from the menu: put back where he was")
for _,p in ipairs({a,b,c,d}) do say(p,"go") end say(e,"go") ok(notes[e]:find("taken") and not sent[e] or count(e,"ball")==0,"four's plenty")
local lanes={} for _,p in ipairs({a,b,c,d}) do lanes[srv.goes[p].lane]=true end ok(#lanes==4,"a spot each")
run(1) say(b,"kick",.1) leave(b) run(4) say(e,"go") ok(count(e,"ball")==1,"somebody left: his spot's free")
c.hum.Health=0 run(2) ok(not srv.goes[c],"lost his character: out") c.hum.Health=100 c.root.Anchored=false
busy[d]=true run(2) ok(not srv.goes[d] and not d.root.Anchored,"a match started: out") say(d,"go") ok(notes[d]:find("Finish") and not srv.goes[d],"and not in the middle of one") busy[d]=nil
run(C.IDLE+3) ok(next(srv.goes)==nil and #people==4 and next(srv.lanes)==nil,"wandered off: the spots come back")
-- by walking up to it: he stays there afterwards
srv.built.prompt.Triggered:Fire(d) ok(srv.goes[d] and not srv.goes[d].from,"HAVE A GO at the stand") say(d,"off") ok(d.root.CFrame.p.Z>200,"and he's still in the park")
local x=C.clean({best=99,hits="7",goes=0/0,day=-3}) ok(x.best==5 and x.hits==7 and x.goes==0 and x.day==0 and x.paid==0,"an old or odd save's put right")

------------------------------------------------------------ 4. the kick-about ball
local K,P=srv.kickabout,C.PITCH local f=K.ball
ok(f.CFrame.p.X==P.at.X and not f.Anchored,"the ball's on its spot")
local function at(p,dx,dz,vx,vz) p.root.CFrame=cf(f.CFrame.p.X+dx,f.CFrame.p.Y,f.CFrame.p.Z+dz) p.root.AssemblyLinearVelocity=V(vx,0,vz) end
f.AssemblyLinearVelocity=V() at(d,0,-2,0,0) run(.5) ok(f.AssemblyLinearVelocity.Z==0,"stand beside it: nothing")
at(d,0,-2,0,16) run(.2) ok(f.AssemblyLinearVelocity.Z>25 and f.AssemblyLinearVelocity.Y>5 and count(d,"touch")==1,"run into it: away it goes")
at(d,0,-40,0,0)
f.CFrame=cf(P.at.X,P.at.Y+1,P.at.Z+P.halfZ+1.5) run(.3) ok(srv.built.tally.Text=="1 - 0" and count(a,"goal")==1,"a goal") run(.5) ok(count(a,"goal")==1,"once")
run(2) ok(f.CFrame.p.Z==P.at.Z,"back to the middle")
f.CFrame=cf(P.at.X+8,P.at.Y+1,P.at.Z-P.halfZ-3) run(.3) ok(srv.built.tally.Text=="1 - 0","past the post isn't one") run(2) ok(f.CFrame.p.Z==P.at.Z,"and it comes back")
f.CFrame=cf(P.at.X,P.at.Y+9,P.at.Z-P.halfZ-1.5) run(.3) ok(srv.built.tally.Text=="1 - 0","over the bar isn't one") run(2)
f.CFrame=cf(P.at.X,P.at.Y+1,P.at.Z-P.halfZ-1.5) run(.3) ok(srv.built.tally.Text=="1 - 1","the other end")
for _,p in ipairs(people) do p.root.CFrame=cf(200,3,0) end run(65) ok(srv.built.tally.Text=="0 - 0","nobody about: nil-nil for the next lot")

------------------------------------------------------------ 5. his screen: the button, the meter, the words, the end card, and nothing left behind
for _,size in ipairs({{1280,720},{844,390},{667,375}}) do
 local W,H=size[1],size[2] local gui=new("ScreenGui") gui.AbsoluteSize={X=W,Y=H}
 local open,menu,touch=true,false,true
 local function frame(class) return function(par,x,y,w,h,_,name) local o=new(class,name) o.Position=UDim2.fromOffset(x,y) o.Size=UDim2.fromOffset(w,h) o.Parent=par return o end end
 local U=C.client({remotes=remotes,player=a,gui=gui,phone=function() return H<500 end,theme=setmetatable({},{__index=function(_,k) return k end}),
  text=function(par,s,x,y,w,h) local o=frame("TextLabel")(par,x,y,w,h,nil,"Text") o.Text=s return o end,box=frame("Frame"),corner=function() end,
  btn=function(par,s,x,y,w,h) local o=frame("TextButton")(par,x,y,w,h,nil,"Button") o.Text=s return o end,
  windowOpen=function() return open end,setWindowOpen=function(on) open=on end,touch=function(on) touch=on end,back=function() menu=true open=true end,
  sounds={SOUNDS={kick="1",post="2",net="3",crowd_cheer="4",crowd_ooh="5"},VOLUMES={},VOLUME=1}})
 a.screen=function(...) ev.OnClientEvent:Fire(...) end
 -- (one screen at a time here: the ones before are finished with)
 while #ev.OnClientEvent.fns>1 do table.remove(ev.OnClientEvent.fns,1) end
 ev.FireServer=function(_,...) say(a,...) end
 local function find(name,o) for _,k in ipairs((o or gui).kids) do if not k.dead then if k.Name==name then return k end local r=find(name,k) if r then return r end end end end
 a.root.CFrame=cf(5,3,5) U.play() U.play()
 ok(not open and not touch and find("CrossbarKick") and workspace.CurrentCamera.CameraType=="CameraType.Scriptable","the menu's away and he's on the pitch")
 ok(srv.goes[a] and count(a,"ball")>0,"on the server too")
 local function inside(o,why) local p,s=o.Position,o.Size ok(p.X.Offset>=0 and p.Y.Offset>=0 and p.X.Offset+s.X.Offset<=W and p.Y.Offset+s.Y.Offset<=H,why.." fits on "..W.."x"..H) end
 local kick,meter,leaveB=find("CrossbarKick"),find("CrossbarMeter"),find("CrossbarLeave")
 for _,o in ipairs({kick,meter,leaveB,find("CrossbarTop")}) do inside(o,o.Name) end
 local function clear(p,q) return p.Position.X.Offset+p.Size.X.Offset<=q.Position.X.Offset or q.Position.X.Offset+q.Size.X.Offset<=p.Position.X.Offset or p.Position.Y.Offset+p.Size.Y.Offset<=q.Position.Y.Offset or q.Position.Y.Offset+q.Size.Y.Offset<=p.Position.Y.Offset end
 ok(clear(kick,meter) and clear(kick,leaveB) and clear(meter,leaveB) and clear(meter,find("CrossbarTop")),"nothing on top of anything")
 -- he taps when the marker he can SEE is in the gold he can SEE
 local hits=0
 for ball=1,5 do local g=U.g run(.8) local mark,gold=find("Marker"),find("GoldLine") local n=0
  while true do run(1/60) n+=1 local y=mark.Position.Y.Offset+3 if y>gold.Position.Y.Offset+2 and y<gold.Position.Y.Offset+gold.Size.Y.Offset-2 then break end ok(n<400,"the marker gets to the gold") end
  if ball==2 then typing=true input:Fire({KeyCode="KeyCode.Space"}) typing=nil ok(g.live,"a space in the chat isn't a kick") input:Fire({KeyCode="KeyCode.Space"}) else kick.MouseButton1Down:Fire() end
  kick.MouseButton1Down:Fire() ok(srv.goes[a].hits==ball,"what he saw is what he got, ball "..ball) run(1.4) ok(g.words.Text=="OFF THE BAR!" and g.hits==ball,"and he's told: "..g.words.Text) run(3) end
 local card=find("CrossbarDone") ok(card,"the end card") inside(card,"the end card")
 for _,o in ipairs(card.kids) do ok(o.Position.X.Offset>=0 and o.Position.Y.Offset>=0 and o.Position.X.Offset+o.Size.X.Offset<=card.Size.X.Offset and o.Position.Y.Offset+o.Size.Y.Offset<=card.Size.Y.Offset,"on the card") end
 find("CrossbarAgain").Activated:Fire() ok(not find("CrossbarDone") and U.g.hits==0 and srv.goes[a].ball==1,"GO AGAIN")
 run(1) find("CrossbarKick").MouseButton1Down:Fire() run(.4)
 find("CrossbarLeave").Activated:Fire() ok(not srv.goes[a] and not find("CrossbarGo") and workspace.CurrentCamera.CameraType=="CameraType.Custom" and touch,"LEAVE in the middle of a kick puts everything back") run(4)
 local left=0 for _,o in ipairs(workspace.kids) do if o.Name=="ChallengeBall" and not o.dead then left+=1 end end ok(left==0,"no ball left lying: "..left)
 ok(a.root.CFrame.p.X==5 and not a.root.Anchored,"and he's back where he was")
 run(2) U.play() ok(U.g,"in again") open=true run(.1) ok(not U.g and not srv.goes[a] and not a.root.Anchored,"the menu opened (or a match started): he's out of it") open=false
 run(2) U.play() for _=1,5 do run(1) U.kick() run(4) end find("CrossbarOut").Activated:Fire() ok(menu and not srv.goes[a],"DONE goes back to MORE GAMES")
 -- told no from the card (all four spots taken), then he walks up to the stand: DONE leaves him where he is (29 Dec: it opened the menu)
 local z=join(90+#people) menu=false open=true run(2) for _,p in ipairs({z,c,d,e}) do say(p,"off") say(p,"go") end U.play() run(1) ok(not U.g,"no room")
 for _,p in ipairs({z,c,d,e}) do say(p,"off") end leave(z) open=false run(1) srv.go(a) run(1) ok(U.g,"on foot") for _=1,5 do run(1) U.kick() run(4) end
 find("CrossbarAgain").Activated:Fire() run(1) for _=1,5 do run(1) U.kick() run(4) end find("CrossbarOut").Activated:Fire() ok(not menu and not open and not srv.goes[a],"DONE doesn't open the menu on him")
 open=true run(2) U.play() for _=1,5 do run(1) U.kick() run(4) end find("CrossbarAgain").Activated:Fire() for _=1,5 do run(1) U.kick() run(4) end find("CrossbarOut").Activated:Fire() ok(menu,"from the card, GO AGAIN, DONE: back to the menu")  open=false
 -- somebody else's kick: seen, and cleared away
 workspace.CurrentCamera.CFrame=cf(A.X,10,A.Z-60) say(d,"go") run(1) say(d,"kick",.6) run(.5) local seen for _,o in ipairs(workspace.kids) do if o.Name=="ChallengeBall" and not o.dead then seen=o end end ok(seen,"his mate's kick is on his screen") run(5) ok(seen.dead,"and tidied up") say(d,"off")
 a.screen=nil
end
------------------------------------------------------------ 6. SOUND: OFF, INVITE MATES (the real pieces of StickerBook) and the Roblox badges
do
 local src=io.open("StickerBook.lua"):read("*a")
 local from=assert(src:find("%-%- SOUND ON / OFF %(EXTRAS")) local block=src:sub(from,assert(src:find("%-%- CROSSBAR CHALLENGE and the kick%-about pitch %(src",from))-1)
 local function place(name) local o=new(name) o.DescendantAdded=signal() o.GetDescendants=function(self) local out={} local function walk(x) for _,k in ipairs(x.kids) do out[#out+1]=k walk(k) end end walk(self) return out end return o end
 function I:IsA(k) return self.ClassName==k end
 local world,service,gui=place("Workspace"),place("SoundService"),place("PlayerGui")
 local function sound(where) local o=new("Sound") o.Parent=where for _,q in ipairs({world,service,gui}) do if q==where then q.DescendantAdded:Fire(o) end end return o end
 local asked,answer,told,opened={},nil,nil,0
 local can=true local env={workspace=world,playerGui=gui,localPlayer={},screens={},content=new("Frame"),Instance={new=function(k) return new(k) end},task=task,notice=function(w) told=w end,
  remotes={ClubAction={InvokeServer=function(_,k,v) asked[#asked+1]={k,v} return answer end}},
  game={GetService=function(_,k) return k=="SoundService" and service or {CanSendGameInviteAsync=function() if can=="error" then error("no") end return can end,PromptGameInvite=function() opened+=1 end} end}}
 local f=assert(load("local _=1\n"..block)) setfenv(f,setmetatable(env,{__index=getfenv()})) f()
 local M=env.screens.sound local old=sound(world)
 local function heard(o) return o.SoundGroup==nil or o.SoundGroup.Volume==1 end
 M.set(nil) ok(heard(old) and #service.kids==0,"never touched: nothing made, nothing changed")
 answer={message="",applied=true} M.set(true,true) run(.1) ok(not heard(old) and not heard(sound(gui)) and not heard(sound(world)),"off: the ones playing and the ones to come") ok(#asked==1 and asked[1][1]=="mute" and asked[1][2]==true,"remembered")
 M.set(false,true) run(.1) ok(heard(old) and heard(sound(world)) and #world.DescendantAdded.fns==0 and asked[2][2]==false,"on again, and nothing left watching")
 answer={message="Saving in progress. Try again shortly.",applied=false} M.set(true,true) run(2.5) answer={message="",applied=true} run(3) local n=#asked run(5) ok(n>=4 and #asked==n,"asks again if the server was saving, then stops: "..n)
 env.screens.invite() ok(opened==1 and not told,"Roblox's invite window") can=false env.screens.invite() ok(opened==1 and told,"can't: he's told") told=nil can="error" env.screens.invite() ok(told,"and if Roblox falls over")
 -- badges: given once for an achievement he has, never while the badge isn't made, asked again if Roblox was down
 local Ach=dofile("Achievements.lua") local ids={} for _,x in ipairs(Ach.LIST) do ids[x.id]=true end
 for id in pairs(Ach.BADGES) do ok(ids[id],"a real achievement: "..id) end
 local has,given,down={},0,true local real=game.GetService
 game.GetService=function(_,k) if k=="BadgeService" then return {UserHasBadgeAsync=function(_,_,b) if down then error("down") end return has[b]==true end,AwardBadgeAsync=function(_,_,b) has[b]=true given+=1 return true end} end return real(_,k) end
 local pr={achievements={["first-win"]=1,["hat-trick"]=1}} local quiet=warn warn=function() end
 for id in pairs(Ach.BADGES) do Ach.BADGES[id]=0 end Ach.giveBadges({UserId=1},pr) ok(given==0 and next(Ach.badged)==nil,"none made yet: nothing asked")
 Ach.BADGES["first-win"]=11 Ach.BADGES["first-goal"]=12 Ach.giveBadges({UserId=1},pr) ok(given==0,"Roblox down") down=false
 Ach.giveBadges({UserId=1},pr) Ach.giveBadges({UserId=1},pr) ok(given==1 and has[11] and not has[12],"once, and only what he's earned")
 Ach.giveBadges({UserId=1},{achievements={["first-win"]=1}}) ok(given==1,"not again the next day") warn=quiet
end
print("PASS crossbar challenge and kick-about: "..checks.." checks")
