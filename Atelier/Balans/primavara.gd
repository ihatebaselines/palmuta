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
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.gallery_open(true)
	await process_frame
	h.select(4)
	await process_frame
	var movie=h.cutscene
	check(movie.index==9 and movie.orchard!=null,"livada")
	for stamp in [.91,3.8,6.41,9.3,11.8,14.4,15.2,16.2]:
		movie.tick(stamp-movie.age)
		await snap("primavara"+str(int(stamp)),.14)
		print("CHECK ",stamp," ",h.cam.position)
	key(KEY_SPACE)
	await create_timer(.48).timeout
	key(KEY_ESCAPE)
	await process_frame
	print("CHECK finish ",h.mode)
	h.queue_free()
	await process_frame
	await create_timer(.8).timeout
	quit(err)