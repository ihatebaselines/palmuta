extends SceneTree
var h
var errors=0
var scene
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
	else:print("OK ",n)
func checkpoint():
	h.profile="res://Atelier/Extindere/test.cfg"
	h.save_enabled=true
	h.commit()
	h.save_enabled=false
	h.queue_free()
	await process_frame
	await process_frame
	h=scene.instantiate()
	root.add_child(h)
	h.profile="res://Atelier/Extindere/test.cfg"
	h.save_enabled=true
	h.read_save()
	h.save_enabled=false
	h.restore_doors()
	h.sync_prison()
	h.title_screen()
	await physics_frame
	await physics_frame
func check_door(k,x,z,x2,z2):
	h.travel_to(Vector3(x,3.6 if z<0 else -3.2,z),0,0)
	var dir=Vector3(x2-x,0,z2-z)
	var hit=h.player.move_and_collide(dir)
	check(h.doors[k] and h.locks[k].disabled and not hit and not h.player.move_and_collide(-dir),"reload "+k)
func go():
	seed(8634)
	scene=load("res://main.tscn")
	h=scene.instantiate()
	root.add_child(h)
	await physics_frame
	h.start(false)
	h.finish_intro()
	var prior=h.data.coins
	h.visit("Ancuta")
	h.catalogue(20)
	check(h.buttons[0].disabled and not h.for_sale(20) and h.data.coins==prior,"Ian quest only")
	# Fixture at the end of the chase, also covered end to end by ian.gd
	h.data.vow=8
	h.data.drink=20
	h.data.unlocked.append(20)
	await h.leave()
	h.data.keys=["opened_Dop","opened_Arhiva","opened_UsaDoi","opened_Zavor","Avariție","Martor","secret_Aur"]
	await checkpoint()
	check_door("Dop",-7,17,-7,19.5)
	check_door("Arhiva",-10.5,-17.1,-10.5,-18.54)
	check_door("UsaDoi",-7.5,-7.6,-7.5,-9.4)
	check_door("Zavor",-11,-.83,-13,-.83)
	check(h.data.drink==20 and h.data.coins==prior and h.data.vow==8 and not h.doors.Usa8,"saved bottles and pledge")
	for id in 4:
		h.fast_table()
		check(h.opponent==["Matei Ciorbaru","Robi","Nicu","Bogdan Bora"][id] and h.seats.count(h.seats[0])==1,"day "+str(id+1))
		h.select(1)
		check(h.table_ids.size()==h.cup_count() and 20 in h.table_ids and h.hand.is_empty(),"unlocked tarot")
		h.select(0)
		await create_timer(2.34).timeout
		if id==0:
			h.me=60
			h.own_cap=80
			h.mode="resolution"
			h.cards.hide()
			h.hand=[0,20]
			h.tarot_page(true)
			h.inspect_card(0)
			h.select(0)
			await create_timer(.62).timeout
			check(h.me==40 and h.own_cap==72,"Carafa 60/80 to 40/72")
			h.me=17
			h.inspect_card(0)
			check(h.buttons[0].disabled,"minimum")
			h.me=25
			h.earned=-1
			h.doses=[9,7,0]
			h.table_ids=[20,2,13]
			h.choose_cup()
			await create_timer(.45).timeout
			await h.pour(0)
			check(20 in h.hand and h.earned==20,"Ian redraw")
		if id==3:
			h.duel_no=h.bora_round
			h.layout_drinks()
			check(6 in h.table_ids and h.bora_round<=3,"boss signature")
		await h.result(true)
		await h.leave()
		if h.data.rest:
			h.go_to_bed()
			h.focus_world()
			assert(h.target=="Pat1")
			h.use()
			await h.sleep_now()
	check(h.data.day==4 and h.data.streak==4 and h.data.level==5,"progression")
	h.data.ending=[1]
	h.sync_prison()
	h.travel_to(Vector3(-14.18,-3.2,14.46),PI,-.12)
	h.visit("Liber")
	h.select(0)
	h.select(0)
	await create_timer(2.28).timeout
	check(h.power(7)>0 and h.data.sins.has(7),"secret relic")
	await h.leave()
	h.visit("Liber")
	h.select(1)
	await create_timer(.81).timeout
	check(h.secret_fight and h.opponent=="Petruț" and h.arena.position.y< -3 and h.phase=="offer","secret boss")
	h.select(0)
	await create_timer(2.34).timeout
	await h.result(true)
	await h.leave()
	h.secret("Carte")
	await h.leave()
	h.visit("Ancuta")
	h.select(3)
	h.select(0)
	await create_timer(.84).timeout
	check(h.secret_fight and h.opponent=="Purcar" and h.phase=="offer","secret Purcar")
	var prior_day=h.data.day
	var prior_streak=h.data.streak
	h.select(0)
	await create_timer(2.46).timeout
	h.result(false)
	await create_timer(3.66).timeout
	check(h.data.level==6 and h.power(7)>0 and 20 in h.data.unlocked and h.data.day==prior_day and h.data.streak==prior_streak and not h.data.lost and h.phase=="defeat","easy rematch")
	await checkpoint()
	check(not h.data.lost and h.data.level==6 and h.power(7)>0 and 20 in h.data.unlocked and h.data.day==prior_day,"easy progress persisted")
	h.queue_free()
	await process_frame
	print("FAILURES ",errors)
	quit(errors)
