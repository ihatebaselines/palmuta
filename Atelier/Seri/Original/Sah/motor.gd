extends RefCounted
const C=preload("res://Han/Sah/pozitie.gd")
const NAMES=["Începător","Ușor","Mediu","Greu","Expert","Maestru"]
const DEPTH=[1,2,3,5,6,8]
const MS=[50,100,200,500,1000,2200]
const NOISE=[.8,.4,.15,.03,0.,0.]
const BASE=[620,910,1210,1560,1860,2200]
const MATE=30000
const BIG=32000
var zobrist=PackedInt64Array()
var pst=[]
var table={}
var history={}
var killers={}
var branch={}
var nodes=0
var budget=0
var until=0
var expired=false
var cancelled=false
var level=2
var best_move=0
var ranked=[]
var rng=RandomNumberGenerator.new()
var clockwork=preload("res://Han/AI/abur.gd").new()

func _init():
	rng.seed=34191
	for j in 128*14+170:zobrist.append((rng.randi()<<32)^rng.randi())
	for i in 128:
		var file=i&7
		var rank=i>>4
		var center=7-absi(file*2-7)/2.-absi(rank*2-7)/2.
		pst.append([0,roundi(6*rank+center*3),roundi(8*center)-21,roundi(5*center),rank*2,roundi(2*center),18 if rank==0 and file in [1,2,6] else -roundi(center*5)])

func hash_board(p:PackedInt32Array)->int:
	var key=zobrist[1792+p[C.RIGHTS]]^zobrist[1810+p[C.EP]]
	if p[C.SIDE]<0:key^=zobrist[1950]
	for i in 120:
		if i&136:continue
		if p[i]:key^=zobrist[(p[i]+6)*128+i]
	return key

func evaluate(p:PackedInt32Array)->int:
	var score=0
	for i in 120:
		if i&136 or not p[i]:continue
		var s=signi(p[i])
		var v=absi(p[i])
		score+=s*C.VALUE[v]
		if level==0:continue
		score+=s*pst[i if s>0 else i^112][v]
		if level<=1:continue
		if v==6:
			for d:int in [-1,0,1]:
				var guard=i+s*16+d
				if not guard&136 and p[guard]==s:score+=9*s
		elif v>1:
			for d:int in C.TYPES[v]:
				var b=i+d
				while not b&136 and p[b]*s<=0:
					score+=s*(1 if v>=4 else 3)
					if p[b] or v==2:break
					b+=d
	return score*p[C.SIDE]

func order(p:PackedInt32Array,moves:Array,hint:int,ply:int):
	var queue=[]
	var pair=killers.get(ply,[0,0])
	for m:int in moves:
		var x=m&127
		var y=(m>>7)&127
		var priority=history.get(m,0)
		if m==hint:priority=200000
		elif p[y] or m>>14:priority=60000+16*C.VALUE[absi(p[y])]+C.VALUE[m>>14]-C.VALUE[absi(p[x])]
		elif m in pair:priority=30000 if m==pair[0] else 20000
		queue.append((priority<<17)|m)
	queue.sort()
	queue.reverse()
	return queue

func search(p:PackedInt32Array,d:int,a:int,b:int,ply:int,quiet=0)->int:
	nodes+=1
	if cancelled or (budget>0 and nodes>budget) or (budget==0 and (nodes&63)==0 and Time.get_ticks_usec()>=until):
		expired=true
		return 0
	var pv=d>0
	var in_check=C.check(p)
	var start=a
	var hint=0
	var key=0
	var pos=0
	var high=-BIG
	var finding=0
	if ply>0 and (p[C.CLOCK]>=100 or C.bare(p)):return 0
	if pv:
		pos=hash_board(p)
		if branch.get(pos,0)>=2:return 0
		key=pos^(p[C.CLOCK]<<49)
		if table.has(key):
			var e=table[key]
			hint=e[0]
			if ply>0 and e[1]>=d:
				if e[3]==0 or (e[3]<0 and e[2]<=a) or (e[3]>0 and e[2]>=b):return e[2]
	else:
		var stand=evaluate(p)
		if quiet>=6:return stand
		if not in_check:
			if level<=1 or stand>=b:return stand
			high=stand
			a=maxi(a,stand)
	var k=C.WK if p[C.SIDE]>0 else C.BK
	var count=0
	var queue=order(p,C.pseudo(p,not pv and not in_check),hint,ply)
	if pv:branch[pos]=branch.get(pos,0)+1
	for encoded:int in queue:
		var m=encoded&131071
		var q=C.after(p,m)
		if C.attacked(q,q[k],q[C.SIDE]):continue
		var score=0
		if count and pv and level>=3:
			score=-search(q,d-1,-a-1,-a,ply+1)
			if not expired and score>a and score<b:score=-search(q,d-1,-b,-a,ply+1)
		else:
			var wide=ply==0 and level<3
			score=-search(q,d-1,-b,-start if wide else -a,ply+1,0 if pv else quiet+1)
		if expired:break
		count+=1
		if not ply:ranked.append([score,m])
		if score>high:
			high=score
			finding=m
		a=maxi(a,score)
		if a>=b:
			if pv and not p[(m>>7)&127]:
				var prev=killers.get(ply,[0,0])
				if m!=prev[0]:killers[ply]=[m,prev[0]]
				history[m]=mini(15000,history.get(m,0)+d*d)
			break
	if pv:branch[pos]-=1
	if expired:return 0
	if not count and (pv or in_check):return -MATE+ply if in_check else 0
	if pv:
		if ply==0:best_move=finding
		if absi(high)<MATE-100:table[key]=[finding,d,high,-1 if high<=start else (1 if high>=b else 0)]
	return high

# Match mode uses a wall clock. Simulation mode uses an exact node budget.
func choose(p:PackedInt32Array,tier:int,amount:float,seed_value:int,work=0,prior={}):
	level=clampi(tier,0,5)
	clockwork.reset(amount,BASE[level],1.45)
	rng.seed=seed_value
	budget=work
	var began=Time.get_ticks_usec()
	until=began+MS[level]*1000
	expired=false
	nodes=0
	table.clear()
	killers.clear()
	history.clear()
	branch=prior.duplicate()
	var moves=C.legal(p)
	if not moves:return {"move":0}
	var top=moves[0]
	var completed=0
	var candidates=[]
	var score=0
	var limit=clockwork.depth(DEPTH[level])
	for d in range(1,limit+1):
		ranked=[]
		var current=search(p,d,-BIG,BIG,0)
		if expired:break
		score=current
		top=best_move
		candidates=ranked
		completed=d
		if abs(score)>=MATE-48:break
	if absi(score)<MATE-99 and rng.randf()<minf(.98,NOISE[level]+clockwork.miss()):
		var options=[]
		var tolerance=roundi([90,65,41,20,12,8][level]+68*clockwork.intensity())
		# Null-window scores are bounds. Re-evaluate dubious alternatives
		# before randomising, or use only exactly scored lower tiers.
		for e in candidates:
			if e[0]<score-tolerance or e[1]==top:continue
			if level>=3 and completed>1:
				if expired:break
				var exact=-search(C.after(p,e[1]),completed-1,-BIG,BIG,1)
				if expired or exact<score-tolerance:continue
			options.append(e[1])
		if options:top=options[rng.randi_range(0,options.size()-1)]
	return {"move":top,"score":score,"depth":completed,"limit":limit,"nodes":nodes,"ms":(Time.get_ticks_usec()-began)/1000.,"elo":clockwork.rating(),"error":clockwork.miss(),"index":clockwork.intensity(),"seed":seed_value}
