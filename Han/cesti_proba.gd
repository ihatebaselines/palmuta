extends Node3D
const Sample=preload("res://Han/proba_tarot.gd")
const Magic=preload("res://Han/magie_iv.gd")
var cups=[]
var fills=[]
var table
var state
var effect
var card=-1
var branch=0
var focus=1
var elapsed=0.
var active=false
var game
var drops=0

func setup(stage,host):
	table=stage
	game=host
	stage.add_child(self)
	hide()
	for i in 6:
		var cup=MeshInstance3D.new()
		cup.mesh=host.tray[i].mesh
		cup.layers=table.LAYER
		add_child(cup)
		var liquid=host.fills[i].duplicate()
		for j in cup.mesh.get_surface_count():
			if cup.mesh.surface_get_material(j).resource_name.contains("Lichid"):
				cup.set_surface_override_material(j,liquid)
			elif cup.mesh.surface_get_material(j) is StandardMaterial3D:
				var ceramic=cup.mesh.surface_get_material(j).duplicate()
				ceramic.albedo_color*=Color(.68,.72,.76,1.)
				cup.set_surface_override_material(j,ceramic)
		fills.append(liquid)
		cup.scale=Vector3.ONE*.78
		cup.position=Vector3(-.031+(i%3)*.138,.027,-.096 if i<3 else .047)
		cup.rotation.y=(.27 if i%2 else -.27)
		cups.append(cup)
		table.plane(self,Vector2(.146,.143),Vector3(cup.position.x+.006,.00087,cup.position.z+.003),table.contact)

func start(id:int,path:int):
	active=true
	card=id
	branch=path
	focus=1
	for n in 3:
		table.faces[n].visible=n==path-1
		table.shadows[n].visible=n==path-1
	for link in table.trail:link.hide()
	var face=table.faces[path-1]
	face.position=Vector3(-.201,.024,-.016)
	face.rotation=Vector3(.108,.065,0)
	face.scale=Vector3.ONE*.86
	table.shadows[path-1].position=Vector3(-.196,.0009,-.01)
	table.ink_materials[path-1].set_shader_parameter("shade",1.)
	table.ink_materials[path-1].set_shader_parameter("highlight",.55)
	show()
	replay(focus)

func replay(index:int):
	focus=index
	if effect:effect.free()
	state=Sample.new(card,branch,focus)
	for i in 6:
		cups[i].show()
		fills[i].set_shader_parameter("play_speed",table.intensity)
		fills[i].set_shader_parameter("impact",-1.)
		fills[i].set_shader_parameter("liquid",Color("b4561c"))
	effect=Magic.new()
	add_child(effect)
	var targets=state.targets
	if card in [1,2,10,14,15]:targets=state.known
	effect.start(card,branch,cups,fills,range(6),targets,table.LAYER,table.action_strength,game.lighting.quality>=2)
	elapsed=0.
	drops=0
	game.cue(game.ARCANA[card],-14.,.98)
	step(0.)

func finish():
	if effect:effect.free()
	effect=null
	active=false
	hide()
	for item in table.faces+table.shadows+table.trail:
		item.show()
		item.scale=Vector3.ONE

func point(i):
	return table.camera.unproject_position(cups[i].global_position)

func hit(pixel:Vector2):
	if state.targets.is_empty():return -1
	for i in 6:
		var radius=point(i).distance_to(table.camera.unproject_position(cups[i].global_position+Vector3.RIGHT*.054))
		if point(i).distance_to(pixel)<radius:return i
	return -1

func reached(i):
	return elapsed>=effect.land.get(i,.35)

func step(dt):
	elapsed=minf(Magic.DURATION,elapsed+dt)
	effect.update(elapsed)
	for i in 6:
		if state.doses[i]<0 and reached(i):cups[i].hide()
	if effect.flow and drops<effect.order.size() and elapsed>=effect.land[effect.order[drops]]:
		game.cue("Pahar",-22.,.82+.084*drops)
		drops+=1
