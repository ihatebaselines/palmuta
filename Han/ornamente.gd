extends Control

var h

func loc(ro,en):
	return h.binds.local(ro,en)

func line(msg,x,y,width,px,col,align=HORIZONTAL_ALIGNMENT_CENTER,serif=false):
	var font=h.velvet.serif if serif else h.velvet.text_font
	while px>12 and font.get_string_size(msg,align,-1,px).x>width:px-=1
	draw_string(font,Vector2(x,y),msg,align,width,px,col)

func box(rect,fill,border,r=7):
	var plate=StyleBoxFlat.new()
	plate.set_corner_radius_all(r)
	plate.bg_color=fill
	plate.set_border_width_all(2)
	plate.border_color=border
	plate.shadow_size=8
	plate.shadow_color=Color(0,0,0,.35)
	draw_style_box(plate,rect)

func crest(p,r,ink):
	for i in 4:
		var a=Vector2.RIGHT.rotated(i*PI*.5)*r
		var b=a.orthogonal()*.25
		draw_colored_polygon([p+a*.12,p+a*.55+b,p+a,p+a*.55-b],ink)
