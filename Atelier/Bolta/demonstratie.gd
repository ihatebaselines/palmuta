extends SceneTree
var h
func _init():call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.songs=false
	h.mute=false
	h.skip_sound=false
	h.lens_gain=2.
	h.motion=2
	h.get_node("Muzica").stop()
	seed(525)
	h.preview_day(0,false)
	await create_timer(.54).timeout
	h.challenge()
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	await create_timer(4.31).timeout
	h.motion=2
	h.me=55
	h.rival=9
	h.data.alcohol=55
	h.data.shot_heat=0
	h.data.aromas.fill(0.)
	for id in [1,6,9,13,15]:h.remember_glass(id)
	h.refresh_meter()
	h.waiting=50.
	if h.war.center.is_empty():h.deal_next()
	h.waiting=50.
	await create_timer(1.48).timeout
	print("BEGIN ",Engine.get_process_frames())
	for i in 3:
		if h.war.due<0:
			h.deal_next()
			h.waiting=50.
		await create_timer(.76).timeout
	h.foe_hand.clear()
	h.doses=[9,8,7]
	await h.finish_slap(false)
	await create_timer(2.42).timeout
	var chosen=h.available()[0]
	h.request_cup(chosen)
	await create_timer(1.34).timeout
	h.select(0)
	await create_timer(3.43).timeout
	print("END ",Engine.get_process_frames())
	await create_timer(.6).timeout
	h.queue_free()
	await process_frame
	quit()
