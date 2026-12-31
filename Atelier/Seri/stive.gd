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
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.55).timeout
	for day in 4:
		h.preview_day(day,true)
		await create_timer(.5).timeout
		h.challenge()
		h.challenge_id=0
		h.layout_drinks()
		h.challenge_page()
		await snap("Rand"+str(day+3),.55)
		check(h.doses.size()==day+3,"count")
		for i in h.doses.size():
			var cup=h.tray[i]
			check(h.samples[i].mesh==h.bottles[h.table_ids[i]].mesh,"original bottles")
			check(h.doses[i]==h.value_for(h.table_ids[i]),"fixed value")
			for j in i:
				check(cup.position.distance_to(h.tray[j].position)>.15,"gap")
	var flask=h.aftermath.flask_on_table
	var anchor=flask.global_transform
	h.lock_offer(true)
	await create_timer(4.21).timeout
	check(h.mode=="slap" and flask.visible and flask.global_transform==anchor,"decor after shuffle")
	h.hand=[21,21]
	h.me=27
	h.rival=10
	h.refresh_meter()
	await h.finish_slap(true)
	await snap("Dublu",.72)
	check(h.reading.visible and h.hand.size()==2,"first hand")
	h.inspect_card(0)
	await snap("Vanator",.48)
	await h.play_leaf(-1)
	await snap("Primul",.44)
	check(h.rage==4 and h.shield==5,"first")
	h.inspect_card(0)
	await h.play_leaf(-1)
	await snap("Sase",.76)
	check(h.toast.size.y<=58 and h.toast.position.y>620,"compact total")
	check(h.rage==8 and h.shield==10 and h.mode=="pour","combined")
	check(h.my_dose(0)==maxi(0,h.doses[0]-10),"protection")
	h.known=h.available()
	await h.choose_cup()
	await snap("Revelate",.6)
	for i in 6:
		for j in i:
			check(not h.picks.get_child(i).get_global_rect().intersects(h.picks.get_child(j).get_global_rect()),"labels")
	h.request_cup(1)
	await snap("Total",.73)
	check(h.phase=="drink_check","confirm")
	h.doses=[8,8,8,8,8,8]
	h.dialog.hide()
	h.mode="pour"
	var previous=h.rival
	await h.pour(1)
	print("opponent ",previous," -> ",h.rival," cup 8 palm ",h.palm_bonus()," tarot ",h.rage)
	check(h.rival-previous==8+h.palm_bonus()+8,"actual rival total")
	check(h.me==27,"actual shield")
	await snap("NotaTarot",.72)
	h.new_hand()
	check(not h.shield and not h.rage,"reset")
	for hard in [true,false]:
		h.data.hard=hard
		h.data.coins=146
		h.resolve_stats(false)
		check(h.data.coins==146,"no loss")
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
