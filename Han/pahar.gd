extends Node3D
# Local origin is the contact point on the table. Both rituals and chess use
# the same glass, in metres, with a separate moving meniscus and head.
var liquid=Node3D.new()
var head=Node3D.new()
var height:float
var base:float
var foot:float
var rim:float
var drink_height:float
var level=1.
var elapsed=0.
var cubes=[]
var velocity=[]
var beer_head=false
var detailed=false
var dew
var previous_position=Vector3.ZERO
var tilt=Vector2.ZERO

func finish(tint:Color,shine:float,emission:=0.):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=shine
	if emission>0.:
		mat.emission_enabled=true
		mat.emission=Color(tint.r,tint.g,tint.b)
		mat.emission_energy_multiplier=emission
	if tint.a<1.:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.render_priority=1
	return mat

func piece(parent_node,shape,surface,point):
	var part=MeshInstance3D.new()
	part.mesh=shape
	part.material_override=surface
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent_node.add_child(part)
	part.position=point
	return part

func column(parent_node,surface,lower,upper,y,length,steps=32):
	var shape=CylinderMesh.new()
	shape.bottom_radius=lower
	shape.top_radius=upper
	shape.height=length
	shape.radial_segments=steps
	shape.rings=1
	return piece(parent_node,shape,surface,Vector3.UP*(y+length*.5))

func ring(parent_node,surface,radius,y,width):
	var shape=TorusMesh.new()
	shape.inner_radius=radius-width
	shape.outer_radius=radius+width
	shape.rings=40
	shape.ring_segments=8
	return piece(parent_node,shape,surface,Vector3.UP*y)

func brew():
	var gradient=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.,.21,.62,1.])
	gradient.colors=PackedColorArray([Color("f7ad28"),Color("de8210"),Color("a44b08"),Color("682207")])
	var texture=GradientTexture2D.new()
	texture.gradient=gradient
	texture.fill_from=Vector2(.5,0.)
	texture.fill_to=Vector2(.5,1.)
	var amber=finish(Color("ffce91"),.22,.55)
	amber.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
	amber.albedo_texture=texture
	amber.emission_texture=texture
	return amber

func grip(surface):
	# A swept, rounded handle. Both ends enter the mug wall.
	var mesh_builder=SurfaceTool.new()
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var angle=lerpf(-1.65,1.65,i/24.)
		var center=Vector3(rim+.054*cos(angle),height*.52+.05*sin(angle),0)
		var normal=Vector3(cos(angle),sin(angle),0)
		for j in 12:
			var a=j*TAU/12.
			var n=normal*cos(a)+Vector3.BACK*sin(a)
			mesh_builder.set_normal(n)
			mesh_builder.add_vertex(center+n*.009)
			if not i:continue
			var k=(i-1)*12+j
			var next=(i-1)*12+(j+1)%12
			for index in [k,next,k+12,k+12,next,next+12]:mesh_builder.add_index(index)
	piece(self,mesh_builder.commit(),surface,Vector3.ZERO)

func _init(kind="gin"):
	var beer=kind=="beer"
	beer_head=beer
	set_process(false)
	name="Halba" if beer else "Shot"
	height=.164 if beer else .079
	foot=.055 if beer else .023
	rim=.054 if beer else .031
	base=.014 if beer else .012
	drink_height=height-base-(.018 if beer else .013)
	var ice=finish(Color("cfe9ff32"),.09,.24)
	var edge=finish(Color("d8f6ff96"),.14,.36)
	var gold=finish(Color("d99a45"),.24,.33)
	gold.metallic=.55
	column(self,ice,foot,rim,0.,height,16)
	column(self,edge,foot*.99,foot*.98,0.,base*.69,16)
	ring(self,edge,rim,height,.0021)
	ring(self,gold,rim,height-.008,.0009)
	ring(self,edge,foot,.003,.0024)
	ring(self,gold,foot,base,.0012)
	for i in 16:
		var a=TAU*i/16.
		var dir=Vector3(cos(a),0,sin(a))
		var stripe=column(self,ice,.0019,.00092,base,height*.58,6)
		stripe.position+=dir*lerpf(foot,rim,stripe.position.y/height)
		stripe.basis=Basis(Quaternion(Vector3.UP,(Vector3.UP*height+dir*(rim-foot)).normalized()))
	add_child(liquid)
	add_child(head)
	liquid.position.y=base
	var tint=Color("df760c") if beer else (Color("efa83e") if kind=="shot" else Color("da274d"))
	column(liquid,brew() if beer else finish(tint,.21,.6),foot-.003,rim-.004,0.,drink_height)
	column(head,finish(tint.lightened(.26),.12,.51),rim-.004,rim-.004,-.001,.002)
	if beer:
		grip(gold)
		var froth=finish(Color("fff0c8"),.63,.43)
		column(head,froth,.051,.052,0.,.016)
		var bubble=SphereMesh.new()
		bubble.radius=.009
		bubble.height=.018
		bubble.radial_segments=10
		bubble.rings=5
		for i in 26:
			var a=TAU*i/26.
			var point=Vector3(.044*cos(a),.014+.003*sin(6.*a),.044*sin(a))
			piece(head,bubble,froth,point).scale=Vector3(1.,.91+.35*sin(7.*a),1.)
	fill(1.)

func fill(amount:float):
	level=clampf(amount,0.,1.)
	liquid.visible=level>.01
	head.visible=liquid.visible
	liquid.scale.y=maxf(.01,level)
	head.position.y=base+drink_height*level
	var ratio=lerpf(foot,rim,level)/rim
	head.scale=Vector3(ratio,minf(1.,level*4.),ratio)

func animate_liquid(enabled):
	detailed=enabled
	if enabled and not dew:dew=preload("res://Han/roua.gd").drops(self,foot,rim,height)
	if dew:dew.visible=enabled
	set_process(enabled)
	if not enabled:
		head.rotation=Vector3.ZERO
		for cube in cubes:cube.hide()
		if beer_head:
			for j in range(2,head.get_child_count()):
				head.get_child(j).position.y=.014+.003*sin(6.*TAU*(j-2)/26.)
		return
	if beer_head:return
	for cube in cubes:cube.show()
	if cubes:return
	var mat=finish(Color("bbeaffb8"),.08,.38)
	mat.render_priority=2
	var ice=BoxMesh.new()
	ice.size=Vector3(.013,.012,.013)
	for i in 3:
		var a=i*TAU/3.
		var cube=piece(head,ice,mat,Vector3(.012*cos(a),.002,.012*sin(a)))
		cube.rotation=Vector3(.23,a,.16)
		cubes.append(cube)
		velocity.append(Vector2(-sin(a),cos(a))*.024)

func _process(delta):
	if not detailed:
		set_process(false)
		return
	if not is_visible_in_tree() or not head.visible:return
	var dt=minf(delta,.04)
	elapsed+=dt
	var speed=global_basis.inverse()*(global_position-previous_position)/maxf(.001,dt)
	previous_position=global_position
	var drift=Vector2(speed.x,speed.z).limit_length(.7)
	tilt=tilt.lerp(-drift*.21,1.-exp(-dt*7.))
	head.rotation=Vector3(tilt.y+.022*sin(elapsed*5.),0.,-tilt.x+.018*cos(elapsed*4.))
	if beer_head:
		for j in range(2,head.get_child_count()):
			var b=head.get_child(j)
			var phase=j*2.39+elapsed*4.7
			b.position.y=.014+.003*sin(phase)+.0015*cos(phase*2.2)
			b.scale.y=.96+.28*sin(phase*.82)
		head.get_child(1).scale.y=.91+.11*sin(elapsed*3.)
		return
	for i in cubes.size():
		var cube=cubes[i]
		var v=(velocity[i]+(Vector2(sin(elapsed*4.+i*2.),cos(elapsed*3.+i))*.077-drift*.67)*dt)*exp(-dt*1.14)
		var p=Vector2(cube.position.x,cube.position.z)+v*dt
		if p.length()>.016:
			if p.dot(v)>0.:v=v.bounce(p.normalized())*.73
			p=p.limit_length(.016)
		velocity[i]=v
		cube.position=Vector3(p.x,.002+.0018*sin(6.*elapsed+i),p.y)
		cube.rotate_y(dt*v.length()*18.)
		for j in i:
			var d=cube.position-cubes[j].position
			var normal=Vector2(d.x,d.z)
			var length=normal.length()
			if length>=.015 or length<.00001:continue
			normal/=length
			var diff=Vector3(normal.x,0,normal.y)*(.015-length)*.5
			cube.position+=diff
			cubes[j].position-=diff
			var hit=minf(0.,(velocity[i]-velocity[j]).dot(normal))*.84
			velocity[i]-=normal*hit
			velocity[j]+=normal*hit
