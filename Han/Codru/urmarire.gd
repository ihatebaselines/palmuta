extends "res://Han/Codru/pod.gd"

var tracks=PackedVector3Array()
var claw
var stalking
var predator_foot
var pace=0.
var stride=0.
var second_bank=false
var next_appearance=12.
var seen_until=0.
var final_phase=0
var final_clock=0.
var plunge=Vector3.ZERO
var across=0.
var heading=1.
var ahead=1.
var shore_x=0.
var splash:GPUParticles3D

func stalker():
	hunter=node(at(.38,-6.))
	claw=Sprite3D.new()
	hunter.add_child(claw)
	claw.texture=preload("res://Han/Codru/Mocan.png")
	claw.hframes=3
	claw.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	claw.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	claw.pixel_size=2.64/claw.texture.get_height()
	claw.position.y=1.3
	# Before the river incident, only an anonymous silhouette haunts the woods.
	claw.modulate=Color("acc6cb") if h.data.caiac else Color("101a26")
	var contact=material("031223")
	contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.albedo_color=Color("02071390")
	ball(hunter,Vector3.ZERO,Vector3(.4,.028,.33),contact)
	stalking=point(hunter.position,COLD,5.1,0.)
	predator_foot=source()
	predator_foot.unit_size=5.1
	hunter.hide()
	next_appearance=roll.randf_range(3.,6.)

func hide_mocan():
	hunter.hide()
	stalking.light_energy=0.
	pace=0.
	predator_foot.stop()
	for s in voices:s.stop()
	next_appearance=clock+roll.randf_range(3.,6.)

func start_fall():
	final_phase=2
	final_clock=0.
	plunge=Vector3(3.35,1.08,-1.69)
	claw.frame=2
	if h.data.caiac:claw.modulate=Color.WHITE
	stalking.light_energy=0.

func splash_water():
	splash=GPUParticles3D.new()
	add_child(splash)
	splash.position=Vector3(hunter.position.x,-1.39,hunter.position.z)
	splash.amount=35
	splash.lifetime=.82
	splash.one_shot=true
	splash.explosiveness=.94
	var motion=ParticleProcessMaterial.new()
	motion.direction=Vector3(.0,1.,.0)
	motion.spread=71.
	motion.initial_velocity_min=1.35
	motion.initial_velocity_max=3.35
	motion.gravity=Vector3(0.,-5.8,0.)
	motion.scale_min=.46
	motion.scale_max=1.2
	splash.process_material=motion
	var droplets=SphereMesh.new()
	droplets.radius=.035
	droplets.height=.082
	var glaze=StandardMaterial3D.new()
	glaze.albedo_color=Color("9defff")
	glaze.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glaze.emission_enabled=true
	glaze.emission=Color("338ea8")
	droplets.material=glaze
	splash.draw_pass_1=droplets
	splash.emitting=true

func step_to(p):
	var before=floori(stride/1.49)
	stride+=hunter.position.distance_to(p)
	hunter.position=p
	claw.frame=[0,1,2,1][floori(stride*1.34)%4]
	if floori(stride/1.49)>before:play_stride(before)

func hunt(dt,_friend):
	var player_d=-hero.z
	var entry=RIVER-SPAN
	if final_phase==0 and player_d>=entry-8.5 and absf(hero.x-CROSSING)<6.:
		final_phase=1
		hunter.position=at(CROSSING+.49,entry-.87)
		hunter.show()
		claw.flip_h=false
		if h.data.caiac:claw.modulate=Color("cadcde")
		seen_until=INF
	var d=-hunter.position.z
	if final_phase==1:
		d=move_toward(d,RIVER-3.1,dt*2.35)
		step_to(at(CROSSING+.53+.13*sin(d*3.),d))
		if d>=RIVER-3.12 and player_d>=entry-2.6:start_fall()
	elif final_phase==2:
		# Ballistic arc to the actual water surface. The river takes over at impact.
		final_clock+=dt
		plunge.y-=9.81*dt
		hunter.position+=plunge*dt
		claw.rotation.z=-minf(1.33,final_clock*1.92)
		claw.position.y=1.3*cos(claw.rotation.z)
		if hunter.position.y<=-1.42:
			splash_water()
			shore_x=hunter.position.x
			final_clock=0.
			final_phase=3
	elif final_phase==3:
		final_clock+=dt
		var u=clampf(final_clock/3.95,0.,1.)
		var stroke=final_clock*7.4
		d=lerpf(RIVER-2.,RIVER+SPAN+.17,u)
		var x=shore_x+.69*sin(PI*u)+.1*sin(stroke)
		var climb=smoothstep(.78,1.,u)
		hunter.position=Vector3(x,maxf(altitude(x,-d),-3.26+.098*sin(stroke)),-d)
		claw.position.y=1.3
		claw.rotation.z=lerpf(-1.28,-.18+.09*cos(stroke),smoothstep(.0,.136,u))*(1.-climb)
		claw.frame=[1,2,1,0][floori(final_clock*4.75)%4]
		if u>=1.:
			final_phase=4
			claw.rotation.z=0.
			claw.position.y=1.3
	elif final_phase==4:
		d+=dt*6.8
		step_to(at(lerpf(shore_x,trail(d),smoothstep(116.,122.,d)),d))
		if d>152.:
			final_phase=5
			hunter.hide()
	elif final_phase==0:
		if not hunter.visible:
			if player_d<5. or player_d>=entry-14. or clock<next_appearance:return false
			heading=-1. if roll.randf()<.5 else 1.
			ahead=roll.randf_range(-.94,1.27)
			d=minf(entry-10.,player_d+roll.randf_range(7.,12.))
			across=-heading*1.9
			hunter.position=at(trail(d)+across,d)
			claw.flip_h=heading<0.
			hunter.show()
			seen_until=clock+roll.randf_range(4.4,6.6)
		d+=ahead*dt
		across+=heading*dt*.94
		step_to(at(trail(d)+across,d))
		var distance=hero.distance_to(hunter.position)
		var fade=clampf(minf(seen_until-clock,(2.25-absf(across))*2.),0.,1.)
		claw.modulate.a=fade*smoothstep(1.84,3.55,distance)
		if distance<1.84 or distance>19. or fade<=0.:
			hide_mocan()
	return false

func play_stride(previous):
	if not h.skip_sound and not h.mute:
		predator_foot.position=hunter.position
		predator_foot.stream=STEPS[previous%4]
		predator_foot.pitch_scale=.72
		predator_foot.volume_db=-3.2
		if on_bridge(hunter.position):
			predator_foot.stream=WOOD
			predator_foot.volume_db=-9.
		predator_foot.play()
