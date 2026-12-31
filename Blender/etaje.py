# Elevate the private rooms and relocate the viewing hatch and the washroom
for k in ['Incaperi','Martor','Baie','Zavor']:
    for o in cols[k].objects:
        v=Vector((-8,0,3.6 if o.location.y>-.6 else -3.2))
        o.location+=v
    if k in pivots:
        pivots[k]=Vector(pivots[k])+v
def tablou(x,y,z,w,h,m):
    box('Ramă',(x,y,z),(.086,w+.145,h+.146),oak,.015)
    box('Chenar',(x+.052,y,z),(.044,w+.053,h+.053),brass,.009)
    panel('Arcana',(x+.078,y,z),w,h,m,(pi/2,0,pi/2))
def felinar(x,y,z):
    turn('Felinar',(x,y,z),[(0,.073),(.076,.097),(.22,.094),(.269,.047)],lamp,8)
    for dz in [0,.202,.256]:disc('Rebord',(x,y,z+dz),.107,.023,iron,8)
    for j in range(4):
        a=j*pi/2
        disc('Fier',(x+.099*cos(a),y+.099*sin(a),z+.109),.007,.22,iron,6)
    ring('Inel',(x,y,z+.312),.051,.008,brass,14,5,front)
for s in [1,-1]:
    section('Etaj' if s==1 else 'Beci')
    y0=.83 if s==1 else -2.46
    z0=3.6 if s==1 else -3.2
    for a in [-1,1]:
        box('Zid',(-6.97,y0+a*1.003,1.63+z0*.5),(6.072,.141,7.23),wall if s==1 else stone)
        bar('Mână curentă',(-4.135,y0+a*.784,.96),(-9.76,y0+a*.784,z0+.96),.094,oak)
        for t in range(0,21,2):
            box('Balustru',(-4.126-.28*t,y0+a*.784,z0*t/20+.475),(.067,.07,.948),dark)
    for t in range(20):
        x=-4.277-.28*t;z=z0*(t+1)/20
        box('Treaptă',(x,y0,z-.126),(.288,1.97,.252),wood[1+t%3] if s==1 else stone,.009)
        box('Muchie',(x+.125,y0,z-.012),(.036,1.788,.027),oak,.003)
        box('Pânză',(x-.018,y0,z+.003),(.245,.846,.007),ruby if s==1 else teal)
        if t in (3,15):felinar(x,y0+.88,z+1.452)
    # Plane of the sloped ceiling spans Y; local Z is its normal.
    slope=atan2(z0,5.63)
    box('Tavan înclinat',(-6.929,y0,2.77+z0*.5),(sqrt(5.63**2+z0**2)+.415,2.045,.14),wood[5],.003,(0,slope,0))
    for j in range(5):
        h=z0*(j+.45)/5
        box('Arcadă',(-4.11-1.124*(j+.45),y0,2.58+h),(.144,1.97,.167),post,.009,(0,slope,0))
    box('Prag',(-4.034,y0,-.038),(.209,1.136,.064),post)
    box('Prag',(-9.875,y0,z0-.072),(.312,2,.141),post)
    box('Prag',(-12.03,y0,z0-.042),(.38,1.177,.084),wood[3])
    for a in [-1,1]:
        box('Toc',(-3.946,y0+.598*a,1.194),(.192,.133,2.388),post,.017)
        for h in [.171,.39,1.19,2.111,2.294]:
            box('Bază',(-3.934,y0+.598*a,h),(.227,.174,.071),oak,.009)
        for h in [.816,1.58,1.852]:
            box('Sculptură',(-3.838,y0+.598*a,h),(.035,.089,.089),brass,.005,(pi/4,0,0))
    box('Semn',(-3.899,y0,2.404),(.184,1.54,.317),dark,.018)
    for a in [-1,1]:
        box('Brâu',(-3.794,y0,2.404+.143*a),(.039,1.423,.021),brass)
        for q in range(2):
            box('Sculptură',(-3.786,y0+.588*a,2.406),(.024,.135-.069*q,.135-.069*q),[ruby,gold][q],.003,(pi/4,0,0))
    text('Număr','ETAJ' if s==1 else 'BECI',(-3.783,y0,2.406),.183,paper,(pi/2,0,pi/2))
    start,end=((-0.162,7.87) if s==1 else (-7.85,-1.47))
    middle=(start+end)/2
    box('Palier',(-10.92,middle,z0-.06),(2.275,end-start,.12),wood[2] if s==1 else stone)
    box('Tavan',(-10.96,middle,z0+2.805),(2.3,end-start,.114),dark)
    for cy in ([start] if s==1 else [end]):
        box('Perete',(-10.97,cy,z0+1.374),(2.26,.126,2.76),wall if s==1 else stone)
    ly,hy=(1.788,7.87) if s==1 else (-7.85,-3.417)
    box('Perete',(-9.866,(ly+hy)/2,z0+1.38),(.136,hy-ly,2.76),wall)
    for h in [.127,1.016,2.486]:box('Lemn',(-9.967,(ly+hy)/2,z0+h),(.086,hy-ly,.126),post)
    for y in ([.755,3.169,6.039] if s==1 else [-2.354,-5.245,-7.11]):
        felinar(-10.931,y,z0+2.106)
        box('Grindă',(-10.97,y,z0+2.598),(2.159,.168,.188),post)
        box('Cuier',(-10.931,y,z0+2.454),(.032,.032,.253),iron)
    if s==1:
        box('Scoarță',(-10.933,3.871,z0+.012),(1.132,7.677,.021),ruby)
        for a in [-1,1]:
            for q in range(3):box('Cusătură',(-10.933+a*(.52-.031*q),3.871,z0+.027),(.021,7.61,.011),[gold,teal,paper][q],0)
        for j in range(9):
            for q in range(3):
                size=.471-.127*q
                box('Motiv',(-10.933,.453+j*.845,z0+.03+.004*q),(size,size,.004),[teal,oak,ruby][q],0,(0,0,pi/4))
    else:
        box('Zid',(-12.022,-5.64,z0+1.386),(.16,4.52,2.775),stone)
        for i in range(4):
            x=-11.63
            y=-4.18-i*.84
            turn('Butoi',(x,y,z0),[(0,.275),(.085,.304),(.431,.346),(.784,.312),(.843,.281)],wood[1+i%3],14)
            for h,R in [(.085,.304),(.431,.346),(.784,.312)]:ring('Cerc',(x,y,z0+h),R,.019,iron,14,5)
            if i%2==0:jug(x,y,z0+.845,green,.88)
            else:candle(x,y,z0+.847)
section('Odai')
for lo,hi in [(1.812,2.64),(3.76,5.69),(6.81,7.87)]:
    box('Perete',(-12.015,(lo+hi)/2,4.98),(.143,hi-lo,2.76),wall)
for j,(y,title) in enumerate([(3.2,'I   LĂCOMIA'),(6.25,'II   AVARIȚIA')]):
    box('Toc',(-12.014,y,6.108),(.211,1.191,.507),dark)
    text('Odăi',title,(-11.893,y,6.109),.127,gold,(pi/2,0,pi/2))
    for a in [-1,1]:box('Toc',(-12.014,y+.571*a,4.753),(.242,.102,2.296),dark)
    box('Podea',(-13.956,y,3.53),(4.03,3.021,.14),wood[3])
    box('Tavan',(-13.979,y,6.411),(4.033,3.051,.14),dark)
    box('Perete',(-15.879,y,4.982),(.163,3.048,2.8),teal if j else ruby)
    for s in [-1,1]:
        box('Tencuială',(-13.971,y+1.487*s,4.978),(3.944,.112,2.812),wall)
        for h in [3.74,4.6,6.1]:
            box('Brâu',(-14,y+1.409*s,h),(3.874,.12,.099),post)
        for k in range(6):
            box('Bârne',(-15.59+.69*k,y+1.366*s,4.98),(.089,.161,2.79),wood[4])
        for h in range(2):
            box('Poliță',(-14.163,y+1.216*s,4.773+h*.412),(2.684,.312,.061),wood[2])
            for k in range(5):jug(-15.21+k*.516,y+1.224*s,4.808+h*.412,[clay,green,blue][(h+k)%3],.814)
    for k in range(4):box('Grindă',(-15.536+k*1.05,y,6.236),(.187,2.91,.197),wood[1])
    for s in [-1,1]:
        box('Stâlp',(-15.694,y+.837*s,4.981),(.17,.141,2.777),post)
        felinar(-15.502,y+.832*s,5.173)
    for k in range(3):
        box('Covor',(-13.7,y,3.609+.007*k),(2.871-k*.12,1.483-k*.12,.008),[red,paper,teal if j else ruby][k])
    box('Masă',(-15.069,y,4.416),(1.094,2.445,.1),wood[3],.019)
    box('Broderie',(-15.068,y,4.472),(1.097,.693,.012),paper)
    for s in [-1,1]:
        box('Picior',(-15.023,y+s*.919,4.016),(.805,.142,.831),wood[2])
        candle(-14.765,y+s*.947,4.471,.225)
    if not j:
        turn('Potir',(-14.89,y,4.484),[(0,.149),(.042,.147),(.079,.049),(.199,.035),(.224,.074),(.307,.106),(.382,.14),(.411,.133),(.337,.086)],gold,24)
        disc('Verde',(-14.89,y,4.87),.12,.006,spirit)
        for k in range(9):
            side=1 if k%2 else -1
            g=turn('Chiflă',(-15.303+.334*(k%3),y+side*(.483+.171*(k//3)),4.479),[(0,.077),(.044,.109),(.099,.092),(.144,.021)],oak,12)
            g.scale.x=1.42
    else:
        turn('Pungă',(-14.976,y,4.481),[(0,.161),(.127,.192),(.236,.167),(.332,.082),(.415,.169)],ruby,12)
        ring('Cordon',(-14.976,y,4.798),.094,.019,gold)
        for k in range(21):
            x=-15.399+r.random()*.72;yy=y+(-1)**k*(.337+r.random()*.47)
            disc('Fișic',(x,yy,4.54),.048,.137,brass,16)
            for h in range(4):ring('Monedă',(x,yy,4.49+h*.039),.049,.0036,gold,14,4)
        section('UsaDoi')
        pivots['UsaDoi']=(-12,y-.508,3.6)
        for n in range(9):box('Scândură',(-12,y-.456+.114*n,4.726),(.086,.112,2.249),wood[1+n%3])
        for h in [3.867,5.487]:box('Za',(-11.946,y,h),(.039,1.021,.101),iron)
        ring('Inel',(-11.893,y+.362,4.627),.08,.015,brass,24,6,(0,pi/2,0))
        section('Odai')
# Three-dimensional key used by the innkeeper.
section('Cheia')
pivots['Cheia']=(.675,1.891,1.463)
x=.675;yy=1.891;z=1.486
for R in [.071,.092]:ring('Coroană',(x,yy,z),R,.008,brass,36,6,front)
for j in range(8):
    a=j*pi/4
    ring('Floare',(x+.073*cos(a),yy-.009,z+.073*sin(a)),.018,.004,gold,14,5,front)
turn('Cheie',(x,yy,z-.317),[(0,.012),(.008,.015),(.021,.012),(.026,.016),(.034,.009),(.201,.009),(.204,.017),(.216,.015),(.22,.025),(.237,.018)],gold,16)
for j in range(3):box('Dinte',(x+.019,yy,z-.278+j*.023),(.071 if j!=1 else .043,.018,.016),gold)
disc('Sigiliu',(x,yy,z),.052,.014,red,20,front)
disc('Ochi',(x,yy-.021,z),.031,.02,spirit,20,front)
disc('Pupilă',(x,yy-.036,z),.014,.011,black,20,front)
for s in [-1,1]:pipe('Șnur',[(x+.071,yy,z+.043),(x+.128,yy,z),(x+.081,yy,z-.08),(x+.144,yy,z-.164+s*.012)],.009,red if s==1 else paper)
