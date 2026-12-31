extends SceneTree
# godot --headless --fixed-fps 30 --quit-after 600 --script res://Atelier/finaluri.gd
# A private temporary save is used only for the round trips below.
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_physics_process(false)
	h.set_process(false)
	check(not h.save_enabled,"isolated profile")
	h.fresh_game()
	h.finish_intro()
	h.motion=0
	h.velvet.preferences.Umbre=2
	h.velvet.preferences.Scara=1.
	h.velvet.preferences.Contur=2
	h.lighting.set_quality(2)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	h.exit_story()
	h.select(0)
	check(h.mode=="film" and h.cutscene.index==3,"leaving early")
	h.cutscene.tick(6.31)
	h.cutscene.tick(8.)
	h.cutscene.tick(h.cutscene.EXTRA)
	check(h.data.ending.is_empty() and h.data.memories==[3],"death at the inn is not a victory")
	h.fresh_game()
	h.finish_intro()
	h.seat_guests(2)
	h.resolve_stats(true)
	check(h.data.day==0,"wrong day rejected")
	h.data.stories=["Ion","Vasile"]
	h.data.streak=3
	h.data.told=true
	h.unlock("Zavor")
	check(not h.can_key() and not h.doors.Zavor,"old key exploit blocked")
	h.gallery_open(true)
	h.gallery_play([10])
	check(h.mode=="dialog" and h.buttons[0].disabled and h.buttons[1].disabled,"no locked replay")
	h.gallery_close()
	h.finish_intro()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	h.data.coins=250
	for j in 5:
		h.seat_guests(j)
		check(h.seats[0]==[2,1,0,6,3][j],"seat "+str(j))
		h.buy_ticket()
		h.challenge_secret(4)
		check(not h.data.bilet and h.mode!="transition","no bar shortcut "+str(j))
		h.resolve_stats(true)
		check(h.data.day==j+1 and h.data.rest==(j!=4),"advances once "+str(j))
		h.resolve_stats(true)
		check(h.data.day==j+1,"duplicate win rejected "+str(j))
		h.data.rest=false
	h.exit_story()
	check(h.choices.size()==1,"no free departure after Bora")
	h.ancuta()
	check(h.choices[4][1]==h.host_debt,"bar offers debt")
	h.data.coins=99
	h.host_debt()
	check(h.choices.size()==2 and h.buttons[0].disabled,"99 lei, no extra wins")
	h.buy_ticket()
	check(h.data.coins==99 and not h.data.bilet,"shortfall blocked")
	var only_five=h.data.duplicate(true)
	h.data.coins=100
	var spent=h.data.totals.spent
	h.host_debt()
	h.select(0)
	h.buy_ticket()
	check(h.data.coins==0 and h.data.bilet and h.data.totals.spent==spent+100,"one payment")
	h.profile="user://test_finaluri_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	h.save_enabled=true
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	h.save_enabled=false
	check(h.data.bilet and h.data.day==5 and h.data.coins==0,"saved ticket")
	h.exit_story()
	h.select(0)
	check(h.mode=="film" and h.cutscene.index==10,"gate to bus")
	var film=h.cutscene
	film.tick(3.66)
	var step=film.bus.to_local(h.cam.position)
	check(absf(step.z+3.68)<.1 and step.x>1. and step.x<1.78,"boarding through door")
	film.tick(2.46)
	var aisle=film.bus.to_local(h.cam.position)
	check(aisle.x<.14 and aisle.y>2.3 and aisle.z>step.z,"walking in aisle")
	film.tick(3.6)
	var seat=film.bus.to_local(h.cam.position)
	check(is_equal_approx(seat.x,.74) and seat.y<aisle.y and seat.z>aisle.z,"window seat")
	film.tick(film.ROAD-.2-film.time)
	check(h.film.get_shader_parameter("pleoapa")<.05 and not film.bank_scene,"awake before the bends")
	film.tick(film.ROAD+1.6-film.time)
	var heading=film.bus.rotation.y
	film.tick(3.)
	check(absf(film.bus.rotation.y-heading)>.55,"return coach steers through the bends")
	film.tick(film.CUT-1.-film.time)
	var sign=film.highway.signpost
	check(h.cam.is_position_in_frustum(sign.global_position) and h.film.get_shader_parameter("ceata")<.01 and not film.bank_scene,"Cluj sign before the crash")
	var at_sign=h.cam.global_transform
	film.tick(film.DANGER-.2-film.time)
	check(h.film.get_shader_parameter("pleoapa")>.99,"asleep at impact")
	film.tick(film.CRASH-.06-film.time)
	check(film.taxi and not film.burial,"taxi before funeral")
	film.tick(film.CRASH+.19-film.time)
	check(film.glass and film.glass.multimesh.instance_count==416,"416 shards")
	await photo("Geam")
	film.tick(film.VIGIL+6.-film.time)
	check(film.burial and film.burial.friends.is_empty() and not film.burial.cat,"empty cemetery")
	film.tick(film.BANK_CUT-.2-film.time)
	film.tick(.3)
	check(h.mode=="dialog" and h.data.ending==[10] and not film.bank_scene and "ending" in h.data.badges,"home, no river")
	h.data=only_five.duplicate(true)
	h.data.mocan=true
	h.host_debt()
	check(h.choices.size()==2,"rescue is not a win")
	h.data.chess=[1]
	h.host_debt()
	check(h.choices.size()==2,"Razvan only")
	h.data.chess=[]
	await h.challenge_secret(7)
	check(h.seats[0]==7 and h.phase=="offer","Mocan duel")
	h.resolve_stats(true)
	h.set_arena(false)
	h.host_debt()
	check(h.data.somes and h.choices.size()==2,"Mocan only")
	var c=h.upper.chess
	c.start(0,0,false)
	# Play the final move of a legal four-move mate through the actual board.
	for code in ["e2e4","e7e5","f1c4","b8c6","d1h5","g8f6","h5f7"]:
		var m=c.moves.filter(func(v):return c.C.uci(v)==code)[0]
		if code=="h5f7":
			c.board.show_position(c.p)
			await c.move(m)
		else:
			c.p=c.C.after(c.p,m)
			c.moves=c.C.legal(c.p)
	check(c.done and h.data.chess==[0],"actual checkmate")
	c.close()
	h.host_debt()
	check(h.choices.size()==3 and h.choices[1][0].contains("Purcar"),"seven wins")
	h.challenge_secret(5)
	check(h.mode=="dialog" and not h.can_key(),"no prisoner duel before host")
	await h.challenge_secret(4)
	check(h.seats[0]==4 and h.phase=="offer","Purcar duel")
	h.resolve_stats(true)
	h.set_arena(false)
	check(h.can_key() and not h.freed() and not h.Route.available(h.data,5,4),"key granted on host win")
	h.data.caiac=true
	h.sync_prison()
	h.prison()
	check(not h.buttons[0].disabled,"door available")
	h.turn_key()
	await create_timer(.76).timeout
	await photo("Zavor")
	await create_timer(1.7).timeout
	check(h.doors.Zavor,"key cinematic")
	h.prison()
	h.free_petrut()
	check(h.freed() and h.cutscene.index==1,"prisoner released")
	h.cutscene.finish()
	check(h.data.ending==[] and h.data.memories==[1],"release is not an ending")
	h.petrut_trade()
	check(h.choices[1][0].contains("provoc"),"no hidden chest prerequisite")
	await h.challenge_secret(5)
	check(h.seats[0]==5 and h.phase=="offer","Petruț duel")
	h.resolve_stats(true)
	h.set_arena(false)
	h.data.coins=0
	h.exit_story()
	check(h.choices.size()==2,"free special ticket only")
	h.select(0)
	var river=h.cutscene
	check(h.mode=="film" and river.index==11,"same bus")
	river.tick(river.ROAD-.21)
	check(h.film.get_shader_parameter("pleoapa")<.05 and not river.bank_scene,"still awake before the bends in ending II")
	river.tick(river.CUT-1.-river.time)
	check(river.highway and h.cam.global_transform.is_equal_approx(at_sign) and not river.bank_scene,"same Cluj sign before the river")
	river.tick(river.CUT+.12-river.time)
	var window=river.bus.to_local(h.cam.global_position)
	var start=river.bus.global_position
	check(window.distance_to(seat)<.04 and h.film.get_shader_parameter("pleoapa")<.05 and h.film.get_shader_parameter("ceata")<.05,"back at the window after the Cluj sign")
	river.tick(river.DANGER-.2-river.time)
	var asleep=river.bus.to_local(h.cam.global_position)
	check(river.bus.global_position.distance_to(start)>15. and asleep.y<window.y-.1 and absf(asleep.z-window.z)<.01,"head sinks in the same moving seat")
	check(not river.bank_scene and h.film.get_shader_parameter("pleoapa")>.99,"falls asleep before the crash")
	river.tick(river.CRASH+.02-river.time)
	check(river.taxi and not river.bank_scene,"same crash")
	river.tick(river.VIGIL+10.-river.time)
	check(river.burial.friends.size()==10 and river.burial.cat and river.burial.offerings.size()==5,"everyone attended")
	river.tick(river.BANK_CUT-.2-river.time)
	river.tick(.3)
	check(river.bank_scene and river.bank_scene.cam.current and h.film.get_shader_parameter("pleoapa")>.99,"new bank behind closed eyes")
	river.tick(river.WAKE+1.5-river.time)
	check(h.film.get_shader_parameter("pleoapa")<.05,"first look")
	river.tick(.53)
	check(h.film.get_shader_parameter("pleoapa")>.96,"blink")
	river.tick(3.3)
	check(h.film.get_shader_parameter("pleoapa")<.05 and river.bands.get_node("Sub").text.contains("CLUJ"),"Cetatuia reveal")
	var left_angle=river.bank_scene.cam.rotation.y
	river.tick(river.WAKE+7.13-river.time)
	check(left_angle-river.bank_scene.cam.rotation.y>.47,"search left then right")
	river.tick(river.WAKE+9.85-river.time)
	check(river.ticket.visible and h.film.get_shader_parameter("pleoapa")<.1,"recognise the wet ticket after looking around")
	river.tick(river.END-.12-river.time)
	check(h.film.get_shader_parameter("pleoapa")<.01 and river.bank_scene.cam.is_position_in_frustum(river.sealed_bottle.global_position) and not river.ticket.visible,"awake on the riverbank at the end")
	river.tick(.21)
	check(h.film.get_shader_parameter("pleoapa")==0. and h.film.get_shader_parameter("somnolenta")==0.,"lens reset")
	check(h.cam.current and h.data.ending==[11] and not h.get_node("SosireGilau").visible,"restored from bank")
	h.data.coins=110
	h.buy_ticket()
	h.depart(10)
	h.cutscene.finish()
	check(h.data.ending==[11,10] and h.data.coins==10,"both endings")
	h.save_enabled=true
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	h.save_enabled=false
	check(h.data.ending==[11,10] and h.data.bilet and h.freed() and h.Route.board(h.data,5,11),"both tickets and endings survive reload")
	h.gallery_open(false)
	var snapshot=h.data.duplicate(true)
	h.gallery_play([11])
	h.cutscene.tick(h.cutscene.WAKE+4.4)
	h.cutscene.finish()
	h.gallery_play([1])
	h.cutscene.finish()
	check(h.data==snapshot and h.mode=="dialog","gallery isolation")
	h.gallery_close()
	h.resolve_stats(false)
	check(h.freed() and h.data.bilet and h.doors.Zavor and h.data.day==5 and not h.data.lost,"easy preserves both tickets and the prison")
	h.data.hard=true
	h.resolve_stats(false)
	check(not h.freed() and not h.data.bilet and not h.doors.Zavor and h.data.ending.size()==2,"loss resets run only")
	h.data=h.NEW.duplicate(true)
	h.data.route_version=2
	h.data.day=5
	h.data.keys=["Martor","opened_Zavor","Petruț_invins","Purcar_invins"]
	h.data.ending=[1,3,7]
	h.save_enabled=true
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	h.save_enabled=false
	check(h.data.day==5 and h.data.ending.is_empty() and h.data.memories==[1,3,7] and not h.data.keys.has("Martor"),"old save / no invalid key")
	h.data.somes=true
	h.data.chess=[4]
	h.data.route_version=2
	h.data.keys=["Purcar_invins","Petruț_invins"]
	h.Route.restore(h.data,5)
	check(h.can_key() and not h.freed() and not h.Route.board(h.data,5,11),"old valid host win retained")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.profile))
	h.data=only_five.duplicate(true)
	h.data.bilet=false
	h.data.unlocked.append(20)
	h.data.mocan=false
	h.data.somes=false
	h.data.vow=8
	h.data.keys=[]
	h.data.day=5
	h.data.rest=false
	h.data.lost=false
	h.exit_story()
	check(h.forest_detour() and h.choices[0][0].contains("pădure"),"Ian cannot close the forest")
	h.select(0)
	check(h.mode=="vis" and h.bar.dream_id==5,"forest from gate")
	h.bar.world.won=false
	h.bar.wake()
	check(h.mode=="walk" and h.forest_detour() and h.data.vow==8 and not h.data.mocan,"retry at gate")
	await process_frame
	h.return_to_forest()
	h.bar.world.won=true
	h.bar.wake()
	check(h.data.mocan and h.data.vow==0 and not h.data.somes and not h.forest_detour() and not h.data.bronze,"room 8 open, duel still required")
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	for i in 10:await process_frame
	h.queue_free()
	for i in 12:await process_frame
	print("RESULT: ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

var passed=0
var failed=0
func check(ok,label):
	if not ok:
		failed+=1
		printerr("FAIL: ",label)
	else:
		passed+=1
		print("OK: ",label)

func photo(file):
	if DisplayServer.get_name()=="headless":return
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://Atelier/Mostenire/Anim-"+file+".png"))
