extends Control
const Lab=preload("res://Han/C1/goana.gd")
const BLACKOUT=.15
var chance=RandomNumberGenerator.new()
const CREAM=Color("14264c")
const HONEY=Color("812119")
const STOCK=preload("res://Han/Foaie.png")
const RED=Color("852a20")
var h
var choices=[]
var selection=[]
var section=0
var moment=0.
var preview=false
var origin=""
var world
var screen
var hum=AudioStreamPlayer.new()
var dream_id=-1
var paid=0
var added=0
var eye=0.
var notice=""
var dose=0
var served=0
var warning=0.
# All props live on the counter. The menu and the 3D service share a camera.
const CUP=Vector3(.746,1.176,-2.042)
const EYE=Vector3(.736,1.55,-.894)
const LOOK=Vector3(.72,1.378,-2.61)
var service
var china
var bottle
var liquid
var lamp
var gaze=Vector2.ZERO
var gaze_start=Vector2.ZERO
var looking=false
var drink_index=-1
var tint=Color.WHITE
var jet=[]
var stream_mat=StandardMaterial3D.new()

var saucer
var hand_root=Node3D.new()
var cuff=Node3D.new()
var sleeve
var skin
var linen
var stitch

# Split connected surfaces by their profile so the saucer stays on the wood.
func tableware(plate):
	var src=h.tray[0].mesh
	var out=ArrayMesh.new()
	for i in src.get_surface_count():
		var surf=src.surface_get_arrays(i)
		var src_ids=surf[Mesh.ARRAY_INDEX]
		var pos=surf[Mesh.ARRAY_VERTEX]
		var part=PackedInt32Array()
		for j in range(0,src_ids.size(),3):
			var floor_ring=false
			for corner in range(j,j+3):
				var v=pos[src_ids[corner]]
				if v.y<-.014 and Vector2(v.x,v.z).length()>.038:floor_ring=true
			if floor_ring==plate:
				for corner in range(j,j+3):part.append(src_ids[corner])
		if part.is_empty():continue
		surf[Mesh.ARRAY_INDEX]=part
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surf)
		out.surface_set_material(out.get_surface_count()-1,h.tray[0].get_active_material(i))
	return out

func fabric(rgb):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(rgb)
	mat.roughness=.69
	return mat

func piece(parent,m,mat,p):
	var o=MeshInstance3D.new()
	o.mesh=m
	o.material_override=mat
	parent.add_child(o)
	o.position=p
	return o

func tapered(parent,a,b,rb,rt,mat):
	var m=CylinderMesh.new()
	m.radial_segments=16
	m.top_radius=rt
	m.bottom_radius=rb
	m.height=(b-a).length()
	var o=piece(parent,m,mat,(a+b)*.5)
	o.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return o

func bead(parent,center_pt,r):
	var m=SphereMesh.new()
	m.radial_segments=12
	m.rings=6
	piece(parent,m,skin,center_pt).scale=2.*r

func build_hand():
	skin=fabric("cb875f")
	linen=fabric("d6b788")
	stitch=fabric("871c16")
	service.add_child(cuff)
	service.add_child(hand_root)
	sleeve=tapered(cuff,Vector3.ZERO,Vector3.UP,.071,.04,linen)
	for y in [.67,.766,.81,.94]:
		tapered(cuff,Vector3.UP*y,Vector3.UP*(y+.032),.076-.032*y,.076-.032*y,stitch)
	bead(hand_root,Vector3(.013,-.009,-.045),Vector3(.049,.061,.031))
	for j in 4:
		var y=.034-.021*j
		var grow=[.97,1.,.959,.86][j]
		var q=Vector3(.039,y,-.021)
		for p in [Vector3(.043,y,.016),Vector3(.024,y-.002,.041),Vector3(-.004*grow,y-.004,.044)]:
			tapered(hand_root,q,p,.0108*grow,.01*grow,skin)
			bead(hand_root,p,Vector3.ONE*.0102*grow)
			q=p
	tapered(hand_root,Vector3(.016,-.024,-.042),Vector3(-.032,.019,-.02),.023,.014,skin)
	tapered(hand_root,Vector3(-.032,.019,-.02),Vector3(-.038,.047,.017),.014,.011,skin)
	bead(hand_root,Vector3(-.038,.047,.017),Vector3.ONE*.011)

func grasp(amount):
	hand_root.visible=bottle.visible
	cuff.visible=bottle.visible
	hand_root.rotation=bottle.rotation
	hand_root.position=bottle.position+bottle.basis.y*(bottle.mesh.get_aabb().end.y*.59)
	hand_root.scale=Vector3.ONE*(.73+.27*amount)
	var wrist=hand_root.to_global(Vector3(.025,-.009,-.056))
	var elbow=Vector3(1.002,1.187,-2.39)
	var diff=wrist-elbow
	cuff.position=elbow
	cuff.quaternion=Quaternion(Vector3.UP,diff.normalized())
	cuff.scale=Vector3(1.,diff.length(),1.)

func setup_counter():
	service=Node3D.new()
	service.name="ServireBar"
	h.add_child(service)
	service.hide()
	build_hand()
	saucer=MeshInstance3D.new()
	service.add_child(saucer)
	saucer.mesh=tableware(true)
	saucer.position=CUP
	saucer.scale=Vector3.ONE*1.14
	china=MeshInstance3D.new()
	china.mesh=tableware(false)
	service.add_child(china)
	china.show()
	for i in china.mesh.get_surface_count():
		var origin=china.get_active_material(i)
		if origin is ShaderMaterial:
			liquid=origin.duplicate()
			china.set_surface_override_material(i,liquid)
	bottle=MeshInstance3D.new()
	service.add_child(bottle)
	lamp=OmniLight3D.new()
	service.add_child(lamp)
	lamp.position=CUP+Vector3.UP*.15
	lamp.omni_range=.32
	stream_mat.emission_enabled=true
	stream_mat.roughness=.22
	for i in 9:
		var section3d=MeshInstance3D.new()
		var tube=CylinderMesh.new()
		tube.top_radius=.0055
		tube.bottom_radius=.005
		tube.radial_segments=9
		tube.height=1.
		section3d.mesh=tube
		section3d.material_override=stream_mat
		section3d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		service.add_child(section3d)
		jet.append(section3d)

func camera_to(side):
	if h.camera_tween:h.camera_tween.kill()
	h.camera_tween=h.look_at_point(EYE,LOOK+Vector3.RIGHT*side,46.,.018 if h.motion==2 else .425)

func pour_at_counter():
	gaze=Vector2.ZERO
	looking=false
	drink_index=-1
	if h.camera_tween:h.camera_tween.kill()
	gaze_start=Vector2(h.cam.rotation.y,h.cam.rotation.x)
	service.show()
	china.show()
	china.position=CUP
	china.rotation=Vector3.ZERO
	china.scale=Vector3.ONE*1.14
	h.gesture(h.host,"vorba")
	counter_tick()

func stream_between(a,b,active):
	for j in jet.size():
		var obj=jet[j]
		obj.visible=active
		if not active:continue
		var t=float(j+1)/jet.size()
		var u=float(j)/jet.size()
		var end=a+(b-a)*Vector3(t,t*t,t)
		var start=a+(b-a)*Vector3(u,u*u,u)
		var dir=end-start
		obj.position=(end+start)*.5
		obj.quaternion=Quaternion(Vector3.UP,dir.normalized())
		obj.scale.y=dir.length()+.001

func counter_tick():
	var lead=smoothstep(.0,.448,moment)
	var take=smoothstep(1.48,2.053,moment)
	var aim=Transform3D(Basis.IDENTITY,EYE).looking_at(LOOK)
	var angle=aim.basis.get_euler()
	var sip=sin(PI*smoothstep(1.68,2.38,moment)) if h.motion==0 else 0.
	h.cam.position=EYE
	h.cam.fov=46.-2.4*sip
	h.cam.rotation=Vector3(lerpf(gaze_start.y,angle.x,lead)+gaze.y+.054*sip,lerp_angle(gaze_start.x,angle.y,lead)+gaze.x,0)
	var total=selection.size()
	var phase=clampf((moment-.24)/1.182,0.,.99999)*total
	var idx=int(phase)
	if drink_index!=idx:
		drink_index=idx
		var id=selection[idx]
		bottle.mesh=h.bottles[id].mesh
		tint=Color(h.BREWS[id]).lightened(.28)
		stream_mat.albedo_color=tint
		stream_mat.emission=tint*.58
		lamp.light_color=tint
		h.cue("Dop",-9.,.94+.08*idx)
	var frac=fmod(phase,1.)
	var angle_weight=smoothstep(.0,.215,frac)*(1.-smoothstep(.76,1.,frac))
	var lift=smoothstep(.06,.365,moment)*(1.-smoothstep(1.29,1.59,moment))
	var side=1.
	var mouth=CUP+Vector3(side*lerpf(.212,.026,angle_weight),.2+.013*sin(9.*moment),-.042)
	var spout=bottle.mesh.get_aabb().end.y
	var units=.207/maxf(.1,spout)
	bottle.visible=moment<1.6
	bottle.rotation=Vector3(0,0,side*angle_weight*1.946)
	bottle.scale=Vector3.ONE*units*(.66+.34*lift)
	var rest=CUP+Vector3(side*.22,-.037,-.086)
	bottle.position=rest.lerp(mouth-bottle.basis.y*spout,lift)
	grasp(lift)
	var tip=bottle.position+bottle.basis.y*spout
	stream_between(tip,CUP+Vector3.UP*.031,angle_weight>.78 and lift>.74)
	lamp.light_energy=.24*angle_weight
	liquid.set_shader_parameter("liquid",Color("3c9959"))
	liquid.set_shader_parameter("wave",.43+angle_weight)
	liquid.set_shader_parameter("level",smoothstep(.25,1.39,moment))
	var lip=h.cam.to_global(Vector3(.024,-.041,-.155))
	china.position=CUP.lerp(lip,take)+Vector3.UP*(.023*sin(PI*take))
	china.rotation=h.cam.rotation*take+Vector3(-.571,0,.127)*smoothstep(1.816,2.048,moment)
	china.visible=moment<2.095
	if moment>1.49 and h.host.animation=="asteptare" and moment<1.61:h.gesture(h.host,"ras")

func setup(game):
	h=game
	h.hud.add_child(self)
	mouse_filter=MOUSE_FILTER_IGNORE
	z_index=15
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(hum)
	hum.bus="EfecteHan"
	setup_counter()
	hide()

func clear_hud():
	h.dialog.hide()
	h.theatre.hide()
	h.menu.hide()
	h.meter.hide()
	h.prompt.hide()
	h.toast.hide()
	h.player_badge.hide()
	h.hud.get_node("Centru").hide()
	h.hud.get_node("Benzi").hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	choices.clear()
	show()
	queue_redraw()

func travel():
	if h.data.lost or h.locked_inside():return
	h.travel_to(Vector3(.993,0,-.806),0.,-.13)
	h.conversation("Ancuta")
	open()

func open():
	clear_hud()
	service.hide()
	h.room.get_node("Cheia").hide()
	h.reset_host()
	h.host.position.z=-2.472
	camera_to(.505)
	selection.clear()
	section=0
	h.mode="bar"
	moment=0.
	preview=false

var lab_page=false
func test_menu():
	if h.mode not in ["vis","vise"]:
		origin=h.mode
		lab_page=false
	clear_hud()
	preview=true
	h.mode="vise"
	moment=0.

func switch_page():
	lab_page=not lab_page
	choices.clear()
	h.cue("carte",-8.)
	queue_redraw()

func try_day(index):
	hide()
	choices.clear()
	preview=false
	h.preview_day(index,origin=="menu")

func end_test():
	hide()
	choices.clear()
	preview=false
	h.leave_test()

func back():
	service.hide()
	if not preview:h.reset_host()
	looking=false
	hide()
	if not preview:
		camera_to(0.)
		h.hud.get_node("Benzi").show()
		h.ancuta()
	elif origin=="menu":h.title_screen()
	elif origin=="dialog":h.side_games()
	else:h.travel_to(h.player.position,h.yaw,h.pitch)

func pick(id):
	if id<0 or id>=h.DRINKS.size() or (id==21 and id not in h.data.unlocked):return
	if id in selection:selection.erase(id)
	elif selection.size()<3:selection.append(id)
	else:
		warning=1.3
		notice="Scoate o sticlă înainte să alegi alta."
		return
	h.cue("Dop",-11.,1.+.12*selection.size())
	queue_redraw()

func change(n):
	section=(section+n+3)%3
	h.cue("carte",-9.,1.1)

func cost():
	var price=0
	for k in selection:price+=1+floori(h.potency(k)/7.)
	return price

func units():
	var v=0
	for k in selection:v+=h.potency(k)
	return mini(15,v)

func serve():
	if h.mode!="bar" or selection.is_empty() or cost()>h.data.coins:return
	h.mode="servire"
	choices.clear()
	moment=0.
	served=0
	paid=cost()
	h.data.coins-=paid
	h.money_before=h.data.coins
	added=units()
	h.data.special_run=h.data.special_run or selection.any(func(id):return id not in h.NEW.unlocked)
	if not h.data.rest:h.data.night_cap=h.resistance()
	dose=mini(h.data.night_cap-1,h.data.alcohol+added)
	dream_id=destination()
	# The payment and drink are committed together when the cup reaches the player.
	h.cue("Jetoane",-5.)
	pour_at_counter()

func destination():
	return 2 if chance.randf()<BLACKOUT else -1

func play_dream(id):
	if world or id not in [2,3,4]:return
	service.hide()
	if not preview:h.reset_host()
	clear_hud()
	dream_id=id
	h.mode="vis"
	moment=0.
	screen=SubViewport.new()
	screen.size=Vector2i(1280,720)
	screen.own_world_3d=true
	screen.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(screen)
	world=Lab.new()
	screen.add_child(world)
	world.start(id,h)
	if id<3 and not h.mute and not h.skip_sound:
		hum.stream=preload("res://Sunete/Neon.ogg")
		hum.volume_db=2.
		hum.play()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	h.cue("Taina",-4.,.68)

func wake():
	if not world:return
	var fought=world.fight_over()
	var fee=world.loss_cost()
	hum.stop()
	screen.queue_free()
	world=null
	screen=null
	h.cue("LaMasa",-4.,1.24)
	eye=1.06
	if preview and not fought:
		test_menu()
		return
	# F7 can start from the title. Keep its walk back to the bar in the same sandbox.
	if preview and h.test_day<0 and not h.dizzy_test:
		h.practice_snapshot(origin=="menu")
		h.test_day=clampi(h.current_day(),0,h.ORDER.size()-1)
		h.data.lost=false
		h.finish_intro()
	preview=false
	if fee>0:
		h.data.coins-=fee
		h.commit()
	h.travel_to(Vector3(.993,0,-.806),0.,-.13)
	h.twist=.58
	h.say(("Matei a câștigat   ·   −%d lei"%fee if fee else "Te-ai trezit la bar."),3.1)

func handle(e):
	var key=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed
	if e.is_action_pressed("ui_cancel"):
		if world and world.fight_over():return
		if world and preview:wake()
		elif h.mode in ["bar","vise"]:back()
		elif world:world.pause()
		return
	if h.mode=="vis":
		if world:world.handle(e)
		return
	if h.mode=="servire":
		if e is InputEventMouseMotion:
			gaze-=e.screen_relative*.0014
			gaze=gaze.clamp(Vector2(-.34,-.23),Vector2(.34,.24))
		return
	if h.mode=="bar" and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		looking=e.pressed
		camera_to(0. if looking else .505)
		return
	if looking:return
	if click and e.button_index==MOUSE_BUTTON_LEFT:
		for pair in choices:
			if pair[0].has_point(e.position):
				pair[1].call()
				return
	if not key:return
	var k=e.physical_keycode
	if h.mode=="vise":
		if k==KEY_TAB:switch_page()
		elif k==KEY_F7:back()
		elif k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
			if not lab_page:try_day(k-KEY_1)
			elif k<=KEY_3:play_dream(2+k-KEY_1)
		return
	if k>=KEY_1 and k<=KEY_7:pick(section*7+k-KEY_1)
	elif k==KEY_8 and section==2:pick(21)
	elif k in [KEY_ENTER,KEY_KP_ENTER]:serve()
	elif k in [KEY_LEFT,KEY_RIGHT]:change(1 if k==KEY_RIGHT else -1)

func _process(dt):
	if not visible:return
	eye=maxf(0.,eye-dt)
	if h.mode not in ["bar","servire","vis","vise"]:
		if eye==0.:hide()
		queue_redraw()
		return
	moment+=dt
	warning=maxf(0.,warning-dt)
	if h.mode=="servire":
		counter_tick()
		if moment>.36 and served==0:served=1
		if moment>.91 and served==1:
			served=2
			h.cue("ceasca",-3.,.83)
		if moment>1.92 and served==2:
			served=3
			for id in selection:
				h.remember_glass(id)
				h.aftertaste=.34
			h.data.alcohol=mini(dose,floori(h.data.night_cap*.58)) if dream_id==2 else dose
			h.commit()
			h.cue("Pahar",-2.,1.05)
			h.twist=.65
		if moment>=2.55:
			if dream_id==2:play_dream(dream_id)
			else:open()
	elif world:
		world.tick(minf(dt,.06))
		if world.finished:wake()
	queue_redraw()

func line(t,x,y,w,font=22,color=Color("ffedc5")):
	if not world and h.mode!="servire" and color==Color("ffedc5"):color=CREAM
	var face=h.velvet.serif
	while font>13 and face.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,font).x>w:font-=1
	draw_string(face,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_CENTER,w,font,color)

func box(rect,fill,border):
	var style=StyleBoxFlat.new()
	style.set_corner_radius_all(10)
	style.bg_color=fill
	style.set_border_width_all(1)
	style.border_color=border
	draw_style_box(style,rect)

func button(rect,t,action,active=false,disabled=false):
	var pos=get_local_mouse_position()-(Vector2(-267,24) if h.mode=="vise" else Vector2.ZERO)
	var over=rect.has_point(pos) and not disabled
	box(rect,Color("dfbf9b") if disabled else (Color("b33721") if over else (RED if active else Color("ffe6bf7d"))),Color("ac6939") if not over else Color("741a18"))
	if not disabled:choices.append([Rect2(rect.position+get_local_mouse_position()-pos,rect.size),action])
	line(t,rect.position.x+9,rect.get_center().y+7,rect.size.x-18,20,Color("836451") if disabled else (Color("ffecca") if active or over else CREAM))

func _draw():
	choices.clear()
	if world:
		draw_texture_rect(screen.get_texture(),Rect2(Vector2.ZERO,size),false)
		world.overlay(self)
	elif h.mode=="vise":
		draw_texture_rect(STOCK,Rect2(Vector2.ZERO,size),false)
		
		draw_set_transform(Vector2(-267,24))
		line("Sala C1" if lab_page else "Alege ziua",0,145,size.x,32)
		line("Probă liberă   ·   Partida ta rămâne neatinsă",0,174,size.x,16,HONEY)
		if lab_page:
			for i in 3:
				button(Rect2(450,201+81*i,380,56),["1   ·   Sala C1 și duelul","2   ·   Purcar contra lui Matei","3   ·   Cursa lui Purcar"][i],play_dream.bind(2+i),i==0)
		else:
			for day in h.ORDER.size():
				var slot=h.ORDER[day]
				var y=187+55*day
				var title=["Matei","Robi","Nicu","Cipri","Bora"][day]
				button(Rect2(464,y,352,51),"Ziua %d    ·    %s"%[day+1,title],try_day.bind(day),h.test_day==day)
				draw_texture_rect(h.cast_art[slot].get_frame_texture("asteptare",0),Rect2(474,y+2,49,48),false)
		button(Rect2(464,470,352,43),"Duelurile din han    ·    Tab" if lab_page else "Sala C1    ·    Tab",switch_page)
		if h.test_day>=0 or h.dizzy_test:
			button(Rect2(464,522,201,40),"Încheie proba",end_test,true)
			button(Rect2(671,522,145,40),"Înapoi",back)
		else:button(Rect2(494,522,292,40),"Înapoi    ·    Esc",back)
	elif h.mode=="bar":
		if looking:return
		box(Rect2(603,38,571,639),Color("713a23"),Color("c68c52"))
		draw_texture_rect_region(STOCK,Rect2(608,43,561,629),Rect2(299,211,468,513))
		line("%d lei    ·    Alcoolemie   %d/%d"%[h.data.coins,h.data.alcohol,h.data.night_cap],620,86,533,22,HONEY)
		button(Rect2(624,103,54,38),"‹",change.bind(-1))
		button(Rect2(1096,103,54,38),"›",change.bind(1))
		line("Amestecă până la 3    ·    %d / 3"%(section+1),686,128,403,20)
		var last=section==2
		for j in (8 if last else 7):
			var id=j+section*7
			var price=1+floori(h.potency(id)/7.)
			var txt=("%d    "%(j+1))+h.DRINKS[id]+"    ·    +%d   ·   "%h.potency(id)+("1 leu" if price==1 else "%d lei"%price)
			var locked=id==21 and id not in h.data.unlocked
			if locked:txt="8    mestervadász    ·    Bate-l pe Cipri"
			button(Rect2(624,156+j*(44 if last else 49),526,38 if last else 43),txt,pick.bind(id),id in selection,locked)
		var mix=[]
		for id in selection:mix.append(h.DRINKS[id])
		var text="Selectează sticlele de pe rafturi." if not mix else " + ".join(mix)
		line(notice if warning>0 else text,623,530,530,19,HONEY)
		line("Maxim +15 pe ceașcă    ·    15% șanse de blackout în C1",625,562,524,16)
		var order="Toarnă   +%d    ·    "%units()+("1 leu" if cost()==1 else "%d lei"%cost())
		button(Rect2(624,588,317,54),order if cost()<=h.data.coins else "Nu ai destui lei",serve,true,not selection or cost()>h.data.coins)
		button(Rect2(950,588,200,54),"Înapoi   ·   Esc",back)
	elif h.mode=="servire":
		if moment>2.12:
			box(Rect2(506,611,268,47),Color("301c18cf"),Color("efc99b73"))
			line("−%d lei    ·    %d/%d"%[paid,dose,h.data.night_cap],506,642,268,20)
		if dream_id==2:draw_rect(Rect2(0,0,1280,720),Color(0,0,0,smoothstep(2.07,2.54,moment)))
	draw_set_transform(Vector2.ZERO)
	if eye>0.:
		var b=360*(smoothstep(.59,1.06,eye)+.66*sin(PI*clampf((.54-eye)/.38,0.,1.)))
		draw_rect(Rect2(0,0,1280,b),Color.BLACK)
		draw_rect(Rect2(0,720-b,1280,b),Color.BLACK)
