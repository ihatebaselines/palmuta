extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(cond,label):
	if not cond:
		errors+=1
		printerr("FAIL ",label)
func shot(tag):
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.94)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.motion=0
	h.skip_sound=false
	h.mute=false
	h.songs=true
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	var g=h.gestures
	check(h.breeze.paintings.size()==4 and h.breeze.drapes.size()==4,"cloth/portraits")
	await create_timer(.76).timeout
	check(g.bartender.current!=null and g.bartender.get_bone_count()==5,"polish glass")
	await shot("Lustru")
	h.gesture(h.host,"toarna")
	await create_timer(.76).timeout
	check(g.bartender.current!=null and h.host.frame==1,"pour glass")
	await shot("Toarna")
	h.gesture(h.host,"carpa")
	await create_timer(.50).timeout
	check(g.bartender.current!=null and h.host.layers==0,"wipe bar")
	await shot("Carpa")
	h.idle(h.host)
	check(h.host.layers!=0 and g.bartender.current==null,"bar clear")
	g.scene_clock=12.
	h.travel_to(Vector3(-3.59,0,-.18),1.,-.51)
	await create_timer(.32).timeout
	await shot("Vatra")
	h.travel_to(Vector3(-5.09,0,-.045),.16,-.71)
	await create_timer(.2).timeout
	await shot("Pisica")
	var cat=h.breeze.cat
	cat.mind.rng.seed=121
	check(cat.state==cat.SLEEP and cat.player.current_animation=="Somn","cat sleep")
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	await create_timer(.32).timeout
	check(h.target=="Mita" and cat.state==cat.SLEEP,"pet prompt")
	var eye=h.cam.global_transform
	var key=InputEventKey.new()
	key.pressed=true
	key.physical_keycode=KEY_E
	h._unhandled_input(key)
	await create_timer(1.38).timeout
	check(h.mode=="mita" and cat.hand.visible and cat.player.current_animation=="Alint" and cat.purr.playing,"pet E")
	await shot("Alint")
	await create_timer(2.48).timeout
	check(h.mode=="walk" and cat.state==cat.SLEEP and not cat.hand.visible and h.cam.global_transform.is_equal_approx(eye),"pet done")
	h.use()
	await create_timer(.73).timeout
	cat.end_pet()
	await create_timer(.53).timeout
	check(h.mode=="walk" and not cat.purr.playing and not cat.hand.visible,"pet cancelled")
	h.travel_to(Vector3(-4.96,0,-.52),2.82,-.4)
	await create_timer(2.07).timeout
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	await create_timer(.07).timeout
	await shot("Mita")
	check(cat.state==cat.STARTLED,"cat wake")
	h.travel_to(Vector3(-4.2,0,.33),.82,-.63)
	await create_timer(.49).timeout
	check(cat.state==cat.RUN and cat.player.current_animation=="Goana","cat run")
	h.cam.look_at(cat.global_position+Vector3.UP*.15)
	await shot("Goana")
	check(cat.inertia.joints.size()==10 and absf(cat.inertia.swing)+absf(cat.inertia.turn)>.002,"tail and bell")
	h.travel_to(Vector3(-2.87,0,2.25),0.,-.19)
	await create_timer(1.47).timeout
	check(cat.state==cat.HIDE,"cat hide")
	g.scene_clock=2.7
	g.clink()
	await create_timer(.63).timeout
	check(g.toast_pair.visible and g.toast_pair.frame==1 and g.pair.size()==2,"clink")
	await shot("Prieteni")
	await create_timer(1.13).timeout
	check(not g.toast_pair.visible and g.cast[1].layers!=0 and g.cast[6].layers!=0,"clear cups")
	h.travel_to(Vector3(-10.52,3.6,-15.88),1.57,.14)
	await create_timer(.52).timeout
	var cloth=h.breeze.drapes[0][0]
	check(not cloth.get_bone_pose_position(1).is_equal_approx(cloth.get_bone_rest(1).origin),"wind")
	await shot("Perdea")
	var panel=h.breeze.drapes[0][1][0]
	check(panel.upper.distance_to(panel.hem)>.0005,"cloth lag")
	h.motion=2
	await create_timer(.11).timeout
	check(cloth.get_bone_pose_position(1).is_equal_approx(panel.anchor),"wind off")
	h.motion=0
	h.travel_to(Vector3(.56,0,2.4),1.,-.51)
	await create_timer(11.9).timeout
	check(cat.state==cat.SLEEP and cat.position.distance_to(cat.HEARTH)<.02,"cat back")
	cat.next_trip=0.
	await create_timer(.76).timeout
	check(cat.state==cat.WANDER and cat.player.current_animation=="Pas","cat AI")
	h.travel_to(Vector3(-4.52,0,.39),.37,-.85)
	h.cam.look_at(cat.global_position+Vector3.UP*.13)
	await shot("Plimbare")
	var sphere=SphereShape3D.new()
	sphere.radius=.16
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=sphere
	query.exclude=[h.player.get_rid()]
	var graph=cat.mind
	for source in graph.get_point_ids():
		for dest in graph.get_point_connections(source):
			if source>dest:continue
			for i in 12:
				var sample=graph.get_point_position(source).lerp(graph.get_point_position(dest),i/11.)
				query.transform=Transform3D(Basis.IDENTITY,sample+Vector3.UP*.22)
				if not root.world_3d.direct_space_state.intersect_shape(query,1).is_empty():
					check(false,"cat aisle "+str([source,dest,sample]))
					break
	h.travel_to(Vector3(-7.31,3.6,-11.7),-PI*.5,.1)
	h.data.alcohol=79
	h.lens_gain=.1
	await create_timer(1.).timeout
	await shot("Rembrandt")
	check(h.breeze.paintings[0][0]!=null and h.breeze.awake>.85,"wake")
	h.data.alcohol=0
	h.travel_to(Vector3(-7,-3.2,15.46),PI,-.29)
	h.door("Dop",true)
	await create_timer(1.35).timeout
	check("Dop" in h.breeze.dust,"dust")
	await shot("Praf")
	h.door("Dop",false,true)
	h.orchestra.book_band("Brau",true)
	await create_timer(.46).timeout
	check(g.notes.size()>4,"sync")
	check(g.song==h.orchestra.band.stream and g.section>=0,"active band")
	# Dummy audio may mix slower than the fixed-step simulation. Exercise
	# the downbeat and the offbeat against the track's measured timestamps.
	for beat in range(1,5):
		g.play_beat(true,g.notes[beat])
		check(g.section==2*beat and g.musicians[0].frame==(2*beat)%4 and g.musicians[1].frame==beat%4,"played on beat")
		g.play_beat(true,lerpf(g.notes[beat],g.notes[beat+1],.6))
		check(g.musicians[0].frame==(2*beat+1)%4 and g.musicians[1].frame==beat%4,"played on offbeat")
	h.orchestra.band.stream_paused=true
	g.band_tick()
	check(g.musicians[0].frame==0 and g.musicians[1].frame==0,"stop on pause")
	h.travel_to(Vector3(0,0,2.52),0.,-.17)
	h.preview_duel(2,false)
	await create_timer(.7).timeout
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	await create_timer(4.5).timeout
	h.split_time=-1.
	h.slap_round()
	h.split_time=-1.
	h.war.leader=0
	h.war.reset_round()
	h.waiting=50.
	h.own_cap=130
	h.me=117
	check(not g.last_chance(),"custom 10 percent")
	h.me+=1
	check(g.last_chance(),"custom last chance")
	h.waiting=5.
	h._physics_process(.1)
	check(is_equal_approx(h.waiting,4.918),"last chance timer")
	h.me=72
	h.own_cap=80
	check(not g.last_chance(),"10 percent")
	h.me+=1
	check(g.last_chance(),"9 percent")
	h.cue_number=2
	h.war.due=-1
	h.valid=false
	h.rash=false
	g.next_trick=0
	h.war.piles=[[Vector2i(1,1),Vector2i(3,1),Vector2i(4,1)],[Vector2i(8,1),Vector2i(5,2)]]
	h.deal_next()
	h.waiting=50.
	check(h.actor.animation=="fenta","trick")
	await create_timer(.18).timeout
	await shot("Fenta")
	check(not h.valid and h.me==73 and g.last_beat>0.,"no false trigger")
	check(g.pulse.bus==&"EfecteHan" and h.table_fx.tremble().length()>.01,"heartbeat and tremble")
	check(g.arm.current!=null and g.arm.get_bone_count()==5,"arm extended")
	await create_timer(.48).timeout
	h.deal_next()
	h.waiting=50.
	await create_timer(.32).timeout
	h.hand_flip()
	h.waiting=50.
	await create_timer(.49).timeout
	check(h.t-g.slip_at<.59,"drop")
	await shot("Scapate")
	await create_timer(.23).timeout
	await shot("Recuperare")
	await create_timer(.65).timeout
	check(h.war.center.size()==3 and h.war.piles[0].size()==1,"cards untouched")
	h.mode="resolution"
	h.cards.hide()
	h.rival=h.cap-1
	var before=h.tray[0].transform
	h.noroc.reserve(0)
	await create_timer(.25).timeout
	check(h.noroc.stage=="miss" and g.arm.current!=null,"miss")
	await shot("Ratare")
	await create_timer(.95).timeout
	check(h.noroc.stage=="waiting" and h.rival==h.cap-1 and h.tray[0].transform.is_equal_approx(before),"recovery")
	for id in 8:
		h.quiet_table()
		h.preview_duel(id,false)
		h.reset_host()
		h.camera_tween.kill()
		h.cam.position=h.at_table(Vector3(0,1.42,1.38))
		h.cam.look_at(h.at_table(Vector3(0,1.18,-.34)))
		h.cam.fov=43.
		h.dialog.hide()
		h.table_fx.dismiss()
		h.game_view=true
		h.mode="slap"
		h.split_time=-1.
		h.waiting=200.
		h.me=0
		h.data.alcohol=0
		h.quick_cup=false
		if id==2:
			h.me=h.own_cap-1
			h.war.turn=0
			h.valid=false
			h.war.due=-1
			g.can_blink=true
			g.next_blink=h.t
			h.idle(h.actor)
			await create_timer(.14).timeout
			check(g.flickered and h.actor.animation=="naluca","blink")
			await create_timer(.19).timeout
			check(is_zero_approx(h.film.get_shader_parameter("pleoapa")),"eyes open")
			h.me=0
		h.motion=0
		h.rash=false
		h.valid=false
		h.war.due=-1
		h.cue_number=4
		g.next_trick=0.
		g.dealt(false)
		await create_timer(.21).timeout
		check(g.arm.current!=null and h.actor.layers==0 and h.actor.sprite_frames.get_frame_texture("fenta",h.actor.frame).has_meta("extended"),"reach "+str(id))
		if id in [0,5,6,7]:await shot("Oprire%d"%id)
		await create_timer(.55).timeout
		check(g.arm.current==null and h.actor.layers!=0,"arm down "+str(id))
		g.idle_turn=0
		g.nerves()
		await create_timer(.145).timeout
		check(g.wrist.current!=null and g.wrist.get_bone_count()==4,"wrist "+str(id))
		if id in [0,2,5]:await shot("Nervi%d"%id)
		await create_timer(.55).timeout
		check(g.taps==3,"tap "+str(id))
		g.idle_turn=2
		g.nerves()
		await create_timer(.31).timeout
		check(h.actor.animation=="frunte" and h.actor.layers!=0,"wipe "+str(id))
		if id==4:await shot("Frunte")
		print("id ",id," ",h.actor.animation," ",h.actor.scale," ",h.actor.offset)
		h.result(false)
		await create_timer(.83).timeout
		check(h.actor.animation=="inchidere" and h.table_fx.visible,"end "+str(id))
		if id in [0,5,7]:await shot("Fin%d"%id)
		await create_timer(.96).timeout
		check(h.mode=="dialog","result "+str(id))
	print("REACTII errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	quit(errors)
