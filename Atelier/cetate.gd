extends SceneTree
var h
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func shot(n):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Preview/Han/"+n+".png")
func pos(n,x,y,z,yaw,p=-.07):
	h.travel_to(Vector3(x,y,z),yaw,p)
	await create_timer(.175).timeout
	await shot(n)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.56).timeout
	h.start(false)
	h.travel(16.42+13.68)
	await shot("Poarta")
	h.finish_intro()
	await pos("Sala",.281,0,3.015,.009,.17)
	await pos("Robi",1.321,0,.681,-1.521,-.153)
	await pos("ScariSus",7.77,0,2.944,0,.498)
	await pos("ScariJos",-2.65,0,2.496,PI/2,-.398)
	await pos("Bar",.14,0,-1.06,0,.066)
	await pos("Robinet",-2.703,0,-.139,0,-.033)
	await pos("Grajd",3.42,0,5.911,-PI/2,.017)
	await pos("Mesaj",6.844,0,6.,-PI/2,.018)
	await pos("Fereastra",2.491,0,1.376,PI,.03)
	await pos("Galeria",-10.321,3.6,-6.331,-1.643,-.04)
	await pos("Sus",.224,3.6,-6.249,PI,-.356)
	await pos("Prizonier",-10.981,3.6,-6.719,PI,.141)
	await pos("Vest",-5.629,0,.761,1.142,.029)
	await pos("Fantani",6.404,0,6.081,PI,-.1)
	await pos("Flacari",-4.974,0,-.979,.27,-.413)
	await pos("Sticle",-7.291,-3.2,6.325,.091,-.127)
	await pos("Cazane",-.871,-3.2,5.89,-1.69,-.249)
	await pos("Teasc",-.667,-3.2,8.312,-1.57,-.083)
	await pos("Usi",.824,3.6,-5.921,.104,.074)
	for k in 8:
		h.door("UsaDoi" if k==1 else "Usa"+str(k+1),true,true)
		h.door("Dus"+str(k+1),true,true)
	await pos("Cada",-11.061,3.6,-14.376,-.43,-.312)
	await pos("Toaleta",-7.39,3.6,-14.73,.46,-.46)
	await pos("BaieCrama",-13.26,-3.2,1.29,.456,-.325)
	for j in 8:
		await pos("Odaie"+str(j+1),-10.5+3*j,3.6,-9.097,.017,-.176)
	await pos("Lavoar",-4.2,3.6,-15.543,1.41,-.176)
	await pos("Petrut",-10.75,3.6,-.813,PI/2)
	h.door("Arhiva",true,true)
	await pos("Registru",-10.484,3.6,-17.983,0,-.167)
	await pos("Crama",-10.46,-3.2,5.7,PI,.014)
	await pos("Butoaie",-13.052,-3.2,9.79,1.31,-.119)
	await pos("Scena",-11.315,-3.2,13.314,PI,-.035)
	await pos("Soare",-7.002,-3.2,15.28,PI,-.084)
	h.door("Dop",true,true)
	await pos("Comoara",-7.,-3.2,18.547,PI,-.062)
	await pos("Baie",-12.54,-3.2,2.554,PI/2,-.161)
	await pos("Salon",2.01,0,2.783,-1.074,.146)
	h.queue_free()
	await create_timer(.44).timeout
	quit()
