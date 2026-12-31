extends Node3D
# The drive uses the same road, weather and camera as the prologue.
var h
var car
var porch
var wheel
var music
func _exit_tree():
	if is_instance_valid(music):music.stop()
	if is_instance_valid(wheel):wheel.stop()

var chasers=[]
var bottle
var start_pos
var pace=0.
var tilt=0.
var face=0.
var chasing=0.
var mileage=0.
var arc=[]
var trust=0.
var steps=0.
var shine
var elapsed=0.
var state=""
var z=14.
var x=0.
var gap=13.
var drive_time=0.
var scrape=0.
var victory=false
var lamp
var initial
var indicator
var saved_tilt
var warning
const HOME=178.
const OFFSET=Vector3(132,0,0)


const SPLIT=29.984
# Both vaults line up with the 1.874 m post spacing in Blender/fuga.py.
const RIVER_SPLIT=30*1.874
const EXITS=[SPLIT,RIVER_SPLIT]
var vault_z=SPLIT
var trial=false
var launch
var launch_dir
var breach=false

# The road and fence share a single GLB. Keep a private mesh for this run;
# lower only the top two rails of the bays either side of the snapped post.
func open_fence():
	if breach:return
	breach=true
	var road=get_child(0).get_node("Serpentine")
	var mesh=road.mesh
	var cut=ArrayMesh.new()
	for i in mesh.get_surface_count():
		var surf=mesh.surface_get_arrays(i)
		if mesh.surface_get_material(i).resource_name.begins_with("Stejar"):
			var points=surf[Mesh.ARRAY_VERTEX]
			for j in points.size():
				var p=points[j]
				if p.y<.34 or p.y>1.23 or absf(p.x-center(p.z)-4.244)>.42:continue
				for station in EXITS:
					if absf(p.z-station)>1.82:continue
					p.y=.31+(p.y-.31)*.17
					p.z+=.14*signf(p.z-station)
				points[j]=p
			surf[Mesh.ARRAY_VERTEX]=points
		cut.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surf)
		cut.surface_set_material(i,mesh.surface_get_material(i))
	road.mesh=cut
	var blue=StandardMaterial3D.new()
	blue.emission_enabled=true
	blue.emission=Color("31d6ff")
	blue.emission_energy_multiplier=1.5
	for opening in EXITS:mark_opening(opening,blue)

func mark_opening(opening,blue):
	for edge in [-1,1]:
		var station=opening+1.874*edge
		var stump=Vector3(center(station)+4.244,1.18,station)
		for j in 3:
			var knot=MeshInstance3D.new()
			add_child(knot)
			knot.mesh=BoxMesh.new()
			knot.mesh.size=Vector3(.148,.053,.155) if j==0 else Vector3(.028,.451,.085)
			knot.material_override=blue
			knot.position=stump-Vector3(0,.098,0)
			if j:
				knot.rotation.x=-.44 if j==1 else .27
				knot.position+=Vector3(-.092,-.198,.099 if j==1 else -.07)
		light(stump+Vector3(-.2,.09,0),Color("19abff"),2.34,3.8,self)

func rehearse():
	trial=true
	saved_tilt=h.cam.fov
	z=17.
	x=center(z)
	mileage=distance_at(z)
	tilt=0.
	face=0.
	scrape=0.
	pace=0.
	trust=0.
	drive_time=0.
	victory=false
	h.mode="fuga"
	h.velvet.release_room()
	h.hud.get_node("Benzi").show()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	drive()

func nearby_exit():
	if state=="run":
		for opening in EXITS:
			if z>opening-6.3 and z<opening+2.35:return opening
	return 0.

func at_fence():
	return nearby_exit()>0. and x-center(z)>.72

func jump_fence():
	if not at_fence():return
	elapsed=0.
	vault_z=nearby_exit()
	state="vault"
	warning.hide()
	indicator.text=""
	launch=h.cam.position-OFFSET
	launch_dir=-h.cam.global_basis.z
	h.cue("Hus",-3.,.76)

func vault():
	var dest=Vector3(center(vault_z)+4.244,1.59,vault_z)
	var f=smoothstep(.0,1.04,elapsed)
	var spot=launch.lerp(dest+Vector3(2.,0,0.),f)
	if h.motion==0:spot.y+=sin(f*PI)*.92
	var aim=launch_dir.lerp(Vector3(1.,-.12,0.),smoothstep(0.,.45,elapsed))
	put_camera(spot,spot+aim)
	h.fade.show()
	h.fade.modulate.a=smoothstep(.49,.94,elapsed)
	wheel.volume_db=lerpf(-12.,-55.,f)
	if elapsed>=1.04:
		cleanup()
		trial=false
		h.bar.play_dream(h.bar.RIVER if vault_z==RIVER_SPLIT else h.bar.FOREST)

func center(d):
	var edge=clampf(minf((d-11.)/13.,(175.-d)/15.),0.,1.)
	return (7.5*sin((d-15.)*.126)+1.62*sin(d*.238))*edge*edge*(3.-2.*edge)

func slope(d):
	return (center(d+.2)-center(d-.2))/.4

func setup(game,decor):
	h=game
	position=OFFSET
	decor.reparent(self,false)
	car=decor.get_node("Berlina")
	porch=decor.get_node("Acasa")
	porch.position=Vector3(0,0,HOME+4.345)
	porch.rotation.y=PI
	arc.append(0.)
	for i in 740:
		var s=slope(.25*i+.125)
		arc.append(arc[-1]+.25*sqrt(1.+s*s))
	music=AudioStreamPlayer.new()
	add_child(music)
	wheel=AudioStreamPlayer.new()
	wheel.stream=preload("res://Sunete/Motor.ogg")
	add_child(wheel)
	for actor_id in [0,5]:
		var ch=AnimatedSprite3D.new()
		car.add_child(ch)
		ch.sprite_frames=h.cast_art[actor_id]
		ch.play("asteptare")
		ch.pixel_size=.00106
		ch.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		ch.position=Vector3(-.338 if actor_id==0 else .338,1.091,.936)
		chasers.append(ch)
	for side in [-1,1]:
		var beam=SpotLight3D.new()
		car.add_child(beam)
		beam.position=Vector3(side*.62,.792,2.158)
		beam.rotation=Vector3(.1,PI,0)
		beam.spot_range=13.8
		beam.spot_angle=28.
		beam.light_color=Color(1.,.844,.605)
		beam.light_energy=3.46
	lamp=light(Vector3(0,1.828,1.674),Color(1.,.643,.367),1.35,2.82,car)
	light(porch.position+Vector3(-.789,2.19,-3.586),Color(1.,.547,.23),3.29,5.17,self)
	light(porch.position+Vector3(.77,3.519,-6.458),Color(.454,.657,1),2.1,7.58,self)
	light(Vector3(.0,1.373,-.955),Color(.554,.658,1),1.21,3.014,car)
	for j in 27:
		var d=1.874*(floori(j*.5)*7+(0 if j%2==0 else 3))
		light(Vector3(center(d)+(3.464 if j%2==0 else -3.464),2.35,d),Color(1.,.51,.203),1.934,5.913,self)
	bottle=h.bottles[20].duplicate()
	add_child(bottle)
	shine=light(Vector3(.207,.268,HOME+.584),Color(1.,.6,.144),2.25,1.682,self)
	indicator=h.hud.get_node("Benzi/Sub")
	warning=h.hud.get_node("Benzi/Pas")
	initial=warning.text
	hide()

func light(pos,tint,energy,radius,base):
	var l=OmniLight3D.new()
	base.add_child(l)
	l.position=pos
	l.light_color=tint
	l.light_energy=energy
	l.omni_range=radius
	return l

func start(window):
	trial=false
	h.bar.preview=false
	z=14.
	x=center(z)
	pace=0.
	tilt=0.
	face=0.
	steps=0.
	trust=0.
	gap=11.6
	drive_time=0.
	scrape=0.
	victory=false
	elapsed=0.
	state="leap"
	saved_tilt=h.cam.fov
	h.mode="fuga"
	h.hud.get_node("Benzi").show()
	warning.hide()
	indicator.text="Tu    ·    Pe ușă mă vede Purcar. Pe aici…"
	var direction=Vector3.RIGHT*-1. if h.data.vow==1 else Vector3.FORWARD
	h.camera_tween=h.look_at_point(window-direction*.169+Vector3.UP*.13,window+direction,72,.72)
	h.sound("usa")
	h.twist=.9

func drive():
	open_fence()
	if h.camera_tween:h.camera_tween.kill()
	show()
	h.night(true)
	for mesh in h.weather:mesh.hide()
	h.fog.fog_density=.021
	h.fog.ambient_light_energy=.405
	h.film.set_shader_parameter("ploaie",.41)
	h.get_node("Exterior/Raza").hide()
	h.get_node("Exterior/Dos").hide()
	h.get_node("Exterior/LaDrum").hide()
	h.get_node("Exterior/Lumanare").light_energy=.51
	bottle.position=Vector3(.213,.036,HOME+.861)
	bottle.rotation=Vector3(0,PI,0)
	bottle.scale=Vector3.ONE*2.016
	bottle.show()
	for i in 2:
		var ch=chasers[i]
		# Petruț cannot be in the car while locked upstairs.
		ch.sprite_frames=h.cast_art[1 if i and h.data.caiac and not h.freed() else (5 if i else 0)]
		ch.position=Vector3(-.338 if i==0 else .338,1.101,.896)
		ch.pixel_size=.00116
		ch.play("ras")
		ch.rotation=Vector3.ZERO
	if not h.mute and not h.skip_sound:
		wheel.play()
		h.get_node("Exterior/Vant").play()
	state="back"
	elapsed=0.
	h.voice(0)
	indicator.text="Nicu    ·    %s, ține-te! A sărit pe geam!"%("Robi" if h.data.caiac and not h.freed() else "Petruț")
	h.cam.fov=51.

func turn(delta):
	if state!="run":return
	face=wrapf(face-delta.x*.00232,-PI,PI)
	tilt=clampf(tilt-delta.y*.00189,-1.13,1.11)

func put_camera(eye,aim,lean=0.):
	h.cam.position=eye+OFFSET
	h.cam.look_at(aim+OFFSET)
	h.cam.rotate_object_local(Vector3.BACK,lean)

func distance_at(d):
	var i=clampi(floori(d*4.),0,arc.size()-2)
	return lerpf(arc[i],arc[i+1],d*4.-i)

func car_depth(dist):
	var i=clampi(arc.bsearch(dist)-1,0,arc.size()-2)
	return (i+inverse_lerp(arc[i],arc[i+1],dist))*.25

func step(dt,input):
	# Continuous local movement with a shoulder at each of the two fences.
	scrape=maxf(0.,scrape-dt)
	pace=move_toward(pace,8.52 if input.length()>.01 else 0.,dt*24.)
	var velocity=input.limit_length().rotated(-face)*pace
	var nx=x+velocity.x*dt
	var nz=clampf(z+velocity.y*dt,6.,HOME)
	var sides=nx-center(nz)
	if absf(sides)>3.747:
		var tangent=Vector2(slope(z),1.).normalized()
		# A glancing scrape carries momentum. Running into a rail can't steer the course for you.
		var impact=absf(velocity.cross(tangent))/maxf(.001,pace)
		var friction=lerpf(.82,.30,smoothstep(.04,.66,impact))
		var slide=tangent*velocity.dot(tangent)*dt*friction
		if impact>.21 and pace>1.:
			if scrape<=0.:h.sound("pas",-2)
			scrape=.51
			pace=minf(pace,5.08)
		nz=clampf(z+slide.y,6.,HOME)
		nx=center(nz)+clampf(x+slide.x-center(nz),-3.747,3.747)
	steps+=Vector2(nx-x,nz-z).length()
	x=nx
	z=nz
	mileage=distance_at(z)
	drive_time+=dt
	var push=smoothstep(42.,163.,z)
	var speed=lerpf(7.85,8.49,push)+(.43 if h.data.hard else 0.)
	var speedup=smoothstep(.41,1.54,drive_time)
	chasing=minf(mileage-3.,chasing+dt*speedup*speed)
	chasing=maxf(chasing,mileage-(16.6 if h.data.hard else 21.4))
	gap=mileage-chasing
	if gap<3.36:
		stop(false)
	elif z>=HOME-.05 and absf(x)<1.893:stop(true)

func tick(dt):
	elapsed+=dt
	if state=="vault":
		vault()
		return
	if state=="leap":
		if elapsed>=.81:drive()
		return
	if state in ["stop","bottle","grab"]:
		arrival()
		return
	if state not in ["back","run"]:return
	if state=="back" and elapsed>2.42:
		state="run"
		elapsed=0.
		warning.show()
		chasing=distance_at(z)-12.8
		steps=0.
	var behind=state=="back" or h.binds.held(KEY_C)
	if state=="run":
		var a=int(h.binds.held(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var d=int(h.binds.held(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))
		var w=int(h.binds.held(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		var s=int(h.binds.held(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))
		step(minf(dt,.11),Vector2(a-d,w-s))
		if state!="run":return
		if steps>=trust:
			trust=steps+1.93
			if pace>1.:h.sound("pas",-7)
		indicator.text="Ține %s ca să fugi   ·   %s / %s în curbe   ·   Mouse pentru direcție"%[h.binds.text(KEY_W),h.binds.text(KEY_A),h.binds.text(KEY_D)] if elapsed<3.1 else ("Asta e casa mea!" if z>169 else "Depărtează-te de gard!" if scrape>0. else "Mașina e aproape!" if gap<7. else "")
		if nearby_exit()==RIVER_SPLIT:
			indicator.text=h.binds.local("Someș Kayak Racing    ·    Stânga la panglici    ·    %s  Sari gardul","Someș Kayak Racing    ·    Left at the ribbons    ·    %s  Vault")%h.binds.text(KEY_SPACE)
		warning.text="CASA  21   ·   %d m     ◆     MAȘINA   ·   %d m     ◆     %s  PRIVIRE ÎNAPOI     ·     ESC  RENUNȚĂ"%[maxi(0,ceili(distance_at(HOME)-mileage)),maxi(0,ceili(gap-3.36)),h.binds.text(KEY_C)]
	else:
		gap=6.7+1.3*(1.-smoothstep(0.,2.42,elapsed))
		chasing=distance_at(z)-gap
	var car_z=car_depth(chasing)
	var bob=sin(steps*1.644)
	car.position=Vector3(center(car_z)+.074*sin(elapsed*3),.038+.013*bob,car_z)
	car.rotation.y=atan(slope(car_z))
	car.rotation.z=.017*sin(elapsed*4.2)
	wheel.pitch_scale=.931+.109*sin(elapsed*1.73)+.08*smoothstep(15.,4.,gap)
	wheel.volume_db=-3.6-gap*.92
	h.get_node("Exterior/Ploaie").position=OFFSET+Vector3(x,6.478,z)
	h.get_node("Exterior/Unde").position=OFFSET+Vector3(x,.021,z)
	h.get_node("Exterior/Lumanare").position=OFFSET+Vector3(x,1.39,z+.38)
	var landing=1.-smoothstep(0.,.77,elapsed) if state=="back" else 0.
	var eye=Vector3(x,1.49+.044*bob+landing*1.335,z)
	var angle=.019*sin(steps*.86) if h.motion==0 else 0.
	if behind:
		h.cam.fov=39.
		put_camera(eye,car.position+Vector3(0,1.097,1.385),angle)
	else:
		h.cam.fov=69+pace*.861 if h.motion==0 else 69.
		put_camera(eye,eye+Vector3(sin(face),tan(tilt-.067),cos(face)),angle)

func stop(reached):
	elapsed=0.
	warning.hide()
	h.twist=.46
	wheel.pitch_scale=.7
	wheel.volume_db=-19
	h.cam.fov=51
	if reached:
		state="bottle"
		h.sound("cheie")
		indicator.text="Tu    ·    Unde-mi sunt cheile? … Ce-i acolo jos?"
		put_camera(porch.position+Vector3(.16,1.769,-3.601),porch.position+Vector3(-.195,1.408,-1.862))
	else:
		state="stop"
		show_car()

func collect():
	if state!="bottle" or elapsed<1.38:return
	state="grab"
	elapsed=0.
	victory=true
	if not trial:
		if 20 not in h.data.unlocked:h.data.unlocked.append(20)
		h.data.drink=20
		h.commit()
	h.spark(bottle.global_position)
	h.sound("Taina")
	indicator.text="Ai luat Băutura lui Ian     ◆     Restul, vă rog"
	start_pos=bottle.position

func show_car():
	var driver=1 if h.data.caiac and not h.freed() else 5
	h.voice(driver)
	var base=Vector3(x,0,z)
	car.position=Vector3(center(z-4.91),.026,z-4.91)
	car.rotation.y=atan2(x-car.position.x,4.91)
	h.cam.fov=44.
	put_camera(base+Vector3(.16,1.417,-.47),car.position+Vector3(0,1.157,1.17))
	indicator.text=h.CAST_NAMES[driver]+"    ·    "+("Lasă cheia. Te ducem noi. Urcă!" if victory else "Urcă, mă! Până la han. Data viitoare fugi mai tare.")

func arrival():
	if state=="bottle":
		var weight=smoothstep(.43,1.59,elapsed)
		shine.light_energy=2.2+.65*sin(4*elapsed)
		put_camera(Vector3(.16,1.769,HOME+.744).lerp(Vector3(.012,1.016,HOME-.34),weight),Vector3(-.195,1.408,HOME+2.493).lerp(bottle.position+Vector3.UP*.23,weight))
		if elapsed>=1.38:indicator.text="[ "+h.binds.text(KEY_E)+" ]   Ridică Băutura lui Ian"
		return
	if state=="grab":
		if elapsed<1.6:
			bottle.position=start_pos.lerp(start_pos+Vector3(-.14,.483,-.386),smoothstep(.0,.79,elapsed))
			bottle.rotation.y=PI+.179*sin(elapsed*5.)
			put_camera(Vector3(.012,1.016,HOME-.34),bottle.position+Vector3.UP*.22)
			return
		bottle.hide()
		state="stop"
		elapsed=0.
		show_car()
	if elapsed>2.11:
		var w=smoothstep(2.11,3.17,elapsed)
		h.cam.position=car.to_global(Vector3(.16+.397*w,1.471-.331*w,4.41-3.5*w))
		h.cam.rotation.y=car.rotation.y
		h.cam.rotation.z=-w*.287
		h.fade.show()
		h.fade.modulate.a=w
	if elapsed>3.32:finish()

func cleanup():
	if h.camera_tween:h.camera_tween.kill()
	state=""
	wheel.stop()
	h.get_node("Exterior/Vant").stop()
	warning.text=initial
	warning.hide()
	indicator.text=""
	hide()
	h.night(false)
	h.cam.fov=saved_tilt
	h.fade.hide()
	h.fade.modulate.a=1.
	h.seat_guests(h.current_day())
	h.sync_prison()

func finish():
	if state=="":return
	cleanup()
	if trial:
		trial=false
		h.bar.test_menu()
		return
	if victory:
		h.travel_to(Vector3(0,0,2.51),0,-.076)
		h.say("Băutura lui Ian    ◆    Cere carafa cu apă de 3 lei la bar.",7)
	else:
		h.back_in_room()
		h.say("Seria e intactă. Poți încerca iar de la geam.",6)
