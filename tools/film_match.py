"""Film MatchDay's 3D play without Studio: runs src/MatchDay.lua in the Luau CLI (tests/matchmovement.lua's real 3D
maths), draws every part with three.js in Chromium and writes an mp4. A stand-in for looking at movement only: plain
ground, no Roblox lighting or materials.
  python3 tools/film_match.py out.mp4 play|run|follow|near|highlights|chances|shot|yours|savefk|foul|fouls|tackles [--src DIR] [--phone] [--rounded]
Needs LUAU (the luau binary), THREE (folder holding three.module.js), node with playwright, ffmpeg."""
import json, os, pathlib, subprocess, sys, tempfile
out, what = sys.argv[1], sys.argv[2]
src = sys.argv[sys.argv.index("--src") + 1] if "--src" in sys.argv else "."
phone = "--phone" in sys.argv
level, lights = (sys.argv[sys.argv.index(k) + 1] if k in sys.argv else d for k, d in (("--stands", "2"), ("--lights", "0")))
rounded = "true" if "--rounded" in sys.argv else "false"  # the uploaded shapes, as if they were in
here = pathlib.Path(__file__).resolve().parent.parent
luau, three = os.environ["LUAU"], os.environ["THREE"]
FILMS = {
    # open play, a few attacks and named men
    "play": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(1) HUSH=false go(5) s.onBall("Red7","home","Blue6",3) go(3) s.onBall("Red10","home","Blue3",2.5) go(2.5)
 s.onBall("Blue4","away",nil,2.5) go(2) s.minute(2,"away",0.01) go(5) end""",
    # GOALS and their celebrations, both teams
    "goals": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end s.noPip=true
 HUSH=true s.enter() s.minute(1,"home",0) go(1)
 for i,e in ipairs({{"home","Red10","knee-slide",3},{"home","Red11","backflip",4},{"away","Blue10","aeroplane",5},{"home","Red7","robot-dance",6}}) do
  s.minute(e[4],e[1],0) go(2) s.cutTo(e[1]) go(1) HUSH=false s.shot({kind="goal",side=e[1],shooter=e[2],who=e[2],against=e[1]=="home" and "Blue1" or "Red1",minute=e[4],step="end"},false,false)
  s.celebrate({kind="goal",side=e[1],shooter=e[2],who=e[2]},e[3],false,2.6) HUSH=true end end""",
    # one man from the side: walk, jog, run, sprint
    "run": """CLOSE=1 function FILM(s) HUSH=true s.enter() HUSH=false
 local a=s._actors[10] CLOSEAT=function() return a.shown end CLOSEYAW=-math.pi/2
 for _,o in ipairs(s._actors) do if o~=a then s._move(o,o.p+Vector3.new(0,0,-60),0) end end
 for _,v in ipairs({4,8,12,16}) do local x=-v s._move(a,Vector3.new(x,1.5,0),0) for _=1,120 do x+=v/60 s._move(a,Vector3.new(x,1.5,0),os.clock()+1/60) services_step() end end end""",
    # one man in open play, followed from close by: turning, stopping, setting off
    "follow": """CLOSE=10 function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(2) HUSH=false
 local a=s._actors[10] CLOSEAT=function() return a.shown end CLOSEYAW=-math.pi/2
 go(3) s.minute(2,"away",0.01) go(4) s.minute(3,"home",0.01) go(5) end""",
    # open play from near the ball and above: standing about, first touches, passes, where they look
    "near": """CLOSE=10 CLOSEFAR=16 CLOSEUP=9 CLOSEYAW=-math.pi/2 function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(2) HUSH=false
 local e CLOSEAT=function() local b=s.ball() e=e and e:Lerp(b,.09) or b return Vector3.new(e.X,1.5,e.Z) end
 go(8) s.minute(2,"away",0.01) go(4) end""",
    # HIGHLIGHTS: the kick off, then cut, a second of the attack, the chance, cut. The cover is drawn by the film (plain
    # colours, no badges) with the match screen's own timings (MATCH_PACE.wipe): shut .24, up 1.25 or not at all, open .26
    "highlights": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 local function wipe(to,jump,min,score) local function w(u,p) print("W "..u.." "..(p or "")) end
  for k=1,15 do services_step() w(math.min(1,1-(1-k/14)^2)) end
  if min then for k=1,58 do services_step() w(1,math.floor(to+(min-to)*k/58+.5).."'|"..score) end end
  jump() for k=1,2 do services_step() w(1) end for k=1,16 do services_step() w(1-(k/16)^2) end end
 HUSH=true s.enter() HUSH=false s.kickOff("home") s.minute(1,"away",0) go(5)
 local at,h=1,0
 for i,e in ipairs({{"home","save","Red10","Blue1","Red7"},{"away","miss","Blue11","Red1","Blue8"},{"home","goal","Red11","Blue1","Red10"}}) do
  wipe(at,function() s.cutTo(e[1]) end,i*9,"0 - 0") at=i*9
  go(1) s.shot({kind=e[2],side=e[1],shooter=e[3],who=e[3],against=e[4],minute=at,passer=e[5],step="end"},false,false) go(.4) end
 wipe(at,function() s.minute(28,"away",0) end) go(2)
 wipe(at,function() s.lineUp("Red10",false,false) end,41,"1 - 0") go(1.5) end""",
    # CHANCES: goals, a save and misses, from both close cameras (odd minute = low behind him, even = tight on the box)
    "chances": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0) go(1) HUSH=false
 for i,e in ipairs({{"home","goal","Red10","Blue1","Red7",3},{"away","goal","Blue11","Red1","Blue8",4},{"home","save","Red11","Blue1","Red8",5},{"away","miss","Blue9","Red1","Blue7",7},{"home","save","Red9","Blue1","Red6",8}}) do
  s.cutTo(e[1]) go(1) s.shot({kind=e[2],side=e[1],shooter=e[3],who=e[3],against=e[4],minute=e[6],passer=e[5],step="end",text="shoots... just wide!"},false,false) go(.3) end end""",
    # a goal and a save, as the match screen shows them
    "shot": """function FILM(s) HUSH=true s.enter() s.minute(1,"home",0.01) for _=1,240 do services_step() end HUSH=false
 s.shot({kind="goal",side="home",shooter="Red10",who="Red10",against="Blue1",minute=3,passer="Red7",step="end"},false,false)
 s.minute(2,"away",0.01) for _=1,180 do services_step() end
 s.shot({kind="save",side="away",shooter="Blue10",who="Blue10",against="Red1",minute=5},false,false) for _=1,240 do services_step() end end""",
    # YOUR SHOT (a goal, then one saved) and YOUR SAVE (caught, then beaten)
    "yours": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(1) HUSH=false
 for _,o in ipairs({{3,2,1,"goal"},{1,1,1,"save"}}) do s.lineUp("Red10",false,false) go(1) s.kick({col=o[1],row=o[2],keeperCol=o[3],outcome=o[4]}) s.backToMatch() end
 for _,o in ipairs({{1,2,1,"save"},{3,1,1,"goal"}}) do s.lineUpSave("Blue10",o[1]) go(.8) s.reach(o[3],o[2]) s.runUp(1.2) s.save({col=o[1],row=o[2],keeperCol=o[3],outcome=o[4],timing="good"}) s.backToMatch() end end""",
    # YOUR SAVE at a free kick (player v player): caught, beaten, and one that never gets past the wall
    "savefk": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(1) HUSH=false
 for _,o in ipairs({{3,2,1,"goal"},{1,1,1,"wall"}}) do s.lineUp("Red10",false,true) go(1) s.kick({col=o[1],row=o[2],keeperCol=o[3],outcome=o[4]}) s.backToMatch() end
 for _,o in ipairs({{1,2,1,"save"},{3,2,1,"goal"},{2,1,3,"wall"}}) do s.lineUpSave("Blue10",nil,true) go(1) s.reach(o[3],o[2]) s.runUp(1) s.save({col=o[1],row=o[2],keeperCol=o[3],outcome=o[4],timing="good"}) s.backToMatch() end end""",
    # THE FOULS: the four ways he's brought down
    "fouls": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(3) HUSH=false
 for _,k in ipairs({"trip","slide","pull","push"}) do s.foul({side="home",who="Red10",by="Blue3",how=k},false) end end""",
    # every TACKLE on its own, from the side: a red man goes in on a blue one
    "tackles": """CLOSE=9 function FILM(s) HUSH=true s.enter() HUSH=false
 local M,V3={TACKLES=s._tackles},Vector3.new local a,b=s._actors[10],s._actors[20]
 for _,o in ipairs(s._actors) do if o~=a and o~=b then s._move(o,o.p+V3(0,0,-60),0) end end
 CLOSEAT=function() return a.shown end CLOSEYAW=-math.pi/2
 for _,k in ipairs({{"block",4,3},{"poke",6,2.6},{"intercept",6,30},{"shoulder",9,0},{"slide",11,2.6},{"last",13,2.6},{"miss",11,2.6},{"lunge",5,2.8},{"pull",8,2},{"push",8,2}}) do
  local x,v,t=-6,k[2],M.TACKLES[k[1]] local side=k[1]=="shoulder"
  s._move(a,V3(x,1.5,0),0) s._move(b,side and V3(x,1.5,-2.4) or V3(k[3],1.5,-1),0)
  for i=1,130 do
   if i==34 then a.act={kind=k[1],t=t,secs=t.secs,s=0,w=0,s1=side and -1 or 1} b.act=(side or i<0) and {kind="rocked",t=M.TACKLES.rocked,secs=.55,s=0,w=0,s1=1} or nil end
   if i>=34 then v=math.max(a.act and 0 or 3,v-k[2]/(t.secs*math.min(1,t.way or 1)*60)) end
   x+=v/60 s._move(a,V3(x,1.5,0),os.clock()+1/60,false,nil,nil,-math.pi/2) if side then s._move(b,V3(x,1.5,-2.4),os.clock()+1/60,false,nil,nil,-math.pi/2) end services_step() end end end""",
    # stills of the ground: kick off, open play, close up, a chance from behind him, the other end
    "look": """function FILM(s) local function snap() HUSH=false services_step() services_step() HUSH=true end local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() go(.5) snap() s.minute(1,"home",0.01) go(4) snap() go(2) snap() s.cutTo("home") go(.7) snap() s.cutTo("away") go(1) snap() s.lineUp("Red10",false,false) go(1) snap() end""",
    # HEADERS: a corner headed at goal, one headed clear, a cross headed in, a long ball headed on in open play
    "headers": """CLOSE=1 CLOSEFAR=22 CLOSEUP=9 CLOSEYAW=-math.pi/2 function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(1) CLOSEAT=function() local b=s.ball() return Vector3.new(b.X,1.5,b.Z) end HUSH=false
 s.setPiece("corner","home","Red7","Red10") go(.3) s.deliver("NEAR","home","Red10",false) s.shot({kind="goal",side="home",shooter="Red10",who="Red10",against="Blue1",minute=4,passer="Red7",text="GOAL! Red10 scores!"},false,false)
 HUSH=true s.minute(5,"home",0.01) go(1) s.setPiece("corner","home","Red7","Red10") HUSH=false s.deliver("FAR","home","Red10",false,"Blue3") go(2)
 HUSH=true s.minute(6,"home",0.01) go(1) s.cutTo("home") go(.5) HUSH=false s.onBall("Blue3","away",nil,3,false,nil,true) go(3) end""",
    # HURT: one foul close up (he rolls about holding his leg), then he limps off with the ball
    "hurt": """CLOSE=1 CLOSEFAR=9 CLOSEUP=6 CLOSEYAW=-math.pi/2 function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(2) local m for _,a in ipairs(s._actors) do if a.name=="Red10" then m=a end end
 CLOSEAT=function() return m.shown end HUSH=false s.foul({side="home",who="Red10",by="Blue3",how="trip"},false) go(3) end""",
    # AN INJURY: the physio comes on, then he limps on with his plaster up
    "injury": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(3) HUSH=false go(.5) s.injury("home","Red8",false) go(4) end""",
    # A PENALTY from the foul to the net, then a free kick's foul and a booking's
    "foul": """function FILM(s) local function go(n) for _=1,n*60 do services_step() end end
 HUSH=true s.enter() s.minute(1,"home",0.01) go(3) HUSH=false go(1)
 s.foul({side="home",who="Red10",by="Blue3",spot="penalty"},false) s.whistle(false) s.lineUp("Red10",true,false) go(2) s.kick({col=3,row=1,keeperCol=1,outcome="goal"}) s.backToMatch() go(1)
 s.foul({side="away",who="Blue9",by="Red4"},false) s.booking({side="home",who="Red4",card="yellow"},false,2.5) go(2.5)
 s.foul({side="home",who="Red9",spot="freekick"},false) s.whistle(false) s.setPiece("freekick","home","Red10") go(1) end""",
}
tmp = pathlib.Path(tempfile.mkdtemp())
suite = (here / "tests/matchmovement.lua").read_text().replace("FILM(scene,", "services_step=function() step(1/HZ) end FILM(scene,")
(tmp / "suite.lua").write_text(f'ROUNDED={rounded}\nLEVEL={level}\nLIGHTS={lights}\nDUMP={json.dumps("phone" if phone else "computer")}\n{FILMS[what]}\n' + suite)
if "--grass" in sys.argv:  # the grass pictures, as if they were in
    t = (tmp / "suite.lua").read_text(); assert "local D=modules.FootballData" in t
    (tmp / "suite.lua").write_text(t.replace("local D=modules.FootballData", 'local D=modules.FootballData for _,k in ipairs({"short","long","tufts"}) do D.ART["grass-"..k]="rbxassetid://grass-"..k.."-1" end', 1))
code = subprocess.run([sys.executable, str(here / "tests/bundle.py"), str(tmp / "suite.lua")], cwd=src, capture_output=True, text=True, check=True).stdout
(tmp / "film.luau").write_text(code)
run = subprocess.run([luau, str(tmp / "film.luau")], capture_output=True, text=True)
if run.returncode: sys.exit(run.stdout[-1500:] + run.stderr)
(tmp / "film.txt").write_text(run.stdout)
shapes = {}
for f in (here / "assets/player-shapes").glob("*.obj") if "--rounded" in sys.argv else []:
    rows = [l.split() for l in f.read_text().splitlines()]
    if f.stem != "player-shapes": shapes[f.stem] = {"v": [float(x) for r in rows if r and r[0] == "v" for x in r[1:]], "n": [float(x) for r in rows if r and r[0] == "vn" for x in r[1:]],
                                                   "f": [int(x.split("/")[0]) - 1 for r in rows if r and r[0] == "f" for x in r[1:]]}
(tmp / "shapes.json").write_text(json.dumps(shapes))
for f in (here / "assets/grass").glob("*.png"): (tmp / f.name).write_bytes(f.read_bytes())
(tmp / "three.module.js").write_bytes(pathlib.Path(three, "three.module.js").read_bytes())
(tmp / "index.html").write_text("""<body style="margin:0;background:#93c7e2"><script type=module>
import * as T from './three.module.js'
const r=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(1074,474);const out=document.createElement('canvas');out.width=1074;out.height=474;const g=out.getContext('2d')
const s=new T.Scene();s.background=new T.Color(0x93c7e2);const amb=new T.AmbientLight(0xffffff,1.7);s.add(amb);const l=new T.DirectionalLight(0xffedd2,2.2);l.position.set(-25,100,35);s.add(l)
const cam=new T.PerspectiveCamera(40,1074/474,.1,500);cam.matrixAutoUpdate=false
const geo={Block:new T.BoxGeometry(1,1,1),Ball:new T.SphereGeometry(.5,20,14),Cylinder:new T.CylinderGeometry(.5,.5,1,24).rotateZ(Math.PI/2)}
{const w=new T.BoxGeometry(1,1,1).toNonIndexed(),q=w.attributes.position;for(let i=0;i<q.count;i++)if(q.getY(i)>0&&q.getZ(i)<0)q.setY(i,-.5);w.computeVertexNormals();geo.Wedge=w} // tall side at +Z
for(const [k,o] of Object.entries(await (await fetch('shapes.json')).json())){const b=new T.BufferGeometry();b.setAttribute('position',new T.Float32BufferAttribute(o.v,3));b.setAttribute('normal',new T.Float32BufferAttribute(o.n,3));b.setIndex(o.f);geo[k]=b}
const srgb=(a)=>new T.Color().setRGB(a[0]/255,a[1]/255,a[2]/255,T.SRGBColorSpace)
const G={};const blades=(k,u,v,c)=>{const id=[k,u,v,c].join();if(!G[id]){const t=new T.TextureLoader().load('grass-'+k+'.png');t.wrapS=t.wrapT=T.RepeatWrapping;t.colorSpace=T.SRGBColorSpace;t.anisotropy=8;t.repeat.set(u,v);G[id]=new T.MeshLambertMaterial({map:t,color:srgb(c.split('_').map(Number)),transparent:true,depthWrite:false})}return G[id]}
if(GRASS)for(const k of ['short','long'])await new Promise(d=>new T.TextureLoader().load('grass-'+k+'.png',d))
const m={};const frames=('\\n'+await (await fetch('film.txt')).text()).split('\\nF ').slice(1)
window.count=frames.length
window.draw=i=>{for(const line of frames[i].split('\\n')){const a=line.split(' ');
 if(a[0]=='L'){const n=a.slice(1).map(Number);s.background=srgb(n.slice(0,3));amb.color.copy(srgb(n.slice(3,6)));amb.intensity=3.1;l.color.copy(srgb(n.slice(6,9)));l.intensity=2.2;l.position.set(-n[9]*100,-n[10]*100,-n[11]*100);continue}
 let gr;const gi=a.indexOf('grass');if(gi>0)gr=a.splice(gi);const neon=a[22]=='neon';if(neon)a.splice(22,1);if(a[0]=='C'){const n=a.slice(1).map(Number);
 cam.matrix.set(n[3],n[4],n[5],n[0],n[6],n[7],n[8],n[1],n[9],n[10],n[11],n[2],0,0,0,1);cam.matrixWorldNeedsUpdate=true;cam.fov=n[12];cam.updateProjectionMatrix()}
 if(a[0]=='P'){const id=a[1];if(a[2]=='gone'){if(m[id])m[id].visible=false;continue}const n=a.slice(2,21).map(Number);let o=m[id];
 if(!o){o=m[id]=new T.Mesh(geo[a[21]]||geo.Block,neon?new T.MeshBasicMaterial():new T.MeshLambertMaterial());o.matrixAutoUpdate=false;s.add(o)}
 o.visible=true;o.geometry=geo[a[22]]||geo[a[21]]||geo.Block;if(a[22]){n[12]=+a[23];n[13]=+a[24];n[14]=+a[25]};o.material.color.setRGB(n[15]/255,n[16]/255,n[17]/255,T.SRGBColorSpace);o.material.transparent=n[18]>0;o.material.opacity=1-n[18];o.material.depthWrite=n[18]==0
 const [w,h,d]=[n[12],n[13],n[14]];o.matrix.set(n[3]*w,n[4]*h,n[5]*d,n[0],n[6]*w,n[7]*h,n[8]*d,n[1],n[9]*w,n[10]*h,n[11]*d,n[2],0,0,0,1);o.matrixWorldNeedsUpdate=true
 if(gr){if(!o.blades){o.blades=new T.Mesh(new T.PlaneGeometry(1,1).rotateX(-Math.PI/2).translate(0,.502,0),blades(gr[1],w/gr[2],d/gr[3],gr[4]));o.blades.matrixAutoUpdate=false;s.add(o.blades)}o.blades.matrix.copy(o.matrix);o.blades.matrixWorldNeedsUpdate=true}}}
 r.render(s,cam);g.drawImage(r.domElement,0,0,1074,474)
 const hz=frames[i].match(/^H (\\d+) (\\d+) (\\d+)$/m);if(hz){const q=g.createLinearGradient(0,0,0,199),k=hz.slice(1).join(',');q.addColorStop(0,`rgba(${k},.18)`);q.addColorStop(1,`rgba(${k},0)`);g.fillStyle=q;g.fillRect(0,0,1074,199)}
 const w=(frames[i].match(/^W .*$/gm)||[]).pop();if(w){const [,u,...p]=w.split(' '),t=p.join(' ');g.fillStyle='#b02026';g.fillRect(-537*(1-u),0,537,474);g.fillStyle='#1d48a8';g.fillRect(1074-537*u,0,538,474)
  g.fillStyle='#ffd23c';g.fillRect(537*u-4,0,4,474);g.fillRect(1074-537*u,0,4,474)
  if(t){const [m,c]=t.split('|');g.fillStyle='#141c30';g.fillRect(442,181,190,112);g.textAlign='center';g.fillStyle='#ffd23c';g.font='900 48px sans-serif';g.fillText(m,537,235);g.fillStyle='#fff';g.font='900 28px sans-serif';g.fillText(c,537,277)}}}
window.canvas=out
window.ready=true
</script>""")
(tmp / "shoot.js").write_text("""const {chromium}=require('playwright'),http=require('http'),fs=require('fs'),p=require('path');
(async()=>{const d=process.argv[2];const h=http.createServer((q,a)=>{const f=q.url=='/'?'index.html':q.url.slice(1);if(!fs.existsSync(p.join(d,f))){a.writeHead(404);return a.end()}
a.setHeader('content-type',f.endsWith('js')?'text/javascript':f.endsWith('html')?'text/html':'text/plain');a.end(fs.readFileSync(p.join(d,f)))}).listen(0);
const b=await chromium.launch();const g=await b.newPage({viewport:{width:1074,height:474}});g.on('pageerror',e=>console.log(String(e)));
await g.goto('http://localhost:'+h.address().port);await g.waitForFunction('window.ready');const n=await g.evaluate('window.count');fs.mkdirSync(d+'/f');
for(let i=0;i<n;i++){const u=await g.evaluate(i=>{draw(i);return window.canvas.toDataURL('image/jpeg',.9)},i);fs.writeFileSync(d+'/f/'+String(i).padStart(5,'0')+'.jpg',Buffer.from(u.split(',')[1],'base64'))}
await b.close();h.close();console.log(n+' frames')})()""")
page = tmp / "index.html"
page.write_text(page.read_text().replace("if(GRASS)", "if(%s)" % ("true" if "--grass" in sys.argv else "false")))
print(subprocess.run(["node", str(tmp / "shoot.js"), str(tmp)], capture_output=True, text=True, env={**os.environ}).stdout)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", str(tmp / "f/%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", out], check=True)
print(out)
