section("Spatarie")
def wainscot(x,y,z,w,H,m):
    box("Postav",(x,y,z+H/2),(w,.066,H),m)
    for h in [0,H*.94,H]:box("Brâu",(x,y-.05,z+h),(w,.102,.056),oak)
    for j in range(int(w/.251)):box("Fus",(x-w*.5+.121+j*.251,y-.038,z+H*.497),(.04,.044,H),post)
def gallery(x,y,z,w):
    for h in [.144,.936]:box("Balustradă",(x,y,z+h),(w,.116,.107),wood[2],.013)
    for j in range(int(w/.25)):
        xx=x-w*.5+.124+j*.25
        turn("Fus",(xx,y,z+.12),[(0,.049),(.081,.054),(.16,.034),(.38,.063),(.486,.053),(.62,.021),(.808,.052)],post,8)
        box("Carou",(xx,y-.05,z+.518),(.119,.086,.119),brass if j%5==1 else oak,.006,(0,pi/4,0))
def sink(x,y,z,m):
    box('Bufet',(x,y,z+.412),(.944,.551,.82),wood[1],.031)
    box('Marmură',(x,y,z+.863),(.983,.59,.073),white,.023)
    for j in [-1,1]:
        box('Ușă',(x+j*.216,y-.294,z+.429),(.394,.046,.712),m,.022)
        disc("Mâner",(x+j*.066,y-.338,z+.552),.024,.062,gold,12,front)
    turn('Lavoar',(x,y-.042,z+.894),[(0,.124),(.069,.202),(.166,.233),(.173,.218),(.049,.159),(.015,.092)],m,32)
    ring("Gură",(x,y-.042,z+1.059),.23,.009,brass)
    disc("Apă",(x,y-.042,z+.982),.18,.01,cool)
    pipe('Cișmea',[(x,y+.193,z+.895),(x,y+.193,z+1.298),(x,y+.146,z+1.335),(x,y+.04,z+1.328),(x,y-.01,z+1.259)],.024,brass)
    for s in [-1,1]:
        disc("Robinet",(x+s*.219,y+.195,z+.963),.029,.146,brass,12)
        box("Cheie",(x+s*.219,y+.195,z+1.048),(.152,.042,.034),brass,.012)
def artwork(i,x,y,z,width,ang=0):
    mats=[436535,437397,437881,435809,436965,436840,437853,437658,436121,436524,435997]
    pic=image_mat("Blender/Galerie/"+str(mats[i])+".jpg",True)
    tex=next(nn.image for nn in pic.node_tree.nodes if nn.type=='TEX_IMAGE')
    h=width*tex.size[1]/tex.size[0]
    def at1(k):return (x+k*sin(ang),y-k*cos(ang),z)
    for j,(margin,m) in enumerate([(.188,dark),(.154,wood[2]),(.128,brass),(.104,oak),(.081,brass),(.037,dark),(.02,gold)]):
        box("Profil",at1(.01*j),(width+margin,.052,h+margin),m,.008,(0,0,ang))
    for sign in (-1,1):
        for other in (-1,1):
            u=sign*(width*.5+.047)
            p=(x+u*cos(ang)+.082*sin(ang),y+u*sin(ang)-.082*cos(ang),z+other*(h*.5+.047))
            ring("Rozetă",p,.029,.006,brass,16,5,(pi/2,0,ang))
            disc("Perlă",p,.016,.026,gold,12,(pi/2,0,ang))
    for s in [-1,1]:
        for t in [-1,1]:
            slim("Acanthus",[(x+s*(width*.5+.053-a)*cos(ang)+.095*sin(ang),y+s*(width*.5+.053-a)*sin(ang)-.095*cos(ang),z+t*(h*.5+.053-d)) for a,d in [(.161,.006),(.087,-.011),(.046,.018),(.004,.006),(.019,.059),(-.012,.094),(.006,.161)]],.008,brass)
    panel('Pictură',at1(.088),width,h,pic,(pi/2,0,ang))
def stair(s):
    x=7.85*s
    start=.34 if s<0 else 1.38
    span=4.35+start
    for i in range(22):
        y=-start+span/22*(i+.5);h=(i+1)*3.6/22
        box("Treaptă",(x,y,h/2),(2.09,span/22+.003,h),wood[i%3])
        box("Covor",(x,y,h+.006),(1.31,span/22+.003,.012),ruby)
        box("Tiv",(x,y-span/44,h-.021),(2.13,.027,.049),oak)
        for k in [-1,1]:
            box("Fir",(x+k*.581,y,h+.014),(.03,span/22-.009,.006),brass)
            if i%2==0:
                turn("Balustru",(x+k,-start+span/22*(i+.29),h),[(0,.069),(.103,.061),(.233,.044),(.356,.069),(.532,.053),(.783,.024),(.94,.068)],wood[1],10)
    for q in [-1,1]:
        bar("Mână curentă",(x+q,-start-.096,.968),(x+q,4.421,4.657),.114,oak)
        bar("Grindă",(x+q,-start-.096,.05),(x+q,4.421,3.719),.184,post)
        disc("Stâlp",(x+q,-start+.045,.591),.102,1.182,post,10)
        felinar(x+q,-start+.045,1.182)
# The west descent has an opening in the floor and a separate handrail.
for a,b,c,d in [(-10,10,-1.57,5.668),(-4.068,10,-3.596,-1.57),(-10,-9.821,-3.58,-1.57)]:
    box("Podea",((a+b)*.5,(c+d)*.5,-.103),(b-a,d-c,.197),wood[3])
for j in range(36):
    y=-1.46+j*.201
    for i in range(5):box("Scândură",(-8+i*4,y,-.031),(3.992,.198,.059),wood[r.randrange(6)],.003)
for y in [-1.57,-3.421]:
    for j in range(12):
        x=-4.31-j*.491
        box("Stâlp",(x,y,.497),(.065,.065,1.031),post)
    box("Muchie",(-7.055,y,.99),(5.926,.1,.132),oak)
for i in range(20):
    x=-4.1-5.63/20*(i+.5)
    box("Treaptă",(x,-2.46,-.16*(i+1)-.113),(.286,1.747,.223),wood[i%3])
    box("Metal",(x+.14,-2.46,-.16*(i+1)-.029),(.043,1.746,.049),brass)
wall_y(-3.43,-1.554,-9.855,0,3.6,stone)
for k in [-1,1]:
    y=-2.46+k*.887
    wall_x(-10.04,-4.066,y,-3.22,3.26,stone)
    bar("Mână curentă",(-4.086,y-k*.066,.856),(-9.784,y-k*.066,-2.305),.09,oak)
    bar("Prag",(-4.052,y,.001),(-4.052,y,2.671),.163,post)
plaque(-4.011,-2.461,2.374,"CRAMĂ",1.815,pi/2,.221)
box("Tavan",(0,.42,7.045),(20.22,8.52,.184),dark)
wall_x(-10,10,5.66,0,3.6)
for s in [-1,1]:
    wall_y(-3.56,5.667,s*10.,0,7.1)
    stair(s)
    for x in [3.51,6.422,9.561]:
        spindle(x*s,4.113,0,3.52)
        spindle(x*s,4.393,3.6,3.43)
    for j in range(4):
        xw=s*(2.5+j*2.)
        panes(xw,-3.432,2.036,1.565,1.97,pi,None)
        for t in [-1,1]:box("Glaf",(xw,-3.721,2.036+t*1.012),(1.62,.31,.069),wood[2])
        for t in [-1,0,1]:box("Toc",(xw+t*.767,-3.717,2.036),(.075,.213,1.97),dark)
    for j in [-1,1]:
        x=s*(4.59+j*1.969)
        tapestry(x,-3.409,5.371,2.371,1.58,pi)
    for v in [-1.12,1.241,3.546]:
        panes(9.866*s,v,2.079,1.406,1.553,-pi/2*s)
        panes(10.121*s,v,2.079,1.406,1.553,pi/2*s,honey)
    for y in [-2.661,0,2.78]:
        panes(9.884*s,y,5.045,1.872,2.031,-pi/2*s)
        bar("Fermă",(s*9.93,y,5.226),(s*7.851,y,6.916),.218,post)
        box("Grindă",(0,y,6.913),(20,.222,.227),post) if s==1 else None
    gallery(s*2.961,4.367,3.61,5.94)
    gallery(s*9.47,4.367,3.61,1.06)
    gallery(s*6.342,4.367,3.61,.801)
    tapestry(s*4.012,4.149,3.572,1.66,1.124)
    for xx in [2.91,5.89]:
        x=xx*s
        disc("Cadru",(x,-.185,4.659),.034,4.321,iron,14)
        wagonlight(x,-.185,2.673,.514 if xx<5 else .391)
    for xx in [1.759,5.34]:
        box("Stâlp",(s*xx,3.336,1.77),(.233,.244,3.53),post)
        pattern("Lalea",xx*s,3.188,2.179,.197,.687,brass)
    for j in [1.461,2.441,3.412]:box("Cosoroabă",(s*8.15,5.503,j),(3.6,.23,.131),post)
gallery(.0,4.367,3.61,.36)
for x in [-5.857,-2.912,0,2.912,5.857]:
    bar('Lanț',(x,1.77,3.411),(x,1.77,6.823),.032,iron)
    if x==0:wagonlight(x,1.77,3.601,.815)
    else:
        felinar(x,1.77,3.186)
        bar("Lanț",(x,1.77,3.55),(x,1.77,6.894),.012,iron)
for i,(x,y) in enumerate([(-2.919,-.749),(2.931,-.427),(5.571,1.017),(5.481,-1.467)]):
    dais(x,y)
    panel("Țol",(x,y,.007),2.049,2.192,carpet)
    if i==3:plate(4.4,5.499,2.13,.266,teal)
panel("Țol",(0,-.292,.009),3.147,3.632,carpet)
section("Tejghea")
for j in range(3):
    y=2.914+j*.132
    box("Fund",(0,y,1.79),(3.619,.113,3.47),teal if j==0 else wood[j])
for j in range(5):
    x=-1.705+.851*j
    box("Toc",(x,2.769,1.712),(.054,.289,2.996),post)
    if j<4:vault(x+.425,2.746,2.347,.378,.359,.081,.176)
for h in [.87,1.371,1.792,2.215]:
    box("Poliță",(0,2.909,h),(3.557,.5,.057),wood[1])
    box("Cant",(0,2.651,h),(3.569,.044,.044),brass)
for j in range(21):bottle((j-10)*.15,2.81,.902,r.choice([teal,green,clay]),r.uniform(.275,.382))
plaque(0,2.496,2.963,"HANUL LUI PURCAR",3.807,0,.226)
garland(-1.387,2.71,3.601,8)
garland(.634,2.71,3.601,8)
for s in [-1,1]:
    felinar(s*1.817,2.374,1.896)
    bar("Consolă",(s*1.817,2.374,2.245),(s*1.817,2.374,2.977),.013,iron)
    shield(1.51*s,2.488,2.523,.53,ruby)
box("Bar",(0,2.114,.531),(3.742,.866,1.064),dark)
box("Blat",(0,2.074,1.079),(3.969,.924,.117),wood[1],.039)
for j in range(7):
    x=(j-3)*.517
    box("Panou",(x,1.644,.53),(.495,.086,.918),teal if j%2 else ruby,.021)
    pattern("Cruce",x,1.586,.53,.456,.761,oak)
for z in [.182,.921,1.073]:box("Alamă",(0,1.597,z),(3.847,.041,.046),brass)
for j in range(6):
    x=-4.005+j*.304
    box("Front",(x,1.961,.514),(.307,.704,1.018),wood[j%3])
    pattern("Motive",x,1.587,.531,.269,.54,brass)
box("Blat",(-3.244,1.986,1.068),(2.023,.912,.113),wood[1],.035)
sink(-2.804,1.999,.233,teal)
for j in range(3):
    x=-3.985+.192*j
    turn("Coloană",(x,2,1.121),[(0,.054),(.016,.054),(.033,.035),(.34,.035),(.359,.046),(.414,.047),(.43,.036)],brass,24)
    turn("Cep",(x,2.,1.501),[(0,.039),(.134,.039),(.148,.058),(.17,.057),(.178,.033),(.229,.033),(.236,.027)],bronze,20,front)
    for d in (.131,.171,.224):ring("Rozetă",(x,2.-d,1.501),.052 if d<.2 else .033,.004,brass,20,5,front)
    turn("Manetă",(x,1.797,1.519),[(0,.021),(.031,.024),(.061,.014),(.079,.026),(.153,.032),(.177,.024),(.181,.009)],wood[j],16)
    for off in [1.553,1.594]:ring("Colier",(x,1.797,off),.024,.003,gold,16,5)
    pipe("Gură",[(x,1.808,1.495),(x,1.789,1.439),(x,1.739,1.413),(x,1.735,1.389)],.017,brass)
    ring("Duză",(x,1.735,1.391),.018,.002,gold,16,5)
    disc("Tavă",(x,1.743,1.129),.086,.01,brass,20)
    mug(x,1.743,1.135)
    for d in [1.161,1.231]:
        for q in range(4):
            a=pi*(.149+q*.219)
            disc("Nit",(x+.05*cos(a),1.743-.05*sin(a),d),.003,.005,brass,8,(pi/2,0,pi/2-a),0)
box("Dosar",(-3.793,2.095,1.392),(.689,.088,.526),dark,.033)
inlay("Nuc",(-3.793,2.048,1.392),.651,.477)
for j in range(5):plate(-1.382+j*.68,2.689,3.391,.19,blue if j%2 else green)
light("Tavernă",(0,0,3.5),"ffb660",200,.74)
