extends Node3D
# Positions follow Blender/caturile.py (Turner's painting is no. 7) and cazan.py.
const BED=Vector3(8.351,4.449,-10.64)
const BATH=Vector3(-15.251,-3.2,.094)
const AQUA=preload("res://Decor/Aqua.png")
const HUNTER=preload("res://Decor/Mestervadasz.png")
var h
var sleep=Node3D.new()
var shower=Node3D.new()
var drops=MultiMeshInstance3D.new()
var guest=AnimatedSprite3D.new()
var mocan
var flask_on_table
var stag
var aqua
var elapsed=0.

func setup(game):
	h=game
	h.add_child(self)
	add_child(guest)
	guest.name="Cipri"
	guest.sprite_frames=h.cast_art[6]
	guest.pixel_size=.00175
	guest.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	guest.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	guest.animation_finished.connect(h.idle.bind(guest))
	guest.play("asteptare")
	h.TARGETS["Cipri"]=[Vector3.ZERO,2.24,"St. Prinț Moghior Cipri   ·   Vorbește"]
	stag=porcelain()
	aqua=flask()
	flask_on_table=place(self,aqua,Vector3(.324,.764,-.198))
	flask_on_table.name="TuicaMisterioasa"
	flask_on_table.rotation.y=-.19
	flask_on_table.hide()
	var bottle=place(self,stag,Vector3(.774,1.065,-2.974))
	bottle.name="mestervadász"
	bottle.hide()
	h.bottles.append(bottle)
	h.basepos.append(bottle.position)
	var river=h.get_node("Bolta/SomesVotka")
	river.hide()
	h.bottles.append(river)
	h.basepos.append(river.position)
	mocan=h.get_node("Bolta/Mocan")
	mocan.animation_finished.connect(h.idle.bind(mocan))
	mocan.play("asteptare")
	mocan.hide()
	h.TARGETS["Mocan"]=[mocan.position+Vector3.UP*.15,2.3,"Mocan   ·   Pălmuța de pe Someș"]
	add_child(sleep)
	sleep.position=BED
	sleep.name="RobiSiLupu"
	var duvet=Sprite3D.new()
	duvet.texture=preload("res://Distributie/Somn.png")
	duvet.pixel_size=.0011
	duvet.rotation.x=-PI/2
	duvet.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sleep.add_child(duvet)
	var board=BoxMesh.new()
	board.size=Vector3(.625,.068,.42)
	board.material=material("663e30",.68)
	place(sleep,board,Vector3(-.84,-.131,-.498))
	for i in [-1,1]:
		var post=BoxMesh.new()
		post.material=board.material
		post.size=Vector3(.058,.609,.338)
		place(sleep,post,Vector3(-.84+.241*i,-.468,-.498))
	var vodka=place(sleep,h.bottles[11].mesh,Vector3(-.96,-.097,-.58))
	vodka.scale=Vector3.ONE*.204/vodka.mesh.get_aabb().size.y
	vodka.rotation.y=-.7
	var tiny=place(sleep,stag,Vector3(-.782,-.097,-.46))
	tiny.scale=Vector3.ONE*.432
	tiny.rotation.y=-.54
	add_child(shower)
	shower.position=BATH
	shower.name="NicuInCada"
	var bath=Sprite3D.new()
	shower.add_child(bath)
	bath.texture=preload("res://Distributie/Dus.png")
	bath.pixel_size=.000923
	bath.position=Vector3(.018,1.025,-.267)
	bath.rotation.y=1.161
	bath.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	var pool=CylinderMesh.new()
	pool.top_radius=.395
	pool.bottom_radius=.395
	pool.height=.01
	pool.material=material("39727b",.23)
	pool.material.emission_enabled=true
	pool.material.emission=Color("103039")
	var foam=SphereMesh.new()
	foam.radius=.025
	foam.height=.04
	foam.radial_segments=8
	foam.rings=4
	foam.material=material("d3f8f2",.33)
	for i in 38:
		var rim=Vector2.from_angle(2.4*i)*(.31+.055*sin(i*1.52))
		place(shower,foam,Vector3(rim.x,.73,rim.y*2.03)).scale=Vector3.ONE*(.53+.47*sin(1.748*i))
	place(shower,pool,Vector3(0,.722,0)).scale.z=2.08
	var jet=BoxMesh.new()
	jet.size=Vector3(.004,.076,.004)
	var mat=material("b9edff",.17)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a=.55
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	jet.material=mat
	drops.multimesh=MultiMesh.new()
	drops.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	drops.multimesh.mesh=jet
	drops.multimesh.instance_count=96
	shower.add_child(drops)
	h.TARGETS["SomnRobi"]=[BED,2.1,"Robi și Lupu"]
	h.TARGETS["CadaNicu"]=[BATH+Vector3(0,1.1,-.28),2.52,"Nicu   ·   Vorbește"]

func sync():
	# Nicu moves from the left table to the right, then to the main seat.
	var at=h.seats.find(0)
	guest.position=[Vector3(-.528,1.18,.651),Vector3(-2.358,1.16,.778),Vector3(2.379,1.18,.38),Vector3(2.379,1.18,.38)][at if at>=0 else 3]
	h.TARGETS.Cipri[0]=guest.position+Vector3.UP*.1
	guest.flip_h=at==1
	# Cipri's own flask belongs to his seat, never to the shuffled samples.
	flask_on_table.position=[Vector3(-.321,.764,.018),Vector3(-2.613,.781,1.012),Vector3(2.616,.781,.684),Vector3(.324,.764,-.198)][at if at>=0 else 3]
	guest.visible=h.data.day<3 and h.seats[0]!=6
	sleep.visible=h.data.day>=2 and not h.data.lost
	shower.visible=h.data.day>=3 and not h.data.lost
	h.room.get_node("GunoiNicu").visible=shower.visible
	for i in 4:
		if absent(h.seats[i]):[h.actor,h.get_node("Oaspeti/Ion"),h.get_node("Oaspeti/Vasile"),h.get_node("Oaspeti/Bora")][i].hide()

func absent(id):
	return (id==1 and sleep.visible) or (id==0 and shower.visible)

func _process(dt):
	mocan.visible=(h.data.mocan or h.data.caiac) and not h.data.lost and h.seats[0]!=7
	guest.visible=h.data.day<3 and h.seats[0] not in [6,7] and (h.seats[0]!=0 or (not h.game_view and not h.cinematic and h.mode=="walk") or h.person=="Cipri")
	flask_on_table.visible=guest.visible or (h.seats[0]==6 and not h.secret_fight)
	if not shower.visible or h.cam.global_position.distance_squared_to(BATH)>20.:return
	elapsed+=dt
	for i in 96:
		var s=fposmod(i*.34774+elapsed*(2.+.05*(i%9)),1.)
		var t=s*(.39+.61*s)
		var d=Vector2.from_angle(2.4*i)*(.041+.072*float(i%7)/6.+.114*t)
		drops.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(d.x,2.044-1.339*t,d.y-.401+.134*t)))

func visit(k):
	var dog=k=="SomnRobi"
	h.person=k
	h.walk_return=h.cam.global_transform
	h.cinematic=true
	h.mode="dialog"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if h.camera_tween:h.camera_tween.kill()
	if dog:h.camera_tween=h.look_at_point(BED+Vector3(-.32,1.71,.31),BED+Vector3(.261,0,-.055),64.,.41)
	else:h.camera_tween=h.look_at_point(BATH+Vector3(1.71,1.62,.35),BATH+Vector3(0,1.21,-.19),50.,.41)
	var id=1 if dog else 0
	var opts=[[h.Letter.EVENTS[id][0],h.witness.bind(id)],["Despre cheile hanului",h.story.bind("Vasile" if dog else "Ion")],["Îl las să doarmă" if dog else "Închid ușa",h.leave]]
	h.panel("Robi" if dog else "Nicu","Lupu deschide un ochi. Robi vorbește în somn." if dog else "Dacă tot spăl cămașa, mă spăl și eu. Dă-mi un pic să clătesc rața.",opts,"CAMERA 7" if dog else "BAIA DIN BECI")

func place(parent,mesh,p):
	var b=MeshInstance3D.new()
	b.mesh=mesh
	parent.add_child(b)
	b.position=p
	return b

func material(tint,rough):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(tint)
	m.roughness=rough
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

func surface(mesh,mat,rows,sides,boxy):
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_material(mat)
	for i in rows.size()-1:
		for j in sides:
			for u in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var p=rows[i+u.y]
				var ang=TAU*(j+u.x)/sides
				var x=sin(ang)
				var z=cos(ang)
				if boxy:
					x=signf(x)*pow(absf(x),.37)
					z=signf(z)*pow(absf(z),.37)
				s.set_uv(Vector2(float(j+u.x)/sides,p.x))
				s.add_vertex(Vector3(p.y*x,p.x,p.z*z))
	s.generate_normals()
	s.commit(mesh)

func print_label(mesh,tex,rect,area):
	var mat=material("ffffff",.37)
	mat.albedo_texture=tex
	mat.emission_enabled=true
	mat.emission_texture=tex
	mat.emission_energy_multiplier=.182
	mat.emission=Color.WHITE
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_material(mat)
	for p in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		s.set_uv(rect.position+rect.size*p)
		s.set_normal(Vector3.BACK)
		s.add_vertex(Vector3(area.x*(p.x*2.-1.),area.y-area.z*p.y,area.w))
	s.commit(mesh)

func flask():
	var mesh=ArrayMesh.new()
	var glass=material("bfdaea",.155)
	glass.metallic=.18
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	glass.albedo_color.a=.63
	glass.cull_mode=BaseMaterial3D.CULL_BACK
	var r=.044
	surface(mesh,glass,[Vector3(0,0,0),Vector3(.001,.04,.04),Vector3(.014,r,r),Vector3(.302,r,r),Vector3(.311,.043,.043),Vector3(.337,.019,.019)],32,true)
	surface(mesh,glass,[Vector3(.333,.019,.019),Vector3(.353,.017,.017)],32,false)
	surface(mesh,material("10101d",.32),[Vector3(.341,.021,.021),Vector3(.362,.021,.021),Vector3(.364,.019,.019),Vector3(.364,0,0)],36,false)
	surface(mesh,material("121427",.24),[Vector3(.335,.021,.021),Vector3(.34,.021,.021)],36,false)
	# Project the supplier's label only, without the deposit icon.
	print_label(mesh,AQUA,Rect2(133./320.,47./320.,54./320.,254./320.),Vector4(.031,.311,.285,.0443))
	return mesh

# Turn a cross-section around the local Y axis. Mesh siblings share this geometry
# in the catalogue, on the counter, in the duel and in miniature by the bed.
func turned(mesh,mat,origin,rot,rings,steps=32):
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_material(mat)
	for i in rings.size()-1:
		for j in steps:
			for u in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var p=rings[i+u.y]
				if p is Array:p=Vector2(p[0],p[1])
				var ang=TAU*(j+u.x)/steps
				var v=Vector3(sin(ang)*p.y,p.x,cos(ang)*p.y)
				s.set_uv(Vector2(float(j+u.x)/steps,p.x))
				s.add_vertex(origin+rot*v)
	s.generate_normals()
	s.index()
	s.commit(mesh)

func porcelain():
	var mesh=ArrayMesh.new()
	var glaze=material("e4dbce",.292)
	glaze.emission_enabled=true
	glaze.emission=Color("382d26")
	var gild=material("eeb74c",.237)
	gild.metallic=.63
	var brown=material("ac632c",.81)
	var centre=Vector3(0,.121,0)
	var flat=Basis(Vector3.RIGHT,PI/2)
	turned(mesh,glaze,centre,flat,[Vector2(-.045,0),Vector2(-.045,.078),Vector2(-.041,.088),Vector2(-.03,.099),Vector2(-.014,.105),Vector2(0,.107),Vector2(.016,.105),Vector2(.032,.1),Vector2(.042,.095),Vector2(.0455,.087),Vector2(.047,.08),Vector2(.047,0)],64)
	turned(mesh,gild,centre,flat,[Vector2(.0444,.092),Vector2(.0466,.091),Vector2(.0469,.089),Vector2(.0465,.088)],64)
	turned(mesh,glaze,Vector3.ZERO,Basis.IDENTITY,[Vector2(.193,.058),Vector2(.215,.045),Vector2(.23,.033),Vector2(.244,.025),Vector2(.256,.025),Vector2(.26,.027),Vector2(.291,.027),Vector2(.293,.024),Vector2(.293,0)])
	turned(mesh,gild,Vector3.ZERO,Basis.IDENTITY,[Vector2(.252,.0255),Vector2(.255,.026)])
	turned(mesh,brown,Vector3.ZERO,Basis.IDENTITY,[Vector2(.292,.02),Vector2(.305,.023),Vector2(.308,.021),Vector2(.308,0)])
	for d in [-1,1]:
		var shoulder=centre+Vector3(.076*d,.076,0)
		var rot=Basis(Vector3.BACK,-.69*d)
		turned(mesh,glaze,shoulder,rot,[Vector2(-.019,.024),Vector2(.014,.014),Vector2(.024,.012),Vector2(.027,.009),Vector2(.027,0)],20)
		turned(mesh,gild,shoulder,rot,[Vector2(.021,.0134),Vector2(.023,.0131)],20)
		var foot=Vector3(.061*d,0.,0.)
		turned(mesh,glaze,foot,Basis.IDENTITY,[Vector2(.002,.012),Vector2(.016,.015),Vector2(.056,.026)],20)
		turned(mesh,gild,foot,Basis.IDENTITY,[Vector2(0,0),Vector2(0,.012),Vector2(.003,.013)],20)
	var art=material("fffffa",.255)
	art.albedo_texture=HUNTER
	art.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	art.albedo_color=Color("fffbf2")
	var tile=SurfaceTool.new()
	tile.begin(Mesh.PRIMITIVE_TRIANGLES)
	tile.set_material(art)
	for j in 64:
		for local in [Vector2.ZERO,Vector2.from_angle(TAU*j/64.),Vector2.from_angle(TAU*(j+1)/64.)]:
			tile.set_normal(Vector3.BACK)
			tile.set_uv(Vector2((198.+118.*local.x)/480.,(414.-114.*local.y)/640.))
			tile.add_vertex(centre+Vector3(local.x*.0879,local.y*.0879,.04735))
	tile.commit(mesh)
	return mesh
