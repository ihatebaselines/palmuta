# Open travelling card maker's coffer, east of Purcar's counter.
section("Lada")
x=2.78
y=2.901
greenfelt=mat('Catifea de smarald','063638',rough=.79)
mint=mat('Scânteie de fildeș','60ffcc',glow=2)
for s in [-1,1]:
    for j in [-1,1]:
        turn("Fus",(x+.627*s,y+j*.253,0),[(0,.066),(.04,.078),(.126,.04),(.233,.081),(.31,.044),(.54,.054),(.605,.077),(.781,.074)],wood[1],10)
        disc("Brățară",(x+s*.627,y+j*.253,.565),.063,.044,brass,10)
    box("Traversă",(x+.627*s,y,.233),(.103,.55,.084),wood[1])
box('Tălpic',(x,y,.225),(1.226,.099,.085),dark)
box("Masă",(x,y,.801),(1.568,.722,.079),oak,.018)
box("Postav",(x,y,.849),(1.529,.699,.027),greenfelt,.008)
for z in [.776,.849]:
    box("Cant",(x,y-.358,z),(1.55,.026,.014),brass)
box('Ladă',(x,y,.998),(.933,.484,.269),wood[1],.025)
box('Catifea',(x,y,1.14),(.923,.473,.029),greenfelt,.01)
for z in [.89,1.124]:
    box("Ferecătură",(x,y+(.183 if z>1.3 else -.253),z),(.949,.04,.027),gold,.004)
for s in [-1,1]:
    box('Chingă',(x+s*.386,y-.254,1.009),(.049,.041,.271),brass)
    for k in range(3):disc("Țintă",(x+.386*s,y-.279,.926+k*.078),.012,.013,gold,10,front)
    pattern('Stea',x+s*.255,y-.26,1.004,.132,.157,brass)
    candle(x+s*.621,y-.012,.871,.233+s*.068)
text('Litera','2 – 6',(x,y-.267,1.006),.094,paper)
for k in range(6):
    disc('Loc liber',(x+(k-2.5)*.043,y-.268,.931),.011,.019,mint if k<2 else gold,12,front)
for j,file in enumerate(['00-verso','08-ochiul-de-sticla','12-gemenii','04-carafa','00-verso']):
    m=image_mat('Tarot/'+file+'.png',True)
    for i in range(9):
        a=.032*sin(3*i+j)
        box('Carte',(x+(j-2)*.154,y-.036,1.156+i*.0027),(.119,.181,.00256),paper if i%2 else plum,0,(0,0,a))
    panel('Dos',(x+(j-2)*.154,y-.036,1.1796),.119,.181,m,(0,0,a))
for s in [-1,1]:
    box("Bord",(x+.448*s,y,1.172),(.039,.482,.074),oak)
    box("Bord",(x,y+.224*s,1.172),(.887,.035,.074),wood[1])
    disc("Balama",(x+.305*s,y+.235,1.216),.024,.117,brass,16,(0,pi/2,0))
box("Broască",(x,y-.266,1.137),(.104,.032,.105),brass,.017)
disc("Cheie",(x,y-.285,1.14),.014,.016,iron,12,front)
for j in range(6):
    for k in range(j+1):disc('Galben',(x+.548+.063*(j%3),y-.211+.085*(j//3),.87+.014*k),.029,.013,brass,16)
light("Fitil",(x,y-.388,1.432),'ffba64',19,.23)
section("CapacTarot")
pivots["CapacTarot"]=(x,y+.235,1.215)
box("Capac",(x,y,1.255),(.943,.49,.091),wood[1],.018)
box("Catifea",(x,y,1.206),(.843,.389,.019),plum)
for j in range(7):box("Doagă",(x,y+(j-3)*.061,1.354-.007*(j-3)**2),(.939,.071,.104),wood[j%4],.009,(-.18*(j-3),0,0))
for s in [-1,1]:
    pipe("Chingă",[(x+.305*s,y+.056*j,1.411-.006*j*j) for j in range(-4,5)],.015,brass)
    box("Fier",(x+.416*s,y,1.188),(.018,.427,.02),brass)
    box("Fier",(x,y+.206*s,1.188),(.842,.018,.02),brass)
for j,file in enumerate(['00-verso','08-ochiul-de-sticla','12-gemenii','04-carafa','00-verso']):
    panel("Colecție",(x+(j-2)*.152,y,1.192-.003*(2-abs(j-2))),.167,.251,image_mat('Tarot/'+file+'.png',True),(pi,0,.103*(j-2)))
box("Închizătoare",(x,y-.261,1.223),(.064,.021,.111),brass,.01)
