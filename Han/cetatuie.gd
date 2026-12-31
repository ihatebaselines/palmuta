extends "res://Han/peisaj.gd"
# A separate, compressed view from the south bank. Units are metres and the
# river surface is y=0, including in the low camera used for the reflection.
const FLIP = Basis(Vector3.RIGHT,Vector3.DOWN,Vector3.BACK)
var cam = Camera3D.new()
var mirror = Camera3D.new()
var water = ShaderMaterial.new()
var reflection = SubViewport.new()
var birds = []
var vapour

func build(options):
	name = "Cetatuie"
	detailed = options.Umbre>=2 and options.Scara>=1. and options.Contur>=2
	position = Vector3(0,0,-650)
	rng.seed = 1902
	add_child(cam)
	cam.far = 400.
	cam.near = .031
	cam.cull_mask = CITY|RIVER|SHORE
	cam.environment = dawn()
	cam.make_current()
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.light_cull_mask = CITY|SHORE
	sun.rotation = Vector3(-.41,2.38,0)
	sun.light_color = Color("ffbe91")
	sun.light_energy = 1.06
	sun.shadow_enabled = options.Umbre>=1
	sun.directional_shadow_max_distance = 69.
	sun.shadow_bias = .055
	if detailed:
		sun.shadow_blur=2.15
		sun.directional_shadow_max_distance=110.
		sun.directional_shadow_blend_splits=true
	bluff()
	citadel()
	quay()
	footbridge()
	beach()
	if detailed:
		preload("res://Han/faleza.gd").new().build(self)
		atmosphere()
	flush()
	river(options)

func dawn():
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = preload("res://Han/cer_gilau.gd").make_sky(Sky.RADIANCE_SIZE_64)
	var sky = ShaderMaterial.new()
	sky.shader = preload("res://Han/cluj_zori.gdshader")
	sky.set_shader_parameter("noise_map",ROCK)
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bacaf9")
	env.ambient_light_energy = .84
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_light_color = Color("b886a2")
	env.fog_density = .00246
	env.fog_sky_affect = .04
	return env

# Batch repeated beams, balcony panels, branches and river stones by surface.
func hill(x,z):
	x-=33.
	var crest = 1.-smoothstep(39.,122.,absf(x+8.))
	var up = smoothstep(52.,124.,-z)
	return 3.8+up*(12.+17.*crest)+(1.-up)*(.9*sin(x*.19+z*.27)+.66*sin(x*.43-z*.14))

func bluff():
	var surf=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 59:
		for i in 121:
			var x=3.*i-180.
			var z=-51.-2.*j
			surf.set_uv(Vector2(x,z)*.066)
			surf.add_vertex(Vector3(x,hill(x,z),z))
			if i and j:
				var k=j*121+i
				for o in [-122,-121,0,-122,0,-1]:surf.add_index(k+o)
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=ROCK
	mat.albedo_color=Color("dfd2ed")
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	surf.generate_normals()
	var land=MeshInstance3D.new()
	land.mesh=surf.commit()
	land.material_override=mat
	land.layers=CITY
	add_child(land)
	for i in 450:
		var x=randf_between(-126.,124.)
		var z=randf_between(-137.,-56.)
		if z< -114. and absf(x-33.)<46.:continue
		if absf(x-39.-sin((-56.-z)/1.41*.28)*8.8)<4.:continue
		var ht=randf_between(3.,10.)
		var p=Vector3(x,hill(x,z)-.35,z)
		if i%3==0:
			tree(p,ht)
		else:
			var dim=Vector3(randf_between(3.,7.),ht*.82,randf_between(4.,7.))
			var center=p+Vector3.UP*ht*.21
			piece("bush",center,dim,["3a3845","423c47","363647","58444a","3a3541"][i%5])
			for j in 3:
				var patch = Vector3(sin(2.*j+i)*dim.x*.17,.26*dim.y,cos(2.*j+i)*dim.z*.19)
				piece("snow",center+patch,dim*Vector3(.62,.42,.65),"9a92a4")
			if i%2==0:tree(p,ht*1.25)
	for i in 46:
		var z=-56.-i*1.41
		var x=39.+sin(i*.28)*8.8
		var p=Vector3(x,hill(x,z)+2.6,z)
		halo(p+Vector3.BACK*.3,3.8,"ff8538")
		piece("lit",p,Vector3(.28,.29,.28),"ffb867")
		piece("solid",p-Vector3.UP,Vector3(.1,2.,.1),"241f33")

func citadel():
	# Horizontal balcony strips and recessed rooms of the Belvedere.
	var center=Vector3(7.,32.6,-135.)
	piece("stucco",center+Vector3.UP*10.,Vector3(46.,20.,16.),"ddd6de")
	for floor_id in 7:
		var p=center+Vector3(0,1.33+2.89*floor_id,8.1)
		piece("solid",p,Vector3(45.4,2.26,.36),"343041")
		for col in 18:
			var a=p+Vector3(2.46*col-20.92,0,.24)
			if rng.randf()>.62:
				piece("lit",a,Vector3(1.95,1.94,.08),"ffc875" if rng.randf()>.5 else "cf8c61")
			piece("solid",a+Vector3(1.12,0,.23),Vector3(.19,2.67,1.1),"dad2d2")
		piece("solid",p+Vector3(0,-.96,1.1),Vector3(46.,.87,.31),"f7ebdc")
		piece("solid",p+Vector3(0,-.38,1.13),Vector3(45.9,.079,.26),"382d38")
	piece("solid",center+Vector3.UP*20.8,Vector3(48.,.8,20.),"faf2eb")
	piece("solid",center+Vector3(0,21.9,0),Vector3(31.,2.2,12.),"75606a")
	var text=Label3D.new()
	text.text="B E L V E D E R E"
	text.font_size=75
	text.pixel_size=.044
	text.position=center+Vector3(0,22.64,8.82)
	text.modulate=Color("fff1bf")
	text.outline_size=4
	text.layers=CITY
	add_child(text)
	var base=Vector3(58.,hill(58.,-124.),-124.)
	piece("limestone",base+Vector3.UP*.8,Vector3(6.,1.7,5.),"e6cdbc")
	var dark="282535"
	for s in [-1,1]:
		var stem=base+Vector3(s*.61,0,0)
		beam(stem,stem+Vector3.UP*19.,.46,dark)
		beam(stem+Vector3(0,1.6,0),stem+Vector3(2.3*s,1.6,0),.47,dark)
		beam(stem+Vector3(2.3*s,1.6,0),stem+Vector3(0,9.,0),.34,dark)
		piece("solid",base+Vector3.UP*(13.76+s*.54),Vector3(10.47,.5,1.11),dark)
		piece("lit",base+Vector3(s*.56,10.,.25),Vector3(.15,17.4,.1),"ffe8bc")
	piece("solid",base+Vector3.UP*19.,Vector3(1.68,.37,1.2),dark)
	piece("lit",base+Vector3(0,13.74,.56),Vector3(10.28,.21,.08),"ffe4aa")

func quay():
	piece("limestone",Vector3(0,1.51,-44.),Vector3(350.,3.91,3.),"baaeaa")
	piece("solid",Vector3(0,3.52,-48.7),Vector3(340.,.19,13.),"d6d8ec")
	for i in 200:
		var stone=Vector3(randf_between(-93.,98.),-.16,randf_between(-42.25,-40.2))
		var d=randf_between(.51,1.7)
		piece("rock",stone,Vector3(d*1.4,d,d),"95828b")
	for j in range(-12,13):
		var x=j*10.
		var house = (j< -2 or j>11 or j==3) if detailed else (j not in [-1,0,1,2,3])
		if house:villa(x,-54.-randf_between(0.,2.),9.95,rng.randi_range(2,4))
		if j in [0,1]:villa(x,-58.,9.85,2 if j==1 else 3)
		if j!=-1 or not detailed:tree(Vector3(x+randf_between(-2.,2.),3.42,-47.),randf_between(5.4,11.4))
		var lamp=Vector3(x-2.6,3.6,-42.77)
		piece("solid",lamp+Vector3.UP*1.89,Vector3(.112,3.87,.112),"253043")
		piece("solid",lamp+Vector3.UP*4.3,Vector3(.51,.119,.51),"2b2a34")
		piece("lit",lamp+Vector3.UP*4.,Vector3(.34,.55,.34),"ffe0a6")
		halo(lamp+Vector3(0,4.,.27),6.5,"ffa442")
		halo(lamp+Vector3(0,4.,.27),1.83,"ffbb62")
		piece("solid",lamp+Vector3.UP*.43,Vector3(.284,.81,.284),"263449")
		piece("solid",lamp+Vector3(0,-1.69,.294),Vector3(.69,3.56,.36),"736171")
		piece("solid",lamp+Vector3(0,-.17,.348),Vector3(1.,.254,.4),"bda7a9")
		piece("solid",lamp+Vector3(0,-2.61,.62),Vector3(.41,1.42,.34),"35364a")
		piece("solid",lamp+Vector3.UP*.57,Vector3(.061,1.04,.061),"2b3341")
	for i in range(-440,441):
		piece("solid",Vector3(i*.284,4.1,-42.42),Vector3(.056,.99,.056),"323449")
	for dy in [.38,.96]:
		piece("solid",Vector3(0.,3.64+dy,-42.42),Vector3(220.,.066,.083),"3e3542")

func footbridge():
	# Elisabeta footbridge, with two steel lattices and a pedestrian deck.
	var steel="5284a0"
	var dark="233b54"
	var x=-11.2
	var z=-17.5
	piece("solid",Vector3(x,3.46,z),Vector3(3.76,.29,51.),dark)
	for s in [-1,1]:
		var p=Vector3(x+1.87*s,3.56,z)
		for y in [-.23,.99,3.13]:
			piece("solid",p+Vector3.UP*y,Vector3(.201,.22,51.),steel)
			piece("solid",p+Vector3.UP*(y+.123),Vector3(.19,.035,51.),"f0e2e1")
		for i in 17:
			var a=p+Vector3(0,0,i*3.-25.5)
			var b=a+Vector3.BACK*3.
			beam(a,a+Vector3.UP*3.11,.144,steel)
			beam(a,b+Vector3.UP*3.11,.118,steel)
			beam(a+Vector3.UP*3.11,b,.124,steel)
			if i%2==0:
				beam(a+Vector3.UP*3.11,a+Vector3(-3.74*s,3.11,0),.142,steel)
				piece("lit",a+Vector3(0,2.96,0),Vector3(.206,.22,.186),"ffcf81")
				halo(a+Vector3(.17,2.89,0),2.6,"ffaa41")
			for j in 9:
				piece("solid",a+Vector3(0,.49,j*.333),Vector3(.041,1.04,.041),dark)
		for side in [-1,1]:
			piece("limestone",Vector3(x+1.16*s,1.54,z+side*24.),Vector3(2.94,3.42,4.4),"b5aaaa")
	for j in 7:
		var b=Node3D.new()
		add_child(b)
		for s in [-1,1]:
			var wing=MeshInstance3D.new()
			wing.mesh=BoxMesh.new()
			wing.layers=CITY
			wing.scale=Vector3(.48,.068,.174)
			wing.position.x=.21*s
			wing.material_override=StandardMaterial3D.new()
			wing.material_override.albedo_color=Color("2d2332")
			b.add_child(wing)
		birds.append(b)

func beach():
	# Flat river stone and smaller wet pebbles at the water's edge.
	piece("rock",Vector3(.32,-.085,-.76),Vector3(.62,.27,.54),"b3a5a4")
	for j in 17:
		var theta=j*2.399
		var r=.245+.134*(j%3)
		var pebble=Vector3(.32+r*sin(theta),-.014,-.76+r*cos(theta))
		var size=.084+.07*(1.+cos(j*5.31))
		piece("rock",pebble,Vector3(size,size*.53,size*.87),"b5aba8",Basis(Vector3.UP,theta))
	for k in 6:
		piece("rock",Vector3(0.,-.53+k*.074,1.52+k*.53),Vector3(45.,1.16,4.82),"c5bebe")
	for j in 246:
		var x=randf_between(-8.,8.)
		var d=randf_between(.065,.41)*(.42+absf(x)*.32)
		var z=randf_between(-2.44,1.6)-.29*absf(x)
		var p=Vector3(x,-.047+.066*z,z)
		var rot=Basis(Vector3.UP,randf_between(-2.,2.))*Basis(Vector3.RIGHT,randf_between(-.3,.3))
		var size=Vector3(d*1.51,d,d*1.23)
		piece("rock",p,size,"c1a8ac",rot)
		if p.y+d*.41>.11:piece("snow",p+Vector3.UP*d*.205,size*Vector3(.88,.7,.95),"f3edec",rot)
	for j in 16:
		var x=randf_between(2.46,4.36)*(-1 if j%2 else 1)
		var p=Vector3(x,-.028,randf_between(-2.4,-1.7))
		for k in 11:
			var tip=p+Vector3(randf_between(-.28,.28),randf_between(.24,.74),randf_between(-.33,.33))
			beam(p,tip,.006,"9e744f","grass")
			if k%3==0:beam(tip,tip+(tip-p)*.18,.014,"b5855a","grass")
	tree(Vector3(4.,.23,-1.4),9.35)
	tree(Vector3(-5.,.13,-2.61),8.6)

func atmosphere():
	var layer=MeshInstance3D.new()
	layer.name="Abur"
	layer.layers=SHORE
	layer.position=Vector3(0,1.51,-21.)
	layer.mesh=BoxMesh.new()
	layer.mesh.size=Vector3(180.,3.,34.)
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vapour=ShaderMaterial.new()
	vapour.shader=preload("res://Han/cluj_abur.gdshader")
	vapour.set_shader_parameter("mist",ROCK)
	layer.material_override=vapour
	add_child(layer)
	var snow=GPUParticles3D.new()
	snow.name="Fulgi"
	snow.amount=1800
	snow.lifetime=9.
	snow.fixed_fps=30
	snow.preprocess=7.
	snow.visibility_aabb=AABB(Vector3(-32.,-11.,-24.),Vector3(64.,24.,48.))
	snow.position=Vector3(0,9.,-21.)
	snow.layers=SHORE
	snow.use_fixed_seed=true
	snow.seed=246
	snow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var particles=ParticleProcessMaterial.new()
	particles.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particles.emission_box_extents=Vector3(23.,1.,18.)
	particles.direction=Vector3(.34,-1.,.04)
	particles.spread=19.
	particles.gravity=Vector3(.04,-.05,0)
	particles.initial_velocity_min=.96
	particles.initial_velocity_max=1.6
	particles.scale_min=.33
	particles.scale_max=1.
	var fade=Gradient.new()
	fade.offsets=PackedFloat32Array([0.,.11,.84,1.])
	fade.colors=PackedColorArray([Color.TRANSPARENT,Color.WHITE,Color.WHITE,Color.TRANSPARENT])
	var gradient=GradientTexture1D.new()
	gradient.gradient=fade
	particles.color_ramp=gradient
	snow.process_material=particles
	var flake=QuadMesh.new()
	flake.size=Vector2(.021,.026)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo=true
	m.albedo_color=Color(1.,.95,.87,.46)
	flake.material=m
	snow.draw_pass_1=flake
	add_child(snow)

func river(options):
	# A mirrored camera sees the skyline, but never its own water mesh.
	add_child(reflection)
	reflection.world_3d=get_viewport().world_3d
	var pixels=Vector2(get_viewport().size)
	var width=mini(int(pixels.x),960 if options.Umbre>=2 else 640)
	reflection.size=Vector2i(width,maxi(2,roundi(width*pixels.y/maxf(1.,pixels.x))))
	reflection.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	reflection.add_child(mirror)
	mirror.cull_mask=CITY
	mirror.far=cam.far
	mirror.near=cam.near
	mirror.environment=cam.environment
	mirror.make_current()
	var mesh=MeshInstance3D.new()
	mesh.mesh=PlaneMesh.new()
	mesh.mesh.size=Vector2(380.,46.)
	if detailed:
		mesh.mesh.subdivide_width=610
		mesh.mesh.subdivide_depth=150
	mesh.position.z=-20.
	mesh.layers=RIVER
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.shader=preload("res://Han/cluj_apa.gdshader")
	water.set_shader_parameter("noise_map",NOISE)
	water.set_shader_parameter("detailed",detailed)
	water.set_shader_parameter("field",preload("res://Han/SomesFFT.res"))
	water.set_shader_parameter("reflection",reflection.get_texture())
	mesh.material_override=water
	add_child(mesh)

func frame(t,motion):
	if detailed:
		vapour.set_shader_parameter("running",t)
		willow.set_shader_parameter("running",t)
	var lift=smoothstep(1.86,4.35,t)
	# Search the bridge, hesitate, then check the opposite bank before
	# settling on the hill. Reduced motion keeps the looks but loses the roll.
	var left=smoothstep(3.43,4.66,t)-smoothstep(5.18,6.91,t)
	var right=smoothstep(5.18,6.91,t)-smoothstep(7.43,8.94,t)
	var glance=(.66*left-.378*right)*(.55+.45*motion)
	var ticket=smoothstep(9.03,9.81,t)-smoothstep(10.08,10.68,t)
	var pulse=.014*motion*sin(2.7*t)
	cam.position=Vector3(-.25*lift-.13*glance,.43+.81*lift+pulse,-.21-.35*lift)
	var pitch=-.228+.319*lift-.112*left-.057*right-.198*ticket
	var yaw=.004-.349*lift+glance-.06*ticket
	cam.rotation=Vector3(pitch,yaw,(.36*(1.-lift)+pulse*.41+.064*glance)*motion)
	cam.fov=67.-7.*lift+2.*right
	mirror.fov=cam.fov
	mirror.global_transform=Transform3D(FLIP*cam.basis*FLIP,position+FLIP*cam.position)
	water.set_shader_parameter("running",t+6.)
	for j in birds.size():
		var b=birds[j]
		b.position=Vector3(63.-t*6.5+2.6*j,28.+absf(j-3.)*1.41+sin(t+j),-73.-j*2.)
		for s in 2:b.get_child(s).rotation.z=(2*s-1)*(.18+.58*sin(9.*t+1.9*j))
