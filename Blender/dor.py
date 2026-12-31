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
def knob(name,x,y,z,r,d,a,n=28):
    bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=d,rotation=(m.pi/2,0,0))
    return finish(name,(x,y,z),a,min(d*.2,.00085))
def surface(name,x0,z0,y,w,h,depth,a,n=26,k=20):
    verts=[]
    uvs=[]
    faces=[]
    for j in range(k+1):
        for i in range(n+1):
            u,v=i/n,j/k
            x,z=2*u-1,2*v-1
            verts.append((x0+x*w*.5*(1-.055*z**8), y-depth*(1-x*x)*(1-z*z),z0+z*h*.5*(1-.071*x**8)))
            uvs.append((u,v))
            q=len(verts)-1
            if i*j:faces.append((q-n-2,q-n-1,q,q-1))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(a)
    tex=mesh.uv_layers.new(name='Ecran')
    for loop in mesh.loops:tex.data[loop.index].uv=uvs[loop.vertex_index]
    obj=bpy.data.objects.new(name,mesh)
    sc.collection.objects.link(obj)
    stuff.append(obj)
    return obj
# Private paper references outside the playable set
for j,i in enumerate((0,2)):
    ref=bpy.data.objects.new('Studiu %s'%i,None)
    sc.collection.objects.link(ref)
    ref.empty_display_type='IMAGE'
    ref.data=bpy.data.images.load(str(root/('Blender/briefs/tv/studiu%d.jpg'%i)))
    ref.rotation_euler.x=m.pi/2
    ref.empty_display_size=.71
    ref.location=((-1 if j else 1)*.86,0,.26)
    ref.hide_render=True
    ref.data.filepath='//briefs/tv/studiu%d.jpg'%i
cube('Carcasa',(0,.0,.261),(.71,.392,.458),nut,.017)
for x in [-.27,.27]:
    for y in [-.141,.141]:cube('Talpă',(x,y,.019),(.082,.069,.038),rubber,.006)
cube('Panou spate',(0,.194,.265),(.63,.048,.388),charcoal,.023)
cube('Muchie',(-.065,-.191,.267),(.561,.026,.425),brass,.012)
cube('Rama',(-.065,-.202,.267),(.552,.024,.417),rubber,.0115)
surface('Ornament',-.065,.267,-.2147,.515,.39,.002,al)
surface('Masca',-.065,.267,-.217,.509,.384,.002,rubber)
surface('Tub',-.065,.267,-.219,.488,.366,.015,glass)
cube('Selector',(.274,-.199,.263),(.123,.02,.402),charcoal,.008)
for z in [.318,.413]:knob('Disc',.273,-.224,z,.036,.034,rubber)
def frame(name,flat=False):
    sc.render.engine='CYCLES'
    sc.cycles.samples=3 if flat else 7
    sc.render.resolution_percentage=100
    sc.render.resolution_x=720
    sc.render.resolution_y=480
    sc.render.filepath=str(root/('Preview/Balans/'+name+'.png'))
    w=bpy.data.worlds.new('Studio')
    sc.world=w
    w.color=(2.,2.,2.) if flat else (.15,.145,.16)
    sc.view_settings.view_transform='Standard'
    if flat:
        w.node_tree.nodes.get('Background').inputs[0].default_value=(1,1,1,1)
        w.node_tree.nodes.get('Background').inputs[1].default_value=1
        w.color=(1.,1.,1.)
        black=mat('Siluetă',(0,0,0),1)
        sc.view_layers[0].material_override=black
        black.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(0,0,0,1)
        black.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=0
    else:
        for p,power,col in [((-.48,-.88,1.28),19,(1,.82,.59)),((.9,.58,1.47),41,(.63,.8,1)),((.68,-1,.6),6,(1,.6,.35))]:
            bpy.ops.object.light_add(type='AREA',location=p)
            l=bpy.context.object
            l.rotation_euler=(Vector((0,0,.23))-Vector(p)).to_track_quat('-Z','Y').to_euler()
            l.data.energy=power
            l.data.color=col
            l.data.size=.62
    bpy.ops.object.camera_add(location=(.75,-1.51,.752))
    cam=bpy.context.object
    sc.camera=cam
    cam.data.lens=57
    cam.rotation_euler=(Vector((0,0,.24))-cam.location).to_track_quat('-Z','Y').to_euler()
    bpy.ops.render.render(write_still=True)
if '--draft' in sys.argv:
    frame('contur',True)
    sys.exit(0)
for z in [.318,.413]:
    knob('Inel',.273,-.242,z,.032,.004,al)
    knob('Canale',.273,-.246,z,.027,.005,rubber)
    for i in range(-5,6):
        ang=i*.484
        x=.273+m.sin(ang)*.044
        mark=cube('Treaptă',(x,-.21,z+m.cos(ang)*.044),(.0018,.0015,.006 if i%2==0 else .004),ivory)
        mark.rotation_euler.y=ang
    ang=-.22 if z>.4 else .55
    cube('Reglaj',(.273,-.253,z),(.011,.013,.052),charcoal,.003).rotation_euler.y=ang
    cube('Reper',(.273+m.sin(ang)*.016,-.260,z+m.cos(ang)*.016),(.0023,.001,.012),ivory).rotation_euler.y=ang
for i in range(5):cube('Tasta',(.233+.02*i,-.217,.249),(.015,.021,.014),red if i==0 else ivory,.002)
cube('Panou radio',(.273,-.21,.141),(.11,.009,.124),rubber,.004)
for i in range(19):cube('Lamelă',(.273,-.216,.087+.006*i),(.106,.006,.0028),al if i%2==0 else charcoal,.0005)
for x in [.226,.322]:
    for z in [.074,.452]:knob('Fixare',x,-.211,z,.003,.003,brass,12)
for side in [-1,1]:
    for j in range(16):
        cube('Aerisire',(side*.355,.159-.014*j,.34),(.001,.006,.095),edge)
for j in range(21):
    cube('Aer',(-.25+j*.025,.218,.314),(.012,.002,.117),rubber)
bpy.ops.object.text_add(location=(.272,-.211,.219),rotation=(m.pi/2,0,0))
obj=bpy.context.object
obj.data.body='D O R   6 1'
obj.data.align_x='CENTER'
obj.data.size=.017
obj.data.materials.append(ivory)
bpy.ops.object.convert(target='MESH')
stuff.append(bpy.context.object)
frame('Dor')
if '--publish' in sys.argv:
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender/Dor.blend'))
    bpy.ops.object.select_all(action='DESELECT')
    for o in stuff:o.select_set(True)
    bpy.context.view_layer.objects.active=stuff[0]
    bpy.ops.object.convert(target='MESH')
    bpy.data.objects['Tub'].select_set(False)
    bpy.ops.object.join()
    bpy.context.object.name='Dor61'
    bpy.data.objects['Tub'].select_set(True)
    print("TRIS",sum(len(p.vertices)-2 for o in bpy.context.selected_objects for p in o.data.polygons))
    bpy.ops.export_scene.gltf(filepath=str(root/'Han/Dor.glb'),export_format='GLB',use_selection=True,export_yup=True)
