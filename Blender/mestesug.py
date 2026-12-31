# Joinery and ceramic details on the four landings, cellar, bath, attic, vault and gaol
# The opaque rug must write depth even where the table behind an actor shares one GLB surface.
bs=carpet.node_tree.nodes.get('Principled BSDF')
for l in list(bs.inputs['Alpha'].links):carpet.node_tree.links.remove(l)
bs.inputs['Alpha'].default_value=1
aqua=mat('Smalț azuriu','337f88',.18,.19)
silverglass=mat('Oglindă veche','528287',.61,.12,.17)
glassblue=mat('Lună','638eff',.13,.27,.87)
for s in [1,-1]:
    section('PridvorSus' if s==1 else 'PridvorJos')
    y0=.83 if s==1 else -2.46
    z0=3.6 if s==1 else -3.2
    for t in range(20):
        x=-4.277-.28*t
        z=z0*(t+1)/20
        panel('Țol pe scară',(x,y0,z+.013),.856,.276,carpet,(0,0,pi/2))
        box("Țintă",(x+.133*s,y0,z-.087),(.038,.886,.13),ruby if s==1 else teal)
        for q in [-1,1]:
            box('Fir',(x,y0+q*.449,z+.014),(.275,.015,.013),brass)
            if t%2==0:
                turn('Fus',(x+.135,y0+q*.78,z-.144),[(.04,.054),(.133,.065),(.325,.037),(.417,.064),(.472,.039),(.729,.047),(.815,.074),(.863,.039)],wood[2],8)
    for t in range(3):
        x=-5.49-1.552*t
        z=z0*((-x-4.1)/5.63)
        for a in [-1,1]:
            box('Picior de lampă',(x,y0+a*.84,z+1.411),(.255,.206,.075),wood[2])
            if t!=1:felinar(x,y0+a*.829,z+1.45)
            else:jug(x,y0+a*.836,z+1.452,blue,.58)
        light('Lumină de scară',(x,y0,z+1.884),'ef8333',27)
    for h in range(8):
        y=y0+s*(1+h*.61)
        if s<0 and h>6:continue
        for k in range(5):
            box('Lambriu',(-9.978,y+s*k*.122,z0+.562),(.083,.116,.843),wood[(h+k)%4])
        if h%3==1:
            tapestry(-10.022,y,z0+1.776,1.144,1.357,-pi/2)
            box('Vergea',(-10.029,y,z0+2.455),(.046,1.306,.046),brass)
    if s<0:
        for i in range(4):panel('Cergă',(-10.82,-2.61-i*1.468,z0+.009),1.288,1.45,carpet)
        for y in [-3.61,-6.76]:
            for x in [-11.842,-10.03]:
                box('Zid',(x,y,-2.14),(.21,.236,2.127),brick)
                for z in [-3.062,-1.23]:box('Capitel',(x,y,z),(.32,.33,.2),stone)
            vault(-10.936,y,-1.161,.858,.476,.152,.246)
# Copper bath, alcove lamps, soap and a dressing mirror with inlaid rosettes.
section('Spalator')
box('Argint',(-14.269,-2.46,-1.536),(.037,.734,.82),silverglass)
for s in [-1,1]:
    x=-14.072;y=-2.46+s*.656
    box('Poliță',(x,y,-1.978),(.372,.227,.072),dark)
    felinar(x,y,-1.936)
    for i in range(14):
        box('Mozaic',(-14.226,-2.46+s*.423,-2.02+i*.074),(.038,.056,.056),gold if i%2 else blue,.002,(pi/4,0,0))
    for j in range(5):
        for i in range(11):
            x=-14.308+i*.188
            box('Faianță',(x,-2.46+s*.927,-3.077+j*.198),(.185,.044,.193),aqua if (i+j)%2 else white)
            if j in [1,4]:box('Mugur',(x,-2.46+s*.891,-3.076+j*.198),(.097,.024,.097),blue,.003,(0,pi/4,0))
for i in range(3):
    box('Săpun',(-14.078,-2.064,-2.398+i*.034),(.142,.088,.034),[white,clay,white][i],.012)
box('Lemn',(-12.765,-3.291,-2.594),(.628,.297,1.08),dark,.018)
for i in range(4):box('Prosop',(-12.765,-3.281,-2.014+i*.076),(.597,.288,.074),satin if i%2 else teal,.032)
section('Temnita')
# Moonlight behind bars, iron chain and chiselled prisoner tally.
for j in range(8):
    for i in range(7):
        box('Bolovan',(-14.421,.018+.264*j,3.8+i*.365),(.071,.257,.354),stone if (i+j)%4 else brick,.009)
box('Lucarnă',(-14.36,.836,5.447),(.075,1.252,1.01),glassblue)
for j in range(8):disc('Gratii',(-14.275,.274+j*.163,5.451),.029,1.075,iron,9)
for z in [4.951,5.955]:box('Grindă',(-14.243,.835,z),(.102,1.423,.105),dark)
for i in range(17):
    q=i%5
    box('Răboj',(-13.964+.071*i,.0,5.084),(.018,.021,.229),paper,.001,(0,.12,0)) if q<4 else box('Răboj',(-14.142+.071*i,.0,5.077),(.333,.02,.02),paper,.001,(0,-.24,0))
Z=-3.2
section("CramaMare")
for y in [-10.54,-14.258]:
    wagonlight(-11,y,-.934,.537)
    for x in [-15,-7]:
        wagonlight(x,y,-.925,.371)
for y in [-9.39,-12.716,-15.99]:
    for x in [-13,-9]:
        for h in [0,.291,.582,.873,1.164]:
            box('Asiză',(x,y,-2.733+h),(.372,.372,.075),clay,.005)
        for q in [-1,1]:box('Broderie',(x+q*.123,y+.183,-2.287),(.028,.014,1.11),brass)
for x in [-16.806,-5.195]:
    for j in range(3):
        tapestry(x,-10.104-j*3.019,-1.413,2.489,1.28,pi/2 if x< -11 else -pi/2)
for x in [-14.881,-7.274]:
    for y in [-11.214,-14.301]:
        for s in [-1,1]:
            turn('Scăunel',(x+.862*s,y,Z),[(0,.182),(.044,.17),(.142,.092),(.389,.081),(.426,.231),(.504,.233)],wood[3],12)
            disc('Perină',(x+.862*s,y,Z+.529),.199,.054,teal,14)
            turn('Farfurie',(x+.09,y+s*.357,Z+.821),[(0,.063),(.038,.133),(.049,.127),(.012,.062)],white,18)
for x in [-12.82,-9.18]:
    for k in range(4):candle(x+.092*k-.154,-16.279,-2.88,.124+.06*k)
for s in [-1,1]:
    for k in range(6):
        x=-11+s*(.278+.246*k)
        h=-.652-.098*k
        bar("Draperie",(x,-17.251,h),(x,-17.245,h+.231),.26,ruby,k=.012)
        disc("Ciucure",(x,-17.218,h-.065),.028,.138,gold,9)
section('CatulDeSus')
for x in [-13.983,-8.017]:
    for y in [8.705,10.981]:panes(x,y,5.363,1.47,1.344,pi/2 if x< -11 else -pi/2)
for x in [-13.774,-8.226]:
    for y in [7.995,10.169,11.878]:
        box('Stâlp pat',(x,y,4.87),(.105,.103,2.52),wood[2])
        for z in [4.338,5.932]:disc('Dantelă',(x,y,z),.084,.078,oak,12)
panel('Covor lung',(-11,10.167,3.627),1.54,4.402,carpet)
for x in [-12.887,-9.113]:
    tapestry(x,12.338,5.11,1.781,2.192)
    for z in [4.082,6.21]:box('Vergea',(x,12.296,z),(1.796,.073,.038),brass)
for y in [3.2,6.25]:
    for a in [-1,1]:
        tapestry(-13.114,y+a*1.311,5.373,1.093,1.354,0 if a>0 else pi)
    wagonlight(-13.352,y,5.898,.379)
for s in [-1,1]:
    tapestry(-11+s*1.88,14.348,5.183,2.717,1.841,-s*pi/2)
    for j in range(4):box('Carte',(-11+s*.841,15.269,4.467+j*.105),(.442,.633,.096),[teal,ruby,blue,dark][j],.011,(0,0,.097*j))
    tapestry(-7+s*1.877,-19.888,-1.738,2.417,1.701,-s*pi/2)
    for j in range(8):
        disc('Fise',(-7+s*(.184+.075*j),-20.927,-2.118),.052,.032*(j+1),gold,10)
section('Relicve')
for y in [3.2,6.25]:
    tapestry(-15.737,y,5.352,1.562,1.585,pi/2)
# The bell that stopped ringing and its pendulum
x=-11.859;y=-5.603;z=-1.477
box('Ceas',(x,y,z),(.188,.58,1.361),dark,.042)
for h in [-.624,.624]:box('Tiv',(x+.051,y,z+h),(.263,.741,.078),oak,.022)
for k,m in enumerate([brass,paper]):disc('Cadran',(x+.113+.021*k,y,z+.23),.264-k*.041,.053,m,32,(0,pi/2,0))
for i in range(12):
    a=pi*i/6
    box('Număr',(x+.173,y+.18*cos(a),z+.23+.18*sin(a)),(.02,.021,.021),black)
for a in [.49,2.1]:bar('Ac',(x+.176,y,z+.23),(x+.176,y+.16*cos(a),z+.23+.16*sin(a)),.017,iron)
disc('Pendul',(x+.151,y,z-.405),.095,.055,brass,24,(0,pi/2,0))
box('Tijă',(x+.151,y,z-.201),(.04,.028,.33),brass)
# Green eye and red ring on separate pedestals.
for i,(x,y,z) in enumerate([(-7.474,-8.818,-3.2),(-9.157,11.917,3.6)]):
    turn("Postament",(x,y,z),[(0,.261),(.106,.262),(.239,.114),(.54,.165),(.81,.106),(.914,.301),(.973,.302)],wood[1],12)
    disc("Margine",(x,y,z+.967),.311,.018,brass,16)
    for k in range(2):ring("Inel",(x,y,z+1.195),.192-.035*k,.021,brass,24,7,front)
    if i==0:
        disc("Iris",(x,y,z+1.195),.132,.074,spirit,24,front)
        disc("Pupilă",(x,y-.054,z+1.195),.071,.078,black,24,front)
    else:
        disc("Rubin",(x,y,z+1.406),.087,.114,matfire,8)
# Blacksmith's hammer, resting on the forge block on the left of the cellar stage.
x=-12.94;y=-13.22
barrel(x,y,-3.2,.807)
box("Ciocan",(x,y,-2.16),(.366,.185,.236),iron,.015)
for a in [-1,1]:box("Muchie",(x+.135*a,y,-2.16),(.046,.194,.245),gold)
bar("Mâner",(x,y,-2.151),(x,y,-1.558),.082,oak)
disc('Guler',(x,y,-1.579),.063,.062,brass,10)

