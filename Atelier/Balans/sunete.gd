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
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame

	h.skip_sound=false
	h.mute=false
	check(h.sprint.music.bus=="MuzicaHan" and h.get_node("Fuga").bus=="MuzicaHan","chases")
	check(h.get_node("Murmur").bus=="VociHan" and h.sprint.wheel.bus=="EfecteHan","voice and effects")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index(h.get_node("Muzica").bus))=="MuzicaHan","mix")
	for i in 10:
		h.voice(i)
		var k=h.voice_takes.keys()[-1]
		var takes=h.voice_takes[k]
		check(takes.size()==5,"variants "+k)
		print("CHECK voice ",k," ",takes.map(func(v):return snappedf(v.get_length(),.01)))
		var previous=h.last_take[k]
		for q in 8:
			h.voice(i)
			check(h.last_take[k]!=previous,"repeat")
			previous=h.last_take[k]
		await process_frame
	var unique={}
	for i in h.DRINKS.size():
		h.tarot_fx(i)
		unique[h.ARCANA[i]]=true
		await process_frame
	check(unique.size()==h.DRINKS.size(),"tarot cues")
	for r in 13:
		for s in 4:
			h.paper(Vector2i(r,s))
			await process_frame
	print("CHECK audio ",err)
	for player in h.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await process_frame
	OS.delay_msec(350)
	h.queue_free()
	await create_timer(.8).timeout
	quit(err)