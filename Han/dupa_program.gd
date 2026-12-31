extends Node3D
# Small activities remain independent of seating, rematches and saved progress.
const RUG=Vector3(-4.83,.023,-.54)
const WALK=[Vector3(-.92,0,-.52),Vector3(-1.37,0,-.92),Vector3(-3.17,0,-.75),RUG]
const YARD=[Vector3(.92,0,-.52),Vector3(1.48,0,.34),Vector3(1.41,0,2.4),Vector3(0,0,3.04),Vector3(0,0,5.83),Vector3(3.83,0,5.84)]
const CALL="Hol vannak a Colesele lányok?!"
var h
var a
var cleaner
var searcher
var vacuum
var player
var tube
var lead
var handle
var sleeve
var fist
var cuff
var port
var power
var cointray
var motor
var snore
var murmur
var andi
var noise=0.
var running=false
var dust_time=0.
var hunt_time=0.
var speaking=0.
var shout
var fabric
var snore_t=0.
var count=0
var roll=0.
var flee_time=0.
var last_day=-1
var last_room=Vector3.ZERO
var looking=0.
var coins=[]

func speaker(at,stream,volume,reach):
	var s=AudioStreamPlayer3D.new()
	at.add_child(s)
	s.bus="DinSala"
	s.stream=stream
	s.volume_db=volume
	s.unit_size=1.5
	s.max_distance=reach
	return s

var outfits={}
func dress(guest,p,moving):
	var body=outfits[guest]
	body.visible=guest.visible
	if not guest.visible:return
	var v=h.cam.global_position-p
	body.position=p
	body.rotation.y=atan2(v.x,v.z)
	var step=.32*sin(h.t*8.) if moving else .0
	body.get_meta("left").rotation.x=step
	body.get_meta("right").rotation.x=-step

func visitor(id):
	var p=AnimatedSprite3D.new()
	add_child(p)
	p.sprite_frames=h.cast_art[id]
	p.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	p.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	p.pixel_size=.00173
	p.animation_finished.connect(h.idle.bind(p))
	h.idle(p)
	p.hide()
	var lower=preload("res://Decor/PortHan.glb").instantiate()
	add_child(lower)
	lower.set_meta("left",lower.find_child("PasStang",true,false))
	lower.set_meta("right",lower.find_child("PasDrept",true,false))
	lower.hide()
	outfits[p]=lower
	return p

func setup(game):
	h=game
	a=h.aftermath
	h.add_child(self)
	cleaner=visitor(3)
	searcher=visitor(6)
	andi=h.get_node("Bolta/Andi")
	snore=speaker(andi,preload("res://Sunete/AndiSomn.wav"),-5.,8.)
	murmur=speaker(andi,preload("res://Sunete/Murmur-Taraf.wav"),-15.,5.)
	last_room=a.mocan.position
	shout=Label3D.new()
	searcher.add_child(shout)
	shout.text=CALL
	shout.position=Vector3(0,.68,0)
	shout.font_size=42
	shout.pixel_size=.00126
	shout.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	shout.modulate=Color("ffefb5")
	shout.outline_size=10
	shout.hide()
	h.TARGETS["Aspirator"]=[RUG+Vector3.UP,2.35,"Bora   ·   Vorbește"]
	h.TARGETS["Fan"]=[YARD[-1]+Vector3.UP,2.25,"Cipri   ·   Vorbește"]
	fabric=PlaneMesh.new()
	fabric.size=Vector2(1.57,1.98)
	var cloth=a.material("ffffff",.9)
	cloth.albedo_texture=preload("res://Decor/Hanul-lui-Purcar_05-Scoarta.png")
	fabric.material=cloth
	a.place(self,fabric,RUG+Vector3(0,-.012,.495))
	cointray=Node3D.new()
	add_child(cointray)
	cointray.position=Vector3(.644,1.071,-1.902)
	var penny=CylinderMesh.new()
	penny.top_radius=.024
	penny.bottom_radius=.024
	penny.height=.006
	penny.radial_segments=14
	var gold=a.material("edb752",.3)
	gold.metallic=.61
	penny.material=gold
	for i in 12:coins.append(a.place(cointray,penny,Vector3.ZERO))
	cointray.hide()

func attach_pipe():
	var mesh=ImmediateMesh.new()
	var instance=a.place(vacuum,mesh,Vector3.ZERO)
	instance.material_override=a.material("24202a",.54)
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

func load_cleaner():
	vacuum=preload("res://Decor/Aspirator.glb").instantiate()
	add_child(vacuum)
	vacuum.position=RUG
	player=vacuum.find_child("AnimationPlayer",true,false)
	for key in player.get_animation_list():
		if key!=&"RESET":
			player.get_animation(key).loop_mode=Animation.LOOP_LINEAR
			player.play(key)
			break
	port=vacuum.find_child("Racord",true,false)
	handle=vacuum.find_child("Furtun",true,false)
	power=vacuum.find_child("Cablu",true,false)
	var arm=CylinderMesh.new()
	arm.top_radius=.087
	arm.bottom_radius=.064
	arm.height=1.
	arm.radial_segments=12
	arm.material=a.material("571e17",.85)
	sleeve=a.place(vacuum,arm,Vector3.ZERO)
	var gold=CylinderMesh.new()
	gold.top_radius=.074
	gold.bottom_radius=.071
	gold.height=.034
	gold.radial_segments=12
	gold.material=a.material("bf843f",.57)
	cuff=a.place(vacuum,gold,Vector3.ZERO)
	var palm=SphereMesh.new()
	palm.radius=.067
	palm.height=.153
	palm.radial_segments=16
	palm.rings=8
	palm.material=a.material("432519",.71)
	fist=a.place(vacuum,palm,Vector3.ZERO)
	for i in 4:
		var finger=CapsuleMesh.new()
		finger.radius=.014
		finger.height=.083
		finger.radial_segments=10
		finger.rings=3
		finger.material=palm.material
		var knuckle=a.place(fist,finger,Vector3(.003,.04-i*.025,.055))
		knuckle.rotation.z=1.38
	tube=attach_pipe()
	lead=attach_pipe()
	motor=speaker(vacuum,preload("res://Sunete/Aspirat.wav").duplicate(),-21.,9.)
	motor.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	motor.stream.loop_end=roundi(motor.stream.get_length()*motor.stream.mix_rate)
	vacuum.hide()

func cord(mesh,points,r,n):
	mesh.clear_surfaces()
	var prev=Vector3.UP
	var last=[]
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in n+1:
		var ratio=float(j)/n
		var p=points[0].bezier_interpolate(points[1],points[2],points[3],ratio)
		var d=points[0].bezier_derivative(points[1],points[2],points[3],ratio).normalized()
		var right=prev.cross(d).normalized()
		prev=d.cross(right).normalized()
		var ring=[]
		for side in 8:
			var u=side*TAU/7.
			ring.append(prev*cos(u)+right*sin(u))
		if j>0:
			for k in 7:
				for offset in [0,1,2,2,1,3]:
					var current=offset%2
					var normal=(ring if current else last)[k+int(offset/2)]
					mesh.surface_set_normal(normal)
					mesh.surface_add_vertex((p if current else points[4])+normal*r)
		else:points.append(p)
		points[4]=p
		last=ring
	mesh.surface_end()

func chat(k):
	if k not in ["Aspirator","Fan"]:return false
	h.person=k
	h.conversation(k)
	if k=="Aspirator":
		h.gesture(cleaner,"vorba")
		h.panel("Bora",h.binds.local("Ce mai vrei, mă?","What now, man?"),[["Spor la treabă!",h.leave],["Despre omul din beci",h.petrut_tip]],"DUPĂ DUEL",h.table_fx.icon(3))
	else:
		h.gesture(searcher,"vorba")
		h.panel("Cipri",CALL,[["Te las să cauți",h.leave]],"GRAJD",h.table_fx.icon(6))
	return true

func path_at(path,t):
	for i in range(1,path.size()):
		var len=path[i-1].distance_to(path[i])
		if t<=len:return path[i-1].lerp(path[i],t/len)
		t-=len
	return path[-1]

func clean(dt,walking):
	if not vacuum:load_cleaner()
	var paused=h.mode=="dialog" and h.person=="Aspirator"
	cleaner.visible=walking or paused
	if walking:dust_time+=dt
	var p=path_at(WALK,1.6*dust_time)
	var ready=p.is_equal_approx(RUG)
	cleaner.position=p+Vector3(0,1.19+.025*sin(6.*dust_time),0)
	dress(cleaner,p,not ready)
	h.TARGETS.Aspirator[0]=cleaner.position
	vacuum.visible=ready and cleaner.visible
	var play_now=ready and walking
	var near=h.cam.global_position.distance_squared_to(p)<85.
	player.speed_scale=1. if play_now and near else 0.
	if play_now and near and not h.mute and not h.skip_sound:
		if not motor.playing:motor.play()
	elif motor.playing:motor.stop()
	if not vacuum.visible or not near:return
	var grip=vacuum.to_local(handle.global_position)
	var join=vacuum.to_local(port.global_position)
	var plug=vacuum.to_local(power.global_position)
	if play_now:
		cleaner.position.x+=grip.x*.5
		cleaner.rotation.z=.052*sin(dust_time*PI)
		var cat=h.breeze.cat
		if flee_time<=0 and not cat.rubbing and not cat.social.on_table and cat.position.distance_to(RUG)<2.78:
			cat.depart(RUG,true)
			flee_time=7.
		flee_time-=dt
	var elbow=vacuum.to_local(outfits[cleaner].to_global(Vector3(.255,1.024,.047)))
	var wrist=grip+Vector3(0,.026,.008)
	var axis=(elbow-wrist).normalized()
	sleeve.transform=Transform3D(Basis(Quaternion(Vector3.UP,axis)),(elbow+wrist)*.5)
	sleeve.scale.y=maxf(.01,elbow.distance_to(wrist))
	cuff.transform=Transform3D(Basis(Quaternion(Vector3.UP,axis)),wrist+axis*.073)
	fist.position=wrist
	if not play_now and running==play_now:return
	running=play_now
	cord(tube,[join,join+Vector3(.02,.13,.69),grip+Vector3(-.66,-.49,-.29),grip],.019,15)
	cord(lead,[plug,plug+Vector3(-.02,-.26,-.27),Vector3(-.51+.16*cos(dust_time),.019,-.64),Vector3(-.89,.008,-1.38)],.006,10)

func search_hay(dt,walking):
	searcher.visible=walking or (h.mode=="dialog" and h.person=="Fan")
	if not walking:return
	hunt_time+=dt
	var p=path_at(YARD,hunt_time*1.52)
	var in_stable=p.is_equal_approx(YARD[-1])
	if in_stable:
		var r=fposmod(hunt_time,17.)
		p.x=4.05+4.13*(smoothstep(.0,7.,r)-smoothstep(9.,16.,r))
		p.z+=.37*sin(hunt_time*1.23)
		searcher.flip_h=r>8.
	elif hunt_time>2.65 and hunt_time<4.7 and not h.doors.get("Intrare",false):
		# Off-screen passage. Never move a guest through a closed door.
		if h.player.position.distance_to(Vector3(0,0,3.58))<3. and h.cam.is_position_in_frustum(Vector3(0,1.,3.58)):
			hunt_time=2.65
		else:hunt_time=4.73
	var bend=smoothstep(.57,1.,sin(hunt_time*1.69)) if in_stable else 0.
	searcher.position=p+Vector3(0,1.19+.023*sin(hunt_time*7.)-.22*bend,0)
	searcher.rotation.z=.17*bend
	dress(searcher,p,not in_stable or bend<.16)
	h.TARGETS.Fan[0]=searcher.position
	speaking-=dt
	if in_stable and speaking<=0 and h.player.position.distance_to(p)<6.:
		h.gesture(searcher,"vorba")
		speaking=12.
	shout.visible=in_stable and speaking>9.

func snooze(dt,walking):
	var close=andi.global_position.distance_to(h.cam.global_position)
	if not walking or close>8:
		if snore.playing:snore.stop()
		if murmur.playing:murmur.stop()
		snore_t=0.
		return
	noise-=dt
	if close<2.8 and noise<=0. and (h.player.velocity.length()>3.1):
		disturb()
	var audio=not h.mute and not h.skip_sound
	if not audio:
		snore.stop()
		murmur.stop()
	snore_t-=dt
	if snore_t<=0:
		count+=1
		roll=-.067 if count%6<3 else .067
		snore_t=5.44 if count%3==0 else 4.12
		if audio:
			snore.pitch_scale=.96+.025*(count%3)
			snore.play()
	snore.volume_db=(-2. if count%3==1 else -6.)-(0. if h.doors.get("Baie",false) else 6.)
	var age=snore.get_playback_position() if snore.playing else 0.
	var breath=smoothstep(.23,1.59,age)*(1.-smoothstep(1.58,3.79,age))
	andi.scale.x=1.+.037*breath
	andi.scale.y=1.+.012*breath
	andi.position.y=-3.17+.009*breath
	andi.rotation.z=lerpf(andi.rotation.z,roll,1.-exp(-dt*3.))

func disturb():
	if noise>0:return
	noise=8.
	snore.stop()
	snore_t=2.3
	roll=-roll
	if not h.mute and not h.skip_sound:murmur.play()

func receipts(dt):
	cointray.visible="Purcar_invins" in h.data.keys and h.mode=="walk" and h.cam.global_position.distance_to(cointray.position)<5.
	if not cointray.visible:return
	looking+=dt
	var beat=fposmod(looking*2.35,22.)
	if beat>11.:beat=22.-beat
	for i in coins.size():
		var mix=smoothstep(i-.36,i+.5,beat)
		coins[i].position=Vector3(-.147+.29*mix,.003+.006*((11-i)*(1.-mix)+i*mix)+.062*sin(PI*mix),-.022)
		coins[i].rotation.z=.34*sin(PI*mix)

func _process(dt):
	var walking=h.mode=="walk" and not h.game_view and not h.cinematic and not h.data.lost
	if h.data.day!=last_day:
		dust_time=0.
		if h.data.day<=4 or last_day<4:hunt_time=0.
		last_day=h.data.day
	if h.data.day>=5 and not h.data.lost and not h.game_view and h.test_day<0:
		if h.seats[0]==3 and walking:h.actor.hide()
		clean(dt,walking)
	else:
		cleaner.hide()
		if vacuum:
			motor.stop()
			vacuum.hide()
	if h.data.day>=4 and not h.data.lost:search_hay(dt,walking)
	else:searcher.hide()
	if h.data.somes and (walking or h.person=="Mocan") and a.mocan.visible:
		a.mocan.position=last_room.lerp(Vector3(10.47,4.84,-13.18),.94+.06*sin(h.t*.7))
		a.mocan.flip_h=true
	else:
		a.mocan.position=last_room
		a.mocan.flip_h=false
	h.TARGETS.Mocan[0]=a.mocan.position+Vector3.UP*.15
	for p in outfits:
		if not p.visible:outfits[p].hide()
	snooze(dt,walking)
	receipts(dt)
