"""Pălmuța · Hanul lui Purcar. Build a full scale set with Blender 5.2 in background."""
import bpy, math, random, os, sys
from pathlib import Path
from mathutils import Vector, Matrix, Euler
from math import atan2,sqrt,sin,cos,pi,radians as rad
r=random.Random(274)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.name='Pălmuța • Hanul lui Purcar'
sc.unit_settings.system='METRIC'
sc.render.resolution_x=1600
sc.render.resolution_y=900
sc.render.resolution_percentage=100
sc.view_settings.view_transform='AgX'
sc.view_settings.look='AgX - Medium High Contrast'
sc.world=bpy.data.worlds.new('Noapte')
sc.world.color=(.025,.035,.081)
root=Path(__file__).resolve().parent.parent
bpy.context.preferences.filepaths.save_version=0
def color(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in [0,2,4])+(1,)
def mat(name,h,metal=0,rough=.52,glow=0,grain=None):
    m=bpy.data.materials.new(name)
    m.diffuse_color=color(h)
    m.use_nodes=True
    nd=m.node_tree.nodes
    link=m.node_tree.links.new
    s=nd.get("Principled BSDF")
    for slot,v in [('Base Color',color(h)),('Roughness',rough),('Metallic',metal),('Emission Color',color(h)),('Emission Strength',glow)]:
        s.inputs[slot].default_value=v
    if grain:
        tex=nd.new('ShaderNodeTexCoord');tex.location=(-1020,160)
        scale=nd.new('ShaderNodeVectorMath');scale.operation='MULTIPLY';scale.inputs[1].default_value=grain;scale.location=(-820,160)
        n=nd.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=2.2;n.inputs['Detail'].default_value=4;n.location=(-630,160)
        cr=nd.new('ShaderNodeValToRGB'); cr.location=(-430,210)
        for e,p,i in zip(cr.color_ramp.elements,[.24,.77],[.50,1.30]):
            e.position=p;e.color=tuple(min(1,v*i) for v in color(h)[:3])+(1,)
        b=nd.new('ShaderNodeBump');b.location=(-345,-65);b.inputs['Strength'].default_value=.21;b.inputs['Distance'].default_value=.004
        link(tex.outputs['Object'],scale.inputs[0]); link(scale.outputs[0],n.inputs[0]);link(n.outputs[0],cr.inputs[0])
        link(cr.outputs[0],s.inputs['Base Color']);link(n.outputs[0],b.inputs['Height']);link(b.outputs[0],s.inputs['Normal'])
    return m
def image_mat(rel,actor=False):
    m=mat(Path(rel).stem,'fcdfc5',rough=.58)
    img=bpy.data.images.load(str(root/rel),check_existing=True)
    nd=m.node_tree.nodes; link=m.node_tree.links.new; s=nd.get('Principled BSDF')
    im=nd.new('ShaderNodeTexImage');im.image=img;im.location=(-470,240)
    link(im.outputs[0],s.inputs['Base Color']);link(im.outputs[1],s.inputs['Alpha'])
    if actor:
        link(im.outputs[0],s.inputs['Emission Color']);s.inputs['Emission Strength'].default_value=.62
    m.surface_render_method='DITHERED'
    return m
wood=[mat('Stejar '+str(k+1),c,grain=(1.1,17,14)) for k,c in enumerate(['74412d','613123','814736','925033','693426','563027'])]
dark=mat('Nuc afumat','391d21',grain=(2,16,19))
oak=mat('Miere','be743a',grain=(1,15,12))
post=mat('Lemn cioplit','5b2b20',grain=(14,14,1.4))
wall=mat('Var','cfb08b',grain=(7,7,7))
clay=mat('Teracotă','a54123',grain=(6,6,6))
brick=mat('Cărămidă arsă','79332a',grain=(4,4,4))
stone=mat('Piatră','675054',grain=(8,8,8))
iron=mat('Fier bătut','241e27',.63,.37)
brass=mat('Alamă','d3943c',.77,.27)
gold=mat('Poleială','fcc353',.66,.25)
black=mat('Cerneală','180e1c')
felt=mat('Postav','14514c',grain=(100,100,100))
green=mat('Smarald','176656',.16,.22)
spirit=mat('Lichid verde','a7fc26',.04,.15,.82)
paper=mat('Fildeș','f7e1ae')
white=mat('Glazură','ffe5b6',.06,.21)
blue=mat('Albastru de cobalt','21476b',.06,.22)
red=mat('Roșu de coșenilă','b21f27')
ruby=mat('Vișiniu','6d1727',grain=(16,16,16))
teal=mat('Petrol','123338')
sky=mat('Amurg','3173b0',.09,.21,.76)
fire=mat('Vatră','ff7017',glow=5)
lamp=mat('Opaiț','ffc467',glow=4)
wax=mat('Ceară','edd79c')
cool=mat('Sticlă albastră','49cddb',rough=.14,glow=.22)
cols={}
def section(name):
    global col
    if name not in cols:
        c=cols[name]=bpy.data.collections.new(name)
        sc.collection.children.link(c)
    col=cols[name]
def obj(name,data,p=(0,0,0)):
    o=bpy.data.objects.new(name,data);col.objects.link(o);o.location=p;return o
def mesh(name,verts,faces,m,p=(0,0,0),bevel=0,rot=None):
    data=bpy.data.meshes.new(name);data.from_pydata(verts,[],faces);data.materials.append(m);data.update()
    o=obj(name,data,p)
    if rot is not None:o.rotation_euler=rot
    if bevel>0:
        mod=o.modifiers.new('Muchii prinse de lumină','BEVEL');mod.width=bevel;mod.segments=2;mod.harden_normals=True
    return o
def box(name,p,d,m,b=.004,rot=None):
    x,y,z=[s*.5 for s in d]
    v=[(a*x,c*y,l*z) for l in [-1,1] for a,c in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    return mesh(name,v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m,p,min(b,min(d)*.24),rot)
def bar(name,a,b,width,m,depth=None,k=.003):
    d=Vector(b)-Vector(a)
    return box(name,(Vector(a)+Vector(b))*.5,(width,depth or width,d.length),m,k,d.to_track_quat('Z','Y').to_euler())
def turn(name,p,profile,m,n=24,rot=None,bevel=0):
    v=[(radius*cos(2*pi*j/n),radius*sin(2*pi*j/n),z) for z,radius in profile for j in range(n)]
    f=[tuple(reversed(range(n)))]
    for i in range(len(profile)-1):
        for j in range(n):
            k=i*n+j;l=i*n+(j+1)%n;f.append((k,l,l+n,k+n))
    f.append(tuple(range(len(v)-n,len(v))))
    o=mesh(name,v,f,m,p,bevel,rot)
    for face in o.data.polygons[1:-1]:face.use_smooth=True
    return o
def disc(name,p,r,h,m,n=32,rot=None,b=.001):
    return turn(name,p,[(-h*.5,r),(h*.5,r)],m,n,rot,min(h*.19,b))
def ring(name,p,R,t,m,N=40,K=7,rot=None,angle=2*pi):
    v=[];f=[]
    for j in range(N+1):
        a=angle*j/N
        for i in range(K):
            q=2*pi*i/K
            v.append(((R+t*cos(q))*cos(a),(R+t*cos(q))*sin(a),t*sin(q)))
            if j:
                x=(j-1)*K+i;y=(j-1)*K+(i+1)%K
                f.append((x,x+K,y+K,y))
    o=mesh(name,v,f,m,p,0,rot)
    for poly in o.data.polygons:poly.use_smooth=True
    return o
def pipe(name,pts,d,m):
    cu=bpy.data.curves.new(name,'CURVE');cu.dimensions='3D';cu.bevel_depth=d;cu.bevel_resolution=2;cu.resolution_u=6
    spline=cu.splines.new('BEZIER');spline.bezier_points.add(len(pts)-1)
    for pt,xyz in zip(spline.bezier_points,pts):
        pt.co=xyz;pt.handle_left_type=pt.handle_right_type='AUTO'
    cu.materials.append(m)
    return obj(name,cu)
def panel(name,p,w,h,m,rot=None):
    o=mesh(name,[(-w/2,-h/2,0),(w/2,-h/2,0),(w/2,h/2,0),(-w/2,h/2,0)],[(0,1,2,3)],m,p,0,rot)
    uv=o.data.uv_layers.new()
    for loop,co in zip(uv.data,[(0,0),(1,0),(1,1),(0,1)]):loop.uv=co
    return o
def light(name,p,h,power,size=.2,aim=None):
    d=bpy.data.lights.new(name,'AREA' if aim else 'POINT');d.color=color(h)[:3];d.energy=power
    o=obj(name,d,p)
    if aim:
        o.rotation_euler=(Vector(aim)-Vector(p)).to_track_quat('-Z','Y').to_euler();d.shape='DISK';d.size=size
    else:d.shadow_soft_size=size
    return o
front=(pi/2,0,0)
def text(name,string,p,size,m,rot=front):
    d=bpy.data.curves.new(name,'FONT')
    d.font=font;d.body=string;d.align_x='CENTER';d.align_y='CENTER';d.size=size;d.extrude=.002;d.bevel_depth=.0006;d.resolution_u=4;d.materials.append(m)
    o=obj(name,d,p);o.rotation_euler=rot;return o
font=bpy.data.fonts.load('C:/Windows/Fonts/georgiab.ttf')
def pattern(name,x,y,z,w,h,m):
    # Eyes inlaid in pairs of curved grooves. Petals on glazed tiles.
    t=min(w,h)
    if name=="Floare":
        for i in range(6):
            a=pi*i/3
            disc('Petală',(x+.31*t*cos(a),y,z+.31*t*sin(a)),.231*t,.006,brass if i%2 else m,10,(pi/2,-a,0),0).scale.y=.38
        disc('Polen',(x,y-.003,z),.097*t,.01,paper,12,front)
        return
    a=min(h*.42,w*.247)
    for sign in (-1,1):
        p=pipe("Pleoapă",[(x+w*(i/6-.5),y,z+sign*a*sin(pi*i/6)) for i in range(7)],.032*t,m)
        p.data.bevel_resolution=0;p.data.resolution_u=2
        if h>w:
            p=pipe("Palmetă",[(x+dx*w*sign,y,z+sign*dz*h) for dx,dz in [(0,.15),(.16,.29),(0,.43),(-.11,.34),(0,.3)]],.018*t,m)
            p.data.bevel_resolution=0;p.data.resolution_u=2
    disc("Iris",(x,y-.003,z),a*.82,.011,teal,16,front,0)
    ring("Filigran",(x,y-.01,z),a*.81,t*.021,brass,16,4,front)
    disc("Pupilă",(x,y-.012,z),a*.48,.007,iron,14,front,0)
    disc("Reflex",(x-a*.21,y-.018,z+a*.28),a*.14,.005,paper,8,front,0)
def plate(x,y,z,R,m):
    farfurie(x,y,z,R,m)

def bottle(x,y,z,m,h=.28):
    f=h/.29
    o=turn('Sticlă suflată',(x,y,z),[(0,.033),(.008,.04),(.16,.04),(.186,.037),(.199,.023),(.211,.015),(.266,.014),(.269,.017),(.278,.017),(.28,.014)],m,16);o.scale=(f,f,f)
    disc('Dop',(x,y,z+h*.98),.012*f,.029*f,oak,12)
    disc('Etichetă',(x,y,z+h*.38),.0406*f,.079*f,paper,16)
    disc('Sigiliu',(x,y-.040*f,z+h*.38),.019*f,.004,red,12,front)
    ring('Guler',(x,y,z+.245*f),.015*f,.0025,brass,14,5)
def jug(x,y,z,m,s=1):
    p=[(0,.064),(.01,.074),(.048,.087),(.12,.111),(.174,.089),(.212,.055),(.265,.041),(.284,.06),(.294,.055),(.294,.045),(.265,.033),(.20,.04)]
    turn('Ulcior',(x,y,z),[(a*s,b*s) for a,b in p],m)
    if m==blue:lalea(x,y,z,s)
    for h,ra in ([(.255,.043)] if m==blue else [(.09,.102),(.11,.108),(.132,.107),(.255,.043)]):ring('Pictură',(x,y,z+s*h),ra*s,.004*s,paper,24,5)
    pipe('Toartă',[(x+s*a,y,z+s*b) for a,b in [(.045,.246),(.14,.258),(.163,.19),(.107,.112)]],.013*s,m)
wicks=[]
def candle(x,y,z,h=.124):
    turn('Sfeșnic',(x,y,z),[(0,.046),(.008,.053),(.018,.04),(.026,.023),(.03,.04),(.039,.042),(.038,.027)],brass,24)
    ring("Gură",(x,y,z+.031),.038,.003,gold,20,5)
    ring("Toartă",(x+.049,y,z+.035),.019,.003,brass,18,5,front)
    turn('Ceară',(x,y,z),[(.031,.021),(h-.008,.021),(h,.019),(h-.006,.009)],wax,18)
    for k in range(4):
        a=2.4*k-1.6
        turn("Picătură",(x+.02*cos(a),y+.02*sin(a),z+h),[(-.019-k*.012,.001),(-.016-k*.012,.004),(0,.003)],wax,8)
    disc("Fitil",(x,y,z+h),.0017,.017,black,7)
    wicks.append([round(x,4),round(z+h+.007,4),round(-y,4)])
    light('Pâlpâire',(x,y,z+h+.033),'ff993d',3,.055)

for module in ['faur','masa','dulgher','sat','drum','cetate','spatarie','caturile','lada','vas','pivnite','bai','cazan','patina','export']:
    if module=='export':
        import json
        (root/'Han'/'fitile.gd').write_text('extends RefCounted\nconst POZITII='+json.dumps(wicks)+'\n',encoding='utf-8')
    path=root/'Blender'/(module+'.py')
    exec(compile(path.read_text(encoding="utf-8-sig"),str(path),'exec'))