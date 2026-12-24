"""Packs assets/player-shapes/<name>.obj into ONE file, player-shapes.glb, with every shape as its own named object.
(Studio's Asset Manager import turns player-shapes.obj into a single mesh; a .glb keeps the objects apart.)
Plain Python, nothing to install:  py tools/pack_player_shapes.py"""
import glob, json, os, struct
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, "assets", "player-shapes")
blob, views, accessors, meshes, nodes = bytearray(), [], [], [], []

def add(data, target, comp, count, kind, **extra):
    while len(blob) % 4: blob.append(0)
    views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(data), "target": target})
    blob.extend(data)
    accessors.append({"bufferView": len(views) - 1, "componentType": comp, "count": count, "type": kind, **extra})
    return len(accessors) - 1

tris = 0
for path in sorted(glob.glob(os.path.join(DIR, "*.obj"))):
    name = os.path.basename(path)[:-4]
    if name == "player-shapes": continue
    V, N, faces = [], [], []
    for line in open(path):
        t = line.split()
        if not t: continue
        if t[0] == "v": V.append(tuple(map(float, t[1:4])))
        elif t[0] == "vn": N.append(tuple(map(float, t[1:4])))
        elif t[0] == "f":
            c = [x.split("/") for x in t[1:]]
            c = [(int(x[0]) - 1, int(x[2]) - 1 if len(x) > 2 and x[2] else -1) for x in c]
            for i in range(1, len(c) - 1): faces.append((c[0], c[i], c[i + 1]))
    if not N:  # soft normals from the faces round each point
        acc = [[0.0] * 3 for _ in V]
        for f in faces:
            a, b, c = (V[k[0]] for k in f)
            u, w = [b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)]
            n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
            for k in f:
                for i in range(3): acc[k[0]][i] += n[i]
        N = acc
        faces = [tuple((k[0], k[0]) for k in f) for f in faces]
    index, pos, nor, idx = {}, [], [], []
    for f in faces:
        for k in f:
            if k not in index:
                index[k] = len(pos); pos.append(V[k[0]])
                n = N[k[1]]; l = sum(x*x for x in n) ** .5 or 1
                nor.append(tuple(x / l for x in n) if any(n) else (0, 1, 0))
            idx.append(index[k])
    assert len(pos) < 65536 and faces, name
    tris += len(faces)
    lo, hi = [min(p[i] for p in pos) for i in range(3)], [max(p[i] for p in pos) for i in range(3)]
    p = add(b"".join(struct.pack("<3f", *x) for x in pos), 34962, 5126, len(pos), "VEC3", min=lo, max=hi)
    n = add(b"".join(struct.pack("<3f", *x) for x in nor), 34962, 5126, len(nor), "VEC3")
    i = add(struct.pack(f"<{len(idx)}H", *idx), 34963, 5123, len(idx), "SCALAR")
    meshes.append({"name": name, "primitives": [{"attributes": {"POSITION": p, "NORMAL": n}, "indices": i}]})
    nodes.append({"name": name, "mesh": len(meshes) - 1})
    print(name, len(faces), [round(hi[k] - lo[k], 3) for k in range(3)])
while len(blob) % 4: blob.append(0)
doc = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes,
       "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}
js = json.dumps(doc).encode(); js += b" " * (-len(js) % 4)
out = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(blob)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(blob), b"BIN\0") + blob
open(os.path.join(DIR, "player-shapes.glb"), "wb").write(out)
print(len(nodes), "shapes,", tris, "triangles,", len(out), "bytes")
