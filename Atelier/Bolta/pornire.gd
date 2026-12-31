extends SceneTree
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
	else: print("OK ",n)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var entry=ProjectSettings.get_setting("application/run/main_scene")
	check(entry=="res://Han/PLM.tscn","project entry")
	var splash=load(entry).instantiate()
	root.add_child(splash)
	current_scene=splash
	var t=Time.get_ticks_msec()
	await create_timer(.8).timeout
	check(is_instance_valid(splash) and splash.music.playing and splash.music.get_playback_position()>.2,"music during load")
	print("LENGTH ",splash.music.stream.get_length()," LOADING ",splash.loading)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/Pornire.jpg",.97)
	await create_timer(9.4).timeout
	check(is_instance_valid(splash) and splash.visible and splash.music.playing and splash.logo.modulate.a>.96,"logo and music after 10 seconds")
	var first=false
	while is_instance_valid(splash) and Time.get_ticks_msec()-t<28000:
		if not first and splash.packed:
			print("MAIN PACKED at test checkpoint")
			first=true
		await process_frame
	await create_timer(.65).timeout
	var h=current_scene
	print("Elapsed ms incl menu ",Time.get_ticks_msec()-t)
	check(h and h.scene_file_path=="res://main.tscn","entered main")
	if h and h.scene_file_path=="res://main.tscn":
		check(h.mode=="menu" and h.details.splash==null and not h.get_node("Bolta/PLMStudios").visible,"single splash")
		check(h.get_node("Muzica").playing and not h.get_node("Bolta/PLMStudios/Uvertura").playing,"only menu music")
		h.details.intro()
		check(h.get_node("Muzica").stream_paused and h.details.splash.music.playing,"direct main preview")
		var e=InputEventKey.new()
		e.pressed=true
		e.keycode=KEY_SPACE
		h.details.splash._input(e)
		await create_timer(.75).timeout
		check(h.details.splash==null and not h.get_node("Muzica").stream_paused,"skip and return")
		h.queue_free()
	await process_frame
	await create_timer(.45).timeout
	print("INTRO errors ",errors)
	quit(errors)
