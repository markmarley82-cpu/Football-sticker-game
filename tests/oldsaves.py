"""OLD SAVES: plays 8 made-up managers on an older commit's own StickerServer, loads their saves in this version, plays on, then
loads those in the old version again (a roll-back). Every coin, sticker, kit, name, level and ground must be the same; owed packs are paid once.
  python3 tests/oldsaves.py OLD_COMMIT [seeds]      needs LUAU (the luau binary). Not one of the suites check.sh runs: do it before a release."""
import os, subprocess, sys, tempfile, pathlib, concurrent.futures as cf
here = pathlib.Path(__file__).resolve().parent.parent
old, seeds = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 20
tmp = pathlib.Path(tempfile.mkdtemp()); live = tmp / "old"; live.mkdir()
subprocess.run(f"git -C '{here}' archive {old} src | tar x -C '{live}'", shell=True, check=True)
pre = (here / "tests/fixtures.lua").read_text(); pre = pre[:pre.index("-- 1. the fixture list")]
for a, b in (("GroundArt=dofile('GroundArt.lua')}", "GroundArt=dofile('GroundArt.lua'),Achievements=dofile('Achievements.lua'),Missions=dofile('Missions.lua'),Looks=dofile('Looks.lua'),Celebrations=dofile('Celebrations.lua')}"),
             ("return {load=loadProfile", "return {buy=BuyPackRemote.OnServerInvoke,open=OpenPackRemote.OnServerInvoke,build=BuyUpgradeRemote.OnServerInvoke,team=SetTeamRemote.OnServerInvoke,load=loadProfile"),
             ("math.randomseed(4411)", "math.randomseed(SEED)"), ("local store={}", "local store=SAVES or {}")):
    assert pre.count(a) == 1, a
    pre = pre.replace(a, b)
COMMON = r"""
local function lit(x,d) if type(x)=="table" then local o={} for k,y in pairs(x) do if type(y)~="function" then o[#o+1]="["..lit(k).."]="..lit(y) end end return "{"..table.concat(o,",").."}" elseif type(x)=="string" then return string.format("%q",x) elseif type(x)=="number" then return string.format("%.17g",x) else return tostring(x) end end
local function same(a,b,path) if type(a)=="table" and type(b)=="table" then for k,y in pairs(a) do local w=same(y,b[k],path.."."..tostring(k)) if w then return w end end for k in pairs(b) do if a[k]==nil then return path.."."..tostring(k).." is new" end end return nil end if a~=b then return path..": "..tostring(a).." -> "..tostring(b) end end
local PACKS={"packs","welcomePacks","legendPacks","silverPacks","goldPacks","classicPacks"}
local function kidOf(id) local k={Name="Kid"..id,DisplayName="Kid"..id,UserId=id,Parent=true,FireClient=function() end} people[id]=k return k end
local function join(id) local k=kidOf(id) local p=api.load(k) api.p[k]=p ok(p and p.canSave,"kid "..id.." loads and can save") p.randomOk=true return k,p end
local function leave(k) local p=api.p[k] ok(api.save(k,p,true,true),"saves") api.p[k]=nil t+=400 T+=400 end
local function play(k,p,n,nexts)
 for i=1,n do
  t+=46 T+=46
  local mode=S.nextFixture(p.season,D.CLUBS)
  if not mode and nexts then t+=2 api.act(k,"next") mode=S.nextFixture(p.season,D.CLUBS) end
  if not p.team or i%4==1 then api.team(k,"4-4-2") end
  if mode and i%5~=0 then ok(api.match(k,"","next"),"a fixture kicks off") else ok(api.match(k,D.CLUBS[i*7%#D.CLUBS+1].name),"a friendly kicks off") end
  api.fullTime(k,p) p.live=nil
  for _,q in ipairs(PACKS) do if (p[q] or 0)>0 and i%2==0 then api.open(k,({packs="normal",legendPacks="legend",silverPacks="silver",goldPacks="gold",classicPacks="classic",welcomePacks="welcome"})[q]) end end
  if p.coins>450 then api.buy(k,"silver") end
  if i%3==0 then for _,u in ipairs(B.UPGRADES) do api.build(k,u.id) end end
 end
end
"""
PLAY = COMMON + r"""
for id=1,8 do
 local k,p=join(id) p.coins+=id*300
 if id==4 then if p.looks then p.looks.robuxGround={stands=1} end p.ground.stands=1 end
 local n=({3,9,14,16,18,27,34,45})[id]
 play(k,p,n,id%2==0)
 do local st=D.style(p.style) st.kits.home.shirt=D.CLUBS[1] and st.kits.home.shirt st.pitch=id%4+1 st.badge=st.badge api.act(k,"style",st) t+=70 T+=70 api.act(k,"rename","Wee Rovers "..("ABCDEFGH"):sub(id,id)) t+=70 T+=70 api.act(k,"groundName","The Shed "..("ABCDEFGH"):sub(id,id)) end
 leave(k)
 print("KID",id,"coins "..p.coins,"season "..p.season.number,"div "..p.season.division,"round "..p.season.round,"cup "..p.season.cup,"trophies "..#p.season.trophies)
end
local out={} for k,x in pairs(store) do if type(x)=="table" then out[k]=x end end
print("SAVES="..lit(out))
"""
LOAD = COMMON + r"""
-- old saves in the new version
local ids={1,2,3,4,5,6,7,8}
local SKIP={revision=true,lock=true,season=true,version=true,market=true,missions=true,fitness=true,fitnessTime=true,streak=true}
local bad=0
for _,id in ipairs(ids) do
 local key for x,y in pairs(store) do if type(y)=="table" and y.season and tostring(x):match("(%d+)$")==tostring(id) then key=x end end
 local was=copy(store[key])
 local k,p=join(id)
 local moved=(was.season.number~=p.season.number) and "season "..was.season.number.." -> "..p.season.number..", division "..was.season.division.." -> "..p.season.division or "same season"
 local gained=0 for _,q in ipairs(PACKS) do gained+=(p[q] or 0)-(was[q] or 0) end
 ok(p.coins==was.coins,"coins "..was.coins.." -> "..p.coins)
 leave(k)
 local now=store[key]
 for f,x in pairs(was) do if not SKIP[f] and not table.find(PACKS,f) then local w=same(x,now[f],f) if w then bad+=1 print("  DIFF kid "..id,w) end end end
 print("kid "..id,"coins same "..p.coins,moved,"packs owed "..gained,"news "..#p.seasonNews,"titles "..#was.season.trophies)
 -- again: nothing paid twice
 local k2,p2=join(id)
 for _,q in ipairs(PACKS) do ok((p2[q] or 0)==(p[q] or 0),"no second pay-out of "..q) end
 ok(p2.coins==p.coins and p2.season.number==p.season.number,"same again")
 play(k2,p2,16,false)
 local c,n=p2.coins,p2.season.number
 leave(k2)
 local k3,p3=join(id) ok(p3.coins==c and p3.season.number==n,"after playing: coins kept") leave(k3)
end
print("differences "..bad,"checks "..checks)
local out={} for k,x in pairs(store) do if type(x)=="table" then out[k]=x end end
print("SAVES="..lit(out))
"""
def run(root, name, code):
    f = tmp / (name + ".lua"); f.write_text(code)
    bundled = subprocess.run([sys.executable, str(here / "tests/bundle.py"), str(f)], cwd=root, capture_output=True, text=True, check=True).stdout
    (tmp / (name + ".luau")).write_text(bundled)
    r = subprocess.run([os.environ["LUAU"], str(tmp / (name + ".luau"))], capture_output=True, text=True)
    if r.returncode or "DIFF" in r.stdout: raise SystemExit(f"FAIL {name}\n" + "\n".join(l[:300] for l in (r.stdout + r.stderr).split("\n") if not l.startswith("SAVES=")))
    return next(l for l in r.stdout.split("\n") if l.startswith("SAVES="))
def seed(n):
    s = f"SEED={n}\n"
    saves = run(live, f"a{n}", s + pre + PLAY)
    saves = run(here, f"b{n}", saves + "\n" + s + pre + LOAD)
    run(live, f"c{n}", saves + "\n" + s + pre + LOAD.replace("p.seasonNews", "(p.seasonNews or {})").replace("play(k2,p2,16,false)", "play(k2,p2,6,true)"))
with cf.ThreadPoolExecutor(4) as pool: list(pool.map(seed, range(1, seeds + 1)))
print(f"PASS old saves: {seeds * 8} managers from {old} loaded here and back again, nothing lost, nothing paid twice")
