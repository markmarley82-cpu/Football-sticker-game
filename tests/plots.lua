-- MORE PLAYERS THAN GROUNDS (30 Dec): the 7th player waits, and gets the first ground that's freed. The real claimPlot and freePlot.
local src=io.open('StickerServer.lua'):read('*a')
local block=assert(src:match('\n(local function claimPlot%(player%).-\nend\n\nlocal function freePlot%(player%).-\nend\n)'),'the plots block')
local checks=0
local function ok(c,m) checks+=1 if not c then error("FAIL: "..m,2) end end
local on,told,built,warned={}, {}, {}, {}
P={GetPlayers=function() return on end}
local api=assert(load([[
local PLOT_ORIGINS={1,2,3,4,5,6} local plotOwner,plotOf,profiles,groundModel,fillSeats,SESSION={}, {}, {}, {}, {}, {leaving={}}
local Players=P local task={wait=function() end}
local warn=function(m) WARN(m) end
local NoticeEvent={FireClient=function(_,p,m) TELL(p,m) end}
local function sendHome() end
local function buildGround(p) assert(plotOf[p]) BUILD(p) groundModel[p]={Destroy=function() end} end
]]..block..[[
return {claim=claimPlot,free=freePlot,of=plotOf,owner=plotOwner,p=profiles,S=SESSION}
]]))
WARN=function(m) warned[#warned+1]=m end TELL=function(p,m) told[p]=m end BUILD=function(p) built[p]=(built[p] or 0)+1 end
api=api()
local empty,restores={},0
for i=1,6 do empty[i]=true end
api.S.syncStreet=function(i)
 local was=empty[i]
 empty[i]=api.owner[i]==nil
 if not was and empty[i] then restores+=1 end
end
local build=BUILD
BUILD=function(p) ok(empty[api.of[p]]==false,"the street has gone before a ground starts") build(p) end
local function join(n) local p={Name="P"..n,UserId=n,CharacterAdded={Connect=function() end}} on[#on+1]=p api.p[p]={} api.claim(p) return p end
local function leave(p) api.S.leaving[p.UserId]=true api.free(p) for i,x in ipairs(on) do if x==p then table.remove(on,i) break end end api.p[p]=nil api.S.leaving[p.UserId]=nil end
local l={} for n=1,8 do l[n]=join(n) end
for n=1,6 do ok(api.of[l[n]]==n and built[l[n]]==1 and not told[l[n]],"player "..n.." has a ground") end
for n=7,8 do ok(not api.of[l[n]] and told[l[n]] and told[l[n]]:find("as soon as someone leaves"),"player "..n.." is told") end
leave(l[3]) ok(api.of[l[7]]==3 and built[l[7]]==1 and not api.of[l[8]] and api.of[l[3]]==nil,"7 gets number 3's ground, 8 still waits")
ok(restores==0,"no temporary block during direct handover")
api.S.leaving[8]=true leave(l[1]) ok(api.owner[1]==nil,"nobody who's on his way out gets one") api.S.leaving[8]=nil
leave(l[2]) ok(api.of[l[8]]~=nil and built[l[8]]==1,"8 gets one")
local x=join(9) ok(api.of[x]~=nil,"a new player gets the one still free")
leave(l[8]) leave(l[7]) for n=4,6 do ok(api.of[l[n]]==n and built[l[n]]==1,"nobody else is moved or rebuilt") end
for i=1,6 do ok(empty[i]==(api.owner[i]==nil),"correct neighbourhood after churn "..i) end
local seen={} for p,n in pairs(api.of) do ok(not seen[n] and api.owner[n]==p,"one owner each") seen[n]=true end
ok(#warned==2,"only a real shortage is logged: "..table.concat(warned," / "))
print("PASS plots: "..checks.." checks")
