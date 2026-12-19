"""Run Blender --background --factory-startup --python ruins_kit.py -- ../../outputs.
Writes an editable scene and packs object-local geometry into RuinsArt.luau.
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
    data.append('{"%s","%s","%s","%s"},'%(name,"".join(palette),packed,tris))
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
           for z,s in [(-b,.91),(0,1),(b,.91)]],h,top)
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

rock=["62787E","596B72","798D8B","526674","83958C"]
leaf=["76AA38","98BA44","3D873A","437F36","579535"]
def oval(rows,h,n=10,top=None):
    rings([[(x+w*cos(tau*i/n),y+d*sin(tau*i/n),z) for i in range(n)]
           for x,y,z,w,d in rows],h,top)
def vine(x,y,z,length):
    end=(x+R(-.43,.43),y-.4,z-length)
    tube((x,y,z),end,.055,"315934")
    for j in range(7):
        p=V((x,y,z)).lerp(V(end),j/7)
        blade(p,((1 if j%2 else -1)*R(.3,.68),-.3,-length*.24),.28,pick(leaf))
def trim(p,w,d,h):
    block(p,(w,d,.32),h,"9EAD96")
# Monument faces local -Y. An enclosing cloak, layered cuisses, poleyns and sabatons.
slate="455762"
rim="9CAFA3"
dark="233945"
block((0,0,.45),(9,7,.9),slate,rim)
block((0,0,1.1),(8,6,.45),"546963","76933F")
oval([(0,1,1.35,3.6,1.6),(0,1,6,2.9,1.5),(0,1,12,3.5,1.65)],dark)
for s in [-1,1]:
    x=1.67*s
    block((x,-.74,1.96),(2,3.7,1.2),slate,rim)
    oval([(x,0,2,1,.95),(x,-.1,3.7,.8,1.2),(x,-.16,5.75,1.25,1.4)],"637984")
    lump((x,-1.1,5.6),(1.15,.88,2.1),rim,"7C9852")
    oval([(x,0,5.8,.97,1.1),(x,0,9.2,1.45,1.49)],slate)
    for j in range(3):
        block((x,-1.14,7+j*.61),(2.46-j*.11,1.15,.88),rock[j],rim,s*.21)
oval([(0,0,8.1,2.7,1.8),(0,0,10.7,3.56,2.22),(0,0,12.6,3.18,2.01),(0,0,13.4,1.6,1.43)],"72878A",12,rim)
oval([(0,0,8,2.84,1.96),(0,0,8.7,3,2)],dark)
for s in [-1,1]:
    for j in range(3):
        x=s*(3.93-j*.18)
        oval([(x,0,10.56+j*.81,1.93,2.08),(x,0,11.22+j*.81,1.78,1.96),
              (x,0,11.96+j*.81,1.12,1.54)],rock[2-j],10,pick(leaf))
    tube((s*4,0,11),(s*3.94,-1.8,8.85),1.32,slate)
    tube((s*4,-1.8,8.9),(s*.74,-3.26,10.7),1.1,"81969A")
    for j in range(3):
        block((s*(1.78+j*.72),-2.88+j*.29,10.25-j*.36),(.94,2.35,2.3),rock[j],rim,-s*.44)
    for j in range(4):
        block((s*(.23+j*.33),-3.7,10.66-j*.11),(.39,1.44,1.45),"97AAA3",rim,-s*.21)
    for j in range(3): vine(s*(3.6+j*.52),-1.81,13.4,R(2,5))
    for j in range(4): lump((s*(3.2+j*.5),-.7,13.55-j*.23),(.7,1,.7),pick(leaf),pick(leaf),6)
# Ceremonial blade and carved quillons
block((0,-3.35,10.4),(.55,.55,4.9),dark)
lump((0,-3.35,12.78),(.71,.66,1.38),"B3AC79",rim)
for s in [-1,1]:
    block((s*1.29,-3.4,9.18),(2.8,.83,.59),"ABA879",rim,-s*.18)
    block((s*.44,-3.37,5.11),(.79,.36,7.8),"AFBCB4")
block((0,-3.62,5.14),(.23,.21,7.9),"526875")
block((0,-3.93,9.12),(1.22,.36,1.22),"4FC2C2",rim,.785)
save("Warden")
# Great helm with recessed T visor, raised ridge and cheek guards.
oval([(0,0,13,1.5,1.45),(0,0,16.34,1.86,1.85),(0,0,17.4,1.24,1.22),(0,0,17.93,.14,.22)],slate,12)
block((0,-1.68,15.52),(3.24,.56,.56),dark)
block((0,-1.73,14.55),(.44,.55,2.15),dark)
for s in [-1,1]:
    block((s*.99,-1.5,14.25),(1.4,.91,2.03),"718895",rim,s*.14)
    block((s*.85,-1.71,16.08),(1.98,.64,.48),rim,rim,s*.18)
    block((s*.81,-1.95,15.56),(1.26,.1,.12),"80F7F2")
block((0,-1.38,16.93),(.34,1,1.96),rim)
# Swept ear guards, crown fins and overlapping gorget scales.
for s in (-1,1):
    oval([(1.6*s,.2,15,.46,.84),(1.85*s,.26,16.5,.39,.61),(2.04*s,.61,18.4,.04,.05)],slate,7,rim)
    for i in range(3):
        block((s*(1.48+.16*i),-1.24,15.3-.47*i),(.39,.51,.8),rock[i%3],rim,-s*.34)
        block((s*(2.36+.54*i),-1.48,12.35-.16*i),(.76,.43,1.03),slate,rim,s*.24)
    tube((s*.22,-2.02,15.53),(s*1.46,-2.02,15.86),.075,"77FFF6")
for s in (-1,1):
    for j in range(3):
        tube((s*(.42+j*.27),-2.01,13.8),(s*(.58+j*.27),-2.01,14.9),.07,dark)
    tube((s*1.5,-.45,16.2),(s*2.18,.31,18.26),.12,"B8A068")
save("WatchHelm")
# Archivolt in paired courses with a pronounced keystone.
for j in range(17):
    t=(j-8)*pi/17
    for r,w,b in [(9,2.4,4.2),(10.52,.69,4.66)]:
        block((r*sin(t),0,r*cos(t)),(r*pi/17+.04,b,w),pick(rock),pick(leaf) if r>10 else rim,-t)
block((0,-.22,9.14),(2.45,5,4.3),slate,rim)
for j in range(9):
    a=R(-1.35,1.35)
    vine(10.4*sin(a),-2.32,10.4*cos(a),R(1.7,5.8))
save("Archivolt")
for j in range(8):
    block((0,0,j*2+1),(4.7+R(-.11,.13),4.72,2.04),pick(rock),"8A9890")
for z,w in [(.5,6),(1.35,5.52),(2,5.11),(12.7,5.13),(13.44,5.64),(14.2,6.15),(15.21,6.5)]:
    block((0,0,z),(w,w,.8),slate if w<5.6 else "87968B",rim)
for s in [-1,1]:
    block((s*1.82,-2.31,7.37),(.46,.6,10.64),"98A49B")
    for j in range(4): vine(s*(1+j*.63),-3.1,15.76,R(2.3,6.41))
for j in range(8):
    a=tau*j/8
    lump((2.2*cos(a),2.24*sin(a),15.93),(1.4,1.48,.92),"477B36",pick(leaf),6)
save("Stele")
# Slab with worn edges and inset bevels
block((0,0,0),(1,1,1),"87938C","A8ACA0")
save("Ashlar")
for j in range(12):
    a=tau*j/12
    lump((.29*cos(a),.3*sin(a),R(-.17,.21)),(.28,.29,R(.45,.72)),pick(["134940","115240","285E41"]),pick(["548637","397A46","659844"]),7)
for j in range(17):
    a=j*2.4
    lump((.44*cos(a),.44*sin(a),R(-.12,.34)),(.13,.15,.31),"2A643D",pick(leaf),5)
# Long overlapping pointed sprays, with highlighted leaf folds.
for i in range(48):
    t=i*2.4
    x,y=.41*cos(t),.42*sin(t)
    z=R(-.26,.29)
    for j in (-1,0,1):
        a=t+j*.56
        blade((x,y,z),(.19*cos(a),.19*sin(a),R(-.18,.07)),.052,pick(["158071","23956D","71B94D","9ACC4E","378E43","147254"]))
# Append pendant vines to the same resource so the atlas fits on budget.
start=len(verts)
for j in range(6):
    vine(R(-2.8,2.8),0,0,R(3,8))
for j in range(start,len(verts)):
    x,y,z=verts[j]
    verts[j]=(x*.139,y*.14-.32,z*.112-.04)
save("Bower")
for j in range(9):
    a=j*2.4
    lump((2.8*cos(a),1.63*sin(a),R(-.18,.43)),(R(.62,1.6),R(.63,1.38),R(1.3,2.32)),pick(rock),pick(leaf),6)
    for k in range(9):
        t=k*2.4
        blade((3*cos(a),2*sin(a),0),(cos(t)*1.3,sin(t)*1.3,R(.87,2.74)),R(.11,.33),pick(leaf))
for j in range(6):
    x,y=R(-3,3),R(-1.8,1.8)
    oval([(x,y,.2,.13,.13),(x,y,1.56,.08,.08)],"ACF2EF",6)
    oval([(x,y,1.28,.61,.61),(x,y,1.66,.37,.37),(x,y,1.83,.12,.12)],"26CBFF",7,"B2FAFF")
for i in range(74):
    a=i*2.4
    blade((R(-3,3),R(-1.7,1.7),-.5),(.6*cos(a),.6*sin(a),R(.95,2)),.15,pick(leaf))
save("FernBank")
# Eight bronze ribs rise from a fluted basalt foot, with open diamond tracery.
gold="C79754"
bronze="744335"
oval([(0,0,0,1.5,1.5),(0,0,.3,1.5,1.5),(0,0,.58,1.14,1.14),
      (0,0,2.45,.87,.87),(0,0,2.8,1.24,1.24),(0,0,3,1.18,1.18)],slate,8,rim)
for z,w in [(.54,1.19),(2.45,1),(2.94,1.3),(3.68,1.71)]:
    oval([(0,0,z,w,w),(0,0,z+.11,w,w)],gold,16)
oval([(0,0,3,1,1),(0,0,3.31,1.4,1.4),(0,0,3.7,1.7,1.7)],bronze,16,"F78937")
def polar(t,r,z): return (cos(t)*r,sin(t)*r,z)
for i in range(8):
    a=tau*i/8
    tube(polar(a,1.13,.61),polar(a,.89,2.45),.09,rim)
    tube(polar(a,1.17,3),polar(a,1.8,3.83),.12,gold)
    for s in [-1,1]:
        tube(polar(a,1.69,3.74),polar(a+s*pi/8,1.53,4.46),.064,bronze)
        tube(polar(a,1.28,5.17),polar(a+s*pi/8,1.53,4.46),.061,gold)
    oval([(*polar(a,1.29,5.1),.13,.13),(*polar(a,1.32,5.52),.012,.012)],gold,5)
    tube(polar(a,1.28,5.15),polar(a+pi/4,1.28,5.15),.066,gold)
save("Vigil")
# Broken shrine with a dark recess framed by beaten gold and rooted talons.
oval([(0,0,0,2.46,1.49),(0,0,.64,2.08,1.17),(-.08,0,1.32,1.91,.71),
      (.05,0,5.42,1.93,.69),(.18,0,6.04,1.41,.61),(.49,0,6.73,.26,.3)],dark,10,slate)
for s in (-1,1):
    oval([(1.72*s,0,.19,.83,1.21),(1.91*s,0,1.55,.43,.82),
          (1.74*s,0,4.88,.22,.64),(1.54*s,0,5.98,.06,.19)],"63717F",7,rim)
    for side in (-1,1):
        tube((1.52*s,side*.68,1.48),(1.52*s,side*.68,5.2),.064,gold)
        tube((1.52*s,side*.68,5.2),(.19,side*.65,6.15),.064,gold)
    for j in range(4):
        lump((s*(1.1+.37*j),-.79,.37),(.52,.58,R(.5,1.32)),rock[j],leaf[j])
    vine(1.89*s,-.52,4.89,2.86)
save("Oathstone")
for j in range(6):
    vine(R(-2.8,2.8),0,0,R(3,8))
save("Ivyfall")
bpy.ops.wm.save_as_mainfile(filepath=str(out/"RuinsKit.blend"))
Path("src/client/RuinsArt.luau").write_text(Path("ruins_render.lua").read_text(encoding="utf-8").replace("-- PACKED GEOMETRY","\n".join(data[:-1])),encoding="utf-8",newline="\n")
