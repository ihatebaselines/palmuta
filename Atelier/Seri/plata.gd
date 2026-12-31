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
	h.start(true)
	var bar=h.bar
	for balance in [0,5,39]:
		for win in [false,true]:
			h.data.coins=balance
			h.data.streak=2
			h.data.day=2
			h.data.level=9
			h.data.alcohol=38
			bar.travel()
			bar.play_dream(3)
			var g=bar.world.arcade
			g.waiting=false
			g.done=win
			g.lost=not win
			await create_timer(2.1).timeout
			bar.wake()
			print(balance," -> ",h.data.coins," victory ",win)
			check(h.data.coins==(balance if win else maxi(0,balance-10)),"fee")
			check(h.data.streak==2 and h.data.day==2 and h.data.alcohol==38 and h.data.level==9,"campaign")
			check(h.mode=="walk" and h.test_day<0 and not bar.world,"bar")
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
