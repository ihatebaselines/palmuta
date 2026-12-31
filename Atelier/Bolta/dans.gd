extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func snap(tag):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
	print("SNAP ",tag," ",h.mode)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.data=h.NEW.duplicate(true)
	h.save_enabled=false
	h.skip_sound=false
	h.mute=false
	h.songs=true
	h.finish_intro()
	var coins=h.data.coins
	for i in 3:
		h.travel_to(Vector3(-11,-3.2,15),PI,0.)
		h.visit("Taraf")
		await create_timer(.76).timeout
		h.select(4)
		check(h.choices.size()<=h.buttons.size() and h.choices[-1][0]=="Înapoi","back button is reachable")
		h.select(3)
		check(h.choices.size()==4 and h.choices[i][1].get_bound_arguments()==[17+i],"list of dances")
		if i==0:await snap("JocuriDeDans")
		h.select(i)
		await create_timer(1.62).timeout
		var b=h.orchestra.band
		print("Band ",b.stream.resource_path," ",b.volume_db,"dB")
		check(h.mode=="walk" and h.data.coins==coins and b.stream==h.orchestra.tune(h.TUNES[17+i]) and b.playing and not b.stream_paused and b.volume_db> -35.,"free dance "+str(i))
	h.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("DANCE errors ",errors)
	quit(errors)
