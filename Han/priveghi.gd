extends "res://Han/peisaj.gd"

var friends=[]
var lamps=[]
var offerings=[]
var cat
var together=false
var camera
var weather

func build(h,attended,quality):
	position=Vector3(0,0,830)
	name="Priveghi"
	detailed=quality
	together=attended
	camera=h.cam
	rng.seed=901
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("65728c" if attended else "4c5869")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a7b3db")
	env.ambient_light_energy=.61
	env.fog_enabled=true
	env.fog_density=.071 if attended else .104
	env.fog_light_color=Color("7689a4" if attended else "8494a2")
	env.fog_light_energy=.52
	camera.environment=env
	piece("solid",Vector3(0,-.17,0),Vector3(96,.3,85),"adbed1" if attended else "39434b")
	for j in 128:
		var p=Vector3(randf_between(-22.,22.),-.093,randf_between(-27.,11.))
		if absf(p.x)<3.8 and absf(p.z)<5.:continue
		piece("snow" if attended else "rock",p,Vector3(randf_between(.72,4.),.32,1.3),"e7e4dc" if attended else "535764")
	for j in 22:
		var z=-17.+j*1.41
		for side in [-1,1]:
			if j%2==0:tree(Vector3(side*randf_between(4.6,13.),-.07,z),randf_between(6.4,11.))
			if j%2==1:
				for x in [4.5,6.6,8.75]:
					cross_at(Vector3(x*side,0,z),randf_between(.49,.94),false)
	for j in 13:
		var x=(j-6)*1.33
		if absf(x)<1.9:continue
		cross_at(Vector3(x,0,-6.45+.22*sin(j)),randf_between(.6,1.1),false)
		if j%2==0:candle(Vector3(x,.07,-6.21))
	chapel()
	# The same low churchyard wall and gate frame the empty and occupied shots.
	for side in [-1,1]:
		piece("limestone",Vector3(2.62*side,.353,-2.16),Vector3(3.57,.735,.32),"8b8886")
		piece("slate",Vector3(2.62*side,.759,-2.16),Vector3(3.69,.105,.43),"cccacd" if attended else "565462")
		for x in [.88,4.36]:
			piece("limestone",Vector3(x*side,.496,-2.16),Vector3(.32,1.02,.41),"a7a5a4")
			piece("solid",Vector3(x*side,1.02,-2.16),Vector3(.4,.094,.5),"7b7772")
			candle(Vector3(x*side,1.074,-2.16))
	piece("rock",Vector3(0,.026,.29),Vector3(1.42,.259,2.88),"57453c")
	for side in [-1,1]:
		piece("solid",Vector3(.709*side,.084,.331),Vector3(.114,.205,2.98),"958f84")
		piece("solid",Vector3(0,.081,.331+side*1.447),Vector3(1.48,.21,.115),"a29a8d")
	cross_at(Vector3(0,0,-.867),1.,true)
	piece("timber",Vector3(0,.122,.493),Vector3(1.02,.103,1.91),"804125")
	piece("solid",Vector3(0,.179,.493),Vector3(.969,.029,1.868),"331d21")
	piece("timber",Vector3(0,.2,.493),Vector3(.937,.025,1.842),"aa6436")
	for side in [-1,1]:
		piece("solid",Vector3(.436*side,.217,.493),Vector3(.012,.009,1.793),"d69f58")
		piece("solid",Vector3(0,.217,.493+.889*side),Vector3(.884,.009,.012),"d69f58")
		for k in 3:piece("solid",Vector3(.525*side,.132,-.184+.675*k),Vector3(.072,.037,.27),"dfa557")
	piece("solid",Vector3(0,.227,.256),Vector3(.05,.024,.715),"edc47b")
	piece("solid",Vector3(0,.227,.103),Vector3(.398,.024,.05),"edc47b")
	candle(Vector3(-.278,.211,-.304))
	glimmer(Vector3(-.272,.515,-.3),1.7)
	glimmer(Vector3(.29,1.52,1.74),1.15)
	if attended:
		for j in 17:
			var a=j*TAU/17.
			var p=Vector3(.305*cos(a),.265,.516+.33*sin(a))
			for k in 3:piece("bush",p+Vector3(randf_between(-.044,.044),.015*k,randf_between(-.04,.04)),Vector3(.127,.072,.118),"294636")
			piece("bush",p+Vector3.UP*.072,Vector3(.086,.076,.083),"f2dcbc" if j%3 else "b73032")
		for j in 9:
			for side in [-1,1]:
				candle(Vector3(.708*side,.195,-.827+j*.301))
		for pos in [Vector3(-1.9,1.1,-1.62),Vector3(1.9,1.1,-1.62)]:glimmer(pos,1.47)
		for j in 8:candle(Vector3((1.33+.811*(j%4))*(-1 if j<4 else 1),.824,-2.09))
		guests(h)
		tokens()
		cat=preload("res://Han/Gesturi/Mita.glb").instantiate()
		add_child(cat)
		cat.position=Vector3(.993,.006,.56)
		cat.rotation.y=-1.38
		var pet=cat.get_node("MitaRig/Skeleton3D/Mita")
		var mat=pet.get_active_material(0).duplicate()
		mat.vertex_color_use_as_albedo=true
		pet.material_override=mat
		cat.get_node("AnimationPlayer").play("Atenta")
	flush()
	rainfall()

func chapel():
	facade=Transform3D(Basis(Vector3.UP,-.14),Vector3(2.97,0,-14.))
	piece("stucco",Vector3(0,2.7,0),Vector3(6.,5.4,7.),"bfa48c")
	for s in [-1,1]:
		piece("slate",Vector3(s*1.72,6.64,0),Vector3(4.74,.26,8.25),"333043",Basis(Vector3.BACK,s*-.72))
		for k in 3:
			piece("lit",Vector3(s*(1.41+k*.55),2.95,3.54),Vector3(.26,2.28,.08),"ffc176")
			halo(Vector3(s*(1.41+k*.55),3.12,3.64),2.7,"ffb251")
	for i in 12:
		piece("bark",Vector3(0,5.51+i*.21,3.36),Vector3(6.-.49*i,.22,.21),"875433")
	piece("timber",Vector3(0,4.32,3.94),Vector3(2.1,8.62,2.12),"9f7354")
	for x in [-.56,0,.56]:
		piece("lit",Vector3(x,7.23,5.05),Vector3(.38,1.71,.12),"ffd68a")
		halo(Vector3(x,7.3,5.18),3.2,"ffa044")
	for i in 24:
		var w=2.76-.107*i
		piece("slate",Vector3(0,8.68+i*.185,3.94),Vector3(w,.199,w),"2b2c3e")
	cross_at(Vector3(0,12.85,3.94),.81,false)
	piece("bark",Vector3(0,1.41,5.01),Vector3(1.69,2.8,.15),"4e342d")
	piece("lit",Vector3(0,1.39,5.11),Vector3(.046,2.76,.07),"ffc473")
	halo(Vector3(0,1.56,5.3),4.4,"ffbb5b")
	facade=Transform3D.IDENTITY

func cross_at(p,s,hero):
	var c="754432" if hero else "58525a"
	for info in [[0.,.883,.155,1.84],[0.,1.376,.923,.144],[0.,1.657,.37,.075]]:
		piece("timber",p+Vector3(info[0],info[1],0)*s,Vector3(info[2],info[3],.121)*s,c)
	if hero:
		piece("solid",p+Vector3(0,.873,.098),Vector3(.612,.323,.063),"271d22")
		piece("solid",p+Vector3(0,.873,.132),Vector3(.57,.276,.01),"a47b47")
		piece("solid",p+Vector3(0,.873,.14),Vector3(.549,.252,.01),"261a1a")
		var label=Label3D.new()
		add_child(label)
		label.position=p+Vector3(0,.873,.152)
		label.text="✦\n09  ·  01"
		label.font_size=42
		label.pixel_size=.0021
		label.outline_size=0
		label.modulate=Color("ffdda3")
		for side in [-1,1]:
			beam(p+Vector3(0,1.85,0),p+Vector3(.59*side,1.53,0),.074,"432b20","timber")

func candle(p):
	piece("solid",p+Vector3.UP*.073,Vector3(.101,.144,.101),"841d17")
	piece("lit",p+Vector3.UP*.124,Vector3(.105,.066,.105),"ff751d")
	piece("lit",p+Vector3.UP*.188,Vector3(.026,.073,.026),"ffedab")
	halo(p+Vector3.UP*.205,.92,"ff9849")

func glimmer(p,power):
	var l=OmniLight3D.new()
	add_child(l)
	l.position=p
	l.omni_range=3.45
	l.light_color=Color("ff994e")
	lamps.append([l,power])

func guests(h):
	var people=[2,1,0,6,3,7,4,5,h.upper.guest,h.upper.ghost]
	for i in people.size():
		var s=-1. if i%2==0 else 1.
		var n=floori(i/2.)
		var p=Vector3(s*(1.22+.79*(n%4)),1.126,-2.57+absf(n-1.6)*.064)
		if n==4:p=Vector3(.348*s,1.13,-3.39)
		var ch=Sprite3D.new()
		if i<8:
			var reel=h.cast_art[people[i]]
			ch.texture=reel.get_frame_texture("asteptare",0)
			ch.name=h.CAST_IDS[people[i]]
		else:
			var guest=people[i]
			ch.texture=guest.sprite_frames.get_frame_texture(guest.animation,0) if guest is AnimatedSprite3D else guest.texture
			ch.name=guest.name
		add_child(ch)
		ch.position=p
		ch.pixel_size=1.01/ch.texture.get_height()
		ch.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		ch.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		ch.modulate=Color("cbb7ad")
		friends.append([ch,p])
		if n==4:piece("bush",Vector3(p.x,.43,p.z),Vector3(.54,1.24,.46),"251d2a")

func tokens():
	var deck=Node3D.new()
	add_child(deck)
	for j in 5:
		var card=Sprite3D.new()
		deck.add_child(card)
		card.texture=preload("res://Tarot/00-verso.png")
		card.pixel_size=.102/card.texture.get_width()
		card.rotation=Vector3(-PI/2,.27+j*.105,0)
		card.position.y=.003*j
	offerings.append([deck,Vector3(-.277,.227,1.067)])
	var ball=token(Vector3(.297,.318,1.089))
	shape(ball,Vector3.ZERO,Vector3(.283,.172,.163),"9e5228",true)
	for k in 6:shape(ball,Vector3(-.055+.022*k,.085,0),Vector3(.007,.005,.046),"fae8c7")
	ball.rotation.y=-.59
	var pawn=token(Vector3(-.35,.221,.876))
	for r in [[.01,.066,.018],[.032,.04,.034],[.053,.028,.058],[.086,.047,.047]]:
		shape(pawn,Vector3.UP*r[0],Vector3(r[1],r[2],r[1]),"f9e6bb",true)
	var cup=token(Vector3(.302,.254,.872))
	shape(cup,Vector3.ZERO,Vector3(.126,.082,.126),"eddcc2",true)
	shape(cup,Vector3.UP*.017,Vector3(.124,.021,.124),"b02827",true)
	shape(cup,Vector3.UP*.036,Vector3(.088,.009,.088),"632c19",true)
	var key=token(Vector3(-.034,.23,1.237))
	shape(key,Vector3.ZERO,Vector3(.158,.016,.018),"f7bc47")
	for k in 12:
		var a=k*TAU/12
		shape(key,Vector3(-.1+.035*cos(a),0,.035*sin(a)),Vector3(.024,.016,.024),"ffca64",true)
	for k in 2:shape(key,Vector3(.041+.027*k,0,.019),Vector3(.014,.017,.041),"ffce74")

func token(p):
	var obj=Node3D.new()
	add_child(obj)
	offerings.append([obj,p])
	return obj

func shape(base,p,sz,c,round_part=false):
	var mesh=MeshInstance3D.new()
	base.add_child(mesh)
	mesh.mesh=SphereMesh.new() if round_part else BoxMesh.new()
	mesh.position=p
	mesh.scale=sz
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(c)
	mesh.material_override=mat

func rainfall():
	weather=GPUParticles3D.new()
	add_child(weather)
	weather.position=Vector3(0,7.,-4.)
	weather.amount=(1850 if detailed else 740) if together else (3200 if detailed else 1400)
	weather.lifetime=7. if together else 1.15
	weather.preprocess=weather.lifetime
	weather.visibility_aabb=AABB(Vector3(-19,-11,-19),Vector3(38,18,38))
	weather.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p=ParticleProcessMaterial.new()
	p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents=Vector3(11,1,12)
	p.direction=Vector3(.184,-1.,.049)
	p.spread=12. if together else 3.
	p.gravity=Vector3(.045,-.13,0)
	p.initial_velocity_min=.96 if together else 9.5
	p.initial_velocity_max=1.57 if together else 12.5
	weather.process_material=p
	var flake=QuadMesh.new()
	flake.size=Vector2(.019,.019) if together else Vector2(.005,.167)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color=Color(1.,.97,.94,.59 if together else .24)
	flake.material=mat
	weather.draw_pass_1=flake

func frame(t,motion):
	for j in lamps.size():
		lamps[j][0].light_energy=lamps[j][1]*(1.+.055*sin(14.*t+j)+.08*cos(4.34*t+j))
	for j in friends.size():
		var ch=friends[j][0]
		ch.position.y=friends[j][1].y+.012*sin(2.2*t+j)-.049*smoothstep(3.+j*.22,5.+j*.22,t)
		ch.rotation.z=.034*sin(t*.51+j)*motion
	for j in offerings.size():
		var k=t-6.46-.61*j
		var obj=offerings[j][0]
		obj.visible=k>0
		obj.position=offerings[j][1]+Vector3.UP*.71*(1.-pow(clampf(k/.38,0.,1.),2.))
		if k>.38:obj.position.y+=.04*absf(sin((k-.38)*16.))*exp(-7.*(k-.38))
	var eye:Vector3
	var gaze:Vector3
	if t<6.36:
		var u=smoothstep(.03,6.59,t)
		eye=Vector3(.174+.955*u,1.18+1.29*u,.875+4.43*u)
		gaze=Vector3(0,1.13-.32*u,-.81+.47*u)
		camera.fov=38.+11.*u
	elif t<10.65:
		var u=(t-6.36)/4.29
		eye=Vector3(-.5+.81*u,1.16,1.93-.24*u)
		gaze=Vector3(-.09+.18*u,.24,.93)
		camera.fov=43.-4.*u
	else:
		var u=smoothstep(10.65,15.51,t)
		eye=Vector3(-1.19-1.02*u,1.03+3.46*u,3.23+4.33*u)
		gaze=Vector3(0,.98,-.53)
		camera.fov=45.+6.*u
	camera.position=to_global(eye)
	camera.look_at(to_global(gaze))
