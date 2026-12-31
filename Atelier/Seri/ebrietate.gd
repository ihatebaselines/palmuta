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
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await snap("Carte",.9)
	h.test_fx(true)
	await create_timer(.8).timeout
	h.fx_toggle()
	check(h.mode=="preview","preview")
	for i in 12:
		check(h.test_style==i,"style")
		h.preview_key(KEY_R)
		for k in 20:h.preview_key(KEY_UP)
		await snap("Efect"+str(i),.83)
		h.preview_key(KEY_RIGHT)
	h.preview_key(KEY_C)
	check(h.test_mix.count(1.)==12,"combination")
	await snap("Mix",.85)
	h.preview_key(KEY_DOWN)
	await snap("Mix75",.68)
	h.preview_key(KEY_UP)
	h.exit_fx()
	check(h.mode=="menu","exit")
	h.dizzy_mode()
	await snap("Proba79",.85)
	check(h.dizzy_test and h.data.alcohol==79,"practice")
	h.dizzy_mode()
	check(h.mode=="menu" and not h.dizzy_test,"restore")



	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
