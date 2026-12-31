extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,tag):
	if v:print("OK ",tag)
	else:
		printerr("FAIL ",tag)
		errors+=1

func from_floor(tag,feet,where):
	var look=Transform3D(Basis.IDENTITY,feet+Vector3.UP*1.57).looking_at(where).basis.get_euler()
	h.travel_to(feet,look.y,look.x)
	await create_timer(.76).timeout
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var purple=0
	for x in range(0,frame.get_width(),6):
		for y in range(0,frame.get_height(),6):
			var c=frame.get_pixel(x,y)
			if c.b>c.r*1.18 and c.r>c.g*1.35 and c.b>.23:purple+=1
	print(tag," violet samples ",purple," lights ",h.stair_glow," at ",h.player.position)
	check(purple<450,tag)
	frame.save_jpg("res://Preview/Bolta/"+tag+".jpg",.97)

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	if not OS.get_user_data_dir().replace("\\","/").contains("Atelier/Bolta"):
		printerr("Run with isolated APPDATA in Atelier/Bolta")
		quit(1)
		return
	var cfg=ConfigFile.new()
	cfg.set_value("video","motion",2)
	cfg.set_value("video","Limba","ro")
	cfg.save("user://preferinte.cfg")
	var splash=load("res://Han/PLM.tscn").instantiate()
	root.add_child(splash)
	current_scene=splash
	await create_timer(1.).timeout
	splash.skipping=true
	while is_instance_valid(splash):await process_frame
	await create_timer(1.1).timeout
	h=current_scene
	check(h.motion==2 and h.lens_gain==2.,"legacy migration")
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.data.seen=true
	h.start(false)
	await create_timer(.82).timeout
	await from_floor("ScaraDeSus",Vector3(-5.18,0,1.19),Vector3(-7.3,-1.2,2.4))
	check(h.stair_glow<.18,"dark from behind the rail")
	await from_floor("Coborare",Vector3(-6.48,-1.34,2.46),Vector3(-9.85,-1.75,2.46))
	check(h.stair_glow>.86,"gradual light inside")
	await from_floor("BeciJos",Vector3(-11.,-3.2,3.8),Vector3(-11.,-1.6,16.3))
	await from_floor("Balustrada",Vector3(-6.48,3.6,-4.96),Vector3(-3.41,4.35,-3.39))
	await from_floor("GalerieSus",Vector3(-4.83,3.6,-4.43),Vector3(-.84,2.38,.26))
	await from_floor("GalerieEst",Vector3(6.43,3.6,-4.49),Vector3(-.88,2.22,1.2))
	h.title_screen()
	h.velvet.page("settings")
	h.velvet.advance_option("Limba")
	h.velvet.advance_option("Mouse")
	h.velvet.advance_option("Efecte",-1)
	check(cfg.load("user://preferinte.cfg")==OK and cfg.get_value("video","motion")==2 and cfg.get_value("video","Limba")=="en" and cfg.get_value("video","Mouse")==1.2 and cfg.get_value("video","Efecte")==1.5,"preferences on disk")
	h.queue_free()
	await process_frame
	await create_timer(.55).timeout
	print("NIGHT errors ",errors)
	quit(errors)
