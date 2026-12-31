extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		errors+=1
		printerr("FAIL ",n)
	else:print("OK ",n)
func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=k
	e.keycode=k
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func snap(tag,seconds=.6):
	await create_timer(seconds).timeout
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.motion=0
	h.travel_to(Vector3(-3.798,0,-.8),0.,-.36)
	await snap("LaBere")
	h.visit("Bere")
	await snap("Halba",.74)
	var mug=h.cam.get_node_or_null("Halba")
	check(mug!=null and mug.level==1. and h.data.totals.beers==1 and h.data.alcohol==6,"beer mug")
	await create_timer(.62).timeout
	check(mug.level<.8,"beer drains")
	await create_timer(1.).timeout
	check(h.mode=="walk" and not h.needs_bathroom() and not is_instance_valid(mug),"500 ml below threshold")
	h.drink_sin("Țuică",h.leave,false,"shot")
	await snap("Tuica",.7)
	check(h.cam.has_node("Shot"),"daily shot")
	await create_timer(1.7).timeout
	h.details.consume("Apa")
	await create_timer(2.4).timeout
	check(h.needs_bathroom() and h.History.volume(h.data.totals)==750,"beer and water reach 750")
	h.data.alcohol=22
	h.door("Baie",true,true)
	h.travel_to(Vector3(-13.1,-3.14,.78),-.25,-.68)
	await snap("Toaleta")
	print("TARGET ",h.target," eye ",h.cam.global_position)
	check(h.target=="Toaleta","WC target")
	press(KEY_E)
	await create_timer(1.8).timeout
	check(h.mode=="walk" and not h.needs_bathroom() and h.data.alcohol==22 and h.data.relief_ml==750,"WC relief only")
	h.data.day=4
	check(not h.bed_ready(),"postgame nap locked")
	h.data.day=h.ORDER.size()
	h.data.aromas[2]=82.
	h.data.shot_heat=15
	h.data.shots=1
	h.rolls=0.
	h.go_to_bed()
	await snap("PatDupaBora")
	print("TARGET ",h.target)
	check(h.target=="Pat1","nap target")
	press(KEY_E)
	await snap("Atipesc")
	check(h.mode=="dialog" and h.person=="Pat1","nap menu")
	h.select(0)
	await create_timer(2.45).timeout
	check(h.mode=="walk" and h.data.alcohol==11 and h.data.shot_heat==7 and h.data.shots==1 and h.data.day==5 and h.data.aromas[2]==41.,"nap halves drinks, preserves day and quest")
	h.travel_to(h.upper.SAH+Vector3(0,0,-2.14),PI,-.21)
	var c=h.upper.chess
	h.sober_up()
	h.rolls=0.
	c.start(2,0,true)
	await snap("SahPahare",.7)
	var b=c.board
	if c.visual_picker:
		var correct_picker=true
		c.clicking=true
		for rank in 8:
			for file in 8:
				var k=rank*16+file
				c.clicked_at=h.cam.unproject_position(b.to_global(b.pos(k)))
				await RenderingServer.frame_post_draw
				if c.sample_cell()!=k:
					print("Cell ",k," got ",c.sample_cell()," pixel ",c.probe.get_texture().get_image().get_pixel(0,0))
					correct_picker=false
		c.clicking=false
		check(correct_picker,"GPU cursor resolves all 64 board squares")
	var from=h.cam.unproject_position(b.to_global(b.pos(20)))
	c.handle(true,false,0,from)
	check(c.chosen==20,"click selects e2")
	c.handle(true,false,0,from)
	h.data.alcohol=78
	h.data.aromas.fill(95.)
	await snap("SahBalans",1.3)
	check(c.drinks.size()==2 and c.drinks[1].visible,"two 3D glasses")
	var first=h.cam.global_transform
	var correct=true
	var fits=true
	for i in 60:
		await process_frame
		for rank in 8:
			for file in 8:
				var k=rank*16+file
				var pt=h.cam.unproject_position(b.to_global(b.pos(k)))
				correct=correct and b.point(h.cam,pt)==k
				fits=fits and pt.y<700 and pt.x>250 and pt.x<1030
	check(correct and fits and not first.is_equal_approx(h.cam.global_transform),"64 squares after 60 frames of sway")
	if c.visual_picker:
		var picked=false
		for i in 45:
			var at=Vector2(490+34*(i%9),460+21*floori(i/9.))
			var original=b.point(h.cam,at)
			c.handle(true,false,0,at)
			await RenderingServer.frame_post_draw
			var cell=c.sample_cell()
			if cell>=0 and cell<24 and original!=cell and c.chosen==cell:
				picked=true
				break
		check(picked,"distorted click selects the highlighted piece, not the unwarped square")
	h.data.aromas.fill(0.)
	h.data.alcohol=0
	c.yours=5
	await snap("SahAlegere",1.7)
	c.drink(1)
	await snap("SahNoroc",.48)
	check(c.drinks[1].global_position.distance_to(h.cam.global_position)<.38 and h.data.totals.shots==1,"player glass raised")
	c.drink(-1)
	await snap("SahRazvan",.57)
	check(c.drinks[-1].global_position.y>b.global_position.y+.35,"opponent glass raised")
	await create_timer(1.5).timeout
	check(c.drinks[-1].level==1. and c.drinks[1].level==1.,"glasses replenished")
	h.motion=2
	await process_frame
	await process_frame
	first=h.cam.global_transform
	await create_timer(.51).timeout
	check(first.is_equal_approx(h.cam.global_transform),"motion disabled")
	c.close()
	await create_timer(.75).timeout
	check(not c.drinks[1].visible and h.mode=="walk","chess closed")
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	print("CHECK errors ",errors)
	quit(errors)
