extends RefCounted
# Exact categorical distribution over multisets, with bounded pruning on
# crowded late hands. No reference to the game, hidden hand or draw RNG.
const BASIC=[0,1,11]
const LIMIT=768
var weights={"":1.}
var offered=[]
var tracked={}
var seen={}
var confidence=[]
var marginal={}
var draws=0

func table(ids,amounts):
	offered=[]
	tracked={}
	for i in ids.size():
		var id=-1 if amounts[i]==0 else ids[i]
		offered.append(id)
		if id>=0:seen[id]=true

func follow(slot,source):
	if source<offered.size():tracked[slot]=offered[source]

func remixed():
	tracked.clear()

func likelihood(id):
	if id<0:return {}
	if id not in BASIC:return {id:1.}
	var p={0:.15,1:.15,11:.15}
	p[id]=.70
	return p

func append_card(key,id):
	var i=0
	while i<key.length() and key.unicode_at(i)<65+id:i+=1
	return key.insert(i,String.chr(id+65))

func normalize(next):
	if not next:return
	var keys=next.keys()
	if keys.size()>LIMIT:
		keys.sort_custom(func(a,b):return next[a]>next[b])
		keys.resize(LIMIT)
	var total=0.
	for k in keys:total+=next[k]
	if total<=0:return
	weights={}
	marginal={}
	for k in keys:
		var w=next[k]/total
		weights[k]=w
		var prev=-1
		for i in k.length():
			var card=k.unicode_at(i)-65
			if card!=prev:marginal[card]=marginal.get(card,0.)+w
			prev=card

func two_cards(a,b,destination,weight):
	for x in a:
		for y in b:
			var k=append_card(String.chr(x+65),y)
			destination[k]=destination.get(k,0.)+a[x]*b[y]*weight

func deal(slots):
	# A single drink or a public double order. The second sample cannot
	# be the same physical cup, even when both contain the same spirit.
	if slots.is_empty():return
	var pool=offered.duplicate()
	for index in tracked:pool.erase(tracked[index])
	var known=[]
	var unknown=0
	for slot in slots:
		if tracked.has(slot):known.append(tracked[slot])
		else:unknown+=1
	var next={}
	if unknown==2 and pool.size()>=2:
		for i in pool.size():
			for j in i:two_cards(likelihood(pool[i]),likelihood(pool[j]),next,1.)
	elif slots.size()==2 and known:
		var second=[known[1]] if known.size()>1 else pool
		for id in second:two_cards(likelihood(known[0]),likelihood(id),next,1.)
	else:
		for id in (known if known else pool):
			var dist=likelihood(id)
			for card in dist:
				var k=String.chr(card+65)
				next[k]=next.get(k,0.)+dist[card]
	merge_draw(next)

func hidden_gift():
	# A new card was observed, its face was not.
	var pool=seen.keys()
	for card in BASIC:
		if card not in pool:pool.append(card)
	var next={}
	for id in pool:next[String.chr(id+65)]=1.
	merge_draw(next)

func merge_draw(possibilities):
	if not possibilities:return
	var next={}
	for k in weights:
		for row in possibilities:
			var name=k
			for i in row.length():name=append_card(name,row.unicode_at(i)-65)
			next[name]=next.get(name,0.)+possibilities[row]*weights[k]
	draws+=1
	normalize(next)

func remove(card=-1):
	# A cast is public. A sale only tells the observer that one card left.
	var next={}
	for k in weights:
		if card>=0:
			var pos=k.find(String.chr(card+65))
			if pos<0:continue
			var key=k.erase(pos,1)
			next[key]=next.get(key,0.)+weights[k]
		else:
			for i in k.length():
				var key=k.erase(i,1)
				next[key]=next.get(key,0.)+weights[k]/k.length()
	if not next and card>=0:
		# A previously unobserved gift disproved every remaining hypothesis.
		remove()
	else:normalize(next)

func chance(card):
	return clampf(marginal.get(card,0.),0.,1.)

func forecast(habits,alcohol):
	# Possession and propensity are different. Weight only possible cards.
	confidence=[]
	var total=0.
	for card in marginal:
		var propensity=.19+.36*(1.-exp(-habits.counts.get(card,0.)*.6))
		if card==0:propensity=habits.probability("carafe") if alcohol>=50 else .12
		if card in habits.common:propensity+=.16
		if card==0 and alcohol==0:propensity=0.
		var q=chance(card)*minf(.98,propensity)
		if q>0:
			total+=q
			confidence.append([card,total])
	for row in confidence:row[1]/=maxf(1.,total)

func predict(rng):
	var draw=rng.randf()
	for row in confidence:
		if draw<row[1]:return row[0]
	return -1
