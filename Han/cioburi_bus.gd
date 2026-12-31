extends MultiMeshInstance3D

# Irregular window tessellation. Keep every fragment on the cutscene clock
# (including slow frames, F7 previews and jumps), with a single draw call.
var rest=[]
var velocity=[]
var spin=[]
var rng=RandomNumberGenerator.new()

func build():
	rng.seed=8209
	var shard=SurfaceTool.new()
	shard.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3.ZERO,Vector3.RIGHT,Vector3.UP]:
		shard.set_normal(Vector3.BACK)
		shard.add_vertex(p)
	var m=StandardMaterial3D.new()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.albedo_color=Color("82b2bf")
	m.metallic=.6
	m.roughness=.15
	m.emission_enabled=true
	m.emission=Color("7194a1")
	m.emission_energy_multiplier=.45
	m.vertex_color_use_as_albedo=true
	shard.set_material(m)
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	multimesh.mesh=shard.commit()
	cast_shadow=SHADOW_CASTING_SETTING_OFF
	window(Vector3(0,2.022,-4.58),Vector3.RIGHT*2.31,1.495,Vector3.FORWARD,12)
	for i in 2:
		window(Vector3(1.239,2.037,-2.304+1.219*i),Vector3.BACK*1.184,1.422,Vector3.RIGHT,7)
	multimesh.instance_count=rest.size()
	for i in rest.size():
		multimesh.set_instance_color(i,Color.WHITE*rng.randf_range(.36,1.22))

func window(center,width,height,outside,n):
	var last=[]
	for j in 9:
		var row=[]
		for i in n+1:
			var u=(i+(rng.randf_range(-.39,.39) if i>0 and i<n else 0.))/n
			var v=(j+(rng.randf_range(-.39,.39) if j>0 and j<8 else 0.))/8.
			row.append(center+width*(u-.5)+Vector3.UP*(v-.5)*height)
			if i and j:
				triangle(row[i-1],row[i],last[i],outside)
				triangle(last[i],last[i-1],row[i-1],outside)
		last=row

func triangle(a,b,c,normal):
	var rot=Basis(b-a,c-a,(b-a).cross(c-a).normalized())
	rest.append(Transform3D(rot,(a+b+c)/3.))
	velocity.append(normal*rng.randf_range(.65,3.8)+Vector3(rng.randf_range(-1.,1.),rng.randf_range(-2.,1.95),rng.randf_range(-2.,.7)))
	spin.append(Vector3(rng.randf_range(-16.,16.),rng.randf_range(-12.,12.),rng.randf_range(-8.,8.)))

func frame(dt):
	var t=dt*.81
	for i in rest.size():
		var tr=rest[i]
		var rot=Basis.from_euler(spin[i]*t)*tr.basis
		var point=tr.origin+velocity[i]*t-Vector3.UP*4.9*t*t
		multimesh.set_instance_transform(i,Transform3D(rot,point-(rot.x+rot.y)/3.))
