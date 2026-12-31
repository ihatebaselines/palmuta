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

func shuffle_all(rng=null):
	var pack=[]
	for rank in 13:
		for suit in 4:pack.append(Vector2i(rank,suit))
	if rng==null:pack.shuffle()
	else:
		for i in range(pack.size()-1,0,-1):
			var j=rng.randi_range(0,i)
			var tmp=pack[j]
			pack[j]=pack[i]
			pack[i]=tmp
	piles=[[],[]]
	for i in 52:piles[(leader+i)%2].append(pack[i])
	split=false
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
