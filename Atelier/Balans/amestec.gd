extends SceneTree
# Fixed seeds, no real save, no simulation output files.
const Deck=preload("res://Han/razboi.gd")
const Mind=preload("res://Han/AI/jucator.gd")
const Names=["Nicu","Robi","Matei","Bora","Purcar","Petruț","Cipri","Mocan"]
var errors=0

func check(passed,msg):
	if not passed:
		if errors<12:printerr("FAIL ",msg)
		errors+=1

func cards():
	var a=Deck.new()
	var b=Deck.new()
	var rng=RandomNumberGenerator.new()
	var replay=RandomNumberGenerator.new()
	var hist=[]
	for i in 52:hist.append(0)
	var cuts={}
	rng.seed=123840
	replay.seed=rng.seed
	for i in 5200:
		a.leader=i%2
		b.leader=a.leader
		a.shuffle_all(rng)
		b.shuffle_all(replay)
		cuts[a.cut]=true
		check(a.piles==b.piles and a.left_used==b.left_used,"seed replay")
		check(a.piles[0].size()==26 and a.piles[1].size()==26 and a.turn==a.leader,"turn")
		var uniq={}
		var clean=true
		for j in 52:
			var c=a.piles[(a.leader+j)%2][j>>1]
			if c.x<0 or c.x>=13 or c.y<0 or c.y>=4:clean=false
			uniq[c]=true
			if j==0:hist[c.x*4+c.y]+=1
			var step=a.left_used[j+1]-a.left_used[j]
			if step<0 or step>1 or a.left_used[j+1]>a.cut or j+1-a.left_used[j+1]>52-a.cut:clean=false
		check(clean and uniq.size()==52 and a.left_used[52]==a.cut,"all cards and packets")
	check(cuts.size()==9 and hist.min()>45 and hist.max()<155,"cut variation / starting card spread")
	print("DEAL 5200 decks | ",cuts.size()," cuts | starts per card min/max ",hist.min(),"/",hist.max())
	for fps in [20.,30.,60.,120.,144.]:
		for leader in 2:
			a.leader=leader
			for i in ceili(Deck.DEAL_END*fps)+1:
				var t=i/fps
				var sent=Deck.released(t)
				var arrived=Deck.landed(t)
				var l=a.side_count(0,arrived)
				var r=a.side_count(1,arrived)
				check(sent>=arrived and l+r+sent-arrived+(52-sent)==52 and absi(l-r)<=1,"visual conservation")
				check(a.side_count(leader,arrived)>=a.side_count(1-leader,arrived),"leader first")
	check(Deck.landed(Deck.DEAL_END)==52,"last card arrives before input")

func personality():
	var old=1.1
	for id in [2,1,0,6,7,3,4,5]:
		var ai=Mind.new()
		ai.setup(id,1921)
		ai.meet({},345)
		var m=ai.memory
		var sober=m.chance()
		var base=m.tactic(9)
		var strength=0.
		var stage=0
		for i in 101:
			ai.sync(float(i),0.)
			var loss=ai.model.intensity()
			var beat=Mind.glass_stage(id,i/100.)
			check(loss>=strength and loss<=1. and beat>=stage,"monotone response")
			check(m.chance()>=.035 and m.chance()<=.36,"bluff range")
			if i==80:
				if id in [3,4,5,7]:check(loss<.23,"steady bosses")
				if id in [1,2]:check(loss>.7,"early impairment")
			strength=loss
			stage=beat
		check(strength<old,"ordered tolerance")
		old=strength
		check(stage==3 and absf(sober-m.chance())>.025,"distinct bluff response")
		if id in [2,3]:check(m.tactic(9)>base,"offense")
		if id==4:check(m.tactic(11,true)>m.tactic(9,true),"Purcar defensive")
		if id==5:check(m.tactic(20)>m.tactic(9),"Petruț transfer")
		print(Names[id]," impairment at limit ",snappedf(strength,.001)," bluff ",snappedf(sober,.001)," -> ",snappedf(m.chance(),.001))
		ai.sync(0.,0.)
		check(ai.model.intensity()==0. and is_equal_approx(m.chance(),sober),"water clears temporary pressure")
		ai.sync(97.,0.)
		ai.setup(id,1921)
		ai.meet({},345)
		check(ai.model.intensity()==0. and is_equal_approx(m.chance(),sober),"no carryover")
	var chess=preload("res://Han/AI/abur.gd").new()
	chess.reset(50,1600,1.45)
	check(is_equal_approx(chess.intensity(),.5),"chess curve unchanged")

func _init():
	cards()
	personality()
	print("SHUFFLE errors ",errors)
	quit(errors)
