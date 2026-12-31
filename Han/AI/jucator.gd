extends RefCounted
const Detector=preload("res://Han/AI/tipare.gd")
const R=preload("res://Han/reguli.gd")
# Per-character reaction, retention, recall, cup tracking and risk are independent.
const PERSONA=["Faraon","Viclean","Chefliu","Chefliu","Faraon","Viclean","Viclean","Viclean"]
const DELAY=[.777,.93,1.08,.64,.565,.59,.704,.667]
const MEM=[.92,.68,.44,.78,.99,.89,.91,.93]
const RISK=[.23,.74,.51,.84,.18,.79,.39,.54]
const FOCUS=[.88,.75,.62,.94,.98,.955,.918,.926]
const TRACE=[.46,.31,.09,.63,.74,.68,.582,.612]
# Nicu, Robi, Matei, Bora, Purcar, Petruț, Cipri, Mocan.
# Pressure changes how they play even when their hands are still steady.
const TOLERANCE=[
	Vector2(21,.72),Vector2(12,.87),Vector2(7,1.),Vector2(46,.26),
	Vector2(57,.17),Vector2(66,.11),Vector2(31,.54),Vector2(42,.30)
]
const GLASS_BEATS=[
	Vector3(.29,.57,.82),Vector3(.22,.47,.74),Vector3(.22,.42,.68),Vector3(.41,.70,.91),
	Vector3(.48,.74,.93),Vector3(.54,.79,.96),Vector3(.33,.6,.84),Vector3(.38,.66,.89)
]
const STUMBLE=[.72,.60,.53,.92,.955,.975,.79,.895]
var memory=preload("res://Han/AI/memorie.gd").new()
var planner=preload("res://Han/AI/cautare.gd").new()
var belief=preload("res://Han/AI/ipoteze.gd").new()
var menu=[]
var second_wind=false
var adaptive=false
var model=preload("res://Han/AI/abur.gd").new()
var rng=RandomNumberGenerator.new()
var id=2
var skill=0
var hard=false
var ian=false
var logged_dose=0
var stats={}
var visible=[[],[]]
var removed={}
var unseen=PackedInt32Array()
var last=[]
var aside={}
var profile={}
var history=[]
var trace=false
var sequence=0

func setup(actor,seed_value,amount=0,hard_mode=false):
	id=actor
	adaptive=false
	second_wind=false
	belief=preload("res://Han/AI/ipoteze.gd").new()
	menu=[]
	skill=R.LEVELS[id]-1
	rng.seed=seed_value
	hard=hard_mode
	ian=false
	logged_dose=amount
	model.reset(amount,[1610,1290,920,1970,2170,2060,1820,1940][id],.36 if id==3 else 1.15,TOLERANCE[id])
	memory.heat=smoothstep(.22,.88,amount*.01)
	stats={"valid":0,"wrong":0,"possible":0,"seen":0,"seconds":0.,"opportunities":0,"remember":0,"correct":0,"pred":0,"brier":0.}
	profile={"fast":2.,"attempts":4.,"mistakes":0.,"won":1.}
	history=[]
	sequence=0
	aside.clear()
	split()

func meet(book,key):
	memory.start(book,id,key)
	memory.heat=smoothstep(.22,.88,logged_dose*.01)
	adaptive=true

func split():
	removed.clear()
	unseen.resize(13)
	unseen.fill(4)
	visible=[[],[]]
	for queue in visible:
		queue.resize(26)
		queue.fill(-1)
	last.clear()

func sync(dose,dt):
	model.tick(dt)
	if dose!=logged_dose:
		model.sip(dose-logged_dose)
		logged_dose=dose
		memory.heat=smoothstep(.22,.88,dose*.01)

static func glass_stage(actor:int,ratio:float)->int:
	var steps=GLASS_BEATS[actor]
	return int(ratio>=steps.x)+int(ratio>=steps.y)+int(ratio>=steps.z)

func tempo_shift(pattern:int)->float:
	# Fractions of a second relative to the sober tempo. Only visible patterns.
	match id:
		0:return -.036 if pattern&Detector.DOUBLE else .047
		1:return .074 if memory.pace%3==1 else -.032
		2:return -.046 if memory.player_run>0 else .04
		3:return -.057
		4:return -.034 if memory.last_tarot>=0 else -.012
		5:return -.064 if memory.pace%2 else .019
		6:return -.038 if pattern&Detector.SANDWICH else .023
		7:return -.05 if memory.player_run>=2 else -.014
	return 0.

func capture(winner):
	# A won stack is appended in its observed order. No hidden hand is consulted.
	var chance=1. if second_wind and id==1 else MEM[id]*exp(-model.intensity()*(.56 if id==3 else 1.09))
	for c in last:visible[winner].append(c.x if rng.randf()<chance else -2)
	last.clear()

func feedback(winner,why,elapsed,legal):
	if why=="privilege":return
	if adaptive:memory.hand_result(winner)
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
	# Each unknown rank has a .2 prior. A recalled card replaces its prior by 40.
	var mass=42.4 if known>=0 else 54.6-removed.size()
	var match_mass=0.
	if (mask & ~Detector.CLASSIC)==0:
		var pair=last[-1].x if mask&Detector.DOUBLE else -1
		var middle=last[-2].x if last.size()>1 and mask&Detector.SANDWICH else -1
		if pair>=0:match_mass=rank_weight(pair,known)
		if middle>=0 and middle!=pair:match_mass+=rank_weight(middle,known)
		return match_mass/mass
	# Optional rule sets still use the full detector.
	for rank in 13:
		last.append(Vector2i(rank,0))
		if Detector.detect(last,mask):match_mass+=rank_weight(rank,known)
		last.pop_back()
	return match_mass/mass

func rank_weight(rank:int,known:int)->float:
	if known<0:return unseen[rank]+.2
	return 40. if known==rank else .2

func observe(side,card,pattern,mask,evolved):
	var intox=model.intensity()
	var master=id==3
	var likely=chance_before(side,mask)
	var known_next=visible[side].size()>0 and visible[side][0]>=0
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
	if rng.randf()<retention and not removed.has(card):
		removed[card]=card.x
		unseen[card.x]-=1
	if removed and rng.randf()<.12*intox:
		var forgotten=removed.keys()[rng.randi_range(0,removed.size()-1)]
		unseen[forgotten.x]+=1
		removed.erase(forgotten)
	last.append(card)
	var speed=memory.speed() if adaptive else profile.fast/profile.attempts
	var risk=RISK[id]+.22*intox**2+.09*speed-.12*minf(1.,profile.mistakes/profile.attempts)
	var jitter=rng.randf_range(-.047,.096)
	if PERSONA[id]=="Viclean" and rng.randf()<.29:jitter+=rng.randf_range(-.12,.16)
	if PERSONA[id]=="Chefliu" and rng.randf()<intox*.18:jitter-=.095
	# Cipri reads the early deck, then loses focus. Bora accelerates,
	# but must still leave a playable reaction window on the last cup.
	var slope=-.025 if master else (.107 if id==6 else .181)
	var delay=DELAY[id]+jitter+slope*intox**2-.09*likely*retention-.061*speed
	if hard:delay-=.062
	if evolved:delay-=.071
	var insight=FOCUS[id]+(.05 if hard else 0.)+(.03 if evolved else 0.)+(.013 if master else (-.115 if id==6 else -.17))*intox**2
	insight+=.025 if pattern&Detector.DOUBLE else -.051
	var edge=memory.anticipation(pattern,evolved) if adaptive and pattern else 0.
	var shift=tempo_shift(pattern)*memory.heat if adaptive and pattern else 0.
	if adaptive and not ian:
		delay+=shift-edge
		insight+=edge*.44
		# Nicu and Cipri learn which legal patterns the player punishes.
		if id==0 and pattern&Detector.DOUBLE:insight+=.042*memory.sample.doubles/(4.+memory.sample.n)
		if id==6 and pattern&Detector.SANDWICH:insight+=.07*memory.sample.sandwich/(4.+memory.sample.n)
	var utility=insight*last.size()-(1.-insight)*(1.2-risk)
	var hit=pattern!=0 and rng.randf()<clampf(insight+likely*.045,.1,.991) and utility>0.
	var error=not pattern and last.size()>1 and rng.randf()<(.002+.019*intox**2)*risk*(1.+likely)
	if ian:
		# Fast but fallible. Only visible cards and public trajectories are used.
		error=false
		hit=pattern!=0 and rng.randf()<.992
		delay=.275+.056*intox+.05*(1.-likely)+rng.randf_range(-.022,.028)+(shift-edge)*.2
		if adaptive and pattern:
			# Anticipate the pattern that beat this rival in an earlier duel.
			var last_loss=memory.past.get("defeat","")
			var familiar=(last_loss=="pair" and pattern&Detector.DOUBLE) or (last_loss=="sandwich" and pattern&Detector.SANDWICH)
			delay-=.018 if familiar else .0
			delay+=clampf((.5-speed)*.05,-.02,.02)
		if second_wind and id==1 and known_next:delay-=.038
		if adaptive and memory.player_run>=3:delay-=.018
	stats.seen+=1
	stats.possible+=int(bool(pattern))
	stats.valid+=int(hit)
	stats.wrong+=int(error)
	delay=maxf(.255 if ian else .39,delay)
	if hit:stats.seconds+=delay
	sequence+=1
	if trace:
		if history.size()>=256:history.pop_front()
		history.append([sequence,rng.seed,side,card,pattern,visible[side].size(),model.level,likely,delay,hit,error,utility])
	var pace=rng.randf_range(.605,.85)-.039*skill
	if adaptive and side==0:
		pace=clampf(pace+memory.rhythm()*(1.25 if ian else 1.),.43,.97)
	if second_wind and id==2:pace=.43 if sequence%2 else .96
	return [hit,error,delay,pace]

func observe_cups(public_order,permutation,evolved,bottles=[]):
	belief.table(bottles,public_order)
	menu=public_order.duplicate()
	aside.clear()
	var track=TRACE[id]+(.09 if evolved else 0.)+(.082 if hard else 0.)+(.055 if id==3 else -.14)*model.intensity()
	if adaptive and id in [3,4,5,7]:track+=.075*memory.heat
	var budget=2 if id in [4,5] or (id in [3,6,7] and evolved) else 1
	# Choose a publicly shown bottle BEFORE following its trajectory.
	if ian:
		track=.979
		budget=mini(4,public_order.size())
	var targets=range(public_order.size())
	targets.sort_custom(func(a,b):return public_order[a]<public_order[b])
	# In Ian, keep one eye on the strongest cup to target it with tarot.
	if (ian or (adaptive and id in [1,3,7] and budget>1)) and targets.size()>budget:
		targets.insert(budget-1,targets.pop_back())
	for j in mini(budget,targets.size()):
		if rng.randf()<track:
			var idx=targets[j]
			aside[permutation.find(idx)]=public_order[idx]
			belief.follow(permutation.find(idx),idx)

func guess(free,shown,largest=false):
	if not free:return -1
	if adaptive and hard and menu:
		return planner.cup(free,aside.merged(shown,true),largest)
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
	if kind in [0,3,7,11,12,17,19,28,30]:value*=1.+(1.-risk)*float(own)/cap
	elif kind in [5,6,9,13,16,20,24,25,26,27]:value*=1.+risk*float(their)/limit
	if adaptive:
		value*=memory.tactic(kind,own+16>=cap,their+14>=limit)
		# A visible, guaranteed transfer can finish the duel before either cup.
		if (kind==20 and their+mini(12,own)>=limit) or (kind==16 and their+floori((own-their)/2.)>=limit):
			return 100.
		if ian:
			# React to lethal risk and to the player's last successful tarot.
			var defense=kind in [0,3,7,11,12,17,19,21,22,28,30]
			if defense and own+15>=cap:value*=1.6
			elif not defense and their+9>=limit:value*=1.35
			var counter=memory.past.get("counter",-1)
			if counter>=0 and defense==(counter in [5,6,9,13,16,20,24,25,26,27]):value*=1.2
	var err=model.miss()*(.22 if id==3 else (.62 if id==6 else 1.))+.04*maxi(0,4-skill)
	if ian:return value+memory.habits.advice(kind,memory.player_run)*.25
	if rng.randf()<err:return 0.
	return value*rng.randf_range(.86,1.14)
