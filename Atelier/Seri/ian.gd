extends SceneTree
var h
var errors=0
var images
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func shot(n):
	await process_frame
	if images:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://Preview/Seri/"+n+".png")
func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		errors+=1
	else:print("OK ",msg)
func act(pos,k):
	h.travel_to(pos,0,0)
	h.cam.look_at(h.TARGETS[k][0])
	h.focus_world()
	check(h.target==k,k+" from "+str(pos)+" found "+h.target)
	h.visit(k)
func go():
	images=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.finish_intro()
	h.data.seen=true
	h.data.streak=2
	h.data.day=2
	h.seat_guests(2)
	h.data.coins=12
	h.money_before=12
	h.data.level=4
	act(Vector3(.709,0,-1.06),"Ancuta")
	await create_timer(.76).timeout
	h.select(2)
	await shot("Oferta")
	h.select(0)
	await create_timer(1.71).timeout
	await shot("NorocBora")
	await create_timer(3.43).timeout
	check(h.data.shots==1 and h.mode=="dialog","first shot")
	for i in 2:
		h.select(0)
		await create_timer(2.24).timeout
	check(h.data.shots==3 and h.data.coins==9 and h.mode=="dialog","price")
	await h.leave()
	act(Vector3(-9.24,-3.2,14.42),"CheieIan")
	check(h.data.bronze and not h.road_key.visible,"key")
	h.select(0)
	act(Vector3(4.5,3.6,-7.18),"Usa6")
	await create_timer(.87).timeout
	act(Vector3(4.5,3.6,-9.699),"Usa6")
	h.select(1)
	await create_timer(.35).timeout
	await shot("Zalog")
	h.select(0)
	await create_timer(.87).timeout
	check(h.data.vow==6 and not h.doors.Usa6 and not h.locks.Usa6.disabled and h.sigil.visible,"pledge")
	h.visit("Usa6")
	check(not h.doors.Usa6,"reentry blocked")
	h.set_process(false)
	h.door("Dus6",true,true)
	act(Vector3(4.37,3.6,-15.937),"Salt6")
	h.select(0)
	var r=h.sprint
	r.tick(.9)
	r.tick(2.5)
	for i in 230:
		r.tick(.046)
		if r.state=="stop":break
	check(r.state=="stop" and not r.victory,"interception")
	r.tick(3.6)
	check(h.mode=="walk" and h.data.streak==2 and h.data.vow==6 and 20 not in h.data.unlocked,"retry")
	h.focus_world()
	check(h.target=="Salt6","window bath "+h.target)
	h.film.set_shader_parameter("ameteala",.19)
	await shot("GeamBaie")
	h.use()
	h.select(0)
	check(r.state=="leap","bath launch")
	r.tick(.86)
	r.tick(.91)
	await shot("Sofer")
	r.tick(1.63)
	var pics=[]
	for i in 1060:
		r.face=atan((r.center(r.z+1.689)-r.x)/1.689)
		r.step(.035,Vector2(0,1))
		if i in [3,67,160,343,601]:
			r.tick(.001)
			await shot("Fuga"+str(i))
		if r.state!="run":break
	check(r.state=="bottle" and 20 not in h.data.unlocked,"reach home without reward")
	await shot("Acasa")
	r.tick(1.93)
	await shot("Whiskey")
	r.collect()
	check(r.victory and 20 in h.data.unlocked,"pick bottle")
	r.tick(.739)
	await shot("Sticla")
	r.tick(1.136)
	await shot("Ajunsi")
	r.tick(3.47)
	h.set_process(true)
	check(h.data.streak==2 and h.data.day==2 and h.data.vow==6 and h.data.shots==3 and h.data.drink==20 and h.mode=="walk","reward")
	act(Vector3(.709,0,-1.06),"Ancuta")
	h.select(2)
	await create_timer(.76).timeout
	h.select(0)
	await create_timer(.82).timeout
	await shot("Revenire")
	await create_timer(1.36).timeout
	check(h.data.coins==6 and h.data.shots==0,"3 lei for water")
	await h.leave()
	h.data.vow=2
	h.data.keys=["opened_UsaDoi"]
	h.restore_doors()
	check(not h.doors.UsaDoi,"room 2 pledge on reload")
	h.resolve_stats(false)
	h.restore_doors()
	check(h.data.vow==2 and not h.doors.UsaDoi and h.sigil.visible and 20 in h.data.unlocked and h.data.day==2 and not h.data.lost,"easy keeps pledge and unlocked drink")
	print("FAILURES ",errors)
	h.queue_free()
	await create_timer(.28).timeout
	quit(errors)
