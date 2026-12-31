extends SceneTree
var h
func _init():call_deferred("go")
func bench(label):
	for j in 35:await process_frame
	var then=Time.get_ticks_usec()
	var samples=[]
	for j in 160:
		var step=Time.get_ticks_usec()
		await process_frame
		samples.append((Time.get_ticks_usec()-step)*.001)
	var dt=(Time.get_ticks_usec()-then)*.001
	samples.sort()
	print(label," median ms ",snappedf(samples[80],.01)," p95 ms ",snappedf(samples[152],.01)," mean FPS ",roundi(160000./dt)," draws ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	Engine.max_fps=0
	print("Resolution: ",root.size)
	await bench("book")
	h.travel_to(Vector3(0,0,2.52),0.,-.106)
	await bench("inn")
	h.quick_dizzy()
	await bench("F9 full")
	h.leave_test()
	h.bar.travel()
	h.bar.play_dream(2)
	var w=h.bar.world
	w.begin_search()
	w.safe=100.
	root.disable_3d=false
	await bench("C1 including hidden inn")
	root.disable_3d=true
	await bench("C1")
	w.state="arcade"
	w.arcade.begin(h,.62)
	await bench("arcade")
	h.bar.wake()
	await create_timer(.61).timeout
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit()
