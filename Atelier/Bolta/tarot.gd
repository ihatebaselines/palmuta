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
	h.split_time=-1
	h.slap_round()
	h.war.leader=0
	h.war.reset_round()
	h.waiting=50.
	await create_timer(.48).timeout
	var rpc=h.discord_presence
	check(not rpc.is_processing(),"test mode Discord disabled")
	check("Matei" in rpc.activity().details,"duel status")
	h.cards.hide()
	h.hand=[2]
	h.last_win=true
	h.tarot_page(true)
	await create_timer(.48).timeout
	h.inspect_card(0)
	h.activate_card()
	await create_timer(.68).timeout
	check(h.mode=="aim","target selection")
	var chosen=h.available()[0]
	h.request_cup(chosen)
	await create_timer(.25).timeout
	check(h.table_fx.flight!=null,"targeted card")
	await snap("Aruncare")
	await create_timer(.418).timeout
	await snap("Cununa")
	await create_timer(1.05).timeout
	check(h.table_fx.flight==null and chosen in h.known and h.cast==1,"card played once")
	check(h.mode=="pour","control back")
	h.picks.hide()
	h.labels_off()
	h.mode="resolution"
	h.motion=0
	h.valid=true
	h.cards.show()
	h.table_fx.impact(false,"slap")
	await create_timer(.285).timeout
	await snap("Contra")
	h.cards.hide()
	h.game_view=false
	h.offer_music=false
	h.mode="walk"
	h.player.position.y=-3.2
	check("beci" in rpc.activity().details,"cellar status")
	h.mode="sah"
	check("Răzvan" in rpc.activity().details,"chess status")
	h.mode="menu"
	check("Meniu" in rpc.activity().state,"menu status")
	print("GESTURI errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.37).timeout
	quit(errors)
