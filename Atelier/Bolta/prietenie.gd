extends SceneTree
var h
var errors=0
var social
var cat
var props
var shot_mode=true
func _init():call_deferred("go")
func check(v,label):
	if not v:
		errors+=1
		printerr("FAIL ",label)
func wait_for(t):await create_timer(t).timeout
func shot(tag):
	print("TAKE ",tag," ",Engine.get_process_frames())
	if not shot_mode or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func aim(pos,key):
	var ray=props.POINTS[key]-(pos+Vector3.UP*1.57)
	h.travel_to(pos,atan2(-ray.x,-ray.z),asin(ray.normalized().y))
	h.focus_world()
	check(h.target==key,"aim "+key+" got "+h.target)
func memory():
	var book={}
	for who in 8:
		var ai=h.mind
		ai.setup(who,717,0)
		ai.meet(book,717)
		var observer=ai.memory
		var b=observer.chance()
		var rng=ai.rng.state
		for i in 8:observer.press(i,.30,true,2)
		check(observer.chance()>b,"fast")
		for i in 4:
			check(observer.attempt(10.+10.*i,true,true),"bait")
			observer.press(10.24+10.*i,.24,false,0)
		check(observer.sample.bit==4. and observer.sample.baits==4.,"credit")
		check(not observer.attempt(42.,true) and not observer.attempt(80.,false),"rest")
		check(rng==ai.rng.state,"independent RNG")
		observer.tarot(5)
		observer.finish(book,true,1)
		observer.finish(book,true,1)
		check(book[str(who)].games==1 and book[str(who)].beaten==1,"unique")
		ai.setup(who,321,0)
		ai.meet(book,321)
		check(observer.sample.sum>0. and observer.past.counter==5 and "tarot" in observer.remark(false),"replay")
		check(observer.gossip>.50,"rumour")
	h.data.rivals=book
	h.data.friendship={"trust":90,"pets":1,"day":"0-0","given":true,"tarot":1}
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.rivals.size()==9 and h.data.friendship.get("trust")==90,"read")
	h.seats[0]=2
	h.resolve_stats(false)
	check(h.data.rivals.size()==9 and social.trust()==90,"survive defeat")
	var original=h.data.duplicate(true)
	h.practice_snapshot(false)
	h.preview_duel(1,false)
	h.data.friendship.trust=50
	h.data.rivals["1"].games=444
	h.finish_sparring(false)
	check(h.data.rivals==original.rivals and h.data.friendship==original.friendship,"F7 isolated")
	h.data=h.NEW.duplicate(true)
	h.seat_guests(0)
	h.commit()
func go():
	OS.set_environment("PALMUTA_TEST","1")
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	social=h.breeze.cat.social
	cat=h.breeze.cat
	props=h.gestures.props
	h.profile="user://qa-prietenie.cfg"
	h.data=h.NEW.duplicate(true)
	h.save_enabled=true
	h.finish_intro()
	h.motion=0
	h.skip_sound=false
	h.songs=false
	h.mute=false
	memory()
	h.game_view=false
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	cat.position=cat.HEARTH
	cat.rest()
	cat.settle=.5
	h.data.friendship={"trust":30}
	h.view_angle=54.
	await wait_for(.24)
	var start=h.data.coins
	print("BEFORE ",cat.state," ",cat.position," ",h.target," ",h.mode," ",cat.approachable()," ",cat.visible)
	h.use()
	await wait_for(1.43)
	await shot("MițaLaVatră")
	await wait_for(2.77)
	await shot("DarulMitei")
	check(social.trust()==40 and h.data.coins==start+1,"first pet and coin")
	social.reward()
	social.reward()
	check(social.trust()==50 and h.data.coins==start+1,"pets/day")
	h.data.day=1
	social.reward_rng.seed=1
	while true:
		var old=social.reward_rng.state
		if social.reward_rng.randf()<.20:
			social.reward_rng.state=old
			break
	social.reward()
	check(social.trust()==60 and h.data.friendship.get("tarot",-1)>=0,"tarot")
	await wait_for(.52)
	await shot("DarTarot")
	h.quick_cup=false
	check(social.claim()>=0 and social.claim()==-1,"single claim")
	await wait_for(2.58)
	print("GUIDE ",social.leading," ",social.goal," ",cat.state," ",cat.position," ",social.lead_after)
	check(social.leading,"guide")
	var end=cat.trail.sample_baked(cat.trail.get_baked_length()) if cat.trail else cat.HEARTH
	h.travel_to(Vector3(-4.39,0,.81),.33,-.57)
	await wait_for(1.19)
	await shot("MitaDrum")
	h.travel_to(Vector3(0,0,2.52),.31,-.54)
	await wait_for(.34)
	check(social.paused,"wait for player")
	# Stay a metre behind, on the same aisle, including the corners.
	for i in 168:
		if not social.leading:break
		h.player.position=cat.trail.sample_baked(maxf(0.,cat.travelled-1.3))
		h.yaw=atan2(h.player.position.x-cat.position.x,h.player.position.z-cat.position.z)
		h.pitch=-.81
		await wait_for(.1)
	print("Destination ",cat.position," ",end)
	check(cat.position.distance_to(end)<.06,"destination")
	check(not social.leading,"guide finish")
	var th=h.gestures.thresholds
	h.travel_to(Vector3(-4.,0,2.4),PI*.5,-.34)
	await wait_for(.21)
	h.player.position.x=-4.41
	await wait_for(.31)
	check(th.energy>.87 and h.cam.fov<h.view_angle,"stairs pulse")
	await shot("SpreBeci")
	th.steer()
	await wait_for(.10)
	check(is_equal_approx(h.cam.fov,h.view_angle),"steer")
	h.motion=1
	h.player.position.x=-3.97
	await wait_for(.29)
	check(is_equal_approx(h.cam.fov,h.view_angle),"motion")
	h.motion=0
	h.view_angle=46.
	aim(Vector3(-2.51,0,2.21),"BanStanga")
	await wait_for(.14)
	h.use()
	await wait_for(.32)
	await shot("AruncareBan")
	await wait_for(.65)
	aim(Vector3(2.56,0,1.91),"BanDreapta")
	await wait_for(.18)
	await shot("BanDreapta")
	aim(Vector3(-.25,0,1.78),"BanJoc")
	await wait_for(.13)
	h.use()
	await wait_for(.43)
	await shot("NorocMoneda")
	await wait_for(.57)
	aim(Vector3(.28,0,1.66),"Bilet")
	await wait_for(.23)
	h.use()
	await wait_for(.25)
	check(props.busy and props.props_wave.slope.length()>.002,"push cup")
	await wait_for(.37)
	await shot("SubCeasca")
	await wait_for(3.12)
	check(not props.busy and props.vessel.position.is_equal_approx(props.base),"reset cup")
	aim(Vector3(0,0,1.82),"BateMasa")
	await wait_for(.14)
	h.use()
	check(social.leading or cat.mind.get_closest_point(cat.position)==9,"beckon")
	h.data.friendship.trust=80
	h.view_angle=65.
	h.preview_duel(2,false)
	await wait_for(.76)
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	await wait_for(4.5)
	check(h.mind.adaptive and not props.visible,"in game")
	h.mind.memory.ready_at=0.
	h.mind.memory.exposed_at=-1.
	h.war.leader=0
	h.war.reset_round()
	h.war.piles=[[Vector2i(1,1),Vector2i(3,1)],[Vector2i(1,3),Vector2i(4,1)]]
	h.split_time=-1.
	h.deal_next()
	h.deal_next()
	check(h.valid,"double")
	h.strike()
	check(h.mind.memory.local_n==1. and h.mind.memory.sample.doubles==1.,"strike recorded")
	await wait_for(1.65)
	h.cam.position=Vector3(0,1.495,1.58)
	h.cam.look_at(Vector3(0,1.135,.009))
	h.cam.fov=44.
	h.camera_tween.kill()
	h.duel_no=1
	h.new_hand()
	await wait_for(.60)
	check(social.on_table and h.mode=="transition","jump")
	await shot("MițaPeMasă")
	await wait_for(.52)
	await shot("Intrusa")
	await wait_for(1.48)
	check(not social.on_table and h.phase=="offer" and social.decoy,"distraction")
	check(h.gestures.waves.size()==10,"10 surfaces")
	var wave=h.gestures.waves[0]
	wave.reset()
	wave.update(.016,0)
	wave.impact(1.)
	for f in 7:wave.update(1./60.,0)
	check(wave.slope.length()>.01,"liquid")
	for f in 180:wave.update(1./60.,0)
	check(wave.slope.length()<.001,"settle")
	wave.update(.016,2)
	check(wave.slope==Vector2.ZERO,"reduced")
	h.queue_free()
	await process_frame
	await wait_for(.56)
	print("PRIETENIE errors ",errors)
	quit(errors)
