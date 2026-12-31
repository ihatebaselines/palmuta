extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func snap(tag):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Seri/"+tag+".jpg",.96)
	print("SNAP ",tag," ",h.mode)
func key(k,down=true):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await process_frame
func tap(k):
	await key(k)
	await key(k,false)
func go():
	if DisplayServer.get_name()!="headless":root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.48).timeout
	h.skip_sound=false
	h.mute=false
	h.songs=true
	var bar=h.bar
	var before=h.data.duplicate(true)
	await tap(KEY_F7)
	await tap(KEY_TAB)
	await create_timer(.4).timeout
	await snap("Vise")
	await tap(KEY_4)
	await create_timer(2.57).timeout
	var r=h.sprint
	check(r.state=="run","preview chase")
	await key(KEY_W)
	for i in 90:
		if r.z>21.:break
		await process_frame
	await snap("GardDeparte")
	await key(KEY_A)
	for i in 60:
		if r.at_fence():break
		await process_frame
	await key(KEY_A,false)
	await key(KEY_W,false)
	await snap("GardA")
	print("Fence ",r.x," ",r.z," ",r.chasing)
	r.face=1.64
	await process_frame
	await snap("Gard")
	check(r.at_fence(),"jump spot")
	await tap(KEY_SPACE)
	await create_timer(2.48).timeout
	check(bar.dream_id==5 and bar.world and h.mode=="vis","preview")
	var w=bar.world
	if not w:
		quit(1)
		return
	await snap("Codru")
	check(w.wind.playing and bar.screen.audio_listener_enable_3d,"surround")
	check(h.orchestra.room=="woods" and h.orchestra.playing=="Urma","forest theme")
	var spot=w.cipri.position
	await key(KEY_W)
	await create_timer(.41).timeout
	check(w.hero.z<-.62 and w.cipri.position==spot and w.light==0.,"no E")
	await key(KEY_E)
	await create_timer(.72).timeout
	await snap("Ochi")
	check(w.linked and w.light>.92 and w.cipri.position!=spot,"follow")
	await key(KEY_Q)
	await create_timer(.1).timeout
	check(not w.rear,"Q no longer looks back")
	await key(KEY_Q,false)
	await key(KEY_C)
	await create_timer(.25).timeout
	check(w.rear,"C looks back")
	await snap("Urmeaza")
	await key(KEY_W,false)
	await key(KEY_C,false)
	await key(KEY_E,false)
	await create_timer(.33).timeout
	check(not w.linked and w.light==0.,"release")
	await tap(KEY_ESCAPE)
	await create_timer(.14).timeout
	check(h.mode=="vise" and not bar.world and before==h.data,"preview back")
	await tap(KEY_ESCAPE)
	await create_timer(.84).timeout
	check(h.mode=="menu" and before==h.data,"preview title")
	h.data=h.NEW.duplicate(true)
	h.save_enabled=false
	h.data.vow=6
	h.data.shots=3
	h.sync_oath()
	h.finish_intro()
	var coins=h.data.coins
	h.person="Salt6"
	h.run_start()
	await create_timer(3.43).timeout
	check(r.state=="run" and not bar.preview,"normal chase")
	r.x=r.center(29.)+1.6
	r.z=29.
	await process_frame
	await tap(KEY_SPACE)
	await create_timer(2.11).timeout
	w=bar.world
	check(w!=null and bar.dream_id==5 and not bar.preview,"natural route")
	if not w:
		quit(1)
		return
	await tap(KEY_ESCAPE)
	var t=w.clock
	await create_timer(.2).timeout
	check(w.paused and w.clock==t and w.wind.stream_paused,"pause")
	await tap(KEY_ESCAPE)
	await key(KEY_W)
	await key(KEY_SHIFT)
	await create_timer(2.04).timeout
	await key(KEY_W,false)
	await key(KEY_SHIFT,false)
	check(w.distant and not w.linked,"lost")
	await key(KEY_S)
	await key(KEY_E)
	await create_timer(2.42).timeout
	await key(KEY_S,false)
	print("Back ",w.hero," ",w.cipri.position," ",w.gap)
	check(w.linked,"rejoin")
	var shots=[23.,38.,67.3,71.,89.,97.,103.,108.,114.,120.,144.,152.1]
	await key(KEY_W)
	for i in 2210:
		if w.won:break
		var goal_d=-w.hero.z+1.34
		var diff=w.trail(goal_d)-w.hero.x
		w.yaw=-atan2(diff,1.34)
		if not shots.is_empty() and -w.hero.z>shots[0]:
			var d=roundi(shots.pop_front())
			print("Trail ",d," hero ",w.hero," gap ",w.hero.distance_to(w.hunter.position)," catches ",w.catches," sag ",w.sag)
			await snap("Drum"+str(d))
			if d in [38,108]:
				w.rear=true
				w.view()
				await snap("Mocan"+str(d))
				w.rear=false
				w.view()
			if d==108:
				check(w.on_bridge(w.hero) and w.sag>.005 and not w.walkable(Vector3(2.,0.,-108.)),"bridge physics")
				var look=w.yaw
				w.yaw+=1.46
				w.pitch=-.48
				w.view()
				await snap("Curent")
				w.yaw=look
				w.pitch=-.095
				w.view()
		await process_frame
	await key(KEY_W,false)
	print("WALK ",w.hero," npc ",w.cipri.position," gap ",w.gap," voices ",w.phase)
	check(w.won and w.loss_cost()==0 and w.phase>2,"win")
	await key(KEY_E,false)
	await create_timer(1.22).timeout
	await snap("Poarta")
	await create_timer(2.8).timeout
	await snap("Revenire")
	check(h.mode=="walk" and bar.world==null and not root.disable_3d and h.data.coins==coins and h.data.bronze and h.data.vow==0 and 20 not in h.data.unlocked,"return")
	check(h.data.mocan and h.data.unlocked.count(22)==1 and h.data.drink==22,"Mocan and reward")
	print("FOREST errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.65).timeout
	OS.delay_msec(330)
	quit(errors)
