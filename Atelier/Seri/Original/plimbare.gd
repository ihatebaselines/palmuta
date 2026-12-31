extends Node3D

@onready var player: CharacterBody3D = $Jucator
@onready var cam: Camera3D = $Privire
@onready var room: Node3D = $Sala/Hanul
@onready var actor: AnimatedSprite3D = $Sala/Purcar
var yaw := 0.0
var pitch := -0.07
var walk := 0.0
var step := 0.0
var intro := 0.0
var mode := "intro"
var locks := {}
var fx := {}
var free_camera := true

func _ready():
	for cue in ["pas","usa","palma","carte","ceasca","cheie"]:
		fx[cue]=load("res://Sunete/"+cue+".wav")
	$Pasi.stream=fx.pas
	$Pasi.volume_db=-5
	cam.make_current()
	actor.play("asteptare")
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	set_bounds()
	set_walk_camera()

func sound(cue:String,db:=0.0):
	$Efect.stream=fx[cue]
	$Efect.volume_db=db
	$Efect.play()

func wall(x:float,z:float,w:float,d:float) -> CollisionShape3D:
	var c:=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=Vector3(w,2.4,d)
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
			wall(-5.3,z+side,2.73,.19)
		wall(-6.48,z,.16,2.05)
	wall(-5.18,-.83,.5,1.82)
	wall(-6.14,2.46,.65,1.32)
	locks.Baie=wall(-4.035,2.46,.16,1.1)
	locks.Zavor=wall(-4.035,-.83,.16,1.1)
	locks.Intrare=wall(0,3.55,1.15,.16)

func open_door(id:String, instant:=false):
	var door=room.get_node(id)
	if instant:
		door.rotation.y=1.57
		locks[id].disabled=true
		return
	sound("usa")
	var t=create_tween()
	t.tween_property(door,"rotation:y",1.57,.82).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(locks[id].set_deferred.bind("disabled",true))

func _unhandled_input(e):
	if mode=="intro" and (e.is_action_pressed("ui_cancel") or e.is_action_pressed("ui_accept")):
		finish_intro()
		return
	if mode!="walk":return
	if e.is_action_pressed("ui_cancel"):
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		if e is InputEventMouseButton and e.pressed:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		return
	if e is InputEventMouseMotion:
		yaw-=e.screen_relative.x*.00225
		pitch=clamp(pitch-e.screen_relative.y*.00225,-1.27,1.22)
	if (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_E):
		use()

func use():
	if player.position.distance_to(Vector3(0,0,-.55))<2.6 and actor.animation=="asteptare":
		actor.play("ceasca")
		sound("ceasca")
		await actor.animation_finished
		actor.play("asteptare")

func set_walk_camera():
	cam.position=player.position+Vector3(0,1.57+sin(walk)*.015,0)
	cam.rotation=Vector3(pitch,yaw,0)

func finish_intro():
	intro=3.1
	mode="walk"
	player.position=Vector3(0,0,2.52)
	open_door("Intrare",true)
	set_walk_camera()

func _physics_process(dt):
	if mode=="intro":
		var old:=intro
		intro+=dt
		if old<1.01 and intro>=1.01:open_door("Intrare")
		player.position.z=lerpf(7.55,2.52,smoothstep(-.4,3.08,intro))
		walk=(7.55-player.position.z)*8.0
		if walk>step:
			step=walk+6.15
			$Pasi.play()
		set_walk_camera()
		if intro>=3.08:finish_intro()
	elif mode=="walk":
		var v:=Vector3.ZERO
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
			v=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))).normalized()
		player.velocity=v.rotated(Vector3.UP,yaw)*2.65
		player.move_and_slide()
		walk+=player.get_position_delta().length()*8.8
		if walk>step:
			step=walk+6.15
			$Pasi.pitch_scale=randf_range(.9,1.1)
			$Pasi.play()
		set_walk_camera()
