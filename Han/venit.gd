extends RefCounted

const L=preload("res://Han/legende.gd")
const Book=preload("res://Han/registru.gd")
# Move 20 lei to the first two opponents without inflating the complete route.
const PRIZES=[100,90,70,140,150,200,120,90,90]
const PERCENT=[50,30,15,5]
const DUELS=[2,1,0,6,3,7,4,5]
const FEES=[15,25,35,50]
const SHIFTS=[10,20,30]
const CHESS=[30,40,55,70,85,100]
const HAND_PRIZES=[0,5,8,8,3,5,5,3,8,15,5,25]

static func hand_prize(rule):
	return HAND_PRIZES[rule] if rule>=0 and rule<HAND_PRIZES.size() else 0

static func chess_prize(d,tier):
	if tier in d.chess:return 0
	return CHESS[tier] if d.chess else PRIZES[8]

static func treasure(d,k):
	var key="secret_"+k
	if key in d.keys:return 0
	d.keys.append(key)
	return 35 if k=="Aur" else 25

static func cache_ready(d):
	return "secret_Aur" in d.keys and "secret_Carte" in d.keys and "cache_claimed" not in d.keys and d.pages.size()>=3

static func claim_cache(d):
	if not cache_ready(d):return 0
	d.keys.append("cache_claimed")
	return 100
const TASKS=["Câștigă un duel.","Câștigă folosind tarot.","Câștigă fără să schimbi oferta.","Câștigă fără tarot."]
const BREWS=[["Țuică","Gin","Amaretto","Malibu"],["Sake","Gin roz","Tequila","Mied"],["Socată","Gin","Vișinată","Vin roze"]]

static func sell(d,id):
	return [3,5,8,12][Book.card_rank(d,id)-1]

static func reward(d,id):
	if id not in d.purse.get("beaten",[]):return PRIZES[id]
	var count=d.purse.get("repeats",{}).get(id,0)
	return roundi(PRIZES[id]*.01*PERCENT[mini(count,3)])

static func next_day(d):
	if d.purse.get("day",-1)==d.day and ["beaten","repeats","task","jobs"].all(func(k):return d.purse.has(k)):return
	d.purse={"day":d.day,"beaten":d.purse.get("beaten",[]),"repeats":{},"task":-1,"jobs":0}

static func restore(d):
	# Derive rewards from the active run, not journal history inherited in Ian.
	next_day(d)
	for j in mini(d.day,5):unlock(d,DUELS[j])
	if d.somes:unlock(d,7)
	if d.chess:unlock(d,8)
	if "Purcar_invins" in d.keys:unlock(d,4)
	if "Petruț_invins" in d.keys:unlock(d,5)
	if d.pages.size()>=3 and 29 not in d.unlocked:d.unlocked.append(29)

static func unlock(d,id):
	if id not in d.purse.beaten:d.purse.beaten.append(id)
	var item=L.REWARD.get(id,-1)
	if item>=0 and item not in d.unlocked:d.unlocked.append(item)

static func fulfills(job,used,rerolled):
	return job in range(TASKS.size()) and [true,used,not rerolled,not used][job]

static func bonus_xp(d,id,used,rerolled):
	var first_mocan=id==7 and id not in d.purse.get("beaten",[])
	var contract=fulfills(d.purse.get("task",-1),used,rerolled)
	return Book.XP_UPGRADE*(int(first_mocan)+int(contract))

static func collect(d,id,used,rerolled):
	next_day(d)
	var result=reward(d,id)
	if id in d.purse.beaten:
		d.purse.repeats[id]=1+d.purse.repeats.get(id,0)
	var job=d.purse.task
	if fulfills(job,used,rerolled):
		result+=FEES[job]
		d.purse.task=-2
	unlock(d,id)
	return result

static func desk(h):
	if not h.in_campaign() or h.data.lost:return h.ancuta()
	var d=h.data
	next_day(d)
	var p=d.purse
	var status="Alege un contract înainte de duel."
	if p.task==-2:status="Contractul zilei a fost plătit."
	elif p.task>=0:status=TASKS[p.task]+"   +%d lei"%FEES[p.task]+xp_note(d)
	var opts=[["Contractul zilei",contracts.bind(h),p.task!=-1],["Tura de bar   ·   %d/3"%p.jobs,work.bind(h),p.jobs>=3],["Revanșe și mize",opponents.bind(h,0),d.rest or not p.beaten.any(func(i):return i in DUELS)],["Înapoi la Purcar",h.ancuta]]
	h.panel("Registrul hanului",status+("\nOdihnește-te înainte de revanșă." if d.rest else "\nO tură de bar plătește 10, 20 și 30 de lei pentru cele trei comenzi."),opts,"ZIUA %d   ◆   %d LEI"%[mini(d.day+1,5),d.coins])

static func xp_note(d):
	return "   ·   +%d XP"%Book.XP_UPGRADE if d.level<Book.MAX_LEVEL else ""

static func contracts(h):
	var opts=[]
	for i in 4:opts.append([TASKS[i]+"  +%d lei"%FEES[i],accept.bind(h,i)])
	opts.append(["Înapoi",desk.bind(h)])
	h.panel("Contractul zilei","Alege o singură sarcină. Primești banii automat la prima victorie care respectă cerința.",opts,"PURCAR"+xp_note(h.data))

static func accept(h,i):
	if h.data.purse.task==-1:h.data.purse.task=i
	h.commit()
	desk(h)

static func work(h):
	var j=h.data.purse.jobs
	if j>=3:return desk(h)
	var drinks=BREWS[j].duplicate()
	drinks.shuffle()
	var order=drinks.slice(0,2+j)
	h.panel("Tura de bar","Memorează comanda în ordine.\n"+"  →  ".join(order),[["Pregătesc paharele",pour.bind(h,order,j)],["Înapoi",desk.bind(h)]],"COMANDA %d   ◆   %d LEI"%[j+1,SHIFTS[j]])

static func pour(h,order,j,chosen=""):
	if h.data.purse.jobs!=j:return
	if chosen!="":
		if order.pop_front()!=chosen:
			h.panel("Ai încurcat paharele","Încearcă altă comandă.",[["Mai încerc",work.bind(h)],["Înapoi",desk.bind(h)]])
			return
		h.cue("Pahar",-6.)
	if order.is_empty():
		h.data.purse.jobs+=1
		h.data.coins+=SHIFTS[j]
		h.commit()
		h.sound("Jetoane")
		desk(h)
		return
	var opts=[]
	for drink in BREWS[j]:opts.append([drink,pour.bind(h,order,j,drink)])
	opts.append(["Renunț",desk.bind(h)])
	h.panel("Ce torni?","Paharul %d din %d"%[3+j-order.size(),2+j],opts,"TURA DE BAR")

static func opponents(h,index):
	var d=h.data
	var ids=DUELS.filter(func(i):return i in d.purse.beaten)
	if not ids or d.rest:return desk(h)
	var n=posmod(index,ids.size())
	var id=ids[n]
	var opts=[]
	for bet in [0,10,25,50]:
		opts.append(["Fără miză" if not bet else "Pariez %d lei"%bet,h.rematch_for.bind(id,bet),bet>d.coins])
	opts.append(["Următorul adversar",opponents.bind(h,n+1),ids.size()<2])
	opts.append(["Înapoi",desk.bind(h)])
	h.panel(h.CAST_NAMES[id],"Premiu de bază %d lei. Dacă pariezi, câștigi încă o miză sau pierzi miza, inclusiv pe Ușor. Revanșa păstrează ziua și seria."%reward(d,id),opts,"REVANȘĂ   ◆   %d / %d"%[n+1,ids.size()],h.table_fx.icon(id))
