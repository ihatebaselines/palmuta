extends SceneTree
# Seeded hand simulation and exact comparison with the previous probability calculation.
const Mind=preload("res://Han/AI/jucator.gd")
const Deck=preload("res://Han/razboi.gd")
const D=preload("res://Han/AI/tipare.gd")
const NAMES=["Nicu","Robi","Matei","Bora","Purcar","Petruț","Cipri","Mocan"]
var errors=0
var checked=0

func check(ok,msg):
	if not ok:
		if errors<6:printerr("FAIL ",msg)
		errors+=1

func reference(ai,side,mask):
	if ai.last.is_empty():return 0.
	var known=ai.visible[side][0] if ai.visible[side] else -1
	var counts=[]
	counts.resize(13)
	counts.fill(4)
	for rank in ai.removed.values():counts[rank]=maxi(0,counts[rank]-1)
	var mass=0.
	var success=0.
	for rank in 13:
		var w=counts[rank]+.2
		if known>=0:w=40. if known==rank else .2
		ai.last.append(Vector2i(rank,0))
		if D.detect(ai.last,mask):success+=w
		ai.last.pop_back()
		mass+=w
	return success/mass

func predictor():
	var ai=Mind.new()
	var rng=RandomNumberGenerator.new()
	rng.seed=5002
	ai.setup(4,981,64)
	for i in 1900:
		if i%152==0:ai.split()
		if i%11==0:ai.capture(i%2)
		var side=rng.randi_range(0,1)
		var card=Vector2i(rng.randi_range(0,12),rng.randi_range(0,3))
		ai.observe(side,card,0,3,false)
		for mask in [0,1,2,3,7,28,63]:
			var actual=ai.chance_before(side,mask)
			check(absf(actual-reference(ai,side,mask))<.0000001,"distribution "+str([i,mask]))
			checked+=1
	var before=[]
	var after=[]
	for run in 5:
		var start=Time.get_ticks_usec()
		var old=0.
		var fresh=0.
		for i in 10000:old+=reference(ai,i%2,3)
		before.append(Time.get_ticks_usec()-start)
		start=Time.get_ticks_usec()
		for i in 10000:fresh+=ai.chance_before(i%2,3)
		after.append(Time.get_ticks_usec()-start)
		check(is_equal_approx(old,fresh),"benchmark equivalence")
	before.sort()
	after.sort()
	print("PREDICTOR ",checked," comparisons, median usec for 10k calls ",before[2]," -> ",after[2])

func traits():
	var styles={}
	for id in 8:
		var ai=Mind.new()
		ai.setup(id,442)
		ai.meet({},993)
		var m=ai.memory
		styles[m.remark(false)]=true
		check(m.remark(true)!=m.remark(false),"localized")
		check(m.anticipation(1,false)>=0. and m.anticipation(2,true)<.11,"reaction bounds")
		var base=m.chance()
		var state=ai.rng.state
		for i in 5:
			m.press(i,.30,true,1)
			m.hand_result(0)
			m.tarot(5)
			m.attempt(i+5.,true,true)
			m.press(i+5.23,.23,false,0)
		check(m.chance()>base and m.chance()<=.36,"learn "+str(id))
		check(ai.rng.state==state,"separate bluff RNG")
		var book={}
		m.finish(book,true,1)
		m.finish(book,true,1)
		check(book.hall.bit==5 and book.hall.tarots==5 and book.hall.hands==5,"single contribution")
		ai.meet(book,7)
		check("tarot" in m.remark(false),"last play remembered")
		m.finish(book,false,1)
		check(is_equal_approx(book.hall.bit,3.) and is_equal_approx(book.hall.tarots,3.),"old observations not repeated")
	check(styles.size()==8,"eight voices")
	var bot=Mind.new()
	var hall={"hall":{"sum":9.,"n":10.,"bit":8.,"baits":9.,"tarots":5.,"hands":7.}}
	bot.setup(1,151)
	bot.meet(hall,31)
	check(bot.memory.gullible()>.4 and bot.memory.tactic(13)>bot.memory.tactic(11),"Robi punishes bait")
	bot.setup(4,151)
	bot.meet(hall,31)
	bot.memory.tarot(9)
	check(bot.memory.tactic(11)>bot.memory.tactic(6),"Purcar counters attacks")
	bot.memory.tarot(11)
	check(bot.memory.tactic(6)>bot.memory.tactic(11),"Purcar counters shields")
	bot.setup(0,151)
	bot.meet({},31)
	check(bot.memory.anticipation(1,false)>bot.memory.anticipation(2,false),"Nicu doubles")
	bot.setup(6,151)
	bot.meet({},31)
	check(bot.memory.anticipation(2,false)>bot.memory.anticipation(1,false),"Cipri sandwiches")

func simulate():
	var hands=0
	var decisions=0
	for id in 8:
		var results=[]
		for difficulty in 3:
			var ai=Mind.new()
			var deck=Deck.new()
			var rng=RandomNumberGenerator.new()
			rng.seed=1107
			var book={}
			var slaps=0
			var times=0.
			for i in 300:
				if i%10==0:
					ai.setup(id,717+i,i%81,difficulty>0)
					ai.ian=difficulty==2
					ai.meet(book,221+i)
				ai.split()
				deck.leader=i%2
				deck.shuffle_all(rng)
				for k in 52:
					var side=deck.turn
					var card=deck.flip()
					if card==null:break
					var choice=ai.observe(side,card,deck.pattern,3,i%81>=50)
					decisions+=1
					check(is_finite(choice[2]) and choice[2]>=.255,"reaction")
					check(choice[3]>.3 and choice[3]<=.97,"tempo")
					check(not choice[0] or deck.can_hit,"legal AI slap")
					if choice[0]:
						times+=maxf(choice[2],.251 if ai.ian else .365 if ai.hard else .425 if id==3 else .455)
						slaps+=1
					if deck.can_hit or deck.due>=0 or choice[1]:
						var elapsed=.35 if i%2 else .62
						var winner=deck.due
						if deck.can_hit:
							winner=int(choice[0] and choice[2]<elapsed)
							if winner==0:ai.memory.press(float(i),elapsed,true,deck.pattern)
						elif choice[1]:winner=0
						ai.feedback(winner,"slap" if deck.can_hit else "figure",elapsed,deck.can_hit)
						break
				hands+=1
				if i%10==9:ai.memory.finish(book,i%20==9,i)
			check(slaps>0,"active opponent")
			results.append(roundi(times*1000./maxi(slaps,1)))
		print(NAMES[id]," reaction ms, Easy / Hard / Ian ",results)
	print("SIM ",hands," hands, ",decisions," flips, ",errors," errors")

func _init():
	predictor()
	traits()
	simulate()
	quit(errors)
