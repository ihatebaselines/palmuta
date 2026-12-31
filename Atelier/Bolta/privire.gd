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
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.data=h.NEW.duplicate(true)
	h.save_enabled=false
	h.skip_sound=true
	h.motion=2
	h.finish_intro()
	await create_timer(.48).timeout
	for id in 8:
		h.preview_duel(id,false)
		h.dialog.hide()
		h.table_fx.dismiss()
		h.game_view=true
		h.mode="resolution"
		for b in h.samples:b.hide()
		h.noroc.toast(2,0)
		await create_timer(.89).timeout
		await snap("Ochi"+str(id))
		await create_timer(.373).timeout
		await snap("Noroc"+str(id))
		await create_timer(.676).timeout
		await snap("Bea"+str(id))
		await create_timer(.4).timeout
		h.quiet_table()
	print("EYES errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.54).timeout
	quit(errors)
