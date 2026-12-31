extends SceneTree
# Directed showcase in a disposable session. Accelerate progression to show all
# the relationship tiers without changing the saved campaign.
var h
var cat
func _init():call_deferred("go")
func wait_for(dt):await create_timer(dt).timeout
func cue(tag):print("TAKE ",tag," ",Engine.get_process_frames())
func aim(p,key):
	var ray=h.gestures.props.POINTS[key]-(p+Vector3.UP*1.57)
	h.travel_to(p,atan2(-ray.x,-ray.z),asin(ray.normalized().y))
	await wait_for(.34)
	h.use()
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	OS.set_environment("PALMUTA_TEST","1")
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.data=h.NEW.duplicate(true)
	h.save_enabled=false
	h.finish_intro()
	h.motion=0
	h.skip_sound=false
	h.mute=false
	h.songs=false
	seed(92134)
	cat=h.breeze.cat
	cat.mind.rng.seed=121
	h.view_angle=51.
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	cat.settle=1.
	h.data.friendship={"trust":30}
	cue("Vatra")
	await wait_for(.56)
	h.use()
	await wait_for(5.24)
	cue("Banut")
	h.view_angle=42.
	await aim(Vector3(-.25,0,1.72),"BanJoc")
	await wait_for(1.45)
	cue("Bilet")
	h.view_angle=37.
	await aim(Vector3(.28,0,1.58),"Bilet")
	await wait_for(3.28)
	cue("Chemarea")
	h.data.friendship={"trust":50}
	h.data.day=1
	cat.position=cat.HEARTH
	cat.rest()
	h.view_angle=53.
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	await wait_for(.15)
	cat.social.reward_rng.seed=1
	while true:
		var old=cat.social.reward_rng.state
		if cat.social.reward_rng.randf()<.20:
			cat.social.reward_rng.state=old
			break
	cat.social.reward()
	await wait_for(2.78)
	h.travel_to(Vector3(-4.33,0,.98),.442,-.59)
	await wait_for(2.36)
	cue("Beci")
	h.view_angle=67.
	h.travel_to(Vector3(-3.1,0,2.50),PI*.5,-.35)
	for i in 106:
		await physics_frame
		h.player.position.x=lerpf(-3.12,-10.65,i/105.)
		h.pitch=lerpf(-.30,-.092,smoothstep(.72,1.,i/105.))
		await process_frame
	cue("Revanșa")
	h.data.friendship={"trust":80}
	h.data.day=0
	h.data.rivals={"2":{"games":1,"won":true,"last":"pair","beaten":1,"n":7.,"sum":6.}}
	h.preview_duel(2,false)
	await wait_for(.63)
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	while h.mode!="slap":await process_frame
	cue("Replica")
	await wait_for(2.27)
	h.war.leader=0
	h.war.reset_round()
	h.war.piles=[[Vector2i(1,1),Vector2i(3,1)],[Vector2i(8,1),Vector2i(3,2)]]
	h.split_time=-1.
	h.cue_number=2
	h.gestures.next_trick=0.
	h.deal_next()
	h.waiting=50.
	await wait_for(.97)
	cue("Intrusa")
	h.cam.position=Vector3(0,1.495,1.58)
	h.cam.look_at(Vector3(0,1.135,.009))
	h.cam.fov=44.
	h.duel_no=1
	h.new_hand()
	await wait_for(2.13)
	cue("End")
	h.queue_free()
	await process_frame
	await wait_for(.45)
	quit()
