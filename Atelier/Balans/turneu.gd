extends SceneTree
const C=preload("res://Han/Sah/pozitie.gd")
const A=preload("res://Han/Sah/motor.gd")
var err=0
var engine=A.new()
var elo=[1200.,1200.,1200.,1200.,1200.,1200.]
func check(v):
	if not v:
		err+=1
		printerr("FAIL at ",get_stack())
func _init():
	for i in 6:
		var p=C.position()
		var result=engine.choose(p,i,0.,101)
		print("CHECK ",i," ",C.uci(result.move)," ",result)
		check(result.move in C.legal(p))
		p=C.position("6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1")
		var m=engine.choose(p,i,0.,1234,1000).move
		check(C.end(C.after(p,m),{})=="Ai dat mat!")
	var seedn=0
	for i in 6:
		for j in range(i):
			for home in 2:
				var p=C.position()
				var players=[i,j] if not home else [j,i]
				var positions={}
				var score=.5
				seedn+=1
				for ply in 100:
					positions[C.key(p)]=positions.get(C.key(p),0)+1
					if C.end(p,positions)!="":
						if C.legal(p).is_empty() and C.check(p):score=float(ply%2)
						break
					var who=players[ply%2]
					var result=engine.choose(p,who,0.,seedn*142+ply,[100,270,440,670,900,1350][who])
					check(result.move in C.legal(p))
					p=C.after(p,result.move)
				var delta=24*(score-1./(1.+pow(10.,(elo[players[1]]-elo[players[0]])/400.)))
				elo[players[0]]+=delta
				elo[players[1]]-=delta
				print("MATCH ",players," ",score)
	print("SUMMARY 30 matches, capped nodes, Elo ",elo," errors ",err)
	quit(err)