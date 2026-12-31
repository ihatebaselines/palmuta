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
	await create_timer(.14).timeout
	await shot(n)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await create_timer(.44).timeout
	await shot("Meniu")
	h.start(false)
	h.travel(6.48)
	await create_timer(.41).timeout
	await shot("Matei")
	h.travel(7.7)
	await shot("Poarta")
	h.finish_intro()
	await pos("ScariSus",-2.44,0,-.83,PI/2,.27)
	await pos("ScariJos",-2.44,0,2.46,PI/2,-.18)
	await pos("Galeria",-10.86,-3.2,2.73,PI,-.045)
	await pos("Robi",1.497,0,.441,-1.59,-.119)
	await pos("Sala",0,0,2.93,0)
	await pos("Bar",1.25,0,-.8,.46)
	await pos("Crama",-11,-3.2,8.29,PI)
	await pos("Scena",-11,-3.2,14.68,PI,-.145)
	await pos("Raritati",-14.71,-3.2,15.18,PI,-.29)
	await pos("Odai",-11,3.6,-7.77,0)
	await pos("Baie",-12.54,-3.2,2.46,PI/2,-.18)
	await pos("Celula",-11.1,3.6,-.83,PI/2)
	h.door("Zavor",true,true)
	await pos("Petrut",-12,3.6,-.83,PI/2,-.19)
	h.door("Arhiva",true,true)
	await pos("Registru",-11,3.6,-13.68,0,-.28)
	h.door("Dop",true,true)
	await pos("Comoara",-7,-3.2,19.36,PI,-.21)
	await pos("Taverna",1.18,0,-1.03,.66)
	h.visit("Ancuta")
	await create_timer(.72).timeout
	h.catalogue(6)
	await create_timer(.39).timeout
	await shot("Bora")
	h.catalogue(20)
	await create_timer(.48).timeout
	await shot("Ian")
	await h.leave()
	await pos("Salon",3.42,0,1.76,-1.96)
	for pl in h.find_children("*","AudioStreamPlayer",true,false):pl.stop()
	await create_timer(.61).timeout
	h.queue_free()
	await create_timer(.83).timeout
	quit()
