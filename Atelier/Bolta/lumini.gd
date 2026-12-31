extends SceneTree
# Run with a graphics driver. PALMUTA_VIEWS=tur tests the three presets
# against a green background. Any other prefix writes a review gallery.
var h
var dest="res://Atelier/Bolta/"
var prefix=OS.get_environment("PALMUTA_VIEWS")
var errors=0
var sweep=prefix=="tur"

func _init():call_deferred("go")

func check(v,tag):
	if not v:
		printerr("FAIL ",tag)
		errors+=1

func snap(tag,foot,where,pitch=67.,wait=20):
	h.player.position=foot
	h.cam.position=foot+Vector3.UP*1.57
	h.cam.fov=pitch
	h.cam.look_at(where)
	for i in wait:await process_frame
	await RenderingServer.frame_post_draw
	var ms=Time.get_ticks_usec()
	var samples=1 if sweep else 12
	for i in samples:await RenderingServer.frame_post_draw
	var dt=(Time.get_ticks_usec()-ms)/(1000.*samples)
	var img=root.get_texture().get_image()
	check(not img.is_empty(),tag)
	var holes=0
	for y in range(6,img.get_height()-4,12):
		for x in range(6,img.get_width()-4,12):
			var color=img.get_pixel(x,y)
			if color.g>.85 and color.r<.05 and color.b<.05:
				# Beyond the front wall the piano stands in the open courtyard.
				var ray=h.cam.project_ray_normal(Vector2(x,y))
				var outside=ray.z>0. and (foot.z>3.6 or (foot.y==0. and foot.z>2.42))
				if ray.y<=0. or not outside:holes+=1
	check(holes<8,tag+" void "+str(holes))
	if not sweep or holes>=8:img.save_jpg(dest+prefix+tag+".jpg",.97)
	if sweep:return
	print("TAKE ",tag," ms %.2f"%dt," calls ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," shadow lights ",h.lighting.strongest.size())

func go():
	if DisplayServer.get_name()=="headless":
		printerr("This test needs a display driver.")
		quit(1)
		return
	OS.set_environment("PALMUTA_TEST","1")
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process_unhandled_input(false)
	h.skip_sound=true
	h.finish_intro()
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.travel_to(Vector3(0,0,2.96),0.,-.1)
	h.mode="dialog"
	h.dialog.hide()
	h.hud.show()
	for el in h.hud.get_children():
		if el is CanvasItem and el.name!="Film":el.hide()
	seed(452)
	if sweep:
		h.lighting.env.background_mode=Environment.BG_COLOR
		h.lighting.env.background_color=Color.GREEN
	print("renderer ",RenderingServer.get_video_adapter_name())
	print("Quality ",h.lighting.quality)
	if sweep:
		await tour()
	else:
		await gallery()
	h.queue_free()
	# With --fixed-fps and no vsync the last idle frames can take only
	# milliseconds. Give the audio driver real time to release playback.
	for i in 12:
		await process_frame
		OS.delay_msec(16)
	print("LUMINI errors ",errors)
	quit(errors)

func tour():
	var stops=[
		Vector3(.32,0,3.22),Vector3(-1.36,0,1.54),Vector3(2.16,0,1.64),
		Vector3(-4.3,0,2.46),Vector3(-6.43,0,.12),Vector3(5.58,0,.52),
		Vector3(-5.83,3.6,-4.78),Vector3(.32,3.6,-5.7),Vector3(-4.86,3.6,-8.89),
		Vector3(-10.23,-3.2,4.76),Vector3(-7.23,-3.2,8.29),Vector3(.4,0,5.75)]
	for q in [1,2,0]:
		h.velvet.preferences.Umbre=q
		h.velvet.apply_options()
		check(h.lighting.quality==q,"quality")
		for i in stops.size():
			var foot=stops[i]
			for a in 4:
				var aim=Vector3(sin(a*PI/2.-.13)*4.,1.29,-cos(a*PI/2.-.13)*4.)
				await snap("Q%dP%dA%d"%[q,i,a],foot,foot+aim,68.,9 if a==0 else 2)
		await snap("Q%dSala"%q,Vector3(.32,0,3.22),Vector3(-.25,1.29,-1.02),68.,10)
		check(h.lighting.contact.visible==(q>0),"contact")
		check(h.lighting.strongest.size()<=[0,3,5][q],"budget")
		check(h.lighting.strongest.is_empty()==(q==0),"active shadows")
		await snap("Q%dZar"%q,Vector3(2.16,0,1.64),Vector3(2.93,.77,.48),55.,10)
		await snap("Q%dSus"%q,Vector3(-5.83,3.6,-4.78),Vector3(-.35,4.,-3.32),70.,10)
		print("TEST quality ",q," views ",4*stops.size()+3)

func gallery():
	h.lighting.set_quality(1)
	await snap("Sala",Vector3(.32,0,3.22),Vector3(-.25,1.29,-1.02),68.,42)
	await snap("Vatra",Vector3(-1.36,0,1.54),Vector3(-3.31,1.,-2.13))
	await snap("Masa",Vector3(-.685,0,1.78),Vector3(-.05,.838,.04),59.)
	var central=h.lighting.table_wick
	var overlapping=0
	for lamp in h.find_children("*","OmniLight3D",true,false):
		if lamp.is_visible_in_tree() and lamp.light_energy>0. and lamp.global_position.distance_to(Vector3(0,.8,.125))<lamp.omni_range:overlapping+=1
	print("Point lights at table center ",overlapping)
	check(overlapping<=8,"wick budget")
	h.leisure.act("Fitil0")
	check(not central.visible,"wick off")
	h.toast.hide()
	await snap("Stins",Vector3(-.685,0,1.78),Vector3(-.05,.838,.04),59.)
	h.leisure.act("Fitil0")
	check(central.visible,"wick on")
	h.toast.hide()
	await snap("Salon",Vector3(1.11,0,2.67),Vector3(4.46,1.12,-.42))
	await snap("Scara",Vector3(-4.3,0,2.46),Vector3(-9.72,-1.34,2.46))
	await snap("Beci",Vector3(-10.23,-3.2,4.76),Vector3(-7.16,-2.16,10.81),69.,36)
	await snap("Sus",Vector3(-5.83,3.6,-4.78),Vector3(-.35,4.,-3.32),70.,36)
	await snap("Hol",Vector3(-7.76,3.6,-6.05),Vector3(1.,4.46,-6.8))
	await snap("Pat",Vector3(-4.86,3.6,-8.89),Vector3(-4.15,4.62,-11.95))
	await snap("Curte",Vector3(.4,0,5.75),Vector3(-3.92,4.0,6.22))
	await snap("Pian",Vector3(.4,0,5.75),Vector3(-.84,.99,6.14))
	await snap("Zar",Vector3(2.16,0,1.64),Vector3(2.93,.77,.48),55.)
	h.lighting.set_quality(2)
	await snap("Detaliu",Vector3(-.685,0,1.78),Vector3(-.05,.838,.04),59.)
	check(central.shadow_enabled,"detailed candle")
	h.lighting.set_quality(0)
	await snap("Min",Vector3(-.685,0,1.78),Vector3(-.05,.838,.04),59.)
