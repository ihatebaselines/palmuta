extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
func audible():
	var music=[]
	for p in h.find_children("*","AudioStreamPlayer",true,false):
		if p.playing and not p.stream_paused and p.bus in ["DinSala","MuzicaHan","MasaHan"]:
			music.append(p.stream.resource_path.get_file())
	return music
func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=k
	e.keycode=k
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func click(p):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func snap(n):
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+n+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=false
	h.data=h.NEW.duplicate(true)
	h.data.day=2
	h.data.ian=true
	h.data.alcohol=38
	h.data.seen=true
	h.data.rest=true
	h.data.coins=349
	h.profile="user://f7_adversari.cfg"
	h.save_enabled=true
	h.commit()
	var original=h.data.duplicate(true)
	var stored=FileAccess.get_file_as_string(h.profile)
	var order=h.orchestra.decks.duplicate(true)
	await create_timer(.48).timeout
	press(KEY_F7)
	await create_timer(.35).timeout
	await snap("Dueluri")
	check(h.mode=="vise","F7 entry")
	for i in 8:
		var id=h.bar.SPARRING_ORDER[i]
		var name=h.bar.SPARRING_NAMES[i]
		if i%2==0:press(h.bar.SPARRING_KEYS[i])
		else:click(Vector2(991.,249.+77.*floori(i/2.0)))
		await create_timer(.63).timeout
		check(h.sparring==id and h.seats[0]==id and h.phase=="offer" and not h.save_enabled,"offer "+name)
		if h.sparring!=id:
			print("aborted ",h.mode," ",h.sparring)
			quit(1)
			return
		await snap("Proba"+name)
		var track=["Zale","Cerdac","Fugar","Sarba","HangiuJoc","Spuma","Pinten","Viitura"][id]+".ogg"
		check(audible()==[track],"offer theme "+name+" "+str(audible()))
		var player=h.get_node("Muzica")
		var performance=player.get_stream_playback()
		if i==0:
			h.reroll_challenge()
			check(player.get_stream_playback()==performance and audible()==[track],"reroll keeps the performance")
		h.lock_offer(true)
		check(player.get_stream_playback()==performance,"no restart "+name)
		for delay in [0.,.09,.4,1.1,1.5]:
			if delay>0:await create_timer(delay).timeout
			check(audible()==[track],"one start "+name+" "+str(audible()))
		check(h.game_view and h.mind.ian and h.sparring==id,"real round "+name)
		check(h.get_node("Muzica").stream.resource_path=="res://Sunete/"+track,"music "+name)
		print("DUEL ",name," ",h.mode," ",h.get_node("Muzica").stream.resource_path)
		if i in [3,5,7]:
			h.result(i!=5)
			await create_timer(.69).timeout
			check(audible().size()==1 and "Semne" in audible()[0],"single finale "+name)
			if i==5:
				check(h.mode=="result" and h.actor.animation=="inchidere" and h.table_fx.visible,"finishing move before rematch")
				await create_timer(1.11).timeout
			check(h.mode=="dialog" and h.choices.size()==3,"result")
			if i==7:
				await snap("Revanșa")
				h.select(0)
				await create_timer(.56).timeout
				check(h.phase=="offer" and h.sparring==7 and h.seats[0]==7,"rematch")
				check(audible()==["Pivnita.ogg"],"rematch offer "+str(audible()))
				h.lock_offer(true)
				await create_timer(1.95).timeout
				check(audible()==["Pivnita.ogg"],"second tune alone "+str(audible()))
			else:
				h.select(1)
		if h.sparring>=0:press(KEY_F7)
		await create_timer(.41).timeout
		check(h.mode=="vise" and h.sparring<0 and h.save_enabled,"return "+name)
		check(h.data==original and FileAccess.get_file_as_string(h.profile)==stored,"save untouched "+name)
		check(h.orchestra.decks==order,"deck "+name)
		check(h.arena.position.is_equal_approx(Vector3.ZERO),"table "+name)
	press(KEY_F7)
	await process_frame
	check(h.mode=="menu","back to title")
	var spot=Vector3(.32,0,2.52)
	h.travel_to(spot,.14,-.12)
	await physics_frame
	await physics_frame
	spot=h.player.position
	press(KEY_F7)
	await process_frame
	press(KEY_F)
	await create_timer(.6).timeout
	check(h.sparring==7 and not h.save_enabled,"Mocan from hall")
	press(KEY_F7)
	await create_timer(.31).timeout
	press(KEY_F7)
	await process_frame
	print("RETURN ",h.mode," ",h.player.position," initial ",spot," test ",h.test_day," sparring ",h.sparring," origin ",h.bar.origin," equal ",h.data==original)
	for k in h.data:
		if h.data[k]!=original.get(k):print("changed ",k)
	check(h.mode=="walk" and h.data==original and h.player.position.distance_to(spot)<.005,"back to hall")
	print("F7 errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.46).timeout
	quit(errors)
