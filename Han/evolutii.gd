extends Control

# HUD and choice logic. The three cards are printed into the table's materials.
const DESIGN = Vector2(1280,720)
const ART = "res://Tarot/Evolutii/"
const FRAME = [Rect2(77,0,550,940),Rect2(630,0,550,940)]
const COINS = Rect2(1055,990,184,184)
const RED_BUTTON = Rect2(215,991,824,194)
const SEAL = Rect2(20,958,185,272)
const BORA = 6
const GOLD = Color("ffc062")
const IVORY = Color("ffedc5")
const INK = Color("260e0b")
const WINE = Color("a6291c")
# Measured edges in the woodcut sheets. Six pairs per sheet, ordered by
# tarot ID, skipping Bora (its art is already part of the two frames).
const ROWS = [
	[0,398,769,1190], [0,396,765,1190], [0,393,772,1190],
	[0,396,779,1190], [0,390,772,1190]
]
var h

static func art_region(id:int,n:int):
	if id==BORA:return Rect2(111+553*n,102,479,551)
	var index=id-int(id>BORA)
	var rows=ROWS[floori(index/6.0)]
	var row=floori(index%6/2.0)
	return Rect2((index%2*2+n)*330.5+4,rows[row]+5,322,rows[row+1]-rows[row]-10)

static func active_print(id:int,path:int):
	var picture=AtlasTexture.new()
	var index=id-int(id>BORA)
	picture.atlas=load(ART+("pecete.png" if id==BORA else "simboluri%d.png"%floori(index/6.)))
	picture.region=art_region(id,path-1)
	return picture
var sheet:Control
var serif:Font
var stage
var previous_camera:Camera3D
var hud_was_visible:bool
var atlas:Texture2D
var symbol:Texture2D
var current:Texture2D
var browse:Array[Button] = []
var demo:Dictionary = {}
var starting_coins = 0
var tested = false
var entrance:Tween
var back:Button
var buy:Button
var preview_button:Button
var card_id = -1
var chosen = 0
var price = 0
var balance = 0
var motion = 1.0

func setup(game):
	h = game
	name = "Evolutii"
	z_index = 23
	hide()
	set_process(false)
	h.hud.get_parent().add_child(self)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR
	serif = h.velvet.serif
	atlas = load(ART+"pecete.png")
	var tex = AtlasTexture.new()
	tex.atlas = atlas
	tex.region = SEAL
	stage = preload("res://Han/masa_evolutii.gd").new()
	stage.setup(h,print_card,tex)
	sheet = Control.new()
	sheet.size = DESIGN
	add_child(sheet)
	sheet.draw.connect(paint)
	resized.connect(fit)
	fit()
	sheet.mouse_filter = MOUSE_FILTER_IGNORE
	back = button(Rect2(142,13,170,49),cancel)
	back.draw.connect(paint_back)
	buy = button(Rect2(439,602,402,75),confirm)
	buy.draw.connect(paint_buy)
	preview_button = button(Rect2(824,16,146,42),preview)
	preview_button.draw.connect(paint_preview_button)
	for direction in [-1,1]:
		var nav = button(Rect2(201 if direction<0 else 881,616,198,49),cycle.bind(direction))
		nav.draw.connect(paint_nav.bind(nav,direction))
		browse.append(nav)

func fit():
	var factor = minf(size.x/DESIGN.x,size.y/DESIGN.y)
	sheet.scale = Vector2.ONE*factor
	sheet.position = (size-DESIGN*factor)*0.5
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if stage.preview.active:
				var cup = stage.preview.hit(event.position)
				if cup>=0:stage.preview.replay(cup)
			elif not stage.ritual.active:
				var index = stage.hit(event.position)
				if index>=0:choose(index+1)
		elif event.button_index==MOUSE_BUTTON_RIGHT:cancel()
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			cycle(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		accept_event()

func button(area:Rect2,callback:Callable) -> Button:
	var b = Button.new()
	b.position = area.position
	b.size = area.size
	b.pivot_offset = area.size*0.5
	b.focus_mode = FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var empty = StyleBoxEmpty.new()
	for state in ["normal","pressed","hover","disabled","focus"]:
		b.add_theme_stylebox_override(state,empty)
	b.pressed.connect(callback)
	sheet.add_child(b)
	return b

func open(id:int,trial:Dictionary={}):
	if not visible:
		previous_camera = get_viewport().get_camera_3d()
		hud_was_visible = h.hud.visible
		h.hud.hide()
		stage.enter()
	demo = trial
	starting_coins = trial.get("coins",0)
	display_card(id)
	show()
	refresh()
	set_process(true)
	if entrance:entrance.kill()
	if motion>0.0:
		modulate.a = 0.0
		entrance = create_tween()
		entrance.tween_property(self,"modulate:a",1.0,0.18*motion)
	else:modulate.a = 1.0

func display_card(id:int):
	stage.clear_effects()
	card_id = id
	chosen = 0
	tested = false
	motion = [1.0,0.35,0.0][h.motion]
	current = load(h.R.art(id))
	symbol = null
	if id != BORA:
		var index = id-int(id>BORA)
		symbol = load(ART+"simboluri%d.png"%floori(index/6.0))
	price = h.Book.card_price(demo if demo else h.data,id)
	back.accessibility_name = tr("Înapoi")
	for nav in browse:nav.visible = not demo.is_empty()
	stage.deal(motion)

func reset_trial():
	demo.coins = starting_coins
	demo.card_levels[card_id] = 3
	demo.paths.erase(card_id)
	tested = false

func cycle(direction:int):
	if not demo or stage.ritual.active or stage.preview.active:return
	reset_trial()
	display_card(posmod(card_id+direction,demo.unlocked.size()))
	h.sound("carte",-12)
	refresh()

func dismiss():
	if not visible:return
	stage.clear_effects()
	for view in stage.prints:view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	stage.hide()
	if is_instance_valid(previous_camera):previous_camera.make_current()
	else:h.cam.make_current()
	h.hud.visible = hud_was_visible
	hide()
	set_process(false)
	demo = {}
	current = null
	symbol = null

func refresh():
	var state = demo if demo else h.data
	balance = state.coins
	var busy=stage.ritual.active
	var trying=stage.preview.active
	buy.visible=not busy
	for nav in browse:nav.visible=not demo.is_empty() and not busy and not trying
	preview_button.visible=not busy and not trying and chosen!=0
	preview_button.accessibility_name=tr("Probează")
	back.accessibility_name=tr("Sari") if busy else tr("Înapoi")
	back.queue_redraw()
	buy.disabled = busy or (not trying and not tested and (chosen==0 or not h.Book.can_evolve(state,card_id)))
	buy.mouse_default_cursor_shape = CURSOR_ARROW if buy.disabled else CURSOR_POINTING_HAND
	buy.accessibility_name = tr("Reia ritualul") if tested else tr("Evoluează")+" · %d lei"%price
	if trying:buy.accessibility_name=tr("Repetă proba")
	buy.queue_redraw()
	sheet.queue_redraw()

func choose(path:int):
	if chosen==path or not visible or stage.ritual.active:return
	var trying=stage.preview.active
	if trying:stage.preview.finish()
	if tested:reset_trial()
	chosen = path
	h.sound("carte",-9)
	stage.mark(path)
	if trying:stage.preview.start(card_id,chosen)
	refresh()

func preview():
	if not visible or h.mode!="evolution" or stage.ritual.active or chosen==0:return
	if stage.preview.active:stage.preview.replay(stage.preview.focus)
	else:stage.preview.start(card_id,chosen)
	refresh()

func finish_ritual():
	stage.ritual.finish()
	if not demo:
		h.forge(card_id)
		return
	stage.tick(0.,get_local_mouse_position())
	refresh()

func confirm():
	if not visible or h.mode!="evolution" or chosen==0 or stage.ritual.active:return
	if stage.preview.active:
		preview()
		return
	refresh()
	if buy.disabled:return
	if demo:
		if not tested:
			var spent = h.Book.take_path(demo,card_id,chosen)
			if not spent:return
			demo.coins -= spent
			tested = true
	elif not h.evolve_card(card_id,chosen,false):return
	# Save before the first frame. Skipping and re-entering cannot charge again.
	stage.ritual.start(h)
	refresh()

func cancel():
	if not visible or h.mode!="evolution":return
	if stage.ritual.active:
		finish_ritual()
		return
	if stage.preview.active:
		stage.preview.finish()
		stage.tick(0.,get_local_mouse_position())
		refresh()
		return
	h.sound("carte",-12)
	if demo:
		dismiss()
		h.mode = "vise"
		h.bar.test_menu()
		return
	h.forge(card_id)

func handle(e):
	if e.is_action_pressed("ui_cancel"):
		cancel()
	elif e.is_action_pressed("ui_left"):choose(1)
	elif e.is_action_pressed("ui_right"):choose(2)
	elif e.is_action_pressed("ui_accept"):confirm()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode if e.keycode else e.physical_keycode:
			KEY_1:choose(1)
			KEY_2:choose(2)
			KEY_TAB:choose(2 if chosen==1 else 1)
			KEY_P:preview()
			KEY_A,KEY_PAGEUP:cycle(-1)
			KEY_D,KEY_PAGEDOWN:cycle(1)
			KEY_F7:
				if demo:
					stage.clear_effects()
					cancel()
			_:return
	else:return
	get_viewport().set_input_as_handled()

func _process(delta):
	if h.mode!="evolution":
		dismiss()
		return
	if not demo and h.data.coins!=balance:refresh()
	stage.tick(delta,get_local_mouse_position())
	if stage.ritual.active and stage.ritual.seconds>=stage.ritual.LENGTH:
		finish_ritual()
		return
	if stage.preview.active:sheet.queue_redraw()
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if stage.hovered>=0 else CURSOR_ARROW

func plaque(fill:Color,edge:Color,radius:int) -> StyleBoxFlat:
	var p = StyleBoxFlat.new()
	p.bg_color = fill
	p.border_color = edge
	p.set_border_width_all(2)
	p.set_corner_radius_all(radius)
	return p

func text(g:Control,s:String,area:Rect2,px:int,color:Color=IVORY,wrap=false):
	var width = area.size.x
	var flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	var bounds:Vector2
	while true:
		bounds = serif.get_multiline_string_size(s,HORIZONTAL_ALIGNMENT_CENTER,width,px,-1,flags) if wrap else serif.get_string_size(s,HORIZONTAL_ALIGNMENT_CENTER,-1,px)
		if (bounds.x<=width and bounds.y<=area.size.y) or px<=12:break
		px -= 1
	var at = area.position + Vector2(0,roundf((area.size.y-bounds.y)*0.5+serif.get_ascent(px)))
	if wrap:g.draw_multiline_string(serif,at,s,HORIZONTAL_ALIGNMENT_CENTER,width,px,-1,color,flags)
	else:g.draw_string(serif,at,s,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

# Printed once per dealt card. Input is resolved on the moving 3D surfaces.
func print_card(b:Control,n:int):
	# A queued draw can arrive after Esc, once the original art was released.
	if not current:return
	if n==2:
		b.draw_style_box(plaque(Color("142128"),GOLD,12),Rect2(2,2,256,446))
		b.draw_texture_rect(current,Rect2(29,38,202,303),false)
		text(b,tr("RANG III"),Rect2(8,3,244,34),21,GOLD)
		text(b,h.Book.card_description(card_id,3),Rect2(11,345,238,93),18,IVORY,true)
		return
	b.draw_texture_rect_region(atlas,Rect2(Vector2.ZERO,b.size),FRAME[n])
	if symbol:
		var art_area = Rect2(21,46,270,303)
		var source = art_region(card_id,n)
		b.draw_texture_rect_region(symbol,art_area,source)
		b.draw_rect(art_area,GOLD,false,1.4)
		# Keep the medallion over the new art.
		b.draw_texture_rect_region(atlas,Rect2(119,1,74,60),Rect2(289+550*n,2,130,109))
	var name_area = Rect2(48,375,216,36)
	var desc_area = Rect2(51,414,210,59)
	text(b,h.L.name_for(card_id,n+1),name_area,28,INK)
	b.draw_line(Vector2(76,412),Vector2(236,412),Color("a55129"),1.0,true)
	text(b,h.L.detail(card_id,n+1),desc_area,17,INK,true)

func paint_nav(nav:Button,direction:int):
	var label = "‹   A   "+tr("Precedenta") if direction<0 else tr("Următoarea")+"   D   ›"
	nav.draw_style_box(wallet,Rect2(Vector2.ZERO,nav.size))
	text(nav,label,Rect2(8,0,182,49),18,GOLD if nav.is_hovered() else IVORY)

func paint_back():
	var tone = GOLD if back.is_hovered() else IVORY
	back.draw_style_box(plaque(Color("130f0a"),GOLD,8),Rect2(7,7,59,34))
	text(back,"Esc",Rect2(7,7,59,34),18,tone)
	text(back,tr("Sari") if stage.ritual.active else tr("Înapoi"),Rect2(72,3,95,41),21,tone)

func paint_preview_button():
	var b=preview_button
	b.draw_style_box(wallet,Rect2(Vector2.ZERO,b.size))
	text(b,tr("Probează")+"  ·  P",Rect2(5,2,136,38),18,GOLD if b.is_hovered() else IVORY)

func paint_buy():
	var tint = Color("a8a2a3") if buy.disabled else Color(1.35,1.28,1.2) if buy.is_hovered() else Color.WHITE
	buy.draw_texture_rect_region(atlas,Rect2(Vector2.ZERO,buy.size),RED_BUTTON,tint)
	if stage.preview.active:
		text(buy,tr("Repetă proba")+"  ·  P",Rect2(70,9,262,54),22)
		return
	if tested:
		text(buy,tr("Reia ritualul"),Rect2(70,9,262,54),24,IVORY*tint)
		return
	text(buy,tr("Evoluează"),Rect2(69,10,145,54),25,IVORY*tint)
	buy.draw_texture_rect_region(atlas,Rect2(217,21,34,34),COINS,tint)
	text(buy,"%d lei"%price,Rect2(251,10,80,54),23,IVORY*tint)

func paint_preview():
	var board=stage.preview
	var sample=board.state
	text(sheet,h.L.name_for(card_id,chosen)+"   ·   IV",Rect2(321,10,638,53),32,GOLD)
	sheet.draw_style_box(wallet,Rect2(421,82,682,42))
	text(sheet,h.L.detail(card_id,chosen),Rect2(432,82,660,42),19)
	for i in 6:
		var pos=(board.point(i)-sheet.position)/sheet.scale+Vector2(0,65)
		var amount=sample.FIRST[i]
		var end=sample.doses[i] if board.reached(i) else amount
		var label=str(amount)
		if end<0:label="×"
		elif end!=amount:label+=" → "+str(end)
		elif i in sample.known and board.reached(i):label="✦  "+label
		elif i==sample.forced and board.reached(i):label+=" + "+str(sample.gift_strength)
		var color=GOLD if i in sample.targets or i in sample.known or stage.hovered==i else IVORY
		if end>amount:color=Color("baff60")
		if end<amount:color=Color("76e9ff")
		var area=Rect2(pos-Vector2(49,16),Vector2(98,32))
		sheet.draw_style_box(wallet,area)
		text(sheet,label,area,19,color)
	var result=sample.summary()
	if not result:result=tr("Alege o ceașcă pentru a schimba ținta.") if sample.targets else tr("Probă pe șase cești")
	sheet.draw_style_box(wallet,Rect2(418,544,688,44))
	text(sheet,result,Rect2(427,544,670,44),20,IVORY)
	text(sheet,tr("Probă gratuită   ·   ← / → schimbă ramura   ·   Esc revine la alegere"),Rect2(153,677,974,32),17,GOLD)

func paint():
	sheet.draw_style_box(top_band,Rect2(-1400,-120,4100,191))
	sheet.draw_style_box(top_band,Rect2(-1400,610,4100,250))
	if stage.preview.active:
		paint_preview()
		return
	if stage.ritual.active:
		text(sheet,tr("Ritualul evoluției"),Rect2(349,11,582,52),33)
		text(sheet,h.L.name_for(card_id,chosen)+"   ·   IV",Rect2(300,631,680,56),32,GOLD)
		return
	text(sheet,tr("Alege o evoluție"),Rect2(349,11,582,52),33)
	if not preview_button.visible:
		for side in [-1,1]:embroidery(Vector2(640+side*206,36),side)
	sheet.draw_style_box(wallet,Rect2(1002,21,133,34))
	sheet.draw_texture_rect_region(atlas,Rect2(974,14,48,48),COINS)
	text(sheet,"%d lei"%balance,Rect2(1020,19,109,38),22)
	var minimum = maxi(0,h.Book.min_value(card_id,4)-(0 if demo else h.power(8)))
	text(sheet,tr("RANG IV")+"   ·   "+tr("Alcool minim %d")%minimum,Rect2(451,574,378,30),16,GOLD)
	var hint = tr("Alegerea e definitivă în această serie.")
	if demo:
		hint = "F7   ·   %02d / %02d   ·   "%[card_id+1,demo.unlocked.size()]+tr("Fără salvare")
		if tested:hint += "   ·   "+h.L.name_for(card_id,chosen)+" IV   (−%d lei)"%price
	elif h.data.level<h.Book.EVOLUTION_LEVEL:hint = tr("Rangul IV se deschide la nivelul %d.")%h.Book.EVOLUTION_LEVEL+"   ·   "+h.xp_progress()
	elif balance<price:hint = tr("Îți mai lipsesc %d lei.")%(price-balance)
	elif h.data.level<h.Book.MAX_LEVEL:hint+="   ·   +%d XP"%h.Book.XP_CARD
	elif chosen==0:hint = tr("Alege o carte pentru a continua.")
	text(sheet,hint,Rect2(211,677,858,32),17,IVORY if chosen and not buy.disabled else GOLD)

var wallet = plaque(Color("180f09"),Color("dd9540"),10)
var top_band = plaque(Color("110c08b3"),Color("995a3279"),1)

func diamond(p:Vector2,r:float,c:Color):
	sheet.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func embroidery(p:Vector2,side:int):
	for x in [-1,1]:
		for y in [-1,1]:
			diamond(p+Vector2(x*6,y*6),6,WINE)
			diamond(p+Vector2(x*11,y*11),3,GOLD)
		diamond(p+Vector2(x*14,0),4,Color("d14821"))
		diamond(p+Vector2(0,x*14),4,Color("d14821"))
	diamond(p,4,GOLD)
	for i in 4:
		var a = p+Vector2(side*(23+10*i),0)
		for y in [-1,1]:
			var v = Vector2(side*9,y*(7-i))
			sheet.draw_colored_polygon([a,a+v*0.5+Vector2(0,3),a+v,a+v*0.5-Vector2(0,3)],GOLD)
	sheet.draw_line(p+Vector2(22*side,0),p+Vector2(62*side,0),GOLD,1.5,true)
