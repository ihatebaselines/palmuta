# Reusable carpentry, brasswork and ceramics
pivots={}
def vault(x,y,z,R,H,wide,depth):
    for i in range(19):
        pts=[]
        for yy in [y-depth/2,y+depth/2]:
            for a,q in [(i+.02,0),(i+.98,0),(i+.98,1),(i+.02,1)]:
                u=a*pi/19
                pts.append((x+(R+q*wide)*cos(u),yy,z+(H+q*wide)*sin(u)))
        mesh("Bolțar",pts,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],brick if i%4 else clay,bevel=.007)
def barrel(x,y,z,s=1):
    b=turn('Butoi',(x,y,z),[(0,.354),(.15,.385),(.568,.436),(.978,.392),(1.146,.354)],wood[2],16)
    b.scale=(s,s,s)
    for a,b in [(.096,.38),(.37,.42),(.81,.422),(1.027,.387)]:disc('Cerc',(x,y,z+a*s),b*s,.041*s,iron,16)
    for k in range(16):
        a=k*pi/8
        pts=[(x+b*s*cos(a),y+b*s*sin(a),z+u*s) for u,b in [(0,.354),(.15,.385),(.568,.436),(.978,.392),(1.146,.354)]]
        for a1,b1 in zip(pts,pts[1:]):bar('Doagă',a1,b1,.006*s,dark,k=0)
    ring("Capac",(x,y,z+1.147*s),.33*s,.017*s,wood[1],32,5)
def ledge(x,y,z,w,txt,side=1):
    box('Tăbliță',(x,y,z),(w,.074,.294),teal,.021)
    text('Nume',txt,(x,y-.044*side,z),.139,paper,(pi/2,0,0 if side>0 else pi))
    for k in [-1,1]:box('Galon',(x,y-.041*side,z+k*.124),(w-.041,.015,.014),brass)
carpet=image_mat("Referinte/Distributie/05-Scoarta.png")
for lk in list(carpet.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].links):carpet.node_tree.links.remove(lk)
nightpane=mat("Furtună","18354f",.37,.19,.36)
honey=mat("Fereastră","cd5511",.1,.3,1.34)
kiln=mat("Cahle","134239",.08,.245)
plum=mat("Draperie","551328",.1,.74)
matfire=mat('Flacără de fag','f03705',glow=2.8)
satin=mat("Perdea","e4b98e",.02,.92)
cloth=mat("Țesătură","b78d6a")
def tapestry(x,y,z,w,h,ang=0):
    panel('Pomul vieții',(x,y,z),w,h,carpet,(pi/2,0,ang))
    for j in range(31):
        u=(j/30-.5)*w
        disc('Ciucure',(x+u*cos(ang),y+u*sin(ang),z-h/2-.033),.009,.083,paper,6)
def spindle(x,y,h,H=3.48):
    box("Stâlp",(x,y,h+H/2),(.197,.197,H),post,.015)
    for dz,m,w,t in [(.09,stone,.34,.18),(.255,dark,.274,.14),(.369,oak,.293,.059),(.997,iron,.221,.053),(1.149,oak,.245,.05),(H-.409,oak,.243,.088),(H-.306,post,.314,.115),(H-.18,wood[2],.382,.152)]:
        box("Guler",(x,y,h+dz),(w,w,t),m,.01)
    for k in range(4):pattern('Dinte',x,y-.109,h+1.398+k*.381,.148,.327,brass if k%2 else oak)
    for q in [-1,1]:
        bar("Contrafișă",(x,y,h+H-.912),(x+.82*q,y,h+H-.09),.125,wood[2])
        for i in range(5):box("Pană",(x+q*(i+1)*.117,y,h+H-.135-(5-i)*.063),(.126,.109,.126*(5-i)),post)
def garland(x,y,z,num):
    for k in range(num):
        xx=x+k*.097
        a=r.uniform(-.16,.16)
        hh=r.uniform(.195,.32)
        turn('Știulete',(xx,y,z-hh),[(0,.009),(.032,.026),(hh*.57,.044),(hh*.873,.036),(hh,.01)],gold if k%2 else oak,9,(a,a,.23))
        for j in [-1,1]:
            bar('Pănușă',(xx,y,z-.03),(xx+j*.035,y-.016,z+.131+r.random()*.05),.024,wood[3])
def panes(x,y,z,w,h,ang=0,lightmat=nightpane):
    def pp(dx,d,z1):return (x+dx*cos(ang)-d*sin(ang),y+dx*sin(ang)+d*cos(ang),z+z1)
    def frame(dx,d,z1,W,L,H,m):box("Ramă",pp(dx,d,z1),(W,L,H),m,.006,(0,0,ang))
    if lightmat:panel("Perspectivă",pp(0,0,0),w,h,lightmat,(pi/2,0,ang))
    for k in [-1,0,1]:
        frame(k*w*.49,-.047,0,.086,.093,h+.08,dark)
        frame(k*w*.49,-.104,0,.031,.023,h,wood[2])
        frame(0,-.051,h*(.236 if k==0 else .5*k),w,.088,.067,wood[2])
    if not lightmat:
        frame(0,-.055,-h*.185,w,.071,.032,oak)
    for q in (-1,1):
        frame(q*w*.246,-.029,0,.026,.043,h,oak)
        frame(0,-.108,q*h*.524,w+.222,.231,.081,oak)
        for t in (-1,1):
            frame(q*w*.429,-.108,t*h*.406,.148,.014,.026,iron)
            frame(q*w*.468,-.112,t*h*.406,.024,.021,.081,brass)
        if lightmat in [None,honey]:continue
        frame(0,-.119,q*(h*.524+.046),w+.18,.182,.036,wood[2])
        frame(q*.049,-.131,-.073,.022,.021,.154,brass)
        for h1 in [-.15,.004]:
            frame(q*.049,-.108,h1,.039,.046,.026,bronze)
        # One continuous drape per side, drawn in towards the tie.
        v=[];f=[]
        for j,(height,width) in enumerate([(-.516,.19),(-.46,.171),(-.17,.071),(-.09,.115),(.17,.171),(.479,.212),(.53,.218)]):
            for i in range(21):
                u=i/20
                v.append(pp(q*w*(.56-u*width),-.168+(.014 if j==2 else .033)*cos(u*8*pi),height*h+.012*cos(u*8*pi)))
                if i*j:
                    a=len(v)-1
                    face=(a-22,a-21,a,a-1)
                    f.append(face if q<0 else face[::-1])
        o=mesh("Catifea strânsă",v,f,plum if lightmat==nightpane else ruby)
        for face in o.data.polygons:face.use_smooth=True
        frame(q*w*.525,-.202,-.17*h,w*.101,.049,.043,brass)
        pipe("Tiv",[pp(q*w*(.56-.19*i/20),-.171+.033*cos(i*.4*pi),-.483*h+.012*cos(i*.4*pi)) for i in range(21)],.004,brass)
        turn("Ciucure",pp(q*w*.482,-.218,-.17*h),[(-.149,.021),(-.092,.007),(-.077,.014),(-.069,.004),(0,.004)],gold,9)
    frame(0,-.062,h*.552,w*1.22,.151,.068,dark)

def wagonlight(x,y,z,R):
    for rad,m in [(R,iron),(R-.03,brass),(R*.34,iron)]:ring("Obadă",(x,y,z),rad,.024,m,40,6)
    for j in range(10):
        a=j*pi/5
        xx=x+R*cos(a);yy=y+R*sin(a)
        if not j%2:
            bar('Spiță',(x,y,z),(xx,yy,z),.021,iron)
            bar('Lanț',(xx,yy,z),(x,y,z+.729),.016,iron)
        disc("Fier",(xx,yy,z),.065,.033,iron,14)
        candle(xx,yy,z+.022,.096+.068*(j%2))
    bar("Tijă",(x,y,z),(x,y,6.884),.02,iron)
    light('Ceară',(x,y,z-.09),'ffaf5a',73,.55)
def dais(x,y):
    # Narrow farmhouse trestle table and bench
    for s in [-1,1]:
        for q in [-1,1]:
            turn('Picior',(x+q*.409,y+s*.655,0),[(0,.066),(.076,.068),(.173,.041),(.358,.065),(.46,.058),(.528,.035),(.712,.071)],wood[1],10)
        box("Îmbinare",(x,y+s*.655,.237),(.912,.081,.099),post)
    box("Traversă",(x,y,.246),(.104,1.405,.122),oak)
    for k in range(5):box("Blat",(x+(k-2)*.213,y,.727),(.212,1.694,.088),wood[k],.011)
    panel("Ștergar",(x,y,.779),1.029,.857,carpet)
    for q in [-1,1]:
        if (q<0)==(x<0) or y< -1.32:
            xx=x+q*.72
            for s in [-1,1]:
                box("Laviță",(xx,y+s*.606,.229),(.252,.077,.45),dark)
                box("Stâlp",(xx+q*.137,y+s*.623,.55),(.072,.067,1.077),post)
            box("Spătar",(xx+q*.148,y,.889),(.065,1.29,.214),wood[2],.013)
            box("Laviță",(xx,y,.421),(.366,1.522,.079),oak,.009)
            box("Perină",(xx,y,.472),(.318,1.489,.069),ruby,.026)
    style=0 if x<0 else (1 if x<4 else (2 if y>0 else 3))
    if style==2:
        mug(x-.188,y-.359,.783)
        mug(x+.114,y-.288,.783)
    else:jug(x,y-.438,.782,[green,blue,clay,kiln][style])
    candle(x-.22 if style==3 else x,y+.425,.783,.116+style*.037)
    for k in [-1,1]:
        if style==3 and k>0:bottle(x+.19,y,.783,ruby,.315)
        else:
            blid(x+.173*k,y,.783,k>0)
    if style==1:
        for i in range(3):disc("Jeton",(x+.253,y+.19+i*.04,.788),.019,.009,brass,14)
def felinar(x,y,z):
    turn("Talpă",(x,y,z),[(0,.081),(.012,.104),(.034,.091),(.049,.065),(.057,.082)],iron,16)
    turn("Glob",(x,y,z),[(.055,.052),(.077,.071),(.118,.075),(.184,.057),(.22,.047)],amber,16)
    turn("Coif",(x,y,z),[(.215,.065),(.224,.093),(.235,.089),(.248,.062),(.268,.047),(.284,.047),(.296,.023)],iron,16)
    for h,size in [(.046,.079),(.231,.091),(.27,.047)]:ring("Buză",(x,y,z+h),size,.005,brass,20,5)
    for j in range(4):
        a=j*pi/2+.63
        pipe("Cușcă",[(x+d*cos(a),y+d*sin(a),z+h) for d,h in [(.081,.036),(.097,.084),(.094,.185),(.068,.231)]],.006,brass)
    for s in (-1,1):
        a=pipe("Ocrotitoare",[(x+.079*cos(i*pi/16),y-.079*sin(i*pi/16),z+.138+s*(i/16-.5)*.167) for i in range(17)],.003,iron)
        a.data.resolution_u=1
    for i in range(12):
        a=i*pi/6
        disc("Aerisire",(x+.047*cos(a),y+.047*sin(a),z+.275),.007,.005,bronze,8,(pi/2,0,a+pi/2),0)
    ring('Inel',(x,y,z+.331),.044,.006,brass,18,5,front)
amber=mat("Mi­ere de albine","f6a449",.09,.31,1.15)

section('Cheia')
pivots['Cheia']=(.675,1.891,1.463)
x=.675;yy=1.891;z=1.486
for R in [.071,.092]:ring('Coroană',(x,yy,z),R,.008,brass,36,6,front)
for j in range(8):
    a=j*pi/4
    ring('Floare',(x+.073*cos(a),yy-.009,z+.073*sin(a)),.018,.004,gold,14,5,front)
turn('Cheie',(x,yy,z-.317),[(0,.012),(.008,.015),(.021,.012),(.026,.016),(.034,.009),(.201,.009),(.204,.017),(.216,.015),(.22,.025),(.237,.018)],gold,16)
for j in range(3):box('Dinte',(x+.019,yy,z-.278+j*.023),(.071 if j!=1 else .043,.018,.016),gold)
for a in [-1,1]:
    ring("Trifoi",(x+.037*a,yy,z),.034,.006,gold,20,6,front)
    ring("Gât",(x,yy,z-.153+a*.038),.014,.003,brass,14,5)
    bar("Dantură",(x+.049,yy,z-.29),(x+.049,yy,z-.274),.013,brass)
ring("Trifoi",(x,yy,z+.043),.029,.006,brass,20,6,front)
disc("Granat",(x,yy-.005,z),.019,.024,ruby,10,front)
for s in [-1,1]:pipe('Șnur',[(x+.071,yy,z+.043),(x+.128,yy,z),(x+.081,yy,z-.08),(x+.144,yy,z-.164+s*.012)],.009,red if s==1 else paper)

for sign in [-1,1]:
    def at_key(u,v):return (x+sign*(.063+u+.281*v),yy-.009,z-.061-v+.281*u)
    for q in [-1,1]:
        ring("Trifoi",at_key(.019*q,.045),.024,.005,brass,18,5,front)
    ring("Verigă",at_key(0,.009),.021,.005,gold,16,5,front)
    bar("Tija",at_key(0,.064),at_key(0,.219),.014,brass,.014)
    for k in (.081,.096,.212):disc("Guler",at_key(0,k),.014,.009,gold,12,(0,-sign*.274,0))
    for k in (.173,.196):bar("Dinte",at_key(0,k),at_key(.039,k),.01,gold)
section("Vatra")
x=-5.407
box('Vatră',(x,2.951,.161),(1.824,1.461,.32),stone,.027)
box('Jar',(x,3.318,1.133),(1.74,.17,1.775),black)
for s in [-1,1]:
    box("Picior",(x+s*.768,2.864,.843),(.325,.978,1.157),stone,.031)
    for j in range(5):
        box("Cărămidă",(x+s*.748,2.362,.387+.192*j),(.313,.218,.173),brick if j%2 else clay)
vault(x,2.607,1.213,.606,.406,.281,.671)
box('Glaf',(x,2.802,1.903),(1.914,1.14,.136),oak,.021)
box('Horn',(x,2.931,2.627),(1.36,.986,1.413),wall,.038)
for j in range(4):
    for k in range(5):
        xx=x+.263*(k-2)
        box("Cahlă",(xx,2.419,2.119+j*.259),(.258,.078,.254),kiln,.009)
        cahle(xx,2.378,2.119+j*.259,(j+k)%3==1)
for k in [-1,1]:
    jug(x+k*.717,2.322,1.979,clay)
    bar("Fier",(x+k*.541,2.616,.305),(x,2.622,1.549),.027,iron)
    box("Buștean",(x+k*.106,2.806,.398),(.99,.165,.153),dark,.018,(0,.184,k*.47))
turn("Ceaun",(x,2.61,.881),[(0,.144),(.062,.234),(.277,.298),(.326,.283),(.333,.26),(.104,.21)],iron)
ring("Toartă",(x,2.62,1.187),.279,.019,iron,22,6,front,pi)
for j in range(31):
    disc("Jar",(x+r.uniform(-.476,.476),r.uniform(2.498,3.024),.351),r.uniform(.021,.071),.048,matfire if j%3 else iron,8)
light("Fag",(x,2.31,.88),'fb6625',97,.38)