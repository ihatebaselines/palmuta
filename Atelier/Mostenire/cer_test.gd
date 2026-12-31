extends SceneTree
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	var cam=Camera3D.new()
	root.add_child(cam)
	var previous=-1
	for i in [1,2,1,2,1]:
		var env=Environment.new()
		env.background_mode=Environment.BG_SKY
		env.sky=preload("res://Han/cer_gilau.gd").make_sky(i)
		env.sky.sky_material=ProceduralSkyMaterial.new()
		cam.environment=env
		# Simulate a skipped shot without a rendered frame.
		cam.environment=null
		env=null
		for j in 5:await process_frame
		var usage=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
		print("Sky ",i," ",usage)
		if i==1:
			if previous>=0 and usage>previous:
				push_error("Skipped sky left extra textures")
				quit(1)
				return
			previous=usage
	cam.queue_free()
	for j in 10:await process_frame
	quit()
