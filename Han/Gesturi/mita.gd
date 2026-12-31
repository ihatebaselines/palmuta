extends Node3D
const HEARTH=Vector3(-5.36,.006,-1.69)
enum {SLEEP,STARTLED,RUN,HIDE,WANDER}
var mind=preload("res://Han/Gesturi/ulițe.gd").new()
var state=SLEEP
var elapsed=0.
var trail:Curve3D
var travelled=0.
var next_trip=14.
var outings=0
var hurry=false
var h
var player:AnimationPlayer
var purr=AudioStreamPlayer.new()
var hand=TextureRect.new()
var social=preload("res://Han/Gesturi/prietenie.gd").new()
var rubbing=false
var returning_view=false
var settle=0.
var previous_view:Transform3D
var previous_fov=0.
var pet_clock=0.
var inertia=preload("res://Han/Gesturi/inertie.gd").new()
var poses=preload("res://Han/Gesturi/pozne.gd").new()
var mischief=preload("res://Han/Gesturi/pandeste.gd").new()
var wake_time=.31
var model=preload("res://Han/Gesturi/Mita.glb").instantiate()

func setup(game):
	h=game
	social.setup(self,h)
	name="Mita"
	add_child(model)
	var body=model.get_node("MitaRig/Skeleton3D/Mita")
	var coat=body.get_active_material(0).duplicate()
	coat.vertex_color_use_as_albedo=true
	body.material_override=coat
	body.extra_cull_margin=.3
	player=model.get_node("AnimationPlayer")
	for key in ["Somn","Goana","Atenta","Pas"]:
		player.get_animation(key).loop_mode=Animation.LOOP_LINEAR
	position=HEARTH
	rotation.y=-.47
	inertia.setup(body.get_parent(),transform)
	poses.setup(body.get_parent())
	var shadow=MeshInstance3D.new()
	add_child(shadow)
	shadow.mesh=PlaneMesh.new()
	shadow.mesh.size=Vector2(.74,.37)
	shadow.position.y=.006
	var shade=StandardMaterial3D.new()
	shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var tex=GradientTexture2D.new()
	tex.width=64
	tex.height=32
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.5,0.)
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color(.06,.018,.02,.78),Color(.06,.018,.02,0.)])
	shade.albedo_texture=tex
	shadow.mesh.material=shade
	player.play("Somn")
	h.TARGETS["Mita"]=[HEARTH+Vector3.UP*.13,2.52,"Mângâie Mița"]
	add_child(purr)
	purr.stream=preload("res://Sunete/Tors.wav")
	purr.bus="EfecteHan"
	purr.volume_db=-3.
	h.hud.add_child(hand)
	hand.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hand.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	var pose=AtlasTexture.new()
	pose.atlas=preload("res://Han/Palma.png")
	pose.region=h.table_fx.cell(pose.atlas,3)
	pose.filter_clip=true
	hand.texture=pose
	hand.flip_h=true
	hand.hide()

func approachable():
	if state not in [SLEEP,HIDE,WANDER] or h.player.velocity.length()>3.1 or (absf(h.player.position.y)>.2 and not h.leisure.pet.in_bed):return false
	if h.leisure.pet.in_bed:return position.distance_squared_to(h.player.position)<4.12
	if position.distance_squared_to(h.player.position)>4.12:return false
	var ray=PhysicsRayQueryParameters3D.create(h.cam.global_position,global_position+Vector3.UP*.12)
	ray.exclude=[h.player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func pet():
	if rubbing or h.target!="Mita" or h.mode!="walk" or not approachable():return
	social.halt()
	if state==WANDER:rest()
	previous_view=h.cam.global_transform
	previous_fov=h.cam.fov
	h.mode="mita"
	h.target=""
	h.player.velocity=Vector3.ZERO
	for item in [h.prompt,h.hud.get_node("Centru"),h.meter,h.player_badge]:item.hide()
	rubbing=true
	returning_view=false
	pet_clock=0.
	elapsed=0.
	if h.camera_tween:h.camera_tween.kill()
	var eye=to_global(Vector3(.421,.404,.502))
	var center=to_global(Vector3(.055,.107,0))
	# Keep a table or a wall out of the close-up.
	var ray=PhysicsRayQueryParameters3D.create(center,eye)
	ray.exclude=[h.player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		eye=center+Vector3(.0,.64,.06)
	h.camera_tween=h.look_at_point(eye,center,46.,.51)

func pet_tick(dt):
	if returning_view:return
	var previous=pet_clock
	pet_clock+=dt
	if previous<.47 and pet_clock>=.47:
		player.play("Alint",.17)
		if not h.skip_sound and not h.mute:purr.play()
	var time=pet_clock-.47
	if time<=0.:return
	if time>2.69:
		end_pet(true)
		return
	# Keep the fingertips on the nape, regardless of viewport stretch or FOV.
	var phase=clampf(time/2.69,0.,1.)
	var lift=pow(sin(PI*phase),.66)
	var stroke=.5-.5*cos(phase*TAU*2.)
	var contact=to_global(Vector3(.181-.13*stroke,.127+lift*.060-.016*stroke,.026))
	var anchor=h.cam.unproject_position(contact)
	var reach=smoothstep(.01,.39,time)*(1.-smoothstep(2.27,2.68,time))
	var span=h.hud.size.y*.835
	hand.size=Vector2.ONE*span
	hand.pivot_offset=hand.size*Vector2(.854,.198)
	hand.position=anchor-hand.pivot_offset+Vector2(-.46,.35)*span*(1.-reach)
	hand.rotation=-.18-.067*stroke
	hand.modulate=Color(1.,.836,.71,reach)
	hand.visible=true

func end_pet(finished=false):
	if not rubbing or returning_view:return
	returning_view=true
	hand.hide()
	if purr.playing:purr.stop()
	player.play("Somn",.15)
	if h.camera_tween:h.camera_tween.kill()
	h.camera_tween=h.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	h.camera_tween.tween_property(h.cam,"global_transform",previous_view,.37)
	h.camera_tween.tween_property(h.cam,"fov",previous_fov,.37)
	await h.camera_tween.finished
	rubbing=false
	settle=2.1
	if h.mode!="mita":return
	h.mode="walk"
	for item in [h.hud.get_node("Centru"),h.meter,h.player_badge]:item.show()
	if finished:
		h.leisure.pet.relax()
		social.reward()

func depart(here,scared):
	if scared:h.leisure.pet.spook()
	social.halt()
	mischief.going=false
	trail=null if scared else mischief.plan(self)
	if not trail:trail=mind.decide(position,here,scared,outings,-1,social.trust()*.01)
	if not trail:return
	wake_time=.31
	if h.motion==0 and h.lighting.quality>=2:
		wake_time=.52 if scared else (3.15 if state==SLEEP or outings%2==1 else 1.48)
		poses.paw=1 if outings%2==0 else -1
	hurry=scared
	state=STARTLED
	elapsed=0.
	travelled=0.
	player.play("Atenta",.23)

func rest():
	mischief.going=false
	wake_time=.31
	state=SLEEP if position.distance_to(HEARTH)<.03 else HIDE
	outings=0 if state==SLEEP else outings+1
	next_trip=mind.rng.randf_range(14.,23.) if state==SLEEP else mind.rng.randf_range(3.,5.)
	elapsed=0.
	player.play("Somn",.32)
	h.TARGETS.Mita[0]=position+Vector3.UP*.13

func _process(dt):
	poses.stretch=0.
	poses.arch=0.
	poses.wash=0.
	poses.lick=0.
	tick(dt)
	inertia.sample(transform,dt,state in [WANDER,RUN,STARTLED],[1.,.45,0.][h.motion] if visible else .0)

func tick(dt):
	if mischief.update(self,dt):return
	if social.on_table or h.leisure.pet.tick(dt):return
	if rubbing:
		pet_tick(dt)
		return
	settle=move_toward(settle,0.,dt)
	var active=h.mode=="walk" and absf(h.player.position.y)<1.9
	visible=h.cam.global_position.distance_squared_to(position)<225.
	player.active=visible
	if social.update(dt,active):return
	if not active and state in [SLEEP,HIDE]:return
	var here=h.player.position
	elapsed+=dt
	var sprint=h.player.velocity.length()>3.1
	var near=here.distance_squared_to(position)
	if state in [SLEEP,HIDE]:
		if state==SLEEP and elapsed<.55:rotation.y=rotate_toward(rotation.y,-.47,dt*6.5)
		if near<2.57 and (sprint or (social.trust()<40 and settle<=0. and h.target!="Mita" and (state==SLEEP or elapsed>1.))):
			depart(here,true)
		elif elapsed>=next_trip and h.target!="Mita" and settle<=0.:
			depart(here,false)
		return
	var length=trail.get_baked_length()
	if state==STARTLED:
		if not hurry and near<2.57 and sprint and active:
			depart(here,true)
			return
		if h.motion!=0 or h.lighting.quality<2:wake_time=.31
		if wake_time>.31 and not social.leading:
			if hurry:
				poses.arch=smoothstep(.03,.19,elapsed)*(1.-smoothstep(.31,.52,elapsed))
			else:
				poses.stretch=smoothstep(.18,.72,elapsed)*(1.-smoothstep(.94,1.43,elapsed))
				poses.wash=smoothstep(1.47,1.86,elapsed)*(1.-smoothstep(2.78,3.13,elapsed))
				poses.lick=poses.wash*(.5+.5*sin((elapsed-1.83)*17.))
		if elapsed>wake_time or (social.leading and elapsed>.31):
			state=RUN if hurry else WANDER
			elapsed=0.
			player.play("Goana" if hurry else "Pas",.1)
	else:
		if active and state==WANDER and not social.leading:
			if near<1.6 and sprint:
				depart(here,true)
				return
			if near<.68 or (near<2.57 and h.target=="Mita"):
				rest()
				settle=1.6
				return
		travelled=minf(length,travelled+dt*(2.88 if hurry else .69))
		if travelled>=length:
			position=trail.sample_baked(length)
			if mischief.going and mischief.arrive(self):return
			rest()
			if social.leading:social.arrived()
			return
	position=trail.sample_baked(travelled,true)
	h.TARGETS.Mita[0]=position+Vector3.UP*.13
	var nose=trail.sample_baked(minf(length,travelled+.19),true)-position
	if nose.length_squared()>.001:
		rotation.y=rotate_toward(rotation.y,atan2(-nose.z,nose.x),dt*8.6)
