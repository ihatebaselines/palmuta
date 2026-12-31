extends Control
const C=preload("res://Han/Sah/pozitie.gd")
const Motor=preload("res://Han/Sah/motor.gd")
const Review=preload("res://Han/Sah/analiza.gd")
var critic
var grader:Thread
var grades=[]
var evaluations=[]
var accuracy=0.
var strength=0
var sparkle=0.
var verdict_at=0
var opponent_sum=0
var opponent_count=0
const IVORY=Color("ffedcf")
const GOLD=Color("ffa54d")
var h
var board
var p
var moves=[]
var chosen=-1
var tier=1
var initial_tier=5
var glasses=0
var yours=0
const SHOT=9
const HAZE=81
const BLACK=126
var curtain=0.
var affected=0
var shot_age=3.
var last_side=0
var main_event=false
var job:Thread
var engine
var intox=preload("res://Han/AI/abur.gd").new()
var status=""
var detail=""
var done=false
var past=[]
var timeline={}
var codes={}
var menu=[]
var promotion=[]
var previous=0
var seed_value
var report={}


var look=false
var torn=false
var frame=0
var scene_time=-1.
var scene_len=0.
var quip=""
var pending=""
var returning=0.
const SUIT=preload("res://Distributie/Razvan.png")
const JACKET=preload("res://Distributie/Rever.png")
const SHIRT=preload("res://Distributie/Camasa.png")
const QUIPS=[
	"Purcare, trece-mi și nasturii pe caiet!",
	"Pot să te bat și cu ochii închiși. Stai… pe unde ies?",
	"Am sacrificat cămașa. Calul rămâne la mine!"
]
const RIP_AT=[1.49,1.28,1.54]
const CLEAR_AT=[1.72,2.13,1.86]
var gag=0
var bag=[]
var previewing=false
var ripping=false

func costume(i):
	frame=i
	var guest=h.upper.guest
	var region=Rect2(Vector2.ZERO,SUIT.get_size())
	var tex=SUIT
	if i>=5:
		var col=(i-5)%3
		var row=(i-5)/3
		var y=[2,422,838][row]
		tex=SHIRT
		region=Rect2([3,419,837][col],y,[412,414,418][col],[411,406,409][row])
	elif i>0:
		tex=JACKET
		region=Rect2((i-1)%2*627,((i-1)/2)*628+3,626,622)
	guest.texture=tex
	guest.region_rect=region
	guest.pixel_size=.893/region.size.y
	guest.position=h.upper.SAH+Vector3(0,1.094,-.164)

func preview(index):
	start(5,0)
	previewing=true
	glasses=8
	gag=index
	drink()
	curtain=0.

func view_face(active):
	if h.camera_tween:h.camera_tween.kill()
	look=active
	var origin=board.global_position
	var speed=[.32,.19,.01][h.motion]
	if active:
		h.camera_tween=h.look_at_point(origin+Vector3(.014,.47,-.786),origin+Vector3(0,.345,.683),40.,speed)
	else:
		returning=speed
		h.camera_tween=h.look_at_point(origin+Vector3(0,.866,-1.018),origin+Vector3(0,.345,0.),55.,speed)

func toggle():
	if scene_time>=0.:finish_line()
	else:view_face(not look)

func speak(line,seconds):
	quip=line
	scene_len=seconds
	scene_time=0.
	view_face(true)
	h.cue("Murmur-Nicu",-6.,.94)

func finish_line():
	if ripping:torn=true
	ripping=false
	scene_time=-1.
	quip=""
	if previewing:
		close()
		return
	costume(13 if torn else 0)
	view_face(false)

func setup(game,table):
	h=game
	board=table
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()

func wait_review():
	if grader:
		critic.cancelled=true
		grader.wait_to_finish()
		grader=null
	evaluations.clear()

func review_tick(dt):
	if not look:sparkle=maxf(0.,sparkle-dt)
	if grader and not grader.is_alive():
		var grade=grader.wait_to_finish()
		grader=null
		if grade:
			accuracy=(accuracy*grades.size()+grade.accuracy)/(grades.size()+1)
			grades.append(grade)
			verdict_at=grades.size()-1
			sparkle=2.1
			if grade.grade==0:h.cue("Relicva4",-7.,1.24)
			# Indicative performance only. Rated Elo uses the final result.
			strength=roundi(clampf(400.+(accuracy*.01)**2*1920.,400.,2320.))
	if not grader and evaluations:
		var item=evaluations.pop_front()
		critic=Review.new()
		grader=Thread.new()
		grader.start(critic.review.bind(item[0],item[1],item[2]))

func start(difficulty,dose,official=false):
	if job:return
	wait_review()
	grades.clear()
	accuracy=0.
	strength=0
	opponent_sum=0
	opponent_count=0
	sparkle=0.
	previewing=false
	ripping=false
	h.upper.plaque_node.hide()
	tier=difficulty
	initial_tier=difficulty
	torn=false
	look=false
	quip=""
	pending=""
	scene_time=-1.
	returning=0.
	costume(0)
	glasses=0
	yours=0
	curtain=0.
	shot_age=3.
	main_event=official
	p=C.position()
	moves=C.legal(p)
	chosen=-1
	previous=0
	done=false
	detail=""
	report={}
	promotion=[]
	past=[]
	seed_value=randi()
	board.scale=Vector3(1.37,1.,1.37)
	board.show_position(p)
	board.clear()
	engine=Motor.new()
	timeline={C.key(p):1}
	codes={}
	intox.reset(dose,Motor.BASE[tier],1.45)
	status="Albul mută"
	h.theatre.hide()
	h.dialog.hide()
	h.mode="sah"
	h.hud.get_node("Benzi").hide()
	h.player_badge.hide()
	h.prompt.hide()
	h.meter.hide()
	if h.camera_tween:h.camera_tween.kill()
	var origin=board.global_position
	h.camera_tween=h.look_at_point(origin+Vector3(0,.866,-1.018),origin+Vector3(0,.345,0.),55.,.49)
	show()
	queue_redraw()

func paint():
	board.clear()
	if previous:
		for i in [previous&127,(previous>>7)&127]:board.mark(i,Color("d9812388"))
	if chosen>=0:
		board.mark(chosen,Color("edaa39bb"))
		for m in moves:
			if m&127==chosen:
				var to=(m>>7)&127
				board.mark(to,Color("f02652bb") if p[to] else Color("32e7bd92"))
	if C.check(p):board.mark(p[C.WK if p[C.SIDE]>0 else C.BK],Color("f22642cc"))
	queue_redraw()

func _process(dt):
	if not visible:return
	review_tick(dt)
	shot_age+=dt
	curtain=maxf(0.,curtain-dt)
	if curtain>0.:
		queue_redraw()
		return
	returning=maxf(0.,returning-dt)
	if not board.busy and pending:
		ripping=glasses*SHOT==HAZE
		speak(pending,3.63 if ripping else 2.26)
		pending=""
	if scene_time>=0.:
		scene_time+=dt
		if ripping:
			var idx=0
			if scene_time>=.35:idx=2
			if scene_time>=.73:idx=3
			if scene_time>=.93:idx=4
			if scene_time>=1.10:idx=5+3*gag
			if scene_time>=RIP_AT[gag]:
				idx+=1
				if not torn:
					h.cue("Hus",-3.,[.94,.76,1.23][gag])
					h.cue("Carton",-5.,[1.4,.91,1.09][gag])
					torn=true
			if scene_time>=CLEAR_AT[gag]:idx+=1
			if scene_time>=2.84:idx=13
			if idx!=frame:costume(idx)
		else:costume(13 if torn else 2)
		if scene_time>=scene_len:finish_line()
		queue_redraw()
		return
	if not torn and not look:
		var idx=1 if job or chosen>=0 else 0
		if frame!=idx:costume(idx)
	if job and not job.is_alive() and not look and returning<=0.:
		report=job.wait_to_finish()
		job=null
		if report.move in moves:move(report.move)
	queue_redraw()

func _exit_tree():
	wait_review()
	if job:
		engine.cancelled=true
		job.wait_to_finish()

func handle(mouse,escape,code,at):
	if board.busy:return
	if (code==KEY_SPACE or (escape and look)) and curtain<=0.:
		toggle()
		return
	if escape and promotion:
		promotion.clear()
		return
	if escape:
		close()
		return
	if not mouse or curtain>0.:return
	for pair in menu:
		if pair[0].has_point(at):
			pair[1].call()
			return
	if look:
		toggle()
		return
	if returning>0.:return
	if at.x>size.x-275 and at.y>=204 and at.y<373 and not promotion:
		var i=maxi(0,ceili(past.size()*.5)-6)+floori((at.y-204.)/28.)
		if i<grades.size():verdict_at=i
		return
	if job or p[C.SIDE]<0 or done or promotion:return
	var i=board.point(h.cam,at)
	var found=moves.filter(func(m):return (m&127)==chosen and ((m>>7)&127)==i)
	if found.size()>1:
		promotion=found
		return
	if found:move(found[0])
	else:
		chosen=i if i>=0 and p[i]>0 and i!=chosen else -1
		paint()

func fog():
	if previewing:return 0.
	return minf(.81,yours*SHOT/164.) if visible else 0.

func stage(n):
	if n>=BLACK:return "Blackout"
	if n>=HAZE:return "Brownout"
	if n>=45:return "Amețit"
	return "În joc"

func drink(side=-1):
	last_side=side
	shot_age=0.
	if side==1:yours+=1
	else:
		glasses+=1
		# The motor uses a separate perceptual scale from the uncapped HUD.
		intox.sip(SHOT*.5)
		tier=maxi(0,initial_tier-glasses/3)
		intox.baseline=Motor.BASE[tier]
	var n=SHOT*(yours if side==1 else glasses)
	if side<0:
		match n:
			45:pending="Bă, care dintre cai e al meu?"
			81:
				if not previewing:
					if bag.is_empty():
						bag=[0,1,2]
						bag.shuffle()
						if bag.back()==gag:bag.reverse()
					gag=bag.pop_back()
				pending=QUIPS[gag]
			126:pending="Stai… se mișcă tabla sau am dat eu șah?"
	if n==HAZE or (n>=BLACK and (n-BLACK)%(SHOT*5)==0):
		affected=side
		curtain=1.65 if n>=BLACK else .95
	h.cue("Pahar",-8,1.21)
	queue_redraw()

func move(m):
	if board.busy or done or m not in moves:return
	chosen=-1
	promotion=[]
	var old=p
	if old[C.SIDE]>0:
		evaluations.append([old,m,codes.duplicate()])
		review_tick(0.)
	else:
		opponent_sum+=intox.rating()
		opponent_count+=1
	var hashcode=engine.hash_board(p)
	codes[hashcode]=codes.get(hashcode,0)+1
	previous=m
	p=C.after(p,m)
	drink(old[C.SIDE])
	past.append(C.uci(m))
	var key=C.key(p)
	timeline[key]=timeline.get(key,0)+1
	board.clear()
	status="Mută piesa…"
	await board.play(m,p)
	h.cue("Cal",-4.,randf_range(.92,1.08))
	moves=C.legal(p)
	paint()
	var ending=C.end(p,timeline)
	if ending:
		status=ending
		done=true
		var value=1. if ending=="Ai dat mat!" else (0. if ending=="Răzvan a dat mat." else .5)
		var elo=h.data.elo
		if main_event:
			var rival=roundi(float(opponent_sum)/opponent_count) if opponent_count else Motor.BASE[initial_tier]
			var shift=Review.elo_change(elo,rival,value)
			h.data.elo+=shift
			detail="Elo  %+d"%shift
		else:detail="Antrenament"
		if value==1. and initial_tier not in h.data.chess:
			h.data.chess.append(initial_tier)
			h.data.coins+=15+5*initial_tier
			detail+="   ·   +%d lei"%(15+5*initial_tier)
		h.commit()
		return
	if p[C.SIDE]>0:
		status="Ești în șah" if C.check(p) else "Albul mută"
		return
	status="Răzvan gândește…"
	if past.size()==1 and h.motion!=2 and not look:speak("Ia să văd ce-ai pregătit…",1.24)
	job=Thread.new()
	job.start(engine.choose.bind(p,tier,intox.level,seed_value+past.size(),0,codes.duplicate()))

func close():
	wait_review()
	if job:
		engine.cancelled=true
		job.wait_to_finish()
		job=null
	h.upper.plaque_node.show()
	costume(0)
	hide()
	board.clear()
	board.scale=Vector3.ONE
	board.show_position(C.position())
	if previewing:
		previewing=false
		h.upper.approach("Sah")
	else:h.leave()

func write_line(t,x,y,width=243,sz=20,col=IVORY):
	draw_string(h.velvet.serif,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_CENTER,width,sz,col)

func option(label,y,fn):
	var r=Rect2(size.x-267,y,228,45)
	menu.append([r,fn])
	draw_rect(r,Color("ac3820") if r.has_point(get_local_mouse_position()) else Color("50221b"))
	draw_rect(r,Color("c27840"),false,1)
	write_line(label,r.position.x,y+29,228,17)

func _draw():
	if not visible:return
	menu.clear()
	if look:
		var t=scene_time-RIP_AT[gag]
		if t>0. and t<.93 and ripping and h.motion==0:
			for i in [8,3,5][gag]:
				var pos=Vector2(640+sin(i*2.39+.32)*t*651,412-((i*71)%430+207)*t+t*t*684)
				if gag==1:pos+=Vector2(-56.,-168.)
				if gag==2:pos+=Vector2(125.-t*484.,-114.+i*26.)
				draw_circle(pos,9,Color("eed7a9"))
				draw_circle(pos+Vector2(3,0),2,Color("413224"))
				draw_circle(pos-Vector2(3,0),2,Color("413224"))
		draw_rect(Rect2(0,0,size.x,44),Color("130e0de1"))
		draw_rect(Rect2(0,size.y-99,size.x,99),Color("130e0df4"))
		write_line("Răzvan    ·    %d%%"%(glasses*SHOT),0,29,size.x,19,GOLD)
		write_line(quip if quip else "La tablă",8,666,size.x-16,25)
		write_line("Click sau Spațiu pentru meniu" if previewing else "Click sau Spațiu pentru tablă",8,699,size.x-16,15,GOLD)
		return
	for x in [20.,size.x-286]:
		var r=Rect2(x,83,266,572)
		var style=StyleBoxFlat.new()
		style.bg_color=Color("21100fd9")
		style.set_corner_radius_all(20)
		style.border_color=Color("c58546")
		style.set_border_width_all(1)
		draw_style_box(style,r)
	for i in 8:
		var file=board.pos(i)
		file.z=-.233
		var rank=board.pos(i*16)
		rank.x=.233
		for coord in [[file,"abcdefgh"[i]],[rank,str(i+1)]]:
			var pt=h.cam.unproject_position(board.to_global(coord[0]))
			draw_circle(pt,10.,Color("3b190e"))
			draw_string(h.velvet.text_font,pt+Vector2(-10,5),coord[1],HORIZONTAL_ALIGNMENT_CENTER,20,14,IVORY)
	draw_texture_rect_region(h.upper.guest.texture,Rect2(94,103,116,112),h.upper.guest.region_rect)
	write_line("Răzvan",32,257,242,31)
	write_line(Motor.NAMES[tier],32,289,242,20,GOLD)
	var lines=["Elo estimat   %d"%intox.rating(),"Greșeli   %d%%"%roundi(100.*intox.miss()),"Adâncime   %d / %d"%[report.get("depth",0),report.get("limit",intox.depth(Motor.DEPTH[tier]))],"Timp   %d ms"%report.get("ms",0.),"Elo al tău   %d"%h.data.elo]
	for i in lines.size():write_line(lines[i],31,334+i*34,244,17)
	for i in 2:
		var n=(glasses if i==0 else yours)*SHOT
		var tint=Color("f491b5") if n<HAZE else Color("ff765c")
		var y=508+i*46
		write_line(("%s   %d%%   ·   "%["Răzvan" if i==0 else "Tu",n])+stage(n),31,y,244,16,tint)
		draw_rect(Rect2(48,y+9,210,4),Color("674332"))
		draw_rect(Rect2(48,y+9,210*minf(1.,n/100.),4),tint)
	write_line("Gin roz cu o picătură de Bora",31,609,244,14,GOLD)
	var x=size.x-275
	write_line("Partida" if main_event else "Antrenament",x,126,244,26)
	write_line(status,x,157,244,18,GOLD)
	write_line(detail,x,182,244,16)
	if promotion:
		write_line("Alege promovarea",x,222,244)
		for j in promotion.size():option(["Damă","Turn","Nebun","Cal"][j],251+j*54,move.bind(promotion[j]))
	else:
		var r=ceili(past.size()*.5)
		for j in range(maxi(0,r-6),r):
			var a=2*j
			var color=Color(Review.INK[grades[j].grade]) if j<grades.size() else IVORY
			var symbol=Review.ICON[grades[j].grade] if j<grades.size() else ""
			var y=225+28*(j-maxi(0,r-6))
			if j==verdict_at and j<grades.size():draw_rect(Rect2(x+12,y-19,219,26),Color(color,.13))
			write_line("%d.   %s %s    %s"%[j+1,past[a],symbol,past[a+1] if a+1<past.size() else "…"],x,y,244,17,color)
		if grades:
			var g=grades[verdict_at]
			var hue=Color(Review.INK[g.grade])
			draw_line(Vector2(x+31,384),Vector2(x+213,384),Color(hue,.56))
			write_line("%s  %s"%[Review.ICON[g.grade],Review.GRADES[g.grade]],x,410,244,19,hue)
			write_line("%s   %s  ·  optim %s"%[g.move,Review.score_text(g.score),g.best],x,437,244,14)
			write_line("Precizie    %.1f%%"%accuracy,x,462,244,16)
			write_line("Forma ta    ~%d Elo"%strength if grades.size()>=3 else "Forma ta după 3 mutări",x,485,244,15,GOLD)
			if g.grade==0 and sparkle>0. and verdict_at==grades.size()-1:
				var age=2.1-sparkle
				var hue_fx=Color(hue,smoothstep(0.,.31,sparkle))
				draw_rect(Rect2(519,24,242,48),Color("0f2526ed"))
				write_line("!!   Brilliant",519,57,242,25,hue_fx)
				if h.motion==0:
					for i in 16:
						var point=Vector2(640,48)+Vector2(1.7*cos(i*PI/8.),sin(i*PI/8.))*(52+age*34)
						draw_circle(point,1.+2.*absf(sin(i+age*5.)),hue_fx)
		elif grader:write_line("Analizez…",x,410,244,18,GOLD)
		if done:option("Revanșă",499,start.bind(initial_tier,0,main_event))
		else:write_line("Piesă → destinație",x,531,244,17)
	option("Privește    ·    Spațiu",552,toggle)
	option("În han    ·    Esc",597,close)


	if shot_age<1.17 and not done:
		var fade=1.-smoothstep(.76,1.17,shot_age)
		var center=Vector2(317 if last_side>0 else size.x-317,550-45*shot_age)
		if h.motion!=0:center.y=512
		draw_colored_polygon(PackedVector2Array([center+Vector2(-20,-24),center+Vector2(20,-24),center+Vector2(13,23),center+Vector2(-13,23)]),Color(1.,.91,.86,fade))
		draw_colored_polygon(PackedVector2Array([center+Vector2(-15,-12),center+Vector2(15,-12),center+Vector2(10,18),center+Vector2(-10,18)]),Color(.89,.18,.36,fade))
		draw_circle(center+Vector2(0,-12.-27.*maxf(0.,1.-shot_age*4.)),5,Color(.31,.09,.46,fade))
		draw_string(h.velvet.serif,center+Vector2(-28,45),"+9%",HORIZONTAL_ALIGNMENT_CENTER,56,18,Color(IVORY,fade))
	if curtain>0.:
		var n=(yours if affected>0 else glasses)*SHOT
		var dark=n>=BLACK
		var alpha=smoothstep(.0,.48,curtain)*smoothstep(0.,.26,(1.65 if dark else .95)-curtain)
		if h.motion!=2:draw_rect(Rect2(0,0,size.x,size.y),Color(.052,.026,.014,alpha*(.94 if dark and affected>0 else .51)))
		draw_rect(Rect2(size.x/2-215,size.y/2-38,430,76),Color(.09,.04,.06,alpha*.97))
		write_line(("%s   ·   %s   ·   %d%%"%["Tu" if affected>0 else "Răzvan",stage(n),n]),size.x/2-210,size.y/2+8,420,23,Color(IVORY,alpha))