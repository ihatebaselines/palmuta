extends Node3D
# All positions are relative to the table, including the table behind the cellar.
var h
var cups=[]
var plates=[]
var drinks=[]
var first=-1
var glint=OmniLight3D.new()
var stage=""
var start=[]
const REST=Vector3(-.14,.904,-.228)
const EYES=[1.398,1.411,1.40,1.397,1.391,1.405,1.39,1.40]

func setup(game):
	h=game
	h.arena.add_child(self)
	name="Noroc"
	add_child(glint)
	glint.position=Vector3(.034,1.598,.515)
	glint.light_color=Color("ffcd95")
	glint.light_energy=.45
	glint.omni_range=1.42
	glint.light_specular=.48
	var b=h.bar
	for i in 2:
		var saucer=MeshInstance3D.new()
		saucer.mesh=b.saucer.mesh
		add_child(saucer)
		plates.append(saucer)
		var cup=MeshInstance3D.new()
		cup.mesh=b.china.mesh
		add_child(cup)
		cups.append(cup)
		for j in cup.mesh.get_surface_count():
			var base=cup.get_active_material(j)
			if base is ShaderMaterial:
				var liquid=base.duplicate()
				cup.set_surface_override_material(j,liquid)
				drinks.append(liquid)
				break
	clear()

func clear():
	stage=""
	first=-1
	for prop in cups+plates:prop.hide()
	hide()

func position_cup(i,p,angle=0.,bank=0.):
	var item=cups[i]
	item.position=p
	item.basis=Basis(Vector3.RIGHT,angle)*Basis(Vector3.BACK,bank)*Basis(Vector3.UP,PI if i else 0.)

func lift(i,index):
	var p=h.tray[index].position
	h.tray[index].hide()
	plates[i].position=p
	for prop in [cups[i],plates[i]]:prop.show()
	drinks[i].set_shader_parameter("level",1.)
	drinks[i].set_shader_parameter("wave",.52)
	position_cup(i,p)

# A tipsy player catches the rim and has to reach again. Keep the saucer
# planted and never change either choice or take an extra dose.
func reach(index):
	if h.quick_cup or h.motion==2 or h.rival<h.cap*h.mind.STUMBLE[h.seats[0]]:return
	stage="miss"
	h.gestures.arm.target_side=clampf(h.tray[index].position.x*1.3+.12,-.36,.45)
	h.gesture(h.actor,"scapare")
	h.actor.speed_scale=1.
	var cup=h.tray[index]
	var rest=cup.transform
	var side=-1. if rest.origin.x>0. else 1.
	var lean=.15 if h.motion==0 else .06
	var tw=create_tween()
	tw.tween_interval(.17)
	tw.tween_callback(h.cue.bind("ceasca",-10.,.68))
	tw.tween_method(wobble.bind(cup,rest,side,lean),0.,1.,.33)
	await tw.finished
	cup.transform=rest

func wobble(f,cup,rest,side,lean):
	var angle=sin(TAU*f*1.6)*side*lean*(1.-f)
	cup.basis=Basis(Vector3.BACK,angle)*rest.basis
	cup.position=rest.origin+Vector3(.034*angle,.059*absf(angle),0.)

func reserve(index):
	first=index
	show()
	await reach(index)
	stage="reserve"
	lift(1,index)
	h.cue("ceasca",-10.,.79)
	var from=cups[1].position
	await create_tween().tween_method(hold.bind(from),0.,1.,.51).finished
	stage="waiting"

func hold(f,from):
	var p=from.lerp(REST,smoothstep(.0,1.,f))
	p.y+=.076*sin(PI*f)
	position_cup(1,p)

func pose(anim,frame):
	h.actor.play(anim)
	h.actor.pause()
	h.actor.set_frame_and_progress(frame,0.)

func drink_pose():
	# Continue the 3D lift with the opponent's own drinking pose at the lips.
	cups[1].hide()
	pose("ceasca",1)

func toast(player_index,rival_index):
	show()
	h.phase="toast"
	if first<0:await reach(rival_index)
	stage="lifting"
	h.toast.hide()
	h.hud.get_node("Replica").hide()
	# Hold an open-eyed pose. Nicu normally looks away, Cipri already holds a flask.
	var look={0:"nervi",6:"gest"}.get(h.seats[0],"asteptare")
	pose(look,0)
	if h.camera_tween:h.camera_tween.kill()
	lift(0,player_index)
	if first<0:lift(1,rival_index)
	start=[cups[0].position,cups[1].position]
	var y=EYES[h.seats[0]]
	h.camera_tween=h.look_at_point(h.at_table(Vector3(0,y+.006,.816)),h.at_table(Vector3(0,y-.116,-.54)),40.,.57)
	h.cue("ceasca",-11.,.82)
	var tw=create_tween()
	tw.tween_method(raise_cups,0.,1.,.57)
	tw.tween_callback(eye_contact)
	tw.tween_interval(.47)
	tw.tween_method(meet,0.,1.,.285)
	tw.tween_callback(clink)
	tw.tween_method(recoil,0.,1.,.19)
	tw.tween_method(sip,0.,1.,.57)
	tw.tween_interval(.225)
	await tw.finished
	h.idle(h.actor)
	clear()

func second_player(index):
	show()
	stage="second"
	lift(0,index)
	h.cue("ceasca",-10.,.92)
	var tw=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(second_lift.bind(cups[0].position),0.,1.,.49)
	tw.tween_callback(h.cue.bind("Pahar",-6.,1.02))
	tw.tween_method(player_sip,0.,1.,.54)
	await tw.finished
	clear()

func second_lift(f,from):
	var p=from.lerp(contact(0)+Vector3(.046,0,0),f)
	p.y+=.061*sin(PI*f)
	position_cup(0,p)

func player_sip(f):
	var p=(contact(0)+Vector3(.046,0,0)).lerp(Vector3(.018,EYES[h.seats[0]]-.08,.733),smoothstep(.0,.91,f))
	p.x+=.071*sin(smoothstep(.0,.91,f)*PI)
	var tilt=smoothstep(.38,1.,f)
	position_cup(0,p,.945*tilt)
	drinks[0].set_shader_parameter("level",1.-tilt)

func second(index):
	show()
	lift(1,index)
	var tw=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(second_sip.bind(cups[1].position),0.,1.,.72)
	tw.tween_interval(.185)
	await tw.finished
	h.idle(h.actor)
	clear()

func second_sip(f,from):
	if f>.76:
		if cups[1].visible:drink_pose()
		return
	var p=from.lerp(Vector3(-.041,1.13,-.439),f/.76)
	p.y+=.087*sin(PI*f)
	var angle=smoothstep(.54,.91,f)
	position_cup(1,p,-.945*angle)
	drinks[1].set_shader_parameter("level",1.-angle)

func raise_cups(f):
	for i in 2:
		var q=smoothstep(.0 if not i else .105,1.,f)
		var p=start[i].lerp(raised(i),q)
		p.y+=.046*sin(PI*q)
		p.x+=(.056 if not i else -.056)*sin(PI*q)
		position_cup(i,p)

func raised(i):
	return Vector3(-.196,1.18,-.116) if i else Vector3(.156,1.211,.328)

func eye_contact():
	stage="eyes"
	# One small nod rather than a cut. Both cups pause below the face.
	if h.motion==0:
		var tw=create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_property(h.cam,"rotation:x",h.cam.rotation.x-.032,.17)
		tw.tween_property(h.cam,"rotation:x",h.cam.rotation.x,.223)

func contact(i):
	return Vector3(-.041 if i else .041,1.231,.278)

func meet(f):
	stage="meet"
	for i in 2:
		var p=raised(i).lerp(contact(i),f*f)
		p.y+=.011*sin(f*PI)
		position_cup(i,p,0.,(.05 if i else -.05)*sin(f*PI))

func clink():
	for i in 2:h.gestures.waves[h.tray.size()+i].impact(1. if i==0 else -1.)
	stage="clink"
	h.cue("ceasca",1.,1.115)
	for liquid in drinks:liquid.set_shader_parameter("wave",1.56)

func recoil(f):
	for i in 2:
		var p=contact(i)
		p.x+=(-.046 if i else .046)*(1.-pow(1.-f,3.))
		p.y+=.01*sin(f*PI)
		position_cup(i,p,0.,(.083 if i else -.083)*sin(f*PI))

func sip(f):
	if stage!="sip":
		stage="sip"
		h.cue("Pahar",-6.,1.07)
	player_sip(f)
	if f>.61:
		if cups[1].visible:drink_pose()
		return
	var q=smoothstep(.0,.64,f)
	var p=(contact(1)-Vector3(.046,0,0)).lerp(Vector3(-.044,1.144,-.407),q)
	p.x-=.076*sin(q*PI)
	var tilt=smoothstep(.38,1.,f)
	position_cup(1,p,-.945*tilt)
	drinks[1].set_shader_parameter("level",1.-tilt)
