extends SceneTree
var h
var err=0
var render=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func snap(tag,dt=.35):
	await create_timer(dt).timeout
	if not render:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Balans/"+tag+".jpg",.96)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.38).timeout
	h.start(false)
	h.travel(17.79)
	await snap("iarna")
	h.travel(4.85)
	await snap("felinar",.22)
	h.travel(7.46)
	await snap("ninsoare",.25)
	h.finish_intro()
	await create_timer(.49).timeout
	for day in h.ORDER.size():
		h.data.day=day
		h.seat_guests(day)
		var who=h.seats[0]
		if who==6:
			h.resolve_stats(true)
			h.data.rest=false
			continue
		var count=h.WITNESSES.find(who)+1
		check(not h.thread_ready(who),"before victory")
		h.resolve_stats(true)
		h.data.rest=false
		h.seat_guests(h.data.day)
		var person=["Purcar","Ion","Vasile","Bora"][h.seats.find(who)]
		if who==1:person="SomnRobi"
		if who==0:person="CadaNicu"
		h.visit(person)
		await create_timer(.58).timeout
		var point=h.choices.find_custom(func(o):return o[0]==h.Letter.EVENTS[who][0])
		check(point>=0,"clue available "+person)
		h.select(point)
		check(h.theatre.visible and h.choices.size()==4 and h.speaker==who,"theatre")
		if day==0:await snap("martor",.34)
		h.select(day%2)
		if who==3:await snap("asul",.39)
		check(h.thread_count()==count,"count")
		h.select(0)
		check(h.thread_count()==count,"once")
		h.select(2)
		await create_timer(.53).timeout
	h.open_notes()
	await snap("firul")
	await h.leave()
	for option in 2:
		h.exit_story()
		h.select(3)
		check(h.choices.size()==3,"branch")
		if option==0:await snap("rasarit")
		h.select(option)
		check(h.mode=="film" and h.cutscene.index==7+option,"cut")
		h.cutscene.tick(3.2)
		check(h.hud.get_node("Benzi/Sub").text.contains(h.Letter.DAWN[option][1][2]),"subtitle")
		h.cutscene.finish()
		check(h.column.get_node("Titlu").text.begins_with("A cincea mână"),"end")
		await h.leave()
	print("CHECK story errors ",err)
	h.queue_free()
	await create_timer(.32).timeout
	quit(int(err>0))