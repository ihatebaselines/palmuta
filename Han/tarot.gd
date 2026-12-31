extends RefCounted

const R=preload("res://Han/reguli.gd")
const Book=preload("res://Han/registru.gd")
const L=preload("res://Han/legende.gd")

static func level_of(h,id,player):
	return h.rank_of(id) if player else L.ai_rank(h.seats[0],float(h.rival)/h.cap)

static func path_of(h,id,player):
	if player:return L.branch(h.data,id)
	if level_of(h,id,false)<4:return 0
	return L.ai_path(id,float(h.rival)/h.cap)

static func count(h,id):
	return L.targets(id,h.rank_of(id),path_of(h,id,true),h.available().size())

static func reason(h,id,player):
	var level=level_of(h,id,player)
	var path=path_of(h,id,player)
	var value=h.me if player else h.rival
	var other=h.rival if player else h.me
	var limit=h.own_cap if player else h.cap
	var coins=h.data.coins if player else h.foe_coins
	var minimum=h.needs(id) if player else Book.min_value(id,level)
	if player and not h.last_win:return "Trebuie să câștigi palma."
	if value<minimum:return "Alcoolemie necesară    %d / %d"%[value,minimum]
	if Book.penalty(id,level,path)>limit-15:return "Limita nu poate coborî sub 15."
	if id in [0,3,19,20,28] and value==0:return "Ești deja la zero."
	if id==16 and (value<=other or (value-other==1 and level==1)):return "Diferența e prea mică."
	if id==15 and coins<9-3*level:return "Îți trebuie %d lei."%(9-3*level)
	if id==4 and h.available().size()<=(3 if h.extra or h.double_player else 2):return "Prea puține cești."
	if id in [6,12,27] and h.available().all(func(i):return ineffective(h,id,i,player)):
		return "Nicio ceașcă potrivită."
	if id==13:
		if h.extra or h.double_player:return "E deja o dublare pe masă."
		if h.available().size()<(4 if path==1 else 3):return "Îți trebuie patru cești." if path==1 else "Îți trebuie trei cești."
	if id==23 and (h.legacy.last_foe if player else h.legacy.last_player)<0:return "Rivalul încă nu a jucat tarot."
	if id==30 and h.legacy.saved[int(player)]!=0:return "O singură dată pe duel."
	return ""

static func ineffective(h,id,n,player):
	var seen=(n in h.known or (h.reveal and n==h.reveal_idx)) if player else h.mind.aside.has(n)
	if not seen:return false
	if id==12:return h.doses[n]<=(0 if path_of(h,id,player)==1 else 1)
	if id==27:return h.doses[n]==0 and level_of(h,id,player) in [1,4]
	return false

static func shuffle_drinks(h,preview=false):
	var places=h.available()
	var before=places.map(func(j):return [h.doses[j],h.table_ids[j],j in h.legacy.pierce,h.legacy.spring==j,h.twin_discounts.get(j,0)])
	var mixed=before.duplicate()
	if not preview:mixed.shuffle()
	if mixed==before and mixed.size()>1:mixed.push_back(mixed.pop_front())
	h.legacy.pierce.clear()
	h.legacy.spikes.clear()
	h.twin_discounts.clear()
	h.legacy.spring=-1
	for j in places.size():
		h.doses[places[j]]=mixed[j][0]
		h.table_ids[places[j]]=mixed[j][1]
		if mixed[j][2]:h.legacy.pierce.append(places[j])
		if mixed[j][3]:h.legacy.spring=places[j]
		if mixed[j][4]:h.twin_discounts[places[j]]=mixed[j][4]
	h.mind.aside.clear()
	h.mind.belief.remixed()
	h.reveal=false
	h.known.clear()

static func expose(h,n,player):
	if player:
		if n not in h.known:h.known.append(n)
	else:
		h.mind.aside[n]=h.doses[n]
		h.mind.belief.tracked[n]=h.table_ids[n] if h.doses[n]>0 else -1

static func change(h,i,v):
	h.doses[i]=maxi(0,v)
	if h.mind.aside.has(i):h.mind.aside[i]=h.doses[i]

static func latch(h,player,n=1):
	if player:h.cork_guard+=n
	else:h.foe_cork+=n

static func apply(h,id,n,player,targets=[],preview=false):
	var level=level_of(h,id,player)
	var side=int(player)
	var path=path_of(h,id,player)
	var a=path==1
	var b=path==2
	var p=mini(2,level-1)
	var before=h.me if player else h.rival
	var other=h.rival if player else h.me
	var heal=0
	var transfer=0
	var money=0
	var guard=0
	var after=0
	var cups=h.available()
	var st=h.legacy
	# Copying the copy would keep replacing itself forever.
	if id!=23:
		if player:st.last_player=id
		else:st.last_foe=id
	if targets.is_empty() and n>=0:targets=[n]
	match id:
		0,3,19:heal=Book.healing(id,level,path)
		1:
			expose(h,n,player)
			var twin=-1
			for i in cups:
				if i!=n and h.doses[i]==h.doses[n]:
					twin=i
					break
			if twin>=0:expose(h,twin,player)
			else:h.twin_discounts[n]=h.twin_discounts.get(n,0)+2
			more(h,4 if a else p,player)
			if b:guard=8
		2:
			expose(h,n,player)
			more(h,6 if a else p,player)
			if b:guard=10
		4:
			money=14 if a else (0 if b else 3*p)
			if b:after=12
			h.doses[n]=-1
			h.tray[n].hide()
			h.samples[n].hide()
			h.mind.aside.erase(n)
			h.known.erase(n)
			h.sound("ceasca")
		5:
			h.gift_strength=10 if a else 2*p
			if b:guard=12
			if player:h.forced=n
			else:h.imposed=n
		6,27:
			if id==6 and a:targets=cups
			for i in targets:
				var amount=h.doses[i]
				if id==6:amount+=12 if a else (25 if b else 9+3*p)
				else:amount=amount*(3 if a else 2)+(0 if path else p*4)
				change(h,i,amount)
				if (id==6 and b) or (id==27 and a):st.pierce.append(i)
				if not player:st.spikes.append(i)
		7:
			h.safe=n
			heal=10 if a else (0 if b else 3*p)
			if b:after=12
		8:
			shuffle_drinks(h,preview)
			if player and h.power(7)>0 and 0 in h.doses:expose(h,h.doses.find(0),true)
			more(h,6 if a else p,player)
			if b:money=10
		9:
			after=21 if a else 7+3*p
			if b:guard=10
		10:
			cups.sort_custom(func(i,j):return h.doses[i]<h.doses[j])
			for i in cups.slice(0,cups.size() if a else (1 if b or p==0 else 2)):
				if a and h.doses[i]>8:continue
				expose(h,i,player)
				if b:
					change(h,i,0)
					st.spring=i
				elif not a and p==2 and h.doses[i]>0:change(h,i,h.doses[i]-3)
		11:guard=24 if a else 8+p*3
		12:
			if b:targets=cups
			for i in targets:change(h,i,0 if a else ceili(float(h.doses[i])/(2 if b else 2+p)))
		13:
			if player:
				h.extra=true
				st.triple=a
				h.double_guard=0 if path else p*4
			else:h.double_player=true
			st.mirror=b
		14:
			cups.sort_custom(func(i,j):return h.doses[i]>h.doses[j])
			for i in cups.slice(0,6 if a else p+1):expose(h,i,player)
			if b:latch(h,player)
		15:
			for i in cups:expose(h,i,player)
			money=8 if a else -(6-3*p)
			if b:guard=10
		16:transfer=mini(before,floori((before-other)/2.)+(14 if b else p*3))
		17:
			latch(h,player,2 if a else 1)
			heal=0 if a else (10 if b else 2*p)
		18:
			money=18 if a else 4+p*3
			if b:guard=10
		20:transfer=mini(26 if b else 12+3*p,before)
		21:
			guard=18 if a else 5+p*2
			after=16 if b else 4+p
		22:
			heal=14 if a else 4+p
			after=18 if b else 5+2*p
		23:
			guard=16 if b else (0 if a else p*5)
			if a:money=10
			if player:
				h.hand.append(st.last_foe)
				h.tarot_limit+=1
			else:h.foe_hand.append(st.last_player)
		24:
			st.wolf[side].append(6 if b else (3 if a else p+2))
			if a:st.wolf[side].append(3)
		25:
			var reduction=30 if a else 15+p*3
			if player:h.cap=maxi(15,h.cap-reduction)
			else:
				var loss=mini(h.own_cap-15,reduction)
				h.own_cap-=loss
				h.duel_tax+=loss
			if b:guard=12
		26:
			for j in (5 if a else (2 if b else 3)):
				st.curse[side][j]+=12 if b else 4+p
		28:
			heal=mini(before,28 if a else (18 if b else 15+p*3))
			money=heal*(2 if b else 1)
		29:
			if a:money=10
			if b:guard=14
			st.options=h.data.unlocked.duplicate()
			st.options.erase(29)
			if not preview:st.options.shuffle()
			st.options=st.options.slice(0,4 if b else 3+p)
			if not player and st.options:
				var chosen=st.options[0]
				var best=-1.
				for offer in st.options:
					var score=h.mind.tarot_score(3.,offer,h.rival,h.cap,h.me,h.own_cap)
					if reason(h,offer,false)=="" and score>best:
						chosen=offer
						best=score
				h.foe_hand.append(chosen)
				st.options.clear()
		30:
			st.saved[side]=20 if a else [1,4,8][p]
			if b:latch(h,player)
	if id==11 and b:after=9
	var now=maxi(0,before-heal-transfer)
	var tax=Book.penalty(id,level,path) if now<before else 0
	if player:
		h.me=now
		h.rival+=transfer
		h.shield+=guard
		h.rage+=after
		if money<0:h.spend(-money)
		else:h.data.coins+=money
		if now<before:
			h.dilute(before,now)
			h.data.alcohol=now
		if tax:
			h.duel_tax+=tax
			h.own_cap-=tax
			h.perk+="   ·   "+h.tr("Limită −%d până la finalul duelului.")%tax
	else:
		h.rival=now
		h.me+=transfer
		h.cap-=tax
		h.foe_def+=guard
		h.enemy_after+=after
		h.foe_coins+=money
	h.reveal_idx=h.doses.find(0)

static func more(h,num,player):
	if player:h.show_more(num)
	elif num:
		var list=h.available().filter(func(i):return not h.mind.aside.has(i))
		list.shuffle()
		for q in list.slice(0,num):expose(h,q,false)

static func play_enemy(h,id,here,aimed=null):
	var n=-1
	var needed=L.targets(id,level_of(h,id,false),path_of(h,id,false),here.size())
	var targets=[]
	var candidates=here.filter(func(i):return not ineffective(h,id,i,false))
	if id==5 and h.legacy.spikes:
		var prepared=candidates.filter(func(i):return i in h.legacy.spikes)
		if prepared:candidates=prepared
	if id in [1,2]:
		var hidden=here.filter(func(i):return not h.mind.aside.has(i))
		if hidden:candidates=hidden
	while candidates and targets.size()<needed:
		var aim=h.ai_choice(candidates,id in [4,5,6,27])
		if aim not in candidates:aim=candidates[0]
		targets.append(aim)
		candidates.erase(aim)
	if targets:n=targets[0]
	if aimed!=null:aimed.append_array(targets)
	apply(h,id,n,false,targets)
	if id in [7,12] and n>=0:return n
	if id==10 and path_of(h,id,false)==2:return h.legacy.spring
	return preferred(h)

static func preferred(h):
	var options=h.available()
	options.erase(h.imposed)
	var safe=options.filter(func(i):return i not in h.legacy.spikes)
	var discounts={}
	for n in options:
		if h.twin_discounts.has(n) and h.mind.aside.has(n):discounts[n]=maxi(0,h.mind.aside[n]-2)
	return h.mind.guess(safe if safe else options,discounts)

static func new_duel():
	return {"saved":[0,0],"wolf":[[],[]],"curse":[[0,0,0,0,0],[0,0,0,0,0]],"options":[],"last_foe":-1,"last_player":-1,
		"extra_factor":1.,"pierce":[],"spring":-1,"triple":false,"mirror":false,"targets":[],"spikes":[],"attacks":[1,1]}

static func clear_hand(state):
	for key in ["pierce","targets","spikes","options"]:state[key].clear()
	state.extra_factor=1.
	state.spring=-1
	state.triple=false
	state.mirror=false
	state.attacks=[1,1]

static func reserve_attack(st,side):
	if st.wolf[side]:st.attacks[side]=st.wolf[side].pop_front()
	return st.attacks[side]

static func rescue(h):
	var st=h.legacy
	if h.me>=h.own_cap and st.saved[1]>0:
		h.me=maxi(0,h.own_cap-st.saved[1])
		h.data.alcohol=h.me
		st.saved[1]=-1
		h.perk="Condamnatul te-a salvat!"
		h.sound("cheie")
	if h.rival>=h.cap and st.saved[0]>0:
		h.rival=maxi(0,h.cap-st.saved[0])
		st.saved[0]=-1
		h.perk="Condamnatul l-a salvat pe adversar!"
		h.sound("cheie")
