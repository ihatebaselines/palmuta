extends "res://Han/Codru/hoia.gd"

const WOOD=preload("res://Han/Codru/Lemn.ogg")
const TWIG=preload("res://Han/Codru/Ramuri.ogg")
const PAIR=preload("res://Han/Codru/Pereche.ogg")
const RUSH=preload("res://Han/Codru/Goana.ogg")
const STEPS=[preload("res://Han/Codru/PasA.ogg"),preload("res://Han/Codru/PasB.ogg"),preload("res://Han/Codru/PasC.ogg"),preload("res://Han/Codru/PasD.ogg")]
var wind
var voices=[]
var player_foot
var npc_foot
var voice_id=0
var next_noise=3.4
var phase=0
var roll=RandomNumberGenerator.new()
var duck=0.
var previous_steps=0.
var walked=0.
var still=0.
var last_noise=-6.
var last_stop=-12.
var last_clip
var side=1.

func source():
	var s=AudioStreamPlayer3D.new()
	add_child(s)
	s.bus="EfecteHan"
	s.unit_size=3.4
	s.panning_strength=1.86
	s.max_distance=42.
	s.max_db=0.
	return s

func sounds():
	roll.randomize()
	wind=AudioStreamPlayer.new()
	wind.bus="EfecteHan"
	wind.stream=preload("res://Han/Codru/Hoia.ogg").duplicate()
	wind.stream.loop=true
	wind.volume_db=-17.
	add_child(wind)
	if not h.skip_sound and not h.mute:wind.play()
	for j in 2:voices.append(source())
	player_foot=source()
	npc_foot=source()
	side=-1. if roll.randi_range(0,1) else 1.

func noise(clip,p,volume):
	if h.skip_sound or h.mute:return
	var s=voices[voice_id]
	voice_id=(voice_id+1)%voices.size()
	s.stream=clip
	s.position=p
	s.volume_db=volume
	s.pitch_scale=roll.randf_range(.85,1.04)
	s.play()

func footsteps(s,p):
	if h.skip_sound or h.mute:return
	var own=s==player_foot
	s.position=p
	s.volume_db=-13. if own else -11.
	s.pitch_scale=roll.randf_range(1.11,1.26) if own else roll.randf_range(.91,1.025)
	s.stream=STEPS[roll.randi_range(0,1)+(0 if own else 2)]
	s.play()

# Only the sound exists. Keep it anchored in world space even if the player
# looks over a shoulder, and duck the music until the last crunch dies away.
func off_trail(clip,close=false):
	if roll.randf()<.71:side=-side
	var behind=roll.randf_range(1.7,2.7) if close else roll.randf_range(-1.,3.2)
	var across=roll.randf_range(1.3,2.3) if close else roll.randf_range(2.6,4.35)
	var spot=cam.position+Vector3(across*side,-1.23,behind).rotated(Vector3.UP,yaw)
	noise(clip,spot,-1.8 if close else (-7.5 if clip==TWIG else -2.6))
	phase+=1
	last_noise=clock
	last_clip=clip
	next_noise=clock+roll.randf_range(7.1,13.)

func dark(dt,p,ending):
	if ending:
		wind.volume_db-=dt*12.
		for s in voices:s.volume_db-=dt*17.
		duck=1.
		return
	var moving=steps-previous_steps
	previous_steps=steps
	if moving>.0001:
		still=0.
		walked+=moving
	else:
		still+=dt
	# On the first real stop after a stretch of walking, two footsteps
	# continue after both sets of boots have gone quiet. Limit retriggers.
	if still>.48 and walked>3.1:
		walked=0.
		if clock-last_stop>13. and clock-last_noise>3.4 and -p.z<144.:
			off_trail(PAIR,true)
			last_stop=clock
	elif clock>next_noise and -p.z<144.:
		var clip=PAIR
		if phase>0:
			var options=[PAIR,TWIG,RUSH]
			options.erase(last_clip)
			clip=options[roll.randi_range(0,options.size()-1)]
		off_trail(clip)
	var noisy=voices[0].playing or voices[1].playing
	duck=move_toward(duck,1. if noisy else 0.,dt*(5. if noisy else .72))
