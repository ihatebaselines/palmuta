"""Someș Votka • flacon de colecție. A separate .blend and a game mesh at 1:1 metres."""
from pathlib import Path
src=Path(__file__).parent
exec((src/'build.py').read_text(encoding="utf-8-sig").split("for module in")[0])
section('Flacon')
sc.name='Someș Votka'
blueglass=mat("Cobalt de noapte","103568",.38,.165,.11)
azure=mat("Reflex pe muchii","168398",.38,.18,.36)
opal=mat("Opal de lună","a2efff",.26,.15,.74)
gild=mat("Foiță de aur","ecb863",.63,.24,.14)
ink=mat("Lac","08142c",.27,.23,.14)
label=image_mat('Blender/Lut/Somes.png')
s=label.node_tree.nodes.get('Principled BSDF')
label.node_tree.links.remove(s.inputs["Alpha"].links[0])
label.node_tree.links.new(s.inputs['Base Color'].links[0].from_socket,s.inputs['Emission Color'])
s.inputs['Emission Strength'].default_value=.56
s.inputs['Roughness'].default_value=.48
# Chamfered trapezoidal body with stepped shoulders.
def octagon(w,d,z,c):
    return [(-w+c,-d,z),(w-c,-d,z),(w,-d+c,z),(w,d-c,z),(w-c,d,z),(-w+c,d,z),(-w,d-c,z),(-w,-d+c,z)]
def body(name,sections,m,bev):
    v=[];f=[tuple(reversed(range(8)))]
    for z,w,d,c in sections:
        if v:
            for j in range(8):
                a=len(v)+j;b=len(v)+(j+1)%8
                f.append((a-8,b-8,b,a))
        v.extend(octagon(w,d,z,c))
    f.append(tuple(range(len(v)-8,len(v))))
    return mesh(name,v,f,m,bevel=bev)
body('Decantor • umeri în trepte',[(.000,.061,.036,.009),(.007,.067,.039,.011),(.016,.067,.04,.011),(.205,.083,.045,.012),(.209,.082,.045,.012),(.216,.056,.037,.009),(.228,.056,.036,.009),(.236,.035,.028,.007),(.243,.033,.027,.008),(.247,.024,.021,.005)],blueglass,.0022)
for z,w,d,c,m in [(.005,.067,.039,.011,azure),(.012,.067,.04,.011,gild),(.207,.083,.045,.012,gild),(.226,.056,.036,.009,azure)]:
    body("Brâu",[(z,w+.0006,d+.0006,c),(z+.002,w+.0006,d+.0006,c)],m,.00045)
def xy(t):return .067+.016*t,.04+.005*t,.016+.189*t
for side in [-1,1]:
    def face(t,u):
        w,d,h=xy(t)
        return (u*(w-.013),side*(d+.00045+.002*(1-u*u)),h)
    v=[];f=[]
    for i in range(13):
        for j in range(17):
            v.append(face(i/12,j/8-1))
            a=len(v)-1
            if i*j:
                q=(a-18,a-17,a,a-1)
                f.append(q if side<0 else q[::-1])
    o=mesh("Podul Someșului" if side<0 else "Verso",v,f,label)
    for poly in o.data.polygons:poly.use_smooth=True
    uv=o.data.uv_layers.new()
    for loop in o.data.loops:
        a=loop.vertex_index;u=(a%17)/16
        uv.data[loop.index].uv=(u if side<0 else 1-u,(a//17)/12)
    for sgn in [-1,1]:
        pipe("Aur", [face(t,sgn) for t in (0,.5,1)],.00085,gild)
        pipe("Reflex",[(sgn*(w-.002),side*(d-.009),h) for w,d,h in [xy(0),xy(.5),xy(1)]],.00145,azure)
        for t in (.064,.947):
            w,d,z=xy(t)
            disc("Nit",(sgn*(w-.006),side*(d-.005),z),.0025,.002,gild,8,(pi/2,0,.775*sgn*-side),0)
    # Twisted river engraving on the two narrow facets.
    for k in (-1,1):
        pts=[]
        for j in range(49):
            t=j/48;w,d,h=xy(t)
            pts.append((side*(w+.0004),k*.0035+.018*sin(3*pi*t),h))
        o=pipe('Val',pts,.0014 if k==1 else .0007,azure if k==1 else gild);o.data.resolution_u=1
    for t in (.2,.5,.8):
        w,d,h=xy(t)
        disc("Stea",(side*w,0,h),.004,.003,gild,4,(0,pi/2,0),0)
section('Gât • răsucire')
turn("Gât",(0,0,.234),[(0,.029),(.013,.029),(.018,.021),(.046,.021),(.049,.024),(.056,.023),(.058,.018)],ink,32)
for j in range(16):
    a=j*pi/8
    disc("Fațetă",(.021*cos(a),.021*sin(a),.266),.001,.031,blueglass,7,None,0)
for i,(z,radius) in enumerate([(.248,.025),(.281,.024),(.288,.024),(.292,.022)]):
    ring('Guler',(0,0,z),radius,.0018,gild,36,7)
for k in [-1,1]:
    pts=[]
    for i in range(90):
        t=i/89;a=2*pi*2.39*t
        pts.append((.023*cos(a),.023*sin(a),.248+.034*t+k*.0015))
    o=pipe('Fil de aur',pts,.00125,gild);o.data.resolution_u=1
section('Dop de opal')
turn('Dop',(0,0,.29),[(0,.023),(.004,.023),(.006,.018),(.013,.014)],gild,24)
for k in range(10):
    a=k*pi/5
    turn('Coroană',(.018*cos(a),.018*sin(a),.294),[(0,.005),(.002,.006),(.011,.0003)],gild,8,(0,.24,a))
# Two curves between common horn tips. Continuous thickness with beveled edges.
verts=[];faces=[]
def arc(t,outer):
    a=.49*pi+1.52*pi*t
    xx=.03*cos(a);zz=.03*sin(a)
    if not outer:
        # Parallel inner arc through the same two horn tips.
        h=sin(t*pi)
        xx+=.013*h;zz+=.013*h
    return xx,zz+.327
for i in range(49):
    t=.002+.996*i/48
    for o,d in [(True,-1),(False,-1),(False,1),(True,1)]:
        x,z=arc(t,o);verts.append((x,d*(.001+.005*sin(pi*t)),z))
    if i:
        for j in range(4):
            a=4*i+j;b=4*i+(j+1)%4;faces.append((a-4,a,b,b-4))
faces.extend([(0,1,2,3),(195,194,193,192)])
o=mesh("Luna peste râu",verts,faces,opal,bevel=.00072)
for a in [0,1]:
    for d in (-1,1):
        pts=[]
        for i in range(33):
            t=i/32;x,z=arc(t,a);pts.append((x,d*(.001+.005*sin(pi*t)),z))
        o=pipe('Lună • filigran',pts,.00084,gild);o.data.resolution_u=1
for k in range(7):
    t=.244+.085*k
    x,z=arc(t,True);u,h=arc(t,False)
    disc('Scânteie',((x+u)*.5,-.001-.005*sin(pi*t),(z+h)*.5),.00134,.0014,gild,4,front,0)
section("Atelier")
back=mat("Ardezie","252236",.14,.42)
box("Podea",(0,0,-.013),(4,4,.025),back)
box("Fundal",(0,.56,.27),(4,.024,2),back)
box("Fundal lateral",(-.78,-.2,.27),(.024,1.56,2),back)
for nm,p,c,pwr,siz in [("Soare",(-.31,-.42,.51),"ffdeae",6,.33),("Cer",(.51,-.08,.27),"74d9ff",4,.21),("Contur",(-.05,.26,.38),"aaccff",7,.19)]:
    light(nm,p,c,pwr,siz,(0,0,.175))
cams=[]
for title,x,y in [('Flacon',.227,-.87),('Profil',.838,-.29),('Eticheta',0,-1)]:
    camera=obj(title,bpy.data.cameras.new(title),(x,y,.276))
    camera.rotation_euler=(Vector((0,0,.178))-camera.location).to_track_quat('-Z','Y').to_euler()
    camera.data.type='ORTHO';camera.data.ortho_scale=.422;cams.append(camera)
sc.camera=cams[0]
sc.render.engine="CYCLES";sc.cycles.samples=6;sc.cycles.use_denoising=True
sc.render.resolution_x=600;sc.render.resolution_y=820
sc.render.image_settings.file_format='PNG'
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Somes-Votka.blend'),compress=True)
for camera in cams:
    sc.camera=camera
    sc.render.filepath=str(root/'Preview'/'Bolta'/(camera.name+'.png'))
    bpy.ops.render.render(write_still=True)
bpy.ops.object.select_all(action="DESELECT")
for section_name,c in cols.items():
    if section_name=="Atelier":continue
    for item in c.objects:
        item.select_set(True)
bpy.context.view_layer.objects.active=cols["Flacon"].objects[0]
bpy.ops.object.convert(target="MESH")
bpy.ops.object.join()
bpy.context.object.name='SomesVotka'
bpy.ops.export_scene.gltf(filepath=str(root/'Recuzita'/'Somes.glb'),export_format='GLB',use_selection=True,export_animations=False,export_apply=True)
