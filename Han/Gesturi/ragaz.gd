extends RefCounted

var wood=preload("res://Han/Gesturi/tamplarie.gd").new()
var piano=preload("res://Han/Gesturi/pian.gd").new()
var ninth=preload("res://Han/Gesturi/noua.gd").new()
var objects=preload("res://Han/Gesturi/zaruri.gd").new()
var pet=preload("res://Han/Gesturi/nazuri.gd").new()
var h
var wicks={}
var furniture={}
var seats={}
var next_hiccup=0.
var hiccup_at=-10.
var nodded=false
var rng=RandomNumberGenerator.new()
var last_wake=0

func setup(game):
	h=game
	rng.randomize()
	pet.setup(h,wood)
	piano.setup(h,wood)
	ninth.setup(h,wood)
	for key in ninth.candles:furniture[key]=true
	objects.setup(h,wood)
	for key in ["Pian","Noua","Iesire9","Jurnal9","Zar1","Zar2"]:furniture[key]=true
	# Stools on the open side of the tables. Cipri takes the left front one.
	for j in 4:
		var key="Taburet"+str(j)
		var point=Vector3(-2.15 if j<2 else 2.15,.502,.745 if j%2==0 else .051)
		h.TARGETS[key]=[point,1.98,""]
		seats[key]=h.details.TABLES[0 if j<2 else 1]
		furniture[key]=true
	h.TARGETS.Scaun[0]=Vector3(0,.5,1.082)
	# Isolate the existing batched flames per game. Only reachable wicks
	# become targets, never chandeliers or the prisoner's side of a wall.
	var backup=[[],[],[]]
	if DisplayServer.get_name()=="headless":
		# The dummy rendering driver drops instance transforms.
		for pt in h.details.WICKS.POZITII:
			backup[0 if pt[1]<0 else (1 if pt[1]<3.2 else 2)].append(Vector3(pt[0],pt[1]+.044,pt[2]))
	for group in 3:
		var batch=h.details.get_node("Fitile"+str(group))
		batch.multimesh=batch.multimesh.duplicate()
		var mm=batch.multimesh
		for i in (backup[group].size() if backup[group] else mm.instance_count):
			var coordinate=Transform3D(Basis.IDENTITY,backup[group][i]) if backup[group] else mm.get_instance_transform(i)
			var pos=batch.to_global(coordinate.origin)
			if not ((pos.y>.5 and pos.y<1.6) or (pos.y>4. and pos.y<5.4) or (pos.y< -1.3 and pos.y> -2.7)):continue
			if pos.x< -12. and pos.y>3.:continue
			var key="Fitil0" if group==1 and i==0 else "Fitil%d_%d"%[group,i]
			var lamp=h.get_node("Sala/Lumanare") if key=="Fitil0" else wood.lamp(h,pos+Vector3.UP*.044,"ffa353",.28,.884)
			wicks[key]=[mm,i,coordinate,lamp]
			h.TARGETS[key]=[pos-Vector3.UP*.064,1.98,""]
			furniture[key]=true
	sync()

func sync():
	for key in wicks:
		var w=wicks[key]
		var lit=key not in h.data.unlit
		if w[0].instance_count>w[1]:w[0].set_instance_transform(w[1],w[2] if lit else Transform3D(Basis.IDENTITY,Vector3(0,-95.,0)))
		w[3].visible=lit
	ninth.tick()

func can_use(k):
	if not furniture.has(k):return true
	if h.data.lost:return false
	if k=="Noua":return ninth.unlocked() and h.player.position.z> -8.34
	if k in ["Iesire9","Jurnal9"] or k in ninth.candles:return ninth.inside()
	if k=="Pian":return h.player.position.z>3.74
	if k in wicks:
		var pt=h.TARGETS[k][0]
		if pt.y>3.8 and pt.z< -14.:return h.player.position.z< -14. and absf(h.player.position.x+10.5)<1.5
		if pt.y>3.8 and pt.z< -8.4:
			if h.player.position.z> -8.46 or h.player.position.z< -13.94:return false
			if floori((pt.x+12.)/3.)!=floori((h.player.position.x+12.)/3.):return false
		if pt.z>18. and not h.doors.Dop:return false
		return true
	if k=="Taburet0" and h.aftermath.guest.visible:return false
	return absf(h.player.position.y)<.2 and h.player.position.z<3.51

func label(k):
	match k:
		"Noua":return pet.social.local("Intră în camera 9","Enter room 9")
		"Iesire9":return pet.social.local("Înapoi pe coridor","Back to the landing")
		"Jurnal9":return pet.social.local("Citește registrul","Read the guest book")
		"Pian":return pet.social.local("Cântă la pian","Play the piano")
		"Zar1","Zar2":return pet.social.local("Aruncă zarurile","Roll the dice")
	if k in seats:return pet.social.local("Pe taburet","Sit on stool")
	if k in h.data.unlit:return pet.social.local("Aprinde lumânarea","Light the candle")
	return pet.social.local("Stinge lumânarea","Blow out the candle")

func act(k):
	if not can_use(k):return
	if k in wicks or k in ninth.candles:
		var lit=k in h.data.unlit
		if lit:h.data.unlit.erase(k)
		else:h.data.unlit.append(k)
		h.cue("Relicva2" if lit else "pas",-16.,1.32 if lit else .85)
		sync()
		h.commit()
		if k=="Fitil0" and not lit:
			h.say(pet.social.local("Mița privește spre etaj. După opt mai încape o ușă.","Mița looks upstairs. There’s space for one more door past eight.") if ninth.unlocked() else pet.social.local("Pe sfeșnic scrie „Mița   ◆   60   ◆   IX”.","The holder reads “Mița   ◆   60   ◆   IX”."),4.)
	elif k in objects.NAMES:objects.roll()
	elif k in seats:h.details.sit(h.TARGETS[k][0],seats[k])
	elif k=="Pian":piano.enter()
	else:ninth.use(k)

func handle(e):
	if h.mode=="pian":
		piano.handle(e)
		return true
	if not e is InputEventKey or not e.pressed or e.echo:return false
	if h.mode=="asezat" and e.physical_keycode==KEY_Z and h.cam.position.distance_to(objects.PLACE)<2.:
		objects.roll()
		return true
	if e.physical_keycode==KEY_G and h.mode in ["walk","asezat"] and not h.game_view and not h.data.lost and absf(h.player.position.y)<.2 and h.player.position.z<3.53:
		objects.throw_card()
		return true
	return false

func pet_voice(speed):
	h.cue("Mieunat",-5.,speed)

func tick(dt):
	piano.tick(dt)
	ninth.tick()
	for key in wicks:
		var light=wicks[key][3]
		light.visible=key not in h.data.unlit and light.position.distance_squared_to(h.cam.position)<12.
	if h.mode=="slap" and h.split_time<0 and h.alcohol_level()>=.45 and h.t>=next_hiccup and h.t-h.gestures.slip_at>1.3:
		hiccup_at=h.t
		next_hiccup=h.t+rng.randf_range(4.2,8.5)
		h.cue("Sughit",-5.,rng.randf_range(.89,1.08))

func jerk():
	var d=h.t-hiccup_at
	if h.mode!="slap" or d<0. or d>.46:return Vector2.ZERO
	return Vector2(16.,-59.)*sin(d*20.)*exp(-d*7.)*[1.,.36,0.][h.motion]

func drowsy():
	return not nodded and h.duel_no>=2 and h.alcohol_level()>=.85 and not h.quick_cup and not h.final_hand and h.game_view

func doze():
	nodded=true
	h.mode="transition"
	h.dialog.hide()
	h.cards.hide()
	h.picks.hide()
	h.labels_off()
	if h.camera_tween:h.camera_tween.kill()
	var before=h.cam.global_transform
	h.say(pet.social.local("Închid ochii doar o secundă…","Just resting my eyes…"),1.95)
	var low=before.translated_local(Vector3(0,-.32,-.32)*[1.,.32,0.][h.motion])
	low.basis=before.basis*Basis(Vector3.RIGHT,-.49*[1.,.32,0.][h.motion])
	var tw=h.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(h.cam,"global_transform",low,.57)
	tw.parallel().tween_method(eyelids,0.,1.,.61)
	tw.tween_callback(h.cue.bind("Poc",-15.,.75))
	tw.tween_interval(1.68)
	tw.tween_property(h.cam,"global_transform",before,.47)
	tw.parallel().tween_method(eyelids,1.,0.,.39)
	await tw.finished
	eyelids(0.)

func eyelids(value):
	h.film.set_shader_parameter("pleoapa",value)

func morning(original):
	last_wake=original
	if h.alcohol_level()>=.75 and not h.locked_inside():
		# Never take a quest room, an occupied bed or another player's slot.
		var places=[1,3,4,5,6]
		places.erase(original)
		last_wake=places[rng.randi_range(0,places.size()-1)]
	h.data.unlit.clear()
	sync()
	return last_wake

func bed_view(n):
	var side=1. if n%2==1 else -1.
	var p=h.TARGETS["Pat"+str(n)][0]
	var eye=Vector3(p.x-.988*side,3.6,p.z+.776)
	if not h.locked_inside():h.door(h.room_id(n),true,true)
	if h.data.friendship.get("trust",20)>=40:pet.sleep_on(n)
	h.player.position=eye
	h.yaw=-.95*side
	h.pitch=-.54
	h.walk_camera()
