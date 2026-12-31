extends SceneTree
# Fixed-step exercise of the real road/vehicle controller. Full input test lives separately.
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
var s
var rnd=RandomNumberGenerator.new()
func go():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	s=game.sprint
	game.finish_intro()
	s.drive()
	game.data.hard=OS.get_cmdline_user_args().has("hard")
	for fps in [24,60]:
		for mode in ["stop","straight","precise","steer","keyboard","late","pause1","pause2","pause3"]:
			var n=1 if mode in ["stop","straight","precise"] else 40
			var ok=0
			var times=[]
			var gaps=[]
			var progress=[]
			var fence=[]
			for i in n:
				rnd.seed=9562+i*73
				var sample=simulate(mode,1./fps)
				if sample[0]:ok+=1
				times.append(sample[1])
				gaps.append(sample[2])
				progress.append(sample[3])
				fence.append(sample[4])
			print("RESULT ",fps," ",mode," ",ok,"/",n," t=",avg(times)," gap=",avg(gaps)," progress=",avg(progress)," fence=",avg(fence))
	game.queue_free()
	await create_timer(.21).timeout
	quit()
func avg(numbers):
	return snapped(numbers.reduce(func(a,b):return a+b,0.)/numbers.size(),.01)
func simulate(mode,dt):
	s.state="run"
	s.z=14.
	s.x=s.center(s.z)
	s.chasing=s.distance_at(s.z)-12.8
	s.gap=12.8
	s.drive_time=0.
	s.steps=0.
	s.scrape=0.
	s.pace=0.
	s.face=0.
	var tick=0.
	var angle=0.
	var t=0.
	var late=mode=="late"
	var precise=mode=="precise"
	var start=0. if precise else rnd.randf_range(.33,.86)
	var stop=16.5
	var lapse=0. if not mode.begins_with("pause") else float(mode.right(1))
	var ahead=rnd.randf_range(3.9,6.1)
	var fence=0.
	var vector=Vector2.ZERO
	while s.state=="run" and t<45.:
		if tick<=0.:
			tick=dt if precise else rnd.randf_range(.43,.64) if late else rnd.randf_range(.18,.32)
			var dx=s.center(s.z+ahead)-s.x
			angle=atan(dx/ahead)+(0. if precise else rnd.randfn(0.,.201 if late else .09))
			vector=Vector2(signf(dx) if mode=="keyboard" and absf(dx)>1.9 else 0.,1.)
		if mode not in ["keyboard","straight","stop"]:
			s.face=move_toward(s.face,angle,(1.72 if late else 3.27)*dt)
		if absf(s.x-s.center(s.z))>3.64:fence+=dt
		s.step(dt,Vector2.ZERO if t<start or mode=="stop" or (t>=stop and t<stop+lapse) else vector)
		t+=dt
		tick-=dt
	return [s.state=="bottle",t,s.gap,s.z,fence]
