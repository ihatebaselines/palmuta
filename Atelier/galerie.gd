extends SceneTree
var h
var gone=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("test")
func shot(n):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Preview/Personaje/"+n+".png")
func test():
	var scene=load("res://Distributie/Proba.tscn").instantiate()
	root.add_child(scene)
	await shot("Distributie")
	var actors=scene.get_node("Actori").get_children()
	for i in 6:scene.gest(i,9)
	await create_timer(.27).timeout
	await shot("Gesturi")
	for k in [2,3,4,8]:
		for i in 6:
			if not scene.gest(i,k):actors[i].play("asteptare")
		await create_timer(.39).timeout
		await shot("Proba"+str(k))
	for a in actors:a.play("asteptare")
	if "--film" in OS.get_cmdline_user_args():
		scene.get_node("Ajutor").text="P Ă L M U Ț A        ◆        H A N U L    A N C U Ț E I"
		for n in range(191):
			for event in [[5,0,0],[12,1,9],[20,2,9],[27,3,1],[33,4,9],[42,5,9],[50,0,2],[60,1,2],[67,3,2],[77,4,4],[84,0,4],[93,1,3],[102,2,9],[110,3,3],[119,0,8],[130,3,8],[141,4,1],[148,1,9],[154,2,9],[163,5,9]]:
				if n==event[0]:scene.gest(event[1],event[2])
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://Atelier/Distributie/film%03d.png"%n)
	scene.queue_free()
	await process_frame
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.88).timeout
	await shot("Meniu")
	h.start(true)
	await create_timer(.88).timeout
	await shot("Dialog")
	await h.begin(false)
	await create_timer(.15).timeout
	await shot("Tava")
	h.mode="test"
	h.cards.hide()
	await create_timer(.94).timeout
	for s in 4:
		h.seat_guests(s)
		h.cam.position=Vector3(0,1.495,1.58)
		h.cam.look_at(Vector3(0,1.135,.009))
		h.cam.fov=44
		h.picks.hide()
		h.refresh_meter()
		h.toast.hide()
		await shot("Duel"+str(s))
	h.queue_free()
	await process_frame
	h=null
	await create_timer(.45).timeout
	quit()
