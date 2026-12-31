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
	h.menu.get_node("Rapid").pressed.emit()
	await create_timer(.8).timeout
	check(not h.tv.visible,"televizor prea devreme")
	h.begin(false)
	await create_timer(.78).timeout
	h.result(true)
	await create_timer(4.1).timeout
	h.select(0)
	await create_timer(.92).timeout
	h.travel_to(Vector3(0,0,-1),0,-.18)
	await snap("tv-bar",.72)
	print("CHECK ",h.target," ",h.player.position, " ",h.tv.video.stream_position)
	check(h.target=="Televizor" and h.tv.visible and h.tv.guest==h.actor,"la bar")
	key(KEY_E)
	await snap("tv-tub",.83)
	check(h.mode=="tv","zoom")
	key(KEY_SPACE)
	await process_frame
	await process_frame
	var t=h.tv.video.stream_position
	await create_timer(.28).timeout
	check(t>0. and absf(h.tv.video.stream_position-t)<.1,"pauza")
	key(KEY_E)
	await snap("tv-marire")
	key(KEY_SPACE)
	key(KEY_R)
	await create_timer(.24).timeout
	check(h.tv.fit.visible and h.tv.video.stream_position<t,"restart")
	for i in 3:
		key(KEY_RIGHT)
		await snap("tv-canal"+str(i+1),.43)
		check(h.tv.channel==(i+1)%3 and h.tv.video.stream_position>0 and h.tv.frame.texture==h.tv.video.get_video_texture(),"channel")
	key(KEY_LEFT)
	for i in 14:
		await create_timer(.95).timeout
		print("CHECK time ",h.tv.channel," ",h.tv.video.stream_position)
		if h.tv.channel==0:break
	check(h.tv.channel==0 and h.tv.video.is_playing(),"autoplay")
	key(KEY_ESCAPE)
	await process_frame
	check(h.mode=="walk" and not h.tv.fit.visible,"exit")
	h.data.rest=false
	h.seat_guests(1)
	await process_frame
	await process_frame
	check(h.tv.guest==h.get_node("Oaspeti/Ion") and h.actor.position.z>-.9,"day 2")
	h.travel_to(Vector3(-.72,0,-1),0,-.06)
	await snap("tv-matei")
	check(h.target=="Caseta","matei target")
	key(KEY_E)
	await snap("tv-discutie",.9)
	check(h.person=="Caseta" and h.mode=="dialog" and h.chatting,"discussion")
	for j in 3:key(KEY_SPACE)
	await process_frame
	check(not h.chatting and h.choices.any(func(o):return o[0]==h.Letter.EVENTS[2][0]),"Matei at the bar knows about the letter")
	print("CHECK tv errors ",err)
	h.queue_free()
	await process_frame
	await process_frame
	OS.delay_msec(350)
	quit(err)
