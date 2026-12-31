extends RefCounted
const Detector=preload("res://Han/AI/tipare.gd")
const R=preload("res://Han/reguli.gd")
# Per-character reaction, retention, recall, cup tracking and risk are independent.
const PERSONA=["Faraon","Viclean","Chefliu","Chefliu","Faraon","Viclean","Viclean"]
const DELAY=[.777,.93,1.08,.64,.565,.59,.704]
const MEM=[.92,.68,.44,.78,.99,.89,.91]
const RISK=[.23,.74,.51,.84,.18,.79,.39]
const FOCUS=[.88,.75,.62,.94,.98,.955,.918]
const TRACE=[.46,.31,.09,.63,.74,.68,.582]
var model=preload("res://Han/AI/abur.gd").new()
var rng=RandomNumberGenerator.new()
var id=2
var skill=0
var hard=false
var logged_dose=0
var stats={}
var visible=[[],[]]
var removed={}
var last=[]
var aside={}
var profile={}
var history=[]
var trace=false
var sequence=0

func setup(actor,seed_value,amount=0,hard_mode=false):
	id=actor
	skill=R.LEVELS[id]-1
	rng.seed=seed_value
	hard=hard_mode
	logged_dose=amount
	model.reset(amount,[1610,1290,920,1970,2170,2060,1820][id],.36 if id==3 else 1.15)
	stats={"valid":0,"wrong":0,"possible":0,"seen":0,"seconds":0.,"opportunities":0,"remember":0,"correct":0,"pred":0,"brier":0.}
	profile={"fast":2.,"attempts":4.,"mistakes":0.,"won":1.}
	history=[]
	sequence=0
	aside.clear()
	split()

func split():
	removed.clear()
	visible=[[],[]]
	for queue in visible:
		queue.resize(26)
		queue.fill(-1)
	last.clear()

func sync(dose,dt):
	model.tick(dt)
	model.sip(dose-logged_dose)
	logged_dose=dose

func capture(winner):
	# A won stack is appended in its observed order. No hidden hand is consulted.
	var chance=MEM[id]*exp(-model.intensity()*(.56 if id==3 else 1.09))
	for c in last:visible[winner].append(c.x if rng.randf()<chance else -2)
	last.clear()

func feedback(winner,why,elapsed,legal):
	if why=="privilege":return
	if legal:
		profile.attempts+=1.
		if winner==0 and why=="slap":
			profile.won+=1.
			if elapsed<.51:profile.fast+=1.
	if winner==1 and not legal and why=="slap":profile.mistakes+=1.
	capture(winner)

func chance_before(side,mask):
	if last.is_empty():return 0.
	var known=visible[side][0] if visible[side] else -1
	var counts=[]
	counts.resize(13)
	counts.fill(4)
	for rank in removed.values():counts[rank]=maxi(0,counts[rank]-1)
	var mass=0.
	var match_mass=0.
	for rank in 13:
		var weight=counts[rank]+.2
		if known>=0:weight=40. if known==rank else .2
		last.append(Vector2i(rank,0))
		if Detector.detect(last,mask):match_mass+=weight
		last.pop_back()
		mass+=weight
	return match_mass/mass

func observe(side,card,pattern,mask,evolved):
	var intox=model.intensity()
	var master=id==3
	var likely=chance_before(side,mask)
	if visible[side]:
		var known=visible[side].pop_front()
		if known!=-1:stats.opportunities+=1
		if known>=0:
			stats.remember+=1
			stats.correct+=int(known==card.x)
	if last:
		stats.pred+=1
		stats.brier+=(float(pattern!=0)-likely)**2
	var retention=MEM[id]*exp(-intox*(.67 if master else 1.12))
	if rng.randf()<retention:removed[card]=card.x
	if removed and rng.randf()<.12*intox:removed.erase(removed.keys()[rng.randi_range(0,removed.size()-1)])
	last.append(card)
	var speed=profile.fast/profile.attempts
	var risk=RISK[id]+.22*intox**2+.09*speed-.12*minf(1.,profile.mistakes/profile.attempts)
	var jitter=rng.randf_range(-.047,.096)
	if PERSONA[id]=="Viclean" and rng.randf()<.29:jitter+=rng.randf_range(-.12,.16)
	if PERSONA[id]=="Chefliu" and rng.randf()<intox*.18:jitter-=.095
	var delay=DELAY[id]+jitter+(-.042 if master else .181)*intox**2-.09*likely*retention-.061*speed
	if hard:delay-=.062
	if evolved:delay-=.071
	var insight=FOCUS[id]+(.05 if hard else 0.)+(.03 if evolved else 0.)+(.04 if master else -.17)*intox**2
	insight+=.025 if pattern&Detector.DOUBLE else -.051
	var utility=insight*last.size()-(1.-insight)*(1.2-risk)
	var hit=pattern!=0 and rng.randf()<clampf(insight+likely*.045,.1,.991) and utility>0.
	var error=not pattern and last.size()>1 and rng.randf()<(.002+.019*intox**2)*risk*(1.+likely)
	stats.seen+=1
	stats.possible+=int(bool(pattern))
	stats.valid+=int(hit)
	stats.wrong+=int(error)
	delay=maxf(.39,delay)
	if hit:stats.seconds+=delay
	sequence+=1
	if trace:
		if history.size()>=256:history.pop_front()
		history.append([sequence,rng.seed,side,card,pattern,visible[side].size(),model.level,likely,delay,hit,error,utility])
	return [hit,error,delay,rng.randf_range(.605,.85)-.039*skill]

func observe_cups(public_order,permutation,evolved):
	aside.clear()
	var track=TRACE[id]+(.09 if evolved else 0.)+(.082 if hard else 0.)+(.09 if id==3 else -.14)*model.intensity()
	var budget=2 if id>=4 or (id==3 and evolved) else 1
	# Choose a publicly shown bottle BEFORE following its trajectory.
	var targets=range(public_order.size())
	targets.sort_custom(func(a,b):return public_order[a]<public_order[b])
	for j in mini(budget,targets.size()):
		if rng.randf()<track:
			var idx=targets[j]
			aside[permutation.find(idx)]=public_order[idx]

func guess(free,shown,largest=false):
	var best=-INF
	var choice=free[0]
	for n in free:
		var estimate=shown.get(n,aside.get(n,rng.randf_range(7.,10.)))
		var utility=(1. if largest else -1.)*estimate+rng.randf_range(-.7,.7)*RISK[id]
		if utility>best:
			best=utility
			choice=n
	return choice

func tarot_score(value,kind,own,cap,their,limit):
	var risk=RISK[id]+model.intensity()*.25
	if kind in [0,3,7,11,12,17,18,19]:value*=1.+(1.-risk)*float(own)/cap
	elif kind in [5,6,9,13,16,20]:value*=1.+risk*float(their)/limit
	var err=model.miss()*(.22 if id==3 else 1.)+.04*(4-skill)
	if rng.randf()<err:return 0.
	return value*rng.randf_range(.86,1.14)