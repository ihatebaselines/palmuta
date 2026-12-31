extends "res://Han/C1/sala.gd"
const Fight=preload("res://Han/C1/punte.gd")
const Run=preload("res://Han/C1/semnal.gd")
const FACE=preload("res://Distributie/Matei-Fuga.tres")
const LENS=Vector3(-3.85,3.36,6.079)
const REFERENCE=Vector3(-.07,-.264,1.13)
const GRID=.13
const RADIUS=.201
const ORIGIN=Vector3(-2.01,0,4.59)
var state="camera"
var phase_time=0.
var guide_grid=AStarGrid2D.new()
var turn_time=0.
var route=PackedVector2Array()
var near_pc=-1
var last_scan=-1
var scan_time=-1.
var checks=0
var required=0
var valid=-1
var rise=0.
var height=0.
var lockout=0.
var jump_buffer=0.
var threat
var flame
var daylight=1.
var tip=""
var tip_time=0.
var arcade
var limbs=[]
var go_to_screen=Transform3D.IDENTITY
var current_target=Transform3D.IDENTITY
var rear=false

func start(id,game):
	h=game
	add_child(cam)
	cam.fov=58.
	cam.near=.035
	cam.far=30.
	cam.current=true
	if id==4:arcade=Run.new()
	else:arcade=Fight.new()
	if id>=3:
		state="arcade"
		arcade.begin(h,.62)
		return
	build_room()
	rng.randomize()
	required=rng.randi_range(3,6)
	prepare_routes()
	body()
	cam.position=LENS
	cam.look_at(REFERENCE)
	hunter.hide()

func body():
	hunter=Node3D.new()
	add_child(hunter)
	threat=AnimatedSprite3D.new()
	hunter.add_child(threat)
	threat.sprite_frames=FACE
	threat.pixel_size=.00429
	threat.position=Vector3(0,1.049,0)
	threat.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	threat.alpha_scissor_threshold=.43
	threat.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	threat.play("fuga")
	threat.modulate=Color(1.,.54,.54)
	flame=OmniLight3D.new()
	hunter.add_child(flame)
	flame.position=Vector3(0,.84,0)
	flame.light_color=Color("ff3e1b")
	flame.omni_range=3.1
	var skin=material("180d1a")
	for i in 6:
		var arm=Node3D.new()
		hunter.add_child(arm)
		arm.position=Vector3(.04,1.08,-.126)
		var side=1 if i%2 else -1
		var knee=Vector3(side*.574,.66-(i>>1)*.555,-.068)
		rod(arm,Vector3.ZERO,knee,.082,.053,skin)
		var joint=knee+Vector3(side*.269,-.285,.235)
		rod(arm,knee,joint,.066,.033,skin)
		rod(arm,joint,joint+Vector3(-side*.087,-.137,.256),.038,.003,skin)
		limbs.append(arm)
	
func prepare_routes():
	guide_grid.region=Rect2i(-33,-47,67,95)
	guide_grid.cell_size=Vector2.ONE*GRID
	guide_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	guide_grid.update()
	for ix in range(-33,34):
		for iz in range(-47,48):
			var cell_id=Vector2i(ix,iz)
			var p=guide_grid.get_point_position(cell_id)
			if not free_at(p,false):guide_grid.set_point_solid(cell_id)

func grid_id(p):
	var cell_id=Vector2i(roundi(p.x/GRID),roundi(p.z/GRID))
	if guide_grid.is_in_boundsv(cell_id) and not guide_grid.is_point_solid(cell_id):return cell_id
	for radius in range(1,8):
		var best=INF
		var chosen=cell_id
		for i in range(-radius,radius+1):
			for j in range(-radius,radius+1):
				var t=cell_id+Vector2i(i,j)
				if guide_grid.is_in_boundsv(t) and not guide_grid.is_point_solid(t):
					var dist=Vector2(p.x,p.z).distance_squared_to(guide_grid.get_point_position(t))
					if dist<best:
						best=dist
						chosen=t
		if best<INF:return chosen
	return Vector2i(0,38)

func free_at(p:Vector2,jumping):
	if absf(p.x)>WALL-RADIUS or absf(p.y)>END-RADIUS:return false
	for obstacle in solid:
		if obstacle.grow(RADIUS).has_point(p):return false
	if not jumping:
		for obstacle in hurdles:
			if obstacle.grow(RADIUS).has_point(p):return false
	return true

func ground_move(step:Vector3):
	var location=Vector2(hero.x,hero.z)
	var stride=Vector2(step.x,step.z)
	var slices=maxi(1,ceili(stride.length()/.069))
	stride/=slices
	for i in slices:
		if free_at(location+Vector2(stride.x,0),height>=.385):location.x+=stride.x
		if free_at(location+Vector2(0,stride.y),height>=.385):location.y+=stride.y
	hero=Vector3(location.x,0,location.y)

func begin_search():
	if state=="camera":deploy()
	state="search"
	phase_time=0.
	safe=4.2 if catches==0 else 3.5
	if valid>=0:safe=6.
	height=0.
	rise=0.
	jump_buffer=0.
	lockout=0.
	hero=ORIGIN
	hunter.position=Vector3(2.12,0,-.52)
	hunter.show()
	turn_time=0.
	route.clear()
	rear=false
	yaw=-.27
	pitch=-.15
	cam.fov=72.
	gap=hero.distance_to(hunter.position)
	set_view()
	tell("Găsește calculatorul care te scoate din C1." if valid<0 else "Reconectează-te la C1 / %02d."%(valid+1),2.6)
	h.cue("Hus",-7.,.71)

func tell(txt,seconds):
	tip=txt
	tip_time=seconds

func pause():
	super.pause()
	if not threat:return
	if paused:threat.pause()
	else:threat.play()

func handle(e):
	if paused:
		super.handle(e)
		return
	var key=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if state=="camera":
		if click or key:begin_search()
		return
	if state=="arcade":
		if arcade is Fight:arcade.handle(e)
		elif click or (key and e.physical_keycode in [KEY_SPACE,KEY_UP,KEY_W]):arcade.press()
		return
	if state!="search":return
	if e is InputEventMouseMotion:
		yaw-=e.screen_relative.x*.0022*h.sensitivity
		pitch=clampf(pitch-e.screen_relative.y*.0022*h.sensitivity,-1.23,1.16)
		set_view()
	if click or (key and e.physical_keycode==KEY_E):scan()
	if key and e.physical_keycode==KEY_SPACE:jump_buffer=.14

func aim():
	var best=-1
	var closest=.88
	var forward=-cam.global_basis.z
	for i in pcs.size():
		var pc=pcs[i]
		var d=pc.pos-cam.position
		var squared=d.length_squared()
		if squared>2.42*2.42 or d.dot(pc.dir)>-.38:continue
		var dist=sqrt(squared)
		var focus=d.dot(forward)/dist-.018*dist
		if focus>closest:
			best=i
			closest=focus
	if best==near_pc:return
	if near_pc>=0:pcs[near_pc].panel.set_shader_parameter("on",.22 if pcs[near_pc].state else 0.)
	near_pc=best
	if best>=0:pcs[best].panel.set_shader_parameter("on",1.)

func scan():
	if state!="search" or lockout>0.:return
	aim()
	if near_pc<0:return
	var pc=pcs[near_pc]
	if pc.state==1:
		tell("C1 / %02d  ·  Deja verificat"%(near_pc+1),.57)
		return
	lockout=.32
	last_scan=near_pc
	scan_time=clock
	if pc.state==0:checks+=1
	# Randomise the discovery index so any seat can be the exit, never the first two.
	if valid<0 and checks==required:valid=near_pc
	if near_pc==valid:
		pc.state=2
		pc.label.text="CONECTAT"
		pc.label.modulate=Color("8affbb")
		pc.panel.set_shader_parameter("ink",pc.label.modulate)
		go_to_screen=cam.global_transform
		var destination=pc.pos+pc.dir*.207
		current_target=Transform3D(Basis.looking_at(-pc.dir),destination)
		h.cue("cheie",-5.,1.3)
		state="boot"
		phase_time=0.
		return
	pc.state=1
	pc.label.text="×   %02d"%(near_pc+1)
	pc.label.modulate=Color("ff8059")
	pc.panel.set_shader_parameter("ink",pc.label.modulate)
	pc.led.material_override=emergency
	safe=maxf(safe,.89)
	h.cue("Dop",-5.,1.27)
	tell("C1 / %02d  ·  Fără semnal"%(near_pc+1),.74)

func set_view():
	var bob=0. if h.motion!=0 else .024*sin(steps*2.)
	cam.position=hero+Vector3(0,1.516+height+bob,0)
	cam.rotation=Vector3(pitch,yaw+(PI if rear else 0.),0.)
	aim()

func run_input(dt):
	yaw+=dt*2.35*(float(Input.is_physical_key_pressed(KEY_LEFT))-float(Input.is_physical_key_pressed(KEY_RIGHT)))
	var v=Vector3(float(h.binds.held(KEY_D))-float(h.binds.held(KEY_A)),0,float(h.binds.held(KEY_S))-float(h.binds.held(KEY_W)))
	rear=h.binds.held(KEY_C)
	var speed=6.01 if h.binds.held(KEY_SHIFT) else 4.23
	var dist=speed*dt
	var floor_y=0. if free_at(Vector2(hero.x,hero.z),false) else .393
	if jump_buffer>0. and height<=floor_y+.002 and rise<=0.:
		jump_buffer=0.
		rise=4.78
		h.cue("Hus",-10.,1.41)
	jump_buffer-=dt
	rise-=dt*16.5
	height=maxf(floor_y,height+dt*rise)
	if height<=floor_y:rise=0.
	var before=hero
	ground_move(v.normalized().rotated(Vector3.UP,yaw)*dist)
	if height<.012:
		var stride=before.distance_to(hero)*2.12
		steps+=stride
		if fmod(steps,PI)<stride:h.cue("pas",-13.,1.+.08*cos(steps))
	set_view()

func pursue(dt):
	gap=hero.distance_to(hunter.position)
	var phase=phase_time*8.6
	var delta=hero-hunter.position
	hunter.rotation.y=atan2(delta.x,delta.z)
	for i in limbs.size():
		limbs[i].rotation.z=.28*sin(phase+.93*i)
		limbs[i].rotation.x=.26*cos(phase+i*4.)
	flame.light_energy=2.68+.21*cos(phase*1.436)
	if safe>0.:
		safe-=dt
		return
	turn_time-=dt
	if turn_time<=0.:
		turn_time=.175
		route=guide_grid.get_point_path(grid_id(hunter.position),grid_id(hero))
		if route.size()>1:route.remove_at(0)
	var speed=clampf(2.72+.145*checks+.005*phase_time-.16*catches,2.4,3.88)
	var budget=speed*dt
	while not route.is_empty() and budget>0.:
		var dest=Vector3(route[0].x,0,route[0].y)
		var distance=hunter.position.distance_to(dest)
		hunter.position=hunter.position.move_toward(dest,budget)
		budget-=distance
		if distance<.0001 or budget>=0.:route.remove_at(0)
	clatter-=dt
	if clatter<=0:
		clatter=.26+minf(.19,gap*.026)
		h.cue("Cal",clampf(-gap*2.-2.,-27.,-5.),.43+.03*speed)
	if gap<.807 and (route.size()<=9 or gap<.48):
		catches+=1
		h.cue("Poc",-5.,.53)
		state="caught"
		phase_time=0.
		if h.motion==0:
			cam.position=hunter.position+hunter.basis.z*.98+Vector3.UP*1.51
			cam.look_at(hunter.position+Vector3.UP*1.44)

var dark_room=false
func emergency_lights():
	if daylight<=0. and dark_room:
		if h.motion==0:
			for i in lamps.size():lamps[i].light_energy=.91+.12*sin(phase_time*3.+i)
		return
	dark_room=daylight<=0.
	var alarm_amount=1.-daylight
	room_env.ambient_light_energy=lerpf(.582,.264,alarm_amount)
	room_env.ambient_light_color=Color("e1eaff").lerp(Color("a1b6d5"),alarm_amount)
	base_light.light_energy=.095*daylight
	lamp_strip.emission=Color("f6f7ff").lerp(Color("5a8bae"),alarm_amount)
	for i in lamps.size():
		var red=i==3 or i==0
		lamps[i].light_color=Color("fff5e2").lerp(Color("ff4a26" if red else "85bdff"),alarm_amount)
		lamps[i].light_energy=.42+alarm_amount*(.49+(.12*sin(phase_time*3.+i) if h.motion==0 else 0.))

func fight_over():
	return state=="out" and arcade is Fight

func loss_cost():
	return arcade.loss_cost() if fight_over() else 0

func tick(dt):
	if paused or finished:return
	clock+=dt
	phase_time+=dt
	lockout-=dt
	tip_time-=dt
	match state:
		"camera":
			if phase_time>=2.46:begin_search()
		"search":
			daylight=maxf(0.,daylight-dt*.42)
			emergency_lights()
			clock_hands[1].rotation.z-=dt*2.9
			run_input(dt)
			pursue(dt)
		"caught":
			if phase_time>1.45:begin_search()
		"boot":
			cam.global_transform=go_to_screen.interpolate_with(current_target,1. if h.motion!=0 else smoothstep(0.,.72,phase_time))
			if phase_time>1.06:
				arcade.begin(h,maxf(.32,clampf(gap/8.,0.,1.)))
				state="arcade"
				phase_time=0.
		"arcade":
			arcade.tick(dt)
			if arcade.done or (arcade is Fight and arcade.lost):
				state="out"
				phase_time=0.
				h.cue("cheie" if arcade.done else "Jetoane",-4.)
		"out":
			if phase_time>1.58:finished=true

func overlay(ui):
	if paused:
		super.overlay(ui)
		return
	if state=="arcade" or state=="out":
		arcade.paint(ui)
		if state=="out":
			ui.draw_rect(Rect2(0,0,1280,720),Color(0,0,0,smoothstep(.81,1.52,phase_time)))
		return
	if state=="camera":
		ui.draw_rect(Rect2(0,0,1280,720),Color("0c1511"),false,5.)
		ui.draw_circle(Vector2(55,51),6.,Color("de2537"))
		ui.line("REC    16:04:59",73,59,160,20)
		ui.line("SALA C1",999,668,226,28)
		return
	if state=="boot":
		ui.draw_rect(Rect2(0,0,1280,720),Color(0.,.04,.07,smoothstep(.24,.57,phase_time)))
		var load_ratio=smoothstep(.21,.89,phase_time)
		var green=Color("87ffcc")
		if load_ratio>0.:
			ui.line("C1 / %02d    ·    Conectat"%(valid+1),390,334,500,24,green)
			for i in 28:
				ui.draw_rect(Rect2(473+12*i,361,9,14),green if i<28*load_ratio else Color("174044"))
			ui.line("Purcar   ×   Matei",442,420,396,19,Color(green,load_ratio))
		return
	if state=="caught":
		ui.draw_rect(Rect2(0,0,1280,720),Color(.14,.013,.024,smoothstep(.17,1.03,phase_time)))
		ui.line("Matei te-a prins.",0,597,1280,33)
		ui.line("Calculatoarele verificate rămân marcate.",0,633,1280,18)
		return
	var danger=clampf((5.21-gap)/4.,0.,1.)
	for i in 10:ui.draw_rect(Rect2(6*i,6*i,1280-12*i,720-12*i),Color(.55,.017,.024,.4*danger*(1.-i*.1)),false,6.)
	ui.draw_circle(Vector2(640,360),3.,Color("fff4d8"))
	if near_pc>=0:
		var pc=pcs[near_pc]
		var point=cam.unproject_position(pc.pos)
		var span=clampf(162./cam.position.distance_to(pc.pos),36.,132.)
		var color=Color("80efdf") if pc.state!=1 else Color("ff8768")
		for dx in [-1,1]:
			for dy in [-1,1]:
				var corner=point+Vector2(dx,dy*.62)*span
				ui.draw_polyline([corner-Vector2(dx*16,0),corner,corner-Vector2(0,dy*12)],color,2.,true)
		if pc.state==0 and h.motion==0:
			var y=point.y+span*.57*sin(clock*3.)
			ui.draw_line(Vector2(point.x-span,y),Vector2(point.x+span,y),Color(color,.43),2.)
	if last_scan>=0 and clock-scan_time<.5 and h.motion==0:
		var q=pcs[last_scan].pos
		if not cam.is_position_behind(q):
			var t=(clock-scan_time)*2.
			ui.draw_arc(cam.unproject_position(q),18+82*t,0.,TAU,52,Color(1.,.42,.27,1.-t),3.,true)
	ui.box(Rect2(26,23,248,48),Color("0b1824dc"),Color("7696ae65"))
	ui.line("C1    /    %02d verificate"%checks,30,55,240,19)
	if tip_time>0. or near_pc>=0:
		var text=tip if tip_time>0. and (near_pc<0 or pcs[near_pc].state!=0) else ("%s   ·   Verifică %02d"%[h.binds.text(KEY_E),near_pc+1] if pcs[near_pc].state==0 else ("Deja verificat" if pcs[near_pc].state==1 else h.binds.text(KEY_E)+"   ·   Conectare"))
		var span=h.velvet.serif.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+51.
		ui.box(Rect2(640-span*.5,617,span,45),Color("101621e6"),Color("8b9cad88"))
		ui.line(text,640-span*.5,646,span,19)
	var bearing=atan2(hunter.position.x-hero.x,hunter.position.z-hero.z)-cam.rotation.y
	var toward=Vector2(sin(bearing),cos(bearing))
	var red=Color("ff6245") if safe<=0 else Color("79ffca")
	if safe>0.:
		ui.draw_arc(Vector2(1201,61),34.,-PI*.5,TAU*minf(1.,safe/4.2)-PI*.5,48,red,2.,true)
	elif danger>.32 and h.motion==0:
		ui.draw_arc(Vector2(1201,61),33.+4.*sin(12*clock),0.,TAU,44,Color(red,danger),2.,true)
	ui.draw_arc(Vector2(1201,61),28.,0.,TAU,48,Color("141923d6"),5.,true)
	ui.draw_circle(Vector2(1201,61),4.,Color("ddd8b9"))
	ui.draw_circle(Vector2(1201,61)+toward*clampf(gap*4.,8.,27.),6.,red)
	ui.line("Matei   %d m"%ceili(gap),1127,117,148,17)
