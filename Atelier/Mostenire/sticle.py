"""Build the eight collectible vessels. Run from project root, in factory Blender.
-- silhouettes, -- check, -- export for staged reviews. Coordinates in the drawings
are pixels from the top left. Third component is depth toward the viewer.
"""
import bpy, bmesh, sys, math
from math import sin, cos, pi, tau, sqrt
from mathutils import Vector
from pathlib import Path
BASE = Path(__file__).resolve().parent
STAGE = sys.argv[-1]
UNIT = .00079
NAMES = ['PaperWhiskey','Amaretto','JagerFanta','TokajiAszu',
         'SpecialBora','Malibu','Sake','AbsintulTemnitei']
CX = [276,627,970,1300,236,595,948,1304]
TOP = [35,48,15,3,490,517,511,502]
FLOOR = [435]*4+[922]*4
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.unit_settings.system='METRIC'
bpy.context.preferences.filepaths.save_version=0
art = bpy.data.images.load(str(BASE/'Sticle-concept-01.png'))
art.name='Han - emailuri'
art.pack()
def group(name):
    col=bpy.data.collections.new(name)
    sc.collection.children.link(col)
    return col
studio=group('Atelier')
ref=group('Reper frontal')
guide=bpy.data.objects.new('Grila 4 x 2',None)
ref.objects.link(guide)
guide.empty_display_type='IMAGE'
guide.data=art
guide.empty_display_size=1536*UNIT
guide.rotation_euler.x=pi/2
guide.location=(0,.105,0)
guide.color[3]=.75
guide.hide_render=True
ref.hide_viewport=True
sc.world=bpy.data.worlds.new("Lumina ferestrei")
sc.world.color=(.045,.06,.085)

def linear(rgb):
    return tuple(((v+.055)/1.055)**2.4 if v>.04045 else v/12.92 for v in (x/255 for x in bytes.fromhex(rgb)))+(1.,)
def material(key,r,m,e,col=None):
    ma=bpy.data.materials.new(key)
    if not ma.node_tree:ma.use_nodes=True
    ma.use_backface_culling=True
    tree=ma.node_tree
    bs=tree.nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=r
    bs.inputs['Metallic'].default_value=m
    bs.inputs['Emission Strength'].default_value=e
    if col:
        bs.inputs['Base Color'].default_value=linear(col)
        bs.inputs['Emission Color'].default_value=linear(col)
        ma.diffuse_color=linear(col)
    else:
        tex=tree.nodes.new('ShaderNodeTexImage')
        tex.location=(-420,170)
        tex.image=art
        for input in ['Base Color','Emission Color']:
            tree.links.new(tex.outputs['Color'],bs.inputs[input])
    return ma

glass=material('Cristal pictat',.225,.11,.44)
ceramic=material('Portelan',.34,.025,.32)
antique=material('Metal patinat',.31,.53,.42)
wax=material('Ceara si email',.28,.09,.38)
satin=material('Panza si lemn',.55,.015,.33)
lume=material('Vortex',.19,.13,.71)
amber=material('Alama',.28,.67,.23,'df9237')
copper=material('Cupru',.33,.55,.23,'a9511c')
steel=material('Argint',.27,.68,.18,'cebfa6')
iron=material('Fier',.36,.63,.24,'534136')
ink=material('Obsidian',.24,.17,.26,'1a082c')
ruby=material('Matase rosie',.43,.07,.30,'a0060e')
burgundy=material('Ceara rubinie',.26,.1,.4,'720625')
enamel=material('Glazura',.31,.06,.24,'e1bc95')
rope=material('Sfoara',.63,.02,.28,'b67432')
black=material('Silueta',1,0,0,'000000')

def at(x,y,h):
    return ((x-cx)*UNIT,-h*UNIT,(bottom-y)*UNIT)
def obj(name,verts,faces,mat,uv=None,smooth=True):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([at(*p) for p in verts],[],faces)
    mesh.materials.append(mat)
    mesh.update()
    layer=mesh.uv_layers.new(name='Email')
    for loop in mesh.loops:
        j=loop.vertex_index
        u,v=(uv[j] if uv else verts[j])[:2]
        layer.data[loop.index].uv=(u/1536,1-v/1024)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for f in mesh.polygons:f.use_smooth=True
    o=bpy.data.objects.new(name,mesh)
    col.objects.link(o)
    o.location=anchor
    return o

def stitch(rows,n,cap=True,cycle=False):
    faces=[]
    for i in range(rows if cycle else rows-1):
        a,b=i*n,((i+1)%rows)*n
        for j in range(n):
            k=(j+1)%n
            faces.append((a+j,b+j,b+k,a+k))
    if cap and not cycle:
        faces.extend([tuple(range(n)),tuple(reversed(range((rows-1)*n,rows*n)))])
    return faces

def section(a,p):
    x,z=sin(a),cos(a)
    k=(abs(x)**p+abs(z)**p)**(-1/p)
    return x*k,z*k
def vessel(name,prof,mat,n=40,p=2,center=None,offset=0,shift=0,facets=False,exception=None):
    xc=cx if center is None else center
    verts=[];uv=[]
    for row in prof:
        y,r,d,*extra=row
        exponent=extra[0] if extra else p
        for j in range(n):
            a=tau*(j+shift)/n
            s,t=section(a,exponent)
            x=xc+s*r
            verts.append((x,y,offset+d*t))
            u,v=xc+s*(r-min(3,r*.08)),min(bottom-3,max(TOP[k]+3,y))
            if exception:u,v=exception(u,v,a,s,t)
            uv.append((u,v))
    o=obj(name,verts,stitch(len(prof),n),mat,uv,not facets)
    # The sides of a flat decanter should reflect a band of colour, without
    # stretching a single outer column of the label over the entire side wall.
    layer=o.data.uv_layers.active
    if p>3 and not (k==0 and name.startswith('Dop')):
        for i,row in enumerate(prof):
            for j in range(n):
                a=tau*(j+shift)/n
                s,t=section(a,row[3] if len(row)>3 else p)
                if abs(t)<.66 and abs(s)>.86:
                    u=xc+math.copysign((row[1]-3)*(.83+.16*abs(t)/.66),s)
                    uv[i*n+j]=(u,uv[i*n+j][1])
        for loop_data in o.data.loops:
            layer.data[loop_data.index].uv.x=uv[loop_data.vertex_index][0]/1536
    if name.startswith('Corp Absint'):
        # The brass key is separate geometry. Sample only bare emerald glass
        # on the flat panel immediately behind it, on both sides.
        for f in o.data.polygons:
            if f.center.z/UNIT>bottom-670 or f.center.z/UNIT<bottom-878 or abs(f.center.x/UNIT)>65:continue
            for l in f.loop_indices:
                i=o.data.loops[l].vertex_index
                x,y,_=verts[i]
                layer.data[l].uv.x=((1240 if y<759 else 1266)+max(0,1-abs(x-xc)/76)*9)/1536
    for f in list(o.data.polygons)[-2:]:f.use_smooth=False
    return o

def depth(x,y):
    # Front intersection on the superelliptical cross-section.
    for a,b in zip(body,body[1:]):
        if y<=b[0]:break
    f=min(1.,max(0.,(y-a[0])/(b[0]-a[0])))
    r,d,p=[v+(w-v)*f for v,w in zip((*a[:3],a[3] if len(a)>3 else power)[1:],(*b[:3],b[3] if len(b)>3 else power)[1:])]
    return d*max(.001,1-(abs(x-cx)/r)**p)**(1/p)
def spline(points,sub):
    v=[Vector(p) for p in points]
    out=[]
    for j in range(len(v)-1):
        a,b,c,d=v[max(0,j-1)],v[j],v[j+1],v[min(len(v)-1,j+2)]
        for m in range(sub):
            t=m/sub
            out.append(b+.5*t*(c-a+t*((2*a-5*b+4*c-d)+t*(3*b-3*c+d-a))))
    return out+[v[-1]]
def tube(name,points,r,mat,n=8,sub=1,cycle=False,smooth=True):
    path=spline(points,sub) if sub>1 else [Vector(q) for q in points]
    verts=[]
    u=Vector((0.,0.,1.))
    for j,q in enumerate(path):
        ax=(path[(j+1)%len(path) if cycle else min(j+1,len(path)-1)]-path[j-1 if cycle else max(0,j-1)]).normalized()
        if abs(ax.dot(u))>.999:u=ax.orthogonal()
        u=(u-ax.dot(u)*ax).normalized()
        v=ax.cross(u)
        w=r(j/(len(path)-1)) if callable(r) else r
        for i in range(n):
            a=i*tau/n
            verts.append(q+w*(cos(a)*u+sin(a)*v))
    return obj(name,verts,stitch(len(path),n,True,cycle),mat,smooth=smooth)
def trace(name,points,r,mat,z=0,n=7,sub=3):
    return tube(name,[(x,y,depth(x,y)+z) for x,y in points],r,mat,n,sub)
def bead(name,x,y,z,rx,ry,rz,mat,n=12,h=7,flute=0):
    verts=[]
    for j in range(h):
        b=pi*((j+.18)/(h-.64)-.5)
        for i in range(n):
            a=i*tau/n
            f=cos(b)*(1+flute*cos(8*a))
            verts.append((x+f*rx*cos(a),y+f*ry*sin(a),z+rz*sin(b)))
    return obj(name,verts,stitch(h,n),mat)
def loop(name,x,y,z,rx,ry,r,mat,theta=0,slant=0,n=20,sides=7):
    points=[]
    for j in range(n):
        a=tau*j/n
        u=rx*cos(a);v=ry*sin(a)
        points.append((x+u*cos(theta)-v*sin(theta)*cos(slant),y+u*sin(theta)+v*cos(theta)*cos(slant),z+v*sin(slant)))
    return tube(name,points,r,mat,sides,cycle=True)
def band(name,y,r,d,h,mat,p=2,n=32):
    return vessel(name,[(y+h*t,r*a,d*a) for t,a in [(-.5,.92),(-.32,.99),(0,1),(.34,.99),(.5,.92)]],mat,n,p)
# Outlines measured at the changes of curvature of each approved silhouette.
def shape(index):
    global body,power
    power=[6,2,4.7,2,2,2,2,5][index]
    body=[
    [(102,34,32,2),(144,37,35,2),(150,44,40,2),(155,71,47,3),(160,104,58,4),(167,115,63),(185,135,73),(197,141,77),(205,142,78),(220,141,78),(397,136,77),(423,135,76),(432,132,73),(435,125,69)],
    [(106,31,31),(128,34,32),(138,41,35),(146,52,40),(156,78,50),(168,99,57),(185,120,63),(206,138,70),(231,151,76),(257,159,79),(284,163,81),(310,162,81),(337,157,79),(361,147,75),(383,132,70),(403,115,63),(420,96,55),(429,81,48),(433,71,42),(435,62,38)],
    [(111,35,34,2),(125,38,35,2),(137,48,39,2),(146,66,45,2.4),(177,131,66),(194,148,74),(201,150,76),(207,149,75),(280,132,67),(381,111,59),(401,108,58),(410,110,60),(419,114,64),(427,112,63),(432,110,61),(435,103,54)],
    [(28,25,25),(57,29,29),(111,29,29),(135,30,30),(153,33,33),(174,42,41),(193,55,50),(215,78,63),(237,98,74),(260,110,81),(285,116,85),(315,118,86),(343,115,84),(369,108,80),(393,99,75),(422,86,67),(431,82,63),(435,76,58)],
    [(614,30,30),(631,32,32),(646,39,38),(658,51,44),(670,71,56),(682,109,69),(692,127,76),(704,139,82),(720,145,86),(741,146,88),(765,141,86),(792,129,84),(820,114,76),(846,94,67),(861,83,60),(875,80,58),(890,87,61),(903,95,66)],
    [(550,36,36),(609,40,40),(621,46,46),(633,60,55),(646,87,69),(660,105,79),(679,122,89),(697,130,97),(717,134,102),(744,136,104),(786,131,101),(824,124,96),(865,113,89),(898,104,84),(912,101,81),(919,94,77),(922,86,69)],
    [(533,44,44),(536,55,54),(540,58,57),(546,56,55),(555,49,49),(568,43,43),(584,38,38),(602,37,37),(617,40,40),(635,49,48),(656,65,58),(681,83,69),(705,97,77),(734,108,84),(762,114,88),(789,115,89),(822,112,86),(851,104,82),(880,91,74),(903,79,67),(915,77,64),(920,71,59),(922,63,54)],
    [(548,34,34,2),(574,38,38,2),(596,40,40,2),(611,47,45,2),(621,63,51,2.6),(645,113,67),(654,124,71),(669,135,76),(674,138,78),(685,139,78),(701,133,74),(718,131,73),(759,131,73),(778,131,73),(877,130,73),(910,134,74),(918,129,70),(922,118,64)]][index]
    vessel('Corp '+NAMES[k],body,ceramic if k in [5,6] else lume if k==4 else glass,n=48 if k in (0,2,7) else 44,p=power)

def stopper():
    if k==0:
        vessel('Dop de nuc',[(35,48,41),(39,58,50),(46,65,56),(97,65,56),(103,61,52),(108,39,35)],satin,32,6,center=281)
        band('Veriga',134,44,43,32,antique)
    if k==1:
        vessel('Capac daltuit',[(48,12,12),(51,25,25),(56,31,31),(70,55,55),(77,60,60),(83,58,58),(90,49,49),(106,40,40),(114,38,38)],antique,40)
        band('Margine',112,43,43,9,antique)
        for s in (-1,1):
            bead('Talpa',cx+s*102,429,39,18,6,23,antique)
            bead('Picior',cx+s*101,414,39,13,20,19,antique)
    if k==2:
        vessel('Dop bronz',[(15,6,6),(18,24,24),(24,42,42),(29,43,43),(48,43,43),(54,41,41),(59,34,34)],antique,32)
        vessel('Guler de portocala',[(53,34,34),(59,41,40),(65,42,41),(111,42,41),(121,39,38)],wax,32)
        for y in (63,119):band('Chenare',y,46,46,11,antique)
    if k==3:
        vessel('Ceara topita',[(3,12,13),(6,30,30),(10,37,37),(16,40,40),(31,39,39),(45,39,39),(51,35,35),(54,31,31)],wax,36,center=1292)
        band('Inel auriu',130,32,32,5,amber)
    if k==4:
        vessel('Diamant',[(490,1.3,1.3),(513,27,27),(531,46,46),(536,45,45),(562,24,24),(572,15,15)],lume,10,facets=True)
        vessel('Soclu regal',[(559,27,27),(570,24,24),(577,46,46),(586,42,42),(597,33,33),(610,32,32),(622,36,36),(627,34,34)],antique,32)
        band('Buza',577,48,48,11,antique)
        band('Guler',623,37,37,10,antique)
        vessel('Picior turnat',[(892,86,60),(897,96,65),(903,96,65),(909,103,71),(916,104,72),(920,98,68),(922,89,61)],antique)
        tube('Toarta',[(266,623,0),(284,643,0),(309,635,0),(326,608,0),(350,598,0),(374,604,0),(389,623,0),(394,651,0),(389,680,0),(375,715,0),(361,746,0),(348,792,0)],12,ink,12,4)
    if k==5:
        vessel('Pluta',[(517,26,26),(519,36,36),(523,39,39),(548,34,34),(560,31,31)],satin,28)
        band('Buza',557,42,42,17,ceramic)
        tube('Ansa',[(644,632,-2),(658,613,-3),(680,604,-5),(700,612,-4),(709,633,-2),(704,653,0),(694,672,0)],11,enamel,12,4)
    if k==6:
        vessel('Pluta',[(511,23,23),(513,31,31),(517,33,33),(538,30,30)],satin,28,center=953)
    if k==7:
        vessel('Dop forjat',[(502,4,4),(507,21,21),(517,49,49),(522,52,52),(547,52,52),(553,48,48),(561,38,38),(567,37,37)],antique,32,4)
        band('Guler',573,46,46,16,glass)
        vessel('Soclu greu',[(877,131,74),(882,142,82),(911,145,83),(917,143,82),(922,135,75)],antique,40,5)

def paper():
    # The sash follows the transition between the shoulder and the front panel.
    guides=[(359,170,39,14),(349,195,40,15),(327,236,36,19),(304,265,36,24),
            (266,305,32,28),(231,330,32,29),(183,354,33,26),(161,370,26,15),(166,392,16,8)]
    v=[]
    for a,b,w,q in spline(guides,3):
        for j in range(9):
            t=(j-4)*.25
            x,y=a+w*t,b+q*t
            v.append((x,y,depth(x,y)+4+2*(1-t*t)))
    faces=[(i,i+9,i+10,i+1) for i in range(len(v)-9) if i%9!=8]
    front=len(v)
    v+= [(x,y,z-4.9) for x,y,z in v]
    fs=list(faces)+[tuple(front+j for j in f[::-1]) for f in faces]
    edge=[*range(9),*range(17,front,9),*range(front-2,front-9,-1),*range(front-18,0,-9)]
    for i,b in enumerate(edge):
        a=edge[i-1]
        fs.append((a,b,b+front,a+front))
    obj('Brau brodat',v,fs,satin)
    bead('Pergament',188,406,69,28,26,20,satin,20,9)
    tube('Rasucire',[(191+(5+.45*j)*cos(.30*j),408+(5+.45*j)*sin(.30*j),85+.13*j) for j in range(41)],2.3,antique,6)
    bead('Pecete',267,304,87,41,39,11,wax,40,8,.055)
    loop('Muchia pecetii',267,304,96,28,28,2.1,antique)
    bead('Inima florii',268,304,99,4,4,3,amber)
    trace('Pana',[(205,187),(220,210),(239,240),(251,268),(256,279)],lambda t:1+sin(t*pi)*4,antique,3)
    band('Filet',120,46,45,5,amber)
    band('Filet',146,46,45,5,amber)
def moon():
    # A chased metal rim, with two feet and a shallow raised enamel moon.
    for sign in (-1,1):
        trace('Bordura',[(627+sign*x,y) for x,y in [(47,153),(89,171),(122,200),(147,246),(155,291),(150,335),(135,373),(114,398)]],2.3,antique,1)
        x=cx+sign*101
        tube('Voluta',[(x+sign*i,y,z) for i,y,z in [(12,430,51),(2,425,55),(-1,418,56),(9,401,53),(11,396,47),(5,396,45),(-3,405,43),(-9,417,41),(-9,425,40)]],4,antique,8,2)
    band('Nervura',79,60,60,4,steel)
    # Radial dome sunk into the front, projecting the moon and the snout together.
    v=[]
    for t in [.015,.33,.62,.9,.98,1]:
        for i in range(32):
            a=tau*i/32
            x=663+54*t*cos(a); y=213+51*t*sin(a)
            v.append((x,y,depth(x,y)+(.75+6*(1-t*t) if t<1 else -2)))
    obj('Luna plina',v,stitch(6,32,False)+[tuple(range(32))],wax)
    trace('Spinarea lupului',[(522,369),(535,342),(556,319),(586,303),(604,290),(620,258),(645,248),(659,218)],lambda t:3+sin(pi*t)*6,wax,3)
    trace('Cornisa',[(544,386),(571,382),(594,372),(625,361),(640,355),(667,353)],3.3,antique,1)
def stag():
    band('Guler de arama',53,43,43,4,copper)
    for s in (-1,1):
        def antler(seq,r):
            trace('Coarne de cerb',[(972+s*x,y) for x,y in seq],lambda t:r*(1-.88*t),antique,3.8,8,4)
        antler([(42,274),(66,268),(81,254),(87,231),(84,207),(67,190),(55,171)],7)
        antler([(84,246),(93,231),(102,222),(106,205)],5)
        antler([(78,200),(76,190),(69,179)],4)
        antler([(48,270),(58,260),(61,246),(58,228)],4)
        antler([(53,272),(76,278),(99,271),(107,256)],4)
    bead('Soare de foc',974,239,77,31,29,6,wax,24,7)
    bead('Emblema',972,89,42,18,18,3,antique,24,6,.22)
    # Profile of the anvil, tapered stem under the horns.
    vessel('Nicovala',[(331,76,5),(334,80,8),(342,76,8),(355,48,7),(363,34,7),(389,28,7),(400,42,8),(404,50,8),(413,51,8),(415,45,6)],antique,20,6,center=973,offset=64)
    bead('Stea',974,366,74,20,20,4,antique,32,6,.21)
def vine():
    for x,y,z,sz in [(1267,89,20,6),(1307,54,30,7),(1326,75,11,4),(1287,64,28,4)]:
        tube('Ceara scursa',[(x,35,z-4),(x,43,z),(x,y-6,z),(x,y,z)],lambda t:sz*(1.9-1.6*t+.6*t*t),burgundy,10,3)
        bead('Picatura',x,y,z,sz,sz*1.35,sz,burgundy)
    trace('Lujer',[(1208,366),(1200,330),(1207,289),(1225,268),(1265,257),(1285,228),(1313,210),(1340,208),(1359,196),(1352,181),(1332,180),(1314,188),(1313,200),(1326,205)],3.6,antique,3)
    trace('Carcel',[(1284,228),(1306,220),(1321,223),(1316,239),(1302,267)],4,amber,2)
    for x,y in [(1257,220),(1231,304),(1365,231)]:
        bead('Frunza',x,y,depth(x,y),22,21,6,antique,20,6,.14)
    for x,y,r in [(1277,295,14),(1343,301,14),(1287,325,13),(1331,328,13),(1297,353,12),(1321,352,12),(1355,278,12),(1338,264,14),(1297,272,17),(1323,286,17),(1298,306,15),(1323,316,15),(1309,336,13),(1310,374,10)]:
        bead('Boaba',x,y,depth(x,y)+r*.53,r,r,r,wax,12,7)

def vortex():
    tube('Spinare de aur',[(266,623,7),(284,643,10),(309,635,11),(326,608,11),(350,598,11),(374,604,11),(389,623,11),(394,651,11),(389,680,11),(375,715,11),(361,746,11),(348,792,11)],3.3,amber,7,4)
    tube('Bucla',[(302,639,12),(313,616,13),(331,602,14),(352,594,14),(336,607,14),(327,623,14),(330,635,14),(339,631,14)],lambda t:5-3*t,antique,8,3)
    for s in (-1,1):
        for par in [[(3,893),(20,886),(35,855),(78,839),(109,807),(108,770),(87,758),(72,764),(72,777)],
                    [(17,891),(14,876),(26,863),(50,868),(51,881),(43,882)],
                    [(42,852),(90,828),(120,790),(130,750)]]:
            trace('Filigran',[(cx+s*x,y) for x,y in par],lambda t:3.3-2.2*t,antique,2)
    for j in range(8):
        a=j*tau/8
        trace('Petala',[(236+cos(a)*r,820+sin(a)*r) for r in (3,15,24,32 if j%2 else 40)],lambda t:1+5*sin(pi*t),antique,3,7,2)
    bead('Rozeta',236,820,84,7,7,6,amber)
    band('Talpa aurita',898,95,67,6,amber)
    for i in range(8):
        a=i*tau/8
        tube('Gheara',[(cx+16*sin(a),573,16*cos(a)),(cx+26*sin(a),564,26*cos(a)),(cx+29*sin(a),553,29*cos(a))],lambda t:6-5*t,amber,7,2)
def caribbean():
    for i in range(5):
        h=569+i*9.5
        tube('Colac',[(cx+40*sin(a),h+1.1*cos(2*a),40*cos(a)) for a in [tau*j/40 for j in range(40)]],5.1,satin,8,cycle=True)
    band('Foaie de aur',645,88,70,6,antique)
    for a in range(30):
        u=tau*a/30
        pts=[]
        for i in range(9):
            b=u+.14*i
            pts.append((cx+44*sin(b),566+i*5.5,44*cos(b)))
        tube('Fir de canepa',pts,1,rope,5)
    band('Picior',898,105,85,4,antique)
def blossom():
    for h in (591,598):
        tube('Snur',[(cx+38*sin(a),h+1.2*sin(3*a),38*cos(a)) for a in [tau*j/32 for j in range(32)]],4,ruby,8,cycle=True)
    for x,y,r in [(968,598,.28),(990,605,.31),(980,595,.83)]:
        loop('Funda',x,y,44,17,8,3.8,wax,r)
    bead('Nod',980,600,48,8,8,8,ruby)
    for x,y in [(1007,655),(1023,643)]:
        tube('Snur',[(979,600,49),(988,618,52),(x,y,57)],3.3,ruby,8,3)
        vessel('Ciucure',[(y-3,3,3),(y+5,6,6),(y+27,10,9),(y+34,11,10),(y+36,9,8)],wax,14,center=x+5,offset=58)
        for t in range(5):
            tube('Franjuri',[(x+2+t*1.1,y,60),(x-2+t*3,y+17,65),(x-3+t*4,y+34,65)],1.35,ruby,5,2)
        bead('Margea',x+4,y,57,6,5,7,amber)
    band('Talpa',909,79,67,6,ceramic)
def prison():
    vessel('Centura',[(760,133,75),(764,137,78),(771,139,79),(783,139,79),(789,137,78),(792,132,74)],antique,40,5)
    # Radial ribs in forged iron, including the back and the sides of the cage.
    for j in range(8):
        a=pi*(j//4)+[.602,1.30,pi-1.30,pi-.602][j%4]
        u,w=section(a,5)
        x=cx+u*132;z=w*75
        # The metal shoulder flares into a riveted spearhead above the belt.
        q=10 if abs(u)<.92 else 7
        vessel('Gratie',[(741,1,1),(760,q,9),(770,q+2,11),(782,q+2,11),(793,q,8),(874,q,8),(884,q+2,11),(915,q+4,13),(920,q,10)],iron,10,4,center=x,offset=z)
        for y in (775,901):
            bead('Nit',x+u*(q+1),y,z+10*w,5,5,5,steel,8,5)
    for i in range(15):
        a=tau*i/15
        x=cx+54*sin(a)
        y=600+41*max(0,cos(a))**2
        z=53*cos(a)
        loop('Za',x,y,z,16,8,3.5,iron if i%2 else steel,-.55*sin(2*a),.26+1.06*(i%2),14,6)
    loop('Agatatoare',1308,650,65,17,8,3.6,steel,1.52,1,14,6)
    loop('Inel',1311,665,80,11,11,3.3,amber)
    # Trefoil key with open spaces, hanging across the two cage hoops.
    path=[(1306,723),(1297,728),(1279,727),(1269,714),(1273,698),(1285,692),(1295,695),
          (1294,682),(1309,674),(1322,681),(1325,693),(1324,698),(1336,698),(1344,711),
          (1339,724),(1328,730),(1314,726),(1307,716),(1304,737)]
    tube('Trifoi',[(x,y,85+(y-675)*.135) for x,y in path],4.7,amber,8,3)
    tube('Cheie',[(1305,730,95),(1301,751,96),(1285,857,99)],7.3,amber,12)
    for x,y in [(1303,742),(1302,748),(1286,854)]:
        tube('Inel cheie',[(x,y-2,97),(x-.65,y+2,97)],10,antique,12)
    for dy in (0,26):
        tube('Dintele cheii',[(1294-dy*.16,814+dy,98),(1322-dy*.16,817+dy,98),(1321-dy*.16,822+dy,98)],5,amber,6)
    tube('Garda',[(1305,814,98),(1301,843,98)],5,amber,6)

def details():
    [paper,moon,stag,vine,vortex,caribbean,blossom,prison][k]()

def light(name,position,target,power,color,size,height):
    data=bpy.data.lights.new(name,'AREA')
    o=bpy.data.objects.new(name,data)
    studio.objects.link(o)
    o.location=position
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
    data.energy=power
    data.color=color
    data.shape='RECTANGLE'
    data.size=size
    data.size_y=height
    return o

def box(name,loc,dimensions,mat,bevel,uvrange=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    ob=bpy.context.object
    ob.name=name
    for collection in list(ob.users_collection):collection.objects.unlink(ob)
    studio.objects.link(ob)
    ob.dimensions=dimensions
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.data.materials.append(mat)
    if uvrange:
        for loop in ob.data.loops:
            x,y,z=ob.data.vertices[loop.vertex_index].co
            u=x/dimensions[0]+.5
            v=uvrange[0]+(.5-z/dimensions[2])*(uvrange[1]-uvrange[0])
            ob.data.uv_layers.active.data[loop.index].uv=(u,1-v/1024)
    if bevel:
        mod=ob.modifiers.new('Cant','BEVEL')
        mod.width=bevel
        mod.segments=3
    return ob

def scene():
    panel=material('Brad patinat',.83,.24,0,'061e20')
    wood=material('Nuc',.48,.08,0,'542820')
    for j in range(12):
        box('Scandura',(0,.154,.474-.088*j),(1.4,.035,.088),panel,.002)
    for y,lo,hi in [(435,439,489),(922,925,990)]:
        z=(512-y-(25 if y>500 else 0))*UNIT
        box('Traversa',(0,-.0005,z-.023),(1.4,.258,.045),wood,.001)
        box('Polita',(0,0,z-.023),(1536*UNIT,.264,.046),satin,.0014,(lo,hi))
        box('Rama',(0,.005,z-.048),(1.3,.25,.006),wood,.0014)
        box('Incrustatie',(0,-.132,z-.002),(1.3,.001,.0012),amber,.0004)
    light('Apus',(-.99,-.35,.13),(0,0,.05),8,(1,.56,.27),.062,1.08)
    light('Geam',(.90,-.23,.15),(0,0,.05),6,(.63,.79,1),.065,1.15)
    light('Umplere',(-.1,-.72,.45),(0,.0,0),4,(1,.85,.67),.87,.42)
    for z in (.38,-.045):
        light('Banda',(0,.074,z),(0,0,z-.15),2.1,(1,.62,.27),1.2,.03)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                space=area.spaces.active
                space.overlay.show_overlays=False
                space.region_3d.view_perspective='CAMERA'
                space.region_3d.view_camera_zoom=7
                space.shading.type='MATERIAL'
                space.clip_start=.001

def combine(meshes):
    bpy.ops.object.select_all(action='DESELECT')
    for ob in meshes:
        ob.hide_set(False)
        ob.hide_render=False
    for i,parts in enumerate(bottles):
        for o in parts:
            o.parent=None
            o.location=(0,0,0)
            o.rotation_euler=(0,0,0)
            o.select_set(True)
        bpy.context.view_layer.update()
        bpy.context.view_layer.objects.active=parts[0]
        bpy.ops.object.join()
        ob=bpy.context.object
        ob.name=ob.data.name=NAMES[i]
        ob.location=(0,0,0)
        ob.rotation_euler.z=0
        ob.data.calc_loop_triangles()
        print('Model',ob.name,'surfaces',len(ob.data.materials),'triangles',len(ob.data.loop_triangles))
        assert len(ob.data.materials)>=4 and len(ob.data.loop_triangles)<11000
        assert abs(min(v.co.z for v in ob.data.vertices))<.0002
        meshes.append(ob)
        ob.select_set(False)
    for o in meshes:o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(BASE.parents[1]/'Recuzita'/'SticleMostenire.glb'),
        export_format='GLB',use_selection=True,export_yup=True,export_animations=False,
        export_cameras=False,export_lights=False,export_extras=False,export_image_format='AUTO')

def finish():
    scene()
    cam.data.ortho_scale*=1.054
    for i,parts in enumerate(bottles):
        for ob in parts:
            if i>=4:ob.location.z-=25*UNIT
    ref.hide_viewport=False
    guide.hide_set(True)
    if STAGE=='mesh':
        combine([uncork(i,parts) for i,parts in enumerate(bottles)])
    elif STAGE=='check':
        for i,parts in enumerate(bottles):
            for ob in parts:ob.rotation_euler.z=(-1 if i%2 else 1)*.52
        cam.rotation_euler.x=pi/2-.066
        cam.location.z=3*math.tan(.066)
        cam.data.ortho_scale*=1.02
        render('Sticle-atelier.png',1536,6)
    else:
        for i,parts in enumerate(bottles):
            for ob in parts:ob.rotation_euler.z=[.16,.11,-.14,-.12,.06,-.12,.09,-.09][i]
            root_for_editing(i,parts)
        serving=[uncork(i,parts) for i,parts in enumerate(bottles)]
        for o in serving:
            o.hide_set(True)
            o.hide_render=True
        render('Sticle-Blender.png',1920,12)
        bpy.ops.object.select_all(action='DESELECT')
        bpy.ops.wm.save_as_mainfile(filepath=str(BASE/'Sticle.blend'),compress=True)
        combine(serving)

def root_for_editing(i,parts):
    root=bpy.data.objects.new('Editie '+str(i+23),None)
    root.empty_display_size=.04
    root.location=parts[0].location
    root.rotation_euler=parts[0].rotation_euler
    parts[0].users_collection[0].objects.link(root)
    for o in parts:
        o.parent=root
        o.location=(0,0,0)
        o.rotation_euler=(0,0,0)

def uncork(i,parts):
    # A lightweight version used only during the pour. Fine engraving stays in
    # the common atlas, and the mouth is recessed behind a turned lip.
    global col,cx,k,bottom,anchor
    k=i;cx=CX[i];bottom=FLOOR[i];anchor=(0,0,0)
    col=group('Servire '+NAMES[i])
    keep=('Corp ','Veriga','Margine','Talpa','Picior','Guler','Chenare','Ceara scursa',
          'Picatura','Soclu','Buza','Toarta','Spinare','Ansa','Centura','Gratie','Snur',
          'Cheie','Trifoi','Garda','Dintele','Agatatoare','Inel','Ciucure','Colac')
    copies=[]
    for src in parts:
        if not src.name.startswith(keep):continue
        ob=bpy.data.objects.new(src.name+' Bar',src.data.copy())
        col.objects.link(ob)
        copies.append(ob)
    y=[102,106,53,28,559,548.5,533,548][i]
    r=[36,35,38,30,31,37,48,37][i]
    lip=enamel if i in (5,6) else steel if i in (1,7) else amber
    # Build the outer and inner radii as one solid lathed annulus.
    path=[(y+3,r*.97),(y-2,r*1.04),(y-8,r*1.04),(y-10,r),
          (y-10,r*.78),(y-8,r*.73),(y+3,r*.73)]
    verts=[(cx+w*sin(j*tau/24),v,w*cos(j*tau/24)) for v,w in path for j in range(24)]
    copies.append(obj('Buza deschisa',verts,stitch(len(path),24,False,True),lip))
    copies.append(vessel('Interior',[(y-1,r*.82,r*.82),(y+2,r*.81,r*.81)],black,n=24))
    bpy.ops.object.select_all(action='DESELECT')
    for o in copies:o.select_set(True)
    bpy.context.view_layer.objects.active=copies[0]
    bpy.ops.object.join()
    ob=bpy.context.object
    ob.data.name=ob.name='Bar'+NAMES[i]
    ob.data.calc_loop_triangles()
    mod=ob.modifiers.new('Servire','DECIMATE')
    mod.ratio=min(1.,2200/len(ob.data.loop_triangles))
    bpy.ops.object.modifier_apply(modifier=mod.name)
    ob.data.calc_loop_triangles()
    print('Bar',ob.name,len(ob.data.loop_triangles))
    assert abs(ob.dimensions.z-(bottom-y+10)*UNIT)<.001
    ob.select_set(False)
    return ob

def camera():
    ca=bpy.data.cameras.new('Obiectiv')
    ob=bpy.data.objects.new('Vedere frontala',ca)
    studio.objects.link(ob)
    ca.type='ORTHO'
    ca.ortho_scale=UNIT*1536
    ob.location=(0,-3,0)
    ob.rotation_euler=(pi/2,0,0)
    sc.camera=ob
    return ob
def render(file,w=1536,samples=6):
    sc.render.engine='CYCLES'
    sc.cycles.samples=samples
    sc.cycles.max_bounces=3
    sc.cycles.use_denoising=samples>1
    try:
        pref=bpy.context.preferences.addons['cycles'].preferences
        pref.compute_device_type='OPTIX'
        pref.get_devices()
        for dev in pref.devices:dev.use=(dev.type=='OPTIX')
        if any(d.use for d in pref.devices):sc.cycles.device='GPU'
    except Exception as exc:print(exc)
    sc.view_settings.view_transform='Standard'
    sc.render.resolution_x=w
    sc.render.resolution_y=int(w*2/3)
    sc.render.image_settings.file_format='PNG'
    sc.render.filepath=str(BASE/file)
    bpy.ops.render.render(write_still=True)

bottles=[]
for k,cx in enumerate(CX):
    bottom=FLOOR[k]
    anchor=((cx-768)*UNIT,0,(512-bottom)*UNIT)
    col=group(str(23+k)+' '+NAMES[k])
    shape(k)
    stopper()
    if STAGE!='silhouettes':details()
    bottles.append(list(col.objects))
cam=camera()
if STAGE=='silhouettes':
    sc.world.color=(1,1,1)
    sc.view_layers[0].material_override=black
    render('Sticle-profile.png',1050,1)
else:
    finish()
