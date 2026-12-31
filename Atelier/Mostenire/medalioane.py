import bpy,math
from math import pi,cos,sin,tau
from pathlib import Path
src=Path(__file__).parent
sc=bpy.context.scene
sc.render.fps=30
sc.frame_start=1
sc.frame_end=76
bpy.context.preferences.filepaths.save_version=0
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
def mat(name,c,m):
    x=bpy.data.materials.new(name)
    shader=x.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=(*c,1)
    shader.inputs['Metallic'].default_value=m
    shader.inputs['Roughness'].default_value=.31
    shader.inputs['Emission Color'].default_value=(*c,1)
    shader.inputs['Emission Strength'].default_value=.5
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

red=mat('Visina',(.92,.018,.062),.21)
blue=mat('Afina',(.17,.04,.68),.38)
green=mat('Frunza',(.12,.48,.037),.28)
lemon=mat('Soare',(1,.63,.03),.36)
ivory=mat('Petale',(1,.83,.57),.22)
pink=mat('Trandafir',(.83,.051,.23),.31)
river=mat('Somes',(.02,.53,.85),.44)
def orb(x,z,r,m,d=0,y=0,rot=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
    o=bpy.context.object
    o.location=(x,y,z)
    o.scale=(r*.91,r*.63,d or r)
    o.rotation_euler.y=rot
    o.data.materials.append(m)
def stick(x,z,dx,dz,w=.045,m=gold,y=.0):
    part("Fir",(x+dx/2,y,z+dz/2),(w,w,math.hypot(dx,dz)+.016),m,rot=math.atan2(dx,dz))
def ring(r,m=gold,x=0,z=0):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=.034,major_segments=28,minor_segments=6,rotation=(pi/2,0,0))
    o=bpy.context.object
    o.location=(x,0,z)
    o.data.materials.append(m)
def petal(x,z,m,r=.103,theta=0,y=0):
    orb(x,z,r,m,2.4*r,y,theta)
def radial(n,m,r=.28,w=.09):
    for j in range(n):
        a=tau*j/n
        petal(r*sin(a),r*cos(a),m,w,a)
def build(i):
    if i in (0,1,16):
        for s in ((-1,1) if i==1 else (0,)):
            orb(s*.23,-.163,.223 if s else .31,blue if i==0 else red,.247 if s else .32)
            stick(s*.23,-.012,-s*.23,.43)
        petal(.144,.31,green,.096,2.)
    elif i==2:
        ring(.399)
        for j in range(8):
            a=pi*j/4
            stick(.35*sin(a),.35*cos(a),.08*sin(a),.08*cos(a),.03)
        petal(.066,.137,red,.1,.43)
        petal(-.066,-.137,ivory,.1,.43)
        orb(0,0,.07,gold,y=-.135)
    elif i in (3,14):
        for j in range(3):
            for l in range(3-j):
                orb((l-1+j*.5)*.242,.12-.23*j,.144,red if i==3 else blue,y=-.04*j)
        petal(-.13,.345,green,.094,-1.23)
        stick(0,.15,.13,.31)
    elif i in (4,5):
        for s in (-1,1):
            for j in range(4):
                petal(s*(.087+j*.081),.06-.078*j,green if i==4 else ivory,.086,.34*s+j*.16*s)
        orb(0,-.21,.096,gold)
    elif i in (6,9,22):
        for j in range(30):
            a=j*.324
            r=.055+.4*j/30
            orb(r*sin(a),r*cos(a),.023+.0022*j,blue if i==6 else (red if i==9 else river),y=-.006*j)
        orb(0,0,.13,lemon if i==9 else ivory)
    elif i in (7,19):
        radial(7,pink if i==7 else ivory,.224,.103)
        radial(7,red if i==7 else ivory,.112,.071)
        orb(0,0,.112,lemon,y=-.079)
    elif i in (8,10,12):
        if i==8:radial(12,lemon,.32,.067)
        c=green if i==12 else lemon
        ring(.25 if i==8 else .38,ivory)
        orb(0,0,.268 if i==8 else .378,c)
        if i!=8:
            for j in range(8):
                a=tau*j/8
                stick(0,0,.39*sin(a),.39*cos(a),.019,ivory,-.233)
    elif i==11:
        stick(-.16,-.415,.232,.687,.109,gold)
        part("Ciocan",(.068,0,.196),(.69,.234,.271),silver,rot=.32)
        part("Runa",(.063,-.115,.186),(.147,.044,.147),gold,rot=1.1)
    elif i==13:
        for s in (-1,1):orb(s*.134,0,.267,pink,.413,0,s*.627)
    elif i==15:
        orb(0,0,.468,ivory,.248)
        orb(0,0,.222,green,y=-.211)
        orb(0,0,.119,dark,y=-.298)
        orb(.06,.069,.042,ivory,y=-.37)
    elif i==17:
        for j in range(24):
            a=pi*(.1+.8*j/23)
            orb(-.38*sin(a)+.11,.39*cos(a),.045+.088*sin(pi*j/23),lemon)
        orb(.173,.072,.077,ivory)
    elif i==18:
        for x,z in [(-.178,.12),(.178,.12),(0,-.193)]:
            for j in range(6):
                a=tau*j/6
                b=a+pi/3
                stick(x+.207*sin(a),z+.207*cos(a),.207*(sin(b)-sin(a)),.207*(cos(b)-cos(a)),.047)
    elif i==20:
        for j in range(4):
            for s in (-1,1):
                orb(.154*s,.18-.14*j,.115,green,.2,rot=s*.89)
        stick(0,-.47,0,.86,.036,gold,-.087)
    elif i==21:
        for s in (-1,1):
            stick(0,-.31,s*.36,.64)
            for j in range(3):stick((.11+j*.084)*s,-.11+j*.148,(-.092 if j%2 else .174)*s,.142)
        orb(0,-.27,.13,red)
    pieces=[o for o in sc.objects if o.type=='MESH' and not o.parent]
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=pieces[0]
    for o in pieces:o.select_set(True)
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    ob=bpy.context.object
    sc.cursor.location=(0,0,0)
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    ob.name='Medalion'+str(i)
    base=group('Semn'+str(i),((i%6-2.5)*1.46,0,1.3-i//6*1.35))
    ob.parent=base
    s=(-1)**i
    turn=1 if i in (2,6,8,9,10,12,22) else 0
    for f,x,y,z,sz,theta in [(1,-.28,0,.08,.001,-1.),(15,-.29,-.16,.47,.175,-.36),(33,.014,-.34,.544,.28,.1),(47,.294,-.26,.381,.258,.36),(63,.198,-.25,.214,.12,-.23),(76,.0,-.24,.354,.001,.0)]:
        move(ob,f,(x*s,y,z),(.14*sin(i+f),theta*s+tau*turn*f/76,.48*sin(i+f)))
        ob.scale=(sz,)*3
        ob.keyframe_insert('scale',frame=f)
for i in range(23):build(i)
sc.frame_set(33)
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Medalioane.blend'),compress=True)
for o in sc.objects:
    if o.type=='EMPTY':o.location=(0,0,0)
sc.frame_set(1)
target=src.parents[1]/'Recuzita'/'Medalioane.glb'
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
