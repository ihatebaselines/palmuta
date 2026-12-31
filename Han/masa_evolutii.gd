extends Node3D
# A private render layer on the counter. This camera uses the main viewport
# like the chess board, without moving the player's camera or its tween.
const LAYER = 1 << 14
const CARD = Vector2(0.184,0.303)
const MIDDLE = Vector2(0.147,0.254)
const BACK = "res://Tarot/00-verso.png"
var camera = Camera3D.new()
var faces:Array[Node3D] = []
var borders:Array[StandardMaterial3D] = []
var prints:Array[SubViewport] = []
var seal = Node3D.new()
var candles:Array[OmniLight3D] = []
var ink_materials:Array[ShaderMaterial] = []
var hovered = -1
var elapsed = 0.0
var intensity = 1.0
# Camera motion may be zero. User-triggered demonstrations still play,
# using reduced effects and a stationary camera in that case.
var action_strength:float:
	get:return maxf(0.35,intensity)
var ritual=preload("res://Han/ritual.gd").new()
var preview=preload("res://Han/cesti_proba.gd").new()
var selection = -1
var coin_gold = surface(Color("e5a545"),0.3,0.68)
var brass = surface(Color("aa5a23"),0.35,0.62)
var paper = surface(Color("e5bf74"),0.78)
var wax = surface(Color("fdcd7b"),0.63)
var contact:StandardMaterial3D
var shadows:Array[MeshInstance3D] = []
var trail:Array[MeshInstance3D] = []
var pools:Array[StandardMaterial3D] = []

func setup(host,print_card:Callable,seal_texture:AtlasTexture):
	name = "MasaEvolutiilor"
	hide()
	host.add_child(self)
	position = host.TARGETS.Lada[0]
	camera.cull_mask = LAYER
	camera.near = 0.012
	camera.far = 4.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("160c09")
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("ffe4d1")
	camera.environment.ambient_light_energy = 0.42
	add_child(camera)
	var gradient = GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = [Color.BLACK,Color(0,0,0,0)]
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(0.5,0.5)
	gradient.fill_to = Vector2(1,0.5)
	contact = surface(Color(1,1,1,0.78))
	contact.albedo_texture = gradient
	contact.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	build_table()
	for n in 3:
		var dims = CARD if n<2 else MIDDLE
		var stock = Node3D.new()
		stock.name = ["Stanga","Dreapta","RangIII"][n]
		add_child(stock)
		faces.append(stock)
		var border = surface(Color("bc7d36"),0.4,0.3)
		borders.append(border)
		box(stock,Vector3(dims.x*0.913,0.0026,dims.y*0.89),Vector3(0,-0.0014,0.005),border)
		var view = SubViewport.new()
		view.disable_3d = true
		view.transparent_bg = true
		view.gui_disable_input = true
		view.size = Vector2i(624,1032) if n<2 else Vector2i(520,900)
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(view)
		prints.append(view)
		var ink = Control.new()
		ink.size = Vector2(view.size)*0.5
		ink.scale = Vector2(2,2)
		ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		view.add_child(ink)
		ink.draw.connect(print_card.bind(ink,n))
		var front = ShaderMaterial.new()
		front.shader = preload("res://Han/cerneala.gdshader")
		front.set_shader_parameter("picture",view.get_texture())
		ink_materials.append(front)
		plane(stock,dims,Vector3.ZERO,front)
		shadows.append(plane(self,dims*1.52,Vector3.ZERO,contact))
	# Raised wax and ribbon follow the tilted face.
	var seal_mat = surface(Color.WHITE)
	seal_mat.albedo_texture = seal_texture.atlas
	var uv = seal_texture.region.size/seal_texture.atlas.get_size()
	var offset = seal_texture.region.position/seal_texture.atlas.get_size()
	seal_mat.uv1_scale = Vector3(uv.x,uv.y,1.0)
	seal_mat.uv1_offset = Vector3(offset.x,offset.y,0.0)
	seal_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	seal_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	faces[0].add_child(seal)
	disc(seal,0.018,0.004,Vector3(0,0.002,-0.011),surface(Color("900e05"),0.23))
	plane(seal,Vector2(0.046,0.068),Vector3(0,0.0042,0),seal_mat)
	for s in [-1,1]:
		var magic = ShaderMaterial.new()
		magic.shader = preload("res://Han/filigran.gdshader")
		trail.append(plane(self,Vector2(0.112,0.062),Vector3(s*0.10,0.002,-0.032),magic))
	ritual.setup(self)
	preview.setup(self,host)

func surface(color:Color,rough=0.58,metal=0.0):
	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	material.metallic = metal
	return material

func part(parent:Node3D,geometry:Mesh,at:Vector3,material:Material):
	var node = MeshInstance3D.new()
	node.mesh = geometry
	node.material_override = material
	node.layers = LAYER
	parent.add_child(node)
	node.position = at
	return node

func plane(parent:Node3D,dims:Vector2,at:Vector3,material:Material):
	var mesh = PlaneMesh.new()
	mesh.size = dims
	return part(parent,mesh,at,material)

func box(parent:Node3D,dims:Vector3,at:Vector3,material:Material):
	var mesh = BoxMesh.new()
	mesh.size = dims
	return part(parent,mesh,at,material)

func disc(parent:Node3D,radius:float,height:float,at:Vector3,material:Material):
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 36
	mesh.rings = 1
	return part(parent,mesh,at,material)

func ring(radius:float,width:float,at:Vector3,material:Material):
	var mesh = TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius+width
	mesh.ring_segments = 8
	mesh.rings = 48
	return part(self,mesh,at,material)

func lamp(at:Vector3,color:Color,power:float,radius:float):
	var light = OmniLight3D.new()
	light.layers = LAYER
	light.light_cull_mask = LAYER
	light.light_color = color
	light.light_energy = power*0.38
	light.omni_range = radius
	light.light_specular = 0.25
	add_child(light)
	light.position = at
	return light

func candle(at:Vector3,height:float):
	var pool = contact.duplicate()
	pool.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pool.albedo_texture = contact.albedo_texture.duplicate()
	pool.albedo_texture.gradient = Gradient.new()
	pool.albedo_texture.gradient.colors = [Color.WHITE,Color(1,1,1,0)]
	pools.append(pool)
	plane(self,Vector2(0.39,0.39),at+Vector3.UP*0.00055,pool)
	plane(self,Vector2(0.135,0.135),at+Vector3.UP*0.001,contact)
	disc(self,0.047,0.007,at+Vector3.UP*0.004,brass)
	ring(0.045,0.003,at+Vector3.UP*0.009,coin_gold)
	ring(0.029,0.004,at+Vector3.UP*0.009,brass)
	disc(self,0.023,height,at+Vector3.UP*(0.01+height*0.5),wax)
	var top = at+Vector3.UP*(height+0.01)
	ring(0.020,0.0033,top,wax)
	for j in 9:
		var dir = Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
		var bead = SphereMesh.new()
		bead.radius = 0.0034
		bead.height = 0.0068
		bead.radial_segments = 8
		bead.rings = 5
		var length = height*(0.22+0.19*sin(j*4.4))
		part(self,bead,top+dir*0.022-Vector3.UP*length,wax).scale.y = length/0.003+1.0
	disc(self,0.0016,0.01,top+Vector3.UP*0.003,brass)
	var fire = ShaderMaterial.new()
	fire.shader = preload("res://Han/flacara.gdshader")
	var flame = QuadMesh.new()
	flame.size = Vector2(0.066,0.079)
	part(self,flame,top+Vector3.UP*0.038,fire)
	candles.append(lamp(top+Vector3.UP*0.03,Color("ffb455"),0.17,0.43))

func build_table():
	var wood = surface(Color("cba285"),0.64)
	wood.albedo_texture = load("res://Decor/Hanul-lui-Purcar_wood_table_worn_Diffuse.jpg")
	wood.normal_enabled = true
	wood.normal_texture = load("res://Decor/Hanul-lui-Purcar_wood_table_worn_nor_gl.jpg")
	wood.uv1_scale = Vector3(1.7,1,1)
	box(self,Vector3(1.85,0.075,1.14),Vector3(0,-0.041,0),wood)
	# Only the embroidered cloth UVs, no baked candle, deck or coins.
	var cloth = surface(Color(1.05,1.5,1.55),0.95)
	cloth.albedo_texture = load("res://Tarot/Evolutii/masa.png")
	cloth.uv1_offset = Vector3(0.135,0,0)
	cloth.uv1_scale = Vector3(0.715,1,1)
	box(self,Vector3(0.661,0.003,0.49),Vector3(0,-0.0015,-0.034),cloth)
	for side in [-1,1]:
		for i in 2:
			box(self,Vector3(0.001,0.0007,0.48),Vector3(side*(0.317+i*0.007),0.0003,-0.034),brass)
	# Foil inlay around the central card and the raised edges of the runner.
	for r in [0.115,0.121]:
		ring(r,0.00055,Vector3(0,0,-0.035),coin_gold)
	for j in 24:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,TAU*j/24.0)
		if absf(ray.x)<0.6:continue
		var point = ray*0.131+Vector3(0,0.00035,-0.035)
		box(self,Vector3(0.013 if j%2 else 0.006,0.00045,0.0008),point,coin_gold).rotation.y = TAU*j/24.0
	var key = lamp(Vector3(-0.25,0.49,0.10),Color("ffdeb8"),0.67,1.28)
	key.shadow_enabled = true
	key.shadow_bias = 0.025
	key.shadow_normal_bias = 0.5
	lamp(Vector3(0.37,0.32,-0.24),Color("a7cfff"),0.42,1.18)
	candle(Vector3(-0.36,0,-0.093),0.067)
	candle(Vector3(0.364,0,-0.135),0.05)
	var back = surface(Color.WHITE)
	back.albedo_texture = load(BACK)
	var deck = Node3D.new()
	add_child(deck)
	deck.position = Vector3(0.368,0,0.107)
	deck.rotation.y = -0.29
	plane(deck,Vector2(0.23,0.30),Vector3(0.012,0.0008,0.011),contact)
	box(deck,Vector3(0.115,0.029,0.17),Vector3.UP*0.013,paper)
	for j in 5:
		var at = Vector3(0,0.028+j*0.002,0)
		var angle = 0.023*j*j
		box(deck,Vector3(0.114,0.0017,0.169),at,paper).rotation.y = angle
		plane(deck,Vector2(0.115,0.17),at+Vector3.UP*0.001,back).rotation.y = angle
	var cup = preload("res://Han/pahar.gd").new("shot")
	add_child(cup)
	cup.position = Vector3(-0.335,0,0.045)
	cup.fill(0.65)
	plane(self,Vector2(0.124,0.134),cup.position+Vector3(0.006,0.001,0.012),contact)
	for child in cup.find_children("*","MeshInstance3D",true,false):child.layers = LAYER
	for pile in [Vector3(-0.314,5,0.121),Vector3(-0.277,2,0.149),Vector3(-0.24,1,0.152),Vector3(0.35,4,-0.058),Vector3(0.334,1,-0.019)]:
		for j in int(pile.y):
			var at = Vector3(pile.x+sin(2.0*j)*0.002,0.002+j*0.0036,pile.z)
			disc(self,0.016,0.0036,at,coin_gold)
			ring(0.014,0.0009,at+Vector3.UP*0.002,brass)
			if j==int(pile.y)-1:
				for k in 3:
					box(self,Vector3(0.017,0.001,0.002),at+Vector3.UP*0.0024,brass).rotation.y = k*PI/3.0

func deal(motion:float):
	intensity = motion
	selection = -1
	hovered = -1
	seal.hide()
	for v in prints:
		v.get_child(0).queue_redraw()
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
	
	for i in 2:
		trail[i].material_override.set_shader_parameter("motion",motion)
		trail[i].material_override.set_shader_parameter("side",float(2*i-1))
	tick(0.0,get_viewport().get_mouse_position())

func enter():
	elapsed = 0.0
	show()
	camera.make_current()

func mark(path:int):
	selection = path-1
	seal.hide()

func clear_effects():
	if ritual.active:ritual.finish()
	if preview.active:preview.finish()

func hit(pixel:Vector2):
	var origin = camera.project_ray_origin(pixel)
	var direction = camera.project_ray_normal(pixel)
	var distance = INF
	var index = -1
	for n in 2:
		var card = faces[n]
		var point = Plane(card.global_basis.y,card.global_position).intersects_ray(origin,direction)
		if point!=null:
			var p = card.to_local(point)
			if abs(p.x)<CARD.x*0.49 and abs(p.z)<CARD.y*0.49 and origin.distance_squared_to(point)<distance:
				distance = origin.distance_squared_to(point)
				index = n
	return index

func tick(delta:float,pointer:Vector2):
	elapsed += delta
	var t = elapsed*intensity
	var screen = get_viewport().get_visible_rect().size
	var aspect = screen.x/maxf(1,screen.y)
	var pan = (pointer/screen-Vector2(0.5,0.5)).clamp(Vector2(-0.5,-0.5),Vector2(0.5,0.5))
	var enter_weight = intensity*(1.0-smoothstep(0.0,0.82,elapsed))
	var eye = Vector3(0,0.596,0.288)+Vector3(-0.115,-0.185,0.251)*enter_weight
	eye += Vector3(pan.x*0.04,0.003*sin(t*1.7),pan.y*0.035)*intensity
	camera.fov = rad_to_deg(2.0*atan(tan(deg_to_rad(18.9))*maxf(1.0,1.7778/aspect)))
	camera.position = camera.position.lerp(eye,1-exp(-delta*7.0)) if delta>0.0 else eye
	camera.look_at(global_position+Vector3(0,0,-0.012),Vector3.UP)
	for i in candles.size():
		candles[i].light_energy = 0.034+intensity*(0.004*sin(t*13+i)+0.002*cos(t*19+i))
		pools[i].albedo_color = Color(1.0,0.49,0.13,candles[i].light_energy*6.5)
	if ritual.active:
		hovered=-1
		ritual.step(delta)
		return
	if preview.active:
		hovered=preview.hit(pointer)
		if preview.elapsed<preview.Magic.DURATION:preview.step(delta)
		return
	hovered = hit(pointer)
	for i in 3:
		var s = -1.0 if i==0 else 1.0 if i==1 else 0.0
		var active = i==selection
		var hot = hovered==i
		var lift = (0.024 if active else 0.013 if hot else 0.0)
		var fly = enter_weight*enter_weight
		var goal = Vector3(s*(0.206-fly*0.13),0.006+lift+fly*(0.085-0.017*i),-0.026)
		var ease = 1.0-exp(-delta*16.0) if delta>0.0 and intensity>0.0 else 1.0
		var f = faces[i]
		f.position = f.position.lerp(goal,ease)
		var tilt = Vector3(0.105 if active else 0.055 if hot else 0.0,-s*(0.075+fly*0.24),s*lift*2.4)
		f.rotation = f.rotation.lerp(tilt*intensity,ease)
		borders[i].emission_enabled = active or hot
		if active or hot:borders[i].emission = Color("ffb747") if active else Color("ad6633")
		shadows[i].position = Vector3(f.position.x+0.009,0.0007,f.position.z+0.005)
		ink_materials[i].set_shader_parameter("highlight",1.0 if active else 0.55 if hot else 0.0)
		ink_materials[i].set_shader_parameter("shade",0.82 if selection>=0 and i<2 and not active and not hot else 1.0)
		ink_materials[i].set_shader_parameter("clock",t)
		if i<2:trail[i].material_override.set_shader_parameter("strength",1.35 if active else 0.8 if hot or selection<0 else 0.3)
