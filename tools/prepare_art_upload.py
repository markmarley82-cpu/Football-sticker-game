"""Every picture the game still needs from Roblox, in ONE folder with the names Data.ART (src/FootballData.lua) uses.
py tools/prepare_art_upload.py OUT_FOLDER NEW_ART_FOLDER   (NEW_ART_FOLDER: assets/ from GPT's fcg-six-packages and matchday-tv-dec23)
Cuts the new sheets into assets/gpt-dec23/, then copies everything to OUT_FOLDER as art_<key>.png."""
import sys, os, shutil
from PIL import Image, ImageDraw, ImageFilter, ImageOps
out, new = sys.argv[1], sys.argv[2]
cut = "assets/gpt-dec23"
os.makedirs(cut, exist_ok=True); os.makedirs(out, exist_ok=True)
S = lambda n: Image.open(f"{new}/fcg-art-collection/{n}.png")
files = {}
DONE_BY_HAND = {"comedy-2"}  # cleaned up after cutting (the coats had a real brand's three stripes): never cut again
def keep(key, im):
    if key not in DONE_BY_HAND or not os.path.exists(f"{cut}/{key}.png"): im.save(f"{cut}/{key}.png", optimize=True)
    files[key] = f"{cut}/{key}.png"

g = S("grounds").convert("RGB")
for i, (x, y, h) in enumerate(((0, 0, 341), (768, 0, 341), (0, 341, 342), (768, 341, 342), (0, 683, 341), (768, 683, 341))):
    keep(f"ground-{i+1}", g.crop((x + 2, y + 2, x + 766, y + h - 2)))
c = S("terrace-comedy").convert("RGB")
for i, (x, y, h) in enumerate(((0, 0, 341), (768, 0, 341), (0, 341, 342), (768, 341, 342), (0, 683, 341), (768, 683, 341))):
    keep(f"comedy-{i+1}", c.crop((x + 2, y + 2, x + 766, y + h - 2)))
keep("cabinet", S("heritage").convert("RGB").crop((2, 2, 625, 625)))
st = S("stands").convert("RGBA")
def trim(im, least=24):
    a = im.getchannel("A").point(lambda v: 0 if v < least else v); im.putalpha(a); return im.crop(a.getbbox())
keep("drape-scallop", trim(st.crop((0, 298, 885, 489))))
keep("drape-stripe", trim(st.crop((889, 298, 1774, 489))))
def stage(box, name):  # as tools/fit_gpt_art.py
    sq = S("walkouts").convert("RGB").crop(box).resize((600, 600), Image.LANCZOS); mir = ImageOps.mirror(sq)
    wide = Image.new("RGB", (1080, 600))
    for x, im in ((-360, mir), (240, sq), (840, mir)): wide.paste(im, (x, 0))
    soft = wide.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * .55))
    mask = Image.new("L", (1080, 600), 0); ImageDraw.Draw(mask).rectangle((300, 0, 779, 600), fill=255)
    keep(name, Image.composite(wide, soft, mask.filter(ImageFilter.GaussianBlur(26))))
stage((2, 2, 625, 625), "stage-silver"); stage((629, 2, 1252, 625), "stage-gold")
tv = Image.open(f"{new}/matchday-tv/broadcast.png").convert("RGBA")
keep("derby-strip", trim(tv.crop((0, 934, 1254, 1174)), 90).resize((1024, 168), Image.LANCZOS))
keep("derby-tunnel", Image.open(f"{new}/matchday-tv/derby-tunnel.png").convert("RGB").resize((1024, 576), Image.LANCZOS))
keep("lion-tifo", Image.open(f"{new}/matchday-tv/lion-tifo.png").convert("RGB").resize((1024, 512), Image.LANCZOS))
sk = Image.open("assets/ui/submenu-actions/skins.png")
for r, row in enumerate(("navy", "mint", "petrol", "red", "green", "slate")):
    for n in range(3): keep(f"skin-{row}-{n+1}", sk.crop((n * 320, r * 96, n * 320 + 320, r * 96 + 96)))

R = {"assets/ui/round14/": {"hdr-newclub": "create-club-header", "hdr-credits": "credits-header", "hdr-feedback": "feedback-header",
        **{k: k for k in ("name-club", "club-ready", "cl-winners", "season-complete", "notice-final", "notice-kickoff", "notice-news", "notice-prize", "notice-signup", "notice-trade")}},
     "assets/ui/play-hub/": {"hdr-play": "play-header", "hub-friendly": "friendly", "hub-cups": "cups", "hub-tour": "tour"},
     "assets/ui/scout/": {"hdr-scout": "scout-header", **{k: k for k in ("scout", "prospect", "growth-track", "growth-fill")}},
     "assets/ui/hall-of-fame/": {"hof-sign": "hall-of-fame", "hof-scorer": "top-goalscorer", "hof-team": "best-team", "hof-trophies": "most-trophies",
        "hof-games": "most-games", "hof-cleansheets": "clean-sheets", "hof-wins": "best-player", "hof-frame": "avatar-frame", "hof-plaque": "brass-plaque"},
     "assets/ui/submenu-actions/": {"act-icons": "icons"},
     "assets/fcg-tv/": {"stage-legend": "stage-legend", "stage-classic": "stage-classic", "fcg-sports": "fcg-sports", "paper-final": "final-whistle", "paper-howler": "howler",
        "board-pie": "pie-another-day", "board-var": "var-from-home", "board-shin": "shin-digs"},
     "assets/ui/play-test-gaps/": {"home-desk": "club-home-desktop.jpg", "home-desk-tint": "club-home-desktop-tint", "home-phone": "club-home-phone.jpg", "home-phone-tint": "club-home-phone-tint"},
     "assets/matchday-supporters/chants/": {"chant-benficka": "benficka"}}
for folder, names in R.items():
    for key, f in names.items(): files[key] = folder + (f if "." in f else f + ".png")
for key, f in files.items():
    im = Image.open(f); assert max(im.size) <= 1300, (f, im.size)
    if f.endswith(".png"): shutil.copyfile(f, f"{out}/art_{key}.png")
    else: im.convert("RGB").save(f"{out}/art_{key}.png")
print(len(files), "pictures"); print(" ".join(sorted(files)))
