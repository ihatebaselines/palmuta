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
	await snap("Carte",.9)
	h.velvet.page("settings")
	await snap("Setari",.84)
	h.velvet.items.Comenzi.pressed.emit()
	for i in 4:
		await snap("Comenzi"+str(i),.66)
		if i<3:h.select(0)
	h.select(1)
	await snap("SetariBack",.61)
	check(h.mode=="menu" and h.velvet.screen=="settings","settings")
	h.velvet.page("main")
	h.menu.get_node("Rapid").pressed.emit()
	await snap("Start",1.)
	check(not h.toast.visible,"start tutorial")
	h.seat_guests(1)
	h.challenge()
	h.lock_offer(true)
	await create_timer(4.3).timeout
	h.split_time=-1
	h.slap_round()
	h.war.leader=0
	h.war.reset_round()
	h.deal_next()
	h.waiting=10.
	await snap("MasaNoua",.64)
	check(not h.toast.visible,"slap toast")
	h.cards.hide()
	h.mode="resolution"
	h.table_fx.burst("Scut de 3 puncte",1)
	await snap("Lupu",.59)
	await create_timer(1.).timeout
	h.last_win=true
	h.hand=[]
	h.choose_cup()
	await snap("Alegere",.89)
	check(not h.toast.visible,"cup toast")


	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
