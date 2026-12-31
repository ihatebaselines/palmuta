extends "res://Han/Somes/mal.gd"

# A finish, in any place, completes the story. Rank and the campaign flags
# are separate; previews never write to the current slot.
const LANES=[-7.3,7.3,-4.5,-1.96,2.1,0.]
const SPEEDS=[9.91,9.79,9.54,10.06,9.98]
const STARTS=[5.,4.7,2.1,5.4,5.6]
const INK=Color("081e29e8")
const GOLD=Color("ffd088")
const PAPER=Color("fff3db")
const JOIN=Rect2(320,587,318,57)
const BACK=Rect2(655,587,305,57)
# Negative type = stone, positive = trunk. No two rows seal the river.
const ROWS=[
	[30.,0.,-1,6.,1],[44.,-4.,1,3.,-1],[58.,.7,1,-7.,-1],
	[75.,5.,1,-2.8,-1],[89.,-.2,-1,-6.,1],[104.,3.7,1,-3.3,1],
	[119.,-7.,-1,0.,1],[133.,6.,-1,-3.,1],[148.,2.,-1,-6.5,1],
	[163.,-1.,1,6.,-1],[178.,-4.,-1,2.5,1],[193.,-.3,-1,6.,1],
	[235.,-2.,1,5.,-1],[250.,2.3,-1,-6.2,1]]
var state="stand"
var completed=false
var timer=0.
var race_time=0.
var distance=0.
var lateral=0.
var steer=0.
var speed=0.
var penalty=0.
var flash=0.
var bumps=0
var blocked
var rank=6
var result=0
var mishap=false
var obstacles=[]
var progress=STARTS.duplicate()
var splash=[]
var last_count=4
var paddle_hit=false
var water_hit=false
var first_run=true
var ui_root

func start(_id,game):
	h=game
	ui_root=h.bar
	first_run=not h.data.caiac
	add_child(cam)
	cam.fov=52.
	cam.far=133.
	cam.near=.04
	cam.current=true
	downstream_scene()
	for i in 6:
		kayak(i)
		hulls[i].position=Vector3(LANES[i],0,-STARTS[i] if i<5 else 0.)
		washes[i].hide()
	for row in ROWS:
		for j in [1,3]:
			var log_type=row[j+1]>0
			obstacles.append({"d":row[0],"x":row[j],"log":log_type,"radius":1.93 if log_type else 1.37,"body":obstacle(row[j],row[0],log_type)})
	for i in 42:
		var bead=ball(self,Vector3.ZERO,Vector3(.022,.048,.022)*(.5+.18*(i%6)),foam)
		bead.hide()
		splash.append(bead)
	# Mocan takes registrations before getting into his own boat.
	riders[3].hide()
	for tag in markers:tag.hide()
	stand_view()

func local(ro,en):
	return h.binds.local(ro,en)

func fight_over():return false
func loss_cost():return 0

func pause():
	if state in ["stand","result"]:
		finished=true
		return
	super.pause()
	river_audio.stream_paused=paused

func handle(e):
	if finished:return
	var key=e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
	var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var mouse=ui_root.get_local_mouse_position()
	if paused:
		if key in [KEY_ENTER,KEY_KP_ENTER] or (click and BACK.has_point(mouse)):finished=true
		elif click and JOIN.has_point(mouse):pause()
		return
	var accept=key in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or (click and JOIN.has_point(mouse))
	if state=="stand":
		if accept:enter_race()
		elif (click and BACK.has_point(mouse)) or key==KEY_BACKSPACE:finished=true
	elif state=="result" and timer>1.18:
		if accept or (click and BACK.has_point(mouse)):finished=true

func enter_race():
	state="count"
	timer=0.
	jetty.hide()
	riders[3].show()
	for tag in markers:tag.show()
	cam.fov=65.
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	chase_view(0.)

func stand_view():
	cam.position=jetty.position+Vector3(1.38,2.1,7.96)
	cam.look_at(jetty.position+Vector3(.22,1.35,1.))
	if h.motion==0:cam.position.y+=.022*sin(clock*1.6)

func chase_view(dt):
	var shake=flash*.068 if h.motion==0 else 0.
	cam.position=Vector3(lateral*.85,3.54+shake*sin(clock*43.),6.56-distance)
	cam.look_at(Vector3(lateral*.80,.30,-distance-5.77))
	if h.motion==0:cam.rotate_object_local(Vector3.BACK,-steer*.003+shake*sin(clock*32.))
	cam.fov=move_toward(cam.fov,65.+speed*.27,dt*18.)

func tick(dt):
	if paused or finished:return
	timer+=dt
	clock+=dt
	if h.motion!=2:stream_mat.set_shader_parameter("running",clock)
	if state=="stand":
		stand_view()
		return
	if state=="count":
		var count=ceili(3.-timer)
		if count<last_count:
			h.cue("Pahar",-8.,1.48 if count<=0 else .91)
			last_count=count
		if timer>=3.:
			state="race"
			timer=0.
			speed=10.4
		chase_view(dt)
	elif state=="race":
		var left=h.binds.held(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		var right=h.binds.held(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
		race_step(dt,float(right)-float(left))
	elif state=="incident":
		incident_tick()
	elif state=="result":
		if timer>1.3:
			cam.position=Vector3(3.43,1.48,-FINISH-6.1)
			cam.look_at(Vector3(0,.64,-FINISH))
		return
	sway_boats()

func race_step(dt,axis):
	penalty=maxf(0.,penalty-dt)
	flash=maxf(0.,flash-dt*2.35)
	steer=move_toward(steer,axis*7.85,dt*44.)
	lateral=clampf(lateral+dt*steer,-LIMIT,LIMIT)
	race_time+=dt
	# Stop at bow contact. The current picks up again once a side is clear.
	if blocked and absf(lateral-blocked.x)>=blocked.radius:
		blocked=null
		speed=3.1
		penalty=.72
	if not blocked:
		speed=move_toward(speed,4.35 if penalty>0. else 10.4,dt*6.8)
		var next=minf(FINISH,distance+speed*dt)
		for o in obstacles:
			if o.d<distance-1.6 or o.d>next+2.18:continue
			if absf(lateral-o.x)>=o.radius:continue
			if o.d<distance+2.18:
				# Slide along the side rather than crossing through the stern.
				lateral=o.x+signf(lateral-o.x)*o.radius
				steer=0.
				continue
			blocked=o
			next=o.d-2.18
			bumps+=1
			speed=0.
			flash=1.
			steer=0.
			h.cue("Poc",-5.,.66 if o.log else .94)
			break
		distance=next
	hulls[5].position=Vector3(lateral,0,-distance)
	hulls[5].rotation.y=-steer*.029
	rank=1
	for i in 5:
		if mishap and i==3:continue
		# The pack can stretch, but stays close enough to overtake after a collision.
		progress[i]=minf(distance+21.-1.4*i,progress[i]+dt*(SPEEDS[i]+.36*sin(.95*race_time+i)))
		if progress[i]>distance:rank+=1
		var goal=course_x(i,progress[i])
		var boat=hulls[i]
		var direction=clampf(goal-boat.position.x,-1.,1.)
		boat.position.x=move_toward(boat.position.x,goal,dt*6.3)
		boat.position.z=-progress[i]
		boat.rotation.y=-direction*.16
		markers[i].visible=progress[i]>distance-1.5
		boat.visible=progress[i]>distance-6.5
	chase_view(dt)
	if not mishap and distance>=INCIDENT:
		state="incident"
		timer=0.
		for i in 6:hulls[i].visible=i in [3,4]
		# Allow the whole pose to tip sideways for this fixed camera shot.
		riders[3].get_node("Chip").billboard=BaseMaterial3D.BILLBOARD_DISABLED
		riders[3].get_node("Chip").texture=racing_face(h.mocan_living,"vorba",1)
		riders[4].get_node("Chip").texture=racing_face(h.cast_art[5],"nervi",1)
		for tag in markers:tag.hide()
		incident_tick()
	elif distance>=FINISH:
		result=rank
		state="result"
		timer=0.
		completed=true
		ui_root.finish_regatta()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		h.cue("Taina",-5.,.94)
		for tag in markers:tag.hide()
		for w in washes:w.hide()

func course_x(i,d):
	var x=LANES[i]+.28*sin(.29*d+i)
	for o in obstacles:
		var ahead=o.d-d
		if ahead< -3. or ahead>10.:continue
		var margin=o.radius+.32
		if absf(x-o.x)>margin:continue
		var side=1. if x>o.x else -1.
		if absf(o.x+side*margin)>LIMIT:side=-side
		x=lerpf(x,o.x+side*margin,smoothstep(10.,3.,ahead))
	# Hold a lane when passing. A late steering change must not send a
	# rival darting through the player's hull to the opposite side.
	if absf(d-distance)<5. and absf(x-lateral)<1.86:
		var side=1. if hulls[i].position.x>lateral else -1.
		if absf(lateral+side*1.85)>LIMIT:side=-side
		x=lateral+side*1.85
	for j in i:
		if (mishap and j==3) or absf(d-progress[j])>3.9:continue
		var other=hulls[j].position.x
		if absf(x-other)<1.42:
			var side=1. if LANES[i]>LANES[j] else -1.
			x=other+side*1.42
	return clampf(x,-LIMIT,LIMIT)

func sway_boats():
	var strength=1. if h.motion==0 else (.43 if h.motion==1 else 0.)
	for i in 6:
		var boat=hulls[i]
		if not boat.visible or (state=="incident" and i in [3,4]):continue
		var t=clock*5.96+i*1.49
		var force=1. if state=="race" else .19
		boat.position.y=.044+.032*sin(t*.71)*strength
		boat.rotation.z=.048*sin(t)*strength+(steer*.021 if i==5 else 0.)
		boat.rotation.x=.021*cos(t*.81)*strength
		riders[i].rotation.z=.101*sin(t)*force*strength
		blades[i].rotation.z=.61*sin(t)*force
		blades[i].rotation.y=.43*cos(t)*force
		washes[i].visible=state=="race"
		washes[i].scale.x=1.+.117*sin(t*2.)*strength
		if i==5:
			washes[i].visible=state=="race" and not blocked
			washes[i].scale.z=maxf(.2,speed*.1)
	for o in obstacles:
		if o.log and absf(distance-o.d)<57.:
			o.body.position.y=.04*sin(clock*2.+o.d)*strength
			o.body.rotation.x=.055*cos(clock*2.7+o.d)*strength

func incident_tick():
	# Time stops for all lanes during this shot. The two boats converge, the
	# far blade swings into Mocan, and the empty hull rolls downstream.
	var t=timer
	var pull=smoothstep(.22,1.57,t)
	var strike=smoothstep(1.52,1.92,t)
	var recover=smoothstep(2.06,2.79,t)
	var fall=smoothstep(1.93,2.78,t)
	var sink=smoothstep(2.63,3.72,t)
	var z=-INCIDENT-2.-1.26*t
	var left=hulls[3]
	var right=hulls[4]
	left.position=Vector3(-1.+fall*.32,.04,z)
	right.position=Vector3(2.72-pull*2.12+.34*recover,.04,z+.65*(1.-pull))
	right.rotation=Vector3(0,.14*(1.-pull),.05*(strike-recover))
	left.rotation=Vector3(0,-fall*.17,.14*fall)
	riders[4].rotation.z=.08*(strike-recover)
	blades[4].rotation=Vector3(0,-.8*(1.-strike),-.86*pull+.61*strike+.33*recover)
	blades[4].position.x=-.21*(strike-recover)
	blades[4].position.y=.3+.22*pull-.23*strike+.01*recover
	riders[3].position=Vector3(-1.72*fall,.32+.33*sin(PI*fall)-.57*fall-1.25*sink,.13+fall*.54)
	riders[3].rotation.z=1.33*fall
	blades[3].rotation.z=-.33+.94*fall
	if t>=1.92 and not paddle_hit:
		riders[3].get_node("Chip").texture=racing_face(h.mocan_living,"nervi",1)
		paddle_hit=true
		h.cue("Poc",-4.,.8)
	washes[3].visible=t<2.64
	washes[4].show()
	if t>=2.36 and not water_hit:
		water_hit=true
		h.cue("Hus",-1.,.51)
		river_audio.volume_db=-5.
	if water_hit:
		var age=t-2.36
		stream_mat.set_shader_parameter("splash",Vector3(-2.51,z+.48,age))
		for i in splash.size():
			var p=splash[i]
			var ay=age*(3.45+.32*(i%6)-5.9*age)
			p.visible=ay>0.
			if p.visible:
				var spread=(.25+age*(1.04+.26*(i%4)))
				p.position=Vector3(-2.51+spread*sin(i*2.4),ay,z+.48+spread*cos(i*2.4))
	var focus=Vector3(-.06-1.69*fall,.8-.6*fall,z)
	cam.fov=44.
	cam.position=focus+Vector3(-.63,1.02,4.92)
	cam.look_at(focus)
	if t>=5.96:
		mishap=true
		left.hide()
		for i in [0,1,2,4,5]:
			hulls[i].visible=i==5 or progress[i]>distance-6.5
			if i!=5:markers[i].visible=progress[i]>distance-1.5
		riders[4].get_node("Chip").texture=racing_face(h.cast_art[5])
		right.position=Vector3(LANES[4],0,-progress[4])
		right.rotation=Vector3.ZERO
		riders[4].rotation.z=0.
		blades[4].position=Vector3(0,.289,.264)
		for p in splash:p.hide()
		river_audio.volume_db=-14.
		stream_mat.set_shader_parameter("splash",Vector3.ZERO)
		state="race"
		timer=0.
		cam.fov=67.
		chase_view(0.)

func option(ui,rect,caption,main):
	var over=rect.has_point(ui.get_local_mouse_position())
	var accent=GOLD if not over else PAPER
	ui.box(rect,accent if main else INK,accent)
	ui.line(caption,rect.position.x+8,rect.position.y+36,rect.size.x-16,21,INK if main else accent)

func caption_box(ui,words):
	ui.box(Rect2(119,603,1042,60),INK,Color("cca362"))
	ui.line(words,146,641,988,22,PAPER)

func overlay(ui):
	var interact=h.binds.text(KEY_E)
	if paused:
		ui.draw_rect(Rect2(0,0,1280,720),Color("061523b8"))
		ui.line("Someș Kayak Racing",0,321,1280,46,PAPER)
		option(ui,JOIN,local("Esc   ·   Reiau","Esc   ·   Resume"),true)
		option(ui,BACK,local("Enter   ·   Renunț","Enter   ·   Leave"),false)
		return
	if state=="stand":
		ui.draw_rect(Rect2(0,458,1280,262),Color("061726ea"))
		ui.draw_line(Vector2(0,458),Vector2(1280,458),GOLD,2.)
		ui.line(local("Cipri, Nicu, Răzvan, Mocan și Petruț te așteaptă la start.","Cipri, Nicu, Răzvan, Mocan and Petruț are waiting at the start."),0,506,1280,27,PAPER)
		ui.line(local("Ține direcția cu %s / %s sau ← →. Evită stâncile și buștenii.","Steer with %s / %s or ← →. Dodge rocks and fallen trunks.")%[h.binds.text(KEY_A),h.binds.text(KEY_D)],0,551,1280,21,GOLD)
		option(ui,JOIN,interact+"   ·   "+(local("Particip","Enter race") if first_run else local("Retrăiesc cursa","Replay the race")),true)
		option(ui,BACK,local("Esc   ·   Plec","Esc   ·   Leave"),false)
		return
	if state=="count":
		ui.draw_circle(Vector2(640,216),57,INK)
		ui.draw_arc(Vector2(640,216),55,-PI*.5,TAU*(1.-fmod(timer,1.))-PI*.5,64,GOLD,4.,true)
		ui.line(str(ceili(3.-timer)),567,237,146,62,GOLD)
		caption_box(ui,local("Mocan   ·   Vezi peștele ăsta de argint? Bunicul zicea că aduce omul la mal.","Mocan   ·   See this silver fish? Grandpa said it always brought you home."))
		return
	if state=="incident":
		ui.draw_rect(Rect2(0,0,1280,58),Color.BLACK)
		ui.draw_rect(Rect2(0,680,1280,40),Color.BLACK)
		if timer<1.92:caption_box(ui,local("Mocan   ·   Nici de data asta nu mă întreci, Petruț!","Mocan   ·   Still can’t beat me, Petruț!"))
		elif timer<3.64:caption_box(ui,local("Nicu   ·   Petruț! Ce faci cu pagaia?!","Nicu   ·   Petruț! What are you doing with that paddle?!"))
		else:caption_box(ui,local("Cipri   ·   Opriți! I-a rămas numai caiacul…","Cipri   ·   Stop! His kayak’s empty…"))
		return
	if state=="result":
		ui.draw_rect(Rect2(0,0,1280,720),Color("061321ba"))
		ui.box(Rect2(154,94,972,466),INK,Color("bc955d"))
		ui.line(local("SOSIRE    /    LOCUL %d    ·    %.1f s    ·    %d lovituri","FINISH    /    PLACE %d    ·    %.1f s    ·    %d hits")%[result,race_time,bumps],175,147,930,22,GOLD)
		ui.draw_line(Vector2(202,177),Vector2(1078,177),Color("ad8452"))
		var portrait_art=h.mocan_marked if timer>1.18 else h.mocan_living
		ui.draw_texture_rect(portrait_art.get_frame_texture("asteptare",0),Rect2(174,184,351,351),false)
		ui.line(local("Peștele de argint","The silver fish"),504,254,569,39,PAPER)
		var lines=[
			local("Petruț l-a lovit cu pagaia. Mocan s-a înecat.","Petruț struck him with the paddle. Mocan drowned."),
			local("La răsărit, a bătut la ușa camerei 8.","At dawn, he knocked on the door of room 8."),
			local("Broșa i-a dat branhii. În schimb, i-a luat umbra.","His brooch gave him gills and took his shadow."),
			local("Petruț i-a cerut lui Purcar să-l încuie în temniță.","Petruț asked Purcar to lock him in the cell.")]
		for j in lines.size():ui.line(lines[j],500,321+j*45,581,21,PAPER if j!=2 else GOLD)
		if timer>1.18:
			option(ui,JOIN,interact+"   ·   "+local("Continuă","Continue"),true)
			option(ui,BACK,local("Esc   ·   Înapoi","Esc   ·   Return"),false)
		return
	ui.box(Rect2(30,26,1220,66),INK,Color("547270"))
	ui.line(local("Locul %d / %d","Place %d / %d")%[rank,5 if mishap else 6],42,68,181,23,GOLD)
	ui.draw_line(Vector2(252,59),Vector2(963,59),Color("41505a"),6.)
	ui.draw_line(Vector2(252,59),Vector2(252+711*distance/FINISH,59),GOLD,6.)
	for i in 5:
		if i!=3 or not mishap:ui.draw_circle(Vector2(252+711*minf(1.,progress[i]/FINISH),49+i*5),4.,Color(PAINT[i]).lightened(.28))
	ui.draw_circle(Vector2(252+711*distance/FINISH,59),7.,PAPER)
	ui.line("%d m   ·   %.1f s"%[ceili(FINISH-distance),race_time],984,68,250,22,PAPER)
	if blocked:
		if h.motion==0:ui.draw_rect(Rect2(0,0,1280,720),Color(1.,.34,.1,.23*flash))
		caption_box(ui,local("Caiacul s-a blocat!   ·   %s / %s ca să ocolești obstacolul","Kayak stuck!   ·   Steer around the obstacle with %s / %s")%[h.binds.text(KEY_A),h.binds.text(KEY_D)])
	elif penalty>0.:
		caption_box(ui,local("Ai pierdut viteză!","Lost speed!"))
	elif race_time<4.2:
		caption_box(ui,local("%s / %s   ·   Vâslește stânga sau dreapta     /     Esc   ·   Pauză","%s / %s   ·   Steer left or right     /     Esc   ·   Pause")%[h.binds.text(KEY_A),h.binds.text(KEY_D)])
	elif mishap and timer<3.2:
		caption_box(ui,local("Răzvan   ·   Du-te după ajutor! Noi îl căutăm!","Răzvan   ·   Go get help! We’ll look for him!"))
