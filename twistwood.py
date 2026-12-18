"""Run with Blender in background factory mode from the repository root.
Writes an editable inspection file and a compact ring stream in the output directory.
"""
import bpy, math, sys
from mathutils import Vector as V
from pathlib import Path

out = Path(sys.argv[sys.argv.index("--")+1]).resolve()
out.mkdir(exist_ok=True, parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
verts, faces, strips = [], [], []
N = 12

def sweep(points, twist):
    start = len(verts)
    strips.append(len(points))
    path = [V(p[:3]) for p in points]
    axis = V((0,1,0))
    for j, (c, p) in enumerate(zip(path, points)):
        tangent = (path[min(j+1,len(path)-1)]-path[max(j-1,0)]).normalized()
        if abs(axis.dot(tangent)) > .98:
            axis = V((1,0,0))
        u = tangent.cross(axis).normalized()
        axis = u.cross(tangent).normalized()
        for k in range(N):
            a = math.tau*k/N + twist*j
            radius = p[3]*(1.16 if k%2 else .87)
            verts.append(c + radius*(math.cos(a)*axis + math.sin(a)*u))
            if j:
                i = start+j*N+k
                b = start+j*N+(k+1)%N
                faces.extend([(i-N,b-N,b),(i-N,b,i)])
    for k in range(1,N-1):
        t=len(verts)-N
        faces.extend([(start,start+k+1,start+k),(t,t+k,t+k+1)])

sweep([(0,0,-2,5),(0,0,.4,4.6),(-.6,.3,3,3.4),(-.4,.8,6,2.9),
       (1,1,9,2.5),(2.3,.2,12,2.65),(2,-.8,15,2.35),(-.4,-1,18,1.85),
       (-2,0,21,1.52),(-1,2,25,.92),(3,2,28,.16)],.125)
for k in range(7):
    a = k*math.tau/7
    sweep([(r*math.cos(a+t),r*math.sin(a+t),z,w)
           for r,t,z,w in [(1,-.52,6,1.5),(2.4,-.25,3.6,1.6),(4,0,1.55,1.36),
                           (5.6,.16,.7,1),(7,.14,.33,.6),(9+k%3,-.07,-.25,.19)]],.09)
for s in [-1,1]:
    sweep([(1,0,10,1.9),(3,s,13,1.83),(5,3*s,14.6,1.52),(8,5*s,15.2,1.32),
           (10,5*s,16,1.1),(11,6*s,19,.88),(14,6*s,22,.3)],-.13)
    sweep([(7,4*s,15,1),(10,3*s,15.9,.74),(12,2*s,17,.52),(16,2*s,18,.15)],.1)
    sweep([(-1,0,18,1.4),(-4,s*3,19,1.1),(-6,s*5,22,.8),(-8,s*7,26,.2)],.1)

mesh = bpy.data.meshes.new("Twistwood")
mesh.from_pydata(verts,[],faces)
assert not mesh.validate()
obj = bpy.data.objects.new("Twistwood",mesh)
bpy.context.collection.objects.link(obj)
mat = bpy.data.materials.new("Bark")
mat.diffuse_color=(.18,.074,.038,1)
obj.data.materials.append(mat)
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Twistwood.blend"))
# Convert Blender Z-up into Roblox Y-up, 1/100 stud quantization.
values = []
for vertex in mesh.vertices:
    x,y,z = vertex.co
    values.extend(round(n*100) for n in (x,z,-y))
(out/"rings.txt").write_text(",".join(map(str,strips))+"\n"+",".join(map(str,values)))
print(len(verts),len(faces))
