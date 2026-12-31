extends SceneTree

var errors=0
var checks=0

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		push_error(msg)

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.set_process(false)
	h.set_physics_process(false)
	var temp="user://proba_xp_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	h.profile=temp
	h.save_enabled=true
	var old=ConfigFile.new()
	var legacy={"level":3,"coins":250,"slots":3,"paintings":{0:1},"sins":[0],"card_levels":{0:3}}
	for k in legacy:old.set_value("han",k,legacy[k])
	check(old.save(temp)==OK,"fixture")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.level==4 and h.data.xp==75,"legacy upgrade credit")
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.level==4 and h.data.xp==75,"single migration")
	if DisplayServer.get_name()!="headless":
		h.person="Lada"
		h.forge(0)
		for i in 40:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Nivel-carte.png"))
	h.data.played=[0]
	check(not h.evolve_card(0,1,false) and h.data.coins==250 and h.data.xp==75,"no bypass or debit at level 4")
	h.data.played=[]
	h.upgrade_slot()
	if DisplayServer.get_name()!="headless":
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Nivel-lada.png"))
	check(h.data.level==5 and h.data.xp==0 and h.data.slots==4 and h.data.coins==215,"25 XP reaches level 5")
	check(h.Book.can_evolve(h.data,0) and h.data.played.is_empty(),"never played")
	check(h.evolve_card(0,2,false) and h.data.coins==155 and h.data.xp==50 and h.rank_of(0)==4,"50 XP and price")
	check(not h.evolve_card(0,1,false) and h.data.coins==155 and h.data.xp==50,"single charge")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.level==5 and h.data.xp==50 and h.rank_of(0)==4,"persist progress")
	h.data=h.NEW.duplicate(true)
	h.data.coins=15
	h.upgrade_card(0)
	check(h.data.level==1 and h.data.xp==0 and h.data.coins==15,"insufficient funds")
	h.data.coins=50
	h.upgrade_card(0)
	check(h.data.xp==50 and h.data.coins==34 and h.rank_of(0)==2,"first upgrade")
	h.upgrade_card(0)
	check(h.data.level==2 and h.data.xp==0 and h.data.coins==0 and h.rank_of(0)==3,"second upgrade")
	check(h.data.wins==0 and h.data.bonus_levels==1,"XP isn't a win")
	h.data.level=19
	h.data.xp=75
	h.Book.grant_xp(h.data,50)
	h.Book.grant_xp(h.data,50)
	check(h.data.level==20 and h.data.xp==0,"level cap")
	h.save_enabled=false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	h.queue_free()
	await process_frame
	await process_frame
	print("NIVEL ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
