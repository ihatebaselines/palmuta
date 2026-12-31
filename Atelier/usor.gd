extends SceneTree
# godot --headless --fixed-fps 30 --quit-after 1500 --script res://Atelier/usor.gd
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

func play():
	h.select(0)
	await create_timer(2.62).timeout
	check(h.game_view and not h.quick_cup and h.mode=="slap","entered duel "+h.mode)

func go():
	seed(149)
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_physics_process(false)
	h.set_process(false)
	h.fresh_game(false)
	h.finish_intro()
	var temp="user://easy_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	h.profile=temp
	h.save_enabled=true
	var d=h.data
	d.coins=116
	d.sins=[1,2]
	d.level=9
	d.slots=4
	d.card_levels={1:1}
	d.keys=["opened_Dop"]
	d.unlocked.append_array([6,20])
	d.drink=20
	d.stories=["Ion"]
	d.found_cards=[3,6]
	d.night_cap=h.resistance()
	d.alcohol=11
	d.shot_heat=8
	d.shots=1
	d.aromas[2]=16.
	d.wins=2
	d.streak=2
	d.day=2
	d.vow=2
	d.friendship={"trust":90,"pets":2,"day":"0-2","given":true,"tarot":1}
	h.seat_guests(2)
	h.sync_oath()
	h.fast_table()
	h.challenge()
	check(h.phase=="offer" and h.seats[0]==0,"Nicu's offer")
	var old_spent=d.totals.spent
	h.reroll_challenge()
	check(d.coins<116,"rerolled")
	await play()
	h.spend(6)
	d.friendship.tarot=-1
	d.alcohol=h.own_cap+6
	h.duel_tax=8
	h.own_cap-=8
	d.aromas[2]=99.
	d.found_cards.append(10)
	h.hand=[7,12]
	h.me=d.alcohol
	h.rival=33
	h.commit()
	await h.result(false)
	check(h.mode=="dialog" and h.phase=="defeat" and h.dialog.visible,"no forced bath")
	check(h.choices.size()==2 and h.choices[0][1]==h.retry_duel,"rematch offered")
	check(h.data.losses==1 and h.data.day==2 and h.data.streak==2 and h.data.wins==2 and not h.data.lost,"only the fight lost")
	check(h.data.coins==116 and h.data.totals.spent==old_spent and h.duel_tax==0,"refund attempt")
	check(h.data.alcohol==11 and h.data.shot_heat==8 and h.data.aromas[2]==16. and h.data.shots==1,"pre-duel alcohol")
	check(h.data.drink==20 and 20 in h.data.unlocked and h.data.sins==[1,2] and h.data.card_levels=={1:1} and h.data.slots==4,"equipment")
	check(h.data.friendship.tarot==1 and h.data.friendship.day==h.breeze.cat.social.day_key(),"cat gift and day")
	check(10 in h.data.found_cards and h.data.vow==2 and h.data.keys==["opened_Dop"] and h.data.level==9,"keeps discoveries and access")
	check(h.hand.is_empty() and h.me==0 and h.rival==0 and h.duel_entry.is_empty(),"round cleared")
	h.result(false)
	check(h.data.losses==1,"ignore duplicate result")
	if OS.get_environment("PALMUTA_SNAPSHOT")!="":
		await create_timer(.48).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(OS.get_environment("PALMUTA_SNAPSHOT"),.95)
	h.select(0)
	check(h.seats[0]==0 and h.phase=="offer" and not h.game_view and h.duel_no==1,"replay first hand, same opponent")
	await play()
	h.confirm_leave()
	check(h.choices[1][0]=="Închei partida","Easy forfeit dialog")
	h.select(1)
	await create_timer(2.).timeout
	check(h.phase=="defeat" and h.data.day==2 and h.data.losses==2,"forfeit only one duel")
	h.select(1)
	await create_timer(.62).timeout
	check(h.mode=="walk" and h.seats[0]==0 and not h.data.lost,"return to inn")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.losses==2 and h.data.level==9 and h.data.day==2 and h.data.streak==2 and h.data.drink==20 and h.data.coins==116 and not h.data.lost,"reload")
	h.fast_table()
	h.challenge()
	await play()
	h.me=12
	h.rival=h.cap
	var old_limit=h.resistance()
	await h.result(true)
	check(h.resistance()==old_limit+3+2*h.power(2) and h.data.night_cap>=h.resistance(),"Easy +3 stacks with the no-tarot level")
	check(h.data.day==3 and h.data.rest and h.data.wins==3 and h.data.streak==3 and h.data.coins>116,"win after rematch")
	await h.leave()
	h.data.day=5
	h.data.rest=false
	h.data.bilet=true
	h.data.caiac=true
	h.data.mocan=true
	h.data.somes=true
	h.data.chess=[0]
	h.data.keys=["Purcar_invins","Martor","Petruț_liber","opened_Zavor"]
	h.sync_prison()
	await h.challenge_secret(5)
	await play()
	await h.result(false)
	check(h.freed() and h.doors.Zavor and h.data.bilet and h.Route.available(h.data,5,5),"prisoner state")
	h.select(0)
	check(h.secret_fight and h.seats[0]==5 and h.phase=="offer","secret rematch")
	await h.leave()
	check(not h.secret_fight and h.mode=="walk","return from secret rematch")
	for difficulty in [false,true]:
		h.data.hard=true
		h.data.ian=difficulty
		h.data.day=3
		h.data.streak=3
		h.data.lost=false
		h.data.keys=["Martor"]
		h.data.bilet=true
		h.seat_guests(3)
		h.resolve_stats(false)
		check(h.data.day==0 and h.data.lost and not h.data.bilet and not h.data.keys and h.data.streak==0,"Hard and Ian retain penalty")
	h.save_enabled=false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	h.queue_free()
	for i in 12:await process_frame
	print("EASY ",checks," checks, ",errors," failures")
	quit(errors)
