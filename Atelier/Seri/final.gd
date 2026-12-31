extends SceneTree
func _init():call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	var old=h.data.duplicate(true)
	h.gallery_open(true)
	await create_timer(.8).timeout
	h.gallery_play(range(10))
	var shots=[]
	var count=0
	for i in 2000:
		await process_frame
		if h.mode=="dialog":break
		if h.mode!="film":continue
		var m=h.cutscene
		for j in 6:
			m.tick(.051)
			if m.done:break
		if m.done:continue
		if m.last_beat==1 and m.index not in shots and m.montage.after>=4.:
			shots.append(m.index)
			print("Epilog ",m.index," ",m.token.texture.resource_path)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://Preview/Seri/Epilog%d.jpg"%m.index,.94)
	h.gallery_close()
	if shots.size()!=10 or old!=h.data or h.mode!="menu":count+=1
	print("FINALURI ",shots," ",h.mode," errors ",count)
	await create_timer(.9).timeout
	h.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit(count)
