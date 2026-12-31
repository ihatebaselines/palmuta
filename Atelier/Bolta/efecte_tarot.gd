extends SceneTree

var h
var errors=0
var checks=0
var baseline

func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")

func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",msg)

func snap(tag):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+tag+".jpg",.96)

func until(test,msg):
	for f in 360:
		if test.call():return
		await process_frame
	check(false,msg+"   "+str([h.mode,h.phase,h.me,h.rival]))

func setup(player):
	h.table_fx.dismiss()
	h.dialog.hide()
	h.reading.hide()
	h.picks.hide()
	h.noroc.clear()
	h.legacy=h.Tarot.new_duel()
	h.legacy.last_foe=9
	h.legacy.last_player=11
	h.reset_tarot()
	h.data=baseline.duplicate(true)
	h.data.unlocked=[0,1,11,6,9,10]
	h.data.coins=40
	h.hand=[]
	h.foe_hand=[]
	h.known=[]
	h.mind.aside={}
	h.mind.ian=true
	h.cork_guard=0
	h.foe_cork=0
	h.foe_coins=6
	h.tarot_limit=2
	h.last_win=player
	h.quick_cup=false
	h.fan_only=false
	h.overflow=false
	h.mode="resolution"
	h.phase="resolve"
	h.me=70 if player else 20
	h.rival=20 if player else 70
	h.data.alcohol=h.me
	h.own_cap=100
	h.duel_tax=0
	h.cap=100
	h.challenge_id=0
	h.water=10
	h.table_ids=[6,9,10]
	h.doses=[4,8,12]
	h.redraw_tray(3)
	h.refresh_meter()

func all_effects():
	for side in [true,false]:
		for p in (3 if side else 1):
			for id in h.R.TITLES.size():
				setup(side)
				h.data.card_levels[id]=p+1
				var msg=h.R.TITLES[id]+" / "+str([side,p+1])
				check(h.Tarot.reason(h,id,side)=="",msg+" valid")
				if id==1:h.doses[1]=4
				if id==8:
					h.known=[0,1,2]
					h.mind.aside={0:4,1:8,2:12}
				if id==6:h.doses[0]=0
				h.Tarot.apply(h,id,0 if id in h.R.TARGETED else -1,side)
				var mask=h.known if side else h.mind.aside.keys()
				var value=h.me if side else h.rival
				var opponent=h.rival if side else h.me
				var guard=h.shield if side else h.foe_def
				var after=h.rage if side else h.enemy_after
				var coins=(h.data.coins-40) if side else (h.foe_coins-6)
				var tax=h.Book.penalty(id,p+1) if value<70 else 0
				check((h.own_cap if side else h.cap)==100-tax,msg+" limit")
				match id:
					0:check(value==50,msg)
					1:check(0 in mask and 1 in mask and mask.size()==mini(2+p,3),msg)
					2:check(0 in mask and mask.size()==1+p,msg)
					3:check(value==58-3*p,msg)
					4:check(h.doses[0]==-1 and not h.tray[0].visible and coins==3*p,msg)
					5:check((h.forced if side else h.imposed)==0 and h.gift_strength==p*2,msg)
					6:check(h.doses[0]==9+3*p and h.reveal_idx==-1,msg)
					7:check(h.take_value(0,side)==0 and value==70-3*p,msg)
					8:
						check(h.doses!=[4,8,12] and mask.size()==p and h.mind.aside.is_empty(),msg)
						for n in 3:check(h.doses[n]=={6:4,9:8,10:12}[h.table_ids[n]],"bottle follows dose")
					9:check(after==7+3*p,msg)
					10:check(0 in mask and mask.size()<=2,msg)
					11:check(guard==8+3*p,msg)
					12:check(h.doses[0]==[2,2,1][p],msg)
					13:check((h.extra if side else h.double_player) and h.double_guard==4*p,msg)
					14:check(2 in mask and mask.size()==1+p,msg)
					15:check(mask.size()==3 and coins==-6+3*p,msg)
					16:check(value==45-3*p and opponent==45+3*p,msg)
					17:check((h.cork_guard if side else h.foe_cork)==1 and value==70-2*p,msg)
					18:check(coins==4+3*p,msg)
					19:check(value==45,msg)
					20:check(value==58-3*p and opponent==32+3*p,msg)
					21:check(after==4+p and guard==5+2*p,msg)
					22:check(value==66-p and after==5+2*p,msg)
	print("Effects checked for 31 cards at ranks I–III and 31 rival cards")

func rival_cards():
	for id in h.R.TITLES.size():
		setup(false)
		h.foe_hand=[id]
		var taken=await h.enemy_tarot()
		var msg="rival "+h.R.TITLES[id]
		check(h.foe_hand.size()==int(id in [23,29]) and taken in h.available(),msg)
		match id:
			1,2,10,14:check(h.mind.aside.size()==1 and not h.known,msg+" private")
			4:check(h.available().size()==2,msg+" spare")
			5:check(h.imposed!=taken and h.imposed>=0,msg+" imposed")
			6:check(taken not in h.legacy.spikes and h.legacy.spikes.size()==1,msg+" spiked")
			7:check(h.safe==taken,msg+" safe")
			12:check(h.doses[taken]==[2,4,6][taken],msg+" ice")
			15:check(taken==0 and h.foe_coins==0,msg+" bought")
		if errors:return

func player_cards():
	for id in h.R.TITLES.size():
		setup(true)
		h.hand=[id]
		h.tarot_page(true)
		h.inspect_card(0)
		h.select(0)
		if h.Tarot.count(h,id)>0:
			await until(func():return h.mode=="aim","target "+str(id))
			h.request_cup(1)
			h.request_cup(1)
		if id in [23,29]:
			await until(func():return h.cast==1,"draft "+str(id))
			if id==29:h.read_page(h.legacy.options[0])
			check(h.hand.size()==1 and h.hand[0]!=id,"replacement card")
			continue
		await until(func():return h.mode=="pour","pour "+str(id))
		check(h.hand.is_empty() and h.cast==1,"played exactly once "+h.R.TITLES[id])
		if errors:return

func force_rival(id):
	setup(false)
	h.mode="slap"
	h.foe_hand=[id]
	h.doses=[4,6,8]
	h.mind.aside={0:4,1:6,2:8}
	h.rival=30
	await h.finish_slap(false,"privilege")
	await until(func():return h.mode=="pour","rival card "+str(id))
	check(h.noroc.first==0 and h.available()==[1,2],"reserved first")

func double_round():
	await force_rival(13)
	check(h.double_player and h.first_pick==-1,"choosing two cups")
	h.request_cup(1)
	await until(func():return h.mode=="pour","second selection")
	check(h.first_pick==1 and h.picks.get_child(1).disabled and h.picks.get_child(2).visible,"first locked")
	h.request_cup(1)
	h.pour(1)
	check(h.mode=="pour" and h.me==20 and h.rival==30,"no double click")
	await create_timer(.45).timeout
	await snap("PentruDoi")
	h.cancel_target()
	await until(func():return h.mode=="pour","redo")
	check(h.first_pick==-1 and h.can_drink(1),"back restores first")
	h.request_cup(2)
	await until(func():return h.mode=="pour","reversed")
	h.request_cup(1)
	await create_timer(.45).timeout
	check(h.phase=="drink_check" and h.me==20 and h.rival==30,"preview only")
	await snap("DouaCesti")
	var bias=h.foe_bias
	h.select(0)
	await until(func():return h.phase=="recap","recap for two")
	check(h.me==34+bias and h.rival==34,"two doses, one attack "+str([h.me,h.rival,bias]))
	check(h.hand==[10,9] and h.foe_hand==[6] and h.data.totals.cups==2,"two rewards in order")
	check(h.doses==[-1,-1,-1] and h.noroc.first==-1,"empty tray")
	check(h.recap_draws==[load(h.R.art(10)),load(h.R.art(9))] and h.recap_cups.contains("#3") and h.recap_cups.contains("#2"),"both rewards visible")
	await create_timer(.48).timeout
	await snap("DubluRezultat")
	await force_rival(5)
	check(h.imposed==2 and not h.can_drink(1) and h.can_drink(2),"forced target")
	h.request_cup(1)
	check(h.mode=="pour","can't pick other cup")
	await create_timer(.36).timeout
	await snap("SchimbTura")
	h.request_cup(2)
	h.select(0)
	await until(func():return h.phase=="recap","forced recap")
	check(h.doses==[-1,6,-1] and h.hand==[10],"imposed drink consumed")

func combinations():
	setup(true)
	h.doses=[30,8,0]
	h.hand=[6,12]
	h.known=[0,2]
	h.tarot_page(true)
	h.inspect_card(0)
	h.select(0)
	await until(func():return h.mode=="aim","choose to spike")
	h.request_cup(0)
	check(h.mode=="aim" and h.hand==[6,12] and h.cast==0,"known full cup retains card")
	h.cancel_target()
	h.inspect_card(1)
	h.select(0)
	await until(func():return h.mode=="aim","choose to dilute")
	h.request_cup(2)
	check(h.mode=="aim" and h.hand==[6,12] and h.cast==0,"known water retains ice")
	h.request_cup(1)
	await until(func():return h.mode=="dialog" and h.cast==1,"ice on real drink")
	check(h.hand==[6] and h.doses==[30,4,0],"ice exactly once")
	setup(false)
	h.doses=[0,8,12]
	h.mind.aside={0:0,1:8,2:12}
	h.foe_hand=[12]
	var iced=await h.enemy_tarot()
	check(iced==1 and h.doses[1]==4,"rival avoids known water with ice")
	setup(true)
	h.me=20
	h.hand=[13]
	h.tarot_page(true)
	h.inspect_card(0)
	h.select(0)
	await until(func():return h.mode=="pour","cast for two")
	h.doses=[4,0,12]
	h.mind.aside={1:0,2:12}
	await h.pour(0)
	check(h.foe_hand==[10] and h.rival==20-10+12+h.palm_bonus(),"second gets first alcohol bonus")
	check(h.doses.count(-1)==3 and h.me==24,"rival consumes both")
	setup(false)
	h.doses=[8,0,7]
	h.double_player=true
	h.first_pick=0
	h.me=1
	await h.choose_cup()
	await h.pour(1)
	check(h.me==0 and h.data.totals.water_ml==100 and h.hand==[6],"second water reduces current total")
	setup(false)
	h.enemy_after=7
	h.doses[1]=0
	await h.choose_cup()
	await h.pour(1)
	check(h.me==17 and not h.hand,"after-drink bonus even for water")
	setup(false)
	h.foe_cork=1
	h.hand=[2]
	h.mode="slap"
	await h.finish_slap(true,"privilege")
	await until(func():return h.mode=="pour","enemy cork")
	check(h.foe_cork==0 and h.block and h.tarot_limit==0,"rival blocks tarot")
	h.mind.aside={1:8,2:12}
	await h.pour(0)
	check(h.rival==78,"cork cancels palm bonus")
	setup(false)
	h.cork_guard=1
	h.mode="slap"
	h.foe_hand=[13]
	await h.finish_slap(false,"privilege")
	await until(func():return h.mode=="pour","cork")
	check(h.cork_guard==0 and h.block and h.foe_hand==[13] and not h.double_player,"player cork")
	setup(true)
	h.doses[2]=-1
	h.hand=[13,4]
	h.tarot_page(true)
	h.inspect_card(0)
	h.activate_card()
	check(h.buttons[0].disabled and h.mode=="dialog" and h.hand==[13,4],"two cups left")
	h.inspect_card(1)
	h.activate_card()
	check(h.buttons[0].disabled and h.mode=="dialog" and h.hand==[13,4],"cannot break a required cup")
	setup(true)
	h.me=20
	h.hand=[21,13]
	h.tarot_page(true)
	h.inspect_card(0)
	h.select(0)
	await until(func():return h.mode=="dialog" and h.cast==1,"first in combo")
	h.inspect_card(0)
	h.select(0)
	await until(func():return h.mode=="pour","combo")
	await h.pour(0)
	check(h.me==20 and h.rival==20+8+12+h.palm_bonus()+4 and h.foe_hand.size()==2,"guard + after + two")
	setup(false)
	h.double_player=true
	h.first_pick=0
	h.hand=[2,3]
	await h.choose_cup()
	h.pour(1)
	await until(func():return h.overflow and h.earned==6,"first overflow")
	h.sell_card(-1)
	await until(func():return h.overflow and h.earned==9,"second overflow")
	h.sell_card(0)
	await until(func():return h.phase=="recap","overflow recap")
	check(h.hand==[9,3] and h.data.coins==46 and h.data.totals.cups==2,"two exchanges")
	h.reset_tarot()
	check(h.first_pick==-1 and not h.double_player and h.imposed==-1 and not h.extra and not h.enemy_after,"clean next hand")

func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.save_enabled=false
	h.skip_sound=true
	h.data=h.NEW.duplicate(true)
	h.motion=2
	h.start(true)
	await create_timer(.8).timeout
	h.challenge()
	h.table_fx.dismiss()
	h.challenge_id=0
	h.layout_drinks()
	h.lock_offer(true)
	await create_timer(4.5).timeout
	h.cards.hide()
	seed(525)
	baseline=h.data.duplicate(true)
	all_effects()
	await double_round()
	await combinations()
	await rival_cards()
	await player_cards()
	print("TAROT ",checks," checks, errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit(errors)
