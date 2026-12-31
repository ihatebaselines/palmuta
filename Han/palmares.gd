extends RefCounted
# Per-save history. A bottle grants a chance to draw, never a discovery by itself.
const R=preload("res://Han/reguli.gd")
const DUELS=[2,1,0,6,3,5,4,7]
const FEATS=["first","all","chess","pages","friend","thread","stories","ending","legend","heirs"]

static func record(d,id):
	if id is int and id>=0 and id<R.ART.size() and id not in d.found_cards:
		d.found_cards.append(id)

static func restore(d):
	# Old saves retained the last card played and the card used in a past victory.
	var cards=d.found_cards
	d.found_cards=[]
	for id in cards:record(d,id)
	for foe in DUELS:
		var memory=d.rivals.get(str(foe),{})
		if memory is Dictionary:
			record(d,memory.get("card",-1))
			record(d,memory.get("counter",-1))
	var saved=d.badges
	d.badges=[]
	for key in saved:
		if (key in FEATS or key in DUELS) and key not in d.badges:d.badges.append(key)
	update(d)

static func award(d,key,done):
	if done and key not in d.badges:d.badges.append(key)

static func update(d):
	# The first five seats follow the story. Secret duels don't advance the day.
	for i in DUELS.size():
		var foe=DUELS[i]
		var memory=d.rivals.get(str(foe),{})
		var beaten=memory is Dictionary and memory.get("beaten",0)>0
		match foe:
			5:beaten=beaten or "Petruț_invins" in d.keys
			4:beaten=beaten or "Purcar_invins" in d.keys
			7:beaten=beaten or d.somes
			_:beaten=beaten or d.day>i
		award(d,foe,beaten)
	award(d,"legend",not d.get("paths",{}).is_empty())
	award(d,"heirs",range(23,31).all(func(i):return i in d.found_cards))
	award(d,"first",not d.found_cards.is_empty())
	award(d,"all",d.found_cards.size()==R.ART.size())
	award(d,"chess",not d.chess.is_empty())
	award(d,"pages",d.pages.size()>=3)
	award(d,"friend",d.friendship.get("trust",20)>=60)
	award(d,"thread",["fir_0","fir_1","fir_2","fir_3"].all(func(k):return k in d.keys))
	award(d,"stories",d.stories.size()>=4)
	award(d,"ending",not d.ending.is_empty())
