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
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=k
	e.keycode=k
	h._unhandled_input(e)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await create_timer(.76).timeout
	h.data.coins=242
	h.data.level=9
	h.data.day=2
	h.data.hard=true
	h.data.keys=["a"]
	var original=h.data.duplicate(true)
	var old_save=h.save_enabled
	key(KEY_F7)
	await snap("Zile",.68)
	key(KEY_TAB)
	await snap("Vise",.31)
	key(KEY_TAB)
	for i in 5:
		if i==1:
			var click=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=Vector2(335,299)
			click.pressed=true
			h._unhandled_input(click)
		else:key(KEY_1+i)
		await snap("Zi"+str(i+1),.85)
		check(h.data.day==i and h.test_day==i and h.mode=="dialog" and h.seats[0]==[2,1,0,6,3][i],"day "+str(i))
		check(h.data.hard and not h.save_enabled and (21 in h.data.unlocked)==(i==4),"practice")
		check(h.aftermath.sleep.visible==(i>=2) and h.aftermath.shower.visible==(i>=3),"inhabitants")
		check(h.aftermath.guest.visible==(i<2),"Cipri chair")
		if i==4:
			await h.leave()
			h.travel_to(Vector3(.993,0,-.806),0.,-.13)
			h.visit("Ancuta")
			await create_timer(.76).timeout
			h.catalogue(21)
			await snap("Mestervadasz",1.14)
			await h.leave()
		elif i<3:
			await h.leave()
			var pos=[Vector3(-2.87,0,2.51),Vector3(2.94,0,2.27),Vector3(1.48,0,1.97)][i]
			h.travel_to(pos,.636 if i==2 else 0.,-.23)
			await snap("CipriMasa"+str(i),.55)
			if i==0:
				h.travel_to(Vector3(-2.358,0,2.51),0.,-.19)
				await create_timer(.21).timeout
				check(h.target=="Cipri","target Cipri")
				key(KEY_E)
				await snap("CipriSalut",.85)
				check(h.chatting and h.speaker==9,"guest Hungarian")
				h.chat_next()
				h.chat_next()
				await create_timer(.6).timeout
				check(h.mode=="walk","guest return")
		else:
			await h.leave()
			h.meet("Purcar")
			await snap("CipriDialog",1.)
			check(h.chatting and h.speaker==9,"Cipri Hungarian")
			h.chat_next()
			h.chat_next()
			await create_timer(.41).timeout
			check(not h.chatting and h.mode=="dialog","table")
		key(KEY_F7)
		await process_frame
	await snap("Proba",.38)
	h.bar.end_test()
	await create_timer(.34).timeout
	check(h.mode=="menu" and h.data==original and h.save_enabled==old_save,"restore title")
	h.start(false)
	h.travel_to(Vector3(0,0,2.51),-.1,-.15)
	var pos0=h.player.position
	key(KEY_F7)
	key(KEY_4)
	await create_timer(.75).timeout
	await h.leave()
	key(KEY_F7)
	h.bar.end_test()
	check(h.mode=="walk" and h.player.position==pos0 and h.data==original,"restore walk")
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
