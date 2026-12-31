"""Run from the Godot project root with Blender 5.2 --background --python."""
import bpy, math
from mathutils import Vector
from pathlib import Path
from math import sin,cos,pi
P=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene
S.render.fps=24
S.frame_start=1
S.frame_end=97
def coat(name,rgb,m=0,r=.38):
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(*rgb,1.)
    mat.roughness=r
    mat.metallic=m
    mat.use_nodes=True
    v=mat.node_tree.nodes.get('Principled BSDF')
    v.inputs['Base Color'].default_value=mat.diffuse_color
    v.inputs['Roughness'].default_value=r
    v.inputs['Metallic'].default_value=m
    return mat
red=coat('Visiniu',(.48,.029,.017),.12,.28)
black=coat('Bachelita',(.015,.021,.027),.21,.26)
grip=coat('Cauciuc',(.008,.009,.012),0,.76)
brass=coat('Alama',(.64,.34,.086),.7,.26)
metal=coat('Inox',(.54,.55,.57),.88,.18)
def empty(n,p,parent=None):
    a=bpy.data.objects.new(n,None)
    S.collection.objects.link(a)
    a.parent=parent
    a.location=p
    a.empty_display_size=.036
    return a
def obj(name,mat,p,parent,bevel=.0):
    a=bpy.context.object
    a.name=name
    a.data.materials.append(mat)
    a.parent=parent
    a.location=p
    if bevel:
        b=a.modifiers.new('Raza','BEVEL')
        b.width=bevel
        b.segments=2
        a.modifiers.new('Normale','WEIGHTED_NORMAL')
    return a
def box(n,mat,p,d,parent,b=.003):
    bpy.ops.mesh.primitive_cube_add(size=1)
    a=bpy.context.object
    a.dimensions=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return obj(n,mat,p,parent,b)
def cylinder(n,mat,p,r,h,parent,rot=(0,0,0),b=.002,v=20):
    bpy.ops.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=h,rotation=rot)
    return obj(n,mat,p,parent,b)
def lathe(n,mat,section,parent):
    pts=[];faces=[]
    for j,(z,r) in enumerate(section):
        for i in range(32):
            a=2*pi*i/32
            pts.append((r*cos(a),r*sin(a),z))
            if j:
                x=(j-1)*32+i
                y=(j-1)*32+(i+1)%32
                faces.append((x,y,y+32,x+32))
    faces.extend([tuple(reversed(range(32))),tuple(range(len(pts)-32,len(pts)))])
    mesh=bpy.data.meshes.new(n)
    mesh.from_pydata(pts,[],faces)
    mesh.update()
    mesh.materials.append(mat)
    for f in mesh.polygons:f.use_smooth=len(f.vertices)==4
    a=bpy.data.objects.new(n,mesh)
    S.collection.objects.link(a)
    a.parent=parent
    return a
def arch(n,mat,pts,r,parent):
    c=bpy.data.curves.new(n,'CURVE')
    c.dimensions='3D';c.resolution_u=4;c.bevel_depth=r;c.bevel_resolution=1
    s=c.splines.new('POLY');s.points.add(len(pts)-1)
    for i,p in enumerate(pts):s.points[i].co=(*p,1)
    c.materials.append(mat)
    a=bpy.data.objects.new(n,c)
    S.collection.objects.link(a)
    a.parent=parent
    bpy.context.view_layer.objects.active=a
    bpy.ops.object.convert(target='MESH')
    return bpy.context.object
body=empty('Cazan',(-.52,.04,0))
lathe('Cuva',red,[(.036,.10),(.04,.121),(.052,.13),(.057,.131),(.185,.146),(.195,.146)],body)
lathe('Banda',grip,[(.171,.148),(.176,.155),(.18,.158),(.2,.158),(.207,.155),(.209,.149)],body)
lathe('Motor',black,[(.207,.146),(.233,.145),(.26,.137),(.279,.12),(.289,.09),(.291,.064)],body)
lathe('Inel',brass,[(.165,.145),(.17,.147)],body)
arch('Maner',grip,[(.092*cos(i*pi/20),0,.28+.055*sin(i*pi/20)) for i in range(21)],.011,body)
cylinder('Mosor',black,(0,0,.291),.065,.009,body)
box('Buton',red,(.055,-.056,.29),(.029,.032,.011),body)
for side in [-1,1]:
    p=side*.128,.07,.057
    cylinder('Roata',grip,p,.057,.032,body,(0,pi/2,0),.006)
    cylinder('Butuc',red,(side*.146,.07,.057),.042,.009,body,(0,pi/2,0))
    cylinder('Ax',brass,(side*.151,.07,.057),.009,.006,body,(0,pi/2,0))
    cylinder('Rola',grip,(side*.075,-.089,.024),.024,.029,body,(0,pi/2,0))
    for j in range(8):
        a=side*(.83+j*.094)
        f=box('Aerisire',grip,(.143*sin(a),-.143*cos(a),.231),(.006,.006,.029),body,.001)
        f.rotation_euler.z=a
for i in range(3):
    cylinder('Mufa',[black,brass,grip][i],(0,-.139-.017*i,.105),.046-.006*i,.022,body,(pi/2,0,0))
empty('Racord',(0,-.18,.105),body)
empty('Cablu',(0,.136,.213),body)
shoe=empty('Perie',(0,0,0))
box('Talpa',grip,(0,0,.009),(.295,.103,.015),shoe)
box('Duza',black,(0,0,.028),(.299,.106,.039),shoe,.015)
box('Pedala',red,(.086,.009,.05),(.043,.061,.012),shoe)
box('Garda',brass,(0,-.05,.029),(.257,.005,.006),shoe,.001)
cylinder('Articulatie',grip,(0,.022,.052),.031,.109,shoe,(0,pi/2,0))
wand=empty('Tija',(0,.022,.052),shoe)
for z,r,d,mat in [(.092,.025,.173,black),(.32,.016,.32,metal),(.51,.021,.071,grip),(.709,.018,.34,metal),(.906,.023,.091,black),(.976,.028,.078,grip)]:
    cylinder('Segment',mat,(0,0,z),r,d,wand)
arch('Cot',black,[(0,.066*(1-cos(i*pi/16)),1.007+.066*sin(i*pi/16)) for i in range(9)],.021,wand)
empty('Furtun',(0,.066,1.073),wand)
for f in range(1,98,3):
    t=(f-1)*2*pi/96
    a=.53+.245*sin(2*t)
    body.location=(-.52+.045*sin(t),.039+.041*cos(2*t-.38),0)
    shoe.location=(.162+.143*sin(t),-.30-1.0*sin(a),0)
    wand.rotation_euler.x=-a
    body.keyframe_insert(data_path='location',frame=f)
    shoe.keyframe_insert(data_path='location',frame=f)
    wand.keyframe_insert(data_path='rotation_euler',frame=f)
S.frame_set(1)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(P/'Decor/Aspirator.glb'),export_format='GLB',export_apply=True,export_animations=True,export_animation_mode='SCENE',export_frame_range=True)
# Bake the object tracks as one clip for non-Blender glTF readers.
import struct,json
glb=P/'Decor/Aspirator.glb'
data=glb.read_bytes()
cut=20+struct.unpack_from('<I',data,12)[0]
g=json.loads(data[20:cut])
clip={'name':'Matura','channels':[],'samplers':[]}
for action in g['animations']:
    for chan in action['channels']:
        chan['sampler']+=len(clip['samplers'])
        clip['channels'].append(chan)
    clip['samplers'].extend(action['samplers'])
g['animations']=[clip]
v=json.dumps(g,separators=(',',':')).encode()
v+=b' '*(-len(v)%4)
glb.write_bytes(data[:8]+struct.pack('<II',20+len(v)+len(data)-cut,len(v))+data[16:20]+v+data[cut:])
bpy.ops.object.select_all(action='DESELECT')
# Waistcoat hem, felt trousers and topped leather boots, below sprite portraits.
hips=empty('Port',(0,0,0))
wool=coat("Postav",(.042,.027,.016),0,.87)
buckle=coat("Catarama",(.51,.29,.085),.68,.37)
hide=coat("Piele",(.062,.025,.014),.07,.5)
for leg in [-1,1]:
    pivot=empty("PasStang" if leg<0 else "PasDrept",(leg*.127,0,.75),hips)
    legmesh=lathe("Pantalon",wool,[(-.476,.075),(-.444,.08),(-.407,.096),(-.372,.086),(-.318,.10),(-.212,.106),(-.09,.117),(0,.121)],pivot)
    legmesh.scale.y=1.18
    shoe=box("Bocanc",hide,(0,-.053,-.686),(.176,.296,.116),pivot,.047)
    box("Talpa",grip,(0,-.054,-.733),(.18,.305,.034),pivot,.015)
    lathe("Cizma",hide,[(-.703,.084),(-.60,.079),(-.565,.082),(-.516,.085),(-.438,.101),(-.421,.10)],pivot)
    lathe("Margine",black,[(-.448,.102),(-.429,.103)],pivot)
hem=lathe("Vesta",wool,[(.607,.318),(.649,.312),(.74,.26),(.815,.273),(.87,.244)],hips)
hem.scale.y=.61
waist=lathe("Brau",hide,[(.729,.283),(.819,.282)],hips)
waist.scale.y=.64
box("Catarama",buckle,(0,-.182,.775),(.096,.018,.069),hips,.007)
for child in [hips]+list(hips.children_recursive):child.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(P/'Decor/PortHan.glb'),export_format='GLB',use_selection=True,export_apply=True,export_animations=False)
hips.hide_set(True)
for child in hips.children_recursive:child.hide_set(True)
for i in [1,2]:
    p=P/f'Atelier/Ian/refs/v{i}.jpg'
    if p.exists():
        a=empty('Studiu',(-.52,1.3+i*.15,.151))
        a.empty_display_type='IMAGE'
        a.data=bpy.data.images.load(str(p))
        a.data.filepath=f'//../Atelier/Ian/refs/v{i}.jpg'
        a.rotation_euler.x=pi/2
        a.empty_display_size=.485
        a.hide_render=True
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Blender/Aspirator.blend'),compress=True,relative_remap=False)
