extends SceneTree
var h
var menu
var errors=0
var still_camera="still-camera" in OS.get_cmdline_user_args()
var prefix="res://Atelier/Mostenire/"
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		errors+=1

func show_frames(n:int,label=""):
	for j in n:
		await process_frame
		if menu and menu.stage.ritual.active and j+1==n:
			var fx=menu.stage.ritual
			var winner=menu.stage.faces[menu.chosen-1]
			check(absf(winner.position.x)<.24 and absf(fx.paper.position.x)<.24,"kept inside frame")
			if fx.seconds>2.:check(absf(winner.position.x)<.012,"stamp centred")
		if still_camera and label not in ["Val","Jar"]:continue
		if DisplayServer.get_name()!="headless" and label and j+1==n:
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path(prefix+label+".png"))

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	await process_frame
	h.save_enabled=false
	h.motion=2 if still_camera else 0
	if still_camera:prefix+="fix-"
	TranslationServer.set_locale("ro")
	h.data.unlocked=range(31)
	h.data.level=5
	h.data.card_levels[6]=3
	h.data.coins=184
	h.person="Lada"
	h.forge(6)
	h.select(0)
	menu=h.evolutions
	if not menu:
		quit(2)
		return
	await show_frames(23)
	menu.choose(1)
	await show_frames(22,"Alegere")
	menu.preview()
	await show_frames(27,"Val")
	await show_frames(39,"Rezultat")
	await show_frames(15)
	menu.cancel()
	await show_frames(18)
	menu.confirm()
	await show_frames(14,"Ridicare")
	await show_frames(14,"Jar")
	check(menu.stage.ritual.paper.get_blend_shape_value(1)>.38*menu.stage.action_strength,"Blender curve")
	await show_frames(11,"Rasucire")
	await show_frames(24,"Sigiliu")
	check(menu.stage.seal.visible,"wax")
	await show_frames(22,"Pecete")
	await show_frames(6)
	check(h.mode=="dialog" and h.data.coins==124 and h.rank_of(6)==4,"paid once")
	h.data.card_levels[6]=3
	h.data.paths.clear()
	h.paths_menu(6)
	menu.choose(2)
	await show_frames(35)
	menu.confirm()
	await show_frames(29,"Inv")
	menu.cancel()
	check(h.data.coins==64 and h.data.paths.get(6)==2,"second branch")
	h.queue_free()
	for j in 6:await process_frame
	print("RITUAL ",errors," failures")
	quit(errors)
