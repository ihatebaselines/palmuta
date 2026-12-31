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
const DRINKS=["Țuică","Vișinată","Gin","Coacăzată","Tequila","Kamikaze","Bora","Vin roze","Șpriț","Bombardino","Limoncello","Vodcă","Lime Vodka","Gin roz","Afinată","Absint","Cornată","Pălincă de lună","Mied","Socată","Băutura lui Ian","mestervadász"]
const TITLES=["Pruna de aur","Două vișine","Busola","Ciorchine rubiniu","Agava","Aripile","Vârtejul","Trandafirul","Soarele","Fitilul","Lămâia","Ciocanul lui Thor","Inelul verde","Inima","Ciorchinele","Ochiul","Cornul roșu","Semiluna","Fagurele","Floare de soc","Whiskey de stejar","Plosca vânătorului"]
const COST=[0,12,16,19,22,25,32,14,18,42,26,38,33,45,47,57,62,70,78,88,36,0]
const SINS=["Lăcomia","Avariția","Mândria","Invidia","Mânia","Desfrânarea","Lenea","Clarviziunea","Lăcomia de joc","Paza"]
const RELICS=["Potirul nesățios","Punga negustorului","Oglinda boierului","Ochiul verde","Ciocanul mânios","Inelul roșu","Ceasul oprit","Ochiul lui Petruț","A treia mână","Zaua temniței"]
const PRICES=[18,24,36,45,52,55,61,72,89,97]
const ART=["17-chifla","21-bacsisul","06-cantarul","18-al-treilea-ochi","19-manusa","03-pentru-doi","22-ultimul-tramvai","08-ochiul-de-sticla","12-gemenii","14-dopul"]
var TARGETS={
	"CheieIan":[Vector3(-9.24,-1.774,15.863),1.83,"Cheia de aramă"],
	"GeamHan":[Vector3(2.49,1.687,3.257),2.02,"Geamul interzis"],
	"GeamBaie":[Vector3(-13.978,-1.471,-.957),1.83,"Geamul din baie"],
	"Lada":[Vector3(2.78,1.31,-2.83),2.22,"Lada de tarot  ·  Îmbunătățiri"],
	"Bora":[Vector3(6.14,1.31,-1.019),2.28,"Vorbește"],
	"Ochi":[Vector3(-7.474,-1.97,8.818),1.85,"Ochiul verde"],
	"Ciocan":[Vector3(-12.94,-1.977,13.22),1.66,"Ciocanul mânios"],
	"Inel":[Vector3(11.135,4.89,-13.417),1.7,"Inelul roșu"],
	"Taraf":[Vector3(-11,-1.59,16.48),3.12,"B&G  ·  Luca și Guzu"],
	"Dop":[Vector3(-7,-1.96,17.55),2.02,"Apasă pe soarele sculptat"],
	"Arhiva":[Vector3(-10.5,5.04,-17.71),1.96,"Apasă pe ochiul sculptat"],
	"Rezerva":[Vector3(-15,-1.82,17.27),2.59,"Deschide rezerva hanului"],
	"Aur":[Vector3(-7,-2.09,21.13),2.04,"Caută în tezaur"],
	"Carte":[Vector3(-10.5,4.52,-20.64),2.06,"Citește registrul"],
	"Liber":[Vector3(-14.18,-1.79,16.14),1.96,"Petruț  ·  Fostul prizonier"],
	"Purcar":[Vector3(0,1.31,-.555),2.64,"Joacă Pălmuța"],
	"Ancuta":[Vector3(.709,1.53,-2.61),2.16,"Purcar  ·  Bar"],
	"Ion":[Vector3(-3.39,1.26,.82),2.27,"Vorbește"],
	"Vasile":[Vector3(3.399,1.25,.38),2.3,"Vorbește"],
	"Poarta":[Vector3(0,1.58,8.29),1.81,"Plec din han"],
	"Funie":[Vector3(6.36,1.83,5.857),1.54,"Privește funia"],
	"Cișmea":[Vector3(-2.836,1.42,-1.815),1.485,"Robinetul de la bar"],
	"Stairs":[Vector3(-7.85,1.25,1.4),1.71,"Etaj  ·  Camere"],
	"Down":[Vector3(-4,1.58,2.46),1.65,"Beci  ·  Pivniță"],
	"Zavor":[Vector3(-12.025,5.16,-.83),1.88,"Privește prin vizetă"],
	"Baie":[Vector3(-12.032,-1.69,2.46),2.1,"Baie"],
	"UsaDoi":[Vector3(-7.5,5.16,-8.4),1.7,"Camera 2"],
	"Potir":[Vector3(-3.865,4.87,-13.46),2.14,"Potirul nesățios"],
	"Punga":[Vector3(-6.865,4.83,-13.46),2.18,"Punga negustorului"],
	"Pivnita":[Vector3(-11.8,-1.57,5.63),2.14,"Ceasul oprit"],
	"Intrare":[Vector3(0,1.55,3.55),1.68,"Ușa hanului"],
	"Lavoar":[Vector3(-14,-2.09,2.46),1.51,"Spală-te pe față"],
	"Martor":[Vector3(-13.107,5.15,-.83),1.31,"Necunoscutul"]}
const SAVE_PATH="user://hanul_1.cfg"
var profile=SAVE_PATH
const NEW={"route_version":2,"pages":[],"elo":1200,"chess":[],"rest":false,"alcohol":0,"night_cap":80,"special_run":false,"shots":0,"bronze":false,"vow":0,"paintings":{},"hard":false,"debt":0,"day":0,"level":1,"coins":52,"streak":0,"losses":0,"sins":[],"unlocked":[0,1,11],"stories":[],"keys":[],"ending":[],"drink":0,"slots":2,"chats":{},"previous_topic":-1,"sin_levels":{},"card_levels":{},"bonus":false,"lost":false,"seen":false,"told":false,"wins":0,"evidence":false}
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

var velvet
var tv
var upper
var bar
func _ready():
	test_mode=OS.get_environment("PALMUTA_TEST")=="1"
	save_enabled=not test_mode
	setup_world()
	for k in 8:
		var x=-10.5+3*k
		var side=1. if k%2==0 else -1.
		var nr=str(k+1)
		TARGETS["Pat"+nr]=[Vector3(x+.851*side,4.35,-[10.37,10.64,11.63,10.916,11.252,10.457,10.64,11.42][k]),2.16,"Dormi până dimineață"]
		TARGETS["Salt"+nr]=[Vector3(x-.37,5.452,-17.638) if k else Vector3(-11.85,5.489,-16.44),2.29,"Geamul băii   ·   "+nr]
		TARGETS["Tablou"+nr]=[Vector3(x-1.392*side,5.414,-11.59),2.15,"Examinează pictura"]
		TARGETS["Dus"+nr]=[Vector3(x-.74,5.02,-14.),1.92,"Baia  "+nr]
		TARGETS["UsaDoi" if k==1 else "Usa"+nr]=[Vector3(x,5.04,-8.4),2.11,"Camera  "+nr]

	world_outdoors()
	setup_escape()
	preload("res://Han/iarna.gd").decorate(self)
	if save_enabled and FileAccess.file_exists("user://ales.txt"):
		slot=clampi(int(FileAccess.get_file_as_string("user://ales.txt")),1,3)
		profile=slot_path(slot)
	read_save()
	if save_enabled and slot==1 and not FileAccess.file_exists(profile) and data.seen:commit()
	menu.get_node("Urmarire").pressed.connect(replay)
	menu.get_node("Probe").pressed.connect(test_fx.bind(true))
	menu.get_node("Finaluri").pressed.connect(gallery_open.bind(true))
	for key in ["Start","Rapid","Nou","Inchide","Urmarire"]:
		var button=menu.get_node(key)
		button.pivot_offset=button.size*.5
		button.mouse_entered.connect(highlight.bind(button,true))
		button.mouse_exited.connect(highlight.bind(button,false))
	for i in 6:theatre.get_node('Aleg').get_child(i).pressed.connect(select.bind(i))
	for i in buttons.size():buttons[i].pressed.connect(select.bind(i))
	for i in picks.get_child_count():picks.get_child(i).pressed.connect(request_cup.bind(i))
	menu.get_node("Nou").pressed.connect(slot_menu.bind("new"))
	menu.get_node("Salvari").pressed.connect(slot_menu.bind("load"))
	menu.get_node("Start").pressed.connect(start.bind(false))
	menu.get_node("Rapid").pressed.connect(start.bind(true))
	menu.get_node("Inchide").pressed.connect(get_tree().quit)
	prompt.pressed.connect(use)
	restore_doors()
	sync_prison()
	preload_cards()
	table_setup()
	table_fx=preload("res://Han/sigilii.gd").new()
	table_fx.setup(self)
	place_secrets()
	var test_button=menu.get_node("Probe").duplicate(0)
	test_button.name="ProbaF9"
	menu.add_child(test_button)
	test_button.position.y-=108
	test_button.text="Beat la maximum   ·   F9"
	test_button.pressed.connect(dizzy_mode)
	velvet=preload("res://Han/catifea.gd").new()
	velvet.setup(self)
	tv=preload("res://Han/televizor.gd").new()
	add_child(tv)
	tv.setup(self)
	upper=preload("res://Han/File/odaie.gd").new()
	add_child(upper)
	upper.setup(self)
	bar=preload("res://Han/tejghea.gd").new()
	bar.setup(self)
	title_screen()

func restore_doors():
	for key in doors:
		if key.begins_with("Usa") or key.begins_with("Dus"):door(key,false,true)
	sync_oath()
	if data.vow!=2 and data.keys.has("opened_UsaDoi"):door("UsaDoi",true,true)
	for k in ["Zavor","Arhiva","Dop"]:
		if k=="Arhiva" and data.vow==1:continue
		if data.keys.has("opened_"+k):door(k,true,true)

func read_save():
	var c=ConfigFile.new()
	var source=profile
	if save_enabled and profile==SAVE_PATH and not FileAccess.file_exists(source):
		source=OS.get_user_data_dir().get_base_dir().path_join("Pălmuța · Hanul Ancuței/hanul_1.cfg")
	if save_enabled and c.load(source)==OK:
		for k in NEW:
			if not c.has_section_key("han",k):continue
			var v=c.get_value("han",k)
			if typeof(v)==typeof(data[k]):data[k]=v
	data.level=clampi(data.level,1,20)
	data.drink=clampi(data.drink,0,DRINKS.size()-1)
	if not c.has_section_key("han","day"):data.day=maxi(0,data.streak)
	for id in NEW.unlocked:
		if id not in data.unlocked:data.unlocked.append(id)
	if data.lost:
		data.drink=0
		data.unlocked=NEW.unlocked.duplicate()
	# Old day 4 is a completed Bora run. Day 3 is the free slot before him.
	if c.get_value("han","route_version",1)<2 and data.day==4:data.day=ORDER.size()
	data.route_version=2
	data.day=clampi(data.day,0,ORDER.size())
	if data.day<=ORDER.find(6):data.unlocked.erase(21)
	data.debt=clampi(data.debt,0,85)
	if data.lost:
		data.day=0
		data.debt=0
	Book.prepare(data)
	data.rest=data.rest and data.day in [1,2,3,4]
	data.night_cap=clampi(data.night_cap,15,115)
	data.alcohol=clampi(data.alcohol,0,data.night_cap-1)

func commit():
	if save_enabled:
		var cfg=ConfigFile.new()
		for k in data:cfg.set_value("han",k,data[k])
		if cfg.save(profile)!=OK:say("Salvarea nu a putut fi scrisă.",4)
	refresh()

func refresh():
	var night=mini(ORDER.size(),current_day()+1)
	hud.get_node("Stat/Linie/Info").text="NIVEL  %d    ◆    %d LEI\nSERIE  %d     ·     ZIUA  %d"%[data.level,data.coins,data.streak,night]
	var coin=hud.get_node("Bani")
	if money_before>=0 and money_before!=data.coins and mode!="menu" and mode!="intro":
		if coin_anim:coin_anim.kill()
		coin.text="%+d LEI"%(data.coins-money_before)
		coin.show()
		coin.modulate=Color(.66,1,.46) if data.coins>money_before else Color(1,.53,.42)
		coin_anim=create_tween()
		coin_anim.tween_property(coin,"position:y",28.,.27).from(61.)
		coin_anim.tween_interval(1.05)
		coin_anim.tween_property(coin,"modulate:a",0.,.3)
		coin_anim.tween_callback(coin.hide)
	money_before=data.coins
	menu.get_node("Salvari").text="Salvări"
	menu.get_node("Jos").text=("Greu" if data.hard else "Ușor")+"  ·  "+("După Bora" if data.day==ORDER.size() else "Ziua %d   ·   %s"%[night,CAST_NAMES[ORDER[current_day()]]])
	if not data.seen:menu.get_node("Jos").text="F8   Finaluri       ·       F9   Amețeală"
	menu.get_node("Start").text="Trezește-te în beci" if data.lost else ("Continuă" if data.seen else "Începe seara")
	menu.get_node("Rapid").disabled=data.lost
	menu.get_node("Urmarire").disabled=data.lost
	if not game_view:
		if data.rest or data.alcohol>0:
			meter.get_node("Text").text=("PROBĂ  F7" if test_day>=0 else ("PROBĂ  F9" if dizzy_test else ("CAUTĂ UN PAT" if data.rest else "ÎN HAN")))+"    ◆    %d / %d"%[data.alcohol,data.night_cap]
			return
		meter.get_node("Text").text=DRINKS[data.drink]+"  ◆  Tarot %s  ·  Păcate %d"%[capacity(),data.sins.size()]

func say(msg:String,dur:=3.0):
	toast.visible=not msg.is_empty()
	toast.get_node("Text").text=msg
	var split=back_button.visible and mode in ["aim","pour"]
	var f=toast.get_node("Text").get_theme_font("font")
	var limit=minf(878. if split else 910.,ceilf(f.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)+68.)
	var width=minf(hud.size.x-32,limit)
	var block_size=f.get_multiline_string_size(msg,HORIZONTAL_ALIGNMENT_CENTER,width-36,16)
	toast.size=Vector2(width,maxf(50,ceilf(block_size.y)+20))
	toast.position.x=minf(925.-toast.size.x,(hud.size.x-toast.size.x)*.5) if split else (hud.size.x-toast.size.x)*.5
	toast.position.y=hud.size.y-toast.size.y-24
	message_time=dur

var hover_tweens={}
func highlight(b,on):
	if hover_tweens.has(b):hover_tweens[b].kill()
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	hover_tweens[b]=tw
	tw.tween_property(b,"scale",Vector2.ONE*(1.019 if on and not b.disabled else 1.0),.19)
	tw.tween_property(b,"self_modulate",Color(1.04,1.03,1.04) if on and not b.disabled else Color.WHITE,.19)
	if on and not b.disabled:sound("carte",-18)

func title_screen():
	if game_confirm:velvet.page_fx.flip(true)
	reset_props()
	if dizzy_test or test_day>=0:
		practice_home=true
		leave_test()
		return
	chat_stop()
	game_view=false
	cinematic=false
	meter.hide()
	quiet_table()
	if secret_fight:set_arena(false)
	score("Ulcioare")
	seat_guests(current_day())
	reset_host()
	game_confirm=false
	if doors.Baie:door("Baie",false,true)
	mode="menu"
	menu.show()
	velvet.page("main")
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
var slot=1
var next_slot=1
var slot_dir="user://"
func slot_path(i):
	return slot_dir.path_join("hanul_%d.cfg"%i)
func use_slot(i):
	slot=i
	profile=slot_path(i)
	if save_enabled:
		var file=FileAccess.open(slot_dir.path_join("ales.txt"),FileAccess.WRITE)
		if file:
			file.store_string(str(slot))
			file.close()
func load_slot(i):
	if save_enabled and not FileAccess.file_exists(slot_path(i)):return
	use_slot(i)
	data=NEW.duplicate(true)
	read_save()
	for k in ["UsaDoi","Zavor","Baie","Dop","Arhiva"]:door(k,false,true)
	restore_doors()
	sync_prison()
	me=0
	rival=0
	money_before=-1
	title_screen()
func slot_label(i):
	var file=ConfigFile.new()
	if file.load(slot_path(i))!=OK:return "Loc %d    ·    liber"%i
	return "%d  ·  %s  ·  Ziua %d  ·  Nivel %d"%[i,"Greu" if file.get_value("han","hard",false) else "Ușor",clampi(file.get_value("han","day",0)+1-int(file.get_value("han","rest",false)),1,ORDER.size()),file.get_value("han","level",1)]
func slot_menu(kind="load"):
	velvet.page_fx.flip()
	game_confirm=true
	menu.hide()
	dialog.hide()
	var opts=[]
	for i in range(1,4):
		var exists=FileAccess.file_exists(slot_path(i))
		var action=load_slot.bind(i)
		if kind=="new":action=confirm_game.bind(i)
		if kind=="copy":action=copy_to.bind(i)
		opts.append([slot_label(i),action,(kind=="copy" and (exists or i==slot)) or (kind=="load" and not exists)])
	if kind=="load":
		opts.append(["Copiază partida %d"%slot,slot_menu.bind("copy"),not FileAccess.file_exists(profile)])
	opts.append(["Înapoi",title_screen])
	var hint="Alege partida pe care vrei s-o continui."
	if kind=="copy":hint="Alege un loc liber. Copia devine partida activă."
	if kind=="new":hint="Alege locul pentru noua partidă. Confirmi când alegi dificultatea."
	panel({"new":"Joc nou","copy":"Copiază","load":"Salvări"}[kind],hint,opts,"SALVARE ACTIVĂ  ◆  %d"%slot)
func copy_to(i):
	if FileAccess.file_exists(slot_path(i)) or not FileAccess.file_exists(profile):return
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(profile),ProjectSettings.globalize_path(slot_path(i)))!=OK:
		say("Nu am putut face copia.",3)
		return
	load_slot(i)
	slot_menu("load")

func confirm_game(i=1):
	velvet.page_fx.flip()
	next_slot=i
	cam.position=Vector3(.32,1.3,1.06)
	cam.look_at(Vector3(.413,1.151,-.558))
	menu.hide()
	game_confirm=true
	panel("Joc nou","Pierzi? Înapoi la Matei. Păstrezi nivelul și banii. Pe ușor păstrezi și păcatele și îmbunătățirile. Păstrez o copie înainte să înlocuiesc salvarea.",[["Ușor   ·   joc nou",fresh_game.bind(false)],["Greu   ·   joc nou",fresh_game.bind(true)],["Revăd doar filmul",replay,data.lost],["Înapoi",title_screen]],"LOC %d   ◆   ALEGE DIFICULTATEA"%next_slot,"res://Han/Cheie.png")

func replay():
	game_confirm=false
	dialog.hide()
	data.seen=false
	start(false)

func fresh_game(hard=false):
	if save_enabled and FileAccess.file_exists(slot_path(next_slot)):
		var copy=slot_dir.path_join("copie_%d_%d_%d.cfg"%[next_slot,int(Time.get_unix_time_from_system()),Time.get_ticks_msec()])
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(slot_path(next_slot)),ProjectSettings.globalize_path(copy))!=OK:
			say("Nu am putut păstra copia. Salvarea este intactă.",4)
			return
	use_slot(next_slot)
	money_before=-1
	data=NEW.duplicate(true)
	data.hard=hard
	seat_guests(0)
	for k in ["UsaDoi","Zavor","Baie","Dop","Arhiva"]:door(k,false,true)
	sync_prison()
	restore_doors()
	play_room("Hanul")
	me=0
	rival=0
	hide_bottle()
	commit()
	replay()

func start(quick:bool):
	velvet.page_fx.flip()
	if velvet.screen=="player":velvet.page("main")
	seat_guests(current_day())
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
		score("Semn")
		$Exterior/Vant.play()
	door("Poarta",false,true)
	door("Intrare",false,true)
	mode="intro"
	intro=-16.42
	seat_guests(0)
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
	for n in ["Ulita","Drumul","Codrul","Garduri","Case"]:
		weather.append(room.get_node(n))
	night(false)

func night(active):
	for n in weather:n.visible=active
	for n in actors:n.hide()
	$Exterior/Matei.hide()
	$Exterior.visible=active
	$Exterior/Ploaie.emitting=active
	$Exterior/Unde.emitting=false
	film.set_shader_parameter("ploaie",0.)
	cam.environment=fog if active else null
	$Noapte.light_energy=.33 if active else .12
	$Noapte.rotation=Vector3(-.69,.55 if active else .38,0)
	$Orizont.visible=active
	$Poarta.visible=active
	hud.get_node("Benzi").visible=active
	film.set_shader_parameter("ceata",0.)
	film.set_shader_parameter("vinieta",.48 if active else .27)

func stranger(_z):
	var p=$Exterior/Matei
	var seen=intro>5.42 and intro<9.36
	p.visible=seen
	$Exterior/Raza.visible=seen
	$Exterior/Dos.visible=seen
	if not seen:return
	var zz=42.61-(intro-5.31)*2.22
	var stride=(intro-5.42)*12.
	p.position=Vector3(road(zz)+.048*sin(stride*PI/3),.015+.025*sin(stride*TAU/3),zz)
	p.frame=int(stride)%6
	var pulse=exp(-pow((intro-6.952)*16,2))+.4*exp(-pow((intro-7.194)*13,2))
	p.modulate=Color(.73,.74,.85).lerp(Color(1.37,1.42,1.72),pulse)
	$Exterior/Raza.position=p.position+Vector3(.51,.78+.13*sin(stride*PI/3),-.12)
	$Exterior/Raza.light_energy=1.28+.112*sin(intro*11.3)
	$Exterior/Dos.position=p.position+Vector3(.68,1.541,1.572)

func road(z:float):
	return (.68*sin((z-11)*.19)+.65*sin((z-12)*.36))*smoothstep(11.,12.8,z)

const OPENING=[
	[0.0,"Matei    ·    Mai ții minte când jucam fotbal american în curte la Robi?", "vorba"],
	[3.95,"Tu    ·    Tu țipai «touchdown» și câinele lui fugea cu mingea!","ras"],
	[7.93,"Matei    ·    Băiatu’, dă-mi și mie o țigară.","gest"],
	[10.56,"Tu    ·    Le-ai uitat și ieri. Iar mi-ai cusut pachetul?","asteptare"],
	[13.33,"Matei    ·    Ai mai zis asta o dată. Stai! Uită-te la dată!","nervi"]]
func prologue(k):
	var shot=$Exterior/LaDrum
	shot.show()
	var elapsed=k+16.42
	var zoom=smoothstep(12.88,15.92,elapsed)
	var shift=smoothstep(7.21,8.48,elapsed)
	var px=road(47)
	player.position=Vector3(px,0,47)
	shot.position=Vector3(px+.11,1.321,45.46+.15*zoom)
	cam.position=Vector3(px-.086+.11*shift,1.569+.009*sin(t*2.7),47)
	cam.look_at(Vector3(px+.104,1.457,45.46))
	cam.fov=52.-7.*shift-10.*zoom
	fog.fog_density=.039
	fog.ambient_light_energy=.42
	$Exterior/Ploaie.position=Vector3(px,6.45,47)
	$Exterior/Unde.position=Vector3(px,0,46)
	$Exterior/Lumanare.position=Vector3(px-.42,1.161,46.38)
	$Exterior/Lumanare.light_energy=1.13+zoom*.75
	film.set_shader_parameter("ploaie",.76)
	film.set_shader_parameter("ceata",maxf(1.-elapsed,0.)+smoothstep(15.85,16.42,elapsed))
	$Muzica.volume_db=-17 if songs and not mute else -65
	var line=0
	for i in OPENING.size():
		if elapsed>=OPENING[i][0]:line=i
	if line!=last_intro_line:
		last_intro_line=line
		hud.get_node("Benzi/Sub").text=OPENING[line][1]
		hud.get_node("Benzi/Pas").show()
		gesture(shot,OPENING[line][2])
		if line%2==0:mutter("Matei")
		if line==4:accent(1,2)

var stopping=false
func intercept(k):
	if k<24.15:return
	if k>=30.16:
		if stopping:reset_intercept()
		return
	var turn=smoothstep(24.15,24.76,k)
	var depart=smoothstep(28.52,30.16,k)
	if not stopping:
		stopping=true
		if serving:serving.kill()
		host.play("gest")
		$LaUsa.play("nervi")
	$LaUsa.show()
	$LaUsa.position=Vector3(.32-.2*depart,1.293,4.35-1.11*turn)
	host.position=Vector3(-1.72+1.548*smoothstep(24.22,25.17,k),1.31,2.699-.24*depart)
	cam.position=Vector3(-.42+.41*depart,1.46,1.462)
	cam.look_at(Vector3(.048+.21*depart,1.433,2.91))
	cam.fov=52.-6.3*smoothstep(25.28,27.88,k)
	if k>26.9 and $LaUsa.animation=="nervi":$LaUsa.play("vorba")
	if k>27.49 and host.animation!="vorba":host.play("vorba")
	actor.hide()
func reset_intercept():
	stopping=false
	$LaUsa.hide()
	actor.show()
	reset_host()
func travel(dt):
	var prev=intro
	intro+=dt
	var k=intro
	if k<0:
		prologue(k)
		return
	if prev<0:
		$Exterior/LaDrum.hide()
		$Muzica.volume_db=-65
		if not mute and not skip_sound:
			$Fuga.stream=preload("res://Sunete/Panda.ogg")
			$Fuga.play(maxf(0,k))
	if seats[0]==2:actor.visible=k>=27.43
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
		fog.ambient_light_energy=.36+.49*l
		$Noapte.light_energy=.35+1.68*l
		$Exterior/Lumanare.position=player.position+Vector3(.351,1.16,-.317)
		$Exterior/Lumanare.light_energy=(.27+.035*sin(k*12.61))*(1-smoothstep(12.74,14.63,k))
		stranger(z)
		$Exterior/Ploaie.position=Vector3(home+.47,6.45,maxf(z-.58,19.3))
		$Exterior/Unde.position=Vector3(home,.011,maxf(z,17.9))
		film.set_shader_parameter("ploaie",(1.-smoothstep(19.35,20.33,k))*(.8+.3*l))
		film.set_shader_parameter("vant",sin(k*.59)*1.24-y*1.2)
		$Fuga.volume_db=-7 if songs else -65
	if prev<6.38 and k>=6.38:mutter("Matei")
	if prev<11.2 and k>=11.2:mutter("Matei")
	if prev<24.72 and k>=24.72:mutter("Ancuta")
	if prev<27.91 and k>=27.91:mutter("Ancuta")
	if prev<33. and k>=33.:mutter("Purcar")
	if prev<30.57 and k>=30.57:mutter("Purcar")
	if prev<19.32 and k>=19.32:door("Poarta",true)
	if prev<21.76 and k>=21.76:door("Poarta",false)
	if prev<22.32 and k>=22.32:
		night(false)
		hud.get_node("Benzi").show()
	if prev<22.65 and k>=22.65:door("Intrare",true)
	intercept(k)
	if prev<26.24 and k>=26.24:door("Intrare",false)
	if prev<31.32 and k>=31.32:gesture(actor,"tarot")
	film.set_shader_parameter("ceata",maxf(1.-smoothstep(.0,1.22,k),1.-smoothstep(.0,.325,minf(absf(k-24.15),absf(k-30.16)))))
	var sub=""
	if k>1.23 and k<4.64:sub="D R U M U L    S P R E    H A N"
	elif k>=6.38 and k<7.98:sub="Matei    ·    Bă, stai să vorbim! Ce fugi de mine?!"
	elif k>=11.2 and k<13.75:sub="Matei    ·    E scrisul tău pe pachet! Cum să nu-l știi?"
	elif k>=15.1 and k<16.96:sub="Tu    ·    Dar e datat mâine!"
	elif k>=24.72 and k<27.69:sub="Purcar    ·    Gata, mă! Matei, lasă-l! Îmi spargeți iar ușa?"
	elif k>=27.91 and k<30.39:sub="Purcar    ·    Amândoi la masă! O Pălmuță, să vă calmați."
	elif k>=30.57 and k<32.89 and seats[0]==2:sub="Matei    ·    Bine, Purcar. Dar jucăm pe băute."
	elif k>=30.57 and k<32.89:sub=opponent+"    ·    Lasă-l, Purcar. O să aflu eu ce caută."
	elif k>=33 and k<34.92 and seats[0]==2:sub="Matei    ·    Și vezi că de data asta dai tu prima carte."
	elif k>=33 and k<34.92:sub=opponent+"    ·    Hai, mă. Vino încoace."
	hud.get_node("Benzi/Sub").text=sub
	hud.get_node("Benzi/Pas").visible=k<4.614
	if k>=34.96:finish_intro()

func finish_intro():
	reset_intercept()
	$Exterior/LaDrum.hide()
	seat_guests(current_day())
	night(false)
	$Exterior/Vant.stop()
	$Fuga.stop()
	door("Intrare",false,true)
	door("Poarta",false,true)
	data.seen=true
	if locked_inside():
		back_in_room()
		return
	travel_to(Vector3(0,0,2.49),0,-.106)
	commit()

func travel_to(where:Vector3,angle:float,up:float):
	chat_stop()
	quiet_table()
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
	drift=drink_pressure()
	if mode=="walk":
		move_player()
		focus_world()
	elif mode=="intro":travel(dt)
	elif mode=="menu":title_camera()
	elif mode=="slap":deal_tick(dt)

func _process(dt):
	if game_view and not quick_cup:mind.sync(rival,dt)
	if mode=="fuga":sprint.tick(dt)
	if mode=="film":cutscene.tick(dt)
	dialogue_tick(dt)
	twist=maxf(0.,twist-dt*1.65)
	film.set_shader_parameter("val",twist*[1.,.32,0.][motion])
	film.set_shader_parameter("stil",float(GLASS_STYLE[last_drink]))
	film.set_shader_parameter("ecouri",Vector2(lingering,older))
	film.set_shader_parameter("bezna",float(me)/own_cap if game_view and challenge_id==3 else 0.)
	fx_tick(dt)
	if display>=0:
		bottles[display].global_position=cam.global_transform.translated_local(catalogue_offset(display)).origin
		$PrafMagic.position=bottles[display].global_position+Vector3.UP*(.121 if person=="Ancuta" else .207)
	var pressure=0.0 if mode in ["intro","menu","vis"] or data.lost else (1. if dizzy_test else clampf(.94*alcohol_level()+aftertaste,0.,1.))
	if data.shots>0 and mode not in ["intro","menu","film","vis"]:
		pressure=maxf(pressure,data.shots*(.174 if mode=="fuga" else .256))
		if data.shots==3:
			var pace=t*.37
			film.set_shader_parameter("stil",float(int(pace)%8))
			film.set_shader_parameter("ecouri",Vector2(int(pace+2.)%8,int(pace+5.)%8))
	if mode=="sah":pressure=upper.chess.fog()
	if fx_show:
		pressure=test_amount*.25
		film.set_shader_parameter("stil",float(test_style))
		film.set_shader_parameter("ecouri",Vector2((test_style+1)%8,(test_style+3)%8) if blend_test else Vector2(-1,-1))
	elif mode!="film":pressure*=[1.,.44,0.][motion]
	aftertaste=maxf(0,aftertaste-dt*.063)
	rolls=lerpf(rolls,clampf(pressure,0.,1.),1-exp(-dt*(3.3 if pressure>rolls else 2.45)))
	if mode!="film":film.set_shader_parameter("ameteala",rolls)
	if game_view and duel_set.size()>1 and track_ending():
		duel_set.append(duel_set.pop_front())
		score(duel_set[0])
	mix_audio(dt,game_view)
	if mode=="vis":
		for sound_node in [$HanAudio,$Mister,$Muzica]:sound_node.volume_db=-65.
	sprint.mix_song(dt)
	hud.get_node("Masuri").visible=game_view and meter.visible
	if gallery and mode=="film":meter.hide()
	rule_label.visible=game_view and mode=="slap" and phase=="slap" and challenge_id!=0
	menu.get_node("Blazon").position.y=7.+(sin(t*1.6)*1.6 if motion==0 else 0.)
	if message_time>0:
		message_time-=dt
		if message_time<=0:toast.hide()
	if mode in ["pour","aim"]:
		for i in tray.size():
			var b=picks.get_child(i)
			b.position=cam.unproject_position(tray[i].global_position)+Vector2(0,46)-b.size/2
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
		if k=="Cipri" and not aftermath.guest.visible:continue
		if k=="SomnRobi" and (not aftermath.sleep.visible or absf(player.position.x-7.5)>1.45 or player.position.z> -8.5):continue
		if k=="CadaNicu" and (not aftermath.shower.visible or player.position.z>1.31):continue
		if k=="Pat7" and aftermath.sleep.visible:continue
		if k in ["Purcar","Ion","Vasile","Bora"] and aftermath.absent(seats[["Purcar","Ion","Vasile","Bora"].find(k)]):continue
		if k=="File" and (player.position.y<3.48 or player.position.z< -8.38):continue
		if k=="Sah" and absf(player.position.y)>.25:continue
		if k in ["Televizor","Caseta"] and (not tv.unlocked() or player.position.z>-.42):continue
		if k=="Ion" and seats[1]==2 and tv.unlocked():continue
		if k in ["Jar","Spirt","Soba","Cazan0","Cazan1"]:
			if data.day>0 or data.lost or k==held_item:continue
			if k=="Soba" and held_item!="Spirt":continue
			if k.begins_with("Cazan") and held_item!="Jar":continue
		if k.begins_with("Pat") and (not data.rest or player.position.z> -8.55 or player.position.z< -13.91 or absf(player.position.x-(-10.5+3*(int(k.substr(3))-1)))>=1.5):continue
		if k=="CheieIan" and not road_key.visible:continue
		if k=="GeamHan" and player.position.z>3.32:continue
		if k=="Arhiva" and (locked_inside() or player.position.x> -9. or player.position.z> -14.21):continue
		if k in ["Punga","Potir","Inel"] and (absf(player.position.x-(TARGETS[k][0].x-.635))>1.45 or player.position.z< -13.94):continue
		if k.begins_with("Dus") and absf(player.position.x-(TARGETS[k][0].x+.74))>1.45:continue
		if k.begins_with("Usa") and absf(TARGETS[k][0].x-player.position.x)>1.45:continue
		if k.begins_with("Salt") and (player.position.z> -14.21 or absf(player.position.x-(-10.5+3*(int(k.substr(4))-1)))>=1.5):continue
		if k=="GeamBaie" and player.position.z>1.3:continue
		if k=="Martor" and (not doors.Zavor or data.ending.has(1)):continue
		if k=="Liber" and not data.ending.has(1):continue
		if k in ["Dop","Arhiva"] and doors[k]:continue
		if k=="Carte" and not doors.Arhiva:continue
		if k=="Aur" and not doors.Dop:continue
		if k.begins_with("Tablou") and (absf(TARGETS[k][0].x+1.392*(1 if int(k.substr(6))%2 else -1)-player.position.x)>1.49 or player.position.z> -8.49):continue
		if k=="Bora" and player.position.z>2.65:continue
		if k=="Poarta" and player.position.z<4.:continue
		if k=="Zavor" and doors[k]:continue
		if k=="Funie" and player.position.z<3.65:continue
		if k=="Lavoar" and not doors.Baie and not data.lost:continue
		if k=="Ancuta" and player.position.z>-.35:continue
		if absf(TARGETS[k][0].y-cam.global_position.y)>1.72:continue
		if k=="Purcar" and player.position.z<-.82:continue
		var aim=TARGETS[k][0]-cam.global_position
		var distance=aim.length()
		if distance>TARGETS[k][1]:continue
		var score=-cam.global_basis.z.dot(aim.normalized())-.044*distance
		if k in doors and doors[k] and k!="Poarta":
			# Allow targeting the handle on the fully-open leaf, as well as the doorway.
			var hinge=room.get_node(k)
			var local=Vector3(0,1.3,-1.) if k=="Baie" else Vector3(-.84 if k.begins_with("Dus") else 1.01,1.31,0)
			var moved=hinge.to_global(local)-cam.global_position
			score=maxf(score-.128,-cam.global_basis.z.dot(moved.normalized())-.076*moved.length())
		if score>best:
			best=score
			choice=k
	target=choice
	prompt.visible=target!=""
	if target!="":
		var label=TARGETS[target][2]
		if target in doors and target not in ["Dop","Arhiva","Zavor","Poarta"]:
			label=("Închide  ·  " if doors[target] else "Deschide  ·  ")+label
		if data.vow and target==room_id(data.vow):label="Camera %d   ·   Zălog"%data.vow
		if target.begins_with("Usa") and data.bronze:
			if player.position.z<=-8.831:label="Încuie cu cheia sau folosește ușa"
			elif doors[target]:label="Fă un pas în cameră ca să te încui"
		if target.begins_with("Salt") and locked_inside():label="Sar pe geam"
		if target=="Purcar":label="Masa de joc  ·  Odihnește-te la etaj" if data.rest else "Joacă Pălmuța cu "+opponent
		if target in ["Ion","Vasile","Bora"]:label=seat_name(target)+"  ·  "+label
		prompt.text="[ E ]   "+label

func _unhandled_input(e):
	if mode in ["bar","servire","vis","vise"]:
		bar.handle(e)
		return
	if (mode in ["menu","walk"] or (mode=="dialog" and test_day>=0 and not game_view and not gallery and not fx_show)) and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_F7:
		if mode=="dialog":
			if camera_tween:camera_tween.kill()
			chat_stop()
			table_fx.dismiss()
			quiet_table()
			hide_bottle()
			reset_host()
			travel_to(player.position,yaw,pitch)
		if mode=="menu" and velvet.screen!="main":velvet.page("main")
		bar.test_menu()
		return
	if mode=="menu":
		velvet.nav(e)
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_F9,KEY_F8] and velvet.screen=="player":velvet.page("more")
	var mouse=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var key=e is InputEventKey and e.pressed and not e.echo
	var escape=e.is_action_pressed("ui_cancel")
	if mode=="file":
		upper.puzzles.handle(e)
		return
	if mode=="sah":
		upper.chess.handle(mouse,escape,e.physical_keycode if key else 0,e.position if mouse else Vector2.ZERO)
		return
	if mode=="tv":
		tv.handle(mouse,escape,e.physical_keycode if key else 0)
		return
	if mode=="fuga":
		if escape:sprint.finish()
		elif mouse or (key and e.physical_keycode==KEY_E):sprint.collect()
		elif e is InputEventMouseMotion:sprint.turn(e.screen_relative)
		return
	if fx_show:
		if escape:exit_fx()
		elif key:preview_key(e.physical_keycode)
		return
	if key and e.physical_keycode==KEY_F9 and mode in ["menu","walk"] and not gallery:
		dizzy_mode()
		return
	if key and e.physical_keycode==KEY_F8 and mode in ["menu","walk"] and not game_view:
		gallery_open(mode=="menu")
		return
	if gallery and mode=="dialog" and escape:
		gallery_close()
		return
	if key and e.physical_keycode==KEY_M:
		songs=not songs
		say("Muzică pornită" if songs else "Muzică oprită",1.3)
	if mode=="film":
		if gallery and escape:reel.clear()
		if escape or (key and e.physical_keycode==KEY_SPACE):cutscene.finish()
	elif mode=="intro":
		if escape or (key and e.physical_keycode==KEY_SPACE):finish_intro()
	elif mode=="walk":
		if key and e.physical_keycode==KEY_J:
			open_notes()
			return
		if escape:
			journey()
			return
		if e is InputEventMouseMotion:
			yaw-=e.screen_relative.x*.0021
			pitch=clamp(pitch-e.screen_relative.y*.0021,-1.24,1.22)
		if mouse or (key and e.physical_keycode==KEY_E):use()
	elif mode=="dialog":
		if chatting and (mouse or (key and e.physical_keycode in [KEY_E,KEY_SPACE,KEY_ENTER])):
			chat_next()
			return
		if escape:
			if phase=="overflow":
				if selected>=0:open_hand()
				else:sell_card(-1)
			elif phase=="drink_check":choose_cup()
			elif phase=="empty":challenge_page()
			elif reading.visible or phase=="status":
				if selected>=0 or phase=="status":open_hand()
				elif fan_only:challenge_page()
				else:choose_cup()
			elif game_confirm:
				if velvet.screen=="controls":velvet.end_controls()
				else:title_screen()
			elif game_view and not quick_cup:confirm_leave()
			else:leave()
	elif mode in ["pour","aim"] and escape:cancel_target()
	elif mode in ["pour","aim"] and key and e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_6:
		request_cup(e.physical_keycode-KEY_1)
	elif mode in ["pour","aim"] and mouse:
		for ix in doses.size():
			if doses[ix]>=0 and e.position.distance_to(cam.unproject_position(tray[ix].global_position))<50:
				request_cup(ix)
				break
	elif mode=="slap":
		if key and e.physical_keycode==KEY_F:hand_flip()
		elif (mouse and Rect2(cards.global_position,Vector2(cards.size.x,347)).has_point(e.position)) or (key and e.physical_keycode==KEY_SPACE):strike()

func use():
	if mode=="walk" and target!="":meet(target)

func conversation(k):
	if cinematic or game_view:return
	cinematic=true
	walk_return=cam.global_transform
	var focus=TARGETS[k][0]
	if k=="Purcar":focus.y=1.179
	if k=="Ancuta":focus.y=1.498
	var back=cam.position-focus
	back.y=0
	var center=focus-Vector3.UP*.096
	var eye=focus+back.normalized()*1.62+Vector3.UP*.13
	var aperture=44.
	if k=="Purcar":
		eye=Vector3(.013,1.327,1.107)
		center=Vector3(0,1.101,-.555)
	elif k in ["Zavor","Martor"]:
		eye=Vector3(-12.084,5.216,-.83)
		center=Vector3(-13.184,5.051,-.83)
		aperture=61.
	elif k=="Taraf":
		eye=Vector3(-11,-1.71,13.973)
		center=Vector3(-11,-1.974,16.48)
		aperture=53.
	elif k=="Liber":
		eye=Vector3(-14.18,-1.65,14.58)
		center=Vector3(-14.18,-2.059,16.14)
	elif k=="Lada":
		eye=Vector3(3.003,1.77,-1.46)
		center=Vector3(3.206,1.185,-2.89)
	elif k=="Caseta" or (k=="Ion" and seats[1]==2 and tv.unlocked()):
		eye=Vector3(-.709,1.571,-.97)
		center=Vector3(-.709,1.394,-2.61)
	elif k=="Ancuta":
		eye=Vector3(.709,1.571,-.97)
		center=Vector3(.709,1.394,-2.61)
	camera_tween=look_at_point(eye,center,aperture,.62)
	hud.get_node("Benzi/Sub").text=""
	hud.get_node("Benzi/Pas").hide()
	hud.get_node("Benzi").show()
	player_badge.show()
	meter.hide()

var walk_return=Transform3D.IDENTITY
func visit(k):
	if k=="Cipri":
		person=k
		conversation(k)
		cipri_talk()
		return
	if k in ["SomnRobi","CadaNicu"]:
		aftermath.visit(k)
		return
	if k in ["Sah","File"]:
		upper.approach(k)
		return
	if k=="Televizor":
		tv.zoom()
		return
	if k=="Caseta":
		if seats[1]==2:
			visit("Ion")
			return
		conversation(k)
		person=k
		mutter("Purcar")
		gesture(actor,"ras")
		panel("Matei Ciorbaru","Vezi? Dacă dai banda înapoi, parcă tot eu câștig. Purcar ține degetul pe pauză de-o oră.",[["Despre noaptea trecută",chat_start.bind(2)],[Letter.EVENTS[2][0],witness.bind(2),not thread_ready(2)],["Ce știi de Petruț?",story.bind("Purcar")],["Vă las la film.",leave]],"LA TELEVIZOR",cast_art[2].get_frame_texture("asteptare",0))
		return
	if k in ["Jar","Spirt","Soba","Cazan0","Cazan1"]:
		secret_item(k)
		return
	if k.begins_with("Pat"):
		person=k
		bed_menu(k.substr(3))
		return
	if k=="CheieIan":
		take_pledge()
		return
	if k in ["GeamHan","GeamBaie"] or k.begins_with("Salt"):
		at_window(k)
		return
	if door_action(k):return
	if k.begins_with("Tablou"):
		person=k
		view_art(int(k.substr(6))-1)
		return
	if k in ["Intrare","Baie"] or k.begins_with("Dus") or k.begins_with("Usa"):
		if k=="Baie" and data.lost:
			say("Spală-te la oglindă înainte de a ieși.",2.6)
			return
		if k!="UsaDoi" or "opened_UsaDoi" in data.keys:
			var distance=player.position-TARGETS[k][0]
			if doors[k] and (absf(distance.x) if k=="Baie" else absf(distance.z))<.41:
				say("Fă un pas înapoi ca să închizi ușa.",1.8)
				return
			door(k,not doors[k])
			return
	var noise=["Potir","Punga","Ochi","Ciocan","Inel","Pivnita","Zavor","Lada","Carte","Rezerva","Lavoar"].find(k)
	if noise>=0:sound("Relicva"+str(noise+int(noise>=2)))
	if k in ["Purcar","Ancuta","Vasile","Ion","Bora","Taraf","Liber","Martor","Zavor","Rezerva","Lada"]:conversation(k)
	person=k
	if k in ["Stairs","Down"]:
		say("Urcă pe scări. La stânga, covorul duce la Petruț." if k=="Stairs" else "Coboară. Dacă auzi apă, ești aproape.",3)
		return
	if k in ["Ancuta","Vasile","Ion","Bora"]:gesture($Oaspeti.get_node(k))
	if k=="Zavor":data.told=true
	if k in ["Purcar","Ion","Vasile","Bora","Ancuta","Martor","Zavor","Liber","Taraf"]:mutter(k)
	if k=="Martor":gesture(captive,"cheie")
	match k:
		"Lada":coffer()
		"Purcar":purcar()
		"Ancuta":ancuta()
		"Ion","Vasile","Bora":talk_guest(k)
		"Zavor","Martor":prison()
		"Potir":sin_page(0)
		"Punga":sin_page(1)
		"Pivnita":sin_page(6)
		"Ochi":sin_page(3)
		"Ciocan":sin_page(4)
		"Inel":sin_page(5)
		"Poarta":exit_story()
		"Funie":trace(0)
		"Cișmea":trace(1)
		"UsaDoi":
			if data.keys.has("Avariție"):unlock("UsaDoi")
			else:panel("Avariția","Negustorul a pus un preț pe tot. Chiar și pe povestea lui. Întreabă-l cine vinde cheia.",[["Înapoi",leave]],"CAMERA 2")
		"Taraf":dedicate()
		"Liber":petrut_trade()
		"Rezerva":rare_shelf()
		"Dop","Arhiva":unlock(k)
		"Aur","Carte":secret(k)
		"Lavoar":bath()
	commit()

func panel(title:String,body:String,options:Array,by:="HANUL LUI PURCAR",image:Variant="res://Tarot/00-verso.png"):
	mode="dialog"
	if not game_confirm:player_badge.show()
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
	chat_invite(title,by,options)
	choices=options
	for i in buttons.size():
		var b=buttons[i]
		b.visible=i<choices.size()
		if b.visible:
			b.text=options[i][0]
			b.disabled=options[i].size()>2 and options[i][2]
	if stage_panel(title,body,by):return
	theatre.hide()
	velvet.apply_sheet()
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
	for pass_id in 3:
		if not dialog.visible:return
		var book=dialog.get_meta("on_page",false)
		dialog.size=Vector2(dialog.get_meta("width",419),dialog.get_combined_minimum_size().y)
		dialog.position.x=roundf(hud.size.x*.291-dialog.size.x*.5) if book else hud.size.x-dialog.size.x-32.
		dialog.position.y=roundf((hud.size.y-dialog.size.y)*.5)+(19. if book else (24. if game_view else 12.))
		dialog.pivot_offset=dialog.size*.5
		await get_tree().process_frame

func select(i):
	if mode!="dialog" or i<0 or i>=choices.size() or buttons[i].disabled:return
	theatre.hide()
	table_fx.dismiss()
	var job=choices[i][1]
	sound("carte",-9)
	job.call()

func leave():
	clear_guest()
	chat_stop()
	quiet_table()
	if secret_fight:set_arena(false)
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
	seat_guests(current_day())
	travel_to(player.position,yaw,pitch)
	if data.lost:restore_after_loss()

func journey():
	panel("Jurnalul tău","Băuturi  %d / 22\tPăcate  %d / 13\nPovești  %d / 4\tFinaluri  %d / 10\nVictorii  %d\tÎnfrângeri  %d"%[data.unlocked.size(),data.sins.size()+data.pages.size(),data.stories.size(),data.ending.size(),data.wins,data.losses]+("\n"+ian_hint() if data.shots>0 else ""),[["Continuă",leave],["La camera 1   ·   Somn" if data.rest else "La masa de joc",fast_table,data.lost or locked_inside()],["Muzică   ·   "+("pornită" if songs else "oprită"),volume_toggle],["Șah, povești și probe",side_games],["Meniul principal",title_screen],["Firul roșu   ·   %d / 4    ·    J"%thread_count(),open_notes]],("GREU" if data.hard else "UȘOR")+"   ◆   REZISTENȚĂ %d"%resistance())
func side_games():
	var blocked=locked_inside() or data.lost
	panel("Prin han","Răzvan joacă șah la parter, la fereastra de lângă intrare. vr stă la etaj, pe hol.\nFile câștigate   %d / 3    ·    Șah   %d / 6"%[data.pages.size(),data.chess.size()],[["La Răzvan",side_visit.bind("Sah"),blocked],["La vr",side_visit.bind("File"),blocked],["Testează amețeala",test_fx.bind(false)],["La barul lui Purcar",bar.travel,blocked],["Zile și C1   ·   F7",bar.test_menu],["Înapoi la jurnal",journey]],"PRIN HAN")
func side_visit(k):
	if locked_inside() or data.lost:return
	var spot=upper.SAH if k=="Sah" else upper.BOOK
	travel_to(spot+Vector3(0,0,-2.14),PI,-.21)
	visit(k)
func volume_toggle():
	songs=not songs
	journey()
func fast_table():
	if data.rest:
		go_to_bed()
		return
	if locked_inside():
		back_in_room()
		return
	if doors.Baie:door("Baie",false,true)
	travel_to(Vector3(0,0,1.69),0,-.215)
	visit("Purcar")

func purcar():
	if data.rest:
		rest_prompt()
		return
	if data.day>=ORDER.size():
		var hint="L-am auzit pe Petruț. Ia cheia de la Purcar și caută-l. În stânga lăutarilor ai să vezi un soare."
		if "Petruț_invins" in data.keys:hint="În baia camerei 1 e un ochi pe perete. Adu registrul de acolo la bar. Purcar a uitat să se treacă pe el."
		if "Purcar_invins" in data.keys:hint="Ai jucat și cu hangiul. Ieși pe ușa mare și alege cum se închide noaptea."
		panel("Masa lui Bora",hint,[["O ceașcă de probă",begin.bind(true)],["Mă întorc în han",leave]],"DUPĂ ULTIMA SEARĂ")
		return
	var line="Hai, mă. O ceașcă de probă sau jucăm pe bune?"
	if data.streak>0:line="Ai %d victorii la rând. De aici încolo mă uit și la mâini, și la ochi."%data.streak
	elif data.losses>0:line="Te-ai întors? Ți-am păstrat locul. Am șters și masa."
	if seats[0]==2:line="Tot tu râzi, mă? Bine că ne-a prins Purcar. Hai o Pălmuță pe băute, cum jucam după meci. Cine prinde perechea alege prima ceașcă."
	if seats[0]==3:line="Ți-am păstrat un loc. Eu am început deja. În primele trei mâini, îți pun o Bora. Dacă o nimerești, păstrezi sticla."
	if seats[0]==6:
		gesture(actor,"gest")
		panel(opponent,"A címke szerint víz, de szilvapálinka van benne. Ha legyőzöl, tiéd a mestervadász. Mehet?",[["Încep provocarea",challenge],["Doar o ceașcă",begin.bind(true)],["Ce ai în ploscă?",cipri_talk],["Mă mai plimb",leave]],"ZIUA 4    ◆    MASA DE JOC",cast_art[6].get_frame_texture("asteptare",0))
		return
	gesture(actor,["vorba","vorba","gest","ruga"][seats[0]])
	if seats[0]==1:line="Pe Matei l-ai grăbit. Eu am timp până cântă cocoșul. Vezi că pe aici numără și câinele."
	if seats[0]==0:line="Ai ajuns la a treia zi. Mâine te așteaptă Cipri. Nu te lua după eticheta sticlei."
	panel(opponent,line,[["Doar o ceașcă",begin.bind(true)],["Încep provocarea",challenge],["Cine-i omul de la etaj?",story.bind("Purcar")],["Mă mai plimb",leave]],"ZIUA %d    ◆    MASA DE JOC"%(data.day+1),actor.sprite_frames.get_frame_texture("asteptare",0))

func ancuta():
	clear_guest()
	hide_bottle()
	room.get_node("Cheia").hide()
	gesture(host,"servire")
	var opts=[["Arată-mi sticlele",catalogue.bind(data.drink)],[("Carafa de apă   ·   3 lei" if data.shots else "Băutura lui Ian") if 20 in data.unlocked else "Oferta zilei    ·    1 leu",daily_offer],["Cheile hanului",keys],["Spune-mi de han",story.bind("Ancuta")]]
	if data.day>=ORDER.size():opts[3]=["Ultima datorie",host_debt]
	opts.push_front(["Toarnă-mi ceva   ·   Pahare și amestecuri",bar.open])
	opts.append(["Plec de la bar",leave])
	panel("Purcar","Pentru masă îți vând sticla. Dacă bei aici, poți combina trei sticle într-o ceașcă. Să nu-mi mai ceri să te caut prin pereți.",opts,"HANGIUL",host.sprite_frames.get_frame_texture("gest",1))

func story(k):
	var first=not data.stories.has(k)
	var options=[]
	var txt=""
	var who="Robi" if person=="SomnRobi" else ("Nicu" if person=="CadaNicu" else seat_name(k))
	var pic="00-verso"
	match k:
		"Ion":
			pic="21-bacsisul"
			txt="Un negustor a pus pe masă ultimul ban. L-a câștigat înapoi cu chipul lui Purcar pe ambele fețe. Banul e la mine. Cheia odăii lui e la bar."
			if seats[1]==2 and person!="CadaNicu":
				gesture($Oaspeti/Ion,"gest")
				txt="Pe umăr îi lucește același lup de alamă. Îi picură apă din fular.\n„Ce-ai fugit, mă? Că tot aici ajungeai. Cheia negustorului o are Purcar.”"
			if first:
				data.coins+=8
				txt+="\nAi primit 8 lei."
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
	options.append(["Înapoi",chat_menu])
	options.append(["Închei discuția",leave])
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
	if not data.told:msg+="\nLa etaj, în dreptul camerei 1, caută covorul spre temniță."
	elif not ok:msg+="\nAscultă poveștile de la cele două mese laterale. Seria ta trebuie să ajungă la trei."
	else:msg="Acum știi de ce am păstrat cheia. N-o întoarce decât dacă vrei să afli pe cine ai lăsat la masă."
	panel("Cheile hanului",msg,[["Cheia Avariției   ·   15 lei" if not data.keys.has("Avariție") else "Camera 2  ·  deschisă",buy_key,data.keys.has("Avariție") or data.coins<15 or not data.stories.has("Ion")],["Ia cheia cu ochi" if not data.keys.has("Martor") else "Cheia cu ochi  ·  obținută",get_key,not ok or data.keys.has("Martor")],["Înapoi",ancuta]],"PURCAR","res://Han/Cheie.png")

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
	if not data.keys.has("opened_"+k):data.keys.append("opened_"+k)
	leave()
	commit()

func prison():
	if doors.Zavor:
		gesture(captive,"cheie")
		panel("Petruț","Ține cheia sus, să o văd. A mea încuie, a ta deschide. Dacă le întoarcem deodată, îl auzim pe Bora pentru prima oară cum tace.",[["Îi întind cheia",free_petrut],["Las cheia în buzunar",leave]],"DINCOLO DE UȘĂ","res://Han/Cheie.png")
		return
	var has_key=data.keys.has("Martor")
	var line="Un ochi verde se aprinde între gratii. „Nu-i spune lui Purcar că m-ai auzit. Întreabă la mesele din stânga și din dreapta de cheia cu trei dinți.”"
	if data.streak>=1:line="„I-ai văzut ceasul? Se oprește după trei victorii la rând. Atunci poți cere cheia de la Purcar.”"
	panel("Necunoscutul",line,[["Descui ușa",unlock.bind("Zavor"),not has_key],["Mă îndepărtez",leave]],"DIN SPATELE GRATIILOR","res://Han/Cheie.png")
	sound("pas",2)

func exit_story():
	if not data.day:
		panel("Pragul","Purcar a pus mâna pe zăvor. „Mai fă un pas spre ușă și îți aduce Bora toate ceștile.”",[["Plec oricum",end_story.bind(3)],["Rămân la masă",leave]],"PRIMA SEARĂ")
		return
	if data.day>=ORDER.size():
		panel("Răsăritul","Dincolo de poartă se luminează. Purcar a lăsat în dreptul tău registrul hanului.",[["Plec pe drum",end_story.bind(4 if data.special_run else 0)],["Semnez în locul lui",end_story.bind(2),data.coins<150],["Rămân la masă",leave],["Întorc asul    ·    %d / 4"%thread_count(),letter_choice,thread_count()<4],["Deschid livada    ·    %d / 3"%data.pages.size(),end_story.bind(9),data.pages.size()<3]],"SFÂRȘITUL NOPȚII")
	elif data.losses>0 and data.evidence:
		panel("Ușa","Pe partea cealaltă a ușii auzi aceeași melodie. Iar la capătul coridorului te vezi intrând, cu o seară în urmă.",[["Trec pragul",end_story.bind(3)],["Rămân",leave]],"OGLINDA")
	else:panel("Pragul","Când încerci să ieși, cineva întoarce cheia pe dinafară. Pe ușă sunt cinci liniuțe. Doar %d lucesc."%mini(data.day,ORDER.size()),[["Înapoi",leave]],"HANUL LUI PURCAR")

var cutscene
var release_text=""
func end_story(i):
	cutscene=preload("res://Han/finaluri.gd").new()
	cutscene.begin(self,i)

func finish_cut(i):
	if gallery:
		replay_cut_done()
		return
	if i==1 and i not in data.ending:
		data.ending.append(1)
		commit()
	if i==3:
		resolve_stats(false)
		if not data.ending.has(3):data.ending.append(3)
		commit()
		wake()
		return
	if i==1:
		panel("Omul din cameră",release_text,[["Mai stau în han",leave],["Meniu",title_screen]],"FINAL   ◆   %d / 10"%data.ending.size(),"res://Han/Cheie.png")
		return
	if not data.ending.has(i):data.ending.append(i)
	var names=FILMS
	var lines=["Ai ieșit înainte de zori. Sub talpă ai găsit o carte cu fața în jos. N-ai întors-o.","Omul a ieșit prin ușă. De jos nu se mai aude decât o palmă lovind lemnul. În registru, cele două nume s-au lipit.","Tu ții registrul acum. Primul călător care bate în poartă are chipul tău.","Ai ieșit din han. Ai străbătut drumul de țară. Când ai aprins chibritul, ai văzut că ești tot în prag."]
	lines.append_array(["Te uiți la etichetă. E iarna viitoare. Înăuntru, cât un degetar, un alt Purcar tocmai deschide ușa.","De la răscruce se vede un soare sub pământ. Ceasul din cramă bate pentru prima dată ora exactă.","Ninge cu cenușă. Din toată sala a rămas o masă. Pe ea, un pachet de cărți încă fierbinte."])
	if i in [5,6]:reset_props()
	lines.append_array(["La primul cot te uiți înapoi. Pentru prima oară, la etaj e întuneric. Pe omăt se văd două șiruri de pași. Amândouă duc în sat.","Un an mai târziu, Matei te așteaptă la răscruce. Îți întinde plicul. Înăuntru, o singură propoziție. «De data asta, ia-l și pe el acasă.»"])
	commit()
	lines.append("La etaj, scaunul e gol. Pe prima filă a rămas o pată de cerneală. Două rândunele o ridică în cioc și duc povestea dincolo de munți.")
	panel(names[i],lines[i],[["Mai stau în han",leave],["Meniu",title_screen]],"FINAL   ◆   %d / 10"%data.ending.size(),"res://Han/Cheie.png" if i==1 else "res://Tarot/22-ultimul-tramvai.png")

func hide_bottle():
	if display<0:return
	var b=bottles[display]
	$PrafMagic.emitting=false
	$PrafMagic.hide()
	b.position=basepos[display]
	if display==21:b.hide()
	b.rotation=Vector3.ZERO
	b.scale=Vector3.ONE*(1.46 if display>=16 else 1.08)
	if display>=16:b.rotation.y=PI
	display=-1

const SOURCES={21:"Cipri",20:"Acasa",12:"Lada",13:"Ochi",7:"Inel",3:"Potir",4:"Ochi",5:"Inel",6:"Punga",9:"Ciocan",14:"Pivnita",15:"Lavoar",16:"Rezerva",17:"Aur",18:"Rezerva",19:"Carte"}
const LOCATIONS={"Cipri":"Câștigă duelul cu Cipri, între Nicu și Bora.","Acasa":"Oferta zilei la bar, apoi fuga pe geam","Lada":"Lada de lângă bar","Potir":"Potirul din camera 3","Ochi":"Ochiul verde din cramă","Inel":"Inelul din camera 8","Punga":"Punga din camera 2","Ciocan":"Ciocanul din cramă","Pivnita":"Ceasul de la subsol","Lavoar":"Oglinda de la baie","Rezerva":"Raftul rar din cramă","Aur":"Punga din spatele soarelui","Carte":"Registrul din arhivă"}
func for_sale(i):
	if i==21:return i in data.unlocked
	return i in data.unlocked or not SOURCES.has(i) or person==SOURCES.get(i)

func shop_items(items,k):
	for i in SOURCES:
		if SOURCES[i]!=k:continue
		items.append([DRINKS[i]+"   ·   "+("Servește" if i in data.unlocked else "%d lei"%drink_price(i)),catalogue.bind(i)])
		if i in data.unlocked and items.size()<4:items.append(["Întărește   ·   "+R.TITLES[i],forge.bind(i)])
func back_shop():
	match person:
		"Aur","Carte":secret(person)
		"Rezerva":rare_shelf()
		"Lavoar":bath()
		"Potir","Punga","Ochi","Ciocan","Inel","Pivnita":sin_page({"Potir":0,"Punga":1,"Ochi":3,"Ciocan":4,"Inel":5,"Pivnita":6}[person])
		"Lada":coffer()
		_:ancuta()
func rare_shelf():
	hide_bottle()
	var opts=[]
	shop_items(opts,"Rezerva")
	opts.append(["Înapoi",leave])
	panel("Rezerva casei","Ținute sub cheie până la miezul nopții. Odată cumpărate, le poți cere și la bar.",opts,"CRAMĂ  ◆  STICLE RARE",R.art(18))

func catalogue_offset(id):
	# Bring the preview in front of the CRT, preserving its apparent size.
	if id==21:return Vector3(-.174,-.124,-.598)
	return Vector3(-.268,-.118,-.598) if person=="Ancuta" else Vector3(-.499,-.211,-1.092)

func catalogue(n):
	hide_bottle()
	room.get_node("Cheia").hide()
	idx=posmod(n,DRINKS.size())
	display=idx
	$PrafMagic.show()
	$PrafMagic.emitting=true
	var b=bottles[idx]
	b.show()
	b.global_transform=cam.global_transform.translated_local(catalogue_offset(idx))
	b.rotation=Vector3(0,0,0)
	b.scale=Vector3.ONE*(.811 if idx==21 else (.702 if person=="Ancuta" else 1.285))
	var owned=idx in data.unlocked
	var amount=drink_price(idx)
	var label="Servește la masă" if owned else "Deblochează   ·   %d lei"%amount
	if data.drink==idx:label="La masă acum"
	var hint="70% cartea ei" if idx in NEW.unlocked else "Carte garantată"
	if not for_sale(idx):
		label="De găsit în han"
		hint=LOCATIONS[SOURCES[idx]]
	var items=[[label,drink_buy,data.drink==idx or not for_sale(idx) or (not owned and amount>data.coins)]]
	if owned:items.append(["Întărește cartea",forge.bind(idx)])
	if person=="Ancuta":
		items.append(["‹    Sticla precedentă",catalogue.bind(idx-1)])
		items.append(["Sticla următoare    ›",catalogue.bind(idx+1)])
	items.append(["Înapoi",return_bottle])
	panel(DRINKS[idx],"%s  ·  +%d\n%s  ·  minim %d\n%s"%[TITLES[idx],potency(idx),mark(idx),needs(idx),hint],items,"PIVNIȚĂ     %02d / 22"%(idx+1),R.art(idx))
func return_bottle():
	hide_bottle()
	back_shop()

func drink_price(i):
	return ceili(COST[i]*(1.-.01*power(1)))
func potency(i):
	return [5,8,7,10,12,15,15,5,4,15,6,10,9,8,12,15,13,15,15,1,14,13][i]

func drink_buy():
	if not for_sale(idx):return
	var price=drink_price(idx)
	if not data.unlocked.has(idx):
		if data.coins<price:return
		data.coins-=price
		data.unlocked.append(idx)
	if idx not in NEW.unlocked:data.special_run=true
	data.drink=idx
	commit()
	spark(bottles[idx].global_position+Vector3.UP*.17)
	gesture($Oaspeti/Ancuta)
	catalogue(idx)
	sound("ceasca",1)

func spark(p):
	$Sclipire.global_position=p
	$Sclipire.restart()

const Book=preload("res://Han/registru.gd")
func rank_of(id):return Book.card_rank(data,id)
func needs(id):return maxi(0,Book.min_value(id,rank_of(id))-power(8))
func effect(id):return Book.card_description(id,rank_of(id))
func sin_rank(i):return Book.sin_rank(data,i)
func power(i):return Book.sin_power(i,sin_rank(i))
func mark(id):
	return R.TITLES[id]+"   "+Book.NAMES[rank_of(id)-1]
func capacity():
	return "%d / %d"%[hand.size(),data.slots]

func sin_price(i):
	return PRICES[i] if sin_rank(i)==0 else ceili(PRICES[i]*(.6 if sin_rank(i)==1 else .94))
func can_learn(i):
	return sin_rank(i)>0 or (data.level>=maxi(1,i) if i<7 else data.ending.has(1))
func sin_page(i):
	idx=i
	var r=sin_rank(i)
	var gated=not can_learn(i)
	var price_tag=sin_price(i)
	var label="Cumpără" if not r else "Întărește la "+Book.NAMES[mini(2,r)]
	label+="   ·   %d lei"%price_tag
	var desc=Book.sin_text(i,maxi(1,r))
	if r>0 and r<3:desc+="\nApoi   "+Book.sin_text(i,r+1)
	elif gated:desc+="\nCere nivelul %d."%i if i<7 else "\nEliberează-l pe Petruț."
	else:desc+="\nToate păcatele tale se adună."
	var items=[["Nivel maxim" if r==3 else label,sin_buy,gated or r==3 or data.coins<price_tag]]
	if i<7:shop_items(items,person)
	if i>=7:
		items.append(["‹    Păcatul anterior",sin_page.bind(7+posmod(i-8,3))])
		items.append(["Următorul păcat    ›",sin_page.bind(7+posmod(i-6,3))])
	if person.begins_with("Tablou"):items.append(["Înapoi la pictură",view_art.bind(int(person.substr(6))-1)])
	else:items.append(["Înapoi la Petruț",petrut_trade] if i>=7 else ["Înapoi",leave])
	panel(RELICS[i],desc,items,SINS[i].to_upper()+"   ◆   "+("RANG "+Book.NAMES[r-1] if r else "NECUMPĂRAT"),"res://Tarot/"+ART[i]+".png")

func sin_buy():
	var r=sin_rank(idx)
	var price_tag=sin_price(idx)
	if not can_learn(idx) or r>=3 or data.coins<price_tag:return
	if not r:data.sins.append(idx)
	data.sin_levels[idx]=r+1
	pay(price_tag)
	await drink_sin()

func pay(amount):
	data.coins-=amount
	sound("Jetoane")
	twist=.21
	spark(cam.global_position-cam.global_basis.z*.976)
	commit()

func coffer():
	var price_tag=Book.slot_price(data)
	var txt="Mai adaugă un loc   ·   %d lei"%price_tag if price_tag else "Toate cele 6 locuri sunt deschise"
	panel("Lada de tarot","Ai %d locuri. La fiecare duel pornești cu mâna goală. Întărește păcatele la obiectele lor. "%data.slots+("Pe greu pierzi rangurile la înfrângere." if data.hard else "Pe ușor păstrezi rangurile."),[[txt,upgrade_slot,not price_tag or data.coins<price_tag],["Întărește o carte",forge.bind(hand[0] if hand else data.drink)],["Păcatele mele   ·   %d"%data.sins.size(),inventory.bind(0),not data.sins],["Cum trag cărți?",explain_draw],["Lime Vodka   ·   "+("Servește" if 12 in data.unlocked else "%d lei"%drink_price(12)),catalogue.bind(12)],["Închid lada",leave]],"ATELIER   ◆   %d LEI"%data.coins,"res://Tarot/00-verso.png")

func explain_draw():
	panel("După fiecare mână","Cărțile rămân până la finalul duelului. Apa te ajută, dar doar băutura dă tarot. Sticlele de bază au 70% șanse să dea cartea lor și 30% să dea alta de bază. Cele speciale dau mereu cartea lor. Dacă ai mâna plină, alegi ce vinzi.",[["Înapoi la ladă",coffer]],"REGULI   ◆   TAROT")

func upgrade_slot():
	var amount=Book.slot_price(data)
	if amount==0 or data.coins<amount:return
	data.slots+=1
	pay(amount)
	coffer()

func inventory(n):
	if not data.sins:return coffer()
	n=posmod(n,data.sins.size())
	var i=data.sins[n]
	panel(SINS[i],Book.sin_text(i,sin_rank(i))+"\n"+RELICS[i]+"  ·  rang "+Book.NAMES[sin_rank(i)-1],[["‹    Precedentul",inventory.bind(n-1)],["Următorul    ›",inventory.bind(n+1)],["Înapoi la ladă",coffer]],"ACTIVE   ◆   %d DIN %d"%[n+1,data.sins.size()],"res://Tarot/"+ART[i]+".png")

func forge(i):
	hide_bottle()
	var ids=data.unlocked.duplicate() if person=="Lada" else [i]
	ids.sort()
	var k=ids.find(i)
	if k<0:return
	var r=rank_of(i)
	var amount=Book.card_price(data,i)
	var body=effect(i)
	if r<3:body+="\nLa "+Book.NAMES[r]+"  ·  min. %d\n"%Book.min_value(i,r+1)+Book.card_description(i,r+1)
	var items=[["Întărește   ·   %d lei"%amount if amount else "Nivel maxim",upgrade_card.bind(i),amount==0 or amount>data.coins],["‹    Cartea precedentă",forge.bind(ids[k-1])],["Cartea următoare    ›",forge.bind(ids[(k+1)%ids.size()])],["Înapoi la ladă",coffer]]
	if person!="Lada":items=[items[0],["Înapoi",back_shop]]
	elif hand and i!=hand[0]:items.insert(1,["Prima carte din mână",forge.bind(hand[0])])
	panel(mark(i),body,items,DRINKS[i].to_upper()+"   ◆   MIN. %d"%needs(i),R.art(i))

func upgrade_card(i):
	if i not in data.unlocked:return
	var amount=Book.card_price(data,i)
	if not amount or data.coins<amount:return
	data.card_levels[i]=rank_of(i)+1
	pay(amount)
	forge(i)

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
var shield=0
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
var recap_gift=""
const LAST_CARDS=[5,7,13]
var reveal_idx=-1
var next_drink=false
var duel_elapsed=0.0
var ante=0
var vanish_tweens=[]

func preload_cards():
	for node in room.get_children():
		if str(node.name).begins_with("07"):tray.append(node)
	tray.sort_custom(func(a,b):return a.position.x<b.position.x)
	table_y=tray[0].position.y
	for j in 3:
		var obj=tray[j].duplicate()
		room.add_child(obj)
		obj.hide()
		tray.append(obj)
	for cup in tray:
		for part in cup.mesh.get_surface_count():
			var base=cup.mesh.surface_get_material(part)
			if base and base.resource_name.contains("Lichid"):
				var mat=ShaderMaterial.new()
				mat.shader=preload("res://Han/lichior.gdshader")
				cup.set_surface_override_material(part,mat)
				fills.append(mat)
	refresh_drinks()
	for rank in ["A","2","3","4","5","6","7","8","9","10","J","Q","K"]:
		var suits=[]
		for suit in ["pica","cupa","trefla","caro"]:
			suits.append(load("res://Joc/"+suit+"-"+rank+".png"))
		stacks.append(suits)
	cards_in_play=[cards.get_node("Prima"),cards.get_node("A doua"),cards.get_node("Ultima")]

func cup_count():
	return 6 if secret_fight else 3+mini(3,data.day)
func redraw_tray(n):
	for i in tray.size():
		var b=tray[i]
		b.visible=i<n
		b.position.y=table_y
		if not b.visible:continue
		var row=0 if i<3 else 1
		var columns=mini(3,n-3*row)
		var x=(i%3-(columns-1)*.5)*(.186 if n==3 else .224)
		b.position.x=x
		b.position.z=(.087+.044*absf(x)) if n==3 else (-.044 if row==0 else .229)

const BREWS=["d68c2c","b0223e","48a1b7","7d2c61","ccd04c","376bc4","812eaa","e68c91","ffa255","ca5123","e2bf36","9ebdcf","87b947","d95487","634492","389558","882343","7475cf","eca43c","b7bc70","af592c","643e1a"]
var fills=[]
func refresh_drinks():
	for i in fills.size():
		# No identity, dose or Artesia information in the shader, even during the shuffle.
		fills[i].set_shader_parameter("liquid",Color("3c9959"))
		fills[i].set_shader_parameter("style",i*.86)
		fills[i].set_shader_parameter("wave",1. if phase=="mix" else .28)
		fills[i].set_shader_parameter("play_speed",[1.,.51,0.][motion])

const R=preload("res://Han/reguli.gd")
@onready var reading=hud.get_node("Tarot")
@onready var leaves=hud.get_node("Tarot/Evantai")
@onready var back_button=hud.get_node("Anuleaza")
@onready var sortiment=hud.get_node("Sortiment")
@onready var rule_label=hud.get_node("Regulament")
var selected=-1
var hand:Array=[]
var table_ids=[]
var samples=[]
var deck=[]
var known=[]
var own_cap=100
var rerolls=0
var reward=0
var wet=0
var water=10
var phase=""
var rage=0
var safe=-1
var forced=-1
var block=false
var cork_guard=0
var foe_def=0
var foe_bias=0
var first_dose=0
var pressed_time=0.
var bonus_time=0
var animations={}
var twist=0.
var last_drink=0
var timed=false

func table_setup():
	arena=Node3D.new()
	add_child(arena)
	for o in room.get_children():
		if str(o.name).left(2) in ["06","07","08"]:o.reparent(arena)
	for cup in tray:
		if cup.get_parent()!=arena:cup.reparent(arena)
	actor.reparent(arena)
	# Actor has an onready reference so reparenting preserves dialogue and animation.

	cards.get_node("Pachet").pressed.connect(hand_flip)
	for i in 6:
		var b=leaves.get_child(i)
		b.pressed.connect(inspect_card.bind(i))
		b.mouse_entered.connect(show_leaf.bind(i))
		b.mouse_exited.connect(lower_leaf.bind(i))
		var model=MeshInstance3D.new()
		model.name="Sticla"+str(i+1)
		model.hide()
		arena.add_child(model)
		samples.append(model)
	back_button.pressed.connect(cancel_target)
	for l in $Taraf.get_children():
		if l is OmniLight3D and l.position.z>8:
			l.light_cull_mask=3
			l.light_energy*=1.83
			l.omni_range*=1.16
	for tag in ["Crama","CramaMare","Tezaur","Dop"]:
		var o=room.get_node_or_null(tag)
		if o and o is MeshInstance3D:o.layers=2

func quiet_table():
	hand.clear()
	phase=""
	reading.hide()
	back_button.hide()
	rule_label.hide()
	labels_off()
	for b in samples:b.hide()
	if tray.size()>=3:redraw_tray(3)

func labels_off():
	sortiment.hide()
	for tag in sortiment.get_children():tag.hide()

var arena:Node3D
var secret_fight=false
var earned=-1
var money_before=-1
var coin_anim:Tween
var more_rounds=false
func at_table(pt):return pt+arena.position

func host_debt():
	var ok="Petruț_invins" in data.keys and "secret_Carte" in data.keys
	var txt="Bate-l pe Petruț sub han. După aceea caută registrul. Apasă ochiul sculptat din baia camerei 1."
	if ok:txt="Numele meu e ultimul. Cine mă bate preia cheia hanului. Șase cești, iar la jumătate schimb regula."
	panel("Ultima datorie",txt,[["Joc cu Purcar",challenge_secret.bind(4),not ok],["Înapoi la bar",ancuta],["Mai stau în han",leave]],"TAINA HANGIULUI","res://Han/Cheie.png")

func set_arena(secret_mode,id=5):
	secret_fight=secret_mode
	arena.position=Vector3(-7,-3.2,19.386) if secret_mode else Vector3.ZERO
	if secret_mode:
		seats[0]=id
		opponent=CAST_NAMES[id]
		actor.sprite_frames=cast_art[id]
		host.visible=id!=4
		idle(actor)
		captive.hide()
	else:
		host.show()
		captive.show()
		seat_guests(current_day())

func challenge_secret(id=5):
	if id==4 and ("Petruț_invins" not in data.keys or "secret_Carte" not in data.keys):return
	if not data.ending.has(1) or "secret_Aur" not in data.keys or data.day<ORDER.size():return
	if camera_tween:camera_tween.kill()
	dialog.hide()
	mode="transition"
	fade.modulate.a=0
	fade.show()
	await create_tween().tween_property(fade,"modulate:a",1,.26).finished
	set_arena(true,id)
	cam.position=at_table(Vector3(.364,1.267,.925))
	cam.look_at(at_table(Vector3(.396,1.169,-.555)))
	cam.fov=41
	sound("Descantec")
	await create_tween().tween_property(fade,"modulate:a",0,.28).finished
	fade.hide()
	challenge()

func talk_guest(k):
	var id=seats[{"Ion":1,"Vasile":2,"Bora":3}[k]]
	var words=["Robi mi-a spus că numeri din doi în doi. Nu te baza pe asta când îmi vine rândul.","Am lăsat câinele la ușă. De dimineață mârâie la scândurile de deasupra beciului.","Nu fumam. Voiam să te oprești destul cât să vezi cine venea după noi.","Ne întâlnim după a patra noapte. Până atunci, vezi cine lipsește din registru."]
	var opts=[]
	if k in ["Ion","Vasile"]:opts.append(["Despre cheile hanului",story.bind(k)])
	else:opts.append(["Despre omul din beci",petrut_tip])
	opts.append(["Înapoi în sală",leave])
	panel(CAST_NAMES[id],words[id],opts,"LA MASĂ   ◆   "+("A MAI JUCAT" if data.day>=R.LEVELS[id] else "ZIUA %d"%R.LEVELS[id]),cast_art[id].get_frame_texture("asteptare",0))

func petrut_trade():
	if not data.ending.has(1):return
	gesture(captive,"cheie")
	panel("Petruț","Ți-am rămas dator. Cele trei păcate de aici au stat sub cheie mai mult decât mine. Ia unul și vezi cine mai râde.",[["Păcatele interzise",sin_page.bind(7)],["Masa de sub han" if data.day>=ORDER.size() and "secret_Aur" in data.keys else "Încă o datorie",challenge_secret if data.day>=ORDER.size() and "secret_Aur" in data.keys else secret_hint],["Unde sunt secretele?",petrut_tip],["Ne vedem",leave]],"CRAMĂ   ◆   %d LEI"%data.coins,"res://Han/Cheie.png")
func secret_hint():
	panel("Petruț","Întâi bate-l pe Bora în ziua a cincea. Apoi caută punga din spatele butoiului cu soare și vino cu ea la mine.",[["Am înțeles",petrut_trade]],"ULTIMA DATORIE")
func petrut_tip():
	panel("Petruț" if person=="Liber" else seat_name(person),"Apasă pe soarele sculptat din stânga lăutarilor. Sus, în baia camerei 1, uită-te în ochiul din perete. Acolo își ține Purcar registrul.",[["Înapoi",petrut_trade if person=="Liber" else leave]],"DOUĂ TAINE")

func price():
	if rerolls<power(5):return 0
	return maxi(0,ceili((4+3*(rerolls-power(5)))*(1.-.01*power(1)))-talent(3))

var accepted_rule=false
var pending_water=-1
var last_rule=-1

func draw_rule():
	# One in eight offers, with at least one dry hand after accepting water.
	var p=randf()
	if p<.125 and last_rule not in [4,5,6]:
		return [4,5,6].pick_random()
	if seats[0]==4 and evolved:return 2
	if p<.54 and not secret_fight:return 0
	var options=[1,2,7,8,9,10]
	if not timed:options.append(3)
	options.erase(last_rule)
	return options.pick_random()

var next_tray={}
func refill(i):
	# A sip reserves a new pour at this position on the NEXT tray. The already
	# accepted commitments, gains, water slot and tarot targets stay intact.
	var choices=data.unlocked.duplicate()
	choices.erase(table_ids[i])
	if choices:next_tray[i]=choices.pick_random()

func layout_drinks():
	var n=cup_count()
	var bag=data.unlocked.duplicate()
	if duel_no<=1:next_tray.clear()
	table_ids=[]
	for i in n:
		var id=next_tray.get(i,bag.pick_random())
		if i>=2 and table_ids.count(id)==i:
			var rest=bag.duplicate()
			rest.erase(id)
			if rest:id=rest.pick_random()
		table_ids.append(id)
	next_tray.clear()
	# Respect a requested bottle in the opening offer, then serve randomly.
	if duel_no<=1 and data.drink not in table_ids:table_ids[randi_range(0,n-1)]=data.drink
	if bora_due() and 6 not in table_ids:
		var open=range(n)
		if data.drink in table_ids:open.erase(table_ids.find(data.drink))
		table_ids[open.pick_random()]=6
	accepted_rule=false
	pending_water=-1
	wet=0
	water=0
	reward=0
	make_tray()
	if not quick_cup and challenge_id in [4,5,6]:
		# Preview the replacement slot. No actual water exists before the click.
		var choices_for_water=range(n)
		if bora_due() or data.drink in table_ids:choices_for_water.erase(table_ids.find(6 if bora_due() else data.drink))

		pending_water=choices_for_water.pick_random()
	for i in 6:
		var b=samples[i]
		b.visible=i<n and doses[i]>0
		if not b.visible:continue
		var id=table_ids[i]
		b.mesh=bottles[id].mesh
		b.position=Vector3(tray[i].position.x,.766,-.108) if n==3 else tray[i].position+Vector3(-.111,.002,-.046)
		b.rotation=Vector3.ZERO
		b.scale=Vector3.ONE*.15
		var amount=(.81 if id==21 else .665) if n==3 else (.60 if id==21 else .476)
		create_tween().tween_property(b,"scale",Vector3.ONE*amount,.25).set_delay(.036*i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reward+=2+int(id>=14)+int(potency(id)>13)
	reward+=2+2*R.LEVELS[seats[0]]
	if challenge_id==2:reward*=2
	elif challenge_id!=0:reward+=4

func drink_limit():
	return 30 if not quick_cup and challenge_id in [2,8,9] else 15

func value_for(id):
	var amount=mini(15,potency(id)+mini(3,maxi(0,duel_no-4)))
	if quick_cup:return amount
	match challenge_id:
		2:return mini(30,amount*2)
		5:return mini(15,amount+3)
		6:return 15
		8,9:return mini(30,amount+(5 if challenge_id==8 else 9))
	return amount

# A revealed drink and its number share one click target at the cup.
func label_cup(btn,i):
	var shown=i in known or (reveal and i==reveal_idx)
	var name_tag="Artesia" if doses[i]==0 else DRINKS[table_ids[i]]
	var detail=btn.disabled or i==safe or shown
	btn.text=str(i+1)
	if btn.disabled:btn.text+="  ·  Rival"
	elif i==safe:btn.text+="  ·  Scut"
	elif shown:btn.text+="  ·  %+d\n%s"%[my_dose(i),name_tag]
	btn.add_theme_font_size_override("font_size",13 if shown and not btn.disabled else 17)
	btn.size=Vector2(136,52) if detail else Vector2(78,41)

func challenge():
	table_fx.dismiss()
	if data.rest:
		rest_prompt()
		return
	prime_scores(false)
	hand.clear()
	more_rounds=false
	quick_cup=false
	earned=-1
	tarot_limit=data.slots
	foe_hand.clear()
	duel_no=0
	cast=0
	rerolls=0
	last_rule=-1
	timed=false
	challenge_id=draw_rule()
	bora_round=randi_range(1,3) if seats[0]==3 else 0
	bora_given=false
	# Preview the same first round the player is about to lock in.
	duel_no=1
	serve()
	layout_drinks()
	challenge_page()

func challenge_page():
	phase="offer"
	reading.hide()
	hud.get_node("Benzi").hide()
	sortiment.hide()
	if camera_tween:camera_tween.kill()
	camera_tween=look_at_point(at_table(Vector3(.23,1.403 if table_ids.size()<=3 else 1.655,1.48)),at_table(Vector3(.262,1.022,0)),46,.34)
	var cost=price()
	var brief=R.RULES[challenge_id]
	if pending_water>=0:
		brief+="\nLa accept, ceașca %d devine Artesia (−%d)."%[pending_water+1,R.WATER[challenge_id]+power(7)]
	else:brief+="\nPurcar amestecă ceștile după alegere."
	brief+="\n+%d lei la victorie"%reward
	var opts=[["Accept",lock_offer.bind(true)],["Schimbă   %d lei"%cost,reroll_challenge,data.coins<cost]]
	panel(R.TESTS[challenge_id],brief,opts,("PROVOCARE" if challenge_id else "LA MASĂ")+"    ◆    "+opponent.to_upper(),table_fx.icon(seats[0]))
	table_fx.offer(brief)
	cue("Dop",-11.)

func lock_offer(accept):
	if phase!="offer" or mode!="dialog" or accepted_rule:return
	if not accept:
		if challenge_id==2:reward=roundi(reward*.5)
		elif challenge_id!=0:reward-=4
		challenge_id=0
		for i in table_ids.size():doses[i]=value_for(table_ids[i])
		pending_water=-1
	else:
		accepted_rule=challenge_id!=0
		if pending_water>=0 and accepted_rule and challenge_id in [4,5,6]:
			doses[pending_water]=0
			water=R.WATER[challenge_id]
			wet=1
			reveal_idx=pending_water
			samples[pending_water].hide()
	last_rule=challenge_id
	refresh_drinks()
	if accepted_rule:table_fx.burst(R.TESTS[challenge_id],0)
	if more_rounds:continue_hand()
	else:begin(false)

func continue_hand():
	if more_rounds and challenge_id==3 and not timed:
		own_cap=maxi(15,maxi(me+1,own_cap-8))
		cap=maxi(rival+1,cap-8)
		timed=true
		refresh_meter()
	phase="duel"
	labels_off()
	dialog.hide()
	mode="transition"
	serve()
	if camera_tween:camera_tween.kill()
	await look_at_point(at_table(Vector3(0,1.495,1.58)),at_table(Vector3(0,1.135,.009)),44,.32).finished
	await stir()

func reroll_challenge():
	var cost=price()
	if data.coins<cost or phase!="offer":return
	data.coins-=cost
	rerolls+=1
	var previous=challenge_id
	challenge_id=draw_rule()
	if challenge_id==previous:challenge_id=1 if previous==0 else 0
	layout_drinks()
	sound("Jetoane")
	commit()
	challenge_page()

func resistance():
	return clampi(base_resistance()-data.debt,15,100)
var evolved=false
func evolve():
	if quick_cup or evolved or rival<cap*.5:return
	evolved=true
	table_fx.burst("A doua suflare",2)
	duel_line(3,3.8)
	battle_music(1)
	gesture(actor,"nervi")
	spark(actor.global_position)
	twist=.68

func prime_scores(quick):
	me=0 if quick else (maxi(21,data.alcohol) if seats[0]==2 else data.alcohol)
	rival=9 if not quick and seats[0]==2 else 0
	own_cap=resistance()
	me=mini(me,own_cap-1)
	cap=[78,70,60,91,100,96,85][seats[0]]

func begin(quick:bool):
	hand.clear()
	split_time=-1.
	war=preload("res://Han/razboi.gd").new()
	pressure_awake=false
	cork_guard=0
	foe_hand.clear()
	last_win=false
	if camera_tween:camera_tween.kill()
	labels_off()
	reading.hide()
	phase="duel"
	bonus_time=0
	if quick or table_ids.is_empty():
		duel_no=0
		challenge_id=0
		quick_cup=quick
		layout_drinks()
	hud.get_node("Benzi").hide()
	meter.show()
	player_badge.show()
	game_view=true
	quick_cup=quick
	shield=0
	extra=false
	reveal=false
	perk=""
	prime_scores(quick)
	match_seed=randi()
	deck_rng.seed=match_seed
	mind.setup(seats[0],match_seed^0x2a439,rival,data.hard)
	if quick:bora_round=0
	bora_given=false
	duel_no=0
	used_tarot=false
	final_hand=false
	timed=not quick and challenge_id==3
	var cut=8 if timed else 0
	evolved=false
	own_cap=maxi(15,resistance()-cut)
	me=mini(me,own_cap-1)
	cap-=cut
	return_spot=cam.global_transform
	mode="transition"
	dialog.hide()
	idle(actor)
	serve()
	battle_music(0)
	refresh_meter()
	var tw=look_at_point(at_table(Vector3(0,1.495,1.58)),at_table(Vector3(0,1.135,.009)),44.0,.48)
	await tw.finished
	if quick:
		for b in samples:b.hide()
		choose_cup()
	else:new_hand()

func player_evolve():
	if pressure_awake or data.sins.is_empty() or me>=own_cap or me*2<own_cap:return
	pressure_awake=true
	own_cap=mini(115,own_cap+mini(12,2+data.sins.size()))
	data.night_cap=own_cap
	table_fx.burst("Păcatele te țin în picioare",3)
	sound("Descantec",-6)

func refresh_meter():
	meter.get_node("Text").text="TU   %d / %d        ◆        %s   %d / %d"%[me,own_cap,opponent.to_upper(),rival,cap]
	for j in 2:
		var meter_bar=hud.get_node("Masuri").get_child(j)
		meter_bar.max_value=cap if j else own_cap
		create_tween().tween_property(meter_bar,"value",float([me,rival][j]),.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func new_hand():
	tarot_limit=data.slots
	last_win=false
	earned=-1
	duel_no+=1
	if duel_no>1:
		evolve()
		serve()
		more_rounds=true
		rerolls=0
		challenge_id=draw_rule()
		layout_drinks()
	twin_discounts.clear()
	double_guard=0
	gift_strength=0
	rage=0
	safe=-1
	forced=-1
	block=false
	foe_def=0
	foe_bias=0
	first_dose=0
	cast=0
	shield=0
	extra=false
	reveal=false
	did_see=false
	perk=""
	if more_rounds:
		challenge_page()
		return
	await stir()


func make_tray():
	var n=cup_count()
	redraw_tray(n)
	doses=[]
	known=[]
	for id in table_ids:doses.append(value_for(id))
	refresh_drinks()
	reveal_idx=-1

func stir():
	mode="transition"
	phase="mix"
	labels_off()
	var n=table_ids.size()
	sound("Relicva10")
	var removal=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for b in samples:
		removal.tween_property(b,"scale",Vector3.ONE*.008,.16)
	await removal.finished
	for b in samples:b.hide()
	var order=range(n)
	var spots=[]
	for i in n:spots.append(tray[i].position)
	refresh_drinks()
	var passes=6 if motion==0 else 3
	for pass_no in passes:
		var next=order.duplicate()
		next.shuffle()
		# A uniform last permutation allows even the original layout by chance.
		if next==order and pass_no<passes-1:next.push_back(next.pop_front())
		var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var step=.135-.009*pass_no if motion==0 else .24
		for k in n:
			var i=next[k]
			var cup=tray[i]
			var end=spots[k]
			tw.tween_method(arc.bind(cup,cup.position,end,i),0.,1.,step)
		sound("Carton",-9)
		await tw.finished
		order=next
	var old_ids=table_ids.duplicate()
	var old_doses=doses.duplicate()
	mind.observe_cups(old_doses,order,evolved)
	for i in n:
		table_ids[i]=old_ids[order[i]]
		doses[i]=old_doses[order[i]]
		tray[i].position=spots[i]
	refresh_drinks()
	reveal_idx=doses.find(0)
	for mat in fills:mat.set_shader_parameter("wave",.28)
	sound("LaMasa",-9)
	slap_round()

func arc(w,obj,a,b,i):
	var d=(i-.5*(table_ids.size()-1))
	obj.position=a.lerp(b,w)+Vector3(0,.034*(i%2),d*.133)*sin(PI*w)

var war=preload("res://Han/razboi.gd").new()
var spotted=false
var mind=preload("res://Han/AI/jucator.gd").new()
var match_seed=0
var deck_rng=RandomNumberGenerator.new()
var flipped_at=0.
var rash=false
var bonus_hand=false
var no_sandwich=false
var split_time=-1.
var pressure_awake=false

func slap_round():
	dialog.hide()
	picks.hide()
	reading.hide()
	labels_off()
	cards.show()
	mode="slap"
	phase="slap"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	no_sandwich=challenge_id==10 and not final_hand
	valid=false
	spotted=false
	rash=false
	last_ranks=[]
	last_suits=[]
	cue_number=0
	waiting=.8
	pressed_time=t
	for o in cards_in_play:o.hide()
	bonus_hand=war.remaining>0 and not final_hand
	if bonus_hand:
		var won=war.bonus()==0
		finish_slap(won,"privilege")
		return
	if war.split or final_hand and war.remaining>0:
		war.shuffle_all(deck_rng)
		mind.split()
		split_time=0.
		serve()
		toast.hide()
	else:
		war.reset_round()
		toast.hide()
	update_deck()

func update_deck():
	var mine=war.turn==0 and war.due<0 and split_time<0 and mode=="slap"
	var b=cards.get_node("Pachet")
	b.self_modulate=Color.WHITE if mine else Color(.6,.56,.58)

	var msg="TU" if war.turn==0 else short_name().to_upper()
	if split_time>=0:msg="PURCAR ÎMPARTE"
	elif bonus_hand:msg="TAROT EXCLUSIV"
	elif war.due>=0:msg="ULTIMA CARTE"
	elif war.attempts:msg+="   ·   RĂSPUNS ×%d"%war.attempts
	else:msg="RÂNDUL TĂU" if mine else msg
	var prompt_turn=cards.get_node("Pista/Regula")
	prompt_turn.text=("ULTIMA PALMĂ" if final_hand else "MÂNA  %02d"%duel_no)+"   ◆   "+msg
	var width=maxf(214.,prompt_turn.get_minimum_size().x+52.)
	prompt_turn.get_parent().size.x=width
	prompt_turn.get_parent().position.x=(cards.size.x-width)*.5
	rule_label.text=R.TESTS[challenge_id].to_upper()+"\n"+("Artesia  −%d   ·   "%(water+power(7)) if wet else "")+"%d cești"%table_ids.size()

func hand_flip():
	if mode!="slap" or war.turn!=0 or war.due>=0 or split_time>=0 or t<pressed_time+.13:return
	deal_next()

func deal_tick(dt):
	if split_time>=0:
		var old=floori(split_time/.04)
		split_time+=dt
		if floori(split_time/.04)/6>old/6:sound("carte",-13)
		if split_time>=2.18:
			split_time=-1.
			pressed_time=t
			toast.hide()
			update_deck()
		return
	waiting-=dt
	if waiting>0:return
	if rash:finish_slap(true,"rash")
	elif valid and spotted:finish_slap(false)
	elif war.due>=0:finish_slap(war.due==0,"figure")
	elif war.turn==1:deal_next()

func deal_next():
	var mine=war.turn==0
	var played=war.flip(not no_sandwich)
	if played==null:return
	last_ranks.append(played.x)
	last_suits.append(played.y)
	if last_ranks.size()>3:
		last_ranks.pop_front()
		last_suits.pop_front()
	cue_number+=1
	valid=war.can_hit
	table_fx.throw_card(played,mine)
	if mine:
		var b=cards.get_node("Pachet")
		create_tween().tween_property(b,"rotation",0.,.24).from(.192)
		table_fx.dealt()
	else:gesture(actor,"tarot" if seats[0]<4 else "gest")
	paper(played)
	update_deck()
	flipped_at=t
	var mask=war.patterns if not no_sandwich else war.Detector.DOUBLE
	var decision=mind.observe(0 if mine else 1,played,war.pattern,mask,evolved)
	spotted=decision[0]
	rash=decision[1] and war.due<0
	waiting=maxf(.39,decision[2]+(.25 if 1 in data.pages else 0.)+.035*talent(1)+.004*(data.level-1)-(.10 if challenge_id==1 else 0.)+power(6)*.001) if spotted else (.99 if valid else decision[3])
	if rash:waiting=.34
	if war.due>=0 and not valid:waiting=.59

func strike():
	if mode!="slap" or split_time>=0 or not last_ranks:return
	if not valid and not final_hand:
		me+=4
		commit()
		refresh_meter()
	finish_slap(valid)

func ai_choice(free,largest=false):
	var shown={}
	for i in known:
		if i in free:shown[i]=doses[i]
	return mind.guess(free,shown,largest)

func palm_bonus():
	return 3 if not data.hard else 2

func take_value(n,for_me):
	var v=doses[n]
	if v==0:return -mini(water+power(7) if for_me else water,me if for_me else rival)
	if for_me and n==safe:return 0
	if not for_me and foe_def>0:
		v=maxi(0,v-foe_def)
		foe_def=0
	return v

# Rivals keep only cards actually earned by drinking. Artesia never awards one.
var foe_hand=[]
func enemy_draw(n):
	if doses[n]<=0 or quick_cup:return
	var id=table_ids[n]
	if id<0:return
	if foe_hand.size()>=2+mini(4,data.day):foe_hand.pop_front()
	foe_hand.append(id)

func enemy_tarot():
	var pick=-1
	var priority=0.
	var here=available()
	for id in foe_hand:
		if rival<R.MIN[id] or cap-Book.penalty(id,1)<15:continue
		var value=0.
		match id:
			0,3,19:
				if rival>=cap*.69 and rival>Book.penalty(id,1):value=2.5
			16,20:
				if id==20 or rival>me+8:value=5.
			6,9:value=4.
			7,11,12,17,21:value=3.0
			5,13:value=3.4
			8,18:value=1.5
			1,2,10,14,15:value=2.0
			4:if here.size()>2:value=1.0
		value=mind.tarot_score(value,id,rival,cap,me,own_cap)
		if value>priority:
			pick=id
			priority=value
	if pick<0:return -1
	foe_hand.erase(pick)
	var target=-1
	var low=ai_choice(here)
	var high=ai_choice(here,true)
	# Only a played reveal grants exact information.
	if pick in [1,2,10,14,15]:low=here.reduce(func(a,b):return a if doses[a]<=doses[b] else b)
	var desc=""
	match pick:
		21:
			foe_def+=5
			foe_bias+=4
			desc="își apără ceașca și o întărește pe a ta"
		0,3,19:
			rival=maxi(0,rival-(20 if pick==0 else (12 if pick==3 else 25)))
			desc="își scade alcoolemia și rezistența"
		16,20:
			var shift=mini(12,rival) if pick==20 else floori((rival-me)*.5)
			rival-=shift
			me+=shift
			desc="îți dă %d puncte"%shift
		6,9:
			foe_bias+=9 if pick==6 else 7
			desc="îți întărește paharul"
		5,13:
			foe_bias+=4
			desc="îți lasă încă 4 puncte"
		17:
			foe_def+=5
			desc="se apără de 5 puncte"
		8:
			known.clear()
			desc="ascunde indiciile"
		18:
			foe_def+=2
			desc="își cumpără un scut de 2 puncte"
		7,11,12:
			foe_def+=25 if pick==7 else (8 if pick==11 else floori(float(doses[low])*.5))
			if pick!=11:target=high if pick==7 else low
			desc="își protejează ceașca"
		4:
			doses[high]=-1
			tray[high].hide()
			samples[high].hide()
			desc="sparge o ceașcă"
		_:
			target=low
			desc="caută cea mai slabă ceașcă"
	cap-=Book.penalty(pick,1)
	refresh_meter()
	gesture(actor,"tarot" if seats[0]<4 else "gest")
	tarot_fx(pick)
	say(opponent+" joacă "+R.TITLES[pick]+" și "+desc+".",1.94)
	await table_fx.cast_tarot(pick,Vector2(hud.size.x*.5,265),Vector2(hud.size.x*.5,474),true)
	await get_tree().create_timer(.72).timeout
	return target

func finish_slap(won,why="slap"):
	if mode!="slap":return
	mode="resolution"
	if why!="privilege":
		mind.feedback(0 if won else 1,why,t-flipped_at,valid)
		war.award(0 if won else 1)
	update_deck()
	table_fx.impact(won,why)
	duel_line(1 if won else 2,1.77)
	toast.hide()
	if won:gesture(actor,"nervi")
	else:gesture(actor,"palma")
	sound("palma" if why=="slap" else "Carton")
	twist=.44
	spark(at_table(Vector3(0,.82,.22)))
	for o in cards_in_play:
		if o.visible:create_tween().tween_property(o,"scale",Vector2.ONE,.194).from(Vector2(1.18,1.18)).set_trans(Tween.TRANS_BACK)
	await get_tree().create_timer(1.24).timeout
	cards.hide()
	if final_hand:
		result(won)
		return
	if me>=own_cap:
		result(false)
		return
	if won and challenge_id==7:bonus_time+=maxi(0,5-int(t-pressed_time))
	last_win=won
	if not won and cork_guard:
		cork_guard-=1
		block=true
		foe_bias=0
		perk="Dopul a blocat tarotul și atacul."
		sound("Descantec",-6)
		spark(at_table(Vector3(0,1.14,.186)))
	elif not won and seats[0]==1:
		foe_def=5 if evolved else 3
		perk="Robi își apără %d puncte."%foe_def
	elif seats[0] in [0,3,4,5,6] and not won:
		foe_bias=(3 if seats[0]==0 else (5 if secret_fight else 4))+(1 if evolved else 0)
		perk="Atac    +%d la ceașca ta."%foe_bias
	if not won:
		if not block:table_fx.burst("Scut de %d puncte"%foe_def if foe_def>0 else ("Ceașca ta  +%d"%foe_bias if foe_bias>0 else "Alege primul"),1)
		var first=-1
		if not block:first=await enemy_tarot()
		if me>=own_cap:
			result(false)
			return
		if first<0:first=ai_choice(available())
		enemy_draw(first)
		var prev=tray[first].position
		gesture(actor,"ceasca")
		await create_tween().tween_property(tray[first],"position",Vector3(.132,1.128,-.42),.59).finished
		tray[first].position=prev
		first_dose=take_value(first,false)
		rival=maxi(0,rival+first_dose)
		refill(first)
		doses[first]=-1
		tray[first].hide()
		samples[first].hide()
		var reflected=power(4)
		rival+=reflected
		first_dose+=reflected
		reveal_idx=doses.find(0)
		perk=opponent+" a luat %d (%+d). "%[first+1,first_dose]+perk
		refresh_meter()
		sound("ceasca")
		await get_tree().create_timer(1.46).timeout
	else:
		perk="Câștigi palma. Prima lui băutură alcoolică primește +%d."%palm_bonus()
		if power(3)>0:reveal_water(power(3))
		if data.bonus:
			data.bonus=false
			var remaining=available()
			remaining.sort_custom(func(a,b):return doses[a]<doses[b])
			known.append(remaining[0])
			reveal=true
			commit()
	if power(7)>0:
		for i in doses.size():
			if doses[i]==0:known.append(i)
	refresh_meter()
	if rival>=cap:
		result(true)
		return
	tarot_page(won)


var twin_discounts={}
var double_guard=0
var gift_strength=0
var overflow=false
var sold=false
signal kept_card

func reveal_water(num):
	for q in available():
		if doses[q]==0 and q not in known and num>0:
			known.append(q)
			num-=1

	if num>0:show_more(num)

func show_more(num):
	var options=available()
	options.shuffle()
	for q in options:
		if num<=0:return
		if q not in known:
			known.append(q)
			num-=1

func store_card(id):
	earned=id
	sold=false
	if id<0:return
	sound("Carton",-3)
	if hand.size()>=data.slots:
		overflow=true
		fan_only=false
		open_hand()
		await kept_card
	else:
		hand.append(id)
		commit()
	var fresh=hud.get_node("Tragere")
	fresh.texture=load(R.art(earned))
	fresh.show()
	fresh.modulate.a=1.
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fresh,"position",Vector2(242,205),.28).from(Vector2(516,420))
	tw.tween_property(fresh,"rotation",-.1,.28).from(.3)
	tw.tween_property(fresh,"scale",Vector2.ONE,.28).from(Vector2(.05,.4))
	tw.tween_property(fresh,"position",Vector2(47,44),.27).set_delay(.59)
	tw.tween_property(fresh,"scale",Vector2.ONE*.17,.27).set_delay(.59)
	tw.tween_property(fresh,"modulate:a",0.,.21).set_delay(.66)
	await tw.finished
	fresh.hide()

func sell_card(at):
	if not overflow or at>=hand.size() or at< -1:return
	overflow=false
	if at==-1:sold=true
	else:hand[at]=earned
	data.coins+=2
	mode="resolution"
	phase="resolve"
	reading.hide()
	dialog.hide()
	selected=-1
	commit()
	sound("Jetoane")
	kept_card.emit()

var last_win=false
var resume_after_confirm:Callable
var fan_only=false

func preview_hand():
	if not hand:
		phase="empty"
		labels_off()
		panel("Mâna e goală","Orice băutură în afară de Artesia îți dă o carte după ce bei. Poți păstra %d. Lada din dreapta barului are loc pentru încă %d."%[data.slots,6-data.slots],[["Înapoi la ofertă",challenge_page]],"TAROT   ◆   "+capacity())
		return
	fan_only=true
	open_hand()

func tarot_page(won):
	last_win=won
	fan_only=false
	if not won or cast>=tarot_limit or hand.is_empty():
		choose_cup()
		return
	open_hand()

func bonuses():
	var parts=[]
	if shield+double_guard:parts.append("Scut %d"%(shield+double_guard))
	if rage:parts.append("%s +%d"%[short_name(),rage])
	return "   ·   ".join(parts)

func open_hand():
	if hand.is_empty():return
	reading.get_node("Sfat").show()
	selected=-1
	phase="peek" if fan_only else "hand"
	back_button.hide()
	picks.hide()
	labels_off()
	sound("Carton",-3)
	reading.show()
	var txt=perk if perk else "Poți juca mai multe cărți sau poți trece direct la ceașcă."

	if not fan_only and bonuses():txt+="\n"+bonuses()
	if bora_due():txt+="\nBora îți servește 15 puncte."
	if fan_only:txt="Atinge o carte ca s-o citești. Dacă prinzi palma, poți juca până la %d."%tarot_limit
	var opts=[["Înapoi la ofertă",challenge_page]] if fan_only else [["Continuă   ·   Aleg ceașca",choose_cup]]
	if overflow:
		phase="overflow"
		panel("Mâna e plină","Ai tras "+mark(earned)+". Alege din evantai ce înlocuiești.",[["Vând cartea nouă  ·  +2 lei",sell_card.bind(-1)]],"TAROT   ◆   "+capacity(),R.art(earned))
	else:
		panel("Cărțile tale",txt,opts,"TAROT   "+capacity()+"   ◆   JUCATE %d / %d"%[cast,tarot_limit],R.art(hand[0]))
	if camera_tween:camera_tween.kill()
	camera_tween=look_at_point(at_table(Vector3(.294,1.32,1.589)),at_table(Vector3(.375,1.02,.0)),45,.25)
	for i in 6:
		var b=leaves.get_child(i)
		b.visible=i<hand.size()
		if not b.visible:continue
		b.texture_normal=load(R.art(hand[i]))
		var delta=i-.5*(hand.size()-1)
		b.pivot_offset=Vector2(79.5,234)
		var dest=Vector2(300+delta*minf(141.,497./maxi(1,hand.size()-1)),8+4*delta*delta)
		b.set_meta("home",dest)
		b.z_index=0
		b.scale=Vector2.ONE
		b.self_modulate=Color.WHITE
		var anim=animate_card(b)
		anim.tween_property(b,"position",dest,.272).from(Vector2(281,292)).set_delay(.036*i)
		anim.tween_property(b,"rotation",delta*.102,.277).from(-.22).set_delay(.036*i)
	show_leaf(0,false)

func see_status():
	phase="status"
	reading.hide()
	var txt="Tu %d / %d     ·     %s %d / %d\n"%( [me,own_cap,opponent,rival,cap])
	for i in table_ids.size():
		if doses[i]>=0:
			txt+="\n%d.  %s    ·    %s"%[i+1,("Artesia" if doses[i]==0 else DRINKS[table_ids[i]]) if i in known or (reveal and i==reveal_idx) else "Ceașcă",("%+d"%my_dose(i)) if i in known or (reveal and i==reveal_idx) else "?"]
	panel(R.TESTS[challenge_id],txt,[["Vezi tarotul",open_hand],["Aleg ceașca",choose_cup]],"STAREA MESEI")

func animate_card(b):
	if b in animations:animations[b].kill()
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animations[b]=tw
	return tw

func show_leaf(i,move=true):
	if not reading.visible or i>=hand.size() or selected>=0 or i<0 or mode!="dialog":return
	var b=leaves.get_child(i)
	var preview=reading.get_node("Marita")
	preview.texture=b.texture_normal
	reading.get_node("Sfat").text=mark(hand[i])+"   ◆   minim %d"%needs(hand[i])+"\n"+effect(hand[i])
	if not move:return
	b.z_index=2
	var tw=animate_card(b)
	tw.tween_property(b,"rotation",0.,.16)
	tw.tween_property(b,"scale",Vector2.ONE*1.11,.16)
	tw.tween_property(b,"position",b.get_meta("home")-Vector2(0,39),.15)
	sound("carte",-15)

func lower_leaf(i):
	if not reading.visible or i>=hand.size() or i==selected:return
	var b=leaves.get_child(i)
	if not b.has_meta("home"):return
	b.z_index=0
	var tw=animate_card(b)
	tw.tween_property(b,"rotation",(i-.5*(hand.size()-1))*.102,.16)
	tw.tween_property(b,"scale",Vector2.ONE,.163)
	tw.tween_property(b,"position",b.get_meta("home"),.17)

func inspect_card(i):
	if mode!="dialog" or not reading.visible or i<0 or i>=hand.size():return
	if i==selected:
		open_hand()
		return
	var before=selected
	selected=-1
	if before>=0:lower_leaf(before)
	show_leaf(i)
	selected=i
	var id=hand[i]
	if overflow:
		panel("Schimbul","Vinzi "+mark(id)+" pentru 2 lei și faci loc pentru "+mark(earned)+".",[["Fac schimbul   ·   +2 lei",sell_card.bind(i)],["Înapoi",open_hand]],"TAROT   ◆   "+capacity(),R.art(earned))
		return
	reading.get_node("Sfat").visible=false
	var reason=""
	if id==13 and extra:reason="E deja o dublare pe masă."
	if not last_win:reason="Trebuie să câștigi palma."
	if Book.penalty(id,rank_of(id))>own_cap-15:reason="Limita nu poate coborî sub 15."
	if id in [0,3,19,20] and me==0:reason="Ești deja la zero."
	if id==16 and me<=rival:reason="Rivalul are mai multe puncte."
	if id==15 and data.coins<9-3*rank_of(id):reason="Îți trebuie %d lei."%(9-3*rank_of(id))
	if id==4 and available().size()<=(3 if extra else (2 if last_win else 1)):reason="Prea puține cești."
	if id==13 and available().size()<3:reason="Îți trebuie trei cești."
	if me<needs(id):reason="Alcoolemie necesară    %d / %d"%[me,needs(id)]
	var opts=[["Înapoi la cărți",open_hand]]
	if not fan_only:opts.push_front(["Alege ținta" if id in R.TARGETED else "Joacă această carte",activate_card,reason!=""])
	panel(mark(id),effect(id)+("\nUltima carte. Alegi imediat ceașca." if id in LAST_CARDS else "")+("\n"+reason if reason and not fan_only else ""),opts,DRINKS[id].to_upper()+"   ◆   MIN. %d"%needs(id),R.art(id))

func available():
	return range(doses.size()).filter(func(n):return doses[n]>=0)

func activate_card():
	if not last_win or overflow or selected<0 or fan_only or cast>=tarot_limit or mode!="dialog":return
	var id=hand[selected]
	if me<needs(id):return
	if id in R.TARGETED:
		choose_cup(true)
	else:play_leaf(-1)

func cancel_target():
	if mode=="aim" or (mode=="pour" and last_win and not quick_cup and cast<tarot_limit and not hand.is_empty()):open_hand()
	elif mode=="pour" and quick_cup:leave()

func play_leaf(n):
	if not last_win or overflow or selected<0 or selected>=hand.size() or fan_only or cast>=tarot_limit:return
	if n>=0 and n==forced and hand[selected]==4:
		say("Această ceașcă e deja promisă adversarului.",2)
		return
	var id=hand[selected]
	if id in R.TARGETED and (n<0 or n not in available()):return
	mode="transition"
	dialog.hide()
	picks.hide()
	back_button.hide()
	labels_off()
	reading.show()
	reading.get_node("Sfat").hide()
	var b=reading.get_node("Marita")
	leaves.hide()
	tarot_fx(id)
	gesture(actor,"tarot" if not secret_fight else "cheie")
	b.hide()
	var aim=Vector2(hud.size.x*.5,518.)
	if n>=0:aim=cam.unproject_position(tray[n].global_position)+Vector2(0,59)
	await table_fx.cast_tarot(id,b.global_position+b.pivot_offset,aim,false)
	spark(tray[n].global_position if n>=0 else at_table(Vector3(0,1.13,.14)))
	b.show()
	reading.hide()
	reading.get_node("Sfat").show()
	leaves.show()
	b.position=Vector2(121,118)
	b.rotation=-.07
	b.modulate=Color.WHITE
	b.scale=Vector2.ONE
	cast+=1
	used_tarot=true
	hand.remove_at(selected)
	selected=-1
	perk=mark(id)+" • jucată"
	var p=rank_of(id)-1
	var tax=Book.penalty(id,p+1)
	var old_me=me
	var previous=known.duplicate()
	match id:
		0,19:
			me=maxi(0,me-(20 if id==0 else 25))
		1:
			known.append(n)
			var unique=true
			for ix in available():
				if ix!=n and doses[n]==doses[ix]:
					known.append(ix)
					unique=false
					break
			if unique:twin_discounts[n]=twin_discounts.get(n,0)+2
			show_more(p)
		2:
			known.append(n)
			show_more(p)
		3:me=maxi(0,me-12-4*p)
		4:
			data.coins+=3*p
			doses[n]=-1
			tray[n].hide()
			samples[n].hide()
			sound("ceasca")
		5:
			forced=n
			gift_strength=2*p
		6:doses[n]=mini(drink_limit(),doses[n]+9+p*3)
		7:
			safe=n
			me=maxi(0,me-3*p)
		8:
			var ix=available()
			var pool=ix.map(func(j):return [doses[j],table_ids[j]])
			pool.shuffle()
			mind.aside.clear()
			for j in ix.size():
				doses[ix[j]]=pool[j][0]
				table_ids[ix[j]]=pool[j][1]
			reveal=false
			known.clear()
			show_more(p)
		9:rage+=7+3*p
		10:
			known.append(n)
			spark(tray[n].global_position)
			if randf()<p*.15:
				var others=available().filter(func(q):return q not in known)
				if others:
					var other=others.pick_random()
					known.append(other)
					spark(tray[other].global_position)
					perk="Licuriciul a luminat două cești!"
		11:shield+=8+p*3
		21:
			shield+=5+p*2
			rage+=4+p
		12:doses[n]=ceili(float(doses[n])/(2+p))
		13:
			extra=true
			double_guard=p*4
		14:
			var strongest=available()
			strongest.sort_custom(func(a,b):return doses[a]>doses[b])
			known.append_array(strongest.slice(0,1+p))
		15:
			known=available()
			data.coins-=6-3*p
		16:
			var shift=mini(me,floori((me-rival)/2.)+p*3)
			me-=shift
			rival+=shift
		17:
			cork_guard+=1
			perk="Atacuri blocate la următoarele palme pierdute   ·   %d"%cork_guard
			me=maxi(0,me-2*p)
		18:data.coins+=4+p*3
		20:
			var transfer=mini(12+3*p,me)
			me-=transfer
			rival+=transfer
	if me<old_me and tax:
		data.debt+=tax
		own_cap-=tax
		perk+="   ·   Limită −%d până pierzi seria."%tax
	reveal_idx=doses.find(0)
	commit()
	refresh_meter()
	if rival>=cap:
		result(true)
		return
	if id in LAST_CARDS:tarot_limit=cast
	if id in R.TARGETED or id in [8,13,14,15]:
		var lines=[]
		for q in available():
			if q in known and (q==n or q not in previous or id in [8,14,15]):
				lines.append("%d. %s  %+d"%[q+1,"Artesia" if doses[q]==0 else DRINKS[table_ids[q]],my_dose(q)])
		var report=perk
		if lines and lines.size()<=3:report="   ◆   ".join(lines)
		if hand and cast<tarot_limit:
			perk=report
			open_hand()
			return
		choose_cup(false,report)
		return
	tarot_page(last_win)

func choose_cup(aim=false,report=""):
	refresh_drinks()
	mode="transition"
	phase="aim" if aim else "pour"
	dialog.hide()
	cards.hide()
	reading.hide()
	picks.hide()
	if camera_tween:camera_tween.kill()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	camera_tween=look_at_point(at_table(Vector3(0,1.562,.947)),at_table(Vector3(0,.817,.091)),45,.3)
	await camera_tween.finished
	mode=phase
	picks.show()
	back_button.visible=aim or quick_cup or (last_win and cast<tarot_limit and not hand.is_empty())
	back_button.text="Renunță   ·   Esc" if aim or quick_cup else "Vezi tarotul   ·   Esc"
	for i in picks.get_child_count():
		var btn=picks.get_child(i)
		btn.visible=i<doses.size() and doses[i]>=0
		btn.disabled=not aim and i==forced
		if btn.visible:label_cup(btn,i)
	toast.hide()
	if bonuses() and not report and not aim:
		say(bonuses(),2.)
	elif not last_win and not quick_cup and perk:
		say(perk,2.1)
	elif report:
		say(report,2.)
	elif aim:
		say(R.TITLES[hand[selected]],1.5)


# A target never doubles as a drink. Only a separate confirmation can drink.
func my_dose(i):
	var val=take_value(i,true)
	if val<=0:return val
	if not block and shield==0:val+=foe_bias
	return maxi(0,mini(drink_limit(),val)-(4 if 2 in data.pages else 0)-shield-double_guard-twin_discounts.get(i,0))

func request_cup(i):
	if i not in available():return
	if mode=="aim":
		play_leaf(i)
		return
	if mode!="pour" or i==forced:return
	phase="drink_check"
	picks.hide()
	back_button.hide()
	labels_off()
	var info="Conținut necunoscut."
	if i in known or (reveal and i==reveal_idx):
		info=("Artesia" if doses[i]==0 else DRINKS[table_ids[i]])+"   ·   %+d"%my_dose(i)
	if i==safe:info+="   ·   Protejată"
	if bonuses():info+="\n"+bonuses()
	var opts=[["Beau din ea",confirm_cup.bind(i)],["Aleg alta    ·    Esc",choose_cup]]
	if last_win and not quick_cup and hand and cast<tarot_limit:opts.append(["Înapoi la tarot",open_hand])
	panel("Ceașca %d"%(i+1),info,opts,"ALEGEREA TA","res://Tarot/00-verso.png")

func confirm_cup(i):
	if phase!="drink_check" or mode!="dialog":return
	dialog.hide()
	mode="pour"
	pour(i)

func pour(i):
	if i<0 or i>=doses.size() or doses[i]<0:return
	if mode!="pour" or i==forced:return
	mode="resolution"
	phase="resolve"
	picks.hide()
	back_button.hide()
	labels_off()
	var special=bora_due() and table_ids[i]==6 and doses[i]>0
	var mine=my_dose(i)
	var was_water=doses[i]==0
	earned=-1
	sold=false
	if special:
		bora_given=true
		if 6 not in data.unlocked:data.unlocked.append(6)
	if not was_water:
		remember_glass(table_ids[i])
		if not quick_cup and table_ids[i] not in NEW.unlocked:data.special_run=true
	aftertaste=clampf(aftertaste+mine*.012,0.,.37)
	me+=mine
	if not quick_cup:
		data.alcohol=me
		data.night_cap=own_cap
		player_evolve()
	refill(i)
	doses[i]=-1
	var cup=tray[i]
	var p=cup.position
	var lift=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	lift.tween_property(cup,"position",Vector3(.058,1.271,.735),.43)
	lift.tween_property(cup,"rotation:x",-.5,.175).set_delay(.255)
	sound("LaMasa",-3)
	await lift.finished
	twist=.21 if was_water else .7
	cup.hide()
	cup.position=p
	cup.rotation.x=0.
	var answer=first_dose
	var others=available()
	var count=2 if extra and not quick_cup else (1 if last_win and not quick_cup else 0)
	if count>0:
		gesture(actor,"ceasca")
		camera_tween=look_at_point(at_table(Vector3(.015,1.279,1.1)),at_table(Vector3(0,1.15,-.54)),41.,.579)
	for c in mini(others.size(),count):
		var n=forced if c==0 and forced in others else ai_choice(others)
		var diff=mini(drink_limit(),take_value(n,false)+(gift_strength if n==forced else 0)+(palm_bonus() if c==0 and doses[n]>0 else 0))
		enemy_draw(n)
		others.erase(n)
		refill(n)
		doses[n]=-1
		answer+=diff
		rival=maxi(0,rival+diff)
		var orig=tray[n].position
		await create_tween().tween_property(tray[n],"position",Vector3(.132,1.128,-.42),.519).finished
		tray[n].hide()
		tray[n].position=orig
		sound("ceasca",-3)
	if count>0:await get_tree().create_timer(.88).timeout
	rival+=rage
	answer+=rage
	refresh_meter()
	say(("BORA    ·    " if special else "")+"Tu   %+d      ◆      %s   %+d"%[mine,opponent,answer],1.28)
	await look_at_point(at_table(Vector3(0,1.495,1.58)),at_table(Vector3(0,1.135,.009)),44,.36).finished
	await get_tree().create_timer(.69).timeout
	for model in samples:model.hide()
	redraw_tray(3)
	if not quick_cup and not was_water and me<own_cap and rival<cap:
		var id=table_ids[i]
		# Bora can lend his signature bottle even if the player doesn't own it.
		var gift_id=Book.draw(id,NEW.unlocked,randf()) if id in data.unlocked else NEW.unlocked.pick_random()
		await store_card(gift_id)
	if quick_cup:
		panel("Noroc!","Ai nimerit %s. Ceașca de probă nu schimbă seria."%("Artesia" if was_water else DRINKS[table_ids[i]]),[["Încă o probă",again],["Mă ridic",leave]],"O CEAȘCĂ")
	elif me>=own_cap and rival>=cap:
		final_hand=true
		gesture(actor,"ultima")
		say("Amândoi la limită. Ultima palmă decide.",1.36)
		await get_tree().create_timer(1.38).timeout
		slap_round()
	elif me>=own_cap or rival>=cap:result(me<own_cap)
	else:
		gesture(actor,"ametit" if rival>cap*.62 else "ras")
		phase="recap"
		recap_gift=mark(earned) if earned>=0 else "Artesia"
		if sold:recap_gift="Carte vândută   +2 lei"
		var summary="Tu %+d   ·   %s %+d"%[mine,short_name(),answer]
		panel("Mâna %d"%duel_no,summary,[["Continuă",new_hand]])
		table_fx.offer(summary)


func again():
	me=0
	rival=0
	refresh_meter()
	layout_drinks()
	for b in samples:b.hide()
	choose_cup()

func confirm_leave():
	if data.lost:return
	if column.get_node("Titlu").text=="Te ridici?":
		resume_after_confirm.call()
		return
	resume_after_confirm=challenge_page if phase=="offer" else new_hand
	labels_off()
	panel("Te ridici?","Dacă abandonezi o provocare începută, se încheie seria.",[["Joc mai departe",resume_after_confirm],["Renunț la serie",result.bind(false)]],"MIZA")

func resolve_stats(won):
	if won:
		reset_props()
		data.wins+=1
		if not secret_fight:
			data.day=mini(data.day+1,ORDER.size())
			data.rest=data.day<ORDER.size()
			if seats[0]==6 and 21 not in data.unlocked:data.unlocked.append(21)
		data.alcohol=mini(me,own_cap-1)
		data.night_cap=own_cap
		if secret_fight and not data.keys.has(opponent+"_invins"):
			data.keys.append(opponent+"_invins")
			data.coins+=45
		data.coins+=reward+bonus_time
		data.streak+=1
		data.coins+=22+mini(20,data.streak*2)+power(0)+3*talent(2)
		data.level=mini(20,data.level+1+(power(2) if not used_tarot else 0))
	else:
		reset_props()
		var prior=data
		data=NEW.duplicate(true)
		for k in ["pages","chess","elo","coins"]:data[k]=prior[k]
		data.hard=prior.hard
		data.level=prior.level
		data.seen=true
		data.losses=prior.losses+1
		if not data.hard:
			for k in ["paintings","chats","previous_topic","wins","slots","sins","card_levels","sin_levels","keys","stories","ending","told","evidence"]:
				data[k]=prior[k]
			data.keys.erase("Petruț_invins")
			data.keys.erase("Purcar_invins")
		else:
			for k in ["Zavor","Arhiva","Dop","UsaDoi"]:door(k,false,true)
		hand.clear()
		earned=-1
		data.lost=true
		lingering=-1
		older=-1
		aftertaste=0.
		rolls=0.
		sync_oath()
	me=0
	rival=0
	commit()

func result(won):
	if quick_cup or not game_view:return
	mode="result"
	accent(3 if won else 2)
	quiet_table()
	quick_cup=true
	dialog.hide()
	redraw_tray(3)
	var before=data.coins
	resolve_stats(won)
	refresh_meter()
	duel_line(4 if won else 5,3.6)
	meter.hide()
	hud.get_node("Benzi/Sub").text=""
	hud.get_node("Benzi/Pas").hide()
	hud.get_node("Benzi").show()
	if camera_tween:camera_tween.kill()
	camera_tween=look_at_point(at_table(Vector3(.083,1.317,1.136)),at_table(Vector3(0,1.163,-.54)),39.,.864)
	if won:
		gesture(actor,"ko" if not secret_fight else "ametit")
		await get_tree().create_timer(3.21).timeout
		actor.pause()
		hud.get_node("Benzi").hide()
		await look_at_point(at_table(Vector3(.391,1.299,1.197)),at_table(Vector3(.426,1.12,-.54)),42.,.55).finished
		spark(at_table(Vector3(0,.87,.185)))
		var next=("Cipri îți lasă mestervadász. Îl poți comanda la bar sau la masă. Mâine joci cu Bora." if seats[0]==6 else Letter.FOUND[seats[0]]) if not secret_fight else ("Petruț îți dă cheia. Caută registrul sus, apoi cere-i lui Purcar ultima datorie." if seats[0]==5 else "Purcar întoarce cheia în ușă. De azi, hanul îți știe numele.")
		var note=("\nMatei e la televizor cu Purcar. " if data.day==1 else "\n")+"J pentru indicii. Dormi la etaj înainte de următorul duel." if data.rest else ""
		if not secret_fight and data.day==2:note="\nRobi doarme cu Lupu în camera 7. Alege alt pat pentru somn."
		if not secret_fight and data.day==3:note="\nNicu e la duș în beci. Dormi înainte de duelul cu Cipri."
		panel("Ai câștigat!","Primești %d lei. %s"%[data.coins-before,next]+note,[["Înapoi în han",leave]],"VICTORIE   ◆   SERIE %d"%data.streak)
	else:
		gesture(actor,"ras")
		say("Ai depășit limita. Seria s-a încheiat.",1.32)
		await get_tree().create_timer(2.29).timeout
		fade.show()
		fade.modulate.a=0
		await create_tween().tween_property(fade,"modulate:a",1,.53).finished
		wake()

func wake():
	quiet_table()
	sync_prison()
	set_arena(false)
	reset_host()
	person=""
	door("Baie",false,true)
	travel_to(Vector3(-12.818,-3.2,2.46),PI/2,-.234)
	fade.show()
	fade.modulate.a=1
	await create_tween().tween_property(fade,"modulate:a",0,.47).finished
	fade.hide()
	say("Te-ai trezit în baie. Apa rece te pune pe picioare.",3.)

func bath():
	if not data.lost:
		sound("Relicva2")
		sin_page(2)
		return
	data.evidence=true
	commit()
	panel("Oglinda aburită","O iei de la Matei. "+("Greu. Păstrezi nivelul și banii." if data.hard else "Ușor. Păstrezi nivelul, banii, păcatele și îmbunătățirile."),[["Mă spăl și descui ușa",restore_after_loss]],"BECIUL HANULUI","res://Han/Cheie.png")

func restore_after_loss():
	inside_bath=true
	data.lost=false
	commit()
	door("Baie",true)
	travel_to(player.position,-PI/2,-.08)
	say("Ieși pe ușă sau apasă Esc ca să revii la masă.",5)
var inside_bath=false
var aftertaste=0.0
const TUNES=["Cojoc","Scantei","Craii","Hora","Cantec","Zori","Sarbatoare","Miza","Cartofor","Prag","Ulita","Rocada","Vr","Fierar","Pivnita","Hangiu1","Cipri"]
func sync_prison():
	captive.position=Vector3(-14.18,-2.162,16.14) if data.ending.has(1) else Vector3(-13.184,4.882,-.83)
	if data.ending.has(1):
		door("Zavor",true,true)
		captive.modulate=Color(1,.83,.68)
	else:captive.modulate=Color(.53,.77,.94)

func free_petrut():
	if not doors.Zavor or not data.keys.has("Martor") or data.ending.has(1):return
	var gifts=[]
	for i in [3,6,4,5,0,1,2]:
		if not data.sins.has(i):
			data.sins.append(i)
			gifts.append(SINS[i])
			if gifts.size()==2:break
	var gift="Ai primit "+", ".join(gifts)+"." if gifts.size()>0 else "Ai deja toate păcatele. Primești 25 de lei."
	if not gifts.size():data.coins+=25
	data.ending.append(1)
	sound("Descantec")
	spark(captive.position)
	sync_prison()
	commit()
	release_text=gift+" Petruț te așteaptă în cramă lângă raftul cu sticle rare."
	end_story(1)

func secret(k):
	var first=not data.keys.has("secret_"+k)
	if first:
		data.keys.append("secret_"+k)
		if k=="Aur":data.coins+=35
		else:data.coins+=25
		sound("Descantec")
		spark(TARGETS[k][0])
		commit()
	var opts=[]
	shop_items(opts,k)
	opts.append(["Înapoi",leave])
	if k=="Aur":panel("Punga lui Petruț",("Ai găsit 35 de lei. " if first else "")+"O sticlă ascunsă între doage.",opts,"TEZAUR",R.art(17))
	else:panel("Ultimul rând","„Ciorbaru, un felinar, o odaie și un om de adus prin nămeți.” Sub numele lui apare semnătura lui Purcar."+(" Găsești și 25 de lei." if first else ""),opts,"CAMERA ASCUNSĂ",R.art(19))

const TEMA=["Fier","Stana","Felinar","Coroana","Hangiu","Cheia","Coroana"]
var duel_set=[]
func short_name():
	return "Cipri" if opponent==CAST_NAMES[6] else opponent.split(" ")[0]
func accent(state,who=-1):
	if skip_sound or not songs or mute:return
	var id=seats[0] if who<0 else who
	$Semne.stream=load("res://Sunete/"+TEMA[id]+"Semne"+str(state)+".ogg")
	$Semne.play()

func battle_music(index):
	if skip_sound:return
	var who=seats[0]
	if index==0:
		duel_set=[["Fierar","Potcoava"],["Cojoc","Berbec"],["Scantei","Felinare"],["Craii","Jar"],["Hangiu0","Hangiu1"],["Pivnita"],["Cipri"]][who].duplicate()
		score(duel_set[0])
	# Mark the transformation without cutting the current tune short.
	accent(index)

func track_ending():
	return not skip_sound and $Muzica.playing and not $Muzica.stream_paused and mix_left<=0. and $Muzica.get_playback_position()>$Muzica.stream.get_length()-CROSSFADE

func score(song):
	if skip_sound:return
	var stream=load("res://Sunete/"+song+".ogg")
	if not stream or ($Muzica.stream==stream and $Muzica.playing):return
	var fade_out=$Ecou
	fade_out.stop()
	mix_left=0.
	if $Muzica.stream and $Muzica.playing and $Muzica.volume_db> -45 and not mute and songs:
		fade_out.stream=$Muzica.stream
		fade_out.volume_db=$Muzica.volume_db
		fade_out.play($Muzica.get_playback_position())
		mix_left=CROSSFADE
		$Muzica.volume_db=-65.
	$Muzica.stream=stream
	$Muzica.play()

func play_room(song):
	if skip_sound:return
	$HanAudio.stream=load("res://Sunete/"+song+".ogg")
	$HanAudio.play()

func dedicate():
	panel("B&G  ·  Luca și Guzu","Pentru cine cântăm, călătorule? O dedicație costă 5 lei. Se aude și la mesele de sus.",[["Pentru Robi",request_song.bind(0),data.coins<5],["Pentru Ciorbaru",request_song.bind(1),data.coins<5],["Pentru Bora",request_song.bind(2),data.coins<5],["Alte dedicații",more_names],["Alte cântece",other_songs],["Mă mai gândesc",leave]],"LĂUTARII    ◆    %d LEI"%data.coins,"res://Tarot/21-bacsisul.png")

func more_names():
	var opts=[]
	for j in 5:
		opts.append(["Pentru "+["Răzvan","vr","Nicu","Petruț","Purcar"][j],request_song.bind(11+j),data.coins<5])
	opts.append(["Înapoi",dedicate])
	panel("B&G  ·  Luca și Guzu","O dedicație costă 5 lei. Se aude în tot hanul.",opts,"LĂUTARII    ◆    %d LEI"%data.coins)

func request_song(i):
	var dedicated=i<3 or i>=11
	if dedicated and data.coins<5:return
	if dedicated:data.coins-=5
	songs=true
	play_room(TUNES[i])
	sound("Jetoane" if dedicated else "carte")
	for a in [$Taraf/vioara,$Taraf/acordeon]:a.speed_scale=[1.11,.98,1.32,1.0,1.14,.86,1.1,1.18,1.33,.88,.97,1.05,1.37,1.21,.85,1.11,1.28][i]
	commit()
	var txt=["Pentru Robi și tot ce latră la stână!","Lui Ciorbaru, că prin nămeți aleargă mai bine ca trenul!","Pentru Bora! Să-i stea cărțile în mână!","Să joace tot hanul!","De la noi, pentru toată sala!","Un vals până răsar zorii.","Sus paharele!","Cine pune miza?","Pentru cartofori!","O cântăm la deschidere.","Asta-i de pe ulița noastră.","Pentru Răzvan! Calul sare, regele plătește.","Pentru vr! Dă-i cu vioara, că se trezește satul!","Pentru Nicu și caii lui de brumă!","Pentru Petruț! S-audă și piatra din pivniță.","Pentru Purcar! Mâine pune și el un rând.","Cipri, neked szól a csárdás!"][i]
	await leave()
	say("Taraful   ◆   "+txt,5)
func other_songs():
	panel("Cântecele casei","Pe astea le plătește Purcar.",[["Pentru Cipri   ·   5 lei",request_song.bind(16),data.coins<5],["Hora",request_song.bind(3)],["Cântec de nuntă",request_song.bind(4)],["Vals în zori",request_song.bind(5)],["Mai multe cântece",other_tunes],["Înapoi",dedicate]],"LĂUTARII")
func other_tunes():
	panel("Din partea casei","Pe care o vrei?",[["Sărbătoare",request_song.bind(6)],["Miza",request_song.bind(7)],["Cartofor",request_song.bind(8)],["În prag",request_song.bind(9)],["Ulița",request_song.bind(10)],["Înapoi",other_songs]],"REPERTORIU")

func mutter(who):
	if mute or skip_sound:return
	var id={"Bora":CAST_IDS[seats[3]],"Ion":CAST_IDS[seats[1]],"Vasile":CAST_IDS[seats[2]],"Purcar":CAST_IDS[seats[0]],"Ancuta":"Purcar","Zavor":"Petrut","Martor":"Petrut","Liber":"Petrut"}.get(who,who)
	grumble(id)

var voice_takes={}
var last_take={}
func grumble(who):
	if mute or skip_sound:return
	var sample_name={"Sah":"Nicu","File":"Robi","Cipri":"Nicu"}.get(who,who)
	var scale={"Sah":.82,"File":1.27,"Cipri":.915}.get(who,1.)
	if not voice_takes.has(who):
		var raw=load("res://Sunete/Murmur-"+sample_name+".wav")
		var takes=[raw]
		if raw.format==AudioStreamWAV.FORMAT_16_BITS:
			var stride=4 if raw.stereo else 2
			var rate=raw.mix_rate
			var audio=raw.data
			for phrase in [[[.09,.61],[.64,1.04]],[[.66,1.46]],[[.41,.84],[.04,.49],[1.,1.41]],[[.2,.71],[1.02,1.49]]]:
				var clip=AudioStreamWAV.new()
				clip.format=raw.format
				clip.stereo=raw.stereo
				clip.mix_rate=rate
				var tape=PackedByteArray()
				for segment in phrase:
					var bit=audio.slice(int(rate*segment[0])*stride,int(rate*segment[1])*stride)
					for i in 155:
						for ch in stride/2:
							for ix in [stride*i+2*ch,bit.size()-(i+1)*stride+2*ch]:
								bit.encode_s16(ix,roundi(bit.decode_s16(ix)*i/155.))
					tape.append_array(bit)
					tape.resize(tape.size()+roundi(.042*rate)*stride)
				clip.data=tape
				takes.append(clip)
		voice_takes[who]=takes
	var pool=voice_takes[who]
	var num=(last_take.get(who,0)+randi_range(1,maxi(1,pool.size()-1)))%pool.size()
	last_take[who]=num
	$Murmur.stream=pool[num]
	$Murmur.pitch_scale=scale*randf_range(.932,1.063)
	$Murmur.play()


# Short independent players let a shuffle or a voice finish under a new cue.
const ARCANA=["Pahar","Jetoane","cheie","Relicva2","Ciob","Carton","Dop","ceasca","Relicva0","Relicva9","Relicva1","palma","Gheata","Relicva4","Taina","Descantec","Relicva7","Relicva6","Aripi","Relicva8","Relicva3","Relicva10"]
var sounds={}
var foley=[]
var next_fx=0
func cue(tag,db=-6.,speed=1.):
	if skip_sound or mute:return
	if not sounds.has(tag):sounds[tag]=load("res://Sunete/"+tag+".wav")
	if foley.size()<8:
		var s=AudioStreamPlayer.new()
		add_child(s)
		s.bus="EfecteHan"
		foley.append(s)
	var player_fx=foley[next_fx]
	next_fx=(next_fx+1)%8
	player_fx.volume_db=db
	player_fx.pitch_scale=speed
	player_fx.stream=sounds[tag]
	player_fx.play()

func tarot_fx(id):
	cue(ARCANA[id],-4.,.91+.038*(id%6))
	cue("carte",-15.,.88+.021*id)

func paper(card):
	cue(["carte","Carton","carte","Carton"][card.y],-6.,.79+card.x*.029+card.y*.021)
	if card.x in [0,10,11,12]:cue(["Cal","cheie","Jetoane","Relicva1"][[0,10,11,12].find(card.x)],-14.)

const Tales=preload("res://Han/taifas.gd")
var chatting=false
var speaker=-1
var tale=-1
var turns=[]
var verse=-1
var chat_time=0.
var paused_chat=false
var recent_line={}
var quote_time=0.
const Clues=preload("res://Han/marturii.gd")
@onready var theatre=hud.get_node("Taifas")
const PEOPLE=["Sah","File","Caseta","Purcar","Ion","Vasile","Bora","Ancuta","Zavor","Martor","Liber","Taraf"]
# A walk-up starts a private exchange. Navigation and returning from a shop
# show the actions directly, so a conversation cannot start itself again.
var pending_action:Callable
var last_intro={}
func cipri_talk():
	var lines=[
		["Szia! Cipri vagyok. Kérsz egy kortyot?","A kulacs az enyém. A kupakot megtarthatod."],
		["Azt hitted, vizet hoztam?","Szilvából van. Minden körben más az ereje."],
		["Nicu még mindig zuhanyozik?","Megmondtam neki, hogy előbb vetkőzzön le."],
		["Bora már vár rád. De előbb velem játszol.","Ha nyersz, a festett kulacsot is megkapod."]]
	var n=(last_intro.get("Cipri",0)+randi_range(1,3))%4
	if person=="Cipri":
		lines[3]=["Előbb győzd le Nicut!","Utána a nagy asztalnál várlak."]
	if not last_intro.has("Cipri"):n=0
	last_intro.Cipri=n
	pending_action=leave if person=="Cipri" else purcar
	speaker=9
	turns=[[9,lines[n][0]],[9,lines[n][1]]]
	tale=-1
	verse=-1
	paused_chat=false
	chatting=true
	chat_next()

func meet(k):
	if k=="Purcar" and seats[0]==6 and not data.rest:
		person=k
		conversation(k)
		cipri_talk()
		return
	if k not in PEOPLE:
		visit(k)
		return
	if k in ["Sah","File"]:
		upper.approach(k)
		var is_book=k=="File"
		pending_action=upper.story if is_book else upper.chess_menu
		var lines=[
			["Mă întrebi de ce mi-am adus calul în han?","Afară îngheață. Aici sare în L."],
			["Am pus o picătură de Bora în ginul roz.","După trei mutări aflăm dacă mai văd diagonala."],
			["Niciun rege n-a ieșit singur din colțul ăla.","Dar tu ai albele. Hai să vedem."],
			["Nu-mi spune că te-a trimis Matei.","El încă încearcă să dea palmă peste nebun."]]
		if is_book:
			lines=[
				["ce vrei coaie?","like daca ma bati la astea 3 jocuri ig o sa ti dau ceva"],
				["iar tu? hai că ți-am păstrat locul.","am desenat o livadă aici și acuma se aud păsări din carte. legit."],
				["să nu-mi zici că te-a trimis răzvan.","a stat o oră la firul ăla și tot în colț a rămas."],
				["bro, știi de ce n-are hanul primăvară?","am îndoit colțul paginii și de atunci ninge. mă ajuți sau ce facem?"]]
		var ix=(last_intro.get(k,randi_range(0,3))+randi_range(1,3))%4
		if is_book and not last_intro.has(k):ix=0
		last_intro[k]=ix
		speaker=8 if is_book else 7
		turns=[[speaker,lines[ix][0]],[speaker,lines[ix][1]]]
		tale=-1
		verse=-1
		chatting=true
		chat_next()
		return
	var who={"Purcar":seats[0],"Ion":seats[1],"Vasile":seats[2],"Bora":seats[3],"Ancuta":4,"Zavor":5,"Martor":5,"Liber":5,"Taraf":6,"Caseta":2}.get(k,-1)
	if who<0 or (data.rest and k=="Purcar"):
		visit(k)
		return
	person=k
	conversation(k)
	pending_action=visit.bind(k)
	chat_start(who,-1,true)

func chat_invite(title,by,opts):
	if person in ["Sah","File","Caseta"]:return
	if chatting or game_view or game_confirm or person not in PEOPLE:return
	var who=CAST_NAMES.find(title)
	if title=="Masa lui Bora":who=3
	if title=="B&G  ·  Luca și Guzu":who=6
	if title=="Necunoscutul":who=5
	if title==CAST_NAMES[6]:return
	if who<0 or opts.size()>=6:return
	if by.begins_with("ZIUA ") or by.begins_with("LA MASĂ") or by.begins_with("CRAMĂ") or by.begins_with("LĂUTARII") or by in ["HANGIUL","DIN SPATELE GRATIILOR","DINCOLO DE UȘĂ","DUPĂ ULTIMA SEARĂ"]:
		if who in WITNESSES and thread_ready(who):
			opts.insert(opts.size()-1,[Letter.EVENTS[who][0],witness.bind(who)])
		else:opts.insert(opts.size()-1,["Mai spune-mi ceva",chat_start.bind(who)])

func stage_panel(title,body,by):
	if person in ["Sah","File","Caseta","SomnRobi","CadaNicu","Cipri"] and cinematic:pass
	elif phase=="offer" or not cinematic or game_view or game_confirm or person not in PEOPLE:return false
	if person not in ["Sah","File","Caseta","Cipri"] and not chatting and not (by.begins_with("FIRUL ROȘU") or by.begins_with("ZIUA ") or by.begins_with("LA MASĂ") or by.begins_with("CRAMĂ") or by.begins_with("LĂUTARII") or by in ["HANGIUL","DIN SPATELE GRATIILOR","DINCOLO DE UȘĂ","DUPĂ ULTIMA SEARĂ","POVEȘTILE HANULUI","O DATORIE","TAINA HANGIULUI","TOCMEALĂ","LA POVEȘTI","ÎNCĂ UN PAHAR","ULTIMA DATORIE","DOUĂ TAINE","PURCAR","REPERTORIU"]):return false
	dialog.hide()
	player_badge.hide()
	theatre.show()
	theatre.get_node("Cine").text=title+"     ◆     "+by.capitalize() if by.contains("LEI") or by.begins_with("FIRUL ROȘU") else title
	if by in ["HANGIUL","PURCAR","TOCMEALĂ","POVEȘTILE HANULUI"] and not chatting:
		theatre.get_node("Cine").text+="    ◆    %d LEI"%data.coins
	var line=theatre.get_node("Cuvinte")
	line.visible_ratio=1.
	line.text=body
	line.add_theme_font_size_override("font_size",18 if body.length()>163 else 21)
	for i in 6:
		var b=theatre.get_node("Aleg").get_child(i)
		b.visible=i<choices.size()
		if b.visible:
			b.text=buttons[i].text
			b.disabled=buttons[i].disabled
			b.add_theme_font_size_override("font_size",15 if b.text.length()>49 else 17)
	return true

var offered=[]
func topics(id,rotate=false):
	chat_stop()
	speaker=id
	var pool=topic_pool(id)
	pool.shuffle()
	if rotate:
		var last=offered.duplicate()
		pool.sort_custom(func(a,b):return int(a in last)<int(b in last))
	var clue=thread_ready(id)
	offered=pool.slice(0,2 if clue else 3)
	var opts=[]
	if clue:opts.append([Letter.EVENTS[id][0],witness.bind(id)])
	for n in offered:
		opts.append([Tales.STORIES[n][0][1],chat_start.bind(id,n)])
	if pool.size()>3:opts.append(["Altă întrebare…",topics.bind(id,true)])
	opts.append(["Înapoi",chat_menu])
	opts.append(["Închei discuția    ·    Esc",leave])
	panel(speaker_name(id),["Zi, te ascult. Am pus fierul la răcit.","Mai am vreme. Lupu știe singur drumul acasă.","Dacă tot ne-am uscat, întreabă-mă.","Ai o întrebare pentru mine?","Pentru o vorbă bună, las și barul.","Mai încet. Se aude prin ziduri.","Până-și drege vioara, avem timp."][id],opts,"LA POVEȘTI")

func speaker_name(id):
	if id==9:return CAST_NAMES[6]
	if id>=7:return "Răzvan" if id==7 else "vr"
	return "Tu" if id<0 else ("B&G" if id==6 else CAST_NAMES[id])

func get_actor(id):
	if id==6 and person=="Cipri":return aftermath.guest
	if id==4:return host
	if id==5:return captive
	var index=seats.find(id)
	return [actor,$Oaspeti/Ion,$Oaspeti/Vasile,$Oaspeti/Bora][index] if index>=0 else null

func topic_pool(id):
	var done=data.chats.get(id,[])
	if done.size()>=Tales.STORIES.size():done=[]
	var pool=range(Tales.STORIES.size()).filter(func(n):return n not in done)
	if pool.size()>3:pool.erase(data.previous_topic)
	return pool

func start_topic(id,chosen=-1):
	var done=data.chats.get(id,[])
	if done.size()>=Tales.STORIES.size():done=[]
	var choice=chosen if chosen>=0 else topic_pool(id).pick_random()
	done.append(choice)
	data.chats[id]=done
	data.previous_topic=choice
	return choice

func dialogue_length(line):
	return clampf(2.2+.34*line.split(" ",false).size(),6.3,9.6)

const AGAIN=["Și cum s-a terminat meciul ăla?","Așa face mereu?","Tot te gândești la asta?","Și Lupu ce-a făcut?","Ți s-a mai întâmplat?","Cum ați scos-o la capăt?","Ai încercat și tu?","Ții minte ce-a urmat?","Au mai rămas bani?","Și tu ce faci când îți pică?","Și de unde-l ai?","Nu ți s-a părut ciudat?","Ai așteptat mult?","Asta ți-ai dori?","Cum de mai țineți minte?","Tot aici, la han?"]
func build_story(id,topic):
	var entry=Tales.STORIES[topic]
	var tail=Clues.TRAIL[topic]
	return [[-1,entry[0][1]],[id,entry[id+1][0]],[-1,AGAIN[topic]],[id,entry[id+1][1]],[-1,tail[0]],[id,tail[id+1]]]

func chat_start(id,chosen=-1,opening=false):
	if not opening:pending_action=visit.bind(person)
	speaker=id
	tale=start_topic(id,chosen)
	turns=build_story(id,tale)
	if opening:turns=turns.slice(1,4)
	paused_chat=false
	verse=-1
	chatting=true
	commit()
	chat_next()

func chat_next():
	if not chatting:return
	if text_reveal:text_reveal.kill()
	ui.get_node("Replici").visible_ratio=1.
	verse+=1
	paused_chat=false
	if verse>=turns.size():
		var action=pending_action
		chat_stop()
		if action.is_valid():action.call()
		else:leave()
		return
	$Murmur.stop()
	var current=turns[verse]
	var id=current[0]
	chat_time=dialogue_length(current[1])
	var face="res://Tarot/00-verso.png"
	if id>=0:
		if id<6 or id==9:
			var slot=6 if id==9 else id
			face=cast_art[slot].get_frame_texture("asteptare",0)
			var ch=get_actor(slot)
			if ch:
				gesture(ch,"vorba" if verse%2 else "gest")
		else:face="res://Tarot/21-bacsisul.png"
		voice(id)
	panel(speaker_name(id),current[1],[["Mai departe   ›",chat_next],["Închei discuția",leave]],"TAIFAS",face)
	var txt=theatre.get_node("Cuvinte") if theatre.visible else ui.get_node("Replici")
	txt.visible_ratio=0.
	if text_reveal:text_reveal.kill()
	text_reveal=create_tween()
	text_reveal.tween_property(txt,"visible_ratio",1.,minf(1.6,.02*current[1].length()))
var text_reveal:Tween
func voice(id):
	if mute or skip_sound:return
	var who=["Taraf","Sah","File","Cipri"][id-6] if id>=6 else CAST_IDS[id]
	grumble(who)

func chat_menu():
	chat_stop()
	visit(person)

func chat_stop():
	pending_action=Callable()
	theatre.hide()
	$Murmur.stop()
	if not chatting:return
	if text_reveal:text_reveal.kill()
	ui.get_node("Replici").visible_ratio=1.
	chatting=false
	chat_time=0.

func dialogue_tick(dt):
	if quote_time>0.:
		quote_time-=dt
		hud.get_node("Replica").modulate.a=clampf(quote_time*2.,0.,1.)
		if quote_time<=0. or not game_view:
			quote_time=0.
			hud.get_node("Replica").hide()

# Shuffle, player's slap, my slap, pressure, loss, win.
const QUIPS=[
 ["Mânecile sus, să te văd.|Acum vedem cine ține ritmul.","Aoleu, asta pișcă!|Mai ușor, că n-am mâna de fier.","Te-am citit după cot.|Iar te-ai uitat la sticlă.","Gata cu gluma.|Dă-mi o clipă, văd două mese.","Mi-aduci un prosop?|Robi, ține-mi scaunul!","Hai că-ți dau eu apă.|Mâine vii cu ambele mâini!"],
 ["Când latră Lupu, începem.|Încă o dată, pe îndelete.","Mai iute ca un ied!|Parcă te-a învățat câinele meu.","Am avut timp să le și număr.|Te grăbești și pierzi turma.","Lupu, tu vezi care-i apa?|Mă cam ia somnul.","Mă culc oleacă lângă Lupu.|Zi-i lui Nicu că-i rândul lui.","Ia și tu o gură de aer.|La munte te obișnuiești cu asta."],
 ["Ți-aduci aminte regula din curte?|Ia vezi unde pune apa.","Ai avut noroc, mă!|Tot așa făceai și la școală.","Ți-am zis că te prind.|Și tu care ziceai că-s lent.","Acum alerg eu după tine.|Unde mi-am pus felinarul?","Gata, suntem chit.|Bine, mă. Mă las de alergat.","Hai, sus. Am glumit.|Ți-am păstrat locul."],
 ["Nu te uita la inel. La cărți.|Am lăsat una pentru tine.","Asta n-am trecut-o în registru.|Frumos. Dar mai ai de ales.","Știam dinainte să dai.|Casa îți mulțumește.","Acum se joacă pe datorie.|Să mai aducă cineva o Bora.","Azi plătește casa.|Petruț știa. Tot timpul a știut.","Am știut ce-o să alegi.|Mai trec un rând în registru."],
 ["Ei îi plăcea ceașca din mijloc.|Am amestecat cu ochii închiși.","Mara dădea tot cu stânga.|Am auzit iar râsul ei.","N-aveam de gând să câștig.|Din obișnuință. Iartă-mă.","Pentru cine mai țin eu hanul?|Ultima tură. Pe urmă plec.","În sfârșit pot să plec.|Să lași focul aprins.","Azi îmi mai ții de urât.|Iar mi-e greu să-nchid."],
 ["Număr după zgomotul cheii.|Sub han se aude fiecare gest.","Ai învățat să pășești încet.|N-am auzit când ai ridicat-o.","Gratiile m-au învățat să ascult.|Îți aud inima de aici.","Întorc cheia a doua oară.|De-aici nu mai am nimic de pierdut.","Tu ai cheia, tu hotărăști.|Acum citește ultimul rând.","Ai grijă la trepte.|Nu încui. Mie mi-a ajuns."],
 ["Keverjünk!|Kezdhetjük?","Ez gyors volt!|Szép volt!","Én voltam az első!|Lassan járj!","Kettőt látok…|Melyik az én poharam?","Tiéd a mestervadász.|Nyertél. Keresd Borát!","Egészségedre!|Majd legközelebb!"],
]
func duel_line(event,seconds=2.3):
	var id=seats[0]
	var key=id*10+event
	var pick=1-recent_line[key] if recent_line.has(key) else randi_range(0,1)
	recent_line[key]=pick
	var label=hud.get_node("Replica")
	label.text=("Cipri" if id==6 else CAST_NAMES[id].split(" ")[0])+"    ·    "+QUIPS[id][event].split("|")[pick]
	label.modulate.a=1.
	label.show()
	quote_time=seconds
	voice(9 if id==6 else id)

const Letter=preload("res://Han/scrisoare.gd")

func thread_count():
	var n=0
	for id in 4:
		if "fir_"+str(id) in data.keys:n+=1
	return n

func thread_ready(id):
	if id>=4:return data.day>=1 or "fir_2" in data.keys
	return data.day>ORDER.find(id) or "fir_"+str(id) in data.keys

func open_notes():
	var body=""
	for id in WITNESSES:
		body+=CAST_NAMES[id]+"\t"+(Letter.OBJECTS[id] if "fir_"+str(id) in data.keys else ("Cere o mărturie" if thread_ready(id) else "Câștigă duelul"))+"\n"
	body+="\n"
	if thread_count()==4:body+="Du asul la ușa mare după victoria cu Bora."
	else:body+="După fiecare duel câștigat, întreabă-l pe rival despre obiectul lăsat pe masă."
	panel("Firul roșu",body,[["Înapoi la jurnal",journey],["Închid",leave]],"MĂRTURII   ◆   %d / 4"%thread_count(),"res://Han/Cheie.png")

func witness(id,branch=-1):
	chat_stop()
	speaker=id
	var page=Letter.EVENTS[id]
	var opts=[]
	if branch<0:
		for i in [2,4]:opts.append([page[i],witness.bind(id,i)])
	else:
		var flag="fir_"+str(id)
		if flag not in data.keys:
			data.keys.append(flag)
			commit()
			sound("carte",-4)
		var other=6-branch
		opts.append([page[other],witness.bind(id,other)])
	opts.append(["Mai am o întrebare",topics.bind(id)])
	opts.append(["Închei discuția    ·    Esc",leave])
	var npc=get_actor(id)
	if npc:gesture(npc,"gest" if branch<0 else "vorba")
	$Murmur.stop()
	voice(id)
	var line=page[1] if branch<0 else page[branch+1]+"\n"+page[6]
	panel(speaker_name(id),line,opts,"FIRUL ROȘU   ◆   "+Letter.OBJECTS[id].to_upper())

func letter_choice():
	if data.day<ORDER.size() or thread_count()<4:return
	panel("A cincea mână","Cerneala se dezgheață sub degetul tău. „Am ajuns cu bine. Spune-i atât. Drumul vreau să-l țin pentru mine. Mara.”\nDe sub semnătură se ivește scrisul tău. „Și dacă uit iar?”",[["Ard adresa și-i spun lui Purcar",send_letter.bind(0)],["Îmi las o scrisoare pentru la iarnă",send_letter.bind(1)],["Pun asul înapoi",exit_story]],"FIRUL ROȘU   ◆   4 / 4",R.art(19))

func send_letter(path):
	if data.day<ORDER.size() or thread_count()<4:return
	sound("carte")
	end_story(7+path)

const GLASS_STYLE=[0,3,1,4,5,6,2,3,4,7,5,1,1,3,2,6,4,7,5,0,7,5]
const EFFECTS=["Unde în pahar","Gheață spartă","Vârtejul lui Bora","Vedere dublă","Tunel de fum","Aur topit","Oglinzi de absint","Podeaua fuge"]
var lingering=-1
var older=-1
func remember_glass(id):
	if last_drink>=0 and GLASS_STYLE[id]!=GLASS_STYLE[last_drink] and (data.alcohol>0 or aftertaste>0. or data.shots>1):
		older=lingering
		lingering=GLASS_STYLE[last_drink]
	last_drink=id
var fx_show=false
var fx_from_title=false
var test_style=0
var test_amount=4
var motion=0
var blend_test=false
var saved_rolls=0.
func test_fx(from_title):
	if from_title:velvet.page_fx.flip()
	fx_show=true
	fx_from_title=from_title
	saved_rolls=rolls
	if from_title:
		menu.hide()
		game_confirm=true
	hud.get_node("Centru").hide()
	meter.hide()
	fx_page()
func preview_key(key):
	match key:
		KEY_TAB,KEY_SPACE:fx_toggle()
		KEY_C:
			blend_test=not blend_test
			fx_page()
		KEY_LEFT,KEY_A:fx_page(-1)
		KEY_RIGHT,KEY_D:fx_page(1)
		KEY_UP,KEY_W:fx_strength(1)
		KEY_DOWN,KEY_S:fx_strength(-1)
func fx_strength(way):
	test_amount=posmod(test_amount+way,5)
	fx_page()
func fx_toggle():
	dialog.visible=not dialog.visible
	if not dialog.visible:mode="preview"
	fx_page()
func fx_motion():
	motion=(motion+1)%3
	fx_page()
func fx_page(direction=0):
	test_style=posmod(test_style+direction,EFFECTS.size())
	var brief=hud.get_node("Proba")
	var label=("Mix  ·  " if blend_test else "")+"%02d / 08    ◆    %d%%"%[test_style+1,test_amount*25]
	brief.visible=not dialog.visible and mode=="preview"
	if brief.visible:
		brief.text=EFFECTS[test_style]+"    ·    "+label+"     |     A / D  efect     W / S  intensitate     C  mix     Tab  meniu     Esc  ieși"
		return
	var sources=[]
	for i in GLASS_STYLE.size():
		if GLASS_STYLE[i]==test_style:sources.append(DRINKS[i])
	panel(EFFECTS[test_style],", ".join(sources)+"\nA și D schimbă efectul. W și S schimbă intensitatea. C combină trei efecte.",[["‹   Efectul precedent",fx_page.bind(-1)],["Efectul următor   ›",fx_page.bind(1)],["Intensitate   ·   %d%%"%(test_amount*25),fx_strength.bind(1)],["Pe tot ecranul    ·    Tab",fx_toggle],["În joc    ·    "+["Normal","Redus","Oprit"][motion],fx_motion],["Înapoi    ·    Esc",exit_fx]],"PROBĂ    ◆    "+label,R.art(GLASS_STYLE.find(test_style)))
	player_badge.hide()
func exit_fx():
	fx_show=false
	rolls=saved_rolls
	hud.get_node("Proba").hide()
	if fx_from_title:title_screen()
	else:
		meter.show()
		journey()

func trace(id):
	var title=["Ițele grajdului","Artesia"][id]
	var msg=["O cută din funie ascunde un bilețel scris de Mara. „Cine-a văzut lumina în baia camerei 1 să caute în spatele ochiului. Nu pe geam, Matei.”","Un fir de apă rece. Pe mâner e încrustat numele Marei. Pe dosul plăcuței se vede un soare, la fel ca pe butoiul din stânga lăutarilor."][id]
	sound("Relicva11" if id else "Taina")
	panel(title,msg,[["Mai caut",leave]],"ÎNSEMNĂRILE MAREI","res://Han/Cheie.png")

var gallery=false
var gallery_home=false
var reel=[]
var old_gate=false
func gallery_open(from_menu):
	if from_menu:velvet.page_fx.flip()
	gallery=true
	gallery_home=from_menu
	projector_page=0
	old_gate=doors.Zavor
	game_confirm=from_menu
	menu.hide()
	meter.hide()
	gallery_page()
var projector_page=0
const FILMS=["Ultima comandă","Omul din cameră","Noul proprietar","Hanul nu te lasă","Colecționarul","Soarele de sub han","Ultimul foc","A cincea mână · Adresa","A cincea mână · Plicul","Livada din carte"]
func gallery_page(page=-1):
	if page!=-1:
		if game_confirm:velvet.page_fx.flip(page==0)
		projector_page=page
	reel=[]
	var options=[]
	if projector_page==0:
		options=[["Toate cele 10, pe rând",gallery_play.bind(range(10))],["Finalurile de la han",gallery_page.bind(1)],["Sticle și incendii",gallery_page.bind(2)],["Cele două alegeri ale Marei",gallery_page.bind(3)],["Livada din carte",gallery_play.bind([9])]]
	else:
		var list=[[0,1,2,3],[4,5,6],[7,8]][projector_page-1]
		for i in list:options.append([FILMS[i],gallery_play.bind([i])])
		options.append(["Înapoi la listă",gallery_page.bind(0)])
	options.append(["Ieși    ·    Esc",gallery_close])
	panel("Toate finalurile","Inclusiv cele nedescoperite. Proiecția nu schimbă salvarea. Spațiu trece la filmul următor. Esc oprește seria.",options,"F8    ◆    CAMERA DE PROIECȚIE","res://Han/Cheie.png")
	player_badge.hide()
func gallery_play(list):
	reel=list.duplicate()
	var id=reel.pop_front()
	if id==1:door("Zavor",true,true)
	end_story(id)
func replay_cut_done():
	door("Zavor",old_gate,true)
	film.set_shader_parameter("ameteala",0.)
	if reel:
		mode="transition"
		gallery_play.call_deferred(reel)
	else:gallery_page()
func gallery_close():
	if game_confirm:velvet.page_fx.flip(true)
	gallery=false
	game_confirm=false
	if gallery_home:title_screen()
	else:leave()

const TALENTS=["Rezistență","Reflexe","Premiu","Tocmeală"]
const GALLERY_INFO=["+3 la limita de rezistență, până la 100. Datoria cărților rămâne.","Încă 35 ms să prinzi perechea înaintea adversarului.","Primești încă 3 lei la fiecare victorie.","Cu 1 leu mai puțin pentru fiecare schimbare de ofertă."]
const PORTRAIT_SIN=[0,1,2,6,3,5,4,0]
const WALL_NAMES=["Lanul","Negustorul","Călărețul","Secerișul","Călătoria","Florile","Portul","Ultima scrisoare"]

func talent(i):
	return int(data.paintings.get(i,0))+int(data.paintings.get(i+4,0))

func view_art(k):
	person="Tablou"+str(k+1)
	var sin_id=PORTRAIT_SIN[k]
	var skill_id=k%4
	var lvl=int(data.paintings.get(k,0))
	var cost=[14,27,42,0][lvl]
	var locked=lvl>=3 or (skill_id==0 and base_resistance()>=100)
	var desc=GALLERY_INFO[skill_id]+"\nRezistență acum  %d   ·   Rang  %d / 3"%[resistance(),lvl]
	var opts=[["La limită" if locked else TALENTS[skill_id]+"    +    "+str(cost)+" lei",learn_art.bind(k),locked or data.coins<cost],["Păcat    ·    "+SINS[sin_id],sin_page.bind(sin_id)],["Las tabloul",leave]]
	panel(WALL_NAMES[k],desc,opts,"CAMERA %d   ◆   %d LEI"%[k+1,data.coins],"res://Tarot/"+ART[sin_id]+".png")

func learn_art(k):
	var lvl=int(data.paintings.get(k,0))
	if lvl>=3 or (k%4==0 and base_resistance()>=100):return
	var cost=[14,27,42][lvl]
	if data.coins<cost:return
	data.paintings[k]=lvl+1
	pay(cost)
	view_art(k)

func base_resistance():
	return mini(100,80+2*(data.level-1)+power(9)+3*talent(0))+(15 if 0 in data.pages else 0)

func drink_sin(tag='',resume=Callable(),clear=false):
	theatre.hide()
	var cup=tray[0].duplicate()
	mode="ritual"
	dialog.hide()
	hud.get_node("Benzi/Sub").text=tag if tag else "Păcatul se prinde de tine.    ◆    "+SINS[idx]
	hud.get_node("Benzi/Pas").hide()
	hud.get_node("Benzi").show()
	cam.add_child(cup)
	cup.visible=true
	if clear:
		for i in cup.mesh.get_surface_count():
			var source=cup.get_active_material(i)
			if source and (source.resource_name.contains("Lichid") or source.resource_name.contains("Smarald")):
				var water_mat=StandardMaterial3D.new()
				water_mat.albedo_color=Color(.19,.727,.937)
				water_mat.metallic=.316
				water_mat.roughness=.123
				cup.set_surface_override_material(i,water_mat)
	cup.position=Vector3(.09,-.23,-.411)
	cup.rotation=Vector3.ZERO
	var glow=OmniLight3D.new()
	cup.add_child(glow)
	glow.position=Vector3(0,.088,.023)
	glow.light_color=Color(.226,.741,1.) if clear else Color(.286,1.,.208)
	glow.omni_range=.32
	glow.light_energy=1.28
	var tw=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cup,"position",Vector3(.004,-.026,-.283),.59)
	tw.tween_interval(.36)
	tw.tween_callback(sound.bind("LaMasa"))
	tw.tween_property(cup,"rotation:x",.99,.53)
	tw.parallel().tween_property(cup,"position",Vector3(.001,-.07,-.15),.53)
	tw.tween_callback(func():twist=.46)
	tw.tween_property(cup,"position",Vector3(.126,-.445,-.371),.56)
	await tw.finished
	cup.queue_free()
	hud.get_node("Benzi/Sub").text=""
	if not cinematic:hud.get_node("Benzi").hide()
	if resume.is_valid():resume.call()
	else:sin_page(idx)

# Oferta zilei. The room lock and the reward belong to this life.
const Run=preload("res://Han/fuga.gd")
var sprint
var sigil
var road_key
var bar_guest
var bar_double
var guest_tw:Tween

func setup_escape():
	var decor=preload("res://Decor/Fuga.glb").instantiate()
	add_child(decor)
	var panel_back=decor.get_node("Friza")
	panel_back.reparent(self)
	var special=decor.get_node("FereastraUnu")
	special.reparent(self)
	special.position=Vector3(-11.907,5.489,-16.44)
	special.rotation.y=PI/2
	var window=decor.get_node("Vitraliu")
	window.reparent(self)
	window.position=Vector3(-13.978,-1.471,-.957)
	road_key=decor.get_node("Legamant")
	road_key.reparent(self)
	road_key.rotation.y=PI
	road_key.position=TARGETS.CheieIan[0]
	pool(road_key.position-Vector3(0,0,.24),Color(1.,.51,.06),.856,1.08)
	sigil=decor.get_node("Sigiliu")
	sigil.reparent(self)
	sprint=Run.new()
	add_child(sprint)
	sprint.setup(self,decor)
	sync_oath()

func room_id(n):
	return "UsaDoi" if n==2 else "Usa"+str(n)

func sync_oath():
	if not sigil:return
	sigil.visible=data.vow in range(1,9)
	if sigil.visible:
		var id=room_id(data.vow)
		sigil.position=TARGETS[id][0]+Vector3(0,-.076,.164)
		if doors[id]:door(id,false,true)
	road_key.visible=not data.bronze and not data.vow and 20 not in data.unlocked

func ian_hint():
	if 20 in data.unlocked:return "Acum cere-i lui Purcar o carafă cu apă. Costă 3 lei." if data.shots else "Ai sticla lui Ian pentru toată seria. La ladă poți îmbunătăți cartea ei."
	if data.shots<3:return "Trei păhărele la bar, apoi caută cheia de pe stâlpul de lângă lăutari, în beci."
	if not data.bronze and not data.vow:return "Caută cheia pe stâlpul din stânga scenei din beci, lângă lăutari."
	if not data.vow:return "Intră în orice cameră de sus și întoarce-te spre ușă. Apasă E dinăuntru și alege să te încui cu cheia."
	if data.vow==1:return "Intră în baia camerei 1 și apasă E la geamul din stânga."
	return "Intră în baia camerei %d și apasă E pe geam."%data.vow

func daily_offer():
	if 20 in data.unlocked:
		if data.shots:water_offer()
		else:catalogue(20)
		return
	var txt=["O sută de ani în butoi. Bora zice că i s-a promis acum trei mii. Să vezi ce bucuros e când o cere cineva!","A doua vine cu o picătură în plus. După a treia, caută cheia lângă lăutari.","Ultima! Când vezi două scări, să știi că așa le-am și construit.",ian_hint()][data.shots]
	var opts=[]
	if data.shots<3:opts.append(["Încă un shot    ·    1 leu" if data.shots else "Vreau să încerc    ·    1 leu",daily_shot,data.coins<1])
	opts.append(["Ce legătură are Ian?",ian_details])
	opts.append(["Înapoi la bar",ancuta])
	opts.append(["Mă ridic    ·    Esc",leave])
	panel("Țuică cu picătura lui Bora",txt,opts,"ÎNCĂ UN PAHAR")
	theatre.get_node("Cine").text+="    ◆    %d / 3    ◆    %d LEI"%[data.shots,data.coins]

func ian_details():
	panel("Purcar",ian_hint()+" Dacă te prind, poți încerca iar din aceeași baie.",[["Oferta zilei",daily_offer],["Închei discuția",leave]],"ÎNCĂ UN PAHAR")

func clear_guest():
	if guest_tw:guest_tw.kill()
	if is_instance_valid(bar_double):bar_double.queue_free()
	if is_instance_valid(bar_guest):bar_guest.show()
	bar_guest=null
	bar_double=null

func daily_shot():
	if data.coins<1 or data.shots>=3:return
	data.shots+=1
	pay(1)
	theatre.hide()
	mode="ritual"
	if data.shots==1:
		bar_guest=get_actor(3)
		bar_double=bar_guest.duplicate()
		add_child(bar_double)
		bar_guest.hide()
		bar_double.show()
		bar_double.position=Vector3(2.51,1.398,-2.324)
		bar_double.play("ras")
		guest_tw=create_tween().set_trans(Tween.TRANS_SINE)
		guest_tw.tween_property(bar_double,"position:x",1.197,.76)
		look_at_point(Vector3(.873,1.654,-.682),Vector3(.874,1.44,-2.505),43.,.61)
		hud.get_node("Benzi/Sub").text="Bora    ·    În sfârșit! De trei mii de ani aștept să ciocnim. Hai, noroc!"
		await get_tree().create_timer(.59).timeout
		voice(3)
		await get_tree().create_timer(2.26).timeout
		gesture(bar_double,"ras")
	remember_glass([0,6,6,15][data.shots])
	await drink_sin("Țuică cu picătura lui Bora    ◆    %d / 3"%data.shots,daily_offer)
	if data.shots==3:clear_guest()

func take_pledge():
	if data.shots<3:
		panel("Cheia de pe stâlp","Pe inel sunt trei cești. Pe spate scrie „Oferta zilei la Purcar”.",[["Mă întorc",leave]],"LÂNGĂ LĂUTARI","res://Han/Cheie.png")
		return
	if data.bronze or data.vow or 20 in data.unlocked:return
	data.bronze=true
	sound("Taina")
	sync_oath()
	commit()
	panel("Cheia de aramă",ian_hint()+"
Pierzi accesul la tot ce a rămas înăuntru.",[["Iau cheia",leave]],"BECI    ◆    LÂNGĂ LĂUTARI","res://Han/Cheie.png")

func door_action(k):
	if not k.begins_with("Usa"):return false
	var n=2 if k=="UsaDoi" else int(k.substr(3))
	if data.vow==n:
		say("Camera %d e zălog până pierzi seria."%n,2.4)
		return true
	if not data.bronze or player.position.z> -8.831 or absf(player.position.x-TARGETS[k][0].x)>1.43:return false
	person=k
	panel(str(n),"Dacă pui camera zălog, nu mai poți intra aici până pierzi seria. Rămâi cu ce ai cumpărat deja.",[["Închid normal" if doors[k] else "Deschid ușa",close_plain.bind(k)],["Mă încui cu cheia   ·   %d"%n,confirm_pledge.bind(n)],["Las ușa așa",leave]],"CHEIA DE ARAMĂ","res://Han/Cheie.png")
	return true

func close_plain(k):
	door(k,not doors[k])
	leave()

func confirm_pledge(n):
	var art=TALENTS[(n-1)%4]
	var cost="Pierzi accesul la camera %d, la %s și la obiectele dinăuntru până pierzi seria."%[n,art]
	if n==1 and "secret_Carte" not in data.keys:cost+=" Aici e ascuns registrul pentru duelul cu Purcar."
	panel("Ultima cheie",cost+" Ești sigur?",[["Da, încuie camera %d"%n,seal_room.bind(n)],["Păstrez cheia",leave]],"ZĂLOG","res://Han/Cheie.png")

func seal_room(n):
	var id=room_id(n)
	if absf(player.position.x-TARGETS[id][0].x)>1.43:return
	if not data.bronze or data.vow or player.position.z> -8.831:return
	data.vow=n
	data.bronze=false
	door(id,false)
	sync_oath()
	if n==1 and doors.Arhiva:door("Arhiva",false,true)
	commit()
	leave()
	say(ian_hint(),6)

func locked_inside():
	return data.vow in range(1,9) and 20 not in data.unlocked

func back_in_room():
	var x=-10.5+(data.vow-1)*3.
	door(room_id(data.vow),false,true)
	if data.vow==1:door("Arhiva",false,true)
	door("Dus"+str(data.vow),true,true)
	travel_to(Vector3(x-.129,3.6,-15.705),.99 if data.vow==1 else .141,.133)
	say(ian_hint(),4.3)

func water_offer():
	panel("Purcar","Asta e carafa mare. Bea încet, avem timp. Și lasă cheile pe masă data viitoare.",[["Beau apă    ·    3 lei",water_reset,data.coins<3],["Arată-mi sticla lui Ian",catalogue.bind(20)],["La bar",ancuta],["Mai stau așa",leave]],"ÎNCĂ UN PAHAR")
	theatre.get_node("Cine").text+="    ◆    %d LEI"%data.coins

func water_reset():
	if data.coins<3 or not data.shots or 20 not in data.unlocked:return
	pay(3)
	gesture(host,"servire")
	await drink_sin("Artesia    ◆    Apa îți limpezește privirea",clear_head,true)

func clear_head():
	data.shots=0
	aftertaste=0.
	lingering=-1
	older=-1
	me=0
	commit()
	panel("Purcar","Acum mă vezi o singură dată? Atunci e bine. Sticla lui Ian te așteaptă la masă.",[["Văd sticla",catalogue.bind(20)],["Mersi, Purcar.",leave]],"HANGIUL")

func at_window(k):
	if data.lost:
		say("Întâi spală-te la oglindă. Apoi cere oferta zilei la bar.",4.)
		return
	if 20 in data.unlocked or not locked_inside() or k!="Salt"+str(data.vow):
		panel("Interzis sărit geamul beat",ian_hint(),[["Las geamul",leave]],"DRUMUL LUI IAN")
	else:
		person=k
		panel("Drumul spre casă","Ține W ca să fugi și orientează-te cu mouse-ul. Taie curbele cu A și D. Ține C ca să vezi mașina. Ajungi acasă când vezi numărul 21.",[["Sar pe geam",run_start],["Rămân aici",leave]],"CAMERA %d E ZĂLOG    ◆    ESC  IEȘI"%data.vow)

func run_start():
	if not locked_inside() or person!="Salt"+str(data.vow):return
	dialog.hide()
	theatre.hide()
	player_badge.hide()
	meter.hide()
	toast.hide()
	prompt.hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	sprint.start(TARGETS[person][0])

var table_fx
var test_day=-1
var dizzy_test=false
var practice_home=false
var old_practice={}
var old_saving=false
var old_motion=0
var old_intro=[]
func drink_pressure():
	return alcohol_level()*[1.,.44,0.][motion]

func alcohol_level():
	if dizzy_test:return 1.
	if data.lost:return 0.
	var alcohol=float(me)/maxf(1.,own_cap) if game_view and not quick_cup else float(data.alcohol)/maxf(1.,data.night_cap)
	return clampf(maxf(alcohol,data.shots*.264),0.,1.)

func practice_snapshot(home):
	practice_home=home
	old_practice=data.duplicate(true)
	old_saving=save_enabled
	old_motion=motion
	old_intro=[player.position,yaw,pitch,rolls,lingering,older,last_drink,aftertaste,doors.duplicate(),held_item,money_before]
	save_enabled=false

func preview_day(index,home):
	if index<0 or index>=ORDER.size():return
	if test_day<0 and not dizzy_test:practice_snapshot(home)
	test_day=index
	dizzy_test=false
	motion=old_motion
	chat_stop()
	reset_props()
	quiet_table()
	var run=NEW.duplicate(true)
	run.hard=old_practice.hard
	run.day=index
	run.wins=index
	run.streak=index
	run.level=1+index
	run.coins+=32*index
	run.seen=true
	if index>ORDER.find(6):run.unlocked.append(21)
	data=run
	money_before=run.coins
	rolls=0.
	aftertaste=0.
	last_drink=0
	lingering=-1
	older=-1
	me=0
	rival=0
	sync_prison()
	restore_doors()
	game_confirm=false
	for k in ["Zavor","Arhiva","Dop","Baie"]:door(k,false,true)
	start(true)

func dizzy_mode():
	if dizzy_test:
		leave_test()
		return
	if mode not in ["menu","walk"] or gallery or fx_show:return
	if test_day<0:practice_snapshot(mode=="menu")
	test_day=-1
	dizzy_test=true
	motion=0
	data=NEW.duplicate(true)
	data.seen=true
	data.alcohol=79
	data.night_cap=80
	rolls=1.
	last_drink=1
	sync_prison()
	seat_guests(0)
	travel_to(Vector3(0,0,2.52),0,-.106)

func leave_test():
	test_day=-1
	dizzy_test=false
	held_item=old_intro[9]
	money_before=old_intro[10]
	fire_bucket.visible=held_item!="Jar" and old_practice.day==0
	ember_flask.visible=held_item!="Spirt" and old_practice.day==0
	data=old_practice
	save_enabled=old_saving
	motion=old_motion
	rolls=old_intro[3]
	lingering=old_intro[4]
	older=old_intro[5]
	last_drink=old_intro[6]
	aftertaste=old_intro[7]
	for k in old_intro[8]:
		if doors[k]!=old_intro[8][k]:door(k,old_intro[8][k],true)
	sync_oath()
	sync_prison()
	seat_guests(current_day())
	if practice_home:title_screen()
	else:travel_to(old_intro[0],old_intro[1],old_intro[2])

func current_day():
	return maxi(0,data.day-int(data.rest))

func rest_prompt():
	panel(opponent,"Ai jucat destul. Sus, în orice cameră deschisă, uită-te la pat și apasă E. După somn te așteaptă "+CAST_NAMES[ORDER[data.day]]+".",[["Merg la patul din camera 1",go_to_bed],["Mai stau în han",leave]],"LA MASĂ   ◆   NOAPTEA %d"%data.day)

func go_to_bed():
	if not data.rest:return
	if locked_inside():
		say("Descuie ușa sau dormi în camera în care ești.",3.)
		return
	if not doors.Usa1:door("Usa1",true,true)
	travel_to(Vector3(-10.63,3.6,-9.41),-.79,-.56)
	focus_world()
	say("Privește patul și apasă E ca să închei ziua.",3.)

func bed_menu(n):
	if not data.rest:return
	panel("Camera "+n,"Coboară obloanele. Dimineață începi de la zero, cu "+CAST_NAMES[ORDER[data.day]]+". Păstrezi sticlele și datoria cărților.",[["Dorm până dimineață",sleep_now],["Mai am ceva de făcut",leave]],"ZIUA %d    ◆    ALCOOLEMIE %d / %d"%[data.day,data.alcohol,data.night_cap])

func sleep_now():
	if not data.rest or not person.begins_with("Pat"):return
	mode="transition"
	dialog.hide()
	fade.show()
	fade.modulate.a=0.
	hud.get_node("Centru").hide()
	await create_tween().tween_property(fade,"modulate:a",1.,.51).finished
	data.rest=false
	data.alcohol=0
	data.shots=0
	data.night_cap=resistance()
	me=0
	aftertaste=0.
	rolls=0.
	older=-1
	lingering=-1
	seat_guests(data.day)
	commit()
	sound("Taina",-7)
	await get_tree().create_timer(.39).timeout
	await create_tween().tween_property(fade,"modulate:a",0.,.61).finished
	fade.hide()
	travel_to(player.position,yaw,pitch)
	say("ZIUA %d   ◆   %s te așteaptă la masă."%[data.day+1,opponent],5.)

var fire_bucket
var ember_flask
var held_item=""
func place_secrets():
	TARGETS["Jar"]=[Vector3(-6.33,.48,-2.034),1.645,"Găleata cu jar"]
	TARGETS["Spirt"]=[Vector3(-1.41,1.12,-1.69),1.534,"Sticla fără etichetă"]
	TARGETS["Soba"]=[Vector3(-5.4,.887,-2.27),1.977,"Privește focul"]
	for i in 2:TARGETS["Cazan"+str(i)]=[Vector3(.874,-2.02,[5.153,12.081][i]),2.039,"Privește cazanul"]
	fire_bucket=$Mobilier/Galeata
	ember_flask=$Mobilier/Spirt

func secret_item(k):
	if k=="Jar" or k=="Spirt":
		held_item=k
		fire_bucket.visible=k!="Jar"
		ember_flask.visible=k!="Spirt"
		sound("LaMasa")
		say("Jarul din vatră   ◆   Cazanele sunt în dreapta beciului." if k=="Jar" else "Sticla fără etichetă   ◆   Vatra lui Purcar e lângă bar.",5.)
		return
	var boiler=k.begins_with("Cazan")
	panel("Soarele de aramă" if boiler else "Ultimul foc","Pe zid apare umbra unui han care arde. Dacă treci mai departe, vezi un final secret.",[["Arunc jarul în cazan" if boiler else "Arunc sticla în foc",end_story.bind(5 if boiler else 6)],["Mă răzgândesc",leave]],"TAINA PRIMEI SERI","res://Han/Cheie.png")

func reset_props():
	held_item=""
	fire_bucket.show()
	ember_flask.show()
