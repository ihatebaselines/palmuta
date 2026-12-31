extends Node

const Frames=preload("res://Han/Gesturi/scene.gd")
const RHYTHM=preload("res://Han/Ritm.json")
const FINISH=["Poc","Relicva4","Relicva3","Descantec","ceasca","cheie","Gheata","Relicva10"]
const CONTACT=[.62,.27,.53,.62,.71,.33,.72,.42]
const Wave=preload("res://Han/Gesturi/valuri.gd")
var waves=[]
var props=preload("res://Han/Gesturi/masa.gd").new()
var thresholds=preload("res://Han/Gesturi/praguri.gd").new()
var h
var bartender=preload("res://Han/Gesturi/paharnic.gd").new()
var arm=preload("res://Han/Gesturi/brat.gd").new()
var wrist=preload("res://Han/Gesturi/degete.gd").new()
var pulse=AudioStreamPlayer.new()
var cast=[]
var next_beat=0.
var last_beat=-10.
var faint_at=-10.
var slip_at=-10.
var finish_at=-10.
var next_trick=0.
var second_feint=false
var pair_done=false
var next_idle=0.
var idle_turn=0
var next_blink=0.
var can_blink=false
var lid_at=-10.
var flickered=false
var tap_at=-10.
var taps=0
var scene_clock=0.
var shift=0
var clink_at=-10.
var pair=[]
var room_time=0.
var musicians=[]
var section=-1
var notes=[]
var song
var latency=0.
var toast_pair=Sprite3D.new()
var murmur=AudioStreamPlayer3D.new()
var previous_layers=[]

func setup(game):
	h=game
	thresholds.h=h
	for i in h.tray.size():waves.append(Wave.new(h.tray[i],h.fills[i]))
	for i in 2:waves.append(Wave.new(h.noroc.cups[i],h.noroc.drinks[i]))
	waves.append(Wave.new(h.bar.china,h.bar.liquid))
	h.add_child(self)
	name="Gesturi"
	props.setup(h)
	# Update the skins after AnimatedSprite3D advances its current frame.
	process_priority=1
	add_child(murmur)
	murmur.bus="VociHan"
	murmur.unit_size=1.6
	murmur.max_distance=5.8
	murmur.volume_db=-13.
	wrist.setup(h.actor)
	arm.setup(h.actor)
	bartender.setup(h.host)
	add_child(pulse)
	pulse.bus="EfecteHan"
	pulse.stream=preload("res://Sunete/Puls.wav")
	pulse.volume_db=-6.
	cast=[h.actor,h.get_node("Oaspeti/Ion"),h.get_node("Oaspeti/Vasile"),h.get_node("Oaspeti/Bora"),h.host,h.captive,h.aftermath.guest,h.aftermath.mocan]
	for ch in cast:Frames.track(ch,ch==h.actor)
	musicians=[h.get_node("Taraf/vioara"),h.get_node("Taraf/acordeon")]
	for m in musicians:m.pause()
	if not h.skip_sound:latency=AudioServer.get_output_latency()
	h.add_child(toast_pair)
	toast_pair.name="NicuSiCipri"
	toast_pair.texture=preload("res://Han/Gesturi/Cioc.png")
	toast_pair.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	toast_pair.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	toast_pair.vframes=3
	toast_pair.pixel_size=.00184
	toast_pair.hide()

func last_chance():
	return h.game_view and not h.quick_cup and h.own_cap>0 and h.me*10>9*h.own_cap and h.mode=="slap"

func reset_round():
	second_feint=false
	pair_done=false
	wrist.clear()
	arm.clear()
	next_idle=h.t+1.6
	tap_at=-10.
	faint_at=-10.
	slip_at=-10.

func dealt(mine):
	tap_at=-10.
	if h.actor.animation in [&"pandeste",&"frunte",&"fenta"] and mine:h.idle(h.actor)
	if h.mind.adaptive:h.mind.memory.close_window(h.t)
	if h.valid or h.rash or h.war.due>=0:
		faint_at=-10.
		return
	var allowed=h.t>=next_trick and h.cue_number>=2 and h.motion<2 and h.t-slip_at>1.3
	var pair=h.mind.second_wind and h.seats[0]==2 and h.motion<2 and not pair_done
	var demo=(h.test_mode and next_trick==0.) or pair
	if pair:allowed=true
	if allowed and (not h.mind.adaptive or h.mind.memory.attempt(h.t,true,demo)):
		# Only a visual tell. Never feed an extra event to the detector or its RNG.
		next_trick=h.mind.memory.ready_at if h.mind.adaptive else h.t+6.
		if pair:
			pair_done=second_feint
			second_feint=true
		faint_at=h.t
		h.gesture(h.actor,"fenta")
		h.actor.speed_scale=1.19
		h.cue("carte",-18.,.77)
	elif mine and h.t-slip_at>6. and h.alcohol_level()>.64 and h.motion<2:
		slip_at=h.t
		h.cue("Carton",-12.,.9)
	next_idle=h.t+1.18

func nerves():
	var threat=h.rival/float(maxi(1,h.cap))
	var unsteady=h.mind.model.intensity()
	var wipe=idle_turn%3==2 or (unsteady>.4 and idle_turn%2==1)
	idle_turn+=1
	next_idle=h.t+2.6+(1.-threat)*1.8-.45*unsteady
	h.gesture(h.actor,"frunte" if wipe else "pandeste")
	h.actor.speed_scale=.91+.16*threat-.27*unsteady
	if not wipe:
		tap_at=h.t
		taps=0

func table():
	if last_chance():
		if h.t>=next_beat:
			last_beat=h.t
			next_beat=h.t+.73-.19*smoothstep(.90,1.,float(h.me)/h.own_cap)
			if not h.mute and not h.skip_sound:pulse.play()
	elif pulse.playing:pulse.stop()
	if h.mode!="slap" or h.split_time>=0:
		wrist.clear()
		return
	if not h.valid and not h.rash and h.t>=next_idle and h.actor.animation=="asteptare" and h.war.turn==0:nerves()
	var d=h.t-tap_at
	if h.actor.animation=="pandeste" and h.actor.frame==0 and d<.72:
		var phase=fposmod(d,.216)
		var dip=smoothstep(.031,.158,phase)*(1.-smoothstep(.162,.216,phase))
		if h.actor.sprite_frames!=h.mocan_living:wrist.tap(h.seats[0],h.cam,dip if d<.648 else 0.)
		if taps<3 and d>=.153+.216*taps:
			h.cue("carte",-20.,1.43+.06*taps)
			taps+=1
	else:wrist.clear()
	if h.t-slip_at<1.1 and h.t-slip_at>=.73 and not picked:
		h.cue("carte",-13.,1.12)
		picked=true
	elif h.t-slip_at<.73:picked=false

var picked=false

func blink():
	var eligible=h.motion<2 and h.alcohol_level()>.67 and (h.mode=="walk" or (h.mode=="slap" and h.split_time<0 and h.war.turn==0 and not h.valid and h.war.due<0 and h.t-faint_at>.54 and h.t-slip_at>1.3))
	if not eligible:
		can_blink=false
		if lid_at>0:h.film.set_shader_parameter("pleoapa",0.)
		lid_at=-10.
		return
	if not can_blink:
		can_blink=true
		next_blink=maxf(next_blink,h.t+.71)
	if h.t>=next_blink:
		next_blink=h.t+5.9+.66*sin(h.t)
		lid_at=h.t
		flickered=false
	var d=h.t-lid_at
	if lid_at<0:return
	var lid=smoothstep(.0,.09,d)*(1.-smoothstep(.105,.23,d))
	h.film.set_shader_parameter("pleoapa",lid*(1. if h.motion==0 else .44))
	if d>=.23:lid_at=-10.
	if d>=.084 and not flickered:
		flickered=true
		for ch in cast:
			if ch.is_visible_in_tree() and ch.animation=="asteptare" and h.cam.is_position_in_frustum(ch.global_position):
				h.gesture(ch,"naluca")
				ch.speed_scale=1.08

func ending():
	var id=h.seats[0]
	finish_at=h.t
	h.gesture(h.actor,"inchidere")
	h.actor.speed_scale=1.
	h.table_fx.who=id
	h.table_fx.gleam.light_color=h.table_fx.TONES[id]
	await get_tree().create_timer(CONTACT[id]).timeout
	if h.mode!="result" or h.seats[0]!=id:return
	h.cue(FINISH[id],-4.,.97)
	h.twist=.42
	h.spark(h.at_table(Vector3(0,1.08,-.09)))
	if id==0 or id==7:
		await get_tree().create_timer(.39).timeout
		if h.mode=="result":h.cue(FINISH[id],-7.,.85)

func band_tick():
	var band=h.orchestra.band
	if band.stream!=song:
		song=band.stream
		notes=RHYTHM.data.get(song.resource_path.get_file().get_basename(),[]) if song else []
		section=-1
	var playing=band.playing and not band.stream_paused and h.songs and not h.mute
	var playback=band.get_playback_position()+AudioServer.get_time_since_last_mix()-latency if playing else .0
	play_beat(playing,maxf(0.,playback)*100.)

func play_beat(moving,point):
	var beat=0.
	if moving:
		if notes.size()>1:
			var ix=clampi(notes.bsearch(point,false)-1,0,notes.size()-2)
			beat=maxf(0.,ix+(point-notes[ix])/(notes[ix+1]-notes[ix]))
		else:beat=point*.02
	var key=floori(beat*2.) if moving else -1
	if key!=section:
		section=key
		musicians[0].frame=posmod(key,4) if moving else 0
		musicians[1].frame=posmod(floori(beat),4) if moving else 0
	for i in 2:
		musicians[i].rotation.z=.023*sin((beat-i*.25)*PI) if moving and h.motion==0 else 0.

func chat(ch,who,what):
	if not ch.is_visible_in_tree() or ch.animation!="asteptare" or ch in pair:return
	h.gesture(ch,what)
	if what=="vorba" and not h.skip_sound and not h.mute and not h.get_node("Murmur").playing:
		if ch.global_position.distance_squared_to(h.cam.global_position)>32.:return
		var voice=h.CAST_IDS[who] if who<6 else "Nicu"
		murmur.global_position=ch.global_position
		murmur.stream=load("res://Sunete/Murmur-"+voice+".wav")
		murmur.pitch_scale=.91 if who==6 else 1.
		murmur.play()

func clink():
	if not pair.is_empty() or room_time-clink_at<3.:return
	var left=h.get_actor(0)
	var right=h.aftermath.guest
	if not left or not left.visible or not right.visible:
		for ch in [cast[1],cast[2],cast[3]]:
			if ch.visible:h.gesture(ch,"noroc")
		return
	if left==h.actor:
		# The main table has seats on adjacent sides.
		for ch in [left,right]:h.gesture(ch,"noroc")
		return
	pair=[left,right]
	previous_layers=[left.layers,right.layers]
	for ch in pair:ch.layers=0
	clink_at=room_time
	toast_pair.position=left.global_position.lerp(right.global_position,.5)
	toast_pair.frame=0
	toast_pair.show()
	clink_tick()

func clink_tick():
	if pair.is_empty():return
	var d=room_time-clink_at
	if d>1.65 or h.mode!="walk" or not pair[0].visible or not pair[1].visible:
		for i in 2:pair[i].layers=previous_layers[i]
		toast_pair.hide()
		pair.clear()
		return
	var direction=pair[1].global_position-pair[0].global_position
	toast_pair.flip_h=h.cam.global_basis.x.dot(direction)<0.
	var frame=0 if d<.54 else (1 if d<.93 else 2)
	if toast_pair.frame==0 and frame==1 and h.cam.position.distance_squared_to(toast_pair.position)<33.:
		h.cue("ceasca",-12.,1.11)
	toast_pair.frame=frame

func common_room(dt):
	if h.mode!="walk":
		if murmur.playing:murmur.stop()
		clink_tick()
		if h.host.animation in [&"lustru",&"toarna",&"carpa"]:h.idle(h.host)
		return
	room_time+=dt
	clink_tick()
	if h.mute and murmur.playing:murmur.stop()
	if h.player.position.y<-.4 or h.player.position.y>1.9:return
	scene_clock-=dt
	if scene_clock>0:return
	scene_clock=2.7
	if shift%2==0 and h.host.animation=="asteptare":
		h.gesture(h.host,["lustru","toarna","carpa"][(shift>>1)%3])
	# The seats change daily. Follow the guests to their new table.
	var partners=[]
	if h.aftermath.guest.visible and 0 in h.seats:
		partners=[h.seats.find(0),6]
	else:
		for i in h.seats.size():
			if cast[i].visible:partners.append(i)
	if partners.size()<2:
		shift+=1
		return
	var talking=partners[shift%2]
	var who=6 if talking==6 else h.seats[talking]
	match shift%6:
		0,1:chat(cast[talking],who,"vorba")
		2:chat(cast[talking],who,"ras")
		3:clink()
		4:chat(cast[3],h.seats[3],"vorba")
		5:chat(cast[talking],who,"ras")
	shift+=1

func tick(dt):
	band_tick()
	common_room(dt)
	table()
	blink()

func _process(dt):
	for wave in waves:wave.update(dt,h.motion)
	if h.mode!="walk" and thresholds.zone!="":thresholds.clear()
	bartender.update(h.cam,h.motion)
	arm.update(h.seats[0],h.cam,h.motion)
