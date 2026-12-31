extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,tag):
	if v:print("OK ",tag)
	else:
		printerr("FAIL ",tag)
		errors+=1
func snap(tag):
	if DisplayServer.get_name()=="headless":return
	await create_timer(.14).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.finish_intro()
	h.save_enabled=false
	h.end_story(5)
	for frame in [3.7,5.25,5.83,6.65]:
		while h.cutscene.age<frame:await process_frame
		await snap("Foc"+str(int(frame*100)))
		print("TEST ",frame," breach ",h.cutscene.fire_scene.breached)
	h.cutscene.finish()
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	OS.delay_msec(300)
	quit(errors)
