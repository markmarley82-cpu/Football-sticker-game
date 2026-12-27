#!/usr/bin/env python3
"""GPT's menu pictures (assets/ui/league-hand, one PNG each) packed into one sheet, so there's one upload, not 38:
assets/ui/league-hand-sheet/menu-icons.png, 8 across, 128 px cells, in the order of routes.csv (StickerBook screens.MENU_ICONS)."""
import csv, pathlib
from PIL import Image
here = pathlib.Path(__file__).resolve().parent.parent
src, out = here / "assets/ui/league-hand", here / "assets/ui/league-hand-sheet"
rows = list(csv.DictReader(open(src / "routes.csv")))
sheet = Image.new("RGBA", (1024, 640), (0, 0, 0, 0))
for i, r in enumerate(rows):
    m = Image.open(src / r["file"]).convert("RGBA")
    box = m.getbbox()
    m = m.crop(box)
    m.thumbnail((116, 116), Image.LANCZOS)
    sheet.alpha_composite(m, (i % 8 * 128 + (128 - m.width) // 2, i // 8 * 128 + (128 - m.height) // 2))
out.mkdir(exist_ok=True)
sheet.save(out / "menu-icons.png", optimize=True)
print(len(rows), "pictures:", " ".join(r["route"].replace(" ", "") for r in rows))
