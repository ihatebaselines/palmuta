# Pălmuța — sala lăutarilor, tezaurul, podul și camerele călătorilor.
section("Foisor")
def roata(x,y,z,R):
    for k in range(12):
        a=k*pi/6
        bar("Rază",(x+.28*R*cos(a),y,z+.28*R*sin(a)),(x+.84*R*cos(a),y,z+.84*R*sin(a)),.105*R,oak)
    for k in [1,.88,.25]:ring("Soare",(x,y,z),k*R,.044*R,brass,24,5,front)
    disc("Miez",(x,y,z),.221*R,.041,gold,16,front)
section("Crama")
# Two robust arches on piers, with separate voussoirs
def vault(x,y,z,R,H,wide,depth):
    for i in range(19):
        pts=[]
        for yy in [y-depth/2,y+depth/2]:
            for a,q in [(i+.02,0),(i+.98,0),(i+.98,1),(i+.02,1)]:
                u=a*pi/19
                pts.append((x+(R+q*wide)*cos(u),yy,z+(H+q*wide)*sin(u)))
        mesh("Bolțar",pts,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],brick if i%4 else clay,bevel=.007)
def barrel(x,y,z,s=1):
    b=turn('Butoi',(x,y,z),[(0,.354),(.15,.385),(.568,.436),(.978,.392),(1.146,.354)],wood[2],16)
    b.scale=(s,s,s)
    for a,b in [(.096,.38),(.37,.42),(.81,.422),(1.027,.387)]:disc('Cerc',(x,y,z+a*s),b*s,.041*s,iron,16)
    for k in range(10):
        a=k*pi/5
        bar('Doagă',(x+.381*s*cos(a),y+.381*s*sin(a),z+.11*s),(x+.431*s*cos(a),y+.431*s*sin(a),z+.57*s),.012,post,k=0)
def ledge(x,y,z,w,txt,side=1):
    box('Tăbliță',(x,y,z),(w,.074,.294),teal,.021)
    text('Nume',txt,(x,y-.044*side,z),.139,paper,(pi/2,0,0 if side>0 else pi))
    for k in [-1,1]:box('Galon',(x,y-.041*side,z+k*.124),(w-.041,.015,.014),brass)
Z=-3.2
box("Lespezi",(-11,-12.855,Z-.1),(12.218,10.15,.202),stone)
box("Boltă",(-11,-12.86,-.342),(12.225,10.15,.13),dark)
for x in [-17,-5]:
    box("Piatră",(x,-12.889,-1.746),(.211,10.185,2.916),stone)
for x in [-14.519,-7.42]:box("Zid",(x,-7.908,-1.746),(4.993,.16,2.916),stone)
for x,w in [(-12.436,9.13),(-5.561,1.13)]:box("Zid",(x,-17.852,-1.746),(w,.16,2.916),stone)
for i in range(15):box('Grindă',(-11,-8.04-i*.686,-.464),(11.87,.162,.148),wood[i%4])
for y in [-9.39,-12.716,-15.99]:
    for x in [-16.79,-13,-9,-5.21]:
        for z,h,w,m in [(.19,.38,.54,stone),(1.079,1.51,.344,brick),(1.816,.214,.532,stone),(2.294,.915,.341,brick)]:
            box('Stâlp',(x,y,Z+z),(w,w,h),m,.014)
        for h in [.369,1.72,1.922]:box('Cornisă',(x,y,Z+h),(.551,.519,.052),wood[1])
        if x in [-13,-9]:
            box('Talpă',(x,y+.289,-1.851),(.294,.338,.075),post)
            felinar(x,y+.28,-1.811)
    for x in [-14.902,-11,-7.096]:vault(x,y,-1.318,1.751 if x!=-11 else 1.842,.644,.178,.354)
for x in [-16.341,-5.651]:
    for j in range(7):
        y=-8.636-j*1.377
        barrel(x,y,Z,1.19 if j%2 else 1)
        if j%2==0:jug(x,y,Z+1.15,green)
        else:candle(x,y,Z+1.373,.218)
# Deep bottle stalls at either side of the entrance
for x in [-14.45,-7.47]:
    box("Fund",(x,-8.112,-1.74),(3.888,.16,2.722),post)
    for s in [-1,0,1]:box('Ramă',(x+s*1.867,-8.32,-1.73),(.136,.485,2.688),wood[2])
    for h in range(4):
        z=Z+.301+h*.48
        box('Raft',(x,-8.329,z),(3.846,.474,.068),dark,.008)
        for k in range(-8,9):
            if k==0 or r.random()<.2:continue
            bottle(x+k*.207,-8.37,z+.035,r.choice([green,teal,blue,ruby]),r.uniform(.246,.364))
    ledge(x,-8.535,-.862,2.76,"BUTOAIE DE PRUNĂ" if x< -11 else "VINUL CASEI")
# Cellar stage
box("Scenă",(-11,-16.932,Z+.147),(3.999,1.711,.294),wood[4])
for j in range(21):box("Scândură",(-12.901+j*.19,-16.921,Z+.30),(.185,1.71,.053),wood[j%4])
for i in range(26):
    x=-12.94+i*.155
    disc("Draperie",(x,-17.612,-1.834),.098,2.67,ruby if i%2 else red,10)
box('Chilim',(-11,-17.462,-1.826),(2.997,.042,2.456),teal)
for s in [-1,1]:
    for z in [-2.49,-1.81,-1.13]:pattern('Floare',-11+s*1.241,-17.423,z,.374,.47,brass)
    candle(-11+s*1.597,-16.302,Z+.326,.347)
roata(-11,-17.399,-1.68,.707)
ledge(-11,-16.409,-.82,2.098,'TARAFUL',-1)
for x in [-14.881,-7.274]:
    for y in [-11.214,-14.301]:
        disc('Masă',(x,y,Z+.77),.662,.074,wood[2],24)
        turn('Picior',(x,y,Z),[(0,.382),(.127,.278),(.242,.107),(.703,.125),(.75,.35)],post,12)
        disc('Milieu',(x,y,Z+.812),.426,.008,ruby,18)
        jug(x-.24,y,Z+.816,green)
        candle(x+.18,y,Z+.817,.211)
for h,m,w in [(0,ruby,2.304),(.003,oak,2.149),(.006,teal,2.099)]:
    box("Alergător",(-11,-12,Z+.008+h),(w,7.976,.009),m)
for k in range(7):
    for i,m in enumerate([oak,ruby,teal,brass]):
        a=.72-.171*i
        box("Zestre",(-11,-8.833-1.071*k,Z+.022+.003*i),(a,a,.005),m,0,(0,0,pi/4))
# Rare bottles and secret panel
for x in [-15,-7]:
    box('Toc',(x,-17.751,-.829),(1.975,.171,.57),post)
    for s in [-1,1]:box('Stâlp',(x+s*.928,-17.74,-2.083),(.156,.206,2.236),dark)
for j in range(3):
    box('Poliță',(-15,-17.427,Z+.36+j*.651),(2.186,.602,.11),wood[1])
    box('Rebord',(-15,-17.12,Z+.36+j*.651),(2.198,.041,.046),brass)
ledge(-15,-17.182,-.856,2.281,"REZERVA HANULUI",-1)
section("Dop")
pivots["Dop"]=(-7.875,-17.782,Z)
box('Spate',(-7,-17.801,-2.055),(1.764,.148,2.288),stone)
disc('Butoi',(-7,-17.672,-1.991),.838,.22,wood[2],24,front)
for u in [.72,.829]:ring('Cerc',(-7,-17.541,-1.991),u,.036,iron,32,6,front)
roata(-7,-17.527,-1.991,.49)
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
roata(-7,-21.637,-1.435,.534)
section("Mansarda")
room_shell(-11,10.155,3.6,6.34,4.647,wall)
for x,w in [(-13.078,2.186),(-8.842,1.986)]:box("Var",(x,7.919,4.97),(w,.152,2.814),wall)
for x,w in [(-12.981,2.36),(-9.023,2.38)]:box("Var",(x,12.473,4.97),(w,.176,2.814),wall)
for x in [-12.968,-9.032]:
    for y in [8.52,10.778]:
        box("Pat",(x,y,3.816),(2,1.083,.424),wood[2],.03)
        box("Saltea",(x,y,4.066),(1.988,1.074,.167),paper,.054)
        box("Plapumă",(x,y,4.171),(1.193,1.081,.162),teal if y<10 else ruby,.041)
        for j in [-1,1]:
            box("Dantelă",(x+j*.47,y,4.259),(.058,1.071,.019),oak)
        box("Pernă",(x+.712*(-1 if x<-11 else 1),y,4.214),(.446,.871,.233),white,.075)
    box("Noptieră",(x,9.584,3.958),(.71,.61,.702),dark)
    felinar(x,9.584,4.316)
    plate(x,12.376,5.417,.28,blue)
box('Chilim',(-11,10.157,3.615),(1.458,4.621,.028),ruby)
for i in range(7):
    for j,m in enumerate([paper,teal,clay]):
        a=.387-.101*j
        box('Motiv',(-11,8.243+i*.649,3.636+j*.004),(a,a,.005),m,0,(0,0,pi/4))
ledge(-10.979,7.93,6.025,2.013,"IV   CĂLĂTORII")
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
section("Incaperi")
ledge(-10.899,-3.504,-.779,1.936,"BAIE    ·    CRAMĂ",-1)
for j in range(2):
    box('Prosop',(-13.14,-3.359+j*.029,-1.974),(.633,.037,.89-j*.153),paper if j else blue)
    for k in range(4):box('Broderie',(-13.14,-3.306,-2.336+.026*k),(.62,.016,.014),red if k%2 else blue)
# The grating itself is on the swinging door. Anchor points left in masonry
for s in [-1,1]:
    ring("Verigă",(-14.307,.83+s*.616,4.963),.145,.021,iron,24,7,(0,pi/2,0))
    for j in range(9):ring("Lanț",(-14.21+.047*j,.83+s*.616,4.824-.083*j),.051,.012,iron,12,5,(0,pi/2 if j%2 else 0,0))
for p,c,a in [((-11,-11,-1.33),'ffad51',84),((-11,-15.31,-1.204),'ffb560',123),((-15,-16.53,-1.273),'48b9cf',34),((-7,-20,-1.457),'46efaf',99),((-11,10,5.7),'ffc67a',68),((-11,14,5.7),'fbb345',73)]:light("Taină",p,c,a,.43)
