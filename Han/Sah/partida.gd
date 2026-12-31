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
const Glass=preload("res://Han/pahar.gd")
const EYE=Vector3(0,.866,-1.018)
const CENTER=Vector3(0,.345,0.)
var drinks={}
var coordinates=Node2D.new()
var probe=SubViewport.new()
var picker=ShaderMaterial.new()
var clicking=false
var clicked_at=Vector2.ZERO
var last_cursor=Vector2.INF
var visual_picker=false
var shot_age={1:2.,-1:2.}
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
		h.camera_tween=h.look_at_point(origin+EYE,origin+CENTER,55.,speed)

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
	add_child(sprigs)
	sprigs.hide()
	h=game
	board=table
	# Draw coordinates before Film. Copies, folds, waves and ghosting affect
	# the entire surface, while menus remain in screen space.
	h.hud.add_child(coordinates)
	coordinates.z_index=-3
	coordinates.draw.connect(draw_coordinates)
	coordinates.hide()
	probe.size=Vector2i(1,1)
	probe.disable_3d=true
	probe.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(probe)
	var sample=ColorRect.new()
	sample.size=Vector2.ONE
	picker.shader=preload("res://Han/Sah/alegere.gdshader")
	sample.material=picker
	probe.add_child(sample)
	visual_picker=DisplayServer.get_name()!="headless"
	h.film.set_shader_parameter("cursor_cell",probe.get_texture())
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
	verdict_at=0
	stats=false
	accuracy=0.
	strength=0
	opponent_sum=0
	opponent_count=0
	sparkle=0.
	previewing=false
	ripping=false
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
	for side in [-1,1]:
		if not drinks.has(side):
			var glass=Glass.new()
			board.add_child(glass)
			glass.top_level=true
			drinks[side]=glass
		shot_age[side]=2.
		drinks[side].animate_liquid(h.lighting.quality>=2 and h.motion==0)
		drinks[side].show()
		pose_glass(side)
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
	h.hud.get_node("Centru").hide()
	h.player_badge.hide()
	h.prompt.hide()
	h.meter.hide()
	if h.camera_tween:h.camera_tween.kill()
	var origin=board.global_position
	h.camera_tween=h.look_at_point(origin+EYE,origin+CENTER,55.,.49)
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

func board_view():
	if look or (h.camera_tween and h.camera_tween.is_running()):return
	var origin=board.global_position
	var neutral=Transform3D(Basis.IDENTITY,origin+EYE).looking_at(origin+CENTER)
	var amount=clampf(h.rolls*.61,0.,1.)*[1.,.36,0.][h.motion]
	# Always start from the resting pose, even after looking up at Răzvan.
	var sway=Vector3(.035*sin(h.t*1.41),.012*cos(h.t*1.83),.009*sin(h.t*1.06))
	# Give the nearest rank room to move as the effects build up.
	neutral=neutral.rotated_local(Vector3.RIGHT,-.165*amount)
	h.cam.global_transform=neutral.translated_local(sway*amount).rotated_local(Vector3.BACK,.046*amount*sin(h.t*1.29))

# A homogeneous projection from normalized screen coordinates to the board.
# The same grid is used for the highlight and the one-pixel click sample.
func ray_column(pixel,eye):
	var dir=h.cam.project_ray_normal(pixel)
	dir/=dir.dot(-h.cam.global_basis.z)
	var local_dir=board.global_basis.inverse()*dir
	var depth=-local_dir.y
	return Vector3((.22-eye.x)*depth-eye.y*local_dir.x,(.22+eye.z)*depth+eye.y*local_dir.z,.055*depth)

func grid_projection():
	var eye=board.to_local(h.cam.global_position)
	var corner=ray_column(Vector2.ZERO,eye)
	return Basis(ray_column(Vector2(size.x,0),eye)-corner,ray_column(Vector2(0,size.y),eye)-corner,corner)

func update_cursor():
	coordinates.visible=not look
	if not look:coordinates.queue_redraw()
	var active=visual_picker and not (look or done or board.busy or promotion or job or returning>0. or curtain>0.)
	h.film.set_shader_parameter("chess_hover",active)
	probe.render_target_update_mode=SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	if not active:
		last_cursor=Vector2.INF
		return
	var grid=grid_projection()
	h.film.set_shader_parameter("board_grid",grid)
	picker.set_shader_parameter("board_grid",grid)
	picker.set_shader_parameter("aspect_ratio",size.x/size.y)
	last_cursor=clicked_at if clicking else get_local_mouse_position()
	picker.set_shader_parameter("cursor",last_cursor/size)
	for uniform_name in ["ameteala","strength_lens","mix_a","mix_b","mix_c","val","table_focus"]:
		picker.set_shader_parameter(uniform_name,h.film.get_shader_parameter(uniform_name))

func sample_cell():
	var color=probe.get_texture().get_image().get_pixel(0,0)
	var file=floori(color.r*8.)
	var rank=floori(color.g*8.)
	return -1 if file>=8 or rank>=8 else rank*16+file

func pose_glass(side):
	var glass=drinks[side]
	var age=shot_age[side]
	var origin=board.global_position
	var rest=origin+Vector3(side*.366,-.018,-side*.145)
	var up=smoothstep(.04,.44,age)*(1.-smoothstep(.72,1.09,age))
	var tilt=smoothstep(.42,.7,age)*(1.-smoothstep(.73,1.02,age))
	var sip=h.cam.to_global(Vector3(-.085,-.075,-.232)) if side>0 else origin+Vector3(.0,.394,.578)
	if h.motion==2:up=0.
	elif h.motion==1:up*=.42
	glass.global_position=rest.lerp(sip,up)+Vector3.UP*(.074*up*(1.-up))
	glass.global_rotation.x=-side*tilt*(.96 if h.motion==0 else .19 if h.motion==1 else 0.)
	glass.fill(1.-smoothstep(.46,.72,age)+smoothstep(1.09,1.46,age))

func _process(dt):
	if not visible:return
	review_tick(dt)
	board_view()
	update_cursor()
	for side in drinks:
		if shot_age[side]<1.46:
			shot_age[side]+=dt
			pose_glass(side)
	curtain=maxf(0.,curtain-dt)
	if curtain>0.:
		queue_redraw()
		return
	returning=maxf(0.,returning-dt)
	if not board.busy and pending and (previewing or shot_age[-1]>.95):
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
	menu.clear()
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
	if job or p[C.SIDE]<0 or done or promotion:return
	if clicking:return
	var i
	if visual_picker and (h.rolls>.001 or h.twist>0.):
		# Latch fast clicks too, even if the pointer moves before the next draw.
		# Only read back a single pixel on a click, never on a hover.
		if not last_cursor.is_equal_approx(at):
			clicking=true
			clicked_at=at
			await RenderingServer.frame_post_draw
			if not clicking:return
			clicking=false
			if not visible or look or board.busy or done or job or curtain>0.:return
		i=sample_cell()
	else:i=board.point(h.cam,at)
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
	if drinks.has(side) and drinks[side].detailed:
		var contact=board.global_position+Vector3(side*.366,-.018,-side*.145)
		preload("res://Han/roua.gd").trace(board,contact,drinks[side].foot,"Inel"+str(side))
	shot_age[side]=0.
	if side==1:
		yours+=1
		if not previewing and main_event and h.in_campaign():
			h.data.totals.shots+=1
			h.commit()
	else:
		glasses+=1
		# The motor uses a separate perceptual scale from the uncapped HUD.
		intox.sip(SHOT*.5)
		tier=maxi(0,initial_tier-floori(float(glasses)/3.))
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
		else:detail="Turneu"
		if value==1. and not previewing and initial_tier not in h.data.chess:
			var prize=h.Bank.chess_prize(h.data,initial_tier)
			h.data.chess.append(initial_tier)
			h.Bank.next_day(h.data)
			h.Bank.unlock(h.data,8)
			h.data.coins+=prize
			detail+="   ·   +%d lei"%prize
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
	costume(0)
	hide()
	clicking=false
	last_cursor=Vector2.INF
	probe.render_target_update_mode=SubViewport.UPDATE_DISABLED
	h.film.set_shader_parameter("chess_hover",false)
	coordinates.hide()
	for glass in drinks.values():glass.hide()
	board.clear()
	board.scale=Vector3.ONE
	board.show_position(C.position())
	if previewing:
		previewing=false
		h.upper.approach("Sah")
	else:h.leave()

func write_line(t,x,y,width:float=243.,sz=20,col=IVORY):
	draw_string(h.velvet.serif,Vector2(x,y),tr(t),HORIZONTAL_ALIGNMENT_CENTER,width,sz,col)

const Paper=preload("res://Han/hartie.gd")
const INK=Paper.INK
const WINE=Paper.WINE
var stats=false
var sprigs=Paper.new()
var verdict_hues=["12644b","176048","18536e","254577","8e4a16","ab301c","831823","634433"]

func card(r):
	var a=r.position
	var b=r.end
	var points=PackedVector2Array([a+Vector2(12,1),Vector2(b.x-11,a.y),Vector2(b.x,a.y+12),b-Vector2(1,12),b-Vector2(12,1),Vector2(a.x+12,b.y),Vector2(a.x,b.y-10),a+Vector2(0,12)])
	var uv=PackedVector2Array()
	for q in points:uv.append((Vector2(272,255)+(q-a)*1.25)/Paper.STOCK.get_size())
	for j in [7,4,2]:draw_colored_polygon(Transform2D(0.,Vector2(0,j))*points,Color("270f093b"))
	draw_polygon(points,[Color.WHITE],uv,Paper.STOCK)
	points.append(points[0])
	draw_polyline(points,Color("995428"),1.7,true)
	draw_polyline(Transform2D(0.,Vector2.ONE-Vector2(10.,10.)/r.size,0.,a*Vector2(10.,10.)/r.size+Vector2(5,5))*points,Color("ab5d3384"),1.,true)
	for i in [-1,1]:
		var sprig_start=Vector2(r.get_center().x+(r.size.x*.5-16)*i,a.y+15)
		sprigs.diamond(self,sprig_start,4,WINE)
		for j in 3:
			var spot=sprig_start+Vector2(-i*1.5,8+j*8)
			sprigs.leaf(self,spot,Vector2(-i*(10-j*2),6),INK)
			draw_line(spot-Vector2(0,5),spot+Vector2(0,8),INK,1.,true)

func ink(t,x,y,w,fs=17,col=INK,align=HORIZONTAL_ALIGNMENT_CENTER):
	t=tr(t)
	while fs>11 and h.velvet.serif.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w:fs-=1
	draw_string(h.velvet.serif,Vector2(x,y),t,align,w,fs,col)

func ribbon(t,r,fn=null,red=false):
	if fn!=null:menu.append([r,fn])
	var hot=fn!=null and r.has_point(get_local_mouse_position())
	var a=r.position
	var b=r.end
	var m=r.get_center().y
	var points=PackedVector2Array([a,Vector2(b.x,a.y),Vector2(b.x-9,m),b,Vector2(a.x,b.y),Vector2(a.x+9,m),a])
	draw_colored_polygon(Transform2D(0.,Vector2.DOWN*3)*points,Color("30120455"))
	draw_colored_polygon(points,Color("bc3726") if hot else (WINE if red else INK))
	draw_polyline(points,Color("eab667"),1.3,true)
	for j in [-1,1]:sprigs.diamond(self,Vector2(r.get_center().x+j*(r.size.x*.5-20),m),3,IVORY)
	ink(t,a.x+26,m+6,r.size.x-52,16,IVORY)

func option(label,y,fn):
	ribbon(label,Rect2(size.x-258,y,236,39),fn,true)

func step_record(j):
	verdict_at=j

func toggle_stats():
	stats=not stats

func match_notes():
	var x=22.
	card(Rect2(x,26,236,292 if stats else 192))
	ink("Răzvan",x+27,62,182,28)
	ink("%s  ·  %d Elo"%[Motor.NAMES[tier],intox.rating()],x+16,86,204,16,WINE)
	for i in 2:
		var n=(glasses if i==0 else yours)*SHOT
		var meter_y=114+i*43
		ink("Răzvan" if i==0 else "Tu",x+20,meter_y,84,16,INK,HORIZONTAL_ALIGNMENT_LEFT)
		ink("%s   %d%%"%[stage(n),n],x+94,meter_y,121,14,WINE,HORIZONTAL_ALIGNMENT_RIGHT)
		draw_line(Vector2(x+24,meter_y+12),Vector2(x+212,meter_y+12),Color("8c573b"),10.)
		draw_line(Vector2(x+24,meter_y+12),Vector2(x+212,meter_y+12),Color("e4b991"),7.)
		if n>0:
			var tip=x+24+188*minf(1.,n/100.)
			draw_line(Vector2(x+24,meter_y+12),Vector2(tip,meter_y+12),WINE,7.)
			sprigs.diamond(self,Vector2(tip,meter_y+12),4,IVORY)
	if stats:
		ink("Gin roz cu o picătură de Bora",x+14,197,208,15,WINE)
		ink("Elo al tău   %d   ·   Greșeli   %d%%"%[h.data.elo,roundi(100.*intox.miss())],x+14,225,208,15)
		ink("Adâncime   %d / %d    ·    %d ms"%[report.get("depth",0),report.get("limit",intox.depth(Motor.DEPTH[tier])),report.get("ms",0.)],x+14,249,208,15)
	ribbon("Ascunde detaliile" if stats else "Detalii partidă",Rect2(x+8,263 if stats else 181,220,36),toggle_stats)
	x=size.x-258.
	var count=ceili(past.size()*.5)
	var rows=mini(count,6)
	var y=146.+28.*rows
	var height=319. if promotion else y-26.+(102. if grades else 14.)
	card(Rect2(x,26,236,height))
	ink("Partida" if main_event else "Antrenament",x+26,61,184,23)
	ink(status,x+18,90,200,18,WINE)
	if promotion:
		ink("Alege promovarea",x+16,125,204,16)
		for j in promotion.size():option(["Damă","Turn","Nebun","Cal"][j],145+j*48,move.bind(promotion[j]))
		return
	if detail:ink(detail,x+14,115,208,16)
	elif count:
		ink("ALB",x+32,117,84,13)
		ink("NEGRU",x+132,117,84,13)
	else:ink("Alege piesa, apoi destinația.",x+14,125,208,15)
	for j in range(count-rows,count):
		var a=2*j
		var baseline=140+28*(j-count+rows)
		var r=Rect2(x+12,baseline-17,212,26)
		var color=INK
		var mark=""
		if j<grades.size():
			menu.append([r,step_record.bind(j)])
			color=Color(verdict_hues[grades[j].grade])
			mark=Review.ICON[grades[j].grade]
			if j==verdict_at or r.has_point(get_local_mouse_position()):
				draw_rect(r,Color(color,.12))
				draw_rect(Rect2(r.position,Vector2(3,26)),color)
		ink("%d."%(j+1),x+12,baseline,30,13,WINE)
		ink(past[a]+" "+mark,x+42,baseline,80,16,color)
		ink(past[a+1] if a+1<past.size() else "…",x+133,baseline,82,16)
	if grades:
		var g=grades[verdict_at]
		var hue=Color(verdict_hues[g.grade])
		draw_line(Vector2(x+24,y),Vector2(x+212,y),Color(WINE,.44),1.)
		ink(Review.ICON[g.grade]+"   "+Review.GRADES[g.grade],x+14,y+23,208,18,hue)
		ink("%s   %s   ·   optim %s"%[g.move,Review.score_text(g.score),g.best],x+14,y+45,208,14)
		ink("Precizie   %.1f%%"%accuracy,x+14,y+66,208,15)
		ink("Forma ta   ~%d Elo"%strength if grades.size()>=3 else "Forma ta după 3 mutări",x+14,y+86,208,14,WINE)
		if g.grade==0 and sparkle>0. and verdict_at==grades.size()-1:
			ribbon("!!   Sclipitoare",Rect2(x,y+110,236,38),null,true)
	if done:option("Revanșă",size.y-168,start.bind(initial_tier,0,main_event))
	ribbon(h.binds.hints(tr("Privește   ·   Spațiu")),Rect2(22,size.y-72,236,42),toggle,true)
	ribbon("În han   ·   Esc",Rect2(x,size.y-72,236,42),close)

func draw_coordinates():
	for i in 8:
		var file=board.pos(i)
		file.z=-.233
		var rank=board.pos(i*16)
		rank.x=.233
		for coord in [[file,"abcdefgh"[i]],[rank,str(i+1)]]:
			var pt=h.cam.unproject_position(board.to_global(coord[0]))
			coordinates.draw_circle(pt,10.,Color("3b190e"))
			coordinates.draw_string(h.velvet.text_font,pt+Vector2(-10,5),coord[1],HORIZONTAL_ALIGNMENT_CENTER,20,14,IVORY)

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
		write_line(h.binds.hints(tr("Click sau Spațiu pentru meniu" if previewing else "Click sau Spațiu pentru tablă")),8,699,size.x-16,15,GOLD)
		return
	match_notes()
	if curtain>0.:
		var n=(yours if affected>0 else glasses)*SHOT
		var dark=n>=BLACK
		var alpha=smoothstep(.0,.48,curtain)*smoothstep(0.,.26,(1.65 if dark else .95)-curtain)
		if h.motion!=2:draw_rect(Rect2(0,0,size.x,size.y),Color(.052,.026,.014,alpha*(.94 if dark and affected>0 else .51)))
		draw_rect(Rect2(size.x/2-215,size.y/2-38,430,76),Color(.09,.04,.06,alpha*.97))
		write_line(("%s   ·   %s   ·   %d%%"%["Tu" if affected>0 else "Răzvan",stage(n),n]),size.x/2-210,size.y/2+8,420,23,Color(IVORY,alpha))
