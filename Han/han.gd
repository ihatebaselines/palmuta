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
const DRINKS=["Țuică","Vișinată","Gin","Coacăzată","Tequila","Kamikaze","Bora","Vin roze","Șpriț","Bombardino","Limoncello","Vodcă","Lime Vodka","Gin roz","Afinată","Absint","Cornată","Pălincă de lună","Mied","Socată","Băutura lui Ian","mestervadász","Someș Votka","Paper Whiskey", "Amaretto", "Jäger cu Fanta", "Tokaji Aszú", "SpecialBora", "Malibu", "Sake", "Absintul Temniței"]
const TITLES=["Pruna de aur","Două vișine","Busola","Ciorchine rubiniu","Agava","Aripile","Vârtejul","Trandafirul","Soarele","Fitilul","Lămâia","Ciocanul lui Thor","Inelul verde","Inima","Ciorchinele","Ochiul","Cornul roșu","Semiluna","Fagurele","Floare de soc","Whiskey de stejar","Plosca vânătorului","Apa de sub pod","Sigiliul de ceară", "Luna lupului", "Cerbul de foc", "Via din Tokaj", "Noaptea violetă", "Apusul", "Floare de cireș", "Cheia verde"]
const COST=[0,12,16,19,22,25,32,14,18,42,26,38,33,45,47,57,62,70,78,88,36,0,0,0, 0, 0, 0, 0, 0, 0, 0]
const SINS=["Lăcomia","Avariția","Mândria","Invidia","Mânia","Desfrânarea","Lenea","Clarviziunea","Lăcomia de joc","Paza"]
const RELICS=["Potirul nesățios","Punga negustorului","Oglinda boierului","Ochiul verde","Ciocanul mânios","Inelul roșu","Pendula din cramă","Ochiul lui Petruț","A treia mână","Zaua temniței"]
const PRICES=[18,24,36,45,52,55,61,72,89,97]
const ART=["17-chifla","21-bacsisul","06-cantarul","18-al-treilea-ochi","19-manusa","03-pentru-doi","22-ultimul-tramvai","08-ochiul-de-sticla","12-gemenii","14-dopul"]
var TARGETS={
	"Floarea":[Vector3(-2.319,-1.86,17.583),2.42,"Floarea-soarelui  ·  Limpezime"],
	"Vaza":[Vector3(5.135,4.753,-13.409),2.08,"Vaza cu trandafiri  ·  Limpezime"],
	"CheieIan":[Vector3(-9.24,-1.774,15.863),1.83,"Cheia de aramă"],
	"GeamHan":[Vector3(2.49,1.687,3.257),2.02,"Geamul interzis"],
	"GeamBaie":[Vector3(-13.978,-1.471,-.957),1.83,"Geamul din baie"],
	"Lada":[Vector3(2.78,1.31,-2.83),2.22,"Lada de tarot  ·  Îmbunătățiri"],
	"Bora":[Vector3(6.14,1.31,-1.019),2.28,"Vorbește"],
	"Ochi":[Vector3(-7.474,-1.97,8.818),1.85,"Ochiul verde"],
	"Ciocan":[Vector3(-12.94,-1.977,13.22),1.66,"Ciocanul mânios"],
	"Inel":[Vector3(11.135,4.89,-13.417),1.7,"Inelul roșu"],
	"Taraf":[Vector3(-11,-1.59,16.48),3.12,"B&G  ·  Luca și Guzu"],
	"Dop":[Vector3(-7,-1.96,17.55),2.02,"Învârt roata și deschid ușa"],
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
	"Pivnita":[Vector3(-11.821,-1.449,7.109),2.14,"Pendula din cramă"],
	"Intrare":[Vector3(0,1.55,3.55),1.68,"Ușa hanului"],
	"Toaleta":[Vector3(-12.79,-2.62,-.477),1.96,"Folosesc toaleta"],
	"Lavoar":[Vector3(-14,-2.09,2.46),1.51,"Spală-te pe față"],
	"Martor":[Vector3(-13.107,5.15,-.83),1.31,"Necunoscutul"]}
const SAVE_PATH="user://hanul_1.cfg"
var profile=SAVE_PATH
var leisure=preload("res://Han/Gesturi/ragaz.gd").new()
var exhibit=preload("res://Han/expozitie.gd").new()
const Inspect=preload("res://Han/inspectie.gd")
var inspection
const Ledger=preload("res://Han/palmares.gd")
var album=preload("res://Han/colectie.gd").new()
var evolutions
const History=preload("res://Han/statistici.gd")
const Rematch=preload("res://Han/revansa.gd")
var pact=-1
const Route=preload("res://Han/drumul.gd")
const L=preload("res://Han/legende.gd")
const Bank=preload("res://Han/venit.gd")
const NEW={"tutorial":false,"paths":{},"played":[],"purse":{},"relief_ml":0,"totals":History.EMPTY,"ng_plus":false,"found_cards":[],"badges":[],"unlit":[],"rivals":{},"friendship":{},"ian":false,"soup":false,"curse":false,"caiac":false,"mocan":false,"somes":false,"mix_version":2,"shot_heat":0,"aromas":[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.],"route_version":Route.VERSION,"bilet":false,"memories":[],"pages":[],"elo":1200,"chess":[],"rest":false,"alcohol":0,"night_cap":80,"special_run":false,"shots":0,"bronze":false,"vow":0,"paintings":{},"hard":false,"day":0,"level":1,"xp":0,"bonus_levels":0,"coins":52,"streak":0,"losses":0,"sins":[],"unlocked":[0,1,11],"stories":[],"keys":[],"ending":[],"drink":0,"slots":2,"chats":{},"previous_topic":-1,"sin_levels":{},"card_levels":{},"bonus":false,"lost":false,"seen":false,"told":false,"wins":0,"evidence":false}
var data=NEW.duplicate(true)
var target=""
var person=""
var message_time=0.0
var bathroom_notice=false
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
var bilan=preload("res://Han/bilant.gd").new()
var lesson=preload("res://Han/lectie.gd").new()
var discord_presence=preload("res://Han/discord.gd").new()
var tv
@onready var details=$Bolta
var upper
var bar
var orchestra=preload("res://Han/muzicanti.gd").new()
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
	menu.get_node("Probe").pressed.connect(quick_dizzy)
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
	test_button.text="Amestecă efectele   ·   F9"
	test_button.pressed.connect(test_fx.bind(true))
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
	noroc=preload("res://Han/noroc.gd").new()
	noroc.setup(self)
	orchestra.setup(self)
	gestures.setup(self)
	discord_presence.setup(self)
	details.setup(self)
	breeze.setup(self)
	leisure.setup(self)
	lighting.setup(self)
	album.setup(self)
	bilan.setup(self)
	lesson.setup(self)
	title_screen()
	if get_tree().root.has_meta("plm_shown"):
		get_tree().root.remove_meta("plm_shown")
	elif not test_mode:
		details.intro()

func restore_doors():
	for key in doors:
		if key.begins_with("Usa") or key.begins_with("Dus"):door(key,false,true)
	sync_oath()
	if data.vow!=2 and data.keys.has("opened_UsaDoi"):door("UsaDoi",true,true)
	for k in ["Zavor","Arhiva","Dop"]:
		if k=="Arhiva" and data.vow==1:continue
		if data.keys.has("opened_"+k):door(k,true,true)

func read_save():
	bathroom_notice=false
	var c=ConfigFile.new()
	var source=profile
	if save_enabled and profile==SAVE_PATH and not FileAccess.file_exists(source):
		source=OS.get_user_data_dir().get_base_dir().path_join("Pălmuța · Hanul Ancuței/hanul_1.cfg")
	if save_enabled and c.load(source)==OK:
		for k in NEW:
			if not c.has_section_key("han",k):continue
			var v=c.get_value("han",k)
			if typeof(v)==typeof(data[k]):data[k]=v
	# Respect a door already opened or a prisoner already freed in an older save.
	if not c.has_section_key("han","caiac"):
		data.caiac="Petruț_liber" in data.keys or "opened_Zavor" in data.keys
	data.level=clampi(data.level,1,20)
	# Pre-balance saves have level rewards but no separate bonus-level count.
	data.bonus_levels=maxi(data.bonus_levels,data.level-1-mini(data.wins,data.streak))
	data.drink=clampi(data.drink,0,DRINKS.size()-1)
	if not c.has_section_key("han","day"):data.day=maxi(0,data.streak)
	for id in NEW.unlocked:
		if id not in data.unlocked:data.unlocked.append(id)
	if data.lost:
		data.drink=0
		data.unlocked=NEW.unlocked.duplicate()
	# Old day 4 is a completed Bora run. Day 3 is the free slot before him.
	if c.get_value("han","route_version",1)<2 and data.day==4:data.day=ORDER.size()
	data.route_version=c.get_value("han","route_version",1)
	data.day=clampi(data.day,0,ORDER.size())
	if data.day<=ORDER.find(6):data.unlocked.erase(21)
	if data.somes:data.mocan=true
	if data.mocan:
		if 22 not in data.unlocked:data.unlocked.append(22)
	else:data.unlocked.erase(22)
	if data.lost:
		data.day=0
	data.rest=data.rest and data.day in [1,2,3,4]
	Route.restore(data,ORDER.size())
	Book.prepare(data)
	if c.has_section_key("han","level") and not c.has_section_key("han","xp"):
		Book.credit_legacy(data,CLARITY_ITEMS)
	else:Book.grant_xp(data,0)
	Ledger.restore(data)
	Bank.restore(data)
	History.restore(data)
	var total_ml=History.volume(data.totals)
	data.relief_ml=clampi(data.relief_ml,0,total_ml) if c.has_section_key("han","relief_ml") else total_ml
	data.night_cap=maxi(data.night_cap,resistance())
	data.alcohol=clampi(data.alcohol,0,data.night_cap-1)
	if not c.has_section_key("han","shot_heat"):data.shot_heat=15*data.shots
	data.shot_heat=clampi(data.shot_heat,0,15*data.shots)
	restore_mix(c.get_value("han","mix_version",1)<2)
	data.mix_version=2

func in_campaign():
	return sparring<0 and test_day<0 and not dizzy_test and not gallery and not fx_show

# F7 uses the day after Bora for its disposable story checkpoints. Keep
# achievements, stats, opponent memory and save writes campaign-only.
func testing_endings():
	return test_day==ORDER.size() and not save_enabled and not gallery and not fx_show

func can_play_endings():
	return in_campaign() or testing_endings()

func commit():
	if in_campaign():Ledger.update(data)
	if save_enabled:
		var cfg=ConfigFile.new()
		for k in data:cfg.set_value("han",k,data[k])
		if cfg.save(profile)!=OK:say("Salvarea nu a putut fi scrisă.",4)
	refresh()

func refresh():
	var night_number=mini(ORDER.size(),current_day()+1)
	hud.get_node("Stat/Linie/Info").text="NIVEL  %d    ◆    %d LEI\nSERIE  %d     ·     ZIUA  %d"%[data.level,data.coins,data.streak,night_number]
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
	menu.get_node("Jos").text=("Ian +" if data.ng_plus else "Ian" if data.ian else "Greu" if data.hard else "Ușor")+"  ·  "+("După Bora" if data.day==ORDER.size() else "Ziua %d   ·   %s"%[night_number,CAST_NAMES[ORDER[current_day()]]])
	if not data.seen:menu.get_node("Jos").text="F8   Finaluri       ·       F9   Amețeală"
	menu.get_node("Start").text="Trezește-te în beci" if data.lost else ("Continuă" if data.seen else "Începe seara")
	menu.get_node("Rapid").disabled=data.lost
	menu.get_node("Urmarire").disabled=data.lost
	if not game_view:
		if data.rest or data.alcohol>0 or data.shot_heat>0 or dizzy_test:
			meter.get_node("Text").text=("PROBĂ  F7" if test_day>=0 else ("PROBĂ  F9" if dizzy_test else ("CAUTĂ UN PAT" if data.rest else "ÎN HAN")))+("    ◆    %d/%d   ·   Amețeală %d%%"%[data.alcohol,data.night_cap,roundi(100.*alcohol_level())] if data.shot_heat>0 or clarity_bonus()>0 else "    ◆    %d / %d"%[data.alcohol,data.night_cap])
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
	leisure.pet.reset()
	leisure.objects.reset()
	leisure.sync()
	last_greeting.clear()
	breeze.cat.social.halt()
	breeze.cat.social.last_hint=-1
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
	score(orchestra.ROOMS.cover[orchestra.cover])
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
	leisure.pet.profile()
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
	return "%d  ·  %s  ·  Ziua %d  ·  Nivel %d"%[i,"Ian +" if file.get_value("han","ng_plus",false) else "Ian" if file.get_value("han","ian",false) else "Greu" if file.get_value("han","hard",false) else "Ușor",clampi(file.get_value("han","day",0)+1-int(file.get_value("han","rest",false)),1,ORDER.size()),file.get_value("han","level",1)]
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
	phase=""
	velvet.page_fx.flip()
	next_slot=i
	cam.position=Vector3(.32,1.3,1.06)
	cam.look_at(Vector3(.413,1.151,-.558))
	menu.hide()
	game_confirm=true
	panel("Joc nou","Pe Ușor ai +3 rezistență la fiecare victorie și îți păstrezi progresul dacă pierzi. Pe Greu și Ian revii la Matei cu nivelul și banii păstrați. Salvez o copie înainte de jocul nou.",[["Ușor   ·   joc nou",fresh_game.bind(false)],["Greu   ·   joc nou",fresh_game.bind(true)],["Ian   ·   New Game+" if Rematch.unlocked(data) else "Ian   ·   la limită",ian_warning],["Revăd doar filmul",replay,data.lost],["Înapoi",title_screen]],"LOC %d   ◆   ALEGE DIFICULTATEA"%next_slot,"res://Han/Cheie.png")

func replay(film_only=true):
	game_confirm=false
	dialog.hide()
	data.seen=false
	start(false,film_only)

func ian_warning(page_no=1):
	phase="ian_warning"
	var plus=Rematch.unlocked(data)
	var title="Ian   ·   New Game+" if plus else "Ian"
	var body=""
	var action="Continui"
	var advance=ian_warning.bind(page_no+1)
	match page_no:
		1:
			body=tr("Nu se recomandă celor ce abia se apucă de joc.")+"\n\n"
			body+=tr("Rivalii urmăresc până la patru cești și pot da palma în mai puțin de o treime de secundă.")
			if not plus:
				body+="\n"+tr("Până îl învingi pe Bora, cei cinci rivali au câte %d puncte în plus la rezistență.")%Rematch.EARLY_TOLERANCE
		2:
			title="Ești sigur?"
			body=tr("Ai cinci învoieli opționale. Dacă pierzi, se aplică regulile de pe Greu.")+"\n\n"
			if plus:
				body+=tr("Păstrezi statisticile, albumul, realizările și memoria rivalilor. Reiei de la Matei cu banii și obiectele de început.")
			else:
				body+=tr("Începi Ian de la zero. Victoria cu Bora îți permite să transferi progresul în New Game+.")
			action="Da, sunt sigur"
		3:
			title="Ești foarte sigur că vrei să joci?"
			body=tr("Ian · New Game+ din locul %d în locul %d.")%[slot,next_slot] if plus else tr("Începi Ian de la zero în locul %d.")%next_slot
			if FileAccess.file_exists(slot_path(next_slot)):
				body+="\n"+tr("Salvarea din acest loc va fi înlocuită. Se păstrează o copie de rezervă.")
			action="Da, încep Ian"
			advance=fresh_game.bind(true,true,plus)
		_:return
	panel(title,body,[[action,advance],["Înapoi",confirm_game.bind(next_slot)]],"DIFICULTATE EXTREMĂ   ◆   %d / 3"%page_no)

func fresh_game(hard=false,ian_mode=false,plus=false):
	if plus and (not ian_mode or not Rematch.unlocked(data) or not in_campaign()):return
	if save_enabled and FileAccess.file_exists(slot_path(next_slot)):
		var copy=slot_dir.path_join("copie_%d_%d_%d.cfg"%[next_slot,int(Time.get_unix_time_from_system()),Time.get_ticks_msec()])
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(slot_path(next_slot)),ProjectSettings.globalize_path(copy))!=OK:
			say("Nu am putut păstra copia. Salvarea este intactă.",4)
			return
	phase=""
	use_slot(next_slot)
	money_before=-1
	var previous=data
	data=NEW.duplicate(true)
	if plus:Rematch.inherit_record(data,previous)
	reset_bathroom()
	leisure.pet.profile()
	leisure.pet.reset()
	leisure.sync()
	data.hard=hard or ian_mode
	data.ian=ian_mode
	seat_guests(0)
	for k in ["UsaDoi","Zavor","Baie","Dop","Arhiva"]:door(k,false,true)
	sync_prison()
	restore_doors()
	orchestra.requested=false
	me=0
	rival=0
	hide_bottle()
	exhibit.seen.clear()
	commit()
	replay(false)

var arrival

func start(quick:bool,film_only=false):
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
	$Ecou.stop()
	mix_left=0.
	door("Poarta",false,true)
	door("Intrare",false,true)
	mode="intro"
	intro=-16.42
	seat_guests(0)
	walk=0
	step=2
	last_intro_line=-1
	arrival=$SosireGilau
	arrival.setup(self,film_only)
	travel(.001)

var fog:Environment
var weather=[]
var actors=[]
var rolls=0.0
var table_focus=0.
var picking_pose=Transform3D.IDENTITY
func world_outdoors():
	fog=$Exterior/Ref.environment
	weather.append($BraziGilau)
	for n in ["Ulita","Drumul","Garduri","Case"]:
		weather.append(room.get_node(n))
	night(false)

func night(active):
	for n in weather:n.visible=active
	for n in actors:n.hide()
	$Exterior/Matei.hide()
	$Exterior.visible=active
	$Noapte.visible=active
	$Exterior/Ploaie.emitting=active
	$Exterior/Unde.emitting=false
	film.set_shader_parameter("ploaie",0.)
	cam.environment=fog if active else null
	$Noapte.light_energy=.33 if active else .12
	$Noapte.directional_shadow_max_distance=42. if active else 18.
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
	shot.position=Vector3(px+.11,1.265,45.46+.15*zoom)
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
func close_arrival():
	if not arrival:return
	arrival.close()
	arrival=null
	walk=0.
	step=2.

func travel(dt):
	# Keep the dialogue clock at its first frame until the player reaches Matei.
	if arrival:
		if not arrival.tick(dt):return
		close_arrival()
		if not mute and not skip_sound:score("Semn")
		dt=.001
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
			$Fuga.stream=orchestra.tune(orchestra.next_song("outdoor"))
			$Fuga.play(maxf(0,k))
	if seats[0]==2:actor.visible=k>=27.43
	var z=47.0-1.6*minf(6.7,k)-.92*smoothstep(3,7.36,k)
	# A single continuous camera follows the rutted road. The run brakes only at the gate.
	var travel_progress=clampf((k-7.66)/8.52,0,1)
	z-=24.69*(travel_progress-sin(TAU*travel_progress)/TAU*.58)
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
	var head_bob=(.005+.008*speed)
	cam.rotation=Vector3(up+.006*sin(walk)+.007*sin(k*2.9),y+.009*cos(walk*.5),.008*sin(walk*.5)-.065*sin(glance*PI)+.045*sin(glance2*PI))
	cam.position=player.position+Vector3(.677*(smoothstep(23.49,25.36,k)-smoothstep(25.71,26.86,k))-.491*(smoothstep(29.35,30.61,k)-smoothstep(32.87,34.38,k))+head_bob*sin(walk*.5),1.565+sin(walk)*head_bob+.014*cos(k*2.62),0)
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
		$Fuga.volume_db=-7.-55.*smoothstep(19.2,21.6,k) if songs and not mute else -65.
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
	if k>=35.0:
		if prev<35.0 or (prev<38.8 and k>=38.8) or (prev<42.4 and k>=42.4):
			mutter("Ancuta")
			gesture(host,"vorba")
		host.show()
		cam.position=Vector3(.48+.19*smoothstep(35.,46.,k),1.56,-.96)
		cam.look_at(TARGETS.Ancuta[0]-Vector3.UP*.096)
		cam.fov=49.-6.*smoothstep(35.,46.,k)
		film.set_shader_parameter("ceata",1.-smoothstep(0.,.32,k-35.))
	elif k>34.68:film.set_shader_parameter("ceata",smoothstep(34.68,35.,k))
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
	elif k>=35.23 and k<38.8:sub="Purcar    ·    Vrei să ajungi acasă din Gilău? Cinci oameni îmi sunt datori."
	elif k>=38.8 and k<42.4:sub="Purcar    ·    Matei, Robi, Nicu, Cipri și Bora. Îi bați în ordinea asta, câte unul pe zi."
	elif k>=42.4:sub="Purcar    ·    Câte 20 de lei de la fiecare. Îmi aduci suta la bar și-ți dau biletul de autobuz."
	hud.get_node("Benzi/Sub").text=sub
	hud.get_node("Benzi/Pas").visible=k<4.614
	if k>=46.85:finish_intro()

func finish_intro():
	close_arrival()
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
	# A loss can take us straight to the bath while F7 waits for a duel to settle.
	change_sparring=false
	leisure.pet.stand()
	gestures.thresholds.clear()
	$Semne.stop()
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
	balance_loss=alcohol_level()
	if mode=="walk":
		move_player()
		gestures.thresholds.walk(dt)
		focus_world()
	elif mode=="intro":travel(dt)
	elif mode=="menu":title_camera()
	elif mode=="slap":deal_tick(dt*(.82 if gestures.last_chance() else 1.))

var last_twist=-1.
var last_focus=-1.
var last_darkness=-1.
var last_lens=-1.

func _process(dt):
	if change_sparring and mode in ["slap","dialog","pour","aim"]:
		finish_sparring()
		return
	if game_view and not quick_cup:mind.sync(foe_dose(),dt)
	if mode=="fuga":sprint.tick(dt)
	if mode=="film":cutscene.tick(dt)
	dialogue_tick(dt)
	twist=maxf(0.,twist-dt*1.65)
	var shake=twist*(1. if motion==0 else .32 if motion==1 else 0.)
	if shake!=last_twist:
		last_twist=shake
		film.set_shader_parameter("val",shake)
	mix_lenses()
	var at_cups=phase in ["aim","pour","drink_check","toast"] and game_view
	table_focus=move_toward(table_focus,1. if at_cups else 0.,dt*5.)
	if table_focus!=last_focus:
		last_focus=table_focus
		film.set_shader_parameter("table_focus",table_focus)
	var mood_target=1. if intense.active and game_view and not quick_cup else 0.
	if mood_light!=mood_target:
		mood_light=move_toward(mood_light,mood_target,dt*1.35)
		film.set_shader_parameter("tension",mood_light)
	var darkness=float(me)/own_cap if game_view and challenge_id==3 else 0.
	if darkness!=last_darkness:
		last_darkness=darkness
		film.set_shader_parameter("bezna",darkness)
	fx_tick(dt)
	leisure.tick(dt)
	if display>=0:
		var preview_bottle=bottle_at(display)
		if display>=23:
			frame_rare_bottle(preview_bottle)
		else:
			preview_bottle.global_position=cam.global_transform.translated_local(catalogue_offset(display)).origin
			$PrafMagic.position=preview_bottle.global_position+Vector3.UP*(.121 if person=="Ancuta" else .207)
		exhibit.update(dt)
	var in_lab=mode=="vis" and bar.dream_id!=bar.FOREST
	var pressure=0.0 if mode in ["intro","menu"] or in_lab or data.lost else alcohol_level(aftertaste)
	if mode=="sah":pressure=maxf(pressure,upper.chess.fog())
	if fx_show:pressure=test_peak()
	if mode!="film":
		var gain=2. if fx_show or dizzy_test else lens_gain
		pressure*=gain
		var lens=gain*(1. if fx_show or dizzy_test or mode=="sah" else clarity_factor())
		if lens!=last_lens:
			last_lens=lens
			film.set_shader_parameter("strength_lens",lens)
	aftertaste=maxf(0,aftertaste-dt*.063)
	rolls=lerpf(rolls,clampf(pressure,0.,2.),1-exp(-dt*(3.3 if pressure>rolls else 2.45)))
	if mode!="film":film.set_shader_parameter("ameteala",rolls)
	var at_table_now=game_view or offer_music
	if at_table_now and duel_set.size()>1 and track_ending():
		duel_set.append(duel_set.pop_front())
		score(duel_set[0])
	mix_audio(dt,at_table_now)
	orchestra.tick(dt)
	gestures.tick(dt)
	hud.get_node("Masuri").visible=game_view and meter.visible
	if gallery and mode=="film":meter.hide()
	rule_label.visible=game_view and mode=="slap" and phase=="slap" and challenge_id!=0
	menu.get_node("Blazon").position.y=7.+(sin(t*1.6)*1.6 if motion==0 else 0.)
	if message_time>0:
		message_time-=dt
		if message_time<=0:toast.hide()
	if mode=="walk" and message_time<=0 and not bathroom_notice and needs_bathroom():
		bathroom_notice=true
		say(binds.local("Am băut cam mult… Toaleta e în beci, lângă cadă.","I drank too much… The toilet is in the cellar, by the bathtub."),5.)
	if mode in ["pour","aim"]:place_cup_labels(dt)
	if mode=="walk" and data.caiac and target=="Zavor" and t>knocks:
		knocks=t+6.6
		sound("pas",1)
		$Vizeta.light_energy=1.3

func place_cup_labels(dt):
	# A rigid camera shift carries every cup, button and hit test together.
	var sway=rolls*.5*smoothstep(.04,1.1,rolls)
	var beat=t*1.83+.48*sin(t*1.21)
	var shift=Vector3(.095*sin(beat),.044*cos(t*2.4),.019*sin(t*2.73))*sway
	cam.global_transform=picking_pose.translated_local(shift).rotated_local(Vector3.BACK,.096*sway*sin(t*2.12))
	var mouse=picks.get_local_mouse_position()
	for i in doses.size():
		var b=picks.get_child(i)
		if not b.visible:continue
		var cup=tray[i]
		var point=cam.unproject_position(cup.global_position)
		var hover=not b.disabled and (b.get_rect().has_point(mouse) or mouse.distance_to(point)<49.)
		cup.position.y=lerpf(cup.position.y,table_y+(.014 if hover else 0.),1-exp(-dt*13.))
		# Anchor at the near edge of the saucer, in the same viewport as input.
		var edge=cam.unproject_position(cup.global_position+Vector3(0,-.021,.067))
		b.position=(edge+Vector2(-b.size.x*.5,4.)).round()
		b.self_modulate=Color(1.38,1.33,1.1) if hover else Color.WHITE

func focus_world():
	var best=.758
	var choice=""
	for k in TARGETS:
		if not leisure.can_use(k):continue
		if k in gestures.props.ITEMS and not gestures.props.available():continue
		if k=="Mita" and not breeze.cat.approachable():continue
		if not details.available(k):continue
		if k=="Mocan" and (not aftermath.mocan.visible or player.position.x<9. or player.position.z> -8.57 or player.position.z< -13.91):continue
		if k=="Pat8" and aftermath.mocan.visible:continue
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
		if k.begins_with("Pat") and (not bed_ready() or player.position.z> -8.55 or player.position.z< -13.91 or absf(player.position.x-(-10.5+3*(int(k.substr(3))-1)))>=1.5):continue
		if k=="CheieIan" and not road_key.visible:continue
		if k=="GeamHan" and player.position.z>3.32:continue
		if k=="Arhiva" and (locked_inside() or player.position.x> -9. or player.position.z> -14.21):continue
		if k in ["Punga","Potir","Inel","Vaza"] and (absf(player.position.x-(TARGETS[k][0].x-.635))>1.45 or player.position.z< -13.94):continue
		if k.begins_with("Dus") and absf(player.position.x-(TARGETS[k][0].x+.74))>1.45:continue
		if k.begins_with("Usa") and absf(TARGETS[k][0].x-player.position.x)>1.45:continue
		if k.begins_with("Salt") and (player.position.z> -14.21 or absf(player.position.x-(-10.5+3*(int(k.substr(4))-1)))>=1.5):continue
		if k=="GeamBaie" and player.position.z>1.3:continue
		if k=="Toaleta" and (player.position.z>1.32 or player.position.x> -12. or data.lost):continue
		if k=="Martor" and (not data.caiac or not doors.Zavor or freed()):continue
		if k=="Liber" and not freed():continue
		if k in ["Dop","Arhiva"] and doors[k]:continue
		if k=="Carte" and not doors.Arhiva:continue
		if k=="Aur" and not doors.Dop:continue
		if k.begins_with("Tablou") and (absf(TARGETS[k][0].x+1.392*(1 if int(k.substr(6))%2 else -1)-player.position.x)>1.49 or player.position.z> -8.49):continue
		if k=="Floarea" and player.position.z>17.61:continue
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
		var focus_score=-cam.global_basis.z.dot(aim.normalized())-.044*distance
		if k in doors and doors[k] and k!="Poarta":
			# Allow targeting the handle on the fully-open leaf, as well as the doorway.
			var hinge=room.get_node(k)
			var local=Vector3(0,1.3,-1.) if k=="Baie" else Vector3(-.84 if k.begins_with("Dus") else 1.01,1.31,0)
			var moved=hinge.to_global(local)-cam.global_position
			focus_score=maxf(focus_score-.128,-cam.global_basis.z.dot(moved.normalized())-.076*moved.length())
		if k in gestures.props.ITEMS or k in leisure.wicks or k in leisure.ninth.candles or k in leisure.objects.NAMES:
			# A narrow cone for small props. The opponent remains easy to address.
			var precision=-cam.global_basis.z.dot(aim.normalized())
			if precision<.992:continue
			focus_score=precision+.035
		if k in leisure.seats or k=="Scaun":
			if focus_score+.044*distance<.956:continue
			focus_score+=.026
		if k=="Mita" and focus_score<.851:continue
		if focus_score>best:
			best=focus_score
			choice=k
	target=choice
	# Keep the apron, cup and towel visible when standing at the counter.
	prompt.offset_top=211. if target=="Ancuta" else 153.
	prompt.offset_bottom=prompt.offset_top+48.
	prompt.visible=target!=""
	if target!="":
		var label=TARGETS[target][2]
		if target=="Toaleta":label=binds.local("Folosesc toaleta","Use the toilet")
		if target.begins_with("Pat") and not data.rest:label=binds.local("Ațipesc puțin","Take a nap")
		if target in gestures.props.ITEMS:label=gestures.props.title(target)
		if target in leisure.furniture:label=leisure.label(target)
		if target=="Mita":label=breeze.cat.social.local("Mângâie Mița","Pet Mița")+" · "+leisure.pet.mood()+" · %d/100"%breeze.cat.social.trust()
		if target in doors and target not in ["Dop","Arhiva","Zavor","Poarta"]:
			label=("Închide  ·  " if doors[target] else "Deschide  ·  ")+label
		if data.vow and target==room_id(data.vow):label="Camera %d   ·   Zălog"%data.vow
		if target.begins_with("Usa") and data.bronze:
			if player.position.z<=-8.831:label="Încuie cu cheia sau folosește ușa"
			elif doors[target]:label="Fă un pas în cameră ca să te încui"
		if target.begins_with("Salt") and locked_inside():label="Sar pe geam"
		if target=="Purcar":label="Masa de joc  ·  Odihnește-te la etaj" if data.rest else "Joacă Pălmuța cu "+opponent
		if target in ["Ion","Vasile","Bora"]:label=seat_name(target)+"  ·  "+label
		if target in leisure.objects.AIM and not data.lost and absf(player.position.y)<.2 and not data.rest:
			label+="     ["+binds.text(KEY_G)+"] "+binds.local("Aruncă o carte","Throw a card")
		prompt.text="[ "+binds.text(KEY_E)+" ]   "+tr(label)
		if Inspect.available(self,target):prompt.text+=binds.local("   ·   Clic dreapta  Inspectează","   ·   Right click  Inspect")

func _input(e):
	if lesson.visible:
		lesson.handle(e)
		get_viewport().set_input_as_handled()
		return
	if inspection:
		inspection.input_event(e)
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT and display<0:
		inspection=Inspect.examine(self)
		if inspection:
			get_viewport().set_input_as_handled()
			return
	if display>=0 and exhibit.handle(e):
		get_viewport().set_input_as_handled()
		return
	if mode in ["menu","journal"] and velvet.screen=="bindings" and binds.listening:velvet.capture(e)

func _unhandled_input(e):
	if mode=="evolution":
		evolutions.handle(e)
		return
	if mode=="journal":
		if velvet.screen=="journal" and binds.matches(e,KEY_J):velvet.resume_walk()
		elif velvet.screen=="journal" and binds.matches(e,KEY_M):volume_toggle()
		else:velvet.nav(e)
		return
	if mode in ["walk","asezat","sah","slap","vis","fuga","dialog","foaie"] and not fx_show:
		e=binds.event_for(e,mode=="vis")
	if mode=="album":
		album.handle(e)
		return
	if mode=="mita":
		if e.is_action_pressed("ui_cancel"):breeze.cat.end_pet()
		return
	if leisure.handle(e):return
	if details.handle(e):return
	var f7=e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_F7
	if f7 and testing_endings() and mode=="film":
		cutscene.finish()
		return_to_tests()
		return
	if (sparring>=0 or (testing_endings() and game_view)) and e is InputEventKey and e.pressed and not e.echo:
		if f7 or (sparring>=0 and e.is_action_pressed("ui_cancel") and (mode=="slap" or (mode=="dialog" and phase=="offer"))):
			# Finish animations before detaching the table and restoring the save.
			change_sparring=true
			return
	if mode in ["bar","servire","vis","vise"]:
		bar.handle(e)
		return
	if f7 and (mode in ["menu","walk"] or (mode=="dialog" and test_day>=0 and not game_view and not gallery and not fx_show)):
		return_to_tests()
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
		tv.handle(mouse,escape,KEY_E if binds.matches(e,KEY_E) else (e.physical_keycode if key and e.physical_keycode!=KEY_E else 0))
		return
	if mode=="fuga":
		if escape:sprint.finish()
		elif key and e.physical_keycode==KEY_SPACE:sprint.jump_fence()
		elif mouse or (key and e.physical_keycode==KEY_E):sprint.collect()
		elif e is InputEventMouseMotion:sprint.turn(e.screen_relative*sensitivity)
		return
	if fx_show:
		if escape or (key and e.physical_keycode==KEY_F9):exit_fx()
		elif key:preview_key(e.physical_keycode)
		return
	if key and e.physical_keycode==KEY_F9 and mode in ["menu","walk"] and not gallery:
		if dizzy_test:leave_test()
		else:test_fx(mode=="menu")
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
		if escape:finish_intro()
		elif arrival and e is InputEventMouseMotion:arrival.turn_mouse(e.screen_relative)
		elif key and e.physical_keycode==KEY_SPACE:
			if not arrival or arrival.movie:finish_intro()
			elif not arrival.strolling:arrival.exit_bus()
	elif mode=="walk":
		if escape or (key and e.physical_keycode==KEY_J):
			journey()
			return
		if e is InputEventMouseMotion:
			if e.screen_relative.length_squared()>4.:gestures.thresholds.steer()
			yaw-=e.screen_relative.x*.0021*sensitivity
			pitch=clamp(pitch-e.screen_relative.y*.0021*sensitivity,-1.24,1.22)
		if mouse or (key and e.physical_keycode==KEY_E):use()
	elif mode=="dialog":
		if chatting and (mouse or (key and e.physical_keycode in [KEY_E,KEY_SPACE,KEY_ENTER])):
			chat_next()
			return
		if escape:
			if phase=="lost_score":after_defeat()
			elif phase=="draft":
				say("Alege o carte din manuscris.",1.5)
			elif phase=="overflow":
				if selected>=0:open_hand()
				else:sell_card(-1)
			elif phase=="drink_check":choose_cup()
			elif phase=="empty":challenge_page()
			elif reading.visible or phase=="status":
				if selected>=0 or phase=="status":open_hand()
				elif fan_only:challenge_page()
				else:choose_cup()
			elif game_confirm:
				if phase=="ian_warning":confirm_game(next_slot)
				elif velvet.screen=="controls":velvet.end_controls()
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
		center=Vector3(3.138,1.24,-2.89)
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
	if k in ["Zavor","Martor","Liber"] and not data.caiac:
		empty_cell()
		return
	if k=="Toaleta":
		if needs_bathroom():take_break(false)
		else:say(binds.local("Deocamdată n-am nevoie.","No need right now."),2.)
		return
	if details.use_action(k):return
	if k in CLARITY_ITEMS:
		clarity_page(k)
		return
	if k=="Mocan":
		if not (data.mocan or data.caiac) or data.lost:return
		person=k
		conversation(k)
		var remark=arrival_line(10)
		if remark.is_empty() and data.rivals.has("7"):
			remark=preload("res://Han/AI/memorie.gd").recall(data.rivals["7"],TranslationServer.get_locale().begins_with("en"))
		gesture(aftermath.mocan,"vorba")
		if not remark.is_empty():voice(10)
		var invite="Iarăși tu? Pune cărțile pe masă." if data.somes else "Ai luat și sticla, și cartea. Hai să vedem dacă iei și titlul de Stăpân al Someșului."
		var actions=[]
		if data.mocan:actions.append(["Jucăm Pălmuța",challenge_secret.bind(7)])
		else:invite=binds.local("Ai auzit ce-a rămas sub pod? Adu-l pe Cipri prin pădure. După aia jucăm.","Hear what stayed under the bridge? Get Cipri through the woods. Then we play.")
		if data.caiac:actions.append([binds.local("Urmele de pe obraz","The marks on your cheek"),river_memory])
		actions.append(["Mai târziu",leave])
		panel("Mocan",remark+"\n"+invite if not remark.is_empty() else invite,actions,"CAMERA 8   ◆   "+("STĂPÂNUL SOMEȘULUI" if data.somes else "SOMEȘ"),cast_art[7].get_frame_texture("asteptare",0))
		return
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
		say("Urcă pe scări. La stânga, covorul duce la temniță." if k=="Stairs" else "Coboară. Dacă auzi apă, ești aproape.",3)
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
	bilan.in_duel=false
	duel_side=false
	stake=0
	if sparring>=0:
		finish_sparring()
		return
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
	mode="journal"
	game_confirm=false
	for node in [dialog,prompt,toast,player_badge,meter,hud.get_node("Centru")]:node.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	menu.modulate.a=1.
	menu.show()
	velvet.page("journal")

func side_games():
	var blocked=locked_inside() or data.lost
	panel("Prin han","Răzvan joacă șah la parter, la fereastra de lângă intrare. vr stă la etaj, pe hol.\nFile câștigate   %d / 3    ·    Șah   %d / 6"%[data.pages.size(),data.chess.size()],[["La Răzvan",side_visit.bind("Sah"),blocked],["La vr",side_visit.bind("File"),blocked],["Testează amețeala",test_fx.bind(false)],["La barul lui Purcar",bar.travel,blocked],["Zile, vise și dueluri   ·   F7",bar.test_menu],["Înapoi la jurnal",journey]],"PRIN HAN")
func side_visit(k):
	if locked_inside() or data.lost:return
	var spot=upper.SAH if k=="Sah" else upper.BOOK
	travel_to(spot+Vector3(0,0,-2.14),PI,-.21)
	visit(k)
func volume_toggle():
	songs=not songs
	velvet.queue_redraw()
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
		var hint=route_hint()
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
	var teach=seats[0]==2 and data.day==0 and not data.tutorial and data.wins==0 and data.losses==0 and in_campaign()
	var play=lesson.open.bind(true) if teach else challenge
	panel(opponent,line,[["Doar o ceașcă",begin.bind(true)],["Încep provocarea",play],["Cine-i omul de la etaj?",story.bind("Purcar")],["Mă mai plimb",leave]],"ZIUA %d    ◆    MASA DE JOC"%(data.day+1),actor.sprite_frames.get_frame_texture("asteptare",0))

func bar_services():
	panel("Purcar","La masă intră automat toate băuturile deblocate. O sticlă servită apare în prima ofertă.",[["Arată-mi sticlele",catalogue.bind(data.drink)],["Registru • contracte, muncă și revanșe",Bank.desk.bind(self),not in_campaign() or data.lost],["Înapoi",ancuta]],"HANGIUL")

func ancuta():
	clear_guest()
	hide_bottle()
	room.get_node("Cheia").hide()
	gesture(host,"servire")
	var opts=[["Sticle, contracte și revanșe",bar_services],[("Carafa de apă   ·   3 lei" if data.shots else "Băutura lui Ian") if 20 in data.unlocked else "Oferta zilei    ·    1 leu",daily_offer],["Cheile hanului",keys],["Spune-mi de han",story.bind("Ancuta")]]
	if can_play_endings() and Route.collected(data,ORDER.size()):opts[3]=["Biletul și provocarea lui Purcar",host_debt]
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
	spend(9)
	commit()
	gesture($Oaspeti/Ion)
	panel(seat_name("Ion"),"Îți dau un ochi în plus la următorul duel. O să-ți arăt o ceașcă bună. Să nu mă spui!",[["Ne-am înțeles",leave]],"TOCMEALĂ","res://Tarot/18-al-treilea-ochi.png")

func keys():
	room.get_node("Cheia").show()
	var msg="Avariția cere povestea de la masa din stânga și 15 lei. "
	msg+="Ai cheia cu ochi. Temnița e la etaj, în dreptul camerei 1." if can_key() else "Pentru cheia cu ochi, bate-i pe cei cinci datornici, pe Mocan și pe Răzvan. Apoi bate-mă pe mine."
	msg+=binds.local("\nClic dreapta pentru a inspecta cheia.","\nRight click to inspect the key.")
	panel("Cheile hanului",msg,[["Cheia Avariției   ·   15 lei" if not data.keys.has("Avariție") else "Camera 2  ·  deschisă",buy_key,data.keys.has("Avariție") or data.coins<15 or not data.stories.has("Ion")],["Înapoi",ancuta]],"PURCAR","res://Han/Cheie.png")

func buy_key():
	if data.coins<15 or data.keys.has("Avariție") or not data.stories.has("Ion"):return
	spend(15)
	data.keys.append("Avariție")
	sound("cheie")
	commit()
	keys()

func can_key():
	return Route.has_key(data,ORDER.size())

func freed():
	return Route.freed(data,ORDER.size())

func turn_key():
	if not data.caiac or not can_key():return
	if lighting.quality>=2 and motion==0:
		mode="transition"
		dialog.hide()
		var lock=load("res://Recuzita/Zavor.glb").instantiate()
		cam.add_child(lock)
		var span=cam.project_position(Vector2.ZERO,.42).distance_to(cam.project_position(Vector2(0,get_viewport().get_visible_rect().size.y),.42))
		lock.scale=Vector3.ONE*span*.39
		lock.position=Vector3(.09,-span*.89,-.42)
		var lamp=OmniLight3D.new()
		lock.add_child(lamp)
		lamp.position=Vector3(-.6,.57,1.31)
		lamp.light_color=Color("ffe3aa")
		lamp.omni_range=.64
		lamp.light_energy=.78
		for mesh in lock.find_children("*","MeshInstance3D"):
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lock.get_node("AnimationPlayer").play("Ritual")
		var move=lock.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		move.tween_property(lock,"position",Vector3(0,0,-.42),.38)
		move.parallel().tween_property(lock,"rotation",Vector3(.08,-.14,.0),.7).from(Vector3(.42,.52,-.13))
		move.parallel().tween_callback(cue.bind("cheie",-5.,1.16)).set_delay(.43)
		move.tween_property(lock,"rotation",Vector3(.0,.13,.0),1.08)
		move.parallel().tween_callback(cue.bind("cheie",-4.,.78)).set_delay(.51)
		move.tween_property(lock,"position:y",-span,.38)
		await move.finished
		lock.queue_free()
		if mode!="transition":return
	unlock("Zavor")

func unlock(k):
	if k=="Zavor" and (not data.caiac or not can_key()):return
	door(k,true)
	if not data.keys.has("opened_"+k):data.keys.append("opened_"+k)
	leave()
	commit()

func empty_cell():
	person=""
	panel(binds.local("Temnița goală","The empty cell"),binds.local("Pe un cui atârnă un număr de concurs. Pe dos scrie: «Someș Kayak Racing. Al doilea gard cu panglici albastre, pe stânga, după geam.»","A race bib hangs from a nail. On the back: “Someș Kayak Racing. Out the window, second blue ribbons on the left.”"),[["Înapoi",leave]],"SOMEȘ KAYAK RACING","res://Han/Cheie.png")

func river_memory():
	gesture(aftermath.mocan,"vorba")
	panel("Mocan",binds.local("Pe fundul apei, peștișorul de la gât a deschis gura. «Îți dau suflarea mea dacă-mi dai umbra ta.» Acum urmele de pe obraz sunt branhii. Iar prin pădure aleargă ceva cu mersul meu.","On the riverbed my silver fish opened its mouth. ‘My breath for your shadow.’ These marks are gills. And something walks the woods with my stride."),[["Înapoi",visit.bind("Mocan")]],"CAMERA 8",cast_art[7].get_frame_texture("vorba",1))

func river_confession():
	gesture(captive,"vorba")
	panel("Petruț",binds.local("Mi-a zis că n-o să-l întrec niciodată. I-am dat cu pagaia. Când am văzut caiacul gol, am vâslit înapoi până mi-au dat palmele sânge. Dimineața i-am cerut lui Purcar să mă încuie.","He said I’d never beat him. I hit him with my paddle. I rowed back until my hands bled. At dawn I asked Purcar to lock me in."),[["Înapoi",prison]],"SOMEȘ KAYAK RACING",cast_art[5].get_frame_texture("vorba",1))

func prison():
	if not data.caiac:
		empty_cell()
		return
	if doors.Zavor and can_key():
		gesture(captive,"cheie")
		panel("Petruț","Ține cheia sus, să o văd. A mea încuie, a ta deschide. Dacă le întoarcem deodată, îl auzim pe Bora pentru prima oară cum tace.",[["Îi întind cheia",free_petrut],["Las cheia în buzunar",leave]],"DINCOLO DE UȘĂ","res://Han/Cheie.png")
		return
	var has_key=can_key()
	var line="„Purcar poartă cheia la gât. Bate-i pe cei cinci, pe Mocan și pe Răzvan. Apoi provoacă-l la bar.”"
	if has_key:line="Cheia cu ochi de la Purcar se potrivește în zăvor. Dinăuntru se aude o bătaie scurtă."
	panel("Petruț",line,[["Descui ușa",turn_key,not has_key],[binds.local("Ce s-a întâmplat pe Someș?","What happened on the Someș?"),river_confession],["Mă îndepărtez",leave]],"DIN SPATELE GRATIILOR","res://Han/Cheie.png")
	sound("pas",2)

func route_hint():
	if Route.board(data,ORDER.size(),Route.BANK):return "Petruț ți-a lăsat un bilet. Autobuzul te așteaptă dincolo de poartă."
	if freed():return "Petruț te așteaptă la o Pălmuță în cramă, lângă raftul cu sticle rare."
	if can_key() and not data.caiac:
		if 20 in data.unlocked:return binds.local("Temnița e goală. Înscrie-te la cursa de pe Someș, la poartă.","The cell is empty. Sign up for the Someș race at the gate.")
		return binds.local("Temnița e goală. Caută al doilea gard cu panglici albastre pe drumul lui Ian.","The cell is empty. Find the second blue ribbons on Ian’s road.")
	if can_key():return "Cu cheia de la Purcar poți deschide gratiile de la etaj, în dreptul camerei 1."
	if data.bilet:return "Ai biletul. Poți pleca pe poartă sau poți reveni la bar pentru provocarea lui Purcar."
	if Route.collected(data,ORDER.size()):return "I-ai bătut pe toți cinci. Du-i lui Purcar 100 de lei la bar pentru biletul de autobuz."
	return "Datorii recuperate   ·   %d / 5\nMatei, Robi, Nicu, Cipri, Bora. Câte un duel pe zi. După Bora, du-i lui Purcar 100 de lei la bar."%data.day

func river_return():
	bar.preview=false
	bar.play_dream(bar.RIVER)

func exit_story():
	var opts=[]
	for id in [Route.BANK,Route.HOME]:
		if Route.board(data,ORDER.size(),id):
			opts.append(["Plec cu biletul lui Petruț" if id==Route.BANK else "Plec cu biletul lui Purcar",depart.bind(id)])
	if Route.collected(data,ORDER.size()):
		if forest_detour():opts.append(["Mă întorc în pădure după Cipri",return_to_forest])
		if thread_count()>=4:opts.append(["Firul roșu   ·   Întorc asul",letter_choice])
		if data.pages.size()>=3:opts.append(["Deschid livada",end_story.bind(9)])
	elif in_campaign():
		opts.append(["Plec fără bilet",end_story.bind(3)])
	if in_campaign() and 20 in data.unlocked and not data.lost:
		opts.append(["Someș Kayak Racing",river_return])
	opts.append(["Rămân în han",leave])
	panel("Drumul spre casă",route_hint(),opts,"POARTA HANULUI")

func forest_detour():
	# Ian's bottle closes the window chase, which is normally the only forest entrance.
	return in_campaign() and Route.collected(data,ORDER.size()) and 20 in data.unlocked and not data.somes and (not data.mocan or data.vow==8)

func return_to_forest():
	if not forest_detour():return
	bar.preview=false
	bar.play_dream(bar.FOREST)

func depart(id):
	if not can_play_endings() or not Route.board(data,ORDER.size(),id):return
	if cinematic or game_view:await leave()
	end_story(id)

var cutscene
var release_text=""
func end_story(i):
	if i in [Route.HOME,Route.BANK]:
		if gallery:
			if i not in data.ending:return
		elif not can_play_endings() or not Route.board(data,ORDER.size(),i):return
		cutscene=preload("res://Han/intoarcere.gd").new()
	else:
		cutscene=preload("res://Han/finaluri.gd").new()
	cutscene.begin(self,i)

func finish_cut(i):
	if gallery:
		replay_cut_done()
		return
	if i in [Route.HOME,Route.BANK]:
		var line="Autobuzul a intrat în fața unui taxi. La înmormântarea ta n-a venit nimeni."
		if i==Route.BANK:line="Au venit cu toții. Când deschizi ochii, ești pe malul Someșului, sub Cetățuie. Lângă tine, sticla e încă sigilată."
		var number="I" if i==Route.HOME else "II"
		if testing_endings():
			var heading=binds.local("FINALUL %s   ◆   PROBĂ F7","ENDING %s   ◆   F7 PREVIEW")%number
			panel(FILMS[i],line,[["Alte probe   ·   F7",return_to_tests],["Încheie proba",leave_test]],heading,"res://Tarot/22-ultimul-tramvai.png")
			return
		if i not in data.ending:data.ending.append(i)
		commit()
		var tally=binds.local("FINALUL %s   ◆   %d/2 DESCOPERITE","ENDING %s   ◆   %d/2 DISCOVERED")%[number,data.ending.size()]
		panel(FILMS[i],line,[["Meniu",title_screen],["Înapoi în han",leave]],tally,"res://Tarot/22-ultimul-tramvai.png")
		return
	if i not in data.memories:data.memories.append(i)
	if i==1:
		commit()
		panel("Omul din cameră",release_text,[["Înapoi în han",leave]],"PETRUȚ   ◆   UȘA DESCHISĂ","res://Han/Cheie.png")
		return
	var names=FILMS
	var lines=["Ai ieșit înainte de zori. Sub talpă ai găsit o carte cu fața în jos. N-ai întors-o.","Omul a ieșit prin ușă. De jos nu se mai aude decât o palmă lovind lemnul. În registru, cele două nume s-au lipit.","Tu ții registrul acum. Primul călător care bate în poartă are chipul tău.","Ai încercat să pleci fără bilet. N-ai mai prins dimineața. Ai murit în han."]
	lines.append_array(["Te uiți la etichetă. E iarna viitoare. Înăuntru, cât un degetar, un alt Purcar tocmai deschide ușa.","De la răscruce se vede un soare sub pământ. Ceasul din cramă bate pentru prima dată ora exactă.","Ninge cu cenușă. Din toată sala a rămas o masă. Pe ea, un pachet de cărți încă fierbinte."])
	if i in [5,6]:reset_props()
	lines.append_array(["La primul cot te uiți înapoi. Pentru prima oară, la etaj e întuneric. Pe omăt se văd două șiruri de pași. Amândouă duc în sat.","Un an mai târziu, Matei te așteaptă la răscruce. Îți întinde plicul. Înăuntru, o singură propoziție. «De data asta, ia-l și pe el acasă.»"])
	commit()
	lines.append("La etaj, scaunul e gol. Pe prima filă a rămas o pată de cerneală. Două rândunele o ridică în cioc și duc povestea dincolo de munți.")
	panel(names[i],lines[i],[["Mai stau în han",leave],["Meniu",title_screen]],"POVEȘTILE HANULUI","res://Han/Cheie.png" if i==1 else "res://Tarot/22-ultimul-tramvai.png")

var foil_materials={}
func foil(id):
	if rank_of(id)<4:return null
	var type=int(id>=23)*3+motion
	if not foil_materials.has(type):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://Han/legendar.gdshader")
		mat.set_shader_parameter("grid",Vector2(4,2) if id>=23 else Vector2.ONE)
		mat.set_shader_parameter("motion",[1.,.42,0.][motion])
		foil_materials[type]=mat
	return foil_materials[type]

var preview_lamp:OmniLight3D
var rare_bottles={}
func bottle_at(id):
	if id<23:return bottles[id]
	if not rare_bottles.has(id):
		var node=MeshInstance3D.new()
		node.name="Editie"+str(id)
		node.mesh=preload("res://Han/sticle_rare.gd").build(id)
		node.hide()
		add_child(node)
		rare_bottles[id]=node
	return rare_bottles[id]

func hide_bottle():
	if display<0:return
	exhibit.close()
	var b=bottle_at(display)
	$PrafMagic.emitting=false
	$PrafMagic.hide()
	if display>=23:
		preview_lamp.hide()
		b.hide()
		display=-1
		return
	b.position=basepos[display]
	if display==21:b.hide()
	if display==22:b.visible=data.mocan
	b.rotation=Vector3.ZERO
	b.scale=Vector3.ONE*(1.46 if display>=16 else 1.08)
	if display==22:b.scale=Vector3.ONE
	elif display>=16:b.rotation.y=PI
	display=-1

const SOURCES={22:"Mocan",21:"Cipri",20:"Acasa",12:"Lada",13:"Ochi",7:"Inel",3:"Potir",4:"Ochi",5:"Inel",6:"Punga",9:"Ciocan",14:"Pivnita",15:"Lavoar",16:"Rezerva",17:"Aur",18:"Rezerva",19:"Carte"}
const LOCATIONS={"Mocan":"Treci Someșul și întoarce-te la han cu Cipri.","Cipri":"Câștigă duelul cu Cipri, între Nicu și Bora.","Acasa":"Oferta zilei la bar, apoi fuga pe geam","Lada":"Lada de lângă bar","Potir":"Potirul din camera 3","Ochi":"Ochiul verde din cramă","Inel":"Inelul din camera 8","Punga":"Punga din camera 2","Ciocan":"Ciocanul din cramă","Pivnita":"Ceasul de la subsol","Lavoar":"Oglinda de la baie","Rezerva":"Raftul rar din cramă","Aur":"Punga din spatele soarelui","Carte":"Registrul din arhivă"}
func for_sale(i):
	if i>=21:return i in data.unlocked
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
	if id==22:return Vector3(-.21,-.135,-.598) if person=="Ancuta" else Vector3(-.465,-.244,-1.092)
	return Vector3(-.268,-.118,-.598) if person=="Ancuta" else Vector3(-.499,-.211,-1.092)

func frame_rare_bottle(b:MeshInstance3D):
	# Purcar's camera zooms in during dialogue. Keep the stopper and feet
	# inside the letterbox throughout that movement, including wide flasks.
	var screen=cam.get_viewport().get_visible_rect().size
	var depth=.598 if person=="Ancuta" else 1.092
	var center=cam.project_position(screen*Vector2(.229,.50),depth)
	var units=cam.project_position(Vector2.ZERO,depth).distance_to(cam.project_position(Vector2(0,screen.y),depth))
	var size=b.mesh.get_aabb().size
	var factor=units*minf(.54/size.y,.332*screen.x/(screen.y*size.x))
	var dir=cam.global_position-center
	b.scale=Vector3.ONE*factor
	b.rotation.y=atan2(dir.x,dir.z)+.24*sin(t*1.52)*[1.,.4,0.][motion]
	b.global_position=center-Vector3.UP*(size.y*factor*.5)
	preview_lamp.omni_range=.57*factor
	preview_lamp.global_position=b.global_position+cam.global_basis*Vector3(.026,.255,.245)*factor
	$PrafMagic.global_position=center

func catalogue(n):
	hide_bottle()
	room.get_node("Cheia").hide()
	idx=posmod(n,DRINKS.size())
	display=idx
	$PrafMagic.show()
	$PrafMagic.emitting=true
	var b=bottle_at(idx)
	b.show()
	b.global_transform=cam.global_transform.translated_local(catalogue_offset(idx))
	b.rotation=Vector3(0,0,0)
	b.scale=Vector3.ONE*(.811 if idx==21 else (.702 if person=="Ancuta" else 1.285))
	if idx>=23:
		if preview_lamp==null:
			preview_lamp=OmniLight3D.new()
			preview_lamp.light_color=Color("ffeedb")
			preview_lamp.omni_attenuation=.59
			preview_lamp.light_energy=1.12
			add_child(preview_lamp)
		frame_rare_bottle(b)
		preview_lamp.show()
	if idx==22:b.scale=Vector3.ONE*(.77 if person=="Ancuta" else 1.37)
	var owned=idx in data.unlocked
	var amount=drink_price(idx)
	var label="Servește la masă" if owned else "Deblochează   ·   %d lei"%amount
	if data.drink==idx:label="La masă acum"
	var hint="70% cartea ei" if idx in NEW.unlocked else "Carte garantată"
	if not for_sale(idx):
		label="De găsit în han"
		hint=("Câștigă cele trei probe ale lui vr" if idx==29 else "Învinge • "+L.FAMILIES[idx-23]) if idx>=23 else LOCATIONS[SOURCES[idx]]
	var items=[[label,drink_buy,data.drink==idx or not for_sale(idx) or (not owned and amount>data.coins)]]
	if owned:items.append(["Întărește cartea",forge.bind(idx)])
	if person=="Ancuta":
		items.append(["‹    Sticla precedentă",catalogue.bind(idx-1)])
		items.append(["Sticla următoare    ›",catalogue.bind(idx+1)])
	items.append(["Înapoi",return_bottle])
	panel(DRINKS[idx],"%s  ·  +%d\n%s  ·  minim %d\n%s"%[TITLES[idx],potency(idx),mark(idx),needs(idx),hint],items,"PIVNIȚĂ     %02d / %d"%[idx+1,DRINKS.size()],R.art(idx))
	exhibit.open(self,idx)
func return_bottle():
	hide_bottle()
	back_shop()

func drink_price(i):
	return ceili(COST[i]*(1.-.01*power(1)))
func potency(i):
	return [5,8,7,10,12,15,15,5,4,15,6,10,9,8,12,15,13,15,15,1,14,13,14,10, 8, 13, 9, 15, 7, 10, 15][i]

func drink_buy():
	if not for_sale(idx):return
	var discovered=idx not in data.unlocked
	var cost=drink_price(idx)
	if not data.unlocked.has(idx):
		if data.coins<cost:return
		spend(cost)
		data.unlocked.append(idx)
	if idx not in NEW.unlocked:data.special_run=true
	data.drink=idx
	commit()
	spark(bottle_at(idx).global_position+Vector3.UP*.17)
	gesture($Oaspeti/Ancuta)
	catalogue(idx)
	if discovered and lighting.quality>0 and motion!=2 and not exhibit.rig:exhibit.play()
	sound("ceasca",1)

func spark(p):
	$Sclipire.global_position=p
	$Sclipire.restart()

const Book=preload("res://Han/registru.gd")
func rank_of(id):return Book.card_rank(data,id)
func needs(id):return maxi(0,Book.min_value(id,rank_of(id))-power(8))
func effect(id):return Book.card_description(id,rank_of(id),L.branch(data,id))
func sin_rank(i):return Book.sin_rank(data,i)
func power(i):return Book.sin_power(i,sin_rank(i))
func mark(id):
	return tr(R.TITLES[id])+"   "+Book.NAMES[rank_of(id)-1]+(" · "+L.name_for(id,L.branch(data,id)) if rank_of(id)==4 else "")
func capacity():
	return "%d / %d"%[hand.size(),data.slots]

func sin_price(i):
	return PRICES[i] if sin_rank(i)==0 else ceili(PRICES[i]*(.6 if sin_rank(i)==1 else .94))
func can_learn(i):
	return sin_rank(i)>0 or (data.level>=maxi(1,i) if i<7 else freed())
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
	if r<3 and not gated:desc+="\n"+xp_progress(Book.XP_UPGRADE)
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
	if idx==9:sync_capacity()
	pay_upgrade(price_tag)
	await drink_sin()

func spend(amount):
	bilan.charge(amount,phase=="offer" and mode=="dialog")
	data.coins-=amount
	if in_campaign():data.totals.spent+=amount

func xp_progress(gain=0):
	if data.level>=Book.MAX_LEVEL:return tr("Nivel maxim")
	var bar=tr("Nivel %d")%data.level+"   ·   %d/%d XP"%[data.xp,Book.XP_LEVEL]
	return bar+("   (+%d XP)"%gain if gain else "")

func pay_upgrade(price,points=Book.XP_UPGRADE):
	var previous=data.level
	if Book.grant_xp(data,points)>0:
		sync_capacity()
		bilan.celebrate(previous)
	pay(price)

func pay(amount):
	spend(amount)
	sound("Jetoane")
	twist=.21
	spark(cam.global_position-cam.global_basis.z*.976)
	commit()

func coffer():
	var price_tag=Book.slot_price(data)
	var txt="Mai adaugă un loc   ·   %d lei"%price_tag if price_tag else "Toate cele 6 locuri sunt deschise"
	panel("Lada de tarot","Ai %d locuri. La fiecare duel pornești cu mâna goală. Întărește păcatele la obiectele lor. "%data.slots+("Pe greu pierzi rangurile la înfrângere." if data.hard else "Pe ușor păstrezi rangurile.")+"\n"+xp_progress(Book.XP_UPGRADE if price_tag else 0),[[txt,upgrade_slot,not price_tag or data.coins<price_tag],["Întărește o carte",forge.bind(hand[0] if hand else data.drink)],["Păcatele mele   ·   %d"%data.sins.size(),inventory.bind(0),not data.sins],["Cum trag cărți?",explain_draw],["Lime Vodka   ·   "+("Servește" if 12 in data.unlocked else "%d lei"%drink_price(12)),catalogue.bind(12)],["Închid lada",leave]],"ATELIER   ◆   %d LEI"%data.coins,"res://Tarot/00-verso.png")

func explain_draw():
	panel("După fiecare mână","Cărțile rămân până la finalul duelului. Apa te ajută, dar doar băutura dă tarot. Sticlele de bază au 70% șanse să dea cartea lor și 30% să dea alta de bază. Cele speciale dau mereu cartea lor. Dacă ai mâna plină, alegi ce vinzi.",[["Înapoi la ladă",coffer]],"REGULI   ◆   TAROT")

func upgrade_slot():
	var amount=Book.slot_price(data)
	if amount==0 or data.coins<amount:return
	data.slots+=1
	pay_upgrade(amount)
	coffer()

func inventory(n):
	if not data.sins:return coffer()
	n=posmod(n,data.sins.size())
	var i=data.sins[n]
	panel(SINS[i],Book.sin_text(i,sin_rank(i))+"\n"+RELICS[i]+"  ·  rang "+Book.NAMES[sin_rank(i)-1],[["‹    Precedentul",inventory.bind(n-1)],["Următorul    ›",inventory.bind(n+1)],["Înapoi la ladă",coffer]],"ACTIVE   ◆   %d DIN %d"%[n+1,data.sins.size()],"res://Tarot/"+ART[i]+".png")

func forge(i):
	if evolutions and evolutions.visible:evolutions.dismiss()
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
	if r==3:
		items[0]=["Evoluție legendară   ·   %d lei"%amount,paths_menu.bind(i)]
		body+="\n"+tr("Rangul IV se deschide la nivelul %d.")%Book.EVOLUTION_LEVEL if data.level<Book.EVOLUTION_LEVEL else "\n"+tr("Poți alege una dintre cele două evoluții.")
	body+="\n"+xp_progress(Book.XP_CARD if r<4 and (r!=3 or data.level>=Book.EVOLUTION_LEVEL) else 0)
	panel(mark(i),body,items,DRINKS[i].to_upper()+"   ◆   MIN. %d"%needs(i),R.art(i))

func paths_menu(i):
	if i not in data.unlocked or rank_of(i)!=3:return
	show_evolutions(i)

func show_evolutions(i,demo={}):
	if not evolutions:
		evolutions=preload("res://Han/evolutii.gd").new()
		evolutions.setup(self)
	mode="evolution"
	dialog.hide()
	theatre.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	evolutions.open(i,demo)

func evolve_card(i,path,immediate=true):
	var price=Book.take_path(data,i,path)
	if not price:return false
	pay_upgrade(price,Book.XP_CARD)
	if immediate:
		sound("Descantec")
		forge(i)
	return true

func upgrade_card(i):
	if i not in data.unlocked or rank_of(i)>=3:return
	var amount=Book.card_price(data,i)
	if not amount or data.coins<amount:return
	data.card_levels[i]=rank_of(i)+1
	pay_upgrade(amount,Book.XP_CARD)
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
var recap_draws=[]
var recap_cups=""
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

const BREWS=["d68c2c","b0223e","48a1b7","7d2c61","ccd04c","376bc4","812eaa","e68c91","ffa255","ca5123","e2bf36","9ebdcf","87b947","d95487","634492","389558","882343","7475cf","eca43c","b7bc70","af592c","643e1a","43c7d7","c77722", "8b493a", "f58614", "ffc653", "ae44fe", "f6edd1", "ffdcdc", "32e9a1"]
var fills=[]
func refresh_drinks():
	for i in fills.size():
		# No identity, dose or Artesia information in the shader, even during the shuffle.
		fills[i].set_shader_parameter("liquid",Color("3c9959"))
		fills[i].set_shader_parameter("style",i*.86)
		fills[i].set_shader_parameter("wave",1. if phase=="mix" else .28)
		fills[i].set_shader_parameter("play_speed",[1.,.51,0.][motion])

const R=preload("res://Han/reguli.gd")
const Tarot=preload("res://Han/tarot.gd")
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
var imposed=-1
var spiked=-1
var double_player=false
var first_pick=-1
var enemy_after=0
var foe_cork=0
var foe_coins=6
var block=false
var cork_guard=0
var foe_def=0
var foe_bias=0
var first_dose=0
var had_spirits=false
var pressed_time=0.
var animations={}
var twist=0.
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

var noroc
func quiet_table(keep_stakes=false):
	if not keep_stakes:
		duel_entry.clear()
		pact=-1
	if noroc:noroc.clear()
	offer_music=false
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
	if not can_play_endings() or not Route.collected(data,ORDER.size()):return
	var opts=[]
	var txt="Ai biletul meu." if data.bilet else "Cinci datorii a câte 20 de lei. Îmi dai suta și te trimit acasă."
	if Route.board(data,ORDER.size(),Route.BANK):
		opts.append(["Plec cu biletul lui Petruț",depart.bind(Route.BANK)])
	if data.bilet:
		opts.append(["Plec cu biletul lui Purcar",depart.bind(Route.HOME)])
	else:
		var price_label="Dau cei 100 de lei" if data.coins>=Route.FARE else "Îmi lipsesc %d lei"%(Route.FARE-data.coins)
		opts.append([price_label,buy_ticket,data.coins<Route.FARE])
	if can_key():
		txt+="\n"+route_hint()
	elif Route.available(data,ORDER.size(),4):
		txt+="\nI-ai bătut și pe Mocan și pe Răzvan. Mă bați și pe mine, îți dau cheia cu ochi."
		opts.append(["Îl provoc pe Purcar",challenge_secret.bind(4)])
	else:
		var missing=[]
		if not data.somes:
			if forest_detour():missing.append(binds.local("Mocan (caută-l pe Cipri în pădure, pe la poartă)","Mocan (go through the gate and find Cipri in the woods)"))
			elif not data.mocan:missing.append(binds.local("Mocan (sari primul gard albastru în fuga de la geam)","Mocan (jump the first blue fence during the car chase)"))
			else:missing.append(binds.local("Mocan la Pălmuța (camera 8)","Mocan at Pălmuța (room 8)"))
		if data.chess.is_empty():missing.append(binds.local("Răzvan la șah (parter)","Răzvan at chess (ground floor)"))
		txt+="\n"+binds.local("Vrei să joci cu mine? Mai bate-l pe ","Want to play me? First beat ")+binds.local(" și pe "," and ").join(missing)+"."
	opts.append(["Înapoi la bar",ancuta])
	panel("Purcar",txt,opts,"PURCAR","res://Han/Cheie.png")

func buy_ticket():
	if not can_play_endings() or not Route.collected(data,ORDER.size()) or data.bilet or data.coins<Route.FARE:return
	data.bilet=true
	pay(Route.FARE)
	gesture(host,"servire")
	panel("Bilet de autobuz","„Suta e aici. Ne-am înțeles.” Purcar îți întinde biletul. Dacă mai stai, poți pleca oricând pe poarta hanului.",[["Plec spre casă",depart.bind(Route.HOME)],["Mai stau în han",leave]],"PURCAR","res://Tarot/22-ultimul-tramvai.png")

func set_arena(secret_mode,id=5):
	secret_fight=secret_mode
	arena.position=Vector3(-7,-3.2,19.386) if secret_mode and id!=7 else Vector3.ZERO
	if secret_mode:
		seats[0]=id
		opponent=CAST_NAMES[id]
		actor.sprite_frames=cast_art[id]
		host.visible=id!=4
		actor.show()
		idle(actor)
		captive.hide()
	else:
		host.show()
		captive.visible=data.caiac
		seat_guests(current_day())

func rematch_for(id,bet):
	if not in_campaign() or data.lost or data.rest or id not in Bank.DUELS or id not in data.purse.get("beaten",[]):return
	if bet not in [0,10,25,50] or bet>data.coins:return
	duel_side=true
	return_spot=walk_return if cinematic else cam.global_transform
	stake=bet
	if bet:pay(bet)
	if camera_tween:camera_tween.kill()
	theatre.hide()
	dialog.hide()
	mode="transition"
	cinematic=false
	game_view=true
	set_arena(true,id)
	challenge()

func challenge_secret(id=5):
	if not can_play_endings() or not Route.available(data,ORDER.size(),id):return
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
	if not freed():return
	gesture(captive,"cheie")
	var duel=["Îl provoc pe Petruț",challenge_secret.bind(5)]
	var msg="Mi-ai deschis ușa. Acum mai avem de jucat o mână, tu și cu mine."
	if Route.board(data,ORDER.size(),Route.BANK):
		duel=["Plec cu biletul lui Petruț",depart.bind(Route.BANK)]
		msg="Ai biletul. Dacă adormi pe drum, să nu uiți să cobori."
	panel("Petruț",msg,[["Păcatele interzise",sin_page.bind(7)],duel,["Unde sunt secretele?",petrut_tip],["Ne vedem",leave]],"CRAMĂ   ◆   %d LEI"%data.coins,"res://Han/Cheie.png")

func petrut_tip():
	panel("Petruț" if person=="Liber" else seat_name(person),"Apasă pe soarele sculptat din stânga lăutarilor. Sus, în baia camerei 1, uită-te în ochiul din perete. Acolo își ține Purcar registrul.",[["Înapoi",petrut_trade if person=="Liber" else leave]],"DOUĂ TAINE")

func price():
	if pact==Rematch.NICU and rerolls==0:return 0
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
	if p>.981 and last_rule!=11:return 11
	if p>.95 and last_rule!=9:return 9
	var options=[1,2,7,8,10]
	if not timed:options.append(3)
	options.erase(last_rule)
	return options.pick_random()

var next_tray={}
func refill(i):
	# A sip reserves a new pour at this position on the NEXT tray. The already
	# accepted commitments, gains, water slot and tarot targets stay intact.
	var alternatives=data.unlocked.duplicate()
	alternatives.erase(table_ids[i])
	if alternatives:next_tray[i]=alternatives.pick_random()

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
		b.mesh=bottle_at(id).mesh
		b.position=Vector3(tray[i].position.x,.766,-.108) if n==3 else tray[i].position+Vector3(-.111,.002,-.046)
		b.rotation=Vector3.ZERO
		b.scale=Vector3.ONE*.15
		var amount=(.81 if id==21 else .665) if n==3 else (.60 if id==21 else .476)
		create_tween().tween_property(b,"scale",Vector3.ONE*amount,.25).set_delay(.036*i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reward=Bank.reward(data,seats[0]) if in_campaign() else 0
	if not duel_side and seats[0]!=7:
		reward+=power(0)+3*talent(2)
		if pact==Rematch.BORA:reward+=24
	else:reward+=stake

func value_for(id):
	var amount=potency(id)+clampi(duel_no-4,0,3)
	if quick_cup:return amount
	match challenge_id:
		2:return amount*2
		11:return amount*3
		5:return amount+3
		6:return 15
		8,9:return amount+(5 if challenge_id==8 else 9)
	return amount

# A revealed drink and its number share one click target at the cup.
func label_cup(btn,i):
	var shown=i in known or (reveal and i==reveal_idx)
	var name_tag="Artesia" if doses[i]==0 else DRINKS[table_ids[i]]
	var detail=btn.disabled or i in [safe,imposed,spiked] or shown
	btn.text=str(i+1)
	if i==first_pick:btn.text+="  ·  "+tr("Prima")
	elif i==forced:btn.text+="  ·  Rival"
	elif btn.disabled:btn.text+="  ×"
	elif i==safe:btn.text+="  ·  "+tr("Scut")
	elif shown:btn.text+="  ·  "+cup_preview(i)+"\n"+name_tag
	elif i==imposed:btn.text+="  ·  "+tr("A ta")
	elif i==spiked:btn.text+="  ·  "+tr("Întărită")
	btn.add_theme_font_size_override("font_size",13 if shown and not btn.disabled else 17)
	btn.size=Vector2(136,52) if detail else Vector2(78,41)

func challenge():
	table_fx.dismiss()
	if data.rest and seats[0]!=7 and not duel_side:
		rest_prompt()
		return
	if data.ian and in_campaign() and not secret_fight and seats[0] in Rematch.DEALS:
		Rematch.offer(self)
		return
	start_challenge(-1)

var duel_entry={}
var legacy=Tarot.new_duel()
var sale_value=0
var duel_side=false
var stake=0
var rolled_duel=false

func start_challenge(deal):
	bilan.begin()
	rolled_duel=false
	# Save the stakes once, before the first offer. Later hands keep this baseline.
	duel_entry.clear()
	if (not data.hard or duel_side or seats[0]==7) and sparring<0:
		duel_entry={ "coins":data.coins, "spent":data.totals.spent,
			"alcohol":data.alcohol, "night_cap":data.night_cap,
			"aromas":data.aromas.duplicate(), "tarot":data.friendship.get("tarot",-1) }
	evolved=false
	pact=deal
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
	battle_music(0,true)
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
	brief+="\n"+bilan.offer()
	var opts=[["Accept",lock_offer.bind(true)],["Schimbă   %d lei"%cost,reroll_challenge,data.coins<cost]]
	panel(R.TESTS[challenge_id],brief,opts,("PROVOCARE" if challenge_id else "LA MASĂ")+"    ◆    "+opponent.to_upper(),table_fx.icon(seats[0]))
	table_fx.offer(brief)
	cue("Dop",-11.)

func lock_offer(accept):
	if phase!="offer" or mode!="dialog" or accepted_rule:return
	if not accept:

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
	spend(cost)
	rolled_duel=true
	rerolls+=1
	var previous=challenge_id
	challenge_id=draw_rule()
	if challenge_id==previous:challenge_id=1 if previous==0 else 0
	layout_drinks()
	sound("Jetoane")
	commit()
	challenge_page()

# Only the live table pays tarot costs. A saved game always resumes in the inn.
var duel_tax=0

func resistance():
	return maxi(15,base_resistance()-(8 if data.curse else 0))

func inn_limit():
	return maxi(resistance(),own_cap+duel_tax)
var evolved=false
var reaction_step=0
const TIPSY=[
	["Măi, am auzit nicovala. Care-a dat?", "Dacă bat trei cuie, mi se oprește masa?", "Purcar, dă-mi cleștele. Mi-a fugit toarta."],
	["Lupu, stai! Ăla-i papucul meu.", "Ia zi, Lupu. Stânga? Bine. Merg pe dreapta.", "Cine-a pus perna în ceașcă?"],
	["Ți-aș da un pont, da’ l-am uitat.", "Care din voi doi m-a pălmuit?", "Dacă pic, zi că-mi leg șiretu’."],
	["Așa. Acum începe să aibă gust.", "Mai pune. Tocmai mi s-a încălzit mâna.", "Ultima ceașcă? Atunci joc pe tot."],
	["Am turnat mai mult decât ai băut tu.", "Încearcă iar cu tarotul. Sunt atent.", "Încă țin cheia. Tu mai ții cărțile?"],
	["Ți-am prins ritmul.", "Ai clipit. Acum îți iau cărțile.", "Lasă lumina. Văd și pe întuneric."],
	["Ez még csak a bemelegítés.", "Két szarvast látok. Te is?", "A kulacsom! Ki vitte el a kulacsom?"],
	["Nu s-a mișcat podul de la atâta.", "Dă-i, că încă țin malul.", "Cipri, ține-mă că mă ia apa!"]
]
const REACTIONS=[
	["gest","nervi","ametit"],["ras","ruga","ametit"],["gest","ras","ametit"],
	["ras","tarot","palma"],["servire","gest","pandeste"],["cheie","pandeste","nervi"],["gest","ras","ametit"],["gest","nervi","ametit"]
]
func react_to_glass():
	if quick_cup or rival>=cap:return
	var who=seats[0]
	mind.sync(foe_dose(),0.)
	var stage=mind.glass_stage(who,float(rival)/maxi(1,cap))
	if stage<=reaction_step:return
	reaction_step=stage
	var pose=REACTIONS[who][stage-1]
	gesture(actor,pose if actor.sprite_frames.has_animation(pose) else "vorba")
	actor.speed_scale=1.+(.05*stage if who==3 else 0.)-.34*mind.model.intensity()
	var line=hud.get_node("Replica")
	line.text=short_name()+"   ·   "+tr(TIPSY[who][stage-1])
	line.modulate.a=1.
	line.show()
	quote_time=3.1
	voice(10 if who==7 else (9 if who==6 else who))
	table_fx.glass_response(who,stage)

func evolve():
	if quick_cup or evolved or rival<cap*.5:return
	evolved=true
	table_fx.burst("A doua suflare",2)
	duel_line(3,3.8)
	battle_music(1)
	gesture(actor,"nervi")
	spark(actor.global_position)
	twist=.68

func foe_dose()->float:
	return rival*(100./maxi(1,cap))

func prime_scores(quick):
	duel_tax=0
	me=0 if quick else (maxi(21,data.alcohol) if seats[0]==2 else data.alcohol)
	rival=9 if not quick and seats[0]==2 else 0
	own_cap=resistance()
	me=mini(me,own_cap-1)
	cap=Book.rival_limit(data,seats[0])
	if data.ian and not quick and in_campaign() and seats[0] in ORDER and not Rematch.unlocked(data):
		cap+=Rematch.EARLY_TOLERANCE

func begin(quick:bool):
	intense=PhaseTwo.new()
	legacy=Tarot.new_duel()
	if quick:pact=-1
	reaction_step=0
	hand.clear()
	split_time=-1.
	war=preload("res://Han/razboi.gd").new()
	pressure_awake=false
	cork_guard=0
	foe_cork=0
	foe_coins=6
	foe_hand.clear()
	reset_tarot()
	last_win=false
	if camera_tween:camera_tween.kill()
	labels_off()
	reading.hide()
	phase="duel"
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
	prime_scores(quick)
	sample_id=-1
	match_seed=randi()
	deck_rng.seed=match_seed
	mind.setup(seats[0],match_seed^0x2a439,foe_dose(),data.hard)
	breeze.cat.social.decoy=false
	leisure.nodded=false
	leisure.next_hiccup=t+2.6
	mind.ian=data.ian
	if not quick:
		mind.meet(data.rivals,match_seed)
		gestures.next_trick=-1.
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
	match pact:
		Rematch.NICU:cap+=8
		Rematch.CIPRI:cap+=12
		Rematch.ROBI:foe_hand.append(9)
		Rematch.BORA:foe_hand.append(6)
	if not duel_side:return_spot=cam.global_transform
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
	else:
		if pact==Rematch.ROBI:
			mind.belief.merge_draw({"L":1.})
			await store_card(11)
		new_hand()

func player_evolve():
	if pressure_awake or data.sins.is_empty() or me>=own_cap or me*2<own_cap:return
	pressure_awake=true
	own_cap+=mini(12,2+data.sins.size())
	data.night_cap=inn_limit()
	table_fx.burst("Păcatele te țin în picioare",3)
	sound("Descantec",-6)

func refresh_meter():
	meter.get_node("Text").text="TU   %d / %d        ◆        %s   %d / %d"%[me,own_cap,opponent.to_upper(),rival,cap]
	for j in 2:
		var meter_bar=hud.get_node("Masuri").get_child(j)
		meter_bar.max_value=cap if j else own_cap
		create_tween().tween_property(meter_bar,"value",float([me,rival][j]),.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func reset_tarot():
	Tarot.clear_hand(legacy)
	recap_draws.clear()
	recap_cups=""
	imposed=-1
	spiked=-1
	double_player=false
	first_pick=-1
	enemy_after=0
	had_spirits=false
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

func new_hand():
	noroc.clear()
	tarot_limit=data.slots
	last_win=false
	earned=-1
	duel_no+=1
	if leisure.drowsy():
		await leisure.doze()
		if not game_view:return
	if breeze.cat.social.can_jump():
		await breeze.cat.social.interrupt()
		if not game_view:return
	if duel_no>1:
		intense.start(self)
		evolve()
		serve()
		more_rounds=true
		rerolls=0
		challenge_id=draw_rule()
		layout_drinks()
	reset_tarot()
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
		var shuffle_time=.135-.009*pass_no if motion==0 else .24
		for k in n:
			var i=next[k]
			var cup=tray[i]
			var end=spots[k]
			tw.tween_method(arc.bind(cup,cup.position,end,i),0.,1.,shuffle_time)
		sound("Carton",-9)
		await tw.finished
		order=next
	for i in n:gestures.waves[i].reset()
	var old_ids=table_ids.duplicate()
	var old_doses=doses.duplicate()
	mind.observe_cups(old_doses,order,evolved,old_ids)
	mind.planner.prepare(mind,range(n),cap-rival,water)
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
const Pace=preload("res://Han/AI/ritm.gd")
func pace_mode():
	return 2 if data.ian else 1 if data.hard else 0
func bonus_seconds():
	return (.25 if 1 in data.pages else 0.)+.035*talent(1)+.004*(data.level-1)+power(6)*.001

var mind=preload("res://Han/AI/jucator.gd").new()
var match_seed=0
var deck_rng=RandomNumberGenerator.new()
var flipped_at=0.
var rash=false
var bonus_hand=false
var no_sandwich=false
var split_time=-1.
var pressure_awake=false
const PhaseTwo=preload("res://Han/AI/ian.gd")
var intense=PhaseTwo.new()
var mood_light=0.

func slap_round():
	gestures.reset_round()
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
		if duel_no==1 and mind.adaptive:
			var line=mind.memory.remark(TranslationServer.get_locale().begins_with("en"))
			if line!="":
				duel_line(0,2.4)
				hud.get_node("Replica").text=short_name()+"   ·   "+line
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
	if split_time>=0:msg="PURCAR AMESTECĂ" if split_time<war.DEAL_AT else "PURCAR ÎMPARTE"
	elif bonus_hand:msg="TAROT EXCLUSIV"
	elif war.due>=0:msg="ULTIMA CARTE"
	elif war.attempts:msg+="   ·   RĂSPUNS ×%d"%war.attempts
	else:msg="RÂNDUL TĂU" if mine else msg
	var prompt_turn=cards.get_node("Pista/Regula")
	prompt_turn.text=("ULTIMA PALMĂ" if final_hand else "MÂNA  %02d"%duel_no)+"   ◆   "+msg
	var width=maxf(214.,prompt_turn.get_minimum_size().x+52.)
	prompt_turn.get_parent().size.x=width
	# Keep the arm and card pile clear. Anchor the turn marker under the player.
	prompt_turn.get_parent().position=Vector2(maxf(-295.,-96.-width*.5),124.-cards.position.y)
	rule_label.text=R.TESTS[challenge_id].to_upper()+"\n"+("Artesia  −%d   ·   "%(water+power(7)) if wet else "")+"%d cești"%table_ids.size()

func hand_flip():
	if mode!="slap" or war.turn!=0 or war.due>=0 or split_time>=0 or t<pressed_time+.13:return
	deal_next()

func deal_tick(dt):
	if split_time>=0:
		var old=split_time
		split_time+=dt
		if old<war.DEAL_AT and split_time>=war.DEAL_AT:update_deck()
		table_fx.shuffle_sound(old,split_time)
		if split_time>=war.DEAL_END:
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
	waiting=.99 if valid else decision[3]
	if valid and spotted:
		waiting=Pace.window(pace_mode(),seats[0],decision[2],bonus_seconds(),challenge_id==1,alcohol_level())
		if pact==Rematch.MATEI:waiting+=.12
	if breeze.cat.social.decoy and war.turn==1 and not valid and not rash and war.due<0:
		waiting+=.24
		breeze.cat.social.decoy=false
	if rash:waiting=.34
	if war.due>=0 and not valid:waiting=.59
	gestures.dealt(mine)

func strike():
	if mode!="slap" or split_time>=0 or not last_ranks:return
	bilan.strike(valid,t-flipped_at)
	if mind.adaptive:mind.memory.press(t,t-flipped_at,valid,war.pattern)
	if not valid and not final_hand:
		intense.wrong(self)
		me+=8 if pact==Rematch.MATEI else 4
		refresh_meter()
	if in_campaign() and not quick_cup:
		History.strike(data.totals,valid,t-flipped_at)
		commit()
	finish_slap(valid)

func ai_choice(free,largest=false):
	return mind.guess(free,{},largest)

func palm_bonus():
	return 3 if not data.hard else 2

func take_value(n,for_me):
	var v=doses[n]
	if v==0:
		var refill_water=maxi(water,10 if legacy.spring==n else 0)
		return -mini(refill_water+power(7) if for_me else refill_water,me if for_me else rival)
	if n==safe and for_me==last_win:return 0
	if not for_me and not last_win:v=maxi(0,v-twin_discounts.get(n,0))
	if not for_me and foe_def>0 and n not in legacy.pierce:
		v=maxi(0,v-foe_def)
		foe_def=0
	return v

# Rivals keep only cards actually earned by drinking. Artesia never awards one.
var foe_hand=[]
func enemy_draw(n,reserved=false):
	if quick_cup or (not had_spirits if reserved else doses[n]<=0):return
	var id=table_ids[n]
	if id<0:return
	if foe_hand.size()>=2+mini(4,data.day):foe_hand.pop_front()
	foe_hand.append(id)

func enemy_tarot():
	if data.hard and mind.adaptive:
		var copies=intense.mirror(self)
		var pick=-1
		var count=0
		for c in copies:
			if Tarot.reason(self,c,false)!="":continue
			intense.tell(self,"Oglinda · "+R.TITLES[c],"Mirror · "+tr(R.TITLES[c]))
			pick=await enemy_play(count,3,c,true)
			count+=1
			if c in [5,7,12,13] or me>=own_cap or rival>=cap:return pick
		var depth=(3 if data.ian else 2)-count
		var legal=foe_hand.filter(func(card):return Tarot.reason(self,card,false)=="")
		if not legal or depth<=0:return pick
		var tries=(800 if intense.active else 420) if data.ian else 200
		var plan=await mind.planner.search(mind,legal,available(),rival,me,cap,own_cap,water,depth,tries,get_tree())
		for c in plan:
			if c not in foe_hand or Tarot.reason(self,c,false)!="":continue
			pick=await enemy_play(count,depth,c)
			count+=1
			if c in [5,7,12,13] or me>=own_cap or rival>=cap:break
		return pick
	var pick=-1
	var chain=2 if seats[0] in [3,4,5,6,7] and foe_hand.size()>1 else 1
	for turn in chain:
		if not foe_hand or me>=own_cap or rival>=cap:break
		pick=await enemy_play(turn,chain)
		if pick<0:return Tarot.preferred(self) if turn else -1
		if legacy.enemy_play in LAST_CARDS or legacy.enemy_play==12:break
	return pick

func enemy_play(turn,chain,planned=-1,copied=false):
	var pick=-1
	var priority=0.
	var here=available()
	for id in ([] if planned>=0 else foe_hand):
		if Tarot.reason(self,id,false)!="":continue
		var value=0.
		var rank=Tarot.level_of(self,id,false)
		var path=Tarot.path_of(self,id,false)
		match id:
			0,3,19:
				var benefit=mini(rival,Book.healing(id,rank,path))-Book.penalty(id,rank,path)
				if benefit>0 and (rival>=cap*.55 or cap-rival<=16):
					value=benefit*(.45 if cap-rival<=16 else .23)
			16,20:
				var moved=mini(rival,12) if id==20 else floori((rival-me)/2.)
				value=clampf((2*moved-Book.penalty(id,rank,path))*.29,0.,6.)
			6,9,27:value=4.
			23,29:value=2.7
			24,25,26:value=4.5
			28:value=3.8
			30:value=8.
			7,11,12,17,21,22:value=3.0
			5,13:value=3.4
			8,18:value=1.5
			1,2,10,14,15:value=2.0
			4:if here.size()>2:value=1.0
		value=mind.tarot_score(value,id,rival,cap,me,own_cap)
		if turn+1<chain:
			if id in LAST_CARDS or id==12:value*=.3
			if id in [6,27] and 5 in foe_hand:value+=6.
			if id in [2,10,14,15] and 5 in foe_hand:value+=2.
		elif id==5 and legacy.spikes:value+=6.
		if value>priority:
			pick=id
			priority=value
	if planned>=0:pick=planned
	if pick<0:return -1
	if not copied:foe_hand.erase(pick)
	bilan.spells[1]+=1
	legacy.enemy_play=pick
	var cast_level=Tarot.level_of(self,pick,false)
	var cast_path=Tarot.path_of(self,pick,false)
	var aimed=[]
	var cup_target=Tarot.play_enemy(self,pick,here,aimed)
	var played=tr("%s joacă %s.")%[opponent,tr(R.TITLES[pick])+" "+Book.NAMES[cast_level-1]]
	perk=played+" "+perk
	refresh_meter()
	gesture(actor,"tarot" if seats[0]<4 else "gest")
	tarot_fx(pick)
	say(played,1.94)
	await table_fx.cast_tarot(pick,Vector2(hud.size.x*.5,265),Vector2(hud.size.x*.5,474),true,cast_level,cast_path)
	if cast_path and motion!=2:
		await legendary_fx(pick,cast_path,here,aimed)
	else:await get_tree().create_timer(.72).timeout
	return cup_target

func finish_slap(won,why="slap"):
	if mode!="slap":return
	bilan.hand(won)
	mode="resolution"
	if why!="privilege":
		if mind.adaptive:mind.memory.close_window(t)
		mind.feedback(0 if won else 1,why,t-flipped_at,valid)
		war.award(0 if won else 1)
	update_deck()
	table_fx.impact(won,why)
	if why=="slap" and lighting.quality>=2 and motion==0:
		for i in mini(tray.size(),table_ids.size()):
			if tray[i].is_visible_in_tree() and i<doses.size() and doses[i]>=0:
				preload("res://Han/stropi.gd").burst(tray[i],Color(BREWS[table_ids[i]]))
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
	Tarot.rescue(self)
	if final_hand:
		result(won)
		return
	if me>=own_cap:
		result(false)
		return
	bilan.earn(won,why)
	last_win=won
	if won and mind.adaptive:
		mind.memory.habits.start_hand(me,power(3)>0 or power(7)>0 or data.bonus or pact==Rematch.CIPRI)
	if not won and cork_guard:
		cork_guard-=1
		block=true
		foe_bias=0
		perk="Dopul a blocat tarotul și atacul."
		sound("Descantec",-6)
		spark(at_table(Vector3(0,1.14,.186)))
	elif not won and seats[0]==7:
		foe_bias=5 if evolved else 3
		foe_def=3 if evolved else 2
		perk="Curentul Someșului   ·   +%d la tine, scut %d la Mocan"%[foe_bias,foe_def]
	elif not won and seats[0]==1:
		foe_def=5 if evolved else 3
		perk="Robi își apără %d puncte."%foe_def
	elif seats[0] in [0,3,4,5,6] and not won:
		foe_bias=(3 if seats[0]==0 else (5 if secret_fight else 4))+(1 if evolved else 0)
		perk="Atac    +%d la ceașca ta."%foe_bias
	if not won:
		if not block:table_fx.burst("Scut de %d puncte"%foe_def if foe_def>0 else ("Ceașca ta  +%d"%foe_bias if foe_bias>0 else "Alege primul"),1)
		var first=-1
		if not block:
			first=await enemy_tarot()
			var multiplier=Tarot.reserve_attack(legacy,0)
			if multiplier>1:foe_bias=maxi(foe_bias,3)*multiplier
		Tarot.rescue(self)
		if me>=own_cap:
			result(false)
			return
		if first<0:first=ai_choice(available())
		# Reserve the first pick. Score and draw only once both cups are raised.
		first_dose=L.dose(take_value(first,false),seats[0])+power(4)
		had_spirits=doses[first]>0
		doses[first]=-1
		samples[first].hide()
		reveal_idx=doses.find(0)
		perk=opponent+" a ales ceașca %d. "%[first+1]+perk
		await noroc.reserve(first)
	else:
		if foe_cork>0:
			foe_cork-=1
			tarot_limit=0
			block=true
			perk=tr("Dopul rivalului a blocat tarotul și atacul tău.")
			sound("Descantec",-6)
		else:perk="Câștigi palma. Prima lui băutură alcoolică primește +%d."%palm_bonus()
		if power(3)>0:reveal_water(power(3))
		if data.bonus or pact==Rematch.CIPRI:
			var consumed_bonus=data.bonus
			data.bonus=false
			var remaining=available()
			remaining.sort_custom(func(a,b):return doses[a]<doses[b])
			if remaining[0] not in known:known.append(remaining[0])
			reveal=true
			if consumed_bonus:commit()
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
	if in_campaign():Ledger.record(data,id)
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
	fresh.material=foil(earned)
	recap_draws.append(fresh.texture)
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

func sell_card(card_index):
	if not overflow or card_index>=hand.size() or card_index< -1:return
	overflow=false
	mind.belief.remove()
	sale_value=Bank.sell(data,earned if card_index<0 else hand[card_index])

	if card_index==-1:sold=true
	else:hand[card_index]=earned
	data.coins+=sale_value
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
		panel("Mâna e plină","Ai tras "+mark(earned)+". Alege din evantai ce înlocuiești.",[["Vând cartea nouă  ·  +%d lei"%Bank.sell(data,earned),sell_card.bind(-1)]],"TAROT   ◆   "+capacity(),R.art(earned))
	else:
		panel("Cărțile tale",txt,opts,"TAROT   "+capacity()+"   ◆   JUCATE %d / %d"%[cast,tarot_limit],R.art(hand[0]))
	if camera_tween:camera_tween.kill()
	camera_tween=look_at_point(at_table(Vector3(.294,1.32,1.589)),at_table(Vector3(.375,1.02,.0)),45,.25)
	for i in 6:
		var b=leaves.get_child(i)
		b.visible=i<hand.size()
		if not b.visible:continue
		b.texture_normal=load(R.art(hand[i]))
		b.material=foil(hand[i])
		var delta=i-.5*(hand.size()-1)
		b.pivot_offset=Vector2(79.5,234)
		var dest=Vector2(300+delta*minf(141.,497./maxi(1,hand.size()-1)),8+4*delta*delta)
		b.set_meta("home",dest)
		b.z_index=0
		b.scale=Vector2.ONE
		b.self_modulate=Color.WHITE
		var anim=animate_card(b)
		if lighting.quality>=2 and motion==0 and rank_of(hand[i])==4:
			dest.y-=22.
			b.set_meta("home",dest)
			anim.tween_property(b,"position",dest,.62).from(Vector2(281,292)).set_delay(.036*i).set_trans(Tween.TRANS_SINE)
			anim.tween_property(b,"scale",Vector2.ONE,.57).from(Vector2(.78,.78)).set_delay(.036*i)
		else:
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
	preview.material=b.material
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
		panel("Schimbul","Vinzi "+mark(id)+(" pentru %d lei și faci loc pentru "%Bank.sell(data,id))+mark(earned)+".",[["Fac schimbul   ·   +%d lei"%Bank.sell(data,id),sell_card.bind(i)],["Înapoi",open_hand]],"TAROT   ◆   "+capacity(),R.art(earned))
		return
	reading.get_node("Sfat").visible=false
	var reason=Tarot.reason(self,id,true)
	var opts=[["Înapoi la cărți",open_hand]]
	if not fan_only:opts.push_front(["Alege ținta" if Tarot.count(self,id)>0 else "Joacă această carte",activate_card,reason!=""])
	opts.append([binds.local("Inspectează cartea","Inspect card"),func():inspection=Inspect.examine(self)])
	panel(mark(id),effect(id)+("\nUltima carte. Alegi imediat ceașca." if id in LAST_CARDS else "")+("\n"+reason if reason and not fan_only else ""),opts,DRINKS[id].to_upper()+"   ◆   MIN. %d"%needs(id),R.art(id))

func available():
	return range(doses.size()).filter(func(n):return doses[n]>=0)

func activate_card():
	if not last_win or overflow or selected<0 or selected>=hand.size() or fan_only or cast>=tarot_limit or mode!="dialog":return
	var id=hand[selected]
	if Tarot.reason(self,id,true)!="":return
	legacy.targets.clear()
	if Tarot.count(self,id)>0:
		choose_cup(true)
	else:play_leaf(-1)

func cancel_target():
	legacy.targets.clear()
	if mode=="pour" and first_pick>=0:
		first_pick=-1
		choose_cup()
		return
	if mode=="aim" or (mode=="pour" and last_win and not quick_cup and cast<tarot_limit and not hand.is_empty()):open_hand()
	elif mode=="pour" and quick_cup:leave()

func play_leaf(n):
	if not last_win or overflow or selected<0 or selected>=hand.size() or fan_only or cast>=tarot_limit:return
	if n>=0 and n==forced and hand[selected]==4:
		say("Această ceașcă e deja promisă adversarului.",2)
		return
	var id=hand[selected]
	if Tarot.reason(self,id,true)!="":return
	var need=Tarot.count(self,id)
	if need>0:
		if mode!="aim" or n not in available():return
		if Tarot.ineffective(self,id,n,true):
			say("Cartea nu schimbă această ceașcă. Alege alta.",3.)
			return
		if n in legacy.targets:return
		legacy.targets.append(n)
		var left=available().filter(func(q):return q not in legacy.targets and not Tarot.ineffective(self,id,q,true))
		if legacy.targets.size()<need and left:
			picks.get_child(n).disabled=true
			picks.get_child(n).text=str(n+1)+"  ✓"
			say("Ținte alese %s   ·   Mai alege %d"%[str(legacy.targets.map(func(i):return i+1)),mini(left.size(),need-legacy.targets.size())],60.)
			return
	elif mode!="dialog" or n!=-1:return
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
	gesture(actor,"tarot" if seats[0] not in [4,5] else "cheie")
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
	bilan.spells[0]+=1
	used_tarot=true
	if mind.adaptive:mind.memory.tarot(id,rank_of(id))
	mind.belief.remove(id)
	hand.remove_at(selected)
	selected=-1
	perk=mark(id)+" • jucată"
	var previous=known.duplicate()
	if in_campaign() and id not in data.played:data.played.append(id)
	var branch=L.branch(data,id)
	var present=available() if branch else []
	var aimed=legacy.targets.duplicate()
	var applied=intense.apply_player(self,id,n,aimed)
	if applied and id==23:
		mind.belief.merge_draw({String.chr(65+legacy.last_foe):1.})
		if in_campaign():Ledger.record(data,legacy.last_foe)
	for q in legacy.targets:
		if id in [6,27]:spark(tray[q].global_position)
	legacy.targets.clear()
	Tarot.rescue(self)
	commit()
	refresh_meter()
	if me>=own_cap:
		result(false)
		return
	if applied and branch and motion!=2:
		var affected=known.filter(func(q):return q not in previous or id in [8,14,15]) if id in [1,2,10,14,15] else []
		await legendary_fx(id,branch,present,affected if affected else aimed)
	if rival>=cap:
		result(true)
		return
	intense.start(self)
	if intense.active and cast==1:
		await intense.current(self)
	if applied and id==29 and legacy.options:
		var opts=[]
		for choice in legacy.options:opts.append([mark(choice),read_page.bind(choice)])
		phase="draft"
		panel("Manuscrisul","Alege o carte pentru mâna ta.",opts,"vr   ◆   SAKE",R.art(id))
		return
	if applied and id in LAST_CARDS:tarot_limit=cast
	if id in R.TARGETED or id in [8,10,13,14,15]:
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

func read_page(id):
	if mode!="dialog" or phase!="draft" or id not in legacy.options or hand.size()>=data.slots:return
	legacy.options.clear()
	mind.belief.hidden_gift()
	hand.append(id)
	if in_campaign():Ledger.record(data,id)
	tarot_limit+=1
	commit()
	open_hand()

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
	picking_pose=cam.global_transform
	mode=phase
	picks.show()
	back_button.visible=aim or quick_cup or first_pick>=0 or (last_win and cast<tarot_limit and not hand.is_empty())
	back_button.text="Renunță   ·   Esc" if aim or quick_cup else "Vezi tarotul   ·   Esc"
	if first_pick>=0:back_button.text="Schimb prima   ·   Esc"
	for i in picks.get_child_count():
		var btn=picks.get_child(i)
		btn.visible=i<doses.size() and doses[i]>=0
		btn.disabled=not aim and not can_drink(i)
		if btn.visible:label_cup(btn,i)
	place_cup_labels(0.)
	toast.hide()
	if double_player:
		say(tr("Pentru doi   ·   Alege prima ceașcă.") if first_pick<0 else tr("Pentru doi   ·   Ai ales %d. Alege a doua ceașcă.")%(first_pick+1),60.)
	elif imposed>=0:
		say(tr("Schimbul de tură   ·   Rivalul ți-a ales ceașca %d.")%(imposed+1),60.)
	elif extra:
		say("Ospățul   ·   Rivalul va bea trei cești." if legacy.triple else tr("Pentru doi   ·   Alege o ceașcă. Rivalul va bea două."),6.)
	elif bonuses() and not report and not aim:
		say(bonuses(),2.)
	elif (not last_win or block) and not quick_cup and perk:
		say(perk,2.1)
	elif report:
		say(report,2.)
	elif aim:
		say("%s   ·   Alege %d"%[R.TITLES[hand[selected]],Tarot.count(self,hand[selected])],60.)


# A target never doubles as a drink. Only a separate confirmation can drink.
func my_dose(i,attack=true):
	var val=take_value(i,true)
	if val<=0:return val
	if not block and attack:val+=foe_bias
	if i==imposed:val+=gift_strength
	var guarded=0 if i in legacy.pierce else shield+double_guard
	var discount=twin_discounts.get(i,0) if last_win else 0
	return maxi(0,val-(4 if 2 in data.pages else 0)-guarded-discount)

func can_drink(i):
	return i>=0 and i<doses.size() and doses[i]>=0 and i!=forced and i!=first_pick and (imposed<0 or i==imposed)

func cup_preview(i):
	if first_pick<0 or first_pick==i:return "%+d"%my_dose(i)
	# Do not disclose a hidden first cup through the second one's preview.
	if first_pick not in known and not (reveal and first_pick==reveal_idx):
		if doses[i]==0:return "−%d"%int(water+power(7))
		var low=my_dose(i,false)
		var high=my_dose(i)
		return "%+d…%+d"%[low,high] if low!=high else "%+d"%low
	if doses[i]==0:return "%+d"%(-mini(water+power(7),me+my_dose(first_pick)))
	return "%+d"%my_dose(i,doses[first_pick]==0)

func cup_info(i):
	if i in known or (reveal and i==reveal_idx):
		return ("Artesia" if doses[i]==0 else DRINKS[table_ids[i]])+"   ·   "+cup_preview(i)
	return tr("Conținut necunoscut.")

func request_cup(i):
	if i not in available():return
	if mode=="aim":
		play_leaf(i)
		return
	if mode!="pour" or not can_drink(i):return
	if double_player and first_pick<0:
		first_pick=i
		choose_cup()
		return
	phase="drink_check"
	picks.hide()
	back_button.hide()
	labels_off()
	var title=tr("Ceașca %d")%(i+1)
	var info=cup_info(i)
	var by="ALEGEREA TA"
	if double_player:
		by=tr(R.TITLES[13]).to_upper()
		title=tr("Ceștile %d și %d")%[first_pick+1,i+1]
		info="%d. %s\n%d. %s"%[first_pick+1,cup_info(first_pick),i+1,info]
	elif imposed>=0:by=tr(R.TITLES[5]).to_upper()
	elif legacy.triple:info+="\nRivalul bea trei cești."
	elif extra:info+="\n"+tr("Rivalul bea două cești.")
	if i==safe:info+="   ·   "+tr("Protejată")
	elif last_win and safe>=0:info+="\n"+tr("Doar ceașca %d e protejată.")%(safe+1)
	if i==spiked:info+="   ·   "+tr("Întărită")
	if enemy_after:info+="\n"+tr("După ce bei primești încă %d puncte.")%enemy_after
	if bonuses():info+="\n"+bonuses()
	var opts=[["Ciocnim!",confirm_cup.bind(i)],["Aleg alta    ·    Esc",choose_cup]]
	if last_win and not quick_cup and hand and cast<tarot_limit:opts.append(["Înapoi la tarot",open_hand])
	if imposed>=0:opts[1][0]="Văd masa    ·    Esc"
	panel(title,info,opts,by,R.art(13) if double_player or extra else (R.art(5) if imposed>=0 else "res://Tarot/00-verso.png"))

func confirm_cup(i):
	if phase!="drink_check" or mode!="dialog" or not can_drink(i):return
	dialog.hide()
	mode="pour"
	pour(i)

func drink_player_cup(n,attack):
	if not quick_cup:bilan.cups[0]+=1
	var delta=my_dose(n,attack)
	var is_water=doses[n]==0
	var id=table_ids[n]
	if not is_water:
		if quick_cup:sample_id=id
		else:
			remember_glass(id,delta)
			if id not in NEW.unlocked:data.special_run=true
	aftertaste=clampf(aftertaste+delta*.012,0.,.37)
	if not quick_cup and is_water:dilute(me,me+delta)
	me+=delta
	if not quick_cup and in_campaign():
		if is_water:History.water(data.totals,History.CUP_ML)
		else:data.totals.cups+=1
	refill(n)
	doses[n]=-1
	twist=.21 if is_water else .7

func pour(i):
	if mode!="pour" or not can_drink(i):return
	if double_player and first_pick not in available():return
	# Lock both orders before the toast. No cup can be served to both seats.
	var ours=[first_pick,i] if double_player else [i]
	var others=available()
	for n in ours:others.erase(n)
	var chosen=noroc.first
	var reserved=chosen>=0
	if not reserved and others:
		chosen=forced if forced in others else ai_choice(others)
	others.erase(chosen)
	var theirs=[chosen] if chosen>=0 else []
	if extra:
		if others.is_empty():return
		for j in (2 if legacy.triple else 1):
			if not others:return
			var second=ai_choice(others)
			theirs.append(second)
			others.erase(second)
	mode="resolution"
	phase="resolve"
	picks.hide()
	back_button.hide()
	labels_off()
	if lighting.quality>=2 and motion==0 and alcohol_level()>.78:
		var place=ours[0]
		preload("res://Han/stropi.gd").burst(tray[place],Color(BREWS[table_ids[place]]),true)
	if chosen>=0:await noroc.toast(ours[0],chosen)
	phase="resolve"
	earned=-1
	sold=false
	var special=false
	var bottles_drunk=[]
	var draw_slots=[]
	var cup_totals=[]
	var before=me
	if not quick_cup and last_win and mind.adaptive:
		var public_choices=available().filter(func(q):return q!=forced)
		# Only infer a preference when the order was observable throughout.
		var observed=public_choices.all(func(q):return q in mind.aside)
		var values=public_choices.map(func(q):return mind.aside.get(q,-1))
		mind.memory.habits.end_hand(observed and mind.aside.get(ours[0],-1)==values.min(),0 in values,observed and values.size()>1,doses[ours[0]]==0,own_cap)
	for n in ours:
		if n!=ours[0]:await noroc.second_player(n)
		var attack=bottles_drunk.is_empty()
		if doses[n]>0:
			draw_slots.append(n)
			bottles_drunk.append(table_ids[n])
			if bora_due() and table_ids[n]==6:
				special=true
				bora_given=true
				if 6 not in data.unlocked:data.unlocked.append(6)
		var prior_cup=me
		drink_player_cup(n,attack)
		if double_player:cup_totals.append("#%d  %+d"%[n+1,me-prior_cup])
	var cup_gain=maxi(0,me-before)
	if not quick_cup:
		me+=enemy_after+legacy.curse[0].pop_front()
		legacy.curse[0].append(0)
		if legacy.mirror and double_player:first_dose=maxi(0,first_dose-floori(cup_gain/2.))
	var mine=me-before
	if not quick_cup:
		data.alcohol=me
		data.night_cap=inn_limit()
		player_evolve()
		if in_campaign():commit()
	var prior=rival
	var mirror_total=0
	if not quick_cup:
		var bonus=palm_bonus()*Tarot.reserve_attack(legacy,1) if last_win and not block else 0
		for n in theirs:
			bilan.cups[1]+=1
			var held=n==chosen and reserved
			if n!=chosen:await noroc.second(n)
			var diff=first_dose if held else take_value(n,false)
			if not held:
				if n==forced:diff+=gift_strength
				if doses[n]>0:
					diff+=bonus
					bonus=0
				if n!=chosen and diff>0:diff=roundi(diff*legacy.extra_factor)
				diff=L.dose(diff,seats[0])
				mirror_total+=maxi(0,diff)
			mind.belief.tracked[n]=table_ids[n] if (had_spirits if held else doses[n]>0) else -1
			enemy_draw(n,held)
			refill(n)
			doses[n]=-1
			rival=maxi(0,rival+diff)
			if extra:cup_totals.append("#%d  %+d"%[n+1,diff])
	if cup_totals:
		recap_cups=(tr("Tu") if double_player else short_name())+"   ◆   "+"   ·   ".join(cup_totals)
	first_dose=0
	had_spirits=false
	if not quick_cup:
		rival+=rage+legacy.curse[1].pop_front()
		legacy.curse[1].append(0)
		if legacy.mirror and extra:me-=mini(cup_gain,floori(mirror_total/2.))
		Tarot.rescue(self)
		data.alcohol=me
		mine=me-before
	if me<own_cap:intense.start(self)
	var answer=rival-prior
	react_to_glass()
	refresh_meter()
	say(("BORA    ·    " if special else "")+"Tu   %+d      ◆      %s   %+d"%[mine,opponent,answer],1.28)
	await look_at_point(at_table(Vector3(0,1.495,1.58)),at_table(Vector3(0,1.135,.009)),44,.36).finished
	await get_tree().create_timer(.69).timeout
	for model in samples:model.hide()
	redraw_tray(3)
	var prizes=[]
	if not quick_cup and bottles_drunk and me<own_cap and rival<cap:
		mind.belief.deal(draw_slots)
		for id in bottles_drunk:
			# Bora can lend his signature bottle even if the player doesn't own it.
			var gift_id=Book.draw(id,NEW.unlocked,randf()) if id in data.unlocked else NEW.unlocked.pick_random()
			await store_card(gift_id)
			prizes.append("+%d lei"%sale_value if sold else tr(R.TITLES[gift_id]))
		var present=breeze.cat.social.claim()
		if present>=0:
			say(breeze.cat.social.local("Un dar de la Mița","A gift from Mița"),1.8)
			mind.belief.hidden_gift()
			await store_card(present)
			prizes.append("+%d lei"%sale_value if sold else tr(R.TITLES[present]))
	if quick_cup:
		panel("Noroc!","Ai nimerit %s. Ceașca de probă nu schimbă seria."%("Artesia" if bottles_drunk.is_empty() else DRINKS[table_ids[i]]),[["Încă o probă",again],["Mă ridic",leave]],"O CEAȘCĂ")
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
		if sold:recap_gift="Carte vândută   +%d lei"%sale_value
		if prizes.size()>1:recap_gift="\n".join(prizes)
		if bilan.last_reward:recap_gift+="\n"+binds.local("Provocare +%d lei","Challenge +%d lei")%bilan.last_reward
		var summary="Tu %+d   ·   %s %+d"%[mine,short_name(),answer]
		panel("Mâna %d"%duel_no,summary,[["Continuă",new_hand]])
		table_fx.offer(summary)


func again():
	sample_id=-1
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
	if sparring>=0:
		panel("Te ridici?","Proba se încheie fără miză.",[["Joc mai departe",resume_after_confirm],["Aleg alt adversar",finish_sparring]],"DUEL LIBER")
		return
	if duel_side or seats[0]==7:
		panel("Te ridici?","Seria rămâne intactă. O miză plătită nu se returnează.",[["Joc mai departe",resume_after_confirm],["Închei partida",result.bind(false)]],"AMICAL")
		return
	if not data.hard:
		panel("Te ridici?","Pierzi doar duelul. Rămâi în aceeași zi și poți cere revanșa.",[["Joc mai departe",resume_after_confirm],["Închei partida",result.bind(false)]],"UȘOR")
		return
	panel("Te ridici?","Dacă abandonezi o provocare începută, se încheie seria.",[["Joc mai departe",resume_after_confirm],["Renunț la serie",result.bind(false)]],"MIZA")

func easy_loss():
	# Permanent discoveries, opponent memories and stats belong to the campaign.
	# Only undo the stakes and the extra intoxication from this attempt.
	if not duel_entry.is_empty():
		data.coins=duel_entry.coins
		data.totals.spent=duel_entry.spent
		data.alcohol=duel_entry.alcohol
		data.night_cap=duel_entry.night_cap
		data.aromas=duel_entry.aromas
		if duel_entry.tarot>=0:data.friendship.tarot=duel_entry.tarot
		duel_entry.clear()
	if seats[0]!=7 and not duel_side:data.losses+=1
	hand.clear()
	foe_hand.clear()
	earned=-1
	me=0
	rival=0
	aftertaste=0.
	reset_tarot()
	commit()

func retry_duel():
	if mode!="dialog" or phase!="defeat":return
	game_view=false
	idle(actor)
	challenge()

func resolve_stats(won):
	if not won and (not data.hard or duel_side or seats[0]==7):
		duel_tax=0
		easy_loss()
		return
	duel_entry.clear()
	if won:
		if duel_side:
			if seats[0] not in data.purse.get("beaten",[]):return
		elif secret_fight:
			if not Route.available(data,ORDER.size(),seats[0]):return
		elif data.lost or data.rest or data.day>=ORDER.size() or seats[0]!=ORDER[data.day]:return
	if won:
		var xp=0
		if in_campaign():
			Bank.next_day(data)
			xp=Bank.bonus_xp(data,seats[0],used_tarot,rolled_duel)
			data.coins+=Bank.collect(data,seats[0],used_tarot,rolled_duel)
		Book.win(data,not duel_side and seats[0]!=7,power(2) if not used_tarot else 0,xp)
	if duel_side or seats[0]==7:
		reset_props()
		if won:
			data.coins+=stake*2
		if won and seats[0]==7:
			data.somes=true
			if 22 not in data.unlocked:data.unlocked.append(22)
			data.drink=22
		data.night_cap=inn_limit()
		duel_tax=0
		hand.clear()
		earned=-1
		me=0
		rival=0
		commit()
		return
	if won:
		reset_props()
		if not secret_fight:
			data.day=mini(data.day+1,ORDER.size())
			data.rest=data.day<ORDER.size()
			if seats[0]==6 and 21 not in data.unlocked:data.unlocked.append(21)
		data.alcohol=mini(me,own_cap-1)
		if secret_fight:
			data.keys.append(CAST_NAMES[seats[0]]+"_invins")
			if seats[0]==4:
				data.keys.append("Martor")
				sound("cheie")
		if pact==Rematch.BORA:data.coins+=24
		data.coins+=power(0)+3*talent(2)
		Bank.next_day(data)
		data.night_cap=inn_limit()
	else:
		reset_props()
		var prior=data
		data=NEW.duplicate(true)
		for k in ["tutorial","ending","memories","totals","ng_plus","found_cards","badges","rivals","friendship","pages","chess","elo","coins","mocan","somes","caiac","ian","soup","curse"]:data[k]=prior[k]
		reset_bathroom()
		if data.mocan:data.unlocked.append(22)
		Bank.restore(data)
		data.hard=prior.hard
		data.level=prior.level
		data.xp=prior.xp
		data.seen=true
		data.losses=prior.losses+1
		for k in ["Arhiva","Dop","UsaDoi"]:door(k,false,true)
		Route.reset(data)
		door("Zavor",false,true)
		sync_prison()
		hand.clear()
		earned=-1
		data.lost=true
		leisure.sync()
		aftertaste=0.
		rolls=0.
		sync_oath()
	duel_tax=0
	me=0
	rival=0
	commit()

func result(won):
	if quick_cup or not game_view:return
	bilan.capture(won)
	table_fx.discard_size=hand.size()
	table_fx.discard_art.clear()
	if not won and motion==0 and lighting.quality>=2:
		for card_id in hand:table_fx.discard_art.append(load(R.art(card_id)))
	table_fx.brush_sound=false
	mode="result"
	player_badge.hide()
	stop_table_music()
	accent(3 if won else 2)
	quiet_table(true)
	phase="score"
	quick_cup=true
	dialog.hide()
	redraw_tray(3)
	if not won:gestures.ending()
	if sparring>=0:
		meter.hide()
		hud.get_node("Benzi").hide()
		if camera_tween:camera_tween.kill()
		camera_tween=look_at_point(at_table(Vector3(.083,1.317,1.136)),at_table(Vector3(0,1.163,-.54)),39.,.58)
		if won:gesture(actor,"ametit")
		else:
			await get_tree().create_timer(1.69).timeout
			if mode!="result" or sparring<0:return
		var message="Tu   %d / %d     ·     %s   %d / %d\nProba s-a încheiat. Salvarea ta rămâne neschimbată."%[me,own_cap,bar.SPARRING_NAMES[bar.SPARRING_ORDER.find(sparring)],rival,cap]
		panel("Ai câștigat!" if won else "Ai pierdut",message,[["Revanșă",rematch_sparring],["Alt adversar   ·   F7",finish_sparring],["Încheie proba",finish_sparring.bind(false)]],"DUEL LIBER")
		return
	var before=data.coins
	var unlock_ian=won and seats[0]==Rematch.BORA and in_campaign() and not Rematch.unlocked(data)
	if mind.adaptive and test_day<0 and not dizzy_test:
		mind.memory.habits.end_hand(false,false,false,false,own_cap)
		mind.memory.finish(data.rivals,won,current_day())
	var trophy=won and seats[0]==7 and not data.somes
	var old_limit=resistance()
	var old_level=data.level
	var old_xp=data.xp
	resolve_stats(won)
	bilan.pay_hands()
	if bilan.pot and in_campaign():commit()
	pact=-1
	bilan.settle(old_level,old_xp)
	var gain=""
	if won and not data.hard and not data.ian and in_campaign() and resistance()>old_limit:
		gain=binds.local("\nRezistență +%d   ·   %d → %d","\nCapacity +%d   ·   %d → %d")%[resistance()-old_limit,old_limit,resistance()]
	refresh_meter()
	duel_line(4 if won else 5,3.6)
	meter.hide()
	hud.get_node("Benzi/Sub").text=""
	hud.get_node("Benzi/Pas").hide()
	hud.get_node("Benzi").show()
	if camera_tween:camera_tween.kill()
	camera_tween=look_at_point(at_table(Vector3(.083,1.317,1.136)),at_table(Vector3(0,1.163,-.54)),39.,.864)
	if duel_side:
		await get_tree().create_timer(1.2).timeout
		hud.get_node("Benzi").hide()
		panel("Revanșă câștigată" if won else "Revanșă pierdută",("Premiu și miză returnată • %d lei"%[data.coins-before] if won else "Ai pierdut miza de %d lei. Seria rămâne intactă."%stake)+gain,[["Înapoi în han",leave]],"REVANȘĂ")
		return
	if not won and not data.hard:
		await get_tree().create_timer(1.75).timeout
		if mode!="result":return
		hud.get_node("Benzi").hide()
		phase="defeat"
		var title=binds.local("Ai pierdut duelul cu ","You lost to ")+short_name()
		panel(title,"Ți-ai păstrat progresul. Poți juca din nou sau te poți întoarce în han.",[["Revanșă",retry_duel],["Înapoi în han",leave]],"UȘOR",table_fx.icon(seats[0]))
		return
	if seats[0]==7:
		if won:gesture(actor,"ametit")
		await get_tree().create_timer(1.75).timeout
		hud.get_node("Benzi").hide()
		if won:spark(at_table(Vector3(0,.87,.185)))
		panel("Stăpânul Someșului" if won else "Mocan a câștigat",(("L-ai bătut pe Mocan. Titlul tău apare acum în jurnal." if trophy else "Someș Votka îți aparține în continuare.")+(" +%d lei"%(data.coins-before))+gain) if won else "Seria ta rămâne intactă. Îl poți provoca din nou în camera 8.",[["Înapoi în cameră",leave]],"REALIZARE DEBLOCATĂ" if trophy else "CAMERA 8   ◆   AMICAL",R.art(22))
		return
	if won:
		gesture(actor,"ko" if not secret_fight else "ametit")
		await get_tree().create_timer(3.21).timeout
		actor.pause()
		hud.get_node("Benzi").hide()
		await look_at_point(at_table(Vector3(.391,1.299,1.197)),at_table(Vector3(.426,1.12,-.54)),42.,.55).finished
		spark(at_table(Vector3(0,.87,.185)))
		var next=""
		match seats[0]:
			3:next="Ai strâns toate cele cinci datorii. Du-i 100 de lei lui Purcar la bar pentru bilet."
			4:next="Purcar îți dă cheia cu ochi. Descuie gratiile de la etaj, în dreptul camerei 1, și vorbește cu Petruț."
			5:next="Petruț îți strecoară un bilet în palmă. „E ultimul autobuz. Hai, că-l prinzi.”"
			6:next="Cipri îți lasă mestervadász. Mâine joci cu Bora."
			_:next=Letter.FOUND[seats[0]]
		if data.rest:next+="\nDatorii recuperate   ·   %d / 5   ·   %d / 100 lei"%[data.day,data.day*20]
		var note=("\nMatei e la televizor cu Purcar. " if data.day==1 else "\n")+binds.text(KEY_J)+" pentru indicii. Dormi la etaj înainte de următorul duel." if data.rest else ""
		if not secret_fight and data.day==2:note="\nRobi doarme cu Lupu în camera 7. Alege alt pat pentru somn."
		if not secret_fight and data.day==3:note="\nNicu e la duș în beci. Dormi înainte de duelul cu Cipri."
		if unlock_ian:
			note+="\n"+("Ian · New Game+ unlocked in New game." if TranslationServer.get_locale().begins_with("en") else "Ai deblocat Ian · New Game+ în meniul Joc nou.")
		var opts=[["Înapoi în han",leave]]
		if L.REWARD.has(seats[0]):
			var prize=L.REWARD[seats[0]]
			note+="\n"+DRINKS[prize]+"   ◆   "+R.TITLES[prize]
		if seats[0]==5:opts.push_front(["Plec cu autobuzul",depart.bind(Route.BANK)])
		panel("Ai câștigat!","Primești %d lei. %s"%[data.coins-before,next]+note+gain,opts,"VICTORIE   ◆   SERIE %d"%data.streak)
	else:
		say("Ai depășit limita. Seria s-a încheiat.",1.32)
		await get_tree().create_timer(2.29).timeout
		if mode!="result":return
		hud.get_node("Benzi").hide()
		phase="lost_score"
		panel(binds.local("Seria s-a încheiat","Streak ended"),binds.local("Reîncepi cu Matei. Îți păstrezi nivelul, XP-ul și banii.","Restart with Matei. You keep your level, XP and money."),[["Continuă",after_defeat]],"IAN" if data.ian else tr("Greu"),table_fx.icon(seats[0]))

func after_defeat():
	if mode!="dialog" or phase!="lost_score":return
	mode="transition"
	dialog.hide()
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
const TUNES=["Cojoc","Scantei","Craii","Hora","Cantec","Zori","Sarbatoare","Miza","Cartofor","Prag","Ulita","Rocada","Vr","Fierar","Pivnita","Hangiu1","Cipri","Brau","PeLoc","Batuta"]
func sync_prison():
	sync_mocan(data.caiac)
	captive.visible=data.caiac and not secret_fight
	TARGETS.Zavor[2]=binds.local("Petruț  ·  Vorbește","Petruț  ·  Talk") if data.caiac else binds.local("Temnița goală","Empty cell")
	captive.position=Vector3(-14.18,-2.162,16.14) if freed() else Vector3(-13.184,4.882,-.83)
	if freed():
		door("Zavor",true,true)
		captive.modulate=Color(1,.83,.68)
	else:captive.modulate=Color(.53,.77,.94)

func free_petrut():
	if not data.caiac or not can_play_endings() or not doors.Zavor or not can_key() or freed():return
	var gifts=[]
	for i in [3,6,4,5,0,1,2]:
		if not data.sins.has(i):
			data.sins.append(i)
			gifts.append(SINS[i])
			if gifts.size()==2:break
	var gift="Ai primit "+", ".join(gifts)+"." if gifts.size()>0 else "Ai deja toate păcatele. Primești 25 de lei."
	if not gifts.size():data.coins+=25
	data.keys.append("Petruț_liber")
	sound("Descantec")
	spark(captive.position)
	sync_prison()
	commit()
	release_text=gift+" Petruț te așteaptă în cramă lângă raftul cu sticle rare."
	end_story(1)

func secret(k):
	var reward_found=Bank.treasure(data,k)
	var first=reward_found>0
	if first:
		data.coins+=reward_found
		sound("Descantec")
		spark(TARGETS[k][0])
		commit()
	var opts=[]
	shop_items(opts,k)
	if Bank.cache_ready(data):opts.append(["Deschid caseta lui vr   ·   100 lei",open_stash])
	opts.append(["Înapoi",leave])
	if k=="Aur":panel("Punga lui Petruț",("Ai găsit 35 de lei. " if first else "")+"O sticlă ascunsă între doage.",opts,"TEZAUR",R.art(17))
	else:panel("Ultimul rând","„Ciorbaru, un felinar, o odaie și un om de adus prin nămeți.” Pe margine, trei file, o pungă și o casetă încuiată."+(" Găsești și 25 de lei." if first else ""),opts,"CAMERA ASCUNSĂ",R.art(19))

func open_stash():
	var money=Bank.claim_cache(data)
	if money<=0:return
	data.coins+=money
	sound("Jetoane")
	commit()
	panel("Caseta lui vr","Cele trei file se potrivesc peste harta din registru. În fundul dublu al pungii găsești încă 100 de lei.",[["Iau banii",leave]],"COMOARĂ   ◆   100 LEI",R.art(29))

const TEMA=["Fier","Stana","Felinar","Coroana","Hangiu","Cheia","Coroana","Cheia"]
var duel_set=[]
var offer_music=false
func short_name():
	return "Cipri" if opponent==CAST_NAMES[6] else opponent.split(" ")[0]
func accent(state,who=-1):
	if skip_sound or not songs or mute:return
	var id=seats[0] if who<0 else who
	$Semne.stream=load("res://Sunete/"+TEMA[id]+"Semne"+str(state)+".ogg")
	$Semne.play()

func stop_table_music():
	offer_music=false
	duel_set.clear()
	$Semne.stop()
	$Ecou.stop()
	mix_left=0.
	$Muzica.stop()
	$Muzica.volume_db=-65.
	orchestra.stop_drums()

func battle_music(index,offer=false):
	if skip_sound:return
	if index!=0:
		# The second wind already has its own motion and percussion build.
		cue("Dop",-12.,.81)
		return
	var slot_id=8 if seats[0]==7 else seats[0]
	# One performance from the first offer through every hand. Rerolls,
	# cancelling the offer and the Accept click must not restart the music.
	if offer or not offer_music:
		stop_table_music()
		orchestra.quiet_floor()
		duel_set=orchestra.encounter(slot_id,sparring>=0)
		if songs and not mute:$Muzica.volume_db=-22.
		score(duel_set[0])
	offer_music=offer
	if not offer:orchestra.confirm_encounter(slot_id,sparring>=0)

func track_ending():
	return not skip_sound and songs and not mute and $Muzica.stream and not $Muzica.stream_paused and mix_left<=0. and (not $Muzica.playing or $Muzica.get_playback_position()>$Muzica.stream.get_length()-CROSSFADE)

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
	orchestra.book_band(song,true)

func dedicate():
	panel("B&G  ·  Luca și Guzu","Pentru cine cântăm, călătorule? O dedicație costă 5 lei. Se aude și la mesele de sus.",[["Pentru Robi",request_song.bind(0),data.coins<5],["Pentru Ciorbaru",request_song.bind(1),data.coins<5],["Pentru Bora",request_song.bind(2),data.coins<5],["Alte dedicații",more_names],["Alte cântece",other_songs],["Mă mai gândesc",leave]],"LĂUTARII    ◆    %d LEI"%data.coins,"res://Tarot/21-bacsisul.png")

func more_names():
	var opts=[]
	for j in 4:
		opts.append(["Pentru "+["Răzvan","vr","Nicu","Petruț"][j],request_song.bind(11+j),data.coins<5])
	opts.append(["Purcar și Cipri",last_names])
	opts.append(["Înapoi",dedicate])
	panel("B&G  ·  Luca și Guzu","O dedicație costă 5 lei. Se aude în tot hanul.",opts,"LĂUTARII    ◆    %d LEI"%data.coins)

func last_names():
	panel("B&G  ·  Luca și Guzu","O dedicație costă 5 lei. Se aude în tot hanul.",[["Pentru Purcar",request_song.bind(15),data.coins<5],["Pentru Cipri",request_song.bind(16),data.coins<5],["Înapoi",more_names]],"LĂUTARII    ◆    %d LEI"%data.coins)

func request_song(i):
	var dedicated=i<3 or (i>=11 and i<=16)
	if dedicated and data.coins<5:return
	if dedicated:spend(5)
	songs=true
	play_room(TUNES[i])
	sound("Jetoane" if dedicated else "carte")
	commit()
	var txt=["Pentru Robi și tot ce latră la stână!","Lui Ciorbaru, că prin nămeți aleargă mai bine ca trenul!","Pentru Bora! Să-i stea cărțile în mână!","Să joace tot hanul!","De la noi, pentru toată sala!","Un vals până răsar zorii.","Sus paharele!","Cine pune miza?","Pentru cartofori!","O cântăm la deschidere.","Asta-i de pe ulița noastră.","Pentru Răzvan! Calul sare, regele plătește.","Pentru vr! Dă-i cu vioara, că se trezește satul!","Pentru Nicu și caii lui de brumă!","Pentru Petruț! S-audă și piatra din pivniță.","Pentru Purcar! Mâine pune și el un rând.","Cipri, neked szól a csárdás!","Prindeți-vă în brâu!","Pe loc, să nu stingem felinarul!","Să tremure butoaiele!"][i]
	await leave()
	say("Taraful   ◆   "+txt,5)
func other_songs():
	panel("Cântecele casei","Pe astea le plătește Purcar.",[["Hora",request_song.bind(3)],["Cântec de nuntă",request_song.bind(4)],["Vals în zori",request_song.bind(5)],["Jocuri de dans",dance_tunes],["Mai multe cântece",other_tunes],["Înapoi",dedicate]],"LĂUTARII")
func dance_tunes():
	panel("Jocuri de dans","Mutăm scaunele. Facem loc de joc.",[["Brâul de la miezul nopții",request_song.bind(17)],["Pe loc, la felinar",request_song.bind(18)],["Bătuta din cramă",request_song.bind(19)],["Înapoi",other_songs]],"LĂUTARII")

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
	var sample_name={"Sah":"Nicu","File":"Robi","Cipri":"Nicu","Mocan":"Petrut"}.get(who,who)
	var pitch_base={"Sah":.82,"File":1.27,"Cipri":.915,"Mocan":.73}.get(who,1.)
	if not voice_takes.has(who):
		var raw=load("res://Sunete/Murmur-"+sample_name+".wav")
		var clips=[raw]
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
						for ch in stride>>1:
							for ix in [stride*i+2*ch,bit.size()-(i+1)*stride+2*ch]:
								bit.encode_s16(ix,roundi(bit.decode_s16(ix)*i/155.))
					tape.append_array(bit)
					tape.resize(tape.size()+roundi(.042*rate)*stride)
				clip.data=tape
				clips.append(clip)
		voice_takes[who]=clips
	var takes=voice_takes[who]
	var num=(last_take.get(who,0)+randi_range(1,maxi(1,takes.size()-1)))%takes.size()
	last_take[who]=num
	$Murmur.stream=takes[num]
	$Murmur.pitch_scale=pitch_base*randf_range(.932,1.063)
	$Murmur.play()


# Short independent players let a shuffle or a voice finish under a new cue.
const ARCANA=["Pahar","Jetoane","cheie","Relicva2","Ciob","Carton","Dop","ceasca","Relicva0","Relicva9","Relicva1","palma","Gheata","Relicva4","Taina","Descantec","Relicva7","Relicva6","Aripi","Relicva8","Relicva3","Relicva10","Gheata","Carton", "Aripi", "palma", "Taina", "Dop", "Jetoane", "Descantec", "cheie"]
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

func legendary_fx(id,path,places,targets):
	if not places:return
	# Non-targeted spells are cast while the camera is still facing the
	# opponent. Follow the first drop down to the actual tray.
	if motion==0:
		if camera_tween:camera_tween.kill()
		camera_tween=look_at_point(at_table(Vector3(0,1.562,.947)),at_table(Vector3(0,.817,.091)),45,.25)
	var effect=preload("res://Han/magie_iv.gd").new()
	effect.name="MagieIV"
	room.add_child(effect)
	effect.start(id,path,tray,fills,places,targets,tray[0].layers,1. if motion==0 else .35,lighting.quality>=2)
	var span=1.28 if motion==0 else .66
	var pulse=effect.create_tween()
	pulse.tween_method(effect.update,0.,effect.DURATION,span)
	if effect.flow:
		for i in effect.order:
			pulse.parallel().tween_callback(cue.bind("Pahar",-22.,.82+.084*i)).set_delay(effect.land[i]*span/effect.DURATION)
	await pulse.finished
	effect.free()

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
# Dialogue IDs differ from table IDs (6 is the band here, 9 is Cipri).
const GREETINGS=[
	["Vezi cuiul ăsta? L-ai nimerit din a doua.","Stai drept, că-mi strâmbi potcoava numai uitându-te.","Lasă ciocanul. Îți țin eu haina."],
	["Lupu îți miroase buzunarul. Ai prune?","Ai grijă, ăla alb e câinele. Perna e sus.","Lupu, du-l la pat. Știi tu unde."],
	["Frumos pas. Îl faci și pe muzică?","Mă vezi dublu? Împarte-mi două mâini.","Hai că te țin eu. Stai, să-mi găsesc și eu picioarele."],
	["Ai prins curaj. Bun.","Ți se învârte masa? E semn că-i rotundă.","Lasă paharul jos. Vreau să ții minte cum te bat."],
	["Ți s-au aprins obrajii. Îți deschid geamul?","Bun, văd că ți-ai făcut curaj să-mi plătești.","Îți pun apă. Pe asta n-o trec pe caiet."],
	["Scârțâie treapta a treia. Ai auzit-o?","Calcă pe lângă ea. Așa ajung și eu jos.","Nu te sprijini de ușă. O țin de partea asta."],
	["Ia zi, ce-ți cântăm?","Am încetinit hora. Tu tot înaintea noastră ești.","Ușor, omule, că-mi calci contrabasul!"],
	["Calul merge în L. Ai repetat pe hol?","Un singur rege, da? Celălalt e de la gin.","Azi te las cu două dame. Oricum le vezi."],
	["bro, ai citit aceeași pagină de două ori.","nu mișc eu literele, jur.","îți pun semn la pagină. mai vorbim mâine."],
	["Jó kedved van, látom.","Belőlem is kettőt látsz?","Ülj le, barátom. Hozok egy pohár vizet."],
	["Ți-a prins bine plimbarea până la pod, văd.","Te legeni de parcă ai sta pe scândura aia ruptă.","Așază-te. De data asta te scot eu din Someș."]]
var last_greeting={}
func arrival_line(id:int)->String:
	var level=alcohol_level()
	var tier_index=int(level>=.22)+int(level>=.51)+int(level>=.78)
	if tier_index==last_greeting.get(id,0):return ""
	last_greeting[id]=tier_index
	return GREETINGS[id][tier_index-1] if tier_index>0 else ""

func greet(id):
	var line=arrival_line(id)
	if not line.is_empty():turns.push_front([id,line])
	# Dialogue IDs 6, 7 and 8 are the band, chess and the illustrated book.
	var rival_id={9:6,10:7}.get(id,id if id<=5 else -1)
	var memory=data.rivals.get(str(rival_id),{})
	if memory.is_empty():return
	var tag="duel_"+str(rival_id)
	if last_greeting.get(tag,0)==memory.games:return
	last_greeting[tag]=memory.games
	var en=TranslationServer.get_locale().begins_with("en")
	turns.push_front([id,preload("res://Han/AI/memorie.gd").recall(memory,en)])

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
	greet(9)
	tale=-1
	verse=-1
	paused_chat=false
	chatting=true
	chat_next()

func meet(k):
	if k in ["Zavor","Martor"]:
		# The peephole opens on the empty cell or on the prisoner’s menu.
		visit(k)
		return
	if k=="Liber" and not data.caiac:
		empty_cell()
		return
	if k in leisure.furniture:
		leisure.act(k)
		return
	if k in gestures.props.ITEMS:
		gestures.props.interact(k)
		return
	if k=="Mita":
		breeze.cat.pet()
		return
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
				["Ai găsit manuscrisul.","Rezolvă toate cele trei probe și îți dau sticla mea de sake."],
				["iar tu? hai că ți-am păstrat locul.","am desenat o livadă aici și acuma se aud păsări din carte. legit."],
				["să nu-mi zici că te-a trimis răzvan.","a stat o oră la firul ăla și tot în colț a rămas."],
				["bro, știi de ce n-are hanul primăvară?","am îndoit colțul paginii și de atunci ninge. mă ajuți sau ce facem?"]]
		var ix=(last_intro.get(k,randi_range(0,3))+randi_range(1,3))%4
		if is_book and not last_intro.has(k):ix=0
		last_intro[k]=ix
		speaker=8 if is_book else 7
		turns=[[speaker,lines[ix][0]],[speaker,lines[ix][1]]]
		greet(speaker)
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
func topics(id,reshuffle=false):
	chat_stop()
	speaker=id
	var available_topics=topic_pool(id)
	available_topics.shuffle()
	if reshuffle:
		var last=offered.duplicate()
		available_topics.sort_custom(func(a,b):return int(a in last)<int(b in last))
	var clue=thread_ready(id)
	offered=available_topics.slice(0,2 if clue else 3)
	var opts=[]
	if clue:opts.append([Letter.EVENTS[id][0],witness.bind(id)])
	for n in offered:
		opts.append([Tales.STORIES[n][0][1],chat_start.bind(id,n)])
	if available_topics.size()>3:opts.append(["Altă întrebare…",topics.bind(id,true)])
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
	var unread=range(Tales.STORIES.size()).filter(func(n):return n not in done)
	if unread.size()>3:unread.erase(data.previous_topic)
	return unread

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
	if opening:
		turns=turns.slice(1,4)
		greet(id)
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
			var portrait=6 if id==9 else id
			face=cast_art[portrait].get_frame_texture("asteptare",0)
			var ch=get_actor(portrait)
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
	var who=["Taraf","Sah","File","Cipri","Mocan"][id-6] if id>=6 else CAST_IDS[id]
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
 ["Ai auzit al treilea pas?|Tot cu ochii în spate?","M-ai prins de data asta.|Nici pe pod n-ai fost așa iute.","Palma mea. Auzi apa?|Ți-am văzut mâna de pe celălalt mal.","Crește Someșul.|Încă o mână și rupem podul.","E al tău titlul.|Tot tu ai ajuns primul.","Mai fă o tură prin pădure.|Tot eu am ajuns primul."],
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
	voice(10 if id==7 else (9 if id==6 else id))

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

# Each bottle fills exactly one meter. Index order matches DRINKS and the three shader vectors.
const GLASS_STYLE=[0,3,1,11,5,9,8,3,4,7,5,1,1,2,2,6,4,11,5,10,7,5,0,7, 3, 5, 4, 8, 2, 1, 6]
const EFFECTS=["Unde în pahar","Gheață spartă","Vârtejul lui Bora","Vedere dublă","Tunel de fum","Aur topit","Oglinzi de absint","Podeaua fuge","Aurora lui Bora","Ecou de neon","Rouă pe lentilă","Miraj de jar"]
var fx_show=false
var fx_from_title=false
var fx_return=""
var test_style=0
var test_mix=PackedFloat32Array([1.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.])
var lens_gain=2.
var sample_id=-1
var saved_rolls=0.
var mixer
var mix_a=Vector4.ZERO
var mix_b=Vector4.ZERO
var mix_c=Vector4.ZERO

func restore_mix(legacy=false):
	if not data.aromas is Array:data.aromas=[]
	# Preserve the original eight doses when upgrading older saves.
	data.aromas.resize(EFFECTS.size())
	for i in EFFECTS.size():
		var v=data.aromas[i]
		var dose=clampf(float(v),0.,100.) if (v is float or v is int) and is_finite(float(v)) else 0.
		# Old saves used uncapped dose units. Preserve the old visible weight once.
		if legacy and dose>0:dose=roundf(100.*(1.-.78*exp(-dose*.063)))
		data.aromas[i]=dose
	if data.lost or (data.alcohol==0 and data.shot_heat==0):
		data.aromas.fill(0.)
	elif data.aromas.max()==0.:
		if data.alcohol:remember_glass(data.drink,data.alcohol)
		for j in ceili(data.shot_heat/15.):add_shot(j+1)

func glass_gain(id,points):
	var strength=potency(id)
	return (40.+2.*strength)*clampf(float(points)/strength,0.,1.)

func remember_glass(id,points=10.):
	if id<0 or id>=GLASS_STYLE.size() or points<=0:return
	var k=GLASS_STYLE[id]
	data.aromas[k]=minf(100.,data.aromas[k]+glass_gain(id,points))

func add_shot(n):
	remember_glass(0,7)
	remember_glass(6,7)
	if n==3:remember_glass(15,7)

func dilute(before,now):
	if now>=before:return
	# Water also works with only Ian's shots left. Keep quest progression intact.
	var total=before+data.shot_heat
	data.shot_heat=maxi(0,data.shot_heat+mini(0,now))
	var fraction=clampf(float(maxi(0,now)+data.shot_heat)/maxf(1.,total),0.,1.)
	for k in EFFECTS.size():data.aromas[k]*=fraction
	aftertaste*=fraction

func mix_lenses():
	# Skip packing a dozen weights when the drink mix is unchanged. The quick
	# sample and effects editor have live sliders, so always rebuild those.
	var preview=fx_show or (game_view and quick_cup and sample_id>=0)
	var chess_fog=mode=="sah" and not fx_show and upper.chess.fog()>0
	if not preview and last_chess_fog==chess_fog and last_mix==data.aromas:return
	if preview:last_mix.clear()
	else:last_mix=data.aromas.duplicate()
	last_chess_fog=chess_fog
	var a=Vector4.ZERO
	var b=Vector4.ZERO
	var c=Vector4.ZERO
	for i in EFFECTS.size():
		var dose=data.aromas[i]
		if game_view and quick_cup and sample_id>=0 and GLASS_STYLE[sample_id]==i:
			dose=minf(100.,dose+glass_gain(sample_id,me))
		var w=test_mix[i] if fx_show else dose*.01
		if i<4:a[i]=w
		elif i<8:b[i-4]=w
		else:c[i-8]=w
	if chess_fog:
		a.w=maxf(a.w,.8)
		a.z=maxf(a.z,.47)
	if a!=mix_a or b!=mix_b or c!=mix_c:
		mix_c=c
		film.set_shader_parameter("mix_c",c)
		mix_a=a
		mix_b=b
		film.set_shader_parameter("mix_a",a)
		film.set_shader_parameter("mix_b",b)

var last_chess_fog=false
var last_mix=[]

func test_fx(from_title):
	if fx_show:return
	if from_title:velvet.page_fx.flip()
	elif not dizzy_test:
		for k in EFFECTS.size():test_mix[k]=data.aromas[k]*.01
		test_style=data.aromas.find(data.aromas.max())
	fx_show=true
	fx_from_title=from_title
	fx_return=mode
	saved_rolls=rolls
	if from_title:
		menu.hide()
		game_confirm=true
	dialog.hide()
	player_badge.hide()
	hud.get_node("Centru").hide()
	meter.hide()
	prompt.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if not mixer:
		mixer=preload("res://Han/amestec.gd").new()
		hud.add_child(mixer)
		mixer.setup(self)
	mode="mix"
	fx_page()

func preview_key(key):
	match key:
		KEY_TAB,KEY_SPACE:fx_toggle()
		KEY_C:
			test_style=0
			test_mix.fill(1.)
			fx_page()
		KEY_R:
			test_mix.fill(0.)
			fx_page()
		KEY_ENTER,KEY_KP_ENTER:try_mix()
		KEY_LEFT,KEY_A:fx_page(-1)
		KEY_RIGHT,KEY_D:fx_page(1)
		KEY_UP,KEY_W:fx_strength(1)
		KEY_DOWN,KEY_S:fx_strength(-1)

func fx_strength(way):
	test_mix[test_style]=clampf(test_mix[test_style]+.05*way,0.,1.)
	fx_page()

func fx_toggle():
	mode="mix" if mode=="preview" else "preview"
	fx_page()

func fx_page(direction=0):
	test_style=posmod(test_style+direction,EFFECTS.size())
	mixer.visible=mode=="mix"
	mixer.refresh()
	var brief=hud.get_node("Proba")
	brief.visible=mode=="preview"
	brief.text="%s   ·   %d%%     |     A / D  efect     W / S  intensitate     Tab  meniu     Esc  ieși"%[EFFECTS[test_style],roundi(test_mix[test_style]*100)]

func close_mixer():
	fx_show=false
	rolls=saved_rolls
	mixer.hide()
	hud.get_node("Proba").hide()
	mode=fx_return

func test_peak():
	var peak=0.
	for w in test_mix:peak=maxf(peak,w)
	return peak

func try_mix():
	close_mixer()
	if fx_from_title:mode="menu"
	else:mode="walk"
	dizzy_mode()

func exit_fx():
	close_mixer()
	if fx_from_title:title_screen()
	elif fx_return=="walk":travel_to(player.position,yaw,pitch)
	else:
		meter.show()
		journey()

func trace(id):
	var title=["Ițele grajdului","Artesia"][id]
	var msg=["O cută din funie ascunde un bilețel scris de Mara. „Cine-a văzut lumina în baia camerei 1 să caute în spatele ochiului. Nu pe geam, Matei.”","Un fir de apă rece. Pe mâner e încrustat numele Marei. Pe dosul plăcuței se vede un soare, la fel ca pe butoiul din stânga lăutarilor."][id]
	sound("Relicva11" if id else "Taina")
	var note_options=[["Mai caut",leave]]
	if id==1:note_options.push_front(["Beau Artesia   ·   −8",details.consume.bind("Apa")])
	panel(title,msg,note_options,"ÎNSEMNĂRILE MAREI","res://Han/Cheie.png")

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
const FILMS=["Ultima comandă","Omul din cameră","Noul proprietar","Hanul nu te lasă","Colecționarul","Soarele de sub han","Ultimul foc","A cincea mână · Adresa","A cincea mână · Plicul","Livada din carte","N-a venit nimeni","N-ai fost singur"]
func gallery_page(page=-1):
	if page!=-1:
		if game_confirm:velvet.page_fx.flip(page==0)
		projector_page=page
	reel=[]
	var options=[]
	if projector_page==0:
		for id in [Route.HOME,Route.BANK]:
			var locked=id not in data.ending
			var label="Finalul %d   ·   "%(id-Route.HOME+1)
			options.append([label+("Nedescoperit" if locked else FILMS[id]),gallery_play.bind([id]),locked])
		options.append(["Arhivă   ·   Poveștile hanului",gallery_page.bind(4)])
	elif projector_page==4:
		options=[["Scene de la han",gallery_page.bind(1)],["Sticle și incendii",gallery_page.bind(2)],["Cele două alegeri ale Marei",gallery_page.bind(3)],["Livada din carte",gallery_play.bind([9])],["Înapoi la finaluri",gallery_page.bind(0)]]
	else:
		var list=[[0,1,2,3],[4,5,6],[7,8]][projector_page-1]
		for i in list:options.append([FILMS[i],gallery_play.bind([i])])
		options.append(["Înapoi la listă",gallery_page.bind(4)])
	options.append(["Ieși    ·    Esc",gallery_close])
	panel("Finaluri   ·   %d / 2"%data.ending.size() if projector_page==0 else "Arhivă","Poți revedea finalurile descoperite în această salvare. Proiecțiile din arhivă sunt povești separate.",options,"F8    ◆    CAMERA DE PROIECȚIE","res://Han/Cheie.png")
	player_badge.hide()
func gallery_play(list):
	if list.is_empty() or (list[0] in [Route.HOME,Route.BANK] and list[0] not in data.ending):return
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

# These two purchases follow the same save and difficulty rules as gallery upgrades.
const CLARITY_ITEMS={"Floarea":"Floarea-soarelui","Vaza":"Vaza cu trandafiri"}
const CLARITY_PRICE=18

func sync_capacity():
	# Keep a larger temporary limit earned during the last duel until bedtime.
	data.night_cap=maxi(data.night_cap,resistance())

func clarity_bonus()->int:
	var percent=0
	for key in CLARITY_ITEMS:
		if data.paintings.get(key,false):percent+=10
	return percent

func clarity_factor()->float:
	return 1.-.01*clarity_bonus()

func clarity_page(k):
	person=k
	var bought=data.paintings.get(k,false)
	var other="Vaza" if k=="Floarea" else "Floarea"
	var bonus=clarity_bonus()
	var text="Vezi mai clar și mergi mai drept. Limita de băut rămâne aceeași.\n"
	text+="Reducere totală   %d%%"%bonus if bought else "Reducere totală   %d%% → %d%%"%[bonus,bonus+10]
	if not data.paintings.get(other,false):
		text+="\n"+("Mai găsești 10% la vaza din camera 6." if k=="Floarea" else "Mai găsești 10% la tabloul din cramă.")
	else:text+="\nLimita crește la tablourile din camerele 1 și 5."
	var title="Limpezime    ·    −10%%    ·    %d lei"%CLARITY_PRICE if not bought else "Cumpărat    ·    −10%"
	var where="CRAMĂ" if k=="Floarea" else "CAMERA 6"
	if not bought:text+="\n"+xp_progress(Book.XP_UPGRADE)
	var image="res://Decor/Hanul-lui-Purcar_436524.jpg" if k=="Floarea" else R.art(19)
	panel(CLARITY_ITEMS[k],text,[[title,buy_clarity.bind(k),bought or data.coins<CLARITY_PRICE],["Înapoi",leave]],where+"   ◆   %d LEI"%data.coins,image)

func buy_clarity(k):
	if mode!="dialog" or k!=person or k not in CLARITY_ITEMS:return
	if data.paintings.get(k,false) or data.coins<CLARITY_PRICE:return
	data.paintings[k]=true
	pay_upgrade(CLARITY_PRICE)
	clarity_page(k)

const TALENTS=["Rezistență","Reflexe","Premiu","Tocmeală"]
const GALLERY_INFO=["Limita de la bar și din dueluri crește cu 3 la fiecare rang. Nu există rang maxim.","Încă 35 ms să prinzi perechea înaintea adversarului.","Primești încă 3 lei la fiecare victorie.","Cu 1 leu mai puțin pentru fiecare schimbare de ofertă."]
const PORTRAIT_SIN=[0,1,2,6,3,5,4,0]
const WALL_NAMES=["Lanul","Negustorul","Călărețul","Secerișul","Călătoria","Florile","Portul","Ultima scrisoare"]

func talent(i):
	return int(data.paintings.get(i,0))+int(data.paintings.get(i+4,0))

func view_art(k):
	person="Tablou"+str(k+1)
	var sin_id=PORTRAIT_SIN[k]
	var skill_id=k%4
	var lvl=int(data.paintings.get(k,0))
	var cost=Book.art_price(skill_id,lvl)
	var locked=cost==0
	var desc=GALLERY_INFO[skill_id]+"\nRezistență acum  %d   ·   Rang  %d"%[resistance(),lvl]
	if skill_id!=0:desc+=" / 3"
	if skill_id==1 and data.hard:
		desc+="\n"+binds.local("Reflexe cumulate cu randament descrescător. Bonus real acum  %d ms","Reflexes have diminishing returns. Current total bonus  %d ms")%roundi(1000.*Pace.help(pace_mode(),bonus_seconds()))
	if not locked:desc+="\n"+xp_progress(Book.XP_UPGRADE)
	var opts=[["La limită" if locked else TALENTS[skill_id]+"    +    "+str(cost)+" lei",learn_art.bind(k),locked or data.coins<cost],["Păcat    ·    "+SINS[sin_id],sin_page.bind(sin_id)],["Las tabloul",leave]]
	panel(WALL_NAMES[k],desc,opts,"CAMERA %d   ◆   %d LEI"%[k+1,data.coins],"res://Tarot/"+ART[sin_id]+".png")

func learn_art(k):
	var lvl=int(data.paintings.get(k,0))
	var cost=Book.art_price(k%4,lvl)
	if cost<=0 or data.coins<cost:return
	data.paintings[k]=lvl+1
	if k%4==0:sync_capacity()
	pay_upgrade(cost)
	view_art(k)

func base_resistance():
	# Streak wins already gave one level each. Mocan gives a win but no level.
	# Derive the bonus from the campaign record so old saves get it just once.
	var growth=2*(data.level-1)
	if not data.hard and not data.ian:
		var extra_levels=maxi(data.bonus_levels,data.level-1-mini(data.wins,data.streak))
		growth=3*data.wins+2*extra_levels
	return 80+growth+power(9)+3*talent(0)+(15 if 0 in data.pages else 0)

const Glass=preload("res://Han/pahar.gd")
func drink_sin(tag='',resume=Callable(),clear=false,kind=""):
	theatre.hide()
	var cup=Glass.new(kind) if kind else tray[0].duplicate()
	if kind:cup.animate_liquid(lighting.quality>=2 and motion==0)
	mode="ritual"
	prompt.hide()
	hud.get_node("Centru").hide()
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
	if kind:
		glow.position=Vector3(-.12,.18,.09)
		glow.light_color=Color("ffe3ac")
		glow.light_energy=.45
		cup.position=Vector3(.1,-.38,-.46)
	var tw=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var ready_pos=Vector3(.004,-.026,-.283)
	var sip=Vector3(.001,-.07,-.15)
	if kind=="beer":
		ready_pos=Vector3(-.023,-.113,-.37)
		sip=Vector3(-.017,-.119,-.237)
	elif kind=="shot":
		ready_pos=Vector3(.004,-.055,-.207)
		sip=Vector3(.003,-.059,-.145)
	if kind:
		# Keep the entire prop inside the letterbox across the supported FOV range.
		ready_pos.z*=tan(deg_to_rad(67.*.5))/tan(deg_to_rad(cam.fov*.5))
	tw.tween_property(cup,"position",ready_pos,.59)
	tw.tween_interval(.36)
	tw.tween_callback(sound.bind("LaMasa"))
	tw.tween_property(cup,"rotation:x",.99,.53)
	tw.parallel().tween_property(cup,"position",sip,.53)
	if kind:tw.parallel().tween_method(cup.fill,1.,0.,.42).set_delay(.11)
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
	# Both bathroom windows are real parts of the inn in main.tscn.
	for id in ["FereastraUnu","Vitraliu"]:
		var old=decor.get_node_or_null(id)
		if old:old.free()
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
	if not data.vow:return binds.hints(tr("Intră în orice cameră de sus și întoarce-te spre ușă. Apasă E dinăuntru și alege să te încui cu cheia."))
	if data.vow==1:return binds.hints(tr("Intră în baia camerei 1 și apasă E la geamul din stânga."))
	return binds.hints(tr("Intră în baia camerei %d și apasă E pe geam."%data.vow))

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
	data.shot_heat+=15
	add_shot(data.shots)
	if in_campaign():data.totals.shots+=1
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
	await drink_sin("Țuică cu picătura lui Bora    ◆    %d / 3"%data.shots,daily_offer,false,"shot")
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
	if n==1 and "secret_Carte" not in data.keys:cost+=" Aici e ascuns registrul lui Purcar."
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
	if in_campaign():History.water(data.totals,History.CARAFE_ML)
	pay(3)
	gesture(host,"servire")
	await drink_sin("Artesia    ◆    Apa îți limpezește privirea",clear_head,true)

func sober_up():
	data.shots=0
	data.shot_heat=0
	data.alcohol=0
	data.aromas.fill(0.)
	aftertaste=0.
	me=0
	sample_id=-1

func clear_head():
	last_greeting.clear()
	sober_up()
	commit()
	panel("Purcar","Acum mă vezi o singură dată? Atunci e bine. Sticla lui Ian te așteaptă la masă.",[["Văd sticla",catalogue.bind(20)],["Mersi, Purcar.",leave]],"HANGIUL")

func at_window(k):
	if data.lost:
		say("Întâi spală-te la oglindă. Apoi cere oferta zilei la bar.",4.)
		return
	if 20 in data.unlocked and in_campaign():
		panel("Someș Kayak Racing",binds.local("Mașina a plecat. De aici se vede poteca spre ponton.","The car is gone. You can see the path down to the dock."),[[binds.local("Cobor la ponton","Go to the dock"),river_return],["Las geamul",leave]],"SOMEȘ")
	elif 20 in data.unlocked or not locked_inside() or k!="Salt"+str(data.vow):
		panel("Interzis sărit geamul beat",ian_hint(),[["Las geamul",leave]],"DRUMUL LUI IAN")
	else:
		person=k
		panel("Drumul spre casă",binds.hints("Ține W ca să fugi și orientează-te cu mouse-ul. Taie curbele cu A și D. Ține C ca să vezi mașina. Ajungi acasă când vezi numărul 21."),[["Sar pe geam",run_start],["Rămân aici",leave]],"CAMERA %d E ZĂLOG    ◆    ESC  IEȘI"%data.vow)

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
var sparring=-1
var change_sparring=false

func return_to_tests():
	if mode=="dialog":
		if camera_tween:camera_tween.kill()
		if secret_fight:
			stop_table_music()
			set_arena(false)
		chat_stop()
		table_fx.dismiss()
		quiet_table()
		hide_bottle()
		reset_host()
		travel_to(player.position,yaw,pitch)
	if mode=="menu" and velvet.screen!="main":velvet.page("main")
	bar.test_menu()

func preview_duel(id:int,home:bool):
	if id not in bar.SPARRING_ORDER:return
	if test_day<0 and not dizzy_test:practice_snapshot(home)
	sparring=id
	change_sparring=false
	test_day=ORDER.find(id) if id in ORDER else ORDER.size()-1
	dizzy_test=false
	game_confirm=false
	motion=old_motion
	# Keep the selected difficulty and equipment, but play on a disposable copy.
	data=old_practice.duplicate(true)
	data.day=test_day
	data.rest=false
	data.lost=false
	data.vow=0
	sober_up()
	data.seen=true
	if id==7:
		data.mocan=true
		if 22 not in data.unlocked:data.unlocked.append(22)
	money_before=data.coins
	rolls=0.
	twist=0.
	rival=0
	table_fx.dismiss()
	chat_stop()
	night(false)
	if secret_fight:set_arena(false)
	seat_guests(test_day)
	if id not in ORDER:set_arena(true,id)
	travel_to(at_table(Vector3(0,0,1.69)),0.,-.215)
	cam.fov=52.
	cam.position=at_table(Vector3(.36,1.32,1.16))
	cam.look_at(at_table(Vector3(.29,1.08,-.32)))
	challenge()

func rematch_sparring():
	preview_duel(sparring,practice_home)

func finish_sparring(choose_again=true):
	change_sparring=false
	if sparring<0 and not testing_endings():return
	sparring=-1
	if camera_tween:camera_tween.kill()
	table_fx.dismiss()
	quiet_table()
	quick_cup=false
	game_view=false
	cinematic=false
	split_time=-1.
	quote_time=0.
	hud.get_node("Replica").hide()
	cards.hide()
	picks.hide()
	dialog.hide()
	stop_table_music()
	if secret_fight:set_arena(false)
	reset_host()
	if testing_endings():
		travel_to(player.position,yaw,pitch)
		bar.test_menu()
		return
	leave_test()
	if choose_again:bar.test_menu()

var test_day=-1
var dizzy_test=false
var practice_home=false
var old_practice={}
var old_saving=false
var old_motion=0
var old_intro=[]
var previous_greetings={}
func drink_pressure():
	return alcohol_level()*[sqrt(2.),.44,0.][motion]

func alcohol_level(transient:=0.)->float:
	if dizzy_test:return data.aromas.max()*.01
	if data.lost:return 0.
	var at_duel=game_view and not quick_cup
	var limit=maxf(1.,own_cap if at_duel else data.night_cap)
	var points=me if at_duel else data.alcohol
	# A shot keeps its original strength at 80 capacity. All drinks share the limit.
	# Apply protection after saturation, including the first rush from a fresh drink.
	var total=(points+data.shot_heat*(80.*.0176))/limit
	return clampf(total+transient,0.,1.)*clarity_factor()

func practice_snapshot(home):
	practice_home=home
	previous_greetings=last_greeting.duplicate()
	old_practice=data.duplicate(true)
	old_saving=save_enabled
	old_motion=motion
	old_intro=[player.position,yaw,pitch,rolls,aftertaste,doors.duplicate(),held_item,money_before]
	save_enabled=false

func preview_day(index,home):
	if index<0 or index>=ORDER.size():return
	prepare_test_day(index,home)
	start(true)

func prepare_test_day(index,home):
	if test_day<0 and not dizzy_test:practice_snapshot(home)
	test_day=index
	dizzy_test=false
	motion=old_motion
	chat_stop()
	reset_props()
	quiet_table()
	var run=NEW.duplicate(true)
	run.hard=old_practice.hard
	run.ian=old_practice.ian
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
	twist=0.
	aftertaste=0.
	me=0
	rival=0
	sync_prison()
	restore_doors()
	game_confirm=false
	for k in ["Zavor","Arhiva","Dop","Baie"]:door(k,false,true)

enum EndingPoint { TICKET, HOST, LOCK, PRISONER, HOME_FILM, BANK_FILM }

func preview_ending(point:int,home:bool):
	if point not in EndingPoint.values():return
	prepare_test_day(ORDER.size(),home)
	data.coins=Route.FARE
	money_before=data.coins
	if point in [EndingPoint.HOST,EndingPoint.LOCK,EndingPoint.PRISONER,EndingPoint.BANK_FILM]:
		data.chess=[0]
		data.mocan=true
		data.somes=true
		data.unlocked.append(22)
	if point in [EndingPoint.LOCK,EndingPoint.PRISONER,EndingPoint.BANK_FILM]:
		data.caiac=true
		data.keys.append_array(["Purcar_invins","Martor"])
	if point in [EndingPoint.PRISONER,EndingPoint.BANK_FILM]:
		data.keys.append_array(["opened_Zavor","Petruț_liber"])
	sync_prison()
	finish_intro()
	match point:
		EndingPoint.TICKET,EndingPoint.HOST:
			travel_to(Vector3(.81,0,-.96),.01,-.07)
			visit("Ancuta")
			host_debt()
		EndingPoint.LOCK:
			travel_to(Vector3(-11.12,3.6,-.83),PI/2,-.04)
			visit("Zavor")
		EndingPoint.PRISONER:
			travel_to(Vector3(-14.18,-3.2,14.61),PI,-.11)
			visit("Liber")
		EndingPoint.HOME_FILM:
			data.bilet=true
			depart(Route.HOME)
		EndingPoint.BANK_FILM:
			data.keys.append("Petruț_invins")
			depart(Route.BANK)

func quick_dizzy():
	test_mix.fill(1.)
	dizzy_mode()

func dizzy_mode():
	if dizzy_test:
		leave_test()
		return
	if mode not in ["menu","walk"] or gallery or fx_show:return
	if test_day<0:practice_snapshot(mode=="menu")
	test_day=-1
	dizzy_test=true
	data=NEW.duplicate(true)
	for k in EFFECTS.size():data.aromas[k]=clampf(100.*test_mix[k],0.,100.)
	aftertaste=0.
	data.seen=true
	data.alcohol=roundi(test_peak()*79)
	data.night_cap=80
	rolls=2.*test_peak()
	sync_prison()
	seat_guests(0)
	travel_to(Vector3(0,0,2.52),0,-.106)

func leave_test():
	test_day=-1
	dizzy_test=false
	held_item=old_intro[6]
	money_before=old_intro[7]
	fire_bucket.visible=held_item!="Jar" and old_practice.day==0
	ember_flask.visible=held_item!="Spirt" and old_practice.day==0
	data=old_practice
	leisure.sync()
	last_greeting=previous_greetings
	save_enabled=old_saving
	motion=old_motion
	rolls=old_intro[3]
	aftertaste=old_intro[4]
	for k in old_intro[5]:
		if doors[k]!=old_intro[5][k]:door(k,old_intro[5][k],true)
	sync_oath()
	sync_prison()
	seat_guests(current_day())
	if practice_home:title_screen()
	else:travel_to(old_intro[0],old_intro[1],old_intro[2])

func current_day():
	return maxi(0,data.day-int(data.rest))

func bed_ready():
	return data.rest or (data.day>=ORDER.size() and not data.lost)

func needs_bathroom():
	return in_campaign() and not data.lost and History.volume(data.totals)-data.relief_ml>=750

func reset_bathroom():
	data.relief_ml=History.volume(data.totals)
	bathroom_notice=false

func take_break(nap):
	if nap:
		if not bed_ready() or data.rest or not person.begins_with("Pat"):return
	elif mode!="walk" or not needs_bathroom():return
	mode="transition"
	dialog.hide()
	prompt.hide()
	hud.get_node("Centru").hide()
	fade.modulate.a=0.
	fade.show()
	await create_tween().tween_property(fade,"modulate:a",1.,.4).finished
	if nap:
		# Keep the quest's shot count and the relative strengths of mixed drinks.
		data.alcohol=floori(data.alcohol*.5)
		data.shot_heat=floori(data.shot_heat*.5)
		var factor=.5 if data.alcohol+data.shot_heat>0 else 0.
		for i in EFFECTS.size():data.aromas[i]*=factor
		aftertaste=0.
		me=data.alcohol
		sound("Taina",-8)
	else:
		reset_bathroom()
	commit()
	await get_tree().create_timer(.92 if nap else .4).timeout
	await create_tween().tween_property(fade,"modulate:a",0.,.51).finished
	fade.hide()
	travel_to(player.position,yaw,pitch)
	say(binds.local("Am ațipit puțin. Parcă nu se mai învârte camera.","A quick nap. The room has stopped spinning.") if nap else binds.local("Așa mai merge!","Much better!"),3.)

func rest_prompt():
	panel(opponent,binds.hints(tr("Ai jucat destul. Sus, în orice cameră deschisă, uită-te la pat și apasă E. După somn te așteaptă "+CAST_NAMES[ORDER[data.day]]+".")),[["Merg la patul din camera 1",go_to_bed],["Mai stau în han",leave]],"LA MASĂ   ◆   NOAPTEA %d"%data.day)

func go_to_bed():
	if not bed_ready():return
	if locked_inside():
		say("Descuie ușa sau dormi în camera în care ești.",3.)
		return
	if not doors.Usa1:door("Usa1",true,true)
	travel_to(Vector3(-10.63,3.6,-9.41),-.79,-.56)
	focus_world()
	say(binds.hints(tr("Privește patul și apasă E ca să închei ziua.")) if data.rest else binds.local("Apasă %s ca să ațipești.","Press %s to take a nap.")%binds.text(KEY_E),3.)

func bed_menu(n):
	if not bed_ready():return
	if not data.rest:
		panel(binds.local("Camera ","Room ")+n,binds.local("Un pui de somn reduce la jumătate alcoolemia și efectele băuturilor. Rămâi în aceeași zi.","A short nap halves your alcohol and drink effects. The day stays the same."),[[binds.local("Ațipesc puțin","Take a nap"),take_break.bind(true)],[binds.local("Mă ridic","Get up"),leave]],binds.local("DUPĂ BORA","AFTER BORA"))
		return
	panel("Camera "+n,"Coboară obloanele. Dimineață începi de la zero, cu "+CAST_NAMES[ORDER[data.day]]+". Păstrezi sticlele deblocate.",[["Dorm până dimineață",sleep_now],["Mai am ceva de făcut",leave]],"ZIUA %d    ◆    ALCOOLEMIE %d / %d"%[data.day,data.alcohol,data.night_cap])

func sleep_now():
	if not data.rest or not person.begins_with("Pat"):return
	mode="transition"
	dialog.hide()
	fade.show()
	fade.modulate.a=0.
	hud.get_node("Centru").hide()
	await create_tween().tween_property(fade,"modulate:a",1.,.51).finished
	var original=int(person.substr(3))
	var morning_room=leisure.morning(original)
	reset_bathroom()
	data.rest=false
	data.curse=false
	last_greeting.clear()
	sober_up()
	data.night_cap=resistance()
	rolls=0.
	seat_guests(data.day)
	if morning_room!=original or breeze.cat.social.trust()>=40:leisure.bed_view(morning_room)
	commit()
	sound("Taina",-7)
	await get_tree().create_timer(.39).timeout
	await create_tween().tween_property(fade,"modulate:a",0.,.61).finished
	fade.hide()
	travel_to(player.position,yaw,pitch)
	if morning_room!=original:
		say(breeze.cat.social.local("Ce s-o întâmplat? Am adormit în %d și m-am trezit în %d…","What happened? I fell asleep in %d and woke up in %d…")%[original,morning_room],5.)
	else:say("ZIUA %d   ◆   %s te așteaptă la masă."%[data.day+1,opponent],5.)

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
	panel("Soarele de aramă" if boiler else "Ultimul foc","Pe zid apare umbra unui han care arde. Dacă treci mai departe, vezi o scenă secretă.",[["Arunc jarul în cazan" if boiler else "Arunc sticla în foc",end_story.bind(5 if boiler else 6)],["Mă răzgândesc",leave]],"TAINA PRIMEI SERI","res://Han/Cheie.png")

func reset_props():
	held_item=""
	fire_bucket.show()
	ember_flask.show()
