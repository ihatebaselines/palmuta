extends SceneTree
var h
var err=0
var render=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func snap(tag,dt=.35):
	await create_timer(dt).timeout
	if not render:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Balans/"+tag+".jpg",.96)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func key(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=code
		e.physical_keycode=code
		root.push_input(e,true)
func click(pt):
	for pressed in [true,false]:
		var e=InputEventMouseButton.new()
		e.pressed=pressed
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=pt
		root.push_input(e,true)
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(.76).timeout
	h.leave()
	await create_timer(.65).timeout
	for n in h.tray[0].mesh.get_surface_count():
		var surf=h.tray[0].mesh.surface_get_material(n)
		var pts=h.tray[0].mesh.surface_get_arrays(n)[0]
		var bounds=AABB(pts[0],Vector3.ZERO)
		for p in pts:bounds=bounds.expand(p)
		print("CHECK material ",surf.resource_name," ",bounds,h.tray[0].scale)
	for i in 7:
		h.data.day=mini(i,5)
		h.seat_guests(h.data.day)
		if i<5:
			h.visit("Purcar")
			await snap("actor"+str(i),.72)
			h.select(0 if i==3 else 1)
		else:
			h.data.ending=[1]
			h.data.keys=["secret_Aur","secret_Carte","Petruț_invins"]
			await h.challenge_secret(10-i)
		await snap("oferta"+str(i),.65)
		print("CHECK offer ",h.opponent," ",h.mode," ",h.phase," ",h.table_fx.visible)
		check(h.phase=="offer" and h.table_fx.visible,"offer "+str(i))
		click(h.table_fx.offer_choices[0].get_global_rect().get_center())
		await snap("start"+str(i),.89)
		await snap("mana"+str(i),4.4)
		print("CHECK play ",h.opponent," ",h.mode," ",h.table_fx.visible," ",h.get_node("Muzica").stream.resource_path)
		check(h.game_view and not h.quick_cup and h.cards.visible and h.table_fx.visible,"table "+str(i))
		h.leave()
		await create_timer(.77).timeout
	print("CHECK all ",err)
	h.queue_free()
	await process_frame
	await create_timer(.7).timeout
	OS.delay_msec(300)
	quit(err)