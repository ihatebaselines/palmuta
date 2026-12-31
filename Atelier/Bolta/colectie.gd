extends SceneTree
var h
var errors=0

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,n):
	if v:print("OK ",n)
	else:
		printerr("FAIL ",n)
		errors+=1
func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=k
	e.keycode=k
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func click(b):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=b.get_global_rect().get_center()
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func snap(n):
	await create_timer(.72).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+n+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.motion=0
	TranslationServer.set_locale("ro")
	h.finish_intro()
	await create_timer(.5).timeout
	var a=h.album
	press(KEY_ESCAPE)
	await snap("JurnalAlbum")
	check(h.mode=="journal" and h.velvet.items.Album.is_visible_in_tree() and h.velvet.items.Album.get_global_rect().end.y<720,"journal link")
	click(h.velvet.items.Album)
	await snap("CartiNegre")
	check(h.mode=="album" and a.visible and h.data.found_cards.is_empty() and h.data.badges.is_empty() and a.slots.size()==31,"new save has 31 black cards")
	press(KEY_LEFT)
	check(a.selected==30,"arrow wraps")
	press(KEY_RIGHT)
	press(KEY_DOWN)
	check(a.selected==8,"arrow down")
	press(KEY_TAB)
	check(a.achievements and not a.slots[0].visible,"achievement page")
	press(KEY_TAB)
	press(KEY_ESCAPE)
	await create_timer(.6).timeout
	check(h.mode=="journal" and not a.visible and root.disable_3d,"escape back to journal")
	press(KEY_ESCAPE)
	check(h.mode=="walk","return to game")
	h.data.shots=3
	h.data.bronze=true
	h.data.somes=true
	h.journey()
	await create_timer(.48).timeout
	check(h.velvet.items.Acasa.get_global_rect().end.y<720 and h.velvet.items.Reia.position.y>0,"journal with trophy and hints")
	h.data=h.NEW.duplicate(true)
	h.velvet.resume_walk()
	h.motion=2
	h.profile="user://colectie_test.cfg"
	h.save_enabled=true
	var legacy=ConfigFile.new()
	legacy.set_value("han","day",2)
	legacy.set_value("han","rivals",{"0":{"beaten":1,"card":4,"counter":1},"5":{"counter":-1,"card":300}})
	legacy.set_value("han","unlocked",[0,1,11,4,7])
	legacy.save(h.profile)
	h.read_save()
	check(h.data.found_cards==[4,1] and h.data.badges.has(0) and h.data.badges.has(2) and h.data.badges.has(1),"recover campaign, used cards and past wins, no bottle-only discovery")
	h.data.friendship.trust=60
	h.data.card_levels[14]=2
	h.data.pages=[0,1,2]
	h.data.chess=[0]
	h.data.keys=["fir_0","fir_1","fir_2","fir_3"]
	h.data.somes=true
	await h.store_card(0)
	await h.store_card(1)
	check(h.data.found_cards==[4,1,0] and h.hand==[0,1],"real reward + duplicate")
	h.store_card(15)
	await process_frame
	check(h.overflow,"inventory full")
	h.sell_card(-1)
	await create_timer(1.2).timeout
	check(h.data.found_cards.has(15) and 15 not in h.hand,"sold on arrival")
	h.hand.clear()
	h.save_enabled=false
	h.sparring=0
	await h.store_card(22)
	h.sparring=-1
	h.dizzy_test=true
	await h.store_card(6)
	h.dizzy_test=false
	h.hand.clear()
	check(22 not in h.data.found_cards and 6 not in h.data.found_cards,"practice excluded")
	h.save_enabled=true
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.found_cards==[4,1,0,15] and h.data.badges.has("first") and h.data.badges.has(7),"saved to disk")
	for id in [5,8,11,19,21,22,14]:h.Ledger.record(h.data,id)
	h.commit()
	h.journey()
	await process_frame
	h.velvet.items.Album.pressed.emit()
	await snap("Colectie")
	check(a.selected==14 and a.art.size()==h.data.found_cards.size() and h.effect(14).contains("2 cești"),"last discovery selected with correct rank")
	click(a.slots[4])
	check(a.selected==4,"card mouse selection")
	click(a.turn)
	await snap("Realizari")
	check(a.achievements,"turn by mouse")
	click(a.turn)
	click(a.slots[6])
	check(not a.achievements and a.selected==6,"locked detail")
	click(a.back)
	h.data.hard=true
	var found=h.data.found_cards.duplicate()
	var badges=h.data.badges.duplicate()
	h.resolve_stats(false)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.lost and found==h.data.found_cards and badges==h.data.badges,"loss on hard retains discoveries and achievements")
	h.data.lost=false
	h.data.day=5
	h.data.keys=["Petruț_invins","Purcar_invins"]
	h.data.stories=["Ion","Vasile","Ancuta","Purcar"]
	h.data.ending=[1]
	for id in h.R.ART.size():h.Ledger.record(h.data,id)
	h.commit()
	check(h.data.found_cards.size()==31 and h.data.badges.size()==17,"complete album")
	var base=[]
	var translated=true
	var fits=true
	for language in ["ro","en"]:
		TranslationServer.set_locale(language)
		for rank in range(1,6):
			for id in h.R.ART.size():
				var note=h.Book.card_description(id,mini(rank,4),maxi(0,rank-3))
				if language=="ro":base.append(note)
				else:translated=translated and note!=base[(rank-1)*31+id] and "%d" not in note
				fits=fits and a.body.get_multiline_string_size(note,HORIZONTAL_ALIGNMENT_CENTER,402,13).y<=71
	check(translated and fits and base.size()==155,"all card effects available in both languages and fit at every rank")
	h.data.card_levels[20]=3
	h.journey()
	await process_frame
	h.velvet.items.Album.pressed.emit()
	await snap("AllCards")
	a.switch_leaf()
	await snap("AllBadges")
	a.close()
	h.data=h.NEW.duplicate(true)
	h.profile="user://colectie_test_empty.cfg"
	h.read_save()
	check(h.data.found_cards.is_empty() and h.data.badges.is_empty(),"fresh slot independent")
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	print("COLLECTION errors ",errors)
	quit(errors)
