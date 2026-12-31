extends SceneTree
var h
var checks=0
var failures=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(valid,msg):
	checks+=1
	if not valid:
		failures+=1
		printerr("FAIL ",msg)
func prepare():
	h.legacy=h.Tarot.new_duel()
	h.last_win=true
	h.reset_tarot()
	h.own_cap=140
	h.cap=180
	h.me=60
	h.rival=80
	h.data.coins=250
	h.table_ids=[23,24,25,26,27,28]
	h.doses=[13,12,10,9,7,5]
	h.known=[]
	h.mind.aside.clear()
	h.tarot_limit=6
	h.overflow=false
	h.fan_only=false
	h.hand=[]
	h.game_view=true
	h.quick_cup=false
	h.noroc.clear()
	h.redraw_tray(6)

func targeting():
	prepare()
	h.hand=[6,10,29,25,30,27]
	h.data.card_levels[6]=3
	h.open_hand()
	h.inspect_card(0)
	h.activate_card()
	await create_timer(.48).timeout
	h.request_cup(1)
	h.request_cup(1)
	check(h.legacy.targets==[1] and h.doses[1]==12,"distinct targets and no early effect")
	h.cancel_target()
	check(h.legacy.targets.is_empty() and h.hand.size()==6,"cancel without consuming")
	h.inspect_card(0)
	h.activate_card()
	await create_timer(.48).timeout
	h.request_cup(1)
	h.request_cup(3)
	h.request_cup(5)
	await create_timer(1.38).timeout
	check(h.doses==[13,27,10,24,7,20],"multi-target via input")
	check(h.hand.size()==5 and 6 in h.data.played,"spent one card")
	h.inspect_card(0)
	h.activate_card()
	await create_timer(1.38).timeout
	check(h.known==[4],"auto firefly after Bora")
	h.inspect_card(0)
	h.activate_card()
	await create_timer(1.38).timeout
	check(h.legacy.options.size()==3,"draft")
	if h.legacy.options:
		var id=h.legacy.options[0]
		h.read_page(id)
		check(h.hand.back()==id and h.hand.size()==4 and id in h.data.found_cards,"draft chosen")
		h.read_page(id)
		check(h.hand.size()==4,"draft one only")
	prepare()
	h.hand=[13]
	h.data.card_levels[13]=4
	h.data.paths[13]=1
	h.open_hand()
	h.inspect_card(0)
	h.activate_card()
	await create_timer(3.1).timeout
	check(h.extra and h.legacy.triple and h.mode=="pour","feast activates")
	prepare()
	h.data.card_levels[6]=4
	h.data.paths[6]=1
	h.hand=[6]
	h.doses[1]=-1
	h.tray[1].hide()
	h.motion=0
	h.open_hand()
	h.inspect_card(0)
	h.activate_card()
	await create_timer(1.63).timeout
	var effect=h.room.get_node_or_null("MagieIV")
	check(effect and effect.order==[0,2,5,4,3] and effect.hops.size()==5,"fluid skips missing cups")
	check(h.doses==[25,-1,22,21,19,17],"real contamination")
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Duel.png"))
	await create_timer(1.55).timeout
	check(not h.room.has_node("MagieIV") and h.mode=="pour","effect removed, input restored")
	check(h.fills.all(func(m):return m.get_shader_parameter("impact")==-1.),"liquid cleared")
	h.table_fx.dismiss()
	h.picks.hide()
	h.dialog.hide()
	h.reading.hide()
	prepare()
	h.last_win=false
	h.seats[0]=3
	h.mind.setup(3,240,40)
	h.mind.ian=true
	h.foe_hand=[5,6]
	var pick=await h.enemy_tarot()
	check(h.foe_hand.is_empty() and h.imposed in h.legacy.spikes and pick!=h.imposed,"Bora combo")
	prepare()
	h.data.card_levels[6]=4
	h.data.paths[6]=2
	h.earned=1
	h.overflow=true
	h.hand=[6,11]
	var start=h.data.coins
	h.sell_card(0)
	check(h.data.coins==start+12 and h.hand==[1,11],"replace rank IV")
	print("TARGETING ",checks," checks, ",failures," failures")

func side_games():
	h.data=h.NEW.duplicate(true)
	h.data.day=1
	h.data.level=2
	h.data.wins=1
	h.data.streak=1
	h.data.coins=150
	h.Bank.restore(h.data)
	h.Bank.accept(h,1)
	h.Bank.pour(h,["Țuică","Gin"],0,"Țuică")
	h.Bank.pour(h,["Gin"],0,"Gin")
	check(h.data.coins==160 and h.data.purse.jobs==1,"bar work")
	h.Bank.pour(h,["Gin"],0,"Gin")
	check(h.data.coins==160,"no duplicate")
	var before=h.resistance()
	h.rematch_for(2,25)
	check(h.duel_side and h.data.coins==135 and h.reward==60,"rematch stake")
	h.used_tarot=true
	h.resolve_stats(true)
	check(h.data.coins==245 and h.data.xp==25 and h.data.purse.task==-2,"return stake + win + contract")
	check(h.resistance()==before+3 and h.data.day==1 and h.data.streak==1,"only win count changes")
	h.rematch_for(2,50)
	h.data.coins+=23
	h.resolve_stats(false)
	check(h.data.coins==195 and h.data.day==1 and not h.data.lost,"loss costs only stake")
	h.data.hard=true
	h.rematch_for(2,10)
	h.resolve_stats(false)
	check(h.data.coins==185 and h.data.streak==1 and not h.data.lost,"hard rematch")
	h.data.pages=[0,1,2]
	h.secret("Aur")
	h.secret("Carte")
	h.open_stash()
	h.open_stash()
	h.secret("Aur")
	check(h.data.coins==345,"secret treasures, once")
	for id in h.Bank.DUELS:
		h.Bank.unlock(h.data,id)
		h.rematch_for(id,0)
		check(h.seats[0]==id and h.phase=="offer" and h.table_ids.size()==6,"rematch "+str(id))
		h.resolve_stats(false)
	h.data.unlocked=range(31)
	for id in range(23,31):
		h.data.drink=id
		h.layout_drinks()
		check(id in h.table_ids and h.samples[h.table_ids.find(id)].mesh==h.bottle_at(id).mesh,"table mesh "+str(id))
	print("SIDE GAMES ",checks," checks, ",failures," failures")

func go():
	seed(162)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.save_enabled=false
	h.data.unlocked=range(31)
	h.data.slots=6
	h.data.day=5
	h.mind.setup(5,400,40)
	await targeting()
	side_games()
	h.queue_free()
	for i in 12:await process_frame
	print("INTERACTIONS ",checks," checks, ",failures," failures")
	quit(failures)
