extends RefCounted
const DOUBLE=1
const SANDWICH=2
const ENDS=4
const TRIPLE=8
const COUPLE=16
const RUN=32
const CLASSIC=DOUBLE|SANDWICH

static func detect(cards,mask):
	var n=cards.size()
	if n<2:return 0
	var a=cards[-1].x
	var b=cards[-2].x
	var p=0
	if a==b:p|=DOUBLE
	if mini(a,b)==11 and maxi(a,b)==12:p|=COUPLE
	if n>=3:
		var c=cards[-3].x
		if a==c:
			p|=SANDWICH
			if a==b:p|=TRIPLE
		if a-b==b-c and absi(a-b)==1:p|=RUN
	if n>3 and cards[0].x==a:p|=ENDS
	return p&mask