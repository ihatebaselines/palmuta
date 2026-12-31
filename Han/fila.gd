extends Control
# A turning sheet is made from thin strips, curled farthest at the free edge.
var h
var snapshot:Texture2D
var age=1.
var side=1.
var length=.49
const BOOK=preload("res://Han/Cartea.png")
func setup(game):
	h=game
	h.hud.add_child(self)
	mouse_filter=MOUSE_FILTER_IGNORE
	z_index=22
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()
func flip(back=false):
	if h.motion==2:return
	age=0.
	side=1. if back else -1.
	snapshot=null
	if DisplayServer.get_name()!="headless":
		var frame=get_viewport().get_texture().get_image()
		if frame and not frame.is_empty():snapshot=ImageTexture.create_from_image(frame)
	length=.54 if h.motion==0 else .28
	h.cue("carte",-9.,.8 if back else 1.15)
	show()
	queue_redraw()
func _process(dt):
	if not visible:return
	age+=dt/length
	if age>=1.:hide()
	queue_redraw()

func strip_at(u,a):
	var angle=a-.39*u*sin(a)
	var lift=sin(angle)*u
	var x=size.x*(.5+side*.424*u*cos(angle))
	return [Vector2(x,size.y*(.07-.102*lift-.014*u)),Vector2(x+side*size.x*(.017*u+.05*lift),size.y*(.91+.076*lift)),angle]

func _draw():
	if age>=1.:return
	var p=smoothstep(.0,1.,age)
	var a=p*PI
	var shadow=sin(a)
	var l=strip_at(0.,a)
	var end=strip_at(1.,a)
	var opacity=1.-smoothstep(.79,1.,age)
	for j in 9:
		var s=Vector2(7.*j*side*shadow,7.*shadow)
		draw_line(end[0]+s,end[1]+s,Color(.11,.04,.01,.095*shadow),16.,true)
	for i in 58:
		var r=strip_at((i+1)/58.,a)
		var x0=.147+float(i)/58.*.259
		var x1=x0+.259/58.
		var light=.92+.13*sin(i*.067+a)-.235*shadow*shadow
		var v=[l[0],r[0],r[1],l[1]]
		var uv=[Vector2(x0,.444),Vector2(x1,.444),Vector2(x1,.666),Vector2(x0,.666)]
		var tex:Texture2D=preload("res://Han/Foaie.png")
		if snapshot and ((not side>0 and r[2]<PI*.5) or (side>0 and r[2]>=PI*.5)):
			tex=snapshot
			var a0=float(i)/58.
			var a1=float(i+1)/58.
			uv=[Vector2(.5-.424*a0,.07-.014*a0),Vector2(.5-.424*a1,.07-.014*a1),Vector2(.5-.441*a1,.91),Vector2(.5-.441*a0,.91)]
		for j in [1,2]:
			if absf((v[j]-v[0]).cross(v[j+1]-v[0]))>.1:
				draw_polygon([v[0],v[j],v[j+1]],[Color(light,light,light,opacity)],[uv[0],uv[j],uv[j+1]],tex)
		l=r
	draw_line(end[0],end[1],Color(.58,.24,.12,opacity),2.,true)
	var rib=strip_at(.93,a)
	draw_line(rib[0].lerp(rib[1],.07),rib[0].lerp(rib[1],.94),Color(.31,.17,.18,opacity*.55),1.,true)
	for i in 33:
		var q=rib[0].lerp(rib[1],.08+i*.0264)
		var w=6.*absf(cos(end[2]))
		var c=Color("942720" if i%2 else "1a3358")
		if w>.01:draw_colored_polygon([q+Vector2.UP*5,q+Vector2.RIGHT*w,q+Vector2.DOWN*5,q+Vector2.LEFT*w],Color(c,opacity))