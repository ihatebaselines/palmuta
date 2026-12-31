extends Node3D
# Keep the beams and point lights in separate budgets. The inn is made of
# large joined meshes, so many overlapping omni lights can displace a wick.
const CONTACT=preload("res://Han/contact.gdshader")
const HALO=preload("res://Han/aureola.gdshader")
var h
var quality=1
var contact
var furniture_shadows
var halo_material=ShaderMaterial.new()
var sources=[]
var flicker=[]
var wicks=[]
var shadow_weights={}
var strongest={}
var blending=false
var hearth
var fire_spill
var stair_beam
var table_wick
var env
var refresh_in=0.
var last_motion=-1
var glow=0.
var marker=Vector3.INF

func setup(game):
	h=game
	h.add_child(self)
	name="Lumini"
	env=h.get_node("Sala/Lume").environment
	table_wick=h.get_node("Sala/Lumanare")
	env.ambient_light_color=Color("b6caef")
	var sky_material=ShaderMaterial.new()
	sky_material.shader=preload("res://Han/curte.gdshader")
	env.sky=Sky.new()
	env.sky.sky_material=sky_material
	env.background_mode=Environment.BG_SKY
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	hearth=h.get_node("Sala/Foc")
	hearth.position=Vector3(-2.97,.71,-1.89)
	hearth.light_color=Color("ff8637")
	hearth.omni_range=3.64
	# A diffuse bounce below each chandelier; the downward beam casts the shadow.
	var fill=h.get_node("Sala/Opait")
	fill.shadow_enabled=false
	fill.light_energy=.45
	fill.omni_range=3.6
	tint("Sala/Luna","77adf2",.57)
	tint("Sala/Geam","7cb4ff",.71)
	tint("Sala/Salon","ffb967",.59)
	tint("Sala/Salon2","ffae55",.39)
	tint("Sala/Tejghea","ffb764",1.17)
	tint("Priviri","ffb765",.37)
	tint("Taraf/Fitil3","ffae54",.32)
	tint("ScaraSus","ffac5c",1.69)
	# Limit side spill onto the felt. A ninth point light on the same
	# object can push the interactive candle out of the GL light list.
	h.get_node("Priviri").omni_range=2.32
	h.get_node("Lampi/Opait4").omni_range=3.14
	h.get_node("Lampi/Opait13").omni_range=2.41
	h.get_node("Lampi/Opait12").omni_range=2.08
	for i in [3,4,12,13,14,16,36,37,38,39]:
		h.get_node("Lampi/Opait"+str(i)).light_energy*=.39
	for i in [21,28,33]:h.get_node("Lampi/Opait"+str(i)).light_energy=.43
	for i in 8:
		var fixture=h.get_node("Lampi/Opait"+str([18,20,23,25,27,30,32,35][i]))
		fixture.light_energy=.71
		fixture.omni_range=3.55
	for id in ["Felinar","Felinar2","Chiuveta","Celula","Lacomie","Avaritie"]:
		var point=h.get_node(id)
		register_shadow(point,2 if id in ["Felinar","Felinar2"] else 1,3.8)
	beam(Vector3(-.74,2.52,.71),Vector3(.02,.68,.04),"ffdba8",1.58,4.35,41.,1,6.1)
	beam(Vector3(.5,3.54,-1.36),Vector3(-.16,1.16,-2.61),"ffbf70",2.63,4.3,52.,2,4.8)
	for s in [-1,1]:
		beam(Vector3(2.91*s,2.55,.18),Vector3(3.21*s,.58,.59),"ffb967",2.16,4.63,46.,1,4.55)
		# Grazing moonlight through each high window and the stair balusters.
		beam(Vector3(9.58*s,4.99,.23),Vector3(6.72*s,.09,1.34),"89bcff",8.65,8.9,27.,1,5.5)
	beam(Vector3(5.89,2.54,.18),Vector3(5.44,.21,.08),"ffc073",2.1,4.53,54.,2,4.3)
	fire_spill=beam(Vector3(-3.01,.70,-1.74),Vector3(-3.92,.1,.76),"ff812e",1.32,4.66,65.,1,4.8,false)
	stair_beam=beam(Vector3(-6.48,.13,2.44),Vector3(-8.95,-2.87,2.44),"82c4ff",2.,5.42,32.,1,4.4)
	for i in 8:
		var x=-10.5+3.*i
		beam(Vector3(x,5.93,-6.26),Vector3(x,3.7,-7.43),"ffc579",2.72,4.18,49.,1,3.55)
		var side=1. if i%2==0 else -1.
		beam(Vector3(x-.95*side,5.77,-9.41),Vector3(x+.26*side,3.92,-11.33),"ffd293",1.97,5.1,51.,1,4.1)
	for z in [7.109,10.7,14.365]:
		for x in [-16.106,-8.546,-.986]:
			beam(Vector3(x,-1.54,z-.49),Vector3(x-1.42,-3.18,z-.94),"ffad54",1.96,4.53,58.,1,4.37)
	beam(Vector3(.0,2.31,6.79),Vector3(-.84,.93,6.12),"ffd495",.58,2.88,44.,1,3.3)
	beam(Vector3(-3.23,5.05,6.06),Vector3(-.27,.45,5.64),"84baff",3.78,7.,38.,1,5.65)
	h.leisure.piano.light.light_energy=.52
	# Flame position, light and halo share visibility via the existing wick.
	for k in h.leisure.wicks:
		var wick=h.leisure.wicks[k]
		var lamp=wick[3]
		var main=k=="Fitil0"
		lamp.position=h.TARGETS[k][0]+Vector3.UP*.12
		lamp.omni_range=1.48 if main else 1.24
		lamp.omni_attenuation=.81
		lamp.light_specular=.54
		lamp.light_color=Color("ffaf5e")
		wicks.append([lamp,.45 if main else .48,lamp.position.x*8.+lamp.position.z*1.6])
		if main:shadow(lamp,2,2.46)
	make_halos()
	make_contact()
	make_furniture_shadows()
	set_quality(quality)

func tint(path,col,power):
	var lamp=h.get_node(path)
	lamp.light_color=Color(col)
	lamp.light_energy=power

func shadow(lamp,minimum,reach):
	lamp.shadow_bias=.102
	lamp.shadow_normal_bias=1.28
	lamp.shadow_blur=1.19
	lamp.shadow_opacity=.88
	register_shadow(lamp,minimum,reach)

func register_shadow(lamp,minimum,reach):
	# A shadow-enabled light outside its shadow fade can cost a base pass on
	# merged surfaces in GL. Fade it here and retire the actual shadow map.
	lamp.shadow_enabled=false
	lamp.distance_fade_enabled=false
	sources.append([lamp,minimum,reach])
	shadow_weights[lamp]=0.

func beam(pos,aim,col,power,reach,cone,tier,shadow_reach,dance=true):
	var lamp=SpotLight3D.new()
	add_child(lamp)
	lamp.position=pos
	lamp.look_at(aim)
	lamp.light_color=Color(col)
	lamp.light_energy=power
	lamp.light_specular=.52
	lamp.spot_range=reach
	lamp.spot_angle=cone
	lamp.spot_attenuation=.87
	lamp.spot_angle_attenuation=1.36
	shadow(lamp,tier,shadow_reach)
	if dance and col.begins_with("ff"):flicker.append([lamp,power,pos.x*2.7+pos.z*1.23])
	return lamp

func set_quality(index):
	quality=index
	if contact:contact.visible=quality>0
	if furniture_shadows:furniture_shadows.visible=quality>0
	for p in sources:
		if quality<p[1]:
			p[0].shadow_enabled=false
			shadow_weights[p[0]]=0.
	strongest.clear()
	marker=Vector3.INF

func rank_lights(eye):
	var order=[]
	strongest.clear()
	blending=true
	for p in sources:
		var lamp=p[0]
		var point=lamp.global_position
		var distance=eye.distance_to(point)
		if lamp is SpotLight3D:
			var active=distance<lamp.spot_range+6.
			if point.y>5.3:
				active=active and eye.y>1.82
				if point.z< -8.:active=active and eye.z< -5.4 and absf(eye.x-point.x)<3.15
			elif point.y<-.5:active=active and eye.y<1.
			elif eye.z< -8.7 or eye.y< -1.1:active=active and lamp==stair_beam
			if lamp.visible!=active:lamp.visible=active
		if quality<p[1] or not lamp.visible:continue
		var reach=p[2]
		var weight=1.-smoothstep(reach*.74,reach+.71,distance)
		if weight<=0.:continue
		# Hysteresis keeps two adjacent pools from alternating on every step.
		var score=distance/reach-(.16 if lamp.shadow_enabled else 0.)
		if lamp==table_wick:score-=.44
		order.append([score,lamp,weight])
	order.sort_custom(func(a,b):return a[0]<b[0])
	for j in mini(order.size(),3 if quality==1 else 5):
		strongest[order[j][1]]=order[j][2]

func fade_shadows(dt,cut):
	if not blending:return
	blending=false
	for entry in sources:
		var lamp=entry[0]
		var next=strongest.get(lamp,0.)
		var old=shadow_weights[lamp]
		if old==next:continue
		var weight=next if cut else move_toward(old,next,dt*4.3)
		if weight!=next:blending=true
		shadow_weights[lamp]=weight
		if lamp.shadow_enabled!=(weight>0.):lamp.shadow_enabled=weight>0.
		lamp.shadow_opacity=.93*weight

func make_contact():
	contact=MeshInstance3D.new()
	contact.mesh=QuadMesh.new()
	contact.mesh.size=Vector2(2.,2.)
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.ignore_occlusion_culling=true
	contact.extra_cull_margin=128.
	# Opaque world is ready. Shades precede glass, additive flames and the HUD.
	var shade=ShaderMaterial.new()
	shade.shader=CONTACT
	shade.render_priority=-110
	contact.material_override=shade
	contact.layers=1<<17
	add_child(contact)

# A single batch of soft shadows anchors the furniture even with the
# ceiling lights behind the camera. All of these pieces sit on fixed rugs.
func make_furniture_shadows():
	var positions=[Vector4(0.,.198,2.25,2.38)]
	for p in h.details.TABLES:positions.append(Vector4(p.x,p.z,1.96,2.73))
	for key in ["Taburet0","Taburet1","Taburet2","Taburet3","Scaun"]:
		var p=h.TARGETS[key][0]
		positions.append(Vector4(p.x,p.z,.86,.86))
	var radial=GradientTexture2D.new()
	radial.width=64
	radial.height=64
	radial.fill=GradientTexture2D.FILL_RADIAL
	radial.fill_from=Vector2(.5,.5)
	radial.fill_to=Vector2(.5,0.)
	radial.gradient=Gradient.new()
	radial.gradient.offsets=PackedFloat32Array([0.,.42,1.])
	radial.gradient.colors=PackedColorArray([Color(.025,.01,.015,.69),Color(.025,.01,.015,.48),Color(.025,.01,.015,0.)])
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=radial
	mat.render_priority=-90
	var batch=MultiMesh.new()
	batch.mesh=PlaneMesh.new()
	batch.mesh.size=Vector2.ONE
	batch.mesh.material=mat
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.instance_count=positions.size()
	for i in positions.size():
		var p=positions[i]
		var span=Vector3(p.z,1.,p.w)
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(span),Vector3(p.x,.014,p.y)))
	furniture_shadows=MultiMeshInstance3D.new()
	furniture_shadows.multimesh=batch
	furniture_shadows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(furniture_shadows)

func make_halos():
	halo_material.shader=HALO
	var quad=QuadMesh.new()
	quad.material=halo_material
	var lamps=[]
	for i in 8:
		var x=-10.5+i*3.
		lamps.append(Vector4(x,6.15,-6.26,1.47))
		if i%3:lamps.append(Vector4(x+1.147*(1 if i%2 else -1),6.02,-9.033,1.2))
	for z in [7.109,10.7,14.365]:
		for x in [-16.106,-8.546,-.986]:lamps.append(Vector4(x,-1.615,z-.311,1.31))
	for s in [-1,1]:
		lamps.append(Vector4(1.817*s,2.025,-2.374,1.15))
		for x in [2.912,5.857]:lamps.append(Vector4(x*s,3.315,-1.77,1.4))
		for q in [-1,1]:lamps.append(Vector4(s*7.85+q,1.312,(.34 if s<0 else 1.38)-.045,1.05))
	for group in 3:
		var mm=h.details.get_node("Fitile"+str(group)).multimesh
		for i in mm.instance_count:
			var id="Fitil0" if group==1 and i==0 else "Fitil%d_%d"%[group,i]
			if id in h.leisure.wicks:continue
			var p=mm.get_instance_transform(i).origin
			lamps.append(Vector4(p.x,p.y,p.z,.51))
	var batch=MultiMeshInstance3D.new()
	add_child(batch)
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halos=MultiMesh.new()
	halos.transform_format=MultiMesh.TRANSFORM_3D
	halos.mesh=quad
	halos.instance_count=lamps.size()
	for i in lamps.size():
		var p=lamps[i]
		halos.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*p.w),Vector3(p.x,p.y,p.z)))
	batch.multimesh=halos
	for w in wicks:
		var veil=MeshInstance3D.new()
		w[0].add_child(veil)
		veil.mesh=quad
		veil.position.y=-.058
		veil.scale=Vector3.ONE*.43
		veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func tick(dt,below,stair):
	var eye=h.cam.global_position
	var indoor=h.cam.environment==null and h.cam.current
	if visible!=indoor:
		visible=indoor
		marker=Vector3.INF
	var distance=eye.distance_squared_to(marker)
	refresh_in-=dt
	if distance>.0144 or refresh_in<=0.:
		refresh_in=.22
		marker=eye
		for light in h.nearby:
			var radius=light.omni_range+3.
			var active=absf(eye.y-light.position.y)<3.26 and eye.distance_squared_to(light.position)<radius*radius
			if light.visible!=active:light.visible=active
		if indoor:rank_lights(eye)
	if not indoor:return
	if last_motion!=h.motion:
		last_motion=h.motion
		glow=[1.,.33,0.][h.motion]
		halo_material.set_shader_parameter("motion",glow)
	fade_shadows(dt,distance>3.)
	var ambient=lerpf(lerpf(.147,.184,smoothstep(.03,3.4,h.player.position.y)),.091,below)
	env.ambient_light_energy=lerpf(env.ambient_light_energy,ambient,1.-exp(-5.*dt))
	var t=h.t
	var pulse=glow*(.091*sin(t*12.69)+.075*sin(t*7.2)+.052*cos(t*19.7))
	hearth.light_energy=2.48*(1.+pulse)
	for f in flicker:
		if not f[0].visible or eye.distance_squared_to(f[0].position)>95.:continue
		f[0].light_energy=f[1]*(1.+glow*(.037*sin(6.87*t+f[2])+.026*sin(14.55*t+f[2]*2.)))
	fire_spill.light_energy=1.32*(1.+pulse)
	stair_beam.light_energy=stair*2.35
	for w in wicks:
		if w[0].visible and eye.distance_squared_to(w[0].position)<60.:
			w[0].light_energy=w[1]*(1.+glow*(.113*sin(9.1*t+w[2])+.073*sin(15.3*t-w[2])))
