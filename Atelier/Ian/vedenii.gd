extends SceneTree
var h
var errors=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,s):
	if not v:
		errors+=1
		printerr("FAIL ",s)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	if h.camera_tween:h.camera_tween.kill()
	h.mode="walk"
	h.cinematic=false
	h.motion=0
	h.lens_gain=2.
	h.data.alcohol=72
	var v=h.visions
	for i in 31:
		h.data.flavours.clear()
		h.remember_glass(i,50)
		v.tick(.06,1.8)
		check(v.weights[i]>.01,str(i))
		v.queue_redraw()
		await process_frame
		if i==29 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://Atelier/Ian/Sake.jpg",.9)
	h.remember_glass(22,20)
	h.remember_glass(28,20)
	var initial=h.data.flavours[22]
	h.dilute(72,36)
	check(is_equal_approx(h.data.flavours[22],initial*.5),"water")
	for j in 145:v.tick(.033,1.7)
	check(v.weights[30]>0 and v.weights[22]>0 and v.weights[28]>0,"cocktail")
	check(v.apparitions>0,"ghost")
	await process_frame
	h.motion=1
	v.tick(.06,1.8)
	check(not v.frame and v.sway<=.27,"reduced")
	h.motion=2
	v.tick(.06,1.8)
	check(not v.active and not v.sea.playing and v.score.pitch_scale==1.,"off")
	h.motion=0
	h.sober_up()
	v.tick(.06,0.)
	check(h.data.flavours.is_empty() and not v.active,"sober")
	print("31 drinks, mixed, motion, sober. Errors ",errors)
	h.queue_free()
	await process_frame
	quit(errors)
