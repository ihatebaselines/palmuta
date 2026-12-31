extends SceneTree

var h
var failures := 0

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		failures+=1

func photo(label,steps):
	for i in steps:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var filename="res://Atelier/Mostenire/Sticle-"+str(label)+".png"
	check(root.get_texture().get_image().save_png(ProjectSettings.globalize_path(filename))==OK,"photo "+str(label))

func check_frame(id):
	var b=h.bottle_at(id)
	var bounds=b.mesh.get_aabb()
	var viewport=root.get_visible_rect().size
	for j in 8:
		var xy=h.cam.unproject_position(b.to_global(bounds.get_endpoint(j)))/viewport
		check(xy.x>.005 and xy.x<.56 and xy.y>.128 and xy.y<.872,"bounds "+str(id)+" "+str(xy))

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.save_enabled=false
	TranslationServer.set_locale("ro")
	h.data.unlocked=range(31)
	h.data.day=5
	h.data.slots=6
	h.person="Ancuta"
	h.seat_guests(0)
	h.motion=0
	var seen=[]
	var pours=[]
	var models=load("res://Han/sticle_rare.gd")
	for id in range(23,31):
		h.catalogue(id)
		var b=h.bottle_at(id)
		var box=b.mesh.get_aabb()
		print("BOTTLE ",id," ",b.mesh.resource_name," ",box)
		check(b.visible and b.mesh not in seen,"distinct "+str(id))
		check(abs(box.position.y)<.001 and box.end.y>.30 and box.end.y<.35 and box.size.z>.1,"pivot and volume "+str(id))
		check(b.get_active_material(0).albedo_texture!=null,"artwork "+str(id))
		seen.append(b.mesh)
		var bar_model=models.build(id,true)
		var shape=bar_model.get_aabb()
		check(bar_model not in pours and bar_model!=b.mesh,"distinct pour "+str(id))
		check(shape.size.y<box.size.y-.003 and shape.size.y>.24,"open lip "+str(id))
		pours.append(bar_model)
		await photo(id,28 if id==23 else 12)
		h.hide_bottle()
		check(not b.visible,"hide "+str(id))
	h.dialog.hide()
	h.bar.travel()
	await create_timer(.61).timeout
	for id in [23,24,25,26,28,29,30,27]:
		h.catalogue(id)
		for j in 5:await process_frame
		check_frame(id)
	await photo("pivnita",12)
	h.hide_bottle()
	h.bar.open()
	await create_timer(.48).timeout
	h.bar.pick(27)
	h.bar.serve()
	h.bar.dream_id=-1
	await photo("bar",23)
	check(h.bar.bottle.mesh==pours[4],"served SpecialBora")
	await create_timer(2.2).timeout
	h.bar.hide()
	h.preview_day(3,false)
	await create_timer(.62).timeout
	h.data.slots=6
	h.data.unlocked=range(23,31)
	h.data.drink=28
	seed(1541)
	h.challenge()
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	await photo("masa",47)
	print("TABLE ",h.table_ids)
	for i in h.table_ids.size():
		var id=h.table_ids[i]
		check(h.samples[i].mesh==h.bottle_at(id).mesh,"table "+str(id))
	h.queue_free()
	for i in 10:await process_frame
	print("STICLE failures ",failures)
	quit(failures)