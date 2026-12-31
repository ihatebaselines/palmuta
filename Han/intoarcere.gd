extends RefCounted

# Both routes share boarding, the highway and impact. Only the second
# continues beyond the funeral.
const BOARD = 5.85
const MOVE = 7.30
const Highway = preload("res://Han/drum_cluj.gd")
const ROAD = 15.43
const CUT = ROAD+Highway.LENGTH
const DANGER = CUT+3.95
const CRASH = DANGER+2.42
const VIGIL = CRASH+1.26
const BANK_CUT = VIGIL+15.2
const WAKE = BANK_CUT+.61
const END = WAKE+12.96
const STEPS = [.56,1.1,1.61,2.12,2.63,3.18,3.68,4.04,4.38,4.72,5.39,5.93,6.45,7.02,7.62]
var index
var h
var time = 0.
var previous = []
var road
var bus
var rain
var highway
var displays = []
var taxi
var glass
var burial
var crash_sound
var strings
var gust
var sealed_bottle
var bank_scene
var steps = []
var cabin
var highway_sound
var breath
var fx
var music
var motor
var stream
var ticket
var motion
var bands
var oldcam
var oldrain
var platform_lamp
var pane
var oldbus
var still: Texture2D

class Ticket extends Control:
	var face
	var small
	var route
	func _draw():
		var ink = Color("152f3a")
		var stamp = Color("963625")
		var paper = Color("f6dfb1")
		draw_rect(Rect2(3,5,344,124),Color(0,0,0,.26))
		draw_rect(Rect2(0,0,344,124),paper)
		draw_rect(Rect2(6,6,332,112),ink,false,1.5)
		draw_rect(Rect2(10,10,253,23),ink)
		draw_string(small,Vector2(12,27),"B I L E T    •    1   C Ă L Ă T O R I E",HORIZONTAL_ALIGNMENT_CENTER,249,13,paper)
		draw_string(face,Vector2(12,72),route,HORIZONTAL_ALIGNMENT_CENTER,249,25,ink)
		draw_dashed_line(Vector2(15,84),Vector2(257,84),ink,1.,4.)
		draw_string(small,Vector2(16,105),"GILĂU    /    CLUJ       •       SERIA   0009",HORIZONTAL_ALIGNMENT_LEFT,246,13,ink)
		draw_dashed_line(Vector2(270,0),Vector2(270,124),ink,1.4,6.)
		draw_arc(Vector2(303,55),27,0,TAU,48,stamp,2.,true)
		draw_arc(Vector2(303,55),23,0,TAU,48,stamp,1.,true)
		draw_string(face,Vector2(277,63),"09",HORIZONTAL_ALIGNMENT_CENTER,52,22,stamp)
		for j in 17:
			draw_rect(Rect2(278+j*3,92,1+j%2,16),ink)
		for x in [44,224]:
			draw_circle(Vector2(x,45),4.,Color("3f3733"),true,-1.,true)

func audio(sound, channel):
	var player = AudioStreamPlayer.new()
	road.add_child(player)
	player.stream = sound
	player.bus = channel
	player.volume_db = -65.
	return player

func begin(game, kind):
	h = game
	index = kind
	motion = [1.,.32,0.][h.motion]
	road = h.get_node("SosireGilau")
	bus = road.coach
	for label in bus.find_children("*","Label3D",true,false):
		if label.text.contains("M51"):
			displays.append([label,label.text])
			label.text="M51   CLUJ"
	bands = h.hud.get_node("Benzi")
	rain = h.get_node("Exterior/Ploaie")
	oldrain = [rain.position,rain.emitting]
	oldcam = [h.cam.transform,h.cam.fov,h.cam.environment]
	oldbus = [bus.transform,bus.visible,road.mate.visible,road.visible]
	for obj in [h.host,h.actor,h.captive,h.get_node("Oaspeti/Ion"),h.get_node("Oaspeti/Vasile"),h.get_node("Oaspeti/Bora")]:
		previous.append([obj,obj.visible])
		obj.hide()
	if h.camera_tween:h.camera_tween.kill()
	h.mode = "film"
	h.velvet.page_fx.hide()
	h.hud.get_node("Bani").hide()
	for obj in [h.theatre,h.dialog,h.player_badge,h.meter,h.toast,h.prompt,h.hud.get_node("Centru")]:
		obj.hide()
	h.night(true)
	road.show()
	bus.show()
	road.mate.hide()
	bands.get_node("Pas").show()
	bands.get_node("Sub").text = ""
	h.film.set_shader_parameter("ameteala",0.)
	h.film.set_shader_parameter("ceata",1.)
	var options = h.velvet.preferences
	if options.Umbre>=2 and options.Scara>=1. and options.Contur>=2:
		fx = preload("res://Han/viscol_gilau.gd").new()
		road.add_child(fx)
		fx.setup(h,bus,motion)
		platform_lamp = OmniLight3D.new()
		road.add_child(platform_lamp)
		platform_lamp.position=Vector3(-4.18,2.38,60.09)
		platform_lamp.light_color=Color("ffe2aa")
		platform_lamp.omni_range=4.2
		platform_lamp.light_energy=1.42
		pane=MeshInstance3D.new()
		bus.add_child(pane)
		pane.mesh=QuadMesh.new()
		pane.mesh.size=Vector2(1.16,1.34)
		pane.rotation.y=-PI/2.
		pane.position=Vector3(1.183,2.031,-1.085)
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var frost=ShaderMaterial.new()
		frost.shader=preload("res://Han/cluj_geam.gdshader")
		frost.set_shader_parameter("pane",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
		pane.material_override=frost
	else:
		h.cam.environment = h.fog.duplicate()
		h.cam.environment.fog_density = .022
		h.cam.environment.ambient_light_energy = .56
	ticket = Ticket.new()
	ticket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticket.face = h.velvet.serif
	ticket.small = ThemeDB.fallback_font
	ticket.route = h.binds.local("Gilău  –  Acasă","Gilău  –  Home")
	ticket.pivot_offset = Vector2(172,62)
	h.hud.add_child(ticket)
	music = audio(preload("res://Sunete/SpreGilau.res"),&"MuzicaHan")
	var channel = h.get_node("Exterior/Vant").bus
	motor = audio(preload("res://Sunete/Plecare.res"),channel)
	stream = audio(preload("res://Han/Codru/Somes.ogg"),channel)
	cabin = audio(preload("res://Sunete/Cursa.res"),channel)
	highway_sound = audio(cabin.stream,channel)
	breath = audio(preload("res://Han/Codru/Rasuflare.ogg"),channel)
	for snd in [preload("res://Han/Codru/PasA.ogg"),preload("res://Han/Codru/PasB.ogg")]:
		steps.append(audio(snd,channel))
	crash_sound=audio(preload("res://Sunete/Impact.res"),channel)
	strings=audio(preload("res://Sunete/Priveghi.res"),&"MuzicaHan")
	gust=audio(preload("res://Sunete/Crivat.res"),channel)
	if not h.skip_sound and not h.mute and h.songs:music.play()
	tick(0.)

func tick(dt):
	if not h:return
	var before = time
	time += dt
	var bank = index == h.Route.BANK
	var duration = END if bank else BANK_CUT
	# Keep a clear view behind the choices instead of a frame of closed eyes.
	var capture = WAKE+8.81 if bank else BANK_CUT-1.42
	if before<capture and time>=capture and time-before<.5 and not h.gallery and DisplayServer.get_name()!="headless":
		var frame = h.get_viewport().get_texture().get_image()
		if frame and not frame.is_empty():still = ImageTexture.create_from_image(frame)
	if time>=duration:
		finish()
		return
	if time<VIGIL:
		if time<ROAD:
			departure(time)
		else:
			if not highway:
				highway=Highway.new()
				road.add_child(highway)
				highway.prepare(h,fx!=null)
			if time<CUT:
				highway.frame(time-ROAD,bus,h.cam,motion)
				eyes(0.,0.)
			elif time<DANGER:
				# Continue with an interior angle of the same approach to town.
				highway.frame(Highway.LENGTH+time-CUT,bus,h.cam,motion)
				fall_asleep(time-CUT)
			else:
				if not taxi:
					taxi=preload("res://Han/taxiu.gd").new()
					highway.add_child(taxi)
					taxi.build()
				taxi.collision(time-DANGER,bus,h.cam,motion)
				if time>=CRASH and fx and motion==1. and time<CRASH+.78:
					if not glass:
						glass=preload("res://Han/cioburi_bus.gd").new()
						bus.add_child(glass)
						glass.build()
						h.cue("Ciob",-4.,.89)
					glass.frame(time-CRASH)
				eyes(0.,0.)
		var exterior = time<3.45 or (time>=ROAD and time<CUT) or time>=DANGER
		if fx:
			fx.tick(19.+time,dt,exterior)
			pane.material_override.set_shader_parameter("running",time)
		else:
			rain.position = h.cam.position+Vector3(0,6.,-1.)
			rain.emitting = exterior
	elif time<BANK_CUT:
		if not burial:
			road.hide()
			h.get_node("Exterior").hide()
			burial=preload("res://Han/priveghi.gd").new()
			h.add_child(burial)
			burial.build(h,bank,fx!=null)
		burial.frame(time-VIGIL,motion)
		eyes(smoothstep(BANK_CUT-.96,BANK_CUT-.18,time),0.)
	else:
		if burial:burial.hide()
		waking(time-WAKE)
	var dark = 1.-smoothstep(0.,.78,time)
	if time>=ROAD:
		dark=1.-smoothstep(ROAD,ROAD+.67,time)
		if time>=DANGER:dark=1.-smoothstep(DANGER,DANGER+.38,time)
		if time>=CRASH:
			var impact=smoothstep(.26,.72,time-CRASH) if fx and motion==1. else smoothstep(.074,.29,time-CRASH)
			dark=impact-smoothstep(VIGIL,VIGIL+1.23,time)
		if time>=BANK_CUT:dark=1.-smoothstep(BANK_CUT,WAKE,time)
	h.film.set_shader_parameter("ceata",dark)
	bands.get_node("Pas").visible = time<2.1
	var lift = smoothstep(.3,1.06,time)-smoothstep(2.03,3.04,time)
	if time>=WAKE:lift = smoothstep(WAKE+8.89,WAKE+9.68,time)-smoothstep(WAKE+10.04,WAKE+10.85,time)
	ticket.visible = lift>.01
	var area = h.hud.size
	ticket.scale = Vector2.ONE*minf(area.x/1120.,area.y/660.)
	ticket.position = area*Vector2(.618,1.2-.515*lift)-ticket.pivot_offset
	ticket.rotation = -.088+.024*motion*sin(3.2*time)+.18*(1.-lift)
	ticket.modulate.a = lift*(1.-dark)
	soundscape(before,bank)

func soundscape(before,bank):
	var audible = not h.skip_sound and not h.mute
	var t = time
	if audible:
		# The original departure recording closes the doors, then pulls away.
		if before<BOARD and t>=BOARD:motor.play()
		if before<MOVE and t>=MOVE:cabin.play(2.)
		if before<ROAD-.94 and t>=ROAD-.94:highway_sound.play(.86)
		if before<CUT-.65 and t>=CUT-.65:cabin.play(2.)
		if before<DANGER and t>=DANGER:crash_sound.play()
		if before<VIGIL-.34 and t>=VIGIL-.34:
			gust.play()
			if bank and h.songs:strings.play()
		if bank and before<BANK_CUT-1.1 and t>=BANK_CUT-1.1:stream.play()
		if bank and before<WAKE and t>=WAKE:breath.play()
		for j in STEPS.size():
			if before<STEPS[j] and t>=STEPS[j]:
				var foot = steps[j%2]
				foot.pitch_scale = (1.09 if j%2 else .97)*(.87 if j>=6 else 1.)
				foot.play()
	for foot in steps:foot.volume_db = -15. if audible else -65.
	motor.volume_db = -11.-32.*smoothstep(9.43,11.15,t) if audible else -65.
	cabin.volume_db = -16.-30.*(1.-smoothstep(MOVE,MOVE+2.,t))-45.*smoothstep(ROAD-2.,ROAD+.52,t) if audible else -65.
	if audible and t>=CUT-.65:
		cabin.volume_db = -15.-44.*(1.-smoothstep(CUT-.65,CUT+.17,t))-48.*smoothstep(DANGER-1.7,DANGER+.32,t)
	crash_sound.volume_db=-5. if audible else -65.
	var tail=41.*smoothstep(BANK_CUT-1.08,BANK_CUT,t)
	gust.volume_db=(-17. if bank else -10.)-tail if audible else -65.
	strings.volume_db=-10.-tail if audible and h.songs else -65.
	var road_end = CUT+.65
	highway_sound.volume_db = -11.-42.*(1.-smoothstep(ROAD-.94,ROAD+.45,t))-49.*smoothstep(road_end-2.67,road_end,t) if audible else -65.
	music.volume_db = -10.-33.*(1.-smoothstep(0.,1.24,t))-46.*smoothstep(20.8,CUT-.89,t) if audible and h.songs else -65.
	stream.volume_db = -6.-52.*(1.-smoothstep(BANK_CUT-1.1,WAKE+.83,t))-52.*smoothstep(END-1.6,END,t) if audible else -65.
	breath.volume_db = -21.-19.*smoothstep(WAKE+2.7,WAKE+4.9,t) if audible else -65.

func eyes(lids,blur):
	h.film.set_shader_parameter("pleoapa",clampf(lids,0.,1.))
	h.film.set_shader_parameter("somnolenta",clampf(blur,0.,1.))

func departure(t):
	var drive = maxf(0.,t-MOVE)
	var doors = smoothstep(1.05,2.38,t)-smoothstep(BOARD+.42,BOARD+1.35,t)
	bus.drive(-.62*drive*drive,doors,19.+t,0.)
	# Local +X is the kerb, -Z is the front. Go through the actual opening,
	# then down the centre aisle before turning into the second window seat.
	var approach = smoothstep(-.44,3.95,t)
	var climb = smoothstep(3.18,5.1,t)
	var aisle = smoothstep(5.04,7.36,t)
	var seat = smoothstep(7.23,8.35,t)
	var sit = smoothstep(7.94,8.87,t)
	var heights = .31*smoothstep(3.37,3.73,t)+.21*smoothstep(3.72,4.03,t)+.21*smoothstep(4.04,4.35,t)+.115*smoothstep(4.33,4.73,t)
	var bob = 0.
	for when in STEPS:
		bob -= .043*exp(-pow((t-when)*9.,2))
	var nod = smoothstep(10.47,11.4,t)-smoothstep(11.4,11.96,t)
	var sway = sin(t*3.)*.012*motion
	var x = 1.65+5.15*(1.-approach)-1.59*climb+.68*seat
	var y = 1.51+heights-.205*sit+motion*bob+sway*sit-.072*nod
	var z = -3.68+1.78*(1.-smoothstep(-.09,3.11,t))+2.60*aisle
	var glance = smoothstep(2.55,3.65,t)-smoothstep(4.03,5.14,t)
	var turn = smoothstep(4.06,5.75,t)
	var window = smoothstep(6.56,8.23,t)
	var settle = smoothstep(8.04,9.81,t)
	var yaw = PI-.305*(1.-approach)+PI*.5*(turn+window)+.84*settle-.49*smoothstep(9.73,12.59,t)
	var pitch = -.12-.91*glance-.19*turn+.13*window+.13*settle-.21*nod
	var roll = motion*(.018*sin(t*5.)*(1.-sit)+sway*sit-.064*nod)
	var cam = h.cam
	cam.position = bus.to_global(Vector3(x,y,z))
	cam.rotation = Vector3(pitch,yaw+motion*.014*sin(t*3.1),roll)
	cam.fov = 61.+11.*climb-14.*sit
	var blink = smoothstep(10.52,11.25,t)-smoothstep(11.39,11.94,t)
	eyes(.76*blink,.64*nod)

func fall_asleep(t):
	# Follow the moving coach until the lids are shut. The next visible
	# shot takes us outside. The passenger never sees the oncoming taxi.
	var nod = smoothstep(.47,1.08,t)-smoothstep(1.08,1.62,t)
	var sleep = smoothstep(1.38,3.69,t)
	var sway = motion*.012*sin(time*3.)
	var seat = Vector3(.74+.112*sleep,2.15+sway-.06*nod-.17*sleep,-1.08)
	var pitch = -.05-.13*nod-.53*sleep
	var yaw = -.64-.58*smoothstep(0.,2.83,t)
	var roll = sway-motion*(.055*nod+.25*sleep)
	h.cam.global_position = bus.to_global(seat)
	h.cam.global_basis = bus.global_basis.orthonormalized()*Basis.from_euler(Vector3(pitch,yaw,roll))
	h.cam.fov = 63.-9.*sleep
	eyes(.51*nod+smoothstep(1.56,3.46,t),.41*nod+sleep)

func waking(t):
	if not bank_scene:
		road.hide()
		h.get_node("Noapte").hide()
		h.get_node("Exterior").hide()
		bank_scene = preload("res://Han/cetatuie.gd").new()
		h.add_child(bank_scene)
		bank_scene.build(h.velvet.preferences)
		sealed_bottle=preload("res://Han/stalinska.gd").new()
		bank_scene.add_child(sealed_bottle)
		sealed_bottle.build()
		for part in sealed_bottle.get_children():part.layers=bank_scene.SHORE
		sealed_bottle.position=Vector3(.32,.05,-.76)
		sealed_bottle.rotation.y=-.57
		sealed_bottle.scale=Vector3.ONE*1.25
	bank_scene.frame(t,motion)
	var look=smoothstep(10.43,11.86,t)
	if look>0:
		var lens=bank_scene.cam
		lens.position=lens.position.lerp(Vector3(-.097,.583,-.181),look)
		lens.rotation=lens.rotation.lerp(Vector3(-.46,-.57,.026*motion),look)
		bank_scene.mirror.global_transform=Transform3D(bank_scene.FLIP*lens.basis*bank_scene.FLIP,bank_scene.position+bank_scene.FLIP*lens.position)
	var open = smoothstep(0.,1.47,t)
	var blink = smoothstep(1.7,1.99,t)-smoothstep(2.08,2.64,t)
	eyes(1.-open+.98*blink,1.-smoothstep(.21,1.66,t)+.72*blink)
	var location = h.binds.local("CLUJ-NAPOCA    ◆    SOMEȘUL MIC, SUB CETĂȚUIE","CLUJ-NAPOCA    ◆    SOMEȘUL MIC BELOW CETĂȚUIA")
	bands.get_node("Sub").text = location if t>3.54 and t<8.76 else ""

func finish():
	if is_instance_valid(glass):glass.queue_free()
	glass=null
	if not h:return
	for player in [music,motor,stream,cabin,highway_sound,breath,strings,gust,crash_sound]+steps:
		player.stop()
		player.queue_free()
	for display in displays:display[0].text=display[1]
	if burial:
		burial.hide()
		burial.queue_free()
	if highway:
		highway.hide()
		highway.queue_free()
	ticket.hide()
	ticket.queue_free()
	if fx:
		pane.hide()
		pane.queue_free()
		platform_lamp.hide()
		platform_lamp.queue_free()
		fx.finish()
	if bank_scene:
		h.cam.make_current()
		bank_scene.hide()
		bank_scene.queue_free()
	h.night(false)
	road.visible = oldbus[3]
	bus.transform = oldbus[0]
	bus.visible = oldbus[1]
	road.mate.visible = oldbus[2]
	rain.position = oldrain[0]
	rain.emitting = oldrain[1]
	for pair in previous:pair[0].visible = pair[1]
	h.cam.transform = oldcam[0]
	h.cam.fov = oldcam[1]
	h.cam.environment = oldcam[2]
	bands.get_node("Sub").text = ""
	eyes(0.,0.)
	h.finish_cut(index)
	if not h.gallery:epilogue()
	h = null

func epilogue():
	h.player_badge.hide()
	var backdrop = ColorRect.new()
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.color = Color("090e17")
	h.hud.add_child(backdrop)
	h.hud.move_child(backdrop,h.dialog.get_index())
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.dialog.hidden.connect(backdrop.queue_free,CONNECT_ONE_SHOT)
	if still:
		var image = TextureRect.new()
		image.texture = still
		still = null
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		backdrop.add_child(image)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.modulate.a = 0.
		image.create_tween().tween_property(image,"modulate:a",.76,.46)
	else:
		# Skipping before the establishing shot still gets a clean end screen.
		var stub = Ticket.new()
		stub.face = h.velvet.serif
		stub.small = ThemeDB.fallback_font
		stub.route = h.binds.local("Gilău  –  Acasă","Gilău  –  Home")
		stub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stub.position = h.hud.size*Vector2(.33,.5)-Vector2(172,62)
		stub.rotation = -.058
		backdrop.add_child(stub)
