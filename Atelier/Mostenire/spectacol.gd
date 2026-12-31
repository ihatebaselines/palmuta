extends SceneTree
var checks=0
var failures=0
func check(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL ",msg)
		failures+=1
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func photo(label):
	if DisplayServer.get_name()=="headless":return
	for j in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Fx-"+label+".png"))
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.motion=0
	h.velvet.preferences.merge(h.velvet.PRESETS[2],true)
	h.velvet.apply_options()
	h.set_physics_process(false)
	h.set_process(false)
	h.mode="walk"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var cat=h.breeze.cat
	var ob=h.leisure.objects
	h.player.position=Vector3(1.,.01,-.4)
	cat.set_process(false)
	cat.position=cat.HEARTH
	cat.rest()
	h.cam.position=cat.position+Vector3(.51,.43,.8)
	h.cam.look_at(cat.position+Vector3(0,.15,0))
	cat.depart(h.player.position,false)
	cat._process(.8)
	check(cat.poses.stretch>.9,"stretch")
	h.hud.hide()
	for j in 12:await process_frame
	await photo("stretch")
	cat._process(1.37)
	check(cat.poses.wash>.9,"wash")
	await photo("wash")
	cat.depart(h.player.position,true)
	cat._process(.25)
	check(cat.poses.arch>.9,"arch")
	await photo("arch")
	cat.rest()
	h.t=60.
	ob.show()
	cat.depart(h.player.position,false)
	check(cat.mischief.going,"walking to table")
	cat._process(3.21)
	cat._process(50.)
	check(cat.mischief.air>=0.,"started jump")
	cat.social.call_to_table()
	check(not cat.social.start_path(9,"") and cat.mischief.air>=0. and not cat.social.leading,"finish jump before answering call")
	h.cam.position=Vector3(1.78,1.22,1.25)
	h.cam.look_at(Vector3(2.68,.88,.36))
	cat._process(1.41)
	await photo("paw")
	cat._process(.05)
	check(not ob.dice[0].freeze and ob.displaced.has(ob.dice[0]),"paw action")
	for i in 58:await physics_frame
	check(ob.dice[0].position.y<.46,"die fell to floor")
	cat._process(1.04)
	check(cat.mischief.air<0 and cat.position.y<.04,"back on floor")
	ob.reset()
	check(ob.displaced.is_empty(),"toys reset")
	cat.mischief.next=0.
	cat.position=cat.HEARTH
	cat.rest()
	cat.depart(h.player.position,false)
	cat._process(3.21)
	cat._process(50.)
	cat._process(1.48)
	var coin=ob.coins.BanDreapta
	check(coin in ob.displaced,"coin tapped")
	for i in 50:await physics_frame
	check(coin.position.y<.4,"coin fell to floor")
	cat._process(1.1)
	ob.reset()
	var trace=preload("res://Han/roua.gd")
	trace.trace(h,Vector3(0,.764,0),.044,"Umezeala")
	await process_frame
	trace.trace(h,Vector3(0,.764,0),.044,"Umezeala")
	await process_frame
	check(h.get_node("Umezeala").visible,"damp surface")
	h.hud.show()
	h.data.unlocked=range(31)
	h.data.coins=350
	h.bar.open()
	h.bar.set_process(false)
	var unique={}
	for id in 31:
		var wav=load("res://Sunete/Sticle/%02d.wav"%id)
		check(wav!=null and wav.get_length()>.78,"sound "+str(id))
		h.bar.selection=[id]
		h.bar.moment=0.
		h.bar.paid=h.bar.cost()
		h.bar.pour_at_counter()
		var key=[]
		for stamp in [.4,.61,.8,1.12,1.38,1.48]:
			h.bar.moment=stamp
			h.bar.counter_tick()
			key.append(h.bar.bottle.transform)
		unique[hash(key)]=true
		check(h.bar.tossed and h.bar.wet,"pour "+str(id))
		check(h.bar.serving.counted>=h.bar.paid,"money "+str(id))
		await process_frame
	check(unique.size()==31,"unique pours")
	h.bar.selection=[0,24,29]
	var before=h.data.coins
	var bill=h.bar.cost()
	h.bar.serve()
	h.bar.serve()
	check(h.data.coins==before-bill,"charge once")
	h.bar.moment=.88
	h.bar.counter_tick()
	check(h.bar.serving.counted<=bill,"bill")
	h.bar.service.hide()
	h.bar.hide()
	var ids=range(31)
	var demo={"coins":184,"level":5,"unlocked":ids,"played":ids,"card_levels":{},"paths":{}}
	for id in ids:demo.card_levels[id]=3
	h.show_evolutions(0,demo)
	var e=h.evolutions
	e.set_process(false)
	var glyphs={}
	h.motion=0
	for j in 10:await process_frame
	for i in 31:
		e.display_card(i)
		for branch in [1,2]:
			var plate=e.active_print(i,branch)
			check(Rect2(Vector2.ZERO,plate.atlas.get_size()).encloses(plate.region),"crop "+str(i))
			e.choose(branch)
			if not e.stage.preview.active:e.preview()
			var b=e.stage.preview
			var a=b.effect.apparition
			check(a!=null,"missing "+str(i)+"/"+str(branch))
			if not a:continue
			var fingerprint=[]
			for phase in [.39,.87,1.31]:
				b.step(phase-b.elapsed)
				check(a.used>0 and a.used<=192,"count "+str(i))
				fingerprint.append(a.used)
				for k in mini(a.used,6):fingerprint.append(a.multimesh.get_instance_transform(k))
			glyphs[hash(fingerprint)]=true
			e.sheet.queue_redraw()
			if i in [6,24,30] and branch==1:await photo("magic"+str(i))
			await process_frame
			b.finish()
	print("DISTINCT ",glyphs.size()," glyphs / ",unique.size()," pours")
	if DisplayServer.get_name()!="headless":check(glyphs.size()==62,"unique signs")
	h.lighting.set_quality(0)
	e.display_card(0)
	e.choose(1)
	e.preview()
	check(not e.stage.preview.effect.apparition,"lightweight preset")
	e.dismiss()
	h.queue_free()
	for j in 14:await process_frame
	print("RESULT ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
