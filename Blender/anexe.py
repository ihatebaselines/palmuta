# World layout: the corridor and two west rooms. Distances in metres.
section('Anexe')
for start,end in [(-4.1,-.55),(.55,8.58)]:
    box('Tindă',((start+end)/2,-3.58,1.75),(end-start,.16,3.5),wall)
    for z,b,h,m in [(.09,.16,.18,dark),(.96,.105,.05,oak),(1.05,.155,.095,dark)]:
        box('Brâu',((start+end)/2,-3.5+b/2,z),(end-start,b,h),m)
box('Buiandrug',(0,-3.58,2.875),(1.1,.16,1.25),wall)
for start,end in [(-3.5,-3.01),(-1.91,.28),(1.38,3.5)]:
    box('Var',(-4.08,(start+end)/2,1.75),(.16,end-start,3.5),wall)
    for z,b,h,m in [(.09,.16,.18,dark),(.96,.105,.05,oak),(1.05,.155,.095,dark)]:
        box('Brâu',(-4+b/2,(start+end)/2,z),(b,end-start,h),m)
section('Incaperi')
for y in [-2.46,.83]:
    box('Buiandrug',(-4.08,y,2.875),(.16,1.1,1.25),wall)
    box('Podea',(-5.278,y,-.06),(2.58,2.035,.112),stone if y>0 else teal)
    box('Tavan',(-5.278,y,2.85),(2.58,2.035,.16),dark)
    box('Zid',(-6.54,y,1.4),(.16,2.035,2.8),stone if y>0 else wall)
    for s in [-1,1]:
        box('Zid',(-5.3,y+s*1.03,1.4),(2.5,.15,2.8),stone if y>0 else wall)
        for z in [.12,1.07,2.55]:box('Brâu',(-5.3,y+s*.937,z),(2.5,.09,.087),dark)
    for i in range(13):
        for j in range(10):
            tile=r.choice([stone,wood[5],dark]) if y>0 else ([blue,green,teal][(j+i)%3])
            box('Piatră',(-4.10-i*.2,y-.9+j*.2,-.01),(.195,.195,.02),tile,.002)
    for j in range(8):
        for k in range(6):
            box('Faianță',(-6.444,y-.822+j*.235,.108+k*.212),(.036,.231,.209),r.choice([stone,brick]) if y>0 else (teal if k%4 else green))
    box('Grindă',(-5.31,y,2.685),(.16,2,.157),wood[5])
    disc('Opalină',(-5.31,y,2.543),.149,.139,cool if y>0 else lamp)
    for z in [2.474,2.606]:disc('Rebord',(-5.31,y,z),.178,.026,iron)
section('Anexe')
box('Tavan hol',(0,-5.875,3.01),(2.68,4.75,.15),wood[4])
box('Poartă',(0,-8.25,2.77),(2.68,.17,.5),wood[2])
for j in range(24):
    box('Scândură',(0,-3.599-j*.198,-.044),(2.5,.195,.088),r.choice(wood))
for s in [-1,1]:
    box('Var',(1.33*s,-5.88,1.5),(.16,4.68,3),wall)
    for i in range(19):box('Lambriu',(1.23*s,-3.739-i*.237,.52),(.071,.23,1.04),r.choice(wood))
    for z in (.12,1.04,2.65):
        box('Brâu',(1.19*s,-5.93,z),(.11,4.59,.117),dark)
        box('Filet',(1.126*s,-5.93,z+.023),(.018,4.59,.014),oak)
    for y in [-4.25,-5.93,-7.59]:
        box('Stâlp',(1.132*s,y,1.43),(.177,.19,2.86),post)
        bar('Contrafișă',(1.13*s,y,2.197),(.482*s,y,2.85),.098,wood[2])
        for z in [.17,1.04,2.17]:
            box('Colier',(1.132*s,y,z),(.191,.204,.062),iron)
    for y in [-5.102,-6.76]:
        box('Scoarță',(1.204*s,y,1.866),(.087,.847,1.397),ruby)
        for z in [1.223,2.516]:
            box('Galon',(1.147*s,y,z),(.023,.803,.043),paper)
        for j,m in enumerate([gold,teal,paper,red]):
            u=.474-.108*j
            box('Romb',((1.148-.01*j)*s,y,1.867),(.012,u,u),m,.002,(pi/4,0,0))
for y in [-4.25,-5.93,-7.59]:
    box('Grindă',(0,y,2.838),(2.5,.19,.19),wood[1])
    disc('Lanț',(0,y,2.592),.016,.303,iron,10)
    turn('Abajur',(0,y,2.292),[(0,.092),(.144,.113),(.237,.054)],lamp,8)
    for h in [0,.121,.189]:disc('Cerc',(0,y,2.292+h),.134,.028,brass,8)
    for i in range(8):
        a=i*pi/4
        bar('Fier',(.113*cos(a),y+.113*sin(a),2.299),(.113*cos(a),y+.113*sin(a),2.496),.011,iron)
    light('Felinar',(0,y,2.137),'ffaf50',41,.31)
box('Chilim',(0,-5.934,.004),(1.161,4.008,.009),ruby)
for i in [-1,1]:
    for j in range(3):box('Dungă',(i*(.552-j*.044),-5.934,.01),(.023,3.995,.003),[paper,teal,oak][j])
for j in range(6):
    for k,m in enumerate([teal,oak,paper,ruby]):
        l=.424-.09*k
        box('Țesut',(0,-4.271-.661*j,.012+.002*k),(l,l,.002),m,0,(0,0,pi/4))
section('Incaperi')
# An oval porcelain washbowl and a silvered mirror
box('Masca',(-6.15,-2.46,.364),(.512,1.24,.718),wood[1],.022)
box('Blat',(-6.129,-2.46,.744),(.568,1.286,.062),oak,.016)
for y in [-2.74,-2.18]:
    box('Dulap',(-5.87,y,.4),(.052,.51,.562),post)
    box('Dulap',(-5.84,y,.4),(.034,.401,.443),wood[3])
    box('Buton',(-5.801,y,.51),(.048,.112,.041),brass)
l=turn('Lavoar',(-6.075,-2.46,.769),[(0,.117),(.03,.188),(.117,.285),(.138,.301),(.151,.29),(.141,.265),(.062,.166),(.032,.068)],white,40)
l.scale.x=.663
disc('Scurgere',(-6.075,-2.46,.803),.036,.006,iron)
pipe('Robinet',[(-6.315,-2.46,.767),(-6.315,-2.46,1.06),(-6.155,-2.46,1.075),(-6.145,-2.46,1.022)],.021,brass)
for y in [-2.603,-2.317]:
    disc('Robinet',(-6.28,y,.83),.022,.111,brass,16)
    box('Aripă',(-6.28,y,.89),(.026,.106,.019),brass)
box('Ramă',(-6.37,-2.46,1.67),(.116,.85,1.027),dark,.03)
box('Oglindă',(-6.301,-2.46,1.67),(.038,.746,.919),blue,.016)
for z in [1.255,2.087]:box('Tiv',(-6.277,-2.46,z),(.022,.727,.018),gold)
candle(-6.143,-2.91,.781)
box('Ștergar',(-5.841,-2.054,.592),(.021,.266,.408),paper)
for z in [.423,.447,.487]:box('Dungi',(-5.827,-2.054,z),(.008,.268,.012),red)
# Backlit figure rising from the bench, wrists wrapped together.
box('Prits',(-5.94,.83,.284),(.74,1.702,.172),wood[1])
for y in [.234,1.424]:box('Picior',(-5.94,y,.122),(.662,.135,.244),post)
for i in range(6):
    box('Zgârietură',(-6.338,1.24+.055*i,1.833),(.02,.015,.25),paper,.002,(.12,0,0))
light('Reflex',(-6.1,.83,1.855),'41ebf9',51,.3)
light('Lavoar',(-5.46,-2.46,2.311),'ffe4aa',72,.3)
pivots={}
section('Martor')
pivots['Martor']=(-5.184,.83,0)
turn('Glugă',(-5.184,.83,0),[(.038,.251),(.186,.309),(.616,.242),(1.035,.208),(1.246,.258),(1.334,.286),(1.41,.156),(1.5,.132)],teal,12)
turn('Cagulă',(-5.134,.83,1.389),[(0,.145),(.114,.162),(.238,.143),(.331,.067),(.365,.006)],dark,14)
rot=(0,pi/2,0)
disc('Umbră',(-5.01,.83,1.562),.127,.074,black,16,rot)
for s in [-1,1]:
    box('Privire',(-4.966,.83+s*.056,1.591),(.013,.035,.01),lamp,.002,(s*.18,0,0))
    bar('Mânecă',(-5.18,.83+s*.212,1.303),(-4.951,.83+s*.214,1.06),.165,teal,k=.029)
    bar('Mânecă',(-4.95,.83+s*.214,1.06),(-4.765,.83+s*.068,1.235),.128,dark,k=.024)
    box('Pumn',(-4.718,.83+s*.051,1.251),(.122,.091,.111),wood[3],.024)
    for j in range(4):box('Deget',(-4.65,.83+s*.047,1.215+j*.024),(.032,.071,.019),oak,.005)
    ring('Verigă',(-4.786,.83+s*.099,1.202),.1,.014,iron,14,6,(0,pi/4,0))
ring('Guler',(-5.15,.83,1.395),.18,.045,wood[5])
# Doors are built around their hinge, then batched individually.
for name,x,y,a,title in [('Intrare',0,-3.547,0,'IEȘIRE'),('Baie',-4.044,-2.46,pi/2,'BAIE'),('Zavor',-4.044,.83,pi/2,'III')]:
    def pos(u,v,h):return (x+u*cos(a)-v*sin(a),y+u*sin(a)+v*cos(a),h)
    def board(u,v,h,w,d,l,m,edge=.005):
        box('Ușă',pos(u,v,h),(w,d,l),m,edge,(0,0,a))
    section('Anexe' if name=='Intrare' else 'Incaperi')
    for s in [-1,1]:
        board(s*.578,0,1.151,.123,.305,2.322,dark)
        board(s*.578,-.155,1.138,.061,.03,2.274,oak)
        for z in [.144,2.124]:board(s*.582,0,z,.172,.364,.15,wood[3])
    board(0,0,2.316,1.425,.339,.173,dark)
    board(0,-.153,2.34,1.457,.077,.039,oak)
    section(name)
    pivots[name]=pos(-.511,0,0)
    for j in range(9):
        u=(j-4)*.114
        if name=='Zavor' and abs(u)<.33:
            board(u,0,.634,.112,.083,1.262,wood[5])
            board(u,0,2.045,.112,.083,.362,wood[5])
        else:board(u,0,1.115,.112,.083,2.22,wood[(j%3)+1] if name!='Zavor' else wood[5])
    if name=='Zavor':
        for z in [1.262,1.868]:board(0,0,z,.679,.152,.064,iron)
        for j in range(-2,3):disc('Gratie',pos(j*.113,0,1.56),.012,.612,iron,10)
    for s in [-1,1]:
        for z in [.226,1.998]:
            board(0,.053*s,z,1.025,.032,.097,iron)
            for u in [-.46,-.331,.331,.46]:disc('Nit',pos(u,.074*s,z),.018,.014,brass,10,(pi/2,0,a))
        board(.318,.061*s,1.014,.166,.048,.253,iron)
        ring('Inel',pos(.316,.129*s,.993),.084,.014,brass,20,7,(pi/2,0,a))
        board(.318,.093*s,1.079,.054,.091,.053,brass)
    z=1.612 if name!='Zavor' else 1.071
    board(0,-.061,z,.572,.045,.244,teal)
    text('Inscripție','PĂLMUȚA' if name=='Intrare' else title,pos(0,-.089,z),.093 if name=='Intrare' else .128,paper,(pi/2,0,a))
    if name=='Intrare':
        board(0,.061,z,.586,.045,.224,teal)
        text('Ieșire',title,pos(0,.089,z),.109,paper,(pi/2,0,a+pi))
