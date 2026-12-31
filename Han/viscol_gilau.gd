extends Node3D
# Temporary high-detail weather rig. All clocks refer to the arrival timeline.
var game
var bus
var drifts
var snowmat
var original_env
var sky
var river
var bolt
var previous=Vector3.ZERO
var curtains=[]
var treeline={}
var motion=1.
var accumulator=0.

func setup(h,coach,factor):
	game=h
	bus=coach
	motion=factor
	original_env=h.cam.environment
	var env=original_env.duplicate()
	sky=ShaderMaterial.new()
	sky.shader=preload("res://Han/gilau_cer.gdshader")
	sky.set_shader_parameter("forest",preload("res://Han/PadureHDR.res"))
	sky.set_shader_parameter("clouds",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
	env.sky=preload("res://Han/cer_gilau.gd").make_sky(Sky.RADIANCE_SIZE_128)
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy=.89
	h.cam.environment=env
	var snow=ShaderMaterial.new()
	snow.shader=preload("res://Han/gilau_nea.gdshader")
	for stand in h.get_node("BraziGilau").get_children():
		if str(stand.name).begins_with("Coroane"):stand.material_override=snow
		# Move paired trunk and canopy batches behind the new rooflines.
		# The two stands on the footpath side of the road stay in place.
		if stand.name in [&"Coroane4",&"Coroane6",&"Trunchiuri4",&"Trunchiuri6"]:
			treeline[stand]=stand.position
			stand.position.z+=10.5
	river=ShaderMaterial.new()
	river.shader=preload("res://Han/gilau_apa.gdshader")
	river.set_shader_parameter("field",preload("res://Han/SomesFFT.res"))
	game.get_node("SosireGilau/Somes").material_override=river
	game.get_node("Exterior/Ploaie").emitting=false
	var village=preload("res://Han/sat.gd").new()
	add_child(village)
	village.build()
	flakes()
	lightning()
	for s in [-1,1]:curtain(s)
	
func lightning():
	bolt=MeshInstance3D.new()
	add_child(bolt)
	var source=ImmediateMesh.new()
	bolt.mesh=source
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color(2.4,2.7,3.8)
	var rng=RandomNumberGenerator.new()
	rng.seed=1608
	source.surface_begin(Mesh.PRIMITIVE_LINES,m)
	var p=Vector3(38.,25.,39.)
	for j in 35:
		var q=p+Vector3(rng.randf_range(-.74,.81),-.61,rng.randf_range(-.52,.62))
		source.surface_add_vertex(p)
		source.surface_add_vertex(q)
		if j%11==5:
			var a=p
			for i in 8:
				var b=a+Vector3(rng.randf_range(-.31,.76),-.33,rng.randf_range(-.16,.41))
				source.surface_add_vertex(a)
				source.surface_add_vertex(b)
				a=b
		p=q
	source.surface_end()
	bolt.visible=false

# Two gathered fabric strips with pinned tops and distance constraints.
func curtain(side):
	var instance=MeshInstance3D.new()
	add_child(instance)
	instance.mesh=ImmediateMesh.new()
	var weave=StandardMaterial3D.new()
	weave.cull_mode=BaseMaterial3D.CULL_DISABLED
	weave.albedo_color=Color("902c21")
	weave.roughness=.89
	instance.material_override=weave
	var pts=PackedVector3Array()
	for row in 11:
		for col in 5:pts.append(Vector3(.015*cos(PI*col),-.099*row,side*.038*col))
	curtains.append({"side":side,"obj":instance,"pts":pts,"old":pts.duplicate()})

func fabric(t,dt):
	accumulator+=dt
	var steps=mini(5,int(accumulator*60.))
	accumulator-=steps/60.
	for cloth in curtains:
		var obj=cloth.obj
		obj.global_transform=bus.global_transform.translated_local(Vector3(1.115,2.638,-1.092+cloth.side*.466))
		var points=cloth.pts
		for n in steps:
			for i in range(5,55):
				var point=points[i]
				var force=Vector3(-.57-.56*cos(4.*t+i*.14),-9.81,1.67*sin(t*3.82+i*.02))
				points[i]+=(point-cloth.old[i])*.955+force/3600.
				cloth.old[i]=point
			for pass_id in 5:
				for i in range(5,55):
					for offset in [1,5]:
						if offset==1 and i%5==0:continue
						var d=points[i]-points[i-offset]
						var diff=d.normalized()*(d.length()-(.099 if offset==5 else .048))
						if i-offset<5:points[i]-=diff
						else:
							points[i]-=diff*.5
							points[i-offset]+=diff*.5
					points[i].x=clampf(points[i].x,-.127,.026)
					points[i].z=cloth.side*maxf(-.025,cloth.side*points[i].z)
		cloth.pts=points
		obj.mesh.clear_surfaces()
		obj.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for y in 10:
			for x in 4:
				var a=y*5+x
				var normal=(points[a+1]-points[a]).cross(points[a+5]-points[a]).normalized()
				obj.mesh.surface_set_normal(normal)
				for k in [0,5,1,1,5,6]:obj.mesh.surface_add_vertex(points[a+k])
		obj.mesh.surface_end()

func tick(t,dt,external):
	var flash=motion*(.82*exp(-pow((t-5.69)*9.,2))+.28*exp(-pow((t-5.97)*13.,2)))
	var cam=game.cam
	bolt.visible=flash>.28
	sky.set_shader_parameter("fulger",flash)
	cam.environment.fog_density=.028-.009*float(external)
	game.get_node("Noapte").light_energy=.35+flash*1.25
	river.set_shader_parameter("time",t)
	drifts.position=cam.position
	snowmat.set_shader_parameter("t",t)
	snowmat.set_shader_parameter("pos",cam.position)
	snowmat.set_shader_parameter("cabin",Vector2(bus.position.x,bus.position.z))
	snowmat.set_shader_parameter("heading",bus.rotation.y)
	snowmat.set_shader_parameter("speed",.85 if external else .08)
	snowmat.set_shader_parameter("flash",flash)
	if bus.visible:fabric(t,minf(dt,.083))
	else:
		for cloth in curtains:cloth.obj.hide()
	var axis=cam.basis
	var diff=axis.z-previous
	var velocity=Vector2(diff.dot(axis.x),-diff.dot(axis.y))
	if velocity.length()>.24:velocity=Vector2.ZERO
	previous=axis.z
	var smear=velocity.limit_length(.011)*motion
	if external:smear=Vector2(.0016*motion,0.)
	if not external and t>9.6 and t<12.1:smear*=.15
	if t>=18.25:smear=Vector2.ZERO
	game.film.set_shader_parameter("deplasare",smear)

func finish():
	game.cam.environment=original_env
	game.get_node("Exterior/Ploaie").emitting=true
	game.get_node("SosireGilau/Somes").material_override=null
	for stand in game.get_node("BraziGilau").get_children():stand.material_override=null
	for stand in treeline:stand.position=treeline[stand]
	treeline.clear()
	game.get_node("Noapte").light_energy=.35
	game.film.set_shader_parameter("deplasare",Vector2.ZERO)
	hide()
	queue_free()

func flakes():
	var group=GPUParticles3D.new()
	add_child(group)
	drifts=group
	group.lifetime=2.
	group.amount=8400
	group.preprocess=2.1
	group.fixed_fps=60
	group.visibility_aabb=AABB(Vector3(-50,-32,-50),Vector3(100,64,100))
	group.local_coords=true
	group.use_fixed_seed=true
	group.seed=318
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var proc=ShaderMaterial.new()
	proc.shader=Shader.new()
	proc.shader.code="""shader_type particles;
float h(float p){return fract(sin(p)*9513.7);}
void start(){
 float f=float(INDEX);
 CUSTOM=vec4(h(f),h(f+17.6),h(f+41.1),h(f+98.));
}
void process(){
 TRANSFORM[3]=vec4(.0,.0,.0,1.);
}"""
	group.process_material=proc
	var mesh=QuadMesh.new()
	group.draw_pass_1=mesh
	snowmat=ShaderMaterial.new()
	snowmat.shader=Shader.new()
	snowmat.shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled,depth_draw_never;
uniform float t;
uniform vec3 pos;
uniform float speed;
uniform float flash;
uniform vec2 cabin;
uniform float heading;
varying float fade;
void vertex(){
 vec3 box=vec3(42.,23.,42.);
 float h=INSTANCE_CUSTOM.w;
 vec3 p=INSTANCE_CUSTOM.xyz*box+vec3(t*1.46+h*sin(t*2.+218.*h),-t*(.86+1.12*h),t*.534);
 vec3 d=mod(p-pos+box*.5,box)-box*.5;
 p=d+pos;
 float q=length(d);
 fade=(1.-smoothstep(14.,21.,q))*smoothstep(.72,2.,q)*smoothstep(.07,.37,p.y);
 vec2 rel=p.xz-cabin;
 vec2 local=vec2(dot(rel,vec2(cos(heading),-sin(heading))),dot(rel,vec2(sin(heading),cos(heading))));
 if(abs(local.x)<1.29 && abs(local.y)<5.86 && p.y<3.22)fade=0.;
 MODELVIEW_MATRIX=mat4(1.);
 MODELVIEW_MATRIX[3]=VIEW_MATRIX*vec4(p,1.);
 VERTEX.xy*=vec2(1.,1.32+.36*speed)*(.012+.031*h+.012*smoothstep(9.,19.,q));
}
void fragment(){
 float a=length(UV-.5);
 ALBEDO=vec3(.62,.86,1.)*(1.+flash);
 ALPHA=(1.-smoothstep(.07,.52,a))*.74*fade;
}"""
	mesh.material=snowmat

