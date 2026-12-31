# Tiled annexes. Vanity, cistern WC, shower over a cast metal slipper bath.
section("Bai")
shell=mat("Porțelan","ddc9ae",.03,.31,0)
peacock=mat("Azur","226273",.09,.24,.048)
copper=mat("Aramă","cf6630",.53,.217,.071)
bujor=enamel("Bujor",.27,.1,.085)
bujor_metal=enamel("Bujor",.31,.53,.055)
bujor_metal.name="Bronz reliefat"
pivots["Bai"]=(.013500214,15.94175,5.17975)
pivots["Bolta"]=(-14,-.13149995,-1.75525)
def tub(x,y,z,m):
    # Curved slipper lip, one continuous shell inside the cast iron jacket.
    def enamel_band(name,profile,zone,wrap=2,finish=bujor):
        n=64 if z<0 else 40
        vertices=[]; polys=[]; coords=[]
        for i,(h,w) in enumerate(profile):
            for j in range(n):
                a=j*2*pi/n
                sway=(.112*max(0,sin(a))**4+.033*max(0,-sin(a))**4)*max(0,(h-.44)/.33)
                vertices.append((w*cos(a),2.1*w*sin(a),h+sway))
                if i:
                    t=n*(i-1)+j;k=n*(i-1)+(j+1)%n
                    polys.append((t,k,k+n,t+n))
                    for u,v in [(j,i-1),(j+1,i-1),(j+1,i),(j,i)]:
                        coords.append((u*wrap/n,.752-.25*zone+.244*v/(len(profile)-1)))
        o=mesh(name,vertices,polys,finish,(x,y,z))
        uv=o.data.uv_layers.new()
        for loop,co in zip(uv.data,coords):loop.uv=co
        for f in o.data.polygons:f.use_smooth=True
    enamel_band("Fontă petrol",[(.16,.06),(.161,.234),(.177,.272),(.212,.302),(.26,.322),(.393,.354),(.473,.373)],3,3,bujor_metal)
    disc("Talpa",(x,y,z+.163),.07,.006,aged).scale.y=2.1
    enamel_band("Palmete",[(.468,.372),(.477,.381),(.517,.39),(.523,.39)],2,6,bujor_metal)
    enamel_band("Bujori de cobalt",[(.516,.388),(.551,.395),(.59,.401),(.673,.42),(.692,.424)],0,4)
    enamel_band("Bordură",[(.689,.424),(.694,.435),(.722,.441),(.735,.438)],2,7,bujor_metal)
    enamel_band("Email de fildeș",[(.722,.438),(.73,.451),(.747,.46),(.76,.458),(.772,.442),(.769,.425),(.758,.41),(.727,.401),(.557,.37),(.38,.326),(.29,.29),(.248,.231),(.244,.032)],1,3)
    for a in [-1,1]:
        for b in [-1,1]:
            X=x+.207*a;Y=y+.455*b
            turn("Picior leu",(X,Y,z),[(0,.061),(.013,.066),(.035,.058),(.067,.041),(.091,.036),(.137,.042),(.179,.062),(.215,.069),(.27,.044)],aged,16)
            for i in [-1,0,1]:
                turn("Gheară",(X+a*.042,Y+i*.031,z),[(0,.02),(.018,.022),(.042,.015),(.06,.006)],brass,10)
            ring("Colier de alamă",(X,Y,z+.129),.045,.007,brass,16)
            pipe("Volută",[(X,Y,z+.091),(X+.03*a,Y,z+.167),(X+.039*a,Y,z+.246),(X+.059*a,Y,z+.316),(X+.04*a,Y,z+.335)],.024,aged)
        pipe("Mâner",[(x+.429*a,y+v,z+.75+h) for v,h in [(-.195,0),(-.168,.052),(-.118,.072),(.118,.072),(.168,.052),(.195,0)]],.013,aged)
        for v in [-.195,.195]:
            turn("Rozetă",(x+.429*a,y+v,z+.766),[(0,.032),(.012,.033),(.019,.019)],brass,16)
    disc("Apă",(x,y,z+.533),.365,.006,peacock,48).scale.y=2.1
    disc("Scurgere",(x,y+.395,z+.251),.043,.012,iron,14)
    yp=y+.956
    pipe("Duș",[(x,yp,z+.19),(x,yp,z+1.694),(x,yp-.02,z+2.106),(x,yp-.328,z+2.237),(x,yp-.555,z+2.13)],.024,brass)
    turn("Pară",(x,yp-.555,z+2.063),[(0,.138),(.042,.129),(.096,.057),(.107,.026)],brass)
    disc("Sită",(x,yp-.555,z+2.061),.121,.013,iron)
    pipe('Pipă',[(x,yp,z+.906),(x,yp-.18,z+.899),(x,yp-.238,z+.818)],.022,brass)
    bar("Robinet",(x-.221,yp,z+1.054),(x+.221,yp,z+1.054),.046,brass)
    for k in [-1,1]:
        disc("Ventil",(x+.186*k,yp-.046,z+1.054),.058,.092,shell,12,front)
        disc("Cap",(x+.186*k,yp-.099,z+1.054),.033,.013,blue if k>0 else ruby,10,front)
    for i in range(12):
        disc("Jet",(x+.089*cos(i*pi/6),yp-.555+.089*sin(i*pi/6),z+2.053),.008,.01,aged,8)
    for h in [.872,1.661]:
        bar("Colier",(x,yp,z+h),(x,yp+.1,z+h),.03,brass)
def toilet(x,y,z):
    turn("Porțelan",(x,y,z),[(0,.139),(.027,.153),(.071,.136),(.153,.104),(.192,.128),(.225,.151),(.277,.18),(.357,.201),(.401,.206),(.42,.203),(.422,.178),(.396,.161),(.329,.147),(.266,.102),(.237,.057)],shell,40).scale.y=1.365
    for h,size in [(.038,.152),(.184,.129),(.367,.207),(.386,.211)]:
        ring("Fir de cobalt",(x,y,z+h),size,.0034,inkblue,44,5).scale.y=1.365
    for i in range(-4,5):
        a=i*.319
        for sign in (-1,1):
            slim("Spic",[(x+R*sin(a+sign*v),y-1.365*R*cos(a+sign*v),z+h) for R,h,v in [(.179,.276,0),(.192,.303,.112),(.197,.33,.083),(.192,.311,.031),(.179,.276,0)]],.004,inkblue)
        disc("Floare",(x+.201*sin(a),y-.274*cos(a),z+.341),.008,.007,inkblue,8,(pi/2,0,a))
    disc("Apă",(x,y,z+.294),.122,.008,peacock,32).scale.y=1.338
    ring("Colac",(x,y-.011,z+.449),.175,.032,shell,48,10).scale=(1,1.34,.57)
    for s in [-1,1]:
        disc("Balama",(x+s*.094,y+.23,z+.454),.019,.089,aged,16,(0,pi/2,0))
        box("Tampon",(x+s*.109,y+.23,z+.816),(.022,.031,.048),white,.008)
    turn("Capac",(x,y+.251,z+.693),[(-.013,.191),(-.009,.202),(.009,.203),(.016,.192),(.019,.151)],shell,44,(pi/2-.117,0,0)).scale.y=1.282
    box("Rezervor",(x,y+.389,z+.617),(.434,.17,.442),shell,.04)
    box("Margine",(x,y+.389,z+.849),(.441,.179,.045),shell,.02)
    for i in [-1,1]:disc("Buton",(x+.021*i,y+.379,z+.878),.019,.013,aged,16)
    box("Racord",(x,y+.237,z+.22),(.223,.196,.412),shell,.047)
    disc("Hârtie",(x-.245,y+.112,z+.059),.059,.093,paper,20,(0,pi/2,0))
    disc("Tub",(x-.197,y+.112,z+.059),.019,.003,oak,16,(0,pi/2,0))
for k in range(8):
    x=-10.5+3*k
    m=[teal,plum,green,blue,ruby,kiln,clay,teal][k]
    box("Placă",(x,15.92,3.519),(3,3.856,.159),stone)
    box("Tavan",(x,15.919,6.664),(3,3.931,.176),post)
    wall_y(14,17.92,x-1.5,3.6,3.13,chalk,.126)
    if k==7:wall_y(14,17.92,x+1.5,3.6,3.13)
    if k:wall_x(x-1.5,x+1.5,17.84,3.6,3.08,chalk)
    else:
        for s in [-1,1]:wall_x(x+1.168*s-.333,x+1.168*s+.333,17.84,3.6,3.08)
        wall_x(x-.863,x+.853,17.84,6.334,.342)
    tiling((x,15.92,3.625),2.861,3.707,0,8,10,True)
    for s in [-1,1]:
        tiling((x+1.402*s,15.894,4.267),3.609,1.294,-s*pi/2,14,5)
    console(x-1.09,15.271,3.638,1.026)
    toilet(x-1.05,17.234,3.64)
    tub(x+.908,16.618,3.64,m if k%2 else copper)
    for s in [-1,1]:box("Șipcă",(x+s*1.354,15.919,4.654),(.073,3.647,.083),wood[1])
    panel("Țol",(x-.148,15.663,3.647),.903,1.029,carpet)
    felinar(x+1.168,14.359,5.697)
    bar("Lanț",(x+1.168,14.359,6.058),(x+1.168,14.359,6.92),.013,iron)
    if k:panes(x-.37,17.687,5.452,1.269,1.062)
    else:panes(-11.907,16.44,5.489,1.083,1.034,pi/2)
    cloth(x+1.261,14.894,5.118,.593,.655,-pi/2)
    light("Baie",(x,15.665,5.953),'ffceaa',59,.53)
# Characterful guest room dressing
section("Zestre")
for j in range(8):
    x=-10.5+j*3.
    m=[teal,plum,green,blue,ruby,kiln,clay,teal][j]
    s=-1 if j%2==0 else 1
    xx=x+s*1.147
    h=6.446
    for side in [-1,1]:
        bar("Căprior",(x+side*1.399,10.223,5.947),(x+.637*side,10.223,6.79),.14,post)
    if j%3==0:
        disc("Tijă",(x,11.337,6.513),.024,.798,iron)
        wagonlight(x,11.337,6.112,.384)
    else:
        felinar(xx,9.033,5.894)
        bar("Lanț",(xx,9.033,6.253),(xx,9.033,6.932),.013,iron)
    box("Poliță",(xx,10.321,4.482),(.459,2.041,.07),wood[3])
    for yy in [9.44,11.196]:
        bar("Picior",(xx,yy,4.477),(xx+s*.183,yy,4.132),.078,post)
        candle(xx,yy,4.534,.234)
    if j==0:
        for v in range(4):
            box("Raft",(x+.707,13.555,3.843+.511*v),(1.293,.502,.058),wood[1])
            for i in range(8):
                book=r.choice([plum,green,wood[2],blue])
                box("Carte",(x+.152+i*.15,13.538,4.05+.511*v),(.142,.398,.374),book,.012)
                box("Titlu",(x+.152+i*.15,13.329,4.116+.511*v),(.128,.023,.042),gold)
        for i in range(6):box("Foi",(xx,10.334,4.529+i*.021),(.312,.477,.02),paper,.009,(0,0,r.uniform(-.135,.135)))
    if j==1:
        for c in range(7):
            for i in range(1+c%4):disc("Galben",(xx,9.89+c*.155,4.536+i*.023),.067,.023,brass,12)
        for i in [-1,1]:
            pipe('Lanț',[(x+.652+i*.418,13.541,5.272),(x+.646+i*.306,13.514,5.143),(x+.655,13.53,5.07)],.018,gold)
    if j==2:
        for a in range(4):
            yy=9.779+.352*a
            goblet(xx,yy,4.518,a)
    if j==3:
        for yy in [9.891,10.341,10.79]:jug(xx,yy,4.521,clay,.97)
        for a in range(3):garland(x+.142,13.211,6.341-a*.301,10)
    if j==4:
        parchment(xx,10.341,4.518,s)
    if j==5:
        for yy in [9.858,10.34,10.812]:bottle(xx,yy,4.524,plum,.301)
    if j==6:
        for q in range(4):
            box("Tablou",(xx,9.869+.285*q,4.688),(.081,.236,.319),gold,.007,(0,.226*s,0))
            inlay("Ramă",(xx-.046*s,9.869+.285*q,4.688),.201,.283,-s*pi/2)
    if j==7:
        for yy in [10.04,10.61]:
            turn("Coif",(xx,yy,4.519),[(0,.118),(.014,.126),(.031,.114),(.141,.115),(.197,.099),(.248,.045),(.259,.007)],steel,24)
            for a,h in [(.121,.014),(.116,.146)]:ring('Alamă',(xx,yy,4.519+h),a,.006,brass,24,5)
            bar("Nazal",(xx-.114,yy,4.547),(xx-.114,yy,4.681),.023,brass)
            for i in range(2):
                slim("Vizieră",[(xx-.117*cos(j*.109),yy+.117*sin(j*.109),4.638-i*.009) for j in range(-10,11)],.009,iron)