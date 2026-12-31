# New defended gate and inner courtyard, in metres
section("Foisor")
def wall_x(a,b,y,z,h,m=wall,d=.18):
    box("Zid",((a+b)/2,y,z+h/2),(b-a,d,h),m,.006)
def wall_y(a,b,x,z,h,m=wall,d=.18):
    box("Perete",(x,(a+b)/2,z+h/2),(d,b-a,h),m,.006)
def plaque(x,y,z,label,w,angle=0,size=.15):
    box("Însemn",(x,y,z),(w,.079,.335),teal,.021,(0,0,angle))
    for j in [-1,1]:box("Muchie",(x,y,z+j*.144),(w,.086,.016),gold,.004,(0,0,angle))
    text("Literă",label,(x+.053*sin(angle),y-.053*cos(angle),z),size,paper,(pi/2,0,angle))
hipped((0,2.1,7.01),25.419,13.4,4.211,shingle,.26)
for s in [-1,1]:
    wall_x(min(s*1.206,s*11.88),max(s*1.206,s*11.88),-8.345,0,4.367,stone,.42)
    box("Cosoroabă",(s*6.54,-8.544,4.255),(10.753,.47,.329),post)
    for j in range(10):
        box("Crenel",(s*(2.44+j*.978),-8.347,4.659),(.58,.448,.605),flint)
    for j in [3.8,5.55,9.97]:
        x=s*j
        panes(x,-8.598,2.058,1.06,1.681,0,honey)
        vault(x,-8.647,2.981,.593,.385,.168,.295)
        box("Cornișă",(x,-8.636,.722),(1.643,.367,.167),post)
    x=s*7.837
    turn("Bastion",(x,-8.6,0),[(0,1.823),(.41,1.811),(.77,1.504),(5.163,1.504),(5.85,1.784),(6.126,1.784)],flint,12)
    for h in [.66,4.967,5.815,6.14]:disc("Foișor",(x,-8.6,h),1.822 if h>5.1 else 1.601,.151,wood[1],12)
    for j in range(12):
        a=j*pi/6
        xx=x+1.54*sin(a); yy=-8.6-1.54*cos(a)
        box("Luminator",(xx,yy,4.092),(.249,.082,.828),honey,.015,(0,0,a))
        box("Stâlp",(xx,yy,6.632),(.132,.134,1.211),post,.007,(0,0,a))
    disc("Prispă",(x,-8.6,6.612),1.349,.95,honey,12)
    turn("Turlă",(x,-8.6,7.129),[(0,2.057),(.39,1.434),(2.93,.079)],shingle,12)
    disc('Vârf',(x,-8.6,10.22),.051,1.041,gold,8)
    for j in range(8):
        box("Flamură",(x+.08*j+.04,-8.6+.15*sin(j*.69),10.468+.056*sin(j)),(.09,.04,.367-j*.028),ruby)
    spindle(s*1.518,-8.831,.0,4.23)
    felinar(s*1.582,-9.084,1.897)
    garland(s*2.351-.375,-8.883,3.349,9)
    wall_y(-8.23,-3.49,s*10.,0,4.42,post)
    tapestry(s*2.41,-8.696,1.901,1.22,1.987)
    for bottom,top in [(0,1.051),(3.021,7.)]:
        box("Perete",(s*5.886,-3.61,(bottom+top)/2),(10.51,.19,top-bottom),wall)
    for a,b in [(.631,1.717),(3.283,3.717),(5.283,5.717),(7.283,7.717),(9.283,11.141)]:
        box("Pilas­tru",(s*(a+b)/2,-3.61,2.036),(b-a,.19,1.97),wall)
    for xw in (2.5,4.5,6.5,8.5):
        for d in (-1,1):box("Toc",(s*xw+.77*d,-3.61,2.036),(.062,.366,2.051),post)
    for x1 in [2.38,4.985,7.421,9.444]:
        panes(x1*s,-3.779,5.467,1.431,1.716,0,honey)
        spindle(x1*s,-3.95,3.351,3.531)
    for y in [-7.957,-3.94]:
        for dx in ([1.496,3.22] if y< -5. else [1.352]):
            felinar(dx*s,y,2.431)
            bar("Consolă",(dx*s,y,2.799),(dx*s,y,3.525),.014,iron)
    bar("Braț",(s*1.582,-9.084,2.249),(s*1.582,-8.747,2.249),.023,iron)
    for j in range(6):box("Corbel",(s*(1.241+.139*j),-8.81,3.938-.133*j),(.202,.28,.282),oak)
wall_x(-1.32,1.32,-8.336,2.59,2.74,flint,.419)
vault(0,-8.585,2.401,1.261,.655,.24,.418)
hipped((0,-8.41,5.23),6.951,2.938,2.009,shingle,.182)
for j in range(17):box("Parapet",((j-8)*.329,-8.601,4.703),(.306,.64,.911),wood[j%3])
for v in [4.127,5.028]:box("Bandă",(0,-8.957,v),(5.932,.208,.168),oak)
box("Pisanie",(0,-8.944,3.584),(4.696,.224,.913),dark,.069)
text("Pisanie","HANUL LUI PURCAR",(0,-9.07,3.549),.371,paper)
for side in [-1,1]:
    roata(side*2.012,-9.086,3.561,.244)
    shield(1.47*side,-9.067,2.692,.65,teal)
    for j in range(6):disc("Țintă",(side*(.21+j*.376),-9.062,3.924),.023,.022,brass,10,front)
section("Curtea")
box("Piatră de râu",(0,-5.941,-.087),(20,4.91,.176),stone)
box("Alee",(0,-5.865,.012),(2.557,4.669,.017),wood[1])
wall_x(-.69,.69,-3.61,2.452,4.62,wall)
vault(0,-3.744,2.34,.73,.302,.178,.228)
for j in [-1,1]:
    spindle(j*.916,-3.91,0,3.651)
    roata(j*1.428,-3.773,1.587,.28)
    box("Grindă",(j*5,-3.948,3.516),(10,.298,.276),dark)
    wall_y(-8.26,-3.566,j*1.284,0,1.025,post,.115) if j<0 else None
for i in range(6):barrel(-3.29-i*.883,-4.203,0,.855)
def door_panels(x,y,z,w,h,depth,tone):
    for sign in (-1,1):
        for v in [-1,1]:
            box("Montant",(x+v*w*.429,y+sign*depth,z+h*.5),(w*.123,.065,h-.036),wood[2],.01)
            for alt in (0,1):
                d=(.304 if not alt else .68)*h
                u=x+v*.188*w
                for j,(m,k) in enumerate([(dark,0),(oak,.034),(brass,.053),(wood[(tone+1)%4],.064)]):
                    box("Tăblie",(u,y+sign*(depth+.009*j),z+d),(.34*w-k,.035,.317*h-k),m,.009)
        for t in (.116,.496,.87):box("Traversă",(x,y+sign*(depth+.01),z+t*h),(.772*w,.059,.089),oak,.009)
        u=x+(-1 if y>10 else 1)*.321*w
        disc("Șild",(u,y+sign*(depth+.049),z+1.079),.078,.017,iron,14,front)
        ring("Guler",(u,y+sign*(depth+.06),z+1.079),.059,.006,brass,18,5,front)
        disc("Piron",(u,y+sign*(depth+.082),z+1.079),.025,.06,bronze,14,front)
        ring("Bătător",(u,y+sign*(depth+.099),z+.995),.088,.013,brass,32,7,front)
for name,y,w,h in [("Poarta",-8.28,2.398,2.57),("Intrare",-3.61,1.319,2.44)]:
    section(name)
    pivots[name]=(-w/2,y,0)
    for j in range(11):box("Scândură",(-w/2+w/11*(j+.5),y,h/2),(w/11-.003,.131,h),wood[(j+1)%3])
    door_panels(0,y,0,w,h,.067,3)
    for s in [-1,1]:
        for z in [.17,2.273]:
            box("Fier",(0,y+s*.077,z),(w,.031,.091),iron)
            for k in range(7):disc("Țintă",((k-3)*w/7,y+s*.096,z),.023,.023,gold,10,front)
            for d in (-1,1):
                slim("Balama",[(-w*.464+u,y+s*.109,z+v*d) for u,v in [(0,.0),(.137,.015),(.248,.104),(.21,.173),(.143,.132),(.181,.117)]],.017,iron)
            box("Balama",(-.463*w,y+s*.107,z),(.067,.041,.217),iron,.009)
        for t in (.304,.68):
            for d in (-1,1):inlay("Nuc",(d*.188*w,y+s*.114,t*h),.34*w-.074,.317*h-.081,pi if s>0 else 0)
section("Grajd")
straw=mat("Fân","cc8835",rough=.91)
wine=mat("Bordeaux","810a0a",rough=.21,glow=.22)
box("Șură",(6.593,-5.916,3.421),(7.161,4.706,.284),dark)
for j in [-1,1]:
    wall_y(-5.029 if j>0 else -8.191,-3.583 if j>0 else -6.841,3.31,0,3.29,post)
    spindle(3.229,-5.941+j*.962,0,3.316)
wall_y(-8.259,-3.662,9.48,0,3.551,dark)
box("Prindere bilet",(9.279,-5.854,1.607),(.101,.526,.532),wood[1],.021)
for x in [4.422,6.342,8.398]:
    box("Căprior",(x,-5.913,3.127),(.211,4.568,.171),post)
    for j in range(3):box("Balot",(x,-7.532,.254+j*.339),(1.489,.894,.33),straw,.054)
    bar("Grilaj",(x,-7.161,1.031),(x+1.032,-7.161,1.031),.09,post)
    for i in range(48):
        xx=x+r.uniform(-.731,.762);yy=r.uniform(-7.363,-6.69)
        box("Fân",(xx,yy,.031),(.016,.257,.012),straw if i%2 else oak,0,(0,0,r.uniform(-1.2,1.2)))
    for v in [-1,1]:
        bar("Iesle",(x+v*.739,-6.887,.035),(x+v*.739,-6.887,1.44),.111,dark)
    for h in (.388,.81,1.215):box("Iesle",(x,-6.893,h),(1.54,.114,.091),wood[1])
    for u in range(7):bar("Grătar",(x+.186*(u-3),-6.904,.378),(x+.186*(u-3),-7.131,.792),.047,oak)
for peg in [3.51,5.5,7.5]:bridle(peg)
hemp=mat("Cânepă","bb8651",rough=.91)
def skein(path):
    for j in range(3):
        q=[]
        for i,p in enumerate(path):
            tangent=(Vector(path[min(len(path)-1,i+1)])-Vector(path[max(0,i-1)])).normalized()
            a=tangent.cross(Vector((0,1,0))).normalized()
            b=tangent.cross(a)
            t=2*pi*j/3+i*1.17
            q.append(Vector(p)+.009*(a*cos(t)+b*sin(t)))
        o=pipe("Toron",q,.009,hemp if j!=2 else oak)
        o.data.resolution_u=2;o.data.bevel_resolution=0
ring("Verigă",(6.323,-5.84,3.019),.073,.014,iron,24,6,front)
for k in range(4):
    skein([(6.323+(.219+k*.019)*sin(j*pi/42),-5.839-.022*k+.013*cos(j*pi/42),2.407+(.513+k*.012)*cos(j*pi/42)) for j in range(85)])
skein([(6.318+.04*sin(.112*i),-5.89,3.023-.015*i) for i in range(19)])
skein([(6.614+.064*sin(.07*i),-5.91,2.48-.015*i) for i in range(88)])
for j in range(7):ring("Legătură",(6.323,-5.875,2.72+j*.02),.211,.014,hemp,28,5).scale.y=.483
for s in [-1,1]:
    roata(9.143,-5.87+1.25*s,.591,.582,-pi/2)
    box("Cală",(9.139,-5.87+1.25*s,.058),(.339,.468,.116),dark,.018)
light("Strajă",(6.312,-5.821,2.476),"ffac4a",122,.52)
