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
	seed(1277)
	h.mute=false
	h.songs=true
	h.skip_sound=false
	await create_timer(2.4).timeout
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(1.7).timeout
	h.select(1)
	h.challenge_id=4
	h.layout_drinks()
	h.challenge_page()
	await create_timer(2.3).timeout
	click(h.table_fx.offer_choices[0].get_global_rect().get_center())
	await create_timer(4.7).timeout
	# Put a guaranteed sandwich at the front for this demonstration, keeping the deck intact.
	for info in [[0,0,6,1],[0,1,6,2],[1,0,0,0]]:
		for side in 2:
			var idx=h.war.piles[side].find(Vector2i(info[2],info[3]))
			if idx>=0:
				h.war.piles[side][idx]=h.war.piles[info[0]][info[1]]
				h.war.piles[info[0]][info[1]]=Vector2i(info[2],info[3])
				break
	key(KEY_F)
	await create_timer(1.12).timeout
	key(KEY_F)
	await create_timer(.48).timeout
	check(h.valid and h.war.due==1,"sandwich")
	key(KEY_SPACE)
	await create_timer(2.41).timeout
	await h.leave()
	h.travel_to(h.upper.SAH+Vector3(0,0,-2.14),PI,-.21)
	await create_timer(1.7).timeout
	key(KEY_E)
	for i in 2:
		await create_timer(1.69).timeout
		key(KEY_SPACE)
	await create_timer(1.7).timeout
	h.select(0)
	var c=h.upper.chess
	var b=h.upper.board
	await create_timer(1.68).timeout
	check(h.mode=="sah","chess")
	for square in [20,52]:
		click(h.cam.unproject_position(b.to_global(b.pos(square))))
		await create_timer(.71).timeout
	while c.job or b.busy:await process_frame
	await create_timer(1.26).timeout
	check(c.yours==1 and c.glasses==1,"two shots")
	key(KEY_ESCAPE)
	await create_timer(.7).timeout
	h.travel_to(Vector3(-11,-3.2,13.8),PI,-.1)
	await create_timer(1.5).timeout
	h.visit("Taraf")
	await create_timer(1.64).timeout
	h.select(3)
	await create_timer(1.).timeout
	h.select(1)
	await create_timer(1.1).timeout
	h.journey()
	h.select(3)
	h.select(1)
	await create_timer(2.24).timeout
	for i in [1,2,0]:
		h.select(i)
		await create_timer(1.64).timeout
		key(KEY_ESCAPE)
		await process_frame
	await create_timer(.42).timeout
	print("CHECK clip errors ",err)
	h.queue_free()
	await process_frame
	await process_frame
	quit(err)