extends Control

const Ledger=preload("res://Han/palmares.gd")
const R=preload("res://Han/reguli.gd")
const Paper=preload("res://Han/hartie.gd")
const INK=Paper.INK
const WINE=Paper.WINE
const BRONZE=Color("805030")
const LINE=Color("99542c80")
const LEFT=375
const RIGHT=905
const COLS=8

var h
var serif:Font
var body:Font
var slots=[]
var turn:Button
var back:Button
enum Leaf {CARDS, BADGES, STATS}
var leaf_id=Leaf.CARDS
var numbers:Button
var achievements:bool:
	get:return leaf_id==Leaf.BADGES
var selected=0
var art={}
var pending=[]

func setup(game):
	h=game
	h.hud.add_child(self)
	name="Colectie"
	z_index=18
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	serif=h.velvet.serif
	body=h.velvet.text_font
	hide()
	set_process(false)
	for id in R.ART.size():
		var b=Button.new()
		b.name="Tarot%d"%id
		add_child(b)
		b.position=Vector2(169+(id%COLS)*53,189+floori(float(id)/COLS)*93)
		b.size=Vector2(47,76)
		b.self_modulate.a=0.
		b.focus_mode=FOCUS_NONE
		b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		b.pressed.connect(choose.bind(id))
		b.mouse_entered.connect(queue_redraw)
		b.mouse_exited.connect(queue_redraw)
		slots.append(b)
	back=bookmark(LEFT-106,194,close,false)
	numbers=bookmark(LEFT+103,200,switch_stats,false)
	turn=bookmark(RIGHT,320,switch_leaf,true)

func bookmark(x,w,action,red):
	var b=Button.new()
	add_child(b)
	b.position=Vector2(x-w*.5,563)
	b.size=Vector2(w,42)
	b.focus_mode=FOCUS_NONE
	b.add_theme_font_override("font",serif)
	b.add_theme_font_size_override("font_size",17)
	Paper.mount(b,"tab",4,red)
	b.pressed.connect(action)
	return b

func local(ro,en):
	return en if TranslationServer.get_locale().begins_with("en") else ro

func open():
	h.velvet.page_fx.flip()
	h.dialog.hide()
	h.mode="album"
	leaf_id=Leaf.CARDS
	var found=h.data.found_cards
	selected=0 if found.is_empty() else found.back()
	for id in slots.size():
		slots[id].accessibility_name=tr(R.TITLES[id]) if id in found else local("Carte nedescoperită","Undiscovered card")+" %02d"%(id+1)
	pending.clear()
	for id in found:
		if not art.has(id):pending.append(id)
	set_process(not pending.is_empty())
	show()
	refresh()

func close():
	h.velvet.page_fx.flip(true)
	hide()
	set_process(false)
	h.velvet.release_room()
	h.journey()

func show_leaf(which):
	h.velvet.page_fx.flip(which<leaf_id)
	leaf_id=which
	refresh()

func switch_leaf():
	show_leaf(Leaf.CARDS if achievements else Leaf.BADGES)

func switch_stats():
	show_leaf(Leaf.CARDS if leaf_id==Leaf.STATS else Leaf.STATS)

func refresh():
	for b in slots:b.visible=leaf_id==Leaf.CARDS
	back.text=local("‹   Jurnal    ·    Esc","‹   Journal    ·    Esc")
	var tarot="‹    "+local("Cărți de tarot","Tarot cards")
	numbers.text=tarot if leaf_id==Leaf.STATS else local("Statistici","Statistics")+"    ›"
	turn.text=tarot if achievements else (local("Realizări","Achievements")+"    %d / %d    ›"%[h.data.badges.size(),Ledger.DUELS.size()+Ledger.FEATS.size()])
	queue_redraw()

func choose(id):
	if id==selected:return
	selected=id
	h.sound("carte",-13)
	queue_redraw()

func handle(e):
	if e.is_action_pressed("ui_cancel"):
		close()
	elif e is InputEventKey and e.pressed:
		var key=e.keycode if e.keycode else e.physical_keycode
		if key==KEY_TAB and not e.echo:show_leaf(posmod(leaf_id+(-1 if e.shift_pressed else 1),Leaf.size()))
		elif leaf_id==Leaf.CARDS:
			match key:
				KEY_LEFT:choose(wrapi(selected-1,0,slots.size()))
				KEY_RIGHT:choose(wrapi(selected+1,0,slots.size()))
				KEY_UP:
					var above=selected-COLS
					if above<0:
						above=selected
						while above+COLS<slots.size():above+=COLS
					choose(above)
				KEY_DOWN:choose(selected+COLS if selected+COLS<slots.size() else selected%COLS)

func _process(_dt):
	# Cache display-sized mipmaps only for discovered cards. Most originals are 1k × 1.5k.
	var id=pending.pop_back()
	var tex:Texture2D=load(R.art(id))
	if DisplayServer.get_name()!="headless":
		var picture=tex.get_image()
		if picture and (not picture.is_compressed() or picture.decompress()==OK):
			picture.resize(360,540,Image.INTERPOLATE_BILINEAR)
			picture.generate_mipmaps()
			tex=ImageTexture.create_from_image(picture)
	art[id]=tex
	if pending.is_empty():set_process(false)
	queue_redraw()

func label(s,x,y,w,px,col=INK,font=null,align=HORIZONTAL_ALIGNMENT_CENTER):
	var f:Font=font if font else serif
	while px>11 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:px-=1
	draw_string(f,Vector2(x,y),s,align,w,px,col)

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func heading(x,title,count=""):
	if count.is_empty():label(title,x-206,165,412,27)
	else:
		label(title,x-205,165,312,26,INK,serif,HORIZONTAL_ALIGNMENT_LEFT)
		label(count,x+103,164,101,20,WINE,serif,HORIZONTAL_ALIGNMENT_RIGHT)
	for side in [-1,1]:
		draw_line(Vector2(x+side*12,176),Vector2(x+side*203,176),LINE,1.5,true)
		diamond(Vector2(x+side*8,176),2.6,WINE)
	diamond(Vector2(x,176),4.8,WINE)

func _draw():
	# Two writing leaves, keeping the binding and embroidered margins of the menu.
	var leaf=Rect2(0,0,640,720)
	var src=Rect2(Vector2.ZERO,Paper.STOCK.get_size()*Vector2(.5,1.))
	draw_texture_rect_region(Paper.STOCK,leaf,src)
	draw_set_transform(Vector2(1280,0),0,Vector2(-1,1))
	draw_texture_rect_region(Paper.STOCK,leaf,src)
	draw_set_transform(Vector2.ZERO)
	if leaf_id==Leaf.STATS:
		draw_statistics()
		return
	if achievements:
		draw_badges()
		return
	var found=h.data.found_cards
	heading(LEFT,local("Cărți de tarot","Tarot cards"),"%d / %d"%[found.size(),slots.size()])
	for id in slots.size():
		var rect=slots[id].get_rect()
		if id==selected or slots[id].is_hovered():
			box(rect.grow(4),WINE if id==selected else BRONZE,7)
			box(rect.grow(2),Color("ffda85"),6)
		face(id,rect)
	# The last grid position holds the index of the open page.
	var c=slots.back().get_rect().get_center()+Vector2(53,0)
	diamond(c+Vector2(0,-21),4,WINE)
	label("%02d"%(selected+1),c.x-29,c.y+7,58,21,BRONZE)
	diamond(c+Vector2(0,21),4,WINE)
	draw_detail()

func box(rect,fill,r):
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.set_corner_radius_all(r)
	draw_style_box(style,rect)

func face(id,rect):
	var k=rect.size.x/57.
	box(Rect2(rect.position+Vector2(1,2)*k,rect.size),Color("4a1f1050"),roundi(4*k))
	if id in h.data.found_cards:
		if art.has(id):draw_texture_rect(art[id],rect,false)
		else:box(rect,Color("d59848"),4)
		if h.rank_of(id)==4:draw_rect(rect.grow(1),Color("ffc74d"),false,2.,true)
		return
	box(rect,Color("0a090b"),roundi(4*k))
	var edge=Color("795633")
	var gold=Color("cca05b")
	draw_rect(rect.grow(-3*k),edge,false,maxf(1.,.51*k),true)
	var c=rect.get_center()
	for side in [-1,1]:
		diamond(c+Vector2(0,side*30)*k,2.1*k,edge)
		draw_line(c+Vector2(0,side*26)*k,c+Vector2(0,side*21)*k,edge,.65*k,true)
	var corners=PackedVector2Array()
	for step in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
		corners.append(c+step*Vector2(15,21)*k)
	draw_polyline(corners,edge,.67*k,true)
	draw_arc(c+Vector2(0,-2)*k,3.8*k,PI,TAU,22, gold,1.45*k,true)
	box(Rect2(c+Vector2(-5.6,-2)*k,Vector2(11.2,9)*k),gold,roundi(1.3*k))
	draw_circle(c+Vector2(0,1.8)*k,1.3*k,Color.BLACK,true,-1,true)
	draw_line(c+Vector2(0,2)*k,c+Vector2(0,5)*k,Color.BLACK,1.2*k,true)

func draw_detail():
	var known=selected in h.data.found_cards
	heading(RIGHT,tr(R.TITLES[selected]) if known else local("Carte nedescoperită","Undiscovered card"))
	face(selected,Rect2(RIGHT-85,189,170,255))
	var note=local("Primești cărți în dueluri sau în dar de la Mița. Cele descoperite rămân aici chiar și după ce le joci sau le vinzi.","Earn cards in duels or as gifts from Mița. They stay here even after you play or sell them.")
	var caption=local("Cartea %02d","Card %02d")%(selected+1)
	if known:
		var rank=h.rank_of(selected)
		caption=tr(h.DRINKS[selected])+local("    ·    Rang %s    ·    Minim %d","    ·    Rank %s    ·    Min %d")%[h.Book.NAMES[rank-1],h.needs(selected)]
		note=h.effect(selected)
		var path=h.L.branch(h.data,selected)
		if path:note=h.L.name_for(selected,path)+" · "+note
	label(caption,RIGHT-208,473,416,17,WINE)
	var px=16
	while px>13 and body.get_multiline_string_size(note,HORIZONTAL_ALIGNMENT_CENTER,402,px).y>71:px-=1
	draw_multiline_string(body,Vector2(RIGHT-201,498),note,HORIZONTAL_ALIGNMENT_CENTER,402,px,-1,INK)

# Entries use stable achievement IDs so changing language never changes a save.
const VICTORIES=[
	["Prima palmă","First slap"],["Lupu n-a lătrat","Lupu kept quiet"],
	["Nicovala a cedat","Cracked anvil"],["La vânătoare","On the hunt"],
	["Asul din mânecă","Ace up your sleeve"],["Cheia de gheață","Key of ice"],
	["Din partea casei","On the house"],["Stăpânul Someșului","Master of the Someș"]]
const TALES={
	"legend":["Foiță de aur","Gold leaf","Alege o evoluție legendară.","Choose a legendary evolution."],
	"heirs":["Moștenirea hanului","The inn’s legacy","Descoperă cele 8 cărți noi.","Discover all 8 signature cards."],
	"first":["Prima filă","First page","Primește o carte de tarot.","Get your first tarot card."],
	"all":["Album complet","Full album","Descoperă toate cele 31 de cărți.","Discover all 31 tarot cards."],
	"chess":["Șah mat","Checkmate","Câștigă la șah cu Răzvan.","Beat Răzvan at chess."],
	"pages":["Trei încercări","Three trials","Câștigă toate cele trei file de la vr.","Win all three pages from vr."],
	"friend":["Pe placul Miței","Mița’s favourite","Câștigă încrederea Miței (60/100).","Reach 60 trust with Mița."],
	"thread":["Firul roșu","The red thread","Adună cele patru mărturii.","Collect all four testimonies."],
	"stories":["La gura sobei","By the hearth","Află cele patru povești ale hanului.","Hear all four stories of the inn."],
	"ending":["Ultimul rând","The last line","Descoperă un final al poveștii.","Discover an ending."]}

func litres(ml):
	var amount="%.2f"%(ml*.001)
	return local(amount.replace(".",","),amount)+" L"

func figures(x,first,a,second,b,rows,foot):
	for j in 2:
		var mid=x-102+j*204
		label(first if not j else second,mid-98,237,196,34,WINE)
		label(a if not j else b,mid-99,263,198,16,INK,body)
	draw_line(Vector2(x,207),Vector2(x,265),LINE,1,true)
	diamond(Vector2(x,235),5,BRONZE)
	for i in rows.size():
		var y=319+46*i
		draw_line(Vector2(x-196,y-29),Vector2(x+196,y-29),LINE,1,true)
		diamond(Vector2(x-189,y-6),4,WINE)
		label(rows[i][0],x-173,y,239,17,INK,serif,HORIZONTAL_ALIGNMENT_LEFT)
		label(rows[i][1],x+68,y,125,18,WINE,serif,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(x-196,474),Vector2(x+196,474),LINE,1,true)
	draw_multiline_string(body,Vector2(x-198,503),foot,HORIZONTAL_ALIGNMENT_CENTER,396,15,-1,INK)

func draw_statistics():
	var s=h.data.totals
	heading(LEFT,local("Mâna ta","Your hand"))
	heading(RIGHT,local("Nota de plată","Your tab"))
	var accuracy="%.1f%%"%(100.*s.valid/s.slaps) if s.slaps else "—"
	figures(LEFT,str(s.slaps),local("Palme date","Slaps"),h.History.mean_ms(s),local("Reacție medie","Average reaction"),[
		[local("Palme corecte","Valid slaps"),str(s.valid)],
		[local("Palme greșite","False slaps"),str(s.slaps-s.valid)],
		[local("Precizie","Accuracy"),local(accuracy.replace(".",","),accuracy)],
		[local("Cel mai bun timp","Fastest reaction"),"%d ms"%roundi(s.best_us*.001) if s.valid else "—"]
	],local("Cronometrul pornește la întoarcerea cărții. Doar palmele corecte intră în medie.","Timing starts when the card turns over. Only valid slaps count towards the average."))
	figures(RIGHT,litres(h.History.volume(s)),local("Volum estimat","Estimated volume"),str(s.spent)+" lei",local("Bani cheltuiți","Money spent"),[
		[local("Cești","Cups")+"   ·   %d ml"%h.History.CUP_ML,str(s.cups)],
		[local("Păhărele","Shots")+"   ·   %d ml"%h.History.SHOT_ML,str(s.shots)],
		[local("Halbe de bere","Beers")+"   ·   %d ml"%h.History.BEER_ML,str(s.beers)],
		[local("Apă","Water")+"   ·   Artesia",litres(s.water_ml)]
	],local("Apa intră în total. Un amestec de la bar se numără ca o singură ceașcă.","Water counts towards the total. A mixed drink at the bar counts as a single cup."))

func draw_badges():
	for keys in [Ledger.DUELS,Ledger.FEATS]:
		var duel=keys==Ledger.DUELS
		var x=LEFT if duel else RIGHT
		var count=0
		for i in keys.size():
			var key=keys[i]
			var done=key in h.data.badges
			if done:count+=1
			var y=205+i*(46 if duel else 36)
			var title:String
			var desc:String
			if duel:
				title=local(VICTORIES[i][0],VICTORIES[i][1])
				var foe="Cipri" if key==6 else h.CAST_NAMES[key]
				desc=local("Învinge-l pe ","Defeat ")+foe+"."
				var emblem=h.table_fx.icon(key)
				var center=Vector2(x-184,y)
				if key in [6,7]:
					var points=PackedVector2Array()
					var uv=PackedVector2Array()
					for direction in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
						points.append(center+direction*17)
						uv.append((emblem.region.get_center()+direction*emblem.region.size*.5)/emblem.atlas.get_size())
					diamond(center,18,BRONZE)
					draw_polygon(points,PackedColorArray([Color.WHITE if done else Color(.25,.2,.16,.48)]),uv,emblem.atlas)
				else:
					draw_texture_rect(emblem,Rect2(x-203,y-19,38,38),false,Color.WHITE if done else Color(.27,.2,.17,.48))
			else:
				var entry=TALES[key]
				title=local(entry[0],entry[1])
				desc=local(entry[2],entry[3])
				var center=Vector2(x-184,y)
				diamond(center,17,WINE if done else LINE)
				diamond(center,14,Paper.CREAM)
				label("%02d"%(i+1),x-199,y+5,30,13,WINE if done else BRONZE)
			label(title,x-152,y-1,312,18,WINE if done else INK,serif,HORIZONTAL_ALIGNMENT_LEFT)
			label(desc,x-152,y+16,312,14,INK,body,HORIZONTAL_ALIGNMENT_LEFT)
			var mark=Vector2(x+184,y)
			draw_circle(mark,11,WINE if done else LINE,done,-1. if done else 1.5,true)
			if done:
				draw_polyline(PackedVector2Array([mark+Vector2(-6,0),mark+Vector2(-2,4),mark+Vector2(6,-5)]),Paper.CREAM,2.4,true)
			if i+1<keys.size():draw_line(Vector2(x-203,y+(23 if duel else 19)),Vector2(x+203,y+(23 if duel else 19)),LINE,1,true)
		heading(x,local("Dueluri","Duels") if duel else local("Prin han","Around the inn"),"%d / %d"%[count,keys.size()])
