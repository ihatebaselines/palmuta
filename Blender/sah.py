from pathlib import Path
import math as m
import bpy
import sys
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.unit_settings.system='METRIC'
def mat(name,c,rough=.44,metal=0):
    a=bpy.data.materials.new(name)
    a.diffuse_color=(*c,1)
    a.roughness=rough
    a.metallic=metal
    sh=a.node_tree.nodes.get('Principled BSDF')
    sh.inputs['Base Color'].default_value=(*c,1)
    sh.inputs['Roughness'].default_value=rough
    sh.inputs['Metallic'].default_value=metal
    return a
nut=mat('Nuc',(.22,.072,.022))
edge=mat('Baiț',(.096,.028,.012))
ivory=mat('Faianță',(.82,.62,.34))
rubber=mat('Ebonită',(.012,.009,.009),.3)
charcoal=mat('Antracit',(.036,.03,.029))
brass=mat('Bronz',(.62,.38,.16),.32,.56)
al=mat('Aluminiu',(.48,.44,.37),.29,.62)
red=mat('Rubin',(.74,.026,.008),.19)
glass=mat('CRT',(.038,.063,.078),.17)
stuff=[]
def finish(name,p,a,b=.0):
    obj=bpy.context.object
    obj.name=name
    obj.location=p
    obj.data.materials.append(a)
    if b:
        bev=obj.modifiers.new('Rotunjire','BEVEL')
        bev.segments=3 if b>.006 else 2
        bev.width=b
        bev.harden_normals=True
        obj.modifiers.new('Normale','WEIGHTED_NORMAL')
    stuff.append(obj)
    return obj
def cube(name,p,d,a,b=.0):
    bpy.ops.mesh.primitive_cube_add(size=1)
    bpy.context.object.dimensions=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(name,p,a,b)

ref=bpy.data.objects.new('Staunton',None)
sc.collection.objects.link(ref)
ref.empty_display_type='IMAGE'
ref.data=bpy.data.images.load(str(root/'Blender/briefs/sah/studiu.jpg'))
ref.rotation_euler.x=m.pi/2
ref.location=(0,.31,.16)
ref.empty_display_size=.52
ref.show_in_front=False
def ring(shape,a,n=28):
    verts=[]
    faces=[]
    for j,(r,z) in enumerate(shape):
        for i in range(n):
            t=m.tau*i/n
            verts.append((.001*r*m.cos(t),.001*r*m.sin(t),.001*z))
            if j:
                p=(j-1)*n+i
                q=(j-1)*n+(i+1)%n
                faces.append((p,q,q+n,p+n))
    faces+=[tuple(reversed(range(n))),tuple(range(len(verts)-n,len(verts)))]
    mesh=bpy.data.meshes.new("Profile")
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(a)
    for f in mesh.polygons:
        if len(f.vertices)==4:f.use_smooth=True
    o=bpy.data.objects.new('Strunjit',mesh)
    sc.collection.objects.link(o)
    stuff.append(o)
    return o
def bead(x,y,z,r,a):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=r*.001)
    for f in bpy.context.object.data.polygons:f.use_smooth=True
    return finish('Mărgea',(.001*x,.001*y,.001*z),a)
def box(x,y,z,w,h,d,a,b=.3):
    return cube("Tei",(.001*x,.001*y,.001*z),(.001*w,.001*h,.001*d),a,b*.001)
def group(name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in stuff:o.select_set(True)
    bpy.context.view_layer.objects.active=stuff[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    o=bpy.context.object
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    o.name=name
    o.data.name=name
    stuff.clear()
    return o
def piece(i,a):
    base=[12,15,16,13.6,18.3,20][i]
    r=base
    ring([(r-.9,0),(r,.9),(r,2.4),(r-.6,3),(r-1.6,3.55),(r-.4,4.6),(r-.5,6.1),(r-1.5,8),(r-3.5,9.3),(.64*r,11),(.73*r,12),(.72*r,13),(.55*r,14)],a)
    if i==0:
        ring([(7.2,12),(5.4,17),(4.5,24),(5.5,29),(9,30),(9.3,31),(8,32),(5,32.8)],a)
        bead(0,0,40.5,9.5,a)
    if i==1:
        ring([(10,12),(12,14),(12,16),(10,17)],a)
        profile=[(-11,16),(-12,33),(-10,43),(-6,52),(-3,54),(-1,60),(2,54),(7,53),(10,48),(20,41),(17,34),(14,34),(7,37),(3,35),(7,25),(11,16)]
        pts=[(x*.006,y*.001,z*.001) for x in (-1,1) for y,z in profile]
        n=len(profile)
        faces=[tuple(range(n)),tuple(reversed(range(n,2*n)))]
        for j in range(n):
            k=(j+1)%n
            faces.append((j,j+n,k+n,k))
        mesh=bpy.data.meshes.new('Armăsar')
        mesh.from_pydata(pts,[],faces)
        mesh.materials.append(a)
        o=bpy.data.objects.new('Armăsar',mesh)
        sc.collection.objects.link(o)
        stuff.append(o)
        b=o.modifiers.new('Buză','BEVEL')
        b.width=.0018
        b.segments=3
        for s in [-1,1]:
            bead(s*5.9,5.9,48,1.35,brass)
            bead(s*5.9,15.8,40,.93,edge)
        for j in range(7):
            box(0,-11.2+.22*j*j,27+3.99*j,9.7,4.8,2.64,a,.65).rotation_euler.x=-.3
    if i in (2,4,5):
        h=[0,0,41,0,54,60][i]
        ring([(r*.6,13),(r*.44,18),(.342*r,h*.64),(r*.33,h-9),(r*.42,h-4),(r*.71,h-2),(r*.76,h),(r*.75,h+1),(r*.51,h+2),(r*.66,h+3),(r*.65,h+4),(r*.39,h+5)],a)
        if i==2:
            mitre=ring([(6,45),(8,48),(9,52),(8.5,56),(6,60),(2,64),(1.6,65)],a)
            bead(0,0,67,3,a)
            cut=box(-3,0,61,1.7,24,17,edge,0)
            cut.rotation_euler.y=-.51
            mod=mitre.modifiers.new('Mitre','BOOLEAN')
            mod.operation='DIFFERENCE'
            mod.object=cut
            bpy.context.view_layer.objects.active=mitre
            bpy.ops.object.modifier_apply(modifier=mod.name)
            stuff.remove(cut)
            bpy.data.objects.remove(cut,do_unlink=True)
        if i==4:
            ring([(6,58),(8,66),(13,74),(14,76),(12,77),(9,77),(4,79)],a)
            for k in range(9):bead(12*m.cos(m.tau*k/9),12*m.sin(m.tau*k/9),77,2.21,a)
            bead(0,0,80,5,a)
        if i==5:
            ring([(6,64),(8,68),(12,72),(14,75),(14,77),(10,78),(5,79)],a)
            box(0,0,86,4.4,6,18,a,.7)
            box(0,0,89,13,5.4,4,a,.65)
    if i==3:
        ring([(10,13),(9,19),(8,33),(9,37),(12,38),(12,40),(11,41),(13,42),(13,49),(9,49),(9,47)],a)
        for j in range(6):
            t=m.tau*j/6
            box(10*m.cos(t),10*m.sin(t),52,5.44,7.3,6,a,.45).rotation_euler.z=t
figs=[]
for i in range(6):
    piece(i,ivory)
    fig=group("A"+str(i+1))
    fig.location=((i-2.5)*.056,0,0)
    if i==1:fig.rotation_euler.z=-1.24
    figs.append(fig)
def photo(name,loc,at,lens,flat=False):
    sc.render.engine='CYCLES'
    sc.cycles.samples=4 if flat else 9
    sc.render.resolution_percentage=100
    sc.render.resolution_x=960
    sc.render.resolution_y=540
    sc.render.filepath=str(root/('Preview/Balans/'+name+'.png'))
    w=bpy.data.worlds.new('Studio')
    sc.world=w
    w.color=(2.,2.,2.) if flat else (.24,.22,.21)
    w.node_tree.nodes.get('Background').inputs[0].default_value=(*w.color,1)
    if flat:
        sc.view_settings.view_transform='Standard'
        black=mat('Silueta',(0,0,0),1)
        sc.view_layers[0].material_override=black
        black.node_tree.nodes.get('Principled BSDF').inputs['Specular IOR Level'].default_value=0
    bpy.ops.object.camera_add(location=loc)
    cam=bpy.context.object
    sc.camera=cam
    cam.data.lens=lens
    cam.rotation_euler=(Vector(at)-cam.location).to_track_quat('-Z','Y').to_euler()
    bpy.ops.render.render(write_still=True)
if '--draft' in sys.argv:
    photo('contur-sah',(.052,-.62,.105),(0,0,.048),61,True)
    sys.exit(0)

for i in range(6):
    piece(i,rubber)
    f=group("N"+str(i+1))
    figs.append(f)
honey=mat('Paltin',(.71,.405,.197))
box(0,0,-13,502,502,23,edge,4.)
box(0,0,-5,497,497,6,nut,2)
for i in range(8):
    for j in range(8):box(55*(i-3.5),55*(j-3.5),-1.05,55,55,2.1,honey if (i+j)%2 else edge,.19)
for side in [-1,1]:
    for v in [222,243]:
        box(v*side,0,-.96,2,2*v,2,brass)
        box(0,v*side,-.96,2*v,2,2,brass)
    for k in range(-10,11):
        for x,y in [(k*22,side*232.5),(side*232.5,k*22)]:
            box(x,y,-1,9,9,2,brass,.15).rotation_euler.z=m.pi/4
            box(x,y,-.92,5,5,2,red if k%2 else edge,.1).rotation_euler.z=m.pi/4
board=group("Tabla")
for i,o in enumerate(figs):
    o.location=((i%6-2.5)*.055,.33 if i>5 else -.33,0)
    if i%6==1:o.rotation_euler.z=1.36 if i>=6 else -1.36
for s in [-1,1]:
    for i,k in enumerate([3,1,2,4,5,2,1,3]):
        for row,t in [(3.5,k),(2.5,0)]:
            f=figs[(6 if s==1 else 0)+t].copy()
            f.location=((i-3.5)*.055,s*.055*row,0)
            sc.collection.objects.link(f)
for p,power,col in [((-.3,-.5,.65),6,(1,.82,.59)),((.24,.2,.7),9,(.63,.8,1)),((.4,-.23,.3),2,(1,.6,.35))]:
    bpy.ops.object.light_add(type='AREA',location=p)
    l=bpy.context.object
    l.rotation_euler=(-Vector(p)).to_track_quat('-Z','Y').to_euler()
    l.data.energy=power
    l.data.color=col
    l.data.size=.34
for f in figs:f.hide_render=True
if '--publish' in sys.argv:
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender/Sah.blend'))
    bpy.ops.object.select_all(action='DESELECT')
    for f in figs+[board]:f.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(root/'Han/Sah/Tei.glb'),export_format='GLB',use_selection=True,export_yup=True)
else:
    photo("Sah",(.41,-.92,.563),(0,0,.043),47)
    photo("Cal",(-.107,-.463,.15),(-.126,-.164,.036),56)
    photo("Tabla",(0,-.32,1.08),(0,0,.012),41)
