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
const TRACKS=["Ulcioare","Rocada","Vr","Hanul","Panda","Goana","Scantei","Cojoc","Potcoava","Craii","Pivnita","Prag","Hora","Robi","Matei","Bora","Sarbatoare","Zori","Cartofor","Cantec","Miza","Lupul","Sarabanda","Ulita","Livada","Manuscris","Pridvor","Felinare","Berbec","Jar","Cipri","Fierar","Scara","Boltile","Trei","Furat","Latra","Nicovala","Herceg","Ultimul","Comanda","Datoria","Autor","Nota","Poveste","Rand","Somn","Platesc","Butoi","Ninge","Ora","Restanta","Urma","Sarba","Lumina","Viitura","Zale","Cerdac","Fugar","HangiuJoc","Spuma","Pinten","Brau","PeLoc","Batuta"]
const NAMES=["Ulcioare","Răzvan · Rocada","vr · Sârba din pod","Foc în sobă","Urme pe omăt","Cursa lui Ian","Matei · Hoțul de foc","Robi · Hora lui Lupu","Nicu · Cai de brumă","Bora · Sârba de la miezul nopții","Petruț · Sub bolți","La prag","Hora hanului","Robi","Matei","Bogdan Bora","Sărbătoare","Zori","Cartoforul","Cântecul Marei","Miza","Lupul","Sarabanda","Ulița","Livada din carte","Manuscris · prima versiune","Sub streașină","Matei · Felinare","Robi · Berbec","Bora · Jar","Cipri · Ceardașul din ploscă","Nicu · Fierarul","Scări · Cine mai urcă la ora asta?","Beci · Vinul nu doarme","Răzvan · Șah mat la trei dimineața","Matei · A furat și lăutarii","Robi · Latră câinii la petrecere","Nicu · Bate fierul cât e beat","Cipri · A részeg herceg","Bora · Ultimul om în picioare","Purcar · Ultima comandă","Petruț · Datoria de sub podea","vr · Cine-a scris povestea?","Ian · Fugi că vine nota","Meniu · A fost odată un han","Parter · Încă un rând","Etaj · Somn ușor, dacă poți","Luca și Guzu · Cântă, bă, că plătesc!","Camera secretă · Al treisprezecelea butoi","Exterior · Ninge peste sat","Sala C1 · Ora de informatică","Purcar vs. Matei · Restanță la bătaie","Hoia-Baciu · Al treilea pas","Bora · Sârba peste masă","PLM Studios · Se aprinde felinarul","Mocan · Someșul în pas de joc","Nicu · Scântei pe potcoavă","Robi · Joacă Lupu pe cerdac","Matei · Fuga cu ulciorul","Purcar · Un pol și-o palmă","Petruț · Fierbe mustul sub podea","Cipri · Pinteni la răsărit","Brâul de la miezul nopții","Pe loc, la felinar","Bătuta din cramă"]
const CONFIG="user://preferinte.cfg"
var h
const JOURNAL=["Reia","Album","Indicii","Scurt","PrinHan","Optiuni","Acasa"]
const COVERS=["main","more","journal"]
const SETTINGS=["Limba","Mouse","Efecte","Unghi","Lumina","Umbre","Scara","Contur","Cadre","Sincron","Discord"]
const PRESETS=[
	{"Umbre":0,"Scara":.70,"Contur":0},
	{"Umbre":1,"Scara":1.,"Contur":0},
	{"Umbre":2,"Scara":1.,"Contur":2}]
const PRESET_NAMES=[["Performanță","Performance"],["Echilibrat","Balanced"],["Calitate","Quality"],["Personalizat","Custom"]]
var key_rows=[]
const OPTIONS={
	"Limba":["ro","en"],
	"Efecte":[0.,.5,1.,1.5,2.],
	"Mouse":[.1,.2,.3,.4,.5,.6,.7,.8,.9,1.,1.1,1.2,1.3,1.4,1.5,1.6,1.7,1.8,1.9,2.,2.2,2.5,3.],
	"Scara":[.60,.70,.80,.90,1.],
	"Contur":[0,1,2,3],
	"Unghi":[55.,60.,67.,72.,78.,85.,90.],
	"Lumina":[.75,.9,1.,1.12,1.25,1.45],
	"Umbre":[0,1,2],
	"Cadre":[0,30,60,75,90,120,144,165,240],
	"Sincron":[false,true],
	"Discord":[false,true],
}
var preferences={"Scara":1.,"Contur":0,"Limba":"ro","Efecte":2.,"Mouse":1.,"Unghi":67.,"Lumina":1.,"Umbre":1,"Cadre":0,"Sincron":true,"Discord":true}
var english=preload("res://Han/engleza.gd").new()

func load_options(config):
	h.binds.restore(config)
	for k in SETTINGS:
		var v=config.get_value("video",k,preferences[k])
		if OPTIONS[k].has(v):preferences[k]=v
	english.locale="en"
	TranslationServer.add_translation(english)
	if not h.test_mode and config.get_value("video","fullscreen",false):
		get_window().mode=Window.MODE_FULLSCREEN
	apply_options()

func _exit_tree():
	TranslationServer.remove_translation(english)

func apply_options():
	if TranslationServer.get_locale()!=preferences.Limba:TranslationServer.set_locale(preferences.Limba)
	h.lens_gain=preferences.Efecte
	h.lighting.set_quality(preferences.Umbre)
	h.view_angle=preferences.Unghi
	h.sensitivity=preferences.Mouse
	get_viewport().scaling_3d_scale=preferences.Scara
	get_viewport().msaa_3d=preferences.Contur
	h.get_node("Sala/Lume").environment.tonemap_exposure=1.09*preferences.Lumina
	if not h.test_mode:
		Engine.max_fps=preferences.Cadre
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if preferences.Sincron else DisplayServer.VSYNC_DISABLED)
	video_labels()
	queue_redraw()

func advance_option(k,step=1):
	var values=OPTIONS[k]
	preferences[k]=values[posmod(values.find(preferences[k])+step,values.size())]
	apply_options()
	store_settings()

func preset_index():
	for i in PRESETS.size():
		var same=true
		for k in PRESETS[i]:
			if preferences[k]!=PRESETS[i][k]:same=false
		if same:return i
	return PRESETS.size()

func advance_preset(direction=1):
	var i=preset_index()
	if i==PRESETS.size():i=-1 if direction>0 else 0
	preferences.merge(PRESETS[posmod(i+direction,PRESETS.size())],true)
	apply_options()
	store_settings()

func journal_labels():
	var loc=h.binds.local
	items.Reia.text=loc.call("Continuă","Resume")
	items.Album.text=loc.call("Colecție și statistici","Collection & stats")
	items.Indicii.text=loc.call("Firul roșu","The red thread")+"   ·   %d/4"%h.thread_count()
	items.Scurt.text=loc.call("La pat","Go to bed") if h.bed_ready() else loc.call("La masa de joc","Go to the table")
	items.Scurt.disabled=h.data.lost or h.locked_inside()
	items.PrinHan.text=loc.call("Șah, bar și probe","Chess, bar & practice")
	items.Optiuni.text="Setări"
	items.Acasa.text=loc.call("Meniul principal","Main menu")

var ink_time=0.

func lesson_key():
	for key in [KEY_T,KEY_U,KEY_H]:
		if key!=h.binds.codes[KEY_J] and key!=h.binds.codes[KEY_M]:return key
	return KEY_T

func journal_note():
	var cx=size.x*.704
	var extra=78. if h.data.shots>0 else 0.
	var rect=Rect2(cx-178,413-extra,356,203+extra)
	draw_rect(Rect2(rect.position+Vector2(3,5),rect.size),Color("33160070"))
	draw_texture_rect_region(EMPTY_PAGE,rect,Rect2(240,270,385,214))
	draw_rect(rect.grow(-5),Color("99401d"),false,1.4)
	if extra:
		draw_multiline_string(serif,Vector2(cx-160,439-extra),tr(h.ian_hint()),HORIZONTAL_ALIGNMENT_CENTER,320,15,3,WINE,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)
		draw_line(Vector2(cx-137,412),Vector2(cx+137,412),Color("99401d80"),1.)
	script_text(h.binds.local("Jurnalul tău","Your journal"),Vector2(cx-165,445),330,23,INK)
	var music=h.binds.local("Muzică pornită","Music on") if h.songs else h.binds.local("Muzică oprită","Music off")
	var section=Rect2(cx-142,449,284,28)
	var music_line="["+h.binds.text(KEY_M)+"]  "+music+"   ◆   "+h.binds.local("Rezistență ","Capacity ")+str(h.resistance())
	script_text(music_line,Vector2(cx-155,468),310,14,WINE if section.has_point(get_local_mouse_position()) else INK)
	book_zones.append([section,h.volume_toggle])
	var heading=tr("Ziua "+str(mini(5,h.current_day()+1))) if h.data.day<5 else tr("După Bora")
	script_text(heading+"   ◆   %d lei   ◆   "%h.data.coins+tr("Nivel %d")%h.data.level,Vector2(cx-165,493),330,17,WINE)
	for k in [-1,1]:stitch(cx+124*k,438,5,WINE)
	var full=h.data.level>=h.Book.MAX_LEVEL
	var fill=1. if full else float(h.data.xp)/h.Book.XP_LEVEL
	var rate=1. if h.motion!=0 else 1.-pow(1.-minf(ink_time/.72,1.),3.)
	var progress=Rect2(cx-142,507,176,10)
	draw_rect(progress.grow(2),Color("925128"))
	draw_rect(progress,Color("d4a970"))
	draw_rect(Rect2(progress.position,Vector2(progress.size.x*fill*rate,10)),WINE)
	for i in range(1,4):
		var cut=progress.position+Vector2.RIGHT*44*i
		draw_line(cut,cut+Vector2.DOWN*10,Color("fff1ba"),1.)
	if fill>0.:stitch(progress.position.x+176.*rate*fill,512,5,Color("ffcc50"))
	script_text("MAX" if full else "%d / %d XP"%[roundi(rate*h.data.xp),h.Book.XP_LEVEL],Vector2(cx+39,517),116,15,WINE)
	script_text(h.binds.local("Băuturi %d/31   ·   Păcate %d/13","Drinks %d/31   ·   Sins %d/13")%[h.data.unlocked.size(),h.data.sins.size()+h.data.pages.size()],Vector2(cx-166,544),332,16,INK)
	script_text(h.binds.local("Povești %d/4   ·   Finaluri %d/2","Stories %d/4   ·   Endings %d/2")%[h.data.stories.size(),h.data.ending.size()],Vector2(cx-166,567),332,16,INK)
	var tail=h.binds.local("Victorii %d   ·   Înfrângeri %d","Wins %d   ·   Losses %d")%[h.data.wins,h.data.losses]
	if h.data.somes:tail=h.binds.local("Stăpânul Someșului","Master of the Someș")
	if h.needs_bathroom():tail=h.binds.local("Caută toaleta din beci","Find the cellar toilet")
	script_text(tail,Vector2(cx-166,590),332,16,WINE)
	var lesson=Rect2(cx-148,602,296,38)
	draw_rect(lesson,Color("a4201b") if lesson.has_point(get_local_mouse_position()) else Color("702019"))
	draw_rect(lesson.grow(-3),Color("e3b467"),false,1.)
	for k in [-1,1]:stitch(cx+124*k,621,6,IVORY)
	var shortcut=OS.get_keycode_string(lesson_key())
	script_text(h.binds.local("Învață Pălmuța","Learn Pălmuța")+"   ·   "+shortcut,Vector2(cx-141,627),282,17,IVORY)
	book_zones.append([lesson,h.lesson.open])

func open_section(callback):
	menu.hide()
	release_room()
	callback.call()

func journal_travel():
	if h.bed_ready():h.go_to_bed()
	else:h.fast_table()

func resume_walk():
	menu.hide()
	release_room()
	h.travel_to(h.player.position,h.yaw,h.pitch)

func binding_labels():
	for i in key_rows.size():
		var a=h.binds.ACTIONS[i]
		var key=h.binds.text(a) if h.binds.listening!=a else "…"
		items[key_rows[i]].text=h.binds.label(a)+"   ·   "+key
		items[key_rows[i]].add_theme_font_size_override("font_size",14 if key.length()>6 else 16)
	items.ResetTaste.text=h.binds.local("Taste implicite","Reset keys")

func reset_bindings():
	h.binds.reset()
	binding_labels()
	store_settings()

func listen(a):
	h.binds.listening=a
	h.binds.note=""
	binding_labels()

func capture(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE or e.physical_keycode==KEY_ESCAPE:
			h.binds.listening=0
			h.binds.note=""
		elif h.binds.assign(e.physical_keycode):store_settings()
		binding_labels()
		get_viewport().set_input_as_handled()

func draw_bindings():
	for col in 2:
		var cx=size.x*(.291 if not col else .704)
		var leaf=Rect2(cx-210,89,420,523)
		draw_rect(Rect2(leaf.position+Vector2(1,5),leaf.size),Color("220a074f"))
		draw_texture_rect_region(EMPTY_PAGE,leaf,Rect2(258,236,461,528))
		draw_rect(leaf.grow(-6),Color("95471d99"),false,1.3)
		var heading=h.binds.local("Prin han","At the inn") if not col else h.binds.local("Joc și probe","Play & practice")
		script_text(heading,Vector2(cx-191,137),382,30,INK)
		stitch(cx,151,5,WINE)
		for d in [-1,1]:
			draw_line(Vector2(cx+12*d,151),Vector2(cx+151*d,151),WINE,1.,true)
			stitch(cx+155*d,151,4,WINE)
	var tip=h.binds.local("Alege o comandă de schimbat.","Choose an action to rebind.")
	if h.binds.listening:tip=h.binds.local("Apasă o tastă. Esc anulează.","Press a key. Esc cancels.")
	if h.binds.note:tip=h.binds.note
	script_text(tip,Vector2(size.x*.704-202,573),404,15,WINE)

func settings_leaf():
	var x=size.x*.704
	draw_set_transform(Vector2.ZERO)
	var bounds=Rect2(x-216,89,432,522)
	for j in [9.,5.,2.]:draw_rect(Rect2(bounds.position+Vector2(1,j),bounds.size),Color("220a0735"))
	draw_texture_rect_region(EMPTY_PAGE,bounds,Rect2(258,236,461,528))
	draw_rect(bounds.grow(-6),Color("95471d99"),false,1.3)
	for d in [-1,1]:
		stitch(x+d*172,118,6,WINE)
		draw_line(Vector2(x+d*161,118),Vector2(x+d*120,118),WINE,1.,true)
	script_text("Joc și imagine",Vector2(x-150,125),300,25,INK)
	var tip="←  /  →     Schimbă valoarea"
	if row[pick]==items.Efecte:tip="Filtrele sunt independente de cameră."
	if row[pick]==items.Unghi:tip="Se aplică la mersul prin han."
	if row[pick]==items.Umbre:tip="Redu umbrele dacă jocul sacadează."
	if row[pick]==items.Cadre and preferences.Sincron:tip="VSync poate limita numărul de cadre."
	script_text(tip,Vector2(x-200,590),400,15,WINE)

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
		if b==h.prompt:
			var clear=b.get_theme_stylebox("normal")
			clear.content_margin_left=42
			clear.content_margin_right=42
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
	h.ui.add_theme_constant_override("separation",6 if journal else (9 if not on_page else 8))
	for b in h.buttons:
		if not b.visible:continue
		b.custom_minimum_size.y=38 if journal else (40 if on_page else 43)
		var sz=18 if on_page or small else 17
		var fit=w-(61 if on_page else 117)
		while sz>14 and serif.get_string_size(tr(b.text),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>fit:sz-=1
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
	var actions=[["Setari","Setări",page.bind("settings")],["Extra","Galerie și probe",page.bind("more")],["Disc","Coloana sonoră",page.bind("player")],["Reguli","Cum se joacă",rules],["Back","Înapoi",page.bind("main")],["Inapoi","Înapoi",back],["Play","Pauză",play_pause],["Shuffle","Amestecă",toggle_shuffle],["Precedent","‹",change.bind(-1)],["Urmator","›",change.bind(1)],["Comenzi","Comenzi",controls.bind(0)],["Mod","Mișcare",motion],["Ecran","Ecran",fullscreen]]
	actions.append(["Profil","Profil",advance_preset])
	actions.append(["Taste","Taste",page.bind("bindings")])
	actions.append(["ResetTaste","Reset",reset_bindings])
	var journal_actions=[resume_walk,open_section.bind(h.album.open),open_section.bind(h.open_notes),open_section.bind(journal_travel),open_section.bind(h.side_games),page.bind("settings"),open_section.bind(h.title_screen)]
	for j in JOURNAL.size():actions.append([JOURNAL[j],"",journal_actions[j]])
	for a in h.binds.ACTIONS:
		var id="Bind"+str(key_rows.size())
		key_rows.append(id)
		actions.append([id,"",listen.bind(a)])
	for k in SETTINGS:actions.append([k,k,advance_option.bind(k)])
	for p in actions:
		var b=menu.get_node_or_null(p[0])
		if not b:
			b=Button.new()
			b.name=p[0]
			menu.add_child(b)
		b.text=p[1]
		b.pressed.connect(p[2])
		b.focus_mode=Control.FOCUS_NONE
	for key in MAIN+MORE+JOURNAL+SETTINGS+key_rows+["Profil","Taste","ResetTaste"]+["Comenzi","Inapoi","Play","Shuffle","Precedent","Urmator","Mod","Ecran"]:
		var b=menu.get_node(key)
		items[key]=b
		button_style(b)
		b.add_theme_font_override("font",serif)
		b.add_theme_font_size_override("font_size",20 if key in JOURNAL else (22 if key in MAIN+MORE else 18))
		if key not in MAIN+MORE+JOURNAL:
			PAPER.mount(b,"tab",3)
			b.add_theme_font_size_override("font_size",16 if key in ["Mod","Ecran","Comenzi","Taste","ResetTaste"]+key_rows else 17)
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
	menu.visibility_changed.connect(release_room)
	items.Finaluri.text="Vezi finalurile    ·    F8"
	items.Urmarire.text="Revezi urmărirea"
	items.Probe.text="Beat la maximum"
	items.ProbaF9.text="Amestecă efectele    ·    F9"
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
	load_options(config)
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
			if str(o.name) in SETTINGS+["Profil"]+key_rows.slice(8):o.position.x=menu.size.x*.704-o.size.x*.5
			else:o.position.x=menu.size.x*.284-o.size.x*.5 if screen in COVERS else o.get_meta("base_x",0.)+dx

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
	config.load(CONFIG)
	h.binds.save(config)
	for k in SETTINGS:config.set_value("video",k,preferences[k])
	config.set_value("video","fullscreen",get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN])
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
	store_settings()
	video_labels()
func video_labels():
	var variant=PRESET_NAMES[preset_index()]
	items.Profil.text=h.binds.local("Grafică","Graphics")+"   ·   "+h.binds.local(variant[0],variant[1])
	items.Scara.text=h.binds.local("Rezoluție 3D","3D resolution")+"   ·   %d%%"%roundi(100.*preferences.Scara)
	items.Contur.text="MSAA   ·   "+[h.binds.local("Oprit","Off"),"2×","4×","8×"][preferences.Contur]
	items.Taste.text=h.binds.local("Schimbă tastele","Rebind keys")
	items.Comenzi.text=h.binds.local("Ghid comenzi","Controls guide")
	items.Limba.text="Language   ·   English" if preferences.Limba=="en" else "Limbă   ·   Română"
	items.Efecte.text=tr("Efecte băuturi")+"   ·   %d%%"%roundi(100.*preferences.Efecte)
	items.Mouse.text=tr("Sensibilitate mouse")+"   ·   %d%%"%roundi(100.*preferences.Mouse)
	items.Unghi.text=tr("Câmp vizual")+"   ·   %d°"%roundi(preferences.Unghi)
	items.Lumina.text=tr("Luminozitate")+"   ·   %d%%"%roundi(100.*preferences.Lumina)
	items.Umbre.text=tr("Umbre în han")+"   ·   "+tr(["Oprite","Normale","Detaliate"][preferences.Umbre])
	items.Cadre.text=tr("Limită FPS")+"   ·   "+(str(preferences.Cadre) if preferences.Cadre else tr("Fără limită"))
	items.Discord.text="Discord Rich Presence   ·   "+tr("Da" if preferences.Discord else "Nu")
	items.Sincron.text="VSync   ·   "+tr("Da" if preferences.Sincron else "Nu")
	items.Mod.text="Mișcare · "+["Normală","Redusă","Oprită"][h.motion]
	items.Ecran.text="Ecran complet · "+("Da" if get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else "Nu")
func back():
	if screen=="bindings":
		page("settings")
	elif screen=="journal":
		resume_walk()
	elif h.mode=="journal":
		page("journal")
	else:page("more" if screen=="player" else "main")
var guide_return="menu"
func controls(n=0):
	if screen!="controls":guide_return=h.mode
	page_fx.flip(n==0 and screen=="controls")
	screen="controls"
	h.game_confirm=true
	menu.hide()
	var pages=[
		["Prin han","W A S D\tMergi\nMouse\tPrivești în jur\nE sau click\tInteracționezi\nEsc / J\tDeschizi jurnalul\nC ținut\tPrivești în spate\nM\tPornești sau oprești muzica"],
		["La masă","F sau click pe pachet\tÎntorci o carte\nSpațiu sau click pe teanc\tDai palma\n1 – 6 sau click pe ceașcă\tAlegi ceașca\nClick pe tarot\tInspectezi o carte\nEsc\tTe răzgândești"],
		["Jocuri și probe","Șah · click\tAlegi piesa și destinația\nȘah · Spațiu\tPrivești spre Răzvan\nBar · 1 – 9\tAlegi sticlele\nBar · ← / →\tSchimbi raftul\nBar · Enter\tComanzi\nF7 · F8 · F9\tZile și dueluri, finaluri, amețeală\nBar · Click dreapta\tAscunzi lista"],
		["Sala C1","W A S D\tTe miști\nShift\tAlergi fără limită\nC ținut\tPrivești în spate\nE sau click\tVerifici calculatorul\nSpațiu\tSari peste obstacole\nPC conectat\tDuel cu Matei\nEsc\tPauză sau ieșire din probă"],
		["Purcar contra lui Matei","A / D  ·  S\tTe miști  ·  Cobori\nSpațiu\tSari de două ori\nShift\tEschivă\nJ sau click stânga\tPumn rapid\nK sau click dreapta\tPalmă puternică\nW + K  ·  S + K\tUpercut  ·  Plonjon\nTab\tArăți comenzile în luptă"],
		["Hoia-Baciu","A · Spațiu\tSari gardul rupt din stânga\nW A S D\tMergi prin pădure\nMouse\tPrivești în jur\nE ținut\tÎl călăuzești pe Cipri\nC ținut\tPrivești în spate\nShift\tAlergi\nEsc\tPauză sau ieșire din probă"]]
	h.panel("Comenzi",h.binds.hints(tr(pages[n][1]),n==4),[[pages[(n+1)%pages.size()][0]+"   ›",controls.bind((n+1)%pages.size())],["Înapoi la setări",end_controls]],pages[n][0].to_upper()+"   ◆   %d / %d"%[n+1,pages.size()])
	var body=h.ui.get_node("Replici")
	body.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	body.tab_stops=PackedFloat32Array([229 if n==1 else 143])
	body.add_theme_constant_override("line_spacing",7)
	body.add_theme_font_size_override("font_size",16)
func end_controls():
	h.game_confirm=false
	h.dialog.hide()
	h.mode=guide_return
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
	b.position=Vector2(x+menu.size.x*.5-(292 if screen in COVERS else 454),y)
	b.size=Vector2(w,height)
	b.pivot_offset=b.size*.5
	row.append(b)
func point(b):
	if b.disabled or not row.has(b):return
	pick=row.find(b)
	for o in row:
		if screen in COVERS:
			o.add_theme_color_override("font_color",Color("fff3bc") if o==b else Color("122143"))
		else:
			o.get_node("Hartie").primary=o==b
			o.get_node("Hartie").queue_redraw()
			o.add_theme_color_override("font_color",IVORY if o==b else INK)
func page(which):
	if which=="journal":ink_time=0.
	h.binds.listening=0
	h.binds.note=""
	book_zones.clear()
	if which!=screen:page_fx.flip(which=="main" or screen in ["player","controls"])
	if screen=="player" and which!="player":
		h.songs=initial
		h.get_node("Muzica").stream_paused=false
		h.get_node("Ecou").stream_paused=false
		h.score(h.orchestra.ROOMS.cover[h.orchestra.cover])
	screen=which
	bg.texture=preload("res://Han/Cartea.png") if which in COVERS else EMPTY_PAGE
	row=[]
	for b in items.values():
		b.hide()
		b.add_theme_stylebox_override("normal",bare)
	for bar in knobs:bar.visible=which=="settings"
	for o in [top,bottom,sub]:o.hide()
	if which in COVERS:
		if which=="journal":journal_labels()
		var list=JOURNAL if which=="journal" else (MAIN if which=="main" else MORE)
		for k in list:place(items[k],0,293+row.size()*39,322,38)
	elif which=="bindings":
		binding_labels()
		for i in key_rows.size():place(items[key_rows[i]],-188,169+(i%8)*45,376,41)
		place(items.ResetTaste,-188,543,185,42)
		place(items.Inapoi,4,543,184,42)
	elif which=="settings":
		video_labels()
		place(items.Mod,-193,438,180,43)
		place(items.Ecran,0,438,196,43)
		place(items.Taste,-193,491,180,43)
		place(items.Comenzi,0,491,196,43)
		place(items.Inapoi,-118,544,236,42)
		place(items.Profil,0,141,372,35)
		for i in SETTINGS.size():place(items[SETTINGS[i]],0,177+36*i,372,35)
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
	leaf_no=floori(float(tracks)/LIST_ROWS)
	h.score(TRACKS[tracks])
	paused=true
	play_pause()
const LIST_ROWS=9
var leaf_no=0
var book_zones=[]
func record_at(i):
	tracks=i
	if shuffled:cursor_song=playlist.find(i)
	change(0)

func turn_list(step):
	leaf_no=posmod(leaf_no+step,ceili(float(TRACKS.size())/LIST_ROWS))
	h.cue("Hus",-15.,1.16)

func player_index():
	var x=size.x*.704
	var mouse=get_local_mouse_position()
	draw_set_transform(Vector2.ZERO)
	var bounds=Rect2(x-216,103,432,473)
	for j in [9.,5.,2.]:draw_rect(Rect2(bounds.position+Vector2(1,j),bounds.size),Color("220a0735"))
	draw_texture_rect_region(EMPTY_PAGE,bounds,Rect2(258,236,461,528))
	draw_rect(bounds.grow(-6),Color("95471d99"),false,1.3)
	for d in [-1,1]:
		stitch(x+d*172,143,6,WINE)
		draw_line(Vector2(x+d*161,143),Vector2(x+d*108,143),WINE,1.,true)
	script_text("Caiet de cântece",Vector2(x-155,151),310,22,INK)
	var base=leaf_no*LIST_ROWS
	for i in mini(LIST_ROWS,TRACKS.size()-base):
		var idx=base+i
		var r=Rect2(x-198,169+37*i,396,35)
		book_zones.append([r,record_at.bind(idx)])
		var current=idx==tracks
		var active=r.has_point(mouse)
		if current or active:draw_rect(r,WINE if current else Color("97352a21"))
		var y=r.position.y+23
		draw_string(serif,Vector2(x-190,y),"%02d"%(idx+1),HORIZONTAL_ALIGNMENT_CENTER,33,14,IVORY if current else WINE)
		var font=16
		while font>11 and serif.get_string_size(NAMES[idx],HORIZONTAL_ALIGNMENT_LEFT,-1,font).x>316:font-=1
		draw_string(serif,Vector2(x-146,y),NAMES[idx],HORIZONTAL_ALIGNMENT_LEFT,316,font,IVORY if current else INK)
		if current:
			for k in 3:
				var p=Vector2(x+176+5*k,y)
				draw_line(p,p+Vector2.UP*(8. if paused else 11.+6.*sin(time*8+k*2)),IVORY,2.)
		else:draw_line(Vector2(x-184,y+12),Vector2(x+184,y+12),Color("8846245b"),1.)
	for d in [-1,1]:
		var r=Rect2(x+d*112-45,513,90,42)
		book_zones.append([r,turn_list.bind(d)])
		var hot=r.has_point(mouse)
		if hot:draw_rect(r,WINE)
		script_text("‹" if d<0 else "›",r.position+Vector2(0,30),90,30,IVORY if hot else WINE)
	script_text("%d  /  %d"%[leaf_no+1,ceili(float(TRACKS.size())/LIST_ROWS)],Vector2(x-50,541),100,17,INK)

func session_tab():
	var x=size.x*.695
	var mail=screen=="more"
	if not h.data.seen and not mail:return
	var w=306.
	var r=Rect2(x-w*.5,550,w,76)
	var hot=r.has_point(get_local_mouse_position())
	var at=r.position
	var ink=IVORY if hot else INK
	var paper_shape=PackedVector2Array([at+Vector2(7,0),at+Vector2(w-10,0),r.end-Vector2(0,63),r.end-Vector2(3,8),r.end-Vector2(12,1),at+Vector2(9,76),at+Vector2(0,66),at+Vector2(1,11)])
	var uv=PackedVector2Array()
	for q in paper_shape:uv.append((Vector2(247,367)+q-at)/EMPTY_PAGE.get_size())
	for j in [7,4,2]:draw_colored_polygon(Transform2D(0.,Vector2(1,j))*paper_shape,Color("42161230"))
	draw_polygon(paper_shape,[WINE if hot else Color.WHITE],uv,EMPTY_PAGE)
	paper_shape.append(paper_shape[0])
	draw_polyline(paper_shape,Color("996637"),1.7,true)
	var day=mini(h.data.day,4)
	var who=["Matei","Robi","Nicu","Cipri","Bora"][day]
	var heading="Ziua %d   ·   %s"%[day+1,who]
	if h.data.day>=5:heading="După Bora"
	if h.data.lost:heading="Trezirea în beci"
	elif h.data.rest:heading="Odihnă înainte de "+who
	if mail:heading="Zile, vise și dueluri   ·   F7"
	script_text(heading,at+Vector2(8,30),w-16,18,ink)
	if mail:
		script_text("Alege o probă",at+Vector2(8,56),w-16,15,ink)
		book_zones.append([r,h.bar.test_menu])
	else:
		var col=IVORY if hot else WINE
		var coins="%d lei"%h.data.coins
		script_text("Nivel %d"%h.data.level,at+Vector2(7,56),85,15,col)
		script_text(coins,at+Vector2(w-95,56),90,15,col)
		for j in 5:
			var spot=Vector2(x+19*(j-2),at.y+51)
			stitch(spot.x,spot.y,6,col)
			if j>=h.data.day:stitch(spot.x,spot.y,4,WINE if hot else IVORY)
		book_zones.append([r,h.start.bind(false)])
	for dir in [-1,1]:
		stitch(x+dir*132,at.y+24,4,ink)
		draw_line(Vector2(x+dir*125,at.y+24),Vector2(x+dir*117,at.y+24),ink,1.3,true)

func bookmark():
	var x=size.x*.822
	var r=Rect2(x-49,16,98,72)
	var hot=r.has_point(get_local_mouse_position())
	book_zones.append([r,page.bind("player")])
	var y=96. if hot else 83.
	var pts=PackedVector2Array([Vector2(x-44,18),Vector2(x+44,14),Vector2(x+44,y),Vector2(x,y-10),Vector2(x-44,y+2),Vector2(x-44,18)])
	draw_colored_polygon(Transform2D(0.,Vector2(2,5))*pts,Color("42151177"))
	draw_colored_polygon(pts,Color("b73324") if hot else WINE)
	draw_polyline(pts,SILVER,1.4,true)
	for j in [-1,1]:
		draw_dashed_line(Vector2(x+39*j,21),Vector2(x+39*j,y-6),IVORY,1.,3.)
		stitch(x+20*j,34,2.7,SILVER)
	for j in [0,1]:
		var p=Vector2(x-7+j*12,43-j*3)
		draw_circle(p,3.8,IVORY)
		draw_line(p+Vector2(3,0),p+Vector2(3,-13),IVORY,2.,true)
	draw_line(Vector2(x-4,30),Vector2(x+8,27),IVORY,3.,true)
	script_text("Muzică",Vector2(x-39,64),78,15,IVORY)
	for v in [Vector2(.592,400),Vector2(.799,464),Vector2(.732,367)]:
		for j in 8:draw_circle(Vector2(size.x*v.x,v.y),6.+5*j,Color(1.,.62,.17,.037+.01*sin(time*3+v.y)))
	if h.motion==0:
		for j in 14:
			var u=fposmod(time*.29+j/14.,1.)
			draw_circle(Vector2(size.x*.752+sin(5*u)*11-25*u,115-68*u),4.+8.*u,Color(1.,.965,.88,.13*sin(PI*u)))

func nav(event):
	if screen=="journal" and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==lesson_key():
		h.lesson.open()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			for zone in book_zones:
				if zone[0].has_point(event.position):
					zone[1].call()
					return
		elif screen=="player" and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			turn_list(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
	if screen=="player" and event is InputEventKey and event.pressed and event.keycode in [KEY_LEFT,KEY_RIGHT]:
		turn_list(1 if event.keycode==KEY_RIGHT else -1)
		return
	if event.is_action_pressed("ui_cancel"):
		if screen!="main":back()
		return
	if event is InputEventKey and event.pressed:
		if screen=="settings" and event.keycode in [KEY_LEFT,KEY_RIGHT] and row[pick]==items.Profil:
			advance_preset(1 if event.keycode==KEY_RIGHT else -1)
			return
		if screen=="settings" and event.keycode in [KEY_LEFT,KEY_RIGHT] and str(row[pick].name) in SETTINGS:
			advance_option(str(row[pick].name),1 if event.keycode==KEY_RIGHT else -1)
			return
		if screen=="bindings" and event.keycode in [KEY_LEFT,KEY_RIGHT]:
			point(row[pick ^ (8 if pick<key_rows.size() else 1)])
			return
		if event.keycode in [KEY_UP,KEY_DOWN]:
			var step=1 if event.keycode==KEY_DOWN else -1
			for i in row.size():
				var j=posmod(pick+step*(i+1),row.size())
				if not row[j].disabled:
					point(row[j])
					break
		elif event.keycode in [KEY_ENTER,KEY_KP_ENTER] and not row[pick].disabled:row[pick].pressed.emit()
var table_filter:AudioEffectLowPassFilter
var room_hidden=false
func release_room():
	if room_hidden and is_inside_tree():
		get_viewport().disable_3d=false
		room_hidden=false

func _process(dt):
	var opaque=h.mode=="album" or (menu.visible and menu.modulate.a>=.999 and h.mode in ["menu","journal"])
	if opaque and not get_viewport().disable_3d:
		# The opaque book fills the viewport after the page turn.
		get_viewport().disable_3d=true
		room_hidden=true
	elif room_hidden and not opaque:
		release_room()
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
	if screen=="journal" and ink_time<1.:ink_time+=dt
	if screen=="player" and not paused and h.track_ending():change(1)
	if h.motion!=2:time+=dt
	cursor=float(pick) if h.motion==2 else lerpf(cursor,float(pick),1.-exp(-dt*26.))
	queue_redraw()
func script_text(msg,p,w,sz,col,face=null):
	draw_string(serif if not face else face,p,tr(msg),HORIZONTAL_ALIGNMENT_CENTER,w,sz,col)
func stitch(x,y,k,col):
	var a=Vector2(x,y)
	var b=Vector2(k,0)
	var c=Vector2(0,k)
	draw_colored_polygon([a-b,a-c,a+b,a+c],col)
func _draw():
	book_zones.clear()
	if screen=="bindings":
		draw_bindings()
		return
	if screen in COVERS:
		var x=size.x*.284
		for j in 80:
			var px=size.x*(.536+fposmod(j*.7773+.009*sin(time*.61+j),.337))
			var py=46.+fposmod(j*87.+time*(10.+j%34),449.)
			draw_circle(Vector2(px,py),.84+j%3*.55,Color(1.,.98,.97,.55+.26*cos(j+time*1.6)))
		if screen=="journal":journal_note()
		else:
			bookmark()
			session_tab()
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
				draw_string(serif,Vector2(-187,254+i*47),tr(["Volum general","Muzică","Efecte sonore","Voci"][i]),HORIZONTAL_ALIGNMENT_LEFT,169,18,INK)
				draw_string(serif,Vector2(146,254+i*47),str(levels[i])+"%",HORIZONTAL_ALIGNMENT_RIGHT,50,16,WINE)
			settings_leaf()
		else:
			var p=Vector2(0,309)
			draw_circle(p,83,INK)
			for j in 17:draw_arc(p,30+3*j,0,TAU,92,Color("3b4060"),1.,true)
			draw_circle(p,28,WINE)
			draw_circle(p,5,IVORY)
			for i in 2:
				var a=(time if not paused else 0)+PI*i
				for j in 22:draw_arc(p,32+j*2,a,a+.43,14,Color(1.,.8,.85,.18),1.)
			var title="%02d / %02d   ·   "%[tracks+1,NAMES.size()]+NAMES[tracks]
			var fs=18
			while fs>12 and serif.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>410:fs-=1
			script_text(title,Vector2(-205,428),410,fs,INK)
			player_index()
