extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.finish_intro()
	h.get_node("Bolta/PLMStudios").hide()
	h.motion=0
	h.songs=false
	h.mute=true
	h.night(true)
	h.hud.get_node("Benzi").hide()
	h.player_badge.hide()
	h.hud.get_node("Centru").hide()
	h.meter.hide()
	h.mode="ritual"
	h.get_node("Exterior/Ploaie").emitting=false
	h.get_node("Noapte").light_energy=1.4
	h.get_node("Noapte").light_color=Color("ffdcad")
	h.fog.ambient_light_energy=.75
	h.fog.fog_light_color=Color("ebae72")
	h.fog.fog_density=.024
	h.cam.fov=65.
	var count=0
	for z in [12,16,22,28,34,40,47,51]:
		for ang in [0.,PI*.5,-PI*.5,PI]:
			h.player.position=Vector3(h.road(z),0,z)
			h.cam.position=h.player.position+Vector3.UP*1.5
			h.cam.rotation=Vector3(-.12,ang,0.)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://Atelier/Bolta/Teaser/draft/yard%d.jpg"%count,.9)
			count+=1
	h.queue_free()
	await process_frame
	quit()