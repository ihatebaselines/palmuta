extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,tag):
	if v:print("OK ",tag)
	else:
		printerr("FAIL ",tag)
		errors+=1
func snap(tag):
	if DisplayServer.get_name()=="headless":return
	await create_timer(.52).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func look(tag,eye,where,angle=55.):
	h.cam.position=eye
	h.cam.fov=angle
	h.cam.look_at(where)
	await snap(tag)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process_unhandled_input(false)
	h.skip_sound=true
	h.finish_intro()
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.data.mocan=true
	h.travel_to(Vector3(-15,-3.2,15.92),PI,-.2)
	h.mode="dialog"
	h.dialog.hide()
	h.hud.hide()
	h.hud.show()
	for el in h.hud.get_children():
		if el is CanvasItem and el.name!="Film":el.hide()
	h.player.position=Vector3(-6,3.6,-4.88)
	await look("Sus",Vector3(-6.48,5.13,-4.96),Vector3(-3.41,4.35,-3.39),73.)
	await look("Balcon",Vector3(-5.1,5.13,-4.23),Vector3(-.84,2.38,.26),72.)
	h.player.position=Vector3(-5,0,1.66)
	await look("Jos",Vector3(-5.21,1.56,1.19),Vector3(-7.29,-1.2,2.35),69.)
	await look("Trepte",Vector3(-4.3,1.57,2.46),Vector3(-9.72,-1.34,2.46),69.)
	await look("DinHan",Vector3(-2.01,1.54,2.59),Vector3(-6,2.,-2.),68.)
	h.player.position=Vector3(-14.,-3.2,1.14)
	h.data.day=3
	h.seat_guests(3)
	await look("Scalda",Vector3(-13.95,-1.8,1.1),Vector3(-15.251,-2.36,.06),72.)
	h.queue_free()
	await process_frame
	await create_timer(.44).timeout
	quit(errors)
