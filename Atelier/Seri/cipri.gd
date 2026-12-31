extends SceneTree
var h
var err=0
func _init():call_deferred("go")
func snap(tag,seconds=.1):
	await create_timer(seconds).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Seri/"+tag+".jpg",.96)
	print("SNAP ",tag," ",h.mode)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.48).timeout
	h.velvet.page("player")
	await create_timer(.45).timeout
	h.velvet.toggle_shuffle()
	check(h.velvet.playlist.size()==h.velvet.TRACKS.size() and h.velvet.playlist.size()==65 and h.velvet.tracks!=0,"shuffle")
	h.velvet.tracks=30
	h.score("Cipri")
	await snap("Disc",1.82)
	h.velvet.page("main")
	h.start(true)
	await create_timer(1.).timeout
	h.data.day=2
	h.seat_guests(2)
	h.travel_to(Vector3(7.21,3.6,-10.17),-1.17,-.55)
	await snap("Camera7",.55)
	check(h.aftermath.sleep.visible and not h.aftermath.shower.visible and h.target=="SomnRobi","Robi "+h.target)
	h.visit("SomnRobi")
	await snap("Robi",.87)
	await h.leave()
	h.data.day=3
	h.seat_guests(3)
	h.travel_to(Vector3(-13.55,-3.2,.37),1.26,-.27)
	await snap("BaieJos",.55)
	check(h.aftermath.shower.visible and h.target=="CadaNicu","Nicu "+h.target)
	h.visit("CadaNicu")
	await snap("Nicu",.85)
	await h.leave()
	h.travel_to(Vector3(0,0,1.77),0.,-.1)
	h.visit("Purcar")
	await snap("Maghiar",1.)
	check(h.seats[0]==6 and not h.for_sale(21),"day 4")
	h.select(0)
	await snap("Cipri",1.)
	check(h.phase=="offer" and 0 in h.table_ids,"challenge")
	check(h.samples[h.table_ids.find(0)].mesh==h.bottles[0].mesh and h.aftermath.flask_on_table.visible,"Aqua")
	h.lock_offer(true)
	await snap("CipriJoc",4.66)
	check(h.game_view and not h.quick_cup,"duel")
	h.rival=h.cap*.65
	h.evolve()
	await snap("CipriPutere",.4)
	await h.result(true)
	await snap("CipriVictorie",.5)
	check(h.data.day==4 and h.data.rest and 21 in h.data.unlocked and h.for_sale(21),"reward")
	await h.leave()
	h.bar.travel()
	h.bar.change(-1)
	h.bar.pick(21)
	check(h.bar.selection==[21] and h.bar.units() in range(1,16),"unlocked")
	await snap("RaftNou",.81)
	var bar=h.bar
	for i in 200:
		bar.chance.seed=i
		if bar.destination()==-1:
			bar.chance.seed=i
			break
	bar.serve()
	await snap("Cerbul",.89)
	await create_timer(1.86).timeout
	bar.back()
	await h.leave()
	h.person="Pat1"
	await h.sleep_now()
	check(h.seats[0]==3 and not h.data.rest and h.data.alcohol==0,"Bora")
	h.resolve_stats(true)
	check(h.data.day==5 and not h.data.rest,"end")
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
