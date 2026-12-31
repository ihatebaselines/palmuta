extends SceneTree
var h
var errors=[]
var n=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,s):
	n+=1
	if not v:
		errors.append(s)
		printerr("FAIL ",s)
func social():
	var b=h.mind
	var book={}
	b.setup(2,129,0,true)
	b.meet(book,852)
	var p=b.belief
	p.table([0,2,23],[9,14,10])
	p.deal([2])
	check(is_equal_approx(p.chance(0),.7/3.),"unknown")
	p.remove()
	p.follow(2,0)
	p.deal([2])
	check(is_equal_approx(p.chance(0),.7),"tracked")
	p.remove()
	p.deal([0])
	check(p.chance(0)==0.,"excluded")
	p.remove()
	p.remixed()
	p.deal([0,1])
	check(is_equal_approx(p.chance(0),.7*2/3.),"without replacement")
	p.remove(0)
	check(p.chance(0)==0. and is_equal_approx(p.chance(2),.5),"posterior")
	for i in 12:
		b.memory.habits.start_hand(60,true)
		b.memory.tarot(20)
		b.memory.tarot(0)
		b.memory.habits.end_hand(true,true,true,true)
	b.memory.finish(book,false,3)
	b.setup(1,111,12,true)
	b.meet(book,29)
	check(b.memory.habits.probability("carafe")>.5 and b.memory.habits.common==[20,0],"gossip")
	b.setup(2,111,12,true)
	b.meet(book,29)
	check(b.memory.habits.probability("carafe")>.7,"after defeat")
	b.ian=true
	b.observe_cups([0,9,12],[2,1,0],false,[1,0,20])
	b.belief.deal([1])
	var lines=[]
	for cards in [[0,0],[7,10]]:
		h.hand=cards
		b.rng.seed=1234
		var line=await b.planner.search(b,[6,11,5,20],[0,1,2],55,59,80,80,4,3,420)
		print("legal ",line," simulations ",b.planner.sims," ms ",b.planner.last_ms)
		check(b.planner.sims==420 and line and line.all(func(x):return x in [6,11,5,20]),"planning")
		lines.append(line)
	check(lines[0]==lines[1],"no peek")
func money():
	var b=h.bilan
	h.data.coins=100
	h.data.purse.task=0
	h.seats[0]=2
	h.final_hand=false
	h.accepted_rule=true
	b.begin()
	for rule in [4,1,2]:
		h.challenge_id=rule
		h.duel_no+=1
		b.earn(true,"hit")
		b.earn(true,"hit")
	h.duel_no+=1
	b.earn(false,"hit")
	check(b.pot==16,"paid once")
	h.data.coins-=4
	b.charge(4,true)
	b.capture(true)
	h.data.coins+=85
	b.pay_hands()
	b.pay_hands()
	b.settle(h.data.level,h.data.xp)
	print("bank ",b.last.bank)
	check(b.last.net==97 and b.last.bank.other==0 and h.data.coins==197,"ledger")
	h.test_day=2
	b.begin()
	h.duel_no+=1
	b.earn(true,"hit")
	b.pay_hands()
	check(h.data.coins==197 and b.pot==0,"practice")
	h.test_day=-1
func abilities():
	h.mode="transition"
	h.data.ian=true
	h.data.hard=true
	h.game_view=true
	h.quick_cup=false
	h.data.card_levels={6:3}
	h.own_cap=100
	h.cap=100
	h.me=36
	h.doses=[15,15,12]
	h.table_ids=[0,1,11]
	h.legacy=h.Tarot.new_duel()
	h.Tarot.apply(h,6,0,true,[0])
	h.Tarot.apply(h,27,0,true,[0])
	h.data.level=5
	h.data.unlocked.append(6)
	h.Book.take_path(h.data,6,2)
	h.Tarot.apply(h,6,0,true,[0])
	check(h.doses[0]==85,"unbounded "+str(h.doses))
	for id in 8:
		var s=h.PhaseTwo.new()
		h.intense=s
		h.seats[0]=id
		h.rival=65
		s.start(h)
		check(not s.active,"boundary")
		h.rival=66
		s.start(h)
		check(s.active and h.mind.second_wind and s.who==id,"phase "+str(id))
		match id:
			0:
				s.wrong(h)
				check(h.own_cap==95,"anvil")
			3:
				for k in 5:check(is_equal_approx(s.resistance(9,k),[1.,.8,.6,.4,.25][k]),"immunity")
				check(is_equal_approx(s.resistance(9,8),.4),"decay")
			4:
				h.duel_no=5
				check(s.denies(h,6) and not s.denies(h,6),"house")
				h.duel_no+=3
				check(s.denies(h,6),"rearm")
			5:
				h.mind.memory.habits.prev=[6,0,23,29]
				check(s.mirror(h)==[6,0] and s.mirror(h).is_empty(),"mirror")
			6:
				s.apply_player(h,0,-1,[])
				check(h.me>36 and not s.curse,"curse")
			7:
				h.cast=1
				h.forced=0
				h.known=[0,1,2]
				h.legacy.pierce=[0]
				await s.current(h)
				check(h.forced>0 and h.doses[h.forced]==85 and h.known.is_empty() and h.forced in h.legacy.pierce,"current")
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.mute=true
	h.set_process(false)
	h.set_physics_process(false)
	h.save_enabled=false
	await social()
	money()
	await abilities()
	print("IAN ",n," checks, failures ",errors)
	h.queue_free()
	await process_frame
	quit(errors.size())
