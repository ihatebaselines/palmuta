# Blender 5.2 --background Sticle.blend --python animatii.py
# Assemble rigid parts of the existing eight bottles into separate animated
# groups. Local origins are at physical hinges, stems, seals and pivots.
import bpy, math
from mathutils import Vector
from math import pi,cos,sin,tau
from pathlib import Path
src=Path(__file__).parent
sc=bpy.context.scene
sc.render.fps=30
sc.frame_start=1
sc.frame_end=76
bpy.context.preferences.filepaths.save_version=0
bpy.ops.object.select_all(action='DESELECT')
roots=[bpy.data.objects['Editie '+str(k)] for k in range(23,31)]
cx=[276,627,970,1300,236,595,948,1304]
def pix(x,y,z):
    return Vector(((x-cx[k])*.00079,-.00079*z,((435 if k<4 else 922)-y)*.00079))
def pose(o,frame,scale=1,delta=(0,0,0),angles=(0,0,0)):
    o.location=anchor+Vector(delta)
    o.rotation_euler=angles
    o.scale=(scale,scale,scale) if isinstance(scale,(int,float)) else scale
    for channel in ['location','rotation_euler','scale']:o.keyframe_insert(channel,frame=frame)
def join(parts,name,base=None):
    global anchor
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts:o.select_set(True)
    ob=parts[0]
    bpy.context.view_layer.objects.active=ob
    if len(parts)>1:bpy.ops.object.join()
    ob.name='M'+str(k+23)+'_'+name
    ob.data.name=ob.name
    anchor=Vector(base) if base is not None else sum((v.co for v in ob.data.vertices),Vector())/len(ob.data.vertices)
    for v in ob.data.vertices:v.co-=anchor
    ob.location=anchor
    ob.select_set(False)
    return ob
def grab(name,*prefix,base=None):
    parts=[o for o in parent.children if o.name.startswith(prefix)]
    return join(parts,name,base)
def bud(o,f,d,wide=1.16):
    pose(o,1,.002,d)
    pose(o,f,.002,d)
    pose(o,f+10,wide)
    pose(o,f+16)
def rotate(o,key,theta,d=0):
    pose(o,1)
    pose(o,key)
    pose(o,key+16,1,(0,-d,0),(0,theta,0))
    pose(o,58,1,(0,-d*.6,0),(0,theta*.69,0))
    pose(o,74)
def special():
    if k==0:
        sash=grab('Brau','Brau','Pergament','Rasucire',base=pix(354,172,49))
        pose(sash,1,(.08,.06,.02),(0,-.035,0),(0,-1.,0))
        pose(sash,11,(.38,.68,.34),(0,-.07,0),(0,-.4,0))
        pose(sash,25,(1.,1.,1.02),(0,-.011,0))
        pose(sash,31)
        seal=grab('Ceara','Pecete','Muchia','Inima')
        pose(seal,1,.002,(0,-.142,.022))
        pose(seal,25,.002,(0,-.142,.022))
        pose(seal,34,1,(0,-.066,0),(0,.31,0))
        pose(seal,39,(1.18,.4,1.18))
        pose(seal,45)
        bud(grab('PanaAur','Pana'),28,(0,.02,-.04))
    if k==1:
        m=grab('Luna','Luna')
        bud(m,4,(0,-.012,-.027),1.08)
        # Sculpted enamel cut along the outline of the animal's head.
        points=[(601,289),(611,272),(611,258),(603,255),(614,246),(627,244),(639,231),(651,216),(660,212),(668,220),(665,231),(672,233),(658,250),(652,268),(649,286),(644,306)]
        points=[(635,261)]+points
        mesh=bpy.data.meshes.new('Lup')
        mesh.from_pydata([pix(x,y,93-.32*(261-y)) for x,y in points],[],[(0,1+(i%16),i) for i in range(1,17)])
        mesh.materials.append(bpy.data.materials['Ceara si email'])
        uv=mesh.uv_layers.new()
        for loop in mesh.loops:
            x,y=points[loop.vertex_index]
            uv.data[loop.index].uv=(x/1536,1-y/1024)
        head=bpy.data.objects.new('Lup',mesh)
        parent.users_collection[0].objects.link(head)
        head.parent=parent
        head=join([head],'Urlet',pix(631,283,85))
        pose(head,1,.001)
        pose(head,10,.001)
        pose(head,18,1,(0,0,0),(0,.54,0))
        pose(head,34,1,(0,0,.003),(0,-.1,0))
        pose(head,53)
        pose(head,64,1,(0,.064,0))
        pose(head,75,.001,(0,.064,0))
    if k==2:
        sun=grab('Rasarit','Soare')
        pose(sun,1,.3,(0,-.008,-.064))
        pose(sun,28,1.2,(0,0,.003))
        pose(sun,44)
        for j,o in enumerate([a for a in parent.children if a.name.startswith('Coarne')]):
            side=1 if o.data.vertices[0].co.x>0 else -1
            base=o.data.vertices[0].co.copy()
            part=join([o],'Corn'+str(j),base)
            bud(part,8+j%5*4,(0,-.003,0),1.06)
        bud(grab('Fierar','Nicovala','Stea'),28,(0,0,.08))
    if k==3:
        bud(grab('Vie','Lujer','Carcel'),2,(0,-.002,.066),1.03)
        for j,o in enumerate([a for a in parent.children if a.name.startswith(('Boaba','Frunza'))]):
            part=join([o],'Rod'+str(j))
            bud(part,14+int((.18-anchor.z)*165),(.004*sin(j),-.022,.04))
    if k==4:
        gem=grab('Cristal','Diamant')
        for f,d,z,a in [(1,0,0,1),(14,.029,.35,1.12),(31,.046,3.8,1.15),(50,.032,5.9,1.08),(62,-.003,tau,.99),(68,0,tau,1)]:
            pose(gem,f,a,(0,0,d),(0,0,z))
        bud(grab('Floare','Petala','Rozeta'),15,(0,-.025,0))
    if k==5:
        ring=grab('Canepa','Colac','Fir')
        for f,r,z in [(1,-2,.04),(20,-.8,.013),(38,.055,-.002),(47,0,0)]:pose(ring,f,1,(0,0,z),(0,0,r))
    if k==6:
        tassel=grab('Ciucuri','Franjuri','Ciucure','Margea',base=pix(1008,649,58))
        for f,a in [(1,0),(13,-.39),(29,.24),(43,-.15),(58,.07),(74,0)]:pose(tassel,f,1,(0,0,0),(0,a,0))
    if k==7:
        key=grab('CheieAur','Cheie','Trifoi','Garda','Dintele','Inel cheie',base=pix(1309,667,90))
        for f,d,a in [(1,0,0),(14,.007,-.15),(27,.042,1.63),(39,.052,3.84),(56,.038,tau+.1),(71,0,tau)]:
            pose(key,f,1,(0,-d,0),(0,.14*sin(a),a))
        chain=grab('Lant','Za','Agatatoare')
        for f,z in [(1,0),(14,.004),(24,-.006),(32,.002),(48,0)]:pose(chain,f,1,(0,0,z))
        for j,s in enumerate((-1,1)):
            bars=[o for o in parent.children if o.name.startswith(('Gratie','Nit')) and o.data.vertices[0].co.x*s>0 and o.data.vertices[0].co.y<0]
            leaf=join(bars,'Gratii'+str(j),(.098*s,-.056,.065))
            for f,a in [(1,0),(30,0),(36,1.4),(40,1.13),(54,1.2),(68,0)]:pose(leaf,f,1,(0,0,0),(0,0,s*a))
for k,parent in enumerate(roots):
    special()
    join([o for o in parent.children if not o.name.startswith('M'+str(23+k)+'_')],'Baza',(0,0,0))
    parent.name='Anim'+str(23+k)
for f,tag in [(1,'Ridicare'),(22,'Inflorire'),(39,'Sigiliu'),(62,'Cadere'),(76,'Repaus')]:
    sc.timeline_markers.new(tag,frame=f)
sc.frame_set(32)
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Animatii.blend'),compress=True)
for parent in roots:
    parent.rotation_euler=(0,0,0)
    parent.location=(0,0,0)
    parent.select_set(True)
    for o in parent.children:o.select_set(True)
sc.frame_set(1)
bpy.ops.export_scene.gltf(filepath=str(src.parents[1]/'Recuzita'/'Dezvaluiri.glb'),use_selection=True,
    export_image_format='NONE',export_animations=True,export_animation_mode='SCENE',export_force_sampling=True,export_frame_range=True)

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
single_clip(src.parents[1]/'Recuzita'/'Dezvaluiri.glb')
