extends RefCounted

# Shots share the live scene. All inserts are disposable copies, never the NPCs
# or objects which own gameplay state.
const LEN=[9.,8.,10.,14.,10.,8.,8.,9.,9.,17.]
var fire_scene
var fired=false
var curtain=false
const LINES=[
 [[0,"Purcar","La prima rază, drumul nu se mai întoarce."],[3,"Tu","Mai aveam o carte."],[6,"Matei","Las-o jos. Să aibă și următorul de unde începe."]],
 [[0,"Petrut","Învârte cheia. Stai… uitasem ce zgomot face."],[2.8,"Purcar","Petruț? Mai știi cântecul ei?"],[5,"Petrut","Îl știu. Dă-mi un scaun lângă lăutari."]],
 [[0,"Purcar","Tu ții registrul acum. Eu mă duc s-o caut."],[3.3,"Tu","Și dacă întreabă cineva cât costă odaia?"],[6.7,"Purcar","Îi spui că pentru ea am păstrat-o mereu."]],
 [[0,"Purcar","N-ai apucat să joci și vrei să ne lași?"],[2.8,"Bora","Fac eu cinste. Toate sunt din sticla mea."],[6,"Matei","Ți-am zis să nu te întorci spre ușă!"],[9.4,"Petrut","Ha! Mi-au adus înlocuitor. Ai grijă la scaunul ăla."],[12,"Petrut","Când te trezești, nu uita ce-ai auzit."]],
 [[0,"Bora","Nu-ți lua încă haina. Mai e una."],[3,"Tu","Pe eticheta asta e casa mea."],[6.3,"Purcar","Și pe verso? Citește anul."]],
 [[0,"Petrut","Ce cauți cu găleata aia jos?"],[2.43,"Tu","De ce bate soarele ăla ca o inimă?"],[5.16,"Petrut","A trezit tot satul."]],
 [[0,"Purcar","Aia era pentru masa de mâine!"],[2.62,"Matei","Vezi că se mișcă umbra sobei?"],[5.39,"Tu","Unde a dispărut hanul?"]]]
var h
var index=-1
var age=0.
var line=-1
var stuff:Node3D
var figures=[]
var cut=false
var oldcam
var previous=[]
var environment
var weather_light
var done=false
var orchard
var montage
var old_fog
var focus
func begin(game,kind):
	h=game
	index=kind
	old_fog=h.fog.fog_density
	montage=preload("res://Han/File/montaj.gd").new()
	montage.setup(h,kind)
	oldcam=[h.cam.global_transform,h.cam.fov]
	stuff=Node3D.new()
	h.add_child(stuff)
	h.mode="film"
	h.dialog.hide()
	h.player_badge.hide()
	h.meter.hide()
	h.toast.hide()
	if h.camera_tween:h.camera_tween.kill()
	h.hud.get_node("Benzi").show()
	h.hud.get_node("Benzi/Pas").show()
	h.hud.get_node("Benzi/Sub").text=""
	h.fade.show()
	h.fade.color=Color(.023,.011,.016,1)
	h.fade.modulate.a=1
	focus=OmniLight3D.new()
	stuff.add_child(focus)
	focus.light_color=Color(1,.46,.17)
	focus.light_energy=1.3
	focus.omni_range=3.4
	for o in [h.host,h.actor,h.captive,h.get_node("Oaspeti/Ion"),h.get_node("Oaspeti/Vasile"),h.get_node("Oaspeti/Bora")]:
		previous.append([o,o.visible])
		o.hide()
	if kind==9:
		orchard=preload("res://Han/File/primavara.gd").new()
		stuff.add_child(orchard)
		orchard.setup(h)
		focus.hide()
	elif kind in [0,7,8]:
		h.night(true)
		environment=h.fog.duplicate()
		environment.fog_density=.024
		environment.fog_light_color=Color(.95,.52,.33)
		environment.fog_light_energy=1.1
		environment.ambient_light_energy=.55
		h.cam.environment=environment
		h.get_node("Exterior/Ploaie").position=Vector3(0,6.45,22)
		h.get_node("Exterior/Unde").emitting=false
		weather_light=h.get_node("Noapte").light_energy
		h.get_node("Noapte").light_energy=.96
		var card=Sprite3D.new()
		card.texture=load("res://Tarot/00-verso.png")
		card.pixel_size=.00031
		card.rotation=Vector3(-PI/2,.27,0)
		stuff.add_child(card)
		card.position=Vector3(h.road(22),.135,22)
		figures.append(card)
	elif kind==1:
		person(5,Vector3(-13.16,4.87,-.83))
	elif kind==2:
		person(4,Vector3(.1,1.43,-2.61))
		person(2,Vector3(0,1.21,.38)).hide()
		var key=h.room.get_node("Cheia").duplicate()
		stuff.add_child(key)
		key.show()
		figures.append(key)
	elif kind==4:
		person(3,Vector3(.0,1.214,-.575))
		for k in [6,12,17,20,7]:
			var bottle=MeshInstance3D.new()
			bottle.mesh=h.bottles[k].mesh
			stuff.add_child(bottle)
			figures.append(bottle)
	elif kind in [5,6]:
		var prop=h.fire_bucket.duplicate() if kind==5 else h.bottles[0].duplicate()
		stuff.add_child(prop)
		prop.show()
		figures.append(prop)
		fire_scene=preload("res://Han/incendiu.gd").new()
		stuff.add_child(fire_scene)
		fire_scene.prepare(h.room,kind==5)
	else:
		for i in [2,0,4,3,1]:person(i,Vector3.ZERO)
		var flask=MeshInstance3D.new()
		flask.mesh=h.bottles[6].mesh
		stuff.add_child(flask)
		figures.append(flask)
		for j in 3:
			var cup=MeshInstance3D.new()
			cup.mesh=h.tray[j].mesh
			stuff.add_child(cup)
			figures.append(cup)
		person(5,Vector3(-11.48,4.84,-.83)).hide()
		h.door("Zavor",false,true)
	tick(.001)

func person(id,where):
	var v=AnimatedSprite3D.new()
	v.sprite_frames=h.cast_art[id]
	v.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	v.pixel_size=.00176
	v.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	v.position=where
	stuff.add_child(v)
	v.play("asteptare")
	figures.append(v)
	return v

func frame(p,look,angle):
	h.cam.position=p
	h.cam.look_at(look)
	h.cam.fov=angle
	focus.position=p+Vector3(.16,.18,.04)

func tick(dt):
	if done:return
	age+=dt
	var s=age
	var u=s/LEN[index]
	if u>=1.:
		aftermath(s-LEN[index])
		return
	h.fade.modulate.a=maxf(1.-smoothstep(0,.52,s),smoothstep(.885,1.,u))
	if index==9:orchard.animate(s)
	else:montage.advance(s)
	var script_lines=[[0.,"Tu","Fiindcă n-am mai găsit ultima pagină, am deschis geamul."],[3.3,"Purcar","Simți? Nu mai miroase a fum."],[6.8,"Tu","Din livadă răspunde cineva. O dată. De două ori."],[10.12,"Matei","Uite-le! Și-au făcut cuib în clopot."],[13.2,"Tu","Pe ultima filă, unde îmi scrisesem numele, a înflorit un cireș."]] if index==9 else (h.Letter.DAWN[index-7] if index>=7 else LINES[index])
	for i in script_lines.size():
		var a=script_lines[i]
		if i<=line or s<a[0]:continue
		line=i
		h.hud.get_node("Benzi/Sub").text=a[1].replace("Petrut","Petruț")+"    ·    "+a[2]
		if a[1]!="Tu":
			h.voice(h.CAST_IDS.find(a[1]))
			for v in figures:
				if v is AnimatedSprite3D and v.sprite_frames==h.cast_art[h.CAST_IDS.find(a[1])]:
					v.play("ras" if a[1]=="Petrut" and index==3 else "vorba")
	match index:
		4:
			var focus_card=smoothstep(.15,6.85,s)
			for i in 5:
				var a=i*TAU/5+s*.84
				figures[i+1].position=Vector3(sin(a)*.37,.81+.078*sin(s*2.+i),.08+.234*cos(a))
				figures[i+1].rotation.y=s*.8
			frame(Vector3(.245*cos(s*.56),1.424,1.26-.47*focus_card),Vector3(0,1.317-.372*focus_card,0),43.-7.*focus_card)
			focus.light_color=Color.from_hsv(fposmod(s*.113,1.),.61,1.)
			focus.light_energy=2.
			if s>6.36 and not cut:
				h.sound("Descantec")
				cut=true
			h.film.set_shader_parameter("ameteala",.48*focus_card)
		5,6:fire_shot(s)
		0,7,8:
			var z=15.8+u*5.45+(.32*sin(s*1.35) if index==8 else 0.)
			var turn=smoothstep(3.,7.,s)
			frame(Vector3(h.road(z),1.46-.61*turn,z),Vector3(h.road(22),1.6-1.465*turn,33.-turn*11.),60.-turn*19.)
			var gust=smoothstep(4.88,6.51,s)
			figures[0].position.y=.127+.056*sin(s*4.)+.64*gust
			figures[0].position.z=22.+gust*.33
			figures[0].rotation.x=-PI*.5+gust*1.42
			figures[0].rotation.y=.27+gust*TAU
			figures[0].rotation.z=.04*sin(s*3)
		1:
			var p=smoothstep(1.05,5.47,s)
			figures[0].position.x=-13.16+2.012*p
			frame(Vector3(-10.4,5.03,-.83+1.41*p),figures[0].position+Vector3.UP*.112,39.+u*9.)
			if s>5. and not cut:
				cut=true
				h.sound("cheie")
				h.spark(figures[0].position)
		2:
			if s<5.4:
				frame(Vector3(.23,1.52,-.72),Vector3(0,1.43,-2.2),42.-1.84*s)
				figures[2].position=Vector3(-.25,1.28+.131*sin(s*1.6),-1.948+.587*smoothstep(.22,5.4,s))
				figures[2].rotation.y=s*1.74
			else:
				if not cut:
					cut=true
					figures[0].hide()
					figures[1].show()
					figures[2].hide()
					h.sound("cheie")
				frame(Vector3(.187,1.593,-2.54),Vector3(0,1.217,.47),54.-2.8*(s-5.4))
			h.fade.modulate.a=maxf(h.fade.modulate.a,1.-smoothstep(.0,.56,absf(s-5.4)))
		3:
			if s<7.3:
				var squeeze=smoothstep(.37,5.,s)
				var fall=smoothstep(5.78,7.23,s)
				for i in 5:
					var alpha=(i-2)*.471
					figures[i].position=Vector3(sin(alpha)*(2.05-.85*squeeze),1.29+.023*sin(s*3+i),3.12-cos(alpha)*(2.05-.85*squeeze))
				var f=figures[5]
				f.position=Vector3(.34,1.055,2.426)
				f.rotation.z=-.66*smoothstep(2.4,3.8,s)
				f.scale=Vector3.ONE*smoothstep(1.9,2.9,s)
				for j in 3:
					var a=s-2.95-j*.85
					var cup=figures[j+6]
					cup.visible=a>=0 and a<.82
					var p=smoothstep(0,.83,a)
					cup.position=Vector3(.19-.19*p,1.04+.287*p,2.37+.635*p)
					cup.rotation.x=-p*.73
					if a>=.59 and not cup.has_meta("hit"):
						cup.set_meta("hit",true)
						h.sound("LaMasa")
						h.twist=.9
				frame(Vector3(.064*sin(7*s)*squeeze,1.437-fall*1.137,3.12),Vector3(0,1.32,1.7),74.+squeeze*18.)
				h.cam.rotate_object_local(Vector3.BACK,.096*squeeze*sin(4*s)+fall*1.32)
				h.film.set_shader_parameter("ameteala",squeeze*.98)
				if s>=6.28 and not cut:
					cut=true
					h.sound("Poc",-5)
				if cut:
					h.fade.color=Color(1,.63,.24).lerp(Color.BLACK,smoothstep(6.32,6.64,s))
					h.fade.modulate.a=maxf(1.-smoothstep(6.37,6.61,s),smoothstep(6.78,7.3,s))
			else:
				figures[9].show()
				focus.light_color=Color(.14,.66,.97)
				frame(Vector3(-13.781,3.87+.67*smoothstep(7.7,12.,s),-.83),Vector3(-11.4,4.99,-.83),52.)
				h.cam.rotate_object_local(Vector3.BACK,.66*(1.-smoothstep(7.46,12.,s)))
				h.fade.modulate.a=maxf(h.fade.modulate.a,1.-smoothstep(7.8,9.43,s))

# One final shot, after the fade. All props live below stuff so skipping a
# projection clears them together. No game card is drawn or consumed here.
const AFTER=[
	["22-ultimul-tramvai","Tu","Pe bilet era scrisă ora la care plecasem de acasă.","Matei","Ți-am păstrat locul de la geam."],
	["","Petrut","Prima dată am încuiat ușa pe dinăuntru.","Purcar","De azi cheia stă în cui. Hai, că ne așteaptă lăutarii."],
	["20-bonul-de-ieri","Tu","La pagina mea, toate datoriile erau tăiate.","Tu","Am tras o linie și peste ale lui Purcar."],
	["15-schimbul-de-tura","Petrut","Ai auzit? Iar încearcă cineva clanța.","Tu","Mi-am auzit vocea de partea cealaltă."],
	["11-picatura-de-bora","Tu","Pe etichetă era anul în care m-am născut.","Bora","Acum uită-te cine a pus dopul."],
	["07-licuriciul","Tu","În zăpadă licărea ceva cât un bob de grâu.","Petrut","Pune-l în buzunar. La noi în beci e frig."],
	["02-cioburi-cu-noroc","Tu","Din tot hanul rămăsese o singură ceașcă.","Matei","Tot eu o spăl, așa-i?"],
	["03-pentru-doi","Tu","Pe pachet erau două adrese, scrise de aceeași mână.","Matei","Du-te la prima. La cealaltă mă duc eu."],
	["12-gemenii","Matei","Auzi, de ce-i plicul ăsta așa de gros?","Tu","Era câte o scrisoare pentru fiecare dimineață uitată."],
	["","Tu","O petală a rămas prinsă între ultimele două pagini.","Purcar","S-o lași acolo. Mara își găsește locul după ea."]]
var token:Sprite3D
var last_beat=-1
var face
const EXTRA=6.4
func aftermath(t):
	if t>=EXTRA:
		finish()
		return
	var note=AFTER[index]
	if not token:
		for f in figures:f.hide()
		if fire_scene:fire_scene.restore()
		h.film.set_shader_parameter("ameteala",0.)
		h.fade.color=Color("120913")
		h.hud.get_node("Benzi").show()
		h.hud.get_node("Benzi/Sub").text=""
		token=Sprite3D.new()
		stuff.add_child(token)
		token.no_depth_test=true
		token.render_priority=26
		token.shaded=false
		token.transparent=true
		if index==1:face=preload("res://Han/Cheie.png")
		elif index==9:
			face=AtlasTexture.new()
			face.atlas=montage.MOTIFS
			face.region=Rect2(1024,512,512,512)
		else:face=load("res://Tarot/"+note[0]+".png")
		h.cue("Hus",-11.,.79)
	var beat=1 if t>=3.25 else (0 if t>.25 else -1)
	if beat>last_beat:
		last_beat=beat
		var speaker=note[1+beat*2]
		h.hud.get_node("Benzi/Sub").text=speaker.replace("Petrut","Petruț")+"    ·    "+note[2+beat*2]
		if speaker!="Tu":h.voice(h.CAST_IDS.find(speaker))
		if beat==1:h.cue(["carte","cheie","Jetoane","Taina","Dop","Relicva4","ceasca","Carton","Hus","Aripi"][index],-10.,1.02)
	h.fade.modulate.a=maxf(1.-smoothstep(.0,.56,t),smoothstep(EXTRA-.67,EXTRA,t))
	montage.after=t
	montage.queue_redraw()
	var still=h.motion!=0
	var lift=1. if still else smoothstep(0.,1.49,t)
	var turn=1. if still else smoothstep(2.42,3.54,t)
	var fly=0. if still else smoothstep(5.15,6.41,t)
	var sway=0. if still else sin(t*1.6)*.022
	var p=Vector3(0,sway,-1.)
	var rot=Vector3(.1*(1.-lift),0.,-.09+sway)
	if index==9:
		# The flower slips from the book and drifts away.
		p+=Vector3(sway*3,.5*(1.-lift)-fly*.5,0.)
		rot.z+=.6*turn+fly
	elif index==1:
		# Key turning in the lock.
		p.x=(lift-1.)*.58
		rot.z+=turn*PI*.52
		rot.y=fly*1.51
	elif index in [5,6]:
		p.y+=.36*(lift-1.)+fly*.32
		rot.z+=sway*3
		rot.y=turn*PI
	else:
		p.x+=(lift-1.)*(.6 if index%2 else -.6)
		rot.z+=(1.-lift)*.76
		rot.y=turn*PI
		p.z+=.11*sin(turn*PI)-fly*.7
	if still:rot=Vector3.ZERO
	var front=index in [1,9] or turn>.5
	token.texture=face if front else montage.BACK
	if not still and front and index not in [1,9]:rot.y-=PI
	token.pixel_size=tan(deg_to_rad(h.cam.fov)*.5)*.88/token.texture.get_height()
	token.global_transform=h.cam.global_transform*Transform3D(Basis.from_euler(rot),p)

func finish():
	if done:return
	done=true
	h.fog.fog_density=old_fog
	if orchard:orchard.restore()
	if fire_scene:fire_scene.restore()
	montage.hide()
	montage.queue_free()
	h.film.set_shader_parameter("ameteala",0.)
	if index in [0,7,8] or curtain:
		h.night(false)
		if weather_light!=null:h.get_node("Noapte").light_energy=weather_light
	if index==3:h.door("Zavor","opened_Zavor" in h.data.keys or h.freed(),true)
	for pair in previous:pair[0].visible=pair[1]
	stuff.queue_free()
	h.cam.global_transform=oldcam[0]
	h.cam.fov=oldcam[1]
	h.fade.color=Color(.047,.014,.026,1)
	h.fade.hide()
	h.hud.get_node("Benzi").hide()
	h.finish_cut(index)
	h=null
func fire_shot(s):
	var cellar=index==5
	var target=Vector3(.77,-2.16,5.19) if cellar else Vector3(-5.41,.84,-2.34)
	var eye=target+(Vector3(-2.87,.72,1.06) if cellar else Vector3(.69,.7,2.38))
	var prop=figures[0]
	var toss=smoothstep(1.48,2.42,s)
	prop.position=eye.lerp(target,.33+.63*toss)+Vector3(.04,.77*sin(PI*toss)-.32,0)
	prop.rotation.z=-toss*3.1
	prop.visible=s<2.53
	if s<4.8:
		frame(eye.lerp(target,.11*smoothstep(0.,2.21,s)),target,57.+4*sin(s))
	else:
		if not curtain:
			curtain=true
			weather_light=h.get_node("Noapte").light_energy
			h.night(true)
			h.get_node("Exterior/Ploaie").position=Vector3(0,6.4,19.)
			h.fog.fog_density=.028
			h.hud.get_node("Benzi").show()
		frame(Vector3(.2,1.32+(s-4.8)*.62,21.+1.78*(s-4.8)),Vector3(0,2.24,10.5),61.)
		target=Vector3(0,2.48,12.76)
	if s>=2.38 and not fired:
		fired=true
		h.sound("Poc")
	if s>=4.07 and not cut:
		cut=true
		h.sound("Poc",3)
		h.sound("Descantec",-3)
		h.twist=.92
	var heat=smoothstep(2.31,4.14,s)*(1.-smoothstep(6.11,7.88,s))
	focus.position=target.lerp(h.cam.position,.21)
	focus.light_color=Color(1.,.251,.032)
	focus.omni_range=10.
	focus.light_energy=heat*(8.+1.8*sin(27*s))
	if s>=5.24 and not fire_scene.breached:h.sound("Poc",3)
	fire_scene.advance(s)
	h.cam.rotate_object_local(Vector3.BACK,.028*sin(s*35.)*heat if h.motion==0 else 0.)
	h.fade.modulate.a=maxf(h.fade.modulate.a,1.-smoothstep(.0,.32,absf(s-4.8)))
