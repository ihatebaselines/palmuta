extends RefCounted

# A=0, J=10, Q=11, K=12. Index 0 is the front of a face-down stack.
const TRIES={0:1,10:2,11:3,12:4}
const Detector=preload("res://Han/AI/tipare.gd")
var patterns=Detector.CLASSIC
var pattern=0
var piles=[[],[]]
var center=[]
var turn=0
var claimant=-1
var attempts=0
var due=-1
var can_hit=false
var leader=0
var exclusive=-1
var remaining=0
var split=true
var previous=[]
var jackpot=false

# Public shuffle trace: packet sizes only. A packet never identifies a rank.
const CUT_END=.235
const WEAVE_END=.65
const DEAL_AT=.81
const INTERVAL=.0215
const FLIGHT=.235
const DEAL_END=2.18
var cut=26
var left_used=PackedInt32Array()

static func released(t:float)->int:
	return clampi(1+floori((t-DEAL_AT)/INTERVAL),0,52)

static func landed(t:float)->int:
	return released(t-FLIGHT)

func side_count(side:int,arrived:int)->int:
	return (arrived>>1)+(arrived%2 if leader==side else 0)

func shuffle_all(rng=null):
	if rng==null:
		rng=RandomNumberGenerator.new()
		rng.seed=randi()
	var pack=[]
	for rank in 13:
		for suit in 4:pack.append(Vector2i(rank,suit))
	# Fisher-Yates first, then a cut and proportional riffle. The final
	# permutation is uniform even given the entire visible weave.
	for i in range(pack.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=pack[j]
		pack[j]=pack[i]
		pack[i]=tmp
	cut=rng.randi_range(22,30)
	left_used.resize(53)
	left_used[0]=0
	var left=0
	var right=cut
	piles=[[],[]]
	for i in 52:
		var from_left=rng.randi_range(0,51-i)<cut-left
		piles[(leader+i)%2].append(pack[left if from_left else right])
		if from_left:left+=1
		else:right+=1
		left_used[i+1]=left
	split=false
	exclusive=-1
	remaining=0
	reset_round()

func reset_round():
	turn=leader
	claimant=-1
	attempts=0
	can_hit=false
	pattern=0
	due=-1
	jackpot=false
	center.clear()

func flip(sandwich=true):
	if due>=0 or piles[turn].is_empty():return null
	var card=piles[turn].pop_front()
	center.append(card)
	pattern=Detector.detect(center,patterns if sandwich else patterns & ~Detector.SANDWICH)
	can_hit=pattern!=0
	if TRIES.has(card.x):
		claimant=turn
		attempts=TRIES[card.x]
		turn=1-turn
	elif claimant>=0:
		attempts-=1
		if attempts==0:due=claimant
	else:turn=1-turn
	# On the last card allow a slap and, for a face, a live reply.
	if due<0 and piles[turn].is_empty():
		due=claimant if claimant>=0 and turn!=claimant else 1-turn
	return card

func award(winner):
	previous=center.duplicate()
	piles[winner].append_array(center)
	leader=winner
	reset_round()
	if piles[1-winner].is_empty():
		jackpot=true
		exclusive=winner
		remaining=2

func bonus():
	var who=exclusive
	remaining-=1
	if remaining==0:
		split=true
		exclusive=-1
	return who
