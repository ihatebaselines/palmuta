extends SceneTree
# Run with --headless --fixed-fps 30 --script res://Atelier/Balans/rezistenta.gd.
var h
var checks=0
var errors=0

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL ",msg)
		errors+=1

func cards():
	h.last_win=true
	for id in [0,3,19]:
		var expected={0:[20,20,20],3:[12,15,18],19:[25,25,25]}[id]
		var costs={0:[8,6,4],3:[4,3,2],19:[10,8,6]}[id]
		for i in 3:
			h.me=60
			h.own_cap=80
			h.duel_tax=0
			h.data.card_levels[id]=i+1
			check(h.Tarot.reason(h,id,true)=="","usable %d/%d"%[id,i])
			h.Tarot.apply(h,id,-1,true)
			check(h.me==60-expected[i] and h.own_cap==80-costs[i],"heal and cost %d/%d"%[id,i])
			check(h.duel_tax==costs[i] and h.inn_limit()==80 and h.resistance()==80,"table only")
			check(str(costs[i]) in h.effect(id) and str(expected[i]) in h.effect(id),"card text")
			h.own_cap=14+costs[i]
			check(h.Tarot.reason(h,id,true)!="","lower bound")
			h.rival=60
			h.cap=80
			check(h.Tarot.reason(h,id,false)=="","opponent allowed")
			h.Tarot.apply(h,id,-1,false)
			check(h.rival==60-expected[0] and h.cap==80-costs[0],"enemy always rank I")
	h.data.card_levels.clear()
	h.own_cap=80
	h.me=19
	check(h.Tarot.reason(h,0,true)!="","Carafa minimum")
	h.me=60
	h.last_win=false
	check(h.Tarot.reason(h,0,true)!="","loser may not cast")
	h.last_win=true
	h.duel_tax=0
	h.Tarot.apply(h,0,-1,true)
	h.Tarot.apply(h,0,-1,true)
	check(h.own_cap==64 and h.inn_limit()==80,"same-duel stacking")
	TranslationServer.set_locale("en")
	check("rest of this duel" in h.effect(0),"English current penalty")
	TranslationServer.set_locale("ro")

func campaign():
	h.data=h.NEW.duplicate(true)
	h.data.seen=true
	h.secret_fight=false
	h.used_tarot=false
	for day in 5:
		h.seat_guests(day)
		h.prime_scores(false)
		check(h.cap==[60,76,92,112,136][day],"route "+str(day))
		check(h.own_cap==80+3*day,"starting capacity "+str(day))
		if day==0:
			h.me=60
			h.Tarot.apply(h,0,-1,true)
			check(h.me==40 and h.own_cap==72,"60/80 to 40/72")
		h.resolve_stats(true)
		h.resolve_stats(true)
		check(h.data.wins==day+1 and h.resistance()==83+3*day,"single payout "+str(day))
		check(h.data.night_cap==h.resistance() and h.duel_tax==0,"restored outside table")
		if h.data.rest:
			h.person="Pat1"
			await h.sleep_now()
			check(h.data.alcohol==0 and h.data.night_cap==83+3*day,"morning")
	h.data.caiac=true
	h.data.mocan=true
	h.set_arena(true,7)
	for i in 24:
		h.prime_scores(false)
		check(h.cap==140+2*i,"Mocan "+str(i))
		h.resolve_stats(true)
		check(h.resistance()==98+3*i and h.data.day==5,"Mocan reward "+str(i))
	h.prime_scores(false)
	h.resolve_stats(false)
	check(h.resistance()==167,"loss does not farm or remove capacity")
	h.data.chess=[0]
	h.set_arena(true,4)
	h.prime_scores(false)
	check(h.own_cap==167 and h.cap==180,"Purcar")
	h.resolve_stats(true)
	check(h.can_key() and h.resistance()==170 and h.data.wins==30,"key and 30 wins")
	h.data.keys.append_array(["opened_Zavor","Petruț_liber"])
	h.data.alcohol=169
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.resistance()==170 and h.data.night_cap==170 and h.data.alcohol==169,"save over 115")
	h.set_arena(true,5)
	h.prime_scores(false)
	check(h.me==169 and h.own_cap==170 and h.cap==230,"170 vs 230")
	h.rival=115
	check(is_equal_approx(h.foe_dose(),50.),"boss perception")
	print("AFTER RELOAD ",h.me,"/",h.own_cap," vs ",h.rival,"/",h.cap)
	h.resolve_stats(true)
	check(h.resistance()==173 and h.Route.board(h.data,5,h.Route.BANK),"final win")
	h.data.coins=100000
	for idx in [0,4]:
		for i in 11:
			var before=h.resistance()
			var price=h.Book.art_price(0,i)
			var money=h.data.coins
			h.learn_art(idx)
			check(h.resistance()==before+3 and h.data.night_cap==before+3 and h.data.coins==money-price,"uncapped painting")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.resistance()==239 and h.data.night_cap==239,"239 saved")
	h.data.coins=0
	h.learn_art(4)
	check(h.resistance()==239,"no overdraft")
	h.data.coins=300
	for i in 4:h.learn_art(1)
	check(h.talent(1)==3 and h.data.coins==217,"other paintings stay capped")
	h.data.sins=[1,2]
	h.prime_scores(false)
	h.me=130
	h.pressure_awake=false
	h.player_evolve()
	check(h.own_cap==243 and h.data.night_cap==243,"evolution above 115")

func other_modes():
	h.save_enabled=false
	h.set_arena(false)
	for hard in [false,true]:
		h.data=h.NEW.duplicate(true)
		h.data.hard=true
		h.data.ian=hard
		h.seat_guests(0)
		h.prime_scores(false)
		h.resolve_stats(true)
		check(h.resistance()==82,"hard and Ian keep ordinary level growth")
	h.data=h.NEW.duplicate(true)
	h.data.level=20
	h.data.bonus_levels=19
	h.seat_guests(0)
	h.prime_scores(false)
	h.resolve_stats(true)
	check(h.resistance()==121,"+3 despite level cap")
	h.data.wins=1000
	check(h.resistance()==3118,"long-running save")

func go():
	seed(104)
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_physics_process(false)
	h.set_process(false)
	h.fresh_game()
	h.finish_intro()
	var temp="user://balance_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	h.profile=temp
	h.save_enabled=true
	TranslationServer.set_locale("ro")
	cards()
	await campaign()
	other_modes()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	h.queue_free()
	for i in 16:await process_frame
	print("BALANCE ",checks," checks, ",errors," failures")
	quit(errors)
