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
	await create_timer(.52).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.motion=2
	h.finish_intro()
	var b=h.bar
	b.travel()
	await snap("Raft")
	var coins=h.data.coins
	var count=0
	for id in [0,2,13,1,8,4,15,9,6,5,19,3]:
		var family=h.GLASS_STYLE[id]
		var rounds=0
		while h.data.aromas[family]<100. and rounds<4:
			var before=h.data.aromas.duplicate()
			b.pick(id)
			if id==6 and rounds==0:await snap("AlegBora")
			b.serve()
			# Test the pours without random C1 interruptions.
			b.dream_id=-1
			if h.mode!="servire":
				printerr("FAIL order rejected ",id," money ",h.data.coins)
				quit(1)
				return
			await create_timer(2.74).timeout
			for i in 12:
				if i!=family and h.data.aromas[i]!=before[i]:
					printerr("FAIL other effect changed ",id," ",i)
					errors+=1
			count+=1
			rounds+=1
		check(h.data.aromas[family]==100.,h.EFFECTS[family])
	await snap("Bar100")
	print("ORDERS ",count," cost ",coins-h.data.coins," meters ",h.data.aromas)
	check(h.data.aromas.min()==100. and h.data.aromas.max()==100.,"all capped in play")
	check(h.mix_a==Vector4.ONE and h.mix_b==Vector4.ONE and h.mix_c==Vector4.ONE,"shader sees all 12")
	h.profile="user://cincizeci.cfg"
	h.save_enabled=true
	h.commit()
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.data.aromas.min()==100.,"loaded 12 full meters")
	h.save_enabled=false
	await b.artesia()
	await snap("BarApa")
	check(h.data.aromas.max()<100. and h.data.aromas.min()>0 and h.data.aromas.min()==h.data.aromas.max(),"water reduces each meter")
	var before=h.data.aromas.duplicate()
	b.hide()
	h.travel_to(Vector3(0,0,2.52),0.,-.106)
	h.test_fx(false)
	check(absf(h.test_mix[9]-before[9]*.01)<.00001,"F9 sees current levels")
	h.preview_key(KEY_C)
	check(h.test_mix.count(1.)==12 and h.data.aromas==before,"practice max leaves game unchanged")
	h.exit_fx()
	h.sober_up()
	h.data.shots=1
	h.data.shot_heat=15
	h.add_shot(1)
	var shot=h.data.aromas.duplicate()
	await h.details.consume("Apa")
	check(h.data.shots==1 and h.data.shot_heat==7 and h.data.aromas[8]<shot[8] and h.data.aromas[0]<shot[0],"water after a shot")
	await h.details.consume("Apa")
	check(h.data.shots==1 and h.alcohol_level()==0 and h.data.aromas.max()==0.,"sober, quest intact")
	h.queue_free()
	await process_frame
	await create_timer(.48).timeout
	print("METER errors ",errors)
	quit(errors)
