extends SceneTree
# godot --headless --path . --script res://Atelier/Seri/caiac.gd
var errors=0
var h
var captures=OS.get_environment("PALMUTA_RIVER_SHOTS")
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL: ",msg)

func snap(tag):
	if captures=="" or DisplayServer.get_name()=="headless":return
	h.bar.queue_redraw()
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(captures.path_join(tag+".jpg"),.95)

func press(key):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=key
	e.keycode=key
	h._unhandled_input(e)

func hold(key,down):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.keycode=key
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func course(game,watch):
	var w=game.bar.world
	if not w:
		check(false,"race missing")
		return
	check(w.state=="stand" and w.hulls.size()==6,"six boats")
	if watch:await snap("stand")
	press(KEY_E)
	check(w.state=="count","register")
	for i in 91:w.tick(1./30.)
	check(w.state=="race","start signal")
	if watch:await snap("start")
	w.pause()
	var before=w.distance
	w.tick(.05)
	check(w.distance==before,"pause")
	w.pause()
	var shot=false
	var stuck=false
	var bypass=-1.
	var side=0.
	var fell=false
	var swung=false
	var splash=false
	var frames=0
	while w.state!="result" and frames<2100:
		frames+=1
		if w.state=="incident":
			w.tick(1./30.)
			if watch and not swung and w.timer>=1.94:
				swung=true
				await snap("strike")
			if watch and not splash and w.timer>2.92:
				splash=true
				await snap("splash")
			if watch and not fell and w.timer>2.42:
				fell=true
				await snap("incident")
		else:
			if watch and not shot and w.distance>=47.:
				shot=true
				await snap("river")
			var target_x=4. if w.distance<68. else (-.85 if w.distance<103. else 4.7)
			if w.distance<34.:target_x=0.
			if watch and w.blocked:
				if not stuck:
					stuck=true
					var stop=w.distance
					for i in 15:w.race_step(1./30.,0.)
					check(w.distance==stop and w.bumps==1,"obstacle stops an idle boat")
					await snap("stuck")
				bypass=w.blocked.d+2.
				var direction=1. if w.blocked.x<0. else -1.
				side=w.blocked.x+direction*(w.blocked.radius+.53)
			if w.distance<bypass:target_x=side
			if not watch:
				var clear_path=[-3.,-.67,-2.16,.65,2.1,0.,2.65,.43,-.65,2.,-.3,2.,1.,-.7]
				for j in w.ROWS.size():
					if w.distance<w.ROWS[j][0]+2.:
						target_x=clear_path[j]
						break
			w.race_step(1./30.,clampf((target_x-w.lateral)*1.5,-1.,1.))
			w.sway_boats()
	check(w.completed and w.paddle_hit and w.water_hit and w.mishap,"story and finish")
	if watch:check(stuck and w.bumps>0 and w.result>1,"steer and collide")
	else:check(w.bumps==0 and w.result==1,"clean winning line")
	print("FINISH ",w.race_time,"s; hits=",w.bumps," place=",w.result)
	for i in 47:w.tick(.033)
	check(game.data.caiac==watch,"saved at the finish in campaign only")
	if watch:await snap("result")
	press(KEY_ENTER)
	check(w.finished,"leave")
	game.bar.wake()
	await process_frame

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process(false)
	h.set_physics_process(false)
	h.bar.set_process(false)
	h.skip_sound=true
	h.mute=true
	check(not h.save_enabled,"test save disabled")
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.data.vow=1
	h.sync_oath()
	h.sync_prison()
	check(not h.captive.visible and h.cast_art[7]==h.mocan_living,"before accident")
	h.meet("Zavor")
	check(h.choices.size()==1 and not h.chatting,"no prisoner behind door")
	h.travel_to(Vector3.ZERO,0.,0.)
	var r=h.sprint
	press(KEY_F7)
	press(KEY_TAB)
	await snap("dreams")
	press(KEY_4)
	check(h.mode=="fuga" and r.trial,"F7 village rehearsal")
	r.tick(2.5)
	r.z=r.SPLIT
	r.x=r.center(r.z)+1.
	r.jump_fence()
	check(r.state=="vault" and r.vault_z==r.SPLIT,"forest vault")
	r.tick(1.1)
	check(h.bar.dream_id==h.bar.FOREST,"forest retained")
	await process_frame
	await process_frame
	h.bar.wake()
	await process_frame
	var saved=h.data.duplicate(true)
	press(KEY_5)
	await process_frame
	await process_frame
	check(h.bar.dream_id==h.bar.RIVER and h.bar.preview,"F7 preview")
	await course(h,false)
	check(h.mode=="vise" and h.data==saved,"preview cannot change campaign")
	press(KEY_ESCAPE)
	h.river_return()
	await process_frame
	await process_frame
	press(KEY_ESCAPE)
	h.bar._process(.03)
	check(not h.bar.world and not h.data.caiac and h.locked_inside(),"decline")
	await process_frame
	# Simulate taking the shortcut after Ian's bottle closes the chase.
	h.data.unlocked.append(20)
	h.at_window("GeamHan")
	h.select(0)
	await process_frame
	await process_frame
	press(KEY_E)
	for i in 92:h.bar._process(1./30.)
	hold(KEY_D,true)
	for i in 10:h.bar._process(1./30.)
	hold(KEY_D,false)
	check(h.bar.world.lateral>1.,"steer right with D")
	hold(KEY_LEFT,true)
	for i in 23:h.bar._process(1./30.)
	hold(KEY_LEFT,false)
	check(h.bar.world.lateral<0.,"steer left with arrow")
	press(KEY_ESCAPE)
	press(KEY_ENTER)
	h.bar._process(.03)
	check(not h.bar.world and not h.data.caiac,"quit before the accident")
	h.data.unlocked.erase(20)
	await process_frame
	h.bar._process(1.2) # Finish the blink after the previous test run.
	h.at_window("Salt1")
	h.run_start()
	r.tick(.9)
	r.tick(2.5)
	# Follow the bend from the window and bypass the first opening on foot.
	for j in 290:
		if r.z>=r.RIVER_SPLIT-4.2 or r.state!="run":break
		var goal=r.center(r.z+1.)+smoothstep(r.SPLIT+1.,r.RIVER_SPLIT-8.,r.z)*1.2
		r.face=atan2(goal-r.x,1.)
		r.step(1./30.,Vector2(0,1))
	r.face=.84
	r.tick(.01)
	await snap("fence")
	check(r.at_fence(),"second ribbons")
	press(KEY_SPACE)
	r.tick(1.1)
	check(h.bar.dream_id==h.bar.RIVER and not h.bar.preview,"campaign vault")
	# Only ever write to the test profile, never a numbered campaign slot.
	h.profile="user://caiac_test_%d.cfg"%Time.get_ticks_usec()
	h.save_enabled=true
	await course(h,true)
	var cfg=ConfigFile.new()
	check(cfg.load(h.profile)==OK and cfg.get_value("han","caiac",false),"campaign finish is on disk")
	check(h.data.caiac and h.captive.visible and h.cast_art[7]==h.mocan_marked,"aftermath")
	check(h.data.vow==0 and h.data.bronze and 20 not in h.data.unlocked and not h.data.mocan and not h.data.somes and not h.can_key(),"no other unlocks")
	check(not h.Route.available(h.data,5,5) and not h.Route.available(h.data,5,7),"duels locked")
	h.focus_world()
	check(h.target=="Zavor","arrive facing the cell")
	h.bar._process(1.2)
	await snap("prison")
	press(KEY_E)
	check(h.choices.size()>=3 and h.buttons[0].disabled,"prisoner can talk but not leave")
	h.select(1)
	await snap("confession")
	h.visit("Mocan")
	check(h.choices.size()==2,"Mocan has memories but no early challenge")
	h.river_memory()
	h.data.day=5
	h.data.chess=[0]
	h.data.mocan=true
	h.data.somes=true
	h.data.keys=["Purcar_invins","Martor"]
	check(h.can_key() and not h.Route.available(h.data,5,5),"requires release")
	h.data.keys.append("Petruț_liber")
	h.sync_prison()
	check(h.freed() and h.Route.available(h.data,5,5),"original challenge unlock")
	h.data.caiac=false
	check(not h.freed() and not h.Route.available(h.data,5,5),"race required")
	h.data.caiac=true
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	h.sync_prison()
	check(h.data.caiac and h.freed() and h.cast_art[7]==h.mocan_marked,"reload")
	cfg.load(h.profile)
	cfg.erase_section_key("han","caiac")
	cfg.save(h.profile)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.freed() and h.data.caiac,"pre-race slot keeps its legitimate release")
	cfg.set_value("han","keys",["Purcar_invins","Martor"])
	cfg.save(h.profile)
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(not h.data.caiac and h.can_key() and not h.freed(),"legacy key alone does not skip race")
	h.save_enabled=false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.profile))
	h.data=h.NEW.duplicate(true)
	h.sync_prison()
	check(not h.captive.visible and h.cast_art[7]==h.mocan_living,"new slot starts clean")
	print("CAIAC ERRORS ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.65).timeout
	quit(int(errors>0))
