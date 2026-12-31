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
func check_limits():
	var n=0
	var ok=true
	for owned in 3:
		h.data=h.NEW.duplicate(true)
		if owned>=1:h.data.paintings.Vaza=true
		if owned==2:h.data.paintings.Floarea=true
		for cap in range(15,251):
			h.own_cap=cap
			h.data.night_cap=cap
			for i in range(cap+1):
				h.data.alcohol=i
				h.me=i
				for at_duel in [false,true]:
					h.game_view=at_duel
					var expected=float(i)/cap*(1.-owned*.1)
					if not is_equal_approx(h.alcohol_level(),expected):ok=false
					n+=1
	h.me=0
	h.game_view=false
	h.data=h.NEW.duplicate(true)
	h.own_cap=80
	check(ok,str(n)+" scores across all limits 15 through 250, both walking and seated")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.profile="user://limpezime-test.cfg"
	h.data=h.NEW.duplicate(true)
	h.save_enabled=true
	h.data.seen=true
	h.finish_intro()
	h.motion=2
	h.lens_gain=2.
	check_limits()
	h.data.coins=17
	await gaze("Floarea",Vector3(-2.255,-3.2,15.59))
	h.meet(h.target)
	h.select(0)
	check(h.clarity_bonus()==0 and h.data.coins==17 and h.buttons[0].disabled,"no overdraft")
	h.data.coins=52
	h.meet("Floarea")
	await create_timer(.61).timeout
	await snap("TablouBeci")
	h.data.alcohol=79
	h.data.aromas[0]=100.
	check(is_equal_approx(h.alcohol_level(),79./80.),"79/80 initial")
	h.select(0)
	check(h.data.coins==34 and h.data.alcohol==79 and h.resistance()==80 and is_equal_approx(h.alcohol_level(),79./80.*.9),"one object 10% at 79/80")
	h.buy_clarity("Floarea")
	check(h.data.coins==34 and h.buttons[0].disabled,"item cannot be rebought")
	h.data.alcohol=0
	h.data.aromas.fill(0.)
	h.rolls=0.
	await gaze("Vaza",Vector3(4.936,3.6,-11.927))
	h.meet(h.target)
	await create_timer(.51).timeout
	await snap("VazaCamera6")
	h.select(0)
	check(h.clarity_bonus()==20 and h.resistance()==80 and h.data.coins==16,"both items distinct from capacity")
	h.data.alcohol=79
	h.data.aromas[0]=100.
	await create_timer(1.63).timeout
	check(is_equal_approx(h.alcohol_level(),.79) and is_equal_approx(h.balance_loss,.79) and absf(h.rolls-1.58)<.02,"79/80 gives 79% with both, including gait")
	check(is_equal_approx(h.film.get_shader_parameter("strength_lens"),1.6),"all drinking filters get protection")
	await gaze("Tablou1",Vector3(-10.48,3.6,-11.61))
	h.meet(h.target)
	h.select(0)
	check(h.data.coins==2 and h.resistance()==83 and h.data.night_cap==83 and h.data.alcohol==79 and h.clarity_bonus()==20,"capacity updated instantly")
	h.data.rest=true
	h.data.day=1
	h.data.coins=1000
	for i in [0,0,4,4,4]:h.learn_art(i)
	check(h.data.night_cap==98 and h.resistance()==98 and h.clarity_bonus()==20,"rest day both capacity paintings")
	h.data.level=2
	h.sync_capacity()
	var b=h.bar
	b.travel()
	await create_timer(.7).timeout
	for id in [6,1,1]:
		b.pick(id)
		b.serve()
		b.dream_id=-1
		await create_timer(2.81).timeout
		print("Order ",id," => ",h.data.alcohol,"/",h.data.night_cap," dizzy ",h.alcohol_level())
	check(h.data.alcohol==99 and h.data.night_cap==100 and is_equal_approx(h.alcohol_level(),.792),"keep buying until 99/100")
	check(is_equal_approx(h.alcohol_level(.34),.8),"no aftertaste bypass")
	await snap("BarLimpezime")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.clarity_bonus()==20 and h.data.alcohol==99 and h.resistance()==100 and is_equal_approx(h.alcohol_level(),.792),"reload")
	h.data.shot_heat=45
	h.data.shots=3
	check(is_equal_approx(h.alcohol_level(),.8),"daily deal still protected")
	h.data.shot_heat=0
	h.data.shots=0
	var old=h.data.aromas.duplicate()
	b.artesia()
	await create_timer(2.69).timeout
	check(h.data.alcohol==91 and h.data.aromas[0]<old[0] and h.clarity_bonus()==20,"Artesia keeps both")
	h.game_view=true
	h.quick_cup=false
	h.own_cap=100
	h.me=99
	check(is_equal_approx(h.alcohol_level(),.792),"duel with same ratios")
	h.game_view=false
	h.data.paintings.erase("Vaza")
	h.data.paintings.erase("Floarea")
	h.data.alcohol=99
	check(is_equal_approx(h.alcohol_level(),.99) and h.resistance()==100,"old gallery items independent")
	h.data.alcohol=0
	h.data.aromas.fill(0.)
	h.aftertaste=0.
	h.rolls=0.
	TranslationServer.set_locale("en")
	h.visit("Floarea")
	await create_timer(.63).timeout
	await snap("ClarityEN")
	check(h.tr("Floarea-soarelui")=="Sunflowers","English")
	h.queue_free()
	await process_frame
	print("CLARITY errors ",errors)
	quit(errors)
