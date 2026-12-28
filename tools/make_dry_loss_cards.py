"""The YOU LOST full-time card without rain (Mark: no weather): GPT's card with the thin faint streaks lifted out (a horizontal
opening, used only where it changes a pixel a little, so the lamps, frames and panels are untouched)."""
import os
import numpy as np
from PIL import Image,ImageFilter
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","assets","ui","full-time")
def roll(a,n,f): # min or max over n pixels each side, along the row
    return f.reduce([np.roll(a,k,1) for k in range(-n,n+1)])
for n in ("desktop","compact"):
    im=Image.open(os.path.join(A,"fulltime-loss-%s.png"%n)).convert("RGBA"); a=np.asarray(im).astype(float)
    rgb,al=a[...,:3],a[...,3:]; lum=rgb.mean(2)
    o=np.stack([roll(roll(rgb[...,c],4,np.minimum),4,np.maximum) for c in range(3)],2)
    d=(rgb-o).max(2)
    # where: faint streaks on a dark background, not next to anything bright (lamps, frames, plates)
    bright=(lum>150).astype(np.uint8)*255
    near=np.asarray(Image.fromarray(bright).filter(ImageFilter.MaxFilter(9)))>0
    ok=((d<95)&(lum<150)&~near).astype(np.uint8)*255
    m=np.asarray(Image.fromarray(ok).filter(ImageFilter.GaussianBlur(1)))[...,None]/255.
    soft=np.asarray(Image.fromarray(o.astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))).astype(float)
    out=np.concatenate([rgb*(1-m)+soft*m,al],2).round().astype(np.uint8)
    Image.fromarray(out,"RGBA").save(os.path.join(A,"fulltime-loss-%s-dry.png"%n))
