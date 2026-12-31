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
	print(tag,' ',render,' ',root.get_texture().get_image().save_jpg("res://Preview/Balans/"+tag+".jpg",.96))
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
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(.76).timeout
	for pt in [[4.13,.14,PI,"parter1"],[-5.25,.84,0.,"parter2"],[-1.53,.61,PI,"parter3"],[-4.8,-1.65,PI,"parter4"]]:
		h.travel_to(Vector3(pt[0],0,pt[1]),pt[2],-.17)
		await snap(pt[3],.24)
	h.queue_free()
	await process_frame
	await process_frame
	quit(err)
