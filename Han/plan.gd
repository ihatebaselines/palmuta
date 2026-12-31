extends Node3D
# Ground and upper levels share a horizontal character controller. The walking
# height is the continuous ramp under each visible stair flight.
@onready var player: CharacterBody3D = $Jucator
@onready var cam: Camera3D = $Privire
@onready var room: Node3D = $Sala/Hanul
@onready var actor: AnimatedSprite3D = $Sala/Purcar
var binds=preload("res://Han/comenzi.gd").new()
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
const CAST_IDS=["Nicu","Robi","Matei","Bora","Purcar","Petrut","Cipri","Mocan"]
const CAST_NAMES=["Nicu","Robi","Matei Ciorbaru","Bogdan Bora","Purcar","Petruț","St. Prinț Moghior Cipri","Mocan"]
var cast_art=[]
var mocan_living:SpriteFrames
var mocan_marked:SpriteFrames

func sync_mocan(marked):
	var art=mocan_marked if marked else mocan_living
	cast_art[7]=art
	if $Bolta/Mocan.sprite_frames!=art:
		$Bolta/Mocan.sprite_frames=art
		idle($Bolta/Mocan)

var seats=[0,2,1]
var opponent="Nicu"
var last_actor := 5.0
var serving:Tween
@onready var host:AnimatedSprite3D=$Oaspeti/Ancuta
@onready var captive:AnimatedSprite3D=$Oaspeti/Petrut

const ORDER=[2,1,0,6,3]
const WITNESSES=[2,1,0,3]
var breeze=preload("res://Han/Gesturi/curent.gd").new()
var gestures=preload("res://Han/Gesturi/gesturi.gd").new()
var aftermath=preload("res://Han/dupa.gd").new()
func seat_guests(day:int):
	var current=ORDER[mini(ORDER.size()-1,day)]
	seats=[current,2,1,3]
	if current not in [0,6]:seats[seats.rfind(current)]=0
	opponent=CAST_NAMES[current]
	for i in 4:
		var ch=[actor,$Oaspeti/Ion,$Oaspeti/Vasile,$Oaspeti/Bora][i]
		ch.show()
		ch.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		ch.sprite_frames=cast_art[seats[i]]
		idle(ch)
		ch.set_frame_and_progress(0,.12*i)
	if aftermath.is_inside_tree():aftermath.sync()

func seat_name(slot):
	if slot=="Bora":return CAST_NAMES[seats[3]]
	if slot=="Ion":return CAST_NAMES[seats[1]]
	if slot=="Vasile":return CAST_NAMES[seats[2]]
	return opponent

func serve():
	if seats[0] in [4,5]:return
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
	for i in 12:
		var sample="res://Sunete/Relicva%d.wav"%i
		if ResourceLoader.exists(sample):fx["Relicva"+str(i)]=load(sample)
	for cue in ["pas","usa","palma","carte","ceasca","cheie","Poc","Gheata"]:
		fx[cue]=load("res://Sunete/"+cue+".wav")
	$Pasi.stream=fx.pas
	$Pasi.volume_db=0
	cam.make_current()
	for id in CAST_IDS.size():
		var original=load("res://Distributie/"+CAST_IDS[id]+".tres")
		cast_art.append(gestures.Frames.build(id,original))
	host.sprite_frames=cast_art[4]
	captive.sprite_frames=cast_art[5]
	mocan_marked=cast_art[7]
	mocan_living=gestures.Frames.living_mocan(load("res://Distributie/Mocan.tres"))
	sync_mocan(false)
	room.get_node("Martor").hide()
	actor.play("asteptare")
	set_bounds()
	for character in [actor,host,$Oaspeti/Ion,$Oaspeti/Vasile,$Oaspeti/Bora,captive]:
		character.animation_finished.connect(idle.bind(character))
	for nm in ["Jetoane","Descantec","Carton","Taina","LaMasa"]:
		fx[nm]=load("res://Sunete/"+nm+".wav")
	for i in 21:
		var b=$Colectie.get_node("Flacon_%02d"%i)
		bottles.append(b)
		basepos.append(b.position)
	aftermath.setup(self)
	var bus=AudioServer.get_bus_index("DinSala")
	if bus>0:lowpass=AudioServer.get_bus_effect(bus,0)
	if not skip_sound:
		$Muzica.volume_db=-65
		$Muzica.play()
	for id in ["Intrare","UsaDoi","Zavor","Baie","Poarta","Arhiva","Dop"]:doors[id]=false
	$Sala/Hanul/Cheia.visible=false

func idle(character):
	if character==actor and mode=="result":return
	character.speed_scale=1.
	character.play("asteptare")

func gesture(character,action:="vorba"):
	if not character.sprite_frames.has_animation(action):return
	character.stop()
	character.speed_scale=.55 if mode=="result" else (.67 if character==actor and mode not in ["intro","walk","menu"] else .93)
	character.play(action)

func _exit_tree():
	for o in [$Semne,$Ecou,$Murmur,$Exterior/Vant,$Muzica,$HanAudio,$Mister,$Fuga,$Pasi,$Efect]:
		if is_instance_valid(o):o.stop()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func sound(cue:String,db:=0.0):
	if skip_sound or mute:return
	$Efect.stream=fx[cue]
	$Efect.volume_db=db
	$Efect.play()

var storey=0.
func wall(x:float,z:float,w:float,d:float)->CollisionShape3D:
	var c:=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=Vector3(w,2.52,d)
	c.position=Vector3(x,storey+1.27,z)
	$Obstacole.add_child(c)
	return c

func lane(x,z,w,d,bottom,height):
	var c=wall(x,z,w,d)
	c.position.y=bottom+height*.5
	c.shape.size.y=height

func set_bounds():
	# Ground floor. Clear central approach to the game and side paths to the bar.
	storey=0.
	wall(0,-5.61,20.,.22)
	wall(0,-4.043,13.421,.854)
	for s in [-1,1]:
		wall(s*10.,-.96,.19,9.23)
		wall(s*5.31,3.588,9.342,.19)
		wall(s*5.61,8.314,8.82,.38)
		wall(s*10.,6,.16,4.85)
		wall(s*1.774,-3.36,.281,.281)
		wall(s*3.13,-4.513,2.71,1.015)
		for x in [3.51,6.42,9.561]:wall(s*x,-4.113,.304,.304)
		for q in [-1,1]:lane(7.85*s+q,-1.99 if s<0 else -1.47,.182,4.887 if s<0 else 5.927,0,5.01)
	wall(-1.3,5.99,.18,4.86)
	wall(-5.76,4.22,5.961,.821)
	wall(3.31,4.284,.221,1.52)
	wall(3.31,7.53,.221,1.457)
	wall(9.46,5.94,.188,4.61)
	wall(6.513,7.702,6.011,1.241)
	wall(6.413,3.849,5.933,.382)
	wall(0,-2.323,3.92,1.49)
	wall(-3.241,-2.07,2.028,.938)
	wall(2.78,-2.901,1.568,.722)
	wall(-5.4,-2.913,1.904,1.368)
	for p in [Vector2(-2.919,.749),Vector2(2.931,.427),Vector2(5.571,-1.017),Vector2(5.481,1.467)]:
		wall(p.x,p.y,1.64,1.738)
	wall(0,.14,1.31,1.55)
	wall(0,1.095,.51,.5)
	locks.Intrare=wall(0,3.584,1.317,.14)
	wall(0,8.323,2.41,.138)
	for z in [1.579,3.354]:lane(-6.951,z,5.97,.151,-3.206,4.213)
	# An open gallery above, reachable by either flight.
	storey=3.6
	for s in [-1,1]:
		wall(s*3.39,-4.317,6.772,.168)
		wall(s*9.39,-4.314,1.219,.17)
	wall(11.,-4.414,2.115,.181)
	wall(12,-6.43,.178,4.224)
	for k in 8:
		var x=-10.5+3*k
		for s in [-1,1]:wall(x+1.067*s,-8.408,.899,.225)
		wall(x-1.5,-11.19,.13,5.686)
		var rid="UsaDoi" if k==1 else "Usa"+str(k+1)
		var bid="Dus"+str(k+1)
		locks[rid]=wall(x,-8.401,1.282,.156)
		locks[bid]=wall(x-.74,-14.,1.129,.156)
		doors[rid]=false
		doors[bid]=false
		var side=1. if k%2==0 else -1.
		var bed_z=[10.37,10.64,11.63,10.916,11.252,10.457,10.64,11.42][k]
		wall(x+.851*side,-bed_z,1.234 if k in [2,5] else 1.08,2.14)
		wall(x-side*1.147,-10.321,.456,2.04)
		wall(x+.642,-13.477,1.264,.658)
		wall(x-1.397,-14.,.209,.181)
		wall(x+.661,-14.,1.685,.181)
		wall(x-1.5,-15.966,.126,3.934)
		wall(x-1.132,-15.271,.609,.984)
		wall(x+.908,-16.618,.908,1.911)
		wall(x-1.05,-17.234,.485,.694)
		if k:wall(x,-17.84,3.,.193)
	wall(12,-13.122,.164,9.614)
	for s in [-1,1]:
		wall(-10.5+1.17*s,-17.84,.668,.188)
		wall(-10.5+2*s,-19.7,.158,3.88)
	wall(-10.5,-21.557,4,.214)
	wall(-10.5,-20.808,2.94,.97)
	locks.Arhiva=wall(-10.5,-17.84,1.68,.17)
	wall(-9.99,-2.11,.212,4.83)
	wall(-11.,.228,2.118,.194)
	wall(-12.,-4.961,.154,7.063)
	wall(-12.,.022,.162,.369)
	for z in [.637,-2.39]:wall(-13.748,z,3.54,.195)
	wall(-15.065,-.83,.946,3.03)
	locks.Zavor=wall(-12.002,-.83,.129,1.247)
	# Cellar. Geometry upstairs does not influence this floor.
	storey=-3.2
	wall(-10.98,1.366,2.296,.196)
	wall(-14.85,1.343,2.292,.199)
	wall(-12.21,1.343,.426,.199)
	wall(-14,-1.071,4.072,.2)
	for a in [-16.,-12.]:wall(a,.126,.184,2.44)
	wall(-15.251,.095,.941,1.904)
	wall(-12.79,-.477,.512,.728)
	wall(-14.205,2.46,.932,1.518)
	wall(-16,2.469,.195,2.308)
	for z in [1.61,3.31]:wall(-12,z,.188,.512)
	wall(-16.,3.55,8.11,.187)
	wall(-3.496,3.55,13.13,.187)
	wall(-20,10.71,.19,14.46)
	wall(3,10.71,.19,14.46)
	locks.Baie=wall(-12.01,2.46,.135,1.223)
	for z in [7.109,10.7,14.365]:
		for i in 7:wall(-19.886+3.78*i,z,.576,.574)
	wall(-18.663,10.553,2.111,13.291)
	for x in [-14.954,-5.01]:
		for z in [5.192,8.742,12.583,16.379]:
			if x==-14.954 and z==16.379:continue
			wall(x,z,1.209,1.261)
	wall(1.523,8.543,1.884,1.882)
	for z in [5.153,12.081]:
		wall(1.563,z,1.805,1.66)
		wall(1.281,z+1.658,1.45,.89)
	wall(-6.962,4.032,3.624,.654)
	wall(.872,17.356,1.838,.684)
	for x in [-17.2,-4.084,-.6]:wall(x+.92,4.319,2.71,.894)
	for z in [6.082,10.293,14.504]:
		wall(-2.482,z,1.789,1.789)
		for off in [-1,1]:wall(-2.482,z+1.241*off,.419,.416)
	wall(-7.474,8.818,.59,.59)
	wall(-12.94,13.22,.69,.686)
	wall(-11,16.763,3.697,1.802)
	wall(-15,17.41,2.28,.66)
	wall(-13.959,17.843,12.114,.193)
	wall(-1.511,17.843,9.127,.193)
	locks.Dop=wall(-7,17.824,1.79,.16)
	for s in [-1,1]:wall(-7+s*2,19.812,.17,4.102)
	wall(-7,21.72,4,.17)
	wall(-7,21.2,2.1,.81)
	storey=0.
	lanterns()

var nearby=[]
func lanterns():
	preload("res://Han/argint.gd").new().setup(self)
	nearby=$Lampi.get_children()

func pool(p,col,energy,reach):
	var light=OmniLight3D.new()
	add_child(light)
	light.position=p
	light.light_color=col
	light.light_energy=energy
	light.light_specular=.32
	light.omni_range=reach
	light.light_cull_mask=3
	nearby.append(light)

func door(id:String,opened:bool,instant:=false):
	if door_tweens.has(id):door_tweens[id].kill()
	var node=room.get_node(id)
	var angle=(-1.55 if id=="Dop" or id.begins_with("Usa") else 1.55) if opened else .0
	doors[id]=opened
	var wheel=node.get_node("RoataZavor") if id=="Dop" else null
	var turning=wheel!=null and not instant and opened
	if id in locks:locks[id].set_deferred("disabled",opened and not turning)
	var slide=id.begins_with("Dus")
	if slide:angle=-10.5+(int(id.substr(3))-1)*3.-.74+.5495+(1.126 if opened else 0.)
	if instant:
		if wheel:wheel.rotation.z=PI*.61 if opened else .0
		if slide:node.position.x=angle
		else:node.rotation.y=angle
		return
	sound("Taina" if id in ["Arhiva","Dop"] else "usa")
	var tw=create_tween()
	door_tweens[id]=tw
	if turning:
		tw.tween_property(wheel,"rotation:z",-.095,.11).set_trans(Tween.TRANS_SINE)
		tw.tween_property(wheel,"rotation:z",PI*.636,.66).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_callback(sound.bind("cheie",-5.))
		tw.tween_property(wheel,"rotation:z",PI*.61,.12).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(sound.bind("usa",-4.))
	if opened:
		tw.tween_callback(breeze.draft.bind(node.global_position))
		if id in ["Dop","Baie"]:tw.tween_callback(breeze.powder.bind(id))
	tw.tween_property(node,"position:x" if slide else "rotation:y",angle,.89 if wheel else .75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if turning:tw.tween_callback(locks[id].set_deferred.bind("disabled",true))
	elif wheel:tw.tween_property(wheel,"rotation:z",0.,.39).set_trans(Tween.TRANS_SINE)


func at(x:float,z:float)->float:
	var start=.34 if x<0 else 1.38
	if absf(absf(x)-7.85)<1.02 and z>=-4.354 and z<=start+.03 and player.position.y>-.6:
		return 3.6*clampf((start-z)/(4.35+start),0.,1.)
	if z>1.543 and z<3.367 and x< -4.071 and x>=-9.769 and player.position.y<1.6:
		return -3.2*clampf((-x-4.1)/5.63,0.,1.)
	if player.position.y>2.91 or z< -5.67:return 3.6
	if player.position.y< -2.91 or (x< -9.72 and z>1.399):return -3.2
	return 0.

var view_angle=67.
var sensitivity=1.
var drift=0.
var motion=0
var stumble_in=3.15
var slip=0.
var foot_side=1.
var stumble_speed=1.
var recover=0.

func footing(dt,moving):
	var weight=smoothstep(.64,.99,balance_loss)
	if moving and weight>0.:stumble_in-=dt*(.5+.64*weight)
	if stumble_in<=0. and moving:
		stumble_in=5.28-1.42*weight+.53*cos(t)
		foot_side=-foot_side
		recover=.78
		sound("pas",-7.)
	recover=maxf(0.,recover-dt)
	var u=1.-recover/.78
	slip=weight*(smoothstep(0.,.26,u)*(1.-smoothstep(.26,.65,u))-.25*sin(PI*smoothstep(.58,1.,u)))
	stumble_speed=1.-.49*slip

func trip_camera(view):
	var amount=slip*[1.,.36,0.][motion]
	view.position.y-=.187*amount
	view.rotation.x-=.162*amount
	view.rotation.z+=.122*foot_side*amount

func walk_camera():
	cam.position=player.position+Vector3(0,1.57+sin(walk)*.013,0)
	cam.rotation=Vector3(pitch+.019*drift*drift*sin(t*2.39),yaw+(PI if mode=="walk" and binds.held(KEY_C) else 0.)+.034*drift*drift*sin(t*1.9),.056*drift*drift*sin(1.7*t))
	cam.fov=view_angle
	trip_camera(cam)

# Steering is gameplay, independent of head bob and the screen filters.
var balance_loss=0.
func stagger(seconds:float)->float:
	var amount=balance_loss
	var lean=smoothstep(.35,1.,amount)
	var lurch=smoothstep(.72,1.,amount)
	var stride=sin(seconds*2.15+.66*sin(seconds*1.14))
	return lean*(.55*stride+.195*sin(seconds*4.82)) + lurch*(.35*sin(.98*seconds)+.24*stride*stride*stride)+foot_side*slip*.46

func move_player():
	var v:=Vector3.ZERO
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		v=Vector3(float(binds.held(KEY_D))-float(binds.held(KEY_A)),0,float(binds.held(KEY_S))-float(binds.held(KEY_W))).normalized()
	footing(get_physics_process_delta_time(),v.length_squared()>.0)
	var sway=stagger(t)
	player.velocity=v.rotated(Vector3.UP,yaw+sway)*stumble_speed*(3.85 if binds.held(KEY_SHIFT) else 2.43)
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
	var destination=Transform3D(Basis.IDENTITY,from).looking_at(target)
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam,"global_transform",destination,seconds)
	tw.tween_property(cam,"fov",fov,seconds)
	return tw

var lighting=preload("res://Han/lumini.gd").new()
var stair_glow=0.
func fx_tick(dt):
	t+=dt
	# Stay dark through the railing. Raise the practical lights when the player enters the stairwell.
	var offset=absf(player.position.z-2.46)
	var entry=(1.-smoothstep(.41,1.12,offset))*smoothstep(3.14,6.43,-player.position.x)
	var level=player.position.y
	var below=1.-smoothstep(-2.87,-.08,level)
	var glow=maxf(entry*(1.-smoothstep(.0,1.46,level)),below)
	stair_glow=lerpf(stair_glow,glow,1.-exp(-4.2*dt))
	$ScaraJos.light_energy=lerpf(.14,3.4,stair_glow)
	$Pivnita.light_energy=lerpf(.12,1.27,stair_glow)
	lighting.tick(dt,below,stair_glow)
	$Vizeta.light_energy=.05+.42*pow(maxf(0,sin(t*1.37)),4)
	captive.position.y=(4.882 if captive.position.z<0 else -2.162)+.004*sin(t*2.9)
	room.get_node("Cheia").position.y=1.425+.024*sin(t*2.4)
	room.get_node("Cheia").rotation.y=.3*sin(t*1.5)
	for i in bottles.size():
		var b=bottles[i]
		if i==display:b.rotation.y=cam.rotation.y+(.26+.095*sin(t*1.67) if i==21 else .39*sin(t*1.67))
		elif i>=16 and i!=22:
			b.position.y=basepos[i].y+.031+.022*sin(2*t+i)
			b.rotation.y=PI+.27*sin(t+i)
	if mode in ["walk","menu"] or (mode=="intro" and intro>23):
		for i in 3:
			idle_times[i]-=dt
			if mode!="walk" and idle_times[i]<0:
				var ch=$Oaspeti.get_child(i)
				if ch.animation=="asteptare":
					gesture(ch,"servire" if ch==host else "vorba")
				idle_times[i]=randf_range(12,21)
		last_actor-=dt
		if last_actor<=0:
			if actor.animation=="asteptare":gesture(actor,"ruga" if seats[0]==3 else "tarot")
			last_actor=randf_range(10,17)

var mix_left=0.
const CROSSFADE=1.65
func mix_audio(dt,duel:bool):
	if skip_sound:return
	if not songs or mute:
		$Semne.stop()
		$Ecou.stop()
		mix_left=0.
	var gain=1.0-exp(-dt*3.1)
	var active=mode=="menu" or duel
	if mode=="intro" and intro<0:return
	var target_db=(-19. if $Semne.playing else -11.) if active and not mute and songs else -62.
	if mix_left>0. and active:
		if not $Muzica.stream_paused:mix_left=maxf(0.,mix_left-dt)
		var arc=mix_left/CROSSFADE*PI*.5
		$Muzica.volume_db=target_db+linear_to_db(maxf(.001,cos(arc)))
		$Ecou.volume_db=target_db+linear_to_db(maxf(.001,sin(arc)))
		if mix_left<=0.:$Ecou.stop()
	else:
		if mix_left>0.:
			$Ecou.stop()
			mix_left=0.
		$Muzica.volume_db=lerpf($Muzica.volume_db,target_db,gain)
		if not active and mode!="intro" and $Muzica.playing and $Muzica.volume_db< -54.:
			$Muzica.stop()
