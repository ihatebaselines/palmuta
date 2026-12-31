extends SceneTree
var h
var errors=0
var checks=0
var gui=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func check(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL ",msg)
		errors+=1

func cards():
	for id in 31:
		var texture=load(h.R.art(id))
		check(texture!=null and texture.get_width()>0,"art "+str(id))
		for variant in 5:
			h.reset_tarot()
			h.legacy=h.Tarot.new_duel()
			h.legacy.last_foe=1
			h.last_win=true
			h.me=80
			h.own_cap=140
			h.cap=180
			h.rival=40
			h.known=[]
			h.table_ids=range(6)
			h.doses=[13,8,2,6,9,10]
			h.data.coins=100
			h.hand=[]
			var rank=mini(4,variant+1)
			h.data.card_levels[id]=rank
			h.data.paths[id]=maxi(0,variant-2)
			var target_count=h.Tarot.count(h,id)
			var targets=range(target_count)
			var desc=h.effect(id)
			check(h.rank_of(id)==rank and desc!="","rank/desc "+str([id,rank]))
			check(h.Bank.sell(h.data,id)==[3,5,8,12][rank-1],"sale")
			check(h.Tarot.reason(h,id,true)=="","use "+str([id,variant]))
			h.Tarot.apply(h,id,targets[0] if targets else -1,true,targets)
			check(h.own_cap>=15 and h.me>=0 and h.data.coins>=0,"limits")
			match id:
				0:check(h.me==[60,60,60,55,30][variant] and h.own_cap==[132,134,136,140,125][variant],"carafe")
				6:
					check(target_count==[2,3,3,0,1][variant],"Bora targets")
					check(h.doses[0]==[22,25,28,25,38][variant],"Bora amount")
					check(h.doses[5]==(22 if variant==3 else 10),"Bora splash")
					h.shield=45
					check(h.my_dose(0)==(38 if variant==4 else 0),"poison bypass")
				10:
					check(h.known==[[2],[2,3],[2,3],[2,3,1],[2]][variant],"firefly "+str(h.known))
					if variant==2:check(h.doses[2]==0 and h.doses[3]==3,"firefly discount")
				12:check(h.doses[0]==[7,5,4,0,7][variant],"ice")
				13:check(h.extra and h.legacy.triple==(variant==3) and h.legacy.mirror==(variant==4),"party")
				23:check(h.hand==[1],"copy")
				24:check(h.Tarot.reserve_attack(h.legacy,1)==[2,3,4,3,6][variant],"wolf")
				25:check(h.cap==[165,162,159,150,159][variant],"anvil")
				26:check(h.legacy.curse[1].reduce(func(a,b):return a+b)==[12,15,18,30,24][variant],"curse")
				27:check(h.doses[0]==[26,30,34,39,26][variant],"overdose")
				28:check(h.data.coins==[115,118,121,128,136][variant],"note")
				29:check(h.legacy.options.size()==[3,4,5,5,4][variant] and 29 not in h.legacy.options,"draft")
				30:
					h.me=141
					h.Tarot.rescue(h)
					check(h.me==140-[1,4,8,20,8][variant],"rescue")
					h.me=141
					h.Tarot.rescue(h)
					check(h.me==141,"no repeated rescue")
	for n in range(3,7):
		for level in [1,2,3]:check(h.L.targets(6,level,0,n)==[[1,2,2],[2,2,2],[2,2,3],[2,3,3]][n-3][level-1],"rounding")
	for seat in 8:
		h.seats[0]=seat
		h.mind.setup(seat,1001,55)
		for id in 31:
			h.reset_tarot()
			h.last_win=false
			h.me=40
			h.rival=80
			h.cap=140
			h.own_cap=150
			h.doses=[4,5,10,9,2,0]
			h.table_ids=range(6)
			h.mind.aside.clear()
			if h.Tarot.reason(h,id,false)!="":continue
			var pick=h.Tarot.play_enemy(h,id,h.available())
			check(pick in h.available() and pick!=h.imposed,"AI pick "+str([seat,id,pick]))
		check(h.L.dose(20,seat)==[18,19,20,15,14,13,17,15][seat],"tolerance")
	print("VARIANTS 155, AI seats 8")

func rewards():
	var d=h.NEW.duplicate(true)
	var sum=0
	for seat in [2,1,0,6,3,7,8,4,5]:
		sum+=h.Bank.collect(d,seat,true,false)
	check(sum==1050,"total")
	for value in [35,21,11,4,4]:
		check(h.Bank.collect(d,2,false,false)==value,"rematch")
	d.day+=1
	h.Bank.next_day(d)
	d.purse.task=3
	check(h.Bank.collect(d,2,false,false)==85 and d.purse.task==-2,"contract")
	check(h.Bank.collect(d,2,false,false)==21,"single payout")
	h.data=h.NEW.duplicate(true)
	h.data.day=5
	h.data.pages=[0,1,2]
	h.data.keys=["Purcar_invins","Petruț_invins"]
	h.data.somes=true
	h.Bank.restore(h.data)
	h.Bank.restore(h.data)
	for id in range(23,31):check(h.data.unlocked.count(id)==1,"old save unlock "+str(id))
	h.data.coins=120
	h.data.card_levels[0]=3
	h.evolve_card(0,1)
	check(h.rank_of(0)==3,"level gate")
	h.data.level=5
	h.evolve_card(0,2)
	h.evolve_card(0,1)
	check(h.rank_of(0)==4 and h.L.branch(h.data,0)==2 and h.data.coins==60,"IV locking")
	h.data=h.NEW.duplicate(true)
	h.read_save()
	check(h.rank_of(0)==4 and h.L.branch(h.data,0)==2 and h.data.coins==60 and "legend" in h.data.badges,"reload")
	for i in 31:h.Ledger.record(h.data,i)
	h.Ledger.update(h.data)
	check("all" in h.data.badges and "heirs" in h.data.badges,"album")

func photo(file,n=8):
	if not gui:return
	for i in n:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://Atelier/Mostenire/"+file+".jpg"),.9)

func go():
	seed(104)
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	gui=DisplayServer.get_name()!="headless"
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	var temp="user://mostenire_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	h.profile=temp
	h.save_enabled=true
	TranslationServer.set_locale("ro")
	h.data.unlocked=range(31)
	h.data.day=5
	h.data.slots=6
	cards()
	rewards()
	h.data.unlocked=range(31)
	h.data.slots=6
	h.person="Ancuta"
	h.seat_guests(0)
	check(h.rare_bottles.size()==0,"no meshes before first use")
	var start=Time.get_ticks_usec()
	var memory=Performance.get_monitor(Performance.MEMORY_STATIC)
	var triangles=0
	for id in range(23,31):
		var mesh=h.bottle_at(id).mesh
		for surface in mesh.get_surface_count():
			triangles+=mesh.surface_get_array_index_len(surface)/3
	print("MESHES ",h.rare_bottles.size()," triangles ",triangles," build_us ",Time.get_ticks_usec()-start," static_delta_bytes ",Performance.get_monitor(Performance.MEMORY_STATIC)-memory)
	var cached=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	for repeat in 100:
		for id in range(23,31):h.bottle_at(id)
	check(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)==cached,"stable resource count after 800 previews")
	for id in range(23,31):
		h.catalogue(id)
		var b=h.bottle_at(id)
		check(b.visible and b.mesh.get_surface_count()>=4 and b.mesh.get_aabb().size.y>.30,"model "+str(id))
		check(b==h.bottle_at(id),"cache")
		if id==28:await photo("malibu",55)
		if id==27:await photo("bora",32)
		h.hide_bottle()
		check(not b.visible,"hide")
	h.conversation("Ancuta")
	h.Bank.desk(h)
	await photo("registru",35)
	h.Bank.opponents(h,0)
	h.cinematic=false
	h.data.card_levels[6]=3
	h.data.played.append(6)
	h.paths_menu(6)
	await photo("alegere",38)
	h.album.open()
	await photo("album",66)
	h.album.switch_leaf()
	await photo("realizari",40)
	h.album.hide()
	h.data.card_levels[30]=4
	h.data.paths[30]=2
	h.hand=[0,6,28,30]
	h.last_win=true
	h.tarot_limit=6
	h.open_hand()
	await photo("evantai",42)
	await h.table_fx.cast_tarot(30,Vector2(100,250),Vector2(810,500),false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	h.queue_free()
	for i in 10:await process_frame
	print("MOSTENIRE ",checks," checks, ",errors," failures")
	quit(errors)
