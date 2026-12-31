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
	var bar=h.bar
	var funds=h.data.coins
	bar.test_menu()
	bar.switch_page()
	await snap("Vise",.68)
	bar.play_dream(0)
	bar.play_dream(1)
	check(not bar.world and h.mode=="vise","old routes")
	bar.chance.seed=2349
	var count=0
	for i in 20000:
		var result=bar.destination()
		if result==2:count+=1
		elif result!=-1:check(false,"wrong room")
	print(count," / 20000 C1")
	check(abs(count-3000)<165,"probability")
	bar.back()
	h.start(true)
	bar.travel()
	bar.change(-1)
	bar.pick(21)
	check(bar.selection.is_empty() and not h.for_sale(21),"locked")
	await snap("Raft",.7)
	bar.pick(6)
	bar.pick(17)
	bar.pick(1)
	h.data.alcohol=h.data.night_cap-1
	var before=h.data.alcohol
	var cost=bar.cost()
	for i in 200:
		bar.chance.seed=i
		if bar.destination()==-1:
			bar.chance.seed=i
			break
	bar.serve()
	await create_timer(2.83).timeout
	check(h.mode=="bar" and h.data.alcohol==before and h.data.coins==funds-cost,"no forced event")
	bar.pick(0)
	for i in 200:
		bar.chance.seed=i
		if bar.destination()==2:
			bar.chance.seed=i
			break
	bar.serve()
	await create_timer(2.83).timeout
	check(h.mode=="vis" and bar.dream_id==2,"C1")
	bar.wake()
	await snap("Trezit",1.33)
	check(h.mode=="walk" and h.data.alcohol>0,"awake")
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
