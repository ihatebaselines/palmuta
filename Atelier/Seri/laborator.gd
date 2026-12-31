extends SceneTree
var h
var err=0
func _init():call_deferred("go")
func snap(tag,seconds=.1):
	await create_timer(seconds).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Seri/"+tag+".jpg",.96)
	print("SNAP ",tag," ",h.mode)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func go():
	if DisplayServer.get_name()!="headless":root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await snap("Carte",.9)
	var bar=h.bar
	var before=h.data.duplicate(true)
	var event=InputEventKey.new()
	event.physical_keycode=KEY_F7
	event.pressed=true
	h._unhandled_input(event)
	check(h.mode=="vise","F7")
	event.physical_keycode=KEY_TAB
	h._unhandled_input(event)
	await snap("Vise",.68)
	event.physical_keycode=KEY_1
	h._unhandled_input(event)
	var w=bar.world
	check(w and w.pcs.size()==29,"29 students")
	await snap("CCTV",.78)
	await snap("StartC1",1.94)
	await snap("Avarie",2.44)
	if not is_instance_valid(w):
		printerr("FAIL the preview was interrupted")
		quit(1)
		return
	w.pause()
	var now=w.phase_time
	await create_timer(.14).timeout
	check(w.phase_time==now,"pause")
	w.pause()
	var success=0
	for i in w.pcs.size():
		var seat=w.pcs[i]
		var point=seat.pos+seat.dir*1.60
		point.y=0.
		w.hero=point
		w.yaw=atan2(seat.dir.x,seat.dir.z)
		w.pitch=-.276
		w.set_view()
		var path=w.guide_grid.get_point_path(w.grid_id(w.ORIGIN),w.grid_id(point))
		if w.free_at(Vector2(point.x,point.z),false) and w.near_pc==i and path.size()>0:success+=1
		else:print("Cannot station ",i+1," point ",point," aim ",w.near_pc," route ",path.size()," free ",w.free_at(Vector2(point.x,point.z),false))
	print("Reachable ",success)
	check(success==29,"all reachable")
	w.hero=w.ORIGIN
	w.yaw=-.27
	w.pitch=-.165
	w.set_view()
	w.safe=0.
	w.hunter.position=w.hero+Vector3(0,0,-2.707)
	await snap("Urmarit",.226)
	await snap("Atins",.76)
	await create_timer(1.64).timeout
	check(w.catches==1 and w.state=="search","caught")
	w.safe=100.
	var obstacle=w.hurdles[0]
	w.hero=Vector3(obstacle.get_center().x,0,obstacle.end.y+.35)
	w.ground_move(Vector3(0,0,-1.34))
	check(w.hero.z>obstacle.end.y,"collision")
	event.physical_keycode=KEY_SPACE
	w.handle(event)
	await create_timer(.212).timeout
	w.ground_move(Vector3(0,0,-1.345))
	check(w.hero.z<obstacle.position.y,"jump")
	await create_timer(.58).timeout
	w.required=3
	for i in [26,26,27,28]:
		var seat=w.pcs[i]
		var point=seat.pos+seat.dir*1.58
		point.y=0.
		w.hero=point
		w.yaw=PI
		w.pitch=-.285
		await create_timer(.425).timeout
		if i==28:await snap("Cautare",.16)
		event.physical_keycode=KEY_E
		w.handle(event)
		if i==26:check(w.checks==1,"repeat")
	check(w.checks==3 and w.valid==28,"back 3")
	await snap("Ecran",.69)
	await snap("PunteC1",1.56)
	var g=w.arcade
	check(g.waiting,"connected")
	event.physical_keycode=KEY_SPACE
	h._unhandled_input(event)
	await create_timer(.48).timeout
	h._unhandled_input(event)
	await create_timer(.19).timeout
	check(g.a.floor_id<0 and g.a.jumps==1,"jump")
	h._unhandled_input(event)
	await create_timer(.11).timeout
	check(g.a.jumps==0,"double jump")
	event.physical_keycode=KEY_J
	h._unhandled_input(event)
	await create_timer(.11).timeout
	check(g.a.move_id==1,"punch")
	await create_timer(.25).timeout
	event.physical_keycode=KEY_K
	h._unhandled_input(event)
	await create_timer(.09).timeout
	check(g.a.move_id==2,"slap")
	event.physical_keycode=KEY_TAB
	h._unhandled_input(event)
	await snap("Taste",.18)
	w.pause()
	var hold=g.clock
	await create_timer(.17).timeout
	check(hold==g.clock,"fight paused")
	w.pause()
	for j in 1350:
		if g.lost:break
		await process_frame
	check(g.lost,"AI wins")
	await create_timer(1.8).timeout
	check(h.mode=="walk" and not bar.world and h.data.coins==before.coins-10,"loss to inn")
	bar.test_menu()
	bar.end_test()
	check(h.mode=="menu" and before==h.data,"save untouched")



	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
func assist(g,kind,j):
	var f=g.a
	if f.out>0.:return
	var dx=g.b.pos.x-f.pos.x
	var dy=g.b.pos.y-f.pos.y
	var dist=absf(dx)
	var margin=absf(f.pos.x-640.)
	if kind==0:return
	if kind==1:
		if j%11==0:f.queue(2)
		return
	if f.evade>0 or f.hurt>0. or f.move_id:
		f.axis=0.
		return
	if f.floor_id<0 and (margin>385 or f.pos.y>549.):
		f.axis=signf(640.-f.pos.x)
		if f.v.y> -38. and f.pos.y>430.:
			if f.jumps>0 or f.coyote>0.:f.jump=.125
			elif f.recovery:f.queue(3)
		return
	if g.b.out>0.:
		f.axis=signf(640.-f.pos.x) if margin>60 else 0.
		return
	f.axis=signf(dx) if dist>76. else 0.
	if margin>357 and f.axis==signf(f.pos.x-640.):f.axis=0.
	if kind==2:
		if dist<116.:f.queue(1)
		return
	if (dy< -92. and f.v.y>=0. and dist<236.) or (j%161==0 and dist>290. and f.floor_id>=0):f.jump=.14
	if f.floor_id>0 and dy>120.:g.drop(f)
	if absf(dy)<108. and dist<141. and g.b.invul<.12:
		if dist<113. and g.b.move_id==2 and g.b.age<.183 and f.cooldown<=0. and j%4!=3:
			f.slip=.11
			f.axis=signf(dx)
			return
		f.axis=0.
		if dy< -57 and dist<77:f.queue(3)
		elif dy>66 and f.floor_id<0:f.queue(4)
		elif (g.b.damage<40 and dist<88. and j%4!=0) or (g.b.move_id and dist<=85.):f.queue(1)
		else:f.queue(2)
