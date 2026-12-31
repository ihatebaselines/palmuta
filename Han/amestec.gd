extends Control
const Paper=preload("res://Han/hartie.gd")
var h
var drag=-1
var bank
var recipes=[]
const PRESETS=[
	["Bora polară",8,[0.,.35,1.,.32,0.,0.,0.,0.,1.,.43,0.,0.]],
	["Ploaie de sticlă",10,[.66,.91,0.,0.,0.,0.,.23,0.,0.,0.,1.,0.]],
	["Jar sub podea",11,[0.,0.,0.,0.,.35,.67,0.,.84,0.,0.,0.,1.]]
]
const TOP=141
const STEP=43
const LEFT=224
const RIGHT=397

func button(title,rect,action,main=false):
	var b=Button.new()
	b.text=title
	b.position=rect.position
	b.size=rect.size
	b.focus_mode=FOCUS_NONE
	b.add_theme_font_override("font",h.velvet.serif)
	b.add_theme_font_size_override("font_size",16)
	add_child(b)
	Paper.mount(b,"tab",5,main)
	b.pressed.connect(action)
	return b

func setup(game):
	h=game
	name="Amestec"
	z_index=12
	position=Vector2(744,37)
	size=Vector2(502,646)
	Paper.mount(self,"note",15)
	bank=button("1 / 2   ›",Rect2(362,24,106,38),flip_bank)
	for i in PRESETS.size():
		recipes.append(button(PRESETS[i][0],Rect2(74,316+46*i,354,42),preset.bind(i)))
	button("Toate  ·  C",Rect2(34,509,125,41),h.preview_key.bind(KEY_C))
	button("Șterge  ·  R",Rect2(168,509,136,41),h.preview_key.bind(KEY_R))
	button("Privește  ·  Tab",Rect2(313,509,155,41),h.fx_toggle)
	button("Încearcă în han",Rect2(34,563,263,48),h.try_mix,true)
	button("Înapoi  ·  Esc",Rect2(306,563,162,48),h.exit_fx)

func flip_bank():
	drag=-1
	h.test_style=0 if h.test_style>=8 else 8
	h.fx_page()

func preset(i):
	h.test_style=PRESETS[i][1]
	h.test_mix=PackedFloat32Array(PRESETS[i][2])
	h.fx_page()

func refresh():
	bank.text="‹   2 / 2" if h.test_style>=8 else "1 / 2   ›"
	for b in recipes:b.visible=h.test_style>=8
	queue_redraw()

func _gui_input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		drag=-1
		if e.pressed:
			var i=roundi((e.position.y-TOP)/STEP)
			var bank_offset=8 if h.test_style>=8 else 0
			if i>=0 and i<mini(8,h.test_mix.size()-bank_offset):
				i+=bank_offset
				h.test_style=i
				if e.position.x>LEFT-12:drag=i
				else:h.test_mix[i]=1. if h.test_mix[i]==0 else 0.
				refresh()
	if drag>=0 and (e is InputEventMouseMotion or e is InputEventMouseButton):
		h.test_mix[drag]=clampf(snappedf((e.position.x-LEFT)/(RIGHT-LEFT),.05),0.,1.)
		refresh()

func label(s,x,y,w,font,col=Paper.INK,align=HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(h.velvet.serif,Vector2(x,y),tr(s),align,w,font,col)

func _draw():
	label("PROBĂ    ◆    F9",30,44,442,15,Paper.WINE)
	label("Amestecul tău",30,83,442,33)
	draw_line(Vector2(50,103),Vector2(452,103),Color("ae754a"),1.3,true)
	var start=8 if h.test_style>=8 else 0
	for i in range(start,mini(start+8,h.test_mix.size())):
		var y=TOP+(i-start)*STEP
		var amount=h.test_mix[i]
		var x=lerpf(LEFT,RIGHT,amount)
		var col=Paper.WINE if i==h.test_style else Paper.INK
		if i==h.test_style:label("◆",17,y+5,18,11,col)
		label(h.EFFECTS[i],39,y+6,180,16,col,HORIZONTAL_ALIGNMENT_LEFT)
		draw_line(Vector2(LEFT,y),Vector2(RIGHT,y),Color("be9673"),5,true)
		if amount>0:draw_line(Vector2(LEFT,y),Vector2(x,y),Paper.WINE,5,true)
		draw_circle(Vector2(x,y),8,col,true,-1.,true)
		draw_circle(Vector2(x,y),3,Paper.CREAM,true,-1.,true)
		label("%d%%"%roundi(amount*100),407,y+6,61,16,col,HORIZONTAL_ALIGNMENT_RIGHT)
	var names=[]
	for k in h.GLASS_STYLE.size():
		if h.GLASS_STYLE[k]==h.test_style:names.append(h.DRINKS[k])
	label("  ·  ".join(names),23,486,456,15,Paper.WINE)
