extends Control

# Chronological cut points. Each accent plays once even if two frames cross a cue.
const HUSH=preload("res://Sunete/Hus.wav")
const BREAK=preload("res://Sunete/Ciob.wav")
const MOTIFS=preload("res://Han/File/Semne.png")
const RUN=preload("res://Distributie/Matei-Fuga.tres")
const BACK=preload("res://Tarot/00-verso.png")
const FIRST=[1.6,1.9,3.8,2.77,3.4,1.54,1.39,2.01,2.32,2.48]
const SECOND=[5.7,4.76,5.75,6.1,6.,4.39,4.74,5.88,5.6,10.22]
const TINT=["ffca62","65e8ff","ffb72e","d150ff","a89aff","ffa831","ff5930","ffe9ba","ed5660","ffb7de"]
var kind
var h
var age=0.
var tone
var cuts=[]
var reduced=false
var confetti=[]
var cards=[]
var tips=[]
var effect
func setup(game,k):
	h=game
	kind=k
	reduced=h.motion!=0
	mouse_filter=MOUSE_FILTER_IGNORE
	h.hud.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.hud.move_child(self,h.hud.get_node("Benzi").get_index())
	tone=Color(TINT[k])
	for base in [FIRST[k],SECOND[k]]:
		for j in 3:cuts.append(base+j*.218)
	var rng=RandomNumberGenerator.new()
	rng.seed=417+k
	for i in 106:
		confetti.append(Vector4(rng.randf()*1500.,rng.randf()*1030.,rng.randf_range(.4,1.9),rng.randf()*TAU))
	for i in 19:
		cards.append([rng.randf_range(.07,.84),rng.randf_range(.52,1.15),rng.randf_range(-6.,6.),rng.randf_range(-.32,.22),rng.randf_range(-.21,.17)])
	for j in 3:
		var snd=AudioStreamPlayer.new()
		snd.bus="EfecteHan"
		add_child(snd)
		tips.append(snd)
	effect=AudioStreamPlayer.new()
	effect.bus="EfecteHan"
	add_child(effect)

func advance(t):
	var last=age
	age=t
	if not h.mute and not h.skip_sound:
		for i in cuts.size():
			if last<cuts[i] and age>=cuts[i]:
				var snd=tips[i%3]
				snd.stream=HUSH
				snd.pitch_scale=[1.14,1.45,.96,1.33,1.5,.84][i]
				snd.volume_db=-13. if kind==9 else -7.
				snd.play()
		if kind in [1,3,4,5,6] and last<cuts[5] and age>=cuts[5]:
			effect.stream=BREAK
			effect.volume_db=-5.
			effect.play()
	queue_redraw()

func emblem(id,pt,diam,rot,alpha=1.):
	if alpha<=0 or diam<=1:return
	draw_set_transform(pt,rot)
	draw_texture_rect_region(MOTIFS,Rect2(-Vector2.ONE*diam*.5,Vector2.ONE*diam),Rect2((id%3)*512,(id/3)*512,512,512),Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func streak(t,signx,dy):
	if t<0 or t>.33:return
	var w=t/.33
	var p=Vector2(640+signx*lerpf(-1120.,1110.,w),360+dy*(w-.5))
	var d=Vector2(signx,dy/2240.)
	var a=Vector2(-d.y,d.x)
	draw_colored_polygon([p,p-d*1140+a*17,p-d*360-a*10],Color(tone,.76))
	draw_line(p,p-d*847,Color(1,.95,.77,.9),3.7,true)
	for j in 13:
		var end=p-a*(j-6)*11
		draw_line(end-d*(87+j*13),end-d*(330+270*cos(j)),Color(tone,.5),1.2,true)

func fling(t):
	if t<0 or t>2.6:return
	for i in cards.size():
		var a=cards[i]
		var u=(t-a[0])*.78
		if u<0 or u>1.3:continue
		var sz=a[1]*(.17+1.6*u)
		var dest=Vector2(640,427)+Vector2((i-9)*183*u+205*a[3],-970*u+1460*u*u+1060*a[4]*u)
		draw_set_transform(dest,a[2]*u,Vector2(sz*maxf(.14,absf(cos(7*u+i))),sz))
		var tex=BACK if cos(7*u+i)>0 else h.stacks[(i+kind)%13][i%4]
		draw_texture_rect(tex,Rect2(-42,-69,84,138),false)
	draw_set_transform(Vector2.ZERO)

func run_in(t):
	if t<0. or t>3.12:return
	var step=clampf(t/3.,0.,1.)
	var w=102+step*390
	var pt=Vector2(777-219*step,361+step*4.)
	var tex=RUN.get_frame_texture("fuga",int(t*11)%6)
	draw_texture_rect(tex,Rect2(pt-Vector2(w*.55,w*.50),Vector2(w*1.1,w)),false,Color(1,1,1,smoothstep(0,.35,t)*(1-smoothstep(2.67,3.11,t))))

func sparkles(t):
	if t<0 or t>1.52:return
	for v in confetti:
		var f=t*.78
		var fwd=Vector2.from_angle(v.w)*v.z*380.
		var at=Vector2(640,338)+fwd*f+Vector2(0,231*f*f)
		draw_line(at,at-fwd*.051,Color(tone,1-smoothstep(.35,1.04,f)),2*v.z,true)

var after=-1.
func traces():
	var p=size*.5
	var ink=Color(tone,.47)
	var beat=0. if reduced else smoothstep(2.7,3.45,after)
	var sweep=1. if reduced else smoothstep(.18,1.92,after)
	for side in [-1,1]:
		var start=p+Vector2(184*side,0)
		var prev=start
		for i in 36:
			var u=(i+1.)/36.*sweep
			var q=start+Vector2(side*228*u,16.*sin(u*TAU)*(beat*2.-1.))
			draw_line(prev,q,ink,1.6,true)
			prev=q
		draw_circle(prev,3.5,ink)
		for j in 3:
			draw_arc(p,181.+7*j,PI*.50*side-.18*sweep,PI*.50*side+.18*sweep,16,ink,1.3,true)
	if reduced:return
	for i in 68:
		var v=confetti[i]
		var rate=31.*v.z
		var y=fposmod(v.y+after*rate*(-1. if kind in [5,6] else 1.),size.y)
		var pt=Vector2(v.x+19.*sin(v.w+after*1.6),y)
		var col=Color(tone,.58*absf(sin(after*1.1+v.w)))
		if kind==9:draw_line(pt,pt+Vector2.from_angle(v.w+after)*v.z*4.,col,3.,true)
		elif kind==8:
			if absf(pt.x-p.x)>150.:draw_line(pt,pt+Vector2(16,6)*v.z,col,1.,true)
		else:draw_circle(pt,v.z+beat,col)

func _draw():
	if not h:return
	if after>=0:
		traces()
		return
	var a=age-FIRST[kind]
	var b=age-SECOND[kind]
	if kind==9:return
	if not reduced:
		for i in cuts.size():streak(age-cuts[i],1 if i%2 else -1,[-404,649,-78][i%3])
		if kind!=9:sparkles(b-.37)
	if kind in [0,2,3,4] and not reduced:fling(a)
	if kind==0:run_in(b-.11)
	if kind==8:run_in(a-1.6)
	var id=[0,1,2,-1,3,-1,-1,0,4,-1][kind]
	if id>=0:
		var w=b if kind in [4,8] else a
		if w>=0 and w<2.61:
			var amount=smoothstep(0.,.49,w)*(1.-smoothstep(1.95,2.6,w))
			var x=640. if kind in [4,8] else (890. if kind==1 else 322.)
			draw_rect(Rect2(0,0,size.x,size.y),Color(.07,.022,.03,.35*amount))
			emblem(id,Vector2(lerpf(640.,x,amount),335.+16*sin(w*3)),(430. if kind in [4,8] else 324.)*amount,.35*sin(w*3)*(1.-w*.31))
	if kind==7:
		var alpha=smoothstep(.1,1.,b)
		for j in 3:
			var pt=Vector2(600+121*j,330-93*j)+Vector2(22*sin(j+b*3.),-37*b)
			emblem(5,pt,175,.22*sin(b+j),alpha)
	if kind in [5,6] and b>0:
		for v in confetti:
			var u=b-v.z*.4
			if u<0:continue
			var point=Vector2(636,407)+Vector2(421*cos(v.w),-226.+336*sin(v.w))*u*v.z+Vector2(0,178*u*u)
			draw_circle(point,4.3*v.z,Color(1.,.41,.03,1.-smoothstep(.3,2.,u)))
