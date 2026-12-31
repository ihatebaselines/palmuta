extends Node3D
# Blender exports one Action per animated object. Play all three on the same
# clock, including both shape keys on the burning page.
const LENGTH = 2.90
const STAMP = 2.0
const SPARKS = 72
var table
var model
var player:AnimationPlayer
var paper:MeshInstance3D
var burn = ShaderMaterial.new()
var flame = ShaderMaterial.new()
var gold:OmniLight3D
var glow:OmniLight3D
var ash = MultiMeshInstance3D.new()
var sound = AudioStreamPlayer.new()
var music = AudioStreamPlayer.new()
var active = false
var seconds = 0.0
var initial:Array[Transform3D]=[]
var remaining = 0

func setup(stage):
	table=stage
	name="Ritual"
	stage.add_child(self)
	hide()
	model=preload("res://Tarot/Evolutii/ritual.glb").instantiate()
	add_child(model)
	model.get_node("Aleasa").layers=0
	model.get_node("Aleasa/Pecete").layers=0
	player=model.get_node("AnimationPlayer")
	var track=Animation.new()
	track.length=LENGTH
	for clip in player.get_animation_list():
		if clip=="RESET":continue
		var anim=player.get_animation(clip)
		# The importer fills missing objects with a one-key rest pose.
		# Adding those tracks as well would offset each card twice.
		for n in anim.get_track_count():
			if anim.track_get_key_count(n)>1:anim.copy_track(n,track)
	var library=AnimationLibrary.new()
	library.add_animation("Foc",track)
	player.add_animation_library("Ritual",library)
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Ritual/Foc")
	paper=model.get_node("Cenusa")
	paper.layers=table.LAYER
	burn.shader=preload("res://Han/scrum.gdshader")
	paper.material_override=burn
	flame.shader=preload("res://Han/vapaie.gdshader")
	burn.next_pass=flame
	glow=table.lamp(Vector3.ZERO,Color("ff620f"),0.,.39)
	gold=table.lamp(Vector3.ZERO,Color("ffd473"),0.,.46)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	var fleck=BoxMesh.new()
	fleck.size=Vector3(.0017,.0012,.004)
	var mat=table.surface(Color.WHITE)
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fleck.material=mat
	mm.mesh=fleck
	mm.instance_count=SPARKS
	ash.multimesh=mm
	ash.layers=table.LAYER
	add_child(ash)
	sound.stream=preload("res://Sunete/RitualFoc.wav")
	sound.bus="EfecteHan"
	sound.volume_db=-5.
	music.stream=preload("res://Sunete/RitualTambal.wav")
	music.bus="MuzicaHan"
	music.volume_db=-7.6
	add_child(sound)
	add_child(music)

func start(game):
	var n=table.selection
	remaining=n
	seconds=0.
	initial=[table.faces[n].transform,table.faces[1-n].transform]
	burn.set_shader_parameter("picture",table.prints[1-n].get_texture())
	table.faces[1-n].hide()
	table.faces[2].hide()
	table.shadows[2].hide()
	for filigree in table.trail:filigree.hide()
	table.seal.reparent(table.faces[n],false)
	if not game.skip_sound and not game.mute:
		sound.play()
		if game.songs:music.play()
	active=true
	show()
	step(0.)

func finish():
	sound.stop()
	music.stop()
	glow.light_energy=0.
	gold.light_energy=0.
	active=false
	hide()
	table.seal.hide()
	table.seal.scale=Vector3.ONE
	for item in table.faces+table.shadows+table.trail:item.show()

func mirrored(pose:Transform3D):
	if remaining==0:return pose
	var flip=Basis.from_scale(Vector3(-1,1,1))
	return Transform3D(flip*pose.basis*flip,flip*pose.origin)

func step(dt:float):
	seconds=minf(seconds+dt,LENGTH)
	var t=seconds
	player.seek(t,true)
	var win=table.faces[remaining]
	var strength=table.action_strength
	var raised=smoothstep(0.,.16,t)
	win.transform=initial[0].interpolate_with(mirrored(model.get_node("Aleasa").transform),raised)
	paper.transform=initial[1].interpolate_with(mirrored(paper.transform),raised)
	if strength<1.:
		win.rotation*=strength
		paper.rotation*=strength
		for i in paper.get_blend_shape_count():
			paper.set_blend_shape_value(i,paper.get_blend_shape_value(i)*strength)
	var seal=table.seal
	seal.visible=t>=1.64
	seal.transform=model.get_node("Aleasa/Pecete").transform
	seal.position.y=.001+maxf(0.,seal.position.y-.003)*strength
	var halo=smoothstep(1.95,STAMP,t)*(1.-smoothstep(STAMP,2.52,t))
	var ink=table.ink_materials[remaining]
	ink.set_shader_parameter("clock",t)
	ink.set_shader_parameter("highlight",.55+halo*1.7)
	var ratio=smoothstep(.35,1.77,t)
	var heat=smoothstep(.445,.76,t)*(1.-smoothstep(1.35,1.65,t))
	paper.visible=ratio<1.
	burn.set_shader_parameter("consumed",ratio)
	burn.set_shader_parameter("seconds",t)
	table.shadows[1-remaining].visible=ratio<.45
	table.shadows[remaining].position=Vector3(win.position.x,.0008,win.position.z+.008)
	var z=clampf((ratio-.5)*.443,-.145,.145)
	var edge=paper.transform*Vector3(0,.005,z)
	flame.set_shader_parameter("seconds",t)
	flame.set_shader_parameter("consumed",ratio)
	flame.set_shader_parameter("power",heat*strength)
	glow.position=edge+Vector3.UP*.043
	glow.light_energy=heat*strength*(.053+.008*sin(41.*t))
	gold.position=win.position+Vector3(.05,.074,-.068)
	gold.light_energy=halo*.063*strength
	embers(t,strength)
	return t>=LENGTH

func embers(t:float,weight:float):
	var count=0
	for j in roundi(SPARKS*weight):
		var seed_value=float(j)*2.39996
		var seal_spark=j>=52
		var birth=STAMP if seal_spark else .54+float(j)/52.*.97
		var age=(t-birth)/(.32+.135*sin(seed_value))
		if age<0. or age>=1.:continue
		var p:Vector3
		var tone:Color
		if seal_spark:
			var r=.024+age*.089
			p=table.faces[remaining].transform*Vector3(.068+r*cos(seed_value),.015+.044*sin(PI*age),-.107+r*sin(seed_value))
			tone=Color(1.,.82,.21)
		else:
			var x=.082*sin(seed_value)
			var z=clampf((smoothstep(.35,1.77,birth)-.5)*.443+x*.29,-.144,.145)
			p=paper.transform*Vector3(x,.011+age*.106,z-.074*age)
			p.x+=age*.039*cos(seed_value+age*2.)
			tone=Color(1.,.29+.27*cos(seed_value),.026)
		var rot=Basis.from_euler(Vector3(age*5.,seed_value+age*2.7,seed_value))
		ash.multimesh.set_instance_transform(count,Transform3D(rot.scaled(Vector3.ONE*(1.-age)*1.45),p))
		ash.multimesh.set_instance_color(count,tone)
		count+=1
	ash.multimesh.visible_instance_count=count
