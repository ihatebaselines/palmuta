from pathlib import Path
import math as m
from mathutils import Vector
import bpy,sys,random
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.unit_settings.system='METRIC'
ref=bpy.data.objects.new('C1 - unghi de referinta',None)
sc.collection.objects.link(ref)
ref.empty_display_type='IMAGE'
ref.data=bpy.data.images.load(str(root/'Blender/briefs/lab/Sala.jpg'))
ref.rotation_euler.x=m.pi/2
ref.location=(0,.88,.79)
ref.empty_display_size=2.3
ref.hide_render=True
def material(name,tint,rough=.52,metal=0):
    a=bpy.data.materials.new(name)
    a.diffuse_color=(*tint,1.)
    a.roughness=rough
    a.metallic=metal
    bs=a.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*tint,1.)
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['Metallic'].default_value=metal
    return a
wood=material('Fag',(.60,.34,.16),.32)
blue=material('Polipropilena',(.016,.257,.48),.32)
dark=material('Otel',(.031,.035,.041),.34,.53)
absblack=material('Grafit',(.016,.019,.027),.47)
grey=material('Zinc',(.39,.45,.48),.35,.49)
red=material('Beteala',(.52,.018,.024),.29,.43)
felt=material('Hartie',(.82,.78,.70))
def cube(p,s,mat,b=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    o=bpy.context.object
    o.dimensions=s
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat)
    if b:
        bev=o.modifiers.new('Bevel','BEVEL')
        bev.segments=2
        bev.width=b
        bev.harden_normals=True
        o.modifiers.new('Normals','WEIGHTED_NORMAL')
    return o
def photo(name,eye,target,lens):
    bpy.ops.object.camera_add(location=eye)
    cam=bpy.context.object
    cam.rotation_euler=(Vector(target)-Vector(eye)).to_track_quat('-Z','Y').to_euler()
    cam.data.lens=lens
    sc.camera=cam
    sc.render.engine='BLENDER_WORKBENCH'
    sc.display.shading.light='STUDIO'
    sc.display.shading.color_type='MATERIAL'
    sc.display.shading.show_cavity=True
    sc.display.shading.cavity_type='BOTH'
    sc.render.resolution_x=940
    sc.render.resolution_y=546
    sc.render.resolution_percentage=100
    sc.render.filepath=str(root/('Blender/briefs/lab/'+name+'.png'))
    bpy.ops.render.render(write_still=True)
if '--block' in sys.argv:
    cube((0,0,-.04),(8.68,12.4,.08),felt)
    cube((0,6.21,1.66),(8.68,.04,3.32),felt)
    for side in (-1,1):
        cube((side*4.36,0,1.66),(.04,12.4,3.32),felt)
        for x,y,n,d in [(3.98*side,4.15 if side==1 else 3.65,6 if side==1 else 8,-side),(.36*side,3.1,6,side)]:
            for i in range(n):
                y0=y-i*1.05
                cube((x,y0,.728),(.72,1.05,.024),wood)
                cube((x-d*.16,y0,1.025),(.049,.51,.30),absblack)
                cube((x+d*.62,y0,.485),(.45,.44,.066),blue)
                cube((x+d*.82,y0,.67),(.055,.445,.40),blue)
                for k in (-1,1):cube((x+.28*k,y0+.39,.355),(.036,.036,.71),dark)
    # Three transverse seats 27–29 at the back of the central island.
    for x in (-1.05,0,1.05):
        cube((x,3.985,.728),(1.05,.72,.024),wood)
        cube((x,3.825,1.025),(.51,.049,.30),absblack)
        cube((x,4.605,.485),(.44,.45,.066),blue)
        cube((x,4.805,.67),(.445,.055,.40),blue)
        for k in (-1,1):cube((x+.39,3.985+.28*k,.355),(.036,.036,.71),dark)
    cube((3.45,-3.3,.374),(.75,1.45,.748),wood)
    cube((3.71,5.75,1.06),(1.2,.83,2.12),wood)
    photo("Plan",(-3.92,-6.,3.18),(.4,0,.81),14.7)
else:
    def cylinder(a,b,r,mat,n=10):
        v=Vector(b)-Vector(a)
        bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=v.length,location=Vector(a)+v*.5)
        o=bpy.context.object
        o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
        o.data.materials.append(mat)
    def mesh(name,verts,faces,mat):
        me=bpy.data.meshes.new(name)
        me.from_pydata(verts,[],faces)
        me.update()
        o=bpy.data.objects.new(name,me)
        sc.collection.objects.link(o)
        me.materials.append(mat)
        return o
    def merge(name,skip=[]):
        bpy.ops.object.select_all(action='DESELECT')
        for o in list(sc.objects):
            if o.type!='MESH' or o in skip:continue
            o.select_set(True)
            bpy.context.view_layer.objects.active=o
        bpy.ops.object.convert(target='MESH')
        bpy.ops.object.join()
        bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
        o=bpy.context.object
        o.name=name
        print(name,len(o.data.loop_triangles))
        return o
    # Shell with a curved back, rounded shoulders and a handle cut right through.
    profile=[(-.24,.418,.177),(-.234,.44,.201),(-.21,.456,.22),(-.18,.46,.229),(-.09,.45,.232),(.02,.443,.225),(.114,.449,.208),(.163,.472,.18),(.181,.507,.154),(.195,.542,.142),(.201,.588,.153),(.209,.658,.196),(.216,.715,.214),(.223,.785,.219),(.227,.824,.208),(.23,.848,.18)]
    vs=[]
    fs=[]
    for j,(y,z,w) in enumerate(profile):
        for i in range(17):
            t=(i-8)/8
            vs.append((t*w,y-.052*t*t*min(1,max(0,(z-.49)*10)),z+.024*t*t*min(1,max(0,(.59-z)*10))-.022*t*t*(j==15)))
            k=len(vs)-1
            if j and i:fs.append((k-18,k-17,k,k-1))
    shell=mesh('Coaja',vs,fs,blue)
    sm=shell.modifiers.new('Curba','SUBSURF')
    sm.levels=1
    shell.modifiers.new('Grosime','SOLIDIFY').thickness=.012
    bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.054,depth=.34,location=(0,.226,.748),rotation=(m.pi/2,0,0))
    cut=bpy.context.object
    cut.scale.x=1.09
    cut.data.materials.append(blue)
    mod=shell.modifiers.new('Maner','BOOLEAN')
    mod.object=cut
    mod.operation='DIFFERENCE'
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=shell
    shell.select_set(True)
    bpy.ops.object.convert(target='MESH')
    bpy.data.objects.remove(cut,do_unlink=True)
    for poly in shell.data.polygons:poly.use_smooth=True
    for side in (-1,1):
        x=.177*side
        cylinder((x,-.139,.038),(x,-.126,.428),.017,grey)
        cylinder((x,-.20,.029),(x,.213,.029),.017,grey)
        cylinder((x,-.145,.416),(x,.15,.424),.014,grey)
        for y in (-.188,.192):cube((x,y,.024),(.046,.082,.046),absblack,.008)
    for y in (-.11,.117):cylinder((-.185,y,.417),(.185,y,.417),.012,grey)
    chair=merge("Scaun")
    chair.location.y=-.646
    # Workstation, surface and welded square section legs.
    cube((0,0,.725),(1.05,.72,.03),wood,.005)
    for x in (-.489,.489):
        for y in (-.299,.299):
            cube((x,y,.363),(.029,.033,.704),dark,.002)
            cube((x,y,.012),(.036,.039,.023),absblack,.002)
        for z in (.105,.697):cube((x,0,z),(.026,.594,.024),dark,.002)
    for y in (-.277,.277):cube((0,y,.683),(.96,.028,.05),dark,.003)
    cube((0,.276,.245),(.96,.025,.023),dark,.002)
    cube((0,.147,.752),(.242,.181,.024),absblack,.009)
    cube((0,.165,.881),(.064,.061,.266),absblack,.007)
    cube((0,.138,1.022),(.51,.044,.309),absblack,.008)
    cube((0,.175,1.024),(.374,.039,.211),absblack,.009)
    for j in range(18):cube((-.154+j*.018,.196,1.08),(.008,.002,.043),dark)
    cube((0,.114,1.025),(.48,.006,.269),dark,.002)
    cube((0,.115,.879),(.033,.003,.006),grey)
    cube((-.033,-.18,.752),(.432,.148,.021),absblack,.006)
    for j in range(6):
        for i in range(21):
            if (i==15 and j==4) or (j==0 and 4<=i<=9):continue
            cube((-.227+.0194*i,-.229+.0197*j,.765),(.0162,.0169,.008),dark)
    cube((-.101,-.229,.765),(.112,.017,.008),dark)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,location=(.31,-.153,.745))
    o=bpy.context.object
    o.scale=(.035,.056,.031)
    o.data.materials.append(absblack)
    cube((.31,-.171,.774),(.006,.017,.006),grey)
    for x,y in [(.31,-.11),(-.11,-.108)]:
        last=(x,y,.753)
        for j in range(1,16):
            p=j/15
            now=(x+.051*m.sin(p*7)-p*.52*x,y+p*.426,.745+.007*m.sin(p*12)**2)
            cylinder(last,now,.00245,absblack,6)
            last=now
    random.seed(46)
    cylinder((-.525,.314,.764),(.525,.314,.764),.022,red)
    for i in range(134):
        x=random.uniform(-.524,.524)
        y=.312+.014*m.cos(10*x)
        a=random.uniform(-.12,3.28)
        cylinder((x,y,.763),(x+random.uniform(-.033,.033),y+.059*m.cos(a),.763+.059*m.sin(a)),.007,red,4)
    desk=merge("Post",[chair])
    photo("Post",(.94,-1.89,1.46),(0,0,.673),39)
    chair.location.y=0
    bpy.ops.object.select_all(action='DESELECT')
    for o in (desk,chair):
        o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=str(root/('Decor/'+o.name+'C1.glb')),export_format='GLB',use_selection=True,export_yup=True)
        o.select_set(False)
    chair.location.y=-.646
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender/Laborator.blend'))
