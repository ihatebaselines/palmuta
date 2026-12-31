extends SceneTree
var h
var record=AudioEffectRecord.new()
func _init():call_deferred("go")
func snapshot(msg):
	var voices=[]
	for p in h.find_children("*","AudioStreamPlayer",true,false):
		if p.playing and not p.stream_paused and p.stream and p.bus in ["DinSala","MuzicaHan","MasaHan"]:
			voices.append(p.stream.resource_path.get_file()+" "+str(snappedf(p.volume_db,.1))+"dB @ "+str(snappedf(p.get_playback_position(),.01)))
	print(msg," ",h.mode," ",voices)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=false
	h.mute=false
	h.songs=true
	h.title_screen()
	await create_timer(.76).timeout
	snapshot("title")
	var idx=AudioServer.get_bus_index("MuzicaHan")
	AudioServer.add_bus_effect(idx,record)
	record.set_recording_active(true)
	h.bar.test_menu()
	await create_timer(.55).timeout
	snapshot("F7")
	h.bar.try_opponent(2)
	await create_timer(.81).timeout
	snapshot("offered")
	h.lock_offer(true)
	for dt in [.025,.12,.27,.54,.73,.8,1.3,1.1]:
		await create_timer(dt).timeout
		snapshot("play")
	record.set_recording_active(false)
	record.get_recording().save_to_wav("res://Atelier/Bolta/Masa.wav")
	AudioServer.remove_bus_effect(idx,AudioServer.get_bus_effect_count(idx)-1)
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit(0)
