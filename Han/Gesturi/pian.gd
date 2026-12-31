extends RefCounted

# A physical key maps to a hammer. Mouse picking intersects the two tiers
# of the keyboard in instrument space, so it also works during the dolly.
const KEYS=[KEY_A,KEY_W,KEY_S,KEY_E,KEY_D,KEY_F,KEY_T,KEY_G,KEY_Y,KEY_H,KEY_U,KEY_J,KEY_K]
const SHARPS=[1,3,6,8,10]
const POS=Vector3(-1.153,0,6.14)
var h
var root
var keys=[]
var held={}
var voices=[]
var octave=0
var cursor=-1
var light
var view
var sample
var current=0
var pedal=false

func setup(game,wood):
	h=game
	root=wood.group(h,POS,PI/2.)
	root.name="Pian"
	h.TARGETS.Pian=[root.to_global(Vector3(0,.98,.46)),2.42,""]
	h.lane(-.77,6.14,.86,1.93,0,1.48)
	wood.block(root,Vector3(0,.76,.211),Vector3(1.81,1.42,.402),wood.walnut)
	for y in [.083,.21,.913,1.46]:
		wood.block(root,Vector3(0,y,.229),Vector3(1.892,.062,.467),wood.timber)
		wood.block(root,Vector3(0,y+.016,.465),Vector3(1.894,.007,.012),wood.brass)
	for i in [-1,0,1]:
		var x=.565*i
		wood.block(root,Vector3(x,1.189,.416),Vector3(.516,.43,.028),wood.timber)
		wood.block(root,Vector3(x,1.189,.432),Vector3(.454,.363,.012),wood.teal)
		for y in [1.035,1.342]:
			wood.block(root,Vector3(x,y,.442),Vector3(.415,.005,.006),wood.brass)
		wood.block(root,Vector3(.09*i,.073,.505),Vector3(.054,.028,.162),wood.brass).rotation.x=.15
		if i==0:
			wood.lettering(root,Vector3(0,1.18,.447),"P Ă L M U Ț A",.061)
			for y in [1.093,1.28]:wood.diamond(root,Vector3(0,y,.448),.038,wood.brass)
		else:
			wood.diamond(root,Vector3(x,1.19,.452),.194,wood.brass)
			wood.diamond(root,Vector3(x,1.19,.461),.174,wood.walnut)
			wood.diamond(root,Vector3(x,1.19,.472),.081,wood.felt)
			wood.diamond(root,Vector3(x,1.19,.478),.041,wood.cream)
	for sign_x in [-1,1]:
		var x=.836*sign_x
		wood.block(root,Vector3(x,.429,.628),Vector3(.089,.764,.101),wood.walnut)
		for y in [.09,.592,.687]:
			wood.block(root,Vector3(x,y,.628),Vector3(.118,.027,.121),wood.brass)
		wood.block(root,Vector3(x,.816,.566),Vector3(.125,.164,.312),wood.timber)
	wood.block(root,Vector3(0,.73,.573),Vector3(1.787,.068,.361),wood.walnut)
	wood.block(root,Vector3(0,.751,.754),Vector3(1.786,.007,.008),wood.brass)
	wood.block(root,Vector3(0,.805,.436),Vector3(1.56,.098,.035),wood.felt)
	var white=0
	for i in 25:
		var sharp=(i%12) in SHARPS
		var x=(white-7.5+(.0 if sharp else .5))*.102
		var base=wood.group(root,Vector3(x,.795,.45))
		var key=wood.block(base,Vector3(0,.045 if sharp else .0,.078 if sharp else .14),Vector3(.057,.066,.161) if sharp else Vector3(.099,.052,.28),wood.ink if sharp else wood.ivory)
		var mark=wood.lettering(base,Vector3(0,.081 if sharp else .029,.113 if sharp else .224),"",.038,Color("ffd785") if sharp else Color("4c1b13"))
		mark.rotation.x=-PI/2.
		keys.append([base,key,mark,key.material_override,sharp])
		if not sharp:white+=1
	light=wood.lamp(root,Vector3(0,1.57,.988),"ffc68d",1.14,2.4)
	for i in 12:
		var voice=AudioStreamPlayer.new()
		root.add_child(voice)
		voice.bus="EfecteHan"
		voices.append(voice)
	root.visible=false

# One damped string with a short hammer transient. Pitch, velocity and
# release are controlled by input. No backing track or sequence.
func string_sample():
	var pcm=PackedByteArray()
	var rate=32000
	pcm.resize(2*rate*3)
	var rng=RandomNumberGenerator.new()
	rng.seed=341
	for i in rate*3:
		var t=float(i)/rate
		var p=t*TAU*261.625565
		var y=.44*sin(p)+.25*sin(p*1.0018)
		y+=exp(-1.62*t)*(.32*sin(2.0007*p)+.184*sin(3.003*p)+.073*sin(4.01*p))
		y+=exp(-12.*t)*(.088*sin(6.018*p)+.058*sin(9.08*p))
		y+=.08*rng.randf_range(-1.,1.)*exp(-115.*t)
		y*=minf(1.,t*307.)*exp(-1.63*t)*minf(1.,(3.-t)*12.)
		pcm.encode_s16(i*2,roundi(y*20400))
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=pcm
	return stream

func enter():
	if sample==null:sample=string_sample()
	h.mode="pian"
	h.player.velocity=Vector3.ZERO
	h.prompt.hide()
	h.hud.get_node("Centru").hide()
	h.player_badge.hide()
	h.meter.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	h.camera_tween=h.look_at_point(root.to_global(Vector3(0,1.69,1.638)),root.to_global(Vector3(0,.929,.463)),47.,.01 if h.motion!=0 else .44)
	labels()

func labels():
	for i in keys.size():
		var j=i-octave
		keys[i][2].text=OS.get_keycode_string(KEYS[j]) if j>=0 and j<KEYS.size() else ""
	h.say(h.breeze.cat.social.local("A–K sau clic   ·   Tab  octavă   ·   Spațiu  pedală   ·   Esc  pleci","A–K or click   ·   Tab  octave   ·   Space  sustain   ·   Esc  exit"),3600.)

func release(k):
	if not held.has(k):return
	var entry=held[k]
	held.erase(k)
	keys[entry[0]][1].material_override=keys[entry[0]][3]
	if not pedal:soften(entry[1])

func soften(voice):
	if voice.playing:
		var tw=h.create_tween()
		voice.set_meta("tail",tw)
		tw.tween_property(voice,"volume_db",-65.,.26)

func press(k,n):
	if n<0 or held.has(k):return
	var voice=voices[current]
	current=(current+1)%voices.size()
	for old in held.keys():
		if held[old][1]==voice or held[old][0]==n:release(old)
	var tail=voice.get_meta("tail",null) if voice.has_meta("tail") else null
	if tail!=null and tail.is_valid():tail.kill()
	held[k]=[n,voice]
	keys[n][1].material_override=h.leisure.wood.cream
	if h.skip_sound or h.mute:return
	voice.stream=sample
	voice.pitch_scale=pow(2.,(n-7.)/12.)
	voice.volume_db=-7.
	voice.play()

func pick(pixel):
	var origin=root.to_local(h.cam.project_ray_origin(pixel))
	var dir=root.global_basis.inverse()*h.cam.project_ray_normal(pixel)
	if dir.y>=-.001:return -1
	for sharp in [true,false]:
		var hit=origin+dir*(((.873 if sharp else .821)-origin.y)/dir.y)
		if hit.z<.44 or hit.z>(.62 if sharp else .75):continue
		for i in keys.size():
			if keys[i][4]==sharp and absf(hit.x-keys[i][0].position.x)<(.032 if sharp else .051):return i
	return -1

func handle(e):
	if e is InputEventKey and not e.echo:
		var k=e.physical_keycode
		if k==KEY_ESCAPE and e.pressed:
			stop()
			h.travel_to(h.player.position,h.yaw,h.pitch)
		elif k==KEY_TAB and e.pressed:
			octave=12-octave
			labels()
		elif k==KEY_SPACE:
			pedal=e.pressed
			if not pedal:
				var active=held.values().map(func(pair):return pair[1])
				for v in voices:
					if v not in active:soften(v)
		elif k in KEYS:
			if e.pressed:press(k,octave+KEYS.find(k))
			else:release(k)
	elif (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT):
		var next=pick(e.position) if e is InputEventMouseMotion or e.pressed else -1
		if next!=cursor:
			release(-1)
			cursor=next
			press(-1,cursor)

func stop():
	pedal=false
	cursor=-1
	for k in held.keys():release(k)
	for v in voices:v.stop()
	for entry in keys:
		entry[2].text=""
		entry[0].rotation.x=0.
	h.say("")

func tick(dt):
	root.visible=h.cam.position.distance_squared_to(POS)<100.
	if h.mode!="pian":return
	for entry in keys:
		var down=entry[1].material_override!=entry[3]
		entry[0].rotation.x=move_toward(entry[0].rotation.x,.104 if down else .0,dt*1.64)
