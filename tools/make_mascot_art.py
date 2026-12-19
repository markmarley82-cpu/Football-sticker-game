"""Turn ChatGPT's six club mascots (art/club-mascots-collection, assets/mascots/models/*.rbxmx)
into part lists in src/MascotArt.lua, the same way GroundArt holds the dugouts, so the game
builds them from code and nothing has to be imported in Studio.

    python tools/make_mascot_art.py [git ref]      (default origin/art/club-mascots-collection)
"""
import subprocess, sys
import xml.etree.ElementTree as E
from pathlib import Path

REF = sys.argv[1] if len(sys.argv) > 1 else "origin/art/club-mascots-collection"
ORDER = ["Bear", "Seagull", "Bulldog", "Sheep", "Badger", "Fox"]


def num(x):
    v = round(float(x), 4)
    return ("%g" % v) if v != int(v) else str(int(v))


def props(item):
    return item.find("Properties")


def part_line(item, group):
    p = props(item)
    name = p.find("string[@name='Name']").text
    tr = p.find("float[@name='Transparency']")
    tr = float(tr.text) if tr is not None else 0
    size = p.find("Vector3[@name='size']")
    s = [num(size.find(k).text) for k in "XYZ"]
    cf = p.find("CoordinateFrame[@name='CFrame']")
    keys = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    c = [float(cf.find(k).text) for k in keys]
    ident = all(abs(a - b) < 1e-6 for a, b in zip(c[3:], [1, 0, 0, 0, 1, 0, 0, 0, 1]))
    c = [num(v) for v in (c[:3] if ident else c)]
    argb = int(p.find("Color3uint8[@name='Color3uint8']").text)
    rgb = [(argb >> 16) & 255, (argb >> 8) & 255, argb & 255]
    extra = ""
    mesh = item.find("Item[@class='SpecialMesh']")
    if mesh is not None:
        mp = props(mesh)
        assert mp.find("token[@name='MeshType']").text == "3", "only sphere meshes are expected"
        sc = mp.find("Vector3[@name='Scale']")
        scale = [num(sc.find(k).text) for k in "XYZ"] if sc is not None else ["1", "1", "1"]
        extra += ",sph={%s}" % ",".join(scale)
    if group:
        extra += ",arm=true" if group == "WaveArm" else ""
    if tr:
        extra += ",tr=%s" % num(tr)
    return name, tr, c, '{"%s",{%s},{%s},{%s}%s}' % (name, ",".join(s), ",".join(c), ",".join(map(str, rgb)), extra)


def convert(title):
    xml = subprocess.run(["git", "show", f"{REF}:assets/mascots/models/FCG_Mascot_{title}.rbxmx"],
                         capture_output=True, check=True).stdout
    root = E.fromstring(xml).find("Item[@class='Model']")
    lines, shoulder = [], None

    def walk(item, group):
        nonlocal shoulder
        for child in item.findall("Item"):
            cls = child.get("class")
            if cls == "Model":
                walk(child, props(child).find("string[@name='Name']").text)
            elif cls == "Part":
                name, tr, c, line = part_line(child, group)
                if name == "ShoulderPivot" and group == "WaveArm":
                    shoulder = c[:3]
                if tr >= 1:
                    continue  # invisible pivots and roots aren't built
                lines.append(line)

    walk(root, None)
    assert shoulder, title + ": no WaveArm ShoulderPivot"
    return shoulder, lines


out = ["-- ChatGPT's six club mascots (art/club-mascots-collection, PR #20) as part lists, made by",
       "-- tools/make_mascot_art.py from assets/mascots/models/*.rbxmx. Don't edit by hand: re-run it.",
       "-- Each part: {name, {size}, {x,y,z [, 9 rotation numbers]}, {r,g,b}, sph={mesh scale} (a sphere),",
       "-- arm=true (the waving arm), tr=}. Feet on the ground at y=0, facing -Z. Parts named Shirt are",
       "-- painted the club colour and Trim the second colour; fur and markings keep their colours.",
       "-- shoulder = where the waving arm turns (rotate the arm parts about it, round Z).",
       "local MascotArt={}",
       "MascotArt.ORDER={%s}" % ",".join('"%s"' % t.lower() for t in ORDER),
       "MascotArt.MODELS={"]
for t in ORDER:
    shoulder, lines = convert(t)
    out.append('\t%s={title="%s",shoulder={%s},parts={' % (t.lower(), t, ",".join(shoulder)))
    out += ["\t\t" + l + "," for l in lines]
    out.append("\t}},")
out.append("}")
out.append("""
-- Build one mascot into parent at the CFrame `at` (feet on the ground). club and trim are
-- Color3s. Returns the model and a rig for MascotArt.pose.
function MascotArt.build(kind,parent,at,club,trim)
	local def=MascotArt.MODELS[kind]
	if not def then return nil end
	local model=Instance.new("Model")
	model.Name="Mascot_"..def.title
	local s=def.shoulder
	local rig={parts={},offsets={},arm={},shoulder=CFrame.new(s[1],s[2],s[3])}
	for _,d in ipairs(def.parts) do
		local p=Instance.new("Part")
		p.Name=d[1]
		p.Anchored=true
		p.CanCollide=false
		p.CanTouch=false
		p.CanQuery=false
		p.CastShadow=false
		p.Size=Vector3.new(d[2][1],d[2][2],d[2][3])
		local c=d[3]
		local cf=#c>3 and CFrame.new(c[1],c[2],c[3],c[4],c[5],c[6],c[7],c[8],c[9],c[10],c[11],c[12]) or CFrame.new(c[1],c[2],c[3])
		p.CFrame=at*cf
		p.Color=(d[1]=="Shirt" and club) or (d[1]=="Trim" and trim) or Color3.fromRGB(d[4][1],d[4][2],d[4][3])
		p.Material=Enum.Material.SmoothPlastic
		p.Transparency=d.tr or 0
		p.TopSurface=Enum.SurfaceType.Smooth
		p.BottomSurface=Enum.SurfaceType.Smooth
		if d.sph then
			local m=Instance.new("SpecialMesh")
			m.MeshType=Enum.MeshType.Sphere
			m.Scale=Vector3.new(d.sph[1],d.sph[2],d.sph[3])
			m.Parent=p
		end
		p.Parent=model
		table.insert(rig.parts,p)
		table.insert(rig.offsets,cf)
		table.insert(rig.arm,d.arm==true)
	end
	model.Parent=parent
	return model,rig
end

-- Where every part goes for the mascot standing at `at`, the waving arm turned by `wave`
-- radians round the shoulder (0 = the pose drawn, arm up). Returns parts and CFrames for
-- workspace:BulkMoveTo. Worked out from the rest pose each time, so nothing builds up.
function MascotArt.pose(rig,at,wave)
	local turn=rig.shoulder*CFrame.Angles(0,0,wave)*rig.shoulder:Inverse()
	local frames={}
	for i,o in ipairs(rig.offsets) do
		frames[i]=at*(rig.arm[i] and turn*o or o)
	end
	return rig.parts,frames
end

return MascotArt""")
Path("src/MascotArt.lua").write_bytes(("\n".join(out) + "\n").replace("\r\n", "\n").replace("\n", "\r\n").encode())
print("src/MascotArt.lua:", sum(1 for l in out if l.startswith('\t\t{')), "parts")
