extends Control

# HUD in logical viewport units. Everything here is non-interactive.
const HAND=preload("res://Han/Palma.png")
const SEALS=preload("res://Han/Peceti.png")
const BACK=preload("res://Tarot/00-verso.png")
const IVORY=Color("fff3fa")
const GOLD=Color("f6c882")
const INK=Color("1f100ef4")
const TONES=[Color("ff643a"),Color("7becac"),Color("ffb549"),Color("dc83ff"),Color("5af4be"),Color("82ddff"),Color("d4ff75")]
const TITLES=["Nicovala","Paza lui Lupu","Felinarul","Asul negru","Potirul","Cheia de gheață","Sigiliul lui Cipri"]
var h
var seals=[]
var press=-10.
var strike_time=-10.
var sign_time=-10.
var won=true
var text=""
var action=0
var who=0
var impact_type=""
var serif
var sans
var gleam:OmniLight3D
var last_frame=-1
var count=0
var display_bars=[0.,0.]
var split_count=0
var offer_choices=[]
var brief=""
var showing_offer=false
var banner_start=0.

func setup(game):
	h=game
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
	# Keep the real focusable buttons as hit targets.
	material=ShaderMaterial.new()
	material.shader=preload("res://Han/chenar.gdshader")
	book_font.font_names=["Georgia","DejaVu Serif","serif"]
	book_font.font_weight=700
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
	who=h.seats[0]
	if kind<3:
		if kind==0:h.gesture(h.actor,["palma","ras","gest","ruga","servire","cheie","palma"][who])
		else:h.gesture(h.actor,["nervi","gest","ras","ruga","servire","cheie","gest"][who])
		h.sound(["Poc","Relicva4","Relicva3","Descantec","ceasca","cheie","Gheata"][who],-9)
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
			b.accessibility_name=h.buttons[i].text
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
const SHORT=["Pereche sau 7 – A – 7","−100 ms la palmă","Tărie ×2   ·   Max. 30","Ambele limite −8","Artesia −%d","Artesia −%d   ·   Restul +3","Artesia −%d   ·   Restul 15","+1 leu pe secundă rămasă","Tărie +5   ·   Max. 30","Tărie +9   ·   Max. 30","Doar perechi consecutive"]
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
	if result and h.earned>=0:
		draw_texture_rect(load(h.R.art(h.earned)),Rect2(-37,-124,74,112),false)
	else:
		draw_texture_rect_region(PICTURES,Rect2(-94,-129,188,121),Rect2((scene%4)*square,(scene/4)*square,square,square))
	var title=("Mâna %d"%h.duel_no) if result else h.R.TESTS[id]
	var effect=brief if result else SHORT[id]
	if not result and id in h.R.WATER:effect=effect%(h.R.WATER[id]+h.power(7))
	var prize=h.recap_gift if result else "+%d lei"%h.reward
	label(title,Vector2(-131,18),262,23 if title.length()<15 else 21,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_line(Vector2(-117,31),Vector2(117,31),Color("9d3e28"),1.25,true)
	diamond(Vector2(0,31),3,Color("9d3e28"))
	label(effect,Vector2(-130,59),260,17 if effect.length()>20 else 19,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	var sz=22
	while sz>12 and book_font.get_string_size(prize,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>194:sz-=1
	label(prize,Vector2(-103,99),206,sz,Color("901d12"),HORIZONTAL_ALIGNMENT_CENTER,book_font)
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
		var drunk=h.drink_pressure()*smoothstep(.38,.93,h.drink_pressure())
		for i in range(maxi(0,h.war.center.size()-8),mini(h.cards_in_play.size(),h.war.center.size())):
			var c=h.cards_in_play[i]
			if not c.visible:continue
			if h.t-c.get_meta("thrown",0.)>.2:
				c.rotation=c.get_meta("tilt",0.)+drunk*sin(2.62*h.t+i)*.047
			c.self_modulate=Color(1.,1.-.093*drunk,1.-.13*drunk)
			if c.material:
				c.material.set_shader_parameter("strength",drunk)
				c.material.set_shader_parameter("stil",float(h.GLASS_STYLE[h.last_drink]))
	for j in 2:
		display_bars[j]=lerpf(display_bars[j],float(h.me if j==0 else h.rival)/maxf(1.,h.own_cap if j==0 else h.cap),1.-exp(-dt*12.))
	visible=duel
	packs_tick(duel and h.game_view and not h.quick_cup)
	if visible:queue_redraw()

func label(s,p,w,sz,col,align=HORIZONTAL_ALIGNMENT_CENTER,font=null):
	draw_string(font if font else sans,p,str(s),align,w,sz,col)
func poly(a,col):
	draw_colored_polygon(PackedVector2Array(a),col)
func diamond(p,r,col):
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
func patch(points,tint=Color.WHITE):
	var coords=PackedVector2Array()
	for p in points:coords.append(p/Vector2(1182.,1330.))
	draw_polygon(PackedVector2Array(points),[tint],coords,ATLAS)

func titles():
	var dx=(size.x-1280.)*.5
	var sc=Vector2.ONE*1.0829
	material.set_shader_parameter("fill",Vector2(display_bars[0],display_bars[1]))
	draw_set_transform(Vector2(dx,-665.*sc.y),0.,sc)
	patch([Vector2(33,698),Vector2(55,681),Vector2(132,684),Vector2(184,686),Vector2(225,683),Vector2(271,684),Vector2(322,684),Vector2(382,682),Vector2(392,694),Vector2(393,730),Vector2(387,758),Vector2(370,766),Vector2(306,766),Vector2(273,762),Vector2(160,768),Vector2(96,766),Vector2(56,770),Vector2(42,764),Vector2(35,749),Vector2(30,727)])
	patch([Vector2(791,695),Vector2(805,683),Vector2(872,682),Vector2(960,687),Vector2(1011,684),Vector2(1058,686),Vector2(1127,682),Vector2(1146,700),Vector2(1150,734),Vector2(1143,766),Vector2(1107,771),Vector2(1061,765),Vector2(999,766),Vector2(895,765),Vector2(821,769),Vector2(797,760),Vector2(785,744),Vector2(784,717)])
	patch([Vector2(440,695),Vector2(455,681),Vector2(512,681),Vector2(571,682),Vector2(622,681),Vector2(731,681),Vector2(741,693),Vector2(742,726),Vector2(732,750),Vector2(659,749),Vector2(572,751),Vector2(514,748),Vector2(455,750),Vector2(435,728)])
	label(str(h.me)+"/"+str(h.own_cap),Vector2(218,722),122,29,INK_BLUE,HORIZONTAL_ALIGNMENT_RIGHT,book_font)
	label(h.short_name(),Vector2(845,724),161,35,INK_BLUE,HORIZONTAL_ALIGNMENT_LEFT,book_font)
	label(str(h.rival)+"/"+str(h.cap),Vector2(989,723),105,29,Color("471416"),HORIZONTAL_ALIGNMENT_RIGHT,book_font)
	label("Ziua "+str(mini(4,h.current_day()+1)),Vector2(478,712),98,25,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	var money=str(h.data.coins)+" lei"
	label(money,Vector2(609,712),102,25 if money.length()<7 else 20,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	label("Tarot %d/%d"%[h.hand.size(),h.data.slots],Vector2(536,743),114,20,INK_BLUE,HORIZONTAL_ALIGNMENT_CENTER,book_font)
	draw_set_transform(Vector2.ZERO)

func stack_at(p,n,tilt):
	draw_set_transform(p,tilt)
	for i in range(0,n,2):
		draw_rect(Rect2(-33,-39-i*.61,66,92),Color("ffe7e5") if i%4==0 else Color("905065"))
	if n>0:draw_texture_rect(BACK,Rect2(-34,-43-n*.61,68,94),false)
	draw_set_transform(Vector2.ZERO)
	diamond(p+Vector2(0,44),22,GOLD)
	diamond(p+Vector2(0,44),20,INK)
	label(n,p+Vector2(-28,50),56,16,IVORY)

func flying_cards():
	var u=h.split_time
	var n=clampi(int(u/.04),0,52)
	var mid=size.x*.5
	var from=Vector2(mid+241,327)
	var a=Vector2(mid-479,273)
	var b=Vector2(mid+479,273)
	for side in 2:stack_at(a if side==0 else b,int(n/2)+(n%2 if h.war.leader==side else 0),-.09 if side==0 else .09)
	stack_at(from,52-n,0)
	for i in range(maxi(n-7,0),mini(n+1,52)):
		var p=clampf((u-i*.04)/.28,0.,1.)
		var dest=a if (i+h.war.leader)%2==0 else b
		var point=from.lerp(dest,p)+Vector2(0,43*sin(p*PI))
		draw_set_transform(point,(-1. if dest==a else 1.)*sin(p*PI)*.57)
		draw_texture_rect(BACK,Rect2(-34,-47,68,94),false)
	draw_set_transform(Vector2.ZERO)

func hand(index,dest,s,alpha=1.):
	var r=cell(HAND,index)
	draw_texture_rect_region(HAND,Rect2(dest,Vector2.ONE*s),r,Color(1,1,1,alpha))

func play_hand():
	var time=h.t-strike_time
	var mid=size.x*.5
	var strength=[1.,.51,0.][h.motion]
	if time>1.17 or h.mode=="slap":
		var d=clampf((h.t-press)*3.1,0.,1.)
		hand(1 if d<.72 else 0,Vector2(size.x-302-sin(d*PI)*51*strength,size.y-278+strength*(sin(h.t*2.7)*6.-31*sin(d*PI))),341)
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
	if won and palm:
		var idx=[0,1,2,3,4,4,5][mini(6,int(time*23))] if time<.26 else (4 if time<.52 else 5)
		var origin=Vector2(size.x-313,size.y-272)
		var landed=Vector2(mid-123,size.y-353)
		var pos=origin.lerp(landed,(1.-pow(1.-strike,2.))*(1.-back))
		hand(idx,pos,393.+42.*strike,1.-back)
	var line="PALMĂ!" if won else "PREA TÂRZIU" if h.valid else "PREA DEVREME"
	if impact_type=="rash":line="PREA DEVREME   ·   "+h.short_name().to_upper()
	if h.war.jackpot:line="52 DE CĂRȚI   ·   DOUĂ TURE DE TAROT"
	elif impact_type=="figure":line="FIGURĂ   ◆   "+("TU" if won else h.opponent.to_upper())
	if impact_type=="privilege":line="TAROT EXCLUSIV"
	elif count:line+="   +"+str(count)
	var alpha=smoothstep(.02,.16,time)*(1.-smoothstep(.89,1.13,time))
	draw_set_transform(Vector2(mid,size.y-330),-.037,Vector2.ONE*(1.+strength*.086*fire))
	poly([Vector2(-322,31),Vector2(-264,-29),Vector2(322,-29),Vector2(258,31)],Color(INK,alpha))
	label(line,Vector2(-285,10),570,24,Color(ok,alpha),HORIZONTAL_ALIGNMENT_CENTER,serif)
	draw_set_transform(Vector2.ZERO)

func leaf(at,d,col):
	var n=d.orthogonal()*.235
	poly([at,at+d*.28+n*.82,at+d*.55+n,at+d,at+d*.54-n,at+d*.22-n*.64],col)
func show_seal(u):
	var amount=[1.,.43,0.][h.motion]
	var f=smoothstep(.0,.118,u)*(1.-smoothstep(.77,1.,u))
	if f<.01:return
	var p=Vector2(size.x-213.,size.y*.396)
	var bounce=sin(PI*smoothstep(0.,.39,u))
	var tone=[Color("bf4920"),Color("284f39"),Color("97491e"),Color("4a3058"),Color("8b3229"),Color("204962"),Color("175637")][who]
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
			var col=Color(GOLD.lerp(Color.WHITE,t),f*sin(t*PI)*amount)
			if who in [1,4]:
				leaf(pos,Vector2.from_angle(ang)*15.,col)
			elif who in [2,3,5,6]:diamond(pos,3.+j%5,col)
			else:draw_line(pos,pos+pos.normalized()*14.,col,2.,true)
	draw_texture_rect(seals[who],Rect2(-86,-93,172,172),false,Color(1.,1.,1.,f))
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
	var sz=22
	while sz>13 and serif.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>243:sz-=1
	label(heading,Vector2(-126,81),252,sz,cream,HORIZONTAL_ALIGNMENT_CENTER,serif)
	sz=18
	while sz>13 and serif.get_string_size(subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>248:sz-=1
	label(subtitle,Vector2(-129,123),258,sz,Color(INK_BLUE,f),HORIZONTAL_ALIGNMENT_CENTER,serif)
	draw_set_transform(Vector2.ZERO)
func _draw():
	if not visible:return
	if not h.quick_cup:titles()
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
				diamond(p,27,GOLD)
				diamond(p,25,INK)
				label(n,p+Vector2(-28,7),56,18,IVORY)
			play_hand()
	var elapsed=h.t-sign_time
	if flight==null and not showing_offer and elapsed>=0 and elapsed<1.43 and (not h.dialog.visible or action==2):show_seal(elapsed/1.43)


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

	var dealt_n=clampi(int(h.split_time/.04),0,52)
	for j in 3:
		var n=h.war.piles[j].size() if j!=2 else h.war.center.size()
		if h.split_time>=0:n=(dealt_n/2+(dealt_n%2 if j==h.war.leader else 0)) if j<2 else 52-dealt_n
		var p=packs[j]
		p.position.z=(.443 if h.table_ids.size()>3 else .26) if j==2 else (.192 if j==0 else .174)
		p.visible=in_play and n>0
		if not p.visible:continue
		p.scale.y=.0027*n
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
	card.set_meta("tilt",angle)
	card.set_meta("thrown",h.t)
	var tw=h.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var length=.19 if h.motion!=2 else .01
	tw.tween_property(card,"position",pos,length).from(Vector2(-178,100) if mine else Vector2(247,-226))
	tw.tween_property(card,"scale",Vector2.ONE,length).from(Vector2(.08,.51))
	tw.tween_property(card,"rotation",angle,length).from(-.58 if mine else .52)

var flight
var flying_id=0
var launched=0.
var source=Vector2.ZERO
var by_enemy=false
var destination=Vector2.ZERO
func cast_tarot(id,src,aim,enemy):
	flight=load(h.R.art(id))
	by_enemy=enemy
	source=src
	destination=aim
	launched=h.t
	flying_id=id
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
	var p=source.lerp(destination,smoothstep(.0,1.,u))
	p.y-=134.*sin(PI*u)*energy
	if h.motion==2:p=destination
	var fx=sin(PI*v)*energy
	if fx>.001:
		draw_rect(Rect2(Vector2.ZERO,size),Color(ink,.117*fx))
		for j in 32:
			var dir=Vector2.from_angle(j*2.39996)
			var b=destination+dir*Vector2(1.,.61)*(86.+v*(120+j*47%310))
			var c=Color(ink.lerp(Color.WHITE,.35),fx*.87)
			draw_line(b-dir*25.*fx,b,c,2.,true)
			diamond(b,3.+j%5,c)
		for j in 12:
			var dir=Vector2.from_angle(j*PI/6+flying_id*.48)
			var last=destination
			for i in 12:
				var phase=i/11.
				var at=destination+dir.rotated(.23*sin(phase*5.))*Vector2(1.,.53)*phase*(175+76*sin(j*2.3))*sqrt(v)
				draw_line(last,at,Color("601b10")*Color(1.,1.,1.,fx),4.*(1.-phase)+.7,true)
				if i>3:
					var v0=dir.rotated(.73*(1 if i%2 else -1))*fx*28.
					var ort=v0.orthogonal()*.22
					draw_colored_polygon([at,at+v0*.4+ort,at+v0,at+v0*.65-ort],Color(ink.lerp(GOLD,i%3*.45),fx))
				last=at
	if u<1. and energy>0.:
		var at=p+Vector2(-67 if by_enemy else 66,32 if by_enemy else -87)
		draw_set_transform(at,PI if by_enemy else 0.)
		hand(2,Vector2(-111,-22),291,sin(PI*u)*.94)
	var turn=1 if by_enemy else -1
	draw_set_transform(p,turn*(.13+.47*energy*(1.-u)),Vector2.ONE*(1.+.26*sin(PI*u)*energy))
	var width=72.-16.*u
	var height=111.-43.*u
	var f=width*(1.-.22*u)
	var pts=PackedVector2Array([Vector2(-f,-height),Vector2(f,-height),Vector2(width,height),Vector2(-width,height)])
	var tex=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	draw_polygon(pts,[Color(Color.WHITE,alpha)],tex,flight)
	draw_polyline([pts[0],pts[1],pts[2],pts[3],pts[0]],Color(ink,alpha),2.,true)
	draw_set_transform(Vector2.ZERO)
