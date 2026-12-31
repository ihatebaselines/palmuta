extends "res://Han/sat.gd"

# A self-contained road beyond the playable area. Sample the centre line by
# distance, not just X, so the tyres and camera keep pace through both bends.
const LENGTH=10.60
const SIGN_TIME=7.03
const SIGN_STEPS=246
var signpost
var arc=PackedFloat32Array()

func bend(x):
	return 8.*(1.-smoothstep(-61.,-36.,x))+14.*smoothstep(9.,44.,x)-18.*smoothstep(44.,82.,x)+16.*smoothstep(82.,120.,x)

func road_point(x,offset=0.,height=0.):
	var tangent=(bend(x+.05)-bend(x-.05))*10.
	return Vector3(x,height,bend(x))+Vector3(-tangent,0,1).normalized()*offset

func prepare(h,quality):
	name="DrumCluj"
	position=Vector3(0,0,400)
	detailed=quality
	rng.seed=59122
	arc.append(0.)
	# Continue the sampled road beyond the tracking shot for the ride inside.
	for i in SIGN_STEPS+66:
		var x=105.-.5*i
		arc.append(arc[-1]+road_point(x).distance_to(road_point(x-.5)))
	asphalt()
	var previous=null
	for j in 71:
		var x=-43.+j*2.65
		var p=road_point(x,-3.22,.58)
		if x>9.:
			if previous!=null:beam(previous,p,.123,"8c929c")
			previous=p
			piece("solid",p-Vector3.UP*.35,Vector3(.095,.93,.12),"a1b0b4")
			piece("lit",p+Vector3.UP*.1,Vector3(.065,.092,.13),"ff7128")
		if j%5==0:
			lantern(road_point(x,5.47),-1.,quality or j%10==0)
	for j in 7:
		var x=-39.+j*11.
		house(Vector3(x,-.1,bend(x)+12.6),PI,9.7,3 if detailed and j%2==0 else 2)
	for j in 4:
		house(Vector3(-10.-j*10.6,-.1,-11.4),0.,9.2,1+j%2)
	for j in 14:
		var z=-60.+j*8.6
		if absf(z)<7. or (z>0. and z<12.):continue
		var floors=rng.randi_range(3,8)
		var base=Vector3(-60.+randf_between(-6.,3.),0,z)
		piece("solid",base+Vector3.UP*(floors*1.35),Vector3(7,2.7*floors,7.56),"393b4a")
		piece("solid",base+Vector3.UP*(floors*2.7),Vector3(7.43,.34,7.97),"8391a1")
		for k in floors:
			piece("solid",base+Vector3(3.51,k*2.7,0.),Vector3(.43,.16,7.61),"787284")
			for n in 3:
				var p=base+Vector3(3.55,1.56+2.7*k,(n-1)*2.32)
				var lit=rng.randf()>.45
				piece("lit" if lit else "solid",p,Vector3(.08,1.39,1.34),("e79a54" if rng.randf()<.76 else "8aabc2") if lit else "1b2031")
				piece("solid",p+Vector3.RIGHT*.08,Vector3(.096,1.48,.085),"242234")
				piece("solid",p+Vector3(.09,.34,0),Vector3(.1,.085,1.41),"292236")
				if n==0:
					piece("solid",p+Vector3(.31,-.92,0),Vector3(.83,.69,2.35),"837478")
					piece("solid",p+Vector3(.31,-.55,0),Vector3(.91,.093,2.38),"d9d4db")
	# Thin rows of distant lights extend the street into the city.
	for j in 3:
		for side in [-1,1]:
			var q=Vector3(-52.-8.*j,4.6-.42*j,4.1*side)
			piece("lit",q,Vector3(.32,.23,.33),"f1b870")
			halo(q,3.8,"fb8528")
	for i in 9:
		var x=-5.4-5.67*i
		tree(Vector3(x,0.,-7.9-randf_between(0.,2.)),randf_between(4.5,9.))
	house(Vector3(-63.,-.1,-1.7),PI*.5,9.2,3 if detailed else 2)
	tree(Vector3(-54.,0.,-1.6),7.3)
	lantern(Vector3(-49.,0.,-.48),1.,detailed)
	if detailed:
		for i in 13:
			var x=32.+i*8.15
			tree(road_point(x,randf_between(7.,10.)),randf_between(4.,8.))
	woods(h)
	signpost=preload("res://Han/indicator_cluj.gd").new()
	add_child(signpost)
	signpost.position=Vector3(0.,2.52,-5.62)
	signpost.rotation.y=1.30
	signpost.build()
	facade=signpost.transform
	for i in 12:
		piece("snow",Vector3((i-5.5)*.274,1.214,-.036),Vector3(.49,randf_between(.034,.079),.17),"dce1e8")
	facade=Transform3D.IDENTITY
	flush()

func house(p,yaw,width,stories):
	facade=Transform3D(Basis(Vector3.UP,yaw),p)
	var decor=preload("res://Han/faleza.gd").new()
	decor.city=self
	# Both styles in the river scene stand on a raised quay.
	var front=facade
	facade=front.translated_local(Vector3(0,-3.54,0))
	if stories==3:decor.mansard(0.,0.,width)
	else:villa(0.,0.,width,stories)
	facade=front
	var eaves=stories*3.12+.55 if stories<3 else 7.61
	piece("limestone",Vector3(0,.27,-3.8),Vector3(width+.18,.63,7.81),"9f8a78")
	for side in [-1,1]:
		# Close the two ends of the gabled roofs with stepped timber boards.
		if stories<3:
			for k in 16:
				piece("bark",Vector3(side*(width*.5-.09),eaves+.08+.16*k,-3.8),Vector3(.19,.168,7.62-.47*k),"ac8b72")
		var edge=front.translated_local(Vector3(side*width*.5,0,-3.8))
		facade=edge.rotated_local(Vector3.UP,side*PI*.5)
		for j in mini(stories,2):
			for i in [-1,1]:decor.window(Vector3(i*1.52,1.98+3.03*j,.08),1.08,1.51,rng.randf()>.4)
		facade=front
		piece("bark",Vector3(side*(width*.5-.09),eaves*.5,.23),Vector3(.09,eaves,.12),"684232")
	var door=Vector3(0,1.56,.54)
	piece("bark",door,Vector3(1.63,2.84,.24),"845334")
	piece("solid",door+Vector3.BACK*.14,Vector3(1.26,2.55,.09),"42323a")
	piece("lit",door+Vector3(0,.55,.19),Vector3(.94,.82,.05),"ffd292")
	piece("solid",door+Vector3(.46,-.26,.22),Vector3(.14,.08,.08),"efb478")
	piece("slate",door+Vector3(0,1.58,.41),Vector3(2.4,.15,1.7),"384664",Basis(Vector3.RIGHT,.29))
	piece("solid",door+Vector3(0,1.69,.41),Vector3(2.48,.11,1.75),"ede7e3",Basis(Vector3.RIGHT,.29))
	for i in 2:piece("solid",Vector3(0,.1+i*.16,.98-i*.21),Vector3(2.27-i*.12,.21,1.35-i*.27),"918c8a")
	if stories==2:
		piece("solid",Vector3(0,3.54,.9),Vector3(width*.79,.28,1.88),"dbcac2")
		piece("bark",Vector3(0,4.52,1.69),Vector3(width*.79,.16,.17),"946249")
		for i in 23:
			piece("bark",Vector3((i-11)*width*.034,4.04,1.69),Vector3(.099,.96,.095),"73483f")
	var lights=roundi(width*2.6)
	for i in lights:
		var u=(i+.5)/lights
		var bulb=Vector3(width*(u-.5),eaves-.32-absf(sin(u*TAU))*.23,.65)
		piece("lit",bulb,Vector3(.07,.105,.07),"ffb458" if i%4 else "fff3dc")
		halo(bulb,.82,"ffad45")
	decor.city=null
	facade=Transform3D.IDENTITY

# A connected snow bank follows the normal of the carriageway, even at
# the steepest curve. Offset the crest separately from the foot of the drift.
func drift(side,powder):
	var surf=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 201:
		var x=i-60.
		var crest=.26+.085*sin(x*.93)+.09*sin(x*.32)
		for j in 5:
			var u=j*.25
			var offset=(-2.82 if side<0 else 4.99)+side*u*(2.44+.56*cos(.76*x))
			surf.set_uv(Vector2(x,u))
			surf.add_vertex(road_point(x,offset,crest*sin(u*PI)-.042))
			if i>0 and j<4:
				for k in ([0,5,1,1,5,6] if side>0 else [0,1,5,1,6,5]):surf.add_index(i*5-5+j+k)
	surf.generate_normals()
	var snow=MeshInstance3D.new()
	snow.mesh=surf.commit()
	snow.material_override=powder
	add_child(snow)

func asphalt():
	var bed=MeshInstance3D.new()
	bed.mesh=BoxMesh.new()
	bed.mesh.size=Vector3(240.,.2,180.)
	bed.position=Vector3(42.,-.125,0)
	var powder=StandardMaterial3D.new()
	powder.albedo_color=Color("b1a7a5")
	powder.roughness=.92
	powder.uv1_triplanar=true
	powder.uv1_world_triplanar=true
	powder.uv1_scale=Vector3.ONE*.26
	powder.cull_mode=BaseMaterial3D.CULL_DISABLED
	if detailed:
		powder.normal_enabled=true
		powder.normal_texture=NOISE
		powder.normal_scale=.18
	bed.material_override=powder
	add_child(bed)
	for side in [-1,1]:drift(side,powder)
	var skin=SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 401:
		var x=-60.+i*.5
		for side in [-2.91,5.05]:
			skin.set_uv(Vector2(i*.0625,side*.125))
			skin.set_normal(Vector3.UP)
			skin.add_vertex(road_point(x,side,.024))
		if i>0:
			for k in [0,2,1,2,3,1]:skin.add_index(i*2-2+k)
			for offset in [-2.48,1.67,4.59]:
				if offset==1.67 and i%10>4:continue
				beam(road_point(x-.5,offset,-.011),road_point(x,offset,-.011),.103,"dbd5c9")
	var ribbon=MeshInstance3D.new()
	ribbon.mesh=skin.commit()
	var mat=StandardMaterial3D.new()
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture=ROCK
	mat.albedo_color=Color("65728e")
	mat.roughness=.38
	if detailed:
		mat.normal_enabled=true
		mat.normal_texture=NOISE
		mat.normal_scale=.13
		mat.clearcoat_enabled=true
		mat.clearcoat=.32
	ribbon.material_override=mat
	add_child(ribbon)

func woods(h):
	var plants=[]
	# A regular inner treeline keeps the silhouette intact on lower presets.
	for i in 27:
		var x=33.+i*3.92
		plants.append([Vector3(x,-.1,bend(x)-randf_between(13.9,17.4)),randf_between(7.,13.)])
		plants.append([Vector3(x,-.1,bend(x)+randf_between(14.,21.)),randf_between(8.,16.)])
	for i in (260 if detailed else 99):
		var x=randf_between(17.,139.)
		var offset=randf_between(17.,46.)*(-1 if i%2 else 1)
		if i%2:offset=-randf_between(8.7,42.)
		var p=road_point(x,offset,-.1)
		if p.x<31. and p.z>7.:continue
		if p.z<bend(p.x) and p.z>bend(p.x)-14.:continue
		if p.x<16. and p.z> -13.:continue
		plants.append([p,randf_between(6.7,18.)])
	for leaf in [false,true]:
		var forest=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=h.get_node("BraziGilau/"+("Coroane0" if leaf else "Trunchiuri0")).multimesh.mesh
		mm.instance_count=plants.size()
		for j in plants.size():
			var p=plants[j][0]
			var height=plants[j][1]
			# Keep the nearest treetops below the crane on the first bend.
			if p.x>92. and p.z<bend(p.x):height=minf(height,10.6)
			if not leaf:p.y+=.424*height
			mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,p.z).scaled(Vector3.ONE*height),p))
		forest.multimesh=mm
		if leaf and detailed:
			var snow=ShaderMaterial.new()
			snow.shader=preload("res://Han/gilau_nea.gdshader")
			forest.material_override=snow
		add_child(forest)

func frame(t,bus,cam,motion):
	var distance=clampf(t/LENGTH,0.,1.)*arc[SIGN_STEPS]
	if t>LENGTH:
		var elapsed=t-LENGTH
		var speed=arc[SIGN_STEPS]/LENGTH
		distance=minf(arc[-1],distance+speed*elapsed/(1.+.19*elapsed))
	var i=clampi(arc.bsearch(distance),1,arc.size()-1)
	var x=105.-.5*(i-1+inverse_lerp(arc[i-1],arc[i],distance))
	var back=road_point(x+2.76)
	var nose=road_point(x-2.76)
	var delta=back-nose
	var lean=clampf((back.z+nose.z)*.5-bend(x),-.32,.32)
	bus.drive(-distance,0.,t+19.,0.)
	bus.global_position=to_global(road_point(x,0.,.026))
	bus.rotation=Vector3(0.,atan2(delta.x,delta.z),motion*lean*.071)
	if t>=LENGTH:return # The interior shot controls the camera from here.
	if t<4.47:
		var u=t/4.47
		# High trailing crane, looking ahead around the S rather than
		# rotating with the steering. Keep the vehicle below the horizon.
		cam.position=to_global(Vector3(x+21.-4.*u,19.5-6.*u,bend(x)-9.8+3.5*u))
		cam.look_at(to_global(road_point(x-1.6+1.6*u,0.,1.27)))
		cam.fov=45.4-4.*u
	elif t<SIGN_TIME:
		var u=(t-4.47)/(SIGN_TIME-4.47)
		cam.position=to_global(road_point(x-15.+1.45*u,2.89,1.72+1.6*u))
		cam.look_at(bus.global_position+Vector3(-1.,1.84,0.))
		cam.fov=32.+3.*u
	else:
		# Let the coach run through frame while the tracking shot comes
		# to rest alongside the entrance sign.
		var u=clampf((t-SIGN_TIME)/(LENGTH-SIGN_TIME),0.,1.)
		var ease=1.-pow(1.-u,2.6)
		var focus=signpost.global_position
		cam.position=to_global(Vector3(21.-15.78*ease,2.22+.35*ease,-1.69-2.23*ease))
		cam.look_at(focus+Vector3(0.,-.18,.93)*(1.-ease))
		cam.fov=38.2+2.6*u
