extends "res://Han/Codru/hoia.gd"
# Longitudinal distances increase downstream, along world -Z.
const FINISH=264.
const LIMIT=8.5
const INCIDENT=214.
const NAMES=["Cipri","Nicu","Răzvan","Mocan","Petruț"]
const PAINT=["c9492d","256db2","885197","1b9984","b83444","ffc238"]
var stream_mat=ShaderMaterial.new()
var rocks
var rim
var brass
var amber
var enamel
var river_audio=AudioStreamPlayer.new()
var hulls=[]
var blades=[]
var riders=[]
var washes=[]
var markers=[]
var foam
var jetty

func downstream_scene():
	dice.seed=1742
	plank=textured(preload("res://Decor/Fuga_rough_wood_Diffuse.jpg"))
	ancient=plank.duplicate()
	ancient.albedo_color=Color("814735")
	bark=textured(preload("res://Decor/Fuga_bark_brown_02_Diffuse.jpg"),preload("res://Decor/Fuga_bark_brown_02_nor_gl.jpg"))
	bark.cull_mode=BaseMaterial3D.CULL_DISABLED
	rocks=textured(preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"),preload("res://Decor/Fuga_brown_mud_rocks_01_nor_gl.jpg"))
	rocks.albedo_color=Color("686878")
	rim=material("192330",0.,.32)
	brass=material("e5a84c",.12,.47)
	amber=material("ffae4f",2.4)
	enamel=material("f7e6be",.16)
	foam=material("c4eeeb",.18)
	foam.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	foam.albedo_color.a=.69
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var atmosphere=ShaderMaterial.new()
	atmosphere.shader=preload("res://Han/Somes/zori.gdshader")
	env.sky.sky_material=atmosphere
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b1c9de")
	env.ambient_light_energy=.73
	env.fog_enabled=true
	env.fog_light_color=Color("c1a8a2")
	env.fog_light_energy=.83
	env.fog_density=.018
	env.fog_sky_affect=.07
	cam.environment=env
	moon=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-30,139,0)
	moon.light_color=Color("ffcc92")
	moon.light_energy=1.48
	moon.shadow_enabled=h.lighting.quality>0
	moon.directional_shadow_max_distance=36.
	stream_mat.shader=preload("res://Han/Somes/apa.gdshader")
	stream_mat.set_shader_parameter("ripples",preload("res://Decor/Fuga_leaves_forest_ground_nor_gl.jpg"))
	stream_mat.set_shader_parameter("noise_map",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
	var river=PlaneMesh.new()
	river.size=Vector2(23.,410.)
	river.subdivide_width=47
	river.subdivide_depth=699
	obj(self,river,stream_mat,Vector3(0,0,-154.)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	banks()
	booth()
	gate(12.,false)
	gate(FINISH,true)
	river_audio.bus="EfecteHan"
	river_audio.stream=preload("res://Han/Codru/Somes.ogg").duplicate()
	river_audio.stream.loop=true
	river_audio.volume_db=-14.
	add_child(river_audio)
	if not h.mute and not h.skip_sound:river_audio.play()

func bank_y(u,d):
	return -.4+.16*sin(.43*d)+.95*minf(u,2.)+maxf(u-3.,0.)*(.25+.12*sin(.08*d)+.12*sin(.26*u+d*.03))

func banks():
	var bank_mat=textured(preload("res://Decor/Fuga_leaves_forest_ground_Diffuse.jpg"))
	bank_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var forest=[tree(0),tree(4),tree(6)]
	var pine=material("25443d")
	pine.cull_mode=BaseMaterial3D.CULL_DISABLED
	for j in 8:
		branch(Vector3.UP*(.82+j*1.04),Vector3.UP*(4.8+j*.9),2.1-.18*j,.04,10)
	forest.append(surface(pine))
	for side in [-1,1]:
		for i in 194:
			var d=i*2.-36.
			for j in 17:
				var u=j*1.9
				var n=twigs.size()
				twigs.append(Vector3(side*(10.+u),bank_y(u,d),-d))
				ns.append(Vector3(-.6*side,1.,.04*sin(d)).normalized())
				uvs.append(Vector2(u,d)*.24)
				if i and j:ids.append_array(PackedInt32Array([n-18,n-17,n,n-18,n,n-1]))
		var ground_mesh=MeshInstance3D.new()
		ground_mesh.mesh=surface(bank_mat)
		add_child(ground_mesh)
		for group in 9:
			for kind in 4:
				var trees=MultiMesh.new()
				trees.transform_format=MultiMesh.TRANSFORM_3D
				trees.mesh=forest[kind]
				trees.instance_count=22 if kind==3 else 5
				for j in trees.instance_count:
					var d=group*43.+dice.randf_range(-32.,11.)
					var u=dice.randf_range(3.,28.) if kind==3 else dice.randf_range(1.7,10.)
					var p=Vector3(side*(10.+u),bank_y(u,d)-.5,-d)
					var axis=Basis(Vector3.UP,TAU*dice.randf()).scaled(Vector3.ONE*dice.randf_range(.56,1.63))
					trees.set_instance_transform(j,Transform3D(axis,p))
				var patch=MultiMeshInstance3D.new()
				patch.multimesh=trees
				patch.visibility_range_end=108.
				add_child(patch)
		for i in 115:
			var d=i*2.83-12.
			var stone=ball(self,Vector3(side*dice.randf_range(10.,11.),.1,-d),Vector3(.66,dice.randf_range(.45,1.1),dice.randf_range(.68,2.1)),rocks)
			stone.rotation.z=side*.16
			stone.visibility_range_end=67.
		for i in 7:
			var d=i*41.+23.+12.*side
			var home=node(Vector3(15.*side,bank_y(5.,d)-.66,-d))
			home.rotation.y=-side*1.3
			box(home,Vector3(0,1.57,0),Vector3(6.,3.8,4.),plank)
			for k in [-1,1]:
				box(home,Vector3(0,3.98,k*1.24),Vector3(6.72,.24,3.27),ancient).rotation.x=.64*k
				box(home,Vector3(1.58*k,1.85,2.01),Vector3(1.21,1.23,.09),rim)
				box(home,Vector3(1.58*k,1.85,2.08),Vector3(1.,1.,.1),amber)
				box(home,Vector3(1.58*k,1.85,2.15),Vector3(.11,1.,.1),ancient)
			box(home,Vector3(0,1.1,2.05),Vector3(1.09,2.45,.16),ancient)
		for d in range(18,285,22):
			var post=Vector3(side*9.39,.45,-d)
			rod(self,post-Vector3.UP*.9,post+Vector3.UP,.085,.06,ancient)
			ball(self,post+Vector3.UP,Vector3.ONE*.142,amber)
			box(self,post+Vector3.UP*.58,Vector3(.2,.4,.19),enamel)
			box(self,post+Vector3.UP*.58,Vector3(.21,.14,.21),material("d33e28"))

func lettering(parent,caption,p,scale_px,ink):
	var text=Label3D.new()
	parent.add_child(text)
	text.font=h.velvet.serif
	text.text=caption
	text.font_size=72
	text.outline_size=5
	text.pixel_size=scale_px
	text.position=p
	text.modulate=ink
	return text

func pennants(base,span,y,qty):
	var colors=[material("b12a24"),enamel,material("1e5864"),brass]
	for i in qty:
		var t=(i+.5)/qty
		var p=Vector3((t-.5)*span,y-.43*sin(t*PI),0)
		var flag=box(base,p+Vector3.DOWN*.17,Vector3(span/qty*.7,.35,.035),colors[i%4])
		flag.rotation.z=.12*cos(3.1*t)
		rod(base,Vector3((float(i)/qty-.5)*span,y-.43*sin(float(i)*PI/qty),0),Vector3((float(i+1)/qty-.5)*span,y-.43*sin(float(i+1)*PI/qty),0),.018,.018,ancient)

func booth():
	jetty=node(Vector3(-3.2,0,9.))
	var teal=material("10404a")
	for i in 24:
		box(jetty,Vector3(-1.,.22,3.55-i*.294),Vector3(8.7,.18,.285),plank if i%4 else ancient)
	for side in [-1,1]:
		for z in [-1.4,1.4]:
			var p=Vector3(2.42*side,0,z)
			rod(jetty,p-Vector3.UP*.6,p+Vector3.UP*3.47,.137,.114,ancient)
			for j in 3:rod(jetty,p+Vector3.UP*(.61+j*.088),p+Vector3.UP*(.69+j*.088),.15,.15,brass)
		lamps(jetty.position+Vector3(2.41*side,2.28,1.59))
		box(jetty,Vector3(0,3.82,side*.93),Vector3(5.96,.18,2.09),teal).rotation.x=.43*side
		rod(jetty,Vector3(1.64*side,1.37,.27),Vector3(2.1*side,2.84,.26),.04,.04,brass)
	for i in 6:box(jetty,Vector3(0,.39+i*.157,1.31),Vector3(4.8,.149,.22),ancient)
	box(jetty,Vector3(0,1.30,1.31),Vector3(5.2,.17,.77),plank)
	box(jetty,Vector3(0,3.09,1.94),Vector3(5.58,.87,.18),brass)
	box(jetty,Vector3(0,3.09,2.05),Vector3(5.48,.77,.1),teal)
	lettering(jetty,"Someș Kayak Racing",Vector3(0,3.12,2.12),.0061,Color("ffdf98"))
	lettering(jetty,h.binds.local("Î N S C R I E R I","R E G I S T R A T I O N"),Vector3(0,1.04,1.45),.0032,Color("fff1bf"))
	pennants(jetty,4.7,2.8,13)
	var host=portrait(jetty,h.mocan_living.get_frame_texture("asteptare",0),1.63)
	host.position=Vector3(0,1.74,.90)
	var lamp=point(jetty.position+Vector3(0,2.36,2.87),Color("ffae57"),5.,1.62)
	lamp.shadow_enabled=false
	for i in 4:
		box(jetty,Vector3(1.44,1.41+.029*i,1.54),Vector3(.61,.021,.41),enamel)
	rod(jetty,Vector3(-2.01,.36,1.92),Vector3(-1.3,2.52,1.92),.033,.033,plank)
	ball(jetty,Vector3(-1.94,.57,1.92),Vector3(.13,.41,.054),brass).rotation.z=-.31

func gate(d,last):
	var frame=node(Vector3(0,0,-d))
	for side in [-1,1]:
		rod(frame,Vector3(9.55*side,-.51,0),Vector3(9.55*side,5.68,0),.16,.11,ancient)
		ball(frame,Vector3(9.55*side,5.7,0),Vector3.ONE*.21,amber)
		for k in 5:box(frame,Vector3(9.55*side,.36+.67*k,0),Vector3(.36,.34,.36),enamel)
	rod(frame,Vector3(-9.6,4.97,0),Vector3(9.6,4.97,0),.1,.1,ancient)
	pennants(frame,19.,4.89,36)
	box(frame,Vector3(0,4.57,.14),Vector3(5.69,1.07,.15),brass)
	box(frame,Vector3(0,4.57,.23),Vector3(5.57,.96,.08),material("942d21") if last else material("153947"))
	lettering(frame,h.binds.local("SOSIRE","FINISH") if last else "START",Vector3(0,4.59,.31),.0091,Color("ffecca"))
	if last:
		for i in 43:
			box(frame,Vector3((i-21)*.44,.049,0),Vector3(.44,.03,.35),rim if i%2 else enamel)

func portrait(base,tex,height):
	var face=Sprite3D.new()
	base.add_child(face)
	face.texture=tex
	face.pixel_size=height/tex.get_height()
	face.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	face.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	return face

func hull_surface(paint):
	# A swept, tapered hull with a raised bow and a narrow keel.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var s=(i-12.)/12.
		var w=.49*pow(maxf(.0004,1.-s*s),.72)
		var rise=.15*pow(absf(s),3.)
		var section=[Vector2(0,-.224),Vector2(-w*.86,-.061),Vector2(-w,.166),Vector2(-w*.71,.239),Vector2(0,.27),Vector2(w*.71,.239),Vector2(w,.166),Vector2(w*.86,-.061),Vector2(0,-.224)]
		for j in section.size():
			var v=section[j]
			st.add_vertex(Vector3(v.x,v.y+rise,1.99*s))
			if i and j:
				var k=i*9+j
				for idx in [k-10,k-9,k,k-10,k,k-1]:st.add_index(idx)
	st.generate_normals()
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	st.set_material(paint)
	return st.commit()

# The inn portraits include cards and cups below the chest.
func racing_face(art,pose="asteptare",index=0):
	var tex=art.get_frame_texture(pose,index).duplicate()
	tex.region.size.y*=.735
	return tex

func kayak(id):
	var boat=node(Vector3.ZERO)
	hulls.append(boat)
	var paint=material(PAINT[id],.1,.19)
	var shell=MeshInstance3D.new()
	shell.mesh=hull_surface(paint)
	boat.add_child(shell)
	ball(boat,Vector3(0,.25,.13),Vector3(.418,.105,.738),rim)
	for s in [-1,1]:
		rod(boat,Vector3(.038*s,.415,-1.92),Vector3(.24*s,.29,-.68),.018,.027,enamel)
		for j in 3:
			var z=-.87-.21*j
			rod(boat,Vector3(-.2*s,.29,z),Vector3(.15*s,.33,z-.22),.012,.012,rim)
	var torso=Node3D.new()
	boat.add_child(torso)
	torso.position=Vector3(0,.32,.13)
	riders.append(torso)
	var jacket=material("d65621",.08)
	if id<5:
		var art=[h.cast_art[6],h.cast_art[0],null,h.mocan_living,h.cast_art[5]][id]
		var tex=preload("res://Distributie/Razvan.png") if id==2 else racing_face(art)
		var head=portrait(torso,tex,.84 if id!=2 else 1.21)
		head.position=Vector3(0,.55,.035)
		head.name="Chip"
		if id==2:
			head.region_enabled=true
			head.region_rect=Rect2(0,0,tex.get_width(),tex.get_height()*.72)
			head.position.y=.53
		# Round the lower edge where the chest tucks into the cockpit.
		ball(torso,Vector3(0,.103,0),Vector3(.354,.174,.198),rim)
		for s in [-1,1]:
			ball(torso,Vector3(.262*s,.16,.067),Vector3(.096,.188,.09),paint).rotation.z=s*.28
		var tag=lettering(boat,NAMES[id],Vector3(0,1.59,0),.0039,Color("fff1d2"))
		tag.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		tag.outline_size=16
		markers.append(tag)
	else:
		var coat=material("153544")
		ball(torso,Vector3(0,.302,.02),Vector3(.307,.37,.226),coat)
		ball(torso,Vector3(0,.74,-.034),Vector3(.166,.20,.169),material("673f31"))
		ball(torso,Vector3(0,.813,-.027),Vector3(.183,.16,.185),coat)
		rod(torso,Vector3(0,.791,-.027),Vector3(0,.847,-.027),.19,.195,enamel)
		for s in [-1,1]:
			ball(torso,Vector3(s*.31,.356,-.061),Vector3(.102,.22,.11),coat).rotation.z=s*.48
			ball(torso,Vector3(.131*s,.293,.165),Vector3(.164,.322,.111),jacket)
			box(torso,Vector3(.146*s,.392,.274),Vector3(.161,.069,.023),enamel)
		for y in [.18,.29]:box(torso,Vector3(0,y,.263),Vector3(.56,.042,.037),rim)
	var oar=Node3D.new()
	torso.add_child(oar)
	blades.append(oar)
	oar.position=Vector3(0,.289,.264 if id<5 else -.25)
	rod(oar,Vector3(-1.28,0,0),Vector3(1.28,0,0),.025,.025,rim)
	for s in [-1,1]:
		ball(oar,Vector3(1.18*s,0,0),Vector3(.316,.103,.057),paint)
		rod(oar,Vector3(.78*s,0,0),Vector3(.89*s,0,0),.036,.036,enamel)
		ball(oar,Vector3(.41*s,0,0),Vector3(.078,.066,.059),rim)
	var wake=Node3D.new()
	boat.add_child(wake)
	washes.append(wake)
	for s in [-1,1]:
		for i in 9:
			var p=Vector3(s*(.48+i*.078),.063,.17+i*.404)
			var crest=ball(wake,p,Vector3(.041,.018,.34-i*.014),foam)
			crest.rotation.y=s*.21
			crest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func obstacle(x,d,is_log):
	var group=node(Vector3(x,0,-d))
	if is_log:
		rod(group,Vector3(-1.49,.14,0),Vector3(1.49,.22,0),.33,.24,bark)
		rod(group,Vector3(-1.51,.14,0),Vector3(-1.48,.14,0),.27,.27,plank)
		rod(group,Vector3(1.48,.22,0),Vector3(1.51,.22,0),.22,.22,plank)
		rod(group,Vector3(.29,.26,0),Vector3(.78,.89,.02),.137,.062,bark)
		rod(group,Vector3(-.37,.19,0),Vector3(-.96,.6,.23),.11,.043,bark)
		group.rotation.y=.12*sin(d)
	else:
		var top=ball(group,Vector3(-.13,.14,0),Vector3(.94,.88,.79),rocks)
		top.rotation.z=.51
		ball(group,Vector3(.59,.04,.06),Vector3(.48,.52,.62),rocks)
	for side in [-1,1]:
		for j in 3:
			var crest=ball(group,Vector3(side*(.7+.23*j)* (1.51 if is_log else 1.),.064,.54-j*.64),Vector3(.068,.042,.46),foam)
			crest.rotation.y=side*(.06*j-.38)
	return group
