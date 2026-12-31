# Silhouettes, fittings and inlaid surfaces from the two prop boards in briefs.
def enamel(path, shine=.37, metal=.09, strength=.14):
    m=image_mat('Blender/Lut/'+path+'.png')
    pr=m.node_tree.nodes.get('Principled BSDF')
    m.node_tree.links.remove(pr.inputs['Alpha'].links[0])
    pr.inputs['Roughness'].default_value=shine
    pr.inputs['Metallic'].default_value=metal
    m.node_tree.links.new(pr.inputs['Base Color'].links[0].from_socket,pr.inputs['Emission Color'])
    pr.inputs['Emission Strength'].default_value=strength
    return m
vitrail=enamel("Email")
cerneala=enamel("Horezu",.41,.03,.13)
def blid(x,y,z,albastru):
    # A deep, glazed serving bowl, with the flower centred in the well.
    profile=[(0,.064),(.005,.067),(.007,.082),(.017,.095),(.043,.12),(.061,.131),(.065,.132),(.068,.13),(.069,.127),(.057,.122),(.033,.107),(.021,.088),(.017,.071),(.016,.052)]
    o=turn("Castron de Horezu",(x,y,z),profile,cerneala,48)
    mapped(o,lambda a,b,c:((.25 if albastru else .75)+1.88*a,.75+1.88*b))
    ring("Picior",(x,y,z+.004),.063,.004,white,36,6)
    ring("Buză smălțuită",(x,y,z+.064),.131,.002,blue if albastru else red,48,5)
def farfurie(x,y,z,R,m):
    o=turn("Strachină pictată",(x,y,z),[(R*u,R*v) for u,v in [(0,.34),(.036,.4),(.05,.46),(.17,.95),(.19,1),(.215,.989),(.223,.94),(.13,.5),(.122,.36)]],cerneala,48,front)
    mapped(o,lambda a,b,c:((.25 if m==blue else .75)+.249*a/R,.75+.249*b/R))
    for k in [-1,1]:
        bar("Clips",(x+k*.6*R,y+.012,z-.83*R),(x+k*.6*R,y-.22*R,z-.803*R),.009,brass,k=0)
        bar("Cui",(x+k*.6*R,y-.22*R,z-.803*R),(x+k*.57*R,y-.238*R,z-.74*R),.008,brass,k=0)
def lalea(x,y,z,sc):
    prof=[(.048,.088),(.12,.112),(.174,.09),(.212,.056)]
    o=turn("Lalele",(x,y,z),[(h*sc,d*sc) for h,d in prof],cerneala,36)
    uv=o.data.uv_layers.new()
    for j,f in enumerate(o.data.polygons[1:-1]):
        k=j%12
        for i,(dx,dy) in zip(f.loop_indices,[(0,0),(1,0),(1,1),(0,1)]):
            uv.data[i].uv=(.502+.495*(k+dx)/12,.004+.491*(j//36+dy)/3)
broderie=enamel("Zestre",.81,.01,.095)
repousse=enamel("Zestre",.36,.41,.13)
def mapped(o,fn):
    d=o.data;uv=d.uv_layers.new(name='UVMap')
    for loop in d.loops:uv.data[loop.index].uv=fn(*d.vertices[loop.vertex_index].co)
    return o
def quadrant(o,u,v,s=.48,t=.48):
    for k in o.data.uv_layers.active.data:
        k.uv=(u+k.uv.x*s,v+k.uv.y*t)
    return o
def cahle(x,y,z,rooster):
    quadrant(panel("Cahlă smălțuită",(x,y,z),.249,.246,vitrail,front),.503 if rooster else .003,.553,.494,.443)
    for k in [-1,1]:
        box('Nervură',(x+k*.117,y-.001,z),(.004,.004,.237),brass,.001)
        box('Nervură',(x,y-.001,z+k*.117),(.237,.004,.004),brass,.001)
def slim(name,pts,d,m):
    o=pipe(name,pts,d,m);o.data.resolution_u=3;o.data.bevel_resolution=1
    return o
steel=mat("Oțel călit","bfcad2",.64,.26,.085)
bronze=mat("Bronz înnegrit","684426",.51,.34)
hide=mat("Piele de șa","522a20",.08,.54)
def roata(x,y,z,R,ang=0):
    def p(a,b,c):return (x+R*(a*cos(ang)-b*sin(ang)),y+R*(b*cos(ang)+a*sin(ang)),z+R*c)
    rot=(pi/2,0,ang)
    for k in range(12):
        a=k*pi/6
        axis=Vector((cos(a)*cos(ang),cos(a)*sin(ang),sin(a))).to_track_quat('Z','Y').to_euler()
        turn('Spiță de frasin',(x,y,z),[(u*R,t*R) for u,t in [(.136,.071),(.21,.065),(.225,.053),(.69,.04),(.79,.051),(.87,.048),(.93,.042)]],wood[k%3],10,axis)
        disc('Papuc',p(.838*cos(a),0,.838*sin(a)),.067*R,.113*R,iron,8,axis,0)
        for t in [.838,.93]:
            disc("Nit",p(t*cos(a),-.068,t*sin(a)),R*(.018 if t<.9 else .024),.026*R,brass,10,rot,0)
    for k in range(6):
        v=[];f=[]
        for i in range(9):
            a=pi*(k/3+i/24-1/12)+(.003 if i==0 else -.003 if i==8 else 0)
            for t,d in [(.87,-.065),(.981,-.065),(.981,.065),(.87,.065)]:v.append(p(t*cos(a),d,t*sin(a)))
            if i:
                for j in range(4):
                    l=i*4+j;h=i*4+(j+1)%4;f.append((l-4,h-4,h,l))
        mesh('Obadă',v,[(3,2,1,0)]+f+[(32,33,34,35)],wood[1+k%3],bevel=.008*R)
    rim=turn('Bandaj',(x,y,z),[(R*u,R*v) for u,v in [(-.068,.979),(-.068,1),(.068,1),(.068,.979),(-.068,.979)]],iron,64,rot)
    import bmesh
    bm=bmesh.new();bm.from_mesh(rim.data)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if len(f.verts)>4],context="FACES")
    bm.to_mesh(rim.data);bm.free()
    for t in [.872,.982]:ring("Cerc",(x,y-R*.061*cos(ang),z) if not ang else p(0,-.061,0),t*R,.013*R,bronze,48,6,rot)
    turn('Butuc',(x,y,z),[(u*R,v*R) for u,v in [(-.145,.162),(.067,.181),(.128,.216),(.164,.207),(.187,.141)]],wood[0],24,rot)
    for d,rad1 in [(.12,.21),(.179,.16)]:ring('Bucșă',p(0,-d,0),rad1*R,.017*R,iron,28,5,rot)
    turn("Osie",p(0,-.185,0),[(0,.108*R),(.042*R,.093*R),(.063*R,.058*R),(.071*R,.024*R)],brass,18,rot)
    for k in range(8):disc("Bulon",p(.168*cos(k*pi/4),-.181,.168*sin(k*pi/4)),.017*R,.036*R,gold,7,rot,0)

def blade(x,y,z,a=0):
    def p(h,d=0,t=0):return (x+h*sin(a)+d*cos(a),y+t,z+h*cos(a)-d*sin(a))
    v=[];f=[]
    for i,(h,w) in enumerate([(-.729,.0005),(-.603,.028),(.25,.054),(.292,.061),(.324,.06)]):
        for d,t in [(-1,0),(-.72,.012),(0,.018),(.72,.012),(1,0),(.72,-.012),(0,-.018),(-.72,-.012)]:
            v.append(p(h,d*w,t*min(1,w/.022)))
        if i:
            for j in range(8):
                l=i*8+j;q=i*8+(j+1)%8;f.append((l-8,l,q,q-8))
    mesh("Lamă cu două tăișuri",v,f,steel,bevel=.0009)
    slim("Șanț",[p(h,0,-.017) for h in (-.44,-.38,.29)],.0035,bronze)
    axis=(0,a,0)
    for s in (-1,1):
        slim("Gardă",[p(h,d*s) for h,d in [(.389,0),(.389,.086),(.371,.171),(.351,.207)]],.021,brass)
        disc("Volută",p(.351,s*.207),.029,.05,gold,10,front)
        for i in range(3):disc("Gravură",p(.384-.006*i*i,s*(.064+.047*i),-.021),.007,.005,iron,8,front,0)
    turn("Mâner",p(.337),[(-.036,.046),(.044,.035),(.154,.028),(.274,.036)],hide,16,axis)
    for k in range(9):ring("Împletitură",p(.366+.029*k),.032+.004*cos(.758*k),.004,brass if k in (0,8) else bronze,16,5,axis)
    for h,ra in [(.389,.047),(.63,.057)]:
        disc("Măciulie",p(h),ra,.062,brass,16,front)
        ring("Inel",p(h,0,-.033),ra*.83,.005,gold,18,5,front)
        disc("Granat",p(h,0,-.036),ra*.54,.018,ruby,8,front)
def shield(x,y,z,size,m):
    # Bowed heater shield, a separate steel back and two rolled welts.
    def p(u,v,d=0):return (x+u*size,y+size*(.35*u*u-.091+d),z+v*size)
    def edge(t):return .389*(1-.025*t-.968*t**3)
    v=[];f=[]
    for i in range(17):
        t=i/16
        for j in range(17):
            a=j/8-1;v.append(p(a*edge(t),.51-t*1.092-.121*abs(a)**1.39*(1-t)))
            k=len(v)-1
            if i*j:f.append((k-18,k-1,k,k-17))
    o=mesh("Cerbul de pe Someș",v,f,vitrail)
    mapped(o,lambda X,Y,Z:(.249+.548*(X-x)/size,.257+.437*(Z-z)/size))
    mod=o.modifiers.new('Miez de lemn','SOLIDIFY');mod.thickness=size*.048
    for d,w,M in [(0,.026,brass),(-.021,.009,gold)]:
        pts=[(X,Y+d*size,Z) for X,Y,Z in v[:17]+v[33::17]+v[-17::-17]]
        slim("Bordură",pts,w*size,M)
    for s in [-1,1]:
        for k in range(8):
            t=.055+.114*k;u=edge(t)*s
            disc("Țintă",p(u,.389-.971*t,-.029),size*.013,.008,gold,8,front,0)
    box("Agățătoare",(x,y+.07,z),(.086,.176,.141),dark)

def inlay(name,p,w,h,ang=0):
    return quadrant(panel(name,p,w,h,broderie,(pi/2,0,ang)),.006,.007,.489,.51)
def embossed(name,p,profile,repeat=4,N=32,rotation=None):
    o=turn(name,p,profile,repousse,N,rotation)
    uv=o.data.uv_layers.new(name="UVMap")
    for j,f in enumerate(o.data.polygons[1:-1]):
        k=j%N;u=(k*repeat%N)/N
        for i,xy in zip(f.loop_indices,[(u,0),(u+repeat/N,0),(u+repeat/N,1),(u,1)]):
            uv.data[i].uv=(.505+.491*xy[0],.007+.51*(j//N+xy[1])/(len(profile)-1))
    return o
def eye(x,y,z):
    # Closed, convex porcelain almond with raised brass bezels front AND back.
    def contour(i,s):return .31*(i/16-1),s*.148*sin(pi*i/32)**1.39
    for side in (-1,1):
        v=[];f=[]
        for i in range(33):
            u,h=contour(i,1)
            for j in range(13):
                t=j/6-1
                v.append((x+u,y+side*(.018+.056*(h/.148)*(1-t*t)),z+h*t))
                k=len(v)-1
                if i*j:
                    face=(k-14,k-1,k,k-13)
                    f.append(face if side<0 else face[::-1])
        o=mesh("Porțelan",v,f,white if side<0 else bronze)
        for q in o.data.polygons:q.use_smooth=True
        for s in (-1,1):
            slim("Pleoapă",[(x+u,y+side*.021,z+h) for u,h in [contour(i,s) for i in range(33)]],.026,brass)
    for s in (-1,1):
        for d in (-1,1):
            slim('Volută',[(x+d*a,y-.02,z+s*b) for a,b in [(0,.18),(.062,.175),(.154,.122),(.216,.084),(.235,.043),(.268,.037),(.279,.065),(.254,.077),(.25,.06)]],.012,brass)
            slim('Frunză',[(x+d*a,y-.031,z+s*b) for a,b in [(.193,.093),(.156,.121),(.125,.111),(.136,.082),(.149,.091)]],.008,gold)
        for j in range(23):
            u,h=contour(2+j*28/22,s);cab(x+u,y-.045,z+h,.0055,gold)
        cab(x+s*.311,y-.019,z,.037,brass)
        cab(x,y-.025,z+s*.181,.028,emerald)
    disc('Iris • montură',(x,y-.046,z),.104,.05,bronze,48,front)
    ring('Iris • sertar',(x,y-.071,z),.102,.006,gold,48,6,front)
    o=turn('Iris • email',(x,y-.069,z),[(0,.102),(.016,.09),(.027,.071),(.035,.044),(.038,.009)],vitrail,48,front)
    mapped(o,lambda a,b,c:(.754+2.35*a,.30+2.4*b))
    cab(x-.026,y-.106,z+.037,.009,glint)
    cab(x-.011,y-.107,z+.042,.003,glint)
def inel_faur(x,y,z):
    ring('Verigă',(x,y,z),.18,.038,brass,56,12,front)
    for d in (-1,1):
        ring('Margine',(x,y+d*.031,z),.168,.009,gold,52,6,front)
        for j in range(8):
            a=.21+j*.29;h=.184*cos(a);u=d*.184*sin(a)
            ring("Montură",(x+u,y-.034,z+h),.015,.004,gold,12,5,front)
            cab(x+u,y-.038,z+h,.014,blood)
    for j in range(3):ring('Coroană',(x,y-.032-.024*j,z+.164),.117-.005*j,.016,brass,24,7,front)
    o=turn("Rubin",(x,y-.057,z+.164),[(-.052,.058),(.023,.111),(.032,.111),(.067,.07),(.079,.045)],blood,10,front)
    for f in o.data.polygons:f.use_smooth=False
    for k in range(10):
        a=k*pi/5;b=a+pi/5
        v=[(x+r*cos(th),y-d,z+.164+r*sin(th)) for r,d,th in [(.111,.09,a),(.111,.09,b),(.07,.125,b),(.07,.125,a)]]
        mesh("Fațetă",v,[(0,1,2,3)],[ruby,blood,red,bronze,ruby][k%5])
    cab(x-.029,y-.138,z+.207,.01,glint)
    for s in (-1,1):
        for d in (-1,1):
            slim('Gheară',[(x+s*u,y-v,z+.164+h*d) for u,v,h in [(.103,.024,.069),(.088,.09,.078),(.063,.114,.064)]],.011,gold)
def bridle(x):
    box("Șipcă",(x,-3.762,2.13),(.36,.129,.15),wood[1],.017)
    for dx in [-.127,0,.127]:
        disc("Cui",(x+dx,-3.878,2.135),.028 if not dx else .018,.159,bronze,16,front)
        disc("Floare",(x+dx,-3.959,2.135),.033 if not dx else .022,.011,brass,12,front)
    for s in (-1,1):
        pts=[(x+s*u,-3.875,z) for u,z in [(0,2.168),(.073,2.125),(.157,1.841),(.124,1.456),(.11,1.36)]]
        slim('Curea',pts,.024,hide)
        for k in (-1,1):slim("Cusătură",[(u+.013*k,d-.019,h) for u,d,h in pts],.002,oak)
        ring('Zăbală',(x+s*.111,-3.875,1.302),.061,.009,brass,20,6,front)
        for d in (-1,1):
            box('Cataramă',(x+s*.154+d*.033,-3.909,1.755),(.009,.013,.087),brass)
            box('Cataramă',(x+s*.154,-3.909,1.755+.044*d),(.074,.013,.009),brass)
        for j in range(5):disc('Gaură',(x+s*(.144-.002*j),-3.898,1.676-.029*j),.004,.005,black,8,front,0)
    for h in [1.435,1.907]:
        box('Fruntar',(x,-3.907,h),(.279,.026,.057),hide)
        for k in range(7):disc('Țintă',(x+.036*(k-3),-3.923,h),.007,.01,gold,8,front,0)
    for s in (-1,1):
        bar("Zăbală",(x+.082*s,-3.875,1.302),(x,-3.89,1.274),.022,brass)
        slim("Dârlogi",[(x+s*u,-3.935-d,h) for u,d,h in [(.112,0,1.265),(.136,.018,.941),(.181,.025,.75),(.105,.041,.684),(.059,.055,.806),(.093,.069,1.205),(.209,.069,1.436),(.127,0,2.145)]],.013,hide)
    box("Consolă",(x,-3.756,2.761),(.066,.099,.321),iron)
    slim("Consolă",[(x,-3.782,2.633),(x,-3.926,2.833),(x,-4.014,2.863),(x,-4.014,2.791)],.013,bronze)
    felinar(x,-4.014,2.427)

def blanket(x,y,w,j):
    # Draped coverlet with rounded crown, corner folds, hanging valance and tassels.
    box("Somieră",(x,y,3.951),(w,2.067,.358),wood[1],.028)
    box("Saltea",(x,y,4.173),(w,2.087,.182),paper,.057)
    for s in (-1,1):
        for d in (-1,1):
            turn("Stâlp",(x+s*(w*.5-.041),y+d*1.013,3.602),[(0,.059),(.067,.064),(.107,.046),(.138,.067),(.522,.061),(.563,.047),(.593,.072),(.623,.068),(.675,.037),(.718,.064),(.768,.05),(.797,.013)] if d<0 else [(0,.054),(.08,.069),(.159,.06),(.894,.055),(.937,.071),(.994,.046),(1.04,.073),(1.111,.048),(1.141,.014)],wood[1],14)
            ring("Brâu",(x+s*(w*.5-.041),y+d*1.013,4.202 if d<0 else 4.54),.069,.005,brass,16,5)
    box("Tăblie",(x,y+1.013,4.315),(w-.09,.102,.492),dark,.032)
    for k in (-1,0,1):
        inlay("Rozetă",(x+k*(w-.12)/3,y+.96,4.325),(w-.12)/3,.433)
        inlay("Rozetă",(x+k*(w-.12)/3,y-1.036,3.934),(w-.12)/3,.29)
    slim("Coroană",[(x+(w-.12)*(i/16-.5),y+.975,4.56+.083*sin(pi*i/16)**4) for i in range(17)],.034,wood[3])
    def form(u,t):
        side=abs(u*2-1);hang=max(0,(side-.802)/.198);foot=max(0,(.165-t)/.165)
        dx=w*(u-.5)*1.22-(.103*w-.016)*hang**1.25*(1 if u>.5 else -1)
        dy=t*1.81-1.32+.227*foot**1.49
        ripple=.011*cos(14*u+9*t)+.006*sin(37*u-10*t)+.005*sin(15*t+3*u)
        dz=4.375-.029*side**2-.211*hang**1.61-.242*foot**1.56+ripple+.019*cos(41*t)*hang+.016*sin(47*u)*foot
        return (x+dx+.011*hang*sin(t*47),y+dy+.012*foot*sin(58*u),dz)
    def grid(name,N,func,quadr):
        v=[];f=[]
        for a in range(N+1):
            for b in range(N+1):
                v.append(func(b/N,a/N));k=len(v)-1
                if a*b:f.append((k-N-2,k-N-1,k,k-1))
        o=mesh(name,v,f,broderie)
        uv=o.data.uv_layers.new()
        for loop in o.data.loops:
            k=loop.vertex_index
            uv.data[loop.index].uv=(.005+.5*quadr+.49*(k%(N+1))/N,.529+.467*(k//(N+1))/N)
        for q in o.data.polygons:q.use_smooth=True
        mod=o.modifiers.new("Margini întoarse","SOLIDIFY");mod.thickness=.024
    grid('Plapumă',30,form,0)
    slim("Paspoal",[form(i/36,1) for i in range(37)],.014,paper)
    for i in range(41):
        a,b,c=form(.061+.878*i/40,0)
        bar("Ciucuri",(a,b,c),(a,b-.012,c-.049-.009*sin(i)),.008,paper,k=0)
    for sign in (-1,1):
        def pillow(u,t):
            a=2*u-1;b=2*t-1
            q=sqrt(max(0,(1-a*a)*(1-b*b)))
            return (x+sign*w*.219+a*w*(.226-.022*b*b),y+.678+b*(.247-.027*a*a),4.294+.133*q+.052*b+.005*sin(41*u+7*b))
        grid("Pernă",14,pillow,1)
        box("Puf",(x+sign*w*.219,y+.678,4.266),(.411,.416,.091),paper,.04)
def roses(x,y,z):
    for i in range(11):
        a=i*2.4;d=.172*sqrt(i/10)
        tip=Vector((x+d*cos(a),y+d*sin(a),z+.613-.133*i/10+.037*cos(i*8)))
        base=Vector((x,y,z+.245))
        slim("Tulpină",[base,base.lerp(tip,.52)+Vector((0,.009,.022)),tip],.005,green)
        for t in (0,1):
            st=base.lerp(tip,.34+.21*t)
            en=st+Vector((.135*cos(a+.83*t),.135*sin(a+.83*t),.048+.036*t))
            m=(st+en)/2;v=Vector((.034*sin(a),-.034*cos(a),.018))
            mesh("Frunză",[st,m+v,m+Vector((0,0,.026)),m-v,en],[(0,1,2),(0,2,3),(1,4,2),(2,4,3)],green)
        R=.051*(1.17-.26*(i%3)/2)
        basis=(tip-base).normalized().to_track_quat("Z","Y").to_matrix()
        verts=[];faces=[]
        for k in range(16):
            turn1=k*2.4;frac=1-k/17
            for u in range(4):
                for v in range(7):
                    q=u/3;th=turn1+(v/3-1)*.84
                    b=R*frac*(.27+.54*q+.25*q**6)
                    h=R*(-.629+q*(1.126+.46*(1-frac)-.193*(v/3-1)**2)-.193*q**5*frac)
                    verts.append(tip+basis@Vector((b*cos(th),b*sin(th),h)))
                    l=len(verts)-1
                    if u*v:faces.append((l-8,l-7,l,l-1))
        o=mesh("Trandafir",verts,faces,[red,white,ruby][i%3])
        for f in o.data.polygons:f.use_smooth=True
        mod=o.modifiers.new("Petale","SOLIDIFY");mod.thickness=.0008
def goblet(x,y,z,q):
    h=.94+.112*(q%3)
    turn('Picior filigranat',(x,y,z),[(a*h,b) for a,b in [(0,.073),(.009,.079),(.017,.068),(.026,.06),(.037,.045),(.061,.022),(.096,.017),(.105,.026),(.12,.032),(.135,.026),(.14,.021),(.165,.021),(.181,.059),(.207,.079),(.282,.087),(.287,.089),(.293,.087),(.293,.082),(.277,.081),(.217,.074),(.187,.048),(.183,.016)]],brass,32)
    embossed('Ciselură',(x,y,z),[(a*h,b) for a,b in [(.181,.061),(.207,.081),(.274,.087)]],6,36)
    for a,b in [(.014,.073),(.046,.036),(.098,.021),(.142,.023),(.171,.046),(.275,.087),(.292,.086)]:
        ring('Aur',(x,y,z+a*h),b,.0035,gold,32,5)
    disc("Vin",(x,y,z+.249*h),.077,.002,ruby,32)
    for k in range(6):
        a=pi*k/3
        disc("Granat",(x+.031*cos(a),y+.031*sin(a),z+.12*h),.009,.008,ruby,8,(pi/2,0,a+pi/2))
def parchment(x,y,z,sign):
    for i in range(3):
        for k in range(3-i):
            p=(x+.019*sin(i+6*k),y+.127*(k-1+i*.5),z+.062+.11*i)
            before=set(col.objects)
            disc("Sul",p,.058,.29,paper,24,(0,pi/2,0))
            for d in (-1,1):
                slim("Spirală",[(p[0]+d*.146,p[1]+(.058-j*.00073)*cos(.38*j),p[2]+(.058-j*.00073)*sin(.38*j)) for j in range(47)],.0024,oak)
                ring("Paspoal",(p[0]+d*.038,p[1],p[2]),.061,.003,brass,24,5,(0,pi/2,0))
            disc("Panglică",p,.061,.084,ruby,24,(0,pi/2,0))
            disc("Pecete",(p[0]-.018*sign,p[1]-.041,p[2]+.044),.024,.016,red,16,(.7,0,0))
            ring("Sigiliu",(p[0]-.018*sign,p[1]-.047,p[2]+.051),.015,.002,brass,16,6,(.7,0,0))
            for piece in set(col.objects)-before:
                piece.matrix_world=Matrix.Translation((x,y,0))@Matrix.Rotation(-.787,4,'Z')@Matrix.Translation((-x,-y,0))@piece.matrix_basis
