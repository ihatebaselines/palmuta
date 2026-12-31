section('06 · Masa de joc')
cy=-.198;top=.76
for k in range(4):
    a=pi*.25+k*pi/2
    x=.36*cos(a);y=cy+.36*sin(a)
    turn('Picior strunjit',(x,y,.018),[(0,.056),(.024,.068),(.068,.056),(.143,.039),(.185,.053),(.204,.064),(.242,.058),(.287,.046),(.482,.058),(.501,.069),(.524,.077),(.571,.064),(.66,.055)],post)
    for z,ra in [(.072,.057),(.218,.063),(.543,.076)]:ring('Inel',(x,y,z),ra,.005,brass,24)
    bar('Legătură',(x,y,.267),(0,cy,.267),.057,dark)
turn('Blat masiv',(0,cy,0),[(.61,.576),(.636,.597),(.664,.597),(.68,.648),(.701,.67),(.742,.67),(.759,.656),(.762,.61)],dark,96)
for z,R,t,m in [(.651,.597,.007,brass),(.713,.67,.007,oak),(.737,.665,.006,gold),(.759,.624,.012,oak),(.762,.591,.005,brass),(.763,.554,.0016,brass),(.763,.543,.0009,brass)]:
    ring('Intarsie',(0,cy,z),R,t,m,96)
disc('Postav',(0,cy,.759),.591,.008,felt,96)
for j in range(40):
    a=j*2*pi/40
    box('Tachet',(cos(a)*.646,cy+sin(a)*.646,.761),(.012,.012,.002),brass,.0002,(0,0,a+pi/4))
def stool(x,y):
    for j in range(4):
        a=j*2*pi/4
        bar('Picior',(x+.214*cos(a),y+.214*sin(a),.018),(x+.145*cos(a),y+.145*sin(a),.42),.047,post)
    ring('Suport picioare',(x,y,.171),.192,.012,brass)
    disc('Scaun',(x,y,.424),.228,.069,wood[2],48,b=.009)
    disc('Piele',(x,y,.475),.224,.052,ruby,48,b=.013)
    ring('Cuișoare',(x,y,.47),.224,.003,oak)
stool(0,.595);stool(0,-1.082)
for s in [-1,1]:
    stool(s*2.15,-.745);stool(s*2.15,-.051)
def cup(x,y,z,idx):
    section('07 · Ceașca '+str(idx))
    turn('Farfurioară',(x,y,z),[(0,.04),(.0015,.048),(.007,.062),(.011,.069),(.015,.069),(.016,.067),(.012,.06),(.005,.04),(.005,.002)],white,40)
    ring('Tiv',(x,y,z+.016),.066,.0015,gold)
    ring('Pictură',(x,y,z+.0117),.059,.001,red)
    turn('Porțelan',(x,y,z),[(.005,.023),(.009,.024),(.011,.022),(.018,.029),(.031,.035),(.047,.039),(.062,.04),(.067,.041),(.067,.037),(.03,.031),(.016,.021)],white,48)
    pipe('Toartă',[(x+dx,y,z+h) for dx,h in [(.039,.057),(.056,.057),(.061,.047),(.056,.036),(.033,.023)]],.0042,white)
    for h,ra,t,m in [(.0665,.0396,.002,gold),(.056,.04,.0013,red),(.037,.037,.0012,red),(.011,.023,.0012,gold)]:ring('Brâu',(x,y,z+h),ra,t,m,40,6)
    for j in range(16):
        a=2*pi*j/16
        box('Cusătură',(x+.0391*cos(a),y+.0391*sin(a),z+.0465),(.0023,.0095,.0095),red,0,(pi/4,0,a))
        box('Cusătură',(x+.0406*cos(a),y+.0406*sin(a),z+.0465),(.0009,.0038,.0038),paper,0,(pi/4,0,a))
    disc('Băutură',(x,y,z+.0575),.0368,.0028,spirit,40)
    ring('Menisc',(x,y,z+.059),.0344,.0008,spirit,32)
for i,x in enumerate([-.188,0,.188]):cup(x,cy+.106+(.034 if not x else 0),.764,i+1)
section('08 · Cărți și fise')
def lay(file,x,y,a=0,w=.063,h=.088,z=.764):
    m=image_mat(file)
    o=panel(Path(file).stem,(x,y,z),w,h,m,(0,0,rad(a)))
    return o
def pack(x,y,a):
    box('Pachet',(x,y,.78),(.063,.088,.032),paper,.0014,(0,0,rad(a)))
    for k in range(4):box('Felie',(x,y,.771+.005*k),(.0632,.0882,.0007),oak,0,(0,0,rad(a)))
    lay('Joc/verso.png',x,y,a,z=.7962)
pack(-.355,cy+.007,9)
lay('Joc/pica-7.png',-.041,cy-.025,16)
lay('Joc/cupa-A.png',.002,cy-.041,-6,z=.765)
lay('Joc/caro-7.png',.049,cy-.068,-16,z=.766)
for j,(file,angle) in enumerate([('02-cioburi-cu-noroc',14),('01-chelnerul',0),('04-carafa',-14)]):
    lay('Tarot/'+file+'.png',(j-1)*.086,cy-.317-.014*abs(j-1),angle,.085,.1275,.764+j*.001)
lay('Tarot/00-verso.png',.355,cy+.024,-13,.086,.129)
for j,(x,y) in enumerate([(.278,-.207),(.333,-.191),(.324,-.25),(.375,-.154),(-.38,.13)]):
    for k in range([4,7,1,1,3][j]):
        p=(x+r.uniform(-.002,.002),cy+y+r.uniform(-.002,.002),.766+k*.0043)
        disc('Fisa',p,.022,.004,brass,24,b=.0005)
    ring('Stanță',(p[0],p[1],p[2]+.0021),.018,.0007,gold,20)
    box('Romb',(p[0],p[1],p[2]+.0023),(.013,.013,.0007),gold,0,(0,0,.785))
candle(-.41,cy-.203,.763,.108)
section('09 · Recuzită')
def mug(x,y,z):
    for k in range(14):
        a=k*2*pi/14
        box('Doagă',(x+.044*cos(a),y+.044*sin(a),z+.068),(.009,.0208,.136),[wood[2],oak,wood[0]][k%3],.001,(0,0,a))
    for h in [.013,.109,.133]:disc('Cerc',(x,y,z+h),.05,.011,iron,14)
    disc('Spumă',(x,y,z+.14),.045,.013,paper)
    for k in range(7):
        a=k*2*pi/7
        turn('Spumă',(x+.026*cos(a),y+.026*sin(a),z+.14),[(0,.015),(.009,.016),(.015,.009),(.017,.002)],white,10)
    pipe('Toartă',[(x+dx,y,z+h) for dx,h in [(.044,.109),(.084,.112),(.083,.027),(.046,.025)]],.008,brass)
mug(.436,cy+.196,.764)
bottle(-.42,cy+.286,.763,green,.261)
text('Bora','BORA',(-.42,cy+.249,.863),.017,black)
jug(.51,1.958,1.098,blue,.946)
# A small ornate wooden mallet on its own brass rack
box('Suport',(-.381,1.966,1.123),(.54,.229,.05),dark,.009)
for x in [-.573,-.221]:box('Suport',(x,1.966,1.185),(.045,.109,.123),brass)
bar('Mâner',(-.672,1.966,1.249),(-.211,1.966,1.249),.048,wood[3])
for i in range(12):disc('Priză',(-.65+i*.013,1.966,1.249),.034,.009,ruby if i%2 else red,12,(0,pi/2,0))
box('Ciocan',(-.228,1.966,1.249),(.165,.151,.239),iron,.018)
for s in [-1,1]:
    box('Capac',(-.228,1.966,1.249+s*.113),(.184,.164,.037),brass,.009)
pattern('Semn',-.228,1.884,1.249,.097,.129,gold)
section('10 · Lămpi și lumini')
def pendant(x,y,z):
    bar('Tijă',(x,y,3.407),(x,y,z+.337),.016,iron)
    for i in range(4):ring('Lanț',(x,y,z+.354+i*.062),.033,.006,brass,16,6,(pi/2,0,pi/2*(i%2)))
    turn('Pălărie',(x,y,z),[(.115,.255),(.134,.26),(.162,.221),(.246,.108),(.298,.063),(.345,.023)],green,32)
    for h,ra in [(.12,.258),(.155,.229),(.289,.069),(.324,.048)]:ring('Buză',(x,y,z+h),ra,.008,brass)
    turn('Glob',(x,y,z),[(-.036,.013),(-.021,.067),(.041,.114),(.115,.108)],lamp)
    for j in range(8):
        a=pi*j/4
        pipe('Nervuri',[(x+cos(a)*r1,y+sin(a)*r1,z+h) for r1,h in [(.257,.127),(.212,.174),(.106,.256),(.068,.298)]],.003,brass)
    light('Lumină de joc',(x,y,z-.084),'ffd399',63,.48,(x,y,.5))
    light('Reflex',(x,y,z-.025),'ffb869',10,.26)
pendant(0,cy,2.218);pendant(-2.836,-.47,2.041);pendant(2.836,-.47,2.041)
light('Reflexul vetrei',(-2,1.13,1.65),'ff9e50',58,1.6,(.2,.1,.79))
light('Reflexul lunii',(2.4,.15,2.18),'78bfff',90,1.7,(0,0,.94))
light('Deasupra intrării',(0,-2.8,2.75),'ffbc80',117,2.1,(0,.6,.81))
section('11 · Cadre')
def camera(name,p,aim,mm):
    cam=bpy.data.cameras.new(name);cam.lens=mm;cam.clip_start=.018;cam.clip_end=55
    o=obj(name,cam,p);o.rotation_euler=(Vector(aim)-Vector(p)).to_track_quat('-Z','Y').to_euler()
    return o
pov=camera('01 Duel',(0,-1.575,1.489),(0,.018,1.018),25.5)
room=camera('02 Dinspre ușă',(-.68,-3.172,1.65),(.08,.855,1.395),17.5)
cards=camera('03 Cărțile',(0,-.653,1.778),(0,-.306,.761),28.5)
sc.camera=pov
for frame,cam in [(1,pov),(61,cards),(121,room)]:sc.timeline_markers.new(cam.name,frame=frame).camera=cam
sc.frame_end=180
sc.frame_set(1)
section('12 · Purcar v2')
actor=panel('Purcar v2',(0,.555,1.085),.924,.924,image_mat('Purcar/00-Purcar-v2.png',True),front)
# Bake vertical orientation into the plane so local Z remains the pivot axis.
actor.data.transform(actor.rotation_euler.to_matrix().to_4x4())
actor.rotation_euler=(0,0,0)
for i,cam in enumerate([pov,cards,room]):
    c=actor.constraints.new('LOCKED_TRACK');c.target=cam;c.track_axis='TRACK_NEGATIVE_Y';c.lock_axis='LOCK_Z'
    c.name='Orientare '+cam.name
    for fr in [1,61,121]:
        c.influence=float(i==(fr-1)//60)
        c.keyframe_insert('influence',frame=fr)
sc.frame_set(1)
