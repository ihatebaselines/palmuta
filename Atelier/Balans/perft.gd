extends SceneTree
const C=preload("res://Han/Sah/pozitie.gd")
var err=0
func perft(p,d):
	if d==0:return 1
	var sum=0
	for m in C.legal(p):sum+=perft(C.after(p,m),d-1)
	return sum
func _init():
	for t in [[C.START,3,8902],["r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1",3,97862],["8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1",3,2812],["r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1",3,9467]]:
		var v=perft(C.position(t[0]),t[1])
		print("CHECK perft ",v," / ",t[2])
		err+=int(v!=t[2])
	quit(err)