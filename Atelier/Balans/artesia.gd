extends SceneTree
var h
var errors=0
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("FAIL ",msg)
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	seed(5432)
	h.start(true)
	h.select(0)
	await create_timer(.97).timeout
	check(h.doses.count(0)==0 and h.pending_water<0,"quick")
	await h.leave()
	h.fast_table()
	h.select(1)
	h.last_rule=-1
	var counts=[0,0,0,0,0,0,0,0,0,0,0]
	for k in 20000:
		var id=h.draw_rule()
		counts[id]+=1
		check(not (id in h.R.WATER and h.last_rule in h.R.WATER),"cooldown")
		h.last_rule=id
	var waters=counts[4]+counts[5]+counts[6]
	print("CHECK distribution ",counts," water ",waters,"/20000")
	check(waters>1900 and waters<2550,"frequency")
	for id in [4,5,6,0,1,2,7,3]:
		h.challenge_id=id
		h.layout_drinks()
		h.challenge_page()
		check(h.doses.count(0)==0 and h.wet==0 and not h.theatre.visible,"preview")
		check((h.pending_water>=0)==(id in h.R.WATER),"preview slot")
		var slot=h.pending_water
		check(h.choices.size()==2 and h.choices[0][0]=="Accept" and "Schimbă" in h.choices[1][0],"only two offer actions")
		h.challenge_page()
		check(h.pending_water==slot and h.doses.count(0)==0,"redraw without accepting")
	h.challenge_id=5
	h.layout_drinks()
	h.challenge_page()
	var before=h.data.coins
	var cost=h.price()
	h.select(1)
	check(h.data.coins==before-cost and h.challenge_id!=5 and not h.doses.has(0) and h.wet==0,"reroll")
	for accept in [false,true]:
		for id in [4,5,6]:
			h.challenge_id=id
			h.layout_drinks()
			h.challenge_page()
			var ids=h.table_ids.duplicate()
			var coins=h.data.coins
			if accept:h.select(0)
			else:h.lock_offer(false)
			check(h.table_ids==ids and h.data.coins==coins,"offer locked")
			await create_timer(2.12).timeout
			check(h.mode=="slap","start")
			check(h.doses.count(0)==int(accept) and h.wet==int(accept),"exact count")
			if accept:
				check(h.my_dose(h.reveal_idx)==-h.R.WATER[id],"reduction")
				if id==6:check(h.doses.count(15)==ids.size()-1,"fire")
			else:
				check(h.challenge_id==0 and not h.accepted_rule and h.reveal_idx==-1,"decline")
				for k in h.doses.size():check(h.doses[k]==h.value_for(h.table_ids[k]),"dry values")
			h.new_hand()
			if accept:check(h.pending_water<0,"next")
			check(h.doses.count(0)==0 and h.wet==0,"new hand")
	for boss in [5,4]:
		h.set_arena(true,boss)
		for id in range(11):
			h.challenge_id=id
			h.layout_drinks()
			check(not h.doses.has(0) and not h.wet,"secret")
	print("CHECK Artesia failures ",errors)
	h.queue_free()
	await create_timer(.42).timeout
	quit(int(errors>0))