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

func tactics(cards,player):
	var best=-1
	var value=0.
	var before=h.me if player else h.rival
	var cap=h.own_cap if player else h.cap
	for id in cards:
		if id==29 or h.Tarot.reason(h,id,player)!="":continue
		var score=3.
		match id:
			0:score=6. if before>cap*.43 else 1.
			11,9,17,25,26:score=4.
			1,10:score=2.
		if not player:score=h.mind.tarot_score(score,id,h.rival,h.cap,h.me,h.own_cap)
		if score>value:
			value=score
			best=id
	return best

func game(seat,difficulty,up,index):
	games+=1
	var d=h.data
	var ai=h.mind
	h.legacy=h.Tarot.new_duel()
	h.me=21 if seat==2 else 0
	h.rival=9 if seat==2 else 0
	h.own_cap=h.resistance()
	h.cap=h.Book.rival_limit(d,seat)+(12 if difficulty==2 and seat in h.ORDER else 0)
	h.cork_guard=0
	h.foe_cork=0
	h.duel_tax=0
	h.hand=[]
	h.foe_hand=[]
	h.legacy.last_foe=-1
	ai.ian=difficulty==2
	ai.rng.seed=996+index
	var reflex=.22+randf()*.04 if expert else .245+randf()*.31
	for turn in 65:
		turns+=1
		h.reset_tarot()
		h.known=[]
		ai.aside.clear()
		ai.sync(100.*h.rival/maxi(1,h.cap),1.)
		h.duel_no=turn+1
		h.evolved=h.rival>h.cap*.55
		h.challenge_id=h.draw_rule()
		h.last_rule=h.challenge_id
		h.doses=[]
		h.table_ids=[]
		for n in h.cup_count():
			var drink=d.unlocked.pick_random()
			h.table_ids.append(drink)
			h.doses.append(h.value_for(drink))
		if h.challenge_id in [4,5,6]:
			h.doses[randi()%h.doses.size()]=0
			h.water=h.R.WATER[h.challenge_id]
		if expert:
			# Upper bound scenario, tracking every cup through the shuffle.
			h.known=h.available()
			ai.observe_cups(h.doses,range(h.doses.size()),h.evolved)
		h.reveal_idx=h.doses.find(0)
		var stage=mini(2,floori(3.*h.rival/h.cap))
		var limit=[.455,.365,.251][difficulty]
		var window=windows[stage].pick_random()
		var help=.004*(d.level-1)+.035*h.talent(1)+h.power(6)*.001+(.25 if 1 in d.pages else .0)-(.1 if h.challenge_id==1 else .0)
		h.last_win=window>0 and reflex+randf_range(-.065,.065)<maxf(limit,window+help-.086*pow(float(h.me)/h.own_cap,2))
		if h.last_win and h.power(3)>0:h.reveal_water(h.power(3))
		var blocked=h.foe_cork>0 if h.last_win else h.cork_guard>0
		if blocked:
			if h.last_win:h.foe_cork-=1
			else:h.cork_guard-=1
		elif not h.last_win:
			h.foe_bias=[3,0,0,4,5,5,4,3][seat]+int(h.evolved)
			if seat in [1,7]:h.foe_def=3
		var cards=h.hand if h.last_win else h.foe_hand
		var actions=d.slots if h.last_win else (2 if seat in [3,4,5,6,7] else 1)
		var avoid=[]
		for j in (0 if blocked else actions):
			var id=tactics(cards,h.last_win)
			if id<0:break
			cards.erase(id)
			if h.last_win:
				var list=h.available()
				list.shuffle()
				var aims=list.slice(0,h.Tarot.count(h,id))
				if id in [6,27]:avoid.append_array(aims)
				h.Tarot.apply(h,id,aims[0] if aims else -1,true,aims)
				if id==12 or id==1:h.known.append(aims[0])
			else:h.Tarot.play_enemy(h,id,h.available())
		var available=h.available()
		var bot=-1
		if not h.last_win:
			bot=h.Tarot.preferred(h)
			available.erase(bot)
		var safe=available.filter(func(i):return i not in avoid)
		var mine=(safe if safe else available).pick_random()
		for q in h.known:
			if q in available and (mine not in h.known or h.doses[q]<h.doses[mine]):mine=q
		available.erase(mine)
		if bot<0:bot=available.pick_random()
		var v=h.take_value(bot,false)
		if h.last_win and not blocked and h.doses[bot]>0:v+=h.palm_bonus()*h.Tarot.reserve_attack(h.legacy,1)
		if not h.last_win and not blocked:h.foe_bias*=h.Tarot.reserve_attack(h.legacy,0)
		h.me=maxi(0,h.me+h.my_dose(mine))+h.enemy_after+h.legacy.curse[0].pop_front()
		h.rival=maxi(0,h.rival+h.L.dose(v,seat))+h.rage+h.legacy.curse[1].pop_front()
		for c in h.legacy.curse:c.append(0)
		if h.me>=h.own_cap or h.rival>=h.cap:
			return h.rival>=h.cap and (h.me<h.own_cap or h.last_win)
		h.enemy_draw(bot)
		if h.doses[mine]>0:
			if h.hand.size()>=d.slots:h.hand.pop_front()
			h.hand.append(h.Book.draw(h.table_ids[mine],h.NEW.unlocked,randf()))
	return h.me*h.cap<h.rival*h.own_cap

# A snapshot after each prior win. No free card ranks, inherited balances
# between samples, endlessly repeated bets, or invisible XP.
func prepare_route(step,difficulty,up):
	h.data=h.NEW.duplicate(true)
	var d=h.data
	d.hard=difficulty>0
	d.ian=difficulty==2
	h.Bank.next_day(d)
	for day in step:
		var id=Order[day]
		if up:d.purse.task=0 if d.purse.task==-1 else d.purse.task
		var xp=h.Bank.bonus_xp(d,id,true,false)
		d.coins+=h.Bank.collect(d,id,true,false)
		h.Book.win(d,id!=7,0,xp)
		if day<5:d.day+=1
		if id==6:d.unlocked.append(21)
		if id==7:d.unlocked.append(22)
		h.Bank.next_day(d)
		if not up:continue
		if day==5:
			d.pages=[0,1,2]
			d.unlocked.append(29)
		var plan=[
			["slots", "art", 0,0,11],
			[0,"art",11],
			["slots", 6,6,6],
			[11,"art",24,24,24],
			[25,25,25,"art",26,26],
			[26,"art",27,27],
			[27,"art",28,28,28]]
		for action in plan[day]:
			var cash=d.coins-(100 if d.day>=5 else 0)
			var cost=0
			var points=h.Book.XP_UPGRADE
			if action is String and action=="slots":
				cost=h.Book.slot_price(d)
				if not cost or cash<cost:continue
				d.slots+=1
			elif action is String and action=="art":
				var rank=d.paintings.get(0,0)
				cost=h.Book.art_price(0,rank)
				if cash<cost:continue
				d.paintings[0]=rank+1
			elif action not in d.unlocked:
				cost=h.drink_price(action)
				if cash<cost or action>=21:continue
				d.unlocked.append(action)
				points=0
			else:
				cost=h.Book.card_price(d,action)
				if not cost or cash<cost:continue
				if h.rank_of(action)==3:
					if not h.Book.take_path(d,action,1):continue
				else:d.card_levels[action]=h.rank_of(action)+1
				points=h.Book.XP_CARD
			d.coins-=cost
			h.Book.grant_xp(d,points)
		assert(d.coins>=0)

func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.set_process(false)
	h.set_physics_process(false)
	h.save_enabled=false
	h.mute=true
	h.quick_cup=false
	out.append("Dificultate,Adversar,Dueluri per profil,Fără investiții,Cu investiții")
	expert="--expert" in OS.get_cmdline_user_args()
	for difficulty in (1 if expert else 3):
		var totals=[0,0]
		for step in Order.size():
			if expert and step<6:continue
			var seat=Order[step]
			sample(seat,difficulty)
			var wins=[0,0]
			for up in (1 if expert else 2):
				prepare_route(step,difficulty,up)
				var initial=h.data.duplicate(true)
				if difficulty==0:print("Budget ",step," ",up," level ",initial.level,"+",initial.xp," coins ",initial.coins)
				h.seats[0]=seat
				h.secret_fight=seat in [4,5,7]
				h.mind.setup(seat,32,40,initial.hard)
				h.mind.meet({},518)
				for n in Count:
					h.data=initial.duplicate(true)
					seed(418+step*32768+n)
					if game(seat,difficulty,up,n):wins[up]+=1
				if expert:print(h.CAST_NAMES[seat]," expert ",wins[up],"/",Count)
				totals[up]+=wins[up]
			out.append("%s,%s,%d,%d,%d"%[Editions[difficulty],h.CAST_NAMES[seat],Count,wins[0],wins[1]])
			await process_frame
		if not expert:print(Editions[difficulty]," /10000 ",totals)
	if expert:
		h.queue_free()
		await process_frame
		quit()
		return
	var file=FileAccess.open("res://Atelier/Mostenire/dueluri-xp.csv",FileAccess.WRITE)
	file.store_string("\n".join(out)+"\n")
	file.close()
	print("DUELS ",games," TURNS ",turns)
	h.queue_free()
	await process_frame
	quit()
