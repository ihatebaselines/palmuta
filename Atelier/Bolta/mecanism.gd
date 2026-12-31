extends SceneTree
var h
var errors=0

func _init():call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
	else: print("OK ",n)
func look(label,eye,target,fov):
	h.cam.position=eye
	h.cam.fov=fov
	h.cam.look_at(target)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+label+".jpg",.97)

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.finish_intro()
	h.travel_to(Vector3(-10.67,-3.2,7.1),0.,0.)
	h.mode="dialog"
	h.dialog.hide()
	h.hud.hide()
	h.set_process_unhandled_input(false)
	await create_timer(.76).timeout
	var rig=h.room.get_node("Fierarie/Mecanism")
	check(rig.get_bone_count()==4,"four bones")
	var a=rig.get_node("AxaPendul")
	var b=rig.get_node("AxaSecundar")
	var base=a.position
	rig.elapsed=.46
	await look("PendulaStanga",Vector3(-10.1,-1.55,7.109),Vector3(-11.92,-1.56,7.109),61.)
	var pause=a.rotation.x
	var tick=b.rotation.x
	await create_timer(.94).timeout
	await look("PendulaDreapta",Vector3(-10.1,-1.55,7.109),Vector3(-11.92,-1.56,7.109),61.)
	check(absf(a.rotation.x-pause)>.31 and a.position.is_equal_approx(base),"swing around pivot")
	check(absf(b.rotation.x-tick+TAU/60.)<.003,"second hand step")
	check(absf(rig.get_node("AxaMinutar").rotation.x+TAU/6.)<.007,"minute hand")
	check(absf(rig.get_node("AxaOrar").rotation.x-TAU*50./720.)<.001,"hour hand")
	await look("Beci",Vector3(-10.96,-1.55,6.777),Vector3(-11.09,-1.72,16.5),67.)
	await look("IntrareBeci",Vector3(-9.68,-1.58,4.52),Vector3(-11.11,-1.92,12.89),66.)
	h.travel_to(Vector3(-7,-3.2,15.85),PI,-.17)
	h.mode="dialog"
	h.dialog.hide()
	h.hud.hide()
	var gate=h.room.get_node("Dop")
	var wheel=gate.get_node("RoataZavor")
	var eye=Vector3(-7.,-1.6,15.39)
	var center=Vector3(-7.,-1.98,17.55)
	h.door("Dop",false,true)
	await look("ZavorInchis",eye,center,62.)
	check(not h.locks.Dop.disabled,"locked")
	h.door("Dop",true)
	await create_timer(.43).timeout
	await look("ZavorRotit",eye,center,62.)
	check(wheel.rotation.z>.2 and absf(gate.rotation.y)<.001 and not h.locks.Dop.disabled,"wheel before door")
	await create_timer(.827).timeout
	await look("ZavorDeschidere",eye,center,62.)
	check(gate.rotation.y<-.3 and gate.rotation.y> -1.5 and not h.locks.Dop.disabled,"hinge")
	await create_timer(.59).timeout
	await look("ZavorDeschis",eye,center,62.)
	check(h.locks.Dop.disabled and absf(gate.rotation.y+1.55)<.001 and absf(wheel.rotation.z-PI*.61)<.001,"open")
	h.door("Dop",false)
	await create_timer(1.46).timeout
	check(not h.locks.Dop.disabled and absf(wheel.rotation.z)<.001 and absf(gate.rotation.y)<.001,"rewind")
	h.door("Dop",true)
	await create_timer(.2).timeout
	h.door("Dop",false,true)
	await create_timer(.87).timeout
	check(not h.locks.Dop.disabled and absf(wheel.rotation.z)<.001,"interrupted")
	h.door("Dop",true,true)
	await process_frame
	await process_frame
	check(h.locks.Dop.disabled and absf(gate.rotation.y+1.55)<.001 and absf(wheel.rotation.z-PI*.61)<.001,"restored")
	print("CLOCK AND DOOR errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit(errors)
