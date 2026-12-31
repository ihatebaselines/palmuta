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
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame

	h.data.seen=true
	h.data.day=3
	h.data.level=4
	h.data.coins=176
	h.refresh()
	await snap("Meniu",.75)
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=Vector2(1055,49)
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	e.pressed=true
	await process_frame
	await process_frame
	check(h.velvet.screen=="player","bookmark")
	h.velvet.turn_list(4)
	await create_timer(.2).timeout
	e.position=Vector2(904,181)
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	e.pressed=true
	check(h.velvet.tracks==36,"song choice")
	await snap("Disc",1.)
	h.velvet.page("more")
	await snap("Galerie",.76)
	e.position=Vector2(891,571)
	root.push_input(e,true)
	check(h.mode=="vise","c1")
	if h.mode=="vise":h.bar.back()
	await create_timer(.62).timeout
	h.velvet.page("main")
	h.data.day=0
	h.refresh()
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(.8).timeout
	h.travel_to(h.upper.SAH+Vector3(0,0,-2.14),PI,-.21)
	h.visit("Sah")
	var c=h.upper.chess
	await snap("RazvanLaMasa",.7)
	h.select(0)
	await snap("Sah",.82)
	for rank in 8:
		for col in 8:
			var i=rank*16+col
			var screen=h.cam.unproject_position(c.board.to_global(c.board.pos(i)))
			check(Rect2(286,10,708,696).has_point(screen) and c.board.point(h.cam,screen)==i,"clic "+str(i))
	for pair in [[18,50],[118,85],[1,34],[100,68]]:
		var options=c.moves.filter(func(m):return (m&127)==pair[0] and ((m>>7)&127)==pair[1])
		if not options:break
		if c.job:
			c.job.wait_to_finish()
			c.job=null
		c.move(options[0])
		if c.job:
			c.job.wait_to_finish()
			c.job=null
		await create_timer(.39).timeout
	await snap("Partida",.7)
	e.position=Vector2(156,195)
	root.push_input(e,true)
	check(c.stats,"stats")
	e.position=Vector2(1109,139)
	root.push_input(e,true)
	check(c.verdict_at==0 and c.grades.size()>=2,"history")
	await snap("Analiza",.16)
	c.toggle()
	await create_timer(.62).timeout
	check(c.look,"look")
	c.toggle()
	await create_timer(.61).timeout
	c.p=c.C.position("7k/P7/8/8/8/8/7K/8 w - - 0 1")
	c.moves=c.C.legal(c.p)
	c.board.show_position(c.p)
	for i in [96,112]:
		e.position=h.cam.unproject_position(c.board.to_global(c.board.pos(i)))
		root.push_input(e,true)
	await snap("Promovare",.13)
	check(c.promotion.size()==4,"promotion")
	c.handle(false,true,0,Vector2.ZERO)
	check(not c.promotion,"cancel")
	c.close()
	await create_timer(.4).timeout
	print("SAH errors ",err)
	await create_timer(.65).timeout
	h.queue_free()
	await process_frame
	await create_timer(.42).timeout
	quit(err)
