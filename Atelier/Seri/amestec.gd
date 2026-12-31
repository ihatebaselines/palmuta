extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func snap(tag):
	await create_timer(1.05).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Seri/"+tag+".jpg",.96)
func press(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=true
	h._unhandled_input(e)

func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	press(KEY_F9)
	check(h.fx_show and h.mode=="mix","F9")
	var click=InputEventMouseButton.new()
	click.position=Vector2(310,141+43*7)
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	h.mixer._gui_input(click)
	check(is_equal_approx(h.test_mix[7],.5),"mouse")
	click.pressed=false
	h.mixer._gui_input(click)
	press(KEY_RIGHT)
	press(KEY_C)
	check(h.test_mix.count(1.)==12,"C sets every meter to 100")
	h.preview_key(KEY_RIGHT)
	h.preview_key(KEY_DOWN)
	check(is_equal_approx(h.test_mix[1],.95) and h.test_mix.count(1.)==11,"independent sliders")
	await snap("F9")
	h.mixer.flip_bank()
	h.mixer.preset(0)
	check(h.test_mix[2]>0 and h.test_mix[8]>0,"preset")
	await snap("F9Bora")
	h.fx_toggle()
	check(h.mode=="preview","open")
	h.preview_key(KEY_R)
	check(h.test_mix.count(0.)==12,"reset")
	h.preview_key(KEY_C)
	press(KEY_ENTER)
	check(h.dizzy_test and h.data.alcohol==79 and not h.save_enabled,"snapshot")
	await snap("Mix")
	check(h.data.aromas.min()==100.,"practice has 12 full meters")
	h.dilute(79,71)
	h.data.alcohol=71
	h.mix_lenses()
	check(h.mix_a.x<.91 and h.mix_c.w>.89 and h.mix_c.w<.91,"practice responds to Artesia")
	if DisplayServer.get_name()!="headless":
		var frame=root.get_texture().get_image()
		var pale=0
		for i in 16:
			for j in 9:
				if frame.get_pixel((2*i+1)*frame.get_width()/32,(2*j+1)*frame.get_height()/18).get_luminance()>.975:pale+=1
		print("F9 white samples ",pale," / 144")
		check(pale<72,"white image")
	press(KEY_F9)
	check(h.mode=="menu" and not h.dizzy_test,"restore")
	h.profile="user://mix.cfg"
	h.save_enabled=true
	h.data=h.NEW.duplicate(true)
	h.data.alcohol=61
	h.data.aromas=[1.,2.,3.,4.,5.,6.,7.,8.]
	h.restore_mix()
	check(h.data.aromas.size()==12 and h.data.aromas[7]==8. and h.data.aromas[11]==0.,"migration")
	h.data.aromas.fill(0.)
	for i in [0,1,15,21]:h.remember_glass(i)
	h.mix_lenses()
	var first=h.mix_a
	h.remember_glass(1)
	h.mix_lenses()
	check(h.mix_a.w>first.w and h.mix_a.x==first.x and h.mix_b.z>0 and h.mix_b.y>0,"stack")
	for i in [2,3,4,5,6,8,9,13,19]:h.remember_glass(i)
	h.data.shots=3
	h.data.shot_heat=45
	h.commit()
	var before=h.data.aromas.duplicate()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.aromas==before and before.min()>0,"persistent stack")
	h.travel_to(Vector3(0,0,2.52),0,-.106)
	await snap("Toate")
	var m=[h.mix_a,h.mix_b,h.mix_c]
	check(h.mix_c.x>0. and h.mix_c==h.film.get_shader_parameter("mix_c"),"Bora")
	h.t+=30.
	await process_frame
	check(m==[h.mix_a,h.mix_b,h.mix_c] and m[0]==h.film.get_shader_parameter("mix_a"),"no cycle")
	h.dilute(61,30)
	check(h.data.aromas.max()<before.max(),"dilution")
	h.data.rest=true
	h.person="Pat1"
	h.data.day=1
	await h.sleep_now()
	check(h.data.aromas.max()==0. and h.data.alcohol==0 and h.data.shots==0,"sleep")
	print("MIX errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit(errors)
