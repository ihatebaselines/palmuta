extends SceneTree
var h
var errors=0

func _init():call_deferred("go")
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
func check_ian_ai():
	var player=preload("res://Han/AI/jucator.gd").new()
	var delays=[]
	var score=[]
	for seen in [false,true]:
		player.setup(2,195,0,true)
		player.ian=true
		player.meet({"2":{"defeat":"pair","counter":6}} if seen else {},845)
		player.observe(0,Vector2i(3,0),0,3,false)
		delays.append(player.observe(1,Vector2i(3,1),1,3,false)[2])
		score.append(player.tarot_score(3.,11,9,80,15,80))
	check(delays[1]<delays[0] and score[1]>score[0],"Ian anticipates past winning pair and offensive tarot")
	player.observe_cups([7,3,6,9,15,0],[4,2,3,1,0,5],false)
	check(player.aside.size()<=4 and player.aside.get(0)==15 and player.aside.get(5)==0,"Ian tracks high and low without reading all six cups")

func check_early_ian():
	var original=ConfigFile.new()
	original.set_value("han","coins",517)
	original.save(h.slot_path(3))
	var before=FileAccess.get_file_as_string(h.slot_path(3))
	h.confirm_game(3)
	for step in 3:
		for cancel in ["button","esc"]:
			h.select(2)
			for index in step:h.select(0)
			check(h.phase=="ian_warning","early Ian step %d"%(step+1))
			if cancel=="esc":press(KEY_ESCAPE)
			else:h.select(1)
			check(h.next_slot==3 and h.column.get_node("Titlu").text=="Joc nou","back %s step %d"%[cancel,step+1])
	TranslationServer.set_locale("en")
	h.select(2)
	check("Not recommended" in h.ui.get_node("Replici").text,"English novice warning")
	h.select(0)
	h.select(0)
	check(h.tr(h.column.get_node("Titlu").text)=="Are you really sure you want to play?","English final warning")
	h.select(1)
	TranslationServer.set_locale("ro")
	await create_timer(.4).timeout
	click(h.buttons[2])
	await snap("IanAvertisment")
	check(h.ui.get_node("Replici").text.begins_with("Nu se recomandă celor ce abia se apucă de joc.") and "12" in h.ui.get_node("Replici").text,"early Ian accessible before Bora")
	click(h.buttons[0])
	await snap("IanSigur")
	check(h.column.get_node("Titlu").text=="Ești sigur?","second prompt")
	click(h.buttons[0])
	await snap("IanFoarteSigur")
	check(h.column.get_node("Titlu").text=="Ești foarte sigur că vrei să joci?" and "înlocuită" in h.ui.get_node("Replici").text,"third prompt and backup notice")
	check(h.slot==1 and h.mode=="dialog" and FileAccess.get_file_as_string(h.slot_path(3))==before,"no writes before final click")
	click(h.buttons[0])
	await process_frame
	check(h.slot==3 and h.data.ian and h.data.hard and not h.data.ng_plus and h.mode=="intro","early Ian starts without inherited record")
	h.prime_scores(false)
	check(h.cap==72,"Matei gains 12 in early Ian")
	h.prime_scores(false)
	check(h.cap==72,"no double bonus")
	h.prime_scores(true)
	check(h.cap==60,"no bonus on a practice cup")
	h.test_day=0
	h.prime_scores(false)
	check(h.cap==60,"no bonus in F7")
	h.test_day=-1
	h.finish_intro()
	h.title_screen()
	h.use_slot(1)
	h.data=h.NEW.duplicate(true)

func go():
	check_ian_ai()
	OS.set_environment("PALMUTA_TEST","1")
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.motion=2
	h.slot_dir="user://test-plus-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(h.slot_dir))
	h.save_enabled=true
	h.use_slot(1)
	h.data=h.NEW.duplicate(true)
	TranslationServer.set_locale("ro")
	await check_early_ian()
	h.finish_intro()
	var a=h.album
	var s=h.data.totals
	check(s.slaps==0 and h.History.mean_ms(s)=="—" and not h.Rematch.unlocked(h.data),"fresh record")
	h.fresh_game(true,true,true)
	check(not h.data.ian,"no premature carryover")
	h.History.strike(s,true,.235)
	h.History.strike(s,false,1.3)
	h.History.strike(s,true,.325)
	check(s.slaps==3 and s.valid==2 and h.History.mean_ms(s)=="280 ms" and s.best_us==235000,"reaction excludes faults")
	h.test_day=0
	h.spend(2)
	h.data.coins+=2
	h.test_day=-1
	h.spend(0)
	check(s.spent==0,"exclude practice & free")
	h.upgrade_slot()
	check(s.spent==20 and h.data.slots==3,"upgrade expense")
	h.bar.travel()
	h.bar.pick(0)
	h.bar.pick(1)
	h.bar.pick(11)
	var cost=h.bar.cost()
	h.bar.serve()
	h.bar.dream_id=-1
	await create_timer(2.8).timeout
	check(s.cups==1 and s.spent==20+cost and h.mode=="bar","one mixed cup and one payment")
	h.bar.hide()
	h.travel_to(Vector3(0,0,2.52),0,-.106)
	await h.details.consume("Bere")
	await h.details.consume("Apa")
	check(s.beers==1 and s.water_ml==250 and h.History.volume(s)==850,"beer and Artesia")
	h.data.shots=1
	await h.daily_shot()
	check(s.shots==1 and s.spent==21+cost,"one shot for daily offer")
	await h.leave()
	h.data.rivals={"2":{"games":3,"beaten":2,"defeat":"pair","counter":6}}
	h.data.day=5
	h.data.level=14
	h.data.wins=5
	h.data.keys=["Purcar_invins"]
	h.data.found_cards=[3,6]
	h.commit()
	var old=s.duplicate()
	h.resolve_stats(false)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.totals==old and h.Rematch.unlocked(h.data),"save reload after loss preserves totals and victory unlock")
	h.title_screen()
	await create_timer(.62).timeout
	h.slot_menu("new")
	await create_timer(.4).timeout
	h.select(1)
	await snap("JocNouIan")
	h.select(2)
	check(h.column.get_node("Titlu").text.contains("New Game+") and h.ui.get_node("Replici").text.begins_with("Nu se recomandă"),"Ian+ warning")
	var original=FileAccess.get_file_as_string(h.slot_path(1))
	h.select(0)
	check(h.column.get_node("Titlu").text=="Ești sigur?","Ian+ second warning")
	await snap("IanPlus")
	h.select(0)
	check(h.column.get_node("Titlu").text=="Ești foarte sigur că vrei să joci?" and h.slot==1 and not FileAccess.file_exists(h.slot_path(2)),"Ian+ last warning before writing")
	h.select(0)
	await process_frame
	check(h.slot==2 and h.data.ian and h.data.hard and h.data.ng_plus and h.mode=="intro","real Ian New Game+ start")
	check(h.data.totals==old and h.data.found_cards==[3,6] and 3 in h.data.badges and h.data.rivals["2"].beaten==2,"history carried")
	check(h.data.day==0 and h.data.coins==52 and h.data.slots==2 and h.data.keys.is_empty() and not h.data.lost and h.data.level==1,"story and gear reset")
	check(FileAccess.get_file_as_string(h.slot_path(1))==original,"source unchanged")
	h.finish_intro()
	await create_timer(.5).timeout
	press(KEY_ESCAPE)
	await snap("JurnalAlbum")
	click(h.velvet.items.Album)
	await process_frame
	click(a.numbers)
	await snap("Statistici")
	check(a.leaf_id==a.Leaf.STATS and a.slots.all(func(b):return not b.visible),"stats via journal")
	TranslationServer.set_locale("en")
	a.refresh()
	await snap("StatsEN")
	press(KEY_TAB)
	check(a.leaf_id==a.Leaf.CARDS,"cycle pages")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	TranslationServer.set_locale("ro")
	h.fast_table()
	await create_timer(.7).timeout
	h.challenge()
	await snap("Invoiala")
	check(h.phase=="ian" and h.choices.size()==3,"first deal")
	h.select(1)
	check(h.pact==-1 and h.phase=="offer","may decline")
	h.lock_offer(true)
	await create_timer(2.7).timeout
	check(h.mind.ian and h.mind.memory.past.get("beaten",0)==2,"AI knows previous campaign")
	check(h.cap<=60,"no early Ian bonus after Bora")
	for tick in 240:
		if h.mode=="slap" and h.split_time<0:
			h.hand_flip()
			if h.last_ranks:break
		await process_frame
	check(h.last_ranks.size()==1 and not h.valid,"first card dealt before foul")
	h.strike()
	check(h.data.totals.slaps==4 and h.data.totals.valid==2,"real false slap counted once")
	h.strike()
	check(h.data.totals.slaps==4,"no double tap")
	h.resolve_stats(false)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.ian and h.data.ng_plus and h.data.totals.slaps==4 and 3 in h.data.badges,"Ian loss persists")
	h.queue_free()
	await process_frame
	await create_timer(.45).timeout
	print("STATS errors ",errors)
	quit(errors)
