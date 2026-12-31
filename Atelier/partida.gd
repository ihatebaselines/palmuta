extends SceneTree
var h
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.61).timeout
	seed(737)
	h.start(true)
	await create_timer(.8).timeout
	h.select(1)
	for i in 23:
		if h.phase=="offer":
			h.select(0)
			await create_timer(2.34).timeout
		assert(h.mode=="slap")
		if h.split_time>=0:await create_timer(2.42).timeout
		h.war.leader=0
		h.war.reset_round()
		h.war.piles=[[Vector2i(6,0),Vector2i(3,0)],[Vector2i(6,2),Vector2i(0,0)]]
		h.deal_next()
		h.deal_next()
		assert(h.valid)
		h.strike()
		await create_timer(1.67).timeout
		if h.quick_cup:break
		assert(h.reading.visible or h.mode=="pour")
		if 13 in h.hand and h.me>=15:
			h.inspect_card(h.hand.find(13))
			h.select(0)
			await create_timer(.858).timeout
		if h.mode=="dialog":await h.choose_cup()
		assert(h.mode=="pour")
		var slot=h.doses.find(h.doses.min())
		print("Hand ",h.duel_no," ",h.table_ids," ",h.doses," chose ",slot," double ",h.extra)
		h.pour(slot)
		for tick in 370:
			if h.overflow:h.sell_card(-1)
			if (h.mode=="dialog" and h.phase=="resolve") or h.quick_cup:break
			await process_frame
		print("Scores ",h.me," / ",h.rival)
		if h.quick_cup:break
		if not h.final_hand:h.select(0)
	assert(h.data.wins==1 and h.data.day==1 and h.data.level==2 and h.data.streak==1)
	await create_timer(4.).timeout
	print(h.column.get_node("Titlu").text," after ",h.duel_no," hands, ",h.data.coins," lei.")
	await h.leave()
	h.go_to_bed()
	h.focus_world()
	assert(h.target=="Pat1")
	h.use()
	await h.sleep_now()
	assert(h.opponent=="Robi")
	print("PASS next opponent ",h.opponent)
	h.queue_free()
	await create_timer(.42).timeout
	quit()
