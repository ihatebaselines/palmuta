extends Node3D
# The last leaf. All geometry lives in a separate clearing, away from the winter village.
var rng=RandomNumberGenerator.new()
var h
var cam
var old_env
var old_far
var builder=SurfaceTool.new()
var leaves=[]
var sprays=[]
var birds=[]
var bell
var sound
var flowers
var sun
var reduced=false
const PETAL=Color("f698ac")
const INK=Color("302333")
const BARK=Color("643e34")
const OFFSET=Vector3(406,0,500)

func randf2(a,b):return rng.randf_range(a,b)
func jitter(r):return Vector3(randf2(-r,r),randf2(-r,r),randf2(-r,r))
func center(z):return 1.24*sin(z*.239)
func ground(x,z):
	return .051*sin(x*2.+z*.32)+.46*cos(z*.31)*smoothstep(1.,9.,absf(x))+.32*cos(.31*x+.32*z)+.073*absf(x)
func vertex(p,c):
	builder.set_color(c)
	builder.add_vertex(p)
func quad(a,b,c,d,col):
	for v in [a,b,c,a,c,d]:vertex(v,col)
func tri(a,b,c,col):
	for v in [a,b,c]:vertex(v,col)

func pole(a,b,r,tip,col,n=7):
	var axis=(b-a).normalized()
	var u=axis.cross(Vector3.RIGHT if absf(axis.y)>.82 else Vector3.UP).normalized()
	var v=axis.cross(u)
	for i in n:
		var theta=i*TAU/n
		var m=u*cos(theta)+v*sin(theta)
		var k=u*cos(theta+TAU/n)+v*sin(theta+TAU/n)
		quad(a+m*r,a+k*r,b+k*tip,b+m*tip,col.darkened(randf2(.0,.18)))
		tri(b,b+m*tip,b+k*tip,col)
func branch(a,dir,width,depth):
	var b=a+dir
	pole(a,b,width,width*.63,BARK,6)
	if depth==0:
		for j in 17:
			var p=b+jitter(.325)+dir*randf2(-.52,.35)
			if absf(p.x-center(p.z))<1.46 and p.z>-8.:p.x=center(p.z)+signf(p.x-center(p.z))*1.46
			sprays.append(Transform3D(Basis.from_euler(jitter(3.)).scaled(Vector3.ONE*randf2(.044,.127)),p))
		return
	for k in 3:
		var d=dir.rotated(Vector3.UP,(k-1)*.86+randf2(-.38,.38))
		branch(b,d*.71+jitter(.25)+Vector3.UP*.14,width*.56,depth-1)

func tree(x,z,tree_scale):
	var p=Vector3(x,ground(x,z)-.13,z)
	var top=p+Vector3(randf2(-.39,.39),1.54*tree_scale,randf2(-.38,.38))
	var mid=p.lerp(top,.57)+jitter(.17)
	pole(p,mid,.26*tree_scale,.19*tree_scale,BARK,10)
	pole(mid,top,.19*tree_scale,.154*tree_scale,BARK,9)
	for i in 6:
		var ray=Vector3(cos(i),0,sin(i))
		pole(p+ray*.5,mid,.095,.073,BARK,5)
		var outward=ray*randf2(.62,1.3)+Vector3.UP*randf2(.27,1.26)
		branch(top,outward*tree_scale,.104*tree_scale,2)
	branch(top,Vector3.UP*tree_scale*1.41,.148*tree_scale,2)

func grove():
	for k in 2:
		var side=k*2.-1.
		for j in 6:
			var z=4.8-4.15*j+randf2(-.7,.7)
			tree(center(z)+side*randf2(2.94,3.98),z,randf2(.87,1.31))
		for j in 4:tree(side*randf2(7.5,10.),2.-5.*j,1.35)
	# Tufts of layered, folded petals are shared across the canopy.
	var holder=builder
	builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 3:
		var b=Basis.from_euler(jitter(3.))
		var origin=jitter(.48)
		for i in 5:
			var a=i*TAU/5
			var d=b*Vector3(cos(a),0,sin(a))
			var v=b*Vector3(-sin(a),0,cos(a))
			var col=PETAL.lerp(Color("fffbe6"),randf2(.17,.95))
			var pt=origin+d*.92+b.y*.23
			quad(origin,pt-v*.47,pt+d*.23+b.y*.24,pt+v*.47,col)
	var bunch=finish_mesh(.22)
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.mesh=bunch
	mesh.instance_count=sprays.size()
	for i in sprays.size():mesh.set_instance_transform(i,sprays[i])
	flowers=MultiMeshInstance3D.new()
	flowers.multimesh=mesh
	add_child(flowers)
	builder=holder

func finish_mesh(light):
	builder.generate_normals()
	var mesh=builder.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.92
	mat.backlight_enabled=true
	mat.backlight=Color(1.,.75,.65)*light
	mesh.surface_set_material(0,mat)
	return mesh

func field():
	for j in range(-48,26):
		for i in range(-42,42):
			var x=i*.5
			var z=j*.5
			var col=Color("809452").lerp(Color("acbc61"),randf2(.0,.38))
			var r=absf(x+.25-center(z))
			if r<1.46:col=Color("c4a172").darkened(randf2(.0,.086))
			var pts=[]
			for v in [Vector2.ZERO,Vector2.DOWN,Vector2(1,1),Vector2.RIGHT]:
				var p=Vector3(x+.5*v.x,0,z+.5*v.y)
				p.y=ground(p.x,p.z)
				pts.append(p)
			quad(pts[0],pts[1],pts[2],pts[3],col)
	for i in 32000:
		var x=randf2(-11.,11.)
		var z=randf2(-19.,8.)
		var r=absf(x-center(z))
		if r<randf2(.99,1.59):continue
		var a=Vector3(x,ground(x,z)-.045,z)
		var col=Color("638136").lerp(Color("b7c852"),randf2(.0,1.))
		for q in 2:
			var t=a+Vector3(randf2(-.12,.15),randf2(.089,.32),randf2(-.095,.095))
			tri(a+Vector3.RIGHT*.033,a-Vector3.RIGHT*.033,t,col)
			if i%14==0:
				var tint=[Color("fffcef"),Color("fbae23"),Color("c998ec")][i%3]
				quad(t-Vector3.LEFT*.04,t+Vector3.UP*.039,t+Vector3.LEFT*.04,t-Vector3.UP*.037,tint)
	for i in 1300:
		var z=randf2(-16.,6.)
		var x=center(z)+randf2(-1.6,1.6)
		var p=Vector3(x,ground(x,z)+.036,z)
		tri(p,p+Vector3(.028,.004,.028),p+Vector3(.057,0,-.045),PETAL.lightened(randf2(.1,.9)))
	# Layered ridgelines recede into the dawn haze.
	for j in 3:
		var old=[]
		for i in range(-130,131):
			var x=i*.51
			var ridge=-26.-j*10.+2.29*sin(x*.32)
			var y=4.2+j*3.59+sin(x*.26+j*4.)*1.7+.53*sin(x*.57+j)+randf2(-.18,.18)
			var row=[]
			var tint=[Color("48715c"),Color("607f93"),Color("718aa9")][j]
			for r in range(9):
				var u=r/8.
				row.append(Vector3(x+u*sin(x*.37),lerpf(-2.,y,pow(u,.75))+randf2(-.15,.15),ridge-6.*u))
				if r>0 and old:
					quad(old[r-1],row[r-1],row[r],old[r],tint.lightened(randf2(.01,.048)))
			old=row
	for i in 135:
		var p=Vector3(randf2(-23.,23.),-1.,randf2(-23.7,-19.))
		var ht=randf2(3.1,7.)
		for j in 3:pole(p+Vector3.UP*(ht*(j*.16+.17)),p+Vector3.UP*(ht*(j*.16+.67)),(.25-j*.038)*ht,.016,Color("3f6c52").lightened(j*.039),7)

func fence():
	for s in [-1,1]:
		var last=Vector3.ZERO
		for i in 14:
			var z=6.-i*1.72
			var x=center(z)+s*2.17
			var a=Vector3(x,ground(x,z)-.09,z)
			pole(a,a+Vector3.UP*randf2(1.02,1.22),.088,.071,BARK,5)
			if i:
				for ht in [.52,.89]:
					pole(last+Vector3.UP*ht,a+Vector3.UP*ht,.056,.056,Color("92543b"),5)
			last=a

func cube(at,dim,col):
	var a=at-dim*.5
	var b=Vector3(dim.x,0,0)
	var c=Vector3(0,dim.y,0)
	var d=Vector3(0,0,dim.z)
	quad(a,a+b,a+b+c,a+c,col)
	quad(a+d,a+c+d,a+b+c+d,a+b+d,col)
	quad(a,a+c,a+c+d,a+d,col)
	quad(a+b,a+b+d,a+b+c+d,a+b+c,col)
	quad(a+c,a+b+c,a+b+c+d,a+c+d,col)
	quad(a,a+d,a+b+d,a+b,col)

func chapel():
	var p=Vector3(1.,-.7,-17.)
	var cream=Color("f7debd")
	var roof=Color("82422d")
	cube(p+Vector3(0,2.,0),Vector3(5.3,4.,4.7),cream)
	for s in [-1,1]:
		for i in 17:
			var t=1.-i/17.
			cube(p+Vector3(s*3.1*t,5.97-2.1*t,.0),Vector3(.32,.23,5.26),roof.lightened(randf2(.0,.13)))
		cube(p+Vector3(s*1.72,2.4,2.36),Vector3(.68,1.52,.052),INK)
		for j in [-1,1]:
			cube(p+Vector3(s*1.72+j*.54,2.4,2.38),Vector3(.35,1.56,.11),Color("246b66"))
		cube(p+Vector3(s*1.72,2.4,2.44),Vector3(.063,1.54,.08),cream)
		cube(p+Vector3(s*1.72,2.41,2.44),Vector3(.69,.06,.08),cream)
	for i in 13:
		cube(p+Vector3(0,4.+i*.148,2.27),Vector3(5.18-i*.41,.16,.135),BARK)
	cube(p+Vector3(0,1.69,2.39),Vector3(1.37,2.83,.21),BARK)
	for i in [-2,-1,1,2]:
		pole(p+Vector3(i*1.23,.1,3.54),p+Vector3(i*1.23,3.5,3.54),.122,.087,BARK,8)
		for j in [-1,1]:
			pole(p+Vector3(i*1.23,2.7,3.54),p+Vector3(i*1.23+j*.5,3.45,3.54),.06,.07,BARK,7)
	cube(p+Vector3(0,3.47,3.41),Vector3(5.62,.24,.46),BARK)
	for i in 11:cube(p+Vector3(0,3.4+.068*i,3.86-.155*i),Vector3(5.86,.13,.22),roof)
	cube(p+Vector3(0,5.04,.5),Vector3(2.07,2.84,2.06),cream)
	for y in [6.32,6.53,8.35,8.55]:
		cube(p+Vector3(0,y,.5),Vector3(2.66,.15,2.61),BARK)
	for i in [-1,1]:
		for j in [-1,1]:
			var q=p+Vector3(.93*i,6.51,.5+.93*j)
			pole(q,q+Vector3.UP*1.95,.148,.113,BARK)
	for i in 32:
		var t=1.-i/32.
		cube(p+Vector3(0,12.41-3.77*t,.5),Vector3(2.98*pow(t,1.44),.17,2.98*pow(t,1.44)),Color("453845").lightened(randf2(.015,.14)))
	pole(p+Vector3(0,12.13,.5),p+Vector3(0,13.07,.5),.05,.05,BARK)
	cube(p+Vector3(0,12.79,.5),Vector3(.64,.082,.082),BARK)
	# Interwoven twigs and three little speckled eggs on the belfry ledge.
	var nest=p+Vector3(.66,6.65,1.51)
	for i in 96:
		var a=i*TAU/13.
		var r=.22+.14*(i/96.)
		var base=nest+Vector3.UP*(.0021*i)
		pole(base+Vector3(r*cos(a),0,r*sin(a))+jitter(.022),base+Vector3(r*cos(a+1.32),0,r*sin(a+1.32))+jitter(.035),.017,.009,Color("94603e").lightened(randf2(.01,.35)),4)
	for i in 3:
		var egg=MeshInstance3D.new()
		egg.mesh=SphereMesh.new()
		egg.mesh.radius=.088
		egg.mesh.height=.245
		egg.position=nest+Vector3(.11*cos(i*2.),.203,.109*sin(i*2.))
		egg.rotation.z=.27*(i-1)
		egg.material_override=StandardMaterial3D.new()
		egg.material_override.albedo_color=Color("89bac9")
		add_child(egg)
	bell=Node3D.new()
	add_child(bell)
	bell.position=p+Vector3(0,8.36,.74)
	var brass=Color("dea948")
	for part in [[-.24,.11,.11,.48],[-.65,.32,.45,.69],[-1.056,.44,.667,.25],[-1.302,.083,.073,.28]]:
		var bell_part=MeshInstance3D.new()
		bell_part.mesh=CylinderMesh.new()
		bell_part.mesh.top_radius=part[1]
		bell_part.mesh.bottom_radius=part[2]
		bell_part.mesh.height=part[3]
		bell_part.material_override=StandardMaterial3D.new()
		bell_part.material_override.albedo_color=brass
		bell_part.material_override.metallic=.55
		bell_part.material_override.roughness=.29
		bell.add_child(bell_part)
		bell_part.position.y=part[0]

func swallow():
	var body=Node3D.new()
	add_child(body)
	var wings=[]
	builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	pole(Vector3(0,0,-.17),Vector3(0,0,.2),.079,.036,INK)
	pole(Vector3(0,0,-.159),Vector3(0,0,-.27),.075,.002,INK)
	pole(Vector3(0,-.032,-.139),Vector3(0,-.024,.14),.064,.043,Color("fff1d2"))
	for k in [-1,1]:
		tri(Vector3(0,0,.3),Vector3(k*.048,0,.13),Vector3(k*.158,.012,.48),INK)
	var torso=MeshInstance3D.new()
	body.add_child(torso)
	torso.mesh=finish_mesh(.05)
	for k in [-1,1]:
		builder=SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		quad(Vector3(0,.01,-.13),Vector3(.26*k,.014,-.15),Vector3(.3*k,.02,.014),Vector3(0,.0,.13),INK)
		tri(Vector3(k*.26,.014,-.15),Vector3(k*.3,.02,.014),Vector3(.65*k,.042,.105),Color("282538"))
		var wing=MeshInstance3D.new()
		body.add_child(wing)
		wing.mesh=finish_mesh(.09)
		wings.append(wing)
	birds.append([body,wings])

func setup(game):
	h=game
	position=OFFSET
	cam=h.cam
	old_env=cam.environment
	old_far=cam.far
	cam.far=104.
	reduced=h.motion!=0
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("408ad6")
	sky.sky_horizon_color=Color("c0def2")
	sky.sky_curve=.06
	sky.ground_horizon_color=Color("9fc9f9")
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("feefe6")
	env.ambient_light_energy=.38
	env.fog_enabled=true
	env.fog_light_color=Color("9faed9")
	env.fog_light_energy=1.
	env.fog_density=.012
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=.49
	env.tonemap_white=4.4
	cam.environment=env
	sun=DirectionalLight3D.new()
	sun.rotation=Vector3(-.72,-.65,0)
	sun.light_energy=1.05
	sun.light_color=Color("ffebc9")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=39.
	sun.shadow_bias=.047
	add_child(sun)
	rng.seed=1804
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	field()
	fence()
	grove()
	chapel()
	var place=MeshInstance3D.new()
	place.mesh=finish_mesh(.096)
	add_child(place)
	for i in 5:swallow()
	var shower=CPUParticles3D.new()
	shower.mesh=SphereMesh.new()
	shower.mesh.radial_segments=5
	shower.mesh.rings=2
	shower.mesh.radius=.028
	shower.mesh.height=.013
	shower.material_override=StandardMaterial3D.new()
	shower.material_override.albedo_color=Color("ffbbca")
	shower.material_override.emission_enabled=true
	shower.material_override.emission=Color("c08278")
	shower.position=Vector3(0,5.,-4.1)
	shower.amount=390 if reduced else 1560
	shower.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	shower.emission_box_extents=Vector3(6,1.65,11)
	shower.direction=Vector3(.75,-.53,.1)
	shower.gravity=Vector3(.12,-.17,.081)
	shower.initial_velocity_min=.41
	shower.initial_velocity_max=1.23
	shower.angular_velocity_min=-155.
	shower.angular_velocity_max=153.
	shower.spread=31
	shower.lifetime=6.
	shower.preprocess=6.
	add_child(shower)
	sound=AudioStreamPlayer.new()
	add_child(sound)
	sound.bus="EfecteHan"
	sound.stream=preload("res://Sunete/Mierle.wav")
	sound.volume_db=-12.
	if not h.mute and not h.skip_sound:sound.play()

func animate(t):
	var u=smoothstep(.0,17.,t)
	var z=6.-u*15.
	var at=Vector3(center(z)*.86,1.46+ground(0,z),z)
	var to=Vector3(center(z-4.),1.81,z-4.)
	if reduced:
		at=Vector3(.1,2.+u,-4.)
		to=Vector3(1.,3.,-17.)
	else:
		var up=smoothstep(3.,12.,t)
		var dip=smoothstep(12.,17.,t)
		at.y+=5.84*up-.45*dip
		at.x+=.16*sin(PI*u)+1.32*smoothstep(8.,13.,t)
		to=to.lerp(Vector3(1.+.39*dip,7.14-1.07*dip,-16.),up)
	cam.position=at+OFFSET
	cam.look_at(to+OFFSET)
	cam.fov=61.-16.*smoothstep(6.,12.,t)-21.*smoothstep(12.,16.8,t)
	bell.rotation.z=sin(t*3.)*smoothstep(8.,11.,t)*.62
	flowers.position.x=sin(t*1.65)*.038
	for j in birds.size():
		var pair=birds[j]
		var phase=t-.33*j
		var b=pair[0]
		var travel=clampf((phase-2.)/11.,.0,1.)
		var retreat=smoothstep(13.,17.,phase)
		b.position=Vector3(1.36*sin(phase*1.24+j*.5)+.57*j-.95,2.23+.46*sin(j+phase*1.81)+4.79*travel,-1.-travel*13.-retreat*14.)
		if j==0:
			b.position=b.position.lerp(Vector3(1.34,6.25,-15.58),smoothstep(12.1,14.31,t))
		b.rotation=Vector3(.12*sin(t+j),-.46*cos(phase*1.24+j*.5),.32*cos(phase*1.24+j))
		var flap=.78*sin(phase*22.+j)*(.63+.37*sin(phase*3.))
		if j==0 and t>14.1:
			b.rotation.y=1.6
			flap=lerpf(flap,-1.31,smoothstep(14.1,14.56,t))
		pair[1][0].rotation.z=-flap
		pair[1][1].rotation.z=flap
	if sound:sound.volume_db=-12.-40.*smoothstep(14.5,17.,t)
func restore():
	cam.environment=old_env
	cam.far=old_far
	sound.stop()
