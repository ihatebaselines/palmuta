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
func key(k,down=true):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await process_frame
func tap(k):
	await key(k)
	await key(k,false)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.motion=2
	h.lens_gain=2.
	h.data.alcohol=62
	h.data.shots=1
	h.data.shot_heat=15
	for id in [0,1,6,9,13,15]:h.remember_glass(id)
	h.travel_to(Vector3(0,0,2.52),0.,-.1)
	var idle=h.player.position
	await create_timer(.61).timeout
	check(idle.distance_to(h.player.position)<.01,"no drift at rest")
	await key(KEY_W)
	var deviation=0.
	for i in 37:
		await process_frame
		deviation=maxf(deviation,absf(h.player.position.x-idle.x))
	await key(KEY_W,false)
	print("stagger ",deviation)
	check(deviation>.23,"stagger despite motion off")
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
	var card=h.cards_in_play[h.war.center.size()-1]
	var old=card.position
	await snap("Carti1")
	await create_timer(.66).timeout
	await snap("Carti2")
	print("moved ",card.position.distance_to(old)," shader ",card.material.get_shader_parameter("strength"))
	check(card.position.distance_to(old)>5 and card.material.get_shader_parameter("strength")>.8,"card movement")
	h.foe_hand.clear()
	h.doses=[9,8,7]
	await h.finish_slap(false)
	await create_timer(.7).timeout
	check(h.noroc.first>=0 and h.rival==9 and h.me==55 and h.mode=="pour","opponent waited")
	var chosen=h.available()[0]
	var other=h.noroc.first
	await snap("Aleg1")
	var label=h.picks.get_child(chosen)
	var old_label=label.position
	for j in 35:
		await process_frame
		var point=h.cam.unproject_position(h.tray[chosen].global_position+Vector3(0,-.021,.067))
		if label.position.distance_to(point+Vector2(-label.size.x*.5,4))>1.6:
			check(false,"detached")
			break
	check(old_label.distance_to(label.position)>10.,"moving cup numbers")
	await snap("Aleg2")
	var click=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=h.cam.unproject_position(h.tray[chosen].global_position)
	h._unhandled_input(click)
	check(h.phase=="drink_check","click on the visible cup")
	h.select(0)
	await create_timer(.715).timeout
	await snap("Privire")
	check(h.noroc.stage=="eyes" and h.me==55 and h.rival==9,"eye contact before drinking")
	await create_timer(.58).timeout
	await snap("Cioc")
	await create_timer(.47).timeout
	await snap("Beau")
	await create_timer(2.5).timeout
	print("scores ",h.me," ",h.rival," reserved ",other," phase ",h.phase)
	check(h.rival==9+[9,8,7][other] and h.me==55+[9,8,7][chosen]+h.foe_bias,"both after toast")
	check(h.noroc.first<0 and not h.noroc.visible,"cleared")
	h.quiet_table()
	h.game_view=false
	h.cinematic=false
	h.preview_day(3,false)
	await create_timer(.64).timeout
	h.challenge()
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	await create_timer(4.35).timeout
	h.me=75
	h.data.alcohol=75
	for i in 12:h.data.aromas[i]=100.
	h.foe_hand.clear()
	h.hand.clear()
	await h.finish_slap(true)
	await create_timer(.55).timeout
	h.forced=2
	h.extra=true
	h.known=h.available()
	await h.choose_cup()
	for j in 73:
		await process_frame
		for i in 6:
			var a=h.picks.get_child(i).get_global_rect()
			for k in i:
				if a.intersects(h.picks.get_child(k).get_global_rect()):
					check(false,"label collision "+str([i,k]))
					break
	await snap("SaseAmestec")
	h.doses=[1,1,1,1,1,1]
	h.shield=9
	h.pour(0)
	await create_timer(.74).timeout
	await snap("PrivireCipri")
	await create_timer(.55).timeout
	await snap("CiocCipri")
	await create_timer(3.55).timeout
	check(h.doses.count(-1)==3 and h.doses[2]==-1 and h.rival==2+h.palm_bonus(),"forced double")
	print("TOAST errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.49).timeout
	quit(errors)
