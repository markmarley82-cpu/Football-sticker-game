"""Pack GPT's referees (assets/match-moments/officials + the kick-off referee) and trade desk pictures (assets/league-art/trade/desk)
into 2 sheets for Roblox: assets/ui/badge-sheets/referees.png (4 x 3 cells of 256 x 341) and trade-desk.png (3 x 3 cells of 341),
and his match events (assets/match-moments/events, #94) into match-events.png (3 x 3 cells of 341).
The order is Data.SHEETS in src/FootballData.lua: change one, change the other."""
import os
from PIL import Image
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","assets"); O=os.path.join(A,"ui","badge-sheets")
def pack(files,cols,cw,ch,out):
    sheet=Image.new("RGBA",(1024,1024),(0,0,0,0))
    for i,f in enumerate(files):
        im=Image.open(os.path.join(A,f)).convert("RGBA"); im=im.crop(im.getchannel("A").getbbox())
        k=min((cw-8)/im.width,(ch-8)/im.height,1); im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS)
        sheet.paste(im,(i%cols*cw+(cw-im.width)//2,i//cols*ch+(ch-im.height)//2))
    sheet.save(os.path.join(O,out))
pack(["ui/round14/notice-kickoff.png"]+["match-moments/officials/%s.png"%n for n in "free-kick penalty offside yellow-card red-card substitution half-time full-time".split()],4,256,341,"referees.png")
pack(["league-art/trade/desk/%s.png"%n for n in "give get swap referee ready coins slot cancel complete".split()],3,341,341,"trade-desk.png")
pack(["match-moments/events/%s.png"%n for n in "injury corner dive tactic goal save miss".split()],3,341,341,"match-events.png")
