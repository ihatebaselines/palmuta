extends SceneTree
var h
var errors=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
	else:print("OK ",n)
func click(button):
	await create_timer(.48).timeout
	var p=button.get_global_rect().get_center()
	var e=InputEventMouseMotion.new()
	e.position=p
	root.push_input(e,true)
	for pressed in [true,false]:
		var m=InputEventMouseButton.new()
		m.button_index=MOUSE_BUTTON_LEFT
		m.pressed=pressed
		m.position=p
		root.push_input(m,true)
		await process_frame
	await create_timer(.21).timeout
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	h.slot_dir="res://Atelier/Extindere/save%d/"%Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(h.slot_dir)
	h.save_enabled=true
	h.use_slot(1)
	h.commit()
	await create_timer(.5).timeout
	await click(h.menu.get_node("Nou"))
	check(h.column.get_node("Titlu").text=="Joc nou" and h.game_confirm,"New Game click")
	await click(h.buttons[1])
	check(h.next_slot==2,"slot 2")
	await click(h.buttons[1])
	check(h.slot==2 and h.mode=="intro" and h.data.hard and h.intro<0,"hard prologue")
	if errors:quit(1);return
	h.finish_intro()
	h.data.coins=176
	h.commit()
	h.title_screen()
	await click(h.menu.get_node("Salvari"))
	await click(h.buttons[3])
	await click(h.buttons[2])
	check(h.slot==3 and h.data.coins==176,"clone")
	h.data.coins=68
	h.commit()
	h.load_slot(2)
	check(h.data.coins==176 and h.data.hard,"isolated")
	h.load_slot(1)
	check(h.data.coins==52 and not h.data.hard,"original")
	h.confirm_game(3)
	h.fresh_game(false)
	h.finish_intro()
	check(not h.data.hard and h.data.coins==52 and DirAccess.get_files_at(h.slot_dir).size()==5,"backup before replace")
	for i in [1,2,0,3]:
		h.visit("Intrare")
		h.end_story(i)
		for s in 18:
			if h.mode!="film":break
			h.cutscene.tick(.96)
			await process_frame
		check(h.data.ending.has(i),"film "+str(i))
		await create_timer(1.).timeout
		if i!=3:await h.leave()
	h.queue_free()
	await create_timer(.3).timeout
	print("FAILURES ",errors)
	quit(errors)
