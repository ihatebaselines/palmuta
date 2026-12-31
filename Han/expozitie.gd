extends RefCounted

# A preview never changes ownership or consumes a draw from the duel's RNG.
const MOTIFS=["plum","cherry","ice","berry","lime","comet","spiral","rose","spark","sun","lemon","snow","lime","rose","berry","spiral","cherry","moon","honey","flower","comet","oak","river"]
var seen={}
var h
var bottle
var id=-1
var info
var rig
var scenes={}
var player
var film=[]
var props=[]
var slosh
var base_scale
var layers
var elapsed=4.
var clock=0.
var drag=false
var angles=Vector2.ZERO
var zoom=1.
var sway=0.

func open(game,n,copy=null):
	h=game
	id=n
	bottle=copy if copy else h.bottle_at(n)
	base_scale=bottle.scale
	layers=bottle.layers
	clock=0.
	var enhanced=h.lighting.quality>0 and h.motion!=2
	info=Label.new()
	info.mouse_filter=Control.MOUSE_FILTER_IGNORE
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	info.set_anchors_preset(Control.PRESET_TOP_LEFT)
	info.add_theme_font_size_override("font_size",15)
	info.add_theme_color_override("font_color",Color("ffe7bc"))
	info.add_theme_constant_override("outline_size",5)
	info.add_theme_color_override("font_outline_color",Color("1a0e07"))
	info.text=h.binds.local("Trage pentru rotire   ·   Rotiță pentru zoom","Drag to turn   ·   Scroll to zoom")
	if enhanced:info.text+=h.binds.local("   ·   R  Reia","   ·   R  Replay")
	h.hud.add_child(info)
	info.z_index=30
	if h.lighting.quality>=2 and h.motion==0:
		slosh=preload("res://Han/menisc.gd").new()
		slosh.attach(bottle,id,Color(h.BREWS[id]))
	if enhanced and not seen.has(n):
		seen[n]=true
		play()

func finish():
	elapsed=4.
	bottle.layers=layers
	if slosh:slosh.show()
	if rig:
		rig.hide()
		rig.queue_free()
	rig=null
	player=null
	film.clear()
	props.clear()

func close():
	finish()
	if slosh:slosh.queue_free()
	slosh=null
	info.hide()
	info.queue_free()
	bottle.scale=base_scale
	bottle.rotation=Vector3.ZERO
	angles=Vector2.ZERO
	zoom=1.
	drag=false
	sway=0.
	id=-1

func handle(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_R and h.lighting.quality>0 and h.motion!=2:
			play()
			return true
		if e.keycode==KEY_ESCAPE and (drag or zoom!=1. or angles!=Vector2.ZERO):
			drag=false
			zoom=1.
			angles=Vector2.ZERO
			return true
	if e is InputEventMouseMotion and drag:
		angles.x+=e.relative.x*.011
		angles.y=clampf(angles.y+e.relative.y*.008,-1.23,1.23)
		sway=clampf(sway+e.relative.x*.034,-1.,1.)
		return true
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT and drag and not e.pressed:
			drag=false
			return true
		var point=e.position/h.get_viewport().get_visible_rect().size
		if e.pressed and Rect2(.012,.115,.445,.69).has_point(point):
			if e.button_index==MOUSE_BUTTON_LEFT:
				drag=true
				return true
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				zoom=clampf(zoom+(.1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.1),.7,1.4)
				return true
	return false

func play():
	finish()
	elapsed=0.
	rig=Node3D.new()
	rig.name="Dezvaluire"
	bottle.add_child(rig)
	var file="res://Recuzita/Dezvaluiri.glb" if id>=23 else "res://Recuzita/Medalioane.glb"
	if not scenes.has(file):
		scenes.clear()
		scenes[file]=load(file)
	var library=scenes[file].instantiate()
	rig.add_child(library)
	player=library.get_node("AnimationPlayer")
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Ritual")
	player.advance(0)
	if id<23:
		var bounds=bottle.mesh.get_aabb()
		library.scale=Vector3.ONE*bounds.size.y
		library.position=bounds.get_center()+Vector3(0,bounds.size.y*.05,bounds.size.z*.39)
		for group in library.get_children():
			if group is not Node3D:continue
			group.visible=group.name=="Semn"+str(id)
			if not group.visible:continue
			var coin=group.get_child(0)
			coin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for j in coin.mesh.get_surface_count():
				var enamel=ShaderMaterial.new()
				enamel.shader=preload("res://Han/medalion.gdshader")
				enamel.set_shader_parameter("pigment",coin.mesh.surface_get_material(j).albedo_color)
				coin.set_surface_override_material(j,enamel)
	else:
		bottle.layers=0
		if slosh:slosh.hide()
		var materials={}
		for j in bottle.mesh.get_surface_count():
			var m=bottle.mesh.surface_get_material(j)
			materials[m.resource_name]=m
		for group in library.get_children():
			if group is not Node3D:continue
			group.visible=group.name=="Anim"+str(id)
			if not group.visible:continue
			for ob in group.get_children():
				ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				for j in ob.mesh.get_surface_count():
					var mat=ob.mesh.surface_get_material(j)
					var m=materials.get(mat.resource_name,mat)
					if m.albedo_texture and m.albedo_texture.get_width()==1536 and id in [24,25,27,28,29]:
						var fx=ShaderMaterial.new()
						fx.shader=preload("res://Han/gravura.gdshader")
						fx.set_shader_parameter("bottle",id)
						fx.set_shader_parameter("rough",m.roughness)
						fx.set_shader_parameter("metal",m.metallic)
						fx.set_shader_parameter("ink",m.albedo_texture)
						film.append(fx)
						m=fx
					elif (id==25 and "Corn" in ob.name) or (id==23 and "Ceara" in ob.name):
						m=m.duplicate()
						m.emission_enabled=true
						m.emission=Color("ff5218")
						film.append(m)
					ob.set_surface_override_material(j,m)
	if (id<23 or id==29) and h.motion==0:decorate()
	h.cue("Sticle/%02d"%id,-7.)
	if id==30:h.cue("cheie",-14.,.87)

func decorate():
	var motif=MOTIFS[id] if id<23 else "sakura"
	var color=Color(h.BREWS[id])
	var count=16 if h.lighting.quality>=2 else 9
	var shape=SphereMesh.new()
	shape.rings=5
	shape.radial_segments=10
	var material=StandardMaterial3D.new()
	material.albedo_color=color.lightened(.12)
	material.emission_enabled=true
	material.emission=color.lightened(.2)
	material.emission_energy_multiplier=.58
	material.roughness=.24
	var mesh:Mesh=shape
	if motif in ["ice","snow"]:mesh=BoxMesh.new()
	if motif in ["lime","lemon","honey","sun"]:
		var disk=CylinderMesh.new()
		disk.radial_segments=6 if motif=="honey" else 16
		disk.top_radius=.5
		disk.bottom_radius=.5
		disk.height=.2
		mesh=disk
	for i in count:
		var obj=MeshInstance3D.new()
		obj.mesh=mesh
		obj.material_override=material
		if motif=="sakura":
			var pink=material.duplicate()
			pink.albedo_color=Color("e35472").lerp(Color("fff0eb"),(i%5)*.24)
			pink.emission=Color("fa6686")
			obj.material_override=pink
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig.add_child(obj)
		props.append(obj)

func orbit(u):
	var box=bottle.mesh.get_aabb()
	var motif=MOTIFS[id] if id<23 else "sakura"
	for i in props.size():
		var o=props[i]
		var f=float(i)/props.size()
		var t=clampf((u-f*.24)/.76,0.,1.)
		var theta=TAU*(f+u*(1.+.13*(id%4)))
		var rad=box.size.x*.69
		var p=Vector3(cos(theta)*rad,box.size.y*(.22+.56*t),sin(theta)*rad)
		var size=Vector3.ONE*.065
		o.rotation=Vector3(1.38,theta,theta)
		match motif:
			"sakura":
				var start=Vector3(-.037+.019*((i/5)%3),.155+.026*((i/5)%3),.09)
				var a=(i%5)*TAU/5.
				var bloom=smoothstep(0.,.29,t)
				var drift=smoothstep(.22,1.,t)
				p=start+Vector3(cos(a),sin(a),0)*.011*bloom+Vector3(.122*sin(2.+i),-.163+.073*sin(t*4.),.058)*drift
				size=Vector3(.032,.025,.007)
				o.rotation=Vector3(drift*theta,drift*4.,a+drift*3.)
			"flower","rose","oak":
				size=Vector3(.03,.065,.016)
				p.y=box.size.y*(.83-.64*t+.08*sin(theta))
			"river","spiral","comet":
				p.y=box.size.y*(.17+.54*f+.064*sin(theta*2.))
				size=Vector3(.028,.046,.026)*(1.+f)
			"sun","moon","spark":
				p.y=box.size.y*(.35+.44*sin(PI*t)+.06*cos(theta))
				size*=.45+.56*cos(f*PI)*cos(f*PI)
			"lime","lemon","honey":
				p.y+=.023*sin(theta*2.)
				size*=1.33
			"ice","snow":
				p.y=box.size.y*(.96-.89*t)
				size*=.57
			_:
				p.y+=.018*sin(2.*theta)
				size*=.71+.28*(i%2)
		o.position=Vector3.UP*box.position.y+p
		if id<23:
			o.position+=Vector3(box.get_center().x,0.,box.get_center().z)
			size*=.59
		o.scale=size*box.size.y*maxf(.001,sin(PI*t))

func update(dt):
	clock+=dt
	var panel=h.hud.size
	info.size=Vector2(panel.x*.47,28)
	info.position=Vector2(0,panel.y*.873)
	var dir=bottle.rotation.y
	var factor=bottle.scale.x if id>=23 else base_scale.x
	bottle.rotation=Vector3(0,dir,0)
	bottle.scale=Vector3.ONE*factor
	var pivot=bottle.mesh.get_aabb().get_center()
	var center=bottle.to_global(pivot)
	var u=minf(1.,elapsed/2.5)
	var weight=sin(PI*u) if h.motion==0 else .0
	bottle.rotation=Vector3(angles.y,dir+angles.x+weight*(.45 if id<23 else .12),weight*.052*sin(u*TAU))
	bottle.scale*=zoom
	bottle.global_position+=center-bottle.to_global(pivot)+Vector3.UP*weight*factor*(.026 if id==27 else .006)
	sway*=exp(-dt*5.)
	if slosh:slosh.wave(clock,bottle.rotation.z,sway)
	if not rig:return
	elapsed+=dt
	if elapsed>=2.5:
		finish()
		return
	if player:player.advance(dt)
	for m in film:
		if m is ShaderMaterial:m.set_shader_parameter("time",elapsed)
		else:m.emission_energy_multiplier=1.6*pow(maxf(.0,1.-abs(elapsed-1.24)),3.)
	if props:orbit(u)
