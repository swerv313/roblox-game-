"""Run Blender --background --factory-startup --python forest_kit.py -- ../../outputs.
Writes an editable scene and packs object-local geometry into ForestArt.luau.
"""
import bpy, sys, random, math
from mathutils import Vector as V
from pathlib import Path
from math import sin,cos,tau,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
out=Path(sys.argv[sys.argv.index("--")+1]).resolve()
out.mkdir(exist_ok=True,parents=True)
rng=random.Random(843)
R=rng.uniform
pick=rng.choice
alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
def pair(x):
    assert 0 <= x < 4096
    return alphabet[x//64]+alphabet[x%64]
scene=bpy.context.scene
data=[]
verts,faces,colors=[],[],[]
def face(indices,color):
    faces.append(indices)
    colors.append(color)
def save(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    assert not mesh.validate(), name
    mesh.calc_loop_triangles()
    ob=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(ob)
    ob.location=((len(data)%4)*36,(len(data)//4)*36,0)
    palette=list(dict.fromkeys(colors))
    assert len(palette)<=64
    for h in palette:
        mat=bpy.data.materials.get(h) or bpy.data.materials.new(h)
        mat.diffuse_color=(*[(int(h[i:i+2],16)/255)**2.2 for i in (0,2,4)],1)
        ob.data.materials.append(mat)
    for f,c in zip(mesh.polygons,colors):
        f.material_index=palette.index(c)
    packed="".join(pair(round(v*80)+2048) for p in mesh.vertices for v in (p.co.x,p.co.z,-p.co.y))
    tris="".join("".join(pair(i) for i in tri.vertices)+alphabet[mesh.polygons[tri.polygon_index].material_index] for tri in mesh.loop_triangles)
    if name not in ("Masonry","Crest","Halo") and not name.endswith(("1","2")): data.append('{"%s","%s","%s","%s"},'%(name,"".join(palette),packed,tris))
    print(name,len(verts),len(mesh.loop_triangles))
    verts.clear()
    faces.clear()
    colors.clear()
def rings(rows,h,top=None):
    n=len(rows[0])
    first=len(verts)
    for j,row in enumerate(rows):
        t=len(verts)
        verts.extend(row)
        if j:
            for i in range(n):
                a,b=t+i,t+(i+1)%n
                face([a-n,b-n,b,a],h)
    face(list(range(first+n-1,first-1,-1)),h)
    face(list(range(t,t+n)),top or h)
def lump(p,size,h,top,n=8):
    x,y,z=p
    w,d,b=size
    edge=[(cos(tau*i/n)*R(.81,1.14),sin(tau*i/n)*R(.84,1.1)) for i in range(n)]
    rings([[(x+dx*w*s,y+dy*d*s,z+b*(a+R(-.06,.06))) for dx,dy in edge]
           for s,a in [(.87,-.5),(1.06,.14),(.79,.46)]],h,top)
def block(p,size,h,top=None,tilt=0):
    w,d,b=[v/2 for v in size]
    cut=min(w,d)*.26
    plan=[(-w+cut,-d),(w-cut,-d),(w,-d+cut),(w,d-cut),(w-cut,d),(-w+cut,d),(-w,d-cut),(-w,-d+cut)]
    rings([[(p[0]+s*x*cos(tilt)-z*sin(tilt),p[1]+s*y,p[2]+z*cos(tilt)+s*x*sin(tilt)) for x,y in plan]
           for z,s in [(-b,.91),(-b*.81,1),(b*.83,1),(b,.91)]],h,top)
def blade(p,delta,width,h):
    a=V(p)
    d=V(delta)
    side=d.cross(V((0,0,1))).normalized()*width
    m=a+d*.55+V((0,0,d.length*.16))
    t=len(verts)
    verts.extend([a,m+side,m+V((0,0,width*.5)),m-side,a+d])
    for row in [(0,1,2),(2,1,4),(0,2,3),(3,2,4)]:
        face([t+j for j in row],h)
def tube(a,b,r,h):
    a,b=V(a),V(b)
    d=(b-a).normalized()
    u=d.orthogonal().normalized()
    w=d.cross(u)
    rings([[p+r*(u*cos(i*pi/2)+w*sin(i*pi/2)) for i in range(4)] for p in (a,b)],h)
moss=["719B3C","487635","96AD40","336343"]
stone=["727A81","5C6571","848784","6A7176"]
for i in range(3):
    lump((0,0,0),(.55,.52,.91),"605F62",["9D988A","81847F","969999"][i],7+i)
    save("Flag"+str(i))
for i in range(2):
    lump((0,0,0),(.56,.52,1),pick(stone),"5E753B")
    for j in range(5):
        a=tau*j/5
        lump((.32*cos(a),.31*sin(a),.33),(.23,.24,R(.22,.34)),pick(moss),pick(moss),6)
    for j in range(4):
        a=tau*j/4+i
        lump((.36*cos(a),.36*sin(a),-.15),(.17,.15,.54),stone[j],moss[j],5)
    save("Bluff"+str(i))
for i in range(2):
    for j in range(12):
        a=j*2.4
        r=R(.1,.42)
        lump((r*cos(a),r*sin(a),R(-.23,.24)),(R(.22,.35),R(.21,.35),R(.45,.8)),
             pick(["18433B","1A503C","236144"]),pick(["588A43","388445","59994C"]),6)
    save("Crown"+str(i))
for i in range(2):
    for j in range(9):
        x,y=R(-3.3,3.3),R(-1.5,1.5)
        for k in range(7):
            a=k*2.4+j
            r=R(.3,1.45)
            blade((x,y,-.12),(r*cos(a),r*sin(a),R(.64,1.91)-.32*r),R(.16,.36),pick(moss))
    for j in range(4):
        x,y=R(-3,3),R(-1,1)
        lump((x,y,.24),(.63,.55,.62),"3F5255",pick(moss),6)
    # Paired leaflets following the curve of each fern.
    for s in [-1,1]:
        for j in range(1,8):
            t=j/8
            for side in [-1,1]:
                blade((s*t*1.6,0,2.4*t-t*t),(.48*s,side*(.72-.55*t),.23),.13,moss[j%4])
    save("Brush"+str(i))
for j in range(5):
    x=R(-1.6,1.6)
    z=-R(2.6,6)
    tube((x,0,0),(x,-.3,z),.052,"375B2D")
    for k in range(8):
        s=(-1)**k
        blade((x,-.04*k,z*k/8),(s*.62,-.36,-1.15),.39,pick(moss))
save("Drape")
# Capped stone piers and fragmented arcades
for j in range(7):
    block((0,0,1+2*j),(3.65+(.72 if j in [0,6] else 0),4,1.98),pick(stone),pick(moss) if j==6 else None)
for j in range(4):
    a=(j+.5)*.245
    block((7-7*cos(a),0,14+7*sin(a)),(1.87,3.6,2.96),pick(stone),pick(moss),pi/2-a)
for side in [-1,1]:
    for j in range(4):
        block((1.48*side,-1.89,1.2+j*3.7),(.62,.54,2.2),stone[j],moss[j],.04*side)
    for j in range(9):
        blade((side*1.6,-2,14-j*.46),((-.44 if j%2 else .44),-.34,-.78),.29,moss[j%4])
save("Arcade")
for j in range(5):
    for i in range(3):
        block(((i-1)*3.6+(j%2)*.46,0,1.26*j),(3.58,1.9,1.25),pick(stone),pick(moss) if j==4 else None)
save("Masonry")
# A tree of life emblem in warm pale brass
gold="F6CD80"
tube((0,0,-2),(0,0,2.55),.14,gold)
for s in (-1,1):
    for i in range(3):
        z=i*.81-.68
        x=s*(1.42-.29*i)
        tube((0,0,z),(x,0,z+.88),.097,gold)
        tube((x,0,z+.88),(x*1.1,0,z+1.46),.07,gold)
        tube((x*.65,0,z+.57),(x*.69,0,z+1.1),.071,gold)
    tube((0,0,-1.38),(s*.85,0,-2.1),.12,gold)
save("Crest")
for i in range(3):
    x,y,k=[(0,0,1.0),(1,.1,.6),(-.65,-.48,.42)][i]
    tube((x,y,0),(x+.14,y,1.46*k),.139*k,"B7F8FF")
    rings([[(x+.14+r*k*cos(j*pi/6),y+r*k*sin(j*pi/6),z*k) for j in range(12)]
           for r,z in [(.21,1.24),(1,1.47),(.74,1.85),(.24,2.09)]],"258BDC","8CEBFF")
save("Mycena")
for i in range(10):
    a=i*pi/5
    block((8.3*cos(a),0,8.3*sin(a)),(5.27,1.33,1.36),"675C74","908A99",a+pi/2)
save("Halo")
bpy.ops.wm.save_as_mainfile(filepath=str(out/"ForestKit.blend"))
target=Path("src/client/ForestArt.luau")
template=Path("forest_render.lua").read_text(encoding="utf-8")
target.write_text(template.replace("-- PACKED GEOMETRY","\n".join(data)),encoding="utf-8",newline="\n")
