extends SceneTree
var h
var err=0
var render=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func snap(tag,dt=.35):
	await create_timer(dt).timeout
	if not render:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Balans/"+tag+".jpg",.96)
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func key(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=code
		e.physical_keycode=code
		root.push_input(e,true)
func go():
	render=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	await snap("meniu",1.)
	h.velvet.items.Setari.pressed.emit()
	await snap("setari")
	h.velvet.items.Inapoi.pressed.emit()
	h.velvet.items.Extra.pressed.emit()
	await snap("probe")
	h.velvet.items.Disc.pressed.emit()
	h.velvet.items.Urmator.pressed.emit()
	await snap("muzica")
	h.velvet.items.Inapoi.pressed.emit()
	h.velvet.items.Back.pressed.emit()
	h.menu.get_node("Salvari").pressed.emit()
	await snap("salvari")
	key(KEY_ESCAPE)
	await create_timer(.48).timeout
	var before=h.data.duplicate(true)
	key(KEY_F8)
	await snap("cinema",.45)
	check(h.gallery,"gallery")
	h.select(0)
	for i in 10:
		await process_frame
		await process_frame
		check(h.mode=="film" and h.cutscene.index==i,"film "+str(i))
		h.cutscene.tick([2.5,2.50,4.55,3.62,6.69,3.8,5.75,3.1,6.84,12.][i])
		await snap("final"+str(i),.21)
		key(KEY_SPACE)
	await create_timer(.48).timeout
	check(h.gallery and h.mode=="dialog","page again")
	key(KEY_ESCAPE)
	await process_frame
	check(h.data==before and h.mode=="menu","unchanged")
	key(KEY_F9)
	await snap("beat",.68)
	check(h.dizzy_test and h.drink_pressure()==1. and not h.save_enabled,"drunk")
	key(KEY_F9)
	await process_frame
	check(h.mode=="menu" and h.data==before,"drunk restored")
	h.start(true)
	h.select(1)
	h.challenge_id=4
	h.layout_drinks()
	h.challenge_page()
	await snap("artesia",.59)
	h.select(0)
	await snap("putere",.78)
	await snap("impartire",2.3)
	await create_timer(1.33).timeout
	h.war.piles[0]=[Vector2i(6,1),Vector2i(6,2),Vector2i(4,1)]
	h.war.piles[1]=[Vector2i(0,0),Vector2i(6,0)]
	key(KEY_F)
	await create_timer(1.02).timeout
	key(KEY_F)
	await snap("hamburger",.3)
	check(h.valid and h.war.due==1,"7A7 open")
	key(KEY_SPACE)
	await snap("lovitura",.24)
	check(h.war.leader==0 and h.war.piles[0].size()==4 and h.war.piles[1].size()==1,"7A7 won")
	await create_timer(1.6).timeout
	for i in 6:
		h.table_fx.burst(h.R.TESTS[i+1],0)
		await snap("semn"+str(i),.49)
	print("CHECK gallery errors ",err)
	h.queue_free()
	await create_timer(.37).timeout
	quit(int(err>0))