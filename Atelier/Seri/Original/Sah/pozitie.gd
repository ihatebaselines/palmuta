extends RefCounted

# 0x88 mailbox, a1 = 0. Signed pieces P N B R Q K. Extra cells store the
# side, castling rights, en passant square, halfmove clock and both kings.
const SIDE=128
const RIGHTS=129
const EP=130
const CLOCK=131
const WK=132
const BK=133
const N=[-33,-31,-18,-14,14,18,31,33]
const D=[-17,-15,15,17]
const O=[-16,-1,1,16]
const K=[-17,-16,-15,-1,1,15,16,17]
const TYPES=[[],[],N,D,O,K,K]
const START="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
const CORNER={0:2,7:1,112:8,119:4}
const VALUE=[0,100,319,333,504,930,20000]

static func sq(x:String)->int:
	return "abcdefgh".find(x[0])+16*(int(x[1])-1)
static func name_at(i:int)->String:
	return "abcdefgh"[i&7]+str(1+(i>>4))
static func uci(m:int)->String:
	return name_at(m&127)+name_at((m>>7)&127)+("  nbrq"[m>>14] if m>>14 else "")

static func position(fen:=START)->PackedInt32Array:
	var p=PackedInt32Array()
	p.resize(134)
	var fields=fen.split(" ")
	var i=112
	for c in fields[0]:
		if c=="/":i-=24
		elif c.is_valid_int():i+=int(c)
		else:
			var v=" pnbrqk".find(c.to_lower())*(1 if c.to_upper()==c else -1)
			p[i]=v
			if absi(v)==6:p[WK if v>0 else BK]=i
			i+=1
	p[SIDE]=1 if fields[1]=="w" else -1
	for r in fields[2]:
		if r!="-":p[RIGHTS]|=1<<"KQkq".find(r)
	p[EP]=-1 if fields[3]=="-" else sq(fields[3])
	p[CLOCK]=int(fields[4]) if fields.size()>4 else 0
	return p

static func attacked(p:PackedInt32Array,at:int,s:int)->bool:
	for z:int in [at-16*s-1,at-16*s+1]:
		if (z&136)==0 and p[z]==s:return true
	for d:int in N:
		var b=at+d
		if (b&136)==0 and p[b]==2*s:return true
	for d:int in K:
		var b=at+d
		while (b&136)==0:
			var v=p[b]*s
			if v:
				if v==5 or (v==6 and b==at+d) or v==(3 if absi(d) in [15,17] else 4):return true
				break
			b+=d
	return false

static func check(p:PackedInt32Array)->bool:
	return attacked(p,p[WK if p[SIDE]>0 else BK],-p[SIDE])

static func after(p:PackedInt32Array,m:int)->PackedInt32Array:
	var a=m&127
	var b=(m>>7)&127
	var s=p[SIDE]
	var v=p[a]*s
	var q=p.duplicate()
	q[a]=0
	q[b]=(s*(m>>14) if m>>14 else p[a])
	q[SIDE]=-s
	q[CLOCK]=0 if v==1 or p[b] else p[CLOCK]+1
	q[EP]=-1
	if v==1:
		if b==p[EP]:q[b-16*s]=0
		if absi(b-a)==32:q[EP]=a+16*s
	if v==6:
		q[WK if s>0 else BK]=b
		q[RIGHTS]&=12 if s>0 else 3
		if absi(a-b)==2:
			var step=signi(b-a)
			q[a+(3 if step>0 else -4)]=0
			q[a+step]=4*s
	q[RIGHTS]&=~(CORNER.get(a,0)|CORNER.get(b,0))
	return q

static func pawn(out:Array,m:int,b:int):
	if b<8 or b>=112:
		for v:int in [5,4,3,2]:out.append(m|(v<<14))
	else:out.append(m)

static func pseudo(p:PackedInt32Array,captures=false)->Array:
	var s=p[SIDE]
	var out=[]
	for a in 120:
		if a&136:continue
		var v=p[a]*s
		if v<=0:continue
		if v==1:
			var b=a+16*s
			if p[b]==0 and (not captures or b<8 or b>=112):
				pawn(out,a|(b<<7),b)
				if (a>>4)==(1 if s>0 else 6) and p[b+16*s]==0:out.append(a|((b+16*s)<<7))
			for z:int in [b-1,b+1]:
				if (z&136)==0 and (p[z]*s<0 or (z==p[EP] and p[z-s*16]==-s)):pawn(out,a|(z<<7),z)
			continue
		for d:int in TYPES[v]:
			var b=a+d
			while (b&136)==0:
				if p[b]*s>0:break
				if not captures or p[b]:out.append(a|(b<<7))
				if p[b] or v==2 or v==6:break
				b+=d
		if v==6 and not captures and a==(4 if s==1 else 116) and p[RIGHTS] and not attacked(p,a,-s):
			for d:int in [-1,1]:
				var rook=a+(3 if d==1 else -4)
				if not (p[RIGHTS]&CORNER[rook]) or p[rook]!=4*s:continue
				if p[a+d] or p[a+d*2] or (d<0 and p[a-3]):continue
				if not attacked(p,a+d,-s):out.append(a|((a+2*d)<<7))
	return out

static func legal(p:PackedInt32Array)->Array:
	var out=[]
	var k=WK if p[SIDE]==1 else BK
	for m:int in pseudo(p):
		var q=after(p,m)
		if not attacked(q,q[k],q[SIDE]):out.append(m)
	return out

static func bare(p:PackedInt32Array)->bool:
	var n=0
	var color=-1
	var knight=false
	for i in 120:
		if i&136:continue
		match absi(p[i]):
			1,4,5:return false
			2:
				knight=true
				n+=1
			3:
				var c=(i+(i>>4))&1
				if color>=0 and color!=c:return false
				color=c
				n+=1
	return n<=1 or not knight

static func key(p:PackedInt32Array)->String:
	var q=p.slice(0,CLOCK)
	if p[EP]>=0:
		q[EP]=-1
		for m:int in legal(p):
			if ((m>>7)&127)==p[EP] and absi(p[m&127])==1:q[EP]=p[EP]
	return Marshalls.raw_to_base64(q.to_byte_array())

static func end(p:PackedInt32Array,history:Dictionary)->String:
	if legal(p).is_empty():
		if check(p):return "Ai dat mat!" if p[SIDE]<0 else "Răzvan a dat mat."
		return "Remiză prin pat"
	if bare(p):return "Remiză · material insuficient"
	if p[CLOCK]>=100:return "Remiză · 50 de mutări"
	if history.get(key(p),0)>=3:return "Remiză · triplă repetare"
	return ""