extends Control
# Diegetic hallucinations behind the controls. No gameplay clock, deck or AI RNG changes.
const BANK=preload("res://Han/MalVis.jpg")
const WATER=preload("res://Han/Codru/Somes.ogg")
const STEPS=[preload("res://Han/Codru/PasA.ogg"),preload("res://Han/Codru/PasB.ogg"),preload("res://Han/Codru/PasC.ogg"),preload("res://Han/Codru/PasD.ogg")]
const VOICES=[preload("res://Sunete/Murmur-Petrut.wav"),preload("res://Sunete/EcouRas.wav"),preload("res://Sunete/Murmur-Robi.wav")]
const WOLF=preload("res://Sunete/LupCarpatic.wav")
const TINT=[0xffd686,0xe91d58,0xc0fff3,0xe899e2,0xf6a440,0x8cddff,0xb0f44e,0xff9fca,0xd7faff,0xffd95c,0xfeed31,0xc9e7ff,0xbcee27,0xfb8ea8,0x988bff,0x66ff9e,0xee5231,0xc7d7ff,0xffb629,0xe9fbd9,0xacb1dd,0xde7e57,0x84edff,0xecc58e,0xdbeaff,0x1d0f09,0x1b110e,0xe06eff,0xffb878,0xffbbd0,0x11211c]
var h
var weights=PackedFloat32Array()
var frame
var lens
var delay=0.
var age=0.
var drift=Vector2.ZERO
var old_axis=Vector3.ZERO
var mirror=Vector3.ZERO
var depth=0.
var sway=0.
var shock=0.
var vision=0.
var dream=0.
var next_event=0.
var foot=0
var murmur=0
var call_time=0.
var step_time=0.
var sea
var echo
var step
var howl
var score
var active=false
var timer=0.
var facing=1.
var apparitions=0
func player():
	var p=AudioStreamPlayer3D.new()
	p.bus="EfecteHan"
	p.max_distance=14.
	h.add_child(p)
	return p
func setup(home):
	h=home
	name="Vedenii"
	mouse_filter=MOUSE_FILTER_IGNORE
	h.hud.add_child(self)
	h.hud.move_child(self,h.hud.get_node("Film").get_index()+1)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	weights.resize(TINT.size())
	sea=player()
	echo=player()
	step=player()
	howl=player()
	score=h.get_node("Muzica")
	hide()
func reflection(viewer):
	return viewer.lerp(mirror,sway*.72) if active and mirror.distance_squared_to(viewer)<2. else viewer
func history(dt,enable):
	if not enable:
		if frame:
			frame.queue_free()
			frame=null
			lens=null
		return
	if not frame:
		frame=SubViewport.new()
		frame.disable_3d=false
		frame.world_3d=h.get_viewport().world_3d
		frame.render_target_update_mode=SubViewport.UPDATE_DISABLED
		lens=Camera3D.new()
		frame.add_child(lens)
		add_child(frame)
		delay=0.
	delay-=dt
	if delay<=0.:
		delay=.185
		frame.size=Vector2i(448,maxi(1,roundi(448.*size.y/maxf(1.,size.x))))
		lens.transform=h.cam.global_transform
		lens.fov=h.cam.fov
		lens.near=h.cam.near
		lens.far=h.cam.far
		lens.cull_mask=h.cam.cull_mask
		frame.render_target_update_mode=SubViewport.UPDATE_ONCE
func hush():
	for node in [sea,step,echo,howl]:
		if node.playing:node.stop()
func play_at(p,s,offset,gain,rate):
	p.global_position=h.cam.global_transform*offset
	p.stream=s
	p.volume_db=gain
	p.pitch_scale=rate
	p.play()
func sounds(dt):
	if h.mute or h.skip_sound:
		hush()
		return
	var river=maxf(weights[22],weights[28])
	if river>.02:
		var surf=weights[28]>weights[22]
		var swell=.68+.32*sin(age*1.16)
		if not sea.playing:play_at(sea,WATER,Vector3.LEFT*1.5,-50.,1.)
		sea.global_position=h.cam.global_transform*Vector3(1.,-.24,.28)
		sea.volume_db=-20.+linear_to_db(river*(swell if surf else .94))
		sea.pitch_scale=.72+.08*swell if surf else 1.08
	elif sea.playing:sea.stop()
	step_time-=dt
	call_time-=dt
	if weights[20]>.04 and step_time<=0.:
		var pos=Vector3(-.85 if foot%2==0 else .85,-1.,3.6-.41*foot)
		play_at(step,STEPS[foot%4],pos,-8.+linear_to_db(weights[20]),1.+.04*(foot%3))
		foot=(foot+1)%7
		step_time=.228 if foot else 7.3
	if weights[24]>.04 and call_time<=0.:
		play_at(howl,WOLF,Vector3(-4.,.6,-4.),-12.+linear_to_db(weights[24]),.94)
		call_time=18.
func tick(dt,pressure):
	var trial=h.quick_cup and h.game_view and h.sample_id>=0
	var live=h.mode=="walk" and not h.cinematic and not h.game_view
	var strength=clampf(pressure*.63,0.,1.)
	if trial:strength=maxf(strength,.45*h.lens_gain)
	if (not live and not trial) or h.motion==2 or strength<.001 or h.data.lost:
		if active:
			active=false
			history(dt,false)
			hush()
			h.film.set_shader_parameter("haze",Vector4.ZERO)
			h.film.set_shader_parameter("spirits",Vector4.ZERO)
			h.film.set_shader_parameter("inertia",Vector2.ZERO)
			score.pitch_scale=1.
			weights.fill(0.)
			depth=0.
			sway=0.
			drift=Vector2.ZERO
			hide()
		return
	if not active:
		next_event=4.
		age=0.
		vision=0.
		dream=0.
		old_axis=h.cam.global_basis.z
		mirror=h.cam.global_position
		active=true
		show()
	age+=dt
	var full=h.motion==0
	var gain=1. if full else .27
	depth=lerpf(depth,strength,1.-exp(-dt*5.))
	sway=gain*smoothstep(.22,1.,depth)
	for i in weights.size():
		var glass=float(i==h.sample_id) if trial else float(h.data.flavours.get(i,0.))
		weights[i]=gain*minf(1.,depth*3.)*glass
	mirror=mirror.lerp(h.cam.global_position,1.-exp(-dt*3.8))
	var axis=h.cam.global_basis.z
	var delta=h.cam.global_basis.inverse()*(axis-old_axis)
	old_axis=axis
	drift=(drift+Vector2(-delta.x,delta.y)*.17).limit_length(.055)*exp(-dt*6.4)
	history(dt,full and h.lighting.quality>=2 and sway>.34 and DisplayServer.get_name()!="headless")
	var pulse=fposmod(age*(1.12+.31*depth),1.)
	shock=exp(-pulse*15.)+.55*exp(-absf(pulse-.21)*24.)
	if h.t-h.gestures.last_beat<.65:shock=exp(-maxf(0.,h.t-h.gestures.last_beat)*12.)
	next_event-=dt
	var closing=vision>0. and vision<=dt
	vision=maxf(0.,vision-dt)
	dream=maxf(0.,dream-dt)
	if depth>.62 and full and live and next_event<=0.:
		apparitions+=1
		facing=1. if apparitions%2 else -1.
		vision=1.24
		if not h.mute and not h.skip_sound:
			play_at(echo,VOICES[murmur%3],Vector3(facing*1.6,.15,-1.),-16.,.91)
			murmur+=1
		next_event=11.6+fposmod(age,2.4)
	if closing and depth>.79 and apparitions%2==0:dream=.38
	var gap=1.-smoothstep(.015,.105,absf(vision-.107)) if vision>0. else 0.
	h.film.set_shader_parameter("inertia",drift*sway)
	h.film.set_shader_parameter("haze",Vector4(depth*gain,shock*sway,gap*.92,sway))
	h.film.set_shader_parameter("spirits",Vector4(weights[22],weights[27],weights[28],weights[24]))
	score.pitch_scale=1.-sway*(.038+.024*sin(age*1.4))
	sounds(dt)
	timer-=dt
	if timer<=0.:
		timer=1./(36. if h.lighting.quality>=2 else 20.)
		queue_redraw()
func _draw():
	if not active or size.x<1:return
	if frame:draw_texture_rect(frame.get_texture(),Rect2(Vector2.ZERO,size),false,Color(1.,.89,.79,.19*sway))
	var screen=size/Vector2(1280,720)
	draw_set_transform(Vector2.ZERO,0.,screen)
	for i in weights.size():
		if weights[i]>.003:signature(i,weights[i])
	if vision>.11 and h.cast_art.size()>0:
		var tex=h.cast_art[apparitions%h.cast_art.size()].get_frame_texture("asteptare",0)
		if tex:
			var width=338.*tex.get_width()/tex.get_height()
			draw_texture_rect(tex,Rect2(640.+facing*385.-width*.5,214.,width,338.),false,Color(.53,.72,.83,.44*smoothstep(0.,.33,1.24-vision)))
	if dream>0.:draw_texture_rect(BANK,Rect2(0,0,1280,720),false,Color(.88,.96,1.,.66*sin(dream/.38*PI)))
func line(a,b,c,width=2.):
	draw_line(a,b,c,width,true)
func signature(i,w):
	var c=Color.hex((TINT[i]<<8)+255)
	var t=age+i*.63
	c.a=w*(.48+.17*sin(t*1.18))
	var side=1. if i%2 else -1.
	var anchor=Vector2(640.+side*440.,286.+23.*sin(t))
	match i:
		20,22,24,28:return # Spatial audio / refraction in the lens.
		25:
			# Antlers, ears and the bridge of the nose, glimpsed in silhouette.
			for s in [-1,1]:
				var p=anchor
				for n in 5:
					var v=p+Vector2(s*(27.-8.*n),-21.)
					line(p,v,c,8.-n)
					line(v,v+Vector2(-s*10,-27),c,3.)
					p=v
				line(anchor,anchor+Vector2(s*30,-8),c,12.)
			draw_colored_polygon(PackedVector2Array([anchor+Vector2(-22,0),anchor+Vector2(22,0),anchor+Vector2(8,63),anchor+Vector2(-8,63)]),c)
		26:
			for s in [-1,1]:
				var p=Vector2(640.+s*624.,710.)
				for j in 17:
					var a=Vector2(p.x+s*16.*sin(t*.72+j*.61),p.y-36.)
					var k=smoothstep(j-1.,j+1.,(sin(t*.61)+1.)*9.)
					line(p,p.lerp(a,k),c,6.)
					leaf(p,j*PI+s*.7,k*21.,c)
					p=a
		27:
			for j in 5:draw_arc(Vector2(640,360),340.+j*40,t+j,t+j+2.7,35,c,3.,true)
		30:
			var d=smoothstep(.1,.96,sin(t*.9))
			for j in 9:
				var p=Vector2(j*164+sin(t)*19,-5.)
				line(p,p+Vector2(0,d*740.),c,19.)
		_:
			for j in 13:
				var q=fposmod(.054*j*j+t*(.054+.013*(j%5)),1.)
				var k=Vector2(80.+fposmod(j*113.+i*98.,203.)+sin(t+j)*30.,738.-q*758.)
				if j%2:k.x=1280.-k.x
				var a=t+j*1.7
				var radius=6.+6.*sin(q*PI)
				match i:
					0: # wisps of hot vapour
						for n in 4:line(k+Vector2(sin(a+n)*6.,n*9),k+Vector2(sin(a+n+1.)*6.,(n+1)*9),c,2.)
					1: # twin cherries
						for s in [-1,1]:
							var b=k+Vector2(s*8,18)
							line(k,b,c,1.)
							draw_circle(b,7.,c)
					2: # juniper needles
						for n in 5:line(k,k+Vector2.from_angle(a+n*.5)*19.,c)
					3:
						for n in 4:draw_circle(k+Vector2.from_angle(a+n*1.57)*6.,5.,c)
					4:draw_arc(k,21.,a,a+PI,13,c,5.,true)
					5:line(k,k+Vector2(23,-47),c,1.8)
					6:
						for n in 4:leaf(k,a+PI*.5*n,10.,c)
					7:draw_arc(k,19.,a,a+TAU*q,22,c,2.,true)
					8:draw_circle(k,radius,c,false,1.,true)
					9:draw_circle(k,radius*1.45,Color(c,c.a*.32))
					10,12:
						draw_circle(k,radius,c,false,2.,true)
						for n in (6 if i==10 else 3):line(k,k+Vector2.from_angle(a+TAU*n/(6. if i==10 else 3.))*radius,c,1.)
					11:
						for n in 6:line(k,k+Vector2.from_angle(n*PI/3.)*15.,c)
					13:leaf(k,a,16.,c)
					14:draw_circle(k,radius*.7,c)
					15:
						for n in 3:line(k+Vector2(12*n,sin(a+n)*14.),k+Vector2(12*n+12,sin(a+n+1.)*14.),c)
					16:leaf(k,-PI*.5,12.,c)
					17:
						draw_arc(k,18.,-1.6,1.6,14,c,6.,true)
					18:draw_arc(k,16.,0.,TAU,6,c,2.,true)
					19:
						for n in 5:draw_circle(k+Vector2.from_angle(n*TAU/5.)*9.,4.,c)
					21:
						for s in [-1,1]:line(k+Vector2(-16,s*14),k+Vector2(16,-s*14),c,2.)
					23:draw_string(ThemeDB.fallback_font,k,"PĂLMUȚA"[j%7],HORIZONTAL_ALIGNMENT_LEFT,-1,22,c)
					29:
						k.y=720.-k.y
						leaf(k,a,14.,c)
						leaf(k,a+.56,11.,c)
func leaf(p,a,r,c):
	if r<.1:return
	var v=Vector2.from_angle(a)*r
	var u=v.orthogonal()*.42
	draw_colored_polygon(PackedVector2Array([p,p+v+u,p+v*1.8,p+v-u]),c)
