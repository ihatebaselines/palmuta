extends Control
const Lab=preload("res://Han/C1/goana.gd")
const Woods=preload("res://Han/Codru/poteca.gd")
const LAB_CHANCE=.15
const FOREST=5
const RIVER=6
const Regatta=preload("res://Han/Somes/cursa.gd")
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
var inn_disabled=false
var hum=AudioStreamPlayer.new()
var dream_id=-1
var forest_lens:ColorRect
var paid=0
var serving=preload("res://Han/servire.gd").new()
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
var sample_bottle
var automatic=false

func close_sample():
	if not sample_bottle:return
	h.exhibit.close()
	sample_bottle.hide()
	sample_bottle.queue_free()
	sample_bottle=null
	automatic=false
	queue_redraw()

func show_sample(auto=false):
	close_sample()
	if not selection or h.mode!="bar":return
	var id=selection.back()
	if auto and (h.lighting.quality==0 or h.motion==2 or id in h.exhibit.seen):return
	sample_bottle=MeshInstance3D.new()
	sample_bottle.mesh=h.bottle_at(id).mesh
	sample_bottle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.cam.add_child(sample_bottle)
	var lamp=OmniLight3D.new()
	h.cam.add_child(lamp)
	lamp.position=Vector3(-.17,.13,-.16)
	lamp.omni_range=.64
	lamp.light_energy=.94
	sample_bottle.tree_exiting.connect(lamp.queue_free)
	var span=h.cam.project_position(Vector2.ZERO,.42).distance_to(h.cam.project_position(Vector2(0,h.get_viewport().get_visible_rect().size.y),.42))
	sample_bottle.scale=Vector3.ONE*span*.448/sample_bottle.mesh.get_aabb().size.y
	h.exhibit.open(h,id,sample_bottle)
	if not auto and not h.exhibit.rig and h.lighting.quality>0 and h.motion!=2:h.exhibit.play()
	automatic=auto
	frame_sample(0.)
	queue_redraw()

func frame_sample(delta):
	if h.mode!="bar" or (automatic and not h.exhibit.rig):
		close_sample()
		return
	var b=sample_bottle
	b.scale=h.exhibit.base_scale
	b.rotation=Vector3(.0,.5,.0)
	var center=h.cam.project_position(h.get_viewport().get_visible_rect().size*Vector2(.151,.52),.42)
	b.global_position=center-b.global_basis*b.mesh.get_aabb().get_center()
	h.exhibit.update(delta)
var meniscus
var detailed=false
var stopper
var tossed=false
var wet=false
var spilled=false
var launch=Vector3.ZERO
var opened_at=0.

func service_effects(tip,angle,flow,take):
	if not tossed and moment>=.22:
		tossed=true
		opened_at=moment
		launch=tip
		if not stopper:
			stopper=MeshInstance3D.new()
			stopper.mesh=CylinderMesh.new()
			stopper.mesh.top_radius=.012
			stopper.mesh.bottom_radius=.009
			stopper.mesh.height=.028
			stopper.material_override=fabric("b87739")
			service.add_child(stopper)
		stopper.show()
	if tossed:
		var age=moment-opened_at
		var land=Vector3(CUP.x+.151,1.149,CUP.z+.123)
		var flight=clampf(age/.41,0.,1.)
		var post=clampf((age-.41)/.17,0.,1.)
		stopper.position=launch.lerp(land,flight)+Vector3.UP*(.79*flight*(1.-flight)+.14*post*(1.-post))
		stopper.position.x+=.048*post
		stopper.rotation=Vector3(flight*TAU,.8*flight,flight*4.71+post*PI)
	if flow and not wet:
		wet=true
		preload("res://Han/stropi.gd").burst(china,tint,false,true)
	if not spilled and take>.26 and h.alcohol_level()>.75:
		spilled=true
		preload("res://Han/stropi.gd").burst(china,tint,true)
		preload("res://Han/roua.gd").trace(h,Vector3(CUP.x-.083,1.138,CUP.z+.047),.041,"PataBar")
	meniscus.wave(moment,bottle.rotation.z,sin(angle*PI)*.5)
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
		var original_mat=china.get_active_material(i)
		if original_mat is ShaderMaterial:
			liquid=original_mat.duplicate()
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
	detailed=h.lighting.quality>=2 and h.motion==0
	serving.start(self)
	spilled=false
	if meniscus:
		meniscus.queue_free()
		meniscus=null
	if stopper:stopper.hide()
	for tube in jet:
		tube.scale.x=1.
		tube.scale.z=1.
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
		if detailed:
			var thickness=1.-.39*t+.097*sin(moment*26.-t*9.)
			obj.scale.x=thickness*serving.radius
			obj.scale.z=thickness*serving.radius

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
		if id>=23:
			bottle.mesh=preload("res://Han/sticle_rare.gd").build(id,true)
		else:
			bottle.mesh=h.bottle_at(id).mesh
		tint=Color(h.BREWS[id]).lightened(.28)
		if detailed:
			tossed=false
			wet=false
			if meniscus:
				meniscus.hide()
				meniscus.queue_free()
			meniscus=preload("res://Han/menisc.gd").new()
			meniscus.attach(bottle,id,tint)
		stream_mat.albedo_color=tint
		stream_mat.emission=tint*.58
		lamp.light_color=tint
		h.cue("Sticle/%02d"%id,-4. if total==1 else -7.)
	var frac=fmod(phase,1.)
	var angle_weight=smoothstep(.0,.215,frac)*(1.-smoothstep(.76,1.,frac))
	var lift=smoothstep(.06,.365,moment)*(1.-smoothstep(1.29,1.59,moment))
	var side=1.
	var mouth=CUP+Vector3(side*lerpf(.212,.026,angle_weight),.2+.013*sin(9.*moment),-.042)
	if detailed:
		var pose=serving.tip(self,selection[idx],frac)
		mouth=pose[0]
		angle_weight=pose[1]
		serving.count(self)
	var spout=bottle.mesh.get_aabb().end.y
	# Keep the uncorked decanter at hand scale, with its lip at the jet origin.
	var bottle_scale=(.176 if selection[idx]>=23 else .207)/maxf(.1,spout)
	bottle.visible=moment<1.6
	if not detailed:bottle.rotation=Vector3(0,0,side*angle_weight*1.946)
	bottle.scale=Vector3.ONE*bottle_scale*(.66+.34*lift)
	var rest=CUP+Vector3(side*.22,-.037,-.086)
	bottle.position=rest.lerp(mouth-bottle.basis.y*spout,lift)
	grasp(lift)
	var tip=bottle.position+bottle.basis.y*spout
	stream_between(tip,CUP+Vector3.UP*.031,angle_weight>.78 and lift>.74)
	lamp.light_energy=.24*angle_weight
	liquid.set_shader_parameter("liquid",tint if detailed else Color("3c9959"))
	liquid.set_shader_parameter("wave",.43+angle_weight)
	liquid.set_shader_parameter("level",smoothstep(.25,1.39,moment))
	var lip=h.cam.to_global(Vector3(.024,-.041,-.155))
	china.position=CUP.lerp(lip,take)+Vector3.UP*(.023*sin(PI*take))
	china.rotation=h.cam.rotation*take+Vector3(-.571,0,.127)*smoothstep(1.816,2.048,moment)
	china.visible=moment<2.095
	if detailed:service_effects(tip,angle_weight,angle_weight>.78 and lift>.74,take)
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
	if h.can_play_endings() and h.Route.collected(h.data,h.ORDER.size()):
		h.visit("Ancuta")
		return
	h.conversation("Ancuta")
	open()

func open():
	close_sample()
	h.sync_capacity()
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

# Intentionally separate from the five campaign days on the left page.
const SPARRING_ORDER=[2,1,0,6,3,5,4,7]
const SPARRING_KEYS=[KEY_Q,KEY_W,KEY_E,KEY_R,KEY_A,KEY_S,KEY_D,KEY_F]
const SPARRING_NAMES=["Matei","Robi","Nicu","Cipri","Bora","Petruț","Purcar","Mocan"]
enum TestPage { DAYS, LAB, ENDINGS }
var test_page=TestPage.DAYS
const ENDING_LABELS=[
	"1   ·   Biletul de 100 lei",
	"2   ·   Provoacă-l pe Purcar",
	"3   ·   Cheia de la etaj",
	"4   ·   Petruț în cramă",
	"5   ·   Filmul I",
	"6   ·   Filmul II"
]

func test_menu():
	if h.mode not in ["vis","vise"]:
		origin=h.mode
		test_page=TestPage.ENDINGS if h.testing_endings() else TestPage.DAYS
	h.hud.get_node("Bani").hide()
	clear_hud()
	preview=true
	h.mode="vise"
	moment=0.

func switch_page(page=TestPage.LAB):
	test_page=TestPage.DAYS if test_page==page else page
	choices.clear()
	h.cue("carte",-8.)
	queue_redraw()

func try_evolutions():
	if h.mode!="vise" or not preview:return
	hide()
	choices.clear()
	h.cue("carte",-8.)
	# Don't replace h.data or touch an existing day, dream or ending preview.
	var ids=range(h.R.TITLES.size())
	var demo={"coins":184,"level":h.Book.EVOLUTION_LEVEL,"unlocked":ids,"played":ids,"card_levels":{},"paths":{}}
	for id in ids:demo.card_levels[id]=3
	h.show_evolutions(6,demo)

func try_opponent(id):
	if h.mode!="vise" or id not in SPARRING_ORDER:return
	hide()
	choices.clear()
	preview=false
	h.preview_duel(id,origin=="menu")

func try_day(index):
	hide()
	choices.clear()
	preview=false
	h.preview_day(index,origin=="menu")

func try_ending(index):
	if h.mode!="vise" or test_page!=TestPage.ENDINGS or index not in h.EndingPoint.values():return
	hide()
	choices.clear()
	preview=false
	h.preview_ending(index,origin=="menu")

func end_test():
	hide()
	choices.clear()
	preview=false
	h.leave_test()

func back():
	close_sample()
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
	if id<0 or id>=h.DRINKS.size() or (id>=21 and id not in h.data.unlocked):return
	if id in selection:selection.erase(id)
	elif selection.size()<3:selection.append(id)
	else:
		warning=1.3
		notice="Scoate o sticlă înainte să alegi alta."
		return
	close_sample()
	if id in selection:
		show_sample(true)
		if not sample_bottle:h.cue("Sticle/%02d"%id,-10.)
	else:h.cue("Dop",-11.,1.+.12*selection.size())
	queue_redraw()

func change(n):
	close_sample()
	section=posmod(section+n,4)
	queue_redraw()
	h.cue("carte",-9.,1.1)

func cost():
	var price=0
	for k in selection:price+=1+floori(h.potency(k)/7.)
	return price

func units():
	var v=0
	for k in selection:v+=h.potency(k)
	return v

func dose_share(id,_total):
	return h.potency(id)

func artesia():
	if h.mode!="bar" or h.details.drinking or h.data.alcohol+h.data.shot_heat<=0:return
	close_sample()
	var shelf=section
	choices.clear()
	hide()
	await h.details.consume("Apa")
	open()
	section=shelf

func effect_book():
	# A second leaf shares the same pour calculation as the bartender.
	var sheet=Rect2(94,38,478,639)
	box(sheet,Color("713a23"),Color("c68c52"))
	draw_texture_rect_region(STOCK,sheet.grow(-5.),Rect2(299,211,468,513))
	var outline=sheet.grow(-15.)
	draw_rect(outline,Color("884829a5"),false,1.3,true)
	for j in [-1,1]:
		var x=333.+j*181.
		draw_line(Vector2(x,89),Vector2(x-43*j,89),HONEY,1.3,true)
		draw_circle(Vector2(x+6*j,89),3.,HONEY)
	line("Efectele tale",208,98,250,27,HONEY)
	var future=h.data.aromas.duplicate()
	var total=0.
	for id in selection:total+=h.potency(id)
	for id in selection:
		var k=h.GLASS_STYLE[id]
		future[k]=minf(100.,future[k]+h.glass_gain(id,dose_share(id,total)))
	var hover=-1
	var mouse=get_local_mouse_position()
	for j in (8 if section==3 else (9 if section==2 else 7)):
		if Rect2(624,156+j*(38 if section>=2 else 49),526,34 if section>=2 else 43).has_point(mouse):
			hover=h.GLASS_STYLE[j+(23 if section==3 else section*7)]
	var face=h.velvet.serif
	for k in h.EFFECTS.size():
		var y=143.+k*34.
		var level=h.data.aromas[k]
		var will_rise=future[k]>level+.0001
		var ink=HONEY if k==hover or will_rise else CREAM
		var title=tr(h.EFFECTS[k])
		if k==hover:draw_rect(Rect2(119,y-21,428,30),Color("bc63232a"))
		draw_string(face,Vector2(133,y),title,HORIZONTAL_ALIGNMENT_LEFT,174,16,ink)
		var a=Vector2(305,y-6)
		var b=a+Vector2(136,0)
		draw_line(a,b,Color("99684657"),5.,true)
		if will_rise:draw_line(a,a.lerp(b,future[k]*.01),Color("d69428"),6.,true)
		if level>0.:draw_line(a,a.lerp(b,level*.01),HONEY,5.,true)
		draw_circle(a.lerp(b,level*.01),4.,ink)
		var value="%d%%"%roundi(level)
		if will_rise:value="%d → %d%%"%[roundi(level),roundi(future[k])]
		draw_string(face,Vector2(448,y),value,HORIZONTAL_ALIGNMENT_RIGHT,85,14 if will_rise else 16,ink)
	draw_line(Vector2(134,538),Vector2(532,538),Color("85472488"),1.,true)
	line("Apa reduce toate efectele.   ·   Limpezime %d%%"%h.clarity_bonus(),125,558,416,16,HONEY)
	var hint="Capacitate   ·   Tablourile din camerele 1 și 5"
	if not h.data.paintings.get("Floarea",false):hint="Limpezime   ·   Tabloul din cramă"
	elif not h.data.paintings.get("Vaza",false):hint="Limpezime   ·   Vaza din camera 6"
	line(hint,125,578,416,15,CREAM)
	button(Rect2(143,588,190 if selection else 380,54),"Artesia   ·   −8   ·   A",artesia,false,h.data.alcohol+h.data.shot_heat<=0)
	if selection:button(Rect2(342,588,181,54),h.binds.local("Inspectează  ·  I","Inspect  ·  I"),show_sample)

func serve():
	if h.mode!="bar" or selection.is_empty() or cost()>h.data.coins:return
	close_sample()
	h.mode="servire"
	choices.clear()
	moment=0.
	served=0
	paid=cost()
	h.spend(paid)
	h.money_before=h.data.coins
	added=units()
	h.data.special_run=h.data.special_run or selection.any(func(id):return id not in h.NEW.unlocked)
	h.sync_capacity()
	dose=mini(h.data.night_cap-1,h.data.alcohol+added)
	dream_id=destination()
	# The payment and drink are committed together when the cup reaches the player.
	if h.lighting.quality<2 or h.motion!=0:h.cue("Jetoane",-5.)
	pour_at_counter()

func destination():
	return 2 if chance.randf()<LAB_CHANCE else -1

func preview_fence():
	clear_hud()
	hide()
	h.sprint.rehearse()

func play_dream(id):
	if world or id not in [2,3,4,FOREST,RIVER]:return
	service.hide()
	if not preview:h.reset_host()
	clear_hud()
	dream_id=id
	h.mode="vis"
	moment=0.
	h.velvet.release_room()
	inn_disabled=h.get_viewport().disable_3d
	h.get_viewport().disable_3d=true
	screen=SubViewport.new()
	screen.size=Vector2i(1280,720)
	screen.own_world_3d=true
	screen.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(screen)
	screen.audio_listener_enable_3d=id==FOREST
	if id==FOREST:world=Woods.new()
	elif id==RIVER:world=Regatta.new()
	else:world=Lab.new()
	screen.add_child(world)
	world.start(id,h)
	if id==FOREST:
		# The forest covers the inn canvas. Filter its own image before drawing the HUD.
		forest_lens=ColorRect.new()
		forest_lens.name="Ameteala"
		forest_lens.material=h.film
		forest_lens.size=screen.size
		forest_lens.mouse_filter=MOUSE_FILTER_IGNORE
		screen.add_child(forest_lens)
		h.hud.get_node("Film").hide()
	update_screen()
	if id==2 and not h.mute and not h.skip_sound:
		hum.stream=preload("res://Sunete/Neon.ogg")
		hum.volume_db=2.
		hum.play()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if id==RIVER else Input.MOUSE_MODE_CAPTURED
	h.cue("Taina",-4.,.68)

func update_screen():
	# Arcade and runner paint the whole screen. A paused room reuses its last frame.
	if forest_lens:forest_lens.visible=h.rolls>.001
	var sleeping=world.state in ["arcade","out"] or world.paused
	var update=SubViewport.UPDATE_DISABLED if sleeping else SubViewport.UPDATE_ALWAYS
	if screen.render_target_update_mode!=update:screen.render_target_update_mode=update

func _exit_tree():
	if world and is_instance_valid(h) and h.is_inside_tree():h.get_viewport().disable_3d=inn_disabled

# Record the finish immediately, even if the player closes the game on the result.
func finish_regatta():
	if preview or dream_id!=RIVER or not world or not world.completed:return
	if not h.in_campaign():return
	# As in the forest, return the borrowed key so the player can visit the
	# cell now and still take Ian's route later. Never grant his bottle.
	if not h.data.caiac or h.locked_inside():
		h.data.caiac=true
		if h.locked_inside():
			h.data.vow=0
			h.data.bronze=true
			h.sync_oath()
		h.sync_prison()
		h.commit()

func wake():
	if not world:return
	var fought=world.fight_over()
	var forest=dream_id==FOREST
	var rescued=forest and world.won
	var river=dream_id==RIVER
	var completed=river and world.completed
	var fee=world.loss_cost()
	hum.stop()
	if forest_lens:
		h.hud.get_node("Film").show()
		forest_lens=null
	h.get_viewport().disable_3d=inn_disabled
	screen.queue_free()
	world=null
	screen=null
	h.cue("LaMasa",-4.,1.24)
	eye=1.06
	if preview and (not fought or forest or river):
		test_menu()
		return
	if river:
		if completed and not h.freed():h.travel_to(Vector3(-11.12,3.6,-.69),PI/2-.067,-.04)
		elif h.locked_inside():h.back_in_room()
		else:h.travel_to(Vector3(0,0,7.02),PI,-.08)
		if completed:
			h.say(h.binds.local("Mocan · Camera 8     ◆     Petruț · "+("Crama" if h.freed() else "Temnița de la etaj"),"Mocan · Room 8     ◆     Petruț · "+("Cellar" if h.freed() else "Upstairs cell")),6.)
		return
	if forest:
		var from_gate=h.forest_detour()
		if rescued:
			# Recover the bronze key. The optional shortcut must not grant Ian's bottle.
			h.data.mocan=true
			if 22 not in h.data.unlocked:
				h.data.unlocked.append(22)
				h.data.drink=22
			if not from_gate or h.data.vow==8:h.data.vow=0
			if not from_gate:h.data.bronze=true
			h.sync_oath()
			h.commit()
			h.travel_to(Vector3(4.14,0,-3.22),2.78,-.083)
			h.say("Mocan te așteaptă în camera 8." if from_gate else "Ai cheia, Someș Votka și cartea Curentul Someșului. Mocan te așteaptă în camera 8.",6.)
		elif from_gate:
			h.travel_to(Vector3(0,0,7.02),PI,-.08)
			h.say("Te-ai întors la poartă. Mai poți încerca.",4.)
		else:
			h.back_in_room()
			h.say("Te-ai trezit lângă geam. Mai poți încerca.",4.)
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
	var message="Matei a câștigat   ·   −%d lei"%fee if fee else "Te-ai trezit la bar."
	h.say(message,3.1)

func handle(e):
	var key=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed
	if h.mode=="bar":
		if sample_bottle and (e.is_action_pressed("ui_cancel") or (key and e.physical_keycode==KEY_I)):
			close_sample()
			return
		if sample_bottle and h.exhibit.handle(e):
			automatic=false
			return
		if key and e.physical_keycode==KEY_I:
			show_sample()
			return
	if e.is_action_pressed("ui_cancel"):
		if world and world.fight_over():return
		if world and preview and (dream_id!=RIVER or world.state in ["stand","result"]):wake()
		elif h.mode in ["bar","vise"]:back()
		elif world:world.pause()
		return
	if h.mode=="vis":
		if world:world.handle(e)
		return
	if h.mode=="servire":
		if e is InputEventMouseMotion:
			gaze-=e.screen_relative*.0014*h.sensitivity
			gaze=gaze.clamp(Vector2(-.34,-.23),Vector2(.34,.24))
		return
	if h.mode=="bar" and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		close_sample()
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
		if k in SPARRING_KEYS:try_opponent(SPARRING_ORDER[SPARRING_KEYS.find(k)])
		elif k==KEY_TAB:switch_page()
		elif k==KEY_T:try_evolutions()
		elif k==KEY_G:switch_page(TestPage.ENDINGS)
		elif k==KEY_F7:back()
		elif test_page==TestPage.ENDINGS:
			if k>=KEY_1 and k<=KEY_6:try_ending(k-KEY_1)
		elif k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
			if test_page==TestPage.DAYS:try_day(k-KEY_1)
			elif k==KEY_4:preview_fence()
			elif k==KEY_5:play_dream(RIVER)
			elif k<=KEY_3:play_dream(2+k-KEY_1)
		return
	if k>=KEY_1 and k<=KEY_7:pick((23 if section==3 else section*7)+k-KEY_1)
	elif k==KEY_8 and section>=2:pick(21 if section==2 else 30)
	elif k==KEY_9 and section==2:pick(22)
	elif k==KEY_A:artesia()
	elif k in [KEY_ENTER,KEY_KP_ENTER]:serve()
	elif k in [KEY_LEFT,KEY_RIGHT]:change(1 if k==KEY_RIGHT else -1)

func _process(dt):
	if sample_bottle:frame_sample(dt)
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
			# A mixed order fills one cup, regardless of ingredient count.
			if h.in_campaign():h.data.totals.cups+=1
			var total=0.
			for id in selection:total+=h.potency(id)
			for id in selection:
				h.remember_glass(id,dose_share(id,total))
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
		else:update_screen()
	queue_redraw()

func line(t,x,y,w,font=22,color=Color("ffedc5")):
	if not world and h.mode!="servire" and color==Color("ffedc5"):color=CREAM
	var face=h.velvet.serif
	t=tr(t)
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

func draw_opponents():
	# A loose paper on the facing page. Button hit boxes share the book transform.
	var paper=Rect2(954,92,432,456)
	var pos=get_local_mouse_position()-Vector2(-267,24)
	box(paper.grow(6),Color("3a1313b8"),Color("442120"))
	draw_texture_rect_region(STOCK,paper,Rect2(289,209,452,517))
	draw_rect(paper.grow(-6),Color("99542c"),false,1.7)
	draw_rect(paper.grow(-10),Color("ba834a"),false,1.)
	line("Duel liber",paper.position.x,143,paper.size.x,32)
	line("Alege adversarul   ·   Fără miză",paper.position.x,171,paper.size.x,16,HONEY)
	for side in [-1,1]:
		var x=paper.get_center().x+side*133
		draw_line(Vector2(x-side*30,134),Vector2(x+side*28,134),HONEY,1.4)
		draw_circle(Vector2(x+side*32,134),3.,HONEY)
	for i in SPARRING_ORDER.size():
		var id=SPARRING_ORDER[i]
		var at=Vector2(976+197*(i%2),190+77*floori(i/2.0))
		var rect=Rect2(at,Vector2(190,71))
		var hot=rect.has_point(pos)
		var ink=Color("fff1d2") if hot else CREAM
		box(rect,RED if hot else Color("fff3d884"),Color("a26238"))
		var portrait=h.cast_art[id].get_frame_texture("asteptare",0)
		var scale_factor=minf(66./portrait.get_width(),65./portrait.get_height())
		var dim=portrait.get_size()*scale_factor
		draw_texture_rect(portrait,Rect2(at+Vector2(36.-dim.x*.5,68.-dim.y),dim),false)
		line(SPARRING_NAMES[i],at.x+68,at.y+32,114,20,ink)
		line("·  "+OS.get_keycode_string(SPARRING_KEYS[i])+"  ·",at.x+68,at.y+54,114,15,ink if hot else HONEY)
		choices.append([Rect2(at+Vector2(-267,24),rect.size),try_opponent.bind(id)])
	button(Rect2(976,498,387,38),"Testează evoluțiile   ·   T",try_evolutions,true)

func _draw():
	choices.clear()
	if world:
		if world.state not in ["arcade","out"] or world.paused:
			draw_texture_rect(screen.get_texture(),Rect2(Vector2.ZERO,size),false)
		world.overlay(self)
	elif h.mode=="vise":
		draw_texture_rect(STOCK,Rect2(Vector2.ZERO,size),false)
		
		draw_set_transform(Vector2(-267,24))
		draw_opponents()
		line(["Alege ziua","Visele din han","Finaluri"][test_page],0,145,size.x,32)
		line("Probă liberă   ·   Partida ta rămâne neatinsă",0,174,size.x,16,HONEY)
		if test_page==TestPage.ENDINGS:
			for i in 4:
				button(Rect2(464,187+51*i,352,47),ENDING_LABELS[i],try_ending.bind(i))
			line("Vezi direct finalul",464,411,352,17,HONEY)
			for i in 2:
				button(Rect2(464+180*i,418,172,43),ENDING_LABELS[4+i],try_ending.bind(4+i),true)
		elif test_page==TestPage.LAB:
			for i in 5:
				button(Rect2(450,186+55*i,380,49),["1   ·   Sala C1 și duelul","2   ·   Purcar contra lui Matei","3   ·   Cursa lui Purcar","4   ·   Ian și gardul rupt","5   ·   Someș Kayak Racing"][i],preview_fence if i==3 else play_dream.bind(2+i),i==0)
		else:
			for day in h.ORDER.size():
				var slot=h.ORDER[day]
				var y=187+55*day
				var title=["Matei","Robi","Nicu","Cipri","Bora"][day]
				button(Rect2(464,y,352,51),"Ziua %d    ·    %s"%[day+1,title],try_day.bind(day),h.test_day==day)
				draw_texture_rect(h.cast_art[slot].get_frame_texture("asteptare",0),Rect2(474,y+2,49,48),false)
		button(Rect2(464,470,194,43),"Zilele din han  ·  Tab" if test_page==TestPage.LAB else "C1 și pădurea  ·  Tab",switch_page)
		button(Rect2(665,470,151,43),"Zilele  ·  G" if test_page==TestPage.ENDINGS else "Finaluri  ·  G",switch_page.bind(TestPage.ENDINGS),test_page!=TestPage.ENDINGS)
		if h.test_day>=0 or h.dizzy_test:
			button(Rect2(464,522,201,40),"Încheie proba",end_test,true)
			button(Rect2(671,522,145,40),"Înapoi",back)
		else:button(Rect2(494,522,292,40),"Înapoi    ·    Esc",back)
	elif h.mode=="bar":
		if looking:return
		if sample_bottle:
			button(Rect2(199,584,261,40),h.binds.local("Efectele tale   ·   I","Your effects   ·   I"),close_sample)
		else:effect_book()
		box(Rect2(603,38,571,639),Color("713a23"),Color("c68c52"))
		draw_texture_rect_region(STOCK,Rect2(608,43,561,629),Rect2(299,211,468,513))
		line("%d lei   ·   %d/%d   ·   Amețeală %d%%"%[h.data.coins,h.data.alcohol,h.data.night_cap,roundi(100.*h.alcohol_level())],620,86,533,22,HONEY)
		button(Rect2(624,103,54,38),"‹",change.bind(-1))
		button(Rect2(1096,103,54,38),"›",change.bind(1))
		line("Amestecă până la 3    ·    %d / 4"%(section+1),686,128,403,20)
		var last=section>=2
		for j in (8 if section==3 else (9 if last else 7)):
			var id=j+(23 if section==3 else section*7)
			var price=1+floori(h.potency(id)/7.)
			var txt=("%d    "%(j+1))+h.DRINKS[id]+"    ·    +%d   ·   "%h.potency(id)+("1 leu" if price==1 else "%d lei"%price)
			var locked=id>=21 and id not in h.data.unlocked
			if locked and id>=23:txt="%d   %s   ·   %s"%[j+1,h.DRINKS[id],h.L.FAMILIES[id-23]]
			elif locked:txt="9    Someș Votka    ·    Treci Someșul" if id==22 else "8    mestervadász    ·    Bate-l pe Cipri"
			button(Rect2(624,156+j*(38 if last else 49),526,34 if last else 43),txt,pick.bind(id),id in selection,locked)
		var mix=[]
		for id in selection:mix.append(h.DRINKS[id])
		var text="Selectează sticlele de pe rafturi." if not mix else " + ".join(mix)
		line(notice if warning>0 else text,623,530,530,19,HONEY)
		line(h.binds.local("Tăriile se adună    ·    15% șanse de blackout în C1","Full strength mix    ·    15% chance of a C1 blackout"),625,562,524,16)
		var order="Toarnă   +%d    ·    "%units()+("1 leu" if cost()==1 else "%d lei"%cost())
		button(Rect2(624,588,317,54),order if cost()<=h.data.coins else "Nu ai destui lei",serve,true,not selection or cost()>h.data.coins)
		button(Rect2(950,588,200,54),"Înapoi   ·   Esc",back)
	elif h.mode=="servire":
		if detailed and moment>.18 and moment<1.46:
			box(Rect2(535,611,210,47),Color("301c18cf"),Color("efc99b73"))
			line("%d / %d lei"%[mini(serving.counted,paid),paid],535,642,210,20)
		if moment>2.12:
			box(Rect2(506,611,268,47),Color("301c18cf"),Color("efc99b73"))
			line("−%d lei    ·    %d/%d"%[paid,dose,h.data.night_cap],506,642,268,20)
		if dream_id==2:draw_rect(Rect2(0,0,1280,720),Color(0,0,0,smoothstep(2.07,2.54,moment)))
	draw_set_transform(Vector2.ZERO)
	if eye>0.:
		var b=360*(smoothstep(.59,1.06,eye)+.66*sin(PI*clampf((.54-eye)/.38,0.,1.)))
		draw_rect(Rect2(0,0,1280,b),Color.BLACK)
		draw_rect(Rect2(0,720-b,1280,b),Color.BLACK)
