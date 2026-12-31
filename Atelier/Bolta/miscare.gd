extends SceneTree
# Deterministic preview. Direct the camera, seat the opponents and select
# milestones, leaving the actual animation drivers and gameplay running.
var h
var g
func _init():call_deferred("go")
func wait_for(seconds):
	await create_timer(seconds).timeout
func cue(tag):
	print("TAKE ",tag," ",Engine.get_process_frames())

func seat(id):
	h.quiet_table()
	h.preview_duel(id,false)
	h.reset_host()
	h.camera_tween.kill()
	h.cam.position=h.at_table(Vector3(0,1.42,1.38))
	h.cam.look_at(h.at_table(Vector3(0,1.18,-.34)))
	h.cam.fov=43.
	h.dialog.hide()
	h.table_fx.dismiss()
	h.challenge_id=0
	h.layout_drinks()
	for node in h.samples:node.hide()
	h.mind.setup(id,19213,h.rival,h.data.hard)
	h.war.split=false
	h.game_view=true
	h.cinematic=false
	h.mode="slap"
	h.phase="slap"
	h.quick_cup=false
	h.split_time=-1.
	h.rash=false
	h.valid=false
	h.me=0
	h.rolls=0.
	h.motion=0
	h.waiting=50.
	h.war.due=-1
	g.reset_round()

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	g=h.gestures
	h.motion=0
	h.skip_sound=false
	h.mute=false
	h.songs=false
	AudioServer.set_bus_mute(AudioServer.get_bus_index("MuzicaHan"),true)
	seed(2048)
	h.breeze.cat.mind.rng.seed=121
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	h.view_angle=50.
	g.scene_clock=100.
	await wait_for(.3)
	cue("Purcar")
	for action in ["lustru","toarna","carpa"]:
		h.gesture(h.host,action)
		await wait_for(2.07)
	cue("Noroc")
	h.view_angle=58.
	h.travel_to(Vector3(-2.87,0,2.25),0.,-.19)
	g.clink()
	await wait_for(1.63)
	cue("Alint")
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	await wait_for(.44)
	h.use()
	await wait_for(3.65)
	cue("Goana")
	h.view_angle=64.
	h.travel_to(Vector3(-4.24,0,.39),.54,-.58)
	h.breeze.cat.depart(h.player.position,true)
	for j in 52:
		await physics_frame
		h.cam.look_at(h.breeze.cat.position+Vector3.UP*.14)
		await process_frame
	cue("Perdea")
	h.view_angle=53.
	h.travel_to(Vector3(-10.52,3.6,-15.88),1.57,.14)
	h.breeze.draft(h.player.position+Vector3.FORWARD*.56)
	await wait_for(1.69)
	cue("Taraf")
	h.songs=true
	h.view_angle=61.
	h.travel_to(Vector3(-11.,-3.2,14.18),PI,-.19)
	h.orchestra.book_band("Brau",true)
	await wait_for(1.95)
	h.songs=false
	cue("Praf")
	h.travel_to(Vector3(-7.31,-3.2,15.46),PI,-.29)
	h.door("Dop",true)
	await wait_for(2.14)
	cue("Duel")
	h.travel_to(Vector3(0,0,2.52),0.,-.1)
	seat(2)
	h.lens_gain=.12
	h.me=h.own_cap-4
	h.slap_round()
	h.split_time=-1.
	h.war.piles=[[Vector2i(1,1),Vector2i(3,1),Vector2i(4,1)],[Vector2i(8,1),Vector2i(5,2)]]
	h.war.leader=0
	h.war.reset_round()
	h.waiting=50.
	h.refresh_meter()
	h.update_deck()
	g.next_idle=h.t+5.
	g.next_blink=h.t+5.
	g.next_trick=0.
	await wait_for(.19)
	g.idle_turn=0
	g.nerves()
	await wait_for(1.29)
	g.idle_turn=2
	g.nerves()
	await wait_for(1.11)
	cue("Fenta")
	h.cue_number=2
	h.deal_next()
	h.waiting=50.
	await wait_for(.87)
	h.deal_next()
	h.waiting=50.
	await wait_for(.55)
	h.hand_flip()
	h.waiting=50.
	await wait_for(1.67)
	cue("Ceasca")
	h.cards.hide()
	h.mode="resolution"
	h.rival=h.cap-1
	h.noroc.reserve(0)
	await wait_for(1.24)
	for id in [0,1,2,3,4,5,6,7]:
		cue(h.CAST_IDS[id])
		seat(id)
		h.me=h.own_cap
		h.refresh_meter()
		await wait_for(.45)
		h.result(false)
		await wait_for(1.62)
	cue("End")
	h.queue_free()
	await process_frame
	await wait_for(.38)
	quit()
