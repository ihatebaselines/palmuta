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
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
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
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.profile="user://test-poteca.cfg"
	h.save_enabled=true
	h.data=h.NEW.duplicate(true)
	h.data.seen=true
	h.finish_intro()
	h.motion=2
	h.lens_gain=2.
	var bar=h.bar
	var r=h.sprint
	bar.travel()
	await create_timer(.76).timeout
	for id in [1,6]:
		bar.pick(id)
		bar.serve()
		bar.dream_id=-1
		await create_timer(2.78).timeout
	var before=h.data.aromas.duplicate()
	var pressure=h.alcohol_level()
	print("Before ",before," pressure ",pressure)
	bar.back()
	h.select(2)
	for j in 3:
		h.select(0)
		await create_timer(5.2 if j==0 else 2.26).timeout
		print("Shot ",j+1," ",h.data.aromas," pressure ",h.alcohol_level())
		check(h.data.shots==j+1 and h.alcohol_level()>pressure,"offer adds to drink")
		check(h.data.aromas[3]==before[3] and h.data.aromas[0]>0. and h.data.aromas[8]>before[8],"previous drink and more Bora")
		pressure=h.alcohol_level()
	check(h.data.aromas[8]==100. and h.data.aromas[6]>0. and h.data.aromas[0]==100.,"all three shots")
	var stack=h.data.aromas.duplicate()
	await h.leave()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.aromas==stack and h.alcohol_level()==pressure,"saved stack")
	bar.travel()
	await snap("DupaOferta")
	bar.hide()
	h.data.vow=6
	h.sync_oath()
	h.travel_to(Vector3(4.,3.6,-7.2),0.,0.)
	h.person="Salt6"
	h.run_start()
	await create_timer(3.43).timeout
	check(r.state=="run" and not bar.preview,"normal chase")
	r.x=r.center(29.)+1.6
	r.z=29.
	await process_frame
	await tap(KEY_SPACE)
	await create_timer(2.51).timeout
	var w=bar.world
	if not w:
		printerr("FAIL forest did not start")
		quit(1)
		return
	await key(KEY_E)
	await create_timer(.72).timeout
	check(bar.forest_lens.visible and bar.forest_lens.get_viewport()==bar.screen and bar.forest_lens.material==h.film,"forest shader")
	check(h.rolls>1.99 and h.mix_a.w>0. and h.mix_c.x==1. and h.mix_b.z>0. and h.mix_a.x==1.,"all carried over at full strength")
	check(h.data.aromas==stack and h.alcohol_level()==pressure,"no reset at fence")
	await snap("PadureOferta")
	h.lens_gain=0.
	await create_timer(3.5).timeout
	check(not bar.forest_lens.visible,"filters off")
	await snap("PadureClara")
	h.lens_gain=2.
	h.motion=0
	await create_timer(1.95).timeout
	check(bar.forest_lens.visible and absf(w.cam.rotation.z)>.0001,"forest sway")
	await key(KEY_W)
	for i in 2000:
		if w.won:break
		if i==930:await snap("PodOferta")
		w.yaw=-atan2(w.trail(-w.hero.z+1.34)-w.hero.x,1.34)
		await process_frame
	await key(KEY_W,false)
	await key(KEY_E,false)
	check(w.won,"crossed bridge with Cipri")
	await create_timer(3.7).timeout
	check(h.mode=="walk" and h.data.mocan and h.data.aromas==stack and h.alcohol_level()==pressure and h.hud.get_node("Film").visible and bar.forest_lens==null,"preserved back at inn")
	bar.travel()
	await bar.artesia()
	for k in stack.size():
		if stack[k]>0:check(h.data.aromas[k]<stack[k],"water "+str(k))
	print("After water ",h.data.aromas," pressure ",h.alcohol_level())
	check(h.alcohol_level()<pressure and h.data.shots==3,"water after returning")
	await snap("OfertaApa")
	h.queue_free()
	await process_frame
	await create_timer(.65).timeout
	print("STACK errors ",errors)
	quit(errors)
