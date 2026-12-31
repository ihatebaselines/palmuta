extends SceneTree
# Seeded model, not an automated human playthrough. Actual slaps are sampled from
# the deck and rival AI. Turns omit animation, persistence, rerolls and room events.
const Mind=preload("res://Han/AI/jucator.gd")
const War=preload("res://Han/razboi.gd")
const Order=[2,1,0,6,3,7,4,5]
const Count=1250
const Editions=["Ușor","Greu","Ian"]
var h
var windows=[]
var games=0
var turns=0
var out=[]
var expert=false
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func sample(seat,difficulty):
	var deck=War.new()
	var rng=RandomNumberGenerator.new()
	var bot=Mind.new()
	windows=[]
	for stage in 3:
		var list=[]
		for n in 192:
			var number=1874+n*129+seat*370
			rng.seed=number
			deck.leader=n%2
			deck.shuffle_all(rng)
			bot.setup(seat,number,stage*36,difficulty>0)
			bot.ian=difficulty==2
			bot.second_wind=bot.ian and stage==2
			bot.meet({},number+53)
			var delay=.46
			for i in 52:
				var side=deck.turn
				var c=deck.flip()
				if c==null:break
				var decision=bot.observe(side,c,deck.pattern,deck.patterns,stage==2)
				if deck.can_hit:
					delay=decision[2] if decision[0] else .99
					break
				if deck.due>=0 or decision[1]:
					delay=0. if deck.due==1 else 2.
					break
			list.append(delay)
		windows.append(list)

func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process(false)
	h.set_physics_process(false)
	h.save_enabled=false
	var sorted=[]
	for diff in 3:
		var times=[]
		for seat in 8:
			sample(seat,diff)
			times.append(windows)
		sorted.append(times)
	var drinks=[]
	for i in 31:drinks.append(h.potency(i))
	var config={"slaps":sorted,"dose":drinks,"limit":h.Book.LIMITS,"tolerance":h.L.TOLERANCE,"prize":h.Bank.PRIZES,"bonus":h.Bank.HAND_PRIZES,"minimum":h.R.MIN,"cost":h.COST,"palm":h.Pace.PALM,"sat":h.Pace.SATURATION,"shift":h.Pace.SHIFT,"floor":h.Pace.FLOOR,"ian":h.Rematch.EARLY_TOLERANCE,"ai_rank":h.L.AI_RANK,"sins":h.PRICES}
	var file=FileAccess.open("res://Atelier/Ian/esantion.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(config))
	file.close()
	print("SAMPLES ",3*8*3*192)
	h.queue_free()
	await process_frame
	quit()
