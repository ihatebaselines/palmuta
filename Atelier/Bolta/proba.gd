extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,tag):
	if v:print("OK ",tag)
	else:
		printerr("FAIL ",tag)
		errors+=1
func snap(tag):
	if DisplayServer.get_name()=="headless":return
	await create_timer(.14).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func gaze(k,p):
	h.travel_to(p,0.,0.)
	h.cam.look_at(h.TARGETS[k][0])
	h.yaw=h.cam.rotation.y
	h.pitch=h.cam.rotation.x
	await process_frame
	h.focus_world()
	print("Target ",k,"   ",h.target)
	check(k==h.target,k)
	await snap(k)
func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=code
	h._unhandled_input(e)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.profile="user://mocan-test.cfg"
	h.data=h.NEW.duplicate(true)
	h.save_enabled=true
	h.data.seen=true
	h.finish_intro()
	h.data.mocan=true
	h.data.day=1
	h.data.rest=true
	h.data.drink=22
	h.data.ian=true
	h.commit()
	h.read_save()
	check(h.data.unlocked.count(22)==1 and h.data.ian and not h.data.somes,"entitlement")
	h.seat_guests(h.current_day())
	await gaze("Mocan",Vector3(10.49,3.6,-10.07))
	h.meet("Mocan")
	await create_timer(.78).timeout
	await snap("Invitatie")
	h.select(0)
	await create_timer(1.13).timeout
	check(h.seats[0]==7 and h.phase=="offer","offer")
	await snap("MocanJoc")
	h.lock_offer(true)
	await create_timer(4.3).timeout
	print("mode ",h.mode," ",h.phase)
	check(h.game_view and h.mind.ian,"Mocan Ian")
	await snap("Partida")
	h.result(true)
	await create_timer(2.31).timeout
	check(h.data.day==1 and h.data.rest and h.data.somes and h.data.unlocked.count(22)==1,"achievement")
	await snap("Titlu")
	h.leave()
	await create_timer(.78).timeout
	check(h.mode=="walk" and h.seats[0]==h.ORDER[h.current_day()] and not h.secret_fight,"exit")
	h.meet("Mocan")
	h.select(0)
	await create_timer(.85).timeout
	check(h.seats[0]==7 and h.phase=="offer","rematch")
	h.resolve_stats(false)
	h.leave()
	await create_timer(.78).timeout
	check(h.data.coins==52 and h.data.somes and not h.data.lost and h.data.day==1,"rematch loss")
	await gaze("Andi",Vector3(-13.163,-3.2,1.05))
	h.meet("Andi")
	check(h.mode=="walk","no chat")
	await gaze("Pivnita",Vector3(-10.68,-3.2,6.574))
	await gaze("Ochi",Vector3(-7.23,-3.2,10.031))
	await gaze("BiletApa",Vector3(-3.27,0,-.912))
	h.meet("BiletApa")
	await snap("Bilet")
	key(KEY_ESCAPE)
	await gaze("Bere",Vector3(-3.75,0,-.709))
	h.meet("Bere")
	await create_timer(2.41).timeout
	check(h.data.alcohol==6 and h.mode=="walk","beer")
	h.details.consume("Apa")
	await create_timer(2.41).timeout
	check(h.data.alcohol==0 and h.mode=="walk","water")
	await gaze("Ciorba",Vector3(-.69,0,-.751))
	h.meet("Ciorba")
	h.select(0)
	await create_timer(2.41).timeout
	check(h.data.soup and not h.details.soup.visible and h.mode=="walk","soup")
	await gaze("Televizor",Vector3(.171,0,-.956))
	await gaze("Lada",Vector3(2.91,0,-1.47))
	h.meet("Lada")
	await create_timer(.87).timeout
	await snap("Deschis")
	check(h.details.lid.rotation.x< -1.5,"coffer")
	h.leave()
	await create_timer(.9).timeout
	check(absf(h.details.lid.rotation.x)<.001,"closed")
	await gaze("BiletGeam",Vector3(2.163,0,1.83))
	await gaze("BiletGrajd",Vector3(8.15,0,5.854))
	h.meet("BiletGrajd")
	await snap("Atentionare")
	check(h.mode=="foaie" and h.details.sheet.get_child(1).text.begins_with("NU MAI SARITI GEAMUL\n\nSI NU BLOCATI\nUSILE!!!!!!"),"updated note")
	key(KEY_ESCAPE)
	await gaze("Banca3",Vector3(4.234,0,2.29))
	h.meet("Banca3")
	await create_timer(.52).timeout
	await snap("Loc")
	key(KEY_E)
	check(h.mode=="walk","seat")
	await gaze("Funie",Vector3(5.33,0,5.87))
	await gaze("Usa8",Vector3(10.5,3.6,-6.8))
	h.travel_to(Vector3(.11,0,1.291),0,-.22)
	await snap("Masa")
	h.details.intro()
	await create_timer(.71).timeout
	await snap("PLM")
	await create_timer(9.4).timeout
	check(h.details.splash!=null,"logo visible at ten seconds")
	await create_timer(3.2).timeout
	check(h.details.splash==null,"intro")
	h.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("BOLTA errors ",errors)
	quit(errors)
