extends Control
const TITLES=["Banii din pod","Firul de mătase","Scoarța bunicii"]
const GIFTS=["Nesațul   ·   +15 rezistență","Trufia   ·   +250 ms până la palma rivalului","Desfrâul   ·   −4 la fiecare pahar cu alcool"]
const INTRO=[
	["Alege două sume egale","care împart o latură.","A doua le adună.","","Lasă un singur bănuț","în valoare de 128.","Câmpurile libere rămân","acolo unde le-ai lăsat."],
	["Pornește de la 1.","Treci prin toate nodurile","în ordine și termină la 11.","","Acoperă fiecare pătrat","o dată, fără diagonale.","Evită cusăturile roșii.","Poți trage și cu mouse-ul."],
	["Alege două colțuri opuse","pentru fiecare petic.","Cifra arată câte celule","trebuie să cuprindă.","","Un singur număr pe petic.","Fără goluri sau suprapuneri.","Poți începe din orice colț."]]
const LIMIT=[20.,20.,20.]
const INK=Color("351818")
const GOLD=Color("ffcd84")
const PALE=Color("fff0d9")
const LOOM=["a02e24","146669","66458b","995219","325886","725b31","87395a","346a46","844334","475678","1d6477"]
var PIN={}
var STITCH=[]
var MARK={}
var solution=[]
var attempt=1
var layout=["","",""]
var h
var host
var index
var n
var size_cell
var state=[]
var saved=[]
var active=-1
var next=1
var timer=0.
var result=""
var text=""
var hover=-1
var drag=-1
var action=""
var targets=[]
var elapsed=0.
var glow=0.
var started=false

func setup(game,owner_node):
	h=game
	host=owner_node
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()

func adjacent(i):
	var a=[]
	for j in [i-n,i+n,i-1,i+1]:
		if j>=0 and j<n*n and near(i,j):a.append(j)
	return a

func roll():
	solution=[]
	PIN={}
	STITCH=[]
	MARK={}
	state=[]
	if index==0:
		# Reverse legal merges. The reversed history always yields a single 128.
		state.resize(16)
		state.fill(0)
		state[randi_range(0,15)]=128
		for j in 15:
			var opts=[]
			for i in 16:
				if state[i]<2:continue
				for a in adjacent(i):
					if not state[a]:opts.append([a,i])
			if not opts:break
			var pair=opts.pick_random()
			state[pair[1]]/=2
			state[pair[0]]=state[pair[1]]
			solution.push_front(pair)
		if solution.size()<15:return ""
	elif index==1:
		# Random backbite moves preserve a Hamiltonian walk.
		var path=[]
		for j in 49:path.append(j if (floori(j/7.))%2==0 else floori(j/7.)*7+6-j%7)
		for j in 105:
			if randf()<.5:path.reverse()
			var k=path.find(adjacent(path.back()).pick_random())
			var tail=path.slice(k+1)
			tail.reverse()
			path=path.slice(0,k+1)+tail
		for i in 11:PIN[path[0 if i==0 else (48 if i==10 else roundi(i*4.8)+randi_range(-1,1))]]=i+1
		var seams=[]
		for i in path:
			solution.append([i])
			for j in adjacent(i):
				if j>i and absi(path.find(i)-path.find(j))>1:seams.append([i,j])
		seams.shuffle()
		STITCH=seams.slice(0,13)
	else:
		state.resize(49)
		state.fill(0)
		var areas=[Rect2i(0,0,n,n)]
		for j in 10:
			var pool=[]
			for a in areas:
				for side in 2:
					for s in range(1,a.size[side]):
						if mini(s,a.size[side]-s)*a.size[1-side]>=2:pool.append([a,side,s])
			if not pool:return ""
			var split=pool.pick_random()
			var a=split[0]
			var b=a
			var axis=split[1]
			areas.erase(a)
			a.size[axis]=split[2]
			b.position[axis]+=split[2]
			b.size[axis]-=split[2]
			areas.append_array([a,b])
		for a in areas:
			var k=a.position.y*n+a.position.x
			MARK[k+randi_range(0,a.size.x-1)+n*randi_range(0,a.size.y-1)]=a.get_area()
			solution.append([k,(a.end.y-1)*n+a.end.x-1])
	return str([state,PIN,MARK,STITCH])

func retry():
	if index in h.data.pages and result and timer>0:return
	if attempt<2:start(index,2)
	else:close()

func start(k,trial=1):
	attempt=trial
	h.cue("Aripi",-5.)
	index=k
	n=4 if k==0 else 7
	size_cell=560./n
	var key=roll()
	while not key or key==layout[k]:key=roll()
	layout[k]=key
	saved=[]
	active=-1
	drag=-1
	next=1
	text="Timpul începe la prima alegere."
	result=""
	timer=LIMIT[k]
	started=false
	hover=-1
	h.theatre.hide()
	h.dialog.hide()
	h.player_badge.hide()
	h.hud.get_node("Benzi").hide()
	h.mode="file"
	show()
	queue_redraw()

func close():
	hide()
	h.hud.get_node("Benzi").show()
	host.story()

func undo():
	if not saved or result:return
	var s=saved.pop_back()
	state=s[0]
	next=s[1]
	active=-1
	text="Ai întors o filă."
	h.sound("carte",-6)

func commit():
	saved.append([state.duplicate(),next])
	glow=1.
	text=""
	h.sound("carte",-6)

func win():
	if result:return
	result="ok bro, m-ai bătut :))"
	if index not in h.data.pages:
		h.data.pages.append(index)
		if h.data.pages.size()==3 and 29 not in h.data.unlocked:
			h.data.unlocked.append(29)
			result="Ai câștigat Sake • Manuscrisul"
		if index==0:h.sync_capacity()
		h.commit()
	h.sound("Descantec",-3)
	text=GIFTS[index]

func center(i):
	return Vector2((size.x-560.)/2.,80.)+Vector2((i%n)+.5,(i/n)+.5)*size_cell
func cell(pos):
	var xy=(pos-Vector2((size.x-560.)/2.,80.))/size_cell
	if xy.x<0 or xy.y<0 or xy.x>=n or xy.y>=n:return -1
	return floori(xy.y)*n+floori(xy.x)
func near(a,b):
	return absi(a%n-b%n)+absi(a/n-b/n)==1

func choose(i):
	if i<0 or i>=n*n or result:return
	started=true
	if index==1:
		if state:
			var prev=state.back()
			if prev==i:return
			if state.size()>1 and i==state[-2]:
				undo()
				return
			if i in state or not near(prev,i) or [prev,i] in STITCH or [i,prev] in STITCH:
				text="Urmează firul, o latură pe rând."
				return
		elif PIN.get(i,0)!=1:
			text="Începe la nodul 1."
			return
		if PIN.get(i,next)!=next or (PIN.get(i,0)==11 and state.size()!=48):
			text="Urmează nodul %d. Închei pe 11."%next
			return
		commit()
		state.append(i)
		if i in PIN:next+=1
		if state.size()==49:win()
		return
	if index==0 and state[i]==0:return
	if index==2 and state[i]!=0:
		text="Locul acesta e deja cusut."
		return
	if active<0 or i==active:
		active=i if active!=i else -1
		text=""
		return
	var a=active
	active=-1
	if index==0:
		if not near(a,i) or state[a]!=state[i]:
			text="Alege doi vecini egali."
			return
		commit()
		state[i]+=state[a]
		state[a]=0
		if state[i]==128:win()
	else:
		var patch=[]
		var count=0
		var amount=0
		for row in range(mini(a/n,i/n),maxi(a/n,i/n)+1):
			for col in range(mini(a%n,i%n),maxi(a%n,i%n)+1):
				var s=row*n+col
				if state[s]:
					text="Aici se suprapun două petice."
					return
				patch.append(s)
				if s in MARK:
					count+=1
					amount=MARK[s]
		if count!=1 or patch.size()!=amount:
			text="Un număr, exact atâtea locuri."
			return
		commit()
		for q in patch:state[q]=saved.size()
		if 0 not in state:win()

func handle(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_ESCAPE:close()
		elif e.physical_keycode==KEY_Z:undo()
		elif e.physical_keycode==KEY_R:retry()
	if e is InputEventMouseMotion:
		hover=cell(e.position)
		if index==1 and e.button_mask&MOUSE_BUTTON_MASK_LEFT and drag>=0:choose(hover)
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		var i=cell(e.position)
		if e.pressed:
			for item in targets:
				if item[0].has_point(e.position):
					item[1].call()
					return
			drag=i
			choose(i)
		else:
			if drag>=0 and i!=drag and active==drag and index!=1:choose(i)
			drag=-1
	queue_redraw()

func _process(dt):
	if not visible:return
	elapsed+=dt
	glow=maxf(0.,glow-dt*3.)
	if started and not result:
		timer=maxf(0.,timer-dt)
		if timer<=0:
			result="prea târziu, bro"
			text="mai bagi una?   ·   R" if attempt==1 else "gata, două din două. hai să mai vorbim."
	queue_redraw()

func word(t,at,w,sz,col=PALE,serif=false):
	draw_string(h.velvet.serif if serif else h.velvet.text_font,at,t,HORIZONTAL_ALIGNMENT_CENTER,w,sz,col)
func option(label,y,fn):
	var r=Rect2(size.x-316,y,264,48)
	targets.append([r,fn])
	draw_rect(r,Color("be3922") if r.has_point(get_local_mouse_position()) else Color("632717"))
	draw_rect(r,GOLD,false,1)
	word(label,r.position+Vector2(0,31),264,18,PALE,true)

func _draw():
	if not visible:return
	targets.clear()
	draw_rect(Rect2(Vector2.ZERO,size),Color("110e1be9"))
	draw_rect(Rect2((size.x-576)/2,72,576,576),Color("170f11"))
	draw_rect(Rect2((size.x-576)/2,72,576,576),GOLD,false,2)
	draw_texture_rect_region(preload("res://Distributie/Autor.png"),Rect2(69,59,224,336),Rect2(0,0,1024,1536),Color(.81,.99,1.,.86+.08*sin(elapsed)))
	word("vr",Vector2(10,433),335,26,GOLD,true)
	word("Încercarea  %d  /  2"%attempt,Vector2(12,474),331,18)
	word("%02d   ·   %02d"%[floori(ceili(timer)/60.),ceili(timer)%60],Vector2(20,556),310,42,Color("ff715c") if timer<6 else PALE,true)
	draw_rect(Rect2(54,587,240,4),Color("684333"))
	draw_rect(Rect2(54,587,240*timer/LIMIT[index],4),GOLD)
	word(TITLES[index],Vector2(0,48),size.x,31,PALE,true)
	for j in INTRO[index].size():word(INTRO[index][j],Vector2(size.x-346,150+j*30),312,18)
	option("Înapoi    ·    Z",427,undo)
	if attempt==1 and not (result and timer>0):option("Încercarea 2    ·    R",491,retry)
	option("La povești    ·    Esc",555,close)
	for i in n*n:
		var c=center(i)
		var r=Rect2(c-Vector2.ONE*size_cell*.5,Vector2.ONE*size_cell).grow(-2.)
		var paper=Color("ffda9d") if (i%n+i/n)%2 else Color("efd1a2")
		if i==active:paper=Color("fac24a")
		if not index and not state[i]:paper=Color("251c23")
		if index==2 and state[i]:paper=Color(LOOM[state[i]-1])
		draw_rect(r,paper)
		if i==hover or i==active:draw_rect(r.grow(-4.),Color("f05a33"),false,4)
		if index==0 and state[i]:
			draw_circle(c,46.,Color("73351c"))
			draw_arc(c,41,0,TAU,48,GOLD,2.,true)
			word(str(state[i]),c+Vector2(-55,13),110,38,PALE,true)
		if index==2 and i in MARK:word(str(MARK[i]),c+Vector2(-30,11),60,32,INK if not state[i] else PALE,true)
	if index==1:
		for pair in STITCH:
			var a=center(pair[0])
			var b=center(pair[1])
			var edge=(a-b).orthogonal()*.5
			draw_line((a+b)*.5-edge,(a+b)*.5+edge,Color("cc3325"),8)
		for j in range(1,state.size()):draw_line(center(state[j-1]),center(state[j]),Color("147270"),14,true)
		for i in PIN:
			var c=center(i)
			draw_circle(c,24.,Color("126c69") if i in state else INK)
			word(str(PIN[i]),c+Vector2(-27,8),54,23,GOLD if PIN[i]==next else PALE,true)
		if state:draw_circle(center(state[-1]),6.+glow*4.,Color.WHITE)
	if result:
		draw_rect(Rect2((size.x-550)*.5,320,550,80),Color("2a1515ed"))
		word(result,Vector2(0,372),size.x,32,GOLD,true)
	word(text,Vector2(0,689),size.x,19,GOLD)