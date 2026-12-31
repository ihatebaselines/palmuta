section('Bolta')
# Public washroom, shower and wc in the annex behind the mirror.
box("Podea",(-14,-.143,Z-.086),(4.,2.55,.17),stone)
box("Tavan",(-14,-.147,-.228),(4.,2.552,.177),wood[1])
for a in [-16,-12]:wall_y(-1.35,1.084,a,Z,3.,wall)
wall_x(-16,-12,1.07,Z,3.,wall)
toilet(-12.79,.477,Z)
tub(-15.251,-.094,Z,copper)
felinar(-14.97,.816,-1.574)
cloth(-14.095,.736,Z+1.052,.699,.641)
panes(-14.06,.916,Z+1.864,1.27,1.238)
bar("Consolă",(-14.97,.816,-1.207),(-14.97,.816,-.27),.013,iron)
tiling((-14,.97,Z+.643),3.819,1.286,0,15,5)
tiling((-15.898,-.124,Z+.9),2.18,1.8,pi/2,9,7)
box("Cornișă",(-14,.94,Z+1.316),(3.82,.08,.063),wood[1])
panel("Țol",(-14.043,-.19,Z+.009),1.107,1.595,carpet)
# A knotted, gathered bin liner. The separate group only appears after Nicu's defeat.
section("GunoiNicu")
pivots['GunoiNicu']=(0,0,0)
liner=mat("Polietilenă","242939",.12,.32)
ties=mat("Șnur rubiniu","b63223",.17,.36)
def bin_bag():
    n=56
    v=[];f=[]
    for i,(h,w) in enumerate([(0,.114),(.009,.17),(.046,.195),(.116,.207),(.217,.193),(.293,.172),(.354,.133),(.414,.079),(.437,.035),(.461,.03),(.51,.058),(.538,.072),(.523,.032),(.473,.002)]):
        for j in range(n):
            t=2*pi*j/n
            a=t-.54*h
            size=w*(1+.085*sin(3*t+h*10)+.041*sin(5*t-i*.137)+(.047+.21*h)*cos(14*t+.41*i)+.047*cos(23*t+h))
            v.append((size*cos(a)+.082*h,size*sin(a)*.89,h+(.019*sin(5*t)+.014*sin(3*t))*(.56 if i in range(2,8) else 1. if i>9 else 0)))
            if i:
                a=(i-1)*n+j;b=(i-1)*n+(j+1)%n
                f.append((a,b,b+n,a+n))
    o=mesh("Sac mototolit",v,f,liner)
    for q in o.data.polygons:q.use_smooth=True
    for i in [0,1]:ring("Nod",(.036,0,.446+i*.009),.041,.006,ties,24)
    for s in [-1,1]:
        pipe("Toartă",[(.062,0,.45),(.118,s*.058,.492),(.09,s*.086,.445),(.065,0,.45),(.133,s*.076,.38)],.006,ties)
bin_bag()
section("Teasc")
# A grape press on a stone plinth
x=1.523;y=-8.543
disc("Piatra teascului",(x,y,Z+.155),.957,.297,stone,20)
for a in [-1,1]:
    box("Stâlp",(x,y+a*.874,Z+1.123),(.213,.193,2.243),post)
    for h in [.343,1.851,2.172]:box("Fier",(x,y+a*.874,Z+h),(.233,.22,.077),iron)
for k in range(22):
    a=pi*k/11
    box("Doagă",(x+.61*cos(a),y+.61*sin(a),Z+.759),(.088,.154,.889),wood[k%3],.009,(0,0,a))
for h in [.46,1.039]:ring("Fier",(x,y,Z+h),.673,.034,iron)
box("Presă",(x,y,Z+2.139),(.261,2.092,.279),wood[3])
disc("Capac",(x,y,Z+1.264),.638,.114,oak)
disc("Șurub",(x,y,Z+1.886),.097,1.239,iron,14)
for k in range(12):ring("Filet",(x,y,Z+1.36+k*.052),.099,.02,brass,18,6)
bar("Braț",(x-.894,y-.174,Z+1.843),(x+.82,y+.164,Z+1.843),.071,oak)
# A pair of rounded copper stills and their coil coolers
for j,y in enumerate([-5.153,-12.081]):
    x=1.607
    disc("Soclu",(x,y,Z+.305),.79,.61,stone,36)
    for course in range(3):
        for i in range(24):
            a=pi*(i+.5*(course%2))/12
            if abs(a-pi)<.35:continue
            box("Cărămidă arsă",(x+.763*cos(a),y+.763*sin(a),Z+.102+course*.201),(.117,.194,.193),clay if (i+course)%5 else brick,.009,(0,0,a))
    for h in (.061,.588):ring('Margine vatră',(x,y,Z+h),.809,.021,iron,48,6)
    for sign in (-1,1):
        for j in range(3):disc("Nit pe ușă",(x-.862,y+.258*sign,Z+.166+j*.148),.013,.018,brass,10,(0,pi/2,0))
        box("Zăvor",(x-.854,y+sign*.268,Z+.319),(.032,.025,.386),aged,.004)
    box("Cenușar",(x-.822,y,Z+.086),(.202,.647,.049),iron,.009)
    box("Prag",(x-.821,y,Z+.543),(.193,.641,.04),iron,.008)
    box("Gură",(x-.771,y,Z+.319),(.152,.592,.394),iron,.037)
    for q in range(5):box("Jar",(x-.86,y+(q-2)*.094,Z+.319),(.023,.037,.264),matfire)
    turn("Cazan",(x,y,Z+.577),[(0,.62),(.142,.732),(.757,.739),(.876,.753),(.958,.681),(1.149,.393),(1.263,.243),(1.412,.214),(1.523,.291),(1.69,.294),(1.833,.097)],copper,36)
    for h,d in [(.576,.623),(.811,.743),(1.344,.744),(1.463,.748),(1.926,.222),(2.064,.286)]:ring("Guler",(x,y,Z+h),d,.032,brass)
    for q in range(18):
        a=q*pi/9
        disc("Nit",(x+.75*cos(a),y+.75*sin(a),Z+1.412),.028,.051,gold,10)
    pipe('Gât',[(x,y,Z+2.415),(x,y,Z+2.592),(x,y-.414,Z+2.654),(x,y-1.42,Z+2.387),(x,y-1.659,Z+2.048)],.066,copper)
    for a in range(2):disc("Manometru",(x-.759-.024*a,y,Z+1.165),.132-.03*a,.061,brass if not a else paper,28,(0,pi/2,0))
    for q in range(19):
        a=(q-9)*.246
        bar("Gradație",(x-.824,y+.077*sin(a),Z+1.165+.077*cos(a)),(x-.824,y+.094*sin(a),Z+1.165+.094*cos(a)),.004,iron,k=0)
    disc("Pivot",(x-.833,y,Z+1.165),.014,.01,iron,14,(0,pi/2,0))
    bar("Ac",(x-.83,y,Z+1.165),(x-.83,y+.066,Z+1.198),.008,red)
    # Dial glass, double bronze bezel, pressure relief and pipe ferrules.
    for R in [.105,.132]:ring("Lunetă cadran",(x-.82,y,Z+1.165),R,.007,brass,40,6,(0,pi/2,0))
    for side in (-1,1):
        for d in (.274,.484):
            xx=x-.73*cos(d)
            yy=y+side*.73*sin(d)
            for h in (1.077,1.256):
                disc("Sertizare",(xx,yy,Z+h),.021,.04,brass,12,(0,pi/2,-side*d))
    disc("Supapă",(x-.257,y+.253,Z+1.816),.041,.235,brass,16)
    disc("Piuliță",(x-.257,y+.253,Z+1.913),.062,.043,aged,6)
    ring("Robinet",(x-.257,y+.253,Z+1.954),.083,.011,iron,24,6)
    for k in range(3):
        a=k*2*pi/3
        bar("Spiță",(x-.257,y+.253,Z+1.954),(x-.257+.083*cos(a),y+.253+.083*sin(a),Z+1.954),.012,iron)
    for h in [2.414,2.447]:ring("Strângere",(x,y,Z+h),.071,.009,aged,24,6)
    for t in (1.004,1.31):
        ring("Sudură",(x,y,Z+t),.741,.009,aged,40)
    for s in (-1,1):
        pipe("Ureche",[(x+dx,y+s*dy,Z+1.231) for dx,dy in [(-.18,.717),(-.16,.842),(.16,.842),(.18,.717)]],.022,aged)
    yp=y-1.658
    barrel(x,yp,Z,.993)
    pipe("Spirală",[(x+.29*cos(q*pi/8),yp+.29*sin(q*pi/8),Z+2.029-q*.0125) for q in range(72)],.037,copper)
    pipe("Țeavă",[(x,yp,Z+2.052),(x+.29,yp,Z+2.029)],.037,copper)
    pipe("În serpentină",[(x+.29*cos(71*pi/8),yp+.29*sin(71*pi/8),Z+1.1415),(x+.27,yp,Z+1.09),(x+.27,yp,Z+.899)],.037,copper)
    for h in (1.02,1.065):ring("Manșon",(x+.27,yp,Z+h),.042,.009,brass,18,6)
    for dx in (.51,.54,.698):ring("Manșon",(x-dx,yp,Z+.899),.032,.006,aged,16,6,(0,pi/2,0))
    disc("Fus",(x-.586,yp,Z+.944),.021,.121,brass,16)
    disc("Manetă",(x-.586,yp,Z+1.01),.019,.156,oak,12,front)
    pipe("Scurgere",[(x-.369,yp,Z+.899),(x-.76,yp,Z+.899),(x-.808,yp,Z+.769)],.029,brass)
    jug(x-.80,yp,Z,blue,1.83)
    box("Cărbuni",(x-.961,y+.531,Z+.14),(.514,.687,.275),wood[1])
    for q in range(7):disc("Lemn",(x-.969,y+.531+(q%3-1)*.142,Z+.323+.126*(q//3)),.069,.559,wood[2],8,(0,pi/2,0))
# Bottle archive. Rack faces +Y, player sees corks in alternating diamonds.
glass=[mat('Vin vechi','382539',.055,.16,.042),mat('Pelin','214736',.12,.19,.076),mat('Rachiu','92602b',.13,.14,.12)]
for base,y,n in [(-7.843,-4.032,2),(-17.015,-4.036,1),(-17.16,-17.338,1),(.872,-17.356,1)]:
    back=y< -10
    for i in range(n):
        xx=base+1.79*i
        box('Spate',(xx,y+(.28 if not back else -.28),Z+1.21),(1.809,.088,2.41),post)
        for side in [-1,1]:box('Lemn',(xx+side*.864,y,Z+1.209),(.105,.631,2.411),wood[1])
        for k in range(5):
            h=Z+.131+k*.421
            box("Raft",(xx,y,h),(1.677,.651,.058),wood[2])
            for side in [-1,1]:
                bar("Diagonală",(xx-.786,y+side*.223,h+.04),(xx-.314,y+side*.223,h+.36),.061,oak)
                bar("Diagonală",(xx+.786,y+side*.223,h+.04),(xx+.314,y+side*.223,h+.36),.061,oak)
            for q in range(7):
                x1=xx+.146*(q-3)
                hz=h+.138+.136*(q%2)
                turn("Vin",(x1,y+(-.199 if back else .199),hz),[(0,.066),(.279,.069),(.346,.026),(.488,.025)],glass[(q+k)%3],12,front if not back else (-pi/2,0,0))
                disc("Dop",(x1,y+(.293 if back else -.293),hz),.033,.061,brass if k%2 else ruby,10,front)
        for q in range(7):bottle(xx+(q-3)*.214,y,Z+1.848,glass[q%3],.46)
        plaque(xx,y+(.369 if back else -.369),Z+2.455,"ȚUICĂ" if base==.872 else ("FETEASCĂ" if i==0 else "GRASĂ DE COTNARI"),1.853,pi if back else 0,.126)
# Solid enclosure, wheat sheaves and tied hay bales inside the stable
section("Șură")
wall_x(3.21,9.76,-8.164,0,3.54,post)
wall_y(-8.217,-3.631,9.416,0,3.54,wood[1])
for i in range(22):
    box("Dulap",(3.487+.275*i,-8.048,1.676),(.269,.079,3.352),wood[i%5])
for x in [3.436,5.451,7.44,9.247]:
    box("Stâlp",(x,-7.969,1.647),(.149,.154,3.31),dark)
    felinar(x,-7.799,2.231)
    bar("Consolă",(x,-7.799,2.594),(x,-7.799,3.349),.014,iron)
for i in range(3):
    x=4.46+1.941*i
    panes(x,-7.995,2.11,1.326,1.54,pi)
    for q in range(3):
        for b in [-1,1]:
            box("Sfoară",(x+b*.435,-7.324,.258+q*.339),(.044,.586,.335),post)
        for j in range(17):
            box('Spic',(x+r.uniform(-.661,.661),-7.017,.249+q*.339),(.023,.023,.264),straw if j%2 else oak,.001,(0,r.uniform(-.3,.3),0))
# Fill the service gap with a pantry wall and shelving
section("Cămară")
wall_x(-6.662,6.661,4.173,0,3.5,post)
for s in [-1,1]:
    wall_y(3.377,4.214,6.559*s,0,3.532,post)
    for xx in [2.414,4.73]:
        x=s*xx
        for k in range(4):
            h=.594+k*.68
            box("Poliță",(x,3.837,h),(2.268,.53,.069),wood[2])
            for q in range(6):
                if k%2:jug(x-.939+.373*q,3.85,h+.036,[kiln,clay,blue][q%3],1.)
                else:bottle(x-.939+.373*q,3.797,h+.036,glass[(k+q)%3],.376)
        box("Stâlp",(x+1.12*s,3.864,1.717),(.105,.511,3.436),wood[3])
    felinar(s*4.371,3.521,2.783)
    bar("Lampar",(s*4.371,3.521,3.138),(s*4.371,3.521,3.487),.015,iron)

# Landmark at the gallery junction, seen from either staircase
section("Temnita")
plaque(-10.981,4.379,6.014,"PETRUȚ",1.866,pi,.194)
for q in range(5):panel("Țol",(-11.,3.873-.927*q,3.613),1.122,.891,carpet)
for v in [1.681,3.501]:
    felinar(-10.266,v,5.398)
    bar("Lanț",(-10.266,v,5.756),(-10.266,v,6.869),.013,iron)
old_parts=set(col.objects)
for j in [-1,1]:blade(-11.,-.078+j*.051,4.986,.681*j)
shield(-11.,-.181,4.986,.707,plum)
for prop in set(col.objects)-old_parts:
    prop.matrix_world=Matrix.Translation((-11,-.074,0))@Matrix.Rotation(pi,4,"Z")@Matrix.Translation((11,0,0))@prop.matrix_basis
box("Bancă",(-13.111,2.127,3.875),(1.44,.376,.509),wood[1])
jug(-13.269,2.009,4.138,clay)
candle(-13.589,2.013,4.134,.233)
for q in range(7):
    for i in range(5):
        bar("Crestătură",(-13.512+.186*q+i*.028,-.527,5.1),(-13.517+.186*q+i*.028,-.527,5.237),.008,black)
    bar("Crestătură",(-13.53+.186*q,-.512,5.127),(-13.389+.186*q,-.512,5.193),.011,black)