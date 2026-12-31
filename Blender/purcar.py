# Hanul lui Purcar. New great hall, loggia, taproom and main facade.
section("SalaMare")
carpet=image_mat("Referinte/Distributie/05-Scoarta.png")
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
    frame(0,0,0,w,.04,h,lightmat)
    for k in range(7):
        dx=(k/6-.5)*w
        frame(dx,-.044,0,.041 if k%3 else .089,.087,h+.134,post if k%3 else dark)
    for k in range(5):frame(0,-.055,h*(k/4-.5),w,.068,.047,wood[0])
    for q in [-1,1]:
        frame(0,-.083,h*.526*q,w+.382,.246,.126,oak)
        for i in range(5):
            dx=q*w*(.56-i*.034)
            frame(dx,-.163+.021*(i%2),0,.087,.07,h*1.04,plum if i%2 else ruby)
        frame(q*w*.497,-.224,-.241,w*.213,.044,.061,brass)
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
    disc("Tijă",(x,y,(3.59+z)/2),.019,3.59-z,iron)
    light('Ceară',(x,y,z-.09),'ffaf5a',73,.55)
def dais(x,y):
    # deep upholstered bench, plank table and handwoven cover
    for s in [-1,1]:
        box('Picior',(x,y+s*.62,.369),(.741,.109,.738),post)
    box("Masă",(x,y,.729),(1.37,1.731,.082),wood[1],.017)
    panel('Ștergar',(x,y,.772),1.345,.877,carpet)
    for q in [-1,1]:
        box("Laviță",(x+q*.674,y,.377),(.296,1.694,.721),dark)
        box("Perină",(x+q*.674,y,.69),(.318,1.685,.159),ruby,.039)
    jug(x,y-.438,.774,green)
    candle(x,y+.425,.776,.153)
    for k in [-1,1]:turn('Castron',(x+.243*k,y,.777),[(0,.09),(.062,.133),(.068,.128),(.011,.074)],white,24)
for j in range(36):
    for k in range(4):
        box("Dușumea",(-2.427+k*3.149,-3.43+j*.196,-.066),(3.144,.193,.128),wood[(j+k)%6],.004)
box("Tavan",(2.25,0,3.76),(12.716,7.23,.177),dark)
box("Var",(2.25,3.611,1.82),(12.68,.189,3.65),wall)
box("Var",(8.543,0,1.82),(.16,7.21,3.66),wall)
for j in range(16):
    x=-3.92+j*.81
    box("Grindă",(x,0,3.537),(.155,7.175,.248),post)
    for y in [3.436,-3.436]:
        box("Brâu",(x,y,.458),(.792,.12,.911),wood[j%4])
        box("Tiv",(x,y,.962),(.811,.161,.094),oak)
for y in [-3.35,-1.741,1.731,3.353]:
    box("Cosoroabă",(2.212,y,3.354),(12.606,.221,.204),dark)
    for x in [-1.825,1.825,4.049,7.956]:
        if abs(y)<3 and x<4.2 and y<0:continue
        spindle(x,y,0,3.34)
for x in [2.979,5.123,7.268]:
    panes(x,3.397,1.973,1.712,1.886)
for y in [2.127,0,-2.127]:
    panes(8.38,y,1.988,1.693,1.89,-pi/2)
for x in [-2.27,2.284,5.12,7.321]:
    tapestry(x,-3.342,1.924,2.235,1.49,pi)
panel('Scoarță mare',(0,-.295,.007),3.19,3.28,carpet,(0,0,pi/2))
panel('Scoarță',(6.021,0,.006),3.087,4.61,carpet,(0,0,pi/2))
for x,y in [(-2.918,-.748),(2.93,-.429),(6.036,1.019),(6.048,-1.56)]:dais(x,y)
for x in [-2.835,2.905,6.052]:wagonlight(x,.013,2.463,.476)
wagonlight(0,-.26,2.701,.728)
# Broad horseshoe tiled hearth with wood store, tiled crown and brass cauldron.
section("Vatra")
x=-2.826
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
        box("Cahlă",(xx,2.419,2.119+j*.259),(.254,.078,.252),kiln,.009)
        pattern('Floare',xx,2.369,2.119+j*.259,.151,.166,brass)
for k in [-1,1]:
    jug(x+k*.717,2.322,1.979,clay)
    bar("Fier",(x+k*.541,2.616,.305),(x,2.622,1.549),.027,iron)
    box("Buștean",(x+k*.106,2.806,.398),(.99,.165,.153),dark,.018,(0,.184,k*.47))
turn("Ceaun",(x,2.61,.881),[(0,.144),(.062,.234),(.277,.298),(.326,.283),(.333,.26),(.104,.21)],iron)
ring("Toartă",(x,2.62,1.187),.279,.019,iron,22,6,front,pi)
for j in range(19):
    h=r.uniform(.118,.474)
    turn('Vâlvătaie',(x+r.uniform(-.44,.44),r.uniform(2.485,2.996),.436),[(0,.087),(.108,.065),(h,.002)],matfire if j%3 else fire,7,(r.uniform(-.25,.25),r.uniform(-.4,.4),0))
light("Fag",(x,2.31,.88),'fb6625',97,.38)
# Inlaid cherry bar with six hand-carved panels and brass footrail
section("Purcar")
box('Vitrină',(0,3.267,1.524),(3.548,.26,2.929),dark)
for x in [-1.699,-.737,0,.737,1.699]:
    box("Toc",(x,3.074,1.487),(.066,.395,2.366),post)
    for j in [1.176,1.608,2.028]:pattern("Aur",x,2.871,j,.066,.213,gold)
for h in [.946,1.379,1.8,2.225]:
    box("Poliță",(0,3.062,h),(3.401,.519,.063),wood[1])
    box('Tiv',(0,2.792,h),(3.409,.049,.043),brass)
for j in range(16):
    bottle(-1.492+j*.199,3.04,.98,r.choice([green,clay,teal]),r.uniform(.225,.335))
box("Firmă",(0,2.758,2.584),(3.463,.177,.595),wood[2],.024)
box("Postav",(0,2.657,2.584),(3.334,.064,.497),teal,.021)
text("Inscripție","HANUL LUI PURCAR",(0,2.608,2.578),.237,paper)
for s in [-1,1]:
    roata(1.476*s,2.591,2.59,.153)
    garland(s*1.213-.285,2.744,3.2,7)
    for j in range(4):plate(s*(.261+j*.349),3.228,3.132,.135,green if j%2 else blue)
    disc("Lanț",(1.521*s,1.993,2.914),.017,1.26,iron)
    felinar(s*1.521,1.993,2.05)
    for t in range(4):
        xx=s*(.166+t*.347)
        turn('Potir',(xx,2.731,2.038),[(0,.049),(.061,.045),(.097,.012),(.136,.008),(.15,.048)],brass,16)
    box("Suport",(s*.696,2.714,2.214),(1.392,.185,.049),dark)
    box("Corp",(s*1.326,2.094,.532),(.658,.624,1.057),post,.018)
box("Corp",(0,2.131,.516),(3.417,.787,1.032),dark)
box("Blat",(0,2.09,1.06),(3.59,.85,.088),wood[1],.033)
for i in [-2,-1,0,1,2]:
    xx=.656*i
    box("Piele",(xx,1.705,.538),(.578,.103,.887),wood[2],.017)
    box("Câmp",(xx,1.633,.538),(.529,.047,.805),teal,.017)
    pattern('Chenare',xx,1.602,.538,.414,.693,oak)
    roata(xx,1.565,.538,.147)
for h in [.119,.963,1.061]:box("Muchie",(0,1.635,h),(3.49,.051,.041),brass)
for x in [-1.467,.0,1.467]:bar("Reazem",(x,1.656,.218),(x,1.457,.218),.048,iron)
disc('Alamă',(0,1.456,.219),.033,3.151,brass,24,(0,pi/2,0))
for s in [-1,1]:
    candle(s*1.28,1.927,1.113,.195)
    jug(s*1.497,2.086,1.114,kiln,.911)
light("Rafturi",(0,2.016,2.436),"ffd399",85,1.76,(0,3.045,1.634))
# Rebuilt exterior facing the old village road
section("Foisor")
hipped((0,-4.701,4.118),17.84,11.413,4.136,shingle,.213)
for q in [-1,1]:
    box('Temelie',(q*4.642,-8.156,.331),(6.912,.431,.719),stone,.027)
    box('Zid',(q*4.642,-8.143,2.214),(6.912,.318,3.319),chalk)
    box('Prispă',(q*4.771,-9.173,.167),(6.812,1.93,.326),stone)
    box('Horn',(q*5.72,-5.627,6.107),(.824,.936,3.671),brick)
    for h in [7.529,7.88]:box('Capac',(q*5.72,-5.627,h),(.984,1.049,.135),stone)
    for k in range(3):
        x=q*(2.45+k*2.236)
        panes(x,-8.35,1.866,1.221,1.587,0,honey)
        vault(x,-8.39,2.787,.689,.376,.141,.201)
        for j in [-1,1]:
            box('Lemn',(x+j*.799,-8.36,1.887),(.15,.128,1.892),post)
    for j in range(5):spindle(q*(1.558+j*1.59),-9.856,.32,3.306)
    for j in range(24):
        x=q*(1.677+j*.263)
        box("Fus",(x,-9.89,.781),(.069,.09,.844),post)
        box("Romb",(x,-9.89,.808),(.141,.136,.141),wood[2],.013,(0,pi/4,0))
    box('Parapet',(q*4.71,-9.888,1.246),(6.324,.168,.146),oak)
    tapestry(4.041*q,-10.029,.891,1.25,.84)
    box("Grindă",(q*4.721,-9.836,3.666),(6.756,.296,.278),post)
    felinar(q*1.537,-10.048,2.118)
    felinar(q*4.784,-10.048,2.118)
    roata(1.954*q,-10.027,3.176,.289)
    for k in range(2):
        x=q*(2.169+k*2.867)
        box("Lucarnă",(x,-8.847,4.998),(1.513,.984,1.036),wood[2])
        lightwindow(x,-9.363,4.921,.882,.727,honey)
        for s in [-1,1]:box("Șiță",(x+s*.469,-8.879,5.631),(1.236,2.386,.145),shingle,.014,(0,s*.608,0))
    garland(.919*q-.376,-9.839,2.966,8)
    for t in range(11):
        box("Cărămidă",(q*1.236,-8.291,.12+.234*t),(.261,.442,.218),brick if t%2 else clay,.012)
box('Perete',(0,-8.18,3.244),(2.65,.279,1.424),wall)
vault(0,-8.365,2.515,1.191,.558,.17,.319)
box("Pisanie",(0,-9.885,3.387),(3.214,.172,.695),dark,.036)
box("Lemn de tei",(0,-9.99,3.387),(3.106,.102,.584),oak,.017)
text("Pisanie","HANUL LUI PURCAR",(0,-10.054,3.394),.258,black)
for q in [-1,1]:pattern("Vârf",1.389*q,-10.041,3.39,.19,.276,brass)
section('Poarta')
pivots['Poarta']=(-1.184,-8.25,0)
for k in range(15):
    box('Stejar',(-1.103+k*.1576,-8.228,1.268),(.156,.141,2.522),wood[k%3],.005)
for h in [.296,1.943,2.406]:
    box('Fier',(0,-8.323,h),(2.332,.042,.087),iron)
    for j in range(12):disc('Țintă',(-1.041+j*.19,-8.355,h),.022,.032,brass,10,front)
for s in [-1,1]:
    roata(s*.534,-8.355,1.541,.281)
    ring('Trăgător',(s*.24,-8.432,1.054),.107,.018,brass,24,6,front)
section('Pridvor')
for s in [-1,1]:
    for j in range(3):
        tapestry(1.079*s,-4.391-j*1.417,1.641,1.052,1.579,-s*pi/2)
        box("Scândură",(1.199*s,-4.401-j*1.414,.236),(.165,1.368,.451),dark)
        box("Vatră",(1.193*s,-4.401-j*1.414,.436),(.203,1.368,.068),oak)
section("Crama")
for k in range(4):panel("Covor",(-11,-9.04-k*1.969,-3.15),2.262,1.958,carpet)
for x in [-12.963,-9.043]:
    for y in [8.52,10.778]:panel('Cuvertură',(x,y,4.267),1.177,1.054,carpet)
for y in [3.2,6.25]:panel('Țol',(-13.7,y,3.64),2.683,1.42,carpet)
# Wooden fitting and small woven cloth on the washstand
section("Incaperi")
for s in [-1,1]:
    box('Ramă',(-14.269,-2.46+s*.53,-1.62),(.083,.083,1.536),oak)
    box("Toc",(-14.271,-2.46,-1.62+s*.68),(.097,1.175,.113),post)
tapestry(-13.247,-1.599,-1.468,1.43,.965)
