"""Original FCG crest silhouettes and high-resolution monochrome alpha atlas exporter.
Requires Python: Pillow, NumPy; executable: Inkscape. No external art used.
Run from beside this source. Runtime can use the resulting PNGs without Python.
"""
from pathlib import Path
from subprocess import run
import tempfile,json,math
import numpy as np
from PIL import Image
root=Path(__file__).resolve().parent
out=root/'assets';out.mkdir(exist_ok=True)
S=128;AA=3;N=AA*S
r=Image.Resampling.LANCZOS
paths=[
'M64 8 A56 56 0 1 1 64 120 A56 56 0 1 1 64 8Z',
'M23 10 H105 L117 22 V106 L105 118 H23 L11 106 V22Z',
'M64 7 120 63 64 121 8 63Z',
'M17 19 Q44 16 64 9 Q84 16 111 19 L107 70 Q104 99 64 120 Q24 99 21 70Z',
'M25 13 H103 L121 64 103 115 H25 L7 64Z',
'M13 115 V53 Q13 10 64 8 Q115 10 115 53 V115Z',
'M64 8 104 52 64 121 24 52Z',
'M15 13 H113 V91 L64 120 15 91Z',
'M37 8 H91 L120 37 V91 L91 120 H37 L8 91 V37Z',
'M11 17 H117 V47 A17 17 0 0 0 117 81 V111 H11 V81 A17 17 0 0 0 11 47Z',
None,
'M19 17 Q46 25 64 8 Q82 25 109 17 L110 66 Q110 100 64 119 Q18 100 18 66Z',
'M14 12 H114 L110 69 Q103 101 64 120 Q25 101 18 69Z',
'M64 7 A57 57 0 1 1 64 121 A57 57 0 1 1 64 7Z',
'M64 7 A46 57 0 1 1 64 121 A46 57 0 1 1 64 7Z',
'M14 23 Q41 25 64 9 Q87 25 114 23 L116 67 Q115 100 64 120 Q13 100 12 67Z',
]
# Smooth medal rosette with rounded, not stepped, rays.
points=[(64+(52+5*math.cos(i*math.tau/360*12))*math.cos(i*math.tau/360),
         64+(52+5*math.cos(i*math.tau/360*12))*math.sin(i*math.tau/360)) for i in range(360)]
paths[10]='M'+' '.join(f'{x:.3f},{y:.3f}' for x,y in points)+'Z'
plate=[
None,
'M64 15 A49 49 0 1 1 64 113 A49 49 0 1 1 64 15Z',
'M64 13 115 64 64 115 13 64Z',
'M21 18 H107 Q112 18 112 23 V105 Q112 110 107 110 H21 Q16 110 16 105 V23 Q16 18 21 18Z',
'M64 11 78 33 104 21 98 49 119 64 98 79 104 107 78 95 64 117 50 95 24 107 30 79 9 64 30 49 24 21 50 33Z',
'M64 15 A49 49 0 1 1 64 113 A49 49 0 1 1 64 15Z',
]
SVG='<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{src}</svg>'
def write_atlas(name,layers):
    p=Image.new('RGBA',(1024,1024),(255,255,255,0))
    for slot,v in enumerate(layers):
        if v is None:continue
        alpha=Image.fromarray(np.clip(v*255+.5,0,255).astype(np.uint8)).resize((S,S),r)
        # Clamp resampler ringing at tile margins so bilinear cannot leak another crest.
        alpha.paste(0,(0,0,S,3)); alpha.paste(0,(0,125,S,128))
        alpha.paste(0,(0,0,3,S)); alpha.paste(0,(125,0,128,S))
        tile=Image.new('RGBA',(S,S),(255,255,255,255));tile.putalpha(alpha)
        p.paste(tile,((slot%8)*S,(slot//8)*S))
    p.save(out/(name+'.png'),optimize=True)
scales=[1,.966,.948,.931,.913,.895,.874,.850,.827,.795,.745,.695]
def fullsvg(paths):
    return SVG.format(w=S*len(paths),h=S*len(scales),src=''.join(
        f'<g transform="translate({i*S} {j*S}) translate(64 64) scale({v}) translate(-64 -64)"><path fill="white" d="{d}"/></g>'
        for j,v in enumerate(scales) for i,d in enumerate(paths) if d))
def rasterize(paths):
    with tempfile.TemporaryDirectory() as t:
        t=Path(t);svg=t/'m.svg';png=t/'m.png'
        svg.write_text(fullsvg(paths))
        run(['inkscape',str(svg),'--export-type=png','--export-dpi',str(96*AA),f'--export-filename={png}'],check=True,capture_output=True)
        a=np.asarray(Image.open(png).getchannel('A'),dtype=np.float32)/255
        return [[a[j*N:(j+1)*N,i*N:(i+1)*N] for j in range(len(scales))] for i in range(len(paths))]
M=rasterize(paths)
P=rasterize(plate)
x=(np.arange(N,dtype=np.float32)[None,:]+.5)/AA-64
y=(np.arange(N,dtype=np.float32)[:,None]+.5)/AA-64
phi=np.arctan2(y,x)
identity=['Round','Square','Diamond','Shield','Hexagon','Arch','Kite','Pennant','Octagon','Ticket','Medal','Tulip','Heater','Roundel','Oval','Heritage']
fieldNames=['Solid','Halves','Quarters','Stripes','Hoops','Sash','Cross','Chevrons','Checks','Rays','Bullseye','Peaks','Dots','Diamonds','Waves','Split']
pattern=[
 np.zeros((N,N),dtype=np.float32), x>=0, x*y>0, ((x+10)//20)%2==0,
 ((y+10)//20)%2==0, abs(x+y)<16, (abs(x)<10)|(abs(y)<10), ((y+abs(x)*.63)//15)%2==0,
 ((x//17+y//17)%2)==0, np.sin(phi*8)>.09, (np.hypot(x,y)//12)%2==0,
 y>1.29*np.abs((x+16)%32-16)-18, (x%20-10)**2+(y%20-10)**2<22,
 abs(x%23-11.5)+abs(y%23-11.5)<6.5, ((y+5.3*np.cos(x*.21))//13)%2==0, x+y>0]
bases=[v[1] for v in M]+[v[0] for v in M]
bases.extend(None if i in (0,5) else v[2] for i,v in enumerate(P))
bases.extend(None if i==0 else np.maximum(v[0]-v[5],0) for i,v in enumerate(P))
write_atlas('CustomCrestBases',bases)
for page,ch in enumerate('ABCD'):
    output=[]
    for i in range(page*4,page*4+4):
        # Give roundel/oval lettering a clear strip and shield lettering quiet bands.
        inner=M[i][8] if i in (13,14) else M[i][2]
        if i in (12,15):inner=inner*(abs(y)<31)
        output.extend(v*inner for v in pattern)
    write_atlas('CustomCrestFields'+ch,output)
edges=[]
for i,m in enumerate(M):
    def ring(a,b):return np.maximum(m[a]-m[b],0)
    classic=ring(2,6)
    double=np.maximum(ring(2,3),ring(5,6))
    bold=ring(1,8)
    stitched=np.maximum(ring(2,3),ring(4,6)*(np.cos(phi*44)>.05)*.82)
    light=ring(2,3)
    inlaid=np.maximum(ring(2,5),ring(6,7)*.68)
    edges.extend([classic,double,bold,stitched,light,inlaid])
write_atlas('CustomCrestRimsA',edges[:64])
write_atlas('CustomCrestRimsB',edges[64:])
(out/'custom-crest-atlas-manifest.json').write_text(json.dumps({
 'cell':128,'columns':8,'tileGuard':3,'size':1024,'shapes':identity,'fields':fieldNames,
 'bases':{'asset':'CustomCrestBases.png','fillSlots':'0..15 by shape','inkSlots':'16..31 by shape','plateFillSlots':'32..37 by plate','plateRimSlots':'38..43 by plate'},
 'fieldsIndex':'(shape-1)*16+backdrop-1, then floor(index/64) selects A–D and index%64 selects slot',
 'rimsIndex':'(shape-1)*6+edge-1, then floor(index/64) selects A/B and index%64 selects slot',
 'emblems':{'A':'0-based slots 0–31 ink, 32–63 symbol','B':'slots 0–31 detail, 32–63 white highlight','idToSlot':'badge-1','blankBadgeIds':[17]},
 'note':'All tiles are original white-alpha masks, to be tinted at draw time. Other slots are transparent.'
},indent=2)+'\n')
print('Built 7 shell atlases and contract:',*[p.name for p in sorted(out.glob('*.png'))])
