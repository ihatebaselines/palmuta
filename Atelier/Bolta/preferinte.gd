extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,tag):
	if v:print("OK ",tag)
	else:
		printerr("FAIL ",tag)
		errors+=1
func snap(tag):
	if DisplayServer.get_name()=="headless":return
	await create_timer(.52).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	var book=h.velvet
	h.motion=2
	book.page("settings")
	await snap("SetariRO")
	check(h.lens_gain==2.,"default x2 even with motion disabled")
	book.items.Limba.pressed.emit()
	await snap("SettingsEN")
	check(h.tr("Începe seara")=="Start the evening" and h.tr("Ziua 2   ·   Robi")=="Day 2   ·   Robi","EN strings")
	for key in book.SETTINGS:
		var old=book.preferences[key]
		book.items[key].pressed.emit()
		check(old!=book.preferences[key],key)
		book.advance_option(key,-1)
	book.advance_option("Unghi",1)
	book.advance_option("Mouse",1)
	book.page("main")
	await snap("MainEN")
	book.page("settings")
	book.controls()
	await snap("KeysEN")
	book.end_controls()
	book.page("main")
	h.bar.test_menu()
	await snap("F7EN")
	h.bar.back()
	await process_frame
	h.finish_intro()
	check(is_equal_approx(h.cam.fov,72.) and is_equal_approx(h.sensitivity,1.1),"walking settings")
	h.travel_to(Vector3(0,0,2.52),0,-.106)
	await snap("InnEN")
	check(not h.room.get_node("GunoiNicu").visible,"bath before Nicu")
	h.data.day=3
	h.seat_guests(3)
	check(h.room.get_node("GunoiNicu").visible,"bath after Nicu")
	h.data.day=0
	h.seat_guests(0)
	h.data.alcohol=20
	h.data.night_cap=80
	h.remember_glass(6,20)
	h.refresh()
	await create_timer(1.38).timeout
	await snap("Bora25")
	check(absf(h.rolls-.50)<.01 and h.drift==0. and h.mix_a==Vector4.ZERO and h.mix_c.x>0,"25 BAC, 50 lens, Bora only, stable camera")
	h.data.alcohol=80
	h.refresh()
	for k in h.GLASS_STYLE.size():h.remember_glass(k,10)
	await create_timer(1.55).timeout
	await snap("Toate200")
	check(h.rolls>1.99 and h.data.aromas.min()>0 and h.film.get_shader_parameter("ameteala")>1.99,"100 BAC, 200 lens, twelve layers")
	book.advance_option("Efecte")
	await create_timer(2.4).timeout
	check(h.rolls<.01 and h.data.alcohol==80,"filters disabled, alcohol unchanged")
	book.advance_option("Efecte",-1)
	h.dilute(80,0)
	h.data.alcohol=0
	h.refresh()
	await process_frame
	await process_frame
	check(h.mix_a==Vector4.ZERO and h.mix_c==Vector4.ZERO and h.mix_b==Vector4.ZERO,"all layers cleared")
	h.upper.chess_menu()
	await snap("ChessEN")
	h.challenge()
	await snap("DuelEN")
	book.advance_option("Limba")
	await snap("DuelRO")
	check(h.tr("Începe seara")=="Începe seara","return RO")
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	print("OPTIONS errors ",errors)
	quit(errors)
