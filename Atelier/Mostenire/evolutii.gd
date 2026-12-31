extends SceneTree
# Run with Godot --fixed-fps 30 --script res://Atelier/Mostenire/evolutii.gd
var h
var errors=0
var checks=0
var gui=false
var menu
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",msg)

func click(b):
	var p=menu.stage.camera.unproject_position(menu.stage.faces[b].global_position) if b is int else b.get_global_rect().get_center()
	var hover=InputEventMouseMotion.new()
	hover.position=p
	root.push_input(hover,true)
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=p
		event.pressed=pressed
		root.push_input(event,true)

func key(k):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=k
		e.physical_keycode=k
		root.push_input(e,true)

func capture(file):
	if not gui:return
	for i in 34:await process_frame
	await RenderingServer.frame_post_draw
	var prefix="masa-" if root.size.x>=1800 else "masa-720-"
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/"+prefix+file+".png"))

func trial():
	var before=h.data.duplicate(true)
	var camera=root.get_camera_3d()
	var saving=h.save_enabled
	key(KEY_F7)
	check(h.mode=="vise","F7 entry")
	await capture("f7")
	key(KEY_T)
	menu=h.evolutions
	if not menu or not menu.visible:
		check(false,"T from F7")
		return
	check(menu.card_id==6 and menu.demo and menu.balance==184,"open trial")
	check(menu.stage.camera==root.get_camera_3d() and not h.hud.visible,"3D table")
	key(KEY_2)
	await capture("test")
	click(menu.preview_button)
	check(menu.stage.preview.active and menu.stage.preview.state.doses==[4,30,16,24,8,11],"preview B")
	var board=menu.stage.preview
	var camera_pose=menu.stage.camera.transform
	for i in 5:await process_frame
	check(board.elapsed>0. and board.elapsed<.32 and board.effect.jet.get_surface_count()>0,"poison moves before impact")
	key(KEY_1)
	check(menu.stage.preview.state.doses==[16,20,28,30,20,23],"preview A incl. cap")
	for i in 14:await process_frame
	check(board.reached(0) and not board.reached(1) and board.drops==1,"first splash, not final frame")
	key(KEY_P)
	check(board.elapsed==0. and board.drops==0,"P restarts preview from the beginning")
	key(KEY_ENTER)
	check(menu.stage.preview.active and menu.balance==184,"preview cannot buy")
	key(KEY_ESCAPE)
	key(KEY_2)
	click(menu.buy)
	check(menu.tested and menu.balance==124 and menu.demo.paths.get(6)==2,"test path B")
	for i in 28:await process_frame
	var ritual=menu.stage.ritual
	check(ritual.active and ritual.paper.visible and ritual.paper.get_blend_shape_value(1)>.05 and ritual.flame.get_shader_parameter("power")>0.,"F7 burns the rejected branch")
	if h.motion==2:check(menu.stage.camera.transform.is_equal_approx(camera_pose),"camera stays still")
	key(KEY_ESCAPE)
	key(KEY_1)
	key(KEY_ENTER)
	check(menu.tested and menu.balance==124 and menu.demo.paths.get(6)==1,"retry A")
	for i in 63:await process_frame
	check(ritual.active and menu.stage.seal.visible and not ritual.paper.visible,"F7 stamps after burning")
	for i in 29:await process_frame
	await capture("testat")
	click(menu.buy)
	check(ritual.active and menu.tested and menu.balance==124 and menu.chosen==1,"free F7 replay")
	key(KEY_ESCAPE)
	key(KEY_A)
	check(menu.card_id==5,"previous")
	click(menu.browse[1])
	check(menu.card_id==6,"next")
	for i in 31:
		key(KEY_D)
		check(menu.card_id==(7+i)%31 and menu.balance==184,"browse "+str(i))
	key(KEY_F7)
	check(h.mode=="vise" and not menu.visible and h.bar.visible,"return F7")
	key(KEY_G)
	key(KEY_T)
	key(KEY_ESCAPE)
	check(h.bar.test_page==h.bar.TestPage.ENDINGS and h.mode=="vise","restore F7 page")
	key(KEY_ESCAPE)
	check(h.mode=="menu" and before==h.data and saving==h.save_enabled,"save and title unchanged")
	check(root.get_camera_3d()==camera and h.hud.visible,"original camera")
	print("F7 passed ",checks," checks, ",errors," failures")

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	gui=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	TranslationServer.set_locale("ro")
	for setting in [2,1,0]:
		h.motion=setting
		await trial()
		check(h.motion==setting,"motion setting unchanged")
	h.fresh_game()
	h.finish_intro()
	await process_frame
	TranslationServer.set_locale("ro")
	h.data.unlocked=range(31)
	h.data.coins=184
	h.person="Lada"
	h.data.card_levels[6]=3
	h.forge(6)
	h.select(0)
	menu=h.evolutions
	if not menu:
		printerr("FAIL no screen")
		quit(1)
		return
	await process_frame
	check(menu.visible and h.mode=="evolution" and not h.dialog.visible,"modal")
	key(KEY_ENTER)
	check(menu.chosen==0 and menu.buy.disabled,"empty selection")
	key(KEY_LEFT)
	key(KEY_ENTER)
	check(menu.chosen==1 and h.rank_of(6)==3 and menu.buy.disabled,"below level 5")
	key(KEY_ESCAPE)
	check(h.mode=="dialog" and h.dialog.visible and not menu.visible and h.data.coins==184,"escape returns to card")
	h.data.level=5
	h.data.coins=59
	h.select(0)
	key(KEY_RIGHT)
	menu.confirm()
	check(menu.buy.disabled and h.rank_of(6)==3 and h.data.coins==59,"too poor")
	h.data.coins=184
	await process_frame
	click(0)
	check(menu.chosen==1 and not menu.buy.disabled,"mouse left")
	click(1)
	check(menu.chosen==2 and not menu.stage.seal.visible and h.data.coins==184,"change without debit or stamping")
	await capture("bora")
	print("campaign screen")
	click(menu.back)
	check(h.mode=="dialog" and not menu.visible,"back click")
	h.select(0)
	check(menu.chosen==0 and menu.buy.disabled and not menu.stage.seal.visible,"reset on reopen")
	key(KEY_2)
	click(menu.buy)
	menu.confirm()
	check(menu.stage.ritual.active and h.data.coins==124,"locked until ritual completes")
	key(KEY_ESCAPE)
	check(h.mode=="dialog" and h.rank_of(6)==4 and h.data.paths.get(6)==2 and h.data.coins==124,"single charge")
	h.paths_menu(6)
	check(not menu.visible,"locked rank IV")
	h.data.card_levels[6]=3
	h.data.paths.clear()
	h.data.coins=184
	for lang in ["ro","en"]:
		print("Testing all cards ",lang)
		TranslationServer.set_locale(lang)
		for id in 31:
			h.data.card_levels[id]=3
			h.paths_menu(id)
			check(menu.visible and menu.current!=null and (id==6 or menu.symbol!=null),"textures "+str(id))
			key(KEY_1)
			check(menu.chosen==1 and not menu.buy.disabled,"left "+str(id))
			if lang=="ro" and id in [0,10,14,30]:await capture("ro"+str(id))
			key(KEY_RIGHT)
			check(menu.chosen==2 and menu.buy.accessibility_name.contains("60"),"right "+str(id))
			var snapshot=h.data.duplicate(true)
			for path in [2,1]:
				menu.choose(path)
				menu.preview()
				for clock in [.35,.71,1.,1.62,2.24]:menu.stage.preview.effect.update(clock)
				check(menu.stage.preview.active and menu.stage.preview.state.doses.size()==6 and h.data==snapshot,"isolated preview "+str(id)+"-"+str(path))
				menu.cancel()
			menu.choose(2)
			if lang=="en" and id in [13,17]:await capture("en"+str(id))
			await process_frame
			menu.cancel()
	h.person="Ancuta"
	h.motion=2
	h.forge(0)
	h.select(0)
	key(KEY_LEFT)
	click(menu.preview_button)
	for i in 12:await process_frame
	check(menu.stage.preview.active and menu.stage.preview.elapsed<1. and h.data.coins==184,"shop preview plays with motion off")
	key(KEY_ESCAPE)
	key(KEY_ENTER)
	for i in 28:await process_frame
	check(menu.stage.ritual.active and menu.stage.ritual.paper.visible and h.data.coins==124,"shop ritual plays with motion off")
	for i in 63:await process_frame
	check(h.rank_of(0)==4 and h.data.paths.get(0)==1 and h.data.coins==124 and h.mode=="dialog" and not menu.visible,"shop and enter")
	h.queue_free()
	for n in 10:await process_frame
	print("EVOLUTII ",checks," checks, ",errors," failures")
	quit(errors)
