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

	h.mute=false
	h.songs=true
	h.skip_sound=false
	key(KEY_F8)
	check(h.gallery,"Open projection")
	h.select(0)
	var last=-1
	var tick=0
	while h.gallery and h.mode!="dialog":
		if h.cutscene and h.cutscene.index!=last:
			last=h.cutscene.index
			print("CUT ",last," ",tick/24.)
		if tick%24==4 and last==9:print("BGM ",h.upper.audience.playing," ",h.upper.audience.volume_db)
		await process_frame
		tick+=1
	check(last==9,"All endings")
	key(KEY_ESCAPE)
	h.queue_free()
	await process_frame
	await process_frame
	quit(err)
