extends Node3D
# New game: the introduction clock in han.gd remains paused on the playable street.
const RIDE=18.25
const CUT=7.6
@onready var coach=$Autobuz
@onready var signpost=$IndicatorGilau
@onready var curb=$Coborare.position.z
@onready var meet=$IntalnireMatei.position.z
var clock=0.
var strolling=false
var movie=false
var greeting=0.
var approach:Transform3D
var approach_fov:float
var h
var cabin=AudioStreamPlayer.new()
var tune=AudioStreamPlayer.new()
var wind:AudioStreamPlayer
var wind_volume:float
var bands:Control
var hint:Label
var motion:float
@onready var mate=$Matei
var fx

func _ready():
	hide()
	add_child(cabin)
	add_child(tune)
	tune.stream=preload("res://Sunete/SpreGilau.res")

func setup(game,film_only):
	h=game
	clock=0.
	greeting=0.
	strolling=false
	movie=film_only
	coach.show()
	show()
	motion=[1.,.32,0.][h.motion]
	bands=h.hud.get_node("Benzi")
	bands.get_node("Pas").show()
	wind=h.get_node("Exterior/Vant")
	wind_volume=wind.volume_db
	wind.volume_db=-52.
	h.fog.fog_density=.028
	h.fog.ambient_light_energy=.42
	h.fog.sky.sky_material.set_shader_parameter("fulger",0.)
	h.get_node("Exterior/Raza").hide()
	h.get_node("Exterior/Dos").hide()
	h.get_node("Exterior/Lumanare").light_energy=0.
	h.get_node("Exterior/LaDrum").hide()
	mate.position.x=h.road(meet)+.16
	cabin.stream=preload("res://Sunete/Cursa.res")
	cabin.bus=wind.bus
	cabin.volume_db=-32.
	tune.bus=&"MuzicaHan"
	tune.volume_db=-10.
	if not h.mute and not h.skip_sound:
		cabin.play()
		wind.play()
		if h.songs:tune.play()
	h.get_node("Exterior/Ploaie").position=Vector3(10,6.45,51.35)
	h.player.velocity=Vector3.ZERO
	h.player.position=$Coborare.position
	var options=h.velvet.preferences
	if options.Umbre>=2 and options.Scara>=1. and options.Contur>=2:
		fx=preload("res://Han/viscol_gilau.gd").new()
		add_child(fx)
		fx.setup(h,coach,motion)

func middle(z):
	return h.road(z)*(1.-smoothstep(52.,58.,z))

func ride():
	var t=clock-CUT
	var damp=minf(t,6.7)
	var distance=5.2*(4.65-damp+pow(maxf(0.,damp-2.6),2.)/8.2)+.364*pow(minf(0.,t-.5),2.)
	var doors=smoothstep(7.36,8.48,t)
	coach.drive(distance,doors,clock,motion)
	var awake=smoothstep(.22,1.84,clock)
	var blink=smoothstep(.87,1.07,clock)-smoothstep(1.09,1.55,clock)
	h.film.set_shader_parameter("pleoapa",minf(1.,1.-awake+blink*.64*motion))
	var glance=smoothstep(.43,2.1,t)-smoothstep(3.82,5.63,t)
	var rise=smoothstep(5.47,6.74,t)
	var aisle=smoothstep(6.26,8.27,t)
	var turn=smoothstep(7.27,8.47,t)
	var off=smoothstep(8.27,10.65,t)
	var bob=motion*(.009*sin(t*12.)*(1.-rise)+.026*sin(aisle*PI*6.)+.028*sin(off*PI*6.))
	var down=0.
	for i in 4:down+=smoothstep(8.61+i*.25,8.91+i*.25,t)*.1995
	var local=Vector3(.774-.693*rise+(63.-curb-.081)*off,1.944+.232*awake+.166*rise-down+bob,-1.092-2.588*aisle)
	h.cam.position=coach.to_global(local)
	var delta=h.cam.position-signpost.position
	var watch=clampf(atan2(delta.x,delta.z),-.855,.94)
	var yaw=lerpf(coach.rotation.y-.19-.26*rise,watch,glance)*(1.-turn)
	var look=lerpf(-.77+.594*awake+.085*rise,-.006,glance)
	look-=.34*(smoothstep(7.8,8.97,t)-smoothstep(9.2,10.62,t))
	var lean=(-.135*(1.-awake)+.014*sin(t*3.)*(1.-rise)+.022*sin(aisle*PI*3.))*motion
	h.cam.rotation=Vector3(look,yaw,lean+coach.rotation.z)
	h.cam.fov=lerpf(69.-26.*glance,h.view_angle,off)
	if clock>=3.06 and clock<8.48:
		var u=(clock-3.06)/5.42
		var point=coach.position
		# Start over the river, keep the turn visible and settle at wheel height.
		var eye=Vector3(point.x-13.+6.*u,8.24-7.4*u,46.6+7.61*u)
		if fx:
			# Glide down from the rooftops towards the bend. The north side
			# now has a row of houses, so both cuts track from over the water.
			eye+=Vector3(-4.,5.6,-2.)*(1.-u)
		h.cam.position=eye
		h.cam.look_at(point+Vector3(-1.36+.87*u,2.9 if fx else 1.38,0))
		h.cam.fov=38.7-5.8*u if fx else 32.4+7.6*u
		if clock>5.63:
			var v=(clock-5.63)/2.85
			h.cam.position=coach.to_global(Vector3(-16.5,2.63-1.31*v,-10.9+5.23*v))
			h.cam.look_at(point+Vector3(-.69,1.45,0))
			h.cam.fov=25.2
			if fx:
				h.cam.position=Vector3(point.x-12.6+5.8*v,1.14+1.75*v*v,52.4+5.25*v)
				h.cam.look_at(point+Vector3(-.74,2.07-.25*v,0))
				h.cam.fov=30.+16.*v
		if not fx:h.get_node("Exterior/Ploaie").position=point+Vector3(-3,6.45,-5)
	elif clock>=8.48 and off<.03:h.get_node("Exterior/Ploaie").position=Vector3(10,6.45,51.35)
	h.film.set_shader_parameter("ploaie",.65*off)
	cabin.volume_db=-8.-3.*smoothstep(13.46,14.4,clock)-19.*(1.-smoothstep(.0,1.66,clock))-34.*smoothstep(10.,10.65,t)
	wind.volume_db=wind_volume-36.*(1.-smoothstep(7.43,10.5,t))
	if off>.03:h.get_node("Exterior/Ploaie").position=Vector3(0,6.45,54.1)

func exit_bus():
	clock=RIDE
	ride()
	cabin.stop()
	cabin.stream=preload("res://Sunete/Plecare.res")
	cabin.volume_db=-12.
	if not h.mute and not h.skip_sound:cabin.play()
	strolling=true
	h.walk=0.
	h.step=2.
	h.yaw=0.
	h.pitch=-.091
	h.film.set_shader_parameter("pleoapa",0.)
	if movie:return
	bands.hide()
	hint=bands.get_node("Sub").duplicate()
	hint.name="ObiectivProlog"
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint.add_theme_constant_override("outline_size",6)
	hint.add_theme_color_override("font_outline_color",Color("101829"))
	hint.add_theme_font_size_override("font_size",19)
	hint.text=h.binds.local("Mergi până la Matei","Walk over to Matei")+"    ·    "+h.binds.text(KEY_W)+"  "+h.binds.text(KEY_A)+"  "+h.binds.text(KEY_S)+"  "+h.binds.text(KEY_D)
	h.hud.add_child(hint)
	hint.modulate.a=0.

func turn_mouse(movement:Vector2):
	if not strolling or movie or greeting>0.:return
	h.yaw-=movement.x*.0021*h.sensitivity
	h.pitch=clampf(h.pitch-movement.y*.0021*h.sensitivity,-1.24,1.22)

func walk_street(dt):
	var elapsed=clock-RIDE
	if not movie:hint.modulate.a=smoothstep(.05,.46,elapsed)*(.97-.97*smoothstep(1.1,4.,curb-h.player.position.z))
	var direction=Vector3.ZERO
	if movie:
		direction=Vector3(middle(h.player.position.z-1.)-h.player.position.x,0,-1).normalized()
	elif Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		var b=h.binds
		direction=Vector3(float(b.held(KEY_D))-float(b.held(KEY_A)),0,float(b.held(KEY_S))-float(b.held(KEY_W))).normalized().rotated(Vector3.UP,h.yaw)
	var speed=3.85 if not movie and h.binds.held(KEY_SHIFT) else 2.43
	var p=h.player.position+direction*dt*speed
	p.z=clampf(p.z,meet,curb)
	var center=middle(p.z)
	p.x=clampf(p.x,center-1.28,center+1.28)
	h.walk+=p.distance_to(h.player.position)*8.8
	h.steps()
	h.player.position=p
	var sway=.018*motion
	h.cam.position=p+Vector3(sway*sin(h.walk*.5),1.57+sway*sin(h.walk),0)
	var back=PI if not movie and h.binds.held(KEY_C) else 0.
	h.cam.rotation=Vector3(h.pitch,h.yaw+back,.005*motion*sin(h.walk*.5))
	h.cam.fov=h.view_angle
	h.get_node("Exterior/Ploaie").position=Vector3(p.x,6.45,p.z-1.82)
	h.film.set_shader_parameter("ploaie",.65)
	if p.z<=meet+.001:
		approach=h.cam.transform
		approach_fov=h.cam.fov
		greeting=.001
		bands.show()
		if hint:hint.hide()

func tick(dt):
	var result=advance(dt)
	if fx:fx.tick(clock,dt,clock>=3.06 and clock<8.48)
	var db=-5.-6.*smoothstep(12.1,18.55,clock)-36.*smoothstep(0.,.68,greeting)
	tune.volume_db=db if h.songs and not h.mute else -65.
	mate.flicker(clock)
	return result

func advance(dt):
	clock+=dt
	if not strolling:
		if clock<RIDE:ride()
		else:exit_bus()
		return false
	var elapsed=clock-RIDE
	coach.drive(-minf(70.,1.47*pow(maxf(0.,elapsed-1.45),2.)),1.-smoothstep(.42,1.35,elapsed),clock,motion)
	coach.visible=elapsed<7.
	if greeting<=0.:
		walk_street(dt)
		return false
	greeting+=dt
	var pos=Vector3(h.road(meet)-.086,1.569,meet)
	var target=Transform3D(Basis.IDENTITY,pos).looking_at(mate.position+Vector3(-.10,.64,0.))
	var weight=smoothstep(.0,.68,greeting)
	h.cam.transform=approach.interpolate_with(target,weight)
	h.cam.fov=lerpf(approach_fov,52.,weight)
	h.film.set_shader_parameter("ceata",smoothstep(.38,.72,greeting))
	return greeting>=.72

func close():
	cabin.stop()
	wind.volume_db=wind_volume
	h.film.set_shader_parameter("pleoapa",0.)
	if hint:
		hint.hide()
		hint.queue_free()
		hint=null
	bands.show()
	tune.stop()
	if fx:
		fx.finish()
		fx=null
	hide()
