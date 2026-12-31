extends SceneTree
var h
var err=0
var render=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func snap(tag,dt=.35):
	await create_timer(dt).timeout
	if not render:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Balans/"+tag+".jpg",.96)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func key(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=code
		e.physical_keycode=code
		root.push_input(e,true)
func click(pt):
	for pressed in [true,false]:
		var e=InputEventMouseButton.new()
		e.pressed=pressed
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=pt
		root.push_input(e,true)
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(.8).timeout
	h.travel_to(h.upper.SAH+Vector3(0,0,-2.14),PI,-.21)
	await snap("sah-parter",.7)
	check(h.target=="Sah","Răzvan parter "+h.target)
	key(KEY_E)
	await snap("razvan",.86)
	check(h.person=="Sah" and h.theatre.visible,"sah")
	click(Vector2(563,273))
	check(h.verse==1,"click advance "+str(h.verse))
	key(KEY_SPACE)
	await snap("sah-optiuni")
	h.select(1)
	await snap("dificultate")
	h.select(2)
	await snap("tabla",.8)
	var c=h.upper.chess
	var b=h.upper.board
	check(h.mode=="sah","game")
	for square in [20,52]:
		var pt=h.cam.unproject_position(b.to_global(b.pos(square)))
		check(b.point(h.cam,pt)==square,"pick")
		click(pt)
		await process_frame
	await create_timer(1.).timeout
	while c.job or b.busy:await process_frame
	await snap("mutare")
	print("CHECK move ",c.past)
	check(c.past.size()==2 and c.yours==1 and c.glasses==1,"reply")
	check(h.upper.audience.playing and h.upper.audience.stream.resource_path.ends_with("Gambit.ogg"),"Gambit")
	key(KEY_ESCAPE)
	await create_timer(.64).timeout
	check(h.target=="Sah","access chess "+h.target)
	h.visit("Sah")
	h.select(0)
	await create_timer(.61).timeout
	check(c.tier==5 and c.glasses==0 and c.main_event,"master start")
	for i in 15:
		c.drink(1)
		if i==8:await snap("brownout",.34)
		if i==13:await snap("blackout",.37)
		c.drink()
		check(c.tier==5-(i+1)/3 and c.glasses==i+1,"glass %d"%i)
	check(c.glasses*9==135 and c.yours*9==135,"no cap")
	await snap("slabit",2.4)
	check(c.curtain==0.,"back")
	key(KEY_ESCAPE)
	await create_timer(.66).timeout
	h.journey()
	h.select(3)
	h.select(1)
	await snap("autor",.72)
	check(h.upper.audience.playing and h.upper.audience.stream.resource_path.ends_with("Vr.ogg"),"Vr")
	var q=h.upper.puzzles
	for k in 3:
		h.select(k)
		await snap("proba"+str(k),.5)
		check(h.mode=="file","mode")
		for pair in q.solution:
			for i in pair:
				click(q.center(i))
				await process_frame
		check(k in h.data.pages,"won "+str(k)+" "+q.text)
		await snap("pagina"+str(k),.2)
		key(KEY_ESCAPE)
		await process_frame
	check(h.base_resistance()==95,"gift")
	await snap("file")
	var saved_env=h.cam.environment
	h.select(4)
	await create_timer(.61).timeout
	check(h.mode=="film" and h.cutscene!=null and h.cutscene.index==9,"last leaf")
	check(h.upper.audience.playing and h.upper.audience.stream.resource_path.ends_with("Livada.ogg"),"birds")
	key(KEY_SPACE)
	await create_timer(.6).timeout
	check(h.mode=="dialog" and h.cam.environment==saved_env and 9 in h.data.ending,"saved orchard")
	h.select(0)
	await create_timer(.75).timeout
	check(h.target=="File","access book "+h.target)
	h.travel_to(Vector3(-11,-3.2,13.8),PI,-.1)
	await snap("taraf",1.)
	h.visit("Taraf")
	await snap("dedicatie",.79)
	var balance=h.data.coins
	h.select(3)
	await snap("dedicatie2",.33)
	check(h.choices.size()==6 and "Răzvan" in h.choices[0][0],"second page")
	h.select(0)
	await create_timer(.8).timeout
	check(h.data.coins==balance-5 and h.get_node("HanAudio").stream.resource_path.ends_with("/Gambit.ogg"),"requested track")
	print("CHECK side errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)