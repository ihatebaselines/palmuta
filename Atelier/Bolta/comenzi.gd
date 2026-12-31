extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		errors+=1
		printerr("FAIL ",n)
	else:print("OK ",n)
func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=k
	e.keycode=k
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func snap(tag,seconds=.6):
	await create_timer(seconds).timeout
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	var b=h.velvet
	h.finish_intro()
	var origin=h.player.position
	press(KEY_J)
	await snap("JurnalPauza")
	check(h.mode=="journal" and b.screen=="journal","J opens book")
	var music=h.songs
	press(KEY_M)
	check(h.songs!=music,"toggle music in journal")
	press(KEY_M)
	h.data.shots=3
	h.data.bronze=true
	h.data.totals.beers=2
	await snap("JurnalIan")
	h.data=h.NEW.duplicate(true)
	b.items.Optiuni.pressed.emit()
	await snap("Configurare")
	b.items.Taste.pressed.emit()
	await snap("Taste")
	press(KEY_RIGHT)
	check(b.pick==8,"right column")
	press(KEY_LEFT)
	check(b.pick==0,"left column")
	b.items.Bind6.pressed.emit()
	press(KEY_W)
	check(h.binds.listening==KEY_C and h.binds.codes[KEY_C]==KEY_C,"conflict")
	press(KEY_Q)
	check(h.binds.codes[KEY_C]==KEY_Q and not h.binds.listening,"custom rear")
	b.items.Bind7.pressed.emit()
	press(KEY_ESCAPE)
	check(b.screen=="bindings" and not h.binds.listening,"cancel capture")
	b.items.Bind7.pressed.emit()
	press(KEY_R)
	var config=ConfigFile.new()
	h.binds.save(config)
	h.binds.reset()
	h.binds.restore(config)
	check(h.binds.codes[KEY_J]==KEY_R and h.binds.codes[KEY_C]==KEY_Q,"restore keys")
	press(KEY_ESCAPE)
	check(b.screen=="settings","back to settings")
	b.advance_preset()
	check(b.preset_index()==2 and root.msaa_3d==2,"quality")
	b.advance_option("Scara",-1)
	check(b.preset_index()==3 and is_equal_approx(root.scaling_3d_scale,.9),"manual")
	b.advance_preset()
	check(b.preset_index()==0,"performance")
	b.advance_preset()
	b.advance_option("Mouse")
	b.items.Comenzi.pressed.emit()
	await snap("GhidNou",.57)
	check(h.mode=="dialog" and h.ui.get_node("Replici").text.contains("Esc / R"),"guide shows custom key")
	press(KEY_ESCAPE)
	check(h.mode=="journal" and b.screen=="settings","guide back to settings")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	check(h.mode=="walk" and h.player.position==origin and h.sensitivity==1.1,"resume same spot")
	press(KEY_J)
	check(h.mode=="walk","old key unbound")
	press(KEY_R)
	check(h.mode=="journal","new key")
	b.reset_bindings()
	check(h.binds.codes[KEY_C]==KEY_C,"restore C")
	b.items.Album.pressed.emit()
	await process_frame
	check(h.mode=="album","album")
	press(KEY_ESCAPE)
	press(KEY_J)
	check(h.mode=="walk","J resume")
	press(KEY_ESCAPE)
	check(h.mode=="journal","esc opens book")
	press(KEY_ESCAPE)
	await process_frame
	check(h.mode=="walk" and not root.disable_3d,"3D restored")
	press(KEY_ESCAPE)
	b.items.Acasa.pressed.emit()
	await create_timer(.72).timeout
	check(h.mode=="menu" and b.screen=="main","title")
	b.items.Setari.pressed.emit()
	b.advance_option("Limba")
	await snap("SetariEngleza")
	b.items.Taste.pressed.emit()
	b.items.Bind6.pressed.emit()
	press(KEY_V)
	check(h.binds.text(KEY_C)=="V","rebind at title")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	check(h.mode=="menu" and b.screen=="main","settings to title")
	b.reset_bindings()
	b.advance_option("Limba")
	# Write real settings only under the isolated test APPDATA.
	var isolated=ProjectSettings.globalize_path("user://").replace("\\","/").contains("/Atelier/Bolta/")
	if isolated:
		h.test_mode=false
		b.listen(KEY_C)
		h.binds.assign(KEY_V)
		b.advance_preset()
		h.test_mode=true
		var disk=ConfigFile.new()
		check(disk.load(b.CONFIG)==OK,"settings on disk")
		h.binds.reset()
		b.preferences.Mouse=.1
		b.preferences.Contur=0
		b.load_options(disk)
		check(h.binds.text(KEY_C)=="V" and h.sensitivity==1.1 and b.preset_index()==2,"reload keys, sensitivity and graphics")
		h.profile="user://relief-test.cfg"
		h.save_enabled=true
		h.data=h.NEW.duplicate(true)
		h.data.totals.beers=5
		h.reset_bathroom()
		h.data.totals.beers+=1
		h.commit()
		h.data=h.NEW.duplicate(true)
		h.read_save()
		check(h.data.relief_ml==2500 and not h.needs_bathroom(),"bathroom progress saved")
		var legacy=ConfigFile.new()
		legacy.load(h.profile)
		legacy.erase_section_key("han","relief_ml")
		legacy.save(h.profile)
		h.data=h.NEW.duplicate(true)
		h.read_save()
		check(h.data.relief_ml==3000 and not h.needs_bathroom(),"old totals never count as a new drink")
		h.save_enabled=false
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	print("CHECK errors ",errors)
	quit(errors)
