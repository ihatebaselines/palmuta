extends SceneTree

var h
var failures := 0

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		failures+=1

func photo(label,steps):
	for i in steps:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var filename="res://Atelier/Mostenire/Anim-"+str(label)+".png"
	check(root.get_texture().get_image().save_png(ProjectSettings.globalize_path(filename))==OK,"photo "+str(label))

func check_frame(id):
	var b=h.bottle_at(id)
	var bounds=b.mesh.get_aabb()
	var viewport=root.get_visible_rect().size
	for j in 8:
		var xy=h.cam.unproject_position(b.to_global(bounds.get_endpoint(j)))/viewport
		check(xy.x>.005 and xy.x<.56 and xy.y>.128 and xy.y<.872,"bounds "+str(id)+" "+str(xy))

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.save_enabled=false
	TranslationServer.set_locale("ro")
	h.data.unlocked=range(31)
	h.data.day=5
	h.data.slots=6
	h.person="Ancuta"
	h.seat_guests(0)
	h.motion=0
	h.lighting.set_quality(2)
	var right=InputEventMouseButton.new()
	right.button_index=MOUSE_BUTTON_RIGHT
	right.pressed=true
	h.mode="walk"
	for key in ["Bilet","BanJoc","BanStanga","BanDreapta","Zar1","Zar2"]:
		h.target=key
		h._input(right)
		check(h.mode=="inspect" and h.inspection and h.inspection.scale_at_one<18.,"picked "+key)
		if key=="Zar1":await photo("Inspectie",3)
		h._input(right)
		check(h.mode=="walk" and not h.inspection,"walk restored "+key)
	h.keys()
	h._input(right)
	check(h.inspection and h.mode=="inspect","key")
	await photo("Cheie",4)
	h._input(right)
	h.lighting.set_quality(0)
	h.catalogue(28)
	check(not h.exhibit.rig and not h.exhibit.slosh,"old rendering")
	var mouse=InputEventMouseButton.new()
	mouse.position=Vector2(220,310)
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.pressed=true
	check(h.exhibit.handle(mouse),"grab")
	var move=InputEventMouseMotion.new()
	move.relative=Vector2(180,81)
	h.exhibit.handle(move)
	mouse.button_index=MOUSE_BUTTON_WHEEL_UP
	h.exhibit.handle(mouse)
	check(h.exhibit.angles.x>1. and h.exhibit.zoom>1.,"zoom and inspect")
	h.hide_bottle()
	h.lighting.set_quality(2)
	for k in 23:
		h.catalogue(k)
		h.exhibit.update(.6)
		h.exhibit.update(.02)
		check(h.exhibit.player and h.exhibit.player.get_parent().get_node("Semn"+str(k)).visible,"3D emblem "+str(k))
		if k in [0,1,16]:await photo(k,8)
		h.hide_bottle()
	var seen=[]
	var pours=[]
	var models=load("res://Han/sticle_rare.gd")
	for id in range(23,31):
		h.catalogue(id)
		var b=h.bottle_at(id)
		var box=b.mesh.get_aabb()
		print("BOTTLE ",id," ",b.mesh.resource_name," ",box)
		check(b.visible and b.mesh not in seen,"distinct "+str(id))
		check(abs(box.position.y)<.001 and box.end.y>.30 and box.end.y<.35 and box.size.z>.1,"pivot and volume "+str(id))
		check(b.get_active_material(0).albedo_texture!=null,"artwork "+str(id))
		seen.append(b.mesh)
		var bar_model=models.build(id,true)
		var shape=bar_model.get_aabb()
		check(bar_model not in pours and bar_model!=b.mesh,"distinct pour "+str(id))
		check(shape.size.y<box.size.y-.003 and shape.size.y>.24,"open lip "+str(id))
		pours.append(bar_model)
		h.exhibit.update(1.05)
		await photo(id,10)
		h.hide_bottle()
		check(not b.visible,"hide "+str(id))
	h.dialog.hide()
	h.bar.travel()
	await create_timer(.61).timeout
	for id in [23,24,25,26,28,29,30,27]:
		h.catalogue(id)
		for j in 5:await process_frame
		check_frame(id)
	await photo("pivnita",12)
	h.hide_bottle()
	h.bar.open()
	await create_timer(.48).timeout
	h.bar.section=3
	h.exhibit.seen.erase(27)
	h.bar.pick(27)
	await photo("selectie",25)
	check(h.bar.sample_bottle and h.exhibit.rig,"bar plays on first pick")
	await create_timer(2.).timeout
	check(not h.bar.sample_bottle,"effect sheet restored")
	var shortcut=InputEventKey.new()
	shortcut.physical_keycode=KEY_I
	shortcut.pressed=true
	h._unhandled_input(shortcut)
	check(h.bar.sample_bottle and not h.bar.automatic,"bar shortcut")
	await photo("selectie-I",12)
	h.bar.serve()
	check(not h.bar.sample_bottle and h.exhibit.id<0,"bar no overlay")
	h.bar.dream_id=-1
	await photo("bar",23)
	check(h.bar.tossed and h.bar.wet,"spray and stopper")
	check(h.bar.bottle.mesh==pours[4],"served SpecialBora")
	await create_timer(2.2).timeout
	h.bar.open()
	h.lighting.set_quality(0)
	h.bar.pick(12)
	check(not h.bar.sample_bottle,"bar fast preset")
	h.bar.show_sample()
	check(h.bar.sample_bottle and not h.exhibit.rig,"bar fast inspection")
	h.bar.close_sample()
	h.lighting.set_quality(2)
	h.data.alcohol=h.data.night_cap-1
	h.bar.pick(0)
	h.bar.pick(30)
	h.bar.serve()
	h.bar.dream_id=-1
	await create_timer(1.86).timeout
	check(h.bar.spilled and h.bar.drink_index==2,"three bottles, accidental spill")
	await create_timer(.76).timeout
	h.bar.hide()
	h.preview_day(3,false)
	await create_timer(.62).timeout
	h.data.slots=6
	h.data.unlocked=range(23,31)
	h.data.drink=28
	seed(1541)
	h.challenge()
	h.challenge_id=0
	h.layout_drinks()
	h.challenge_page()
	await photo("masa",47)
	print("TABLE ",h.table_ids)
	for i in h.table_ids.size():
		var id=h.table_ids[i]
		check(h.samples[i].mesh==h.bottle_at(id).mesh,"table "+str(id))
	h.hand=[27,3,5]
	h.open_hand()
	await create_timer(.48).timeout
	h.inspect_card(0)
	h._input(right)
	check(h.inspection and h.mode=="inspect","card")
	await photo("InspectTarot",6)
	h._input(right)
	check(h.mode=="dialog" and h.reading.visible and h.hand==[27,3,5],"card restored")
	h.reading.hide()
	h.set_process(false)
	h.mode="slap"
	h.quick_cup=false
	h.cards.show()
	h.dialog.hide()
	h.table_fx.dismiss()
	h.game_view=true
	h.war.shuffle_all(h.deck_rng)
	h.split_time=.386
	h.motion=0
	h.lighting.set_quality(2)
	await photo("Pachet",5)
	var stage=h.table_fx.paper_stage
	h.split_time=.1
	h.lighting.set_quality(0)
	await process_frame
	await process_frame
	check(stage and stage.active=="","flat fallback")
	h.lighting.set_quality(2)
	h.split_time=.48
	await photo("Riffle",4)
	check(stage and stage.active=="deal" and stage.pile.multimesh.instance_count==52,"live 52")
	h.split_time=-1
	h.cards.hide()
	h.table_fx.cast_tarot(27,Vector2(320,270),Vector2(640,392),false,4)
	h.t+=.70
	await photo("Carte",5)
	check(stage and stage.active=="cast" and stage.elixir.visible,"tarot 3D")
	h.t+=.23
	await photo("Scrum",3)
	for j in 35:await process_frame
	check(stage and stage.active=="","sleep")
	for k in ["beer","gin","shot"]:
		var plain=h.Glass.new(k)
		h.cam.add_child(plain)
		plain.animate_liquid(false)
		await process_frame
		check(not plain.is_processing() and not plain.cubes,"performance glass")
		plain.queue_free()
		var glass=h.Glass.new(k)
		h.cam.add_child(glass)
		glass.position=Vector3(0,-.05,-.36)
		glass.animate_liquid(true)
		glass.fill(.65)
		await photo(k,6)
		check(glass.cubes.size()==(0 if k=="beer" else 3),"glass "+k)
		glass.queue_free()
	for i in 6:
		preload("res://Han/stropi.gd").burst(h.tray[i],Color.ORANGE,i==0)
	await photo("Stropi",4)
	h.mode="result"
	h.table_fx.discard_size=h.hand.size()
	for id in h.hand:h.table_fx.discard_art.append(load(h.R.art(id)))
	h.gestures.ending()
	h.t=h.gestures.finish_at+h.gestures.CONTACT[h.seats[0]]+.23
	await photo("Pierdere",4)
	h.queue_free()
	for i in 10:await process_frame
	print("STICLE failures ",failures)
	quit(failures)
