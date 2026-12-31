extends Node3D
const CORNER=Vector3(1.337,1.1375,-1.958)
const TURN=-1.195
var SCREEN=CORNER+Vector3(-.065,.267,.234).rotated(Vector3.UP,TURN)
const SEAT=Vector3(-.795,1.404,-2.61)
var h
var video=VideoStreamPlayer.new()
var light=OmniLight3D.new()
var fit=ColorRect.new()
var tip=Label.new()
var frame=TextureRect.new()
var guest
var original
var halted=false
const CHANNELS=[preload("res://Han/VHS.ogv"),preload("res://Han/VHS2.ogv"),preload("res://Han/VHS3.ogv")]
var channel=0
var material=ShaderMaterial.new()

func setup(game):
	h=game
	h.TARGETS["Televizor"]=[SCREEN,2.38,"Televizor  ·  Mă uit mai de aproape"]
	h.TARGETS["Caseta"]=[SEAT+Vector3.UP*.13,2.36,"Matei Ciorbaru  ·  La televizor"]
	var crt=h.get_node("Televizor")
	crt.position=CORNER
	crt.rotation.y=TURN
	light.position=SCREEN+Vector3(0,0,.18).rotated(Vector3.UP,TURN)
	light.light_color=Color("acc9ff")
	light.omni_range=1.41
	add_child(light)
	video.stream=CHANNELS[channel]
	video.loop=false
	video.finished.connect(advance)
	video.expand=true
	video.position=Vector2(-20,-20)
	video.size=Vector2.ONE
	video.bus="EfecteHan"
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(video)
	material.shader=preload("res://Han/tub.gdshader")
	material.set_shader_parameter("movie",video.get_video_texture())
	crt.find_child("Tub",true,false).material_override=material
	h.hud.add_child(fit)
	fit.color=Color("0a080b")
	fit.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit.add_child(frame)
	frame.texture=video.get_video_texture()
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.hud.add_child(tip)
	tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	tip.offset_top=-46
	tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_color_override("font_color",Color("ffedc9"))
	tip.add_theme_color_override("font_outline_color",Color("1d1011"))
	tip.add_theme_constant_override("outline_size",6)
	tip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tip.hide()
	fit.hide()
	hide()

func unlocked():
	return h.data.day>0 and not h.data.lost

func _process(_delta):
	var live=unlocked() and h.mode not in ["menu","film","intro","fuga","result"] and not h.game_view
	var who=h.get_actor(2) if live else null
	if guest!=who:
		if guest:
			guest.transform=original[0]
			guest.pixel_size=original[1]
			guest.flip_h=original[2]
			guest.offset=original[3]
		guest=who
		if guest:
			original=[guest.transform,guest.pixel_size,guest.flip_h,guest.offset]
			guest.global_position=SEAT
			guest.pixel_size=h.host.pixel_size
			guest.offset=Vector2.ZERO
			guest.flip_h=true
			guest.rotation.y=.27
	visible=live
	if h.mode!="tv":
		tip.hide()
		fit.hide()
	if not live:
		if video.is_playing():video.stop()
		return
	var distance=h.cam.position.distance_to(SCREEN)
	var watch=h.mode=="tv"
	var nearby=distance<8. and h.mode in ["walk","tv"]
	if nearby and not halted and video.stream_position>=[20.2,7.3,10.233][channel]:
		next_channel(1)
	elif nearby and not video.is_playing():video.play()
	video.paused=halted or not nearby
	video.volume_db=-65. if h.mute or not nearby else (-4. if watch else -11.-distance*6.8)
	light.light_energy=.33+.036*sin(video.stream_position*13.)

func zoom():
	if not unlocked():return
	h.mode="tv"
	h.chat_stop()
	h.player.velocity=Vector3.ZERO
	for o in [h.prompt,h.meter,h.player_badge,h.toast,h.hud.get_node("Centru")]:o.hide()
	if h.camera_tween:h.camera_tween.kill()
	h.camera_tween=h.look_at_point(SCREEN+Vector3(0,0,.633).rotated(Vector3.UP,TURN),SCREEN,41.,.54 if h.motion==0 else .03)
	help_line()

func advance():
	var ended=video.stream
	advance_once.call_deferred(ended)

func advance_once(ended):
	if video.stream==ended and visible:next_channel(1)

func help_line():
	tip.text="%s    ·    %d / %d    ·    ←  →    Schimbă       Clic / %s   %s       Spațiu   %s       R   Reiau       Esc   Înapoi"%[["purcar tv","fail tv","colinde tv"][channel],channel+1,CHANNELS.size(),h.binds.text(KEY_E),"Televizor" if fit.visible else "Ecran mare","Redă" if halted else "Pauză"]
	tip.show()

func next_channel(step):
	video.stop()
	channel=posmod(channel+step,CHANNELS.size())
	video.stream=CHANNELS[channel]
	halted=false
	video.paused=false
	video.play()
	frame.texture=video.get_video_texture()
	material.set_shader_parameter("movie",frame.texture)
	if h.mode=="tv":
		h.sound("carte",-6)
		help_line()

func handle(mouse,escape,code):
	if escape:
		fit.hide()
		tip.hide()
		halted=false
		h.travel_to(h.player.position,h.yaw,h.pitch)
		return
	if mouse or code==KEY_E:fit.visible=not fit.visible
	elif code in [KEY_LEFT,KEY_RIGHT]:next_channel(-1 if code==KEY_LEFT else 1)
	elif code in [KEY_1,KEY_2,KEY_3]:next_channel(code-KEY_1-channel)
	elif code==KEY_SPACE:halted=not halted
	elif code==KEY_R:
		video.stop()
		halted=false
		video.play()
	else:return
	help_line()