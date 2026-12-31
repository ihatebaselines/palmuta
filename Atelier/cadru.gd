extends SceneTree
var h
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("test")
func shot(n):
	for j in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png("res://Atelier/Test/full"+n+".png")
	img.resize(844,475,Image.INTERPOLATE_LANCZOS)
	img.save_png("res://Atelier/Test/"+n+".png")
func test():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.97).timeout
	await shot("meniu")
	h.confirm_game()
	await create_timer(.39).timeout
	await shot("nou")
	h.fresh_game()
	h.set_physics_process(false)
	for x in [2.4,4.2,6.65,7.17,10.2,12.3,14.4,15.92,17.48,19.65,21.5,23.2,25.5,28.2,31.7,34.2]:
		h.travel(x-h.intro)
		h.get_node('Exterior/Ploaie').restart()
		await create_timer(.15).timeout
		for d in h.door_tweens:h.door(d,h.doors[d],true)
		await shot("f"+str(int(x*10)))
	h.finish_intro()
	h.fast_table()
	await create_timer(.72).timeout
	await shot("purcar")
	h.queue_free()
	await create_timer(.17).timeout
	quit()
