extends Node3D
# Ground and upper levels share a horizontal character controller. The walking
# height is the continuous ramp under each visible stair flight.
@onready var player: CharacterBody3D = $Jucator
@onready var cam: Camera3D = $Privire
@onready var room: Node3D = $Sala/Hanul
@onready var actor: AnimatedSprite3D = $Sala/Purcar
var yaw := 0.0
var pitch := -0.07
var walk := 0.0
var step := 0.0
var intro := 0.0
var mode := "menu"
var locks := {}
var fx := {}
var doors := {}
var tilt := .0
var door_tweens := {}
var songs := true
var lowpass:AudioEffectLowPassFilter
# Slot IDs are shared with older saves. Only the seat changes, never the ID of an unlocked story.
const CAST_IDS=["Nicu","Robi","Matei","Bora","Purcar","Petrut"]
const CAST_NAMES=["Nicu","Robi","Matei Ciorbaru","Bogdan Bora","Purcar","Petruț"]
var cast_art=[]
var seats=[0,2,1]
var opponent="Nicu"
var last_actor := 5.0
var serving:Tween
@onready var host:AnimatedSprite3D=$Oaspeti/Ancuta
@onready var captive:AnimatedSprite3D=$Oaspeti/Petrut

func seat_guests(streak:int):
	var rival_index=clampi(streak,0,3)
	seats=[rival_index,0 if rival_index==2 else 2,0 if rival_index==1 else 1]
	opponent=CAST_NAMES[rival_index]
	for i in 3:
		var ch=[actor,$Oaspeti/Ion,$Oaspeti/Vasile][i]
		if ch.sprite_frames!=cast_art[seats[i]]:
			ch.stop()
			ch.sprite_frames=cast_art[seats[i]]
			idle(ch)
		ch.set_frame_and_progress(0,.12*i)

func seat_name(slot):
	if slot=="Ion":return CAST_NAMES[seats[1]]
	if slot=="Vasile":return CAST_NAMES[seats[2]]
	return opponent

func serve():
	if serving:serving.kill()
	# Walk from behind the bar, stop beside the opponent and withdraw.
	serving=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gesture(host,"servire")
	serving.tween_property(host,"position",Vector3(.81,1.035,-.44),.53)
	serving.tween_interval(.31)
	serving.tween_property(host,"position",Vector3(.709,1.409,-2.617),.58)

func reset_host():
	if serving:serving.kill()
	host.position=Vector3(.709,1.409,-2.617)
	idle(host)

var idle_times := [4.1,7.3,12.7]
var t := 0.0
var mute := false
var bottles := []
var basepos := []
var display := -1
var footstep := 0.0
var skip_sound := false

func setup_world():
	skip_sound=DisplayServer.get_name()=="headless"
	for cue in ["pas","usa","palma","carte","ceasca","cheie"]:
		fx[cue]=load("res://Sunete/"+cue+".wav")
	$Pasi.stream=fx.pas
	$Pasi.volume_db=0
	cam.make_current()
	for id in CAST_IDS:cast_art.append(load("res://Distributie/"+id+".tres"))
	room.get_node("Martor").hide()
	actor.play("asteptare")
	set_bounds()
	for character in [actor,host,$Oaspeti/Ion,$Oaspeti/Vasile,captive]:
		character.animation_finished.connect(idle.bind(character))
	for i in 16:
		var b=$Colectie.get_node("Flacon_%02d"%i)
		var home=Vector3((i%8-3.5)*.371,1.416+floori(i/8.0)*.417,-2.899)
		b.position=home
		b.scale=Vector3.ONE*.866
		bottles.append(b)
		basepos.append(home)
	var bus=AudioServer.get_bus_index("DinSala")
	if bus>0:lowpass=AudioServer.get_bus_effect(bus,0)
	if not skip_sound:
		$HanAudio.play()
		$Mister.play()
		$Muzica.volume_db=-65
		$Muzica.play()
	for id in ["Intrare","UsaDoi","Zavor","Baie","Poarta"]:doors[id]=false
	$Sala/Hanul/Cheia.visible=false

func idle(character):
	character.play("asteptare")

func gesture(character,action:="vorba"):
	if not character.sprite_frames.has_animation(action):return
	character.stop()
	character.play(action)

func _exit_tree():
	for o in [$Exterior/Vant,$Muzica,$HanAudio,$Mister,$Fuga,$Pasi,$Efect]:
		if is_instance_valid(o):o.stop()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func sound(cue:String,db:=0.0):
	if skip_sound or mute:return
	$Efect.stream=fx[cue]
	$Efect.volume_db=db
	$Efect.play()

func wall(x:float,z:float,w:float,d:float)->CollisionShape3D:
	var c:=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=Vector3(w,14,d)
	c.position=Vector3(x,1.2,z)
	$Obstacole.add_child(c)
	return c

func set_bounds():
	wall(0,-3.45,8,.21)
	wall(3.88,0,.26,7)
	for section in [[-3.5,-1.34],[-.32,1.95],[2.97,3.55]]:
		wall(-3.98,(section[0]+section[1])/2,.28,section[1]-section[0])
	for s in [-1,1]:
		wall(2.26*s,3.53,3.5,.22)
		wall(1.15*s,5.83,.18,4.7)
		wall(1.77*s,-1.7,.28,.28)
	wall(0,8.1,2.5,.21)
	wall(0,-2.36,3.49,1.41)
	wall(-2.78,-2.9,1.88,1.28)
	wall(-2.93,.78,1.55,1.51)
	wall(2.93,.43,1.55,1.77)
	wall(0,.14,1.31,1.55)
	wall(0,1.095,.51,.5)
	for z in [-.83,2.46]:
		for side in [-1,1]:
			wall(-6.95,z+side*.834,5.99,.16)
			wall(-13.3,z+side,2.73,.19)
		wall(-14.48,z,.16,2.05)
	wall(-13.18,-.83,.5,1.82)
	wall(-14.14,2.46,.65,1.32)
	wall(-10.92,.133,2.34,.16)
	wall(-10.92,1.513,2.34,.16)
	wall(-9.86,-4.805,.193,6.17)
	wall(-9.86,5.595,.193,4.61)
	wall(-11.98,5.61,.14,4.57)
	wall(-11.64,5.67,.68,3.87)
	wall(-10.94,7.71,2.26,.19)
	wall(-10.94,-7.812,2.26,.19)
	for pair in [[1.8,2.67],[3.73,5.72],[6.78,7.87]]:
		wall(-12.0,-(pair[0]+pair[1])/2,.18,pair[1]-pair[0])
	for z in [-3.2,-6.25]:
		for s in [-1,1]:wall(-13.96,z+s*1.35,3.9,.252)
		wall(-15.247,z,1.49,2.7)
	locks.Baie=wall(-12.035,2.46,.16,1.1)
	locks.Zavor=wall(-12.035,-.83,.16,1.1)
	locks.UsaDoi=wall(-12.035,-6.25,.16,1.1)
	locks.Intrare=wall(0,3.55,1.15,.16)

func door(id:String,opened:bool,instant:=false):
	if door_tweens.has(id):door_tweens[id].kill()
	var node=room.get_node(id)
	var angle=1.55 if opened else .0
	doors[id]=opened
	if instant:
		node.rotation.y=angle
		if id in locks:locks[id].set_deferred("disabled",not opened)
		return
	if not opened and id in locks:locks[id].set_deferred("disabled",true)
	sound("usa")
	var tw=create_tween()
	door_tweens[id]=tw
	tw.tween_property(node,"rotation:y",angle,.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if opened and id in locks:tw.tween_callback(locks[id].set_deferred.bind("disabled",false))

func at(x:float,z:float)->float:
	var amount=clampf((-x-4.1)/5.63,0,1)
	return amount*(3.6 if z<.79 else -3.2)

func walk_camera():
	cam.position=player.position+Vector3(0,1.57+sin(walk)*.013,0)
	cam.rotation=Vector3(pitch,yaw,0)
	cam.fov=67

func move_player():
	var v:=Vector3.ZERO
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		v=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))).normalized()
	player.velocity=v.rotated(Vector3.UP,yaw)*(3.85 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.43)
	player.move_and_slide()
	var p=player.position
	player.position.y=at(p.x,p.z)
	walk+=player.get_position_delta().length()*8.8
	steps()
	walk_camera()

func steps():
	if walk>step:
		step=walk+6.15
		if not skip_sound and not mute:
			$Pasi.pitch_scale=randf_range(.89,1.09)
			$Pasi.play()

func look_at_point(from:Vector3,target:Vector3,fov:float,seconds:=.4):
	var tr=Transform3D(Basis.IDENTITY,from).looking_at(target)
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam,"global_transform",tr,seconds)
	tw.tween_property(cam,"fov",fov,seconds)
	return tw

func fx_tick(dt):
	t+=dt
	$Sala/Foc.light_energy=3.63+.14*sin(t*13)+.18*sin(t*8)
	$Sala/Lumanare.light_energy=.079+.01*sin(t*12)
	$Vizeta.light_energy=.05+.42*pow(maxf(0,sin(t*1.37)),4)
	captive.position.y=4.882+.004*sin(t*2.9)
	room.get_node("Cheia").position.y=1.425+.024*sin(t*2.4)
	room.get_node("Cheia").rotation.y=.3*sin(t*1.5)
	for i in bottles.size():
		var b=bottles[i]
		var halo=b.get_node("Nimb_%02d"%i)
		halo.position.y=.36+.013*sin(2.36*t+i)
		halo.rotation.y=.4*sin(t*1.7+i)
		if i==display:b.rotation.y=cam.rotation.y+.51*sin(t*1.67)
	if mode in ["walk","menu"] or (mode=="intro" and intro>23):
		for i in 3:
			idle_times[i]-=dt
			if idle_times[i]<0:
				var ch=$Oaspeti.get_child(i)
				if ch.animation=="asteptare":
					gesture(ch,"servire" if ch==host else "vorba")
				idle_times[i]=randf_range(12,21)
		last_actor-=dt
		if last_actor<=0:
			if actor.animation=="asteptare":gesture(actor,"ruga" if seats[0]==3 else "tarot")
			last_actor=randf_range(10,17)

func mix_audio(dt,duel:bool):
	if skip_sound:return
	var shadow=player.position.x < -5.3 and mode not in ["menu","intro"]
	var gain=1.0-exp(-dt*3.1)
	var outside=mode=="intro" and intro<20.2
	var active=mode=="menu" or duel
	var lvl=-62 if mute or not songs or outside else (-25 if shadow else (-48 if active else (-18 if mode=="dialog" else -11)))
	$HanAudio.volume_db=lerpf($HanAudio.volume_db,lvl,gain)
	$Muzica.volume_db=lerpf($Muzica.volume_db,-12 if active and not mute and songs else -62,gain)
	$Mister.volume_db=lerpf($Mister.volume_db,-11 if shadow and not mute and songs else -62,gain)
	if lowpass:lowpass.cutoff_hz=lerpf(lowpass.cutoff_hz,590 if shadow or (mode=="intro" and intro<23.4) else 18900,gain)
