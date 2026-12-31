extends Node3D
# Shared material batches for the winter exteriors. All city parts can also
# be authored in a local facade frame, facing +Z with street level at y=0.
const CITY = 1<<18
const RIVER = 1<<19
const SHORE = 1<<17
const STONE = preload("res://Decor/Fuga_rustic_stone_wall_Diffuse.jpg")
const PLASTER = preload("res://Decor/Fuga_clay_plaster_Diffuse.jpg")
const ROCK = preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg")
const BARK = preload("res://Decor/Fuga_bark_brown_02_Diffuse.jpg")
const NOISE = preload("res://Decor/Fuga_brown_mud_rocks_01_nor_gl.jpg")
var rng = RandomNumberGenerator.new()
var batches = {}
var glows = []
var detailed = false
var willow
var facade = Transform3D.IDENTITY

func piece(group,p,size,c,axes=Basis.IDENTITY):
	if not batches.has(group):batches[group]=[]
	batches[group].append([facade*Transform3D(axes*Basis.from_scale(size),p),Color(c)])

func beam(a,b,w,c,group="solid"):
	var d=b-a
	var axis=d.normalized()
	var x=axis.cross(Vector3.BACK if absf(axis.z)<.94 else Vector3.RIGHT).normalized()
	piece(group,(a+b)*.5,Vector3(w,d.length()+.017,w),c,Basis(x,axis,x.cross(axis)))

func halo(p,radius,light):
	glows.append([facade*p,radius,Color(light)])

func flush():
	# Small pools of light around street lamps and stairway bulbs.
	var lights = MultiMeshInstance3D.new()
	var sprites = MultiMesh.new()
	sprites.transform_format = MultiMesh.TRANSFORM_3D
	sprites.use_colors = true
	sprites.mesh = QuadMesh.new()
	sprites.instance_count = glows.size()
	for i in glows.size():
		var lamp=glows[i]
		sprites.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*lamp[1]),lamp[0]))
		sprites.set_instance_color(i,lamp[2])
	lights.layers=CITY
	lights.multimesh=sprites
	var shine=ShaderMaterial.new()
	shine.shader=preload("res://Han/cluj_lampi.gdshader")
	lights.material_override=shine
	lights.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lights)
	glows.clear()

	for group in batches:
		var list = batches[group]
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .91
		mat.metallic_specular = .11
		if group=="lit":
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			if detailed:
				mat.emission_enabled=true
				mat.emission=Color("f49e4c")
				mat.emission_energy_multiplier=.18
		var maps = {"limestone":STONE,"stucco":PLASTER,"bark":BARK,"rock":ROCK,"timber":preload("res://Decor/Fuga_rough_wood_Diffuse.jpg")}
		if maps.has(group):
			mat.albedo_texture = maps[group]
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE*(.45 if group=="limestone" else 1.3)
		var mesh
		if group in ["rock","snow","bush"]:
			mesh = SphereMesh.new()
			mesh.height=1.
			mesh.radius=.5
			mesh.radial_segments=9 if group=="rock" else 7
			mesh.rings=4
		elif group=="frond":
			mesh = QuadMesh.new()
			mesh.size=Vector2.ONE
			mesh.subdivide_depth=14
		else:
			mesh = BoxMesh.new()
			if detailed and group=="limestone":
				mesh.subdivide_width=32
				mesh.subdivide_height=5
		if detailed and group in ["frond","snow","limestone","stucco","slate","glass"]:
			mat=detail_material(group)
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = list.size()
		for j in list.size():
			mm.set_instance_transform(j,list[j][0])
			mm.set_instance_color(j,list[j][1])
		var stand = MultiMeshInstance3D.new()
		stand.name = group
		stand.layers = SHORE if group in ["rock","snow","grass"] else CITY
		stand.multimesh = mm
		stand.material_override = mat
		add_child(stand)
	batches.clear()

func randf_between(a,b):
	return rng.randf_range(a,b)

func tree(p,height):
	var base=p
	var wood="4a363c"
	for i in 4:
		var q=base+height*Vector3(randf_between(-.04,.04),.204,randf_between(-.03,.03))
		beam(base,q,height*(.046-i*.009),wood,"bark")
		for j in 3:
			var az=(i+j*2.094)+randf_between(-.31,.31)
			var extent=height*(.35-.049*i)*randf_between(.58,1.22)
			var v=Vector3(cos(az),randf_between(.37,1.26),sin(az))*extent
			var mid=q+v*.63
			beam(q,mid,.044*extent,wood,"bark")
			beam(mid,mid+v*.47+Vector3.UP*extent*.35,.021*extent,wood,"bark")
			for signum in [-1,1]:
				var twig=v.rotated(Vector3.UP,signum*.92)*.55+Vector3.UP*.26*extent
				var tip=mid+twig
				beam(mid,tip,.02*extent,wood,"bark")
				if p.z> -51. or p.z< -94.:
					for k in 3:
						var fork=twig.rotated(Vector3.UP,1.22*k-1.11)*.72
						var root_pt=mid.lerp(tip,.47+.217*k)
						beam(root_pt,root_pt+fork,.011*extent,wood,"bark")
						beam(root_pt+fork*.71,root_pt+fork*1.18+v*.17,.006*extent,wood,"bark")
		base=q

func villa(x,z,width,floors):
	var height=3.12*floors+.55
	var depth=7.6
	var wall=Vector3(x,3.54,z)
	var palette=["edd3be","d69579","e8d9c1","d1b894","de9e79","b8b2bc"]
	var col = palette[rng.randi_range(0,palette.size()-1)]
	piece("stucco",wall+Vector3(0,height*.5,-depth*.5),Vector3(width,height,depth),col)
	var crown=wall+Vector3.UP*height
	piece("solid",crown,Vector3(width+.31,.34,.48),"efe5ce")
	for s in [-1,1]:
		var angle=Basis(Vector3.RIGHT,s*.592)
		var roof=crown+Vector3(0,1.28,-depth*.5+s*2.)
		piece("solid",roof,Vector3(width+.73,.46,5.06),"613e43",angle)
		piece("solid",roof+Vector3.UP*.246,Vector3(width+.77,.17,5.11),"d6d5e0",angle)
		piece("solid",wall+Vector3(s*(width*.5-.19),height*.5,.061),Vector3(.32,height,.14),"f8edd6")
	piece("solid",crown+Vector3(width*.28,2.4,-3.3),Vector3(.89,2.4,.86),"865349")
	var n=floori(width/2.35)
	for j in floors:
		var row=wall+Vector3(0,j*3.12+1.66,.08)
		piece("solid",row+Vector3.DOWN*1.41,Vector3(width,.103,.15),"f7dab7")
		for i in n:
			var p=row+Vector3(width*((i+.5)/n-.5),0,.05)
			piece("solid",p,Vector3(1.38,2.01,.22),"e9d8b8")
			var lit=rng.randf()>.6
			piece("lit" if lit else "solid",p+Vector3.BACK*.14,Vector3(1.13,1.77,.068),"ffd197" if lit else "393446")
			piece("solid",p+Vector3.BACK*.19,Vector3(.071,1.81,.062),"5b413e")
			piece("solid",p+Vector3(0,.29,.19),Vector3(1.17,.094,.062),"543f41")
			piece("solid",p+Vector3(0,-.96,.14),Vector3(1.54,.136,.41),"efefea")

func detail_material(group):
	var mat=ShaderMaterial.new()
	if group=="frond":
		mat.shader=preload("res://Han/cluj_salcie.gdshader")
		willow=mat
	elif group=="snow":
		mat.shader=preload("res://Han/cluj_nea.gdshader")
		mat.set_shader_parameter("grain_map",ROCK)
	else:
		mat.shader=preload("res://Han/cluj_fatade.gdshader")
		var kind=["limestone","stucco","glass","slate"].find(group)
		var normals=[preload("res://Decor/Fuga_rustic_stone_wall_nor_gl.jpg"),preload("res://Decor/Fuga_clay_plaster_nor_gl.jpg"),NOISE,preload("res://Decor/Fuga_roof_slates_02_nor_gl.jpg")]
		mat.set_shader_parameter("kind",kind)
		mat.set_shader_parameter("normal_map",normals[kind])
		mat.set_shader_parameter("stone_map",[STONE,PLASTER,ROCK,preload("res://Decor/Fuga_roof_slates_02_Diffuse.jpg")][kind])
	return mat

