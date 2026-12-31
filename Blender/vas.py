# All basins face local -Y. Mirror fronts are separate to exclude them from reflections.
tile=image_mat("Blender/Lut/Lalea.png")
linen=image_mat("Blender/Lut/Stergar.png")
for surface,roughness in [(tile,.39),(linen,.88)]:
    shader=surface.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=roughness
    for link in list(shader.inputs["Alpha"].links):surface.node_tree.links.remove(link)
    surface.use_backface_culling=False
aged=mat("Bronz ceruit","bb7844",.47,.31)
ceramic=mat("Os de fildeș","e1ceae",.03,.29)
inkblue=mat("Smalț de cobalt","123d59",.09,.31)
glassbath=mat("Argint viu","888c82",.87,.14)
soapglass=mat("Sticlă de pelin","174d42",.18,.18)
soapamber=mat("Flacon ambrat","853512",.14,.2)
def tiling(p,w,h,ang,count,rows,ground=False):
    o=panel("Flori de cobalt",p,w,h,tile,(0 if ground else pi/2,0,ang))
    for loop in o.data.uv_layers[0].data:
        loop.uv.x*=count*.25
        loop.uv.y*=rows*.25
def cloth(x,y,z,w,h,ang=0):
    # loop over a rail, with a rippling front hem
    verts=[];faces=[]
    def xyz(u,d,v):
        return x+u*cos(ang)-d*sin(ang),y+u*sin(ang)+d*cos(ang),z+v
    line=[(.028,-h*.74),(.029,0),(.02,.022),(0,.03),(-.02,.022),(-.028,0),(-.03,-h*.52),(-.033,-h)]
    for j,(d,v) in enumerate(line):
        for i in range(25):
            t=i/24
            verts.append(xyz((t-.5)*w,d+.012*sin(t*pi*6)*v/h,v+.008*cos(t*pi*4)*v/h))
            if i*j:
                a=len(verts)-1
                faces.append((a-1,a,a-25,a-26))
    o=mesh("Ștergar de in",verts,faces,linen)
    uv=o.data.uv_layers.new()
    for f in o.data.polygons:
        f.use_smooth=True
        for ix in f.loop_indices:
            i=o.data.loops[ix].vertex_index
            uv.data[ix].uv=(i%25/24,[0,.82,.86,.92,.97,1,.48,0][i//25])
    for s in [-1,1]:
        bar("Prindere",xyz(s*w*.61,0,0),xyz(s*w*.61,.084,0),.026,aged)
    pipe("Traversă",[xyz(-.65*w,0,0),xyz(.65*w,0,0)],.017,aged)
def console(x,y,z,w,public=False):
    start=len(col.objects)
    # Dresser with feet, inset panels, glazed top, ring pulls.
    for s in [-1,1]:
        for d in [-.237,.219]:
            turn("Picior",(s*(w*.5-.083),d,0),[(0,.042),(.038,.048),(.101,.031),(.144,.056),(.223,.046)],dark,12)
    box("Dulap",(0,0,.481),(w-.041,.56,.683),wood[1],.017)
    for h in [.146,.82]:box("Profil",(0,0,h),(w+.009,.604,.055),dark,.012)
    for s in [-1,1]:
        u=s*w*.234
        box("Ușă",(u,-.289,.48),(w*.447,.058,.571),wood[2],.013)
        box("Tăblie",(u,-.324,.48),(w*.36,.024,.496),wood[0],.011)
        box("Panou",(u,-.341,.48),(w*.325,.018,.455),inkblue,.009)
        pattern("Intarsie",u,-.36,.448,.158,.211,aged)
        disc("Mâner",(s*.096,-.367,.647),.022,.052,brass,16,front)
        ring("Trage",(s*.096,-.396,.612),.034,.006,aged,16,5,front)
    box("Blat",(0,0,.862),(w+.06,.678,.075),wood[3],.019)
    box("Dungă",(0,-.339,.856),(w+.012,.007,.009),aged)
    for h,ra in [(.917,.114),(.932,.121),(1.04,.222),(1.081,.241)]:
        ring("Brâu",(0,-.048,h),ra,.004,inkblue if h<1.08 else aged)
    turn("Lavoar",(0,-.048,.899),[(0,.117),(.026,.12),(.04,.132),(.094,.192),(.15,.23),(.179,.242),(.19,.239),(.191,.227),(.153,.211),(.104,.173),(.064,.121),(.052,.09),(.052,.01)],ceramic,48)
    disc("Scurgere",(0,-.048,.954),.036,.005,aged)
    for i in range(20):
        a=pi*.1*i
        disc("Fleurete",(.199*cos(a),-.048+.199*sin(a),1.006),.0085,.007,inkblue,8,(pi/2,0,a+pi/2))
    turn("Picior baterie",(0,.241,.897),[(0,.055),(.018,.056),(.039,.038),(.156,.032),(.194,.041),(.22,.029),(.308,.024)],aged)
    pipe("Gât",( (0,.241,1.187),(0,.22,1.289),(0,.126,1.335),(0,.034,1.3),(0,.018,1.254)),.019,aged)
    disc("Perlator",(0,.018,1.251),.026,.041,aged)
    for s in [-1,1]:
        u=s*.159
        turn("Ventil",(u,.218,.897),[(0,.043),(.022,.044),(.044,.023),(.117,.017),(.142,.027)],aged,16)
        for a in [0,pi/2]:pipe("Cruce",[(u+k*cos(a),.218+k*sin(a),1.031) for k in [-.058,.058]],.01,aged)
        disc("Email",(u,.218,1.045),.018,.012,ceramic,16)
        disc("Semn",(u,.218,1.052),.009,.003,inkblue if s==1 else red,12)
    for j in range(2):
        u=-w*.396+.104*j
        v=.029+j*.112
        turn("Esență",(u,v,.899),[(0,.036),(.011,.043),(.107,.043),(.133,.026),(.138,.018),(.167,.017)],soapglass if j else soapamber,16)
        disc("Etichetă",(u,v,.96),.0435,.055,ceramic,16)
        disc("Dop",(u,v,1.069),.02,.022,aged,16)
    disc("Savonieră",(w*.365,-.081,.911),.08,.021,inkblue).scale.y=.738
    box("Săpun",(w*.365,-.081,.941),(.108,.074,.04),ceramic,.016)
    # Former glowing window glass replaced by a single silvered face.
    R=.38 if public else .319
    ratio=1.27
    H=1.796
    disc("Spate",(0,.216,H),R+.068,.088,dark,56,front).scale.y=ratio
    for radius,t,m,d in [(R+.055,.02,aged,.162),(R+.034,.025,wood[2],.155),(R+.016,.011,aged,.141),(R,.006,brass,.135)]:
        ring("Profil",(0,d,H),radius,t,m,64,7,front).scale.y=ratio
    for j in range(40):
        a=pi*j/20
        disc("Țintă",((R+.033)*cos(a),.127,H+ratio*(R+.033)*sin(a)),.008,.014,aged,8,front)
    if public:
        box("Spătar",(0,.284,1.68),(w,.066,1.59),wood[1],.016)
        for s in [-1,1]:
            u=s*.558
            bar("Consolă",(u,.233,1.591),(u,.058,1.591),.033,aged)
            turn("Sfeșnic",(u,.055,1.573),[(0,.055),(.023,.042),(.073,.021),(.115,.068)],aged)
            disc("Ceară",(u,.055,1.756),.034,.14,wax,16)
            turn("Flacără",(u,.055,1.824),[(0,.01),(.024,.017),(.063,.002)],lamp,10)
    for o in list(col.objects)[start:]:o.matrix_world=Matrix.Translation((x,y,z))@Matrix.Rotation(pi/2,4,'Z')@Matrix.LocRotScale(o.location,o.rotation_euler,o.scale)
    old_col=col.name
    section("ArgintViu")
    mirror=disc("Argint viu",(x-.15,y,z+H),R,.01,glassbath,64,(pi/2,0,pi/2))
    mirror.scale.y=ratio
    section(old_col)
