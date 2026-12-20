"""Run from the project root. Validate Blender packing, asset limits and offline builds."""
import json, re, subprocess, tempfile
from pathlib import Path
from xml.etree import ElementTree as ET

limits = json.loads(Path("tests/asset_limits.json").read_text())
alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
def pair(data, i):
    return 64*alphabet.index(data[i])+alphabet.index(data[i+1])

library = Path("src/client/ArtLibrary.luau").read_text()
def verify_center(name,points):
    entry = re.search(r"\b"+name+r"=Vector3.new\(([^)]+)\)",library)
    assert entry, name
    actual = list(map(float,entry[1].split(",")))
    for i in range(3):
        values=points[i::3]
        assert abs((min(values)+max(values))/2-actual[i])<1e-5, name

def budget(name, n):
    assert 0 < n <= limits["overrides"].get(name, limits["maxTriangles"]), (name,n)
    print(name, n)

for kit in ("Forest", "Ruins"):
    generated = Path("src/client/"+kit+"Art.luau").read_text()
    template = Path(kit.lower()+"_render.lua").read_text()
    packed = generated.split("local kit={\n")[1].split("\n}\n")[0]
    assert generated == template.replace("-- PACKED GEOMETRY",packed)
    total = 0
    for line in packed.splitlines():
        name, colors, points, faces = re.findall(r'"([^"]*)"',line)
        assert len(points)%6==0 and len(faces)%7==0 and len(colors)%6==0
        for i in range(0,len(faces),7):
            ids = {pair(faces,i+j) for j in (0,2,4)}
            assert len(ids)==3 and max(ids)<len(points)//6
            assert alphabet.index(faces[i+6])<len(colors)//6
        verify_center(name,[(pair(points,i)-2048)/80 for i in range(0,len(points),2)])
        total+=len(faces)//7
        budget(name,len(faces)//7)
    assert 0 < total <= limits["kitLimits"][kit], (kit,total)
    print(kit,total)
wood = Path("src/client/Twistwood.luau").read_text()
rings = re.search(r"local strips=\{([0-9,]+)\}",wood)[1]
verify_center("Twistwood",[int(x)/100 for x in re.search(r"local points=\{(.*?)\}",wood)[1].split(",")])
budget("Twistwood",sum((int(n)-1)*24+20 for n in rings.split(",")))
assert "for i=0,18 do" in template and "for j=0,63 do" in template
budget("Violet firmament",64*35)
for width in [int(re.search(r"local n=(\d+)",template)[1]),int(re.search(r"local size=Vector2.new\((\d+)",template)[1])]:
    assert width**2<=limits["maxAtlasPixels"]
for f in Path("src").rglob("*.luau"):
    if f.name!="ArtLibrary.luau":
        assert not re.search(r"CreateEditable(Mesh|Image)",f.read_text()), f

manifest = json.loads(Path("docs/native-manifest.json").read_text())
assert len({v["id"] for v in manifest.values()})==len(manifest)==17
def verify_native(path,role):
    tree = ET.parse(path)
    found = set()
    def visit(node,parts):
        for item in node.findall("Item"):
            name = item.findtext("Properties/string[@name='Name']")
            if item.get("class")=="MeshPart" and "NativeArt" in parts:
                assert parts[-3:-1]==["DungeonClient","NativeArt"]
                key = parts[-1]+"/"+name
                assert key not in found
                found.add(key)
                spec=manifest[key]
                assert item.findtext("Properties/Content[@name='MeshContent']/uri")==spec["id"]
                for prop in ("size","InitialSize"):
                    size=item.find("Properties/Vector3[@name='"+prop+"']")
                    assert all(abs(float(size.findtext(axis))-v)<.001 for axis,v in zip("XYZ",spec["size"]))
                for flag in ("Anchored","CanCollide","CanQuery","CanTouch"):
                    assert item.findtext("Properties/bool[@name='"+flag+"']")==("true" if flag=="Anchored" else "false")
            visit(item,parts+[name])
    visit(tree.getroot(),[])
    expected={k for k in manifest if role=="Default" or (role=="Forest" and not k.startswith("Ruins/"))}
    assert found==expected, (role,found^expected)
    print(role,len(found),"verified native templates")

with tempfile.TemporaryDirectory() as tmp:
    main = Path(tmp)/"main.rbxlx"
    subprocess.run(["rojo","build","-o",str(main)],check=True)
    verify_native(main,"Default")
    for role in ("Lobby","Forest"):
        path = Path(tmp)/"preview.rbxlx"
        subprocess.run(["rojo","build",role.lower()+".project.json","-o",str(path)],check=True)
        verify_native(path,role)
        nodes = {i.findtext("Properties/string[@name='Name']"):i for i in ET.parse(path).iter("Item")}
        assert nodes["BuildRole"].findtext("Properties/string[@name='Value']")==role
        assert 'mode = "Memory"' in nodes["StorageConfig"].findtext("Properties/string[@name='Source']")
        assert not any(n.startswith("Ruins") for n in nodes if n)
        assert ("Lobby" in nodes)==(role=="Lobby")
        for name in ("ForestArt","Twistwood","ForestMap","DungeonConfig"):
            assert (name in nodes)==(role=="Forest")
        for n in ("Bootstrap","DungeonService","PlayerDataService","Protocol","CombatService"):
            assert n in nodes
print("PASS geometry, budgets, ownership and preview isolation")
