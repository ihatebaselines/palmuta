extends "res://Han/C1/lupta.gd"

const SKY=preload("res://Han/C1/Iarna.png")
const WOOD=preload("res://Han/C1/Punte.png")
const TEAM=[preload("res://Han/C1/Purcar.png"),preload("res://Han/C1/Matei.png")]
const TINT=[Color("64ffe4"),Color("ff685d")]
const HALO=[Color("008aa6"),Color("c01c45")]
const IVORY=Color("fff1cb")
const INK=Color("16142d")
const GOLD=Color("ffc45d")
const FRAME=362
# A few scarf tips extend across nominal cell boundaries in Matei's atlas.
const CUTS=[0,362,724,1086,1448,0,323,709,1061,1448,0,353,727,1044,1448]
# Anchor at the planted foot. Poses 8 and 9 lean into the strike, 11 leans back.
const ANCHOR=[
	[Vector2(174,350),Vector2(175,341),Vector2(174,348),Vector2(177,345),
	Vector2(163,350),Vector2(173,323),Vector2(174,340),Vector2(176,340),
	Vector2(158,351),Vector2(123,350),Vector2(158,348),Vector2(187,336)],
	[Vector2(190,348),Vector2(173,338),Vector2(183,347),Vector2(169,342),
	Vector2(173,349),Vector2(194,338),Vector2(174,341),Vector2(177,340),
	Vector2(164,350),Vector2(135,350),Vector2(171,348),Vector2(198,338)]]
var center=Vector2(640,360)
var zoom=1.
var world_origin=Vector2.ZERO

func tick(dt):
	super.tick(dt)
	if h.motion!=0:return
	var focus=(a.pos+b.pos)*.5
	var span=absf(a.pos.x-b.pos.x)
	var near=not waiting and a.out<=0. and b.out<=0. and minf(a.pos.y,b.pos.y)>205. and maxf(a.pos.y,b.pos.y)<614.
	var target=1.+.21*(1.-smoothstep(395.,960.,span)) if near else 1.
	if minf(a.pos.x,b.pos.x)<155. or maxf(a.pos.x,b.pos.x)>1125.:target=1.
	zoom=lerpf(zoom,target,1.-exp(-dt*(9. if target<zoom else 3.)))
	var offset=Vector2((focus.x-640.)*.56,(focus.y-422.)*.56)
	var limit=Vector2(640,360)*(1.-1./zoom)
	center=Vector2(640,360)+(center-Vector2(640,360)).lerp(offset,1.-exp(-dt*5.)).clamp(-limit,limit)

func paint(ui):
	var parallax=(Vector2(640,360)-center)*.18
	ui.draw_texture_rect(SKY,Rect2(Vector2(-19,-11)+parallax,Vector2(1318,742)),false)
	flakes(ui,48,1.,.57)
	var shake=Vector2.ZERO
	if h.motion==0:
		shake=Vector2(sin(clock*233.),cos(clock*141.))*freeze*58.
	var origin=Vector2(640,360)-center*zoom+shake
	world_origin=origin
	ui.draw_set_transform(origin,0,Vector2.ONE*zoom)
	for i in DECKS.size():
		var d=DECKS[i]
		var main=i==0
		var frame=Rect2(0,63,2164,288) if main else Rect2(605,481,953,222)
		var dy=18. if main else 11.
		ui.draw_texture_rect_region(WOOD,Rect2(d.x-8,d.z-dy,d.y-d.x+16,119 if main else 67),frame)
		if main:
			for x in [453,827]:
				for n in 5:ui.draw_circle(Vector2(x,d.z+82),9+n*5,Color(1.,.57,.14,.048+sin(clock*3.1+x)*.009))
	for f in [a,b]:
		if f.out<=0.:shadow(ui,f)
	# Paint the attacking silhouette in front.
	if a.move_id:
		actor(ui,b)
		actor(ui,a)
	else:
		actor(ui,a)
		actor(ui,b)
	for c in cues:sparks(ui,c)
	ui.draw_set_transform(Vector2.ZERO)
	flakes(ui,26,2.,.83)
	if not (done or lost):
		for f in [a,b]:
			if f.out>0.:continue
			var point=origin+(f.pos+Vector2.UP*128.)*zoom
			if point.y<94.:
				if f.pos.y<91.:marker(ui,point.clamp(Vector2(19,100),Vector2(1261,586)),f.id)
			elif f.invul>0. or waiting or elapsed<2.8 or absf(a.pos.x-b.pos.x)>144.:
				marker(ui,point,f.id)
	hud(ui,a)
	hud(ui,b)
	if lost or done:
		banner(ui,"Purcar a câștigat!" if done else "Matei a câștigat","Înapoi la han" if done else "Înapoi la han   ·   −%d lei"%loss_cost(),done)
	elif waiting:
		banner(ui,"Puntea din C1","Două vieți fiecare. La înfrângere pierzi până la %d lei."%LOSS_FEE,true)
		caption(ui,h.binds.text(KEY_SPACE)+"   ·   Luptă",480,665,320,23,IVORY)
	elif perfect>0.:
		caption(ui,"Eschivă perfectă!",424,137,432,25,TINT[0])
	elif ko>0.:
		caption(ui,"Matei punctează" if last_ko==0 else "Purcar punctează",368,150,544,26,GOLD)
	elif intro>0.:
		caption(ui,"Luptă!",432,359,416,42,IVORY)
	elif rush:
		caption(ui,"Lovituri întărite",458,64,364,19,GOLD)
	else:
		caption(ui,"C1   /   %02d:%02d"%[floori(elapsed/60.),int(elapsed)%60],516,54,248,19,IVORY)
	if help>0.:
		ui.draw_rect(Rect2(210,605,860,93),Color("12132bed"))
		ui.line(h.binds.hints("A / D   mișcare     ·     Spațiu   săritură dublă     ·     S   cobori     ·     Shift   eschivă",true),230,641,820,18)
		ui.line(h.binds.hints("J   pumn      ·      K   palmă      ·      W + K   upercut      ·      S + K   plonjon",true),230,676,820,18)
	elif not (lost or done):
		caption(ui,h.binds.text(KEY_TAB)+"    Comenzi",1032,682,233,17,IVORY)

func marker(ui,p,k):
	ui.draw_colored_polygon(PackedVector2Array([p+Vector2(-12,-11),p+Vector2(12,-11),p+Vector2(0,4)]),INK)
	ui.draw_colored_polygon(PackedVector2Array([p+Vector2(-7,-9),p+Vector2(7,-9),p]),TINT[k])

func caption(ui,t,x,y,w,font,c):
	var face=h.velvet.serif
	ui.draw_string_outline(face,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_CENTER,w,font,6,INK)
	ui.line(t,x,y,w,font,c)

func banner(ui,t,sub,victory):
	var rim=GOLD if victory else TINT[1]
	var points=PackedVector2Array([Vector2(392,288),Vector2(888,288),Vector2(914,336),Vector2(888,384),Vector2(392,384),Vector2(366,336),Vector2(392,288)])
	ui.draw_colored_polygon(points.slice(0,6),Color("181532f6"))
	ui.draw_polyline(points,rim,2.,true)
	for x in [397,883]:diamond(ui,Vector2(x,336),7.,rim)
	ui.line(t,420,336,440,34,IVORY)
	ui.line(sub,402,365,476,18,rim)

func diamond(ui,p,r,c):
	ui.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func hud(ui,f):
	var k=f.id
	var x=36 if k==0 else 916
	var points=PackedVector2Array([Vector2(x+13,22),Vector2(x+315,22),Vector2(x+329,36),Vector2(x+329,87),Vector2(x+315,101),Vector2(x+13,101),Vector2(x,87),Vector2(x,36),Vector2(x+13,22)])
	ui.draw_colored_polygon(points.slice(0,8),Color("181531ec"))
	ui.draw_polyline(points,TINT[k],2.,true)
	var mirror=1.-2.*k
	ui.draw_set_transform(Vector2(x+(49 if k==0 else 278),62),0,Vector2(mirror,1))
	ui.draw_texture_rect_region(TEAM[k],Rect2(-37,-34,73,68),Rect2(68 if k==0 else 81,5,220,205))
	ui.draw_set_transform(Vector2.ZERO)
	var column=x+(86 if k==0 else 12)
	var dx=column+(0 if k==0 else 98)
	ui.line("Purcar" if k==0 else "Matei",dx,57,132,26,IVORY)
	var hot=IVORY.lerp(Color("ff5935"),smoothstep(15.,101.,f.damage))
	ui.line("%d%%"%f.damage,column+(126 if k==0 else 0),77,103,30,hot)
	for i in 2:
		var dot=Vector2(dx+38+30*i,79)
		diamond(ui,dot,11.,HALO[k] if f.lives>i else Color("524b63"))
		diamond(ui,dot,7.,TINT[k] if f.lives>i else INK)
		if f.lives>i:diamond(ui,dot,3.,IVORY)
	var fill=clampf(1.-f.cooldown/.88,0.,1.)
	ui.draw_rect(Rect2(x+20,96,287*fill,3),TINT[k])
	if f.flurry>=2 and f.decay>0. and not (done or lost):
		caption(ui,"× %d  lovituri"%f.flurry,x,133,328,21,TINT[k])

func shadow(ui,f):
	var floor_height=999.
	for deck in DECKS:
		if deck.x<=f.pos.x and f.pos.x<=deck.y and deck.z>=f.pos.y:floor_height=minf(floor_height,deck.z)
	if floor_height>800.:return
	ui.draw_set_transform(world_origin+Vector2(f.pos.x,floor_height)*zoom,0.,Vector2(1.,.19)*zoom)
	ui.draw_circle(Vector2.ZERO,39.-minf(20.,(floor_height-f.pos.y)*.07),Color("28154988"))
	ui.draw_set_transform(world_origin,0.,Vector2.ONE*zoom)

func pose(f):
	if f.hurt>0.:return 11
	if f.evade>0.:return 6
	if f.move_id:
		if f.age<MOVES[f.move_id][0]:return 7 if f.move_id!=LIFT else 6
		if f.age<MOVES[f.move_id][0]+MOVES[f.move_id][1]+.093:return [0,8,9,10,9][f.move_id]
		return 6 if f.move_id==DIVE else 0
	if f.floor_id<0:return 4 if f.v.y<0. else 5
	if f.landed>0.:return 6
	if absf(f.v.x)>33.:return [1,2,3,2][floori(f.stride/30.)%4]
	return 0

func actor(ui,f):
	if f.out>0.:return
	var cell=pose(f)
	var k=f.id
	var mirror=f.face
	var region=Rect2(FRAME*(cell%4),FRAME*(cell>>2),FRAME,FRAME)
	var origin=ANCHOR[k][cell]
	if k==1:
		var idx=cell+(cell>>2)
		origin.x-=CUTS[idx]-region.position.x
		region.position.x=CUTS[idx]
		region.size.x=CUTS[idx+1]-CUTS[idx]
	var side=Vector2(1. if mirror>0 else -1.,1.)
	var factor=.349
	var target=Rect2(-origin*factor,region.size*factor)
	var tint=Color.WHITE
	if f.invul>0. and f.evade<=0.:tint=Color(1.,1.,1.,.69+.24*sin(clock*27.))
	if f.hurt>0. and freeze>0.:tint=Color(1.6,1.26,1.23)
	var sway=Vector2.ZERO
	if cell==0:sway.y=-3.*absf(sin(clock*3.4+k))
	var p=(f.pos+sway).round()
	if f.evade>0. or absf(f.v.x)>520.:
		for i in range(4,0,-1):
			ui.draw_set_transform(world_origin+(p-f.v*.021*i)*zoom,0.,side*zoom)
			ui.draw_texture_rect_region(TEAM[k],target,region,Color(TINT[k],.37-.064*i))
		ui.draw_set_transform(world_origin,0.,Vector2.ONE*zoom)
	if k==1 and f.move_id in [PALM,LIFT,DIVE] and f.age<MOVES[f.move_id][0]:
		var ratio=f.age/MOVES[f.move_id][0]
		var aim=p+Vector2(0,-95)
		ui.draw_circle(aim,14,INK)
		ui.draw_arc(aim,13,-PI*.5,TAU*ratio-PI*.5,26,GOLD,3.,true)
		ui.draw_line(aim+Vector2.UP*7,aim+Vector2.DOWN*2,GOLD,3.)
		ui.draw_circle(aim+Vector2.DOWN*7,2.,GOLD)
	if f.move_id and f.age<MOVES[f.move_id][0] and f.move_id==PALM:
		var u=f.age/MOVES[f.move_id][0]
		var palm=p+Vector2(-35.*mirror,-67.)
		for n in 6:
			var dir=Vector2.from_angle(PI*n/3.+u*1.6)
			ui.draw_line(palm+dir*(43.-21.*u),palm+dir*(28.-19.*u),TINT[k],3.)
	ui.draw_set_transform(world_origin+p*zoom,.34*mirror if f.move_id==DIVE and cell==9 else 0.,side*zoom)
	ui.draw_texture_rect_region(TEAM[k],target,region,tint)
	if f.move_id and cell>=8 and cell<=10:
		var m=MOVES[f.move_id]
		var t=clampf((f.age-m[0])/(m[1]+.093),0.,1.)
		var source=Vector2(5,-57)
		var dir=[0.,0.,-.1,-1.23,1.02][f.move_id]
		var reach=[0.,82.,106.,91.,82.][f.move_id]
		for j in 17:
			var arc=dir+lerpf(-1.,1.,j/17.)+(.41-t)*.92
			var tip=source+Vector2.from_angle(arc)*reach*(.91+.1*t)
			var width=sin(PI*j/17.)*(1.-t)
			ui.draw_line(tip,tip-Vector2.from_angle(arc)*26.*width,Color(TINT[k],.76*(1.-t)),8.)
			ui.draw_line(tip,tip-Vector2.from_angle(arc)*9.*width,Color(1.,1.,.87,1.-t),7.)
	ui.draw_set_transform(world_origin,0.,Vector2.ONE*zoom)

func flakes(ui,n,w,alpha):
	var now=clock if h.motion==0 else 0.
	for i in n:
		var z=w+float(i%3)*.74
		var x=fposmod(i*129.23*w-now*(11.+6.*z)+cos(i*6.37+now)*13.,1280.)
		var y=fposmod(i*53.74*w+now*(13.+9.*z),720.)
		ui.draw_rect(Rect2(x,y,z,z),Color(.97,.98,1.,alpha))

func sparks(ui,c):
	var t=c.t
	if t>.56:return
	var p=c.p
	if c.kind in ["snow","air"]:
		if t>.26:return
		for i in 8:
			var v=Vector2((i-3.5)*75.,-78.-54.*cos(i*4.44))
			ui.draw_rect(Rect2(p+v*t+Vector2.DOWN*448.*t*t,Vector2.ONE*(6.-17.*t)),Color(1.,1.,1.,1.-t*3.74))
		if c.kind=="air":ui.draw_arc(p+Vector2.UP*37,61+t*89,1.,2.14,18,Color(TINT[c.id],1.-3.8*t),5.-13.*t,true)
		return
	if c.kind=="parry":
		for j in 3:
			var u=clampf((t-.05*j)*2.65,0.,1.)
			if u>0. and u<1.:ui.draw_arc(p,30.+u*93.,-1.+j,3.+j,30,Color(TINT[0],1.-u),5.-4.*u,true)
		return
	var big=c.kind=="ko"
	var size=1.75 if big else (.78 if c.kind=="jab" else 1.)
	var phase=clampf(t/(.56 if big else .315),0.,1.)
	if phase>=1.:return
	for i in 15:
		var axis=Vector2.from_angle(i*2.39+.03*c.face)
		var offset=p+axis*(109.+55.*cos(i*4.1))*size*sqrt(phase)
		var color=TINT[c.id] if i%2 else IVORY
		ui.draw_line(offset-axis*size*30.*(1.-phase),offset,Color(color,1.-phase),6.*(1.-phase),true)
	if phase<.51:
		for j in 2:
			var points=PackedVector2Array()
			for i in 22:
				var radius=(14. if i%2 else 63.+sin(i*7.6)*29.)*(1.-phase*1.95)*size*(1.-.33*j)
				points.append(p+Vector2.from_angle(i*PI/11.)*radius)
			ui.draw_colored_polygon(points,HALO[c.id] if not j else IVORY)
	if big:ui.draw_arc(p,24.+195.*phase,0.,TAU,82,Color(GOLD,1.-phase),11.-10.*phase,true)
