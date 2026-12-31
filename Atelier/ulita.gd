extends SceneTree
# Automated scene capture. Input is local to this test. Never write a player's save.
var h
var r
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func key(code,on):
	var e=InputEventKey.new()
	e.physical_keycode=code
	e.keycode=code
	e.pressed=on
	Input.parse_input_event(e)
func frame(sec):
	await create_timer(sec).timeout
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.data.shots=3
	h.data.vow=6
	h.data.seen=true
	h.sync_oath()
	h.finish_intro()
	r=h.sprint
	await frame(.79)
	print(h.target)
	key(KEY_E,true)
	await frame(.15)
	key(KEY_E,false)
	await frame(1.33)
	h.select(0)
	await frame(1.34)
	if r.state!="back":
		print("FAIL start ",r.state)
		quit(1)
		return
	key(KEY_W,true)
	var count=0
	while r.state in ["back","run"] and count<2700:
		if r.state=="run":
			var desired=atan((r.center(r.z+2.17)-r.x)/2.17)
			r.turn(Vector2(clampf(r.face-desired,-.111,.111)/.00232,0))
			if r.z>58. and r.z<63.5:
				if not Input.is_physical_key_pressed(KEY_C):key(KEY_C,true)
			elif Input.is_physical_key_pressed(KEY_C):key(KEY_C,false)
		count+=1
		await process_frame
	key(KEY_W,false)
	print("RUN ",r.state," ",r.z," ",r.x," ",count)
	if r.state!="bottle":
		quit(2)
		return
	await frame(2.84)
	key(KEY_E,true)
	await frame(.12)
	key(KEY_E,false)
	await frame(6.39)
	print("BACK ",h.mode," ",h.data.vow," ",h.data.drink)
	var ok=h.mode=="walk" and h.data.drink==20
	h.queue_free()
	await frame(.38)
	quit(0 if ok else 3)
