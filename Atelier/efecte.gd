extends SceneTree
var h
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func shot(n):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Preview/Han/"+n+".png")
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.76).timeout
	h.menu.get_node("Probe").pressed.emit()
	await create_timer(.71).timeout
	await shot("Probe")
	h.select(3)
	for i in 8:
		h.test_amount=4
		h.fx_page(int(i!=0))
		await create_timer(.48).timeout
		await shot("Efect"+str(i))
	h.exit_fx()
	assert(h.mode=="menu" and not h.fx_show)
	h.finish_intro()
	h.journey()
	h.select(3)
	h.select(2)
	h.select(4)
	h.select(5)
	assert(h.motion==1 and h.mode=="dialog" and h.data.coins==52)
	await h.leave()
	h.queue_free()
	await create_timer(.52).timeout
	quit()