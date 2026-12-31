import bpy,math
from math import pi,cos,sin,tau
from pathlib import Path
src=Path(__file__).parent
sc=bpy.context.scene
sc.render.fps=30
sc.frame_start=1
sc.frame_end=67
bpy.context.preferences.filepaths.save_version=0
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
def mat(name,c,m):
    x=bpy.data.materials.new(name)
    x.use_nodes=True
    shader=x.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=(*c,1)
    shader.inputs['Metallic'].default_value=m
    shader.inputs['Roughness'].default_value=.31
    shader.inputs['Emission Color'].default_value=(*c,1)
    shader.inputs['Emission Strength'].default_value=.29
    x.diffuse_color=(*c,1)
    x.metallic=m
    x.roughness=.33
    return x
gold=mat('Alama',(.94,.49,.108),.72)
iron=mat('Fier',(.079,.098,.12),.65)
silver=mat('Otel',(.45,.5,.56),.66)
patina=mat('Cocleala',(.027,.162,.133),.54)
dark=mat('Funingine',(.013,.012,.017),.28)
def group(name,pos):
    o=bpy.data.objects.new(name,None)
    sc.collection.objects.link(o)
    o.location=pos
    return o
def part(name,p,size,m=gold,parent=None,rot=0,kind='box'):
    if kind=='box':bpy.ops.mesh.primitive_cube_add(size=1)
    elif kind=='disc':bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=.5,depth=1)
    else:bpy.ops.mesh.primitive_torus_add(major_radius=.42,minor_radius=.078,major_segments=40,minor_segments=8)
    o=bpy.context.object
    o.name=name
    o.dimensions=size if kind=="box" else (size[0],size[2],size[1])
    if kind!="box":o.rotation_euler.x=pi/2
    bpy.context.view_layer.update()
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    if kind=='box':
        b=o.modifiers.new('Muchii','BEVEL')
        b.width=min(.016,min(size)*.24)
        b.segments=2
    o.parent=parent
    o.location=p
    o.rotation_euler.y=rot
    o.data.materials.append(m)
    return o
def move(obj,f,p,r=(0,0,0)):
    obj.location=p
    obj.rotation_euler=r
    obj.keyframe_insert('location',frame=f)
    obj.keyframe_insert('rotation_euler',frame=f)
part('Placa',(.3,.075,0),(1.45,.09,1.05),iron)
part('Interior',(.3,.023,0),(1.28,.022,.88),dark)
for s in (-1,1):
    part('Margine',(.3,0,.49*s),(1.46,.103,.057))
    part('Cant',(.3+.70*s,0,0),(.055,.108,1.04))
    for k in (-1,1):
        x=.30+.625*k
        part('Surub',(x,-.015,.412*s),(.091,.096,.091),silver,kind='disc')
        part('Sant',(x,-.066,.412*s),(.061,.007,.012),iron,rot=s*.5)
key=group('Cheia',(0,0,0))
part('Tija',(-.35,0,0),(1.05,.082,.065),gold,key)
for x in (-.69,-.61,-.87):
    part('Braț',(x,0,0),(.035,.106,.114),gold,key)
for x,z in [(-1.09,0),(-.98,.079),(-.98,-.079)]:
    part('Trifoi',(x,0,z),(.23,.05,.22),gold,key,kind='ring')
part('Ochi',(-.984,-.012,0),(.11,.072,.11),patina,key,kind='disc')
for i in range(4):
    x=-.23+i*.117
    height=(.12,.083,.15,.096)[i]
    part('Dinte',(x,0,height*.5),(.081,.059,height),gold,key)
    at=(x,-.079,.209)
    pin=group('Stift',at)
    part('Piston',(0,0,0),(.071,.064,.211),silver,pin)
    part('Cap',(0,0,-.093),(.089,.078,.042),gold,pin)
    for j in range(4):
        part('Arc',(x,-.062,.319+j*.025),(.074,.05,.011),patina,rot=-.19)
    for f,z in [(1,0),(11+i*2,0),(15+i*2,.056),(21+i*2,height-.061),(37,.053),(45,.0)]:
        move(pin,f,(x,-.079,.209+z))
for f,x,a in [(1,-.79,0),(17,-.04,0),(24,0,0),(29,0,-.13),(39,0,1.83),(44,0,1.56),(67,0,1.56)]:
    move(key,f,(x,-.12,-.05),(a,0,0))
part('Bucsa',(-.40,-.131,-.05),(.12,.19,.249),patina)
part('Inel',(-.46,-.135,-.05),(.024,.205,.28))
wheel=group('Roata',(.496,-.106,.084))
part('Coroana',(0,0,0),(.56,.077,.56),patina,wheel,kind='disc')
part('Filigran',(0,-.036,0),(.49,.057,.49),gold,wheel,kind='ring')
for j in range(16):
    a=j*tau/16
    part('Antrenare',(.286*sin(a),0,.286*cos(a)),(.062,.065,.087),gold,wheel,rot=a)
    if j%2==0:part('Spita',(.121*sin(a),-.067,.121*cos(a)),(.03,.02,.181),gold,wheel,rot=a)
part('Butuc',(0,-.066,0),(.16,.095,.16),silver,wheel,kind='disc')
bolt=group('Zavor',(.74,-.109,-.323))
part('Limba',(0,0,0),(1.31,.11,.165),silver,bolt)
for j in range(9):part('Cremaliera',(-.39+j*.115,0,.099),(.058,.093,.067),gold,bolt)
for f,a in [(1,0),(30,0),(42,1.64),(46,1.57),(67,1.57)]:
    move(wheel,f,(.496,-.106,.084),(0,a,0))
    move(bolt,f,(.74-.29*a,-.109,-.323))
for x in (.12,.89):part('Brida',(x,-.19,-.32),(.11,.094,.21),patina)
sc.frame_set(24)
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Zavor.blend'),compress=True)
sc.frame_set(1)
target=src.parents[1]/'Recuzita'/'Zavor.glb'
bpy.ops.export_scene.gltf(filepath=str(target),export_apply=True,export_animations=True,export_animation_mode='SCENE',export_force_sampling=True,export_frame_range=True)

# Blender 5.2 emits one animation per animated object for this scene. Join
# channels into one clip so all ornaments are sampled from the same clock.
import json,struct
def single_clip(path):
    raw=path.read_bytes()
    end=20+struct.unpack_from('<I',raw,12)[0]
    doc=json.loads(raw[20:end])
    clip=dict(name="Ritual",channels=[],samplers=[])
    for act in doc['animations']:
        for c in act['channels']:
            c['sampler']+=len(clip['samplers'])
            clip['channels'].append(c)
        clip['samplers']+=act['samplers']
    doc['animations']=[clip]
    data=json.dumps(doc,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    path.write_bytes(raw[:8]+struct.pack('<II',len(raw)-end+20+len(data),len(data))+b'JSON'+data+raw[end:])
single_clip(target)
