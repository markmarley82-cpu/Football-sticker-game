"""Cut and refit the GPT pictures the game uses from its art sheets (PR #87, branch art/fcg-six-packages).
python3 tools/fit_gpt_art.py SHEETS_DIR   (the folder with walkouts.png, press.png, tv.png, sponsors.png)
Writes assets/fcg-tv/*.png: the stages widened from square to the pack stage's 1080 x 600, the thin sponsor
strips set again on two lines at the ground boards' 4:1, the rest cut out as they are."""
import sys, os
from PIL import Image, ImageFilter, ImageChops, ImageDraw, ImageOps
src, out = sys.argv[1], "assets/fcg-tv"
os.makedirs(out, exist_ok=True)
sheet = lambda n: Image.open(os.path.join(src, n + ".png"))

# PACK STAGES: the square in the middle, its own mirror image, blurred and darker, out to the sides
def stage(box, name):
    sq = sheet("walkouts").convert("RGB").crop(box).resize((600, 600), Image.LANCZOS)
    mir = ImageOps.mirror(sq)
    wide = Image.new("RGB", (1080, 600))
    for x, im in ((-360, mir), (240, sq), (840, mir)): wide.paste(im, (x, 0))
    soft = wide.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * .55))
    mask = Image.new("L", (1080, 600), 0)
    ImageDraw.Draw(mask).rectangle((300, 0, 779, 600), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(26))
    Image.composite(wide, soft, mask).save(f"{out}/{name}.png")
stage((2, 629, 625, 1252), "stage-legend")
stage((629, 629, 1252, 1252), "stage-classic")

# THE PAPERS. The Final Whistle's navy surround goes see-through (from the corners in)
fw = sheet("press").convert("RGB").crop((627, 0, 1254, 606))
flood, key = fw.copy(), (255, 0, 255)
for p in ((0, 0), (626, 0), (0, 605), (626, 605), (313, 2), (313, 603)): 
    if sum(flood.getpixel(p)) < 200: ImageDraw.floodfill(flood, p, key, thresh=70)
a = Image.new("L", fw.size, 255); a.putdata([0 if c == key else 255 for c in flood.getdata()])
fw.putalpha(a.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.7))); fw.save(f"{out}/final-whistle.png")
sheet("press").convert("RGB").crop((0, 616, 625, 1254)).save(f"{out}/howler.png")

# FCG SPORTS
i = sheet("tv").convert("RGBA").crop((0, 0, 481, 439)); i.crop(i.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()).save(f"{out}/fcg-sports.png")

# BOARDS: (rows of the sheet, where the first line ends, where the picture starts)
def board(name, top, bottom, first, last, drawing):  # drawing: the picture's own box, it's higher than the words
    bg = sheet("sponsors").convert("RGB").getpixel((20, top + 60))
    def ink(x0, x1):
        p = sheet("sponsors").convert("RGB").crop((x0, top, x1, bottom))
        d = ImageChops.difference(p, Image.new("RGB", p.size, bg)).convert("L").point(lambda v: 255 if v > 40 else 0)
        return p.crop(d.getbbox())
    im = Image.new("RGB", (1024, 256), bg)
    one, two, pic = ink(0, first), ink(first, last), sheet("sponsors").convert("RGB").crop(drawing)
    k = min(108 / max(one.height, two.height), 640 / max(one.width, two.width))
    ph = min(216, int(pic.height * 336 / pic.width)); pic = pic.resize((int(pic.width * ph / pic.height), ph), Image.LANCZOS)
    for y, w in ((16, one), (132, two)):
        w = w.resize((int(w.width * k), int(w.height * k)), Image.LANCZOS); im.paste(w, (28 + (640 - w.width) // 2, y + (108 - w.height) // 2))
    im.paste(pic, (684 + (324 - pic.width) // 2, (256 - ph) // 2)); im.save(f"{out}/{name}.png")
board("pie-another-day", 12, 173, 1338, 1723, (1745, 3, 2055, 184))
board("var-from-home", 199, 362, 1090, 1633, (1656, 189, 2028, 373))
board("shin-digs", 388, 541, 754, 1330, (1338, 384, 2030, 546))
