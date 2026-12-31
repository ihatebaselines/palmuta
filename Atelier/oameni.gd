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
	await process_frame
	h.finish_intro()
	for row in [["Purcar",0.,0.,1.747],["Ion",-3.,0.,2.195],["Vasile",3.,0.,1.968],["Bora",4.075,0.,-.859],["Ancuta",.68,0.,-.834],["Taraf",-11.,-3.2,14.356],["Zavor",-10.956,3.6,-.83],["Martor",-11.834,3.6,-.83],["Liber",-14.196,-3.2,14.92]]:
		var id=row[0]
		if id=="Martor":h.door("Zavor",true,true)
		if id=="Liber":
			h.data.ending=[1]
			h.sync_prison()
		h.travel_to(Vector3(row[1],row[2],row[3]),0,0)
		h.cam.look_at(h.TARGETS[id][0])
		h.focus_world()
		print("TEST ",id," ",h.target)
		h.visit(id)
		await create_timer(.754).timeout
		await shot("Vorba"+id)
		if id=="Vasile":
			h.select(h.choices.find_custom(func(e):return e[0].begins_with("Stăm")))
			h.select(0)
			h.chat_next()
			await create_timer(.48).timeout
			h.select(1)
			await shot("PauzaRobi")
			h.select(1)
			h.select(4)
			await create_timer(.55).timeout
		else:await h.leave()
	h.queue_free()
	await create_timer(.51).timeout
	quit()
