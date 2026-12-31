extends RefCounted
# Beta posteriors, fractional evidence after forgetting. Only exposed actions
# enter the log. Hearsay never becomes direct evidence in the next inn.
const KEYS=["carafe","reveal","transfer","heal","poison","guard","income","water","weak","bank","build","combo","transfer_first","reserve"]
const DEFENCE=[0,3,7,11,12,17,19,21,22,28,30]
const ATTACK=[5,6,9,13,16,20,24,25,26,27]
var mine={}
var heard={}
var fresh={}
var sequence=[]
var counts={}
var pairs={}
var prior_pairs={}
var common=[]
var prev=[]
var observed={}
var before=0
var active=false
var automatic=false
var slot=0

func update(key,yes):
	var score=Vector2(float(yes),1.)
	fresh[key]=fresh.get(key,Vector2.ZERO)+score
	mine[key]=mine.get(key,Vector2.ZERO)+score

func probability(key):
	var obs=mine.get(key,Vector2.ZERO)+heard.get(key,Vector2.ZERO)
	return (1.+obs.x)/(4.+obs.y)

func begin(saved,hall,id,trust):
	slot=id
	mine.clear()
	heard.clear()
	fresh.clear()
	sequence=[]
	observed={}
	prev=[]
	common=[]
	active=false
	for k in KEYS:
		mine[k]=saved.get("habits",{}).get(k,Vector2.ZERO)*.74
		heard[k]=hall.get("habits",{}).get(k,Vector2.ZERO)*trust
	counts=saved.get("casts",{}).duplicate()
	pairs=saved.get("pairs",{}).duplicate()
	prior_pairs=hall.get("pairs",{}).duplicate()
	for k in counts:counts[k]*=.72
	for k in pairs:pairs[k]*=.72
	for k in prior_pairs:prior_pairs[k]*=trust
	preferred()

func preferred():
	var top=.4
	common=[]
	for k in pairs.merged(prior_pairs):
		var score=pairs.get(k,0.)+prior_pairs.get(k,0.)
		if score>top:
			common=[int(k)/32,int(k)%32]
			top=score

func start_hand(amount,exposed):
	sequence=[]
	active=true
	before=amount
	automatic=exposed

func cast(card,rank=1):
	counts[card]=counts.get(card,0.)+1.
	if rank>1 and active:observed.upgraded=true
	if sequence:
		var pair=32*sequence.back()+card
		pairs[pair]=pairs.get(pair,0.)+1.
		observed[pair]=observed.get(pair,0.)+1.
		preferred()
	sequence.append(card)

func end_hand(weak=false,water=false,had_choice=false,used_water=false,cap=80):
	if not active:return
	active=false
	if before>=50:update("carafe",0 in sequence)
	update("reveal",automatic or sequence.any(func(i):return i in [1,2,8,10,14,15]))
	update("guard",sequence.any(func(i):return i in [7,11,17,21,30]))
	update("poison",sequence.any(func(i):return i in [5,6,27]))
	update("income",sequence.any(func(i):return i in [4,18,28]))
	update("build",cap>=100 or observed.has("upgraded"))
	var heal=sequence.any(func(i):return i in [0,3,19,22,28])
	var trans=sequence.any(func(i):return i in [16,20])
	update("heal",heal)
	update("transfer",trans)
	if trans and heal:
		var order=sequence.filter(func(i):return i in [0,3,16,19,20,22,28])
		update("transfer_first",order[0] in [16,20])
	if had_choice:
		update("weak",weak)
		if water:update("water",used_water)
	update("combo",sequence.size()>1)
	update("bank",sequence.is_empty())
	if before>cap*.6:update("reserve",heal or sequence.any(func(i):return i in DEFENCE))
	if sequence:prev=sequence.duplicate()

func save(entry,hall):
	entry.habits=mine.duplicate()
	entry.casts=counts.duplicate()
	entry.pairs=pairs.duplicate()
	var relay={}
	for k in KEYS:
		relay[k]=hall.get("habits",{}).get(k,Vector2.ZERO)*.6+fresh.get(k,Vector2.ZERO)
	hall.habits=relay
	var news=hall.get("pairs",{}).duplicate()
	for k in news:
		news[k]*=.6
		if news[k]<.05:news.erase(k)
	for k in observed:
		if k is int:news[k]=news.get(k,0.)+observed[k]
	hall.pairs=news

# Signed prior in units of remaining capacity. Never grants a card.
func advice(card,streak,carafe_chance=0.):
	var score=0.
	if card==25:score+=12.*probability("carafe")*carafe_chance+7.*probability("build")
	if card in [9,20,24,25,26]:score+=6.*(probability("income")+probability("bank"))
	if card in [0,3,19,22,28]:score+=8.*probability("transfer")
	if card in [26,25,9]:score+=8.*probability("heal")
	if card==8:score+=9.*probability("reveal")
	if card in [11,12,17,21,30]:score+=9.*probability("poison")
	if card in [6,16,20,25,27]:score+=7.*probability("guard")
	if card in [5,13,25]:score+=6.*probability("reserve")
	if card in [2,8,10]:score+=6.*probability("water")
	if common:
		if common[0] in ATTACK and card in DEFENCE:score+=5.
		if common[0] in DEFENCE and card in [16,20,25,26]:score+=6.
	if streak>=3:score+=5. if card in [5,13,17,25,26] else 0.
	return score

