"""Build a TEST copy of the game as one Studio file, from the scripts in src/.

  python3 tools/build_place.py [out.rbxlx]      (default: FCG-League-TEST.rbxlx, not kept in git)

Open it in Studio and press Play. It is a new, unpublished place: it has no link to the live game or its saves.
NEVER publish it over the live game (the live place has settings and imported meshes this file doesn't).
Not in it: anything made by hand in Studio (the FCG_Boot mesh; the game carries on without it)."""
from pathlib import Path
import sys
import xml.etree.ElementTree as E

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "FCG-League-TEST.rbxlx"
SERVER_SCRIPT = ["StickerServer"]  # Script in ServerScriptService
SERVER = ["MatchEngine", "Season", "StadiumBuilder", "Competitions", "TradeServer", "LooksServer", "LooksWorld",
          "LivePitchServer", "FeedbackServer", "DuelServer"]  # ModuleScripts next to it
CLIENT = ["StickerBook", "Sprint"]  # LocalScripts in StarterPlayerScripts
SHARED = ["Achievements", "BadgeDesigner", "CardPlayer", "Celebrations", "ClubCrests", "Crossbar", "EastTownArt", "FootballData",
          "GroundArt", "HallOfFame", "LeagueArchArt", "LeagueTV", "LivePitch", "Looks", "LooksShop", "MascotArt", "MatchDay",
          "MatchSounds", "MatchdayStreets", "Missions", "PackShow", "PlayerShapes", "StreetArt", "Supporters", "TownArt", "TownLife", "TradeRules",
          "TrophyArt", "WorldArt"]  # ModuleScripts in ReplicatedStorage

source = {p.stem: p.read_text(encoding="utf-8") for p in (ROOT / "src").glob("*.lua")}
placed = SERVER_SCRIPT + SERVER + CLIENT + SHARED
if sorted(placed) != sorted(source):
    sys.exit("These scripts have no place here, or no file in src/: " + ", ".join(sorted(set(placed) ^ set(source))))

root = E.Element("roblox", version="4")
for t in ("null", "nil"):
    E.SubElement(root, "External").text = t
count = 0


def item(parent, kind, name=None):
    global count
    obj = E.SubElement(parent, "Item", {"class": kind, "referent": f"RBX{count}"})
    count += 1
    E.SubElement(E.SubElement(obj, "Properties"), "string", name="Name").text = name or kind
    return obj


def script(parent, name, kind="ModuleScript"):
    E.SubElement(item(parent, kind, name).find("Properties"), "ProtectedString", name="Source").text = source[name]


world = item(root, "Workspace")
floor = item(world, "Part", "Ground").find("Properties")
E.SubElement(floor, "bool", name="Anchored").text = "true"
E.SubElement(floor, "Color3uint8", name="Color3uint8").text = str(0xFF578645)
for kind, n, values in [("Vector3", "size", dict(X=680, Y=1, Z=450)),
                        ("CoordinateFrame", "CFrame", dict(X=0, Y=-.5, Z=0, R00=1, R01=0, R02=0, R10=0, R11=1, R12=0, R20=0, R21=0, R22=1))]:
    el = E.SubElement(floor, kind, name=n)
    for k, v in values.items():
        E.SubElement(el, k).text = str(v)
# the same lighting as the real game. Without it Studio takes the file for an old one and shows "Lighting Technology Migration"
light = item(root, "Lighting").find("Properties")
E.SubElement(light, "token", name="Technology").text = "5"  # Unified
E.SubElement(light, "token", name="LightingStyle").text = "0"  # Realistic (Mark, 2 Jan: shadows on)
E.SubElement(light, "bool", name="PrioritizeLightingQuality").text = "true"
# (read off the real place, 2 Jan 2027: without these the copies had no shadows and no light off the sky, and the town got tuned to that)
E.SubElement(light, "bool", name="GlobalShadows").text = "true"
E.SubElement(light, "float", name="ShadowSoftness").text = "0.2"
E.SubElement(light, "float", name="EnvironmentDiffuseScale").text = "1"
E.SubElement(light, "float", name="EnvironmentSpecularScale").text = "1"
for kind, values in [("BloomEffect", dict(Intensity=1, Size=24, Threshold=2)), ("SunRaysEffect", dict(Intensity=.01, Spread=.1))]:
    fx = item(root.find("Item[@class='Lighting']"), kind, kind[:-6]).find("Properties")
    for k, v in values.items():
        E.SubElement(fx, "float", name=k).text = str(v)
shared = item(root, "ReplicatedStorage")
for n in SHARED:
    script(shared, n)
server = item(root, "ServerScriptService")
for n in SERVER:
    script(server, n)
for n in SERVER_SCRIPT:
    script(server, n, "Script")
player = item(item(root, "StarterPlayer"), "StarterPlayerScripts")
for n in CLIENT:
    script(player, n, "LocalScript")

E.ElementTree(root).write(OUT, encoding="utf-8")
back = {j.find("Properties/string").text: j.find("Properties/ProtectedString").text
        for j in E.parse(OUT).iter("Item") if j.find("Properties/ProtectedString") is not None}
assert back == source, "the file doesn't hold the same scripts as src/"
print(f"{OUT}: {len(back)} scripts, all the same as src/")
