"""Blender background export from generated kits. Run only in an isolated process."""
import bpy, sys, json, re, struct
from pathlib import Path

assert bpy.app.background
root = Path(sys.argv[sys.argv.index("--")+1]).resolve()
manifest = {}
for kit,source in [("Forest","ForestKit"),("Ruins","RuinsKit"),("Shared","Twistwood")]:
    bpy.ops.wm.open_mainfile(filepath=str(root/(source+".blend")),load_ui=False)
    dest = root/"NativeArt"/kit
    dest.mkdir(parents=True,exist_ok=True)
    names = ["Twistwood"] if kit=="Shared" else re.findall(r'^\{"(\w+)"',Path("src/client/"+kit+"Art.luau").read_text(),re.M)
    bpy.ops.object.select_all(action='DESELECT')
    for name in names:
        obj = bpy.data.objects[name]
        obj.location=(0,0,0)
        obj.select_set(True)
        mesh=obj.data
        bpy.context.view_layer.objects.active=obj
        # One draw material with the original face palette stored on corners.
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.quads_convert_to_tris(quad_method='FIXED',ngon_method='BEAUTY')
        bpy.ops.object.mode_set(mode="OBJECT")
        colors=mesh.color_attributes.new(name="Color",type="BYTE_COLOR",domain="CORNER")
        uv=mesh.uv_layers.new(name="UVMap")
        for face in mesh.polygons:
            color=mesh.materials[face.material_index].diffuse_color if kit!="Shared" else (1,1,1,1)
            for j,i in enumerate(face.loop_indices):
                colors.data[i].color=color
                u,v=((0,.5),(.48,0),(1,.5))[j]
                uv.data[i].uv=(u,1-((.51 if name in ("Bower","FernBank") else .01)+.48*v))
        mesh.materials.clear()
        file=dest/(name+".glb")
        bpy.ops.export_scene.gltf(filepath=str(file),export_format="GLB",use_selection=True,
            export_materials="NONE",export_vertex_color="ACTIVE",export_yup=True)
        raw=file.read_bytes()
        meta=json.loads(raw[20:20+struct.unpack_from("<I",raw,12)[0]])
        part,=meta["meshes"][0]["primitives"]
        assert {"COLOR_0","TEXCOORD_0","POSITION"}<=part["attributes"].keys()
        count=meta["accessors"][part["indices"]]["count"]//3
        assert count==len(mesh.polygons)
        manifest[kit+"/"+name]=dict(triangles=count,size=[round(obj.dimensions[i],4) for i in (0,2,1)])
        obj.select_set(False)
(root/"NativeArt"/"manifest.json").write_text(json.dumps(manifest,indent=2))
print("Verified native exports",len(manifest))
