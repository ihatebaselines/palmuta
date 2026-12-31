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
	await create_timer(.62).timeout
	await shot("Meniu")
	h.slot_menu("new")
	await create_timer(.25).timeout
	await shot("Locuri")
	h.confirm_game(3)
	await create_timer(.4).timeout
	await shot("Greu")
	h.fresh_game(true)
	for row in [[-13.72,"Sat"],[-7.76,"Tigara"],[6.9,"Matei"],[25.65,"Prag"],[28.62,"Usa"],[31.98,"Armistitiu"]]:
		h.travel(row[0]-h.intro)
		await shot(row[1])
	h.finish_intro()
	h.travel_to(Vector3(2.78,0,-1.47),0,-.24)
	await create_timer(.38).timeout
	print("target ",h.target)
	await shot("Lada")
	h.visit("Lada")
	await create_timer(.73).timeout
	await shot("Atelier")
	h.select(1)
	await create_timer(.29).timeout
	await shot("Rang")
	await h.leave()
	h.travel_to(Vector3(-7.474,-3.2,9.91),0,-.324)
	await create_timer(.176).timeout
	await shot("Iris")
	h.travel_to(Vector3(0,0,2.52),0,-.19)
	for c in [[3,4.4,"Foc"],[1,2.3,"Liber"],[2,2.4,"Cheie"],[0,6.7,"Afara"]]:
		if c[0]==1:h.door("Zavor",true,true)
		h.end_story(c[0])
		h.cutscene.tick(c[1])
		await shot(c[2])
		if c[0]==3:
			h.cutscene.tick(6.6)
			await shot("CelulaRea")
			h.data.hard=false
		h.cutscene.finish()
		await create_timer(.59).timeout
		await h.leave()
	h.visit("Ancuta")
	await create_timer(.76).timeout
	h.catalogue(20)
	await create_timer(.31).timeout
	await shot("Ian")
	for pl in h.find_children("*","AudioStreamPlayer",true,false):pl.stop()
	h.queue_free()
	await create_timer(.86).timeout
	quit()
