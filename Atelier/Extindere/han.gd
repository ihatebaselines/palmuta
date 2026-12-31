extends "res://Han/plan.gd"

@onready var hud=$Interfata/Ecran
@onready var ui=$Interfata/Ecran/Dialog/Coloana
@onready var menu=$Interfata/Ecran/Inceput
@onready var buttons=ui.get_children().slice(3)
@onready var column=ui.get_node("Sus/Identitate")
@onready var prompt=hud.get_node("Prompt")
@onready var toast=hud.get_node("Mesaj")
@onready var dialog=hud.get_node("Dialog")
@onready var cards=hud.get_node("Joc")
@onready var picks=hud.get_node("Alegeri")
@onready var player_badge=hud.get_node("Stat")
@onready var meter=hud.get_node("Stare")
@onready var fade=hud.get_node("Cortina")
const DRINKS=["Țuică","Vișinată","Gin","Cocozată","Tequila","Kamikaze","Bora","Vin roze","Șpriț","Bombardino","Limoncello","Vodcă","Lime Vodka","Gin roz","Afinată","Absint"]
const TITLES=["Pruna de aur","Două vișine","Busola","Nuca din târg","Agava","Aripile","Vârtejul","Trandafirul","Soarele","Fitilul","Lămâia","Ciocanul lui Thor","Inelul verde","Inima","Ciorchinele","Ochiul"]
const COST=[0,12,16,19,22,25,32,14,18,42,26,38,33,45,47,57]
const SINS=["Lăcomia","Avariția","Mândria","Invidia","Mânia","Desfrânarea","Lenea"]
const RELICS=["Potirul nesățios","Punga negustorului","Oglinda boierului","Ochiul verde","Ciocanul mânios","Inelul roșu","Ceasul oprit"]
const BONUSES=["Câștigi încă 12 lei la victorie. Schimbarea tăvii costă dublu.","Ai 25% reducere la sticlele lui Purcar și la schimbarea tăvii.","Primești încă un nivel la o victorie fără tarot.","Vezi o ceașcă sigură după palmă.","Dacă adversarul atacă primul, îi întorci o parte din lovitură.","Poți schimba prima provocare fără plată.","Ai încă 180 ms ca să dai palma."]
const PRICES=[18,24,36,45,52,55,61]
const ART=["17-chifla","21-bacsisul","06-cantarul","18-al-treilea-ochi","19-manusa","03-pentru-doi","22-ultimul-tramvai"]
const TARGETS={
	"Purcar":[Vector3(0,1.31,-.555),2.64,"Joacă Pălmuța"],
	"Ancuta":[Vector3(.709,1.53,-2.61),2.16,"Purcar  ·  Bar"],
	"Ion":[Vector3(-3.39,1.26,.82),2.13,"Tocmeală"],
	"Vasile":[Vector3(3.399,1.25,.38),2.13,"Povestitorul"],
	"Stairs":[Vector3(-4,1.57,-.83),1.71,"Etaj  ·  Camere"],
	"Down":[Vector3(-4,1.58,2.46),1.65,"Beci  ·  Pivniță"],
	"Zavor":[Vector3(-12.025,5.16,-.83),1.88,"Privește prin vizetă"],
	"Baie":[Vector3(-12.032,-1.69,2.46),1.69,"Ușa băii"],
	"UsaDoi":[Vector3(-12,5.16,-6.25),1.7,"Camera Avariției"],
	"Potir":[Vector3(-14.93,4.87,-3.2),2.14,"Potirul nesățios"],
	"Punga":[Vector3(-14.96,4.83,-6.25),2.18,"Punga negustorului"],
	"Pivnita":[Vector3(-11.8,-1.57,5.63),2.14,"Tabloul din beci"],
	"Intrare":[Vector3(0,1.55,3.55),1.68,"Ușa hanului"],
	"Lavoar":[Vector3(-14,-2.09,2.46),1.51,"Spală-te pe față"],
	"Martor":[Vector3(-13.107,5.15,-.83),1.31,"Necunoscutul"]}
const SAVE_PATH="user://hanul_1.cfg"
const NEW={"level":1,"coins":52,"streak":0,"losses":0,"sins":[],"unlocked":[0],"stories":[],"keys":[],"ending":[],"drink":0,"active":-1,"bonus":false,"lost":false,"seen":false,"told":false,"wins":0,"evidence":false}
var data=NEW.duplicate(true)
var target=""
var person=""
var message_time=0.0
var choices=[]
var panel_tween:Tween
var idx=0
var minute=0.0
var reset_pending=false
var knocks=0.0
var save_enabled=true
var test_mode=false
var camera_tween:Tween
var nav=false
var black=false
var last_intro_line=-1
var return_spot:=Transform3D.IDENTITY
@onready var film=hud.get_node("Film").material
var game_view=false
var cinematic=false

func _ready():
	test_mode=OS.get_environment("PALMUTA_TEST")=="1"
	save_enabled=not test_mode
	setup_world()
	world_outdoors()
	read_save()
	for key in ["Start","Rapid","Nou","Inchide"]:
		var button=menu.get_node(key)
		button.pivot_offset=button.size*.5
		button.mouse_entered.connect(highlight.bind(button,true))
		button.mouse_exited.connect(highlight.bind(button,false))
	for i in buttons.size():buttons[i].pressed.connect(select.bind(i))
	for i in picks.get_child_count():picks.get_child(i).pressed.connect(pour.bind(i))
	menu.get_node("Nou").pressed.connect(confirm_game)
	menu.get_node("Start").pressed.connect(start.bind(false))
	menu.get_node("Rapid").pressed.connect(start.bind(true))
	menu.get_node("Inchide").pressed.connect(get_tree().quit)
	prompt.pressed.connect(use)
	if data.keys.has("opened_UsaDoi"):door("UsaDoi",true,true)
	if data.keys.has("opened_Zavor"):door("Zavor",true,true)
	preload_cards()
	title_screen()

func read_save():
	var c=ConfigFile.new()
	if save_enabled and c.load(SAVE_PATH)==OK:
		for k in NEW:
			var v=c.get_value("han",k,NEW[k])
			if typeof(v)==typeof(data[k]):data[k]=v
	data.level=clampi(data.level,1,20)
	data.drink=clampi(data.drink,0,15)
	data.active=clampi(data.active,-1,6)

func commit():
	if save_enabled:
		var cfg=ConfigFile.new()
		for k in data:cfg.set_value("han",k,data[k])
		if cfg.save(SAVE_PATH)!=OK:say("Salvarea nu a putut fi scrisă.",4)
	refresh()

func refresh():
	var night=mini(5,1+floori((data.level-1)/4.0))
	hud.get_node("Stat/Linie/Info").text="NIVEL  %d    ◆    %d LEI\nSERIE  %d    ·    SEARA  %s"%[data.level,data.coins,data.streak,["I","II","III","IV","V"][night-1]]
	menu.get_node("Jos").text="Seara %s   ·   %s"%[["I","II","III","IV","V"][night-1],["Călătorii","Negustorii","Păcatele","Poveștile uitate","Ultima noapte"][night-1]]
	menu.get_node("Start").text="Trezește-te în beci" if data.lost else ("Continuă seara" if data.seen else "Începe seara")
	menu.get_node("Rapid").disabled=data.lost
	if not game_view:
		meter.get_node("Text").text=DRINKS[data.drink]+"    ◆    "+(RELICS[data.active] if data.active>=0 else "Fără relicvă")

func say(msg:String,dur:=3.0):
	toast.visible=not msg.is_empty()
	toast.get_node("Text").text=msg
	toast.size=Vector2(minf(hud.size.x-32,910),50)
	toast.position.x=(hud.size.x-toast.size.x)*.5
	toast.position.y=hud.size.y-toast.size.y-24
	message_time=dur

var hover_tweens={}
func highlight(b,on):
	if hover_tweens.has(b):hover_tweens[b].kill()
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	hover_tweens[b]=tw
	tw.tween_property(b,"scale",Vector2.ONE*(1.053 if on and not b.disabled else 1.0),.19)
	tw.tween_property(b,"self_modulate",Color(1.43,1.3,1.12) if on and not b.disabled else Color.WHITE,.19)
	if on and not b.disabled:sound("carte",-18)

func title_screen():
	seat_guests(data.streak)
	reset_host()
	game_confirm=false
	if doors.Baie:door("Baie",false,true)
	mode="menu"
	menu.show()
	for n in 4:
		var b=menu.get_node(["Start","Rapid","Nou","Inchide"][n])
		b.scale=Vector2.ONE
		b.modulate=Color(.49,.44,.47) if b.name=="Rapid" and data.lost else Color.WHITE
		create_tween().tween_property(b,"position:x",125.,.38).from(75.).set_delay(.1+n*.078).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	create_tween().tween_property(menu,"modulate:a",1.,.5).from(.08)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hud.get_node("Centru").hide()
	dialog.hide()
	player_badge.hide()
	meter.hide()
	toast.hide()
	prompt.hide()
	cards.hide()
	picks.hide()
	player.position=Vector3(0,0,2.52)
	cam.fov=43
	refresh()
	title_camera()
	gesture(actor,"tarot")

func title_camera():
	cam.position=Vector3(.26+sin(t*.27)*.078,1.253+cos(t*.41)*.014,1.021+cos(t*.44)*.046)
	cam.look_at(Vector3(-.341,1.148,-.29))

var game_confirm=false
func confirm_game():
	cam.position=Vector3(.32,1.3,1.06)
	cam.look_at(Vector3(.413,1.151,-.558))
	menu.hide()
	game_confirm=true
	panel("Joc nou","Începi din nou pe drumul spre han, la nivelul 1. Păstrăm ultima salvare în copie. Poți și să revezi filmul fără să pierzi nimic.",[["Încep de la zero",fresh_game],["Revăd doar filmul",replay,data.lost],["Înapoi",title_screen]],"O ALTĂ SEARĂ","res://Han/Cheie.png")

func replay():
	game_confirm=false
	dialog.hide()
	data.seen=false
	start(false)

func fresh_game():
	if save_enabled and FileAccess.file_exists(SAVE_PATH):
		var folder=DirAccess.open("user://")
		if folder.copy("hanul_1.cfg","hanul_inainte_%d.cfg"%int(Time.get_unix_time_from_system()))!=OK:
			say("Nu am putut păstra copia. Salvarea este intactă.",4)
			return
	data=NEW.duplicate(true)
	seat_guests(0)
	for k in ["UsaDoi","Zavor","Baie"]:door(k,false,true)
	me=0
	rival=0
	hide_bottle()
	commit()
	replay()

func start(quick:bool):
	seat_guests(data.streak)
	menu.hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if data.lost:
		wake()
		return
	if quick or data.seen:
		finish_intro()
		if quick:fast_table()
		return
	$Muzica.volume_db=-65
	$HanAudio.volume_db=-65
	night(true)
	hud.get_node("Benzi/Sub").text=""
	if not mute and not skip_sound:
		$Fuga.play()
		$Exterior/Vant.play()
	door("Poarta",false,true)
	door("Intrare",false,true)
	mode="intro"
	intro=0
	walk=0
	step=2
	last_intro_line=-1
	travel(.001)

var fog:Environment
var weather=[]
var actors=[]
var rolls=0.0
func world_outdoors():
	fog=$Exterior/Ref.environment
	for n in ["Ulita","Drumul","Codrul","Foisor","Garduri","Case"]:
		weather.append(room.get_node(n))
	for n in ["Strain","Faclie","GleznaS","GleznaD","BratS","BratD"]:actors.append(room.get_node(n))
	night(false)

func night(active):
	for n in weather:n.visible=active
	for n in actors:n.hide()
	$Exterior.visible=active
	$Exterior/Ploaie.emitting=active
	$Exterior/Unde.emitting=active
	film.set_shader_parameter("ploaie",0.)
	cam.environment=fog if active else null
	$Noapte.light_energy=.33 if active else .12
	$Noapte.rotation=Vector3(-.69,.55 if active else .38,0)
	$Orizont.visible=active
	$Poarta.visible=active
	hud.get_node("Benzi").visible=active
	film.set_shader_parameter("ceata",0.)
	film.set_shader_parameter("vinieta",.48 if active else .27)

func stranger(z):
	var seen=intro>5.42 and intro<9.36
	for n in actors:n.visible=seen
	$Exterior/Raza.visible=seen
	$Exterior/Dos.visible=seen
	if not seen:return
	var stride=(intro-5)*7.35
	var zz=42.29-(intro-5.31)*1.85
	var base=Vector3(road(zz)+.08*sin(stride),.027*sin(2*stride),zz)
	actors[0].position=base
	actors[0].rotation=Vector3(-.111,.05*cos(stride),.019*sin(stride))
	actors[1].position=base+Vector3(-.46,1.191,-.497-.046*cos(stride))
	actors[1].rotation=Vector3(.34*sin(stride),0,.22*sin(stride*.54))
	for j in 2:
		var side=2*j-1
		actors[j+4].position=base+Vector3(side*.268,1.474,-.155)
		actors[j+4].rotation.x=-.13-side*(.257 if side>0 else .109)*sin(stride)
		actors[j+2].position=base+Vector3(side*.144,.58,0)
		actors[j+2].rotation.x=side*.51*sin(stride)
	$Exterior/Raza.position=actors[1].position+Vector3(-.055,-.26,-.168)
	$Exterior/Raza.light_energy=1.38+.112*sin(intro*11.3)
	$Exterior/Dos.position=base+Vector3(.68,1.541,1.572)

func road(z:float):
	return (.68*sin((z-11)*.19)+.65*sin((z-12)*.36))*smoothstep(11.,12.8,z)

func travel(dt):
	var prev=intro
	intro+=dt
	var k=intro
	var z=47.0-1.6*minf(6.7,k)-.92*smoothstep(3,7.36,k)
	# A single continuous camera follows the rutted road. The run brakes only at the gate.
	var lane=clampf((k-7.66)/8.52,0,1)
	z-=24.69*(lane-sin(TAU*lane)/TAU*.58)
	z-=3.17*smoothstep(19.2,21.51,k)+5.04*smoothstep(21.36,24.67,k)
	var speed=clampf((player.position.z-z)/maxf(.001,dt),0.,5.) if prev>0 else 0.
	walk=(47-z)*4.27
	steps()
	var home=road(z)*smoothstep(11.,13.,z)
	player.position=Vector3(home,0,z)
	var glance=smoothstep(5.516,6.52,k)-smoothstep(7.734,8.6,k)
	var glance2=smoothstep(16.09,17.29,k)-smoothstep(18.159,19.381,k)
	var glance3=smoothstep(26.56,27.56,k)-smoothstep(28.07,29.3,k)
	var ahead=atan((home-road(z-4.6)*smoothstep(15.6,17.6,z))/4.6)
	var behind=PI+atan((home-road(z+3.68))/-3.68)
	var y=lerpf(ahead,behind,glance+glance2)+glance3*PI
	y+=.3*(smoothstep(1.05,2.4,k)-smoothstep(2.89,4.59,k))-.155*(smoothstep(8.95,9.43,k)-smoothstep(10.,10.734,k))
	y-=.126*(smoothstep(24.11,25.32,k)-smoothstep(25.47,26.49,k))
	y+=.27*(smoothstep(23.51,25.36,k)-smoothstep(25.59,26.66,k))-.161*(smoothstep(29.29,30.63,k)-smoothstep(32.9,34.3,k))
	var up=-.082+.1*smoothstep(0,3.83,k)+.123*(smoothstep(12,13.74,k)-smoothstep(14,15.944,k))-.122*(glance+glance2)-.119*smoothstep(23.2,25.3,k)
	var motion=(.005+.008*speed)
	cam.rotation=Vector3(up+.006*sin(walk)+.007*sin(k*2.9),y+.009*cos(walk*.5),.008*sin(walk*.5)-.065*sin(glance*PI)+.045*sin(glance2*PI))
	cam.position=player.position+Vector3(.677*(smoothstep(23.49,25.36,k)-smoothstep(25.71,26.86,k))-.491*(smoothstep(29.35,30.61,k)-smoothstep(32.87,34.38,k))+motion*sin(walk*.5),1.565+sin(walk)*motion+.014*cos(k*2.62),0)
	cam.fov=65.-15*glance+8*smoothstep(7.74,10.43,k)-13*smoothstep(13.83,16,k)+6*glance2-16*smoothstep(29.06,31.43,k)+23*smoothstep(32.89,34.34,k)
	if k<22.32:
		var l=exp(-pow((k-6.952)*16,2))+.4*exp(-pow((k-7.194)*13,2))
		fog.sky.sky_material.set_shader_parameter("fulger",l)
		fog.fog_density=.043*(1.-smoothstep(18.91,22.0,k))
		fog.ambient_light_energy=.2+.59*l
		$Noapte.light_energy=.35+1.68*l
		$Exterior/Lumanare.position=player.position+Vector3(.351,1.16,-.317)
		$Exterior/Lumanare.light_energy=(.27+.035*sin(k*12.61))*(1-smoothstep(12.74,14.63,k))
		stranger(z)
		$Exterior/Ploaie.position=Vector3(home+.47,6.45,maxf(z-.58,19.3))
		$Exterior/Unde.position=Vector3(home,.011,maxf(z,17.9))
		film.set_shader_parameter("ploaie",(1.-smoothstep(19.35,20.33,k))*(.8+.3*l))
		film.set_shader_parameter("vant",sin(k*.59)*1.24-y*4.4)
		$Fuga.volume_db=-7 if songs else -65
	if prev<19.32 and k>=19.32:door("Poarta",true)
	if prev<21.76 and k>=21.76:door("Poarta",false)
	if prev<22.32 and k>=22.32:
		night(false)
		hud.get_node("Benzi").show()
	if prev<22.65 and k>=22.65:door("Intrare",true)
	if prev<24.74 and k>=24.74:gesture($Oaspeti/Ancuta)
	if prev<27.4 and k>=27.4:door("Intrare",false)
	if prev<31.32 and k>=31.32:gesture(actor,"tarot")
	film.set_shader_parameter("ceata",1.-smoothstep(.0,1.22,k))
	var sub=""
	if k>1.23 and k<4.64:sub="D R U M U L    S P R E    H A N"
	elif k>=24.72 and k<27.69:sub="Purcar    ·    Ei, poftim, călătorule. Închide ușa, că ne intră frigul în casă."
	elif k>=27.91 and k<30.39:sub="Purcar    ·    N-ai față de om care-a venit doar să mănânce."
	elif k>=30.57 and k<32.89:sub=opponent+"    ·    Lasă-l, Purcar. O să aflu eu ce caută."
	elif k>=33 and k<34.92:sub=opponent+"    ·    Hai, mă. Vino încoace."
	hud.get_node("Benzi/Sub").text=sub
	hud.get_node("Benzi/Pas").visible=k<4.614
	if k>=34.96:finish_intro()

func finish_intro():
	night(false)
	$Exterior/Vant.stop()
	$Fuga.stop()
	door("Intrare",false,true)
	door("Poarta",false,true)
	data.seen=true
	travel_to(Vector3(0,0,2.49),0,-.106)
	commit()
	say("WASD   Mergi      ·      Click sau E   Vorbește      ·      Esc   Jurnal      ·      M   Muzică",7)

func travel_to(where:Vector3,angle:float,up:float):
	hud.get_node("Benzi").hide()
	cinematic=false
	if camera_tween:camera_tween.kill()
	player.position=where
	player.velocity=Vector3.ZERO
	yaw=angle
	pitch=up
	walk=0
	step=1.2
	walk_camera()
	game_view=false
	mode="walk"
	target=""
	person=""
	menu.hide()
	dialog.hide()
	prompt.hide()
	cards.hide()
	picks.hide()
	hud.get_node("Centru").show()
	player_badge.show()
	meter.show()
	toast.hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	refresh()

func _physics_process(dt):
	if mode=="walk":
		move_player()
		if doors.Baie and not data.lost and player.position.x> -11.64:door("Baie",false)
		focus_world()
	elif mode=="intro":travel(dt)
	elif mode=="menu":title_camera()
	elif mode=="slap":deal_tick(dt)

func _process(dt):
	fx_tick(dt)
	if display>=0:bottles[display].global_position=cam.global_transform.translated_local(Vector3(-.405,-.244,-1.092)).origin
	var pressure=0.0 if mode in ["intro","menu"] or data.lost else clampf((data.streak*.068+me*.004),0,.81)
	rolls=lerpf(rolls,pressure,1-exp(-dt*2.6))
	film.set_shader_parameter("ameteala",rolls)
	mix_audio(dt,game_view)
	hud.get_node("Masuri").visible=game_view and meter.visible
	menu.get_node("Blazon").position.y=87+sin(t*1.6)*2.6
	if message_time>0:
		message_time-=dt
		if message_time<=0:toast.hide()
	if mode=="pour":
		for i in tray.size():
			var b=picks.get_child(i)
			b.position=cam.unproject_position(tray[i].global_position+Vector3.UP*.105)-b.size/2
			var hover=b.visible and (b.is_hovered() or picks.get_local_mouse_position().distance_to(cam.unproject_position(tray[i].global_position))<43)
			b.self_modulate=Color(1.38,1.33,1.1) if hover else Color.WHITE
			tray[i].position.y=lerpf(tray[i].position.y,table_y+(.014 if hover else 0.),1-exp(-dt*13.))
	if mode=="walk" and target=="Zavor" and t>knocks:
		knocks=t+6.6
		sound("pas",1)
		$Vizeta.light_energy=1.3

func focus_world():
	var best=.758
	var choice=""
	for k in TARGETS:
		if k=="Martor" and not doors.Zavor:continue
		if k in ["Zavor","UsaDoi","Baie"] and doors[k]:continue
		if k=="Lavoar" and not data.lost:continue
		if k=="Ancuta" and player.position.z>-.35:continue
		if k=="Purcar" and player.position.z<-.82:continue
		var aim=TARGETS[k][0]-cam.global_position
		var distance=aim.length()
		if distance>TARGETS[k][1]:continue
		var score=-cam.global_basis.z.dot(aim.normalized())-.044*distance
		if score>best:
			best=score
			choice=k
	target=choice
	prompt.visible=target!=""
	if target!="":
		var label=TARGETS[target][2]
		if target=="Purcar":label="Joacă Pălmuța cu "+opponent
		if target in ["Ion","Vasile"]:label=seat_name(target)+"  ·  "+label
		prompt.text="[ E ]   "+label

func _unhandled_input(e):
	var mouse=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var key=e is InputEventKey and e.pressed and not e.echo
	var escape=e.is_action_pressed("ui_cancel")
	if key and e.physical_keycode==KEY_M:
		songs=not songs
		say("Muzică pornită" if songs else "Muzică oprită",1.3)
	if mode=="intro":
		if escape or (key and e.physical_keycode==KEY_SPACE):finish_intro()
	elif mode=="walk":
		if escape:
			journey()
			return
		if e is InputEventMouseMotion:
			yaw-=e.screen_relative.x*.0021
			pitch=clamp(pitch-e.screen_relative.y*.0021,-1.24,1.22)
		if mouse or (key and e.physical_keycode==KEY_E):use()
	elif mode=="dialog":
		if escape:
			if game_confirm:title_screen()
			elif game_view and not quick_cup:confirm_leave()
			else:leave()
	elif mode=="pour" and mouse:
		for ix in doses.size():
			if doses[ix]>=0 and e.position.distance_to(cam.unproject_position(tray[ix].global_position))<50:
				pour(ix)
				break
	elif mode=="slap" and (mouse or (key and e.physical_keycode==KEY_SPACE)):strike()

func use():
	if mode=="walk" and target!="":visit(target)

func conversation(k):
	if cinematic or game_view:return
	cinematic=true
	walk_return=cam.global_transform
	var focus=TARGETS[k][0]
	if k=="Purcar":focus.y=1.179
	if k=="Ancuta":focus.y=1.498
	var back=(cam.position-focus).normalized()
	var right=Vector3.UP.cross(back).normalized()
	var center=focus+right*.313
	var eye=focus+back*clampf(cam.position.distance_to(focus),1.182,1.73)+right*.155
	if k=="Purcar":
		eye=Vector3(.364,1.267,.925)
		center=Vector3(.396,1.169,-.555)
	elif k=="Ancuta":
		eye=Vector3(1.158,1.571,-.97)
		center=Vector3(1.126,1.461,-2.61)
	camera_tween=look_at_point(eye,center,41.0,.62)
	hud.get_node("Benzi/Sub").text=""
	hud.get_node("Benzi/Pas").hide()
	hud.get_node("Benzi").show()
	player_badge.hide()
	meter.hide()

var walk_return=Transform3D.IDENTITY
func visit(k):
	if k in ["Purcar","Ancuta","Vasile","Ion"]:conversation(k)
	person=k
	if k in ["Stairs","Down"]:
		say("Urcă pe scări. Prima cameră e deschisă." if k=="Stairs" else "Coboară. Dacă auzi apă, ești aproape.",3)
		return
	if k in ["Ancuta","Vasile","Ion"]:gesture($Oaspeti.get_node(k))
	if k=="Zavor":data.told=true
	if k=="Martor":gesture(captive,"cheie")
	match k:
		"Purcar":purcar()
		"Ancuta":ancuta()
		"Ion","Vasile":story(k)
		"Zavor","Martor":prison()
		"Potir":sin_page(0)
		"Punga":sin_page(1)
		"Pivnita":sin_page(2)
		"Intrare":exit_story()
		"UsaDoi":
			if data.keys.has("Avariție"):unlock("UsaDoi")
			else:panel("Avariția","Negustorul a pus un preț pe tot. Chiar și pe povestea lui. Întreabă-l cine vinde cheia.",[["Înapoi",leave]],"CAMERA II")
		"Baie":panel("Baia","Ușa n-are clanță pe partea asta. Se deschide doar când pierzi o serie.",[["Înapoi",leave]],"BECI")
		"Lavoar":bath()
	commit()

func panel(title:String,body:String,options:Array,by:="HANUL ANCUȚEI",image:Variant="res://Tarot/00-verso.png"):
	mode="dialog"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hud.get_node("Centru").hide()
	prompt.hide()
	cards.hide()
	picks.hide()
	toast.hide()
	ui.get_node("Sus/Sigiliu").texture=load(image) if image is String else image
	column.get_node("Rand").text=by
	column.get_node("Titlu").text=title
	ui.get_node("Replici").text=body
	choices=options
	for i in buttons.size():
		var b=buttons[i]
		b.visible=i<choices.size()
		if b.visible:
			b.text=options[i][0]
			b.disabled=options[i].size()>2 and options[i][2]
	var entering=not dialog.visible
	dialog.show()
	fit_panel.call_deferred()
	if entering:
		if panel_tween:panel_tween.kill()
		dialog.modulate.a=.1
		dialog.scale=Vector2(.957,.957)
		panel_tween=create_tween().set_parallel()
		panel_tween.tween_property(dialog,"modulate:a",1,.18)
		panel_tween.tween_property(dialog,"scale",Vector2.ONE,.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func fit_panel():
	await get_tree().process_frame
	if dialog.visible:
		dialog.size=Vector2(508,dialog.get_combined_minimum_size().y)
		dialog.position.y=roundf((hud.size.y-dialog.size.y)*.5)
		dialog.pivot_offset=dialog.size*.5

func select(i):
	if mode!="dialog" or i>=choices.size() or buttons[i].disabled:return
	var job=choices[i][1]
	sound("carte",-9)
	job.call()

func leave():
	reset_host()
	hide_bottle()
	room.get_node("Cheia").hide()
	if data.lost and player.position.x< -12:
		travel_to(player.position,yaw,pitch)
		return
	if game_view or cinematic:
		if camera_tween:camera_tween.kill()
		if cinematic:return_spot=walk_return
		mode="transition"
		dialog.hide()
		picks.hide()
		cards.hide()
		var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
		tw.tween_property(cam,"global_transform",return_spot,.41)
		tw.tween_property(cam,"fov",67,.41)
		await tw.finished
	game_view=false
	cinematic=false
	seat_guests(data.streak)
	travel_to(player.position,yaw,pitch)
	if data.lost:restore_after_loss()

func journey():
	panel("Jurnalul tău","Băuturi  %d / 16     ·     Păcate  %d / 7\nPovești  %d / 4     ·     Finaluri  %d / 4\nVictorii  %d     ·     Înfrângeri  %d"%[data.unlocked.size(),data.sins.size(),data.stories.size(),data.ending.size(),data.wins,data.losses],[["Continuă",leave],["La masa de joc",fast_table,data.lost],["Muzică   ·   "+("pornită" if songs else "oprită"),volume_toggle],["Meniul principal",title_screen],["Ieși din joc",get_tree().quit]],"SEARA TA")
func volume_toggle():
	songs=not songs
	journey()
func fast_table():
	if doors.Baie:door("Baie",false,true)
	travel_to(Vector3(0,0,1.69),0,-.215)
	visit("Purcar")

func purcar():
	var line="Hai, mă. O ceașcă de probă sau jucăm pe bune?"
	if data.streak>0:line="Ai %d victorii la rând. De aici încolo mă uit și la mâini, și la ochi."%data.streak
	elif data.losses>0:line="Te-ai întors? Ți-am păstrat locul. Am șters și masa."
	if seats[0]==3:line="Ți-am păstrat un loc. Eu am început deja. Până la a treia mână, îți vine și ție o Bora."
	gesture(actor,["vorba","vorba","gest","ruga"][seats[0]])
	panel(opponent,line,[["Doar o ceașcă",begin.bind(true)],["Încep provocarea",challenge],["Cine-i omul de la etaj?",story.bind("Purcar")],["Mă mai plimb",leave]],"MASA DE JOC",actor.sprite_frames.get_frame_texture("asteptare",0))

func ancuta():
	hide_bottle()
	room.get_node("Cheia").hide()
	gesture(host,"servire")
	panel("Purcar","La mine alegi sticla. În ceașcă toate se fac verzi. De ce? Asta-i altă poveste.",[["Arată-mi sticlele",catalogue.bind(data.drink)],["Cheile hanului",keys],["Spune-mi de han",story.bind("Ancuta")],["Plec de la bar",leave]],"HANGIUL",host.sprite_frames.get_frame_texture("gest",1))

func story(k):
	var first=not data.stories.has(k)
	var options=[]
	var txt=""
	var who=seat_name(k)
	var pic="00-verso"
	match k:
		"Ion":
			pic="21-bacsisul"
			txt="Un negustor a pus pe masă ultimul ban. L-a câștigat înapoi cu chipul lui Purcar pe ambele fețe. Banul e la mine. Cheia odăii lui e la bar."
			if first:
				data.coins+=8
				txt+="\nAi primit 8 lei și cartea Bacșișul."
			options.append(["Tocmeală   ·   9 lei",trade,data.coins<9 or data.bonus])
		"Vasile":
			pic="22-ultimul-tramvai"
			txt="Am dus un om de la han până la răscruce. Când m-am întors, ședea tot aici. Ține spița asta. Numără crestăturile înainte să bați la ușă."
			if first:txt+="\nAi primit spița cu trei crestături."
		"Ancuta":
			pic="05-cititoarea-in-zat"
			who="Purcar"
			txt="Pe vremuri, la etaj dormea cine avea o poveste. Apoi am început să le trec în registru. Pentru omul din capătul holului am lăsat două rânduri."
			options.append(["Cheile",keys])
		"Purcar":
			if data.wins<1:
				panel(opponent,"Bate-mă o dată. Atunci mai vorbim.",[["Bat palma",challenge],["Înapoi",leave]],"O DATORIE")
				return
			txt="Petruț a câștigat ultima mână și tot el a rămas încuiat. Întreabă-l pe Purcar de ce ține două chei pentru o singură ușă."
			gesture(actor,"nervi")
	if first:data.stories.append(k)
	options.append(["Mai departe",leave])
	panel(who,txt,options,"POVEȘTILE HANULUI","res://Tarot/"+pic+".png")
	commit()

func trade():
	data.bonus=true
	data.coins-=9
	commit()
	gesture($Oaspeti/Ion)
	panel(seat_name("Ion"),"Îți dau un ochi în plus la următorul duel. O să-ți arăt o ceașcă bună. Să nu mă spui!",[["Ne-am înțeles",leave]],"TOCMEALĂ","res://Tarot/18-al-treilea-ochi.png")

func keys():
	room.get_node("Cheia").show()
	var ok=can_key()
	var msg="Avariția cere povestea de la masa din stânga și 15 lei. Cheia cu ochi se câștigă."
	if not data.told:msg+="\nCaută vizeta de la etaj."
	elif not ok:msg+="\nAscultă poveștile de la cele două mese laterale. Seria ta trebuie să ajungă la trei."
	else:msg="Acum știi de ce am păstrat cheia. N-o întoarce decât dacă vrei să afli pe cine ai lăsat la masă."
	panel("Cheile hanului",msg,[["Cheia Avariției   ·   15 lei" if not data.keys.has("Avariție") else "Camera II  ·  deschisă",buy_key,data.keys.has("Avariție") or data.coins<15 or not data.stories.has("Ion")],["Ia cheia cu ochi" if not data.keys.has("Martor") else "Cheia cu ochi  ·  obținută",get_key,not ok or data.keys.has("Martor")],["Înapoi",ancuta]],"PURCAR","res://Han/Cheie.png")

func buy_key():
	if data.coins<15 or data.keys.has("Avariție") or not data.stories.has("Ion"):return
	data.coins-=15
	data.keys.append("Avariție")
	sound("cheie")
	commit()
	keys()

func can_key():
	return data.streak>=3 and data.told and data.stories.has("Ion") and data.stories.has("Vasile")

func get_key():
	if not can_key() or data.keys.has("Martor"):return
	data.keys.append("Martor")
	commit()
	sound("cheie")
	spark(room.get_node("Cheia").global_position)
	keys()

func unlock(k):
	door(k,true)
	data.keys.append("opened_"+k)
	leave()
	commit()

func prison():
	if doors.Zavor:
		gesture(captive,"cheie")
		panel("Petruț","Ține cheia sus, să o văd. A mea încuie, a ta deschide. Dacă le întoarcem deodată, îl auzim pe Bora pentru prima oară cum tace.",[["Îi întind cheia",end_story.bind(1)],["Las cheia în buzunar",leave]],"DINCOLO DE UȘĂ","res://Han/Cheie.png")
		return
	var has_key=data.keys.has("Martor")
	var line="Un ochi verde se aprinde între gratii. „Nu-i spune lui Purcar că m-ai auzit. Întreabă la mesele din stânga și din dreapta de cheia cu trei dinți.”"
	if data.streak>=1:line="„I-ai văzut ceasul? Se oprește după trei victorii la rând. Atunci poți cere cheia de la Purcar.”"
	panel("Necunoscutul",line,[["Descui ușa",unlock.bind("Zavor"),not has_key],["Mă îndepărtez",leave]],"DIN SPATELE GRATIILOR","res://Han/Cheie.png")
	sound("pas",2)

func exit_story():
	if data.streak>=5:
		panel("Răsăritul","Dincolo de poartă se luminează. Purcar a lăsat în dreptul tău registrul hanului.",[["Plec pe drum",end_story.bind(0)],["Semnez în locul lui",end_story.bind(2),data.coins<150],["Rămân la masă",leave]],"SFÂRȘITUL NOPȚII")
	elif data.losses>0 and data.evidence:
		panel("Ușa","Pe partea cealaltă a ușii auzi aceeași melodie. Iar la capătul coridorului te vezi intrând, cu o seară în urmă.",[["Trec pragul",end_story.bind(3)],["Rămân",leave]],"OGLINDA")
	else:panel("Pragul","Când încerci să ieși, cineva întoarce cheia pe dinafară. Pe ușă sunt cinci liniuțe. Doar %d lucesc."%mini(data.streak,5),[["Înapoi",leave]],"HANUL ANCUȚEI")

func end_story(i):
	if not data.ending.has(i):data.ending.append(i)
	var names=["Ultima comandă","Omul din cameră","Noul proprietar","Hanul nu te lasă"]
	var lines=["Ai ieșit înainte de zori. Sub talpă ai găsit o carte cu fața în jos. N-ai întors-o.","Omul a ieșit prin ușă. De jos nu se mai aude decât o palmă lovind lemnul. În registru, cele două nume s-au lipit.","Tu ții registrul acum. Primul călător care bate în poartă are chipul tău.","Ai ieșit din han. Ai străbătut drumul de țară. Când ai aprins chibritul, ai văzut că ești tot în prag."]
	commit()
	panel(names[i],lines[i],[["Mai stau în han",leave],["Meniu",title_screen]],"FINAL   ◆   %d / 4"%data.ending.size(),"res://Han/Cheie.png" if i==1 else "res://Tarot/22-ultimul-tramvai.png")

func hide_bottle():
	if display<0:return
	var b=bottles[display]
	b.position=basepos[display]
	b.rotation=Vector3.ZERO
	b.scale=Vector3.ONE*.866
	display=-1

func catalogue(n):
	hide_bottle()
	room.get_node("Cheia").hide()
	idx=posmod(n,16)
	display=idx
	var b=bottles[idx]
	b.global_transform=cam.global_transform.translated_local(Vector3(-.38,-.248,-1.092))
	b.rotation=Vector3(0,0,0)
	b.scale=Vector3.ONE*1.41
	var owned=data.unlocked.has(idx)
	var price=drink_price(idx)
	var label="Servește la masă" if owned else "Deblochează   ·   %d lei"%price
	if data.drink==idx:label="La masă acum"
	panel(DRINKS[idx],"%s\nToate ceștile sunt verzi. Sticla aleasă schimbă miza cu până la %d puncte."%[TITLES[idx],potency(idx)],[[label,drink_buy,data.drink==idx or (not owned and price>data.coins)],["‹    Sticla precedentă",catalogue.bind(idx-1)],["Sticla următoare    ›",catalogue.bind(idx+1)],["Înapoi la Purcar",ancuta]],"PIVNIȚĂ     %02d / 16"%(idx+1),"res://Tarot/11-picatura-de-bora.png")

func drink_price(i):
	return ceili(COST[i]*(.75 if data.active==1 else 1.0))
func potency(i):
	return 4+(i*7)%17

func drink_buy():
	var price=drink_price(idx)
	if not data.unlocked.has(idx):
		if data.coins<price:return
		data.coins-=price
		data.unlocked.append(idx)
	data.drink=idx
	commit()
	spark(bottles[idx].global_position+Vector3.UP*.17)
	gesture($Oaspeti/Ancuta)
	catalogue(idx)
	sound("ceasca",1)

func spark(p):
	$Sclipire.global_position=p
	$Sclipire.restart()

func sin_page(i):
	idx=i
	var have=data.sins.has(i)
	var active=data.active==i
	var label=("Lasă relicva" if active else "Echipează") if have else "Cumpără   ·   %d lei"%PRICES[i]
	var gated=i>=2 and not have and data.level<i
	var items=[[label,sin_buy,not have and (gated or data.coins<PRICES[i])]]
	if i>=2:
		items.append(["‹    Tabloul precedent",sin_page.bind(2+posmod(i-3,5))])
		items.append(["Tabloul următor    ›",sin_page.bind(2+posmod(i-1,5))])
	items.append(["Înapoi",leave])
	panel(RELICS[i],BONUSES[i]+("\nCere nivelul %d."%i if gated else "\nPoți purta o singură relicvă."),items,"PĂCAT   ◆   "+SINS[i].to_upper(),"res://Tarot/"+ART[i]+".png")

func sin_buy():
	if not data.sins.has(idx):
		if data.coins<PRICES[idx] or (idx>=2 and data.level<idx):return
		data.coins-=PRICES[idx]
		data.sins.append(idx)
	data.active=-1 if data.active==idx else idx
	sound("cheie")
	spark(cam.global_position-cam.global_basis.z*.976)
	commit()
	sin_page(idx)

var quick_cup=false
var table_y=0.0
var tray=[]
var doses=[]
var stacks=[]
var cards_in_play=[]
var last_ranks=[]
var last_suits=[]
var waiting=0.0
var valid=false
var rival_time=0.0
var cue_number=0
var cue_at=0
var final_hand=false
var me=0
var rival=0
var duel_no=0
var bora_round=0
var bora_given=false

func bora_due():
	return not quick_cup and bora_round>0 and duel_no>=bora_round and not bora_given
var extra=false
var shield=false
var reveal=false
var defense=false
var perk=""
var did_see=false
var used_tarot=false
var count_played=0
var challenge_id=0
var cap=100
var cast=0
var strikes=0
var tarot_limit=2
var reveal_idx=-1
var next_drink=false
var duel_elapsed=0.0
var ante=0
var vanish_tweens=[]
const TESTS=["Mâna clasică","Ticăitul ceasului","Ceașca plină","Stingerea"]
const RULES=["Pereche sau hamburger. Lovește masa înaintea adversarului.","Adversarul reacționează cu 100 ms mai repede.","O băutură tare primește încă 10 puncte de risc.","Lumina se stinge încet. Se joacă până la 85 în loc de 100."]

func preload_cards():
	for node in room.get_children():
		if str(node.name).begins_with("07"):tray.append(node)
	tray.sort_custom(func(a,b):return a.position.x<b.position.x)
	table_y=tray[0].position.y
	for cup in tray:
		for part in cup.mesh.get_surface_count():
			var m=cup.mesh.surface_get_material(part)
			if m and m.resource_name.contains("Lichid"):
				var tint=m.duplicate()
				tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				tint.albedo_color=Color(.29,.83,.135)
				tint.emission_enabled=false
				cup.set_surface_override_material(part,tint)
	for j in 3:
		var obj=tray[j].duplicate()
		room.add_child(obj)
		obj.hide()
		tray.append(obj)
	for rank in ["A","2","3","4","5","6","7","8","9","10","J","Q","K"]:
		var suits=[]
		for suit in ["pica","cupa","trefla","caro"]:
			suits.append(load("res://Joc/"+suit+"-"+rank+".png"))
		stacks.append(suits)
	cards_in_play=[cards.get_node("Prima"),cards.get_node("A doua"),cards.get_node("Ultima")]

func cup_count():
	return 3+int(data.level>=3)+int(data.level>=6)+int(data.level>=10)
func redraw_tray(n):
	for i in tray.size():
		var b=tray[i]
		b.visible=i<n
		b.position.y=table_y
		b.position.x=(i-(n-1)*.5)*(.17 if n<=4 else .143)
		b.position.z=.087+.044*absf(b.position.x)
func challenge():
	challenge_id=posmod(data.streak+data.losses,4)
	challenge_page()
func challenge_page():
	var cost=0 if data.active==5 else 4
	panel(TESTS[challenge_id],RULES[challenge_id]+"\nCând ultimele două cărți coincid sau prima e egală cu a treia, dă click. Câștigătorul alege primul.",[["Bat palma   ·   %d cești"%cup_count(),begin.bind(false)],["Altă provocare   ·   %d lei"%cost,reroll_challenge,data.coins<cost],["Înapoi",purcar]],"PROVOCARE  ·  "+opponent.to_upper(),"res://Tarot/19-manusa.png")

func reroll_challenge():
	var cost=0 if data.active==5 else 4
	if data.coins<cost:return
	data.coins-=cost
	challenge_id=(challenge_id+1)%4
	commit()
	challenge_page()

func begin(quick:bool):
	if camera_tween:camera_tween.kill()
	hud.get_node("Benzi").hide()
	meter.show()
	player_badge.show()
	game_view=true
	quick_cup=quick
	shield=false
	extra=false
	reveal=false
	perk=""
	me=0
	rival=14 if not quick and seats[0]==3 else 0
	bora_round=randi_range(1,3) if rival>0 else 0
	bora_given=false
	duel_no=0
	used_tarot=false
	final_hand=false
	cap=85 if not quick and challenge_id==3 else 100
	return_spot=cam.global_transform
	mode="transition"
	dialog.hide()
	idle(actor)
	serve()
	if not skip_sound:$Muzica.seek(0 if quick else 47.8)
	refresh_meter()
	var tw=look_at_point(Vector3(0,1.495,1.58),Vector3(0,1.135,.009),44.0,.48)
	await tw.finished
	if quick:
		make_tray()
		choose_cup()
	else:new_hand()

func refresh_meter():
	meter.get_node("Text").text="TU   %d / %d        ◆        %s   %d / %d"%[me,cap,opponent.to_upper(),rival,cap]
	for j in 2:
		var bar=hud.get_node("Masuri").get_child(j)
		bar.max_value=cap
		create_tween().tween_property(bar,"value",float([me,rival][j]),.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func new_hand():
	duel_no+=1
	if duel_no>1:serve()
	cast=0
	shield=false
	extra=false
	reveal=false
	did_see=false
	perk=""
	make_tray()
	slap_round()

func make_tray():
	var n=cup_count()
	redraw_tray(n)
	doses=[]
	for i in n:
		doses.append(0 if i<ceili(n/3.0) else mini(77,20+randi_range(0,15)+potency(data.drink)+mini(13,data.streak*2)+(10 if challenge_id==2 and not quick_cup else 0)))
	doses.shuffle()
	reveal_idx=doses.find(0)

func slap_round():
	dialog.hide()
	picks.hide()
	cards.show()
	mode="slap"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	say("Click sau Space   ·   Lovește pe  7 – 7  sau  7 – A – 7",15)
	last_ranks=[]
	last_suits=[]
	valid=false
	cue_number=0
	cue_at=randi_range(3,6)
	waiting=.74
	for o in cards_in_play:o.hide()
	cards.get_node("Pista/Regula").text="ULTIMA PALMĂ" if final_hand else "MÂNA  %02d    ·    PERECHE SAU HAMBURGER"%duel_no

func deal_tick(dt):
	waiting-=dt
	if waiting>0:return
	if valid:
		finish_slap(false)
		return
	var rank=randi()%13
	if cue_number+1==cue_at:rank=last_ranks.pick_random() if last_ranks.size()<2 else last_ranks[last_ranks.size()-randi_range(1,2)]
	else:
		while last_ranks.has(rank):rank=randi()%13
	var suit=randi()%4
	while last_suits.has(suit):suit=randi()%4
	last_ranks.append(rank)
	last_suits.append(suit)
	if last_ranks.size()>3:
		last_ranks.pop_front()
		last_suits.pop_front()
	cue_number+=1
	valid=last_ranks.size()>1 and (last_ranks[-1]==last_ranks[-2] or (last_ranks.size()==3 and last_ranks[0]==last_ranks[2]))
	for i in last_ranks.size():
		var o=cards_in_play[i]
		o.show()
		o.texture=stacks[last_ranks[i]][last_suits[i]]
	var newest=cards_in_play[last_ranks.size()-1]
	newest.scale=Vector2(.71,.71)
	create_tween().tween_property(newest,"scale",Vector2.ONE,.116).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sound("carte",0)
	waiting=(maxf(.46,1.04-.046*data.streak)-(.1 if challenge_id==1 else 0)+(.18 if data.active==6 else .0)) if valid else randf_range(.52,.79)

func strike():
	if mode!="slap":return
	if not valid and not final_hand:
		if randi()%2==0:me+=9
		else:data.coins=maxi(0,data.coins-3)
		commit()
		refresh_meter()
	finish_slap(valid)

func finish_slap(won):
	mode="resolution"
	cards.hide()
	say(("Ai prins combinația!" if won else ("Prea devreme! Penalizare." if not valid else opponent+" a fost mai iute.")),1.0)
	if won:gesture(actor,"nervi")
	else:gesture(actor,"palma")
	await get_tree().create_timer(.285).timeout
	sound("palma")
	spark(Vector3(0,.82,.22))
	await get_tree().create_timer(.656).timeout
	if final_hand:
		result(won)
		return
	if me>=cap:
		result(false)
		return
	if not won:
		# Purcar plays a counter. His first cup is picked without knowing all contents.
		var first=randi()%doses.size()
		if data.streak>0 and randf()<.42:first=reveal_idx
		rival+=doses[first]
		doses[first]=-1
		tray[first].hide()
		if data.active==4:rival+=12
		if duel_no%2==0:perk="Atacul lui "+opponent+" adaugă 8 puncte la următoarea ta ceașcă."
		else:perk=opponent+" a ales primul. A primit %d puncte."%rival
		gesture(actor,"ceasca")
		sound("ceasca")
		await get_tree().create_timer(.92).timeout
	else:
		perk="Tu alegi primul. Poți combina două cărți."
		if data.active==3 or data.bonus:
			data.bonus=false
			reveal=true
			commit()
	refresh_meter()
	if rival>=cap:
		result(true)
		return
	tarot_page(won)

var last_win=false
var resume_after_confirm:Callable
func tarot_page(won):
	last_win=won
	var cost=8 if data.active==0 else (3 if data.active==1 else 4)
	var content=perk
	if bora_due():content+="\nBora servește un rând în plus (+12). Mănușa încă te apără."
	if reveal:content+="\nCeașca %d e apă."%(reveal_idx+1) if reveal_idx>=0 and doses[reveal_idx]>=0 else "\n"+opponent+" a luat apa."
	if cast>=2:
		choose_cup()
		return
	var options=[["Ochiul   ·   caut apă",cast_card.bind("eye",won),reveal or did_see],["Pentru doi   ·   două cești",cast_card.bind("extra",won),extra or not won],["Mănușa   ·   apăr 18 puncte",cast_card.bind("shield",won),shield]]
	if won:options.append(["Schimb tava   ·   %d lei"%cost,cast_card.bind("tray",won),data.coins<cost])
	elif data.stories.has("Ion"):options.append(["Bacșișul   ·   +3 lei",cast_card.bind("tip",won),did_see])
	options.append(["Aleg ceașca",choose_cup])
	panel("Tarot   ·   %d / 2"%cast,content,options,"DUPĂ PALMĂ","res://Tarot/18-al-treilea-ochi.png" if reveal else "res://Tarot/19-manusa.png")

func cast_card(action,won):
	cast+=1
	used_tarot=true
	gesture(actor,"tarot")
	match action:
		"eye":
			reveal=true
			did_see=true
		"extra":extra=true
		"shield":shield=true
		"tray":
			data.coins-=8 if data.active==0 else (3 if data.active==1 else 4)
			make_tray()
			reveal=false
		"tip":
			data.coins+=3
			did_see=true
	if won and action=="extra" and data.streak>0 and cast==1 and randf()<.19:
		extra=false
		perk=opponent+" taie dublarea cu Dopul."
	commit()
	tarot_page(won)

func choose_cup():
	mode="transition"
	dialog.hide()
	cards.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var tw=look_at_point(Vector3(0,1.58,1.072),Vector3(0,.839,.164),43,.29)
	await tw.finished
	mode="pour"
	picks.show()
	for i in picks.get_child_count():
		var btn=picks.get_child(i)
		btn.visible=i<doses.size() and doses[i]>=0
		btn.text="APĂ" if i==reveal_idx and reveal and not quick_cup else str(i+1)
	say("Alege o singură ceașcă   ·   Probă fără miză" if quick_cup else "Alege o ceașcă   ·   Apasă pe ea sau pe număr",90)

func pour(i):
	if mode!="pour" or i>=doses.size() or doses[i]<0:return
	mode="resolution"
	picks.hide()
	var special=bora_due()
	if special:
		bora_given=true
		doses[i]+=12
	var mine=maxi(0,doses[i]-(18 if shield else 0))
	if not quick_cup and perk.begins_with("Atacul") and not shield:mine+=8
	me+=mine
	doses[i]=-1
	var cup=tray[i]
	var p=cup.position
	var lift=create_tween()
	lift.tween_property(cup,"position",Vector3(.14,1.267,.684),.29).set_trans(Tween.TRANS_SINE)
	await lift.finished
	sound("ceasca")
	cup.hide()
	cup.position=p
	var answer=0
	var others=[]
	for j in doses.size():
		if doses[j]>=0:others.append(j)
	others.shuffle()
	var count=2 if extra and not quick_cup else (0 if doses.count(-1)>1 else 1)
	for c in mini(others.size(),count):
		var n=others[c]
		answer+=doses[n]
		tray[n].hide()
	rival+=answer
	refresh_meter()
	if count>0:gesture(actor,"ceasca")
	say(("BORA    ·    " if special else "")+"Tu   +%d      ◆      %s   +%d"%[mine,opponent,answer],1.28)
	await look_at_point(Vector3(0,1.495,1.58),Vector3(0,1.135,.009),44,.4).finished
	await get_tree().create_timer(.96).timeout
	redraw_tray(3)
	if quick_cup:
		panel("Noroc!","Ai nimerit %s. Ceașca de probă nu schimbă seria."%("apă" if mine==0 else DRINKS[data.drink]),[["Încă o probă",again],["Mă ridic",leave]],"O CEAȘCĂ")
	elif me>=cap and rival>=cap:
		final_hand=true
		gesture(actor,"ultima")
		say("Amândoi la limită. Ultima palmă decide.",1.36)
		await get_tree().create_timer(1.38).timeout
		slap_round()
	elif me>=cap or rival>=cap:result(me<cap)
	else:
		gesture(actor,"ametit" if rival>60 else "ras")
		panel("Mâna %d"%duel_no,"Tu ai primit %d puncte, %s %d. Primul care ajunge la %d pierde. Dacă ajungeți împreună, decide Ultima palmă."%[mine,opponent,answer,cap],[["Următoarea mână",new_hand],["Abandonez",confirm_leave]],"MASA  ·  "+opponent.to_upper())

func again():
	me=0
	rival=0
	refresh_meter()
	make_tray()
	choose_cup()

func confirm_leave():
	if data.lost:return
	if column.get_node("Titlu").text=="Te ridici?":
		resume_after_confirm.call()
		return
	resume_after_confirm=tarot_page.bind(last_win) if column.get_node("Titlu").text.begins_with("Tarot") else new_hand
	panel("Te ridici?","Dacă abandonezi o provocare începută, se încheie seria.",[["Joc mai departe",resume_after_confirm],["Renunț la serie",result.bind(false)]],"MIZA")

func resolve_stats(won):
	if won:
		data.wins+=1
		data.streak+=1
		data.coins+=22+mini(20,data.streak*2)+(12 if data.active==0 else 0)
		data.level=mini(20,data.level+(2 if data.active==2 and not used_tarot else 1))
	else:
		data.losses+=1
		data.lost=true
		data.streak=0
		data.coins+=4
	me=0
	rival=0
	commit()

func result(won):
	if quick_cup or not game_view:return
	mode="result"
	quick_cup=true
	dialog.hide()
	redraw_tray(3)
	var before=data.coins
	resolve_stats(won)
	refresh_meter()
	if won:
		gesture(actor,"ko")
		spark(Vector3(0,.87,.185))
		panel("Ai câștigat!","Primești %d lei. Seria ta e de %d victorii. %s ține minte."%[data.coins-before,data.streak,opponent],[["Înapoi în han",leave]],"VICTORIE")
	else:
		gesture(actor,"ras")
		say("Ai depășit limita. Seria s-a încheiat.",1.32)
		await get_tree().create_timer(1.21).timeout
		fade.show()
		fade.modulate.a=0
		await create_tween().tween_property(fade,"modulate:a",1,.53).finished
		wake()

func wake():
	seat_guests(data.streak)
	reset_host()
	person=""
	door("Baie",false,true)
	travel_to(Vector3(-12.818,-3.2,2.46),PI/2,-.234)
	fade.show()
	fade.modulate.a=1
	await create_tween().tween_property(fade,"modulate:a",0,.47).finished
	fade.hide()
	say("Te-ai trezit în baie. Privește spre lavoar și apasă E.",8)

func bath():
	data.evidence=true
	commit()
	panel("Oglinda aburită","În abur apare scrisul tău. „Nu lăsa pe nimeni să-ți țină locul.” Ai pierdut seria. Nivelul, banii și obiectele au rămas.",[["Mă spăl și descui ușa",restore_after_loss]],"BECIUL HANULUI","res://Han/Cheie.png")

func restore_after_loss():
	data.lost=false
	commit()
	door("Baie",true)
	travel_to(player.position,-PI/2,-.08)
	say("Ieși pe ușă sau apasă Esc ca să revii la masă.",5)
