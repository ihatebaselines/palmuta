extends Control

# The menu and the in-game controls use the same materials, and the original
# buttons keep their signals, shortcuts and disabled states.
const PAPER=preload("res://Han/hartie.gd")
const EMPTY_PAGE=preload("res://Han/Foaie.png")
const INK=Color("14264c")
const WINE=Color("90201a")
const ROSE=Color("ec7e3f")
const IVORY=Color("ffeac4")
const SILVER=Color("dda767")
const BG=Color("1c1010f6")
const INACTIVE=Color("260e08ba")
const MAIN=["Start","Rapid","Nou","Salvari","Setari","Extra","Inchide"]
const MORE=["Urmarire","Finaluri","ProbaF9","Probe","Disc","Reguli","Back"]
const TRACKS=["Ulcioare","Rocada","Vr","Hanul","Panda","Goana","Scantei","Cojoc","Potcoava","Craii","Pivnita","Prag","Hora","Robi","Matei","Bora","Sarbatoare","Zori","Cartofor","Cantec","Miza","Lupul","Sarabanda","Ulita","Livada","Manuscris","Pridvor","Felinare","Berbec","Jar","Cipri","Fierar"]
const NAMES=["Ulcioare","Răzvan · Rocada","vr · Sârba din pod","Foc în sobă","Urme pe omăt","Cursa lui Ian","Matei · Hoțul de foc","Robi · Hora lui Lupu","Nicu · Cai de brumă","Bora · Sârba de la miezul nopții","Petruț · Sub bolți","La prag","Hora hanului","Robi","Matei","Bogdan Bora","Sărbătoare","Zori","Cartoforul","Cântecul Marei","Miza","Lupul","Sarabanda","Ulița","Livada din carte","Manuscris · prima versiune","Sub streașină","Matei · Felinare","Robi · Berbec","Bora · Jar","Cipri · Ceardașul din ploscă","Nicu · Fierarul"]
const CONFIG="user://preferinte.cfg"
var h
var menu
var screen="main"
var pick=0
var row=[]
var tracks=0
var shuffled=false
var playlist=[]
var cursor_song=0
func toggle_shuffle():
	shuffled=not shuffled
	items.Shuffle.text="Aleatoriu   ✓" if shuffled else "Amestecă"
	playlist.clear()
	if shuffled:
		playlist=range(TRACKS.size())
		playlist.erase(tracks)
		playlist.shuffle()
		playlist.push_front(tracks)
		cursor_song=0
		change(1)

var knobs=[]
var levels=[100,100,100,100]
var sub
var cursor=0.
var paused=false
var initial
var serif
var time=0.
var top
var bottom
var bg
var backdrop
var style_hover
var bare=StyleBoxEmpty.new()
var style_idle
var items={}
var text_font
var page_fx

func style(fill,edge,r=9,padding=10,thick=1):
	var st=StyleBoxFlat.new()
	st.set_corner_radius_all(r)
	st.set_content_margin_all(padding)
	st.bg_color=fill
	st.set_border_width_all(thick)
	st.border_color=edge
	st.corner_detail=10
	return st

func button_style(b):
	for pair in [["normal",style_idle],["hover",style_hover],["focus",style_hover],["pressed",style(Color("932044"),ROSE,9,5)],["disabled",style(Color("130f19ad"),Color("665363"),9,5)]]:
		b.add_theme_stylebox_override(pair[0],pair[1])
	for key in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(key,IVORY)
	b.add_theme_color_override("font_disabled_color",Color("a393a4"))
	b.add_theme_constant_override("outline_size",0)
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND

func prepare_notes():
	for o in [h.player_badge,h.toast,h.meter]:
		PAPER.mount(o,"line" if o!=h.player_badge else "stat",10)
		for l in o.find_children("*","Label",true,false):
			l.add_theme_color_override("font_color",INK)
			l.add_theme_font_override("font",serif)
	for l in [h.rule_label,h.hud.get_node("Proba"),h.hud.get_node("Replica"),h.hud.get_node("Bani")]+h.sortiment.get_children():
		PAPER.mount(l,"line",7)
	for b in [h.prompt,h.back_button]+h.picks.get_children():
		PAPER.mount(b,"tab",5)
		b.add_theme_font_override("font",serif)
		b.add_theme_font_size_override("font_size",17)
	h.back_button.position=Vector2(961,645)
	h.dialog.z_index=1
	h.rule_label.position.y=128.
	h.toast.get_node("Text").clip_text=false
	h.toast.get_node("Text").autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	h.toast.get_node("Text").custom_minimum_size.y=26
	h.toast.get_node("Text").add_theme_constant_override("line_spacing",0)
	h.toast.get_node("Text").add_theme_font_size_override("font_size",16)
	PAPER.mount(h.dialog,"note",30)
	h.column.get_node("Rand").add_theme_color_override("font_color",WINE)
	h.column.get_node("Rand").autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	h.column.get_node("Titlu").add_theme_color_override("font_color",INK)
	var text=h.ui.get_node("Replici")
	text.add_theme_color_override("font_color",Color("29213a"))
	text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing",2)
	for i in h.buttons.size():
		var b=h.buttons[i]
		PAPER.mount(b,"tab",4,i==0)
		b.add_theme_font_override("font",serif)
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("h_separation",0)
	var advice=h.reading.get_node("Sfat")
	PAPER.mount(advice,"line",11)
	advice.add_theme_constant_override("line_spacing",0)
	advice.add_theme_font_size_override("font_size",15)
	advice.position=Vector2(24,324)
	advice.size=Vector2(322,97)
	var face=h.reading.get_node("Marita")
	face.position=Vector2(121,118)
	face.size=Vector2(125,194)
	face.pivot_offset=face.size*.5

func apply_sheet():
	var on_page=h.game_confirm and not h.fx_show
	var cup=h.phase=="drink_check" and h.game_view
	var hand=h.reading.visible
	var small=cup or hand
	var journal=h.column.get_node("Titlu").text=="Jurnalul tău"
	h.dialog.set_meta("on_page",on_page)
	h.dialog.queue_redraw()
	var w=397 if on_page else (304 if cup else (352 if hand else (460 if h.choices.size()>4 else 419)))
	var normal=h.dialog.get_theme_stylebox("panel")
	normal.set_content_margin_all(0 if on_page else (26 if small else 32))
	var stamp=h.ui.get_node("Sus/Sigiliu")
	stamp.visible=not on_page and not cup and (not hand or h.overflow) and stamp.texture!=preload("res://Tarot/00-verso.png")
	stamp.custom_minimum_size=Vector2(64,97) if hand else Vector2(48,66)
	for key in ["Rand","Titlu"]:
		var l=h.column.get_node(key)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if stamp.visible else HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size",(13 if small else 14) if key=="Rand" else (24 if small else (33 if on_page else 29)))
	var body=h.ui.get_node("Replici")
	body.tab_stops=PackedFloat32Array([193.]) if journal else PackedFloat32Array([145.])
	body.add_theme_constant_override("line_spacing",2)
	body.visible=not body.text.strip_edges().is_empty()
	body.custom_minimum_size.y=34. if small else 44.
	body.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if on_page or small else HORIZONTAL_ALIGNMENT_LEFT
	body.add_theme_font_size_override("font_size",16 if small or body.text.length()>255 or journal else 17)
	h.ui.add_theme_constant_override("separation",9 if not on_page else 8)
	for b in h.buttons:
		if not b.visible:continue
		b.custom_minimum_size.y=40 if on_page else 43
		var sz=18 if on_page or small else 17
		var fit=w-(61 if on_page else 117)
		while sz>14 and serif.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>fit:sz-=1
		b.add_theme_font_size_override("font_size",sz)
		var clear=b.get_theme_stylebox("normal")
		clear.content_margin_left=28
		clear.content_margin_right=28
		b.queue_redraw()
		b.get_node("Hartie").queue_redraw()
	h.dialog.size.x=w
	h.dialog.set_meta("width",w)

func setup(game):
	h=game
	menu=h.menu
	page_fx=preload("res://Han/fila.gd").new()
	page_fx.setup(game)
	serif=h.column.get_node("Titlu").get_theme_font("font")
	text_font=h.ui.get_node("Replici").get_theme_font("font")
	style_idle=style(INACTIVE,Color("7e3925"),9,5)
	style_hover=style(Color("942019"),Color("dd6936"),9,5)
	style_hover.shadow_color=Color(.92,.018,.23,.26)
	style_hover.shadow_size=5
	prepare_notes()
	h.ui.get_node("Linie").color=Color("985338")
	h.column.get_node("Titlu").add_theme_font_size_override("font_size",29)
	h.ui.add_theme_constant_override("separation",8)
	for b in h.buttons:
		b.custom_minimum_size.y=43
		b.add_theme_font_size_override("font_size",18)
	bg=menu.get_node("Umbra")
	bg.texture=preload("res://Han/Cartea.png")
	bg.stretch_mode=TextureRect.STRETCH_SCALE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.get_node("Rama").hide()
	backdrop=TextureRect.new()
	backdrop.texture=EMPTY_PAGE
	backdrop.stretch_mode=bg.stretch_mode
	backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	backdrop.mouse_filter=MOUSE_FILTER_IGNORE
	h.hud.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.modulate=Color.WHITE
	h.hud.move_child(backdrop,h.dialog.get_index())
	backdrop.hide()
	menu.add_child(self)
	menu.move_child(self,1)
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top=menu.get_node("Blazon")
	top.texture=preload("res://Han/Tus.png")
	top.stretch_mode=TextureRect.STRETCH_SCALE
	top.self_modulate=Color.WHITE
	top.size=Vector2(435,226)
	top.position=Vector2(47,1)
	sub=menu.get_node("Loc")
	sub.add_theme_font_size_override("font_size",17)
	sub.text="H A N U L   L U I   P U R C A R"
	sub.position=Vector2(46,215)
	sub.size=Vector2(492,34)
	bottom=menu.get_node("Jos")
	bottom.position=Vector2(46,624)
	bottom.size=Vector2(492,35)
	bottom.add_theme_font_size_override("font_size",15)
	bottom.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for p in [["Setari","Setări",page.bind("settings")],["Extra","Galerie și probe",page.bind("more")],["Disc","Coloana sonoră",page.bind("player")],["Reguli","Cum se joacă",rules],["Back","Înapoi",page.bind("main")],["Inapoi","Înapoi",back],["Play","Pauză",play_pause],["Shuffle","Amestecă",toggle_shuffle],["Precedent","‹",change.bind(-1)],["Urmator","›",change.bind(1)],["Comenzi","Comenzi",controls.bind(0)],["Mod","Mișcare",motion],["Ecran","Ecran",fullscreen]]:
		var b=menu.get_node_or_null(p[0])
		if not b:
			b=Button.new()
			b.name=p[0]
			menu.add_child(b)
		b.text=p[1]
		b.pressed.connect(p[2])
		b.focus_mode=Control.FOCUS_NONE
	for key in MAIN+MORE+["Comenzi","Inapoi","Play","Shuffle","Precedent","Urmator","Mod","Ecran"]:
		var b=menu.get_node(key)
		items[key]=b
		button_style(b)
		b.add_theme_font_override("font",serif)
		b.add_theme_font_size_override("font_size",22 if key in MAIN+MORE else 20)
		if key not in MAIN+MORE:
			PAPER.mount(b,"tab",3)
			b.add_theme_font_size_override("font_size",16 if key in ["Mod","Ecran"] else 18)
		else:
			for state in ["normal","hover","pressed","disabled","focus"]:b.add_theme_stylebox_override(state,bare)
			b.add_theme_font_override("font",serif)
			b.add_theme_color_override("font_hover_color",Color("fff0b9"))
			b.add_theme_color_override("font_color",Color("f6c092"))
			b.add_theme_color_override("font_disabled_color",Color("836453"))
			b.add_theme_constant_override("outline_size",0)
			b.add_theme_color_override("font_outline_color",Color("240b0b"))
		b.mouse_entered.connect(point.bind(b))
		b.focus_mode=Control.FOCUS_NONE
	align_screen()
	menu.resized.connect(align_screen)
	items.Finaluri.text="Vezi finalurile    ·    F8"
	items.Urmarire.text="Revezi urmărirea"
	items.Probe.text="Efectele băuturilor"
	items.ProbaF9.text="Beat la maximum    ·    F9"
	for i in 4:
		var slider=HSlider.new()
		slider.min_value=0
		slider.max_value=100
		slider.step=1
		slider.size=Vector2(152,30)
		slider.position=Vector2(menu.size.x*.291-2.,233+i*47)
		slider.add_theme_stylebox_override("slider",style(Color("bb9672"),Color("714020"),4,4,1))
		for k in ["grabber_area","grabber_area_highlight"]:slider.add_theme_stylebox_override(k,style(WINE,Color("641510"),4,4,1))
		var ornament=AtlasTexture.new()
		ornament.atlas=preload("res://Han/Album.png")
		ornament.region=Rect2(584,690,22,22)
		for key in ["grabber","grabber_highlight"]:slider.add_theme_icon_override(key,ornament)
		slider.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		menu.add_child(slider)
		knobs.append(slider)
		slider.value_changed.connect(volume.bind(i))
	for bus in ["MuzicaHan","EfecteHan","VociHan","MasaHan"]:
		if AudioServer.get_bus_index(bus)==-1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	AudioServer.set_bus_send(AudioServer.get_bus_index("DinSala"),"MuzicaHan")
	var table_bus=AudioServer.get_bus_index("MasaHan")
	AudioServer.set_bus_send(table_bus,"MuzicaHan")
	if AudioServer.get_bus_effect_count(table_bus)==0:
		AudioServer.add_bus_effect(table_bus,AudioEffectLowPassFilter.new())
	table_filter=AudioServer.get_bus_effect(table_bus,0)
	table_filter.cutoff_hz=20000.
	for sound in h.find_children("*","AudioStreamPlayer",true,false):
		if sound.bus=="DinSala":continue
		if str(sound.name) in ["Muzica","Ecou"]:sound.bus="MasaHan"
		elif str(sound.name) in ["Fuga","Semne","Mister","HanAudio"] or sound==h.sprint.music:sound.bus="MuzicaHan"
		else:sound.bus="VociHan" if sound.name=="Murmur" else "EfecteHan"
	var config=ConfigFile.new()
	if not h.test_mode and config.load(CONFIG)==OK:
		h.motion=clampi(int(config.get_value("video","motion",0)),0,2)
		for i in 4:levels[i]=clampi(int(config.get_value("mix",str(i),100)),0,100)
	for i in 4:
		knobs[i].set_value_no_signal(levels[i])
		set_volume(levels[i],i)
	page("main")

func align_screen():
	var dx=menu.size.x*.291
	for node in [top,bottom,sub]:node.position.x=menu.size.x*.5-node.size.x*.5
	for slider in knobs:slider.position.x=dx-7.
	if row:
		for i in row.size():
			var o=row[i]
			o.position.x=menu.size.x*.284-o.size.x*.5 if screen in ["main","more"] else o.get_meta("base_x",0.)+dx

func volume(value,i):
	levels[i]=int(value)
	set_volume(value,i)
	store_settings()
func set_volume(value,i):
	var bus=AudioServer.get_bus_index(["Master","MuzicaHan","EfecteHan","VociHan"][i])
	AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(.0001,value*.01)))
	AudioServer.set_bus_mute(bus,value<=0)
func store_settings():
	if h.test_mode:return
	var config=ConfigFile.new()
	config.set_value("video","motion",h.motion)
	for i in 4:config.set_value("mix",str(i),levels[i])
	config.save(CONFIG)
func motion():
	h.motion=(h.motion+1)%3
	store_settings()
	video_labels()
func fullscreen():
	var w=get_window()
	w.mode=Window.MODE_WINDOWED if w.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else Window.MODE_FULLSCREEN
	video_labels()
func video_labels():
	items.Mod.text="Mișcare · "+["Normală","Redusă","Oprită"][h.motion]
	items.Ecran.text="Ecran complet · "+("Da" if get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else "Nu")
func back():
	page("more" if screen=="player" else "main")
func controls(n=0):
	page_fx.flip(n==0 and screen=="controls")
	screen="controls"
	h.game_confirm=true
	menu.hide()
	var pages=[
		["Prin han","W A S D\tMergi\nMouse\tPrivești în jur\nE sau click\tInteracționezi\nEsc\tDeschizi jurnalul\nJ\tFirul roșu\nM\tPornești sau oprești muzica"],
		["La masă","F sau click pe pachet\tÎntorci o carte\nSpațiu sau click pe teanc\tDai palma\n1 – 6 sau click pe ceașcă\tAlegi ceașca\nClick pe tarot\tInspectezi o carte\nEsc\tTe răzgândești"],
		["Jocuri și probe","Șah · click\tAlegi piesa și destinația\nȘah · Spațiu\tPrivești spre Răzvan\nBar · 1 – 8\tAlegi sticlele\nBar · ← / →\tSchimbi raftul\nBar · Enter\tComanzi\nF7 · F8 · F9\tZile / C1, finaluri, amețeală\nBar · Click dreapta\tAscunzi lista"],
		["Sala C1","W A S D\tTe miști\nShift\tAlergi fără limită\nQ ținut\tPrivești în spate\nE sau click\tVerifici calculatorul\nSpațiu\tSari peste obstacole\nPC conectat\tDuel cu Matei\nEsc\tPauză sau ieșire din probă"],
		["Purcar contra lui Matei","A / D  ·  S\tTe miști  ·  Cobori\nSpațiu\tSari de două ori\nShift\tEschivă\nJ sau click stânga\tPumn rapid\nK sau click dreapta\tPalmă puternică\nW + K  ·  S + K\tUpercut  ·  Plonjon\nTab\tArăți comenzile în luptă"]]
	h.panel("Comenzi",pages[n][1],[[pages[(n+1)%pages.size()][0]+"   ›",controls.bind((n+1)%pages.size())],["Înapoi la setări",end_controls]],pages[n][0].to_upper()+"   ◆   %d / %d"%[n+1,pages.size()])
	var body=h.ui.get_node("Replici")
	body.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	body.tab_stops=PackedFloat32Array([229 if n==1 else 143])
	body.add_theme_constant_override("line_spacing",7)
	body.add_theme_font_size_override("font_size",16)
func end_controls():
	h.game_confirm=false
	h.dialog.hide()
	h.mode="menu"
	menu.show()
	page("settings")
func rules():
	page_fx.flip()
	h.game_confirm=true
	menu.hide()
	h.panel("Război egiptean","F întoarce o carte. Pune palma cu Spațiu la două valori identice sau la 7–A–7. «Fără hamburger» permite doar perechi consecutive.\n\nLa figură, celălalt răspunde în A = 1, J = 2, Q = 3 sau K = 4 încercări. O nouă figură întoarce obligația. Dacă ratează, iei teancul. La 52 de cărți ai două ture de tarot exclusiv. Purcar îți dă prima carte când reîmparte.",[["Înapoi",h.title_screen]],"REGULI   /   PĂLMUȚA","res://Joc/pica-7.png")

func place(b,x,y,w,height):
	b.show()
	b.set_meta("base_x",x)
	b.position=Vector2(x+menu.size.x*.5-(292 if screen in ["main","more"] else 454),y)
	b.size=Vector2(w,height)
	b.pivot_offset=b.size*.5
	row.append(b)
func point(b):
	if b.disabled or not row.has(b):return
	pick=row.find(b)
	for o in row:
		if screen in ["main","more"]:
			o.add_theme_color_override("font_color",Color("fff3bc") if o==b else Color("122143"))
		else:
			o.get_node("Hartie").primary=o==b
			o.get_node("Hartie").queue_redraw()
			o.add_theme_color_override("font_color",IVORY if o==b else INK)
func page(which):
	if which!=screen:page_fx.flip(which=="main" or screen in ["player","controls"])
	if screen=="player" and which!="player":
		h.songs=initial
		h.get_node("Muzica").stream_paused=false
		h.get_node("Ecou").stream_paused=false
		h.score("Pridvor")
	screen=which
	bg.texture=preload("res://Han/Cartea.png") if which in ["main","more"] else EMPTY_PAGE
	row=[]
	for b in items.values():
		b.hide()
		b.add_theme_stylebox_override("normal",bare)
	for bar in knobs:bar.visible=which=="settings"
	for o in [top,bottom,sub]:o.hide()
	if which in ["main","more"]:
		for k in MAIN if which=="main" else MORE:place(items[k],0,293+row.size()*39,322,38)
	elif which=="settings":
		video_labels()
		place(items.Mod,-193,438,180,43)
		place(items.Ecran,0,438,196,43)
		place(items.Comenzi,-118,491,236,42)
		place(items.Inapoi,-118,544,236,42)
	elif which=="player":
		initial=h.songs
		h.songs=true
		place(items.Precedent,-148,453,54,46)
		place(items.Play,-82,453,164,46)
		place(items.Urmator,94,453,54,46)
		place(items.Shuffle,-176,521,176,44)
		place(items.Inapoi,12,521,164,44)
		change(0)
	align_screen()
	point(row[0])
	cursor=pick
	queue_redraw()

func play_pause():
	paused=not paused
	items.Play.text="Ascultă" if paused else "Pauză"
	h.get_node("Muzica").stream_paused=paused
	h.get_node("Ecou").stream_paused=paused
func change(step):
	if shuffled:
		cursor_song=posmod(cursor_song+step,playlist.size())
		tracks=playlist[cursor_song]
	else:tracks=posmod(tracks+step,TRACKS.size())
	h.score(TRACKS[tracks])
	paused=true
	play_pause()
func nav(event):
	if event.is_action_pressed("ui_cancel"):
		if screen!="main":back()
		return
	if event is InputEventKey and event.pressed:
		if event.keycode in [KEY_UP,KEY_DOWN]:
			var step=1 if event.keycode==KEY_DOWN else -1
			for i in row.size():
				var j=posmod(pick+step*(i+1),row.size())
				if not row[j].disabled:
					point(row[j])
					break
		elif event.keycode in [KEY_ENTER,KEY_KP_ENTER] and not row[pick].disabled:row[pick].pressed.emit()
var table_filter:AudioEffectLowPassFilter
func _process(dt):
	# A brief muffling follows a shot or a slap. Keep voices and cues clear.
	if table_filter:
		var hz=20000.
		if h.game_view and not h.quick_cup and h.mode!="menu":
			var pressure=clampf(float(h.me)/maxf(h.own_cap,1.),0.,1.)
			var hit=1.-smoothstep(.0,.51,h.t-h.table_fx.strike_time)
			hz=lerpf(20000.,8800.,smoothstep(.52,.98,pressure))
			hz=lerpf(hz,2600.,hit if h.motion==0 else .0)
		table_filter.cutoff_hz=lerpf(table_filter.cutoff_hz,hz,1.-exp(-dt*17.))
	backdrop.visible=h.dialog.visible and h.game_confirm and not h.fx_show and not h.theatre.visible
	if not menu.visible:return
	if screen=="player" and not paused and h.track_ending():change(1)
	if h.motion!=2:time+=dt
	cursor=float(pick) if h.motion==2 else lerpf(cursor,float(pick),1.-exp(-dt*26.))
	queue_redraw()
func script_text(msg,p,w,sz,col,face=null):
	draw_string(serif if not face else face,p,msg,HORIZONTAL_ALIGNMENT_CENTER,w,sz,col)
func stitch(x,y,k,col):
	var a=Vector2(x,y)
	var b=Vector2(k,0)
	var c=Vector2(0,k)
	draw_colored_polygon([a-b,a-c,a+b,a+c],col)
func _draw():
	if screen in ["main","more"]:
		var x=size.x*.284
		for j in 80:
			var px=size.x*(.536+fposmod(j*.7773+.009*sin(time*.61+j),.337))
			var py=46.+fposmod(j*87.+time*(10.+j%34),449.)
			draw_circle(Vector2(px,py),.84+j%3*.55,Color(1.,.98,.97,.55+.26*cos(j+time*1.6)))
		for i in 6:
			var v=331+i*39
			draw_line(Vector2(x-98,v),Vector2(x+98,v),Color("8b4e3277"),1.,true)
			stitch(x,v,3,Color("92462a"))
		var y=312.+cursor*39.
		for k in 3:
			var w=168-k*2
			var r=21-k
			var q=y+(3 if k==0 else 0)
			draw_colored_polygon([Vector2(x-w,q-r),Vector2(x+w,q-r),Vector2(x+w-14,q),Vector2(x+w,q+r),Vector2(x-w,q+r),Vector2(x-w+14,q)],[Color("4a1a0e65"),Color("7d1b14"),Color("a4201b")][k])
		for side in [-1,1]:
			for i in range(-23,24):
				var u=x+6*i
				draw_line(Vector2(u-2,y+side*17),Vector2(u+2,y+side*17),Color("f7c275"),1.1,true)
			for i in 3:
				stitch(x+(132+i*6)*side,y,4-i,Color("ffde8c"))
	else:
		var x=size.x*.291
		draw_set_transform(Vector2(x,0))
		script_text("Setări" if screen=="settings" else "Coloana sonoră",Vector2(-201,194),402,36,INK)
		for dir in [-1,1]:
			draw_line(Vector2(dir*10,211),Vector2(dir*133,211),WINE,1.,true)
			for i in 3:stitch(dir*(134+i*7),211,4.-i,WINE)
		stitch(0,211,5.,WINE)
		if screen=="settings":
			for i in 4:
				draw_string(serif,Vector2(-187,254+i*47),["Volum general","Muzică","Efecte sonore","Voci"][i],HORIZONTAL_ALIGNMENT_LEFT,169,18,INK)
				draw_string(serif,Vector2(146,254+i*47),str(levels[i])+"%",HORIZONTAL_ALIGNMENT_RIGHT,50,16,WINE)
		else:
			var p=Vector2(0,309)
			draw_circle(p,83,INK)
			for j in 17:draw_arc(p,30+3*j,0,TAU,92,Color("3b4060"),1.,true)
			draw_circle(p,28,WINE)
			draw_circle(p,5,IVORY)
			for i in 2:
				var a=(time if not paused else 0)+PI*i
				for j in 22:draw_arc(p,32+j*2,a,a+.43,14,Color(1.,.8,.85,.18),1.)
			script_text("%02d / %02d   ·   "%[tracks+1,NAMES.size()]+NAMES[tracks],Vector2(-205,428),410,18,INK)
