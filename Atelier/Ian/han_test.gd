extends SceneTree
var h
var errors=[]
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,s):
	if not v:
		errors.append(s)
		printerr("FAIL ",s)
func shot(tag,p,look):
	h.cam.global_position=p
	h.cam.look_at(look)
	for i in 12:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Atelier/Ian/"+tag+".jpg",.9)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	if h.camera_tween:h.camera_tween.kill()
	for step in 21:await process_frame
	h.mute=true
	h.set_process(false)
	h.set_physics_process(false)
	h.save_enabled=false
	h.data.day=5
	h.data.mocan=true
	h.data.somes=true
	h.data.keys.append("Purcar_invins")
	h.seat_guests(4)
	h.mode="walk"
	h.cinematic=false
	h.game_view=false
	var a=h.program
	h.player.position=Vector3(-4.22,0,1.36)
	await process_frame
	a.dust_time=4.5
	a.hunt_time=15.
	await shot("Bora",Vector3(-4.42,1.69,1.426),Vector3(-4.83,.77,0))
	print("vacuum ",a.player.current_animation," ",a.port," ",a.handle)
	check(a.cleaner.visible and not h.actor.visible and a.vacuum.visible and a.tube.get_surface_count()==1,"vacuum")
	check(a.searcher.visible and a.searcher.position.x>3.5,"Cipri")
	check(a.coins.size()==12,"coins")
	check(a.a.mocan.position.z< -12.,"Mocan")
	var before=a.handle.global_position
	for i in 11:await process_frame
	print("Grip travel ",before.distance_to(a.handle.global_position))
	check(before.distance_to(a.handle.global_position)>.02,"animated")
	h.player.position=Vector3(4.,0.,5.73)
	await shot("Cipri",Vector3(3.79,1.55,5.26),a.searcher.position)
	await shot("Purcar",Vector3(1.,1.5,-.81),Vector3(.64,1.1,-1.92))
	check(a.cointray.visible,"counting")
	h.data.day=0
	h.seat_guests(0)
	for n in 3:await process_frame
	check(not a.cleaner.visible and not a.searcher.visible and h.actor.visible,"next game")
	h.set_process(true)
	h.set_physics_process(true)
	h.travel_to(Vector3(0,0,1.7),0.,-.16)
	h.purcar()
	h.select(1)
	if h.lesson.visible:h.lesson.close()
	for i in 42:await process_frame
	print("HUD ",h.mode," ",h.phase," ",h.bilan.live)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Atelier/Ian/Oferta.jpg")
	print("FAILURES ",errors)
	h.queue_free()
	await process_frame
	quit(errors.size())
