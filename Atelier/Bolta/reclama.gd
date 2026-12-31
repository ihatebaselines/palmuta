extends SceneTree
# In-engine takes for PLM Studios. Keep this in the ignored Atelier directory.
const DIR="res://Atelier/Bolta/Teaser/frames/"
var h
var frame=0
var quick=false
func _init():call_deferred("go")
func rec(label,n,move=Callable()):
	print("SHOT ",frame," ",label," ",h.mode," ",h.phase," ",h.cam.position," ",h.cam.fov)
	for i in n:
		if move.is_valid():move.call(i/float(n))
		await RenderingServer.frame_post_draw
		if not quick or frame%12==0:
			var err=root.get_texture().get_image().save_jpg(DIR+"%05d.jpg"%frame,.964)
			if err!=OK:
				printerr("Capture failed: ",err)
				quit(3)
		frame+=1
		await process_frame
func opening(u):
	var x=smoothstep(-.4,1.3,u)
	h.player.position=Vector3(.13,0,-.83).lerp(Vector3(.53,0,-1.15),x)
	h.host.position.z=-2.435
	h.view_angle=41.-3.*x
	h.pitch=-.082
	h.yaw=atan2(h.player.position.x-.709,h.player.position.z+2.435)+.25
	h.walk_camera()
func bar(u):
	opening(.54+.46*u)
func seat(id):
	h.travel_to(Vector3(0,0,2.52),0.,-.17)
	h.cam.make_current()
	h.preview_duel(id,false)
	await create_timer(.76).timeout
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	h.lock_offer(true)
	h.reset_host()
	await create_timer(.46).timeout
func deal(a,b):
	h.split_time=-1.
	h.war.leader=0
	h.war.reset_round()
	# Arrange the next two cards from the live deck, preserving the other 50.
	for j in 2:
		var code=[a,b][j]
		for pile in h.war.piles:
			var at=pile.find(code)
			if at>=0:
				pile[at]=h.war.piles[j][0]
				h.war.piles[j][0]=code
				break
	h.waiting=50.
	h.hand_flip()
	h.waiting=50.
func choose():
	if h.mode!="pour":h.choose_cup()
	await create_timer(.47).timeout
	print("CUPS ",h.mode," ",h.available()," ",h.doses," ",h.table_ids)
	await rec("alege",24)
	var choices=h.available()
	h.pour(choices[choices.size()/2])
	await rec("noroc",66)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	quick="--quick" in OS.get_cmdline_user_args()
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.get_node("Bolta/PLMStudios").hide()
	h.motion=0
	h.lens_gain=2.
	h.mute=true
	h.songs=false
	seed(875)
	h.breeze.cat.mind.rng.seed=121
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	h.gestures.scene_clock=100.
	await create_timer(.35).timeout
	print("HOST ",h.host.global_position," CAMERA ",h.cam.position," ",root.size)
	h.mode="walk"
	h.hud.hide()
	h.gesture(h.host,"lustru")
	opening(0.)
	await process_frame
	await process_frame
	await rec("pahar",60,func(u):opening(.54*u))
	h.gesture(h.host,"toarna")
	await rec("toarna",60,bar)
	h.hud.show()
	h.view_angle=62.
	await seat(1)
	await rec("robi",48)
	await create_timer(2.42).timeout
	deal(Vector2i(6,0),Vector2i(6,1))
	await rec("sapte",24)
	h.deal_next()
	h.waiting=50.
	await rec("pereche",12)
	print("VALID ",h.valid)
	h.strike()
	await rec("palma",36)
	await create_timer(.48).timeout
	await choose()
	await create_timer(1.7).timeout
	h.finish_sparring(false)
	await create_timer(.5).timeout
	h.travel_to(Vector3(-3.798,0,-.8),0.,-.36)
	await create_timer(.42).timeout
	h.visit("Bere")
	h.hud.hide()
	await rec("bere",54)
	await create_timer(.64).timeout
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	await create_timer(.28).timeout
	h.drink_sin("Țuică",h.leave,false,"shot")
	h.hud.hide()
	await rec("tuica",54)
	await create_timer(.75).timeout
	h.sober_up()
	h.hud.show()
	await seat(4)
	await rec("purcar",48)
	await create_timer(2.36).timeout
	h.me=32
	h.rival=58
	h.data.aromas[3]=56.
	h.data.aromas[9]=43.
	h.refresh_meter()
	deal(Vector2i(9,2),Vector2i(9,0))
	await rec("dublu",24)
	h.deal_next()
	h.waiting=50.
	await rec("pereche",12)
	print("VALID ",h.valid)
	h.finish_slap(false)
	await rec("lovitura",48)
	await create_timer(1.15).timeout
	h.me=55
	h.data.aromas[8]=94.
	h.data.aromas[0]=62.
	h.data.aromas[3]=32.
	h.refresh_meter()
	await choose()
	await create_timer(1.56).timeout
	h.finish_sparring(false)
	await create_timer(.57).timeout
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	await create_timer(.38).timeout
	h.mode="walk"
	h.hud.show()
	h.player_badge.hide()
	h.meter.hide()
	h.hud.get_node("Centru").hide()
	h.gestures.scene_clock=100.
	h.data.alcohol=61
	h.data.aromas[8]=96.
	h.data.aromas[2]=63.
	h.data.aromas[5]=85.
	h.rolls=1.48
	h.gesture(h.host,"carpa")
	opening(1.)
	await process_frame
	await process_frame
	await rec("aurora",60,func(u):
		opening(1.-u)
		h.prompt.hide()
		h.data.alcohol=roundi(61.*(1.-smoothstep(.18,.79,u)))
		h.data.aromas[8]=96.*(1.-smoothstep(.24,.87,u))
		h.data.aromas[2]=63.*(1.-smoothstep(.23,.89,u))
		h.data.aromas[5]=85.*(1.-smoothstep(.3,.85,u))
		h.rolls=1.48*(1.-smoothstep(.28,.92,u))
	)
	h.sober_up()
	h.view_angle=64.
	h.travel_to(Vector3(-2.87,0,2.25),0.,-.19)
	h.hud.hide()
	await create_timer(.62).timeout
	h.gestures.clink()
	await rec("prieteni",60,func(u):h.view_angle=64.-11.*u)
	h.view_angle=67.
	h.travel_to(Vector3(-4.96,0,-.52),.36,-.87)
	h.breeze.cat.position=h.breeze.cat.HEARTH
	h.breeze.cat.rest()
	h.breeze.cat.settle=.5
	h.hud.show()
	h.view_angle=54.
	await create_timer(.24).timeout
	print("PET ",h.target)
	h.use()
	await rec("mita",78)
	await create_timer(1.41).timeout
	h.hud.show()
	h.view_angle=67.
	h.travel_to(h.upper.SAH+Vector3(0,0,-2.14),PI,-.21)
	var c=h.upper.chess
	c.start(2,0,true)
	await create_timer(.82).timeout
	c.yours=2
	c.drink(1)
	await rec("sah",54)
	c.close()
	await create_timer(.85).timeout
	h.sober_up()
	h.rolls=0.
	h.travel_to(Vector3(.32,0,3.22),0.,-.1)
	h.hud.hide()
	h.mode="ritual"
	await create_timer(.28).timeout
	await rec("han",90,func(u):
		h.cam.position=Vector3(1.55,1.85,3.5).lerp(Vector3(-.48,1.29,1.85),u)
		h.cam.look_at(Vector3(-.04,1.08,-.28))
		h.cam.fov=65.-12.*u
	)
	h.hud.show()
	await seat(1)
	await create_timer(4.05).timeout
	h.mode="resolution"
	h.cards.hide()
	h.table_fx.cast_tarot(15,Vector2(165,266),Vector2(640,518),false)
	await rec("tarot",42)
	h.table_fx.cast_tarot(4,Vector2(640,265),Vector2(640,474),true)
	await rec("contra",42)
	h.table_fx.burst("Scut de 3 puncte",1)
	await rec("scut",36)
	h.finish_sparring(false)
	await create_timer(.47).timeout
	h.view_angle=42.
	var p=Vector3(1.32,0,.29)
	var d=(h.TARGETS["Zar1"][0]-p-Vector3.UP*1.57).normalized()
	h.travel_to(p,atan2(-d.x,-d.z),asin(d.y))
	await create_timer(.35).timeout
	print("ROLL ",h.target)
	h.use()
	h.hud.hide()
	await rec("zaruri",54)
	h.hud.show()
	h.view_angle=66.
	await seat(4)
	await create_timer(4.06).timeout
	h.me=64
	h.rival=76
	h.refresh_meter()
	h.data.aromas[6]=86.
	h.data.aromas[11]=48.
	h.data.aromas[9]=51.
	await create_timer(.48).timeout
	deal(Vector2i(3,3),Vector2i(5,1))
	await rec("absint",24)
	h.deal_next()
	h.waiting=50.
	await rec("oglinzi",24)
	h.data.aromas.fill(0.)
	h.data.aromas[1]=80.
	h.data.aromas[10]=80.
	h.data.aromas[0]=38.
	h.war.piles[0][0]=Vector2i(5,3)
	h.deal_next()
	h.waiting=50.
	await rec("gheata",16)
	h.strike()
	await rec("final",32)
	print("DONE ",frame)
	h.queue_free()
	await process_frame
	await create_timer(.31).timeout
	quit()
