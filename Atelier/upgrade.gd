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
func go():
	seed(8370)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	var before=h.data.duplicate(true)
	h.gallery_open(true)
	h.select(0)
	for id in 4:
		check(h.mode=="film" and h.cutscene.index==id,"film in series "+str(id))
		h.cutscene.finish()
		await process_frame
		await process_frame
	h.gallery_close()
	check(h.data==before and h.mode=="menu","gallery safe")
	h.finish_intro()
	var pass_all=true
	for i in 7:
		var seen=[]
		var total=0.
		for j in 16:
			var topic=h.start_topic(i)
			if topic in seen:pass_all=false
			seen.append(topic)
			for line in h.build_story(i,topic):
				if line[0] not in [-1,i]:pass_all=false
				total+=h.dialogue_length(line[1])
		check(pass_all and total>=600.,h.speaker_name(i)+" "+str(snapped(total,.1))+"s private")
	for k in ["Purcar","Ion","Vasile","Bora","Taraf","Ancuta","Zavor","Martor","Liber"]:
		if k=="Martor":h.door("Zavor",true,true)
		if k=="Liber":
			h.data.ending=[1]
			h.sync_prison()
		h.meet(k)
		var good=h.chatting and h.choices.size()==2 and h.theatre.visible and not h.dialog.visible
		check(good,"meet "+k)
		if good:
			var id=h.speaker
			var ix=h.verse
			h.select(0)
			check(h.chatting and h.speaker==id and h.verse==ix+1,"next "+k)
			h.dialogue_tick(15.)
			check(h.verse==ix+1,"wait "+k)
			h.select(1)
		else:h.leave()
		await create_timer(.48).timeout
		if h.mode!="walk" or h.chatting or h.theatre.visible:pass_all=false
		if not pass_all:print("problem at ",k)
	check(pass_all,"private dialogue, next and exit")
	h.person="Lada"
	h.hand=[0,1]
	h.store_card(11)
	h.inspect_card(0)
	h.select(0)
	await create_timer(1.05).timeout
	print("SWAP ",h.hand," ",h.overflow," ",h.data.coins)
	check(h.hand==[11,1] and not h.overflow and h.data.coins==54,"replace")
	h.store_card(0)
	h.select(0)
	await create_timer(1.05).timeout
	check(h.hand==[11,1] and not h.overflow and h.data.coins==56,"discard new")
	h.data.coins=12000
	h.data.unlocked=range(21)
	h.view_art(0)
	h.select(0)
	check(h.resistance()==83 and h.data.coins==11986,"painting increases limit")
	h.data.level=20
	h.person="Lada"
	for i in 5:h.upgrade_slot()
	check(h.data.slots==6 and h.data.coins==11796,"hand 2-6")
	for i in 21:
		for j in 2:h.upgrade_card(i)
		if h.rank_of(i)!=3:pass_all=false
	check(pass_all and h.data.coins==10746,"21 card upgrades")
	h.person="Liber"
	for i in 10:
		h.sin_page(i)
		for j in 3:
			await h.sin_buy()
			if h.sin_rank(i)!=j+1 or h.power(i)<=0 or h.mode!="dialog":pass_all=false
	check(pass_all and h.data.sins.size()==10,"10 simultaneous sins at rank 3")
	await h.leave()
	h.fast_table()
	h.select(1)
	h.select(0)
	await create_timer(4.75).timeout
	h.war.piles[0][0]=Vector2i(3,0)
	h.war.piles[0][1]=Vector2i(4,0)
	h.war.piles[1][0]=Vector2i(3,2)
	h.war.piles[1][1]=Vector2i(7,0)
	h.deal_next()
	h.deal_next()
	h.valid=true
	h.spotted=false
	h.hand_flip()
	check(h.mode=="slap" and h.cue_number==3,"missed slap continues")
	h.hand=[1,11]
	h.foe_hand=[11]
	h.doses=[9,7,10]
	h.table_ids=[0,1,11]
	var start=h.rival
	await h.finish_slap(false)
	await create_timer(.45).timeout
	check(h.mode=="pour" and not h.last_win and h.foe_hand.size()==1 and h.hand.size()==2 and not h.back_button.visible and h.available().size()==2,"only AI can use tarot then drink")
	h.cancel_target()
	h.request_cup(h.available()[0])
	check(h.choices.size()==2 and not h.reading.visible,"no tarot on loss or Esc")
	h.dialog.hide()
	h.doses=[9,7,10]
	h.foe_hand=[9]
	h.table_ids=[0,1,11]
	h.slap_round()
	await h.finish_slap(true)
	print("TURN ",h.mode," ",h.last_win,h.foe_hand,h.available(),h.war.remaining,h.own_cap,h.me)
	check(h.reading.visible and h.last_win and h.foe_hand==[9] and h.available().size()==3,"player win no enemy tarot")
	h.hand=[17,17]
	h.me=40
	h.cast=0
	h.open_hand()
	h.inspect_card(0)
	h.select(0)
	await create_timer(.89).timeout
	check(h.cork_guard and h.duel_tax==2 and h.me==36,"dop next round protection")
	h.inspect_card(0)
	check(h.buttons[0].disabled,"no double cork")
	h.dialog.hide()
	h.reading.hide()
	h.foe_bias=0
	h.rival=33
	h.foe_hand=[9]
	h.slap_round()
	await h.finish_slap(false)
	await create_timer(.49).timeout
	check(h.mode=="pour" and not h.cork_guard and h.block and h.foe_bias==0 and 9 in h.foe_hand,"cork blocked enemy tarot and attack")
	h.data.hard=true
	h.resolve_stats(true)
	check(h.duel_tax==0 and h.data.night_cap>=h.resistance(),"cost expires after victory")
	h.resolve_stats(false)
	check(not h.duel_tax and h.data.level==20 and h.data.day==0 and not h.data.sins and h.data.slots==2 and h.data.unlocked==[0,1,11],"hard reset")
	print("FAILURES ",errors)
	h.queue_free()
	await create_timer(.29).timeout
	quit(errors)
