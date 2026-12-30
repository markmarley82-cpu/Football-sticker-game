-- THE LEAGUE TV on a phone (30 Dec 2026, Mark's own phone: a blank screen). The real drawLeagueTV out of StickerBook with small
-- stand-ins: the TV comes late, goes, comes back as new parts; the face must be on the part that's there, without a redraw.
local src=io.open("StickerBook.lua"):read("*a")
local a=assert(src:find("local LEAGUE_TV_FACE =",1,true)) local b=assert(src:find("local meEntry %-%- your own player%-manager card",a))
local checks=0
local function ok(x,why) checks+=1 assert(x,why) end
local made=0
local function thing(class,name)
 local o={ClassName=class,Name=name or class,kids={}}
 function o:FindFirstChild(n) for _,k in ipairs(o.kids) do if k.Name==n then return k end end end
 function o:WaitForChild(n) return o:FindFirstChild(n) end
 function o:ClearAllChildren() table.clear(o.kids) end
 return setmetatable({},{__index=o,__newindex=function(self,k,x)
  if k=="Parent" and x then table.insert(x.kids,self) end o[k]=x end})
end
local world,gui=thing("Workspace"),thing("PlayerGui")
local you=thing("Player") gui.Name="PlayerGui" gui.Parent=you
local loops,tick={},nil
local function part(name,parent) local p=thing("Part",name) p.Parent=parent return p end
local function putTV() local tv=thing("Model","LeagueTableTV") tv.Parent=world return tv,part("Display -Z",tv),part("Display +Z",tv) end
local env=setmetatable({workspace=world,localPlayer=you,LOGO_IMAGE="",
 Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,n) return k.."."..n end}) end}),
 Instance={new=function(c) made+=1 return thing(c) end},
 Vector2={new=function() return {} end},UDim2={fromScale=function() return {} end,fromOffset=function() return {} end},Color3={fromRGB=function() return {} end},
 Badge={key=function() return "k" end,mount=function() end},Data={style=function(s) return s end,CLUBS={}},
 text=function(p,words) made+=1 local t=thing("TextLabel",words) t.Parent=p return t end,box=function(p) local t=thing("Frame") t.Parent=p return t end,
 corner=function() end,clubBadge=function() end,
 manager={season={division=3,number=1},clubName="Mine",ranking={{name="Mine",played=1,diff=2,points=3},{name="Them",played=1,diff=-2,points=0}}},
 task={spawn=function(f) local c=coroutine.create(f) table.insert(loops,c) assert(coroutine.resume(c)) end,wait=function() return coroutine.yield() end}},{__index=getfenv()})
local draw,faces=load(src:sub(a,b-1).."\nreturn drawLeagueTV,tvFaces") setfenv(draw,env) draw,faces=draw()
local function second() for _,c in ipairs(loops) do assert(coroutine.resume(c,1)) end end
local watch=assert(src:match("\n(task%.spawn%(function%(%) while true do task%.wait%(1%) pcall%(tvFaces%.hang%) end end%))"),"looked at every second")
env.tvFaces=faces watch=load(watch) setfenv(watch,env) watch()
-- 1. not here yet: drawn all the same, and up a second after it comes
draw() ok(faces["Display -Z"] and faces["Display +Z"] and not faces["Display -Z"].Adornee,"drawn, waiting for the TV")
ok(faces["Display -Z"].kids[1]:FindFirstChild("LEAGUE TABLE") and faces["Display -Z"].kids[1]:FindFirstChild("Them"),"with the table on it")
second() local n=made
local tv,f,k=putTV() second()
ok(faces["Display -Z"].Adornee==f and faces["Display +Z"].Adornee==k,"both sides up when the TV comes")
-- 2. it goes when he walks off, and comes back as new parts
table.remove(world.kids,1) second() second()
local _,f2,k2=putTV() second()
ok(faces["Display -Z"].Adornee==f2 and faces["Display +Z"].Adornee==k2,"on the new parts")
-- 3. only the casing at first (its parts come one by one)
table.clear(world.kids) local half=thing("Model","LeagueTableTV") half.Parent=world second()
local f3=part("Display -Z",half) second() ok(faces["Display -Z"].Adornee==f3,"front") local k3=part("Display +Z",half) second() ok(faces["Display +Z"].Adornee==k3,"then the back")
ok(made==n,"nothing drawn again for any of that")
-- 4. the same table: not drawn again (21 Dec, speed); a new result is; and only ever one watcher
draw() ok(made==n,"same table, no redraw") env.manager.ranking[1].points=6 draw() ok(made>n and #gui.kids==2 and faces["Display -Z"].Adornee==f3,"a new result is drawn, on the same two faces")
ok(#loops==1,"one watcher")
-- THE FIRST MATCH is never slower than the usual one, but waits longer for you (docs/FIRST-MATCH-PLAN.md, step A)
local p=load(src:sub((src:find("local MATCH_PACE = {",1,true)),(src:find("-- CARD ARTWORK: upload",1,true))-1).."\nreturn MATCH_PACE")()
for _,key in ipairs({"half","lineMin","lineMax","lineBase","perLetter","goal","afterGoal","halfTime","coachRead","kickOff","goalSteps"}) do ok((p.FIRST[key] or 0)<=(p.SHORT[key] or 0),"first match: "..key) end
ok(p.FIRST.short and p.FIRST.choice>p.SHORT.choice and p.FIRST~=p.SHORT and not p.FIRSTFULL.short and p.FIRSTFULL.halfTime==20,"long waits for you; FULL as it was")
print("PASS leaguetv: "..checks.." checks")
