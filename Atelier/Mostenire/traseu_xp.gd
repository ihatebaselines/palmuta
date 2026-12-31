extends SceneTree
# Accelerated input driver. No money or duel outcomes are injected. The
# checkpoint after the separate forest game and the chess opening are fixtures.
var h
var errors=0
var checks=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL ",msg)
		errors+=1
func duel(id):
	for attempt in 12:
		if id in [4,5,7]:await h.challenge_secret(id)
		else:
			h.purcar()
			if id==6:h.select(0)
			else:h.select(1)
			if h.lesson.visible:h.lesson.close()
		check(h.seats[0]==id and h.phase=="offer","offer "+str(id))
		if errors:return false
		for i in 5200:
			await process_frame
			if h.mode=="slap":
				if h.valid:h.strike()
				else:h.hand_flip()
			elif h.mode=="dialog":
				match h.phase:
					"offer","recap","drink_check","draft":h.select(0)
					"hand":
						var usable=h.hand.filter(func(card):return (card!=0 or h.me>=25) and h.Tarot.reason(h,card,true)=="")
						if usable and not h.fan_only and h.cast<h.tarot_limit:
							h.selected=h.hand.find(usable[0])
							h.activate_card()
						else:h.choose_cup()
					"overflow":h.sell_card(-1)
					"score","defeat":
						var s=h.bilan.last
						print("Seat ",id," hands ",s.hands," result ",s.won," level ",h.data.level," xp ",h.data.xp," coins ",h.data.coins," scores ",s.mine,"/",s.cap," ",s.other,"/",s.limit," tarot ",s.spells)
						check(s.hands>0 and s.cups[0]>0 and s.cups[1]>0 and s.limit>0 and s.cap>0,"result counters")
						var success=h.bilan.last.won
						await h.leave()
						if success:return true
						break
			elif h.mode=="aim":
				var card=h.hand[h.selected]
				var targets=h.available().filter(func(n):return n not in h.legacy.targets and not h.Tarot.ineffective(h,card,n,true))
				targets.sort_custom(func(a,b):return h.doses[a]>h.doses[b])
				if targets:h.request_cup(targets[0])
				else:h.cancel_target()
			elif h.mode=="pour":
				var options=h.available().filter(func(n):return h.can_drink(n))
				options.sort_custom(func(a,b):return h.my_dose(a)<h.my_dose(b))
				if options:h.request_cup(options[0])
			if i==5199:
				printerr("Timeout ",id," ",h.mode," ",h.phase," ",h.duel_no)
				return false
	return false
func play():
	h.fresh_game()
	h.motion=2
	h.mute=true
	h.lighting.set_quality(0)
	check(h.arrival!=null and h.mode=="intro","on bus")
	for i in 632:h.travel(1./30.)
	check(h.arrival and h.arrival.strolling,"Gilau")
	if h.arrival:h.arrival.movie=true
	for i in 2500:
		if h.mode!="intro":break
		h.travel(1./30.)
	check(h.mode=="walk" and h.data.seen,"entered inn")
	print("Intro ",h.mode," ",errors)
	if errors:return
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	for id in h.ORDER:
		h.Bank.next_day(h.data)
		h.Bank.accept(h,0)
		if not await duel(id):
			check(false,"duel "+str(id))
			return
		if h.data.rest:
			h.go_to_bed()
			h.person="Pat1"
			await h.sleep_now()
		if id==2:
			h.upgrade_card(0)
			h.upgrade_card(0)
			check(h.rank_of(0)==3,"purchased III")
			await h.leave()
		if id==1:
			h.upgrade_slot()
			h.learn_art(0)
			check(h.data.level>=5 and h.evolve_card(0,1,false),"early IV from upgrades and daily jobs")
			await h.leave()
		if id in [0,6,3]:
			h.learn_art(0)
			await h.leave()
			if id==0:
				h.upgrade_slot()
				await h.leave()
				h.idx=6
				h.drink_buy()
				await h.leave()
			var card=6 if id==0 else 11 if id==6 else 1
			if card in h.data.unlocked:
				h.upgrade_card(card)
				h.upgrade_card(card)
				if h.data.coins>=160:h.evolve_card(card,1,false)
				await h.leave()
	check(h.data.day==5 and h.data.coins>=100,"five debts")
	h.buy_ticket()
	h.depart(10)
	check(h.mode=="film" and h.cutscene.index==10,"ticket 1")
	h.cutscene.tick(h.cutscene.VIGIL+6.)
	check(h.cutscene.burial.friends.is_empty(),"empty funeral")
	h.cutscene.finish()
	await h.leave()
	check(h.data.ending==[10],"first ending")
	# Fixture at the end of the optional forest rescue.
	h.data.mocan=true
	h.data.unlocked.append(22)
	if not await duel(7):
		check(false,"Mocan")
		return
	var c=h.upper.chess
	c.start(0,0,false)
	for code in ["e2e4","e7e5","f1c4","b8c6","d1h5","g8f6","h5f7"]:
		var m=c.moves.filter(func(v):return c.C.uci(v)==code)[0]
		if code=="h5f7":
			c.board.show_position(c.p)
			await c.move(m)
		else:
			c.p=c.C.after(c.p,m)
			c.moves=c.C.legal(c.p)
	c.close()
	check(h.data.chess==[0],"Răzvan")
	if not await duel(4):
		check(false,"Purcar")
		return
	h.data.caiac=true
	h.sync_prison()
	h.prison()
	h.turn_key()
	await create_timer(3.).timeout
	h.prison()
	h.free_petrut()
	h.cutscene.finish()
	await h.leave()
	if not await duel(5):
		check(false,"Petruț")
		return
	h.depart(11)
	check(h.mode=="film" and h.cutscene.index==11,"ticket 2")
	h.cutscene.tick(h.cutscene.VIGIL+8.)
	check(not h.cutscene.burial.friends.is_empty(),"friends at funeral")
	h.cutscene.tick(h.cutscene.WAKE+1.6-h.cutscene.time)
	check(h.cutscene.bank_scene!=null,"Someș")
	h.cutscene.finish()
	check(h.data.ending==[10,11],"both endings")
func go():
	seed(2064)
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await play()
	h.queue_free()
	for i in 8:await process_frame
	print("ROUTE ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
