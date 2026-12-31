extends SceneTree
# Seeded simulation. The observer sees one revealed card at a time.
const W=preload("res://Han/razboi.gd")
const A=preload("res://Han/AI/jucator.gd")
const NAMES=["Nicu","Robi","Matei","Bora","Purcar","Petruț","Cipri"]
var errors=0
func check(ok,why):
	if not ok:
		printerr("FAIL ",why)
		errors+=1

func trial(id,dose,hard,seed_value,count):
	var w=W.new()
	var a=A.new()
	var deck=RandomNumberGenerator.new()
	var player=RandomNumberGenerator.new()
	player.seed=seed_value+502
	deck.seed=seed_value
	a.setup(id,seed_value+41,dose,hard)
	var score=0
	for j in count:
		if w.split:
			w.shuffle_all(deck)
			a.split()
		for i in 52:
			var side=w.turn
			var card=w.flip()
			var move=a.observe(side,card,w.pattern,w.patterns,false)
			var delay=player.randf_range(.43,.88)
			var took=-1
			var reason="slap"
			if w.can_hit and (move[0] or player.randf()<.87):
				took=int(move[0] and (delay>=move[2] or player.randf()<.13))
			elif w.due>=0:
				took=w.due
				reason="figure"
			elif move[1]:
				took=0
				reason="rash"
			if took<0:continue
			score+=took
			a.feedback(took,reason,delay,w.can_hit)
			w.award(took)
			check(w.piles[0].size()+w.piles[1].size()==52,"conservation")
			for side_id in 2:check(a.visible[side_id].size()==w.piles[side_id].size(),"queue drift")
			if w.jackpot:
				check(w.remaining==2,"bonus")
				for k in 2:check(w.bonus()==took,"same winner")
				check(w.split,"redeal")
			break
	a.stats["wins"]=score
	return a.stats
func _init():
	var count=300
	var report=[]
	for hard in [false,true]:
		for dose in [0,50,95]:
			var rates=[]
			for i in [2,1,0,6,3,5,4]:
				var s=trial(i,dose,hard,83749,count)
				if i==2 and dose==0:check(s==trial(i,dose,hard,83749,count),"replay")
				check(s.possible>0 and s.valid>0 and s.opportunities>0,"statistics")
				check(s.correct==s.remember and s.correct<=s.opportunities,"public ranks only")
				rates.append(s.wins)
				print("TEST %s %d %d  hands=%d win=%.1f%% slap=%.1f%% false=%.2f%% delay=%.0fms recall=%.1f%% brier=%.4f" % [NAMES[i],int(hard),dose,count,100.*s.wins/count,100.*s.valid/s.possible,100.*s.wrong/s.seen,s.seconds*1000./s.valid,100.*s.correct/s.opportunities,s.brier/s.pred])
			report.append(rates)
	print("RESULT ",report," errors ",errors)
	quit(errors)