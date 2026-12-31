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
	h.motion=0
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
	h.motion=0
	h.split_time=-1
	h.slap_round()
	h.war.leader=0
	h.war.reset_round()
	h.waiting=50.
	await create_timer(.48).timeout
	print("BEGIN ",Engine.get_process_frames())
	await create_timer(.31).timeout
	h.deal_next()
	h.waiting=50.
	await create_timer(.68).timeout
	h.table_fx.impact(true,"slap")
	h.sound("Poc",-5)
	h.mode="resolution"
	await create_timer(1.31).timeout
	h.cards.hide()
	await h.table_fx.cast_tarot(15,Vector2(165,266),Vector2(640,518),false)
	await create_timer(.79).timeout
	await h.table_fx.cast_tarot(4,Vector2(640,265),Vector2(640,474),true)
	await create_timer(.8).timeout
	for id in 8:
		h.quiet_table()
		h.preview_duel(id,false)
		h.reset_host()
		h.camera_tween.kill()
		h.cam.position=h.at_table(Vector3(0,1.48,1.66))
		h.cam.look_at(h.at_table(Vector3(0,1.15,-.29)))
		h.cam.fov=49.
		h.dialog.hide()
		h.table_fx.dismiss()
		h.game_view=true
		h.mode="resolution"
		h.motion=0
		h.meter.show()
		h.refresh_meter()
		h.table_fx.burst(["Lovitura lui Nicu","Scut de 3 puncte","Flacăra lui Matei","Cartea Borei","Ceașca lui Purcar","Cheia lui Petruț","Cerbul lui Cipri","Păstrăvul lui Mocan"][id],1)
		assert(h.table_fx.who==id)
		await create_timer(1.48).timeout
	print("END ",Engine.get_process_frames())
	await create_timer(.36).timeout
	h.queue_free()
	await process_frame
	quit()
