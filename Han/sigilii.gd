extends Control

# HUD in logical viewport units. Everything here is non-interactive.
const HAND=preload("res://Han/Palma.png")
const CAST=preload("res://Han/Gesturi/Aruncare.png")
const WREATH=preload("res://Han/Gesturi/Cununa.png")
const POWERS=[preload("res://Han/Gesturi/Straja.png"),preload("res://Han/Gesturi/Somes.png")]
# The painted rows aren't an exact grid. Keep the hammer base and the stag's antlers anchored.
const POWER_ROWS=[[0,361,711,1086],[0,335,667,1086]]
const SEALS=preload("res://Han/Peceti.png")
const BACK=preload("res://Tarot/00-verso.png")
const IVORY=Color("fff3fa")
const GOLD=Color("f6c882")
const INK=Color("1f100ef4")
const TONES=[Color("ff643a"),Color("7becac"),Color("ffb549"),Color("dc83ff"),Color("5af4be"),Color("82ddff"),Color("d4ff75"),Color("4df4ea")]
const TITLES=["Nicovala","Paza lui Lupu","Felinarul","Asul negru","Potirul","Cheia de gheață","Sigiliul lui Cipri","Curentul Someșului"]
var h
var hand_home:Vector2
var paper_stage
var discard_size=0
var discard_art=[]
var brush_sound=false

func paper_tick():
	var enhanced=visible and h.lighting.quality>=2 and h.motion==0
	var riffle=enhanced and h.cards.visible and h.split_time>=0. and h.split_time<h.war.DEAL_AT and h.war.left_used.size()==53
	var casting=enhanced and flight!=null and h.t-launched>.31
	if not (casting or riffle):
		if paper_stage and paper_stage.active:paper_stage.rest()
		return
	if not paper_stage:
		paper_stage=preload("res://Han/tarot_viu.gd").new()
		add_child(paper_stage)
	if casting:
		if paper_stage.active!="cast":paper_stage.prepare_art(h,flying_id,flight,gilded)
		paper_stage.burn(clampf((h.t-launched-.4)/.72,0.,1.))
	else:paper_stage.shuffle(h.war,h.split_time,BACK)
var seals=[]
var press=-10.
var strike_time=-10.
var sign_time=-10.
var won=true
var text=""
var action=0
var seal_card:Texture2D
var who=0
var impact_type=""
var serif
var sans
var gleam:OmniLight3D
var last_frame=-1
var count=0
var display_bars=[0.,0.]
var offer_choices=[]
var brief=""
var showing_offer=false
var banner_start=0.

func setup(game):
	h=game
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hand_home=h.cards.get_node("Pachet").position
	mouse_filter=MOUSE_FILTER_IGNORE
	h.hud.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index=2
	serif=h.column.get_node("Titlu").get_theme_font("font")
	sans=h.ui.get_node("Replici").get_theme_font("font")
	gleam=OmniLight3D.new()
	h.arena.add_child(gleam)
	build_packs()
	gleam.position=Vector3(.32,1.29,.21)
	gleam.omni_range=2.7
	gleam.light_energy=0.
	for card in h.cards_in_play:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://Han/abur.gdshader")
		card.material=mat
	for i in 6:
		var cut=AtlasTexture.new()
		cut.atlas=SEALS
		cut.region=cell(SEALS,i)
		seals.append(cut)
	var crest=AtlasTexture.new()
	crest.atlas=preload("res://Tarot/23-cerb.png")
	crest.region=Rect2(77,127,870,870)
	seals.append(crest)
	var river=AtlasTexture.new()
	river.atlas=preload("res://Tarot/24-somes.png")
	river.region=Rect2(105,50,815,815)
	seals.append(river)
	# Keep the real focusable buttons as hit targets.
	material=ShaderMaterial.new()
	material.shader=preload("res://Han/chenar.gdshader")
	book_font.font_names=["Georgia","DejaVu Serif","serif"]
	book_font.font_weight=700
	prepare_strips()
	h.cards.get_node("Pista").add_theme_stylebox_override("panel",hud_paper(false))
	var txt=h.cards.get_node("Pista/Regula")
	txt.add_theme_color_override("font_color",NAVY)
	txt.add_theme_font_override("font",serif)
	txt.add_theme_constant_override("outline_size",0)
	txt.add_theme_font_size_override("font_size",16)
	var rep=h.hud.get_node("Replica")
	rep.position=Vector2(363,91)
	rep.size=Vector2(554,46)
	for i in 6:
		var action_btn=Button.new()
		add_child(action_btn)
		action_btn.position=Vector2(956,412+i*68)
		action_btn.size=Vector2(273,58)
		action_btn.pressed.connect(accept.bind(i))
		action_btn.mouse_entered.connect(func():h.sound("carte",-18))
		action_btn.self_modulate.a=0.
		action_btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		action_btn.add_theme_font_override("font",serif)
		action_btn.add_theme_font_size_override("font_size",18)
		for state in ["normal","pressed","hover","disabled","focus"]:
			action_btn.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		action_btn.add_theme_color_override("font_color",Color("ffebc4"))
		action_btn.hide()
		offer_choices.append(action_btn)
	for b in h.buttons:
		b.add_theme_font_size_override("font_size",17)
	for b in h.sortiment.get_children():
		var s=StyleBoxFlat.new()
		s.bg_color=INK
		s.set_corner_radius_all(7)
		s.border_color=GOLD
		s.border_width_top=2
		s.shadow_size=4
		b.add_theme_stylebox_override("normal",s)

func icon(id):return seals[id]
func cell(tex,i):
	var s=Vector2(tex.get_width()/3.,tex.get_height()/2.)
	return Rect2(Vector2(i%3,floori(i/3.))*s,s)

func dealt():press=h.t
func impact(ok,kind):
	won=ok
	impact_type=kind
	strike_time=h.t
	count=h.war.previous.size()
func burst(title,kind):
	text=title
	sign_time=h.t
	action=kind
	seal_card=flight if kind==3 else null
	who=h.seats[0]
	if kind<3:
		if kind==0:h.gesture(h.actor,["palma","ras","gest","ruga","servire","cheie","palma","palma"][who])
		else:h.gesture(h.actor,["nervi","gest","ras","ruga","servire","cheie","gest","nervi"][who])
		h.sound(["Poc","Relicva4","Relicva3","Descantec","ceasca","cheie","Gheata","Gheata"][who],-9)
	gleam.light_color=TONES[who] if kind!=3 else Color("50ffee")

func offer(body):
	brief=body
	showing_offer=true
	banner_start=h.t
	h.dialog.hide()
	h.theatre.hide()
	for i in 6:
		var b=offer_choices[i]
		b.visible=i<h.choices.size()
		if b.visible:
			b.text=""
			b.accessibility_name=tr(h.buttons[i].text)
			b.disabled=h.buttons[i].disabled
	queue_redraw()

func accept(i):
	if showing_offer and h.mode=="dialog" and h.t-banner_start>.18:
		h.select(i)

func dismiss():
	showing_offer=false
	for b in offer_choices:b.hide()

const BORDER=preload("res://Han/ChenarMic.png")
const PICTURES=preload("res://Han/Probe.png")
const SHORT=["Pereche sau 7 – A – 7","−100 ms la palmă","Tărie ×2","Ambele limite −8","Artesia −%d","Artesia −%d   ·   Restul +3","Artesia −%d   ·   Restul 15","+1 leu pe secundă rămasă","Tărie +5","Tărie +9","Doar perechi consecutive","Tărie ×3"]
func parchment(pts,uv,tint=Color.WHITE):
	var uvs=PackedVector2Array()
	for p in uv:uvs.append(p/BORDER.get_size())
	draw_polygon(pts,[tint],uvs,BORDER)

func paint_offer():
	var result=h.phase=="recap"
	var id=h.challenge_id
	var u=smoothstep(.0,.32,h.t-banner_start) if h.motion==0 else 1.
	var x=size.x-195.
	draw_set_transform(Vector2(x+176.*(1.-u),263+16*(1.-u)),-.089+.24*(1.-u))
	var pts=PackedVector2Array([Vector2(-137,-116),Vector2(-128,-130),Vector2(123,-130),Vector2(137,-116),Vector2(137,118),Vector2(123,130),Vector2(-122,130),Vector2(-137,116)])
	draw_colored_polygon(pts,Color("200f0aaf"))
	parchment(pts,[Vector2(715,659),Vector2(726,646),Vector2(904,628),Vector2(918,640),Vector2(941,811),Vector2(928,824),Vector2(749,841),Vector2(735,831)])
	var scene=11 if result else id
	var square=PICTURES.get_width()/4.
	if result and h.recap_draws:
		for j in h.recap_draws.size():
			var offset=(j-(h.recap_draws.size()-1)*.5)*79
			draw_texture_rect(h.recap_draws[j],Rect2(offset-36,-123,72,109),false)
	else:
		draw_texture_rect_region(PICTURES,Rect2(-94,-129,188,121),Rect2((scene%4)*square,(scene/4)*square,square,square))
	var title=tr(("Mâna %d"%h.duel_no) if result else h.R.TESTS[id])
	if result and h.recap_cups:title=h.recap_cups
	var effect=brief if result else SHORT[id]
	if not result and id in h.R.WATER:effect=effect%(h.R.WATER[id]+h.power(7))
	var prize=tr(h.recap_gift) if result else h.bilan.offer()
	label(title,Vector2(-131,18),262,fit_font(title,249,23),INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_line(Vector2(-117,31),Vector2(117,31),Color("9d3e28"),1.25,true)
	diamond(Vector2(0,31),3,Color("9d3e28"))
	label(effect,Vector2(-130,57),260,fit_font(tr(effect),244,19),INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	var lines=prize.split("\n")
	for j in lines.size():
		var sz=fit_font(lines[j],221,[22,17,14][mini(2,lines.size()-1)])
		var y=97+(j-(lines.size()-1)*.5)*(21 if lines.size()<3 else 16)
		label(lines[j],Vector2(-112,y),224,sz,Color("901d12"),HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_set_transform(Vector2.ZERO)
	for i in h.choices.size():
		var b=offer_choices[i]
		var active=b.is_hovered() or b.has_focus()
		var p=Vector2(x-134.,409.+65.*i)
		b.position=p
		draw_set_transform(p+b.size*.5,0.,Vector2.ONE*(1.042 if active and not b.disabled else 1.))
		var rect=PackedVector2Array()
		var uv=PackedVector2Array()
		for q in 2:
			for j in 17:
				var a=(j/16.+q-.5)*PI
				rect.append(Vector2(106*(1-2*q)+29*cos(a),29*sin(a)))
				uv.append(Vector2(839+85*(1-2*q)+21*cos(a),(862 if i==0 else 911)+20*sin(a)))
		parchment(rect,uv,Color(.64,.62,.56) if b.disabled else (Color(1.16,1.12,1.11) if active else Color.WHITE))
		label(h.buttons[i].text,Vector2(-104,8),208,23 if not i else 20,Color("ffeabe") if not i else INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
		draw_set_transform(Vector2.ZERO)
	# Resolve the nearest cup or sample, then keep the caption clear of both rows.
	if result or u<1.:return
	var pointer=get_local_mouse_position()
	var nearest=-1
	var radius=37.
	var center=Vector2.ZERO
	var bottom=0.
	for i in h.table_ids.size():
		var at=h.cam.unproject_position(h.tray[i].global_position)
		bottom=maxf(bottom,at.y)
		var dist=pointer.distance_to(at)
		if h.samples[i].visible:
			var base=h.samples[i].global_position
			var segment=Geometry2D.get_closest_point_to_segment(pointer,h.cam.unproject_position(base),h.cam.unproject_position(base+Vector3.UP*.097))
			dist=minf(dist,pointer.distance_to(segment)+13.)
		if dist<radius:
			nearest=i
			radius=dist
			center=at
	if nearest<0:return
	var drink=h.DRINKS[h.table_ids[nearest]]+"   +"+str(h.doses[nearest])
	if nearest==h.pending_water:drink="Artesia la acceptare"
	draw_arc(center+Vector2(0,8),32.,.19,PI-.19,25,Color("ffdc86"),2.5,true)
	var spot=Vector2(clampf(center.x,147.,size.x-504.),minf(size.y-38,bottom+78))
	draw_set_transform(spot)
	var shape=PackedVector2Array([Vector2(-126,0),Vector2(-111,-22),Vector2(111,-22),Vector2(126,0),Vector2(111,22),Vector2(-111,22)])
	parchment(shape,[Vector2(732,911),Vector2(750,891),Vector2(928,891),Vector2(945,911),Vector2(928,931),Vector2(750,931)])
	label(drink,Vector2(-106,6),212,16,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_set_transform(Vector2.ZERO)

func _process(dt):
	if not is_instance_valid(h):return
	if showing_offer and (h.phase not in ["offer","recap"] or h.mode!="dialog" or h.dialog.visible):dismiss()
	var duel=(h.game_view or showing_offer or (h.phase in ["offer","peek","empty"] and not h.cinematic)) and h.mode not in ["film","result","walk","intro","menu"] and not h.menu.visible
	var fade=clampf(1.-(h.t-sign_time)*1.13,0.,1.)
	gleam.light_energy=1.1*fade*fade if duel and h.motion<2 else 0.
	for bar in [h.meter,h.hud.get_node("Masuri"),h.player_badge]:
		bar.modulate.a=0. if duel else 1.
	if h.cards.visible:
		# The war pile is awarded before the hand animation ends. Keep the
		# displayed cards moving until they are actually taken off screen.
		var drunk=card_pressure()
		for i in h.cards_in_play.size():
			var c=h.cards_in_play[i]
			if not c.visible:continue
			var wave=h.t*2.5+.81*sin(h.t*1.37)
			if h.t-c.get_meta("thrown",0.)>.2:
				var home=c.get_meta("landed",c.position)
				var dx=sin(wave)*35.+12.*sin(wave*1.62+i*.74)
				var dy=cos(h.t*1.88)*18.+8.*sin(wave+i*.63)
				c.position=home+drunk*Vector2(dx,dy)
				c.rotation=c.get_meta("tilt",0.)+drunk*(.136*sin(wave+i*.29)+.046*sin(h.t*5.7))
			c.self_modulate=Color(1.,1.-.093*drunk,1.-.13*drunk)
			if c.material:
				c.material.set_shader_parameter("strength",drunk)
				c.material.set_shader_parameter("mix_a",h.mix_a)
				c.material.set_shader_parameter("mix_b",h.mix_b)
				c.material.set_shader_parameter("mix_c",h.mix_c)
	for j in 2:
		display_bars[j]=lerpf(display_bars[j],float(h.me if j==0 else h.rival)/maxf(1.,h.own_cap if j==0 else h.cap),1.-exp(-dt*12.))
	var finish=finish_time()
	var closing=finish>=0. and finish<1.62
	if not closing and not discard_art.is_empty():discard_art.clear()
	if closing and not brush_sound and h.lighting.quality>=2 and h.motion==0 and finish>=h.gestures.CONTACT[h.seats[0]]:
		brush_sound=true
		h.cue("Carton",-9.,.76)
	visible=duel or closing
	if closing:gleam.light_energy=1.38*sin(PI*finish/1.62) if h.motion<2 else 0.
	var grip=h.cards.get_node("Pachet")
	grip.position=hand_home+tremble()+h.leisure.jerk()
	var drop=h.t-h.gestures.slip_at
	if h.mode=="slap" and drop>=0. and drop<1.17 and h.motion<2:
		grip.position+=Vector2(24,41)*sin(PI*drop/1.17)
	paper_tick()
	packs_tick(duel and h.game_view and not h.quick_cup)
	if visible:queue_redraw()

func label(s,p,w,sz,col,align=HORIZONTAL_ALIGNMENT_CENTER,font=null):
	draw_string(font if font else sans,p,tr(str(s)),align,w,sz,col)
func poly(a,col):
	draw_colored_polygon(PackedVector2Array(a),col)
func diamond(p,r,col):
	if r<.45 or col.a<.004:return
	poly([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r],col)
func strip(a,b,col):
	var d=Vector2(15,0)
	var pts=PackedVector2Array([a+d,Vector2(b.x,a.y),b-d,Vector2(a.x,b.y),a+d])
	draw_colored_polygon(pts,col)
	draw_polyline(pts,Color("b67548"),1.6,true)

const NAVY=Color("14254a")
const PAPER=Color("ffe2b7")
func hud_paper(lit):
	var style=StyleBoxFlat.new()
	style.bg_color=Color("fff1cb") if lit else PAPER
	style.set_corner_radius_all(15)
	style.set_border_width_all(2)
	style.border_color=Color("a14b2d" if lit else "ac7042")
	style.shadow_size=5
	style.shadow_color=Color(0,0,0,.34)
	return style

const ATLAS=preload("res://Han/Album.png")
var book_font=SystemFont.new()
const INK_BLUE=Color("11142c")
# The ink contours and atlas UVs never change during a duel.
const STRIPS=[
	[Vector2(33,698),Vector2(55,681),Vector2(132,684),Vector2(184,686),Vector2(225,683),Vector2(271,684),Vector2(322,684),Vector2(382,682),Vector2(392,694),Vector2(393,730),Vector2(387,758),Vector2(370,766),Vector2(306,766),Vector2(273,762),Vector2(160,768),Vector2(96,766),Vector2(56,770),Vector2(42,764),Vector2(35,749),Vector2(30,727)],
	[Vector2(791,695),Vector2(805,683),Vector2(872,682),Vector2(960,687),Vector2(1011,684),Vector2(1058,686),Vector2(1127,682),Vector2(1146,700),Vector2(1150,734),Vector2(1143,766),Vector2(1107,771),Vector2(1061,765),Vector2(999,766),Vector2(895,765),Vector2(821,769),Vector2(797,760),Vector2(785,744),Vector2(784,717)],
	[Vector2(440,695),Vector2(455,681),Vector2(512,681),Vector2(571,682),Vector2(622,681),Vector2(731,681),Vector2(741,693),Vector2(742,726),Vector2(732,750),Vector2(659,749),Vector2(572,751),Vector2(514,748),Vector2(455,750),Vector2(435,728)]
]
var strip_meshes=[]
var text_sizes={}

func prepare_strips():
	for points in STRIPS:
		var coords=PackedVector2Array()
		for p in points:coords.append(p/Vector2(1182.,1330.))
		strip_meshes.append([PackedVector2Array(points),PackedColorArray([Color.WHITE]),coords])

func score_size(caption,width,point_size):
	# A fixed number of slots even when the score keeps growing.
	var slot=text_sizes.get(width)
	if slot==null or slot[0]!=caption:
		slot=[caption,fit_font(caption,width,point_size)]
		text_sizes[width]=slot
	return slot[1]

func fit_font(caption,width,point_size):
	while point_size>11 and book_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size).x>width:
		point_size-=1
	return point_size

func titles():
	var dx=(size.x-1280.)*.5
	var sc=Vector2.ONE*1.0829
	material.set_shader_parameter("fill",Vector2(display_bars[0],display_bars[1]))
	draw_set_transform(Vector2(dx,-665.*sc.y),0.,sc)
	for strip in strip_meshes:draw_polygon(strip[0],strip[1],strip[2],ATLAS)
	# The original parchment has the Romanian pronoun painted on it.
	if TranslationServer.get_locale()=="en":
		draw_texture_rect_region(ATLAS,Rect2(79,689,112,43),Rect2(204,693,104,39))
		label("Tu",Vector2(76,722),115,34,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	var my_score="%d/%d"%[h.me,h.own_cap]
	var their_score="%d/%d"%[h.rival,h.cap]
	label(my_score,Vector2(200,722),140,score_size(my_score,137,29),INK_BLUE,HORIZONTAL_ALIGNMENT_RIGHT,book_font)
	var rival_name=h.short_name()
	label(rival_name,Vector2(837,724),137,score_size(rival_name,134,35),INK_BLUE,HORIZONTAL_ALIGNMENT_LEFT,book_font)
	label(their_score,Vector2(979,723),122,score_size(their_score,119,29),Color("471416"),HORIZONTAL_ALIGNMENT_RIGHT,book_font)
	label("Ziua "+str(mini(h.ORDER.size(),h.current_day()+1)),Vector2(478,712),98,25,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	var money=str(h.data.coins)+" lei"
	label(money,Vector2(609,712),102,25 if money.length()<7 else 20,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	label("Tarot %d/%d"%[h.hand.size(),h.data.slots],Vector2(536,743),114,20,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_set_transform(Vector2.ZERO)

func card_pressure():
	# Horizontal card drift and ghosting use drink strength, even with camera bob off.
	return h.rolls*smoothstep(.12,1.,h.rolls)*.76

func stack_at(p,n,tilt,show_count=true):
	var k=card_pressure()
	var beat=h.t*2.29+signf(tilt)*1.46
	p+=Vector2(19.*sin(beat),14.*sin(beat*1.4))*k
	draw_set_transform(p,tilt+.102*k*cos(beat))
	for i in range(0,n,2):
		draw_rect(Rect2(-33,-39-i*.61,66,92),Color("ffe7e5") if i%4==0 else Color("905065"))
	if n>0:draw_texture_rect(BACK,Rect2(-34,-43-n*.61,68,94),false)
	draw_set_transform(Vector2.ZERO)
	if show_count:stack_count(p,n)

func stack_count(p,n):
	diamond(p+Vector2(0,44),22,GOLD)
	diamond(p+Vector2(0,44),20,INK)
	label(n,p+Vector2(-28,50),56,16,IVORY)

# All visual and sound cues use the same timeline as the physical stacks.
func shuffle_sound(old:float,now:float):
	var w=h.war
	if old==0.:h.cue("Carton",-12.,.81)
	if old<w.WEAVE_END and now>=w.CUT_END:
		var step=(w.WEAVE_END-w.CUT_END)/6.
		var i=floori((now-w.CUT_END)/step)
		if i<6 and i>floori((old-w.CUT_END)/step):
			h.cue("carte",-18.+i*.65,1.08+i*.063)
	if old<w.WEAVE_END and now>=w.WEAVE_END:h.cue("Carton",-10.,.79)
	var n=w.released(now)
	if n>0 and ((n-1)>>3)>((w.released(old)-1)>>3):h.cue("carte",-15.,1.16+.11*sin(n))
	if w.landed(old)<52 and w.landed(now)==52:h.cue("Carton",-15.,1.09)

func packet(p:Vector2,n:int,angle:float,zoom:float):
	if n<=0:return
	draw_set_transform(p,angle,Vector2.ONE*zoom)
	var depth=n*.47
	draw_rect(Rect2(-33,-39,70,95),Color(0,0,0,.33))
	draw_rect(Rect2(-34,-46,68,94),INK)
	draw_rect(Rect2(-33,40-depth,66,7+depth),Color("c49b71"))
	for j in range(0,n,3):
		draw_line(Vector2(-33,46.-j*.47),Vector2(33,46.-j*.47),Color("fce6bd"),.76)
	draw_texture_rect(BACK,Rect2(-34,-47-depth,68,94),false)

func weave_cards(origin:Vector2,u:float):
	var w=h.war
	var normal=h.motion==0
	var spread=smoothstep(.0,w.CUT_END,u)
	var drop=clampf((u-w.CUT_END)/(w.WEAVE_END-w.CUT_END),0.,1.)
	var tap=sin(PI*smoothstep(w.WEAVE_END,w.DEAL_AT,u))
	var distance=(114. if normal else 68.)*spread*(1.-.52*drop)
	var zoom=1.+(.38 if normal else .12)*spread*(1.-smoothstep(w.WEAVE_END,w.DEAL_AT,u))
	var dealt=mini(52,int(drop*52.))
	var l=w.left_used[dealt]
	var left=w.cut-l
	var right=52-w.cut-dealt+l
	var bank=(.21 if normal else .04)*spread*(1.-drop)
	var y=-(16.+11.*sin(PI*drop))*spread if normal else 0.
	var a=origin+Vector2(-distance,y)
	var b=origin+Vector2(distance,y-12.*(1.-spread))
	packet(a,left,-bank,zoom)
	packet(b,right,bank,zoom)
	packet(origin+Vector2(0,5.*tap),dealt,.035*tap,zoom)
	if normal and drop>0. and drop<1.:
		# Follow the packet from which each of the next five cards actually falls.
		for i in range(mini(51,dealt+4),dealt-1,-1):
			var side=-1. if w.left_used[i+1]>w.left_used[i] else 1.
			var f=clampf((i+1.-drop*52.)*.2,0.,1.)
			var rise=sin(f*PI)
			var pos=origin.lerp(a if side<0 else b,f)
			pos.y-=rise*23.+zoom*.47*dealt*(1.-f)
			draw_set_transform(pos,side*(bank*f+.14*rise),Vector2(zoom,zoom*(1.-.25*rise)))
			draw_texture_rect(BACK,Rect2(-34,-47,68,94),false)
	draw_set_transform(Vector2.ZERO)

func flying_cards():
	var u=h.split_time
	var w=h.war
	var mid=size.x*.5
	var origin=Vector2(mid,463)
	var off=h.motion==2
	var arrived=w.landed(u)
	var sent=arrived if off else w.released(u)
	var a=Vector2(mid-480,263)
	var b=Vector2(mid+480,263)
	if u<w.DEAL_AT and not off and w.left_used.size()==53:
		if paper_stage and paper_stage.active=="deal":
			draw_texture(paper_stage.get_texture(),origin-Vector2(222,222))
		else:weave_cards(origin,u)
		return
	stack_at(a,w.side_count(0,arrived),-.097,false)
	stack_at(b,w.side_count(1,arrived),.097,false)
	packet(origin,52-sent,0.,1.)
	if not off:
		for i in range(arrived,sent):
			var p=clampf((u-w.DEAL_AT-w.INTERVAL*i)/w.FLIGHT,0.,1.)
			var side=-1. if (i+w.leader)%2==0 else 1.
			var dest=a if side<0 else b
			var height=sin(PI*p)
			var arc=height if h.motion==0 else 0.
			var pos=origin.lerp(dest,p*(1.38-.38*p))
			pos.y+=arc*(38.+6.*sin(i*1.7))-lerpf((52-i)*.47,float(i>>1)*.61,p)
			var tilt=side*(p*.097+arc*(.26+.066*sin(i)))
			draw_set_transform(pos+Vector2(1.,4.+12.*arc),tilt)
			draw_rect(Rect2(-34,-47,68,94),Color(0.,0.,0.,.20))
			draw_set_transform(pos,tilt,Vector2(1.+.045*arc,1.-.12*arc))
			draw_texture_rect(BACK,Rect2(-34,-47,68,94),false)
	draw_set_transform(Vector2.ZERO)
	stack_count(a,w.side_count(0,arrived))
	stack_count(b,w.side_count(1,arrived))

func hand(index,dest,s,alpha=1.):
	var r=cell(HAND,index)
	draw_texture_rect_region(HAND,Rect2(dest,Vector2.ONE*s),r,Color(1,1,1,alpha))

var sip_at=-10.
var sip_actor=0
var sip_stage=0
func glass_response(id,stage):
	sip_actor=id
	sip_stage=stage
	sip_at=h.t

func breath():
	var u=(h.t-sip_at)/1.42
	if u<0 or u>=1 or h.motion==2:return
	var center=h.cam.unproject_position(h.actor.global_position)
	var a=sin(PI*u)*(.4 if h.motion==1 else 1.)
	for j in 3+sip_stage*2:
		var t=fmod(u+.37*j,1.)
		var side=1 if j%2 else -1
		var point=center+Vector2(side*(108.+32.*sin(4*t+.64*j)),38.-178.*t)
		var tint=Color(TONES[sip_actor],sin(PI*t)*a)
		if sip_actor in [0,2,3]:
			diamond(point,3.+4*t,tint)
			draw_line(point,point+Vector2(-side*7.,12.),tint,1.3,true)
		elif sip_actor in [1,6]:leaf(point,Vector2.from_angle(5*t+j)*19.,tint)
		else:draw_arc(point,7.+6.*t,0,TAU,18,tint,2.,true)

func cast_hand(frame,at,span,alpha=1.):
	draw_texture_rect_region(CAST,Rect2(at,Vector2.ONE*span),cell(CAST,frame),Color(1.,1.,1.,alpha))

func tremble():
	if not h.gestures.last_chance():return Vector2.ZERO
	return Vector2(sin(h.t*38.)+sin(h.t*27.)*.65,cos(h.t*33.))*[4.,1.5,0.][h.motion]

# Follow the actual deck button as it rocks. The player's right hand leaves
# its resting pose to scoop the loose cards, then comes back empty.
func fumble(elapsed,rest,frame,span):
	var grip=h.cards.get_node("Pachet")
	var start=grip.get_global_transform()*Vector2(175.,98.)
	var spread_center=Vector2(start.x+181.,size.y-102.)
	var gather=smoothstep(.57,.74,elapsed)
	var back=smoothstep(.74,1.04,elapsed)
	var pinch=spread_center.lerp(start,back)-Vector2(0,49.)*sin(PI*back)
	for i in 3:
		var age=elapsed-.042*i
		if age<0.:continue
		var falling=clampf(age/.41,0.,1.)
		var dest=spread_center+Vector2(48.*(i-1),12.*(1-i))
		var pos=Vector2(lerpf(start.x,dest.x,falling),lerpf(start.y,dest.y,falling*falling))
		pos.y-=41.*sin(PI*falling)
		pos=pos.lerp(pinch,gather)
		draw_set_transform(pos,(.11+.45*(i-1))*falling*(1.-gather)+.15*back)
		draw_texture_rect(BACK,Rect2(-37,-51,74,102),false,Color(1.,1.,1.,1.-smoothstep(.76,1.,back)))
	draw_set_transform(Vector2.ZERO)
	var reach=smoothstep(.22,.62,elapsed)*(1.-smoothstep(.99,1.3,elapsed))
	var pose=frame
	if reach>.17:pose=5 if elapsed<.58 else (1 if elapsed<.69 or elapsed>1. else 2)
	var pivot=pinch-Vector2(93.,121.)
	var dest_hand=rest.lerp(pivot,reach)
	dest_hand.y+=41.*sin(PI*reach)
	cast_hand(pose,dest_hand,lerpf(span,352.,reach))

func play_hand():
	var time=h.t-strike_time
	var mid=size.x*.5
	var strength=[1.,.51,0.][h.motion]
	if time>1.17 or h.mode=="slap":
		# Pinch, snap and relax. Keep the wrist below the bottom edge.
		var d=clampf((h.t-press)/.48,0.,1.)
		var release=smoothstep(.04,.44,d)*(1.-smoothstep(.48,1.,d))*strength
		var frame=[2,3,4,5,5,4,1,0][mini(7,int(d*8))]
		var pos=Vector2(size.x-302.-102.*release,size.y-242.+strength*sin(h.t*2.7)*5.-52.*release)
		pos+=h.leisure.jerk()*Vector2(-1.,1.)
		var drop=h.t-h.gestures.slip_at
		if h.mode=="slap" and drop>=0. and drop<1.3 and h.motion<2:
			fumble(drop,pos-tremble(),frame,332.+release*29.)
		else:cast_hand(frame,pos-tremble(),332.+release*29.)
		if h.gestures.last_chance():
			var gap=h.t-h.gestures.last_beat
			var beat=exp(-gap*10.)+.65*exp(-absf(gap-.145)*22.)
			var rim=Color("df2920",.4*beat*[1.,.6,0.][h.motion])
			draw_rect(Rect2(Vector2.ZERO,size),rim,false,12.)
		return
	var palm=impact_type=="slap"
	var ok=Color("ffd4e6") if won else Color("ff6266")
	var strike=clampf(time/.203,0.,1.)
	var back=smoothstep(.54,.91,time)
	var fire=smoothstep(.116,.195,time)*(1.-smoothstep(.25,.68,time))
	var center=Vector2(mid,size.y-199)
	if palm and fire>0 and strength>0:
		for k in 38:
			var v=Vector2.from_angle(k*2.399)
			var ext=151.+(k*117%241)
			var q=center+v*ext*(1.21-.35*fire)
			poly([center+v*83,q+v.orthogonal()*(3+k%9),q-v.orthogonal()*7],Color(ok,fire*.79*strength))
		draw_arc(center,117.+time*223,0,TAU,74,Color(IVORY,fire*.91*strength),5.,true)
	var pose=mini(4,int(time*23)) if time<.52 else 5
	if not won and palm and h.valid:
		var reach=smoothstep(.02,.21,time)*(1.-back)
		# Come in from the left with the cuff off-screen, fingers over the stack.
		var span=(mid+128.)*.85
		draw_set_transform(Vector2(-17.-mid*(1.-reach)*strength,size.y-205.),PI*.75)
		hand(pose,Vector2.ONE*(-span*.87),span,reach*.94)
		draw_set_transform(Vector2.ZERO)
	if won and palm:
		var origin=Vector2(size.x-313,size.y-272)
		var landed=Vector2(mid-123,size.y-353)
		var pos=origin.lerp(landed,(1.-pow(1.-strike,2.))*(1.-back))
		hand(pose,pos,393.+42.*strike,1.-back)
	var line="PALMĂ!" if won else "PREA TÂRZIU" if h.valid else "PREA DEVREME"
	if impact_type=="rash":line="PREA DEVREME   ·   "+h.short_name().to_upper()
	if h.war.jackpot:line="52 DE CĂRȚI   ·   DOUĂ TURE DE TAROT"
	elif impact_type=="figure":line="FIGURĂ   ◆   "+("TU" if won else h.opponent.to_upper())
	if impact_type=="privilege":line="TAROT EXCLUSIV"
	elif count:line+="   +"+str(count)
	var alpha=smoothstep(.02,.16,time)*(1.-smoothstep(.89,1.13,time))
	draw_set_transform(Vector2(mid,size.y-330),-.037,Vector2.ONE*(1.+strength*.086*fire))
	poly([Vector2(-322,31),Vector2(-264,-29),Vector2(322,-29),Vector2(258,31)],Color(INK,alpha))
	label(tr(line),Vector2(-285,10),570,24,Color(ok,alpha),HORIZONTAL_ALIGNMENT_CENTER,serif)
	draw_set_transform(Vector2.ZERO)

func leaf(at,d,col):
	if d.length_squared()<4. or col.a<.004:return
	var n=d.orthogonal()*.235
	poly([at,at+d*.28+n*.82,at+d*.55+n,at+d,at+d*.54-n,at+d*.22-n*.64],col)
func paint_power(u,alpha,amount):
	var sheet=who>>2
	var stage=0 if u<.24 else 1 if u<.49 else 2
	var edges=POWER_ROWS[sheet]
	var src=Rect2(362*(who%4),edges[stage],362,edges[stage+1]-edges[stage])
	var flash=smoothstep(.42,.51,u)*(1.-smoothstep(.51,.68,u))
	var span=(202.+18.*flash*amount)*(1.-.24*(1.-alpha)*amount)
	var center=Vector2(0,-29)
	# A dark enamel ground keeps the fine light-coloured outlines readable.
	draw_circle(center,86.,Color("21131a",.89*alpha))
	draw_arc(center,86.,0,TAU,64,Color(GOLD,alpha),2.,true)
	var dst=Rect2(center-Vector2.ONE*span*.5,Vector2.ONE*span)
	draw_texture_rect_region(POWERS[sheet],dst,src,Color(1.,1.,1.,alpha))

func show_seal(u):
	var amount=[1.,.43,0.][h.motion]
	var f=smoothstep(.0,.118,u)*(1.-smoothstep(.77,1.,u))
	if f<.01:return
	var p=Vector2(size.x-213.,size.y*.396)
	var bounce=sin(PI*smoothstep(0.,.39,u))
	var tone=[Color("bf4920"),Color("284f39"),Color("97491e"),Color("4a3058"),Color("8b3229"),Color("204962"),Color("175637"),Color("125664")][who]
	var cream=Color("ffdf9a",f)
	var a=Color(tone,f)
	var heading=TITLES[who]
	var subtitle=text
	if action==0:heading="Provocare acceptată"
	if action==2:heading=h.short_name()
	if action==3:heading="Evoluție" if text.begins_with("Păcatele") else "Tarot"
	var appear=smoothstep(0.,.24,u)
	var exit=smoothstep(.79,1.,u)
	p+=Vector2((1.-appear)*96.+exit*56.,-18.*bounce+11.*exit)*amount
	draw_set_transform(p,-.04,Vector2.ONE*(1.+amount*(.089*bounce-.21*(1.-f))))
	# Branches unfold to either side of the enamel crest.
	for s in [-1,1]:
		var last=Vector2(s*35,34)
		for j in 17:
			var t=(j+1.)/17.
			var q=Vector2(s*(35.+104*t),34.+32.*t-91.*t*t)
			if t>lerpf(1.,smoothstep(.0,.33,u),amount):break
			draw_line(last,q,Color("3a1c13",f),5.-2.*t,true)
			draw_line(last,q,cream,2.-t,true)
			if j%2==1:
				var dir=(q-last).normalized().rotated((.7 if j%4==1 else -.71)*s)*(32.-12*t)
				leaf(q,dir*1.16,cream)
				leaf(q+dir*.1,dir*.94,a)
			if j in [8,12,16]:
				draw_circle(q,5.,cream)
				draw_circle(q,3.8,Color("a52619",f))
			last=q
	if amount>0.:
		for j in 26:
			var t=fmod(j*.699+u,1.)
			var pos=Vector2.from_angle(j*2.39)*(74.+129.*t)
			var ang=1.14*j+u*3.
			match who:
				0:pos.y+=142*t*t
				1:pos=Vector2(sin(j*2.45)*(87.+70.*t),79.-237.*t+14.*cos(t*12.+j))
				2:pos.y-=104.*t
				3:pos=pos.rotated(-u*2.37)*Vector2(1.,.64)
				4:pos.y+=123.*t*t-67.*t
				5:pos=pos.rotated(.71*u)*Vector2(.89,1.)
				6:pos=Vector2(145.*sin(ang),102.*sin(2*ang))*(.48+t)
				7:pos=Vector2(350.*(t-.5),55.*sin(ang+8.*t))
			var col=Color(GOLD.lerp(Color.WHITE,t),f*sin(t*PI)*amount)
			if who in [1,4]:
				leaf(pos,Vector2.from_angle(ang)*15.,col)
			elif who in [2,3,5,6]:diamond(pos,3.+j%5,col)
			else:draw_line(pos,pos+pos.normalized()*14.,col,2.,true)
	if action in [1,2] and amount>0:
		var pulse=sin(PI*smoothstep(0.,.77,u))*amount
		# Individual power stamps open from their centre.
		var spokes=[6,5,8,4,9,12,7,10][who]
		for j in spokes:
			var angle=TAU*j/spokes+u*(1. if who%2 else -1.)
			var axis=Vector2.from_angle(angle)
			var pin=axis*(77.+45.*pulse)
			var color=Color(TONES[who],pulse*f*.91)
			draw_arc(Vector2.ZERO,87.+pulse*16.,angle,angle+4.4/spokes,12,color,2.,true)
			draw_line(axis*61,pin,color,3.,true)
			diamond(pin,6.*pulse,cream)
	if action in [1,2]:
		paint_power(u,f,amount)
	elif seal_card:
		draw_texture_rect(seal_card,Rect2(-56,-113,112,171),false,Color(1.,1.,1.,f))
	else:
		var width=172.*(1.-amount*(1.-smoothstep(.0,.27,u))*.85)
		draw_texture_rect(seals[who],Rect2(-width*.5,-93,width,172),false,Color(1.,1.,1.,f))
	# Embroidered ribbon and separate hand-cut paper tab.
	for s in [-1,1]:
		poly([Vector2(s*108,55),Vector2(s*170,52),Vector2(s*155,76),Vector2(s*169,98),Vector2(s*108,95)],Color("781d14",f))
		diamond(Vector2(143*s,74),4,cream)
	var pts=PackedVector2Array([Vector2(-128,50),Vector2(128,50),Vector2(135,56),Vector2(132,92),Vector2(122,98),Vector2(-124,98),Vector2(-134,92),Vector2(-135,57)])
	poly(pts,a)
	pts.append(pts[0])
	draw_polyline(pts,cream,1.8,true)
	var y=96.
	var page=PackedVector2Array([Vector2(-142,y),Vector2(-94,y+1),Vector2(69,y),Vector2(143,y),Vector2(150,y+9),Vector2(148,y+35),Vector2(139,y+42),Vector2(5,y+41),Vector2(-137,y+43),Vector2(-150,y+34),Vector2(-151,y+7)])
	var uv=PackedVector2Array()
	for q in page:uv.append((Vector2(501,383)+q)/Vector2(1672,941))
	draw_polygon(page,[Color(1,1,1,f)],uv,preload("res://Han/Foaie.png"))
	diamond(Vector2(-133,117),4.,a)
	diamond(Vector2(133,117),4.,a)
	heading=tr(heading)
	subtitle=tr(subtitle)
	var sz=22
	while sz>13 and serif.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>243:sz-=1
	label(heading,Vector2(-126,81),252,sz,cream,HORIZONTAL_ALIGNMENT_CENTER,serif)
	sz=18
	while sz>13 and serif.get_string_size(subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>248:sz-=1
	label(subtitle,Vector2(-129,123),258,sz,Color(INK_BLUE,f),HORIZONTAL_ALIGNMENT_CENTER,serif)
	draw_set_transform(Vector2.ZERO)
func finish_time():
	if h.mode!="result" or not h.gestures:return -1.
	return h.t-h.gestures.finish_at

# Blend the cut edge of the embroidered sleeve into the seated pose.
func sweep_hand(origin,reach,turn):
	var r=cell(CAST,4)
	draw_set_transform(origin,PI+turn,Vector2.ONE*(.88+.12*reach))
	var weights=[0.,.61,.87,1.]
	for y in 3:
		for x in 3:
			var pts=PackedVector2Array()
			var tex=PackedVector2Array()
			var colors=PackedColorArray()
			for corner in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
				var uv=Vector2(weights[x+corner.x],weights[y+corner.y])
				pts.append(Vector2(29,-113)+uv*312.)
				tex.append((r.position+r.size*uv)/CAST.get_size())
				var mask=1.-smoothstep(.72,1.,maxf(uv.x,uv.y))
				colors.append(Color(1.,1.,1.,reach*mask))
			draw_polygon(pts,colors,tex,CAST)
	draw_set_transform(Vector2.ZERO)

func sweep_card(i,n,t,impulse):
	# Each finger catches its card at a slightly different time. Project the four
	# corners as a rigid card tipping over the edge with a shrinking cast shadow.
	var side=i-.5*(n-1)
	var q=clampf((t+.018-.018*i)/.52,0.,1.)
	var fling=smoothstep(.04,.71,q)
	var lift=sin(PI*q)
	var alpha=smoothstep(-.32,-.17,t)*(1.-smoothstep(.76,1.,q))
	if alpha<.01:return
	var angle=.13*side+q*(side*.54+.24*impulse)
	var at=Vector2(size.x*.5+side*(64.+78.*fling)+impulse*71.*q,size.y-135.+300.*q*q+24.*fling)
	var tumble=fling*(3.28+.47*sin(2.4*i))-.21
	var light=clampf(.66+.39*absf(cos(tumble)),.0,1.)
	var transform=Basis.from_euler(Vector3(tumble,.43*sin(i+q*7.)*lift,angle))
	var card=PackedVector2Array()
	var shade=PackedVector2Array()
	var uv=PackedVector2Array()
	var front=transform.z.z>0.
	var image=discard_art[i] if front and i<discard_art.size() else BACK
	var offset=Vector2.ZERO
	var span=Vector2.ONE
	if image is AtlasTexture:
		offset=image.region.position/image.atlas.get_size()
		span=image.region.size/image.atlas.get_size()
		image=image.atlas
	for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
		var flat=(corner-Vector2.ONE*.5)*Vector2(83.,119.)
		var point=transform*Vector3(flat.x,flat.y,0.)
		var xy=Vector2(point.x,point.y)*350./(350.-point.z-lift*42.)
		card.append(at+xy+Vector2.UP*lift*(48.+9.*cos(i)))
		shade.append(at+flat.rotated(angle)*Vector2(1.,.79)+Vector2(5.,11.))
		uv.append(offset+span*Vector2(corner.x,corner.y if front else 1.-corner.y))
	draw_colored_polygon(shade,Color(.012,.006,.003,.48*alpha*(1.-lift)))
	if absf(transform.z.z)<.045:
		draw_line(card[0],card[1],Color(GOLD,alpha),2.,true)
		return
	draw_polygon(card,[Color(light,light,light,alpha)],uv,image)
	draw_polyline([card[0],card[1],card[2],card[3],card[0]],Color(GOLD,.79*alpha),1.6,true)

# Draw the opponent's personal flourish in the lower third, below the face.
func last_word(d):
	var id=h.seats[0]
	var t=d-h.gestures.CONTACT[id]
	var sweeping=h.lighting.quality>=2 and h.motion==0
	if sweeping and t>-.32 and t<.69:
		# Follow the same contact frame as the opponent's finishing move.
		var shove=smoothstep(-.05,.54,t)
		var reach=smoothstep(-.32,.0,t)*(1.-smoothstep(.2,.6,t))
		var amount=maxi(1,maxi(discard_size,h.hand.size()))
		var impulse=[.76,-.38,1.,-.66,.55,-1.,.37,-.81][id]
		for i in amount:sweep_card(i,amount,t,impulse)
		var slide=sin(shove*PI)
		var palm=Vector2(size.x*.5+105.+impulse*(shove*76.-34.),size.y-397.+reach*169.+shove*138.-slide*21.)
		sweep_hand(palm,reach,impulse*(.12-.29*slide))
	if sweeping:
		if t<.245:return
		t=(t-.245)*1.69-.18
	if t<-.18:return
	var u=clampf((t+.18)/1.04,0.,1.)
	var alpha=smoothstep(0.,.17,u)*(1.-smoothstep(.7,1.,u))
	var origin=Vector2(size.x*.5,size.y*.785)
	var tone=Color(TONES[id],alpha)
	var strength=[1.,.42,.0][h.motion]
	var q=u*strength
	var scale_icon=1.-.4*strength*(1.-smoothstep(0.,.2,u))
	draw_set_transform(origin)
	match id:
		0: # hammer and rebound
			for i in 2:
				var p=clampf((t-.39*i)*2.,0.,1.)
				draw_arc(Vector2.ZERO,60.+149.*p*strength,0.,TAU,48,Color(tone,alpha*(1.-p)),4.)
				scale_icon+=.19*strength*(1.-smoothstep(.0,.14,absf(t-.39*i)))
		1: # Lupu's trail
			for i in 16:leaf(Vector2.from_angle(i*2.4)*(99+q*115.),Vector2.from_angle(i*2.4+.84)*20.,tone)
		2: # Matei's lantern
			for i in 26:
				var f=fposmod(q*1.8+i*.271,1.)
				diamond(Vector2(sin(1.7*i)*126.,52.-f*(119+i*3)),5.*(1.-f),tone)
		3: # Bora's fan
			for i in range(-4,5):
				draw_set_transform(origin+Vector2(0,68),i*.25*smoothstep(.0,.46,u))
				draw_texture_rect(BACK,Rect2(-36,-207,72,99),false,Color(1,1,1,alpha))
			draw_set_transform(origin)
		4: # tapping the cups in order
			for i in [-1,1]:
				for j in 3:
					draw_arc(Vector2(i*(79+29*j),0),8.+25.*fposmod(q*2.+j*.22,1.),0.,TAU,25,tone,2.)
		5: # key turning in the lock
			for i in 4:draw_arc(Vector2.ZERO,100.,i*PI*.5+q*PI,i*PI*.5+q*PI+1.12,26,tone,4.)
		6: # antler tines
			for i in [-1,1]:
				for j in 5:
					var v=Vector2(i*(70+18*j),-j*j*5)
					draw_line(v,v+Vector2(19*i,-21-j*8)*smoothstep(.0,.48,u),tone,4.,true)
		7: # Someș
			for j in 3:
				var curve=PackedVector2Array()
				for i in range(-37,38):curve.append(Vector2(6.*i,14*j+sin(.22*i+q*11.+j*.6)*23.))
				draw_polyline(curve,tone,2.4,true)
	draw_set_transform(origin,0,Vector2.ONE*scale_icon)
	draw_circle(Vector2.ZERO,76.,Color(INK,alpha))
	draw_arc(Vector2.ZERO,75.,0,TAU,64,Color(GOLD,alpha),2.,true)
	var stage=clampi(int(u*4.),0,2)
	var edges=POWER_ROWS[id>>2]
	var src=Rect2(362*(id%4),edges[stage],362,edges[stage+1]-edges[stage])
	draw_texture_rect_region(POWERS[id>>2],Rect2(-87,-87,174,174),src,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func _draw():
	if not visible:return
	if h.mode=="result":
		last_word(finish_time())
		return
	if not h.quick_cup:breath()
	if showing_offer:paint_offer()
	var mid=size.x*.5

	if flight!=null:draw_tarot()
	if h.cards.visible:
		if h.split_time>=0:flying_cards()
		else:
			stack_at(Vector2(mid+480,263),h.war.piles[1].size(),.097)
			stack_at(Vector2(mid-480,263),h.war.piles[0].size(),-.097)
			var n=h.war.center.size()
			if n:
				var p=Vector2(mid+151,size.y-187)
				# Keep the count beside the pile, without following a card in flight.
				var top=h.cards_in_play[n-1]
				if h.t-top.get_meta("thrown",0.)>.2:
					p+=top.position-top.get_meta("landed",top.position)
				diamond(p,27,GOLD)
				diamond(p,25,INK)
				label(n,p+Vector2(-28,7),56,18,IVORY)
			play_hand()
	var elapsed=h.t-sign_time
	if not showing_offer and elapsed>=0 and elapsed<1.43 and (not h.dialog.visible or action==2):show_seal(elapsed/1.43)
	if not h.quick_cup:titles()


# Actual table objects, in the same local coordinate space as the six cups.
# An expanding paper block carries its own printed, face-down top card.
var packs=[]
var tarot_backs=[]
var display_set
func build_packs():
	for prop in h.arena.get_children():
		if str(prop.name).begins_with("08"):display_set=prop
	var reverse=StandardMaterial3D.new()
	reverse.albedo_texture=BACK
	reverse.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for j in 12:
		var obj=MeshInstance3D.new()
		obj.mesh=PlaneMesh.new()
		obj.mesh.size=Vector2(.079,.118)
		obj.material_override=reverse
		h.arena.add_child(obj)
		obj.hide()
		tarot_backs.append(obj)
	for side in 3:
		var paper=MeshInstance3D.new()
		h.arena.add_child(paper)
		paper.name=["TeancTu","TeancRival","TeancCentru"][side]
		paper.mesh=BoxMesh.new()
		paper.mesh.size=Vector3(.099,1.,.139)
		var ink=StandardMaterial3D.new()
		ink.albedo_color=Color("f1dbc0")
		paper.material_override=ink
		paper.position=Vector3([-.354,.355,.0][side],.77,[.192,.174,.26][side])
		paper.rotation.y=[.157,-.227,.137][side]
		var face=MeshInstance3D.new()
		paper.add_child(face)
		face.mesh=PlaneMesh.new()
		face.mesh.size=Vector2(.101,.141)
		var m=StandardMaterial3D.new()
		m.albedo_texture=BACK
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		face.material_override=m
		face.position.y=.514
		packs.append(paper)
		paper.hide()
func packs_tick(in_play):
	var seated=(in_play or showing_offer) and not h.quick_cup
	if display_set:display_set.visible=not seated
	for j in 12:
		var card=tarot_backs[j]
		var n=h.hand.size() if j<6 else h.foe_hand.size()
		var i=j%6
		card.visible=seated and i<n
		if not card.visible:continue
		var offset=i-(n-1)*.5
		card.position=Vector3(offset*.091,.766+.0009*i,(.536 if h.table_ids.size()>3 and h.war.center else .383)+.009*cos(j*2.7)) if j<6 else Vector3(.349-.015*cos(j*1.78),.766+.0013*i,-.051+offset*.063)
		card.rotation.y=.126*sin(j*4.05+.9)+(0. if j<6 else 1.26)

	var dealt_n=h.war.landed(h.split_time)
	var released=dealt_n if h.motion==2 else h.war.released(h.split_time)
	for j in 3:
		var n=h.war.piles[j].size() if j!=2 else h.war.center.size()
		if h.split_time>=0:n=h.war.side_count(j,dealt_n) if j<2 else 52-released
		var p=packs[j]
		p.position.z=(.443 if h.table_ids.size()>3 else .26) if j==2 else (.192 if j==0 else .174)
		p.visible=in_play and n>0 and not (j==2 and paper_stage and paper_stage.active=="deal")
		if not p.visible:continue
		p.scale.y=.0008*n
		p.position.y=.772+p.scale.y*.5
		if j==2:
			var face=p.get_child(0)
			var card=h.war.center.back() if h.war.center else null
			face.material_override.albedo_texture=BACK if card==null else h.stacks[card.x][card.y]
# Each throw keeps its own transform until the pile is taken.
var scatter=RandomNumberGenerator.new()
func throw_card(played,mine):
	var n=h.war.center.size()-1
	if n>=h.cards_in_play.size():
		var copy=h.cards_in_play[0].duplicate()
		copy.material=copy.material.duplicate()
		h.cards.add_child(copy)
		h.cards_in_play.append(copy)
	var card=h.cards_in_play[n]
	card.texture=h.stacks[played.x][played.y]
	card.size=Vector2(137,181)
	card.show()
	var pos=Vector2(246,58)-Vector2(0,minf(n*.54,19))+Vector2(scatter.randf_range(-10.,10.),scatter.randf_range(-5.,5.))
	var angle=scatter.randf_range(-.154,.154)
	card.set_meta("landed",pos)
	card.set_meta("tilt",angle)
	card.set_meta("thrown",h.t)
	var tw=h.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var length=.19 if h.motion!=2 else .01
	tw.tween_property(card,"position",pos,length).from(Vector2(-178,100) if mine else Vector2(247,-226))
	tw.tween_property(card,"scale",Vector2.ONE,length).from(Vector2(.08,.51))
	tw.tween_property(card,"rotation",angle,length).from(-.58 if mine else .52)

var flight
var flying_id=0
var gilded=false
var launched=0.
var source=Vector2.ZERO
var by_enemy=false
var destination=Vector2.ZERO
func cast_tarot(id,src,aim,enemy,rank=0,branch=0):
	flight=load(h.R.art(id))
	by_enemy=enemy
	source=src
	destination=aim
	launched=h.t
	flying_id=id
	gilded=(rank if rank else h.Tarot.level_of(h,id,not enemy))==4
	if gilded and h.lighting.quality>=2 and h.motion==0:
		if not branch:branch=h.Tarot.path_of(h,id,not enemy)
		if branch in [1,2]:flight=preload("res://Han/evolutii.gd").active_print(id,branch)
	await get_tree().create_timer(.39).timeout
	h.sound("Carton",-3)
	h.twist=.37 if h.motion==0 else .03
	burst(h.R.TITLES[id],1 if enemy else 3)
	await get_tree().create_timer(.73).timeout
	flight=null

func draw_tarot():
	var elapsed=h.t-launched
	var u=clampf(elapsed/.4,0.,1.)
	var v=clampf((elapsed-.4)/.72,0.,1.)
	var alpha=1.-smoothstep(.58,1.,v)
	var energy=[1.,.43,0.][h.motion]
	var ink=[Color("f7af48"),Color("c4381e"),Color("ebcc82"),Color("d36c31"),Color("8cae77"),Color("ef8945")][flying_id%6]
	if flying_id>=23:ink=Color(["eab97d","ffc06b","ffa124","a2ce68","ae76fc","ff8962","ffbdda","6ff5bd"][flying_id-23])
	# Gather the preview into the pinching fingers before releasing it.
	var grip=Vector2(size.x*.5-162.,253.) if by_enemy else Vector2(size.x*.5+22.,size.y-248.)
	var gather=smoothstep(.0,.44,u)
	var release=smoothstep(.47,1.,u)
	var p=source.lerp(grip,gather).lerp(destination,release)
	p.y-=sin(PI*release)*(39. if by_enemy else 92.)*energy
	p=destination.lerp(p,energy)
	if v>0. and v<1.:
		var bloom=smoothstep(.0,.17,v)*(1.-smoothstep(.77,1.,v))
		var frame=mini(5,int(v*6.))
		var region=Rect2((frame%3)*512,0 if frame<3 else 480,512,480 if frame<3 else 544)
		var radius=148.+energy*(23.*sin(v*PI)-36.*(1.-v))
		draw_set_transform(p,(v-.5)*.24*energy)
		draw_texture_rect_region(WREATH,Rect2(-radius,-radius,2.*radius,2.*radius),region,Color(1.,1.,1.,bloom))
		draw_set_transform(Vector2.ZERO)
		if energy>0.:
			for j in 17:
				var dir=Vector2.from_angle(j*2.39996)
				var spark=p+dir*(radius*.74+v*(75+j*31%117))
				diamond(spark,4.*bloom,Color(ink.lerp(GOLD,.6),bloom*energy))
	if elapsed<.63:
		var frame=mini(5,int(elapsed/.074))
		var reach=smoothstep(.0,.3,elapsed)*(1.-smoothstep(.33,.63,elapsed))
		var fade=smoothstep(.0,.088,elapsed)*(1.-smoothstep(.41,.63,elapsed))
		var span=337.+energy*reach*58.
		var offset=Vector2(100.-126.*reach*energy,span*(.57+.32*reach*energy))
		# Draw the opponent from the opposite edge without obscuring their face.
		if by_enemy:
			draw_set_transform(Vector2(size.x*.5-119.,0.),PI)
		else:
			draw_set_transform(Vector2(size.x*.5+63.,size.y))
		cast_hand(frame,Vector2(offset.x,-offset.y),span,fade)
		draw_set_transform(Vector2.ZERO)
	if elapsed>=.4 and paper_stage and paper_stage.active=="cast":
		draw_texture(paper_stage.get_texture(),p-Vector2(222,222))
		for j in 35:
			var age=(v-.21-j*.012)*2.1
			if age<0. or age>=1.:continue
			var ash=p+Vector2(47.*cos(2.4*j)+sin(9.*age+j)*age*54.,-56.+j*3.1-age*104.)
			draw_set_transform(ash,j*2.7+age*7.)
			draw_rect(Rect2(-2,-3,3,6),Color(Color("ff9f31").lerp(Color("403234"),smoothstep(.0,.56,age)),1.-age))
		draw_set_transform(Vector2.ZERO)
		return
	var turn=1 if by_enemy else -1
	draw_set_transform(p,turn*(.13+.47*energy*(1.-u)),Vector2.ONE*(1.+.26*sin(PI*u)*energy))
	var flip=cos(PI*(1.-smoothstep(.0,.43,u))*energy)
	var width=(72.-16.*u)*maxf(.045,absf(flip))
	var height=111.-43.*u
	var f=width*(1.-.22*u)
	var pts=PackedVector2Array([Vector2(-f,-height),Vector2(f,-height),Vector2(width,height),Vector2(-width,height)])
	var tex=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	var face=BACK if flip<0 else flight
	if face is AtlasTexture:
		for i in tex.size():tex[i]=(face.region.position+tex[i]*face.region.size)/face.atlas.get_size()
		face=face.atlas
	draw_polygon(pts,[Color(Color.WHITE,alpha)],tex,face)
	if gilded:
		ink=Color("ffcc5e")
		draw_polyline([pts[0],pts[1],pts[2],pts[3],pts[0]],Color(ink,.52*alpha),7.,true)
		if energy>0:
			for j in 28:
				var pos=Vector2.from_angle(j*2.39996+elapsed)*Vector2(width+12.,height+9.)
				diamond(pos,1.8+1.6*sin(j+elapsed*11),Color(Color.from_hsv(fmod(elapsed+j*.1,1.),.43,1.),energy*alpha))
	if flying_id>=23 and energy>0. and v>0.:
		var shape=flying_id-23
		for j in 12:
			var dir=Vector2.from_angle(j*PI/6+sin(v*PI)*.21)
			var pos=dir*(80+v*130)
			var paint=Color(ink,alpha*energy)
			match shape:
				0:draw_rect(Rect2(pos-Vector2(4,7),Vector2(8,14)),paint,false,1.5,true)
				1:draw_arc(pos,9,0,PI*1.45,12,paint,2.,true)
				2:draw_line(pos,pos+dir*27,paint,4.,true)
				3:draw_circle(pos,6,paint)
				4:draw_arc(Vector2.ZERO,70+9*j+v*72,j+v,j+v+.85,16,paint,3.,true)
				5:draw_circle(pos,9,paint,false,2.,true)
				6:diamond(pos,10.,paint)
				7:draw_line(pos,Vector2(pos.x,pos.y-35*v),paint,3.,true)
	draw_polyline([pts[0],pts[1],pts[2],pts[3],pts[0]],Color(ink,alpha),2.,true)
	draw_set_transform(Vector2.ZERO)
