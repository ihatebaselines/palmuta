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
	h.finish_intro()
	await pos("Robi",1.497,0,.441,-1.59,-.119)
	h.fast_table()
	await create_timer(.76).timeout
	await shot("Ziua1")
	h.select(3)
	await shot("Subiecte")
	h.select(0)
	h.chat_next()
	await create_timer(1.7).timeout
	await shot("Taifas")
	h.chat_stop()
	h.purcar()
	h.select(1)
	await create_timer(.73).timeout
	await shot("Provocare")
	h.select(0)
	await create_timer(1.03).timeout
	await shot("Amestec")
	await create_timer(1.73).timeout
	h.hand=[10,1]
	h.hand_flip()
	await create_timer(.91).timeout
	await shot("Pachet")
	for k in 6:
		if h.mode!="slap" or h.valid:break
		if h.cue_number%2==0:h.hand_flip()
		else:h.deal_tick(5)
	await create_timer(.18).timeout
	h.strike()
	await create_timer(1.665).timeout
	await shot("Evantai")
	h.inspect_card(h.hand.find(10))
	await create_timer(.34).timeout
	await shot("Ochi")
	h.select(0)
	await create_timer(.45).timeout
	await shot("Tinta")
	h.request_cup(0)
	await create_timer(.91).timeout
	await create_timer(.43).timeout
	await shot("Cesti")
	h.request_cup(1)
	await create_timer(.34).timeout
	await shot("Confirm")
	h.select(0)
	await create_timer(5.306).timeout
	await shot("Scor")
	h.result(true)
	await create_timer(2.108).timeout
	await shot("KO")
	await create_timer(2.33).timeout
	await h.leave()
	await pos("Crama",-11,-3.2,8.29,PI)
	await pos("Ceas",-10.65,-3.2,5.63,PI/2,-.18)
	await pos("Odai",-11,3.6,-6.27,-1.62)
	h.data.day=4
	h.data.ending=[1]
	h.data.keys=["secret_Aur"]
	h.data.level=10
	h.data.slots=6
	h.data.coins=230
	h.sync_prison()
	await pos("Omul",-14,-3.2,14.67,PI,-.232)
	h.visit("Liber")
	await create_timer(.8).timeout
	h.select(0)
	await create_timer(.23).timeout
	await shot("Pacate")
	h.select(0)
	await create_timer(.776).timeout
	await shot("Cumpar")
	await create_timer(1.48).timeout
	await h.leave()
	h.visit("Liber")
	h.select(1)
	await create_timer(1.05).timeout
	await shot("Secret")
	h.hand=[2,0,13,10,9,20]
	h.select(1)
	await create_timer(.66).timeout
	await shot("Sase")
	for pl in h.find_children("*","AudioStreamPlayer",true,false):pl.stop()
	await create_timer(.61).timeout
	h.queue_free()
	await create_timer(.83).timeout
	quit()
