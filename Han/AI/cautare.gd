extends RefCounted
# Single-observer information-set search. Nodes are keyed by visible choices,
# never by a sampled hidden card or the true position of a concealed cup.
const Book=preload("res://Han/registru.gd")
const L=preload("res://Han/legende.gd")
const END=[5,7,12,13]
const STOP=-1
var rng=RandomNumberGenerator.new()
var sims=0
var horizon=2
var visits={}
var values={}
var odds={}
var best_line=[]
var unseen=[]
var seat=0
var water=0
var belief
var profile
var cautious=.0
var appetite=.0
var locked=false
var streak=0
var unknown=0.
var bonus={}
var strength={}
var last_ms=0.

func sample_value():
	if unseen.is_empty():return rng.randi_range(5,15)
	return unseen[rng.randi_range(0,unseen.size()-1)]

# Perfect-information endgame. Alternating picks score the difference
# between doses, so a lower opponent cost is bad for us.
func negamax(costs,depth):
	if depth==0 or costs.is_empty():return 0.
	var best=-INF
	for i in costs.size():
		var v=costs.pop_at(i)
		best=maxf(best,-v-negamax(costs,depth-1))
		costs.insert(i,v)
	return best

func cup(options,shown,largest=false):
	if options.size()==1:return options[0]
	var best=options[0]
	var score=-INF
	# Expectimax over the remaining public multiset, without replacement.
	var pool=unseen if unseen else [5,8,11,15]
	var visible=options.filter(func(n):return n in shown)
	var hidden=options.size()-visible.size()
	for n in options:
		var sample=[shown[n]] if shown.has(n) else pool
		var total=0.
		for v in sample:
			var dose=float(v) if v else -float(water)
			var risk=maxf(0.,dose-unknown)
			var utility=dose if largest else -dose-2.*risk
			if not largest and v==0:utility+=appetite*5.
			if not largest and options.size()>1:
				var replies=[]
				for j in visible:
					if j!=n:replies.append(float(shown[j]) if shown[j] else -float(water))
				if hidden>int(n not in shown):
					var rest=pool.duplicate()
					if n not in shown:rest.erase(v)
					if rest:
						var expected=0.
						for u in rest:expected+=float(u) if u else -float(water)
						replies.append(expected/rest.size())
				utility-=negamax(replies,1)
			total+=utility
		var expectation=total/sample.size()
		if expectation>score:
			score=expectation
			best=n
	return best

func prepare(bot,free,remaining,wet):
	seat=bot.id
	water=wet
	profile=bot.memory.habits
	belief=bot.belief
	streak=bot.memory.player_run
	appetite=profile.probability("water")
	unknown=remaining
	unseen=bot.menu.duplicate()
	for k in bot.aside:unseen.erase(bot.aside[k])
	# Only remove recognised doses. Other cups stay exchangeable after a sip.
	if not free:unseen.clear()

# UCB selection among the legal cards and the option to save the hand.
func choose(path,choices,vis):
	var pick=STOP
	var high=-INF
	var c=1.1*log(vis+2.)
	for id in choices:
		var child=path*33+id+2
		var n=visits.get(child,0)
		if not n:return id
		var u=values[child]/n+sqrt(c/n)
		if u>high:
			high=u
			pick=id
	return pick

func effect(card,us,them,weak,strong,ready):
	# A rollout uses capacity deltas. Real execution rechecks every target.
	var r=strength[card]
	var d=bonus[card]
	match card:
		0,3,19:
			var path=L.ai_path(card,us.y) if r==4 else 0
			d+=mini(us.x,Book.healing(card,r,path))-Book.penalty(card,r,path)
		1,2,8,10,14,15:d+=maxf(0.,9.-weak)*.6+(4 if card==10 else 1)
		4:d+=3.
		5:d+=strong-weak+2*r+(12 if ready else 0)
		6,27:d+=(8.+r*3. if card==6 else strong)*(.9 if ready else .35)
		7,11,12,21:d+=minf(maxf(0.,weak),5+r*3)+(6 if card==21 else 0)
		9:d+=4+3*r
		13:d+=strong*.75
		16:d+=maxf(0.,us.x-them+5*(r-1))-Book.penalty(card,r)
		17:d+=9.+6.*cautious
		18:d+=2.
		20:d+=2.*mini(us.x,9+3*r)-Book.penalty(card,r)
		22:d+=9+3*(r-1)
		23,29:d+=6.
		24:d+=5.*r
		25:d+=mini(12+3*r,maxi(0,them+15))
		26:d+=9+3*r
		28:d+=mini(us.x,12+3*r)
		30:d+=15. if us.y>.65 else 4.
	return d

func rollout(path,us,them,ours,theirs,lo,hi,stock,actions,depth,ratio,likely):
	var trace=[]
	var score=0.
	var spike=false
	var predicted=belief.predict(rng)
	var limit=mini(depth,actions.size())
	var saved=0.
	var parent=path
	for i in limit:
		var choices=[STOP]
		for card in actions:
			if card not in choices:choices.append(card)
		var action=choose(parent,choices,visits.get(parent,sims))
		parent=parent*33+action+2
		trace.append(parent)
		if action==STOP:break
		actions.erase(action)
		var support=spike if action==5 else 5 in actions and i+1<limit
		var value=effect(action,Vector2(us,ratio),them,lo,hi,support)
		# Protect a scarce counter when the observed combination is imminent.
		if action in [11,12,17,30] and ratio<.48 and predicted in [6,9,13,24,27]:
			value-=9.+4.*profile.probability("combo")
		if action==8 and profile.probability("reveal")>.36 and ratio<.55:value-=6.
		if action in [6,27]:spike=true
		if action in [0,3,19,22,28]:us=maxf(0.,us-value)
		if action==20:
			var transfer=minf(us,9+3*strength[action])
			us-=transfer
			if transfer>=theirs:value+=160.
		score+=value-4.
		if action in END:break
	for card in actions:
		saved=maxf(saved,(8. if card in [17,11,12,30] and predicted in [6,9,13,24,27] else 3.))
	var hp=ours-maxf(0.,lo)*.8+score*.4
	var enemy=theirs-(lo if rng.randf()<likely else (lo+hi)*.5)-score*.6
	for t in horizon:
		if hp<=0 or enemy<=0:break
		var attack=rng.randf()<(0.43 if streak>=3 else .57)
		var dose=sample_value()
		var swing=11. if predicted in [6,13,16,20,24,25,26,27] else 5.
		if not attack and predicted in [0,3,19,22,28]:enemy+=8.
		hp-=maxf(0.,dose*.77+(0 if attack else swing)-saved)
		saved=0.
		enemy-=sample_value()+(8 if attack else 0)
		if belief.offered:
			predicted=belief.offered[rng.randi_range(0,belief.offered.size()-1)]
			if predicted in [0,1,11] and rng.randf()>=.7:predicted=[0,1,11][rng.randi_range(0,2)]
		else:predicted=-1
	var equity=1. if enemy<=0 and hp>0 else 0. if hp<=0 else clampf(.5+(hp-enemy)*.006,0.,1.)
	var outcome=equity*.47+.53*clampf(.36+score*.011,0.,1.)
	for node in trace:
		visits[node]=1+visits.get(node,0)
		values[node]=outcome+values.get(node,0.)
		odds[node]=equity+odds.get(node,0.)

func search(bot,legal,free,us,their,cap,other_cap,wet,depth,tries,tree=null):
	best_line=[]
	visits={}
	values={}
	odds={}
	sims=0
	if not legal:return []
	rng.seed=bot.rng.randi()
	prepare(bot,free,cap-us,wet)
	horizon=clampi(depth+1,2,4)
	belief.forecast(profile,their)
	cautious=profile.probability("guard")
	var likely=maxf(profile.probability("weak"),profile.probability("reveal"))
	var ratio=float(us)/maxi(1,cap)
	for card in legal:
		bonus[card]=profile.advice(card,streak,belief.chance(0))
		strength[card]=L.ai_rank(seat,ratio)
	var lo=INF
	var hi=-INF
	var missing=0
	for k in free:
		if not bot.aside.has(k):
			missing+=1
			continue
		var v=bot.aside[k] if bot.aside[k]>0 else -wet
		lo=minf(lo,v)
		hi=maxf(hi,v)
	var start=Time.get_ticks_usec()
	var frame=start
	var elapsed=0
	for i in clampi(tries,200,1000):
		var low=lo
		var high=hi
		var remaining=unseen.duplicate()
		for j in missing:
			var v=remaining.pop_at(rng.randi_range(0,remaining.size()-1)) if remaining else sample_value()
			low=minf(low,v if v else -wet)
			high=maxf(high,v)
		rollout(1,us,their,cap-us,other_cap-their,low,high,legal.size(),legal.duplicate(),depth,ratio,likely)
		sims+=1
		if tree and i%32==31 and Time.get_ticks_usec()-frame>2200:
			elapsed+=Time.get_ticks_usec()-frame
			if sims>=200 and elapsed>22000:break
			await tree.process_frame
			frame=Time.get_ticks_usec()
	last_ms=.001*(elapsed+Time.get_ticks_usec()-frame)
	var path=1
	var available=legal.duplicate()
	available.append(STOP)
	for i in depth:
		var high=0
		var pick=STOP
		for c in available:
			var n=visits.get(path*33+c+2,0)
			if n>high:
				pick=c
				high=n
		if pick==STOP:break
		best_line.append(pick)
		available.erase(pick)
		path=path*33+pick+2
		if pick in END:break
	return best_line.duplicate()
