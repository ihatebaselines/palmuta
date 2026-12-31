extends SceneTree
# Controlled local session. Camera and progression are staged for repeatable
# shots. Normal inputs, aiming, collision shapes and save format are used.
var h
var l
var cat
var errors=0
var save_mode=true

func _init():call_deferred("go")
func check(v,s):
	if not v:
		errors+=1
		printerr("FAIL ",s)

func pause_for(sec):
	await create_timer(sec).timeout

func shot(tag):
	print("TAKE ",tag," ",Engine.get_process_frames())
	if not save_mode or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
	img.resize(670,377,Image.INTERPOLATE_LANCZOS)
	img.save_jpg("res://Atelier/Bolta/verifica_"+tag+".jpg",.94)

func key(k,down=true):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=down
	h._unhandled_input(e)

func look(p,dest):
	var dir=(dest-(p+Vector3.UP*1.57)).normalized()
	h.travel_to(p,atan2(-dir.x,-dir.z),asin(dir.y))
	await pause_for(.17)

func aim(p,k):
	await look(p,h.TARGETS[k][0])
	if h.target!=k:print("ATTEMPT ",k," ",h.player.position," ",h.cam.rotation," ",h.cam.position," ",h.mode," ",h.TARGETS[k]," ",l.can_use(k)," ",h.details.available(k))
	check(h.target==k,"aiming at "+k+" got "+h.target)
	if h.target==k:key(KEY_E)
	else:h.meet(k)

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	OS.set_environment("PALMUTA_TEST","1")
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	# Ignore unscripted pointer motion during offscreen capture.
	h.set_process_unhandled_input(false)
	h.profile="user://test-ragaz.cfg"
	h.save_enabled=true
	h.finish_intro()
	l=h.leisure
	cat=h.breeze.cat
	h.data.friendship.trust=60
	h.motion=0
	h.skip_sound=false
	h.mute=false
	h.songs=false
	seed(43)
	l.objects.rng.seed=1804
	l.rng.seed=159
	h.data.friendship.nemesis=2
	h.data.friendship.temper=0
	h.view_angle=51.
	h.door("Intrare",true,true)
	await aim(Vector3(1.63,0,6.14),"Pian")
	await pause_for(.64)
	check(h.mode=="pian","piano mode")
	key(KEY_A)
	await pause_for(.14)
	key(KEY_F)
	await pause_for(.15)
	check(l.piano.held.size()==2 and (l.piano.voices[0].playing or DisplayServer.get_name()=="headless"),"polyphony")
	await shot("Pian")
	for i in 25:
		var obj=l.piano.keys[i][1]
		var pixel=h.cam.unproject_position(obj.global_position)
		var k=l.piano.pick(pixel)
		check(k==i,"mouse key %d got %d"%[i,k])
	key(KEY_F,false)
	key(KEY_A,false)
	key(KEY_TAB)
	key(KEY_K)
	await pause_for(.57)
	check(l.piano.held[KEY_K][0]==24,"second octave")
	key(KEY_ESCAPE)
	check(h.mode=="walk" and l.piano.held.is_empty(),"exit")
	h.view_angle=42.
	await aim(Vector3(1.32,0,.29),"Zar1")
	await pause_for(.23)
	await shot("Zaruri")
	await pause_for(2.4)
	print("ROLL ",l.objects.last_roll," ",l.objects.dice[0].position," ",l.objects.dice[1].position)
	check(l.objects.last_roll.size()==2,"dice settled")
	await shot("RezultatZaruri")
	await aim(Vector3(1.41,0,.05),"Taburet3")
	await pause_for(.44)
	check(h.mode=="asezat","seated")
	key(KEY_Z)
	await pause_for(.54)
	h.cam.rotation.y=h.details.current_seat
	var down=h.create_tween().set_trans(Tween.TRANS_SINE)
	down.tween_property(h.cam,"rotation:x",-1.253,.62)
	await pause_for(1.87)
	await shot("Poala")
	await pause_for(.94)
	check(l.pet.lap_time>2. and cat.position.distance_to(l.pet.lap.position)<.4,"cat lap")
	key(KEY_E)
	check(not l.pet.lap.visible and h.mode=="walk","stand")
	h.view_angle=53.
	await aim(Vector3(-.72,0,1.58),"Fitil0")
	await pause_for(.25)
	check("Fitil0" in h.data.unlit and l.ninth.unlocked(),"entry condition")
	await shot("FaraFlacara")
	await pause_for(.75)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	l.sync()
	check(l.pet.dislike()==2 and l.ninth.unlocked(),"persist")
	key(KEY_E)
	check(not l.ninth.unlocked(),"relight")
	key(KEY_E)
	h.travel_to(Vector3(9.875,3.6,-6.43),-PI/2.,-.114)
	await pause_for(.44)
	await shot("Usa9")
	await aim(Vector3(10.215,3.6,-6.43),"Noua")
	await pause_for(.86)
	check(l.ninth.inside(),"enter")
	await shot("Camera9")
	await pause_for(.78)
	await aim(l.ninth.CENTER+Vector3(0,0,.27),"Jurnal9")
	await pause_for(1.21)
	await shot("Registru9")
	await aim(l.ninth.CENTER+Vector3(0,0,.34),"Iesire9")
	await pause_for(.78)
	check(h.mode=="walk" and not l.ninth.inside(),"exit")
	await look(Vector3(0,0,2.38),h.TARGETS.Purcar[0])
	key(KEY_G)
	await pause_for(.15)
	await shot("Aruncare")
	await pause_for(.36)
	check(l.objects.hits==1,"card impact")
	await shot("Tinta")
	cat.position=Vector3(-1.39,.006,.743)
	cat.rest()
	cat.settle=4.
	h.travel_to(Vector3(-1.41,0,2.71),0.,-.88)
	await pause_for(.4)
	key(KEY_G)
	h.view_angle=44.
	await pause_for(.53)
	h.travel_to(Vector3(-2.024,0,2.37),-.69,-1.039)
	var played=false
	for i in 110:
		await process_frame
		if l.pet.playing and l.pet.taps>0:
			played=true
			await shot("Vanatoare")
			break
	check(played,"cat vs dropped card")
	await pause_for(.94)
	cat.position=cat.HEARTH
	cat.rest()
	cat.settle=6.
	h.data.alcohol=74
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	h.message_time=0.
	l.pet.talk_at=0.
	await pause_for(.51)
	check("Mița" in h.toast.get_node("Text").text,"talk")
	await shot("MitaVorbeste")
	await pause_for(1.34)
	h.data.rest=true
	h.data.day=1
	h.person="Pat1"
	await h.sleep_now()
	check(l.last_wake!=1 and h.data.alcohol==0 and l.pet.in_bed,"morning")
	await pause_for(.53)
	await shot("Dimineata")
	await pause_for(1.25)
	print("MORNING ",h.target," ",l.last_wake," ",cat.position," ",h.player.position)
	check(h.target=="Mita","pet in bed")
	h.travel_to(Vector3(0,0,2.14),0.,-.042)
	await pause_for(.65)
	check(not l.pet.in_bed,"back to hearth")
	h.data.friendship.trust=80
	h.preview_duel(2,false)
	await pause_for(.8)
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	await pause_for(4.5)
	h.me=roundi(h.own_cap*.92)
	h.refresh_meter()
	h.split_time=-1.
	h.war.leader=0
	h.war.reset_round()
	h.valid=false
	h.gestures.slip_at=-5.
	l.next_hiccup=h.t
	await pause_for(.1)
	check(l.jerk().length()>10.,"hiccup")
	await shot("Sughit")
	await pause_for(.85)
	h.duel_no=1
	h.cam.position=Vector3(0,1.495,1.58)
	h.cam.look_at(Vector3(0,1.135,.009))
	h.cam.fov=44.
	var count=h.war.piles[1].size()
	h.new_hand()
	await pause_for(.26)
	await shot("SomnMasa")
	check(l.nodded,"doze between hands")
	await pause_for(3.25)
	await shot("Furt")
	check(l.pet.last_theft and h.war.piles[1].size()==count-1 and h.war.piles[0].size()+h.war.piles[1].size()==52,"one stolen card, deck conserved")
	await pause_for(1.59)
	check(h.mode=="dialog" and h.phase=="offer","return to offer")
	h.finish_sparring(false)
	await pause_for(.32)
	h.queue_free()
	await process_frame
	await pause_for(.67)
	print("RAGAZ errors ",errors)
	quit(1 if errors else 0)
