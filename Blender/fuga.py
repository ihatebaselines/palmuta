# Separate props for the night run. Every collection has its game origin at zero.
from pathlib import Path
src=Path(__file__).parent
def read(name):return (src/(name+'.py')).read_text(encoding="utf-8-sig")
exec(read('build').split("for module in")[0])
exec(read('faur'))
exec(read('dulgher').split("section('Cheia')")[0])
sat=read('sat')
exec(sat.split('box("Miriște"')[0])
exec(sat[sat.index("def hipped"):sat.index("for i,(x,d,a,lit)")])
def model(k):
    section(k)
    pivots[k]=(0,0,0)
model("Berlina")
sc.name="Fuga pe uliță"
paint=mat("Vișină metalizată","9e2529",.42,.27)
metal=mat("Crom","cbd7df",.68,.22)
rubber=mat("Cauciuc","131621",.12,.74)
glass=mat("Parbriz","162d40",.38,.13)
high=mat("Fază lungă","fff2b5",.1,.19,7)
amber=mat("Semnal","ff5711",.18,.37,2.4)
# Front is -Y, aligned to the runner in Godot (+Z).
box("Prag",(0,0,.391),(1.6,3.985,.223),rubber,.092)
box("Caroserie",(0,0,.632),(1.671,4.089,.516),paint,.104)
box("Capotă",(0,-1.182,.895),(1.614,1.506,.096),paint,.053,(.036,0,0))
box("Portbagaj",(0,1.572,.87),(1.64,.886,.119),paint,.043)
def shell(name,w1,w2,a,b,c,d,z,h,m):
    v=[(s*x,y,t) for x,t,f,g in [(w1,z,a,b),(w2,h,c,d)] for s,y in [(-1,f),(1,f),(1,g),(-1,g)]]
    mesh(name,v,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m,bevel=.019)
shell("Geamuri",.79,.641,-.811,1.404,-.259,1.008,.86,1.459,glass)
box("Pavilion",(0,.38,1.477),(1.375,1.387,.089),paint,.041)
for s in [-1,1]:
    for k,j in [(-.778,-.274),(.294,.39),(1.381,.977)]:
        bar("Stâlp",(s*.776,k,.865),(s*.644,j,1.468),.061,paint)
    box("Oglindă",(.898*s,-.477,.988),(.231,.128,.131),paint,.042)
    for z in [.53,.851]:box("Listel",(.84*s,0,z),(.015,3.883,.021),metal)
    for y in [.116,1.014]:box("Mâner",(.838*s,y,.75),(.041,.177,.04),metal,.009)
    for y in [-1.273,1.293]:
        for x,radius,w,m in [(.79,.324,.208,rubber),(.902,.197,.028,metal),(.918,.159,.02,iron),(.944,.078,.018,metal)]:
            disc("Roată",(s*x,y,.326),radius,w,m,32,(0,pi/2,0),.012)
        for i in range(8):
            disc("Prezon",(s*.935,y+.109*sin(i*pi/4),.327+.109*cos(i*pi/4)),.02,.022,metal,12,(0,pi/2,0))
    box("Aripă",(.74*s,-1.245,.893),(.039,1.488,.052),metal,.016)
    box("Stop",(.625*s,2.044,.702),(.313,.045,.147),amber,.016)
    for x in [.511,.695]:
        for i,m in enumerate([iron,metal,high]):
            disc("Far",(x*s,-2.047-.021*i,.738),.104-.012*i,.041,m,32,front)
    box("Semnal",(.621*s,-2.076,.542),(.241,.037,.053),amber,.008)
    for k in range(2):bar("Ștergător",(s*.327,-.797,.932),(s*.325-.309,-.68,1.051),.015,iron)
for s in [-1,1]:
    box("Bară",(0,2.067*s,.42),(1.757,.147,.122),metal,.041)
    box("Tampon",(0,2.133*s,.409),(1.667,.037,.035),rubber)
box("Radiator",(0,-2.067,.703),(.821,.076,.279),black,.016)
for k in range(7):box("Grilaj",(0,-2.112,.585+k*.038),(.779,.021,.012),metal)
pattern("Semn",0,-2.147,.701,.11,.152,gold)
box("Placă",(0,-2.177,.432),(.552,.024,.137),white,.008)
text("Număr","SV  21  IAN",(0,-2.195,.438),.085,black)
model("Casa")
pivots["Case"]=(0,0,0)
hut(3,0,0,0,True)
for j in range(9):box("Scândură",(-.452+j*.113,-1.876,1.415),(.108,.065,1.856),wood[j%4])
ring("Ciocan",(.307,-1.971,1.459),.088,.017,brass,24,7,front)
box("Broască",(.301,-1.94,1.351),(.116,.055,.285),iron,.009)
disc("Cheie",(.301,-1.974,1.274),.019,.032,black,16,front)
for s in [-1,1]:
    for i in range(4):pattern('Brâu',s*(.46+.408*i),-2.932,2.595,.154,.135,oak)
box("Adresă",(0,-2.922,2.589),(.487,.05,.255),teal,.021)
text("Adresă","21",(0,-2.962,2.59),.186,white)
# Curving, free-running stretch of the village, generated in metres.
pivots['Case']=(-0.,0.,0.)
cols['Acasa']=cols.pop('Case')
cols['Acasa'].name='Acasa'
pivots['Acasa']=(0,0,0)
model('Serpentine')
def center(d):
    edge=max(0,min(1,(d-11)/13,(175-d)/15))
    return (7.5*sin((d-15)*.126)+1.62*sin(d*.238))*edge*edge*(3-2*edge)
box("Câmp",(0,-91,-.12),(132,223,.2),verge,0)
for band in [-1,0,1]:
    v=[];f=[]
    for i in range(411):
        d=-9+i*.5
        a,b=(-4.29,-3.15) if band<0 else ((3.15,4.29) if band>0 else (-3.15,3.15))
        for w in [a,b]:
            x=center(d)+w+.141*sin(d*.8)
            v.append((x,-d,0))
        if i:f.append((i*2-2,i*2,i*2+1,i*2-1))
    mesh("Uliță",v,f,mud if not band else verge)
for k in range(262):
    d=r.uniform(0,177)
    puddle=disc("Apă",(center(d)+r.uniform(-2.836,2.836),-d,.002),1,.002,pond,9,b=0)
    puddle.scale=(r.uniform(.035,.22),r.uniform(.193,.619),1)
for s in [-1,1]:
    def fence(d):return center(d)+s*4.244
    for i in range(96):
        d=i*1.874
        p=fence(d)
        bar("Par",(p,-d,-.083),(p,-d,1.116),.124,wood[i%5])
        for h in [.269,.569,.886]:
            bar("Gard",(p,-d,h),(fence(d+1.874),-d-1.874,h+.008),.144,wood[i%5])
        if i%7==(0 if s==1 else 3):
            bar("Strajă",(p,-d,1.01),(p,-d,2.679),.119,post)
            bar("Cârlig",(p,-d,2.678),(p-s*.513,-d,2.678),.068,iron)
            bar("Cârlig",(p,-d,2.269),(p-s*.427,-d,2.678),.052,iron)
            felinar(p-s*.48,-d,2.363)
    for i in range(11):
        d=5+i*15.3+3*s
        # place farmsteads back from the tightest bends
        cx=s*max(s*center(d+k) for k in range(-5,6))+s*8.227
        hut(i,cx,d,-s*pi/2,i%5!=1)
        section('Serpentine')
        for q in range(2):
            x=fence(d)+s*(.682+q*.261)
            box('Lemn',(x,-d+1.017*q,.313),(.42,1.233,.625),wood[1])
    for i in range(16):
        d=i*11.-2.
        if i%2:continue
        x=fence(d)
        bar("Stâlp",(x,-d,.0),(x,-d,6.917),.184,post)
        box("Fire",(x,-d,6.521),(1.386,.087,.089),wood[0])
        for dx in [-.483,.431]:
            pipe('Fir',[(x+dx,-d,6.67),((x+fence(d+22))*.5+dx,-d-11,5.132),(fence(d+22)+dx,-d-22,6.67)],.018,iron)
exec(sat[sat.index("vv=[];ff=[]",sat.index("section('Codrul')")):sat.index("for side in [-1,1]:",sat.index("def oak_tree"))])
for s in [-1,1]:
    for j in range(27):
        d=4+j*6.32+r.random()*2
        oak_tree(center(d)+s*r.uniform(4.986,6.32),d,r.uniform(.81,1.58),3)
    for j in range(46):
        oak_tree(s*r.uniform(16,26),r.uniform(-10,189),r.uniform(1.44,2.432),2)
for j in range(15):oak_tree(-27+j*3.8,186+r.uniform(0,6),2,3)
mesh("Livadă",vv,ff,bark)
for m,count in [(meadow,10240),(russet,2164)]:
    vv=[];ff=[]
    for j in range(count):
        d=r.uniform(3,180)
        x=center(d)+r.choice([-1,1])*r.uniform(3.21 if m==meadow else .46,4.25)
        n=len(vv)
        vv.extend([(x-.043,-d,.006),(x+.032,-d,.015),(x+r.uniform(-.135,.121),-d+.105,r.uniform(.046,.377) if m==meadow else .015)])
        ff.append((n,n+1,n+2))
    mesh("Fân",vv,ff,m)
model("Legamant")
disc("Peceți",(0,.036,.014),.249,.055,teal,32,front)
for j in [1,2,3]:ring("Za",(0,0,.076),.048*j,.011,gold,24,6,front)
disc("Inimă",(0,0,.072),.049,.011,amber,12,front)
box("Cheie",(0,-.013,-.118),(.042,.041,.218),gold,.011)
for z in [-.164,-.211]:box("Dinte",(.041,-.015,z),(.094,.048,.026),brass)
model("Sigiliu")
for i in [-1,1]:
    bar("Pază",(-.459,0,-.269*i),(.459,0,.269*i),.093,iron)
disc("Pecete",(0,-.064,0),.145,.046,ruby,18,front)
pattern("Gaj",0,-.094,0,.126,.185,gold)
model("Friza")
box("Spate",(-14.516,-2.46,-1.544),(.312,1.517,1.72),wood[2],.023)
for k in [-1,1]:
    box("Muchie",(-14.33,-2.46+k*.693,-1.544),(.089,.107,1.72),oak,.008)
    pattern("Romb",-14.51,-3.246,-1.54+k*.321,.177,.256,brass)
box("Cornișă",(-14.47,-2.46,-.697),(.538,1.663,.077),oak,.017)
actor=None
exec(read('patina'))
exec(read('export').replace('Hanul-lui-Purcar','Fuga'))
