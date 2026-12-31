extends "res://Han/vis.gd"

const DESK=preload("res://Decor/PostC1.glb")
const CHAIR=preload("res://Decor/ScaunC1.glb")
const WALL=4.34
const END=6.2
const STEP=1.05
const DISPLAY=preload("res://Han/C1/ecran.gdshader")
const LINO=preload("res://Han/C1/lemn.gdshader")
var pcs=[]
var solid=[]
var hurdles=[]
var lamps=[]
var room_env=Environment.new()
var clock_hands=[]
var graphite=material("20232b")
var plaster=material("e1e4ee")
var ochre=material("dbd5c1")
var pine=material("247054")
var steel=material("888d96",0.,.32)
var gold=material("eba341",.19,.25)
var cherry=material("b21e31",.09,.24)
var beech=material("bd8659")
var navy=material("11293d")
var stripe=material("ecb64e",.17)
var guide=material("f1e7ce",.48)
var lamp_strip=material("f6f7ff",1.3)
var emergency=material("ff5d43",.8)
var rng=RandomNumberGenerator.new()
var desk_places=[]
var chair_places=[]
var base_light
var props=[]
var terminal_color=Color("78deff")

func build_room():
	rng.seed=12152026
	cam.environment=room_env
	room_env.background_mode=Environment.BG_COLOR
	room_env.background_color=Color("99afca")
	room_env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	room_env.ambient_light_color=Color("e1eaff")
	room_env.ambient_light_energy=.582
	room_env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	room_env.tonemap_exposure=.97
	room_env.tonemap_white=3.1
	base_light=DirectionalLight3D.new()
	add_child(base_light)
	base_light.rotation_degrees=Vector3(-79,72,0)
	base_light.light_color=Color("fff4df")
	base_light.light_energy=.095
	base_light.shadow_enabled=true
	base_light.directional_shadow_max_distance=20.
	base_light.shadow_blur=2.7
	base_light.shadow_normal_bias=.64
	var ground=ShaderMaterial.new()
	ground.shader=LINO
	box(self,Vector3(0,-.045,0),Vector3(WALL*2,.09,END*2),ground)
	box(self,Vector3(0,3.455,0),Vector3(WALL*2,.1,END*2),plaster)
	for side in [-1,1]:
		for i in 3:
			var mat=[ochre,plaster,graphite][i]
			var y=[.592,2.29,.047][i]
			var high=[1.184,2.23,.094][i]
			var depth=.16 if i==2 else .12
			box(self,Vector3(0,y,side*(END+.06)),Vector3(WALL*2,high,depth),mat)
			box(self,Vector3(side*(WALL+.06),y,0),Vector3(depth,high,END*2),mat)
	for child in get_children():
		if child is MeshInstance3D:child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 3:
		for j in 4:
			var p=Vector3(2.55*(i-1),3.37,2.83*(j-1.5))
			box(self,p,Vector3(.51,.058,1.34),steel).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for k in [-1,0,1]:box(self,p+Vector3(k*.154,-.035,0),Vector3(.126,.025,1.28),lamp_strip).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-2.27,2.27]:
		for z in [-3.1,2.65]:
			var lamp=OmniLight3D.new()
			add_child(lamp)
			lamps.append(lamp)
			lamp.position=Vector3(x,3.1,z)
			lamp.omni_range=5.1
			lamp.light_color=Color("fff5e2")
			lamp.light_energy=.42
	windows()
	# Two walls and a central double island with three seats facing the coat hooks.
	for i in 8:post(Vector3(-WALL+.36,0,-3.65+STEP*i),PI/2)
	for i in 6:post(Vector3(WALL-.36,0,-4.15+STEP*i),-PI/2)
	for side in [-1,1]:
		for i in 6:post(Vector3(side*.36,0,-3.1+STEP*i),side*PI/2)
	for i in 3:post(Vector3((i-1)*STEP,0,-3.1-STEP*.5-.36),PI)
	furniture()
	batch(DESK,desk_places,true)
	batch(CHAIR,chair_places,false)
	details()
	var first=get_child_count()
	traps()
	for i in range(first,get_child_count()):
		props.append(get_child(i))
		get_child(i).hide()

func post(p,angle):
	var basis3=Basis(Vector3.UP,angle)
	var front=basis3.z
	var frame=Transform3D(basis3,p)
	desk_places.append(frame)
	# Seat down on the desktop, back hanging over the near lip, feet up.
	var c=p+front*.214+Vector3.UP*1.238
	chair_places.append(Transform3D(basis3*Basis(Vector3.BACK,PI),c))
	block(p,.72 if absf(front.x)>.5 else STEP,STEP if absf(front.x)>.5 else .72)
	var panel=ShaderMaterial.new()
	panel.shader=DISPLAY
	panel.set_shader_parameter("ink",terminal_color)
	var location=frame*Vector3(0,1.025,.111)
	var plane=QuadMesh.new()
	plane.size=Vector2(.479,.265)
	var display=obj(self,plane,panel,location)
	display.rotation.y=angle
	var tag=Label3D.new()
	display.add_child(tag)
	tag.position=Vector3(0,0,.002)
	tag.font_size=42
	tag.pixel_size=.00126
	tag.outline_size=0
	tag.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tag.modulate=terminal_color
	tag.text="C1   /   %02d"%(pcs.size()+1)
	var led=box(self,frame*Vector3(.222,.879,.11),Vector3(.014,.006,.007),guide)
	led.rotation.y=angle
	pcs.append({"pos":location,"dir":front,"label":tag,"panel":panel,"led":led,"state":0})

func batch(asset,placements,is_desk):
	var source=asset.instantiate()
	var src=source.find_children("*","MeshInstance3D",true,false)[0]
	var mesh=src.mesh
	var multi=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=mesh
	multi.instance_count=placements.size()
	for i in placements.size():multi.set_instance_transform(i,placements[i]*src.transform)
	var node=MultiMeshInstance3D.new()
	add_child(node)
	node.multimesh=multi
	if is_desk:
		var grain=ShaderMaterial.new()
		grain.shader=LINO
		grain.set_shader_parameter("surface",1)
		for s in mesh.get_surface_count():
			if mesh.surface_get_material(s).resource_name=="Fag":
				var copy=mesh.duplicate()
				copy.surface_set_material(s,grain)
				multi.mesh=copy
	source.free()

func block(p,w,d):
	solid.append(Rect2(p.x-w*.5,p.z-d*.5,w,d))

func deploy():
	for piece in props:piece.show()

func windows():
	var blind=material("ad9f89",.108)
	var glass=material("bccfe7",.61)
	var seal=material("5c6471")
	for i in 8:
		var z=-5.26+1.481*i
		var bottom=.94+[.28,.09,.19,.16,.03,.095,.07,.07][i]
		if i in [3,6]:box(self,Vector3(WALL-.107,2.38,z),Vector3(.062,.046,1.461),plaster)
		box(self,Vector3(WALL-.038,1.965,z),Vector3(.055,2.12,1.44),glass)
		box(self,Vector3(WALL-.082,(3.+bottom)*.5,z),Vector3(.043,3.-bottom,1.351),blind)
		box(self,Vector3(WALL-.107,bottom,z),Vector3(.062,.029,1.37),seal)
		for y in [.91,3.04]:box(self,Vector3(WALL-.119,y,z),Vector3(.228,.07,1.481),plaster)
		box(self,Vector3(WALL-.082,2.,z-.715),Vector3(.159,2.146,.092),plaster)
		if i%2==1:
			box(self,Vector3(WALL-.088,.51,z),Vector3(.15,.644,1.21),plaster)
			for j in 19:box(self,Vector3(WALL-.168,.51,z+.06*(j-9)),Vector3(.015,.593,.018),steel)
	for j in 96:
		var p=Vector3(WALL-.157,.98+.018*sin(j*.47),-5.8+j*.123)
		ball(self,p,Vector3(.042,.046,.09),[pine,pine,pine,navy][j%4])
		if j%7==2:ball(self,p+Vector3(-.037,.04,0),Vector3.ONE*.037,cherry)

func furniture():
	# Roll-front cabinet, lectern, printer and a screen facing the teacher.
	var lectern=Vector3(WALL-1.28,0,3.33)
	desk_places.append(Transform3D(Basis(Vector3.UP,PI/2),lectern))
	var seat=lectern+Vector3(.735,0,0)
	box(self,seat+Vector3.UP*.475,Vector3(.41,.036,.458),beech)
	box(self,seat+Vector3(.237,.751,0),Vector3(.035,.249,.411),beech).rotation.z=-.165
	for side in [-1,1]:
		for k in [-1,1]:
			rod(self,seat+Vector3(.193*k,.01,.208*side),seat+Vector3(.144*k,.458,.165*side),.012,.011,graphite)
		rod(self,seat+Vector3(.144,.458,.165*side),seat+Vector3(.244,.824,.165*side),.011,.011,graphite)
	chair_places.append(Transform3D(Basis(Vector3.UP,-.62),Vector3(3.256,0,-5.074)))
	block(Vector3(3.256,0,-5.074),.538,.557)
	block(lectern+Vector3(.28,0,0),1.31,1.15)
	box(self,lectern+Vector3(-.288,.388,0),Vector3(.049,.686,1.026),beech)
	for side in [-1,1]:box(self,lectern+Vector3(0,.375,side*.493),Vector3(.665,.736,.045),beech)
	box(self,Vector3(WALL-.355,.41,4.65),Vector3(.68,.82,1.03),beech)
	block(Vector3(WALL-.355,0,4.65),.68,1.03)
	for j in 3:box(self,Vector3(WALL-.361,.88+.075*j,4.425),Vector3(.4,.073,.53),[plaster,graphite,plaster][j])
	box(self,Vector3(WALL-.42,1.089,4.425),Vector3(.376,.016,.344),guide)
	for i in 2:
		var x=WALL-1.02+i*.637
		box(self,Vector3(x,1.076,-5.831),Vector3(.628,2.152,.704),beech)
		box(self,Vector3(x-.235*(2*i-1),.967,-5.456),Vector3(.018,.161,.032),steel)
	block(Vector3(WALL-.705,0,-5.816),1.4,.785)
	var rack=Vector3(-.84,1.792,-6.167)
	box(self,rack,Vector3(4.23,.072,.036),steel)
	for i in 21:
		var a=rack+Vector3((i-10)*.199,0,.05)
		rod(self,a,a+Vector3(0,.073,.062),.012,.013,graphite)
	for i in [3,4,16]:
		var a=rack+Vector3((i-10)*.199,-.422,.11)
		var coat=navy if i!=4 else graphite
		rod(self,a-Vector3.UP*.43,a+Vector3.UP*.435,.188,.095,coat)
		for side in [-1,1]:rod(self,a+Vector3(.17*side,-.22,.04),a+Vector3(.058*side,.327,0),.061,.107,coat)
	var tree=Vector3(2.32,0,-5.491)
	block(tree,1.,1.)
	rod(self,tree,tree+Vector3.UP*.66,.07,.056,beech)
	for j in 8:
		var p=tree+Vector3.UP*(.226+.203*j)
		rod(self,p,p+Vector3.UP*.617,.571-.049*j,.014,pine)
		for k in 14:
			var a=k*TAU/14.+j*.822
			var d=Vector3(cos(a),0,sin(a))
			var radial=.601-.051*j
			rod(self,p+d*radial-Vector3.UP*rng.randf_range(.02,.117),p+Vector3.UP*.24+d*(radial-.231),.012,.119,pine)
	for j in 57:
		var a=j*2.402
		var b=j/57.
		var p=tree+Vector3(cos(a)*(.533-.371*b),.318+1.597*b,sin(a)*(.533-.371*b))
		ball(self,p,Vector3.ONE*.053,[cherry,gold,plaster][j%3])
		if j%3==0:ball(self,p+Vector3(0,.073,0),Vector3.ONE*.022,guide)
	for j in 4:box(self,tree+Vector3.UP*2.207,Vector3(.038,.273,.041),gold).rotation.z=PI*.25*j
	# Notebooks and the clock on the end of the island.
	for i in 4:
		var p=Vector3(-.532+i*.313,.754,2.497-.035*(i%2))
		var a=.235*sin(i*3.8+1.)
		box(self,p,Vector3(.161,.021,.202),plaster).rotation.y=a
		box(self,p+Vector3.UP*.012,Vector3(.166,.005,.208),[cherry,pine][i%2]).rotation.y=a
	var dial=Vector3(.045,.944,2.55)
	rod(self,dial,dial+Vector3.BACK*.041,.193,.193,graphite)
	rod(self,dial+Vector3.BACK*.041,dial+Vector3.BACK*.046,.178,.178,plaster)
	for i in 12:
		var a=i*PI/6.
		box(self,dial+Vector3(.148*sin(a),.148*cos(a),.05),Vector3(.009,.027,.005),graphite).rotation.z=-a
	for i in 2:
		var link=Node3D.new()
		add_child(link)
		link.position=dial+Vector3.BACK*(.057+.004*i)
		box(link,Vector3(0,.048+.024*i,0),Vector3(.012,.1+.048*i,.006),graphite)
		clock_hands.append(link)
		link.rotation.z=-2.-i*2.
	box(self,Vector3(-.35,1.61,6.137),Vector3(4.41,1.433,.087),steel)
	box(self,Vector3(-.35,1.61,6.082),Vector3(4.325,1.361,.035),plaster)
	box(self,Vector3(-3.416,1.139,6.132),Vector3(1.195,2.278,.121),beech)
	box(self,Vector3(-3.416,1.139,6.062),Vector3(1.033,2.168,.041),ochre)
	box(self,Vector3(-3.826,1.027,6.019),Vector3(.163,.029,.045),steel)

func traps():
	# Low cable reels and equipment cases leave a way round or over every obstacle.
	for spec in [[-2.54,.025,.486,.415],[2.37,-1.525,.96,.407],[.59,4.403,.422,1.59],[-1.85,-5.32,.37,.79]]:
		var x=spec[0]
		var z=spec[1]
		var dx=spec[2]
		var dz=spec[3]
		hurdles.append(Rect2(x-dx*.5,z-dz*.5,dx,dz))
		box(self,Vector3(x,.183,z),Vector3(dx,.366,dz),navy)
		for y in [.036,.316]:
			box(self,Vector3(x,y,z),Vector3(dx+.009,.063,dz+.009),stripe)
		for side in [-1,1]:
			box(self,Vector3(x+dx*.351*side,.373,z),Vector3(.042,.022,dz),graphite)
		box(self,Vector3(x,.418,z),Vector3(.185,.048,.045),steel)

func details():
	# Dark pools under tubular legs and chair feet anchor the repeating furniture.
	var gradient=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.,.39,.71,1.])
	gradient.colors=PackedColorArray([Color(.04,.023,.013,.55),Color(.035,.022,.018,.4),Color(.03,.02,.018,.148),Color(0,0,0,0)])
	var texture=GradientTexture2D.new()
	texture.gradient=gradient
	texture.width=128
	texture.height=128
	texture.fill=GradientTexture2D.FILL_RADIAL
	texture.fill_from=Vector2(.5,.5)
	texture.fill_to=Vector2(.5,0.)
	var contact=material("ffffff")
	contact.albedo_texture=texture
	contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for item in desk_places:
		var q=PlaneMesh.new()
		q.size=Vector2(1.871,1.421) if item in desk_places else Vector2(1.01,.896)
		var shadow=obj(self,q,contact,item.origin+Vector3.UP*.006)
		shadow.basis=item.basis
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2:
		var z=4.132+i*.49
		for j in 3:
			box(self,Vector3(WALL-.698,.19+.24*j,z),Vector3(.017,.231,.44),beech)
			box(self,Vector3(WALL-.718,.245+.24*j,z),Vector3(.027,.02,.162),steel)
	var p=Vector3(WALL-.381,.836,4.967)
	ball(self,p+Vector3.UP*.216,Vector3(.147,.232,.151),cherry)
	ball(self,p+Vector3.UP*.432,Vector3(.122,.142,.118),plaster)
	ball(self,p+Vector3(-.109,.466,-.016),Vector3(.039,.038,.045),beech)
	rod(self,p+Vector3.UP*.534,p+Vector3(.055,.778,.024),.138,.009,cherry)
	ball(self,p+Vector3(.055,.778,.024),Vector3.ONE*.039,plaster)
	for side in [-1,1]:ball(self,p+Vector3(-.034,.073,side*.091),Vector3(.107,.067,.061),graphite)
	for j in 23:
		var z=-4.5+.322*j
		rod(self,Vector3(-WALL+.016,1.282,z),Vector3(-WALL+.021,1.281,z+.32),.004,.004,steel)
	var can=Vector3(-WALL+.141,1.356,-5.447)
	rod(self,can-Vector3.UP*.27,can+Vector3.UP*.213,.107,.107,cherry)
	ball(self,can+Vector3.UP*.209,Vector3(.107,.056,.107),cherry)
	rod(self,can-Vector3.UP*.13,can+Vector3.UP*.136,.11,.11,plaster)
	box(self,can+Vector3.UP*.292,Vector3(.059,.062,.27),graphite)
	var calendar=Vector3(WALL-.16,1.38,4.056)
	box(self,calendar,Vector3(.01,.391,.295),plaster)
	box(self,calendar+Vector3(-.01,.135,0),Vector3(.012,.118,.282),navy)
	for j in 5:
		for k in 7:box(self,calendar+Vector3(-.01,.039-.048*j,(k-3)*.039),Vector3(.012,.012,.02),graphite if k<5 else cherry)
	# Dry-erase marker rail, brush, switches and chalk notes in the reflection.
	box(self,Vector3(-.35,.956,6.042),Vector3(4.29,.032,.107),steel)
	box(self,Vector3(-1.77,.991,6.041),Vector3(.168,.04,.063),navy)
	for j in 3:box(self,Vector3(.13+.21*j,.992,6.043),Vector3(.165,.024,.021),[cherry,navy,pine][j])
	var note=Label3D.new()
	add_child(note)
	note.position=Vector3(.675,1.813,6.058)
	note.rotation.y=PI
	note.font_size=42
	note.outline_size=0
	note.pixel_size=.00246
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	note.modulate=Color("2e486b")
	note.text="15 decembrie    /    C1\n\nwhile (true) {\n     caută();\n}"
	for j in 2:
		box(self,Vector3(-2.688+.113*j,1.23,6.167),Vector3(.093,.1,.041),plaster)
	for k in 3:
		box(self,Vector3(WALL-1.476,.748+k*.005,3.588),Vector3(.241,.004,.163),plaster).rotation.y=-.068+k*.074
