extends "res://Han/vis.gd"

const LENGTH=157.
const MIDDLE=74.
const BORDER=44.
const RIVER=108.
const SPAN=8.
const CROSSING=-3.
const DECK_WIDTH=1.98
var sag=0.
var sway=0.
const LANTERN=Color("fca34d")
const COLD=Color("5bbdff")
var dice=RandomNumberGenerator.new()
var stems={}
var moon
var doorway
var mist
var signs=[]
var bark
var ground
var plank
var ancient
var porch_light
var beads=[]
var foliage=[]
var batches={}
var twigs=PackedVector3Array()
var ns=PackedVector3Array()
var uvs=PackedVector2Array()
var ids=PackedInt32Array()

func trail(d):
	var t=clampf(d,0.,LENGTH-12.)
	var path=(10.*sin(t*.084)+5.7*sin(t*.169))*smoothstep(3.,24.,t)*(1.-smoothstep(127.,145.,t))
	return lerpf(CROSSING,path,smoothstep(SPAN+1.,SPAN+10.,absf(t-RIVER)))

func altitude(x,z):
	var d=-z
	var rolling=.81*sin(.119*x+.08*d)+.52*cos(d*.174-.15*x)+.095*cos(.68*x-.51*d)
	var shore=absf(d-RIVER)
	if shore<SPAN+6.:
		var soil=lerpf(-2.85,.0,smoothstep(5.56+.23*sin(x),SPAN,shore))
		return lerpf(soil,rolling,smoothstep(SPAN,SPAN+6.,shore))
	return (1.-smoothstep(140.,150.,d))*rolling

func on_bridge(p):
	return absf(p.z+RIVER)<SPAN and absf(p.x-CROSSING)<DECK_WIDTH*.5

func bend(d):
	return maxf(.0,1.-pow((d-RIVER)/SPAN,2.))

func deck(d):
	return .042-(.39+sag)*bend(d)

func floor_at(x,d):
	if on_bridge(Vector3(x,0.,-d)):return deck(d)
	return altitude(x,-d)

func at(x,d):
	return Vector3(x,floor_at(x,d),-d)

func textured(image,norm=null,scale_uv=Vector3.ONE):
	var m=StandardMaterial3D.new()
	m.albedo_texture=image
	m.roughness=.91
	m.uv1_scale=scale_uv
	if norm:
		m.normal_enabled=true
		m.normal_texture=norm
	return m

func surface(mat):
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=twigs
	a[Mesh.ARRAY_NORMAL]=ns
	a[Mesh.ARRAY_TEX_UV]=uvs
	a[Mesh.ARRAY_INDEX]=ids
	if not foliage.is_empty():
		a[Mesh.ARRAY_COLOR]=PackedColorArray(foliage)
		foliage=[]
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,mat)
	twigs=PackedVector3Array()
	ns=PackedVector3Array()
	uvs=PackedVector2Array()
	ids=PackedInt32Array()
	return mesh

func earth():
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://Han/Codru/pamant.gdshader")
	mat.set_shader_parameter("leaves",preload("res://Decor/Fuga_leaves_forest_ground_Diffuse.jpg"))
	mat.set_shader_parameter("veins",preload("res://Decor/Fuga_leaves_forest_ground_nor_gl.jpg"))
	mat.set_shader_parameter("dirt",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
	const WIDTH=233
	for j in 393:
		var d=j*.5-17.
		var path=trail(d)
		for k in WIDTH:
			var x=k*.5-58.
			var p=Vector3(x,altitude(x,-d),-d)
			var n=twigs.size()
			twigs.append(p)
			ns.append(Vector3(altitude(x-.05,-d)-p.y,.05,altitude(x,-d-.05)-p.y).normalized())
			uvs.append(Vector2.ONE)
			foliage.append(Color(minf(1.,absf(x-path)*.2),0.,0.))
			if j and k:
				ids.append_array(PackedInt32Array([n-WIDTH-1,n-1,n,n-WIDTH-1,n,n-WIDTH]))
	ground=MeshInstance3D.new()
	ground.mesh=surface(mat)
	ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)

func branch(a,b,r,s,count=6):
	var delta=b-a
	var along=delta.normalized()
	var across=along.cross(Vector3.BACK if absf(along.z)<.88 else Vector3.RIGHT).normalized()
	var other=along.cross(across)
	var base=twigs.size()
	for j in count+1:
		var axis=across*cos(TAU*j/count)+other*sin(TAU*j/count)
		twigs.append(a+axis*r-along*r*.32)
		twigs.append(b+axis*s+along*s*.25)
		ns.append(axis)
		ns.append(axis)
		uvs.append(Vector2(float(j)/count,0.))
		uvs.append(Vector2(float(j)/count,delta.length()/maxf(.42,TAU*r)))
		if j:
			var k=base+2*j
			ids.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))

func split(a,dir,r,depth):
	var b=a+dir
	branch(a,b,r,r*.49,5 if depth else 3)
	if depth==0:return
	for side in [-1,1]:
		var next=dir.rotated(Vector3.UP,dice.randf_range(.27,1.1)*side)*dice.randf_range(.5,.8)
		next.y+=dice.randf_range(-.45,.65)
		split(b,next,r*.55,depth-1)

func tree(index):
	var r=dice.randf_range(.185,.39)
	var side=Vector3.RIGHT.rotated(Vector3.UP,dice.randf()*TAU)
	var trunk_curve=side*(1.9 if index<3 else dice.randf_range(.19,1.16))
	var pts=[Vector3.DOWN*.43,Vector3.UP*.52,Vector3.UP*1.35+trunk_curve*.16,Vector3.UP*2.15+trunk_curve,Vector3.UP*3.24+trunk_curve*1.18,Vector3.UP*4.32+trunk_curve*.4,Vector3.UP*6.53+trunk_curve*.31,Vector3.UP*8.46+trunk_curve,Vector3.UP*10.4+trunk_curve*1.4]
	for j in 8:
		branch(pts[j],pts[j+1],r*(1.16-.124*j),r*(1.16-.124*(j+1)),9)
		if j<3:continue
		for k in 2:
			var dir=Vector3(cos(j*2.537+k*PI),dice.randf_range(.1,1.32),sin(j*2.537+k*PI))
			split(pts[j],dir*dice.randf_range(.96,2.4),r*.46,2 if j>3 else 1)
	for j in 7:
		var v=Vector3(cos(j*.898),.0,sin(j*.898))
		branch(Vector3.UP*.34,v*r*2.3+Vector3.UP*.09,r*.57,r*.388)
		branch(v*r*2.3+Vector3.UP*.09,v*r*4.6-Vector3.UP*.155,r*.388,r*.088)
	return surface(bark)

func register_tree(p,kind,sz,rotation_y):
	var key=Vector3i(kind,floori(-p.z/21.),floori(p.x/28.))
	if not batches.has(key):batches[key]=[]
	var turn=Basis(Vector3.UP,rotation_y).scaled(Vector3.ONE*sz)
	batches[key].append(Transform3D(turn,p))
	var center=Vector2(p.x,p.z)
	var cell=Vector2i((center/3.).floor())
	if not stems.has(cell):stems[cell]=[]
	stems[cell].append(Vector3(p.x,p.z,.24+.43*sz))

func grove():
	var meshes=[]
	for i in 7:meshes.append(tree(i))
	for i in 2280:
		var d=dice.randf_range(-15.,175.)
		var x=dice.randf_range(-54.,54.)
		if absf(d-RIVER)<SPAN+.8:continue
		if absf(x-trail(d))<2.32 or (d>142. and absf(x)<12.):continue
		if Vector2(x-trail(MIDDLE),d-MIDDLE).length()<13.4:continue
		var sz=dice.randf_range(.66,1.47)
		register_tree(at(x,d),i%7,sz,dice.randf_range(-PI,PI))
	for i in 29:
		var angle=i*TAU/29.
		var p=at(trail(MIDDLE)+cos(angle)*13.8,MIDDLE+sin(angle)*13.8)
		if absf(p.x-trail(-p.z))>2.7:register_tree(p,i%3,1.11,angle)
	for key in batches:
		var list=batches[key]
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=meshes[key.x]
		m.instance_count=list.size()
		for j in list.size():m.set_instance_transform(j,list[j])
		var patch=MultiMeshInstance3D.new()
		add_child(patch)
		patch.multimesh=m
		patch.visibility_range_end=57.
		patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	batches.clear()

func walkable(p):
	if absf(p.z+RIVER)<SPAN and absf(p.x-CROSSING)>.77:return false
	if p.z>7. or p.z< -LENGTH+.83 or absf(p.x)>BORDER:return false
	if p.z< -154.55 and absf(p.x)<9.2:return false
	var cell=Vector2i((Vector2(p.x,p.z)/3.).floor())
	for x in range(cell.x-1,cell.x+2):
		for z in range(cell.y-1,cell.y+2):
			var key=Vector2i(x,z)
			if not stems.has(key):continue
			for c in stems[key]:
				if (c.x-p.x)**2+(c.y-p.z)**2<c.z*c.z:return false
	return true

func point(p,color,r,energy):
	var l=OmniLight3D.new()
	l.position=p
	l.light_color=color
	l.light_energy=energy
	l.omni_range=r
	add_child(l)
	return l

func node(p):
	var n=Node3D.new()
	add_child(n)
	n.position=p
	return n

func lamps(p):
	var yellow=material("ffa532",1.3)
	for j in [-1.,1.]:
		box(self,p+Vector3.UP*j*.221,Vector3(.302,.046,.289),ancient)
		for k in [-1.,1.]:
			box(self,p+Vector3(.112*j,0.,.11*k),Vector3(.023,.44,.023),ancient)
	box(self,p,Vector3(.223,.42,.222),yellow)
	point(p+Vector3.BACK*.09,LANTERN,5.63,2.32)

func inn():
	var base=Vector3(0.,0.,-155.22)
	var tile=textured(preload("res://Decor/Fuga_roof_slates_02_Diffuse.jpg"),null,Vector3(9,3,1))
	var wall=textured(preload("res://Decor/Fuga_clay_plaster_Diffuse.jpg"),null,Vector3(4,2,1))
	var oak=textured(preload("res://Decor/Fuga_dark_wooden_planks_Diffuse.jpg"))
	box(self,base+Vector3(0.,3.44,-4.43),Vector3(18.,7.,8.78),wall)
	var amber=material("ff9235",1.2)
	for x in range(-8,9,2):
		box(self,base+Vector3(x,3.54,.02),Vector3(.19,7.09,.29),plank)
	for y in [.16,3.23,3.52,6.51]:
		box(self,base+Vector3(0.,y,.05),Vector3(18.23,.23,.27),plank)
	for side in [-1.,1.]:
		box(self,base+Vector3(0.,7.53,-4.63+side*2.87),Vector3(20.,.39,7.39),tile).rotation.x=.528*side
		for floor_index in [0,1]:
			for k in [1,3,5,7]:
				if k==1 and not floor_index:continue
				var p=base+Vector3(side*k,1.72+3.3*floor_index,.18)
				box(self,p,Vector3(1.38,1.67,.17),ancient)
				if k==5 and side<0:continue
				for u in [-1.,1.]:
					for v in [-1.,1.]:
						box(self,p+Vector3(u*.29,v*.345,.091),Vector3(.499,.612,.046),amber)
				box(self,p+Vector3(0.,-.83,.089),Vector3(1.51,.112,.41),plank)
		for off in [1.,2.55]:
			box(self,base+Vector3(side*off,1.46,1.4 if off>2 else .21),Vector3(.21,3.13,.21),plank)
		lamps(base+Vector3(1.4*side,2.,.538))
	box(self,base+Vector3(0.,3.39,1.1),Vector3(5.98,.253,3.08),tile).rotation.x=.19
	for j in 3:
		box(self,base+Vector3(0.,.145-j*.068,1.25+j*.51),Vector3(5.72,.23,1.4),oak)
	box(self,base+Vector3(0.,1.45,.11),Vector3(1.927,2.81,.21),amber)
	doorway=node(base+Vector3(-.947,.0,.34))
	box(doorway,Vector3(.948,1.414,0.),Vector3(1.872,2.77,.16),oak)
	for y in [.57,2.17]:
		box(doorway,Vector3(.95,y,.116),Vector3(1.87,.14,.12),plank)
	ball(doorway,Vector3(1.65,1.33,.16),Vector3.ONE*.081,material("c38934",.41,.7))
	var mark=base+Vector3(0,2.927,.58)
	box(self,mark,Vector3(3.92,.449,.179),ancient)
	var signboard=Label3D.new()
	add_child(signboard)
	signboard.position=mark+Vector3.BACK*.118
	signboard.font=h.velvet.serif
	signboard.font_size=64
	signboard.pixel_size=.0043
	signboard.text="HANUL LUI PURCAR"
	signboard.modulate=Color("ffcc83")
	porch_light=point(base+Vector3(0.,1.25,.78),LANTERN,5.,.53)

func boundary():
	var tape=material("a42117",.17)
	var flint=material("b1d6df",.038)
	for j in 22:
		var d=6.+6.56*j
		if absf(d-MIDDLE)<10. or absf(d-RIVER)<SPAN+1.:continue
		var p=at(trail(d)+(1.82 if j%2 else -1.82),d)
		var post=node(p)
		post.rotation.z=dice.randf_range(-.16,.16)
		box(post,Vector3.UP*.85,Vector3(.117,1.87,.11),plank)
		for i in [-1,1]:box(post,Vector3.UP*(1.41+i*.092),Vector3(.146,.075,.132),tape)
		box(post,Vector3.UP*1.41,Vector3(.145,.118,.145),flint)
		var ribbon=box(post,Vector3(.133,1.198,.001),Vector3(.062,.51,.025),tape)
		ribbon.rotation.z=.503
		signs.append(ribbon)
	for j in 9:
		var d=MIDDLE+sin(j*TAU/9.)*5.6
		var x=trail(MIDDLE)+cos(j*TAU/9.)*5.6
		var cross_node=node(at(x,d))
		cross_node.rotation=Vector3(.083,j*.269-.88,dice.randf_range(-.39,.38))
		box(cross_node,Vector3.UP*.665,Vector3(.118,1.39,.104),ancient)
		box(cross_node,Vector3.UP*1.08,Vector3(.826,.137,.101),ancient)
		box(cross_node,Vector3.UP*.92,Vector3(.133,.216,.122),tape)
	for d in [37.,122.]:
		var p=at(trail(d)+1.85,d)
		box(self,p+Vector3.UP*1.1,Vector3(.164,2.39,.16),ancient)
		box(self,p+Vector3(-.32,2.24,0.),Vector3(.81,.133,.16),plank)
		lamps(p+Vector3(-.58,1.85,0.))
	for k in 72:
		var bead=ball(self,Vector3.ZERO,Vector3(.032,.024,.038),material("79eafa",1.2))
		bead.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beads.append(bead)

func hollows():
	mist=ShaderMaterial.new()
	mist.shader=preload("res://Han/Codru/negura.gdshader")
	mist.set_shader_parameter("flecks",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
	var quad=QuadMesh.new()
	quad.size=Vector2(22.,2.34)
	for j in 71:
		var d=-5.+2.29*j
		var p=at(trail(d)+dice.randf_range(-6.,6.),d)
		var drift=obj(self,quad,mist,p+Vector3.UP*.66)
		drift.rotation.y=dice.randf_range(-1.,1.)
		drift.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drift.visibility_range_end=34.
	var grass=material("574132")
	grass.cull_mode=BaseMaterial3D.CULL_DISABLED
	for j in 6300:
		var d=dice.randf_range(-5.,151.)
		var x=dice.randf_range(-23.,23.)
		if absf(d-RIVER)<SPAN:continue
		if absf(x-trail(d))<1.6 or absf(d-MIDDLE)<10.:continue
		var base=at(x,d)-Vector3.UP*.05
		for twig in 5:
			var dir=Vector3(cos(twig*1.256+d),0,sin(twig*1.256+d))
			var origin=base+dir*.06
			var right=dir.cross(Vector3.UP)*dice.randf_range(.008,.028)
			var n=twigs.size()
			twigs.append(origin-right)
			twigs.append(origin+right)
			twigs.append(origin+dir*dice.randf_range(.08,.27)+Vector3.UP*dice.randf_range(.18,.54))
			for k in 3:
				uvs.append(Vector2.ZERO)
				ns.append(Vector3.UP)
			ids.append_array(PackedInt32Array([n,n+1,n+2]))
	var brush=MeshInstance3D.new()
	add_child(brush)
	brush.mesh=surface(grass)
	brush.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func build_forest():
	dice.seed=1936
	plank=textured(preload("res://Decor/Fuga_rough_wood_Diffuse.jpg"))
	ancient=plank.duplicate()
	ancient.albedo_color=Color("79472e")
	bark=textured(preload("res://Decor/Fuga_bark_brown_02_Diffuse.jpg"),preload("res://Decor/Fuga_bark_brown_02_nor_gl.jpg"))
	bark.cull_mode=BaseMaterial3D.CULL_DISABLED
	var sky=Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("263949")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("7084a4")
	sky.ambient_light_energy=.25
	sky.fog_enabled=true
	sky.fog_light_color=Color("467087")
	sky.fog_light_energy=.35
	sky.fog_density=.064
	sky.fog_sky_affect=.76
	sky.fog_height=1.1
	sky.fog_height_density=.092
	cam.environment=sky
	moon=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-31.,32.,0.)
	moon.light_color=Color("6b9dc7")
	moon.light_energy=.24
	earth()
	grove()
	boundary()
	hollows()
	inn()
