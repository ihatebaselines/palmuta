extends SceneTree
var h
var err=0
func _init():call_deferred("go")
func snap(tag,seconds=.1):
	await create_timer(seconds).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Seri/"+tag+".jpg",.96)
	print("SNAP ",tag," ",h.mode)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=false
	h.songs=true
	h.mute=false
	var menu=h.velvet
	var music=h.get_node("Muzica")
	var tail=h.get_node("Ecou")
	menu.page("player")
	await create_timer(2.).timeout
	menu.toggle_shuffle()
	var seen={}
	for i in menu.TRACKS.size():
		check(menu.tracks not in seen,"repeated")
		seen[menu.tracks]=true
		check(music.stream and music.stream.get_length()>5.,"song "+str(menu.tracks))
		menu.change(1)
	await create_timer(1.94).timeout
	h.score("Scantei")
	await create_timer(2.07).timeout
	h.score("Rocada")
	check(tail.playing and music.playing and h.mix_left>0.,"both playing")
	await create_timer(.76).timeout
	print("crossfade ",tail.stream.resource_path," ",tail.volume_db,"   ",music.stream.resource_path,"  ",music.volume_db)
	check(tail.volume_db> -21. and music.volume_db> -21.,"halfway")
	menu.play_pause()
	var frozen=h.mix_left
	await create_timer(.38).timeout
	check(frozen==h.mix_left and tail.stream_paused and music.stream_paused,"pause")
	menu.play_pause()
	await create_timer(1.3).timeout
	check(not tail.playing and music.playing,"clean fade")
	menu.page("main")
	h.seat_guests(0)
	h.battle_music(0)
	var theme=music.stream
	h.battle_music(1)
	check(music.stream==theme and theme.resource_path.ends_with("Scantei.ogg"),"Matei stays")
	print("Shuffle ",seen.size())
	for p in h.find_children("*","AudioStreamPlayer",true,false):p.stop()
	print("CHECK errors ",err)
	h.queue_free()
	await process_frame
	await create_timer(.76).timeout
	OS.delay_msec(350)
	quit(err)
