"""THE ROUNDED PLAYER (made to match the promo pictures): sculpts every shape, writes assets/player-shapes/<name>.obj (each 1 x 1 x 1,
middle at 0, front towards +Z), all of them in one file (player-shapes.obj, a named object each) and the sizes in src/PlayerShapes.lua.
Ids already filled in there are kept: a shape that changes must be uploaded again.
  pip install numpy scikit-image fast-simplification trimesh ; python3 tools/sculpt_players.py [name ...]"""
import numpy as np, sys, os, re
from skimage.measure import marching_cubes
import fast_simplification, trimesh
from multiprocessing import Pool
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT=ROOT+'/assets/player-shapes'; LUA=ROOT+'/src/PlayerShapes.lua'; os.makedirs(OUT,exist_ok=True)
V=lambda *a:np.array(a,float)
def rbox(p,h,r): q=np.abs(p)-(np.array(h)-r); return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def ell(p,c,r): r=np.array(r,float); q=(p-np.array(c))/r; k=np.linalg.norm(q,axis=-1); return (k-1)*r.min()
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def cone(p,a,b,ra,rb):
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((p-a)@d)/max(d@d,1e-9),0,1)
    return np.linalg.norm(p-a-t[...,None]*d,axis=-1)-(ra+(rb-ra)*t)
def strand(p,pts,rads,flat=1.0,n=7):
    pts=np.array(pts,float); k=len(pts)-1; ts=np.linspace(0,1,n+1)
    from math import comb
    P=[sum(comb(k,i)*(1-t)**(k-i)*t**i*pts[i] for i in range(k+1)) for t in ts]
    R=np.interp(ts,np.linspace(0,1,len(rads)),rads); d=np.full(p.shape[:-1],9.)
    for i in range(n): d=np.minimum(d,cone(p,P[i],P[i+1],R[i],R[i+1]))
    return d
# ---- head (centre of the old Face block) : wide jaw, soft corners, a little nose
def head(p):
    q=p.copy(); w=1-.05*np.clip(p[...,1]/.7,-1,1); q[...,0]=p[...,0]/w
    d=rbox(q,(.73,.74,.67),.3)
    return d
def headn(p): return smin(head(p),ell(p,(0,-.07,.67),(.1,.075,.085)),.05)
def shell(p,flat,t,inn=.05,front=True):
    d=np.maximum(flat,np.maximum(head(p)-t,-(head(p)+inn)))
    return np.maximum(d,-p[...,2]) if front else d
def el2(p,cx,cy,rx,ry): return (np.hypot((p[...,0]-cx)/rx,(p[...,1]-cy)/ry)-1)*min(rx,ry)
def eyes(p): return shell(p,np.minimum(el2(p,.29,.08,.115,.18),el2(p,-.29,.08,.115,.18)),.022)
def glints(p): return shell(p,np.minimum(el2(p,.325,.155,.042,.055),el2(p,-.255,.155,.042,.055)),.034)
def brow(p,s,cross):
    x=p[...,0]*s; y=p[...,1]
    t=np.clip((x-.09)/.5,0,1); mid=(.235+.17*t-.05*t*t) if cross else (.31+.12*np.sin(t*2.4))
    half=.075-.035*t
    return np.maximum(np.abs(y-mid)-half,np.maximum(.09-x,x-.59))
def brows(c): return lambda p: shell(p,np.minimum(brow(p,1,c),brow(p,-1,c)),.055)
def mouth2(p,g=0,wide=1.0):
    x=(p[...,0]-.03)/wide; y=p[...,1]
    top=-.235+.10*(x+.02)*1.0+.12*x*x; d=np.maximum(y-top,np.hypot(x/.37,(y+.235)/.33)*.33-.33)
    return d-g
def mouth(p): return shell(p,mouth2(p),.018)
def teeth(p): 
    x=p[...,0]-.03; top=-.235+.1*(x+.02)+.12*x*x
    return shell(p,np.maximum(mouth2(p,-.022),(top-.13)-p[...,1]),.034)
def tongue(p): return shell(p,np.maximum(mouth2(p,-.03),el2(p,.03,-.56,.21,.13)),.028)
def smirk(p):
    x=p[...,0]; mid=-.33+.12*x+.35*x*x
    return shell(p,np.maximum(np.abs(p[...,1]-mid)-.036,np.abs(x-.03)-.27),.02)
def beard(p):
    x=np.abs(p[...,0]); y,z=p[...,1],p[...,2]
    low=y-(-.2+.0*x); side=np.maximum(y-.12, .30-x) ; region=smin(np.maximum(y+.40,-9),np.maximum(y-.1,.42-x),.12)
    m=np.maximum(np.abs(y-(-.155-.10*x))-.05,x-.42)   # moustache
    region=np.minimum(region,m); region=np.maximum(region,-(mouth2(p,.03)))
    region=np.maximum(region,-.02-z)
    rng=.012*np.sin(p[...,0]*31)*np.sin(p[...,1]*27+1)
    return np.maximum(np.maximum(region,head(p)-.085-rng),-(head(p)+.05))
def stubble(p):
    x=np.abs(p[...,0]); y,z=p[...,1],p[...,2]
    region=smin(y+.42,np.maximum(y-.0,.47-x),.12); region=np.minimum(region,np.maximum(np.abs(y-(-.15-.10*x))-.045,x-.4)); region=np.maximum(np.maximum(region,-mouth2(p,.03)),-.02-z)
    return np.maximum(np.maximum(region,head(p)-.016),-(head(p)+.05))
# ---- hair. cap = the scalp under it: where hair grows (above the ears, down the back)
def hairline(p,front=.44,side=.12,back=-.42):
    z=p[...,2]; x=np.abs(p[...,0])
    f=np.clip((z+.62)/1.25,0,1); y=np.where(z>.34,front-(x>.0)*np.clip((x-.42)*1.5,0,.32),0)
    s=back+(side-back)*np.clip((z+.5)/.35,0,1); lim=np.where(z>.38,front-np.clip((x-.46)*1.7,0,.34),s)
    return lim-p[...,1]
def cap(p,t,**k): return smax(np.maximum(head(p)-t,-(head(p)+.12)),hairline(p,**k),.05)
rng0=np.random.RandomState
def buzz(p): return cap(p,.045)
def surf(theta,phi,out=0.):
    # a point on the head's skin in a direction (theta round, phi up)
    d=V(np.cos(phi)*np.sin(theta),np.sin(phi),np.cos(phi)*np.cos(theta)); lo,hi=0,2.
    for _ in range(26):
        m=(lo+hi)/2
        if head((d*m)[None])[0]<0: lo=m
        else: hi=m
    return d*(lo+out)
def allowed(q,lift=0.): return hairline(q[None])[0]<lift
def dots(n):
    g=np.pi*(3-5**.5); 
    for i in range(n):
        y=1-2*(i+.5)/n; yield np.arctan2(np.cos(i*g),np.sin(i*g)),np.arcsin(y)
def curls(size,n,out,seed=1,t=.12):
    pts=[]
    for th,ph in dots(n):
        q=surf(th,ph)
        if allowed(q,-.02): pts.append((surf(th,ph,out),q))
    def f(p):
        d=cap(p,t); r=rng0(seed)
        for a,q in pts:
            s=size*(.88+.28*r.rand()); lim=smin
            # each curl: a ball with a groove round it, so it reads as a coil
            c=np.linalg.norm(p-a,axis=-1)-s; ax=r.randn(3); ax/=np.linalg.norm(ax)
            c=c+.016*np.sin(((p-a)@ax)*(9.5/s*.42)*3)
            d=smin(d,c,.025)
        return d
    return f
def twists(p):
    d=cap(p,.1); r=rng0(4)
    for th,ph in dots(150):
        q=surf(th,ph)
        if not allowed(q,-.0): continue
        o=surf(th,ph,.12); n=o-q; n/=np.linalg.norm(n); side=V(np.sin(th),0,np.cos(th))
        L=.3+.14*r.rand()
        a=o; b=o+n*.12+side*.1+V(0,.05,0); c=b+side*.1+V(r.randn()*.05,-L*(.95 if ph<1.0 else .3),0)
        if q[2]>.3 and abs(q[0])<.5: c=b+side*.08+V(r.randn()*.07,-L*.55,0)
        s=strand(p,[a,b,c],[.085,.085,.062],n=5)
        s=s+.012*np.sin(p[...,1]*48+p[...,0]*20); d=smin(d,s,.015)
    return d
def locks(ls,t=.07,k=.012,**kw):
    def f(p):
        d=cap(p,t,**kw)
        for pts,r in ls: d=smin(d,strand(p,pts,r,n=8),k)
        return d
    return f
def rows(style):
    """tousled / swept / slick / long: rows of tapering locks laid over the skull"""
    L=[]; r=rng0(7)
    if style in('short','swept'):
        up=1.0 if style=='short' else 1.35
        # the fringe and top: locks rooted at the parting (his left), sweeping over and ending in points past the brow line
        for j,z in enumerate(np.linspace(-.52,.60,7)):
            for i,x in enumerate(np.linspace(-.52,.50,5)):
                if style=='swept':
                    a=V(x-.16,.72,z); b=V(x+.02,1.02+.12*(j/6)*up,z+.12); c=V(x+.42,.98+.10*r.rand(),z+.18); e=V(x+.52,.74+.05*r.randn(),z+.22)
                else:
                    a=V(x-.1,.70,z); b=V(x-.02,1.0+.05*r.randn(),z+.1); c=V(x+.2,1.02+.06*r.randn(),z+.24); e=V(x+.30+.06*r.randn(),.86+.09*r.randn(),z+.30)
                    if j==6: b=V(x,.95,z+.12); c=V(x+.10,.82,z+.22); e=V(x+.24+.05*r.randn(),.47+.05*r.randn(),z+.13)
                L.append(([a,b,c,e],[.11,.15,.105,.02]))
        if style=='swept':
            for i,x in enumerate(np.linspace(-.5,.45,6)):
                L.append(([V(x-.1,.6,.55),V(x-.12,1.0,.86),V(x+.25,1.13,.80),V(x+.5,.80,.62)],[.12,.16,.12,.03]))
        for s in(-1,1):
            for j,z in enumerate(np.linspace(-.5,.42,5)):
                L.append(([V(s*.62,.72,z),V(s*.92,.62,z+.02),V(s*.88,.30,z-.02),V(s*(.80+.05*r.rand()),.10+.08*r.randn(),z-.10)],[.11,.13,.10,.02]))
        for x in np.linspace(-.55,.55,6):
            L.append(([V(x,.72,-.5),V(x*1.05,.66,-.92),V(x,.1,-.9),V(x*.95+.04,-.28+.07*r.randn(),-.78)],[.12,.15,.12,.03]))
    if style=='slick':
        for x in np.linspace(-.56,.56,8):
            L.append(([V(x,.50,.62),V(x,1.02,.62),V(x*1.05,1.0,-.45),V(x,.42,-.86)],[.09,.12,.13,.08]))
            L.append(([V(x,.7,-.6),V(x,.4,-.95),V(x*.95,-.1,-.86),V(x*.9,-.36,-.74)],[.1,.12,.1,.05]))
        for s in(-1,1):
            for y in np.linspace(.2,.62,4): L.append(([V(s*.70,y+.05,.46),V(s*.86,y+.04,.1),V(s*.84,y-.02,-.4),V(s*.62,y-.12,-.74)],[.06,.1,.1,.08]))
    if style=='long':
        for s in(-1,1):
            for j,z in enumerate(np.linspace(-.66,.52,6)):
                w=.06*r.randn(); 
                L.append(([V(s*.06,.80,z*.8),V(s*.78,1.02,z),V(s*1.0,.35,z+.02),V(s*(.72+w),-.25,z-.02),V(s*1.08,-.72,z*.8-.02),V(s*(.84+w),-1.05-.1*r.rand(),z*.7)],[.15,.17,.15,.14,.13,.03]))
            for j,z in enumerate((.42,.62)):
                L.append(([V(s*.02,.72,z),V(s*.35,1.02,z+.16),V(s*.72,.72,z+.14),V(s*.86,.25,z-.05)],[.13,.15,.13,.05]))
        for x in np.linspace(-.6,.6,6):
            L.append(([V(x*.6,.8,-.4),V(x,.75,-1.05),V(x*1.1,-.1,-.86),V(x*.9,-.65,-1.0),V(x+.06,-1.1,-.72)],[.15,.17,.16,.14,.04]))
    return L
def bun(p):
    d=locks(rows('slick'),.09,.02)(p); b=np.linalg.norm(p-V(0,.98,-.52),axis=-1)-.34
    q=p-V(0,.98,-.52); b=b+.03*np.sin(np.arctan2(q[...,0],q[...,2])*7+q[...,1]*9)
    return smin(d,b,.05)
# ---- body
def taper(p,h,r,k): # wider at the shoulders
    q=p.copy(); q[...,0]=p[...,0]/(1+k*np.clip(p[...,1]/h[1],-1,1)); return rbox(q,h,r)
def torso(p): return taper(p,(.80,.82,.46),.17,.07)
def vline(p,drop=.36,wide=.43):   # the neckline: a V on his chest
    return p[...,1]-(.80-drop*(1-np.clip(np.abs(p[...,0])/wide,0,1)))
def collar(p):
    d=np.maximum(np.abs(vline(p)+.0)*.77-.055,np.abs(p[...,0])-.47)
    d=smax(d,np.maximum(torso(p)-.04,-(torso(p)+.09)),.015); return np.maximum(d,-.05-p[...,2])
def neck(p):
    d=cone(p,(0,.62,-.04),(0,.95,-.04),.36,.36); v=np.maximum(np.maximum(-vline(p),np.abs(p[...,0])-.44),np.maximum(torso(p)-.016,-(torso(p)+.09)))
    return np.minimum(d,np.maximum(v,-p[...,2]))
def sleeve(p): return taper(p,(.335,.46,.38),.2,-.04)
def cuff(p): return rbox(p,(.36,.075,.405),.07)
def arm(p):
    f=cone(p,(0,.38,0),(0,-.25,0),.27,.25); fist=rbox(p-V(0,-.38,.02),(.335,.27,.36),.13)
    for i in(-1,0,1): fist=np.maximum(fist,-(rbox(p-V(i*.165,-.42,.40),(.012,.2,.06),.01)))
    th=cone(p,(-.16,-.2,.36),(.16,-.24,.38),.085,.08); return np.minimum(smin(f,fist,.1),th)
def glove(p): 
    d=rbox(p,(.37,.31,.41),.14)
    for i in(-1,0,1): d=np.maximum(d,-(rbox(p-V(i*.18,-.08,.44),(.014,.22,.07),.012)))
    return smin(d,cone(p,(-.18,.1,.4),(.18,.05,.42),.1,.09),.02)
def shortleg(p): return taper(p,(.41,.42,.45),.15,-.05)
def knee(p): return cone(p,(0,.25,0),(0,-.12,0),.32,.29)
def sock(p): 
    d=cone(p,(0,.30,0),(0,-.40,0),.345,.285); return smax(d,np.abs(p[...,1])-.55,.08)
def band(p): return rbox(np.stack([np.hypot(p[...,0],p[...,2]),p[...,1]],-1)-np.array([.30,0]),(.062,.08),.04)
def boot(p):
    d=rbox(p-V(0,-.03,.02),(.35,.17,.60),.16); d=smin(d,rbox(p-V(0,.14,-.16),(.36,.27,.37),.15),.12); d=smin(d,ell(p,(0,.0,.38),(.36,.23,.30)),.08)
    for i in range(3): d=smin(d,rbox(p-V(0,.2-.055*i,.08+.12*i),(.17,.022,.03),.02),.015)
    return smax(d,-.19-p[...,1],.02)
def sole(p):
    d=np.maximum(np.maximum(rbox(p*V(1,0,1)-V(0,0,.02),(.375,1,.625),.24),np.abs(p[...,1]+.2)-.055),-9)
    for x in(-.18,.18):
        for z in(-.38,.12,.42): d=np.minimum(d,smax(np.hypot(p[...,0]-x,p[...,2]-z)-.085,np.abs(p[...,1]+.3)-.075,.02))
    return d
B=((-1.3,1.3),(-1.4,1.6),(-1.35,1.35)); H=((-.95,.95),(-.9,.9),(-.1,.95))
S=lambda x,y,z:((-x,x),(-y,y),(-z,z))
SH={ # name: (function, bounds, step, triangles)
 'head':(headn,S(.9,.9,.95),.03,420),'eyes':(eyes,H,.016,140),'glints':(glints,H,.012,80),'brow_cross':(brows(True),H,.016,140),'brow_up':(brows(False),H,.016,140),
 'mouth':(mouth,H,.014,140),'teeth':(teeth,H,.013,120),'tongue':(tongue,H,.013,80),'smirk':(smirk,H,.013,90),'beard':(beard,S(.95,.95,.95),.022,560),'stubble':(stubble,S(.95,.95,.95),.016,360),
 'hair_buzz':(buzz,B,.03,400),'hair_curly':(curls(.15,300,.09),B,.024,2600),'hair_afro':(curls(.21,300,.25,3,.3),B,.03,2400),'hair_twists':(twists,B,.024,2800),
 'hair_short':(locks(rows('short')),B,.024,2000),'hair_swept':(locks(rows('swept')),B,.024,2000),'hair_slick':(locks(rows('slick'),.08,.02),B,.026,1400),'hair_long':(locks(rows('long')),B,.028,1800),'hair_bun':(bun,B,.026,1800),
 'torso':(torso,S(1,.95,.6),.03,300),'collar':(collar,((-.6,.6),(.2,1.),(-.2,.6)),.02,240),'neck':(neck,((-.6,.6),(.1,1.45),(-.55,.6)),.022,240),'sleeve':(sleeve,S(.5,.6,.5),.033,200),'cuff':(cuff,S(.5,.2,.5),.03,150),
 'arm':(arm,S(.5,.8,.6),.022,380),'glove':(glove,S(.6,.6,.7),.025,340),'shorts':(shortleg,S(.65,.65,.65),.033,200),'knee':(knee,S(.45,.6,.45),.04,100),'sock':(sock,S(.5,.7,.5),.03,140),'band':(band,S(.5,.2,.5),.034,220),
 'boot':(boot,S(.5,.55,.85),.025,380),'sole':(sole,S(.5,.55,.85),.022,300)}
def make(n):
    f,b,h,t=SH[n]; g=[np.arange(a,c+h,h) for a,c in b]; shape=[len(x) for x in g]; vol=np.empty(shape,np.float32)
    for i in range(0,shape[0],16): # in slabs: keeps memory small
        X=np.stack(np.meshgrid(g[0][i:i+16],g[1],g[2],indexing='ij'),-1); vol[i:i+16]=f(X)
    v,q,_,_=marching_cubes(vol,0,spacing=(h,h,h)); v=v+[x[0] for x in g]; q=q[:,::-1]
    if len(q)>t: v,q=fast_simplification.simplify(v.astype(np.float32),q.astype(np.int32),target_count=t)
    m=trimesh.Trimesh(v,q,process=True)
    if m.volume<0: m.invert()
    lo,hi=m.bounds; c=(lo+hi)/2; s=hi-lo; m.vertices=(m.vertices-c)
    m.vertices=m.vertices/s; nn=m.vertex_normals
    with open(f'{OUT}/{n}.obj','w') as o:
        o.write(f'o {n}\n'); o.writelines('v %.4f %.4f %.4f\n'%tuple(x) for x in m.vertices); o.writelines('vn %.3f %.3f %.3f\n'%tuple(x) for x in nn); o.writelines('f %d//%d %d//%d %d//%d\n'%(a+1,a+1,b+1,b+1,c_+1,c_+1) for a,b,c_ in m.faces)
    return n,dict(c=[round(float(x),4) for x in c],s=[round(float(x),4) for x in s],t=len(m.faces))
HEADER="""-- ModuleScript in ReplicatedStorage. THE ROUNDED PLAYER (Mark, 23 Dec: the players must match the promo). Made by tools/sculpt_players.py;
-- the shapes are in assets/player-shapes. id = the uploaded mesh ("rbxassetid://..."), s = its size in studs, c = where its middle sits
-- from its joint. Until EVERY id is filled in, CardPlayer draws the block players, so a half-finished import never shows.
local Shapes={}
Shapes.PARTS={
"""
FOOTER="""}
function Shapes.ready()
 for _,m in pairs(Shapes.PARTS) do if m.id=="" then return false end end
 return true
end
return Shapes
"""
if __name__=='__main__':
    todo=sys.argv[1:] or list(SH); old={}
    if os.path.exists(LUA):
        for n,i,z in re.findall(r'^ (\w+)=\{id="(.*?)",(.*)\},$',open(LUA).read(),re.M): old[n]=(i,z)
    with Pool(4) as P:
        for n,i in P.imap_unordered(make,todo):
            old[n]=(old.get(n,('',))[0],'s={%s},c={%s}'%tuple(','.join('%g'%x for x in i[k]) for k in 'sc')); print(n,i['t'])
    open(LUA,'w').write(HEADER+''.join(' %s={id="%s",%s},\n'%(n,*old[n]) for n in sorted(SH))+FOOTER)
    at=0
    with open(OUT+'/player-shapes.obj','w') as o:
        for n in sorted(SH):
            t=open(f'{OUT}/{n}.obj').read().split('\n'); o.write('\n'.join(' '.join('f' if w=='f' else '%d//%d'%((int(w.split('/')[0])+at,)*2) for w in l.split()) if l[:2]=='f ' else l for l in t)); at+=sum(l[:2]=='v ' for l in t)
