#!/usr/bin/env python3
"""Turn GPT's matchday streets (assets/world/matchday-streets, PR #49) into src/StreetArt.lua.

Reads StreetProps / Supporters / Vehicles .rbxmx, models.json (each model's origin in its file) and
motion.json (16-pose loops, one CFrame per part per pose), and writes part lists the game builds
with StreetArt.place, plus the loops as one transform per body group (Torso, Head, LeftArm...) per pose.

    python3 tools/make_street_art.py          # writes src/StreetArt.lua
    python3 tools/make_street_art.py --check  # also prints part counts, sizes and the worst loop fit
"""
import json, math, os, sys, xml.etree.ElementTree as ET
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "world", "matchday-streets")
OUT = os.path.join(ROOT, "src", "StreetArt.lua")
SHAPES = {"0": "Ball", "1": "Block", "2": "Cylinder"}


def num(x):
    x = round(float(x), 3)
    if x == 0:
        x = 0.0
    s = ("%.3f" % x).rstrip("0").rstrip(".")
    return s if s not in ("-0", "") else "0"


def cframe(el):
    g = lambda k: float(el.find(k).text)
    p = np.array([g("X"), g("Y"), g("Z")])
    r = np.array([[g("R00"), g("R01"), g("R02")], [g("R10"), g("R11"), g("R12")], [g("R20"), g("R21"), g("R22")]])
    return p, r


def props(item):
    return item.find("Properties")


def name_of(item):
    return props(item).find("string[@name='Name']").text


def walk(item, path, out, signs):
    """Collect parts under a model: path is the group path inside the named model ("" for its top)."""
    for child in item.findall("Item"):
        cls = child.get("class")
        if cls == "Model":
            walk(child, (path + "/" if path else "") + name_of(child), out, signs)
        elif cls == "Part":
            pr = props(child)
            sz = pr.find("Vector3[@name='size']")
            p, r = cframe(pr.find("CoordinateFrame[@name='CFrame']"))
            c = int(pr.find("Color3uint8[@name='Color3uint8']").text) & 0xFFFFFF
            part = {
                "group": path,
                "name": name_of(child),
                "size": [float(sz.find(k).text) for k in "XYZ"],
                "pos": p, "rot": r,
                "rgb": [(c >> 16) & 255, (c >> 8) & 255, c & 255],
                "shape": SHAPES.get(pr.find("token[@name='shape']").text, "Block"),
            }
            out.append(part)
            for gui in child.findall("Item[@class='SurfaceGui']"):
                gp = props(gui)
                label = gui.find("Item[@class='TextLabel']")
                lp = props(label)
                col = lp.find("Color3[@name='TextColor3']")
                signs.append({
                    "part": len(out),
                    "face": int(gp.find("token[@name='Face']").text),
                    "canvas": [float(gp.find("Vector2[@name='CanvasSize']/X").text), float(gp.find("Vector2[@name='CanvasSize']/Y").text)],
                    "text": lp.find("string[@name='Text']").text or "",
                    "font": int(lp.find("token[@name='Font']").text),
                    "ink": [round(float(col.find(k).text) * 255) for k in "RGB"],
                })


def load_models():
    meta = json.load(open(os.path.join(SRC, "models.json")))
    models = {}
    for fname in sorted({m["file"] for m in meta.values()}):
        root = ET.parse(os.path.join(SRC, fname)).getroot()
        lib = root.find("Item")  # the library model (Supporters, StreetProps, Vehicles)
        for item in lib.findall("Item[@class='Model']"):
            n = name_of(item)
            if n not in meta:
                continue
            parts, signs = [], []
            walk(item, "", parts, signs)
            origin = np.array(meta[n]["origin"], dtype=float)
            for p in parts:
                p["pos"] = p["pos"] - origin
            models[n] = {"parts": parts, "signs": signs}
            assert len(parts) == meta[n]["parts"], (n, len(parts), meta[n]["parts"])
    missing = set(meta) - set(models)
    assert not missing, missing
    return models


def quat(r):
    # rotation matrix -> quaternion (x, y, z, w)
    t = np.trace(r)
    if t > 0:
        s = math.sqrt(t + 1.0) * 2
        w, x, y, z = 0.25 * s, (r[2, 1] - r[1, 2]) / s, (r[0, 2] - r[2, 0]) / s, (r[1, 0] - r[0, 1]) / s
    elif r[0, 0] > r[1, 1] and r[0, 0] > r[2, 2]:
        s = math.sqrt(1.0 + r[0, 0] - r[1, 1] - r[2, 2]) * 2
        w, x, y, z = (r[2, 1] - r[1, 2]) / s, 0.25 * s, (r[0, 1] + r[1, 0]) / s, (r[0, 2] + r[2, 0]) / s
    elif r[1, 1] > r[2, 2]:
        s = math.sqrt(1.0 + r[1, 1] - r[0, 0] - r[2, 2]) * 2
        w, x, y, z = (r[0, 2] - r[2, 0]) / s, (r[0, 1] + r[1, 0]) / s, 0.25 * s, (r[1, 2] + r[2, 1]) / s
    else:
        s = math.sqrt(1.0 + r[2, 2] - r[0, 0] - r[1, 1]) * 2
        w, x, y, z = (r[1, 0] - r[0, 1]) / s, (r[0, 2] + r[2, 0]) / s, (r[1, 2] + r[2, 1]) / s, 0.25 * s
    q = np.array([x, y, z, w])
    return q / np.linalg.norm(q)


def orthonormal(r):
    u, _, vt = np.linalg.svd(r)
    return u @ vt


def part_transform(entry, rest):
    # GPT's README: position, then three basis COLUMNS (CFrame.fromMatrix), so the matrix is their transpose
    fr = orthonormal(np.array(entry[4:13], dtype=float).reshape(3, 3).T)
    R = fr @ rest["rot"].T
    return R, np.array(entry[1:4], dtype=float) - R @ rest["pos"]


def load_motion(models):
    """Each loop as one rigid transform per group per pose (pose = T * rest). Parts that don't move with their
    group's first part (bent elbows, the selfie phone) get their own transform ("own" paths)."""
    mo = json.load(open(os.path.join(SRC, "motion.json")))
    tracks, worst = {}, 0.0
    for key, t in mo.items():
        model = models[t["model"]]
        rest = {p["group"] + "/" + p["name"]: p for p in model["parts"]}
        groups, first = [], {}
        for i, path in enumerate(t["parts"]):
            g = path.split("/")[0]
            if g not in first:
                groups.append(g)
                first[g] = i
        own = set()
        for frame in t["frames"]:
            for i, path in enumerate(t["parts"]):
                g = path.split("/")[0]
                R, T = part_transform(frame[first[g]], rest[t["parts"][first[g]]])
                q = rest[path]
                if np.linalg.norm(np.array(frame[i][1:4], dtype=float) - (R @ q["pos"] + T)) > 0.02:
                    own.add(path)
        own = [p for p in t["parts"] if p in own]
        frames = []
        for frame in t["frames"]:
            pose = {}
            for g in groups:
                R, T = part_transform(frame[first[g]], rest[t["parts"][first[g]]])
                pose[g] = (T, quat(R))
            for path in own:
                i = t["parts"].index(path)
                R, T = part_transform(frame[i], rest[path])
                pose[path] = (T, quat(R))
            # check: every part placed from the stored transforms lands where GPT put it
            for i, path in enumerate(t["parts"]):
                T, q = pose[path] if path in pose else pose[path.split("/")[0]]
                R = qmat(q)
                worst = max(worst, float(np.linalg.norm(np.array(frame[i][1:4], dtype=float) - (R @ rest[path]["pos"] + T))))
            frames.append(pose)
        # GPT's first export has 16 copies of one pose in every loop: mark those still, so the game moves them
        # in code (StreetArt "still") until a fixed motion.json arrives
        still = all(f == t["frames"][0] for f in t["frames"])
        tracks[key] = {"model": t["model"], "duration": t["duration"], "groups": groups + own, "own": own, "frames": frames, "still": still}
    return tracks, worst


def qmat(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def lua_part(p):
    rot = p["rot"]
    cf = [num(v) for v in p["pos"]]
    if not np.allclose(rot, np.eye(3), atol=1e-4):
        cf += [num(v) for v in rot.flatten()]
    bits = ['"%s"' % p["name"], "{%s}" % ",".join(num(v) for v in p["size"]), "{%s}" % ",".join(cf), "{%s}" % ",".join(str(v) for v in p["rgb"])]
    extra = []
    if p["group"]:
        extra.append('g="%s"' % p["group"])
    if p["shape"] != "Block":
        extra.append('shape="%s"' % p["shape"])
    return "{" + ",".join(bits + extra) + "}"


def write(models, tracks):
    L = []
    w = L.append
    w("-- GENERATED by tools/make_street_art.py from GPT's assets/world/matchday-streets (PR #49). Don't edit by hand:")
    w("-- change the converter or GPT's files and run it again. Data only; StreetArt's code is in src/MatchdayStreets.lua.")
    w("-- MODELS[name] = { parts = { {name, {size}, {x,y,z [,9 rotation]}, {r,g,b}, g = group path, shape = } }, signs = {...} }")
    w("--   positions are from the model's ground anchor (models.json origin taken off). Part name suffixes: _Home/_Trim =")
    w("--   home kit and trim, _Away/_AwayTrim = the visitors, _Fixed = keep; ClubBadge parts = where the club badge goes.")
    w("-- TRACKS[name] = { model, duration (s), groups = {...}, own = {part paths}, frames = 16 x { [group or own path] = {x,y,z, qx,qy,qz,qw} } }:")
    w("--   each pose moves a whole group (Torso, Head, LeftArm...) from its rest place: pose = frame * rest; a part listed in")
    w("--   own (a bent forearm, the selfie phone) has its own transform instead of its group's.")
    w("local StreetArt = {}")
    w("StreetArt.MODELS = {")
    for n in sorted(models):
        m = models[n]
        w('\t["%s"] = { parts = {' % n)
        for p in m["parts"]:
            w("\t\t" + lua_part(p) + ",")
        w("\t}, signs = {")
        for s in m["signs"]:
            w('\t\t{ part = %d, face = %d, canvas = {%s}, text = "%s", font = %d, ink = {%s} },' % (
                s["part"], s["face"], ",".join(num(v) for v in s["canvas"]), s["text"].replace('"', '\\"'), s["font"], ",".join(str(v) for v in s["ink"])))
        w("\t} },")
    w("}")
    w("StreetArt.TRACKS = {")
    for k in sorted(tracks):
        t = tracks[k]
        w('\t["%s"] = { model = "%s", duration = %s, still = %s, groups = {%s}, own = {%s}, frames = {' % (k, t["model"], num(t["duration"]), "true" if t["still"] else "false", ",".join('"%s"' % g for g in t["groups"]), ",".join('"%s"' % g for g in t["own"])))
        for pose in t["frames"]:
            items = []
            for g in t["groups"]:
                T, q = pose[g]
                items.append('["%s"]={%s}' % (g, ",".join(num(v) for v in list(T) + list(q))))
            w("\t\t{" + ",".join(items) + "},")
        w("\t} },")
    w("}")
    pl = json.load(open(os.path.join(SRC, "placement.json")))
    w("-- GPT's placement.json, in StadiumBuilder's ground coordinates (gate at Z 62, street at Z 76).")
    w("StreetArt.PLACEMENT = " + to_lua(pl))
    w("return StreetArt")
    open(OUT, "w").write("\n".join(L) + "\n")


def to_lua(v):
    if isinstance(v, dict):
        return "{" + ",".join('["%s"]=%s' % (k, to_lua(x)) for k, x in v.items()) + "}"
    if isinstance(v, list):
        return "{" + ",".join(to_lua(x) for x in v) + "}"
    if isinstance(v, str):
        return '"%s"' % v
    if isinstance(v, bool):
        return "true" if v else "false"
    return num(v)


def main():
    models = load_models()
    tracks, worst = load_motion(models)
    write(models, tracks)
    print("wrote", os.path.relpath(OUT, ROOT), os.path.getsize(OUT), "bytes")
    if "--check" in sys.argv:
        print("worst rigid-group fit in the loops: %.4f studs" % worst)
        for n in sorted(models):
            ps = models[n]["parts"]
            lo = np.min([p["pos"] - np.array(p["size"]) / 2 for p in ps], axis=0)
            hi = np.max([p["pos"] + np.array(p["size"]) / 2 for p in ps], axis=0)
            print("%-13s %3d parts  x %6.2f..%6.2f  y %5.2f..%5.2f  z %6.2f..%6.2f" % (n, len(ps), lo[0], hi[0], lo[1], hi[1], lo[2], hi[2]))


if __name__ == "__main__":
    main()
