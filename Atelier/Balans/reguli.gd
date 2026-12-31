extends SceneTree
const W=preload("res://Han/razboi.gd")
var err=0
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	for rank in W.TRIES:
		var w=W.new()
		w.piles=[[Vector2i(rank,0),Vector2i(1,2)],[]]
		for i in 6:w.piles[1].append(Vector2i(i+1,0))
		w.flip()
		for n in W.TRIES[rank]:
			check(w.turn==1 and w.attempts==W.TRIES[rank]-n and w.due==-1,"counter")
			w.flip()
		check(w.due==0 and w.flip()==null,"won")
		var suffix=w.center.duplicate()
		w.award(0)
		check(w.piles[0].slice(1)==suffix,"bottom in revealed order")
	var v=W.new()
	v.piles=[[Vector2i(11,0),Vector2i(5,2),Vector2i(2,1)],[Vector2i(3,0),Vector2i(10,0),Vector2i(4,3)]]
	for n in 3:v.flip()
	check(v.turn==0 and v.claimant==1 and v.attempts==2 and v.due==-1,"queen then jack")
	for enabled in [true,false]:
		var s=W.new()
		s.piles=[[Vector2i(6,0),Vector2i(6,1)],[Vector2i(0,0),Vector2i(7,3)]]
		for i in 3:s.flip(enabled)
		check(s.can_hit==enabled and s.due==1,"7-A-7 before automatic take")
	for winner in 2:
		var rng=RandomNumberGenerator.new()
		rng.seed=1234
		var w=W.new()
		w.shuffle_all(rng)
		var unique={}
		for i in 2:
			for c in w.piles[i]:unique[c]=true
		check(unique.size()==52,"complete")
		w.center=w.piles[1-winner].duplicate()
		w.piles[1-winner].clear()
		w.award(winner)
		check(w.piles[winner].size()==52 and w.jackpot and w.remaining==2,"full deck")
		check(w.bonus()==winner and not w.split and w.remaining==1,"bonus one")
		check(w.bonus()==winner and w.split and w.remaining==0,"bonus two")
		w.shuffle_all(rng)
		check(w.leader==winner and w.turn==winner and w.piles[winner].size()==26,"redeal")
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.start(true)
	h.prime_scores(false)
	check(h.me==21 and h.rival==9 and h.cap==60,"day 1")
	h.foe_bias=120
	for duel in [1,12]:
		h.duel_no=duel
		for i in h.DRINKS.size():
			h.challenge_id=0
			var base=h.value_for(i)
			for k in range(11):
				h.challenge_id=k
				var x=h.value_for(i)
				var limit=30 if k in [2,8,9] else 15
				check(0<x and x<=limit,"drink "+str(i))
				if k in [2,8,9]:check(x==[base*2,base+5,base+9][[2,8,9].find(k)],"bonus")
				h.doses=[x]
				check(h.my_dose(0)<=limit,"after attack")
	print("CHECK 52 cards, four courts, sandwich, exclusive tarot, caps and opening. Errors ",err)
	h.queue_free()
	await create_timer(.8).timeout
	quit(err)