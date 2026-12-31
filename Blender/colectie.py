from pathlib import Path
src=Path(__file__).with_name('build.py')
exec(src.read_text(encoding="utf-8-sig").split("for module in")[0])
sc.name='Pivnița Ancuței'
sc.render.fps=30
sc.frame_end=120
names=['Țuică','Vișinată','Gin','Cocozată','Tequila','Kamikaze','Bora','Vin roze','Șpriț','Bombardino','Limoncello','Vodcă','Lime Vodka','Gin roz','Afinată','Absint']
colors=['ff873c','d41742','2ddfc0','ba6128','31ad79','0765d9','8c3dff','fc7987','ff5229','292237','ffbc00','4c91f8','74ca19','ff39a3','583bbf','1eca85']
high=['ffde74','ff4961','54ffed','fff2be','9bff66','52cfff','cc72ff','ffb1e3','ffb246','ff622b','ffff5a','6aeaff','bcff2b','ff6adb','ac84ff','57ffcb']
def gem(p,size,m,n=10):
    o=turn('Bijuterie',p,[(-1,.03),(-.58,.81),(.04,1),(.62,.79),(1,.05)],m,n)
    o.scale=size
    return o
def badge(n,y,z,R,m):
    v=[(0,y-.005,z)]
    for j in range(2*n):
        a=j*pi/n
        rr=R*(1 if not j%2 else .42)
        v.append((-sin(a)*rr,y,z+cos(a)*rr))
    mesh('Luceafăr',v,[(0,i+1,1+(i+1)%(2*n)) for i in range(2*n)],m)
def leaf(a,b,w,m):
    u=Vector(a);d=Vector(b)-u
    g=gem(u+d*.5,(w,w*.49,d.length*.5),m,6)
    g.rotation_euler=d.to_track_quat('Z','Y').to_euler()
def citrus(z,R,c):
    disc('Felie',(0,-.074,z),R,.014,white,24,front)
    disc('Miez',(0,-.083,z),R*.85,.006,c,24,front)
    for k in range(8):
        a=pi*k*.25
        bar('Pulpă',(0,-.088,z),(R*.88*cos(a),-.088,z+R*.88*sin(a)),.0025,paper,k=0)
def heart(y,z,R,m):
    vs=[(0,y-.009,z)]
    for j in range(32):
        u=pi*j/16
        vs.append((R*sin(u)**3,y,z+R*(13*cos(u)-5*cos(2*u)-2*cos(3*u)-cos(4*u))/16))
    fs=[(0,1+(j+1)%32,1+j) for j in range(32)]
    mesh('Inimă',vs,fs,m)
def merge(name,origin=(0,0,0)):
    bpy.ops.object.select_all(action='DESELECT')
    parts=list(col.objects)
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.convert(target='MESH')
    if len(parts)>1:bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active
    o.name=name
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    sc.cursor.location=origin
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR',center='BOUNDS')
    return o
for i,h in enumerate(colors):
    section(names[i])
    ink=mat(names[i],h,.29,.2,.08)
    shine=mat('Aură '+str(i),high[i],.14,.2,2.1)
    def hoop(z,R,t=.003,m=gold):ring('Brâu',(0,0,z),R,t,m,24,5)
    def body(p,n):
        o=turn('Cristal',(0,0,0),p,ink,n,bevel=.0016)
        for f in o.data.polygons:f.use_smooth=False
    disc('Talpă',(0,0,.006),.058,.012,iron,24,b=.002)
    hoop(.013,.054,.0038)
    neck=.241
    if i==11:
        box('Ciocan',(0,0,.09),(.181,.119,.14),ink,.018)
        for s in [-1,1]:
            box('Nicovală',(s*.091,0,.09),(.035,.129,.15),iron,.009)
            box('Capac',(s*.079,0,.09),(.012,.134,.148),gold,.004)
        for j in range(5):disc('Mâner',(0,0,.174+j*.022),.025,.018,wood[2],10)
        neck=.28
        for a,b in [((.022,.146),(-.019,.091)),((-.019,.091),(.016,.095)),((.016,.095),(-.023,.033))]:
            bar('Fulger',(a[0],-.065,a[1]),(b[0],-.065,b[1]),.011,shine)
    elif i==9:
        gem((0,0,.115),(.112,.098,.105),ink,16)
        hoop(.118,.107,.008,brass)
        disc('Cap',(0,0,.221),.041,.039,brass,12)
        pipe('Fitil',[(0,0,.225),(.053,0,.248),(.062,0,.292)],.007,oak)
        gem((.062,0,.292),(.015,.015,.022),shine)
        for s in [-1,1]:
            for h in [-1,1]:bar('Scânteie',(.062+s*.016,0,.292+h*.014),(.062+s*.035,0,.292+h*.03),.005,shine)
        badge(8,-.102,.111,.042,shine)
        neck=.228
    elif i==3:
        gem((0,0,.106),(.104,.094,.1),ink,13)
        for j in range(9):
            a=2*pi*j/9
            bar('Coajă',(.072*sin(a),.072*cos(a),.045),(.103*sin(a),.103*cos(a),.121),.006,oak)
        disc('Lapte',(0,0,.171),.087,.012,paper,22)
        hoop(.176,.077,.006)
        disc('Gât',(0,0,.203),.034,.055,white)
        pipe('Pai',[(.046,0,.161),(.056,0,.245),(.085,0,.268)],.006,red)
        for j in range(3):leaf((-.032,0,.18),(-.115+j*.034,0,.239+j*.026),.019,green)
        neck=.227
    else:
        profiles=[
          [(.01,.048),(.038,.063),(.102,.079),(.163,.066),(.202,.031),(.224,.018)],
          [(.01,.043),(.073,.086),(.122,.09),(.183,.07),(.198,.027),(.212,.021)],
          [(.01,.049),(.034,.061),(.171,.061),(.189,.048),(.203,.023)],
          [(.01,.053),(.044,.067),(.176,.057),(.194,.034),(.227,.018)],
          [(.01,.047),(.068,.063),(.09,.062),(.141,.034),(.173,.061),(.195,.058),(.22,.024)],
          [(.01,.05),(.056,.05),(.088,.037),(.12,.046),(.195,.041),(.245,.014)],
          [(.01,.035),(.028,.073),(.143,.078),(.186,.064),(.217,.031)],
          [(.01,.042),(.019,.046),(.173,.046),(.2,.036),(.234,.016)],
          [(.01,.039),(.04,.04),(.159,.06),(.17,.057),(.204,.018)],
          [],[(.01,.026),(.067,.064),(.126,.072),(.171,.059),(.222,.019)],
          [],[(.01,.045),(.047,.06),(.139,.061),(.19,.035),(.214,.018)],
          [(.01,.04),(.078,.08),(.153,.092),(.202,.051),(.224,.023)],
          [(.01,.034),(.073,.069),(.128,.069),(.191,.035),(.213,.027)],
          [(.01,.051),(.104,.045),(.19,.065),(.214,.016)]]
        neck=[.251,.235,.259,0,.244,.269,.229,.291,.246,0,.249,0,.267,.235,.244,.267][i]
        p=profiles[i]
        body(p+[(neck,.0175)],[12,16,8,0,10,8,6,16,12,0,12,0,12,14,9,7][i])
        z,R=p[1];hoop(z,R,.0036)
        z,R=p[-2];hoop(z,R,.0035,brass)
        if i==0:
            gem((0,-.073,.115),(.028,.016,.034),ruby)
            leaf((0,-.076,.143),(.036,-.076,.16),.011,green)
            for s in [-1,1]:pipe('Toartă',[(0,0,.226),(.075*s,0,.21),(.086*s,0,.163),(.062*s,0,.114)],.007,brass)
        if i==1:
            for s in [-1,1]:
                gem((.027*s,-.08,.101),(.026,.023,.026),red)
                bar('Coadă',(.027*s,-.094,.126),(0,-.077,.176),.004,gold)
            leaf((0,-.076,.173),(.058,-.076,.16),.011,green)
        if i==2:
            disc('Busolă',(0,-.062,.108),.049,.011,teal,20,front)
            ring('Margine',(0,-.071,.108),.046,.004,brass,20,6,front)
            badge(8,-.073,.108,.042,shine)
        if i==4:
            for s in [-1,1]:
                for j in range(3):leaf((s*.036,-.029,.065),(s*(.113-.025*j),-.021,.129+j*.052),.016,green if j!=1 else shine)
            badge(6,-.061,.094,.033,gold)
        if i==5:
            for s in [-1,1]:
                for j in range(3):
                    leaf((s*.029,0,.11-j*.012),(s*(.123-j*.02),0,.193-j*.045),.021,white if j!=1 else gold)
                leaf((s*.03,0,.06),(s*.067,0,.022),.015,red)
            disc('Hublou',(0,-.042,.149),.027,.01,shine,16,front)
        if i==6:
            for j in range(3):
                pts=[(.088*sin(k*.54+j*2.094),-.088*cos(k*.54+j*2.094),.031+.015*k) for k in range(11)]
                pipe('Vârtej',pts,.0045,[shine,gold,red][j])
            badge(5,-.081,.108,.035,gold)
        if i==7:
            for k in range(6):
                a=k*pi/3
                gem((.023*cos(a),-.047,.116+.023*sin(a)),(.015,.012,.017),red)
            gem((0,-.058,.117),(.014,.012,.014),gold)
            for j in range(3):hoop(.244+j*.014,.018,.0025,shine)
        if i in (8,10,12):
            citrus(.137,.044 if i!=10 else .056,ink)
            for k in range(8):gem((.03*sin(k*2),-.048,.056+.017*k),(.005,.005,.005),shine)
            if i==12:
                for k in range(4):hoop(.05+.026*k,.062,.0025,shine)
            elif i==10:
                for s in [-1,1]:leaf((0,0,.221),(.083*s,0,.188),.019,green)
            else:
                for s in [-1,1]:pipe('Bulles',[(.05*s,0,.077),(.088*s,0,.158),(.047*s,0,.181)],.0045,brass)
        if i==13:
            heart(-.096,.134,.057,shine)
            heart(-.108,.134,.039,ruby)
            for s in [-1,1]:
                for j in range(3):leaf((.052*s,0,.097),((.124-j*.012)*s,0,.204-.035*j),.015,white)
        if i==14:
            for z,cnt in [(.144,3),(.11,2),(.076,1)]:
                for j in range(cnt):gem(((j-(cnt-1)*.5)*.032,-.064,z),(.019,.018,.019),blue if j%2 else ink)
            for s in [-1,1]:leaf((0,-.066,.16),(.049*s,-.04,.205),.015,green)
        if i==15:
            for s in [-1,1]:
                for j in range(2):
                    leaf((s*.04,0,.117),(s*(.14-.03*j),0,.209-j*.15),.031,shine if j==0 else green)
            disc('Iris',(0,-.065,.149),.031,.02,shine,18,front)
            disc('Pupille',(0,-.078,.149),.014,.01,black,16,front)
    if i!=9:
        disc('Collier',(0,0,neck),.025,.026,gold,12)
        gem((0,0,neck+.027),(.025,.025,.023),ink,8)
        hoop(neck+.016,.021,.003,shine)
    o=merge('Flacon_%02d'%i)
    o.location=((i%8-3.5)*.344,0,(1-i//8)*.484)
    section('Nimb '+names[i])
    ring('Halo',(0,0,0),.043,.0018,shine,24,4,front)
    if i==13:heart(-.003,0,.032,shine)
    else:badge(4+i%5,-.002,0,.031,shine)
    n=merge('Nimb_%02d'%i)
    n.parent=o
    for fr,dz,rotY in [(1,.0,0),(61,.022,.314),(121,0,0)]:
        n.location=(0,0,.358+dz);n.rotation_euler.y=rotY
        n.keyframe_insert('location',frame=fr);n.keyframe_insert('rotation_euler',frame=fr)
sc.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
for ob in sc.objects:ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(root/'Recuzita'/'Pivnita.glb'),export_format='GLB',use_selection=True,export_animations=False,export_apply=True)
section('Prezentare')
for z in [-.028,.456]:box('Raft',(0,.023,z),(2.93,.36,.04),dark,.009)
box('Perete',(0,.315,.45),(4,.055,1.98),teal)
light('Principal',(-.76,-1.62,1.21),'fff4de',54,1.46,(0,0,.43))
light('Reflex',(1.13,-.78,.496),'97bdff',23,.91,(0,0,.31))
camera=bpy.data.cameras.new('Colecție');camera.type='ORTHO';camera.ortho_scale=2.92
cam=obj('Colecție',camera,(0,-4,1.13));cam.rotation_euler=(Vector((0,0,.451))-cam.location).to_track_quat('-Z','Y').to_euler()
sc.camera=cam
sc.render.resolution_x=1800;sc.render.resolution_y=680
sc.render.engine='CYCLES';sc.cycles.samples=6;sc.cycles.use_denoising=True
sc.render.filepath=str(root/'Preview'/'Bauturi.png')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender'/'Pivnita.blend'),compress=True)
bpy.ops.render.render(write_still=True)
