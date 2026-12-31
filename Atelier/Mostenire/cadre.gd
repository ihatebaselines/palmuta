extends SceneTree
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	h.fresh_game()
	h.finish_intro()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	print("DEVICE ",RenderingServer.get_video_adapter_name()," / ",root.size)
	for i in 3:
		h.velvet.preferences.merge(h.velvet.PRESETS[i],true)
		h.velvet.apply_options()
		for j in 35:await process_frame
		var samples=[]
		var start=Time.get_ticks_usec()
		var last=start
		while Time.get_ticks_usec()-start<4000000:
			await process_frame
			var now=Time.get_ticks_usec()
			samples.append(now-last)
			last=now
		samples.sort()
		print("BENCH ",h.velvet.PRESET_NAMES[i][0]," ",h.mode," / %.1f FPS / p95 %.2f ms / %.1f MiB tex / %.1f MiB VRAM / %d calls"%[samples.size()*1000000.0/(last-start),samples[int(samples.size()*.95)]/1000.,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	h.queue_free()
	for i in 8:await process_frame
	quit()
