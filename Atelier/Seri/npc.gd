extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
func picture(name):
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Seri/"+name+".jpg",.95)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.start(true)
	h.dialog.hide()
	h.theatre.hide()
	h.game_view=true
	h.mode="resolution"
	h.quick_cup=false
	h.cap=100
	await create_timer(.8).timeout
	for id in h.CAST_NAMES.size():
		h.seats[0]=id
		h.actor.sprite_frames=h.cast_art[id]
		h.opponent=h.CAST_NAMES[id]
		h.reaction_step=0
		for i in 3:
			h.rival=[27,58,87][i]
			h.react_to_glass()
			var text=h.hud.get_node("Replica").text
			check(h.reaction_step==i+1 and text.ends_with(h.TIPSY[id][i]),text)
			await create_timer(.13).timeout
		h.table_fx.burst("Încă o rundă",1)
		await create_timer(1.38).timeout
	for id in [21,15,0]:
		h.motion=0 if id==21 else (1 if id==15 else 2)
		h.table_fx.cast_tarot(id,Vector2(385,495),Vector2(617,425),id==15)
		await create_timer(.65).timeout
		if id==21:await picture("Magie")
		await create_timer(.55).timeout
	h.game_view=false
	h.data.night_cap=100
	for i in h.GREETINGS.size():
		h.turns=[]
		for level in [27,58,85]:
			h.data.alcohol=level
			h.greet(i)
			h.greet(i)
		check(h.turns.size()==3 and h.turns[0][1]==h.GREETINGS[i][2],"greet "+str(i))
	h.data.alcohol=0
	check(h.arrival_line(10)=="","sober")
	h.data.alcohol=85
	check(h.arrival_line(10)==h.GREETINGS[10][2],"Mocan")
	print("24 table reactions, 33 greetings")
	for dose in [0,70]:
		var delays=[]
		for id in [0,6,3]:
			var ai=h.mind
			ai.setup(id,71131,dose)
			for round_id in 100:
				ai.split()
				for j in 10:
					ai.observe(0,Vector2i(j,0),0,1,dose>50)
					ai.observe(1,Vector2i(j,1),1,1,dose>50)
			delays.append(ai.stats.seconds/ai.stats.valid)
			print(h.CAST_NAMES[id]," dose ",dose," hits ",ai.stats.valid,"/1000 delay ",delays.back())
		check(delays[0]>delays[1] and delays[1]>delays[2],"balance")
	h.motion=0
	h.bar.travel()
	h.bar.play_dream(3)
	var g=h.bar.world.arcade
	g.waiting=false
	g.intro=0.
	g.think=2.
	g.manual_axis=true
	g.a.pos=Vector2(550,538)
	g.b.pos=Vector2(636,538)
	g.a.face=1
	g.b.face=-1
	g.b.move_id=g.PALM
	g.b.age=.228
	g.a.slip=.1
	g.advance(g.STEP)
	check(g.perfect>0. and g.a.damage==0 and g.a.cooldown<.4 and g.b.struck,"dodge")
	await create_timer(.21).timeout
	await picture("Eschiva")
	check(root.disable_3d and h.bar.screen.render_target_update_mode==SubViewport.UPDATE_DISABLED,"arcade")
	h.bar.wake()
	check(not root.disable_3d,"restore world")
	print("NPC errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.6).timeout
	quit(errors)
