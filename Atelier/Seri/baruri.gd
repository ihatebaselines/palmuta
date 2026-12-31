extends SceneTree
var errors=0

func check(ok,note):
	if not ok:
		errors+=1
		print("FAIL ",note)

func _initialize():
	call_deferred("test")

func test():
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.data=h.NEW.duplicate(true)
	h.save_enabled=false
	h.data.unlocked.append(21)
	h.data.coins=260
	var combos={}
	for k in 23:
		h.data.aromas.fill(0.)
		h.remember_glass(k)
		check(h.data.aromas.count(0.)==11,"single effect "+str(k))
		var sig=str(h.data.aromas)
		check(not combos.has(sig),"duplicate "+str(k))
		combos[sig]=true
	h.data.aromas.fill(0.)
	var b=h.bar
	b.travel()
	await create_timer(.62).timeout
	check(h.mode=="bar","travel")
	for order in [[0,1,15],[21],[1]]:
		var prev=h.data.aromas.duplicate()
		var old=h.data.alcohol
		var money=h.data.coins
		for k in order:b.pick(k)
		check(b.selection==order,"selection")
		var price=b.cost()
		b.serve()
		b.dream_id=-1
		await create_timer(2.84).timeout
		var v=h.data.aromas
		print(order," -> ",v)
		check(h.mode=="bar" and h.data.alcohol>old and h.data.coins==money-price,"served")
		check(v[0]>0 and v[3]>0 and v[6]>0,"first three")
		if order.size()==3:check(v[5]==0,"no gold")
		else:check(v[5]>0,"gold")
		if order==[1]:
			check(v[3]>prev[3],"repeat")
			for k in [0,5,6]:check(v[k]==prev[k],"preserve "+str(k))
	h.data.shots=3
	for n in 3:h.add_shot(n+1)
	h.mix_lenses()
	var first=[h.mix_a,h.mix_b]
	h.t+=39.
	h.mix_lenses()
	check(first==[h.mix_a,h.mix_b],"cycle")
	h.clear_head()
	check(h.data.aromas.max()==0.,"clear")
	b.chance.seed=51
	var dreams=0
	for k in 10000:
		var target=b.destination()
		check(target in [2,-1],"destination")
		dreams+=int(target==2)
	check(dreams>1300 and dreams<1700,"rate")
	print("BAR distinct ",combos.size()," C1 ",dreams,"/10000 errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.55).timeout
	quit(int(errors>0))
