extends SceneTree
const A=preload("res://Han/Sah/analiza.gd")
const C=preload("res://Han/Sah/pozitie.gd")
func _init():
	var errors=0
	for pair in [[C.START,"e2e4",-1],["r5k1/5ppp/8/8/8/8/4QPPP/4R1K1 w - - 0 1","e2e8",0],["r5k1/5ppp/8/8/8/8/4RPPP/4R1K1 w - - 0 1","e2e8",1],["r5k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1","e1e8",6],["6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1","e1e8",1]]:
		var a=A.new()
		var t=Time.get_ticks_msec()
		var p=C.position(pair[0])
		var move=C.legal(p).filter(func(m):return C.uci(m)==pair[1])
		if not move:
			printerr("invalid ",pair[1])
			errors+=1
			continue
		var score=a.review(p,move[0])
		print(score," ",Time.get_ticks_msec()-t," ms, ",a.nodes," nodes")
		if not score or (pair[2]>=0 and score.grade!=pair[2]):errors+=1
	if A.elo_change(1200,1200,1.)!=16 or A.elo_change(1200,1200,0.)!=-16 or A.elo_change(1200,1200,.5)!=0:errors+=1
	print("EVALUARE ",errors)
	quit(errors)
