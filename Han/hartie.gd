extends Control
# A single cut of paper for every size of note, button or bookmark.
const STOCK=preload("res://Han/Foaie.png")
const INK=Color("14264c")
const WINE=Color("90201a")
const CREAM=Color("ffedc5")
var kind:String
var host:Control
var primary:bool

static func mount(o:Control,k:String,pad:float,main=false):
	var skin=new()
	skin.kind=k
	skin.host=o
	skin.primary=main
	skin.mouse_filter=MOUSE_FILTER_IGNORE
	skin.show_behind_parent=true
	skin.name="Hartie"
	# Keep the backing out of container layout and paint beneath its children.
	if o is Container:
		o.draw.connect(skin.on_repaint)
		o.add_child(skin, false, Node.INTERNAL_MODE_BACK)
		skin.show_behind_parent=false
		skin.mouse_filter=MOUSE_FILTER_IGNORE
		skin.hide()
	else:
		o.add_child(skin,false,Node.INTERNAL_MODE_BACK)
		skin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var clear=StyleBoxEmpty.new()
	clear.set_content_margin_all(pad)
	if o is Button:
		for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
			o.add_theme_stylebox_override(state,clear)
		for state in ["font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
			o.add_theme_color_override(state,CREAM)
		o.add_theme_color_override("font_disabled_color",Color("785e51"))
		o.add_theme_color_override("font_color",CREAM if main else INK)
		o.add_theme_constant_override("outline_size",0)
		o.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		for signal_name in ["mouse_entered","mouse_exited","focus_entered","focus_exited","button_down","button_up"]:
			o.connect(signal_name,skin.queue_redraw)
		o.visibility_changed.connect(skin.queue_redraw)
	else:
		o.add_theme_stylebox_override("panel" if o is PanelContainer else "normal",clear)
		if o is Label:o.add_theme_color_override("font_color",INK)
	return skin

func on_repaint():
	if not host.get_meta("on_page",false):paint(host)

func _draw():
	if not host is Container:paint(self)

func paint(g):
	var s=host.size
	if s.x<10 or s.y<10:return
	var is_btn=host is Button
	var big=kind=="note"
	var slim=kind=="line"
	var enabled=not is_btn or not host.disabled
	var over=is_btn and enabled and (host.is_hovered() or host.has_focus() or host.button_pressed)
	var red=enabled and (over or primary)
	var r=minf(s.y*.36,17. if big else 12.)
	var pts=PackedVector2Array()
	var uvs=PackedVector2Array()
	var c=s*.5
	var ink=CREAM if red else INK
	# Bevels, uneven edges and a narrow rim. UVs stay on the blank left page.
	for side in 4:
		var angle=side*PI*.5
		var forward=Vector2.RIGHT.rotated(angle)
		var out=Vector2.UP.rotated(angle)
		var w=absf(c.dot(forward))
		var d=absf(c.dot(out))
		var steps=maxi(4,int(w*.23))
		for j in steps+1:
			var u=float(j)/steps
			var nick=(.74*sin(j*1.83+side*7)+.62*cos(j*.45+side*6.))*sin(PI*u)
			var p=c+out*(d-1+nick)+forward*lerpf(-w+r,w-r,u)
			pts.append(p)
			uvs.append((Vector2(257,231)+p/s*Vector2(496,524))/STOCK.get_size())
		if not big:
			for j in range(1,6):
				var t=j*PI/12.
				var p=c+forward*(w-r+(r-1)*sin(t))+out*(d-r+(r-1)*cos(t))
				pts.append(p)
				uvs.append((Vector2(257,231)+p/s*Vector2(496,524))/STOCK.get_size())
	var tint=(Color("bd3225") if over else Color("9f241b")) if red else (Color.WHITE if enabled else Color("d2c4b8"))
	if over and host.button_pressed:tint=Color("801b17")
	if not slim:
		for k in [6,3,1]:
			g.draw_colored_polygon(Transform2D(0.,Vector2(0,k*(1.4 if big else .6)))*pts,Color(.11,.038,.015,.16))
	g.draw_polygon(pts,[tint],uvs,STOCK)
	pts.append(pts[0])
	g.draw_polyline(pts,Color("641d11") if red else Color("a26230"),1.7,true)
	var inner=Transform2D(0.,Vector2(1.-10./s.x,1.-9./s.y),0.,Vector2(5.,4.5))*pts
	g.draw_polyline(inner,Color("f7b466") if red else Color("aa63348e"),1.,true)
	if big:
		for i in [-1,1]:
			for j in [-1,1]:
				sprig(g,c+(c-Vector2(14,15))*Vector2(i,j),Vector2(-i,-j))
	elif s.x>230 and is_btn:
		for i in [-1,1]:
			var p=c+Vector2((c.x-18)*i,0)
			diamond(g,p,4,ink)
			for j in [-1,1]:
				leaf(g,p+Vector2(-i*3,j*2),Vector2(-i*8,j*6),ink)
	elif slim and s.x>370:
		for i in [-1,1]:
			var p=c+Vector2((c.x-16)*i,0)
			diamond(g,p,3,WINE)

func diamond(g,p,r,col):
	g.draw_colored_polygon([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r],col)
func leaf(g,p,v,col):
	var n=v.orthogonal()*.22
	g.draw_colored_polygon([p,p+v*.44+n,p+v*.71+n*.65,p+v,p+v*.6-n,p+v*.27-n*.74],col)
func sprig(g,p,d):
	var blue=Color("1d3869")
	diamond(g,p,4.6,WINE)
	for a in 2:
		var axis=Vector2(d.x,0) if a==0 else Vector2(0,d.y)
		var side=Vector2(0,d.y) if a==0 else Vector2(d.x,0)
		g.draw_line(p+axis*6,p+axis*39,blue,1.3,true)
		for j in 3:
			var q=p+axis*(8+j*10)
			leaf(g,q,axis*10+side*(8-j*2),blue)
			leaf(g,q+axis*3,axis*8-side*4,blue)
		g.draw_circle(p+axis*42,2.1,WINE)
