extends "res://Han/Sah/motor.gd"
# Independent, sober analysis. Only compare scores from the same completed depth.
const GRADES=["Brilliant","Cea mai bună","Excelentă","Bună","Imprecizie","Greșeală","Gafă","Forțată"]
const ICON=["!!","★","!","+","?!","?","??","—"]
const INK=["61ebe0","a7d588","c5db96","9dbfe3","ffca68","ff914b","ff655c","d3c7b1"]

static func elo_change(rating,other,result):
	return roundi(32.*(result-1./(1.+pow(10.,(float(other)-rating)/400.))))

# A legal capture of the offered piece must actually give up material.
# Cheap exchanges, hanging a queen for nothing and obvious recaptures do not count.
func sacrifice(p,m,q,reply):
	if ((reply>>7)&127)!=((m>>7)&127) or m>>14:return false
	var dest=(m>>7)&127
	var cost=C.VALUE[absi(q[dest])]-C.VALUE[absi(p[dest])]
	if cost<150 or absi(q[dest]) in [1,6]:return false
	var r=C.after(q,reply)
	for take in C.legal(r):
		if ((take>>7)&127)==dest and cost-C.VALUE[absi(r[dest])]<150:
			return false
	return true

static func score_text(score):
	if absi(score)>MATE-100:return ("+" if score>0 else "−")+"M%d"%ceili((MATE-absi(score))*.5)
	return "%+.2f"%(score*.01)

func review(p,m,prior={},max_nodes=28000):
	level=5
	budget=max_nodes
	nodes=0
	expired=false
	table.clear()
	branch=prior.duplicate()
	var legal=C.legal(p)
	if m not in legal:return {}
	var q=C.after(p,m)
	var replies=C.legal(q)
	var top=0
	var actual=0
	var best=m
	var depth=0
	var offered=false
	var key=hash_board(p)
	for d in range(1,5):
		ranked.clear()
		var base=search(p,d,-BIG,BIG,0)
		if expired:break
		var candidate=best_move
		branch[key]=branch.get(key,0)+1
		var played=base if candidate==m else -search(q,d-1,-BIG,BIG,1)
		branch[key]-=1
		if expired:break
		depth=d
		best=candidate
		actual=played if replies else (MATE-1 if C.check(q) else 0)
		top=maxi(base,actual)
		if d>=3 and (absi(top)>=MATE-48 or legal.size()>=16):break
	if not depth or cancelled:return {}
	var loss=clampi(top-actual,0,1200)
	if top>MATE-100 and actual>MATE-100:loss=mini(20,loss)
	elif top<MATE*-1+100:loss=0
	if depth>=3 and loss<=15 and actual>=-25 and legal.size()>1 and (actual>=MATE-99 or actual<400):
		for reply in replies:
			if sacrifice(p,m,q,reply):
				offered=true
				break
	var grade=1
	if legal.size()==1:grade=7
	elif offered:grade=0
	elif loss>=220:grade=6
	elif loss>=100:grade=5
	elif loss>=55:grade=4
	elif loss>=25:grade=3
	elif loss>5:grade=2
	return {"move":C.uci(m),"best":C.uci(best),"grade":grade,"score":actual,"loss":loss,"depth":depth,"accuracy":100.*exp(-loss/235.)}
