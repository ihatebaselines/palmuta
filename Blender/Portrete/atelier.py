import bpy,math,random,sys,os
from math import *
from pathlib import Path
from mathutils import Vector
import numpy as np
wd=Path(__file__).parent.resolve()
os.chdir(str(wd))
random.seed(353)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=6
sc.cycles.use_denoising=True
sc.cycles.max_bounces=4
sc.cycles.transparent_max_bounces=4
sc.cycles.use_light_tree=True
sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.world=bpy.data.worlds.new('Lumina difuză')
sc.world.use_nodes=True
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.24,.185,.16,1)
sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.67
sc.render.film_transparent=False
sc.render.use_file_extension=True
bpy.context.preferences.filepaths.save_version=0
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
art=sorted(Path('../../Referinte/Distributie').resolve().glob('0*.png'))
def rgb(c):
 if isinstance(c,str):return tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
 return tuple(c[:3])+(1,)
def inp(b,k,v):
 if k in b.inputs:b.inputs[k].default_value=v
def shader(n,c='ffffff',rough=.38,metal=0,emit=0):
 m=bpy.data.materials.new(n)
 m.diffuse_color=rgb(c);m.use_nodes=True
 b=m.node_tree.nodes.get('Principled BSDF')
 inp(b,'Base Color',rgb(c));inp(b,'Roughness',rough);inp(b,'Metallic',metal)
 if emit:inp(b,'Emission Color',rgb(c));inp(b,'Emission Strength',emit)
 return m
def graph(m):
 nt=m.node_tree
 def node(kind,x,y):
  o=nt.nodes.new('ShaderNode'+kind);o.location=(x,y);return o
 def link(a,b,i=0,j=0):nt.links.new(a.outputs[i],b.inputs[j])
 return nt.nodes.get('Principled BSDF'),node,link
def bump(m,scale,ht=.00023,st=.22):
 b,N,L=graph(m)
 t=N('TexCoord',-1190,-550);k=N('TexNoise',-970,-550);inp(k,'Scale',scale);inp(k,'Detail',3.3);L(t,k,'Object','Vector')
 p=N('Bump',-330,-500);inp(p,'Strength',st);inp(p,'Distance',ht);L(k,p,'Fac','Height');L(p,b,'Normal','Normal')
 return m
def imagefile(f):
 return bpy.data.images.load(str(Path(f).resolve()),check_existing=True)
def uvmat(n,f,base,rough=.52,weight=.50,photo=None,hi=(1,1,1)):
 m=shader(n,base,rough)
 b,N,L=graph(m);inp(b,'Specular IOR Level',.19)
 uv=N('UVMap',-1610,300);uv.uv_map='Proiecție'
 a=N('TexImage',-1400,300);a.image=imagefile(f);a.extension='EXTEND';L(uv,a)
 q=N('VertexColor',-1040,750);q.layer_name='Pigment'
 h=N('SeparateXYZ',-810,710);L(q,h)
 if photo:
  u=N('UVMap',-1610,-50);u.uv_map='Fotografie'
  t=N('TexImage',-1400,-50);t.image=photo;L(u,t)
  p=N('MixRGB',-1050,-50);p.blend_type='MULTIPLY';p.inputs[0].default_value=1;p.inputs[2].default_value=(*hi,1);L(t,p,0,1)
  d=N('MixRGB',-760,100);L(h,d,1,0);L(a,d,0,1);L(p,d,0,2);a=d
 r=N('MixRGB',-440,290);L(h,r,0,0);r.inputs[1].default_value=rgb(base);L(a,r,0,2)
 L(r,b,0,'Base Color');L(r,b,0,'Emission Color');inp(b,'Emission Strength',weight)
 return m
def coll(n):
 global group
 group=bpy.data.collections.new(n);sc.collection.children.link(group);return group
coll('Atelier')
def root(n):
 global center
 coll(n)
 center=bpy.data.objects.new(n,None);group.objects.link(center)
 center.empty_display_type='PLAIN_AXES';center.empty_display_size=.035
 return center
center=None
def put(ob,m=None):
 group.objects.link(ob)
 if center:ob.parent=center
 if m:ob.data.materials.append(m)
 return ob
def mesh(n,vs,fs,m,uv=None,pig=None,sec=None,smooth=True,sub=0,bevel=0):
 me=bpy.data.meshes.new(n);me.from_pydata(vs,[],fs);me.update()
 ob=put(bpy.data.objects.new(n,me),m)
 if uv is not None:
  for key,layer in [('Proiecție',uv),('Fotografie',sec)]:
   if layer is not None:
    uvmap=me.uv_layers.new(name=key)
    idx=np.empty(len(me.loops),dtype=np.int32);me.loops.foreach_get('vertex_index',idx)
    uvmap.data.foreach_set('uv',np.asarray(layer,dtype=np.float32)[idx].reshape(-1))
  att=me.color_attributes.new(name='Pigment',type='FLOAT_COLOR',domain='POINT')
  att.data.foreach_set('color',np.asarray(pig,dtype=np.float32).reshape(-1))
 if smooth:me.polygons.foreach_set('use_smooth',np.ones(len(fs),dtype=bool))
 if bevel:
  mod=ob.modifiers.new('Muchii șlefuite','BEVEL');mod.width=bevel;mod.segments=3;mod.limit_method='ANGLE';mod.harden_normals=True
 if sub:
  mod=ob.modifiers.new('Modelaj fin','SUBSURF');mod.levels=mod.render_levels=sub
 return ob
def path(n,points,m,r=.001,closed=False,res=2,bez=False):
 cu=bpy.data.curves.new(n,'CURVE');cu.dimensions='3D';cu.resolution_u=4;cu.bevel_depth=r;cu.bevel_resolution=res;cu.use_fill_caps=True
 if not isinstance(points[0][0],(list,tuple,Vector,np.ndarray)):points=[points]
 for pts in points:
  sp=cu.splines.new('BEZIER' if bez else 'POLY')
  if bez:
   sp.bezier_points.add(len(pts)-1)
   for a,p in zip(sp.bezier_points,pts):
    a.co=p[:3];a.handle_left_type=a.handle_right_type='AUTO'
    if len(p)>3:a.radius=max(.001,p[3])
  else:
   sp.points.add(len(pts)-1)
   a=np.array([(*p[:3],1) for p in pts],dtype='f')
   sp.points.foreach_set('co',a.ravel())
   if len(pts[0])>3:sp.points.foreach_set('radius',np.array([max(.001,p[3]) for p in pts],dtype='f'))
  sp.use_cyclic_u=closed
 return put(bpy.data.objects.new(n,cu),m)
def band(f,k,l,count,reverse=False):
 for j in range(count):
  h=(j+1)%count
  q=(k+j,k+h,l+h,l+j)
  f.append(q[::-1] if reverse else q)
def lamp(n,pos,tgt,power,col,w,h=0):
 l=bpy.data.lights.new(n,'AREA');l.energy=power;l.color=rgb(col)[:3];l.shape='RECTANGLE' if h else 'DISK';l.size=w
 if h:l.size_y=h
 ob=put(bpy.data.objects.new(n,l));ob.location=pos;ob.rotation_euler=(Vector(tgt)-ob.location).to_track_quat('-Z','Y').to_euler()
 return ob
def studio(s=1):
 global center,cam
 center=None;coll('Cabină fotografică')
 cam=put(bpy.data.objects.new('Portret',bpy.data.cameras.new('Obiectiv')))
 cam.data.type='ORTHO';cam.data.clip_start=.001;sc.camera=cam
 def light(n,x,y,z,e,c,w,h=0):lamp(n,(x*s,y*s,z*s),(0,0,0),e*s*s,c,w*s,h*s)
 light('Fereastră',-.48,-.62,.68,10,'ffdfc3',.52,.62)
 light('Reflex',.62,-.54,.18,6,'b5d8ff',.38,.55)
 light('Contur de miere',-.43,.43,.38,26,'ffad51',.18,.75)
 light('Fir de lună',.46,.35,.54,20,'91beff',.22,.5)
def pointcam(x,y,z,sz,angle=0,pitch=0):
 t=Vector((x,y,z));c=Vector((sin(radians(angle)),-cos(radians(angle)),sin(radians(pitch))))
 cam.location=t+c*2;cam.rotation_euler=(-c).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=sz
def render(file,w,h,s=5):
 sc.cycles.samples=s;sc.render.resolution_x=w;sc.render.resolution_y=h
 sc.render.filepath=str(wd/(file+'.png'));bpy.ops.render.render(write_still=True)
def board(n,im,x,y,z,sz):
 ob=put(bpy.data.objects.new(n,None));ob.empty_display_type='IMAGE';ob.data=imagefile(im);ob.empty_display_size=sz;ob.location=(x,y,z);ob.rotation_euler.x=pi/2;ob.hide_render=True;ob.hide_set(True)
def save(file):
 for im in bpy.data.images:
  if im.source=='FILE' and im.packed_file is None:
   im.pack()
 for area in bpy.context.screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_distance=1.6
   area.spaces.active.overlay.show_overlays=False
   area.spaces.active.shading.color_type='TEXTURE'
 bpy.ops.wm.save_as_mainfile(filepath=str(wd/(file+'.blend')),compress=True)
