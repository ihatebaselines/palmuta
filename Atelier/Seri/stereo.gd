extends SceneTree
var h
var errors=0
var tap=AudioEffectCapture.new()
func _init():call_deferred("go")
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=false
	h.mute=false
	h.songs=true
	var b=h.bar
	b.test_menu()
	b.play_dream(b.FOREST)
	var w=b.world
	var bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"ProbaHoia")
	tap.buffer_length=2.
	AudioServer.add_bus_effect(bus,tap)
	for j in w.voices:j.bus="ProbaHoia"
	w.next_noise=9999.
	w.attack_delay=9999.
	w.wind.stop()
	for side in [-1,1]:
		var aim=w.cam.position+Vector3.RIGHT*2.7
		w.yaw=PI if side<0 else 0.
		w.view()
		await create_timer(.27).timeout
		tap.clear_buffer()
		w.noise(w.PAIR,aim,-3.)
		await create_timer(.98).timeout
		var amount=tap.get_frames_available()
		var energy=Vector2.ZERO
		for p in tap.get_buffer(amount):energy+=p*p
		print("Listener ",side," L/R ",energy," frames ",amount)
		check(energy.x>energy.y*1.35 if side<0 else energy.y>energy.x*1.35,"spatial signal")
		for voice in w.voices:voice.stop()
	var music=h.orchestra.rooms[h.orchestra.current]
	check(music.playing and music.stream.resource_path.ends_with("Urma.ogg"),"forest music")
	await create_timer(2.15).timeout
	var level=music.volume_linear
	w.steps+=4.
	await create_timer(1.17).timeout
	print("Footsteps ",w.phase," duck ",level," -> ",music.volume_linear)
	check(w.phase==1 and w.last_clip==w.PAIR and music.volume_linear<level*.75,"steps after halt")
	w.pause()
	await create_timer(.24).timeout
	check(music.stream_paused and w.voices[0].stream_paused,"silence on pause")
	w.pause()
	await create_timer(.18).timeout
	check(not music.stream_paused and not w.voices[0].stream_paused,"resume")
	await create_timer(3.21).timeout
	print("Restored ",music.volume_linear)
	check(music.volume_linear>level*.93,"restored music")
	b.wake()
	await create_timer(.12).timeout
	check(h.orchestra.room!="woods","music on exit")
	await create_timer(.26).timeout
	AudioServer.remove_bus(bus)
	print("STEREO errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit(errors)
