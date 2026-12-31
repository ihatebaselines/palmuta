# World space is X, north, up. A meandering lane meets the inn on its south side.
section("Ulita")
def earth(x):return .68*sin((x-11)*.19)+.65*sin((x-12)*.36) if x>11 else 0
mud=mat("Uliță","736356",rough=.42)
verge=mat("Pământ frunze","37362a")
bark=mat("Coajă","33231a")
stuf=mat("Stuf","534431")
shingle=mat("Șiță","342431")
flint=mat("Temelie","62554e")
chalk=mat("Huma","f0e2ba")
glow=mat("Lampă la geam","ff972d",glow=1.6)
glow2=mat("Jar stins","ec5810",glow=.52)
indigo=mat("Sub streașină","122237",rough=.19)
meadow=mat("Iarbă","54543a")
russet=mat("Frunza","ae6325")
blackcloth=mat("Suman","110e16",rough=1)
pond=mat("Baltă","181b23",metal=.58,rough=.22)
finishes={wall:('clay_plaster',1.72),chalk:('clay_plaster',2),post:('rough_wood',1.7),dark:('dark_wooden_planks',1.9),oak:('wood_table_worn',1.3),bark:('bark_brown_02',1.6),mud:('brown_mud_rocks_01',2.92),verge:('leaves_forest_ground',2.3),flint:('rustic_stone_wall',2.27),stone:('rustic_stone_wall',2.6),stuf:('reed_roof_03',2.44),shingle:('roof_slates_02',2.1)}
for j,m in enumerate(wood):finishes[m]=(['rough_wood','wood_table_worn','dark_wooden_planks'][j%3],1.27+.11*j)

box("Miriște",(0,-32,-.13),(96,52,.24),verge,0)
v=[];f=[]
for i in range(170):
    d=7.85+i*.28
    for side in [-1,1]:v.append((earth(d)+side*(1.71+.14*sin(.7*d)+r.random()*.22),-d,0))
    if i:f.append((i*2-2,i*2,i*2+1,i*2-1))
mesh("Cale",v,f,mud)
for i in range(96):
    d=r.uniform(10,48)
    x=earth(d)+r.choice([-1,1])*r.uniform(.35,1.56)
    obj1=disc("Apă",(x,-d,.001),1,.002,pond,9,b=0)
    obj1.scale=(r.uniform(.021,.101),r.uniform(.068,.27),1)
# banked verge blades and scattered fallen bronze leaves
for mat1,L in [(meadow,4200),(russet,960)]:
    vv=[];ff=[]
    for i in range(L):
        d=r.uniform(10,51);s=r.choice([-1,1]);x=earth(d)+s*r.uniform(1.81 if mat1==meadow else .38,4)
        w=r.uniform(.01,.048);h=r.uniform(.062,.319);j=len(vv)
        if mat1==meadow:
            vv.extend([(x-w,-d,-.02),(x+w,-d+.03,-.02),(x+r.uniform(-.12,.12),-d+.03,h)])
            ff.append((j,j+1,j+2))
        else:
            vv.extend([(x-w,-d,.004),(x,-d-w*2,.011),(x+w,-d,.004),(x+w,-d+.093,.014)])
            ff.append((j,j+1,j+2,j+3))
    mesh("Măturică",vv,ff,mat1)

def hipped(p,w,d,h,m,tail=.32):
    # Four uninterrupted roof planes, sloped ridge, thick straw lip
    x=w/2;y=d/2;u=max(.2,x-.845*y)
    v=[(-x,-y,0),(x,-y,0),(x,y,0),(-x,y,0),(-u,0,h),(u,0,h)]
    v.extend([(a,b,c-tail) for a,b,c in v[:4]])
    mesh('Acoperiș în patru ape',v,[(0,1,5,4),(1,2,5),(2,3,4,5),(3,0,4),(9,8,7,6),(0,6,7,1),(1,7,8,2),(2,8,9,3),(3,9,6,0)],m,p)
    box('Coamă',(p[0],p[1],p[2]+h),(u*2+.24,.25,.19),wood[1])
    for s in [-1,1]:
        for q in [-1,1]:bar('Muchie',(p[0]+s*x,p[1]+q*y,p[2]),(p[0]+s*u,p[1],p[2]+h),.098,wood[4])
def lightwindow(x,y,z,w,h,m):
    box('Fereastră',(x,y,z),(w,.053,h),m)
    for s in [-1,1]:
        box('Toc',(x+s*w*.51,y-.064,z),(.086,.145,h+.137),post)
        box('Sprânceană',(x,y-.087,z+s*h*.52),(w+.234,.24,.086),wood[1])
        box('Oblon',(x+s*w*.762,y-.135,z),(.37*w,.075,h*.99),wood[5],.006,(0,0,-s*.2))
        for q in [-1,1]:box('Balamale',(x+s*w*.762,y-.219,z+q*h*.33),(.37*w,.044,.036),iron,.002,(0,0,-s*.2))
    for j in range(1,4):box('Cercevea',(x+(j-2)*w*.25,y-.043,z),(.04,.06,h),dark)
    for q in [-1,1]:box('Cercevea',(x,y-.051,z+.21*q*h),(w,.054,.047),dark)
def support(x,y,z,H):
    turn("Fus",(x,y,z),[(0,.13),(.14,.14),(.21,.092),(.34*H,.082),(.4*H,.145),(.44*H,.09),(.67*H,.082),(.74*H,.142),(.79*H,.095),(H-.18,.1),(H-.085,.173),(H,.184)],post,8)
    for a in [.39,.742]:disc("Inel cioplit",(x,y,z+a*H),.145,.044,oak,8,b=0)
    for q in [-1,1]:bar('Contrafișă',(x,y,z+H-.572),(x+q*.559,y,z+H),.087,wood[2])
def hut(i,x,d,a,lit):
    section('Case')
    old=set(col.objects)
    box("Soclu",(0,.1,.152),(7.7,5.83,.412),flint)
    box("Casă",(0,.586,1.42),(7.54,4.52,2.24),chalk)
    box('Prispă',(0,-2.262,.406),(7.774,1.315,.138),wood[2])
    for z in [.54,2.39,2.53]:box('Brâu',(0,-1.709,z),(7.63,.151,.093),blue if i%2 else post)
    box('Ușă',(0,-1.791,1.43),(1.035,.122,1.975),dark)
    for z in [.57,1.23,2.24]:box("Lemn",(0,-1.88,z),(1.1,.078,.073),post)
    for k in range(3):box('Treaptă',(0,-3.39+.186*k,.071+k*.14),(1.57,.344,.14),flint)
    for q in [-1,1]:
        lightwindow(2.07*q,-1.755,1.55,1.055,1.112,(glow if q==-1 else glow2) if lit else indigo)
        for k in range(3):support(q*(.78+1.35*k),-2.773,.43,2.133)
        box("Cotieră",(q*2.166,-2.79,1.084),(2.72,.121,.1),post)
        for k in range(12):box("Ulucă",(q*(.91+k*.219),-2.803,.739),(.123,.068,.59),wood[2],0)
    box("Cosoroabă",(0,-2.812,2.601),(8,.18,.17),dark)
    hipped((0,-.076,2.866),8.56,6.51,2.565 if i%2 else 2.163,stuf if i%3 else shingle,.244)
    box("Horn",(2.25,.592,4.76),(.572,.54,1.92),flint)
    box("Capac",(2.25,.592,5.692),(.704,.696,.142),stone)
    if lit:felinar(.78,-2.941,1.849)
    matx=Matrix.Translation((x,-d,0))@Matrix.Rotation(a,4,'Z')
    for o in col.objects:
        if o not in old:
            o.location=matx@o.location
            o.rotation_euler=(Matrix.Rotation(a,3,'Z')@o.rotation_euler.to_matrix()).to_euler()
for i,(x,d,a,lit) in enumerate([(-7.41,17,1.21,True),(7.62,22,-1.27,True),(-7.43,28,1.26,False),(8.3,34,-1.03,True),(-8.1,40,1.32,True),(7.3,46,-1.49,False),(-7.1,52,1.35,False)]):hut(i,x,d,a,lit)

section('Garduri')
for s in [-1,1]:
    def fence(d):return s*3.14+.26*sin(d*.38)
    for i in range(40):
        d=11+i
        if any(abs(d-j)<.92 for j in ([17,28,40] if s<0 else [22,34,46])):continue
        x=fence(d)
        bar('Par',(x,-d,-.1),(x+r.uniform(-.1,.1),-d,.97+r.random()*.22),.109,post,k=.002)
        for j in range(9):
            c=.084+j*.096
            v=1 if (i+j)%2==0 else -1
            bar('Nuia',(x+v*.083,-d,c),(fence(d+1)-v*.083,-d-1.026,c+r.uniform(-.037,.037)),.073,wood[j%3],k=0)
        bar('Învelitoare',(x,-d,.989),(fence(d+1),-d-1.03,.989),.166,stuf,k=0)
# old oaks with tiered forked limbs and roots, packed into a single collection
section('Codrul')
vv=[];ff=[]
def limb(p,q,r1,r2):
    d=(q-p).normalized()
    x=d.orthogonal().normalized()
    y=d.cross(x);j=len(vv)
    n=7 if r1>.13 else 4
    p=p-d*r1*.56;q=q+d*r2*.38
    for a,b in [(p,r1),(q,r2)]:
        for i in range(n):
            angle=2*pi*i/n
            vv.append(tuple(a+b*(x*cos(angle)+y*sin(angle))))
    for i in range(n):k=j+i;l=j+(i+1)%n;ff.append((k,l,l+n,k+n))
def fork(p,angle,radius,reach,level):
    a=angle+r.uniform(-.42,.42)
    q=p+Vector((cos(a)*reach,sin(a)*reach,r.uniform(.36,1.47)*reach))
    limb(p,q,radius,radius*.61)
    if level:
        fork(q,a+r.uniform(.21,.97),radius*.67,reach*.711,level-1)
        fork(q,a-r.uniform(.31,1.13),radius*.512,reach*.728,level-1)
    else:
        for i in range(2):
            limb(q,q+Vector((cos(a+i*1.72)*reach*.71,sin(a+i*1.72)*reach*.71,r.uniform(-.14,.55))),.018,.002)
def oak_tree(x,d,size,n):
    p=Vector((x,-d,-.04))
    for j in range(7):
        a=j*.9
        limb(p+Vector((0,0,.68*size)),p+Vector((size*.867*cos(a),size*.861*sin(a),-.04)),.23*size,.036)
    for i in range(6):
        w=p+Vector((r.uniform(-.24,.24)*size,r.uniform(-.24,.24)*size,(1.27 if i<2 else .875)*size))
        limb(p,w,size*(.47-i*.054),size*(.418-i*.05))
        if i>=1:fork(w,i*2.18+d,(.229-i*.019)*size,1.84*size,n)
        p=w
for side in [-1,1]:
    for j,d in enumerate(([12.7,22.94,33.2,45.83,50] if side<0 else [15.1,27.46,39.6,51])):
        oak_tree(side*r.uniform(2.53,3.8),d,r.uniform(1.07,1.41),4)
    for j in range(18):oak_tree(side*r.uniform(11,24),r.uniform(5,57),r.uniform(1.25,2.3),2)
for i in range(7):oak_tree(i*4-12,54+r.random()*4,r.uniform(1.22,1.8),2)
mesh("Stejari",vv,ff,bark)
for k in range(23):
    x=k*2.35-25
    d=55.24+r.random()*4.1
    h=r.uniform(5.1,13.43)
    turn('Marginea codrului',(x,-d,-2),[(0,3.8),(h*.4,2.1),(h,.5)],bark,9)
for k in range(14):
    d=12+k*2.66
    for s in [-1,1]:
        turn('Deal',(s*16,-d,-.44),[(0,6),(3.04,3.88),(r.uniform(4.5,8.52),.866)],verge,8)

