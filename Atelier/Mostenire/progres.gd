extends SceneTree
var h
var errors=0
var checks=0
var gui=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL: ",msg)
		errors+=1
func key(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=true
	h._input(e)
func click(point):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=point
	if h.lesson.visible:h._input(e)
	else:h._unhandled_input(e)
func shot(tag,n=4):
	for j in n:await process_frame
	if not gui:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Progres-"+tag+".png"))
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	gui=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.motion=0
	h.mute=true
	h.data.xp=75
	h.journey()
	await shot("jurnal",38)
	var old=h.data.duplicate(true)
	var l=h.lesson
	var e=InputEventKey.new()
	e.physical_keycode=KEY_T
	e.pressed=true
	h.velvet.nav(e)
	check(l.visible,"journal shortcut")
	h.binds.codes[KEY_SPACE]=KEY_H
	h.binds.codes[KEY_F]=KEY_L
	key(KEY_F)
	check(l.step==0,"respects new flip key")
	key(KEY_L)
	key(KEY_H)
	check(l.step==1 and not l.deck.can_hit,"no early slap")
	await shot("pereche",32)
	check(l.deck.can_hit,"legal pair")
	key(KEY_SPACE)
	check(l.step==1,"respects new slap key")
	key(KEY_H)
	h.binds.reset()
	key(KEY_F)
	key(KEY_F)
	check(l.step==3 and l.deck.center.size()==1,"double tap cannot play opponent's turn")
	l._process(.8)
	key(KEY_F)
	check(l.step==4 and l.deck.can_hit and l.deck.pattern==2,"sandwich")
	await shot("sandvis",10)
	key(KEY_SPACE)
	key(KEY_ENTER)
	check(l.step==6,"firefly")
	await shot("cesti")
	key(KEY_1)
	check(l.step==6,"try again")
	key(KEY_2)
	key(KEY_ENTER)
	check(not l.visible and h.mode=="journal" and h.data==old,"return without saving")
	h.binds.codes[KEY_J]=KEY_T
	h.binds.codes[KEY_M]=KEY_U
	e.physical_keycode=KEY_H
	h._unhandled_input(e)
	check(l.visible and h.velvet.lesson_key()==KEY_H,"journal and music shortcuts have priority")
	click(l.CLOSE.get_center())
	check(not l.visible and h.mode=="journal","mouse close")
	h.binds.reset()
	# Journal controls are drawn only when the renderer is active.
	if gui:
		await shot("reluare")
		click(Vector2(900,620))
		check(l.visible,"journal click")
		click(l.ACTION.get_center())
		l._process(.8)
		click(Vector2(640,350))
		click(l.ACTION.get_center())
		l._process(.8)
		click(l.ACTION.get_center())
		click(l.ACTION.get_center())
		click(l.ACTION.get_center())
		check(l.step==6,"mouse to cups")
		click(l.CHOICES[1].get_center())
		click(l.ACTION.get_center())
		check(not l.visible and h.data==old,"full mouse lesson, no spending")
	h.velvet.resume_walk()
	h.seat_guests(0)
	h.purcar()
	h.select(1)
	check(l.visible and l.from_table,"Matei lesson")
	key(KEY_ESCAPE)
	check(h.data.tutorial and h.phase=="offer" and not l.visible,"skip into actual offer")
	h.table_fx.dismiss()
	h.dialog.hide()
	h.game_view=true
	h.mode="slap"
	h.data.level=4
	h.Bank.next_day(h.data)
	h.data.purse.task=0
	h.bilan.begin()
	h.bilan.strike(true,.312)
	h.bilan.strike(true,.234)
	h.bilan.strike(false,.441)
	h.bilan.hand(true)
	h.bilan.hand(false)
	h.bilan.hand(true)
	h.bilan.spells=[2,1]
	h.bilan.cups=[3,3]
	h.me=58
	h.own_cap=86
	h.rival=63
	h.cap=60
	h.spend(4)
	await h.result(true)
	await shot("victorie",34)
	var s=h.bilan.last
	check(s.mean==273 and s.best==234 and s.slaps==3,"reaction only on legal slap")
	check(s.net==81 and s.xp==125 and h.data.level==6 and h.data.xp==0,"payout plus 25 XP crosses 5")
	check(s.mine==58 and s.other==63 and s.taken==2 and h.bilan.showing,"pre-reset summary")
	h.leave()
	await shot("nivel",18)
	check(not h.bilan.showing,"clear after leaving")
	h.data.rest=false
	h.data.coins=250
	h.money_before=h.data.coins
	h.data.level=4
	h.data.xp=75
	h.person="Lada"
	h.upgrade_slot()
	await shot("rang",35)
	check(h.bilan.ribbon.get("unlock",false),"rank IV ceremony")
	h.seat_guests(1)
	h.challenge()
	h.table_fx.dismiss()
	h.dialog.hide()
	h.game_view=true
	h.mode="slap"
	h.me=h.own_cap
	h.spend(10)
	h.bilan.hand(false)
	await h.result(false)
	await shot("pierdut",26)
	check(h.bilan.last.net==0 and h.data.day==1 and h.phase=="defeat","easy refund")
	h.fresh_game(true)
	h.finish_intro()
	h.data.xp=25
	h.bilan.begin()
	h.quick_cup=false
	h.game_view=true
	h.mode="slap"
	h.me=h.own_cap
	h.bilan.hand(false)
	await h.result(false)
	await shot("greu",25)
	check(h.phase=="lost_score" and h.data.lost and h.data.xp==25,"hard loss")
	h.select(0)
	await shot("beci",46)
	check(h.mode=="walk" and h.data.lost and not h.bilan.showing,"wake after results")
	h.queue_free()
	for i in 6:await process_frame
	print("PROGRES ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
