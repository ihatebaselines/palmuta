from pathlib import Path
import bpy, math, sys
from math import sin,cos,pi,tau,sqrt
from mathutils import Vector as V, Matrix, Euler, Quaternion
P=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.fps=30
# Coordinates in cm. The +X axis points ahead and the floor is z=0.
sheet=bpy.data.images.load(str(P/'Pisica-ref.png'))
for label,rot,loc in [('Profil',(pi/2,0,0),(0,.62,.20)),('Fata',(pi/2,0,pi/2),(-.83,0,.20)),('Sus',(0,0,0),(0,0,-.015))]:
    ref=bpy.data.objects.new(label,None)
    sc.collection.objects.link(ref)
    ref.empty_display_type='IMAGE'
    ref.data=sheet
    ref.empty_display_size=2.06
    ref.rotation_euler=rot
    ref.location=loc
    ref.hide_render=True
    ref.hide_set(True)
co=[];fc=[];vc=[];groups={}; joints={}
def bone(k,parent,x,y,z):joints[k]=(parent,V((x,y,z)))
bone('Crupe',None,-11,0,23)
bone('Piept','Crupe',6,0,23)
bone('Gat','Piept',12,0,25)
bone('Cap','Gat',18,0,30)
def color(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in [0,2,4])+(1.,)
coal='282635';slate='363441';milk='fff0d4';rim='53464a';ink='161522'
def vertex(p,c,w):
    i=len(co)
    co.append(V(p)*.01)
    vc.append(color(c))
    for k,value in ({w:1} if isinstance(w,str) else w).items():
        if value>0:groups.setdefault(k,[]).append((i,value))
    return i
def weave(rings):
    n=len(rings[0])
    fc.append(tuple(reversed(rings[0])))
    for a,b in zip(rings,rings[1:]):
        for i in range(n):
            j=(i+1)%n
            fc.append((a[i],a[j],b[j],b[i]))
    fc.append(tuple(rings[-1]))
def loft(rows,c,n=16,axis='x'):
    rings=[]
    for j,(x,y,z,rx,ry,w) in enumerate(rows):
        r=[]
        for i in range(n):
            t=tau*i/n
            a,b=rx*cos(t),ry*sin(t)
            p=(x,y+a,z+b) if axis=='x' else (x+a,y+b,z)
            r.append(vertex(p,c(j,t,p) if callable(c) else c,w))
        rings.append(r)
    weave(rings)
def oval(p,r,c,w,n=12,m=7):
    x,y,z=p
    u,v,h=r
    loft([(x,y,z+h*sin(t),u*cos(t),v*cos(t),w) for t in [-1.552+3.104*i/m for i in range(m+1)]],c,n,'z')
def line(points,rs,c,w,n=7):
    rings=[]
    for i,point in enumerate(points):
        tangent=(V(points[min(i+1,len(points)-1)])-V(points[max(0,i-1)])).normalized()
        a=tangent.cross(V((0,0,1))).normalized()
        if a.length<.05:a=V((1,0,0))
        b=tangent.cross(a)
        rings.append([vertex(V(point)+rs[i]*(a*cos(tau*j/n)+b*sin(tau*j/n)),c,w) for j in range(n)])
    weave(rings)
# Connected back, abdomen and shoulders.
def coat(j,t,p):
    return milk if p[0]>8 and p[2]<18+(p[0]-8)*.89 else (slate if sin(t)>.71 else coal)
loft([(x,0,z,w,d,{'Crupe':1-q,'Piept':q}) for x,z,w,d,q in [
    (-20,23,1.,1.4,0),(-19,22.9,4.2,5.3,0),(-16,22.6,6.45,7.6,0),
    (-11,22.7,7.,8.15,.06),(-6,22.5,6.46,7.2,.23),(-1,22.2,6.8,7.45,.49),
    (4,21.8,7.,8.1,.77),(9,22.2,6.76,8.14,.96),(12,22.9,6.28,7.33,1),
    (15,23.5,5.,6.5,1),(17,24.3,3.55,4.,1),(18,25.,1.,2.,1)]],coat,20)
loft([(10,0,22,6,6,'Piept'),(12,0,25,6.1,5.7,'Gat'),(14,0,27,5.6,5.2,'Gat'),(16,0,29,5.1,4.9,'Gat'),(18,0,31,4.5,4.55,'Cap'),(20,0,33,3,3,'Cap')],lambda j,t,p:milk if cos(t)>.45 else coal,18,'z')
loft([(x,0,z,w,d,'Cap') for x,z,w,d in [(14,31,2,3),(15.3,31.7,4.8,5.),(18,31.6,6.41,6.01),(21,31.5,6.93,6.21),(24,31.3,6.26,5.42),(26.3,30.9,4.75,4.2),(27.5,30.4,2.7,3.2),(28.6,29.8,1.52,1.86)]],lambda j,t,p:milk if (p[2]<28 or (p[0]>26 and abs(p[1])<1.46 and p[2]<32.1)) else coal,22)
for s in [-1,1]:
    cat='Oreche'+str(s);bone(cat,'Cap',19,s*4,35)
    loft([(20,4.2*s,34,3.4,2.95,'Cap'),(19.8,4.55*s,35.9,2.78,2.51,cat),(19.6,5.5*s,38.2,1.81,1.75,cat),(19.65,6.44*s,40.5,.62,.72,cat),(19.77,6.6*s,41.,.12,.16,cat)],coal,10,'z')
    for front in [True,False]:
        k=('F' if front else 'H')+str(s)
        a,b,c,d=[k+str(j) for j in range(4)]
        x=10.4 if front else -11.9
        y=s*4.5
        u=x-3.1 if front else x+4.8
        l=x+1. if front else x-2.85
        z=15 if front else 15.8
        foot=11.4 if front else -14.
        bone(a,'Piept' if front else 'Crupe',x,y,24)
        bone(b,a,u,y,z)
        bone(c,b,l,y,6.1)
        bone(d,c,foot,y,2.22)
        w={'Piept' if front else 'Crupe':.89,a:.11}
        rows=[(foot,y,1.3,1.48,1.5,d),(foot,y,2.33,1.9,1.73,{c:.5,d:.5}),
              (l,y,4.7,1.43,1.32,c),(l,y,6.1,1.59,1.47,{c:.5,b:.5}),
              ((u+l)*.5,y,10.6,2.,1.85,b),(u,y,z,2.55,1.97,{a:.34,b:.66}),
              ((x+u)*.5,y,18.3,3.25 if front else 4.65,2.59,a),
              (x,y,22.9,3.9 if front else 5.61,3.04,a),
              (x-1.42,y*.81,26.19,3.64,2.39,w),(x-1.8,y*.7,28.46,1.02,1.21,w)]
        loft(rows,lambda j,t,p:milk if j<3 else (slate if j==3 else coal),12,'z')
        oval((foot+1.22,y,1.83),(3.,2.15,1.79),milk,d,12,6)
        for side in [-1,0,1]:oval((foot+3.28-.28*abs(side),y+side*1.1,1.31),(1.38,.94,1.21),milk,d,8,4)
tail=[]
for j in range(10):
    k='Coada'+str(j)
    x=-17.1-3.18*j
    bone(k,'Coada'+str(j-1) if j else 'Crupe',x,0,24.8)
    width=2.32-.042*j if j<9 else 1.37
    if j>0:tail.append((x+1.59,0,24.8,width,width,{k:.5,'Coada'+str(j-1):.5}))
    tail.append((x,0,24.8,width,width,k))
tail.append((x-1.08,0,24.8,.51,.51,k))
loft(tail[::-1],lambda j,t,p:milk if j<4 else (slate if j%5==1 else coal),12)
# Paired orbital groups can close independently of expression and head turn.
for s in [-1,1]:
    ear='Oreche'+str(s)
    loft([(22.42,4.52*s,35.6,.41,1.53,ear),(21.57,5.27*s,37.4,.51,1.17,ear),(20.55,6.21*s,39.66,.25,.25,ear)],'bb736c',9,'z')
    eye='Ochi'+str(s)
    bone(eye,'Cap',26.8,2.7*s,31.8)
    oval((26.66,2.79*s,31.84),(.89,1.59,1.59),ink,eye)
    oval((27.03,2.71*s,31.82),(.69,1.29,1.36),'ded055',eye,16,8)
    oval((27.49,2.56*s,31.83),(.31,.59,1.23),'100e1d',eye)
    oval((27.765,2.56*s-.22,32.36),(.12,.225,.249),'fffddf',eye,8,5)
    line([(26.45,4.22*s,31.91),(27.37,2.84*s,31.66),(27.99,1.32*s,31.95)],[.056,.119,.024],ink,'Cap')
    oval((27.64,1.13*s,29.03),(1.72,1.66,1.22),milk,'Cap')
    for j in [-1,0,1]:
        line([(29.17,1.28*s,29+j*.31),(29.37,4.81*s,29+j*.67),(28.77,(8.21+j*.54)*s,28.28+j*1.28)],[.055,.046,.016],'efd3b2','Cap',5)
        oval((29.24,(1.13+.355*j)*s,29-.292*abs(j)),(.105,.103,.119),'9f6b51','Cap',6,4)
    line([(29.4,0,28.82),(29.21,.61*s,28.47),(28.88,1.39*s,28.45)],[.058,.09,.04],rim,'Cap')
oval((27.2,0,28.13),(1.75,1.71,1.04),milk,'Cap')
loft([(29.24,0,29.07,.15,.15,'Cap'),(29.06,0,29.83,.56,.94,'Cap'),(28.89,0,30.04,.26,.81,'Cap')],'df8778',9,'z')
line([(29.42,0,29.22),(29.4,0,28.81)],[.069,.043],rim,'Cap')
# Slope the leather around the actual neck, stitching along both edges.
def collar(z,r,c,w):
    pts=[V((14+r*cos(tau*j/28),r*sin(tau*j/28),z-3.52*cos(tau*j/28))) for j in range(29)]
    line(pts,[w]*len(pts),c,'Gat',8)
collar(26.65,5.96,'8c3425',.684)
for z in [26.13,27.17]:collar(z,6.18,'d3904f',.134)
bone('Clopot','Gat',20.79,0,23.28)
oval((20.77,0,22.64),(.548,.59,.79),'af631f','Clopot')
oval((20.93,0,21.34),(1.37,1.37,1.37),'f9b743','Clopot')
oval((20.93,0,21.21),(1.45,1.45,.19),'ac6828','Clopot')
oval((22.21,0,20.86),(.144,.28,.26),rim,'Clopot',8,5)
mesh=bpy.data.meshes.new("Blana")
mesh.from_pydata(co,[],fc)
mesh.update()
obj=bpy.data.objects.new("Mita",mesh)
sc.collection.objects.link(obj)
for p in mesh.polygons:p.use_smooth=True
colors=mesh.color_attributes.new(name="Coat",type='FLOAT_COLOR',domain="POINT")
for i,c in enumerate(vc):colors.data[i].color=c
sc.view_layers[0].objects.active=obj
obj.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode='OBJECT')
mat=bpy.data.materials.new("Catifea")
mat.use_nodes=True
tree=mat.node_tree
attr=tree.nodes.new("ShaderNodeVertexColor")
attr.layer_name="Coat"
bsdf=tree.nodes.get('Principled BSDF')
bsdf.inputs['Roughness'].default_value=.79
tree.links.new(attr.outputs["Color"],bsdf.inputs["Base Color"])
mesh.materials.append(mat)
data=bpy.data.armatures.new("Oase")
arm=bpy.data.objects.new("MitaRig",data)
sc.collection.objects.link(arm)
sc.view_layers[0].objects.active=arm
arm.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
for k,(parent,pos) in joints.items():
    bone=data.edit_bones.new(k)
    bone.head=pos*.01
    bone.tail=bone.head+V((0,.027,0))
    if parent:bone.parent=data.edit_bones[parent]
bpy.ops.object.mode_set(mode="OBJECT")
for k,vs in groups.items():
    g=obj.vertex_groups.new(name=k)
    for i,w in vs:g.add([i],w,"REPLACE")
mod=obj.modifiers.new('Oase','ARMATURE')
mod.object=arm
obj.parent=arm
mesh.calc_loop_triangles()
print("TRI",len(mesh.loop_triangles),"BONES",len(joints))
def photo(name,eye,target,size=.89,sil=False):
    cam=bpy.data.objects.new('Verificare',bpy.data.cameras.new('Verificare'))
    sc.collection.objects.link(cam)
    cam.location=eye
    cam.rotation_euler=(V(target)-V(eye)).to_track_quat('-Z','Y').to_euler()
    sc.camera=cam
    cam.data.type='ORTHO'
    cam.data.ortho_scale=size
    sc.render.engine='BLENDER_WORKBENCH'
    sc.display.shading.light='FLAT' if sil else 'STUDIO'
    sc.display.shading.color_type='SINGLE' if sil else 'VERTEX'
    sc.display.shading.single_color=(0.,0.,0.)
    sc.display.shading.show_specular_highlight=False
    sc.display.shading.show_cavity=not sil
    sc.display.shading.cavity_type='BOTH'
    sc.render.resolution_x=720
    sc.render.resolution_y=480
    sc.render.film_transparent=True
    sc.render.filepath=str(P/'briefs'/(name+'.png'))
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam,do_unlink=True)
def R(a=0,b=0,c=0):return Euler((a,b,c)).to_matrix()
def pose(k,point,rot=R()):
    world[k]=Matrix.Translation(V(point)*.01)@rot.to_4x4()
def child(k,rot):
    parent,p=joints[k]
    world[k]=world[parent]@Matrix.Translation((p-joints[parent][1])*.01)@rot.to_4x4()
def limb(prefix,ps,toe=0):
    for i in range(4):
        k=prefix+str(i)
        if i<3:
            delta=joints[prefix+str(i+1)][1]-joints[k][1]
            rot=delta.rotation_difference(V(ps[i+1])-V(ps[i])).to_matrix()
        else:rot=R(0,toe,0)
        pose(k,ps[i],rot)
def frame(mode,t,idx):
    global world
    world={}
    wave=sin(t*tau)
    pet=mode=="Alint"
    sleep=pet or mode=="Somn"
    cuddle=sin(pi*t)**.66 if pet else 0.
    rub=cuddle*sin(t*tau*2.-.72)
    run=mode=="Goana"
    walk=mode=="Pas"
    if sleep:
        pose('Crupe',(-11,0,8.38+.175*wave))
        pose('Piept',(5,0,8.47+.31*wave),R(0,.034*wave))
        pose('Gat',(11.6,0,8.98+.24*wave+2.25*cuddle),R(0,.19-.17*cuddle,-.25))
        pose('Cap',(16.6,-1.7-.81*rub,7.99+.22*wave+5.88*cuddle+.72*rub),R(-.12+.226*rub,.29-.61*cuddle,-.484-.21*cuddle+.18*rub))
    elif walk:
        pose('Crupe',(-11,.58*wave,22.17+.55*sin(2*t*tau)),R(.047*wave,0,-.045*wave))
        pose('Piept',(6,-.49*wave,22.21-.56*sin(2*t*tau)),R(-.04*wave,0,.026*wave))
        pose('Gat',(12,0,24.14-.42*sin(2*t*tau-.31)),R(0,.1))
        pose('Cap',(18,0,28.31-.38*sin(2*t*tau-.45)),R(0,.073-.037*wave,.034*wave))
    elif run:
        pose('Crupe',(-11+2.18*wave,0,20.61+2.32*cos(t*tau)),R(0,-.17*wave))
        pose('Piept',(6-1.42*wave,0,20.98-2.37*cos(t*tau-.51)),R(0,.154*wave))
        pose('Gat',(12.56-wave,0,22.52-1.79*cos(t*tau-.64)),R(0,.42))
        pose('Cap',(19.09-wave,0,24.45-1.23*cos(t*tau-.64)),R(0,.115+.076*wave))
    else:
        pose('Crupe',(-11,0,23))
        pose('Piept',(6,0,23+.22*wave))
        pose('Gat',(12,0,25+.24*wave))
        pose('Cap',(18,0,30+.28*wave),R(0,-.18,.18*wave))
    child('Clopot',R(0,-.39-.45*wave if run else (-1.36 if sleep else -.16)))
    for s in [-1,1]:
        child('Oreche'+str(s),R(-s*(.22 if sleep else .044),(-.59 if run else -.34*cuddle)+.228*max(0.,cos(t*tau+.4*s))**24))
        child('Ochi'+str(s),Matrix.Diagonal(V((.12 if sleep else 1.,.7 if sleep else 1.,.008 if sleep else 1.))))
        for front in [True,False]:
            key=('F' if front else 'H')+str(s)
            y=s*4.5
            if sleep:
                leg=[(9.4,y,9.43),(.65,y,4.33),(10.2,y,2.79),(14.,y,2.23)] if front else [(-12,y,9.51),(-4,y,4.37),(-15.27,y,3.58),(-11.82,y,2.24)]
                limb(key,leg)
            elif walk:
                phase=(t+(.5 if s==1 else 0)+(.74 if front else 0))%1.
                swing=max(0.,(phase-.58)/.42)
                dx=8-16*phase/.58 if not swing else -8*cos(swing*pi)
                z=2.22+3.46*sin(pi*swing)
                x=(11.91 if front else -11.84)+dx
                shoulder=world['Piept' if front else 'Crupe'].translation*100
                base=V((shoulder.x+(4.65 if front else -.9)+.21*dx,y,shoulder.z+.47))
                ankle=V((x-.093*dx-(.15 if front else 1.22),y,z+3.88))
                bend=ankle-base
                offset=V((bend.z,0,-bend.x)).normalized()*(1 if front else -1)
                knee=base.lerp(ankle,.5 if front else .457)+offset*sqrt(max(.41,(9.66 if front else 10.74)**2-bend.length_squared*.25))
                limb(key,[base,knee,ankle,(x,y,z)],.3*sin(tau*swing))
            elif run:
                # The planted paw travels at constant speed opposite to the root.
                phase=(t+(.21 if front else -.31)+.063*s)%1.
                swing=max(0.,(phase-.27)/.73)
                f=.5-.5*cos(pi*swing)
                dx=12.8-25.6*phase/.27 if phase<.27 else -12.8+25.6*f
                foot_z=2.23+9.31*sin(pi*swing)**1.39
                x=(11.82 if front else -11.2)+dx
                shoulder=(world['Piept' if front else 'Crupe'].translation*100)
                base=V((shoulder.x+(5. if front else -.9)+.22*dx,y,shoulder.z+.57))
                ankle=V((x+(-1. if front else -2.91)-.146*dx,y,foot_z+(3.67 if front else 4.65)))
                bend=ankle-base
                offset=V((bend.z,0,-bend.x)).normalized()*(-1 if not front else 1)
                knee=base.lerp(ankle,.5 if front else .457)+offset*sqrt(max(1.,(9.86 if front else 10.83)**2-bend.length_squared*.25))
                limb(key,[base,knee,ankle,(x,y,foot_z)],.58*sin(swing*tau))
            else:
                limb(key,[joints[key+str(j)][1] for j in range(4)])
    end=world['Crupe']@V((-.061,0,.018))*100
    for j in range(10):
        if sleep:
            bend=[-.6,-1.02,-.92,-.33,0,0,0,0,0,0][j]
            yaw=[.19,.67,1.25,1.82,2.42,2.91,3.17,3.19,3.21,3.23+.085*wave][j]+rub*.07*max(0,j-5)
        else:
            bend=.164*sin(t*tau-j*.62)+(.05 if run else -.47+.094*j)
            yaw=(.13 if run else .37)*sin(t*tau-.35*j)
        if walk:bend=.49+.47*sin(.28*j+.3)+.09*sin(t*tau-.33*j)
        rot=R(0,bend,yaw)
        pose('Coada'+str(j),end,rot)
        end+=rot@V((-3.18,0,0))
    for k,(parent,pos) in joints.items():
        rel=world[parent].inverted()@world[k] if parent else world[k]
        rest=(pos-joints[parent][1] if parent else pos)*.01
        pb=arm.pose.bones[k]
        pb.matrix_basis=Matrix.Translation(-rest)@rel
        for key in ["location","rotation_quaternion","scale"]:pb.keyframe_insert(data_path=key,frame=idx)
arm.animation_data_create()
acts={}
for mode,steps in [('Somn',72),('Atenta',36),('Goana',10),('Alint',81),('Pas',24)]:
    act=bpy.data.actions.new(mode)
    arm.animation_data.action=act
    for j in range(0,steps+1,1 if mode in ('Goana','Pas') else 3):frame(mode,j/steps,j+1)
    act.use_fake_user=True
    acts[mode]=act
    sc.frame_set(1)
    if mode=='Somn':
        photo("Culcata",(.78,-1.25,.84),(0,0,.105),.63)
        photo("SomnSus",(0,0,1.4),(0,0,.1),.68)
    if mode=='Alint':
        sc.frame_set(39)
        photo('Alint',(.64,-1.2,.64),(.07,0,.101),.60)
    if mode=='Atenta':
        photo("Trezire",(1.04,-.85,.57),(.045,0,.211),.762)
        photo("Mustati",(1.36,-.24,.42),(.18,0,.316),.358)
    if mode=='Pas':
        sc.frame_set(9)
        photo('Pas',(.26,-1.37,.67),(-.038,0,.228),.818)
    if mode=='Goana':
        sc.frame_set(3)
        photo("Trap",(.14,-1.26,.52),(-.081,0,.16),.92)
        sc.frame_set(8)
        photo("Zbor",(.14,-1.26,.48),(-.081,0,.16),.92)
        photo("Contur",(.14,-1.26,.48),(-.081,0,.16),.92,True)
    arm.animation_data.action=None
sc.frame_end=73
for key,act in acts.items():
    tr=arm.animation_data.nla_tracks.new()
    tr.name=key
    strip=tr.strips.new(key,1,act)
    tr.mute=key!='Somn'
sc.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
obj.select_set(True)
arm.select_set(True)
sc.view_layers[0].objects.active=arm
sc.render.filepath="//briefs/Mita.png"
sheet.filepath="//Pisica-ref.png"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Mita.blend'),relative_remap=False)
for tr in arm.animation_data.nla_tracks:tr.mute=False
bpy.ops.export_scene.gltf(filepath=str(P.parent/'Han/Gesturi/Mita.glb'),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_yup=True,export_frame_range=False,export_all_vertex_colors=True)
