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
func look(tag,eye,where,angle=55.):
	h.cam.position=eye
	h.cam.fov=angle
	h.cam.look_at(where)
	await snap(tag)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process_unhandled_input(false)
	h.skip_sound=true
	h.finish_intro()
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.data.mocan=true
	h.travel_to(Vector3(-15,-3.2,15.92),PI,-.2)
	h.mode="dialog"
	h.dialog.hide()
	h.hud.hide()
	for x in [h.room.get_node("Bolta"),h.room.get_node("Bai"),h.room.get_node("Spatarie")]:
		for i in x.mesh.get_surface_count():
			var base=x.mesh.surface_get_material(i)
			if base and base.resource_name in ["Furtună","Stergar","Fereastră","Porțelan"]:
				print(x.name," ",i," ",base.resource_name," ",x.get_active_material(i)," ",x.layers)
	await look("Rezerva",Vector3(-15.,-2.,15.93),Vector3(-15.,-2.22,17.34),53.)
	await look("Ciocan",Vector3(-12.98,-1.62,12.41),h.TARGETS["Ciocan"][0],48.)
	await look("Cada",Vector3(-13.73,-1.94,.39),Vector3(-15.251,-2.163,.09),61.)
	await look("Portelan",Vector3(-12.97,-2.,.57),Vector3(-12.8,-2.76,-.38),53.)
	print("bathroom ",h.details.get_node("LuminaBaii").is_visible_in_tree())
	await look("Fereastra",Vector3(-14.18,-1.73,.69),Vector3(-14.05,-1.89,-.97),67.)
	await look("Butoaie",Vector3(-8.66,-1.63,9.36),Vector3(-13.2,-2.12,12.34),67.)
	await look("Odaie",Vector3(-9.48,5.,-9.16),Vector3(-10.52,4.55,-11.03),74.)
	await look("Usa",Vector3(.1,1.56,6.37),Vector3(-.25,1.29,8.35),69.)
	await look("Felinare",Vector3(-1.,1.44,.85),Vector3(-4.82,1.66,-2.65),68.)
	await look("Geamuri",Vector3(-2.,1.48,1.35),Vector3(-3.2,2.,3.23),68.)
	await look("Fatada",Vector3(10.,1.8,13.3),Vector3(6.,4.7,8.66),61.)
	await look("Tablou",Vector3(-10.12,5.08,-11.44),h.TARGETS["Tablou1"][0],63.)
	await look("Grajd",Vector3(4.,1.3,4.21),Vector3(7.,1.62,5.64),66.)
	await look("Halbe",Vector3(-3.64,1.56,-.94),Vector3(-3.78,1.415,-1.842),53.)
	await look("Bar",Vector3(0.,2.8,.26),Vector3(0.,3.18,-2.61),52.)
	h.room.get_node("Cheia").show()
	await look("Cheie",Vector3(.699,1.47,-1.241),Vector3(.675,1.395,-1.891),50.)
	h.room.get_node("Cheia").hide()
	await look("SprePadure",Vector3(-8.37,1.66,1.29),Vector3(-9.9,2.079,1.12),64.)
	await look("SpreLivada",Vector3(-14.18,-1.62,.24),Vector3(-14.05,-1.34,-.97),67.)
	await look("Covoare",Vector3(.96,4.76,1.89),Vector3(.29,.26,-.321),71.)
	await look("Cazan",Vector3(-1.217,-1.619,6.234),Vector3(1.64,-1.912,5.896),61.)
	await look("Poloboc",Vector3(-6.,-1.766,6.371),Vector3(-5.01,-2.16,8.671),56.)
	await look("FatadaGeam",Vector3(4.4,1.75,10.629),Vector3(4.35,2.117,8.513),62.)
	await look("GrajdSpreHan",Vector3(6.,1.62,6.51),Vector3(5.47,1.91,3.8),66.)
	await look("GrajdSpreSat",Vector3(5.3,1.58,4.23),Vector3(6.7,1.88,8.05),62.)
	await look("Roata",Vector3(7.97,1.06,4.63),Vector3(9.143,.64,4.6),69.)
	await look("RoataHan",Vector3(-1.42,1.58,4.58),Vector3(-1.428,1.587,3.773),55.)
	await look("Priveliste",Vector3(8.43,1.88,1.02),Vector3(9.9,2.079,1.12),64.)
	await look("Scut",Vector3(-8.98,5.05,-6.78),Vector3(-8.984,5.015,-8.12),62.)
	await look("Armura",Vector3(-11.,5.14,-1.47),Vector3(-11.,4.986,-.031),60.)
	await look("Pat",Vector3(-10.811,5.01,-8.75),Vector3(-9.649,4.357,-10.51),67.)
	await look("Trandafiri",Vector3(5.11,4.84,-12.303),Vector3(5.135,4.701,-13.44),54.)
	await look("Pocale",Vector3(-4.312,4.78,-10.31),Vector3(-5.641,4.66,-10.313),43.)
	await look("Suluri",Vector3(1.194,4.81,-10.24),Vector3(.357,4.656,-10.341),44.)
	await look("Rubin",Vector3(11.13,4.978,-12.414),Vector3(11.135,4.886,-13.41),50.)
	await look("Vatra",Vector3(-5.4,2.1,-.817),Vector3(-5.41,2.53,-2.36),55.)
	await look("Ochi",Vector3(-7.474,-1.881,9.731),Vector3(-7.474,-2.005,8.818),51.)
	await look("OchiProfil",Vector3(-6.753,-1.889,9.191),Vector3(-7.474,-2.005,8.818),49.)
	await look("UsaBaii",Vector3(-10.18,-1.694,2.35),Vector3(-11.956,-1.973,2.458),73.)
	await look("Ceas",Vector3(-10.12,-1.52,6.36),Vector3(-12.,-1.477,7.109),56.)
	await look("SticlaMasa",Vector3(5.093,1.219,-.646),Vector3(5.486,.899,-1.259),52.)
	h.seat_guests(0)
	await look("Robi",Vector3(4.743,1.51,1.817),Vector3(3.546,.962,.58),61.)
	h.seat_guests(1)
	await look("Lupu",Vector3(1.34,1.15,.59),Vector3(.686,.31,-.487),61.)
	h.data.unlocked.append(22)
	h.cam.rotation=Vector3.ZERO
	h.cam.fov=52.
	h.catalogue(22)
	await create_timer(.62).timeout
	await snap("Somes")
	h.hide_bottle()
	await process_frame
	check(h.bottles[22].visible and h.bottles[22].position.is_equal_approx(h.basepos[22]) and h.bottles[22].scale==Vector3.ONE,"bottle returned to table")
	h.queue_free()
	await process_frame
	await create_timer(.55).timeout
	quit(errors)
