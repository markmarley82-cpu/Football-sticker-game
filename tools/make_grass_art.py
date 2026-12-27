"""The grass pictures (assets/grass/), drawn from nothing: see-through blades that go over the game's own greens, so stripes, patterns and the
evening's colours still show. py tools/make_grass_art.py
grass-short = the pitch, grass-long = lawns and round the grounds (both repeat every way), grass-tufts = a strip standing up along an edge (repeats sideways)."""
import math, random
from PIL import Image, ImageDraw
OUT, N, UP = "assets/grass/", 512, 2
DARK, LIGHT = [(14, 62, 22), (22, 78, 28), (30, 88, 26)], [(170, 224, 96), (142, 208, 84), (196, 232, 128)]

def blade(d, x, y, long, wide, lean, colour, wrap):
    """one blade: a thin curved triangle, drawn again over each edge so the picture joins up"""
    pts = [(x + math.sin(lean * t) * long * t, y - math.cos(lean * t) * long * t) for t in (0, .35, .7, 1)]
    w = [wide, wide * .85, wide * .5, 0]
    shape = [(p[0] - k / 2, p[1]) for p, k in zip(pts, w)] + [(p[0] + k / 2, p[1]) for p, k in reversed(list(zip(pts, w)))]
    for ox in (-wrap, 0, wrap):
        for oy in (-wrap, 0, wrap):
            moved = [(a + ox, b + oy) for a, b in shape]
            if max(a for a, _ in moved) >= 0 and min(a for a, _ in moved) <= wrap and max(b for _, b in moved) >= 0 and min(b for _, b in moved) <= wrap:
                d.polygon(moved, fill=colour)

def field(name, seed, step, long, wide, lean, dark, light):
    """blades on a jittered grid, back to front: even all over, so no patch stands out when it repeats"""
    rng, size = random.Random(seed), N * UP
    im = Image.new("RGBA", (size, size), (70, 130, 50, 0))
    cells = [(i, j) for i in range(size // step) for j in range(size // step)]
    rng.shuffle(cells)
    for i, j in cells:
        x, y = (i + rng.random()) * step, (j + rng.random()) * step
        shade, most = (DARK, dark) if rng.random() < .5 else (LIGHT, light)
        blade(ImageDraw.Draw(im), x, y, long * rng.uniform(.6, 1.2), wide * rng.uniform(.8, 1.3), rng.uniform(-lean, lean), rng.choice(shade) + (int(most * rng.uniform(.5, 1)),), size)
    soften(im).save(OUT + name, optimize=True)

def soften(im):
    """down to size with the colour kept clean where it's see-through (no dark edges)"""
    import numpy as np
    a = np.asarray(im).astype(float); al = a[..., 3:] / 255
    h, w = a.shape[0] // UP, a.shape[1] // UP
    pool = lambda q: q.reshape(h, UP, w, UP, -1).mean((1, 3))
    col, cov = pool(a[..., :3] * al), pool(al)
    rgb = np.where(cov > .004, col / np.maximum(cov, .004), np.array([70, 130, 50]))
    return Image.fromarray(np.concatenate([rgb, cov * 255], -1).round().astype("uint8"), "RGBA")

def tufts(name, seed):
    rng, w, h = random.Random(seed), N * UP, 128 * UP
    im = Image.new("RGBA", (w, h), (52, 118, 46, 0)); d = ImageDraw.Draw(im)
    for layer, (count, tall) in enumerate(((150, 1), (150, .8), (170, .55))):
        for _ in range(count):
            x, long = rng.uniform(0, w), h * tall * rng.uniform(.55, .95)
            c = [(34, 92, 36), (56, 128, 48), (92, 164, 62)][layer]; k = rng.uniform(.88, 1.12)
            blade(d, x, h + 4, long, 13 * rng.uniform(.8, 1.3), rng.uniform(-.55, .55), tuple(min(255, int(v * k)) for v in c) + (255,), w)
    soften(im).save(OUT + name, optimize=True)

if __name__ == "__main__":
    field("grass-short.png", 5, 15, 40, 8, .7, 105, 70)
    field("grass-long.png", 9, 17, 84, 10, .9, 130, 70)
    tufts("grass-tufts.png", 3)
