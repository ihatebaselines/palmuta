section('01 · Ziduri și dușumea')
for i in range(35):
    start=-4
    for end in [-2.7+r.uniform(-.7,.7),.1+r.uniform(-.8,.8),2.6+r.uniform(-.7,.7),4]:
        box('Scândură',((start+end)/2,-3.4+i*.2,-.047),(end-start-.006,.197,.09),r.choice(wood),.005)
        start=end
box('Tavan',(0,0,3.54),(8.2,7.2,.12),dark)
for s in [-1,1]:
    box('Tencuială',(0,3.58*s,1.75),(8.1,.16,3.5),wall)
    box('Tencuială',(4.08*s,0,1.75),(.16,7,3.5),wall)
    for i in range(32):
        box('Lambriu',(-3.875+i*.25,3.47*s,.526),(.246,.066,1.05),r.choice(wood))
    for i in range(28):
        box('Lambriu',(3.97*s,-3.375+i*.25,.526),(.066,.246,1.05),r.choice(wood))
    for z,b,h,m in [(.09,.16,.18,dark),(.96,.105,.05,oak),(1.05,.155,.095,dark),(2.93,.155,.16,post),(3.34,.27,.25,post)]:
        box('Brâu',(0,(3.5-b/2)*s,z),(8,b,h),m,.01)
        box('Brâu',((4-b/2)*s,0,z),(b,7,h),m,.01)
for y in [-3.34,-1.7,0,1.7,3.34]:
    box('Grindă',(0,y,3.29),(8,.18,.26),post,.015)
for x in range(-7,8):box('Căprior',(x*.51,0,3.423),(.13,7,.13),wood[1])
section('02 · Stâlpi și ferestre')
def column(x,y):
    for z,h,w,m in [(.10,.2,.29,dark),(.29,.2,.24,post),(.45,.12,.27,oak),(1.64,2.3,.192,post),(2.73,.11,.25,dark),(2.83,.07,.29,oak),(3.0,.29,.26,post),(3.15,.095,.35,dark)]:
        box('Stâlp',(x,y,z),(w,w,h),m,.011)
    for z in [.61,2.58]:
        box('Colier',(x,y,z),(.211,.211,.075),iron)
        disc('Țintă',(x,y-.11,z),.015,.009,brass,12,front)
    for z in [1.32,1.58,1.84]:pattern('Crestătură',x,y-.097,z,.124,.23,oak)
    for s in [-1,1]:
        if abs(x+s*.65)<3.94:bar('Contrafișă',(x,y,2.51),(x+s*.74,y,3.23),.115,post,.115,.008)
for x in [-1.77,1.77]:column(x,1.70)
for s in [-1,1]:
    for y in [-3.32,-1.70,0,1.70,3.32]:column(s*3.82,y)
def window(x,y,angle):
    def part(u,v,z,w,d,h,m):
        box('Fereastră',(x+u*cos(angle)-v*sin(angle),y+u*sin(angle)+v*cos(angle),z),(w,d,h),m,.006,(0,0,angle))
    part(0,0,1.999,1.38,.05,1.74,post)
    for i in [-1,0,1]:
        for j in range(3):part(i*.418,-.03,1.52+j*.48,.402,.026,.467,sky if j<2 else blue)
    for u in [-.63,-.21,.21,.63]:part(u,-.064,2,.043,.066,1.53,dark)
    for z in [1.27,1.76,2.24,2.72]:part(0,-.067,z,1.3,.067,.039,dark)
    for z in [1.20,2.797]:part(0,-.064,z,1.58,.22,.094,oak)
    for s in [-1,1]:
        for k in range(4):part(s*(.55+.057*k),-.17+.023*(k%2),1.99,.072,.054,1.56,ruby if k%2 else red)
        part(.63*s,-.205,1.77,.25,.04,.05,brass)
    light('Lună',(x+.27*sin(angle),y-.27*cos(angle),2.27),'7cb7ff',90,1.3,(0,0,.7))
window(2.77,3.378,0)
for y in [-2.5,-.83,.86,2.49]:window(3.88,y,-pi/2)
window(-3.88,-.85,pi/2)
# Intrare la sud, ușa spre baie la vest
for x,y,a,label in [(0,-3.39,pi,'IEȘIRE'),(-3.89,-2.46,pi/2,'BAIE')]:
    def plank(u,v,z,w,d,h,m):
        return box('Ușă',(x+u*cos(a)-v*sin(a),y+u*sin(a)+v*cos(a),z),(w,d,h),m,.005,(0,0,a))
    for j in range(7):plank((j-3)*.153,-.04,1.122,.151,.09,2.244,wood[j%4])
    for s in [-1,1]:plank(s*.585,-.08,1.165,.117,.17,2.33,dark)
    plank(0,-.08,2.3,1.35,.17,.13,dark)
    for z in [.27,1.9]:plank(0,-.098,z,1.01,.035,.082,iron)
    plank(0,-.11,1.63,.65,.056,.24,dark)
    plank(.402,-.167,1.05,.13,.14,.08,brass)
    text('Plăcuță',label,(x+.144*sin(a),y-.144*cos(a),1.63),.126,paper,(pi/2,0,a))
section('03 · Vatră')
x=-2.79
box('Horn',(x,3.066,2.39),(1.28,.78,2.16),wall,.05)
box('Vatră',(x,2.84,.119),(1.89,1.25,.236),stone,.037)
box('Funingine',(x,3.23,.7),(1.49,.12,1.09),black)
for s in [-1,1]:
    for i in range(6):
        for j in [-1,1]:
            box('Cărămidă',(x+s*(.64+r.uniform(-.012,.012)),2.81+j*.24,.315+i*.16),(.32,.468,.152),r.choice([brick,clay]),.013)
for j in range(11):
    a=j*pi/10
    box('Arc',(x+.642*cos(a),2.81,1.118+.39*sin(a)),(.324,.948,.153),clay if j%2 else brick,.009,(0,-a,0))
for i in range(5):
    box('Buștean',(x+r.uniform(-.14,.14),2.68,.288+i*.063),(.56,.134,.112),dark,.024,(0,.07,(-1)**i*.49))
for i in range(18):
    a=r.uniform(-.381,.381);b=r.uniform(2.46,2.92);ht=r.uniform(.16,.535)
    turn('Limbi de foc',(x+a,b,.364),[(0,.043),(ht*.32,.067),(ht*.62,.045),(ht,.002)],r.choice([fire,lamp,fire]),9,(0,a*.6,0))
for i in range(8):bar('Grătar',(x-.42+i*.12,2.366,.247),(x-.42+i*.12,2.3,.496),.019,iron)
box('Grătar',(x,2.32,.42),(1,.034,.045),iron)
box('Poliță',(x,2.833,1.723),(1.856,1.104,.134),wood[1],.017)
for i in [-1,0,1]:
    plate(x+i*.389,2.643,2.27,.168,blue if i else red)
    jug(x+i*.59,2.43,1.79,clay if i else green,.85 if i else 1.14)
light('Jar',(x,2.167,.667),'ff7323',165,.45)
section('04 · Tejghea')
box('Dulap',(0,3.298,1.51),(3.408,.23,2.84),dark,.022)
for i in range(18):box('Fund',(-1.581+.186*i,3.151,1.79),(.182,.068,2.032),wood[i%3])
for x in [-1.631,-.55,.55,1.631]:
    box('Ramă',(x,3.037,1.57),(.111,.438,2.69),post,.012)
    for z in [.85,2.37,2.8]:box('Capitel',(x,3.016,z),(.164,.46,.085),oak,.009)
for i,z in enumerate([.973,1.387,1.801,2.215]):
    box('Raft',(0,3.022,z),(3.41,.462,.056),wood[2],.009)
    box('Cant',(0,2.787,z),(3.364,.024,.016),oak)
    if i<3:
        for j in [-1,0,1]:
            for k in range(-2,3):
                x=j*1.092+.165*k
                if k==1 and (i+j)%2==0:jug(x,2.974,z+.029,[clay,green,blue][i],.779)
                elif k!=-2 or i!=1:bottle(x,2.98+r.uniform(-.037,.044),z+.029,r.choice([teal,blue,green,brick]),r.uniform(.235,.344))
box('Firmă',(0,2.768,2.569),(3.37,.17,.596),oak,.023)
box('Email',(0,2.668,2.569),(3.281,.045,.505),teal,.013)
text('Hanul','HANUL ANCUȚEI',(0,2.638,2.58),.262,paper)
for s in [-1,1]:
    pattern('Romb',s*1.417,2.619,2.569,.23,.301,brass)
    for z in [2.364,2.772]:box('Dunga',(0,2.63,z),(3.142,.018,.009),gold)
box('Tejghea',(0,2.128,.515),(3.216,.633,1.03),wood[2],.02)
box('Blat',(0,2.1,1.061),(3.373,.778,.074),wood[4],.02)
for i in range(5):
    x=(i-2)*.618
    box('Panou',(x,1.798,.536),(.585,.046,.855),dark)
    box('Panou',(x,1.767,.536),(.51,.037,.77),wood[0])
    pattern('Sculptură',x,1.74,.536,.314,.446,oak)
for j,z in enumerate([.14,.94,1.052]):box('Profil',(0,1.701,z),(3.332,.079,.031),brass if j==2 else dark)
jug(-1.269,1.995,1.099,green)
bottle(.979,2.034,1.099,blue)
candle(1.34,1.962,1.1,.162)
candle(-.923,2.064,1.1)
light('Rafturi',(0,2.16,2.455),'ffac58',48,1.81,(0,3.12,1.66))
section('05 · Lăicere și bănci')
def rug(x,y,scale):
    def stitch(u,v,z,w,h,m,a=0):
        box('Țesătură',(x+u*scale,y+v*scale,z),(w*scale,h*scale,.0018),m,0,(0,0,a))
    box('Chilim',(x,y,.002),(2.92*scale,2.421*scale,.009),ruby)
    for s in [-1,1]:
        for i,m in enumerate([paper,teal,oak]):
            stitch(s*(1.412-i*.047),0,.007,.028,2.38,m)
            stitch(0,s*(1.164-i*.044),.007,2.83,.025,m)
        for k in range(-6,7):
            stitch(k*.197,s*.94,.008,.125,.125,teal,pi/4)
            stitch(k*.197,s*.94,.010,.082,.082,paper,pi/4)
            stitch(k*.197,s*.94,.012,.046,.046,red,pi/4)
        for k in range(-4,5):stitch(s*1.195,k*.189,.008,.089,.089,paper,pi/4)
        for j in range(42):stitch(s*1.498,-1.15+j*.056,.004,r.uniform(.066,.111),.023,paper)
    for j in range(-1,2):
        for i,m in enumerate([teal,oak,red,paper,ruby,teal,paper]):
            l=.499-.065*i;stitch(j*.722,0,.008+i*.002,l,l,m,pi/4)
rug(0,-.187,1)
def bench(x,y,L):
    box('Laviță',(x,y,.424),(.411,L,.069),wood[2],.013)
    box('Pernă',(x,y,.482),(.385,L-.044,.063),ruby,.026)
    for d in [-1,1]:
        box('Picior',(x,y+d*(L/2-.155),.21),(.371,.09,.399),dark,.01)
        box('Spătar',(x+math.copysign(.168,x),y+d*(L/2-.155),.687),(.079,.082,.698),post)
    for z in [.66,.879]:box('Spătar',(x+math.copysign(.164,x),y,z),(.068,L,.156),wood[3],.009)
for s in [-1,1]:
    x=2.815*s;y=-.433;bench(s*3.52,y,1.8)
    box('Masă',(x,y,.72),(.721,1.59,.082),wood[1],.011)
    for a in [-1,1]:
        for b in [-1,1]:box('Picior',(x+.285*a,y+.63*b,.348),(.09,.09,.69),dark)
    box('Ștergar',(x,y,.764),(.735,.338,.008),paper)
    for d in [-1,1]:
        for k in range(3):box('Dungă',(x,y+d*(.095+.022*k),.77),(.731,.009,.006),red,0)
    jug(x,y-.028,.77,blue);candle(x,y+.523,.766);bottle(x-.1,y-.52,.761,green)
