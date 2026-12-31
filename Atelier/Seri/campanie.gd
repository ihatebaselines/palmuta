extends SceneTree
var h
var errors=0
var hands=0
var second_cups=0
var slaps=0
var picked=0
func _init():call_deferred("go")
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func go():
	OS.set_environment("PALMUTA_TEST","1")
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.profile="user://campanie-test.cfg"
	h.data=h.NEW.duplicate(true)
	var variant=OS.get_environment("PALMUTA_IAN_TEST")
	var plus=variant=="1"
	var early=variant=="early"
	if early or plus:
		h.profile="user://campanie-ian-test.cfg"
		h.data.ian=true
		h.data.hard=true
		h.data.ng_plus=plus
		if plus:h.data.badges=[2,1,0,6,3]
		else:h.profile="user://campanie-ian-early-test.cfg"
	h.save_enabled=true
	h.skip_sound=OS.get_environment("PALMUTA_AUDIO_TEST")!="1"
	h.songs=true
	h.mute=false
	seed(417222)
	h.start(true)
	for i in 5:
		await create_timer(.8).timeout
		print("Day ",i+1," opponent ",h.opponent," ",h.mode," level ",h.data.level)
		check(h.mode=="dialog" and h.seats[0]==[2,1,0,6,3][i],"seats")
		h.challenge()
		if early or plus:
			check(h.phase=="ian","Ian event")
			h.select(0)
			check(h.pact==h.seats[0] and h.phase=="offer","Ian choice")
			if i==2:check(h.price()==0,"Nicu free reroll")
		var stuck=0
		var prev=""
		for f in 18000:
			await process_frame
			if h.data.lost or h.data.day!=i:break
			var state=h.mode+" "+h.phase
			stuck=stuck+1 if prev==state else 0
			prev=state
			if stuck>1450:
				print("stuck ",state," ",h.duel_no)
				break
			if h.mode=="slap":
				if h.split_time<0 and h.valid:
					h.strike()
					slaps+=1
				else:h.hand_flip()
			elif h.mode=="pour":
				var free=h.available().filter(h.can_drink)
				free.sort_custom(func(a,b):return h.my_dose(a)<h.my_dose(b))
				picked=free[0]
				h.request_cup(picked)
			elif h.mode=="dialog":
				match h.phase:
					"offer":
						hands+=1
						h.table_fx.dismiss()
						h.lock_offer(true)
						if early and h.duel_no==0:
							var base=[60,76,100,124,136][i]
							check(h.cap==base+12-(8 if h.challenge_id==3 else 0),"early bonus "+str([i,h.cap]))
						if early or plus:
							if i==2:check(h.cap>=78,"Nicu gains tolerance")
							if i==3:check(h.cap>=89,"Cipri gains tolerance")
							if i==4 and h.duel_no==0:check(6 in h.foe_hand and h.reward>=24,"Bora card and reward")
						if not h.skip_sound:
							var tune=h.get_node("Muzica")
							check(tune.playing and tune.stream.resource_path.get_file().get_basename() in h.orchestra.DUELS[h.seats[0]],"own music")
							check(not h.get_node("Semne").playing and not h.orchestra.rooms[0].playing and not h.orchestra.rooms[1].playing and (not h.orchestra.band.playing or h.orchestra.band.stream_paused),"no overlap")
							if h.duel_no==1:print("Theme ",tune.stream.resource_path," ",h.opponent)
					"hand","recap","overflow":h.select(0)
					"drink_check":
						if h.double_player:second_cups+=1
						h.confirm_cup(picked)
		print("Result ",h.mode," ",h.phase," ",h.data.day," hands ",h.duel_no," win ",h.data.wins," coins ",h.data.coins)
		check(h.data.day==i+1 and h.data.wins==i+1 and not h.data.lost,"day "+str(i+1))
		if errors:break
		await create_timer(4.1).timeout
		check(h.mode=="dialog","won")
		await h.leave()
		check((21 in h.data.unlocked)==(i>=3),"unlock")
		if i<4:
			check(h.data.rest,"rest")
			h.go_to_bed()
			await create_timer(.7).timeout
			h.person="Pat1"
			await h.sleep_now()
			check(h.data.alcohol==0 and h.data.aromas.max()==0.,"sleep")
			if i==0:
				h.visit("File")
				await create_timer(.61).timeout
				var q=h.upper.puzzles
				for k in 3:
					q.start(k)
					for pair in q.solution:
						for id in pair:q.choose(id)
					check(k in h.data.pages,"page "+str(k))
					q.close()
					await process_frame
				print("Pages ",h.data.pages)
				await h.leave()
			h.fast_table()
	if not errors:
		h.data=h.NEW.duplicate(true)
		h.read_save()
		check(h.data.day==5 and h.data.wins==5 and 21 in h.data.unlocked,"save")
		check(h.data.totals.slaps==slaps and h.data.totals.valid==slaps,"player slaps only")
		check(h.data.totals.cups+h.data.totals.water==hands+second_cups,"all confirmed cups")
		check(h.Rematch.unlocked(h.data),"Ian unlocked after Bora")
		if early or plus:check(11 in h.data.found_cards and h.data.ng_plus==plus and h.data.ian,"Robi card and Ian mode saved")
	print("CAMPANIE hands ",hands," slaps ",slaps," errors ",errors)
	for player in h.find_children("*","AudioStreamPlayer",true,false):player.stop()
	h.queue_free()
	await process_frame
	OS.delay_msec(420)
	await create_timer(.4).timeout
	quit(errors)
