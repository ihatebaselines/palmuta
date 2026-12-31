extends RefCounted
# Per-duel abilities. They see the last EXPOSED cast, never a hidden hand.
const TITLE=["Nicovala","Lupul","Șmecheria","Imunitate","Casa câștigă","Oglinda","Blestemul","Curentul"]
const TITLE_EN=["Anvil","Wolf","Sleight of hand","Immunity","House wins","Mirror","Curse","Current"]
var active=false
var who=-1
var counter_at=0
var curse=false
var reduced=0
var repeats={}
var seen_at={}
var reshuffled=-1
var note=""
var deadline=0.

func title(h):
	return h.binds.local(TITLE[who],TITLE_EN[who])

func tell(h,ro,en):
	note=h.binds.local(ro,en)
	deadline=h.t+3.1
	h.table_fx.burst(note,2)

func start(h):
	if active or not h.data.ian or h.quick_cup or not h.game_view or h.rival>=h.cap or h.rival*100<=65*h.cap:return
	who=h.seats[0]
	active=true
	h.mind.second_wind=true
	curse=who==6
	h.accent(1)
	if h.duel_set.size()>1 and h.songs and not h.mute:
		h.duel_set.append(h.duel_set.pop_front())
		h.score(h.duel_set[0])
	if curse:tell(h,"Blestem · vindecarea se inversează!","Curse · your next heal reverses!")
	else:tell(h,"Ian   ◆   "+TITLE[who],"Ian   ◆   "+TITLE_EN[who])

func wrong(h):
	if not active or who!=0 or h.final_hand:return
	var loss=clampi(h.own_cap-15,0,5)
	h.own_cap-=loss
	h.duel_tax+=loss
	reduced+=loss
	if loss:tell(h,"Nicovala  −%d limită"%loss,"Anvil  −%d capacity"%loss)

func resistance(card,hand):
	var hits=repeats.get(card,0)
	var skipped=hand-seen_at.get(card,hand)-1
	if skipped>=3:hits=maxi(0,hits-skipped+2)
	repeats[card]=mini(4,hits+1)
	seen_at[card]=hand
	return [1.,.8,.6,.4,.25][hits]

func denies(h,id):
	if not active or who!=4 or h.duel_no<counter_at:return false
	if id not in [5,6,9,13,16,20,24,25,26,27] and h.rank_of(id)<4:return false
	counter_at=h.duel_no+3
	tell(h,"Casa câștigă · tarot blocat","House wins · tarot blocked")
	h.perk=note
	return true

func apply_player(h,id,n,targets):
	if denies(h,id):return false
	var old=h.me
	var target=h.rival
	var cap=h.cap
	var after=h.rage
	var cups=h.doses.duplicate() if active and who==3 else []
	var delayed=h.legacy.curse[1].duplicate() if active and who==3 else []
	h.Tarot.apply(h,id,n,true,targets)
	if not active:return true
	if curse and old>h.me and id in [0,3,7,17,19,22,28]:
		curse=false
		h.me=old+(old-h.me)
		h.data.alcohol=h.me
		tell(h,"Vindecare inversată!","Healing reversed!")
	if who==3 and id in [5,6,7,9,11,13,16,20,21,22,24,25,26,27]:
		var ratio=resistance(id,h.duel_no)
		if ratio<1.:
			h.rival=target+roundi((h.rival-target)*ratio)
			h.cap=cap-roundi((cap-h.cap)*ratio)
			h.rage=after+roundi((h.rage-after)*ratio)
			if id==5:h.gift_strength=roundi(h.gift_strength*ratio)
			if id==13:h.legacy.extra_factor=ratio
			if id==24:
				var count=2 if h.L.branch(h.data,id)==1 else 1
				for j in count:
					h.legacy.wolf[1][-1-j]=1+roundi((h.legacy.wolf[1][-1-j]-1)*ratio)
			for j in delayed.size():
				h.legacy.curse[1][j]=delayed[j]+roundi((h.legacy.curse[1][j]-delayed[j])*ratio)
			for j in cups.size():
				if h.doses[j]>cups[j]:
					h.Tarot.change(h,j,cups[j]+roundi((h.doses[j]-cups[j])*ratio))
			tell(h,"Imunitate · atac %d%%"%roundi(100.*ratio),"Immunity · attack %d%%"%roundi(100.*ratio))
	return true

func current(h):
	if not active or who!=7 or reshuffled==h.duel_no or h.cast!=1:return
	reshuffled=h.duel_no
	var indices=h.available()
	if indices.size()<2:return
	# Rotate physical cups as a permutation. Effects and reservations travel
	# with the cups. Water detection that is permanent still works afterwards.
	var k=h.deck_rng.randi_range(1,indices.size()-1)
	var old=h.table_ids.duplicate()
	var dose=h.doses.duplicate()
	var discount=h.twin_discounts.duplicate()
	var pierce=h.legacy.pierce.duplicate()
	var map={}
	var tw=h.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	h.known.clear()
	h.mind.aside.clear()
	h.mind.belief.remixed()
	h.twin_discounts.clear()
	h.legacy.pierce.clear()
	h.reveal=false
	for i in indices.size():
		var a=indices[i]
		var b=indices[(i+k)%indices.size()]
		map[a]=b
		h.table_ids[b]=old[a]
		h.doses[b]=dose[a]
		if a in discount:h.twin_discounts[b]=discount[a]
		if a in pierce:h.legacy.pierce.append(b)
		if dose[a]==0 and h.power(7)>0:h.known.append(b)
		var dest=h.tray[b].position
		var src=h.tray[a].position
		if h.motion!=0:src=dest
		tw.tween_method(h.arc.bind(h.tray[b],src,dest,b),0.,1.,.4 if h.motion==0 else .05)
	h.forced=map.get(h.forced,h.forced)
	h.safe=map.get(h.safe,h.safe)
	h.legacy.spring=map.get(h.legacy.spring,h.legacy.spring)
	h.reveal_idx=h.doses.find(0)
	h.sound("Carton",-9)
	tell(h,"Curentul · cești amestecate","Current · cups shuffled")
	await tw.finished
	h.refresh_drinks()

func mirror(h):
	if not active or who!=5:return []
	var combination=h.mind.memory.habits.prev.duplicate()
	h.mind.memory.habits.prev=[]
	# A mirrored copy is single-use, cannot duplicate a copy or create a
	# second draw chain. Its public targets are chosen by the normal AI.
	return combination.filter(func(i):return i not in [23,29]).slice(0,3)
