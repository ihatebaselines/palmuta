extends SceneTree
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_physics_process(false)
	h.set_process(false)
	h.fresh_game()
	h.finish_intro()
	var opt=OS.get_cmdline_user_args()[0]
	h.velvet.preferences.merge(h.velvet.PRESETS[2],true)
	h.velvet.apply_options()
	h.data.ending=[10,11]
	for j in 4:await process_frame
	if opt=="gate":
		h.end_story(3)
		h.cutscene.tick(6.31)
		h.cutscene.finish()
	elif opt!="base":
		h.gallery_open(false)
		h.gallery_play([11])
		var c=h.cutscene
		match opt:
			"sky":c.tick(2.)
			"road":c.tick(c.ROAD+.2)
			"river":c.tick(c.WAKE+4.4)
			"crowd":c.tick(c.VIGIL+.2)
		for j in 6:await process_frame
		c.finish()
		h.gallery_close()
	for j in 6:await process_frame
	h.queue_free()
	for j in 12:await process_frame
	quit()
