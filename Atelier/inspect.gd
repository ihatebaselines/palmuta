extends SceneTree
var h
var shots=false
var quick=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("test")
func shot(n):
	await process_frame
	await process_frame
	if shots:
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.resize(880,495,Image.INTERPOLATE_LANCZOS)
		img.save_png("res://Atelier/Test/"+n+".png")
func check(v,why):
	if not v:printerr("FAIL ",why)
	else:print("OK ",why)
func test():
	shots=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.97).timeout
	print("NODES ", h.ui.get_children().map(func(n):return n.name), h.tray.size())
	print("MUSIC ",AudioServer.get_bus_count(),h.get_node("HanAudio").stream.loop)
	await shot("meniu")
	h.start(false)
	h.travel(2)
	await shot("drum")
	h.finish_intro()
	await shot("sala")
	h.fast_table()
	await create_timer(.72).timeout
	await shot("purcar")
	print(h.dialog.get_global_rect()," ",h.ui.get_node("A").get_global_rect())
	h.select(1)
	await shot("provocare")
	await h.leave()
	h.travel_to(Vector3(1.134,0,-1.03),.66,0)
	h.focus_world()
	print("NPC bar ",h.target)
	h.visit("Ancuta")
	h.select(0)
	h.catalogue(20)
	await create_timer(.71).timeout
	await shot("flacon")
	h.select(0)
	check(h.data.coins==52 and h.data.drink==0 and 20 not in h.data.unlocked,"Ian cannot be bought")
	await h.leave()
	h.travel_to(Vector3(-3.03,0,-.83),PI/2,.27)
	await shot("scari")
	h.travel_to(Vector3(-12.72,3.6,-3.2),PI/2,-.067)
	await shot("potir")
	h.travel_to(Vector3(-10.93,3.6,-.83),PI/2,0)
	await shot("taina")
	h.visit("Zavor")
	await h.leave()
	h.visit("Ion")
	h.select(0)
	await h.leave()
	h.visit("Vasile")
	h.select(0)
	await h.leave()
	h.buy_key()
	await h.leave()
	h.visit("UsaDoi")
	await create_timer(.82).timeout
	check(h.doors.UsaDoi,"room2")
	h.data.streak=3
	h.get_key()
	check(h.data.keys.has("Martor"),"key")
	await h.leave()
	h.visit("Zavor")
	h.select(0)
	await create_timer(.81).timeout
	check(h.doors.Zavor,"mystery")
	h.visit("Martor")
	h.select(0)
	check(h.data.ending.has(1),"ending")
	h.cutscene.finish()
	await create_timer(.61).timeout
	await h.leave()
	h.fast_table()
	h.select(0)
	await create_timer(1.1).timeout
	check(h.mode=="pour","choose")
	await shot("ceasca")
	h.pour(0)
	await create_timer(1.89).timeout
	check(h.mode=="dialog","quick")
	await h.leave()
	await create_timer(.5).timeout
	h.fast_table()
	h.data.drink=0
	h.select(1)
	h.challenge_id=4
	h.layout_drinks()
	h.challenge_page()
	h.select(0)
	h.hand=[2,13]
	await create_timer(2.34).timeout
	check(h.mode=="slap","start")
	check(h.me==21 and h.rival==9 and h.cap==60 and h.own_cap==80 and h.opponent=="Matei Ciorbaru","initial stats")
	if h.split_time>=0:await create_timer(2.42).timeout
	h.war.leader=0
	h.war.reset_round()
	h.war.piles=[[Vector2i(6,0),Vector2i(3,0)],[Vector2i(6,2),Vector2i(0,0)]]
	h.deal_next()
	h.deal_next()
	await shot("palm")
	h.strike()
	await create_timer(1.37).timeout
	check(h.mode=="dialog" and h.reading.visible,"tarot")
	h.inspect_card(h.hand.find(2))
	h.select(0)
	await create_timer(.37).timeout
	h.cancel_target()
	check(h.cast==0 and h.reading.visible and h.hand.size()==2,"target cancel")
	h.inspect_card(h.hand.find(2))
	h.select(0)
	await create_timer(.37).timeout
	h.request_cup(h.reveal_idx)
	await create_timer(.95).timeout
	check(h.me==21 and h.mode=="pour" and h.hand.size()==1,"reveal without drinking")
	h.cancel_target()
	h.inspect_card(h.hand.find(13))
	h.select(0)
	await create_timer(.94).timeout
	check(h.mode=="pour" and h.extra and h.reveal_idx in h.known,"combo")
	var v=h.me
	h.pour(h.reveal_idx)
	await create_timer(3.97).timeout
	check(h.mode=="dialog" and h.me==v-6,"water")
	h.select(0)
	check(h.phase=="offer" and h.duel_no==2,"reoffer")
	h.select(0)
	await create_timer(2.36).timeout
	check(h.mode=="slap","lock")
	await h.result(true)
	check(h.data.streak==4 and h.data.level==2,"permanent level")
	print('AFTER WIN ',h.data)
	h.result(true)
	check(h.data.wins==1,'single award')
	await h.leave()
	h.go_to_bed()
	h.focus_world()
	check(h.target=="Pat1","rest")
	h.use()
	await h.sleep_now()
	h.data.hard=true # Exercise the cellar recovery specific to Hard.
	h.fast_table()
	h.challenge()
	h.select(0)
	await create_timer(2.44).timeout
	h.result(false)
	await create_timer(3.66).timeout
	check(h.data.level==2 and h.data.streak==0 and h.data.lost and h.me==0 and h.rival==0 and not h.data.unlocked.has(20) and h.data.drink==0 and h.opponent=="Matei Ciorbaru","loss")
	h.focus_world()
	print("BAIE ",h.target," ",h.player.position)
	await shot("baie")
	h.visit("Lavoar")
	h.select(0)
	await create_timer(.91).timeout
	check(h.doors.Baie and not h.data.lost,"bath")
	h.travel_to(Vector3(-10.92,-3.2,2.46),PI/2,-.11)
	h.visit("Baie")
	await create_timer(.11).timeout
	check(not h.doors.Baie,"relock")
	h.title_screen()
	h.confirm_game()
	h.fresh_game()
	check(h.data.level==1 and h.data.unlocked.size()==3 and h.mode=="intro","new game")
	h.finish_intro()
	print("DONE")
	h.queue_free()
	await create_timer(.18).timeout
	quit()
