extends Node3D
# Local +X is the nose. The same cab passes the river in the trailer.
var wheels=[]
var palette={}
const YELLOW="ffc51a"
const BLACK="141621"
const GLASS="22334a"
const RIM="b1b8c5"

func body(parent,p,dims,col,kind=0):
	var part=MeshInstance3D.new()
	parent.add_child(part)
	part.position=p
	if kind==1:
		part.mesh=CylinderMesh.new()
		part.mesh.top_radius=dims.x*.5
		part.mesh.bottom_radius=dims.x*.5
		part.mesh.height=dims.z
		part.mesh.radial_segments=24
		part.rotation.x=PI*.5
	elif kind==2:
		part.mesh=SphereMesh.new()
		part.mesh.radius=.5
		part.mesh.height=1.
		part.scale=dims
	else:
		part.mesh=BoxMesh.new()
		part.mesh.size=dims
	if not palette.has(col):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(col)
		mat.roughness=.21 if col in [YELLOW,GLASS] else .49
		mat.clearcoat_enabled=col==YELLOW
		mat.clearcoat=.91
		mat.clearcoat_roughness=.13
		mat.metallic=.55 if col==RIM else .11
		if col in ["fff7c0","ff3021","ffc636"]:
			mat.emission_enabled=true
			mat.emission=Color(col)
			mat.emission_energy_multiplier=3.
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		palette[col]=mat
	part.material_override=palette[col]
	return part

func build():
	name="Taxi"
	for part in [[0.,.51,4.31,.43,1.77,BLACK],[0.,.648,4.33,.478,1.81,YELLOW],[-.08,.88,3.98,.14,1.77,YELLOW],[-.19,1.12,2.18,.54,1.62,GLASS],[-.18,1.401,1.86,.079,1.61,YELLOW],[-.15,1.46,.57,.10,.46,BLACK],[-.15,1.55,.52,.151,.426,"ffc636"]]:
		body(self,Vector3(part[0],part[1],0),Vector3(part[2],part[3],part[4]),part[5])
	body(self,Vector3(1.64,.905,0),Vector3(1.03,.099,1.74),YELLOW).rotation.z=-.077
	body(self,Vector3(-1.61,.95,0),Vector3(.99,.074,1.73),YELLOW)
	for side in [-1,1]:
		var sign_text=Label3D.new()
		add_child(sign_text)
		sign_text.text="TAXI"
		sign_text.font_size=42
		sign_text.pixel_size=.00334
		sign_text.modulate=Color.BLACK
		sign_text.outline_size=0
		sign_text.position=Vector3(-.15,1.55,.216*side)
		sign_text.rotation.y=PI*(1.-side)*.5
		for a in [1,-1]:
			var slope=.745 if a>0 else -.76
			var x=1.023 if a>0 else -1.39
			if side==1:body(self,Vector3(x,1.16,0),Vector3(.145,.65,1.625),GLASS).rotation.z=slope
			body(self,Vector3(x,1.16,side*.816),Vector3(.056,.683,.046),YELLOW).rotation.z=slope
			var hub=Node3D.new()
			add_child(hub)
			wheels.append(hub)
			hub.position=Vector3(a*1.387,.352,side*.836)
			body(hub,Vector3.ZERO,Vector3(.69,.69,.27),"151621",1)
			body(hub,Vector3(0,0,.142*side),Vector3(.456,.456,.025),RIM,1)
			body(hub,Vector3(0,0,.16*side),Vector3(.38,.38,.022),BLACK,1)
			for s in 6:
				body(hub,Vector3(0,0,.18*side),Vector3(.415,.041,.016),RIM).rotation.z=PI*s/6.
		body(self,Vector3(-.14,1.18,side*.82),Vector3(.108,.439,.052),BLACK)
		body(self,Vector3(.97,1.,side*.981),Vector3(.24,.17,.248),BLACK,2)
		body(self,Vector3(0,.419,side*.909),Vector3(4.23,.092,.03),BLACK)
		body(self,Vector3(0,.917,side*.889),Vector3(2.42,.044,.035),RIM)
		for j in 28:
			body(self,Vector3((j-13.5)*.084,.769,side*.909),Vector3(.084,.084,.013),BLACK if j%2 else "e5e0d9")
		for x in [-.983,-.027]:
			body(self,Vector3(x,.849,side*.917),Vector3(.192,.036,.043),BLACK)
		body(self,Vector3(2.166,.746,side*.637),Vector3(.075,.19,.405),"fff7c0")
		body(self,Vector3(-2.154,.704,side*.686),Vector3(.065,.236,.361),"ff3021")
		var beam=SpotLight3D.new()
		add_child(beam)
		beam.position=Vector3(2.23,.79,side*.616)
		beam.rotation=Vector3(-.155,-PI/2,0)
		beam.light_color=Color("fff1cb")
		beam.spot_angle=28.
		beam.spot_range=13.
		beam.light_energy=5.1
	body(self,Vector3(2.179,.61,0),Vector3(.052,.37,.796),BLACK)
	for j in 5:body(self,Vector3(2.211,.535+.042*j,0),Vector3(.024,.012,.73),RIM)
	body(self,Vector3(2.22,.47,0),Vector3(.029,.11,.528),"eae9d2")
	body(self,Vector3(-2.177,.59,0),Vector3(.032,.132,.52),"eae9d2")

func roll(dist):
	for hub in wheels:hub.rotation.z=-dist/.345

func collision(t,bus,cam,motion):
	var clock=minf(t,2.42)
	var slip=smoothstep(.86,2.75,clock)
	var yaw=.248*sin(PI*clampf((clock-.86)/2.17,0.,1.))
	var stop=smoothstep(2.42,2.76,t)
	var x=6.5-9.8*clock
	bus.drive(-9.8*clock,0.,32.+t,0.)
	bus.global_position=get_parent().to_global(Vector3(x-stop*.43,.026,-.34+2.42*slip))
	bus.rotation=Vector3(.037*stop*motion,PI/2+yaw+.025*stop,-.047*motion*yaw*4.)
	var remaining=2.42-clock
	var setback=remaining*(9.+minf(remaining,1.4)*1.48)
	var contact=6.5-9.8*2.42-bus.scale.z*4.74-2.14
	position=Vector3(contact-setback-.39*stop,.035,3.18+.32*smoothstep(1.85,2.44,clock))
	rotation=Vector3(.025*stop,-.07*smoothstep(1.96,2.42,clock)+.09*stop,-.05*smoothstep(1.72,2.46,clock))
	roll(-setback)
	var hit=Vector3(contact+2.14,.91,3.2)
	var scene=get_parent()
	if t<1.17:
		cam.position=scene.to_global(Vector3(-14.+4.*t,6.6-2.2*t,-5.7))
		cam.look_at(scene.to_global(Vector3(-8.-3.*t,1.3,1.4)))
		cam.fov=52.
	elif t<1.85:
		cam.position=scene.to_global(position+Vector3(4.63,.65,-3.15))
		cam.look_at(scene.to_global(position+Vector3(.23,.82,0)))
		cam.fov=39.
	else:
		cam.position=scene.to_global(hit+Vector3(-1.08,1.21,-7.3+1.6*(t-1.85)))
		cam.look_at(scene.to_global(hit))
		cam.fov=51.-6.*smoothstep(1.85,2.42,t)
		cam.rotate_object_local(Vector3.BACK,stop*.19*motion)
