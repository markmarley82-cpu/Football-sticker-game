"""Pack GPT's heraldry art (assets/ui/heraldry) into 7 sheets for Roblox: assets/ui/badge-sheets/*.png
crests-1..5: 108 symbols, 5 x 5 cells of 204 (order: manifest.csv then expansion.csv; Badge.crests in BadgeDesigner.lua)
laurels: 12, 4 x 3 cells of 256 x 200 (the 512 art's y 20 to 420, half size)
ribbons: 2 x 8 cells of 512 x 104: ribbon1-12 and tails (y 333 to 437), year1-3 (y 400 to 504)"""
import csv,os
from PIL import Image
R=os.path.join(os.path.dirname(__file__),"..","assets","ui"); H=os.path.join(R,"heraldry"); O=os.path.join(R,"badge-sheets")
def rgba(p): return Image.open(os.path.join(H,p)).convert("RGBA")
def white(im): # white everywhere, only the see-through part counts (no dark edges when Roblox shrinks it)
    w=Image.new("RGBA",im.size,(255,255,255,0)); w.putalpha(im.getchannel("A")); return w
names=[r["name"] for f in ("manifest.csv","expansion.csv") for r in csv.DictReader(open(os.path.join(H,f),encoding="utf8"))]
assert len(names)==108==len(set(names))
for s in range(5):
    sheet=Image.new("RGBA",(1024,1024),(255,255,255,0))
    for k,n in enumerate(names[s*25:s*25+25]):
        a=rgba("symbols/%s.png"%n).getchannel("A").resize((200,200),Image.LANCZOS)
        c=Image.new("RGBA",(200,200),(255,255,255,0)); c.putalpha(a); sheet.paste(c,(k%5*204+2,k//5*204+2))
    sheet.save(os.path.join(O,"badge-crests-%d.png"%(s+1)))
sheet=Image.new("RGBA",(1024,1024),(255,255,255,0))
for i in range(12):
    a=rgba("finishes/laurel%d.png"%(i+1)).crop((0,20,512,420)).getchannel("A").resize((256,200),Image.LANCZOS)
    c=Image.new("RGBA",(256,200),(255,255,255,0)); c.putalpha(a); sheet.paste(c,(i%4*256,i//4*200))
sheet.save(os.path.join(O,"badge-laurels.png"))
sheet=Image.new("RGBA",(1024,1024),(255,255,255,0))
for i,(n,y) in enumerate([("ribbon%d"%k,333) for k in range(1,13)]+[("tails",333)]+[("year%d"%k,400) for k in (1,2,3)]):
    sheet.paste(white(rgba("finishes/%s.png"%n).crop((0,y,512,y+104))),(i%2*512,i//2*104))
sheet.save(os.path.join(O,"badge-ribbons.png"))
print(",".join('"%s"'%n for n in names))
