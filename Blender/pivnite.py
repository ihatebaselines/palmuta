section("Crama")
Z=-3.2
box("Lespezi",(-8.494,-10.709,-3.309),(23.15,14.367,.214),stone)
box("Boltă",(-8.494,-10.707,-.184),(23.15,14.333,.212),dark)
wall_x(-20,-12,-3.563,Z,3.,stone)
wall_x(-10,3,-3.563,Z,3.,stone)
for x in [-20.,3.]:wall_y(-17.841,-3.568,x,Z,3.,stone)
for a,b in [(-20,-7.91),(-6.092,3)]:wall_x(a,b,-17.841,Z,3.02,stone)
wall_x(-7.93,-6.084,-17.84,-.926,.81,stone)
for y in [-7.109,-10.7,-14.365]:
    for k in range(7):
        x=-19.886+3.78*k
        for h,w,d,m in [(.15,.678,.29,flint),(1.047,.434,1.506,brick),(1.877,.6,.192,stone),(2.444,.389,1.02,flint)]:
            box("Pilas­tru",(x,y,Z+h),(w,w,d),m,.014)
        if k<6:vault(x+1.89,y,Z+1.852,1.686,.861,.211,.413)
        if k in [1,3,5]:
            box("Suport",(x,y+.294,Z+1.411),(.382,.301,.105),post)
            felinar(x,y+.311,Z+1.456)
    box("Grindă",(-8.44,y,-.379),(22.738,.297,.264),wood[1])
for k in range(4):
    panel("Scoarță",(-10.913,-6.09-k*2.721,Z+.018),2.271,2.629,carpet)
for j in range(2):
    for k in range(12):
        barrel(-19.218+1.06*j,-4.531-k*1.092,Z,1.127-.188*j)
        if j==0 and k%3!=1:barrel(-19.218,-4.531-k*1.092,Z+1.309,.815)
for x in [-14.954,-5.01,1.847]:
    for y in [-5.192,-8.742,-12.583,-16.379]:
        if x==-14.954 and y==-16.379 or x>0:continue
        # Paired oak bearers on cross-braced legs below a single horizontal barrel.
        for k in (-1,1):
            box("Talpă",(x,y+k*.412,Z+.083),(1.38,.152,.166),oak,.009)
            box("Traversă",(x,y+k*.412,Z+.474),(1.378,.174,.144),wood[1])
            for s in (-1,1):
                bar("Capră",(x+s*.571,y+k*.412,Z+.096),(x+s*.409,y+k*.412,Z+.693),.117,post)
                box("Pană",(x+s*.469,y+k*.412,Z+.617),(.301,.18,.142),oak,.009,(0,-s*.63,0))
            box("Lonjeron",(x+k*.47,y,Z+.327),(.09,1.121,.122),wood[3])
        turn('Poloboc',(x,y+.613,Z+1.141),[(0,.49),(.24,.574),(.598,.606),(.977,.559),(1.227,.491)],wood[3],32,front)
        for t in [.078,.37,.862,1.149]:
            R=.519 if t<.2 or t>1. else .599
            disc('Cerc',(x,y+.613-t,Z+1.141),R+.009,.05,iron,32,front)
        for s in [-1,1]:
            ring('Capac',(x,y+.611*s,Z+1.141),.479,.025,oak,32,6,front)
            o=disc('Fund',(x,y+.617*s,Z+1.141),.461,.02,cerneala,40,(pi/2,0,pi if s>0 else 0))
            mapped(o,lambda a,b,c:(.25+.533*a,.25+.533*b))
        disc('Robinet',(x,y+.699,Z+.921),.042,.193,brass,12,front)
        box("Țeavă",(x,y+.791,Z+.927),(.039,.039,.159),brass)
        disc("Mâner",(x,y+.746,Z+1.019),.019,.138,oak,10,(0,pi/2,0))
for x in [-17.2,-4.084,-.6]:
    for j in range(3):barrel(x+j*.92,-4.319,Z,.948)
for j in range(5):box("Scândură",(-11,-16.718+j*.316,Z+.092),(3.445,.313,.184),wood[j])
panel("Scenă",(-11,-16.213,-3.009),3.085,1.471,carpet)
for k in [-1,1]:
    spindle(-11+1.757*k,-16.065,Z,2.86)
    felinar(-11+1.757*k,-15.86,-1.747)
    for j in range(6):box("Cortină",(-11+k*(1.135+j*.111),-17.505-.071*(j%2),-1.715),(.151,.167,2.701),ruby if j%2 else plum,.051)
box("Fundal",(-11,-17.647,-1.638),(2.38,.056,2.254),teal)
roata(-11,-17.534,-1.204,.414,pi)
plaque(-11,-17.317,-.541,"LĂUTARII",2.69,pi,.194)
for k in range(3):box("Poliță",(-15,-17.418,-2.841+.657*k),(2.302,.569,.089),wood[2])
for j in [-1,1]:box("Stâlp",(-15+1.08*j,-17.444,-1.838),(.143,.618,2.698),wood[3])
plaque(-15,-17.307,-.521,"REZERVĂ",2.18,pi,.188)
# A second arcade for the oak press and banquet tables
for k in range(3):
    y=-6.082-k*4.211
    x=-2.482
    disc("Masă",(x,y,Z+.739),.916,.143,wood[2],16)
    barrel(x,y,Z,.593)
    panel("Mileu",(x,y,Z+.817),1.281,.84,carpet)
    for j in [-1,1]:
        if j==1 and k==0:mug(x+.488*j,y,Z+.821)
        elif j<0 and k==1:bottle(x-.45,y,Z+.821,green,.331)
        else:jug(x+.488*j,y,Z+.821,[teal,kiln,clay][k],.98-k*.08)
        barrel(x,y+1.241*j,Z,.422)
    candle(x,y,Z+.821,.229)
artwork(9,-2.319,-17.671,-1.86,1.865,pi)
for xx in [-17.5,-11,-7.023,-1.394,1.591]:
    for y in [-6,-11.407,-16.111]:light("Torță",(xx,y,-1.183),'ffbd7d',102,.47)
# Rest room behind a forged door
section("Spalator")
box("Coridor",(-11,-2.458,-3.31),(2.289,2.477,.22),stone)
box("Acoperiș",(-11,-2.459,-.225),(2.299,2.413,.31),post)
wall_x(-12.066,-9.769,-1.351,Z,3.028,stone)
box("Baie",(-14,-2.447,-3.278),(4.044,2.295,.156),stone)
box("Tavan",(-14,-2.44,-.204),(4.119,2.294,.211),dark)
wall_x(-16,-11.999,-3.55,Z,3.,wall)
wall_x(-16,-13.7,-1.344,Z,3.,wall)
wall_x(-12.426,-11.999,-1.344,Z,3.,wall)
wall_y(-3.59,-1.318,-16,Z,3.,stone)
for a,b in [(-3.55,-3.063),(-1.859,-1.321)]:wall_y(a,b,-12,Z,3.,stone)
console(-14.087,-2.46,Z,1.399,True)
tiling((-14.804,-1.45,Z+.99),2.18,1.98,0,9,8)
tiling((-14,-3.445,Z+.621),3.79,1.244,pi,15,5)
box("Cornișă",(-14.804,-1.445,Z+1.995),(2.18,.076,.056),wood[1])
box("Boiserie",(-14,-3.421,Z+1.28),(3.799,.081,.079),dark)
cloth(-13.1,-3.343,Z+1.18,.562,.619,pi)
section("Baie")
pivots["Baie"]=(-12,-3.072,Z)
for j in range(9):box("Stejar",(-12,-3.005+.134*j,-1.993),(.101,.133,2.414),wood[(j*3+1)%5],.006)
for s in (-1,1):
    for h in [-2.808,-1.184]:
        box("Feronerie",(-12+s*.067,-2.478,h),(.039,1.155,.076),iron,.009)
        for i in range(6):disc("Nit",(-12+s*.091,-2.921+i*.182,h),.017,.021,bronze,10,(0,pi/2,0))
        for t in (-1,1):
            slim("Volută",[(-12+s*.089,-2.946+u,h+d*t) for u,d in [(0,0),(.137,.012),(.203,.089),(.169,.146),(.122,.118),(.143,.094)]],.018,iron)
        box("Balama",(-12+s*.076,-3.006,h),(.062,.066,.224),iron,.013)
    disc("Rozetă",(-12+s*.077,-2.075,-1.968),.099,.039,iron,12,(0,pi/2,0))
    disc("Piron",(-12+s*.12,-2.075,-1.953),.037,.091,bronze,12,(0,pi/2,0))
    ring("Clanță",(-12+s*.146,-2.075,-2.041),.095,.015,brass,32,8,(0,pi/2,0))
section("CramaMare")
section("Dop")
pivots["Dop"]=(-7.875,-17.782,Z)
box('Spate',(-7,-17.801,-2.055),(1.764,.148,2.288),stone)
disc('Butoi',(-7,-17.672,-1.991),.838,.22,wood[2],24,front)
for u in [.72,.829]:ring('Cerc',(-7,-17.541,-1.991),u,.036,iron,32,6,front)
for k in range(24):
    a=pi*k/12
    disc("Țintă",(-7+.766*cos(a),-17.523,-1.991+.766*sin(a)),.017,.027,brass,12,front)
disc("Bucșă",(-7,-17.512,-1.991),.116,.121,iron,32,front)
section("RoataZavor")
pivots["RoataZavor"]=(-7,-17.44,-1.991)
roata(-7,-17.44,-1.991,.49,pi)
disc("Manivelă",(-6.535,-17.364,-1.991),.023,.18,brass,16,front)
turn("Mâner",(-6.535,-17.279,-1.991),[(0,.033),(.009,.042),(.062,.04),(.106,.022),(.116,.032)],wood[2],16,front)
ring("Pinten",(-6.535,-17.324,-1.991),.041,.006,brass,24,6,front)
section("Tezaur")
def room_shell(x,y,z,w,d,m):
    box('Podea',(x,y,z-.061),(w,d,.125),wood[3] if z>0 else stone)
    box('Tavan',(x,y,z+2.807),(w,d,.143),dark)
    for a in [-1,1]:
        box('Zid',(x+a*w*.5,y,z+1.406),(.158,d,2.833),m)
        for h in [.196,1.099,2.668]:box('Lemn',(x+a*(w*.5-.088),y,z+h),(.074,d,.128),wood[1])
    for j in range(6):box("Grindă",(x,y+d*(j/6-.42),z+2.634),(w,.158,.18),post)
room_shell(-7,-19.813,Z,4,3.951,stone)
box("Zid",(-7,-21.78,-1.84),(4,.182,2.85),brick)
box('Masă',(-7,-21.206,-2.681),(2.085,.784,1.052),post)
for i in range(3):
    jewel=[brass,gold,spirit][i]
    disc('Fișic',(-7.317+i*.296,-21.14,-2.034),.121,.248,jewel)
    for j in range(6):ring('Ban',(-7.317+i*.296,-21.14,-2.134+j*.041),.116,.012,oak,16,5)
for s in [-1,1]:
    candle(-7+s*.814,-21.156,-2.144,.315)
    barrel(-7+s*1.467,-20.47,Z,1.266)
roata(-7,-21.59,-1.435,.534,pi)
section("Arhiva")
pivots["Arhiva"]=(-11.826,12.483,3.6)
box("Ascunzătoare",(-11,12.471,4.977),(1.676,.161,2.752),wood[1])
roata(-11,12.326,5.04,.533)
disc('Ochi',(-11,12.258,5.04),.101,.051,spirit,20,front)
disc('Pupilă',(-11,12.224,5.04),.046,.043,black,14,front)
for s in [-1,1]:
    box("Cant",(-11+s*.69,12.343,5.023),(.058,.093,2.073),brass)
    box("Cant",(-11,12.343,5.023+1.014*s),(1.43,.093,.058),brass)
section("Registru")
room_shell(-11,14.315,3.6,4,3.748,teal)
box("Fund",(-11,16.187,4.99),(4,.18,2.791),post)
box("Birou",(-11,15.438,4.009),(2.918,.958,.809),wood[2],.04)
for s in [-1,1]:
    candle(-11+s*1.235,15.28,4.416,.293)
    box("File",(-11+s*.157,15.231,4.456),(.301,.391,.089),paper,.012,(0,-.074*s,0))
for j in range(3):
    box("Raft",(-11,15.934,4.582+j*.507),(3.68,.321,.047),dark)
    for k in range(25):
        a=r.uniform(.287,.44)
        box('Hrisov',(-12.687+.14*k,15.933,4.604+j*.507+a/2),(.129,.256,a),r.choice([ruby,teal,wood[4],post,green]),.008)
        box('Titlu',(-12.687+.14*k,15.802,4.704+j*.507),(.11,.014,.026),gold)

for group in ["Arhiva","Registru"]:
    offset=Vector((.5,5.37,0))
    for ob in cols[group].objects:ob.location+=offset
    if group in pivots:pivots[group]=Vector(pivots[group])+offset

section("Fierarie")
# Case, dial and four separately pivoted rigid clock parts.
x=-11.921;y=-7.109;z=-1.56
pivots["Fierarie"]=(x,y,z)
box("Consolă",(x-.137,y,z),(.311,.442,1.05),post,.019)
box("Montant",(x-.086,y,z),(.194,.51,1.527),oak,.021)
box('Regulator',(x,y,z),(.194,.604,1.36),dark,.018)
box('Interior',(x+.097,y,z-.291),(.02,.412,.652),teal,.01)
for s in [-1,1]:
    turn('Coloană',(x+.126,y+s*.251,z),[(-.596,.043),(-.54,.052),(-.49,.029),(.497,.031),(.538,.049),(.59,.045)],wood[1],14)
    for t in [-.5,.51]:ring("Guler",(x+.126,y+s*.251,z+t),.039,.006,brass,16,5)
    for k in range(3):box('Cornișă',(x+.051,y,z+s*(.593+.051*k)),(.272+.016*k,.648+.047*k,.057),brass if k==1 else wood[1],.012)
rot=(0,pi/2,0)
for k,m in enumerate([brass,paper]):disc('Cadran',(x+.121+.024*k,y,z+.23),.248-k*.02,.042,m,48,rot)
ring("Gradație",(x+.17,y,z+.23),.207,.002,black,48,4,rot)
for i in range(60):
    a=pi*i/30
    box("Minut",(x+.172,y+.216*sin(a),z+.23+.216*cos(a)),(.005,.004,.014 if i%5==0 else .007),iron,0,(-a,0,0))
for i,nr in enumerate(["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"]):
    a=pi*i/6
    text("Ora",nr,(x+.175,y+.172*sin(a),z+.23+.172*cos(a)),.044,black,(pi/2,0,pi/2))
# Axle and collars remain on the face. The hands point to twelve in bind pose.
disc('Ax',(x+.197,y,z+.23),.009,.069,iron,16,rot)
disc('Buton',(x+.224,y,z+.23),.015,.009,brass,24,rot)
disc("Rubin",(x+.231,y,z+.23),.008,.005,ruby,18,rot)
for hand,dx,length,half in [("Orar",.184,.122,.009),("Minutar",.196,.178,.006),("Secundar",.208,.197,.002)]:
    section(hand)
    xx=x+dx;zz=z+.23
    pivots[hand]=(xx,y,zz)
    metal_hand=red if hand=="Secundar" else iron
    pts=[(-half*.59,-.029),(-half*1.12,0),(-half*.47,.035),(-half*.87,length*.61),(-half*1.29,length*.728),(0,length)]
    pts+= [(-u,v) for u,v in reversed(pts[:-1])]
    n=len(pts)
    vtx=[(xx+dep,y+u,zz+v) for dep in (-.0022,.0022) for u,v in pts]
    faces=[tuple(range(n)),tuple(reversed(range(n,n*2)))]
    for j in range(n):
        k=(j+1)%n;faces.append((j,j+n,k+n,k))
    mesh(hand,vtx,faces,metal_hand,bevel=.0005)
    ring("Contragreutate",(xx,y,zz-.034),.008,.002,metal_hand,16,6,rot)
    if hand!="Secundar":disc("Încrustație",(xx+.003,y,zz+length*.72),half*.55,.0017,brass,12,rot)
section('Pendul')
pivots['Pendul']=(x+.151,y,z+.02)
disc('Lentilă',(x+.151,y,z-.405),.095,.055,brass,40,rot)
for d in [.063,.082]:ring('Gravură',(x+.182,y,z-.405),d,.003,gold,36,6,rot)
box('Tijă',(x+.151,y,z-.18),(.028,.018,.411),brass,.003)
for t in [-.04,-.29,-.518]:disc("Guler",(x+.151,y,z+t),.022,.025,bronze,14)
for i in range(12):
    a=i*pi/6
    disc("Țintă",(x+.183,y+.073*cos(a),z-.405+.073*sin(a)),.004,.005,bronze,8,rot)
disc("Buton",(x+.187,y,z-.405),.037,.022,bronze,24,rot)
section("Fierarie")
for k in [-1,1]:
    box("Latură",(x+.048,y+k*.233,z-.28),(.191,.048,.686),wood[3],.005)
    slim("Coroană",[(x+.156,y+k*u,z+h) for u,h in [(.31,.709),(.241,.712),(.149,.734),(.058,.793),(0,.797)]],.032,wood[2])
    for h in [.352,.482]:ring("Încadrare",(x+.161,y+k*.233,z+h),.033,.006,brass,16,5,rot)
inlay("Pediment",(x+.193,y,z+.59),.355,.138,pi/2)

# Green eye and red ring on separate pedestals.
for i,(x,y,z) in enumerate([(-7.474,-8.818,-3.2),(11.135,13.417,3.6)]):
    section("SocluOchi" if not i else "SocluInel")
    turn("Postament",(x,y,z),[(0,.261),(.106,.262),(.239,.114),(.54,.165),(.81,.106),(.914,.301),(.973,.302)],wood[1],12)
    disc("Margine",(x,y,z+.967),.311,.018,brass,16)
section("Nicovala")
# Blacksmith's hammer, resting on the forge block on the left of the cellar stage.
x=-12.94;y=-13.22
barrel(x,y,-3.2,.807)
turn("Baros",(x-.22,y,-2.16),[(0,.093),(.011,.112),(.045,.112),(.066,.084),(.148,.112),(.29,.112),(.36,.085),(.409,.045),(.427,.044)],iron,8,(0,pi/2,0))
for off in [-.158,.085]:ring("Inel",(x+off,y,-2.16),.1,.009,brass,8,6,(0,pi/2,0))
turn("Mâner",(x,y,-2.16),[(0,.051),(.193,.04),(.24,.032),(.51,.037),(.543,.049),(.59,.037)],wood[2],14)
for i in range(12):ring("Piele",(x,y,-1.89+.021*i),.034,.009,ruby if i%4 else brass,14,5,(.108,0,0))
disc('Guler',(x,y,-1.579),.047,.042,brass,10)



# Repoussé metal, cloisonné eyes and cut stones on all seven relics
section("Odoare")
emerald=mat("Malachit","089989",.39,.12,.43)
blood=mat("Granat","a90a23",.3,.12,.76)
ink=mat("Obsidian","09031b",.45,.09)
glint=mat("Scânteie","d5fff3",.16,.19,2.1)
def cab(x,y,z,R,m):
    return turn('Piatra',(x,y,z),[(-R*.5,R*.29),(0,R),(R*.34,R*.88),(R*.66,R*.53)],m,8,front)
for j,(x,y,z) in enumerate([(-7.474,-8.818,-3.2),(11.135,13.417,3.6)]):
    section("SocluOchi" if not j else "SocluInel")
    # engraved acanthus mounts
    for a,h in [(.21,.138),(.495,.173),(.745,.136),(.911,.309)]:
        ring('Aur',(x,y,z+a),h,.009,gold,32)
    for k in range(12):
        a=k*pi/6
        pipe("Aripă",[(x+rad*cos(a),y+rad*sin(a),z+h) for rad,h in [(.209,.149),(.131,.291),(.172,.523),(.137,.729),(.286,.916)]],.008,brass)
    for d in [-1,1]:
        pipe('Corn',( (x+.27*d,y-.02,z+.988),(x+.141*d,y-.033,z+1.037),(x+.221*d,y-.01,z+1.207)),.018,brass)
    if j==0:eye(x,y,z+1.195)
    else:inel_faur(x,y,z+1.195)
section("Odoare")
for i in range(12):
    a=pi*i/6
    for h,rad in [(.052,.13),(.359,.135)]:
        disc("Granat",(-3.865+rad*cos(a),13.46+rad*sin(a),4.484+h),.013,.026,blood,8)
    pipe('Fir',[(-6.865+b*cos(a),13.46+b*sin(a),4.481+h) for h,b in [(.01,.17),(.134,.197),(.245,.168),(.329,.091)]],.004,brass)
for h,rad in [(.095,.059),(.148,.048),(.224,.073),(.318,.115),(.409,.146)]:
    ring("Smalț",(-3.865,13.46,4.484+h),rad,.009,emerald)
for j in range(9):disc('Galbeni',(-6.865+.071*cos(j*2.39),13.46+.083*sin(j*2.39),4.898+j*.004),.046,.012,gold,14)
for s in [-1,1]:
    pipe('Șnur',[(-6.865,13.46,4.81),(-6.725,13.46+s*.103,4.815),(-6.795,13.46+s*.149,4.723),(-6.757,13.46+s*.08,4.55)],.008,gold)
embossed('Gravură',(-12.993,-13.22,-2.16),[(0,.114),(.123,.114)],4,24,(0,pi/2,0))
cab(-12.94,-13.333,-2.16,.048,blood)