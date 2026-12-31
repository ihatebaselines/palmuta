extends SceneTree
# Successful full routes only. Report gross earnings before buying upgrades,
# excluding the starting purse, staked principal, reroll costs and skill bonuses.
const Bank=preload("res://Han/venit.gd")
const Book=preload("res://Han/registru.gd")
const Run=preload("res://Han/han.gd")
var rng=RandomNumberGenerator.new()
func roll(p):
	return rng.randf()<p
func campaign():
	var d=Run.NEW.duplicate(true)
	var gained=0
	for day in 6:
		d.day=day
		Bank.next_day(d)
		if roll(.65):d.purse.task=rng.randi_range(0,3)
		var jobs=rng.randi_range(0,3) if roll(.65) else 0
		for j in jobs:gained+=Bank.SHIFTS[j]
		for sale in rng.randi_range(0,2):
			d.card_levels[0]=rng.randi_range(1,mini(3,day+1))
			gained+=Bank.sell(d,0)
		if day>=1 and roll(.5):gained+=1
		if day>0 and roll(.23):gained+=Bank.collect(d,Bank.DUELS[rng.randi_range(0,day-1)],roll(.8),roll(.4))
		if day<5:gained+=Bank.collect(d,Bank.DUELS[day],roll(.8),roll(.4))
	for seat in [7,4,5]:gained+=Bank.collect(d,seat,roll(.85),roll(.5))
	for level in rng.randi_range(1,3):
		gained+=Bank.chess_prize(d,level)
		d.chess.append(level)
	if roll(.7):gained+=Bank.treasure(d,"Aur")
	if roll(.6):gained+=Bank.treasure(d,"Carte")
	if roll(.48):d.pages=[0,1,2]
	gained+=Bank.claim_cache(d)
	assert(Bank.claim_cache(d)==0)
	return gained
func _init():
	rng.seed=515224
	var amounts=[]
	var total=0
	var inside=0
	for i in 10000:
		var income=campaign()
		amounts.append(income)
		total+=income
		if income>=1200 and income<=1600:inside+=1
	amounts.sort()
	var d=Run.NEW.duplicate(true)
	var cost_iii=0
	var cost_iv=0
	for id in Book.R.ART.size():
		for rank in range(1,4):
			d.card_levels[id]=rank
			var price=Book.card_price(d,id)
			if rank<3:cost_iii+=price
			cost_iv+=price
	assert(cost_iii==1550 and cost_iv==3410)
	print("Complete upgrades III/IV ",[cost_iii,cost_iv])
	print("10000 full runs, gross lei | p10 ",amounts[1000]," median ",amounts[5000]," p90 ",amounts[9000]," mean ",total/10000.," within 1200-1600 ",inside)
	quit()