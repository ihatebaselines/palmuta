# Repoussé metal, cloisonné eyes and cut stones on all seven relics
section("Odoare")
emerald=mat("Malachit","089989",.39,.12,.43)
blood=mat("Granat","a90a23",.3,.12,.76)
ink=mat("Obsidian","09031b",.45,.09)
glint=mat("Scânteie","d5fff3",.16,.19,2.1)
def cab(x,y,z,R,m):
    return turn('Piatra',(x,y,z),[(-R*.5,R*.29),(0,R),(R*.34,R*.88),(R*.66,R*.53)],m,8,front)
for j,(x,y,z) in enumerate([(-7.474,-8.818,-3.2),(-9.157,11.917,3.6)]):
    # engraved acanthus mounts
    for a,h in [(.21,.138),(.495,.173),(.745,.136),(.911,.309)]:
        ring('Aur',(x,y,z+a),h,.009,gold,32)
    for k in range(12):
        a=k*pi/6
        pipe("Aripă",[(x+rad*cos(a),y+rad*sin(a),z+h) for rad,h in [(.209,.149),(.131,.291),(.172,.523),(.137,.729),(.286,.916)]],.008,brass)
    for d in [-1,1]:
        pipe('Corn',( (x+.27*d,y-.02,z+.988),(x+.141*d,y-.033,z+1.037),(x+.221*d,y-.01,z+1.207)),.018,brass)
    if j==0:
        z+=1.195
        disc("Scleră",(x,y-.091,z),.14,.043,emerald,36,front)
        for k in range(28):
            a=pi*k/14
            bar("Iris",(x+.05*sin(a),y-.119,z+.05*cos(a)),(x+.131*sin(a),y-.119,z+.131*cos(a)),.009,spirit if k%4 else mint)
            if k%2==0:
                bar("Raze",(x+.208*sin(a),y,z+.208*cos(a)),(x+.273*sin(a),y,z+.272*cos(a)),.009,gold)
                cab(x+.279*sin(a),y,z+.279*cos(a),.017,mint)
        cab(x,y-.134,z,.072,ink)
        cab(x-.029,y-.19,z+.033,.015,glint)
        for s in [-1,1]:
            pipe('Pleoapă',[(x+(i-4)*.078,y-.15,z+s*.154*sin(i*pi/8)) for i in range(9)],.023,gold)
        for a in range(5):cab(x+(a-2)*.033,y-.193,z-.013*abs(a-2),.009,mint)
    else:
        for i in range(20):
            a=2*pi*i/20
            cab(x+.173*cos(a),y-.021,z+1.195+.173*sin(a),.025,blood if i%2 else glint)
        cab(x,y-.083,z+1.406,.105,blood)
        for s in [-1,1]:bar('Gheară',(x,y-.056,z+1.374),(x+s*.093,y-.065,z+1.481),.018,gold)
for i in range(12):
    a=pi*i/6
    for h,rad in [(.052,.13),(.359,.135)]:
        disc("Granat",(-14.89+rad*cos(a),3.2+rad*sin(a),4.484+h),.013,.026,blood,8)
    pipe('Fir',[(-14.976+b*cos(a),6.25+b*sin(a),4.481+h) for h,b in [(.01,.17),(.134,.197),(.245,.168),(.329,.091)]],.004,brass)
for h,rad in [(.095,.059),(.148,.048),(.224,.073),(.318,.115),(.409,.146)]:
    ring("Smalț",(-14.89,3.2,4.484+h),rad,.009,emerald)
for j in range(9):disc('Galbeni',(-14.975+.071*cos(j*2.39),6.25+.083*sin(j*2.39),4.898+j*.004),.046,.012,gold,14)
for s in [-1,1]:
    pipe('Șnur',[(-14.89,6.25,4.81),(-14.743,6.25+s*.103,4.815),(-14.815,6.25+s*.149,4.723),(-14.766,6.25+s*.08,4.55)],.008,gold)
    for j in range(8):
        box("Glaf",(-14.222,-2.46+s*.355,-1.89+j*.101),(.034,.068,.084),wood[1],.008)
        disc("Incrustație",(-14.194,-2.46+s*.355,-1.89+j*.101),.024,.018,brass,8,(0,pi/2,0))
    pipe('Coroană',[(-14.174,-2.46+.33*s,-1.124),(-14.186,-2.46+.15*s,-1.034),(-14.181,-2.46,-1.149)],.018,brass)
    box('Toc',(-14.22,-2.46,-1.536+.401*s),(.049,.74,.042),oak)
for i in range(24):
    a=i*pi/12
    disc('Secundă',(-11.677,-5.603+.216*sin(a),-1.247+.216*cos(a)),.011,.023,brass,10,(0,pi/2,0))
for i in range(13):
    ring('Piele',(-12.94,-13.22,-1.836+.017*i),.063,.008,brass if i%4==0 else ruby,16)
cab(-12.94,-13.322,-2.16,.071,blood)
pattern('Cruce',-12.94,-13.338,-2.16,.159,.178,gold)
