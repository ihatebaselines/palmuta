section("Galerie")
box('Galerie',(0,6.37,3.499),(24.12,4.056,.196),wood[1])
box('Tavan',(0,9.21,6.972),(24.127,9.914,.162),dark)
box('Pod',(-11,2.104,3.505),(2.087,4.742,.184),wood[1])
box('Tavan',(-11,2.104,6.906),(2.087,4.742,.184),post)
wall_x(-12,-10,-.228,3.6,3.34)
wall_y(-.222,.18,-12,3.6,3.34)
wall_y(1.48,8.4,-12,3.6,3.34)
wall_y(4.39,8.4,12,3.6,3.34)
wall_x(9.03,12,4.41,3.6,3.34)
wall_x(-12,-11.99,4.45,3.6,3.34)
for j in range(8):
    x=-10.5+3*j
    panel("Țol",(x,6.279,3.613),2.846,1.946,carpet)
    box("Grindă",(x,6.27,6.88),(.196,4.124,.197),wood[3])
    disc("Lanț",(x,6.26,6.53),.026,.527,iron,10)
    felinar(x,6.26,6.018)
plaque(-11.831,2.297,5.162,"TEMNIȚĂ",1.389,pi/2)
gallery(-9.46,4.37,3.6,.936)
section("Temnita")
box("Piatră",(-13.764,.878,3.497),(3.514,3.036,.189),stone)
box("Tavan",(-13.764,.878,6.692),(3.514,3.036,.18),dark)
for y in [-.637,2.39]:wall_x(-15.53,-12,y,3.6,3.1,stone)
wall_y(-.704,2.477,-15.53,3.6,3.1,stone)
for y in [-.42,1.81]:wall_y(y-.372,y+.393,-12.,3.6,3.1,stone)
box("Pat",(-15,.8,3.884),(.861,2.211,.573),post)
box("Paie",(-15,.8,4.236),(.857,2.155,.155),stuf)
for q in range(7):
    box("Stinghie",(-13.09+q*.17,2.22,5.116),(.052,.15,1.248),iron)
box("Vizetă",(-12.595,2.267,5.116),(1.142,.042,1.266),cool)
for j in range(13):
    ring("Lanț",(-14.307+.045*j,2.235,5.165-.09*j),.063,.014,iron,12,6,(pi/2,0,j*pi/2))
section("Zavor")
pivots["Zavor"]=(-12,.206,3.6)
for i in range(9):disc('Zăbrea',(-12,.27+i*.139,4.838),.029,2.476,iron,10)
for h in [3.721,4.317,5.433,5.986]:
    box("Bară",(-12,.83,h),(.107,1.292,.088),iron)
    for j in range(5):disc("Țintă",(-11.936,.32+j*.247,h),.024,.029,gold,10,(0,pi/2,0))
ring("Inel",(-11.931,1.29,4.731),.103,.015,brass,24,7,(0,pi/2,0))
section("Martor")
box("Semn",(-13.22,.84,4.027),(.28,.11,.15),wood[2])
for j in range(8):
    section("Odaia"+str(j+1))
    x=-10.5+j*3.
    m=[teal,plum,green,blue,ruby,kiln,clay,teal][j]
    name=str(j+1)
    box("Dușumea",(x,11.21,3.511),(3.06,5.613,.176),wood[j%6])
    wall_y(8.35,14.07,x-1.5,3.60,3.39,wall if j%2 else chalk,.126)
    if j==7:wall_y(8.35,14.07,12,3.6,3.38)
    for s in [-1,1]:
        wall_x(min(x+s*1.5,x+s*.652),max(x+s*1.5,x+s*.652),8.4,3.6,3.41,wall)
        box("Stâlp",(x+s*.696,8.272,5.168),(.127,.206,3.143),wood[3])
        for h in [3.721,4.452,5.804,6.117]:box("Aur",(x+s*.696,8.279,h),(.156,.249,.076),brass)
        for z in [3.753,4.366,6.682]:box("Baghetă",(x+s*1.401,11.161,z),(.066,5.527,.1),post)
        box("Spătar",(x+s*1.416,11.181,4.022),(.061,5.501,.709),m)
    wall_x(x-.68,x+.68,8.411,6,1.)
    plaque(x,8.164,6.401,name,.61,0,.271)
    vault(x,8.241,5.817,.62,.34,.129,.222)
    for y in [8.637,11.81,13.811]:box("Grindă",(x,y,6.679),(2.949,.167,.205),post)
    side=[1,-1,1,-1,1,-1,1,-1][j]
    xx=x+.851*side
    cy=[10.37,10.64,11.63,10.916,11.252,10.457,10.64,11.42][j]
    fw=1.09 if j not in (2,5) else 1.269
    blanket(xx,cy,fw,j)
    if j%2:
        for i in range(5):box("Chilim",(x-side*.281,10.957+(i-2)*.281,3.619),(1.142,.268,.025),m if i%2 else satin)
    else:panel("Țol",(x-.466,11.151,3.619),1.4,2.57,carpet)
    artwork(j,x-1.392*side,11.59,5.414,1.119 if j in [1,2,5] else 1.739,pi/2*side)
    xp=x-1.484 if j else x-1.137
    shield(xp,8.069,5.015,.666,m)
    for d in (-1,1):blade(xp,8.173+.047*d,5.015,d*(.742 if j else .39))
    # Room entrances and private washrooms have independent oak doors
    wall_x(x-1.5,x-1.298,14.,3.6,3.4)
    wall_x(x-.18,x+1.5,14.,3.6,3.4)
    wall_x(x-1.3,x-.18,14.,5.92,1.08)
    for i in [-1,1]:box("Toc",(x-.74+.573*i,13.884,4.754),(.082,.154,2.31),dark)
    for tag,c,y,w,h in [("UsaDoi" if j==1 else "Usa"+str(j+1),x,8.4,1.281,2.358),("Dus"+str(j+1),x-.74,14.,1.099,2.302)]:
        section(tag)
        pivots[tag]=(c-w*.5 if y<10 else c+w*.5,y,3.6)
        for k in range(8):box("Uluc",(c+w*((k+.5)/8-.5),y,3.6+h*.5),(w/8-.002,.092,h),wood[(j+k)%4])
        door_panels(c,y,3.6,w,h,.051,j)
        for a in [-1,1]:
            for t1 in [.157,h-.218]:
                box("Traversă",(c,y+a*.065,3.6+t1),(w,.045,.112),iron)
                for k in [-.39,0,.39]:disc("Nit",(c+w*k,y+a*.094,3.6+t1),.019,.024,brass,10,front)
            for v in [-1,1]:inlay("Nuc",(c+v*.188*w,y+a*.098,3.6+h*.68),.34*w-.074,.317*h-.081,pi if a>0 else 0)
    section("Odaia"+str(j+1))
    # Personal items face the visitor at the back of each room
    if j in [1,2,3,4,5]:
        box("Stuc",(x+.647,13.882,5.654),(1.142,.092,.872),wood[1],.017)
        for k in (-1,1):
            inlay("Sculptură",(x+.647+.273*k,13.831,5.654),.533,.786)
        if j==1:box("Cuier",(x+.651,13.684,5.274),(1.046,.34,.069),post,.01)
    x+=.635
    if j in [1,2]:
        box("Cufăr",(x,13.462,4.032),(1.119,.671,.857),dark,.038)
        box("Tavă",(x,13.462,4.47),(1.17,.693,.036),brass)
        if j==2:
            turn("Potir",(x,13.46,4.49),[(0,.131),(.062,.132),(.138,.049),(.247,.062),(.317,.127),(.42,.159),(.425,.144),(.349,.081)],gold,32)
        else:
            turn("Pungă",(x,13.462,4.48),[(0,.131),(.11,.193),(.228,.16),(.327,.077),(.391,.128)],ruby,16)
    if j in [3,4,5,6]:
        if j==3:
            for k in range(2):barrel(x-.34+.68*k,13.397,3.6,.682)
            garland(x-.61,13.133,6.555,13)
        elif j==4:
            for k in range(3):
                box("Geamantan",(x-.119+.115*k,13.426,3.731+.279*k),(.933,.533,.27),wood[k],.048,(0,0,.063*k))
                xc=x-.119+.115*k
                a=.063*k;yc=13.426
                for d in [-1,1]:
                    box("Chingă",(xc+.277*d*cos(a),yc+.277*d*sin(a),3.731+.279*k),(.043,.547,.279),hide,.012,(0,0,a))
                    disc("Buton",(xc+.277*d*cos(a)+.28*sin(a),yc+.277*d*sin(a)-.28*cos(a),3.731+.279*k),.017,.026,brass,10,(pi/2,0,a))
                disc("Broască",(xc+.27*sin(a),yc-.27*cos(a),3.774+.279*k),.038,.036,bronze,10,(pi/2,0,a))
                ring("Mâner",(xc+.289*sin(a),yc-.289*cos(a),3.728+.279*k),.052,.008,brass,22,6,(pi/2,0,a))
        elif j==5:
            box("Măsuță",(x,13.482,4.),(1.312,.574,.8),wood[2])
            for q in [-1,1]:candle(x+q*.56,13.426,4.405,.22)
            jug(x,13.409,4.407,blue)
            roses(x,13.409,4.407)
            for k in range(3):
                h=3.765+.244*k
                box("Sertar",(x,13.177,h),(1.226,.06,.221),dark,.013)
                for d in (-1,1):
                    inlay("Trandafir",(x+d*.293,13.145,h),.566,.201)
                    disc("Buton",(x+d*.311,13.116,h),.028,.051,brass,16,front)
                    ring("Mâner",(x+d*.311,13.089,h-.031),.038,.006,brass,16,6,front)
        else:
            gallery(x,13.541,3.6,1.424)
            tapestry(x,13.186,4.216,1.414,1.01)
    x-=.635
    light("Odaie",(x,11.03,5.72),'ffc480',87,.41)
