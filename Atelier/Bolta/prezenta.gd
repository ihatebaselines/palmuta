extends SceneTree
func _init():call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.skip_sound=true
	var rpc=h.discord_presence
	print("bridge ",FileAccess.file_exists(rpc.bridge_path))
	assert(h.test_mode and not rpc.is_processing())
	rpc.set_process(true)
	var until=Time.get_ticks_msec()+7500
	while Time.get_ticks_msec()<until and not rpc.confirmed:await process_frame
	print("READY ",rpc.connected," activity ACK ",rpc.confirmed," nonce ",rpc.serial)
	var success=rpc.confirmed>0
	h.velvet.advance_option("Discord")
	await create_timer(.48).timeout
	print("opt out ",rpc.transport.is_empty())
	h.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit(0 if success else 1)
